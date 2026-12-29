//! xml: reads and writes XML 1.0 and 1.1 documents, with no heap and no I/O (decisions 109 and 111).
//!
//! - `Parser` reads a document, whole or in pieces, with memory that the caller owns. `Storage` is that
//!   memory for the limits of `Limits`.
//! - `Event` is a part of the document: a tag with its attributes, some text, a comment and so on.
//! - `ValueDecoder` reads a document or an element into a Zig struct (decision 110).
//! - `Encoder` writes a document, one `Token` after another, and `DocumentWriter` writes a whole one into a buffer
//!   (decision 111). `EncoderStorage` is the memory of both.
//! - `ValueEncoder` writes a Zig struct as a document.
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

const encoder_memory = @import("encoder/encoder_memory.zig");
pub const EncoderLimits = encoder_memory.EncoderLimits;
pub const EncoderMemory = encoder_memory.EncoderMemory;
pub const EncoderStorage = encoder_memory.EncoderStorage;
const encoder = @import("encoder/encoder.zig");
pub const EncodeError = encoder.Error;
pub const EncodeProgress = encoder.Progress;
pub const Encoder = encoder.Encoder;
pub const EncoderOptions = encoder.EncoderOptions;
pub const Token = encoder.Token;
pub const DocumentWriter = @import("encoder/document_writer.zig").DocumentWriter;
pub const Version = @import("characters.zig").Version;

const value_type = @import("value/value_type.zig");
pub const FieldKind = value_type.FieldKind;
pub const FieldOptions = value_type.FieldOptions;
pub const Fields = value_type.Fields;
pub const NameStyle = value_type.NameStyle;
const value_decoder = @import("value/value_decoder.zig");
pub const ValueDecodeError = value_decoder.Error;
pub const ValueDecoder = value_decoder.ValueDecoder;
pub const decode_value = value_decoder.decode_value;

const value_encoder = @import("value/value_encoder.zig");
pub const ValueEncodeError = value_encoder.Error;
pub const ValueEncoder = value_encoder.ValueEncoder;
pub const ValueEncoderOptions = value_encoder.ValueEncoderOptions;
pub const encode_value = value_encoder.encode_value;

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
    _ = @import("encoder/escape.zig");
    _ = @import("encoder/encoder_test.zig");
    _ = @import("encoder/encoder_fuzz_test.zig");
    _ = @import("value/value_encoder_test.zig");
    _ = value_type;
    _ = value_decoder;
    _ = @import("properties_test.zig");
    _ = @import("parser/parser_content_test.zig");
    _ = @import("parser/parser_namespace_test.zig");
    _ = @import("parser/parser_doctype_test.zig");
    _ = @import("parser/parser_limits_test.zig");
    _ = @import("parser/parser_encoding_test.zig");
}
