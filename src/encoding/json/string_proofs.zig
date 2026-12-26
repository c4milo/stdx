//! Proofs of the reader of strings with sapo under CBMC (decision 97 as amended): `decoder_string.zig`,
//! which reads the content of a name or a string in pieces. Only `zig build verify` compiles this file.
//!
//! `string_rules.zig` holds the RFC's rules that the proofs compare the decoder with.
const std = @import("std");
const sapo = @import("sapo");
const codec = @import("codec");
const json = @import("json");
const rules = @import("string_rules.zig");

/// The search for a path in this many files costs more branches than Zig allows by default.
const search_quota = 10_000;
const content = blk: {
    @setEvalBranchQuota(search_quota);
    break :blk sapo.private(json, "decoder.decoder_string.content");
};
const hex_value = blk: {
    @setEvalBranchQuota(search_quota);
    break :blk sapo.private(json, "decoder.decoder_string.hex_value");
};

/// The bytes of an escape's mark `\u`, and of the longest character.
const mark_len = 2;
const character_len_max = rules.character_len_max;
const escape_len = rules.unicode_escape_len;

/// A decoder inside a string, between two items.
fn at_rest(framing: json.Framing) json.Decoder {
    var decoder: json.Decoder = undefined;
    decoder.init(framing, .{});
    decoder.open = .string;
    return decoder;
}

/// The digits of a `\u` escape, in either case.
pub fn proof_hex_value_reads_each_digit() void {
    const byte = sapo.any(u8);
    sapo.assert(std.meta.eql(hex_value(byte), rules.digit_of(byte)), "a digit has its value");
}

/// A decoder inside a string that took the first bytes of an item, `before`, in earlier calls. `before` is
/// empty between two items. The fields that the next byte does not read hold any value.
fn after(before: []const u8, framing: json.Framing) json.Decoder {
    var decoder = at_rest(framing);
    if (before.len == 0) return decoder;
    if (before[0] != '\\') {
        for (0..character_len_max - 1) |place| {
            if (place < before.len) sapo.assume(decoder.utf8.accept(before[place]));
        }
        return decoder;
    }
    if (before.len == 1) {
        decoder.escape = .reverse_solidus;
        return decoder;
    }
    if (before.len >= escape_len) decoder.high_surrogate = digits_value(before[mark_len..escape_len]);
    decoder.escape = if (before.len == escape_len) .high_surrogate else if (before.len == escape_len + 1) .high_surrogate_reverse_solidus else .unicode;
    if (decoder.escape != .unicode) {
        decoder.escape_digits = sapo.any(u8);
        decoder.code_unit = sapo.any(u16);
        return decoder;
    }
    const digits = if (before.len < escape_len) before[mark_len..] else before[escape_len + mark_len ..];
    decoder.escape_digits = @intCast(digits.len);
    decoder.code_unit = digits_value(digits);
    return decoder;
}

/// The number that up to four hexadecimal digits write.
fn digits_value(digits: []const u8) u16 {
    var value: u16 = 0;
    for (0..escape_len - mark_len) |place| {
        if (place < digits.len) value = value << @bitSizeOf(u4) | (rules.digit_of(digits[place]) orelse 0);
    }
    return value;
}

/// Whether `decoder` is the one that `after` gives.
fn is_after(decoder: *const json.Decoder, before: []const u8, framing: json.Framing) bool {
    const expected = after(before, framing);
    const has_digits = expected.escape == .unicode;
    return decoder.open == .string and decoder.escape == expected.escape and decoder.high_surrogate == expected.high_surrogate and
        std.meta.eql(decoder.utf8, expected.utf8) and decoder.pending_len == 0 and decoder.pending_written == 0 and
        (!has_digits or (decoder.escape_digits == expected.escape_digits and decoder.code_unit == expected.code_unit));
}

/// What one call did with one byte of an item: the decoder after it, and what it wrote.
const Taken = struct {
    decoder: *const json.Decoder,
    framing: json.Framing,
    /// The item's bytes so far, the one of this call among them.
    now: []const u8,
    written: []const u8,

    /// The byte ends no item. A byte of a character goes out at once, and one of an escape waits.
    fn check_cut(taken: Taken) void {
        sapo.assert(is_after(taken.decoder, taken.now, taken.framing), "the decoder stands one byte further");
        if (taken.now[0] == '\\') return sapo.assert(taken.written.len == 0, "an escape writes nothing before its end");
        taken.check_character();
    }

    fn check_character(taken: Taken) void {
        sapo.assert(taken.written.len == 1 and taken.written[0] == taken.now[taken.now.len - 1], "a byte of a character is written at once");
    }

    /// The byte ends `item`.
    fn check_item(taken: Taken, item: rules.Item) void {
        if (item == .end) return sapo.assert(taken.decoder.open == .none and taken.written.len == 0, "the string ends");
        sapo.assert(is_after(taken.decoder, "", taken.framing), "the decoder rests after the item");
        if (item == .character) return taken.check_character();
        var expected: [character_len_max]u8 = undefined;
        const len = rules.encode(item.escape.code_point, &expected);
        const place = sapo.any(usize);
        sapo.assert(taken.written.len == len and (place >= len or taken.written[place] == expected[place]), "the character that the escape names is written");
    }
};

