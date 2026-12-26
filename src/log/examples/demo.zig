//! The records of the animated pictures of `src/log/README.md`, which `tools/log_picture.py`
//! draws. A picture is a list of lines: a caption, which the picture shows as a comment, or the
//! bytes of a record. Each test writes the records of one picture, and requires their bytes. The
//! tests of server.zig import this file, so `zig build readme-check` runs these tests too.
const std = @import("std");
const stdx = @import("stdx");
const testing = std.testing;

/// A line of a picture: a caption, or the bytes of a record with no line feed.
const Line = union(enum) { caption: []const u8, record: []const u8 };

/// The records of `lines`, each with its line feed: the bytes that the writer of a picture holds.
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

/// The styles of each picture: those of decision 94, and the name `status` bold, in the color of
/// `WARN`, as the README's section on colors shows.
const styles: stdx.log.Styles = .{
    .names = &.{.{ .name = "status", .style = .{ .bold = true, .color = stdx.log.warn_color } }},
};

/// The logger of a terminal: text in the layout of the clock, at each level.
const Terminal = stdx.log.Logger(.{ .format = .text, .level = .debug, .time_layout = .clock, .styles = styles });

/// The logger of a terminal that hashes the field `email` and redacts the field `card`.
const MaskedTerminal = stdx.log.Logger(.{ .format = .text, .level = .info, .time_layout = .clock, .styles = styles, .masks = &.{
    .{ .name = "email", .mask = .keyed_hash },
    .{ .name = "card", .mask = .redact },
} });

/// The logger of a picture in `format`.
fn Formatted(comptime format: stdx.log.Format) type {
    return stdx.log.Logger(.{ .format = format, .level = .info, .styles = styles });
}

/// The methods of a request.
const Method = enum { get, post };

/// The time of each picture's first record: 2026-12-06T17:04:05.123Z.
const start_milliseconds: i64 = 1_796_576_645_123;

/// The stamp of a record `milliseconds` after the first record of its picture.
fn at(milliseconds: i64) stdx.log.Stamp {
    return .{ .time = .{ .unix_milliseconds = start_milliseconds + milliseconds } };
}

/// A fixed source for the context of the masks' test, which writes zeros. HMAC draws nothing from
/// it.
fn zeros(_: *anyopaque, bytes: []u8) void {
    @memset(bytes, 0);
}

/// The README's first picture: a server starts, takes a request, serves it, finds one slow and
/// finds no route.
const picture_server = [_]Line{
    .{ .record = "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m server started \x1b[2mport\x1b[m\x1b[2m=\x1b[m8080" },
    .{ .record = "17:04:06 \x1b[1;38;5;63mDEBUG\x1b[m \x1b[1;2mapi:\x1b[m request \x1b[2mworker\x1b[m\x1b[2m=\x1b[m3 \x1b[2mmethod\x1b[m\x1b[2m=\x1b[mget \x1b[2mpath\x1b[m\x1b[2m=\x1b[m\"/a b\"" },
    .{ .record = "17:04:06 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m served \x1b[2mworker\x1b[m\x1b[2m=\x1b[m3 \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m200 \x1b[2mms\x1b[m\x1b[2m=\x1b[m6" },
    .{ .record = "17:04:08 \x1b[1;38;5;192mWARN\x1b[m  \x1b[1;2mapi:\x1b[m slow request \x1b[2mworker\x1b[m\x1b[2m=\x1b[m3 \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m200 \x1b[2mms\x1b[m\x1b[2m=\x1b[m1204" },
    .{ .record = "17:04:08 \x1b[1;38;5;204mERROR\x1b[m \x1b[2m<demo.zig:82>\x1b[m \x1b[1;2mapi:\x1b[m no route \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m404 \x1b[2mpath\x1b[m\x1b[2m=\x1b[m/x" },
};

