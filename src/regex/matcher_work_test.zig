//! `Matcher.work`, and invariant 18's check of it: the work of a search stays under a constant
//! times the program's instructions for each octet, on the patterns the papers name as a
//! backtracking matcher's worst cases (decision 86).
const std = @import("std");
const testing = std.testing;
const codec = @import("codec");
const generate = @import("generate_test.zig");
const matcher_test = @import("matcher_test.zig");
const matcher_file = @import("matcher.zig");

/// The instructions a position's threads try at most, for each instruction of the program: one
/// try from a seed or the stack, one from the instruction before it, and one that finds it
/// visited. Then each thread reads the position's octet once.
const tries_per_instruction = 4;

/// The slots that one unit copies.
const slots_per_unit = 8;

/// The texts' lengths: the shortest, and each of the others twice the one before, so a count
/// that grows faster than the text shows.
const text_len_min = 64;
const text_len_max = 512;

const Worst = struct {
    pattern: []const u8,
    /// The octet the text repeats. No text holds a match, so the search reads all of it.
    octet: u8,
};

const worst = [_]Worst{
    // Cox (2007): a backtracking matcher takes 2^n steps on a?^n a^n over a^n.
    .{ .pattern = "(a?){24}a{24}b", .octet = 'a' },
    // Nested quantifiers, the shape of Staicu and Pradel's (a+)+b.
    .{ .pattern = "(a+)+b", .octet = 'a' },
    .{ .pattern = "(a*)*b", .octet = 'a' },
    .{ .pattern = "(a|aa)+b", .octet = 'a' },
    .{ .pattern = "(a|a?)+b", .octet = 'a' },
    .{ .pattern = "(x+x+)+y", .octet = 'x' },
    // The shape of Cloudflare's pattern of 2 July 2019.
    .{ .pattern = "(?:.*=.*)+;", .octet = 'x' },
    // The shape of Stack Overflow's pattern of 20 July 2016: quadratic in a backtracking matcher.
    .{ .pattern = "\\s+$", .octet = ' ' },
    .{ .pattern = "^(\\w+\\s?)*$", .octet = 'a' },
};

/// The most work of a search of `text_len` octets: each octet, and the text's end.
fn work_bound(fixture: *const matcher_test.Fixture, text_len: usize) u64 {
    const per_octet = @as(u64, tries_per_instruction) * fixture.program.forward_nodes + 1;
    const threads_max = @as(u64, fixture.program.forward_nodes) + 1;
    return (text_len + 1) * (per_octet + threads_max * (fixture.matcher.slots_len / slots_per_unit));
}

/// The work of one search of the whole text, from any octet on.
fn work_of(fixture: *matcher_test.Fixture, text: []const u8) u64 {
    const before = fixture.matcher.work;
    fixture.matcher.start(null, 0);
    _ = fixture.matcher.search(text, .last);
    return fixture.matcher.work - before;
}

fn search_work(fixture: *matcher_test.Fixture, text: []const u8) !u64 {
    const work = work_of(fixture, text);
    try testing.expect(fixture.matcher.finished);
    try testing.expectEqual(text.len, fixture.matcher.position);
    return work;
}

test "the matcher's work for each octet stays under four tries for each instruction" {
    var fixture: matcher_test.Fixture = .{};
    var text: [text_len_max + 1]u8 = undefined;
    for (worst) |case| {
        try fixture.init(case.pattern, .{ .captures = .groups });
        @memset(&text, case.octet);
        // A last octet that no pattern here takes, so no text ends in a match.
        var len: usize = text_len_min;
        while (len <= text_len_max) : (len += len) {
            text[len] = '!';
            const work = try search_work(&fixture, text[0 .. len + 1]);
            try testing.expect(work <= work_bound(&fixture, len + 1));
            try testing.expect(work >= len);
            text[len] = case.octet;
        }
    }
}

test "the matcher's work on twice the text is at most twice the work, and a constant" {
    var fixture: matcher_test.Fixture = .{};
    var text: [text_len_max]u8 = undefined;
    for (worst) |case| {
        try fixture.init(case.pattern, .{ .captures = .groups });
        @memset(&text, case.octet);
        var before = try search_work(&fixture, text[0..text_len_min]);
        var len: usize = text_len_min + text_len_min;
        while (len <= text_len_max) : (len += len) {
            const work = try search_work(&fixture, text[0..len]);
            const slack = tries_per_instruction * fixture.program.forward_len;
            try testing.expect(work <= before + before + slack);
            before = work;
        }
    }
}

/// A search whose work is counted by hand.
const Counted = struct { pattern: []const u8, text: []const u8, work: u64, options: matcher_file.Options = .{} };

