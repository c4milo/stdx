//! Which memory a call may write while it reads its inputs. chapulin checks no overlap, and a cipher
//! that writes over bytes it has not read yet gives a valid tag over other bytes than the message's.
const std = @import("std");

/// What `codec`'s `status.overlap` says, which this module does not import (decision 87).
pub fn overlaps(one: []const u8, other: []const u8) bool {
    if (one.len == 0 or other.len == 0) return false;
    const one_start = @intFromPtr(one.ptr);
    const other_start = @intFromPtr(other.ptr);
    return one_start < other_start + other.len and other_start < one_start + one.len;
}

/// Asserts that no output shares a byte with another output or with an input.
pub fn assert_apart(outputs: []const []const u8, inputs: []const []const u8) void {
    for (outputs, 1..) |output, next| {
        for (outputs[next..]) |other| std.debug.assert(!overlaps(output, other));
        for (inputs) |input| std.debug.assert(!overlaps(output, input));
    }
}

/// Whether a cipher can write `output` from `input`: they start at the same byte, or share none.
pub fn is_in_place_or_apart(output: []const u8, input: []const u8) bool {
    return output.ptr == input.ptr or !overlaps(output, input);
}

test "two slices overlap when they share a byte, and not when they touch" {
    const bytes: [6]u8 = @splat(0);
    try std.testing.expect(overlaps(bytes[0..4], bytes[3..6]) and overlaps(bytes[3..6], bytes[0..4]));
    try std.testing.expect(overlaps(&bytes, bytes[2..3]) and overlaps(bytes[2..3], &bytes));
    try std.testing.expect(!overlaps(bytes[0..3], bytes[3..6]) and !overlaps(bytes[3..6], bytes[0..3]));
    try std.testing.expect(!overlaps(bytes[2..2], &bytes));
}

test "a cipher writes over its input from the first byte alone" {
    const bytes: [6]u8 = @splat(0);
    try std.testing.expect(is_in_place_or_apart(bytes[0..4], bytes[0..4]));
    try std.testing.expect(is_in_place_or_apart(bytes[0..3], bytes[3..6]));
    try std.testing.expect(!is_in_place_or_apart(bytes[1..5], bytes[0..4]));
    try std.testing.expect(!is_in_place_or_apart(bytes[0..4], bytes[1..5]));
}
