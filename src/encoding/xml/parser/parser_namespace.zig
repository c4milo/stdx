//! Namespaces in XML: the declarations in scope, and the namespace of each name (XML Names §3, §5, §6).

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("../constants.zig");
const event_module = @import("../event.zig");
const namespace_rules = @import("../namespace.zig");
const Parser = @import("parser.zig").Parser;
const refusal = @import("../refusal.zig");
const scan = @import("../scan.zig");
const Tag = @import("parser_tag.zig").Tag;

const Error = refusal.Error;
const Name = event_module.Name;

/// Declares the namespaces of a tag, and then gives the tag's names their namespaces.
pub inline fn resolve(self: *Parser, element: *Name, tag: *const Tag) Error!void {
    if (tag.has_prefix or tag.declares_namespace) try resolve_attributes(self, tag);
    element.namespace = if (element.local_start == 0) self.default_namespace else try find_element(self, element.prefix());
}

fn find_element(self: *const Parser, prefix: []const u8) Error![]const u8 {
    // XML Names §3: no element has the prefix `xmlns`.
    if (std.mem.eql(u8, prefix, namespace_rules.xmlns)) return error.InvalidNamespace;
    // XML Names §5, Prefix Declared.
    return find(self, prefix) orelse error.UndeclaredPrefix;
}

fn resolve_attributes(self: *Parser, tag: *const Tag) Error!void {
    const attributes = self.memory.attributes[0..tag.count];
    if (tag.declares_namespace) {
        for (attributes) |*attribute| {
            if (namespace_rules.is_declaration(attribute.name)) try declare(self, attribute);
        }
    }
    var seen_names: u64 = 0;
    for (attributes, 0..) |*attribute, index| {
        // A name with no prefix is in no namespace, whatever the default is (XML Names §6.2).
        if (attribute.name.local_start == 0 or attribute.name.namespace.len > 0) continue;
        // XML Names §5, Prefix Declared.
        attribute.name.namespace = find(self, attribute.name.prefix()) orelse return error.UndeclaredPrefix;
        const bit = namespace_rules.name_hash_bit(attribute.name.local());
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
    if (try namespace_rules.check_declaration(prefix, namespace, self.version)) return;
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
    return namespace_rules.find(self.memory.namespaces[0..self.namespace_count], prefix);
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