/// What a match tries at its start, and after its `a`: a `save`, and the range or the `match` after it.
const tries = 2;

/// What `(?:a?|b?)c` tries at a match's start: the `save`, the `split` of the two alternatives, the
/// `split` and the range of each one, the range of `c`, and that range again from the second one.
const tries_two_paths = 8;

/// What `()()()a` tries at a match's start: the first `save`, two `save` and a `jump` for each of the
/// three groups, and the range.
const tries_groups = 11;

const counted = [_]Counted{
    // The end of the text tries the start's `save` and the range after it.
    .{ .pattern = "a", .text = "", .work = tries },
    // Two paths reach the range of `c`, and each one is a try.
    .{ .pattern = "(?:a?|b?)c", .text = "", .work = tries_two_paths },
    // Each octet tries the two again, is given to one thread, and is taken.
    .{ .pattern = "a", .text = "b", .work = tries + 1 + 1 + tries },
    .{ .pattern = "a", .text = "bb", .work = tries + (1 + 1 + tries) + (1 + 1 + tries) },
    // The octet after the match tries the second `save` and `match`, and is not taken.
    .{ .pattern = "a", .text = "ab", .work = tries + 1 + 1 + tries },
    // No start past the first octet: the search ends once no thread is left.
    .{ .pattern = "a", .text = "bbbb", .work = tries + 1 + 1, .options = .{ .anchored = true } },
    // Four groups with the whole match are 8 slots: one unit for the thread, and one for the start.
    .{ .pattern = "()()()a", .text = "", .work = tries_groups + 1 + 1, .options = .{ .captures = .groups } },
    .{ .pattern = "()()()a", .text = "b", .work = (tries_groups + 1 + 1) + (1 + 1) + (tries_groups + 1 + 1), .options = .{ .captures = .groups } },
    // A search for the span alone copies too few slots to count.
    .{ .pattern = "()()()a", .text = "", .work = tries_groups },
    // No match starts before the second octet of a character, which is given to no thread.
    .{ .pattern = "a", .text = "\xC3\xA9", .work = tries + 1 + 1 + 1 + tries },
};

test "the work is one for each octet, each thread given one and each instruction tried" {
    var fixture: matcher_test.Fixture = .{};
    for (counted) |case| {
        try fixture.init(case.pattern, case.options);
        try testing.expectEqual(0, fixture.matcher.work);
        try testing.expectEqual(case.work, work_of(&fixture, case.text));
        // A second search adds to the first.
        try testing.expectEqual(case.work, work_of(&fixture, case.text));
        try testing.expectEqual(case.work + case.work, fixture.matcher.work);
    }
}

/// How many patterns are drawn, the texts of each and the splits of each text. One pattern in
/// `anchored_one_in` is anchored.
const generated_patterns = 600;
const texts_per_pattern = 4;
const splits_per_text = 4;
const anchored_one_in = 4;
const piece_len_max = 8;

/// The work of one search of the text, given in pieces that a seed draws, some of them empty.
fn split_work(fixture: *matcher_test.Fixture, generator: *codec.testing.split.Generator, text: []const u8) u64 {
    const before = fixture.matcher.work;
    fixture.matcher.start(null, 0);
    var rest = text;
    while (rest.len > 0) {
        const piece = rest[0..@intCast(generator.below(@min(rest.len, piece_len_max) + 1))];
        rest = rest[piece.len..];
        if (fixture.matcher.search(piece, .more).status != .needs_input) return fixture.matcher.work - before;
    }
    _ = fixture.matcher.search("", .last);
    return fixture.matcher.work - before;
}

test "the work is the same however the text is split, and under the bound, for generated patterns" {
    var fixture: matcher_test.Fixture = .{};
    var generator = codec.testing.split.Generator.init(0x3073);
    var pattern_buffer: [generate.pattern_len_max]u8 = undefined;
    var text_buffer: [generate.text_len_max]u8 = undefined;
    for (0..generated_patterns) |round| {
        const pattern = generate.pattern(&generator, &pattern_buffer);
        const captures: matcher_file.Captures = std.enums.values(matcher_file.Captures)[round % std.enums.values(matcher_file.Captures).len];
        try fixture.init(pattern, .{ .captures = captures, .anchored = generator.below(anchored_one_in) == 0 });
        for (0..texts_per_pattern) |_| {
            const text = generate.text(&generator, &text_buffer);
            const whole = work_of(&fixture, text);
            try testing.expect(whole <= work_bound(&fixture, text.len));
            for (0..splits_per_text) |_| try testing.expectEqual(whole, split_work(&fixture, &generator, text));
        }
    }
}
