//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a comptime integer that 64
//! bits do not hold. The compile must fail with "decision 91: an integer of more than 64 bits".

const std = @import("std");
const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info }) = undefined;
    var buffer: [log.constants.record_len_max]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    logger.init(.{ .writer = &writer }, &.{});
    logger.info(&.{}, "x", .{ .wide = 18446744073709551616 });
}
