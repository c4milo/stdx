//! A record of the `.json` and `.json_sequence` formats (decision 91, **The formats**): one JSON
//! object (RFC 8259 §4) with a member for each pair that `.logfmt` writes, in the same order and
//! with the same names (decision 94, **The order and the names**). `.json_sequence` starts the
//! object with a record separator (RFC 7464 §2.2). Both end it with a line feed.
//!
//! Each name, with its separators, is one comptime string (claim L1). A `name-char` of decision 94
//! is visible ASCII but DQUOTE, "=" and "\", so a name needs no escape in a JSON string. The `json`
//! module's `Encoder` writes each string value with `Escapes.controls_and_separators`, so the two
//! modules share one copy of the escapes and of the UTF-8 check (decision 91). Each byte outside
//! a UTF-8 character reaches the `Encoder` as U+FFFD (decision 94, **JSON**).

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const Claims = @import("claims.zig").Claims;
const json = @import("json");
const platform = @import("platform");
const utf8 = @import("utf8");
const constants = @import("constants.zig");
const list = @import("list.zig");
const logfmt = @import("logfmt.zig");
const mask = @import("mask.zig");
const record = @import("record.zig");
const time = @import("time.zig");
const value = @import("value.zig");

const Level = record.Level;
const Head = record.Head;
const Stamp = record.Stamp;
const Place = record.Place;

/// U+FFFD in UTF-8, which a string holds in place of each byte outside a character.
const replacement = utf8.encoded(utf8.encoded_len(constants.replacement_character), constants.replacement_character);

/// Writes one record, or returns `error.NoSpaceLeft`. Its members come in the order of
/// `value.reserved_names`, then the context, then the fields, as the pairs of `.logfmt` do.
/// `framing` is `.sequence` for `.json_sequence`.
pub fn write(
    writer: *codec.Writer,
    comptime claims: Claims,
    comptime level: Level,
    comptime masks: []const mask.FieldMask,
    comptime framing: json.Framing,
    head: *const Head,
    stamp: *const Stamp,
    comptime message: []const u8,
    fields: anytype,
) error{NoSpaceLeft}!void {
    assert(head.prefix.len <= constants.prefix_len_max);
    assert(head.context.len <= constants.context_len_max);
    assert(head.context_blocks.len == 0);
    // RFC 7464 §2.2: each text of a sequence starts with a record separator.
    if (framing == .sequence) try writer.write_octet(json.constants.record_separator);
    try writer.write_octet('{');
    var place: Place = .first;
    if (stamp.time) |stamp_time| {
        try writer.write_all("\"time\":\"");
        try time.write(writer, stamp_time);
        try writer.write_octet('"');
        place = .after;
    }
    if (comptime level.text()) |word| {
        try writer.write_all(record.opening(",\"level\":\"" ++ word ++ "\"", place));
        place = .after;
    }
    if (stamp.caller) |caller| {
        try write_caller(writer, claims, head.features, caller, place);
        place = .after;
    }
    if (head.prefix.len > 0) {
        try writer.write_all(record.opening(",\"prefix\":", place));
        try write_text(writer, claims, head.features, head.prefix, "");
        place = .after;
    }
    assert(message.len == 0 or head.runtime_message.len == 0);
    if (message.len > 0) {
        // The message is UTF-8 with no control character, which `logfmt.message_text` checks.
        _ = comptime logfmt.message_text(message);
        try writer.write_all(record.opening(",\"msg\":", place));
        try write_text(writer, claims, head.features, message, "");
        place = .after;
    } else if (head.runtime_message.len > 0) {
        try writer.write_all(record.opening(",\"msg\":", place));
        try write_string(writer, claims, head.features, head.runtime_message, head.value_len_max);
        place = .after;
    }
    if (head.context.len > 0) {
        try writer.write_all(record.opening(head.context, place));
        place = .after;
    }
    try write_fields(writer, claims, masks, head.keyed_hash, head.features, fields, head.value_len_max, place);
    try writer.write_all("}\n");
}

