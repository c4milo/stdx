//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a name that the masks hold
//! twice. The compile must fail with "decision 92: a name that the masks hold twice".

const std = @import("std");
const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info, .masks = &.{ .{ .name = "email", .mask = .redact }, .{ .name = "email", .mask = .redact } } }) = undefined;
    var buffer: [log.constants.record_len_max]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    logger.init(.{ .writer = &writer }, &.{});
    logger.info(&.{}, "x", .{ .email = "a@example.com" });
}
