//! Tests of `ValueDecoder` on the kinds of answers that web services give.

const std = @import("std");
const testing = std.testing;
const xml = @import("../xml.zig");

const storage_len = 4096;
/// The document that each test reads in pieces has at most this many bytes.
const document_len_max = 2048;
/// What the storage holds before a decoder.
const old_byte = 0xA5;
const storage_alignment = 16;

const Tag = struct {
    key: []const u8,
    value: ?[]const u8,
};

const Vpc = struct {
    vpc_id: []const u8,
    state: enum { pending, available },
    is_default: bool = false,
    cidr_count: ?u8,
    tags: []const Tag,
    ipv6_block: ?struct {
        cidr: []const u8,

        pub const xml_fields: xml.Fields(@This()) = .{ .cidr = .{ .name = "ipv6CidrBlock" } };
    },

    pub const xml_name_style: xml.NameStyle = .camel_case;
    pub const xml_fields: xml.Fields(@This()) = .{ .tags = .{ .name = "tagSet", .item_name = "item" } };
};

const Vpcs = struct {
    request_id: []const u8,
    vpcs: []const Vpc,

    pub const xml_name_style: xml.NameStyle = .camel_case;
    pub const xml_fields: xml.Fields(@This()) = .{ .vpcs = .{ .name = "vpcSet", .item_name = "item" } };
};

const vpcs_document =
    \\<?xml version="1.0" encoding="UTF-8"?>
    \\<!-- an answer --><DescribeVpcsResponse xmlns="urn:ec2">
    \\  <requestId>r&#45;1 &amp; <![CDATA[<2>]]></requestId>
    \\  <vpcSet>
    \\    <item><vpcId>vpc-1</vpcId><state> available </state><new><vpcId>x</vpcId></new><cidrCount>255</cidrCount>
    \\      <tagSet><item><key>a</key><value/></item><other/><item><key>b</key></item></tagSet>
    \\      <isDefault>true</isDefault>
    \\      <ipv6Block><ipv6CidrBlock>::/56</ipv6CidrBlock></ipv6Block></item>
    \\    <item><tagSet/><state>pending</state><vpcId>vpc-2</vpcId></item>
    \\  </vpcSet>
    \\</DescribeVpcsResponse>
    \\
;

const vpcs_value: Vpcs = .{ .request_id = "r-1 & <2>", .vpcs = &.{
    .{
        .vpc_id = "vpc-1",
        .state = .available,
        .is_default = true,
        .cidr_count = std.math.maxInt(u8),
        .tags = &.{ .{ .key = "a", .value = "" }, .{ .key = "b", .value = null } },
        .ipv6_block = .{ .cidr = "::/56" },
    },
    .{ .vpc_id = "vpc-2", .state = .pending, .cidr_count = null, .tags = &.{}, .ipv6_block = null },
} };

const Objects = struct {
    name: []const u8,
    contents: []const struct {
        key: []const u8,
        size: u64,

        pub const xml_name_style: xml.NameStyle = .pascal_case;
    },
    prefixes: []const struct {
        prefix: []const u8,

        pub const xml_name_style: xml.NameStyle = .pascal_case;
    },

    pub const xml_name_style: xml.NameStyle = .pascal_case;
    pub const xml_fields: xml.Fields(@This()) = .{ .prefixes = .{ .name = "CommonPrefixes" } };
};

/// The items of the two lists stand between each other.
const objects_document = "<ListBucketResult><Contents><Key>k1</Key><Size>1</Size></Contents>" ++
    "<CommonPrefixes><Prefix>p1/</Prefix></CommonPrefixes><Name>b</Name>" ++
    "<Contents><Size>18446744073709551615</Size><Key>k2</Key></Contents>" ++
    "<CommonPrefixes><Prefix>p2/</Prefix></CommonPrefixes><Contents><Key/><Size>+1</Size></Contents></ListBucketResult>";

const objects_value: Objects = .{
    .name = "b",
    .contents = &.{ .{ .key = "k1", .size = 1 }, .{ .key = "k2", .size = std.math.maxInt(u64) }, .{ .key = "", .size = 1 } },
    .prefixes = &.{ .{ .prefix = "p1/" }, .{ .prefix = "p2/" } },
};

