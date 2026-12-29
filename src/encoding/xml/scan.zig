//! The loops that find where a name, a text or a value ends, `constants.block_len` bytes at a time.
//!
//! A block that passes the end of the text holds zeros there. No text of a document holds a zero, because
//! characters.zig checks each byte before a scan reads it. So a zero always means the end.

const std = @import("std");
const builtin = @import("builtin");
const constants = @import("constants.zig");

const block_len = constants.block_len;
pub const Block = @Vector(block_len, u8);
pub const Lanes = @Vector(block_len, bool);

inline fn splat(byte: u8) Block {
    return @splat(byte);
}

/// The byte at `at`, or zero at the end.
pub inline fn byte_at(source: []const u8, at: usize) u8 {
    return if (at < source.len) source[at] else 0;
}

/// The block that starts at `at`.
pub inline fn load(source: []const u8, at: usize) Block {
    if (source.len >= block_len and at <= source.len - block_len) return whole(source, at);
    return load_end(source, at);
}

/// The block that starts at `at`, of which each byte stands in the text.
inline fn whole(source: []const u8, at: usize) Block {
    // One load, so that the compiler does not split a copy of the bytes into smaller ones.
    return @as(*align(1) const Block, @ptrCast(source[at..][0..block_len])).*;
}

/// A name or a value that a program writes is often shorter than a block, so this reads words and not bytes.
fn load_end(source: []const u8, at: usize) Block {
    const left = source[@min(at, source.len)..];
    const word_len = @sizeOf(u64);
    var words: [block_len / word_len]u64 = @splat(0);
    if (left.len >= word_len) {
        words[0] = read_little(u64, left, 0);
        // The last word, without the bytes that the first one holds.
        if (left.len > word_len) words[1] = read_little(u64, left, left.len - word_len) >> shift_of(block_len - left.len);
    } else if (left.len >= @sizeOf(u32)) {
        const last_at = left.len - @sizeOf(u32);
        words[0] = read_little(u32, left, 0) | @as(u64, read_little(u32, left, last_at)) << shift_of(last_at);
    } else for (left, 0..) |byte, index| {
        words[0] |= @as(u64, byte) << shift_of(index);
    }
    // A cast of whole words, since the compiler writes a copy of an array of bytes one byte at a time.
    return @bitCast(@Vector(words.len, u64){ std.mem.nativeToLittle(u64, words[0]), std.mem.nativeToLittle(u64, words[1]) });
}

/// The bits of `len` bytes.
inline fn shift_of(len: usize) u6 {
    return @intCast(len * @bitSizeOf(u8));
}

inline fn read_little(comptime Word: type, bytes: []const u8, at: usize) Word {
    return std.mem.readInt(Word, bytes[at..][0..@sizeOf(Word)], .little);
}

/// One bit for each lane, the first lane lowest, or `constants.nibble_bits` on aarch64, which gathers no bit
/// for each lane: a narrowing shift leaves 4.
const lane_bits = if (builtin.cpu.arch == .aarch64) constants.nibble_bits else 1;
pub const Mask = std.meta.Int(.unsigned, block_len * lane_bits);

inline fn mask_of(lanes: Lanes) Mask {
    if (comptime builtin.cpu.arch == .aarch64) {
        const bytes = @select(u8, lanes, splat(std.math.maxInt(u8)), splat(0));
        const halves: @Vector(block_len / @sizeOf(u16), u16) = @bitCast(bytes);
        const narrowed: @Vector(block_len / @sizeOf(u16), u8) = @truncate(halves >> @splat(constants.nibble_bits));
        return @bitCast(narrowed);
    }
    const bits: Mask = @bitCast(lanes);
    return if (comptime builtin.cpu.arch.endian() == .little) bits else @bitReverse(bits);
}

/// The first lane of a mask, or `block_len` when it has none.
inline fn first_lane(mask: Mask) usize {
    return @ctz(mask) / lane_bits;
}

