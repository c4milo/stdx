//! Check fixture for build/xml_refusals.zig: the name of an item that starts with a digit. The compile MUST fail (decision 111).
const xml = @import("xml");

const Value = struct {
    counts: []const u32,

    pub const xml_fields: xml.Fields(Value) = .{ .counts = .{ .item_name = "1st" } };
};

export fn fixture(value: *const Value, output: [*]u8, len: usize) void {
    _ = xml.encode_value(Value, "a", value, output[0..len], .{ .features = .{} }) catch {};
}
