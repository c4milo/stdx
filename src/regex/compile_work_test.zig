//! `Diagnostics.work` and `Options.work_max`: what `compile` counts, and where it stops.
const std = @import("std");
const testing = std.testing;
const codec = @import("codec");
const constants = @import("constants.zig");
const compiler = @import("compile.zig");
const errors = @import("errors.zig");
const generate = @import("generate_test.zig");
const program_file = @import("program.zig");
const set_file = @import("scalar_set.zig");
const utf8_ranges = @import("utf8_ranges.zig");
const unicode = @import("unicode");
const ScalarRange = utf8_ranges.ScalarRange;
const Instruction = program_file.Instruction;
const Program = program_file.Program;

const storage_len = 16_384;

/// A pattern, its program's storage, and what `compile` said of it.
const Compiled = struct {
    storage: [storage_len]Instruction = undefined,
    diagnostics: compiler.Diagnostics = .{},

    fn compile(compiled: *Compiled, pattern: []const u8, reverse: bool, work_max: u64) errors.Error!Program {
        return compiler.compile(pattern, .{ .reverse = reverse, .work_max = work_max, .diagnostics = &compiled.diagnostics }, &compiled.storage);
    }

    fn work_of(compiled: *Compiled, pattern: []const u8, reverse: bool) !u64 {
        _ = try compiled.compile(pattern, reverse, std.math.maxInt(u64));
        return compiled.diagnostics.work;
    }
};

/// The two `save` of the whole match, and `match`.
const whole_match_len = 3;

test "the work is one for each byte read and each instruction written, dropped ones too" {
    var compiled: Compiled = .{};
    // The empty pattern is one `jump`.
    try testing.expectEqual(1 + whole_match_len, try compiled.work_of("", false));
    try testing.expectEqual("abc".len + "abc".len + whole_match_len, try compiled.work_of("abc", false));
    // The reverse program reads the pattern again, and holds no `save`.
    try testing.expectEqual(4 * "abc".len + whole_match_len + 1, try compiled.work_of("abc", true));
    try testing.expectEqual("a{9}".len + 9 + whole_match_len, try compiled.work_of("a{9}", false));
    // Nine copies of `a`, and the `jump` that takes their place.
    try testing.expectEqual("(?:a{9}){0}".len + 9 + 1 + whole_match_len, try compiled.work_of("(?:a{9}){0}", false));
    // The third name is compared with two names, and the second with one.
    const groups = "(?<a>)(?<b>)(?<c>)";
    // Each group is a `jump` and two `save`.
    try testing.expectEqual(groups.len + 1 + 2 + 3 * 3 + whole_match_len, try compiled.work_of(groups, false));
}

test "a set counts each range it puts in order, negates or matches without case" {
    var ranges: [constants.class_ranges_small]ScalarRange = undefined;
    var set = set_file.ScalarSet.init(&ranges);
    try set.add_ranges(&.{ .{ .lo = 'x', .hi = 'z' }, .{ .lo = '0', .hi = '9' } }, false);
    try testing.expectEqual(2, set.take_work());
    try testing.expectEqual(0, set.take_work());
    set.normalize();
    try testing.expectEqual(2, set.take_work());
    try set.negate();
    try testing.expectEqual(2, set.take_work());
    set.len = 0;
    try set.add_folded('a', 'a', true);
    // The first pass reads `a` and its image `A`, and puts the two in order. The second reads both, and
    // the image of each, and finds nothing new.
    try testing.expectEqual((1 + 1 + 2) + (2 + 2), set.take_work());
}

test "a class adds the ranges it goes through" {
    var compiled: Compiled = .{};
    const digit = try compiled.work_of("[\\d]", false);
    // One range for `\d`, one instruction for its range.
    try testing.expectEqual("[\\d]".len + 1 + 1 + whole_match_len, digit);
    try testing.expectEqual("\\d".len + 1 + 1 + whole_match_len, try compiled.work_of("\\d", false));
    // Negation goes through the range again. `[^\d]` is a node of the two ranges of ASCII and of UTF-8's sequences.
    try testing.expect(try compiled.work_of("[^\\d]", false) > digit);
    // Folding goes through each range of Any and each image, and leaves one range.
    const any = try compiled.work_of("(?i)[\\p{Any}]", false);
    const twice = try compiled.work_of("(?i)[\\p{Any}\\p{Any}]", false);
    try testing.expect(any > 300);
    try testing.expect(twice - any > 300);
    // The README and decision 86 state this number.
    try testing.expectEqual(6_308, try compiled.work_of("\\pL", false));
}