/// The first lane that is true, or `block_len`.
pub inline fn first_true(lanes: Lanes) usize {
    return first_lane(mask_of(lanes));
}

/// The first lane with a control character that XML 1.0 refuses, or `block_len` (XML §2.2).
pub inline fn first_control(block: Block) usize {
    return first_true(controls(block));
}

/// The lanes with a control character that XML 1.0 refuses.
pub inline fn controls(block: Block) Lanes {
    const allowed = (block == splat('\t')) | (block == splat('\n')) | (block == splat('\r'));
    return (block < splat(' ')) & ~allowed;
}

pub inline fn equal(block: Block, byte: u8) Lanes {
    return block == splat(byte);
}

/// The lanes that hold a byte below `limit`.
pub inline fn below(block: Block, limit: u8) Lanes {
    return block < splat(limit);
}

/// The lanes that hold a byte that is not ASCII.
pub inline fn not_ascii(block: Block) Lanes {
    return block >= splat(constants.non_ascii_min);
}

/// The lanes that hold one of `bytes`.
pub inline fn any_of(block: Block, comptime bytes: anytype) Lanes {
    var lanes: Lanes = @splat(false);
    inline for (bytes) |byte| lanes |= block == splat(byte);
    return lanes;
}

/// The first lane that holds one of `bytes`, or `block_len`.
pub inline fn first_of(block: Block, comptime bytes: anytype) usize {
    return first_true(any_of(block, bytes));
}

/// Whether a lane of a block holds `byte`.
pub inline fn has_byte(block: Block, byte: u8) bool {
    return mask_of(block == splat(byte)) != 0;
}

/// The line feeds of a text.
pub const LineFeeds = struct {
    count: usize = 0,
    /// The place after the last one, or the start of the text.
    last_end: usize = 0,
};

pub fn line_feeds(text: []const u8) LineFeeds {
    var found: LineFeeds = .{};
    var at: usize = 0;
    while (at < text.len) : (at += block_len) {
        const mask = mask_of(load(text, at) == splat('\n'));
        if (mask == 0) continue;
        found.count += @popCount(mask) / lane_bits;
        found.last_end = at + block_len - @clz(mask) / lane_bits;
    }
    return found;
}

/// The start of a name in a block.
pub const NamePart = struct {
    /// The bytes of ASCII that a name may hold. `block_len` when all are.
    len: usize,
    /// The colons among them.
    colons: Mask,

    /// Where the first colon stands, when there is one.
    pub inline fn colon(self: NamePart) usize {
        return first_lane(self.colons);
    }

    pub inline fn has_two_colons(self: NamePart) bool {
        const first = @as(Mask, (1 << lane_bits) - 1) << @intCast(@ctz(self.colons));
        return self.colons & ~first != 0;
    }
};

/// The bytes that start `block` and may stand in a name: ASCII letters, digits, `-`, `.`, `_` and `:`
/// (XML §2.3). A byte that is not ASCII ends the part, and characters.zig decides on it.
pub inline fn name_part(block: Block) NamePart {
    const letters = (block | splat(constants.lowercase_bit)) -% splat('a') <= splat('z' - 'a');
    // From `-` to `:` stand `-`, `.`, `/`, the digits and `:`.
    const others = block -% splat('-') <= splat(':' - '-');
    const slashes = block == splat('/');
    const is_name = letters | (others & ~slashes) | (block == splat('_'));
    const stops = mask_of(~is_name);
    const len = first_lane(stops);
    // The bits below the first stop, or all of them.
    const before = ~stops & (stops -% 1);
    return .{ .len = len, .colons = mask_of(block == splat(':')) & before };
}

