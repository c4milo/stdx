//! Check fixture for build/xml_refusals.zig: a tuple. The compile MUST fail (decision 110).
const xml = @import("xml");

const Value = struct {
    pair: struct { u8, u8 },
};

export fn fixture(parser: *xml.Parser, storage: [*]u8, len: usize) void {
    _ = xml.decode_value(Value, "a", parser, storage[0..len]) catch {};
}
