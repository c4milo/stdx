//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): fields that are no struct.
//! The compile must fail with "decision 91: fields are a struct".

const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info }) = undefined;
    logger.init(null, &.{});
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "x", @as(u8, 1)) catch {};
}
