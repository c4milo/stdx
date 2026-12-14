//! Tests of tools/platform_check.zig, in a file of their own to keep each file under 500 lines.
//! Each fixture is shaped as the host prints it.
const std = @import("std");
const platform = @import("platform");
const platform_check = @import("platform_check.zig");

const testing = std.testing;
const CpuFeatures = platform.CpuFeatures;
const Midr = platform.Midr;

const x86_64_cpuinfo = "processor\t: 0\n" ++
    "vendor_id\t: AuthenticAMD\n" ++
    "flags\t\t: fpu vme sse sse2 pni pclmulqdq ssse3 sse4_1 sse4_2 aes xsave avx avx2 bmi1 bmi2 adx vaes " ++
    "vpclmulqdq avx512f avx512dq avx512ifma avx512bw avx512vl avx512_vnni sha_ni\n" ++
    "vmx flags\t: vnmi preemption_timer sha512\n" ++
    "bugs\t\t: sysret_ss_attrs\n";

const aarch64_cpuinfo = "processor\t: 0\n" ++
    "BogoMIPS\t: 2000.00\n" ++
    "Features\t: fp asimd evtstrm aes pmull sha1 sha2 crc32 atomics asimddp dit uscat sveaes svepmull\n" ++
    "CPU implementer\t: 0x41\n";

test "the flags line of x86-64's cpuinfo gives each feature from its own words" {
    const zen4 = platform_check.from_cpuinfo(.x86_64, x86_64_cpuinfo, null).?;
    try testing.expectEqual(CpuFeatures{
        .ssse3 = true,
        .sse4_1 = true,
        .sse4_2 = true,
        .pclmul = true,
        .avx2 = true,
        .avx512 = true,
        .avx512_ifma = true,
        .vpclmul = true,
        .vnni = true,
        .bmi2 = true,
        .bmi1 = true,
        .adx = true,
        .vpmullq_fast = true,
        .aes = true,
        .sha256 = true,
        .vaes = true,
    }, zen4.features);
    // The words of `vmx flags` are no features, and the report covers every field.
    var every = CpuFeatures{};
    const info = @typeInfo(CpuFeatures).@"struct";
    inline for (info.field_names, info.field_types) |field_name, field_type| {
        if (field_type == bool) @field(every, field_name) = true;
    }
    try testing.expectEqual(every, zen4.covered);
    try testing.expect(zen4.midr_covered and zen4.features.midr == null);
    try testing.expectEqual(null, platform_check.from_cpuinfo(.x86_64, "vmx flags\t: aes pclmulqdq\n", null));
}

test "a field that needs more than one word is false where one is missing" {
    const at = struct {
        fn flags(comptime words: []const u8) CpuFeatures {
            return platform_check.from_cpuinfo(.x86_64, "vendor_id\t: GenuineIntel\nflags\t\t: fpu sse2 " ++ words ++ "\n", null).?.features;
        }
    };
    try testing.expect(at.flags("ssse3 sse4_1 sha_ni").sha256);
    try testing.expect(!at.flags("ssse3 sha_ni").sha256 and !at.flags("sse4_1 sha_ni").sha256);
    try testing.expect(!at.flags("pclmulqdq").pclmul and at.flags("pclmulqdq sse4_1").pclmul);
    try testing.expect(at.flags("sse4_1").sse4_1 and !at.flags("sse4_2").sse4_1);
    try testing.expect(at.flags("sse4_2").sse4_2 and !at.flags("sse4_1").sse4_2);
    try testing.expect(at.flags("avx2 vaes vpclmulqdq").vaes and !at.flags("avx2 vaes").vaes);
    try testing.expect(!at.flags("vaes vpclmulqdq").vaes);
    try testing.expect(!at.flags("vpclmulqdq").vpclmul and at.flags("avx vpclmulqdq").vpclmul);
    try testing.expect(!at.flags("sha512").sha512 and at.flags("avx sha512").sha512);
    try testing.expect(!at.flags("avx512f avx512bw avx512dq").avx512);
    try testing.expect(!at.flags("avx512_vnni").vnni and at.flags("avx512f avx512_vnni").vnni);
    try testing.expect(!at.flags("bmi2").bmi2 and at.flags("ssse3 bmi2").bmi2);
    try testing.expect(at.flags("bmi1").bmi1 and !at.flags("bmi2").bmi1 and !at.flags("bmi1").bmi2);
    try testing.expect(at.flags("adx").adx and !at.flags("avx").adx);
    try testing.expect(!at.flags("avx512ifma").avx512_ifma and at.flags("avx512f avx512ifma").avx512_ifma);
    try testing.expect(!at.flags("avx512f avx512ifma").avx512);
}

