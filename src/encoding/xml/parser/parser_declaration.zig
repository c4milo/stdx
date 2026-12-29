//! The declarations inside a document type declaration (XML §3.2, §3.3, §4.2, §4.7).

const std = @import("std");
const declaration = @import("../declaration.zig");
const ExternalId = @import("../event.zig").ExternalId;
const Parser = @import("parser.zig").Parser;
const parser_content_model = @import("parser_content_model.zig");
const parser_name = @import("parser_name.zig");
const parser_reference = @import("parser_reference.zig");
const parser_value = @import("parser_value.zig");
const pending = @import("../pending.zig");
const refusal = @import("../refusal.zig");
const scan = @import("../scan.zig");
const TokenError = @import("../cursor.zig").TokenError;
const Scanner = @import("parser_scanner.zig").Scanner;

/// Reads the declaration that starts at `at`, and passes it.
pub fn read(self: *Parser, source: []const u8, at: usize) TokenError!void {
    const kinds = .{ .{ "<!ENTITY", read_entity }, .{ "<!ATTLIST", read_attributes }, .{ "<!ELEMENT", read_element }, .{ "<!NOTATION", read_notation } };
    inline for (kinds) |kind| {
        if (try parser_name.starts_with(source, at, kind[0])) {
            // The declaration changes the table, so the parser reads it once, when all of it is there.
            const end = pending.declaration_end(source, at) orelse return error.NeedsMore;
            var scanner: Scanner = .{ .parser = self, .source = source[0..end], .at = at + kind[0].len };
            read_whole(&scanner, kind[1]) catch |reason| {
                return if (reason == error.NeedsMore) self.refuse(at, error.InvalidDeclaration) else reason;
            };
            self.cursor.at = end;
            return;
        }
    }
    // XML §2.8, production 29.
    return self.refuse(at, error.InvalidDeclaration);
}

fn read_whole(scanner: *Scanner, comptime read_kind: fn (*Scanner) TokenError!void) TokenError!void {
    try scanner.require_spaces();
    try read_kind(scanner);
    _ = scanner.skip_spaces();
    if (!try scanner.take(">") or scanner.at != scanner.source.len) return scanner.refuse();
}

/// Whether the parser takes the declarations of entities and attributes (XML §5.1).
fn takes_declarations(self: *const Parser) bool {
    return !self.has_unread_part or self.is_standalone;
}

/// Bytes of the declaration, where they stay as long as the document. An entity's text already does.
fn keep(self: *Parser, bytes: []const u8) refusal.Error![]const u8 {
    if (self.open_entity_count > 0 or !self.is_buffered()) return bytes;
    return self.declarations.keep(bytes);
}

/// The rest of the memory for declarations.
fn output(self: *Parser) parser_value.Output {
    return .{ .buffer = self.declarations.text[self.declarations.text_len..], .full_error = error.TooManyDeclarations };
}

fn keep_output(self: *Parser, out: *const parser_value.Output) []const u8 {
    self.declarations.text_len += out.len;
    return out.buffer[0..out.len];
}

/// XML §4.2, productions 70 to 76.
fn read_entity(scanner: *Scanner) TokenError!void {
    const self = scanner.parser;
    const is_parameter = try scanner.take("%");
    if (is_parameter) try scanner.require_spaces();
    var entity: declaration.Declaration = .{
        .kind = if (is_parameter) .parameter_entity else .entity,
        .name = try scanner.ncname(),
        .is_in_parameter_entity = self.open_entity_count > 0,
    };
    try scanner.require_spaces();
    var out = output(self);
    if (try external_id(scanner, .system_required, &out)) |external| {
        entity.external_id = external;
        if (!is_parameter) entity.notation = try read_notation_name(scanner);
    } else {
        try read_entity_value(scanner, &out);
        entity.value = out.buffer[0..out.len];
    }
    if (!takes_declarations(self)) return;
    const text_start = self.declarations.text_len;
    _ = keep_output(self, &out);
    entity.name = try keep(self, entity.name);
    if (entity.notation) |name| entity.notation = try keep(self, name);
    if (entity.external_id.system_id) |system| entity.external_id.system_id = try keep(self, system);
    try self.declarations.add(entity, text_start);
}

/// The notation of an unparsed entity, when the declaration names one (XML §4.2.2, production 76).
fn read_notation_name(scanner: *Scanner) TokenError!?[]const u8 {
    const has_space = scanner.skip_spaces();
    if (!try scanner.take("NDATA")) return null;
    if (!has_space) return scanner.refuse();
    try scanner.require_spaces();
    return try scanner.ncname();
}

