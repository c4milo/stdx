//! logfmt, by the grammar of decision 94: a record is `name=value` pairs one space apart, then a
//! line feed. This file writes names and values. No value adds a line feed or a control character
//! to a record, whatever its bytes are (decision 91, **Values from the network**).

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const json = @import("json");
const utf8 = @import("utf8");
const Claims = @import("claims.zig").Claims;
const constants = @import("constants.zig");
const logfmt_run = @import("logfmt_run.zig");

/// The bare value that is null. A string of these bytes goes out quoted (decision 94).
pub const null_text = "null";

/// The escape of U+FFFD, which a quoted value writes for U+FFFD and for each byte outside a UTF-8
/// character (decision 94).
pub const replacement_escape = "\\ufffd";

/// Whether `byte` is a `name-char`: visible ASCII but DQUOTE, "=" and "\" (decision 94).
pub fn is_name_char(byte: u8) bool {
    return switch (byte) {
        '!', '#'...'<', '>'...'[', ']'...'~' => true,
        else => false,
    };
}

/// Whether `name` is a `name` of decision 94's grammar: one `name-char` or more.
pub fn is_name(comptime name: []const u8) bool {
    if (name.len == 0) return false;
    for (name) |byte| {
        if (!is_name_char(byte)) return false;
    }
    return true;
}

/// The bytes of the `bare-char` that `rest` starts with, or 0 when it starts with none. A
/// `bare-char` is visible ASCII but DQUOTE and "=", or a UTF-8 character but a C1 control and
/// U+FFFD (decision 94).
fn bare_char_len(rest: []const u8) usize {
    assert(rest.len > 0);
    if (rest[0] < utf8.constants.non_ascii_min) {
        return switch (rest[0]) {
            '!', '#'...'<', '>'...'~' => 1,
            else => 0,
        };
    }
    const len = utf8.character_len(rest) orelse return 0;
    const code_point = utf8.decode(rest[0..len]);
    if (is_control(code_point) or code_point == constants.replacement_character) return 0;
    return len;
}

/// Whether each unit of `bytes` is a `bare-char`. It is true for the empty slice.
pub fn all_bare(bytes: []const u8) bool {
    var index: usize = 0;
    // Each pass takes one byte or more, so `bytes.len` passes take all of them.
    for (0..bytes.len) |_| {
        if (index == bytes.len) break;
        const len = bare_char_len(bytes[index..]);
        if (len == 0) return false;
        index += len;
    }
    assert(index == bytes.len);
    return true;
}

/// Whether each unit of `bytes` is a `bare-char`, as `all_bare` says. With claim L4, each run of
/// ASCII `bare-char`s goes 16 bytes at a time (logfmt_run.zig), and each other unit as in
/// `all_bare`.
pub fn all_bare_with(comptime claims: Claims, bytes: []const u8) bool {
    if (comptime !claims.string_vectors) return all_bare(bytes);
    var index: usize = 0;
    // Each pass but the last takes one byte or more, so `bytes.len + 1` passes take all of them.
    for (0..bytes.len + 1) |_| {
        index += logfmt_run.run_len(.bare, bytes[index..]);
        if (index == bytes.len) break;
        const len = bare_char_len(bytes[index..]);
        if (len == 0) return false;
        index += len;
    }
    assert(index == bytes.len);
    return true;
}

/// Whether a string of `bytes` goes out bare: one `bare-char` or more, but not `null_text`.
fn is_bare(bytes: []const u8) bool {
    return bytes.len > 0 and all_bare(bytes) and !std.mem.eql(u8, bytes, null_text);
}

