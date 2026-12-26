//! Writes a value as HTML text: `&`, `<`, `>`, `"` and `'` become character references, so the value
//! cannot end the text or the quoted attribute that holds it (WHATWG HTML §13.1.4).
//!
//! `write` copies a block and looks for the five characters in the same pass.
const builtin = @import("builtin");
const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");
const Writer = std.Io.Writer;

const block_len = constants.block_len;
const wide_len = constants.wide_len;
const Block = @Vector(block_len, u8);
const BlockMask = std.meta.Int(.unsigned, block_len);
const Wide = @Vector(wide_len, u8);
const WideMask = std.meta.Int(.unsigned, wide_len);

/// The five characters that HTML gives a meaning, in text or in a quoted attribute.
const special = "&<>\"'";

/// What a byte becomes. It moves as one word, of which `len` bytes count.
const Written = struct {
    word: [word_len]u8,
    len: u8,

    fn slice(written: *const Written) []const u8 {
        return written.word[0..written.len];
    }
};

const word_len = @sizeOf(u64);

/// What each byte becomes: a reference for a special character, and itself for any other.
const written_of: [std.math.maxInt(u8) + 1]Written = table: {
    var table: [std.math.maxInt(u8) + 1]Written = undefined;
    for (&table, 0..) |*written, byte| written.* = .{ .word = [1]u8{byte} ++ @as([word_len - 1]u8, @splat(0)), .len = 1 };
    for (special, [_][]const u8{ "&amp;", "&lt;", "&gt;", "&quot;", "&#39;" }) |character, reference| {
        table[character].len = reference.len;
        table[character].word[0..reference.len].* = reference[0..reference.len].*;
    }
    break :table table;
};

/// Writes `text`, with a reference in place of each special character.
pub fn write(writer: *Writer, text: []const u8) Writer.Error!void {
    if (text.len < block_len) return write_short(writer, text);
    var rest = text;
    while (rest.len >= block_len) {
        if (rest.len >= wide_len) rest = rest[write_wide(writer, rest)..];
        rest = rest[copy_plain(writer, rest)..];
        if (rest.len < block_len) break;
        // The next block holds a special character, or the buffer has no space for a block.
        const plain_len = try write_plain_of(writer, rest[0..block_len]);
        rest = rest[plain_len..];
        if (plain_len == block_len) continue;
        try write_reference(writer, rest[0]);
        rest = rest[1..];
    }
    try write_short(writer, rest);
}

/// Writes `text` while four blocks remain of it, and while the buffer has space for them and a
/// reference. Returns the count of bytes of `text` that it wrote. Four blocks take one branch between
/// them, and a special character in them takes one more.
inline fn write_wide(writer: *Writer, text: []const u8) usize {
    const space = writer.buffer[writer.end..];
    var read: usize = 0;
    var written: usize = 0;
    while (text.len - read >= wide_len and space.len - written >= wide_len + word_len) {
        const blocks: Wide = text[read..][0..wide_len].*;
        const special_lanes = special_in_wide(blocks);
        // The bytes past a special character land here too, and the next write goes over them.
        space[written..][0..wide_len].* = blocks;
        if (special_lanes.none()) {
            read += wide_len;
            written += wide_len;
            continue;
        }
        const plain_len: usize = special_lanes.first();
        const reference = &written_of[text[read + plain_len]];
        space[written + plain_len ..][0..word_len].* = reference.word;
        read += plain_len + 1;
        written += plain_len + reference.len;
    }
    writer.end += written;
    return read;
}

/// Copies whole blocks up to the first that holds a special character, or that the buffer has no
/// space for. Returns the count of bytes that it copied.
inline fn copy_plain(writer: *Writer, text: []const u8) usize {
    const space = writer.buffer[writer.end..];
    const len = @min(text.len, space.len);
    var copied: usize = 0;
    while (len - copied >= block_len) : (copied += block_len) {
        const block: Block = text[copied..][0..block_len].*;
        if (@reduce(.Or, special_in(block))) break;
        space[copied..][0..block_len].* = block;
    }
    writer.end += copied;
    return copied;
}

/// Where four blocks hold a special character. The question of whether any does comes first, since
/// its answer is most often no, and on aarch64 it costs less than the position.
const WideLanes = struct {
    /// Each block's lanes: a byte of ones for a special character, and 0 for any other.
    blocks: [wide_len / block_len]Block,

    inline fn none(lanes: WideLanes) bool {
        var any: Block = @splat(0);
        inline for (lanes.blocks) |block| any |= block;
        return @reduce(.Or, any) == 0;
    }

    /// The count of bytes before the first special character, which is there.
    inline fn first(lanes: WideLanes) usize {
        if (comptime builtin.cpu.arch == .aarch64) return @ctz(mask_neon(lanes.blocks));
        const bytes: Wide = @bitCast(lanes.blocks);
        return @ctz(@as(WideMask, @bitCast(bytes != @as(Wide, @splat(0)))));
    }
};

