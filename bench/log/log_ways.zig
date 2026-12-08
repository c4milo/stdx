//! bench-log's ways (decision 91, **The proof**, as amended on 2026-12-07): what one record costs
//! the thread that logs it, seven ways.
//!
//! - `no call` logs nothing.
//! - `level off` calls `info` on a logger whose `LevelCell` is at `warn`.
//! - `capture` calls `info` on a logger with a ring, and formats nothing (claim L5).
//! - `format` formats the record into a buffer: the direct path.
//! - `format and write` then writes the record to /dev/null in one `write`, as a program on the
//!   direct path writes each record. The capture leaves this write to the drain (claim L5).
//! - `format, write each 4 KiB` formats the record into a buffer of `batch_len` bytes, and writes
//!   the buffer to /dev/null when it holds `batch_len` bytes or more. A program on the direct path
//!   with a buffer makes one `write` for many records (decision 91 as amended on 2026-12-07).
//! - `std.fmt` prints the same line into the same buffer with `std.fmt.bufPrint`, as a program's
//!   own `logFn` does (decision 91, item 11). It escapes no value.
//! - `std.log` calls `std.log.info`. Its default `logFn` locks stderr and writes its own line,
//!   with no time. The program points stderr at /dev/null while it times the ways.
//!
//! `Loop` runs a column of `loop_columns` inside decision 91's loop: one record for each HTTP body
//! that gzip decodes. A `Drainer` thread formats the captures and writes them to /dev/null, as a
//! program's drain does. It pauses when the ring is empty, for the time that the column names: a
//! drain that wakes often moves the ring's cache lines between the cores more often.
//!
//! `Alone` runs a way with nothing between the records. Its captures go into a ring that each run
//! starts anew, so no record drops and no drain runs.
//!
//! On Linux, `Cores` pins the thread that logs to the first CPU of the process's mask, and the
//! drain thread to the second.

const std = @import("std");
const builtin = @import("builtin");
const platform = @import("platform");
const gzip = @import("gzip");
const log = @import("log");

/// The ways, in the order of each table's columns.
pub const Way = enum { no_call, level_off, capture, format, format_write, format_batch, std_fmt, std_log };

/// The name of each way in a table.
pub const way_names = [_][]const u8{ "no call", "level off", "capture", "format", "format and write", "format, write each 4 KiB", "std.fmt", "std.log" };

comptime {
    std.debug.assert(way_names.len == @typeInfo(Way).@"enum".fields.len);
}

/// The pauses of the drain thread when the ring is empty: a timer of a millisecond, and one ten
/// times as short.
pub const drain_pause_long_microseconds = 1000;
pub const drain_pause_short_microseconds = 100;

/// A column of the loop's table: a way, and for a capture, the pause of the drain.
pub const LoopColumn = struct {
    way: Way,
    drain_pause_microseconds: u32 = drain_pause_long_microseconds,
    name: []const u8,
};

/// The columns of the loop's table: each way, and a capture with each pause of the drain.
pub const loop_columns = [_]LoopColumn{
    .{ .way = .no_call, .name = "no call" },
    .{ .way = .level_off, .name = "level off" },
    .{ .way = .capture, .name = "capture, drain each 1 ms" },
    .{ .way = .capture, .drain_pause_microseconds = drain_pause_short_microseconds, .name = "capture, drain each 100 µs" },
    .{ .way = .format, .name = "format" },
    .{ .way = .format_write, .name = "format and write" },
    .{ .way = .format_batch, .name = "format, write each 4 KiB" },
    .{ .way = .std_fmt, .name = "std.fmt" },
    .{ .way = .std_log, .name = "std.log" },
};

/// The logger of each way: `info` is the least severe level that the build keeps.
pub const Served = log.Logger(.{ .level = .info });

/// The prefix of each logger.
const prefix = "api";

/// The message of each record.
const message = "decoded";

/// The time of the first record: 2026-12-06T17:04:05.123Z. Each record after it is a millisecond
/// later.
const first_milliseconds = 1_796_576_645_123;

/// The status and the cache flag of each record, which the program reads at run time, so that no
/// call folds them.
var status: u16 = 200;
var cached: bool = false;

