//! The capture of a record into a `Ring` (decision 91, **Capture and drain**). A capture copies the
//! raw values of a call's fields, and escapes and formats nothing. The drain reads them back as a
//! struct of fields of the type `Captured`, whose strings and lists point into the ring. It formats
//! that struct as a logger with a writer formats the call's fields, so both paths write the same
//! bytes.
//!
//! A capture keeps the bytes of each value that its record writes, and one more where the record
//! cuts the value: that byte shows the drain where the cut falls (logfmt.zig, `cut_len`). A field
//! that `.redact` masks keeps no byte, and a field of the comptime keeps no byte either.

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");
const list = @import("list.zig");
const mask = @import("mask.zig");
const record = @import("record.zig");
const ring = @import("ring.zig");
const value = @import("value.zig");

/// The type of a value of type `T` in a ring: a slice for a string, a `Hex` for a `Hex`, a slice of
/// strings for a list, and `T` itself for each value that holds no pointer.
pub fn Value(comptime T: type) type {
    return switch (value.kind_of(T)) {
        .string => []const u8,
        .hex => value.Hex,
        .list => []const []const u8,
        .optional => ?Value(@typeInfo(T).optional.child),
        else => T,
    };
}

/// The type of the fields of the type `Fields` in a ring, with the same names in the same order. A
/// field of the comptime stays one, and a field that `.redact` masks becomes a `null` of the
/// comptime, since the drain writes the mark for each value. Each other field is a `Value`.
pub fn Captured(comptime Fields: type, comptime masks: []const mask.FieldMask) type {
    const info = @typeInfo(Fields).@"struct";
    const count = info.field_names.len;
    var names: [count][]const u8 = undefined;
    var types: [count]type = undefined;
    var attributes: [count]std.lang.Type.Struct.FieldAttributes = undefined;
    for (info.field_names, info.field_types, info.field_attrs, 0..) |name, field_type, field_attributes, index| {
        names[index] = name;
        if (mask.of(masks, name) == .redact) {
            types[index] = @TypeOf(null);
            attributes[index] = .{ .@"comptime" = true, .default_value_ptr = &@as(@TypeOf(null), null) };
        } else if (field_attributes.@"comptime") {
            types[index] = field_type;
            attributes[index] = .{ .@"comptime" = true, .default_value_ptr = field_attributes.default_value_ptr };
        } else {
            types[index] = Value(field_type);
            attributes[index] = .{};
        }
    }
    const final_names = names;
    const final_types = types;
    const final_attributes = attributes;
    return @Struct(.auto, null, &final_names, &final_types, &final_attributes);
}

/// The bytes of a string of `len` bytes that a capture keeps: those that `value_len_max` keeps,
/// and one more.
fn string_len(len: usize, value_len_max: u32) usize {
    return @min(len, @as(usize, value_len_max) + 1);
}

/// The bytes of a `Hex` of `len` bytes that a capture keeps: those whose digits `value_len_max`
/// keeps, and one more.
fn hex_len(len: usize, value_len_max: u32) usize {
    return @min(len, @as(usize, value_len_max / constants.hex_digits_per_byte) + 1);
}

/// The bytes of an item of `len` bytes that a capture keeps, and counts the item in `cut`. With
/// `.keyed_hash`, the item takes the cut of its token (mask.zig), and keeps the bytes that the token
/// hashes. Otherwise it keeps the bytes that its own cut reads.
fn item_len(cut: *list.Cut, len: usize, comptime field_mask: ?mask.Mask, value_len_max: u32) usize {
    if (field_mask == .keyed_hash) {
        _ = cut.take(mask.token_len);
        return string_len(len, value_len_max);
    }
    const room = cut.take(len) orelse return len;
    return @min(len, @as(usize, room) + 1);
}

/// The room of a record after its `Captured` struct: the slices of its lists, then the bytes of its
/// strings and items.
const Room = struct {
    slices: usize = 0,
    bytes: usize = 0,

    /// Adds the room of `field_value`.
    fn add(room: *Room, field_value: anytype, comptime field_mask: ?mask.Mask, value_len_max: u32) void {
        switch (comptime value.kind_of(@TypeOf(field_value))) {
            .string => room.bytes += string_len(field_value.len, value_len_max),
            .hex => room.bytes += hex_len(field_value.bytes.len, value_len_max),
            .list => room.add_items(list.items_of(&field_value), field_mask, value_len_max),
            .optional => if (field_value) |inner| room.add(inner, field_mask, value_len_max),
            else => {},
        }
    }

    fn add_items(room: *Room, items: anytype, comptime field_mask: ?mask.Mask, value_len_max: u32) void {
        var cut = list.cut_of(value_len_max);
        for (items) |item| {
            if (cut.ended) break;
            room.slices += 1;
            room.bytes += item_len(&cut, item.len, field_mask, value_len_max);
        }
    }
};

