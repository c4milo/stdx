//! The oracles of decision 8, zlib and Wuffs, as Zig calls over `tools/oracle/oracle.c`, libzstd over
//! `tools/oracle/oracle_zstd.c`, and Google's brotli over `tools/oracle/oracle_brotli.c`, whose
//! binding is oracle_brotli.zig; and the sample code of RFC 1952 §8, RFC 1950 §9 and RFC 9260
//! Appendix A, over `tools/oracle/rfc_samples.c`, whose binding for RFC 9260 is oracle_rfc9260.zig.
//!
//! Each decode and encode takes a whole input and a whole output and returns what the oracle did: a
//! verdict, the octets it consumed and the octets it wrote. Each checksum returns its value. The C file calls each oracle through its public API
//! alone, and nobody working on stdx reads either oracle's implementation (decision 9).
//!
//! This module is tooling. `build/oracle.zig` builds it for `tools/` and `bench/`, and no library
//! module can import it (invariant 14, `zig build graph-check`).

const std = @import("std");
const oracle_brotli = @import("oracle_brotli.zig");
const oracle_rfc9260 = @import("oracle_rfc9260.zig");

pub const BrotliEncoding = oracle_brotli.BrotliEncoding;
pub const brotli_bound = oracle_brotli.brotli_bound;
pub const brotli_encode = oracle_brotli.brotli_encode;
pub const brotli_decode_verdict = oracle_brotli.brotli_decode_verdict;
pub const rfc9260_crc32c = oracle_rfc9260.rfc9260_crc32c;
pub const rfc9260_crc_c = oracle_rfc9260.rfc9260_crc_c;
pub const rfc9260_build_crc_table = oracle_rfc9260.rfc9260_build_crc_table;

test {
    _ = oracle_brotli;
    _ = oracle_rfc9260;
}

/// What a table that times zlib or Wuffs says beneath its heading: both are built for the
/// architecture's baseline CPU (decision 75), and two of their numbers come from that build.
pub const build_note = "zlib and Wuffs are built for the architecture's baseline CPU, as every candidate is (decision 75). " ++
    "On aarch64 that CPU has no CRC-32 instruction, and zlib and Wuffs take the instruction from the build's CPU alone. " ++
    "On x86-64, Wuffs asks CPUID each time a decoder or a hasher starts, which takes about a microsecond on a virtual machine.";

/// The three containers of the DEFLATE family.
pub const Container = enum(c_int) { raw = 0, zlib = 1, gzip = 2 };

/// What an oracle did with an input. The values match `tools/oracle/oracle.c`.
pub const Verdict = enum(c_int) {
    /// The stream ended and every check passed.
    ok = 0,
    /// The oracle refused the input.
    refused = 1,
    /// The input ended before the stream did.
    incomplete = 2,
    /// The output filled before the stream ended.
    no_space = 3,
    /// The oracle could not run: an allocation or an argument failed.
    failed = 4,
};

/// One oracle call's result.
pub const Result = extern struct {
    verdict: Verdict,
    consumed: usize,
    written: usize,
};

/// zlib's strategies, as zlib.h numbers them.
pub const Strategy = enum(c_int) { default = 0, filtered = 1, huffman_only = 2, rle = 3, fixed = 4 };

/// The ways zlib's deflate flushes mid-stream, as zlib.h numbers them. Each puts an end to the
/// block or a marker where it happens: an empty stored block for `sync` and `full`, a short empty
/// fixed block for `partial`, and a block boundary for `block`.
pub const Flush = enum(c_int) { none = 0, partial = 1, sync = 2, full = 3, block = 5 };

/// One flush point: after the first `position` octets of the input, `flush`.
pub const FlushPoint = struct { position: usize, flush: Flush };

/// The most flush points one encode takes.
pub const flush_points_max = 64;

/// The most octets the flush points add to an encoding: each ends a block and may write an empty
/// stored block of 5 octets.
pub const flush_overhead_len_max = 16;

/// zlib's levels: 0, stored, to 9.
pub const level_max: c_int = 9;

/// The largest window zlib's encoder takes: 2^15 octets, the DEFLATE window (RFC 1951 §3.2.5).
pub const window_bits_max: c_int = 15;

/// zlib's default memLevel.
pub const mem_level_default: c_int = 8;

