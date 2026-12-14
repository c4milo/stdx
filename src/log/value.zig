//! A field: its name, and its value of one of the types that decision 91 allows. The names and the
//! types are comptime-known, so a refused name or type is a compile error that names decision 91.
//! This file writes each value as logfmt writes it.

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const json = @import("json");
const Claims = @import("claims.zig").Claims;
const constants = @import("constants.zig");
const list = @import("list.zig");
const logfmt = @import("logfmt.zig");

/// Bytes that a field writes as hex digits, two lowercase digits a byte (decision 91).
pub const Hex = struct {
    bytes: []const u8,
};

/// What a value's type is to a format. Each kind but `optional` and `null_value` writes one value.
pub const Kind = enum {
    boolean,
    unsigned,
    signed,
    comptime_integer,
    decimal,
    enumeration,
    error_name,
    string,
    hex,
    /// A slice, a pointer to an array, or an array of strings (decision 91 as amended on
    /// 2026-12-07).
    list,
    /// An optional of one of the other kinds: null when it holds no value.
    optional,
    /// The type of the literal `null`.
    null_value,
};

/// The kind of `T`, or a compile error that names decision 91 and the type it refuses.
pub fn kind_of(comptime T: type) Kind {
    if (T == Hex) return .hex;
    if (T == json.Decimal) return .decimal;
    return switch (@typeInfo(T)) {
        .bool => .boolean,
        .int => |int| if (int.bits > constants.integer_bits_max)
            @compileError("decision 91: an integer of more than 64 bits: " ++ @typeName(T))
        else if (int.signedness == .unsigned) .unsigned else .signed,
        .comptime_int => .comptime_integer,
        .@"enum" => .enumeration,
        .error_set => .error_name,
        .optional => |optional| optional: {
            _ = kind_of(optional.child);
            break :optional .optional;
        },
        .null => .null_value,
        .pointer => pointer_kind(T),
        .array => |array| array_kind(T, array.child),
        .float, .comptime_float => @compileError("decision 91: a float, which needs an algorithm no RFC gives: " ++ @typeName(T)),
        else => @compileError("decision 91: a field value of this type: " ++ @typeName(T)),
    };
}

/// The kind of the pointer type `T`: a string, a list, or a compile error that names decision 91.
fn pointer_kind(comptime T: type) Kind {
    return if (comptime is_string(T))
        .string
    else if (comptime is_list(T))
        .list
    else
        @compileError("decision 91: a pointer, whose value would reach the record: " ++ @typeName(T));
}

/// The kind of the array type `T`, whose items are of the type `Item`: a list when each item is a
/// string, or a compile error that names decision 91.
fn array_kind(comptime T: type, comptime Item: type) Kind {
    return if (comptime is_string_type(Item))
        .list
    else
        @compileError("decision 91: an array whose items are not strings: " ++ @typeName(T));
}

/// Whether `T` is a slice of bytes, or a pointer to an array of bytes as a string literal is.
fn is_string(comptime T: type) bool {
    const pointer = @typeInfo(T).pointer;
    return switch (pointer.size) {
        .slice => pointer.child == u8,
        .one => switch (@typeInfo(pointer.child)) {
            .array => |array| array.child == u8,
            else => false,
        },
        else => false,
    };
}

/// Whether `T` is a pointer that `is_string` takes.
fn is_string_type(comptime T: type) bool {
    return @typeInfo(T) == .pointer and is_string(T);
}

/// Whether `T`, a pointer, is a slice of strings, or a pointer to an array of strings.
fn is_list(comptime T: type) bool {
    const pointer = @typeInfo(T).pointer;
    return switch (pointer.size) {
        .slice => is_string_type(pointer.child),
        .one => switch (@typeInfo(pointer.child)) {
            .array => |array| is_string_type(array.child),
            else => false,
        },
        else => false,
    };
}

