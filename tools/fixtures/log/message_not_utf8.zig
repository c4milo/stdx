//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a message that is not
//! UTF-8. The compile must fail with "decision 91: a message must be UTF-8".

const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info }) = undefined;
    logger.init(null, &.{});
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "\xff", .{}) catch {};
}
