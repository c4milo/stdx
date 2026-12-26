//! The tests of the Zstandard encoder: frames that decode to their input through stdx's decoder at
//! both levels, with and without a checksum; frames whose content is one block single-segment;
//! `encoded_len_max`; and the same octets under every split of the input and the output, flush
//! points included (invariant 5).
//!
//! The encoders take a window of one block, `test_window_log`, and live on the stack of a function
//! the compiler may not inline, one at a time: a test binary's thread-local storage may not pass 16
//! MiB on aarch64 Linux. `differential-zstd-encode` checks the levels' own windows over the corpus.

const std = @import("std");
const testing = std.testing;
const codec = @import("codec");
const constants = @import("../constants.zig");
const decoder_module = @import("../decoder/decoder.zig");
const frame = @import("../frame.zig");
const encoder = @import("encoder.zig");

/// Three blocks and more, so the window of one block slides.
const input_len_max = 409_600;

const test_window_log = constants.encoder_window_log_min;

/// Space past the input's length for a frame's header, blocks' headers and checksum.
const coded_slack = 1024;

/// One octet in `noise_odds` of the text is noise.
const noise_odds = 20;

/// Buffers that outlive one test's stack frame.
threadlocal var input: [input_len_max]u8 = undefined;
threadlocal var coded: [input_len_max + coded_slack]u8 = undefined;
threadlocal var reference: [input_len_max + coded_slack]u8 = undefined;
threadlocal var decoded: [input_len_max]u8 = undefined;
threadlocal var decoder: decoder_module.Decoder(.{ .window_len_max = 1 << test_window_log }) = undefined;

fn Step(comptime level: u4, comptime with_checksum: bool) type {
    return struct {
        const Encoder = encoder.Encoder(.{ .level = level, .window_log = test_window_log, .checksum = with_checksum });
        fn step(state: *Encoder, piece: []const u8, output: []u8, flush: codec.Flush) codec.Progress {
            return state.encode(piece, output, flush);
        }
    };
}

/// Text-like input: words with seeded noise, which repeats as a body of text does.
fn fill_text(generator: *codec.testing.split.Generator, octets: []u8) void {
    const words = [_][]const u8{ "octet ", "window ", "stream ", "the ", "of ", "match ", "zstd ", "frame ", "a ", "coded " };
    var at: usize = 0;
    for (0..octets.len) |_| {
        if (at == octets.len) break;
        if (generator.below(noise_odds) == 0) {
            octets[at] = @truncate(generator.next());
            at += 1;
            continue;
        }
        const word = words[generator.below(words.len)];
        const len = @min(word.len, octets.len - at);
        @memcpy(octets[at..][0..len], word[0..len]);
        at += len;
    }
}

/// The inputs every level encodes: empty, one octet, text short and long, random octets, a run.
const Case = enum { empty, one, short, medium, long, whole, random, run };
const short_len = 300;
const medium_len = 5000;
const long_len = 140_000;

fn input_of(case: Case) []const u8 {
    var generator = codec.testing.split.Generator.init(@intFromEnum(case));
    const len: usize = switch (case) {
        .empty => 0,
        .one => 1,
        .short => short_len,
        .medium => medium_len,
        .long => long_len,
        .whole, .random, .run => input_len_max,
    };
    switch (case) {
        .random => for (input[0..len]) |*octet| {
            octet.* = @truncate(generator.next());
        },
        .run => @memset(input[0..len], 'z'),
        else => fill_text(&generator, input[0..len]),
    }
    return input[0..len];
}

const cases = std.enums.values(Case);

/// Decodes `frame_octets` through stdx's decoder and requires `expected`.
fn expect_decodes(frame_octets: []const u8, expected: []const u8) !void {
    decoder.init(.{});
    const whole = try decoder.decode_all(frame_octets, &decoded);
    try testing.expectEqual(frame_octets.len, whole.consumed);
    try testing.expectEqualSlices(u8, expected, decoded[0..whole.written]);
}

