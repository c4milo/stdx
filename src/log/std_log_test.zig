//! The tests of the adapter to `std.log` (std_log.zig, design §8 step 49). A test program's root
//! sets `std_options`, and a unit test's root is the test runner, so these tests call the parts
//! of the returned function: `Adapted(adapter).write`, with and without a ring.
//! `tools/consumer/std_log.zig` sets the function in its `std_options`.

const std = @import("std");
const testing = std.testing;
const constants = @import("constants.zig");
const logger = @import("logger.zig");
const parser = @import("logfmt_parser_test.zig");
const queue = @import("ring.zig");
const std_log = @import("std_log.zig");
const time = @import("time.zig");
const fuzz_input = @import("fuzz_input");

const Adapter = std_log.Adapter;
const Adapted = std_log.Adapted;
const Output = [constants.record_len_max]u8;

/// The time of each record of `clocked`: 2026-12-06T17:04:05.123Z.
const served_milliseconds = 1_796_576_645_123;

/// The clock of a test: the same time on each call.
fn served_time() time.Time {
    return .{ .unix_milliseconds = served_milliseconds };
}

/// An adapter with a clock and a prefix, which keeps each level.
const clocked: Adapter = .{ .config = .{ .level = .debug }, .options = .{ .prefix = "app" }, .clock = served_time };

/// The status of the message of `clocked`'s record.
const status_found = 302;

/// Reads `written` back with the reader of step 43, and requires the pairs `expected`.
fn expect_pairs(expected: []const parser.Pair, written: []const u8) !void {
    var parsed: parser.Parsed = undefined;
    try parser.parse(written, &parsed);
    const pairs = parsed.slice();
    try testing.expectEqual(expected.len, pairs.len);
    for (expected, pairs) |want, got| {
        try testing.expectEqualStrings(want.name, got.name);
        try testing.expectEqualStrings(want.value.?, got.value.?);
    }
}

test "a message of std.log goes out as a record that the reader of step 43 reads" {
    var output: Output = undefined;
    // A quote, a line feed and a byte outside UTF-8: the message is a value from the network.
    const written = Adapted(clocked).write(.info, .http, null, &output, "redirect {s} with {d}\n{s}", .{ "\"/a\"", status_found, "\xff" });
    try testing.expectEqualStrings(
        "time=2026-12-06T17:04:05.123Z level=info prefix=app.http msg=\"redirect \\\"/a\\\" with 302\\n\\ufffd\"\n",
        written,
    );
    try expect_pairs(&.{
        .{ .name = "time", .value = "2026-12-06T17:04:05.123Z" },
        .{ .name = "level", .value = "info" },
        .{ .name = "prefix", .value = "app.http" },
        .{ .name = "msg", .value = "redirect \"/a\" with 302\n\u{fffd}" },
    }, written);
}

test "each level of std.log gives its own, a scope joins the prefix, and .default adds nothing" {
    var output: Output = undefined;
    const plain: Adapter = .{ .config = .{ .level = .debug } };
    try testing.expectEqualStrings("level=error msg=a\n", Adapted(plain).write(.err, .default, null, &output, "a", .{}));
    try testing.expectEqualStrings("level=warn msg=b\n", Adapted(plain).write(.warn, .default, null, &output, "b", .{}));
    try testing.expectEqualStrings("level=info prefix=db msg=c\n", Adapted(plain).write(.info, .db, null, &output, "c", .{}));
    try testing.expectEqualStrings("level=debug prefix=db\n", Adapted(plain).write(.debug, .db, null, &output, "", .{}));
    const prefixed: Adapter = .{ .config = .{ .level = .debug }, .options = .{ .prefix = "app" } };
    try testing.expectEqualStrings("level=info prefix=app msg=d\n", Adapted(prefixed).write(.info, .default, null, &output, "d", .{}));
    try testing.expectEqualStrings("level=info prefix=app.db msg=e\n", Adapted(prefixed).write(.info, .db, null, &output, "e", .{}));
}

/// A prefix that leaves room for a dot and the scope `.abc` in `prefix_len_max` bytes.
const longest_prefix = fuzz_input.repeat("a", constants.prefix_len_max - ".abc".len);

