//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a float in a call that the
//! build removes. The compile must fail with "decision 91: a float".

const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .err }) = undefined;
    logger.init(null, &.{});
    var output: [256]u8 = undefined;
    _ = logger.format(.debug, &output, &.{}, "x", .{ .ratio = @as(f64, 0.5) }) catch {};
}
