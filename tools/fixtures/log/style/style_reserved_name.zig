//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a styled name that a
//! record writes itself. The compile must fail with "decision 94: a styled name that a record
//! writes itself: level".

const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .format = .text, .level = .info, .styles = .{ .names = &.{.{ .name = "level", .style = .{ .bold = true } }} } }) = undefined;
    logger.init(null, &.{ .color_profile = .ansi256 });
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "x", .{ .status = 200 }) catch {};
}
