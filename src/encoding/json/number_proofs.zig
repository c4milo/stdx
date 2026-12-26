//! Proofs of the reader of numbers with sapo under CBMC (decision 97 as amended): `number.zig`, and the
//! part of the decoder that reads a number in pieces. Only `zig build verify` compiles this file.
//!
//! `rules_len` is RFC 8259 §6's grammar a second time, one rule after another, where `number.zig` runs a
//! machine of states. The proofs hold the two to each other for each text.
const std = @import("std");
const sapo = @import("sapo");
const codec = @import("codec");
const json = @import("json");

const number = struct {
    const file = "number.";
    const Number = sapo.private(json, file ++ "Number");
    const State = sapo.private(json, file ++ "State");
    const Ended = sapo.private(json, file ++ "Ended");
    const is_number = sapo.private(json, file ++ "is_number");
    const ended_in = sapo.private(json, file ++ "ended_in");
    const plain_len = sapo.private(json, file ++ "plain_len");
    const digits_in_words = sapo.private(json, file ++ "digits_in_words");
    const starts_number = sapo.private(json, file ++ "starts_number");
};

/// The longest text of a proof, in bytes.
const text_len_max = 10;

/// A text with each part of a number, of that length.
const every_part = "-1.25e-100";

/// The passes that a loop over a text takes past its bytes: the one that ends it, and one more.
const unwind_margin = 2;

fn is_digit(byte: u8) bool {
    return byte >= '0' and byte <= '9';
}

/// The first place after the digits of `text` from `start`, or null when no digit is there.
fn digits_end(text: []const u8, start: usize) ?usize {
    var end = start;
    while (end < text.len and is_digit(text[end])) end += 1;
    return if (end == start) null else end;
}

/// The end of `int`, which starts at `start`: a zero alone, or digits that start with no zero.
fn int_end(text: []const u8, start: usize) ?usize {
    const end = digits_end(text, start) orelse return null;
    return if (end > start + 1 and text[start] == '0') null else end;
}

/// The end of `exp`, whose `e` lies at `start`: a sign or none, and digits.
fn exp_end(text: []const u8, start: usize) ?usize {
    const after_e = start + 1;
    const has_sign = after_e < text.len and (text[after_e] == '-' or text[after_e] == '+');
    return digits_end(text, if (has_sign) after_e + 1 else after_e);
}

/// The length of the number that starts `text`, by the rules of RFC 8259 §6 in their order: `minus`,
/// `int`, `frac` and `exp`. Null when a rule finds no digit where it needs one, or a digit follows a zero
/// that starts `int`.
fn rules_len(text: []const u8) ?usize {
    const has_minus = text.len > 0 and text[0] == '-';
    var end = int_end(text, @intFromBool(has_minus)) orelse return null;
    if (end < text.len and text[end] == '.') end = digits_end(text, end + 1) orelse return null;
    if (end < text.len and (text[end] == 'e' or text[end] == 'E')) end = exp_end(text, end) orelse return null;
    return end;
}

/// Each text is a number exactly when the rules of RFC 8259 §6 take all of it.
pub fn proof_is_number_keeps_the_grammar() void {
    var storage: [text_len_max]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    const len = rules_len(text);
    sapo.assert(number.is_number(text) == (len != null and len.? == text.len), "a number is what the rules take whole");
    sapo.cover(number.is_number(text) and std.mem.eql(u8, text, every_part), "a number with every part");
}
pub const proof_is_number_keeps_the_grammar_options: sapo.Options = .{ .unwind = text_len_max + unwind_margin };

/// The number that a byte ends is the one that the rules find.
pub fn proof_ended_in_finds_the_number() void {
    var storage: [text_len_max]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    const len = rules_len(text);
    if (number.ended_in(text)) |ended| {
        sapo.assert(len != null and len.? == ended.len and ended.len < text.len, "the number ends where the rules end it");
        sapo.assert(ended.number.whole(), "the number is whole");
    } else {
        sapo.assert(len == null or len.? == text.len, "each number that a byte ends is found");
    }
    sapo.cover(number.ended_in(text) != null, "a byte ends a number");
}
pub const proof_ended_in_finds_the_number_options: sapo.Options = .{ .unwind = text_len_max + unwind_margin };

/// The words that `digits_in_words` can read, and one more that it cannot.
const word_len = @sizeOf(u64);
const words_max = 4;
const words_len_max = (words_max + 1) * word_len;

