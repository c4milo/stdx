//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a name that the styles
//! hold twice. The compile must fail with "decision 94: a name that the styles hold twice: status".

const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .format = .text, .level = .info, .styles = .{ .names = &.{ .{ .name = "status", .style = .{ .bold = true } }, .{ .name = "status", .style = .{ .faint = true } } } } }) = undefined;
    logger.init(null, &.{ .color_profile = .ansi256 });
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "x", .{ .status = 200 }) catch {};
}
