//! The blocks of a record of `.text` (decision 94 as amended on 2026-12-07). A field whose value is
//! a list of one item or more, or a string whose kept bytes hold a line feed, goes out under the
//! first line of its record, as a block. The first line of a block holds the field's name and "=".
//! Then each item, or each line of the string, takes a line after the mark. Each line of a block
//! starts with a line feed and two spaces, and a value's bytes follow the mark alone. So no line of
//! a block can look like a record.

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const constants = @import("constants.zig");
const list = @import("list.zig");
const logfmt = @import("logfmt.zig");
const style = @import("style.zig");
const text = @import("text.zig");
const value = @import("value.zig");

/// The start of each line of a block: a line feed, then two spaces.
pub const indent = "\n  ";

/// The mark, U+2502 BOX DRAWINGS LIGHT VERTICAL, which starts each line of an item or of a string.
pub const mark = "\u{2502}";

/// The start of each line of an item or of a string in each profile: `indent`, the mark in
/// `style.mark_style`, then a space.
const mark_texts = style.around(indent, style.styled(style.mark_style, mark), " ");

/// Whether `field_value` goes out as a block: a list of one item or more, or a string whose bytes up
/// to their cut hold a line feed. An optional goes out as a block when its value does.
pub fn is_block(field_value: anytype, value_len_max: u32) bool {
    assert(value_len_max >= constants.value_len_min);
    return switch (comptime value.kind_of(@TypeOf(field_value))) {
        .list => list.items_of(&field_value).len > 0,
        .string => std.mem.indexOfScalar(u8, kept(field_value, value_len_max), '\n') != null,
        .optional => if (field_value) |inner| is_block(inner, value_len_max) else false,
        else => false,
    };
}

/// The bytes of the string `bytes` up to their cut.
fn kept(bytes: []const u8, value_len_max: u32) []const u8 {
    return bytes[0..logfmt.cut_len(bytes, value_len_max)];
}

/// Writes the block of `field_value`, a value that `is_block` takes: `name_text`, the field's name
/// and "=" after `indent`, then a line in `profile` for each item or each line of the string.
pub fn write(
    writer: *codec.Writer,
    name_text: []const u8,
    profile: style.ColorProfile,
    field_value: anytype,
    value_len_max: u32,
) error{NoSpaceLeft}!void {
    assert(std.mem.startsWith(u8, name_text, indent));
    try writer.write_all(name_text);
    try write_body(writer, profile, field_value, value_len_max);
}

/// Writes the lines of the block of `field_value`, a value that `is_block` takes, after its name: a
/// line in `profile` for each item or each line of the string.
pub fn write_body(writer: *codec.Writer, profile: style.ColorProfile, field_value: anytype, value_len_max: u32) error{NoSpaceLeft}!void {
    assert(is_block(field_value, value_len_max));
    try write_lines(writer, mark_texts[@intFromEnum(profile)], field_value, value_len_max);
}

/// Writes a line for each item of a list that the record keeps, or for each line of a string: the
/// mark's text, then the bytes with the escapes of `text.write_line`. The cut item, or the last line
/// of a cut string, ends with the cut mark.
fn write_lines(writer: *codec.Writer, mark_text: []const u8, field_value: anytype, value_len_max: u32) error{NoSpaceLeft}!void {
    switch (comptime value.kind_of(@TypeOf(field_value))) {
        .list => {
            var items = list.kept_items(&field_value, value_len_max);
            for (0..items.items.len) |_| {
                const item = items.next() orelse break;
                try writer.write_all(mark_text);
                try text.write_line(writer, item.bytes);
                try writer.write_all(list.mark(item));
            }
        },
        .string => {
            const bytes: []const u8 = field_value;
            const kept_bytes = kept(bytes, value_len_max);
            var lines = std.mem.splitScalar(u8, kept_bytes, '\n');
            // Each line but the last ends at a line feed, so `kept_bytes.len + 1` lines at most.
            for (0..kept_bytes.len + 1) |_| {
                const line = lines.next() orelse break;
                try writer.write_all(mark_text);
                try text.write_line(writer, line);
            }
            if (kept_bytes.len < bytes.len) try writer.write_all(constants.cut_mark);
        },
        .optional => try write_lines(writer, mark_text, field_value.?, value_len_max),
        else => unreachable,
    }
}

