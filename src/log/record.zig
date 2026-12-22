//! A record of the `.logfmt` format: the pairs that a record writes itself, then the logger's
//! context, then the fields of the call, then a line feed (decision 94, **The order and the
//! names**). Each name, with its separators, is one comptime string (claim L1). A space separates
//! two pairs, and the first pair takes none, whichever pair it is (decision 93).

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const Claims = @import("claims.zig").Claims;
const json = @import("json");
const platform = @import("platform");
const constants = @import("constants.zig");
const logfmt = @import("logfmt.zig");
const mask = @import("mask.zig");
const style = @import("style.zig");
const time = @import("time.zig");
const value = @import("value.zig");

/// The severity of a record, the most severe first, as `std.log`'s levels are.
pub const Level = enum(u3) {
    /// A record that no filter removes, and that holds no level pair (decision 93).
    always,
    err,
    warn,
    info,
    debug,

    /// The value of a record's `level` pair, or null for `always`, which writes none.
    pub fn text(level: Level) ?[]const u8 {
        return switch (level) {
            .always => null,
            .err => "error",
            .warn => "warn",
            .info => "info",
            .debug => "debug",
        };
    }

    /// Whether a filter at `threshold` keeps a record at `level`: a record as severe as the
    /// threshold, or more severe.
    pub fn keeps(threshold: Level, level: Level) bool {
        return @backingInt(level) <= @backingInt(threshold);
    }
};

/// What a call adds to its record: a time from the caller's clock (decision 5), and the location
/// of the call from `@src()`, which the `caller` pair names. A stamp of `.{}` writes neither.
pub const Stamp = struct {
    time: ?time.Time = null,
    caller: ?std.lang.SourceLocation = null,
};

/// The parts of a record that come from its logger.
pub const Head = struct {
    /// The logger's prefix, or the empty string for none.
    prefix: []const u8,
    /// The fields of `init_with`, encoded once (claim L2): in `.text`, those of the first line.
    context: []const u8,
    /// The blocks of the fields of `init_with`, which `.text` writes after the first line of each
    /// record (decision 94 as amended on 2026-12-07). The other formats write no block.
    context_blocks: []const u8 = "",
    value_len_max: u32,
    /// The key of each `.keyed_hash` field (decision 92).
    keyed_hash: *const mask.OptionalKeyedHash,
    /// The features that the `json` module's `Encoder` takes, for `.json` and `.json_sequence`.
    /// `.logfmt` reads none, and its default takes the scalar paths.
    features: *const platform.CpuFeatures = &no_features,
    /// The offset from UTC of the local time that `.text` writes. The other formats write UTC.
    utc_offset_minutes: i16 = 0,
    /// The profile of the styles that `.text` writes. The other formats write no style.
    color_profile: style.ColorProfile = .none,
    /// The message of a record of the adapter to `std.log`, which the program knows at run time
    /// alone (decision 91). It goes out as a string value: escaped, and cut at `value_len_max`. A
    /// record with a comptime message holds none.
    runtime_message: []const u8 = "",
};

const no_features: platform.CpuFeatures = .none();

/// Whether a pair is the first of its record, which takes no space before it (decision 93).
pub const Place = enum { first, after };

/// `pair`, which starts with its separator, without it when the pair comes `first`: a space in
/// `.logfmt`, and a comma before a member in `.json`.
pub fn opening(pair: []const u8, place: Place) []const u8 {
    assert(pair[0] == ' ' or pair[0] == ',');
    return pair[@intFromBool(place == .first)..];
}

/// Writes `before`, `name` and `after` with three writes, after a check of each byte of `name` at
/// run time: a field's name without claim L1. Not inline, so the name is a slice that the call
/// reads at run time, as a logger of names from run time reads it.
pub noinline fn write_name_apart(writer: *codec.Writer, before: []const u8, name: []const u8, after: []const u8) error{NoSpaceLeft}!void {
    assert(name.len > 0);
    for (name) |byte| assert(logfmt.is_name_char(byte));
    try writer.write_all(before);
    try writer.write_all(name);
    try writer.write_all(after);
}

