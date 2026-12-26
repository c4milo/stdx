//! `zig build log-ring-check`: design §8 step 48's check of the ring across threads (decision 91,
//! **Capture and drain**). `src/` starts no thread, so the check lives in `tools/`.
//!
//! Each round draws its records, the length of its ring and the length of its drain's buffer from
//! a seed. Three threads run at the same time:
//! - a producer captures each record into the ring, and notes whether the ring took the record,
//!   dropped it, or found its level off;
//! - a drain formats the records into its buffer, and copies them out;
//! - in a round whose level changes, a third thread sets the logger's `LevelCell`.
//!
//! After the threads end, the check reads the notes in order. The drain must give each record that
//! the ring took, in order, with the bytes that a logger with a writer gives. Before a record that
//! follows drops, the drain must give a record of dropped records with their exact count. A record
//! longer than the drain's empty buffer drops in the drain, and the next count holds it.
//!
//! On Linux, the build adds ThreadSanitizer. It reports each read that no acquire orders after its
//! write. Zig 0.16.0 builds no libc++ on macOS, so there the check runs without it.

const std = @import("std");
const builtin = @import("builtin");
const log = @import("log");
const draw = @import("log_ring_check/log_ring_check_draw.zig");

const Round = draw.Round;
const Drawn = draw.Drawn;
const Outcome = draw.Outcome;

/// The rounds of a run that names none.
const rounds_default = 64;

/// The most passes of the drain and of the thread that sets the level. Each pass yields its core,
/// so a run never comes near this bound.
const passes_max = 1 << 32;

/// The output of the drain, for each record of a round: a record of `record_len_max` bytes, its
/// record of dropped records, and the space of the cut values of `.json`.
const output_per_record = 3 * log.constants.record_len_max;

/// The free bytes of a ring that take any drawn record: twice the most bytes of its capture, which
/// covers the bytes that the producer skips at the end of the storage. A record that drops when
/// the ring had this much space before the call is a wrong drop.
const space_for_any = 2 * draw.storage_per_record;

/// The prefix of each record.
const prefix = "api";

/// The masks of each logger: the drawn card is personal data.
const masks: []const log.FieldMask = &.{.{ .name = "card", .mask = .redact }};

/// The counts of a run, which the last line prints.
const Totals = struct {
    rounds: usize = 0,
    taken: usize = 0,
    dropped_by_ring: usize = 0,
    dropped_by_drain: usize = 0,
    off: usize = 0,
    dropped_records: usize = 0,

    fn add(totals: *Totals, round: *const Totals) void {
        inline for (@typeInfo(Totals).@"struct".fields) |field| @field(totals, field.name) += @field(round, field.name);
    }
};

/// The logger type of the rounds of `format`.
fn Tested(comptime format: log.Format) type {
    return log.Logger(.{ .format = format, .level = .debug, .masks = masks });
}

/// The state that the three threads of a round share.
fn Context(comptime format: log.Format) type {
    return struct {
        const Self = @This();
        const L = Tested(format);

        round: *const Round,
        logger: *L,
        ring: *log.Ring,
        cell: *log.LevelCell,
        buffer: []u8,
        /// The bytes that the drain gave, which only the drain thread writes until it ends.
        output: []u8,
        output_len: usize = 0,
        /// Whether the output had no space for a record that the drain gave.
        output_full: bool = false,
        /// The note of each record, which only the producer writes until it ends.
        outcomes: []Outcome,
        /// The records that dropped when the ring had `space_for_any` bytes free before the call.
        wrong_drops: usize = 0,
        /// The producer stores it with release order after its last record.
        done: std.atomic.Value(bool) = .init(false),

        /// The producer's thread.
        fn produce(context: *Self) void {
            produce_records(format, context);
        }

        /// The drain's thread.
        fn consume(context: *Self) void {
            consume_records(format, context);
        }

        /// The thread that sets the level.
        fn set_levels(context: *Self) void {
            set_drawn_levels(format, context);
        }
    };
}

