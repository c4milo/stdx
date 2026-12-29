//! What the decoder and the encoder know of a Zig type: a table for each struct, made when the program compiles
//! (decisions 110 and 111).

const std = @import("std");
const characters = @import("../characters.zig");
const constants = @import("../constants.zig");
const Declaration = @import("../encoder/token_output.zig").Declaration;
const token_check = @import("../encoder/token_check.zig");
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

/// Gives the text of a value, or null for an optional with none. It writes the text of an integer into `buffer`.
pub const Load = *const fn (source: *const anyopaque, buffer: *value_text.IntegerBuffer) error{UnknownEnumName}!?[]const u8;

/// Where a member's value goes and where it comes from, and how.
pub const Shape = union(enum) {
    /// Bytes that the value keeps.
    string: struct { store: *const fn (target: *anyopaque, text: []const u8) void, load: Load },
    /// A boolean, an integer or an enum.
    scalar: struct { store: *const fn (target: *anyopaque, text: []const u8) value_text.Error!void, load: Load },
    structure: struct {
        /// The members of the struct. A function, because a type can hold a list of itself.
        members: *const fn () *const Structure,
        /// The place of the struct in the target, which may be an optional.
        open: *const fn (target: *anyopaque) [*]u8,
        /// The place of the struct in a finished value, or null for an optional with none.
        find: *const fn (source: *const anyopaque) ?[*]const u8,
    },

    fn of(comptime T: type, comptime where: []const u8) Shape {
        const Child = switch (@typeInfo(T)) {
            .optional => |optional| optional.child,
            else => T,
        };
        if (Child == []const u8) return .{ .string = .{ .store = Access(T, Child).store_string, .load = Access(T, Child).load } };
        return switch (@typeInfo(Child)) {
            .bool, .int, .@"enum" => scalar: {
                if (@typeInfo(Child) == .int and @bitSizeOf(Child) > constants.value_integer_bits_max) @compileError(std.fmt.comptimePrint("decision 111: an integer cannot have more than {d} bits: {s}", .{ constants.value_integer_bits_max, where }));
                if (@typeInfo(Child) == .@"enum") for (@typeInfo(Child).@"enum".fields) |tag| check_tag(where, tag.name);
                break :scalar .{ .scalar = .{ .store = Access(T, Child).store_scalar, .load = Access(T, Child).load } };
            },
            .@"struct" => .{ .structure = .{ .members = members_of(Child), .open = Access(T, Child).open, .find = Access(T, Child).find } },
            else => @compileError("decision 110: a value cannot be of the type " ++ @typeName(T) ++ ": " ++ where),
        };
    }
};

pub fn shape_of(comptime T: type) Shape {
    @setEvalBranchQuota(constants.value_type_branch_quota);
    return comptime .of(T, "the root");
}

