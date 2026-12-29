//! References to characters and to entities (XML §4.1).

const std = @import("std");
const characters = @import("../characters.zig");
const constants = @import("../constants.zig");
const Declaration = @import("../declaration.zig").Declaration;
const Parser = @import("parser.zig").Parser;
const parser_name = @import("parser_name.zig");
const refusal = @import("../refusal.zig");
const TokenError = @import("../cursor.zig").TokenError;

pub const Reference = struct {
    /// The byte after its `;`.
    end: usize,
    target: union(enum) {
        character: u21,
        entity: []const u8,
    },
};

/// The reference whose `&` stands at `start`. A predefined entity comes as its character.
pub fn read(self: *Parser, source: []const u8, start: usize) TokenError!Reference {
    if (read_predefined(source, start)) |found| return .{ .end = start + found.len, .target = .{ .character = found.character[0] } };
    if (try parser_name.starts_with(source, start, "&#")) return read_character(self, source, start);
    const name_start = start + 1;
    const end = parser_name.ncname_end(self, source, name_start) catch |reason| switch (reason) {
        // XML §2.4: a `&` that starts no reference stands as `&amp;`.
        error.InvalidName => return self.refuse(start, error.InvalidReference),
        else => return reason,
    };
    // XML §4.1, production 68: `;` ends a reference.
    if (source[end] != ';') return self.refuse(start, error.InvalidReference);
    const name = source[name_start..end];
    return .{ .end = end + 1, .target = .{ .entity = name } };
}

const Predefined = struct {
    /// The bytes of the reference.
    len: usize,
    character: []const u8,
};

/// The reference at `start` when it names a predefined entity (XML §4.6). It is null also where the text cuts one.
pub inline fn read_predefined(source: []const u8, start: usize) ?Predefined {
    const references = .{ .{ "&lt;", "<" }, .{ "&gt;", ">" }, .{ "&amp;", "&" }, .{ "&quot;", "\"" }, .{ "&apos;", "'" } };
    inline for (references) |reference| {
        const len = reference[0].len;
        if (source.len - start >= len and std.mem.eql(u8, source[start..][0..len], reference[0])) return .{ .len = len, .character = reference[1] };
    }
    return null;
}

fn read_character(self: *Parser, source: []const u8, start: usize) TokenError!Reference {
    const is_hexadecimal = try parser_name.starts_with(source, start, "&#x");
    const base: u8 = if (is_hexadecimal) constants.hexadecimal else constants.decimal;
    const digits_start = start + if (is_hexadecimal) "&#x".len else "&#".len;
    var at = digits_start;
    var code_point: u32 = 0;
    while (try parser_name.require_byte(source, at) != ';') : (at += 1) {
        // XML §4.1, production 66: digits alone stand before the `;`.
        const digit = std.fmt.charToDigit(source[at], base) catch return self.refuse(start, error.InvalidReference);
        // A number past the last code point stays past it, however many digits follow.
        code_point = @min(code_point * base + digit, constants.code_point_max + 1);
    }
    // XML §4.1, production 66: at least one digit.
    if (at == digits_start) return self.refuse(start, error.InvalidReference);
    // XML §4.1, Legal Character: the document could hold the character itself.
    if (!characters.is_character(code_point, self.version)) return self.refuse(start, error.InvalidCharacterReference);
    return .{ .end = at + 1, .target = .{ .character = @intCast(code_point) } };
}

/// The declaration of an entity that a document names, or null when a part of the document type that the
/// parser did not read may declare it.
pub fn find_entity(self: *Parser, name: []const u8) refusal.Error!?*const Declaration {
    // The rule of a standalone document holds outside the parameter entities alone.
    const is_standalone = self.is_standalone and !self.is_in_parameter_entity();
    const is_strict = is_standalone or !self.may_declare_more;
    const found = self.declarations.find(.entity, name);
    if (found) |declaration| {
        if (!(is_standalone and declaration.is_in_parameter_entity)) return declaration;
    }
    // XML §4.1, Entity Declared.
    return if (is_strict) error.UndeclaredEntity else null;
}
