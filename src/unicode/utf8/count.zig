//! `character_count`: the characters of a slice, its code points, when the slice is UTF-8 whole.
//! A slice shorter than `short_len_max` is checked and counted in one pass (valid_short.zig). A
//! longer one is checked with `is_valid` first. Each character then starts with one octet that is
//! no continuation octet (RFC 3629 §3), so the count is the count of those octets, 16 a step.

const std = @import("std");
const assert = std.debug.assert;
const platform = @import("platform");
const constants = @import("constants.zig");
const is_valid = @import("valid_level.zig").is_valid;
const count_short = @import("valid_short.zig").count_short;

const Block = @Vector(constants.vector_len, u8);

/// The two high bits of an octet, which mark a continuation octet when they are `10` (RFC 3629 §3).
const lead_mask: u8 = ~constants.continuation_mask;

/// The characters of `octets`, when it is UTF-8 whole (RFC 3629 §4), at the widest check `features`
/// allow; null when it is not. Inline, as `is_valid` is.
pub inline fn character_count(octets: []const u8, features: platform.CpuFeatures) ?usize {
    // A short slice is checked and counted in one pass, as `is_valid` checks it (valid_short.zig).
    if (octets.len < constants.short_len_max) return count_short(octets);
    if (!is_valid(octets, features)) return null;
    const count = first_octets(octets);
    assert(count <= octets.len);
    return count;
}

/// The octets of `octets` that are no continuation octet: a block of 16 at a time, then one at a
/// time.
fn first_octets(octets: []const u8) usize {
    var count: usize = 0;
    var index: usize = 0;
    for (0..octets.len / constants.vector_len) |_| {
        const block: Block = octets[index..][0..constants.vector_len].*;
        const first = (block & @as(Block, @splat(lead_mask))) != @as(Block, @splat(constants.continuation_min));
        count += @reduce(.Add, @select(u8, first, @as(Block, @splat(1)), @as(Block, @splat(0))));
        index += constants.vector_len;
    }
    for (octets[index..]) |octet| count += @intFromBool(octet & lead_mask != constants.continuation_min);
    return count;
}

// Tests.

const testing = std.testing;
const fuzz_input = @import("fuzz_input");
const character_len = @import("validator.zig").character_len;

/// The characters of a whole text, one `character_len` step each: the reference.
fn count_by_characters(octets: []const u8) usize {
    var count: usize = 0;
    var index: usize = 0;
    for (0..octets.len) |_| {
        if (index == octets.len) break;
        index += character_len(octets[index..]).?;
        count += 1;
    }
    return count;
}

test "character_count counts the code points of UTF-8, and refuses what is not UTF-8" {
    for ([_]platform.CpuFeatures{ .none(), .detect() }) |features| {
        try testing.expectEqual(0, character_count("", features));
        try testing.expectEqual(4, character_count("caf\xc3\xa9", features));
        try testing.expectEqual(1, character_count("\xf0\x9f\x98\x80", features));
        try testing.expectEqual(null, character_count("caf\xc3", features));
        try testing.expectEqual(null, character_count("\xed\xa0\x80", features));
        const text = fuzz_input.repeat("na\xc3\xafve \xe2\x82\xac \xf0\x9f\x98\x80 ", 9);
        try testing.expectEqual(count_by_characters(text), character_count(text, features));
        try testing.expectEqual(null, character_count(text ++ "\x80", features));
    }
}

test "character_count counts across every split of a block and its tail" {
    const text = fuzz_input.repeat("\xc3\xa9a\xe2\x82\xac\xf0\x9f\x98\x80", 8);
    var start: usize = 0;
    for (0..text.len) |_| {
        if (start == text.len) break;
        try testing.expectEqual(count_by_characters(text[start..]), character_count(text[start..], .none()));
        start += character_len(text[start..]).?;
    }
}
