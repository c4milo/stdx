//! The tests of `Logger.print` (logger.zig): a record reaches a `std.Io.Writer` whole or not at
//! all (decision 91, **The module**). A fixed writer has no sink, so its flush frees no room. The
//! writer `Sink` drains into an array, and records where each drain ends.

const std = @import("std");
const testing = std.testing;
const Logger = @import("logger.zig").Logger;
const Writer = std.Io.Writer;

const Plain = Logger(.{ .format = .logfmt, .level = .info });

/// The record that `print_served` writes, and its status.
const served = "level=info msg=served status=200\n";
const served_status = 200;

/// The records that a test of `Sink` writes, and the most drains that they take: one for each
/// record, and one for the last flush.
const records_max = 4;
const drains_max = records_max + 1;

fn print_served(logger: *const Plain, writer: *Writer) !void {
    try logger.print(.info, writer, &.{}, "served", .{ .status = served_status });
}

/// A writer whose drain appends the buffered bytes and the drain's data to `drained`. With
/// `fails`, each drain fails.
const Sink = struct {
    interface: Writer,
    drained: [records_max * served.len]u8 = undefined,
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
};

test "print writes the record of format after the records that the writer holds" {
    var logger: Plain = undefined;
    logger.init(null, &.{ .prefix = "api" });
    var buffer: [256]u8 = undefined;
    var writer: Writer = .fixed(&buffer);
    try logger.print(.info, &writer, &.{}, "served", .{ .status = 200 });
    try logger.print(.warn, &writer, &.{}, "slow", .{ .status = 504 });
    // `Config.level` removes `debug`, and the logger's level removes nothing at `always`.
    try logger.print(.debug, &writer, &.{}, "off", .{});
    try logger.print(.always, &writer, &.{}, "", .{ .done = true });
    try testing.expectEqualStrings(
        "level=info prefix=api msg=served status=200\nlevel=warn prefix=api msg=slow status=504\nprefix=api done=true\n",
        writer.buffered(),
    );
    // The logger's level removes `warn`.
    const end = writer.end;
    var quiet: Plain = undefined;
    quiet.init(null, &.{ .level = .err });
    try quiet.print(.warn, &writer, &.{}, "off", .{});
    try testing.expectEqual(end, writer.end);
}

test "print into a fixed writer with too little room writes nothing, at each length" {
    var logger: Plain = undefined;
    logger.init(null, &.{});
    for (0..served.len) |len| {
        var buffer: [served.len + 1]u8 = @splat('#');
        var writer: Writer = .fixed(buffer[0..len]);
        try testing.expectError(error.NoSpaceLeft, print_served(&logger, &writer));
        try testing.expectEqual(0, writer.end);
        try testing.expectEqual('#', buffer[len]);
    }
    var buffer: [2 * served.len - 1]u8 = undefined;
    var writer: Writer = .fixed(&buffer);
    try print_served(&logger, &writer);
    try testing.expectError(error.NoSpaceLeft, print_served(&logger, &writer));
    try testing.expectEqualStrings(served, writer.buffered());
}

test "print drains whole records into a sink, at each length of its buffer" {
    var logger: Plain = undefined;
    logger.init(null, &.{});
    var buffer: [records_max * served.len]u8 = undefined;
    for (served.len..buffer.len + 1) |buffer_len| {
        var sink: Sink = undefined;
        sink.init(buffer[0..buffer_len]);
        for (0..records_max) |_| try print_served(&logger, &sink.interface);
        try sink.interface.flush();
        try testing.expectEqualStrings(served ** records_max, sink.drained[0..sink.drained_len]);
        // Each drain takes whole records: each of the same length.
        var start: usize = 0;
        for (sink.drain_ends[0..sink.drain_count]) |drain_end| {
            try testing.expectEqual(0, (drain_end - start) % served.len);
            start = drain_end;
        }
    }
}

test "a record longer than the writer's buffer goes out not at all, after the records before it" {
    var logger: Plain = undefined;
    logger.init(null, &.{});
    var buffer: [served.len + 8]u8 = undefined;
    var sink: Sink = undefined;
    sink.init(&buffer);
    try print_served(&logger, &sink.interface);
    try testing.expectError(error.NoSpaceLeft, logger.print(.info, &sink.interface, &.{}, "served", .{
        .path = "/a/long/path/that/fills/the/buffer",
    }));
    try testing.expectEqual(0, sink.interface.end);
    try testing.expectEqualStrings(served, sink.drained[0..sink.drained_len]);
}

test "a flush that fails gives error.WriteFailed, and the writer holds no byte of the record" {
    var logger: Plain = undefined;
    logger.init(null, &.{});
    var buffer: [served.len + 8]u8 = undefined;
    var sink: Sink = undefined;
    sink.init(&buffer);
    try print_served(&logger, &sink.interface);
    sink.fails = true;
    try testing.expectError(error.WriteFailed, print_served(&logger, &sink.interface));
    try testing.expectEqualStrings(served, sink.interface.buffered());
    try testing.expectEqual(0, sink.drained_len);
}
