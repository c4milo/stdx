//! The text of an integer or a float as a number (TOML §Integer, §Float).

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");

pub const Number = union(enum) { integer: i64, float: f64 };

pub const Error = error{ InvalidNumber, IntegerOutOfRange };

/// Reads the whole of `text`, which is not empty.
pub fn read(text: []const u8) Error!Number {
    assert(text.len > 0);
    const is_signed = text[0] == '+' or text[0] == '-';
    const is_negative = text[0] == '-';
    const digits = text[@intFromBool(is_signed)..];
    // TOML §Integer, §Float: a sign needs digits, `inf` or `nan` after it.
    if (digits.len == 0) return error.InvalidNumber;
    if (special(digits)) |float| return .{ .float = if (is_negative) -float else float };
    if (base_of(digits)) |base| {
        // TOML §Integer: only decimal integers take a sign.
        if (is_signed) return error.InvalidNumber;
        return .{ .integer = try read_integer(digits[constants.prefix_len..], base, false) };
    }
    const whole = digits_len(digits, constants.decimal);
    // TOML §Integer: "Leading zeros are not allowed." §Float: its integer part follows the same rules.
    if (whole == 0 or (digits[0] == '0' and whole > 1)) return error.InvalidNumber;
    if (whole == digits.len) return .{ .integer = try read_integer(digits, constants.decimal, is_negative) };
    return .{ .float = try read_float(text, digits, whole) };
}

/// `inf` and `nan`, which are lowercase (TOML §Float).
fn special(digits: []const u8) ?f64 {
    if (std.mem.eql(u8, digits, "inf")) return std.math.inf(f64);
    if (std.mem.eql(u8, digits, "nan")) return std.math.nan(f64);
    return null;
}

/// The base that a prefix names, which is lowercase (TOML §Integer).
fn base_of(digits: []const u8) ?u8 {
    if (digits.len < constants.prefix_len or digits[0] != '0') return null;
    return switch (digits[1]) {
        'x' => constants.hexadecimal,
        'o' => constants.octal,
        'b' => constants.binary,
        else => null,
    };
}

/// The value of each byte as a hexadecimal digit, or 255.
const digit_values = blk: {
    var values: [constants.byte_count]u8 = @splat(std.math.maxInt(u8));
    for (0..constants.hexadecimal) |value| {
        values[std.fmt.digitToChar(value, .lower)] = value;
        values[std.fmt.digitToChar(value, .upper)] = value;
    }
    break :blk values;
};

inline fn digit_of(byte: u8) u8 {
    return digit_values[byte];
}

/// The bytes that start `text` and are digits, with single underscores between them, or zero when an
/// underscore has no digit on each side (TOML §Integer, §Float).
fn digits_len(text: []const u8, base: u8) usize {
    var after_digit = false;
    for (text, 0..) |byte, index| {
        if (digit_of(byte) < base) {
            after_digit = true;
        } else if (byte == '_' and after_digit) {
            after_digit = false;
        } else {
            return if (after_digit) index else 0;
        }
    }
    return if (after_digit) text.len else 0;
}

fn read_integer(digits: []const u8, base: u8, is_negative: bool) Error!i64 {
    // TOML §Integer: an underscore needs a digit on each side.
    if (digits_len(digits, base) != digits.len or digits.len == 0) return error.InvalidNumber;
    var value: i64 = 0;
    for (digits) |byte| {
        if (byte == '_') continue;
        // The value goes down for a negative number, which reaches one further than a positive one.
        const digit: i64 = if (is_negative) -@as(i64, digit_of(byte)) else digit_of(byte);
        const scaled = @mulWithOverflow(value, base);
        const sum = @addWithOverflow(scaled[0], digit);
        // TOML §Integer: "If an integer cannot be represented losslessly, an error must be thrown."
        if (scaled[1] != 0 or sum[1] != 0) return error.IntegerOutOfRange;
        value = sum[0];
    }
    return value;
}

