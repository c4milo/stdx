//! What a caller reads a parsed document through (decision 105).

const std = @import("std");
const assert = std.debug.assert;
const date_time = @import("date_time.zig");
const key_index = @import("key_index.zig");
const node_file = @import("node.zig");
const refusal = @import("refusal.zig");
const Node = node_file.Node;

/// A document that a `Parser` read. It points into the parser's source and memory.
pub const Document = struct {
    sources: key_index.Sources,
    nodes: []const Node,
    index: key_index.KeyIndex,

    /// The table that holds the whole document.
    pub fn root(self: *const Document) Table {
        return .{ .document = self, .node = 0 };
    }

    fn value_of(self: *const Document, index: u32) Value {
        const node = &self.nodes[index];
        return switch (node.kind) {
            .string => .{ .string = self.sources.string_of(node) },
            .integer => .{ .integer = node.payload.integer },
            .float => .{ .float = node.payload.float },
            .boolean => .{ .boolean = node.payload.integer != 0 },
            .array => .{ .array = .{ .document = self, .node = index } },
            .table => .{ .table = .{ .document = self, .node = index } },
            else => self.date_time_of(node),
        };
    }

    fn date_time_of(self: *const Document, node: *const Node) Value {
        const fields = date_time.fields_of(self.sources.string_of(node));
        assert(fields.kind == node.kind);
        return switch (node.kind) {
            .offset_date_time => .{ .offset_date_time = .{
                .date = fields.date,
                .time = fields.time,
                .offset_minutes = fields.offset_minutes,
            } },
            .local_date_time => .{ .local_date_time = .{ .date = fields.date, .time = fields.time } },
            .local_date => .{ .local_date = fields.date },
            .local_time => .{ .local_time = fields.time },
            else => unreachable,
        };
    }

    fn position_of(self: *const Document, at: usize) refusal.Position {
        return .of(self.sources.document, at);
    }
};

pub const Value = union(node_file.Kind) {
    string: []const u8,
    integer: i64,
    float: f64,
    boolean: bool,
    offset_date_time: date_time.OffsetDateTime,
    local_date_time: date_time.DateTime,
    local_date: date_time.Date,
    local_time: date_time.Time,
    array: Array,
    table: Table,
};

/// A member of a table.
pub const Member = struct {
    document: *const Document,
    node: u32,

    pub fn key(self: Member) []const u8 {
        return self.document.sources.key_of(&self.document.nodes[self.node]);
    }

    pub fn value(self: Member) Value {
        return self.document.value_of(self.node);
    }

    /// Where the member's value starts, or the key that made it when the value is a table with a
    /// header of its own.
    pub fn position(self: Member) refusal.Position {
        return self.document.position_of(self.document.nodes[self.node].at);
    }
};

pub const Table = struct {
    document: *const Document,
    node: u32,

    /// The member with the key `key`, or null. The time does not depend on the size of the table.
    pub fn get(self: Table, key: []const u8) ?Member {
        const document = self.document;
        const node = if (document.nodes[self.node].is_indexed())
            document.index.find(document.nodes, document.sources, self.node, key, key_index.hash(document.index.seed, key)).node
        else
            key_index.find_listed(document.nodes, document.sources, self.node, key);
        return if (node == 0) null else .{ .document = document, .node = node };
    }

    /// The members, in the order in which the document names them first.
    pub fn members(self: Table) Members {
        return .{ .document = self.document, .node = self.document.nodes[self.node].payload.children.first };
    }

    pub fn is_empty(self: Table) bool {
        return self.document.nodes[self.node].payload.children.first == 0;
    }
};

pub const Members = struct {
    document: *const Document,
    node: u32,

    pub fn next(self: *Members) ?Member {
        if (self.node == 0) return null;
        const member: Member = .{ .document = self.document, .node = self.node };
        self.node = self.document.nodes[self.node].next;
        return member;
    }
};

pub const Array = struct {
    document: *const Document,
    node: u32,

    pub fn elements(self: Array) Elements {
        return .{ .document = self.document, .node = self.document.nodes[self.node].payload.children.first };
    }

    pub fn is_empty(self: Array) bool {
        return self.document.nodes[self.node].payload.children.first == 0;
    }
};

pub const Elements = struct {
    document: *const Document,
    node: u32,

    pub fn next(self: *Elements) ?Value {
        if (self.node == 0) return null;
        const value = self.document.value_of(self.node);
        self.node = self.document.nodes[self.node].next;
        return value;
    }
};
