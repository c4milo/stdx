//! The tests of the brotli encoder: streams that decode to their input through stdx's decoder;
//! `encoded_len_max`; the same octets under every split of the input and the output, flush points
//! included (invariant 5); a flush that makes every octet so far decode; an uncompressed
//! meta-block that puts back the last distances its parse moved; and `start` against `init`.
//!
//! The encoders take a window of `test_window_bits`, and live on the stack of a function the
//! compiler may not inline, one at a time. `differential-brotli-encode` checks the level's own
//! window over the corpus.

const std = @import("std");
const testing = std.testing;
const codec = @import("codec");
const constants = @import("../constants.zig");
const decoder_module = @import("../decoder/decoder.zig");
const encoder = @import("encoder.zig");

/// Several meta-blocks and more, so the window of 2^16 slides.
const input_len_max = 409_600;
const test_window_bits = constants.encoder_window_bits_min;

/// Space past the input's length for the stream's and meta-blocks' headers.
const coded_slack = 1024;

/// One octet in `noise_odds` of the text is noise.
const noise_odds = 20;

/// Buffers that outlive one test's stack frame.
threadlocal var input: [input_len_max]u8 = undefined;
threadlocal var coded: [input_len_max + coded_slack]u8 = undefined;
threadlocal var reference: [input_len_max + coded_slack]u8 = undefined;
threadlocal var decoded: [input_len_max]u8 = undefined;
threadlocal var decoder: decoder_module.Decoder(.{ .window_bits_max = test_window_bits }) = undefined;

const Encoder = encoder.Encoder(.{ .level = 1, .window_bits = test_window_bits });

fn step(state: *Encoder, piece: []const u8, output: []u8, flush: codec.Flush) codec.Progress {
    return state.encode(piece, output, flush);
}

/// Text-like input: words with seeded noise, which repeats as a body of text does.
fn fill_text(generator: *codec.testing.split.Generator, octets: []u8) void {
    const words = [_][]const u8{ "octet ", "window ", "stream ", "the ", "of ", "match ", "brotli ", "meta ", "a ", "coded " };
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

/// The inputs the encoder codes: empty, one octet, text short and long, random octets, a run, and
/// random octets then text, whose first meta-block goes out uncompressed.
const Case = enum { empty, one, short, medium, long, whole, random, run, mixed };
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
        .whole, .random, .run, .mixed => input_len_max,
    };
    switch (case) {
        .random => for (input[0..len]) |*octet| {
            octet.* = @truncate(generator.next());
        },
        .run => @memset(input[0..len], 'z'),
        .mixed => {
            for (input[0..long_len]) |*octet| octet.* = @truncate(generator.next());
            fill_text(&generator, input[long_len..len]);
        },
        else => fill_text(&generator, input[0..len]),
    }
    return input[0..len];
}

const cases = std.enums.values(Case);

/// Decodes `stream` through stdx's decoder and requires `expected`.
fn expect_decodes(stream: []const u8, expected: []const u8) !void {
    decoder.init(.{});
    const whole = try decoder.decode_all(stream, &decoded);
    try testing.expectEqual(stream.len, whole.consumed);
    try testing.expectEqualSlices(u8, expected, decoded[0..whole.written]);
}

/// Text and runs compress to less than this share of their octets.
const compressed_ratio_min = 2;

test "streams decode to their input, within encoded_len_max" {
    try @call(.never_inline, expect_streams, .{});
}

fn expect_streams() !void {
    var state: Encoder = undefined;
    for (cases) |case| {
        const plain = input_of(case);
        state.init(.{});
        const written = try state.encode_all(plain, &coded);
        try testing.expect(written <= Encoder.encoded_len_max(plain.len));
        try expect_decodes(coded[0..written], plain);
        const compresses = @intFromEnum(case) >= @intFromEnum(Case.medium) and case != .random and case != .mixed;
        if (compresses) try testing.expect(written < plain.len / compressed_ratio_min);
    }
}

