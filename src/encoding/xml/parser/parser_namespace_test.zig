//! Namespaces in XML.

const testing = @import("std").testing;
const log = @import("../event_log_test.zig");
const xml = @import("../xml.zig");
const expect = log.expect;
const refused = log.expect_refused;

const no_namespaces: @TypeOf(log.options) = .{ .features = log.options.features, .namespaces = false };

test "names take the namespace of their prefix, or the default one" {
    try expect("<a xmlns='u'><b c='1'/></a>", "({u}a {http://www.w3.org/2000/xmlns/}xmlns=\"u\" ({u}b c=\"1\" {u}b) {u}a)");
    try expect("<p:a xmlns:p='u' p:b='1' c='2'/>", "({u}p:a {http://www.w3.org/2000/xmlns/}xmlns:p=\"u\" {u}p:b=\"1\" c=\"2\" {u}p:a)");
    try expect("<a xml:lang='en'/>", "(a {http://www.w3.org/XML/1998/namespace}xml:lang=\"en\" a)");
}

test "a declaration holds inside its element alone" {
    const head = "<r xmlns='1'>";
    const start = "({1}r {http://www.w3.org/2000/xmlns/}xmlns=\"1\" ";
    try expect(head ++ "<a xmlns='2'/><b/></r>", start ++ "({2}a {http://www.w3.org/2000/xmlns/}xmlns=\"2\" {2}a) ({1}b {1}b) {1}r)");
    try expect(head ++ "<a xmlns=''><b/></a></r>", start ++ "(a {http://www.w3.org/2000/xmlns/}xmlns=\"\" (b b) a) {1}r)");
    try refused("<r><a xmlns:p='1'/><p:b/></r>", error.UndeclaredPrefix, 19);
}

test "names with a colon in the wrong place" {
    try refused("<:a/>", error.InvalidQualifiedName, 1);
    try refused("<a:/>", error.InvalidQualifiedName, 2);
    try refused("<a:b:c/>", error.InvalidQualifiedName, 2);
    try refused("<a:1/>", error.InvalidQualifiedName, 2);
    try refused("<a b:='1'/>", error.InvalidQualifiedName, 4);
    try refused("<a><?p:q?></a>", error.InvalidQualifiedName, 6);
    try refused("<a>&p:q;</a>", error.InvalidQualifiedName, 5);
}

test "prefixes and namespaces that a document may not declare" {
    try refused("<p:a/>", error.UndeclaredPrefix, 0);
    try refused("<a p:b='1'/>", error.UndeclaredPrefix, 0);
    try refused("<xmlns:a/>", error.InvalidNamespace, 0);
    try refused("<a xmlns:p=''/>", error.InvalidNamespace, 0);
    try refused("<a xmlns:xmlns='u'/>", error.InvalidNamespace, 0);
    try refused("<a xmlns:xml='u'/>", error.InvalidNamespace, 0);
    try refused("<a xmlns:p='http://www.w3.org/XML/1998/namespace'/>", error.InvalidNamespace, 0);
    try refused("<a xmlns='http://www.w3.org/2000/xmlns/'/>", error.InvalidNamespace, 0);
    try expect("<a xmlns:xml='http://www.w3.org/XML/1998/namespace'/>", "(a {http://www.w3.org/2000/xmlns/}xmlns:xml=\"http://www.w3.org/XML/1998/namespace\" a)");
}

test "two attributes of one name in one namespace" {
    try refused("<a xmlns:p='u' xmlns:q='u' p:b='1' q:b='2'/>", error.DuplicateAttribute, 0);
    try expect("<a xmlns:p='u' xmlns='u' p:b='1' b='2'/>", "({u}a {http://www.w3.org/2000/xmlns/}xmlns:p=\"u\" {http://www.w3.org/2000/xmlns/}xmlns=\"u\" {u}p:b=\"1\" b=\"2\" {u}a)");
}

test "with the option off, a colon is a letter" {
    try log.expect_with(no_namespaces, "<:a b:='1' p:q:r='2' xmlns='u'><?p:q?></:a>", "(:a b:=\"1\" p:q:r=\"2\" xmlns=\"u\" ?p:q[] :a)");
    try log.expect_refused_with(no_namespaces, "<a p:b='1' p:b='2'/>", error.DuplicateAttribute, 11);
}

test "XML 1.1 takes a prefix away" {
    const declared = "<?xml version='1.1'?><p:a xmlns:p='u'><b xmlns:p=''>";
    try expect(declared ++ "</b></p:a>", "xml=1.1,null,null ({u}p:a {http://www.w3.org/2000/xmlns/}xmlns:p=\"u\" (b {http://www.w3.org/2000/xmlns/}xmlns:p=\"\" b) {u}p:a)");
    try refused(declared ++ "<p:c/></b></p:a>", error.UndeclaredPrefix, declared.len);
}

test "a name has no prefix when the parser reads no namespaces" {
    var storage: xml.Storage(.{}) = undefined;
    var parser: xml.Parser = .init(storage.memory(), no_namespaces);
    parser.set_input("<p:a/>");
    const start = (try parser.next()).?.start_element;
    try testing.expectEqualStrings("", start.name.prefix());
    try testing.expectEqualStrings("p:a", start.name.local());
}

test "a namespace with an entity that the parser does not know" {
    const head = "<!DOCTYPE a SYSTEM 's'>";
    try refused(head ++ "<p:a xmlns:p='&n;'/>", error.SkippedEntityInNamespace, head.len);
    try refused(head ++ "<a xmlns:p='u&x;' xmlns:q='u&y;' p:b='1' q:b='2'/>", error.SkippedEntityInNamespace, head.len);
    try log.expect_with(no_namespaces, head ++ "<a xmlns='&n;'/>", "doctype=a system=s (a xmlns=\"\" a)");
}
