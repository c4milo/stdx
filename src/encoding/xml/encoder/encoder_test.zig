//! What `Encoder` and `DocumentWriter` write for each token, and which tokens they refuse.

const std = @import("std");
const testing = std.testing;
const platform = @import("platform");
const xml = @import("../xml.zig");

const DocumentWriter = xml.DocumentWriter;
const Token = xml.Token;

const buffer_len = 1024;
/// An encoder gives its error again at each later call.
const refused_calls = 2;
const Storage = xml.EncoderStorage(.{});
const plain: xml.EncoderOptions = .{ .features = platform.CpuFeatures.target(), .xml_declaration = false };
const version_1_1: xml.EncoderOptions = .{ .features = plain.features, .version = .@"1.1" };

/// Requires the document of some tokens, whole and with each size of the output.
fn expect_document(expected: []const u8, tokens: []const Token, options: xml.EncoderOptions) !void {
    var storage: Storage = undefined;
    var buffer: [buffer_len]u8 = undefined;
    var writer: DocumentWriter = .init(&buffer, storage.memory(), options);
    for (tokens) |token| try writer.write(token);
    try testing.expectEqualStrings(expected, writer.written());
    for (1..expected.len + 1) |step| {
        var encoder: xml.Encoder = .init(storage.memory(), options);
        var len: usize = 0;
        for (tokens) |token| len += try write_in_steps(&encoder, token, buffer[len..], step);
        try testing.expect(encoder.is_done());
        try testing.expectEqualStrings(expected, buffer[0..len]);
    }
}

fn write_in_steps(encoder: *xml.Encoder, token: Token, output: []u8, step: usize) !usize {
    var len: usize = 0;
    for (0..output.len) |_| {
        const progress = try encoder.encode(token, output[len..][0..step]);
        len += progress.written;
        if (progress.status == .done) return len;
        try testing.expectEqual(step, progress.written);
        try testing.expect(!encoder.is_done());
    }
    return error.TestUnexpectedResult;
}

/// Requires that the encoder takes each token but the last, and refuses that one twice.
fn expect_refused(expected: xml.EncodeError, tokens: []const Token, options: xml.EncoderOptions) !void {
    var storage: Storage = undefined;
    try expect_refused_in(expected, tokens, options, storage.memory());
}

fn expect_refused_in(expected: xml.EncodeError, tokens: []const Token, options: xml.EncoderOptions, memory: xml.EncoderMemory) !void {
    var buffer: [buffer_len]u8 = undefined;
    var writer: DocumentWriter = .init(&buffer, memory, options);
    const last = tokens.len - 1;
    for (tokens[0..last]) |token| try writer.write(token);
    const len = writer.len;
    for (0..refused_calls) |_| try testing.expectError(expected, writer.write(tokens[last]));
    try testing.expectEqual(len, writer.len);
    try testing.expect(!writer.encoder.is_done());
}

fn attribute(name: []const u8, value: []const u8) Token {
    return .{ .attribute = .{ .name = name, .value = value } };
}

const a: Token = .{ .start_element = "a" };
const end: Token = .end_element;

test "each token has its form" {
    try expect_document(
        "<?xml version=\"1.0\" encoding=\"UTF-8\"?><!-- b --><!DOCTYPE a><?p?><a b=\"&lt;&quot;\" c=\"\">x&amp;y<b/><?q d ?><!----></a><!--e-->",
        &.{
            .{ .comment = " b " },
            .{ .doctype = .{ .name = "a", .external_id = .{} } },
            .{ .processing_instruction = .{ .target = "p", .data = "" } },
            a,
            attribute("b", "<\""),
            attribute("c", ""),
            .{ .text = "x&" },
            .{ .text = "y" },
            .{ .start_element = "b" },
            .{ .text = "" },
            end,
            .{ .processing_instruction = .{ .target = "q", .data = "d " } },
            .{ .comment = "" },
            end,
            .{ .comment = "e" },
        },
        .{ .features = plain.features },
    );
}

