//! The tests of the value encoder: the text of each shape, the same text under any split of the
//! output, the escapes of a string, and the refusal of a string that is not UTF-8. With the
//! options of decision 98, the text of each shape on its lines, and the members that a text
//! leaves out.

const std = @import("std");
const testing = std.testing;
const codec = @import("codec");
const platform = @import("platform");
const Decimal = @import("../format.zig").Decimal;
const value_encoder = @import("value_encoder.zig");
const Options = value_encoder.ValueEncoderOptions;

/// The options every text took before decision 98: no whitespace, and `null` for a member with
/// no value.
const compact: Options = .{ .framing = .text, .escapes = .required, .whitespace = .minified, .null_members = .written };
/// Each other pair of whitespace and null members.
const indented: Options = .{ .framing = .text, .escapes = .required, .whitespace = .indent_2, .null_members = .written };
const indented_omitted: Options = .{ .framing = .text, .escapes = .required, .whitespace = .indent_2, .null_members = .omitted };
const compact_omitted: Options = .{ .framing = .text, .escapes = .required, .whitespace = .minified, .null_members = .omitted };

/// The space of the longest text a test writes.
const output_len = 1024;
/// The seeded splits each text is written under, and the most bytes of space a call of one gets.
const split_cases = 200;
const split_space_max = 9;
/// The seed of the splits, and the calls a split takes for each byte of the space at the most.
const split_seed = 61;
const split_calls_per_byte = 4;

/// Writes `value` with as much space a call as `generator` draws, up to `space_max` bytes, and
/// returns the text.
fn encode_split(comptime T: type, value: *const T, options: Options, output: []u8, generator: *codec.testing.split.Generator, space_max: u64) ![]u8 {
    var state: value_encoder.ValueEncoder(T) = undefined;
    state.init(options, platform.CpuFeatures.none());
    var written: usize = 0;
    // A drawn piece may have no space, so the last call takes the rest whatever the draws were.
    const calls = split_calls_per_byte * output.len;
    for (0..calls) |call| {
        const drawn = @min(written + @as(usize, @intCast(generator.between(0, space_max))), output.len);
        const end = if (call + 1 == calls) output.len else drawn;
        const progress = try state.encode(value, output[written..end]);
        written += progress.written;
        if (progress.status == .done) return output[0..written];
        try testing.expectEqual(codec.Status.needs_space, progress.status);
    }
    return error.TestNoProgress;
}

/// Requires `value` to encode to `expected` under `options`: whole, with one byte of space a call
/// at the most, and under every seeded split of the output. A space one byte short of the text is
/// `error.NoSpaceLeft`.
fn expect_text(comptime T: type, value: *const T, options: Options, expected: []const u8) !void {
    var output: [output_len]u8 = undefined;
    try testing.expectEqualStrings(expected, try value_encoder.encode_value(T, value, &output, options, platform.CpuFeatures.none()));
    try testing.expectError(error.NoSpaceLeft, value_encoder.encode_value(T, value, output[0 .. expected.len - 1], options, platform.CpuFeatures.none()));
    var generator = codec.testing.split.Generator.init(split_seed);
    try testing.expectEqualStrings(expected, try encode_split(T, value, options, &output, &generator, 1));
    for (0..split_cases) |_| {
        try testing.expectEqualStrings(expected, try encode_split(T, value, options, &output, &generator, split_space_max));
    }
}

const Point = struct { x: i32, y: i32 };