extern fn oracle_zlib_bound(container: Container, input_len: usize) usize;
extern fn oracle_zlib_encode(
    container: Container,
    level: c_int,
    strategy: Strategy,
    window_bits: c_int,
    mem_level: c_int,
    input: [*]const u8,
    input_len: usize,
    output: [*]u8,
    output_len: usize,
) Result;
extern fn oracle_zlib_decode(container: Container, input: [*]const u8, input_len: usize, output: [*]u8, output_len: usize) Result;
extern fn oracle_zlib_encode_flushing(
    container: Container,
    level: c_int,
    strategy: Strategy,
    window_bits: c_int,
    mem_level: c_int,
    input: [*]const u8,
    input_len: usize,
    output: [*]u8,
    output_len: usize,
    positions: [*]const usize,
    flushes: [*]const Flush,
    flush_count: usize,
) Result;
extern fn oracle_wuffs_decode(container: Container, input: [*]const u8, input_len: usize, output: [*]u8, output_len: usize) Result;
extern fn oracle_zlib_crc32(crc: u32, input: [*]const u8, input_len: usize) u32;
extern fn oracle_zlib_adler32(adler: u32, input: [*]const u8, input_len: usize) u32;
extern fn oracle_wuffs_crc32(input: [*]const u8, input_len: usize) u32;
extern fn oracle_wuffs_adler32(input: [*]const u8, input_len: usize) u32;
extern fn oracle_rfc1952_update_crc(crc: u32, input: [*]const u8, input_len: usize) u32;
extern fn oracle_rfc1950_update_adler32(adler: u32, input: [*]const u8, input_len: usize) u32;
extern fn oracle_zstd_bound(input_len: usize) usize;
extern fn oracle_zstd_xxh64(input: [*]const u8, input_len: usize, seed: u64) u64;
extern fn oracle_zstd_encode(level: c_int, window_log: c_int, with_checksum: c_int, with_content_size: c_int, input: [*]const u8, input_len: usize, output: [*]u8, output_len: usize) usize;
extern fn oracle_zstd_decode(input: [*]const u8, input_len: usize, output: [*]u8, output_len: usize) usize;
extern fn oracle_zstd_context_create() ?*ZstdContext;
extern fn oracle_zstd_context_free(context: *ZstdContext) void;
extern fn oracle_zstd_decode_with(context: *ZstdContext, input: [*]const u8, input_len: usize, output: [*]u8, output_len: usize) usize;
extern fn oracle_zstd_decode_verdict(input: [*]const u8, input_len: usize, output: [*]u8, output_len: usize, window_log_max: c_int) Result;
extern fn oracle_zstd_content_checksum(input: [*]const u8, input_len: usize, frame: [*]u8, frame_len: usize, checksum: *u32) c_int;

/// The most octets zlib writes when it encodes `input_len` octets in `container`, at any level and
/// strategy.
pub fn zlib_bound(container: Container, input_len: usize) usize {
    return oracle_zlib_bound(container, input_len);
}

/// The settings of one zlib encode.
pub const Encoding = struct {
    container: Container,
    level: c_int,
    strategy: Strategy,
    window_bits: c_int = window_bits_max,
    mem_level: c_int = mem_level_default,
};

pub fn zlib_encode(encoding: Encoding, input: []const u8, output: []u8) Result {
    return oracle_zlib_encode(
        encoding.container,
        encoding.level,
        encoding.strategy,
        encoding.window_bits,
        encoding.mem_level,
        input.ptr,
        input.len,
        output.ptr,
        output.len,
    );
}

/// Flush points that descend or pass the input's end.
pub const FlushPointsError = error{FlushPointsOutOfOrder};

/// A zlib encode with the flush points given, ascending by position, then Z_FINISH.
pub fn zlib_encode_flushing(encoding: Encoding, input: []const u8, output: []u8, points: []const FlushPoint) FlushPointsError!Result {
    std.debug.assert(points.len <= flush_points_max);
    var positions: [flush_points_max]usize = undefined;
    var flushes: [flush_points_max]Flush = undefined;
    var given: usize = 0;
    for (points, 0..) |point, index| {
        // The encode reads the input up to each position in turn.
        if (point.position < given or point.position > input.len) return error.FlushPointsOutOfOrder;
        given = point.position;
        positions[index] = point.position;
        flushes[index] = point.flush;
    }
    return oracle_zlib_encode_flushing(
        encoding.container,
        encoding.level,
        encoding.strategy,
        encoding.window_bits,
        encoding.mem_level,
        input.ptr,
        input.len,
        output.ptr,
        output.len,
        &positions,
        &flushes,
        points.len,
    );
}

