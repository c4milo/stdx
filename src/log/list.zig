//! The lists of `log`: a field whose value is a slice or an array of strings (decision 91 as
//! amended on 2026-12-07). This file finds the items that a record keeps, and writes a list as one
//! logfmt value. JSON writes a list as an array of strings, and `.text` as a block of lines under
//! its record (record_text_block.zig).

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const Claims = @import("claims.zig").Claims;
const constants = @import("constants.zig");
const logfmt = @import("logfmt.zig");

/// The type of each item of a list of type `List`: a slice, a pointer to an array, or an array.
pub fn Item(comptime List: type) type {
    return switch (@typeInfo(List)) {
        .array => |array| array.child,
        .pointer => |pointer| switch (pointer.size) {
            .slice => pointer.child,
            .one => @typeInfo(pointer.child).array.child,
            else => @compileError("not a list: " ++ @typeName(List)),
        },
        else => @compileError("not a list: " ++ @typeName(List)),
    };
}

/// The items of the list that `list` points at. A pointer to an array, an array and a slice each
/// give a slice of their items.
pub fn items_of(list: anytype) []const Item(@TypeOf(list.*)) {
    return switch (@typeInfo(@TypeOf(list.*))) {
        .array => list,
        else => list.*,
    };
}

/// An item as a record keeps it: its first bytes, and whether the cut mark follows them.
pub const Kept = struct {
    bytes: []const u8,
    cut: bool,
};

/// The cut of a list, one item at a time (design §8 step 47, part 9). The first item counts its
/// bytes, and each other item its bytes and one more. The item that does not fit in what
/// `value_len_max` leaves keeps the bytes that fit, cut at the start of a character, then the cut
/// mark. No item follows it.
pub const Cut = struct {
    /// The count of `value_len_max` that the items kept before left.
    left: u32,
    /// The items kept before.
    count: usize = 0,
    /// Whether an item was cut, so that no item follows it.
    ended: bool = false,

    /// The part of `bytes`, the next item, that the record keeps.
    pub fn keep(cut: *Cut, bytes: []const u8) Kept {
        const space = cut.take(bytes.len) orelse return .{ .bytes = bytes, .cut = false };
        return .{ .bytes = bytes[0..logfmt.cut_len(bytes, space)], .cut = true };
    }

    /// Counts the next item, of `len` bytes. It returns null when the item fits whole. Otherwise it
    /// returns the space after the item's comma, in which the cut keeps the item's first bytes.
    pub fn take(cut: *Cut, len: usize) ?u32 {
        assert(!cut.ended);
        // The one more that each item but the first counts: the "," before it in logfmt.
        const separator: u32 = @intFromBool(cut.count > 0);
        cut.count += 1;
        if (len + separator <= cut.left) {
            cut.left -= @intCast(len + separator);
            return null;
        }
        const space = cut.left -| separator;
        cut.ended = true;
        cut.left = 0;
        return space;
    }
};

/// The cut of a list in `value_len_max` bytes.
pub fn cut_of(value_len_max: u32) Cut {
    assert(value_len_max >= constants.value_len_min);
    return .{ .left = value_len_max };
}

/// The items of a list that a record keeps, in order, as `Cut` keeps them.
pub fn KeptItems(comptime ItemType: type) type {
    return struct {
        items: []const ItemType,
        index: usize,
        cut: Cut,

        /// The next item that the record keeps, or null after the last.
        pub fn next(kept: *@This()) ?Kept {
            if (kept.index == kept.items.len or kept.cut.ended) return null;
            kept.index += 1;
            return kept.cut.keep(kept.items[kept.index - 1]);
        }
    };
}

/// The items that a record keeps of the list that `list` points at.
pub fn kept_items(list: anytype, value_len_max: u32) KeptItems(Item(@TypeOf(list.*))) {
    return .{ .items = items_of(list), .index = 0, .cut = cut_of(value_len_max) };
}

