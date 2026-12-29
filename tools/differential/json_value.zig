//! The differential check of the `json` module's value encoder against Zig's `std.json` (decision
//! 98). For a value of each shape that both write alike, the text of `ValueEncoder` must be the
//! bytes `std.json` writes: with `.indent_2` what `.whitespace = .indent_2` gives, with `.omitted`
//! what `.emit_null_optional_fields = false` gives, and with `.non_ascii` what
//! `.escape_unicode = true` gives. A program that stores the output
//! of `std.json.fmt(value, .{ .whitespace = .indent_2 })` then keeps its bytes.
//!
//! Each text is written whole, in spaces of 4 KiB, and under seeded splits of the output, and
//! each must be the same bytes. `std.json` comes with Zig, so the check needs no package:
//! `zig build test` runs it, and `zig build test-differential-json` runs it alone.
//!
//! The two differ on these shapes, which the check leaves out:
//! - `json.Decimal`, a type of stdx, which `std.json` writes as an object of its fields;
//! - `[N]u8` and `[:0]const u8`, which `std.json` writes as a string and stdx as an array of
//!   numbers;
//! - a tuple, which `std.json` writes as an array and stdx as an object;
//! - a string that is not UTF-8, which `std.json` writes as an array of numbers and stdx refuses.

const std = @import("std");
const testing = std.testing;
const codec = @import("codec");
const platform = @import("platform");
const json = @import("json");

const Generator = codec.testing.split.Generator;

/// The space of the longest text of one drawn value, and of the long text.
const text_len_max = 16 * 1024;
const long_text_len_max = 512 * 1024;

/// The space a caller gives each call when it writes a text a chunk at a time.
const chunk_len = 4096;

/// The drawn values, and the seeded splits each one's text is written under.
const drawn_values = 400;
const split_seeds = 4;
/// The most bytes of space one call of a seeded split gets.
const split_space_max = 40;

/// Options of `ValueEncoder`, each beside the options that `std.json` takes for the same text: every
/// choice of whitespace and null members with `.required`, and two of them with `.non_ascii`.
const Pair = struct { stdx: json.ValueEncoderOptions, std: std.json.Stringify.Options };
const pairs = [_]Pair{
    .{
        .stdx = .{ .framing = .text, .escapes = .required, .whitespace = .minified, .null_members = .written },
        .std = .{ .whitespace = .minified, .emit_null_optional_fields = true },
    },
    .{
        .stdx = .{ .framing = .text, .escapes = .required, .whitespace = .indent_2, .null_members = .written },
        .std = .{ .whitespace = .indent_2, .emit_null_optional_fields = true },
    },
    .{
        .stdx = .{ .framing = .text, .escapes = .required, .whitespace = .minified, .null_members = .omitted },
        .std = .{ .whitespace = .minified, .emit_null_optional_fields = false },
    },
    .{
        .stdx = .{ .framing = .text, .escapes = .required, .whitespace = .indent_2, .null_members = .omitted },
        .std = .{ .whitespace = .indent_2, .emit_null_optional_fields = false },
    },
    .{
        .stdx = .{ .framing = .text, .escapes = .non_ascii, .whitespace = .minified, .null_members = .written },
        .std = .{ .whitespace = .minified, .emit_null_optional_fields = true, .escape_unicode = true },
    },
    .{
        .stdx = .{ .framing = .text, .escapes = .non_ascii, .whitespace = .indent_2, .null_members = .omitted },
        .std = .{ .whitespace = .indent_2, .emit_null_optional_fields = false, .escape_unicode = true },
    },
};

/// The text `std.json` writes for `value`.
fn std_text(value: anytype, options: std.json.Stringify.Options, buffer: []u8) ![]const u8 {
    var writer: std.Io.Writer = .fixed(buffer);
    try std.json.Stringify.value(value, options, &writer);
    return writer.buffered();
}

/// The text of `value` with at most `space_max` bytes of space a call: all of it where `generator`
/// is null, and else as many as it draws.
fn stdx_text(comptime T: type, value: *const T, options: json.ValueEncoderOptions, output: []u8, space_max: usize, generator: ?*Generator) ![]const u8 {
    var state: json.ValueEncoder(T) = undefined;
    state.init(options, platform.CpuFeatures.detect());
    var written: usize = 0;
    // A drawn space may be empty, so a text takes more calls than it has bytes.
    for (0..split_calls_per_byte * (output.len + 1)) |_| {
        const space_len = if (generator) |drawn| drawn.between(0, space_max) else space_max;
        const space = output[written..][0..@min(space_len, output.len - written)];
        const progress = try state.encode(value, space);
        written += progress.written;
        if (progress.status == .done) return output[0..written];
        try testing.expectEqual(codec.Status.needs_space, progress.status);
    }
    return error.TestNoProgress;
}

/// The calls a seeded split may take for each byte of a text.
const split_calls_per_byte = 4;

