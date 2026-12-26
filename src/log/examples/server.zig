//! The examples of `src/log/README.md`: the records of a small server. Each `test` gives an example
//! its input and requires the records that the README shows. `zig build readme-check` builds this
//! file over the module `stdx`, as a dependent's program builds, and runs its tests and those of
//! demo.zig, the records of the README's pictures. No module imports it. Each Zig block of the
//! README is an excerpt of this file (`tools/readme_examples.zig`, decision 88 as amended).
const std = @import("std");
const stdx = @import("stdx");
const testing = std.testing;

/// The program's logger: records in logfmt, at `info` and the levels more severe.
const Logger = stdx.log.Logger(.{ .format = .logfmt, .level = .info });

/// The methods of a request.
const Method = enum { get, post };

/// Runs a server on `port` whose records go to `out`: the writer of a file or of stderr, with a
/// buffer of `record_len_max` bytes or more.
fn run_server(out: *std.Io.Writer, port: u16) !void {
    var logger: Logger = undefined;
    logger.init(.{ .writer = out }, &.{});
    logger.info(&.{}, "server started", .{ .port = port });
    // The server's work, which logs through `logger`.
    logger.info(&.{}, "server stopped", .{});
    try out.flush();
}

/// Writes the record of a request that the worker `worker_index` served at `time` to `out`. Each
/// record of `worker` repeats the prefix of `root` and the field `worker`.
fn log_served(root: *const Logger, out: *std.Io.Writer, worker_index: u32, time: stdx.log.Time, status: u16, path: []const u8) !void {
    var worker: Logger = undefined;
    try worker.init_with(root, .{ .writer = out }, .{ .worker = worker_index });
    worker.info(&.{ .time = time }, "served", .{ .status = status, .path = path });
}

/// Writes the record of a request with no route at `time`, with the place of the call.
fn log_no_route(root: *Logger, time: stdx.log.Time) void {
    root.err(&.{ .time = time, .caller = @src() }, "no route", .{ .path = "/x" });
}

/// Writes the record of the headers of a request at `info`. The sum of their bytes, which only
/// the record reads, runs only when a call at `info` passes its level checks.
fn log_headers(logger: *Logger, headers: []const []const u8) void {
    if (!logger.enabled(.info)) return;
    var bytes: usize = 0;
    for (headers) |header| bytes += header.len;
    logger.info(&.{}, "headers", .{ .count = headers.len, .bytes = bytes });
}

/// The logger of a scope: its build keeps `debug`, so the cell of the scope can turn `debug` on.
const ScopeLogger = stdx.log.Logger(.{ .format = .logfmt, .level = .debug });

/// The scopes of a server, `http` and `db`: each a logger with its own prefix and its own level.
const Scopes = struct {
    http_level: stdx.log.LevelCell,
    db_level: stdx.log.LevelCell,
    http: ScopeLogger,
    db: ScopeLogger,

    /// Starts each scope at `info`, with its records to `out`.
    fn init(scopes: *Scopes, out: *std.Io.Writer) void {
        scopes.http_level.init(.info);
        scopes.db_level.init(.info);
        scopes.http.init(.{ .writer = out }, &.{ .prefix = "http", .level_cell = &scopes.http_level });
        scopes.db.init(.{ .writer = out }, &.{ .prefix = "db", .level_cell = &scopes.db_level });
    }
};

/// The bytes of a worker's ring: a power of two, and `record_len_max` or more.
const ring_len = 65_536;

/// A worker that captures each of its records into its own ring. A thread of the program drains
/// the ring, so the worker's thread formats no record.
const Worker = struct {
    storage: [ring_len]u8 align(std.atomic.cache_line),
    ring: stdx.log.Ring,
    logger: Logger,

    /// Starts the worker `index`, whose records repeat the prefix of `root`.
    fn init(worker: *Worker, root: *const Logger, index: u32) !void {
        worker.ring.init(&worker.storage);
        try worker.logger.init_with(root, .{ .ring = &worker.ring }, .{ .worker = index });
    }

    /// Captures the record of a request that the worker served at `time`. It formats nothing.
    fn served(worker: *Worker, time: stdx.log.Time, status: u16, path: []const u8) void {
        worker.logger.info(&.{ .time = time }, "served", .{ .status = status, .path = path });
    }
};

