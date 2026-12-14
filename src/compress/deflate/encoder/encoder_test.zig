//! Tests for the DEFLATE encoder: every output decodes to its input through stdx's decoder at every
//! level; the output is the same whole and under seeded splits of input and output, with the state
//! moved between calls (invariants 5 and 12); after each flush the output so far decodes to the
//! input so far; and `encoded_len_max` holds on input that does not compress.

const std = @import("std");
const testing = std.testing;
const codec = @import("codec");
const platform = @import("platform");
const constants = @import("../constants.zig");
const decoder = @import("../decoder/decoder.zig");
const encoder_module = @import("encoder.zig");

const levels = constants.encoder_levels;

/// The most octets a test encodes, 150 KiB: past two slides of the window.
pub const input_len_max = 153_600;

/// The longest run of one kind in mixed input, and the kinds a mixed input mixes.
const run_len_max = 2000;
const mixed_kinds = 3;

/// The kinds of input: words from a small vocabulary, random octets, zeros, and the three mixed.
const Kind = enum { words, random, zeros, mixed };

/// Fills `input` with `kind`, drawn from `seed`.
fn fill(input: []u8, kind: Kind, seed: u64) void {
    var generator = codec.testing.split.Generator.init(seed);
    var index: usize = 0;
    for (0..input.len) |_| {
        if (index == input.len) break;
        const part = if (kind == .mixed) @as(Kind, @fromBackingInt(@intCast(generator.below(mixed_kinds)))) else kind;
        const run = input[index..][0..@min(input.len - index, 1 + generator.below(run_len_max))];
        switch (part) {
            .words => write_words(run, &generator),
            .random => for (run) |*octet| {
                octet.* = @truncate(generator.next());
            },
            .zeros => @memset(run, 0),
            .mixed => unreachable,
        }
        index += run.len;
    }
}

fn write_words(target: []u8, generator: *codec.testing.split.Generator) void {
    const words = [_][]const u8{ "the ", "stream ", "encoder ", "window ", "of ", "a ", "match ", "block ", "octets ", "and " };
    var at: usize = 0;
    for (0..target.len) |_| {
        if (at == target.len) break;
        const word = words[generator.below(words.len)];
        const len = @min(word.len, target.len - at);
        @memcpy(target[at..][0..len], word[0..len]);
        at += len;
    }
}

/// Decodes `stream` with stdx's decoder and requires `expected` and the stream's end at its last
/// octet.
pub fn expect_decodes_to(stream: []const u8, expected: []const u8) !void {
    var output: [input_len_max + 1]u8 = undefined;
    var state: decoder.Decoder = undefined;
    state.init(platform.CpuFeatures.detect());
    const whole = try state.decode_all(stream, &output);
    try testing.expectEqual(stream.len, whole.consumed);
    try testing.expectEqualSlices(u8, expected, output[0..whole.written]);
}

/// The encoded length of `input` at `level`, written into `output`.
pub fn encode_whole(comptime level: u4, input: []const u8, output: []u8) !usize {
    const Encoder = encoder_module.Encoder(.{ .level = level });
    var state: Encoder = undefined;
    state.init(.{});
    return state.encode_all(input, output);
}

test "every level's output decodes to its input, within encoded_len_max" {
    var input: [input_len_max]u8 = undefined;
    var output: [input_len_max + 1024]u8 = undefined;
    const lens = [_]usize{ 0, 1, 5, 300, 20_000, 70_000, input_len_max };
    inline for (levels) |level| {
        const Encoder = encoder_module.Encoder(.{ .level = level });
        for (std.enums.values(Kind)) |kind| {
            for (lens, 0..) |len, seed| {
                // Level 9's long chains make word input slow in a Debug build, so it takes less.
                const taken = if (level == 9 and kind == .words) @min(len, 20_000) else len;
                fill(input[0..taken], kind, seed);
                const written = try encode_whole(level, input[0..taken], &output);
                try testing.expect(written <= Encoder.encoded_len_max(taken));
                try expect_decodes_to(output[0..written], input[0..taken]);
            }
        }
    }
}

