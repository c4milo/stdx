//! Document type declarations, and what they give to a document (XML §2.8, §3.3, §4).

const std = @import("std");
const testing = std.testing;
const log = @import("../event_log_test.zig");
const xml = @import("../xml.zig");
const expect = log.expect;
const refused = log.expect_refused;

test "a declaration names the root element and what is outside" {
    try expect("<!DOCTYPE a><a/>", "doctype=a (a a)");
    try expect("<!DOCTYPE a SYSTEM 's'><a/>", "doctype=a system=s (a a)");
    try expect("<!DOCTYPE a PUBLIC ' p  q ' \"s\" [ ] ><a/>", "doctype=a public=p q system=s (a a)");
    try expect("<!DOCTYPE a [<!--c--><?p d?>]><a/>", "doctype=a --c-- ?p[d] (a a)");
    try refused("<!DOCTYPE a><!DOCTYPE a><a/>", error.ContentOutsideRoot, 12);
    try refused("<a/><!DOCTYPE a>", error.ContentOutsideRoot, 4);
    try refused("<!doctype a><a/>", error.ContentOutsideRoot, 0);
    try refused("<!DOCTYPEa><a/>", error.InvalidDeclaration, 9);
}

test "an entity stands for its text" {
    try expect("<!DOCTYPE a [<!ENTITY e 'x<b/>y'>]><a>1&e;2</a>", "doctype=a (a \"1x\" (b b) \"y2\" a)");
    try expect("<!DOCTYPE a [<!ENTITY e 'x'><!ENTITY f '&e;&e;'>]><a b='&f;'>&f;</a>", "doctype=a (a b=\"xx\" \"xx\" a)");
    try expect("<!DOCTYPE a [<!ENTITY e '1'><!ENTITY e '2'>]><a>&e;</a>", "doctype=a (a \"1\" a)");
    try expect("<!DOCTYPE a [<!ENTITY e '&#38;#60;'>]><a>&e;</a>", "doctype=a (a \"<\" a)");
    try expect("<!DOCTYPE a [<!ENTITY e '1&#13;&#10;2'>]><a>&e;</a>", "doctype=a (a \"1\r\n2\" a)");
    try expect("<!DOCTYPE a [<!ENTITY lt '&#38;#60;'>]><a>&lt;</a>", "doctype=a (a \"<\" a)");
}

test "an entity ends what it starts, and does not hold itself" {
    try refused("<!DOCTYPE a [<!ENTITY e '<b>'>]><a>&e;</b></a>", error.EntityNotNested, 35);
    try refused("<!DOCTYPE a [<!ENTITY e '</a>'>]><a>&e;", error.EntityNotNested, 36);
    try refused("<!DOCTYPE a [<!ENTITY e '</b><b>'>]><a><b>&e;</b></a>", error.EntityNotNested, 42);
    try refused("<!DOCTYPE a [<!ENTITY e '<b'>]><a>&e;/></a>", error.EntityNotNested, 34);
    try refused("<!DOCTYPE a [<!ENTITY e '&#38;'>]><a>&e;lt;</a>", error.EntityNotNested, 37);
    try refused("<!DOCTYPE a [<!ENTITY % e '&#37;e;'>%e;]><a/>", error.RecursiveEntity, 36);
    try refused("<!DOCTYPE a [<!ENTITY e '&f;'><!ENTITY f '&e;'>]><a>&e;</a>", error.RecursiveEntity, 52);
    try refused("<!DOCTYPE a [<!ENTITY e '&f;'><!ENTITY f '&e;'>]><a b='&e;'/>", error.RecursiveEntity, 55);
    try refused("<!DOCTYPE a [<!ENTITY e '<'>]><a b='&e;'/>", error.LessThanInAttribute, 36);
}

test "an entity that is outside the document is named, and never read" {
    try expect("<!DOCTYPE a [<!ENTITY e SYSTEM 's'>]><a>x&e;y</a>", "doctype=a (a \"x\" &e system=s \"y\" a)");
    try expect("<!DOCTYPE a [<!ENTITY e PUBLIC 'p' 's'>]><a>&e;</a>", "doctype=a (a &e public=p system=s a)");
    try expect("<!DOCTYPE a SYSTEM 's'><a>&e;</a>", "doctype=a system=s (a &e a)");
    try refused("<!DOCTYPE a [<!ENTITY e SYSTEM 's'>]><a b='&e;'/>", error.ExternalEntityInAttribute, 43);
    try refused("<!DOCTYPE a [<!NOTATION n SYSTEM 'n'><!ENTITY e SYSTEM 's' NDATA n>]><a>&e;</a>", error.UnparsedEntityReference, 72);
    try refused("<!DOCTYPE a><a>&e;</a>", error.UndeclaredEntity, 15);
    try refused("<?xml version='1.0' standalone='yes'?><!DOCTYPE a SYSTEM 's'><a>&e;</a>", error.UndeclaredEntity, 64);
}

