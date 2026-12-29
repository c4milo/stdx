//! What the decoder knows of a Zig type: a table for each struct, made when the program compiles (decision 110).

const std = @import("std");
const constants = @import("../constants.zig");
const value_text = @import("value_text.zig");

/// The part of an element that holds the value of a field.
pub const FieldKind = enum {
    /// A child element.
    element,
    attribute,
    /// The text of the element itself. A struct with such a field has no field of the kind `element`.
    text,
};

/// How a field of a struct maps to XML. The defaults apply to a field that `xml_fields` leaves out.
pub const FieldOptions = struct {
    kind: FieldKind = .element,
    /// The local name of the element or of the attribute. Null means the name of the field, in the style of
    /// `xml_name_style`.
    name: ?[]const u8 = null,
    /// The namespace of the element or of the attribute. Null means the namespace of the parent for an element, and
    /// none for an attribute, as XML Names §6.2 gives an attribute with no prefix.
    namespace: ?[]const u8 = null,
    /// For a list whose items are inside an element of their own: the local name of each item. `name` is then the name
    /// of the element around them. Null means that each item is a child of the struct's own element, with `name`.
    item_name: ?[]const u8 = null,
};

/// The type of the declaration `xml_fields` of a struct `T`: a `FieldOptions` for each field of `T`.
pub fn Fields(comptime T: type) type {
    const fields = @typeInfo(T).@"struct".fields;
    var names: [fields.len][]const u8 = undefined;
    for (&names, fields) |*name, field| name.* = field.name;
    const default: FieldOptions = .{};
    const attributes: [fields.len]std.builtin.Type.StructField.Attributes = @splat(.{ .default_value_ptr = &default });
    const final_names = names;
    return @Struct(.auto, null, &final_names, &@as([fields.len]type, @splat(FieldOptions)), &attributes);
}

/// How the name of a field becomes the name of an element or an attribute. A struct chooses one with the declaration
/// `xml_name_style`.
pub const NameStyle = enum {
    /// `vpc_id` stays `vpc_id`.
    unchanged,
    /// `vpc_id` becomes `vpcId`.
    camel_case,
    /// `vpc_id` becomes `VpcId`.
    pascal_case,

    fn apply(comptime style: NameStyle, comptime name: []const u8) []const u8 {
        if (style == .unchanged) return name;
        var styled: []const u8 = "";
        var is_word_start = style == .pascal_case;
        for (name) |byte| {
            if (byte != '_') styled = styled ++ [_]u8{if (is_word_start) std.ascii.toUpper(byte) else byte};
            is_word_start = byte == '_';
        }
        return styled;
    }
};

/// Where a member's value goes, and how.
pub const Shape = union(enum) {
    /// Bytes that the value keeps.
    string: *const fn (target: *anyopaque, text: []const u8) void,
    /// A boolean, an integer or an enum.
    scalar: *const fn (target: *anyopaque, text: []const u8) value_text.Error!void,
    structure: struct {
        /// The members of the struct. A function, because a type can hold a list of itself.
        members: *const fn () *const Structure,
        /// The place of the struct in the target, which may be an optional.
        open: *const fn (target: *anyopaque) [*]u8,
    },

    fn of(comptime T: type, comptime where: []const u8) Shape {
        const Child = switch (@typeInfo(T)) {
            .optional => |optional| optional.child,
            else => T,
        };
        if (Child == []const u8) return .{ .string = Store(T, Child).string };
        return switch (@typeInfo(Child)) {
            .bool, .int, .@"enum" => .{ .scalar = Store(T, Child).scalar },
            .@"struct" => .{ .structure = .{ .members = members_of(Child), .open = Store(T, Child).open } },
            else => @compileError("decision 110: a value cannot be of the type " ++ @typeName(T) ++ ": " ++ where),
        };
    }
};

pub fn shape_of(comptime T: type) Shape {
    return comptime .of(T, "the root");
}

