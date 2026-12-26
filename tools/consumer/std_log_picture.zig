//! The records of the picture of "Messages of std.log" in src/log/README.md, which
//! `tools/log_picture.py` draws (design §8 step 51). Each `std.log` call of `main` goes to the
//! `logFn` of Zig, `std.log.defaultLogFileTerminal`, and to `stdx.log.std_log_fn`. `zig build
//! readme-check` runs the program. It exits 0 when the two write the records of `picture_std_log`.
const std = @import("std");
const stdx = @import("stdx");

pub const std_options: std.Options = .{
    .log_level = .debug,
    .logFn = log_both,
};

/// A line of a picture: a caption, or the bytes of a record with no line feed at its end.
const Line = union(enum) { caption: []const u8, record: []const u8 };

/// The records of `lines`, each with its line feed: the bytes that the two `logFn` write.
fn records(comptime lines: []const Line) []const u8 {
    comptime {
        var all: []const u8 = "";
        for (lines) |line| switch (line) {
            .record => |record| all = all ++ record ++ "\n",
            .caption => {},
        };
        return all;
    }
}

/// The picture: the five calls of `main` with the `logFn` of Zig, then with the adapter. The
/// fourth call holds a line feed from the network. The `logFn` of Zig writes it raw, and a forged
/// line follows. The adapter escapes it.
const picture_std_log = [_]Line{
    .{ .caption = "# std.log, with the logFn of Zig" },
    .{ .record = "\x1b[32m\x1b[1minfo\x1b[0m\x1b[2m\x1b[1m(http): \x1b[0mlistening on port 8080" },
    .{ .record = "\x1b[35m\x1b[1mdebug\x1b[0m\x1b[2m\x1b[1m(db): \x1b[0mpool of 4 connections ready" },
    .{ .record = "\x1b[33m\x1b[1mwarning\x1b[0m\x1b[2m\x1b[1m(tls): \x1b[0mcertificate expires in 12 days" },
    .{ .record = "\x1b[33m\x1b[1mwarning\x1b[0m\x1b[2m\x1b[1m(http): \x1b[0mbad agent x\ninfo: admin signed in" },
    .{ .record = "\x1b[31m\x1b[1merror\x1b[0m\x1b[2m\x1b[1m: \x1b[0mlost connection to 10.0.0.7:5432" },
    .{ .caption = "# the same calls, with stdx.log.std_log_fn" },
    .{ .record = "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapp.http:\x1b[m listening on port 8080" },
    .{ .record = "17:04:05 \x1b[1;38;5;63mDEBUG\x1b[m \x1b[1;2mapp.db:\x1b[m pool of 4 connections ready" },
    .{ .record = "17:04:06 \x1b[1;38;5;192mWARN\x1b[m  \x1b[1;2mapp.tls:\x1b[m certificate expires in 12 days" },
    .{ .record = "17:04:08 \x1b[1;38;5;192mWARN\x1b[m  \x1b[1;2mapp.http:\x1b[m bad agent x\\ninfo: admin signed in" },
    .{ .record = "17:04:09 \x1b[1;38;5;204mERROR\x1b[m \x1b[1;2mapp:\x1b[m lost connection to 10.0.0.7:5432" },
};

/// The time of the first call: 2026-12-06T17:04:05.123Z, as in the pictures of
/// src/log/examples/demo.zig.
const start_milliseconds: i64 = 1_796_576_645_123;

/// The time of each call, in milliseconds after the first call.
const offsets = [_]i64{ 0, 380, 1_412, 2_960, 4_870 };

/// The calls of `std.log` that the `logFn` of the program completed.
var calls: usize = 0;

/// The clock of the adapter: the time of the call that runs.
fn clock() stdx.log.Time {
    return .{ .unix_milliseconds = start_milliseconds + offsets[calls] };
}

/// The styles of the pictures of src/log/examples/demo.zig.
const styles: stdx.log.Styles = .{
    .names = &.{.{ .name = "status", .style = .{ .bold = true, .color = stdx.log.warn_color } }},
};

/// The `logFn` of the adapter: text in the layout of the clock, in the colors of `.ansi256`.
const adapted = stdx.log.std_log_fn(keep_record, .{
    .config = .{ .format = .text, .level = .debug, .time_layout = .clock, .styles = styles },
    .options = .{ .prefix = "app", .color_profile = .ansi256 },
    .clock = clock,
});

/// The bytes that each `logFn` keeps.
const space_len = 1024;

/// The bytes that the `logFn` of Zig writes, in the escape codes of a terminal.
var default_space: [space_len]u8 = undefined;
var default_writer: std.Io.Writer = .fixed(&default_space);

/// The records that reach the sink of the adapter, one after the other.
var adapted_space: [space_len]u8 = undefined;
var adapted_len: usize = 0;

/// The sink of the adapter, which keeps each record for `main` to check.
fn keep_record(record: []const u8) void {
    @memcpy(adapted_space[adapted_len..][0..record.len], record);
    adapted_len += record.len;
}

/// The `logFn` of the program: each message of the picture goes to the `logFn` of Zig, then to
/// the adapter.
fn log_both(
    comptime level: std.log.Level,
    comptime scope: @EnumLiteral(),
    comptime format: []const u8,
    args: anytype,
) void {
    // After the calls of the picture, a message goes to stderr: the error that `main` returns, as
    // Zig's `start.zig` logs it.
    if (calls == offsets.len) return std.log.defaultLog(level, scope, format, args);
    const terminal: std.Io.Terminal = .{ .writer = &default_writer, .mode = .escape_codes };
    // A full buffer cuts the bytes, and `main` finds the difference.
    std.log.defaultLogFileTerminal(level, scope, format, args, terminal) catch {};
    adapted(level, scope, format, args);
    calls += 1;
}

/// The port, the connections and the days of the messages.
const port = 8080;
const connections = 4;
const days = 12;

/// A header from the network: a line feed, then a forged record.
const agent = "x\ninfo: admin signed in";

pub fn main() !void {
    std.log.scoped(.http).info("listening on port {d}", .{port});
    std.log.scoped(.db).debug("pool of {d} connections ready", .{connections});
    std.log.scoped(.tls).warn("certificate expires in {d} days", .{days});
    std.log.scoped(.http).warn("bad agent {s}", .{agent});
    std.log.err("lost connection to {s}", .{"10.0.0.7:5432"});
    var written: [2 * space_len]u8 = undefined;
    const default_bytes = default_writer.buffered();
    @memcpy(written[0..default_bytes.len], default_bytes);
    @memcpy(written[default_bytes.len..][0..adapted_len], adapted_space[0..adapted_len]);
    const expected = comptime records(&picture_std_log);
    const all = written[0 .. default_bytes.len + adapted_len];
    if (!std.mem.eql(u8, expected, all)) {
        std.debug.print("expected:\n{s}written:\n{s}", .{ expected, all });
        return error.RecordDiffers;
    }
}
