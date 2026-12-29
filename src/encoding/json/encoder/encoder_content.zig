//! The content of the tokens whose octets come in a call's input: a name's or a string's
//! characters, escaped as RFC 8259 §7 requires and checked as UTF-8 (RFC 8259 §8.1), a hex
//! string's digits, and a number's text, checked against RFC 8259 §6.
//!
//! Each loop takes at least one octet of input, or returns, on every pass, so a call's work is
//! bounded by the octets it consumes and writes (invariant 17).

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const utf8 = @import("utf8");
const constants = @import("../constants.zig");
const scan = @import("../scan.zig");
const wide = @import("../wide.zig");
const Claims = @import("../claims.zig").Claims;
const encoder_file = @import("encoder.zig");
const Encoder = encoder_file.Encoder;
const Error = encoder_file.Error;
const Piece = encoder_file.Piece;
const Escapes = encoder_file.Escapes;

/// Writes the content of the token in progress from `reader` into `writer`. Returns the call's
/// status when the content goes on in a later call, and null when it is whole.
pub fn write(comptime claims: Claims, encoder: *Encoder, piece: Piece, reader: *codec.Reader, writer: *codec.Writer) Error!?codec.Status {
    return switch (encoder.kind) {
        .name, .string => string(claims, encoder, piece, reader, writer),
        .hex => hex(claims, encoder, piece, reader, writer),
        .number => number(encoder, piece, reader, writer),
        else => unreachable,
    };
}

fn string(comptime claims: Claims, encoder: *Encoder, piece: Piece, reader: *codec.Reader, writer: *codec.Writer) Error!?codec.Status {
    for (0..reader.remaining_len() + 1) |_| {
        if (!encoder_file.write_pending(encoder, writer)) return .needs_space;
        if (reader.remaining_len() == 0) return end_of_string(encoder, piece);
        if (claims.encoder_string_vectors and encoder.utf8.between_characters()) {
            copy_run(encoder.level.with(claims), encoder.escapes, reader, writer);
            if (reader.remaining_len() == 0) continue;
        }
        if (!try string_octet(claims, encoder, reader, writer)) return .needs_space;
    }
    // Each pass that does not return takes at least one octet.
    unreachable;
}

/// Copies the run of plain ASCII octets, as far as the output has space (claim J1), `level`'s vector
/// at a time (claim J7). With `Escapes` other than `.required`, a DEL ends the run: `accept_octet`
/// takes it.
fn copy_run(level: wide.Level, escapes: Escapes, reader: *codec.Reader, writer: *codec.Writer) void {
    if (escapes != .required) return copy_run_before_delete(level, reader, writer);
    const window = reader.take_partial(writer.space_len());
    reader.unread(window.len);
    copy_octets(wide.plain_len(level, window), reader, writer);
}

/// Copies the run of plain ASCII bytes that comes before the first DEL. `level`'s scan does not
/// stop at a DEL, so each scan takes at most `delete_scan_len` bytes. A scan of the whole run after
/// each DEL would take quadratic time in a string of DELs.
fn copy_run_before_delete(level: wide.Level, reader: *codec.Reader, writer: *codec.Writer) void {
    for (0..reader.remaining_len() / constants.delete_scan_len + 1) |_| {
        const window = reader.take_partial(@min(constants.delete_scan_len, writer.space_len()));
        reader.unread(window.len);
        assert(window.len <= constants.delete_scan_len);
        const plain = reader.take(wide.plain_len(level, window)) catch unreachable;
        reader.unread(plain.len);
        const run_len = std.mem.indexOfScalar(u8, plain, constants.delete) orelse plain.len;
        copy_octets(run_len, reader, writer);
        if (run_len < constants.delete_scan_len) return;
    }
    // Each pass that does not return takes a whole window.
    unreachable;
}

fn copy_octets(len: usize, reader: *codec.Reader, writer: *codec.Writer) void {
    const run = reader.take(len) catch unreachable;
    writer.write_all_short(run) catch unreachable;
}

/// Takes the next octet of a string: escapes it, or checks it as UTF-8 and copies it. Returns false
/// when the output has no space for it, and then leaves it unread.
fn string_octet(comptime claims: Claims, encoder: *Encoder, reader: *codec.Reader, writer: *codec.Writer) Error!bool {
    const octet = reader.take_octet() catch unreachable;
    const between_characters = encoder.utf8.between_characters();
    if (between_characters and octet < constants.non_ascii_min and !scan.is_plain_ascii(octet)) {
        append_escape(encoder, octet);
        return true;
    }
    if (encoder.escapes != .required) return accept_octet(encoder, octet);
    if (writer.space_len() == 0) {
        reader.unread(1);
        return false;
    }
    // Claim J5 starts past the escapes, so a string of ASCII runs what it runs with J5 off.
    if (claims.encoder_string_vectors and claims.utf8_vectors and between_characters and octet >= constants.non_ascii_min) {
        reader.unread(1);
        if (@call(.never_inline, copy_characters, .{ reader, writer }) > 0) return true;
        _ = reader.take_octet() catch unreachable;
    }
    // RFC 8259 §8.1 and RFC 3629 §4: a string's octets are UTF-8.
    if (!encoder.utf8.accept(octet)) return error.InvalidUtf8;
    writer.write_octet(octet) catch unreachable;
    return true;
}

