//! The instructions the checksum paths use, which the caller reads from its `platform.CpuFeatures`
//! and passes in: the checksum module imports nothing (design §3), so it names the fields it
//! reads rather than import the type. Decision 21 has the rest.

const std = @import("std");
const builtin = @import("builtin");

/// The fields of `platform.CpuFeatures` the checksum paths read, spelled the same.
pub const Features = struct {
    /// x86-64: PCLMULQDQ, with SSE4.1.
    pclmul: bool = false,
    /// x86-64: SSE4.2, whose CRC32 instruction takes CRC-32C's polynomial (decision 96).
    sse4_2: bool = false,
    /// x86-64: AVX2, with the operating system saving the YMM registers.
    avx2: bool = false,
    /// x86-64: VPCLMULQDQ, carry-less multiplication of every lane of a YMM register.
    vpclmul: bool = false,
    /// x86-64: AVX-512 F, BW, DQ and VL, with the operating system saving the ZMM registers.
    avx512: bool = false,
    /// x86-64: AVX512_VNNI's VPDPBUSD.
    vnni: bool = false,
    /// x86-64: VPMULLQ as fast as a scalar multiply, on an AMD CPU with AVX-512. It chooses the
    /// XXH64 path rather than naming an instruction.
    vpmullq_fast: bool = false,
    /// aarch64: the CRC32 instructions, gzip's CRC32X and CRC-32C's CRC32CX among them.
    crc32: bool = false,
    /// aarch64: PMULL, polynomial multiplication of 64-bit lanes.
    pmull: bool = false,
    /// aarch64: UDOT, dot products of octets.
    dotprod: bool = false,
    /// aarch64: MADD's addend waits for its multiply, on Apple's cores. It chooses the XXH64 path
    /// rather than naming an instruction.
    madd_addend_slow: bool = false,

    /// The instructions the build target guarantees, which a test may run without detection.
    pub fn target() Features {
        return comptime from_target(builtin.target.cpu);
    }

    /// The instructions that `cpu`, a target's CPU, guarantees.
    fn from_target(cpu: std.Target.Cpu) Features {
        return switch (cpu.arch) {
            .x86_64 => .{
                .pclmul = std.Target.x86.featureSetHasAll(cpu.features, .{ .pclmul, .sse4_1 }),
                .sse4_2 = std.Target.x86.featureSetHas(cpu.features, .sse4_2),
                .avx2 = std.Target.x86.featureSetHas(cpu.features, .avx2),
                .vpclmul = std.Target.x86.featureSetHas(cpu.features, .vpclmulqdq),
                .avx512 = std.Target.x86.featureSetHasAll(cpu.features, .{ .avx512f, .avx512bw, .avx512dq, .avx512vl }),
                .vpmullq_fast = std.Target.x86.featureSetHasAll(cpu.features, .{ .avx512f, .avx512bw, .avx512dq, .avx512vl }) and
                    std.mem.startsWith(u8, cpu.model.name, "znver"),
                .vnni = std.Target.x86.featureSetHas(cpu.features, .avx512vnni),
            },
            .aarch64 => .{
                .crc32 = std.Target.aarch64.featureSetHas(cpu.features, .crc),
                .pmull = std.Target.aarch64.featureSetHas(cpu.features, .aes),
                .dotprod = std.Target.aarch64.featureSetHas(cpu.features, .dotprod),
            },
            else => .{},
        };
    }

    /// These fields of `features`: a `platform.CpuFeatures`, or any struct with the same names.
    pub fn from(features: anytype) Features {
        var result: Features = .{};
        inline for (@typeInfo(Features).@"struct".field_names) |field_name| {
            @field(result, field_name) = @field(features, field_name);
        }
        return result;
    }
};

test "the target's SSE4.2 counts alone, and not SSE4.1's" {
    var cpu = std.Target.x86.cpu.x86_64.toCpu(.x86_64);
    cpu.features.addFeature(@backingInt(std.Target.x86.Feature.sse4_1));
    try std.testing.expect(!Features.from_target(cpu).sse4_2);
    cpu.features.addFeature(@backingInt(std.Target.x86.Feature.sse4_2));
    try std.testing.expect(Features.from_target(cpu).sse4_2);
    try std.testing.expect(!Features.from_target(std.Target.aarch64.cpu.apple_m1.toCpu(.aarch64)).sse4_2);
}

test "from copies every field it names, and nothing else" {
    const Wider = struct {
        pclmul: bool = true,
        sse4_2: bool = true,
        avx2: bool = false,
        vpclmul: bool = true,
        avx512: bool = false,
        vnni: bool = true,
        vpmullq_fast: bool = false,
        crc32: bool = false,
        pmull: bool = true,
        dotprod: bool = false,
        madd_addend_slow: bool = true,
        other: bool = true,
    };
    const features = Features.from(Wider{});
    try std.testing.expectEqual(Features{ .pclmul = true, .sse4_2 = true, .vpclmul = true, .vnni = true, .pmull = true, .madd_addend_slow = true }, features);
    const flipped = Features.from(Wider{ .pclmul = false, .sse4_2 = false, .avx2 = true, .vpclmul = false, .avx512 = true, .vnni = false, .crc32 = true, .pmull = false, .dotprod = true, .madd_addend_slow = false });
    try std.testing.expectEqual(Features{ .avx2 = true, .avx512 = true, .crc32 = true, .dotprod = true }, flipped);
}