/// The values of one record.
pub const Record = struct {
    path: []const u8,
    status: u16,
    bytes: u64,
    cached: bool,
    /// The place of the record in its pass, which sets its time.
    index: usize,

    fn unix_milliseconds(record: *const Record) i64 {
        return first_milliseconds + @as(i64, @intCast(record.index));
    }

    fn stamp(record: *const Record) log.Stamp {
        return .{ .time = .{ .unix_milliseconds = record.unix_milliseconds() } };
    }
};

/// The fields of each record, in the order of its line.
const Fields = struct { path: []const u8, status: u16, bytes: u64, cached: bool };

fn fields(record: *const Record) Fields {
    return .{ .path = record.path, .status = record.status, .bytes = record.bytes, .cached = record.cached };
}

fn bool_text(value: bool) []const u8 {
    return if (value) "true" else "false";
}

/// The line of `record` that `format` writes, printed by `std.fmt.bufPrint`, as a program's own
/// `logFn` prints it: the calendar of `std.time.epoch`, and no escape.
pub fn std_fmt_line(buffer: []u8, record: *const Record) std.fmt.BufPrintError![]u8 {
    const milliseconds: u64 = @intCast(record.unix_milliseconds());
    const seconds: std.time.epoch.EpochSeconds = .{ .secs = milliseconds / std.time.ms_per_s };
    const year_day = seconds.getEpochDay().calculateYearDay();
    const month_day = year_day.calculateMonthDay();
    const day_seconds = seconds.getDaySeconds();
    return std.fmt.bufPrint(buffer, "time={d:0>4}-{d:0>2}-{d:0>2}T{d:0>2}:{d:0>2}:{d:0>2}.{d:0>3}Z level=info prefix=" ++
        prefix ++ " msg=" ++ message ++ " path={s} status={d} bytes={d} cached={s}\n", .{
        year_day.year,                    month_day.month.numeric(),        month_day.day_index + 1,
        day_seconds.getHoursIntoDay(),    day_seconds.getMinutesIntoHour(), day_seconds.getSecondsIntoMinute(),
        milliseconds % std.time.ms_per_s, record.path,                      record.status,
        record.bytes,                     bool_text(record.cached),
    });
}

/// The bytes that `format, write each 4 KiB` holds before it writes them: a page.
const batch_len = 4096;

/// The bytes of the ring that the drain thread empties: room for the records of a long pause of
/// the drain.
pub const drained_ring_len = 1 << 20;

/// The records of one run of `Alone`.
pub const alone_records = 64;

/// The bytes of the ring that each run of `Alone` starts anew: room for each record of a run.
const restarted_ring_len = 1 << 16;

/// The most bytes that one record of a way takes in a ring.
pub const capture_len_max = 256;

comptime {
    std.debug.assert(alone_records * capture_len_max <= restarted_ring_len);
}

var drained_storage: [drained_ring_len]u8 align(log.constants.record_align) = undefined;
var restarted_storage: [restarted_ring_len]u8 align(log.constants.record_align) = undefined;

