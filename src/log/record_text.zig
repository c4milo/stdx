//! A record of `.text`: the time, the level's word, the caller, the prefix and the message, then
//! the logger's context and the fields of the call, one space apart, then a line feed (decisions
//! 93 and 94, **Text**). A part that the record does not hold goes out with no space. The level's
//! word, the caller, the prefix and each field's name and "=" go out in their styles (decision 94,
//! **Colors**), and each text of a style is a comptime string.

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const Claims = @import("claims.zig").Claims;
const json = @import("json");
const constants = @import("constants.zig");
const mask = @import("mask.zig");
const record = @import("record.zig");
const record_text_block = @import("record_text_block.zig");
const style = @import("style.zig");
const text = @import("text.zig");
const time = @import("time.zig");
const value = @import("value.zig");

const Level = record.Level;
const Place = record.Place;
const profile_count = style.profile_count;
const around = style.around;

/// The word of `level`, in capitals, or null for `always`, which writes none (decision 94,
/// **Text**).
fn level_word(comptime level: Level) ?[]const u8 {
    return switch (level) {
        .always => null,
        .err => "ERROR",
        .warn => "WARN",
        .info => "INFO",
        .debug => "DEBUG",
    };
}

/// The columns of each level's word with its padding: those of the longest word.
const level_columns = 5;

comptime {
    var longest: usize = 0;
    for (std.enums.values(Level)) |level| {
        if (level_word(level)) |word| longest = @max(longest, word.len);
    }
    assert(longest == level_columns);
}

/// The word of `level` in each profile, a space before it, and spaces after its style to
/// `level_columns` (decision 94, **Colors**). Null for `always`.
fn level_texts(comptime styles: style.Styles, comptime level: Level) ?[profile_count][]const u8 {
    const word = level_word(level) orelse return null;
    const spaces: [level_columns]u8 = @splat(' ');
    const padding = spaces[word.len..];
    return around(" ", style.styled(styles.of_level(level), word), padding);
}

/// The texts of the caller around its file and line, and of the prefix around its own text, in
/// each profile. Decision 94 fixes their styles.
const caller_openings = around(" ", style.starts(style.caller_style), "<");
const caller_closings = around(">", style.ends(style.caller_style), "");
const prefix_openings = around(" ", style.starts(style.prefix_style), "");
const prefix_closings = around(":", style.ends(style.prefix_style), "");

/// The part of a record that `write_fields` writes: the fields of its first line, or its blocks.
pub const Part = enum { first_line, blocks };

/// The first line of the block of the field `name` in each profile: `record_text_block.indent`,
/// then the name and "=" in their styles.
fn block_name_texts(comptime styles: style.Styles, comptime name: []const u8) [profile_count][]const u8 {
    // Each text of `pair_texts` starts with a space, the last of the indent.
    return around(record_text_block.indent[0 .. record_text_block.indent.len - 1], pair_texts(styles, name), "");
}

/// The field `name` before its value in each profile: a space, the name in its style, then "=" in
/// `style.separator_style`.
fn pair_texts(comptime styles: style.Styles, comptime name: []const u8) [profile_count][]const u8 {
    return comptime table: {
        const names = style.styled(styles.of_name(name), name);
        const separators = style.styled(style.separator_style, "=");
        var texts: [profile_count][]const u8 = undefined;
        for (&texts, names, separators) |*each, styled_name, separator| each.* = " " ++ styled_name ++ separator;
        break :table texts;
    };
}

/// The texts around a field's name in each profile, which a record writes apart from the name
/// without claim L1.
const NameParts = struct {
    /// The text before the name, which ends with the start of the name's style.
    befores: [profile_count][]const u8,
    /// The end of the name's style, then "=" in `style.separator_style`.
    afters: [profile_count][]const u8,
};

/// The texts around the field `name` before its value in each profile, after `before`.
fn name_parts(comptime styles: style.Styles, comptime name: []const u8, comptime before: []const u8) NameParts {
    return comptime parts: {
        const name_style = styles.of_name(name);
        const separators = style.styled(style.separator_style, "=");
        var afters: [profile_count][]const u8 = undefined;
        for (&afters, style.ends(name_style), separators) |*each, end, separator| each.* = end ++ separator;
        break :parts .{ .befores = around(before, style.starts(name_style), ""), .afters = afters };
    };
}