/// Formats the records of `ring` into `buffer`, and writes them to `sink`. Call it on one thread,
/// the ring's consumer.
fn drain_records(ring: *stdx.log.Ring, buffer: []u8, sink: *std.Io.Writer) !void {
    var drain = ring.drain(buffer);
    while (drain.next()) |records| try sink.writeAll(records);
}

/// The logger of a collector that reads JSON: each record is one JSON object and a line feed.
const JsonLogger = stdx.log.Logger(.{ .format = .json, .level = .info });

/// Writes the record of a request in JSON to `out`. `features` are those that the program detected
/// once when it started.
fn log_json_served(out: *std.Io.Writer, features: stdx.platform.CpuFeatures, status: u16, path: []const u8) void {
    var logger: JsonLogger = undefined;
    logger.init(.{ .writer = out }, &.{ .prefix = "api", .features = features });
    logger.info(&.{}, "served", .{ .status = status, .path = path, .cached = false });
}

/// The logger of a terminal: each record is a line for people, with the date and the clock.
const TextLogger = stdx.log.Logger(.{ .format = .text, .level = .info, .time_layout = .date_clock });

/// Writes the record of a request at `time` as text to `out`. The time goes out as the local time
/// of `utc_offset_minutes`.
fn log_text_served(out: *std.Io.Writer, time: stdx.log.Time, utc_offset_minutes: i16, status: u16, path: []const u8) void {
    var logger: TextLogger = undefined;
    logger.init(.{ .writer = out }, &.{ .prefix = "api", .utc_offset_minutes = utc_offset_minutes });
    logger.info(&.{ .time = time }, "served", .{ .status = status, .path = path });
}

/// The logger of a terminal that shows colors. The name `status` is bold, in the color of `WARN`.
const ColorLogger = stdx.log.Logger(.{ .format = .text, .level = .info, .time_layout = .clock, .styles = .{
    .names = &.{.{ .name = "status", .style = .{ .bold = true, .color = stdx.log.warn_color } }},
} });

/// Writes the record of a request at `time` as text in `profile`, which the program's own check of
/// its terminal picks, to `out`.
fn log_color_served(out: *std.Io.Writer, profile: stdx.log.ColorProfile, time: stdx.log.Time, status: u16) void {
    var logger: ColorLogger = undefined;
    logger.init(.{ .writer = out }, &.{ .prefix = "api", .color_profile = profile });
    logger.info(&.{ .time = time }, "served", .{ .status = status });
}

/// The logger of payments: each record hashes the field `email` and redacts the field `card`.
const PaymentLogger = stdx.log.Logger(.{ .level = .info, .masks = &.{
    .{ .name = "email", .mask = .keyed_hash },
    .{ .name = "card", .mask = .redact },
} });

/// Starts `logger` with `out`, the program's key and the `hash` value of its `stdx.crypto`
/// context. The program keeps the key apart from its logs.
fn init_payments(logger: *PaymentLogger, out: *std.Io.Writer, crypto: *const stdx.crypto.Context, key: *const [stdx.log.constants.keyed_hash_key_len]u8) void {
    logger.init(.{ .writer = out }, &.{ .keyed_hash = .{ .key = key.*, .hash = crypto.hash } });
}

/// A fixed source for the context of the tests, which writes zeros. HMAC draws nothing from it. A
/// program passes its secure source, as src/crypto/README.md shows.
fn zeros(_: *anyopaque, bytes: []u8) void {
    @memset(bytes, 0);
}

/// The buffer of a test's writer: `record_len_max` bytes, the least that `init` takes.
const Buffer = [stdx.log.constants.record_len_max]u8;

/// The records that `out` holds. `out` then holds none, and the bytes stay until its next record.
fn take(out: *std.Io.Writer) []const u8 {
    const records = out.buffered();
    out.end = 0;
    return records;
}

test "a server writes its records to its writer, and flushes the writer at its end" {
    var buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    try run_server(&out, 8080);
    try testing.expectEqualStrings(
        "level=info msg=\"server started\" port=8080\nlevel=info msg=\"server stopped\"\n",
        out.buffered(),
    );
}