test "the records of the picture of a server" {
    var space: [stdx.log.constants.record_len_max]u8 = undefined;
    var sink: std.Io.Writer = .fixed(&space);
    var root: Terminal = undefined;
    root.init(.{ .writer = &sink }, &.{ .prefix = "api", .color_profile = .ansi256 });
    var worker: Terminal = undefined;
    try worker.init_with(&root, .{ .writer = &sink }, .{ .worker = @as(u32, 3) });
    root.info(&at(0), "server started", .{ .port = 8080 });
    worker.debug(&at(1_412), "request", .{ .method = Method.get, .path = "/a b" });
    worker.info(&at(1_418), "served", .{ .status = 200, .ms = 6 });
    worker.warn(&at(2_970), "slow request", .{ .status = 200, .ms = 1_204 });
    const no_route: stdx.log.Stamp = .{ .time = at(3_500).time, .caller = @src() };
    root.err(&no_route, "no route", .{ .status = 404, .path = "/x" });
    try testing.expectEqualStrings(comptime records(&picture_server), sink.buffered());
}

/// The picture of the section on levels: a record at each level, and one at `always`, which has
/// no level's word.
const picture_levels = [_]Line{
    .{ .record = "17:04:05 \x1b[1;38;5;63mDEBUG\x1b[m \x1b[1;2mapi:\x1b[m cache miss \x1b[2mkey\x1b[m\x1b[2m=\x1b[muser:42" },
    .{ .record = "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m served \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m200" },
    .{ .record = "17:04:06 \x1b[1;38;5;192mWARN\x1b[m  \x1b[1;2mapi:\x1b[m slow request \x1b[2mms\x1b[m\x1b[2m=\x1b[m1204" },
    .{ .record = "17:04:07 \x1b[1;38;5;204mERROR\x1b[m \x1b[1;2mapi:\x1b[m no route \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m404" },
    .{ .record = "17:04:07 \x1b[1;2mapi:\x1b[m build \x1b[2mversion\x1b[m\x1b[2m=\x1b[m0.7.0" },
};

test "the records of the picture of the levels" {
    var space: [stdx.log.constants.record_len_max]u8 = undefined;
    var sink: std.Io.Writer = .fixed(&space);
    var root: Terminal = undefined;
    root.init(.{ .writer = &sink }, &.{ .prefix = "api", .color_profile = .ansi256 });
    root.debug(&at(0), "cache miss", .{ .key = "user:42" });
    root.info(&at(412), "served", .{ .status = 200 });
    root.warn(&at(1_204), "slow request", .{ .ms = 1_204 });
    root.err(&at(1_930), "no route", .{ .status = 404 });
    root.always(&at(2_500), "build", .{ .version = "0.7.0" });
    try testing.expectEqualStrings(comptime records(&picture_levels), sink.buffered());
}

/// The picture of the section on fields: the fields of the README's record, a value of each kind,
/// in three records.
const picture_fields = [_]Line{
    .{ .record = "17:04:05 \x1b[1;38;5;192mWARN\x1b[m  \x1b[1;2mapi:\x1b[m slow request \x1b[2mmethod\x1b[m\x1b[2m=\x1b[mget \x1b[2mpath\x1b[m\x1b[2m=\x1b[m\"/a b\" \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m504" },
    .{ .record = "17:04:05 \x1b[1;38;5;192mWARN\x1b[m  \x1b[1;2mapi:\x1b[m slow request \x1b[2mretried\x1b[m\x1b[2m=\x1b[mtrue \x1b[2muser\x1b[m\x1b[2m=\x1b[mnull \x1b[2merr\x1b[m\x1b[2m=\x1b[mTimeout" },
    .{ .record = "17:04:05 \x1b[1;38;5;192mWARN\x1b[m  \x1b[1;2mapi:\x1b[m slow request \x1b[2mtrace\x1b[m\x1b[2m=\x1b[m0af3 \x1b[2mseconds\x1b[m\x1b[2m=\x1b[m2.050 \x1b[2mnote\x1b[m\x1b[2m=\x1b[m\"\"" },
};

