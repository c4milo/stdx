//! `zig build instructions` and `zig build instructions-rewrite`: pepegrillo's `instructions` tool
//! over `bench/log/log_count.zig` (tools/instructions.zig), the proof of decision 91. The program
//! and the tool build ReleaseSafe for the build's target at its baseline CPU, so each runner of one
//! architecture counts the same code: the baseline names the target and not the CPU. `zig build
//! test` builds the program and the tool, and runs the tool's tests over the baseline. The count
//! needs valgrind, on Linux. On a Mac, `-Dtarget=aarch64-linux-gnu` builds both for a Linux
//! container.
const std = @import("std");
const modules = @import("modules.zig");

/// The baseline, which the tool's tests read too.
const baseline = "bench/instructions.zon";

/// Adds the two steps, and returns the step that runs the tool's own tests.
pub fn add(b: *std.Build, build_target: std.Build.ResolvedTarget, pepegrillo: *std.Build.Module, test_step: *std.Build.Step) *std.Build.Step {
    const target = b.resolveTargetQuery(.{
        .cpu_arch = build_target.result.cpu.arch,
        .os_tag = build_target.result.os.tag,
        .abi = build_target.result.abi,
        .cpu_model = .baseline,
    });
    const graph = modules.add(b, .{ .target = target, .optimize = .ReleaseSafe, .visibility = .private });
    const program_module = b.createModule(.{
        .root_source_file = b.path("bench/log/log_count.zig"),
        .target = target,
        .optimize = .ReleaseSafe,
    });
    program_module.addImport("log", graph.log);
    const program = b.addExecutable(.{ .name = "log_count", .root_module = program_module });
    const tool = b.createModule(.{
        .root_source_file = b.path("tools/instructions.zig"),
        .target = target,
        .optimize = .ReleaseSafe,
    });
    tool.addImport("pepegrillo", pepegrillo);
    tool.addAnonymousImport("instructions_baseline", .{ .root_source_file = b.path(baseline) });
    const instructions = b.addExecutable(.{ .name = "instructions", .root_module = tool });
    test_step.dependOn(&program.step);
    test_step.dependOn(&instructions.step);

    // The baseline is a file that the build does not track, so both steps run each time.
    const check_step = b.step("instructions", "Hold each case of the log's hot path to the instructions of one call (Linux, valgrind)");
    const check = b.addRunArtifact(instructions);
    check.addArtifactArg(program);
    check.setCwd(b.path("."));
    check.has_side_effects = true;
    check_step.dependOn(&check.step);
    const rewrite_step = b.step("instructions-rewrite", "Write the instructions of each case anew to bench/instructions.zon (Linux, valgrind)");
    const rewrite = b.addRunArtifact(instructions);
    rewrite.addArg("--rewrite");
    rewrite.addArtifactArg(program);
    rewrite.setCwd(b.path("."));
    rewrite.has_side_effects = true;
    rewrite_step.dependOn(&rewrite.step);

    const tests = b.addTest(.{ .name = "instructions", .root_module = tool });
    return &b.addRunArtifact(tests).step;
}
