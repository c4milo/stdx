//! The calls of `Parser`, as a program makes them.

const std = @import("std");
const testing = std.testing;
const log = @import("event_log_test.zig");
const xml = @import("xml.zig");

const feed_text =
    \\<feed xmlns="urn:feed">
    \\  <entry id="1"><title>a</title><link/></entry>
    \\  <entry id="2"/>
    \\</feed>
;

test "a program reads the values that it wants, and skips the rest" {
    var storage: xml.Storage(.{}) = undefined;
    var parser: xml.Parser = .init(storage.memory(), log.options);
    parser.set_input(feed_text);
    var ids: [2]u8 = undefined;
    var count: usize = 0;
    while (try parser.next()) |event| {
        const tag = if (event == .start_element) event.start_element else continue;
        if (!tag.name.is("urn:feed", "entry")) continue;
        ids[count] = tag.attribute("", "id").?[0];
        count += 1;
        parser.skip();
        const end = (try parser.next()).?;
        try testing.expect(end.end_element.is("urn:feed", "entry"));
        try testing.expectEqual(1, parser.depth());
    }
    try testing.expectEqualStrings("12", ids[0..count]);
}

test "skip in the middle of an element passes the rest of it" {
    var storage: xml.Storage(.{}) = undefined;
    var parser: xml.Parser = .init(storage.memory(), log.options);
    parser.set_input("<a><b><c/>x<d>y</d></b>z</a>");
    for (0..3) |_| _ = try parser.next();
    // The parser is inside `c`, and then after it.
    try testing.expectEqualStrings("c", (try parser.next()).?.end_element.qualified);
    parser.skip();
    parser.skip();
    try testing.expectEqualStrings("b", (try parser.next()).?.end_element.qualified);
    try testing.expectEqualStrings("z", (try parser.next()).?.text);
}

test "skip still refuses what is wrong inside the element" {
    var storage: xml.Storage(.{}) = undefined;
    var parser: xml.Parser = .init(storage.memory(), log.options);
    parser.set_input("<a><b><c></b></a>");
    _ = try parser.next();
    parser.skip();
    try testing.expectError(error.MismatchedEndTag, parser.next());
}

test "skip goes on when the element arrives in pieces" {
    var storage: xml.Storage(.{}) = undefined;
    var parser: xml.Parser = .init(storage.memory(), log.options);
    const document = "<a><b>text<c/></b>z</a>";
    var fed: usize = 0;
    var is_skipped = false;
    while (try parser.next()) |event| switch (event) {
        .needs_input => {
            if (fed == document.len) parser.end_input() else fed += parser.feed(document[fed..][0..1]);
        },
        .start_element => |tag| if (tag.name.is("", "b")) {
            parser.skip();
            is_skipped = true;
        } else try testing.expectEqualStrings("a", tag.name.qualified),
        .end_element => |name| try testing.expect(!name.is("", "c")),
        .text => |text| try testing.expectEqualStrings("z", text),
        else => return error.TestUnexpectedResult,
    };
    try testing.expect(is_skipped);
}

test "position names the start of each event, and the end of the document after the last" {
    var storage: xml.Storage(.{}) = undefined;
    var parser: xml.Parser = .init(storage.memory(), log.options);
    parser.set_input("<a>\n b<c/></a>\n");
    const offsets = [_]u64{ 0, 3, 6, 6, 10 };
    const columns = [_]u64{ 1, 4, 3, 3, 7 };
    for (offsets, columns, 0..) |offset, column, index| {
        _ = (try parser.next()).?;
        try testing.expectEqual(xml.Position{ .offset = offset, .line = if (index < 2) 1 else 2, .column = column }, parser.position());
    }
    try testing.expectEqual(null, try parser.next());
    try testing.expectEqual(xml.Position{ .offset = 15, .line = 3, .column = 1 }, parser.position());
    try testing.expectEqual(null, try parser.next());
}

test "position names the line feed of a text that starts with a line end of two bytes" {
    for ([_][]const u8{ "<a>\r\nfoo</a>", "<a>\r\nfoo]bar</a>", "<a>\r\n</a>" }) |document| {
        try log.expect_text_offset(document, 4);
    }
}

test "position names a tag whose values hold references" {
    var storage: xml.Storage(.{}) = undefined;
    var parser: xml.Parser = .init(storage.memory(), log.options);
    parser.set_input("<r><a b='x&amp;y' c='z&#65;'/></r>");
    _ = try parser.next();
    for (0..2) |_| {
        _ = try parser.next();
        try testing.expectEqual(3, parser.position().offset);
    }
}

