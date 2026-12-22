//! The trace of the ring under load, for the demo of decision 91 as amended on 2026-12-07 (design
//! §8 step 48). Each strategy logs three phases, one after the other:
//! 1. A steady load: `steady_bodies` bodies that gzip decodes, with one record after each, as in
//!    decision 91's loop.
//! 2. A burst: `burst_records` records with nothing between them, more than the ring holds.
//! 3. The steady load again, while the drain thread empties the ring.
//!
//! A point of the trace notes the time since the start, after a given number of records. For the
//! capture, it also notes the bytes that the ring holds and the records that dropped. Each strategy
//! runs `timing.run_count` times, interleaved with the other strategies, and the table gives the
//! run of the median total time.

const std = @import("std");
const assert = std.debug.assert;
const log = @import("log");
const timing = @import("timing");
const strategies = @import("log_strategies.zig");

/// The strategies of the trace: a capture, and the baselines of the demo, `into a buffer` and
/// `std.log`. A program whose logger has a writer flushes it, so `flush each record` runs too, and
/// so does `flush when full`, which writes many records at once (decision 91 as amended on
/// 2026-12-07 and on 2026-12-08).
const trace_strategies = [_]strategies.Strategy{ .capture, .into_buffer, .flush_each, .flush_full, .std_log };

/// The place of the capture in `trace_strategies`.
const capture_index = 0;

comptime {
    assert(trace_strategies[capture_index] == .capture);
}

/// The bodies of each steady phase: 16 passes over a row of 64 bodies.
const steady_bodies = 1024;

/// The bodies between two points of a steady phase.
const steady_step = 64;

/// The records of the burst, as the owner ruled: more than the ring of 1 MiB holds, so the ring
/// fills and records drop (decision 91 as amended on 2026-12-07).
const burst_records = 8_192;

/// The records between two points of the burst.
const burst_step = 512;

/// The pause of the drain thread when the ring is empty: a timer of a millisecond.
const drain_pause_microseconds = 1000;

/// The pause between two checks that the ring is empty, before a run of the capture.
const empty_check_microseconds = 100;

/// The checks before a run of the capture gives up: a second of pauses.
const empty_checks_max = 10_000;

const bytes_per_kibibyte = 1024;

const Phase = enum { steady, burst, after };

const phase_names = [_][]const u8{ "steady", "burst", "steady again" };

const steady_points = steady_bodies / steady_step;
const burst_points = burst_records / burst_step;

/// The point at the start, then the points of each phase.
const point_count = 1 + steady_points + burst_points + steady_points;

comptime {
    assert(steady_bodies % steady_step == 0);
    assert(burst_records % burst_step == 0);
    assert(phase_names.len == @typeInfo(Phase).@"enum".field_names.len);
    assert(records_at(0) == 0);
    assert(records_at(steady_points + 1) == steady_bodies + burst_step);
    assert(records_at(point_count - 1) == 2 * steady_bodies + burst_records);
}

/// One point of a trace.
const Point = struct {
    nanoseconds: u64,
    /// The bytes of the records that the ring holds.
    ring_bytes: u64,
    /// The records that dropped since the start of the run.
    dropped: u64,
};

const Run = [point_count]Point;

/// The work of each phase: the bodies of a row of decision 91's loop, and the loggers of the
/// strategies.
pub const Load = struct {
    loggers: *strategies.Loggers,
    decode: strategies.Decode,
    streams: []const []const u8,
    path: []const u8,
};

/// Notes the points of one run.
const Recorder = struct {
    io: std.Io,
    start: std.Io.Timestamp,
    ring: *const log.Ring,
    points: *Run,
    next: usize = 0,
    dropped: u64 = 0,

    fn mark(recorder: *Recorder) void {
        const elapsed = recorder.start.durationTo(std.Io.Timestamp.now(recorder.io, .awake)).nanoseconds;
        const producer = recorder.ring.producer.index.load(.monotonic);
        const consumer = recorder.ring.consumer.index.load(.monotonic);
        const ring_bytes = producer -% consumer;
        assert(ring_bytes <= recorder.ring.producer.storage.len);
        recorder.points[recorder.next] = .{ .nanoseconds = @intCast(elapsed), .ring_bytes = ring_bytes, .dropped = recorder.dropped };
        recorder.next += 1;
    }
};