fn Step(comptime level: u4) type {
    return struct {
        const Encoder = encoder_module.Encoder(.{ .level = level });
        fn step(state: *Encoder, input: []const u8, output: []u8, flush: codec.Flush) codec.Progress {
            return state.encode(input, output, flush);
        }
    };
}

test "every split of input and output gives the same octets, the state moved between calls" {
    var input: [80 * 1024]u8 = undefined;
    fill(&input, .mixed, 3);
    var whole: [input.len + 1024]u8 = undefined;
    var split: [whole.len]u8 = undefined;
    inline for (levels) |level| {
        const S = Step(level);
        const whole_len = try encode_whole(level, &input, &whole);
        for (0..8) |seed| {
            var states: [codec.testing.split.state_slots]S.Encoder = undefined;
            states[0].init(.{});
            const outcome = try codec.testing.split.drive_encoder(S.Encoder, &states, S.step, &input, &split, &.{}, seed);
            try testing.expectEqual(.done, outcome.status);
            try testing.expectEqual(input.len, outcome.consumed);
            try testing.expectEqualSlices(u8, whole[0..whole_len], split[0..outcome.written]);
        }
    }
}

test "after each flush the output so far decodes to the input so far, and splits agree" {
    var input: [70 * 1024]u8 = undefined;
    fill(&input, .mixed, 5);
    const points = [_]usize{ 0, 1, 1000, 1000, 40_000, 66_000 };
    inline for (levels) |level| {
        const S = Step(level);
        var state: S.Encoder = undefined;
        state.init(.{});
        var output: [input.len + 1024]u8 = undefined;
        var written: usize = 0;
        var consumed: usize = 0;
        for (points) |point| {
            const progress = state.encode(input[consumed..point], output[written..], .flush);
            try testing.expectEqual(.needs_input, progress.status);
            consumed += progress.consumed;
            written += progress.written;
            try expect_prefix_decodes(output[0..written], input[0..point]);
        }
        const last = state.encode(input[consumed..], output[written..], .finish);
        try testing.expectEqual(.done, last.status);
        written += last.written;
        try expect_decodes_to(output[0..written], &input);
        for (0..4) |seed| {
            var states: [codec.testing.split.state_slots]S.Encoder = undefined;
            states[0].init(.{});
            var split: [output.len]u8 = undefined;
            const outcome = try codec.testing.split.drive_encoder(S.Encoder, &states, S.step, &input, &split, &points, seed);
            try testing.expectEqualSlices(u8, output[0..written], split[0..outcome.written]);
        }
    }
}

/// Requires the stream so far to decode to `expected` and to ask for more: a flush leaves the
/// stream open, on an octet boundary.
pub fn expect_prefix_decodes(stream: []const u8, expected: []const u8) !void {
    var output: [input_len_max]u8 = undefined;
    var state: decoder.Decoder = undefined;
    state.init(platform.CpuFeatures.detect());
    const progress = try state.decode(stream, &output);
    try testing.expectEqual(.needs_input, progress.status);
    try testing.expectEqualSlices(u8, expected, output[0..progress.written]);
}

test "encoded_len_max holds where short repeats keep stored blocks across the window's slides" {
    // Random octets with a short repeat now and then: each block prices stored but covers more
    // input than it has symbols, so the slides cut blocks where the symbol limit does not.
    var input: [input_len_max]u8 = undefined;
    fill(&input, .random, 13);
    var generator = codec.testing.split.Generator.init(13);
    var at: usize = repeat_start;
    for (0..input.len) |_| {
        if (at + repeat_len >= input.len) break;
        @memcpy(input[at..][0..repeat_len], input[at - repeat_distance ..][0..repeat_len]);
        at += repeat_gap_min + generator.below(repeat_gap_min);
    }
    var output: [input.len + 1024]u8 = undefined;
    inline for (levels) |level| {
        const written = try encode_whole(level, &input, &output);
        try testing.expect(written <= encoder_module.Encoder(.{ .level = level }).encoded_len_max(input.len));
        try expect_decodes_to(output[0..written], &input);
    }
}