/// The names that a record writes itself, in the order that it writes them. No field may take
/// one (decision 94, **The order and the names**).
pub const reserved_names = [_][]const u8{ "time", "level", "caller", "prefix", "msg" };

/// Checks the type of a struct of fields, and the name and the type of each field. A refused one
/// is a compile error that names decision 91.
pub fn check_fields(comptime Fields: type) void {
    const info = switch (@typeInfo(Fields)) {
        .@"struct" => |info| info,
        else => @compileError("decision 91: fields are a struct, not a " ++ @typeName(Fields)),
    };
    if (info.is_tuple and info.field_names.len > 0) @compileError("decision 91: a field needs a name, which a tuple does not give");
    for (info.field_names, info.field_types) |field_name, field_type| {
        check_name(field_name);
        _ = kind_of(field_type);
    }
}

/// Checks that `name` is a `name` of decision 94's grammar, and none of `reserved_names`.
pub fn check_name(comptime name: []const u8) void {
    if (comptime !logfmt.is_name(name)) @compileError("decision 91: a field name outside the grammar: \"" ++ name ++ "\"");
    if (comptime is_reserved(name)) @compileError("decision 91: a field name that a record writes itself: " ++ name);
}

/// Whether `name` is one of `reserved_names`.
pub fn is_reserved(name: []const u8) bool {
    for (reserved_names) |reserved| {
        if (std.mem.eql(u8, name, reserved)) return true;
    }
    return false;
}

/// Writes `value` as a logfmt value: bare, quoted, or no value for the empty string. Null goes
/// out as the bare `null` (decision 94). A string or a name keeps at most `value_len_max` of its
/// bytes. `claims` picks the paths, which write the same bytes (claims.zig).
pub fn write_logfmt(writer: *codec.Writer, comptime claims: Claims, value: anytype, value_len_max: u32) error{NoSpaceLeft}!void {
    assert(value_len_max >= constants.value_len_min);
    const T = @TypeOf(value);
    var digits: json.number_text.Buffer = undefined;
    switch (comptime kind_of(T)) {
        .boolean => try writer.write_all(if (value) "true" else "false"),
        .unsigned, .signed => try writer.write_all(integer_text(claims, &digits, value)),
        .comptime_integer => try writer.write_all(comptime comptime_integer_text(value)),
        .decimal => try writer.write_all(json.number_text.decimal(&digits, value)),
        .enumeration => try write_enumeration(writer, claims, value, value_len_max),
        .error_name => try logfmt.write_string(writer, claims, @errorName(value), value_len_max),
        .string => try logfmt.write_string(writer, claims, value, value_len_max),
        .hex => try logfmt.write_hex(writer, value.bytes, value_len_max),
        .list => try list.write_logfmt(writer, claims, &value, value_len_max),
        .optional => if (value) |inner|
            try write_logfmt(writer, claims, inner, value_len_max)
        else
            try writer.write_all(logfmt.null_text),
        .null_value => try writer.write_all(logfmt.null_text),
    }
}

/// The decimal digits of the integer `value`, in `digits`: two at a time from the `json` module's
/// table with claim L3, and through `std.fmt.printInt` without it.
pub fn integer_text(comptime claims: Claims, digits: *json.number_text.Buffer, value: anytype) []const u8 {
    const kind = comptime kind_of(@TypeOf(value));
    comptime assert(kind == .unsigned or kind == .signed);
    if (comptime !claims.digit_pairs) return digits[0..std.fmt.printInt(digits, value, constants.decimal_base, .lower, .{})];
    return if (kind == .signed) json.number_text.signed(digits, value) else json.number_text.unsigned(digits, value);
}

