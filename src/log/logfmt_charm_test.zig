//! The logfmt records of `src/log/testdata/`, which Charm's `log` v2.0.1 wrote, against the records
//! that stdx writes for the same calls (decision 94, **The checks**). A record of stdx equals
//! Charm's, or differs in one pair, as decision 94's **What stays different from Charm** lists.
//! Each difference holds both pairs as a vector.

const std = @import("std");
const testing = std.testing;
const codec = @import("codec");
const constants = @import("constants.zig");
const Logger = @import("logger.zig").Logger;
const mask = @import("mask.zig");
const record = @import("record.zig");
const testdata = @import("testdata_test.zig");

const Level = record.Level;
const Plain = Logger(.{ .level = .debug });

/// The time of each recorded record: 2026-12-06T17:04:05.123Z.
const recorded_milliseconds = 1_796_576_645_123;

/// The file that a recorded caller names, and the lines of its calls at `info` and at `error`.
/// A change to `tools/charm/main.go` that moves the calls changes these lines.
const charm_file = "tools/charm/main.go";
const info_line = 87;
const error_line = 91;

/// The numbers and the length of the recorded fields, as `tools/charm/main.go` gives them.
const worker = 3;
const status = 200;
const negative = -7;
const long_len = 64;
const second = 2;

/// A difference that decision 94 keeps: the pair that Charm writes, and the pair that stdx writes
/// in its place.
const Difference = struct {
    charm: []const u8,
    stdx: []const u8,
};

/// The time of logfmt stays RFC 3339 in UTC (decision 93).
const time_difference: Difference = .{
    .charm = "time=\"2026/12/06 17:04:05\"",
    .stdx = "time=2026-12-06T17:04:05.123Z",
};

/// No C1 control goes out raw (decision 91, **Values from the network**).
const c1_difference: Difference = .{ .charm = "s=\u{80}\u{9f}", .stdx = "s=\"\\u0080\\u009f\"" };

/// A call of a recorded case. The fields of the call and of `init_with` sit beside it.
const Case = struct {
    name: []const u8,
    level: Level = .info,
    message: []const u8 = "x",
    prefix: []const u8 = "",
    time: bool = false,
    caller_line: ?u32 = null,
    difference: ?Difference = null,
};

fn full(name: []const u8, level: Level, message: []const u8, line: u32) Case {
    return .{ .name = name, .level = level, .message = message, .prefix = "api", .time = true, .caller_line = line, .difference = time_difference };
}

/// Each case that stdx writes: the call, the fields of the call, and the fields of `init_with`.
const cases = .{
    .{ Case{ .name = "level-debug", .level = .debug, .message = "served" }, .{}, .{} },
    .{ Case{ .name = "level-info", .message = "served" }, .{}, .{} },
    .{ Case{ .name = "level-warn", .level = .warn, .message = "served" }, .{}, .{} },
    .{ Case{ .name = "level-error", .level = .err, .message = "served" }, .{}, .{} },
    .{ Case{ .name = "timestamp", .message = "served", .time = true, .difference = time_difference }, .{}, .{} },
    .{ Case{ .name = "caller", .message = "served", .caller_line = info_line }, .{}, .{} },
    .{ Case{ .name = "prefix", .message = "served", .prefix = "api" }, .{}, .{} },
    .{ Case{ .name = "prefix-space", .message = "served", .prefix = "a b" }, .{}, .{} },
    .{ Case{ .name = "prefix-escape", .message = "m", .prefix = "a\x1bb" }, .{}, .{} },
    .{ Case{ .name = "prefix-newline", .message = "m", .prefix = "a\nb" }, .{}, .{} },
    .{ full("full", .info, "served", info_line), .{ .worker = worker, .status = status, .path = "/a b" }, .{} },
    .{ full("full-error", .err, "no route", error_line), .{ .err = error.boom }, .{} },
    .{ Case{ .name = "with", .message = "served" }, .{ .status = status }, .{ .worker = worker } },
    .{ Case{ .name = "empty-info", .message = "" }, .{}, .{} },
    .{ Case{ .name = "message-space", .message = "request done" }, .{}, .{} },
    .{ Case{ .name = "message-empty", .message = "" }, .{ .a = 1 }, .{} },
    .{ Case{ .name = "message-quote", .message = "say \"hi\"" }, .{}, .{} },
    .{ Case{ .name = "bool" }, .{ .t = true, .f = false }, .{} },
    .{
        Case{ .name = "ints" },
        .{ .zero = 0, .neg = negative, .max = std.math.maxInt(i64), .umax = std.math.maxInt(u64), .min = std.math.minInt(i64) },
        .{},
    },
    .{ Case{ .name = "str-empty" }, .{ .s = "" }, .{} },
    .{ Case{ .name = "str-plain" }, .{ .s = "plain" }, .{} },
    .{ Case{ .name = "str-space" }, .{ .s = "a b" }, .{} },
    .{ Case{ .name = "str-quote" }, .{ .s = "say \"hi\"" }, .{} },
    .{ Case{ .name = "str-equals" }, .{ .s = "a=b" }, .{} },
    .{ Case{ .name = "str-backslash" }, .{ .s = "back\\slash" }, .{} },
    .{ Case{ .name = "str-tab" }, .{ .s = "tab\there" }, .{} },
    .{ Case{ .name = "str-newline" }, .{ .s = "line\nfeed" }, .{} },
    .{ Case{ .name = "str-multiline" }, .{ .s = "one\ntwo\nthree", .after = 1 }, .{} },
    .{ Case{ .name = "str-cr" }, .{ .s = "a\rb" }, .{} },
    .{ Case{ .name = "str-nul-esc" }, .{ .s = "\x00\x1b[31m" }, .{} },
    .{ Case{ .name = "str-del" }, .{ .s = "\x7f" }, .{} },
    .{ Case{ .name = "str-c1", .difference = c1_difference }, .{ .s = "\u{80}\u{9f}" }, .{} },
    .{ Case{ .name = "str-unicode" }, .{ .s = "é€😀" }, .{} },
    .{ Case{ .name = "str-invalid" }, .{ .s = "\xff\xfe" }, .{} },
    .{ Case{ .name = "str-html" }, .{ .s = "<a&b>" }, .{} },
    .{ Case{ .name = "str-long" }, .{ .s = "a" ** long_len }, .{} },
    .{ Case{ .name = "nil" }, .{ .n = null }, .{} },
    .{ Case{ .name = "error-value" }, .{ .err = error.@"a b" }, .{} },
    .{ Case{ .name = "duplicate-key" }, .{ .k = second }, .{ .k = 1 } },
};

