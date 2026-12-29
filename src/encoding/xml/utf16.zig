//! UTF-16 to UTF-8 (RFC 2781 §2.2).

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");
const utf8 = @import("utf8");

pub const Converted = struct {
    /// The bytes of UTF-16 that were read, and those of UTF-8 that were written.
    read: usize,
    written: usize,
    /// Whether half a pair of surrogates stands after the bytes that were read.
    has_unpaired_surrogate: bool = false,
};

/// Converts the whole characters that start `source`, as many as fit in `out`. A character that `source` cuts
/// stays unread.
pub fn convert(source: []const u8, endian: std.builtin.Endian, out: []u8) Converted {
    var result: Converted = .{ .read = 0, .written = 0 };
    while (first_character(source[result.read..], endian)) |character| {
        const code_point = character.code_point orelse {
            result.has_unpaired_surrogate = true;
            break;
        };
        const len = utf8.encoded_len(code_point);
        if (out.len - result.written < len) break;
        utf8.encode(code_point, out[result.written..][0..len]);
        result.written += len;
        result.read += character.len;
    }
    assert(result.read <= source.len and result.written <= out.len);
    return result;
}

const Character = struct {
    /// Null for half a pair of surrogates.
    code_point: ?u21,
    /// Its bytes of UTF-16.
    len: usize,
};

/// The character that starts `source`, or null when `source` cuts it.
fn first_character(source: []const u8, endian: std.builtin.Endian) ?Character {
    if (source.len < constants.utf16_unit_len) return null;
    const unit = unit_at(source, endian);
    if (unit < constants.high_surrogate_min or unit > constants.surrogate_max) {
        return .{ .code_point = unit, .len = constants.utf16_unit_len };
    }
    if (unit < constants.low_surrogate_min and source.len < constants.utf16_pair_len) return null;
    return .{ .code_point = pair_code_point(source, endian), .len = constants.utf16_pair_len };
}

fn unit_at(bytes: []const u8, endian: std.builtin.Endian) u16 {
    return std.mem.readInt(u16, bytes[0..constants.utf16_unit_len], endian);
}

/// The character of a pair of surrogates, or null when the two units are no pair (RFC 2781 §2.2).
fn pair_code_point(bytes: []const u8, endian: std.builtin.Endian) ?u21 {
    const high = unit_at(bytes, endian);
    if (!std.unicode.utf16IsHighSurrogate(high)) return null;
    return std.unicode.utf16DecodeSurrogatePair(&.{ high, unit_at(bytes[constants.utf16_unit_len..], endian) }) catch null;
}

const testing = std.testing;

test "convert gives the UTF-8 of each length, in both orders" {
    const text = "a\u{E9}\u{20AC}\u{10000}\u{10FFFF}";
    const units = std.unicode.utf8ToUtf16LeStringLiteral(text);
    for ([_]std.builtin.Endian{ .little, .big }) |endian| {
        var source: [units.len * constants.utf16_unit_len]u8 = undefined;
        for (units, 0..) |unit, index| {
            const bytes = source[index * constants.utf16_unit_len ..][0..constants.utf16_unit_len];
            std.mem.writeInt(u16, bytes, std.mem.littleToNative(u16, unit), endian);
        }
        var out: [text.len]u8 = undefined;
        const converted = convert(&source, endian, &out);
        try testing.expectEqual(Converted{ .read = source.len, .written = text.len }, converted);
        try testing.expectEqualStrings(text, &out);
    }
}

test "convert leaves a character that the source cuts, or that does not fit" {
    var out: [constants.character_len_max]u8 = undefined;
    try testing.expectEqual(Converted{ .read = 2, .written = 1 }, convert("a\x00\x3D\xD8\x00", .little, &out));
    try testing.expectEqual(Converted{ .read = 2, .written = 1 }, convert("a\x00\x3D\xD8\x00\xDE", .little, &out));
    try testing.expectEqual(Converted{ .read = 0, .written = 0 }, convert("a", .little, &out));
}

test "convert refuses half a pair of surrogates" {
    var out: [constants.character_len_max]u8 = undefined;
    for ([_][]const u8{ "\x00\xDCa\x00", "\x00\xD8a\x00", "\x00\xD8\x00\xD8", "\x00\xDC" }) |source| {
        try testing.expectEqual(Converted{ .read = 0, .written = 0, .has_unpaired_surrogate = true }, convert(source, .little, &out));
    }
}