/// The producer's thread: captures each record of the round, and notes what happened.
fn produce_records(comptime format: log.Format, context: *Context(format)) void {
    for (context.outcomes, 0..) |*outcome, index| {
        var drawn: Drawn = undefined;
        drawn.draw(context.round.seed, index);
        const index_before = context.ring.producer.index.load(.monotonic);
        const dropped_before = context.ring.producer.dropped;
        // The consumer's index only grows, and a later load on this thread reads no older
        // value, so the capture sees this much space or more. The load orders nothing, so
        // ThreadSanitizer still sees a load of the capture that orders too little.
        const used = index_before -% context.ring.consumer.index.load(.monotonic);
        const space = context.ring.producer.storage.len - used;
        capture(Tested(format), context.logger, &drawn, index);
        outcome.* = if (context.ring.producer.index.load(.monotonic) != index_before)
            .taken
        else if (context.ring.producer.dropped != dropped_before)
            .dropped
        else
            .off;
        if (outcome.* == .dropped and space >= space_for_any) context.wrong_drops += 1;
    }
    context.done.store(true, .release);
}

/// The drain's thread: drains the ring until a drain that began after the producer's last
/// record ends.
fn consume_records(comptime format: log.Format, context: *Context(format)) void {
    for (0..passes_max) |pass| {
        const done = context.done.load(.acquire);
        drain_once(format, context);
        if (done) return;
        // A pause on some passes lets the ring fill, so records drop.
        if (pass % context.round.drain_pause == 0) std.Thread.yield() catch {};
    } else @panic("log_ring_check: the drain did not end");
}

fn drain_once(comptime format: log.Format, context: *Context(format)) void {
    var drain = context.ring.drain(context.buffer);
    // Each call of `next` gives one record or more, and each record takes `record_align`
    // bytes or more.
    const calls_max = context.ring.consumer.storage.len / log.constants.record_align + 1;
    for (0..calls_max) |_| {
        const bytes = drain.next() orelse return;
        if (context.output.len - context.output_len < bytes.len) {
            context.output_full = true;
            continue;
        }
        @memcpy(context.output[context.output_len..][0..bytes.len], bytes);
        context.output_len += bytes.len;
    } else @panic("log_ring_check: a drain gave more calls than the ring holds records");
}

/// The third thread: sets a drawn level until the producer ends.
fn set_drawn_levels(comptime format: log.Format, context: *Context(format)) void {
    var prng: std.Random.DefaultPrng = .init(context.round.seed ^ draw.level_salt);
    for (0..passes_max) |_| {
        if (context.done.load(.acquire)) return;
        context.cell.set(prng.random().enumValue(log.Level));
        std.Thread.yield() catch {};
    } else @panic("log_ring_check: the level thread did not end");
}

/// Captures the record of `drawn` through the call of its level.
fn capture(comptime L: type, logger: *L, drawn: *const Drawn, index: usize) void {
    const stamp = draw.stamp(index);
    switch (drawn.level) {
        inline else => |level| @field(L, @tagName(level))(logger, &stamp, draw.message, drawn.fields(index)),
    }
}

/// The record of `drawn` through `logger`, whose writer is `writer`, or null when the record
/// drops: it does not fit the writer's empty buffer. The check writes its own record of the drops,
/// so the logger's count starts again from 0.
fn formatted(comptime L: type, logger: *L, writer: *std.Io.Writer, drawn: *const Drawn, index: usize) ?[]const u8 {
    writer.end = 0;
    capture(L, logger, drawn, index);
    if (logger.dropped_records > 0) {
        logger.dropped_records = 0;
        return null;
    }
    return writer.buffered();
}

