//! Claim L4 in logfmt, the twin of the `json` module's claim J1: the run of a value's ASCII bytes
//! that go out as they are, found 16 bytes at a time (decision 91 as amended on 2026-12-07).
//! logfmt has two such classes of ASCII bytes (decision 94):
//! - a `bare-char`: "!" to "~", but DQUOTE and "=";
//! - a `plain` byte inside quotes: " " to "~", but DQUOTE and "\".
//!
//! The walk a byte at a time in logfmt.zig is the oracle of each run. The tests and the fuzz
//! property hold the two paths to the same bytes.

const std = @import("std");
const assert = std.debug.assert;
const builtin = @import("builtin");
const json = @import("json");
const constants = @import("constants.zig");

/// The bytes of one block: the 16 of SSE2's and NEON's registers, as claim J1 takes them.
const block_len = json.constants.vector_len;
const Block = @Vector(block_len, u8);
const Lanes = @Vector(block_len, bool);

/// The last byte of each class: "~", the byte before DEL.
const visible_max = constants.del - 1;

/// The ASCII bytes that a value writes as they are.
pub const Class = enum {
    /// A `bare-char` of ASCII.
    bare,
    /// A `plain` byte of ASCII inside quotes.
    quoted,

    /// The least byte of the class.
    fn least(class: Class) u8 {
        return switch (class) {
            .bare => '!',
            .quoted => ' ',
        };
    }

    /// The byte past DQUOTE that the class leaves out.
    fn other(class: Class) u8 {
        return switch (class) {
            .bare => '=',
            .quoted => '\\',
        };
    }

    /// Whether `byte` is of the class.
    pub fn holds(class: Class, byte: u8) bool {
        return byte >= class.least() and byte <= visible_max and byte != '"' and byte != class.other();
    }
};

/// The lanes of `block` whose byte is not of `class`. A byte below the class's least byte wraps
/// past the top of the class when the least byte is taken from it, so one compare finds both ends.
inline fn stops(comptime class: Class, block: Block) Lanes {
    const shifted = block -% @as(Block, @splat(class.least()));
    const outside = shifted > @as(Block, @splat(visible_max - class.least()));
    const quotation_mark = block == @as(Block, @splat('"'));
    const other = block == @as(Block, @splat(class.other()));
    return outside | quotation_mark | other;
}

/// Whether NEON stands in a word of 4 bits a lane for a bit a lane.
const has_nibbles = builtin.target.cpu.arch == .aarch64;

/// The bits of each lane in `LaneWord`.
const lane_bits = if (has_nibbles) json.constants.nibble_bits else 1;

/// A word with the bits of each lane, the first lane lowest.
const LaneWord = @Int(.unsigned, block_len * lane_bits);

/// The word of `lanes`. NEON gathers no bit a lane into a register. So on aarch64 the lanes, as
/// bytes of all ones or none, shift right by 4 and narrow as 16-bit lanes: one SHRN, which leaves 4
/// bits a lane. On x86-64 a bit a lane is one PMOVMSKB.
inline fn word_of(lanes: Lanes) LaneWord {
    if (comptime has_nibbles) {
        const bytes = @select(u8, lanes, @as(Block, @splat(std.math.maxInt(u8))), @as(Block, @splat(0)));
        const halves: @Vector(block_len / @sizeOf(u16), u16) = @bitCast(bytes);
        const narrowed: @Vector(block_len / @sizeOf(u16), u8) = @truncate(halves >> @splat(lane_bits));
        return @bitCast(narrowed);
    }
    return @bitCast(lanes);
}

/// The bytes of `class` that `bytes` starts with: a block of 16 at a time, then a byte at a time
/// for the last bytes, fewer than a block.
pub fn run_len(comptime class: Class, bytes: []const u8) usize {
    comptime assert(builtin.target.cpu.arch.endian() == .little);
    var index: usize = 0;
    // Each pass takes a whole block or stops in it.
    for (0..bytes.len / block_len) |_| {
        const block: Block = bytes[index..][0..block_len].*;
        const word = word_of(stops(class, block));
        if (word != 0) return index + @ctz(word) / lane_bits;
        index += block_len;
    }
    assert(bytes.len - index < block_len);
    for (bytes[index..]) |byte| {
        if (!class.holds(byte)) return index;
        index += 1;
    }
    assert(index == bytes.len);
    return index;
}

// Tests.

const testing = std.testing;
const codec = @import("codec");
const logfmt = @import("logfmt.zig");

