//! `Logger(config)`: a prefix, a level and the fields of `init_with`, which each record of the
//! logger repeats (decision 91, **The module**). This step gives the direct path, `format`, which
//! writes a record into a slice the caller owns (design §8 step 43).

const std = @import("std");
const assert = std.debug.assert;
const builtin = @import("builtin");
const codec = @import("codec");
const constants = @import("constants.zig");
const logfmt = @import("logfmt.zig");
const record = @import("record.zig");
const value = @import("value.zig");

pub const Level = record.Level;
pub const Stamp = record.Stamp;

/// The format of each record of a logger (decision 91, **The formats**).
pub const Format = enum {
    /// `name=value` pairs, one space apart, by decision 94's grammar.
    logfmt,
};

/// What a `Logger` type fixes when the program builds.
pub const Config = struct {
    format: Format = .logfmt,
    /// The least severe level that the binary keeps. A call below it compiles to nothing. The
    /// default is that of `std.log`: `debug` in a Debug build, and `info` in the others.
    level: Level = if (builtin.mode == .Debug) .debug else .info,
};

/// What `init` copies into a logger. Each field has a default.
pub const Options = struct {
    /// The least severe level that the logger writes at run time. The default keeps each level
    /// that `Config.level` keeps.
    level: Level = .debug,
    /// The value of each record's `prefix` pair: `prefix_len_max` bytes at most. A record of an
    /// empty prefix has no `prefix` pair.
    prefix: []const u8 = "",
    /// The bytes of a string value that a record keeps. A longer value is cut, and ends with
    /// `constants.cut_mark` (decision 91, **Values from the network**).
    value_len_max: u32 = constants.value_len_max_default,
};

/// A logger whose format and least severe level `config` fixes.
pub fn Logger(comptime config: Config) type {
    return struct {
        const Self = @This();

        level: Level,
        value_len_max: u32,
        prefix_len: u8,
        context_len: u16,
        prefix: [constants.prefix_len_max]u8,
        /// The fields of `init_with`, encoded once as pairs, each with a space before it (claim L2).
        context: [constants.context_len_max]u8,

        /// Copies `options` into the logger, which keeps no pointer to them.
        pub fn init(self: *Self, options: *const Options) void {
            assert(options.prefix.len <= constants.prefix_len_max);
            assert(options.value_len_max >= constants.value_len_min);
            assert(options.value_len_max <= constants.record_len_max);
            self.level = options.level;
            self.value_len_max = options.value_len_max;
            self.prefix_len = @intCast(options.prefix.len);
            self.context_len = 0;
            @memcpy(self.prefix[0..options.prefix.len], options.prefix);
        }

        /// Copies `parent` into `child`, then encodes `fields` once at the end of the child's
        /// context. It fails with `error.NoSpaceLeft` when the fields do not fit in
        /// `context_len_max` bytes, and the child is then a copy of the parent.
        pub fn init_with(child: *Self, parent: *const Self, fields: anytype) error{NoSpaceLeft}!void {
            assert(child != parent);
            assert(parent.context_len <= constants.context_len_max);
            child.* = parent.*;
            var writer: codec.Writer = .init(child.context[child.context_len..]);
            try record.write_fields(&writer, fields, child.value_len_max);
            child.context_len += @intCast(writer.written().len);
            assert(child.context_len <= constants.context_len_max);
        }

        /// Writes a record at `level` into `output`, and returns it. It returns an empty slice when
        /// `Config.level` or the logger's level is less severe than `level`. It returns
        /// `error.NoSpaceLeft`, and no record, when the record does not fit.
        pub fn format(
            self: *const Self,
            comptime level: Level,
            output: []u8,
            stamp: *const Stamp,
            comptime message: []const u8,
            fields: anytype,
        ) error{NoSpaceLeft}![]const u8 {
            // A call that the build removes still checks its message and its fields.
            comptime value.check_fields(@TypeOf(fields));
            _ = comptime logfmt.message_text(message);
            if (comptime !config.level.keeps(level)) return output[0..0];
            if (!self.level.keeps(level)) return output[0..0];
            var writer: codec.Writer = .init(output);
            const head: record.Head = .{
                .prefix = self.prefix[0..self.prefix_len],
                .context = self.context[0..self.context_len],
                .value_len_max = self.value_len_max,
            };
            try record.write(&writer, level, &head, stamp, message, fields);
            const written = writer.written();
            assert(written[written.len - 1] == '\n');
            return written;
        }
    };
}

// Tests.

const testing = std.testing;

test "the record of decision 91's example" {
    const Example = Logger(.{ .format = .logfmt, .level = .info });
    var root: Example = undefined;
    root.init(&.{ .prefix = "api" });
    var worker: Example = undefined;
    try worker.init_with(&root, .{ .worker = @as(u32, 3) });
    var buffer: [256]u8 = undefined;
    const path: []const u8 = "/a b";
    const line = try worker.format(.info, &buffer, &.{ .time = .{ .unix_milliseconds = 1_796_576_645_123 } }, "served", .{ .status = 200, .path = path });
    try testing.expectEqualStrings(
        "time=2026-12-06T17:04:05.123Z level=info prefix=api msg=served worker=3 status=200 path=\"/a b\"\n",
        line,
    );
}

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

test "a context that does not fit leaves the child a copy of its parent" {
    const Plain = Logger(.{ .level = .debug });
    var root: Plain = undefined;
    root.init(&.{ .prefix = "p", .value_len_max = constants.context_len_max });
    var child: Plain = undefined;
    const long: [constants.context_len_max]u8 = @splat('a');
    try testing.expectError(error.NoSpaceLeft, child.init_with(&root, .{ .long = @as([]const u8, &long) }));
    try testing.expectEqual(root.context_len, child.context_len);
    var buffer: [64]u8 = undefined;
    try testing.expectEqualStrings("level=info prefix=p msg=x\n", try child.format(.info, &buffer, &.{}, "x", .{}));
}

test "a child's context follows its parent's, in order" {
    const Plain = Logger(.{ .level = .debug });
    var root: Plain = undefined;
    root.init(&.{ .value_len_max = 4 });
    var first: Plain = undefined;
    try first.init_with(&root, .{ .a = @as([]const u8, "abcdef") });
    var second: Plain = undefined;
    try second.init_with(&first, .{ .a = true });
    var buffer: [64]u8 = undefined;
    try testing.expectEqualStrings("level=debug msg=x a=abcd... a=true a=1\n", try second.format(.debug, &buffer, &.{}, "x", .{ .a = 1 }));
}

test "a record with no room returns an error, and writes nothing past the output" {
    var logger: Logger(.{ .level = .debug }) = undefined;
    logger.init(&.{});
    var buffer: [16]u8 = @splat('#');
    try testing.expectError(error.NoSpaceLeft, logger.format(.info, buffer[0..8], &.{}, "served", .{}));
    try testing.expectEqualSlices(u8, "########", buffer[8..]);
}
