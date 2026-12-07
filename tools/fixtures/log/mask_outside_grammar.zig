//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a masked name outside
//! decision 94's grammar. The compile must fail with "decision 92: a masked name outside the
//! grammar".

const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info, .masks = &.{.{ .name = "e mail", .mask = .redact }} }) = undefined;
    logger.init(null, &.{});
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "x", .{ .email = "a@example.com" }) catch {};
}
