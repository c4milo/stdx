//! `Context`: the IDs and the flags of a span, which its children need, in this process or in
//! another one. W3C Trace Context's `traceparent` carries it between processes.

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");

/// The `trace-flags` of W3C Trace Context §3.2.2.5.
pub const Flags = packed struct(u8) {
    /// The span may be recorded (§3.2.2.5.1).
    sampled: bool = false,
    /// The low 7 bytes of the trace ID are random (§3.2.2.5.2).
    random: bool = false,
    /// A vendor sets the other flags to zero (§3.2.2.5.3).
    reserved: u6 = 0,
};

/// Why `parse_traceparent` refuses a text. The caller then starts a new trace (W3C Trace Context
/// §3.2.4).
pub const TraceparentError = error{
    /// The text is not as long as its version asks.
    Length,
    /// The version is "ff", or is not two hex digits.
    Version,
    /// A "-" is missing.
    Delimiter,
    /// A byte is not a lowercase hex digit.
    Digit,
    /// The trace ID is all zeros.
    ZeroTraceId,
    /// The span ID is all zeros.
    ZeroSpanId,
};

const digits_per_byte = 2;

/// The places of the parts of a `traceparent` (W3C Trace Context §3.2.2).
const version_end = 2;
const trace_id_start = version_end + 1;
const trace_id_end = trace_id_start + digits_per_byte * constants.trace_id_len;
const span_id_start = trace_id_end + 1;
const span_id_end = span_id_start + digits_per_byte * constants.span_id_len;
const flags_start = span_id_end + 1;

/// The version that is never valid (W3C Trace Context §3.2.2.1).
const version_invalid = 0xff;

/// What the children of a span need to know of it.
pub const Context = struct {
    trace_id: [constants.trace_id_len]u8 align(@alignOf(u64)),
    span_id: [constants.span_id_len]u8 align(@alignOf(u64)),
    flags: Flags,
    /// The span is in another process: `parse_traceparent` sets it.
    remote: bool = false,

    /// Reads the value of a `traceparent` header. The text can come from the network: a client can
    /// set `sampled` as it likes (W3C Trace Context §3.2.2.5). Where strangers can reach the
    /// program, start a new trace in place of theirs, or clear `flags.sampled`.
    pub fn parse_traceparent(text: []const u8) TraceparentError!Context {
        // Trace Context §3.2.2: version 00 has 55 bytes. §3.2.4: a later version has as many or more.
        if (text.len < constants.traceparent_len) return error.Length;
        const fields = text[0..constants.traceparent_len];
        var version: [1]u8 = undefined;
        // Trace Context §3.2.2.1: the version is two hex digits, and "ff" is invalid.
        read_hex(&version, fields[0..version_end]) catch return error.Version;
        // Trace Context §3.2.2.1.
        if (version[0] == version_invalid) return error.Version;
        if (text.len > constants.traceparent_len) {
            // Trace Context §3.2.4: only a later version may hold more.
            if (version[0] == 0) return error.Length;
            // Trace Context §3.2.4: a "-" comes before what a later version adds.
            if (text[constants.traceparent_len] != '-') return error.Delimiter;
        }
        for ([_]usize{ version_end, trace_id_end, span_id_end }) |place| {
            // Trace Context §3.2.2: a "-" separates the parts.
            if (fields[place] != '-') return error.Delimiter;
        }
        var context: Context = undefined;
        try read_hex(&context.trace_id, fields[trace_id_start..trace_id_end]);
        try read_hex(&context.span_id, fields[span_id_start..span_id_end]);
        var flags: [1]u8 = undefined;
        try read_hex(&flags, fields[flags_start..]);
        // Trace Context §3.2.2.3: a trace ID of zeros is invalid.
        if (std.mem.allEqual(u8, &context.trace_id, 0)) return error.ZeroTraceId;
        // Trace Context §3.2.2.4: a span ID of zeros is invalid.
        if (std.mem.allEqual(u8, &context.span_id, 0)) return error.ZeroSpanId;
        const read: Flags = @bitCast(flags[0]);
        // Trace Context §3.2.4: of a later version, only the sampled flag has a known meaning.
        context.flags = .{ .sampled = read.sampled, .random = read.random and version[0] == 0 };
        context.remote = true;
        return context;
    }

    /// The value of the `traceparent` header that carries this context, of version 00.
    pub fn write_traceparent(context: *const Context) [constants.traceparent_len]u8 {
        assert(context.is_valid());
        var text: [constants.traceparent_len]u8 = "00-".* ++ @as([constants.traceparent_len - trace_id_start]u8, @splat('-'));
        text[trace_id_start..trace_id_end].* = std.fmt.bytesToHex(context.trace_id, .lower);
        text[span_id_start..span_id_end].* = std.fmt.bytesToHex(context.span_id, .lower);
        text[flags_start..].* = std.fmt.bytesToHex([1]u8{@bitCast(context.flags)}, .lower);
        return text;
    }

    /// Whether neither ID is all zeros.
    pub inline fn is_valid(context: *const Context) bool {
        // One comparison for each ID: each span with a parent asks it.
        const trace_id: u128 = @bitCast(context.trace_id);
        const span_id: u64 = @bitCast(context.span_id);
        return trace_id != 0 and span_id != 0;
    }
};

