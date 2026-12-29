//! Check fixture for build/xml_refusals.zig: two fields for one text. The compile MUST fail (decision 110).
const xml = @import("xml");

const Value = struct {
    first: []const u8,
    second: []const u8,

    pub const xml_fields: xml.Fields(Value) = .{ .first = .{ .kind = .text }, .second = .{ .kind = .text } };
};

export fn fixture(parser: *xml.Parser, storage: [*]u8, len: usize) void {
    _ = xml.decode_value(Value, "a", parser, storage[0..len]) catch {};
}
