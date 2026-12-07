//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a named field's style with
//! a color outside the four. The compile must fail with "decision 94: a color outside 63, 86, 192
//! and 204: 1".

const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .format = .text, .level = .info, .styles = .{ .names = &.{.{ .name = "status", .style = .{ .color = 1 } }} } }) = undefined;
    logger.init(null, &.{ .color_profile = .ansi256 });
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "x", .{ .status = 200 }) catch {};
}
