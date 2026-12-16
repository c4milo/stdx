//! The table paths of CRC-32 and CRC-32C: RFC 1952 §8's table, extended to eight tables so each
//! step takes eight bytes. RFC 9260 Appendix A builds CRC-32C's first table by the same steps, from
//! Castagnoli's polynomial. Each table path is the path every target has, the oracle every faster
//! path of its CRC is tested against, and the tail of each faster CRC-32 path.
//!
//! The functions here work on the CRC register: the value RFC 1952 §8's update_crc keeps in `c`,
//! between its entry and exit conditioning.

const std = @import("std");
const constants = @import("constants.zig");

/// The number of values a byte takes, and so the entries of each table.
const byte_values = std.math.maxInt(u8) + 1;

/// The comptime branches building the tables takes: eight tables of 256 entries, eight bits each.
const table_build_quota = 100_000;

/// The table path of CRC-32, gzip's check (RFC 1952 §8).
pub const crc32 = Table(constants.crc32_polynomial_reflected);

/// The table path of CRC-32C (RFC 9260 Appendix A, decision 96).
pub const crc32c = Table(constants.crc32c_polynomial_reflected);

/// The slice-by-8 path of the reflected CRC of `polynomial_reflected`.
pub fn Table(comptime polynomial_reflected: u32) type {
    return struct {
        /// `tables[0]` is RFC 1952 §8's crc_table for the polynomial. `tables[k][n]` is the
        /// register after the byte `n` followed by `k` zero bytes, so eight lookups advance the
        /// register by eight bytes at once.
        pub const tables: [constants.crc32_slice_len][byte_values]u32 = build_tables(polynomial_reflected);

        /// The register after the bytes, from `register`.
        pub fn update_register(register: u32, bytes: []const u8) u32 {
            var value = register;
            var rest = bytes;
            while (rest.len >= constants.crc32_slice_len) : (rest = rest[constants.crc32_slice_len..]) {
                const word = std.mem.readInt(u64, rest[0..constants.crc32_slice_len], .little) ^ value;
                var next: u32 = 0;
                // Byte k of the word, counted from the first, has 7 - k bytes after it in the
                // step, so it takes tables[7 - k].
                inline for (0..constants.crc32_slice_len) |k| {
                    const byte: u8 = @truncate(word >> (k * @bitSizeOf(u8)));
                    next ^= tables[constants.crc32_slice_len - 1 - k][byte];
                }
                value = next;
            }
            // RFC 1952 §8, update_crc, one byte at a time for the rest.
            for (rest) |byte| value = step(tables[0], value ^ byte);
            return value;
        }
    };
}

fn build_tables(comptime polynomial_reflected: u32) [constants.crc32_slice_len][byte_values]u32 {
    @setEvalBranchQuota(table_build_quota);
    var result: [constants.crc32_slice_len][byte_values]u32 = undefined;
    for (0..byte_values) |byte| {
        // RFC 1952 §8, make_crc_table; RFC 9260 Appendix A's build_crc_table gives the same
        // entries, as it reflects the byte in and the entry out.
        var register: u32 = @intCast(byte);
        for (0..@bitSizeOf(u8)) |_| {
            register = if (register & 1 != 0) polynomial_reflected ^ (register >> 1) else register >> 1;
        }
        result[0][byte] = register;
    }
    for (1..constants.crc32_slice_len) |slice| {
        for (0..byte_values) |byte| result[slice][byte] = step(result[0], result[slice - 1][byte]);
    }
    return result;
}

/// The register after one zero byte, from `register`, by RFC 1952 §8's update_crc.
fn step(table: [byte_values]u32, register: u32) u32 {
    return table[@as(u8, @truncate(register))] ^ (register >> @bitSizeOf(u8));
}