pub fn zlib_decode(container: Container, input: []const u8, output: []u8) Result {
    return oracle_zlib_decode(container, input.ptr, input.len, output.ptr, output.len);
}

pub fn wuffs_decode(container: Container, input: []const u8, output: []u8) Result {
    return oracle_wuffs_decode(container, input.ptr, input.len, output.ptr, output.len);
}

/// zlib's crc32_z: the CRC-32 after `input`, from `crc`.
pub fn zlib_crc32(crc: u32, input: []const u8) u32 {
    return oracle_zlib_crc32(crc, input.ptr, input.len);
}

/// The parameters of one libzstd frame.
pub const ZstdEncoding = struct {
    level: c_int,
    /// ZSTD_c_windowLog, or 0 for the level's own.
    window_log: c_int = 0,
    checksum: bool = true,
    content_size: bool = true,
};

/// libzstd's frame of `input` into `output`, or null when libzstd failed or `output` had no space.
pub fn zstd_encode(encoding: ZstdEncoding, input: []const u8, output: []u8) ?usize {
    const written = oracle_zstd_encode(encoding.level, encoding.window_log, @intFromBool(encoding.checksum), @intFromBool(encoding.content_size), input.ptr, input.len, output.ptr, output.len);
    return if (written == std.math.maxInt(usize)) null else written;
}

/// libzstd's decoding of every frame of `input` into `output`, or null when libzstd refused the
/// input or `output` had no space.
pub fn zstd_decode(input: []const u8, output: []u8) ?usize {
    const written = oracle_zstd_decode(input.ptr, input.len, output.ptr, output.len);
    return if (written == std.math.maxInt(usize)) null else written;
}

/// A libzstd decompression context, kept across decodes.
pub const ZstdContext = opaque {};

/// A new context, or null when libzstd could not allocate one.
pub fn zstd_context_create() ?*ZstdContext {
    return oracle_zstd_context_create();
}

pub fn zstd_context_free(context: *ZstdContext) void {
    oracle_zstd_context_free(context);
}

/// libzstd's one-shot decoding of every frame of `input` into `output` with `context`, or null
/// when libzstd refused the input or `output` had no space.
pub fn zstd_decode_with(context: *ZstdContext, input: []const u8, output: []u8) ?usize {
    const written = oracle_zstd_decode_with(context, input.ptr, input.len, output.ptr, output.len);
    return if (written == std.math.maxInt(usize)) null else written;
}

/// A libzstd compression context kept across encodes, for the encoders' benchmark.
pub const zstd_encoder = @import("oracle_zstd_encoder.zig");

/// libzstd's verdict on `input` through its streaming decoder, which refuses a window past
/// 2^`window_log_max`: ok when the input ends where a frame does, incomplete when it ends inside
/// one.
pub fn zstd_decode_verdict(input: []const u8, output: []u8, window_log_max: c_int) Result {
    return oracle_zstd_decode_verdict(input.ptr, input.len, output.ptr, output.len, window_log_max);
}

/// libzstd's copy of xxHash's XXH64 of `input` from `seed`, all 64 bits.
pub fn zstd_xxh64(seed: u64, input: []const u8) u64 {
    return oracle_zstd_xxh64(input.ptr, input.len, seed);
}

/// The most octets one libzstd frame of `input_len` octets takes.
pub fn zstd_bound(input_len: usize) usize {
    return oracle_zstd_bound(input_len);
}

/// The Content_Checksum libzstd writes when it compresses `input` into one frame in `frame`: the
/// low 32 bits of XXH64 of `input` with seed 0 (RFC 8878 §3.1.1). Null when libzstd failed or
/// `frame` holds less than `zstd_bound(input.len)`.
pub fn zstd_content_checksum(input: []const u8, frame: []u8) ?u32 {
    var checksum: u32 = undefined;
    if (oracle_zstd_content_checksum(input.ptr, input.len, frame.ptr, frame.len, &checksum) != 0) return null;
    return checksum;
}

/// zlib's adler32_z: the Adler-32 after `input`, from `adler`.
pub fn zlib_adler32(adler: u32, input: []const u8) u32 {
    return oracle_zlib_adler32(adler, input.ptr, input.len);
}

/// Wuffs's CRC-32 hasher: the CRC-32 of `input`, from the start.
pub fn wuffs_crc32(input: []const u8) u32 {
    return oracle_wuffs_crc32(input.ptr, input.len);
}

/// Wuffs's Adler-32 hasher: the Adler-32 of `input`, from the start.
pub fn wuffs_adler32(input: []const u8) u32 {
    return oracle_wuffs_adler32(input.ptr, input.len);
}

