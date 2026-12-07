//! The tests of a capture into a ring and its drain (ring.zig, capture.zig, logger.zig): the drain
//! writes each record as `format` writes it, in order. A full ring drops a record and counts it,
//! and the drain writes the count before the next record (decision 91, **Capture and drain**).

const std = @import("std");
const testing = std.testing;
const json = @import("json");
const constants = @import("constants.zig");
const ring_module = @import("ring.zig");
const Ring = ring_module.Ring;
const LevelCell = @import("logger.zig").LevelCell;
const Logger = @import("logger.zig").Logger;
const Format = @import("logger.zig").Format;
const Stamp = @import("logger.zig").Stamp;
const Hex = @import("value.zig").Hex;

/// The storage of each ring of a test: the least that a ring takes.
const Storage = [constants.record_len_max]u8;

/// The room of the records of a test: four of the least buffer of a drain.
const buffers_per_test = 4;
const buffer_len = buffers_per_test * constants.record_len_max;

/// The `value_len_max` of the records of `each_record`, which cuts a string, a `Hex` and a list.
const each_value_len_max = 8;

/// The rounds of `each_record` into a ring of `Storage`, which pass the end of the storage.
const rounds = 16;

/// A field of the comptime, which a capture keeps no byte of.
const status_ok = 200;

/// The digits of the fraction of a `json.Decimal` of `each_record`, whose fraction is a round.
const fraction_digits = 2;

/// The time of each record of `each_record`: 2026-12-06T17:04:05.123Z.
const served_milliseconds = 1_796_576_645_123;

/// The worker of the context of `each_record`.
const worker: u32 = 3;

/// An error that a field may hold.
const Refusal = error{Refused};

const Color = enum { red, green };

/// The records of `logger`, a value of each kind each, at each level. With `each_value_len_max`,
/// a string, a `Hex` and a list are cut.
fn each_record(logger: anytype, path: Path, stamp: *const Stamp, number: u32) void {
    const long: []const u8 = "abcdefghij";
    const items = [_][]const u8{ "a b", "", "null", "€€€" };
    const odd = number & 1 == 1;
    const optional: ?[]const u8 = if (odd) long else null;
    const failure: anyerror = if (odd) error.Other else Refusal.Refused;
    const color: Color = if (odd) .green else .red;
    const decimal: json.Decimal = .{ .integer = number, .fraction = number, .fraction_digits = fraction_digits };
    path.write(logger, .always, stamp, "always", .{ .count = number });
    path.write(logger, .err, stamp, "a b", .{ .failure = failure, .color = color });
    path.write(logger, .warn, stamp, "", .{ .text = long, .hex = Hex{ .bytes = long }, .list = &items, .card = long });
    path.write(logger, .info, stamp, "served", .{ .optional = optional, .signed = -@as(i64, number), .status = status_ok, .path = "/a b" });
    path.write(logger, .debug, stamp, "debug", .{ .decimal = decimal, .flag = odd, .none = null });
}

/// The two paths of a record: the direct path into `Path.output`, and a capture.
const Path = union(enum) {
    direct: *std.ArrayList(u8),
    capture,

    fn write(path: Path, logger: anytype, comptime level: @import("logger.zig").Level, stamp: *const Stamp, comptime message: []const u8, fields: anytype) void {
        switch (path) {
            .direct => |output| {
                const record = logger.format(level, output.unusedCapacitySlice(), stamp, message, fields) catch unreachable;
                output.items.len += record.len;
            },
            .capture => switch (level) {
                .always => logger.always(stamp, message, fields),
                .err => logger.err(stamp, message, fields),
                .warn => logger.warn(stamp, message, fields),
                .info => logger.info(stamp, message, fields),
                .debug => logger.debug(stamp, message, fields),
            },
        }
    }
};

/// The records that the first call of `next` gives.
fn first_records(ring: *Ring, buffer: []u8) []const u8 {
    var drain = ring.drain(buffer);
    return drain.next().?;
}

/// Each record that `drain` gives, one after the other. Each call of `next` gives one record or
/// more, so a drain that makes more calls than the ring holds records fails.
fn drain_all(ring: *Ring, buffer: []u8, output: *std.ArrayList(u8)) !void {
    var drain = ring.drain(buffer);
    const calls_max = ring.consumer.storage.len / ring_module.header_len + 1;
    for (0..calls_max) |_| {
        const bytes = drain.next() orelse return;
        output.appendSliceAssumeCapacity(bytes);
    }
    return error.TestDrainEndless;
}

