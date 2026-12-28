//! How the encoder and the decoder delimit texts: one JSON text (RFC 8259 §2), a JSON text sequence
//! (RFC 7464), or a line of JSON Lines (jsonlines.org); and how a caller says where the bytes of a
//! token or of a text end.

const std = @import("std");
const constants = @import("constants.zig");
const scan = @import("scan.zig");

/// Whether a call's input holds the last of its octets: the encoder's name, string, hex string or
/// number, or the decoder's text. A text says where it ends only when its value is an object, an
/// array or a string, so the decoder learns the rest from the caller (decision 27).
pub const Piece = enum {
    /// More octets follow in a later call.
    more,
    /// The call's input holds the last of them.
    last,
};

/// How a text is delimited.
pub const Framing = enum {
    /// One JSON text, `ws value ws` (RFC 8259 §2). The decoder learns where it ends from the
    /// caller, since a number or trailing whitespace can go on in the next call.
    text,
    /// One text of a JSON text sequence (RFC 7464): the encoder writes RS, the text and LF
    /// (§2.2), and the decoder reads one or more RS, then the octets up to the next RS as a text
    /// (§2.1).
    sequence,
    /// One line of JSON Lines (jsonlines.org): the encoder writes the text and LF, and the decoder
    /// reads the bytes up to the next LF as a text, and takes the LF. A line with no LF is not
    /// complete, even where its value is whole. An indented text has more than one line, so
    /// `Encoder.init` asserts that the whitespace is `.minified`.
    lines,
};

/// Whether the decoder reads `byte` as the end of a text wherever it stands: a sequence's record
/// separator (RFC 7464 §2.1), or a line's line feed. A string must escape both (RFC 8259 §7).
pub inline fn is_text_end(framing: Framing, byte: u8) bool {
    return switch (framing) {
        .text => false,
        .sequence => byte == constants.record_separator,
        .lines => byte == constants.line_feed,
    };
}

/// The number of bytes before the first line feed, or `bytes.len` when there is none.
pub fn line_len(bytes: []const u8) usize {
    return std.mem.findScalar(u8, bytes, constants.line_feed) orelse bytes.len;
}

/// The run of whitespace that starts `bytes` (RFC 8259 §2), up to the line feed that ends a line.
pub fn line_whitespace_len(bytes: []const u8) usize {
    for (bytes, 0..) |byte, index| {
        if (byte == constants.line_feed or !scan.is_whitespace(byte)) return index;
    }
    return bytes.len;
}
