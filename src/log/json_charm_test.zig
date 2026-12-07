//! The JSON records of `src/log/testdata/`, which Charm's `log` v2.0.1 wrote, against the records
//! that stdx writes for the same calls (decision 94, **The checks**). `charm_cases_test.zig` holds
//! the calls and the differences that decision 94 keeps. The `json` module's decoder then reads
//! both records to the same tokens, but for the value of `time`.

const std = @import("std");
const testing = std.testing;
const codec = @import("codec");
const json = @import("json");
const platform = @import("platform");
const constants = @import("constants.zig");
const Logger = @import("logger.zig").Logger;
const charm = @import("charm_cases_test.zig");
const testdata = @import("testdata_test.zig");

const Json = Logger(.{ .level = .debug, .format = .json });
const Sequence = Logger(.{ .level = .debug, .format = .json_sequence });

/// The room of the tokens of one record, one line each, as a test compares them. The tokens of
/// each recorded case take less than 1 KiB.
const transcript_len_max = 4096;

fn expect_case(comptime case: charm.Case, fields: anytype, context: anytype) !void {
    var output: [constants.record_len_max]u8 = undefined;
    const ours = try charm.format_case(Json, case, fields, context, &output);
    var charm_buffer: [constants.record_len_max]u8 = undefined;
    const recorded = try charm.expect_case(.json, case, ours, &charm_buffer);
    var ours_tokens: [transcript_len_max]u8 = undefined;
    var recorded_tokens: [transcript_len_max]u8 = undefined;
    const tokens = try transcript(ours, .text, &ours_tokens);
    try testing.expectEqualStrings(try transcript(recorded, .text, &recorded_tokens), tokens);
    // The same object, as one text of a sequence (RFC 7464 §2.2).
    var sequence_output: [constants.record_len_max]u8 = undefined;
    const sequence = try charm.format_case(Sequence, case, fields, context, &sequence_output);
    try testing.expectEqual(json.constants.record_separator, sequence[0]);
    try testing.expectEqualStrings(ours, sequence[1..]);
    var sequence_tokens: [transcript_len_max]u8 = undefined;
    try testing.expectEqualStrings(tokens, try transcript(sequence, .sequence, &sequence_tokens));
}

/// Writes the tokens of the one JSON text of `record`, a line each, but the value of the member
/// `time`, and returns them.
fn transcript(record: []const u8, framing: json.Framing, output: []u8) ![]const u8 {
    var storage: [constants.record_len_max]u8 = undefined;
    var reader = json.TextReader.init(record, &storage, framing, platform.CpuFeatures.detect());
    try testing.expect(reader.next_text());
    var writer: codec.Writer = .init(output);
    var after_time = false;
    // Each token takes one pass, and a record holds fewer tokens than bytes.
    for (0..record.len) |_| {
        const item = try reader.next() orelse break;
        const skip = after_time and item == .string;
        after_time = item == .name and std.mem.eql(u8, item.name, "time");
        if (skip) continue;
        try writer.write_all(@tagName(item));
        switch (item) {
            .name, .string, .number => |octets| {
                try writer.write_octet(' ');
                try writer.write_all(octets);
            },
            else => {},
        }
        try writer.write_octet('\n');
    }
    try testing.expect(!reader.next_text());
    return writer.written();
}

test "each JSON record of Charm's that stdx writes is Charm's bytes, or a kept difference" {
    inline for (charm.cases) |case| try expect_case(case[0], case[1], case[2]);
}

test "each recorded case is written or listed with its reason, and JSON has no colors" {
    try charm.expect_listed(.json);
}

test "each recorded value is Charm's bytes in JSON, or a kept difference" {
    try charm.expect_values(Json, .json, testdata.json_column);
}

test "a value longer than value_len_max is cut in JSON, where Charm writes it whole" {
    try charm.expect_cut(Json, .json, .{
        .charm = "\"s\":\"" ++ "a" ** charm.long_len ++ "\"",
        .stdx = "\"s\":\"" ++ "a" ** charm.cut_value_len_max ++ "...\"",
    });
}

test "the transcript of a record leaves out the value of time alone" {
    var tokens: [transcript_len_max]u8 = undefined;
    try testing.expectEqualStrings(
        "begin_object\nname time\nname level\nstring time\nname n\nnumber 1\nend_object\n",
        try transcript("{\"time\":\"t\",\"level\":\"time\",\"n\":1}\n", .text, &tokens),
    );
}