test "the records of the picture of the fields" {
    var space: [stdx.log.constants.record_len_max]u8 = undefined;
    var sink: std.Io.Writer = .fixed(&space);
    var root: Terminal = undefined;
    root.init(.{ .writer = &sink }, &.{ .prefix = "api", .color_profile = .ansi256 });
    const user: ?[]const u8 = null;
    root.warn(&at(0), "slow request", .{ .method = Method.get, .path = "/a b", .status = @as(u16, 504) });
    root.warn(&at(0), "slow request", .{ .retried = true, .user = user, .err = error.Timeout });
    root.warn(&at(0), "slow request", .{
        .trace = stdx.log.Hex{ .bytes = "\x0a\xf3" },
        .seconds = stdx.encoding.json.Decimal{ .integer = 2, .fraction = 50, .fraction_digits = 3 },
        .note = "",
    });
    try testing.expectEqualStrings(comptime records(&picture_fields), sink.buffered());
}

/// The picture of the section on loggers that add fields: a root, two workers, and a request of
/// the first worker.
const picture_children = [_]Line{
    .{ .record = "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m server started \x1b[2mport\x1b[m\x1b[2m=\x1b[m8080" },
    .{ .record = "17:04:06 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m served \x1b[2mworker\x1b[m\x1b[2m=\x1b[m1 \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m200" },
    .{ .record = "17:04:06 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m served \x1b[2mworker\x1b[m\x1b[2m=\x1b[m2 \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m200" },
    .{ .record = "17:04:07 \x1b[1;38;5;192mWARN\x1b[m  \x1b[1;2mapi:\x1b[m slow request \x1b[2mworker\x1b[m\x1b[2m=\x1b[m1 \x1b[2mrequest\x1b[m\x1b[2m=\x1b[m7 \x1b[2mms\x1b[m\x1b[2m=\x1b[m1204" },
};

test "the records of the picture of the children" {
    var space: [stdx.log.constants.record_len_max]u8 = undefined;
    var sink: std.Io.Writer = .fixed(&space);
    var root: Terminal = undefined;
    root.init(.{ .writer = &sink }, &.{ .prefix = "api", .color_profile = .ansi256 });
    var first: Terminal = undefined;
    try first.init_with(&root, .{ .writer = &sink }, .{ .worker = @as(u32, 1) });
    var second: Terminal = undefined;
    try second.init_with(&root, .{ .writer = &sink }, .{ .worker = @as(u32, 2) });
    var request: Terminal = undefined;
    try request.init_with(&first, .{ .writer = &sink }, .{ .request = @as(u32, 7) });
    root.info(&at(0), "server started", .{ .port = 8080 });
    first.info(&at(1_000), "served", .{ .status = 200 });
    second.info(&at(1_050), "served", .{ .status = 200 });
    request.warn(&at(2_100), "slow request", .{ .ms = 1_204 });
    try testing.expectEqualStrings(comptime records(&picture_children), sink.buffered());
}

/// The picture of the section on JSON: one record in each format.
const picture_formats = [_]Line{
    .{ .caption = "# .logfmt" },
    .{ .record = "level=info msg=served status=200 path=\"/a b\"" },
    .{ .caption = "# .json" },
    .{ .record = "{\"level\":\"info\",\"msg\":\"served\",\"status\":200,\"path\":\"/a b\"}" },
    .{ .caption = "# .json_sequence: RS, 0x1E, starts each text" },
    .{ .record = "\x1e{\"level\":\"info\",\"msg\":\"served\",\"status\":200,\"path\":\"/a b\"}" },
    .{ .caption = "# .text" },
    .{ .record = "\x1b[1;38;5;86mINFO\x1b[m  served \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m200 \x1b[2mpath\x1b[m\x1b[2m=\x1b[m\"/a b\"" },
};

test "the records of the picture of the formats" {
    var space: [stdx.log.constants.record_len_max]u8 = undefined;
    var sink: std.Io.Writer = .fixed(&space);
    inline for (.{ .logfmt, .json, .json_sequence, .text }) |format| {
        var logger: Formatted(format) = undefined;
        logger.init(.{ .writer = &sink }, &.{ .color_profile = .ansi256 });
        logger.info(&.{}, "served", .{ .status = 200, .path = "/a b" });
    }
    try testing.expectEqualStrings(comptime records(&picture_formats), sink.buffered());
}