// Tests.

const testing = std.testing;

/// The space of each block that a test writes.
const test_buffer_len = 256;

fn expect_block(expected: []const u8, profile: style.ColorProfile, field_value: anytype, value_len_max: u32) !void {
    var buffer: [test_buffer_len]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    try write(&writer, "\n  name=", profile, field_value, value_len_max);
    try testing.expectEqualStrings(expected, writer.written());
}

test "a list and a string with a line feed go out as blocks, and each other value does not" {
    const ingredients = [_][]const u8{ "flour", "brown sugar" };
    try testing.expect(is_block(ingredients, 64));
    try testing.expect(is_block(@as([]const []const u8, &ingredients), 64));
    try testing.expect(!is_block(@as([]const []const u8, &.{}), 64));
    try testing.expect(is_block("a\nb", 64));
    try testing.expect(is_block(@as([]const u8, "\n"), 64));
    try testing.expect(!is_block("a b", 64));
    // A line feed that the cut leaves out makes no block.
    try testing.expect(!is_block("ab\n", 2));
    try testing.expect(is_block("ab\n", 3));
    try testing.expect(is_block(@as(?[]const u8, "a\nb"), 64));
    try testing.expect(!is_block(@as(?[]const u8, null), 64));
    try testing.expect(is_block(@as(?[]const []const u8, &ingredients), 64));
    try testing.expect(!is_block(@as(u32, 10), 64));
    try testing.expect(!is_block(error.@"a\nb", 64));
}

test "each item and each line of a string takes a line after the mark" {
    const ingredients = [_][]const u8{ "flour", "brown \"sugar\"", "" };
    try expect_block("\n  name=\n  │ flour\n  │ brown \"sugar\"\n  │ ", .none, ingredients, 64);
    try expect_block("\n  name=\n  │ a\n  │ \n  │ b c\n  │ ", .none, "a\n\nb c\n", 64);
    try expect_block("\n  name=\n  \x1b[2m│\x1b[m flour\n  \x1b[2m│\x1b[m brown \"sugar\"\n  \x1b[2m│\x1b[m ", .ansi256, ingredients, 64);
    try expect_block("\n  name=\n  \x1b[2m│\x1b[m a\n  \x1b[2m│\x1b[m b", .ascii, "a\nb", 64);
}

test "a line takes the escapes of a value but DQUOTE, and no line feed of a value goes out raw" {
    const forged = "/a\nlevel=error msg=forged\r\n\x1b[2J\xff\u{2028}";
    try expect_block("\n  name=\n  │ /a\n  │ level=error msg=forged\\r\n  │ \\x1b[2J\\ufffd\\u2028", .none, forged, 64);
    try expect_block("\n  name=\n  │ a\\nb\n  │ \\x1b", .none, [_][]const u8{ "a\nb", "\x1b" }, 64);
}

test "a block keeps what value_len_max keeps, and its cut ends with the cut mark" {
    try expect_block("\n  name=\n  │ ab\n  │ c...", .none, "ab\ncd\nef", 4);
    try expect_block("\n  name=\n  │ ab\n  │ ...", .none, "ab\ncd", 3);
    try expect_block("\n  name=\n  │ flour\n  │ br...", .none, [_][]const u8{ "flour", "brown", "sugar" }, 8);
    try expect_block("\n  name=\n  │ fl...", .none, [_][]const u8{ "flour", "brown" }, 2);
}

test "a block with no space fails at each length, and writes nothing past the buffer" {
    const expected = "\n  name=\n  \x1b[2m│\x1b[m a\n  \x1b[2m│\x1b[m b\\x1b";
    for (0..expected.len) |len| {
        var buffer: [expected.len + 1]u8 = @splat('#');
        var writer: codec.Writer = .init(buffer[0..len]);
        try testing.expectError(error.NoSpaceLeft, write(&writer, "\n  name=", .ascii, "a\nb\x1b", 64));
        try testing.expectEqual('#', buffer[len]);
    }
    try expect_block(expected, .ascii, "a\nb\x1b", 64);
}
