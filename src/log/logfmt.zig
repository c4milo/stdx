//! logfmt, by the grammar of decision 91: a record is `name=value` pairs one space apart, then a
//! line feed. This file writes names and values. No value adds a line feed or a control character
//! to a record, whatever its bytes are (decision 91, **Values from the network**).

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const json = @import("json");
const utf8 = @import("utf8");
const constants = @import("constants.zig");

/// Whether `byte` is a `bare-char`: visible ASCII but DQUOTE, "=" and "\" (decision 91).
pub fn is_bare_char(byte: u8) bool {
    return switch (byte) {
        '!', '#'...'<', '>'...'[', ']'...'~' => true,
        else => false,
    };
}

/// Whether `bytes` go out bare: one `bare-char` or more (decision 91).
pub fn is_bare(bytes: []const u8) bool {
    if (bytes.len == 0) return false;
    for (bytes) |byte| {
        if (!is_bare_char(byte)) return false;
    }
    return true;
}

/// Whether `name` is a `name` of decision 91's grammar: one `bare-char` or more.
pub fn is_name(comptime name: []const u8) bool {
    return is_bare(name);
}

/// Writes `bytes` as a value. A value longer than `value_len_max` is cut at the start of a
/// character and ends with `constants.cut_mark` (decision 91). A value of `bare-char`s goes out
/// bare, and each other value goes out quoted.
pub fn write_string(writer: *codec.Writer, bytes: []const u8, value_len_max: u32) error{NoSpaceLeft}!void {
    assert(value_len_max >= constants.value_len_min);
    const kept = bytes[0..cut_len(bytes, value_len_max)];
    const mark: []const u8 = if (kept.len < bytes.len) constants.cut_mark else "";
    if (is_bare(kept)) {
        try writer.write_all(kept);
        try writer.write_all(mark);
        return;
    }
    try writer.write_octet('"');
    try write_quoted(writer, kept);
    try writer.write_all(mark);
    try writer.write_octet('"');
}

/// The bytes of `bytes` that a value keeps: all of them, or `value_len_max` of them at most, cut
/// before the continuation bytes of a character that the limit splits (RFC 3629 §3).
pub fn cut_len(bytes: []const u8, value_len_max: u32) usize {
    if (bytes.len <= value_len_max) return bytes.len;
    var end: usize = value_len_max;
    // A character holds at most `utf8_len_max - 1` continuation bytes after its lead.
    for (0..utf8.constants.utf8_len_max - 1) |_| {
        if (end == 0 or !is_continuation(bytes[end])) break;
        end -= 1;
    }
    assert(end <= value_len_max);
    return end;
}

fn is_continuation(byte: u8) bool {
    return byte >= utf8.constants.continuation_min and byte <= utf8.constants.continuation_max;
}

/// Writes the inside of a quoted value: each unit of `bytes`, an ASCII byte, a character, or a
/// byte outside a character, as decision 91's `plain` or `escape`.
pub fn write_quoted(writer: *codec.Writer, bytes: []const u8) error{NoSpaceLeft}!void {
    var index: usize = 0;
    // Each pass takes one byte or more, so `bytes.len` passes take all of them.
    for (0..bytes.len) |_| {
        if (index == bytes.len) break;
        index += try write_unit(writer, bytes[index..]);
    }
    assert(index == bytes.len);
}

/// Writes the first unit of `rest`, and returns its bytes.
fn write_unit(writer: *codec.Writer, rest: []const u8) error{NoSpaceLeft}!usize {
    assert(rest.len > 0);
    if (rest[0] < utf8.constants.non_ascii_min) {
        try write_ascii(writer, rest[0]);
        return 1;
    }
    // A byte outside a character goes out as `\x` and its digits (decision 91).
    const len = utf8.character_len(rest) orelse {
        try write_hex_escape(writer, rest[0]);
        return 1;
    };
    // A C1 control character could start a sequence on a terminal (ECMA-48), so each of its
    // bytes goes out escaped (decision 91).
    if (is_control(utf8.decode(rest[0..len]))) {
        for (rest[0..len]) |byte| try write_hex_escape(writer, byte);
        return len;
    }
    try writer.write_all(rest[0..len]);
    return len;
}

