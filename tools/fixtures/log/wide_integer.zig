//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): an integer of more than 64
//! bits. The compile must fail with "decision 91: an integer of more than 64 bits".

const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info }) = undefined;
    logger.init(null, &.{});
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "x", .{ .wide = @as(u65, 1) }) catch {};
}