/// The text that the cut mark of `kept` adds after its bytes: the mark, or nothing.
pub fn mark(kept: Kept) []const u8 {
    return if (kept.cut) constants.cut_mark else "";
}

/// Whether `kept` goes out bare inside a list: a bare value of logfmt with no ",", "[" or "]", which
/// would end the item. The empty item and the item `null` go out quoted, as a value does.
pub fn is_bare_item(comptime claims: Claims, kept: Kept) bool {
    if (kept.bytes.len == 0) return kept.cut;
    if (!kept.cut and std.mem.eql(u8, kept.bytes, logfmt.null_text)) return false;
    if (std.mem.indexOfAny(u8, kept.bytes, ",[]") != null) return false;
    return logfmt.all_bare_with(claims, kept.bytes);
}

/// Writes the list that `list` points at as one logfmt value: "[", the items one "," apart, then
/// "]". An item goes out bare when `is_bare_item` holds, and quoted with logfmt's escapes
/// otherwise. The whole value goes out bare when each item is bare. Otherwise it goes out quoted,
/// and its quoted items take logfmt's escapes again (decision 94 as amended on 2026-12-07).
/// `claims` picks the paths, which write the same bytes (claims.zig).
pub fn write_logfmt(writer: *codec.Writer, comptime claims: Claims, list: anytype, value_len_max: u32) error{NoSpaceLeft}!void {
    const all_bare = is_bare_list(claims, list, value_len_max);
    var items = kept_items(list, value_len_max);
    if (!all_bare) try writer.write_octet('"');
    try writer.write_octet('[');
    for (0..items.items.len) |index| {
        const kept = items.next() orelse break;
        if (index > 0) try writer.write_octet(',');
        try write_item(writer, claims, kept, all_bare);
    }
    try writer.write_octet(']');
    if (!all_bare) try writer.write_octet('"');
}

/// Whether each item that a record keeps of the list that `list` points at goes out bare.
fn is_bare_list(comptime claims: Claims, list: anytype, value_len_max: u32) bool {
    var items = kept_items(list, value_len_max);
    // `next` gives each item once at most.
    for (0..items.items.len) |_| {
        const kept = items.next() orelse break;
        if (!is_bare_item(claims, kept)) return false;
    }
    return true;
}

/// Writes the item `kept` and its cut mark: as it is in a bare list, and in a quoted list bare or
/// in escaped quotation marks.
fn write_item(writer: *codec.Writer, comptime claims: Claims, kept: Kept, all_bare: bool) error{NoSpaceLeft}!void {
    assert(!all_bare or is_bare_item(claims, kept));
    if (all_bare) {
        try writer.write_all(kept.bytes);
        try writer.write_all(mark(kept));
    } else if (is_bare_item(claims, kept)) {
        try logfmt.write_quoted_with(writer, claims, kept.bytes);
        try writer.write_all(mark(kept));
    } else {
        // The item's own quotation marks, escaped once inside the quoted value.
        try writer.write_all("\\\"");
        try logfmt.write_quoted_twice(writer, kept.bytes);
        try writer.write_all(mark(kept));
        try writer.write_all("\\\"");
    }
}

// Tests.

const testing = std.testing;
const claim_sets = @import("claims.zig").test_sets;

/// The space of each value that a test writes.
const test_buffer_len = 256;

/// Requires each set of claims to write `list` as `expected`.
fn expect_logfmt(expected: []const u8, list: anytype, value_len_max: u32) !void {
    inline for (claim_sets) |set| {
        var buffer: [test_buffer_len]u8 = undefined;
        var writer: codec.Writer = .init(&buffer);
        try write_logfmt(&writer, set, list, value_len_max);
        try testing.expectEqualStrings(expected, writer.written());
    }
}