/// Reads two lowercase hex digits for each byte of `bytes` (W3C Trace Context §3.2.2, HEXDIGLC).
fn read_hex(bytes: []u8, digits: []const u8) error{Digit}!void {
    assert(digits.len == digits_per_byte * bytes.len);
    for (bytes, 0..) |*byte, index| {
        const high = try digit_value(digits[digits_per_byte * index]);
        byte.* = high << @bitSizeOf(u4) | try digit_value(digits[digits_per_byte * index + 1]);
    }
}

/// The value of the hex digit "a".
const decimal_base = 10;

fn digit_value(digit: u8) error{Digit}!u8 {
    return switch (digit) {
        '0'...'9' => digit - '0',
        'a'...'f' => digit - 'a' + decimal_base,
        else => error.Digit,
    };
}

const testing = std.testing;

/// The example of W3C Trace Context §3.2.3.
const example = "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01";

test "a traceparent reads and writes back the same" {
    const context = try Context.parse_traceparent(example);
    try testing.expectEqualSlices(u8, "\x4b\xf9\x2f\x35\x77\xb3\x4d\xa6\xa3\xce\x92\x9d\x0e\x0e\x47\x36", &context.trace_id);
    try testing.expectEqualSlices(u8, "\x00\xf0\x67\xaa\x0b\xa9\x02\xb7", &context.span_id);
    try testing.expectEqual(Flags{ .sampled = true }, context.flags);
    try testing.expect(context.remote);
    try testing.expectEqualStrings(example, &context.write_traceparent());
    const both = try Context.parse_traceparent(example[0 .. example.len - 1] ++ "3");
    try testing.expectEqual(Flags{ .sampled = true, .random = true }, both.flags);
    try testing.expectEqualStrings("03", both.write_traceparent()[flags_start..]);
}

test "an unknown flag is not passed on" {
    const context = try Context.parse_traceparent(example[0..flags_start] ++ "fe");
    try testing.expectEqual(Flags{ .random = true }, context.flags);
}

test "a later version gives its IDs and the sampled flag alone" {
    const later = "cc" ++ example[version_end..flags_start] ++ "03";
    for ([_][]const u8{ later, later ++ "-", later ++ "-what-the-future-holds" }) |text| {
        const context = try Context.parse_traceparent(text);
        try testing.expectEqual(Flags{ .sampled = true }, context.flags);
        try testing.expectEqualStrings(example, &context.write_traceparent());
    }
    try testing.expectError(error.Delimiter, Context.parse_traceparent(later ++ ".more"));
}

test "a context with an ID of zeros is not valid" {
    const known = try Context.parse_traceparent(example);
    var context = known;
    context.trace_id = @splat(0);
    try testing.expect(!context.is_valid());
    context = known;
    context.span_id = @splat(0);
    try testing.expect(!context.is_valid());
    // One bit is enough.
    context.span_id[constants.span_id_len - 1] = 1;
    try testing.expect(context.is_valid());
}

test "each cause of a refusal has its error" {
    const cases = [_]struct { TraceparentError, []const u8 }{
        .{ error.Length, "" },
        .{ error.Length, example[0 .. example.len - 1] },
        .{ error.Length, example ++ "-" },
        .{ error.Version, "ff" ++ example[version_end..] },
        .{ error.Version, "0g" ++ example[version_end..] },
        .{ error.Digit, "00-4BF92F3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01" },
        .{ error.Digit, "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b/-01" },
        .{ error.Digit, "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-0:" },
        .{ error.Digit, "00-4bf92f3577b34da6a3ce929d0e0e473`-00f067aa0ba902b7-01" },
        .{ error.ZeroTraceId, "00-00000000000000000000000000000000-00f067aa0ba902b7-01" },
        .{ error.ZeroSpanId, "00-4bf92f3577b34da6a3ce929d0e0e4736-0000000000000000-01" },
    };
    for (cases) |case| try testing.expectError(case[0], Context.parse_traceparent(case[1]));
    for ([_]usize{ version_end, trace_id_end, span_id_end }) |place| {
        var text = example.*;
        text[place] = '0';
        try testing.expectError(error.Delimiter, Context.parse_traceparent(&text));
    }
}
