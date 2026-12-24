//! The two steps of `toml` that read lazy packages (decision 105, design §8 step 70), so both need
//! `-Doracles`:
//!
//! - `zig build toml-suite` holds the parser to toml-test, the test suite of the TOML project
//!   (tools/differential/toml_suite.zig).
//! - `zig build bench-toml` times it beside nine other parsers (bench/toml/toml.zig). cargo builds the Rust
//!   crates and go the Go packages, each from its pinned sources under bench/toml/. The parsers in C, C++
//!   and Zig are lazy packages of build.zig.zon, but for teptris. Each is built ReleaseFast, or in its release form, for the
//!   architecture's baseline CPU (decision 75).
const std = @import("std");
const modules = @import("modules.zig");
const toolchains = @import("oracle_toolchains.zig");

/// teptris's release on PyPI, which holds the whole library in C. PyPI names no type of an archive in its
/// answer, and Zig's fetcher then refuses it, so tools/corpus/fetch.sh fetches this one.
const teptris_url = "https://files.pythonhosted.org/packages/11/da/d0dbfd4222294568c69fa4022a7a5191ff197208160b0e9c359b2790641c/teptris-0.3.37.0.tar.gz";
const teptris_sha256 = "1bbebd1aad0bcee60719e1232c9043154a85ad75714e5ad7d75e680da032eaa6";

/// What the benchmark's step says on a host that can't build each parser. Zig 0.16.0 builds no libc++ on
/// macOS (build/oracle_json.zig), and no number comes from there (decision 10).
const missing_message = "bench-toml builds its baselines with cargo, go and libc++; run it on Linux, with both on the path";

pub const Steps = struct { suite: *std.Build.Step, bench: *std.Build.Step };

pub fn steps(b: *std.Build) Steps {
    return .{
        .suite = b.step("toml-suite", "Require the TOML parser to pass toml-test (-Doracles)"),
        .bench = b.step("bench-toml", "Time the TOML parser beside others in C, C++, Rust, Go and Zig (-Doracles)"),
    };
}

/// Built as a caller builds stdx: for the architecture's baseline CPU, and ReleaseSafe.
pub fn add(b: *std.Build, of: Steps, timing: *std.Build.Module, graph: modules.Modules, baseline: std.Build.ResolvedTarget) void {
    add_suite(b, of.suite, graph, baseline);
    add_bench(b, of.bench, timing, graph, baseline);
}

