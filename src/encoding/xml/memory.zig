//! The memory that a parser works in. The caller owns it.

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");
const Cursor = @import("cursor.zig").Cursor;
const declaration = @import("declaration.zig");
const event = @import("event.zig");

/// How much a document may ask of a parser. A document that passes a limit gives the error that names it.
pub const Limits = struct {
    /// The bytes of a tag, a comment, a processing instruction or a declaration that always fit. The limit applies
    /// to a document that the parser copies: one in pieces, in UTF-16 or of XML 1.1. A document of XML 1.0 in UTF-8
    /// that `Parser.set_input` takes whole has no such limit. A program that reads only such documents may set 0 here.
    /// Text has no limit: it comes in as many events as it needs.
    token_len: usize = constants.token_len_default,
    /// The elements that may be open at once.
    depth: usize = constants.depth_default,
    /// The attributes of one tag. In a tag with many attributes, the check for duplicates compares each pair. So the
    /// time for a tag can grow with the square of this number.
    attributes: usize = constants.attributes_default,
    /// The namespace declarations that may be in scope at once.
    namespaces: usize = constants.namespaces_default,
    /// The bytes of the namespaces in scope. For a document that the parser copies, those of the prefixes and
    /// of the names of the open elements count too.
    names_len: usize = constants.names_len_default,
    /// The bytes that the parser may write for one tag, comment, processing instruction or `<!DOCTYPE`. It writes a
    /// value that holds a reference, a tab or a line break, and one whose declared type is not CDATA. It writes a
    /// comment, a processing instruction or a system identifier that holds a carriage return, and the public
    /// identifier of a `<!DOCTYPE`.
    decoded_text_len: usize = constants.decoded_text_len_default,
    /// The declarations of a document type, each attribute one, and the bytes of their names and values. The
    /// parser also needs space for a declaration that it does not take, while it reads that one. Both may be 0 for
    /// a program that refuses document types.
    declarations: usize = constants.declarations_default,
    declarations_len: usize = constants.declarations_len_default,
};

/// An element that is open. Only the parser and the encoder read its fields.
pub const Element = struct {
    name: event.Name,
    /// The namespaces and the bytes of names in use before the element.
    namespace_count: usize,
    names_len: usize,
};

/// An entity whose text the parser reads. Only the parser reads its fields.
pub const OpenEntity = struct {
    /// `.entity` or `.parameter_entity`. The two kinds have separate names (XML §4).
    kind: declaration.Kind,
    name: []const u8,
    /// Where to go on after it.
    return_cursor: Cursor,
    /// The elements that were open before it.
    depth: usize,
};

/// A namespace declaration in scope. Only the parser and the encoder read its fields.
pub const Namespace = struct {
    /// No bytes for the default namespace.
    prefix: []const u8,
    name: []const u8,
};

/// The parts of `Limits`, as slices. They must not move while the parser is in use.
pub const Memory = struct {
    /// The pieces of the document: twice as long as `Limits.token_len`, or empty.
    input: []u8,
    elements: []Element,
    attributes: []event.Attribute,
    namespaces: []Namespace,
    names: []u8,
    decoded_text: []u8,
    /// `constants.entity_depth_max` of them.
    open_entities: []OpenEntity,
    declarations: []declaration.Declaration,
    declarations_text: []u8,
};

/// Memory for the limits `limits`.
pub fn Storage(comptime limits: Limits) type {
    const input_len = limits.token_len * constants.input_len_per_token_byte;
    comptime assert(input_len == 0 or input_len >= constants.input_len_min);
    comptime assert(limits.depth > 0);
    return struct {
        input: [input_len]u8,
        elements: [limits.depth]Element,
        attributes: [limits.attributes]event.Attribute,
        namespaces: [limits.namespaces]Namespace,
        names: [limits.names_len]u8,
        decoded_text: [limits.decoded_text_len]u8,
        open_entities: [constants.entity_depth_max]OpenEntity,
        declarations: [limits.declarations]declaration.Declaration,
        declarations_text: [limits.declarations_len]u8,

        /// The memory as slices. The storage must not move while a parser uses it.
        pub fn memory(self: *@This()) Memory {
            return .{
                .input = &self.input,
                .elements = &self.elements,
                .attributes = &self.attributes,
                .namespaces = &self.namespaces,
                .names = &self.names,
                .decoded_text = &self.decoded_text,
                .open_entities = &self.open_entities,
                .declarations = &self.declarations,
                .declarations_text = &self.declarations_text,
            };
        }
    };
}
