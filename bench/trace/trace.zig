//! `zig build bench-trace -Doracles`: what a span of the `trace` module costs the thread that makes
//! it, and what it costs the thread that encodes it (decision 100, design §8 step 65). It prints
//! four tables:
//!
//! 1. The start and the end of one span, for each strategy of `Strategy`, beside a capture of
//!    `stdx.log` with the same four values. Each run starts with an empty ring that holds all its
//!    spans, so none drops, and no thread drains it.
//! 2. The same with the two reads of the clock that a program makes for a span, and those two reads
//!    alone.
//! 3. The drain: a `Batch` that takes and encodes the spans of a full ring, with the bytes of each
//!    span in the ring's record and in the request.
//! 4. The rows of table 2 again, in a second program that links libc. Zig 0.16's std finds the
//!    vDSO's clock by the table `DT_HASH`, which an arm64 kernel need not have, and else makes a
//!    system call. libc finds it by `DT_GNU_HASH`. The first program links no libc, because libc's
//!    `memcpy` would take the place of the one that the other rows time.
//!
//! Each number is the median of `timing.run_count` runs with the spread. Every strategy runs in each
//! round, from one place later than the round before (decision 20).

const builtin = @import("builtin");
const std = @import("std");
const assert = std.debug.assert;
const log = @import("log");
const timing = @import("timing");
const trace = @import("trace");

/// The spans of one run of a strategy.
const spans_per_run = 4096;

/// The most bytes of a record of four attributes, in a ring and in a request.
const span_len_max = 256;

const ring_len = spans_per_run * span_len_max;
const body_len = ring_len;

const Query = trace.Span(.{ .scope = .{ .name = "bench" }, .name = "query", .kind = .client });
const Logger = log.Logger(.{ .level = .info });

/// The values of the attributes, which the program reads at run time, so a span copies each one.
var status: u16 = 200;
var path: []const u8 = "/api/orders";
var bytes: u64 = 1536;
var cached: bool = true;

const Strategy = enum {
    no_call,
    off,
    unsampled,
    recorded,
    recorded_root,
    recorded_4,
    log_capture_4,
    clock,
    recorded_4_clock,

    fn title(strategy: Strategy) []const u8 {
        return switch (strategy) {
            .no_call => "no call",
            .off => "a tracer with no storage",
            .unsampled => "a span of a trace that is not sampled",
            .recorded => "a child span, no attributes",
            .recorded_root => "a span that starts a trace, no attributes",
            .recorded_4 => "a child span, 4 attributes and a constant one",
            .log_capture_4 => "a capture of `stdx.log`, 4 fields",
            .clock => "two reads of the clock alone",
            .recorded_4_clock => "a child span, 4 attributes, and its two reads of the clock",
        };
    }
};

const strategies = std.enums.values(Strategy);

/// The strategies of the program that links libc: those that read the clock.
const clock_strategies = [_]Strategy{ .clock, .recorded_4_clock };

/// The state of one strategy. Each has a ring of its own.
const Bench = struct {
    io: std.Io,
    storage: []align(trace.constants.record_align) u8,
    log_storage: []align(log.constants.record_align) u8,
    tracer: trace.Tracer,
    parent: trace.Context,
    ring: log.Ring,
    logger: Logger,

    fn init(bench: *Bench, arena: std.mem.Allocator, io: std.Io) !void {
        bench.io = io;
        bench.storage = try arena.alignedAlloc(u8, .fromByteUnits(trace.constants.record_align), ring_len);
        bench.log_storage = try arena.alignedAlloc(u8, .fromByteUnits(log.constants.record_align), ring_len);
        @memset(bench.storage, 0);
        @memset(bench.log_storage, 0);
        bench.start(.recorded);
    }

    fn start(bench: *Bench, comptime strategy: Strategy) void {
        const random = "0123456789abcdefghijklmn";
        bench.tracer.init(if (strategy == .off) &.{} else bench.storage, random, &.{
            .sampling = if (strategy == .unsampled) .never else .always,
        });
        bench.parent = bench.tracer.new_context(null);
        bench.ring.init(bench.log_storage);
        bench.logger.init(.{ .ring = &bench.ring }, &.{});
    }

    fn run(comptime strategy: Strategy) fn (*const anyopaque) void {
        return struct {
            fn run_once(context: *const anyopaque) void {
                const bench: *Bench = @ptrCast(@alignCast(@constCast(context)));
                bench.start(strategy);
                for (0..spans_per_run) |index| bench.one(strategy, index);
                assert(bench.tracer.dropped_spans() == 0);
            }
        }.run_once;
    }

    inline fn one(bench: *Bench, comptime strategy: Strategy, index: u64) void {
        std.mem.doNotOptimizeAway(index);
        switch (strategy) {
            .no_call => {},
            .off, .unsampled, .recorded => bench.span(&bench.parent, index, index + 1, .{}),
            .recorded_root => bench.span(null, index, index + 1, .{}),
            .recorded_4 => bench.span(&bench.parent, index, index + 1, attributes()),
            .log_capture_4 => bench.logger.info(&.{}, "query", .{ .status = status, .path = path, .bytes = bytes, .cached = cached }),
            .clock => for (0..2) |_| std.mem.doNotOptimizeAway(bench.now()),
            .recorded_4_clock => bench.span_with_clock(),
        }
    }

    fn attributes() @TypeOf(.{ .@"db.system.name" = "postgresql", .status = status, .path = path, .bytes = bytes, .cached = cached }) {
        return .{ .status = status, .path = path, .bytes = bytes, .cached = cached };
    }

    inline fn span(bench: *Bench, parent: ?*const trace.Context, started: u64, ended: u64, values: anytype) void {
        var query: Query = .start(&bench.tracer, parent, started);
        // The operation of a program would run here, and could read the span.
        std.mem.doNotOptimizeAway(&query);
        query.end(&.{ .time = ended }, values);
    }

    inline fn span_with_clock(bench: *Bench) void {
        var query: Query = .start(&bench.tracer, &bench.parent, bench.now());
        std.mem.doNotOptimizeAway(&query);
        query.end(&.{ .time = bench.now() }, attributes());
    }

    fn now(bench: *const Bench) u64 {
        return @intCast(std.Io.Clock.awake.now(bench.io).nanoseconds);
    }
};