/// The functions that write a `Child` to a `T`, which is `Child` or an optional of it, and those that read it.
fn Access(comptime T: type, comptime Child: type) type {
    return struct {
        fn store_string(target: *anyopaque, text: []const u8) void {
            place(target).* = text;
        }

        fn store_scalar(target: *anyopaque, text: []const u8) value_text.Error!void {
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

        fn load(source: *const anyopaque, buffer: *value_text.IntegerBuffer) error{UnknownEnumName}!?[]const u8 {
            const child: *const Child = @ptrCast(@alignCast(find(source) orelse return null));
            return if (Child == []const u8) child.* else try value_text.write(Child, child.*, buffer);
        }

        fn find(source: *const anyopaque) ?[*]const u8 {
            if (T == Child) return @ptrCast(source);
            const optional: *const T = @ptrCast(@alignCast(source));
            return if (optional.*) |*child| @ptrCast(child) else null;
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
    /// The items of a finished list.
    find: *const fn (source: *const anyopaque) Items,

    pub const Items = struct { first: [*]const u8, count: usize };

    fn of(comptime Item: type, comptime index: usize, comptime item_name: ?[]const u8) List {
        const access = struct {
            fn finish(target: *anyopaque, items: []u8, count: usize) void {
                const list: *[]const Item = @ptrCast(@alignCast(target));
                list.* = @as([*]const Item, @ptrCast(@alignCast(items.ptr)))[0..count];
            }

            fn find(source: *const anyopaque) Items {
                const list: *const []const Item = @ptrCast(@alignCast(source));
                return .{ .first = @ptrCast(list.ptr), .count = list.len };
            }
        };
        return .{ .item_size = @sizeOf(Item), .item_alignment = @alignOf(Item), .index = index, .item_name = item_name, .finish = access.finish, .find = access.find };
    }
};

pub const Member = struct {
    /// The name of the field in Zig.
    field_name: []const u8,
    kind: FieldKind,
    name: []const u8,
    namespace: ?[]const u8,
    /// The qualified name that the encoder gives an attribute, and its prefix when that needs a declaration.
    attribute_name: []const u8,
    prefix: ?Prefix,
    offset: usize,
    size: usize,
    /// The shape of the field, or of the items of a list.
    shape: Shape,
    list: ?List,
    /// The value of a field that the document leaves out, or null when the document must have it.
    default: ?[*]const u8,
};

/// The prefix that the encoder gives the attributes of one namespace in a struct.
pub const Prefix = struct {
    /// The first field that is an attribute of the namespace.
    index: usize,
    declaration: Declaration,
};

pub const Structure = struct {
    /// The attributes, then the others, each in the order of the fields. The encoder writes them in this order.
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
    for (&members, info.fields, 0..) |*member, field, index| {
        member.* = member_of(T, field, @field(fields, field.name), style, members[0..index], list_count);
        if (member.list != null) list_count += 1;
        if (member.kind != .text) continue;
        if (has_text) @compileError("decision 110: a struct cannot have two fields for its text: " ++ @typeName(T));
        has_text = true;
    }
    check_members(T, &members, has_text);
    const final_members = attributes_first(&members);
    return .{ .members = &final_members, .list_count = list_count, .has_text = has_text };
}

fn attributes_first(comptime members: []const Member) [members.len]Member {
    var attributes: []const Member = &.{};
    var others: []const Member = &.{};
    for (members) |member| {
        if (member.kind == .attribute) attributes = attributes ++ .{member} else others = others ++ .{member};
    }
    return (attributes ++ others)[0..members.len].*;
}

fn member_of(comptime T: type, comptime field: std.builtin.Type.StructField, comptime chosen: FieldOptions, comptime style: NameStyle, comptime earlier: []const Member, comptime list_count: usize) Member {
    const where = @typeName(T) ++ "." ++ field.name;
    check_field(T, field, where);
    const Item = ListItem(field.type, where);
    if (Item == null and chosen.item_name != null) @compileError("decision 110: `item_name` is only for a list: " ++ where);
    const shape: Shape = .of(Item orelse field.type, where);
    if (chosen.kind != .element) check_attribute_or_text(where, chosen, Item != null or shape == .structure);
    const name = chosen.name orelse style.apply(field.name);
    const namespace: ?[]const u8 = chosen.namespace orelse if (chosen.kind == .attribute) "" else null;
    check_names(where, chosen, name);
    const prefix = if (chosen.kind == .attribute) attribute_prefix(namespace.?, earlier) else null;
    return .{
        .field_name = field.name,
        .kind = chosen.kind,
        .name = name,
        .namespace = namespace,
        .attribute_name = if (chosen.kind == .attribute) attribute_name(namespace.?, prefix, name) else name,
        .prefix = prefix,
        .offset = @offsetOf(T, field.name),
        .size = @sizeOf(field.type),
        .shape = shape,
        .list = if (Item) |Known| .of(Known, list_count, chosen.item_name) else null,
        .default = default_of(field),
    };
}

/// The prefix that an attribute must declare, or null when it needs no declaration. The attributes of one
/// namespace share a prefix.
fn attribute_prefix(comptime namespace: []const u8, comptime earlier: []const Member) ?Prefix {
    if (namespace.len == 0 or std.mem.eql(u8, namespace, constants.xml_namespace)) return null;
    for (earlier) |member| {
        if (member.prefix) |prefix| if (std.mem.eql(u8, prefix.declaration.namespace, namespace)) return prefix;
    }
    return .{ .index = earlier.len, .declaration = .{ .name = std.fmt.comptimePrint("xmlns:ns{d}", .{earlier.len}), .namespace = namespace } };
}

fn attribute_name(comptime namespace: []const u8, comptime prefix: ?Prefix, comptime name: []const u8) []const u8 {
    if (prefix) |known| return known.declaration.name["xmlns:".len..] ++ ":" ++ name;
    // The prefix `xml` needs no declaration (XML Names §3).
    return if (namespace.len > 0) "xml:" ++ name else name;
}

fn check_field(comptime T: type, comptime field: std.builtin.Type.StructField, comptime where: []const u8) void {
    if (field.is_comptime) @compileError("decision 110: a struct cannot have a comptime field: " ++ where);
    // The decoder writes a field through a pointer with the alignment of its type.
    if (@offsetOf(T, field.name) % @alignOf(field.type) != 0 or @alignOf(T) < @alignOf(field.type)) @compileError("decision 110: a field cannot have a smaller alignment than its type: " ++ where);
}

/// Refuses names that the encoder cannot write.
fn check_names(comptime where: []const u8, comptime chosen: FieldOptions, comptime name: []const u8) void {
    if (chosen.kind != .text) check_name(where, name);
    // XML Names §3: this attribute declares a namespace, and the encoder writes the declarations itself.
    const is_declaration = chosen.kind == .attribute and std.mem.eql(u8, name, "xmlns") and (chosen.namespace orelse "").len == 0;
    if (is_declaration) @compileError("decision 111: the attribute `xmlns` declares a namespace, which is an option of the encoder: " ++ where);
    if (chosen.item_name) |item_name| check_name(where, item_name);
    if (chosen.namespace) |namespace| check_namespace(where, chosen.kind, namespace);
}

/// Refuses a name that is not a valid local name: a name of XML with no colon (XML Names §4).
fn check_name(comptime where: []const u8, comptime name: []const u8) void {
    const checked = token_check.name(name);
    if (std.meta.isError(checked) or std.mem.indexOfScalar(u8, name, ':') != null) @compileError("decision 111: `" ++ name ++ "` is not a valid local name: " ++ where);
}

/// Refuses the namespace of `xmlns`, which only declarations have, and that of `xml` for an element. The encoder gives an
/// element a default namespace, which cannot be that one (XML Names §3).
fn check_namespace(comptime where: []const u8, comptime kind: FieldKind, comptime namespace: []const u8) void {
    const is_reserved = std.mem.eql(u8, namespace, constants.xmlns_namespace) or (kind == .element and std.mem.eql(u8, namespace, constants.xml_namespace));
    if (is_reserved) @compileError("decision 111: the namespace is reserved: " ++ where);
    check_text(where, namespace);
}

/// Refuses the name of an enum's tag that no text gives.
fn check_tag(comptime where: []const u8, comptime tag: []const u8) void {
    if (value_text.trim(tag).len < tag.len) @compileError("decision 111: the name of an enum's tag has white space at an end, which the decoder ignores: " ++ where);
    check_text(where, tag);
}

/// Refuses a text of the type that a document of XML 1.0 cannot hold (XML §2.2).
fn check_text(comptime where: []const u8, comptime text: []const u8) void {
    if (characters.check_each(text, true, .@"1.0").refused != null) @compileError("decision 111: a namespace or the name of an enum's tag has a character that XML 1.0 does not allow: " ++ where);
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