/// Writes the field `name` and "=" in their styles of `profile`, after a space, but for the first
/// pair when `at` is `.first`: one comptime string with claim L1, and apart without it.
fn write_pair_name(writer: *codec.Writer, comptime claims: Claims, comptime styles: style.Styles, profile: style.ColorProfile, comptime name: []const u8, at: Place) error{NoSpaceLeft}!void {
    const index = @backingInt(profile);
    if (comptime claims.comptime_names) return writer.write_all(record.opening((comptime pair_texts(styles, name))[index], at));
    const parts = comptime name_parts(styles, name, " ");
    try record.write_name_apart(writer, record.opening(parts.befores[index], at), name, parts.afters[index]);
}

/// Writes the first line of the block of the field `name` in `profile`: one comptime string with
/// claim L1, and apart without it.
fn write_block_name(writer: *codec.Writer, comptime claims: Claims, comptime styles: style.Styles, profile: style.ColorProfile, comptime name: []const u8) error{NoSpaceLeft}!void {
    const index = @backingInt(profile);
    if (comptime claims.comptime_names) return writer.write_all((comptime block_name_texts(styles, name))[index]);
    const parts = comptime name_parts(styles, name, record_text_block.indent);
    try record.write_name_apart(writer, parts.befores[index], name, parts.afters[index]);
}

/// Writes one record, or returns `error.NoSpaceLeft`. The time goes out in `layout`, as the local
/// time of `head.utc_offset_minutes`. The parts of decision 94's table go out in `styles`, in the
/// texts of `head.color_profile`. Each field that `masks` names writes its mask's text, as in
/// `.logfmt` (decision 92). The blocks of the context, then those of the call, follow the first
/// line, and a line feed ends the record (decision 94 as amended on 2026-12-07).
pub fn write(
    writer: *codec.Writer,
    comptime claims: Claims,
    comptime level: Level,
    comptime masks: []const mask.FieldMask,
    comptime layout: time.Layout,
    comptime styles: style.Styles,
    head: *const record.Head,
    stamp: *const record.Stamp,
    comptime message: []const u8,
    fields: anytype,
) error{NoSpaceLeft}!void {
    assert(head.prefix.len <= constants.prefix_len_max);
    assert(head.context.len + head.context_blocks.len <= constants.context_len_max);
    assert(head.context_blocks.len == 0 or std.mem.startsWith(u8, head.context_blocks, record_text_block.indent));
    const profile = @backingInt(head.color_profile);
    var place: Place = .first;
    if (stamp.time) |stamp_time| {
        try time.write_layout(writer, stamp_time, layout, head.utc_offset_minutes);
        place = .after;
    }
    if (comptime level_texts(styles, level)) |texts| {
        try writer.write_all(record.opening(texts[profile], place));
        place = .after;
    }
    if (stamp.caller) |caller| {
        try write_caller(writer, caller, place, profile);
        place = .after;
    }
    if (head.prefix.len > 0) {
        try writer.write_all(record.opening(prefix_openings[profile], place));
        try text.write_escaped(writer, head.prefix);
        try writer.write_all(prefix_closings[profile]);
        place = .after;
    }
    // A message holds no control character, which the compile checks (decision 91), so it goes
    // out as it is (decision 93). A message of the run time goes out escaped, and cut.
    assert(message.len == 0 or head.runtime_message.len == 0);
    if (message.len > 0) {
        try writer.write_all(record.opening(comptime " " ++ message, place));
        place = .after;
    } else if (head.runtime_message.len > 0) {
        try writer.write_all(record.opening(" ", place));
        try text.write_message(writer, head.runtime_message, head.value_len_max);
        place = .after;
    }
    if (head.context.len > 0) {
        try writer.write_all(record.opening(head.context, place));
        place = .after;
    }
    try write_fields(writer, claims, masks, styles, head.color_profile, head.keyed_hash, fields, head.value_len_max, place, .first_line);
    try writer.write_all(head.context_blocks);
    try write_fields(writer, claims, masks, styles, head.color_profile, head.keyed_hash, fields, head.value_len_max, .after, .blocks);
    try writer.write_octet('\n');
}