/// Writes one record, or returns `error.NoSpaceLeft`. Its own pairs come in the order of
/// `value.reserved_names`, and an empty message writes no `msg` (decision 94). A record at
/// `always` writes no `level`, and a record of no pair is its line feed alone (decision 93). The
/// record holds one line feed, its last byte (decision 91, **Values from the network**). Each
/// field that `masks` names writes its mask's text (decision 92). `claims` picks the paths, which
/// write the same bytes (claims.zig).
pub fn write(
    writer: *codec.Writer,
    comptime claims: Claims,
    comptime level: Level,
    comptime masks: []const mask.FieldMask,
    head: *const Head,
    stamp: *const Stamp,
    comptime message: []const u8,
    fields: anytype,
) error{NoSpaceLeft}!void {
    assert(head.prefix.len <= constants.prefix_len_max);
    assert(head.context.len <= constants.context_len_max);
    assert(head.context_blocks.len == 0);
    var place: Place = .first;
    if (stamp.time) |stamp_time| {
        try writer.write_all("time=");
        try time.write(writer, stamp_time);
        place = .after;
    }
    if (comptime level.text()) |word| {
        try writer.write_all(opening(" level=" ++ word, place));
        place = .after;
    }
    if (stamp.caller) |caller| {
        try write_caller(writer, claims, caller, place);
        place = .after;
    }
    if (head.prefix.len > 0) {
        try writer.write_all(opening(" prefix=", place));
        try logfmt.write_string(writer, claims, head.prefix, constants.prefix_len_max);
        place = .after;
    }
    assert(message.len == 0 or head.runtime_message.len == 0);
    if (message.len > 0) {
        try writer.write_all(opening(comptime " msg=" ++ logfmt.message_text(message), place));
        place = .after;
    } else if (head.runtime_message.len > 0) {
        try writer.write_all(opening(" msg=", place));
        try logfmt.write_string(writer, claims, head.runtime_message, head.value_len_max);
        place = .after;
    }
    if (head.context.len > 0) {
        try writer.write_all(opening(head.context, place));
        place = .after;
    }
    try write_fields(writer, claims, masks, head.keyed_hash, fields, head.value_len_max, place);
    try writer.write_octet('\n');
}

/// Writes each field of `fields` as a pair, a space before it, but before the first field when
/// `place` is `.first`. A field that `masks` names writes its mask's text in place of its value.
pub fn write_fields(
    writer: *codec.Writer,
    comptime claims: Claims,
    comptime masks: []const mask.FieldMask,
    keyed_hash: *const mask.OptionalKeyedHash,
    fields: anytype,
    value_len_max: u32,
    place: Place,
) error{NoSpaceLeft}!void {
    const Fields = @TypeOf(fields);
    comptime value.check_fields(Fields);
    inline for (@typeInfo(Fields).@"struct".field_names, 0..) |field_name, index| {
        const at: Place = if (index == 0) place else .after;
        if (comptime claims.comptime_names) {
            try writer.write_all(opening(" " ++ field_name ++ "=", at));
        } else {
            try write_name_apart(writer, opening(" ", at), field_name, "=");
        }
        const field_value = @field(fields, field_name);
        if (comptime mask.of(masks, field_name)) |field_mask| {
            try mask.write(writer, field_mask, .logfmt, keyed_hash, field_value, value_len_max);
        } else {
            try value.write_logfmt(writer, claims, field_value, value_len_max);
        }
    }
}

