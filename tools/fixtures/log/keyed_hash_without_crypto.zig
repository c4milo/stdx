//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): `.keyed_hash` in a build
//! without `crypto`, as the host's graph of the check is. The compile must fail with "decision 92:
//! .keyed_hash needs stdx.crypto". The call writes no masked field, so only `Logger`'s check of
//! its masks can refuse it.

const std = @import("std");
const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info, .masks = &.{.{ .name = "email", .mask = .keyed_hash }} }) = undefined;
    var buffer: [log.constants.record_len_max]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    logger.init(.{ .writer = &writer }, &.{});
    logger.info(&.{}, "x", .{ .user = 1 });
}