/// Writes `bytes` as a value. A value longer than `value_len_max` is cut at the start of a
/// character and ends with `constants.cut_mark` (decision 91). The empty string writes no value. A
/// value of `bare-char`s but `null_text` goes out bare, and each other value goes out quoted.
/// `claims` picks the paths, which write the same bytes (claims.zig).
pub fn write_string(writer: *codec.Writer, comptime claims: Claims, bytes: []const u8, value_len_max: u32) error{NoSpaceLeft}!void {
    assert(value_len_max >= constants.value_len_min);
    // The empty string goes out as `name=`, with no value (decision 94).
    if (bytes.len == 0) return;
    const kept = bytes[0..cut_len(bytes, value_len_max)];
    const mark: []const u8 = if (kept.len < bytes.len) constants.cut_mark else "";
    assert(kept.len + mark.len > 0);
    const is_null_text = mark.len == 0 and std.mem.eql(u8, kept, null_text);
    if (all_bare_with(claims, kept) and !is_null_text) {
        try writer.write_all(kept);
        try writer.write_all(mark);
        return;
    }
    try writer.write_octet('"');
    try write_quoted_with(writer, claims, kept);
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
/// byte outside a character, as decision 94's `plain` or `escape`.
pub fn write_quoted(writer: *codec.Writer, bytes: []const u8) error{NoSpaceLeft}!void {
    var index: usize = 0;
    // Each pass takes one byte or more, so `bytes.len` passes take all of them.
    for (0..bytes.len) |_| {
        if (index == bytes.len) break;
        index += try write_unit(writer, bytes[index..]);
    }
    assert(index == bytes.len);
}

/// Writes the inside of a quoted value, as `write_quoted` does. With claim L4, each run of ASCII
/// `plain` bytes goes 16 bytes at a time and out in one write (logfmt_run.zig), and each other
/// unit as in `write_quoted`.
pub fn write_quoted_with(writer: *codec.Writer, comptime claims: Claims, bytes: []const u8) error{NoSpaceLeft}!void {
    if (comptime !claims.string_vectors) return write_quoted(writer, bytes);
    var index: usize = 0;
    // Each pass but the last takes one byte or more, so `bytes.len + 1` passes take all of them.
    for (0..bytes.len + 1) |_| {
        const run_len = logfmt_run.run_len(.quoted, bytes[index..]);
        try writer.write_all(bytes[index..][0..run_len]);
        index += run_len;
        if (index == bytes.len) break;
        index += try write_unit(writer, bytes[index..]);
    }
    assert(index == bytes.len);
}

/// The bytes of the longest text that `write_unit` writes for one unit: a `\u` escape.
const unit_text_len_max = "\\u0000".len;

comptime {
    assert(unit_text_len_max >= utf8.constants.utf8_len_max);
}

/// Writes the inside of a quoted value whose text is itself a quoted value: the text that
/// `write_quoted` gives for `bytes`, with each DQUOTE and each "\" of it escaped again. A quoted
/// item of a list takes these escapes inside the list's quoted value.
pub fn write_quoted_twice(writer: *codec.Writer, bytes: []const u8) error{NoSpaceLeft}!void {
    var index: usize = 0;
    // Each pass takes one byte or more, so `bytes.len` passes take all of them.
    for (0..bytes.len) |_| {
        if (index == bytes.len) break;
        var unit_buffer: [unit_text_len_max]u8 = undefined;
        var unit: codec.Writer = .init(&unit_buffer);
        // A unit's text fits `unit_text_len_max` bytes, so the unit's writer has room.
        index += write_unit(&unit, bytes[index..]) catch unreachable;
        for (unit.written()) |byte| try write_escaped_again(writer, byte);
    }
    assert(index == bytes.len);
}

/// Writes one byte of an escape's text or of a character inside a quoted value: DQUOTE and "\" as
/// their escapes, and each other byte as it is.
fn write_escaped_again(writer: *codec.Writer, byte: u8) error{NoSpaceLeft}!void {
    switch (byte) {
        '"' => try writer.write_all("\\\""),
        '\\' => try writer.write_all("\\\\"),
        else => try writer.write_octet(byte),
    }
}

/// Writes the first unit of `rest`, and returns its bytes.
fn write_unit(writer: *codec.Writer, rest: []const u8) error{NoSpaceLeft}!usize {
    assert(rest.len > 0);
    if (rest[0] < utf8.constants.non_ascii_min) {
        try write_ascii(writer, rest[0]);
        return 1;
    }
    // Each byte outside a character goes out as one escape of U+FFFD (decision 94).
    const len = utf8.character_len(rest) orelse {
        try writer.write_all(replacement_escape);
        return 1;
    };
    const code_point = utf8.decode(rest[0..len]);
    // A C1 control could start a sequence on a terminal (ECMA-48 §5.3), and U+FFFD raw would read
    // as a byte outside a character, so each goes out as an escape (decision 94).
    if (is_control(code_point) or code_point == constants.replacement_character) {
        try write_u_escape(writer, code_point);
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
        // The other C0 controls and DEL (decision 94).
        else => try write_u_escape(writer, byte),
    }
}

/// Writes `\u` and the four lowercase hex digits of `code_point`, which is at most U+FFFF.
pub fn write_u_escape(writer: *codec.Writer, code_point: u21) error{NoSpaceLeft}!void {
    assert(code_point <= utf8.constants.three_octets_max);
    var bytes: [@sizeOf(u16)]u8 = undefined;
    // The more significant byte first, so that the digits read as the number.
    std.mem.writeInt(u16, &bytes, @intCast(code_point), .big);
    try writer.write_all("\\u");
    for (bytes) |byte| try writer.write_all(&hex_pair(byte));
}

/// The two lowercase hex digits of `byte`, the more significant first, from the table that the
/// `json` module's escapes read.
pub fn hex_pair(byte: u8) [constants.hex_digits_per_byte]u8 {
    const digits = json.constants.hex_digits_lower;
    return .{ digits[byte >> json.constants.nibble_bits], digits[byte & json.constants.nibble_mask] };
}

/// Writes the hex digits of `bytes`, two lowercase digits a byte, the more significant first. A
/// value of more than `value_len_max` digits keeps the bytes whose digits fit, then the cut mark.
/// No bytes write no value, as the empty string does.
pub fn write_hex(writer: *codec.Writer, bytes: []const u8, value_len_max: u32) error{NoSpaceLeft}!void {
    assert(value_len_max >= constants.value_len_min);
    const kept = bytes[0..@min(bytes.len, value_len_max / constants.hex_digits_per_byte)];
    for (kept) |byte| try writer.write_all(&hex_pair(byte));
    if (kept.len < bytes.len) try writer.write_all(constants.cut_mark);
}

/// The text of a comptime message as a value: bare, or quoted with its quotation marks, reverse
/// solidi and U+FFFD escaped. A message that is not UTF-8 or that holds a control character is a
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
    var index: usize = 0;
    for (0..message.len) |_| {
        if (index == message.len) break;
        const len = utf8.character_len(message[index..]).?;
        const character = message[index..][0..len];
        text = text ++ if (std.mem.eql(u8, character, "\""))
            "\\\""
        else if (std.mem.eql(u8, character, "\\"))
            "\\\\"
        else if (utf8.decode(character) == constants.replacement_character)
            replacement_escape
        else
            character;
        index += len;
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
const fuzz_input = @import("fuzz_input");
const claim_sets = @import("claims.zig").test_sets;

/// The room of each value that a test writes.
const test_buffer_len = 256;

/// Requires each set of claims to write `bytes` as `expected`.
fn expect_value(expected: []const u8, bytes: []const u8, value_len_max: u32) !void {
    inline for (claim_sets) |set| {
        var buffer: [test_buffer_len]u8 = undefined;
        var writer: codec.Writer = .init(&buffer);
        try write_string(&writer, set, bytes, value_len_max);
        try testing.expectEqualStrings(expected, writer.written());
    }
}

test "a value of bare-chars goes out bare, and each other value quoted" {
    try expect_value("served", "served", 64);
    try expect_value("/a/b?c", "/a/b?c", 64);
    try expect_value("\"/a/b?c=\"", "/a/b?c=", 64);
    try expect_value("\"a b\"", "a b", 64);
    try expect_value("\"a\\\"b\"", "a\"b", 64);
    try expect_value("a\\b", "a\\b", 64);
    try expect_value("\"a \\\\b\"", "a \\b", 64);
    try expect_value("\"\\n\\r\\t\"", "\n\r\t", 64);
    try expect_value("\"\\u0000\\u001b\\u007f\"", "\x00\x1b\x7f", 64);
    try expect_value("\"ñ €\"", "ñ €", 64);
    try expect_value("ñ€😀", "ñ€😀", 64);
}

test "the empty string writes no value, and the string null goes out quoted" {
    try expect_value("", "", 64);
    try expect_value("\"null\"", "null", 64);
    inline for (.{ "nul", "nulls", "Null", "true", "1" }) |text| try expect_value(text, text, 64);
}

test "a C1 control, U+FFFD and a byte outside a character go out as escapes" {
    try expect_value("\"\\u009b[2J\"", "\xc2\x9b[2J", 64);
    try expect_value("\"\\u0080\\u009f\"", "\xc2\x80\xc2\x9f", 64);
    // U+00A0 follows the C1 controls, and goes out bare as its UTF-8.
    try expect_value("\xc2\xa0", "\xc2\xa0", 64);
    try expect_value("\"a" ++ replacement_escape ++ "\"", "a\xef\xbf\xbd", 64);
    try expect_value("\"" ++ replacement_escape ++ replacement_escape ++ "\"", "\xff\xc3", 64);
    try expect_value("\"" ++ replacement_escape ++ replacement_escape ++ "\"", "\xe2\x82", 64);
    try expect_value("\"" ++ fuzz_input.repeat(replacement_escape, 3) ++ "\"", "\xed\xa0\x80", 64);
}

test "a quoted value's text escapes each DQUOTE and each reverse solidus again" {
    var buffer: [64]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    try write_quoted_twice(&writer, "a\"\\\n\x1b\u{9b}\xffé");
    try testing.expectEqualStrings("a\\\\\\\"\\\\\\\\\\\\n\\\\u001b\\\\u009b\\\\ufffdé", writer.written());
}

test "the escape of U+FFFD is the one that its code point writes" {
    var buffer: [16]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    try write_u_escape(&writer, constants.replacement_character);
    try testing.expectEqualStrings(replacement_escape, writer.written());
}

test "a long value is cut at a character's start and ends with the cut mark" {
    try expect_value("abc...", "abcdef", 3);
    try expect_value("ab...", "ab€", 4);
    try expect_value("ab€...", "ab€d", 5);
    try expect_value("\"a b...\"", "a bcd", 3);
    try expect_value("...", "€€", 1);
    try expect_value("...", "😀", 3);
    try expect_value("😀...", "😀😀", 7);
    try expect_value("abc", "abc", 3);
    try expect_value("nu...", "null", 2);
    try expect_value("null...", "nullx", 4);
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
    try testing.expectEqualStrings("", writer.written());
}

test "a message's text is bare, or quoted with its marks escaped" {
    try testing.expectEqualStrings("served", message_text("served"));
    try testing.expectEqualStrings("back\\slash", message_text("back\\slash"));
    try testing.expectEqualStrings("\"request done\"", message_text("request done"));
    try testing.expectEqualStrings("\"say \\\"hi\\\" \\\\ ok\"", message_text("say \"hi\" \\ ok"));
    try testing.expectEqualStrings("\"null\"", message_text("null"));
    try testing.expectEqualStrings("\"é " ++ replacement_escape ++ "\"", message_text("é \u{fffd}"));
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

test "a name holds name-chars alone, and no reverse solidus" {
    try testing.expect(is_name("worker_index"));
    try testing.expect(is_name("a.b-c/d"));
    inline for (.{ "", "a b", "a=b", "a\"b", "a\\b", "é" }) |name| try testing.expect(!is_name(name));
}

test "a value with no room fails, and writes nothing past the buffer" {
    var buffer: [8]u8 = @splat('#');
    var writer: codec.Writer = .init(buffer[0..4]);
    try testing.expectError(error.NoSpaceLeft, write_string(&writer, .{}, "a b c", 64));
    try testing.expectEqualSlices(u8, "####", buffer[4..]);
}
