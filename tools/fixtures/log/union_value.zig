//! A fixture of `zig build log-refusals-check` (build/log_refusals.zig): a union as a value. The
//! compile must fail with "decision 91: a field value of this type".

const std = @import("std");
const log = @import("log");

const Either = union(enum) { a: u8, b: u16 };

export fn fixture() void {
    var logger: log.Logger(.{ .level = .info }) = undefined;
    var buffer: [log.constants.record_len_max]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    logger.init(.{ .writer = &writer }, &.{});
    logger.info(&.{}, "x", .{ .either = Either{ .a = 1 } });
}
