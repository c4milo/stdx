//! Which characters a document and a name may hold.

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");
const platform = @import("platform");
const refusal = @import("refusal.zig");
const scan = @import("scan.zig");
const utf8 = @import("utf8");

/// The version of XML that a document says it has. A version of 1.x that is not 1.1 counts as 1.0 (XML §2.8).
pub const Version = enum { @"1.0", @"1.1" };

/// The part of a text that holds only allowed characters.
pub const Checked = struct {
    /// The bytes that are whole characters which a document may hold.
    len: usize,
    /// What is wrong after them, or null when the next character may still arrive.
    refused: ?refusal.Error = null,
};

/// Checks the start of a document's text, or a part that starts with a character, by the rules of XML 1.0.
/// line_ends.zig refuses the other characters that XML 1.1 does not allow. `is_last` says that no byte follows.
pub fn check(bytes: []const u8, is_last: bool, features: platform.CpuFeatures) Checked {
    const len = if (is_last) bytes.len else bytes.len - utf8.cut_character_len(bytes);
    assert(len <= bytes.len);
    if (utf8.is_valid(bytes[0..len], features) and has_only_allowed_characters(bytes[0..len])) return .{ .len = len };
    return check_each(bytes, is_last, .@"1.0");
}

/// Whether UTF-8 holds no character that XML refuses: the characters below U+0020 except the tab and
/// the line breaks, U+FFFE and U+FFFF (XML §2.2).
fn has_only_allowed_characters(bytes: []const u8) bool {
    var at: usize = 0;
    // One byte more than the group, since the check of U+FFFE and U+FFFF reads two bytes of each.
    while (bytes.len - at > group_len) : (at += group_len) {
        const group = bytes[at..][0 .. group_len + 1];
        var suspects: scan.Lanes = @splat(false);
        inline for (0..group_blocks) |index| {
            const block = scan.load(group, index * constants.block_len);
            const after = scan.load(group, index * constants.block_len + 1);
            suspects |= scan.controls(block);
            suspects |= scan.equal(block, noncharacter_lead) & scan.equal(after, noncharacter_second);
        }
        if (@reduce(.Or, suspects) and !holds_characters_in(bytes, at, at + group_len)) return false;
    }
    return holds_characters_in(bytes, at, bytes.len);
}

/// The blocks that `has_only_allowed_characters` judges at once.
const group_blocks = 4;
const group_len = group_blocks * constants.block_len;

/// `has_only_allowed_characters` for the characters that start between two places.
fn holds_characters_in(bytes: []const u8, start: usize, end: usize) bool {
    var at = start;
    while (at < end) : (at += constants.block_len) {
        const block = scan.load(bytes, at);
        // A block at the end holds zeros after the text, which are no part of it.
        const control = scan.first_control(block);
        if (control < constants.block_len and at + control < end) return false;
        if (scan.has_byte(block, noncharacter_lead) and has_noncharacter(bytes, at)) return false;
    }
    return true;
}

/// The first two bytes of U+FFFE and of U+FFFF in UTF-8 (RFC 3629 §3).
const noncharacter_lead = 0xEF;
const noncharacter_second = 0xBF;

/// Whether one of the block's characters is U+FFFE or U+FFFF. A character that starts in the block may end
/// after it.
fn has_noncharacter(bytes: []const u8, start: usize) bool {
    @branchHint(.unlikely);
    for (start..@min(start + constants.block_len, bytes.len)) |at| {
        const rest = bytes[at..];
        if (std.mem.startsWith(u8, rest, "\u{FFFE}") or std.mem.startsWith(u8, rest, "\u{FFFF}")) return true;
    }
    return false;
}

/// `check`, one character at a time, for either version. It finds the first character that is wrong.
pub fn check_each(bytes: []const u8, is_last: bool, version: Version) Checked {
    @branchHint(.cold);
    var at: usize = 0;
    while (at < bytes.len) {
        const len = utf8.character_len(bytes[at..]) orelse {
            const is_cut = !is_last and utf8.cut_character_len(bytes[at..]) == bytes.len - at;
            return .{ .len = at, .refused = if (is_cut) null else error.InvalidUtf8 };
        };
        const code_point = utf8.decode(bytes[at..][0..len]);
        if (!is_character(code_point, version)) return .{ .len = at, .refused = error.InvalidCharacter };
        at += len;
    }
    return .{ .len = at };
}

/// Whether a document may hold a character as a reference (XML §2.2, and XML 1.1 §2.2).
pub fn is_character(code_point: u32, version: Version) bool {
    return switch (code_point) {
        '\t', '\n', '\r' => true,
        0 => false,
        1...'\t' - 1, '\n' + 1...'\r' - 1, '\r' + 1...' ' - 1 => version == .@"1.1",
        constants.high_surrogate_min...constants.surrogate_max => false,
        constants.noncharacter_min, constants.noncharacter_max => false,
        else => code_point <= constants.code_point_max,
    };
}

/// Whether a document can hold a character as a reference alone: the parser refuses the character itself, or reads it as
/// a line feed (XML §2.11, and XML 1.1 §2.2, §2.11). The caller has refused U+0000, which no document can hold.
pub fn is_reference_only(code_point: u32, version: Version) bool {
    return switch (code_point) {
        '\r' => true,
        '\t', '\n' => false,
        0...'\t' - 1, '\n' + 1...'\r' - 1, '\r' + 1...' ' - 1, constants.delete...constants.c1_last, constants.line_separator => version == .@"1.1",
        else => false,
    };
}

