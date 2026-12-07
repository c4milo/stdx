//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): fields with no names. The
//! compile must fail with "decision 91: a field needs a name".

const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info }) = undefined;
    logger.init(null, &.{});
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "x", .{ 1, 2 }) catch {};
}