/// The digits of a float without its point, and the power of ten that puts the point back.
const Decimal = struct {
    mantissa: u64 = 0,
    /// Whether `mantissa` holds each digit.
    is_exact: bool = true,
    power: i64 = 0,

    /// Takes the digits of a float, up to its exponent.
    fn take(self: *Decimal, digits: []const u8) void {
        var is_fraction = false;
        for (digits) |byte| {
            if (byte == '.') is_fraction = true;
            if (byte == '.' or byte == '_') continue;
            if (self.mantissa > constants.float_mantissa_max) {
                self.is_exact = false;
                return;
            }
            self.mantissa = self.mantissa * constants.decimal + digit_of(byte);
            self.power -= @intFromBool(is_fraction);
        }
    }

    /// The value with an exponent, when one operation on two exact numbers gives it, so the CPU rounds
    /// it once.
    fn value(self: Decimal, exponent: i64) ?f64 {
        if (!self.is_exact or self.mantissa > constants.float_mantissa_max) return null;
        const mantissa: f64 = @floatFromInt(self.mantissa);
        const power = self.power + exponent;
        if (@abs(power) > constants.float_power_max) return null;
        const factor = constants.float_powers[@abs(power)];
        return if (power < 0) mantissa / factor else mantissa * factor;
    }
};

/// Reads a float from `text`. `digits` is `text` without its sign, and `whole` the length of its
/// integer part (TOML §Float).
fn read_float(text: []const u8, digits: []const u8, whole: usize) Error!f64 {
    var end = whole;
    if (digits[end] == '.') {
        const fraction = digits_len(digits[end + 1 ..], constants.decimal);
        // TOML §Float: a point needs a digit on each side.
        if (fraction == 0) return error.InvalidNumber;
        end += 1 + fraction;
    }
    var exponent: i64 = 0;
    if (end < digits.len) {
        // TOML §Float: only an exponent may follow.
        if (digits[end] | constants.lowercase_bit != 'e') return error.InvalidNumber;
        exponent = try read_exponent(digits[end + 1 ..]);
    }
    var decimal: Decimal = .{};
    decimal.take(digits[0..end]);
    const size = decimal.value(exponent) orelse rounded(digits, end, exponent);
    return if (text[0] == '-') -size else size;
}

/// Reads an exponent, from the byte after its `e` (TOML §Float). One past `constants.exponent_max` becomes
/// that: no document has enough digits to bring such a float back into the range of an `f64`.
fn read_exponent(text: []const u8) Error!i64 {
    const is_signed = text.len > 0 and (text[0] == '+' or text[0] == '-');
    const digits = text[@intFromBool(is_signed)..];
    // TOML §Float: an exponent has digits, and nothing after them.
    if (digits.len == 0 or digits_len(digits, constants.decimal) != digits.len) return error.InvalidNumber;
    var size: i64 = 0;
    for (digits) |byte| {
        if (byte != '_') size = @min(size * constants.decimal + digit_of(byte), constants.exponent_max);
    }
    return if (text[0] == '-') -size else size;
}

/// The nearest float to a number that one operation does not give. `end` is where its exponent starts.
fn rounded(digits: []const u8, end: usize, exponent: i64) f64 {
    const is_plain = digits.len <= constants.float_text_len_max and std.mem.indexOfScalar(u8, digits, '_') == null;
    if (is_plain) return std.fmt.parseFloat(f64, digits) catch unreachable;
    return long_float(digits[0..end], exponent);
}

