//! Tests of the documents that the parser refuses: which rule each one breaks, and at which byte.

const std = @import("std");
const toml = @import("toml.zig");
const testing = std.testing;

const document_len = 512;

/// The text of a refusal: the document, and its rule and position, which are shorter than a document.
const report_len = document_len + document_len;

/// A document, the rule that it breaks, and the line and the column of the breach.
const Case = struct { []const u8, toml.Error, usize, usize };

fn expect_refusals(cases: []const Case) !void {
    for (cases) |case| {
        const source, const reason, const line, const column = case;
        var wanted: [report_len]u8 = undefined;
        var given: [report_len]u8 = undefined;
        // The two texts name the document, so that a failure says which case it is.
        try testing.expectEqualStrings(
            try report(&wanted, source, reason, .{ .line = line, .column = column }),
            try report_of(&given, source),
        );
    }
}

fn report(buffer: []u8, source: []const u8, reason: ?toml.Error, position: toml.Position) ![]const u8 {
    const name = if (reason) |known| @errorName(known) else "no refusal";
    return std.fmt.bufPrint(buffer, "{s} at {d}:{d} in: {s}", .{ name, position.line, position.column, source });
}

/// What the parser says about the document.
fn report_of(buffer: []u8, source: []const u8) ![]const u8 {
    var storage: toml.Storage(document_len) = undefined;
    var parser: toml.Parser = .init(storage.memory(), .{ .features = .none(), .seed = 1 });
    _ = parser.parse(source) catch |reason| return report(buffer, source, reason, parser.failure());
    return report(buffer, source, null, .{ .line = 0, .column = 0 });
}

test "text that is not UTF-8, and control characters" {
    try expect_refusals(&.{
        .{ "a = 1\nb = '\xff'", error.InvalidUtf8, 2, 6 },
        .{ "# \xed\xa0\x80", error.InvalidUtf8, 1, 3 },
        .{ "a = 1 \r", error.InvalidControlCharacter, 1, 7 },
        .{ "\rb = 1", error.InvalidControlCharacter, 1, 1 },
        .{ "# a\x00", error.InvalidControlCharacter, 1, 4 },
        .{ "# a\rb", error.InvalidControlCharacter, 1, 4 },
        .{ "a = 1 # \x7f", error.InvalidControlCharacter, 1, 9 },
        .{ "a = 'b\x01'", error.InvalidControlCharacter, 1, 7 },
        .{ "a = \"\"\"b\x7f\"\"\"", error.InvalidControlCharacter, 1, 9 },
        .{ "a = '''b\rc'''", error.InvalidControlCharacter, 1, 9 },
        .{ "a = [1, # \x02\n]", error.InvalidControlCharacter, 1, 11 },
        .{ "a = [\r]", error.InvalidControlCharacter, 1, 6 },
    });
}

test "keys, equals signs and headers" {
    try expect_refusals(&.{
        .{ "= 1", error.InvalidKey, 1, 1 },
        .{ "a. = 1", error.InvalidKey, 1, 4 },
        .{ ".a = 1", error.InvalidKey, 1, 1 },
        .{ "\"\"\"a\"\"\" = 1", error.MissingEquals, 1, 3 },
        .{ "a", error.MissingEquals, 1, 2 },
        .{ "a\n= 1", error.MissingEquals, 1, 2 },
        .{ "a b = 1", error.MissingEquals, 1, 3 },
        .{ "a-key-of-more-than-sixteen-bytes 1", error.MissingEquals, 1, 34 },
        .{ "[]", error.InvalidKey, 1, 2 },
        .{ "[a", error.InvalidHeader, 1, 3 },
        .{ "[a\n]", error.InvalidHeader, 1, 3 },
        .{ "[[a]", error.InvalidHeader, 1, 4 },
        .{ "[[a] ]", error.InvalidHeader, 1, 4 },
        .{ "[a]]", error.TextAfterValue, 1, 4 },
        .{ "[a] b = 1", error.TextAfterValue, 1, 5 },
        .{ "[a.]", error.InvalidKey, 1, 4 },
        .{ "a = 1 b = 2", error.TextAfterValue, 1, 7 },
    });
}

