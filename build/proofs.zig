//! `zig build verify`: sapo's proofs under CBMC (decision 97 as amended on 2026-12-25), of the files
//! that this one lists. It is not part of `zig build test`. sapo's build takes cbmc from the path, or
//! fetches a bundle of it for the host, with Kissat and Z3. A host with a cbmc of its own takes Kissat
//! and Z3 from the bundle where the path has none. `proof_version_7` of `uuid` needs Z3. sapo compiles
//! the proofs to C for x86-64 with Zig's C backend. So the step makes modules of its own over the files
//! of the library. The library's modules receive no package (INV-14).

const std = @import("std");
const Modules = @import("modules.zig").Modules;

/// The root files of the proofs that need no other module than `platform`: a module that names its
/// proofs as `pub const proofs`, or a file of proofs that calls public names alone.
const root_files = [_][]const u8{
    "src/unicode/utf8/utf8.zig",
    "src/codec/codec.zig",
    "src/uuid/uuid_proofs.zig",
    "src/rate_limit/rate_limit_proofs.zig",
};

/// The MiB that a proof may hold. sapo's own limit, 4096, lets fewer proofs run at once.
const memory_mib = 1024;

/// Adds the step. `asking_build_zig` is stdx's build.zig, which names sapo in its manifest.
pub fn add(b: *std.Build, comptime asking_build_zig: type, graph: Modules) void {
    const step = b.step("verify", "Prove the sapo proofs that build/proofs.zig lists under CBMC");
    const sapo_build = b.lazyImport(asking_build_zig, "sapo") orelse return;
    const sapo_dependency = b.lazyDependency("sapo", .{}) orelse return;
    const platform: std.Build.Module.Import = .{ .name = "platform", .module = graph.platform };
    const codec: std.Build.Module.Import = .{ .name = "codec", .module = graph.codec };
    const hash: std.Build.Module.Import = .{ .name = "hash", .module = graph.hash };
    for (root_files) |root_file| {
        const run = sapo_build.add_proofs(b, sapo_dependency, .{
            .root_source_file = b.path(root_file),
            .imports = &.{platform},
            .memory_mib = memory_mib,
        });
        step.dependOn(&run.step);
    }
    // The real decoder's window and tables are too large for the proofs of the containers.
    const stand_in = b.createModule(.{ .root_source_file = b.path("src/compress/deflate/deflate_stand_in.zig"), .imports = &.{ platform, codec } });
    // The proofs of a container stand beside it, and read private functions of its module.
    for ([_][]const u8{ "zlib", "gzip" }, [_]*std.Build.Module{ graph.zlib, graph.gzip }) |name, library_module| {
        const container = b.createModule(.{ .root_source_file = library_module.root_source_file });
        for (library_module.import_table.keys(), library_module.import_table.values()) |import_name, module| {
            container.addImport(import_name, if (std.mem.eql(u8, import_name, "deflate")) stand_in else module);
        }
        const run = sapo_build.add_proofs(b, sapo_dependency, .{
            .root_source_file = b.path(b.fmt("src/compress/{s}/{s}_proofs.zig", .{ name, name })),
            .imports = &.{ .{ .name = name, .module = container }, codec, hash },
            .private_imports = &.{name},
            .memory_mib = memory_mib,
        });
        step.dependOn(&run.step);
    }
    add_json(b, step, sapo_build, sapo_dependency, graph);
    add_xml(b, step, sapo_build, sapo_dependency, graph);
}

/// A module of its own for the proofs, with the root file and the imports of a module of the library.
fn copy_of(b: *std.Build, library_module: *std.Build.Module) *std.Build.Module {
    const copy = b.createModule(.{ .root_source_file = library_module.root_source_file });
    for (library_module.import_table.keys(), library_module.import_table.values()) |name, module| copy.addImport(name, module);
    return copy;
}

/// The proofs of the loops of `xml`, which stand beside its root file and read its private functions.
fn add_xml(b: *std.Build, step: *std.Build.Step, comptime sapo_build: type, sapo_dependency: *std.Build.Dependency, graph: Modules) void {
    const xml = copy_of(b, graph.xml);
    const run = sapo_build.add_proofs(b, sapo_dependency, .{
        .root_source_file = b.path("src/encoding/xml/scan_proofs.zig"),
        .imports = &.{.{ .name = "xml", .module = xml }},
        .private_imports = &.{"xml"},
        .memory_mib = memory_mib,
    });
    step.dependOn(&run.step);
}

/// The proofs of the readers of `json`, which stand beside its root file and read its private functions.
const json_proofs = [_][]const u8{ "number", "string", "escape", "scan" };

fn add_json(b: *std.Build, step: *std.Build.Step, comptime sapo_build: type, sapo_dependency: *std.Build.Dependency, graph: Modules) void {
    const json = copy_of(b, graph.json);
    for (json_proofs) |name| {
        const run = sapo_build.add_proofs(b, sapo_dependency, .{
            .root_source_file = b.path(b.fmt("src/encoding/json/{s}_proofs.zig", .{name})),
            .imports = &.{
                .{ .name = "json", .module = json },
                .{ .name = "codec", .module = graph.codec },
                .{ .name = "utf8", .module = graph.utf8 },
            },
            .private_imports = &.{"json"},
            .memory_mib = memory_mib,
        });
        step.dependOn(&run.step);
    }
}
