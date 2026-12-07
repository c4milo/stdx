//! Reads the recordings of `src/log/testdata/`, which `tools/charm/` wrote from Charm's `log` v2.0.1
//! (decision 94, **How the bytes were found**). Each file holds rows of columns, one tab apart,
//! and each column of bytes is in Go's %q quotes. This file finds a row, and turns a column back
//! into its bytes.

const std = @import("std");
const testing = std.testing;
const utf8 = @import("utf8");

/// One record for each format, color profile and case: the format, the profile, the case and the
/// record.
pub const records = @embedFile("testdata/charm_records.tsv");

/// The field `s` of one value, with no colors: the value, then its record in text, in logfmt and
/// in JSON.
pub const values = @embedFile("testdata/charm_values.tsv");

/// The columns of a row of `values`.
pub const value_column = 0;
pub const text_column = 1;
pub const logfmt_column = 2;
pub const json_column = 3;

/// The columns of a row of `records`.
const record_columns = 4;
pub const format_column = 0;
pub const profile_column = 1;
pub const case_column = 2;
const record_column = 3;

/// The quotation marks around a column's bytes.
const quotes_len = 2;

/// The most columns of a row.
pub const columns_max = 4;

/// The bytes of `\` and the letter of an escape, and the hex digits after `\x`, `\u` and `\U`.
const escape_head_len = 2;
const x_digits = 2;
const u_digits = 4;
const big_u_digits = 8;
const hex_base = 16;

/// A recording outside the form that `tools/charm/` writes, or a row that is not there. The name
/// starts `Test`, as each error that fails a test does.
pub const Error = error{TestNotARecording};

/// The columns of `row`, still in their quotes.
pub fn columns(row: []const u8, out: *[columns_max][]const u8) Error![]const []const u8 {
    var count: usize = 0;
    var cells = std.mem.splitScalar(u8, row, '\t');
    while (cells.next()) |cell| {
        if (count == columns_max) return error.TestNotARecording;
        out[count] = cell;
        count += 1;
    }
    return out[0..count];
}

/// The record of `records` for `format`, `profile` and `case`, turned back into its bytes in
/// `out`.
pub fn record(format: []const u8, profile: []const u8, case: []const u8, out: []u8) Error![]const u8 {
    var rows = std.mem.splitScalar(u8, records, '\n');
    while (rows.next()) |row| {
        if (row.len == 0) continue;
        var cells: [columns_max][]const u8 = undefined;
        const row_columns = try columns(row, &cells);
        if (row_columns.len != record_columns) return error.TestNotARecording;
        if (!std.mem.eql(u8, row_columns[format_column], format)) continue;
        if (!std.mem.eql(u8, row_columns[profile_column], profile)) continue;
        if (!std.mem.eql(u8, row_columns[case_column], case)) continue;
        return unquote(row_columns[record_column], out);
    }
    return error.TestNotARecording;
}

/// Turns Go's %q quotes of a string back into its bytes, in `out`. The quotes hold each byte as it
/// is, or as an escape of Go's: `\a`, `\b`, `\f`, `\n`, `\r`, `\t`, `\v`, `\\`, `\"`, `\x` and
/// two digits for a byte, `\u` and four digits or `\U` and eight for a character.
pub fn unquote(quoted: []const u8, out: []u8) Error![]const u8 {
    if (quoted.len < quotes_len or quoted[0] != '"' or quoted[quoted.len - 1] != '"') return error.TestNotARecording;
    const body = quoted[1 .. quoted.len - 1];
    var read: usize = 0;
    var written: usize = 0;
    // Each pass takes one byte or more.
    for (0..body.len) |_| {
        if (read == body.len) break;
        const unit = try unquote_unit(body[read..], out[written..]);
        read += unit.read;
        written += unit.written;
    }
    return out[0..written];
}

/// The bytes of the quotes that one unit read, and the bytes that it wrote.
const Unit = struct {
    read: usize,
    written: usize,
};

