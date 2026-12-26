//! The part of the fuzz property of log_fuzz_test.zig that checks `.text`. The record of the
//! drawn values is the record that the oracle of text_oracle_test.zig builds, its blocks too. Each
//! part of decision 94's table goes out in its style of the drawn color profile, and each value in
//! none (decision 94, **Colors**). The sequences come from decision 94's table, written out here,
//! and not from style.zig.

const std = @import("std");
const assert = std.debug.assert;
const testing = std.testing;
const json = @import("json");
const logfmt = @import("logfmt.zig");
const constants = @import("constants.zig");
const style = @import("style.zig");
const fuzz = @import("log_fuzz_test.zig");
const parser = @import("logfmt_parser_test.zig");
const text_oracle = @import("text_oracle_test.zig");

/// The sequences of the property's styles in one profile, from decision 94's table. `number` is
/// the style that the property gives the name `number`: bold, in the color of `ERROR`.
const Sequences = struct {
    info: []const u8,
    faint: []const u8,
    bold_faint: []const u8,
    number: []const u8,
    /// The sequence after each styled text: SGR with no parameter.
    end: []const u8,
};

/// The sequences of each profile, at the integer of the profile.
const sequences = [_]Sequences{
    // `.none`: no ESC byte.
    .{ .info = "", .faint = "", .bold_faint = "", .number = "", .end = "" },
    // `.ascii`: bold and faint alone.
    .{ .info = "\x1b[1m", .faint = "\x1b[2m", .bold_faint = "\x1b[1;2m", .number = "\x1b[1m", .end = "\x1b[m" },
    // `.ansi`: 92 for 86, and 91 for 204.
    .{ .info = "\x1b[1;92m", .faint = "\x1b[2m", .bold_faint = "\x1b[1;2m", .number = "\x1b[1;91m", .end = "\x1b[m" },
    // `.ansi256` and `.true_color`: the same bytes.
    .{ .info = "\x1b[1;38;5;86m", .faint = "\x1b[2m", .bold_faint = "\x1b[1;2m", .number = "\x1b[1;38;5;204m", .end = "\x1b[m" },
    .{ .info = "\x1b[1;38;5;86m", .faint = "\x1b[2m", .bold_faint = "\x1b[1;2m", .number = "\x1b[1;38;5;204m", .end = "\x1b[m" },
};

comptime {
    assert(sequences.len == style.profile_count);
}

/// Checks that the record of `draw` in `.text` is the record that the oracle builds from the same
/// values, in the styles of the drawn profile. Its time is the `time` of `pairs`, which `.rfc3339`
/// writes with no offset, and its numbers and tokens are those of `pairs`.
pub fn expect_text(draw: *const fuzz.Draw, pairs: []const parser.Pair) !void {
    var output: [constants.record_len_max]u8 = undefined;
    const record = try fuzz.format_drawn(.text, .{}, draw, null, &output);
    const profile = draw.shape.profile();
    const sequence = &sequences[@intFromEnum(profile)];
    var expected: text_oracle.Record = .{};
    if (!draw.shape.no_time) {
        expected.part();
        expected.append(fuzz.value_of(pairs, "time").?);
    }
    if (!draw.shape.always) {
        expected.part();
        styled(&expected, sequence, sequence.info, "INFO");
        expected.append(" ");
    }
    if (!draw.shape.no_caller) try expect_caller(&expected, draw, sequence);
    if (draw.prefix.len > 0) {
        expected.part();
        expected.append(sequence.bold_faint);
        expected.escaped(draw.prefix);
        expected.append(":");
        expected.append(sequence.end);
    }
    if (!draw.shape.no_message) {
        expected.part();
        expected.append(fuzz.message);
    }
    expect_fields(&expected, draw, pairs, sequence);
    try testing.expectEqualStrings(expected.written(), record);
    try expect_lines(record);
    // With `.none`, a record holds no ESC byte (decision 94).
    if (profile == .none) try testing.expectEqual(null, std.mem.indexOfScalar(u8, record, '\x1b'));
}

/// The start of each line of a text record but the first: two spaces (invariant 22).
const line_start = "  ";

/// Checks that each line of `record` but the first starts with two spaces and no third, and that
/// a line feed ends the record (invariant 22). So no line of a block can start a record.
fn expect_lines(record: []const u8) !void {
    try testing.expectEqual('\n', record[record.len - 1]);
    var lines = std.mem.splitScalar(u8, record[0 .. record.len - 1], '\n');
    _ = lines.next();
    for (0..record.len) |_| {
        const line = lines.next() orelse break;
        try testing.expect(std.mem.startsWith(u8, line, line_start));
        try testing.expect(line.len > line_start.len and line[line_start.len] != ' ');
    }
}

