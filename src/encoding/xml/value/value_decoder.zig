//! Reads an element into a Zig value (decision 110).
//!
//! `Decoder` follows the events of a `Parser`. It keeps an `OpenElement` for each open element that has a place in
//! the value, on the stack of `value_storage.ValueStorage`. So it does not recurse, and can stop at each event. The
//! tables of value_type.zig tell it what a type holds.

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("../constants.zig");
const event = @import("../event.zig");
const Parser = @import("../parser/parser.zig").Parser;
const refusal = @import("../refusal.zig");
const ValueStorage = @import("value_storage.zig").ValueStorage;
const value_text = @import("value_text.zig");
const value_type = @import("value_type.zig");

/// Why a decoder gives no value: the document is no XML, or it does not fit the type.
pub const Error = refusal.ValueDecodeError;

/// Reads one element into a `T`: a struct, or what a field of a struct may be, except a list.
pub fn ValueDecoder(comptime T: type) type {
    return struct {
        const Self = @This();

        decoder: Decoder,

        /// A decoder of a whole document, whose root element has the local name `root_name`, in any namespace.
        /// `root_name` must stay until `decode` reads the root element. The value keeps its strings and its lists in
        /// `storage`, which must not move or change while the program uses the value.
        pub fn init(root_name: []const u8, storage: []u8) Self {
            return .{ .decoder = .init(.{ .root = root_name }, storage) };
        }

        /// A decoder of the element that the last event of a parser started. Call `decode` before the next call of
        /// `Parser.next` or `Parser.feed`.
        pub fn init_element(tag: event.StartElement, storage: []u8) Self {
            return .{ .decoder = .init(.{ .element = tag }, storage) };
        }

        /// Reads events until the value is whole. Null means that the parser needs the next piece of the document: call
        /// `Parser.feed` or `Parser.end_input`, and then `decode` with the same parser. After a whole document, the
        /// parser is at its end. After one element, the last event was its `end_element`. Do not call `decode` after it
        /// gave the value. After an error, each later call gives the same error.
        pub fn decode(self: *Self, parser: *Parser) Error!?T {
            if (self.decoder.refused) |reason| return reason;
            const is_whole = self.decoder.run(parser, value_type.shape_of(T), @sizeOf(T), @alignOf(T)) catch |reason| {
                self.decoder.refused = reason;
                return reason;
            };
            if (!is_whole) return null;
            const value: *const T = @ptrCast(@alignCast(self.decoder.value.?));
            return value.*;
        }

        /// The name in Zig of the field that the last error of `decode` is about. It is null for a document that is no
        /// XML, and for an error of the root element. `Parser.position` gives the place where the decoder found the error,
        /// which is the end tag for a wrong text or a missing field, and the start tag for a wrong attribute.
        pub fn failed_field(self: *const Self) ?[]const u8 {
            return self.decoder.failed_field;
        }
    };
}

/// Reads the whole document of `parser` into a `T`, after `Parser.set_input`. `ValueDecoder` says what the arguments
/// mean.
pub fn decode_value(comptime T: type, root_name: []const u8, parser: *Parser, storage: []u8) Error!T {
    assert(parser.input.is_whole);
    var decoder: ValueDecoder(T) = .init(root_name, storage);
    return (try decoder.decode(parser)).?;
}

/// Where the decoder starts.
const Start = union(enum) {
    /// The local name of the root element.
    root: []const u8,
    element: event.StartElement,
};

/// An item of a list that has not ended.
const Item = struct {
    previous: ?*const Item,
    bytes: [*]const u8,
};

/// The items of a list so far.
const OpenList = struct {
    last: ?*const Item = null,
    count: usize = 0,
};

const FieldSet = std.StaticBitSet(constants.value_fields_max);

/// A struct that the decoder fills.
const OpenStruct = struct {
    structure: *const value_type.Structure,
    value: [*]u8,
    /// The fields that the document gave.
    filled: FieldSet = .empty,
    lists: []OpenList,
    /// Where the next search starts: at the last member found when it is a list, or else after it. Most documents have
    /// their elements in the order of the type.
    next_member: usize = 0,

    fn target(self: *const OpenStruct, member: *const value_type.Member) *anyopaque {
        return @ptrCast(self.value + member.offset);
    }
};

/// An open element that has a place in the value.
const OpenElement = struct {
    parent: ?*OpenElement,
    /// Where the stack started before the element.
    back: usize,
    /// Where the text of the element starts in the front of the storage.
    text_start: usize,
    /// The field that the element fills. Null for the element of the whole value.
    field_name: ?[]const u8,
    content: union(enum) {
        structure: OpenStruct,
        /// The element around the items of a list.
        list: struct { member: *const value_type.Member, list: *OpenList },
        /// A string, a boolean, an integer or an enum.
        text: struct { shape: value_type.Shape, target: *anyopaque },
    },
};