/// Writes the fields of `fields` that `part` holds. For `.first_line`, each field that is no block
/// goes out as `name=value`, a space before it, but before the first when `place` is `.first`. For
/// `.blocks`, each field that `record_text_block.is_block` takes goes out as a block. The name and
/// "=" go out in their styles of `profile`, and the value in none. A field that `masks` names
/// writes its mask's text in place of its value, in the form of `.logfmt`, on the first line.
pub fn write_fields(
    writer: *codec.Writer,
    comptime claims: Claims,
    comptime masks: []const mask.FieldMask,
    comptime styles: style.Styles,
    profile: style.ColorProfile,
    keyed_hash: *const mask.OptionalKeyedHash,
    fields: anytype,
    value_len_max: u32,
    place: Place,
    comptime part: Part,
) error{NoSpaceLeft}!void {
    const Fields = @TypeOf(fields);
    comptime value.check_fields(Fields);
    var at = place;
    inline for (@typeInfo(Fields).@"struct".field_names) |field_name| {
        const field_value = @field(fields, field_name);
        const field_mask = comptime mask.of(masks, field_name);
        const is_block = field_mask == null and record_text_block.is_block(field_value, value_len_max);
        if (part == .blocks and is_block) {
            try write_block_name(writer, claims, styles, profile, field_name);
            try record_text_block.write_body(writer, profile, field_value, value_len_max);
        }
        if (part == .first_line and !is_block) {
            try write_pair_name(writer, claims, styles, profile, field_name, at);
            at = .after;
            if (field_mask) |each_mask| {
                try mask.write(writer, each_mask, .logfmt, keyed_hash, field_value, value_len_max);
            } else {
                try text.write_value(writer, claims, field_value, value_len_max);
            }
        }
    }
}

/// Writes the caller as `<file:line>`: the last directory and the file of the call, with the
/// escapes of `.text` and no quotes, then a colon and the line (decision 94). The brackets and
/// their text go out in `style.caller_style`.
fn write_caller(writer: *codec.Writer, caller: std.lang.SourceLocation, place: Place, profile: usize) error{NoSpaceLeft}!void {
    var digits: json.number_text.Buffer = undefined;
    try writer.write_all(record.opening(caller_openings[profile], place));
    try text.write_escaped(writer, record.caller_file(caller.file));
    try writer.write_octet(':');
    try writer.write_all(json.number_text.unsigned(&digits, caller.line));
    try writer.write_all(caller_closings[profile]);
}

// Tests.

const testing = std.testing;
const claim_sets = @import("claims.zig").test_sets;

/// The room of each record that a test writes.
const test_buffer_len = 256;

/// 2026-12-06T17:04:05.123Z.
const afternoon_milliseconds = 1_796_576_645_123;

fn expect_record(
    expected: []const u8,
    comptime level: Level,
    comptime layout: time.Layout,
    head: *const record.Head,
    stamp: *const record.Stamp,
    comptime message: []const u8,
    fields: anytype,
) !void {
    inline for (claim_sets) |set| {
        var buffer: [test_buffer_len]u8 = undefined;
        var writer: codec.Writer = .init(&buffer);
        try write(&writer, set, level, &.{}, layout, .{}, head, stamp, message, fields);
        try testing.expectEqualStrings(expected, writer.written());
    }
}

const empty_head: record.Head = .{ .prefix = "", .context = "", .value_len_max = constants.value_len_max_default, .keyed_hash = &mask.no_keyed_hash };

fn location(file: [:0]const u8, line: u32) std.lang.SourceLocation {
    return .{ .module = "m", .file = file, .fn_name = "f", .line = line, .column = 1 };
}

