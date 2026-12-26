//! `zig build trace-ring-check`: design §8 step 65's check of a tracer's ring across threads
//! (decision 100). `src/` starts no thread, so the check lives in `tools/`.
//!
//! Each round draws its spans and the length of its ring from a seed. Two threads run at the same
//! time:
//! - a producer ends each span, and notes whether the ring took it or dropped it;
//! - a consumer takes the spans into batches, and reads each batch with the reader of the tests of
//!   `trace`. It requires each span to hold the values that its index draws.
//!
//! After the threads end, the check reads the notes. The consumer must have read each span that the
//! ring took, in order, but for a span that no batch can hold. `dropped_spans` must give the exact
//! count of the others. A span that drops while the ring had space fails the check.
//!
//! On Linux, the build adds ThreadSanitizer. It reports each read that no acquire orders after its
//! write.

const std = @import("std");
const builtin = @import("builtin");
const trace = @import("trace");
const otlp_reader = @import("otlp_reader");

const rounds_default = 64;

/// The most passes of the consumer. Each pass yields its core, so a run never comes near this bound.
const passes_max = 1 << 32;

/// The spans of a round.
const spans_per_round = 4096;

/// The rings of the rounds hold `storage_len_min` bytes, shifted left by a number below this one.
const storage_shifts = 4;

/// Most texts are short. One in `long_odds` can be longer than a batch.
const short_text_max = 200;
const long_text_max = trace.constants.batch_len_min + 100;
const long_odds = 16;

/// The bytes of a batch that a span needs besides its text: 200 at most, by the fields below.
const batch_overhead_max = 200;

/// The bytes of a record besides its text, and the free bytes of a ring that take any drawn span:
/// twice the most bytes of a record, which covers those that the producer skips.
const record_overhead_max = 200;
const free_bytes_for_any = 2 * (long_text_max + record_overhead_max);

const Span = trace.Span(.{ .scope = .{ .name = "check" }, .name = "span" });
const Other = trace.Span(.{ .scope = .{ .name = "other" }, .name = "other" });

/// What the seed and the index of a span decide.
const Drawn = struct {
    text: []const u8,
    other: bool,
    number: ?u32,

    fn draw(seed: u64, index: usize, buffer: *[long_text_max]u8) Drawn {
        var prng: std.Random.DefaultPrng = .init(seed << @bitSizeOf(u16) ^ index);
        const random = prng.random();
        const text_len_max: usize = if (random.uintLessThan(u32, long_odds) == 0) long_text_max else short_text_max;
        const text = buffer[0..random.uintAtMost(usize, text_len_max)];
        for (text) |*byte| byte.* = random.intRangeAtMost(u8, 'a', 'z');
        return .{ .text = text, .other = random.boolean(), .number = if (random.boolean()) random.int(u32) else null };
    }
};

