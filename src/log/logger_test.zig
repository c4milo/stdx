//! The tests of a logger (logger.zig): the record of decision 91's example, the context of
//! `init_with`, a level off at compile time or at run time, a `LevelCell` that a logger and its
//! children read, the records at `always` (decision 93), and `enabled`. ring_test.zig holds the
//! tests of the capture, and logger_writer_test.zig those of the writer.

const std = @import("std");
const testing = std.testing;
const constants = @import("constants.zig");
const style = @import("style.zig");
const Logger = @import("logger.zig").Logger;
const Level = @import("logger.zig").Level;
const LevelCell = @import("logger.zig").LevelCell;
const encode_record = @import("logger.zig").encode_record;
const RecordWriter = @import("record_writer_test.zig").RecordWriter;

test "a level off at compile time or at run time gives no record" {
    var records: RecordWriter = undefined;
    records.init();
    var warn_build: Logger(.{ .level = .warn }) = undefined;
    warn_build.init(records.destination(), &.{});
    try testing.expectEqual(0, records.of(&warn_build, .info, &.{}, "x", .{}).len);
    try testing.expectEqualStrings("level=warn msg=x\n", records.of(&warn_build, .warn, &.{}, "x", .{}));
    var warn_run: Logger(.{ .level = .debug }) = undefined;
    warn_run.init(records.destination(), &.{ .level = .warn });
    try testing.expectEqual(0, records.of(&warn_run, .info, &.{}, "x", .{}).len);
    try testing.expectEqualStrings("level=error msg=x\n", records.of(&warn_run, .err, &.{}, "x", .{}));
}

test "a set reaches a child that init_with made before it" {
    var records: RecordWriter = undefined;
    records.init();
    var cell: LevelCell = undefined;
    cell.init(.info);
    var root: Logger(.{ .level = .debug }) = undefined;
    root.init(records.destination(), &.{ .level = .err, .level_cell = &cell });
    var child: Logger(.{ .level = .debug }) = undefined;
    try child.init_with(&root, records.destination(), .{ .worker = 3 });
    // The cell replaces `Options.level`, which is `err`.
    try testing.expectEqualStrings("level=info msg=x worker=3\n", records.of(&child, .info, &.{}, "x", .{}));
    cell.set(.warn);
    try testing.expectEqual(.warn, cell.get());
    try testing.expectEqual(0, records.of(&child, .info, &.{}, "x", .{}).len);
    try testing.expectEqual(0, records.of(&root, .info, &.{}, "x", .{}).len);
    try testing.expectEqualStrings("level=warn msg=x worker=3\n", records.of(&child, .warn, &.{}, "x", .{}));
    cell.set(.debug);
    try testing.expectEqualStrings("level=debug msg=x\n", records.of(&root, .debug, &.{}, "x", .{}));
}

test "a set below Config.level turns no call on" {
    var records: RecordWriter = undefined;
    records.init();
    var cell: LevelCell = undefined;
    cell.init(.debug);
    var logger: Logger(.{ .level = .info }) = undefined;
    logger.init(records.destination(), &.{ .level_cell = &cell });
    try testing.expectEqual(0, records.of(&logger, .debug, &.{}, "x", .{}).len);
    try testing.expectEqualStrings("level=info msg=x\n", records.of(&logger, .info, &.{}, "x", .{}));
}

test "enabled checks Config.level, then the level of the cell or of the logger" {
    var records: RecordWriter = undefined;
    records.init();
    var cell: LevelCell = undefined;
    cell.init(.warn);
    var logger: Logger(.{ .level = .info }) = undefined;
    logger.init(records.destination(), &.{ .level = .debug, .level_cell = &cell });
    try testing.expect(logger.enabled(.err));
    try testing.expect(!logger.enabled(.info));
    cell.set(.debug);
    try testing.expect(logger.enabled(.info));
    // `Config.level` removes `debug`, whatever the level of the cell.
    try testing.expect(!logger.enabled(.debug));
    var no_cell: Logger(.{ .level = .debug }) = undefined;
    no_cell.init(records.destination(), &.{ .level = .warn });
    try testing.expect(no_cell.enabled(.always));
    try testing.expect(no_cell.enabled(.warn));
    try testing.expect(!no_cell.enabled(.info));
}

