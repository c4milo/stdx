//! Check fixture for build/xml_refusals.zig: a field with items that is no list. The compile MUST fail (decision 110).
const xml = @import("xml");

const Value = struct {
    count: u8,

    pub const xml_fields: xml.Fields(Value) = .{ .count = .{ .item_name = "item" } };
};

export fn fixture(parser: *xml.Parser, storage: [*]u8, len: usize) void {
    _ = xml.decode_value(Value, "a", parser, storage[0..len]) catch {};
}
