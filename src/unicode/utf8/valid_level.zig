//! `is_valid`: the check over a whole buffer at the widest level a caller's features allow
//! (decisions 38 and 39). On x86-64, AVX2's 32 lanes and AVX-512's 64 run in the module's variant
//! objects (variants.zig), which take decision 37's lookup, VPSHUFB, that the module's own x86-64
//! target lacks. Everywhere else, and without AVX2, the module's own 16 lanes run (valid.zig).

const std = @import("std");
const builtin = @import("builtin");
const platform = @import("platform");
const constants = @import("constants.zig");
const valid = @import("valid.zig").valid;
const valid_short = @import("valid_short.zig").valid_short;

/// Whether this target has the wider levels' kernels: x86-64 alone builds their objects.
const has_kernels = builtin.cpu.arch == .x86_64;

/// The widest copy of the check a caller's features allow. A CPU with AVX-512 takes its 64 lanes:
/// json's loops keep AVX2's 32 on such a CPU, but the check alone over a buffer ran faster at 64
/// (decision 39).
pub const Level = enum(u8) {
    /// SSE2's and NEON's 16 lanes: the module's own target.
    target,
    /// x86-64 with AVX2 and no AVX-512: 32 lanes.
    avx2,
    /// x86-64 with AVX-512: 64 lanes.
    avx512,

    pub fn of(features: platform.CpuFeatures) Level {
        if (!has_kernels) return .target;
        if (features.avx512) return .avx512;
        if (features.avx2) return .avx2;
        return .target;
    }
};

extern fn stdx_utf8_is_valid_x86_64_avx2(octets: [*]const u8, len: usize) callconv(.c) bool;
extern fn stdx_utf8_is_valid_x86_64_avx512(octets: [*]const u8, len: usize) callconv(.c) bool;

/// `valid` at `level`: the variant objects' copies at 32 and 64 lanes on x86-64, and the module's
/// own copy at 16 everywhere else.
pub fn valid_at(level: Level, octets: []const u8) bool {
    if (comptime !has_kernels) return valid(octets);
    return switch (level) {
        .target => valid(octets),
        .avx2 => stdx_utf8_is_valid_x86_64_avx2(octets.ptr, octets.len),
        .avx512 => stdx_utf8_is_valid_x86_64_avx512(octets.ptr, octets.len),
    };
}

/// Whether `octets` is UTF-8 whole (RFC 3629 §4): a slice shorter than `short_len_max` by its words
/// and then a character at a time, and a longer one at the widest level `features` allow. Inline,
/// so the test of the length compiles into the caller, and a caller that holds its features behind
/// a pointer copies none of them for a short slice (design §8 step 38).
extern fn stdx_utf8_is_valid_before_x86_64_avx2(octets: [*]const u8, len: usize) callconv(.c) bool;
extern fn stdx_utf8_is_valid_before_x86_64_avx512(octets: [*]const u8, len: usize) callconv(.c) bool;
const valid_before = @import("valid_before.zig").valid;

/// The A/B probe: `is_valid` through main's copy of the check.
pub fn is_valid_before(octets: []const u8, features: platform.CpuFeatures) bool {
    if (octets.len < constants.short_len_max) return valid_short(octets);
    if (comptime !has_kernels) return valid_before(octets);
    return switch (Level.of(features)) {
        .target => valid_before(octets),
        .avx2 => stdx_utf8_is_valid_before_x86_64_avx2(octets.ptr, octets.len),
        .avx512 => stdx_utf8_is_valid_before_x86_64_avx512(octets.ptr, octets.len),
    };
}

pub inline fn is_valid(octets: []const u8, features: platform.CpuFeatures) bool {
    if (octets.len < constants.short_len_max) return valid_short(octets);
    return valid_at(Level.of(features), octets);
}

// Tests. valid_test.zig requires every level this CPU runs to judge as `Validator` does; this one
// pins which level the features pick.

const testing = std.testing;

test "Level.of picks the widest level the features name, and on x86-64 alone" {
    try testing.expectEqual(Level.target, Level.of(.none()));
    try testing.expectEqual(if (has_kernels) Level.avx2 else .target, Level.of(.{ .avx2 = true }));
    try testing.expectEqual(if (has_kernels) Level.avx512 else .target, Level.of(.{ .avx2 = true, .avx512 = true }));
}

test "is_valid takes UTF-8 and refuses a cut character, with no features and with this CPU's" {
    for ([_]platform.CpuFeatures{ .none(), .detect() }) |features| {
        try testing.expect(is_valid("", features));
        try testing.expect(is_valid("caf\xc3\xa9 " ** 40, features));
        try testing.expect(!is_valid("caf\xc3\xa9 " ** 40 ++ "\xc3", features));
        try testing.expect(!is_valid("\xed\xa0\x80", features));
    }
}
