//! Check fixture for build/xml_refusals.zig: two fields with one name in XML. The compile MUST fail (decision 110).
const xml = @import("xml");

const Value = struct {
    first: u8,
    second: u8,

    pub const xml_fields: xml.Fields(Value) = .{ .second = .{ .name = "first" } };
};

export fn fixture(parser: *xml.Parser, storage: [*]u8, len: usize) void {
    _ = xml.decode_value(Value, "a", parser, storage[0..len]) catch {};
}
