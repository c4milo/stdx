//! A record of `.text`: the time, the level's word, the caller, the prefix and the message, then
//! the logger's context and the fields of the call, one space apart, then a line feed (decisions
//! 93 and 94, **Text**). A part that the record does not hold goes out with no space.

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const json = @import("json");
const constants = @import("constants.zig");
const mask = @import("mask.zig");
const record = @import("record.zig");
const text = @import("text.zig");
const time = @import("time.zig");
const value = @import("value.zig");

const Level = record.Level;
const Place = record.Place;

/// The word of `level`, in capitals and padded with spaces to five columns, or null for `always`,
/// which writes none (decision 94, **Text**).
fn level_word(comptime level: Level) ?[]const u8 {
    return switch (level) {
        .always => null,
        .err => "ERROR",
        .warn => "WARN ",
        .info => "INFO ",
        .debug => "DEBUG",
    };
}

comptime {
    for (std.enums.values(Level)) |level| {
        if (level_word(level)) |word| assert(word.len == level_word(.err).?.len);
    }
}

/// Writes one record, or returns `error.NoSpaceLeft`. The time goes out in `layout`, as the local
/// time of `head.utc_offset_minutes`. Each field that `masks` names writes its mask's text, as in
/// `.logfmt` (decision 92). The record holds one line feed, its last byte (decision 91).
pub fn write(
    writer: *codec.Writer,
    comptime level: Level,
    comptime masks: []const mask.FieldMask,
    comptime layout: time.Layout,
    head: *const record.Head,
    stamp: *const record.Stamp,
    comptime message: []const u8,
    fields: anytype,
) error{NoSpaceLeft}!void {
    assert(head.prefix.len <= constants.prefix_len_max);
    assert(head.context.len <= constants.context_len_max);
    var place: Place = .first;
    if (stamp.time) |stamp_time| {
        try time.write_layout(writer, stamp_time, layout, head.utc_offset_minutes);
        place = .after;
    }
    if (comptime level_word(level)) |word| {
        try writer.write_all(record.opening(" " ++ word, place));
        place = .after;
    }
    if (stamp.caller) |caller| {
        try write_caller(writer, caller, place);
        place = .after;
    }
    if (head.prefix.len > 0) {
        try writer.write_all(record.opening(" ", place));
        try text.write_escaped(writer, head.prefix);
        try writer.write_octet(':');
        place = .after;
    }
    // A message holds no control character, which the compile checks (decision 91), so it goes
    // out as it is (decision 93).
    if (message.len > 0) {
        try writer.write_all(record.opening(comptime " " ++ message, place));
        place = .after;
    }
    if (head.context.len > 0) {
        try writer.write_all(record.opening(head.context, place));
        place = .after;
    }
    try write_fields(writer, masks, head.keyed_hash, fields, head.value_len_max, place);
    try writer.write_octet('\n');
}

/// Writes each field of `fields` as `name=value`, a space before it, but before the first field
/// when `place` is `.first`. A field that `masks` names writes its mask's text in place of its
/// value, in the form of `.logfmt`, which needs no quotes in `.text`.
pub fn write_fields(
    writer: *codec.Writer,
    comptime masks: []const mask.FieldMask,
    keyed_hash: *const mask.OptionalKeyedHash,
    fields: anytype,
    value_len_max: u32,
    place: Place,
) error{NoSpaceLeft}!void {
    const Fields = @TypeOf(fields);
    comptime value.check_fields(Fields);
    inline for (@typeInfo(Fields).@"struct".fields, 0..) |field, index| {
        const pair = " " ++ field.name ++ "=";
        try writer.write_all(if (index == 0) record.opening(pair, place) else pair);
        const field_value = @field(fields, field.name);
        if (comptime mask.of(masks, field.name)) |field_mask| {
            try mask.write(writer, field_mask, .logfmt, keyed_hash, field_value, value_len_max);
        } else {
            try text.write_value(writer, field_value, value_len_max);
        }
    }
}

/// Writes the caller as `<file:line>`: the last directory and the file of the call, with the
/// escapes of `.text` and no quotes, then a colon and the line (decision 94).
fn write_caller(writer: *codec.Writer, caller: std.builtin.SourceLocation, place: Place) error{NoSpaceLeft}!void {
    var digits: json.number_text.Buffer = undefined;
    try writer.write_all(record.opening(" <", place));
    try text.write_escaped(writer, record.caller_file(caller.file));
    try writer.write_octet(':');
    try writer.write_all(json.number_text.unsigned(&digits, caller.line));
    try writer.write_octet('>');
}

// Tests.

const testing = std.testing;

/// The room of each record that a test writes.
const test_buffer_len = 256;

/// 2026-12-06T17:04:05.123Z.
const recorded_milliseconds = 1_796_576_645_123;

fn expect_record(
    expected: []const u8,
    comptime level: Level,
    comptime layout: time.Layout,
    head: *const record.Head,
    stamp: *const record.Stamp,
    comptime message: []const u8,
    fields: anytype,
) !void {
    var buffer: [test_buffer_len]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    try write(&writer, level, &.{}, layout, head, stamp, message, fields);
    try testing.expectEqualStrings(expected, writer.written());
}

const empty_head: record.Head = .{ .prefix = "", .context = "", .value_len_max = constants.value_len_max_default, .keyed_hash = &mask.no_keyed_hash };

fn location(file: [:0]const u8, line: u32) std.builtin.SourceLocation {
    return .{ .module = "m", .file = file, .fn_name = "f", .line = line, .column = 1 };
}

