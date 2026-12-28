//! How the encoder and the decoder delimit texts: one JSON text (RFC 8259 §2), a JSON text sequence
//! (RFC 7464), or a line of JSON Lines (jsonlines.org); and how a caller says where the octets of a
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
    /// reads the octets up to the next LF as a text, and takes the LF. A line with no LF is not
    /// complete, even where its value is whole. An indented text has more than one line, so
    /// `Encoder.init` asserts that the whitespace is `.minified`.
    lines,
};

/// Whether the decoder reads `octet` as the end of a text wherever it stands: a sequence's record
/// separator (RFC 7464 §2.1), or a line's line feed. A string must escape both (RFC 8259 §7).
pub inline fn is_text_end(framing: Framing, octet: u8) bool {
    return switch (framing) {
        .text => false,
        .sequence => octet == constants.record_separator,
        .lines => octet == constants.line_feed,
    };
}

/// The number of octets before the first line feed, or `octets.len` when there is none.
pub fn line_len(octets: []const u8) usize {
    return std.mem.findScalar(u8, octets, constants.line_feed) orelse octets.len;
}

/// The run of whitespace that starts `octets` (RFC 8259 §2), up to the line feed that ends a line.
pub fn line_whitespace_len(octets: []const u8) usize {
    for (octets, 0..) |octet, index| {
        if (octet == constants.line_feed or !scan.is_whitespace(octet)) return index;
    }
    return octets.len;
}
