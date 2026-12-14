//! Tests for CRC-32C. The property: every path this CPU can run gives the CRC-32C that std's
//! `std.hash.crc.@"CRC-32/ISCSI"` gives, at every length up to two short blocks and a tail, at every
//! start within a word, split in two anywhere, and across the blocks of the chains. The values of
//! RFC 7143 Appendix A.4 and the check value of "123456789" hold too. The fuzz test checks it over
//! inputs Zig's fuzzer draws. On a CPU whose target lacks a path's instructions, the differential
//! check in `tools/` tests that path, as it detects the CPU's features at run time.

const std = @import("std");
const testing = std.testing;
const fuzz_input = @import("fuzz_input");
const constants = @import("constants.zig");
const crc32c = @import("crc32c.zig");
const crc32_table = @import("crc32_table.zig");
const Crc32cPath = crc32c.Crc32cPath;
const Crc32c = crc32c.Crc32c;
const Features = @import("features.zig").Features;

/// The bytes of one short block and of one long block of the chains.
const short_block_len = constants.crc32c_streams * constants.crc32c_short_stream_len;
const long_block_len = constants.crc32c_streams * constants.crc32c_long_stream_len;

/// The bytes one word instruction takes, and so the starts the tests try: each one within a word.
const word_len = @sizeOf(u64);

/// The short blocks the tests at every length pass: two, so the short loop repeats.
const short_blocks_checked = 2;

/// The tail after the short blocks: a word and 7 bytes, so one chain takes both instructions.
const tail_len = word_len + word_len - 1;

/// The longest input the tests take at every length and start.
const len_max = short_blocks_checked * short_block_len + tail_len;

/// The largest input the fuzz test takes: past two long blocks and the short blocks after them.
const fuzz_input_len_max = 8192;

/// The long blocks the sample holds, so a test can cross two of them at any start within a word.
const long_blocks_sampled = 3;

/// The comptime branches the sample takes: two for each byte, with room to spare.
const sample_quota = 100_000;

/// The bytes the tests read: a fixed, irregular sequence, which starts on a word.
const sample: [long_blocks_sampled * long_block_len + word_len]u8 align(word_len) = sample_bytes();

fn sample_bytes() [long_blocks_sampled * long_block_len + word_len]u8 {
    @setEvalBranchQuota(sample_quota);
    var bytes: [long_blocks_sampled * long_block_len + word_len]u8 = undefined;
    var value: u32 = constants.crc32c_polynomial;
    for (&bytes) |*byte| {
        // A step of the reflected register, which cycles through every nonzero value.
        value = if (value & 1 != 0) constants.crc32c_polynomial_reflected ^ (value >> 1) else value >> 1;
        byte.* = @truncate(value);
    }
    return bytes;
}

/// std's CRC-32C in its generic form, whose state holds the register: Zig 0.16's
/// `std.hash.crc.Crc32Iscsi` on every target. Zig 0.17's `std.hash.crc.@"CRC-32/ISCSI"` is that form
/// on most targets, but on x86-64 with SSE4.2 it is std's CRC32 path, whose state holds the CRC
/// itself (decision 99). The oracle stays one form on every target.
const StdCrc32c = std.hash.crc.Generic(u32, .{
    .polynomial = constants.crc32c_polynomial,
    .initial = constants.crc32c_conditioning,
    .reflect_input = true,
    .reflect_output = true,
    .xor_output = constants.crc32c_conditioning,
});

/// std's CRC-32C of the bytes after `crc`, the oracle the owner named (decision 96).
fn reference(crc: u32, bytes: []const u8) u32 {
    var state: StdCrc32c = .{ .crc = crc ^ constants.crc32c_conditioning };
    state.update(bytes);
    return state.final();
}

/// True when this CPU runs `path`, as the build target guarantees.
fn runs_here(path: Crc32cPath) bool {
    return path.runs_on(Features.target());
}

test "the check value of every path: 0xe3069283 for \"123456789\", 0 for nothing" {
    try testing.expectEqual(0xe3069283, reference(0, "123456789"));
    for (std.enums.values(Crc32cPath)) |path| {
        if (!runs_here(path)) continue;
        try testing.expectEqual(0xe3069283, crc32c.update(path, 0, "123456789"));
        try testing.expectEqual(0, crc32c.update(path, 0, ""));
    }
}

