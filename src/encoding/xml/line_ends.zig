//! The rules of XML 1.1 for the text of a document that XML 1.0 does not have.

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");
const scan = @import("scan.zig");

pub const Rewritten = struct {
    /// The bytes that the text now has.
    len: usize,
    /// Whether a control character that only a reference may name stands after them (XML 1.1 §2.2).
    has_invalid_character: bool = false,
};

/// The first byte of U+0080 to U+00BF in UTF-8 (RFC 3629 §3).
const latin_lead = 0xC2;
/// The line ends that XML 1.0 does not have (XML 1.1 §2.11).
const separator = "\u{2028}";
const next_line = "\u{85}";
/// The second byte in UTF-8 of U+009F, the last control character. It equals the code point.
const control_max = constants.c1_last;
const delete = constants.delete;

/// Writes each of the line ends U+0085 and U+2028 from `start` on as a line feed, in place (XML 1.1 §2.11). The
/// parser reads a carriage return and a line feed after it as one line end, which is right for U+0085. Before
/// U+2028 a carriage return is a line end of its own, so it becomes a line feed too. `text` holds whole
/// characters, and was rewritten up to `start`. The length in the result counts from the start of `text`.
pub fn rewrite(text: []u8, start: usize) Rewritten {
    var from = start;
    var to = start;
    while (from < text.len) {
        const end = plain_end(text, from);
        if (to != from) @memmove(text[to..][0 .. end - from], text[from..end]);
        to += end - from;
        from = end;
        if (from == text.len) break;
        const line_end_len = line_end_at(text[from..]);
        if (line_end_len == 0 and is_control(text[from..])) return .{ .len = to, .has_invalid_character = true };
        if (line_end_len == separator.len and to > 0 and text[to - 1] == '\r') text[to - 1] = '\n';
        text[to] = if (line_end_len > 0) '\n' else text[from];
        to += 1;
        from += @max(line_end_len, 1);
    }
    assert(to <= text.len);
    return .{ .len = to };
}

/// The first byte from `start` that a rule of XML 1.1 may name, or the end.
fn plain_end(text: []const u8, start: usize) usize {
    var at = start;
    while (at < text.len) : (at += constants.block_len) {
        const lane = scan.first_of(scan.load(text, at), .{ delete, latin_lead, separator[0] });
        if (lane < constants.block_len) return at + lane;
    }
    return text.len;
}

fn line_end_at(text: []const u8) usize {
    if (std.mem.startsWith(u8, text, separator)) return separator.len;
    return if (std.mem.startsWith(u8, text, next_line)) next_line.len else 0;
}

fn is_control(text: []const u8) bool {
    return text[0] == delete or (text[0] == latin_lead and text[1] <= control_max);
}

const testing = std.testing;

fn expect_rewritten(expected: []const u8, comptime source: []const u8) !void {
    var text = source[0..].*;
    const rewritten = rewrite(&text, 0);
    try testing.expect(!rewritten.has_invalid_character);
    try testing.expectEqualStrings(expected, text[0..rewritten.len]);
}

test "the line ends of XML 1.1 become line feeds" {
    try expect_rewritten("a\nb\nc", "a\u{85}b\u{2028}c");
    try expect_rewritten("\r\n\n", "\r\u{85}\u{2028}");
    try expect_rewritten("a\n\n", "a\r\u{2028}");
    try expect_rewritten("\u{A0}\u{BF}\u{E9}\u{2029}\u{20AC}", "\u{A0}\u{BF}\u{E9}\u{2029}\u{20AC}");
    try expect_rewritten("a" ** 40 ++ "\n" ++ "b" ** 40, "a" ** 40 ++ "\u{2028}" ++ "b" ** 40);
    try expect_rewritten("", "");
}

test "a carriage return that came before is a line end of its own before U+2028" {
    var text = "a\r\u{2028}".*;
    try testing.expectEqual(Rewritten{ .len = 3 }, rewrite(&text, 2));
    try testing.expectEqualStrings("a\n\n", text[0..3]);
}

test "a control character that XML 1.1 refuses ends the text" {
    inline for (.{ "\x7F", "\u{80}", "\u{84}", "\u{86}", "\u{9F}" }) |control| {
        var text = ("ab\u{85}" ++ control ++ "c").*;
        try testing.expectEqual(Rewritten{ .len = 3, .has_invalid_character = true }, rewrite(&text, 0));
    }
}

/// Bytes that make every case of the rules in a short text, whole characters or not.
const drawn_bytes = "a\r\n\x7F\xC2\x85\x9F\xA0\xE2\x80\xA8";
const drawn_len_max = 5;
/// The number of texts of up to `drawn_len_max` of those bytes that hold a line feed once they are rewritten.
const short_texts_with_line_ends = 2001;

/// The rules of XML 1.1 §2.11 and §2.2 as they read, one character at a time.
fn rewrite_plainly(text: []const u8, output: *[drawn_len_max]u8) !Rewritten {
    var characters = (try std.unicode.Utf8View.init(text)).iterator();
    var to: usize = 0;
    while (characters.nextCodepointSlice()) |character| {
        const code_point = try std.unicode.utf8Decode(character);
        const is_line_end = code_point == '\u{85}' or code_point == '\u{2028}';
        if (!is_line_end and code_point >= delete and code_point <= control_max) return .{ .len = to, .has_invalid_character = true };
        if (code_point == '\u{2028}' and to > 0 and output[to - 1] == '\r') output[to - 1] = '\n';
        const written = if (is_line_end) "\n" else character;
        @memcpy(output[to..][0..written.len], written);
        to += written.len;
    }
    return .{ .len = to };
}

/// The text of `len` drawn bytes that `number` names.
fn drawn_text(number: usize, storage: *[drawn_len_max]u8, len: usize) []u8 {
    var digits = number;
    for (storage[0..len]) |*byte| {
        byte.* = drawn_bytes[digits % drawn_bytes.len];
        digits /= drawn_bytes.len;
    }
    return storage[0..len];
}

test "each short text of the bytes that the rules name is rewritten as the rules read" {
    var with_line_ends: usize = 0;
    for (0..drawn_len_max + 1) |len| {
        for (0..std.math.pow(usize, drawn_bytes.len, len)) |number| {
            var storage: [drawn_len_max]u8 = undefined;
            const text = drawn_text(number, &storage, len);
            var expected: [drawn_len_max]u8 = undefined;
            const plain = rewrite_plainly(text, &expected) catch continue;
            try testing.expectEqual(plain, rewrite(text, 0));
            try testing.expectEqualStrings(expected[0..plain.len], text[0..plain.len]);
            with_line_ends += @intFromBool(std.mem.find(u8, text[0..plain.len], "\n") != null);
        }
    }
    try testing.expectEqual(short_texts_with_line_ends, with_line_ends);
}