/// Whether `code_point` is a control character: a C0 control, DEL or a C1 control (ECMA-48 §5).
fn is_control(code_point: u21) bool {
    return code_point < ' ' or code_point == constants.del or
        (code_point >= constants.c1_min and code_point <= constants.c1_max);
}

/// Writes one ASCII byte inside a quoted value: `plain` as it is, and the rest as an `escape`.
fn write_ascii(writer: *codec.Writer, byte: u8) error{NoSpaceLeft}!void {
    assert(byte < utf8.constants.non_ascii_min);
    switch (byte) {
        '"' => try writer.write_all("\\\""),
        '\\' => try writer.write_all("\\\\"),
        '\n' => try writer.write_all("\\n"),
        '\r' => try writer.write_all("\\r"),
        '\t' => try writer.write_all("\\t"),
        ' ', '!', '#'...'[', ']'...'~' => try writer.write_octet(byte),
        // The other C0 controls and DEL (decision 91).
        else => try write_hex_escape(writer, byte),
    }
}

/// Writes `\x` and the two lowercase hex digits of `byte`.
fn write_hex_escape(writer: *codec.Writer, byte: u8) error{NoSpaceLeft}!void {
    try writer.write_all("\\x");
    try writer.write_all(&hex_pair(byte));
}

/// The two lowercase hex digits of `byte`, the more significant first, from the table that the
/// `json` module's escapes read.
fn hex_pair(byte: u8) [constants.hex_digits_per_byte]u8 {
    const digits = json.constants.hex_digits_lower;
    return .{ digits[byte >> json.constants.nibble_bits], digits[byte & json.constants.nibble_mask] };
}

/// Writes the hex digits of `bytes`, two lowercase digits a byte, the more significant first. A
/// value of more than `value_len_max` digits keeps the bytes whose digits fit, then the cut mark.
pub fn write_hex(writer: *codec.Writer, bytes: []const u8, value_len_max: u32) error{NoSpaceLeft}!void {
    assert(value_len_max >= constants.value_len_min);
    const kept = bytes[0..@min(bytes.len, value_len_max / constants.hex_digits_per_byte)];
    for (kept) |byte| try writer.write_all(&hex_pair(byte));
    if (kept.len < bytes.len) try writer.write_all(constants.cut_mark);
    // An empty value goes out quoted, as `write_string` writes the empty string.
    if (bytes.len == 0) try writer.write_all("\"\"");
}

/// The text of a comptime message as a value: bare, or quoted with its quotation marks and
/// reverse solidi escaped. A message that is not UTF-8 or that holds a control character is a
/// compile error, so the text needs no other escape (decision 91, **The formats**).
pub fn message_text(comptime message: []const u8) []const u8 {
    return comptime quote_message(message);
}

fn quote_message(comptime message: []const u8) []const u8 {
    @setEvalBranchQuota(constants.message_quota_base + constants.message_quota_per_byte * message.len);
    if (!is_utf8(message)) @compileError("decision 91: a message must be UTF-8");
    if (has_control(message)) @compileError("decision 91: a message holds a control character");
    if (is_bare(message)) return message;
    var text: []const u8 = "\"";
    for (message) |byte| {
        text = text ++ switch (byte) {
            '"' => "\\\"",
            '\\' => "\\\\",
            else => &[1]u8{byte},
        };
    }
    return text ++ "\"";
}

/// Whether `bytes` are UTF-8 whole, read a character at a time by the `utf8` module (RFC 3629 §4).
fn is_utf8(bytes: []const u8) bool {
    var index: usize = 0;
    // Each pass takes one character, one byte or more.
    for (0..bytes.len) |_| {
        if (index == bytes.len) break;
        index += utf8.character_len(bytes[index..]) orelse return false;
    }
    return true;
}

/// Whether `bytes`, which are UTF-8, hold a control character of `is_control`.
fn has_control(bytes: []const u8) bool {
    var index: usize = 0;
    for (0..bytes.len) |_| {
        if (index == bytes.len) break;
        const len = utf8.character_len(bytes[index..]).?;
        if (is_control(utf8.decode(bytes[index..][0..len]))) return true;
        index += len;
    }
    return false;
}

// Tests.

const testing = std.testing;

