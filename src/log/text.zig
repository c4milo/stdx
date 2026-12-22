//! The values of `.text`, by decision 94's **Text**: a value goes out bare, or in quotes with
//! escapes. No value adds a line feed or a control character to a record, whatever its bytes are
//! (decision 91, **Values from the network**). A backslash goes out as it is, so a reader cannot
//! read back each value that holds one. logfmt and JSON read back exactly.

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const Claims = @import("claims.zig").Claims;
const unicode = @import("unicode");
const utf8 = @import("utf8");
const constants = @import("constants.zig");
const list = @import("list.zig");
const logfmt = @import("logfmt.zig");
const value = @import("value.zig");

/// The ranges of the general categories C and Z: the controls, the format characters, the
/// surrogates, the private use, the unassigned code points, and the separators. Each code point
/// has one general category (UAX #44 §5.7.1). So a character outside both groups is a letter, a
/// mark, a number, a punctuation or a symbol.
const other_ranges: []const unicode.Range = ranges: {
    @setEvalBranchQuota(constants.category_quota);
    break :ranges unicode.property("C").?;
};
const separator_ranges: []const unicode.Range = ranges: {
    @setEvalBranchQuota(constants.category_quota);
    break :ranges unicode.property("Z").?;
};

comptime {
    // A bare value, which no record quotes.
    assert(all_bare(constants.cut_mark));
    assert(all_bare(constants.redact_mark));
    assert(all_bare(logfmt.null_text));
}

/// Whether `code_point` is printable: a letter, a mark, a number, a punctuation or a symbol, or
/// U+0020 (decision 94, **Text**). Of ASCII, the space and the visible characters are printable.
pub fn is_printable(code_point: u21) bool {
    if (code_point < utf8.constants.non_ascii_min) return code_point >= ' ' and code_point != constants.del;
    return !holds(other_ranges, code_point) and !holds(separator_ranges, code_point);
}

/// Whether a range of `ranges`, which are in order and apart, holds `code_point`.
fn holds(ranges: []const unicode.Range, code_point: u21) bool {
    const index = std.sort.partitionPoint(unicode.Range, ranges, code_point, below);
    return index < ranges.len and ranges[index].lo <= code_point;
}

fn below(code_point: u21, range: unicode.Range) bool {
    return range.hi < code_point;
}

/// The bytes of the unit that `rest` starts with when it goes out bare, or 0 when it needs quotes:
/// a space, DQUOTE, "=", a character that is not printable, U+FFFD, or a byte outside a character
/// (decision 94, **Text**).
fn bare_len(rest: []const u8) usize {
    assert(rest.len > 0);
    if (rest[0] < utf8.constants.non_ascii_min) {
        return switch (rest[0]) {
            ' ', '"', '=' => 0,
            else => @intFromBool(is_printable(rest[0])),
        };
    }
    const len = utf8.character_len(rest) orelse return 0;
    const code_point = utf8.decode(rest[0..len]);
    if (code_point == constants.replacement_character or !is_printable(code_point)) return 0;
    return len;
}

/// Whether each unit of `bytes` goes out bare. It is true for the empty slice.
pub fn all_bare(bytes: []const u8) bool {
    var index: usize = 0;
    // Each pass takes one byte or more, so `bytes.len` passes take all of them.
    for (0..bytes.len) |_| {
        if (index == bytes.len) break;
        const len = bare_len(bytes[index..]);
        if (len == 0) return false;
        index += len;
    }
    assert(index == bytes.len);
    return true;
}