/// The claims of a test of the vector paths, on each target.
const vector_claims: @import("claims.zig").Claims = .{ .string_vectors = true };

/// A unit of each kind that ends a run: a byte of each class, each mark, controls, characters, a
/// C1 control and a byte outside a character.
const test_units = [_][]const u8{ "a", " ", "\"", "=", "\\", "\x1f", "\x7f", "é", "\xc2\x9b", "\xff", "😀" };

/// The room of a quoted text that a test writes.
const test_buffer_len = 512;

/// Requires the paths of claim L4 to give the answer and the bytes of the walk a byte at a time.
fn expect_paths(bytes: []const u8) !void {
    try testing.expectEqual(logfmt.all_bare(bytes), logfmt.all_bare_with(vector_claims, bytes));
    var expected_buffer: [test_buffer_len]u8 = undefined;
    var expected: codec.Writer = .init(&expected_buffer);
    try logfmt.write_quoted(&expected, bytes);
    var buffer: [test_buffer_len]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    try logfmt.write_quoted_with(&writer, vector_claims, bytes);
    try testing.expectEqualStrings(expected.written(), writer.written());
}

/// Writes `bytes` with `first` at `place` and `second` `distance` bytes past its end, and requires
/// the paths of claim L4 to give the walk's answer and bytes.
fn expect_units_at(bytes: []u8, place: usize, first: []const u8, distance: usize, second: []const u8) !void {
    const len = bytes.len - first.len - second.len;
    @memset(bytes, 'a');
    @memcpy(bytes[place..][0..first.len], first);
    if (place + first.len + distance <= len + first.len) {
        @memcpy(bytes[place + first.len + distance ..][0..second.len], second);
        try expect_paths(bytes);
    }
}

test "the paths of claim L4 give the answer and the bytes of the walk a byte at a time" {
    const len_max = 3 * block_len + 5;
    var storage: [len_max + 2 * "😀".len]u8 = undefined;
    for (0..len_max + 1) |len| {
        for (test_units) |unit| {
            for (0..len + 1) |place| try expect_units_at(storage[0 .. len + unit.len], place, unit, 0, "");
        }
    }
}

test "the paths of claim L4 resume after a unit, at each distance near a block" {
    const len = 2 * block_len + 3;
    var storage: [len + 2 * "😀".len]u8 = undefined;
    for (test_units) |first| {
        for (test_units) |second| {
            for ([_]usize{ 0, 1, block_len - 1, block_len, block_len + 1 }) |distance| {
                const bytes = storage[0 .. len + first.len + second.len];
                for (0..len + 1) |place| try expect_units_at(bytes, place, first, distance, second);
            }
        }
    }
}

/// The run of `class` that `bytes` starts with, a byte at a time.
fn run_len_scalar(class: Class, bytes: []const u8) usize {
    for (bytes, 0..) |byte, index| {
        if (!class.holds(byte)) return index;
    }
    return bytes.len;
}

test "each class holds the bytes of decision 94's grammar" {
    for (0..std.math.maxInt(u8) + 1) |each| {
        const byte: u8 = @intCast(each);
        const visible = byte > ' ' and byte < constants.del;
        try testing.expectEqual(visible and byte != '"' and byte != '=', Class.bare.holds(byte));
        try testing.expectEqual((visible or byte == ' ') and byte != '"' and byte != '\\', Class.quoted.holds(byte));
    }
}

test "a run stops at each byte outside its class, at each place of a block and of the tail" {
    inline for (.{ Class.bare, Class.quoted }) |class| {
        var bytes: [3 * block_len + 5]u8 = @splat('a');
        try testing.expectEqual(bytes.len, run_len(class, &bytes));
        for (0..bytes.len) |place| {
            for (0..std.math.maxInt(u8) + 1) |each| {
                bytes[place] = @intCast(each);
                try testing.expectEqual(run_len_scalar(class, &bytes), run_len(class, &bytes));
                try testing.expectEqual(run_len_scalar(class, bytes[1..]), run_len(class, bytes[1..]));
            }
            bytes[place] = 'a';
        }
    }
}

test "a run of no bytes, and of fewer bytes than a block, is found a byte at a time" {
    try testing.expectEqual(0, run_len(.bare, ""));
    try testing.expectEqual(3, run_len(.bare, "a/b"));
    try testing.expectEqual(1, run_len(.bare, "a b"));
    try testing.expectEqual(5, run_len(.quoted, "a b=c\""));
}