test "an entity inside a value keeps its quotes, and has a space for each white space" {
    try expect("<!DOCTYPE a [<!ENTITY e '\"'>]><a b=\"1&e;2\"/>", "doctype=a (a b=\"1\"2\" a)");
    try expect("<!DOCTYPE a [<!ENTITY e '1&#13;&#10;2'>]><a b='&e;'/>", "doctype=a (a b=\"1  2\" a)");
}

test "a wrong reference in an entity is refused where the value names the entity" {
    const head = "<!DOCTYPE a [<!ENTITY e 'a text longer than the document after it &#38; '>]>";
    try refused(head ++ "<a><a b='&e;'/></a>", error.InvalidReference, head.len + 9);
    // The pieces before the tag are gone from the buffer, which is shorter than the text of the entity.
    var storage: xml.Storage(.{ .token_len = 128 }) = undefined;
    const long = "<!DOCTYPE a [<!ENTITY e '" ++ "x" ** 90 ++ "&#38; '>]>" ++ "<a>" ++ "y" ** 500 ++ "<b c='&e;'/>";
    try log.expect_refusal(storage.memory(), log.options, .{ .pieces = .{ .each = 1 } }, long, error.InvalidReference, long.len - 6);
}

test "a value says when it leaves out an entity that the parser cannot know" {
    var storage: xml.Storage(.{}) = undefined;
    var parser: xml.Parser = .init(storage.memory(), log.options);
    parser.set_input("<!DOCTYPE a SYSTEM 's'><a b='1&e;2' c='3'/>");
    _ = try parser.next();
    const attributes = (try parser.next()).?.start_element.attributes;
    try testing.expectEqualStrings("12", attributes[0].value);
    try testing.expect(attributes[0].has_skipped_entity);
    try testing.expect(!attributes[1].has_skipped_entity);
}

test "attributes get their defaults, and the spaces of their type" {
    try expect("<!DOCTYPE a [<!ATTLIST a b CDATA '1' c CDATA #IMPLIED d CDATA #FIXED '2'>]><a c='3'/>", "doctype=a (a c=\"3\" b=\"1\" d=\"2\" a)");
    try expect("<!DOCTYPE a [<!ATTLIST a b NMTOKENS #IMPLIED c CDATA #IMPLIED>]><a b=' x  y ' c=' x  y '/>", "doctype=a (a b=\"x y\" c=\" x  y \" a)");
    try expect("<!DOCTYPE a [<!ATTLIST a b (x|y) 'x'><!ATTLIST a b CDATA 'z'>]><a/>", "doctype=a (a b=\"x\" a)");
    try expect("<!DOCTYPE a [<!ATTLIST a b NMTOKENS ' x  y '>]><a/>", "doctype=a (a b=\"x y\" a)");
    try expect("<!DOCTYPE a [<!ATTLIST a xmlns CDATA 'u'>]><a/>", "doctype=a ({u}a {http://www.w3.org/2000/xmlns/}xmlns=\"u\" {u}a)");
}

test "declarations that are wrong" {
    try refused("<!DOCTYPE a [<!ELEMENT a>]><a/>", error.InvalidDeclaration, 24);
    try refused("<!DOCTYPE a [<!ELEMENT a (b,c|d)>]><a/>", error.InvalidDeclaration, 29);
    try refused("<!DOCTYPE a [<!ENTITY e>]><a/>", error.InvalidDeclaration, 23);
    try refused("<!DOCTYPE a [<!ATTLIST a b FOO #IMPLIED>]><a/>", error.InvalidDeclaration, 27);
    try refused("<!DOCTYPE a [<!FOO>]><a/>", error.InvalidDeclaration, 13);
    try refused("<!DOCTYPE a [<!ENTITY e '%p;'>]><a/>", error.ParameterEntityInDeclaration, 25);
}

test "the parser takes no declaration after a part that it did not read" {
    try expect("<!DOCTYPE a [<!ENTITY % p SYSTEM 's'>%p;<!ENTITY e '1'>]><a>&e;</a>", "doctype=a (a &e a)");
    try expect("<!DOCTYPE a [<!ENTITY e '1'><!ENTITY % p SYSTEM 's'>%p;]><a>&e;</a>", "doctype=a (a \"1\" a)");
}