/// Writes `bytes` as a value. A value longer than `value_len_max` is cut at the start of a
/// character and ends with `constants.cut_mark` (decision 91). A value goes out in quotes when it
/// is empty, or when a unit of it needs them. Each other value goes out bare.
pub fn write_string(writer: *codec.Writer, bytes: []const u8, value_len_max: u32) error{NoSpaceLeft}!void {
    assert(value_len_max >= constants.value_len_min);
    const kept = bytes[0..logfmt.cut_len(bytes, value_len_max)];
    const mark: []const u8 = if (kept.len < bytes.len) constants.cut_mark else "";
    if (kept.len + mark.len > 0 and all_bare(kept)) {
        try writer.write_all(kept);
        try writer.write_all(mark);
        return;
    }
    try writer.write_octet('"');
    try write_escaped(writer, kept);
    try writer.write_all(mark);
    try writer.write_octet('"');
}

/// Writes `bytes` as the message of a record, with no quotes: the escapes of `write_line`. A
/// message longer than `value_len_max` is cut at the start of a character and ends with
/// `constants.cut_mark`, as a value is (decision 91).
pub fn write_message(writer: *codec.Writer, bytes: []const u8, value_len_max: u32) error{NoSpaceLeft}!void {
    assert(value_len_max >= constants.value_len_min);
    const kept = bytes[0..logfmt.cut_len(bytes, value_len_max)];
    try write_line(writer, kept);
    if (kept.len < bytes.len) try writer.write_all(constants.cut_mark);
}

/// What the escapes do with DQUOTE: a value in quotes, the prefix and the file of the caller
/// escape it, and a line of a block keeps it, since no quotation mark ends the line.
const Quote = enum { escaped, kept };

/// Writes each unit of `bytes`: a printable character as it is, and an escape for each other unit
/// (decision 94, **Text**). A backslash goes out as it is. A value in quotes, the prefix and the
/// file of the caller take these escapes.
pub fn write_escaped(writer: *codec.Writer, bytes: []const u8) error{NoSpaceLeft}!void {
    try write_units(writer, bytes, .escaped);
}

/// Writes a line of a block: the escapes of `write_escaped`, but DQUOTE goes out as it is (design
/// §8 step 47, part 9).
pub fn write_line(writer: *codec.Writer, bytes: []const u8) error{NoSpaceLeft}!void {
    try write_units(writer, bytes, .kept);
}

fn write_units(writer: *codec.Writer, bytes: []const u8, comptime quote: Quote) error{NoSpaceLeft}!void {
    var index: usize = 0;
    // Each pass takes one byte or more, so `bytes.len` passes take all of them.
    for (0..bytes.len) |_| {
        if (index == bytes.len) break;
        index += try write_unit(writer, bytes[index..], quote);
    }
    assert(index == bytes.len);
}

/// Writes the first unit of `rest`, and returns its bytes.
fn write_unit(writer: *codec.Writer, rest: []const u8, comptime quote: Quote) error{NoSpaceLeft}!usize {
    assert(rest.len > 0);
    if (rest[0] < utf8.constants.non_ascii_min) {
        if (quote == .kept and rest[0] == '"') {
            try writer.write_octet('"');
        } else {
            try write_ascii(writer, rest[0]);
        }
        return 1;
    }
    // Each byte outside a character goes out as one escape of U+FFFD (decision 94).
    const len = utf8.character_len(rest) orelse {
        try writer.write_all(logfmt.replacement_escape);
        return 1;
    };
    const code_point = utf8.decode(rest[0..len]);
    // A C1 control could start a sequence on a terminal (ECMA-48 §5.3), so each character that
    // is not printable goes out as an escape. U+FFFD is a symbol, and goes out as it is.
    if (is_printable(code_point)) {
        try writer.write_all(rest[0..len]);
    } else {
        try write_code_point_escape(writer, code_point);
    }
    return len;
}

