//! The rules of namespaces, and the hash of a name, that the parser and the encoder share (XML Names §3, §5).

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");
const characters = @import("characters.zig");
const event = @import("event.zig");
const Namespace = @import("memory.zig").Namespace;
const scan = @import("scan.zig");

pub const xmlns = "xmlns";

/// Whether an attribute declares a namespace (XML Names §3).
pub inline fn is_declaration(name: event.Name) bool {
    if (name.qualified.len < xmlns.len or name.qualified[0] != 'x') return false;
    const word = if (name.local_start > 0) name.prefix() else name.qualified;
    return std.mem.eql(u8, word, xmlns);
}

/// Refuses a declaration of `prefix`, or of the default namespace when it has no bytes. True when it declares the
/// prefix `xml` again, which changes nothing.
pub fn check_declaration(prefix: []const u8, namespace: []const u8, version: characters.Version) error{InvalidNamespace}!bool {
    const is_xml = std.mem.eql(u8, prefix, "xml");
    // XML Names §3, Reserved Prefixes and Namespace Names.
    if (is_xml != std.mem.eql(u8, namespace, constants.xml_namespace)) return error.InvalidNamespace;
    // XML Names §3, Reserved Prefixes and Namespace Names.
    if (std.mem.eql(u8, prefix, xmlns) or std.mem.eql(u8, namespace, constants.xmlns_namespace)) return error.InvalidNamespace;
    // XML Names §5, No Prefix Undeclaring. The names of XML 1.1 may do it (XML Names 1.1 §6.1).
    if (prefix.len > 0 and namespace.len == 0 and version == .@"1.0") return error.InvalidNamespace;
    return is_xml;
}

/// The namespace of a prefix, or null when no declaration in `scope` names it. No bytes ask for the default one.
pub fn find(scope: []const Namespace, prefix: []const u8) ?[]const u8 {
    var index = scope.len;
    while (index > 0) {
        index -= 1;
        const namespace = &scope[index];
        // A declaration with no name takes the prefix away (XML Names 1.1 §6.1).
        if (scan.eql(namespace.prefix, prefix)) return if (namespace.name.len > 0) namespace.name else null;
    }
    return if (std.mem.eql(u8, prefix, "xml")) constants.xml_namespace else null;
}

/// Odd numbers that give the common names of one tag different hashes, as `id`, `class` and `href`.
const last_byte_factor = 5;
const len_factor = 11;

/// A bit for the hash of a name, from its length and two of its bytes.
pub inline fn name_hash_bit(name: []const u8) u64 {
    assert(name.len > 0);
    const mixed = name[0] ^ (name[name.len - 1] *% last_byte_factor) ^ @as(u8, @truncate(name.len *% len_factor));
    return @as(u64, 1) << @as(u6, @truncate(mixed));
}