/// The drain of a full ring: each run takes the same spans again.
const Drain = struct {
    bench: *Bench,
    body: []u8,
    body_used: usize = 0,

    fn run_once(context: *const anyopaque) void {
        const drain: *Drain = @ptrCast(@alignCast(@constCast(context)));
        drain.bench.tracer.consumer.index.store(0, .monotonic);
        var batch: trace.Batch = undefined;
        batch.init(drain.body, "") catch unreachable;
        assert(batch.take(&drain.bench.tracer) == .all);
        assert(batch.spans == spans_per_run);
        drain.body_used = batch.finish().?.len;
    }
};

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var out_buffer: [4096]u8 = undefined;
    var stdout = std.Io.File.stdout().writerStreaming(init.io, &out_buffer);
    const out = &stdout.interface;
    if (builtin.link_libc) {
        try out.writeAll("\n## One span in a program that links libc, ns\n\nlibc reads the clock with no system call. ");
        try report_calls(arena, init.io, out, &clock_strategies);
    } else {
        try out.writeAll("## One span on the thread that makes it, ns\n\n");
        try report_calls(arena, init.io, out, strategies);
        try report_drain(arena, init.io, out);
    }
    try out.flush();
}

/// Times each of `timed`, and prints the cost of one span of each.
fn report_calls(arena: std.mem.Allocator, io: std.Io, out: *std.Io.Writer, comptime timed: []const Strategy) !void {
    var operations: [timed.len]timing.Operation = undefined;
    inline for (timed, &operations) |strategy, *operation| {
        const bench = try arena.create(Bench);
        try bench.init(arena, io);
        operation.* = .{ .context = bench, .run_once = Bench.run(strategy) };
    }
    var runs: [timed.len][timing.run_count]f64 = undefined;
    timing.time_rotated(io, &operations, &runs, timed.len);
    try out.print("The start and the end of {d} spans a run, with nothing between them. No span drops, and no thread drains the ring.\n\n", .{spans_per_run});
    try out.writeAll("| Strategy | ns |\n| --- | --- |\n");
    for (timed, runs) |strategy, strategy_runs| {
        const summary = timing.summarize(strategy_runs);
        try out.print("| {s} | {d:.1} ± {d:.1}% |\n", .{ strategy.title(), summary.median / spans_per_run, summary.spread * 100 });
    }
}

/// Times the drain of spans with no attribute and with four, and prints the cost of one span.
fn report_drain(arena: std.mem.Allocator, io: std.Io, out: *std.Io.Writer) !void {
    const filled = [_]Strategy{ .recorded, .recorded_4 };
    var drains: [filled.len]Drain = undefined;
    var operations: [filled.len]timing.Operation = undefined;
    inline for (filled, &drains, &operations) |strategy, *drain, *operation| {
        const bench = try arena.create(Bench);
        try bench.init(arena, io);
        Bench.run(strategy)(bench);
        drain.* = .{ .bench = bench, .body = try arena.alloc(u8, body_len) };
        @memset(drain.body, 0);
        operation.* = .{ .context = drain, .run_once = Drain.run_once };
    }
    var runs: [filled.len][timing.run_count]f64 = undefined;
    timing.time_rotated(io, &operations, &runs, filled.len);
    try out.print("\n## One span on the thread that encodes it, ns\n\nOne `Batch` takes {d} spans.\n\n", .{spans_per_run});
    try out.writeAll("| Spans | ns | Bytes in the ring | Bytes in the request |\n| --- | --- | --- | --- |\n");
    for (filled, &drains, runs) |strategy, *drain, drain_runs| {
        const summary = timing.summarize(drain_runs);
        const ring_used = drain.bench.tracer.producer.index.load(.monotonic);
        try out.print("| {s} | {d:.1} ± {d:.1}% | {d} | {d} |\n", .{ strategy.title(), summary.median / spans_per_run, summary.spread * 100, ring_used / spans_per_run, drain.body_used / spans_per_run });
    }
}
