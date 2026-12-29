//! What `ValueEncoder` writes for each type, and that `ValueDecoder` reads it back.

const std = @import("std");
const testing = std.testing;
const platform = @import("platform");
const xml = @import("../xml.zig");

const buffer_len = 4096;
/// An encoder gives its error again at each later call.
const refused_calls = 2;
const options: xml.ValueEncoderOptions = .{ .features = platform.CpuFeatures.target(), .xml_declaration = false };

/// Requires the document of `value`, whole and with each size of the output, and the same value back from it.
fn expect_document(expected: []const u8, value: anytype, chosen: xml.ValueEncoderOptions) !void {
    const T = @TypeOf(value);
    var buffer: [buffer_len]u8 = undefined;
    try testing.expectEqualStrings(expected, try xml.encode_value(T, "r", &value, &buffer, chosen));
    try testing.expectError(error.NoSpaceLeft, xml.encode_value(T, "r", &value, buffer[0 .. expected.len - 1], chosen));
    try testing.expectEqualStrings(expected, try xml.encode_value(T, "r", &value, buffer[0..expected.len], chosen));
    for (1..expected.len) |step| try expect_in_steps(expected, &value, step, chosen);
    var storage: xml.Storage(.{}) = undefined;
    var parser: xml.Parser = .init(storage.memory(), .{ .features = chosen.features });
    parser.set_input(expected);
    var bytes: [buffer_len]u8 = undefined;
    try testing.expectEqualDeep(value, try xml.decode_value(T, "r", &parser, &bytes));
}

fn expect_in_steps(expected: []const u8, value: anytype, step: usize, chosen: xml.ValueEncoderOptions) !void {
    var buffer: [buffer_len]u8 = undefined;
    var encoder: xml.ValueEncoder(@TypeOf(value.*)) = undefined;
    encoder.init("r", chosen);
    var len: usize = 0;
    for (0..expected.len + 1) |_| {
        const progress = try encoder.encode(value, buffer[len..][0..@min(step, buffer.len - len)]);
        len += progress.written;
        if (progress.status == .done) break;
        try testing.expectEqual(step, progress.written);
    }
    try testing.expectEqualStrings(expected, buffer[0..len]);
}

test "each type has its text" {
    const Value = struct { name: []const u8, on: bool, off: bool, low: i128, high: u128, kind: enum { @"in-use", @"a<b" }, last: ?u8, none: ?u8 };
    const value: Value = .{ .name = "a & b", .on = true, .off = false, .low = std.math.minInt(i128), .high = std.math.maxInt(u128), .kind = .@"a<b", .last = 7, .none = null };
    try expect_document("<r><name>a &amp; b</name><on>true</on><off>false</off><low>-170141183460469231731687303715884105728</low>" ++
        "<high>340282366920938463463374607431768211455</high><kind>a&lt;b</kind><last>7</last></r>", value, options);
}

test "a string keeps its white space" {
    const Value = struct {
        a: []const u8,
        b: []const u8,
        pub const xml_fields: xml.Fields(@This()) = .{ .a = .{ .kind = .attribute } };
    };
    try expect_document("<r a=\" &#xD;&#xA;&#x9;\"><b> &#xD;\n\t</b></r>", Value{ .a = " \r\n\t", .b = " \r\n\t" }, options);
}

test "a root can be a text" {
    try expect_document("<r>12</r>", @as(u8, 12), options);
    try expect_document("<r/>", @as([]const u8, ""), options);
    // The compiler checks each tag of a long enum.
    try expect_document("<r>x86_64</r>", @as(std.Target.Cpu.Arch, .x86_64), options);
    try expect_document("<r xmlns=\"urn:a\">x</r>", @as([]const u8, "x"), .{ .features = options.features, .xml_declaration = false, .namespace = "urn:a" });
}

test "a declaration comes first, and names the version" {
    const value: []const u8 = "x";
    try expect_document("<?xml version=\"1.0\" encoding=\"UTF-8\"?><r>x</r>", value, .{ .features = options.features });
    try expect_document("<?xml version=\"1.1\" encoding=\"UTF-8\"?><r>&#x1;</r>", @as([]const u8, "\x01"), .{ .features = options.features, .version = .@"1.1" });
}

