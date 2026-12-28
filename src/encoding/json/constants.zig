//! The limits and the octets of the `json` module: the grammar of RFC 8259, the UTF-8 of RFC 3629,
//! the framing of RFC 7464, and the sizes of the encoder's and the decoder's states.
const std = @import("std");
const builtin = @import("builtin");
const assert = std.debug.assert;
const utf8 = @import("utf8");

/// The most objects and arrays one text may hold open at once. RFC 8259 §9 lets an implementation
/// limit the depth of nesting; a deeper text is `error.DepthTooLarge` in both directions. The
/// encoder and the decoder keep one bit per level, so the limit costs `depth_max / 8` octets of
/// state.
pub const depth_max: u16 = 1024;

/// The octets the encoder's and the decoder's SIMD paths take at once: 16, the width of SSE2's and
/// NEON's registers, which every x86-64 and aarch64 CPU has, so no feature detection chooses these
/// paths (decision 27). A build for a CPU with wider registers takes 16 as well; the wider widths
/// are claim J7's, which the caller's features pick at run time (decision 30).
pub const vector_len: usize = 16;

/// The octets claim J7's paths take at once on x86-64: AVX2's 32, in a variant object compiled for
/// that level (decision 21), which the module calls when the caller's features name it (decision
/// 30); and the octets of a block of the walks past a run's ASCII in that object
/// (string_walk_wide.zig).
pub const avx2_vector_len: usize = 32;

/// The octets the decoder's walk takes a pass in its ASCII loop in the AVX2 variant object: two of
/// AVX2's blocks under one test, so a run of plain ASCII shorter than 64 octets ends in the pass
/// that loads it. The 16-octet loop took a branch every 16 octets, and the count of its blocks to
/// a stop varied from one run to the next in text like silesia/reymont's (decision 80).
pub const ascii_pass_len: usize = 2 * avx2_vector_len;

/// The octets of the block the decoder's walk tests before its passes of `ascii_pass_len`, in the
/// AVX2 variant object: one of AVX2's blocks, so a run that ends in it pays one load and one
/// test. Restarted at each escape, the passes alone decoded text of short runs, such as
/// silesia/nci and http/json-1m, 6% to 16% slower than the 16-octet loop (decision 80).
pub const ascii_first_len: usize = avx2_vector_len;

/// The alignment of each of the string loops, of the functions that scan and copy a long plain run,
/// and of each variant kernel: a 64-octet line, so that their loops sit where their own code puts
/// them, and not where the linker puts them, which every change to the module's own code moves.
/// With their code unchanged, the hex strings decoded at 0.66 of their speed on an AMD EPYC 9V45
/// when the variant object moved (run 36634334010), the N2 encoded text 2% slower when the encoder's
/// loop moved 20 octets, and the N2 decoded 33 to 37 hex rows 2% to 7% slower when `copy_long` and
/// `scan.plain_len_vector` moved within their lines (runs 36678294306 and 36678300483).
pub const kernel_alignment: usize = 64;

/// The octets of a name's or a string's run the 16-octet path takes before claim J7's kernels take
/// the rest. Lines of English text are runs of 50 to 100 octets, which ended before a kernel's call
/// paid for itself: 5% to 8% slower to encode on an AMD EPYC 9V74 with the kernels from the 17th
/// octet (design §8 step 17).
pub const wide_run_len_min: usize = 64;

/// Whether the target's vector registers hold `vector_len` octets, so the claims' vector paths are
/// on by default. Where they do not, LLVM would split each vector or run each lane in turn, and the
/// scalar paths run instead.
pub const vectors = (std.simd.suggestVectorLength(u8) orelse 0) >= vector_len;

/// The six structural characters (RFC 8259 §2).
pub const begin_array: u8 = '[';
pub const begin_object: u8 = '{';
pub const end_array: u8 = ']';
pub const end_object: u8 = '}';
pub const name_separator: u8 = ':';
pub const value_separator: u8 = ',';

/// The four octets of insignificant whitespace (RFC 8259 §2).
pub const space: u8 = ' ';
pub const horizontal_tab: u8 = '\t';
pub const line_feed: u8 = '\n';
pub const carriage_return: u8 = '\r';

/// The three literal names (RFC 8259 §3), lowercase.
pub const literal_true = "true";
pub const literal_false = "false";
pub const literal_null = "null";

/// The longest literal name.
pub const literal_len_max = literal_false.len;

