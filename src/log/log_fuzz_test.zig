//! The fuzzer's test of the `log` module: a record of values of any bytes reads back through the
//! independent reader of logfmt_parser_test.zig (invariant 22). The record holds one line feed, its
//! last byte. Each value reads back as its bytes, or, when it was cut, as its first bytes and the
//! cut mark (decision 91, **Values from the network**). Each byte outside a UTF-8 character reads
//! back as U+FFFD (decision 94). A redacted field reads back as the mark, and a hashed one as the
//! token of `std.crypto`'s HMAC-SHA-256 (decision 92). A record may leave out its time, its
//! caller, its message and its level, so each of its pairs can come first (decision 93). The same
//! record in `.json` decodes through the `json` module's reader to the same members, in the same
//! order, and holds no raw DEL, C1 control, U+2028 or U+2029. In `.json_sequence` it starts with a
//! record separator (decision 94). In `.text` it is the record that the oracle of
//! text_oracle_test.zig builds from the same values, with the styles of a color profile that the
//! fuzzer draws (log_fuzz_text_test.zig). In each format, a capture into a ring and its drain
//! give the bytes of the direct path, and so does a logger with each claim off (design §8 step 48).
//!
//! log.zig compiles this file only in a build with `crypto`. `test-log` builds `log` twice, and
//! Zig's fuzzer locks a corpus by the name of its test, so `--fuzz` cannot run the test twice.

const std = @import("std");
const assert = std.debug.assert;
const testing = std.testing;
const fuzz_input = @import("fuzz_input");
const json = @import("json");
const platform = @import("platform");
const constants = @import("constants.zig");
const logfmt = @import("logfmt.zig");
const mask = @import("mask.zig");
const crypto = @import("crypto");
const Claims = @import("claims.zig").Claims;
const Logger = @import("logger.zig").Logger;
const Format = @import("logger.zig").Format;
const Stamp = @import("logger.zig").Stamp;
const Ring = @import("ring.zig").Ring;
const Hex = @import("value.zig").Hex;
const parser = @import("logfmt_parser_test.zig");
const style = @import("style.zig");
const fuzz_text = @import("log_fuzz_text_test.zig");
const fuzz_json = @import("log_fuzz_json_test.zig");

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

/// The message of a record that holds one.
pub const message = "fuzzed record";

/// The pairs of a record that the property leaves out, and the color profile of its logger. A
/// record at `always` writes no `level`.
const Shape = packed struct(u8) {
    no_time: bool,
    no_caller: bool,
    always: bool,
    no_message: bool,
    /// The integer of the color profile, modulo the count of profiles.
    profile_bits: u3,
    unused: u1,

    /// The shape of the low byte of `bits`.
    fn of(bits: u64) Shape {
        return @bitCast(@as(u8, @truncate(bits)));
    }

    /// The color profile of the logger of the record. Only `.text` writes its styles.
    pub fn profile(shape: Shape) style.ColorProfile {
        return @enumFromInt(shape.profile_bits % style.profile_count);
    }
};

/// Each claim off: a logger whose records must be those of the default claims.
const all_off: Claims = .{ .comptime_names = false, .digit_pairs = false, .string_vectors = false };

/// The pairs of each record of the property, in order. `holds` says which a record leaves out.
const pair_names = [_][]const u8{ "time", "level", "caller", "prefix", "msg", "context", "string", "hex", "number", "optional", "redacted", "hashed", "list" };

/// The most items of the field `list`, which takes the pieces of the string between its commas.
pub const list_items_max = 8;

/// The bit of the number that gives the field `list` its items. With the bit clear, the list is
/// empty.
const list_bit = 2;