fn add_suite(b: *std.Build, step: *std.Build.Step, graph: modules.Modules, baseline: std.Build.ResolvedTarget) void {
    const suite = b.lazyDependency("toml_test", .{}) orelse return;
    const module = b.createModule(.{
        .root_source_file = b.path("tools/differential/toml_suite.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
    });
    module.addImport("toml", graph.toml);
    const run = b.addRunArtifact(b.addExecutable(.{ .name = "toml_suite", .root_module = module }));
    run.addDirectoryArg(suite.path("tests"));
    step.dependOn(&run.step);
}

/// A document that the benchmark reads: its name in the table, its package, or null for this tree, and its
/// path there.
const Document = struct { []const u8, ?[]const u8, []const u8 };

const documents = [_]Document{
    .{ "a server's settings", null, "bench/toml/server.toml" },
    .{ "a crate's manifest", "toml_spanner", "Cargo.toml" },
    .{ "a task runner's settings", "toml_spanner", "crates/benchmark/data/extask.toml" },
    .{ "a process manager's settings", "toml_spanner", "crates/benchmark/data/devsm.toml" },
    .{ "go-toml's benchmark", "go_toml", "benchmark/benchmark.toml" },
    .{ "Zed's manifest", "toml_spanner", "crates/benchmark/data/zed.toml" },
    .{ "toml++'s benchmark", "tomlplusplus", "benchmarks/benchmark_data.toml" },
    .{ "random values", "toml_spanner", "crates/benchmark/data/random.toml" },
    .{ "Zed's lock file", "toml_spanner", "crates/benchmark/data/zed-lock.toml" },
};

fn add_bench(b: *std.Build, step: *std.Build.Step, timing: *std.Build.Module, graph: modules.Modules, baseline: std.Build.ResolvedTarget) void {
    if (b.graph.host.result.os.tag == .macos or !toolchains.has(b, "cargo") or !toolchains.has(b, "go")) {
        step.dependOn(&b.addFail(missing_message).step);
        return;
    }
    const z_toml = b.lazyDependency("z_toml", .{}) orelse return;
    const module = b.createModule(.{
        .root_source_file = b.path("bench/toml/toml.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
        .link_libcpp = true,
    });
    module.addImport("timing", timing);
    module.addImport("platform", graph.platform);
    module.addImport("toml", graph.toml);
    module.addImport("z_toml", b.createModule(.{
        .root_source_file = z_toml.path("src/root.zig"),
        .target = baseline,
        .optimize = .ReleaseFast,
    }));
    module.linkLibrary(c_baselines(b, baseline) orelse return);
    module.addObjectFile(toolchains.cargo_archive(b, "bench/toml/rust", "libstdx_bench_toml_rust.a", &.{"src/lib.rs"}));
    module.addObjectFile(toolchains.go_archive(b, "bench/toml/go", "go_toml.a", &.{ "toml.go", "go.mod", "go.sum" }));
    toolchains.link_runtimes(module, baseline);
    const program = b.addExecutable(.{ .name = "bench_toml", .root_module = module });
    b.installArtifact(program);
    const run = b.addRunArtifact(program);
    run.has_side_effects = true;
    for (documents) |document| {
        const name, const package, const path = document;
        const file = if (package) |found| (b.lazyDependency(found, .{}) orelse return).path(path) else b.path(path);
        run.addPrefixedFileArg(b.fmt("{s}=", .{name}), file);
    }
    step.dependOn(&run.step);
}

/// teptris, tomlc17 and toml++, with their bindings in bench/toml/.
fn c_baselines(b: *std.Build, baseline: std.Build.ResolvedTarget) ?*std.Build.Step.Compile {
    const tomlc17 = b.lazyDependency("tomlc17", .{}) orelse return null;
    const tomlplusplus = b.lazyDependency("tomlplusplus", .{}) orelse return null;
    const library = b.addLibrary(.{
        .name = "toml_baselines",
        .linkage = .static,
        .root_module = b.createModule(.{ .target = baseline, .optimize = .ReleaseFast, .link_libc = true, .link_libcpp = true }),
    });
    const root = library.root_module;
    const teptris_root = fetch_teptris(b).path(b, "vendor/libteptris/src");
    root.addIncludePath(teptris_root);
    root.addIncludePath(teptris_root.path(b, "include"));
    root.addIncludePath(tomlc17.path("src"));
    root.addIncludePath(tomlplusplus.path("include"));
    root.addCSourceFiles(.{ .root = teptris_root.path(b, "teptris"), .files = &teptris_files, .flags = &.{"-DNDEBUG"} });
    root.addCSourceFile(.{ .file = tomlc17.path("src/tomlc17.c"), .flags = &.{"-DNDEBUG"} });
    root.addCSourceFile(.{ .file = b.path("bench/toml/toml_baselines.c"), .flags = &.{"-DNDEBUG"} });
    root.addCSourceFile(.{ .file = b.path("bench/toml/toml_baselines.cpp"), .flags = &.{ "-std=c++20", "-DNDEBUG" } });
    return library;
}

/// The folder of teptris's sources.
fn fetch_teptris(b: *std.Build) std.Build.LazyPath {
    const fetch = b.addSystemCommand(&.{ "bash", "tools/corpus/fetch.sh", teptris_url, teptris_sha256 });
    fetch.addFileInput(b.path("tools/corpus/fetch.sh"));
    const archive = fetch.addOutputFileArg("teptris.tar.gz");
    const extract = b.addSystemCommand(&.{ "tar", "--extract", "--gzip", "--strip-components=1", "--file" });
    extract.addFileArg(archive);
    extract.addArg("--directory");
    return extract.addOutputDirectoryArg("teptris");
}

/// Each C file of teptris, which its own setup.py compiles whole.
const teptris_files = [_][]const u8{
    "api.c",                  "build.c",          "version.c",          "common/chartype.c",
    "common/ryu/d2s.c",       "common/ryu/s2d.c", "dom/dom.c",          "edit/edit.c",
    "emit/emitter.c",         "emit/writer.c",    "memory/arena.c",     "parse/datetime.c",
    "parse/keys.c",           "parse/parser.c",   "parse/scalars.c",    "plan/plan.c",
    "schema/formats.c",       "schema/refs.c",    "schema/json_read.c", "schema/metaschemas.c",
    "schema/unicode_props.c", "schema/regex.c",   "schema/schema.c",    "schema/validate.c",
};