fn expect_drained_as_direct(comptime format: Format) !void {
    const Tested = Logger(.{ .format = format, .level = .debug, .masks = &.{.{ .name = "card", .mask = .redact }} });
    var storage: Storage align(constants.record_align) = undefined;
    var ring: Ring = undefined;
    ring.init(&storage);
    // The root has no ring, and its child captures into its own.
    var root: Tested = undefined;
    root.init(null, &.{ .prefix = "api", .value_len_max = each_value_len_max, .color_profile = .ansi256 });
    var child: Tested = undefined;
    try child.init_with(&root, &ring, .{ .worker = worker, .hosts = &[_][]const u8{ "a", "b" }, .card = "4111" });
    const stamp: Stamp = .{ .time = .{ .unix_milliseconds = served_milliseconds }, .caller = @src() };
    var direct_bytes: [buffer_len]u8 = undefined;
    var direct: std.ArrayList(u8) = .initBuffer(&direct_bytes);
    var drained_bytes: [buffer_len]u8 = undefined;
    var drained: std.ArrayList(u8) = .initBuffer(&drained_bytes);
    var buffer: [constants.record_len_max]u8 = undefined;
    // Rounds of records that pass the end of the storage, each round drained after it.
    for (0..rounds) |round| {
        each_record(&child, .{ .direct = &direct }, &stamp, @intCast(round));
        each_record(&child, .capture, &stamp, @intCast(round));
        try drain_all(&ring, &buffer, &drained);
        try testing.expectEqualStrings(direct.items, drained.items);
        direct.clearRetainingCapacity();
        drained.clearRetainingCapacity();
    }
    try testing.expectEqual(0, ring.producer.dropped);
}

test "a drain writes each captured record as format writes it, in each format" {
    try expect_drained_as_direct(.logfmt);
    try expect_drained_as_direct(.json);
    try expect_drained_as_direct(.json_sequence);
    try expect_drained_as_direct(.text);
}

const Plain = Logger(.{ .level = .debug });

/// A logger of `Plain` whose captures go into `ring`.
fn plain_logger(logger: *Plain, ring: *Ring, value_len_max: u32) void {
    logger.init(ring, &.{ .prefix = "api", .value_len_max = value_len_max });
}

test "a full ring drops each record and counts it, and the drain writes the count first" {
    var storage: Storage align(constants.record_align) = undefined;
    var ring: Ring = undefined;
    ring.init(&storage);
    var logger: Plain = undefined;
    plain_logger(&logger, &ring, constants.value_len_max_default);
    var taken: usize = 0;
    // Each record takes the header and 16 bytes or more, so the ring fills before this many.
    for (0..storage.len / ring_module.header_len + 1) |index| {
        logger.info(&.{}, "x", .{ .index = index });
        if (ring.producer.dropped > 0) break;
        taken += 1;
    }
    try testing.expectEqual(1, ring.producer.dropped);
    logger.info(&.{}, "x", .{ .index = @as(usize, 99) });
    logger.info(&.{ .time = .{ .unix_milliseconds = 0 } }, "x", .{ .index = @as(usize, 99) });
    try testing.expectEqual(3, ring.producer.dropped);
    var buffer: [buffer_len]u8 = undefined;
    var drain = ring.drain(&buffer);
    const first = drain.next().?;
    try testing.expectEqual(taken, std.mem.count(u8, first, "\n"));
    try testing.expectEqual(null, drain.next());
    // The next record that the ring takes carries the count, and the drain writes it first, at the
    // time of that record.
    logger.info(&.{ .time = .{ .unix_milliseconds = 0 } }, "x", .{ .index = @as(usize, 7) });
    try testing.expectEqual(0, ring.producer.dropped);
    drain = ring.drain(&buffer);
    try testing.expectEqualStrings(
        "time=1970-01-01T00:00:00.000Z level=warn prefix=api msg=dropped records=3\n" ++
            "time=1970-01-01T00:00:00.000Z level=info prefix=api msg=x index=7\n",
        drain.next().?,
    );
    try testing.expectEqual(null, drain.next());
}

