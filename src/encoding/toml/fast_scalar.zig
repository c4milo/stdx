//! The short path of the numbers, the dates and the times that most documents hold (decision 105).
//!
//! Each function reads the usual forms alone, a block at a time, and returns null for any other text.
//! The caller then takes the long path, number.zig and date_time.zig, which reads every form and
//! names what is wrong. Where both read a text, both give the same value.

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");
const date_time = @import("date_time.zig");
const node_file = @import("node.zig");
const scan = @import("scan.zig");
const Block = scan.Block;
const narrow = node_file.narrow;
const Scalar = @import("parser_value.zig").Scalar;

const word_len = @sizeOf(u64);
const date_form = "0000-00-00";
const time_form = "00:00:00";
const offset_form = "00:00";

/// The value of the `len` decimal digits that start `word`, at most 8. Each step joins two neighbours:
/// digits to pairs, pairs to fours, and fours to the whole.
inline fn word_value(word: u64, len: usize) u64 {
    assert(len >= 1 and len <= word_len);
    const digits = word << @intCast((word_len - len) * @bitSizeOf(u8)) & constants.digit_mask;
    const pairs = digits *% constants.pair_factor >> @bitSizeOf(u8) & constants.pair_mask;
    const fours = pairs *% constants.four_factor >> @bitSizeOf(u16) & constants.four_mask;
    return fours *% constants.eight_factor >> @bitSizeOf(u32);
}

/// The value of the `len` decimal digits that start `block`.
inline fn digits_value(block: Block, len: usize) u64 {
    const words: [constants.block_words]u64 = @bitCast(block);
    const first = std.mem.littleToNative(u64, words[0]);
    if (len <= word_len) return word_value(first, len);
    const rest = len - word_len;
    return word_value(first, word_len) * constants.integer_powers[rest] + word_value(std.mem.littleToNative(u64, words[1]), rest);
}

/// Reads a decimal integer, or a float with no underscore and few digits (TOML §Integer, §Float).
pub inline fn number(source: []const u8, start: usize) ?Scalar {
    const is_negative = source[start] == '-';
    const at = start + @intFromBool(is_negative);
    const block = scan.load(source, at);
    const len = scan.digits_len(block);
    // The long path refuses a leading zero.
    if (len == 0 or (block[0] == '0' and len > 1)) return null;
    const whole = digits_value(block, len);
    const end = at + len;
    const after = scan.byte_at(source, end);
    if (after == '.') return float(source, start, end + 1, whole, len);
    if (scan.is_word(after)) return groups(source, start, end, whole, len);
    return integer_scalar(start, is_negative, whole, end);
}

inline fn integer_scalar(start: usize, is_negative: bool, value: u64, end: usize) Scalar {
    const size: i64 = @intCast(value);
    return scalar(.{ .integer = if (is_negative) -size else size }, start, .integer, end);
}

/// Reads the rest of an integer that has more digits than a block, or underscores between groups of
/// digits (TOML §Integer).
fn groups(source: []const u8, start: usize, first_end: usize, first: u64, first_len: usize) ?Scalar {
    var value = first;
    var end = first_end;
    var len = first_len;
    if (starts_with_zero(source, start, len)) return null;
    while (len <= constants.integer_digits_safe) {
        const at = end + @intFromBool(scan.byte_at(source, end) == '_');
        const block = scan.load(source, at);
        const group = scan.digits_len(block);
        len += group;
        if (group == 0 or len > constants.integer_digits_safe) return null;
        value = value * constants.integer_powers[group] + digits_value(block, group);
        end = at + group;
        if (!scan.is_word(scan.byte_at(source, end))) return integer_scalar(start, source[start] == '-', value, end);
    }
    return null;
}

/// TOML §Integer: no underscore and no digit may follow a zero that starts an integer.
inline fn starts_with_zero(source: []const u8, start: usize, len: usize) bool {
    return len == 1 and source[start + @intFromBool(source[start] == '-')] == '0';
}

