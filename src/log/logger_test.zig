//! The tests of a logger (logger.zig): the record of decision 91's example, the context of
//! `init_with`, a level off at compile time or at run time, a `LevelCell` that a logger and its
//! children read, and the records at `always` (decision 93). ring_test.zig holds the tests of the
//! capture, and logger_print_test.zig those of `print`.

const std = @import("std");
const testing = std.testing;
const constants = @import("constants.zig");
const style = @import("style.zig");
const Logger = @import("logger.zig").Logger;
const Level = @import("logger.zig").Level;
const LevelCell = @import("logger.zig").LevelCell;

test "a level off at compile time or at run time gives no record" {
    var buffer: [64]u8 = undefined;
    var warn_build: Logger(.{ .level = .warn }) = undefined;
    warn_build.init(null, &.{});
    try testing.expectEqual(0, (try warn_build.format(.info, &buffer, &.{}, "x", .{})).len);
    try testing.expectEqualStrings("level=warn msg=x\n", try warn_build.format(.warn, &buffer, &.{}, "x", .{}));
    var warn_run: Logger(.{ .level = .debug }) = undefined;
    warn_run.init(null, &.{ .level = .warn });
    try testing.expectEqual(0, (try warn_run.format(.info, &buffer, &.{}, "x", .{})).len);
    try testing.expectEqualStrings("level=error msg=x\n", try warn_run.format(.err, &buffer, &.{}, "x", .{}));
}

test "a set reaches a child that init_with made before it" {
    var cell: LevelCell = undefined;
    cell.init(.info);
    var root: Logger(.{ .level = .debug }) = undefined;
    root.init(null, &.{ .level = .err, .level_cell = &cell });
    var child: Logger(.{ .level = .debug }) = undefined;
    try child.init_with(&root, null, .{ .worker = 3 });
    var buffer: [64]u8 = undefined;
    // The cell replaces `Options.level`, which is `err`.
    try testing.expectEqualStrings("level=info msg=x worker=3\n", try child.format(.info, &buffer, &.{}, "x", .{}));
    cell.set(.warn);
    try testing.expectEqual(.warn, cell.get());
    try testing.expectEqual(0, (try child.format(.info, &buffer, &.{}, "x", .{})).len);
    try testing.expectEqual(0, (try root.format(.info, &buffer, &.{}, "x", .{})).len);
    try testing.expectEqualStrings("level=warn msg=x worker=3\n", try child.format(.warn, &buffer, &.{}, "x", .{}));
    cell.set(.debug);
    try testing.expectEqualStrings("level=debug msg=x\n", try root.format(.debug, &buffer, &.{}, "x", .{}));
}

test "a set below Config.level turns no call on" {
    var cell: LevelCell = undefined;
    cell.init(.debug);
    var logger: Logger(.{ .level = .info }) = undefined;
    logger.init(null, &.{ .level_cell = &cell });
    var buffer: [64]u8 = undefined;
    try testing.expectEqual(0, (try logger.format(.debug, &buffer, &.{}, "x", .{})).len);
    try testing.expectEqualStrings("level=info msg=x\n", try logger.format(.info, &buffer, &.{}, "x", .{}));
}

test "a record at always passes each level of Config.level, of Options.level and of a cell" {
    const levels = @typeInfo(Level).@"enum".fields;
    var buffer: [64]u8 = undefined;
    inline for (levels) |config_field| {
        const Each = Logger(.{ .level = @enumFromInt(config_field.value) });
        inline for (levels) |options_field| {
            const level: Level = @enumFromInt(options_field.value);
            var logger: Each = undefined;
            logger.init(null, &.{ .level = level });
            try testing.expectEqualStrings("msg=x a=1\n", try logger.format(.always, &buffer, &.{}, "x", .{ .a = 1 }));
            var cell: LevelCell = undefined;
            cell.init(level);
            var with_cell: Each = undefined;
            with_cell.init(null, &.{ .level = .debug, .level_cell = &cell });
            try testing.expectEqualStrings("msg=x a=1\n", try with_cell.format(.always, &buffer, &.{}, "x", .{ .a = 1 }));
        }
    }
}

