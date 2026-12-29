//! Check fixture for build/xml_refusals.zig: a text beside a child element. The compile MUST fail (decision 110).
const xml = @import("xml");

const Value = struct {
    note: []const u8,
    count: u8,

    pub const xml_fields: xml.Fields(Value) = .{ .note = .{ .kind = .text } };
};

export fn fixture(parser: *xml.Parser, storage: [*]u8, len: usize) void {
    _ = xml.decode_value(Value, "a", parser, storage[0..len]) catch {};
}