/// The loggers of a round: `logger` captures into the ring, and `direct`, with no `LevelCell`,
/// writes the bytes that the drain must give into `writer`. `root` logs nothing.
fn Loggers(comptime format: log.Format) type {
    return struct {
        const L = Tested(format);

        root: L,
        logger: L,
        direct_root: L,
        direct: L,

        fn init(loggers: *@This(), round: *const Round, ring: *log.Ring, cell: *const log.LevelCell, writer: *std.Io.Writer) !void {
            loggers.root.init(.{ .ring = ring }, &.{ .prefix = prefix, .value_len_max = round.value_len_max, .level_cell = cell });
            try loggers.logger.init_with(&loggers.root, .{ .ring = ring }, .{ .round = round.seed });
            loggers.direct_root.init(.{ .writer = writer }, &.{ .prefix = prefix, .value_len_max = round.value_len_max, .level = .debug });
            try loggers.direct.init_with(&loggers.direct_root, .{ .writer = writer }, .{ .round = round.seed });
        }
    };
}

/// Runs one round in `format`, and checks it.
fn run_round(comptime format: log.Format, gpa: std.mem.Allocator, round: *const Round, totals: *Totals) !void {
    const storage = try gpa.alignedAlloc(u8, .fromByteUnits(log.constants.record_align), round.storage_len);
    defer gpa.free(storage);
    const buffer = try gpa.alloc(u8, round.buffer_len);
    defer gpa.free(buffer);
    const output = try gpa.alloc(u8, round.records * output_per_record);
    defer gpa.free(output);
    const outcomes = try gpa.alloc(Outcome, round.records);
    defer gpa.free(outcomes);
    var ring: log.Ring = undefined;
    ring.init(storage);
    var cell: log.LevelCell = undefined;
    cell.init(round.level orelse .debug);
    const scratch = try gpa.alloc(u8, round.buffer_len);
    defer gpa.free(scratch);
    var writer: std.Io.Writer = .fixed(scratch);
    var loggers: Loggers(format) = undefined;
    try loggers.init(round, &ring, &cell, &writer);
    var context: Context(format) = .{
        .round = round,
        .logger = &loggers.logger,
        .ring = &ring,
        .cell = &cell,
        .buffer = buffer,
        .output = output,
        .outcomes = outcomes,
    };
    try run_threads(format, &context);
    if (context.output_full) return error.OutputFull;
    if (context.wrong_drops > 0) return error.DroppedWithSpace;
    try check(format, &context, &loggers.direct, &writer, totals);
}

/// Starts the threads of a round, and waits for each to end.
fn run_threads(comptime format: log.Format, context: *Context(format)) !void {
    const C = Context(format);
    const drain_thread = try std.Thread.spawn(.{}, C.consume, .{context});
    const level_thread: ?std.Thread = if (context.round.level == null)
        try std.Thread.spawn(.{}, C.set_levels, .{context})
    else
        null;
    C.produce(context);
    drain_thread.join();
    if (level_thread) |thread| thread.join();
}

/// What the check expects at each record, from the notes of the producer.
const Expected = struct {
    /// The records that dropped since the last record that the drain gave.
    pending: u64 = 0,
    /// The bytes of the drain's output that the check read.
    position: usize = 0,
};

/// Reads the notes of the producer in order, and requires the drain's output to hold what they
/// say, byte for byte.
fn check(comptime format: log.Format, context: *const Context(format), direct: *Tested(format), writer: *std.Io.Writer, totals: *Totals) !void {
    var expected: Expected = .{};
    var round_totals: Totals = .{ .rounds = 1 };
    const output = context.output[0..context.output_len];
    for (context.outcomes, 0..) |outcome, index| {
        var drawn: Drawn = undefined;
        drawn.draw(context.round.seed, index);
        try check_level(context.round, drawn.level, outcome);
        switch (outcome) {
            .off => round_totals.off += 1,
            .dropped => {
                round_totals.dropped_by_ring += 1;
                expected.pending += 1;
            },
            .taken => {
                round_totals.taken += 1;
                try check_taken(format, direct, writer, output, &expected, &drawn, index, &round_totals);
            },
        }
    }
    if (expected.position != output.len) return error.OutputHasMore;
    if (expected.pending != context.ring.producer.dropped + context.ring.consumer.dropped) return error.CountDiffers;
    if (context.round.holds_all and round_totals.dropped_by_ring > 0) return error.DroppedWithSpace;
    totals.add(&round_totals);
}