test "encoded_len_max counts a block for every 4096 octets, three for each slide, and two more" {
    // Each block costs its octets stored and 42 bits at most: BFINAL, BTYPE, the pad to an octet,
    // LEN and NLEN (RFC 1951 §3.2.3 and §3.2.4). No input: 2 blocks, 84 bits, and the pad's octet.
    // 1 MiB at a level that checks its blocks: 256 blocks, 96 for its 32 slides at most, and 2.
    const Encoder = encoder_module.Encoder(.{ .level = 6 });
    try testing.expectEqual(@as(usize, 12), Encoder.encoded_len_max(0));
    try testing.expectEqual(@as(usize, (1 << 20) + 1860), Encoder.encoded_len_max(1 << 20));
    // Level 1 checks none: a block for every 16,384 octets, 64, one for each slide, and 2.
    const Greedy = encoder_module.Encoder(.{ .level = 1 });
    try testing.expectEqual(@as(usize, 12), Greedy.encoded_len_max(0));
    try testing.expectEqual(@as(usize, (1 << 20) + 516), Greedy.encoded_len_max(1 << 20));
}

/// The short repeats: where the first starts, the octets each copies, how far back, and the least
/// gap between two.
const repeat_start = 1000;
const repeat_len = 8;
const repeat_distance = 500;
const repeat_gap_min = 900;

test "an empty stream is one final fixed block holding end-of-block alone" {
    var output: [16]u8 = undefined;
    inline for (levels) |level| {
        const written = try encode_whole(level, "", &output);
        // BFINAL 1, BTYPE 01, then code 256, seven zeros (RFC 1951 §3.2.6): 0b00000011, 0.
        try testing.expectEqualSlices(u8, &.{ 0x03, 0x00 }, output[0..written]);
    }
}

test "encode_all names an output too small" {
    var input: [1000]u8 = undefined;
    fill(&input, .random, 9);
    var output: [100]u8 = undefined;
    inline for (levels) |level| try testing.expectError(error.NoSpaceLeft, encode_whole(level, &input, &output));
}

test "each level's output for a seeded input is the one recorded here" {
    // Any change to what the encoder decides changes these; a change meant to must record new ones.
    const recorded = [_]struct { usize, u64 }{
        .{ 49100, 0x36c0bead5df53163 },
        .{ 45802, 0xf897d0527da1bf39 },
        .{ 45760, 0x13e4b710b6220ab0 },
    };
    var input: [120 * 1024]u8 = undefined;
    fill(&input, .mixed, 11);
    var output: [input.len + 1024]u8 = undefined;
    inline for (levels, recorded) |level, expected| {
        const written = try encode_whole(level, &input, &output);
        try testing.expectEqual(expected[0], written);
        try testing.expectEqual(expected[1], std.hash.Wyhash.hash(0, output[0..written]));
    }
}

test "each level's output for two seeded letters, whose chains run long, is the one recorded here" {
    // Two letters make 16 strings of 4 octets, so the chains run long: level 9's cut searches here
    // read all `cut_candidates_max` links hundreds of times.
    const recorded = [_]struct { usize, u64 }{
        .{ 4690, 0x94914bcc05d2d58f },
        .{ 4133, 0x6b7e576607bb3749 },
        .{ 4029, 0xc14003575ca02bbc },
    };
    var input: [letters_len]u8 = undefined;
    var generator = codec.testing.split.Generator.init(17);
    for (&input) |*octet| octet.* = 'a' + @as(u8, @intCast(generator.below(letters)));
    var output: [input.len + 1024]u8 = undefined;
    inline for (levels, recorded) |level, expected| {
        const written = try encode_whole(level, &input, &output);
        try testing.expectEqual(expected[0], written);
        try testing.expectEqual(expected[1], std.hash.Wyhash.hash(0, output[0..written]));
    }
}