test "values, numbers, dates and times" {
    try expect_refusals(&.{
        .{ "a =", error.InvalidValue, 1, 4 },
        .{ "a = \n1", error.InvalidValue, 1, 5 },
        .{ "a = b", error.InvalidValue, 1, 5 },
        .{ "a = True", error.InvalidValue, 1, 5 },
        .{ "a = truest", error.InvalidValue, 1, 5 },
        .{ "a = tru", error.InvalidValue, 1, 5 },
        .{ "a = fals\n\n\n\n\n\n\n\n", error.InvalidValue, 1, 5 },
        .{ "a = 01", error.InvalidNumber, 1, 5 },
        .{ "a = 1.", error.InvalidNumber, 1, 5 },
        .{ "a = +0x1", error.InvalidNumber, 1, 5 },
        .{ "a = 1__0", error.InvalidNumber, 1, 5 },
        .{ "a = 9223372036854775808", error.IntegerOutOfRange, 1, 5 },
        .{ "a = 2023-02-29", error.InvalidDateTime, 1, 5 },
        .{ "a = 2100-02-29", error.InvalidDateTime, 1, 5 },
        .{ "a = 2023-04-31T00:00:00Z", error.InvalidDateTime, 1, 5 },
        .{ "a = 2023-13-01", error.InvalidDateTime, 1, 5 },
        .{ "a = 2023-00-01", error.InvalidDateTime, 1, 5 },
        .{ "a = 2023-01-00", error.InvalidDateTime, 1, 5 },
        .{ "a = 24:00:00", error.InvalidDateTime, 1, 5 },
        .{ "a = 23:60:00", error.InvalidDateTime, 1, 5 },
        .{ "a = 23:00:61", error.InvalidDateTime, 1, 5 },
        .{ "a = 23:00:00.", error.InvalidDateTime, 1, 5 },
        .{ "a = 07:32:00Z", error.InvalidDateTime, 1, 5 },
        .{ "a = 2023-01-01T", error.InvalidDateTime, 1, 5 },
        .{ "a = 2023-01-01T00:00:00+24:00", error.InvalidDateTime, 1, 5 },
        .{ "a = 2023-01-01T00:00:00+0100", error.InvalidDateTime, 1, 5 },
        .{ "a = 2023-1-1", error.InvalidDateTime, 1, 5 },
    });
}

test "strings and their escapes" {
    try expect_refusals(&.{
        .{ "a = \"b", error.UnterminatedString, 1, 7 },
        .{ "a = 'b\n'", error.UnterminatedString, 1, 7 },
        .{ "a = \"b\r\n\"", error.UnterminatedString, 1, 7 },
        .{ "a = \"\"\"b\"\"", error.UnterminatedString, 1, 11 },
        .{ "a = '''b''\n", error.UnterminatedString, 2, 1 },
        .{ "a = \"\\q\"", error.InvalidEscape, 1, 6 },
        .{ "a = \"b\\", error.InvalidEscape, 1, 7 },
        .{ "a = \"\\u12\"", error.InvalidEscape, 1, 6 },
        .{ "a = \"\\ud800\"", error.InvalidEscape, 1, 6 },
        .{ "a = \"\\udfff\"", error.InvalidEscape, 1, 6 },
        .{ "a = \"\\U00110000\"", error.InvalidEscape, 1, 6 },
        .{ "a = \"\\x4\"", error.InvalidEscape, 1, 6 },
        .{ "a = \"\\ \n\"", error.InvalidEscape, 1, 6 },
        .{ "a = \"\"\"\\ b\"\"\"", error.InvalidEscape, 1, 8 },
        .{ "\"b\n\" = 1", error.UnterminatedString, 1, 3 },
    });
}