/// The loggers, the rings and the buffer of the ways.
pub const Loggers = struct {
    /// The ring of `Loop`'s captures, which the drain thread empties.
    drained: log.Ring,
    /// The ring of `Alone`'s captures, which each run starts anew.
    restarted: log.Ring,
    /// The level of `off`: `warn`, so `info` is off at run time.
    off_cell: log.LevelCell,
    off: Served,
    loop_capture: Served,
    alone_capture: Served,
    /// The logger of `format`, with no ring.
    direct: Served,
    buffer: [log.constants.record_len_max]u8,
    /// The records of `format, write each 4 KiB` that wait for a `write`, and room after them for
    /// one record more.
    batch: [batch_len + log.constants.record_len_max]u8,
    /// The bytes of `batch` that wait for a `write`: fewer than `batch_len` between two calls.
    batch_used: usize,
    /// The bytes that `format, write each 4 KiB` formatted, and those that it wrote.
    batch_formatted: u64,
    batch_written: u64,
    /// The pause of the drain thread, which each column of a capture sets.
    drain_pause_microseconds: std.atomic.Value(u32),
    /// /dev/null, where `format and write` writes.
    sink: std.c.fd_t,

    /// Starts each ring and each logger in place.
    pub fn init(loggers: *Loggers, features: platform.CpuFeatures, sink: std.c.fd_t) void {
        loggers.drained.init(&drained_storage);
        loggers.restarted.init(&restarted_storage);
        loggers.off_cell.init(.warn);
        loggers.off.init(&loggers.drained, &.{ .prefix = prefix, .level_cell = &loggers.off_cell, .features = features });
        loggers.loop_capture.init(&loggers.drained, &.{ .prefix = prefix, .features = features });
        loggers.alone_capture.init(&loggers.restarted, &.{ .prefix = prefix, .features = features });
        loggers.direct.init(null, &.{ .prefix = prefix, .features = features });
        loggers.drain_pause_microseconds = .init(drain_pause_long_microseconds);
        loggers.sink = sink;
        loggers.batch_used = 0;
        loggers.batch_formatted = 0;
        loggers.batch_written = 0;
    }

    /// Refuses a way with a buffer that formatted no record, or that did not write each byte that
    /// it formatted, but those that wait in `batch`.
    pub fn check_batches(loggers: *const Loggers) error{BatchUnwritten}!void {
        if (loggers.batch_written > 0 and loggers.batch_written + loggers.batch_used == loggers.batch_formatted) return;
        std.debug.print("bench-log: the way with a buffer formatted {d} bytes, wrote {d}, and holds {d}\n", .{ loggers.batch_formatted, loggers.batch_written, loggers.batch_used });
        return error.BatchUnwritten;
    }

    /// Formats `record` after the records that wait in `batch`, and writes the batch when it holds
    /// `batch_len` bytes or more.
    fn format_batched(loggers: *Loggers, stamp: *const log.Stamp, record: *const Record) void {
        std.debug.assert(loggers.batch_used < batch_len);
        const room = loggers.batch[loggers.batch_used..];
        const line = loggers.direct.format(.info, room, stamp, message, fields(record)) catch unreachable;
        loggers.batch_used += line.len;
        loggers.batch_formatted += line.len;
        if (loggers.batch_used < batch_len) return;
        const result = std.c.write(loggers.sink, &loggers.batch, loggers.batch_used);
        std.debug.assert(result == @as(isize, @intCast(loggers.batch_used)));
        loggers.batch_written += loggers.batch_used;
        loggers.batch_used = 0;
    }

    /// Starts the ring of `Alone` anew, after a run that dropped no record.
    pub fn restart(loggers: *Loggers) void {
        std.debug.assert(loggers.restarted.producer.dropped == 0);
        loggers.restarted.init(&restarted_storage);
    }
};

/// Logs `record` the way `way` says, through `capture` for a capture.
pub inline fn log_one(comptime way: Way, loggers: *Loggers, capture: *const Served, record: *const Record) void {
    const stamp = record.stamp();
    switch (way) {
        .no_call => std.mem.doNotOptimizeAway(record),
        .level_off => loggers.off.info(&stamp, message, fields(record)),
        .capture => capture.info(&stamp, message, fields(record)),
        .format => std.mem.doNotOptimizeAway(loggers.direct.format(.info, &loggers.buffer, &stamp, message, fields(record)) catch unreachable),
        .format_write => {
            const line = loggers.direct.format(.info, &loggers.buffer, &stamp, message, fields(record)) catch unreachable;
            const result = std.c.write(loggers.sink, line.ptr, line.len);
            std.debug.assert(result == @as(isize, @intCast(line.len)));
        },
        .format_batch => loggers.format_batched(&stamp, record),
        .std_fmt => std.mem.doNotOptimizeAway(std_fmt_line(&loggers.buffer, record) catch unreachable),
        .std_log => std.log.info(message ++ " path={s} status={d} bytes={d} cached={s}", .{ record.path, record.status, record.bytes, bool_text(record.cached) }),
    }
}