test "the vendor_id line gives the two fields that choose a path" {
    const avx512 = "flags\t\t: avx512f avx512bw avx512dq avx512vl\n";
    const intel = platform_check.from_cpuinfo(.x86_64, "vendor_id\t: GenuineIntel\n" ++ avx512, null).?.features;
    try testing.expect(intel.lazy_loop_fast and !intel.vpmullq_fast);
    const amd = platform_check.from_cpuinfo(.x86_64, "vendor_id\t: AuthenticAMD\n" ++ avx512, null).?.features;
    try testing.expect(!amd.lazy_loop_fast and amd.vpmullq_fast);
    const amd_without_avx512 = platform_check.from_cpuinfo(.x86_64, "vendor_id\t: AuthenticAMD\nflags\t\t: avx2\n", null).?.features;
    try testing.expect(!amd_without_avx512.vpmullq_fast);
}

test "the Features line of aarch64's cpuinfo gives each feature from its own word" {
    const n1 = platform_check.from_cpuinfo(.aarch64, aarch64_cpuinfo, null).?;
    try testing.expectEqual(CpuFeatures{ .crc32 = true, .pmull = true, .dotprod = true, .aes = true, .sha256 = true, .dit = true }, n1.features);
    try testing.expect(!n1.covered.madd_addend_slow and n1.covered.avx2 and n1.covered.sve2);
    // The report covers each x86-64 field, as absent.
    inline for (.{ "avx512", "avx512_ifma", "bmi2", "bmi1", "adx", "vaes" }) |field| {
        try testing.expect(@field(n1.covered, field) and !@field(n1.features, field));
    }
    const every = platform_check.from_cpuinfo(.aarch64, "Features\t: fp asimd aes pmull sha2 sha3 sha512 sve2 dit\n", null).?.features;
    try testing.expect(every.sha3 and every.sha512 and every.sve2);
    // SVE's own words are not the features.
    const sve = platform_check.from_cpuinfo(.aarch64, "Features\t: fp asimd sve svesha3 sveaes svepmull\n", null).?.features;
    try testing.expectEqual(CpuFeatures{}, sve);
    try testing.expectEqual(null, platform_check.from_cpuinfo(.aarch64, x86_64_cpuinfo, null));
    try testing.expectEqual(null, platform_check.from_cpuinfo(.riscv64, aarch64_cpuinfo, null));
}

test "sysctl's values give 1 as present and 0 as absent, and a missing name leaves its field out" {
    const every = "hw.optional.armv8_crc32: 1\nhw.optional.arm.FEAT_PMULL: 1\nhw.optional.arm.FEAT_DotProd: 1\n" ++
        "hw.optional.arm.FEAT_AES: 1\nhw.optional.arm.FEAT_SHA256: 1\nhw.optional.arm.FEAT_SHA512: 1\n" ++
        "hw.optional.arm.FEAT_SHA3: 1\nhw.optional.arm.FEAT_SVE2: 0\nhw.optional.arm.FEAT_DIT: 1\n";
    const m1 = platform_check.from_sysctl_arm(every);
    try testing.expectEqual(CpuFeatures{ .crc32 = true, .pmull = true, .dotprod = true, .aes = true, .sha256 = true, .sha512 = true, .sha3 = true, .dit = true }, m1.features);
    try testing.expect(m1.covered.sve2 and !m1.covered.madd_addend_slow);
    const older = platform_check.from_sysctl_arm("hw.optional.arm.FEAT_AES: 1\nhw.optional.arm.FEAT_SHA1: 1\nhw.optional.arm.FEAT_DIT: 2\n");
    try testing.expect(older.covered.aes and older.features.aes and older.midr_covered);
    try testing.expect(!older.covered.sve2 and !older.covered.sha256 and !older.covered.dit);
}

test "machdep's words give each x86-64 feature, and no Intel Mac has SHA-512 or AMD's path" {
    const ice_lake = platform_check.from_machdep("GenuineIntel\nFPU SSE AES PCLMULQDQ SSSE3 SSE4.1 SSE4.2 AVX1.0\nAVX2 BMI1 BMI2 ADX SHA VAES VPCLMULQDQ AVX512F AVX512IFMA\n");
    try testing.expectEqual(CpuFeatures{
        .ssse3 = true,
        .sse4_1 = true,
        .sse4_2 = true,
        .pclmul = true,
        .avx2 = true,
        .vpclmul = true,
        .bmi2 = true,
        .bmi1 = true,
        .adx = true,
        .lazy_loop_fast = true,
        .aes = true,
        .sha256 = true,
        .vaes = true,
    }, ice_lake.features);
    try testing.expect(!ice_lake.covered.avx512 and !ice_lake.covered.vnni and ice_lake.covered.sha512);
    try testing.expect(!ice_lake.covered.avx512_ifma and ice_lake.covered.bmi1 and ice_lake.covered.adx);
    // BMI1, BMI2 and ADX each come from their own word.
    const bmi2_alone = platform_check.from_machdep("GenuineIntel\nFPU SSE SSSE3\nAVX2 BMI2\n").features;
    try testing.expect(bmi2_alone.bmi2 and !bmi2_alone.bmi1 and !bmi2_alone.adx);
    const bmi1_alone = platform_check.from_machdep("GenuineIntel\nFPU SSE SSSE3\nBMI1\n").features;
    try testing.expect(bmi1_alone.bmi1 and !bmi1_alone.adx and !bmi1_alone.bmi2);
    const adx_alone = platform_check.from_machdep("GenuineIntel\nFPU SSE SSSE3\nADX\n").features;
    try testing.expect(adx_alone.adx and !adx_alone.bmi1 and !adx_alone.bmi2);
    const without_sse4_1 = platform_check.from_machdep("GenuineIntel\nFPU SSE AES PCLMULQDQ SSSE3\nAVX2 SHA VAES\n").features;
    try testing.expect(!without_sse4_1.pclmul and !without_sse4_1.sha256 and !without_sse4_1.sse4_1);
    try testing.expect(!without_sse4_1.sse4_2);
    // A Penryn's words hold SSE4.1 and not SSE4.2.
    const penryn = platform_check.from_machdep("GenuineIntel\nFPU SSE SSSE3 SSE4.1\n").features;
    try testing.expect(penryn.sse4_1 and !penryn.sse4_2);
}