test "a writer with no space drops a record, and the next record follows the count" {
    var buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    var logger: Logger = undefined;
    logger.init(.{ .writer = &out }, &.{});
    // A full writer whose flush frees no space, as a fixed writer's.
    try out.splatByteAll(' ', buffer.len);
    logger.info(&.{}, "served", .{ .status = 200 });
    try testing.expectEqual(1, logger.dropped_records);
    _ = take(&out);
    logger.info(&.{}, "served", .{ .status = 404 });
    try testing.expectEqual(0, logger.dropped_records);
    try testing.expectEqualStrings("level=warn msg=dropped records=1\nlevel=info msg=served status=404\n", out.buffered());
}

test "a record holds a field of each kind" {
    var buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    var logger: Logger = undefined;
    logger.init(.{ .writer = &out }, &.{});
    const user: ?[]const u8 = null;
    logger.warn(&.{}, "slow request", .{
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
        out.buffered(),
    );
}

test "a level that is off writes nothing" {
    var buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    var quiet: Logger = undefined;
    quiet.init(.{ .writer = &out }, &.{ .level = .warn });
    quiet.warn(&.{}, "disk almost full", .{ .free_percent = 4 });
    quiet.info(&.{}, "cache warm", .{});
    // `Config.level` is `info`, so this call compiles to nothing.
    quiet.debug(&.{}, "not kept", .{});
    try testing.expectEqualStrings("level=warn msg=\"disk almost full\" free_percent=4\n", out.buffered());
}

test "one set changes the level of a logger and of each of its children" {
    var buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    var cell: stdx.log.LevelCell = undefined;
    cell.init(.warn);
    var root: Logger = undefined;
    root.init(.{ .writer = &out }, &.{ .prefix = "api", .level_cell = &cell });
    var worker: Logger = undefined;
    try worker.init_with(&root, .{ .writer = &out }, .{ .worker = 3 });
    worker.info(&.{}, "cache warm", .{});
    try testing.expectEqual(0, out.end);
    // From any thread, while the server runs:
    cell.set(.info);
    worker.info(&.{}, "cache warm", .{});
    // `Config.level` is `info`, so no `set` turns this call on.
    cell.set(.debug);
    worker.debug(&.{}, "not kept", .{});
    try testing.expectEqualStrings("level=info prefix=api msg=\"cache warm\" worker=3\n", out.buffered());
}

test "a call checks enabled before it computes a value that only the record reads" {
    var buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    var cell: stdx.log.LevelCell = undefined;
    cell.init(.warn);
    var logger: Logger = undefined;
    logger.init(.{ .writer = &out }, &.{ .level_cell = &cell });
    const headers = [_][]const u8{ "host: a", "accept: */*" };
    log_headers(&logger, &headers);
    try testing.expectEqual(0, out.end);
    cell.set(.info);
    log_headers(&logger, &headers);
    try testing.expectEqualStrings("level=info msg=headers count=2 bytes=18\n", out.buffered());
    // `Config.level` is `info`, so no `set` turns `debug` on.
    cell.set(.debug);
    try testing.expect(!logger.enabled(.debug));
}

test "the cell of a scope turns debug on and off for that scope alone" {
    var buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    var scopes: Scopes = undefined;
    scopes.init(&out);
    // From any thread, while the server runs:
    scopes.http_level.set(.debug);
    scopes.http.debug(&.{}, "headers", .{ .count = 2 });
    scopes.db.debug(&.{}, "plan", .{ .index = "orders_by_user" });
    scopes.http_level.set(.info);
    scopes.http.debug(&.{}, "headers", .{ .count = 2 });
    try testing.expectEqualStrings("level=debug prefix=http msg=headers count=2\n", out.buffered());
}

test "a record at always passes each level, and holds no level pair" {
    var buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    var errors_only: Logger = undefined;
    errors_only.init(.{ .writer = &out }, &.{ .level = .err });
    errors_only.always(&.{}, "build", .{ .version = "0.7.0", .commit = "9328af8" });
    try testing.expectEqualStrings("msg=build version=0.7.0 commit=9328af8\n", out.buffered());
}

test "a child logger repeats the prefix and the fields of its parent" {
    const now: stdx.log.Time = .{ .unix_milliseconds = 1_796_576_645_123 };
    var buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    var root: Logger = undefined;
    root.init(.{ .writer = &out }, &.{ .prefix = "api" });
    try log_served(&root, &out, 3, now, 200, "/a b");
    try testing.expectEqualStrings(
        "time=2026-12-06T17:04:05.123Z level=info prefix=api msg=served worker=3 status=200 path=\"/a b\"\n",
        out.buffered(),
    );
}

test "a worker captures its records into a ring, and a drain writes them to a sink" {
    const now: stdx.log.Time = .{ .unix_milliseconds = 1_796_576_645_123 };
    var out_buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&out_buffer);
    var root: Logger = undefined;
    root.init(.{ .writer = &out }, &.{ .prefix = "api" });
    var worker: Worker = undefined;
    try worker.init(&root, 3);
    worker.served(now, 200, "/a b");
    worker.served(now, 404, "/x");
    var buffer: [stdx.log.constants.record_len_max]u8 = undefined;
    var sink_buffer: [256]u8 = undefined;
    var sink: std.Io.Writer = .fixed(&sink_buffer);
    try drain_records(&worker.ring, &buffer, &sink);
    try testing.expectEqualStrings(
        "time=2026-12-06T17:04:05.123Z level=info prefix=api msg=served worker=3 status=200 path=\"/a b\"\n" ++
            "time=2026-12-06T17:04:05.123Z level=info prefix=api msg=served worker=3 status=404 path=/x\n",
        sink.buffered(),
    );
    // A full ring drops each record and counts it. The drain writes the count before the next
    // record that the ring takes.
    var path: [600]u8 = @splat('a');
    _ = &path;
    for (0..ring_len / path.len) |_| {
        worker.served(now, 200, &path);
        if (worker.ring.producer.dropped > 0) break;
    }
    worker.served(now, 200, &path);
    try testing.expectEqual(2, worker.ring.producer.dropped);
    var full_buffer: [ring_len]u8 = undefined;
    var full_sink: std.Io.Writer = .fixed(&full_buffer);
    try drain_records(&worker.ring, &buffer, &full_sink);
    worker.served(now, 200, "/");
    sink = .fixed(&sink_buffer);
    try drain_records(&worker.ring, &buffer, &sink);
    try testing.expectEqualStrings(
        "time=2026-12-06T17:04:05.123Z level=warn prefix=api msg=dropped worker=3 records=2\n" ++
            "time=2026-12-06T17:04:05.123Z level=info prefix=api msg=served worker=3 status=200 path=/\n",
        sink.buffered(),
    );
    try testing.expectEqual(0, out.end);
}

