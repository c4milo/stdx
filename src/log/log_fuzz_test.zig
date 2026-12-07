//! The fuzzer's test of the `log` module: a record of values of any bytes reads back through the
//! independent reader of logfmt_parser_test.zig (invariant 22). The record holds one line feed, its
//! last byte. Each value reads back as its bytes, or, when it was cut, as its first bytes and the
//! cut mark (decision 91, **Values from the network**).

const std = @import("std");
const testing = std.testing;
const fuzz_input = @import("fuzz_input");
const constants = @import("constants.zig");
const Logger = @import("logger.zig").Logger;
const Hex = @import("value.zig").Hex;
const parser = @import("logfmt_parser_test.zig");

/// The longest string the fuzzer gives.
const string_len_max = 256;

/// The largest `value_len_max` the property takes. With it, the context of `init_with` fits
/// `context_len_max` bytes, even when each byte of the string goes out as a `\x` escape.
const value_len_limit = 100;

/// The most continuation bytes a cut backs up over: those of one character (RFC 3629 §3).
const continuation_len_max = 3;

/// The digits of one byte as hex, and the base of a number's digits.
const hex_digits_per_byte = 2;
const decimal_base = 10;

/// The pairs of each record of the property, in order.
const pair_names = [_][]const u8{ "time", "level", "prefix", "msg", "context", "string", "hex", "number", "optional" };

const Fuzzed = Logger(.{ .level = .debug });

test "fuzz a record of any bytes against the independent reader" {
    try testing.fuzz({}, fuzz_one, .{ .corpus = &.{
        seed("", "", 64, 0, 0),
        seed("served", "api", 64, 200, 1_796_576_645_123),
        seed("a b\n\r\t\"\\", "a=b", 3, 7, 0),
        seed("\x00\x1b[2J\x7f\xc2\x9b\xff", "\x1b", 100, 1 << 63, 0),
        seed("ab€d€€", "ñ", 5, 3, 1),
        seed("\xe2\x82\xe2\x82\xac", "", 2, 9, 2),
        seed("😀", "", 3, 4, 3),
    } });
}

/// The entry that `fuzz_one` reads as these values. `value_len_max` and `milliseconds` are
/// offsets from the least value each takes.
fn seed(
    comptime string: []const u8,
    comptime prefix: []const u8,
    comptime value_len_max: u64,
    comptime number: u64,
    comptime milliseconds: u64,
) []const u8 {
    return fuzz_input.slice(string) ++ fuzz_input.slice(prefix) ++ fuzz_input.value(value_len_max - 1) ++
        fuzz_input.value(number) ++ fuzz_input.value(milliseconds);
}

fn fuzz_one(_: void, smith: *testing.Smith) anyerror!void {
    var string: [string_len_max]u8 = undefined;
    const string_len = smith.slice(&string);
    var prefix: [constants.prefix_len_max]u8 = undefined;
    const prefix_len = smith.slice(&prefix);
    const value_len_max: u32 = @intCast(constants.value_len_min + smith.value(u64) % value_len_limit);
    const number: i64 = @bitCast(smith.value(u64));
    const span: u64 = @intCast(constants.unix_milliseconds_max - constants.unix_milliseconds_min + 1);
    const milliseconds = constants.unix_milliseconds_min + @as(i64, @intCast(smith.value(u64) % span));
    try reads_back(string[0..string_len], prefix[0..prefix_len], value_len_max, number, milliseconds);
}

