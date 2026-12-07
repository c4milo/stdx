//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a union as a value. The
//! compile must fail with "decision 91: a field value of this type".

const log = @import("log");

const Either = union(enum) { a: u8, b: u16 };

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info }) = undefined;
    logger.init(null, &.{});
    var output: [256]u8 = undefined;
    _ = logger.format(.info, &output, &.{}, "x", .{ .either = Either{ .a = 1 } }) catch {};
}
