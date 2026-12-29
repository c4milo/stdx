//! Tests for the escapes that `Escapes` adds, each `\u` and four lowercase digits. With
//! `controls_and_separators` (decision 94), DEL, each C1 control, U+2028 and U+2029 go out so. With
//! `non_ascii` (decision 98 as amended), DEL and each character outside ASCII do. Each other
//! character goes out as `Escapes.required` writes it. The bytes are the same under each claim,
//! under each split a seed draws, and through a batch (invariant 5).

const std = @import("std");
const testing = std.testing;
const platform = @import("platform");
const claims = @import("../claims.zig");
const encoder_file = @import("encoder.zig");
const Encoder = encoder_file.Encoder;
const Escapes = encoder_file.Escapes;
const constants = @import("../constants.zig");
const encoder_test = @import("encoder_test.zig");
const Item = encoder_test.Item;
const with = encoder_test.with;

/// The claims a test encodes under: each on, each off, and each fast path alone.
const claim_sets = [_]claims.Claims{
    .{},
    claims.scalar,
    claims.vector,
    .{ .encoder_token_entry = false },
    .{ .encoder_token_entry = false, .encoder_fast_path = false },
    .{ .encoder_token_entry = false, .encoder_fast_path = false, .encoder_string_vectors = false },
};

/// Requires `items` to encode to `expected` with `escapes`: one call a token under each claim set,
/// under each seed's split, and in one batch.
fn expect_escaped(escapes: Escapes, items: []const Item, expected: []const u8) !void {
    var output: [encoder_test.text_len_max]u8 = undefined;
    const features = platform.CpuFeatures.detect();
    inline for (claim_sets) |claims_used| {
        const len = try encoder_test.encode_whole_escaped(claims_used, features, .text, escapes, items, &output);
        try testing.expectEqualStrings(expected, output[0..len]);
        try testing.expectEqualStrings(expected, output[0..try encode_batch(claims_used, escapes, items, &output)]);
    }
    for (0..encoder_test.split_seeds) |seed| {
        const len = try encoder_test.encode_split_escaped(.text, escapes, items, output[0..expected.len], seed);
        try testing.expectEqualStrings(expected, output[0..len]);
    }
}

/// The most items a test's text takes.
const items_max = 16;

/// Encodes `items` in one batch with `escapes`, and returns the octets written.
fn encode_batch(comptime claims_used: claims.Claims, escapes: Escapes, items: []const Item, output: []u8) !usize {
    var batch_items: [items_max]Encoder.Item = undefined;
    for (items, 0..) |item, index| batch_items[index] = .{ .token = item.token, .octets = item.octets };
    var encoder: Encoder = undefined;
    encoder.init(.text, escapes, .minified, platform.CpuFeatures.detect());
    const batch = try encoder.encode_batch_with(claims_used, batch_items[0..items.len], output);
    try testing.expectEqual(.done, batch.status);
    try testing.expectEqual(items.len, batch.items);
    return batch.written;
}

/// Requires `items` to be refused as not UTF-8 with `escapes`, in one call a token and
/// under each split.
fn expect_refused(escapes: Escapes, items: []const Item) !void {
    var output: [encoder_test.text_len_max]u8 = undefined;
    const features = platform.CpuFeatures.detect();
    inline for (claim_sets) |claims_used| {
        try testing.expectError(error.InvalidUtf8, encoder_test.encode_whole_escaped(claims_used, features, .text, escapes, items, &output));
    }
    for (0..encoder_test.split_seeds) |seed| {
        try testing.expectError(error.InvalidUtf8, encoder_test.encode_split_escaped(.text, escapes, items, &output, seed));
    }
}

test "each code point to U+00A0 escapes as RFC 8259 §7 asks, and DEL and C1 as \\u and four digits" {
    var octets: [0x80 + 0x21 * 2]u8 = undefined;
    var expected: [1 + 0xa1 * 6 + 1]u8 = undefined;
    var octets_len: usize = 0;
    var expected_len: usize = 1;
    expected[0] = '"';
    for (0..0xa1) |code_point| {
        var character: [2]u8 = undefined;
        const character_len = try std.unicode.utf8Encode(@intCast(code_point), &character);
        @memcpy(octets[octets_len..][0..character_len], character[0..character_len]);
        octets_len += character_len;
        const escape = expected_escape(@intCast(code_point), character[0..character_len], expected[expected_len..]);
        expected_len += escape.len;
    }
    expected[expected_len] = '"';
    expected_len += 1;
    try expect_escaped(.controls_and_separators, &.{with(.string, octets[0..octets_len])}, expected[0..expected_len]);
}

