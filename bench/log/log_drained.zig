//! A capture while a drain thread empties the ring, and the drain thread's CPU time for each
//! record (decision 91 as amended on 2026-12-07, design §8 step 53).
//!
//! The table of one record alone starts its ring anew after each 64 records. So a capture there
//! writes the same 16 KiB in L1, and no other core reads those lines. Here the captures go into the
//! ring of 1 MiB of decision 91's loop, which a drain thread empties from another core. So a line
//! of the ring that the drain read goes back to the core that logs when a capture writes it again.
//!
//! A drain takes more time for a record than a capture takes. So captures with nothing between
//! them fill the ring, and records drop. Each run captures `run_captures` records in bursts, of
//! the records that its column names. Before each burst, the thread that logs waits until the ring
//! is empty. So each wake of the drain finds about one burst. The clock times each burst, and not
//! the wait. The control, `capture, no drain`, starts a ring anew before each burst of 64 records,
//! as the table of one record alone does, and the clock times it the same way.
//!
//! Each run of a column with a drain starts a drain thread of its own. The drain thread reads its
//! CPU clock when it starts and when it stops. Its CPU time over the records that it wrote is its
//! CPU time for each record: the format, the `write` to /dev/null, and each wake from a pause. The
//! records of a burst share each wake, so a burst of 1,024 records shows a wake's share of the cost
//! (decision 91 as amended again on 2026-12-07).

const std = @import("std");
const assert = std.debug.assert;
const log = @import("log");
const timing = @import("timing");
const strategies = @import("log_strategies.zig");

/// The records of each run of a column: 512 bursts of 64, or 32 bursts of 1,024.
const run_captures = 1 << 15;

/// The records of the long burst, which each wake of the drain finds in its column.
const long_burst_records = 1024;

/// The path of each record, as in the table of one record alone.
const path = "/api/orders";

/// A column of the table: a capture with no drain, or with a drain that pauses for the time that
/// the column names when the ring is empty. Each burst holds `burst_records` records.
const Column = struct {
    name: []const u8,
    burst_records: usize,
    drain_pause_microseconds: ?u32,
};

const columns = [_]Column{
    .{ .name = "capture, no drain", .burst_records = strategies.alone_records, .drain_pause_microseconds = null },
    .{ .name = "capture, drain each 1 ms", .burst_records = strategies.alone_records, .drain_pause_microseconds = strategies.drain_pause_long_microseconds },
    .{ .name = "capture, drain each 100 µs", .burst_records = strategies.alone_records, .drain_pause_microseconds = strategies.drain_pause_short_microseconds },
    .{ .name = "capture of 1,024, drain each 1 ms", .burst_records = long_burst_records, .drain_pause_microseconds = strategies.drain_pause_long_microseconds },
};

/// The place of the control in `columns`.
const control_index = 0;

comptime {
    // The control's ring holds a burst of the table of one record alone.
    assert(columns[control_index].drain_pause_microseconds == null);
    assert(columns[control_index].burst_records == strategies.alone_records);
    for (columns) |column| assert(run_captures % column.burst_records == 0);
    // The ring of the loop holds a burst of each column with a drain.
    for (columns[control_index + 1 ..]) |column| {
        assert(column.drain_pause_microseconds != null);
        assert(column.burst_records * strategies.capture_len_max <= strategies.drained_ring_len);
    }
}

/// The time between two reads of the ring's indices while the thread that logs waits. Each read
/// moves the line of the consumer's index from the drain's core, so the wait reads it seldom.
const empty_check_nanoseconds = 2 * std.time.ns_per_us;

/// The checks before a wait gives up: a second of checks.
const empty_checks_max = std.time.ns_per_s / empty_check_nanoseconds;

/// The most reads of the clock in one check.
const check_spins_max = 1 << 20;

const bytes_per_kibibyte = 1024;

/// What one run of a column measured.
const Run = struct {
    /// The ns of each capture, from the clock around each burst.
    capture_nanoseconds: f64,
    /// The drain thread's CPU ns for each record that it wrote: 0 for the control.
    drain_cpu_nanoseconds: f64,
    /// The records that each pass of the drain with a record wrote: 0 for the control.
    wake_records: f64,
    /// The records of dropped records that the drain thread wrote.
    drop_records: u64,
};

/// Spins on the clock for `nanoseconds`, with no read of the ring.
fn spin(io: std.Io, nanoseconds: i96) void {
    const start = std.Io.Timestamp.now(io, .awake);
    for (0..check_spins_max) |_| {
        if (start.durationTo(std.Io.Timestamp.now(io, .awake)).nanoseconds >= nanoseconds) return;
        std.atomic.spinLoopHint();
    }
}