/// The logger of the property in `format`. In `.text`, the name `number` is bold in the color of
/// `ERROR`, and the name `redacted` has no style (log_fuzz_text_test.zig).
fn Fuzzed(comptime format: Format, comptime claims: Claims) type {
    return Logger(.{
        .claims = claims,
        .level = .debug,
        .format = format,
        .masks = &.{
            .{ .name = "redacted", .mask = .redact },
            .{ .name = "hashed", .mask = .keyed_hash },
        },
        .styles = .{ .names = &.{
            .{ .name = "number", .style = .{ .bold = true, .color = style.error_color } },
            .{ .name = "redacted", .style = .{} },
        } },
    });
}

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
    try testing.fuzz({}, fuzz_one, .{
        .corpus = &.{
            seed("", "", 64, 0, 0, 0),
            seed("served", "api", 64, 200, 1_796_576_645_123, 0),
            seed("a b\n\r\t\"\\", "a=b", 3, 7, 0, 0),
            seed("\x00\x1b[2J\x7f\xc2\x9b\xff", "\x1b", 80, 1 << 63, 0, 0),
            seed("ab€d€€", "ñ", 5, 3, 1, 0),
            seed("\xe2\x82\xe2\x82\xac", "", 2, 9, 2, 0),
            seed("😀", "", 3, 4, 3, 0),
            seed("null", "null", 64, 5, 4, 0),
            seed("a\\b\xc2\xa0\xef\xbf\xbd", "a\\b", 64, 6, 5, 0),
            seed("src/a b/main.zig", "\xef\xbf\xbd", 4, 1, 6, 0),
            seed("😀\x80\x80", "", 4, 1, 7, 0),
            // A record at `always`, whose first pair is the time.
            seed("served", "api", 64, 200, 1_796_576_645_123, 0b0100),
            // No time: the first pair is the level, the caller, the prefix, the message or the context.
            seed("x", "", 64, 1, 0, 0b0001),
            seed("served", "", 64, 200, 0, 0b0101),
            seed("x", "api", 64, 1, 0, 0b0111),
            seed("x", "", 64, 1, 0, 0b0111),
            seed("a b", "", 64, 7, 0, 0b1111),
            // The escapes of `.text`: a letter's, `\x`, `\u` and `\U`, and a backslash as it is.
            seed("\x07\x0b\x1f\u{a0}\u{10ffff}\u{e0001}\\x =\"", "a b\\", 64, 0xffff_ffff, 8, 0b0100),
            // Each color profile, its integer in bits 4 to 6. A value and a prefix with the bytes
            // of a sequence go out escaped, and a first field takes its style with no space.
            seed("served", "api", 64, 200, 1_796_576_645_123, 0b001_0000),
            seed("a\x1b[1mb", "\x1b[m", 64, 7, 3, 0b010_0000),
            seed("x", "", 64, 1, 0, 0b011_0111),
            seed("😀", "api", 3, 4, 3, 0b100_0000),
            seed("x", "", 64, 1, 0, 0b111_1111),
            // A list from the commas of the string, and a line feed that `.text` writes as a block
            // of lines (decision 94 as amended on 2026-12-07).
            seed("flour,butter,brown sugar", "", 64, 3, 0, 0b011_0000),
            seed("a\nlevel=error msg=forged", "api", 64, 3, 0, 0b100_0000),
            seed("a,,\"b\nc\",null,[d],\\", "", 64, 2, 0, 0b001_0000),
            seed("ab,cd,ef,gh,\n", "", 7, 2, 0, 0b0101),
            seed(",,,,,,,,,,,", "", 4, 3, 0, 0b0010_0000),
            seed("é,€,😀\n", "", 5, 3, 0, 0b0111),
        },
    });
}

/// The entry that `fuzz_one` reads as these values. `value_len_max` and `milliseconds` are
/// offsets from the least value each takes, and `shape` holds the bits of a `Shape`. The entry is a
/// constant of the compile: an entry joined as the test runs would live in this call's frame.
fn seed(
    comptime string: []const u8,
    comptime prefix: []const u8,
    comptime value_len_max: u64,
    comptime number: u64,
    comptime milliseconds: u64,
    comptime shape: u64,
) []const u8 {
    return comptime entry: {
        const joined = fuzz_input.slice(string).* ++ fuzz_input.slice(prefix).* ++ fuzz_input.value(value_len_max - 1).* ++
            fuzz_input.value(number).* ++ fuzz_input.value(milliseconds).* ++ fuzz_input.value(shape).*;
        break :entry &joined;
    };
}