/// The functions that write a `Child` to a `T`, which is `Child` or an optional of it.
fn Store(comptime T: type, comptime Child: type) type {
    return struct {
        fn string(target: *anyopaque, text: []const u8) void {
            place(target).* = text;
        }

        fn scalar(target: *anyopaque, text: []const u8) value_text.Error!void {
            place(target).* = try value_text.read(Child, text);
        }

        fn open(target: *anyopaque) [*]u8 {
            if (T == Child) return @ptrCast(target);
            place(target).* = @as(Child, undefined);
            return @ptrCast(&place(target).*.?);
        }

        fn place(target: *anyopaque) *T {
            return @ptrCast(@alignCast(target));
        }
    };
}

/// A list: the memory of an item, and how the field gets the finished list.
pub const List = struct {
    item_size: usize,
    item_alignment: usize,
    /// The place of the list in `value_decoder.OpenStruct.lists`.
    index: usize,
    /// The name of each item inside the element of the list, or null.
    item_name: ?[]const u8,
    finish: *const fn (target: *anyopaque, items: []u8, count: usize) void,

    fn of(comptime Item: type, comptime index: usize, comptime item_name: ?[]const u8) List {
        const finish = struct {
            fn finish(target: *anyopaque, items: []u8, count: usize) void {
                const list: *[]const Item = @ptrCast(@alignCast(target));
                list.* = @as([*]const Item, @ptrCast(@alignCast(items.ptr)))[0..count];
            }
        }.finish;
        return .{ .item_size = @sizeOf(Item), .item_alignment = @alignOf(Item), .index = index, .item_name = item_name, .finish = finish };
    }
};

pub const Member = struct {
    /// The name of the field in Zig.
    field_name: []const u8,
    kind: FieldKind,
    name: []const u8,
    namespace: ?[]const u8,
    offset: usize,
    size: usize,
    /// The shape of the field, or of the items of a list.
    shape: Shape,
    list: ?List,
    /// The value of a field that the document leaves out, or null when the document must have it.
    default: ?[*]const u8,
};

pub const Structure = struct {
    members: []const Member,
    list_count: usize,
    /// Whether a member is of the kind `text`.
    has_text: bool,
};

/// Gives a function and not the table, so that a type can hold a list of itself.
pub fn members_of(comptime T: type) *const fn () *const Structure {
    return struct {
        const table = structure_of(T);

        fn get() *const Structure {
            return &table;
        }
    }.get;
}

fn structure_of(comptime T: type) Structure {
    const info = @typeInfo(T).@"struct";
    if (info.is_tuple) @compileError("decision 110: a value cannot be a tuple: " ++ @typeName(T));
    if (info.layout == .@"packed") @compileError("decision 110: a value cannot be a packed struct: " ++ @typeName(T));
    if (info.fields.len > constants.value_fields_max) @compileError(std.fmt.comptimePrint("decision 110: a struct cannot have more than {d} fields: {s}", .{ constants.value_fields_max, @typeName(T) }));
    @setEvalBranchQuota(constants.value_type_branch_quota);
    const style: NameStyle = if (@hasDecl(T, "xml_name_style")) T.xml_name_style else .unchanged;
    const fields: Fields(T) = if (@hasDecl(T, "xml_fields")) T.xml_fields else .{};
    var members: [info.fields.len]Member = undefined;
    var list_count: usize = 0;
    var has_text = false;
    for (&members, info.fields) |*member, field| {
        member.* = member_of(T, field, @field(fields, field.name), style, list_count);
        if (member.list != null) list_count += 1;
        if (member.kind != .text) continue;
        if (has_text) @compileError("decision 110: a struct cannot have two fields for its text: " ++ @typeName(T));
        has_text = true;
    }
    check_members(T, &members, has_text);
    const final_members = members;
    return .{ .members = &final_members, .list_count = list_count, .has_text = has_text };
}

