//! How a text becomes a boolean, an integer or an enum, and back (decisions 110 and 111). The forms of the first two are those
//! of XML Schema's `xs:boolean` and `xs:integer`, which most formats of XML use.

const std = @import("std");
const constants = @import("../constants.zig");
const scan = @import("../scan.zig");

/// Why a text does not fit a type. refusal.zig says what each one means.
pub const Error = error{ TypeMismatch, NumberOutOfRange, UnknownEnumName };

/// Reads a boolean, an integer or an enum. White space around it is no part of it.
pub fn read(comptime T: type, text: []const u8) Error!T {
    const word = trim(text);
    return switch (@typeInfo(T)) {
        .bool => read_boolean(word) orelse error.TypeMismatch,
        .int => if (is_integer(word)) std.fmt.parseInt(T, word, constants.decimal) catch error.NumberOutOfRange else error.TypeMismatch,
        .@"enum" => std.meta.stringToEnum(T, word) orelse error.UnknownEnumName,
        else => comptime unreachable,
    };
}

/// Holds the text of each integer that a value may have.
pub const IntegerBuffer = [constants.value_integer_len_max]u8;

/// The text of a boolean, an integer or an enum.
pub fn write(comptime T: type, value: T, buffer: *IntegerBuffer) error{UnknownEnumName}![]const u8 {
    return switch (@typeInfo(T)) {
        .bool => if (value) "true" else "false",
        .int => buffer[0..std.fmt.printInt(buffer, value, constants.decimal, .lower, .{})],
        .@"enum" => std.enums.tagName(T, value) orelse error.UnknownEnumName,
        else => comptime unreachable,
    };
}

pub fn trim(text: []const u8) []const u8 {
    const start = scan.space_end(text, 0);
    var end = text.len;
    while (end > start and scan.is_space(text[end - 1])) end -= 1;
    return text[start..end];
}

fn read_boolean(word: []const u8) ?bool {
    if (std.mem.eql(u8, word, "true") or std.mem.eql(u8, word, "1")) return true;
    if (std.mem.eql(u8, word, "false") or std.mem.eql(u8, word, "0")) return false;
    return null;
}

/// Whether a text is digits, with or without a sign before them. `std.fmt.parseInt` also takes an underscore between digits.
fn is_integer(word: []const u8) bool {
    const has_sign = word.len > 0 and (word[0] == '-' or word[0] == '+');
    const digits = word[@intFromBool(has_sign)..];
    for (digits) |digit| if (!std.ascii.isDigit(digit)) return false;
    return digits.len > 0;
}

const testing = std.testing;

test "a boolean has the four forms of XML Schema" {
    try testing.expectEqual(true, read(bool, "true"));
    try testing.expectEqual(true, read(bool, " 1\n"));
    try testing.expectEqual(false, read(bool, "\t false\r\n"));
    try testing.expectEqual(false, read(bool, "0"));
    for ([_][]const u8{ "", " ", "True", "yes", "10", "true false" }) |text| {
        try testing.expectError(error.TypeMismatch, read(bool, text));
    }
}

test "an integer has digits and a sign" {
    try testing.expectEqual(0, read(u8, "0"));
    try testing.expectEqual(255, read(u8, " 255 "));
    try testing.expectEqual(7, read(u8, "+007"));
    try testing.expectEqual(0, read(u8, "-0"));
    try testing.expectEqual(-128, read(i8, "-128"));
    try testing.expectEqual(std.math.maxInt(u64), read(u64, "18446744073709551615"));
    for ([_][]const u8{ "", "-", "+", "1_0", "1.0", "0x1", "1 2", "--1", "a" }) |text| {
        try testing.expectError(error.TypeMismatch, read(i32, text));
    }
    for ([_][]const u8{ "256", "-1", "99999999999999999999999999" }) |text| {
        try testing.expectError(error.NumberOutOfRange, read(u8, text));
    }
    try testing.expectError(error.NumberOutOfRange, read(i8, "-129"));
}

test "an enum is the name of a tag" {
    const State = enum { pending, @"in-use" };
    try testing.expectEqual(State.@"in-use", read(State, " in-use "));
    try testing.expectError(error.UnknownEnumName, read(State, "In-Use"));
    try testing.expectError(error.UnknownEnumName, read(State, ""));
}
