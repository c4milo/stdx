//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a styled name that a
//! record writes itself. The compile must fail with "decision 94: a styled name that a record
//! writes itself: level".

const std = @import("std");
const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .format = .text, .level = .info, .styles = .{ .names = &.{.{ .name = "level", .style = .{ .bold = true } }} } }) = undefined;
    var buffer: [log.constants.record_len_max]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    logger.init(.{ .writer = &writer }, &.{ .color_profile = .ansi256 });
    logger.info(&.{}, "x", .{ .status = 200 });
}