/// Writes the replacement text of an entity: its references to characters replaced, and those to entities as
/// they are (XML §4.5).
fn read_entity_value(scanner: *Scanner, out: *parser_value.Output) TokenError!void {
    const self = scanner.parser;
    const literal = try scanner.literal();
    // Each place below counts from the start of the source, so that a refusal names it.
    const end = scanner.at - 1;
    const source = scanner.source[0..end];
    var at = end - literal.len;
    while (at < end) {
        switch (source[at]) {
            // XML §2.8, PEs in Internal Subset.
            '%' => return self.refuse(at, error.ParameterEntityInDeclaration),
            '&' => at = try copy_reference(self, source, at, out),
            '\r' => {
                try out.append(if (self.has_line_ends()) "\n" else "\r");
                at += if (self.has_line_ends() and scan.byte_at(source, at + 1) == '\n') "\r\n".len else 1;
            },
            else => {
                try out.append(source[at..][0..1]);
                at += 1;
            },
        }
    }
}

fn copy_reference(self: *Parser, source: []const u8, at: usize, out: *parser_value.Output) TokenError!usize {
    const reference = parser_reference.read(self, source, at) catch |reason| {
        // XML §2.3, production 9: a reference ends inside the value.
        return if (reason == error.NeedsMore) self.refuse(at, error.InvalidReference) else reason;
    };
    if (source[at + 1] == '#') try out.append_character(reference.target.character) else try out.append(source[at..reference.end]);
    return reference.end;
}

/// Which identifiers a declaration must have.
const Identifiers = enum {
    system_required,
    /// A notation may have a public identifier alone (XML §4.7, production 83).
    public_is_enough,
};

/// The identifiers of something outside the document (XML §4.2.2, production 75), or null when no `SYSTEM` and
/// no `PUBLIC` stands here. The public one is written into `out`.
pub fn external_id(scanner: *Scanner, identifiers: Identifiers, out: *parser_value.Output) TokenError!?ExternalId {
    if (try scanner.take("SYSTEM")) {
        try scanner.require_spaces();
        return .{ .system_id = try read_system_id(scanner, out) };
    }
    if (!try scanner.take("PUBLIC")) return null;
    try scanner.require_spaces();
    const public = try read_public_id(scanner, out);
    const has_space = scanner.skip_spaces();
    const next = try scanner.byte();
    if (identifiers == .public_is_enough and next == '>') return .{ .public_id = public };
    if (!has_space) return scanner.refuse();
    return .{ .public_id = public, .system_id = try read_system_id(scanner, out) };
}

/// A system identifier. One with a carriage return is written into `out` (XML §2.11).
fn read_system_id(scanner: *Scanner, out: *parser_value.Output) TokenError![]const u8 {
    return parser_value.without_returns(scanner.parser, try scanner.literal(), out);
}

/// Writes a public identifier with one space for each run of white space, and none at its ends (XML §4.2.2).
fn read_public_id(scanner: *Scanner, out: *parser_value.Output) TokenError![]const u8 {
    const start = scanner.at;
    const literal = try scanner.literal();
    const out_start = out.len;
    for (literal) |byte| {
        if (!is_public_character(byte)) {
            scanner.at = start;
            // XML §2.3, production 13.
            return scanner.refuse();
        }
        try out.append(if (scan.is_space(byte)) " " else &.{byte});
    }
    out.len = out_start + parser_value.collapse_spaces(out.buffer[out_start..out.len]);
    return out.buffer[out_start..out.len];
}

fn is_public_character(byte: u8) bool {
    if (std.ascii.isAlphanumeric(byte)) return true;
    return std.mem.indexOfScalar(u8, " \r\n-'()+,./:=?;!*#@$_%", byte) != null;
}

/// XML §4.7, production 82.
fn read_notation(scanner: *Scanner) TokenError!void {
    const self = scanner.parser;
    const name = try scanner.ncname();
    try scanner.require_spaces();
    var out = output(self);
    var external = try external_id(scanner, .public_is_enough, &out) orelse return scanner.refuse();
    const text_start = self.declarations.text_len;
    _ = keep_output(self, &out);
    if (external.system_id) |system| external.system_id = try keep(self, system);
    try self.declarations.add(.{ .kind = .notation, .name = try keep(self, name), .external_id = external }, text_start);
}

/// XML §3.2, production 45.
fn read_element(scanner: *Scanner) TokenError!void {
    _ = try scanner.qualified_name();
    try scanner.require_spaces();
    try parser_content_model.read(scanner);
}