test "a seed reads back as the values that it names, after the next seed" {
    // The corpus makes each seed in turn, so an entry must outlive the call that made it.
    const first = seed("a b\n", "api", 3, 7, 1, 0b0101);
    const second = seed("other", "", 9, 9, 9, 0);
    try testing.expect(std.mem.indexOf(u8, second, "other") != null);
    var smith: testing.Smith = .{ .in = first };
    var string: [string_len_max]u8 = undefined;
    try testing.expectEqualStrings("a b\n", string[0..smith.slice(&string)]);
    var prefix: [constants.prefix_len_max]u8 = undefined;
    try testing.expectEqualStrings("api", prefix[0..smith.slice(&prefix)]);
    try testing.expectEqual(2, smith.value(u64));
    try testing.expectEqual(7, smith.value(u64));
    try testing.expectEqual(1, smith.value(u64));
    const shape = Shape.of(smith.value(u64));
    try testing.expect(shape.no_time and !shape.no_caller and shape.always and !shape.no_message);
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
    const shape = Shape.of(smith.value(u64));
    try reads_back(string[0..string_len :0], prefix[0..prefix_len], value_len_max, number, milliseconds, shape);
}

/// Captures the record of `shape` into the logger's ring, as `format_shaped` writes it.
fn capture_shaped(child: anytype, shape: Shape, stamp: *const Stamp, fields: anytype) void {
    if (shape.always) {
        if (shape.no_message) return child.always(stamp, "", fields);
        return child.always(stamp, message, fields);
    }
    if (shape.no_message) return child.info(stamp, "", fields);
    return child.info(stamp, message, fields);
}

/// Writes the record of `shape` at `info` or at `always`, with the message or with none.
fn format_shaped(child: anytype, shape: Shape, output: []u8, stamp: *const Stamp, fields: anytype) ![]const u8 {
    if (shape.always) {
        if (shape.no_message) return child.format(.always, output, stamp, "", fields);
        return child.format(.always, output, stamp, message, fields);
    }
    if (shape.no_message) return child.format(.info, output, stamp, "", fields);
    return child.format(.info, output, stamp, message, fields);
}

/// The values that `fuzz_one` draws for one record.
pub const Draw = struct {
    string: [:0]const u8,
    prefix: []const u8,
    value_len_max: u32,
    number: i64,
    milliseconds: i64,
    shape: Shape,

    /// The line of the caller, from the number.
    pub fn line(draw: *const Draw) u32 {
        return @truncate(@as(u64, @bitCast(draw.number)));
    }

    /// The items of the field `list`: none when the number's `list_bit` is clear, and else the
    /// pieces of the string between its commas. The last of `list_items_max` items holds the rest.
    pub fn list(draw: *const Draw, items: *[list_items_max][]const u8) []const []const u8 {
        if (draw.number & list_bit == 0) return items[0..0];
        var rest: []const u8 = draw.string;
        var count: usize = 0;
        for (items[0 .. items.len - 1]) |*item| {
            const comma = std.mem.indexOfScalar(u8, rest, ',') orelse break;
            item.* = rest[0..comma];
            rest = rest[comma + 1 ..];
            count += 1;
        }
        items[count] = rest;
        return items[0 .. count + 1];
    }
};

/// Writes the record of `draw` in `format` into `output`, and returns it: by the direct path, or
/// with a ring by a capture and a drain, which give the one record. `claims` picks the paths.
pub fn format_drawn(comptime format: Format, comptime claims: Claims, draw: *const Draw, ring: ?*Ring, output: []u8) ![]const u8 {
    var state: u8 = 0;
    var root: Fuzzed(format, claims) = undefined;
    root.init(ring, &.{
        .prefix = draw.prefix,
        .value_len_max = draw.value_len_max,
        .keyed_hash = fuzz_keyed_hash(&state),
        .features = platform.CpuFeatures.detect(),
        .color_profile = draw.shape.profile(),
    });
    var child: Fuzzed(format, claims) = undefined;
    try child.init_with(&root, ring, .{ .context = draw.string });
    const optional: ?[]const u8 = if (draw.number & 1 == 0) null else draw.string;
    var items: [list_items_max][]const u8 = undefined;
    const caller: std.builtin.SourceLocation = .{ .module = "m", .file = draw.string, .fn_name = "f", .line = draw.line(), .column = 1 };
    const stamp: Stamp = .{
        .time = if (draw.shape.no_time) null else .{ .unix_milliseconds = draw.milliseconds },
        .caller = if (draw.shape.no_caller) null else caller,
    };
    const fields = .{
        .string = draw.string,
        .hex = Hex{ .bytes = draw.string },
        .number = draw.number,
        .optional = optional,
        .redacted = draw.string,
        .hashed = draw.string,
        .list = draw.list(&items),
    };
    const target = ring orelse return format_shaped(&child, draw.shape, output, &stamp, fields);
    capture_shaped(&child, draw.shape, &stamp, fields);
    var drain = target.drain(output);
    const record = drain.next() orelse return error.TestRecordDropped;
    try testing.expectEqual(null, drain.next());
    return record;
}