test "a scope joins the prefix with a dot, up to prefix_len_max bytes" {
    try testing.expectEqualStrings("app.http", comptime std_log.prefix_of("app", .http));
    try testing.expectEqualStrings("http", comptime std_log.prefix_of("", .http));
    try testing.expectEqualStrings("app", comptime std_log.prefix_of("app", .default));
    try testing.expectEqualStrings("", comptime std_log.prefix_of("", .default));
    const longest = comptime std_log.prefix_of(longest_prefix, .abc);
    try testing.expectEqual(constants.prefix_len_max, longest.len);
    var output: Output = undefined;
    const long: Adapter = .{ .options = .{ .prefix = longest_prefix } };
    try testing.expectEqualStrings(
        "level=info prefix=" ++ longest_prefix ++ ".abc msg=a\n",
        Adapted(long).write(.info, .abc, null, &output, "a", .{}),
    );
}

test "a level that the logger or the build turns off writes no record" {
    var output: Output = undefined;
    const run_time: Adapter = .{ .config = .{ .level = .debug }, .options = .{ .level = .warn } };
    try testing.expectEqual(0, Adapted(run_time).write(.info, .default, null, &output, "a", .{}).len);
    try testing.expectEqualStrings("level=warn msg=b\n", Adapted(run_time).write(.warn, .default, null, &output, "b", .{}));
    const build: Adapter = .{ .config = .{ .level = .err } };
    try testing.expectEqual(0, Adapted(build).write(.warn, .default, null, &output, "c", .{}).len);
}

/// A message of this many bytes is longer than each record.
const long_len = constants.record_len_max + 1;

/// A message that each format writes in more bytes than it holds: each byte a control character.
const controls: [constants.record_len_max]u8 = @splat(0x01);

/// Requires that a message longer than `value_len_max` ends with the cut mark, and that one whose
/// escapes pass `record_len_max` goes out cut, in a record that fits, for `format`.
fn expect_cut(comptime format: logger.Format) !void {
    var output: Output = undefined;
    const long: [long_len]u8 = @splat('a');
    const kept: Adapter = .{ .config = .{ .format = format, .level = .debug } };
    const written = Adapted(kept).write(.info, .default, null, &output, "{s}", .{&long});
    const cut_text = long[0..constants.value_len_max_default] ++ constants.cut_mark;
    try testing.expect(std.mem.indexOf(u8, written, cut_text) != null);
    try testing.expect(std.mem.indexOf(u8, written, long[0 .. constants.value_len_max_default + 1]) == null);
    const wide: Adapter = .{ .config = .{ .format = format, .level = .debug }, .options = .{ .value_len_max = constants.record_len_max } };
    const escaped = Adapted(wide).write(.info, .default, null, &output, "{s}", .{&controls});
    try testing.expect(escaped.len > 0 and escaped.len <= constants.record_len_max);
    try testing.expectEqual('\n', escaped[escaped.len - 1]);
    try testing.expect(std.mem.indexOf(u8, escaped, constants.cut_mark) != null);
}

test "a message longer than the record goes out cut, with the cut mark at its end" {
    try expect_cut(.logfmt);
    try expect_cut(.json);
    try expect_cut(.text);
    var output: Output = undefined;
    const wide: Adapter = .{ .config = .{ .level = .debug }, .options = .{ .value_len_max = constants.record_len_max } };
    var parsed: parser.Parsed = undefined;
    try parser.parse(Adapted(wide).write(.info, .default, null, &output, "{s}", .{&controls}), &parsed);
    const message = parsed.slice()[1].value.?;
    try testing.expect(std.mem.endsWith(u8, message, constants.cut_mark));
    try testing.expect(std.mem.allEqual(u8, message[0 .. message.len - constants.cut_mark.len], 0x01));
}

test "the JSON and the text of a record of std.log" {
    var output: Output = undefined;
    const json_adapter: Adapter = .{ .config = .{ .format = .json, .level = .debug }, .clock = served_time };
    try testing.expectEqualStrings(
        "{\"time\":\"2026-12-06T17:04:05.123Z\",\"level\":\"warn\",\"prefix\":\"db\",\"msg\":\"a \\\"b\\\"\\n\"}\n",
        Adapted(json_adapter).write(.warn, .db, null, &output, "a {s}\n", .{"\"b\""}),
    );
    const text_adapter: Adapter = .{ .config = .{ .format = .text, .level = .debug }, .options = .{ .prefix = "app" } };
    try testing.expectEqualStrings(
        "WARN  app.db: a \"b\"\\n\n",
        Adapted(text_adapter).write(.warn, .db, null, &output, "a {s}\n", .{"\"b\""}),
    );
}

