//! Check fixture for build/xml_refusals.zig: an integer of more than 128 bits. The compile MUST fail (decision 111).
const xml = @import("xml");

const Value = struct {
    count: u129,
};

export fn fixture(value: *const Value, output: [*]u8, len: usize) void {
    _ = xml.encode_value(Value, "a", value, output[0..len], .{ .features = .{} }) catch {};
}
