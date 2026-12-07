//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a name that the masks hold
//! twice. The compile must fail with "decision 92: a name that the masks hold twice".

const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info, .masks = &.{ .{ .name = "email", .mask = .redact }, .{ .name = "email", .mask = .redact } } }) = undefined;
    logger.init(null, &.{});
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "x", .{ .email = "a@example.com" }) catch {};
}
