//! bench-log's strategies (decision 91, **The proof**, as amended on 2026-12-07 and on 2026-12-08):
//! what one record costs the thread that logs it, by each of eight strategies.
//!
//! - `no call` logs nothing.
//! - `level off` calls `info` on a logger whose `LevelCell` is at `warn`.
//! - `capture` calls `info` on a logger with a ring, and formats nothing (claim L5).
//! - `into a buffer` calls `info` on a logger with a fixed writer, and empties the writer after
//!   each record: the cost of a record with no `write`.
//! - `flush each record` calls `info` on a logger with `.flush = .each_record`, whose writer
//!   writes to /dev/null. So each record costs one `write`. The capture leaves this write to the
//!   drain (claim L5).
//! - `flush when full` calls `info` on a logger with `.flush = .when_full`, whose writer holds
//!   `batch_len` bytes. The logger flushes the writer when a record does not fit, so one `write`
//!   takes many records (decision 91 as amended on 2026-12-07 and on 2026-12-08).
//! - `std.fmt` prints the same line into the same buffer with `std.fmt.bufPrint`, as a program's
//!   own `logFn` does (decision 91, item 11). It escapes no value.
//! - `std.log` calls `std.log.info`. Its default `logFn` locks stderr and writes its own line,
//!   with no time. The program points stderr at /dev/null while it times the strategies.
//!
//! `Loop` runs a column of `loop_columns` inside decision 91's loop: one record for each HTTP body
//! that gzip decodes. A `Drainer` thread formats the captures and writes them to /dev/null, as a
//! program's drain does. It pauses when the ring is empty, for the time that the column names: a
//! drain that wakes often moves the ring's cache lines between the cores more often.
//!
//! `Alone` runs a strategy with nothing between the records. Its captures go into a ring that each
//! run starts anew, so no record drops and no drain runs.
//!
//! On Linux, `Cores` pins the thread that logs to the first CPU of the process's mask, and the
//! drain thread to the second.

const std = @import("std");
const builtin = @import("builtin");
const platform = @import("platform");
const gzip = @import("gzip");
const log = @import("log");

/// The strategies, in the order of each table's columns.
pub const Strategy = enum { no_call, level_off, capture, into_buffer, flush_each, flush_full, std_fmt, std_log };

/// The name of each strategy in a table.
pub const strategy_names = [_][]const u8{ "no call", "level off", "capture", "into a buffer", "flush each record", "flush when full", "std.fmt", "std.log" };

comptime {
    std.debug.assert(strategy_names.len == @typeInfo(Strategy).@"enum".field_names.len);
}

/// The pauses of the drain thread when the ring is empty: a timer of a millisecond, and one ten
/// times as short.
pub const drain_pause_long_microseconds = 1000;
pub const drain_pause_short_microseconds = 100;

/// A column of the loop's table: a strategy, and for a capture, the pause of the drain.
pub const LoopColumn = struct {
    strategy: Strategy,
    drain_pause_microseconds: u32 = drain_pause_long_microseconds,
    name: []const u8,
};

/// The columns of the loop's table: each strategy, and a capture with each pause of the drain.
pub const loop_columns = [_]LoopColumn{
    .{ .strategy = .no_call, .name = "no call" },
    .{ .strategy = .level_off, .name = "level off" },
    .{ .strategy = .capture, .name = "capture, drain each 1 ms" },
    .{ .strategy = .capture, .drain_pause_microseconds = drain_pause_short_microseconds, .name = "capture, drain each 100 µs" },
    .{ .strategy = .into_buffer, .name = "into a buffer" },
    .{ .strategy = .flush_each, .name = "flush each record" },
    .{ .strategy = .flush_full, .name = "flush when full" },
    .{ .strategy = .std_fmt, .name = "std.fmt" },
    .{ .strategy = .std_log, .name = "std.log" },
};

/// The logger of each strategy: `info` is the least severe level that the build keeps.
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

/// The line of `record` that a logger writes, printed by `std.fmt.bufPrint`, as a program's own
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

/// The bytes of the writer of `flush when full`: a page, and `record_len_max` or more, as `init`
/// asks.
const batch_len = 4096;

comptime {
    std.debug.assert(batch_len >= log.constants.record_len_max);
}

/// The bytes of the ring that the drain thread empties: room for the records of a long pause of
/// the drain.
pub const drained_ring_len = 1 << 20;