/// Reads the rest of a float, from the byte after its point.
inline fn float(source: []const u8, start: usize, fraction_at: usize, whole: u64, whole_len: usize) ?Scalar {
    const block = scan.load(source, fraction_at);
    const len = scan.digits_len(block);
    // More digits may not fit in the mantissa.
    if (len == 0 or whole_len + len > constants.block_len) return null;
    const mantissa = whole * constants.integer_powers[len] + digits_value(block, len);
    if (mantissa > constants.float_mantissa_max) return null;
    var end = fraction_at + len;
    var power = -@as(i32, @intCast(len));
    if (scan.byte_at(source, end) | constants.lowercase_bit == 'e') {
        const exponent = exponent_at(source, end + 1) orelse return null;
        power += exponent.power;
        end = exponent.end;
    }
    if (@abs(power) > constants.float_power_max or scan.is_word(scan.byte_at(source, end))) return null;
    // One operation on two exact numbers, so the CPU rounds once.
    const exact: f64 = @floatFromInt(mantissa);
    const scale = constants.float_powers[@abs(power)];
    const size = if (power < 0) exact / scale else exact * scale;
    return scalar(.{ .float = if (source[start] == '-') -size else size }, start, .float, end);
}

const Exponent = struct { power: i32, end: usize };

inline fn exponent_at(source: []const u8, start: usize) ?Exponent {
    const sign = scan.byte_at(source, start);
    const at = start + @intFromBool(sign == '-' or sign == '+');
    const block = scan.load(source, at);
    const len = scan.digits_len(block);
    if (len == 0 or len > constants.exponent_digits_max) return null;
    const size: i32 = @intCast(digits_value(block, len));
    return .{ .power = if (sign == '-') -size else size, .end = at + len };
}

inline fn scalar(payload: node_file.Payload, at: usize, kind: node_file.Kind, end: usize) Scalar {
    return .{ .value = .{ .payload = payload, .at = at, .kind = kind }, .end = end };
}

/// Reads a date, a time with its seconds, or both (RFC 3339 §5.6).
pub inline fn date_or_time(source: []const u8, start: usize) ?Scalar {
    const block = scan.load(source, start);
    const separator = block[constants.year_digits];
    if (separator != '-') return if (block[constants.field_digits] == ':') time_alone(source, start) else null;
    return date(source, start, block);
}

fn time_alone(source: []const u8, start: usize) ?Scalar {
    const end = time_end(source, start) orelse return null;
    if (scan.is_word(scan.byte_at(source, end))) return null;
    return text_scalar(start, .local_time, end);
}

fn date(source: []const u8, start: usize, block: Block) ?Scalar {
    if (!scan.has_form(block, date_form)) return null;
    const digits: [constants.block_len]u8 = block -% @as(Block, @splat('0'));
    const year = @as(u16, pair(digits, 0)) * constants.century_period + pair(digits, constants.field_digits);
    const month = pair(digits, date_form.len - offset_form.len);
    const day = pair(digits, date_form.len - constants.field_digits);
    if (month < 1 or month > constants.month_max or day < 1 or day > date_time.days_of(year, month)) return null;
    const end = start + date_form.len;
    const after = scan.byte_at(source, end);
    const is_long = after | constants.lowercase_bit == 't' or (after == ' ' and std.ascii.isDigit(scan.byte_at(source, end + 1)));
    if (is_long) return date_and_time(source, start, end + 1);
    if (scan.is_word(after)) return null;
    return text_scalar(start, .local_date, end);
}

inline fn date_and_time(source: []const u8, start: usize, time_at: usize) ?Scalar {
    const at = time_end(source, time_at) orelse return null;
    var end = at;
    switch (scan.byte_at(source, at)) {
        'Z', 'z' => end += 1,
        '+', '-' => {
            const block = scan.load(source, at + 1);
            const digits: [constants.block_len]u8 = block -% @as(Block, @splat('0'));
            if (!scan.has_form(block, offset_form) or !is_hour_and_minute(digits)) return null;
            end += 1 + offset_form.len;
        },
        else => {},
    }
    if (scan.is_word(scan.byte_at(source, end))) return null;
    return text_scalar(start, if (end == at) .local_date_time else .offset_date_time, end);
}

