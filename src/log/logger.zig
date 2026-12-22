//! `Logger(config)`: a prefix, a level and the fields of `init_with`, which each record of the
//! logger repeats (decision 91, **The module**). It holds its `Destination`: a ring or a writer
//! (decision 91 as amended on 2026-12-08, design §8 step 54). `always`, `err`, `warn`, `info` and
//! `debug` copy a record's raw values into the ring, which `Ring.drain` formats (step 48), or
//! write the record into the free buffer of the writer (`logger_writer.zig`).

const std = @import("std");
const assert = std.debug.assert;
const builtin = @import("builtin");
const codec = @import("codec");
const capture = @import("capture.zig");
const Claims = @import("claims.zig").Claims;
const constants = @import("constants.zig");
const platform = @import("platform");
const logfmt = @import("logfmt.zig");
const mask = @import("mask.zig");
const record = @import("record.zig");
const record_json = @import("record_json.zig");
const record_text = @import("record_text.zig");
const queue = @import("ring.zig");
const style = @import("style.zig");
const time = @import("time.zig");
const value = @import("value.zig");
const logger_writer = @import("logger_writer.zig");

pub const Level = record.Level;
pub const Stamp = record.Stamp;
pub const Ring = queue.Ring;

/// The message of the record that the drain writes before a record that follows a drop, and the
/// name of its count of dropped records (decision 91, **Capture and drain**).
const dropped_message = "dropped";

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
        cell.* = .{ .level = .init(@backingInt(level)) };
    }

    /// Changes the cell's level, from any thread. A record can see the old level for a short time
    /// after the change.
    pub fn set(cell: *LevelCell, level: Level) void {
        cell.level.store(@backingInt(level), .monotonic);
    }

    /// The cell's level, with relaxed order: one plain load on x86_64 and arm64.
    pub fn get(cell: *const LevelCell) Level {
        return @fromBackingInt(@intCast(cell.level.load(.monotonic)));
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
    level: Level = if (builtin.mode == .debug) .debug else .info,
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
    /// The paths of decision 91's claims L1, L3 and L4, each on by default. Each set of claims
    /// writes the same bytes: `bench-log` turns a claim off to time it (decision 91 as amended on
    /// 2026-12-07).
    claims: Claims = .{},
};

/// Where the records of a logger go (decision 91 as amended on 2026-12-08). A logger with either
/// belongs to one thread: a ring has one producer, and a writer has no lock.
pub const Destination = union(enum) {
    /// The ring that each call captures its record into. `Ring.drain` formats the records on
    /// another thread.
    ring: *Ring,
    /// The writer that each call writes its record into, whole. Its buffer holds
    /// `constants.record_len_max` bytes or more.
    writer: *std.Io.Writer,
};

/// When a logger with a writer flushes it (decision 91 as amended on 2026-12-08).
pub const Flush = enum {
    /// Only to make room for a record. The program flushes the writer at its end.
    when_full,
    /// After each record, as `std.log` does.
    each_record,
};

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
    /// When a logger with a writer flushes it. A logger with a ring reads nothing here.
    flush: Flush = .when_full,
};