/// The picture of the section on colors: two records in each profile.
const picture_profiles = [_]Line{
    .{ .caption = "# .none" },
    .{ .record = "17:04:05 INFO  api: served status=200" },
    .{ .record = "17:04:06 ERROR <demo.zig:207> api: no route status=404" },
    .{ .caption = "# .ascii" },
    .{ .record = "17:04:05 \x1b[1mINFO\x1b[m  \x1b[1;2mapi:\x1b[m served \x1b[1mstatus\x1b[m\x1b[2m=\x1b[m200" },
    .{ .record = "17:04:06 \x1b[1mERROR\x1b[m \x1b[2m<demo.zig:207>\x1b[m \x1b[1;2mapi:\x1b[m no route \x1b[1mstatus\x1b[m\x1b[2m=\x1b[m404" },
    .{ .caption = "# .ansi" },
    .{ .record = "17:04:05 \x1b[1;92mINFO\x1b[m  \x1b[1;2mapi:\x1b[m served \x1b[1;92mstatus\x1b[m\x1b[2m=\x1b[m200" },
    .{ .record = "17:04:06 \x1b[1;91mERROR\x1b[m \x1b[2m<demo.zig:207>\x1b[m \x1b[1;2mapi:\x1b[m no route \x1b[1;92mstatus\x1b[m\x1b[2m=\x1b[m404" },
    .{ .caption = "# .ansi256 and .true_color" },
    .{ .record = "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m served \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m200" },
    .{ .record = "17:04:06 \x1b[1;38;5;204mERROR\x1b[m \x1b[2m<demo.zig:207>\x1b[m \x1b[1;2mapi:\x1b[m no route \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m404" },
};

test "the records of the picture of the profiles" {
    var space: [stdx.log.constants.record_len_max]u8 = undefined;
    var sink: std.Io.Writer = .fixed(&space);
    for ([_]stdx.log.ColorProfile{ .none, .ascii, .ansi, .ansi256 }) |profile| {
        var root: Terminal = undefined;
        root.init(.{ .writer = &sink }, &.{ .prefix = "api", .color_profile = profile });
        root.info(&at(0), "served", .{ .status = 200 });
        const no_route: stdx.log.Stamp = .{ .time = at(930).time, .caller = @src() };
        root.err(&no_route, "no route", .{ .status = 404 });
    }
    try testing.expectEqualStrings(comptime records(&picture_profiles), sink.buffered());
}

/// The picture of the section on lists and blocks: a list of hosts, a body of two lines, and a
/// route with a list of methods and an empty list.
const picture_lists = [_]Line{
    .{ .record = "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m upstreams ready \x1b[2mpool\x1b[m\x1b[2m=\x1b[musers\n  \x1b[2mhosts\x1b[m\x1b[2m=\x1b[m\n  \x1b[2m\u{2502}\x1b[m 10.0.0.1:9000\n  \x1b[2m\u{2502}\x1b[m 10.0.0.2:9000" },
    .{ .record = "17:04:06 \x1b[1;38;5;192mWARN\x1b[m  \x1b[1;2mapi:\x1b[m upstream failed \x1b[2mhost\x1b[m\x1b[2m=\x1b[m10.0.0.2:9000 \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m502\n  \x1b[2mbody\x1b[m\x1b[2m=\x1b[m\n  \x1b[2m\u{2502}\x1b[m upstream timed out\n  \x1b[2m\u{2502}\x1b[m retry after 5 s" },
    .{ .record = "17:04:08 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m route added \x1b[2mpath\x1b[m\x1b[2m=\x1b[m/users \x1b[2maliases\x1b[m\x1b[2m=\x1b[m[]\n  \x1b[2mmethods\x1b[m\x1b[2m=\x1b[m\n  \x1b[2m\u{2502}\x1b[m GET\n  \x1b[2m\u{2502}\x1b[m POST" },
};