test "a value of every shape encodes to its text, on one line and indented, under any split" {
    // Every shape, nested.
    const Color = enum { red, green };
    const Record = struct {
        name: []const u8,
        count: u16,
        ratio: Decimal,
        active: bool,
        color: Color,
        nickname: ?[]const u8,
        origin: Point,
        corners: [2]Point,
        tags: []const []const u8,
        empty: struct {},
    };

    const record: Record = .{
        .name = "caf\u{e9} \"x\"",
        .count = 7,
        .ratio = .{ .negative = true, .integer = 1, .fraction = 25, .fraction_digits = 2 },
        .active = true,
        .color = .green,
        .nickname = null,
        .origin = .{ .x = -3, .y = 4 },
        .corners = .{ .{ .x = 0, .y = 1 }, .{ .x = 2, .y = 3 } },
        .tags = &.{ "a", "bc" },
        .empty = .{},
    };

    const record_text =
        \\{"name":"café \"x\"","count":7,"ratio":-1.25,"active":true,"color":"green","nickname":null,
    ++
        \\"origin":{"x":-3,"y":4},"corners":[{"x":0,"y":1},{"x":2,"y":3}],"tags":["a","bc"],"empty":{}}
    ;
    try expect_text(Record, &record, compact, record_text);
    var output: [output_len]u8 = undefined;
    try testing.expectError(error.NoSpaceLeft, value_encoder.encode_value(Record, &record, output[0..10], compact, platform.CpuFeatures.none()));

    // Decision 98: each member and each element on its line, and nothing inside `{}`.
    const indented_text =
        \\{
        \\  "name": "café \"x\"",
        \\  "count": 7,
        \\  "ratio": -1.25,
        \\  "active": true,
        \\  "color": "green",
        \\  "nickname": null,
        \\  "origin": {
        \\    "x": -3,
        \\    "y": 4
        \\  },
        \\  "corners": [
        \\    {
        \\      "x": 0,
        \\      "y": 1
        \\    },
        \\    {
        \\      "x": 2,
        \\      "y": 3
        \\    }
        \\  ],
        \\  "tags": [
        \\    "a",
        \\    "bc"
        \\  ],
        \\  "empty": {}
        \\}
    ;
    try expect_text(Record, &record, indented, indented_text);
}

test "a scalar and an array encode at the top" {
    try expect_text(u8, &42, compact, "42");
    try expect_text(u8, &42, indented, "42");
    const list = [_]bool{ true, false };
    try expect_text([2]bool, &list, compact, "[true,false]");
    try expect_text([2]bool, &list, indented, "[\n  true,\n  false\n]");
    const none: []const u32 = &.{};
    try expect_text([]const u32, &none, indented, "[]");
    const lists = [_][]const u32{ &.{}, &.{1} };
    try expect_text([2][]const u32, &lists, indented, "[\n  [],\n  [\n    1\n  ]\n]");
}

test "a value of JSON Lines ends in a line feed, which the space counts" {
    const lines: Options = .{ .framing = .lines, .escapes = .required, .whitespace = .minified, .null_members = .written };
    try expect_text(Point, &.{ .x = 1, .y = -2 }, lines, "{\"x\":1,\"y\":-2}\n");
    try expect_text([]const u8, &"a\nb", lines, "\"a\\nb\"\n");
    var output: [output_len]u8 = undefined;
    try testing.expectError(error.InvalidUtf8, value_encoder.encode_value([]const u8, &"\xff", &output, lines, platform.CpuFeatures.none()));
}

test "a member whose optional has no value is written as null, or left out" {
    // Optionals in each place: the first member, two in a row, an optional with a value, an
    // optional inside an optional, an element of an array, and the last member.
    const Sparse = struct {
        first: ?u8,
        kept: u8,
        second: ?[]const u8,
        third: ?Point,
        present: ?Point,
        inner: ??u8,
        list: [2]?u8,
        last: ?bool,
    };

    const sparse: Sparse = .{
        .first = null,
        .kept = 1,
        .second = null,
        .third = null,
        .present = .{ .x = 2, .y = 3 },
        .inner = @as(?u8, null),
        .list = .{ null, 4 },
        .last = null,
    };

    try expect_text(Sparse, &sparse, compact, "{\"first\":null,\"kept\":1,\"second\":null,\"third\":null,\"present\":{\"x\":2,\"y\":3},\"inner\":null,\"list\":[null,4],\"last\":null}");
    // A null that is no member's whole value stays: the optional inside `inner`, and an element.
    try expect_text(Sparse, &sparse, compact_omitted, "{\"kept\":1,\"present\":{\"x\":2,\"y\":3},\"inner\":null,\"list\":[null,4]}");
    const sparse_text =
        \\{
        \\  "kept": 1,
        \\  "present": {
        \\    "x": 2,
        \\    "y": 3
        \\  },
        \\  "inner": null,
        \\  "list": [
        \\    null,
        \\    4
        \\  ]
        \\}
    ;
    try expect_text(Sparse, &sparse, indented_omitted, sparse_text);
}