fn unquote_unit(rest: []const u8, out: []u8) Error!Unit {
    if (out.len == 0) return error.TestNotARecording;
    if (rest[0] != '\\') {
        out[0] = rest[0];
        return .{ .read = 1, .written = 1 };
    }
    if (rest.len < escape_head_len) return error.TestNotARecording;
    if (rest[1] == 'x') {
        // Two hex digits are at most 0xff, one byte.
        out[0] = @intCast(try hex(rest, x_digits));
        return .{ .read = escape_head_len + x_digits, .written = 1 };
    }
    out[0] = switch (rest[1]) {
        'a' => std.ascii.control_code.bel,
        'b' => std.ascii.control_code.bs,
        'f' => std.ascii.control_code.ff,
        'n' => '\n',
        'r' => '\r',
        't' => '\t',
        'v' => std.ascii.control_code.vt,
        '\\' => '\\',
        '"' => '"',
        'u' => return unquote_character(rest, u_digits, out),
        'U' => return unquote_character(rest, big_u_digits, out),
        else => return error.TestNotARecording,
    };
    return .{ .read = escape_head_len, .written = 1 };
}

/// The number of the `digits` hex digits after the escape that `rest` starts with.
fn hex(rest: []const u8, digits: usize) Error!u21 {
    if (rest.len < escape_head_len + digits) return error.TestNotARecording;
    return std.fmt.parseUnsigned(u21, rest[escape_head_len..][0..digits], hex_base) catch error.TestNotARecording;
}

fn unquote_character(rest: []const u8, digits: usize, out: []u8) Error!Unit {
    const code_point = try hex(rest, digits);
    if (code_point > utf8.constants.code_point_max) return error.TestNotARecording;
    const len = utf8.encoded_len(code_point);
    if (out.len < len) return error.TestNotARecording;
    utf8.encode(code_point, out[0..len]);
    return .{ .read = escape_head_len + digits, .written = len };
}

// The reader's own tests.

test "Go's quotes turn back into their bytes" {
    var buffer: [64]u8 = undefined;
    try testing.expectEqualStrings("a b", try unquote("\"a b\"", &buffer));
    try testing.expectEqualStrings("\x07\x08\x0c\n\r\t\x0b\\\"", try unquote("\"\\a\\b\\f\\n\\r\\t\\v\\\\\\\"\"", &buffer));
    try testing.expectEqualStrings("\x00\x1b\xff", try unquote("\"\\x00\\x1b\\xff\"", &buffer));
    try testing.expectEqualStrings("\u{85}\u{a0}\u{10ffff}", try unquote("\"\\u0085\\u00a0\\U0010ffff\"", &buffer));
    try testing.expectEqualStrings("é€😀", try unquote("\"é€😀\"", &buffer));
    try testing.expectEqualStrings("", try unquote("\"\"", &buffer));
}

test "quotes outside Go's form are refused" {
    var buffer: [64]u8 = undefined;
    inline for (.{ "", "\"", "a", "\"\\q\"", "\"\\x0\"", "\"\\u12\"", "\"\\U00110000\"", "\"\\\"" }) |quoted| {
        try testing.expectError(error.TestNotARecording, unquote(quoted, &buffer));
    }
}

test "each row of the recordings has its columns, each in quotes" {
    var buffer: [4096]u8 = undefined;
    inline for (.{ records, values }, .{ record_columns, 4 }, .{ 3, 0 }) |file, count, first_quoted| {
        var rows = std.mem.splitScalar(u8, file, '\n');
        var row_count: usize = 0;
        while (rows.next()) |row| {
            if (row.len == 0) continue;
            var cells: [columns_max][]const u8 = undefined;
            const row_columns = try columns(row, &cells);
            try testing.expectEqual(count, row_columns.len);
            for (row_columns[first_quoted..]) |cell| _ = try unquote(cell, &buffer);
            row_count += 1;
        }
        try testing.expect(row_count > 100);
    }
}
