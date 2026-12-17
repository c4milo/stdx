//! Proofs of the module `utf8` under sapo, a bounded model checker that runs CBMC over the C that
//! Zig's C backend writes. Each `proof_` function must hold for each value its `sapo.any` calls
//! can give. Each safety check a proof reaches is a property too: an index out of bounds, an
//! overflow, an assertion of the module.
//!
//! `is_valid` with no CPU features takes the module's own paths: `valid_short` below
//! `short_len_max` bytes, and the 16 lanes of `valid` from there up. The proofs hold each path to
//! `Validator`, mostly at fixed lengths. A length the proof does not fix makes each index a choice
//! among all the bytes, and the solver's time grows faster with the length.

const std = @import("std");
const sapo = @import("sapo");
const utf8 = @import("utf8");
const constants = utf8.constants;

/// The longest slice of the proof that takes any length up to it. A length the proof leaves free
/// costs the solver more than a fixed one, so this bound stays below the fixed 16 bytes.
const short_any_len_max = 12;

/// A slice of two blocks of 16 bytes, the shortest that `is_valid` gives the 16 lanes.
const two_blocks_len = 2 * constants.vector_len;

/// Two blocks and three bytes past them, so the last character can start in the blocks and end
/// in the tail.
const two_blocks_and_tail_len = two_blocks_len + constants.utf8_len_max - 1;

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
    var validator: utf8.Validator = .{};
    for (octets) |octet| {
        if (!validator.accept(octet)) return false;
    }
    return validator.between_characters();
}

/// Requires `is_valid` with no CPU features to judge each slice of `len` bytes as `Validator` does.
fn is_valid_matches_validator(comptime len: usize) void {
    const octets = sapo.any([len]u8);
    sapo.assert(utf8.is_valid(&octets, .none()) == validator_judges(&octets), "is_valid and Validator agree");
}

/// The options of a proof whose loops run at most once for each of `len` bytes.
fn loops_over(comptime len: usize) sapo.Options {
    return .{ .unwind = len + 2 };
}

/// `encode` writes bytes that `character_len` takes as one character, and `decode` gives the code
/// point back.
pub fn proof_encode_then_decode() void {
    const code_point = any_scalar_value();
    const len = utf8.encoded_len(code_point);
    var octets: [constants.utf8_len_max]u8 = undefined;
    utf8.encode(code_point, octets[0..len]);
    sapo.assert(utf8.character_len(octets[0..len]) == len, "character_len takes the encoded bytes whole");
    sapo.assert(utf8.decode(octets[0..len]) == code_point, "decode gives the encoded code point");
}

pub const proof_encode_then_decode_options = loops_over(constants.utf8_len_max);

/// Each character that `character_len` accepts is the UTF-8 of the code point that `decode` gives:
/// UTF-8 has one form for each code point (RFC 3629 §3).
pub fn proof_decode_then_encode() void {
    const octets = sapo.any([constants.utf8_len_max]u8);
    const len = utf8.character_len(&octets) orelse return;
    const code_point = utf8.decode(octets[0..len]);
    sapo.assert(code_point <= constants.code_point_max, "decode gives at most U+10FFFF");
    sapo.assert(code_point < constants.surrogate_min or code_point > constants.surrogate_max, "decode gives no surrogate");
    sapo.assert(utf8.encoded_len(code_point) == len, "the code point takes as many bytes as it came from");
    var again: [constants.utf8_len_max]u8 = undefined;
    utf8.encode(code_point, again[0..len]);
    sapo.assert(std.mem.eql(u8, again[0..len], octets[0..len]), "encode gives the same bytes back");
}

pub const proof_decode_then_encode_options = loops_over(constants.utf8_len_max);

/// `valid_short`, by way of `is_valid`, judges each slice of any length up to
/// `short_any_len_max` as `Validator` does.
pub fn proof_is_valid_short_any_length() void {
    var storage: [short_any_len_max]u8 = undefined;
    const octets = sapo.any_slice(u8, &storage);
    sapo.assert(utf8.is_valid(octets, .none()) == validator_judges(octets), "is_valid and Validator agree");
}

pub const proof_is_valid_short_any_length_options = loops_over(short_any_len_max);

/// `valid_short` at 16 bytes: two words of the test for ASCII.
pub fn proof_is_valid_short_16() void {
    is_valid_matches_validator(2 * @sizeOf(u64));
}

pub const proof_is_valid_short_16_options = loops_over(2 * @sizeOf(u64));

/// `valid` at two blocks of 16 lanes, with no tail.
pub fn proof_is_valid_two_blocks() void {
    is_valid_matches_validator(two_blocks_len);
}

pub const proof_is_valid_two_blocks_options = loops_over(two_blocks_len);

/// `valid` at two blocks of 16 lanes and a tail of three bytes, which `Validator` judges with the
/// character the last block cuts.
pub fn proof_is_valid_two_blocks_and_tail() void {
    is_valid_matches_validator(two_blocks_and_tail_len);
}

pub const proof_is_valid_two_blocks_and_tail_options = loops_over(two_blocks_and_tail_len);