/// The count of digits a word at a time is the place of the first byte that is no digit. The count gives
/// up only where no whole word holds that byte, or past its limit of 4 words.
pub fn proof_digits_in_words_counts_the_digits() void {
    var storage: [words_len_max]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    const place = sapo.any(usize);
    if (number.digits_in_words(text)) |len| {
        sapo.assert(len < text.len and !is_digit(text[len]), "a byte that is no digit ends the count");
        if (place < len) sapo.assert(is_digit(text[place]), "each byte before it is a digit");
    } else if (place < text.len and !is_digit(text[place])) {
        sapo.assert(place >= text.len / word_len * word_len or place >= words_max * word_len, "a whole word that ends the digits is read");
    }
    sapo.cover(number.digits_in_words(text) == words_max * word_len - 1, "the last byte of the last word ends the digits");
}
pub const proof_digits_in_words_counts_the_digits_options: sapo.Options = .{ .unwind = words_max + 1 };

/// The longest text of the plain numbers: a minus, more than a word of digits, a point and a word.
const plain_text_len_max = 20;

/// The fast count takes a number only where the rules end it at the same byte, and no number goes on there.
pub fn proof_plain_len_finds_the_number() void {
    var storage: [plain_text_len_max]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    if (number.plain_len(text)) |len| {
        const expected = rules_len(text);
        sapo.assert(expected != null and expected.? == len and len < text.len, "the number ends where the rules end it");
        sapo.assert(std.mem.findScalar(u8, "0123456789+-.eE", text[len]) == null, "no number goes on with the byte after it");
    }
    sapo.cover(number.plain_len(text) == word_len + unwind_margin, "a number longer than a word");
}
pub const proof_plain_len_finds_the_number_options: sapo.Options = .{ .unwind = plain_text_len_max + unwind_margin };

/// The decoder starts a number at a minus or a digit alone (RFC 8259 §6).
pub fn proof_a_number_starts_with_a_minus_or_a_digit() void {
    const byte = sapo.any(u8);
    sapo.assert(number.starts_number(byte) == (byte == '-' or is_digit(byte)), "a minus or a digit starts a number");
}

const read_number = sapo.private(json, "decoder.decoder_value.number");
const Piece = sapo.private(json, "framing.Piece");

/// The machine after the bytes of `text`, each of which it takes.
fn machine_after(text: []const u8) number.Number {
    var machine: number.Number = .{};
    for (text) |byte| sapo.assume(machine.accept(byte) == .taken);
    return machine;
}

/// The bytes of a text that comes in pieces, and the space of a call.
const pieces_len_max = 7;

/// A decoder inside a number whose first bytes, `text[0..at]`, it took in earlier calls. It takes the next
/// piece, of any length, into any space. It then holds what the next call goes on from, so this one call
/// stands for each split of a text into calls.
pub fn proof_a_number_in_pieces_is_the_number() void {
    var storage: [pieces_len_max]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    const at = sapo.any(usize);
    const end = sapo.any(usize);
    sapo.assume(at <= end and end <= text.len);
    var output: [pieces_len_max]u8 = undefined;
    const space = sapo.any(usize);
    sapo.assume(space <= output.len);
    const piece: Piece = if (end == text.len and sapo.any(bool)) .last else .more;

    var decoder: json.Decoder = undefined;
    decoder.init(.text, .{});
    decoder.open = .number;
    decoder.number = machine_after(text[0..at]);
    var reader = codec.Reader.init(text[at..end]);
    var writer = codec.Writer.init(output[0..space]);
    const outcome = read_number(&decoder, &reader, &writer, piece) catch {
        sapo.assert(rules_len(text[0..end]) == null, "a refused text holds no number");
        return;
    };
    const taken = reader.consumed();
    sapo.assert(writer.position == taken, "each byte taken is written");
    const place = sapo.any(usize);
    if (place < taken) sapo.assert(output[place] == text[at + place], "a number is written as it is");
    switch (outcome.status) {
        .token => {
            const len = rules_len(text[0..end]);
            sapo.assert(len != null and len.? == at + taken and decoder.open == .none, "the number ends where the rules end it");
            sapo.assert(at + taken < end or piece == .last, "only the last piece ends a number with no byte after it");
        },
        .needs_input => {
            sapo.assert(taken == end - at and decoder.open == .number, "the call took the whole piece");
            if (piece == .last) sapo.assert(rules_len(text) == null, "a text that ends too early holds no number");
        },
        .needs_space => sapo.assert(taken == space and taken < end - at and decoder.open == .number, "the output is full"),
        .done => sapo.assert(false, "a number does not end the text"),
    }
    if (outcome.status != .token) sapo.assert(std.meta.eql(decoder.number, machine_after(text[0 .. at + writer.position])), "the next call goes on from the bytes taken");
    sapo.cover(outcome.status == .token and at > 1 and taken > 1, "a number ends in a later piece");
    sapo.cover(outcome.status == .needs_space, "a call can wait for space");
}
pub const proof_a_number_in_pieces_is_the_number_options: sapo.Options = .{ .unwind = pieces_len_max + unwind_margin };
