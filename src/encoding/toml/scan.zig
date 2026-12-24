//! The loops that find where a key, a string or a comment ends, `constants.block_len` bytes at a
//! time.
//!
//! A block that passes the end of the document holds zeros there. A zero is a control character,
//! which each scan stops at, so no scan passes the end.

const std = @import("std");
const builtin = @import("builtin");
const assert = std.debug.assert;
const constants = @import("constants.zig");

const block_len = constants.block_len;
pub const Block = @Vector(block_len, u8);
const Lanes = @Vector(block_len, bool);

inline fn splat(byte: u8) Block {
    return @splat(byte);
}

/// The block that starts at `at`.
pub inline fn load(source: []const u8, at: usize) Block {
    if (source.len >= block_len and at <= source.len - block_len) return source[at..][0..block_len].*;
    return load_end(source, at);
}

/// The block that starts less than a block before the end, or at it. Two words that lie inside the
/// document hold its bytes, so it copies no byte alone but in a document shorter than a word.
fn load_end(source: []const u8, at: usize) Block {
    if (at >= source.len) return splat(0);
    const left = source.len - at;
    if (source.len < word_len or left >= block_len) return load_short(source[at..]);
    const last = std.mem.readInt(u64, source[source.len - word_len ..][0..word_len], .little);
    const words: [constants.block_words]u64 = if (left >= word_len) .{
        std.mem.readInt(u64, source[at..][0..word_len], .little),
        std.math.shr(u64, last, @bitSizeOf(u8) * (block_len - left)),
    } else .{ last >> @intCast(@bitSizeOf(u8) * (word_len - left)), 0 };
    return @bitCast([constants.block_words]u64{ std.mem.nativeToLittle(u64, words[0]), std.mem.nativeToLittle(u64, words[1]) });
}

fn load_short(end: []const u8) Block {
    var bytes: [block_len]u8 = @splat(0);
    for (bytes[0..end.len], end) |*byte, value| byte.* = value;
    return bytes;
}

const word_len = @sizeOf(u64);

/// The byte at `at`, or zero at the end.
pub inline fn byte_at(source: []const u8, at: usize) u8 {
    return if (at < source.len) source[at] else 0;
}

/// The first lane that holds, or `block_len` when none does.
inline fn first_lane(lanes: Lanes) usize {
    if (comptime builtin.cpu.arch == .aarch64) {
        // NEON gathers no bit for each lane. A narrowing shift leaves 4 bits for each.
        const bytes = @select(u8, lanes, splat(std.math.maxInt(u8)), splat(0));
        const halves: @Vector(block_len / @sizeOf(u16), u16) = @bitCast(bytes);
        const narrowed: @Vector(block_len / @sizeOf(u16), u8) = @truncate(halves >> @splat(constants.nibble_bits));
        const word: u64 = @bitCast(narrowed);
        return @ctz(word) / constants.nibble_bits;
    }
    if (comptime builtin.cpu.arch.endian() == .little) {
        const bits: std.meta.Int(.unsigned, block_len) = @bitCast(lanes);
        return @ctz(bits);
    }
    inline for (0..block_len) |lane| {
        if (lanes[lane]) return lane;
    }
    return block_len;
}

/// The bytes that start `block` and may stand in a bare key: letters, digits, `-` and `_`
/// (TOML §Keys).
pub inline fn bare_len(block: Block) usize {
    const letters = (block | splat(constants.lowercase_bit)) -% splat('a') <= splat('z' - 'a');
    const digits = block -% splat('0') <= splat('9' - '0');
    const others = (block == splat('-')) | (block == splat('_'));
    return first_lane(~(letters | digits | others));
}

/// Whether a string has one line or many (TOML §String).
pub const Form = enum { line, lines };

/// The bytes that start `block` and that a string between `quote` characters holds as they are.
/// Each control character ends them (TOML §String), but for the newline and the tab in a string of
/// many lines. A string of one line may hold a tab too, which is rare, so there it ends them.
pub inline fn plain_len(block: Block, comptime quote: u8, comptime form: Form) usize {
    const low = block < splat(' ');
    const others = if (form == .line) low else low & (block != splat('\n')) & (block != splat('\t'));
    const controls = others | (block == splat(std.ascii.control_code.del));
    const quotes = block == splat(quote);
    if (quote == '\'') return first_lane(controls | quotes);
    return first_lane(controls | quotes | (block == splat('\\')));
}

/// The first byte from `at` that `plain_len` stops at.
pub inline fn plain_end(source: []const u8, start: usize, comptime quote: u8, comptime form: Form) usize {
    var at = start;
    while (at < source.len) {
        const len = plain_len(load(source, at), quote, form);
        at += len;
        if (len < block_len) break;
    }
    return at;
}

/// The first byte from `at` that no comment holds, but for the tab, or the end (TOML §Comment).
pub inline fn comment_end(source: []const u8, start: usize) usize {
    var at = start;
    while (at < source.len) {
        const block = load(source, at);
        const controls = (block < splat(' ')) & (block != splat('\t'));
        const len = first_lane(controls | (block == splat(std.ascii.control_code.del)));
        at += len;
        if (len < block_len) break;
    }
    return at;
}

/// The first byte from `at` that is no space and no tab (TOML §Preliminaries).
pub inline fn space_end(source: []const u8, start: usize) usize {
    // Most often no space or one.
    const next = start + @intFromBool(byte_at(source, start) == ' ');
    return if (byte_at(source, next) > ' ') next else space_end_rest(source, next);
}

fn space_end_rest(source: []const u8, start: usize) usize {
    var at = start;
    while (at < source.len and (source[at] == ' ' or source[at] == '\t')) at += 1;
    return at;
}

