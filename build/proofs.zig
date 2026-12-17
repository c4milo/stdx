//! `zig build verify`: sapo's proofs of the module `utf8`, in tools/proofs/, under CBMC (decision
//! 97). It is not part of `zig build test`: it needs cbmc on the path, which tools/ci.sh looks for.
//! sapo compiles the proofs to C for x86-64 with Zig's C backend, so the step builds `utf8` and
//! `platform` again, as modules that take their target from the proofs.

const std = @import("std");

/// Adds the step. `asking_build_zig` is stdx's build.zig, which names sapo in its manifest.
pub fn add(b: *std.Build, comptime asking_build_zig: type) void {
    const step = b.step("verify", "Prove the sapo proofs in tools/proofs/ under CBMC");
    const sapo_build = b.lazyImport(asking_build_zig, "sapo") orelse return;
    const sapo_dependency = b.lazyDependency("sapo", .{}) orelse return;
    const platform = b.createModule(.{ .root_source_file = b.path("src/platform/platform.zig") });
    const utf8 = b.createModule(.{
        .root_source_file = b.path("src/unicode/utf8/utf8.zig"),
        .imports = &.{.{ .name = "platform", .module = platform }},
    });
    const run = sapo_build.add_proofs(b, sapo_dependency, .{
        .root_source_file = b.path("tools/proofs/utf8_proofs.zig"),
        .imports = &.{.{ .name = "utf8", .module = utf8 }},
    });
    step.dependOn(&run.step);
}