inline fn special_in_wide(bytes: Wide) WideLanes {
    var lanes: WideLanes = .{ .blocks = @bitCast(bytes) };
    inline for (&lanes.blocks) |*block| {
        block.* = @select(u8, special_in(block.*), @as(Block, @splat(std.math.maxInt(u8))), @as(Block, @splat(0)));
    }
    return lanes;
}

/// One bit for each lane of four blocks. NEON has no move of a mask, so each lane keeps the bit of its
/// place in 8, and three rounds of ADDP add 8 neighbors into a byte.
inline fn mask_neon(blocks: [wide_len / block_len]Block) WideMask {
    const first, const second, const third, const fourth = blocks;
    const low = add_neighbors(first & bit_of_lane, second & bit_of_lane);
    const high = add_neighbors(third & bit_of_lane, fourth & bit_of_lane);
    const bytes = add_neighbors(low, high);
    const words: [block_len / @sizeOf(WideMask)]WideMask = @bitCast(add_neighbors(bytes, bytes));
    return words[0];
}

/// The bit of each lane's place in its 8 lanes.
const bit_of_lane: Block = table: {
    var table: [block_len]u8 = undefined;
    for (&table, 0..) |*bit, lane| bit.* = 1 << (lane % @bitSizeOf(u8));
    break :table table;
};

/// NEON's ADDP: the sum of each two neighbors of `low`, then of `high`.
inline fn add_neighbors(low: Block, high: Block) Block {
    return asm ("addp %[sums].16b, %[low].16b, %[high].16b"
        : [sums] "=w" (-> Block),
        : [low] "w" (low),
          [high] "w" (high),
    );
}

/// Where `bytes` holds a special character.
inline fn special_in(bytes: anytype) @Vector(@typeInfo(@TypeOf(bytes)).vector.len, bool) {
    const Bytes = @TypeOf(bytes);
    if (comptime builtin.cpu.arch == .aarch64 and Bytes == Block) return special_in_neon(bytes);
    // `&` and `'` differ in one bit, and so do `<` and `>`, so three compares find the five.
    const ampersand_or_quote = (bytes | @as(Bytes, @splat('&' ^ '\''))) == @as(Bytes, @splat('&' | '\''));
    const less_or_greater = (bytes | @as(Bytes, @splat('<' ^ '>'))) == @as(Bytes, @splat('<' | '>'));
    return ampersand_or_quote | less_or_greater | (bytes == @as(Bytes, @splat('"')));
}

/// The special character with each low half of a byte, since no two of the five share one. A half that
/// none has gives a byte with another low half, which equals no byte that looks it up.
const special_of_low_half: Block = table: {
    var table: [block_len]u8 = @splat(0);
    table[0] = 1;
    for (special) |character| table[character % block_len] = character;
    break :table table;
};

/// `special_in` of one block by NEON's TBL: one lookup and one compare.
inline fn special_in_neon(block: Block) @Vector(block_len, bool) {
    const low_halves = block & @as(Block, @splat(block_len - 1));
    const expected = asm ("tbl %[expected].16b, {%[table].16b}, %[low_halves].16b"
        : [expected] "=w" (-> Block),
        : [table] "w" (special_of_low_half),
          [low_halves] "w" (low_halves),
    );
    return expected == block;
}

/// The count of bytes before the first special character of `block`.
inline fn plain_len_of(block: Block) usize {
    return @ctz(@as(BlockMask, @bitCast(special_in(block))));
}

/// Writes the bytes of `block` before its first special character, and returns their count.
inline fn write_plain_of(writer: *Writer, block: *const [block_len]u8) Writer.Error!usize {
    const plain_len = plain_len_of(block.*);
    if (writer.buffer.len - writer.end < block_len) {
        try writer.writeAll(block[0..plain_len]);
        return plain_len;
    }
    // The bytes past `plain_len` land past `end`, and the next write goes over them.
    writer.buffer[writer.end..][0..block_len].* = block.*;
    writer.end += plain_len;
    return plain_len;
}