test "a document type has the identifiers of something outside the document" {
    const cases = [_]struct { []const u8, xml.ExternalId }{
        .{ "<!DOCTYPE a SYSTEM \"s\"><a/>", .{ .system_id = "s" } },
        .{ "<!DOCTYPE a SYSTEM 's\"&'><a/>", .{ .system_id = "s\"&" } },
        .{ "<!DOCTYPE a PUBLIC \"-//p' q\" \"\"><a/>", .{ .public_id = "-//p' q", .system_id = "" } },
    };
    for (cases) |case| try expect_document(case[0], &.{ .{ .doctype = .{ .name = "a", .external_id = case[1] } }, a, end }, plain);
    const refused = [_]struct { xml.EncodeError, xml.ExternalId }{
        .{ error.InvalidDeclaration, .{ .public_id = "p" } },
        .{ error.InvalidDeclaration, .{ .system_id = "\"'" } },
        .{ error.InvalidDeclaration, .{ .system_id = "a\rb" } },
        .{ error.InvalidDeclaration, .{ .public_id = "\"", .system_id = "s" } },
        .{ error.InvalidDeclaration, .{ .public_id = " p", .system_id = "s" } },
        .{ error.InvalidDeclaration, .{ .public_id = "p ", .system_id = "s" } },
        .{ error.InvalidDeclaration, .{ .public_id = "p  q", .system_id = "s" } },
        .{ error.InvalidDeclaration, .{ .public_id = "p\nq", .system_id = "s" } },
        .{ error.InvalidCharacter, .{ .system_id = "\x01" } },
    };
    for (refused) |case| try expect_refused(case[0], &.{.{ .doctype = .{ .name = "a", .external_id = case[1] } }}, plain);
    try expect_refused(error.InvalidName, &.{.{ .doctype = .{ .name = "", .external_id = .{} } }}, plain);
}

test "a text with no bytes leaves the tag open" {
    const text: Token = .{ .text = "" };
    try expect_document("<a p:b=\"1\" xmlns:p=\"u\"/>", &.{ a, text, attribute("p:b", "1"), text, attribute("xmlns:p", "u"), text, end }, plain);
    try expect_refused(error.UndeclaredPrefix, &.{ a, attribute("p:b", "1"), text, end }, plain);
}

test "the methods of a document writer write one token each" {
    var storage: Storage = undefined;
    var buffer: [buffer_len]u8 = undefined;
    var writer: DocumentWriter = .init(&buffer, storage.memory(), plain);
    try writer.doctype("a", .{ .system_id = "s" });
    try writer.start_element("a");
    try writer.attribute("b", "1");
    try writer.text("t");
    try writer.text_element("c", "u");
    try writer.text_element("d", "");
    try writer.comment("e");
    try writer.processing_instruction("f", "g");
    try writer.end_element();
    const expected = "<!DOCTYPE a SYSTEM \"s\"><a b=\"1\">t<c>u</c><d/><!--e--><?f g?></a>";
    try testing.expectEqualStrings(expected, writer.written());
    var short: DocumentWriter = .init(buffer[0..4], storage.memory(), plain);
    try short.start_element("a");
    try testing.expectError(error.NoSpaceLeft, short.text("bcd"));
}

test "a token with bytes that XML does not allow is refused" {
    const cases = [_]struct { xml.EncodeError, Token }{
        .{ error.InvalidUtf8, .{ .text = "a\xFF" } },
        .{ error.InvalidUtf8, .{ .text = "a\xC3" } },
        .{ error.InvalidCharacter, .{ .text = "a\x00" } },
        .{ error.InvalidCharacter, .{ .text = "\u{FFFE}" } },
        .{ error.InvalidCharacter, attribute("b", "\x1F") },
        .{ error.InvalidCharacter, .{ .comment = "\x01" } },
        .{ error.InvalidComment, .{ .comment = "a--b" } },
        .{ error.InvalidComment, .{ .comment = "a-" } },
        .{ error.InvalidComment, .{ .comment = "a\r\n" } },
        .{ error.InvalidCharacter, .{ .processing_instruction = .{ .target = "p", .data = "\x01" } } },
        .{ error.InvalidProcessingInstruction, .{ .processing_instruction = .{ .target = "p", .data = "a?>" } } },
        .{ error.InvalidProcessingInstruction, .{ .processing_instruction = .{ .target = "p", .data = " a" } } },
        .{ error.InvalidProcessingInstruction, .{ .processing_instruction = .{ .target = "p", .data = "a\r" } } },
        .{ error.InvalidName, .{ .processing_instruction = .{ .target = "", .data = "" } } },
        .{ error.InvalidQualifiedName, .{ .processing_instruction = .{ .target = "p:q", .data = "" } } },
        .{ error.ReservedTarget, .{ .processing_instruction = .{ .target = "xML", .data = "" } } },
        .{ error.DuplicateAttribute, attribute("id", "") },
    };
    for (cases) |case| try expect_refused(case[0], &.{ a, attribute("id", ""), case[1] }, plain);
}