const Price = struct {
    currency: []const u8,
    rounded: bool,
    language: ?[]const u8,
    /// An attribute of the same name in no namespace.
    unit: ?[]const u8,
    amount: i32,

    pub const xml_fields: xml.Fields(@This()) = .{
        .currency = .{ .kind = .attribute },
        .rounded = .{ .kind = .attribute, .name = "is-rounded" },
        .language = .{ .kind = .attribute, .name = "lang", .namespace = "http://www.w3.org/XML/1998/namespace" },
        .unit = .{ .kind = .attribute, .name = "lang" },
        .amount = .{ .kind = .text },
    };
};

/// A type that holds a list of itself, and lists of strings and of words.
const Folder = struct {
    name: []const u8 = "none",
    folder: []const Folder,
    files: []const []const u8,
    sizes: []const u16,

    pub const xml_fields: xml.Fields(@This()) = .{
        .name = .{ .kind = .attribute },
        .files = .{ .name = "file" },
        .sizes = .{ .item_name = "size" },
    };
};

const folders_document = "<folder name='a'><folder><file>x</file><file>y&lt;</file></folder><sizes><size>1</size><size>65535</size></sizes>" ++
    "<folder name='&#98;'><folder><folder name='c'/></folder></folder></folder>";

const folders_value: Folder = .{
    .name = "a",
    .folder = &.{
        .{ .folder = &.{}, .files = &.{ "x", "y<" }, .sizes = &.{} },
        .{ .name = "b", .folder = &.{.{
            .folder = &.{.{ .name = "c", .folder = &.{}, .files = &.{}, .sizes = &.{} }},
            .files = &.{},
            .sizes = &.{},
        }}, .files = &.{}, .sizes = &.{} },
    },
    .files = &.{},
    .sizes = &.{ 1, std.math.maxInt(u16) },
};

/// The memory of one test.
const Fixture = struct {
    parser_storage: xml.Storage(.{}) = undefined,
    storage: [storage_len]u8 align(storage_alignment) = @splat(old_byte),

    fn parser(self: *Fixture) xml.Parser {
        return .init(self.parser_storage.memory(), .{ .features = .none() });
    }

    fn decode_whole(self: *Fixture, comptime T: type, root_name: []const u8, document: []const u8, storage: []u8) !T {
        var reader = self.parser();
        reader.set_input(document);
        return xml.decode_value(T, root_name, &reader, storage);
    }

    /// Gives the document in pieces of `piece_len` bytes.
    fn decode_pieces(self: *Fixture, comptime T: type, root_name: []const u8, document: []const u8, piece_len: usize) !T {
        var reader = self.parser();
        var decoder: xml.ValueDecoder(T) = .init(root_name, &self.storage);
        var left = document;
        // Each call but the last two takes a byte.
        for (0..document.len + 1) |_| {
            if (try decoder.decode(&reader)) |value| return value;
            if (left.len == 0) reader.end_input() else left = left[reader.feed(left[0..@min(piece_len, left.len)])..];
        }
        return (try decoder.decode(&reader)).?;
    }

    /// Checks the refusal, the field and the place of the mistake.
    fn expect_refusal(self: *Fixture, comptime T: type, document: []const u8, reason: xml.ValueDecodeError, field: ?[]const u8, column: usize) !void {
        var reader = self.parser();
        reader.set_input(document);
        var decoder: xml.ValueDecoder(T) = .init("a", &self.storage);
        try testing.expectError(reason, decoder.decode(&reader));
        // A second call gives the same refusal.
        try testing.expectError(reason, decoder.decode(&reader));
        if (field) |name| try testing.expectEqualStrings(name, decoder.failed_field().?) else try testing.expectEqual(null, decoder.failed_field());
        try testing.expectEqual(column, reader.position().column);
    }
};

fn expect_value(comptime T: type, root_name: []const u8, document: []const u8, expected: T) !void {
    try testing.expect(document.len <= document_len_max);
    var fixture: Fixture = .{};
    try testing.expectEqualDeep(expected, try fixture.decode_whole(T, root_name, document, &fixture.storage));
    for (1..document.len + 1) |piece_len| {
        try testing.expectEqualDeep(expected, try fixture.decode_pieces(T, root_name, document, piece_len));
    }
    // With too little memory, the decoder says so, and it gives the value from the first length that is enough. The
    // storage starts at each alignment.
    for (0..@alignOf(u64)) |offset| {
        var is_enough = false;
        for (0..storage_len - offset) |len| {
            const value = fixture.decode_whole(T, root_name, document, fixture.storage[offset..][0..len]) catch |reason| {
                try testing.expectEqual(error.NoSpaceLeft, reason);
                try testing.expect(!is_enough);
                continue;
            };
            is_enough = true;
            try testing.expectEqualDeep(expected, value);
        }
        try testing.expect(is_enough);
    }
}

