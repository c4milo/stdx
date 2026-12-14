//! Tests of claims R2 to R5 with the host's CPU features (decision 86): a searcher whose literals
//! search `avx2_lanes` octets a step, where the host has AVX2, gives what the matcher gives.
const std = @import("std");
const testing = std.testing;
const codec = @import("codec");
const platform = @import("platform");
const searcher_test = @import("searcher_test.zig");
const Fixture = searcher_test.Fixture;
const literal_test = @import("searcher_literal_test.zig");
const suffix_test = @import("searcher_suffix_test.zig");
const has_kernels = @import("../literal.zig").has_kernels;
const constants = @import("../constants.zig");
const Matches = @import("searcher.zig").Matches;
const Span = @import("../matcher.zig").Span;
const fuzz_input = @import("fuzz_input");

/// The texts a test draws for each pattern, and the seed it draws them from.
const texts_per_pattern = 4;
const seed = 0x3A1D;

/// Requires the searcher, with `features`, to give what the matcher gives for each pattern over
/// texts drawn from `alphabet`, and its literals to search as wide as the features allow.
fn expect_agree_wide(fixture: *Fixture, features: platform.CpuFeatures, patterns: []const []const u8, alphabet: []const u8) !void {
    var generator = codec.testing.split.Generator.init(seed);
    var haystack: [literal_test.haystack_len]u8 = undefined;
    const wide = has_kernels and features.avx2;
    const ssse3 = has_kernels and features.ssse3 and !features.avx2;
    for (patterns) |pattern| {
        try fixture.init(pattern, 0);
        try fixture.init(pattern, searcher_test.cache_sizes(&fixture.program).most);
        if (fixture.searcher.forward.literal) |literal| try testing.expectEqual(wide, literal.wide);
        if (fixture.searcher.forward.literals) |set| {
            try testing.expectEqual(wide, set.wide);
            try testing.expectEqual(ssse3, set.ssse3);
        }
        if (fixture.searcher.suffix) |suffix| try testing.expectEqual(wide, suffix.wide);
        for (0..texts_per_pattern) |_| {
            for (&haystack) |*octet| octet.* = alphabet[generator.below(alphabet.len)];
            try fixture.expect_agree_everywhere(&haystack);
        }
    }
}

test "a searcher with the host's features gives what the matcher gives, for each claim's patterns" {
    var fixture: Fixture = .{ .features = platform.CpuFeatures.detect() };
    try expect_agree_wide(&fixture, fixture.features, &literal_test.patterns, literal_test.alphabet);
    try expect_agree_wide(&fixture, fixture.features, &literal_test.looks_patterns, literal_test.looks_alphabet);
    try expect_agree_wide(&fixture, fixture.features, &literal_test.folds_patterns, literal_test.folds_alphabet);
    try expect_agree_wide(&fixture, fixture.features, &literal_test.sets_patterns, literal_test.sets_alphabet);
    var suffixes: [suffix_test.suffix_cases.len][]const u8 = undefined;
    for (&suffixes, suffix_test.suffix_cases) |*pattern, case| pattern.* = case.pattern;
    try expect_agree_wide(&fixture, fixture.features, &suffixes, suffix_test.alphabet);
}

/// Sets of `teddy_count_min` literals and more, which SSSE3's Teddy searches.
const teddy_sets = [_][]const u8{ "Abraham|Isaac|Jacob|Joseph", "Ab|Is|Ja|Jo|Mo|Aa|Da|Sa", "(?:Ab|Is|Ja|Jo)[a-z]" };

test "a searcher with SSSE3 and no AVX2, as an older CPU has, gives what the matcher gives for sets" {
    if (!(has_kernels and platform.CpuFeatures.detect().ssse3)) return error.SkipZigTest;
    var fixture: Fixture = .{ .features = .{ .ssse3 = true } };
    try expect_agree_wide(&fixture, fixture.features, &literal_test.sets_patterns, literal_test.sets_alphabet);
    try expect_agree_wide(&fixture, fixture.features, &teddy_sets, literal_test.sets_alphabet);
}