test "a record writes its parts in order, one space apart, then the context and the fields" {
    const head: record.Head = .{ .prefix = "api", .context = " worker=3", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    const stamp: record.Stamp = .{ .time = .{ .unix_milliseconds = recorded_milliseconds }, .caller = location("src/sub/main.zig", 42) };
    try expect_record(
        "2026/12/06 17:04:05 INFO  <sub/main.zig:42> api: served worker=3 status=200 path=\"/a b\"\n",
        .info,
        .date_clock,
        &head,
        &stamp,
        "served",
        .{ .status = 200, .path = "/a b" },
    );
    try expect_record(
        "2026-12-06T17:04:05.123Z ERROR <sub/main.zig:42> api: no route worker=3 err=boom\n",
        .err,
        .rfc3339,
        &head,
        &stamp,
        "no route",
        .{ .err = error.boom },
    );
    try expect_record("17:04:05 DEBUG served\n", .debug, .clock, &empty_head, &.{ .time = stamp.time }, "served", .{});
    try expect_record("WARN  served\n", .warn, .clock, &empty_head, &.{}, "served", .{});
    try expect_record("INFO  request done\n", .info, .clock, &empty_head, &.{}, "request done", .{});
    try expect_record("INFO  say \"hi\"\n", .info, .clock, &empty_head, &.{}, "say \"hi\"", .{});
}

test "a part that the record does not hold goes out with no space" {
    const head: record.Head = .{ .prefix = "api", .context = " worker=3", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    const context_only: record.Head = .{ .prefix = "", .context = " worker=3", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    const time_stamp: record.Stamp = .{ .time = .{ .unix_milliseconds = recorded_milliseconds } };
    try expect_record("INFO \n", .info, .clock, &empty_head, &.{}, "", .{});
    try expect_record("\n", .always, .clock, &empty_head, &.{}, "", .{});
    try expect_record("served\n", .always, .clock, &empty_head, &.{}, "served", .{});
    try expect_record("INFO  a=1\n", .info, .clock, &empty_head, &.{}, "", .{ .a = 1 });
    try expect_record("a=1 b=true\n", .always, .clock, &empty_head, &.{}, "", .{ .a = 1, .b = true });
    try expect_record("worker=3 a=1\n", .always, .clock, &context_only, &.{}, "", .{ .a = 1 });
    try expect_record("api: worker=3\n", .always, .clock, &head, &.{}, "", .{});
    try expect_record("<a/b.zig:7> x\n", .always, .clock, &empty_head, &.{ .caller = location("a/b.zig", 7) }, "x", .{});
    try expect_record("17:04:05 api: x worker=3\n", .always, .clock, &head, &time_stamp, "x", .{});
    try expect_record("2026/12/06 17:04:05 <a.zig:1> served status=200\n", .always, .date_clock, &empty_head, &.{
        .time = time_stamp.time,
        .caller = location("a.zig", 1),
    }, "served", .{ .status = 200 });
}

test "the prefix and the file of the caller take the escapes of a value, with no quotes" {
    const escapes: record.Head = .{ .prefix = "a\x1bb \"c\"\n\u{85}\xff", .context = "", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    try expect_record("INFO  a\\x1bb \\\"c\\\"\\n\\u0085\\ufffd: m\n", .info, .clock, &escapes, &.{}, "m", .{});
    const stamp: record.Stamp = .{ .caller = location("a/b c/d\x07\u{10ffff}\\.zig", 12) };
    try expect_record("INFO  <b c/d\\a\\U0010ffff\\.zig:12> m\n", .info, .clock, &empty_head, &stamp, "m", .{});
    try expect_record("INFO  <:3> m\n", .info, .clock, &empty_head, &.{ .caller = location("", 3) }, "m", .{});
}

test "the time goes out as the local time of the head's offset" {
    var head = empty_head;
    head.utc_offset_minutes = -300;
    const stamp: record.Stamp = .{ .time = .{ .unix_milliseconds = recorded_milliseconds } };
    try expect_record("2026-12-06T12:04:05.123-05:00 INFO  x\n", .info, .rfc3339, &head, &stamp, "x", .{});
    try expect_record("2026/12/06 12:04:05 INFO  x\n", .info, .date_clock, &head, &stamp, "x", .{});
    try expect_record("12:04:05 INFO  x\n", .info, .clock, &head, &stamp, "x", .{});
}

test "a masked field writes its mask's text, and the others go out as text values" {
    const masks = [_]mask.FieldMask{ .{ .name = "email", .mask = .redact }, .{ .name = "card", .mask = .redact } };
    var buffer: [test_buffer_len]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    const absent: ?[]const u8 = null;
    try write(&writer, .info, &masks, .clock, &empty_head, &.{}, "signed up", .{
        .email = "alice@example.com",
        .e_mail = "bob example",
        .card = absent,
        .plan = absent,
        .note = "",
    });
    try testing.expectEqualStrings(
        "INFO  signed up email=[redacted] e_mail=\"bob example\" card=[redacted] plan=null note=\"\"\n",
        writer.written(),
    );
}

test "a record with no room fails at each length, and writes nothing past the buffer" {
    const expected = "17:04:05 INFO  <a/b.zig:7> api: served path=\"/a b\"\n";
    const head: record.Head = .{ .prefix = "api", .context = "", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    const stamp: record.Stamp = .{ .time = .{ .unix_milliseconds = recorded_milliseconds }, .caller = location("a/b.zig", 7) };
    for (0..expected.len) |len| {
        var buffer: [expected.len + 1]u8 = @splat('#');
        var writer: codec.Writer = .init(buffer[0..len]);
        try testing.expectError(error.NoSpaceLeft, write(&writer, .info, &.{}, .clock, &head, &stamp, "served", .{ .path = "/a b" }));
        try testing.expectEqual('#', buffer[len]);
    }
    try expect_record(expected, .info, .clock, &head, &stamp, "served", .{ .path = "/a b" });
}