/// Writes the `caller` pair: the last directory and the file of the call, a colon and the line,
/// as one value (decision 94).
fn write_caller(writer: *codec.Writer, comptime claims: Claims, caller: std.lang.SourceLocation, place: Place) error{NoSpaceLeft}!void {
    var digits: json.number_text.Buffer = undefined;
    const line = json.number_text.unsigned(&digits, caller.line);
    const file = caller_file(caller.file);
    try writer.write_all(opening(" caller=", place));
    // The colon and the line are `bare-char`s, so the file alone decides the quotes.
    if (logfmt.all_bare_with(claims, file)) {
        try writer.write_all(file);
        try writer.write_octet(':');
        try writer.write_all(line);
        return;
    }
    try writer.write_octet('"');
    try logfmt.write_quoted_with(writer, claims, file);
    try writer.write_octet(':');
    try writer.write_all(line);
    try writer.write_octet('"');
}

/// The last directory and the file of `path`: the bytes after its last "/" but one, or all of
/// them when it holds one "/" or none.
pub fn caller_file(path: []const u8) []const u8 {
    const last = std.mem.lastIndexOfScalar(u8, path, '/') orelse return path;
    const before = std.mem.lastIndexOfScalar(u8, path[0..last], '/') orelse return path;
    assert(before < last);
    return path[before + 1 ..];
}

// Tests.

const testing = std.testing;
const claim_sets = @import("claims.zig").test_sets;

/// The room of each record that a test writes.
const test_buffer_len = 256;

fn expect_record(expected: []const u8, comptime level: Level, head: *const Head, stamp: *const Stamp, comptime message: []const u8, fields: anytype) !void {
    inline for (claim_sets) |set| {
        var buffer: [test_buffer_len]u8 = undefined;
        var writer: codec.Writer = .init(&buffer);
        try write(&writer, set, level, &.{}, head, stamp, message, fields);
        try testing.expectEqualStrings(expected, writer.written());
    }
}

const empty_head: Head = .{ .prefix = "", .context = "", .value_len_max = constants.value_len_max_default, .keyed_hash = &mask.no_keyed_hash };

test "a record writes its own pairs, then the context, then the fields" {
    try expect_record("level=info msg=served\n", .info, &empty_head, &.{}, "served", .{});
    try expect_record("level=info a=1\n", .info, &empty_head, &.{}, "", .{ .a = 1 });
    try expect_record("level=warn\n", .warn, &empty_head, &.{}, "", .{});
    try expect_record(
        "time=2026-12-06T17:04:05.123Z level=error prefix=\"a b\" msg=\"no route\" worker=3 status=404\n",
        .err,
        &.{ .prefix = "a b", .context = " worker=3", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash },
        &.{ .time = .{ .unix_milliseconds = 1_796_576_645_123 } },
        "no route",
        .{ .status = 404 },
    );
}

