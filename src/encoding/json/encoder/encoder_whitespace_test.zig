//! Tests for the whitespace of an indented text (decision 98): each place a line starts, an
//! object and an array with nothing in them, the line at the deepest level, and the same bytes
//! under every split of the input and the output a seed draws, with the state moved between calls
//! (invariants 5 and 12). `indent_by_rule` writes the indented form of a text that holds no
//! whitespace, by rules of its own, for the seeded and the fuzzed lists of round_trip_test.zig.

const std = @import("std");
const testing = std.testing;
const codec = @import("codec");
const platform = @import("platform");
const constants = @import("../constants.zig");
const claims = @import("../claims.zig");
const encoder_file = @import("encoder.zig");
const Encoder = encoder_file.Encoder;
const Escapes = encoder_file.Escapes;
const Token = encoder_file.Token;
const Framing = @import("../framing.zig").Framing;
const encoder_test = @import("encoder_test.zig");
const Item = encoder_test.Item;
const with = encoder_test.with;

/// The claims each text is written under: all on, claim J15's entry off so that each token
/// reaches the gate of claim J9, the scalar paths, and the vector paths.
const claim_sets = .{ claims.Claims{}, claims.Claims{ .encoder_token_entry = false }, claims.scalar, claims.vector };

/// Requires `items` to encode to `expected` with `.indent_2`: one call a token under each set of
/// claims, and under every seed's split.
fn expect_indented(framing: Framing, escapes: Escapes, items: []const Item, expected: []const u8) !void {
    var output: [encoder_test.text_len_max]u8 = undefined;
    inline for (claim_sets) |claims_used| {
        const len = try encoder_test.encode_whole_spaced(claims_used, platform.CpuFeatures.detect(), framing, escapes, .indent_2, items, &output);
        try testing.expectEqualStrings(expected, output[0..len]);
    }
    for (0..encoder_test.split_seeds) |seed| {
        var split_output: [encoder_test.text_len_max]u8 = undefined;
        const split_len = try encoder_test.encode_split_spaced(framing, escapes, .indent_2, items, split_output[0..expected.len], seed);
        try testing.expectEqualStrings(expected, split_output[0..split_len]);
    }
}

/// The numbers of `record`'s members `count`, `delta` and `ratio`.
const record_count = 7;
const record_delta = -3;
const record_fraction = 5;

/// An object that holds a value of each kind, an object and an array inside each other, and an
/// object and an array with nothing in them.
const record = [_]Item{
    .{ .token = .begin_object },
    with(.name, "name"),
    with(.string, "a \"b\"\n"),
    with(.name, "count"),
    .{ .token = .{ .unsigned = record_count } },
    with(.name, "delta"),
    .{ .token = .{ .signed = record_delta } },
    with(.name, "ratio"),
    .{ .token = .{ .decimal = .{ .negative = false, .integer = 1, .fraction = record_fraction, .fraction_digits = 1 } } },
    with(.name, "digest"),
    with(.hex, "\x01\xff"),
    with(.name, "size"),
    with(.number, "1e3"),
    with(.name, "ok"),
    .{ .token = .{ .boolean = true } },
    with(.name, "none"),
    .{ .token = .null },
    with(.name, "origin"),
    .{ .token = .begin_object },
    with(.name, "x"),
    .{ .token = .{ .signed = 0 } },
    .{ .token = .end_object },
    with(.name, "list"),
    .{ .token = .begin_array },
    .{ .token = .begin_array },
    .{ .token = .end_array },
    .{ .token = .begin_object },
    .{ .token = .end_object },
    .{ .token = .begin_array },
    .{ .token = .{ .boolean = false } },
    .{ .token = .end_array },
    .{ .token = .end_array },
    with(.name, "empty"),
    .{ .token = .begin_object },
    .{ .token = .end_object },
    .{ .token = .end_object },
};

const record_text =
    \\{
    \\  "name": "a \"b\"\n",
    \\  "count": 7,
    \\  "delta": -3,
    \\  "ratio": 1.5,
    \\  "digest": "01ff",
    \\  "size": 1e3,
    \\  "ok": true,
    \\  "none": null,
    \\  "origin": {
    \\    "x": 0
    \\  },
    \\  "list": [
    \\    [],
    \\    {},
    \\    [
    \\      false
    \\    ]
    \\  ],
    \\  "empty": {}
    \\}
;

test "an indented text puts each member and each element on a line of its level" {
    try expect_indented(.text, .required, &record, record_text);
}