/// The state that the two threads of a round share.
const Round = struct {
    seed: u64,
    tracer: trace.Tracer,
    /// Whether the ring took each span. Only the producer writes it until it ends.
    taken: [spans_per_round]bool,
    /// The indexes of the spans that the consumer read. Only the consumer writes them until it ends.
    read: [spans_per_round]usize,
    read_len: usize,
    failure: ?anyerror,
    /// The spans that dropped when the ring had `free_bytes_for_any` bytes free before the call.
    wrong_drops: usize,
    /// The producer stores it with release order after its last span.
    done: std.atomic.Value(bool),
    body: [trace.constants.batch_len_min]u8,
    request: otlp_reader.Request,

    fn produce(round: *Round) void {
        for (&round.taken, 0..) |*taken, index| {
            const producer = &round.tracer.producer;
            const before = producer.index.load(.monotonic);
            // The consumer's index only grows, so the call sees this much space or more. The load
            // orders nothing, so ThreadSanitizer still sees a load of `trace` that orders too little.
            const free_bytes = producer.storage.len - (before -% round.tracer.consumer.index.load(.monotonic));
            round.end_span(index);
            taken.* = producer.index.load(.monotonic) != before;
            if (!taken.* and free_bytes >= free_bytes_for_any) round.wrong_drops += 1;
        }
        round.done.store(true, .release);
    }

    fn end_span(round: *Round, index: usize) void {
        var buffer: [long_text_max]u8 = undefined;
        const drawn: Drawn = .draw(round.seed, index, &buffer);
        const attributes = .{ .index = index, .text = drawn.text, .number = drawn.number };
        if (drawn.other) {
            var span: Other = .start(&round.tracer, null, index);
            span.end(&.{ .time = index + 1 }, attributes);
        } else {
            var span: Span = .start(&round.tracer, null, index);
            span.end(&.{ .time = index + 1 }, attributes);
        }
        // The ring holds copies: what the producer writes here must not reach the consumer.
        @memset(&buffer, '!');
    }

    fn consume(round: *Round) void {
        for (0..passes_max) |_| {
            const done = round.done.load(.acquire);
            const left = round.take_batch() catch |failure| {
                round.failure = failure;
                return;
            };
            if (done and left == .all) return;
            if (left == .all) std.Thread.yield() catch {};
        } else @panic("trace_ring_check: the consumer did not end");
    }

    fn take_batch(round: *Round) !trace.Taken {
        var batch: trace.Batch = undefined;
        try batch.init(&round.body, "");
        const left = batch.take(&round.tracer);
        const body = batch.finish() orelse return left;
        try otlp_reader.read(&round.request, body);
        for (round.request.spans[0..round.request.len]) |*span| try round.check_span(span);
        return left;
    }

    fn check_span(round: *Round, span: *const otlp_reader.Span) !void {
        const index: usize = @intCast(((try span.attributes.get("index")) orelse return error.NoIndex).integer);
        if (index >= spans_per_round or round.read_len == spans_per_round) return error.IndexDiffers;
        var buffer: [long_text_max]u8 = undefined;
        const drawn: Drawn = .draw(round.seed, index, &buffer);
        const text = ((try span.attributes.get("text")) orelse return error.NoText).string;
        if (!std.mem.eql(u8, drawn.text, text)) return error.TextDiffers;
        const number: ?i64 = if (try span.attributes.get("number")) |value| value.integer else null;
        if (number != if (drawn.number) |drawn_number| @as(i64, drawn_number) else null) return error.NumberDiffers;
        if (!std.mem.eql(u8, if (drawn.other) "other" else "check", span.scope)) return error.ScopeDiffers;
        if (span.start != index or span.end != index + 1) return error.TimeDiffers;
        round.read[round.read_len] = index;
        round.read_len += 1;
    }

    /// Requires the spans that the consumer read to be those that the ring took, in order.
    fn check(round: *const Round, totals: *Totals) !void {
        if (round.failure) |failure| return failure;
        if (round.wrong_drops > 0) return error.DroppedWithSpace;
        var position: usize = 0;
        var dropped: u64 = 0;
        for (round.taken, 0..) |taken, index| {
            const read = position < round.read_len and round.read[position] == index;
            position += @intFromBool(read);
            dropped += @intFromBool(!read);
            totals.dropped_by_ring += @intFromBool(!taken);
            totals.dropped_by_batch += @intFromBool(taken and !read);
            if (read and !taken) return error.ReadNotTaken;
            if (taken and !read and round.fits_batch(index)) return error.SpanLost;
        }
        if (position != round.read_len) return error.OrderDiffers;
        if (dropped != round.tracer.dropped_spans()) return error.CountDiffers;
        totals.read += position;
    }

    fn fits_batch(round: *const Round, index: usize) bool {
        var buffer: [long_text_max]u8 = undefined;
        return Drawn.draw(round.seed, index, &buffer).text.len + batch_overhead_max <= round.body.len;
    }
};

/// The counts of a run, which the last line prints.
const Totals = struct { read: usize = 0, dropped_by_ring: usize = 0, dropped_by_batch: usize = 0 };

fn run_seed(gpa: std.mem.Allocator, round: *Round, seed: u64, totals: *Totals) !void {
    var prng: std.Random.DefaultPrng = .init(seed);
    const random = prng.random();
    const storage_len = @as(usize, trace.constants.storage_len_min) << random.uintLessThan(u6, storage_shifts);
    const storage = try gpa.alignedAlloc(u8, .fromByteUnits(trace.constants.record_align), storage_len);
    defer gpa.free(storage);
    var random_bytes: [trace.constants.random_len]u8 = undefined;
    random.bytes(&random_bytes);
    round.seed = seed;
    round.tracer.init(storage, &random_bytes, &.{ .value_len_max = long_text_max });
    round.read_len = 0;
    round.failure = null;
    round.wrong_drops = 0;
    round.done = .init(false);
    const consumer = try std.Thread.spawn(.{}, Round.consume, .{round});
    round.produce();
    consumer.join();
    try round.check(totals);
}

fn usage() noreturn {
    std.debug.print("usage: trace_ring_check [first seed [rounds]]\n", .{});
    std.process.exit(2);
}

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    const arguments_max = 3;
    if (args.len > arguments_max) usage();
    const first: u64 = if (args.len > 1) std.fmt.parseInt(u64, args[1], 10) catch usage() else 0;
    const rounds: u64 = if (args.len > 2) std.fmt.parseInt(u64, args[2], 10) catch usage() else rounds_default;
    const round = try init.gpa.create(Round);
    defer init.gpa.destroy(round);
    var totals: Totals = .{};
    for (0..rounds) |offset| {
        run_seed(init.gpa, round, first + offset, &totals) catch |failure| {
            std.debug.print("trace_ring_check: seed {d}: {s}\n", .{ first + offset, @errorName(failure) });
            std.process.exit(1);
        };
    }
    std.debug.print("trace_ring_check: {d} rounds, ThreadSanitizer {s}: {d} spans read, {d} the ring dropped, {d} the batch dropped\n", .{
        rounds,
        if (builtin.sanitize_thread) "on" else "off",
        totals.read,
        totals.dropped_by_ring,
        totals.dropped_by_batch,
    });
}
