//! The values of attributes, with their references replaced and their white space normalized (XML §3.3.3).

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("../constants.zig");
const Cursor = @import("../cursor.zig").Cursor;
const Parser = @import("parser.zig").Parser;
const parser_name = @import("parser_name.zig");
const parser_reference = @import("parser_reference.zig");
const refusal = @import("../refusal.zig");
const scan = @import("../scan.zig");
const TokenError = @import("../cursor.zig").TokenError;
const utf8 = @import("utf8");

/// Where a value is written.
pub const Output = struct {
    buffer: []u8,
    len: usize = 0,
    /// Whether the value names an entity that the parser does not know, and so leaves out.
    has_skipped_entity: bool = false,
    /// The error when the buffer is full.
    full_error: refusal.Error,

    pub fn append(self: *Output, bytes: []const u8) refusal.Error!void {
        if (self.buffer.len - self.len < bytes.len) return self.full_error;
        @memcpy(self.buffer[self.len..][0..bytes.len], bytes);
        self.len += bytes.len;
    }

    pub fn append_character(self: *Output, code_point: u21) refusal.Error!void {
        var bytes: [constants.character_len_max]u8 = undefined;
        const len = utf8.encoded_len(code_point);
        utf8.encode(code_point, bytes[0..len]);
        try self.append(bytes[0..len]);
    }
};

/// The part of `Memory.decoded_text` after the first `used_len` bytes.
pub fn decoded_text(self: *Parser, used_len: usize) Output {
    return .{ .buffer = self.memory.decoded_text[used_len..], .full_error = error.DecodedTextTooLong };
}

/// Writes the value that starts at `start`, after its quote, and gives the place of the quote that ends it.
pub fn decode(self: *Parser, source: []const u8, start: usize, quote: u8, out: *Output) TokenError!usize {
    assert(quote == '"' or quote == '\'');
    const token_at = self.input.token_at;
    const outer_count = self.open_entity_count;
    var cursor: Cursor = .{ .source = source, .at = start };
    var is_inside = false;
    try append_run(&cursor, quote, out);
    while (is_inside or try parser_name.require_byte(cursor.source, cursor.at) != quote) {
        if (cursor.at == cursor.source.len) {
            self.open_entity_count -= 1;
            cursor = self.memory.open_entities[self.open_entity_count].return_cursor;
        } else {
            try append_special(self, &cursor, is_inside, out);
        }
        is_inside = self.open_entity_count > outer_count;
        try append_run(&cursor, if (is_inside) null else quote, out);
    }
    // A refusal in the value names its reference, and what follows names the token again.
    self.input.token_at = token_at;
    return cursor.at;
}

/// Writes what the byte at the cursor stands for, where it does not stand for itself. `is_inside` tells whether
/// it stands in an entity that the value names.
fn append_special(self: *Parser, cursor: *Cursor, is_inside: bool, out: *Output) TokenError!void {
    switch (cursor.source[cursor.at]) {
        // XML §3.1, No < in Attribute Values.
        '<' => return self.refuse(cursor.at, error.LessThanInAttribute),
        '&' => try append_reference(self, cursor, is_inside, out),
        else => cursor.at = try space_or_control(cursor.*, self.has_line_ends(), out),
    }
}

/// Writes the bytes at the cursor that stand for themselves. `quote` is null in the text of an entity, where a
/// quote is a character like any other (XML §4.4.5).
fn append_run(cursor: *Cursor, quote: ?u8, out: *Output) refusal.Error!void {
    const start = cursor.at;
    cursor.at = if (quote == null)
        scan.run_end(.replacement, cursor.source, start)
    else if (quote == '"')
        scan.run_end(.double_quoted, cursor.source, start)
    else
        scan.run_end(.single_quoted, cursor.source, start);
    try out.append(cursor.source[start..cursor.at]);
}

/// Writes one byte below a space as XML §3.3.3 says, and gives the place after it. Only the text of the document
/// has line ends of two bytes: a reference put each carriage return into the text of an entity (XML §2.11).
fn space_or_control(cursor: Cursor, has_line_ends: bool, out: *Output) TokenError!usize {
    const byte = cursor.source[cursor.at];
    const after = cursor.at + 1;
    // Only a reference of XML 1.1 can put another control character here.
    try out.append(if (scan.is_space(byte)) " " else cursor.source[cursor.at..after]);
    if (byte != '\r' or !has_line_ends) return after;
    if (after == cursor.source.len) return error.NeedsMore;
    return if (cursor.source[after] == '\n') after + 1 else after;
}

fn append_reference(self: *Parser, cursor: *Cursor, is_inside: bool, out: *Output) TokenError!void {
    const reference = parser_reference.read(self, cursor.source, cursor.at) catch |reason| {
        // XML §4.3.2: a reference that starts in an entity ends in it.
        return if (reason == error.NeedsMore and is_inside) error.EntityNotNested else reason;
    };
    self.note_token(cursor.at);
    cursor.at = reference.end;
    const name = switch (reference.target) {
        .character => |code_point| return out.append_character(code_point),
        .entity => |name| name,
    };
    const entity = try parser_reference.find_entity(self, name) orelse {
        out.has_skipped_entity = true;
        return;
    };
    // XML §4.1, Parsed Entity.
    if (entity.notation != null) return error.UnparsedEntityReference;
    // XML §3.1, No External Entity References.
    const text = entity.value orelse return error.ExternalEntityInAttribute;
    try self.open_entity(.entity, entity.name, text, cursor.*);
    cursor.* = .{ .source = text };
}

/// The text with its line ends as line feeds, in `out` where it holds a carriage return (XML §2.11). The text of
/// an entity has none to change.
pub fn without_returns(self: *const Parser, source: []const u8, out: *Output) refusal.Error![]const u8 {
    if (!self.has_line_ends() or std.mem.findScalar(u8, source, '\r') == null) return source;
    const start = out.len;
    var at: usize = 0;
    while (std.mem.findScalarPos(u8, source, at, '\r')) |end| {
        try out.append(source[at..end]);
        // A line feed that follows is the next run's first byte.
        at = end + 1;
        if (scan.byte_at(source, at) != '\n') try out.append("\n");
    }
    try out.append(source[at..]);
    return out.buffer[start..out.len];
}

/// Takes the spaces at both ends of a value away, and all but one between two parts of it, in place
/// (XML §3.3.3). Gives the value's new length.
pub fn collapse_spaces(value: []u8) usize {
    var len: usize = 0;
    for (value) |byte| {
        if (byte == ' ' and (len == 0 or value[len - 1] == ' ')) continue;
        value[len] = byte;
        len += 1;
    }
    return if (len > 0 and value[len - 1] == ' ') len - 1 else len;
}

const testing = std.testing;

test "collapse_spaces leaves one space between two parts" {
    const cases = [_][2][]const u8{ .{ "", "" }, .{ "  ", "" }, .{ "a", "a" }, .{ " a  b ", "a b" }, .{ "a\tb", "a\tb" } };
    for (cases) |case| {
        var bytes: [8]u8 = undefined;
        const value = bytes[0..case[0].len];
        @memcpy(value, case[0]);
        try testing.expectEqualStrings(case[1], value[0..collapse_spaces(value)]);
    }
}
