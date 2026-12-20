//! `zig build test-differential-json`: the `json` module's value encoder against Zig's `std.json`,
//! byte for byte (tools/differential/json_value.zig, decision 98). `std.json` comes with Zig, so
//! the check needs no package and no `-Doracles`, and `zig build test` runs it.
const std = @import("std");
const modules = @import("modules.zig");

/// The step that runs the check. It runs on the host in Debug, as every tool's tests do, over a
/// library graph of its own.
pub fn add(b: *std.Build) *std.Build.Step {
    const step = b.step("test-differential-json", "Hold the json value encoder's text to std.json's, byte for byte");
    const graph = modules.add(b, .{ .target = b.graph.host, .optimize = .Debug, .visibility = .private });
    const module = b.createModule(.{
        .root_source_file = b.path("tools/differential/json_value.zig"),
        .target = b.graph.host,
        .optimize = .Debug,
    });
    module.addImport("json", graph.json);
    // The seeded draws, the statuses of a call, and the CPU features an encoder takes.
    module.addImport("codec", graph.codec);
    module.addImport("platform", graph.platform);
    const tests = b.addTest(.{ .name = "differential_json", .root_module = module });
    step.dependOn(&b.addRunArtifact(tests).step);
    return step;
}
