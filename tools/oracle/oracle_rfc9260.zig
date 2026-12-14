//! The sample code of RFC 9260 Appendix A, CRC-32C, as Zig calls over `tools/oracle/rfc_samples.c`.
//! tools/oracle/oracle.zig exports these.

const std = @import("std");

extern fn oracle_rfc9260_generate_crc32c(buffer: [*]const u8, len: usize) u32;
extern fn oracle_rfc9260_crc_c(index: c_int) u32;
extern fn oracle_rfc9260_build_crc_table(index: c_int) u32;

/// RFC 9260 Appendix A's generate_crc32c, the RFC's own code: the CRC-32C of `input`, from the
/// start. The RFC's function swaps the checksum's bytes for htonl, so this swaps them back. The
/// result is then the value of `stdx.hash.crc32c`. The RFC's length is an `unsigned int`.
pub fn rfc9260_crc32c(input: []const u8) u32 {
    std.debug.assert(input.len <= std.math.maxInt(c_uint));
    return @byteSwap(oracle_rfc9260_generate_crc32c(input.ptr, input.len));
}

/// Entry `index` of the table `crc_c` that RFC 9260 Appendix A prints.
pub fn rfc9260_crc_c(index: u8) u32 {
    return oracle_rfc9260_crc_c(index);
}

/// Entry `index` as RFC 9260 Appendix A's build_crc_table computes it.
pub fn rfc9260_build_crc_table(index: u8) u32 {
    return oracle_rfc9260_build_crc_table(index);
}

const testing = std.testing;

test "RFC 9260's sample code gives CRC-32C's check value, and its table is the table it builds" {
    // The check value of CRC-32C, the CRC of "123456789", and the CRC of no bytes.
    try testing.expectEqual(0xe3069283, rfc9260_crc32c("123456789"));
    try testing.expectEqual(0, rfc9260_crc32c(""));
    // RFC 7143 Appendix A.4: 32 bytes of zeros give the CRC bytes aa 36 91 8a, least significant
    // byte first.
    try testing.expectEqual(0x8a9136aa, rfc9260_crc32c(&(@as([32]u8, @splat(0)))));
    for (0..256) |index| {
        const entry: u8 = @intCast(index);
        try testing.expectEqual(rfc9260_build_crc_table(entry), rfc9260_crc_c(entry));
    }
    try testing.expectEqual(0x82f63b78, rfc9260_crc_c(128));
}
