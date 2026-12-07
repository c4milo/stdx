//! An independent writer of decision 94's **Text**, written from its rules and not from text.zig
//! or record_text.zig. It reads characters with std.unicode, and finds a printable character in
//! the five groups that decision 94 names: L, M, N, P and S. The fuzz property builds the text
//! record that it expects with it. A reader cannot read back each text value, because a backslash
//! goes out as it is, so the property compares whole records.

const std = @import("std");
const testing = std.testing;
const unicode = @import("unicode");
const constants = @import("constants.zig");

/// The groups of the general categories whose characters are printable, and U+0020 is too.
const printable_groups = [_][]const u8{ "L", "M", "N", "P", "S" };

/// The control characters that take a letter's escape, and their letters.
const letter_escapes = [_]struct { u8, u8 }{
    .{ '\x07', 'a' }, .{ '\x08', 'b' }, .{ '\t', 't' }, .{ '\n', 'n' },
    .{ '\x0b', 'v' }, .{ '\x0c', 'f' }, .{ '\r', 'r' },
};

/// The bytes of the longest escape: `\U` and eight digits.
const escape_len_max = 10;

/// The last code point that `\u` and four digits write, and U+FFFD.
const u_escape_max = 0xffff;
const replacement = 0xfffd;

/// What the escapes of text do with DQUOTE: a value in quotes escapes it, and a line of a block
/// keeps it.
const Quote = enum { escaped, kept };

/// A record that the oracle builds, one part at a time.
pub const Record = struct {
    bytes: [constants.record_len_max]u8 = undefined,
    len: usize = 0,

    pub fn written(record: *const Record) []const u8 {
        return record.bytes[0..record.len];
    }

    pub fn append(record: *Record, bytes: []const u8) void {
        @memcpy(record.bytes[record.len..][0..bytes.len], bytes);
        record.len += bytes.len;
    }

    /// Starts a part, with a space before it when a part came before it.
    pub fn part(record: *Record) void {
        if (record.len > 0) record.append(" ");
    }

    /// Appends each unit of `bytes`: a printable character as it is, a backslash as it is, and an
    /// escape for each other unit.
    pub fn escaped(record: *Record, bytes: []const u8) void {
        record.units(bytes, .escaped);
    }

    /// Appends a line of a block: a line feed, two spaces, the mark U+2502 between `start` and
    /// `end`, a space, then each unit of `bytes` as `escaped` appends it, but DQUOTE as it is
    /// (design §8 step 47, part 9).
    pub fn block_line(record: *Record, start: []const u8, end: []const u8, bytes: []const u8) void {
        record.append("\n  ");
        record.append(start);
        record.append("\u{2502}");
        record.append(end);
        record.append(" ");
        record.units(bytes, .kept);
    }

    fn units(record: *Record, bytes: []const u8, quote: Quote) void {
        var at: usize = 0;
        for (0..bytes.len) |_| {
            if (at == bytes.len) break;
            const len = character_len(bytes[at..]);
            if (len == 0) {
                // A byte outside a character.
                record.append("\\ufffd");
                at += 1;
                continue;
            }
            record.character(bytes[at..][0..len], quote);
            at += len;
        }
    }

    fn character(record: *Record, bytes: []const u8, quote: Quote) void {
        const code_point = std.unicode.utf8Decode(bytes) catch unreachable;
        if (letter_of(code_point)) |letter| return record.append(&.{ '\\', letter });
        if (code_point == '"') return record.append(if (quote == .kept) "\"" else "\\\"");
        if (is_printable(code_point)) return record.append(bytes);
        record.escape(code_point);
    }

    /// Appends the escape of `code_point`, a character that is not printable and takes no letter's
    /// escape: `\x` and two digits for a C0 control, else `\u` and four digits, or `\U` and eight.
    fn escape(record: *Record, code_point: u21) void {
        var text: [escape_len_max]u8 = undefined;
        if (code_point < ' ') return record.append(std.fmt.bufPrint(&text, "\\x{x:0>2}", .{code_point}) catch unreachable);
        if (code_point <= u_escape_max) return record.append(std.fmt.bufPrint(&text, "\\u{x:0>4}", .{code_point}) catch unreachable);
        record.append(std.fmt.bufPrint(&text, "\\U{x:0>8}", .{code_point}) catch unreachable);
    }

    /// Appends the first `kept_len` bytes of `bytes` as a value, with the cut mark when it keeps
    /// fewer than all of them: in quotes when the value is empty or when a unit needs them.
    pub fn value(record: *Record, bytes: []const u8, kept_len: usize) void {
        const kept = bytes[0..kept_len];
        const mark = if (kept_len < bytes.len) constants.cut_mark else "";
        if (kept.len + mark.len > 0 and !needs_quotes(kept)) {
            record.append(kept);
            record.append(mark);
            return;
        }
        record.append("\"");
        record.escaped(kept);
        record.append(mark);
        record.append("\"");
    }
};

