//! The document type declaration (XML §2.8). The parser reads the part inside the document, and never opens the
//! part outside it.

const std = @import("std");
const assert = std.debug.assert;
const Event = @import("../event.zig").Event;
const Parser = @import("parser.zig").Parser;
const parser_declaration = @import("parser_declaration.zig");
const parser_markup = @import("parser_markup.zig");
const parser_name = @import("parser_name.zig");
const parser_value = @import("parser_value.zig");
const scan = @import("../scan.zig");
const TokenError = @import("../cursor.zig").TokenError;
const Scanner = @import("parser_scanner.zig").Scanner;

pub const keyword = "<!DOCTYPE";

/// The start of the declaration, up to its `[` or its `>` (XML §2.8, production 28).
pub fn start(self: *Parser, source: []const u8, at: usize) TokenError!Event {
    // No rule of XML: the program allows no document type.
    if (!self.options.allow_doctype) return self.refuse(at, error.DoctypeNotAllowed);
    var scanner: Scanner = .{ .parser = self, .source = source, .at = at + keyword.len };
    try scanner.require_spaces();
    const name = try scanner.qualified_name();
    const has_space = scanner.skip_spaces();
    var out: parser_value.Output = .{ .buffer = self.memory.decoded_text, .full_error = error.DecodedTextTooLong };
    const external = try parser_declaration.external_id(&scanner, .system_required, &out);
    if (external != null and !has_space) return scanner.refuse();
    _ = scanner.skip_spaces();
    self.stage = switch (try scanner.byte()) {
        '[' => .subset,
        '>' => .prolog,
        else => return scanner.refuse(),
    };
    self.has_doctype = true;
    self.may_declare_more = external != null;
    self.cursor.at = scanner.at + 1;
    return .{ .doctype = .{ .name = name, .external_id = external orelse .{} } };
}

/// The next comment or instruction between the brackets, or null after a declaration.
pub fn next(self: *Parser) TokenError!?Event {
    self.cursor.at = scan.space_end(self.cursor.source, self.cursor.at);
    self.start_token();
    const source = self.view();
    const at = self.cursor.at;
    if (at == source.len and self.open_entity_count > 0) {
        self.leave_entity();
        return null;
    }
    switch (try parser_name.require_byte(source, at)) {
        '<' => {},
        '%' => return parameter_entity(self, source, at),
        ']' => if (self.open_entity_count == 0) {
            self.stage = .subset_end;
            self.cursor.at = at + 1;
            return null;
        } else return error.InvalidDeclaration, // XML §2.8, PE Between Declarations.
        // XML §2.8, production 28b: declarations and white space alone stand between the brackets.
        else => return self.refuse(at, error.InvalidDeclaration),
    }
    if (try parser_markup.next(self, source, at)) |event| return event;
    try parser_declaration.read(self, source, at);
    return null;
}

/// The end of the declaration, after its `]`.
pub fn end(self: *Parser) TokenError!?Event {
    assert(self.open_entity_count == 0);
    self.cursor.at = scan.space_end(self.cursor.source, self.cursor.at);
    self.start_token();
    const at = self.cursor.at;
    // XML §2.8, production 28.
    if (try parser_name.require_byte(self.cursor.source, at) != '>') return self.refuse(at, error.InvalidDeclaration);
    self.cursor.at = at + 1;
    self.stage = .prolog;
    return null;
}

/// Reads the declarations of a parameter entity, or notes that the parser cannot (XML §4.4.8).
fn parameter_entity(self: *Parser, source: []const u8, at: usize) TokenError!?Event {
    const name_start = at + 1;
    const name_end = try parser_name.ncname_end(self, source, name_start);
    // XML §4.1, production 69.
    if (try parser_name.require_byte(source, name_end) != ';') return self.refuse(at, error.InvalidReference);
    const back = name_end + 1;
    self.may_declare_more = true;
    if (self.declarations.find(.parameter_entity, source[name_start..name_end])) |entity| {
        if (entity.value) |text| {
            try self.enter_entity(.parameter_entity, entity.name, text, back);
            return null;
        }
    }
    self.has_unread_part = true;
    self.cursor.at = back;
    return null;
}
