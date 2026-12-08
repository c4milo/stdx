//! The control of `zig build log-refusals-check` (build/log_refusals.zig): a field of each type
//! that decision 91 allows, lists of strings too, `source`, which decision 94 frees, and a `.redact` mask of decision 92,
//! which a build without `crypto` allows. It reads its level from a `LevelCell`, and writes a record
//! at `always` (decision 93). A text logger writes in a color profile, with `Config.styles` of each
//! color that decision 94 allows. The compile must succeed, or the refusals that fail prove nothing.

const std = @import("std");
const log = @import("log");
const json = @import("json");

const Method = enum { get, post };

export fn fixture(bytes: [*]const u8, len: usize, number: i64) void {
    var logger: log.Logger(.{ .masks = &.{.{ .name = "card", .mask = .redact }} }) = undefined;
    var cell: log.LevelCell = undefined;
    cell.init(.info);
    var buffer: [log.constants.record_len_max]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&buffer);
    logger.init(.{ .writer = &writer }, &.{ .level_cell = &cell });
    const string = bytes[0..len];
    const optional: ?u16 = if (number > 0) 1 else null;
    logger.info(&.{}, "allowed \"types\"", .{
        .boolean = number > 0,
        .unsigned = @as(u64, @intCast(len)),
        .signed = number,
        .literal = 200,
        .decimal = json.Decimal{ .integer = 1, .fraction = 5, .fraction_digits = 1 },
        .method = Method.get,
        .failure = error.Refused,
        .string = string,
        .text = "literal",
        .hex = log.Hex{ .bytes = string },
        .optional = optional,
        .none = null,
        .source = 1,
        .card = string,
        .list = &[_][]const u8{ string, "literal" },
        .array = [_][]const u8{string},
        .slice = @as([]const []const u8, &.{string}),
        .literals = [_]*const [1:0]u8{ "a", "b" },
        .optional_list = @as(?[]const []const u8, null),
    });
    cell.set(.err);
    logger.always(&.{}, "", .{ .card = string });
    var text: log.Logger(.{ .format = .text, .styles = .{
        .debug = .{ .faint = true, .color = 86 },
        .names = &.{
            .{ .name = "status", .style = .{ .bold = true, .color = 63 } },
            .{ .name = "path", .style = .{ .faint = true, .color = 192 } },
            .{ .name = "card", .style = .{ .color = 204 } },
        },
    } }) = undefined;
    text.init(.{ .writer = &writer }, &.{ .color_profile = .ansi256 });
    text.info(&.{}, "styled", .{ .status = 200, .path = string, .card = string, .hosts = &[_][]const u8{string} });
}