/// Requires stdx to write for `value` the bytes `std.json` writes, under each pair of options:
/// whole, a chunk at a time, and under the splits `seed` draws.
fn expect_alike(comptime T: type, value: *const T, comptime len_max: usize, seed: u64) !void {
    var generator = Generator.init(seed);
    for (pairs) |pair| {
        var expected_buffer: [len_max]u8 = undefined;
        const expected = try std_text(value.*, pair.std, &expected_buffer);
        var output: [len_max]u8 = undefined;
        try testing.expectEqualStrings(expected, try json.encode_value(T, value, &output, pair.stdx, platform.CpuFeatures.detect()));
        try testing.expectEqualStrings(expected, try stdx_text(T, value, pair.stdx, &output, chunk_len, null));
        for (0..split_seeds) |_| {
            try testing.expectEqualStrings(expected, try stdx_text(T, value, pair.stdx, output[0..expected.len], split_space_max, &generator));
        }
    }
}

const Color = enum { red, green, blue };
const Point = struct { x: i32, y: i32 };

/// A value of each shape the two write alike: a struct, an array, a slice, an optional, an enum,
/// a string, each width of integer, a boolean, and an object and an array with nothing in them.
const Leaf = struct {
    id: u64,
    delta: i64,
    small: u8,
    flag: bool,
    color: Color,
    label: []const u8,
    note: ?[]const u8,
    place: ?Point,
};
const Deep = struct { inner: ??bool, names: []const []const u8, nothing: struct {} };
const Tree = struct {
    first: ?u8,
    title: []const u8,
    leaves: []const Leaf,
    grid: [2][3]i16,
    counts: ?[]const u32,
    deep: ?Deep,
    none: struct {},
    last: ?Color,
};

/// The strings a drawn value takes: none, ASCII, characters of two, three and four bytes, each
/// character RFC 8259 §7 escapes, DEL, and the structural characters with whitespace.
const strings = [_][]const u8{
    "",
    "a",
    "plain text",
    "caf\u{e9}",
    "\u{4e2d}\u{6587}",
    "\u{1f600}",
    "a quotation mark \" and a reverse solidus \\",
    "\x08\x0c\n\r\t",
    "\x00\x01\x1f",
    "\x7f",
    "a/b",
    "{\"a\": [1, 2],\n  \"b\": {}}",
};

const leaves_max = 5;
const counts_max = 4;
const names_max = 3;

/// The storage of a drawn tree's slices.
const Storage = struct {
    leaves: [leaves_max]Leaf = undefined,
    counts: [counts_max]u32 = undefined,
    names: [names_max][]const u8 = undefined,
};

/// The sides of a draw that says yes or no.
const coin_sides = 2;

fn coin(generator: *Generator) bool {
    return generator.below(coin_sides) == 0;
}

fn draw_string(generator: *Generator) []const u8 {
    return strings[generator.below(strings.len)];
}

fn draw_point(generator: *Generator) Point {
    return .{ .x = @bitCast(@as(u32, @truncate(generator.next()))), .y = @bitCast(@as(u32, @truncate(generator.next()))) };
}

fn draw_leaf(generator: *Generator) Leaf {
    return .{
        // Shifted, so a number of each length comes, up to the 20 digits of a `u64`.
        .id = generator.next() >> @intCast(generator.below(@bitSizeOf(u64))),
        .delta = @bitCast(generator.next()),
        .small = @truncate(generator.next()),
        .flag = coin(generator),
        .color = std.enums.values(Color)[generator.below(std.enums.values(Color).len)],
        .label = draw_string(generator),
        .note = if (coin(generator)) draw_string(generator) else null,
        .place = if (coin(generator)) draw_point(generator) else null,
    };
}

fn draw_deep(generator: *Generator, storage: *Storage) Deep {
    const names = storage.names[0..generator.below(names_max + 1)];
    for (names) |*name| name.* = draw_string(generator);
    const inner: ?bool = if (coin(generator)) coin(generator) else null;
    return .{ .inner = if (coin(generator)) inner else null, .names = names, .nothing = .{} };
}

fn draw_tree(generator: *Generator, storage: *Storage) Tree {
    const leaves = storage.leaves[0..generator.below(leaves_max + 1)];
    for (leaves) |*leaf| leaf.* = draw_leaf(generator);
    const counts = storage.counts[0..generator.below(counts_max + 1)];
    for (counts) |*count| count.* = @truncate(generator.next());
    var grid: [2][3]i16 = undefined;
    for (&grid) |*row| {
        for (row) |*cell| cell.* = @bitCast(@as(u16, @truncate(generator.next())));
    }
    return .{
        .first = if (coin(generator)) @truncate(generator.next()) else null,
        .title = draw_string(generator),
        .leaves = leaves,
        .grid = grid,
        .counts = if (coin(generator)) counts else null,
        .deep = if (coin(generator)) draw_deep(generator, storage) else null,
        .none = .{},
        .last = if (coin(generator)) .blue else null,
    };
}