/// The nearest float to a number of any length. std reads it from digits with no underscore and no zero
/// before them: Zig 0.16.0's `parseFloat` counts an underscore as a digit in its slowest path, and then
/// gives a wrong value or overflows an integer.
fn long_float(digits: []const u8, exponent: i64) f64 {
    var buffer: [constants.float_text_len_max]u8 = undefined;
    var len: usize = 0;
    var power = exponent;
    var is_fraction = false;
    var is_cut = false;
    for (digits) |byte| {
        if (byte == '.') is_fraction = true;
        if (byte == '.' or byte == '_') continue;
        const is_kept = len < constants.float_digits_max;
        if (is_kept) {
            buffer[len] = byte;
            // A zero that starts the digits goes, and the next digit takes its place.
            len += @intFromBool(len > 0 or byte != '0');
        } else is_cut = is_cut or byte != '0';
        power += @as(i64, @intFromBool(!is_kept)) - @intFromBool(is_fraction);
    }
    if (len == 0) return 0;
    if (is_cut) {
        // The digits that were cut only tell a number past the middle of two floats from the middle.
        buffer[len] = '1';
        len += 1;
        power -= 1;
    }
    const limit = constants.float_exponent_max;
    const suffix = std.fmt.bufPrint(buffer[len..], "e{d}", .{std.math.clamp(power, -limit, limit)}) catch unreachable;
    return std.fmt.parseFloat(f64, buffer[0 .. len + suffix.len]) catch unreachable;
}

const testing = std.testing;
const Generator = @import("codec").testing.split.Generator;

test "integers keep their value at both ends of their range" {
    const cases = [_]struct { []const u8, i64 }{
        .{ "0", 0 },                                       .{ "+99", 99 },
        .{ "-0", 0 },                                      .{ "1_000", 1000 },
        .{ "5_3_4", 534 },                                 .{ "9223372036854775807", std.math.maxInt(i64) },
        .{ "-9223372036854775808", std.math.minInt(i64) }, .{ "0xDEAD_beef", 0xDEADBEEF },
        .{ "0x7fffffffffffffff", std.math.maxInt(i64) },   .{ "0o755", 0o755 },
        .{ "0b1101_0110", 0b11010110 },                    .{ "0x00", 0 },
    };
    for (cases) |case| try testing.expectEqual(Number{ .integer = case[1] }, try read(case[0]));
}

test "an integer past 64 bits is refused" {
    for ([_][]const u8{ "9223372036854775808", "-9223372036854775809", "0x8000000000000000", "99999999999999999999" }) |text| {
        try testing.expectError(error.IntegerOutOfRange, read(text));
    }
}

test "text that is no number is refused" {
    const cases = [_][]const u8{
        "+",   "-",     "01",  "-01", "1__0", "1_",    "_1",    "0x",   "0x_1",  "0x1_", "+0x1", "0b2",
        "0o8", "0X1",   "1.",  ".5",  "1.e3", "1e",    "1e+",   "1._5", "1_.5",  "1.5_", "1e_1", "1.2.3",
        "1f",  "infin", "Inf", "NaN", "++1",  "1e1e1", "1e1.5", "00.5", "0_0.5", "1.5x", "1e1_",
    };
    for (cases) |text| try testing.expectError(error.InvalidNumber, read(text));
}

test "a float is the nearest one to its text" {
    const cases = [_][]const u8{
        "3.1415",             "-0.01", "5e+22",   "1e06",                "-2E-2",                   "6.626e-34",           "0.1",
        "9007199254740993.0", "1e23",  "1e-400",  "1e400",               "123456789012345678901.5", "0.30000000000000004", "2.2250738585072011e-308",
        "1e22",               "1e-22", "1e00005", "9007199254740992e22", "4.35",                    "0e0",                 "0.000000000000000000000000000000000000000000001",
    };
    for (cases) |text| {
        const expected = try std.fmt.parseFloat(f64, text);
        try testing.expectEqual(Number{ .float = expected }, try read(text));
    }
    try testing.expectEqual(Number{ .float = 224617.445991228 }, try read("224_617.445_991_228"));
    try testing.expectEqual(Number{ .float = 1e10 }, try read("1e1_0"));
}

test "a float with underscores has the value of the same float without them" {
    // Zig 0.16.0's parseFloat overflows an integer for the first text, and gives 1 for the second one.
    const zeros = "0." ++ "0_" ** 30;
    const cases = [_][]const u8{
        zeros ++ "0" ** 61 ++ "1700000000000000269353380",
        zeros ++ "0" ** 28 ++ "1960000000000000075495165e60",
    };
    for (cases) |text| {
        var plain: [256]u8 = undefined;
        const removed = std.mem.replace(u8, text, "_", "", &plain);
        const expected = try std.fmt.parseFloat(f64, plain[0 .. text.len - removed]);
        try testing.expectEqual(expected, (try read(text)).float);
    }
}