fn reads_back(string: []const u8, prefix: []const u8, value_len_max: u32, number: i64, milliseconds: i64) !void {
    var root: Fuzzed = undefined;
    root.init(&.{ .prefix = prefix, .value_len_max = value_len_max });
    var child: Fuzzed = undefined;
    try child.init_with(&root, .{ .context = string });
    var output: [constants.record_len_max]u8 = undefined;
    const optional: ?[]const u8 = if (number & 1 == 0) null else string;
    const record = try child.format(.info, &output, &.{ .time = .{ .unix_milliseconds = milliseconds } }, "fuzzed record", .{
        .string = string,
        .hex = Hex{ .bytes = string },
        .number = number,
        .optional = optional,
    });
    try testing.expectEqual(1, std.mem.count(u8, record, "\n"));
    var parsed: parser.Parsed = .{};
    try parser.parse(record, &parsed);
    const pairs = parsed.slice();
    try expect_pairs(pairs, prefix.len > 0);
    if (prefix.len > 0) try testing.expectEqualStrings(prefix, value_of(pairs, "prefix").?);
    try testing.expectEqualStrings("info", value_of(pairs, "level").?);
    try testing.expectEqualStrings("fuzzed record", value_of(pairs, "msg").?);
    try expect_cut(string, value_len_max, value_of(pairs, "context").?);
    try expect_cut(string, value_len_max, value_of(pairs, "string").?);
    try expect_hex(string, value_len_max, value_of(pairs, "hex").?);
    try testing.expectEqual(number, try std.fmt.parseInt(i64, value_of(pairs, "number").?, decimal_base));
    if (optional == null) return testing.expectEqual(null, value_of(pairs, "optional"));
    try expect_cut(string, value_len_max, value_of(pairs, "optional").?);
}

/// The value of the first pair named `name`. `expect_pairs` checked that each name is there.
fn value_of(pairs: []const parser.Pair, name: []const u8) ?[]const u8 {
    for (pairs) |pair| {
        if (std.mem.eql(u8, pair.name, name)) return pair.value;
    }
    unreachable;
}

/// Checks that the pairs are those of `pair_names`, in order, with no `prefix` when the logger has
/// none.
fn expect_pairs(pairs: []const parser.Pair, has_prefix: bool) !void {
    const pair_count = if (has_prefix) pair_names.len else pair_names.len - 1;
    try testing.expectEqual(pair_count, pairs.len);
    var index: usize = 0;
    for (pair_names) |name| {
        if (!has_prefix and std.mem.eql(u8, name, "prefix")) continue;
        try testing.expectEqualStrings(name, pairs[index].name);
        index += 1;
    }
    try testing.expectEqual(constants.time_text_len, value_of(pairs, "time").?.len);
}

/// Checks that `read` is `bytes`, or, when `bytes` is longer than `value_len_max`, the first bytes
/// of `bytes` and the cut mark. The cut keeps `value_len_max` bytes at most, and backs up over the
/// continuation bytes of one character at most.
fn expect_cut(bytes: []const u8, value_len_max: u32, read: []const u8) !void {
    if (bytes.len <= value_len_max) return testing.expectEqualSlices(u8, bytes, read);
    try testing.expect(std.mem.endsWith(u8, read, constants.cut_mark));
    const kept = read[0 .. read.len - constants.cut_mark.len];
    try testing.expect(kept.len <= value_len_max);
    try testing.expect(kept.len + continuation_len_max >= value_len_max);
    try testing.expectEqualSlices(u8, bytes[0..kept.len], kept);
    // A cut of UTF-8 keeps whole characters (RFC 3629 §3).
    if (std.unicode.utf8ValidateSlice(bytes)) try testing.expect(std.unicode.utf8ValidateSlice(kept));
}

/// Checks that `read` is the hex of the bytes of `bytes` whose digits fit `value_len_max`, then
/// the cut mark when a byte did not fit.
fn expect_hex(bytes: []const u8, value_len_max: u32, read: []const u8) !void {
    const kept_len = @min(bytes.len, value_len_max / hex_digits_per_byte);
    var digits: [string_len_max * hex_digits_per_byte]u8 = undefined;
    const expected = try std.fmt.bufPrint(&digits, "{x}", .{bytes[0..kept_len]});
    if (kept_len == bytes.len) return testing.expectEqualStrings(expected, read);
    try testing.expect(std.mem.endsWith(u8, read, constants.cut_mark));
    try testing.expectEqualStrings(expected, read[0 .. read.len - constants.cut_mark.len]);
}
