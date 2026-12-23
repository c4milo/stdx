//! `zig build trace-ring-check`: design §8 step 65's check of a tracer's ring across threads
//! (decision 100). tools/trace_ring_check.zig runs a thread that makes spans and a thread that takes
//! them, over rounds that it draws from seeds. `zig build test` runs it. `zig build
//! trace-ring-check -- <first seed> <rounds>` runs other rounds.
//!
//! For a Linux target, the check and the `trace` module build with ThreadSanitizer, which needs
//! libc. Elsewhere the check builds without it, as `log-ring-check` does (build/log_ring_check.zig).
const std = @import("std");
const modules = @import("modules.zig");

pub fn add(b: *std.Build, target: std.Build.ResolvedTarget) *std.Build.Step {
    const check = b.step("trace-ring-check", "Run a tracer's two threads over seeded rounds");
    const optimize: std.builtin.OptimizeMode = .ReleaseSafe;
    const graph = modules.add(b, .{ .target = target, .optimize = optimize, .visibility = .private });
    const sanitize = target.result.os.tag == .linux;
    const libc: ?bool = if (sanitize) true else null;
    graph.trace.sanitize_thread = sanitize;
    graph.trace.link_libc = libc;
    // The tests of `trace` hold the reader too, and a file belongs to one module: a copy serves here.
    const reader = b.addWriteFiles().addCopyFile(b.path("src/trace/otlp_reader_test.zig"), "otlp_reader.zig");
    const options: std.Build.Module.CreateOptions = .{
        .root_source_file = b.path("tools/trace_ring_check.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = libc,
        .sanitize_thread = sanitize,
        .imports = &.{
            .{ .name = "trace", .module = graph.trace },
            .{ .name = "otlp_reader", .module = b.createModule(.{
                .root_source_file = reader,
                .target = target,
                .optimize = optimize,
                .sanitize_thread = sanitize,
                .link_libc = libc,
            }) },
        },
    };
    const run = b.addRunArtifact(b.addExecutable(.{ .name = "trace_ring_check", .root_module = b.createModule(options) }));
    if (b.args) |args| run.addArgs(args);
    check.dependOn(&run.step);
    return check;
}