test "a record holds the time and the place of its call" {
    const now: stdx.log.Time = .{ .unix_milliseconds = 1_796_576_645_123 };
    var buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    var root: Logger = undefined;
    root.init(.{ .writer = &out }, &.{ .prefix = "api" });
    log_no_route(&root, now);
    try testing.expectEqualStrings(
        "time=2026-12-06T17:04:05.123Z level=error caller=server.zig:37 prefix=api msg=\"no route\" path=/x\n",
        out.buffered(),
    );
}

test "no value from the network changes the shape of a record" {
    var buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    var root: Logger = undefined;
    root.init(.{ .writer = &out }, &.{ .prefix = "api" });
    const agent = "x\nlevel=error msg=forged \x1b[2J";
    root.info(&.{}, "user agent", .{ .agent = agent });
    try testing.expectEqualStrings(
        "level=info prefix=api msg=\"user agent\" agent=\"x\\nlevel=error msg=forged \\u001b[2J\"\n",
        out.buffered(),
    );
}

test "a list of strings goes out as one value in logfmt, and as an array in JSON" {
    var buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    var logger: Logger = undefined;
    logger.init(.{ .writer = &out }, &.{ .prefix = "api" });
    var json_logger: JsonLogger = undefined;
    json_logger.init(.{ .writer = &out }, &.{ .prefix = "api", .features = stdx.platform.CpuFeatures.detect() });
    const paths = [_][]const u8{ "/a", "/a b" };
    logger.info(&.{}, "route added", .{
        .methods = [_][]const u8{ "GET", "POST" },
        .paths = &paths,
        .aliases = [_][]const u8{},
    });
    try testing.expectEqualStrings(
        "level=info prefix=api msg=\"route added\" methods=[GET,POST] paths=\"[/a,\\\"/a b\\\"]\" aliases=[]\n",
        take(&out),
    );
    json_logger.info(&.{}, "route added", .{
        .methods = [_][]const u8{ "GET", "POST" },
        .paths = &paths,
        .aliases = [_][]const u8{},
    });
    try testing.expectEqualStrings(
        "{\"level\":\"info\",\"prefix\":\"api\",\"msg\":\"route added\",\"methods\":[\"GET\",\"POST\"],\"paths\":[\"/a\",\"/a b\"],\"aliases\":[]}\n",
        out.buffered(),
    );
}