/// The octets of a number (RFC 8259 §6).
pub const minus: u8 = '-';
pub const plus: u8 = '+';
pub const decimal_point: u8 = '.';
pub const zero: u8 = '0';
pub const nine: u8 = '9';
pub const exponent_lower: u8 = 'e';
pub const exponent_upper: u8 = 'E';

/// The octets of one 64-bit word: a run shorter than a vector is scanned in halves of up to 8
/// octets, and the encoder's token loop copies a short one in moves of 8.
pub const word_len = @sizeOf(u64);

/// The words of digits `number.plain_len` counts in an integer part or a fraction before it leaves
/// the number to the machine: 32 digits, past every integer a 64-bit word holds.
pub const plain_number_words_max = 4;

/// The octets the decoder's token loop reads together where a token follows its separator with
/// no whitespace between them: the separator, and the token's first octet.
pub const separator_pair_len = 2;

/// The blocks of `vector_len` octets the decoder's token loop copies of a name or a string inside
/// the loop, before it leaves the rest to its out-of-line copy.
pub const loop_string_blocks = 2;

/// Comptime's backwards branches for the token loops, whose inline steps instantiate scan.zig's
/// generic vector helpers at each place a name or a string starts: ten times the default of
/// 1,000.
pub const token_loop_branch_quota = 10_000;

/// The octets of a string (RFC 8259 §7).
pub const quotation_mark: u8 = '"';
pub const reverse_solidus: u8 = '\\';
pub const solidus: u8 = '/';
pub const escape_unicode: u8 = 'u';

/// The characters a string must escape: quotation mark, reverse solidus, and U+0000 through U+001F
/// (RFC 8259 §7). `unescaped_min` is the first code point a string may carry as it is.
pub const control_max: u8 = 0x1f;
pub const unescaped_min: u8 = 0x20;

/// The escapes of RFC 8259 §7 that name a character in one letter, and the characters they name.
pub const escape_letters = "\"\\/bfnrt";
pub const escaped_characters = "\"\\/\x08\x0c\n\r\t";

/// The hexadecimal digits of a `\u` escape (RFC 8259 §7), and the value of its four digits.
pub const escape_hex_digits = 4;
pub const hex_letter_value_min = 10;
pub const hex_digits_lower = "0123456789abcdef";

/// The bit an ASCII letter's lowercase sets and its uppercase clears: 'a' is 0x61, 'A' is 0x41.
pub const ascii_case_bit: u8 = 0x20;

/// The plain ASCII octets claim J12's loop takes one at a time between two `\u` escapes, the space
/// and punctuation between two escaped words, before it leaves a longer run to the walk's blocks.
pub const escape_gap_len_max = 8;

/// Where claim J13's blocks take a string over from the walk that stops at each escape, and where
/// they hand it back (decoder_loop_escapes.zig). The walk takes a stretch of the string,
/// `escape_look_len_first` octets at first, and `copy_rest` looks at what it took: where the
/// escapes dropped an octet in every `escape_dense_octets_max`, the blocks take over. They hand
/// back at an octet they do not take, and after `escape_quiet_blocks_max` blocks in a row with no
/// reverse solidus. Where they took `escape_useful_len_min` octets or more, the walk's next
/// stretch is `escape_look_len_min` octets; after fewer, and after a look that found the escapes
/// far apart, it is twice the last, up to `escape_look_len_max`.
///
/// A stretch's end costs the walk about 170 instructions on aarch64: the octets short of a block
/// that end it, the look, and the call for the next stretch. So a string shorter than the first
/// stretch pays the claim nothing but the walk's call, and one just past it 2%; a first stretch
/// of 512 octets cost a string of 600 octets with one escape a half more. On the N2 a block's
/// shuffle costs about what the walk's stop at one escape costs, so the blocks gain only where
/// a block holds more than one (design §8 step 18).
pub const escape_look_len_first = 4096;
pub const escape_look_len_min = 256;
pub const escape_look_len_max = 65536;
pub const escape_dense_octets_max = 12;
pub const escape_quiet_blocks_max = 2;
pub const escape_useful_len_min = 256;

/// The bits of one hexadecimal digit, and the digits of one octet.
pub const nibble_bits = 4;
pub const nibble_mask: u8 = 0x0f;
pub const hex_digits_per_octet = 2;