/// Writes each field of `fields` as a member, a comma before it, but before the first field when
/// `place` is `.first`. A field that `masks` names writes its mask's text in place of its value.
pub fn write_fields(
    writer: *codec.Writer,
    comptime claims: Claims,
    comptime masks: []const mask.FieldMask,
    keyed_hash: *const mask.OptionalKeyedHash,
    features: *const platform.CpuFeatures,
    fields: anytype,
    value_len_max: u32,
    place: Place,
) error{NoSpaceLeft}!void {
    const Fields = @TypeOf(fields);
    comptime value.check_fields(Fields);
    inline for (@typeInfo(Fields).@"struct".field_names, 0..) |field_name, index| {
        const at: Place = if (index == 0) place else .after;
        if (comptime claims.comptime_names) {
            try writer.write_all(record.opening(",\"" ++ field_name ++ "\":", at));
        } else {
            try record.write_name_apart(writer, record.opening(",\"", at), field_name, "\":");
        }
        const field_value = @field(fields, field_name);
        if (comptime mask.of(masks, field_name)) |field_mask| {
            try mask.write(writer, field_mask, .json, keyed_hash, field_value, value_len_max);
        } else {
            try write_value(writer, claims, features, field_value, value_len_max);
        }
    }
}

/// Writes `field_value` as a JSON value: a number, `true` or `false`, a string, or `null`. A
/// string, a name and a `Hex` keep at most `value_len_max` of their bytes, as in `.logfmt`.
pub fn write_value(writer: *codec.Writer, comptime claims: Claims, features: *const platform.CpuFeatures, field_value: anytype, value_len_max: u32) error{NoSpaceLeft}!void {
    assert(value_len_max >= constants.value_len_min);
    const T = @TypeOf(field_value);
    var digits: json.number_text.Buffer = undefined;
    switch (comptime value.kind_of(T)) {
        .boolean => try writer.write_all(if (field_value) "true" else "false"),
        .unsigned, .signed => try writer.write_all(value.integer_text(claims, &digits, field_value)),
        .comptime_integer => try writer.write_all(comptime value.comptime_integer_text(field_value)),
        .decimal => try writer.write_all(json.number_text.decimal(&digits, field_value)),
        .enumeration => if (std.enums.tagName(T, field_value)) |name| {
            try write_string(writer, claims, features, name, value_len_max);
        } else {
            try write_value(writer, claims, features, @backingInt(field_value), value_len_max);
        },
        .error_name => try write_string(writer, claims, features, @errorName(field_value), value_len_max),
        .string => try write_string(writer, claims, features, field_value, value_len_max),
        // Hex digits and the cut mark are ASCII that a JSON string holds as it is.
        .hex => {
            try writer.write_octet('"');
            try logfmt.write_hex(writer, field_value.bytes, value_len_max);
            try writer.write_octet('"');
        },
        .list => try write_list(writer, claims, features, &field_value, value_len_max),
        .optional => if (field_value) |inner| {
            try write_value(writer, claims, features, inner, value_len_max);
        } else {
            try writer.write_all(logfmt.null_text);
        },
        .null_value => try writer.write_all(logfmt.null_text),
    }
}

/// Writes the list that `list_value` points at as an array of strings (RFC 8259 §5). The array
/// holds the items that `list.kept_items` keeps, each as `write_string` writes a string, and the
/// cut item ends with the cut mark.
fn write_list(writer: *codec.Writer, comptime claims: Claims, features: *const platform.CpuFeatures, list_value: anytype, value_len_max: u32) error{NoSpaceLeft}!void {
    var items = list.kept_items(list_value, value_len_max);
    try writer.write_octet('[');
    for (0..items.items.len) |index| {
        const kept = items.next() orelse break;
        if (index > 0) try writer.write_octet(',');
        try write_text(writer, claims, features, kept.bytes, list.mark(kept));
    }
    try writer.write_octet(']');
}

/// Writes the `caller` member: the last directory and the file of the call, a colon and the line,
/// as one string (decision 94).
fn write_caller(writer: *codec.Writer, comptime claims: Claims, features: *const platform.CpuFeatures, caller: std.lang.SourceLocation, place: Place) error{NoSpaceLeft}!void {
    var digits: json.number_text.Buffer = undefined;
    const line = json.number_text.unsigned(&digits, caller.line);
    var tail: [1 + digits.len]u8 = undefined;
    tail[0] = ':';
    @memcpy(tail[1..][0..line.len], line);
    try writer.write_all(record.opening(",\"caller\":", place));
    try write_text(writer, claims, features, record.caller_file(caller.file), tail[0 .. 1 + line.len]);
}

/// Writes `bytes` as a string. A string longer than `value_len_max` is cut at the start of a
/// character and ends with `constants.cut_mark` (decision 91).
pub fn write_string(writer: *codec.Writer, comptime claims: Claims, features: *const platform.CpuFeatures, bytes: []const u8, value_len_max: u32) error{NoSpaceLeft}!void {
    assert(value_len_max >= constants.value_len_min);
    const kept = bytes[0..logfmt.cut_len(bytes, value_len_max)];
    try write_text(writer, claims, features, kept, if (kept.len < bytes.len) constants.cut_mark else "");
}