/// The bytes of `value` that a record writes before its escapes, which `.keyed_hash` hashes, or
/// null for no value (decision 92, **The masks**). A string, a name and a `Hex` keep the bytes up
/// to their cut, without the cut mark. `digits` holds the text of a number.
pub fn plain_bytes(digits: *json.number_text.Buffer, value: anytype, value_len_max: u32) ?[]const u8 {
    assert(value_len_max >= constants.value_len_min);
    const T = @TypeOf(value);
    return switch (comptime kind_of(T)) {
        .boolean => if (value) "true" else "false",
        .unsigned => json.number_text.unsigned(digits, value),
        .signed => json.number_text.signed(digits, value),
        .comptime_integer => comptime comptime_integer_text(value),
        .decimal => json.number_text.decimal(digits, value),
        .enumeration => enumeration_text(digits, value, value_len_max),
        .error_name => cut(@errorName(value), value_len_max),
        .string => cut(value, value_len_max),
        .hex => value.bytes[0..@min(value.bytes.len, value_len_max / constants.hex_digits_per_byte)],
        // mask.zig hashes each item of a list, as a string.
        .list => @compileError("a list holds no bytes of its own to hash: " ++ @typeName(T)),
        .optional => if (value) |inner| plain_bytes(digits, inner, value_len_max) else null,
        .null_value => null,
    };
}

/// The bytes of `bytes` that a value keeps, without the cut mark.
fn cut(bytes: []const u8, value_len_max: u32) []const u8 {
    return bytes[0..logfmt.cut_len(bytes, value_len_max)];
}

/// The name of `value`'s tag up to its cut, or the digits of a tag with no name.
fn enumeration_text(digits: *json.number_text.Buffer, value: anytype, value_len_max: u32) []const u8 {
    const name = std.enums.tagName(@TypeOf(value), value) orelse {
        return plain_bytes(digits, @backingInt(value), value_len_max).?;
    };
    return cut(name, value_len_max);
}

/// The digits of a comptime integer, which fits 64 bits as each integer of decision 91 does. The
/// `json` module writes them, as it writes the digits of each integer from run time.
pub fn comptime_integer_text(comptime value: comptime_int) []const u8 {
    if (value > std.math.maxInt(u64) or value < std.math.minInt(i64)) {
        @compileError(std.fmt.comptimePrint("decision 91: an integer of more than 64 bits: {d}", .{value}));
    }
    comptime {
        var digits: json.number_text.Buffer = undefined;
        const text = if (value < 0) json.number_text.signed(&digits, value) else json.number_text.unsigned(&digits, value);
        const kept = text[0..text.len].*;
        return &kept;
    }
}

/// Writes the name of `value`'s tag, or its integer when a non-exhaustive enum's value has no name.
fn write_enumeration(writer: *codec.Writer, comptime claims: Claims, value: anytype, value_len_max: u32) error{NoSpaceLeft}!void {
    const name = std.enums.tagName(@TypeOf(value), value) orelse {
        return write_logfmt(writer, claims, @backingInt(value), value_len_max);
    };
    try logfmt.write_string(writer, claims, name, value_len_max);
}

// Tests.

const testing = std.testing;
const claim_sets = @import("claims.zig").test_sets;

/// The room of each value that a test writes, and the bytes of a string that it keeps.
const test_buffer_len = 128;
const test_value_len_max = 64;

/// Requires each set of claims to write `value` as `expected`.
fn expect_logfmt(expected: []const u8, value: anytype) !void {
    inline for (claim_sets) |set| {
        var buffer: [test_buffer_len]u8 = undefined;
        var writer: codec.Writer = .init(&buffer);
        try write_logfmt(&writer, set, value, test_value_len_max);
        try testing.expectEqualStrings(expected, writer.written());
    }
}

