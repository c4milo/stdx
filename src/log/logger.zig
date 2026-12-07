//! `Logger(config)`: a prefix, a level and the fields of `init_with`, which each record of the
//! logger repeats (decision 91, **The module**). It gives the direct path: `format` writes a record
//! into a slice the caller owns (design §8 step 43), and `print` into the free buffer of a
//! `std.Io.Writer` (step 47).

const std = @import("std");
const assert = std.debug.assert;
const builtin = @import("builtin");
const codec = @import("codec");
const constants = @import("constants.zig");
const platform = @import("platform");
const logfmt = @import("logfmt.zig");
const mask = @import("mask.zig");
const record = @import("record.zig");
const record_json = @import("record_json.zig");
const record_text = @import("record_text.zig");
const style = @import("style.zig");
const time = @import("time.zig");
const value = @import("value.zig");

pub const Level = record.Level;
pub const Stamp = record.Stamp;

/// A level that the program changes while it runs, for each logger that points at it (decision
/// 93, **A level change at run time**). It sits on a cache line of its own, in storage that the
/// program owns. Keep it alive while a logger reads it. It holds nothing to release.
pub const LevelCell = struct {
    /// The integer of a `Level`. An atomic value takes no 3-bit enum, so the cell keeps a byte.
    level: std.atomic.Value(u8) align(std.atomic.cache_line),

    comptime {
        assert(@sizeOf(LevelCell) == std.atomic.cache_line);
    }

    /// Starts the cell at `level`.
    pub fn init(cell: *LevelCell, level: Level) void {
        cell.* = .{ .level = .init(@intFromEnum(level)) };
    }

    /// Changes the cell's level, from any thread. A record can see the old level for a short time
    /// after the change.
    pub fn set(cell: *LevelCell, level: Level) void {
        cell.level.store(@intFromEnum(level), .monotonic);
    }

    /// The cell's level, with relaxed order: one plain load on x86_64 and arm64.
    pub fn get(cell: *const LevelCell) Level {
        return @enumFromInt(cell.level.load(.monotonic));
    }
};

/// The format of each record of a logger (decision 91, **The formats**).
pub const Format = enum {
    /// `name=value` pairs, one space apart, by decision 94's grammar.
    logfmt,
    /// One JSON text (RFC 8259 §2), an object with a member for each pair, then a line feed.
    json,
    /// The same object as one text of a JSON text sequence (RFC 7464 §2.2).
    json_sequence,
    /// A line for people: the time, the level's word, the caller, the prefix and the message,
    /// then the fields as `name=value` (decisions 93 and 94, **Text**).
    text,
};

/// What a `Logger` type fixes when the program builds.
pub const Config = struct {
    format: Format = .logfmt,
    /// The least severe level that the binary keeps. A call below it compiles to nothing, and
    /// `.always` keeps the calls at `always` alone. The default is that of `std.log`: `debug` in a
    /// Debug build, and `info` in the others.
    level: Level = if (builtin.mode == .Debug) .debug else .info,
    /// The fields that hold personal data, each with its mask. Each record of the logger writes
    /// the mask's text in place of the value of each field of that name (decision 92).
    masks: []const mask.FieldMask = &.{},
    /// The layout of the time in `.text` (decision 93, **The time layout**). `.logfmt` and JSON
    /// write a `date-time` of RFC 3339 §5.6 in UTC, whatever the layout.
    time_layout: time.Layout = .rfc3339,
    /// The style of each level's word in `.text`, and of the names in `names`. The default is
    /// decision 94's table. The caller, the prefix, each other name and each "=" keep the table's
    /// styles (decision 94 as amended on 2026-12-07).
    styles: style.Styles = .{},
};

/// The errors of `print`: the record does not fit in the writer's buffer, or the writer's flush
/// failed. `WriteFailed` is the error of `std.Io.Writer`.
pub const PrintError = error{ NoSpaceLeft, WriteFailed };