test "a candidate at encoder_distance_max is found, and one octet farther is out of reach" {
    // A pattern at position 1 (position 0 names no candidate), words, and the pattern again at
    // distance `encoder_distance_max`: the chain walk must reach it, and the match saves the
    // pattern's literals, which the words never hold. One more octet of words puts the copy one
    // octet too far. The copy ends the input, where the last positions' steps decide it. The
    // test runs again with `lookahead_min` octets of words after the copy, where the lazy loop
    // decides it.
    const pattern = "FARTHEST CANDIDATE 0123456789 QXZJ";
    const first = 1;
    const copy = first + constants.encoder_distance_max;
    var input: [copy + 1 + pattern.len + constants.lookahead_min]u8 = undefined;
    fill(&input, .words, 23);
    @memcpy(input[first..][0..pattern.len], pattern);
    var output: [input.len + 1024]u8 = undefined;
    inline for (levels) |level| {
        // The greedy level's one head may hold a colliding position instead.
        if (comptime constants.level(level).chains) {
            for ([_]usize{ 0, constants.lookahead_min }) |after| {
                var reachable = input;
                @memcpy(reachable[copy..][0..pattern.len], pattern);
                const at_max = try encode_whole(level, reachable[0 .. copy + pattern.len + after], &output);
                var farther = input;
                @memcpy(farther[copy + 1 ..][0..pattern.len], pattern);
                const beyond = try encode_whole(level, farther[0 .. copy + 1 + pattern.len + after], &output);
                try testing.expect(at_max + pattern.len / 2 < beyond);
            }
        }
    }
}

/// The octets of the seeded letters the second recorded output encodes, and how many letters.
const letters_len = 24_576;
const letters = 2;

test "each level's output for seeded DNA, whose literals cost two bits, is the one recorded here" {
    // Four letters, with stretches copied from earlier ones: after the first block, levels 6 and 9
    // price their matches and walk `cheap_candidates_max` candidates (decision 42).
    const recorded = [_]struct { usize, u64 }{
        .{ 30766, 0xde3d5a5c996f8b6a },
        .{ 27662, 0xfe555577f20da3a6 },
        .{ 24878, 0xc1d3d41b9c59d19e },
    };
    var input: [dna_len]u8 = undefined;
    fill_dna(&input, 29);
    var output: [input.len + 1024]u8 = undefined;
    inline for (levels, recorded) |level, expected| {
        const written = try encode_whole(level, &input, &output);
        try expect_decodes_to(output[0..written], &input);
        try testing.expectEqual(expected[0], written);
        try testing.expectEqual(expected[1], std.hash.Wyhash.hash(0, output[0..written]));
    }
}

test "a state that encoded DNA encodes the next stream as a fresh one does" {
    // The DNA's last blocks leave the prices of decision 42 set; `init` must clear them.
    var dna: [dna_len]u8 = undefined;
    fill_dna(&dna, 31);
    var input: [16 * 1024]u8 = undefined;
    fill(&input, .mixed, 37);
    var output: [dna_len + 1024]u8 = undefined;
    var fresh: [input.len + 1024]u8 = undefined;
    inline for (levels) |level| {
        const Encoder = encoder_module.Encoder(.{ .level = level });
        var state: Encoder = undefined;
        state.init(.{});
        _ = try state.encode_all(&dna, &output);
        state.init(.{});
        const written = try state.encode_all(&input, &output);
        const expected = try encode_whole(level, &input, &fresh);
        try testing.expectEqualSlices(u8, fresh[0..expected], output[0..written]);
    }
}

/// The octets of seeded DNA the third recorded output encodes: blocks enough for the prices of
/// decision 42 to take hold.
const dna_len = 98_304;
/// Each stretch of DNA's length, `dna_stretch_min` and up to `dna_stretch_span` more, and how far
/// back a copied stretch starts.
const dna_stretch_min = 8;
const dna_stretch_span = 64;
const dna_reach = 30_000;
/// A stretch of DNA is a copy one time in this many.
const dna_copy_odds = 2;

