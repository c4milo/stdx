//! A refusal of decision 92: a `.keyed_hash` mask on a list. HMAC takes one run of bytes, which a
//! list does not hold. It compiles against a graph with `crypto`, since a graph without it refuses
//! `.keyed_hash` first.

const log = @import("log");

export fn fixture(bytes: [*]const u8, len: usize) void {
    var logger: log.Logger(.{ .masks = &.{.{ .name = "emails", .mask = .keyed_hash }} }) = undefined;
    logger.init(&.{});
    var output: [256]u8 = undefined;
    const emails = [_][]const u8{bytes[0..len]};
    _ = logger.format(.info, &output, &.{}, "", .{ .emails = @as([]const []const u8, &emails) }) catch {};
}
