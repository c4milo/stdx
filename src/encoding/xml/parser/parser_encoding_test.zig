//! Encodings, the XML declaration and the characters of the two versions (XML §2.2, §2.8, §4.3.3, XML 1.1 §2.11).

const std = @import("std");
const testing = std.testing;
const log = @import("../event_log_test.zig");
const xml = @import("../xml.zig");
const expect = log.expect;
const refused = log.expect_refused;

test "the XML declaration" {
    try expect("<?xml version='1.0'?><a/>", "xml=1.0,null,null (a a)");
    try expect("<?xml version=\"1.0\" encoding=\"utf-8\" standalone='no' ?><a/>", "xml=1.0,utf-8,false (a a)");
    try expect("<?xml version='1.7' standalone='yes'?><a/>", "xml=1.7,null,true (a a)");
    try refused("<?xml?><a/>", error.ReservedTarget, 2);
    try refused("<?xml encoding='UTF-8'?><a/>", error.InvalidXmlDeclaration, 5);
    try refused("<?xml version='2.0'?><a/>", error.InvalidXmlDeclaration, 15);
    try refused("<?xml version='1.0' standalone='maybe'?><a/>", error.InvalidXmlDeclaration, 32);
    try refused("<?xml version='?>", error.InvalidXmlDeclaration, 15);
    try refused("<?xml version='1.0' encoding=\"?>aaaa", error.InvalidXmlDeclaration, 30);
    try refused("<?xml version='1.0'encoding='UTF-8'?><a/>", error.InvalidXmlDeclaration, 19);
    try refused(" <?xml version='1.0'?><a/>", error.ReservedTarget, 3);
}

test "a document says the encoding that it has" {
    try refused("<?xml version='1.0' encoding='EUC-JP'?><a/>", error.UnsupportedEncoding, 0);
    try refused("<?xml version='1.0' encoding='UTF-16'?><a/>", error.EncodingMismatch, 0);
}

test "a byte order mark is no part of the document" {
    var storage: xml.Storage(.{}) = undefined;
    var parser: xml.Parser = .init(storage.memory(), log.options);
    parser.set_input("\xEF\xBB\xBF<a/>");
    _ = try parser.next();
    try testing.expectEqual(0, parser.position().offset);
    try refused("<a/>\u{FEFF}", error.ContentOutsideRoot, 4);
}

test "bytes that are not UTF-8, after the events before them" {
    try refused("<a>x\xFF</a>", error.InvalidUtf8, 4);
    try refused("<a>\xC0\xBC</a>", error.InvalidUtf8, 3);
    try refused("<a>\xED\xA0\x80</a>", error.InvalidUtf8, 3);
    try refused("<a>\xE2\x82</a>", error.InvalidUtf8, 3);
    try refused("<a>\xE2\x82", error.InvalidUtf8, 3);
}

test "characters that no document holds" {
    try refused("<a>\x00</a>", error.InvalidCharacter, 3);
    try refused("<a>\x01</a>", error.InvalidCharacter, 3);
    try refused("<a b='\x1F'/>", error.InvalidCharacter, 6);
    try refused("<a>\u{FFFE}</a>", error.InvalidCharacter, 3);
    try refused("<a>\u{FFFF}</a>", error.InvalidCharacter, 3);
    try expect("<a>\t\u{7F}\u{85}\u{FFFD}</a>", "(a \"\t\u{7F}\u{85}\u{FFFD}\" a)");
}

const start_1_1 = "<?xml version='1.1'?>";

test "XML 1.1 has two more line ends, and takes most control characters as references" {
    try expect(start_1_1 ++ "<a>1\u{85}2\u{2028}3\r\u{85}4\r\n5</a>", "xml=1.1,null,null (a \"1\n2\n3\n4\n5\" a)");
    try expect(start_1_1 ++ "<a b='&#1;'>&#x1F;</a>", "xml=1.1,null,null (a b=\"\x01\" \"\x1F\" a)");
    try refused(start_1_1 ++ "<a>&#0;</a>", error.InvalidCharacterReference, start_1_1.len + 3);
    try refused(start_1_1 ++ "<a>\x01</a>", error.InvalidCharacter, start_1_1.len + 3);
    try refused(start_1_1 ++ "<a>\x7F</a>", error.InvalidCharacter, start_1_1.len + 3);
    try refused("<a>&#x1F;</a>", error.InvalidCharacterReference, 3);
}

test "UTF-16 that is cut or wrong" {
    var storage: xml.Storage(.{}) = undefined;
    const cases = [_][]const u8{ "\xFF\xFE<\x00a\x00>\x00\x00\xD8", "\xFF\xFE<\x00a\x00>\x00\x00\xDCx\x00", "\xFE\xFF\x00<\x00a\x00>\x00" };
    for (cases) |document| {
        var parser: xml.Parser = .init(storage.memory(), log.options);
        parser.set_input(document);
        try testing.expectEqualStrings("a", (try parser.next()).?.start_element.name.qualified);
        try testing.expectError(error.InvalidUtf16, parser.next());
        try testing.expectEqual(3, parser.position().offset);
    }
}
