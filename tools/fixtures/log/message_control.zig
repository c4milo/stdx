//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a message with a line
//! feed. The compile must fail with "decision 91: a message holds a control character".

const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info }) = undefined;
    logger.init(null, &.{});
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "a\nb", .{}) catch {};
}