/// The three phases of a strategy.
fn Trace(comptime strategy: strategies.Strategy) type {
    return struct {
        fn run(load: *const Load, recorder: *Recorder) void {
            recorder.mark();
            steady(load, recorder);
            burst(load, recorder);
            steady(load, recorder);
            assert(recorder.next == point_count);
        }

        fn steady(load: *const Load, recorder: *Recorder) void {
            for (0..steady_bodies) |body| {
                const stream = load.streams[body % load.streams.len];
                const written = @call(.never_inline, strategies.Decode.run, .{ &load.decode, stream }) orelse unreachable;
                log_one(load, recorder, &strategies.record_at(load.path, written, body));
                if ((body + 1) % steady_step == 0) recorder.mark();
            }
        }

        fn burst(load: *const Load, recorder: *Recorder) void {
            for (0..burst_records) |index| {
                log_one(load, recorder, &strategies.record_at(load.path, index, index));
                if ((index + 1) % burst_step == 0) recorder.mark();
            }
        }

        inline fn log_one(load: *const Load, recorder: *Recorder, record: *const strategies.Record) void {
            strategies.log_one(strategy, load.loggers, &load.loggers.loop_capture, record);
            // After a capture, the ring's count of drops is 0 when the ring took the record.
            if (strategy == .capture) recorder.dropped += @intFromBool(load.loggers.drained.producer.dropped != 0);
        }
    };
}

/// Waits until the drain thread empties the ring, so each run of the capture starts with an empty
/// ring.
fn wait_empty(io: std.Io, ring: *const log.Ring) error{RingStaysFull}!void {
    for (0..empty_checks_max) |_| {
        if (ring.producer.index.load(.monotonic) == ring.consumer.index.load(.monotonic)) return;
        io.sleep(.fromMicroseconds(empty_check_microseconds), .awake) catch {};
    }
    return error.RingStaysFull;
}

/// Runs each strategy `timing.run_count` times, interleaved, with the drain thread running and
/// stderr at /dev/null. `cores` are the cores of the process, read before the thread that logs took
/// one.
fn trace_runs(io: std.Io, load: *const Load, sink: std.c.fd_t, cores: strategies.Cores, runs: *[trace_strategies.len][timing.run_count]Run) !void {
    // On Linux the drain thread needs a CPU of its own: on the CPU of the thread that logs, each
    // pass of the drain would delay the captures.
    if (cores.logging != null and cores.drain == null) return error.TraceNeedsTwoCores;
    const loggers = load.loggers;
    loggers.drain_pause_microseconds.store(drain_pause_microseconds, .monotonic);
    var drainer: strategies.Drainer = .{ .loggers = loggers, .sink = sink, .core = cores.drain, .io = io };
    {
        const thread = try std.Thread.spawn(.{}, strategies.Drainer.run, .{&drainer});
        defer thread.join();
        defer drainer.done.store(true, .release);
        const quiet = try strategies.Quiet.begin(sink);
        defer quiet.end();
        for (0..timing.run_count) |run_index| {
            inline for (trace_strategies, 0..) |strategy, strategy_index| {
                try wait_empty(io, &loggers.drained);
                var recorder: Recorder = .{ .io = io, .start = .now(io, .awake), .ring = &loggers.drained, .points = &runs[strategy_index][run_index] };
                Trace(strategy).run(load, &recorder);
            }
        }
    }
    try check_drops(&drainer, &runs[capture_index]);
}

/// Refuses a trace whose drops disagree with the drain: the drain must write each capture that the
/// ring took, and the trace must count each other capture as dropped.
fn check_drops(drainer: *const strategies.Drainer, capture_runs: *const [timing.run_count]Run) error{TraceDisagrees}!void {
    var dropped: u64 = 0;
    for (capture_runs) |run| dropped += run[point_count - 1].dropped;
    const captures: u64 = timing.run_count * records_at(point_count - 1);
    const drained = drainer.lines - drainer.drop_records;
    if (drained + dropped == captures) return;
    std.debug.print("bench-log: the trace captured {d} records, the drain wrote {d}, and {d} dropped\n", .{ captures, drained, dropped });
    return error.TraceDisagrees;
}