/// A recorded case that stdx does not write, and why.
const Unwritten = struct {
    name: []const u8,
    reason: []const u8,
};

const unwritten = [_]Unwritten{
    .{ .name = "level-print", .reason = "a record with no level waits for `always` (design §8 step 46)" },
    .{ .name = "full-print", .reason = "a record with no level waits for `always` (design §8 step 46)" },
    .{ .name = "empty-print", .reason = "a record with no level waits for `always` (design §8 step 46)" },
    .{ .name = "message-newline", .reason = "a message with a control character is a compile error (decision 91)" },
    .{ .name = "float", .reason = "a float is a compile error (decision 91)" },
    .{ .name = "key-space", .reason = "a field name outside the grammar is a compile error (decision 91)" },
    .{ .name = "key-equals", .reason = "a field name outside the grammar is a compile error (decision 91)" },
    .{ .name = "key-reserved", .reason = "a name that a record writes itself is a compile error (decision 94)" },
    .{ .name = "odd-keyvals", .reason = "each field of a struct has a value (decision 91)" },
};

/// A recorded value that stdx writes in another form, as decision 94 keeps.
const value_differences = [_]struct { value: []const u8, difference: Difference }{
    .{ .value = "a\u{85}b", .difference = .{ .charm = "s=a\u{85}b", .stdx = "s=\"a\\u0085b\"" } },
};

/// Checks that `ours` is `charm` with the pair of `difference` in Charm's form replaced by stdx's.
fn expect_difference(charm: []const u8, ours: []const u8, difference: Difference) !void {
    try testing.expectEqual(1, std.mem.count(u8, charm, difference.charm));
    var expected: [constants.record_len_max]u8 = undefined;
    const expected_len = std.mem.replacementSize(u8, charm, difference.charm, difference.stdx);
    _ = std.mem.replace(u8, charm, difference.charm, difference.stdx, expected[0..expected_len]);
    try testing.expectEqualStrings(expected[0..expected_len], ours);
    try testing.expect(std.mem.indexOf(u8, ours, difference.stdx) != null);
}

fn location(line: u32) std.builtin.SourceLocation {
    return .{ .module = "charm", .file = charm_file, .fn_name = "emit", .line = line, .column = 1 };
}