/// RFC 1952 §8's update_crc, the RFC's own code: the CRC-32 after `input`, from `crc`.
pub fn rfc1952_update_crc(crc: u32, input: []const u8) u32 {
    return oracle_rfc1952_update_crc(crc, input.ptr, input.len);
}

/// RFC 1950 §9's update_adler32, the RFC's own code: the Adler-32 after `input`, from `adler`.
pub fn rfc1950_update_adler32(adler: u32, input: []const u8) u32 {
    return oracle_rfc1950_update_adler32(adler, input.ptr, input.len);
}

// Tests. They check the bindings, not the oracles: that each container reaches the oracle as the
// container it names, and that each verdict comes back as the verdict it is.

const testing = std.testing;

const sample = "a line of text, a line of text, a line of text, and one more line of text.\n";

fn encode_sample(container: Container, output: []u8) !usize {
    const result = zlib_encode(.{ .container = container, .level = 6, .strategy = .default }, sample, output);
    try testing.expectEqual(Verdict.ok, result.verdict);
    try testing.expectEqual(sample.len, result.consumed);
    return result.written;
}

test "each container reaches zlib as the container it names" {
    var encoded: [256]u8 = undefined;
    // RFC 1952 §2.3.1: a gzip member starts with ID1 31 and ID2 139.
    const gzip_len = try encode_sample(.gzip, &encoded);
    try testing.expectEqualSlices(u8, &.{ 0x1f, 0x8b }, encoded[0..2]);
    try testing.expect(gzip_len > sample.len / 4);
    // RFC 1950 §2.2: CM 8 in the low bits of CMF, and CMF * 256 + FLG a multiple of 31.
    _ = try encode_sample(.zlib, &encoded);
    try testing.expectEqual(8, encoded[0] & 0x0f);
    try testing.expectEqual(0, (@as(u16, encoded[0]) * 256 + encoded[1]) % 31);
    // Raw DEFLATE has no header: its first three bits are a block header whose type is not 11
    // (RFC 1951 §3.2.3).
    _ = try encode_sample(.raw, &encoded);
    try testing.expect((encoded[0] >> 1) & 3 != 3);
}

test "both oracles decode each container back to its input" {
    inline for (.{ Container.raw, Container.zlib, Container.gzip }) |container| {
        var encoded: [256]u8 = undefined;
        const encoded_len = try encode_sample(container, &encoded);
        var decoded: [256]u8 = undefined;
        for ([_]*const fn (Container, []const u8, []u8) Result{ zlib_decode, wuffs_decode }) |decode| {
            const result = decode(container, encoded[0..encoded_len], &decoded);
            try testing.expectEqual(Verdict.ok, result.verdict);
            try testing.expectEqual(encoded_len, result.consumed);
            try testing.expectEqualStrings(sample, decoded[0..result.written]);
        }
    }
}

test "both oracles report a cut input, a full output and a wrong checksum" {
    var encoded: [256]u8 = undefined;
    const encoded_len = try encode_sample(.gzip, &encoded);
    var decoded: [256]u8 = undefined;
    for ([_]*const fn (Container, []const u8, []u8) Result{ zlib_decode, wuffs_decode }) |decode| {
        // An input that ends before the stream does is incomplete, not refused: each binding
        // leaves its input open, as a streaming caller's is.
        try testing.expectEqual(Verdict.incomplete, decode(.gzip, encoded[0 .. encoded_len - 1], &decoded).verdict);
        try testing.expectEqual(Verdict.incomplete, decode(.raw, encoded[0..0], &decoded).verdict);
        try testing.expectEqual(Verdict.no_space, decode(.gzip, encoded[0..encoded_len], decoded[0..8]).verdict);
        // RFC 1952 §2.3.1: CRC32 is the first of the eight trailer octets.
        var corrupt = encoded;
        corrupt[encoded_len - 8] ^= 1;
        try testing.expectEqual(Verdict.refused, decode(.gzip, corrupt[0..encoded_len], &decoded).verdict);
    }
}

