//! Why a parser refuses a document, and where, and why an encoder refuses a token or a value.

const std = @import("std");
const scan = @import("scan.zig");

/// Why a parser refuses a document. `explain` gives the message of each one.
pub const Error = error{
    /// The document ended before its root element did, or inside a token.
    Truncated,
    /// Bytes that are not UTF-8 (XML §4.3.3).
    InvalidUtf8,
    /// Bytes that are not UTF-16 (XML §4.3.3).
    InvalidUtf16,
    /// The document names an encoding that is not UTF-8 or UTF-16 (XML §4.3.3).
    UnsupportedEncoding,
    /// The document names another encoding than the one that it has (XML §4.3.3).
    EncodingMismatch,
    /// A character that no document may hold (XML §2.2).
    InvalidCharacter,
    /// No name where XML asks for one, or a character that a name may not hold (XML §2.3).
    InvalidName,
    /// An XML declaration that breaks its grammar (XML §2.8).
    InvalidXmlDeclaration,
    /// Text, a second root element, a second or late document type declaration, or another `<!`, outside the root
    /// element (XML §2.8).
    ContentOutsideRoot,
    /// A `<!` in the root element that starts no comment and no CDATA section (XML §3.1).
    InvalidMarkup,
    /// `]]>` in text (XML §2.4).
    MisplacedCdataEnd,
    /// `--` in a comment (XML §2.5).
    InvalidComment,
    /// A processing instruction with the target `xml` (XML §2.6), or an XML declaration that is not at the start.
    ReservedTarget,
    /// A tag that breaks its grammar: a missing space, `=` or quote, or another character (XML §3.1).
    InvalidTag,
    /// An end tag with another name than the element that it must end (XML §3).
    MismatchedEndTag,
    /// Two attributes of one name in a tag (XML §3.1, XML Names §6.3).
    DuplicateAttribute,
    /// A `<` in the value of an attribute (XML §3.1).
    LessThanInAttribute,
    /// A `&`, or a `%` in the document type, with no valid reference after it (XML §4.1).
    InvalidReference,
    /// A reference to a character that no document may hold (XML §4.1).
    InvalidCharacterReference,
    /// An entity that no declaration names (XML §4.1).
    UndeclaredEntity,
    /// An entity that refers to itself (XML §4.1).
    RecursiveEntity,
    /// A reference to an unparsed entity, whose content is not XML (XML §4.1).
    UnparsedEntityReference,
    /// An external entity in the value of an attribute (XML §3.1).
    ExternalEntityInAttribute,
    /// An element, a tag or a reference that starts in one entity and ends in another (XML §4.3.2).
    EntityNotNested,
    /// A document type declaration, or one inside it, that breaks its grammar (XML §2.8, §3.2, §3.3, §4.2).
    InvalidDeclaration,
    /// A parameter entity inside a declaration (XML §2.8).
    ParameterEntityInDeclaration,
    /// A name with a colon that does not separate a prefix from a local name (XML Names §4).
    InvalidQualifiedName,
    /// A prefix that no namespace declaration names (XML Names §5).
    UndeclaredPrefix,
    /// A declaration of a reserved prefix or namespace, a prefix with an empty namespace in XML 1.0, or an element with
    /// the prefix `xmlns` (XML Names §3, §5).
    InvalidNamespace,
    /// The name of a namespace holds an entity that the document may declare in a part that the parser does not
    /// read. The document can be right, but the parser does not know the namespace.
    SkippedEntityInNamespace,
    /// The document has a document type declaration, and `Options.allow_doctype` is false.
    DoctypeNotAllowed,
    /// The entities and the default attributes add more than `Options.entity_bytes_max` bytes to the document.
    EntityLimitExceeded,
    /// More than `constants.entity_depth_max` entities are open.
    EntitiesTooDeep,
    /// A token is longer than `Limits.token_len`.
    TokenTooLong,
    /// The text that the parser rewrites is longer than `Limits.decoded_text_len`.
    DecodedTextTooLong,
    /// The names and the namespaces in use are longer than `Limits.names_len`.
    NamesTooLong,
    /// More than `Limits.depth` elements are open.
    TooDeep,
    /// A tag has more than `Limits.attributes` attributes.
    TooManyAttributes,
    /// More than `Limits.namespaces` namespace declarations are in scope.
    TooManyNamespaces,
    /// The document type passes `Limits.declarations` or `Limits.declarations_len`, or a content model has more than
    /// `constants.content_model_depth_max` parentheses inside each other.
    TooManyDeclarations,
};