test "the records of the picture of lists and blocks" {
    var space: [stdx.log.constants.record_len_max]u8 = undefined;
    var sink: std.Io.Writer = .fixed(&space);
    var root: Terminal = undefined;
    root.init(.{ .writer = &sink }, &.{ .prefix = "api", .color_profile = .ansi256 });
    const hosts = [_][]const u8{ "10.0.0.1:9000", "10.0.0.2:9000" };
    root.info(&at(0), "upstreams ready", .{ .pool = "users", .hosts = &hosts });
    root.warn(&at(1_310), "upstream failed", .{
        .host = hosts[1],
        .status = 502,
        .body = "upstream timed out\nretry after 5 s",
    });
    root.info(&at(2_960), "route added", .{
        .path = "/users",
        .methods = [_][]const u8{ "GET", "POST" },
        .aliases = [_][]const u8{},
    });
    try testing.expectEqualStrings(comptime records(&picture_lists), sink.buffered());
}

/// The picture of the section on values from the network: a line feed, a control sequence and a
/// byte outside UTF-8, each in a value.
const picture_network = [_]Line{
    .{ .record = "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m request\n  \x1b[2mpath\x1b[m\x1b[2m=\x1b[m\n  \x1b[2m\u{2502}\x1b[m /a\n  \x1b[2m\u{2502}\x1b[m level=error msg=forged" },
    .{ .record = "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m request \x1b[2magent\x1b[m\x1b[2m=\x1b[m\"\\x1b[2J\\x1b[31mred\"" },
    .{ .record = "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m login \x1b[2muser\x1b[m\x1b[2m=\x1b[m\"bob\\ufffd\"" },
};

test "the records of the picture of values from the network" {
    var space: [stdx.log.constants.record_len_max]u8 = undefined;
    var sink: std.Io.Writer = .fixed(&space);
    var root: Terminal = undefined;
    root.init(.{ .writer = &sink }, &.{ .prefix = "api", .color_profile = .ansi256 });
    root.info(&at(0), "request", .{ .path = "/a\nlevel=error msg=forged" });
    root.info(&at(260), "request", .{ .agent = "\x1b[2J\x1b[31mred" });
    root.info(&at(870), "login", .{ .user = "bob\xff" });
    try testing.expectEqualStrings(comptime records(&picture_network), sink.buffered());
}

/// The picture of the section on masks: a card that goes out redacted, and an email that goes out
/// as the same keyed hash in two records.
const picture_masks = [_]Line{
    .{ .record = "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m paid \x1b[2mcard\x1b[m\x1b[2m=\x1b[m[redacted] \x1b[2mcents\x1b[m\x1b[2m=\x1b[m1250" },
    .{ .record = "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mapi:\x1b[m receipt \x1b[2memail\x1b[m\x1b[2m=\x1b[m09870f7a555563284d0f3306c0cb1294" },
    .{ .record = "17:04:09 \x1b[1;38;5;192mWARN\x1b[m  \x1b[1;2mapi:\x1b[m refund \x1b[2memail\x1b[m\x1b[2m=\x1b[m09870f7a555563284d0f3306c0cb1294" },
};

test "the records of the picture of the masks" {
    var space: [stdx.log.constants.record_len_max]u8 = undefined;
    var sink: std.Io.Writer = .fixed(&space);
    var state: u8 = 0;
    const crypto = stdx.crypto.init(stdx.platform.CpuFeatures.detect(), .{ .ptr = &state, .fillFn = zeros });
    const key: [stdx.log.constants.keyed_hash_key_len]u8 = @splat(7);
    var payments: MaskedTerminal = undefined;
    payments.init(.{ .writer = &sink }, &.{ .prefix = "api", .color_profile = .ansi256, .keyed_hash = .{ .key = key, .hash = crypto.hash } });
    payments.info(&at(0), "paid", .{ .card = "4111 1111 1111 1111", .cents = 1250 });
    payments.info(&at(3), "receipt", .{ .email = "alice@example.com" });
    payments.warn(&at(4_100), "refund", .{ .email = "alice@example.com" });
    try testing.expectEqualStrings(comptime records(&picture_masks), sink.buffered());
}

