//! The names in a document (XML §2.3, XML Names §4).

const std = @import("std");
const characters = @import("../characters.zig");
const constants = @import("../constants.zig");
const Parser = @import("parser.zig").Parser;
const Name = @import("../event.zig").Name;
const scan = @import("../scan.zig");
const TokenError = @import("../cursor.zig").TokenError;
const utf8 = @import("utf8");

/// The name of an element or an attribute that starts at `start`. A byte always follows the name in `source`.
pub inline fn qualified(self: *Parser, source: []const u8, start: usize) TokenError!Name {
    const part = short_name(source, start) orelse return qualified_slow(self, source, start);
    const name = source[start..][0..part.len];
    if (part.colons == 0) return .{ .qualified = name };
    const local_start = part.colon() + 1;
    const is_plain = self.options.namespaces and !part.has_two_colons() and starts_ascii_name(scan.byte_at(name, local_start));
    return if (is_plain) .{ .qualified = name, .local_start = local_start } else qualified_slow(self, source, start);
}

/// The name that starts at `start` when it is ASCII and shorter than a block, as most are. A byte of ASCII follows
/// it in `source`.
inline fn short_name(source: []const u8, start: usize) ?scan.NamePart {
    const part = scan.name_part(scan.load(source, start));
    if (part.len == constants.block_len or !starts_ascii_name(scan.byte_at(source, start))) return null;
    const end = start + part.len;
    return if (end < source.len and source[end] < constants.non_ascii_min) part else null;
}

/// The length of such a name when it holds no colon.
pub inline fn short_name_len(source: []const u8, start: usize) ?usize {
    const part = short_name(source, start) orelse return null;
    return if (part.colons == 0) part.len else null;
}

inline fn starts_ascii_name(byte: u8) bool {
    return (byte | constants.lowercase_bit) -% 'a' <= 'z' - 'a' or byte == '_';
}

fn qualified_slow(self: *Parser, source: []const u8, start: usize) TokenError!Name {
    const end = try name_end(self, source, start);
    const name = source[start..end];
    if (!self.options.namespaces) return .{ .qualified = name };
    const colon = std.mem.indexOfScalar(u8, name, ':') orelse return .{ .qualified = name };
    const local = name[colon + 1 ..];
    // XML Names §4: a prefix and a local name are names with no colon.
    if (colon == 0 or std.mem.indexOfScalar(u8, local, ':') != null or !starts_with_name(local)) {
        return self.refuse(start + colon, error.InvalidQualifiedName);
    }
    return .{ .qualified = name, .local_start = colon + 1 };
}

fn starts_with_name(text: []const u8) bool {
    const len = utf8.character_len(text) orelse return false;
    return characters.starts_name(utf8.decode(text[0..len]));
}

/// The end of the name that starts at `start`. A byte always follows it in `source`.
pub fn name_end(self: *Parser, source: []const u8, start: usize) TokenError!usize {
    if (start == source.len) return error.NeedsMore;
    // XML §2.3, production 5: a name starts with fewer characters than it goes on with.
    if (!starts_with_name(source[start..])) return self.refuse(start, error.InvalidName);
    return token_end(source, start);
}

/// The end of the characters that a name may hold, from `start` (XML §2.3, production 7).
pub fn token_end(source: []const u8, start: usize) TokenError!usize {
    var at = start;
    while (at < source.len) {
        const part = scan.name_part(scan.load(source, at));
        at += part.len;
        if (part.len == constants.block_len) continue;
        if (at == source.len) break;
        if (source[at] < constants.non_ascii_min) return at;
        const len = utf8.character_len(source[at..]) orelse break;
        if (!characters.continues_name(utf8.decode(source[at..][0..len]))) return at;
        at += len;
    }
    return error.NeedsMore;
}

/// The end of a name that is no element's and no attribute's: that of an entity, a notation or a target.
pub fn ncname_end(self: *Parser, source: []const u8, start: usize) TokenError!usize {
    const end = try name_end(self, source, start);
    if (self.options.namespaces) {
        if (std.mem.indexOfScalar(u8, source[start..end], ':')) |colon| {
            // XML Names §7: these names hold no colon.
            return self.refuse(start + colon, error.InvalidQualifiedName);
        }
    }
    return end;
}

/// Whether `text` stands at `at`. The text may end before that is known.
pub inline fn starts_with(source: []const u8, at: usize, comptime text: []const u8) TokenError!bool {
    const left = source[at..];
    if (left.len >= text.len) return std.mem.eql(u8, left[0..text.len], text);
    if (std.mem.startsWith(u8, text, left)) return error.NeedsMore;
    return false;
}

/// The byte at `at`, which the text may not hold yet.
pub inline fn require_byte(source: []const u8, at: usize) TokenError!u8 {
    if (at >= source.len) return error.NeedsMore;
    return source[at];
}
