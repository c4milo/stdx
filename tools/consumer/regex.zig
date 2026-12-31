//! The example of src/regex/README.md for a pattern and a text that a program does not trust.
//! `zig build readme-check` runs it.

const std = @import("std");
const stdx = @import("stdx");

const regex = stdx.regex;

/// The instructions that a pattern may take.
const instructions_len = 256;

/// The bytes of the text between two reads of the work.
const piece_len = 256;

/// The work that one search may do.
const work_max = 100_000;

/// The longest text of the example.
const text_len = 4096;

/// Whether `text` holds a match. Reads the work after each piece of `piece_len` bytes but the last,
/// and gives `error.TooMuchWork` where it is past `limit`.
fn is_match(matcher: *regex.Matcher, text: []const u8, limit: u64) !bool {
    const before = matcher.work;
    matcher.start(null, 0);
    var rest = text;
    while (rest.len > piece_len) {
        const step = matcher.search(rest[0..piece_len], .more);
        if (step.status != .needs_input) return step.status == .match;
        if (matcher.work - before > limit) return error.TooMuchWork;
        rest = rest[piece_len..];
    }
    return matcher.search(rest, .last).status == .match;
}

/// `is_match` for a pattern, with a matcher of its own.
fn matches(gpa: std.mem.Allocator, pattern: []const u8, text: []const u8) !bool {
    var storage: [instructions_len]regex.Instruction = undefined;
    const program = try regex.compile(pattern, .{ .reverse = false }, &storage);
    const slots = regex.Matcher.slots_of(&program, .none);
    const memory = try gpa.alloc(u64, regex.Matcher.memory_len(program.forward_len, slots));
    defer gpa.free(memory);
    var matcher: regex.Matcher = undefined;
    matcher.init(&program, .{ .captures = .none }, memory);
    return is_match(&matcher, text, work_max);
}

pub fn main(init: std.process.Init) !void {
    const text: [text_len]u8 = @splat('a');
    if (!try matches(init.gpa, "a+$", &text)) return error.AnswerDiffers;
    if (try matches(init.gpa, "b", &text)) return error.AnswerDiffers;
    // This pattern takes about 195 units of work for each byte.
    if (matches(init.gpa, "(a?){24}a{24}b", &text) != error.TooMuchWork) return error.WorkIsNotLimited;
}
