//! The calls of `src/log/testdata/`, which Charm's `log` v2.0.1 recorded, as stdx makes them, and
//! the checks that each format's test runs over them (decision 94, **The checks**). A record of
//! stdx equals Charm's, or differs in one pair, as decision 94's **What stays different from
//! Charm** lists. Each difference holds both forms of the pair as a vector, in each format.

const std = @import("std");
const testing = std.testing;
const platform = @import("platform");
const constants = @import("constants.zig");
const record = @import("record.zig");
const testdata = @import("testdata_test.zig");

const Level = record.Level;

/// A format that Charm recorded, by the name of its column in `src/log/testdata/`.
pub const Format = enum { logfmt, json };

/// The time of each recorded record: 2026-12-06T17:04:05.123Z.
const recorded_milliseconds = 1_796_576_645_123;

/// The file that a recorded caller names, and the lines of its calls at `info`, at `error`, and
/// of `Print`, which writes a record at `always`. A change to `tools/charm/main.go` that moves the
/// calls changes these lines.
const charm_file = "tools/charm/main.go";
const info_line = 87;
const error_line = 91;
const print_line = 93;

/// The numbers and the length of the recorded fields, as `tools/charm/main.go` gives them.
const worker = 3;
const status = 200;
const negative = -7;
pub const long_len = 64;
const second = 2;

/// The bytes of a string that the test of the cut keeps.
pub const cut_value_len_max = 32;

/// A difference that decision 94 keeps: the pair that Charm writes, and the pair that stdx writes
/// in its place.
pub const Difference = struct {
    charm: []const u8,
    stdx: []const u8,
};

/// The differences of one case, in each format.
pub const Differences = struct {
    logfmt: ?Difference = null,
    json: ?Difference = null,

    fn of(differences: Differences, comptime format: Format) ?Difference {
        return @field(differences, @tagName(format));
    }
};

/// The time of logfmt and JSON stays RFC 3339 in UTC (decision 93).
const time_differences: Differences = .{
    .logfmt = .{ .charm = "time=\"2026/12/06 17:04:05\"", .stdx = "time=2026-12-06T17:04:05.123Z" },
    .json = .{ .charm = "\"time\":\"2026/12/06 17:04:05\"", .stdx = "\"time\":\"2026-12-06T17:04:05.123Z\"" },
};

/// No C1 control and no DEL goes out raw (decisions 91 and 94). Charm's logfmt escapes DEL too,
/// and its JSON does not.
const c1_differences: Differences = .{
    .logfmt = .{ .charm = "s=\u{80}\u{9f}", .stdx = "s=\"\\u0080\\u009f\"" },
    .json = .{ .charm = "\"s\":\"\u{80}\u{9f}\"", .stdx = "\"s\":\"\\u0080\\u009f\"" },
};
const del_differences: Differences = .{
    .json = .{ .charm = "\"s\":\"\x7f\"", .stdx = "\"s\":\"\\u007f\"" },
};

/// A call of a recorded case. The fields of the call and of `init_with` sit beside it.
pub const Case = struct {
    name: []const u8,
    level: Level = .info,
    message: []const u8 = "x",
    prefix: []const u8 = "",
    time: bool = false,
    caller_line: ?u32 = null,
    differences: Differences = .{},
};

fn full(name: []const u8, level: Level, message: []const u8, line: u32) Case {
    return .{ .name = name, .level = level, .message = message, .prefix = "api", .time = true, .caller_line = line, .differences = time_differences };
}