/// Writes one ASCII byte: DQUOTE and each control as an escape, and the others as they are.
fn write_ascii(writer: *codec.Writer, byte: u8) error{NoSpaceLeft}!void {
    assert(byte < utf8.constants.non_ascii_min);
    switch (byte) {
        '"' => try writer.write_all("\\\""),
        '\x07' => try writer.write_all("\\a"),
        '\x08' => try writer.write_all("\\b"),
        '\t' => try writer.write_all("\\t"),
        '\n' => try writer.write_all("\\n"),
        '\x0b' => try writer.write_all("\\v"),
        '\x0c' => try writer.write_all("\\f"),
        '\r' => try writer.write_all("\\r"),
        // The other C0 controls (ECMA-48 §5.2).
        '\x00'...'\x06', '\x0e'...'\x1f' => {
            try writer.write_all("\\x");
            try writer.write_all(&logfmt.hex_pair(byte));
        },
        constants.del => try logfmt.write_u_escape(writer, byte),
        else => try writer.write_octet(byte),
    }
}

/// Writes `\u` and four lowercase hex digits for a code point to U+FFFF, and `\U` and eight for a
/// code point above it (decision 94, **Text**).
fn write_code_point_escape(writer: *codec.Writer, code_point: u21) error{NoSpaceLeft}!void {
    if (code_point <= utf8.constants.three_octets_max) return logfmt.write_u_escape(writer, code_point);
    var bytes: [@sizeOf(u32)]u8 = undefined;
    // The more significant byte first, so that the digits read as the number.
    std.mem.writeInt(u32, &bytes, code_point, .big);
    try writer.write_all("\\U");
    for (bytes) |byte| try writer.write_all(&logfmt.hex_pair(byte));
}

/// The text of an empty list, as logfmt writes it.
pub const empty_list_text = "[]";

/// Writes `field_value` as a value of `.text`, in a form for people (decision 94, **Text**). A
/// string, the name of an error and the name of an enum's tag go out as `write_string` writes
/// them, and a tag with no name as its integer. Null is `null`, a `Hex` is its digits, and a
/// number or a bool goes out as logfmt writes it. A list is empty: each other list goes out as a
/// block.
pub fn write_value(writer: *codec.Writer, comptime claims: Claims, field_value: anytype, value_len_max: u32) error{NoSpaceLeft}!void {
    assert(value_len_max >= constants.value_len_min);
    switch (comptime value.kind_of(@TypeOf(field_value))) {
        .boolean, .unsigned, .signed, .comptime_integer, .decimal => try value.write_logfmt(writer, claims, field_value, value_len_max),
        .enumeration => try write_enumeration(writer, claims, field_value, value_len_max),
        .error_name => try write_string(writer, @errorName(field_value), value_len_max),
        .string => try write_string(writer, field_value, value_len_max),
        .hex => try write_hex(writer, field_value.bytes, value_len_max),
        // A list of one item or more goes out as a block (record_text_block.zig).
        .list => {
            assert(list.items_of(&field_value).len == 0);
            try writer.write_all(empty_list_text);
        },
        .optional => if (field_value) |inner|
            try write_value(writer, claims, inner, value_len_max)
        else
            try writer.write_all(logfmt.null_text),
        .null_value => try writer.write_all(logfmt.null_text),
    }
}

/// Writes the name of `field_value`'s tag, or its integer when a non-exhaustive enum's value has
/// no name.
fn write_enumeration(writer: *codec.Writer, comptime claims: Claims, field_value: anytype, value_len_max: u32) error{NoSpaceLeft}!void {
    const name = std.enums.tagName(@TypeOf(field_value), field_value) orelse {
        return value.write_logfmt(writer, claims, @backingInt(field_value), value_len_max);
    };
    try write_string(writer, name, value_len_max);
}

/// Writes the hex digits of `bytes` as logfmt writes them. No bytes write `""`, as the empty string
/// does.
fn write_hex(writer: *codec.Writer, bytes: []const u8, value_len_max: u32) error{NoSpaceLeft}!void {
    if (bytes.len == 0) return writer.write_all("\"\"");
    try logfmt.write_hex(writer, bytes, value_len_max);
}

// Tests.

const testing = std.testing;
const json = @import("json");
const claim_sets = @import("claims.zig").test_sets;

/// The room of each value that a test writes, and the bytes of a string that it keeps.
const test_buffer_len = 128;
const test_value_len_max = 64;

