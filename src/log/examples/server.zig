//! The examples of `src/log/README.md`: the records of a small server. Each `test` gives an example
//! its input and requires the record that the README shows. `zig build readme-check` builds this
//! file over the module `stdx`, as a dependent's program builds, and runs its tests. No module
//! imports it. Each Zig block of the README is an excerpt of this file (`tools/readme_examples.zig`,
//! decision 88 as amended).
const std = @import("std");
const stdx = @import("stdx");
const testing = std.testing;

/// The program's logger: records in logfmt, at `info` and the levels more severe.
const Logger = stdx.log.Logger(.{ .format = .logfmt, .level = .info });

/// The methods of a request.
const Method = enum { get, post };

/// Writes the record of a server that starts on `port` into `output`, and returns it.
fn started_record(port: u16, output: []u8) ![]const u8 {
    var logger: Logger = undefined;
    logger.init(&.{});
    return logger.format(.info, output, &.{}, "server started", .{ .port = port });
}

/// Writes the record of a server that starts on `port` into the buffer of `sink`, whole or not at
/// all.
fn log_started(sink: *std.Io.Writer, port: u16) !void {
    var logger: Logger = undefined;
    logger.init(&.{});
    try logger.print(.info, sink, &.{}, "server started", .{ .port = port });
}

/// Writes the record of a request that the worker `worker_index` served at `time` into `output`,
/// and returns it. Each record of `worker` repeats the prefix of `root` and the field `worker`.
fn served_record(root: *const Logger, worker_index: u32, time: stdx.log.Time, status: u16, path: []const u8, output: []u8) ![]const u8 {
    var worker: Logger = undefined;
    try worker.init_with(root, .{ .worker = worker_index });
    return worker.format(.info, output, &.{ .time = time }, "served", .{ .status = status, .path = path });
}

/// Writes the record of a request with no route at `time` into `output`, with the place of the call.
fn no_route_record(root: *const Logger, time: stdx.log.Time, output: []u8) ![]const u8 {
    return root.format(.err, output, &.{ .time = time, .caller = @src() }, "no route", .{ .path = "/x" });
}

/// The logger of a collector that reads JSON: each record is one JSON object and a line feed.
const JsonLogger = stdx.log.Logger(.{ .format = .json, .level = .info });

/// Writes the record of a request in JSON into `output`, and returns it. `features` are those that
/// the program detected once when it started.
fn json_served_record(features: stdx.platform.CpuFeatures, status: u16, path: []const u8, output: []u8) ![]const u8 {
    var logger: JsonLogger = undefined;
    logger.init(&.{ .prefix = "api", .features = features });
    return logger.format(.info, output, &.{}, "served", .{ .status = status, .path = path, .cached = false });
}

/// The logger of a terminal: each record is a line for people, with the date and the clock.
const TextLogger = stdx.log.Logger(.{ .format = .text, .level = .info, .time_layout = .date_clock });

/// Writes the record of a request at `time` as text into `output`, and returns it. The time goes
/// out as the local time of `utc_offset_minutes`.
fn text_served_record(time: stdx.log.Time, utc_offset_minutes: i16, status: u16, path: []const u8, output: []u8) ![]const u8 {
    var logger: TextLogger = undefined;
    logger.init(&.{ .prefix = "api", .utc_offset_minutes = utc_offset_minutes });
    return logger.format(.info, output, &.{ .time = time }, "served", .{ .status = status, .path = path });
}

/// The logger of a terminal that shows colors. The name `status` is bold, in the color of `WARN`.
const ColorLogger = stdx.log.Logger(.{ .format = .text, .level = .info, .time_layout = .clock, .styles = .{
    .names = &.{.{ .name = "status", .style = .{ .bold = true, .color = stdx.log.warn_color } }},
} });

/// Writes the record of a request at `time` as text in `profile`, which the program's own check of
/// its terminal picks, into `output`, and returns it.
fn color_served_record(profile: stdx.log.ColorProfile, time: stdx.log.Time, status: u16, output: []u8) ![]const u8 {
    var logger: ColorLogger = undefined;
    logger.init(&.{ .prefix = "api", .color_profile = profile });
    return logger.format(.info, output, &.{ .time = time }, "served", .{ .status = status });
}

/// The logger of payments: each record hashes the field `email` and redacts the field `card`.
const PaymentLogger = stdx.log.Logger(.{ .level = .info, .masks = &.{
    .{ .name = "email", .mask = .keyed_hash },
    .{ .name = "card", .mask = .redact },
} });

/// Starts `logger` with the program's key and the `hash` value of its `stdx.crypto` context. The
/// program keeps the key apart from its logs.
fn init_payments(logger: *PaymentLogger, crypto: *const stdx.crypto.Context, key: *const [stdx.log.constants.keyed_hash_key_len]u8) void {
    logger.init(&.{ .keyed_hash = .{ .key = key.*, .hash = crypto.hash } });
}

/// A fixed source for the context of the tests, which writes zeros. HMAC draws nothing from it. A
/// program passes its secure source, as src/crypto/README.md shows.
fn zeros(_: *anyopaque, bytes: []u8) void {
    @memset(bytes, 0);
}

