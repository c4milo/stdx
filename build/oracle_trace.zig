//! `zig build bench-trace -Doracles`'s program: bench/trace/trace.zig, which times what a span of
//! the `trace` module costs (design §8 step 65). Split from build/oracle.zig, which wires it into
//! its step. It reads no corpus and links no oracle.
const std = @import("std");
const modules = @import("modules.zig");

/// The program, built as the other benchmarks build stdx: for the architecture's baseline CPU and
/// ReleaseSafe.
pub fn add(b: *std.Build, step: *std.Build.Step, timing: *std.Build.Module, graph: modules.Modules, baseline: std.Build.ResolvedTarget) void {
    const module = b.createModule(.{
        .root_source_file = b.path("bench/trace/trace.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
    });
    module.addImport("timing", timing);
    module.addImport("log", graph.log);
    module.addImport("trace", graph.trace);
    const program = b.addExecutable(.{ .name = "bench_trace", .root_module = module });
    b.installArtifact(program);
    const run = b.addRunArtifact(program);
    run.has_side_effects = true;
    step.dependOn(&run.step);
}