/// What ends a run of bytes that the parser passes at once.
pub const Run = enum {
    /// Text: `<`, `&`, `]` and a carriage return (XML §2.4, §2.11).
    text,
    /// A CDATA section: `]` and a carriage return (XML §2.7, §2.11).
    cdata,
    /// A value between `"` or `'`: that quote, `<`, `&`, and each byte below a space (XML §2.3, §3.3.3).
    double_quoted,
    single_quoted,
    /// The text of an entity inside a value: `<`, `&`, and each byte below a space (XML §3.3.3).
    replacement,
    /// A comment: `-` and a carriage return (XML §2.5).
    comment,
    /// A processing instruction: `?` and a carriage return (XML §2.6).
    instruction,

    /// The bytes that end the run, and whether each byte below a space does too.
    fn ends(comptime run: Run) struct { []const u8, bool } {
        return switch (run) {
            .text => .{ "<&]\r", false },
            .cdata => .{ "]\r", false },
            .double_quoted => .{ "\"<&", true },
            .single_quoted => .{ "'<&", true },
            .replacement => .{ "<&", true },
            .comment => .{ "-\r", false },
            .instruction => .{ "?\r", false },
        };
    }

    inline fn stops(comptime run: Run, block: Block) Mask {
        const bytes, const has_controls = comptime run.ends();
        const lanes = any_of(block, bytes);
        return mask_of(if (has_controls) lanes | below(block, ' ') else lanes);
    }

    inline fn is_stop(comptime run: Run, byte: u8) bool {
        const bytes, const has_controls = comptime run.ends();
        inline for (bytes) |end| if (byte == end) return true;
        return has_controls and byte < ' ';
    }
};

/// The first byte from `start` that ends `run`, or the end.
pub inline fn run_end(comptime run: Run, source: []const u8, start: usize) usize {
    var at = start;
    while (source.len >= block_len and at <= source.len - block_len) {
        const stops = run.stops(whole(source, at));
        if (stops != 0) return at + first_lane(stops);
        at += block_len;
    }
    return run_end_short(run, source, at);
}

fn run_end_short(comptime run: Run, source: []const u8, start: usize) usize {
    @branchHint(.unlikely);
    var at = start;
    while (at < source.len and !run.is_stop(source[at])) at += 1;
    return at;
}

/// Whether `byte` is white space (XML §2.3).
pub inline fn is_space(byte: u8) bool {
    return byte == ' ' or byte == '\n' or byte == '\t' or byte == '\r';
}

/// The first byte from `start` that is no white space, or the end.
pub inline fn space_end(source: []const u8, start: usize) usize {
    var at = start;
    while (at < source.len and is_space(source[at])) at += 1;
    return at;
}

/// Whether two texts are the same. Names are short, so this makes no call for them.
pub inline fn eql(left: []const u8, right: []const u8) bool {
    if (left.len != right.len) return false;
    const len = left.len;
    if (len > block_len) return std.mem.eql(u8, left, right);
    inline for (.{ u64, u32 }) |Word| {
        const word_len = @sizeOf(Word);
        if (len >= word_len) {
            const first = read(Word, left, 0) ^ read(Word, right, 0);
            const last = read(Word, left, len - word_len) ^ read(Word, right, len - word_len);
            return first | last == 0;
        }
    }
    if (len == 0) return true;
    // One to three bytes: the first, the middle and the last cover them all.
    return left[0] == right[0] and left[len >> 1] == right[len >> 1] and left[len - 1] == right[len - 1];
}

/// Copies a name. Names are short, so this makes no call for them.
pub inline fn copy(target: []u8, source: []const u8) void {
    const len = source.len;
    if (len > block_len) return @memcpy(target, source);
    inline for (.{ u64, u32 }) |Word| {
        const word_len = @sizeOf(Word);
        if (len >= word_len) {
            const last = read(Word, source, len - word_len);
            target[0..word_len].* = @bitCast(read(Word, source, 0));
            target[len - word_len ..][0..word_len].* = @bitCast(last);
            return;
        }
    }
    for (target, source) |*byte, value| byte.* = value;
}