/// Where the time that starts at `start` ends, its fraction included.
inline fn time_end(source: []const u8, start: usize) ?usize {
    const block = scan.load(source, start);
    if (!scan.has_form(block, time_form)) return null;
    const digits: [constants.block_len]u8 = block -% @as(Block, @splat('0'));
    if (!is_hour_and_minute(digits) or pair(digits, offset_form.len + 1) > constants.second_max) return null;
    const end = start + time_form.len;
    if (scan.byte_at(source, end) != '.') return end;
    const len = scan.digits_len(scan.load(source, end + 1));
    return if (len == 0 or len == constants.block_len) null else end + 1 + len;
}

inline fn is_hour_and_minute(digits: [constants.block_len]u8) bool {
    return pair(digits, 0) <= constants.hour_max and pair(digits, constants.field_digits + 1) <= constants.minute_max;
}

inline fn pair(digits: [constants.block_len]u8, comptime at: usize) u8 {
    return digits[at] *% constants.decimal +% digits[at + 1];
}

inline fn text_scalar(start: usize, kind: node_file.Kind, end: usize) Scalar {
    return scalar(.{ .span = .{ .start = narrow(start), .len = narrow(end - start) } }, start, kind, end);
}

const testing = std.testing;
const Generator = @import("codec").testing.split.Generator;
const long_number = @import("number.zig");

fn expect_same_number(text: []const u8) !void {
    const found = number(text, 0) orelse return;
    try testing.expectEqual(text.len, found.end);
    switch (try long_number.read(text)) {
        .integer => |integer| {
            try testing.expectEqual(.integer, found.value.kind);
            try testing.expectEqual(integer, found.value.payload.integer);
        },
        .float => |value| {
            try testing.expectEqual(.float, found.value.kind);
            try testing.expectEqual(@as(u64, @bitCast(value)), @as(u64, @bitCast(found.value.payload.float)));
        },
    }
}

test "the short path gives the numbers of the long path, for drawn texts" {
    var generator = Generator.init(0x746f6d6c);
    const letters = "0123456789012345678901234567890123456789..--+eE___x";
    var buffer: [24]u8 = undefined;
    for (0..200_000) |_| {
        const text = buffer[0..@intCast(generator.between(1, buffer.len))];
        for (text) |*byte| byte.* = letters[@intCast(generator.below(letters.len))];
        try expect_same_number(text);
    }
}

test "the short path takes the usual numbers" {
    for ([_][]const u8{ "0", "7", "-12", "12345678", "123456789012345", "0.5", "-3.25", "1.5e-7", "6.02E+23", "-0.0", "1_0", "-561_974_088_573_625_517", "123456789012345678" }) |text| {
        try testing.expect(number(text, 0) != null);
        try expect_same_number(text);
    }
    for ([_][]const u8{ "01", "-", "1.", "0x1", "1e5", "1.5x", "-01.5", "1.5e", "1.5e+", "0_1", "1__0", "1_" }) |text| {
        try testing.expectEqual(null, number(text, 0));
    }
}

test "the short path gives the dates and the times of the long path, for drawn texts" {
    var generator = Generator.init(0x64617465);
    const letters = "0123456789-:.TZ ";
    const usual = "1979-05-27T07:32:00.123+07:30";
    var taken: usize = 0;
    for (0..200_000) |_| {
        var text = usual.*;
        for (0..@intCast(generator.below(4))) |_| text[@intCast(generator.below(text.len))] = letters[@intCast(generator.below(letters.len))];
        const start: usize = if (generator.below(2) == 0) 0 else 11;
        const drawn = text[start..][0..@intCast(generator.between(1, text.len - start))];
        const found = date_or_time(drawn, 0) orelse continue;
        taken += 1;
        try testing.expectEqual(date_time.kind_of(drawn[0..found.end]), found.value.kind);
        try testing.expectEqual(date_time.text_end(drawn, 0, scan.word_end(drawn, 0)), found.end);
    }
    try testing.expect(taken > 10_000);
}