test "frames decode to their input at both levels, with and without a checksum" {
    inline for (.{ 1, 3 }) |level| {
        inline for (.{ false, true }) |with_checksum| {
            try @call(.never_inline, expect_frames, .{ level, with_checksum });
        }
    }
}

fn expect_frames(comptime level: u4, comptime with_checksum: bool) !void {
    const Encoder = Step(level, with_checksum).Encoder;
    var state: Encoder = undefined;
    for (cases) |case| {
        const plain = input_of(case);
        state.init(.{});
        const written = try state.encode_all(plain, &coded);
        try testing.expect(written <= Encoder.encoded_len_max(plain.len));
        try expect_decodes(coded[0..written], plain);
        const descriptor = coded[constants.magic_len];
        const header = try frame.read(coded[constants.magic_len..][0..frame.header_len(descriptor)], 1 << test_window_log);
        try testing.expectEqual(with_checksum, header.has_checksum);
        // A frame of one block states its size, and asks no larger window than it.
        if (plain.len <= constants.block_len_max) try testing.expectEqual(@as(u64, plain.len), header.window_len);
        // Text and runs compress; random octets go out raw.
        if (@intFromEnum(case) >= @intFromEnum(Case.medium) and case != .random) try testing.expect(written < plain.len / compressed_ratio_min);
    }
}

test "a frame's octets are the same under every split of its input and output" {
    var generator = codec.testing.split.Generator.init(11);
    for (cases) |case| try @call(.never_inline, expect_splits, .{ &generator, input_of(case) });
}

fn expect_splits(generator: *codec.testing.split.Generator, plain: []const u8) !void {
    const S = Step(split_level, false);
    var states: [codec.testing.split.state_slots]S.Encoder = undefined;
    // Flush points at seeded places, ascending, before the input's end.
    var points: [split_points]usize = undefined;
    var point_count: usize = 0;
    if (plain.len > split_points_len_min) {
        for (&points) |*point| point.* = generator.between(1, plain.len - 1);
        std.sort.pdq(usize, &points, {}, std.sort.asc(usize));
        point_count = points.len;
    }
    const reference_len = try encode_at_points(&states[0], plain, points[0..point_count]);
    try expect_decodes(reference[0..reference_len], plain);
    for (0..split_seeds) |seed| {
        states[0].init(.{});
        const outcome = try codec.testing.split.drive_encoder(S.Encoder, &states, S.step, plain, &coded, points[0..point_count], seed);
        try testing.expectEqual(.done, outcome.status);
        try testing.expectEqualSlices(u8, reference[0..reference_len], coded[0..outcome.written]);
    }
}

/// The seeded splits each input runs under, at level 3 with this many flush points.
const split_seeds = 4;
const split_level = 3;
const split_points = 3;
/// An input this long or shorter takes no flush points.
const split_points_len_min = 2;

/// The flush test flushes after the first of this many parts.
const flush_parts = 2;

/// Text and runs compress to less than this share of their octets.
const compressed_ratio_min = 2;

/// Encodes `plain` into `reference` in one call per flush point and one for the end, each with
/// all the space. Returns the octets written.
fn encode_at_points(state: anytype, plain: []const u8, points: []const usize) !usize {
    state.init(.{});
    var written: usize = 0;
    var start: usize = 0;
    for (points) |point| {
        const progress = state.encode(plain[start..point], reference[written..], .flush);
        try testing.expectEqual(.needs_input, progress.status);
        written += progress.written;
        start = point;
    }
    const progress = state.encode(plain[start..], reference[written..], .finish);
    try testing.expectEqual(.done, progress.status);
    return written + progress.written;
}

test "a flush makes every octet so far decode" {
    try @call(.never_inline, expect_flush_decodes, .{});
}

fn expect_flush_decodes() !void {
    var state: Step(1, false).Encoder = undefined;
    const plain = input_of(.long);
    state.init(.{});
    const half = plain.len / flush_parts;
    const progress = state.encode(plain[0..half], &coded, .flush);
    try testing.expectEqual(.needs_input, progress.status);
    decoder.init(.{});
    const partial = try decoder.decode(coded[0..progress.written], &decoded);
    try testing.expectEqual(.needs_input, partial.status);
    try testing.expectEqualSlices(u8, plain[0..half], decoded[0..partial.written]);
}

