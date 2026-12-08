//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a struct as a value. The
//! compile must fail with "decision 91: a field value of this type".

const std = @import("std");
const log = @import("log");

const Point = struct { x: u8 };

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info }) = undefined;
    var buffer: [log.constants.record_len_max]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    logger.init(.{ .writer = &writer }, &.{});
    logger.info(&.{}, "x", .{ .point = Point{ .x = 1 } });
}
