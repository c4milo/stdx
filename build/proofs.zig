//! `zig build verify`: sapo's proofs of the module `utf8`, its `pub const proofs`, under CBMC
//! (decision 97 as amended on 2026-12-17). It is not part of `zig build test`. sapo's build takes
//! cbmc from the path, or fetches a bundle of it for the host. sapo compiles the proofs to C for
//! x86-64 with Zig's C backend. So the step roots a module of its own at `utf8.zig`, with
//! `platform` and `sapo`. The library's module `utf8` receives no package (INV-14).

const std = @import("std");

/// Adds the step. `asking_build_zig` is stdx's build.zig, which names sapo in its manifest.
pub fn add(b: *std.Build, comptime asking_build_zig: type) void {
    const step = b.step("verify", "Prove the sapo proofs of the utf8 module under CBMC");
    const sapo_build = b.lazyImport(asking_build_zig, "sapo") orelse return;
    const sapo_dependency = b.lazyDependency("sapo", .{}) orelse return;
    const platform = b.createModule(.{ .root_source_file = b.path("src/platform/platform.zig") });
    const run = sapo_build.add_proofs(b, sapo_dependency, .{
        .root_source_file = b.path("src/unicode/utf8/utf8.zig"),
        .imports = &.{.{ .name = "platform", .module = platform }},
    });
    step.dependOn(&run.step);
}
