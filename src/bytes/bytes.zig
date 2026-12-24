//! bytes: two checks over bytes that a program reads or writes whole (decision 103): whether each byte
//! is zero, and whether a type's bytes in memory are all bytes of its fields.
//!
//! The module imports nothing and has no limit of its own, so it has no `constants.zig`.

const std = @import("std");

/// Whether each byte is zero. An empty slice has no other byte, so it passes. The time depends on the
/// content: the check ends at a byte that is not zero, so do not use it on a secret.
pub fn zeroed(bytes: []const u8) bool {
    return std.mem.allEqual(u8, bytes, 0);
}

/// Whether each byte of a `T` in memory belongs to a field, and each value has one form. Only then may
/// a program write a value's bytes, hash them or compare them. A byte of padding has no defined value.
/// A type that is no struct of integers, such as one with a float or a slice, does not pass.
pub fn no_padding(comptime T: type) bool {
    return std.meta.hasUniqueRepresentation(T);
}

const testing = std.testing;

test "zeroed holds for no byte and for zeros, at each length" {
    const zeros: [70]u8 = @splat(0);
    for (0..zeros.len + 1) |len| try testing.expect(zeroed(zeros[0..len]));
}

test "zeroed fails for one byte that is not zero, at each place" {
    for (0..70) |place| {
        var bytes: [70]u8 = @splat(0);
        bytes[place] = 1;
        try testing.expect(!zeroed(&bytes));
        try testing.expect(zeroed(bytes[0..place]));
    }
}

test "no_padding holds for a struct whose fields fill it, and for no other" {
    try testing.expect(no_padding(extern struct { a: u32, b: u8, c: [3]u8 }));
    try testing.expect(!no_padding(extern struct { a: u32, b: u8 }));
    try testing.expect(!no_padding(extern struct { a: u8, b: u32 }));
    try testing.expect(!no_padding(extern struct { a: f32 }));
    try testing.expect(!no_padding(struct { a: []const u8 }));
}
