//! The insignificant whitespace of RFC 8259 §2 that the encoder writes when a caller asks for an
//! indented text (decision 98). The encoder places the value separators, so it places the line
//! feed after each one too: no caller could write it between a separator and the next token.
//!
//! An indented text puts each member of an object and each element of an array on a line of its
//! own, with `constants.indent_2_len` spaces for each object or array open there. The end of an
//! object or an array goes on a line of its own, at the level of its beginning. An object or an
//! array with nothing in it stays `{}` or `[]`, and no line feed follows the text.
//!
//! A line's spaces can pass the space of `Encoder.pending`, so the encoder counts them in
//! `indent_len` and writes what each call's output takes.

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const constants = @import("../constants.zig");
const encoder_file = @import("encoder.zig");
const Encoder = encoder_file.Encoder;
const Kind = encoder_file.Kind;

/// The insignificant whitespace the encoder writes between tokens (RFC 8259 §2).
pub const Whitespace = enum(u8) {
    /// None: the shortest text.
    minified,
    /// A line for each member and each element, two spaces for each level, and a space after
    /// each name separator: the bytes that Zig's `std.json` writes for `.indent_2`. Each token
    /// then takes the checked path, which writes this whitespace alone.
    indent_2,
};

/// The spaces one copy takes from.
const spaces: [constants.indent_piece_len]u8 = @splat(constants.space);

/// The bytes that end a name: its quotation mark and the name separator, and the space an
/// indented text puts after it.
pub fn name_end(whitespace: Whitespace) []const u8 {
    return switch (whitespace) {
        .minified => &.{ constants.quotation_mark, constants.name_separator },
        .indent_2 => &.{ constants.quotation_mark, constants.name_separator, constants.space },
    };
}

/// Starts the line of a token of `kind`, before the grammar moves past the token: appends the line
/// feed and counts the line's spaces. Returns false, with nothing appended, where the token stays on
/// the line of the token before it.
pub fn begin_line(encoder: *Encoder, kind: Kind) bool {
    assert(encoder.whitespace != .minified);
    assert(encoder.indent_len == 0);
    const ends = kind == .end_object or kind == .end_array;
    const levels: u16 = switch (encoder.position) {
        // The text's value starts the text, and a member's value follows its name.
        .text_start, .member_value => return false,
        // An object or an array with nothing in it ends where it began.
        .object_first, .array_first => if (ends) return false else encoder.depth,
        // The end of an object or an array goes at the level of its beginning.
        .object_next, .array_next => if (ends) encoder.depth - 1 else encoder.depth,
        .text_end => unreachable,
    };
    encoder_file.append_pending(encoder, &.{constants.line_feed});
    encoder.indent_len = levels * constants.indent_2_len;
    assert(encoder.indent_len <= constants.indent_len_max);
    return true;
}

/// Writes what `output` takes of the bytes that start a line: the pending value separator and line
/// feed, then the spaces. Returns whether all of them are written.
pub noinline fn write_indent(encoder: *Encoder, writer: *codec.Writer) bool {
    assert(encoder.whitespace != .minified);
    if (!encoder_file.write_pending(encoder, writer)) return false;
    for (0..constants.indent_pieces_max) |_| {
        if (encoder.indent_len == 0) break;
        const piece = spaces[0..@min(encoder.indent_len, spaces.len)];
        const written = writer.write_partial_short(piece);
        encoder.indent_len -= @intCast(written);
        if (written < piece.len) return false;
    }
    assert(encoder.indent_len == 0);
    return true;
}

test {
    _ = @import("encoder_whitespace_test.zig");
}
