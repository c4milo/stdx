//! The attributes of a span: which types a value may have, how a capture copies the values into a
//! ring, and how the drain writes them as OTLP's `KeyValue` messages.
//!
//! A capture copies each number as it is, and a string as its length. The bytes of the strings
//! follow the struct of the values, one string after another. An attribute whose value the
//! compiler knows costs the capture nothing: its message is a constant of the program.

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const utf8 = @import("utf8");
const constants = @import("constants.zig");
const otlp = @import("otlp.zig");

const Writer = codec.Writer;

const Kind = enum { boolean, integer, float, string, tag, failure, optional, none };

/// The kind of the type `T`, or a compile error for a type that no attribute holds.
fn kind_of(comptime T: type) Kind {
    return switch (@typeInfo(T)) {
        .bool => .boolean,
        .comptime_int => .integer,
        .int => |int| kind_if(int.bits <= constants.integer_bits_max, .integer, "an integer of more than 64 bits", T),
        .comptime_float => .float,
        .float => |float| kind_if(float.bits <= @bitSizeOf(f64), .float, "a float of more than 64 bits", T),
        .@"enum", .enum_literal => .tag,
        .error_set => .failure,
        .optional => |optional| kind_if(kind_of(optional.child) != .optional, .optional, "an optional of an optional", T),
        .null => .none,
        .array => |array| kind_if(array.child == u8, .string, "an array that is not a string", T),
        .pointer => |pointer| kind_if(is_string(pointer), .string, "a pointer that is not a string", T),
        else => refuse("a value of this type", T),
    };
}

/// `kind` where the type `T` is `allowed`, or the compile error that `T` is `what`.
fn kind_if(comptime allowed: bool, comptime kind: Kind, comptime what: []const u8, comptime T: type) Kind {
    return if (allowed) kind else refuse(what, T);
}

/// Whether a pointer is a slice of bytes, or points to an array of bytes.
fn is_string(comptime pointer: std.builtin.Type.Pointer) bool {
    if (pointer.size == .slice) return pointer.child == u8;
    if (pointer.size != .one) return false;
    return switch (@typeInfo(pointer.child)) {
        .array => |array| array.child == u8,
        else => false,
    };
}

fn refuse(comptime what: []const u8, comptime T: type) noreturn {
    @compileError("decision 100: an attribute cannot be " ++ what ++ ": " ++ @typeName(T));
}

/// Refuses attributes that are not a struct with names, a name that is not UTF-8, and more than
/// `attributes_max` of them. Zig itself refuses an empty name.
fn check(comptime Attributes: type) void {
    comptime {
        const info = switch (@typeInfo(Attributes)) {
            .@"struct" => |info| info,
            else => @compileError("decision 100: attributes are a struct, not a " ++ @typeName(Attributes)),
        };
        if (info.is_tuple and info.fields.len > 0) @compileError("decision 100: an attribute needs a name, which a tuple does not give");
        if (info.fields.len > constants.attributes_max) @compileError("decision 100: a span holds 128 attributes at most");
        for (info.fields) |field| {
            if (!std.unicode.utf8ValidateSlice(field.name)) @compileError("decision 100: a name that is not UTF-8");
            _ = kind_of(field.type);
        }
    }
}

/// A string in a ring: its bytes follow the struct of the values.
const StringLen = struct { len: u32 };

/// The type of a value of type `T` in a ring: the length of a string, and `T` itself for each
/// value that holds no pointer.
fn Value(comptime T: type) type {
    return switch (kind_of(T)) {
        .string => StringLen,
        .optional => ?Value(@typeInfo(T).optional.child),
        else => T,
    };
}

/// The type of the attributes of the type `Attributes` in a ring. An attribute that the compiler
/// knows stays a `comptime` field, which takes no space.
pub fn Captured(comptime Attributes: type) type {
    check(Attributes);
    const fields = @typeInfo(Attributes).@"struct".fields;
    var names: [fields.len][]const u8 = undefined;
    var types: [fields.len]type = undefined;
    var attributes: [fields.len]std.builtin.Type.StructField.Attributes = undefined;
    for (fields, 0..) |field, index| {
        names[index] = field.name;
        types[index] = if (field.is_comptime) field.type else Value(field.type);
        attributes[index] = .{ .@"comptime" = field.is_comptime, .default_value_ptr = if (field.is_comptime) field.default_value_ptr else null };
    }
    const final_names = names;
    const final_types = types;
    const final_attributes = attributes;
    return @Struct(.auto, null, &final_names, &final_types, &final_attributes);
}

/// The bytes that `value`, a pointer to a value of an attribute, keeps after the struct.
inline fn kept(value: anytype, value_len_max: u32) []const u8 {
    return switch (comptime kind_of(@TypeOf(value.*))) {
        .optional => if (value.*) |*inner| kept_string(inner, value_len_max) else "",
        else => kept_string(value, value_len_max),
    };
}