test "a text logger writes a list, and a string with a line feed, as blocks under the first line" {
    const now: stdx.log.Time = .{ .unix_milliseconds = 1_796_576_645_123 };
    var buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    var logger: TextLogger = undefined;
    logger.init(.{ .writer = &out }, &.{ .prefix = "api" });
    logger.warn(&.{ .time = now }, "upstream failed", .{
        .status = 502,
        .hosts = [_][]const u8{ "10.0.0.1:9000", "10.0.0.2:9000" },
        .body = "upstream timed out\nretry after 5 s",
    });
    try testing.expectEqualStrings(
        "2026/12/06 17:04:05 WARN  api: upstream failed status=502\n" ++
            "  hosts=\n  \u{2502} 10.0.0.1:9000\n  \u{2502} 10.0.0.2:9000\n" ++
            "  body=\n  \u{2502} upstream timed out\n  \u{2502} retry after 5 s\n",
        out.buffered(),
    );
}

test "a masked field writes a token or the mark in place of its value" {
    var state: u8 = 0;
    const crypto = stdx.crypto.init(stdx.platform.CpuFeatures.detect(), .{ .ptr = &state, .fillFn = zeros });
    const key: [stdx.log.constants.keyed_hash_key_len]u8 = @splat(7);
    var buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    var payments: PaymentLogger = undefined;
    init_payments(&payments, &out, &crypto, &key);
    payments.info(&.{}, "paid", .{
        .email = "alice@example.com",
        .card = "4111 1111 1111 1111",
        .cents = 1250,
    });
    try testing.expectEqualStrings(
        "level=info msg=paid email=09870f7a555563284d0f3306c0cb1294 card=[redacted] cents=1250\n",
        take(&out),
    );
    payments.info(&.{}, "refund", .{
        .email = [_][]const u8{ "alice@example.com", "bob@example.com" },
    });
    try testing.expectEqualStrings(
        "level=info msg=refund email=[09870f7a555563284d0f3306c0cb1294,d8c0c77537d81a8d9f536fd88d595f0b]\n",
        out.buffered(),
    );
}

test "a JSON logger writes each record as one JSON object" {
    var buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    log_json_served(&out, stdx.platform.CpuFeatures.detect(), 200, "/a b");
    try testing.expectEqualStrings(
        "{\"level\":\"info\",\"prefix\":\"api\",\"msg\":\"served\",\"status\":200,\"path\":\"/a b\",\"cached\":false}\n",
        out.buffered(),
    );
}

test "a text logger writes each record as a line for people, in local time" {
    const now: stdx.log.Time = .{ .unix_milliseconds = 1_796_576_645_123 };
    var buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    log_text_served(&out, now, 60, 200, "/a b");
    try testing.expectEqualStrings("2026/12/06 18:04:05 INFO  api: served status=200 path=\"/a b\"\n", out.buffered());
}

test "a text logger writes its styles in the color profile of the terminal" {
    const now: stdx.log.Time = .{ .unix_milliseconds = 1_796_576_645_123 };
    var buffer: Buffer = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    log_color_served(&out, .ansi256, now, 200);
    try testing.expectEqualStrings(
        "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m served \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m200\n",
        take(&out),
    );
    log_color_served(&out, .none, now, 200);
    try testing.expectEqualStrings("17:04:05 INFO  api: served status=200\n", out.buffered());
}

test {
    // The records of the README's animated pictures.
    _ = @import("demo.zig");
}
