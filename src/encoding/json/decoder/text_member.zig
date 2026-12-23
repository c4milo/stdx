//! The lookup of one member of an object whose text one buffer holds (decision 104), for a program that
//! wants one or two values of a text and has no Zig type for the rest. It is built on `TextReader`.
//!
//! Only the members of the text's own object count, and none of an object inside it. The first member
//! with the name counts, since RFC 8259 §4 leaves open what a repeated name means. A lookup ends at the
//! value that it finds, so it does not check the text after it.

const std = @import("std");
const platform = @import("platform");
const TextReader = @import("text_reader.zig").TextReader;

pub const Error = TextReader.Error || error{
    /// The text's value is no object.
    NotAnObject,
};

/// The value of a member. The bytes of a string or a number lie in the text, or in the storage where
/// the text escapes them (decision 74).
pub const Member = union(enum) {
    string: []const u8,
    /// The number's text (RFC 8259 §6).
    number: []const u8,
    /// An object, an array, `true`, `false` or `null`.
    other,
};

/// The value of the first member `name` of the object that `text` holds, or null when there is none.
/// `storage` takes the bytes of each name and string that the text escapes, and one that is too long for
/// it is `error.NoSpaceLeft`.
pub fn find_member(text: []const u8, name: []const u8, storage: []u8, features: platform.CpuFeatures) Error!?Member {
    var reader: TextReader = .init(text, storage, .text, features);
    if (!try move_to_value(&reader, text.len, name)) return null;
    return member_of(try reader.next());
}

/// The first element of the array that `find_member` would find, or null when there is no such member or
/// the array has no element. A value that is no array is `.other`.
pub fn find_first_element(text: []const u8, name: []const u8, storage: []u8, features: platform.CpuFeatures) Error!?Member {
    var reader: TextReader = .init(text, storage, .text, features);
    if (!try move_to_value(&reader, text.len, name)) return null;
    const value = (try reader.next()) orelse unreachable;
    if (value != .begin_array) return .other;
    return member_of(try reader.next());
}

/// Reads up to the value of the first member `name`. Returns whether there is one.
fn move_to_value(reader: *TextReader, text_len: usize, name: []const u8) Error!bool {
    _ = reader.next_text();
    // A text that ends with no value is an error, and never null.
    const first = (try reader.next()) orelse unreachable;
    // RFC 8259 §4: only an object has members.
    if (first != .begin_object) return error.NotAnObject;
    var depth: usize = 1;
    // Bounded: each token takes a byte of the text or more, and the last call finds the end.
    for (0..text_len + 1) |_| {
        switch ((try reader.next()) orelse return false) {
            .begin_object, .begin_array => depth += 1,
            .end_object, .end_array => depth -= 1,
            .name => |found| if (depth == 1 and std.mem.eql(u8, found, name)) return true,
            .string, .number, .true, .false, .null => {},
        }
    }
    unreachable;
}

/// A value from its first token. An array's end is no value.
fn member_of(item: ?TextReader.Item) ?Member {
    return switch (item orelse unreachable) {
        .string => |bytes| .{ .string = bytes },
        .number => |digits| .{ .number = digits },
        .begin_object, .begin_array, .true, .false, .null => .other,
        .end_array => null,
        // The decoder takes neither where a value must be (RFC 8259 §4).
        .end_object, .name => unreachable,
    };
}

const testing = std.testing;

fn find(text: []const u8, name: []const u8, storage: []u8) Error!?Member {
    return find_member(text, name, storage, .detect());
}

fn first_of(text: []const u8, name: []const u8, storage: []u8) Error!?Member {
    return find_first_element(text, name, storage, .detect());
}

test "a member of each type is found by its name" {
    const text =
        \\ {"alg":"ES256","exp":1790,"list":[1],"map":{},"yes":true,"no":false,"none":null}
    ;
    var storage: [16]u8 = undefined;
    try testing.expectEqualStrings("ES256", (try find(text, "alg", &storage)).?.string);
    try testing.expectEqualStrings("1790", (try find(text, "exp", &storage)).?.number);
    for ([_][]const u8{ "list", "map", "yes", "no", "none" }) |name| try testing.expectEqual(.other, (try find(text, name, &storage)).?);
    for ([_][]const u8{ "al", "algs", "ES256", "" }) |name| try testing.expectEqual(null, try find(text, name, &storage));
    try testing.expectEqual(null, try find("{}", "alg", &storage));
}

test "a member of an object inside the object does not count" {
    const text =
        \\{"in":{"sub":"a"},"list":[{"sub":"b"}],"sub":"c"}
    ;
    var storage: [16]u8 = undefined;
    try testing.expectEqualStrings("c", (try find(text, "sub", &storage)).?.string);
    try testing.expectEqual(null, try find("{\"in\":{\"sub\":\"a\"}}", "sub", &storage));
}

test "RFC 8259 §4: the first of two members with one name counts" {
    var storage: [16]u8 = undefined;
    try testing.expectEqualStrings("1", (try find("{\"a\":1,\"a\":2}", "a", &storage)).?.number);
}

test "an escaped name and an escaped string are found, and one too long for the storage is not" {
    const text =
        \\{"\u0061b":"x\ny"}
    ;
    var storage: [3]u8 = undefined;
    try testing.expectEqualStrings("x\ny", (try find(text, "ab", &storage)).?.string);
    try testing.expectError(error.NoSpaceLeft, find(text, "ab", storage[0..2]));
}

test "the first element of an array is found" {
    var storage: [16]u8 = undefined;
    try testing.expectEqualStrings("x", (try first_of("{\"a\":[\"x\",\"y\"]}", "a", &storage)).?.string);
    try testing.expectEqualStrings("7", (try first_of("{\"a\":[7]}", "a", &storage)).?.number);
    try testing.expectEqual(.other, (try first_of("{\"a\":[[]]}", "a", &storage)).?);
    try testing.expectEqual(.other, (try first_of("{\"a\":\"x\"}", "a", &storage)).?);
    try testing.expectEqual(null, try first_of("{\"a\":[]}", "a", &storage));
    try testing.expectEqual(null, try first_of("{\"b\":[1]}", "a", &storage));
}

test "a text that is no object, or that ends early, is refused" {
    var storage: [16]u8 = undefined;
    for ([_][]const u8{ "[]", "1", "\"a\"", "null" }) |text| try testing.expectError(error.NotAnObject, find(text, "a", &storage));
    const text = "{\"b\":[1,{}],\"a\":\"xy\"}";
    const value_end = text.len - 1;
    // Bounded: each start of the text that ends before the value does.
    for (0..value_end) |len| {
        try testing.expectError(error.Truncated, find(text[0..len], "a", &storage));
    }
    try testing.expectEqualStrings("xy", (try find(text[0..value_end], "a", &storage)).?.string);
    try testing.expectError(error.Truncated, find(text[0..value_end], "c", &storage));
    if (find("{\"b\":1]", "a", &storage)) |_| return error.TestUnexpectedResult else |_| {}
    if (find("{\"b\":1} 2", "a", &storage)) |_| return error.TestUnexpectedResult else |_| {}
}

test "each text one byte away from a good one gets an answer or an error" {
    const good = "{\"b\":[1,{\"a\":2}],\"\\u0061\":[\"x\"]}";
    var storage: [16]u8 = undefined;
    for (0..good.len) |place| {
        for (0..std.math.maxInt(u8) + 1) |value| {
            var text = good.*;
            text[place] = @intCast(value);
            _ = find(&text, "a", &storage) catch {};
            _ = first_of(&text, "a", &storage) catch {};
        }
    }
}
