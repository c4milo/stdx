//! Start tags and their attributes (XML §3.1).

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("../constants.zig");
const Declaration = @import("../declaration.zig").Declaration;
const event_module = @import("../event.zig");
const Parser = @import("parser.zig").Parser;
const parser_name = @import("parser_name.zig");
const parser_namespace = @import("parser_namespace.zig");
const parser_value = @import("parser_value.zig");
const scan = @import("../scan.zig");
const TokenError = @import("../cursor.zig").TokenError;

/// What the parser knows of the tag that it reads.
pub const Tag = struct {
    /// Where the next byte to read stands.
    at: usize,
    count: usize = 0,
    /// The bytes of `Memory.decoded_text` that hold values.
    text_len: usize = 0,
    /// The hashes of the names in the tag, one bit for each value of `name_hash_bit`. A name whose bit is not set is
    /// not in the tag.
    seen_names: u64 = 0,
    is_empty: bool = false,
    has_prefix: bool = false,
    declares_namespace: bool = false,
};

/// The tag that starts at `start`, with its element open.
pub inline fn start_tag(self: *Parser, source: []const u8, start: usize) TokenError!event_module.StartElement {
    var name = try parser_name.qualified(self, source, start + 1);
    if (self.element_count == self.memory.elements.len) return self.refuse(start, error.TooDeep);
    var tag: Tag = .{ .at = start + 1 + name.qualified.len };
    if (source[tag.at] != '>') {
        const entity_bytes = self.entity_bytes;
        // The parser reads a tag that the text cuts again, from its start.
        errdefer self.entity_bytes = entity_bytes;
        try read_attributes(self, source, &tag);
    }
    if (self.declarations.count > 0) try apply_declarations(self, name.qualified, &tag);
    const element = &self.memory.elements[self.element_count];
    const names_len = self.names_len;
    const namespace_count = self.namespace_count;
    if (self.options.namespaces) try parser_namespace.resolve(self, &name, &tag);
    if (self.is_buffered()) name.qualified = try parser_namespace.keep(self, name.qualified);
    element.* = .{ .name = name, .names_len = names_len, .namespace_count = namespace_count };
    self.element_count += 1;
    self.is_empty_element = tag.is_empty;
    self.cursor.at = tag.at + 1;
    return .{ .name = &element.name, .attributes = self.memory.attributes[0..tag.count] };
}

/// Reads the attributes, and leaves `tag.at` at the `>` of the tag.
fn read_attributes(self: *Parser, source: []const u8, tag: *Tag) TokenError!void {
    read_simple_attributes(self, source, tag);
    var at = scan.space_end(source, tag.at);
    while (!ends_attributes(try parser_name.require_byte(source, at))) : (at = scan.space_end(source, tag.at)) {
        // XML §3.1, production 40: white space stands before each attribute.
        if (at == tag.at) return self.refuse(at, error.InvalidTag);
        try read_attribute(self, source, at, tag);
        read_simple_attributes(self, source, tag);
    }
    tag.is_empty = source[at] == '/';
    tag.at = at + @intFromBool(tag.is_empty);
    // XML §3.1, production 44: `/>` ends the tag of an element with no content.
    if (try parser_name.require_byte(source, tag.at) != '>') return self.refuse(at, error.InvalidTag);
}

inline fn ends_attributes(byte: u8) bool {
    return byte == '>' or byte == '/';
}

/// Reads the attributes that have the shape of most: one space, a short name of ASCII with no colon, `="`, and a value
/// that stands in the document as it is. It stops at the first one that has another shape, which `read_attribute`
/// takes, or that a tag may not hold, which `read_attribute` refuses.
inline fn read_simple_attributes(self: *Parser, source: []const u8, tag: *Tag) void {
    const attributes = self.memory.attributes;
    var at = tag.at;
    var count = tag.count;
    var seen_names = tag.seen_names;
    // A block after the space holds the name, and two bytes may follow it.
    while (at < source.len and source.len - at > constants.block_len + equals_quote.len and source[at] == ' ' and count < attributes.len) {
        const name_at = at + 1;
        const name_len = parser_name.short_name_len(source, name_at) orelse break;
        const name = source[name_at..][0..name_len];
        if (!std.mem.eql(u8, source[name_at + name_len ..][0..equals_quote.len], equals_quote)) break;
        const value_at = name_at + name_len + equals_quote.len;
        const end = scan.run_end(.double_quoted, source, value_at);
        const bit = name_hash_bit(name);
        if (end == source.len or source[end] != '"' or seen_names & bit != 0 or parser_namespace.is_declaration(.{ .qualified = name })) break;
        const attribute = &attributes[count];
        attribute.name.qualified = name;
        attribute.name.local_start = 0;
        attribute.name.namespace = "";
        attribute.value = source[value_at..end];
        attribute.has_skipped_entity = false;
        seen_names |= bit;
        count += 1;
        at = end + 1;
    }
    tag.at = at;
    tag.count = count;
    tag.seen_names = seen_names;
}

const equals_quote = "=\"";

