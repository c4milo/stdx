//! The limits and the sizes of the `xml` module (decision 109).

const std = @import("std");
const assert = std.debug.assert;
const utf8 = @import("utf8");

/// The bytes that a scan reads at a time: one register of the baseline of x86-64 and of aarch64.
pub const block_len = 16;

/// The bits of NEON's word that stand for one lane of a block.
pub const nibble_bits = 4;

/// The bit that tells a lowercase ASCII letter from its capital.
pub const lowercase_bit = 0x20;

/// The first byte that is not ASCII.
pub const non_ascii_min = utf8.constants.non_ascii_min;

/// The bytes that the check of a document's characters takes at a time. They fit in the L1 data
/// cache of the CPUs that stdx measures. So the check of the control characters finds the bytes that the check of
/// UTF-8 loaded.
pub const checked_len = 16 * 1024;

/// The bytes of `Memory.input` for each byte of the longest token that it always holds. The parser moves
/// its unread bytes to the front of the buffer in two cases. The buffer is full, or at least as many read bytes come
/// before them.
pub const input_len_per_token_byte = 2;

/// The fewest bytes of `Memory.input` for a document that the parser copies.
pub const input_len_min = 64;

/// The bytes of a UTF-16 code unit, and of a pair of surrogates (RFC 2781 §2).
pub const utf16_unit_len = 2;
pub const utf16_pair_len = 4;

/// The most bytes of one character in UTF-8 (RFC 3629 §3).
pub const character_len_max = utf8.constants.utf8_len_max;

/// The code units that are no characters by themselves: the first halves of pairs, and then the second ones
/// (RFC 2781 §2.1).
pub const high_surrogate_min = utf8.constants.surrogate_min;
pub const low_surrogate_min = 0xDC00;
pub const surrogate_max = utf8.constants.surrogate_max;

/// The last code point.
pub const code_point_max = utf8.constants.code_point_max;

/// The two code points of the Basic Multilingual Plane above U+FFFD that no document may hold (XML §2.2).
pub const noncharacter_min = 0xFFFE;
pub const noncharacter_max = 0xFFFF;

/// The control characters after ASCII's first ones, from U+007F to U+009F, and LINE SEPARATOR. XML 1.1 restricts these
/// control characters except U+0085. It reads U+0085 and LINE SEPARATOR as a line feed (XML 1.1 §2.2, §2.11).
pub const delete = 0x7F;
pub const c1_last = 0x9F;
pub const line_separator = 0x2028;

/// A range of characters.
pub const CodePointRange = struct { first: u21, last: u21 };

/// The characters that may start a name (XML §2.3, production 4).
pub const name_start_ranges = [_]CodePointRange{
    .{ .first = 'a', .last = 'z' },
    .{ .first = 'A', .last = 'Z' },
    .{ .first = ':', .last = ':' },
    .{ .first = '_', .last = '_' },
    .{ .first = 0xC0, .last = 0xD6 },
    .{ .first = 0xD8, .last = 0xF6 },
    .{ .first = 0xF8, .last = 0x2FF },
    .{ .first = 0x370, .last = 0x37D },
    .{ .first = 0x37F, .last = 0x1FFF },
    .{ .first = 0x200C, .last = 0x200D },
    .{ .first = 0x2070, .last = 0x218F },
    .{ .first = 0x2C00, .last = 0x2FEF },
    .{ .first = 0x3001, .last = 0xD7FF },
    .{ .first = 0xF900, .last = 0xFDCF },
    .{ .first = 0xFDF0, .last = 0xFFFD },
    .{ .first = 0x10000, .last = 0xEFFFF },
};

/// The others that a name may hold after its first character (XML §2.3, production 4a).
pub const name_ranges = [_]CodePointRange{
    .{ .first = '0', .last = '9' },
    .{ .first = '-', .last = '.' },
    .{ .first = 0xB7, .last = 0xB7 },
    .{ .first = 0x300, .last = 0x36F },
    .{ .first = 0x203F, .last = 0x2040 },
};

/// The bases of a character reference (XML §4.1).
pub const decimal = 10;
pub const hexadecimal = 16;

/// The most entities that may be open inside each other.
pub const entity_depth_max = 32;

/// The most parentheses that may be open in a content model (XML §3.2.1).
pub const content_model_depth_max = 256;

/// The bytes that the entities and the default attributes of one document may add to it, unless the caller chooses
/// otherwise. A document of a kilobyte can name entities that expand to gigabytes.
pub const entity_bytes_max_default = 8 * 1024 * 1024;

/// The most fields of a struct that `ValueDecoder` fills or `ValueEncoder` writes. Each one keeps a bit for each field.
pub const value_fields_max = 128;

/// The branches that the compiler may take to make the table of a type. It compares each pair of names,
/// and checks each character of them.
pub const value_type_branch_quota = 1_000_000;

/// The structs and the lists that `ValueEncoder` can be inside at once.
pub const value_depth_max = 64;

/// The most bits of an integer in a value.
pub const value_integer_bits_max = 128;
/// The most bytes of the text of such an integer: the digits of the least `i128`, and its sign.
pub const value_integer_len_max = std.fmt.count("{d}", .{std.math.minInt(i128)});

/// The namespace of the prefix `xml`, and that of `xmlns` (XML Names §3).
pub const xml_namespace = "http://www.w3.org/XML/1998/namespace";
pub const xmlns_namespace = "http://www.w3.org/2000/xmlns/";

/// What `Limits` holds unless the caller chooses otherwise.
pub const token_len_default = 16 * 1024;
pub const depth_default = 256;
pub const attributes_default = 256;
pub const namespaces_default = 64;
pub const names_len_default = 16 * 1024;
pub const decoded_text_len_default = 16 * 1024;
pub const declarations_default = 256;
pub const declarations_len_default = 16 * 1024;

comptime {
    assert(std.math.isPowerOfTwo(block_len));
    assert(checked_len > character_len_max);
    // A character always fits in an empty input.
    assert(input_len_min >= character_len_max);
}
