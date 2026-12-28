//! A whole JSON text as a document that the caller searches by name (decision 108), for a program that
//! looks at several values of a text and has no Zig type for it. It is built on `TextReader`.
//!
//! The values are nodes of one list, in the order of the text. An object or an array comes before what it
//! holds, and its node says where that ends, so a step to the next member or element is one read.

const std = @import("std");
const assert = std.debug.assert;
const platform = @import("platform");
const constants = @import("../constants.zig");
const TextReader = @import("text_reader.zig").TextReader;

/// A refusal of the text, or `error.NoSpaceLeft` when the memory is too small for it. An
/// invalid text with many open brackets can give `error.NoSpaceLeft` before the parser finds its error.
pub const Error = TextReader.Error;

/// One value of a text. Only this file reads its fields.
pub const Node = struct {
    /// The name of a member of an object. No code reads it for any other value.
    name: []const u8,
    /// The bytes of a string or a number.
    bytes: []const u8,
    /// The index of the node after the value and all that it holds. While the parser is inside an object
    /// or an array, this is the index of the one around it.
    end: u32,
    kind: Kind,
};

const Kind = enum(u8) { object, array, string, number, true, false, null };

/// The memory that a document lies in. The caller owns it, and it must not move while the document is
/// in use.
pub const DocumentMemory = struct {
    /// One for each value of the text.
    nodes: []Node,
    /// The bytes of a name, a string or a number that are not in the text as they are, or that `TextReader`
    /// copied. As long as the text or longer.
    bytes: []u8,
};

/// Memory that holds the document of each text of up to `text_len` bytes.
pub fn DocumentStorage(comptime text_len: usize) type {
    return struct {
        nodes: [node_count_max(text_len)]Node,
        // No string is longer unescaped than escaped (RFC 8259 §7).
        bytes: [text_len]u8,

        pub fn memory(self: *@This()) DocumentMemory {
            return .{ .nodes = &self.nodes, .bytes = &self.bytes };
        }
    };
}

/// The most values that a valid text of `text_len` bytes can hold, as `[1,2]` does. Its first value takes
/// one byte or more, and each other value `constants.value_len_min` or more.
pub fn node_count_max(text_len: usize) usize {
    return text_len / constants.value_len_min + 1;
}

/// A text that `parse_document` read. It points into the text and into the memory.
pub const Document = struct {
    nodes: []const Node,

    /// The value that the text holds.
    pub fn root(self: Document) Value {
        return value_of(self.nodes, 0);
    }
};

pub const Value = union(enum) {
    object: Object,
    array: Array,
    string: []const u8,
    /// The number's text (RFC 8259 §6).
    number: []const u8,
    boolean: bool,
    null,
};

/// A member of an object.
pub const ObjectMember = struct { name: []const u8, value: Value };

pub const Object = struct {
    nodes: []const Node,
    node: u32,

    /// The value of the first member `name`, or null when there is none. RFC 8259 §4 leaves open what a
    /// repeated name means. The time grows with the number of members.
    pub fn get(self: Object, name: []const u8) ?Value {
        var each = self.members();
        while (each.next_node()) |node| {
            if (std.mem.eql(u8, self.nodes[node].name, name)) return value_of(self.nodes, node);
        }
        return null;
    }

    /// The value that the names of `path` lead to, each one a member of the value before it, or null when
    /// a member is not there or a value on the way is no object. An empty path is the object itself.
    pub fn find(self: Object, path: []const []const u8) ?Value {
        var value: Value = .{ .object = self };
        for (path) |name| {
            if (value != .object) return null;
            value = value.object.get(name) orelse return null;
        }
        return value;
    }

    /// The members, in the order of the text, repeated names included.
    pub fn members(self: Object) Members {
        return .{ .nodes = self.nodes, .node = self.node + 1, .end = self.nodes[self.node].end };
    }
};

pub const Members = struct {
    nodes: []const Node,
    node: u32,
    end: u32,

    pub fn next(self: *Members) ?ObjectMember {
        const node = self.next_node() orelse return null;
        return .{ .name = self.nodes[node].name, .value = value_of(self.nodes, node) };
    }

    fn next_node(self: *Members) ?u32 {
        return step(self.nodes, &self.node, self.end);
    }
};

