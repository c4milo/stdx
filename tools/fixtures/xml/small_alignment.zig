//! Check fixture for build/xml_refusals.zig: a field that starts at any byte. The compile MUST fail (decision 110).
const xml = @import("xml");

const Value = extern struct {
    is_new: bool,
    size: u32 align(1),
};

export fn fixture(parser: *xml.Parser, storage: [*]u8, len: usize) void {
    _ = xml.decode_value(Value, "a", parser, storage[0..len]) catch {};
}
