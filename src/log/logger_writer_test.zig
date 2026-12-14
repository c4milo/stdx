//! The tests of a logger with a writer (logger_writer.zig): a record reaches the writer's buffer
//! whole or not at all, a record that does not go out drops and the logger counts it, and the
//! record after a drop follows a record of the count (decision 91 as amended on 2026-12-08). A
//! fixed writer has no sink, so its flush frees no room. The writer `Sink` drains into an array,
//! and records where each drain ends.

const std = @import("std");
const testing = std.testing;
const constants = @import("constants.zig");
const Logger = @import("logger.zig").Logger;
const Ring = @import("logger.zig").Ring;
const fuzz_input = @import("fuzz_input");
const Writer = std.Io.Writer;

const Plain = Logger(.{ .format = .logfmt, .level = .info });

/// The record that `log_served` writes, and its status.
const served = "level=info msg=served status=200\n";
const served_status = 200;

/// The record of one dropped record, and of two.
const dropped_one = "level=warn msg=dropped records=1\n";
const dropped_two = "level=warn msg=dropped records=2\n";

/// The drains that a test of `Sink` takes at most.
const drains_max = 8;

/// The writer buffers of records that a `Sink` keeps.
const sink_buffers = 2;

fn log_served(logger: *Plain) void {
    logger.info(&.{}, "served", .{ .status = served_status });
}

/// A writer whose drain appends the buffered bytes and the drain's data to `drained`. With
/// `fails`, each drain fails.
const Sink = struct {
    interface: Writer,
    drained: [sink_buffers * constants.record_len_max]u8 = undefined,
    drained_len: usize = 0,
    /// The length of `drained` after each drain.
    drain_ends: [drains_max]usize = undefined,
    drain_count: usize = 0,
    fails: bool = false,

    fn init(sink: *Sink, buffer: []u8) void {
        sink.* = .{ .interface = .{ .vtable = &.{ .drain = drain }, .buffer = buffer } };
    }

    fn drain(writer: *Writer, data: []const []const u8, splat: usize) Writer.Error!usize {
        const sink: *Sink = @fieldParentPtr("interface", writer);
        if (sink.fails) return error.WriteFailed;
        sink.append(writer.buffered());
        writer.end = 0;
        var taken: usize = 0;
        for (data[0 .. data.len - 1]) |bytes| {
            sink.append(bytes);
            taken += bytes.len;
        }
        for (0..splat) |_| {
            sink.append(data[data.len - 1]);
            taken += data[data.len - 1].len;
        }
        sink.drain_ends[sink.drain_count] = sink.drained_len;
        sink.drain_count += 1;
        return taken;
    }

    fn append(sink: *Sink, bytes: []const u8) void {
        @memcpy(sink.drained[sink.drained_len..][0..bytes.len], bytes);
        sink.drained_len += bytes.len;
    }

    fn drained_bytes(sink: *const Sink) []const u8 {
        return sink.drained[0..sink.drained_len];
    }
};

test "a logger with a writer writes each record after the records that the writer holds" {
    var buffer: [constants.record_len_max]u8 = undefined;
    var writer: Writer = .fixed(&buffer);
    var logger: Plain = undefined;
    logger.init(.{ .writer = &writer }, &.{ .prefix = "api" });
    logger.info(&.{}, "served", .{ .status = 200 });
    logger.warn(&.{}, "slow", .{ .status = 504 });
    // `Config.level` removes `debug`, and the logger's level removes nothing at `always`.
    logger.debug(&.{}, "off", .{});
    logger.always(&.{}, "", .{ .done = true });
    try testing.expectEqualStrings(
        "level=info prefix=api msg=served status=200\nlevel=warn prefix=api msg=slow status=504\nprefix=api done=true\n",
        writer.buffered(),
    );
    // The logger's level removes `warn`.
    const end = writer.end;
    var quiet: Plain = undefined;
    quiet.init(.{ .writer = &writer }, &.{ .level = .err });
    quiet.warn(&.{}, "off", .{});
    try testing.expectEqual(end, writer.end);
    try testing.expectEqual(0, logger.dropped_records + quiet.dropped_records);
}

test "a fixed writer with too little room drops the record and counts it, at each length" {
    var buffer: [constants.record_len_max + 1]u8 = @splat('#');
    var writer: Writer = .fixed(buffer[0..constants.record_len_max]);
    for (0..served.len) |room| {
        var logger: Plain = undefined;
        logger.init(.{ .writer = &writer }, &.{});
        writer.end = constants.record_len_max - room;
        log_served(&logger);
        try testing.expectEqual(constants.record_len_max - room, writer.end);
        try testing.expectEqual(1, logger.dropped_records);
        // The encoder may write into the free buffer, and never past it.
        try testing.expectEqual('#', buffer[constants.record_len_max]);
    }
    var logger: Plain = undefined;
    logger.init(.{ .writer = &writer }, &.{});
    writer.end = constants.record_len_max - served.len;
    log_served(&logger);
    try testing.expectEqual(constants.record_len_max, writer.end);
    try testing.expectEqual(0, logger.dropped_records);
    try testing.expectEqualStrings(served, buffer[constants.record_len_max - served.len .. constants.record_len_max]);
}

