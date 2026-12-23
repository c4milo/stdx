//! `zig build bench-template -Doracles`'s program: bench/template/template.zig, which times what a
//! page of the `template` module takes to write (design §8 step 67). Split from build/oracle.zig,
//! which wires it into its step. It reads no corpus and links no oracle.
const std = @import("std");
const modules = @import("modules.zig");

/// Built as the other benchmarks build stdx: for the architecture's baseline CPU and ReleaseSafe.
pub fn add(b: *std.Build, step: *std.Build.Step, timing: *std.Build.Module, graph: modules.Modules, baseline: std.Build.ResolvedTarget) void {
    const module = b.createModule(.{
        .root_source_file = b.path("bench/template/template.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
    });
    module.addImport("timing", timing);
    module.addImport("template", graph.template);
    const program = b.addExecutable(.{ .name = "bench_template", .root_module = module });
    b.installArtifact(program);
    const run = b.addRunArtifact(program);
    run.has_side_effects = true;
    step.dependOn(&run.step);
}