/// Fills `input` with stretches of four letters, each fresh or, half the time, a copy of an earlier
/// stretch with one letter changed, as DNA repeats itself.
fn fill_dna(input: []u8, seed: u64) void {
    const dna_letters = "acgt";
    var generator = codec.testing.split.Generator.init(seed);
    var at: usize = 0;
    for (0..input.len) |_| {
        if (at == input.len) break;
        const run = input[at..][0..@min(input.len - at, dna_stretch_min + generator.below(dna_stretch_span))];
        if (at > dna_reach and generator.below(dna_copy_odds) == 0) {
            const from = at - 1 - generator.below(dna_reach);
            for (run, from..) |*octet, earlier| octet.* = input[earlier];
            run[generator.below(run.len)] = dna_letters[generator.below(dna_letters.len)];
        } else {
            for (run) |*octet| octet.* = dna_letters[generator.below(dna_letters.len)];
        }
        at += run.len;
    }
}

test "a stream that ends or flushes as the window fills gives the same octets under every split" {
    // The input fills the window exactly at `encoder_window_len` octets, and at every
    // `window_len` after. A caller that gives those octets with `none` and then finishes or
    // flushes with an empty call gets the octets of one call (invariant 5).
    var input: [window_full_lens[window_full_lens.len - 1]]u8 = undefined;
    fill(&input, .mixed, 19);
    inline for (levels) |level| {
        for (window_full_lens) |len| try expect_empty_finish_agrees(level, input[0..len]);
        try expect_flush_splits_agree(level, &input, window_full_lens[0]);
    }
}

/// The lengths at which the input fills the window: the first fill, and the fill after a slide.
const window_full_lens = [_]usize{ constants.encoder_window_len, constants.encoder_window_len + constants.window_len };

/// Room for the stream of the longest input there with one flush in it. The flush adds at most two
/// blocks' headers, the block it cuts short and its empty stored block, which an empty stream's
/// `encoded_len_max` counts.
const window_full_output_len = encoder_module.Encoder(.{}).encoded_len_max(window_full_lens[window_full_lens.len - 1]) +
    encoder_module.Encoder(.{}).encoded_len_max(0);

/// Requires `input` given with `none`, then an empty `finish`, to encode as `encode_all` does.
fn expect_empty_finish_agrees(comptime level: u4, input: []const u8) !void {
    var whole: [window_full_output_len]u8 = undefined;
    const whole_len = try encode_whole(level, input, &whole);
    var split: [whole.len]u8 = undefined;
    var state: Step(level).Encoder = undefined;
    state.init(.{});
    const given = state.encode(input, &split, .none);
    const last = state.encode("", split[given.written..], .finish);
    try testing.expectEqual(.done, last.status);
    try testing.expectEqualSlices(u8, whole[0..whole_len], split[0 .. given.written + last.written]);
}

/// Requires every seeded split with a flush at `point` to encode as a flush carried by the call
/// that gives the octets before it.
fn expect_flush_splits_agree(comptime level: u4, input: []const u8, point: usize) !void {
    const S = Step(level);
    var carried: [window_full_output_len]u8 = undefined;
    var state: S.Encoder = undefined;
    state.init(.{});
    const first = state.encode(input[0..point], &carried, .flush);
    const last = state.encode(input[point..], carried[first.written..], .finish);
    try testing.expectEqual(.done, last.status);
    const carried_len = first.written + last.written;
    for (0..flush_split_seeds) |seed| {
        var states: [codec.testing.split.state_slots]S.Encoder = undefined;
        states[0].init(.{});
        var split: [carried.len]u8 = undefined;
        const outcome = try codec.testing.split.drive_encoder(S.Encoder, &states, S.step, input, &split, &.{point}, seed);
        try testing.expectEqualSlices(u8, carried[0..carried_len], split[0..outcome.written]);
    }
}

/// The seeded splits the flush at a full window is driven under.
const flush_split_seeds = 8;
