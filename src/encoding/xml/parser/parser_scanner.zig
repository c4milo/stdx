//! Reads the parts of a declaration: its names, its literals and the marks between them.

const std = @import("std");
const Parser = @import("parser.zig").Parser;
const parser_name = @import("parser_name.zig");
const parser_tag = @import("parser_tag.zig");
const refusal = @import("../refusal.zig");
const scan = @import("../scan.zig");
const TokenError = @import("../cursor.zig").TokenError;

pub const Scanner = struct {
    parser: *Parser,
    source: []const u8,
    /// The next byte to read.
    at: usize,
    /// The error of a declaration that breaks its grammar.
    reason: refusal.Error = error.InvalidDeclaration,

    pub fn refuse(self: *const Scanner) refusal.Error {
        // XML §2.8, PEs in Internal Subset: a parameter entity stands between two declarations alone.
        const is_parameter = scan.byte_at(self.source, self.at) == '%' and self.reason == error.InvalidDeclaration;
        return self.parser.refuse(self.at, if (is_parameter) error.ParameterEntityInDeclaration else self.reason);
    }

    /// Whether white space stood here.
    pub fn skip_spaces(self: *Scanner) bool {
        const before = self.at;
        self.at = scan.space_end(self.source, before);
        return self.at > before;
    }

    pub fn require_spaces(self: *Scanner) TokenError!void {
        _ = try self.byte();
        if (!self.skip_spaces()) return self.refuse();
    }

    /// Passes `text` when it stands here.
    pub fn take(self: *Scanner, comptime text: []const u8) TokenError!bool {
        if (!try parser_name.starts_with(self.source, self.at, text)) return false;
        self.at += text.len;
        return true;
    }

    pub fn byte(self: *const Scanner) TokenError!u8 {
        return parser_name.require_byte(self.source, self.at);
    }

    /// The name of an element or an attribute.
    pub fn qualified_name(self: *Scanner) TokenError![]const u8 {
        if (try self.byte() == '%') return self.refuse();
        const name = try parser_name.qualified(self.parser, self.source, self.at);
        self.at += name.qualified.len;
        return name.qualified;
    }

    /// The name of an entity or a notation.
    pub fn ncname(self: *Scanner) TokenError![]const u8 {
        if (try self.byte() == '%') return self.refuse();
        return self.pass(try parser_name.ncname_end(self.parser, self.source, self.at));
    }

    /// Characters that a name may hold, in any order (XML §2.3, production 7).
    pub fn nmtoken(self: *Scanner) TokenError![]const u8 {
        const end = try parser_name.token_end(self.source, self.at);
        if (end == self.at) return self.refuse();
        return self.pass(end);
    }

    /// The bytes between two quotes.
    pub fn literal(self: *Scanner) TokenError![]const u8 {
        const quote = try self.byte();
        if (!parser_tag.is_quote(quote)) return self.refuse();
        const start = self.at + 1;
        const end = std.mem.indexOfScalarPos(u8, self.source, start, quote) orelse return error.NeedsMore;
        self.at = end + 1;
        return self.source[start..end];
    }

    /// `refuse` for what the last call of `literal` gave, which stands before the quote that it passed.
    pub fn refuse_literal(self: *Scanner, bytes: []const u8) refusal.Error {
        self.at -= bytes.len + 1;
        return self.refuse();
    }

    fn pass(self: *Scanner, end: usize) []const u8 {
        defer self.at = end;
        return self.source[self.at..end];
    }
};