/// Writes one record in the format of `config`.
pub fn write_record(
    comptime config: Config,
    writer: *codec.Writer,
    comptime level: Level,
    head: *const record.Head,
    stamp: *const Stamp,
    comptime message: []const u8,
    fields: anytype,
) error{NoSpaceLeft}!void {
    const masks = config.masks;
    const claims = config.claims;
    switch (config.format) {
        .logfmt => try record.write(writer, claims, level, masks, head, stamp, message, fields),
        .json => try record_json.write(writer, claims, level, masks, .text, head, stamp, message, fields),
        .json_sequence => try record_json.write(writer, claims, level, masks, .sequence, head, stamp, message, fields),
        .text => try record_text.write(writer, claims, level, masks, config.time_layout, config.styles, head, stamp, message, fields),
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
    const claims = config.claims;
    const key = head.keyed_hash;
    const len_max = head.value_len_max;
    if (config.format != .text and part == .blocks) return;
    switch (config.format) {
        .logfmt => try record.write_fields(writer, claims, masks, key, fields, len_max, .after),
        .json, .json_sequence => try record_json.write_fields(writer, claims, masks, key, head.features, fields, len_max, .after),
        .text => try record_text.write_fields(writer, claims, masks, config.styles, head.color_profile, key, fields, len_max, .after, part),
    }
}

/// The body of the level calls of `Logger`, for a logger of each `Config`: the record goes into
/// the logger's ring, or into its writer.
fn log_call(logger: anytype, comptime level: Level, stamp: *const Stamp, comptime message: []const u8, fields: anytype) void {
    const L = @TypeOf(logger.*);
    const config = L.logger_config;
    // A call that the build removes still checks its message and its fields.
    comptime value.check_fields(@TypeOf(fields));
    _ = comptime logfmt.message_text(message);
    if (comptime !config.level.keeps(level)) return;
    if (!logger.enabled(level)) return;
    if (logger.ring) |ring| {
        const Captured = capture.Captured(@TypeOf(fields), config.masks);
        const writers = &Drained(L, level, message, Captured).writers;
        capture.write(ring, writers, logger, stamp, config.masks, logger.value_len_max, fields);
        return;
    }
    // Only a logger of the adapter to `std.log` holds neither, and it makes no level call.
    assert(logger.writer != null);
    // Inline, the writer path makes each level call larger, and LLVM then inlines fewer of them:
    // a capture took up to 12 more instructions (design §8 step 54).
    @call(.never_inline, logger_writer.write, .{ logger, level, logger.writer.?, stamp, message, fields });
}

/// The writers of the records of one call of a logger of the type `L`, whose captured fields are
/// of the type `Captured`. The drain calls them on its own thread.
fn Drained(comptime L: type, comptime level: Level, comptime message: []const u8, comptime Captured: type) type {
    return struct {
        const writers: queue.Writers = .{ .record = write_drained, .dropped = Dropped(L).write };

        fn write_drained(writer: *codec.Writer, header: *const queue.Header) error{NoSpaceLeft}!void {
            const logger: *const L = @ptrCast(@alignCast(header.logger));
            const fields = queue.body(Captured, header);
            try write_record(L.logger_config, writer, level, &logger.head(), &header.stamp, message, fields.*);
        }
    };
}

/// The writer of the record of dropped records of a logger of the type `L`.
pub fn Dropped(comptime L: type) type {
    return struct {
        /// The config of the record, which no mask hides.
        const unmasked: Config = unmasked: {
            var copy = L.logger_config;
            copy.masks = &.{};
            break :unmasked copy;
        };

        /// Writes the record of `count` records that dropped before the record of `header`: at
        /// `warn`, at that record's time, through that record's logger.
        pub fn write(writer: *codec.Writer, header: *const queue.Header, count: u64) error{NoSpaceLeft}!void {
            const logger: *const L = @ptrCast(@alignCast(header.logger));
            try write_count(writer, logger, header.stamp.time, count);
        }

        /// Writes the record of `count` records of `logger` that dropped before a record at
        /// `record_time`: at `warn`, at that time.
        pub fn write_count(writer: *codec.Writer, logger: *const L, record_time: ?time.Time, count: u64) error{NoSpaceLeft}!void {
            assert(count > 0);
            const stamp: Stamp = .{ .time = record_time };
            try write_record(unmasked, writer, .warn, &logger.head(), &stamp, dropped_message, .{ .records = count });
        }
    };
}

/// The parts of each record of `logger`, a `*const Logger(config)`. The adapter to `std.log`
/// writes them (std_log.zig), and `log.zig` exports no such call.
pub fn head_of(logger: anytype) record.Head {
    return logger.head();
}

/// Builds `logger`, a `*Logger(config)`, from `options` with no destination: a logger of the
/// adapter to `std.log`, which writes each record itself. `log.zig` exports no such call.
pub fn init_with_no_destination(logger: anytype, options: *const Options) void {
    logger.init_options(options);
}

/// Writes a record of `logger`, a `*const Logger(config)`, at `level` into `output`, and returns
/// it, or fails with `error.NoSpaceLeft` and writes no record. The writer path calls it
/// (`logger_writer.zig`), after the checks of each level call. `log.zig` exports no such call.
pub fn encode_record(
    logger: anytype,
    comptime level: Level,
    output: []u8,
    stamp: *const Stamp,
    comptime message: []const u8,
    fields: anytype,
) error{NoSpaceLeft}![]const u8 {
    return logger.encode(level, output, stamp, message, fields);
}

/// The level of `cell`, or `level` when there is no cell.
fn level_now(level: Level, cell: ?*const LevelCell) Level {
    return if (cell) |each| each.get() else level;
}

/// A logger whose format, least severe level and masks `config` fixes.
pub fn Logger(comptime config: Config) type {
    comptime mask.check(config.masks);
    comptime style.check(config.styles);
    return struct {
        const Self = @This();

        /// Whether the logger keeps a key: a logger with no `.keyed_hash` mask keeps none.
        const needs_key = mask.needs_key(config.masks);

        /// The `Config` of the logger, which the drain's writers read.
        const logger_config = config;

        level: Level,
        /// The copy of `Options.level_cell`, which each child of the logger copies too.
        level_cell: ?*const LevelCell,
        /// Where the records of the logger go: one of `ring` and `writer`. Only the loggers of the
        /// adapter to `std.log` hold neither: the adapter writes their records itself. A capture
        /// reads `ring` alone, as before the writer path (design §8 step 54).
        ring: ?*Ring,
        writer: ?*std.Io.Writer,
        /// The copy of `Options.flush`.
        flush: Flush,
        /// The records that a logger with a writer dropped since the last record that went out.
        /// The next record that goes out follows a record of the count.
        dropped_records: u64,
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

        /// Copies `options` into the logger, which keeps no pointer to them. The records of the
        /// logger go to `destination`, and the logger belongs to one thread. A writer's buffer
        /// holds `record_len_max` bytes or more, so a flush makes room for each record.
        pub fn init(self: *Self, destination: Destination, options: *const Options) void {
            self.init_options(options);
            self.set_destination(destination);
        }

        /// Copies `options` into a logger with no destination, for the adapter to `std.log`.
        fn init_options(self: *Self, options: *const Options) void {
            assert(options.prefix.len <= constants.prefix_len_max);
            assert(options.value_len_max >= constants.value_len_min);
            assert(options.value_len_max <= constants.record_len_max);
            assert(@abs(options.utc_offset_minutes) <= constants.utc_offset_minutes_max);
            self.level = options.level;
            self.level_cell = options.level_cell;
            self.ring = null;
            self.writer = null;
            self.flush = options.flush;
            self.dropped_records = 0;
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

        /// Copies `parent` into `child`, whose records go to `destination`, then encodes
        /// `fields` once at the end of the child's context, each masked field as its mask's text.
        /// In `.text`, the fields of the first line go after those of the parent's first line,
        /// and the blocks after the parent's blocks. It fails with `error.NoSpaceLeft` when the
        /// fields do not fit in `context_len_max` bytes, and the child then holds the parent's
        /// context. The child starts with no dropped record.
        pub fn init_with(child: *Self, parent: *const Self, destination: Destination, fields: anytype) error{NoSpaceLeft}!void {
            assert(child != parent);
            assert(parent.context_line_len <= parent.context_len);
            assert(parent.context_len <= constants.context_len_max);
            child.* = parent.*;
            child.set_destination(destination);
            child.add_context(fields) catch |failure| {
                child.* = parent.*;
                child.set_destination(destination);
                return failure;
            };
            assert(child.context_line_len <= child.context_len);
            assert(child.context_len <= constants.context_len_max);
        }

        /// Sets the one of `ring` and `writer` that `destination` names, and clears the other and
        /// the count of dropped records. A writer's buffer holds `record_len_max` bytes or more.
        fn set_destination(self: *Self, destination: Destination) void {
            self.dropped_records = 0;
            switch (destination) {
                .ring => |ring| {
                    self.ring = ring;
                    self.writer = null;
                },
                .writer => |writer| {
                    assert(writer.buffer.len >= constants.record_len_max);
                    self.ring = null;
                    self.writer = writer;
                },
            }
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

        /// Writes a record at `level` into `output`, and returns it, or fails with
        /// `error.NoSpaceLeft` and writes no record.
        fn encode(
            self: *const Self,
            comptime level: Level,
            output: []u8,
            stamp: *const Stamp,
            comptime message: []const u8,
            fields: anytype,
        ) error{NoSpaceLeft}![]const u8 {
            var writer: codec.Writer = .init(output);
            try write_record(config, &writer, level, &self.head(), stamp, message, fields);
            const written = writer.written();
            assert(written[written.len - 1] == '\n');
            return written;
        }

        /// Whether a call at `level` passes its level checks now: `Config.level` keeps `level`,
        /// and so does the logger's level, or the level of its cell. Check it before you compute
        /// a value that only the record reads. A call that passes can still drop its record.
        pub fn enabled(self: *const Self, comptime level: Level) bool {
            if (comptime !config.level.keeps(level)) return false;
            return level_now(self.level, self.level_cell).keeps(level);
        }

        /// Writes a record at `always` to the logger's destination (decision 91 as amended on
        /// 2026-12-08). A level that is off writes nothing. A record at `always` passes each
        /// level, and holds no level pair.
        /// - A ring takes the record's raw values, and `Ring.drain` formats them later (decision
        ///   91, **Capture and drain**). Keep the logger alive and unchanged until the drain
        ///   takes its last record.
        /// - A writer takes the record whole into its buffer, after one flush when the buffer has
        ///   no room. With `.each_record`, the call then flushes the writer.
        ///
        /// A record that does not go out drops, and the ring or the logger counts it. The next
        /// record that goes out follows a record of the count.
        pub fn always(self: *Self, stamp: *const Stamp, comptime message: []const u8, fields: anytype) void {
            log_call(self, .always, stamp, message, fields);
        }

        /// Writes a record at `err`, as `always` does.
        pub fn err(self: *Self, stamp: *const Stamp, comptime message: []const u8, fields: anytype) void {
            log_call(self, .err, stamp, message, fields);
        }

        /// Writes a record at `warn`, as `always` does.
        pub fn warn(self: *Self, stamp: *const Stamp, comptime message: []const u8, fields: anytype) void {
            log_call(self, .warn, stamp, message, fields);
        }

        /// Writes a record at `info`, as `always` does.
        pub fn info(self: *Self, stamp: *const Stamp, comptime message: []const u8, fields: anytype) void {
            log_call(self, .info, stamp, message, fields);
        }

        /// Writes a record at `debug`, as `always` does.
        pub fn debug(self: *Self, stamp: *const Stamp, comptime message: []const u8, fields: anytype) void {
            log_call(self, .debug, stamp, message, fields);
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

        /// The key of each `.keyed_hash` field, or none for a logger that keeps no key.
        fn key(self: *const Self) *const mask.OptionalKeyedHash {
            return if (needs_key) &self.keyed_hash else &mask.no_keyed_hash;
        }
    };
}
