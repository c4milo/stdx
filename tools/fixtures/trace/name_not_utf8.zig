//! Check fixture for build/trace_refusals.zig: a name of a span that is not UTF-8. The compile MUST fail (decision 100).

const trace = @import("trace");

const Span = trace.Span(.{ .scope = .{ .name = "fixture" }, .name = "\xff" });

export fn fixture(tracer: *trace.Tracer) void {
    var span: Span = .start(tracer, null, 0);
    span.end(&.{ .time = 1 }, .{});
}