/// The room of each value that a test writes.
const test_buffer_len = 256;

fn expect_value(expected: []const u8, bytes: []const u8, value_len_max: u32) !void {
    var buffer: [test_buffer_len]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    try write_string(&writer, bytes, value_len_max);
    try testing.expectEqualStrings(expected, writer.written());
}

test "a value of bare-chars goes out bare, and each other value quoted" {
    try expect_value("served", "served", 64);
    try expect_value("/a/b?c", "/a/b?c", 64);
    try expect_value("\"/a/b?c=\"", "/a/b?c=", 64);
    try expect_value("\"\"", "", 64);
    try expect_value("\"a b\"", "a b", 64);
    try expect_value("\"a\\\"b\"", "a\"b", 64);
    try expect_value("\"a\\\\b\"", "a\\b", 64);
    try expect_value("\"\\n\\r\\t\"", "\n\r\t", 64);
    try expect_value("\"\\x00\\x1b\\x7f\"", "\x00\x1b\x7f", 64);
    try expect_value("\"ñ €\"", "ñ €", 64);
}

test "a C1 control and a byte outside a character go out as escapes" {
    try expect_value("\"\\xc2\\x9b[2J\"", "\xc2\x9b[2J", 64);
    try expect_value("\"\\xc2\\x80\\xc2\\x9f\"", "\xc2\x80\xc2\x9f", 64);
    // U+00A0 follows the C1 controls, and goes out as its UTF-8.
    try expect_value("\"\xc2\xa0\"", "\xc2\xa0", 64);
    try expect_value("\"\\xff\\xc3\"", "\xff\xc3", 64);
    try expect_value("\"\\xe2\\x82\"", "\xe2\x82", 64);
}

test "a long value is cut at a character's start and ends with the cut mark" {
    try expect_value("abc...", "abcdef", 3);
    try expect_value("ab...", "ab€", 4);
    try expect_value("\"ab€...\"", "ab€d", 5);
    try expect_value("\"...\"", "€€", 1);
    try expect_value("\"...\"", "😀", 3);
    try expect_value("\"😀...\"", "😀😀", 7);
    try expect_value("abc", "abc", 3);
}

test "the hex of bytes, cut to the digits that fit" {
    var buffer: [64]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    try write_hex(&writer, "\x00\xab\xff", 64);
    try testing.expectEqualStrings("00abff", writer.written());
    writer = .init(&buffer);
    try write_hex(&writer, "\x00\xab\xff", 5);
    try testing.expectEqualStrings("00ab...", writer.written());
    writer = .init(&buffer);
    try write_hex(&writer, "", 5);
    try testing.expectEqualStrings("\"\"", writer.written());
}

test "a message's text is bare, or quoted with its marks escaped" {
    try testing.expectEqualStrings("served", message_text("served"));
    try testing.expectEqualStrings("\"request done\"", message_text("request done"));
    try testing.expectEqualStrings("\"say \\\"hi\\\" \\\\ ok\"", message_text("say \"hi\" \\ ok"));
    try testing.expectEqualStrings("\"\"", message_text(""));
}

test "a message's control characters: C0, DEL and C1" {
    inline for (.{ "\x00", "a\x1fb", "\x7f", "\xc2\x80", "a\xc2\x9f" }) |message| {
        try testing.expect(comptime has_control(message));
    }
    inline for (.{ " ~", "\xc2\xa0", "é€😀", "" }) |message| {
        try testing.expect(!comptime has_control(message));
    }
}

test "a message is UTF-8 whole, by the utf8 module" {
    inline for (.{ "", "served", "é€😀" }) |message| try testing.expect(comptime is_utf8(message));
    inline for (.{ "\xc2", "\xff", "a\xed\xa0\x80", "\xc0\xaf", "é\x80" }) |message| {
        try testing.expect(!comptime is_utf8(message));
    }
}

test "a value with no room fails, and writes nothing past the buffer" {
    var buffer: [8]u8 = @splat('#');
    var writer: codec.Writer = .init(buffer[0..4]);
    try testing.expectError(error.NoSpaceLeft, write_string(&writer, "a b c", 64));
    try testing.expectEqualSlices(u8, "####", buffer[4..]);
}
