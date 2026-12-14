//! The check and the count of a short slice, which `is_valid` and `character_count` run below
//! `short_len_max` octets: a slice of ASCII by its words, and any other one a character at a time.
//! Below that length the vector check's setup, and on x86-64 its call into a variant object, cost
//! more than the octets it saves (design §8 steps 37 and 38).

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");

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
    return characters(octets) != null;
}

/// The characters of `octets`, shorter than `short_len_max`, when it is UTF-8 whole; null when it
/// is not.
pub fn count_short(octets: []const u8) ?usize {
    assert(octets.len < constants.short_len_max);
    if (is_ascii(octets)) return octets.len;
    return characters(octets);
}

/// The characters of `octets` a character at a time, or null at the first octet UTF-8 cannot
/// hold there (RFC 3629 §4). Each character's first octet gives its length and the range of the
/// octet after it, through `leads`. Each octet after the second is any continuation octet.
fn characters(octets: []const u8) ?usize {
    var count: usize = 0;
    var index: usize = 0;
    for (0..octets.len) |_| {
        if (index == octets.len) break;
        const lead = leads[octets[index]];
        if (lead.len == 1) {
            index += 1;
        } else {
            if (lead.len == 0 or octets.len - index < lead.len) return null;
            if (!continues(lead, octets[index..][0..lead.len])) return null;
            index += lead.len;
        }
        count += 1;
    }
    assert(index == octets.len);
    return count;
}

/// Whether the octets after a first octet of two to four are the ones `lead` asks for: the second
/// in `lead`'s range, and each after it a continuation octet (RFC 3629 §4).
fn continues(lead: Lead, character: []const u8) bool {
    assert(character.len == lead.len and lead.len >= two_octets);
    if (character[1] < lead.low or character[1] > lead.high) return false;
    for (character[two_octets..]) |octet| {
        if (octet & lead_mask != constants.continuation_min) return false;
    }
    return true;
}

/// What a first octet says of its character: its length in octets, 0 for an octet no character
/// starts with, and the range of the octet after it.
const Lead = struct {
    len: u8,
    low: u8 = constants.continuation_min,
    high: u8 = constants.continuation_max,
};

/// `Lead` for each octet, built from RFC 3629 §4's rules at compile time.
const leads: [octet_count]Lead = table: {
    var table: [octet_count]Lead = undefined;
    for (&table, 0..) |*entry, octet| entry.* = lead_of(@intCast(octet));
    break :table table;
};

/// The values an octet takes.
const octet_count = 1 << @bitSizeOf(u8);

/// The octets of a character that a first octet from `lead_2_min` and from `lead_3_min` starts
/// (RFC 3629 §3).
const two_octets = 2;
const three_octets = 3;

fn lead_of(octet: u8) Lead {
    if (octet < constants.non_ascii_min) return .{ .len = 1 };
    // RFC 3629 §4: no character starts with a continuation octet, C0, C1, or F5 up.
    if (octet < constants.lead_2_min or octet >= constants.invalid_min) return .{ .len = 0 };
    if (octet < constants.lead_3_min) return .{ .len = two_octets };
    if (octet < constants.lead_4_min) return switch (octet) {
        // RFC 3629 §4: E0 takes A0 to BF, and ED takes 80 to 9F.
        constants.lead_3_overlong => .{ .len = three_octets, .low = constants.lead_3_overlong_second_min },
        constants.lead_3_surrogate => .{ .len = three_octets, .high = constants.lead_3_surrogate_second_max },
        else => .{ .len = three_octets },
    };
    return switch (octet) {
        // RFC 3629 §4: F0 takes 90 to BF, and F4 takes 80 to 8F.
        constants.lead_4_overlong => .{ .len = constants.utf8_len_max, .low = constants.lead_4_overlong_second_min },
        constants.lead_4_largest => .{ .len = constants.utf8_len_max, .high = constants.lead_4_largest_second_max },
        else => .{ .len = constants.utf8_len_max },
    };
}

/// The two high bits of an octet, which mark a continuation octet when they are `10` (RFC 3629 §3).
const lead_mask: u8 = ~constants.continuation_mask;

// Tests.

const testing = std.testing;
const fuzz_input = @import("fuzz_input");
const Validator = @import("validator.zig").Validator;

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
    try testing.expect(valid_short(fuzz_input.repeat("a", constants.short_len_max - 1)));
    try testing.expect(!valid_short("\x80" ++ fuzz_input.repeat("a", 20)));
    try testing.expect(!valid_short(fuzz_input.repeat("a", 20) ++ "\x80"));
    try testing.expect(!valid_short(fuzz_input.repeat("a", 11) ++ "\xff" ++ fuzz_input.repeat("a", 11)));
    try testing.expect(!valid_short("abc\xc3"));
    try testing.expect(valid_short("abc\xc3\xa9"));
}

/// The characters of a slice that is UTF-8: its octets that are no continuation octet.
fn first_octets_scalar(octets: []const u8) usize {
    var count: usize = 0;
    for (octets) |octet| count += @intFromBool(octet & lead_mask != constants.continuation_min);
    return count;
}

fn expect_judged(octets: []const u8) !void {
    const valid = valid_scalar(octets);
    try testing.expectEqual(valid, valid_short(octets));
    try testing.expectEqual(if (valid) first_octets_scalar(octets) else null, count_short(octets));
}

/// The octets after a placed sequence: a whole character's room, so a character the sequence
/// starts is judged on its own octets and the letters after them.
const room_after = constants.utf8_len_max;

test "valid_short and count_short judge three edge octets at every place as the machine does" {
    const sequence_len = 3;
    var buffer: [sequence_len + room_after]u8 = undefined;
    for (0..room_after + 1) |offset| for (edge_octets) |first| for (edge_octets) |second| for (edge_octets) |third| {
        @memset(&buffer, 'a');
        buffer[offset..][0..sequence_len].* = .{ first, second, third };
        try expect_judged(buffer[0 .. offset + sequence_len]);
        try expect_judged(&buffer);
    };
}

test "valid_short and count_short judge four edge octets as the machine does" {
    for (edge_octets) |first| for (edge_octets) |second| for (edge_octets) |third| for (edge_octets) |fourth| {
        const octets = [_]u8{ first, second, third, fourth };
        try expect_judged(&octets);
        try expect_judged(&(octets ++ [_]u8{'a'}));
    };
}

test "count_short counts ASCII by its length, and other text a character at a time" {
    try testing.expectEqual(0, count_short(""));
    try testing.expectEqual(3, count_short("abc"));
    try testing.expectEqual(16, count_short("donn\xc3\xa9es, \xc3\xbcn\xc3\xafcode"));
    try testing.expectEqual(8, count_short("\xe6\x97\xa5\xe6\x9c\xac\xe8\xaa\x9e\xe3\x81\xae\xe3\x83\x86\xe3\x82\xad\xe3\x82\xb9\xe3\x83\x88"));
    try testing.expectEqual(null, count_short("caf\xc3"));
}
