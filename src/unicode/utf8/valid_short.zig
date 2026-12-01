//! The check of a short slice, which `is_valid` runs below `short_len_max` octets: a slice of ASCII
//! by its words, and any other one an octet at a time through `Validator`. Below that length the
//! vector check's setup, and on x86-64 its call into a variant object, cost more than the octets it
//! saves (design §8 step 37).

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");
const Validator = @import("validator.zig").Validator;

/// The octets of the word the ASCII test reads at once.
const word_len = @sizeOf(u64);

/// The high bit of each octet of a word. An octet below `non_ascii_min` sets none of them, and is a
/// character alone (RFC 3629 §3).
const high_bits: u64 = std.mem.readInt(u64, &@as([word_len]u8, @splat(constants.non_ascii_min)), .little);

/// Whether `octets` is ASCII. It ORs the slice's words, the last one overlapping the one before it,
/// or its octets when it is shorter than a word, and tests the high bit of each octet once.
fn is_ascii(octets: []const u8) bool {
    assert(octets.len < constants.short_len_max);
    if (octets.len < word_len) {
        var high: u8 = 0;
        for (octets) |octet| high |= octet;
        return high < constants.non_ascii_min;
    }
    var high = std.mem.readInt(u64, octets[octets.len - word_len ..][0..word_len], .little);
    for (0..octets.len / word_len) |index| high |= std.mem.readInt(u64, octets[index * word_len ..][0..word_len], .little);
    return high & high_bits == 0;
}

/// Whether `octets`, shorter than `short_len_max`, is UTF-8 whole (RFC 3629 §4).
pub fn valid_short(octets: []const u8) bool {
    assert(octets.len < constants.short_len_max);
    if (is_ascii(octets)) return true;
    var validator: Validator = .{};
    for (octets) |octet| {
        if (!validator.accept(octet)) return false;
    }
    return validator.between_characters();
}

// Tests.

const testing = std.testing;

/// The octets at each edge of RFC 3629 §4's ranges, with one inside each, as block.zig lists them.
const edge_octets = "\x00\x41\x7f\x80\x9f\xa0\xbf\xc0\xc1\xc2\xdf\xe0\xe1\xec\xed\xee\xef\xf0\xf1\xf3\xf4\xf5\xf7\xf8\xff";

fn valid_scalar(octets: []const u8) bool {
    var validator: Validator = .{};
    for (octets) |octet| {
        if (!validator.accept(octet)) return false;
    }
    return validator.between_characters();
}

test "valid_short judges two edge octets at every place of every short length as the machine does" {
    var buffer: [constants.short_len_max - 1]u8 = undefined;
    for (0..buffer.len + 1) |len| for (0..len) |offset| for (edge_octets) |first| for (edge_octets) |second| {
        const octets = buffer[0..len];
        @memset(octets, 'a');
        octets[offset] = first;
        if (offset + 1 < len) octets[offset + 1] = second;
        try testing.expectEqual(valid_scalar(octets), valid_short(octets));
    };
}

test "valid_short finds a non-ASCII octet in the first word, the last, and a word between" {
    try testing.expect(valid_short(""));
    try testing.expect(valid_short("a" ** (constants.short_len_max - 1)));
    try testing.expect(!valid_short("\x80" ++ "a" ** 20));
    try testing.expect(!valid_short("a" ** 20 ++ "\x80"));
    try testing.expect(!valid_short("a" ** 11 ++ "\xff" ++ "a" ** 11));
    try testing.expect(!valid_short("abc\xc3"));
    try testing.expect(valid_short("abc\xc3\xa9"));
}