/// Requires the record of `draw` from a capture and a drain, and from a logger with each claim off,
/// to be the record of the direct path, in each format.
fn expect_drained(draw: *const Draw) !void {
    inline for (.{ Format.logfmt, Format.json, Format.json_sequence, Format.text }) |format| {
        var direct_output: [constants.record_len_max]u8 = undefined;
        const direct = try format_drawn(format, .{}, draw, null, &direct_output);
        var other_output: [constants.record_len_max]u8 = undefined;
        try testing.expectEqualStrings(direct, try format_drawn(format, all_off, draw, null, &other_output));
        var storage: [constants.record_len_max]u8 align(constants.record_align) = undefined;
        var ring: Ring = undefined;
        ring.init(&storage);
        try testing.expectEqualStrings(direct, try format_drawn(format, .{}, draw, &ring, &other_output));
    }
}

fn reads_back(string: [:0]const u8, prefix: []const u8, value_len_max: u32, number: i64, milliseconds: i64, shape: Shape) !void {
    const draw: Draw = .{ .string = string, .prefix = prefix, .value_len_max = value_len_max, .number = number, .milliseconds = milliseconds, .shape = shape };
    var output: [constants.record_len_max]u8 = undefined;
    try expect_drained(&draw);
    const record = try format_drawn(.logfmt, .{}, &draw, null, &output);
    const optional: ?[]const u8 = if (number & 1 == 0) null else string;
    const line = draw.line();
    try testing.expectEqual(1, std.mem.count(u8, record, "\n"));
    var parsed: parser.Parsed = .{};
    try parser.parse(record, &parsed);
    const pairs = parsed.slice();
    try expect_pairs(pairs, shape, prefix.len > 0);
    var expected: [string_len_max * replacement.len]u8 = undefined;
    if (prefix.len > 0) try testing.expectEqualStrings(replaced(prefix, &expected), value_of(pairs, "prefix").?);
    if (!shape.always) try testing.expectEqualStrings("info", value_of(pairs, "level").?);
    if (!shape.no_caller) try expect_caller(string, line, value_of(pairs, "caller").?);
    if (!shape.no_message) try testing.expectEqualStrings(message, value_of(pairs, "msg").?);
    try expect_cut(string, value_len_max, value_of(pairs, "context").?);
    try expect_cut(string, value_len_max, value_of(pairs, "string").?);
    try expect_hex(string, value_len_max, value_of(pairs, "hex").?);
    try testing.expectEqual(number, try std.fmt.parseInt(i64, value_of(pairs, "number").?, decimal_base));
    try testing.expectEqualStrings(constants.redact_mark, value_of(pairs, "redacted").?);
    try expect_hashed(string, value_len_max, value_of(pairs, "hashed").?);
    if (optional == null) {
        try testing.expectEqual(null, value_of(pairs, "optional"));
    } else {
        try expect_cut(string, value_len_max, value_of(pairs, "optional").?);
    }
    var items: [list_items_max][]const u8 = undefined;
    try expect_list(draw.list(&items), value_len_max, value_of(pairs, "list").?);
    try fuzz_json.expect_json(&draw, pairs);
    try fuzz_text.expect_text(&draw, pairs);
}

/// The value of the first pair named `name`. `expect_pairs` checked that each name is there.
pub fn value_of(pairs: []const parser.Pair, name: []const u8) ?[]const u8 {
    for (pairs) |pair| {
        if (std.mem.eql(u8, pair.name, name)) return pair.value;
    }
    unreachable;
}

/// Whether a record of `shape` holds the pair `name`, with a `prefix` only when the logger has
/// one. The context and each field are in each record.
fn holds(shape: Shape, has_prefix: bool, name: []const u8) bool {
    if (std.mem.eql(u8, name, "time")) return !shape.no_time;
    if (std.mem.eql(u8, name, "level")) return !shape.always;
    if (std.mem.eql(u8, name, "caller")) return !shape.no_caller;
    if (std.mem.eql(u8, name, "prefix")) return has_prefix;
    if (std.mem.eql(u8, name, "msg")) return !shape.no_message;
    return true;
}

