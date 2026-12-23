//! Writes the parts of a page with the caller's data. Each name becomes the address of a field when
//! the program compiles, so a page has no lookup and no parse at run time: what is left is the copies,
//! the branches of its sections and the loops over its lists.
const std = @import("std");
const constants = @import("constants.zig");
const html_text = @import("html_text.zig");
const url_text = @import("url_text.zig");
const page_parser = @import("page_parser.zig");
const Part = page_parser.Part;
const Section = page_parser.Section;
const Writer = std.Io.Writer;

/// The method of a type that writes its own HTML.
const method = "write_html";

/// The data of a section, and the scope around it. A name is looked up from the inside out.
fn Scope(comptime Item: type, comptime Outer: type) type {
    return struct { item: *const Item, outer: Outer };
}

/// Writes `parts` with the fields of `data`, a pointer to a struct.
pub fn write(writer: *Writer, comptime parts: []const Part, data: anytype) Writer.Error!void {
    const info = @typeInfo(@TypeOf(data));
    if (info != .pointer or info.pointer.size != .one or @typeInfo(info.pointer.child) != .@"struct") {
        @compileError("decision 102: the data of a page is a pointer to a struct, not a " ++ @typeName(@TypeOf(data)));
    }
    try write_parts(writer, parts, Scope(info.pointer.child, void){ .item = data, .outer = {} });
}

fn write_parts(writer: *Writer, comptime parts: []const Part, scope: anytype) Writer.Error!void {
    inline for (parts) |part| {
        switch (part) {
            .text => |text| try write_text(writer, text),
            .value => |name| try write_value(writer, name, find(name, scope), html_text.write),
            .url_value => |name| try write_value(writer, name, find(name, scope), url_text.write),
            .section => |section| try write_section(writer, section, scope),
        }
    }
}

/// Copies a text whose length is known when the program compiles, so a short one takes no call.
inline fn write_text(writer: *Writer, comptime text: []const u8) Writer.Error!void {
    if (writer.buffer.len - writer.end < text.len) return writer.writeAll(text);
    writer.buffer[writer.end..][0..text.len].* = text[0..text.len].*;
    writer.end += text.len;
}

fn write_section(writer: *Writer, comptime section: Section, scope: anytype) Writer.Error!void {
    const value = find(section.name, scope);
    if (section.inverted) {
        if (!is_there(section.name, value)) try write_parts(writer, section.parts, scope);
        return;
    }
    switch (comptime kind_of(section.name, @TypeOf(value.*))) {
        .truth => if (value.*) try write_parts(writer, section.parts, scope),
        .optional => if (value.*) |*held| try write_item(writer, section, held, scope),
        // A text is one value, and not a list of its bytes.
        .text => if (value.*.len > 0) try write_item(writer, section, value, scope),
        .list => for (value.*[0..]) |*item| try write_item(writer, section, item, scope),
    }
}

inline fn write_item(writer: *Writer, comptime section: Section, item: anytype, scope: anytype) Writer.Error!void {
    const Item = std.meta.Child(@TypeOf(item));
    // An item that is a pointer to a struct gives the fields of that struct.
    if (comptime is_struct_pointer(Item)) {
        return write_parts(writer, section.parts, Scope(std.meta.Child(Item), @TypeOf(scope)){ .item = item.*, .outer = scope });
    }
    try write_parts(writer, section.parts, Scope(Item, @TypeOf(scope)){ .item = item, .outer = scope });
}

fn is_there(comptime name: []const u8, value: anytype) bool {
    return switch (comptime kind_of(name, @TypeOf(value.*))) {
        .truth => value.*,
        .optional => value.* != null,
        .text, .list => value.*.len > 0,
    };
}

const SectionKind = enum { truth, optional, text, list };

fn kind_of(comptime name: []const u8, comptime Value: type) SectionKind {
    if (is_text(Value)) return .text;
    switch (@typeInfo(Value)) {
        .bool => return .truth,
        .optional => return .optional,
        .array => return .list,
        .pointer => |pointer| if (pointer.size == .slice or (pointer.size == .one and @typeInfo(pointer.child) == .array)) return .list,
        else => {},
    }
    @compileError("decision 102: a section needs a bool, an optional, a text or a list: " ++ name ++ " is a " ++ @typeName(Value));
}

/// How a text goes to the page: `html_text.write`, or `url_text.write` where it can start an address.
const WriteText = fn (*Writer, []const u8) Writer.Error!void;

fn write_value(writer: *Writer, comptime name: []const u8, value: anytype, comptime write_as: WriteText) Writer.Error!void {
    const Value = @TypeOf(value.*);
    if (comptime is_text(Value)) return write_as(writer, value.*[0..]);
    switch (@typeInfo(Value)) {
        .int => return write_integer(writer, value.*),
        .@"enum" => |info| if (info.is_exhaustive) return write_as(writer, @tagName(value.*)),
        .optional => return if (value.*) |*held| write_value(writer, name, held, write_as),
        .@"struct", .@"union" => if (@hasDecl(Value, method)) return value.write_html(writer),
        else => {},
    }
    @compileError("decision 102: a value needs a text, an integer, an enum or a type with `write_html`: " ++ name ++ " is a " ++ @typeName(Value));
}

