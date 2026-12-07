//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): `.keyed_hash` in a build
//! without `crypto`, as the host's graph of the check is. The compile must fail with "decision 92:
//! .keyed_hash needs stdx.crypto". The call writes no masked field, so only `Logger`'s check of
//! its masks can refuse it.

const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info, .masks = &.{.{ .name = "email", .mask = .keyed_hash }} }) = undefined;
    logger.init(null, &.{});
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "x", .{ .user = 1 }) catch {};
}
