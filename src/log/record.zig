//! A record of the `.logfmt` format: the pairs that a record writes itself, then the logger's
//! context, then the fields of the call, then a line feed (decision 94, **The order and the
//! names**). Each name, with its separators, is one comptime string (claim L1).

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const json = @import("json");
const constants = @import("constants.zig");
const logfmt = @import("logfmt.zig");
const mask = @import("mask.zig");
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

/// What a call adds to its record: a time from the caller's clock (decision 5), and the location
/// of the call from `@src()`, which the `caller` pair names. A stamp of `.{}` writes neither.
pub const Stamp = struct {
    time: ?time.Time = null,
    caller: ?std.builtin.SourceLocation = null,
};

/// The parts of a record that come from its logger.
pub const Head = struct {
    /// The logger's prefix, or the empty string for none.
    prefix: []const u8,
    /// The fields of `init_with`, encoded once (claim L2).
    context: []const u8,
    value_len_max: u32,
    /// The key of each `.keyed_hash` field (decision 92).
    keyed_hash: *const mask.OptionalKeyedHash,
};

/// Writes one record, or returns `error.NoSpaceLeft`. Its own pairs come in the order of
/// `value.reserved_names`, and an empty message writes no `msg` (decision 94). The record holds
/// one line feed, its last byte (decision 91, **Values from the network**). Each field that
/// `masks` names writes its mask's text (decision 92).
pub fn write(
    writer: *codec.Writer,
    comptime level: Level,
    comptime masks: []const mask.FieldMask,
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
    if (stamp.caller) |caller| try write_caller(writer, caller);
    if (head.prefix.len > 0) {
        try writer.write_all(" prefix=");
        try logfmt.write_string(writer, head.prefix, constants.prefix_len_max);
    }
    if (message.len > 0) try writer.write_all(comptime " msg=" ++ logfmt.message_text(message));
    try writer.write_all(head.context);
    try write_fields(writer, masks, head.keyed_hash, fields, head.value_len_max);
    try writer.write_octet('\n');
}

/// Writes each field of `fields` as a pair, a space before it. A field that `masks` names writes
/// its mask's text in place of its value.
pub fn write_fields(
    writer: *codec.Writer,
    comptime masks: []const mask.FieldMask,
    keyed_hash: *const mask.OptionalKeyedHash,
    fields: anytype,
    value_len_max: u32,
) error{NoSpaceLeft}!void {
    const Fields = @TypeOf(fields);
    comptime value.check_fields(Fields);
    inline for (@typeInfo(Fields).@"struct".fields) |field| {
        try writer.write_all(" " ++ field.name ++ "=");
        const field_value = @field(fields, field.name);
        if (comptime mask.of(masks, field.name)) |field_mask| {
            try mask.write(writer, field_mask, keyed_hash, field_value, value_len_max);
        } else {
            try value.write_logfmt(writer, field_value, value_len_max);
        }
    }
}

/// Writes the `caller` pair: the last directory and the file of the call, a colon and the line,
/// as one value (decision 94).
fn write_caller(writer: *codec.Writer, caller: std.builtin.SourceLocation) error{NoSpaceLeft}!void {
    var digits: json.number_text.Buffer = undefined;
    const line = json.number_text.unsigned(&digits, caller.line);
    const file = caller_file(caller.file);
    try writer.write_all(" caller=");
    // The colon and the line are `bare-char`s, so the file alone decides the quotes.
    if (logfmt.all_bare(file)) {
        try writer.write_all(file);
        try writer.write_octet(':');
        try writer.write_all(line);
        return;
    }
    try writer.write_octet('"');
    try logfmt.write_quoted(writer, file);
    try writer.write_octet(':');
    try writer.write_all(line);
    try writer.write_octet('"');
}

/// The last directory and the file of `path`: the bytes after its last "/" but one, or all of
/// them when it holds one "/" or none.
fn caller_file(path: []const u8) []const u8 {
    const last = std.mem.lastIndexOfScalar(u8, path, '/') orelse return path;
    const before = std.mem.lastIndexOfScalar(u8, path[0..last], '/') orelse return path;
    assert(before < last);
    return path[before + 1 ..];
}

