//! The fuzzer's test of the `log` module: a record of values of any bytes reads back through the
//! independent reader of logfmt_parser_test.zig (invariant 22). The record holds one line feed, its
//! last byte. Each value reads back as its bytes, or, when it was cut, as its first bytes and the
//! cut mark (decision 91, **Values from the network**). Each byte outside a UTF-8 character reads
//! back as U+FFFD (decision 94). A redacted field reads back as the mark, and a hashed one as the
//! token of `std.crypto`'s HMAC-SHA-256 (decision 92).
//!
//! log.zig compiles this file only in a build with `crypto`. `test-log` builds `log` twice, and
//! Zig's fuzzer locks a corpus by the name of its test, so `--fuzz` cannot run the test twice.

const std = @import("std");
const testing = std.testing;
const fuzz_input = @import("fuzz_input");
const constants = @import("constants.zig");
const logfmt = @import("logfmt.zig");
const mask = @import("mask.zig");
const crypto = @import("crypto");
const Logger = @import("logger.zig").Logger;
const Hex = @import("value.zig").Hex;
const parser = @import("logfmt_parser_test.zig");

/// The longest string the fuzzer gives.
const string_len_max = 256;

/// The largest `value_len_max` the property takes. With it, the context of `init_with` fits
/// `context_len_max` bytes, even when each byte of the string goes out as a `\u` escape of six
/// bytes.
const value_len_limit = 80;

/// The most continuation bytes a cut backs up over: those of one character (RFC 3629 §3).
const continuation_len_max = 3;

/// The digits of one byte as hex, and the base of a number's digits.
const hex_digits_per_byte = 2;
const decimal_base = 10;

/// U+FFFD's UTF-8, which a reader gets for each byte outside a character (decision 94).
const replacement = "\u{fffd}";

/// The pairs of each record of the property, in order.
const pair_names = [_][]const u8{ "time", "level", "caller", "prefix", "msg", "context", "string", "hex", "number", "optional", "redacted", "hashed" };

const Fuzzed = Logger(.{ .level = .debug, .masks = &.{
    .{ .name = "redacted", .mask = .redact },
    .{ .name = "hashed", .mask = .keyed_hash },
} });

/// Each byte of the property's key.
const key_byte = 0x5a;
const fuzz_key: [constants.keyed_hash_key_len]u8 = @splat(key_byte);

/// A fixed source for the context, which writes zeros. HMAC draws nothing from it.
fn zeros(_: *anyopaque, bytes: []u8) void {
    @memset(bytes, 0);
}

/// The key of the field `hashed`, and the hash of a context over no CPU feature.
fn fuzz_keyed_hash(state: *u8) mask.KeyedHash {
    return .{ .key = fuzz_key, .hash = crypto.init(.{}, .{ .ptr = state, .fillFn = zeros }).hash };
}

