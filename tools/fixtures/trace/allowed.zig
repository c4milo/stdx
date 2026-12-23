//! The control of `zig build trace-refusals-check` (build/trace_refusals.zig): a span with an
//! attribute of each type that decision 100 allows, and a resource. The compile must succeed, or the
//! refusals that fail prove nothing.

const trace = @import("trace");

const Span = trace.Span(.{ .scope = .{ .name = "fixture", .version = "1" }, .name = "span é", .kind = .client });
const Method = enum { get, post };
const Code = enum(u16) { ok = 200, _ };

export fn fixture(tracer: *trace.Tracer, bytes: [*]const u8, len: usize, number: i64) usize {
    var span: Span = .start(tracer, null, 0);
    const string = bytes[0..len];
    span.end(&.{ .time = 1, .status = .err, .message = string, .name = string }, .{
        .boolean = number > 0,
        .unsigned = @as(u64, @intCast(len)),
        .signed = number,
        .narrow = @as(u3, 1),
        .float = @as(f64, @floatFromInt(number)),
        .literal_float = 0.5,
        .literal = 200,
        .method = Method.get,
        .code = @as(Code, @enumFromInt(len % 1000)),
        .tag = .literal,
        .failure = error.Refused,
        .string = string,
        .text = "literal é",
        .array = bytes[0..4].*,
        .pointer_to_array = bytes[0..4],
        .optional = @as(?u16, if (number > 0) 1 else null),
        .optional_string = @as(?[]const u8, string),
        .none = null,
    });
    var buffer: [256]u8 = undefined;
    const resource = trace.encode_resource(&buffer, .{ .@"service.name" = string, .count = 1 }) catch return 0;
    return resource.len;
}
