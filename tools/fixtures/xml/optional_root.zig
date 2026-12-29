//! Check fixture for build/xml_refusals.zig: a root element that may have no value. The compile MUST fail (decision 111).
const xml = @import("xml");

const Value = ?u32;

export fn fixture(value: *const Value, output: [*]u8, len: usize) void {
    _ = xml.encode_value(Value, "a", value, output[0..len], .{ .features = .{} }) catch {};
}