test "an object whose members are all left out is empty, and a null at the top stays" {
    const Pair = struct { a: ?u8, b: ?u8 };
    try expect_text(Pair, &.{ .a = null, .b = null }, compact_omitted, "{}");
    try expect_text(Pair, &.{ .a = null, .b = null }, indented_omitted, "{}");
    try expect_text(Pair, &.{ .a = null, .b = 2 }, indented_omitted, "{\n  \"b\": 2\n}");
    try expect_text(Pair, &.{ .a = 1, .b = null }, indented_omitted, "{\n  \"a\": 1\n}");
    try expect_text(Pair, &.{ .a = 1, .b = 2 }, compact_omitted, "{\"a\":1,\"b\":2}");
    const pairs = [_]Pair{ .{ .a = null, .b = null }, .{ .a = null, .b = 3 } };
    try expect_text([2]Pair, &pairs, compact_omitted, "[{},{\"b\":3}]");
    try expect_text(?u8, &null, compact_omitted, "null");
    try expect_text(?Pair, &null, indented_omitted, "null");
}

test "a string that is not UTF-8 is refused" {
    var output: [64]u8 = undefined;
    const Named = struct { name: []const u8 };
    try testing.expectError(error.InvalidUtf8, value_encoder.encode_value(Named, &.{ .name = "\xff" }, &output, compact, platform.CpuFeatures.none()));
    try testing.expectError(error.InvalidUtf8, value_encoder.encode_value(Named, &.{ .name = "\xff" }, &output, indented_omitted, platform.CpuFeatures.none()));
}

test "a sequence's text has its record separator and line feed" {
    const point: Point = .{ .x = 1, .y = 2 };
    try expect_text(Point, &point, .{ .framing = .sequence, .escapes = .required, .whitespace = .minified, .null_members = .written }, "\x1e{\"x\":1,\"y\":2}\n");
    try expect_text(Point, &point, .{ .framing = .sequence, .escapes = .required, .whitespace = .indent_2, .null_members = .written }, "\x1e{\n  \"x\": 1,\n  \"y\": 2\n}\n");
}

test "with required, a string takes the escapes RFC 8259 §7 requires alone" {
    const Named = struct { name: []const u8 };
    const name = "\x1f\x7f\u{85}\u{2028}";
    try expect_text(Named, &.{ .name = name }, compact, "{\"name\":\"\\u001f\x7f\u{85}\u{2028}\"}");
    try expect_text(Named, &.{ .name = name }, indented, "{\n  \"name\": \"\\u001f\x7f\u{85}\u{2028}\"\n}");
}

test "each option of escapes applies to the names and the strings of a value" {
    const Named = struct { @"\u{f1}": []const u8, tag: enum { @"caf\u{e9}" } };
    const named: Named = .{ .@"\u{f1}" = "\x7f\u{e9}\u{2028}\u{1f600}", .tag = .@"caf\u{e9}" };
    var options = compact;
    options.escapes = .controls_and_separators;
    try expect_text(Named, &named, options, "{\"\u{f1}\":\"\\u007f\u{e9}\\u2028\u{1f600}\",\"tag\":\"caf\u{e9}\"}");
    options.escapes = .non_ascii;
    try expect_text(Named, &named, options, "{\"\\u00f1\":\"\\u007f\\u00e9\\u2028\\ud83d\\ude00\",\"tag\":\"caf\\u00e9\"}");
    options.whitespace = .indent_2;
    try expect_text(Named, &named, options, "{\n  \"\\u00f1\": \"\\u007f\\u00e9\\u2028\\ud83d\\ude00\",\n  \"tag\": \"caf\\u00e9\"\n}");
}
