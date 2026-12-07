//! A refusal of decision 91 as amended on 2026-12-07: a list holds strings alone.

const log = @import("log");

export fn fixture(number: u32) void {
    var logger: log.Logger(.{}) = undefined;
    logger.init(null, &.{});
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "", .{ .ports = [_]u32{ number, 443 } }) catch {};
}