/// The records of one run of `Alone`.
pub const alone_records = 64;

/// The bytes of the ring that each run of `Alone` starts anew: room for each record of a run.
const restarted_ring_len = 1 << 16;

/// The most bytes that one record of a strategy takes in a ring.
pub const capture_len_max = 256;

comptime {
    std.debug.assert(alone_records * capture_len_max <= restarted_ring_len);
}

var drained_storage: [drained_ring_len]u8 align(log.constants.record_align) = undefined;
var restarted_storage: [restarted_ring_len]u8 align(log.constants.record_align) = undefined;

/// A writer whose drain writes its buffer and the drain's data to /dev/null, and counts the bytes.
pub const DevNull = struct {
    interface: std.Io.Writer,
    sink: std.c.fd_t,
    written: u64,

    fn init(dev_null: *DevNull, sink: std.c.fd_t, buffer: []u8) void {
        dev_null.* = .{ .interface = .{ .vtable = &.{ .drain = drain }, .buffer = buffer }, .sink = sink, .written = 0 };
    }

    fn drain(writer: *std.Io.Writer, data: []const []const u8, splat: usize) std.Io.Writer.Error!usize {
        const dev_null: *DevNull = @fieldParentPtr("interface", writer);
        try dev_null.write_all(writer.buffered());
        writer.end = 0;
        var taken: usize = 0;
        for (data[0 .. data.len - 1]) |bytes| {
            try dev_null.write_all(bytes);
            taken += bytes.len;
        }
        for (0..splat) |_| {
            try dev_null.write_all(data[data.len - 1]);
            taken += data[data.len - 1].len;
        }
        return taken;
    }

    /// Writes `bytes` in one `write`.
    fn write_all(dev_null: *DevNull, bytes: []const u8) std.Io.Writer.Error!void {
        if (bytes.len == 0) return;
        const result = std.c.write(dev_null.sink, bytes.ptr, bytes.len);
        if (result != @as(isize, @intCast(bytes.len))) return error.WriteFailed;
        dev_null.written += bytes.len;
    }
};

/// The loggers, the rings and the writers of the strategies.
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
    /// The logger of `into a buffer`, whose fixed writer each record empties.
    into_buffer: Served,
    buffer: [log.constants.record_len_max]u8,
    buffer_writer: std.Io.Writer,
    /// The logger of `flush each record`, and its writer.
    flush_each: Served,
    each_buffer: [log.constants.record_len_max]u8,
    each_writer: DevNull,
    /// The logger of `flush when full`, and its writer.
    flush_full: Served,
    batch: [batch_len]u8,
    batch_writer: DevNull,
    /// The pause of the drain thread, which each column of a capture sets.
    drain_pause_microseconds: std.atomic.Value(u32),

    /// Starts each ring and each logger in place.
    pub fn init(loggers: *Loggers, features: platform.CpuFeatures, sink: std.c.fd_t) void {
        loggers.drained.init(&drained_storage);
        loggers.restarted.init(&restarted_storage);
        loggers.off_cell.init(.warn);
        const ring = &loggers.drained;
        loggers.off.init(.{ .ring = ring }, &.{ .prefix = prefix, .level_cell = &loggers.off_cell, .features = features });
        loggers.loop_capture.init(.{ .ring = ring }, &.{ .prefix = prefix, .features = features });
        loggers.alone_capture.init(.{ .ring = &loggers.restarted }, &.{ .prefix = prefix, .features = features });
        loggers.buffer_writer = .fixed(&loggers.buffer);
        loggers.into_buffer.init(.{ .writer = &loggers.buffer_writer }, &.{ .prefix = prefix, .features = features });
        loggers.each_writer.init(sink, &loggers.each_buffer);
        const each_options: log.Options = .{ .prefix = prefix, .features = features, .flush = .each_record };
        loggers.flush_each.init(.{ .writer = &loggers.each_writer.interface }, &each_options);
        loggers.batch_writer.init(sink, &loggers.batch);
        loggers.flush_full.init(.{ .writer = &loggers.batch_writer.interface }, &.{ .prefix = prefix, .features = features });
        loggers.drain_pause_microseconds = .init(drain_pause_long_microseconds);
    }

    /// Refuses a strategy with a writer that dropped a record, or a writer to /dev/null that wrote
    /// nothing.
    pub fn check_writers(loggers: *const Loggers) error{RecordDropped}!void {
        const dropped = loggers.into_buffer.dropped_records + loggers.flush_each.dropped_records + loggers.flush_full.dropped_records;
        if (dropped == 0 and loggers.each_writer.written > 0 and loggers.batch_writer.written > 0) return;
        std.debug.print("bench-log: the strategies with a writer dropped {d} records, and wrote {d} and {d} bytes\n", .{ dropped, loggers.each_writer.written, loggers.batch_writer.written });
        return error.RecordDropped;
    }

    /// Starts the ring of `Alone` anew, after a run that dropped no record.
    pub fn restart(loggers: *Loggers) void {
        std.debug.assert(loggers.restarted.producer.dropped == 0);
        loggers.restarted.init(&restarted_storage);
    }
};