test "every checksum binding gives the check values" {
    const check = "123456789";
    // The CRC-32 check value of RFC 1952's polynomial, and Adler-32 of "Wikipedia".
    try testing.expectEqual(0xcbf43926, zlib_crc32(0, check));
    try testing.expectEqual(0xcbf43926, wuffs_crc32(check));
    try testing.expectEqual(0xcbf43926, rfc1952_update_crc(0, check));
    try testing.expectEqual(0x11e60398, zlib_adler32(1, "Wikipedia"));
    try testing.expectEqual(0x11e60398, wuffs_adler32("Wikipedia"));
    try testing.expectEqual(0x11e60398, rfc1950_update_adler32(1, "Wikipedia"));
    // A running value carries across calls.
    try testing.expectEqual(0xcbf43926, rfc1952_update_crc(rfc1952_update_crc(0, check[0..4]), check[4..]));
    try testing.expectEqual(0xcbf43926, zlib_crc32(zlib_crc32(0, check[0..4]), check[4..]));
}

test "libzstd's Content_Checksum binding repeats for one input, differs for another, and needs space" {
    var frame: [256]u8 = undefined;
    const empty = zstd_content_checksum("", &frame) orelse return error.TestUnexpectedResult;
    try testing.expectEqual(empty, zstd_content_checksum("", &frame));
    const letter = zstd_content_checksum("a", &frame) orelse return error.TestUnexpectedResult;
    try testing.expect(empty != letter);
    try testing.expect(zstd_bound(3) <= frame.len);
    try testing.expectEqual(null, zstd_content_checksum("abc", frame[0..3]));
}

test "libzstd decodes what it encodes, with and without the checksum and the content size" {
    const text = "zstd frames, zstd frames, zstd frames, and more zstd frames";
    var frame: [256]u8 = undefined;
    var output: [text.len]u8 = undefined;
    for ([_]bool{ false, true }) |flag| {
        const frame_len = zstd_encode(.{ .level = 3, .checksum = flag, .content_size = !flag }, text, &frame) orelse return error.TestUnexpectedResult;
        try testing.expectEqual(text.len, zstd_decode(frame[0..frame_len], &output));
        try testing.expectEqualStrings(text, &output);
        frame[frame_len - 1] ^= 0x80;
        try testing.expectEqual(null, zstd_decode(frame[0..frame_len], &output));
    }
}

test "a kept libzstd context decodes one frame after another" {
    const text = "zstd frames, zstd frames, zstd frames, and more zstd frames";
    var frame: [256]u8 = undefined;
    var output: [text.len]u8 = undefined;
    const context = zstd_context_create() orelse return error.TestUnexpectedResult;
    defer zstd_context_free(context);
    const frame_len = zstd_encode(.{ .level = 3 }, text, &frame) orelse return error.TestUnexpectedResult;
    for (0..2) |_| {
        try testing.expectEqual(text.len, zstd_decode_with(context, frame[0..frame_len], &output));
        try testing.expectEqualStrings(text, &output);
    }
    frame[frame_len - 1] ^= 0x80;
    try testing.expectEqual(null, zstd_decode_with(context, frame[0..frame_len], &output));
}

test "libzstd's streaming verdict: ok, refused, incomplete and no space" {
    const text = "zstd frames, zstd frames, zstd frames, and more zstd frames";
    var frame: [256]u8 = undefined;
    var output: [text.len]u8 = undefined;
    const frame_len = zstd_encode(.{ .level = 3 }, text, &frame) orelse return error.TestUnexpectedResult;
    // libzstd's streaming decoder reads the Content_Checksum only while the output has space.
    var ample: [text.len + 1]u8 = undefined;
    const whole = zstd_decode_verdict(frame[0..frame_len], &ample, 23);
    try testing.expectEqual(Result{ .verdict = .ok, .consumed = frame_len, .written = text.len }, whole);
    try testing.expectEqualStrings(text, ample[0..text.len]);
    try testing.expectEqual(.incomplete, zstd_decode_verdict(frame[0 .. frame_len - 1], &ample, 23).verdict);
    try testing.expectEqual(.incomplete, zstd_decode_verdict("", &ample, 23).verdict);
    try testing.expectEqual(.no_space, zstd_decode_verdict(frame[0..frame_len], output[0..10], 23).verdict);
    // Without a Content_Checksum, a frame ends when its last octet is written, even into an output
    // of exactly its size.
    const bare_len = zstd_encode(.{ .level = 3, .checksum = false }, text, &frame) orelse return error.TestUnexpectedResult;
    try testing.expectEqual(.ok, zstd_decode_verdict(frame[0..bare_len], &output, 23).verdict);
    _ = zstd_encode(.{ .level = 3 }, text, &frame) orelse return error.TestUnexpectedResult;
    frame[frame_len - 1] ^= 0x80;
    try testing.expectEqual(.refused, zstd_decode_verdict(frame[0..frame_len], &output, 23).verdict);
    // Window_Descriptor 2^23 plus an eighth: past a limit of 2^23, within 2^24.
    const large = [_]u8{ 0x28, 0xb5, 0x2f, 0xfd, 0x00, 13 << 3 | 1, 0x01, 0x00, 0x00 };
    try testing.expectEqual(.refused, zstd_decode_verdict(&large, &output, 23).verdict);
    try testing.expectEqual(.ok, zstd_decode_verdict(&large, &output, 24).verdict);
}