/// The letters of the escapes, over which the longest loop runs.
const letters = "\"\\/bfnrt";

/// One byte of a string, from any place in an item. The decoder then stands one byte further, or it wrote
/// what RFC 8259 §7 says of the item and rests, or it names the rule that the byte breaks. So the same
/// holds for each string, and for each split of its bytes into calls.
pub fn proof_each_byte_does_what_the_rules_say() void {
    const text = sapo.any([rules.item_len_max]u8);
    const at = sapo.any(usize);
    sapo.assume(at < rules.item_len_max);
    const framing: json.Framing = if (sapo.any(bool)) .sequence else .text;
    const now = text[0 .. at + 1];
    if (at > 0) sapo.assume(is_cut(text[0..at], framing));

    var decoder = after(text[0..at], framing);
    var output: [character_len_max]u8 = undefined;
    var reader = codec.Reader.init(text[at..][0..1]);
    var writer = codec.Writer.init(&output);
    const expected = rules.item_of(now, framing == .sequence);
    const outcome = content(json.claims.scalar, &decoder, &reader, &writer) catch |failure| {
        return if (expected) |_| sapo.assert(false, "a refused text breaks a rule") else |broken| sapo.assert(failure == broken, "the error names the rule");
    };
    const item = expected catch return sapo.assert(false, "a text that breaks a rule is refused");
    const expected_status: json.Status = if (item != null and item.? == .end) .token else .needs_input;
    sapo.assert(outcome.status == expected_status and outcome.kind == .string, "a quotation mark alone ends the string");
    sapo.assert(reader.remaining_len() == 0, "the call takes the byte");
    const taken: Taken = .{ .decoder = &decoder, .framing = framing, .now = now, .written = output[0..writer.position] };
    if (item) |whole| taken.check_item(whole) else taken.check_cut();
    sapo.cover(item != null and at + 1 == rules.item_len_max, "a pair names a character");
}
pub const proof_each_byte_does_what_the_rules_say_options: sapo.Options = .{ .unwind = letters.len + 1, .copy_len_max = character_len_max };

/// Whether the text of an item ends before the item does.
fn is_cut(text: []const u8, framing: json.Framing) bool {
    const item = rules.item_of(text, framing == .sequence) catch return false;
    return item == null;
}

/// An output with no space for all of an escaped character. The call writes what fits and takes no byte,
/// and the next call goes on where it stopped. With the rest written, the string goes on as before.
pub fn proof_a_full_output_loses_nothing() void {
    var decoder = at_rest(.text);
    const bytes = sapo.any([character_len_max]u8);
    const len = sapo.any(u8);
    const written = sapo.any(u8);
    sapo.assume(written < len and len <= bytes.len);
    decoder.pending = bytes;
    decoder.pending_len = len;
    decoder.pending_written = written;
    const next = sapo.any([1]u8);
    sapo.assume(next[0] >= rules.rfc.first_unescaped and next[0] < rules.rfc.first_non_ascii and next[0] != '"' and next[0] != '\\');

    var output: [character_len_max + 1]u8 = undefined;
    const space = sapo.any(usize);
    sapo.assume(space <= output.len);
    var reader = codec.Reader.init(&next);
    var writer = codec.Writer.init(output[0..space]);
    const outcome = content(json.claims.scalar, &decoder, &reader, &writer) catch {
        return sapo.assert(false, "the output breaks no rule");
    };
    const rest = len - written;
    const place = sapo.any(usize);
    if (place < @min(rest, space)) sapo.assert(output[place] == bytes[written + place], "the character goes on where it stopped");
    if (space <= rest) {
        sapo.assert(outcome.status == .needs_space and writer.position == space and reader.remaining_len() == 1, "a full output takes no byte of the text");
        if (space < rest) sapo.assert(decoder.pending_len == len and decoder.pending_written == written + space and std.meta.eql(decoder.pending, bytes), "the rest waits for the next call");
        if (space == rest) sapo.assert(is_after(&decoder, "", .text), "the decoder rests after the character");
    } else {
        sapo.assert(outcome.status == .needs_input and writer.position == rest + 1 and output[rest] == next[0], "the string goes on");
        sapo.assert(is_after(&decoder, "", .text), "the decoder rests after both characters");
    }
}
pub const proof_a_full_output_loses_nothing_options: sapo.Options = .{ .unwind = character_len_max + 1, .copy_len_max = character_len_max };
