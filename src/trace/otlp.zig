//! The protobuf of OTLP's `ExportTraceServiceRequest`: tags, varints, attributes, and a message
//! whose length goes out after its fields. Each write goes through the checked writer of `codec`.
//!
//! protobuf stores a varint and a fixed number least significant byte first.

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const constants = @import("constants.zig");

const Writer = codec.Writer;
pub const Error = error{NoSpaceLeft};

/// The bytes of `value` as a varint.
pub fn varint_len(value: u64) usize {
    const bits: usize = @bitSizeOf(u64) - @clz(value | 1);
    return std.math.divCeil(usize, bits, constants.varint_bits) catch unreachable;
}

pub fn write_varint(writer: *Writer, value: u64) Error!void {
    var bytes: [constants.varint_len_max]u8 = undefined;
    const len = varint_len(value);
    put_varint(bytes[0..len], value);
    try writer.write_all_short(bytes[0..len]);
}

/// Fills `bytes` with `value` as a varint. A varint longer than its number holds zeros in its high
/// bits.
fn put_varint(bytes: []u8, value: u64) void {
    assert(bytes.len >= varint_len(value));
    var rest = value;
    for (bytes) |*byte| {
        byte.* = @as(u8, @as(u7, @truncate(rest))) | constants.varint_more;
        rest >>= constants.varint_bits;
    }
    bytes[bytes.len - 1] &= ~@as(u8, constants.varint_more);
    assert(rest == 0);
}

/// The tag of the field `number`, as the bytes of its varint.
pub inline fn tag(comptime number: u32, comptime wire_type: constants.WireType) *const [varint_len(tag_value(number, wire_type))]u8 {
    comptime {
        const value = tag_value(number, wire_type);
        var bytes: [varint_len(value)]u8 = undefined;
        put_varint(&bytes, value);
        const final = bytes;
        return &final;
    }
}

fn tag_value(number: u32, wire_type: constants.WireType) u64 {
    return @as(u64, number) << constants.wire_type_bits | @intFromEnum(wire_type);
}

/// Writes a string or bytes field.
pub fn write_bytes(writer: *Writer, comptime number: u32, bytes: []const u8) Error!void {
    try writer.write_all_short(tag(number, .bytes));
    try write_varint(writer, bytes.len);
    try writer.write_all_short(bytes);
}

/// The tag of a field of a fixed number: a `fixed64` for a u64, and a `fixed32` for a u32.
pub inline fn fixed_tag(comptime number: u32, comptime T: type) @TypeOf(tag(number, .fixed64)) {
    return tag(number, comptime switch (T) {
        u64 => .fixed64,
        u32 => .fixed32,
        else => unreachable,
    });
}

/// A message whose length its writer learns last: `begin` leaves space for the length, and `finish`
/// fills it.
pub const Message = struct {
    /// The first byte after the length.
    start: usize,

    pub inline fn begin(writer: *Writer, comptime number: u32) Error!Message {
        try write_array(writer, comptime (tag(number, .bytes).* ++ @as([constants.message_length_len]u8, @splat(0))));
        return .{ .start = writer.position };
    }

    pub fn finish(message: Message, writer: *Writer) void {
        assert(writer.position >= message.start);
        const len = writer.position - message.start;
        assert(len <= constants.batch_len_max);
        put_varint(writer.octets[message.start - constants.message_length_len ..][0..constants.message_length_len], len);
    }
};

/// The value of an attribute, as OTLP's `AnyValue` holds it.
pub const AnyValue = union(enum) {
    string: []const u8,
    boolean: bool,
    integer: i64,
    double: f64,

    /// The bytes of the `AnyValue` message.
    fn len(value: AnyValue) usize {
        const tag_len = 1;
        return tag_len + switch (value) {
            .string => |string| varint_len(string.len) + string.len,
            .boolean => 1,
            .integer => |integer| varint_len(@bitCast(integer)),
            .double => @sizeOf(f64),
        };
    }

    fn write(value: AnyValue, writer: *Writer) Error!void {
        switch (value) {
            .string => |string| try write_bytes(writer, constants.any_value_string, string),
            .boolean => |boolean| {
                try writer.write_all_short(tag(constants.any_value_bool, .varint));
                try writer.write_octet(@intFromBool(boolean));
            },
            .integer => |integer| {
                try writer.write_all_short(tag(constants.any_value_int, .varint));
                try write_varint(writer, @bitCast(integer));
            },
            .double => |double| {
                try writer.write_all_short(tag(constants.any_value_double, .fixed64));
                try writer.write_int(u64, @bitCast(double), .little);
            },
        }
    }
};

/// Writes `bytes`, whose length the compiler knows, so the copy is a few vector moves and no call.
pub inline fn write_array(writer: *Writer, bytes: anytype) Error!void {
    const len = @typeInfo(@TypeOf(bytes)).array.len;
    if (len > writer.space_len()) return error.NoSpaceLeft;
    writer.octets[writer.position..][0..len].* = bytes;
    writer.position += len;
}