inline fn read_attribute(self: *Parser, source: []const u8, start: usize, tag: *Tag) TokenError!void {
    const name = try parser_name.qualified(self, source, start);
    const quote_at = try value_start(self, source, start + name.qualified.len);
    const quote = source[quote_at];
    const value_at = quote_at + 1;
    const end = if (quote == '"') scan.run_end(.double_quoted, source, value_at) else scan.run_end(.single_quoted, source, value_at);
    if (end == source.len) return error.NeedsMore;
    try check_unique(self, name.qualified, tag, start);
    if (tag.count == self.memory.attributes.len) return self.refuse(start, error.TooManyAttributes);
    const attribute = &self.memory.attributes[tag.count];
    attribute.* = .{ .name = name, .value = source[value_at..end] };
    tag.at = 1 + if (source[end] == quote) end else try decode_value(self, source, value_at, quote, tag, attribute);
    note(tag, name);
}

/// Writes a value that holds more than its characters, and gives the place of its last quote.
fn decode_value(self: *Parser, source: []const u8, start: usize, quote: u8, tag: *Tag, attribute: *event_module.Attribute) TokenError!usize {
    var out: parser_value.Output = .{ .buffer = self.memory.decoded_text[tag.text_len..], .full_error = error.DecodedTextTooLong };
    const end = try parser_value.decode(self, source, start, quote, &out);
    attribute.value = out.buffer[0..out.len];
    attribute.has_skipped_entity = out.has_skipped_entity;
    tag.text_len += out.len;
    return end;
}

/// The place of the quote that starts a value, after the `=` (XML §3.1, production 41, and §2.8, production 25).
inline fn value_start(self: *Parser, source: []const u8, name_end: usize) TokenError!usize {
    // Most attributes have no space there, and at least two bytes after their name.
    if (source.len - name_end > equals_quote.len and source[name_end] == '=' and is_quote(source[name_end + 1])) return name_end + 1;
    const equals_at = scan.space_end(source, name_end);
    // XML §3.1, production 41: a value follows each name.
    if (try parser_name.require_byte(source, equals_at) != '=') return self.refuse(equals_at, error.InvalidTag);
    const quote_at = scan.space_end(source, equals_at + 1);
    // XML §2.3, production 10: a value stands between two quotes.
    if (!is_quote(try parser_name.require_byte(source, quote_at))) return self.refuse(quote_at, error.InvalidTag);
    return quote_at;
}

pub inline fn is_quote(byte: u8) bool {
    return byte == '"' or byte == '\'';
}

/// Refuses a second attribute of one name. Names with other hashes differ, so most tags compare no name.
inline fn check_unique(self: *Parser, name: []const u8, tag: *Tag, at: usize) TokenError!void {
    const bit = name_hash_bit(name);
    if (tag.seen_names & bit != 0) {
        for (self.memory.attributes[0..tag.count]) |attribute| {
            // XML §3.1, Unique Att Spec.
            if (scan.eql(attribute.name.qualified, name)) return self.refuse(at, error.DuplicateAttribute);
        }
    }
    tag.seen_names |= bit;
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

/// Counts an attribute that stands in the parser's memory.
inline fn note(tag: *Tag, name: event_module.Name) void {
    tag.count += 1;
    if (name.local_start > 0) tag.has_prefix = true;
    if (parser_namespace.is_declaration(name)) tag.declares_namespace = true;
}

/// Adds the defaults that the document type gives to the element's attributes, and takes the extra spaces from
/// the values that are not CDATA (XML §3.3.2, §3.3.3).
fn apply_declarations(self: *Parser, element: []const u8, tag: *Tag) TokenError!void {
    const given_count = tag.count;
    for (self.declarations.attributes_of(element)) |*declaration| {
        const is_likely_given = tag.seen_names & name_hash_bit(declaration.name) != 0;
        const given = if (is_likely_given) find(self.memory.attributes[0..given_count], declaration.name) else null;
        if (given) |attribute| {
            if (declaration.is_tokenized) try tokenize(self, attribute, tag);
        } else if (declaration.value) |value| {
            if (tag.count == self.memory.attributes.len) return error.TooManyAttributes;
            try self.count_expansion(declaration.name.len + value.len);
            const name = declared_name(self, declaration);
            self.memory.attributes[tag.count] = .{ .name = name, .value = value };
            note(tag, name);
        }
    }
}

fn find(attributes: []event_module.Attribute, name: []const u8) ?*event_module.Attribute {
    for (attributes) |*attribute| {
        if (scan.eql(attribute.name.qualified, name)) return attribute;
    }
    return null;
}

fn declared_name(self: *const Parser, declaration: *const Declaration) event_module.Name {
    const colon = if (self.options.namespaces) std.mem.indexOfScalar(u8, declaration.name, ':') else null;
    return .{ .qualified = declaration.name, .local_start = if (colon) |at| at + 1 else 0 };
}

fn tokenize(self: *Parser, attribute: *event_module.Attribute, tag: *Tag) TokenError!void {
    var out: parser_value.Output = .{ .buffer = self.memory.decoded_text[tag.text_len..], .full_error = error.DecodedTextTooLong };
    try out.append(attribute.value);
    const len = parser_value.collapse_spaces(out.buffer[0..out.len]);
    attribute.value = out.buffer[0..len];
    tag.text_len += len;
}
