//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a masked name outside
//! decision 94's grammar. The compile must fail with "decision 92: a masked name outside the
//! grammar".

const std = @import("std");
const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info, .masks = &.{.{ .name = "e mail", .mask = .redact }} }) = undefined;
    var buffer: [log.constants.record_len_max]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    logger.init(.{ .writer = &writer }, &.{});
    logger.info(&.{}, "x", .{ .email = "a@example.com" });
}
