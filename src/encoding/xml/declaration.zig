//! What a document type declares: entities, notations, and the defaults and types of attributes.

const std = @import("std");
const assert = std.debug.assert;
const event = @import("event.zig");
const refusal = @import("refusal.zig");

pub const Kind = enum { parameter_entity, entity, notation, attribute };

/// One declaration. Only the parser reads its fields.
pub const Declaration = struct {
    kind: Kind,
    /// The element of an attribute, and no bytes for the other kinds.
    element: []const u8 = "",
    name: []const u8,
    /// The replacement text of an internal entity (XML §4.5), or the default of an attribute, normalized.
    value: ?[]const u8 = null,
    external_id: event.ExternalId = .{},
    /// The notation of an unparsed entity (XML §4.2.2).
    notation: ?[]const u8 = null,
    /// Whether the attribute has a type other than CDATA, so that its value loses spaces (XML §3.3.3).
    is_tokenized: bool = false,
    /// Whether an entity is declared in parameter entities alone. In a document that says `standalone="yes"`, no reference
    /// outside a parameter entity may name it (XML §4.1).
    is_in_parameter_entity: bool = false,
};

/// What tells one declaration from the others.
const Key = struct {
    kind: Kind,
    element: []const u8 = "",
    name: []const u8,

    fn order(self: Key, other: *const Declaration) std.math.Order {
        if (self.kind != other.kind) return std.math.order(@intFromEnum(self.kind), @intFromEnum(other.kind));
        const by_element = std.mem.order(u8, self.element, other.element);
        return if (by_element != .eq) by_element else std.mem.order(u8, self.name, other.name);
    }
};

/// The declarations of a document, in the order of their kind, element and name.
pub const Table = struct {
    slots: []Declaration,
    count: usize = 0,
    text: []u8,
    text_len: usize = 0,

    /// The index of a declaration, or the index where it belongs. `std.sort.lowerBound` would copy each declaration
    /// that it compares.
    fn place(self: *const Table, key: Key) struct { usize, bool } {
        var low: usize = 0;
        var high = self.count;
        while (low < high) {
            const middle = low + ((high - low) >> 1);
            switch (key.order(&self.slots[middle])) {
                .eq => return .{ middle, true },
                .gt => low = middle + 1,
                .lt => high = middle,
            }
        }
        return .{ low, false };
    }

    pub fn find(self: *const Table, kind: Kind, name: []const u8) ?*const Declaration {
        assert(kind != .attribute);
        const index, const is_found = self.place(.{ .kind = kind, .name = name });
        return if (is_found) &self.slots[index] else null;
    }

    /// The attributes that the document type declares for an element.
    pub fn attributes_of(self: *const Table, element: []const u8) []const Declaration {
        // No name is empty, so the element's first attribute stands after the empty name.
        const start, _ = self.place(.{ .kind = .attribute, .element = element, .name = "" });
        var end = start;
        while (end < self.count and std.mem.eql(u8, self.slots[end].element, element)) end += 1;
        return self.slots[start..end];
    }

    /// Adds a declaration whose text lies in `text` from `text_start` on. The first one of a name wins (XML §3.3,
    /// §4.2). For a later one, the table sets `text_len` back to `text_start`.
    pub fn add(self: *Table, declaration: Declaration, text_start: usize) refusal.Error!void {
        assert(text_start <= self.text_len);
        const index, const is_found = self.place(.{ .kind = declaration.kind, .element = declaration.element, .name = declaration.name });
        if (is_found) {
            // XML §4.1, Entity Declared: one declaration outside each parameter entity is enough.
            if (!declaration.is_in_parameter_entity) self.slots[index].is_in_parameter_entity = false;
            self.text_len = text_start;
            return;
        }
        if (self.count == self.slots.len) return error.TooManyDeclarations;
        @memmove(self.slots[index + 1 .. self.count + 1], self.slots[index..self.count]);
        self.slots[index] = declaration;
        self.count += 1;
    }

    /// Copies `bytes` into `text`, where they stay as long as the document.
    pub fn keep(self: *Table, bytes: []const u8) refusal.Error![]const u8 {
        const free = self.text[self.text_len..];
        if (free.len < bytes.len) return error.TooManyDeclarations;
        @memcpy(free[0..bytes.len], bytes);
        self.text_len += bytes.len;
        return free[0..bytes.len];
    }
};

const testing = std.testing;

test "the table finds each declaration, and the first one of a name wins" {
    var slots: [6]Declaration = undefined;
    var table: Table = .{ .slots = &slots, .text = &.{} };
    const names = [_][]const u8{ "m", "a", "z", "b" };
    for (names) |name| try table.add(.{ .kind = .entity, .name = name, .value = name }, 0);
    try table.add(.{ .kind = .entity, .name = "a", .value = "second" }, 0);
    try table.add(.{ .kind = .parameter_entity, .name = "a", .value = "parameter" }, 0);
    for (names) |name| try testing.expectEqualStrings(name, table.find(.entity, name).?.value.?);
    try testing.expectEqualStrings("parameter", table.find(.parameter_entity, "a").?.value.?);
    try testing.expectEqual(null, table.find(.entity, "c"));
    try testing.expectEqual(null, table.find(.notation, "a"));
    try table.add(.{ .kind = .notation, .name = "n" }, 0);
    try testing.expectError(error.TooManyDeclarations, table.add(.{ .kind = .notation, .name = "o" }, 0));
}

test "attributes_of gives the attributes of one element" {
    var slots: [5]Declaration = undefined;
    var table: Table = .{ .slots = &slots, .text = &.{} };
    for ([_][2][]const u8{ .{ "b", "y" }, .{ "a", "x" }, .{ "b", "x" }, .{ "c", "x" } }) |pair| {
        try table.add(.{ .kind = .attribute, .element = pair[0], .name = pair[1] }, 0);
    }
    const attributes = table.attributes_of("b");
    try testing.expectEqual(2, attributes.len);
    try testing.expectEqualStrings("x", attributes[0].name);
    try testing.expectEqualStrings("y", attributes[1].name);
    try testing.expectEqual(0, table.attributes_of("d").len);
}

test "keep refuses a text that does not fit" {
    var text: [4]u8 = undefined;
    var table: Table = .{ .slots = &.{}, .text = &text };
    try testing.expectEqualStrings("abc", try table.keep("abc"));
    try testing.expectError(error.TooManyDeclarations, table.keep("de"));
    try testing.expectEqualStrings("d", try table.keep("d"));
}
