//! The writer that the tests of `log` give a logger: a fixed writer of `record_len_max` bytes, so
//! each record fits (decision 91 as amended on 2026-12-08). `of` writes one record through a
//! logger, and gives the records that the writer then holds.

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");
const logger_zig = @import("logger.zig");

const Level = logger_zig.Level;
const Stamp = logger_zig.Stamp;

pub const RecordWriter = struct {
    buffer: [constants.record_len_max]u8,
    writer: std.Io.Writer,

    pub fn init(records: *RecordWriter) void {
        records.writer = .fixed(&records.buffer);
    }

    /// The destination of a logger whose records go into this writer.
    pub fn destination(records: *RecordWriter) logger_zig.Destination {
        return .{ .writer = &records.writer };
    }

    /// Writes a record at `level` through `logger`, a `*Logger(config)` whose destination is
    /// this writer, and gives the records that the writer holds: none when the level is off.
    /// They stay until the next call, and the writer is empty for it.
    pub fn of(
        records: *RecordWriter,
        logger: anytype,
        comptime level: Level,
        stamp: *const Stamp,
        comptime message: []const u8,
        fields: anytype,
    ) []const u8 {
        assert(logger.writer == &records.writer);
        log_at(logger, level, stamp, message, fields);
        return records.take();
    }

    /// The records that the writer holds. They stay until the next call, and the writer is
    /// empty for it.
    pub fn take(records: *RecordWriter) []const u8 {
        const held = records.writer.buffered();
        records.writer.end = 0;
        return held;
    }
};

/// Writes a record at `level` through the call of that level of `logger`, a `*Logger(config)`.
pub fn log_at(logger: anytype, comptime level: Level, stamp: *const Stamp, comptime message: []const u8, fields: anytype) void {
    switch (level) {
        .always => logger.always(stamp, message, fields),
        .err => logger.err(stamp, message, fields),
        .warn => logger.warn(stamp, message, fields),
        .info => logger.info(stamp, message, fields),
        .debug => logger.debug(stamp, message, fields),
    }
}
