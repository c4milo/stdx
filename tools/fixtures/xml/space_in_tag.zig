//! Check fixture for build/xml_refusals.zig: a space at the end of a tag's name. The compile MUST fail (decision 111).
const xml = @import("xml");

const Value = struct {
    size: enum { small, @"large " },
};

export fn fixture(value: *const Value, output: [*]u8, len: usize) void {
    _ = xml.encode_value(Value, "a", value, output[0..len], .{ .features = .{} }) catch {};
}
