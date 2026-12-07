//! `zig build log-ring-check`: design §8 step 48's check of the ring across threads (decision 91).
//! tools/log_ring_check.zig runs a producer thread, a drain thread and a thread that sets the
//! level, over rounds that it draws from seeds. `zig build test` runs it, so it runs on every CI
//! runner (decision 19). `zig build log-ring-check -- <first seed> <rounds>` runs other rounds.
//!
//! The check builds for the build's target, as the unit tests do. For a Linux target, the check and
//! the `log` module build with ThreadSanitizer, which needs libc. Zig 0.16.0 builds no libc++ on
//! macOS, and ThreadSanitizer's runtime needs it, so there the check builds without it. The check
//! builds ReleaseSafe, the mode of a program in production.
const std = @import("std");
const modules = @import("modules.zig");

/// The check's step, and the step that runs the tool's own tests.
pub const Steps = struct { check: *std.Build.Step, tests: *std.Build.Step };

pub fn add(b: *std.Build, target: std.Build.ResolvedTarget) Steps {
    const check = b.step("log-ring-check", "Run the log ring's producer, drain and level threads over seeded rounds");
    const sanitize = target.result.os.tag == .linux;
    const tool = b.addExecutable(.{ .name = "log_ring_check", .root_module = tool_module(b, target, sanitize) });
    const run = b.addRunArtifact(tool);
    if (b.args) |args| run.addArgs(args);
    check.dependOn(&run.step);
    const tests = b.addTest(.{ .name = "log_ring_check", .root_module = tool_module(b, target, false) });
    return .{ .check = check, .tests = &b.addRunArtifact(tests).step };
}

/// The check's root module, with `log` from a graph with no `crypto`, built for `target`.
fn tool_module(b: *std.Build, target: std.Build.ResolvedTarget, sanitize: bool) *std.Build.Module {
    const optimize: std.builtin.OptimizeMode = .ReleaseSafe;
    const graph = modules.add(b, .{ .target = target, .optimize = optimize, .visibility = .private });
    const libc: ?bool = if (sanitize) true else null;
    graph.log.sanitize_thread = sanitize;
    graph.log.link_libc = libc;
    const module = b.createModule(.{
        .root_source_file = b.path("tools/log_ring_check.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = libc,
        .sanitize_thread = sanitize,
    });
    module.addImport("log", graph.log);
    return module;
}