test "a stream's octets are the same under every split of its input and output" {
    var generator = codec.testing.split.Generator.init(11);
    for (cases) |case| try @call(.never_inline, expect_splits, .{ &generator, input_of(case) });
}

/// The seeded splits each input runs under, with this many flush points.
const split_seeds = 4;
const split_points = 3;
/// An input this long or shorter takes no flush points.
const split_points_len_min = 2;

fn expect_splits(generator: *codec.testing.split.Generator, plain: []const u8) !void {
    var states: [codec.testing.split.state_slots]Encoder = undefined;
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
        const outcome = try codec.testing.split.drive_encoder(Encoder, &states, step, plain, &coded, points[0..point_count], seed);
        try testing.expectEqual(.done, outcome.status);
        try testing.expectEqualSlices(u8, reference[0..reference_len], coded[0..outcome.written]);
    }
}

/// Encodes `plain` into `reference` in one call per flush point and one for the end, each with all
/// the space. Returns the octets written.
fn encode_at_points(state: *Encoder, plain: []const u8, points: []const usize) !usize {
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

/// The flush test flushes at this many points of a long input, each at a seeded place, and after
/// each length of a short input up to `flush_short_len_max`, whose bits before the flush take
/// every count.
const flush_points = 8;
const flush_seed = 17;
const flush_short_len_max = 64;

fn expect_flush_decodes() !void {
    var state: Encoder = undefined;
    var generator = codec.testing.split.Generator.init(flush_seed);
    const long = input_of(.long);
    for (0..flush_points) |_| try expect_flush_at(&state, long[0..generator.between(1, long.len - 1)]);
    const short = input_of(.short);
    for (1..flush_short_len_max + 1) |len| try expect_flush_at(&state, short[0..len]);
}

/// Flushes `plain` as a stream's first input, and requires every octet of it to decode.
fn expect_flush_at(state: *Encoder, plain: []const u8) !void {
    state.init(.{});
    const progress = state.encode(plain, &coded, .flush);
    try testing.expectEqual(.needs_input, progress.status);
    // RFC 7932 §9.2: the flush ends on an octet boundary, so no bit waits.
    try testing.expectEqual(0, state.bits.count);
    decoder.init(.{});
    const partial = try decoder.decode(coded[0..progress.written], &decoded);
    try testing.expectEqual(.needs_input, partial.status);
    try testing.expectEqualSlices(u8, plain, decoded[0..partial.written]);
}

test "no match reaches past the window's last distance" {
    try @call(.never_inline, expect_reach_kept, .{});
}

/// A repeat at a distance the window holds but RFC 7932 §9.1 gives to the dictionary: the window
/// less `reach_probe_short` octets, one past its largest backward distance.
const reach_probe_short = constants.window_len_gap - 1;
const reach_probe_len = 256;
const reach_probe_seed = 19;

fn expect_reach_kept() !void {
    var state: Encoder = undefined;
    var generator = codec.testing.split.Generator.init(reach_probe_seed);
    const distance = (1 << test_window_bits) - reach_probe_short;
    const len = distance + constants.encoder_meta_block_len_max;
    for (input[0..len]) |*octet| octet.* = @truncate(generator.next());
    // Repeats in the second meta-block of the first's octets, where a parse starts again.
    const first = constants.encoder_meta_block_len_max + reach_probe_short;
    @memcpy(input[first..][0..reach_probe_len], input[first - distance ..][0..reach_probe_len]);
    state.init(.{});
    const written = try state.encode_all(input[0..len], &coded);
    try expect_decodes(coded[0..written], input[0..len]);
}

test "no match reaches past the last distance in a block that starts before the reach" {
    try @call(.never_inline, expect_reach_kept_straddled, .{});
}

/// A flush `reach_straddle_before` octets before the reach starts a meta-block there; it repeats
/// the octets from `reach_straddle_from`, one past the largest backward distance.
const reach_straddle_before = 8;
const reach_straddle_from = 32;

fn expect_reach_kept_straddled() !void {
    var state: Encoder = undefined;
    var generator = codec.testing.split.Generator.init(reach_probe_seed);
    const reach = (1 << test_window_bits) - constants.window_len_gap;
    const len = reach + constants.encoder_meta_block_len_max;
    for (input[0..len]) |*octet| octet.* = @truncate(generator.next());
    const first = reach_straddle_from + reach + 1;
    @memcpy(input[first..][0..reach_probe_len], input[reach_straddle_from..][0..reach_probe_len]);
    const written = try encode_at_points(&state, input[0..len], &.{reach - reach_straddle_before});
    try expect_decodes(reference[0..written], input[0..len]);
}

test "a block past the window's reach takes a match at the last distance" {
    try @call(.never_inline, expect_reach_taken, .{});
}

/// A repeat of `reach_take_len` random octets at the window's largest backward distance, in the
/// second meta-block, whose positions all lie past the reach.
const reach_take_len = 4096;
const reach_take_into = 100;
const reach_take_seed = 23;
const reach_take_blocks = 2;
/// The match saves the repeat's 4096 octets, less its command and the code descriptions: at least
/// half of them.
const reach_take_saved_min = 2048;

fn expect_reach_taken() !void {
    var state: Encoder = undefined;
    var generator = codec.testing.split.Generator.init(reach_take_seed);
    const distance = (1 << test_window_bits) - constants.window_len_gap;
    const len = constants.encoder_meta_block_len_max * reach_take_blocks;
    for (input[0..len]) |*octet| octet.* = @truncate(generator.next());
    state.init(.{});
    const without = try state.encode_all(input[0..len], &reference);
    const first = constants.encoder_meta_block_len_max + reach_take_into;
    @memcpy(input[first..][0..reach_take_len], input[first - distance ..][0..reach_take_len]);
    state.init(.{});
    const with = try state.encode_all(input[0..len], &coded);
    try expect_decodes(coded[0..with], input[0..len]);
    // Random octets code to no fewer octets, so only the match makes the stream shorter.
    try testing.expect(with + reach_take_saved_min < without);
}

test "an uncompressed meta-block puts back the last distances its parse moved" {
    try @call(.never_inline, expect_distances_restored, .{});
}

/// The distances test: random octets, with a repeat at distance 28 in the first meta-block and
/// another in the second.
const restore_seed = 13;
const restore_len = 720;
const restore_flush = 600;
const restore_first_from = 2;
const restore_first_to = 30;
const restore_first_len = 6;
const restore_second_from = 622;
const restore_second_to = 650;
const restore_second_len = 20;
const Repeat = struct { from: usize, to: usize, len: usize };
const restore_repeats = [_]Repeat{
    .{ .from = restore_first_from, .to = restore_first_to, .len = restore_first_len },
    .{ .from = restore_second_from, .to = restore_second_to, .len = restore_second_len },
};

fn expect_distances_restored() !void {
    // The parse takes the first repeat and pushes 28, but the meta-block goes out uncompressed,
    // which RFC 7932 §4 says moves no distance.
    var state: Encoder = undefined;
    var generator = codec.testing.split.Generator.init(restore_seed);
    for (input[0..restore_len]) |*octet| octet.* = @truncate(generator.next());
    for (restore_repeats) |repeat| @memcpy(input[repeat.to..][0..repeat.len], input[repeat.from..][0..repeat.len]);
    state.init(.{});
    const first = state.encode(input[0..restore_flush], &coded, .flush);
    try testing.expectEqual(.needs_input, first.status);
    try testing.expect(state.commands.count > 0);
    try testing.expectEqualSlices(u32, &constants.last_distances_initial, &state.commands.last_distances);
    const second = state.encode(input[restore_flush..restore_len], coded[first.written..], .finish);
    try testing.expectEqual(.done, second.status);
    try expect_decodes(coded[0 .. first.written + second.written], input[0..restore_len]);
}

test "a stream begun with start writes the octets of one begun with init" {
    try @call(.never_inline, expect_start_equals_init, .{});
}

fn expect_start_equals_init() !void {
    var started: Encoder = undefined;
    started.init(.{});
    for ([_]Case{ .long, .whole, .whole, .medium, .run, .mixed, .short }, 0..) |case, index| {
        if (index > 0) started.start();
        const plain = input_of(case);
        const written = try started.encode_all(plain, &coded);
        var fresh: Encoder = undefined;
        fresh.init(.{});
        const fresh_written = try fresh.encode_all(plain, &reference);
        try testing.expectEqualSlices(u8, reference[0..fresh_written], coded[0..written]);
    }
}

test "a meta-block's literal code sets the cost the next parse weighs matches by" {
    try @call(.never_inline, expect_literal_cost, .{});
}

/// Octets of four values, as DNA's bases: 2 bits a literal.
const bases = "ACGT";
const bases_seed = 23;
/// Four values equally often take 2 bits each: 16 eighths of a bit.
const bases_literal_cost = 16;

fn expect_literal_cost() !void {
    var state: Encoder = undefined;
    var generator = codec.testing.split.Generator.init(bases_seed);
    for (input[0..constants.encoder_meta_block_len_max]) |*octet| octet.* = bases[generator.below(bases.len)];
    state.init(.{});
    const progress = state.encode(input[0..constants.encoder_meta_block_len_max], &coded, .flush);
    try testing.expectEqual(.needs_input, progress.status);
    try testing.expectEqual(bases_literal_cost, state.commands.literal_cost);
}

test "the encoder without Zig's checks writes the octets of the checked encoder" {
    try @call(.never_inline, expect_unchecked_equal, .{});
}

const CheckedEncoder = encoder.Encoder(.{ .level = 1, .window_bits = test_window_bits, .unchecked_loops = false });

fn expect_unchecked_equal() !void {
    var checked: CheckedEncoder = undefined;
    var unchecked: Encoder = undefined;
    for (cases) |case| {
        const plain = input_of(case);
        checked.init(.{});
        const checked_len = try checked.encode_all(plain, &reference);
        unchecked.init(.{});
        const unchecked_len = try unchecked.encode_all(plain, &coded);
        try testing.expectEqualSlices(u8, reference[0..checked_len], coded[0..unchecked_len]);
    }
}

test "level 1's own parse writes the octets of the parse through codec's finder" {
    try @call(.never_inline, expect_lean_equal, .{});
}

const ReferenceEncoder = encoder.Encoder(.{ .level = 1, .window_bits = test_window_bits, .lean_parse = false });

fn expect_lean_equal() !void {
    var lean: Encoder = undefined;
    var reference_state: ReferenceEncoder = undefined;
    for (cases) |case| {
        const plain = input_of(case);
        reference_state.init(.{});
        const reference_len = try reference_state.encode_all(plain, &reference);
        lean.init(.{});
        const lean_len = try lean.encode_all(plain, &coded);
        try testing.expectEqualSlices(u8, reference[0..reference_len], coded[0..lean_len]);
    }
}

test "encoded_len_max gives a buffer's length at compile time, a header for each meta-block" {
    const Whole = encoder.Encoder(.{});
    const fixed_len = constants.encoder_stream_header_len_max + constants.encoder_last_len;
    const empty_len = comptime Whole.encoded_len_max(0);
    const one_block_len = comptime Whole.encoded_len_max(constants.encoder_meta_block_len_max);
    const two_blocks_len = comptime Whole.encoded_len_max(constants.encoder_meta_block_len_max + 1);
    try testing.expectEqual(fixed_len + constants.encoder_uncompressed_overhead, empty_len);
    try testing.expectEqual(fixed_len + constants.encoder_uncompressed_overhead + constants.encoder_meta_block_len_max, one_block_len);
    try testing.expectEqual(one_block_len + constants.encoder_uncompressed_overhead + 1, two_blocks_len);
    // A length known only as the program runs gives the same count.
    var len: usize = constants.encoder_meta_block_len_max;
    len += 1;
    try testing.expectEqual(two_blocks_len, Whole.encoded_len_max(len));
}