test "a default names no entity that the parser does not know" {
    const head = "<!DOCTYPE a SYSTEM 's' [";
    try refused(head ++ "<!ATTLIST a b CDATA '&e;'>]><a/>", error.UndeclaredEntity, head.len + 21);
    try expect(head ++ "<!ENTITY e '1'><!ATTLIST a b CDATA '&e;'>]><a/>", "doctype=a system=s (a b=\"1\" a)");
}

test "a standalone document uses no entity that a parameter entity declares" {
    const doctype = "<!DOCTYPE a [<!ENTITY % p '<!ENTITY e \"1\">'>%p;]>";
    try expect(doctype ++ "<a>&e;</a>", "doctype=a (a \"1\" a)");
    const declaration = "<?xml version='1.0' standalone='yes'?>";
    try refused(declaration ++ doctype ++ "<a>&e;</a>", error.UndeclaredEntity, declaration.len + doctype.len + 3);
    const inner = "<!DOCTYPE a [<!ENTITY f '&e;'><!ENTITY % p '<!ENTITY e \"1\">'>%p;]>";
    try refused(declaration ++ inner ++ "<a>&f;</a>", error.UndeclaredEntity, declaration.len + inner.len + 3);
    const twice = "<!DOCTYPE a [<!ENTITY % p '<!ENTITY e \"1\">'>%p;<!ENTITY e '2'>]>";
    try expect(declaration ++ twice ++ "<a>&e;</a>", "xml=1.0,null,true doctype=a (a \"1\" a)");
    // The parameter entity itself may use what it declares (XML §4.1, Entity Declared).
    const own_use = "<!DOCTYPE a [<!ENTITY % p '<!ENTITY e \"1\"><!ATTLIST a b CDATA \"&#38;e;\">'>%p;]>";
    try expect(declaration ++ own_use ++ "<a/>", "xml=1.0,null,true doctype=a (a b=\"1\" a)");
}

test "a program finds the notations and the unparsed entities" {
    var storage: xml.Storage(.{}) = undefined;
    var parser: xml.Parser = .init(storage.memory(), log.options);
    parser.set_input("<!DOCTYPE a [<!NOTATION n PUBLIC 'p'><!ENTITY e SYSTEM 's' NDATA n><!ENTITY f 'x'>]><a/>");
    while (try parser.next()) |_| {}
    try testing.expectEqualStrings("p", parser.notation("n").?.public_id.?);
    try testing.expectEqual(null, parser.notation("m"));
    const entity = parser.unparsed_entity("e").?;
    try testing.expectEqualStrings("s", entity.external_id.system_id.?);
    try testing.expectEqualStrings("n", entity.notation);
    try testing.expectEqual(null, parser.unparsed_entity("f"));
}

test "a program can refuse each document type" {
    const strict: xml.Options = .{ .features = log.options.features, .allow_doctype = false };
    try log.expect_refused_with(strict, "<!DOCTYPE a><a/>", error.DoctypeNotAllowed, 0);
    try log.expect_with(strict, "<a>&lt;</a>", "(a \"<\" a)");
}

test "a parameter entity and another one may have the same name" {
    try expect("<!DOCTYPE a [<!ENTITY % e \"<!ENTITY e 'x'><!ATTLIST a b CDATA '&#38;e;'>\">%e;]><a/>", "doctype=a (a b=\"x\" a)");
}

test "a default that the parser does not take is checked too" {
    const head = "<!DOCTYPE a [<!ENTITY % p SYSTEM 's'>%p;<!ATTLIST a b CDATA '";
    try expect(head ++ "&e;&#65;&lt;'>]><a/>", "doctype=a (a a)");
    try refused(head ++ "x & y'>]><a/>", error.InvalidReference, head.len + 2);
    try refused(head ++ "&e'>]><a/>", error.InvalidReference, head.len);
    try refused(head ++ "&e;&#0;'>]><a/>", error.InvalidCharacterReference, head.len + 3);
    try refused(head ++ "&e;<'>]><a/>", error.LessThanInAttribute, head.len + 3);
}

test "a carriage return that a reference put into an entity is no line end" {
    const document = "<!DOCTYPE a [<!ENTITY e '<?p x&#13;y?>'>]><a>&e;<?p x\ry?></a>";
    try expect(document, "doctype=a (a ?p[x\ry] ?p[x\ny] a)");
}