test "a document with a refused token after its root is not done" {
    try expect_refused(error.InvalidComment, &.{ a, end, .{ .comment = "--" } }, plain);
}

test "a token of references fits in an output of its length, and in no smaller one" {
    var storage: Storage = undefined;
    const quotes: [buffer_len / 8]u8 = @splat('"');
    const start_len = "<a b=\"\"".len;
    var buffer: [start_len + quotes.len * "&quot;".len]u8 = undefined;
    for (start_len..buffer.len) |len| {
        var writer: DocumentWriter = .init(buffer[0..len], storage.memory(), plain);
        try writer.start_element("a");
        try testing.expectError(error.NoSpaceLeft, writer.attribute("b", &quotes));
        try testing.expectEqual(len, writer.len);
    }
    var writer: DocumentWriter = .init(&buffer, storage.memory(), plain);
    try writer.start_element("a");
    try writer.attribute("b", &quotes);
    try testing.expectEqual(buffer.len, writer.len);
}

test "a name must be one that XML allows" {
    const long = "a-name.of_more-than-16-bytes";
    const right = [_][]const u8{ "a", "_", "a1", "\u{E9}", "a\u{B7}", long, "sixteen-bytes--a", long ++ "\u{E9}" };
    for (right) |name| {
        var buffer: [buffer_len]u8 = undefined;
        const expected = try std.fmt.bufPrint(&buffer, "<{s} {s}=\"\"/>", .{ name, name });
        try expect_document(expected, &.{ .{ .start_element = name }, attribute(name, ""), end }, plain);
    }
    const wrong = [_][]const u8{ "", "1", "-a", "a b", "a>", "a=", "a\x00", "\u{B7}", "\xFF", "a\xC3", "a\u{D7}", long ++ " ", "sixteen-bytes--/" };
    for (wrong) |name| {
        try expect_refused(error.InvalidName, &.{.{ .start_element = name }}, plain);
        try expect_refused(error.InvalidName, &.{ a, attribute(name, "") }, plain);
    }
    for ([_][]const u8{ ":", ":a", "a:", "a:b:c", "a:1", long ++ ":" }) |name| {
        try expect_refused(error.InvalidQualifiedName, &.{.{ .start_element = name }}, plain);
        const without_namespaces: xml.EncoderOptions = .{ .features = plain.features, .xml_declaration = false, .namespaces = false };
        var buffer: [buffer_len]u8 = undefined;
        const expected = try std.fmt.bufPrint(&buffer, "<{s}/>", .{name});
        try expect_document(expected, &.{ .{ .start_element = name }, end }, without_namespaces);
    }
}

test "a prefix needs a declaration on its element or around it" {
    const text: Token = .{ .text = "x" };
    try expect_document("<p:a p:b=\"1\" xmlns:p=\"u\"><p:c xml:lang=\"\"/></p:a>", &.{
        .{ .start_element = "p:a" }, attribute("p:b", "1"),     attribute("xmlns:p", "u"),
        .{ .start_element = "p:c" }, attribute("xml:lang", ""), end,
        end,
    }, plain);
    try expect_refused(error.UndeclaredPrefix, &.{ .{ .start_element = "p:a" }, text }, plain);
    try expect_refused(error.UndeclaredPrefix, &.{ .{ .start_element = "p:a" }, end }, plain);
    try expect_refused(error.UndeclaredPrefix, &.{ a, attribute("p:b", ""), .{ .start_element = "b" } }, plain);
    // The declaration ends with its element.
    try expect_refused(error.UndeclaredPrefix, &.{ a, .{ .start_element = "b" }, attribute("xmlns:p", "u"), end, .{ .start_element = "p:c" }, end }, plain);
}

test "two attributes of one name are refused, also with two prefixes" {
    try expect_refused(error.DuplicateAttribute, &.{ a, attribute("p:b", ""), attribute("q:b", ""), attribute("xmlns:p", "u"), attribute("xmlns:q", "u"), end }, plain);
    try expect_document("<a p:b=\"\" q:b=\"\" b=\"\" xmlns:p=\"u\" xmlns:q=\"v\"/>", &.{
        a, attribute("p:b", ""), attribute("q:b", ""), attribute("b", ""), attribute("xmlns:p", "u"), attribute("xmlns:q", "v"), end,
    }, plain);
    try expect_refused(error.DuplicateAttribute, &.{ a, attribute("xmlns", "u"), attribute("xmlns", "v") }, plain);
}