test "the record after a drop follows a record of the count, and that record can drop too" {
    const short = "level=info msg=x\n";
    comptime std.debug.assert(short.len < dropped_one.len);
    var buffer: [constants.record_len_max]u8 = undefined;
    var writer: Writer = .fixed(&buffer);
    var logger: Plain = undefined;
    logger.init(.{ .writer = &writer }, &.{});
    writer.end = buffer.len - 1;
    log_served(&logger);
    try testing.expectEqual(1, logger.dropped_records);
    // Room for the call's record, but not for the record of the count before it.
    writer.end = buffer.len - short.len;
    logger.info(&.{}, "x", .{});
    try testing.expectEqual(2, logger.dropped_records);
    try testing.expectEqual(buffer.len - short.len, writer.end);
    writer.end = 0;
    logger.info(&.{}, "x", .{});
    try testing.expectEqual(0, logger.dropped_records);
    try testing.expectEqualStrings(dropped_two ++ short, writer.buffered());
}

test "a sink drains whole records, at each length of its buffer" {
    var buffer: [constants.record_len_max + served.len]u8 = undefined;
    for (constants.record_len_max..buffer.len + 1) |buffer_len| {
        var sink: Sink = undefined;
        sink.init(buffer[0..buffer_len]);
        var logger: Plain = undefined;
        logger.init(.{ .writer = &sink.interface }, &.{});
        const records = buffer_len / served.len + 3;
        for (0..records) |_| log_served(&logger);
        try sink.interface.flush();
        try testing.expectEqual(0, logger.dropped_records);
        try testing.expectEqual(records * served.len, sink.drained_len);
        for (0..records) |index| try testing.expectEqualStrings(served, sink.drained_bytes()[index * served.len ..][0..served.len]);
        // Each drain takes whole records: each of the same length.
        var start: usize = 0;
        for (sink.drain_ends[0..sink.drain_count]) |drain_end| {
            try testing.expectEqual(0, (drain_end - start) % served.len);
            start = drain_end;
        }
    }
}

test "each_record flushes the writer after each record, and when_full does not" {
    var buffer: [constants.record_len_max]u8 = undefined;
    var sink: Sink = undefined;
    sink.init(&buffer);
    var logger: Plain = undefined;
    logger.init(.{ .writer = &sink.interface }, &.{ .flush = .each_record });
    for (1..4) |count| {
        log_served(&logger);
        try testing.expectEqual(0, sink.interface.end);
        try testing.expectEqual(count * served.len, sink.drained_len);
        try testing.expectEqual(count, sink.drain_count);
    }
    var held: Plain = undefined;
    held.init(.{ .writer = &sink.interface }, &.{});
    log_served(&held);
    try testing.expectEqual(served.len, sink.interface.end);
    try testing.expectEqual(3, sink.drain_count);
}

test "a flush that fails drops the record, and the record after the sink recovers follows the count" {
    var buffer: [constants.record_len_max]u8 = undefined;
    var sink: Sink = undefined;
    sink.init(&buffer);
    var logger: Plain = undefined;
    logger.init(.{ .writer = &sink.interface }, &.{});
    @memset(&buffer, '#');
    sink.interface.end = buffer.len - 4;
    sink.fails = true;
    log_served(&logger);
    try testing.expectEqual(1, logger.dropped_records);
    try testing.expectEqual(buffer.len - 4, sink.interface.end);
    sink.fails = false;
    log_served(&logger);
    try testing.expectEqual(0, logger.dropped_records);
    try testing.expectEqual(buffer.len - 4, sink.drained_len);
    try testing.expectEqualStrings(dropped_one ++ served, sink.interface.buffered());
}

test "a failed flush of each_record leaves the record in the writer, and counts nothing" {
    var buffer: [constants.record_len_max]u8 = undefined;
    var sink: Sink = undefined;
    sink.init(&buffer);
    var logger: Plain = undefined;
    logger.init(.{ .writer = &sink.interface }, &.{ .flush = .each_record });
    sink.fails = true;
    log_served(&logger);
    try testing.expectEqual(0, logger.dropped_records);
    try testing.expectEqualStrings(served, sink.interface.buffered());
    sink.fails = false;
    log_served(&logger);
    try testing.expectEqual(0, sink.interface.end);
    try testing.expectEqualStrings(fuzz_input.repeat(served, 2), sink.drained_bytes());
}

test "a child takes its own writer, and starts with no dropped record" {
    var full: [constants.record_len_max]u8 = undefined;
    var full_writer: Writer = .fixed(&full);
    var root: Plain = undefined;
    root.init(.{ .writer = &full_writer }, &.{});
    full_writer.end = full.len;
    log_served(&root);
    try testing.expectEqual(1, root.dropped_records);
    var buffer: [constants.record_len_max]u8 = undefined;
    var writer: Writer = .fixed(&buffer);
    var child: Plain = undefined;
    try child.init_with(&root, .{ .writer = &writer }, .{ .worker = 3 });
    try testing.expectEqual(0, child.dropped_records);
    log_served(&child);
    try testing.expectEqualStrings("level=info msg=served worker=3 status=200\n", writer.buffered());
    try testing.expectEqual(1, root.dropped_records);
}

test "a child with a writer writes to its writer, and not into the ring of its parent" {
    var storage: [constants.record_len_max]u8 align(constants.record_align) = undefined;
    var ring: Ring = undefined;
    ring.init(&storage);
    var root: Plain = undefined;
    root.init(.{ .ring = &ring }, &.{});
    var buffer: [constants.record_len_max]u8 = undefined;
    var writer: Writer = .fixed(&buffer);
    var child: Plain = undefined;
    try child.init_with(&root, .{ .writer = &writer }, .{ .worker = 3 });
    log_served(&child);
    try testing.expectEqualStrings("level=info msg=served worker=3 status=200\n", writer.buffered());
    try testing.expectEqual(0, ring.producer.index.load(.monotonic));
}