test "a value of every shape is the text std.json writes, under each pair of options" {
    const tree: Tree = .{
        .first = null,
        .title = "caf\u{e9} \"x\"\n",
        .leaves = &.{
            .{ .id = std.math.maxInt(u64), .delta = std.math.minInt(i64), .small = 0, .flag = true, .color = .green, .label = "", .note = null, .place = null },
            .{ .id = 0, .delta = std.math.maxInt(i64), .small = std.math.maxInt(u8), .flag = false, .color = .red, .label = "\x01\x7f", .note = "n", .place = .{ .x = -3, .y = 4 } },
        },
        .grid = .{ .{ 1, -2, 3 }, .{ std.math.minInt(i16), 0, std.math.maxInt(i16) } },
        .counts = &.{},
        .deep = .{ .inner = @as(?bool, null), .names = &.{ "a", "bc" }, .nothing = .{} },
        .none = .{},
        .last = null,
    };
    try expect_alike(Tree, &tree, text_len_max, 1);
}

test "a value at the top of a text, of each shape, is the text std.json writes" {
    try expect_alike(u8, &42, text_len_max, 2);
    try expect_alike(i64, &std.math.minInt(i64), text_len_max, 3);
    try expect_alike(bool, &true, text_len_max, 4);
    try expect_alike(Color, &Color.blue, text_len_max, 5);
    try expect_alike(?u8, &null, text_len_max, 6);
    try expect_alike([]const u8, &"a \"b\"", text_len_max, 7);
    try expect_alike([2]bool, &.{ true, false }, text_len_max, 8);
    try expect_alike([]const u32, &&.{}, text_len_max, 9);
    try expect_alike([2][]const u32, &.{ &.{}, &.{1} }, text_len_max, 10);
    try expect_alike(struct {}, &.{}, text_len_max, 11);
    const Sparse = struct { a: ?u8, b: ?Point, c: ?[]const u8 };
    try expect_alike(Sparse, &.{ .a = null, .b = null, .c = null }, text_len_max, 12);
    try expect_alike(Sparse, &.{ .a = null, .b = .{ .x = 1, .y = 2 }, .c = null }, text_len_max, 13);
    try expect_alike([2]?Sparse, &.{ null, .{ .a = 1, .b = null, .c = "c" } }, text_len_max, 14);
}

test "seeded values are the text std.json writes, whole and under seeded splits" {
    for (0..drawn_values) |seed| {
        var generator = Generator.init(seed);
        var storage: Storage = .{};
        const tree = draw_tree(&generator, &storage);
        try expect_alike(Tree, &tree, text_len_max, generator.next());
    }
}

/// The leaves of the long text, whose indented text passes many chunks.
const long_leaves = 1200;

test "a text of many chunks is the text std.json writes, a chunk of 4 KiB at a time" {
    var generator = Generator.init(long_leaves);
    var leaves: [long_leaves]Leaf = undefined;
    for (&leaves) |*leaf| leaf.* = draw_leaf(&generator);
    const list: []const Leaf = &leaves;
    try expect_alike([]const Leaf, &list, long_text_len_max, generator.next());
    var buffer: [long_text_len_max]u8 = undefined;
    const expected = try std_text(list, pairs[1].std, &buffer);
    try testing.expect(expected.len > 8 * chunk_len);
}

/// The arrays inside each other of the deep value: its deepest line holds more spaces than the
/// encoder writes in one copy.
const nested_levels = 40;

/// An array of one array of one array, `levels` deep, of one boolean. An array of `u8` is a
/// shape the two write differently.
fn Nested(comptime levels: usize) type {
    var Level: type = bool;
    for (0..levels) |_| Level = [1]Level;
    return Level;
}

test "a line deeper than one copy of spaces is the text std.json writes" {
    var value: Nested(nested_levels) = undefined;
    @memset(std.mem.asBytes(&value), @intFromBool(true));
    try testing.expect(nested_levels * json.constants.indent_2_len > json.constants.indent_piece_len);
    try expect_alike(Nested(nested_levels), &value, text_len_max, nested_levels);
}

test "the indented text is what std.json.fmt prints" {
    const point: Point = .{ .x = -1, .y = 2 };
    var buffer: [text_len_max]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    try writer.print("{f}", .{std.json.fmt(point, .{ .whitespace = .indent_2 })});
    var output: [text_len_max]u8 = undefined;
    const options: json.ValueEncoderOptions = .{ .framing = .text, .escapes = .required, .whitespace = .indent_2, .null_members = .written };
    try testing.expectEqualStrings(writer.buffered(), try json.encode_value(Point, &point, &output, options, platform.CpuFeatures.detect()));
    try testing.expectEqualStrings("{\n  \"x\": -1,\n  \"y\": 2\n}", writer.buffered());
}
