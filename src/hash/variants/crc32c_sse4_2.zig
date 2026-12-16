//! CRC-32C on x86-64: the variant object of decision 21 that holds SSE4.2, called only when
//! `Features` has `sse4_2` (decision 96).
//!
//! SSE4.2's CRC32 instruction uses Castagnoli's polynomial, in the reflected order of RFC 9260
//! Appendix A, so each advances the register as crc32_table.crc32c.update_register does, 8 bytes
//! or one at a time. crc32c_chains.zig runs three chains of them at once.

const crc32c_chains = @import("crc32c_chains.zig");

const Instructions = struct {
    /// CRC32Q writes a 64-bit register, whose upper 32 bits it sets to 0.
    pub fn word(register: u32, value: u64) u32 {
        return @truncate(asm ("crc32q %[value], %[out]"
            : [out] "=r" (-> u64),
            : [value] "r" (value),
              [register] "0" (@as(u64, register)),
        ));
    }

    pub fn byte(register: u32, value: u8) u32 {
        return asm ("crc32b %[value], %[out]"
            : [out] "=r" (-> u32),
            : [value] "r" (value),
              [register] "0" (register),
        );
    }
};

/// The CRC-32C register after `len` bytes from `register`, by the CRC32 instruction.
export fn stdx_checksum_crc32c_sse4_2(register: u32, bytes_pointer: [*]const u8, len: usize) callconv(.c) u32 {
    return crc32c_chains.Chains(Instructions).update_register(register, bytes_pointer[0..len]);
}
