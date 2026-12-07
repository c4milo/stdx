//! A record of the `.logfmt` format: the pairs that a record writes itself, then the logger's
//! context, then the fields of the call, then a line feed (decision 91, **The formats**). Each
//! name, with its separators, is one comptime string (claim L1).

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const json = @import("json");
const constants = @import("constants.zig");
const logfmt = @import("logfmt.zig");
const time = @import("time.zig");
const value = @import("value.zig");

/// The severity of a record, the most severe first, as `std.log`'s levels are.
pub const Level = enum(u2) {
    err,
    warn,
    info,
    debug,

    /// The value of a record's `level` pair.
    pub fn text(level: Level) []const u8 {
        return switch (level) {
            .err => "error",
            .warn => "warn",
            .info => "info",
            .debug => "debug",
        };
    }

    /// Whether a filter at `threshold` keeps a record at `level`: a record as severe as the
    /// threshold, or more severe.
    pub fn keeps(threshold: Level, level: Level) bool {
        return @intFromEnum(level) <= @intFromEnum(threshold);
    }
};

/// What a call adds to its record: a time from the caller's clock (decision 5), and a source
/// location from `@src()`. A stamp of `.{}` writes neither.
pub const Stamp = struct {
    time: ?time.Time = null,
    source: ?std.builtin.SourceLocation = null,
};

/// The parts of a record that come from its logger.
pub const Head = struct {
    /// The logger's prefix, or the empty string for none.
    prefix: []const u8,
    /// The fields of `init_with`, encoded once (claim L2).
    context: []const u8,
    value_len_max: u32,
};

/// Writes one record, or returns `error.NoSpaceLeft`. The record holds one line feed, its last
/// byte (decision 91, **Values from the network**).
pub fn write(
    writer: *codec.Writer,
    comptime level: Level,
    head: *const Head,
    stamp: *const Stamp,
    comptime message: []const u8,
    fields: anytype,
) error{NoSpaceLeft}!void {
    assert(head.prefix.len <= constants.prefix_len_max);
    assert(head.context.len <= constants.context_len_max);
    if (stamp.time) |stamp_time| {
        try writer.write_all("time=");
        try time.write(writer, stamp_time);
        try writer.write_octet(' ');
    }
    try writer.write_all(comptime "level=" ++ level.text());
    if (head.prefix.len > 0) {
        try writer.write_all(" prefix=");
        try logfmt.write_string(writer, head.prefix, constants.prefix_len_max);
    }
    try writer.write_all(comptime " msg=" ++ logfmt.message_text(message));
    if (stamp.source) |source| try write_source(writer, source);
    try writer.write_all(head.context);
    try write_fields(writer, fields, head.value_len_max);
    try writer.write_octet('\n');
}

/// Writes each field of `fields` as a pair, a space before it.
pub fn write_fields(writer: *codec.Writer, fields: anytype, value_len_max: u32) error{NoSpaceLeft}!void {
    const Fields = @TypeOf(fields);
    comptime value.check_fields(Fields);
    inline for (@typeInfo(Fields).@"struct".fields) |field| {
        try writer.write_all(" " ++ field.name ++ "=");
        try value.write_logfmt(writer, @field(fields, field.name), value_len_max);
    }
}

/// Writes the `source` pair: the file, a colon and the line, as one value.
fn write_source(writer: *codec.Writer, source: std.builtin.SourceLocation) error{NoSpaceLeft}!void {
    var digits: json.number_text.Buffer = undefined;
    const line = json.number_text.unsigned(&digits, source.line);
    try writer.write_all(" source=");
    if (logfmt.is_bare(source.file)) {
        try writer.write_all(source.file);
        try writer.write_octet(':');
        try writer.write_all(line);
        return;
    }
    try writer.write_octet('"');
    try logfmt.write_quoted(writer, source.file);
    try writer.write_octet(':');
    try writer.write_all(line);
    try writer.write_octet('"');
}

// Tests.

const testing = std.testing;

/// The room of each record that a test writes.
const test_buffer_len = 256;

fn expect_record(expected: []const u8, comptime level: Level, head: *const Head, stamp: *const Stamp, comptime message: []const u8, fields: anytype) !void {
    var buffer: [test_buffer_len]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    try write(&writer, level, head, stamp, message, fields);
    try testing.expectEqualStrings(expected, writer.written());
}

const empty_head: Head = .{ .prefix = "", .context = "", .value_len_max = constants.value_len_max_default };

test "a record writes its own pairs, then the context, then the fields" {
    try expect_record("level=info msg=served\n", .info, &empty_head, &.{}, "served", .{});
    try expect_record(
        "time=2026-12-06T17:04:05.123Z level=error prefix=\"a b\" msg=\"no route\" worker=3 status=404\n",
        .err,
        &.{ .prefix = "a b", .context = " worker=3", .value_len_max = 64 },
        &.{ .time = .{ .unix_milliseconds = 1_796_576_645_123 } },
        "no route",
        .{ .status = 404 },
    );
}

test "the source location goes out as one value" {
    const source: std.builtin.SourceLocation = .{ .module = "m", .file = "a/b.zig", .fn_name = "f", .line = 7, .column = 1 };
    try expect_record("level=debug msg=x source=a/b.zig:7\n", .debug, &empty_head, &.{ .source = source }, "x", .{});
    const spaced: std.builtin.SourceLocation = .{ .module = "m", .file = "a b.zig", .fn_name = "f", .line = 12, .column = 1 };
    try expect_record("level=warn msg=x source=\"a b.zig:12\"\n", .warn, &empty_head, &.{ .source = spaced }, "x", .{});
}

test "the level's text and its filter" {
    try testing.expectEqualStrings("error", Level.err.text());
    try testing.expectEqualStrings("warn", Level.warn.text());
    try testing.expect(Level.info.keeps(.err));
    try testing.expect(Level.info.keeps(.info));
    try testing.expect(!Level.info.keeps(.debug));
    try testing.expect(!Level.err.keeps(.warn));
}

test "a record with no room fails at each length, and writes nothing past the buffer" {
    const expected = "level=info prefix=api msg=served path=\"/a b\"\n";
    const head: Head = .{ .prefix = "api", .context = "", .value_len_max = 64 };
    for (0..expected.len) |len| {
        var buffer: [expected.len + 1]u8 = @splat('#');
        var writer: codec.Writer = .init(buffer[0..len]);
        try testing.expectError(error.NoSpaceLeft, write(&writer, .info, &head, &.{}, "served", .{ .path = "/a b" }));
        try testing.expectEqual('#', buffer[len]);
    }
}