/// `kept`, for a value that is no optional.
inline fn kept_string(value: anytype, value_len_max: u32) []const u8 {
    if (comptime kind_of(@TypeOf(value.*)) != .string) return "";
    const string: []const u8 = if (@typeInfo(@TypeOf(value.*)) == .array) value else value.*;
    return string[0..@min(string.len, value_len_max)];
}

/// The bytes of all strings that `attributes` keeps.
pub inline fn strings_len(attributes: anytype, value_len_max: u32) usize {
    var len: usize = 0;
    inline for (@typeInfo(@TypeOf(attributes.*)).@"struct".fields) |field| {
        if (field.is_comptime) continue;
        len += kept(&@field(attributes, field.name), value_len_max).len;
    }
    return len;
}

/// Copies `attributes` into `captured`, and the bytes of their strings into `strings`, which has
/// space for `strings_len` bytes or more.
pub inline fn capture(comptime Attributes: type, captured: *Captured(Attributes), strings: *Writer, attributes: *const Attributes, value_len_max: u32) void {
    inline for (@typeInfo(@TypeOf(attributes.*)).@"struct".fields) |field| {
        if (field.is_comptime) continue;
        const source = &@field(attributes, field.name);
        const bytes = kept(source, value_len_max);
        if (comptime holds_string(field.type)) strings.write_all_short(bytes) catch unreachable;
        @field(captured, field.name) = captured_value(source, bytes.len);
    }
}

/// Whether a value of type `T` is a string or an optional one.
fn holds_string(comptime T: type) bool {
    return switch (kind_of(T)) {
        .string => true,
        .optional => holds_string(@typeInfo(T).optional.child),
        else => false,
    };
}

/// The value in a ring of `source`, a pointer to a value that keeps `bytes_len` bytes.
fn captured_value(source: anytype, bytes_len: usize) Value(@TypeOf(source.*)) {
    return switch (comptime kind_of(@TypeOf(source.*))) {
        .string => .{ .len = @intCast(bytes_len) },
        .optional => if (source.*) |*inner| captured_value(inner, bytes_len) else null,
        else => source.*,
    };
}

/// Writes the captured attributes that the compiler does not know, each in the field `number`. A
/// null writes nothing. It makes each string UTF-8 in place.
pub fn write_captured(writer: *Writer, comptime number: u32, captured: anytype, strings: []u8) otlp.Error!void {
    var rest = strings;
    inline for (@typeInfo(@TypeOf(captured.*)).@"struct".fields) |field| {
        if (field.is_comptime) continue;
        const value = @field(captured, field.name);
        if (@typeInfo(field.type) == .optional) {
            if (value) |inner| try write_one(writer, number, field.name, inner, &rest);
        } else {
            try write_one(writer, number, field.name, value, &rest);
        }
    }
    // What is left aligns the next record.
    assert(rest.len < constants.record_align);
}

fn write_one(writer: *Writer, comptime number: u32, comptime key: []const u8, value: anytype, rest: *[]u8) otlp.Error!void {
    if (@TypeOf(value) == StringLen) {
        const string = rest.*[0..value.len];
        rest.* = rest.*[value.len..];
        return otlp.write_attribute(writer, number, key, .{ .string = make_utf8(string) });
    }
    var digits: [constants.decimal_digits_max]u8 = undefined;
    try otlp.write_attribute(writer, number, key, any_value(value, &digits));
}

/// The `AnyValue` of a value that is no string and no optional.
fn any_value(value: anytype, digits: *[constants.decimal_digits_max]u8) otlp.AnyValue {
    return switch (comptime kind_of(@TypeOf(value))) {
        .boolean => .{ .boolean = value },
        .integer => integer_value(value, digits),
        .float => .{ .double = value },
        .tag => tag_value(value, digits),
        .failure => .{ .string = @errorName(value) },
        .string, .optional, .none => comptime unreachable,
    };
}

/// OTLP's integer is an i64. A greater one goes out as the string of its digits, so that no value
/// changes.
fn integer_value(value: anytype, digits: *[constants.decimal_digits_max]u8) otlp.AnyValue {
    if (std.math.cast(i64, value)) |integer| return .{ .integer = integer };
    const wide: u64 = @intCast(value);
    return .{ .string = std.fmt.bufPrint(digits, "{d}", .{wide}) catch unreachable };
}

/// The name of an enum's tag, or the integer of a tag with no name.
fn tag_value(value: anytype, digits: *[constants.decimal_digits_max]u8) otlp.AnyValue {
    if (@TypeOf(value) == @EnumLiteral()) return .{ .string = @tagName(value) };
    if (std.enums.tagName(@TypeOf(value), value)) |name| return .{ .string = name };
    return integer_value(@intFromEnum(value), digits);
}