/// What `init` copies into a logger. Each field has a default.
pub const Options = struct {
    /// The least severe level that the logger writes at run time. The default keeps each level
    /// that `Config.level` keeps. With `level_cell`, the cell's level replaces it.
    level: Level = .debug,
    /// A level that the program changes while it runs. `init` copies the pointer, and `init_with`
    /// copies it to the child, so one `set` reaches a logger and each of its children (decision
    /// 93). A `set` cannot turn on a call that `Config.level` removes.
    level_cell: ?*const LevelCell = null,
    /// The value of each record's `prefix` pair: `prefix_len_max` bytes at most. A record of an
    /// empty prefix has no `prefix` pair.
    prefix: []const u8 = "",
    /// The bytes of a string value that a record keeps. A longer value is cut, and ends with
    /// `constants.cut_mark` (decision 91, **Values from the network**).
    value_len_max: u32 = constants.value_len_max_default,
    /// The key of each `.keyed_hash` field, and the `hash` value of the program's `stdx.crypto`
    /// context. With none, such a field writes the mark of `.redact`. A build without `crypto`
    /// holds nothing here (decision 92, **The key**).
    keyed_hash: mask.OptionalKeyedHash = mask.no_keyed_hash,
    /// The CPU's features, which the program detects once with `platform.CpuFeatures.detect()`.
    /// The `json` module's `Encoder` of `.json` and `.json_sequence` takes them. The default
    /// takes the scalar paths.
    features: platform.CpuFeatures = .none(),
    /// The offset from UTC, in minutes from -1439 to +1439, of the time that `.text` writes. A
    /// time whose local date falls outside the years 0000 to 9999 goes out in UTC (decision 93).
    /// The offset stays the same for the logger's life, so a program that changes its offset
    /// makes a new logger.
    utc_offset_minutes: i16 = 0,
    /// What the program's terminal shows, which the program's own check of its terminal picks
    /// (decision 94, **Colors**). `.text` writes the styles of `Config.styles` in it, and with
    /// `.none` a record holds no ESC byte. The other formats write no style.
    color_profile: style.ColorProfile = .none,
};

/// Writes one record in the format of `config`.
fn write_record(
    comptime config: Config,
    writer: *codec.Writer,
    comptime level: Level,
    head: *const record.Head,
    stamp: *const Stamp,
    comptime message: []const u8,
    fields: anytype,
) error{NoSpaceLeft}!void {
    const masks = config.masks;
    switch (config.format) {
        .logfmt => try record.write(writer, level, masks, head, stamp, message, fields),
        .json => try record_json.write(writer, level, masks, .text, head, stamp, message, fields),
        .json_sequence => try record_json.write(writer, level, masks, .sequence, head, stamp, message, fields),
        .text => try record_text.write(writer, level, masks, config.time_layout, config.styles, head, stamp, message, fields),
    }
}

/// Writes the fields of `init_with` that `part` holds in the format of `config`, each with its
/// separator before it. Only `.text` writes blocks, so the other formats write each field for
/// `.first_line`, and none for `.blocks`. `head` gives the key, the features, the profile and
/// `value_len_max`.
fn write_context(
    comptime config: Config,
    writer: *codec.Writer,
    head: *const record.Head,
    fields: anytype,
    comptime part: record_text.Part,
) error{NoSpaceLeft}!void {
    const masks = config.masks;
    const key = head.keyed_hash;
    const len_max = head.value_len_max;
    if (config.format != .text and part == .blocks) return;
    switch (config.format) {
        .logfmt => try record.write_fields(writer, masks, key, fields, len_max, .after),
        .json, .json_sequence => try record_json.write_fields(writer, masks, key, head.features, fields, len_max, .after),
        .text => try record_text.write_fields(writer, masks, config.styles, head.color_profile, key, fields, len_max, .after, part),
    }
}

/// The body of `Logger.print`, for a logger of each `Config`: the record goes into the writer's
/// free buffer, or, after one flush, into the room that the flush freed.
fn print_record(
    logger: anytype,
    comptime level: Level,
    writer: *std.Io.Writer,
    stamp: *const Stamp,
    comptime message: []const u8,
    fields: anytype,
) PrintError!void {
    const written = logger.format(level, writer.unusedCapacitySlice(), stamp, message, fields) catch |err| switch (err) {
        error.NoSpaceLeft => again: {
            // The flush drains the whole records before this one. A fixed writer's flush frees no
            // room, so its second try fails too.
            try writer.flush();
            break :again try logger.format(level, writer.unusedCapacitySlice(), stamp, message, fields);
        },
    };
    assert(written.len == 0 or written.ptr == writer.unusedCapacitySlice().ptr);
    writer.advance(written.len);
}

