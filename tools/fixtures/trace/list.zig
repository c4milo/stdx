//! Check fixture for build/trace_refusals.zig: an array of numbers. The compile MUST fail (decision 100).

const trace = @import("trace");

const Span = trace.Span(.{ .scope = .{ .name = "fixture" }, .name = "span" });

export fn fixture(tracer: *trace.Tracer, number: u32) void {
    var span: Span = .start(tracer, null, 0);
    span.end(&.{ .time = 1 }, .{ .counts = [2]u32{ number, number } });
}
