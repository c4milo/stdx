//! CRC-32C on aarch64: the variant object of decision 21 that holds the CRC and PMULL extensions,
//! called only when `Features` has `crc32` (decision 96).
//!
//! Arm's CRC32C instructions use Castagnoli's polynomial, in the reflected order of RFC 9260
//! Appendix A, so each advances the register as crc32_table.crc32c.update_register does, 8 bytes
//! or one at a time. crc32c_chains.zig runs three chains of them at once.

const crc32c_chains = @import("crc32c_chains.zig");

const Instructions = struct {
    pub fn word(register: u32, value: u64) u32 {
        return asm ("crc32cx %[out:w], %[register:w], %[value:x]"
            : [out] "=r" (-> u32),
            : [register] "r" (register),
              [value] "r" (value),
        );
    }

    pub fn byte(register: u32, value: u8) u32 {
        return asm ("crc32cb %[out:w], %[register:w], %[value:w]"
            : [out] "=r" (-> u32),
            : [register] "r" (register),
              [value] "r" (@as(u32, value)),
        );
    }
};

/// The CRC-32C register after `len` bytes from `register`, by the CRC32C instructions.
export fn stdx_checksum_crc32c_armv8(register: u32, bytes_pointer: [*]const u8, len: usize) callconv(.c) u32 {
    return crc32c_chains.Chains(Instructions).update_register(register, bytes_pointer[0..len]);
}