/// Appends the caller of `draw`: `<`, the last directory and the file, ":", the line and `>`, in
/// faint.
fn expect_caller(expected: *text_oracle.Record, draw: *const fuzz.Draw, sequence: *const Sequences) !void {
    var digits: json.number_text.Buffer = undefined;
    expected.part();
    expected.append(sequence.faint);
    expected.append("<");
    expected.escaped(draw.string[fuzz.caller_start(draw.string)..]);
    expected.append(":");
    expected.append(try std.fmt.bufPrint(&digits, "{d}", .{draw.line()}));
    expected.append(">");
    expected.append(sequence.end);
}

/// Appends `text` in the style that `start` begins, then the end of the style after a start.
fn styled(expected: *text_oracle.Record, sequence: *const Sequences, start: []const u8, text: []const u8) void {
    expected.append(start);
    expected.append(text);
    if (start.len > 0) expected.append(sequence.end);
}

/// Appends a space but before the first part, then `name` in the style that `start` begins, then
/// "=" in faint.
fn field_name(expected: *text_oracle.Record, sequence: *const Sequences, start: []const u8, name: []const u8) void {
    expected.part();
    styled(expected, sequence, start, name);
    styled(expected, sequence, sequence.faint, "=");
}

/// Appends to `expected` the fields of each record of the property, as `.text` writes them: the
/// context, then the fields of the call, on the first line, but each block. Then the blocks of the
/// context, then those of the call (decision 94 as amended on 2026-12-07). A string whose kept bytes
/// hold a line feed, and a list of one item or more, are blocks.
fn expect_fields(expected: *text_oracle.Record, draw: *const fuzz.Draw, pairs: []const parser.Pair, sequence: *const Sequences) void {
    const kept_len = logfmt.cut_len(draw.string, draw.value_len_max);
    const string_block = std.mem.indexOfScalar(u8, draw.string[0..kept_len], '\n') != null;
    const has_optional = draw.number & 1 != 0;
    var items_storage: [fuzz.list_items_max][]const u8 = undefined;
    const items = draw.list(&items_storage);
    const hex = fuzz.value_of(pairs, "hex").?;
    if (!string_block) {
        field_name(expected, sequence, sequence.faint, "context");
        expected.value(draw.string, kept_len);
        field_name(expected, sequence, sequence.faint, "string");
        expected.value(draw.string, kept_len);
    }
    field_name(expected, sequence, sequence.faint, "hex");
    expected.value(hex, hex.len);
    field_name(expected, sequence, sequence.number, "number");
    expected.append(fuzz.value_of(pairs, "number").?);
    if (!has_optional or !string_block) {
        field_name(expected, sequence, sequence.faint, "optional");
        if (has_optional) expected.value(draw.string, kept_len) else expected.append("null");
    }
    field_name(expected, sequence, "", "redacted");
    expected.append(constants.redact_mark);
    field_name(expected, sequence, sequence.faint, "hashed");
    expected.append(fuzz.value_of(pairs, "hashed").?);
    if (items.len == 0) {
        field_name(expected, sequence, sequence.faint, "list");
        expected.append("[]");
    }
    if (string_block) {
        string_lines(expected, sequence, "context", draw.string, kept_len);
        string_lines(expected, sequence, "string", draw.string, kept_len);
        if (has_optional) string_lines(expected, sequence, "optional", draw.string, kept_len);
    }
    if (items.len > 0) item_lines(expected, sequence, items, draw.value_len_max);
    expected.append("\n");
}

/// Appends the first line of the block of `name`: a line feed, two spaces, then the name and "=" in
/// faint.
fn block_name(expected: *text_oracle.Record, sequence: *const Sequences, name: []const u8) void {
    expected.append("\n  ");
    styled(expected, sequence, sequence.faint, name);
    styled(expected, sequence, sequence.faint, "=");
}

/// Appends the block of the string `bytes`, cut to `kept_len`: a line for each run of bytes
/// between its line feeds, and the cut mark after the last.
fn string_lines(expected: *text_oracle.Record, sequence: *const Sequences, name: []const u8, bytes: []const u8, kept_len: usize) void {
    block_name(expected, sequence, name);
    var lines = std.mem.splitScalar(u8, bytes[0..kept_len], '\n');
    for (0..kept_len + 1) |_| {
        const line = lines.next() orelse break;
        expected.block_line(sequence.faint, sequence.end, line);
    }
    if (kept_len < bytes.len) expected.append(constants.cut_mark);
}

/// Appends the block of the list `items`: a line for each item that the record keeps. The first
/// item counts its bytes, and each other its bytes and one more. The first that does not fit is cut
/// to what is left, then the cut mark, and is the last line.
fn item_lines(expected: *text_oracle.Record, sequence: *const Sequences, items: []const []const u8, value_len_max: u32) void {
    block_name(expected, sequence, "list");
    var left: usize = value_len_max;
    for (items, 0..) |item, index| {
        const separator: usize = @intFromBool(index > 0);
        if (item.len + separator <= left) {
            left -= item.len + separator;
            expected.block_line(sequence.faint, sequence.end, item);
            continue;
        }
        const space: u32 = @intCast(left -| separator);
        expected.block_line(sequence.faint, sequence.end, item[0..logfmt.cut_len(item, space)]);
        expected.append(constants.cut_mark);
        return;
    }
}