/// Whether a name may start with a character (XML §2.3, production 4). XML 1.1 has the same rule.
pub fn starts_name(code_point: u21) bool {
    return is_in(&constants.name_start_ranges, code_point);
}

/// Whether a name may hold a character after its first (XML §2.3, production 4a).
pub fn continues_name(code_point: u21) bool {
    return starts_name(code_point) or is_in(&constants.name_ranges, code_point);
}

inline fn is_in(comptime ranges: []const constants.CodePointRange, code_point: u21) bool {
    inline for (ranges) |range| {
        if (code_point >= range.first and code_point <= range.last) return true;
    }
    return false;
}

/// Whether a public identifier may hold a byte (XML §2.3, production 13).
pub fn is_public_character(byte: u8) bool {
    if (std.ascii.isAlphanumeric(byte)) return true;
    return std.mem.indexOfScalar(u8, " \r\n-'()+,./:=?;!*#@$_%", byte) != null;
}

const testing = std.testing;
const target_features = platform.CpuFeatures.target();

test "check takes each character of XML 1.0 and refuses each other one" {
    var bytes: [constants.character_len_max]u8 = undefined;
    for (0..constants.code_point_max + 1) |value| {
        if (value >= constants.high_surrogate_min and value <= constants.surrogate_max) continue;
        const code_point: u21 = @intCast(value);
        const text = bytes[0..utf8.encoded_len(code_point)];
        utf8.encode(code_point, text);
        const is_right = is_character(code_point, .@"1.0");
        const checked = check(text, true, target_features);
        try testing.expectEqual(if (is_right) text.len else 0, checked.len);
        try testing.expectEqual(if (is_right) null else @as(?refusal.Error, error.InvalidCharacter), checked.refused);
    }
}

test "check finds the first wrong character at each place of a text" {
    const wrong = [_]struct { []const u8, refusal.Error }{
        .{ "\x00", error.InvalidCharacter },         .{ "\x1f", error.InvalidCharacter }, .{ "\xEF\xBF\xBE", error.InvalidCharacter },
        .{ "\xEF\xBF\xBF", error.InvalidCharacter }, .{ "\xFF", error.InvalidUtf8 },      .{ "\xC0\x80", error.InvalidUtf8 },
    };
    const text_len = 70;
    for (wrong) |case| {
        for (0..text_len) |place| {
            var text: [text_len + constants.character_len_max]u8 = @splat('a');
            for (text[place..][0..case[0].len], case[0]) |*byte, value| byte.* = value;
            for ([_]bool{ false, true }) |is_last| {
                const checked = check(&text, is_last, target_features);
                try testing.expectEqual(place, checked.len);
                try testing.expectEqual(case[1], checked.refused.?);
            }
        }
    }
}

test "check waits for the end of a character that is cut, and refuses it when nothing follows" {
    const text = "abc\u{20AC}";
    for (4..text.len) |len| {
        try testing.expectEqual(Checked{ .len = 3 }, check(text[0..len], false, target_features));
        try testing.expectEqual(Checked{ .len = 3, .refused = error.InvalidUtf8 }, check(text[0..len], true, target_features));
    }
    try testing.expectEqual(Checked{ .len = text.len }, check(text, false, target_features));
}

test "XML 1.1 lets a reference name each control character but zero" {
    for (1..' ') |code_point| try testing.expect(is_character(@intCast(code_point), .@"1.1"));
    try testing.expect(!is_character(0, .@"1.1"));
    try testing.expect(!is_character(constants.noncharacter_max, .@"1.1"));
    try testing.expect(!is_character(constants.code_point_max + 1, .@"1.1"));
}

test "a name starts and goes on with the characters of the specification" {
    try testing.expect(starts_name('_') and starts_name(':') and starts_name(0xE9) and starts_name(0x10000));
    for ([_]u21{ '-', '.', '0', 0xB7, 0x300, 0x203F }) |code_point| {
        try testing.expect(!starts_name(code_point) and continues_name(code_point));
    }
    for ([_]u21{ ' ', '/', ';', '=', '>', '@', '[', '`', '{', 0xB6, 0xB8 }) |code_point| {
        try testing.expect(!continues_name(code_point));
    }
}

test "each range of a name ends where the specification ends it" {
    // The first and the last character of each range past ASCII (XML §2.3, productions 4 and 4a).
    const edges = [_][2]u21{
        .{ 0xC0, 0xD6 },     .{ 0xD8, 0xF6 },     .{ 0xF8, 0x37D },    .{ 0x37F, 0x1FFF },
        .{ 0x200C, 0x200D }, .{ 0x203F, 0x2040 }, .{ 0x2070, 0x218F }, .{ 0x2C00, 0x2FEF },
        .{ 0x3001, 0xD7FF }, .{ 0xF900, 0xFDCF }, .{ 0xFDF0, 0xFFFD }, .{ 0x10000, 0xEFFFF },
    };
    for (edges, 0..) |edge, index| {
        const first, const last = edge;
        try testing.expect(continues_name(first) and continues_name(last));
        try testing.expect(!continues_name(last + 1) or last + 1 == 0x10000);
        if (index > 0) try testing.expect(!continues_name(first - 1));
    }
    // A name starts with none of the marks that it may hold.
    for ([_]u21{ 0x2FF, 0x370 }) |code_point| try testing.expect(starts_name(code_point));
    for ([_]u21{ 0x300, 0x36F, 0x203F, 0x2040 }) |code_point| try testing.expect(!starts_name(code_point));
}