/// Writes `value` in decimal, from its last digit, two digits at a time.
fn write_integer(writer: *Writer, value: anytype) Writer.Error!void {
    const len_max = constants.integer_len_max;
    if (@bitSizeOf(@TypeOf(value)) > @bitSizeOf(u64) or writer.buffer.len - writer.end < len_max) return writer.printInt(value, digit_base, .lower, .{});
    // `rest | 1` has as many digits as `rest`, and is not 0.
    const is_negative = value < 0;
    var rest: u64 = @abs(value);
    const len = @as(usize, std.math.log10_int(rest | 1)) + 1 + @intFromBool(is_negative);
    const digits = writer.buffer[writer.end..][0..len_max];
    digits[0] = '-';
    var end = len;
    while (rest >= pair_base) : (rest /= pair_base) {
        end -= pair_len;
        digits[end..][0..pair_len].* = std.fmt.digits2(@intCast(rest % pair_base));
    }
    const pair = std.fmt.digits2(@intCast(rest));
    if (rest >= digit_base) digits[end - pair_len] = pair[0];
    digits[end - 1] = pair[1];
    writer.end += len;
}

const digit_base = 10;
const pair_base = digit_base * digit_base;
const pair_len = 2;

/// Whether `Value` is a slice of bytes, an array of them, or a pointer to such an array.
fn is_text(comptime Value: type) bool {
    return switch (@typeInfo(Value)) {
        .array => |array| array.child == u8,
        .pointer => |pointer| switch (pointer.size) {
            .slice => pointer.child == u8,
            .one => @typeInfo(pointer.child) == .array and std.meta.Child(pointer.child) == u8,
            else => false,
        },
        else => false,
    };
}

fn is_struct_pointer(comptime Value: type) bool {
    const info = @typeInfo(Value);
    return info == .pointer and info.pointer.size == .one and @typeInfo(info.pointer.child) == .@"struct";
}

/// The type of the address that `find` gives for `name`.
fn Found(comptime name: []const u8, comptime ScopeType: type) type {
    const Item = std.meta.Child(@FieldType(ScopeType, "item"));
    if (std.mem.eql(u8, name, ".")) return *const Item;
    const first = first_name(name);
    if (@typeInfo(Item) == .@"struct" and @hasField(Item, first)) return FoundInside(name, Item);
    const Outer = @FieldType(ScopeType, "outer");
    if (Outer == void) @compileError("decision 102: the page names a value that its data does not have: " ++ name);
    return Found(name, Outer);
}

/// The address of the value `name`: the item itself, or a field of the innermost data that has it.
inline fn find(comptime name: []const u8, scope: anytype) Found(name, @TypeOf(scope)) {
    const Item = std.meta.Child(@TypeOf(scope.item));
    if (comptime std.mem.eql(u8, name, ".")) return scope.item;
    if (comptime @typeInfo(Item) == .@"struct" and @hasField(Item, first_name(name))) return find_inside(name, scope.item);
    return find(name, scope.outer);
}

fn FoundInside(comptime name: []const u8, comptime Item: type) type {
    const first = first_name(name);
    if (@typeInfo(Item) != .@"struct" or !@hasField(Item, first)) @compileError("decision 102: the page names a value that its data does not have: " ++ name);
    const Field = @FieldType(Item, first);
    if (first.len == name.len) return *const Field;
    return FoundInside(name[first.len + 1 ..], if (is_struct_pointer(Field)) std.meta.Child(Field) else Field);
}

inline fn find_inside(comptime name: []const u8, item: anytype) FoundInside(name, std.meta.Child(@TypeOf(item))) {
    const first = comptime first_name(name);
    const field = field_address(first, item);
    if (comptime first.len == name.len) return field;
    const inner = if (comptime is_struct_pointer(@TypeOf(field.*))) field.* else field;
    return find_inside(name[first.len + 1 ..], inner);
}

/// The address of the field `name`. A struct literal has a field whose value the compiler knows at
/// comptime alone, so such a field takes the address of a constant.
inline fn field_address(comptime name: []const u8, item: anytype) *const @FieldType(std.meta.Child(@TypeOf(item)), name) {
    const Item = std.meta.Child(@TypeOf(item));
    const field = @typeInfo(Item).@"struct".fields[std.meta.fieldIndex(Item, name).?];
    if (field.is_comptime) {
        const constant = struct {
            const value: field.type = field.defaultValue().?;
        };
        return &constant.value;
    }
    return &@field(item, name);
}

/// `name` up to its first dot.
fn first_name(comptime name: []const u8) []const u8 {
    return name[0 .. std.mem.indexOfScalar(u8, name, '.') orelse name.len];
}