/// `ValueDecoder` for every type.
const Decoder = struct {
    storage: ValueStorage,
    start: Start,
    /// Whether the parser passes over an element that has no place in the value.
    is_skipping: bool = false,
    /// Where the value is. Null before the element of the value starts.
    value: ?[*]u8 = null,
    open: ?*OpenElement = null,
    failed_field: ?[]const u8 = null,
    refused: ?Error = null,

    fn init(start: Start, storage: []u8) Decoder {
        return .{ .storage = .init(storage), .start = start };
    }

    /// Reads events until the value is whole. False when the parser needs a piece first.
    fn run(self: *Decoder, parser: *Parser, shape: value_type.Shape, size: usize, alignment: usize) Error!bool {
        if (self.value == null and self.start == .element) {
            assert(parser.depth() > 0);
            try self.open_root(shape, size, alignment, self.start.element);
        }
        while (try parser.next()) |found| switch (found) {
            .start_element => |tag| if (self.open) |open| try self.start_child(open, parser, tag) else try self.open_root(shape, size, alignment, tag),
            .text => |text| try self.add_text(text),
            .end_element => if (try self.end_element()) return true,
            // The entity could hold a part of the value, or an item of a list.
            .skipped_entity => return self.fail(self.open.?.field_name, error.SkippedEntity),
            .needs_input => return false,
            .xml_declaration, .doctype, .comment, .processing_instruction => {},
        };
        // The parser gives null only after the root element. The assertion halts a program whose parser was already at its
        // end.
        assert(self.open == null and self.start == .root and self.value != null);
        return true;
    }

    /// Opens the element that holds the whole value.
    fn open_root(self: *Decoder, shape: value_type.Shape, size: usize, alignment: usize, tag: event.StartElement) Error!void {
        if (self.start == .root and !std.mem.eql(u8, tag.name.local(), self.start.root)) return self.fail(null, error.UnexpectedRootElement);
        const value = try self.storage.push(size, alignment);
        self.value = value;
        try self.open_value(shape, value, null, tag);
    }

    /// Ends an element. True when it was the one that `init_element` got.
    inline fn end_element(self: *Decoder) Error!bool {
        if (self.is_skipping) {
            self.is_skipping = false;
            return false;
        }
        try self.close(self.open.?);
        return self.open == null and self.start == .element;
    }

    fn fail(self: *Decoder, field_name: ?[]const u8, reason: Error) Error {
        @branchHint(.cold);
        self.failed_field = field_name;
        return reason;
    }

    /// Finds the place of a child element in the value, or passes over it.
    fn start_child(self: *Decoder, open: *OpenElement, parser: *Parser, tag: event.StartElement) Error!void {
        const parent_namespace = parser.parent_namespace();
        switch (open.content) {
            .structure => |*structure| {
                const index = find_member(structure, .element, tag.name, parent_namespace) orelse return self.skip(parser);
                const member = &structure.structure.members[index];
                const list = member.list orelse {
                    try self.mark_filled(structure, index);
                    return self.open_value(member.shape, structure.target(member), member.field_name, tag);
                };
                const open_list = &structure.lists[list.index];
                if (list.item_name == null) {
                    structure.filled.set(index);
                    return self.open_item(member, open_list, tag);
                }
                try self.mark_filled(structure, index);
                const wrapper = try self.push_element(member.field_name);
                wrapper.content = .{ .list = .{ .member = member, .list = open_list } };
            },
            .list => |list| {
                if (!tag.name.is(parent_namespace, list.member.list.?.item_name.?)) return self.skip(parser);
                try self.open_item(list.member, list.list, tag);
            },
            .text => return self.fail(open.field_name, error.TypeMismatch),
        }
    }

    fn skip(self: *Decoder, parser: *Parser) void {
        parser.skip();
        self.is_skipping = true;
    }

    fn mark_filled(self: *Decoder, open: *OpenStruct, index: usize) Error!void {
        if (open.filled.isSet(index)) return self.fail(open.structure.members[index].field_name, error.DuplicateField);
        open.filled.set(index);
    }

    fn open_item(self: *Decoder, member: *const value_type.Member, list: *OpenList, tag: event.StartElement) Error!void {
        const bytes = self.storage.push(member.list.?.item_size, member.list.?.item_alignment) catch |reason| return self.fail(member.field_name, reason);
        const item = self.storage.create(Item) catch |reason| return self.fail(member.field_name, reason);
        item.* = .{ .previous = list.last, .bytes = bytes };
        list.* = .{ .last = item, .count = list.count + 1 };
        try self.open_value(member.shape, @ptrCast(bytes), member.field_name, tag);
    }

    /// Opens an element whose value goes to `target`.
    fn open_value(self: *Decoder, shape: value_type.Shape, target: *anyopaque, field_name: ?[]const u8, tag: event.StartElement) Error!void {
        const open = try self.push_element(field_name);
        switch (shape) {
            .string, .scalar => open.content = .{ .text = .{ .shape = shape, .target = target } },
            .structure => |structure| {
                const table = structure.members();
                const lists = self.storage.push(table.list_count * @sizeOf(OpenList), @alignOf(OpenList)) catch |reason| return self.fail(field_name, reason);
                open.content = .{ .structure = .{
                    .structure = table,
                    .value = structure.open(target),
                    .lists = @as([*]OpenList, @ptrCast(@alignCast(lists)))[0..table.list_count],
                } };
                @memset(open.content.structure.lists, .{});
                for (tag.attributes) |*attribute| try self.read_attribute(&open.content.structure, attribute);
                // The strings of the attributes are before the text of the element.
                open.text_start = self.storage.front;
            },
        }
    }

    /// Adds an open element. The caller sets its `content`.
    fn push_element(self: *Decoder, field_name: ?[]const u8) Error!*OpenElement {
        const back = self.storage.back;
        const open = self.storage.create(OpenElement) catch |reason| return self.fail(field_name, reason);
        open.parent = self.open;
        open.back = back;
        open.text_start = self.storage.front;
        open.field_name = field_name;
        self.open = open;
        return open;
    }

    fn read_attribute(self: *Decoder, open: *OpenStruct, attribute: *const event.Attribute) Error!void {
        const index = find_member(open, .attribute, &attribute.name, "") orelse return;
        const member = &open.structure.members[index];
        if (attribute.has_skipped_entity) return self.fail(member.field_name, error.SkippedEntity);
        const start = self.storage.front;
        self.storage.append(attribute.value) catch |reason| return self.fail(member.field_name, reason);
        // The parser refuses two attributes of one name (XML §3.1, XML Names §6.3).
        open.filled.set(index);
        try self.store_text(member.shape, open.target(member), member.field_name, start);
    }

    /// Whether the text of the innermost open element goes to the value.
    inline fn holds_text(self: *const Decoder) bool {
        const open = self.open orelse return false;
        return switch (open.content) {
            .text => true,
            .structure => |*structure| structure.structure.has_text,
            .list => false,
        };
    }

    inline fn add_text(self: *Decoder, text: []const u8) Error!void {
        if (!self.holds_text()) return;
        self.storage.append(text) catch |reason| return self.fail(self.open.?.field_name, reason);
    }

    /// Ends the innermost open element.
    fn close(self: *Decoder, open: *OpenElement) Error!void {
        switch (open.content) {
            .text => |text| try self.store_text(text.shape, text.target, open.field_name, open.text_start),
            .structure => |*structure| try self.close_struct(structure, open.text_start),
            .list => {
                // The items stay on the stack until the struct of the list ends.
                self.open = open.parent;
                return;
            },
        }
        self.open = open.parent;
        self.storage.release(open.back);
    }

    /// Writes the text between `start` and the end of the front to `target`.
    fn store_text(self: *Decoder, shape: value_type.Shape, target: *anyopaque, field_name: ?[]const u8, start: usize) Error!void {
        const text = self.storage.bytes[start..self.storage.front];
        switch (shape) {
            .string => |access| access.store(target, text),
            .scalar => |access| {
                access.store(target, text) catch |reason| return self.fail(field_name, reason);
                self.storage.front = start;
            },
            .structure => unreachable,
        }
    }

    /// Gives each field its list, its text or its default value.
    fn close_struct(self: *Decoder, open: *OpenStruct, text_start: usize) Error!void {
        for (open.structure.members, 0..) |*member, index| {
            const target = open.target(member);
            const is_filled = switch (member.kind) {
                .text => self.storage.front > text_start or member.default == null,
                // The items of a list fill it, and so does the element around them, also with no item.
                .element, .attribute => open.filled.isSet(index),
            };
            if (!is_filled) {
                const default = member.default orelse return self.fail(member.field_name, error.MissingField);
                @memcpy(@as([*]u8, @ptrCast(target))[0..member.size], default);
            } else if (member.kind == .text) {
                try self.store_text(member.shape, target, member.field_name, text_start);
            } else if (member.list) |*list| {
                self.finish_list(list, open.lists[list.index], target) catch |reason| return self.fail(member.field_name, reason);
            }
        }
    }

    /// Copies the items of a list from the stack to one place in the front.
    fn finish_list(self: *Decoder, list: *const value_type.List, open: OpenList, target: *anyopaque) Error!void {
        const items = try self.storage.allocate(open.count, list.item_size, list.item_alignment);
        var last = open.last;
        var index = open.count;
        while (last) |item| : (last = item.previous) {
            index -= 1;
            @memcpy(items[index * list.item_size ..][0..list.item_size], item.bytes);
        }
        assert(index == 0);
        list.finish(target, items, open.count);
    }
};

/// The member of the kind `kind` that has the name `name`, or null.
fn find_member(open: *OpenStruct, kind: value_type.FieldKind, name: *const event.Name, default_namespace: []const u8) ?usize {
    const members = open.structure.members;
    var index = open.next_member;
    for (members) |_| {
        if (index == members.len) index = 0;
        const member = &members[index];
        if (member.kind == kind and name.is(member.namespace orelse default_namespace, member.name)) {
            // An item can have more items after it.
            open.next_member = index + @intFromBool(member.list == null);
            return index;
        }
        index += 1;
    }
    return null;
}

test {
    _ = value_text;
    _ = value_type;
    _ = @import("value_storage.zig");
    _ = @import("value_decoder_test.zig");
    _ = @import("value_fuzz_test.zig");
}