/// Makes `bytes` UTF-8 in place, and returns those that stay. The protobuf of a `string` must be
/// UTF-8, and a collector may refuse the whole request for one byte that is not. A character that
/// the end cuts goes away, and each other byte outside a character becomes `replacement`.
pub fn make_utf8(bytes: []u8) []const u8 {
    if (utf8.is_valid(bytes, .{})) return bytes;
    const whole = bytes[0 .. bytes.len - utf8.cut_character_len(bytes)];
    var position: usize = 0;
    // Each round takes one byte or more.
    for (0..whole.len) |_| {
        if (position == whole.len) break;
        const rest = whole[position..];
        position += utf8.character_len(rest) orelse replaced: {
            rest[0] = constants.replacement;
            break :replaced 1;
        };
    }
    assert(position == whole.len);
    return whole;
}

/// The messages of the attributes that the compiler knows, each in the field `number`.
pub fn encoded_comptime(comptime Attributes: type, comptime number: u32) []const u8 {
    comptime {
        @setEvalBranchQuota(constants.comptime_quota);
        check(Attributes);
        var encoded: []const u8 = "";
        for (@typeInfo(Attributes).@"struct".fields) |field| {
            if (!field.is_comptime or kind_of(field.type) == .none) continue;
            encoded = encoded ++ encoded_one(number, field.name, field.defaultValue().?);
        }
        return encoded;
    }
}

fn encoded_one(comptime number: u32, comptime key: []const u8, comptime value: anytype) []const u8 {
    comptime {
        if (kind_of(@TypeOf(value)) == .optional) {
            return if (value) |inner| encoded_one(number, key, inner) else "";
        }
        if (@TypeOf(value) == comptime_int and (value > std.math.maxInt(u64) or value < std.math.minInt(i64)))
            @compileError("decision 100: an attribute cannot be an integer of more than 64 bits: " ++ key);
        var digits: [constants.decimal_digits_max]u8 = undefined;
        const any: otlp.AnyValue = if (kind_of(@TypeOf(value)) == .string) .{ .string = kept(&value, std.math.maxInt(u32)) } else any_value(value, &digits);
        if (any == .string and !std.unicode.utf8ValidateSlice(any.string)) @compileError("decision 100: a value that is not UTF-8: " ++ key);
        const value_len = if (any == .string) any.string.len else @sizeOf(u64);
        // Four tags and three lengths, besides the key's bytes and the value's.
        var buffer: [key.len + value_len + 8 * constants.varint_len_max]u8 = undefined;
        var writer: Writer = .init(&buffer);
        otlp.write_attribute(&writer, number, key, any) catch unreachable;
        const final = buffer[0..writer.position].*;
        return &final;
    }
}

/// Why `write_values` stops.
pub const ValuesError = error{ NoSpaceLeft, InvalidUtf8 };

/// Writes the attributes that the compiler does not know from the caller's values, each in the
/// field `number`.
pub fn write_values(writer: *Writer, comptime number: u32, attributes: anytype) ValuesError!void {
    check(@TypeOf(attributes.*));
    inline for (@typeInfo(@TypeOf(attributes.*)).@"struct".fields) |field| {
        if (field.is_comptime) continue;
        try write_value(writer, number, field.name, &@field(attributes, field.name));
    }
}

fn write_value(writer: *Writer, comptime number: u32, comptime key: []const u8, value: anytype) ValuesError!void {
    switch (comptime kind_of(@TypeOf(value.*))) {
        .optional => if (value.*) |*inner| try write_value(writer, number, key, inner),
        .string => {
            const string = kept(value, std.math.maxInt(u32));
            // RFC 3629 §3: a protobuf `string` is UTF-8, or a collector may refuse the request.
            if (!utf8.is_valid(string, .{})) return error.InvalidUtf8;
            try otlp.write_attribute(writer, number, key, .{ .string = string });
        },
        else => {
            var digits: [constants.decimal_digits_max]u8 = undefined;
            try otlp.write_attribute(writer, number, key, any_value(value.*, &digits));
        },
    }
}

// Tests. batch_test.zig holds those of a capture and its drain.

const testing = std.testing;

test "make_utf8 keeps characters, replaces stray bytes and drops a cut character" {
    const cases = [_]struct { []const u8, []const u8 }{
        .{ "", "" },
        .{ "plain é €", "plain é €" },
        .{ "a\xffb", "a?b" },
        .{ "\x80\x80", "??" },
        .{ "é\xc3", "é" },
        .{ "a\xe2\x82", "a" },
        .{ "a\xe2\x82b", "a??b" },
        .{ "\xed\xa0\x80x", "???x" },
    };
    for (cases) |case| {
        var bytes: [16]u8 = undefined;
        @memcpy(bytes[0..case[0].len], case[0]);
        try testing.expectEqualStrings(case[1], make_utf8(bytes[0..case[0].len]));
    }
}

test "an attribute that the compiler knows takes no space in a ring" {
    var number: u32 = 7;
    _ = &number;
    const Struct = Captured(@TypeOf(.{ .system = "postgresql", .status = 200, .count = number }));
    try testing.expectEqual(@sizeOf(u32), @sizeOf(Struct));
}