/// Logs `record` by `strategy`, through `capture` for a capture.
pub inline fn log_one(comptime strategy: Strategy, loggers: *Loggers, capture: *Served, record: *const Record) void {
    const stamp = record.stamp();
    switch (strategy) {
        .no_call => std.mem.doNotOptimizeAway(record),
        .level_off => loggers.off.info(&stamp, message, fields(record)),
        .capture => capture.info(&stamp, message, fields(record)),
        .into_buffer => {
            loggers.into_buffer.info(&stamp, message, fields(record));
            std.mem.doNotOptimizeAway(loggers.buffer_writer.buffered());
            loggers.buffer_writer.end = 0;
        },
        .flush_each => loggers.flush_each.info(&stamp, message, fields(record)),
        .flush_full => loggers.flush_full.info(&stamp, message, fields(record)),
        .std_fmt => std.mem.doNotOptimizeAway(std_fmt_line(&loggers.buffer, record) catch unreachable),
        .std_log => std.log.info(message ++ " path={s} status={d} bytes={d} cached={s}", .{ record.path, record.status, record.bytes, bool_text(record.cached) }),
    }
}

/// The record that `into a buffer` writes for `record`, for the check that `std.fmt` writes the
/// same line.
pub fn written_line(loggers: *Loggers, record: *const Record) []const u8 {
    const stamp = record.stamp();
    loggers.buffer_writer.end = 0;
    loggers.into_buffer.info(&stamp, message, fields(record));
    return loggers.buffer_writer.buffered();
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
/// as `column` says.
pub fn Loop(comptime column: LoopColumn) type {
    return struct {
        const Self = @This();

        loggers: *Loggers,
        decode: Decode,
        streams: []const []const u8,
        path: []const u8,

        pub fn run_once(context: *const anyopaque) void {
            const self: *const Self = @ptrCast(@alignCast(context));
            if (column.strategy == .capture) self.loggers.drain_pause_microseconds.store(column.drain_pause_microseconds, .monotonic);
            for (self.streams, 0..) |stream, index| {
                const written = @call(.never_inline, Decode.run, .{ &self.decode, stream }) orelse unreachable;
                const record: Record = .{ .path = self.path, .status = status, .bytes = written, .cached = cached, .index = index };
                log_one(column.strategy, self.loggers, &self.loggers.loop_capture, &record);
            }
        }
    };
}

/// `alone_records` records of a strategy, with nothing between them.
pub fn Alone(comptime strategy: Strategy) type {
    return struct {
        const Self = @This();

        loggers: *Loggers,
        path: []const u8,

        pub fn run_once(context: *const anyopaque) void {
            const self: *const Self = @ptrCast(@alignCast(context));
            if (strategy == .capture) self.loggers.restart();
            for (0..alone_records) |index| {
                const record: Record = .{ .path = self.path, .status = status, .bytes = index, .cached = cached, .index = index };
                log_one(strategy, self.loggers, &self.loggers.alone_capture, &record);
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
        if (builtin.target.os.tag != .linux) return .{};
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
        if (builtin.target.os.tag != .linux) return;
        const cpu = core orelse return;
        var set: std.os.linux.cpu_set_t = @splat(0);
        set[cpu / @bitSizeOf(usize)] |= @as(usize, 1) << @intCast(cpu % @bitSizeOf(usize));
        std.os.linux.sched_setaffinity(0, &set) catch {};
    }

    fn is_set(set: *const std.os.linux.cpu_set_t, cpu: usize) bool {
        return set[cpu / @bitSizeOf(usize)] >> @intCast(cpu % @bitSizeOf(usize)) & 1 == 1;
    }
};
