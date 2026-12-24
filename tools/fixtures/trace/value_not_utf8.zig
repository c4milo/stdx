//! Check fixture for build/trace_refusals.zig: a string that is not UTF-8. The compile MUST fail (decision 100).

const trace = @import("trace");

const Span = trace.Span(.{ .scope = .{ .name = "fixture" }, .name = "span" });

export fn fixture(tracer: *trace.Tracer, number: u64) void {
    var span: Span = .start(tracer, null, 0);
    span.end(&.{ .time = 1 }, .{ .number = number, .path = "\xff" });
}
