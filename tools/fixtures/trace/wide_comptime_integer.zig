//! Check fixture for build/trace_refusals.zig: an integer above the greatest u64. The compile MUST fail (decision 100).

const trace = @import("trace");

const Span = trace.Span(.{ .scope = .{ .name = "fixture" }, .name = "span" });

export fn fixture(tracer: *trace.Tracer, number: u64) void {
    var span: Span = .start(tracer, null, 0);
    span.end(&.{ .time = 1 }, .{ .number = number, .limit = 1 << 64 });
}