pub const Array = struct {
    nodes: []const Node,
    node: u32,

    /// The elements, in the order of the text.
    pub fn elements(self: Array) Elements {
        return .{ .nodes = self.nodes, .node = self.node + 1, .end = self.nodes[self.node].end };
    }
};

pub const Elements = struct {
    nodes: []const Node,
    node: u32,
    end: u32,

    pub fn next(self: *Elements) ?Value {
        return value_of(self.nodes, step(self.nodes, &self.node, self.end) orelse return null);
    }
};

/// The node at `cursor`, which then moves past the node and all that it holds. Null at `end`.
fn step(nodes: []const Node, cursor: *u32, end: u32) ?u32 {
    assert(cursor.* <= end);
    if (cursor.* == end) return null;
    const node = cursor.*;
    cursor.* = nodes[node].end;
    assert(cursor.* > node);
    return node;
}

fn value_of(nodes: []const Node, node: u32) Value {
    return switch (nodes[node].kind) {
        .object => .{ .object = .{ .nodes = nodes, .node = node } },
        .array => .{ .array = .{ .nodes = nodes, .node = node } },
        .string => .{ .string = nodes[node].bytes },
        .number => .{ .number = nodes[node].bytes },
        .true => .{ .boolean = true },
        .false => .{ .boolean = false },
        .null => .null,
    };
}

/// Reads the whole of `text`. The document points into `text` and `memory`, so both must outlive it, and
/// the next call with the same memory overwrites the document. A text with more values than `memory.nodes` is
/// `error.NoSpaceLeft`, and so is one that is longer than `memory.bytes`.
pub fn parse_document(text: []const u8, memory: DocumentMemory, features: platform.CpuFeatures) Error!Document {
    if (text.len > memory.bytes.len) return error.NoSpaceLeft;
    var parser: Parser = .{ .nodes = memory.nodes[0..@min(memory.nodes.len, std.math.maxInt(u32))] };
    var reader: TextReader = .init(text, memory.bytes, .text, features);
    _ = reader.next_text();
    // Bounded: each token takes a byte of the text or more, and the last call finds the end.
    for (0..text.len + 1) |_| {
        const item = (try reader.next()) orelse {
            assert(parser.count > 0);
            return .{ .nodes = parser.nodes[0..parser.count] };
        };
        try parser.take(item);
        keep_unescaped(&reader, item);
    }
    unreachable;
}

/// Moves the reader's storage past as many bytes as `item` has, so that no later token writes over them if
/// they lie there. What remains always holds each later token: the storage was as long as the text or
/// longer, and no token is longer unescaped than escaped (RFC 8259 §7).
fn keep_unescaped(reader: *TextReader, item: TextReader.Item) void {
    switch (item) {
        .name, .string, .number => |bytes| reader.storage = reader.storage[bytes.len..],
        else => {},
    }
}

const Parser = struct {
    nodes: []Node,
    count: u32 = 0,
    /// The object or the array that the next token is in. The root is in none, and then this is 0.
    open: u32 = 0,
    /// The name of the member whose value comes next.
    name: []const u8 = "",

    fn take(self: *Parser, item: TextReader.Item) Error!void {
        switch (item) {
            .name => |name| self.name = name,
            .begin_object => try self.enter(.object),
            .begin_array => try self.enter(.array),
            .end_object, .end_array => self.leave(),
            .string => |bytes| try self.add(.string, bytes),
            .number => |bytes| try self.add(.number, bytes),
            .true => try self.add(.true, ""),
            .false => try self.add(.false, ""),
            .null => try self.add(.null, ""),
        }
    }

    fn enter(self: *Parser, kind: Kind) Error!void {
        const node = self.count;
        try self.add(kind, "");
        self.nodes[node].end = self.open;
        self.open = node;
    }

    fn leave(self: *Parser) void {
        const node = &self.nodes[self.open];
        self.open = node.end;
        node.end = self.count;
    }

    fn add(self: *Parser, kind: Kind, bytes: []const u8) Error!void {
        if (self.count == self.nodes.len) return error.NoSpaceLeft;
        self.nodes[self.count] = .{ .name = self.name, .bytes = bytes, .end = self.count + 1, .kind = kind };
        self.count += 1;
    }
};
