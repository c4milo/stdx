//! An independent reader of decision 91's logfmt grammar, written from its ABNF and not from
//! logfmt.zig. It reads a record back to its pairs, and turns each escape back into its byte. It
//! refuses a record outside the grammar, so a record that it reads holds one line feed, its last
//! byte, and no control character but that one (invariant 22).

const std = @import("std");
const testing = std.testing;

/// The most pairs, and the most bytes of the values, that one record of these tests holds.
pub const pairs_max = 32;
pub const values_len_max = 16384;

pub const Pair = struct {
    name: []const u8,
    /// The value with each escape turned back into its byte, or null for a pair with no value.
    value: ?[]const u8,
};

/// A record, read back. Each value's bytes sit in `values`.
pub const Parsed = struct {
    pairs: [pairs_max]Pair = undefined,
    count: usize = 0,
    values: [values_len_max]u8 = undefined,
    values_len: usize = 0,

    pub fn slice(self: *const Parsed) []const Pair {
        return self.pairs[0..self.count];
    }
};

/// A record outside the grammar. The name starts `Test`, as each error that fails a test does.
pub const Error = error{TestNotARecord};

/// The bounds of the grammar's ranges: SP to "~" is the visible ASCII and the space, DEL follows
/// it, and the C1 controls end at U+009F.
const space = 0x20;
const tilde = 0x7e;
const del = 0x7f;
const non_ascii_min = 0x80;
const c1_max = 0x9f;

/// The base of `hex`, the value of its first letter, and the bytes of `"x" 2hex`.
const hex_base = 16;
const hex_letter_value = 10;
const hex_escape_len = 3;

/// `bare-char = %x21 / %x23-3C / %x3E-5B / %x5D-7E`: a visible ASCII byte, but DQUOTE, "=" and
/// "\".
fn is_bare_char(byte: u8) bool {
    return byte > space and byte <= tilde and byte != '"' and byte != '=' and byte != '\\';
}

/// `record = pair *(SP pair) LF`.
pub fn parse(record: []const u8, parsed: *Parsed) Error!void {
    parsed.* = .{};
    if (record.len == 0 or record[record.len - 1] != '\n') return error.TestNotARecord;
    const body = record[0 .. record.len - 1];
    var at: usize = 0;
    // Each pair takes two bytes or more: a name's byte and "=".
    for (0..body.len) |_| {
        at = try parse_pair(body, at, parsed);
        if (at == body.len) return;
        if (body[at] != ' ') return error.TestNotARecord;
        at += 1;
    }
    return error.TestNotARecord;
}

/// `pair = name "=" [value]`, and `name = 1*bare-char`.
fn parse_pair(body: []const u8, start: usize, parsed: *Parsed) Error!usize {
    var at = start;
    while (at < body.len and is_bare_char(body[at])) at += 1;
    if (at == start or at == body.len or body[at] != '=') return error.TestNotARecord;
    if (parsed.count == pairs_max) return error.TestNotARecord;
    const name = body[start..at];
    at += 1;
    const value_start = parsed.values_len;
    const end = if (at == body.len or body[at] == ' ')
        at
    else if (body[at] == '"')
        try parse_quoted(body, at + 1, parsed)
    else
        try parse_bare(body, at, parsed);
    const value: ?[]const u8 = if (end == at) null else parsed.values[value_start..parsed.values_len];
    parsed.pairs[parsed.count] = .{ .name = name, .value = value };
    parsed.count += 1;
    return end;
}

/// `bare = 1*bare-char`.
fn parse_bare(body: []const u8, start: usize, parsed: *Parsed) Error!usize {
    var at = start;
    while (at < body.len and is_bare_char(body[at])) : (at += 1) try keep(parsed, body[at]);
    if (at == start) return error.TestNotARecord;
    return at;
}

/// `quoted = DQUOTE *(plain / escape) DQUOTE`, from the byte after the first DQUOTE. It returns
/// the index after the last DQUOTE.
fn parse_quoted(body: []const u8, start: usize, parsed: *Parsed) Error!usize {
    var at = start;
    for (0..body.len) |_| {
        if (at == body.len) return error.TestNotARecord;
        switch (body[at]) {
            '"' => return at + 1,
            '\\' => at = try parse_escape(body, at + 1, parsed),
            else => at = try parse_plain(body, at, parsed),
        }
    }
    return error.TestNotARecord;
}

