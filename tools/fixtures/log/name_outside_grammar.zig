//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a field name with a space.
//! The compile must fail with "decision 91: a field name outside the grammar".

const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info }) = undefined;
    logger.init(null, &.{});
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "x", .{ .@"a b" = 1 }) catch {};
}