/// A logger whose format, least severe level and masks `config` fixes.
pub fn Logger(comptime config: Config) type {
    comptime mask.check(config.masks);
    comptime style.check(config.styles);
    return struct {
        const Self = @This();

        /// Whether the logger keeps a key: a logger with no `.keyed_hash` mask keeps none.
        const needs_key = mask.needs_key(config.masks);

        level: Level,
        /// The copy of `Options.level_cell`, which each child of the logger copies too.
        level_cell: ?*const LevelCell,
        value_len_max: u32,
        prefix_len: u8,
        context_len: u16,
        /// The bytes of `context` that `.text` writes on the first line of each record. The blocks
        /// follow them, up to `context_len`. In the other formats, `context_len` bytes.
        context_line_len: u16,
        prefix: [constants.prefix_len_max]u8,
        /// The fields of `init_with`, encoded once, each with its separator before it: a space in
        /// `.logfmt`, and a comma in JSON (claim L2).
        context: [constants.context_len_max]u8,
        /// The copy of `Options.keyed_hash`, which each copy of the logger holds (decision 92).
        keyed_hash: if (needs_key) mask.OptionalKeyedHash else void,
        /// The copy of `Options.features`, which each copy of the logger holds. A logger of
        /// `.logfmt` reads none of them.
        features: platform.CpuFeatures,
        /// The copy of `Options.utc_offset_minutes`, which `.text` alone reads.
        utc_offset_minutes: i16,
        /// The copy of `Options.color_profile`, which `.text` alone reads.
        color_profile: style.ColorProfile,

        /// Copies `options` into the logger, which keeps no pointer to them.
        pub fn init(self: *Self, options: *const Options) void {
            assert(options.prefix.len <= constants.prefix_len_max);
            assert(options.value_len_max >= constants.value_len_min);
            assert(options.value_len_max <= constants.record_len_max);
            assert(@abs(options.utc_offset_minutes) <= constants.utc_offset_minutes_max);
            self.level = options.level;
            self.level_cell = options.level_cell;
            self.value_len_max = options.value_len_max;
            self.prefix_len = @intCast(options.prefix.len);
            self.context_len = 0;
            self.context_line_len = 0;
            @memcpy(self.prefix[0..options.prefix.len], options.prefix);
            if (needs_key) self.keyed_hash = options.keyed_hash;
            self.features = options.features;
            self.utc_offset_minutes = options.utc_offset_minutes;
            self.color_profile = options.color_profile;
        }

        /// Copies `parent` into `child`, then encodes `fields` once at the end of the child's
        /// context, each masked field as its mask's text. In `.text`, the fields of the first line
        /// go after those of the parent's first line, and the blocks after the parent's blocks. It
        /// fails with `error.NoSpaceLeft` when the fields do not fit in `context_len_max` bytes,
        /// and the child is then a copy of the parent.
        pub fn init_with(child: *Self, parent: *const Self, fields: anytype) error{NoSpaceLeft}!void {
            assert(child != parent);
            assert(parent.context_line_len <= parent.context_len);
            assert(parent.context_len <= constants.context_len_max);
            child.* = parent.*;
            child.add_context(fields) catch |err| {
                child.* = parent.*;
                return err;
            };
            assert(child.context_line_len <= child.context_len);
            assert(child.context_len <= constants.context_len_max);
        }

        /// Encodes `fields` at the end of the context: first the fields of the first line, which
        /// then move before the blocks that the context holds, then the blocks.
        fn add_context(self: *Self, fields: anytype) error{NoSpaceLeft}!void {
            const blocks_len = self.context_len - self.context_line_len;
            var writer: codec.Writer = .init(self.context[self.context_len..]);
            try write_context(config, &writer, &self.head(), fields, .first_line);
            const line_len: u16 = @intCast(writer.written().len);
            std.mem.rotate(u8, self.context[self.context_line_len .. self.context_len + line_len], blocks_len);
            self.context_line_len += line_len;
            self.context_len += line_len;
            writer = .init(self.context[self.context_len..]);
            try write_context(config, &writer, &self.head(), fields, .blocks);
            self.context_len += @intCast(writer.written().len);
        }

        /// Writes a record at `level` into `output`, and returns it. It returns an empty slice when
        /// `Config.level` or the logger's level is less severe than `level`. A record at `always`
        /// passes each level, and holds no level pair. It returns `error.NoSpaceLeft`, and no
        /// record, when the record does not fit.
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
            if (!self.level_now().keeps(level)) return output[0..0];
            var writer: codec.Writer = .init(output);
            try write_record(config, &writer, level, &self.head(), stamp, message, fields);
            const written = writer.written();
            assert(written[written.len - 1] == '\n');
            return written;
        }

        /// Writes a record at `level` into `writer`, whole or not at all, as `format` writes it into
        /// a slice (decision 91, **The module**). It encodes the record into the writer's free
        /// buffer, then moves the writer's end past it. When the record does not fit there, it
        /// flushes the writer once, which drains the whole records before it, and tries again. It
        /// returns `error.NoSpaceLeft` when the record does not fit after the flush, and
        /// `error.WriteFailed` when the flush fails. Then the writer holds no byte of the record.
        /// The record stays in the writer's buffer until the writer drains it.
        pub fn print(
            self: *const Self,
            comptime level: Level,
            writer: *std.Io.Writer,
            stamp: *const Stamp,
            comptime message: []const u8,
            fields: anytype,
        ) PrintError!void {
            return print_record(self, level, writer, stamp, message, fields);
        }

        /// The parts of each record that come from the logger.
        fn head(self: *const Self) record.Head {
            return .{
                .prefix = self.prefix[0..self.prefix_len],
                .context = self.context[0..self.context_line_len],
                .context_blocks = self.context[self.context_line_len..self.context_len],
                .value_len_max = self.value_len_max,
                .keyed_hash = self.key(),
                .features = &self.features,
                .utc_offset_minutes = self.utc_offset_minutes,
                .color_profile = self.color_profile,
            };
        }

        /// The level of the logger's cell, or its own level when it has no cell.
        fn level_now(self: *const Self) Level {
            const cell = self.level_cell orelse return self.level;
            return cell.get();
        }

        /// The key of each `.keyed_hash` field, or none for a logger that keeps no key.
        fn key(self: *const Self) *const mask.OptionalKeyedHash {
            return if (needs_key) &self.keyed_hash else &mask.no_keyed_hash;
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

test "a text logger writes the time in Config.time_layout, at the offset of Options" {
    const Text = Logger(.{ .format = .text, .level = .info, .time_layout = .date_clock });
    var root: Text = undefined;
    root.init(&.{ .prefix = "api", .utc_offset_minutes = -330 });
    var worker: Text = undefined;
    try worker.init_with(&root, .{ .worker = @as(u32, 3) });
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
    root.init(&.{ .prefix = "api", .color_profile = .ansi });
    var worker: Text = undefined;
    try worker.init_with(&root, .{ .worker = @as(u32, 3), .zone = "eu" });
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
    plain.init(&.{ .prefix = "api", .color_profile = .true_color });
    var child: Logfmt = undefined;
    try child.init_with(&plain, .{ .worker = @as(u32, 3) });
    try testing.expectEqualStrings("level=warn prefix=api msg=slow worker=3 status=200\n", try child.format(.warn, &buffer, &.{}, "slow", .{ .status = 200 }));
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

test "a text child writes the blocks of each context after the first line, in order" {
    const Text = Logger(.{ .format = .text, .level = .info });
    var root: Text = undefined;
    root.init(&.{ .prefix = "api" });
    var first: Text = undefined;
    try first.init_with(&root, .{ .hosts = &[_][]const u8{ "a", "b" }, .zone = "eu" });
    var second: Text = undefined;
    try second.init_with(&first, .{ .note = "x\ny", .worker = @as(u32, 3) });
    var buffer: [256]u8 = undefined;
    try testing.expectEqualStrings(
        "INFO  api: served zone=eu worker=3 status=200\n  hosts=\n  │ a\n  │ b\n  note=\n  │ x\n  │ y\n" ++
            "  methods=\n  │ GET\n",
        try second.format(.info, &buffer, &.{}, "served", .{ .status = 200, .methods = &[_][]const u8{"GET"} }),
    );
    // A context that does not fit leaves the child a copy of its parent, its blocks too.
    var full: Text = undefined;
    const long: [constants.context_len_max]u8 = @splat('a');
    try testing.expectError(error.NoSpaceLeft, full.init_with(&second, .{ .more = @as([]const u8, &long) }));
    try testing.expectEqual(second.context_line_len, full.context_line_len);
    try testing.expectEqualSlices(u8, second.context[0..second.context_len], full.context[0..full.context_len]);
    // The first line of this context fits, and its block does not.
    var lines: [constants.context_len_max]u8 = @splat('a');
    lines[1] = '\n';
    try testing.expectError(error.NoSpaceLeft, full.init_with(&second, .{ .tag = "y", .more = @as([]const u8, &lines) }));
    try testing.expectEqual(second.context_line_len, full.context_line_len);
    try testing.expectEqualSlices(u8, second.context[0..second.context_len], full.context[0..full.context_len]);
    // The other formats write each field of a context on its one line.
    const Plain = Logger(.{ .level = .info });
    var plain_root: Plain = undefined;
    plain_root.init(&.{});
    var plain: Plain = undefined;
    try plain.init_with(&plain_root, .{ .hosts = &[_][]const u8{ "a", "b" }, .note = "x\ny" });
    try testing.expectEqual(plain.context_len, plain.context_line_len);
    try testing.expectEqualStrings("level=info hosts=[a,b] note=\"x\\ny\"\n", try plain.format(.info, &buffer, &.{}, "", .{}));
}

test "a record with no room returns an error, and writes nothing past the output" {
    var logger: Logger(.{ .level = .debug }) = undefined;
    logger.init(&.{});
    var buffer: [16]u8 = @splat('#');
    try testing.expectError(error.NoSpaceLeft, logger.format(.info, buffer[0..8], &.{}, "served", .{}));
    try testing.expectEqualSlices(u8, "########", buffer[8..]);
}