/// Why `ValueDecoder` gives no value, when the parser finds no error in the document (decision 110).
pub const ValueError = error{
    /// The root element has another name than the one that the program expects.
    UnexpectedRootElement,
    /// The document leaves out a field that has no default value and is no optional and no list.
    MissingField,
    /// Two elements for a field that takes one: a field that is no list, or the element around the items of a list.
    DuplicateField,
    /// The text is no integer, or no `true`, `false`, `1` or `0`. Or an element holds another one where its field takes
    /// text alone.
    TypeMismatch,
    /// An integer that the type of its field cannot hold.
    NumberOutOfRange,
    /// A text that is the name of no tag of the enum.
    UnknownEnumName,
    /// The text or the child elements of a value may lack a part, because the parser did not read an entity.
    SkippedEntity,
    /// The value needs more memory than the program gave.
    NoSpaceLeft,
};

pub const ValueDecodeError = Error || ValueError;

/// Why an encoder refuses a token (decision 111).
pub const EncodeError = error{
    /// Bytes that are not UTF-8.
    InvalidUtf8,
    /// A character that no document of the encoder's version may hold (XML §2.2).
    InvalidCharacter,
    /// No name where XML asks for one, or a character that a name may not hold (XML §2.3).
    InvalidName,
    /// A name with a colon that does not separate a prefix from a local name (XML Names §4, §7). `ValueEncoder` also
    /// gives it for a root name with a prefix.
    InvalidQualifiedName,
    /// Two attributes of one name in a tag (XML §3.1, XML Names §6.3). When only their prefixes differ, the token after the
    /// tag gives it.
    DuplicateAttribute,
    /// A prefix that no namespace declaration names (XML Names §5). The token after the tag gives it.
    UndeclaredPrefix,
    /// A declaration of a reserved prefix or namespace, a prefix with an empty namespace in XML 1.0, or an element with
    /// the prefix `xmlns` (XML Names §3, §5).
    InvalidNamespace,
    /// `--` in a comment, or `-` at its end (XML §2.5), or a character that a comment cannot hold as itself.
    InvalidComment,
    /// The target `xml` (XML §2.6).
    ReservedTarget,
    /// `?>` in the data of a processing instruction (XML §2.6), white space at its start, or a character that it cannot
    /// hold as itself.
    InvalidProcessingInstruction,
    /// A public identifier with no system one, or a system identifier with both kinds of quotes. Or an identifier has a
    /// character or a space that a parser would not give back (XML §2.3, §4.2.2).
    InvalidDeclaration,
    /// More elements are open than `EncoderLimits.depth`, or a value has more than `constants.value_depth_max` structs
    /// and lists inside each other.
    TooDeep,
    /// A tag has more than `EncoderLimits.attributes` attributes.
    TooManyAttributes,
    /// More than `EncoderLimits.namespaces` namespace declarations are in scope.
    TooManyNamespaces,
    /// The names and the namespaces in use are longer than `EncoderLimits.names_len`.
    NamesTooLong,
};

/// Why `ValueEncoder` refuses a value (decision 111).
pub const ValueEncodeError = EncodeError || error{
    /// A value of an enum that has no name.
    UnknownEnumName,
};