fn expect_case(comptime case: Case, fields: anytype, context: anytype) !void {
    var root: Plain = undefined;
    root.init(&.{ .prefix = case.prefix });
    var logger: Plain = undefined;
    try logger.init_with(&root, context);
    const stamp: record.Stamp = .{
        .time = if (case.time) .{ .unix_milliseconds = recorded_milliseconds } else null,
        .caller = if (case.caller_line) |line| location(line) else null,
    };
    var output: [constants.record_len_max]u8 = undefined;
    const ours = try logger.format(case.level, &output, &stamp, case.message, fields);
    var charm_buffer: [constants.record_len_max]u8 = undefined;
    const charm = try testdata.record("logfmt", "notty", case.name, &charm_buffer);
    const difference = case.difference orelse return testing.expectEqualStrings(charm, ours);
    try expect_difference(charm, ours, difference);
}

test "each logfmt record of Charm's that stdx writes is Charm's bytes, or a kept difference" {
    inline for (cases) |case| try expect_case(case[0], case[1], case[2]);
}

/// Whether `name` is the name of a case of `cases` or of `unwritten`.
fn is_listed(name: []const u8) bool {
    inline for (cases) |case| {
        if (std.mem.eql(u8, case[0].name, name)) return true;
    }
    for (unwritten) |each| {
        if (std.mem.eql(u8, each.name, name)) return true;
    }
    return false;
}

test "each recorded case is written or listed with its reason, and logfmt has no colors" {
    var rows = std.mem.splitScalar(u8, testdata.records, '\n');
    var listed: usize = 0;
    while (rows.next()) |row| {
        var cells: [testdata.columns_max][]const u8 = undefined;
        if (row.len == 0) continue;
        const row_columns = try testdata.columns(row, &cells);
        if (!std.mem.eql(u8, row_columns[testdata.format_column], "logfmt")) continue;
        if (!std.mem.eql(u8, row_columns[testdata.profile_column], "notty")) continue;
        const name = row_columns[testdata.case_column];
        try testing.expect(is_listed(name));
        listed += 1;
        // Charm writes the same logfmt in each color profile.
        var notty: [constants.record_len_max]u8 = undefined;
        var true_color: [constants.record_len_max]u8 = undefined;
        try testing.expectEqualStrings(
            try testdata.record("logfmt", "notty", name, &notty),
            try testdata.record("logfmt", "truecolor", name, &true_color),
        );
    }
    try testing.expectEqual(cases.len + unwritten.len, listed);
}

test "each recorded value is Charm's bytes in logfmt, or a kept difference" {
    var rows = std.mem.splitScalar(u8, testdata.values, '\n');
    var differences: usize = 0;
    while (rows.next()) |row| {
        if (row.len == 0) continue;
        var cells: [testdata.columns_max][]const u8 = undefined;
        const row_columns = try testdata.columns(row, &cells);
        var value_buffer: [constants.record_len_max]u8 = undefined;
        const value = try testdata.unquote(row_columns[testdata.value_column], &value_buffer);
        var charm_buffer: [constants.record_len_max]u8 = undefined;
        const charm = try testdata.unquote(row_columns[testdata.logfmt_column], &charm_buffer);
        var output: [constants.record_len_max]u8 = undefined;
        var writer: codec.Writer = .init(&output);
        try record.write_fields(&writer, &.{}, &mask.no_keyed_hash, .{ .s = value }, constants.value_len_max_default);
        try writer.write_octet('\n');
        // `write_fields` puts a space before each pair, and Charm's record holds the pair alone.
        const ours = writer.written()[1..];
        differences += try expect_value(value, charm, ours);
    }
    try testing.expectEqual(value_differences.len, differences);
}

/// Checks the record of one value, and returns 1 when it is one of `value_differences`.
fn expect_value(value: []const u8, charm: []const u8, ours: []const u8) !usize {
    for (value_differences) |each| {
        if (!std.mem.eql(u8, each.value, value)) continue;
        try expect_difference(charm, ours, each.difference);
        return 1;
    }
    try testing.expectEqualStrings(charm, ours);
    return 0;
}

test "a value longer than value_len_max is cut, where Charm writes it whole" {
    var logger: Plain = undefined;
    logger.init(&.{ .value_len_max = 32 });
    var output: [constants.record_len_max]u8 = undefined;
    const ours = try logger.format(.info, &output, &.{}, "x", .{ .s = "a" ** long_len });
    var charm_buffer: [constants.record_len_max]u8 = undefined;
    const charm = try testdata.record("logfmt", "notty", "str-long", &charm_buffer);
    try expect_difference(charm, ours, .{ .charm = "s=" ++ "a" ** long_len, .stdx = "s=" ++ "a" ** 32 ++ "..." });
}

test "each unwritten case has its row" {
    var buffer: [constants.record_len_max]u8 = undefined;
    for (unwritten) |each| {
        try testing.expect(each.reason.len > 0);
        _ = try testdata.record("logfmt", "notty", each.name, &buffer);
    }
}