/// UTF-8's octets and code points (RFC 3629 §3, §4), which the `utf8` module names: its
/// `constants` holds what each one is.
pub const non_ascii_min = utf8.constants.non_ascii_min;
pub const continuation_min = utf8.constants.continuation_min;
pub const continuation_max = utf8.constants.continuation_max;
pub const continuation_bits = utf8.constants.continuation_bits;
pub const continuation_mask = utf8.constants.continuation_mask;
pub const lead_2_min = utf8.constants.lead_2_min;
pub const lead_3_min = utf8.constants.lead_3_min;
pub const lead_4_min = utf8.constants.lead_4_min;
pub const lead_4_max = utf8.constants.lead_4_max;
pub const invalid_min = utf8.constants.invalid_min;
pub const lead_3_overlong = utf8.constants.lead_3_overlong;
pub const lead_3_overlong_second_min = utf8.constants.lead_3_overlong_second_min;
pub const lead_3_surrogate = utf8.constants.lead_3_surrogate;
pub const lead_3_surrogate_second_max = utf8.constants.lead_3_surrogate_second_max;
pub const lead_4_overlong = utf8.constants.lead_4_overlong;
pub const lead_4_overlong_second_min = utf8.constants.lead_4_overlong_second_min;
pub const lead_4_largest = utf8.constants.lead_4_largest;
pub const lead_4_largest_second_max = utf8.constants.lead_4_largest_second_max;
pub const lead_marks = utf8.constants.lead_marks;
pub const one_octet_max = utf8.constants.one_octet_max;
pub const two_octets_max = utf8.constants.two_octets_max;
pub const three_octets_max = utf8.constants.three_octets_max;
pub const code_point_max = utf8.constants.code_point_max;
pub const utf8_len_max = utf8.constants.utf8_len_max;

/// UTF-16's surrogates, which a `\u` escape may name (RFC 8259 §7): a high surrogate from
/// `high_surrogate_min` and a low one from `low_surrogate_min` to `surrogate_max`. A pair names
/// the code point `supplementary_min` plus the high one's 10 bits and then the low one's.
pub const high_surrogate_min: u16 = utf8.constants.surrogate_min;
pub const low_surrogate_min: u16 = 0xdc00;
pub const surrogate_max: u16 = utf8.constants.surrogate_max;
pub const surrogate_bits = 10;
pub const supplementary_min: u21 = 0x10000;

/// The byte order mark, U+FEFF in UTF-8 (RFC 8259 §8.1).
pub const byte_order_mark = "\xef\xbb\xbf";

/// The record separator that starts each text of a sequence (RFC 7464 §2.1, §2.2).
pub const record_separator: u8 = 0x1e;

/// The escape of a control character with no letter of its own: `\u00` and two digits.
pub const control_escape_prefix = "\\u00";
pub const control_escape_len = control_escape_prefix.len + 2;

/// The escapes that `Escapes.controls_and_separators` adds (decision 94): `\u` and four lowercase
/// digits for DEL, for each C1 control, and for U+2028 and U+2029.
pub const unicode_escape_prefix = "\\u";
pub const unicode_escape_digits = 4;
pub const unicode_escape_len = unicode_escape_prefix.len + unicode_escape_digits;
/// DEL, the one ASCII control past the C0 controls.
pub const delete: u8 = 0x7f;
/// The octets of each C1 control in UTF-8, U+0080 to U+009F, its first octet, and the most its
/// second octet takes. The second octet of such a control is its code point (RFC 3629 §3).
pub const c1_len = 2;
pub const c1_lead: u8 = 0xc2;
pub const c1_second_max: u8 = 0x9f;
/// U+2028 LINE SEPARATOR and U+2029 PARAGRAPH SEPARATOR, and their code points.
pub const line_separator = "\u{2028}";
pub const paragraph_separator = "\u{2029}";
pub const line_separator_code_point: u16 = 0x2028;
pub const paragraph_separator_code_point: u16 = 0x2029;

/// The longest escape the encoder writes for one character of a string.
pub const escape_len_max = @max(control_escape_len, unicode_escape_len);

/// A number is represented in base 10 (RFC 8259 §6).
pub const decimal_base = 10;

/// The most decimal digits of a 64-bit unsigned integer: 18446744073709551615.
pub const unsigned_digits_max = 20;

/// The most digits a fixed-point decimal's fraction takes: 10^19 - 1 is the largest such fraction
/// a 64-bit integer holds.
pub const fraction_digits_max = 19;