/// The message of an error. It reads well after the position: "line 3, column 9: the tag has two attributes with the
/// same name".
pub fn explain(reason: (ValueDecodeError || ValueEncodeError)) []const u8 {
    return switch (reason) {
        error.Truncated => "the document ends too early",
        error.InvalidUtf8 => "the text is not valid UTF-8",
        error.InvalidUtf16 => "the text is not valid UTF-16",
        error.UnsupportedEncoding => "only UTF-8 and UTF-16 are supported",
        error.EncodingMismatch => "the document is not in the encoding that it declares",
        error.InvalidCharacter => "XML does not allow this character",
        error.InvalidName => "invalid or missing name",
        error.InvalidXmlDeclaration => "invalid XML declaration",
        error.ContentOutsideRoot => "this is not allowed outside the root element",
        error.InvalidMarkup => "invalid markup after '<!'",
        error.MisplacedCdataEnd => "']]>' is not allowed in text",
        error.InvalidComment => "the comment holds '--', ends with '-', or has a character that is not allowed there",
        error.InvalidProcessingInstruction => "the data of a processing instruction holds '?>', starts with white space, or has a character that is not allowed there",
        error.ReservedTarget => "'xml' is a reserved name, and an XML declaration is only allowed at the start of the document",
        error.InvalidTag => "invalid syntax in a tag",
        error.MismatchedEndTag => "the end tag does not match the element's start tag",
        error.DuplicateAttribute => "the tag has two attributes with the same name",
        error.LessThanInAttribute => "'<' is not allowed in the value of an attribute",
        error.InvalidReference => "expected a character or entity reference",
        error.InvalidCharacterReference => "the reference names a character that XML does not allow",
        error.UndeclaredEntity => "the entity is not declared",
        error.RecursiveEntity => "the entity refers to itself",
        error.UnparsedEntityReference => "an unparsed entity is not allowed here",
        error.ExternalEntityInAttribute => "an external entity is not allowed in the value of an attribute",
        error.EntityNotNested => "an element, a tag or a reference must start and end in the same entity",
        error.InvalidDeclaration => "invalid document type declaration",
        error.ParameterEntityInDeclaration => "a parameter entity is not allowed inside a declaration",
        error.InvalidQualifiedName => "the name has a colon in the wrong place",
        error.UndeclaredPrefix => "the namespace prefix is not declared",
        error.InvalidNamespace => "invalid namespace declaration or reserved prefix",
        error.SkippedEntityInNamespace => "the name of a namespace holds an entity that the parser does not know",
        error.DoctypeNotAllowed => "a document type declaration is not allowed",
        error.EntityLimitExceeded => "the entities and default attributes add too much text",
        error.EntitiesTooDeep => "too many entities are nested",
        error.TokenTooLong => "the tag, comment, processing instruction or declaration is too long",
        error.DecodedTextTooLong => "the attribute values, comment, processing instruction or document type identifiers are too long",
        error.NamesTooLong => "the names and namespaces in use are too long",
        error.TooDeep => "too many elements are nested",
        error.TooManyAttributes => "the tag has too many attributes",
        error.TooManyNamespaces => "too many namespaces are declared",
        error.TooManyDeclarations => "the declarations of the document type are too many, too large or too deeply nested",
        error.UnexpectedRootElement => "the root element has an unexpected name",
        error.MissingField => "a required element or attribute is missing",
        error.DuplicateField => "the element is repeated",
        error.TypeMismatch => "the value has the wrong type",
        error.NumberOutOfRange => "the number is out of range",
        error.UnknownEnumName => "the value is not one of those allowed",
        error.SkippedEntity => "the value holds an entity that the parser did not read",
        error.NoSpaceLeft => "the memory for the result is too small",
    };
}

/// A place in a document. The line and the column are counted from 1, and a column counts bytes of UTF-8. A line
/// ends at a line feed, so a carriage return alone starts no new line. In XML 1.1, the line ends U+0085 and U+2028
/// count as one byte.
pub const Position = struct {
    /// The bytes before the place, once the document is in UTF-8 and without a byte order mark.
    offset: u64 = 0,
    line: u64 = 1,
    column: u64 = 1,

    /// The place after `bytes`, which start at `self`.
    pub fn after(self: Position, bytes: []const u8) Position {
        const line_feeds = scan.line_feeds(bytes);
        return .{
            .offset = self.offset + bytes.len,
            .line = self.line + line_feeds.count,
            .column = if (line_feeds.count > 0) 1 + bytes.len - line_feeds.last_end else self.column + bytes.len,
        };
    }
};

const testing = std.testing;

test "a position counts lines and columns from 1, in one step or in several" {
    const source = "a\nbc\n";
    const expected = [_]Position{
        .{ .offset = 0, .line = 1, .column = 1 }, .{ .offset = 1, .line = 1, .column = 2 }, .{ .offset = 2, .line = 2, .column = 1 },
        .{ .offset = 3, .line = 2, .column = 2 }, .{ .offset = 4, .line = 2, .column = 3 }, .{ .offset = 5, .line = 3, .column = 1 },
    };
    const start: Position = .{};
    for (expected, 0..) |position, at| {
        try testing.expectEqual(position, start.after(source[0..at]));
        for (0..at) |cut| try testing.expectEqual(position, start.after(source[0..cut]).after(source[cut..at]));
    }
}

test "each error has a message of its own" {
    const errors = @typeInfo(ValueDecodeError || ValueEncodeError).error_set.?;
    @setEvalBranchQuota(100_000);
    inline for (errors, 0..) |one, index| {
        const message = explain(@errorCast(@field(anyerror, one.name)));
        try testing.expect(message.len > 0);
        inline for (errors[0..index]) |other| {
            try testing.expect(!std.mem.eql(u8, message, explain(@errorCast(@field(anyerror, other.name)))));
        }
    }
}
