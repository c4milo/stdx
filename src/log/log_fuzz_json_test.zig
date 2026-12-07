//! The part of the fuzz property of log_fuzz_test.zig that checks `.json` and `.json_sequence`.
//! The record of the drawn values decodes through the `json` module's reader to the members that
//! the reader of logfmt got back, in the same order. The field `list` decodes to an array of the
//! items that the reader of logfmt got back from its value (decision 94 as amended on 2026-12-07).

const std = @import("std");
const testing = std.testing;
const json = @import("json");
const platform = @import("platform");
const constants = @import("constants.zig");
const fuzz = @import("log_fuzz_test.zig");
const parser = @import("logfmt_parser_test.zig");

/// Checks that the record of `draw` in `.json` holds the members of `pairs`, and that the
/// record in `.json_sequence` is the same text after a record separator (RFC 7464 §2.2).
pub fn expect_json(draw: *const fuzz.Draw, pairs: []const parser.Pair) !void {
    var output: [constants.record_len_max]u8 = undefined;
    const record = try fuzz.format_drawn(.json, .{}, draw, null, &output);
    try testing.expectEqual(1, std.mem.count(u8, record, "\n"));
    try testing.expectEqual('\n', record[record.len - 1]);
    try expect_no_raw_separators(record);
    try expect_members(record, pairs);
    var sequence_output: [constants.record_len_max]u8 = undefined;
    const sequence = try fuzz.format_drawn(.json_sequence, .{}, draw, null, &sequence_output);
    try testing.expectEqual(json.constants.record_separator, sequence[0]);
    try testing.expectEqualStrings(record, sequence[1..]);
}

/// Checks that `record` holds no DEL, no C1 control, no U+2028 and no U+2029 as they are
/// (decision 94). The decoder refuses each raw control below U+0020 in a string.
fn expect_no_raw_separators(record: []const u8) !void {
    try testing.expectEqual(null, std.mem.indexOfScalar(u8, record, '\x7f'));
    try testing.expectEqual(null, std.mem.indexOf(u8, record, "\u{2028}"));
    try testing.expectEqual(null, std.mem.indexOf(u8, record, "\u{2029}"));
    // Each C1 control is 0xC2 and one byte of 0x80 to 0x9F in UTF-8 (RFC 3629 §3).
    for ('\x80'..'\x9f' + 1) |second_byte| {
        const c1 = [_]u8{ '\xc2', @intCast(second_byte) };
        try testing.expectEqual(null, std.mem.indexOf(u8, record, &c1));
    }
}

/// Checks that `record` is one JSON object whose members are `pairs`, in order: each name, and
/// each value as the reader of logfmt got it back. A number's text stands for itself, and `null`
/// for the bare `null`.
fn expect_members(record: []const u8, pairs: []const parser.Pair) !void {
    var storage: [constants.record_len_max]u8 = undefined;
    var reader = json.TextReader.init(record, &storage, .text, platform.CpuFeatures.detect());
    try testing.expect(reader.next_text());
    try testing.expectEqual(.begin_object, std.meta.activeTag((try reader.next()).?));
    for (pairs) |pair| {
        const name = (try reader.next()).?;
        try testing.expectEqual(.name, std.meta.activeTag(name));
        try testing.expectEqualStrings(pair.name, name.name);
        if (std.mem.eql(u8, pair.name, "list")) {
            try expect_array(&reader, pair.value.?);
            continue;
        }
        switch ((try reader.next()).?) {
            .string, .number => |octets| try testing.expectEqualStrings(pair.value.?, octets),
            .null => try testing.expectEqual(null, pair.value),
            else => return error.TestNotAValue,
        }
    }
    try testing.expectEqual(.end_object, std.meta.activeTag((try reader.next()).?));
    try testing.expectEqual(null, try reader.next());
    try testing.expect(!reader.next_text());
}

/// Checks that the next value of `reader` is an array of the strings that the reader of logfmt
/// read from the list `text`, in order.
fn expect_array(reader: *json.TextReader, text: []const u8) !void {
    var list: parser.List = .{};
    try parser.parse_list(text, &list);
    try testing.expectEqual(.begin_array, std.meta.activeTag((try reader.next()).?));
    for (list.slice()) |item| {
        switch ((try reader.next()).?) {
            .string => |octets| try testing.expectEqualStrings(item, octets),
            else => return error.TestNotAString,
        }
    }
    try testing.expectEqual(.end_array, std.meta.activeTag((try reader.next()).?));
}