test "a server writes its first record to a sink" {
    var room: [256]u8 = undefined;
    var sink: std.Io.Writer = .fixed(&room);
    try log_started(&sink, 8080);
    try testing.expectEqualStrings("level=info msg=\"server started\" port=8080\n", sink.buffered());
}

test "a record holds a field of each kind" {
    var logger: Logger = undefined;
    logger.init(&.{});
    var room: [256]u8 = undefined;
    const user: ?[]const u8 = null;
    const record = try logger.format(.warn, &room, &.{}, "slow request", .{
        .method = Method.get,
        .path = "/a b",
        .status = @as(u16, 504),
        .retried = true,
        .user = user,
        .err = error.Timeout,
        .trace = stdx.log.Hex{ .bytes = "\x0a\xf3" },
        .seconds = stdx.encoding.json.Decimal{ .integer = 2, .fraction = 50, .fraction_digits = 3 },
        .note = "",
    });
    try testing.expectEqualStrings(
        "level=warn msg=\"slow request\" method=get path=\"/a b\" status=504 retried=true user=null " ++
            "err=Timeout trace=0af3 seconds=2.050 note=\n",
        record,
    );
}

test "a level that is off gives an empty slice" {
    var room: [256]u8 = undefined;
    var quiet: Logger = undefined;
    quiet.init(&.{ .level = .warn });
    const kept = try quiet.format(.warn, &room, &.{}, "disk almost full", .{ .free_percent = 4 });
    try testing.expectEqualStrings("level=warn msg=\"disk almost full\" free_percent=4\n", kept);
    const dropped = try quiet.format(.info, &room, &.{}, "cache warm", .{});
    try testing.expectEqual(0, dropped.len);
    // `Config.level` is `info`, so this call compiles to nothing.
    const debug_record = try quiet.format(.debug, &room, &.{}, "not kept", .{});
    try testing.expectEqual(0, debug_record.len);
}

test "one set changes the level of a logger and of each of its children" {
    var cell: stdx.log.LevelCell = undefined;
    cell.init(.warn);
    var root: Logger = undefined;
    root.init(&.{ .prefix = "api", .level_cell = &cell });
    var worker: Logger = undefined;
    try worker.init_with(&root, .{ .worker = 3 });
    var room: [256]u8 = undefined;
    const before = try worker.format(.info, &room, &.{}, "cache warm", .{});
    try testing.expectEqual(0, before.len);
    // From any thread, while the server runs:
    cell.set(.info);
    const after = try worker.format(.info, &room, &.{}, "cache warm", .{});
    try testing.expectEqualStrings("level=info prefix=api msg=\"cache warm\" worker=3\n", after);
    // `Config.level` is `info`, so no `set` turns this call on.
    cell.set(.debug);
    try testing.expectEqual(0, (try worker.format(.debug, &room, &.{}, "not kept", .{})).len);
}

test "a record at always passes each level, and holds no level pair" {
    var errors_only: Logger = undefined;
    errors_only.init(&.{ .level = .err });
    var room: [256]u8 = undefined;
    const build = try errors_only.format(.always, &room, &.{}, "build", .{ .version = "0.7.0", .commit = "9328af8" });
    try testing.expectEqualStrings("msg=build version=0.7.0 commit=9328af8\n", build);
}

test "a child logger repeats the prefix and the fields of its parent" {
    const now: stdx.log.Time = .{ .unix_milliseconds = 1_796_576_645_123 };
    var root: Logger = undefined;
    root.init(&.{ .prefix = "api" });
    var room: [256]u8 = undefined;
    try testing.expectEqualStrings(
        "time=2026-12-06T17:04:05.123Z level=info prefix=api msg=served worker=3 status=200 path=\"/a b\"\n",
        try served_record(&root, 3, now, 200, "/a b", &room),
    );
}

test "a record holds the time and the place of its call" {
    const now: stdx.log.Time = .{ .unix_milliseconds = 1_796_576_645_123 };
    var root: Logger = undefined;
    root.init(&.{ .prefix = "api" });
    var room: [256]u8 = undefined;
    try testing.expectEqualStrings(
        "time=2026-12-06T17:04:05.123Z level=error caller=server.zig:41 prefix=api msg=\"no route\" path=/x\n",
        try no_route_record(&root, now, &room),
    );
}

test "no value from the network changes the shape of a record" {
    var root: Logger = undefined;
    root.init(&.{ .prefix = "api" });
    var room: [256]u8 = undefined;
    const agent = "x\nlevel=error msg=forged \x1b[2J";
    const record = try root.format(.info, &room, &.{}, "user agent", .{ .agent = agent });
    try testing.expectEqualStrings(
        "level=info prefix=api msg=\"user agent\" agent=\"x\\nlevel=error msg=forged \\u001b[2J\"\n",
        record,
    );
}