/// The octets of the text below, which holds more places of its literal than one search finds,
/// and more octets than a search takes by its own steps.
const places_text_len = 2048;

/// The seed of that text, and the matches before the test moves the position back.
const places_seed = 0x9A1A;
const places_before_move = 2;

/// Requires the matches of `Pha` over a long text, with `features`, to be its places, and a moved
/// position to find them anew.
fn expect_places(features: platform.CpuFeatures) !void {
    var fixture: Fixture = .{ .features = features };
    try fixture.init("Pha", searcher_test.cache_words_max);
    var generator = codec.testing.split.Generator.init(places_seed);
    var text: [places_text_len]u8 = undefined;
    for (&text) |*octet| octet.* = "Phax"[generator.below("Phax".len)];
    var matches: Matches = .{ .searcher = &fixture.searcher, .haystack = &text };
    var at: usize = 0;
    // Each turn gives one place, at most one for each octet.
    for (0..text.len + 1) |_| {
        const place = std.mem.indexOfPos(u8, &text, at, "Pha") orelse break;
        try testing.expectEqual(@as(?Span, .{ .start = place, .end = place + "Pha".len }), matches.next());
        at = place + "Pha".len;
    }
    try testing.expectEqual(@as(?Span, null), matches.next());
    matches = .{ .searcher = &fixture.searcher, .haystack = &text };
    const first = matches.next().?;
    for (1..places_before_move) |_| _ = matches.next().?;
    // Where the variant object searches, one search found the places of both matches and more.
    if (fixture.searcher.exact.?.takes_places(text.len, 0)) {
        try testing.expectEqual(@as(u8, constants.literal_places_max), matches.places_len);
        try testing.expectEqual(@as(u8, places_before_move), matches.places_next);
    }
    // A caller that moves `position` back gets the places from there, and none the search kept.
    matches.position = first.start;
    try testing.expectEqual(@as(?Span, first), matches.next());
}

test "the matches of a literal over a long text are its places, with the host's features and none" {
    try expect_places(.{});
    try expect_places(platform.CpuFeatures.detect());
}

/// The octets before the text's end where the count below starts a second time.
const places_moved_back = 700;

/// Requires the count of `Pha` over a long text, with `features`, to be the number of matches
/// `next` gives, from the text's start and from a position the caller moved.
fn expect_count(features: platform.CpuFeatures) !void {
    var fixture: Fixture = .{ .features = features };
    try fixture.init("Pha", searcher_test.cache_words_max);
    var generator = codec.testing.split.Generator.init(places_seed);
    var text: [places_text_len]u8 = undefined;
    for (&text) |*octet| octet.* = "Phax"[generator.below("Phax".len)];
    for ([_]usize{ 0, places_text_len - places_moved_back }) |from| {
        var walk: Matches = .{ .searcher = &fixture.searcher, .haystack = &text, .position = from };
        var nexts: u64 = 0;
        var last: ?Span = null;
        // Each turn gives one match, at most one for each octet.
        for (0..text.len + 1) |_| {
            last = walk.next() orelse break;
            nexts += 1;
        }
        var matches: Matches = .{ .searcher = &fixture.searcher, .haystack = &text, .position = from };
        try testing.expectEqual(nexts, matches.count());
        try testing.expectEqual(@as(?usize, @intCast(last.?.end)), matches.last_end);
        // The count takes no walk of `next`, which would leave `places_at` past the last place.
        try testing.expectEqual(@as(usize, 0), matches.places_at);
        try testing.expectEqual(@as(?Span, null), matches.next());
    }
    // A text with no place counts none, and leaves `last_end` as it was.
    const none = fuzz_input.repeat("x", places_moved_back);
    var matches: Matches = .{ .searcher = &fixture.searcher, .haystack = none };
    try testing.expectEqual(@as(u64, 0), matches.count());
    try testing.expectEqual(@as(?usize, null), matches.last_end);
}

test "the count of a literal's matches is the matches next gives, with the host's features and none" {
    try expect_count(.{});
    try expect_count(platform.CpuFeatures.detect());
}
