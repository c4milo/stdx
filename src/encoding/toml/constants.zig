//! The limits and the sizes of the `toml` module (decision 105).
const std = @import("std");
const assert = std.debug.assert;

/// The bytes that a scan reads at a time: one register of the baseline of x86-64 and of aarch64.
pub const block_len = 16;

/// The 64-bit words of a block.
pub const block_words = block_len / @sizeOf(u64);

/// The values of a byte.
pub const byte_count = std.math.maxInt(u8) + 1;

/// The bits of NEON's word that stand for one lane of a block.
pub const nibble_bits = 4;

/// The most bytes of a document: a node names a place in the document in 32 bits.
pub const document_len_max = std.math.maxInt(u31);

/// The fewest bytes of a document that one node takes, as an element and its comma, or a part of a
/// dotted key and its period (TOML §Array, §Keys).
pub const node_source_len_min = 2;

/// The most members of a table that a search reads one by one. A table with more has its members in
/// the index.
pub const listed_max = 8;

/// The fewest slots of an index of keys.
pub const slot_count_min = 16;

/// The bytes of a document for each slot that the index starts with. An index with too few slots
/// grows, and one with many too many takes longer to fill with zeros.
pub const source_len_per_slot = 32;

/// How many times larger the index grows at once.
pub const slot_growth = 4;

/// The part of the slots that keys may take: `slot_load_part` of `slot_load_whole`. A search always
/// finds an empty slot.
pub const slot_load_part = 3;
pub const slot_load_whole = 4;

/// The two odd numbers that the hash of a key mixes in: the first 64 bits after the point of the
/// square roots of 2 and of 3, the second with its last bit set. A key whose second word is
/// `hash_second` would have the hash zero with each seed. No key is: the word's first byte is ASCII
/// whatever the length mixes into it, and its second one continues a character, which UTF-8 forbids.
pub const hash_first: u64 = 0x6a09e667f3bcc909;
pub const hash_second: u64 = 0xbb67ae8584caa73b;

/// The base of a decimal digit, and of the digits after `0x`, `0o` and `0b` (TOML §Integer).
pub const decimal = 10;
pub const hexadecimal = 16;
pub const octal = 8;
pub const binary = 2;

/// The bit that tells a lowercase ASCII letter from its capital.
pub const lowercase_bit = 0x20;

/// The most decimal digits that an `i64` holds whatever they are.
pub const integer_digits_safe = 18;

/// The masks and the factors that turn eight digits in one word into their value: the low halves of
/// eight bytes, and then each second byte and each second pair of bytes. A factor multiplies the
/// first of two neighbours by 10, by 100 or by 10,000, and adds the second to it.
pub const digit_mask: u64 = 0x0F0F0F0F0F0F0F0F;
pub const pair_mask: u64 = 0x00FF00FF00FF00FF;
pub const four_mask: u64 = 0x0000FFFF0000FFFF;
pub const pair_factor: u64 = 10 * (1 << 8) + 1;
pub const four_factor: u64 = 100 * (1 << 16) + 1;
pub const eight_factor: u64 = 10_000 * (1 << 32) + 1;

/// The powers of ten up to the one with as many zeros as a block has bytes.
pub const integer_powers = blk: {
    var powers: [block_len + 1]u64 = undefined;
    for (&powers, 0..) |*power, exponent| power.* = std.math.pow(u64, decimal, exponent);
    break :blk powers;
};

/// The bytes of a prefix such as `0x` (TOML §Integer).
pub const prefix_len = 2;

/// The largest whole number up to which an `f64` holds each one, and the largest power of ten that
/// an `f64` holds exactly.
pub const float_mantissa_max = 1 << 53;
pub const float_power_max = 22;

/// The powers of ten that an `f64` holds exactly.
pub const float_powers = blk: {
    var powers: [float_power_max + 1]f64 = undefined;
    var power: f64 = 1;
    for (&powers) |*entry| {
        entry.* = power;
        power *= decimal;
    }
    break :blk powers;
};

/// The digits of a float that decide its value, but for whether any digit after them is not zero. The
/// middle of two `f64`s has 767 at most.
pub const float_digits_max = 768;

/// The largest exponent that the parser counts: more than the digits of any document.
pub const exponent_max = 1 << 40;

/// An exponent past which a number of `float_digits_max` digits is infinite, or zero.
pub const float_exponent_max: i64 = 9999;

/// The bytes of the longest number that std reads: the digits, one for those cut, and an exponent.
pub const float_text_len_max = float_digits_max + 1 + "e-9999".len;

/// The most digits of an exponent that the short path reads. No `f64` needs more.
pub const exponent_digits_max = 4;

/// The quotes that open a multi-line string (TOML §String).
pub const quotes_len = 3;

/// The most quotes that end a multi-line string: two of the string and the three that close it
/// (TOML §String).
pub const quotes_len_max = 5;

/// The hexadecimal digits of `\x`, `\u` and `\U` (TOML §String).
pub const escape_byte_digits = 2;
pub const escape_short_digits = 4;
pub const escape_long_digits = 8;

/// The first and the last surrogate, and the last code point: no surrogate is a Unicode scalar
/// value (TOML §String).
pub const surrogate_min = 0xD800;
pub const surrogate_max = 0xDFFF;
pub const code_point_max = 0x10FFFF;

/// The most bytes of one character in UTF-8 (RFC 3629 §3).
pub const character_len_max = 4;

/// The digits of a year, and of each other field of a date and of a time (RFC 3339 §5.6).
pub const year_digits = 4;
pub const field_digits = 2;

/// The bytes of a date and of the shortest time (RFC 3339 §5.6, TOML §Local Time).
pub const date_len = 10;
pub const time_len_min = 5;

/// The last value of each field of a date and of a time (RFC 3339 §5.7). A second is 60 when a leap
/// second is added.
pub const month_max = 12;
pub const hour_max = 23;
pub const minute_max = 59;
pub const second_max = 60;

/// The days of each month in a year that is no leap year (RFC 3339 §5.7).
pub const month_days = [month_max]u8{ 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 };
pub const february = 2;
pub const february_days_leap = 29;

/// The rule of leap years (RFC 3339 Appendix C).
pub const leap_period = 4;
pub const century_period = 100;
pub const leap_century_period = 400;

/// The digits of a second's fraction that a value keeps: nanoseconds.
pub const fraction_digits_kept = 9;

/// The minutes of an hour.
pub const minutes_per_hour = 60;

/// The mark that may start a document (TOML §Preliminaries): U+FEFF in UTF-8.
pub const byte_order_mark = "\u{FEFF}";

comptime {
    assert(std.math.isPowerOfTwo(block_len));
    assert(std.math.isPowerOfTwo(slot_count_min) and std.math.isPowerOfTwo(slot_growth));
    // The first table that enters the index leaves slots empty.
    assert(slot_count_min / slot_load_whole * slot_load_part >= listed_max + 1);
    assert(slot_load_part < slot_load_whole);
    assert(float_powers[float_power_max] == 1e22);
    assert(exponent_max > document_len_max * 2);
    assert(hash_first & 1 == 1 and hash_second & 1 == 1);
    const hash_bytes = std.mem.toBytes(std.mem.nativeToLittle(u64, hash_second));
    assert(std.ascii.isAscii(hash_bytes[0] | (block_len - 1)));
    assert(std.unicode.utf8ByteSequenceLength(hash_bytes[1]) == error.Utf8InvalidStartByte);
}