/// Writes the attribute `key` as a `KeyValue` in the field `number` of its message. Most often each
/// length fits one byte. Then all that comes before the value is one array, which the compiler
/// lays out, with its lengths filled in.
pub inline fn write_attribute(writer: *Writer, comptime number: u32, comptime key: []const u8, value: AnyValue) Error!void {
    const key_field = comptime encoded_bytes(constants.key_value_key, key);
    const value_len = value.len();
    const len = key_field.len + tag(constants.key_value_value, .bytes).len + varint_len(value_len) + value_len;
    if (len >= constants.varint_more) return write_long_attribute(writer, number, &key_field, value, len);
    const length_place = tag(number, .bytes).len;
    const head = tag(number, .bytes).* ++ [1]u8{0} ++ key_field ++ tag(constants.key_value_value, .bytes).* ++ [1]u8{0};
    var bytes: [head.len]u8 = comptime head;
    bytes[length_place] = @intCast(len);
    bytes[head.len - 1] = @intCast(value_len);
    try write_array(writer, bytes);
    try value.write(writer);
}

fn write_long_attribute(writer: *Writer, comptime number: u32, key_field: []const u8, value: AnyValue, len: usize) Error!void {
    try writer.write_all_short(tag(number, .bytes));
    try write_varint(writer, len);
    try writer.write_all_short(key_field);
    try writer.write_all_short(tag(constants.key_value_value, .bytes));
    try write_varint(writer, value.len());
    try value.write(writer);
}

/// A string field, encoded by the compiler.
pub fn encoded_bytes(comptime number: u32, comptime bytes: []const u8) [tag(number, .bytes).len + varint_len(bytes.len) + bytes.len]u8 {
    comptime {
        @setEvalBranchQuota(constants.comptime_quota);
        var encoded: [tag(number, .bytes).len + varint_len(bytes.len) + bytes.len]u8 = undefined;
        var writer: Writer = .init(&encoded);
        write_bytes(&writer, number, bytes) catch unreachable;
        assert(writer.position == encoded.len);
        return encoded;
    }
}

const testing = std.testing;

test "a varint takes the bytes that its length says" {
    const cases = [_]struct { u64, []const u8 }{
        .{ 0, "\x00" },
        .{ 1, "\x01" },
        .{ 127, "\x7f" },
        .{ 128, "\x80\x01" },
        .{ 300, "\xac\x02" },
        .{ 16_383, "\xff\x7f" },
        .{ 16_384, "\x80\x80\x01" },
        .{ std.math.maxInt(u64), "\xff\xff\xff\xff\xff\xff\xff\xff\xff\x01" },
    };
    for (cases) |case| {
        var buffer: [constants.varint_len_max]u8 = undefined;
        var writer: Writer = .init(&buffer);
        try write_varint(&writer, case[0]);
        try testing.expectEqualSlices(u8, case[1], writer.written());
        try testing.expectEqual(case[1].len, varint_len(case[0]));
    }
}

test "a message's length takes four bytes, whatever it is" {
    var buffer: [16]u8 = undefined;
    var writer: Writer = .init(&buffer);
    const message: Message = try .begin(&writer, 1);
    try writer.write_all("abc");
    message.finish(&writer);
    try testing.expectEqualSlices(u8, "\x0a\x83\x80\x80\x00abc", writer.written());
}

test "an attribute of each kind" {
    const cases = [_]struct { AnyValue, []const u8 }{
        .{ .{ .string = "v" }, "\x4a\x08\x0a\x01k\x12\x03\x0a\x01v" },
        .{ .{ .boolean = true }, "\x4a\x07\x0a\x01k\x12\x02\x10\x01" },
        .{ .{ .integer = 300 }, "\x4a\x08\x0a\x01k\x12\x03\x18\xac\x02" },
        .{ .{ .integer = -1 }, "\x4a\x10\x0a\x01k\x12\x0b\x18\xff\xff\xff\xff\xff\xff\xff\xff\xff\x01" },
        .{ .{ .double = 1 }, "\x4a\x0e\x0a\x01k\x12\x09\x21\x00\x00\x00\x00\x00\x00\xf0\x3f" },
    };
    for (cases) |case| {
        var buffer: [32]u8 = undefined;
        var writer: Writer = .init(&buffer);
        try write_attribute(&writer, constants.span_attributes, "k", case[0]);
        try testing.expectEqualSlices(u8, case[1], writer.written());
        for (0..case[1].len) |space| {
            var short: Writer = .init(buffer[0..space]);
            try testing.expectError(error.NoSpaceLeft, write_attribute(&short, constants.span_attributes, "k", case[0]));
        }
    }
}