test "a record at always passes each level of Config.level, of Options.level and of a cell" {
    var records: RecordWriter = undefined;
    records.init();
    const levels = @typeInfo(Level).@"enum".field_values;
    inline for (levels) |config_value| {
        const Each = Logger(.{ .level = @fromBackingInt(@intCast(config_value)) });
        inline for (levels) |options_value| {
            const level: Level = @fromBackingInt(@intCast(options_value));
            var logger: Each = undefined;
            logger.init(records.destination(), &.{ .level = level });
            try testing.expectEqualStrings("msg=x a=1\n", records.of(&logger, .always, &.{}, "x", .{ .a = 1 }));
            var cell: LevelCell = undefined;
            cell.init(level);
            var with_cell: Each = undefined;
            with_cell.init(records.destination(), &.{ .level = .debug, .level_cell = &cell });
            try testing.expectEqualStrings("msg=x a=1\n", records.of(&with_cell, .always, &.{}, "x", .{ .a = 1 }));
        }
    }
}

test "a logger at always writes the records at always alone" {
    var records: RecordWriter = undefined;
    records.init();
    var build_always: Logger(.{ .level = .always }) = undefined;
    build_always.init(records.destination(), &.{});
    try testing.expectEqual(0, records.of(&build_always, .err, &.{}, "x", .{}).len);
    try testing.expectEqualStrings("msg=x\n", records.of(&build_always, .always, &.{}, "x", .{}));
    var cell: LevelCell = undefined;
    cell.init(.always);
    var run_always: Logger(.{ .level = .debug }) = undefined;
    run_always.init(records.destination(), &.{ .level_cell = &cell });
    try testing.expectEqual(0, records.of(&run_always, .err, &.{}, "x", .{}).len);
    try testing.expectEqualStrings("\n", records.of(&run_always, .always, &.{}, "", .{}));
}

test "the record of decision 91's example" {
    var records: RecordWriter = undefined;
    records.init();
    const Example = Logger(.{ .format = .logfmt, .level = .info });
    var root: Example = undefined;
    root.init(records.destination(), &.{ .prefix = "api" });
    var worker: Example = undefined;
    try worker.init_with(&root, records.destination(), .{ .worker = @as(u32, 3) });
    const path: []const u8 = "/a b";
    const line = records.of(&worker, .info, &.{ .time = .{ .unix_milliseconds = 1_796_576_645_123 } }, "served", .{ .status = 200, .path = path });
    try testing.expectEqualStrings(
        "time=2026-12-06T17:04:05.123Z level=info prefix=api msg=served worker=3 status=200 path=\"/a b\"\n",
        line,
    );
}

test "a text logger writes the time in Config.time_layout, at the offset of Options" {
    var records: RecordWriter = undefined;
    records.init();
    const Text = Logger(.{ .format = .text, .level = .info, .time_layout = .date_clock });
    var root: Text = undefined;
    root.init(records.destination(), &.{ .prefix = "api", .utc_offset_minutes = -330 });
    var worker: Text = undefined;
    try worker.init_with(&root, records.destination(), .{ .worker = @as(u32, 3) });
    const line = records.of(&worker, .info, &.{ .time = .{ .unix_milliseconds = 1_796_576_645_123 } }, "served", .{ .status = 200 });
    try testing.expectEqualStrings("2026/12/06 11:34:05 INFO  api: served worker=3 status=200\n", line);
}

test "a text logger writes the styles of Config.styles in Options.color_profile, its context too" {
    var records: RecordWriter = undefined;
    records.init();
    const Text = Logger(.{ .format = .text, .level = .info, .styles = .{
        .warn = .{ .faint = true, .color = style.warn_color },
        .names = &.{.{ .name = "worker", .style = .{ .bold = true } }},
    } });
    var root: Text = undefined;
    root.init(records.destination(), &.{ .prefix = "api", .color_profile = .ansi });
    var worker: Text = undefined;
    try worker.init_with(&root, records.destination(), .{ .worker = @as(u32, 3), .zone = "eu" });
    const line = records.of(&worker, .warn, &.{}, "slow", .{ .status = 200 });
    try testing.expectEqualStrings(
        "\x1b[2;92mWARN\x1b[m  \x1b[1;2mapi:\x1b[m slow \x1b[1mworker\x1b[m\x1b[2m=\x1b[m3 \x1b[2mzone\x1b[m\x1b[2m=\x1b[meu " ++
            "\x1b[2mstatus\x1b[m\x1b[2m=\x1b[m200\n",
        line,
    );
    // The other formats write no style, whatever the profile.
    const Logfmt = Logger(.{ .format = .logfmt, .level = .info });
    var plain: Logfmt = undefined;
    plain.init(records.destination(), &.{ .prefix = "api", .color_profile = .true_color });
    var child: Logfmt = undefined;
    try child.init_with(&plain, records.destination(), .{ .worker = @as(u32, 3) });
    try testing.expectEqualStrings("level=warn prefix=api msg=slow worker=3 status=200\n", records.of(&child, .warn, &.{}, "slow", .{ .status = 200 }));
}