/// `len` bytes that all are 255, and zeros after them, for each `len` below a block.
const keep_masks = blk: {
    var masks: [block_len + 1][block_len]u8 = @splat(@splat(0));
    for (&masks, 0..) |*mask, len| {
        for (mask[0..len]) |*byte| byte.* = std.math.maxInt(u8);
    }
    break :blk masks;
};

/// The first `len` bytes of `block`, and zeros after them.
pub inline fn first_bytes(block: Block, len: usize) Block {
    return block & @as(Block, keep_masks[len]);
}

/// The bytes of numbers, dates, times and booleans. Any other byte ends one.
const word_bytes = blk: {
    var bytes: [constants.byte_count]bool = @splat(false);
    for (&bytes, 0..) |*is_part, byte| {
        is_part.* = std.ascii.isAlphanumeric(byte);
    }
    for ("+-._:") |byte| bytes[byte] = true;
    break :blk bytes;
};

pub inline fn is_word(byte: u8) bool {
    return word_bytes[byte];
}

pub inline fn word_end(source: []const u8, start: usize) usize {
    var at = start;
    while (at < source.len and is_word(source[at])) at += 1;
    return at;
}

/// The digits that start `block`.
pub inline fn digits_len(block: Block) usize {
    return first_lane(block -% splat('0') > splat('9' - '0'));
}

/// Whether `block` starts with `pattern`, where `0` stands for any digit.
pub inline fn has_form(block: Block, comptime pattern: []const u8) bool {
    const form = comptime blk: {
        // What each byte may be: from `first`, and at most `span` more.
        var first: [block_len]u8 = @splat(0);
        var span: [block_len]u8 = @splat(std.math.maxInt(u8));
        for (pattern, 0..) |byte, lane| {
            first[lane] = byte;
            span[lane] = if (byte == '0') '9' - '0' else 0;
        }
        break :blk .{ .first = first, .span = span };
    };
    return first_lane(block -% @as(Block, form.first) > @as(Block, form.span)) == block_len;
}

const testing = std.testing;

/// The scans that pass more than one block, and the bytes that each must stop at.
const Rule = enum {
    basic_line,
    literal_line,
    basic_lines,
    comment,

    /// Whether the rule stops at `byte`, the slow way.
    fn stops(rule: Rule, byte: u8) bool {
        const is_control = byte < ' ' or byte == std.ascii.control_code.del;
        return switch (rule) {
            .basic_line => is_control or byte == '"' or byte == '\\',
            .literal_line => is_control or byte == '\'',
            .basic_lines => (is_control and byte != '\t' and byte != '\n') or byte == '"' or byte == '\\',
            .comment => is_control and byte != '\t',
        };
    }

    fn end(rule: Rule, text: []const u8) usize {
        return switch (rule) {
            .basic_line => plain_end(text, 0, '"', .line),
            .literal_line => plain_end(text, 0, '\'', .line),
            .basic_lines => plain_end(text, 0, '"', .lines),
            .comment => comment_end(text, 0),
        };
    }
};

const text_len = 40;

/// `text_len` letters, and `byte` at `place`.
fn text_with(byte: u8, place: usize) [text_len]u8 {
    var text: [text_len]u8 = @splat('a');
    text[place] = byte;
    return text;
}

test "each scan stops at the bytes that its rule names, on each lane" {
    for (0..constants.byte_count) |value| {
        const byte: u8 = @intCast(value);
        for (0..text_len) |place| {
            const text = text_with(byte, place);
            for (std.enums.values(Rule)) |rule| {
                try testing.expectEqual(if (rule.stops(byte)) place else text_len, rule.end(&text));
            }
        }
    }
}

test "bare_len stops at each byte that no bare key holds, on each lane" {
    for (0..constants.byte_count) |value| {
        const byte: u8 = @intCast(value);
        const is_bare = std.ascii.isAlphanumeric(byte) or byte == '-' or byte == '_';
        for (0..block_len) |place| {
            const text = text_with(byte, place);
            try testing.expectEqual(if (is_bare) block_len else place, bare_len(load(&text, 0)));
        }
    }
}

test "a block at the end holds the bytes that are left, and zeros" {
    const letters = "abcdefghijklmnopqrst";
    for (0..letters.len + 1) |len| {
        const text = letters[0..len];
        for (0..len + 2) |at| {
            const block: [block_len]u8 = load(text, at);
            for (block, at..) |byte, place| try testing.expectEqual(byte_at(text, place), byte);
        }
    }
}

test "first_bytes keeps the first bytes alone" {
    for (0..block_len + 1) |len| {
        const kept: [block_len]u8 = first_bytes(@splat(7), len);
        for (kept, 0..) |byte, place| try testing.expectEqual(@as(u8, if (place < len) 7 else 0), byte);
    }
}

test "space_end passes spaces and tabs alone" {
    try testing.expectEqual(3, space_end(" \t x", 0));
    try testing.expectEqual(1, space_end(" \n", 0));
    try testing.expectEqual(2, space_end("  ", 0));
    const spaces = " \t" ** 20;
    for (0..spaces.len + 1) |len| try testing.expectEqual(len, space_end(spaces[0..len], 0));
}

test "has_form takes any digit for a zero, and each other byte alone" {
    try testing.expect(has_form(load("1979-05-27T07:32", 0), "0000-00-00"));
    try testing.expect(has_form(load("07:32", 0), "00:00"));
    try testing.expect(!has_form(load("1979-05/27", 0), "0000-00-00"));
    try testing.expect(!has_form(load("1979-0a-27", 0), "0000-00-00"));
    try testing.expect(!has_form(load("1979-05-2", 0), "0000-00-00"));
}
