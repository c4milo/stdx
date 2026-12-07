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

/// Writes the record of a server that starts on `port` to `sink`, through room on the stack.
fn log_started(sink: *std.Io.Writer, port: u16) !void {
    var room: [stdx.log.constants.record_len_max]u8 = undefined;
    try sink.writeAll(try started_record(port, &room));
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
        "time=2026-12-06T17:04:05.123Z level=error caller=server.zig:39 prefix=api msg=\"no route\" path=/x\n",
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