test "arrays and inline tables" {
    try expect_refusals(&.{
        .{ "a = [", error.UnterminatedArray, 1, 6 },
        .{ "a = [1,\n", error.UnterminatedArray, 2, 1 },
        .{ "a = [1 # b", error.UnterminatedArray, 1, 11 },
        .{ "a = [1 2]", error.MissingComma, 1, 8 },
        .{ "a = [1, , 2]", error.InvalidValue, 1, 9 },
        .{ "a = [,]", error.InvalidValue, 1, 6 },
        .{ "a = [1}", error.MissingComma, 1, 7 },
        .{ "a = {", error.UnterminatedTable, 1, 6 },
        .{ "a = {b = 1", error.UnterminatedTable, 1, 11 },
        .{ "a = {b = [1]", error.UnterminatedTable, 1, 13 },
        .{ "a = {b = 1 c = 2}", error.MissingComma, 1, 12 },
        .{ "a = {b = 1]", error.MissingComma, 1, 11 },
        .{ "a = {,}", error.InvalidKey, 1, 6 },
        .{ "a = {b}", error.MissingEquals, 1, 7 },
        .{ "a = {}}", error.TextAfterValue, 1, 7 },
    });
}

test "keys and tables that are there already" {
    try expect_refusals(&.{
        .{ "a = 1\na = 2", error.DuplicateKey, 2, 1 },
        .{ "a = 1\n\"\\u0061\" = 2", error.DuplicateKey, 2, 1 },
        .{ "a = {b = 1, 'b' = 2}", error.DuplicateKey, 1, 13 },
        .{ "a = 1\n[a]", error.DuplicateKey, 2, 2 },
        .{ "a.b = 1\na = 2", error.DuplicateKey, 2, 1 },
        .{ "[a.b]\n[a]\nb = 1", error.DuplicateKey, 3, 1 },
        .{ "[a.b]\n[a.c]\n[a]\nd = 1\nc = 1", error.DuplicateKey, 5, 1 },
        .{ "a = [1]\n[[a]]", error.DuplicateKey, 2, 3 },
        .{ "a = 1\na.b = 2", error.NotATable, 2, 1 },
        .{ "a = 1\n[a.b]", error.NotATable, 2, 2 },
        .{ "[a]\n[a]", error.TableRedefined, 2, 2 },
        .{ "[[a]]\n[a]", error.DuplicateKey, 2, 2 },
        .{ "[a]\n[[a]]", error.TableRedefined, 2, 3 },
        .{ "[a.b]\n[[a]]", error.TableRedefined, 2, 3 },
        .{ "a.b = 1\n[a]", error.TableRedefined, 2, 2 },
        .{ "[a]\nb.c = 1\n[a.b]", error.TableRedefined, 3, 4 },
        .{ "a = {}\n[a]", error.TableRedefined, 2, 2 },
        .{ "a = {}\n[a.b]", error.TableClosed, 2, 2 },
        .{ "a = {}\na.b = 1", error.TableClosed, 2, 1 },
        .{ "a = [{}]\n[a.b]", error.TableClosed, 2, 2 },
        .{ "[a.b]\nc = 1\n[a]\nb.d = 1", error.TableClosed, 4, 1 },
        .{ "[a.b.c]\n[a]\nb.d = 1", error.TableClosed, 3, 1 },
        .{ "a = {b = {}, b.c = 1}", error.TableClosed, 1, 14 },
    });
}

test "a key that is there already, in a table of each size around the index's first" {
    var buffer: [document_len]u8 = undefined;
    for (1..40) |count| {
        for ([_][]const u8{ "", "[t]\n" }) |header| {
            var writer: std.Io.Writer = .fixed(&buffer);
            try writer.writeAll(header);
            for (0..count) |number| try writer.print("k{d} = 1\n", .{number});
            try writer.print("k{d} = 2\n", .{count / 2});
            const line = count + 1 + @intFromBool(header.len > 0);
            try expect_refusals(&.{.{ writer.buffered(), error.DuplicateKey, line, 1 }});
        }
    }
}