test "a float of any length and any exponent is the nearest one" {
    const cut = "1." ++ "0" ** 15 ++ "11102230246251565404236316680908203125"; // The middle of 1 and the next float.
    const cases = [_]struct { []const u8, f64 }{
        .{ cut, 1 },
        .{ cut ++ "0" ** 800, 1 },
        .{ cut ++ "0" ** 800 ++ "1", 1 + std.math.floatEps(f64) },
        .{ "1" ++ "0" ** 1000 ++ ".0e-1000", 1 },
        .{ "7" ++ "0" ** 1000 ++ "1.0e-1001", 7 },
        .{ "0." ++ "0" ** 1000 ++ "1e1001", 1 },
        .{ "0." ++ "0" ** 1000 ++ "e1001", 0 },
        .{ "1e99999999999999999999", std.math.inf(f64) },
        .{ "1e-99999999999999999999", 0 },
        .{ "0e99999999999999999999", 0 },
    };
    for (cases) |case| try testing.expectEqual(Number{ .float = case[1] }, try read(case[0]));
}

test "zero, infinity and nan keep their sign" {
    try testing.expect(std.math.signbit((try read("-0.0")).float));
    try testing.expect(!std.math.signbit((try read("+0.0")).float));
    try testing.expectEqual(std.math.inf(f64), (try read("+inf")).float);
    try testing.expectEqual(-std.math.inf(f64), (try read("-inf")).float);
    try testing.expect(std.math.isNan((try read("nan")).float));
    try testing.expect(std.math.signbit((try read("-nan")).float));
}

test "the short path gives the float that std gives, for drawn numbers" {
    var generator = Generator.init(0x746f6d6c);
    var buffer: [64]u8 = undefined;
    for (0..20_000) |_| {
        const text = try std.fmt.bufPrint(&buffer, "{d}.{d}e{d}", .{
            generator.next() >> @intCast(generator.below(64)),
            generator.next() >> @intCast(generator.between(32, 63)),
            @as(i64, @intCast(generator.below(81))) - 40,
        });
        try testing.expectEqual(try std.fmt.parseFloat(f64, text), (try read(text)).float);
    }
}

/// Writes the digits of `plain` with an underscore between some of them.
fn write_underscores(buffer: []u8, plain: []const u8, generator: *Generator) []const u8 {
    var len: usize = 0;
    for (plain, 0..) |byte, index| {
        const is_between = index > 0 and std.ascii.isDigit(byte) and std.ascii.isDigit(plain[index - 1]);
        if (is_between and generator.next() & 1 == 0) {
            buffer[len] = '_';
            len += 1;
        }
        buffer[len] = byte;
        len += 1;
    }
    return buffer[0..len];
}

test "underscores and zeros at the front change no float near the middle of two others" {
    var generator = Generator.init(0x666c6f61);
    const zeros = "0" ** 80;
    for (0..20_000) |_| {
        var plain_buffer: [256]u8 = undefined;
        var buffer: [512]u8 = undefined;
        // Seventeen digits of a value, then zeros, then digits that decide the way to round.
        const plain = try std.fmt.bufPrint(&plain_buffer, "0.{s}{d}{s}{d}e{d}", .{
            zeros[0..@intCast(generator.below(zeros.len))],
            generator.between(1, 1 << 56),
            zeros[0..@intCast(generator.below(12))],
            generator.next() >> @intCast(generator.below(64)),
            @as(i64, @intCast(generator.below(120))) - 20,
        });
        const text = write_underscores(&buffer, plain, &generator);
        try testing.expectEqual(try std.fmt.parseFloat(f64, plain), (try read(text)).float);
    }
}