test "a declaration cannot change the reserved prefixes and namespaces" {
    const cases = [_][2][]const u8{
        .{ "xmlns:xml", "u" },                         .{ "xmlns:p", xml.constants.xml_namespace }, .{ "xmlns:xmlns", "u" },
        .{ "xmlns", xml.constants.xmlns_namespace },   .{ "xmlns", xml.constants.xml_namespace },   .{ "xmlns:p", "" },
        .{ "xmlns:p", xml.constants.xmlns_namespace },
    };
    for (cases) |case| try expect_refused(error.InvalidNamespace, &.{ a, attribute(case[0], case[1]) }, plain);
    try expect_refused(error.InvalidNamespace, &.{.{ .start_element = "xmlns:a" }}, plain);
    try expect_document("<a xmlns:xml=\"" ++ xml.constants.xml_namespace ++ "\" xmlns=\"\"/>", &.{ a, attribute("xmlns:xml", xml.constants.xml_namespace), attribute("xmlns", ""), end }, plain);
    // XML Names 1.1 §6.1: a declaration can take a prefix away.
    try expect_refused(error.UndeclaredPrefix, &.{ a, attribute("xmlns:p", "u"), .{ .start_element = "p:b" }, attribute("xmlns:p", ""), end }, version_1_1);
}

test "XML 1.1 holds control characters as references, and refuses them where none can stand" {
    try expect_document("<?xml version=\"1.1\" encoding=\"UTF-8\"?><a b=\"&#x1;\">&#x85;\u{E9}</a>", &.{ a, attribute("b", "\x01"), .{ .text = "\u{85}\u{E9}" }, end }, version_1_1);
    try expect_refused(error.InvalidCharacter, &.{ a, .{ .text = "\x00" } }, version_1_1);
    try expect_refused(error.InvalidCharacter, &.{ a, .{ .text = "\u{FFFF}" } }, version_1_1);
    try expect_refused(error.InvalidUtf8, &.{ a, .{ .text = "\xFF" } }, version_1_1);
    for ([_][]const u8{ "\x01", "\r", "\x7F", "\u{85}", "\u{2028}" }) |bytes| {
        try expect_refused(error.InvalidComment, &.{.{ .comment = bytes }}, version_1_1);
        try expect_refused(error.InvalidProcessingInstruction, &.{.{ .processing_instruction = .{ .target = "p", .data = bytes } }}, version_1_1);
    }
    try expect_document("<?xml version=\"1.1\" encoding=\"UTF-8\"?><!--\t\n\u{E9}--><a/>", &.{ .{ .comment = "\t\n\u{E9}" }, a, end }, version_1_1);
}

test "a token that passes a limit is refused, and one at the limit is not" {
    var storage: xml.EncoderStorage(.{ .depth = 2, .attributes = 1, .namespaces = 1, .names_len = 13 }) = undefined;
    const memory = storage.memory();
    try expect_refused_in(error.TooDeep, &.{ a, a, a }, plain, memory);
    try expect_refused_in(error.TooManyAttributes, &.{ a, attribute("b", ""), attribute("c", "") }, plain, memory);
    try expect_refused_in(error.TooManyNamespaces, &.{ a, attribute("xmlns", "u"), a, attribute("xmlns", "v") }, plain, memory);
    // The first two names have 13 bytes. The names of the attributes are free again after the tag.
    const names: [3]xml.Token = .{ .{ .start_element = "a23456" }, attribute("b234567", ""), .{ .start_element = "c" } };
    try expect_refused_in(error.NamesTooLong, &.{ names[0], attribute("b2345678", "") }, plain, memory);
    try expect_refused_in(error.NamesTooLong, &(names ++ .{attribute("d234567", "")}), plain, memory);
    try expect_refused_in(error.NamesTooLong, &.{ a, attribute("xmlns:p", "urn:p") }, plain, memory);
    // The bytes of an element are free again after it.
    var buffer: [buffer_len]u8 = undefined;
    var writer: DocumentWriter = .init(&buffer, memory, plain);
    for (names ++ .{ end, end }) |token| try writer.write(token);
    try testing.expectEqualStrings("<a23456 b234567=\"\"><c/></a23456>", writer.written());
    writer = .init(&buffer, memory, plain);
    try writer.start_element("a");
    for (0..3) |_| try writer.text_element("b23456789012", "");
    try writer.end_element();
    try testing.expectEqualStrings("<a><b23456789012/><b23456789012/><b23456789012/></a>", writer.written());
}