test "a context that does not fit leaves the child a copy of its parent" {
    var records: RecordWriter = undefined;
    records.init();
    const Plain = Logger(.{ .level = .debug });
    var root: Plain = undefined;
    root.init(records.destination(), &.{ .prefix = "p", .value_len_max = constants.context_len_max });
    var child: Plain = undefined;
    const long: [constants.context_len_max]u8 = @splat('a');
    try testing.expectError(error.NoSpaceLeft, child.init_with(&root, records.destination(), .{ .long = @as([]const u8, &long) }));
    try testing.expectEqual(root.context_len, child.context_len);
    try testing.expectEqualStrings("level=info prefix=p msg=x\n", records.of(&child, .info, &.{}, "x", .{}));
}

test "a child's context follows its parent's, in order" {
    var records: RecordWriter = undefined;
    records.init();
    const Plain = Logger(.{ .level = .debug });
    var root: Plain = undefined;
    root.init(records.destination(), &.{ .value_len_max = 4 });
    var first: Plain = undefined;
    try first.init_with(&root, records.destination(), .{ .a = @as([]const u8, "abcdef") });
    var second: Plain = undefined;
    try second.init_with(&first, records.destination(), .{ .a = true });
    try testing.expectEqualStrings("level=debug msg=x a=abcd... a=true a=1\n", records.of(&second, .debug, &.{}, "x", .{ .a = 1 }));
}

test "a text child writes the blocks of each context after the first line, in order" {
    var records: RecordWriter = undefined;
    records.init();
    const Text = Logger(.{ .format = .text, .level = .info });
    var root: Text = undefined;
    root.init(records.destination(), &.{ .prefix = "api" });
    var first: Text = undefined;
    try first.init_with(&root, records.destination(), .{ .hosts = &[_][]const u8{ "a", "b" }, .zone = "eu" });
    var second: Text = undefined;
    try second.init_with(&first, records.destination(), .{ .note = "x\ny", .worker = @as(u32, 3) });
    try testing.expectEqualStrings(
        "INFO  api: served zone=eu worker=3 status=200\n  hosts=\n  │ a\n  │ b\n  note=\n  │ x\n  │ y\n" ++
            "  methods=\n  │ GET\n",
        records.of(&second, .info, &.{}, "served", .{ .status = 200, .methods = &[_][]const u8{"GET"} }),
    );
    // A context that does not fit leaves the child a copy of its parent, its blocks too.
    var full: Text = undefined;
    const long: [constants.context_len_max]u8 = @splat('a');
    try testing.expectError(error.NoSpaceLeft, full.init_with(&second, records.destination(), .{ .more = @as([]const u8, &long) }));
    try testing.expectEqual(second.context_line_len, full.context_line_len);
    try testing.expectEqualSlices(u8, second.context[0..second.context_len], full.context[0..full.context_len]);
    // The first line of this context fits, and its block does not.
    var lines: [constants.context_len_max]u8 = @splat('a');
    lines[1] = '\n';
    try testing.expectError(error.NoSpaceLeft, full.init_with(&second, records.destination(), .{ .tag = "y", .more = @as([]const u8, &lines) }));
    try testing.expectEqual(second.context_line_len, full.context_line_len);
    try testing.expectEqualSlices(u8, second.context[0..second.context_len], full.context[0..full.context_len]);
    // The other formats write each field of a context on its one line.
    const Plain = Logger(.{ .level = .info });
    var plain_root: Plain = undefined;
    plain_root.init(records.destination(), &.{});
    var plain: Plain = undefined;
    try plain.init_with(&plain_root, records.destination(), .{ .hosts = &[_][]const u8{ "a", "b" }, .note = "x\ny" });
    try testing.expectEqual(plain.context_len, plain.context_line_len);
    try testing.expectEqualStrings("level=info hosts=[a,b] note=\"x\\ny\"\n", records.of(&plain, .info, &.{}, "", .{}));
}

test "a record with no room returns an error, and writes nothing past the output" {
    var records: RecordWriter = undefined;
    records.init();
    var logger: Logger(.{ .level = .debug }) = undefined;
    logger.init(records.destination(), &.{});
    var buffer: [16]u8 = @splat('#');
    try testing.expectError(error.NoSpaceLeft, encode_record(&logger, .info, buffer[0..8], &.{}, "served", .{}));
    try testing.expectEqualSlices(u8, "########", buffer[8..]);
}
