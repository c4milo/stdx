//! Check fixture for build/xml_refusals.zig: a control character in the name of a tag. The compile MUST fail (decision 111).
const xml = @import("xml");

const Value = struct {
    size: enum { small, @"\x01" },
};

export fn fixture(value: *const Value, output: [*]u8, len: usize) void {
    _ = xml.encode_value(Value, "a", value, output[0..len], .{ .features = .{} }) catch {};
}