test "a class of many ranges adds its tables, the bytes of its UTF-8, and the sort of a reverse program" {
    var compiled: Compiled = .{};
    const pattern = "\\p{Greek}";
    const greek = unicode.property("Greek").?;
    var sequences: u64 = 0;
    var octets: u64 = 0;
    for (greek) |range| {
        var splitter = utf8_ranges.Splitter.init(range.lo, range.hi);
        while (splitter.next()) |sequence| {
            sequences += 1;
            octets += sequence.len;
        }
    }
    // The class is added to the set, and then put in order. The tables cost as much as 64 instructions.
    const pass = pattern.len + greek.len + greek.len + 64 + octets;
    const forward = try compiled.compile(pattern, false, std.math.maxInt(u64));
    try testing.expectEqual(pass + forward.instructions.len, compiled.diagnostics.work);
    const both = try compiled.compile(pattern, true, std.math.maxInt(u64));
    const sort = sequences * std.math.log2_int_ceil(u64, sequences);
    try testing.expectEqual(pass + pass + sort + both.instructions.len, compiled.diagnostics.work);
}

test "a class past the small set counts each byte of the pattern again" {
    var compiled: Compiled = .{};
    // The set of the first pass holds the ranges of `\p{Greek}`, and not those of `\pL`.
    const tail = "a" ** 100;
    for ([_][]const u8{ "\\p{Greek}", "\\pL" }, [_]u64{ 1, 2 }) |class, readings| {
        const alone = try compiled.work_of(class, false);
        var buffer: [128]u8 = undefined;
        const longer = try std.fmt.bufPrint(&buffer, "{s}{s}", .{ class, tail });
        try testing.expectEqual(alone + readings * tail.len + tail.len, try compiled.work_of(longer, false));
    }
}

test "a class that is too large keeps the work before its error" {
    var compiled: Compiled = .{};
    const other = unicode.property("C").?;
    const pattern = "[\\pC\\pC\\pC]";
    // The small set refuses the first item. The large set takes two items, and refuses the third.
    try testing.expectError(error.ClassTooLarge, compiled.compile(pattern, false, std.math.maxInt(u64)));
    try testing.expectEqual(2 * pattern.len + 4 * other.len, compiled.diagnostics.work);
}

test "a limit that ends between two readings of the pattern gives offset 0" {
    var compiled: Compiled = .{};
    for ([_][]const u8{ "abcdefgh", "ab\\p{Lu}" }) |pattern| {
        const forward = try compiled.work_of(pattern, false);
        try testing.expectError(error.WorkTooLarge, compiled.compile(pattern, true, forward));
        try testing.expectEqual(forward + pattern.len, compiled.diagnostics.work);
        try testing.expectEqual(0, compiled.diagnostics.offset);
    }
}

test "a compile stops at its first step past the limit" {
    var compiled: Compiled = .{};
    const pattern = "\\p{Greek}";
    const all = try compiled.work_of(pattern, true);
    var steps: u64 = 0;
    var limit: u64 = 0;
    while (limit < all) : (steps += 1) {
        try testing.expectError(error.WorkTooLarge, compiled.compile(pattern, true, limit));
        const stopped = compiled.diagnostics.work;
        try testing.expect(stopped > limit);
        // Every limit that the same step passes gives the same work.
        try testing.expectError(error.WorkTooLarge, compiled.compile(pattern, true, stopped - 1));
        try testing.expectEqual(stopped, compiled.diagnostics.work);
        limit = stopped;
    }
    try testing.expectEqual(all, limit);
    try testing.expect(steps > 100);
}

/// `(?:\pL\pL\pL){0}` over and over: each copy writes thousands of instructions and drops them, so the
/// program stays short and the storage limits nothing.
const slow_piece = "(?:\\pL\\pL\\pL){0}";
const slow_pieces = 40;
const slow = slow_piece ** slow_pieces;