/// The picture of the section on a level that changes: two scopes of a server, `http` and `db`,
/// each a logger with its own cell. `debug` turns on for `http`, then for `db` alone.
const picture_scopes = [_]Line{
    .{ .caption = "# http and db: two loggers, each with its own LevelCell at .info" },
    .{ .record = "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mhttp:\x1b[m served \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m200 \x1b[2mpath\x1b[m\x1b[2m=\x1b[m/orders" },
    .{ .record = "17:04:05 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mdb:\x1b[m query \x1b[2mtable\x1b[m\x1b[2m=\x1b[morders \x1b[2mrows\x1b[m\x1b[2m=\x1b[m12" },
    .{ .caption = "# http_level.set(.debug), from any thread" },
    .{ .record = "17:04:06 \x1b[1;38;5;63mDEBUG\x1b[m \x1b[1;2mhttp:\x1b[m headers \x1b[2mcount\x1b[m\x1b[2m=\x1b[m2 \x1b[2mbytes\x1b[m\x1b[2m=\x1b[m18" },
    .{ .record = "17:04:06 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mhttp:\x1b[m served \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m200 \x1b[2mpath\x1b[m\x1b[2m=\x1b[m/orders" },
    .{ .record = "17:04:06 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mdb:\x1b[m query \x1b[2mtable\x1b[m\x1b[2m=\x1b[morders \x1b[2mrows\x1b[m\x1b[2m=\x1b[m12" },
    .{ .caption = "# http_level.set(.info), then db_level.set(.debug)" },
    .{ .record = "17:04:07 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mhttp:\x1b[m served \x1b[1;38;5;192mstatus\x1b[m\x1b[2m=\x1b[m200 \x1b[2mpath\x1b[m\x1b[2m=\x1b[m/orders" },
    .{ .record = "17:04:07 \x1b[1;38;5;63mDEBUG\x1b[m \x1b[1;2mdb:\x1b[m plan \x1b[2mindex\x1b[m\x1b[2m=\x1b[morders_by_user" },
    .{ .record = "17:04:07 \x1b[1;38;5;86mINFO\x1b[m  \x1b[1;2mdb:\x1b[m query \x1b[2mtable\x1b[m\x1b[2m=\x1b[morders \x1b[2mrows\x1b[m\x1b[2m=\x1b[m12" },
};

/// The status of each request, and the rows of each query, of the picture of two scopes.
const scopes_status = 200;
const scopes_rows = 12;

/// Writes the record of a request of `http` at `milliseconds`. When `debug` is on for `http`, it
/// first writes a record of the headers. Their sum of bytes runs only then.
fn log_request(http: *Terminal, milliseconds: i64) void {
    const request_headers = [_][]const u8{ "host: a", "accept: */*" };
    if (http.enabled(.debug)) {
        var bytes: usize = 0;
        for (request_headers) |header| bytes += header.len;
        http.debug(&at(milliseconds), "headers", .{ .count = request_headers.len, .bytes = bytes });
    }
    http.info(&at(milliseconds), "served", .{ .status = scopes_status, .path = "/orders" });
}

/// Writes the record of a query of `db` at `milliseconds`, and the plan of the query at `debug`.
fn log_query(db: *Terminal, milliseconds: i64) void {
    db.debug(&at(milliseconds), "plan", .{ .index = "orders_by_user" });
    db.info(&at(milliseconds), "query", .{ .table = "orders", .rows = scopes_rows });
}

test "the records of the picture of two scopes" {
    var space: [stdx.log.constants.record_len_max]u8 = undefined;
    var sink: std.Io.Writer = .fixed(&space);
    var http_level: stdx.log.LevelCell = undefined;
    http_level.init(.info);
    var db_level: stdx.log.LevelCell = undefined;
    db_level.init(.info);
    var http: Terminal = undefined;
    http.init(.{ .writer = &sink }, &.{ .prefix = "http", .level_cell = &http_level, .color_profile = .ansi256 });
    var db: Terminal = undefined;
    db.init(.{ .writer = &sink }, &.{ .prefix = "db", .level_cell = &db_level, .color_profile = .ansi256 });
    log_request(&http, 0);
    log_query(&db, 3);
    http_level.set(.debug);
    log_request(&http, 1_000);
    log_query(&db, 1_004);
    http_level.set(.info);
    db_level.set(.debug);
    log_request(&http, 2_000);
    log_query(&db, 2_005);
    try testing.expectEqualStrings(comptime records(&picture_scopes), sink.buffered());
}
