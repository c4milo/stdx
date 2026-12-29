//! Namespaces in XML: the declarations in scope, and the namespace of each name (XML Names §3, §5, §6).

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("../constants.zig");
const event_module = @import("../event.zig");
const Parser = @import("parser.zig").Parser;
const refusal = @import("../refusal.zig");
const scan = @import("../scan.zig");
const Tag = @import("parser_tag.zig").Tag;
const parser_tag = @import("parser_tag.zig");

const Error = refusal.Error;
const Name = event_module.Name;

const xmlns = "xmlns";

/// Whether an attribute declares a namespace (XML Names §3).
pub inline fn is_declaration(name: Name) bool {
    if (name.qualified.len < xmlns.len or name.qualified[0] != 'x') return false;
    const word = if (name.local_start > 0) name.prefix() else name.qualified;
    return std.mem.eql(u8, word, xmlns);
}

/// Declares the namespaces of a tag, and then gives the tag's names their namespaces.
pub inline fn resolve(self: *Parser, element: *Name, tag: *const Tag) Error!void {
    if (tag.has_prefix or tag.declares_namespace) try resolve_attributes(self, tag);
    element.namespace = if (element.local_start == 0) self.default_namespace else try find_element(self, element.prefix());
}

fn find_element(self: *const Parser, prefix: []const u8) Error![]const u8 {
    // XML Names §3: no element has the prefix `xmlns`.
    if (std.mem.eql(u8, prefix, xmlns)) return error.InvalidNamespace;
    // XML Names §5, Prefix Declared.
    return find(self, prefix) orelse error.UndeclaredPrefix;
}

fn resolve_attributes(self: *Parser, tag: *const Tag) Error!void {
    const attributes = self.memory.attributes[0..tag.count];
    if (tag.declares_namespace) {
        for (attributes) |*attribute| {
            if (is_declaration(attribute.name)) try declare(self, attribute);
        }
    }
    var seen_names: u64 = 0;
    for (attributes, 0..) |*attribute, index| {
        // A name with no prefix is in no namespace, whatever the default is (XML Names §6.2).
        if (attribute.name.local_start == 0 or attribute.name.namespace.len > 0) continue;
        // XML Names §5, Prefix Declared.
        attribute.name.namespace = find(self, attribute.name.prefix()) orelse return error.UndeclaredPrefix;
        const bit = parser_tag.name_hash_bit(attribute.name.local());
        if (seen_names & bit != 0) try check_unique(attributes[0..index], attribute.name);
        seen_names |= bit;
    }
}

fn check_unique(attributes: []const event_module.Attribute, name: Name) Error!void {
    for (attributes) |attribute| {
        // XML Names §6.3, Attributes Unique.
        if (attribute.name.local_start > 0 and attribute.name.is(name.namespace, name.local())) return error.DuplicateAttribute;
    }
}

fn declare(self: *Parser, attribute: *event_module.Attribute) Error!void {
    // The namespace is the whole value (XML Names §3), and the parser does not know all of this one.
    if (attribute.has_skipped_entity) return error.SkippedEntityInNamespace;
    const prefix = if (attribute.name.local_start > 0) attribute.name.local() else "";
    const namespace = attribute.value;
    attribute.name.namespace = constants.xmlns_namespace;
    const is_xml = std.mem.eql(u8, prefix, "xml");
    // XML Names §3, Reserved Prefixes and Namespace Names.
    if (is_xml != std.mem.eql(u8, namespace, constants.xml_namespace)) return error.InvalidNamespace;
    // XML Names §3, Reserved Prefixes and Namespace Names.
    if (std.mem.eql(u8, prefix, xmlns) or std.mem.eql(u8, namespace, constants.xmlns_namespace)) return error.InvalidNamespace;
    // XML Names §5, No Prefix Undeclaring. The names of XML 1.1 may do it (XML Names 1.1 §6.1).
    if (prefix.len > 0 and namespace.len == 0 and self.version == .@"1.0") return error.InvalidNamespace;
    if (is_xml) return;
    if (self.namespace_count == self.memory.namespaces.len) return error.TooManyNamespaces;
    const kept = try keep(self, namespace);
    self.memory.namespaces[self.namespace_count] = .{
        .prefix = if (self.is_buffered()) try keep(self, prefix) else prefix,
        .name = kept,
    };
    self.namespace_count += 1;
    if (prefix.len == 0) self.default_namespace = kept;
}

/// The namespace of a prefix, or null when no declaration in scope names it. No bytes ask for the default one.
pub fn find(self: *const Parser, prefix: []const u8) ?[]const u8 {
    var index = self.namespace_count;
    while (index > 0) {
        index -= 1;
        const namespace = &self.memory.namespaces[index];
        // A declaration with no name takes the prefix away (XML Names 1.1 §6.1).
        if (scan.eql(namespace.prefix, prefix)) return if (namespace.name.len > 0) namespace.name else null;
    }
    return if (std.mem.eql(u8, prefix, "xml")) constants.xml_namespace else null;
}

/// Copies `bytes` to where they stay as long as the element is open.
pub inline fn keep(self: *Parser, bytes: []const u8) Error![]const u8 {
    const free = self.memory.names[self.names_len..];
    if (free.len < bytes.len) return error.NamesTooLong;
    scan.copy(free[0..bytes.len], bytes);
    self.names_len += bytes.len;
    assert(self.names_len <= self.memory.names.len);
    return free[0..bytes.len];
}
