//! Tests for the chains of CRC-32C's aarch64 and SSE4.2 paths, on any CPU: the table path stands in
//! for the two instructions, so the blocks, the shifts and the combine run here whatever the
//! target has. The paths' own tests, in crc32c_test.zig, run the instructions where the target has
//! them.

const std = @import("std");
const testing = std.testing;
const constants = @import("constants.zig");
const crc32_table = @import("crc32_table.zig");
const crc32c_chains = @import("variants/crc32c_chains.zig");

/// The two instructions, by the table path: a word read least significant first, and a byte.
const Software = struct {
    pub fn word(register: u32, value: u64) u32 {
        var bytes: [@sizeOf(u64)]u8 = undefined;
        std.mem.writeInt(u64, &bytes, value, .little);
        return crc32_table.crc32c.update_register(register, &bytes);
    }

    pub fn byte(register: u32, value: u8) u32 {
        return crc32_table.crc32c.update_register(register, &.{value});
    }
};

const Chains = crc32c_chains.Chains(Software);

const short_block_len = constants.crc32c_streams * constants.crc32c_short_stream_len;
const long_block_len = constants.crc32c_streams * constants.crc32c_long_stream_len;

/// What the sample holds: two long blocks, so the long loop repeats, three short blocks and two
/// words, so a tail of every length follows.
const long_blocks_sampled = 2;
const short_blocks_sampled = 3;
const words_sampled = 2;
const sample_len = long_blocks_sampled * long_block_len + short_blocks_sampled * short_block_len +
    words_sampled * @sizeOf(u64);

/// The sample's bytes: the high bits of each index times a constant of Knuth's multiplicative hash.
const sample_multiplier = 0x9e3779b1;
const sample_shift = 11;

fn sample() [sample_len]u8 {
    var bytes: [sample_len]u8 = undefined;
    for (&bytes, 0..) |*byte, index| byte.* = @truncate((index *% sample_multiplier) >> sample_shift);
    return bytes;
}

test "x^0 is the unit, and x^32 reduces to the polynomial" {
    try testing.expectEqual(0x8000_0000, crc32c_chains.x_power(0));
    try testing.expectEqual(0x4000_0000, crc32c_chains.x_power(1));
    try testing.expectEqual(1, crc32c_chains.x_power(31));
    try testing.expectEqual(constants.crc32c_polynomial_reflected, crc32c_chains.x_power(32));
    // x^a · x^b = x^(a+b), across the reduction.
    try testing.expectEqual(crc32c_chains.x_power(8256), crc32c_chains.multiply(crc32c_chains.x_power(8192), crc32c_chains.x_power(64)));
    try testing.expectEqual(0x1234_5678, crc32c_chains.multiply(0x1234_5678, crc32c_chains.x_power(0)));
}

test "a shift equals the table path over that many zero bytes" {
    const zeros: [constants.crc32c_long_stream_len]u8 = @splat(0);
    const registers = [_]u32{ 0, 1, 0x8000_0000, 0xffff_ffff, 0x1234_5678, 0xe306_9283 };
    for (registers) |register| {
        const short_zeros = zeros[0..constants.crc32c_short_stream_len];
        try testing.expectEqual(crc32_table.crc32c.update_register(register, short_zeros), crc32c_chains.Shift(constants.crc32c_short_stream_len).shift(register));
        try testing.expectEqual(crc32_table.crc32c.update_register(register, &zeros), crc32c_chains.Shift(constants.crc32c_long_stream_len).shift(register));
    }
}

test "the chains equal the table path at every length up to two long blocks and more" {
    const bytes = sample();
    for (0..bytes.len + 1) |len| {
        const register: u32 = @truncate(len *% 0x9e3779b9);
        try testing.expectEqual(crc32_table.crc32c.update_register(register, bytes[0..len]), Chains.update_register(register, bytes[0..len]));
    }
}

test "the chains equal the table path at every start, across the blocks" {
    const bytes = sample();
    for (1..@sizeOf(u64)) |start| {
        for ([_]usize{ short_block_len, long_block_len, long_block_len + 2 * short_block_len + 5 }) |len| {
            const piece = bytes[start..][0..len];
            try testing.expectEqual(crc32_table.crc32c.update_register(0xffff_ffff, piece), Chains.update_register(0xffff_ffff, piece));
        }
    }
}