/// Each case that stdx writes: the call, the fields of the call, and the fields of `init_with`.
pub const cases = .{
    .{ Case{ .name = "level-debug", .level = .debug, .message = "served" }, .{}, .{} },
    .{ Case{ .name = "level-info", .message = "served" }, .{}, .{} },
    .{ Case{ .name = "level-warn", .level = .warn, .message = "served" }, .{}, .{} },
    .{ Case{ .name = "level-error", .level = .err, .message = "served" }, .{}, .{} },
    .{ Case{ .name = "level-print", .level = .always, .message = "served" }, .{}, .{} },
    .{ Case{ .name = "timestamp", .message = "served", .time = true, .differences = time_differences }, .{}, .{} },
    .{ Case{ .name = "caller", .message = "served", .caller_line = info_line }, .{}, .{} },
    .{ Case{ .name = "prefix", .message = "served", .prefix = "api" }, .{}, .{} },
    .{ Case{ .name = "prefix-space", .message = "served", .prefix = "a b" }, .{}, .{} },
    .{ Case{ .name = "prefix-escape", .message = "m", .prefix = "a\x1bb" }, .{}, .{} },
    .{ Case{ .name = "prefix-newline", .message = "m", .prefix = "a\nb" }, .{}, .{} },
    .{ full("full", .info, "served", info_line), .{ .worker = worker, .status = status, .path = "/a b" }, .{} },
    .{ full("full-print", .always, "served", print_line), .{ .status = status }, .{} },
    .{ full("full-error", .err, "no route", error_line), .{ .err = error.boom }, .{} },
    .{ Case{ .name = "with", .message = "served" }, .{ .status = status }, .{ .worker = worker } },
    .{ Case{ .name = "empty-info", .message = "" }, .{}, .{} },
    .{ Case{ .name = "empty-print", .level = .always, .message = "" }, .{}, .{} },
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
    .{ Case{ .name = "str-del", .differences = del_differences }, .{ .s = "\x7f" }, .{} },
    .{ Case{ .name = "str-c1", .differences = c1_differences }, .{ .s = "\u{80}\u{9f}" }, .{} },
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
    .{ .name = "message-newline", .reason = "a message with a control character is a compile error (decision 91)" },
    .{ .name = "float", .reason = "a float is a compile error (decision 91)" },
    .{ .name = "key-space", .reason = "a field name outside the grammar is a compile error (decision 91)" },
    .{ .name = "key-equals", .reason = "a field name outside the grammar is a compile error (decision 91)" },
    .{ .name = "key-reserved", .reason = "a name that a record writes itself is a compile error (decision 94)" },
    .{ .name = "odd-keyvals", .reason = "each field of a struct has a value (decision 91)" },
};

/// A recorded value that stdx writes in another form, as decision 94 keeps.
const value_differences = [_]struct { value: []const u8, differences: Differences }{
    .{ .value = "a\x7fb", .differences = .{ .json = .{ .charm = "\"s\":\"a\x7fb\"", .stdx = "\"s\":\"a\\u007fb\"" } } },
    .{ .value = "a\u{85}b", .differences = .{
        .logfmt = .{ .charm = "s=a\u{85}b", .stdx = "s=\"a\\u0085b\"" },
        .json = .{ .charm = "\"s\":\"a\u{85}b\"", .stdx = "\"s\":\"a\\u0085b\"" },
    } },
};

