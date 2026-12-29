//! Check fixture for build/xml_refusals.zig: a name with a colon. The compile MUST fail (decision 111).
const xml = @import("xml");

const Value = struct {
    count: u32,

    pub const xml_fields: xml.Fields(Value) = .{ .count = .{ .name = "a:count" } };
};

export fn fixture(value: *const Value, output: [*]u8, len: usize) void {
    _ = xml.encode_value(Value, "a", value, output[0..len], .{ .features = .{} }) catch {};
}