// Tests.

const testing = std.testing;

/// The room of each record that a test writes.
const test_buffer_len = 256;

fn expect_record(expected: []const u8, comptime level: Level, head: *const Head, stamp: *const Stamp, comptime message: []const u8, fields: anytype) !void {
    var buffer: [test_buffer_len]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    try write(&writer, level, &.{}, head, stamp, message, fields);
    try testing.expectEqualStrings(expected, writer.written());
}

const empty_head: Head = .{ .prefix = "", .context = "", .value_len_max = constants.value_len_max_default, .keyed_hash = &mask.no_keyed_hash };

test "a record writes its own pairs, then the context, then the fields" {
    try expect_record("level=info msg=served\n", .info, &empty_head, &.{}, "served", .{});
    try expect_record("level=info a=1\n", .info, &empty_head, &.{}, "", .{ .a = 1 });
    try expect_record("level=warn\n", .warn, &empty_head, &.{}, "", .{});
    try expect_record(
        "time=2026-12-06T17:04:05.123Z level=error prefix=\"a b\" msg=\"no route\" worker=3 status=404\n",
        .err,
        &.{ .prefix = "a b", .context = " worker=3", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash },
        &.{ .time = .{ .unix_milliseconds = 1_796_576_645_123 } },
        "no route",
        .{ .status = 404 },
    );
}

fn location(file: [:0]const u8, line: u32) std.builtin.SourceLocation {
    return .{ .module = "m", .file = file, .fn_name = "f", .line = line, .column = 1 };
}

test "the caller goes out as one value, before the prefix" {
    const head: Head = .{ .prefix = "api", .context = "", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    try expect_record("level=debug caller=a/b.zig:7 prefix=api msg=x\n", .debug, &head, &.{ .caller = location("a/b.zig", 7) }, "x", .{});
    try expect_record("level=warn caller=\"a b.zig:12\" msg=x\n", .warn, &empty_head, &.{ .caller = location("a b.zig", 12) }, "x", .{});
    try expect_record("level=info caller=null:1\n", .info, &empty_head, &.{ .caller = location("null", 1) }, "", .{});
    try expect_record("level=info caller=:3\n", .info, &empty_head, &.{ .caller = location("", 3) }, "", .{});
}

test "a masked field writes its mask's text in its place, and the others go out raw" {
    const masks = [_]mask.FieldMask{ .{ .name = "email", .mask = .redact }, .{ .name = "card", .mask = .redact } };
    var buffer: [test_buffer_len]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    const absent: ?[]const u8 = null;
    try write(&writer, .info, &masks, &empty_head, &.{}, "signed up", .{
        .email = "alice@example.com",
        .e_mail = "bob@example.com",
        .card = absent,
        .plan = "pro",
    });
    try testing.expectEqualStrings(
        "level=info msg=\"signed up\" email=[redacted] e_mail=bob@example.com card=[redacted] plan=pro\n",
        writer.written(),
    );
}

test "the caller keeps the last directory and the file" {
    try testing.expectEqualStrings("main.zig", caller_file("main.zig"));
    try testing.expectEqualStrings("sub/inner.zig", caller_file("sub/inner.zig"));
    try testing.expectEqualStrings("charm/main.go", caller_file("/a/tools/charm/main.go"));
    try testing.expectEqualStrings("b/", caller_file("a/b/"));
    try testing.expectEqualStrings("/a", caller_file("/a"));
    try testing.expectEqualStrings("", caller_file(""));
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
    const head: Head = .{ .prefix = "api", .context = "", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    for (0..expected.len) |len| {
        var buffer: [expected.len + 1]u8 = @splat('#');
        var writer: codec.Writer = .init(buffer[0..len]);
        try testing.expectError(error.NoSpaceLeft, write(&writer, .info, &.{}, &head, &.{}, "served", .{ .path = "/a b" }));
        try testing.expectEqual('#', buffer[len]);
    }
}