test "a pattern that writes much and keeps little counts what it writes, and stops at the limit" {
    var compiled: Compiled = .{};
    const program = try compiled.compile(slow, true, std.math.maxInt(u64));
    const all = compiled.diagnostics.work;
    try testing.expect(program.instructions.len < 100);
    try testing.expect(all > 1_000_000);
    const limit = 100_000;
    try testing.expectError(error.WorkTooLarge, compiled.compile(slow, true, limit));
    try testing.expect(compiled.diagnostics.work > limit);
    // One step past the limit, and not the rest of the pattern.
    try testing.expect(compiled.diagnostics.work < limit + 10_000);
    // It stops at a `\pL`, in the middle of the pattern.
    try testing.expect(compiled.diagnostics.offset > 0 and compiled.diagnostics.offset < slow.len);
    try testing.expectStringStartsWith(slow[compiled.diagnostics.offset..], "\\pL");
}

test "a class of many items under (?i) stops at the limit too" {
    var compiled: Compiled = .{};
    const pattern = "(?i)[" ++ "\\p{Any}" ** 100 ++ "]";
    const limit = 5_000;
    try testing.expectError(error.WorkTooLarge, compiled.compile(pattern, false, limit));
    try testing.expect(compiled.diagnostics.work < limit + 5_000);
    try testing.expectEqual("(?i)".len, compiled.diagnostics.offset);
}

/// One literal more than `literal_set_max`, so many that `compile` writes them as a trie.
const words_count = constants.literal_set_max + 1;
const words = words: {
    @setEvalBranchQuota(constants.comptime_branch_quota);
    var text: []const u8 = "word";
    for (1..words_count) |index| text = text ++ std.fmt.comptimePrint("|word{d}", .{index});
    break :words text;
};

test "an alternation of literals counts the sort, and stops before it" {
    var compiled: Compiled = .{};
    // The literals are the pattern without its `|`. Each turn of the sort reads them once.
    const sort = (words.len - (words_count - 1)) * std.math.log2_int_ceil(u64, words_count);
    const program = try compiled.compile(words, false, std.math.maxInt(u64));
    try testing.expectEqual(words.len + sort + program.instructions.len, compiled.diagnostics.work);
    try testing.expectError(error.WorkTooLarge, compiled.compile(words, false, words.len));
    try testing.expectEqual(words.len + sort, compiled.diagnostics.work);
    try testing.expectEqual(0, compiled.diagnostics.offset);
}

test "a trie and a reverse class stop at the limit while they are written" {
    var compiled: Compiled = .{};
    for ([_][]const u8{ words, "\\pL" }) |pattern| {
        const limit = try compiled.work_of(pattern, true) - 40;
        try testing.expectError(error.WorkTooLarge, compiled.compile(pattern, true, limit));
        // One sequence of UTF-8 is the longest step there. A reverse class then tries one instruction more.
        try testing.expect(compiled.diagnostics.work <= limit + constants.utf8_len_max + 1);
    }
}

/// Requires the pattern to compile to the same program at its own work, and to stop under it.
fn expect_limited(compiled: *Compiled, limited: *Compiled, pattern: []const u8, reverse: bool) !void {
    const program = try compiled.compile(pattern, reverse, std.math.maxInt(u64));
    const all = compiled.diagnostics.work;
    try testing.expect(all >= pattern.len + program.instructions.len);
    const again = try limited.compile(pattern, reverse, all);
    try testing.expectEqual(all, limited.diagnostics.work);
    try testing.expectEqualSlices(Instruction, program.instructions, again.instructions);
    for ([_]u64{ 0, all >> 1, all - 1 }) |limit| {
        try testing.expectError(error.WorkTooLarge, limited.compile(pattern, reverse, limit));
        try testing.expect(limited.diagnostics.work > limit);
        try testing.expect(limited.diagnostics.offset <= pattern.len);
    }
}

test "a limit of the pattern's own work takes it, and any less gives WorkTooLarge" {
    var compiled: Compiled = .{};
    var limited: Compiled = .{};
    for ([_][]const u8{ "", "a", "\\pL", "[^\\p{Lu}]", "(?i)[\\pL\\pN]", "(?i)σ", "(a{2,5}|b)*?", ".", "[à-ÿ]" }) |pattern| {
        for ([_]bool{ false, true }) |reverse| try expect_limited(&compiled, &limited, pattern, reverse);
    }
    var generator = codec.testing.split.Generator.init(0xC057);
    var buffer: [generate.pattern_len_max]u8 = undefined;
    for (0..300) |round| try expect_limited(&compiled, &limited, generate.pattern(&generator, &buffer), round % 2 == 0);
}
