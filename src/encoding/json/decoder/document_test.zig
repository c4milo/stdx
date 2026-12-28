//! Tests of the document (decision 108): what its lookups find, the memory that it needs, and that it holds
//! the tokens which `TextReader` gives for the same text, or the same error.

const std = @import("std");
const testing = std.testing;
const constants = @import("../constants.zig");
const document = @import("document.zig");
const Value = document.Value;
const TextReader = @import("text_reader.zig").TextReader;

const text_len_max = 256;
const Storage = document.DocumentStorage(text_len_max);

fn parse(storage: *Storage, text: []const u8) document.Error!document.Document {
    return document.parse_document(text, storage.memory(), .detect());
}

test "a value is found by its path, beside values that hold others" {
    var storage: Storage = undefined;
    const parsed = try parse(&storage,
        \\{"data":[{"id":"a","in":{"id":"no"}},{"id":"b","n":1.5,"yes":true}],"next":null,"in":{"id":"c"}}
    );
    const root = parsed.root().object;
    try testing.expectEqualStrings("c", root.find(&.{ "in", "id" }).?.string);
    try testing.expectEqual(.null, root.get("next").?);
    try testing.expectEqual(null, root.get("id"));
    try testing.expectEqual(null, root.find(&.{ "data", "id" }));
    try testing.expectEqual(null, root.find(&.{ "in", "id", "x" }));
    try testing.expectEqual(root, root.find(&.{}).?.object);

    var elements = root.get("data").?.array.elements();
    const first = elements.next().?.object;
    const second = elements.next().?.object;
    try testing.expectEqual(null, elements.next());
    try testing.expectEqualStrings("a", first.get("id").?.string);
    try testing.expectEqualStrings("no", first.find(&.{ "in", "id" }).?.string);
    try testing.expectEqualStrings("1.5", second.get("n").?.number);
    try testing.expectEqual(true, second.get("yes").?.boolean);
}

test "the members come in the order of the text, and get finds the first of a repeated name" {
    var storage: Storage = undefined;
    const root = (try parse(&storage, "{\"b\":1,\"a\":{\"c\":[2]},\"b\":false}")).root().object;
    var members = root.members();
    for ([_][]const u8{ "b", "a", "b" }) |name| try testing.expectEqualStrings(name, members.next().?.name);
    try testing.expectEqual(null, members.next());
    try testing.expectEqualStrings("1", root.get("b").?.number);
}

test "a text may hold one value alone, or an object and an array with nothing in them" {
    var storage: Storage = undefined;
    try testing.expectEqualStrings("7", (try parse(&storage, " 7 ")).root().number);
    var members = (try parse(&storage, "{}")).root().object.members();
    try testing.expectEqual(null, members.next());
    var elements = (try parse(&storage, "[]")).root().array.elements();
    try testing.expectEqual(null, elements.next());
}

test "RFC 8259 §7: names and strings with escapes stay after the next ones" {
    var storage: Storage = undefined;
    const root = (try parse(&storage, "{\"a\\n\":\"x\\ty\",\"b\\n\":\"\\u00e9z\",\"c\":\"\\\"\"}")).root().object;
    try testing.expectEqualStrings("x\ty", root.get("a\n").?.string);
    try testing.expectEqualStrings("\u{e9}z", root.get("b\n").?.string);
    try testing.expectEqualStrings("\"", root.get("c").?.string);
}

test "the storage holds the texts with the most values, and one node less does not" {
    var storage: document.DocumentStorage(text_len_max) = undefined;
    const lists = "[" ++ "1," ** (text_len_max / 2 - 1) ++ "1]";
    comptime std.debug.assert(lists.len == text_len_max + 1);
    const text = "[" ++ "1," ** (text_len_max / 2 - 2) ++ "1]";
    const parsed = try parse(&storage, text);
    try testing.expectEqual(document.node_count_max(text.len), parsed.nodes.len);
    var memory = storage.memory();
    memory.nodes = memory.nodes[0..parsed.nodes.len];
    _ = try document.parse_document(text, memory, .detect());
    memory.nodes = memory.nodes[0 .. parsed.nodes.len - 1];
    try testing.expectError(error.NoSpaceLeft, document.parse_document(text, memory, .detect()));
    try testing.expectError(error.NoSpaceLeft, parse(&storage, lists));
}

test "a text as deep as the decoder takes is read, and a deeper one is refused" {
    const depth = constants.depth_max;
    var storage: document.DocumentStorage(2 * (depth + 1)) = undefined;
    const parsed = try document.parse_document("[" ** depth ++ "]" ** depth, storage.memory(), .detect());
    try testing.expectEqual(depth, parsed.nodes.len);
    try testing.expectError(error.DepthTooLarge, document.parse_document("[" ** (depth + 1) ++ "]" ** (depth + 1), storage.memory(), .detect()));
}

/// Takes the tokens of `value` from `reader`, which must give the same ones.
fn expect_tokens(reader: *TextReader, value: Value) !void {
    const item = (try reader.next()).?;
    switch (value) {
        .object => |object| {
            try testing.expectEqual(.begin_object, std.meta.activeTag(item));
            var members = object.members();
            while (members.next()) |member| {
                try testing.expectEqualStrings((try reader.next()).?.name, member.name);
                try expect_tokens(reader, member.value);
            }
            try testing.expectEqual(.end_object, std.meta.activeTag((try reader.next()).?));
        },
        .array => |array| {
            try testing.expectEqual(.begin_array, std.meta.activeTag(item));
            var elements = array.elements();
            while (elements.next()) |element| try expect_tokens(reader, element);
            try testing.expectEqual(.end_array, std.meta.activeTag((try reader.next()).?));
        },
        .string => |bytes| try testing.expectEqualStrings(item.string, bytes),
        .number => |bytes| try testing.expectEqualStrings(item.number, bytes),
        .boolean => |truth| try testing.expectEqual(truth, item == .true),
        .null => try testing.expectEqual(.null, std.meta.activeTag(item)),
    }
}

/// The error that `TextReader` ends the text with, or null.
fn reader_error(text: []const u8) ?TextReader.Error {
    var bytes: [text_len_max]u8 = undefined;
    var reader: TextReader = .init(text, &bytes, .text, .detect());
    _ = reader.next_text();
    while (reader.next() catch |err| return err) |_| {}
    return null;
}

fn expect_as_reader(text: []const u8) !void {
    var storage: Storage = undefined;
    // The least memory that holds each text of this length.
    const memory: document.DocumentMemory = .{ .nodes = storage.nodes[0..document.node_count_max(text.len)], .bytes = storage.bytes[0..text.len] };
    const parsed = document.parse_document(text, memory, .detect()) catch |err| return testing.expectEqual(@as(anyerror, reader_error(text).?), err);
    try testing.expectEqual(null, reader_error(text));
    var bytes: [text_len_max]u8 = undefined;
    var reader: TextReader = .init(text, &bytes, .text, .detect());
    _ = reader.next_text();
    try expect_tokens(&reader, parsed.root());
    try testing.expectEqual(null, try reader.next());
}

test "each text that differs from a valid one in one byte gives the reader's tokens or its error" {
    const valid = "{\"b\":[1,{\"a\":\"\\n\"},true,false],\"\\u0061\":[\"x\",null]} ";
    for (0..valid.len) |len| try expect_as_reader(valid[0..len]);
    for (0..valid.len) |index| {
        for (0..std.math.maxInt(u8) + 1) |value| {
            var text = valid.*;
            text[index] = @intCast(value);
            try expect_as_reader(&text);
        }
    }
}