/// Requires each set of claims to write `field_value` as `expected`.
fn expect_value(expected: []const u8, field_value: anytype) !void {
    inline for (claim_sets) |set| {
        var buffer: [test_buffer_len]u8 = undefined;
        var writer: codec.Writer = .init(&buffer);
        try write_value(&writer, set, field_value, test_value_len_max);
        try testing.expectEqualStrings(expected, writer.written());
    }
}

fn expect_string(expected: []const u8, bytes: []const u8) !void {
    try expect_value(expected, bytes);
}

test "a string goes out bare, or in quotes when it is empty or a unit needs them" {
    try expect_string("plain", "plain");
    try expect_string("\"\"", "");
    try expect_string("\"a b\"", "a b");
    try expect_string("\"a=b\"", "a=b");
    try expect_string("\"a\\\"b\"", "a\"b");
    try expect_string("back\\slash", "back\\slash");
    try expect_string("\"a b\\c\"", "a b\\c");
    try expect_string("null", "null");
    try expect_string("é€😀", "é€😀");
    try expect_string("\u{301}", "\u{301}");
    try expect_string("\"😀 x\"", "😀 x");
    try expect_string("\"a\u{fffd}b\"", "a\u{fffd}b");
    try expect_string("\"a\\ufffdb\"", "a\xffb");
    try expect_string("\"a\\ufffd\\ufffdb\"", "a\xe2\x82b");
    try expect_string("\"a\\ufffd\"", "a\xc2");
}

test "each control and each character that is not printable goes out as its escape" {
    try expect_string("\"\\a\\b\\t\\n\\v\\f\\r\"", "\x07\x08\t\n\x0b\x0c\r");
    try expect_string("\"\\x00\\x06\\x0e\\x1b\\x1f\"", "\x00\x06\x0e\x1b\x1f");
    try expect_string("\"\\u007f\"", "\x7f");
    try expect_string("\"\\u0080\\u0085\\u009f\"", "\u{80}\u{85}\u{9f}");
    try expect_string("\"a\\u00a0b\"", "a\u{a0}b");
    try expect_string("\"\\u00ad\\u0378\\u200b\\u2028\\u2029\\ufeff\\ue000\"", "\u{ad}\u{378}\u{200b}\u{2028}\u{2029}\u{feff}\u{e000}");
    try expect_string("\"\\U0010ffff\\U000e0001\"", "\u{10ffff}\u{e0001}");
    try expect_string("\"\\U0001fffe\"", "\u{1fffe}");
    try expect_string("\"\\x1b[31m\"", "\x1b[31m");
}

test "a value longer than value_len_max is cut before a character, and ends with the cut mark" {
    var buffer: [test_buffer_len]u8 = undefined;
    const cases = [_]struct { []const u8, []const u8, u32 }{
        .{ "abc...", "abcdef", 3 },
        .{ "abc", "abc", 3 },
        .{ "\"a b...\"", "a bcd", 3 },
        .{ "a...", "a€b", 3 },
        .{ "...", "€b", 1 },
        .{ "\"\\ufffd...\"", "\xffab", 1 },
        .{ "\"a\\u00a0...\"", "a\u{a0}b", 3 },
    };
    for (cases) |case| {
        var writer: codec.Writer = .init(&buffer);
        try write_string(&writer, case[1], case[2]);
        try testing.expectEqualStrings(case[0], writer.written());
    }
}

const Method = enum { get, @"not bare" };
const Port = enum(u16) { http = 80, _ };