/// Copies the whole UTF-8 characters and plain ASCII octets that start the rest of the input, as
/// far as the output has space, and returns how many octets it copied (claim J5). It copies none
/// when the first character is not UTF-8, or the input or the space cuts it: the scalar validation
/// then takes it.
fn copy_characters(reader: *codec.Reader, writer: *codec.Writer) usize {
    const window = reader.take_partial(writer.space_len());
    reader.unread(window.len);
    const run = reader.take(scan.content_len_vector(constants.vector_len, window)) catch unreachable;
    writer.write_all_short(run) catch unreachable;
    return run.len;
}

/// Appends to `pending` the escape of a quotation mark, a reverse solidus or a control
/// character (RFC 8259 §7): its two-character form where it has one, and `\u00` and two lowercase
/// digits where it has none.
fn append_escape(encoder: *Encoder, octet: u8) void {
    assert(octet < constants.unescaped_min or octet == constants.quotation_mark or octet == constants.reverse_solidus);
    if (std.mem.indexOfScalar(u8, constants.escaped_characters, octet)) |index| {
        encoder_file.append_pending(encoder, &.{ constants.reverse_solidus, constants.escape_letters[index] });
        return;
    }
    encoder_file.append_pending(encoder, constants.control_escape_prefix);
    encoder_file.append_pending(encoder, &hex_pair(octet));
}

/// Accepts an octet of a string with `Escapes` other than `.required` (decisions 94 and 98). The
/// octets of a character collect in `encoder.character` until it is whole. Then `pending` takes
/// the escape of a character that `escaped_code_point` names, and any other character as it is.
fn accept_octet(encoder: *Encoder, octet: u8) Error!bool {
    assert(encoder.escapes != .required);
    assert(encoder.character_len < constants.utf8_len_max);
    // RFC 8259 §8.1 and RFC 3629 §4: a string's octets are UTF-8.
    if (!encoder.utf8.accept(octet)) return error.InvalidUtf8;
    encoder.character[encoder.character_len] = octet;
    encoder.character_len += 1;
    if (!encoder.utf8.between_characters()) return true;
    const character = encoder.character[0..encoder.character_len];
    encoder.character_len = 0;
    if (escaped_code_point(encoder.escapes, character)) |code_point| {
        append_unicode_escape(encoder, code_point);
    } else {
        encoder_file.append_pending(encoder, character);
    }
    return true;
}

/// The code point of `character` when `escapes` adds an escape for it, and null when not.
fn escaped_code_point(escapes: Escapes, character: []const u8) ?u21 {
    const code_point = utf8.decode(character);
    if (code_point < constants.delete) return null;
    const escaped = switch (escapes) {
        .required => unreachable,
        .controls_and_separators => code_point <= constants.c1_max or
            code_point == constants.line_separator or code_point == constants.paragraph_separator,
        .non_ascii => true,
    };
    return if (escaped) code_point else null;
}

/// Appends to `pending` the escape of `code_point` (RFC 8259 §7): one `\u` escape, or for a code
/// point past U+FFFF the two of its surrogate pair, the high one first.
fn append_unicode_escape(encoder: *Encoder, code_point: u21) void {
    if (code_point < constants.supplementary_min) return append_code_unit_escape(encoder, @intCast(code_point));
    const bits = code_point - constants.supplementary_min;
    const low_bits = bits & ((1 << constants.surrogate_bits) - 1);
    append_code_unit_escape(encoder, @intCast(constants.high_surrogate_min + (bits >> constants.surrogate_bits)));
    append_code_unit_escape(encoder, @intCast(constants.low_surrogate_min + low_bits));
}

/// Appends to `pending` the escape of a UTF-16 code unit: `\u` and its four lowercase digits (RFC
/// 8259 §7).
fn append_code_unit_escape(encoder: *Encoder, unit: u16) void {
    encoder_file.append_pending(encoder, constants.unicode_escape_prefix);
    encoder_file.append_pending(encoder, &hex_pair(@intCast(unit >> @bitSizeOf(u8))));
    encoder_file.append_pending(encoder, &hex_pair(@truncate(unit)));
}

fn hex_pair(octet: u8) [constants.hex_digits_per_octet]u8 {
    return .{ constants.hex_digits_lower[octet >> constants.nibble_bits], constants.hex_digits_lower[octet & constants.nibble_mask] };
}