const Tag = struct {
    key: []const u8,
    value: []const u8 = "",
    pub const xml_name_style: xml.NameStyle = .pascal_case;
};

test "a list has an element for each item, with or without one around them" {
    const Value = struct {
        words: []const []const u8,
        tags: []const Tag,
        empty: []const Tag,
        none: []const u8,
        numbers: []const u8,
        pub const xml_fields: xml.Fields(@This()) = .{ .words = .{ .name = "word" }, .tags = .{ .name = "tagSet", .item_name = "item" }, .empty = .{ .item_name = "item" } };
    };
    try expect_document("<r><word>a</word><word/><tagSet><item><Key>k</Key><Value>v</Value></item><item><Key>l</Key><Value/></item></tagSet><empty/><none/><numbers>1</numbers></r>", Value{
        .words = &.{ "a", "" },
        .tags = &.{ .{ .key = "k", .value = "v" }, .{ .key = "l" } },
        .empty = &.{},
        .none = "",
        .numbers = "1",
    }, options);
}

test "a struct can have attributes and a text" {
    const Title = struct {
        text: ?[]const u8,
        lang: ?[]const u8 = null,
        id: u8,
        pub const xml_fields: xml.Fields(@This()) = .{ .text = .{ .kind = .text }, .lang = .{ .kind = .attribute }, .id = .{ .kind = .attribute } };
    };
    const Value = struct { title: ?Title, other: ?Title, last: []const Title };
    try expect_document("<r><title lang=\"d&quot;e\" id=\"1\">x</title><last id=\"2\"/></r>", Value{
        .title = .{ .text = "x", .lang = "d\"e", .id = 1 },
        .other = null,
        .last = &.{.{ .text = null, .id = 2 }},
    }, options);
}

test "an element declares its namespace where its parent has another one" {
    const Child = struct {
        plain: []const u8,
        back: []const u8,
        pub const xml_fields: xml.Fields(@This()) = .{ .back = .{ .namespace = "urn:a" } };
    };
    const Value = struct {
        same: []const u8,
        child: Child,
        none: []const u8,
        list: []const u8,
        items: []const u8,
        wrapped: []const Child,
        plain: []const []const u8,
        pub const xml_fields: xml.Fields(@This()) = .{
            .same = .{ .namespace = "urn:a" },
            .child = .{ .namespace = "urn:b" },
            .none = .{ .namespace = "" },
            .wrapped = .{ .namespace = "urn:b", .item_name = "item" },
            .plain = .{ .namespace = "urn:b" },
        };
    };
    const child: Child = .{ .plain = "1", .back = "2" };
    const child_text = "<plain>1</plain><back xmlns=\"urn:a\">2</back>";
    try expect_document("<r xmlns=\"urn:a\"><same>s</same><child xmlns=\"urn:b\">" ++ child_text ++ "</child><none xmlns=\"\">n</none><list/><items/>" ++
        "<wrapped xmlns=\"urn:b\"><item>" ++ child_text ++ "</item></wrapped><plain xmlns=\"urn:b\">3</plain><plain xmlns=\"urn:b\">4</plain></r>", Value{
        .same = "s",
        .child = child,
        .none = "n",
        .list = "",
        .items = "",
        .wrapped = &.{child},
        .plain = &.{ "3", "4" },
    }, .{ .features = options.features, .xml_declaration = false, .namespace = "urn:a" });
}