test "a text that is one value, or an object or an array with nothing in it, takes no whitespace" {
    try expect_indented(.text, .required, &.{.{ .token = .{ .unsigned = 42 } }}, "42");
    try expect_indented(.text, .required, &.{with(.string, "a b")}, "\"a b\"");
    try expect_indented(.text, .required, &.{.{ .token = .null }}, "null");
    try expect_indented(.text, .required, &.{ .{ .token = .begin_object }, .{ .token = .end_object } }, "{}");
    try expect_indented(.text, .required, &.{ .{ .token = .begin_array }, .{ .token = .end_array } }, "[]");
}

test "an indented text of a sequence keeps its record separator and its one line feed (RFC 7464 §2.2)" {
    const items = [_]Item{ .{ .token = .begin_array }, .{ .token = .{ .unsigned = 1 } }, .{ .token = .{ .unsigned = 2 } }, .{ .token = .end_array } };
    try expect_indented(.sequence, .required, &items, "\x1e[\n  1,\n  2\n]\n");
    try expect_indented(.sequence, .required, &.{.{ .token = .null }}, "\x1enull\n");
}

test "an indented text takes the escapes of decision 94 too" {
    const items = [_]Item{ .{ .token = .begin_object }, with(.name, "a\x7f"), with(.string, "\u{2028}"), .{ .token = .end_object } };
    try expect_indented(.text, .controls_and_separators, &items, "{\n  \"a\\u007f\": \"\\u2028\"\n}");
}

/// The arrays inside each other whose lines pass one copy of spaces.
const nested_levels = 40;

test "a line deeper than one copy of spaces is whole under every split" {
    comptime std.debug.assert(nested_levels * constants.indent_2_len > constants.indent_piece_len);
    var items: [2 * nested_levels + 1]Item = undefined;
    @memset(items[0..nested_levels], .{ .token = .begin_array });
    items[nested_levels] = .{ .token = .{ .boolean = true } };
    @memset(items[nested_levels + 1 ..], .{ .token = .end_array });
    var minified: [2 * nested_levels + constants.literal_true.len]u8 = undefined;
    const minified_len = try encoder_test.encode_whole(.{}, .text, &items, &minified);
    var expected: [encoder_test.text_len_max]u8 = undefined;
    const expected_len = try indent_by_rule(minified[0..minified_len], &expected);
    // Each array but the first starts a line, and so do the value and the end of each array.
    try testing.expectEqual(2 * nested_levels, std.mem.count(u8, expected[0..expected_len], "\n"));
    try testing.expectEqual(2 * nested_levels * nested_levels, std.mem.count(u8, expected[0..expected_len], " "));
    try expect_indented(.text, .required, &items, expected[0..expected_len]);
}

/// What a text holds, counted as its pieces leave the encoder, so no buffer holds it whole.
const Tally = struct {
    /// A space that is no divisor of `constants.indent_piece_len`, so a call ends inside a copy.
    const space_len = 48;

    len: usize = 0,
    line_feeds: usize = 0,
    spaces: usize = 0,
    /// The spaces of the run in progress, and of the longest run so far.
    run: usize = 0,
    run_max: usize = 0,

    fn token(self: *Tally, encoder: *Encoder, value: Token) !void {
        var space: [space_len]u8 = undefined;
        for (0..constants.indent_len_max / space_len + constants.token_parts) |_| {
            const progress = try encoder.encode(value, "", &space);
            for (space[0..progress.written]) |byte| self.count(byte);
            if (progress.status != .needs_space) return;
            try testing.expectEqual(space_len, progress.written);
        }
        return error.TestNoProgress;
    }

    fn count(self: *Tally, byte: u8) void {
        self.len += 1;
        if (byte == constants.line_feed) self.line_feeds += 1;
        self.run = if (byte == constants.space) self.run + 1 else 0;
        if (byte == constants.space) self.spaces += 1;
        self.run_max = @max(self.run_max, self.run);
    }
};

test "the line at the deepest level starts with indent_len_max spaces" {
    var encoder: Encoder = undefined;
    encoder.init(.text, .required, .indent_2, platform.CpuFeatures.detect());
    var tally: Tally = .{};
    for (0..constants.depth_max) |_| try tally.token(&encoder, .begin_array);
    try tally.token(&encoder, .null);
    for (0..constants.depth_max) |_| try tally.token(&encoder, .end_array);
    try testing.expect(encoder.is_done());
    const levels: usize = constants.depth_max;
    try testing.expectEqual(constants.indent_len_max, tally.run_max);
    try testing.expectEqual(2 * levels, tally.line_feeds);
    try testing.expectEqual(constants.indent_2_len * levels * levels, tally.spaces);
    try testing.expectEqual(2 * levels + constants.literal_null.len + tally.line_feeds + tally.spaces, tally.len);
}

