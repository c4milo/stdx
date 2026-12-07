//! The tests of a logger's levels (logger.zig): a level off at compile time or at run time, a
//! `LevelCell` that a logger and its children read, and the records at `always` (decision 93).

const std = @import("std");
const testing = std.testing;
const Logger = @import("logger.zig").Logger;
const Level = @import("logger.zig").Level;
const LevelCell = @import("logger.zig").LevelCell;

test "a level off at compile time or at run time gives no record" {
    var buffer: [64]u8 = undefined;
    var warn_build: Logger(.{ .level = .warn }) = undefined;
    warn_build.init(&.{});
    try testing.expectEqual(0, (try warn_build.format(.info, &buffer, &.{}, "x", .{})).len);
    try testing.expectEqualStrings("level=warn msg=x\n", try warn_build.format(.warn, &buffer, &.{}, "x", .{}));
    var warn_run: Logger(.{ .level = .debug }) = undefined;
    warn_run.init(&.{ .level = .warn });
    try testing.expectEqual(0, (try warn_run.format(.info, &buffer, &.{}, "x", .{})).len);
    try testing.expectEqualStrings("level=error msg=x\n", try warn_run.format(.err, &buffer, &.{}, "x", .{}));
}

test "a set reaches a child that init_with made before it" {
    var cell: LevelCell = undefined;
    cell.init(.info);
    var root: Logger(.{ .level = .debug }) = undefined;
    root.init(&.{ .level = .err, .level_cell = &cell });
    var child: Logger(.{ .level = .debug }) = undefined;
    try child.init_with(&root, .{ .worker = 3 });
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
    logger.init(&.{ .level_cell = &cell });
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
            logger.init(&.{ .level = level });
            try testing.expectEqualStrings("msg=x a=1\n", try logger.format(.always, &buffer, &.{}, "x", .{ .a = 1 }));
            var cell: LevelCell = undefined;
            cell.init(level);
            var with_cell: Each = undefined;
            with_cell.init(&.{ .level = .debug, .level_cell = &cell });
            try testing.expectEqualStrings("msg=x a=1\n", try with_cell.format(.always, &buffer, &.{}, "x", .{ .a = 1 }));
        }
    }
}

test "a logger at always writes the records at always alone" {
    var buffer: [64]u8 = undefined;
    var build_always: Logger(.{ .level = .always }) = undefined;
    build_always.init(&.{});
    try testing.expectEqual(0, (try build_always.format(.err, &buffer, &.{}, "x", .{})).len);
    try testing.expectEqualStrings("msg=x\n", try build_always.format(.always, &buffer, &.{}, "x", .{}));
    var cell: LevelCell = undefined;
    cell.init(.always);
    var run_always: Logger(.{ .level = .debug }) = undefined;
    run_always.init(&.{ .level_cell = &cell });
    try testing.expectEqual(0, (try run_always.format(.err, &buffer, &.{}, "x", .{})).len);
    try testing.expectEqualStrings("\n", try run_always.format(.always, &buffer, &.{}, "", .{}));
}