/// XML §3.3, productions 52 and 53.
fn read_attributes(scanner: *Scanner) TokenError!void {
    const self = scanner.parser;
    const element = try scanner.qualified_name();
    const text_start = self.declarations.text_len;
    const count = self.declarations.count;
    const kept_element = if (takes_declarations(self)) try keep(self, element) else element;
    var has_space = scanner.skip_spaces();
    while (try scanner.byte() != '>') : (has_space = scanner.skip_spaces()) {
        // XML §3.3, production 53: white space stands before each attribute.
        if (!has_space) return scanner.refuse();
        try read_attribute(scanner, kept_element);
    }
    // No declaration holds the element's name when an earlier one declared each attribute.
    if (self.declarations.count == count) self.declarations.text_len = text_start;
}

fn read_attribute(scanner: *Scanner, element: []const u8) TokenError!void {
    const self = scanner.parser;
    const name = try scanner.qualified_name();
    try scanner.require_spaces();
    const is_tokenized = try read_attribute_type(scanner);
    try scanner.require_spaces();
    var out = output(self);
    const has_default = try read_default_value(scanner, &out);
    if (!takes_declarations(self)) return;
    if (is_tokenized) out.len = parser_value.collapse_spaces(out.buffer[0..out.len]);
    const text_start = self.declarations.text_len;
    const value = keep_output(self, &out);
    try self.declarations.add(.{
        .kind = .attribute,
        .element = element,
        .name = try keep(self, name),
        .value = if (has_default) value else null,
        .is_tokenized = is_tokenized,
    }, text_start);
}

/// Reads the type of an attribute (XML §3.3.1). Whether it is another one than CDATA.
fn read_attribute_type(scanner: *Scanner) TokenError!bool {
    if (try scanner.byte() == '(') {
        try read_enumeration(scanner, Scanner.nmtoken);
        return true;
    }
    const start = scanner.at;
    const word = try scanner.nmtoken();
    if (std.mem.eql(u8, word, "CDATA")) return false;
    if (std.mem.eql(u8, word, "NOTATION")) {
        try scanner.require_spaces();
        try read_enumeration(scanner, Scanner.ncname);
        return true;
    }
    for ([_][]const u8{ "ID", "IDREF", "IDREFS", "ENTITY", "ENTITIES", "NMTOKEN", "NMTOKENS" }) |name| {
        if (std.mem.eql(u8, word, name)) return true;
    }
    scanner.at = start;
    // XML §3.3.1, production 54.
    return scanner.refuse();
}

/// Reads `(a|b)` (XML §3.3.1, productions 58 and 59).
fn read_enumeration(scanner: *Scanner, comptime read_item: fn (*Scanner) TokenError![]const u8) TokenError!void {
    if (!try scanner.take("(")) return scanner.refuse();
    var has_more = true;
    while (has_more) {
        _ = scanner.skip_spaces();
        _ = try read_item(scanner);
        _ = scanner.skip_spaces();
        has_more = try scanner.take("|");
    }
    if (!try scanner.take(")")) return scanner.refuse();
}

/// Reads the default of an attribute into `out` (XML §3.3.2, production 60). Whether it has one.
fn read_default_value(scanner: *Scanner, out: *parser_value.Output) TokenError!bool {
    const self = scanner.parser;
    if (try scanner.take("#REQUIRED") or try scanner.take("#IMPLIED")) return false;
    if (try scanner.take("#FIXED")) try scanner.require_spaces();
    const start = scanner.at + 1;
    const literal = try scanner.literal();
    if (takes_declarations(self)) {
        // The literal ends at the first quote, and so does its value.
        _ = try parser_value.decode(self, scanner.source, start, scanner.source[scanner.at - 1], out);
        // XML §4.1, Entity Declared: the declaration of an entity stands before a default that names it.
        if (out.has_skipped_entity) return self.refuse(start, error.UndeclaredEntity);
    } else {
        try check_unused_default(self, scanner.source[0 .. start + literal.len + 1], start);
    }
    return true;
}

/// Checks a default that the parser does not take, from `start` to the quote that ends `source`. The parser does
/// not know each entity here, so it checks how a reference is written and not what it names.
fn check_unused_default(self: *Parser, source: []const u8, start: usize) TokenError!void {
    var at = start;
    while (std.mem.findAnyPos(u8, source, at, "<&")) |found| {
        // XML §3.1, No < in Attribute Values.
        if (source[found] == '<') return self.refuse(found, error.LessThanInAttribute);
        at = (try parser_reference.read(self, source, found)).end;
    }
}
