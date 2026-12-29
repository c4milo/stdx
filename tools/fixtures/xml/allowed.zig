//! The control of `zig build xml-refusals-check`: a type with a field of each kind that decisions 110 and 111 allow. The
//! compile must succeed, or the refusals that fail prove nothing.
const xml = @import("xml");

const Price = struct {
    currency: []const u8,
    amount: i64,

    pub const xml_fields: xml.Fields(Price) = .{ .currency = .{ .kind = .attribute }, .amount = .{ .kind = .text } };
};

const Value = struct {
    name: []const u8,
    is_new: bool,
    size: ?enum { small, large },
    price: ?Price,
    parts: []const Value,
    tags: []const []const u8,

    pub const xml_name_style: xml.NameStyle = .camel_case;
    pub const xml_fields: xml.Fields(Value) = .{ .tags = .{ .name = "tagSet", .item_name = "item" } };
};

export fn fixture(parser: *xml.Parser, storage: [*]u8, len: usize) void {
    _ = xml.decode_value(Value, "a", parser, storage[0..len]) catch {};
}

export fn write_fixture(value: *const Value, output: [*]u8, len: usize) void {
    _ = xml.encode_value(Value, "a", value, output[0..len], .{ .features = .{} }) catch {};
}