test "libzstd's XXH64 gives its Content_Checksum in the low 32 bits, and takes the seed" {
    var frame: [256]u8 = undefined;
    for ([_][]const u8{ "", "a", "abcdefghijklmnopqrstuvwxyz0123456789" }) |input| {
        const checksum = zstd_content_checksum(input, &frame) orelse return error.TestUnexpectedResult;
        try testing.expectEqual(checksum, @as(u32, @truncate(zstd_xxh64(0, input))));
        try testing.expect(zstd_xxh64(0, input) != zstd_xxh64(1, input));
    }
}

test "flush points of every kind leave a stream both oracles decode" {
    var encoded: [512]u8 = undefined;
    const points = [_]FlushPoint{
        .{ .position = 5, .flush = .sync },  .{ .position = 9, .flush = .partial },
        .{ .position = 20, .flush = .full }, .{ .position = 30, .flush = .block },
        .{ .position = 30, .flush = .sync },
    };
    for ([_]Container{ .raw, .zlib, .gzip }) |container| {
        const encoding: Encoding = .{ .container = container, .level = 6, .strategy = .default, .window_bits = 9, .mem_level = 1 };
        const result = try zlib_encode_flushing(encoding, sample, &encoded, &points);
        try testing.expectEqual(Verdict.ok, result.verdict);
        try testing.expectEqual(sample.len, result.consumed);
        // RFC 1951 §3.2.4: a sync flush ends in an empty stored block, LEN 0 and NLEN 0xffff.
        const marker = [_]u8{ 0, 0, 0xff, 0xff };
        const flushed_len = (std.mem.indexOf(u8, encoded[0..result.written], &marker) orelse return error.TestUnexpectedResult) + marker.len;
        var decoded: [256]u8 = undefined;
        for ([_]*const fn (Container, []const u8, []u8) Result{ zlib_decode, wuffs_decode }) |decode| {
            const decode_result = decode(container, encoded[0..result.written], &decoded);
            try testing.expectEqual(Verdict.ok, decode_result.verdict);
            try testing.expectEqualStrings(sample, decoded[0..decode_result.written]);
            // The output up to the first sync flush holds the input up to its position.
            const flushed = decode(container, encoded[0..flushed_len], &decoded);
            try testing.expectEqual(Verdict.incomplete, flushed.verdict);
            try testing.expectEqualStrings(sample[0..points[0].position], decoded[0..flushed.written]);
        }
    }
}

test "flush points that descend or pass the input's end are refused before the encode" {
    var encoded: [512]u8 = undefined;
    const encoding: Encoding = .{ .container = .raw, .level = 6, .strategy = .default };
    const descending = [_]FlushPoint{ .{ .position = 9, .flush = .sync }, .{ .position = 5, .flush = .sync } };
    try testing.expectError(error.FlushPointsOutOfOrder, zlib_encode_flushing(encoding, sample, &encoded, &descending));
    const past_end = [_]FlushPoint{.{ .position = sample.len + 1, .flush = .sync }};
    try testing.expectError(error.FlushPointsOutOfOrder, zlib_encode_flushing(encoding, sample, &encoded, &past_end));
    const repeated_at_end = [_]FlushPoint{ .{ .position = sample.len, .flush = .sync }, .{ .position = sample.len, .flush = .full } };
    try testing.expectEqual(Verdict.ok, (try zlib_encode_flushing(encoding, sample, &encoded, &repeated_at_end)).verdict);
}

test "the bound covers the largest stored encoding" {
    var input: [4096]u8 = undefined;
    for (&input, 0..) |*octet, index| octet.* = @truncate(index *% 2654435761 >> 13);
    const bound = zlib_bound(.gzip, input.len);
    var encoded: [8192]u8 = undefined;
    try testing.expect(bound <= encoded.len);
    const result = zlib_encode(.{ .container = .gzip, .level = 0, .strategy = .default }, &input, encoded[0..bound]);
    try testing.expectEqual(Verdict.ok, result.verdict);
    try testing.expect(result.written > input.len);
}
