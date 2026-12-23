//! `zig build instructions` and `zig build instructions-rewrite`: pepegrillo's `instructions` tool
//! over the hot paths of two modules. `tools/instructions.zig` counts `bench/log/log_count.zig`, the
//! proof of decision 91. `tools/instructions_template.zig` counts `bench/template/template_count.zig`
//! (decision 102). Each program and each tool build ReleaseSafe for the build's target at its
//! baseline CPU, so each runner of one architecture counts the same code: a baseline names the target
//! and not the CPU. `zig build test` builds the programs and the tools, and runs the tools' tests over
//! the baselines. The count needs valgrind, on Linux. On a Mac, `-Dtarget=aarch64-linux-gnu` builds
//! each for a Linux container.
const std = @import("std");
const modules = @import("modules.zig");

/// One module's count: the tool that names its cases, the program that runs them, and the baseline,
/// which the tool's tests read too.
const Count = struct { module: []const u8, tool: []const u8, program: []const u8, baseline: []const u8 };

const counts = [_]Count{
    .{ .module = "log", .tool = "tools/instructions.zig", .program = "bench/log/log_count.zig", .baseline = "bench/instructions.zon" },
    .{ .module = "template", .tool = "tools/instructions_template.zig", .program = "bench/template/template_count.zig", .baseline = "bench/instructions_template.zon" },
};

const Steps = struct { check: *std.Build.Step, rewrite: *std.Build.Step, tests: *std.Build.Step };

/// Adds the two steps, and returns the step that runs the tools' own tests.
pub fn add(b: *std.Build, build_target: std.Build.ResolvedTarget, pepegrillo: *std.Build.Module, test_step: *std.Build.Step) *std.Build.Step {
    const target = b.resolveTargetQuery(.{
        .cpu_arch = build_target.result.cpu.arch,
        .os_tag = build_target.result.os.tag,
        .abi = build_target.result.abi,
        .cpu_model = .baseline,
    });
    const graph = modules.add(b, .{ .target = target, .optimize = .ReleaseSafe, .visibility = .private });
    const steps: Steps = .{
        .check = b.step("instructions", "Hold each case of the hot paths of log and template to the instructions of one call (Linux, valgrind)"),
        .rewrite = b.step("instructions-rewrite", "Write the instructions of each case anew to bench/instructions*.zon (Linux, valgrind)"),
        .tests = b.allocator.create(std.Build.Step) catch @panic("OOM"),
    };
    steps.tests.* = .init(.{ .id = .custom, .name = "the tests of the instruction counts", .owner = b });
    inline for (counts) |count| add_count(b, count, @field(graph, count.module), pepegrillo, steps, test_step);
    return steps.tests;
}

fn add_count(b: *std.Build, comptime count: Count, counted: *std.Build.Module, pepegrillo: *std.Build.Module, steps: Steps, test_step: *std.Build.Step) void {
    const target = counted.resolved_target;
    const program_module = b.createModule(.{ .root_source_file = b.path(count.program), .target = target, .optimize = .ReleaseSafe });
    program_module.addImport(count.module, counted);
    const program = b.addExecutable(.{ .name = count.module ++ "_count", .root_module = program_module });
    const tool = b.createModule(.{ .root_source_file = b.path(count.tool), .target = target, .optimize = .ReleaseSafe });
    tool.addImport("pepegrillo", pepegrillo);
    tool.addAnonymousImport("instructions_baseline", .{ .root_source_file = b.path(count.baseline) });
    const name = std.fs.path.stem(count.tool);
    const instructions = b.addExecutable(.{ .name = name, .root_module = tool });
    test_step.dependOn(&program.step);
    test_step.dependOn(&instructions.step);
    steps.check.dependOn(&run_count(b, instructions, program, &.{}).step);
    steps.rewrite.dependOn(&run_count(b, instructions, program, &.{"--rewrite"}).step);
    steps.tests.dependOn(&b.addRunArtifact(b.addTest(.{ .name = name, .root_module = tool })).step);
}

/// A run of the tool over its program. The baseline is a file that the build does not track, so it
/// runs each time.
fn run_count(b: *std.Build, instructions: *std.Build.Step.Compile, program: *std.Build.Step.Compile, arguments: []const []const u8) *std.Build.Step.Run {
    const run = b.addRunArtifact(instructions);
    run.addArgs(arguments);
    run.addArtifactArg(program);
    run.setCwd(b.path("."));
    run.has_side_effects = true;
    return run;
}