test "a record at always writes no level pair, and its first pair takes no space" {
    const time_stamp: Stamp = .{ .time = .{ .unix_milliseconds = 1_796_576_645_123 } };
    const head: Head = .{ .prefix = "api", .context = " worker=3", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    const context_only: Head = .{ .prefix = "", .context = " worker=3", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    try expect_record("time=2026-12-06T17:04:05.123Z prefix=api msg=x worker=3 a=1\n", .always, &head, &time_stamp, "x", .{ .a = 1 });
    try expect_record("caller=a/b.zig:7 msg=x\n", .always, &empty_head, &.{ .caller = location("a/b.zig", 7) }, "x", .{});
    try expect_record("caller=\"a b.zig:7\"\n", .always, &empty_head, &.{ .caller = location("a b.zig", 7) }, "", .{});
    try expect_record("prefix=api worker=3\n", .always, &head, &.{}, "", .{});
    try expect_record("msg=served\n", .always, &empty_head, &.{}, "served", .{});
    try expect_record("worker=3 a=1 b=true\n", .always, &context_only, &.{}, "", .{ .a = 1, .b = true });
    try expect_record("a=1 b=true\n", .always, &empty_head, &.{}, "", .{ .a = 1, .b = true });
    try expect_record("\n", .always, &empty_head, &.{}, "", .{});
}

test "a record's first pair takes no space at each level" {
    inline for (.{ Level.err, Level.warn, Level.info, Level.debug }) |level| {
        try expect_record("level=" ++ comptime level.text().? ++ "\n", level, &empty_head, &.{}, "", .{});
    }
}

fn location(file: [:0]const u8, line: u32) std.lang.SourceLocation {
    return .{ .module = "m", .file = file, .fn_name = "f", .line = line, .column = 1 };
}

test "the caller goes out as one value, before the prefix" {
    const head: Head = .{ .prefix = "api", .context = "", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    try expect_record("level=debug caller=a/b.zig:7 prefix=api msg=x\n", .debug, &head, &.{ .caller = location("a/b.zig", 7) }, "x", .{});
    try expect_record("level=warn caller=\"a b.zig:12\" msg=x\n", .warn, &empty_head, &.{ .caller = location("a b.zig", 12) }, "x", .{});
    try expect_record("level=info caller=null:1\n", .info, &empty_head, &.{ .caller = location("null", 1) }, "", .{});
    try expect_record("level=info caller=:3\n", .info, &empty_head, &.{ .caller = location("", 3) }, "", .{});
}

test "a masked field writes its mask's text in its place, and the others go out raw" {
    const masks = [_]mask.FieldMask{ .{ .name = "email", .mask = .redact }, .{ .name = "card", .mask = .redact } };
    var buffer: [test_buffer_len]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    const absent: ?[]const u8 = null;
    try write(&writer, .{}, .info, &masks, &empty_head, &.{}, "signed up", .{
        .email = "alice@example.com",
        .e_mail = "bob@example.com",
        .card = absent,
        .plan = "pro",
    });
    try testing.expectEqualStrings(
        "level=info msg=\"signed up\" email=[redacted] e_mail=bob@example.com card=[redacted] plan=pro\n",
        writer.written(),
    );
}

test "the caller keeps the last directory and the file" {
    try testing.expectEqualStrings("main.zig", caller_file("main.zig"));
    try testing.expectEqualStrings("sub/inner.zig", caller_file("sub/inner.zig"));
    try testing.expectEqualStrings("lint/main.zig", caller_file("/a/tools/lint/main.zig"));
    try testing.expectEqualStrings("b/", caller_file("a/b/"));
    try testing.expectEqualStrings("/a", caller_file("/a"));
    try testing.expectEqualStrings("", caller_file(""));
}

test "the level's text and its filter" {
    try testing.expectEqualStrings("error", Level.err.text().?);
    try testing.expectEqualStrings("warn", Level.warn.text().?);
    try testing.expectEqual(null, Level.always.text());
    try testing.expect(Level.info.keeps(.err));
    try testing.expect(Level.info.keeps(.info));
    try testing.expect(!Level.info.keeps(.debug));
    try testing.expect(!Level.err.keeps(.warn));
    // No filter removes `always`, and a filter at `always` keeps it alone.
    inline for (@typeInfo(Level).@"enum".field_values) |field_value| {
        const level: Level = @fromBackingInt(@intCast(field_value));
        try testing.expect(level.keeps(.always));
        try testing.expectEqual(level == .always, Level.always.keeps(level));
    }
}

test "a record with no room fails at each length, and writes nothing past the buffer" {
    const expected = "level=info prefix=api msg=served path=\"/a b\"\n";
    const head: Head = .{ .prefix = "api", .context = "", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    for (0..expected.len) |len| {
        var buffer: [expected.len + 1]u8 = @splat('#');
        var writer: codec.Writer = .init(buffer[0..len]);
        try testing.expectError(error.NoSpaceLeft, write(&writer, .{}, .info, &.{}, &head, &.{}, "served", .{ .path = "/a b" }));
        try testing.expectEqual('#', buffer[len]);
    }
}
