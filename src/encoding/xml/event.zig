//! What a parser gives for each part of a document.
//!
//! The bytes of an event lie in the document or in the parser's memory. They stay until the next call of
//! `Parser.next` or `Parser.feed`.

const std = @import("std");

/// A part of a document.
pub const Event = union(enum) {
    /// `<?xml ...?>` at the start of the document.
    xml_declaration: XmlDeclaration,
    /// The start of a document type declaration. The comments and the instructions inside it follow.
    doctype: Doctype,
    /// The start of an element. Its `end_element` always follows, also after `<a/>`.
    start_element: StartElement,
    /// The end of the innermost element that is open.
    end_element: *const Name,
    /// Some text of the innermost element that is open, with each reference replaced. The text between two
    /// tags can come as several events, and none is empty.
    text: []const u8,
    /// The text between `<!--` and `-->`.
    comment: []const u8,
    /// A processing instruction (XML §2.6).
    processing_instruction: ProcessingInstruction,
    /// An entity in the text that the parser did not read. It is an external entity, or the document type may declare
    /// it in a part that the parser did not read.
    skipped_entity: SkippedEntity,
    /// The parser needs the next piece of the document. Call `Parser.feed`, or `Parser.end_input` after the
    /// last piece. It never comes for a document that `Parser.set_input` took whole.
    needs_input,
};

/// The name of an element or of an attribute (XML Names §4).
pub const Name = struct {
    /// The name as it stands in the document, with its prefix.
    qualified: []const u8,
    /// Where the local name starts in `qualified`: after the prefix and its colon.
    local_start: usize = 0,
    /// The name of the namespace, or no bytes when the name is in none. It is always empty when
    /// `Options.namespaces` is false.
    namespace: []const u8 = "",

    /// The name after its prefix and its colon.
    pub fn local(self: Name) []const u8 {
        return self.qualified[self.local_start..];
    }

    /// The prefix without its colon, or no bytes.
    pub fn prefix(self: Name) []const u8 {
        return self.qualified[0..self.local_start -| 1];
    }

    /// Whether the name is `local_name` in the namespace `namespace`.
    pub fn is(self: Name, namespace: []const u8, local_name: []const u8) bool {
        return std.mem.eql(u8, self.local(), local_name) and std.mem.eql(u8, self.namespace, namespace);
    }
};

/// An attribute of a start tag (XML §3.1).
pub const Attribute = struct {
    name: Name,
    /// The value with each reference replaced, and normalized as XML §3.3.3 says.
    value: []const u8,
    /// Whether the value names an entity that only a part of the document type which the parser did not read may
    /// declare. `value` then leaves the entity out.
    has_skipped_entity: bool = false,
};

/// The name and the attributes of an element (XML §3.1).
pub const StartElement = struct {
    name: *const Name,
    /// The attributes in the order of the document, and after them those that the document type gives. The
    /// namespace declarations are among them, in the namespace `constants.xmlns_namespace`.
    attributes: []const Attribute,

    /// The value of the attribute `local_name` in the namespace `namespace`, or null. An attribute with no
    /// prefix is in no namespace, whatever its element is in (XML Names §6.2).
    pub fn attribute(self: StartElement, namespace: []const u8, local_name: []const u8) ?[]const u8 {
        for (self.attributes) |one| {
            if (one.name.is(namespace, local_name)) return one.value;
        }
        return null;
    }
};

/// The fields of the XML declaration (XML §2.8). Null means that the declaration does not have the field.
pub const XmlDeclaration = struct {
    /// `1.` and digits. The parser reads each version except 1.1 by the rules of XML 1.0.
    version: []const u8,
    encoding: ?[]const u8 = null,
    standalone: ?bool = null,
};

/// The two identifiers of something outside the document (XML §4.2.2).
pub const ExternalId = struct {
    /// With its spaces normalized, as XML §4.2.2 says.
    public_id: ?[]const u8 = null,
    system_id: ?[]const u8 = null,
};

/// An entity whose content is not XML, such as an image (XML §4.2.2).
pub const UnparsedEntity = struct {
    external_id: ExternalId,
    notation: []const u8,
};

/// The start of a document type declaration (XML §2.8).
pub const Doctype = struct {
    /// The name that the root element should have.
    name: []const u8,
    external_id: ExternalId,
};

/// An instruction for a program (XML §2.6).
pub const ProcessingInstruction = struct {
    target: []const u8,
    /// The text after the target and the spaces that follow it.
    data: []const u8,
};

/// An entity that the parser did not read (XML §4.4.3).
pub const SkippedEntity = struct {
    name: []const u8,
    /// Both null when the parser did not read a declaration of the entity.
    external_id: ExternalId,
};

const testing = std.testing;

test "a name parts its prefix from its local name" {
    const plain: Name = .{ .qualified = "item" };
    try testing.expectEqualStrings("", plain.prefix());
    try testing.expectEqualStrings("item", plain.local());
    const prefixed: Name = .{ .qualified = "s3:Key", .local_start = 3, .namespace = "urn:s3" };
    try testing.expectEqualStrings("s3", prefixed.prefix());
    try testing.expectEqualStrings("Key", prefixed.local());
    try testing.expect(prefixed.is("urn:s3", "Key"));
    try testing.expect(!prefixed.is("", "Key"));
    try testing.expect(!prefixed.is("urn:s3", "s3:Key"));
}

test "an attribute is found by its namespace and its local name" {
    const tag: StartElement = .{ .name = &.{ .qualified = "a" }, .attributes = &.{
        .{ .name = .{ .qualified = "x:id", .local_start = 2, .namespace = "urn:x" }, .value = "1" },
        .{ .name = .{ .qualified = "id" }, .value = "2" },
    } };
    try testing.expectEqualStrings("2", tag.attribute("", "id").?);
    try testing.expectEqualStrings("1", tag.attribute("urn:x", "id").?);
    try testing.expectEqual(null, tag.attribute("urn:x", "x"));
}