test "a raw block puts back the Repeated_Offsets its parse moved" {
    // A first block of 600 random octets, flushed, with octets 2 to 6 again at 30: the parse
    // takes that match at offset 28, which moves Repeated_Offset1 to 28, but five octets do not pay
    // for a sequence, so the block goes out raw, which RFC 8878 §3.1.1.5 says moves no offset. The
    // second block repeats at offset 28 after literals, which an encoder that kept the parse's
    // offsets would write as Offset_Value 1, naming the decoder's Repeated_Offset1 of 1.
    var state: Step(1, false).Encoder = undefined;
    var generator = codec.testing.split.Generator.init(13);
    for (input[0..720]) |*octet| octet.* = @truncate(generator.next());
    @memcpy(input[30..35], input[2..7]);
    @memcpy(input[650..670], input[622..642]);
    state.init(.{});
    const first = state.encode(input[0..600], &coded, .flush);
    try testing.expectEqual(.needs_input, first.status);
    // The block after the 6-octet frame header is raw: Block_Type 0 (RFC 8878 §3.1.1.2.2).
    try testing.expectEqual(0, (coded[6] >> 1) & 3);
    try testing.expect(state.sequences.count > 0);
    try testing.expectEqualSlices(u32, &constants.repeated_offsets_initial, &state.repeats);
    const second = state.encode(input[600..720], coded[first.written..], .finish);
    try testing.expectEqual(.done, second.status);
    try expect_decodes(coded[0 .. first.written + second.written], input[0..720]);
}

test "a frame begun with start writes the octets of one begun with init, across the tags' wrap" {
    try @call(.never_inline, expect_start_equals_init, .{});
}

fn expect_start_equals_init() !void {
    const Encoder = Step(start_level, false).Encoder;
    var started: Encoder = undefined;
    started.init(.{});
    for (start_frame_cases, 0..) |case, frame_index| {
        // The first frame runs on the tag `init` sets; the later ones each begin with `start`,
        // and one moves to the last tag but one, so the frame after it passes the clear that
        // follows the last tag, and repeats the first frame's input.
        if (frame_index == start_wrap_frame) started.matcher.tag = start_wrap_tag;
        if (frame_index > 0) started.start();
        const plain = input_of(case);
        const written = try started.encode_all(plain, &coded);
        var fresh: Encoder = undefined;
        fresh.init(.{});
        const fresh_written = try fresh.encode_all(plain, &reference);
        try testing.expectEqualSlices(u8, reference[0..fresh_written], coded[0..written]);
    }
}

/// The start test's level and inputs. Most come twice in a row, so a frame finds the last frame's
/// entries for the same octets. The first frame's input comes again only after the wrap, so a
/// wrap that did not clear would find its entries of tag 1. The frame whose tag the test moves to
/// the last but one: the window of a block leaves 14 bits.
const start_level = 3;
const start_frame_cases = [_]Case{ .long, .whole, .whole, .medium, .medium, .run, .long, .long, .short };
const start_wrap_frame = 5;
const start_wrap_tag = 16_382;

test "encoded_len_max gives a buffer's length at compile time, a header for each block" {
    const Encoder = encoder.Encoder(.{});
    const fixed_len = constants.magic_len + constants.frame_header_len_max + constants.checksum_len;
    const empty_len = comptime Encoder.encoded_len_max(0);
    const one_block_len = comptime Encoder.encoded_len_max(constants.block_len_max);
    const two_blocks_len = comptime Encoder.encoded_len_max(constants.block_len_max + 1);
    try testing.expectEqual(fixed_len + constants.block_header_len, empty_len);
    try testing.expectEqual(fixed_len + constants.block_header_len + constants.block_len_max, one_block_len);
    try testing.expectEqual(one_block_len + constants.block_header_len + 1, two_blocks_len);
    // A length known only as the program runs gives the same count.
    var len: usize = constants.block_len_max;
    len += 1;
    try testing.expectEqual(two_blocks_len, Encoder.encoded_len_max(len));
}
