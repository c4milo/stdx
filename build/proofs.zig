//! `zig build verify`: sapo's proofs of `utf8`, `codec`, `uuid`, `zlib` and `gzip` under CBMC
//! (decision 97 as amended on 2026-12-25). It is not part of `zig build test`. sapo's build takes cbmc
//! from the path, or fetches a bundle of it for the host. sapo compiles the proofs to C for x86-64
//! with Zig's C backend. So the step makes modules of its own over the files of the library. The
//! library's modules receive no package (INV-14).

const std = @import("std");
const Modules = @import("modules.zig").Modules;

/// The root files of the modules that name their proofs as `pub const proofs`.
const root_files = [_][]const u8{
    "src/unicode/utf8/utf8.zig",
    "src/codec/codec.zig",
    "src/uuid/uuid.zig",
};

/// The containers, whose proofs read private functions of their module. The proofs of each one stand
/// in `<name>_proofs.zig` beside it.
const containers = [_][]const u8{ "zlib", "gzip" };

/// Adds the step. `asking_build_zig` is stdx's build.zig, which names sapo in its manifest.
pub fn add(b: *std.Build, comptime asking_build_zig: type, graph: Modules) void {
    const step = b.step("verify", "Prove the sapo proofs of utf8, codec, uuid, zlib and gzip under CBMC");
    const sapo_build = b.lazyImport(asking_build_zig, "sapo") orelse return;
    const sapo_dependency = b.lazyDependency("sapo", .{}) orelse return;
    const platform: std.Build.Module.Import = .{ .name = "platform", .module = graph.platform };
    for (root_files) |root_file| {
        const run = sapo_build.add_proofs(b, sapo_dependency, .{ .root_source_file = b.path(root_file), .imports = &.{platform} });
        step.dependOn(&run.step);
    }
    const codec: std.Build.Module.Import = .{ .name = "codec", .module = graph.codec };
    const hash: std.Build.Module.Import = .{ .name = "hash", .module = graph.hash };
    // The real decoder's window and tables are too large for these proofs.
    const deflate = b.createModule(.{ .root_source_file = b.path("src/compress/deflate/deflate_stand_in.zig"), .imports = &.{ platform, codec } });
    for (containers) |name| {
        const container = b.createModule(.{
            .root_source_file = b.path(b.fmt("src/compress/{s}/{s}.zig", .{ name, name })),
            .imports = &.{ platform, codec, hash, .{ .name = "deflate", .module = deflate } },
        });
        const run = sapo_build.add_proofs(b, sapo_dependency, .{
            .root_source_file = b.path(b.fmt("src/compress/{s}/{s}_proofs.zig", .{ name, name })),
            .imports = &.{ .{ .name = name, .module = container }, hash },
            .private_imports = &.{name},
        });
        step.dependOn(&run.step);
    }
}