/// The record that `format` writes for `record`, for the check that `std.fmt` writes the same line.
pub fn format_line(loggers: *Loggers, record: *const Record) ![]const u8 {
    const stamp = record.stamp();
    return loggers.direct.format(.info, &loggers.buffer, &stamp, message, fields(record));
}

/// The record of the first body of a pass over `path`.
pub fn first_record(path: []const u8, bytes: u64) Record {
    return record_at(path, bytes, 0);
}

/// The record of the body at `index` of a pass over `path`.
pub fn record_at(path: []const u8, bytes: u64, index: usize) Record {
    return .{ .path = path, .status = status, .bytes = bytes, .cached = cached, .index = index };
}

/// A decode of one gzip stream by stdx's decoder, in one call, into `output`.
pub const Decode = struct {
    output: []u8,
    decoder: *gzip.Decoder,
    features: platform.CpuFeatures,

    pub fn run(self: *const Decode, stream: []const u8) ?usize {
        self.decoder.init(self.features);
        const progress = self.decoder.decode(stream, self.output) catch return null;
        return if (progress.status == .done) progress.written else null;
    }
};

/// A pass of decision 91's loop over a row's streams: each body that gzip decodes, then one record
/// the way `column` says.
pub fn Loop(comptime column: LoopColumn) type {
    return struct {
        const Self = @This();

        loggers: *Loggers,
        decode: Decode,
        streams: []const []const u8,
        path: []const u8,

        pub fn run_once(context: *const anyopaque) void {
            const self: *const Self = @ptrCast(@alignCast(context));
            if (column.way == .capture) self.loggers.drain_pause_microseconds.store(column.drain_pause_microseconds, .monotonic);
            for (self.streams, 0..) |stream, index| {
                const written = @call(.never_inline, Decode.run, .{ &self.decode, stream }) orelse unreachable;
                const record: Record = .{ .path = self.path, .status = status, .bytes = written, .cached = cached, .index = index };
                log_one(column.way, self.loggers, &self.loggers.loop_capture, &record);
            }
        }
    };
}

/// `alone_records` records of a way, with nothing between them.
pub fn Alone(comptime way: Way) type {
    return struct {
        const Self = @This();

        loggers: *Loggers,
        path: []const u8,

        pub fn run_once(context: *const anyopaque) void {
            const self: *const Self = @ptrCast(@alignCast(context));
            if (way == .capture) self.loggers.restart();
            for (0..alone_records) |index| {
                const record: Record = .{ .path = self.path, .status = status, .bytes = index, .cached = cached, .index = index };
                log_one(way, self.loggers, &self.loggers.alone_capture, &record);
            }
        }
    };
}

/// The most passes of the drain thread: more than a day of pauses.
const drain_passes_max = 1 << 32;

/// The bytes of the drain's buffer.
const drain_buffer_len = 1 << 16;

/// The text that starts the record of dropped records in logfmt, which the drainer counts.
const dropped_text = " msg=dropped ";

