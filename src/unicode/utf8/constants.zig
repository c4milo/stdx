//! The octets and the code points of UTF-8 (RFC 3629 §3 and §4), which the `utf8` module and the
//! modules that import it read (decision 86), and the widths of the block check (block.zig).
const std = @import("std");
const assert = std.debug.assert;

/// An octet below `non_ascii_min` is a character of one octet. A continuation octet lies from
/// `continuation_min` to `continuation_max` and carries `continuation_bits` of the character. A
/// first octet of two octets lies from `lead_2_min`, of three from `lead_3_min`, and of four from
/// `lead_4_min` up to `lead_4_max` (RFC 3629 §3, §4).
pub const non_ascii_min: u8 = 0x80;
pub const continuation_min: u8 = 0x80;
pub const continuation_max: u8 = 0xbf;
pub const continuation_bits = 6;
pub const continuation_mask: u8 = 0x3f;
pub const lead_2_min: u8 = 0xc2;
pub const lead_3_min: u8 = 0xe0;
pub const lead_4_min: u8 = 0xf0;
pub const lead_4_max: u8 = 0xf4;

/// The first of the octets from 0xF5 up, which cannot appear in UTF-8 (RFC 3629 §4): each would
/// start a code point past U+10FFFF.
pub const invalid_min: u8 = 0xf5;

/// The first octets whose second octet has a narrower range than `continuation_min` to
/// `continuation_max` (RFC 3629 §4): E0 takes A0 to BF, ED takes 80 to 9F, F0 takes 90 to BF, and
/// F4 takes 80 to 8F. Each rules out an overlong form, a surrogate, or a code point past U+10FFFF.
pub const lead_3_overlong: u8 = 0xe0;
pub const lead_3_overlong_second_min: u8 = 0xa0;
pub const lead_3_surrogate: u8 = 0xed;
pub const lead_3_surrogate_second_max: u8 = 0x9f;
pub const lead_4_overlong: u8 = 0xf0;
pub const lead_4_overlong_second_min: u8 = 0x90;
pub const lead_4_largest: u8 = 0xf4;
pub const lead_4_largest_second_max: u8 = 0x8f;

/// The mark each length of character sets in its first octet, which the character's bits follow,
/// indexed by the length (RFC 3629 §3). A character of one octet has none.
pub const lead_marks = [_]u8{ 0, 0, 0xc0, 0xe0, 0xf0 };

/// The code points each length of UTF-8 reaches, and the last code point (RFC 3629 §3).
pub const one_octet_max: u21 = 0x7f;
pub const two_octets_max: u21 = 0x7ff;
pub const three_octets_max: u21 = 0xffff;
pub const code_point_max: u21 = 0x10ffff;

/// The first and the last surrogate. UTF-8 encodes none of them (RFC 3629 §3).
pub const surrogate_min: u21 = 0xd800;
pub const surrogate_max: u21 = 0xdfff;

/// The most octets one character takes in UTF-8 (RFC 3629 §3).
pub const utf8_len_max = 4;

/// The first of the two octets that would start an overlong form of a character of one octet,
/// 0xC0 and 0xC1, which cannot appear in UTF-8 (RFC 3629 §4).
pub const overlong_lead_2_min: u8 = 0xc0;

/// The least first octet of a character that reaches a given number of octets past itself, indexed
/// by that number: 0xC0 up reaches 1, 0xE0 up 2, and 0xF0 up 3 (RFC 3629 §3). Index 0 is unused.
pub const reaching_lead_min = [_]u8{ 0, 0xc0, 0xe0, 0xf0 };

/// The octets the block check takes at once: 16, the width of SSE2's and NEON's registers, which
/// every x86-64 and aarch64 CPU has, so no feature detection chooses this width (decision 27).
pub const vector_len: usize = 16;

/// The octets the check takes at once on x86-64 with AVX2, 32, and with AVX-512, 64, each in a
/// variant object of its level (decisions 21 and 39). `is_valid` calls one when the caller's
/// features name its level.
pub const avx2_vector_len: usize = 32;
pub const avx512_vector_len: usize = 64;

/// The blocks `valid_by` judges as one group: four, 64 octets at 16 lanes, 128 at AVX2's 32 and 256
/// at AVX-512's 64, so that a group of ASCII costs one test and a group of other text one transfer
/// of its verdict to a scalar (decision 38).
pub const group_blocks: usize = 4;
/// The octets of one group of `valid`: `group_blocks` blocks of `vector_len`.
pub const group_len: usize = group_blocks * vector_len;

/// The octets a wider copy of the check takes before it starts its loads on a line of its width
/// (decision 39). Aligning costs one unaligned block and the three octets it places, about 30
/// instructions; a 64-lane load that crosses a line cost about a nanosecond more than one that
/// does not on an Intel Xeon Platinum 8370C, so a shorter buffer saves less than it costs.
pub const aligned_len_min: usize = 1024;

/// The shortest slice `is_valid` gives the vector check. A shorter one is tested for ASCII a word at
/// a time, and any other is checked an octet at a time: below this length the vector check's setup
/// and its call cost more than they save (design §8 step 37).
pub const short_len_max: usize = 32;

/// The alignment of each variant kernel: a 64-octet line, so that its loop sits where its own code
/// puts it, and not where the linker puts it (json's `kernel_alignment` gives the runs that showed
/// the cost).
pub const kernel_alignment: usize = 64;

/// The bits of one nibble, which the block check's lookups index by (decision 37).
pub const nibble_bits = 4;
pub const nibble_mask: u8 = 0x0f;

comptime {
    assert(lead_marks.len == utf8_len_max + 1);
    assert(lead_marks[3] == lead_3_min and lead_marks[4] == lead_4_min);
    assert(continuation_mask + 1 == 1 << continuation_bits);
    assert(continuation_max - continuation_min == continuation_mask);
    assert(one_octet_max + 1 == non_ascii_min);
    assert(lead_4_max + 1 == invalid_min);
    assert(overlong_lead_2_min == lead_marks[2]);
    assert(reaching_lead_min.len == utf8_len_max);
    for (1..utf8_len_max) |back| assert(reaching_lead_min[back] == lead_marks[back + 1]);
    assert(nibble_mask + 1 == 1 << nibble_bits);
    assert(short_len_max == 2 * vector_len);
    assert(vector_len % (1 << nibble_bits) == 0 and avx512_vector_len == 2 * avx2_vector_len);
    // The surrogates are the code points that 0xED starts with a second octet past
    // `lead_3_surrogate_second_max`.
    const surrogate_lead = lead_marks[3] | (surrogate_min >> 2 * continuation_bits);
    assert(surrogate_lead == lead_3_surrogate);
    const surrogate_second = continuation_min | ((surrogate_min >> continuation_bits) & continuation_mask);
    assert(surrogate_second == lead_3_surrogate_second_max + 1);
}
