//! json: JSON texts (RFC 8259), JSON text sequences (RFC 7464) and JSON Lines, an encoder and a
//! decoder with no heap and no I/O (decision 27, docs/design.md §3).
//!
//! - `Encoder` writes a text from tokens, one call a token or several, placing the separators and
//!   escaping strings (RFC 8259 §7). `TextWriter` is its whole-buffer helper.
//! - `Decoder` reads a text one token a call, and writes each name's and string's octets,
//!   unescaped, and each number's text into the caller's output. `TextReader` is its whole-buffer
//!   helper.
//! - `parse_document` reads a whole text into a `Document`, which a caller searches by name (decision 108).
//! - `Framing` chooses one text, a text of a sequence (RFC 7464) or a line of JSON Lines.
//! - `Whitespace` chooses the shortest text or an indented one (decision 98).
//! - `claims` switches the vector paths of decision 27 for the tests and the benchmark.

pub const constants = @import("constants.zig");
pub const claims = @import("claims.zig");
pub const Claims = claims.Claims;
pub const Framing = @import("framing.zig").Framing;
const format = @import("format.zig");
pub const Decimal = format.Decimal;

/// The text of a number from a value, as the encoder writes it (RFC 8259 §6), for a module that
/// writes the same numbers in another format, as `log` does (decision 91). One copy of the digits
/// serves both.
pub const number_text = struct {
    /// The space of one number's text.
    pub const Buffer = format.Buffer;
    pub const unsigned = format.unsigned;
    pub const signed = format.signed;
    pub const decimal = format.decimal;
};

const codec = @import("codec");
const wide = @import("wide.zig");

const encoder = @import("encoder/encoder.zig");
pub const Encoder = encoder.Encoder;
pub const Token = encoder.Token;
pub const Escapes = encoder.Escapes;
pub const Whitespace = encoder.Whitespace;
pub const Piece = encoder.Piece;
pub const EncodeError = encoder.Error;
pub const TextWriter = @import("encoder/text_writer.zig").TextWriter;

const decoder = @import("decoder/decoder.zig");
pub const Decoder = decoder.Decoder;
pub const Kind = decoder.Kind;
pub const Status = decoder.Status;
pub const Progress = decoder.Progress;
pub const Corrupt = decoder.Corrupt;
pub const Unsupported = decoder.Unsupported;
pub const DecodeError = decoder.Error;
pub const refusal = decoder.refusal;
const text_reader = @import("decoder/text_reader.zig");
pub const TextReader = text_reader.TextReader;
const text_member = @import("decoder/text_member.zig");
pub const Member = text_member.Member;
pub const MemberError = text_member.Error;
pub const find_member = text_member.find_member;
pub const find_first_element = text_member.find_first_element;
const document = @import("decoder/document.zig");
pub const Document = document.Document;
pub const DocumentError = document.Error;
pub const DocumentMemory = document.DocumentMemory;
pub const DocumentStorage = document.DocumentStorage;
pub const Node = document.Node;
pub const Value = document.Value;
pub const Object = document.Object;
pub const ObjectMember = document.ObjectMember;
pub const Members = document.Members;
pub const Array = document.Array;
pub const Elements = document.Elements;
pub const node_count_max = document.node_count_max;
pub const parse_document = document.parse_document;

const value_encoder = @import("value/value_encoder.zig");
pub const ValueEncoder = value_encoder.ValueEncoder;
pub const ValueEncoderOptions = value_encoder.ValueEncoderOptions;
pub const NullMembers = value_encoder.NullMembers;
pub const encode_value = value_encoder.encode_value;
const value_decoder = @import("value/value_decoder.zig");
pub const ValueDecoder = value_decoder.ValueDecoder;
pub const decode_value = value_decoder.decode_value;
pub const DecodedLine = value_decoder.DecodedLine;
pub const decode_line = value_decoder.decode_line;
pub const ValueDecodeError = value_decoder.Error;

test {
    _ = constants;
    _ = claims;
    _ = @import("scan.zig");
    _ = @import("plain_copy.zig");
    _ = @import("string_walk_wide_test.zig");
    _ = @import("string_walk_ascii_test.zig");
    _ = wide;
    _ = @import("number.zig");
    _ = @import("containers.zig");
    _ = @import("format.zig");
    _ = encoder;
    _ = @import("encoder/text_writer.zig");
    _ = decoder;
    _ = text_reader;
    _ = text_member;
    _ = document;
    _ = @import("decoder/document_test.zig");
    _ = @import("decoder/text_reader_items_test.zig");
    _ = @import("round_trip_test.zig");
    _ = @import("value/value_type.zig");
    _ = value_encoder;
    _ = value_decoder;
}
