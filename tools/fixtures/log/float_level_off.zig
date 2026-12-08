//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a float in a call that the
//! build removes. The compile must fail with "decision 91: a float".

const std = @import("std");
const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .err }) = undefined;
    var buffer: [log.constants.record_len_max]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    logger.init(.{ .writer = &writer }, &.{});
    logger.debug(&.{}, "x", .{ .ratio = @as(f64, 0.5) });
}