/// Encodes `items` with `.indent_2` in batches of every item left, with `space_len` bytes of space
/// a call, and returns the bytes written.
fn encode_batches(items: []const Item, output: []u8, space_len: usize) !usize {
    var encoder: Encoder = undefined;
    encoder.init(.text, .required, .indent_2, platform.CpuFeatures.detect());
    var rest: [record.len]Encoder.Item = undefined;
    for (rest[0..items.len], items) |*entry, item| entry.* = .{ .token = item.token, .octets = item.octets };
    var index: usize = 0;
    var written: usize = 0;
    // Each call with space writes a byte at least.
    for (0..output.len + 1) |_| {
        const space = output[written..][0..@min(space_len, output.len - written)];
        const batch = try encoder.encode_batch(rest[index..items.len], space);
        written += batch.written;
        if (batch.status == .done) return written;
        try testing.expectEqual(codec.Status.needs_space, batch.status);
        index += batch.items;
        rest[index].octets = rest[index].octets[batch.consumed..];
    }
    return error.TestNoProgress;
}

test "batches write an indented text as one token a call does, whatever the space of each call" {
    for (1..record_text.len + 1) |space_len| {
        var output: [record_text.len]u8 = undefined;
        const len = try encode_batches(&record, &output, space_len);
        try testing.expectEqualStrings(record_text, output[0..len]);
    }
}

test "the rules of indent_by_rule give the text that the encoder writes" {
    var minified: [encoder_test.text_len_max]u8 = undefined;
    const minified_len = try encoder_test.encode_whole(.{}, .text, &record, &minified);
    var indented: [encoder_test.text_len_max]u8 = undefined;
    const indented_len = try indent_by_rule(minified[0..minified_len], &indented);
    try testing.expectEqualStrings(record_text, indented[0..indented_len]);
}

/// Writes into `output` the indented form of `minified`, a text with no whitespace outside its
/// strings, and returns its length. It reads the text's bytes and knows no token: a line starts
/// after each value separator, after the beginning of an object or an array that holds a value,
/// and before the end of one, and a space follows each name separator.
pub fn indent_by_rule(minified: []const u8, output: []u8) !usize {
    var indenter: Indenter = .{ .writer = codec.Writer.init(output) };
    for (minified, 0..) |byte, index| {
        const next: ?u8 = if (index + 1 < minified.len) minified[index + 1] else null;
        if (indenter.in_string) try indenter.string_byte(byte) else try indenter.structure_byte(byte, next);
    }
    return indenter.writer.position;
}

const Indenter = struct {
    writer: codec.Writer,
    depth: usize = 0,
    in_string: bool = false,
    /// Whether the byte before was a reverse solidus that escapes this one (RFC 8259 §7).
    escaped: bool = false,
    /// Whether the byte before began an object or an array.
    began: bool = false,

    fn string_byte(self: *Indenter, byte: u8) !void {
        try self.writer.write_octet(byte);
        if (self.escaped) {
            self.escaped = false;
        } else if (byte == constants.reverse_solidus) {
            self.escaped = true;
        } else if (byte == constants.quotation_mark) {
            self.in_string = false;
        }
    }

    fn structure_byte(self: *Indenter, byte: u8, next: ?u8) !void {
        const begins = byte == constants.begin_object or byte == constants.begin_array;
        const ends = byte == constants.end_object or byte == constants.end_array;
        if (ends) {
            self.depth -= 1;
            if (!self.began) try self.line();
        }
        try self.writer.write_octet(byte);
        if (begins) {
            self.depth += 1;
            if (next != constants.end_object and next != constants.end_array) try self.line();
        }
        if (byte == constants.value_separator) try self.line();
        if (byte == constants.name_separator) try self.writer.write_octet(constants.space);
        self.in_string = byte == constants.quotation_mark;
        self.began = begins;
    }

    fn line(self: *Indenter) !void {
        try self.writer.write_octet(constants.line_feed);
        for (0..self.depth * constants.indent_2_len) |_| try self.writer.write_octet(constants.space);
    }
};
