//! A refusal of decision 91 as amended on 2026-12-07: a list holds strings alone.

const std = @import("std");
const log = @import("log");

export fn fixture(number: u32) void {
    var logger: log.Logger(.{}) = undefined;
    var buffer: [log.constants.record_len_max]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    logger.init(.{ .writer = &writer }, &.{});
    logger.info(&.{}, "", .{ .ports = [_]u32{ number, 443 } });
}