test "fuzz a record of any bytes against the independent reader" {
    try testing.fuzz({}, fuzz_one, .{ .corpus = &.{
        seed("", "", 64, 0, 0),
        seed("served", "api", 64, 200, 1_796_576_645_123),
        seed("a b\n\r\t\"\\", "a=b", 3, 7, 0),
        seed("\x00\x1b[2J\x7f\xc2\x9b\xff", "\x1b", 80, 1 << 63, 0),
        seed("ab€d€€", "ñ", 5, 3, 1),
        seed("\xe2\x82\xe2\x82\xac", "", 2, 9, 2),
        seed("😀", "", 3, 4, 3),
        seed("null", "null", 64, 5, 4),
        seed("a\\b\xc2\xa0\xef\xbf\xbd", "a\\b", 64, 6, 5),
        seed("src/a b/main.zig", "\xef\xbf\xbd", 4, 1, 6),
        seed("😀\x80\x80", "", 4, 1, 7),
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
    var string: [string_len_max + 1]u8 = undefined;
    const string_len = smith.slice(string[0..string_len_max]);
    // The caller's file is the string too, and a `SourceLocation` ends its file with a zero.
    string[string_len] = 0;
    var prefix: [constants.prefix_len_max]u8 = undefined;
    const prefix_len = smith.slice(&prefix);
    const value_len_max: u32 = @intCast(constants.value_len_min + smith.value(u64) % value_len_limit);
    const number: i64 = @bitCast(smith.value(u64));
    const span: u64 = @intCast(constants.unix_milliseconds_max - constants.unix_milliseconds_min + 1);
    const milliseconds = constants.unix_milliseconds_min + @as(i64, @intCast(smith.value(u64) % span));
    try reads_back(string[0..string_len :0], prefix[0..prefix_len], value_len_max, number, milliseconds);
}

fn reads_back(string: [:0]const u8, prefix: []const u8, value_len_max: u32, number: i64, milliseconds: i64) !void {
    var state: u8 = 0;
    var root: Fuzzed = undefined;
    root.init(&.{ .prefix = prefix, .value_len_max = value_len_max, .keyed_hash = fuzz_keyed_hash(&state) });
    var child: Fuzzed = undefined;
    try child.init_with(&root, .{ .context = string });
    var output: [constants.record_len_max]u8 = undefined;
    const optional: ?[]const u8 = if (number & 1 == 0) null else string;
    const line: u32 = @truncate(@as(u64, @bitCast(number)));
    const caller: std.builtin.SourceLocation = .{ .module = "m", .file = string, .fn_name = "f", .line = line, .column = 1 };
    const record = try child.format(.info, &output, &.{ .time = .{ .unix_milliseconds = milliseconds }, .caller = caller }, "fuzzed record", .{
        .string = string,
        .hex = Hex{ .bytes = string },
        .number = number,
        .optional = optional,
        .redacted = string,
        .hashed = string,
    });
    try testing.expectEqual(1, std.mem.count(u8, record, "\n"));
    var parsed: parser.Parsed = .{};
    try parser.parse(record, &parsed);
    const pairs = parsed.slice();
    try expect_pairs(pairs, prefix.len > 0);
    var expected: [string_len_max * replacement.len]u8 = undefined;
    if (prefix.len > 0) try testing.expectEqualStrings(replaced(prefix, &expected), value_of(pairs, "prefix").?);
    try testing.expectEqualStrings("info", value_of(pairs, "level").?);
    try expect_caller(string, line, value_of(pairs, "caller").?);
    try testing.expectEqualStrings("fuzzed record", value_of(pairs, "msg").?);
    try expect_cut(string, value_len_max, value_of(pairs, "context").?);
    try expect_cut(string, value_len_max, value_of(pairs, "string").?);
    try expect_hex(string, value_len_max, value_of(pairs, "hex").?);
    try testing.expectEqual(number, try std.fmt.parseInt(i64, value_of(pairs, "number").?, decimal_base));
    try testing.expectEqualStrings(constants.redact_mark, value_of(pairs, "redacted").?);
    try expect_hashed(string, value_len_max, value_of(pairs, "hashed").?);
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

/// `bytes` as a reader gets them back: each byte outside a UTF-8 character turns into U+FFFD. It
/// reads the characters with std.unicode, apart from the `utf8` module that the writer reads.
fn replaced(bytes: []const u8, out: []u8) []const u8 {
    var at: usize = 0;
    var len: usize = 0;
    // Each pass takes one byte or more.
    for (0..bytes.len) |_| {
        if (at == bytes.len) break;
        const taken = character_len(bytes[at..]);
        const unit = if (taken == 0) replacement else bytes[at..][0..taken];
        @memcpy(out[len..][0..unit.len], unit);
        len += unit.len;
        at += @max(taken, 1);
    }
    return out[0..len];
}

/// The bytes of the UTF-8 character that `rest` starts with (RFC 3629 §4), or 0 for none.
fn character_len(rest: []const u8) usize {
    const len = std.unicode.utf8ByteSequenceLength(rest[0]) catch return 0;
    if (rest.len < len) return 0;
    _ = std.unicode.utf8Decode(rest[0..len]) catch return 0;
    return len;
}

/// Checks that `read` is the last directory and the file of `file`, as a reader gets them back,
/// then a colon and `line` (decision 94).
fn expect_caller(file: []const u8, line: u32, read: []const u8) !void {
    var start: usize = 0;
    if (std.mem.lastIndexOfScalar(u8, file, '/')) |last| {
        if (std.mem.lastIndexOfScalar(u8, file[0..last], '/')) |before| start = before + 1;
    }
    var expected: [string_len_max * replacement.len]u8 = undefined;
    const name = replaced(file[start..], &expected);
    try testing.expect(std.mem.startsWith(u8, read, name));
    try testing.expectEqual(':', read[name.len]);
    try testing.expectEqual(line, try std.fmt.parseInt(u32, read[name.len + 1 ..], decimal_base));
}

/// Checks that `read` is `bytes` as a reader gets them back, or, when `bytes` is longer than
/// `value_len_max`, a cut of them and the cut mark. A cut keeps `value_len_max` bytes at most, and
/// backs up over the continuation bytes of one character at most.
fn expect_cut(bytes: []const u8, value_len_max: u32, read: []const u8) !void {
    var expected: [string_len_max * replacement.len]u8 = undefined;
    if (bytes.len <= value_len_max) return testing.expectEqualSlices(u8, replaced(bytes, &expected), read);
    try testing.expect(std.mem.endsWith(u8, read, constants.cut_mark));
    const kept = read[0 .. read.len - constants.cut_mark.len];
    for (0..continuation_len_max + 1) |back| {
        if (back > value_len_max) break;
        const kept_len = value_len_max - back;
        if (!std.mem.eql(u8, replaced(bytes[0..kept_len], &expected), kept)) continue;
        // A cut of UTF-8 keeps whole characters (RFC 3629 §3).
        if (std.unicode.utf8ValidateSlice(bytes)) try testing.expect(std.unicode.utf8ValidateSlice(bytes[0..kept_len]));
        return;
    }
    return error.TestValueNotACut;
}

/// Checks that `read` is the token of `std.crypto`'s HMAC-SHA-256 of `bytes` up to their cut.
/// `expect_cut` holds the cut of the same bytes to the reader.
fn expect_hashed(bytes: []const u8, value_len_max: u32, read: []const u8) !void {
    const Oracle = std.crypto.auth.hmac.sha2.HmacSha256;
    var tag: [Oracle.mac_length]u8 = undefined;
    Oracle.create(&tag, bytes[0..logfmt.cut_len(bytes, value_len_max)], &fuzz_key);
    const token = std.fmt.bytesToHex(tag[0..constants.keyed_hash_tag_len].*, .lower);
    try testing.expectEqualStrings(&token, read);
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