fn total(run: *const Run) u64 {
    return run[point_count - 1].nanoseconds;
}

fn total_less(strategy_runs: *const [timing.run_count]Run, first: usize, second: usize) bool {
    return total(&strategy_runs[first]) < total(&strategy_runs[second]);
}

/// The run of a strategy whose total time is the median of its runs.
fn median_run(strategy_runs: *const [timing.run_count]Run) *const Run {
    var order: [timing.run_count]usize = undefined;
    for (&order, 0..) |*slot, index| slot.* = index;
    std.mem.sort(usize, &order, strategy_runs, total_less);
    const median = &strategy_runs[order[timing.run_count / 2]];
    // Half of the other runs, at most, take less time, and half, at most, take more.
    var less: usize = 0;
    var more: usize = 0;
    for (strategy_runs) |*run| {
        less += @intFromBool(total(run) < total(median));
        more += @intFromBool(total(run) > total(median));
    }
    assert(less <= timing.run_count / 2 and more <= timing.run_count / 2);
    return median;
}

/// The phase of the point at `point`: the point at the start belongs to the first phase.
fn phase_at(point: usize) Phase {
    if (point <= steady_points) return .steady;
    if (point <= steady_points + burst_points) return .burst;
    return .after;
}

/// The records of each strategy before the point at `point`.
fn records_at(point: usize) usize {
    return switch (phase_at(point)) {
        .steady => point * steady_step,
        .burst => steady_bodies + (point - steady_points) * burst_step,
        .after => steady_bodies + burst_records + (point - steady_points - burst_points) * steady_step,
    };
}

fn milliseconds(nanoseconds: u64) f64 {
    return @as(f64, @floatFromInt(nanoseconds)) / std.time.ns_per_ms;
}

/// Prints the trace of each strategy: a row for each point, with the time of each strategy since
/// its start.
pub fn report(arena: std.mem.Allocator, io: std.Io, out: *std.Io.Writer, load: *const Load, sink: std.c.fd_t, cores: strategies.Cores) !void {
    const runs = try arena.create([trace_strategies.len][timing.run_count]Run);
    try trace_runs(io, load, sink, cores, runs);
    var chosen: [trace_strategies.len]*const Run = undefined;
    for (&chosen, runs) |*run, *strategy_runs| run.* = median_run(strategy_runs);
    const ring_kibibytes = load.loggers.drained.producer.storage.len / bytes_per_kibibyte;
    try out.print("## The ring under load: a trace of {s}\n\n", .{load.path});
    try out.print("Each strategy logs one record for each of {d} bodies that gzip decodes, then {d} records with nothing between them, then {d} bodies again. Each row is a point of the trace, after the records of its row. Each time is ms since the start of the run whose total time is the median of {d}. The capture's ring holds {d} KiB, and its drain thread pauses for 1 ms when the ring is empty. `ring KiB` is what the ring holds, and `dropped` counts the captures that dropped since the start.\n\n", .{ steady_bodies, burst_records, steady_bodies, timing.run_count, ring_kibibytes });
    try out.print("| Phase | Records | capture, ms | ring KiB | dropped |", .{});
    for (trace_strategies[capture_index + 1 ..]) |strategy| try out.print(" {s}, ms |", .{strategies.strategy_names[@backingInt(strategy)]});
    try out.print("\n|---|---:|---:|---:|---:|", .{});
    for (trace_strategies[capture_index + 1 ..]) |_| try out.print("---:|", .{});
    try out.print("\n", .{});
    for (0..point_count) |point| {
        const capture = chosen[capture_index][point];
        const ring_kib = @as(f64, @floatFromInt(capture.ring_bytes)) / bytes_per_kibibyte;
        try out.print("| {s} | {d} | {d:.3} | {d:.1} | {d} |", .{ phase_names[@backingInt(phase_at(point))], records_at(point), milliseconds(capture.nanoseconds), ring_kib, capture.dropped });
        for (chosen[capture_index + 1 ..]) |run| try out.print(" {d:.3} |", .{milliseconds(run[point].nanoseconds)});
        try out.print("\n", .{});
    }
    try out.print("\n", .{});
    try out.flush();
}