/// The positions a struct's member takes in the value walk (decision 61): its name and its value.
pub const value_member_positions = 2;
/// The decoder walk's position inside a struct's first field: after its begin and its members.
pub const value_field_position_first = 2;
/// The calls of the token decoder that a value decoder's call makes for each octet of input, at the
/// most: one that takes the octet, and one that ends the token the octet closed.
pub const value_decode_calls_per_octet = 2;

/// The longest number the encoder formats: a minus sign, 20 digits, a decimal point and 19 more.
pub const number_text_len_max = 1 + unsigned_digits_max + 1 + fraction_digits_max;

/// The most octets the encoder holds back when the output has no space for them: a record
/// separator, a value separator, and the longest number or literal name.
pub const pending_len_max = 1 + 1 + number_text_len_max;

/// The octets `TextWriter.base64` takes a piece where the output has no space for the whole value,
/// and the letters they become: 15 groups of RFC 4648 §4, whole, so no piece but the last holds a
/// pad (decision 73).
pub const base64_piece_octets: usize = 45;
pub const base64_piece_letters: usize = 60;

/// The parts of one token the encoder writes in turn: its opening, its content and its closing.
pub const token_parts = 3;

/// The spaces of one level of an indented text (decision 98): two, for each object or array that
/// is open where a line starts.
pub const indent_2_len: u16 = 2;

/// The most spaces that start one line of an indented text: a line at the deepest level.
pub const indent_len_max: u16 = depth_max * indent_2_len;

/// The spaces of an indent that the encoder writes in one copy: 32 levels. A deeper line takes
/// more copies, so the encoder holds 64 spaces and not `indent_len_max` of them.
pub const indent_piece_len: usize = 64;

/// The copies that write the longest indent.
pub const indent_pieces_max: usize = indent_len_max / indent_piece_len;

/// The most steps one decoder call takes before it returns: a sequence's record separators, the
/// check for a byte order mark, one name separator or value separator, and the next token, each
/// with the whitespace before it.
pub const decoder_steps_max = 4;

/// The tokens `TextReader` takes ahead through claim J10's loop and hands out one a call
/// (decision 76): 64 items of 24 octets, 1.5 KiB of the reader, which a caller may copy by value.
/// With 16, the loop's start and end each 16 tokens left `next` behind serde_json on qlog's
/// records on the N2.
pub const reader_queue_len = 64;

/// The fewest bytes that one more value adds to a text (RFC 8259 §4 and §5): a digit and a comma, or
/// two brackets. `node_count_max` counts with it (decision 108).
pub const value_len_min = 2;

/// The bytes of a line that one pass of `Decoder.decode_batch` searches for the line feed, and gives
/// to claim J10's loop (`Framing.lines`). A call keeps no place of the line feed for the next one, so
/// a search of the whole line at each call would take time quadratic in the line's length.
pub const line_window_len = 512;

comptime {
    assert(depth_max % @bitSizeOf(u8) == 0);
    assert(vector_len >= utf8_len_max);
    // The width is SSE2's and NEON's on every target, never the target's own (decision 27), and
    // every x86-64 and aarch64 CPU has one of the two.
    assert(vector_len * @bitSizeOf(u8) == 128);
    if (builtin.cpu.arch == .x86_64 or builtin.cpu.arch == .aarch64) assert(vectors);
    assert(escape_letters.len == escaped_characters.len);
    // A look comes no sooner than the shortest stretch and no later than the longest.
    assert(escape_look_len_first >= escape_look_len_min and escape_look_len_max >= escape_look_len_first);
    assert(control_max + 1 == unescaped_min);
    assert(hex_digits_lower.len == 1 << nibble_bits);
    assert(literal_true.len <= literal_len_max and literal_null.len <= literal_len_max);
    assert(escape_len_max <= pending_len_max);
    // The copies of `indent_piece_len` spaces reach the longest indent, with none left over.
    assert(indent_pieces_max * indent_piece_len == indent_len_max);
    // A character of `Encoder.character` goes into `pending` whole, as one of its escapes does.
    assert(utf8_len_max <= pending_len_max);
    assert(c1_second_max - non_ascii_min + 1 == 32);
    assert(std.math.maxInt(u64) / std.math.pow(u64, 10, unsigned_digits_max - 1) < 10);
    assert(std.math.pow(u64, 10, fraction_digits_max) - 1 <= std.math.maxInt(u64));
    assert(lead_marks.len == utf8_len_max + 1);
    assert(hex_digits_per_octet * nibble_bits == @bitSizeOf(u8));
    assert(high_surrogate_min + (1 << surrogate_bits) == low_surrogate_min);
}