test "a logger at always writes the records at always alone" {
    var buffer: [64]u8 = undefined;
    var build_always: Logger(.{ .level = .always }) = undefined;
    build_always.init(null, &.{});
    try testing.expectEqual(0, (try build_always.format(.err, &buffer, &.{}, "x", .{})).len);
    try testing.expectEqualStrings("msg=x\n", try build_always.format(.always, &buffer, &.{}, "x", .{}));
    var cell: LevelCell = undefined;
    cell.init(.always);
    var run_always: Logger(.{ .level = .debug }) = undefined;
    run_always.init(null, &.{ .level_cell = &cell });
    try testing.expectEqual(0, (try run_always.format(.err, &buffer, &.{}, "x", .{})).len);
    try testing.expectEqualStrings("\n", try run_always.format(.always, &buffer, &.{}, "", .{}));
}

test "the record of decision 91's example" {
    const Example = Logger(.{ .format = .logfmt, .level = .info });
    var root: Example = undefined;
    root.init(null, &.{ .prefix = "api" });
    var worker: Example = undefined;
    try worker.init_with(&root, null, .{ .worker = @as(u32, 3) });
    var buffer: [256]u8 = undefined;
    const path: []const u8 = "/a b";
    const line = try worker.format(.info, &buffer, &.{ .time = .{ .unix_milliseconds = 1_796_576_645_123 } }, "served", .{ .status = 200, .path = path });
    try testing.expectEqualStrings(
        "time=2026-12-06T17:04:05.123Z level=info prefix=api msg=served worker=3 status=200 path=\"/a b\"\n",
        line,
    );
}

test "a text logger writes the time in Config.time_layout, at the offset of Options" {
    const Text = Logger(.{ .format = .text, .level = .info, .time_layout = .date_clock });
    var root: Text = undefined;
    root.init(null, &.{ .prefix = "api", .utc_offset_minutes = -330 });
    var worker: Text = undefined;
    try worker.init_with(&root, null, .{ .worker = @as(u32, 3) });
    var buffer: [256]u8 = undefined;
    const line = try worker.format(.info, &buffer, &.{ .time = .{ .unix_milliseconds = 1_796_576_645_123 } }, "served", .{ .status = 200 });
    try testing.expectEqualStrings("2026/12/06 11:34:05 INFO  api: served worker=3 status=200\n", line);
}

test "a text logger writes the styles of Config.styles in Options.color_profile, its context too" {
    const Text = Logger(.{ .format = .text, .level = .info, .styles = .{
        .warn = .{ .faint = true, .color = style.warn_color },
        .names = &.{.{ .name = "worker", .style = .{ .bold = true } }},
    } });
    var root: Text = undefined;
    root.init(null, &.{ .prefix = "api", .color_profile = .ansi });
    var worker: Text = undefined;
    try worker.init_with(&root, null, .{ .worker = @as(u32, 3), .zone = "eu" });
    var buffer: [256]u8 = undefined;
    const line = try worker.format(.warn, &buffer, &.{}, "slow", .{ .status = 200 });
    try testing.expectEqualStrings(
        "\x1b[2;92mWARN\x1b[m  \x1b[1;2mapi:\x1b[m slow \x1b[1mworker\x1b[m\x1b[2m=\x1b[m3 \x1b[2mzone\x1b[m\x1b[2m=\x1b[meu " ++
            "\x1b[2mstatus\x1b[m\x1b[2m=\x1b[m200\n",
        line,
    );
    // The other formats write no style, whatever the profile.
    const Logfmt = Logger(.{ .format = .logfmt, .level = .info });
    var plain: Logfmt = undefined;
    plain.init(null, &.{ .prefix = "api", .color_profile = .true_color });
    var child: Logfmt = undefined;
    try child.init_with(&plain, null, .{ .worker = @as(u32, 3) });
    try testing.expectEqualStrings("level=warn prefix=api msg=slow worker=3 status=200\n", try child.format(.warn, &buffer, &.{}, "slow", .{ .status = 200 }));
}

