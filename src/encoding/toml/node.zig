//! The memory of a document: a node for each value, and an index of the keys (decision 105).
//!
//! The nodes stand in the order in which the document names them. Node 0 is the document's root
//! table. The members of a table, and the elements of an array, make a list through `next`.

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");

/// What a value is (TOML §Key/Value Pair).
pub const Kind = enum(u8) {
    string,
    integer,
    float,
    boolean,
    offset_date_time,
    local_date_time,
    local_date,
    local_time,
    array,
    table,
};

/// How a table or an array came to be. The document may add to it by this rule alone (TOML §Table,
/// §Inline Table, §Array of Tables).
pub const Origin = enum(u4) {
    /// A value: a scalar, an array between brackets, or an inline table. Nothing may add to it.
    value,
    /// A table that a header names only as part of a longer key. A later header may define it.
    implicit,
    /// A table that a header defines.
    header,
    /// A table that a dotted key makes.
    dotted,
    /// An array of tables, which each `[[header]]` adds a table to.
    tables,
};

/// A place in a document, or a length, as a node holds it. `parse` takes no document whose places
/// need more bits.
pub inline fn narrow(place: usize) u32 {
    return @truncate(place);
}

/// Some bytes of the document, or of the text that the parser unescaped.
pub const Span = extern struct { start: u32, len: u32 };

/// The first and the last member of a table or element of an array. Zero is none.
pub const Children = extern struct { first: u32, last: u32 };

pub const Payload = extern union {
    /// An integer, or a boolean as 0 or 1. A field of type `bool` left bits of its byte undefined.
    integer: i64,
    float: f64,
    /// A string's bytes, or the text of a date or a time.
    span: Span,
    children: Children,
};

pub const Marks = packed struct(u8) {
    origin: Origin = .value,
    /// Whether the node is a member of a table.
    has_key: bool = false,
    /// Whether the key, and the string, lie in the unescaped text and not in the document.
    key_unescaped: bool = false,
    string_unescaped: bool = false,
    reserved: u1 = 0,
};

pub const Node = extern struct {
    payload: Payload,
    key: Span,
    /// The table or the array that holds the node.
    parent: u32,
    /// The next member or element, or zero.
    next: u32,
    /// Where the value starts in the document.
    at: u32,
    kind: Kind,
    marks: Marks,
    /// The members of a table, up to one more than `constants.listed_max`. A table with that many has
    /// its members in the index.
    member_count: u16 = 0,

    pub inline fn is_indexed(self: *const Node) bool {
        return self.member_count > constants.listed_max;
    }
};

/// One place of the index: a node with a key, and 32 bits of the key's hash. Node 0 has no key, so
/// zero is an empty slot.
pub const Slot = extern struct { node: u32, tag: u32 };

/// The memory that a parser works in. The caller owns it, and it must not move while a document is
/// in use.
pub const Memory = struct {
    /// One for each value, and one for each table that a key names.
    nodes: []Node,
    /// The index. The parser uses the largest power of two of them, and fills three in four at most.
    slots: []Slot,
    /// The strings and the keys that hold an escape, unescaped.
    text: []u8,
};

/// The nodes that a document of `document_len` bytes can need, when it breaks no rule.
pub fn node_count_max(document_len: usize) usize {
    // The root, and one value more than the separators between values.
    return document_len / constants.node_source_len_min + constants.node_source_len_min;
}

/// The slots that a document of `document_len` bytes can need.
pub fn slot_count_max(document_len: usize) usize {
    const keys = node_count_max(document_len);
    const slots = keys * constants.slot_load_whole / constants.slot_load_part + 1;
    return @max(constants.slot_count_min, std.math.ceilPowerOfTwoAssert(usize, slots));
}

/// Memory that holds each document of up to `document_len` bytes.
pub fn Storage(comptime document_len: usize) type {
    comptime assert(document_len <= constants.document_len_max);
    return struct {
        nodes: [node_count_max(document_len)]Node,
        slots: [slot_count_max(document_len)]Slot,
        // No text is longer unescaped than escaped (TOML §String).
        text: [document_len]u8,

        pub fn memory(self: *@This()) Memory {
            return .{ .nodes = &self.nodes, .slots = &self.slots, .text = &self.text };
        }
    };
}

comptime {
    assert(@sizeOf(Node) == 32);
    assert(@sizeOf(Slot) == @sizeOf(u64));
}
