//! An independent reader of decision 94's logfmt grammar, written from its ABNF and not from
//! logfmt.zig. It reads a record back to its pairs, and turns each escape back into its character.
//! It refuses a record outside the grammar, so a record that it reads holds one line feed, its last
//! byte, and no control character but that one (invariant 22).

const std = @import("std");
const testing = std.testing;

/// The most pairs, and the most bytes of the values, that one record of these tests holds.
pub const pairs_max = 32;
pub const values_len_max = 16384;

pub const Pair = struct {
    name: []const u8,
    /// The value with each escape turned back into its character, or null for the bare `null`.
    /// A pair with no value holds the empty string.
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
/// it, and the C1 controls end at U+009F. U+FFFD goes out only as an escape.
const space = 0x20;
const tilde = 0x7e;
const del = 0x7f;
const non_ascii_min = 0x80;
const c1_max = 0x9f;
const replacement = 0xfffd;

/// The base of `hex`, the value of its first letter, and the digits of `"u" 4hex`.
const hex_base = 16;
const hex_letter_value = 10;
const u_escape_digits = 4;

/// The most bytes of one UTF-8 character (RFC 3629 §3).
const utf8_len_max = 4;

/// `name-char = %x21 / %x23-3C / %x3E-5B / %x5D-7E`: a visible ASCII byte, but DQUOTE, "=" and
/// "\".
fn is_name_char(byte: u8) bool {
    return byte > space and byte <= tilde and byte != '"' and byte != '=' and byte != '\\';
}

/// `record = [pair *(SP pair)] LF`.
pub fn parse(record: []const u8, parsed: *Parsed) Error!void {
    parsed.* = .{};
    if (record.len == 0 or record[record.len - 1] != '\n') return error.TestNotARecord;
    const body = record[0 .. record.len - 1];
    if (body.len == 0) return;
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

/// `pair = name "=" [value]`, and `name = 1*name-char`.
fn parse_pair(body: []const u8, start: usize, parsed: *Parsed) Error!usize {
    var at = start;
    while (at < body.len and is_name_char(body[at])) at += 1;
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
    const read = parsed.values[value_start..parsed.values_len];
    // The bare value `null` is null; the quoted one is the string.
    const is_null = std.mem.eql(u8, body[at..end], "null");
    parsed.pairs[parsed.count] = .{ .name = name, .value = if (is_null) null else read };
    parsed.count += 1;
    return end;
}

/// `bare = 1*bare-char`, and `bare-char = %x21 / %x23-3C / %x3E-7E / text-2 / UTF8-3 / UTF8-4`,
/// but U+FFFD.
fn parse_bare(body: []const u8, start: usize, parsed: *Parsed) Error!usize {
    var at = start;
    for (0..body.len) |_| {
        if (at == body.len or body[at] == ' ') break;
        if (body[at] == '"' or body[at] == '=') return error.TestNotARecord;
        at = try parse_character(body, at, parsed);
    }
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
            else => at = try parse_character(body, at, parsed),
        }
    }
    return error.TestNotARecord;
}

/// `escape = "\" (DQUOTE / "\" / "n" / "r" / "t" / "u" 4hex)`, from the byte after "\".
fn parse_escape(body: []const u8, start: usize, parsed: *Parsed) Error!usize {
    if (start == body.len) return error.TestNotARecord;
    const simple: u8 = switch (body[start]) {
        '"' => '"',
        '\\' => '\\',
        'n' => '\n',
        'r' => '\r',
        't' => '\t',
        'u' => return parse_u_escape(body, start + 1, parsed),
        else => return error.TestNotARecord,
    };
    try keep(parsed, &.{simple});
    return start + 1;
}

/// `4hex`, after "\u": the code point's UTF-8 goes into the value. A surrogate is no character.
fn parse_u_escape(body: []const u8, start: usize, parsed: *Parsed) Error!usize {
    if (body.len - start < u_escape_digits) return error.TestNotARecord;
    var code_point: u21 = 0;
    for (body[start..][0..u_escape_digits]) |digit| {
        code_point = code_point * hex_base + (hex_digit(digit) orelse return error.TestNotARecord);
    }
    var character: [utf8_len_max]u8 = undefined;
    const len = std.unicode.utf8Encode(code_point, &character) catch return error.TestNotARecord;
    try keep(parsed, character[0..len]);
    return start + u_escape_digits;
}

/// `hex = DIGIT / %x61-66`: lowercase alone.
fn hex_digit(byte: u8) ?u8 {
    return switch (byte) {
        '0'...'9' => byte - '0',
        'a'...'f' => byte - 'a' + hex_letter_value,
        else => null,
    };
}

/// `plain = %x20-21 / %x23-5B / %x5D-7E / text-2 / UTF8-3 / UTF8-4`, but U+FFFD: an ASCII byte
/// but a control, or a character of RFC 3629 §4 but a C1 control and U+FFFD. `parse_bare` and
/// `parse_quoted` refuse DQUOTE, SP, "=" and "\" where their rules leave them out.
fn parse_character(body: []const u8, start: usize, parsed: *Parsed) Error!usize {
    const byte = body[start];
    if (byte < non_ascii_min) {
        if (byte < space or byte == del) return error.TestNotARecord;
        try keep(parsed, &.{byte});
        return start + 1;
    }
    const len = std.unicode.utf8ByteSequenceLength(byte) catch return error.TestNotARecord;
    if (body.len - start < len) return error.TestNotARecord;
    const character = body[start..][0..len];
    const code_point = std.unicode.utf8Decode(character) catch return error.TestNotARecord;
    if (code_point <= c1_max or code_point == replacement) return error.TestNotARecord;
    try keep(parsed, character);
    return start + len;
}

