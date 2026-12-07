//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a field name that a record
//! writes itself. The compile must fail with "decision 91: a field name that a record writes
//! itself".

const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info }) = undefined;
    logger.init(null, &.{});
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "x", .{ .msg = 1 }) catch {};
}