/// The thread that empties the ring of `Loop`'s captures, as a program's drain does: it formats
/// the records, writes them to /dev/null, and pauses when the ring is empty.
pub const Drainer = struct {
    loggers: *Loggers,
    sink: std.c.fd_t,
    /// The CPU of the drain thread, on Linux.
    core: ?usize,
    io: std.Io,
    done: std.atomic.Value(bool) = .init(false),
    /// The bytes of the records that the drain wrote.
    written: u64 = 0,
    /// The records that the drain wrote, each a line of logfmt, with the records of dropped
    /// records.
    lines: u64 = 0,
    /// The records of dropped records that the drain wrote: each one follows a drop.
    drop_records: u64 = 0,
    /// The CPU time of the drain thread from the start of `run` to its end, from the thread's CPU
    /// clock: 0 where the clock gives no time.
    cpu_nanoseconds: u64 = 0,
    /// The pauses of the drain thread, and the µs that they asked to sleep.
    pauses: u64 = 0,
    paused_microseconds: u64 = 0,
    /// The passes of the drain that wrote a record or more.
    passes_with_records: u64 = 0,
    buffer: [drain_buffer_len]u8 = undefined,

    /// Drains until `done`, then once more.
    pub fn run(drainer: *Drainer) void {
        Cores.pin(drainer.core);
        const start = std.Io.Timestamp.now(drainer.io, .cpu_thread);
        defer drainer.cpu_nanoseconds = @intCast(start.durationTo(std.Io.Timestamp.now(drainer.io, .cpu_thread)).nanoseconds);
        for (0..drain_passes_max) |_| {
            const done = drainer.done.load(.acquire);
            const lines_before = drainer.lines;
            drainer.drain_once();
            drainer.passes_with_records += @intFromBool(drainer.lines != lines_before);
            if (done) return;
            const pause = drainer.loggers.drain_pause_microseconds.load(.monotonic);
            drainer.pauses += 1;
            drainer.paused_microseconds += pause;
            drainer.io.sleep(.fromMicroseconds(pause), .awake) catch {};
        }
        @panic("bench-log: the drain thread ran out of passes");
    }

    fn drain_once(drainer: *Drainer) void {
        const ring = &drainer.loggers.drained;
        var drain = ring.drain(&drainer.buffer);
        // Each `next` takes one record or more, so this many calls take each record.
        const steps_max = ring.consumer.storage.len / log.constants.record_align + 1;
        for (0..steps_max) |_| {
            const bytes = drain.next() orelse return;
            drainer.written += bytes.len;
            drainer.lines += std.mem.count(u8, bytes, "\n");
            drainer.drop_records += std.mem.count(u8, bytes, dropped_text);
            const result = std.c.write(drainer.sink, bytes.ptr, bytes.len);
            std.debug.assert(result == @as(isize, @intCast(bytes.len)));
        }
    }
};

/// Stderr pointed at /dev/null, and the descriptor that held stderr before.
pub const Quiet = struct {
    saved: std.c.fd_t,

    pub fn begin(sink: std.c.fd_t) error{DupFailed}!Quiet {
        const saved = std.c.dup(std.posix.STDERR_FILENO);
        if (saved < 0) return error.DupFailed;
        if (std.c.dup2(sink, std.posix.STDERR_FILENO) < 0) return error.DupFailed;
        return .{ .saved = saved };
    }

    pub fn end(quiet: Quiet) void {
        _ = std.c.dup2(quiet.saved, std.posix.STDERR_FILENO);
        _ = std.c.close(quiet.saved);
    }
};

/// Opens /dev/null for writes.
pub fn open_sink() error{OpenFailed}!std.c.fd_t {
    const sink = std.c.open("/dev/null", .{ .ACCMODE = .WRONLY });
    if (sink < 0) return error.OpenFailed;
    return sink;
}

/// The first two CPUs of the process's mask, on Linux: one for the thread that logs, and one for
/// the drain thread. Elsewhere the scheduler places each thread.
pub const Cores = struct {
    logging: ?usize = null,
    drain: ?usize = null,

    pub fn of_process() Cores {
        if (builtin.os.tag != .linux) return .{};
        var set: std.os.linux.cpu_set_t = @splat(0);
        if (std.os.linux.sched_getaffinity(0, @sizeOf(std.os.linux.cpu_set_t), &set) != 0) return .{};
        var cores: Cores = .{};
        for (0..@bitSizeOf(std.os.linux.cpu_set_t)) |cpu| {
            if (!is_set(&set, cpu)) continue;
            if (cores.logging == null) {
                cores.logging = cpu;
            } else {
                cores.drain = cpu;
                break;
            }
        }
        return cores;
    }

    /// Pins the calling thread to `core`, when there is one.
    pub fn pin(core: ?usize) void {
        if (builtin.os.tag != .linux) return;
        const cpu = core orelse return;
        var set: std.os.linux.cpu_set_t = @splat(0);
        set[cpu / @bitSizeOf(usize)] |= @as(usize, 1) << @intCast(cpu % @bitSizeOf(usize));
        std.os.linux.sched_setaffinity(0, &set) catch {};
    }

    fn is_set(set: *const std.os.linux.cpu_set_t, cpu: usize) bool {
        return set[cpu / @bitSizeOf(usize)] >> @intCast(cpu % @bitSizeOf(usize)) & 1 == 1;
    }
};