test "position counts the lines of XML 1.1 wherever a piece ends" {
    const document = "<?xml version='1.1'?>\r\u{2028}<a>\r\u{85}\r</b>";
    for (1..document.len) |first_len| {
        var storage: xml.Storage(.{}) = undefined;
        var parser: xml.Parser = .init(storage.memory(), log.options);
        try testing.expectEqual(first_len, parser.feed(document[0..first_len]));
        while ((try parser.next()).? != .needs_input) {}
        _ = parser.feed(document[first_len..]);
        parser.end_input();
        const reason = while (parser.next()) |event| {
            if (event == null) return error.TestExpectedError;
        } else |reason| reason;
        try testing.expectEqual(error.MismatchedEndTag, reason);
        try testing.expectEqual(4, parser.position().line);
    }
}

test "position counts the lines of the pieces that are gone" {
    var storage: xml.Storage(.{ .token_len = 32 }) = undefined;
    var parser: xml.Parser = .init(storage.memory(), log.options);
    const document = "<a>" ++ "line\n" ** 100 ++ "  <b></c></a>";
    var left: []const u8 = document;
    const reason = while (parser.next()) |event| {
        if (event.? == .needs_input) left = left[parser.feed(left)..];
    } else |reason| reason;
    try testing.expectEqual(error.MismatchedEndTag, reason);
    try testing.expectEqual(xml.Position{ .offset = 510, .line = 101, .column = 8 }, parser.position());
}

test "position names the last event after feed moved the bytes" {
    var storage: xml.Storage(.{ .token_len = 32 }) = undefined;
    var parser: xml.Parser = .init(storage.memory(), log.options);
    const document = "<a>" ++ "x" ** 200 ++ "</a>";
    const fed = parser.feed(document);
    while ((try parser.next()).? != .needs_input) {}
    const before = parser.position();
    try testing.expect(parser.feed(document[fed..]) > 0);
    try testing.expectEqual(before, parser.position());
}

test "position stays when a program feeds before the parser asks for it" {
    const document = "<!DOCTYPE a [<!ENTITY e '<c/>x<d>'>]>\n<a><b/>&e;</a>";
    const first_len = document.len - "&e;</a>".len;
    var storage: xml.Storage(.{}) = undefined;
    var parser: xml.Parser = .init(storage.memory(), log.options);
    _ = parser.feed(document[0..first_len]);
    while ((try parser.next()).? != .start_element or parser.depth() < 2) {}
    const tag_at = parser.position();
    for (document[first_len..]) |byte| {
        _ = parser.feed(&.{byte});
        try testing.expectEqual(tag_at, parser.position());
    }
    try testing.expectEqualStrings("b", (try parser.next()).?.end_element.qualified);
    try testing.expectEqual(tag_at, parser.position());
    // The refusal is in the entity, so its place is that of the reference.
    const reason = while (parser.next()) |_| {
        _ = parser.feed(" ");
    } else |reason| reason;
    try testing.expectEqual(error.EntityNotNested, reason);
    try testing.expectEqual(first_len, parser.position().offset);
}

test "the memory for names is free again after each element" {
    var storage: xml.Storage(.{ .names_len = 16 }) = undefined;
    var parser: xml.Parser = .init(storage.memory(), log.options);
    const document = "<a>" ++ "<name/>" ** 20 ++ "</a>";
    _ = parser.feed(document);
    parser.end_input();
    var count: usize = 0;
    while (try parser.next()) |_| count += 1;
    try testing.expectEqual(42, count);
}

test "feed takes what fits, and the rest after the events" {
    var storage: xml.Storage(.{ .token_len = 32 }) = undefined;
    var parser: xml.Parser = .init(storage.memory(), log.options);
    const document = "<a>" ++ "x" ** 200 ++ "</a>";
    const first = parser.feed(document);
    try testing.expectEqual(storage.input.len, first);
    try testing.expectEqual(0, parser.feed(document[first..]));
    var fed = first;
    var text_len: usize = 0;
    while (try parser.next()) |event| switch (event) {
        .needs_input => if (fed == document.len) parser.end_input() else {
            const taken = parser.feed(document[fed..]);
            try testing.expect(taken > 0);
            fed += taken;
        },
        .text => |text| text_len += text.len,
        else => {},
    };
    try testing.expectEqual(200, text_len);
}

test "a parser needs no memory for pieces when the document is whole" {
    var storage: xml.Storage(.{ .token_len = 0, .declarations = 0, .declarations_len = 0, .decoded_text_len = 0, .names_len = 16 }) = undefined;
    var parser: xml.Parser = .init(storage.memory(), .{ .features = log.options.features, .allow_doctype = false });
    parser.set_input("<a href='" ++ "x" ** 500 ++ "'>text</a>");
    try testing.expectEqual(500, (try parser.next()).?.start_element.attributes[0].value.len);
    try testing.expectEqualStrings("text", (try parser.next()).?.text);
    _ = try parser.next();
    try testing.expectEqual(null, try parser.next());
}
