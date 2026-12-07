//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): `caller`, a name that a
//! record writes itself since decision 94. The compile must fail with "decision 91: a field name
//! that a record writes itself".

const log = @import("log");

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info }) = undefined;
    logger.init(null, &.{});
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "x", .{ .caller = 1 }) catch {};
}