test "an answer with lists in elements of their own" {
    try expect_value(Vpcs, "DescribeVpcsResponse", vpcs_document, vpcs_value);
}

test "an answer whose lists repeat an element" {
    try expect_value(Objects, "ListBucketResult", objects_document, objects_value);
}

test "attributes, and the text beside them" {
    const document = "<price xml:lang='en' lang='u' currency='&#69;UR' is-rounded='1' other='x'> -1<b>7</b>2 <!-- c --></price>";
    try expect_value(Price, "price", document, .{ .currency = "EUR", .rounded = true, .language = "en", .unit = "u", .amount = -12 });
}

test "a type that holds a list of itself" {
    try expect_value(Folder, "folder", folders_document, folders_value);
}

test "a root element that is a string or a number" {
    try expect_value([]const u8, "a", "<a>b&amp;c</a>", "b&c");
    try expect_value(u8, "a", "<a> 7 </a>", 7);
}

test "a child has the namespace of its parent, or the one that its field names" {
    const Named = struct {
        id: ?[]const u8,
        note: ?[]const u8,

        pub const xml_fields: xml.Fields(@This()) = .{ .note = .{ .namespace = "urn:n" } };
    };
    const document = "<p:a xmlns:p='urn:p' xmlns:n='urn:n'><id>none</id><n:id>n</n:id><p:id>p</p:id><p:note>p</p:note><n:note>n</n:note></p:a>";
    try expect_value(Named, "a", document, .{ .id = "p", .note = "n" });
    try expect_value(Named, "a", "<a id='0'><id>1</id><note>2</note></a>", .{ .id = "1", .note = null });
}

test "a default is for what the document leaves out" {
    const Amount = struct {
        value: ?i32,

        pub const xml_fields: xml.Fields(@This()) = .{ .value = .{ .kind = .text } };
    };
    try expect_value(Amount, "a", "<a/>", .{ .value = null });
    try expect_value(Amount, "a", "<a><!-- c -->7</a>", .{ .value = 7 });
    const Ports = struct {
        open: []const u16 = &.{443},
        closed: []const u16 = &.{80},

        pub const xml_fields: xml.Fields(@This()) = .{ .open = .{ .item_name = "port" } };
    };
    try expect_value(Ports, "a", "<a/>", .{});
    // The element around the items says that the list is empty.
    try expect_value(Ports, "a", "<a><open/><closed>8</closed></a>", .{ .open = &.{}, .closed = &.{8} });
}

test "one element after another from an open parser" {
    var fixture: Fixture = .{};
    var parser = fixture.parser();
    parser.set_input(vpcs_document);
    var count: usize = 0;
    while (try parser.next()) |event| {
        if (event != .start_element or parser.depth() != 3) continue;
        if (!std.mem.eql(u8, event.start_element.name.local(), "item")) continue;
        var decoder: xml.ValueDecoder(Vpc) = .init_element(event.start_element, &fixture.storage);
        const value = (try decoder.decode(&parser)).?;
        try testing.expectEqualDeep(vpcs_value.vpcs[count], value);
        try testing.expectEqual(2, parser.depth());
        count += 1;
    }
    try testing.expectEqual(2, count);
}

