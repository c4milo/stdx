//! Check fixture for build/trace_refusals.zig: a scope with no name. The compile MUST fail (decision 100).

const trace = @import("trace");

const Span = trace.Span(.{ .scope = .{ .name = "" }, .name = "span" });

export fn fixture(tracer: *trace.Tracer) void {
    var span: Span = .start(tracer, null, 0);
    span.end(&.{ .time = 1 }, .{});
}
