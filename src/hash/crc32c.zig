//! CRC-32C, the CRC of iSCSI's digests (RFC 7143 §13.1) and of SCTP's checksum (RFC 9260
//! Appendix A), by the path the caller's features allow (decisions 21 and 96).
//!
//! `update` is the update of CRC-32's `update`, for Castagnoli's polynomial: it takes the CRC-32C
//! of the bytes before, 0 before the first, and gives the CRC-32C with the new bytes added.
//! `Crc32c` is the state of a CRC-32C fed in pieces, in the shape of std's
//! `std.hash.crc.@"CRC-32/ISCSI"`, with a path. Every path gives the same value; the table path is the
//! oracle the others are tested against (decision 21).

const std = @import("std");
const builtin = @import("builtin");
const assert = std.debug.assert;
const constants = @import("constants.zig");
const crc32_table = @import("crc32_table.zig");
const Features = @import("features.zig").Features;

pub const Crc32cPath = enum {
    /// Slice-by-8 tables, on every target.
    table,
    /// Arm's CRC32C instructions, three chains at once, from the aarch64 variant object.
    armv8,
    /// SSE4.2's CRC32 instruction, three chains at once, from the x86-64 SSE4.2 variant object.
    sse4_2,

    /// The fastest path a CPU with `features` runs in this build.
    pub fn fastest(features: Features) Crc32cPath {
        for ([_]Crc32cPath{ .sse4_2, .armv8 }) |path| {
            if (path.runs_on(features)) return path;
        }
        return .table;
    }

    /// True when a CPU with `features` runs the path in this build.
    pub fn runs_on(path: Crc32cPath, features: Features) bool {
        return path.built() and switch (path) {
            .table => true,
            .armv8 => features.crc32,
            .sse4_2 => features.sse4_2,
        };
    }

    /// True when this build holds the path's code. Only an x86-64 build links the SSE4.2 object,
    /// and only an aarch64 build the CRC32 and PMULL one.
    pub fn built(path: Crc32cPath) bool {
        return switch (path) {
            .table => true,
            .armv8 => builtin.target.cpu.arch == .aarch64,
            .sse4_2 => builtin.target.cpu.arch == .x86_64,
        };
    }
};

// The kernels of the variant objects, which build/variants.zig links into this module. Each is
// referenced only on the architecture that links it.
extern fn stdx_checksum_crc32c_armv8(register: u32, bytes: [*]const u8, len: usize) callconv(.c) u32;
extern fn stdx_checksum_crc32c_sse4_2(register: u32, bytes: [*]const u8, len: usize) callconv(.c) u32;

/// The CRC-32C after the bytes, from `crc`, by `path`. The caller has checked that the CPU has the
/// path's instructions, through `Crc32cPath.fastest` or `runs_on`.
pub fn update(path: Crc32cPath, crc: u32, bytes: []const u8) u32 {
    // RFC 7143 §13.1: the first 32 bits and the remainder are complemented, so the register is the
    // one's complement of the CRC on entry and on exit.
    return update_register(path, crc ^ constants.crc32c_conditioning, bytes) ^ constants.crc32c_conditioning;
}

/// The register after the bytes, from `register`, by `path`.
fn update_register(path: Crc32cPath, register: u32, bytes: []const u8) u32 {
    assert(path.built());
    return switch (path) {
        .table => crc32_table.crc32c.update_register(register, bytes),
        .armv8 => armv8(register, bytes),
        .sse4_2 => sse4_2(register, bytes),
    };
}

fn armv8(register: u32, bytes: []const u8) u32 {
    if (builtin.target.cpu.arch != .aarch64) unreachable;
    return stdx_checksum_crc32c_armv8(register, bytes.ptr, bytes.len);
}

fn sse4_2(register: u32, bytes: []const u8) u32 {
    if (builtin.target.cpu.arch != .x86_64) unreachable;
    return stdx_checksum_crc32c_sse4_2(register, bytes.ptr, bytes.len);
}

/// The state of a CRC-32C fed in pieces: `init` with a path, `update` with each piece, and `final`
/// for the CRC-32C of every byte given since `init`.
pub const Crc32c = struct {
    /// The CRC register: the one's complement of the CRC-32C of the bytes so far.
    register: u32,
    /// The path each `update` takes. The caller has checked that the CPU has its instructions.
    path: Crc32cPath,

    /// Starts a CRC-32C, whose pieces take `path`. RFC 9260 Appendix A starts the register at all
    /// ones.
    pub fn init(path: Crc32cPath) Crc32c {
        assert(path.built());
        return .{ .register = constants.crc32c_conditioning, .path = path };
    }

    /// Adds `bytes` to the CRC-32C.
    pub fn update(self: *Crc32c, bytes: []const u8) void {
        self.register = update_register(self.path, self.register, bytes);
    }

    /// The CRC-32C of every byte given since `init`. It leaves the state as it was, so more bytes
    /// may follow.
    pub fn final(self: Crc32c) u32 {
        return self.register ^ constants.crc32c_conditioning;
    }
};

test {
    _ = @import("crc32c_test.zig");
}
