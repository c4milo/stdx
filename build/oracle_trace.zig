//! `zig build bench-trace -Doracles`'s program: bench/trace/trace.zig, which times what a span of
//! the `trace` module costs (design §8 step 65). Split from build/oracle.zig, which wires it into
//! its step. It reads no corpus and links no oracle.
const std = @import("std");
const modules = @import("modules.zig");

/// The program twice, built as the other benchmarks build stdx: for the architecture's baseline CPU
/// and ReleaseSafe. The first links no libc, and the second links it to read libc's clock.
pub fn add(b: *std.Build, step: *std.Build.Step, timing: *std.Build.Module, graph: modules.Modules, baseline: std.Build.ResolvedTarget) void {
    const first = add_program(b, "bench_trace", null, timing, graph, baseline);
    const second = add_program(b, "bench_trace_libc", true, timing, graph, baseline);
    // One program at a time: both would share the core, and the tables stand in this order.
    second.step.dependOn(&first.step);
    step.dependOn(&second.step);
}

fn add_program(b: *std.Build, name: []const u8, link_libc: ?bool, timing: *std.Build.Module, graph: modules.Modules, baseline: std.Build.ResolvedTarget) *std.Build.Step.Run {
    const module = b.createModule(.{
        .root_source_file = b.path("bench/trace/trace.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
        .link_libc = link_libc,
    });
    module.addImport("timing", timing);
    module.addImport("log", graph.log);
    module.addImport("trace", graph.trace);
    const program = b.addExecutable(.{ .name = name, .root_module = module });
    b.installArtifact(program);
    const run = b.addRunArtifact(program);
    run.has_side_effects = true;
    return run;
}