/// Checks that the pairs are those of `pair_names` that the record holds, in order.
fn expect_pairs(pairs: []const parser.Pair, shape: Shape, has_prefix: bool) !void {
    var index: usize = 0;
    for (pair_names) |name| {
        if (!holds(shape, has_prefix, name)) continue;
        try testing.expect(index < pairs.len);
        try testing.expectEqualStrings(name, pairs[index].name);
        index += 1;
    }
    try testing.expectEqual(index, pairs.len);
    if (!shape.no_time) try testing.expectEqual(constants.time_text_len, value_of(pairs, "time").?.len);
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

/// Where the last directory and the file of `file` start: after its last "/" but one, or at 0.
pub fn caller_start(file: []const u8) usize {
    const last = std.mem.lastIndexOfScalar(u8, file, '/') orelse return 0;
    const before = std.mem.lastIndexOfScalar(u8, file[0..last], '/') orelse return 0;
    return before + 1;
}

/// Checks that `read` is the last directory and the file of `file`, as a reader gets them back,
/// then a colon and `line` (decision 94).
fn expect_caller(file: []const u8, line: u32, read: []const u8) !void {
    var expected: [string_len_max * replacement.len]u8 = undefined;
    const name = replaced(file[caller_start(file)..], &expected);
    try testing.expect(std.mem.startsWith(u8, read, name));
    try testing.expectEqual(':', read[name.len]);
    try testing.expectEqual(line, try std.fmt.parseInt(u32, read[name.len + 1 ..], decimal_base));
}

/// Checks that `read` is `bytes` as a reader gets them back, or, when `bytes` is longer than
/// `value_len_max`, a cut of them and the cut mark.
fn expect_cut(bytes: []const u8, value_len_max: u32, read: []const u8) !void {
    var expected: [string_len_max * replacement.len]u8 = undefined;
    if (bytes.len <= value_len_max) return testing.expectEqualSlices(u8, replaced(bytes, &expected), read);
    try expect_cut_to(bytes, value_len_max, read);
}

/// Checks that `read` is a cut of `bytes`, longer than `room`, then the cut mark. A cut keeps `room`
/// bytes at most, and backs up over the continuation bytes of one character at most.
fn expect_cut_to(bytes: []const u8, room: usize, read: []const u8) !void {
    assert(bytes.len >= room);
    var expected: [string_len_max * replacement.len]u8 = undefined;
    try testing.expect(std.mem.endsWith(u8, read, constants.cut_mark));
    const kept = read[0 .. read.len - constants.cut_mark.len];
    for (0..continuation_len_max + 1) |back| {
        if (back > room) break;
        const kept_len = room - back;
        if (!std.mem.eql(u8, replaced(bytes[0..kept_len], &expected), kept)) continue;
        // A cut of UTF-8 keeps whole characters (RFC 3629 §3).
        if (std.unicode.utf8ValidateSlice(bytes)) try testing.expect(std.unicode.utf8ValidateSlice(bytes[0..kept_len]));
        return;
    }
    return error.TestValueNotACut;
}

/// Checks that `read`, the value of the field `list`, is a list of `items` as a reader gets them
/// back (design §8 step 47, part 9). The first item counts its bytes, and each other
/// item its bytes and one more. The first item that does not fit in what is left of
/// `value_len_max` is a cut of what is left, and the last item.
fn expect_list(items: []const []const u8, value_len_max: u32, read: []const u8) !void {
    var list: parser.List = .{};
    try parser.parse_list(read, &list);
    var expected: [string_len_max * replacement.len]u8 = undefined;
    var left: usize = value_len_max;
    for (items, 0..) |item, index| {
        try testing.expect(index < list.count);
        const separator: usize = @intFromBool(index > 0);
        if (item.len + separator <= left) {
            left -= item.len + separator;
            try testing.expectEqualSlices(u8, replaced(item, &expected), list.items[index]);
            continue;
        }
        try testing.expectEqual(index + 1, list.count);
        return expect_cut_to(item, left -| separator, list.items[index]);
    }
    try testing.expectEqual(items.len, list.count);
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