inline fn read(comptime Word: type, bytes: []const u8, at: usize) Word {
    return @bitCast(bytes[at..][0..@sizeOf(Word)].*);
}

const testing = std.testing;

/// How many values a byte can have.
const byte_value_count = std.math.maxInt(u8) + 1;

const text_len = 40;

/// `text_len` letters, and `byte` at `place`.
fn text_with(byte: u8, place: usize) [text_len]u8 {
    var text: [text_len]u8 = @splat('a');
    text[place] = byte;
    return text;
}

test "each run ends at the bytes that its rule names, on each lane" {
    for (0..byte_value_count) |value| {
        const byte: u8 = @intCast(value);
        for (0..text_len) |place| {
            const text = text_with(byte, place);
            inline for (comptime std.enums.values(Run)) |run| {
                try testing.expectEqual(if (run.is_stop(byte)) place else text_len, run_end(run, &text, 0));
            }
        }
    }
}

test "a part of a name ends at each byte that no name holds, on each lane" {
    for (0..byte_value_count) |value| {
        const byte: u8 = @intCast(value);
        const is_name = std.ascii.isAlphanumeric(byte) or std.mem.indexOfScalar(u8, "-._:", byte) != null;
        for (0..block_len) |place| {
            const text = text_with(byte, place);
            const part = name_part(load(&text, 0));
            try testing.expectEqual(if (is_name) block_len else place, part.len);
            try testing.expectEqual(byte == ':', part.colons != 0);
            if (byte == ':') try testing.expectEqual(place, part.colon());
        }
    }
}

test "a part of a name counts the colons before its end alone" {
    try testing.expect(!name_part(load("a:b c:d:e", 0)).has_two_colons());
    try testing.expect(name_part(load("a:b:c", 0)).has_two_colons());
    try testing.expect(name_part(load("a::", 0)).has_two_colons());
    try testing.expect(name_part(load("aaaaaaaaaaaaaa::", 0)).has_two_colons());
    try testing.expectEqual(0, name_part(load("a b:c", 0)).colons);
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

test "eql compares each byte of each length" {
    var left: [text_len]u8 = @splat('a');
    for (0..text_len + 1) |len| {
        try testing.expect(eql(left[0..len], ("a" ** text_len)[0..len]));
        try testing.expect(len == 0 or !eql(left[0..len], ("a" ** text_len)[0 .. len - 1]));
        for (0..len) |place| {
            left[place] = 'b';
            try testing.expect(!eql(left[0..len], ("a" ** text_len)[0..len]));
            left[place] = 'a';
        }
    }
}

test "copy writes each byte of each length, and no other" {
    const source = "abcdefghijklmnopqrstuvwxyzabcdefghijklmn";
    for (0..text_len) |len| {
        var target: [text_len]u8 = @splat('.');
        copy(target[0..len], source[0..len]);
        try testing.expectEqualStrings(source[0..len], target[0..len]);
        try testing.expect(std.mem.allEqual(u8, target[len..], '.'));
    }
}

test "line_feeds counts each line feed and finds the last, on each lane" {
    var text: [text_len]u8 = @splat('a');
    for (0..text_len) |place| {
        text[place] = '\n';
        for (0..text_len + 1) |len| {
            const count = @min(len, place + 1);
            try testing.expectEqual(LineFeeds{ .count = count, .last_end = count }, line_feeds(text[0..len]));
        }
    }
    @memset(&text, 'a');
    for (0..text_len) |place| {
        text[place] = '\n';
        try testing.expectEqual(LineFeeds{ .count = 1, .last_end = place + 1 }, line_feeds(&text));
        text[place] = 'a';
    }
}

test "space_end passes the four white spaces alone" {
    try testing.expectEqual(4, space_end(" \t\r\nx ", 0));
    try testing.expectEqual(0, space_end("\x0b", 0));
    try testing.expectEqual(2, space_end("  ", 0));
}