test "a record writes its parts in order, one space apart, then the context and the fields" {
    const head: record.Head = .{ .prefix = "api", .context = " worker=3", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    const stamp: record.Stamp = .{ .time = .{ .unix_milliseconds = afternoon_milliseconds }, .caller = location("src/sub/main.zig", 42) };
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
    const time_stamp: record.Stamp = .{ .time = .{ .unix_milliseconds = afternoon_milliseconds } };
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
    const stamp: record.Stamp = .{ .time = .{ .unix_milliseconds = afternoon_milliseconds } };
    try expect_record("2026-12-06T12:04:05.123-05:00 INFO  x\n", .info, .rfc3339, &head, &stamp, "x", .{});
    try expect_record("2026/12/06 12:04:05 INFO  x\n", .info, .date_clock, &head, &stamp, "x", .{});
    try expect_record("12:04:05 INFO  x\n", .info, .clock, &head, &stamp, "x", .{});
}

test "a masked field writes its mask's text, and the others go out as text values" {
    const masks = [_]mask.FieldMask{ .{ .name = "email", .mask = .redact }, .{ .name = "card", .mask = .redact } };
    var buffer: [test_buffer_len]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    const absent: ?[]const u8 = null;
    try write(&writer, .{}, .info, &masks, .clock, .{}, &empty_head, &.{}, "signed up", .{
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
    const stamp: record.Stamp = .{ .time = .{ .unix_milliseconds = afternoon_milliseconds }, .caller = location("a/b.zig", 7) };
    for (0..expected.len) |len| {
        var buffer: [expected.len + 1]u8 = @splat('#');
        var writer: codec.Writer = .init(buffer[0..len]);
        try testing.expectError(error.NoSpaceLeft, write(&writer, .{}, .info, &.{}, .clock, .{}, &head, &stamp, "served", .{ .path = "/a b" }));
        try testing.expectEqual('#', buffer[len]);
    }
    try expect_record(expected, .info, .clock, &head, &stamp, "served", .{ .path = "/a b" });
}

fn expect_styled(
    expected: []const u8,
    comptime level: Level,
    comptime masks: []const mask.FieldMask,
    comptime styles: style.Styles,
    head: *const record.Head,
    stamp: *const record.Stamp,
    comptime message: []const u8,
    fields: anytype,
) !void {
    inline for (claim_sets) |set| {
        var buffer: [test_buffer_len]u8 = undefined;
        var writer: codec.Writer = .init(&buffer);
        try write(&writer, set, level, masks, .clock, styles, head, stamp, message, fields);
        try testing.expectEqualStrings(expected, writer.written());
    }
}

test "a block and its name go out the same with each set of claims, in each profile" {
    const hosts: []const []const u8 = &.{ "a", "b" };
    try expect_record("INFO  served\n  hosts=\n  │ a\n  │ b\n", .info, .clock, &empty_head, &.{}, "served", .{ .hosts = hosts });
    for (std.enums.values(style.ColorProfile)) |profile| {
        var head = empty_head;
        head.color_profile = profile;
        var on: [test_buffer_len]u8 = undefined;
        var on_writer: codec.Writer = .init(&on);
        try write(&on_writer, .{}, .info, &.{}, .clock, .{}, &head, &.{}, "", .{ .n = 1, .hosts = hosts });
        var off: [test_buffer_len]u8 = undefined;
        var off_writer: codec.Writer = .init(&off);
        try write(&off_writer, claim_sets[claim_sets.len - 1], .info, &.{}, .clock, .{}, &head, &.{}, "", .{ .n = 1, .hosts = hosts });
        try testing.expectEqualStrings(on_writer.written(), off_writer.written());
    }
}

test "a record goes out in the styles of decision 94's table, in each profile" {
    const expected = [profile_count][]const u8{
        "17:04:05 INFO  <a/b.zig:7> api: served status=200 path=\"/a b\"\n",
        "17:04:05 \x1b[1mINFO\x1b[m  \x1b[2m<a/b.zig:7>\x1b[m \x1b[1;2mapi:\x1b[m served \x1b[2mstatus\x1b[m\x1b[2m=\x1b[m200 \x1b[2mpath\x1b[m\x1b[2m=\x1b[m\"/a b\"\n",
        "17:04:05 \x1b[1;92mINFO\x1b[m  \x1b[2m<a/b.zig:7>\x1b[m \x1b[1;2mapi:\x1b[m served \x1b[2mstatus\x1b[m\x1b[2m=\x1b[m200 \x1b[2mpath\x1b[m\x1b[2m=\x1b[m\"/a b\"\n",
        "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[2m<a/b.zig:7>\x1b[m \x1b[1;2mapi:\x1b[m served \x1b[2mstatus\x1b[m\x1b[2m=\x1b[m200 \x1b[2mpath\x1b[m\x1b[2m=\x1b[m\"/a b\"\n",
        "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[2m<a/b.zig:7>\x1b[m \x1b[1;2mapi:\x1b[m served \x1b[2mstatus\x1b[m\x1b[2m=\x1b[m200 \x1b[2mpath\x1b[m\x1b[2m=\x1b[m\"/a b\"\n",
    };
    var head: record.Head = .{ .prefix = "api", .context = "", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    const stamp: record.Stamp = .{ .time = .{ .unix_milliseconds = afternoon_milliseconds }, .caller = location("a/b.zig", 7) };
    for (std.enums.values(style.ColorProfile), expected) |profile, want| {
        head.color_profile = profile;
        try expect_styled(want, .info, &.{}, .{}, &head, &stamp, "served", .{ .status = 200, .path = "/a b" });
    }
}

test "each level's word goes out in its style, and its padding after the style's end" {
    var head = empty_head;
    head.color_profile = .ansi;
    try expect_styled("\x1b[1;94mDEBUG\x1b[m x\n", .debug, &.{}, .{}, &head, &.{}, "x", .{});
    try expect_styled("\x1b[1;92mINFO\x1b[m  x\n", .info, &.{}, .{}, &head, &.{}, "x", .{});
    try expect_styled("\x1b[1;92mWARN\x1b[m  x\n", .warn, &.{}, .{}, &head, &.{}, "x", .{});
    try expect_styled("\x1b[1;91mERROR\x1b[m x\n", .err, &.{}, .{}, &head, &.{}, "x", .{});
    try expect_styled("x\n", .always, &.{}, .{}, &head, &.{}, "x", .{});
    head.color_profile = .ansi256;
    try expect_styled("\x1b[1;38;5;63mDEBUG\x1b[m x\n", .debug, &.{}, .{}, &head, &.{}, "x", .{});
    try expect_styled("\x1b[1;38;5;192mWARN\x1b[m  x\n", .warn, &.{}, .{}, &head, &.{}, "x", .{});
    try expect_styled("\x1b[1;38;5;204mERROR\x1b[m x\n", .err, &.{}, .{}, &head, &.{}, "x", .{});
}

test "Config.styles changes a level's word and each field of a named name, and nothing else" {
    const styles: style.Styles = .{
        .err = .{ .bold = true, .faint = true, .color = style.info_color },
        .names = &.{
            .{ .name = "status", .style = .{ .bold = true, .color = style.warn_color } },
            .{ .name = "path", .style = .{} },
        },
    };
    var head: record.Head = .{ .prefix = "api", .context = "", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    head.color_profile = .ansi256;
    try expect_styled(
        "\x1b[1;2;38;5;86mERROR\x1b[m \x1b[1;2mapi:\x1b[m \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m200 path\x1b[2m=\x1b[m\"/a b\" \x1b[2mok\x1b[m\x1b[2m=\x1b[mtrue\n",
        .err,
        &.{},
        styles,
        &head,
        &.{},
        "",
        .{ .status = 200, .path = "/a b", .ok = true },
    );
    head.color_profile = .ascii;
    try expect_styled("\x1b[1mWARN\x1b[m  \x1b[1;2mapi:\x1b[m \x1b[1mstatus\x1b[m\x1b[2m=\x1b[m1\n", .warn, &.{}, styles, &head, &.{}, "", .{ .status = 1 });
    head.color_profile = .none;
    try expect_styled("ERROR api: status=1\n", .err, &.{}, styles, &head, &.{}, "", .{ .status = 1 });
}

test "a styled part keeps its escapes, a mask's text has no style, and a first field has no space" {
    var head: record.Head = .{ .prefix = "a\x1bb", .context = "", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    head.color_profile = .ascii;
    const stamp: record.Stamp = .{ .caller = location("x/b\x1b.zig", 3) };
    try expect_styled("\x1b[2m<x/b\\x1b.zig:3>\x1b[m \x1b[1;2ma\\x1bb:\x1b[m m\n", .always, &.{}, .{}, &head, &stamp, "m", .{});
    const masks = [_]mask.FieldMask{.{ .name = "email", .mask = .redact }};
    try expect_styled(
        "\x1b[2memail\x1b[m\x1b[2m=\x1b[m[redacted] \x1b[2mnote\x1b[m\x1b[2m=\x1b[m\"\\x1b\"\n",
        .always,
        &masks,
        .{},
        &empty_head_ascii,
        &.{},
        "",
        .{ .email = "alice@example.com", .note = "\x1b" },
    );
}

const empty_head_ascii: record.Head = .{
    .prefix = "",
    .context = "",
    .value_len_max = constants.value_len_max_default,
    .keyed_hash = &mask.no_keyed_hash,
    .color_profile = .ascii,
};

test "a styled record with no room fails at each length, and writes nothing past the buffer" {
    const expected = "\x1b[1;38;5;86mINFO\x1b[m  \x1b[2m<a/b.zig:7>\x1b[m \x1b[1;2mapi:\x1b[m \x1b[2mn\x1b[m\x1b[2m=\x1b[m1\n";
    var head: record.Head = .{ .prefix = "api", .context = "", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    head.color_profile = .true_color;
    const stamp: record.Stamp = .{ .caller = location("a/b.zig", 7) };
    for (0..expected.len) |len| {
        var buffer: [expected.len + 1]u8 = @splat('#');
        var writer: codec.Writer = .init(buffer[0..len]);
        try testing.expectError(error.NoSpaceLeft, write(&writer, .{}, .info, &.{}, .clock, .{}, &head, &stamp, "", .{ .n = 1 }));
        try testing.expectEqual('#', buffer[len]);
    }
    try expect_styled(expected, .info, &.{}, .{}, &head, &stamp, "", .{ .n = 1 });
}