/// Waits until the drain thread empties the ring. The thread that logs spins, so that its core
/// does not sleep before the next burst.
fn wait_empty(io: std.Io, ring: *const log.Ring) error{RingStaysFull}!void {
    for (0..empty_checks_max) |_| {
        if (ring.producer.index.load(.monotonic) == ring.consumer.index.load(.monotonic)) return;
        spin(io, empty_check_nanoseconds);
    }
    return error.RingStaysFull;
}

/// Captures one burst of `burst_records` records through `capture`, and returns its ns.
fn time_burst(io: std.Io, loggers: *strategies.Loggers, capture: *strategies.Served, burst_records: usize) i96 {
    const start = std.Io.Timestamp.now(io, .awake);
    for (0..burst_records) |index| strategies.log_one(.capture, loggers, capture, &strategies.record_at(path, index, index));
    return start.durationTo(std.Io.Timestamp.now(io, .awake)).nanoseconds;
}

fn per_capture(nanoseconds: i96) f64 {
    return @as(f64, @floatFromInt(nanoseconds)) / run_captures;
}

/// The control: each burst into a ring that starts anew, with no drain. Refuses a burst that
/// dropped a record.
fn run_restarted(io: std.Io, loggers: *strategies.Loggers, burst_records: usize) error{ControlDropped}!Run {
    var elapsed: i96 = 0;
    for (0..run_captures / burst_records) |_| {
        loggers.restart();
        elapsed += time_burst(io, loggers, &loggers.alone_capture, burst_records);
        if (loggers.restarted.producer.dropped != 0) return error.ControlDropped;
    }
    return .{ .capture_nanoseconds = per_capture(elapsed), .drain_cpu_nanoseconds = 0, .wake_records = 0, .drop_records = 0 };
}

/// Each burst into the ring of the loop, which a drain thread of the run's own empties.
fn run_drained(io: std.Io, loggers: *strategies.Loggers, sink: std.c.fd_t, core: ?usize, column: *const Column) !Run {
    const pause_microseconds = column.drain_pause_microseconds.?;
    loggers.drain_pause_microseconds.store(pause_microseconds, .monotonic);
    var drainer: strategies.Drainer = .{ .loggers = loggers, .sink = sink, .core = core, .io = io };
    var elapsed: i96 = 0;
    const start = std.Io.Timestamp.now(io, .awake);
    {
        const thread = try std.Thread.spawn(.{}, strategies.Drainer.run, .{&drainer});
        defer thread.join();
        defer drainer.done.store(true, .release);
        for (0..run_captures / column.burst_records) |_| {
            try wait_empty(io, &loggers.drained);
            elapsed += time_burst(io, loggers, &loggers.loop_capture, column.burst_records);
        }
    }
    const wall = start.durationTo(std.Io.Timestamp.now(io, .awake)).nanoseconds;
    try check_drained(&drainer, column, wall);
    const cpu: f64 = @floatFromInt(drainer.cpu_nanoseconds);
    const lines: f64 = @floatFromInt(drainer.lines);
    return .{
        .capture_nanoseconds = per_capture(elapsed),
        .drain_cpu_nanoseconds = cpu / lines,
        .wake_records = lines / @as(f64, @floatFromInt(drainer.passes_with_records)),
        .drop_records = drainer.drop_records,
    };
}

/// Refuses a drain that did not write each capture, or whose passes with records found fewer than
/// half a burst or more than two bursts each. A pass can take the start of the next burst, so a
/// burst can split between two passes.
fn check_wakes(drainer: *const strategies.Drainer, burst_records: usize) error{ DrainDisagrees, WakeDisagrees }!void {
    if (drainer.lines - drainer.drop_records != run_captures) {
        std.debug.print("bench-log: {d} captures, and the drain wrote {d} records\n", .{ run_captures, drainer.lines - drainer.drop_records });
        return error.DrainDisagrees;
    }
    const bursts = run_captures / burst_records;
    if (drainer.passes_with_records < bursts / 2 or drainer.passes_with_records > 2 * bursts) {
        std.debug.print("bench-log: {d} bursts, and {d} passes of the drain with records\n", .{ bursts, drainer.passes_with_records });
        return error.WakeDisagrees;
    }
}

