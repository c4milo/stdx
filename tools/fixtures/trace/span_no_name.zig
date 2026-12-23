//! Check fixture for build/trace_refusals.zig: a span with no name. The compile MUST fail (decision 100).

const trace = @import("trace");

const Span = trace.Span(.{ .scope = .{ .name = "fixture" }, .name = "" });

export fn fixture(tracer: *trace.Tracer) void {
    var span: Span = .start(tracer, null, 0);
    span.end(&.{ .time = 1 }, .{});
}