/// Writes `bytes`, then `tail`, as one JSON string through the `json` module's `Encoder`. Each
/// byte of `bytes` outside a UTF-8 character goes in as U+FFFD (decision 94, **JSON**). `tail`
/// is UTF-8.
fn write_text(writer: *codec.Writer, comptime claims: Claims, features: *const platform.CpuFeatures, bytes: []const u8, tail: []const u8) error{NoSpaceLeft}!void {
    var encoder: json.Encoder = undefined;
    encoder.init(.text, .controls_and_separators, .minified, features.*);
    var rest = bytes;
    // Each pass takes a run of whole characters and the byte after it, so `bytes.len + 1` passes
    // take all of them.
    for (0..bytes.len + 1) |_| {
        const run_len = character_run_len(rest, features);
        try write_piece(&encoder, claims, writer, rest[0..run_len], .more);
        rest = rest[run_len..];
        if (rest.len == 0) break;
        // RFC 3629 §4: the byte starts no whole character, so U+FFFD takes its place.
        try write_piece(&encoder, claims, writer, &replacement, .more);
        rest = rest[1..];
    }
    assert(rest.len == 0);
    try write_piece(&encoder, claims, writer, tail, .last);
    assert(encoder.is_done());
}

/// The bytes of the whole UTF-8 characters that `bytes` starts with.
fn character_run_len(bytes: []const u8, features: *const platform.CpuFeatures) usize {
    if (utf8.is_valid(bytes, features.*)) return bytes.len;
    var index: usize = 0;
    // Each pass takes one character or stops, so `bytes.len` passes reach the end.
    for (0..bytes.len) |_| {
        if (index == bytes.len) break;
        index += utf8.character_len(bytes[index..]) orelse break;
    }
    assert(index < bytes.len);
    return index;
}

/// Gives the `Encoder` one piece of a string, and moves `writer` past what it wrote.
fn write_piece(encoder: *json.Encoder, comptime claims: Claims, writer: *codec.Writer, octets: []const u8, piece: json.Piece) error{NoSpaceLeft}!void {
    // Each piece is whole UTF-8 characters, so the `Encoder` refuses none.
    // Claim L4 in JSON is claim J1 of the `json` module.
    const json_claims: json.Claims = .{ .encoder_string_vectors = claims.string_vectors };
    const progress = encoder.encode_with(json_claims, .{ .string = piece }, octets, writer.octets[writer.position..]) catch unreachable;
    writer.position += progress.written;
    if (progress.status == .needs_room) return error.NoSpaceLeft;
    assert(progress.consumed == octets.len);
}

// Tests.

const testing = std.testing;
const claim_sets = @import("claims.zig").test_sets;

/// The room of each record that a test writes.
const test_buffer_len = 256;

/// The bytes of a string that the tests of values keep.
const test_value_len_max = 64;

fn expect_record(
    expected: []const u8,
    comptime level: Level,
    comptime framing: json.Framing,
    head: *const Head,
    stamp: *const Stamp,
    comptime message: []const u8,
    fields: anytype,
) !void {
    inline for (claim_sets) |set| {
        var buffer: [test_buffer_len]u8 = undefined;
        var writer: codec.Writer = .init(&buffer);
        try write(&writer, set, level, &.{}, framing, head, stamp, message, fields);
        try testing.expectEqualStrings(expected, writer.written());
    }
}

const empty_head: Head = .{ .prefix = "", .context = "", .value_len_max = constants.value_len_max_default, .keyed_hash = &mask.no_keyed_hash };

fn location(file: [:0]const u8, line: u32) std.lang.SourceLocation {
    return .{ .module = "m", .file = file, .fn_name = "f", .line = line, .column = 1 };
}

test "a JSON record writes its own members, then the context, then the fields" {
    try expect_record("{\"level\":\"info\",\"msg\":\"served\"}\n", .info, .text, &empty_head, &.{}, "served", .{});
    try expect_record("{\"level\":\"info\",\"a\":1}\n", .info, .text, &empty_head, &.{}, "", .{ .a = 1 });
    try expect_record("{\"level\":\"warn\"}\n", .warn, .text, &empty_head, &.{}, "", .{});
    try expect_record(
        "{\"time\":\"2026-12-06T17:04:05.123Z\",\"level\":\"error\",\"caller\":\"a/b.zig:7\",\"prefix\":\"a b\"," ++
            "\"msg\":\"no route\",\"worker\":3,\"status\":404}\n",
        .err,
        .text,
        &.{ .prefix = "a b", .context = ",\"worker\":3", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash },
        &.{ .time = .{ .unix_milliseconds = 1_796_576_645_123 }, .caller = location("a/b.zig", 7) },
        "no route",
        .{ .status = 404 },
    );
}