test "a masked field writes a token or the mark in place of its value" {
    var state: u8 = 0;
    const crypto = stdx.crypto.init(stdx.platform.CpuFeatures.detect(), .{ .ptr = &state, .fillFn = zeros });
    const key: [stdx.log.constants.keyed_hash_key_len]u8 = @splat(7);
    var payments: PaymentLogger = undefined;
    init_payments(&payments, &crypto, &key);
    var room: [256]u8 = undefined;
    const record = try payments.format(.info, &room, &.{}, "paid", .{
        .email = "alice@example.com",
        .card = "4111 1111 1111 1111",
        .cents = 1250,
    });
    try testing.expectEqualStrings(
        "level=info msg=paid email=09870f7a555563284d0f3306c0cb1294 card=[redacted] cents=1250\n",
        record,
    );
}

test "a JSON logger writes each record as one JSON object" {
    var room: [256]u8 = undefined;
    try testing.expectEqualStrings(
        "{\"level\":\"info\",\"prefix\":\"api\",\"msg\":\"served\",\"status\":200,\"path\":\"/a b\",\"cached\":false}\n",
        try json_served_record(stdx.platform.CpuFeatures.detect(), 200, "/a b", &room),
    );
}

test "a text logger writes each record as a line for people, in local time" {
    const now: stdx.log.Time = .{ .unix_milliseconds = 1_796_576_645_123 };
    var room: [256]u8 = undefined;
    try testing.expectEqualStrings(
        "2026/12/06 18:04:05 INFO  api: served status=200 path=\"/a b\"\n",
        try text_served_record(now, 60, 200, "/a b", &room),
    );
}

test "a text logger writes its styles in the color profile of the terminal" {
    const now: stdx.log.Time = .{ .unix_milliseconds = 1_796_576_645_123 };
    var room: [256]u8 = undefined;
    try testing.expectEqualStrings(
        "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m served \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m200\n",
        try color_served_record(.ansi256, now, 200, &room),
    );
    try testing.expectEqualStrings("17:04:05 INFO  api: served status=200\n", try color_served_record(.none, now, 200, &room));
}

/// The lines of the README's animated picture, which `tools/log_picture.py` draws: a server
/// starts, takes a request, serves it, finds one slow and finds no route, in the 256 colors.
const picture_lines = [_][]const u8{
    "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m server started \x1b[2mport\x1b[m\x1b[2m=\x1b[m8080",
    "17:04:06 \x1b[1;38;5;63mDEBUG\x1b[m \x1b[1;2mapi:\x1b[m request \x1b[2mworker\x1b[m\x1b[2m=\x1b[m3 \x1b[2mmethod\x1b[m\x1b[2m=\x1b[mget \x1b[2mpath\x1b[m\x1b[2m=\x1b[m\"/a b\"",
    "17:04:06 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m served \x1b[2mworker\x1b[m\x1b[2m=\x1b[m3 \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m200 \x1b[2mms\x1b[m\x1b[2m=\x1b[m6",
    "17:04:08 \x1b[1;38;5;192mWARN\x1b[m  \x1b[1;2mapi:\x1b[m slow request \x1b[2mworker\x1b[m\x1b[2m=\x1b[m3 \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m200 \x1b[2mms\x1b[m\x1b[2m=\x1b[m1204",
    "17:04:08 \x1b[1;38;5;204mERROR\x1b[m \x1b[2m<server.zig:271>\x1b[m \x1b[1;2mapi:\x1b[m no route \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m404 \x1b[2mpath\x1b[m\x1b[2m=\x1b[m/x",
};

test "the records of the README's animated picture" {
    const Terminal = stdx.log.Logger(.{ .format = .text, .level = .debug, .time_layout = .clock, .styles = .{
        .names = &.{.{ .name = "status", .style = .{ .bold = true, .color = stdx.log.warn_color } }},
    } });
    const start: i64 = 1_796_576_645_123;
    var root: Terminal = undefined;
    root.init(&.{ .prefix = "api", .color_profile = .ansi256 });
    var worker: Terminal = undefined;
    try worker.init_with(&root, .{ .worker = @as(u32, 3) });
    var room: [1024]u8 = undefined;
    var sink: std.Io.Writer = .fixed(&room);
    try root.print(.info, &sink, &.{ .time = .{ .unix_milliseconds = start } }, "server started", .{ .port = 8080 });
    try worker.print(.debug, &sink, &.{ .time = .{ .unix_milliseconds = start + 1_412 } }, "request", .{ .method = Method.get, .path = "/a b" });
    try worker.print(.info, &sink, &.{ .time = .{ .unix_milliseconds = start + 1_418 } }, "served", .{ .status = 200, .ms = 6 });
    try worker.print(.warn, &sink, &.{ .time = .{ .unix_milliseconds = start + 2_970 } }, "slow request", .{ .status = 200, .ms = 1_204 });
    try root.print(.err, &sink, &.{ .time = .{ .unix_milliseconds = start + 3_500 }, .caller = @src() }, "no route", .{ .status = 404, .path = "/x" });
    const picture = comptime joined: {
        var all: []const u8 = "";
        for (picture_lines) |line| all = all ++ line ++ "\n";
        break :joined all;
    };
    try testing.expectEqualStrings(picture, sink.buffered());
}
