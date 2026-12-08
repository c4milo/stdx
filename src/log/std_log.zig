//! The adapter to `std.log` (decision 91, **The adapter to `std.log`**). `std_log_fn(sink,
//! adapter)` returns a function with the signature of `std.options.logFn`. A program sets it in
//! its root's `std_options`. Then the messages of each library that it links reach `sink` as
//! records (design §8 step 49).
//!
//! - The level of `std.log` gives the level of the record. No level of `std.log` gives `always`.
//! - The scope joins the prefix with a dot, as `app.http`, and with no prefix it is the prefix
//!   (decision 91 as amended on 2026-12-07). The scope `.default`, which `std.log.info` and the
//!   other calls with no scope take, adds nothing, as in `std.log.defaultLog`. Each scope has a
//!   logger of its own, which the program builds.
//! - The message is the text that `std.fmt` makes from the format and its arguments. It goes out
//!   as a string value: escaped, and cut at `Options.value_len_max`.
//! - Without a ring, the function writes the record into an array of `record_len_max` bytes on
//!   its stack, then calls `sink`. When the record does not fit, the function halves
//!   `value_len_max` and writes the record again. So the message goes out cut, with the cut mark
//!   at its end, since `logFn` returns no error.
//! - With a ring, the function formats the message on the thread of the call, and captures its
//!   text into the ring. `sink` gets no call: the program's drain writes the record.

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const capture = @import("capture.zig");
const constants = @import("constants.zig");
const logger = @import("logger.zig");
const queue = @import("ring.zig");
const record = @import("record.zig");
const time = @import("time.zig");

/// What the adapter fixes when the program builds. Each field has a default.
pub const Adapter = struct {
    /// The format, the least severe level, the masks and the styles of each record.
    config: logger.Config = .{},
    /// The level, the prefix, `value_len_max` and the other parts that each record repeats, as
    /// `Logger.init` copies them.
    options: logger.Options = .{},
    /// A function of the program's that returns the time of the call. With none, a record holds
    /// no time.
    clock: ?*const fn () time.Time = null,
    /// A function of the program's that returns the ring of the thread that calls it, or null for
    /// a thread with no ring. The program owns the storage of each ring (invariant 4).
    ring: ?*const fn () ?*queue.Ring = null,
};

/// The signature of `std.options.logFn`.
pub const LogFn = fn (comptime std.log.Level, comptime @EnumLiteral(), comptime []const u8, anytype) void;

/// The tries of a record that does not fit: one at each `value_len_max` from `record_len_max`
/// down to `value_len_min`, each half of the one before.
const cut_tries_max = std.math.log2_int(usize, constants.record_len_max) + 1;

comptime {
    assert(constants.record_len_max >> (cut_tries_max - 1) == constants.value_len_min);
}

/// Returns a function with the signature of `std.options.logFn`. Each message that its level keeps
/// goes to `sink` as one record, or into the ring that `adapter.ring` returns. `sink` writes the
/// record, and it may lock.
pub fn std_log_fn(comptime sink: fn ([]const u8) void, comptime adapter: Adapter) LogFn {
    return struct {
        fn log(comptime level: std.log.Level, comptime scope: @EnumLiteral(), comptime format: []const u8, args: anytype) void {
            const ring = if (adapter.ring) |ring_of| ring_of() else null;
            var output: [constants.record_len_max]u8 = undefined;
            const written = Adapted(adapter).write(level, scope, ring, &output, format, args);
            if (written.len > 0) sink(written);
        }
    }.log;
}

/// The bytes between the adapter's prefix and the scope in the prefix of a record.
const scope_separator = ".";

/// The prefix of the records of the messages in `scope`: `prefix`, then the scope after a dot.
/// With no `prefix`, it is the scope. The scope `.default` adds nothing. A prefix over
/// `prefix_len_max` bytes is a compile error.
pub fn prefix_of(comptime prefix: []const u8, comptime scope: @EnumLiteral()) []const u8 {
    comptime {
        const joined = if (scope == .default)
            prefix
        else if (prefix.len == 0)
            @tagName(scope)
        else
            prefix ++ scope_separator ++ @tagName(scope);
        if (joined.len > constants.prefix_len_max) {
            @compileError("the prefix of the scope ." ++ @tagName(scope) ++ " is over prefix_len_max: " ++ joined);
        }
        return joined;
    }
}

