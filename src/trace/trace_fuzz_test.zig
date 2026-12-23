//! The fuzz property of `trace`: whatever the values of a span hold, the request is protobuf that
//! the reader of otlp_reader_test.zig takes, each string in it is UTF-8, and each value that was
//! UTF-8 and short enough arrives as it was. The same bytes, read as a `traceparent`, are refused
//! or give a context that writes and reads back the same.

const std = @import("std");
const testing = std.testing;
const fuzz_input = @import("fuzz_input");
const trace = @import("trace.zig");
const reader = @import("otlp_reader_test.zig");

const constants = trace.constants;

const Drawn = trace.Span(.{ .scope = .{ .name = "fuzz" }, .name = "drawn" });

const value_len_max = 64;
const text_len_max = 100;

fn expect_text(sent: []const u8, len_max: usize, received: []const u8) !void {
    try testing.expect(received.len <= @min(sent.len, len_max));
    if (sent.len <= len_max and std.unicode.utf8ValidateSlice(sent)) try testing.expectEqualStrings(sent, received);
}

fn check_span(text: []const u8, number: u64) !void {
    var storage: [constants.storage_len_min]u8 align(constants.record_align) = undefined;
    var tracer: trace.Tracer = undefined;
    tracer.init(&storage, "0123456789abcdefghijklmn", &.{ .value_len_max = value_len_max });
    var span: Drawn = .start(&tracer, null, number);
    const some: ?[]const u8 = if (number & 1 == 0) text else null;
    span.end(&.{ .time = number, .status = .err, .message = text, .name = text }, .{
        .text = text,
        .number = number,
        .signed = @as(i64, @bitCast(number)),
        .double = @as(f64, @bitCast(number)),
        .some = some,
    });
    var buffer: [constants.batch_len_min]u8 = undefined;
    var batch: trace.Batch = undefined;
    try batch.init(&buffer, "");
    try testing.expectEqual(.all, batch.take(&tracer));
    var request: reader.Request = undefined;
    try reader.read(&request, batch.finish().?);
    try testing.expectEqual(1, request.len);
    const received = &request.spans[0];
    if (text.len > 0) try expect_text(text, constants.text_len_max, received.name);
    try expect_text(text, constants.text_len_max, received.message);
    try expect_text(text, value_len_max, (try received.attributes.get("text")).?.string);
    try testing.expectEqual(@as(i64, @bitCast(number)), (try received.attributes.get("signed")).?.integer);
    try testing.expectEqual(number, @as(u64, @bitCast((try received.attributes.get("double")).?.double)));
    try testing.expectEqual(some != null, try received.attributes.get("some") != null);
}

fn check_traceparent(text: []const u8) !void {
    const context = trace.Context.parse_traceparent(text) catch return;
    try testing.expect(context.is_valid());
    const written = context.write_traceparent();
    try testing.expectEqual(context, try trace.Context.parse_traceparent(&written));
    // The IDs go out as they came.
    try testing.expectEqualStrings(text["00".len..][0 .. constants.traceparent_len - "0000".len], written["00".len..][0 .. constants.traceparent_len - "0000".len]);
}

fn property(_: void, smith: *testing.Smith) !void {
    var buffer: [text_len_max]u8 = undefined;
    const text = buffer[0..smith.slice(&buffer)];
    try check_traceparent(text);
    try check_span(text, smith.value(u64));
}

test "whatever a span holds, the request is protobuf with UTF-8 strings" {
    try testing.fuzz({}, property, .{ .corpus = fuzz_input.slices(&.{
        "",
        "plain",
        "\xff\xc3",
        "\u{e9}\u{20ac}",
        "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01",
        "cc-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-03-later",
    }) });
}