/// The letter of the escape of `code_point`, or null when it takes no letter's escape.
fn letter_of(code_point: u21) ?u8 {
    for (letter_escapes) |each| {
        if (code_point == each[0]) return each[1];
    }
    return null;
}

/// Whether a value of `bytes` needs quotes: it holds a space, DQUOTE, "=", a character that is not
/// printable, U+FFFD, or a byte outside a character.
fn needs_quotes(bytes: []const u8) bool {
    var at: usize = 0;
    for (0..bytes.len) |_| {
        if (at == bytes.len) break;
        const len = character_len(bytes[at..]);
        if (len == 0) return true;
        const code_point = std.unicode.utf8Decode(bytes[at..][0..len]) catch unreachable;
        if (code_point == ' ' or code_point == '"' or code_point == '=' or code_point == replacement) return true;
        if (!is_printable(code_point)) return true;
        at += len;
    }
    return false;
}

/// Whether `code_point` is U+0020 or a character of a group of `printable_groups`.
fn is_printable(code_point: u21) bool {
    if (code_point == ' ') return true;
    for (printable_groups) |group| {
        const ranges = unicode.property(group).?;
        const index = std.sort.partitionPoint(unicode.Range, ranges, code_point, below);
        if (index < ranges.len and ranges[index].lo <= code_point) return true;
    }
    return false;
}

fn below(code_point: u21, range: unicode.Range) bool {
    return range.hi < code_point;
}

/// The bytes of the UTF-8 character that `rest` starts with (RFC 3629 §4), or 0 for none.
fn character_len(rest: []const u8) usize {
    const len = std.unicode.utf8ByteSequenceLength(rest[0]) catch return 0;
    if (rest.len < len) return 0;
    _ = std.unicode.utf8Decode(rest[0..len]) catch return 0;
    return len;
}

test "the oracle writes each quote and each escape of decision 94's text" {
    const vectors = [_]struct { []const u8, []const u8 }{
        .{ "plain", "plain" },
        .{ "", "\"\"" },
        .{ "a b", "\"a b\"" },
        .{ "a=b", "\"a=b\"" },
        .{ "say \"hi\"", "\"say \\\"hi\\\"\"" },
        .{ "back\\slash", "back\\slash" },
        .{ "a\\\"b", "\"a\\\\\"b\"" },
        .{ "<a&b>", "<a&b>" },
        .{ "\u{e9}\u{20ac}\u{1f600}", "\u{e9}\u{20ac}\u{1f600}" },
        .{ "\x07\x08\t\n\x0b\x0c\r", "\"\\a\\b\\t\\n\\v\\f\\r\"" },
        .{ "\x00\x1b\x1f", "\"\\x00\\x1b\\x1f\"" },
        .{ "\x7f\u{85}\u{a0}", "\"\\u007f\\u0085\\u00a0\"" },
        .{ "\u{200b}\u{2028}\u{e000}", "\"\\u200b\\u2028\\ue000\"" },
        .{ "\u{e0001}\u{10ffff}", "\"\\U000e0001\\U0010ffff\"" },
        .{ "\u{fffd}", "\"\u{fffd}\"" },
        .{ "a\xffb", "\"a\\ufffdb\"" },
        .{ "a\xc0\xafb", "\"a\\ufffd\\ufffdb\"" },
        .{ "a\xe2\x82b", "\"a\\ufffd\\ufffdb\"" },
        .{ "a\xed\xa0\x80b", "\"a\\ufffd\\ufffd\\ufffdb\"" },
        .{ "a\xc2", "\"a\\ufffd\"" },
    };
    for (vectors) |vector| {
        var record: Record = .{};
        record.value(vector[0], vector[0].len);
        try testing.expectEqualStrings(vector[1], record.written());
    }
}

test "the oracle writes a line of a block with the mark, and keeps DQUOTE" {
    var record: Record = .{};
    record.append("x");
    record.block_line("<", ">", "say \"hi\"\t\\\n");
    try testing.expectEqualStrings("x\n  <\u{2502}> say \"hi\"\\t\\\\n", record.written());
}

test "the oracle cuts a value and quotes it by the bytes it keeps" {
    var record: Record = .{};
    record.value("a b", 1);
    record.part();
    record.value("", 0);
    record.part();
    record.value("€", 0);
    record.part();
    record.escaped("\x1b\u{10ffff}\\");
    try testing.expectEqualStrings("a... \"\" ... \\x1b\\U0010ffff\\", record.written());
}