test "a context that does not fit leaves the child a copy of its parent" {
    const Plain = Logger(.{ .level = .debug });
    var root: Plain = undefined;
    root.init(null, &.{ .prefix = "p", .value_len_max = constants.context_len_max });
    var child: Plain = undefined;
    const long: [constants.context_len_max]u8 = @splat('a');
    try testing.expectError(error.NoSpaceLeft, child.init_with(&root, null, .{ .long = @as([]const u8, &long) }));
    try testing.expectEqual(root.context_len, child.context_len);
    var buffer: [64]u8 = undefined;
    try testing.expectEqualStrings("level=info prefix=p msg=x\n", try child.format(.info, &buffer, &.{}, "x", .{}));
}

test "a child's context follows its parent's, in order" {
    const Plain = Logger(.{ .level = .debug });
    var root: Plain = undefined;
    root.init(null, &.{ .value_len_max = 4 });
    var first: Plain = undefined;
    try first.init_with(&root, null, .{ .a = @as([]const u8, "abcdef") });
    var second: Plain = undefined;
    try second.init_with(&first, null, .{ .a = true });
    var buffer: [64]u8 = undefined;
    try testing.expectEqualStrings("level=debug msg=x a=abcd... a=true a=1\n", try second.format(.debug, &buffer, &.{}, "x", .{ .a = 1 }));
}

test "a text child writes the blocks of each context after the first line, in order" {
    const Text = Logger(.{ .format = .text, .level = .info });
    var root: Text = undefined;
    root.init(null, &.{ .prefix = "api" });
    var first: Text = undefined;
    try first.init_with(&root, null, .{ .hosts = &[_][]const u8{ "a", "b" }, .zone = "eu" });
    var second: Text = undefined;
    try second.init_with(&first, null, .{ .note = "x\ny", .worker = @as(u32, 3) });
    var buffer: [256]u8 = undefined;
    try testing.expectEqualStrings(
        "INFO  api: served zone=eu worker=3 status=200\n  hosts=\n  │ a\n  │ b\n  note=\n  │ x\n  │ y\n" ++
            "  methods=\n  │ GET\n",
        try second.format(.info, &buffer, &.{}, "served", .{ .status = 200, .methods = &[_][]const u8{"GET"} }),
    );
    // A context that does not fit leaves the child a copy of its parent, its blocks too.
    var full: Text = undefined;
    const long: [constants.context_len_max]u8 = @splat('a');
    try testing.expectError(error.NoSpaceLeft, full.init_with(&second, null, .{ .more = @as([]const u8, &long) }));
    try testing.expectEqual(second.context_line_len, full.context_line_len);
    try testing.expectEqualSlices(u8, second.context[0..second.context_len], full.context[0..full.context_len]);
    // The first line of this context fits, and its block does not.
    var lines: [constants.context_len_max]u8 = @splat('a');
    lines[1] = '\n';
    try testing.expectError(error.NoSpaceLeft, full.init_with(&second, null, .{ .tag = "y", .more = @as([]const u8, &lines) }));
    try testing.expectEqual(second.context_line_len, full.context_line_len);
    try testing.expectEqualSlices(u8, second.context[0..second.context_len], full.context[0..full.context_len]);
    // The other formats write each field of a context on its one line.
    const Plain = Logger(.{ .level = .info });
    var plain_root: Plain = undefined;
    plain_root.init(null, &.{});
    var plain: Plain = undefined;
    try plain.init_with(&plain_root, null, .{ .hosts = &[_][]const u8{ "a", "b" }, .note = "x\ny" });
    try testing.expectEqual(plain.context_len, plain.context_line_len);
    try testing.expectEqualStrings("level=info hosts=[a,b] note=\"x\\ny\"\n", try plain.format(.info, &buffer, &.{}, "", .{}));
}

test "a record with no room returns an error, and writes nothing past the output" {
    var logger: Logger(.{ .level = .debug }) = undefined;
    logger.init(null, &.{});
    var buffer: [16]u8 = @splat('#');
    try testing.expectError(error.NoSpaceLeft, logger.format(.info, buffer[0..8], &.{}, "served", .{}));
    try testing.expectEqualSlices(u8, "########", buffer[8..]);
}