/// The octets RFC 8259 §7 and decision 94 write for `code_point`, written into `space`: the oracle
/// of the test above, which names each case apart from the code it tests.
fn expected_escape(code_point: u8, character: []const u8, space: []u8) []const u8 {
    const short = switch (code_point) {
        '"' => "\\\"",
        '\\' => "\\\\",
        '\x08' => "\\b",
        '\x0c' => "\\f",
        '\n' => "\\n",
        '\r' => "\\r",
        '\t' => "\\t",
        else => "",
    };
    if (short.len > 0) {
        @memcpy(space[0..short.len], short);
        return space[0..short.len];
    }
    if (code_point < ' ' or (code_point >= '\x7f' and code_point <= '\x9f')) {
        return std.fmt.bufPrint(space, "\\u{x:0>4}", .{code_point}) catch unreachable;
    }
    @memcpy(space[0..character.len], character);
    return space[0..character.len];
}

test "U+2028 and U+2029 escape, and their neighbours go out as they are" {
    try expect_escaped(.controls_and_separators, &.{with(.string, "\u{2027}\u{2028}\u{2029}\u{202a}")}, "\"\u{2027}\\u2028\\u2029\u{202a}\"");
    try expect_escaped(.controls_and_separators, &.{with(.string, "a\u{2028}b\u{2029}c")}, "\"a\\u2028b\\u2029c\"");
    try expect_escaped(.controls_and_separators, &.{with(.string, "\u{fffd} \u{1f600} caf\u{e9} \u{a0}\u{ff}")}, "\"\u{fffd} \u{1f600} caf\u{e9} \u{a0}\u{ff}\"");
    // Two octets whose second is at most 0x9F, after a first octet past 0xC2.
    try expect_escaped(.controls_and_separators, &.{with(.string, "\u{c0}\u{df}\u{100}\u{7df}")}, "\"\u{c0}\u{df}\u{100}\u{7df}\"");
}

test "a DEL in a run of plain ASCII escapes, wherever the run puts it" {
    const plain = "abcdefghijklmnopqrstuvwxyz0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    try expect_escaped(.controls_and_separators, &.{with(.string, plain ++ "\x7f" ++ plain)}, "\"" ++ plain ++ "\\u007f" ++ plain ++ "\"");
    try expect_escaped(.controls_and_separators, &.{with(.string, "\x7f" ++ plain ++ "\x7f")}, "\"\\u007f" ++ plain ++ "\\u007f\"");
    try expect_escaped(.controls_and_separators, &.{with(.string, "\x7f\x7f")}, "\"\\u007f\\u007f\"");
}

test "a name takes the escapes of a string, and the other tokens go out as they are" {
    const items = [_]Item{
        .{ .token = .begin_object },
        with(.name, "a\x7f\u{85}"),
        .{ .token = .{ .unsigned = 7 } },
        with(.name, "b"),
        .{ .token = .begin_array },
        with(.string, "\u{2029}"),
        with(.hex, "\x7f"),
        with(.number, "-1.5"),
        .{ .token = .null },
        .{ .token = .end_array },
        .{ .token = .end_object },
    };
    try expect_escaped(.controls_and_separators, &items, "{\"a\\u007f\\u0085\":7,\"b\":[\"\\u2029\",\"7f\",-1.5,null]}");
}

test "the escapes RFC 8259 §7 requires alone write DEL, C1, U+2028 and U+2029 as they are" {
    const octets = "\x7f\u{80}\u{9f}\u{2028}\u{2029}";
    var output: [encoder_test.text_len_max]u8 = undefined;
    const features = platform.CpuFeatures.detect();
    inline for (claim_sets) |claims_used| {
        const len = try encoder_test.encode_whole_escaped(claims_used, features, .text, .required, &.{with(.string, octets)}, &output);
        try testing.expectEqualStrings("\"" ++ octets ++ "\"", output[0..len]);
    }
}

