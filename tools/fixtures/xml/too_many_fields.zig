//! Check fixture for build/xml_refusals.zig: a struct of 129 fields. The compile MUST fail (decision 110).
const std = @import("std");
const xml = @import("xml");

const field_count = 129;
const Value = @Struct(.auto, null, &names(), &@as([field_count]type, @splat(u8)), &@splat(.{}));

fn names() [field_count][]const u8 {
    @setEvalBranchQuota(100_000);
    var all: [field_count][]const u8 = undefined;
    for (&all, 0..) |*name, index| name.* = std.fmt.comptimePrint("field_{d}", .{index});
    return all;
}

export fn fixture(parser: *xml.Parser, storage: [*]u8, len: usize) void {
    _ = xml.decode_value(Value, "a", parser, storage[0..len]) catch {};
}