/// The parts of a record's room that the copy has not filled yet.
const Arena = struct {
    slices: [][]const u8,
    bytes: []u8,

    fn copy_bytes(arena: *Arena, source: []const u8) []const u8 {
        const copied = arena.bytes[0..source.len];
        @memcpy(copied, source);
        arena.bytes = arena.bytes[source.len..];
        return copied;
    }

    /// Copies `field_value` into the arena, and returns its `Value`.
    fn copy(arena: *Arena, field_value: anytype, comptime field_mask: ?mask.Mask, value_len_max: u32) Value(@TypeOf(field_value)) {
        return switch (comptime value.kind_of(@TypeOf(field_value))) {
            .string => arena.copy_bytes(field_value[0..string_len(field_value.len, value_len_max)]),
            .hex => .{ .bytes = arena.copy_bytes(field_value.bytes[0..hex_len(field_value.bytes.len, value_len_max)]) },
            .list => arena.copy_items(list.items_of(&field_value), field_mask, value_len_max),
            .optional => if (field_value) |inner| arena.copy(inner, field_mask, value_len_max) else null,
            else => field_value,
        };
    }

    /// Copies the items that the record keeps, as `Room.add_items` counts them.
    fn copy_items(arena: *Arena, items: anytype, comptime field_mask: ?mask.Mask, value_len_max: u32) []const []const u8 {
        var cut = list.cut_of(value_len_max);
        const slices = arena.slices;
        var count: usize = 0;
        for (items) |item| {
            if (cut.ended) break;
            slices[count] = arena.copy_bytes(item[0..item_len(&cut, item.len, field_mask, value_len_max)]);
            count += 1;
        }
        arena.slices = slices[count..];
        return slices[0..count];
    }
};

/// The bytes of a record whose values `room` holds after its header and its struct.
fn record_len(comptime Struct: type, room: *const Room) usize {
    const slices_offset = std.mem.alignForward(usize, ring.header_len + @sizeOf(Struct), @alignOf([]const u8));
    const bytes_offset = slices_offset + room.slices * @sizeOf([]const u8);
    return std.mem.alignForward(usize, bytes_offset + room.bytes, constants.record_align);
}

/// Copies a record of `fields` into `target`, with a header that names `writers` and `logger`. It
/// drops the record, and counts it, when the ring has no room for it.
pub fn write(
    target: *ring.Ring,
    writers: *const ring.Writers,
    logger: *const anyopaque,
    stamp: *const record.Stamp,
    comptime masks: []const mask.FieldMask,
    value_len_max: u32,
    fields: anytype,
) void {
    const Struct = Captured(@TypeOf(fields), masks);
    const info = @typeInfo(Struct).@"struct";
    var room: Room = .{};
    inline for (info.field_names, info.field_attrs) |field_name, attributes| {
        if (comptime attributes.@"comptime") continue;
        room.add(@field(fields, field_name), comptime mask.of(masks, field_name), value_len_max);
    }
    const len = record_len(Struct, &room);
    const reserved = ring.reserve(target, len) orelse return ring.drop(target);
    reserved.header().* = .{ .writers = writers, .logger = logger, .stamp = stamp.*, .len = len, .dropped = 0 };
    const slices_offset = std.mem.alignForward(usize, ring.header_len + @sizeOf(Struct), @alignOf([]const u8));
    const bytes_offset = slices_offset + room.slices * @sizeOf([]const u8);
    const slices: [*][]const u8 = @ptrCast(@alignCast(reserved.bytes[slices_offset..].ptr));
    var arena: Arena = .{ .slices = slices[0..room.slices], .bytes = reserved.bytes[bytes_offset..][0..room.bytes] };
    const captured: *Struct = @ptrCast(@alignCast(reserved.bytes[ring.header_len..].ptr));
    inline for (info.field_names, info.field_attrs) |field_name, attributes| {
        if (comptime attributes.@"comptime") continue;
        @field(captured, field_name) = arena.copy(@field(fields, field_name), comptime mask.of(masks, field_name), value_len_max);
    }
    assert(arena.slices.len == 0);
    assert(arena.bytes.len == 0);
    ring.commit(target, &reserved);
}

// Tests. ring_test.zig holds those of a capture and its drain through a logger.

const testing = std.testing;
const fuzz_input = @import("fuzz_input");

test "a capture keeps one byte past the cut of a string, a hex and a list" {
    try testing.expectEqual(3, string_len(3, 4));
    try testing.expectEqual(5, string_len(9, 4));
    try testing.expectEqual(3, hex_len(9, 4));
    try testing.expectEqual(2, hex_len(2, 4));
    var room: Room = .{};
    // The cut keeps "ab", "cd" and one byte of "ef" in 7 bytes, so the capture keeps two of "ef".
    room.add(&[_][]const u8{ "ab", "cd", "ef", "gh" }, null, 7);
    try testing.expectEqual(Room{ .slices = 3, .bytes = 6 }, room);
    // A token counts 32 bytes, and a list of tokens in 40 bytes keeps one token and a part of the
    // next, so the capture keeps two items, each up to `value_len_max` and one more byte.
    var tokens: Room = .{};
    tokens.add(&[_][]const u8{ fuzz_input.repeat("a", 50), "b", "c" }, .keyed_hash, 40);
    try testing.expectEqual(Room{ .slices = 2, .bytes = 42 }, tokens);
}

test "a field that redact masks, and a field of the comptime, keep no byte" {
    var number: u32 = 7;
    _ = &number;
    const fields = .{ .card = number, .status = 200, .path = "/a", .count = number };
    const Struct = Captured(@TypeOf(fields), &.{.{ .name = "card", .mask = .redact }});
    const info = @typeInfo(Struct).@"struct";
    try testing.expect(info.field_attrs[0].@"comptime" and info.field_types[0] == @TypeOf(null));
    try testing.expect(info.field_attrs[1].@"comptime" and info.field_attrs[2].@"comptime");
    try testing.expect(!info.field_attrs[3].@"comptime" and info.field_types[3] == u32);
    try testing.expectEqual(@sizeOf(u32), @sizeOf(Struct));
}