fn member_of(comptime T: type, comptime field: std.builtin.Type.StructField, comptime chosen: FieldOptions, comptime style: NameStyle, comptime list_count: usize) Member {
    const where = @typeName(T) ++ "." ++ field.name;
    if (field.is_comptime) @compileError("decision 110: a struct cannot have a comptime field: " ++ where);
    // The decoder writes a field through a pointer with the alignment of its type.
    if (@offsetOf(T, field.name) % @alignOf(field.type) != 0 or @alignOf(T) < @alignOf(field.type)) @compileError("decision 110: a field cannot have a smaller alignment than its type: " ++ where);
    const Item = ListItem(field.type, where);
    if (Item == null and chosen.item_name != null) @compileError("decision 110: `item_name` is only for a list: " ++ where);
    const shape: Shape = .of(Item orelse field.type, where);
    if (chosen.kind != .element) check_attribute_or_text(where, chosen, Item != null or shape == .structure);
    return .{
        .field_name = field.name,
        .kind = chosen.kind,
        .name = chosen.name orelse style.apply(field.name),
        .namespace = chosen.namespace orelse if (chosen.kind == .attribute) "" else null,
        .offset = @offsetOf(T, field.name),
        .size = @sizeOf(field.type),
        .shape = shape,
        .list = if (Item) |Known| .of(Known, list_count, chosen.item_name) else null,
        .default = default_of(field),
    };
}

/// Refuses what an attribute or a text cannot hold.
fn check_attribute_or_text(comptime where: []const u8, comptime chosen: FieldOptions, comptime has_elements: bool) void {
    if (has_elements) @compileError("decision 110: an attribute or a text cannot be a list or a struct: " ++ where);
    if (chosen.kind == .text and (chosen.name != null or chosen.namespace != null)) @compileError("decision 110: a text cannot have a name or a namespace: " ++ where);
}

/// The type of the items of a list, or null when `T` is no list. `[]const u8` is a string.
fn ListItem(comptime T: type, comptime where: []const u8) ?type {
    if (T == []const u8 or @typeInfo(T) != .pointer) return null;
    const pointer = @typeInfo(T).pointer;
    if (T != []const pointer.child) @compileError("decision 110: a list must be a []const T, not a " ++ @typeName(T) ++ ": " ++ where);
    if (@typeInfo(pointer.child) == .optional) @compileError("decision 110: a list cannot hold optionals: " ++ where);
    return pointer.child;
}

fn default_of(comptime field: std.builtin.Type.StructField) ?[*]const u8 {
    if (field.default_value_ptr) |default| return @ptrCast(default);
    if (@typeInfo(field.type) == .optional) {
        const none: field.type = null;
        return @ptrCast(&none);
    }
    if (ListItem(field.type, field.name) != null) {
        const empty: field.type = &.{};
        return @ptrCast(&empty);
    }
    return null;
}

/// Refuses two members that one element or attribute would fill, and a text member beside a member for a child element.
fn check_members(comptime T: type, comptime members: []const Member, comptime has_text: bool) void {
    for (members, 0..) |member, index| {
        const where = @typeName(T) ++ "." ++ member.field_name;
        if (member.kind == .element and has_text) @compileError("decision 110: a struct with a text cannot have a child element: " ++ where);
        for (members[0..index]) |other| if (is_same_part(member, other)) @compileError("decision 110: two fields cannot have the same name in one namespace: " ++ where);
    }
}

fn is_same_part(comptime left: Member, comptime right: Member) bool {
    if (left.kind != right.kind or !std.mem.eql(u8, left.name, right.name)) return false;
    // The parent of an element may have any namespace, also the one that the other field names.
    return std.mem.eql(u8, left.namespace orelse return true, right.namespace orelse return true);
}

const testing = std.testing;

test "a name style changes the words of a field's name" {
    try testing.expectEqualStrings("vpc_id", comptime NameStyle.unchanged.apply("vpc_id"));
    try testing.expectEqualStrings("vpcId", comptime NameStyle.camel_case.apply("vpc_id"));
    try testing.expectEqualStrings("VpcId", comptime NameStyle.pascal_case.apply("vpc_id"));
    try testing.expectEqualStrings("ipv6Address", comptime NameStyle.camel_case.apply("ipv6_address"));
}