test "a record longer than the ring drops, and a record longer than the buffer drops in the drain" {
    var storage: [2 * constants.record_len_max]u8 align(constants.record_align) = undefined;
    var ring: Ring = undefined;
    ring.init(&storage);
    var logger: Plain = undefined;
    plain_logger(&logger, &ring, constants.record_len_max);
    // Values of the run time: a capture copies no field of the comptime.
    var long: [constants.record_len_max]u8 = @splat('a');
    _ = &long;
    logger.info(&.{}, "x", .{ .a = @as([]const u8, &long), .b = @as([]const u8, &long) });
    try testing.expectEqual(1, ring.producer.dropped);
    // Each control byte goes out as four, so this record is longer than the buffer.
    var controls: [constants.record_len_max / 2]u8 = @splat(1);
    _ = &controls;
    logger.info(&.{}, "x", .{ .a = @as([]const u8, &controls) });
    logger.info(&.{}, "x", .{ .a = 1 });
    var buffer: [constants.record_len_max]u8 = undefined;
    var drain = ring.drain(&buffer);
    try testing.expectEqualStrings("level=warn prefix=api msg=dropped records=1\n", drain.next().?);
    try testing.expectEqualStrings("level=warn prefix=api msg=dropped records=1\nlevel=info prefix=api msg=x a=1\n", drain.next().?);
    try testing.expectEqual(null, drain.next());
}

test "each call of next gives the whole records that fit, and the next call the rest" {
    var storage: [8 * constants.record_len_max]u8 align(constants.record_align) = undefined;
    var ring: Ring = undefined;
    ring.init(&storage);
    var logger: Plain = undefined;
    plain_logger(&logger, &ring, constants.value_len_max_default);
    var text: [100]u8 = @splat('t');
    _ = &text;
    const records_count = 100;
    for (0..records_count) |index| logger.info(&.{}, "x", .{ .index = index, .text = @as([]const u8, &text) });
    var buffer: [constants.record_len_max]u8 = undefined;
    var drain = ring.drain(&buffer);
    var records: usize = 0;
    var calls: usize = 0;
    // Each call gives one record or more.
    for (0..records_count + 1) |_| {
        const bytes = drain.next() orelse break;
        try testing.expectEqual('\n', bytes[bytes.len - 1]);
        records += std.mem.count(u8, bytes, "\n");
        calls += 1;
    } else return error.TestDrainEndless;
    try testing.expectEqual(records_count, records);
    try testing.expect(calls > 1);
    // A drain takes no record that the producer wrote after it began.
    drain = ring.drain(&buffer);
    logger.info(&.{}, "x", .{});
    try testing.expectEqual(null, drain.next());
    try testing.expectEqualStrings("level=info prefix=api msg=x\n", first_records(&ring, &buffer));
}

test "records that fill the storage exactly each fit, and the next one drops" {
    var storage: Storage align(constants.record_align) = undefined;
    var ring: Ring = undefined;
    ring.init(&storage);
    var logger: Logger(.{ .level = .info }) = undefined;
    logger.init(&ring, &.{});
    // A header and two fields of 8 bytes: a record of 128 bytes, which the storage holds 32 times.
    var number: u64 = 0;
    _ = &number;
    const fields = .{ .a = number, .b = number };
    const record_len = ring_module.header_len + 2 * @sizeOf(u64);
    try testing.expectEqual(0, storage.len % record_len);
    for (0..storage.len / record_len) |_| logger.info(&.{}, "", fields);
    try testing.expectEqual(storage.len, ring.producer.index.load(.monotonic));
    try testing.expectEqual(0, ring.producer.dropped);
    logger.info(&.{}, "", fields);
    try testing.expectEqual(1, ring.producer.dropped);
}

test "the drain skips the bytes that a record left at the end of the storage, and no old record" {
    var storage: Storage align(constants.record_align) = undefined;
    var ring: Ring = undefined;
    ring.init(&storage);
    var logger: Logger(.{ .level = .info }) = undefined;
    logger.init(&ring, &.{});
    // A header and two fields of 8 bytes: a record of 128 bytes, which the storage holds 32 times.
    const record_len = ring_module.header_len + 2 * @sizeOf(u64);
    const records_per_lap = storage.len / record_len;
    var buffer: [constants.record_len_max]u8 = undefined;
    var drained: [buffers_per_test * constants.record_len_max]u8 = undefined;
    var output: std.ArrayList(u8) = .initBuffer(&drained);
    // The first lap fills the storage, and the second lap stops one record before its end.
    for (0..2 * records_per_lap - 1) |index| {
        logger.info(&.{}, "", .{ .a = index, .b = index });
        if (index == records_per_lap - 1) try drain_all(&ring, &buffer, &output);
    }
    try drain_all(&ring, &buffer, &output);
    try testing.expectEqual(2 * records_per_lap - 1, std.mem.count(u8, output.items, "\n"));
    // A record of 136 bytes does not fit the 128 bytes at the end, which still hold the last
    // record of the first lap.
    var next: usize = 2 * records_per_lap;
    _ = &next;
    logger.info(&.{}, "", .{ .a = next, .b = next, .c = next });
    try testing.expectEqual(0, ring.producer.dropped);
    try testing.expectEqualStrings("level=info a=64 b=64 c=64\n", first_records(&ring, &buffer));
}

