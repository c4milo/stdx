//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a pointer that is no
//! string. The compile must fail with "decision 91: a pointer".

const std = @import("std");
const log = @import("log");

const number: u32 = 7;

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info }) = undefined;
    var buffer: [log.constants.record_len_max]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    logger.init(.{ .writer = &writer }, &.{});
    logger.info(&.{}, "x", .{ .at = @as(*const u32, &number) });
}
