//! Check fixture for build/xml_refusals.zig: an attribute that declares a namespace. The compile MUST fail (decision 111).
const xml = @import("xml");

const Value = struct {
    xmlns: []const u8,

    pub const xml_fields: xml.Fields(Value) = .{ .xmlns = .{ .kind = .attribute } };
};

export fn fixture(value: *const Value, output: [*]u8, len: usize) void {
    _ = xml.encode_value(Value, "a", value, output[0..len], .{ .features = .{} }) catch {};
}
