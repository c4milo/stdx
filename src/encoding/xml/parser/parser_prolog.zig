//! What stands before and after the root element (XML §2.8).

const std = @import("std");
const Event = @import("../event.zig").Event;
const Parser = @import("parser.zig").Parser;
const parser_doctype = @import("parser_doctype.zig");
const parser_markup = @import("parser_markup.zig");
const parser_name = @import("parser_name.zig");
const parser_tag = @import("parser_tag.zig");
const refusal = @import("../refusal.zig");
const scan = @import("../scan.zig");
const TokenError = @import("../cursor.zig").TokenError;
const Scanner = @import("parser_scanner.zig").Scanner;

const declaration_start = "<?xml";
const declaration_end = "?>";

/// The XML declaration, when the document starts with one.
pub fn start(self: *Parser) TokenError!?Event {
    const source = self.view();
    const is_known = source.len > declaration_start.len or self.input.is_final(&self.cursor);
    if (!is_known and std.mem.startsWith(u8, declaration_start, source)) return error.NeedsMore;
    const has_declaration = std.mem.startsWith(u8, source, declaration_start) and
        scan.is_space(scan.byte_at(source, declaration_start.len));
    const event = if (has_declaration) try xml_declaration(self, source) else null;
    self.stage = .prolog;
    return event;
}

/// The next comment, instruction or document type declaration, or the start of the root element.
pub fn next(self: *Parser) TokenError!?Event {
    self.follow_version();
    self.cursor.at = scan.space_end(self.cursor.source, self.cursor.at);
    self.note_token(self.cursor.at);
    const source = self.view();
    const at = self.cursor.at;
    // XML §2.8, production 22: white space, comments and instructions alone stand around the root element.
    if (try parser_name.require_byte(source, at) != '<') return self.refuse(at, error.ContentOutsideRoot);
    if (try parser_markup.next(self, source, at)) |event| return event;
    if (source[at + 1] != '!') return try root(self, source, at);
    const is_doctype = try parser_name.starts_with(source, at, parser_doctype.keyword);
    // XML §2.8, production 22: one document type declaration at most, before the root element.
    if (!is_doctype or self.has_doctype or self.stage == .epilog) return self.refuse(at, error.ContentOutsideRoot);
    return try parser_doctype.start(self, source, at);
}

fn root(self: *Parser, source: []const u8, at: usize) TokenError!Event {
    // XML §2.1, production 1: a document has one root element.
    if (self.stage == .epilog) return self.refuse(at, error.ContentOutsideRoot);
    const tag = try parser_tag.start_tag(self, source, at);
    self.stage = .content;
    return .{ .start_element = tag };
}

/// Reads the version, the encoding and `standalone` (XML §2.8, production 23).
fn xml_declaration(self: *Parser, source: []const u8) TokenError!Event {
    // No value may hold a `?`, so the first `?>` ends the declaration.
    const end = std.mem.findPos(u8, source, declaration_start.len, declaration_end);
    var scanner: Scanner = .{
        .parser = self,
        .source = if (end) |at| source[0 .. at + declaration_end.len] else source,
        .at = declaration_start.len,
        .reason = error.InvalidXmlDeclaration,
    };
    return read_fields(self, &scanner) catch |reason| {
        // XML §2.8, production 23: the declaration ends inside a value.
        return if (reason == error.NeedsMore and end != null) self.refuse(scanner.at + 1, scanner.reason) else reason;
    };
}

fn read_fields(self: *Parser, scanner: *Scanner) TokenError!Event {
    // XML §2.8, production 24.
    const version = try field(scanner, "version") orelse return scanner.refuse();
    if (!is_version(version)) return scanner.refuse_literal(version);
    const encoding = try field(scanner, "encoding");
    // XML §4.3.3, production 81.
    if (encoding) |name| if (!is_encoding_name(name)) return scanner.refuse_literal(name);
    const standalone = try field(scanner, "standalone");
    // XML §2.9, production 32.
    const is_standalone = if (standalone) |word| yes_or_no(word) orelse return scanner.refuse_literal(word) else null;
    _ = scanner.skip_spaces();
    if (!try scanner.take(declaration_end)) return scanner.refuse();
    if (encoding) |name| try check_encoding(self, name);
    self.version = if (std.mem.eql(u8, version, "1.1")) .@"1.1" else .@"1.0";
    self.is_standalone = is_standalone orelse false;
    self.cursor.at = scanner.at;
    return .{ .xml_declaration = .{ .version = version, .encoding = encoding, .standalone = is_standalone } };
}

/// The value of a field of the declaration, or null when another word stands there.
fn field(scanner: *Scanner, comptime name: []const u8) TokenError!?[]const u8 {
    const before = scanner.at;
    const has_space = scanner.skip_spaces();
    if (!try scanner.take(name)) {
        scanner.at = before;
        return null;
    }
    // XML §2.8, productions 24 and 25.
    if (!has_space) {
        scanner.at = before;
        return scanner.refuse();
    }
    _ = scanner.skip_spaces();
    if (!try scanner.take("=")) return scanner.refuse();
    _ = scanner.skip_spaces();
    return try scanner.literal();
}

fn is_version(text: []const u8) bool {
    const start_len = "1.".len;
    if (text.len <= start_len or !std.mem.startsWith(u8, text, "1.")) return false;
    for (text[start_len..]) |byte| {
        if (!std.ascii.isDigit(byte)) return false;
    }
    return true;
}

fn is_encoding_name(text: []const u8) bool {
    if (text.len == 0 or !std.ascii.isAlphabetic(text[0])) return false;
    for (text) |byte| {
        if (!std.ascii.isAlphanumeric(byte) and std.mem.indexOfScalar(u8, "._-", byte) == null) return false;
    }
    return true;
}

fn yes_or_no(text: []const u8) ?bool {
    if (std.mem.eql(u8, text, "yes")) return true;
    return if (std.mem.eql(u8, text, "no")) false else null;
}

fn check_encoding(self: *const Parser, name: []const u8) refusal.Error!void {
    const is_utf8 = std.ascii.eqlIgnoreCase(name, "UTF-8");
    // XML §4.3.3: a processor reads UTF-8 and UTF-16, and may refuse the others.
    if (!is_utf8 and !std.ascii.eqlIgnoreCase(name, "UTF-16")) return error.UnsupportedEncoding;
    // XML §4.3.3: a document has the encoding that it names.
    if (is_utf8 != (self.input.encoding == .utf8)) return error.EncodingMismatch;
}
