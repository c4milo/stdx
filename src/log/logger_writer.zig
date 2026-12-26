//! The writer path of `Logger` (logger.zig): a level call to a logger with a writer writes its
//! record into the writer's free buffer, whole (decision 91 as amended on 2026-12-08, design §8
//! step 54). A record that does not go out drops, and the logger counts it in `dropped_records`.
//! The next record that goes out follows a record of the count, as the drain writes after a drop.

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const logger_zig = @import("logger.zig");

const Level = logger_zig.Level;
const Stamp = logger_zig.Stamp;

/// Writes the record of a level call of `logger`, a `*Logger(config)`, into `writer`: first a
/// record of the count of dropped records when there is one, then the call's record. A record
/// that does not go into the writer's buffer adds one to the count, and so does the call's record
/// when the record of the count does not go in. With `.each_record`, the call then flushes the
/// writer. A flush that fails there leaves the record in the buffer, for the next flush.
pub fn write(
    logger: anytype,
    comptime level: Level,
    writer: *std.Io.Writer,
    stamp: *const Stamp,
    comptime message: []const u8,
    fields: anytype,
) void {
    if (logger.dropped_records > 0) {
        if (!put_dropped(logger, writer, stamp)) {
            logger.dropped_records += 1;
            return;
        }
        logger.dropped_records = 0;
    }
    // Inline, the record takes no call of its own: 20 fewer instructions (design §8 step 54).
    if (!@call(.always_inline, put_record, .{ logger, level, writer, stamp, message, fields })) {
        logger.dropped_records += 1;
        return;
    }
    if (logger.flush == .each_record) writer.flush() catch return;
}

/// The tries of a record: into the free buffer, then once more after a flush.
const tries = 2;

/// Encodes the call's record into the writer's free buffer, or after one flush into the space
/// that the flush freed, and moves the writer's end past it. A fixed writer's flush frees no
/// space. It returns whether the record went into the buffer. The loop holds the one call of the
/// encoder, so LLVM inlines it.
fn put_record(
    logger: anytype,
    comptime level: Level,
    writer: *std.Io.Writer,
    stamp: *const Stamp,
    comptime message: []const u8,
    fields: anytype,
) bool {
    for (0..tries) |try_index| {
        if (logger_zig.encode_record(logger, level, writer.unusedCapacitySlice(), stamp, message, fields)) |written| {
            advance(writer, written);
            return true;
        } else |_| {}
        if (try_index + 1 == tries) return false;
        writer.flush() catch return false;
    }
    unreachable;
}

/// Encodes the record of the logger's count of dropped records, at the time of `stamp`, as
/// `put_record` encodes the call's record. It returns whether the record went into the buffer.
fn put_dropped(logger: anytype, writer: *std.Io.Writer, stamp: *const Stamp) bool {
    const Dropped = logger_zig.Dropped(@TypeOf(logger.*));
    const count = logger.dropped_records;
    var output: codec.Writer = .init(writer.unusedCapacitySlice());
    Dropped.write_count(&output, logger, stamp.time, count) catch {
        writer.flush() catch return false;
        output = .init(writer.unusedCapacitySlice());
        Dropped.write_count(&output, logger, stamp.time, count) catch return false;
    };
    advance(writer, output.written());
    return true;
}

/// Moves the writer's end past `written`, a record that went into its free buffer.
fn advance(writer: *std.Io.Writer, written: []const u8) void {
    assert(written.len > 0);
    assert(written.ptr == writer.unusedCapacitySlice().ptr);
    writer.advance(written.len);
}
