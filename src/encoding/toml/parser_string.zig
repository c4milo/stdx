//! The parser's strings and keys (TOML §String, §Keys). The bytes of a string with no escape stay in
//! the document. The bytes of one with an escape go to the parser's text.

const std = @import("std");
const assert = std.debug.assert;
const utf8 = @import("utf8");
const constants = @import("constants.zig");
const key_index = @import("key_index.zig");
const node_file = @import("node.zig");
const parser_file = @import("parser.zig");
const scan = @import("scan.zig");
const Form = scan.Form;
const Error = parser_file.Error;
const Parser = parser_file.Parser;
const narrow = node_file.narrow;

pub const String = struct {
    span: node_file.Span,
    unescaped: bool,
    /// The byte after the closing quote.
    end: usize,
};

/// A part of a key, as the parser read it (TOML §Keys).
pub const Key = struct {
    span: node_file.Span,
    hash: key_index.KeyHash,
    /// Where the key starts in the document.
    at: u32,
    unescaped: bool,

    /// The bare key that is the first `len` bytes of `block`, which starts at `at`.
    pub inline fn of_block(seed: u64, block: scan.Block, at: usize, len: usize) Key {
        return .{
            .span = .{ .start = narrow(at), .len = narrow(len) },
            .hash = key_index.short_hash(seed, scan.first_bytes(block, len), len),
            .at = narrow(at),
            .unescaped = false,
        };
    }
};

pub const Part = struct { key: Key, end: usize };

/// Reads one part of a key: bare, or between quotes (TOML §Keys).
pub inline fn read_key(parser: *Parser, at: usize) Error!Part {
    const block = scan.load(parser.source, at);
    const len = scan.bare_len(block);
    if (len == 0) {
        if (short_string_key(parser, at)) |part| return part;
    }
    if (len == 0 or len == constants.block_len) {
        const part = try read_other_key(parser, at, len);
        // Each field on its own: the CPU then takes each one from the store that wrote it.
        return .{ .key = .{
            .span = .{ .start = part.key.span.start, .len = part.key.span.len },
            .hash = .{ .value = part.key.hash.value },
            .at = part.key.at,
            .unescaped = part.key.unescaped,
        }, .end = part.end };
    }
    return .{ .key = .of_block(parser.seed, block, at, len), .end = at + len };
}

/// Reads a key between double quotes that is shorter than a block and holds no escape and no tab.
pub inline fn short_string_key(parser: *Parser, at: usize) ?Part {
    const source = parser.source;
    if (scan.byte_at(source, at) != '"') return null;
    const start = at + 1;
    const block = scan.load(source, start);
    const len = scan.plain_len(block, '"', .line);
    if (len == constants.block_len or scan.byte_at(source, start + len) != '"') return null;
    var key: Key = .of_block(parser.seed, block, start, len);
    key.at = narrow(at);
    return .{ .key = key, .end = start + len + 1 };
}

/// Reads a bare key of a block or more.
pub inline fn read_long_key(seed: u64, source: []const u8, start: usize) Part {
    var long: key_index.LongHash = .{ .value = seed };
    var at = start;
    while (at < source.len) {
        const block = scan.load(source, at);
        const len = scan.bare_len(block);
        if (len > 0) long.add(scan.first_bytes(block, len));
        at += len;
        if (len < constants.block_len) break;
    }
    return .{ .key = .{
        .span = .{ .start = narrow(start), .len = narrow(at - start) },
        .hash = long.finish(at - start),
        .at = narrow(start),
        .unescaped = false,
    }, .end = at };
}

/// Reads a bare key of a block or more, or a key between quotes.
noinline fn read_other_key(parser: *Parser, at: usize, bare_len: usize) Error!Part {
    return if (bare_len == 0) read_key_string(parser, at) else read_long_key(parser.seed, parser.source, at);
}

/// Reads a key between quotes, which is a string of one line (TOML §Keys).
fn read_key_string(parser: *Parser, at: usize) Error!Part {
    const string: String = switch (scan.byte_at(parser.source, at)) {
        '"' => try read_text(parser, at + 1, '"', .line),
        '\'' => try read_text(parser, at + 1, '\'', .line),
        else => return parser.refuse(at, error.InvalidKey), // TOML §Keys: a bare key is not empty
    };
    const known = parser.sources();
    const source = if (string.unescaped) known.text else known.document;
    return .{ .key = .{
        .span = string.span,
        .hash = key_index.hash(parser.seed, source[string.span.start..][0..string.span.len]),
        .at = narrow(at),
        .unescaped = string.unescaped,
    }, .end = string.end };
}

/// Reads the string whose opening quote stands at `at`.
pub fn read(parser: *Parser, at: usize, comptime quote: u8) Error!String {
    const start = at + 1;
    const opens_lines = scan.byte_at(parser.source, start) == quote and scan.byte_at(parser.source, start + 1) == quote;
    if (!opens_lines) return read_text(parser, start, quote, .line);
    // TOML §String: "A newline immediately following the opening delimiter will be trimmed."
    var content = start + constants.quotes_len - 1;
    if (scan.byte_at(parser.source, content) == '\r' and scan.byte_at(parser.source, content + 1) == '\n') content += 1;
    if (scan.byte_at(parser.source, content) == '\n') content += 1;
    return read_text(parser, content, quote, .lines);
}