test "each kind of value goes out in a form for people" {
    try expect_value("true", true);
    try expect_value("false", false);
    try expect_value("-9223372036854775808", @as(i64, std.math.minInt(i64)));
    try expect_value("18446744073709551615", 18446744073709551615);
    try expect_value("-12.050", json.Decimal{ .negative = true, .integer = 12, .fraction = 50, .fraction_digits = 3 });
    try expect_value("get", Method.get);
    try expect_value("\"not bare\"", Method.@"not bare");
    try expect_value("http", Port.http);
    try expect_value("8080", @as(Port, @fromBackingInt(@intCast(8080))));
    try expect_value("OutOfMemory", error.OutOfMemory);
    try expect_value("\"a b\"", error.@"a b");
    try expect_value("null", null);
    try expect_value("null", @as(?u8, null));
    try expect_value("null", @as(??u8, @as(?u8, null)));
    try expect_value("9", @as(?u8, 9));
    try expect_value("\"a b\"", @as(?[]const u8, "a b"));
    try expect_value("00ff", value.Hex{ .bytes = "\x00\xff" });
    try expect_value("\"\"", value.Hex{ .bytes = "" });
}

test "the name of an error and of a tag keep at most value_len_max bytes" {
    var buffer: [test_buffer_len]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    try write_value(&writer, .{}, error.OutOfMemory, 4);
    try write_value(&writer, .{}, Method.@"not bare", 3);
    try write_value(&writer, .{}, Method.@"not bare", 4);
    try testing.expectEqualStrings("OutO...not...\"not ...\"", writer.written());
}

test "a line of a block keeps DQUOTE, and takes each other escape of a value" {
    var buffer: [test_buffer_len]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    try write_line(&writer, "{\"a\": \"b c\"} \\ \t\x1b\u{85}\xff");
    try testing.expectEqualStrings("{\"a\": \"b c\"} \\ \\t\\x1b\\u0085\\ufffd", writer.written());
    try expect_value("[]", @as([]const []const u8, &.{}));
}

test "a value with no room fails at each length, and writes nothing past the buffer" {
    const bytes = "a \"\x1b\u{a0}\u{10ffff}\xff€";
    const expected = "\"a \\\"\\x1b\\u00a0\\U0010ffff\\ufffd€\"";
    for (0..expected.len) |len| {
        var buffer: [expected.len + 1]u8 = @splat('#');
        var writer: codec.Writer = .init(buffer[0..len]);
        try testing.expectError(error.NoSpaceLeft, write_string(&writer, bytes, test_value_len_max));
        try testing.expectEqual('#', buffer[len]);
    }
    try expect_string(expected, bytes);
}

/// Whether one of `ranges` holds `code_point`, by a walk of each range.
fn walk_holds(ranges: []const unicode.Range, code_point: u32) bool {
    for (ranges) |range| {
        if (range.lo <= code_point and code_point <= range.hi) return true;
    }
    return false;
}

test "a character is printable when it is a letter, a mark, a number, a punctuation or a symbol" {
    // Decision 94's rule as it reads, against `is_printable`, which tests the other groups.
    const printable_groups = [_][]const unicode.Range{
        unicode.property("L").?, unicode.property("M").?, unicode.property("N").?,
        unicode.property("P").?, unicode.property("S").?,
    };
    var group_starts: [printable_groups.len]usize = @splat(0);
    var printable_count: usize = 0;
    for (0..utf8.constants.code_point_max + 1) |code_point| {
        var in_group = code_point == ' ';
        // Each group's ranges are in order, so a start that moves forward finds each code point.
        for (printable_groups, &group_starts) |group, *start| {
            for (0..group.len) |_| {
                if (start.* == group.len or group[start.*].hi >= code_point) break;
                start.* += 1;
            }
            in_group = in_group or (start.* < group.len and group[start.*].lo <= code_point);
        }
        try testing.expectEqual(in_group, is_printable(@intCast(code_point)));
        printable_count += @intFromBool(in_group);
    }
    try testing.expect(walk_holds(other_ranges, 0x85) and walk_holds(separator_ranges, 0xa0));
    try testing.expect(is_printable(0xfffd) and is_printable('\\') and !is_printable(0x7f));
    // DerivedGeneralCategory.txt of Unicode 17.0.0 gives 159,612 code points to L, M, N, P and
    // S, and U+0020 is one more.
    try testing.expectEqual(159_613, printable_count);
}