test "the first table is RFC 9260 Appendix A's crc_c" {
    const table = crc32_table.crc32c.tables[0];
    try testing.expectEqual(0, table[0]);
    try testing.expectEqual(0xf26b8303, table[1]);
    try testing.expectEqual(0x1350f3f4, table[3]);
    try testing.expectEqual(constants.crc32c_polynomial_reflected, table[128]);
    try testing.expectEqual(0xad7d5351, table[255]);
}

test "every path gives RFC 7143 Appendix A.4's digests, and section 13.1's remainder after them" {
    // Each example: a segment and its digest, the CRC's four bytes as the digest carries them.
    const Example = struct { segment: []const u8, digest: [4]u8 };
    const Counted = struct {
        /// "32 bytes of incrementing 00..1f", or of decrementing 1f..00.
        fn bytes(comptime down: bool) [32]u8 {
            var result: [32]u8 = undefined;
            for (&result, 0..) |*byte, index| byte.* = @intCast(if (down) 31 - index else index);
            return result;
        }
    };
    // "An iSCSI - SCSI Read (10) Command PDU".
    const read_10_command = [48]u8{
        0x01, 0xc0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
        0x14, 0x00, 0x00, 0x00, 0x00, 0x00, 0x04, 0x00, 0x00, 0x00, 0x00, 0x14, 0x00, 0x00, 0x00, 0x18,
        0x28, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    };
    const examples = [_]Example{
        .{ .segment = &@as([32]u8, @splat(0x00)), .digest = .{ 0xaa, 0x36, 0x91, 0x8a } },
        .{ .segment = &@as([32]u8, @splat(0xff)), .digest = .{ 0x43, 0xab, 0xa8, 0x62 } },
        .{ .segment = &Counted.bytes(false), .digest = .{ 0x4e, 0x79, 0xdd, 0x46 } },
        .{ .segment = &Counted.bytes(true), .digest = .{ 0x5c, 0xdb, 0x3f, 0x11 } },
        .{ .segment = &read_10_command, .digest = .{ 0x56, 0x3a, 0x96, 0xd9 } },
    };
    for (std.enums.values(Crc32cPath)) |path| {
        if (!runs_here(path)) continue;
        for (examples) |example| {
            // The digest holds the coefficient of x^31 in its first byte, as the reflected
            // register's least significant byte holds it.
            const crc = crc32c.update(path, 0, example.segment);
            try testing.expectEqual(std.mem.readInt(u32, &example.digest, .little), crc);
            // RFC 7143 §13.1: the CRC over a segment and its digest leaves the remainder
            // 0x1c2d19ed, in the order of the polynomial, and the register holds it reflected.
            const extended = crc32c.update(path, crc, &example.digest);
            try testing.expectEqual(@bitReverse(@as(u32, 0x1c2d19ed)), extended ^ constants.crc32c_conditioning);
        }
    }
}

test "every path equals std at every length and every start within a word" {
    for (std.enums.values(Crc32cPath)) |path| {
        if (!runs_here(path)) continue;
        for (0..word_len) |offset| {
            for (0..len_max + 1) |len| {
                const bytes = sample[offset..][0..len];
                const start: u32 = @truncate(offset *% 0x9e3779b9);
                try testing.expectEqual(reference(start, bytes), crc32c.update(path, start, bytes));
            }
        }
    }
}

test "every path gives the same value however the input is split in two" {
    const bytes = sample[0..len_max];
    const whole = reference(0, bytes);
    for (std.enums.values(Crc32cPath)) |path| {
        if (!runs_here(path)) continue;
        for (0..bytes.len + 1) |cut| {
            const first = crc32c.update(path, 0, bytes[0..cut]);
            try testing.expectEqual(whole, crc32c.update(path, first, bytes[cut..]));
            var state = Crc32c.init(path);
            state.update(bytes[0..cut]);
            state.update(bytes[cut..]);
            try testing.expectEqual(whole, state.final());
        }
    }
}