/// Writes fewer bytes than a block holds. Two moves that overlap cover each length from 4 up, so a
/// short text with no special character takes no loop and no call.
inline fn write_short(writer: *Writer, text: []const u8) Writer.Error!void {
    const len = text.len;
    assert(len < block_len);
    if (writer.buffer.len - writer.end < block_len) return write_bytes(writer, text);
    const space = writer.buffer[writer.end..][0..block_len];
    inline for (.{ @sizeOf(u64), @sizeOf(u32) }) |move_len| {
        if (len >= move_len) {
            const first: @Vector(move_len, u8) = text[0..move_len].*;
            const last: @Vector(move_len, u8) = text[len - move_len ..][0..move_len].*;
            const both = std.simd.join(first, last);
            if (@reduce(.Or, special_in(both))) return write_bytes(writer, text);
            space[0..move_len].* = first;
            space[len - move_len ..][0..move_len].* = last;
            writer.end += len;
            return;
        }
    }
    try write_bytes(writer, text);
}

/// Writes `text` a byte at a time: at the end of the buffer, and where a short text needs a reference.
fn write_bytes(writer: *Writer, text: []const u8) Writer.Error!void {
    assert(text.len < block_len);
    if (writer.buffer.len - writer.end < block_len * word_len) {
        for (text) |byte| try writer.writeAll(written_of[byte].slice());
        return;
    }
    const space = writer.buffer[writer.end..][0 .. block_len * word_len];
    var len: usize = 0;
    for (text) |byte| {
        space[len..][0..word_len].* = written_of[byte].word;
        len += written_of[byte].len;
    }
    writer.end += len;
}

inline fn write_reference(writer: *Writer, byte: u8) Writer.Error!void {
    const reference = &written_of[byte];
    assert(reference.len > 1);
    if (writer.buffer.len - writer.end < word_len) return writer.writeAll(reference.slice());
    writer.buffer[writer.end..][0..word_len].* = reference.word;
    writer.end += reference.len;
}

const testing = std.testing;

/// The text that `write` must give, from a loop over the table alone.
fn expected_of(text: []const u8, storage: []u8) []const u8 {
    var len: usize = 0;
    for (text) |byte| {
        const written = written_of[byte].slice();
        @memcpy(storage[len..][0..written.len], written);
        len += written.len;
    }
    return storage[0..len];
}

/// Two wide moves, and a block or less after them.
const test_text_len = wide_len + wide_len + block_len - 1;
const test_space_len = test_text_len * "&quot;".len;

fn expect_written(text: []const u8, space_len: usize) !void {
    var expected: [test_space_len]u8 = undefined;
    var space: [test_space_len + block_len]u8 = undefined;
    var output: [test_space_len]u8 = undefined;
    var sink: Writer = .fixed(&output);
    // A writer that keeps `space_len` bytes and gives the others to `sink`.
    var through: Through = .init(&sink, space[0..space_len]);
    try write(&through.writer, text);
    try through.writer.flush();
    try testing.expectEqualStrings(expected_of(text, &expected), sink.buffered());
}

/// A writer with a buffer of any size in front of `sink`.
const Through = struct {
    writer: Writer,
    sink: *Writer,

    fn init(sink: *Writer, buffer: []u8) Through {
        return .{ .sink = sink, .writer = .{ .buffer = buffer, .vtable = &.{ .drain = drain } } };
    }

    fn drain(writer: *Writer, data: []const []const u8, splat: usize) Writer.Error!usize {
        const through: *Through = @fieldParentPtr("writer", writer);
        try through.sink.writeAll(writer.buffered());
        writer.end = 0;
        return through.sink.writeSplat(data, splat);
    }
};

test "each special character has its reference, and no other byte changes" {
    var every_byte: [written_of.len]u8 = undefined;
    for (&every_byte, 0..) |*byte, value| byte.* = @intCast(value);
    var output: [written_of.len * 2]u8 = undefined;
    var writer: Writer = .fixed(&output);
    try write(&writer, &every_byte);
    try testing.expectEqualStrings(every_byte[0..'"'] ++ "&quot;#$%&amp;&#39;" ++ every_byte['('..'<'] ++ "&lt;=&gt;" ++ every_byte['?'..], writer.buffered());
}

test "a special character at each place of each length, with buffers of each size" {
    var text: [test_text_len]u8 = @splat('a');
    for (0..test_text_len) |len| {
        try expect_written(text[0..len], test_space_len);
        for (0..len) |place| {
            text[place] = special[place % special.len];
            defer text[place] = 'a';
            try expect_written(text[0..len], test_space_len);
            try expect_written(text[0..len], len % (block_len * 2) + 1);
        }
    }
}

test "a special character at the end of four blocks, with a buffer that ends near it" {
    const text = [1]u8{'a'} ** (wide_len - 1) ++ "\"".*;
    for (wide_len..wide_len + word_len + 1) |space_len| try expect_written(&text, space_len);
}

test "a text of special characters alone, and an output that is too short" {
    try expect_written(special ** (test_text_len / special.len), test_space_len);
    var output: [special.len]u8 = undefined;
    var writer: Writer = .fixed(&output);
    try testing.expectError(error.WriteFailed, write(&writer, special));
}