test "an attribute in a namespace has a prefix" {
    const Value = struct {
        type: ?[]const u8,
        id: u8,
        lang: []const u8,
        other: []const u8,
        pub const xml_fields: xml.Fields(@This()) = .{
            .type = .{ .kind = .attribute, .namespace = "urn:x&y" },
            .id = .{ .kind = .attribute },
            .lang = .{ .kind = .attribute, .namespace = xml.constants.xml_namespace },
            .other = .{ .kind = .attribute, .namespace = "urn:x&y" },
        };
    };
    try expect_document("<r xmlns:ns0=\"urn:x&amp;y\" ns0:type=\"t\" id=\"1\" xml:lang=\"de\" ns0:other=\"o\"/>", Value{ .type = "t", .id = 1, .lang = "de", .other = "o" }, options);
    try expect_document("<r id=\"1\" xml:lang=\"de\" xmlns:ns0=\"urn:x&amp;y\" ns0:other=\"o\"/>", Value{ .type = null, .id = 1, .lang = "de", .other = "o" }, options);
}

const Tree = struct {
    children: []const Tree,
    pub const xml_fields: xml.Fields(Tree) = .{ .children = .{ .name = "c" } };
};

/// The levels that one `Tree` takes: its element and its list.
const levels_per_tree = 2;
const tree_depth_max = xml.constants.value_depth_max / levels_per_tree;

fn tree(levels: *[tree_depth_max + 1]Tree, depth: usize) Tree {
    levels[0] = .{ .children = &.{} };
    for (1..depth) |index| levels[index] = .{ .children = levels[index - 1 ..][0..1] };
    return levels[depth - 1];
}

test "a type can hold a list of itself, up to a depth" {
    var levels: [tree_depth_max + 1]Tree = undefined;
    try expect_document("<r><c><c/></c></r>", tree(&levels, 3), options);
    var buffer: [buffer_len]u8 = undefined;
    _ = try xml.encode_value(Tree, "r", &tree(&levels, tree_depth_max), &buffer, options);
    try testing.expectError(error.TooDeep, xml.encode_value(Tree, "r", &tree(&levels, tree_depth_max + 1), &buffer, options));
}

test "a value that no document can hold gives an error and the name of its field" {
    const Open = enum(u8) { a, _ };
    const Value = struct {
        name: []const u8 = "",
        kind: Open = .a,
        id: []const u8 = "",
        items: []const []const u8 = &.{},
        pub const xml_fields: xml.Fields(@This()) = .{ .id = .{ .kind = .attribute } };
    };
    const cases = [_]struct { Value, xml.ValueEncodeError, []const u8 }{
        .{ .{ .name = "\xFF" }, error.InvalidUtf8, "name" },
        .{ .{ .name = "\x01" }, error.InvalidCharacter, "name" },
        .{ .{ .kind = @enumFromInt(9) }, error.UnknownEnumName, "kind" },
        .{ .{ .id = "\u{FFFF}" }, error.InvalidCharacter, "id" },
        .{ .{ .items = &.{ "a", "\x00" } }, error.InvalidCharacter, "items" },
    };
    for (cases) |case| {
        var buffer: [buffer_len]u8 = undefined;
        var encoder: xml.ValueEncoder(Value) = undefined;
        encoder.init("r", options);
        for (0..refused_calls) |_| {
            try testing.expectError(case[1], encoder.encode(&case[0], &buffer));
            try testing.expectEqualStrings(case[2], encoder.failed_field().?);
        }
    }
}

test "the name and the namespace of the root element must be valid" {
    const value: []const u8 = "x";
    var buffer: [buffer_len]u8 = undefined;
    const names = [_]struct { []const u8, xml.ValueEncodeError }{
        .{ "", error.InvalidName }, .{ "1", error.InvalidName }, .{ "a b", error.InvalidName }, .{ "p:a", error.InvalidQualifiedName }, .{ ":a", error.InvalidQualifiedName },
    };
    for (names) |case| try testing.expectError(case[1], xml.encode_value([]const u8, case[0], &value, &buffer, options));
    const namespaces = [_]struct { []const u8, xml.ValueEncodeError }{
        .{ xml.constants.xml_namespace, error.InvalidNamespace }, .{ xml.constants.xmlns_namespace, error.InvalidNamespace }, .{ "\x01", error.InvalidCharacter },
    };
    for (namespaces) |case| try testing.expectError(case[1], xml.encode_value([]const u8, "r", &value, &buffer, .{ .features = options.features, .namespace = case[0] }));
}