/// Checks that `ours` is `charm` with the pair of `difference` in Charm's form replaced by stdx's.
pub fn expect_difference(charm: []const u8, ours: []const u8, difference: Difference) !void {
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

/// Writes the record of `case` into `output` with a logger of type `L`, and returns it.
pub fn format_case(comptime L: type, comptime case: Case, fields: anytype, context: anytype, output: []u8) ![]const u8 {
    var root: L = undefined;
    root.init(&.{ .prefix = case.prefix, .features = platform.CpuFeatures.detect() });
    var logger: L = undefined;
    try logger.init_with(&root, context);
    const stamp: record.Stamp = .{
        .time = if (case.time) .{ .unix_milliseconds = recorded_milliseconds } else null,
        .caller = if (case.caller_line) |line| location(line) else null,
    };
    return logger.format(case.level, output, &stamp, case.message, fields);
}

/// Checks that `ours`, the record of `case` in `format`, is Charm's, or Charm's with the kept
/// difference, and returns Charm's record, in `charm_buffer`.
pub fn expect_case(comptime format: Format, comptime case: Case, ours: []const u8, charm_buffer: []u8) ![]const u8 {
    const charm = try testdata.record(@tagName(format), "notty", case.name, charm_buffer);
    if (case.differences.of(format)) |difference| {
        try expect_difference(charm, ours, difference);
    } else {
        try testing.expectEqualStrings(charm, ours);
    }
    return charm;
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

/// Checks that each case recorded in `format` is a case of `cases` or of `unwritten`, and that
/// Charm wrote it with the same bytes in each color profile.
pub fn expect_listed(comptime format: Format) !void {
    var rows = std.mem.splitScalar(u8, testdata.records, '\n');
    var listed: usize = 0;
    while (rows.next()) |row| {
        var cells: [testdata.columns_max][]const u8 = undefined;
        if (row.len == 0) continue;
        const row_columns = try testdata.columns(row, &cells);
        if (!std.mem.eql(u8, row_columns[testdata.format_column], @tagName(format))) continue;
        if (!std.mem.eql(u8, row_columns[testdata.profile_column], "notty")) continue;
        const name = row_columns[testdata.case_column];
        try testing.expect(is_listed(name));
        listed += 1;
        var notty: [constants.record_len_max]u8 = undefined;
        var true_color: [constants.record_len_max]u8 = undefined;
        try testing.expectEqualStrings(
            try testdata.record(@tagName(format), "notty", name, &notty),
            try testdata.record(@tagName(format), "truecolor", name, &true_color),
        );
    }
    try testing.expectEqual(cases.len + unwritten.len, listed);
}

/// Checks the record of each recorded value in `format`, written by a logger of type `L`.
pub fn expect_values(comptime L: type, comptime format: Format, comptime column: usize) !void {
    // Charm recorded each value through `Print`, so each record here is at `always`.
    var logger: L = undefined;
    logger.init(&.{ .features = platform.CpuFeatures.detect() });
    var rows = std.mem.splitScalar(u8, testdata.values, '\n');
    var differences: usize = 0;
    while (rows.next()) |row| {
        if (row.len == 0) continue;
        var cells: [testdata.columns_max][]const u8 = undefined;
        const row_columns = try testdata.columns(row, &cells);
        var value_buffer: [constants.record_len_max]u8 = undefined;
        const value = try testdata.unquote(row_columns[testdata.value_column], &value_buffer);
        var charm_buffer: [constants.record_len_max]u8 = undefined;
        const charm = try testdata.unquote(row_columns[column], &charm_buffer);
        var output: [constants.record_len_max]u8 = undefined;
        const ours = try logger.format(.always, &output, &.{}, "", .{ .s = value });
        differences += try expect_value(format, value, charm, ours);
    }
    try testing.expectEqual(value_difference_count(format), differences);
}

/// Checks the record of one value, and returns 1 when it is one of `value_differences`.
fn expect_value(comptime format: Format, value: []const u8, charm: []const u8, ours: []const u8) !usize {
    for (value_differences) |each| {
        if (!std.mem.eql(u8, each.value, value)) continue;
        const difference = each.differences.of(format) orelse break;
        try expect_difference(charm, ours, difference);
        return 1;
    }
    try testing.expectEqualStrings(charm, ours);
    return 0;
}

fn value_difference_count(comptime format: Format) usize {
    var count: usize = 0;
    for (value_differences) |each| count += @intFromBool(each.differences.of(format) != null);
    return count;
}

/// Checks a value of `long_len` bytes, which a logger of type `L` cuts at `cut_value_len_max`
/// bytes and Charm writes whole.
pub fn expect_cut(comptime L: type, comptime format: Format, difference: Difference) !void {
    var logger: L = undefined;
    logger.init(&.{ .value_len_max = cut_value_len_max, .features = platform.CpuFeatures.detect() });
    var output: [constants.record_len_max]u8 = undefined;
    const ours = try logger.format(.info, &output, &.{}, "x", .{ .s = "a" ** long_len });
    var charm_buffer: [constants.record_len_max]u8 = undefined;
    const charm = try testdata.record(@tagName(format), "notty", "str-long", &charm_buffer);
    try expect_difference(charm, ours, difference);
}

test "each unwritten case has its row in each format, and its reason" {
    var buffer: [constants.record_len_max]u8 = undefined;
    for (unwritten) |each| {
        try testing.expect(each.reason.len > 0);
        inline for (comptime std.enums.values(Format)) |format| {
            _ = try testdata.record(@tagName(format), "notty", each.name, &buffer);
        }
    }
}

test "the two formats keep the value differences that decision 94 lists" {
    try testing.expectEqual(1, value_difference_count(.logfmt));
    try testing.expectEqual(2, value_difference_count(.json));
}