test "every path equals std across the long and the short blocks, at every start within a word" {
    const lengths = [_]usize{
        short_block_len - 1,                      short_block_len,
        long_block_len - 1,                       long_block_len,
        long_block_len + 1,                       long_block_len + short_block_len + word_len + 3,
        2 * long_block_len - short_block_len,     2 * long_block_len + 5 * short_block_len + 7,
        3 * long_block_len - short_block_len - 1,
    };
    for (std.enums.values(Crc32cPath)) |path| {
        if (!runs_here(path)) continue;
        for (0..word_len) |offset| {
            for (lengths) |len| {
                const bytes = sample[offset..][0..len];
                try testing.expectEqual(reference(0x1234_5678, bytes), crc32c.update(path, 0x1234_5678, bytes));
            }
        }
    }
}

test "the state gives the value of one call, and final leaves it as it was" {
    for (std.enums.values(Crc32cPath)) |path| {
        if (!runs_here(path)) continue;
        var state = Crc32c.init(path);
        try testing.expectEqual(0, state.final());
        state.update(sample[0..100]);
        try testing.expectEqual(crc32c.update(path, 0, sample[0..100]), state.final());
        try testing.expectEqual(crc32c.update(path, 0, sample[0..100]), state.final());
        state.update(sample[100 .. long_block_len + 300]);
        state.update("");
        state.update(sample[long_block_len + 300 .. long_block_len + 301]);
        try testing.expectEqual(reference(0, sample[0 .. long_block_len + 301]), state.final());
    }
}

test "fastest picks the path the features allow on this architecture" {
    const arch = @import("builtin").target.cpu.arch;
    try testing.expectEqual(.table, Crc32cPath.fastest(.{}));
    try testing.expectEqual(.table, Crc32cPath.fastest(.{ .pclmul = true, .avx2 = true, .pmull = true }));
    const sse4_2: Crc32cPath = if (arch == .x86_64) .sse4_2 else .table;
    try testing.expectEqual(sse4_2, Crc32cPath.fastest(.{ .sse4_2 = true }));
    const armv8: Crc32cPath = if (arch == .aarch64) .armv8 else .table;
    try testing.expectEqual(armv8, Crc32cPath.fastest(.{ .crc32 = true }));
    // Each architecture reads its own feature alone.
    const either: Crc32cPath = switch (arch) {
        .x86_64 => .sse4_2,
        .aarch64 => .armv8,
        else => .table,
    };
    try testing.expectEqual(either, Crc32cPath.fastest(.{ .sse4_2 = true, .crc32 = true }));
    for (std.enums.values(Crc32cPath)) |path| {
        try testing.expectEqual(path == .table or path == sse4_2 or path == armv8, path.built());
    }
}

test "the tests run every path the target's CPU model has" {
    // A path the target has but these tests skip would pass untested.
    const cpu = @import("builtin").target.cpu;
    switch (cpu.arch) {
        .x86_64 => if (std.Target.x86.featureSetHas(cpu.features, .sse4_2)) try testing.expect(runs_here(.sse4_2)),
        .aarch64 => if (std.Target.aarch64.featureSetHas(cpu.features, .crc)) try testing.expect(runs_here(.armv8)),
        else => {},
    }
}

test "fuzz every path against std" {
    try testing.fuzz({}, fuzz_one, .{ .corpus = fuzz_input.slices(&.{ "", "123456789", sample[0..fuzz_input_len_max] }) });
}

fn fuzz_one(_: void, smith: *testing.Smith) anyerror!void {
    var input: [fuzz_input_len_max]u8 = undefined;
    const bytes = input[0..smith.slice(&input)];
    const cut = smith.valueRangeAtMost(u16, 0, @intCast(bytes.len));
    const start = smith.value(u32);
    const whole = reference(start, bytes);
    for (std.enums.values(Crc32cPath)) |path| {
        if (!runs_here(path)) continue;
        try testing.expectEqual(whole, crc32c.update(path, start, bytes));
        const first = crc32c.update(path, start, bytes[0..cut]);
        try testing.expectEqual(whole, crc32c.update(path, first, bytes[cut..]));
    }
}