/// The storage of the ring of a test: the least that a ring takes.
const Storage = [constants.record_len_max]u8;

test "with a ring, a message goes into the ring, and the drain writes the record of the adapter with no ring" {
    var storage: Storage align(constants.record_align) = undefined;
    var ring: queue.Ring = undefined;
    ring.init(&storage);
    var output: Output = undefined;
    try testing.expectEqual(0, Adapted(clocked).write(.warn, .http, &ring, &output, "slow {d} ms", .{status_found}).len);
    try testing.expectEqual(0, Adapted(clocked).write(.info, .db, &ring, &output, "pool", .{}).len);
    // Each record keeps the prefix of its own scope.
    var direct: Output = undefined;
    const http = Adapted(clocked).write(.warn, .http, null, &output, "slow {d} ms", .{status_found});
    @memcpy(direct[0..http.len], http);
    const db = Adapted(clocked).write(.info, .db, null, &output, "pool", .{});
    @memcpy(direct[http.len..][0..db.len], db);
    try testing.expectEqualStrings(
        "time=2026-12-06T17:04:05.123Z level=info prefix=app.db msg=pool\n",
        direct[http.len..][0..db.len],
    );
    var buffer: Output = undefined;
    var drain = ring.drain(&buffer);
    try testing.expectEqualStrings(direct[0 .. http.len + db.len], drain.next().?);
    try testing.expectEqual(null, drain.next());
}

/// The records of the least storage that a ring with room for a short record and a long one
/// takes.
const records_of_two = 2;
const TwoRecordsStorage = [records_of_two * constants.record_len_max]u8;

test "the drain cuts a long record as the adapter with no ring does, each in an empty buffer" {
    var storage: TwoRecordsStorage align(constants.record_align) = undefined;
    var ring: queue.Ring = undefined;
    ring.init(&storage);
    const wide: Adapter = .{ .config = .{ .level = .debug }, .options = .{ .value_len_max = constants.record_len_max } };
    var output: Output = undefined;
    _ = Adapted(wide).write(.info, .default, &ring, &output, "a", .{});
    _ = Adapted(wide).write(.info, .default, &ring, &output, "{s}", .{controls[0 .. constants.record_len_max / 2]});
    const direct = Adapted(wide).write(.info, .default, null, &output, "{s}", .{controls[0 .. constants.record_len_max / 2]});
    var buffer: Output = undefined;
    var drain = ring.drain(&buffer);
    try testing.expectEqualStrings("level=info msg=a\n", drain.next().?);
    try testing.expectEqualStrings(direct, drain.next().?);
    try testing.expectEqual(null, drain.next());
}

/// The messages of `filler` that a test sends into a ring of `Storage`, which holds fewer.
const filler_count = 4;

test "a full ring drops a message, and the drain writes the count before the next record" {
    var storage: Storage align(constants.record_align) = undefined;
    var ring: queue.Ring = undefined;
    ring.init(&storage);
    const plain: Adapter = .{ .config = .{ .level = .debug } };
    var output: Output = undefined;
    const filler: [constants.value_len_max_default]u8 = @splat('a');
    for (0..filler_count) |_| _ = Adapted(plain).write(.info, .default, &ring, &output, "{s}", .{&filler});
    var buffer: Output = undefined;
    var drain = ring.drain(&buffer);
    const kept = std.mem.count(u8, drain.next().?, "\n");
    try testing.expect(kept > 0 and kept < filler_count);
    try testing.expectEqual(null, drain.next());
    _ = Adapted(plain).write(.info, .default, &ring, &output, "b", .{});
    var expected: Output = undefined;
    const text = try std.fmt.bufPrint(&expected, "level=warn msg=dropped records={d}\nlevel=info msg=b\n", .{filler_count - kept});
    drain = ring.drain(&buffer);
    try testing.expectEqualStrings(text, drain.next().?);
}
