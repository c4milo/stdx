//! Finds the end of a token whose bytes come in pieces.
//!
//! A parser that read a token from its start each time a few more bytes came would take time that grows with
//! the square of the token's length. So the parser asks `Pending` first, which goes on where it stopped.

const std = @import("std");
const assert = std.debug.assert;
const scan = @import("scan.zig");

const Kind = enum {
    /// Too few bytes tell what the token is, or any byte may end it.
    any,
    /// Text, which goes on with any byte.
    text,
    /// A tag, or a declaration of a document type: a `>` outside a literal.
    markup,
    /// The start of a document type declaration: a `>` or a `[` outside a literal.
    doctype,
    comment,
    instruction,
    /// A reference, which ends with `;`.
    reference,

    fn of(token: []const u8) Kind {
        const starts: []const struct { []const u8, Kind } = &.{
            .{ "<!--", .comment }, .{ "<?", .instruction }, .{ "<!D", .doctype }, .{ "<!E", .markup },  .{ "<!A", .markup },
            .{ "<!N", .markup },   .{ "<!", .any },         .{ "<", .markup },    .{ "&", .reference },
        };
        if (token.len < starts[0][0].len) return .any;
        for (starts) |start| {
            if (std.mem.startsWith(u8, token, start[0])) return start[1];
        }
        return .any;
    }
};

pub const Pending = struct {
    kind: Kind = .any,
    /// The bytes of the token that hold no end.
    scanned_len: usize = 0,
    /// Whether the token stands in a document type declaration, where `%` starts a reference.
    is_in_subset: bool = false,
    /// The quote of the literal that the bytes end in, or zero.
    quote: u8 = 0,

    /// Whether `token`, the text from the start of the token, holds more than the parser saw, and enough to
    /// hold its end. `seen` is what the parser saw. The text only grows between two calls.
    pub fn may_be_whole(self: *Pending, token: []const u8, seen: usize) bool {
        if (token.len <= seen) return false;
        if (self.kind == .any) {
            self.kind = if (self.is_in_subset and token[0] == '%') .reference else Kind.of(token);
            // The end of a comment may not share a byte with its start.
            if (self.kind == .comment) self.scanned_len = "<!--".len;
        }
        return switch (self.kind) {
            .any, .text => true,
            .markup, .doctype => self.finds_markup_end(token),
            .comment => self.finds_end(token, "-->"),
            .instruction => self.finds_end(token, "?>"),
            .reference => self.finds_end(token, ";"),
        };
    }

    fn finds_end(self: *Pending, token: []const u8, comptime end: []const u8) bool {
        while (std.mem.findScalarPos(u8, token, self.scanned_len, end[0])) |at| {
            self.scanned_len = at;
            if (token.len - at < end.len) return false;
            if (std.mem.startsWith(u8, token[at..], end)) return true;
            self.scanned_len = at + 1;
        }
        self.scanned_len = @max(self.scanned_len, token.len);
        return false;
    }

    fn finds_markup_end(self: *Pending, token: []const u8) bool {
        while (self.scanned_len < token.len) {
            if (self.quote != 0) {
                self.scanned_len = std.mem.findScalarPos(u8, token, self.scanned_len, self.quote) orelse token.len;
                if (self.scanned_len == token.len) return false;
                self.quote = 0;
            } else switch (token[self.scanned_len]) {
                '>' => return true,
                '[' => if (self.kind == .doctype) return true,
                '"', '\'' => |quote| self.quote = quote,
                else => {},
            }
            self.scanned_len += 1;
        }
        return false;
    }
};

/// The end of the declaration that starts at `start`, after its `>`, or null when the text cuts it.
pub fn declaration_end(source: []const u8, start: usize) ?usize {
    assert(scan.byte_at(source, start) == '<');
    var pending: Pending = .{ .kind = .markup };
    if (!pending.finds_markup_end(source[start..])) return null;
    return start + pending.scanned_len + 1;
}

const testing = std.testing;

/// Gives the token a byte at a time, and requires it to be whole at its last byte and not before.
fn expect_end(token: []const u8) !void {
    const min_len = "<!--".len;
    var pending: Pending = .{};
    for (min_len..token.len) |len| try testing.expect(!pending.may_be_whole(token[0..len], len - 1));
    try testing.expect(pending.may_be_whole(token, token.len - 1));
}

test "each token is whole at its last byte" {
    try expect_end("<tag a=\">\" b='>\"'>");
    try expect_end("</tag  >");
    try expect_end("<!-- > -- ->-->");
    try expect_end("<!-->-->");
    try expect_end("<?target > ??>");
    try expect_end("<!DOCTYPE a SYSTEM \"[>\" [");
    try expect_end("<!DOCTYPE a>");
    try expect_end("<!ENTITY a '>\"[' >");
    try expect_end("<!ATTLIST [ >");
    try expect_end("&name;");
}

test "a percent sign starts a reference in a document type declaration alone" {
    var in_subset: Pending = .{ .is_in_subset = true };
    try testing.expect(!in_subset.may_be_whole("%name", 1));
    try testing.expect(in_subset.may_be_whole("%name;", 5));
    var in_content: Pending = .{};
    try testing.expect(in_content.may_be_whole("%text", 1));
}

test "a token whose kind is not known is tried again with each byte" {
    var pending: Pending = .{};
    try testing.expect(!pending.may_be_whole("<!", 2));
    try testing.expect(pending.may_be_whole("<!-", 2));
    try testing.expect(pending.may_be_whole("<![CDATA[", 8));
}

test "text goes on with any byte, also one that starts markup elsewhere" {
    var pending: Pending = .{ .kind = .text };
    try testing.expect(pending.may_be_whole("<tag", 0));
    try testing.expect(!pending.may_be_whole("<tag", 4));
}

test "declaration_end passes literals" {
    try testing.expectEqual(18, declaration_end(" <!ENTITY a \"> \" >", 1).?);
    try testing.expectEqual(null, declaration_end("<!ENTITY a \">", 0));
}
