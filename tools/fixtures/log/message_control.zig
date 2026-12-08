//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a message with a line
//! feed. The compile must fail with "decision 91: a message holds a control character".

const std = @import("std");
const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info }) = undefined;
    var buffer: [log.constants.record_len_max]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    logger.init(.{ .writer = &writer }, &.{});
    logger.info(&.{}, "a\nb", .{});
}