test "a mistake names its field and its place" {
    const Inner = struct { n: u8 };
    const Outer = struct { s: []const u8 = "", b: bool = false, inner: ?Inner, items: []const Inner, words: []const u8 = "" };
    var fixture: Fixture = .{};
    try fixture.expect_refusal(Outer, "<b/>", error.UnexpectedRootElement, null, 1);
    try fixture.expect_refusal(Outer, "<a><inner></inner></a>", error.MissingField, "n", 11);
    try fixture.expect_refusal(Outer, "<a><b>1</b><b>1</b></a>", error.DuplicateField, "b", 12);
    try fixture.expect_refusal(Outer, "<a><b>yes</b></a>", error.TypeMismatch, "b", 10);
    try fixture.expect_refusal(Outer, "<a><s>x<n/></s></a>", error.TypeMismatch, "s", 8);
    try fixture.expect_refusal(Outer, "<a><items><n>256</n></items></a>", error.NumberOutOfRange, "n", 17);
    try fixture.expect_refusal(Outer, "<a><s>x</a>", error.MismatchedEndTag, null, 10);
    try fixture.expect_refusal(Outer, "<a><s>x</s></a><b/>", error.ContentOutsideRoot, null, 16);
    try fixture.expect_refusal(Outer, "<!DOCTYPE a SYSTEM 'x'><a><n>&e;</n><s>&e;</s></a>", error.SkippedEntity, "s", 40);
    try fixture.expect_refusal(Price, "<!DOCTYPE a SYSTEM 'x'><a currency='&e;'>1</a>", error.SkippedEntity, "currency", 24);
    // The entity could hold another item, or a field.
    try fixture.expect_refusal(Folder, "<!DOCTYPE a SYSTEM 'x'><a><sizes><size>1</size>&e;</sizes></a>", error.SkippedEntity, "sizes", 48);
    try fixture.expect_refusal(Outer, "<!DOCTYPE a SYSTEM 'x'><a>&e;</a>", error.SkippedEntity, null, 27);
    try fixture.expect_refusal(Price, "<a currency='E' is-rounded='x'>1</a>", error.TypeMismatch, "rounded", 1);
    try fixture.expect_refusal(Price, "<a currency='E' is-rounded='1'/>", error.TypeMismatch, "amount", 1);
}

test "a wrong enum, and a list in two elements" {
    var fixture: Fixture = .{};
    try fixture.expect_refusal(Vpc, "<a><state>new</state></a>", error.UnknownEnumName, "state", 14);
    try fixture.expect_refusal(Vpc, "<a><tagSet/><tagSet/></a>", error.DuplicateField, "tags", 13);
}

test "an element gives its memory back when it ends" {
    const Counts = struct { count: []const u16 };
    const count = 100;
    // The text of the items is longer than the storage.
    const document = "<a>" ++ ("<count>" ++ " " ** (storage_len / count) ++ "300</count>") ** count ++ "</a>";
    var fixture: Fixture = .{};
    const value = try fixture.decode_whole(Counts, "a", document, &fixture.storage);
    try testing.expectEqualSlices(u16, &@as([count]u16, @splat(300)), value.count);
    // The value does not hold the text between the elements.
    const spaced = "<a>" ++ " " ** (storage_len + 1) ++ "<count>1</count></a>";
    try testing.expectEqualSlices(u16, &.{1}, (try fixture.decode_whole(Counts, "a", spaced, &fixture.storage)).count);
}

/// Requires a value that does not fit to name the field, once the storage is long enough for the root element.
fn expect_named(comptime T: type, document: []const u8, field: []const u8) !void {
    var fixture: Fixture = .{};
    var is_named = false;
    for (0..storage_len) |len| {
        var reader = fixture.parser();
        reader.set_input(document);
        var decoder: xml.ValueDecoder(T) = .init("a", fixture.storage[0..len]);
        if (decoder.decode(&reader)) |_| break else |reason| try testing.expectEqual(error.NoSpaceLeft, reason);
        is_named = is_named or decoder.failed_field() != null;
        if (is_named) try testing.expectEqualStrings(field, decoder.failed_field().?);
    }
    try testing.expect(is_named);
}

test "a field that does not fit is named" {
    // An item takes more memory than an open element, so the second one is what does not fit for some lengths.
    const Four = struct { a: u128 = 0, b: u128 = 0, c: u128 = 0, d: u128 = 0 };
    const Large = struct {
        number: u8,
        a: Four = .{},
        b: Four = .{},
        c: Four = .{},
        d: Four = .{},
        pub const xml_fields: xml.Fields(@This()) = .{ .number = .{ .kind = .attribute } };
    };
    try expect_named(struct { numbers: []const Large }, "<a><numbers number='1'/><numbers number='2'/></a>", "numbers");
    // The struct fits for some lengths where the start of its list does not.
    try expect_named(struct { inner: struct { numbers: []const u16 } }, "<a><inner/></a>", "inner");
}