test "a report compares the fields it covers, and no other" {
    var reference: platform_check.Reference = .{ .source = "a test" };
    reference.give("aes", true);
    reference.give("sha3", false);
    try testing.expectEqual(CpuFeatures{ .aes = true }, reference.covered_of(.{ .aes = true, .sha3 = false, .avx2 = true, .midr = neoverse_n2 }));
    try testing.expect(!std.meta.eql(reference.features, reference.covered_of(.{ .sha3 = true })));
    reference.give_midr(neoverse_n2);
    try testing.expectEqual(neoverse_n2, reference.covered_of(.{ .midr = neoverse_n2 }).midr.?);
    try testing.expect(!std.meta.eql(reference.features, reference.covered_of(.{ .aes = true, .midr = cortex_a55 })));
}

/// Two cores of different kinds, as a big.LITTLE system's /proc/cpuinfo lists them.
const two_cores = "processor\t: 0\n" ++
    "Features\t: fp asimd aes pmull sha2 cpuid sve2\n" ++
    "CPU implementer\t: 0x41\nCPU architecture: 8\nCPU variant\t: 0x1\nCPU part\t: 0xd05\nCPU revision\t: 0\n\n" ++
    "processor\t: 1\n" ++
    "Features\t: fp asimd aes pmull sha2 cpuid sve2\n" ++
    "CPU implementer\t: 0x41\nCPU architecture: 8\nCPU variant\t: 0x0\nCPU part\t: 0xd49\nCPU revision\t: 2\n";

const cortex_a55: Midr = .{ .implementer = 0x41, .variant = 1, .architecture = 0xf, .part = 0xd05, .revision = 0 };
const neoverse_n2: Midr = .{ .implementer = 0x41, .variant = 0, .architecture = 0xf, .part = 0xd49, .revision = 2 };

test "the MIDR is the core whose lines match detection's, or the first core's, where cpuid is named" {
    try testing.expectEqual(neoverse_n2, platform_check.from_cpuinfo(.aarch64, two_cores, neoverse_n2).?.features.midr.?);
    try testing.expectEqual(cortex_a55, platform_check.from_cpuinfo(.aarch64, two_cores, cortex_a55).?.features.midr.?);
    try testing.expectEqual(cortex_a55, platform_check.from_cpuinfo(.aarch64, two_cores, null).?.features.midr.?);
    // Without cpuid, detection reads no MIDR, whatever the lines say.
    const without_cpuid = "processor\t: 0\nFeatures\t: fp asimd sve2\nCPU implementer\t: 0x41\nCPU architecture: 8\n" ++
        "CPU variant\t: 0x0\nCPU part\t: 0xd49\nCPU revision\t: 2\n";
    const reference = platform_check.from_cpuinfo(.aarch64, without_cpuid, neoverse_n2).?;
    try testing.expect(reference.midr_covered and reference.features.midr == null);
}

test "a core's lines give its MIDR in hexadecimal and decimal, and Linux's architecture 8 is 0xf" {
    const core = "\t: 3\nCPU implementer\t: 0x61\nCPU architecture: 8\nCPU variant\t: 0x2\nCPU part\t: 0x022\nCPU revision\t: 11\n";
    try testing.expectEqual(Midr{ .implementer = 0x61, .variant = 2, .architecture = 0xf, .part = 0x22, .revision = 11 }, platform_check.midr_of(core).?);
    try testing.expectEqual(null, platform_check.midr_of("CPU implementer\t: 0x41\nCPU architecture: 7\nCPU variant\t: 0x0\nCPU part\t: 0xd49\nCPU revision\t: 0\n"));
    try testing.expectEqual(null, platform_check.midr_of("CPU implementer\t: 0x41\nCPU architecture: 8\nCPU variant\t: 0x0\nCPU revision\t: 0\n"));
    try testing.expectEqual(null, platform_check.midr_of("CPU implementer\t: 0x141\nCPU architecture: 8\nCPU variant\t: 0x0\nCPU part\t: 0xd49\nCPU revision\t: 0\n"));
}

test "this build's target guarantees no feature" {
    try testing.expectEqual(CpuFeatures.none(), CpuFeatures.target());
}
