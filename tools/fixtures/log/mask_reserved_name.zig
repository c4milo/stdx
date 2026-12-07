//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a masked name that a
//! record writes itself. The compile must fail with "decision 92: a masked name that a record
//! writes itself".

const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info, .masks = &.{.{ .name = "msg", .mask = .redact }} }) = undefined;
    logger.init(null, &.{});
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "x", .{ .email = "a@example.com" }) catch {};
}