/// The parts of a string that has escapes, as they go to the parser's text.
const Pieces = struct {
    text_start: u32,
    /// Where the bytes start that no piece holds yet.
    run_start: usize,
    unescaped: bool = false,

    fn finish(self: *Pieces, parser: *Parser, start: usize, content_end: usize, end: usize) Error!String {
        if (!self.unescaped) {
            return .{ .span = .{ .start = narrow(start), .len = narrow(content_end - start) }, .unescaped = false, .end = end };
        }
        try append(parser, self.run_start, parser.source[self.run_start..content_end]);
        return .{ .span = .{ .start = self.text_start, .len = parser.text_len - self.text_start }, .unescaped = true, .end = end };
    }
};

/// Reads the rest of a string, from `start`, its first byte.
fn read_text(parser: *Parser, start: usize, comptime quote: u8, comptime form: Form) Error!String {
    const source = parser.source;
    var pieces: Pieces = .{ .text_start = parser.text_len, .run_start = start };
    var at = start;
    while (at < source.len) {
        at = scan.plain_end(source, at, quote, form);
        switch (scan.byte_at(source, at)) {
            '\t' => at += 1,
            quote => {
                const closing = if (form == .line) 1 else constants.quotes_len;
                const quotes = quotes_len(source, at, quote, form);
                if (quotes >= closing) return pieces.finish(parser, start, at + quotes - closing, at + quotes);
                at += quotes;
            },
            // A string between apostrophes has no escapes, so there a backslash is plain.
            '\\' => {
                try append(parser, at, source[pieces.run_start..at]);
                pieces.unescaped = true;
                at = try unescape(parser, at, form);
                pieces.run_start = at;
            },
            '\r' => if (form == .lines) {
                at = try parser.carriage_return_end(at);
            } else return refuse_text(parser, at),
            else => return refuse_text(parser, at),
        }
    }
    return refuse_text(parser, at);
}

fn refuse_text(parser: *Parser, at: usize) Error {
    const source = parser.source;
    const byte = scan.byte_at(source, at);
    const ended = at >= source.len or byte == '\n' or byte == '\r';
    // TOML §String: a string ends before its line does, and holds no control character but the tab.
    return parser.refuse(at, if (ended) error.UnterminatedString else error.InvalidControlCharacter);
}

/// The quotes that start at `at`, up to the most that may end a string of this form.
inline fn quotes_len(source: []const u8, at: usize, comptime quote: u8, comptime form: Form) usize {
    if (form == .line) return 1;
    for (0..constants.quotes_len_max) |len| {
        if (scan.byte_at(source, at + len) != quote) return len;
    }
    return constants.quotes_len_max;
}

fn append(parser: *Parser, at: usize, bytes: []const u8) Error!void {
    const text = parser.memory.text;
    if (text.len - parser.text_len < bytes.len) return parser.refuse(at, error.NoSpaceLeft);
    @memcpy(text[parser.text_len..][0..bytes.len], bytes);
    parser.text_len += @intCast(bytes.len);
}

/// Reads the escape whose backslash stands at `at`, writes what it stands for, and returns the byte
/// after it (TOML §String).
fn unescape(parser: *Parser, at: usize, comptime form: Form) Error!usize {
    assert(parser.source[at] == '\\');
    const after = at + constants.prefix_len;
    const byte: u8 = switch (scan.byte_at(parser.source, at + 1)) {
        'b' => std.ascii.control_code.bs,
        't' => '\t',
        'n' => '\n',
        'f' => std.ascii.control_code.ff,
        'r' => '\r',
        'e' => std.ascii.control_code.esc,
        '"' => '"',
        '\\' => '\\',
        'x' => return unescape_character(parser, at, constants.escape_byte_digits),
        'u' => return unescape_character(parser, at, constants.escape_short_digits),
        'U' => return unescape_character(parser, at, constants.escape_long_digits),
        ' ', '\t', '\r', '\n' => return if (form == .lines) line_ending_end(parser, at) else parser.refuse(at, error.InvalidEscape),
        else => return parser.refuse(at, error.InvalidEscape), // TOML §String
    };
    try append(parser, at, &.{byte});
    return after;
}

/// Passes a backslash that ends a line, and the spaces and the newlines up to the next character
/// (TOML §String: a "line ending backslash").
fn line_ending_end(parser: *Parser, start: usize) Error!usize {
    const source = parser.source;
    var at = scan.space_end(source, start + 1);
    const newline = scan.byte_at(source, at);
    if (newline != '\n' and newline != '\r') return parser.refuse(start, error.InvalidEscape);
    while (at < source.len) {
        switch (source[at]) {
            ' ', '\t', '\n' => at += 1,
            '\r' => at = try parser.carriage_return_end(at),
            else => break,
        }
    }
    return at;
}

fn unescape_character(parser: *Parser, at: usize, comptime digits: usize) Error!usize {
    const start = at + constants.prefix_len;
    var code_point: u32 = 0;
    for (start..start + digits) |place| {
        const digit = std.fmt.charToDigit(scan.byte_at(parser.source, place), constants.hexadecimal) catch
            return parser.refuse(at, error.InvalidEscape);
        code_point = code_point * constants.hexadecimal + digit;
    }
    const is_surrogate = code_point >= constants.surrogate_min and code_point <= constants.surrogate_max;
    // TOML §String: "The escape codes must be Unicode scalar values."
    if (is_surrogate or code_point > constants.code_point_max) return parser.refuse(at, error.InvalidEscape);
    var bytes: [constants.character_len_max]u8 = undefined;
    const len = utf8.encoded_len(@intCast(code_point));
    utf8.encode(@intCast(code_point), bytes[0..len]);
    try append(parser, at, bytes[0..len]);
    return start + digits;
}
