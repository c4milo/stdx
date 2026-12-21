//! sapo's proofs of the module `utf8` (decision 97 as amended on 2026-12-21). `utf8.zig` names this
//! file as `pub const proofs`. So the proofs call the module's own files, `valid_short` and
//! `valid`, which the module does not export.
//!
//! Zig analyzes a declaration of this file only where code uses it, and no code of the module uses
//! one. Only sapo's proof build uses the proofs, and that build alone gives the module `sapo`.
//!
//! sapo is a bounded model checker that runs CBMC over the C that Zig's C backend writes. Each
//! `proof_` function must hold for each value its `sapo.any` calls can give. Each safety check a
//! proof reaches is a property too: an index out of bounds, an overflow, an assertion of the
//! module.
//!
//! `is_valid` with no CPU features takes `valid_short` below `short_len_max` bytes, and `valid`
//! from there up. The proofs hold each path to `Validator`, mostly at fixed lengths. A length the
//! proof does not fix makes each index a choice among all the bytes, and the solver's time grows
//! faster with the length.

const std = @import("std");
const sapo = @import("sapo");
const constants = @import("constants.zig");
const validator = @import("validator.zig");
const encoding = @import("encoding.zig");
const valid_file = @import("valid.zig");
const valid_short = @import("valid_short.zig").valid_short;

/// The longest slice of the proof that takes any length up to it. A length the proof leaves free
/// costs the solver more than a fixed one, so this bound stays below the fixed 16 bytes.
const short_any_len_max = 12;

/// The words of `valid_short`'s test for ASCII in the proof at a fixed length.
const short_words = 2;

/// Two words of the test for ASCII in `valid_short`.
const short_two_words_len = short_words * @sizeOf(u64);

/// A slice of two blocks of 16 bytes, the shortest that `is_valid` gives `valid`.
const two_blocks_len = constants.short_len_max;

/// The passes of a loop that `.unwind` allows past the bytes of the slice. A loop over each byte
/// needs one pass more than the bytes, for the test that ends it. The bound allows one more.
const unwind_margin = 2;

/// Two blocks and three bytes past them, so the last character can start in the blocks and end
/// in the tail.
const two_blocks_and_tail_len = two_blocks_len + constants.utf8_len_max - 1;

/// The blocks of 16 bytes in the proof at three blocks.
const three_blocks = 3;

/// Three blocks of 16 bytes.
const three_blocks_len = three_blocks * constants.vector_len;

/// One group of `group_blocks` blocks, which `valid` takes through the test for ASCII and the
/// lookups of each block.
const one_group_len = constants.group_len;

/// Any code point UTF-8 can hold: at most U+10FFFF and no surrogate (RFC 3629 §3).
fn any_scalar_value() u21 {
    const code_point = sapo.any(u21);
    sapo.assume(code_point <= constants.code_point_max);
    sapo.assume(code_point < constants.surrogate_min or code_point > constants.surrogate_max);
    return code_point;
}

/// The verdict of `Validator` on `octets` whole: the reference each check over many bytes must
/// match.
fn validator_judges(octets: []const u8) bool {
    var machine: validator.Validator = .{};
    for (octets) |octet| {
        if (!machine.accept(octet)) return false;
    }
    return machine.between_characters();
}

/// Requires `check` to judge each slice of `len` bytes as `Validator` does.
fn matches_validator(comptime len: usize, comptime check: fn ([]const u8) bool, comptime message: []const u8) void {
    const octets = sapo.any([len]u8);
    sapo.assert(check(&octets) == validator_judges(&octets), message);
}

/// The options of a proof whose loops run at most once for each of `len` bytes.
fn loops_over(comptime len: usize) sapo.Options {
    return .{ .unwind = len + unwind_margin };
}

/// `encode` writes bytes that `character_len` takes as one character, and `decode` gives the code
/// point back.
pub fn proof_encode_then_decode() void {
    const code_point = any_scalar_value();
    const len = encoding.encoded_len(code_point);
    var octets: [constants.utf8_len_max]u8 = undefined;
    encoding.encode(code_point, octets[0..len]);
    sapo.assert(validator.character_len(octets[0..len]) == len, "character_len takes the encoded bytes whole");
    sapo.assert(encoding.decode(octets[0..len]) == code_point, "decode gives the encoded code point");
}

pub const proof_encode_then_decode_options = loops_over(constants.utf8_len_max);

/// Each character that `character_len` accepts is the UTF-8 of the code point that `decode` gives:
/// UTF-8 has one form for each code point (RFC 3629 §3).
pub fn proof_decode_then_encode() void {
    const octets = sapo.any([constants.utf8_len_max]u8);
    const len = validator.character_len(&octets) orelse return;
    const code_point = encoding.decode(octets[0..len]);
    sapo.assert(code_point <= constants.code_point_max, "decode gives at most U+10FFFF");
    sapo.assert(code_point < constants.surrogate_min or code_point > constants.surrogate_max, "decode gives no surrogate");
    sapo.assert(encoding.encoded_len(code_point) == len, "the code point takes as many bytes as it came from");
    var again: [constants.utf8_len_max]u8 = undefined;
    encoding.encode(code_point, again[0..len]);
    sapo.assert(std.mem.eql(u8, again[0..len], octets[0..len]), "encode gives the same bytes back");
}

pub const proof_decode_then_encode_options = loops_over(constants.utf8_len_max);

/// `valid_short` judges each slice of any length up to `short_any_len_max` as `Validator` does.
pub fn proof_valid_short_any_length() void {
    var storage: [short_any_len_max]u8 = undefined;
    const octets = sapo.any_slice(u8, &storage);
    sapo.assert(valid_short(octets) == validator_judges(octets), "valid_short and Validator agree");
}

pub const proof_valid_short_any_length_options = loops_over(short_any_len_max);

/// `valid_short` at 16 bytes: two words of the test for ASCII.
pub fn proof_valid_short_two_words() void {
    matches_validator(short_two_words_len, valid_short, "valid_short and Validator agree");
}

pub const proof_valid_short_two_words_options = loops_over(short_two_words_len);

/// `valid` at two blocks of 16 lanes, with no tail.
pub fn proof_valid_two_blocks() void {
    matches_validator(two_blocks_len, valid_file.valid, "valid and Validator agree");
}

pub const proof_valid_two_blocks_options = loops_over(two_blocks_len);

/// `valid` at two blocks of 16 lanes and a tail of three bytes, which the last block takes with
/// the 13 bytes before them.
pub fn proof_valid_two_blocks_and_tail() void {
    matches_validator(two_blocks_and_tail_len, valid_file.valid, "valid and Validator agree");
}

pub const proof_valid_two_blocks_and_tail_options = loops_over(two_blocks_and_tail_len);

/// `valid` at three blocks of 16 lanes.
pub fn proof_valid_three_blocks() void {
    matches_validator(three_blocks_len, valid_file.valid, "valid and Validator agree");
}

pub const proof_valid_three_blocks_options = loops_over(three_blocks_len);

/// `valid` at one whole group.
pub fn proof_valid_one_group() void {
    matches_validator(one_group_len, valid_file.valid, "valid and Validator agree");
}

pub const proof_valid_one_group_options = loops_over(one_group_len);
