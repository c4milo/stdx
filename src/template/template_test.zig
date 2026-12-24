//! The tests of a whole page: what each type of data writes.
const std = @import("std");
const testing = std.testing;
const template = @import("template.zig");
const Writer = std.Io.Writer;

const output_len = 512;

fn expect_page(expected: []const u8, comptime source: []const u8, data: anytype) !void {
    var output: [output_len]u8 = undefined;
    var writer: Writer = .fixed(&output);
    try template.Page(source, &.{.{ .name = "row", .source = "<i>{{name}}</i>" }}).write(&writer, data);
    try testing.expectEqualStrings(expected, writer.buffered());
}

const Color = enum { red, blue };

const Bold = struct {
    text: []const u8,

    pub fn write_html(bold: *const Bold, writer: *Writer) Writer.Error!void {
        try writer.writeAll("<b>");
        try template.write_text(writer, bold.text);
        try writer.writeAll("</b>");
    }
};

const Client = struct { name: []const u8, owner: ?*const Client = null };

test "each type of value has its text" {
    const text: []const u8 = "<\"a\">";
    const array = "a&b".*;
    try expect_page("&lt;&quot;a&quot;&gt; a&amp;b lit -7 blue <b>&lt;</b>", "{{text}} {{array}} {{literal}} {{number}} {{color}} {{bold}}", &.{
        .text = text,
        .array = array,
        .literal = "lit",
        .number = @as(i32, -7),
        .color = Color.blue,
        .bold = Bold{ .text = "<" },
    });
    const some: ?[]const u8 = "x";
    const none: ?u32 = null;
    try expect_page("[x][]", "[{{some}}][{{none}}]", &.{ .some = some, .none = none });
}

test "an integer has each of its digits" {
    try expect_page("0 9 10 99 100 -10", "{{a}} {{b}} {{c}} {{d}} {{e}} {{f}}", &.{ .a = @as(u8, 0), .b = @as(u8, 9), .c = @as(u8, 10), .d = @as(u8, 99), .e = @as(u8, 100), .f = @as(i8, -10) });
    try expect_page("18446744073709551615 -9223372036854775808 18446744073709551616", "{{a}} {{b}} {{c}}", &.{
        .a = @as(u64, std.math.maxInt(u64)),
        .b = @as(i64, std.math.minInt(i64)),
        .c = @as(u128, std.math.maxInt(u64)) + 1,
    });
}

test "a section follows a bool, an optional and a list" {
    const Data = struct { yes: bool, name: ?[]const u8, items: []const []const u8 };
    const source = "{{#yes}}yes{{/yes}}{{^yes}}no{{/yes}} {{#name}}[{{.}}]{{/name}}{{^name}}none{{/name}} {{#items}}{{.}},{{/items}}{{^items}}empty{{/items}}";
    try expect_page("yes [&amp;] a,b,", source, &Data{ .yes = true, .name = "&", .items = &.{ "a", "b" } });
    try expect_page("no none empty", source, &Data{ .yes = false, .name = null, .items = &.{} });
    const numbers = [_]u16{ 1, 2 };
    try expect_page("1 2 ", "{{#numbers}}{{.}} {{/numbers}}", &.{ .numbers = numbers });
    try expect_page("1 2 ", "{{#numbers}}{{.}} {{/numbers}}", &.{ .numbers = &numbers });
}

test "a section on a text is for the whole text, when it is not empty" {
    const source = "{{#name}}[{{name}} {{.}}]{{/name}}{{^name}}none{{/name}}";
    try expect_page("[ab ab]", source, &.{ .name = @as([]const u8, "ab") });
    try expect_page("[ab ab]", source, &.{ .name = "ab".* });
    try expect_page("none", source, &.{ .name = "" });
}

test "a value that starts an address has its scheme checked" {
    const source = "<a href=\"{{link}}\" title=\"{{link}}\"></a>";
    try expect_page("<a href=\"https://a?b&amp;c\" title=\"https://a?b&amp;c\"></a>", source, &.{ .link = "https://a?b&c" });
    try expect_page("<a href=\"about:invalid\" title=\"javascript:a\"></a>", source, &.{ .link = @as(?[]const u8, "javascript:a") });
    const Link = enum { @"/a", @"javascript:a" };
    try expect_page("<a href=\"/a\" title=\"/a\"></a>", source, &.{ .link = Link.@"/a" });
    try expect_page("<a href=\"about:invalid\" title=\"javascript:a\"></a>", source, &.{ .link = Link.@"javascript:a" });
}

test "a name is a field of the item first, and then of what surrounds it" {
    const owner: Client = .{ .name = "o" };
    const clients: []const Client = &.{ .{ .name = "a", .owner = &owner }, .{ .name = "b" } };
    const by_address: []const *const Client = &.{&owner};
    const data = .{ .name = "page", .clients = clients, .title = "t", .first = &owner, .by_address = by_address, .inner = .{ .client = &owner } };
    try expect_page("a/t(o) b/t ", "{{#clients}}{{name}}/{{title}}{{#owner}}({{name}}){{/owner}} {{/clients}}", &data);
    try expect_page("o o <i>o</i>", "{{first.name}} {{inner.client.name}} {{#by_address}}{{>row}}{{/by_address}}", &data);
}

test "a page goes through a buffer that is shorter than it" {
    const Page = template.Page("<p>{{#items}}<b>{{.}}</b>{{/items}}</p>", &.{});
    const items: []const []const u8 = &.{ "a text that is longer than the buffer", "<" };
    var output: [output_len]u8 = undefined;
    for (1..64) |buffer_len| {
        var sink: Writer = .fixed(&output);
        var buffer: [64]u8 = undefined;
        var hashed = sink.hashed(std.hash.Crc32.init(), buffer[0..buffer_len]);
        try Page.write(&hashed.writer, &.{ .items = items });
        try hashed.writer.flush();
        try testing.expectEqualStrings("<p><b>a text that is longer than the buffer</b><b>&lt;</b></p>", sink.buffered());
    }
    var short: Writer = .fixed(output[0..20]);
    try testing.expectError(error.WriteFailed, Page.write(&short, &.{ .items = items }));
}
