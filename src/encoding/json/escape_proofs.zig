//! Proofs of the fast readers of escapes with sapo under CBMC (decision 97 as amended):
//! `decoder_loop_string.zig`, which reads a `\u` escape, or two that follow each other, in one machine
//! word. Only `zig build verify` compiles this file.
//!
//! `string_rules.zig` holds the RFC's rules that the proofs compare the readers with.
const sapo = @import("sapo");
const json = @import("json");
const rules = @import("string_rules.zig");

/// The search for a path in this many files costs more branches than Zig allows by default.
const search_quota = 20_000;
const file = "decoder.decoder_loop.decoder_loop_string.";
const take_pair = blk: {
    @setEvalBranchQuota(search_quota);
    break :blk sapo.private(json, file ++ "take_pair");
};
const take_escapes = blk: {
    @setEvalBranchQuota(search_quota);
    break :blk sapo.private(json, file ++ "take_escapes");
};
const code_unit = blk: {
    @setEvalBranchQuota(search_quota);
    break :blk sapo.private(json, file ++ "code_unit");
};
const unescape_unicode = blk: {
    @setEvalBranchQuota(search_quota);
    break :blk sapo.private(json, file ++ "unescape_unicode");
};

const escape_len = rules.unicode_escape_len;
/// Two escapes that follow each other, and the longest text and space of a reader of one or two.
const pair_len = rules.item_len_max;
const text_len_max = pair_len + 1;
const space_len_max = @sizeOf(u64) + 1;
/// The mark of an escape, before its digits.
const mark = "\\u";

/// The passes of a loop over the bytes of a character or over the digits of an escape.
const short_unwind = rules.character_len_max + 1;

/// The unit that the `\u` escape at the start of `text` names, or null when no whole escape is there.
fn unit_at(text: *const [escape_len]u8) ?u16 {
    if (text[0] != mark[0] or text[1] != mark[1]) return null;
    return rules.unit_of(text[mark.len..]) catch null;
}

/// The most characters that one call takes.
const units_max = 2;

/// The characters of one unit or two, one after the other.
const Characters = struct {
    bytes: [units_max * rules.character_len_max]u8 = undefined,
    len: usize = 0,

    fn add(characters: *Characters, unit: u16) void {
        characters.len += rules.encode(unit, characters.bytes[characters.len..][0..rules.character_len_max]);
    }

    fn check(characters: *const Characters, output: []const u8) void {
        const place = sapo.any(usize);
        if (place < characters.len) sapo.assert(output[place] == characters.bytes[place], "the characters follow each other");
    }
};

fn is_surrogate(unit: u16) bool {
    return unit >= rules.rfc.surrogates and unit < rules.rfc.after_surrogates;
}

/// The reader of one escape, a digit at a time.
pub fn proof_code_unit_reads_each_escape() void {
    const text = sapo.any([escape_len]u8);
    const unit = code_unit(&text, 0);
    const expected = unit_at(&text);
    sapo.assert((unit == null) == (expected == null), "an escape has four digits");
    if (expected) |value| sapo.assert(unit.? == value, "the escape names its unit");
}

/// Two escapes in one word: the reader takes them exactly when both are whole and neither is half of a
/// surrogate pair, and writes the characters that they name one after the other.
pub fn proof_two_escapes_at_once() void {
    const text = sapo.any([pair_len]u8);
    var output: [@sizeOf(u64)]u8 = undefined;
    const pair = take_pair(&text, &output);
    const first = unit_at(text[0..escape_len]);
    const second = unit_at(text[escape_len..]);
    const is_text = first != null and second != null and !is_surrogate(first.?) and !is_surrogate(second.?);
    sapo.assert((pair != null) == is_text, "both escapes name a character");
    const copied = pair orelse return;
    var expected: Characters = .{};
    expected.add(first.?);
    expected.add(second.?);
    sapo.assert(copied.input_len == text.len and copied.output_len == expected.len, "the reader takes both escapes");
    expected.check(&output);
    sapo.cover(output[0] >= '\xe0' and output[expected.len / units_max] >= '\xe0', "two characters of three bytes");
}
pub const proof_two_escapes_at_once_options: sapo.Options = .{ .unwind = short_unwind };

/// The reader takes two escapes, or the first one, or none, from a text and into a space of any length.
/// What it takes is what the rules say, and it writes nothing past the space.
pub fn proof_take_escapes_takes_whole_characters() void {
    const storage = sapo.any([text_len_max]u8);
    const text_len = sapo.any(usize);
    sapo.assume(text_len >= 1 and text_len <= storage.len);
    var output: [space_len_max]u8 = undefined;
    const space = sapo.any(usize);
    sapo.assume(space >= 1 and space <= output.len);
    const copied = take_escapes(storage[0..text_len], output[0..space]) orelse return;
    const first = unit_at(storage[0..escape_len]);
    sapo.assert(first != null and !is_surrogate(first.?), "the first escape names a character");
    var expected: Characters = .{};
    expected.add(first.?);
    if (copied.input_len == pair_len) expected.add(unit_at(storage[escape_len..][0..escape_len]).?);
    sapo.assert(copied.input_len == escape_len or copied.input_len == pair_len, "the reader takes one escape or two");
    sapo.assert(copied.input_len <= text_len and copied.output_len == expected.len and expected.len <= space, "the characters fit");
    expected.check(&output);
    sapo.cover(copied.input_len == escape_len and space == rules.character_len_max, "one escape is taken into four bytes");
}
pub const proof_take_escapes_takes_whole_characters_options: sapo.Options = .{ .unwind = short_unwind };

/// One item that starts with `\u`, a surrogate pair among them. The reader gives the text to the checked
/// path exactly when it breaks a rule or is cut, or the space is short. Its loop over the escapes that
/// follow is off here (claim J12): `proof_take_escapes_takes_whole_characters` holds each of its steps.
pub fn proof_a_unicode_escape_is_what_the_rules_read() void {
    const text = sapo.any([rules.item_len_max]u8);
    sapo.assume(text[0] == '\\' and text[1] == 'u');
    // The next item is no `\u` escape, which the reader would take too.
    const item: ?rules.Item = rules.item_of(&text, false) catch null;
    if (item) |found| sapo.assume(found.escape.len == text.len or (text[escape_len] >= rules.rfc.first_non_ascii));
    var output: [rules.character_len_max]u8 = undefined;
    const space = sapo.any(usize);
    sapo.assume(space >= 1 and space <= output.len);
    const copied = unescape_unicode(json.claims.scalar, &text, output[0..space]);
    const found = item orelse return sapo.assert(copied == null, "a text that breaks a rule goes to the checked path");
    var expected: [rules.character_len_max]u8 = undefined;
    const len = rules.encode(found.escape.code_point, &expected);
    if (space < len) return sapo.assert(copied == null, "a character with no space goes to the checked path");
    sapo.assert(copied != null and copied.?.input_len == found.escape.len and copied.?.output_len == len, "the reader takes the item");
    const place = sapo.any(usize);
    if (place < len) sapo.assert(output[place] == expected[place], "the character is written");
    sapo.cover(len == expected.len, "a surrogate pair names a character");
}
pub const proof_a_unicode_escape_is_what_the_rules_read_options: sapo.Options = .{ .unwind = rules.item_len_max + 1 };
