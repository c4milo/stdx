//! Check fixture for build/xml_refusals.zig: an attribute that is a list. The compile MUST fail (decision 110).
const xml = @import("xml");

const Value = struct {
    counts: []const u8,
    ids: []const u32,

    pub const xml_fields: xml.Fields(Value) = .{ .ids = .{ .kind = .attribute } };
};

export fn fixture(parser: *xml.Parser, storage: [*]u8, len: usize) void {
    _ = xml.decode_value(Value, "a", parser, storage[0..len]) catch {};
}