test "the count of dropped records goes out whatever the masks name" {
    var storage: Storage align(constants.record_align) = undefined;
    var ring: Ring = undefined;
    ring.init(&storage);
    var logger: Logger(.{ .level = .info, .masks = &.{.{ .name = "records", .mask = .redact }} }) = undefined;
    logger.init(&ring, &.{});
    ring.producer.dropped = 5;
    logger.info(&.{}, "x", .{});
    var buffer: [constants.record_len_max]u8 = undefined;
    try testing.expectEqualStrings("level=warn msg=dropped records=5\nlevel=info msg=x\n", first_records(&ring, &buffer));
}

test "a child whose context does not fit captures into its own ring" {
    var storage: Storage align(constants.record_align) = undefined;
    var ring: Ring = undefined;
    ring.init(&storage);
    var root: Plain = undefined;
    root.init(null, &.{ .prefix = "api" });
    var child: Plain = undefined;
    const long: [constants.context_len_max]u8 = @splat('a');
    try testing.expectError(error.NoSpaceLeft, child.init_with(&root, &ring, .{ .long = @as([]const u8, &long) }));
    child.info(&.{}, "x", .{});
    var buffer: [constants.record_len_max]u8 = undefined;
    try testing.expectEqualStrings("level=info prefix=api msg=x\n", first_records(&ring, &buffer));
}

test "a level that is off captures nothing" {
    var storage: Storage align(constants.record_align) = undefined;
    var ring: Ring = undefined;
    ring.init(&storage);
    var cell: LevelCell = undefined;
    cell.init(.warn);
    var logger: Logger(.{ .level = .info }) = undefined;
    logger.init(&ring, &.{ .level_cell = &cell });
    logger.debug(&.{}, "x", .{});
    logger.info(&.{}, "x", .{});
    try testing.expectEqual(0, ring.producer.index.load(.monotonic));
    cell.set(.info);
    logger.info(&.{}, "x", .{});
    var buffer: [constants.record_len_max]u8 = undefined;
    try testing.expectEqualStrings("level=info msg=x\n", first_records(&ring, &buffer));
}

test "a capture of a redacted field keeps the same bytes for each value" {
    var storage: Storage align(constants.record_align) = undefined;
    var ring: Ring = undefined;
    ring.init(&storage);
    var logger: Logger(.{ .level = .info, .masks = &.{.{ .name = "card", .mask = .redact }} }) = undefined;
    logger.init(&ring, &.{});
    var card: [640]u8 = @splat('4');
    _ = &card;
    logger.info(&.{}, "x", .{ .card = @as([]const u8, card[0..16]) });
    const short = ring.producer.index.load(.monotonic);
    logger.info(&.{}, "x", .{ .card = @as([]const u8, &card) });
    try testing.expectEqual(2 * short, ring.producer.index.load(.monotonic));
    try testing.expectEqual(ring_module.header_len, short);
    var buffer: [constants.record_len_max]u8 = undefined;
    try testing.expectEqualStrings("level=info msg=x card=[redacted]\nlevel=info msg=x card=[redacted]\n", first_records(&ring, &buffer));
}

test "the record of dropped records fits the least buffer, in the longest form it takes" {
    const Text = Logger(.{ .format = .text, .level = .info, .time_layout = .rfc3339 });
    var storage: Storage align(constants.record_align) = undefined;
    var ring: Ring = undefined;
    ring.init(&storage);
    // A prefix whose each byte goes out as an escape, and a context that fills its bytes.
    const prefix: [constants.prefix_len_max]u8 = @splat(1);
    var root: Text = undefined;
    root.init(&ring, &.{ .prefix = &prefix, .color_profile = .true_color, .value_len_max = constants.context_len_max });
    var logger: Text = undefined;
    const context: [constants.context_len_max]u8 = @splat('c');
    // The longest context that fits.
    for (0..context.len) |shorter| {
        if (logger.init_with(&root, &ring, .{ .c = @as([]const u8, context[0 .. context.len - shorter]) })) |_| break else |_| {}
    }
    try testing.expect(logger.context_len > constants.context_len_max - constants.prefix_len_max);
    ring.producer.dropped = std.math.maxInt(u64);
    logger.info(&.{ .time = .{ .unix_milliseconds = constants.unix_milliseconds_min } }, "", .{});
    var buffer: [constants.record_len_max]u8 = undefined;
    var drain = ring.drain(&buffer);
    const dropped = drain.next().?;
    try testing.expect(std.mem.indexOf(u8, dropped, "18446744073709551615") != null);
    try testing.expect(dropped.len < constants.record_len_max / 2);
}
