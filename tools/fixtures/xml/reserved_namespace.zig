//! Check fixture for build/xml_refusals.zig: the reserved namespace of `xmlns`. The compile MUST fail (decision 111).
const xml = @import("xml");

const Value = struct {
    count: u32,

    pub const xml_fields: xml.Fields(Value) = .{ .count = .{ .kind = .attribute, .namespace = "http://www.w3.org/2000/xmlns/" } };
};

export fn fixture(value: *const Value, output: [*]u8, len: usize) void {
    _ = xml.encode_value(Value, "a", value, output[0..len], .{ .features = .{} }) catch {};
}