test "a string that is not UTF-8 is refused with the escapes that each option adds (RFC 8259 §8.1)" {
    for ([_]Escapes{ .controls_and_separators, .non_ascii }) |escapes| {
        try expect_refused(escapes, &.{with(.string, "\xc2")});
        try expect_refused(escapes, &.{with(.string, "\xc2A")});
        try expect_refused(escapes, &.{with(.string, "\xe2\x80")});
        try expect_refused(escapes, &.{with(.string, "\x80")});
        try expect_refused(escapes, &.{with(.string, "\xe2\x80\xa8\xa8")});
        try expect_refused(escapes, &.{with(.string, "\xc0\x85")});
    }
}

test "non_ascii escapes DEL and each character outside ASCII, a surrogate pair past U+FFFF" {
    const plain = "abcdefghijklmnopqrstuvwxyz0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    try expect_escaped(.non_ascii, &.{with(.string, " ~\"\\\n\x1f\x7f\u{80}\u{9f}\u{a0}\u{ff}")}, "\" ~\\\"\\\\\\n\\u001f\\u007f\\u0080\\u009f\\u00a0\\u00ff\"");
    try expect_escaped(.non_ascii, &.{with(.string, "\u{7ff}\u{800}\u{2028}\u{d7ff}\u{e000}\u{ffff}")}, "\"\\u07ff\\u0800\\u2028\\ud7ff\\ue000\\uffff\"");
    // RFC 8259 §7 gives the pair of U+1D11E.
    try expect_escaped(.non_ascii, &.{with(.string, "\u{10000}\u{1d11e}\u{10ffff}")}, "\"\\ud800\\udc00\\ud834\\udd1e\\udbff\\udfff\"");
    try expect_escaped(.non_ascii, &.{with(.string, plain ++ "\u{e9}" ++ plain ++ "\x7f")}, "\"" ++ plain ++ "\\u00e9" ++ plain ++ "\\u007f\"");
    const items = [_]Item{ .{ .token = .begin_object }, with(.name, "\u{f1}"), with(.string, "\u{1f600}"), .{ .token = .end_object } };
    try expect_escaped(.non_ascii, &items, "{\"\\u00f1\":\"\\ud83d\\ude00\"}");
}

test "non_ascii escapes every character outside ASCII as its UTF-16 code units" {
    const features = platform.CpuFeatures.detect();
    var code_point: u21 = constants.non_ascii_min;
    while (code_point <= constants.code_point_max) : (code_point += 1) {
        if (std.unicode.isSurrogateCodepoint(code_point)) continue;
        var character: [constants.utf8_len_max]u8 = undefined;
        const character_len = try std.unicode.utf8Encode(code_point, &character);
        var units: [2]u16 = undefined;
        const units_len = try std.unicode.utf8ToUtf16Le(&units, character[0..character_len]);
        var expected: [2 + constants.surrogate_pair_escape_len]u8 = undefined;
        const first = std.mem.littleToNative(u16, units[0]);
        const text = if (units_len == 1)
            try std.fmt.bufPrint(&expected, "\"\\u{x:0>4}\"", .{first})
        else
            try std.fmt.bufPrint(&expected, "\"\\u{x:0>4}\\u{x:0>4}\"", .{ first, std.mem.littleToNative(u16, units[1]) });
        var encoder: Encoder = undefined;
        encoder.init(.text, .non_ascii, .minified, features);
        var output: [expected.len]u8 = undefined;
        const progress = try encoder.encode(.{ .string = .last }, character[0..character_len], &output);
        try testing.expectEqual(.done, progress.status);
        try testing.expectEqualStrings(text, output[0..progress.written]);
    }
}

test "an encoder that init starts again after a refusal holds no octet of the refused character" {
    var encoder: Encoder = undefined;
    var output: [encoder_test.text_len_max]u8 = undefined;
    encoder.init(.text, .controls_and_separators, .minified, platform.CpuFeatures.detect());
    _ = try encoder.encode(.{ .string = .more }, "\xe2\x80", &output);
    try testing.expectError(error.InvalidUtf8, encoder.encode(.{ .string = .last }, "A", &output));
    encoder.init(.text, .controls_and_separators, .minified, platform.CpuFeatures.detect());
    const progress = try encoder.encode(.{ .string = .last }, "\u{85}", &output);
    try testing.expectEqualStrings("\"\\u0085\"", output[0..progress.written]);
}
