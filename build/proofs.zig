//! `zig build verify`: sapo's proofs of the modules `utf8` and `codec`, the `pub const proofs` of
//! each, under CBMC (decision 97 as amended on 2026-12-25). It is not part of `zig build test`. sapo's
//! build takes cbmc from the path, or fetches a bundle of it for the host. sapo compiles the proofs to
//! C for x86-64 with Zig's C backend. So the step roots a module of its own at the root file of each
//! library module, with `platform` and `sapo`. The library's modules receive no package (INV-14).

const std = @import("std");

/// The root files of the modules that hold proofs. Each one names them as `pub const proofs`.
const root_files = [_][]const u8{
    "src/unicode/utf8/utf8.zig",
    "src/codec/codec.zig",
};

/// Adds the step. `asking_build_zig` is stdx's build.zig, which names sapo in its manifest.
pub fn add(b: *std.Build, comptime asking_build_zig: type) void {
    const step = b.step("verify", "Prove the sapo proofs of the utf8 and codec modules under CBMC");
    const sapo_build = b.lazyImport(asking_build_zig, "sapo") orelse return;
    const sapo_dependency = b.lazyDependency("sapo", .{}) orelse return;
    const platform = b.createModule(.{ .root_source_file = b.path("src/platform/platform.zig") });
    for (root_files) |root_file| {
        const run = sapo_build.add_proofs(b, sapo_dependency, .{
            .root_source_file = b.path(root_file),
            .imports = &.{.{ .name = "platform", .module = platform }},
        });
        step.dependOn(&run.step);
    }
}
