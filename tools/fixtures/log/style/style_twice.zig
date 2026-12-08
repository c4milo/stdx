//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a name that the styles
//! hold twice. The compile must fail with "decision 94: a name that the styles hold twice: status".

const std = @import("std");
const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .format = .text, .level = .info, .styles = .{ .names = &.{ .{ .name = "status", .style = .{ .bold = true } }, .{ .name = "status", .style = .{ .faint = true } } } } }) = undefined;
    var buffer: [log.constants.record_len_max]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    logger.init(.{ .writer = &writer }, &.{ .color_profile = .ansi256 });
    logger.info(&.{}, "x", .{ .status = 200 });
}