/// A record whose level is `.always` is never off. In a round whose level stays, a record is off
/// when the level does not keep it, and only then.
fn check_level(round: *const Round, level: log.Level, outcome: Outcome) !void {
    if (level == .always and outcome == .off) return error.AlwaysOff;
    const fixed = round.level orelse return;
    if (fixed.keeps(level) == (outcome == .off)) return error.LevelDiffers;
}

/// Requires the output to hold the record of dropped records, when records dropped, and then the
/// record `index`, unless it is longer than the drain's empty buffer.
fn check_taken(
    comptime format: log.Format,
    direct: *Tested(format),
    writer: *std.Io.Writer,
    output: []const u8,
    expected: *Expected,
    drawn: *const Drawn,
    index: usize,
    totals: *Totals,
) !void {
    if (expected.pending > 0) {
        const stamp: log.Stamp = .{ .time = draw.stamp(index).time };
        writer.end = 0;
        direct.warn(&stamp, "dropped", .{ .records = expected.pending });
        try expect_at(output, expected, writer.buffered());
        expected.pending = 0;
        totals.dropped_records += 1;
    }
    const record = formatted(Tested(format), direct, writer, drawn, index) orelse {
        totals.dropped_by_drain += 1;
        expected.pending = 1;
        return;
    };
    try expect_at(output, expected, record);
}

fn expect_at(output: []const u8, expected: *Expected, bytes: []const u8) !void {
    const rest = output[expected.position..];
    if (!std.mem.startsWith(u8, rest, bytes)) {
        const shown = rest[0..@min(rest.len, bytes.len)];
        std.debug.print("log_ring_check: expected {f}\nlog_ring_check: drained  {f}\n", .{ std.zig.fmtString(bytes), std.zig.fmtString(shown) });
        return error.BytesDiffer;
    }
    expected.position += bytes.len;
}

/// Runs the round of `seed` in its drawn format.
fn run_seed(gpa: std.mem.Allocator, seed: u64, totals: *Totals) !void {
    const round: Round = .draw(seed);
    switch (round.format) {
        inline else => |format| try run_round(format, gpa, &round, totals),
    }
}

fn usage() noreturn {
    std.debug.print("usage: log_ring_check [first seed [rounds]]\n", .{});
    std.process.exit(2);
}

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    const arguments_max = 3;
    if (args.len > arguments_max) usage();
    const first: u64 = if (args.len > 1) std.fmt.parseInt(u64, args[1], 10) catch usage() else 0;
    const rounds: u64 = if (args.len > 2) std.fmt.parseInt(u64, args[2], 10) catch usage() else rounds_default;
    var totals: Totals = .{};
    for (0..rounds) |offset| {
        const seed = first + offset;
        run_seed(init.gpa, seed, &totals) catch |failure| {
            std.debug.print("log_ring_check: seed {d}: {s}\n", .{ seed, @errorName(failure) });
            std.process.exit(1);
        };
    }
    std.debug.print("log_ring_check: {d} rounds, ThreadSanitizer {s}: {d} records the ring took, {d} it dropped, {d} the drain dropped, {d} off, {d} records of dropped records\n", .{
        totals.rounds,
        if (builtin.sanitize_thread) "on" else "off",
        totals.taken,
        totals.dropped_by_ring,
        totals.dropped_by_drain,
        totals.off,
        totals.dropped_records,
    });
}

test {
    _ = draw;
}
