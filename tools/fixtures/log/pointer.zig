//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a pointer that is no
//! string. The compile must fail with "decision 91: a pointer".

const log = @import("log");

const number: u32 = 7;

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info }) = undefined;
    logger.init(null, &.{});
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "x", .{ .at = @as(*const u32, &number) }) catch {};
}
