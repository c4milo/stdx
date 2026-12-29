//! Check fixture for build/xml_refusals.zig: a list of optionals. The compile MUST fail (decision 110).
const xml = @import("xml");

const Value = struct {
    counts: []const ?u32,
};

export fn fixture(parser: *xml.Parser, storage: [*]u8, len: usize) void {
    _ = xml.decode_value(Value, "a", parser, storage[0..len]) catch {};
}
