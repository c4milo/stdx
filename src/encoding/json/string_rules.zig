//! What a string's content says, for the proofs of its readers (decision 97 as amended): RFC 8259 §7 and
//! RFC 3629 §4 a second time. It reads a whole text at once and holds no state, where the decoder keeps a
//! state between two bytes and its fast path reads two escapes in one word. No code of the module uses it.
const json = @import("json");

const Error = json.DecodeError;

/// The numbers of the RFCs, and no constant of the module, so that a wrong one there fails.
pub const rfc = struct {
    pub const record_separator = '\x1e';
    pub const line_feed = '\n';
    pub const first_unescaped = ' ';
    pub const first_non_ascii = '\x80';
    pub const surrogates = 0xd800;
    pub const low_surrogates = 0xdc00;
    pub const after_surrogates = 0xe000;
    pub const first_supplementary = 0x10000;
    /// The low surrogates that can follow one high surrogate.
    const units_of_a_high_surrogate = 0x400;
    const first_of_two_bytes = 0x80;
    const first_of_three_bytes = 0x800;
    /// The values that a byte after the first one of a character holds.
    const tail_values = 64;
};

/// The bytes of the longest character of UTF-8, and of each shorter one with a mark in its first byte.
pub const character_len_max = 4;
const three_bytes = 3;
const two_bytes = 2;

/// The bytes of a letter's escape, of a `\u` escape and its digits, and of a surrogate pair's two.
const letter_escape_len = 2;
const digits_len = 4;
pub const unicode_escape_len = 6;
/// The longest item is a surrogate pair.
pub const item_len_max = 12;

const hexadecimal = 16;
const first_letter_value = 10;

/// One item of a string's content: its bytes in the text, and what the string holds for it.
pub const Item = union(enum) {
    /// A character that the string holds as the text writes it.
    character: usize,
    escape: struct { len: usize, code_point: u21 },
    /// The quotation mark that ends the string.
    end,
};

/// The item that starts `text`, which is not empty, or null when `text` cuts it.
pub fn item_of(text: []const u8, framing: json.Framing) Error!?Item {
    if (text[0] == '"') return .end;
    if (text[0] == '\\') return escape_of(text);
    if (text[0] >= rfc.first_unescaped) return character_of(text);
    const ends_text = switch (framing) {
        .text => false,
        .sequence => text[0] == rfc.record_separator,
        .lines => text[0] == rfc.line_feed,
    };
    // RFC 7464 §2.1: a record separator ends a text, as a line feed ends a line. RFC 8259 §7: a string
    // escapes each control character.
    return if (ends_text) error.IncompleteText else error.ControlCharacterInString;
}

/// The character that starts `text` as RFC 3629 §4 lists them.
fn character_of(text: []const u8) Error!?Item {
    const first = text[0];
    if (first < rfc.first_non_ascii) return .{ .character = 1 };
    const len: usize = switch (first) {
        '\xc2'...'\xdf' => two_bytes,
        '\xe0'...'\xef' => three_bytes,
        '\xf0'...'\xf4' => character_len_max,
        // RFC 3629 §4: no character starts with another byte.
        else => return error.InvalidUtf8,
    };
    for (1..character_len_max) |place| {
        if (place == len) break;
        if (place == text.len) return null;
        // RFC 3629 §4: each byte after the first has its range.
        if (!can_follow(first, place, text[place])) return error.InvalidUtf8;
    }
    return .{ .character = len };
}

/// Whether `byte` can lie at `place` of a character that starts with `first`. The second byte of four of
/// the first bytes has a shorter range, which leaves out long forms, surrogates and what is past U+10FFFF.
fn can_follow(first: u8, place: usize, byte: u8) bool {
    const lowest: u8 = if (place > 1) '\x80' else switch (first) {
        '\xe0' => '\xa0',
        '\xf0' => '\x90',
        else => '\x80',
    };
    const highest: u8 = if (place > 1) '\xbf' else switch (first) {
        '\xed' => '\x9f',
        '\xf4' => '\x8f',
        else => '\xbf',
    };
    return byte >= lowest and byte <= highest;
}

/// The escape that starts `text` (RFC 8259 §7).
fn escape_of(text: []const u8) Error!?Item {
    if (text.len < letter_escape_len) return null;
    const letter: u21 = switch (text[1]) {
        '"', '\\', '/' => text[1],
        'b' => '\x08',
        'f' => '\x0c',
        'n' => '\n',
        'r' => '\r',
        't' => '\t',
        'u' => return unicode_of(text),
        // RFC 8259 §7: these letters alone follow a reverse solidus.
        else => return error.InvalidEscape,
    };
    return .{ .escape = .{ .len = letter_escape_len, .code_point = letter } };
}

/// The `\u` escape that starts `text`, or the two of a surrogate pair.
fn unicode_of(text: []const u8) Error!?Item {
    const unit = try unit_of(text[letter_escape_len..]) orelse return null;
    if (unit < rfc.surrogates or unit >= rfc.after_surrogates) return .{ .escape = .{ .len = unicode_escape_len, .code_point = unit } };
    // RFC 8259 §8.2: a low surrogate with no high one before it names no character.
    if (unit >= rfc.low_surrogates) return error.LoneSurrogate;
    for ("\\u", unicode_escape_len..) |byte, place| {
        if (place == text.len) return null;
        // RFC 8259 §8.2: a high surrogate that no other escape follows names no character.
        if (text[place] != byte) return error.LoneSurrogate;
    }
    const low = try unit_of(text[unicode_escape_len + letter_escape_len ..]) orelse return null;
    // RFC 8259 §8.2: a high surrogate that no low one follows names no character.
    if (low < rfc.low_surrogates or low >= rfc.after_surrogates) return error.LoneSurrogate;
    const high_part = (@as(u21, unit) - rfc.surrogates) * rfc.units_of_a_high_surrogate;
    return .{ .escape = .{ .len = item_len_max, .code_point = rfc.first_supplementary + high_part + (low - rfc.low_surrogates) } };
}

/// The number that four hexadecimal digits write at the start of `text`, or null when `text` cuts them.
pub fn unit_of(text: []const u8) Error!?u16 {
    var unit: u16 = 0;
    for (0..digits_len) |place| {
        if (place >= text.len) return null;
        // RFC 8259 §7: `\u` is followed by four hexadecimal digits.
        unit = unit * hexadecimal + (digit_of(text[place]) orelse return error.InvalidEscape);
    }
    return unit;
}

pub fn digit_of(byte: u8) ?u8 {
    if (byte >= '0' and byte <= '9') return byte - '0';
    if (byte >= 'a' and byte <= 'f') return byte - 'a' + first_letter_value;
    if (byte >= 'A' and byte <= 'F') return byte - 'A' + first_letter_value;
    return null;
}

/// Writes `code_point` as RFC 3629 §3 does, and returns the length.
pub fn encode(code_point: u21, output: []u8) usize {
    if (code_point < rfc.first_of_two_bytes) {
        output[0] = @intCast(code_point);
        return 1;
    }
    const is_short = code_point < rfc.first_of_three_bytes;
    const len: usize = if (is_short) two_bytes else if (code_point < rfc.first_supplementary) three_bytes else character_len_max;
    const mark: u8 = if (is_short) '\xc0' else if (code_point < rfc.first_supplementary) '\xe0' else '\xf0';
    var rest = code_point;
    for (1..character_len_max) |from_end| {
        if (from_end == len) break;
        output[len - from_end] = '\x80' | @as(u8, @intCast(rest % rfc.tail_values));
        rest /= rfc.tail_values;
    }
    output[0] = mark | @as(u8, @intCast(rest));
    return len;
}
