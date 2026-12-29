//! xml: XML 1.0 and 1.1 documents as a sequence of events, with no heap and no I/O (decision 109).
//!
//! - `Parser` reads a document, whole or in pieces, with memory that the caller owns. `Storage` is that
//!   memory for the limits of `Limits`.
//! - `Event` is a part of the document: a tag with its attributes, some text, a comment and so on.
//! - `ValueDecoder` reads a document or an element into a Zig struct (decision 110).
//! - `Parser.position` gives the line and the column of an event or of a refusal, and `explain` its message.

pub const constants = @import("constants.zig");

const memory = @import("memory.zig");
pub const Limits = memory.Limits;
pub const Memory = memory.Memory;
pub const Storage = memory.Storage;

const event = @import("event.zig");
pub const Attribute = event.Attribute;
pub const Doctype = event.Doctype;
pub const Event = event.Event;
pub const ExternalId = event.ExternalId;
pub const ProcessingInstruction = event.ProcessingInstruction;
pub const Name = event.Name;
pub const StartElement = event.StartElement;
pub const UnparsedEntity = event.UnparsedEntity;
pub const SkippedEntity = event.SkippedEntity;
pub const XmlDeclaration = event.XmlDeclaration;

const refusal = @import("refusal.zig");
pub const Error = refusal.Error;
pub const Position = refusal.Position;
pub const explain = refusal.explain;

const parser = @import("parser/parser.zig");
pub const Options = parser.Options;
pub const Parser = parser.Parser;

const value_type = @import("value/value_type.zig");
pub const FieldKind = value_type.FieldKind;
pub const FieldOptions = value_type.FieldOptions;
pub const Fields = value_type.Fields;
pub const NameStyle = value_type.NameStyle;
const value_decoder = @import("value/value_decoder.zig");
pub const ValueDecodeError = value_decoder.Error;
pub const ValueDecoder = value_decoder.ValueDecoder;
pub const decode_value = value_decoder.decode_value;

test {
    @import("std").testing.refAllDecls(@This());
    _ = constants;
    _ = @import("scan.zig");
    _ = @import("characters.zig");
    _ = @import("utf16.zig");
    _ = @import("line_ends.zig");
    _ = @import("input.zig");
    _ = @import("pending.zig");
    _ = @import("declaration.zig");
    _ = event;
    _ = refusal;
    _ = @import("parser/parser_value.zig");
    _ = @import("parser_test.zig");
    _ = value_type;
    _ = value_decoder;
    _ = @import("properties_test.zig");
    _ = @import("parser/parser_content_test.zig");
    _ = @import("parser/parser_namespace_test.zig");
    _ = @import("parser/parser_doctype_test.zig");
    _ = @import("parser/parser_limits_test.zig");
    _ = @import("parser/parser_encoding_test.zig");
}