test "each kind of value writes as logfmt" {
    try expect_logfmt("true", true);
    try expect_logfmt("false", false);
    try expect_logfmt("0", @as(u0, 0));
    try expect_logfmt("18446744073709551615", @as(u64, std.math.maxInt(u64)));
    try expect_logfmt("-9223372036854775808", @as(i64, std.math.minInt(i64)));
    try expect_logfmt("-7", @as(i8, -7));
    try expect_logfmt("200", 200);
    try expect_logfmt("-5", -5);
    try expect_logfmt("18446744073709551615", 18446744073709551615);
    try expect_logfmt("-9223372036854775808", -9223372036854775808);
    try expect_logfmt("-12.050", json.Decimal{ .negative = true, .integer = 12, .fraction = 50, .fraction_digits = 3 });
    try expect_logfmt("served", "served");
    try expect_logfmt("\"a b\"", @as([]const u8, "a b"));
    try expect_logfmt("00ff", Hex{ .bytes = "\x00\xff" });
    try expect_logfmt("OutOfMemory", error.OutOfMemory);
    try expect_logfmt("", @as([]const u8, ""));
    try expect_logfmt("\"null\"", @as([]const u8, "null"));
    try expect_logfmt("null", null);
    try expect_logfmt("null", @as(?u8, null));
    try expect_logfmt("null", @as(??u8, @as(?u8, null)));
    try expect_logfmt("9", @as(?u8, 9));
    try expect_logfmt("", Hex{ .bytes = "" });
    try expect_logfmt("[a,b]", @as([]const []const u8, &.{ "a", "b" }));
    try expect_logfmt("\"[a,\\\"b c\\\"]\"", [_][]const u8{ "a", "b c" });
    try expect_logfmt("[]", @as(?[]const []const u8, &.{}));
    try expect_logfmt("null", @as(?[]const []const u8, null));
}

const Method = enum { get, @"not bare" };
const Port = enum(u16) { http = 80, _ };

test "an enum writes its tag's name, or its integer when the tag has no name" {
    try expect_logfmt("get", Method.get);
    try expect_logfmt("\"not bare\"", Method.@"not bare");
    try expect_logfmt("http", Port.http);
    try expect_logfmt("8080", @as(Port, @fromBackingInt(@intCast(8080))));
}

test "a string and an error name keep at most value_len_max bytes" {
    var buffer: [64]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    try write_logfmt(&writer, .{}, error.OutOfMemory, 3);
    try testing.expectEqualStrings("Out...", writer.written());
}

test "kind_of names the kind of each allowed type" {
    try testing.expectEqual(Kind.string, kind_of([]u8));
    try testing.expectEqual(Kind.string, kind_of([:0]const u8));
    try testing.expectEqual(Kind.string, kind_of(*const [3:0]u8));
    try testing.expectEqual(Kind.optional, kind_of(?[]const u8));
    try testing.expectEqual(Kind.optional, kind_of(??u8));
    try testing.expectEqual(Kind.signed, kind_of(i64));
    try testing.expectEqual(Kind.unsigned, kind_of(u1));
    try testing.expect(!is_string(*const u8));
    try testing.expect(!is_string([*]const u8));
    try testing.expect(!is_string(*const [2]u16));
    try testing.expect(!is_string([]const u16));
    try testing.expectEqual(Kind.list, kind_of([]const []const u8));
    try testing.expectEqual(Kind.list, kind_of([][]u8));
    try testing.expectEqual(Kind.list, kind_of(*const [2][]const u8));
    try testing.expectEqual(Kind.list, kind_of([2]*const [1:0]u8));
    try testing.expectEqual(Kind.list, kind_of([]const [:0]const u8));
    try testing.expectEqual(Kind.optional, kind_of(?[]const []const u8));
    try testing.expect(!is_list([]const u16));
    try testing.expect(!is_list([]const []const u16));
    try testing.expect(!is_list([]const *const u8));
    try testing.expect(!is_list([*]const []const u8));
    try testing.expect(!is_list(*const [2]u16));
    try testing.expect(!is_list([]const ?[]const u8));
}

test "each name that a record writes itself is reserved, and no other" {
    inline for (.{ "time", "level", "caller", "prefix", "msg" }) |name| try testing.expect(is_reserved(name));
    inline for (.{ "times", "lev", "message", "source", "call" }) |name| try testing.expect(!is_reserved(name));
}