/// `escape = "\" (DQUOTE / "\" / "n" / "r" / "t" / "x" 2hex)`, from the byte after "\".
fn parse_escape(body: []const u8, start: usize, parsed: *Parsed) Error!usize {
    if (start == body.len) return error.TestNotARecord;
    const simple: ?u8 = switch (body[start]) {
        '"' => '"',
        '\\' => '\\',
        'n' => '\n',
        'r' => '\r',
        't' => '\t',
        'x' => null,
        else => return error.TestNotARecord,
    };
    if (simple) |byte| {
        try keep(parsed, byte);
        return start + 1;
    }
    if (body.len - start < hex_escape_len) return error.TestNotARecord;
    const high = hex_digit(body[start + 1]) orelse return error.TestNotARecord;
    const low = hex_digit(body[start + hex_escape_len - 1]) orelse return error.TestNotARecord;
    try keep(parsed, high * hex_base + low);
    return start + hex_escape_len;
}

/// `hex = DIGIT / %x61-66`: lowercase alone.
fn hex_digit(byte: u8) ?u8 {
    return switch (byte) {
        '0'...'9' => byte - '0',
        'a'...'f' => byte - 'a' + hex_letter_value,
        else => null,
    };
}

/// `plain = %x20-21 / %x23-5B / %x5D-7E / text-2 / UTF8-3 / UTF8-4`: an ASCII byte but a
/// control, or a character of RFC 3629 §4 but a C1 control.
fn parse_plain(body: []const u8, start: usize, parsed: *Parsed) Error!usize {
    const byte = body[start];
    if (byte < non_ascii_min) {
        if (byte < space or byte == del) return error.TestNotARecord;
        try keep(parsed, byte);
        return start + 1;
    }
    const len = std.unicode.utf8ByteSequenceLength(byte) catch return error.TestNotARecord;
    if (body.len - start < len) return error.TestNotARecord;
    const character = body[start..][0..len];
    const code_point = std.unicode.utf8Decode(character) catch return error.TestNotARecord;
    if (code_point <= c1_max) return error.TestNotARecord;
    for (character) |each| try keep(parsed, each);
    return start + len;
}

fn keep(parsed: *Parsed, byte: u8) Error!void {
    if (parsed.values_len == values_len_max) return error.TestNotARecord;
    parsed.values[parsed.values_len] = byte;
    parsed.values_len += 1;
}

// The reader's own tests.

fn expect_refused(record: []const u8) !void {
    var parsed: Parsed = .{};
    try testing.expectError(error.TestNotARecord, parse(record, &parsed));
}

test "the reader refuses each record outside the grammar" {
    try expect_refused("");
    try expect_refused("a=1");
    try expect_refused("a=1\n\n");
    try expect_refused("=1\n");
    try expect_refused("a\n");
    try expect_refused("a=1 \n");
    try expect_refused("a=1  b=2\n");
    try expect_refused("a=\"x\n");
    try expect_refused("a=\"x\ny\"\n");
    try expect_refused("a=\"\x1b\"\n");
    try expect_refused("a=\"\x7f\"\n");
    try expect_refused("a=\"\xc2\x9b\"\n");
    try expect_refused("a=\"\xc2\x80\"\n");
    try expect_refused("a=\"\xc2\x9f\"\n");
    try expect_refused("a=\"\xff\"\n");
    try expect_refused("a=\"\xed\xa0\x80\"\n");
    try expect_refused("a=\"\\xAB\"\n");
    try expect_refused("a=\"\\q\"\n");
    try expect_refused("a=x=y\n");
    try expect_refused("a=\"x\"y\n");
}

test "the reader reads each pair, and turns each escape back into its byte" {
    var parsed: Parsed = .{};
    try parse("a=1 b= c=\"x \\\"\\\\\\n\\r\\t\\x00\\xff\xc2\xa0\" d=\"\"\n", &parsed);
    const pairs = parsed.slice();
    try testing.expectEqual(4, pairs.len);
    try testing.expectEqualStrings("a", pairs[0].name);
    try testing.expectEqualStrings("1", pairs[0].value.?);
    try testing.expectEqual(null, pairs[1].value);
    try testing.expectEqualStrings("x \"\\\n\r\t\x00\xff\xc2\xa0", pairs[2].value.?);
    try testing.expectEqualStrings("", pairs[3].value.?);
}
