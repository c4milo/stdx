//! Which bytes a token may hold. The parser reads each token that passes as the same token.

const std = @import("std");
const characters = @import("../characters.zig");
const constants = @import("../constants.zig");
const event = @import("../event.zig");
const platform = @import("platform");
const refusal = @import("../refusal.zig");
const scan = @import("../scan.zig");
const utf8 = @import("utf8");

const Error = refusal.EncodeError;
const Version = characters.Version;

/// Refuses a text or a value with a character that no document may hold (XML §2.2, and XML 1.1 §2.2).
pub inline fn text(bytes: []const u8, version: Version, features: platform.CpuFeatures) Error!void {
    var at: usize = 0;
    while (at < bytes.len) : (at += constants.block_len) {
        const block = scan.load(bytes, at);
        const is_plain = @min(bytes.len - at, constants.block_len) <= scan.first_true(scan.controls(block) | scan.not_ascii(block));
        if (!is_plain) return rest_of_text(bytes[at..], version, features);
    }
}

/// `text` from the first block that holds a byte that is not ASCII, or a control character that XML 1.0 refuses. Each
/// byte before is ASCII, so a character starts there.
noinline fn rest_of_text(bytes: []const u8, version: Version, features: platform.CpuFeatures) Error!void {
    // XML 1.1 §2.2: a reference can name each control character except U+0000.
    const checked = if (version == .@"1.1") characters.check_each(bytes, true, version) else characters.check(bytes, true, features);
    if (checked.refused) |reason| return @errorCast(reason);
}

/// The name of an element or of an attribute, in its two parts (XML §2.3, XML Names §4).
pub inline fn qualified_name(bytes: []const u8, has_namespaces: bool) Error!event.Name {
    const part = scan.name_part(scan.load(bytes, 0));
    // Most names are ASCII, shorter than a block, and hold one colon at most.
    if (part.len == bytes.len and bytes.len > 0 and starts_name(bytes)) {
        if (part.colons == 0 or !has_namespaces) return .{ .qualified = bytes };
        const local_start = part.colon() + 1;
        if (!part.has_two_colons() and local_start > 1 and starts_name(bytes[local_start..])) return .{ .qualified = bytes, .local_start = local_start };
    }
    try name(bytes);
    if (!has_namespaces) return .{ .qualified = bytes };
    const colon = std.mem.indexOfScalar(u8, bytes, ':') orelse return .{ .qualified = bytes };
    const local = bytes[colon + 1 ..];
    // XML Names §4: a prefix and a local name are names with no colon.
    if (colon == 0 or std.mem.indexOfScalar(u8, local, ':') != null or !starts_name(local)) return error.InvalidQualifiedName;
    return .{ .qualified = bytes, .local_start = colon + 1 };
}

/// Refuses what is no name (XML §2.3, production 5).
pub fn name(bytes: []const u8) Error!void {
    // XML §2.3, productions 4 and 4a.
    if (!starts_name(bytes) or name_len(bytes) < bytes.len) return error.InvalidName;
}

/// The bytes of the characters that a name may hold, at the start of `bytes`.
fn name_len(bytes: []const u8) usize {
    var at: usize = 0;
    // The blocks of ASCII that a name may hold.
    while (at < bytes.len and scan.name_part(scan.load(bytes, at)).len == constants.block_len) at += constants.block_len;
    while (at < bytes.len) {
        const len = utf8.character_len(bytes[at..]) orelse return at;
        if (!characters.continues_name(utf8.decode(bytes[at..][0..len]))) return at;
        at += len;
    }
    return at;
}

inline fn starts_name(bytes: []const u8) bool {
    if (bytes.len > 0 and std.ascii.isAlphabetic(bytes[0])) return true;
    const len = utf8.character_len(bytes) orelse return false;
    return characters.starts_name(utf8.decode(bytes[0..len]));
}

/// Refuses a comment that a parser would not read back (XML §2.5).
pub fn comment(bytes: []const u8, version: Version, features: platform.CpuFeatures) Error!void {
    try text(bytes, version, features);
    // XML §2.5, production 15.
    if (std.mem.indexOf(u8, bytes, "--") != null or std.mem.endsWith(u8, bytes, "-")) return error.InvalidComment;
    // XML §2.11: a parser would change a character.
    if (!stays_as_it_is(bytes, version)) return error.InvalidComment;
}

/// Refuses a processing instruction that a parser would not read back (XML §2.6).
pub fn instruction(token: event.ProcessingInstruction, has_namespaces: bool, version: Version, features: platform.CpuFeatures) Error!void {
    try name(token.target);
    // XML Names §7: a target holds no colon.
    if (has_namespaces and std.mem.indexOfScalar(u8, token.target, ':') != null) return error.InvalidQualifiedName;
    // XML §2.6, production 17.
    if (std.ascii.eqlIgnoreCase(token.target, "xml")) return error.ReservedTarget;
    try text(token.data, version, features);
    const starts_with_space = token.data.len > 0 and scan.is_space(token.data[0]);
    // XML §2.6, production 16. The white space before the data is no part of it.
    if (starts_with_space or std.mem.indexOf(u8, token.data, "?>") != null) return error.InvalidProcessingInstruction;
    // XML §2.11: a parser would change a character.
    if (!stays_as_it_is(token.data, version)) return error.InvalidProcessingInstruction;
}

/// Refuses a document type declaration that breaks its grammar (XML §2.8, production 28).
pub fn doctype(token: event.Doctype, has_namespaces: bool, version: Version, features: platform.CpuFeatures) Error!void {
    _ = try qualified_name(token.name, has_namespaces);
    const system_id = token.external_id.system_id orelse {
        // XML §4.2.2, production 75: a system identifier follows a public one.
        return if (token.external_id.public_id == null) {} else error.InvalidDeclaration;
    };
    try text(system_id, version, features);
    const has_both_quotes = std.mem.indexOfScalar(u8, system_id, '"') != null and std.mem.indexOfScalar(u8, system_id, '\'') != null;
    // XML §2.3, production 11: one of the two quotes stands around it.
    if (has_both_quotes or !stays_as_it_is(system_id, version)) return error.InvalidDeclaration;
    // XML §4.2.2: a parser gives a public identifier with single spaces.
    if (token.external_id.public_id) |public_id| if (!is_public_id(public_id)) return error.InvalidDeclaration;
}

/// Whether each byte may stand in a public identifier (XML §2.3, production 13), and a parser changes no space of it. A
/// parser removes a space at an end, and writes one space for several (XML §4.2.2).
fn is_public_id(bytes: []const u8) bool {
    var is_after_space = true;
    for (bytes) |byte| {
        const is_space = scan.is_space(byte);
        if (!characters.is_public_character(byte) or (is_space and (is_after_space or byte != ' '))) return false;
        is_after_space = is_space;
    }
    return bytes.len == 0 or !is_after_space;
}

/// Whether a parser reads each character as itself, where no reference may stand (XML §2.11, and XML 1.1 §2.2). `bytes` is
/// UTF-8.
fn stays_as_it_is(bytes: []const u8, version: Version) bool {
    if (version == .@"1.0") return std.mem.indexOfScalar(u8, bytes, '\r') == null;
    var at: usize = 0;
    while (at < bytes.len) {
        const len = utf8.character_len(bytes[at..]).?;
        if (characters.is_reference_only(utf8.decode(bytes[at..][0..len]), .@"1.1")) return false;
        at += len;
    }
    return true;
}