test "a list of bare items goes out bare, and a list with a quoted item goes out quoted" {
    try expect_logfmt("[flour,butter]", &[_][]const u8{ "flour", "butter" }, 64);
    try expect_logfmt("\"[flour,butter,\\\"brown sugar\\\"]\"", &[_][]const u8{ "flour", "butter", "brown sugar" }, 64);
    try expect_logfmt("[]", &[_][]const u8{}, 64);
    try expect_logfmt("\"[\\\"\\\"]\"", &[_][]const u8{""}, 64);
    try expect_logfmt("\"[\\\"null\\\",nul]\"", &[_][]const u8{ "null", "nul" }, 64);
    // An item that holds ",", "[" or "]" is quoted, which keeps the items apart.
    try expect_logfmt("\"[\\\"a,b\\\",\\\"[c]\\\"]\"", &[_][]const u8{ "a,b", "[c]" }, 64);
    try expect_logfmt("\"[\\\"d]\\\",\\\"[e\\\"]\"", &[_][]const u8{ "d]", "[e" }, 64);
    // A reverse solidus is bare in an item, and the quoted value escapes it.
    try expect_logfmt("[a\\b]", &[_][]const u8{"a\\b"}, 64);
    try expect_logfmt("\"[a\\\\b,\\\" \\\"]\"", &[_][]const u8{ "a\\b", " " }, 64);
}

test "a quoted item takes logfmt's escapes twice inside the quoted value" {
    // `a"b\` is `"a\"b\\"` as an item, and the value escapes each "\" and each DQUOTE of it again.
    try expect_logfmt("\"[\\\"a\\\\\\\"b\\\\\\\\\\\"]\"", &[_][]const u8{"a\"b\\"}, 64);
    try expect_logfmt("\"[\\\"\\\\n\\\\u001b\\\\u009b\\\\ufffd\\\\ufffd\\\"]\"", &[_][]const u8{"\n\x1b\u{9b}\u{fffd}\xff"}, 64);
    try expect_logfmt("\"[\\\"é €\\\"]\"", &[_][]const u8{"é €"}, 64);
}

test "a list keeps the items that value_len_max holds, and cuts the first that it does not" {
    const list = [_][]const u8{ "ab", "cd", "ef" };
    try expect_logfmt("[ab,cd,ef]", &list, 8);
    try expect_logfmt("[ab,cd,e...]", &list, 7);
    try expect_logfmt("[ab,cd,...]", &list, 6);
    try expect_logfmt("[ab,c...]", &list, 4);
    try expect_logfmt("[ab,...]", &list, 3);
    try expect_logfmt("[a...]", &list, 1);
    // An empty item counts one byte after the first, so no list holds more than value_len_max items.
    const empty = [_][]const u8{""} ** 5;
    try expect_logfmt("\"[\\\"\\\",\\\"\\\",\\\"\\\",...]\"", &empty, 2);
    // A cut keeps whole characters (RFC 3629 §3).
    try expect_logfmt("[a,€...]", &[_][]const u8{ "a", "€€" }, 5);
    try expect_logfmt("[a,...]", &[_][]const u8{ "a", "€€" }, 4);
}

test "a slice, an array and a pointer to an array are lists, of slices or of string literals" {
    const array = [_][]const u8{ "a", "b" };
    const slice: []const []const u8 = &array;
    const literals = [_]*const [1:0]u8{ "c", "d" };
    try expect_logfmt("[a,b]", &array, 64);
    try expect_logfmt("[a,b]", &slice, 64);
    const pointer: *const [2]*const [1:0]u8 = &literals;
    try expect_logfmt("[c,d]", &literals, 64);
    try expect_logfmt("[c,d]", &pointer, 64);
    try testing.expectEqual(2, items_of(&pointer).len);
}

test "a list with no space fails at each length, and writes nothing past the buffer" {
    const list = [_][]const u8{ "a b", "c" };
    const expected = "\"[\\\"a b\\\",c]\"";
    for (0..expected.len) |len| {
        var buffer: [expected.len + 1]u8 = @splat('#');
        var writer: codec.Writer = .init(buffer[0..len]);
        try testing.expectError(error.NoSpaceLeft, write_logfmt(&writer, .{}, &list, 64));
        try testing.expectEqual('#', buffer[len]);
    }
    try expect_logfmt(expected, &list, 64);
}
