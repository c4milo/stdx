//! The control of `zig build log-refusals-check` (build/log_refusals.zig): a field of each type
//! that decision 91 allows, and `source`, which decision 94 frees. The compile must succeed, or the
//! refusals that fail prove nothing.

const log = @import("log");
const json = @import("json");

const Method = enum { get, post };

export fn fixture(bytes: [*]const u8, len: usize, number: i64) void {
    var logger: log.Logger(.{}) = undefined;
    logger.init(&.{});
    var output: [1024]u8 = undefined;
    const string = bytes[0..len];
    const optional: ?u16 = if (number > 0) 1 else null;
    _ = logger.format(.info, &output, &.{}, "allowed \"types\"", .{
        .boolean = number > 0,
        .unsigned = @as(u64, @intCast(len)),
        .signed = number,
        .literal = 200,
        .decimal = json.Decimal{ .integer = 1, .fraction = 5, .fraction_digits = 1 },
        .method = Method.get,
        .failure = error.Refused,
        .string = string,
        .text = "literal",
        .hex = log.Hex{ .bytes = string },
        .optional = optional,
        .none = null,
        .source = 1,
    }) catch {};
}