fn end_of_string(encoder: *Encoder, piece: Piece) Error!?codec.Status {
    if (piece == .more) return .needs_input;
    // RFC 3629 §4: a string's octets end with a whole character.
    if (!encoder.utf8.between_characters()) return error.InvalidUtf8;
    assert(encoder.character_len == 0);
    return null;
}

fn hex(comptime claims: Claims, encoder: *Encoder, piece: Piece, reader: *codec.Reader, writer: *codec.Writer) ?codec.Status {
    for (0..reader.remaining_len() + 1) |_| {
        if (!encoder_file.write_pending(encoder, writer)) return .needs_space;
        if (reader.remaining_len() == 0) return end_of_hex(piece);
        if (writer.space_len() == 0) return .needs_space;
        // With space for one digit, the next octet's two wait in `pending`.
        if (hex_run(claims, encoder.level, reader, writer) == 0) encoder_file.append_pending(encoder, &hex_pair(reader.take_octet() catch unreachable));
    }
    // Each pass that does not return takes at least one octet.
    unreachable;
}

/// The status at the end of a call's input: more octets to come, or none, and the content whole.
fn end_of_hex(piece: Piece) ?codec.Status {
    return if (piece == .more) .needs_input else null;
}

/// Writes the digits of as many octets as the output has space for both digits of (claim J2),
/// `level`'s vector at a time (claim J7), and returns how many octets it took.
pub fn hex_run(comptime claims: Claims, level: wide.Level, reader: *codec.Reader, writer: *codec.Writer) usize {
    const window = reader.take_partial(writer.space_len() / constants.hex_digits_per_octet);
    const space = writer.octets[writer.position..];
    const taken = if (claims.hex_vectors)
        wide.hex_len(level.with(claims), window, space)
    else
        scan.hex_len_scalar(window, space);
    assert(taken == window.len);
    writer.position += constants.hex_digits_per_octet * taken;
    return taken;
}

fn number(encoder: *Encoder, piece: Piece, reader: *codec.Reader, writer: *codec.Writer) Error!?codec.Status {
    for (0..reader.remaining_len() + 1) |_| {
        if (reader.remaining_len() == 0) return end_of_number(encoder, piece);
        if (writer.space_len() == 0) return .needs_space;
        const octet = reader.take_octet() catch unreachable;
        // RFC 8259 §6: every octet of a number's text belongs to the one number it holds.
        if (encoder.number.accept(octet) != .taken) return error.InvalidNumber;
        writer.write_octet(octet) catch unreachable;
    }
    // Each pass that does not return takes one octet.
    unreachable;
}

fn end_of_number(encoder: *Encoder, piece: Piece) Error!?codec.Status {
    if (piece == .more) return .needs_input;
    // RFC 8259 §6: a number's text is a whole number.
    if (!encoder.number.whole()) return error.InvalidNumber;
    return null;
}

// Tests.

const testing = std.testing;
const platform = @import("platform");

test "copy_run copies a run up to its first DEL, and past it with required" {
    const input = "abcdefghijklmnopqrstuvwxyz0123456789\x7fabc";
    const level: wide.Level = .of(platform.CpuFeatures.detect());
    var output: [input.len]u8 = undefined;
    const cases = .{ .{ Escapes.required, input.len }, .{ Escapes.controls_and_separators, input.len - 4 }, .{ Escapes.non_ascii, input.len - 4 } };
    inline for (cases) |case| {
        var reader = codec.Reader.init(input);
        var writer = codec.Writer.init(&output);
        copy_run(level, case[0], &reader, &writer);
        try testing.expectEqual(case[1], reader.consumed());
        try testing.expectEqualStrings(input[0..case[1]], writer.written());
    }
    var reader = codec.Reader.init("\x7fabc");
    var writer = codec.Writer.init(&output);
    copy_run(level, .controls_and_separators, &reader, &writer);
    try testing.expectEqual(0, reader.consumed());
}

test "copy_run copies a long run up to its first DEL, wherever its windows end" {
    const level: wide.Level = .of(platform.CpuFeatures.detect());
    const long: [9 * constants.delete_scan_len]u8 = @splat('a');
    var output: [long.len]u8 = undefined;
    // A DEL at each index, and then none, so runs end inside a window, at its end, and one byte to
    // each side of it.
    for (0..long.len + 1) |delete_index| {
        var input = long;
        if (delete_index < input.len) input[delete_index] = constants.delete;
        var reader = codec.Reader.init(&input);
        var writer = codec.Writer.init(&output);
        copy_run(level, .non_ascii, &reader, &writer);
        try testing.expectEqual(delete_index, reader.consumed());
        try testing.expectEqualStrings(input[0..delete_index], writer.written());
    }
}