/// The logger of the records of `adapter`'s messages in `scope`, which the program builds, with
/// the prefix of `prefix_of`. A record in a ring points at it, so it lives as long as the program.
fn Scoped(comptime adapter: Adapter, comptime scope: @EnumLiteral()) type {
    const ScopedLogger = logger.Logger(adapter.config);
    return struct {
        const static_logger: ScopedLogger = built: {
            var options = adapter.options;
            options.prefix = prefix_of(adapter.options.prefix, scope);
            var built: ScopedLogger = undefined;
            logger.init_with_no_destination(&built, &options);
            break :built built;
        };
    };
}

/// The level of a record of a message of `std.log` at `level`.
fn level_of(comptime level: std.log.Level) record.Level {
    return switch (level) {
        .err => .err,
        .warn => .warn,
        .info => .info,
        .debug => .debug,
    };
}

/// The text that `std.fmt` makes from `format` and `args`, in `buffer`: all of it, or the bytes
/// that fit when the text is longer.
fn format_message(buffer: []u8, comptime format: []const u8, args: anytype) []const u8 {
    var writer: std.Io.Writer = .fixed(buffer);
    // A fixed writer that is full fails, and keeps the bytes that fit. The record cuts them.
    writer.print(format, args) catch {};
    return writer.buffered();
}

/// The fields of a record that a ring holds: the text of its message.
const MessageFields = struct { message: []const u8 };

/// The records of the messages of `std.log` through the loggers of `adapter`, one for each scope.
pub fn Adapted(comptime adapter: Adapter) type {
    return struct {
        /// The bytes of a message that a record keeps, and one more, which shows the cut.
        const message_len_max = adapter.options.value_len_max + 1;

        /// Writes the record of a message of `std.log` into `output`, and returns it. With `ring`,
        /// it captures the record into the ring, and returns an empty slice. It returns an empty
        /// slice when the level of the logger or of the build is less severe than `level`.
        pub fn write(
            comptime level: std.log.Level,
            comptime scope: @EnumLiteral(),
            ring: ?*queue.Ring,
            output: *[constants.record_len_max]u8,
            comptime format: []const u8,
            args: anytype,
        ) []const u8 {
            const record_level = comptime level_of(level);
            const static_logger = &Scoped(adapter, scope).static_logger;
            if (!logger.keeps(static_logger, record_level)) return output[0..0];
            const stamp: record.Stamp = .{ .time = if (adapter.clock) |clock| clock() else null };
            var message_buffer: [message_len_max]u8 = undefined;
            const message = format_message(&message_buffer, format, args);
            if (ring) |target| {
                const writers = &Drained(adapter.config, record_level).writers;
                const fields: MessageFields = .{ .message = message };
                capture.write(target, writers, static_logger, &stamp, &.{}, static_logger.value_len_max, fields);
                return output[0..0];
            }
            var writer: codec.Writer = .init(output);
            // An empty buffer of `record_len_max` bytes holds the record at `value_len_min`.
            write_cut(adapter.config, static_logger, &writer, record_level, &stamp, message) catch unreachable;
            return writer.written();
        }
    };
}

/// Writes the record of `message` through `adapted`, a `*const Logger(config)`. When the record
/// does not fit, it halves `value_len_max` and writes it again. A record after others in `writer`
/// gets no cut: it fails, and waits for the empty buffer that the drain's next call gives it.
fn write_cut(
    comptime config: logger.Config,
    adapted: anytype,
    writer: *codec.Writer,
    comptime level: record.Level,
    stamp: *const record.Stamp,
    message: []const u8,
) error{NoSpaceLeft}!void {
    const start = writer.position;
    var head = logger.head_of(adapted);
    head.runtime_message = message;
    for (0..cut_tries_max) |_| {
        if (logger.write_record(config, writer, level, &head, stamp, "", .{})) |_| {
            return;
        } else |_| {
            writer.position = start;
        }
        if (start > 0 or head.value_len_max == constants.value_len_min) return error.NoSpaceLeft;
        // Each try keeps half of the bytes of the try before.
        head.value_len_max = @max(constants.value_len_min, head.value_len_max >> 1);
    }
    unreachable;
}

/// The writers of the records of messages at `level` of the adapter of `config`, which the drain
/// calls on its own thread. The logger of the record's scope gives its prefix.
fn Drained(comptime config: logger.Config, comptime level: record.Level) type {
    const AdapterLogger = logger.Logger(config);
    return struct {
        const writers: queue.Writers = .{ .record = write_drained, .dropped = logger.Dropped(AdapterLogger).write };

        fn write_drained(writer: *codec.Writer, header: *const queue.Header) error{NoSpaceLeft}!void {
            const adapted: *const AdapterLogger = @ptrCast(@alignCast(header.logger));
            const captured = queue.body(capture.Captured(MessageFields, &.{}), header);
            try write_cut(config, adapted, writer, level, &header.stamp, captured.message);
        }
    };
}