fn keep(parsed: *Parsed, bytes: []const u8) Error!void {
    if (values_len_max - parsed.values_len < bytes.len) return error.TestNotARecord;
    @memcpy(parsed.values[parsed.values_len..][0..bytes.len], bytes);
    parsed.values_len += bytes.len;
}

/// The most items of a list that these tests read.
pub const items_max = 32;

/// A list, read back from a value. Each item's bytes sit in `values`.
pub const List = struct {
    items: [items_max][]const u8 = undefined,
    count: usize = 0,
    values: [values_len_max]u8 = undefined,
    values_len: usize = 0,

    pub fn slice(self: *const List) []const []const u8 {
        return self.items[0..self.count];
    }
};

/// A list, read from the bytes of a value: `"[" [item *("," item)] "]"`, where an item is `quoted`
/// or a `bare` with no ",", "[" or "]" (design §8 step 47, part 9). A bare item `null`
/// would read as null, which no item is, so the reader refuses it.
pub fn parse_list(text: []const u8, list: *List) Error!void {
    list.* = .{};
    if (text.len < "[]".len or text[0] != '[' or text[text.len - 1] != ']') return error.TestNotARecord;
    const inside = text[1 .. text.len - 1];
    if (inside.len == 0) return;
    // An item reads into a `Parsed`, whose values the escapes of a pair fill.
    var parsed: Parsed = .{};
    var at: usize = 0;
    // Each item takes one byte or more, and each "," one more.
    for (0..inside.len) |_| {
        if (list.count == items_max) return error.TestNotARecord;
        const start = parsed.values_len;
        at = try parse_item(inside, at, &parsed);
        const item = parsed.values[start..parsed.values_len];
        @memcpy(list.values[list.values_len..][0..item.len], item);
        list.items[list.count] = list.values[list.values_len..][0..item.len];
        list.values_len += item.len;
        list.count += 1;
        if (at == inside.len) return;
        if (inside[at] != ',') return error.TestNotARecord;
        at += 1;
    }
    return error.TestNotARecord;
}

/// One item of a list, from `start`: `quoted`, or a bare item up to the next ",".
fn parse_item(inside: []const u8, start: usize, parsed: *Parsed) Error!usize {
    if (start == inside.len) return error.TestNotARecord;
    if (inside[start] == '"') return parse_quoted(inside, start + 1, parsed);
    var at = start;
    for (0..inside.len) |_| {
        if (at == inside.len or inside[at] == ',') break;
        switch (inside[at]) {
            '"', '=', '[', ']', ' ' => return error.TestNotARecord,
            else => at = try parse_character(inside, at, parsed),
        }
    }
    if (at == start or std.mem.eql(u8, inside[start..at], "null")) return error.TestNotARecord;
    return at;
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
    try expect_refused(" \n");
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
    try expect_refused("a=\"\\u00AB\"\n");
    try expect_refused("a=\"\\x00\"\n");
    try expect_refused("a=\"\\q\"\n");
    try expect_refused("a=x=y\n");
    try expect_refused("a=\"x\"y\n");
    try expect_refused("a=x\"y\n");
    try expect_refused("a=\xc2\x85\n");
    try expect_refused("a=\xef\xbf\xbd\n");
    try expect_refused("a=\"\xef\xbf\xbd\"\n");
    try expect_refused("a=\"\\ud800\"\n");
    try expect_refused("a=\"\\u00f\"\n");
    try expect_refused("a\\b=1\n");
    try expect_refused("a=\t\n");
}

test "the reader reads each pair, and turns each escape back into its character" {
    var parsed: Parsed = .{};
    try parse("a=1 b= c=\"x \\\"\\\\\\n\\r\\t\\u0000\\u009f\\ufffd\xc2\xa0\" d=\"\" e=null f=\"null\" g=a\\b\xc2\xa0\n", &parsed);
    const pairs = parsed.slice();
    try testing.expectEqual(7, pairs.len);
    try testing.expectEqualStrings("a", pairs[0].name);
    try testing.expectEqualStrings("1", pairs[0].value.?);
    try testing.expectEqualStrings("", pairs[1].value.?);
    try testing.expectEqualStrings("x \"\\\n\r\t\x00\xc2\x9f\xef\xbf\xbd\xc2\xa0", pairs[2].value.?);
    try testing.expectEqualStrings("", pairs[3].value.?);
    try testing.expectEqual(null, pairs[4].value);
    try testing.expectEqualStrings("null", pairs[5].value.?);
    try testing.expectEqualStrings("a\\b\xc2\xa0", pairs[6].value.?);
}

fn expect_list(expected: []const []const u8, text: []const u8) !void {
    var list: List = .{};
    try parse_list(text, &list);
    try testing.expectEqual(expected.len, list.count);
    for (expected, list.slice()) |want, item| try testing.expectEqualStrings(want, item);
}

test "the reader reads a list back to its items, and refuses each text outside the list's rule" {
    try expect_list(&.{ "flour", "brown sugar", "a,b", "", "null", "a\\b" }, "[flour,\"brown sugar\",\"a,b\",\"\",\"null\",a\\b]");
    try expect_list(&.{}, "[]");
    try expect_list(&.{"\n\x00\u{fffd}"}, "[\"\\n\\u0000\\ufffd\"]");
    try expect_list(&.{"..."}, "[...]");
    inline for (.{ "", "[", "]", "flour", "[a,]", "[,a]", "[a,,b]", "[a b]", "[[a]]", "[a]b]", "[null]", "[\"a\"b]", "[a=b]", "[\"a]" }) |text| {
        var list: List = .{};
        try testing.expectError(error.TestNotARecord, parse_list(text, &list));
    }
}

test "the reader reads an empty record" {
    var parsed: Parsed = .{};
    try parse("\n", &parsed);
    try testing.expectEqual(0, parsed.count);
}
