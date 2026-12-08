//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a named field's style with
//! a color outside the four. The compile must fail with "decision 94: a color outside 63, 86, 192
//! and 204: 1".

const std = @import("std");
const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .format = .text, .level = .info, .styles = .{ .names = &.{.{ .name = "status", .style = .{ .color = 1 } }} } }) = undefined;
    var buffer: [log.constants.record_len_max]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    logger.init(.{ .writer = &writer }, &.{ .color_profile = .ansi256 });
    logger.info(&.{}, "x", .{ .status = 200 });
}