/// Refuses a drain that `check_wakes` refuses, or that paused for another time than its column
/// names. Refuses a CPU clock that gave no time, or more time than the thread ran: the thread's
/// CPU time and its pauses fit in the time from its start to its end, `wall`.
fn check_drained(drainer: *const strategies.Drainer, column: *const Column, wall: i96) error{ DrainDisagrees, WakeDisagrees, PauseDisagrees, CpuClockDisagrees }!void {
    try check_wakes(drainer, column.burst_records);
    const pause_microseconds = column.drain_pause_microseconds.?;
    if (drainer.paused_microseconds != drainer.pauses * pause_microseconds) {
        std.debug.print("bench-log: the drain paused {d} times for {d} µs, not {d} µs each\n", .{ drainer.pauses, drainer.paused_microseconds, pause_microseconds });
        return error.PauseDisagrees;
    }
    const paused = drainer.paused_microseconds * std.time.ns_per_us;
    if (drainer.cpu_nanoseconds == 0 or drainer.cpu_nanoseconds + paused > wall) {
        std.debug.print("bench-log: the drain took {d} ns of CPU and paused for {d} ns, in {d} ns\n", .{ drainer.cpu_nanoseconds, paused, wall });
        return error.CpuClockDisagrees;
    }
}

/// Runs each column `timing.run_count` times, interleaved: every column's first run, then every
/// column's second.
fn time_columns(io: std.Io, loggers: *strategies.Loggers, sink: std.c.fd_t, cores: strategies.Cores, runs: *[columns.len][timing.run_count]Run) !void {
    for (0..timing.run_count) |run_index| {
        inline for (columns, 0..) |column, column_index| {
            runs[column_index][run_index] = if (column.drain_pause_microseconds != null)
                try run_drained(io, loggers, sink, cores.drain, &column)
            else
                try run_restarted(io, loggers, column.burst_records);
        }
    }
}

fn summarize(column_runs: *const [timing.run_count]Run, comptime field: []const u8) timing.Summary {
    var values: [timing.run_count]f64 = undefined;
    for (&values, column_runs) |*value, run| value.* = @field(run, field);
    return timing.summarize(values);
}

/// Prints the table of a capture while a drain thread empties the ring. `cores` are the cores of
/// the process, read before the thread that logs took one.
pub fn report(io: std.Io, out: *std.Io.Writer, loggers: *strategies.Loggers, sink: std.c.fd_t, cores: strategies.Cores) !void {
    // On Linux the drain thread needs a CPU of its own, apart from the thread that logs.
    if (cores.logging != null and cores.drain == null) return error.DrainNeedsTwoCores;
    var runs: [columns.len][timing.run_count]Run = undefined;
    try time_columns(io, loggers, sink, cores, &runs);
    const ring_kibibytes = loggers.drained.producer.storage.len / bytes_per_kibibyte;
    try out.print("## A capture while a drain thread empties the ring, ns a record\n\n", .{});
    try out.print("Each run captures {d} records in bursts of the records that `burst` gives, with nothing between the records of a burst, and the clock times each burst. Before each burst, the thread that logs waits until the drain thread empties the ring of {d} KiB. The clock does not time the wait. `capture, no drain` starts its ring anew before each burst, as the table of one record alone does. The drain thread formats each record, writes it to /dev/null, and pauses for the time that its column names when the ring is empty. `a wake` gives the records that each pass of the drain with a record wrote. Its CPU ns come from its thread's CPU clock, over the records that it wrote. `both` adds the two medians. ", .{ run_captures, ring_kibibytes });
    if (cores.drain) |drain| {
        try out.print("The thread that logs runs on CPU {d}, and the drain thread on CPU {d}.\n\n", .{ cores.logging.?, drain });
    } else {
        try out.print("The scheduler places each thread.\n\n", .{});
    }
    try out.print("| Strategy | burst | capture, ns a record | / no drain | a wake | drain thread, CPU ns a record | both, ns a record |\n|---|---|---|---|---|---|---|\n", .{});
    const control = summarize(&runs[control_index], "capture_nanoseconds");
    var drop_records: u64 = 0;
    for (columns, &runs) |column, *column_runs| {
        const capture = summarize(column_runs, "capture_nanoseconds");
        try out.print("| {s} | {d} | {d:.1} ± {d:.1}% | {d:.2} |", .{ column.name, column.burst_records, capture.median, capture.spread * 100, capture.median / control.median });
        if (column.drain_pause_microseconds == null) {
            try out.print(" – | – | {d:.1} |\n", .{capture.median});
            continue;
        }
        const wake = summarize(column_runs, "wake_records");
        const drain = summarize(column_runs, "drain_cpu_nanoseconds");
        try out.print(" {d:.1} | {d:.1} ± {d:.1}% | {d:.1} |\n", .{ wake.median, drain.median, drain.spread * 100, capture.median + drain.median });
        for (column_runs) |run| drop_records += run.drop_records;
    }
    try out.print("\nThe drain threads wrote {d} records of dropped records.\n\n", .{drop_records});
    try out.flush();
}
