//! CRC-32C by chains of CRC32C instructions, for each variant object that has them: aarch64's
//! CRC32CX and CRC32CB, and SSE4.2's CRC32Q and CRC32B. Each object supplies the two
//! instructions, and this file holds the rest (decision 96).
//!
//! A word instruction advances the register over 8 bytes, and it waits for the instruction before
//! it. So a block splits into `crc32c_streams` regions of one length, and each region takes a
//! chain of its own, which the core runs at once. The first chain starts from the register, and
//! each other chain from 0. The registers then combine as shift(shift(a) ^ b) ^ c, where a, b and
//! c are the registers of the three chains, and shift(r) is the register r becomes over one
//! region of zero bytes. A CRC register is linear over GF(2), so the result is exact.
//!
//! shift(r) is r·x^(8n) mod P for a region of n bytes. It takes one lookup for each byte of r, in
//! comptime tables that this file derives from the polynomial. Nothing is copied from another
//! implementation (decision 9). The tests run this file with the table path in place of the
//! instructions, so they hold it on any CPU.

const std = @import("std");
const constants = @import("../constants.zig");

/// The bytes one word instruction takes.
const word_len = @sizeOf(u64);

/// The number of values a byte takes, and so the entries of each shift table.
const byte_values = std.math.maxInt(u8) + 1;

/// The bytes of a register, and so the number of shift tables.
const register_len = @sizeOf(u32);

/// x^0 in the reflected order, where bit 31 is the coefficient of x^0 and bit 0 that of x^31.
const x_power_0: u32 = 0x8000_0000;

/// The comptime branches that the shift tables of one object take: four tables of 256 products
/// for each of two region lengths, 32 bits a product, with space to spare.
const shift_tables_quota = 1_000_000;

/// The chains over `Instructions`, which has `word(register: u32, word: u64) u32`, the register
/// after 8 bytes read least significant first, and `byte(register: u32, byte: u8) u32`.
pub fn Chains(comptime Instructions: type) type {
    return struct {
        const Long = Block(Instructions, constants.crc32c_long_stream_len);
        const Short = Block(Instructions, constants.crc32c_short_stream_len);

        /// The register after the bytes, from `register`: long blocks, short blocks, and then one
        /// chain for the rest. An input shorter than a short block goes straight to one chain,
        /// before the blocks load the addresses of their shift tables.
        pub fn update_register(register: u32, bytes: []const u8) u32 {
            if (bytes.len < Short.block_len) return one_chain(Instructions, register, bytes);
            var value = register;
            var position: usize = 0;
            while (bytes.len - position >= Long.block_len) : (position += Long.block_len) {
                value = Long.update(value, bytes[position..][0..Long.block_len]);
            }
            while (bytes.len - position >= Short.block_len) : (position += Short.block_len) {
                value = Short.update(value, bytes[position..][0..Short.block_len]);
            }
            return one_chain(Instructions, value, bytes[position..]);
        }
    };
}

/// The register after the bytes, from `register`, by one chain: a word instruction for each 8
/// bytes, and a byte instruction for each byte of the tail.
pub fn one_chain(comptime Instructions: type, register: u32, bytes: []const u8) u32 {
    var value = register;
    var position: usize = 0;
    while (bytes.len - position >= word_len) : (position += word_len) {
        value = Instructions.word(value, std.mem.readInt(u64, bytes[position..][0..word_len], .little));
    }
    for (bytes[position..]) |byte| value = Instructions.byte(value, byte);
    return value;
}

/// One block of `crc32c_streams` regions of `stream_len` bytes each.
fn Block(comptime Instructions: type, comptime stream_len: usize) type {
    return struct {
        const block_len = constants.crc32c_streams * stream_len;
        const RegionShift = Shift(stream_len);

        comptime {
            std.debug.assert(stream_len % word_len == 0);
        }

        /// The register after the block, from `register`.
        inline fn update(register: u32, block: *const [block_len]u8) u32 {
            var streams: [constants.crc32c_streams]u32 = @splat(0);
            streams[0] = register;
            for (0..stream_len / word_len) |step| {
                inline for (&streams, 0..) |*stream, index| {
                    const at = index * stream_len + step * word_len;
                    stream.* = Instructions.word(stream.*, std.mem.readInt(u64, block[at..][0..word_len], .little));
                }
            }
            var result = streams[0];
            inline for (streams[1..]) |stream| result = RegionShift.shift(result) ^ stream;
            return result;
        }
    };
}

/// The register a register becomes over `len` zero bytes: its product with x^(8·len) mod P.
pub fn Shift(comptime len: usize) type {
    return struct {
        /// `tables[k][b]` is the shift of the register whose byte k is b and whose other bytes
        /// are 0. A shift is linear, so the shift of a register is the XOR of its bytes' entries.
        pub const tables: [register_len][byte_values]u32 = build_shift_tables(x_power(len * @bitSizeOf(u8)));

        pub fn shift(register: u32) u32 {
            var result: u32 = 0;
            inline for (0..register_len) |k| {
                result ^= tables[k][@as(u8, @truncate(register >> (k * @bitSizeOf(u8))))];
            }
            return result;
        }
    };
}

fn build_shift_tables(comptime factor: u32) [register_len][byte_values]u32 {
    @setEvalBranchQuota(shift_tables_quota);
    var tables: [register_len][byte_values]u32 = undefined;
    for (0..register_len) |k| {
        for (0..byte_values) |byte| {
            tables[k][byte] = multiply(@as(u32, @intCast(byte)) << @intCast(k * @bitSizeOf(u8)), factor);
        }
    }
    return tables;
}

/// The product of `a` and `b` modulo Castagnoli's polynomial, each in the reflected order.
pub fn multiply(a: u32, b: u32) u32 {
    var product: u32 = 0;
    // b·x^i mod P, for the coefficient of x^i in `a`.
    var factor = b;
    for (0..@bitSizeOf(u32)) |i| {
        if (a & (x_power_0 >> @intCast(i)) != 0) product ^= factor;
        factor = times_x(factor);
    }
    return product;
}

/// `value`·x mod P, in the reflected order: the coefficient of x^31 moves past bit 0, and x^32
/// reduces to the polynomial without its x^32 term.
fn times_x(value: u32) u32 {
    return if (value & 1 != 0) (value >> 1) ^ constants.crc32c_polynomial_reflected else value >> 1;
}

/// x^n mod P, in the reflected order, by squares of x: each bit of n multiplies by x^(2^i).
pub fn x_power(n: u64) u32 {
    var result: u32 = x_power_0;
    var square: u32 = x_power_0 >> 1;
    var rest = n;
    for (0..@bitSizeOf(u64)) |_| {
        if (rest == 0) break;
        if (rest & 1 != 0) result = multiply(result, square);
        square = multiply(square, square);
        rest >>= 1;
    }
    return result;
}