test "a JSON record at always writes no level member, and its first member takes no comma" {
    const context_only: Head = .{ .prefix = "", .context = ",\"worker\":3", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    try expect_record("{}\n", .always, .text, &empty_head, &.{}, "", .{});
    try expect_record("{\"msg\":\"served\"}\n", .always, .text, &empty_head, &.{}, "served", .{});
    try expect_record("{\"caller\":\"a b.zig:7\"}\n", .always, .text, &empty_head, &.{ .caller = location("a b.zig", 7) }, "", .{});
    try expect_record("{\"caller\":\"a/b.zig:7\",\"msg\":\"x\"}\n", .always, .text, &empty_head, &.{ .caller = location("a/b.zig", 7) }, "x", .{});
    try expect_record("{\"prefix\":\"api\"}\n", .always, .text, &.{ .prefix = "api", .context = "", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash }, &.{}, "", .{});
    try expect_record("{\"worker\":3,\"a\":1,\"b\":true}\n", .always, .text, &context_only, &.{}, "", .{ .a = 1, .b = true });
    try expect_record("{\"a\":1,\"b\":true}\n", .always, .text, &empty_head, &.{}, "", .{ .a = 1, .b = true });
}

test "a record of a JSON text sequence starts with a record separator" {
    try expect_record("\x1e{\"level\":\"info\",\"msg\":\"served\"}\n", .info, .sequence, &empty_head, &.{}, "served", .{});
    try expect_record("\x1e{}\n", .always, .sequence, &empty_head, &.{}, "", .{});
}

test "the caller, the prefix and the message take the escapes of a JSON string" {
    const head: Head = .{ .prefix = "a\x1b\"b\x7f", .context = "", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    try expect_record(
        "{\"level\":\"info\",\"caller\":\"a\\\\\\\"b.zig:12\",\"prefix\":\"a\\u001b\\\"b\\u007f\",\"msg\":\"say \\\"hi\\\" \\u2028\"}\n",
        .info,
        .text,
        &head,
        &.{ .caller = location("a\\\"b.zig", 12) },
        "say \"hi\" \u{2028}",
        .{},
    );
    // Each byte outside a character becomes U+FFFD, in the caller too.
    try expect_record("{\"caller\":\"a\u{fffd}\u{fffd}b:1\"}\n", .always, .text, &empty_head, &.{ .caller = location("a\xc3\xffb", 1) }, "", .{});
    try expect_record("{\"caller\":\"null:1\"}\n", .always, .text, &empty_head, &.{ .caller = location("null", 1) }, "", .{});
    try expect_record("{\"caller\":\":3\"}\n", .always, .text, &empty_head, &.{ .caller = location("", 3) }, "", .{});
}

fn expect_value(expected: []const u8, field_value: anytype, value_len_max: u32) !void {
    const features: platform.CpuFeatures = .none();
    inline for (claim_sets) |set| {
        var buffer: [test_buffer_len]u8 = undefined;
        var writer: codec.Writer = .init(&buffer);
        try write_value(&writer, set, &features, field_value, value_len_max);
        try testing.expectEqualStrings(expected, writer.written());
    }
}

const Method = enum { get, @"not bare" };
const Port = enum(u16) { http = 80, _ };

test "each kind of value writes as a JSON value" {
    try expect_value("true", true, test_value_len_max);
    try expect_value("false", false, test_value_len_max);
    try expect_value("0", @as(u0, 0), test_value_len_max);
    try expect_value("18446744073709551615", @as(u64, std.math.maxInt(u64)), test_value_len_max);
    try expect_value("-9223372036854775808", @as(i64, std.math.minInt(i64)), test_value_len_max);
    try expect_value("200", 200, test_value_len_max);
    try expect_value("-5", -5, test_value_len_max);
    try expect_value("-12.050", json.Decimal{ .negative = true, .integer = 12, .fraction = 50, .fraction_digits = 3 }, test_value_len_max);
    try expect_value("\"a b\"", @as([]const u8, "a b"), test_value_len_max);
    try expect_value("\"\"", @as([]const u8, ""), test_value_len_max);
    try expect_value("\"null\"", @as([]const u8, "null"), test_value_len_max);
    try expect_value("\"00ff\"", value.Hex{ .bytes = "\x00\xff" }, test_value_len_max);
    try expect_value("\"\"", value.Hex{ .bytes = "" }, test_value_len_max);
    try expect_value("\"OutOfMemory\"", error.OutOfMemory, test_value_len_max);
    try expect_value("\"get\"", Method.get, test_value_len_max);
    try expect_value("\"not bare\"", Method.@"not bare", test_value_len_max);
    try expect_value("\"http\"", Port.http, test_value_len_max);
    try expect_value("8080", @as(Port, @fromBackingInt(@intCast(8080))), test_value_len_max);
    try expect_value("null", null, test_value_len_max);
    try expect_value("null", @as(?u8, null), test_value_len_max);
    try expect_value("null", @as(??u8, @as(?u8, null)), test_value_len_max);
    try expect_value("9", @as(?u8, 9), test_value_len_max);
}

test "a string, a name and a Hex keep at most value_len_max bytes, cut before a character" {
    try expect_value("\"Out...\"", error.OutOfMemory, 3);
    try expect_value("\"not...\"", Method.@"not bare", 3);
    try expect_value("\"0102...\"", value.Hex{ .bytes = "\x01\x02\x03" }, 4);
    // The cut keeps no part of "é", and U+FFFD stands for each byte outside a character.
    try expect_value("\"aa...\"", @as([]const u8, "aa\u{e9}"), 3);
    try expect_value("\"a\u{fffd}...\"", @as([]const u8, "a\xffbc"), 2);
    try expect_value("\"a\u{fffd}\u{fffd}b\"", @as([]const u8, "a\xe2\x82b"), test_value_len_max);
    try expect_value("\"\u{fffd}\"", @as([]const u8, "\xc3"), test_value_len_max);
    try expect_value("\"\\u0085\\u2029\\u007f\\u0000\"", @as([]const u8, "\u{85}\u{2029}\x7f\x00"), test_value_len_max);
}

test "a list goes out as an array of strings, cut as logfmt cuts it" {
    const ingredients = [_][]const u8{ "flour", "brown sugar", "a\"b\x1b\xff" };
    try expect_value("[\"flour\",\"brown sugar\",\"a\\\"b\\u001b\u{fffd}\"]", ingredients, test_value_len_max);
    try expect_value("[\"flour\",\"brown...\"]", ingredients, 11);
    try expect_value("[\"flour\",\"...\"]", ingredients, 5);
    try expect_value("[]", @as([]const []const u8, &.{}), test_value_len_max);
    try expect_value("[\"\"]", [_][]const u8{""}, test_value_len_max);
    try expect_value("null", @as(?[]const []const u8, null), test_value_len_max);
}

test "a masked field writes its mask's text as a JSON string, and the others go out raw" {
    const masks = [_]mask.FieldMask{ .{ .name = "email", .mask = .redact }, .{ .name = "card", .mask = .redact } };
    var buffer: [test_buffer_len]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    const absent: ?[]const u8 = null;
    try write(&writer, .{}, .info, &masks, .text, &empty_head, &.{}, "signed up", .{
        .email = "alice@example.com",
        .e_mail = "bob@example.com",
        .card = absent,
        .plan = "pro",
    });
    try testing.expectEqualStrings(
        "{\"level\":\"info\",\"msg\":\"signed up\",\"email\":\"[redacted]\",\"e_mail\":\"bob@example.com\"," ++
            "\"card\":\"[redacted]\",\"plan\":\"pro\"}\n",
        writer.written(),
    );
}

test "a JSON record with no room fails at each length, and writes nothing past the buffer" {
    const expected = "\x1e{\"level\":\"info\",\"prefix\":\"api\",\"msg\":\"served\",\"path\":\"/a\\u007fb\"}\n";
    const head: Head = .{ .prefix = "api", .context = "", .value_len_max = 64, .keyed_hash = &mask.no_keyed_hash };
    var whole: [expected.len]u8 = undefined;
    var whole_writer: codec.Writer = .init(&whole);
    try write(&whole_writer, .{}, .info, &.{}, .sequence, &head, &.{}, "served", .{ .path = "/a\x7fb" });
    try testing.expectEqualStrings(expected, whole_writer.written());
    for (0..expected.len) |len| {
        var buffer: [expected.len + 1]u8 = @splat('#');
        var writer: codec.Writer = .init(buffer[0..len]);
        try testing.expectError(error.NoSpaceLeft, write(&writer, .{}, .info, &.{}, .sequence, &head, &.{}, "served", .{ .path = "/a\x7fb" }));
        try testing.expectEqual('#', buffer[len]);
    }
}
