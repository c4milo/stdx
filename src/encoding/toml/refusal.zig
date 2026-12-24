//! Why a parser refuses a document, and where.

const std = @import("std");

pub const Error = error{
    /// The parser's memory is too small for the document, or no memory could hold it.
    NoSpaceLeft,
    /// A byte that starts no character of UTF-8 (TOML §Preliminaries).
    InvalidUtf8,
    /// A control character where none may stand (TOML §Comment, §String).
    InvalidControlCharacter,
    /// No key where one must stand (TOML §Keys).
    InvalidKey,
    /// A key with no equals sign after it (TOML §Key/Value Pair).
    MissingEquals,
    /// No value where one must stand (TOML §Key/Value Pair).
    InvalidValue,
    /// Digits that make no integer and no float (TOML §Integer, §Float).
    InvalidNumber,
    /// An integer that 64 bits with a sign can't hold (TOML §Integer).
    IntegerOutOfRange,
    /// A date or a time that has another form or can't be (TOML §Offset Date-Time, RFC 3339 §5.6).
    InvalidDateTime,
    /// A backslash before something that is no escape (TOML §String).
    InvalidEscape,
    /// A string that its line or the document ends (TOML §String).
    UnterminatedString,
    /// An array that the document ends (TOML §Array).
    UnterminatedArray,
    /// An inline table that the document ends (TOML §Inline Table).
    UnterminatedTable,
    /// Two values with no comma between them (TOML §Array, §Inline Table).
    MissingComma,
    /// A header with no closing bracket (TOML §Table).
    InvalidHeader,
    /// Text on the line after a value or a header (TOML §Key/Value Pair).
    TextAfterValue,
    /// A key that its table has already (TOML §Key/Value Pair).
    DuplicateKey,
    /// A second header for one table (TOML §Table).
    TableRedefined,
    /// A key that adds to a table that is complete (TOML §Table, §Inline Table).
    TableClosed,
    /// A key that goes through a value that is no table (TOML §Keys).
    NotATable,
};

/// What is wrong, in words that go after the position: "line 3, column 9: the key has a value already".
pub fn explain(reason: Error) []const u8 {
    return switch (reason) {
        error.NoSpaceLeft => "the document is larger than the program allows",
        error.InvalidUtf8 => "the text is not UTF-8",
        error.InvalidControlCharacter => "a control character may not stand here",
        error.InvalidKey => "a key must stand here",
        error.MissingEquals => "an equals sign must follow the key",
        error.InvalidValue => "a value must stand here",
        error.InvalidNumber => "this is not a number",
        error.IntegerOutOfRange => "the integer does not fit in 64 bits",
        error.InvalidDateTime => "this is not a date or a time",
        error.InvalidEscape => "the backslash starts no escape",
        error.UnterminatedString => "the string has no closing quote",
        error.UnterminatedArray => "the array has no closing bracket",
        error.UnterminatedTable => "the inline table has no closing brace",
        error.MissingComma => "a comma must stand between two values",
        error.InvalidHeader => "the table's header has no closing bracket",
        error.TextAfterValue => "a new line must start here",
        error.DuplicateKey => "the key has a value already",
        error.TableRedefined => "the table is defined already",
        error.TableClosed => "nothing may add to this table here",
        error.NotATable => "the key names a value that is not a table",
    };
}

/// A place in a document, counted from 1. A column counts bytes.
pub const Position = struct {
    line: usize,
    column: usize,

    pub fn of(source: []const u8, at: usize) Position {
        const before = source[0..@min(at, source.len)];
        const line_start = if (std.mem.lastIndexOfScalar(u8, before, '\n')) |newline| newline + 1 else 0;
        return .{ .line = std.mem.count(u8, before, "\n") + 1, .column = before.len - line_start + 1 };
    }
};

const testing = std.testing;

test "a position counts lines and columns from 1" {
    const source = "a\nbc\n";
    const expected = [_]Position{
        .{ .line = 1, .column = 1 }, .{ .line = 1, .column = 2 }, .{ .line = 2, .column = 1 },
        .{ .line = 2, .column = 2 }, .{ .line = 2, .column = 3 }, .{ .line = 3, .column = 1 },
    };
    for (expected, 0..) |position, at| try testing.expectEqual(position, Position.of(source, at));
    try testing.expectEqual(expected[5], Position.of(source, 99));
}

test "each error has words of its own" {
    const errors = @typeInfo(Error).error_set.?;
    inline for (errors, 0..) |one, index| {
        const words = explain(@field(Error, one.name));
        try testing.expect(words.len > 0);
        inline for (errors[0..index]) |other| {
            try testing.expect(!std.mem.eql(u8, words, explain(@field(Error, other.name))));
        }
    }
}
