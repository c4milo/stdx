//! `zig build bench-json -Doracles`'s programs: bench/json/json.zig, with the baselines of decision
//! 27 in bench/json/baselines/, built for the architecture's baseline CPU, and for each x86-64 level
//! the host runs (decision 95). Split from build/oracle.zig, which wires them into its step.
const std = @import("std");
const modules = @import("modules.zig");
const oracle_corpus = @import("oracle_corpus.zig");
const toolchains = @import("oracle_toolchains.zig");

/// What every bench-json program links beside stdx: the baselines of decisions 27 and 69, each
/// built once for the architecture's baseline CPU (decision 75).
pub const Baselines = struct {
    /// The C ABI that the bindings share.
    abi: *std.Build.Module,
    /// Zig's std.json, built ReleaseFast.
    std_json: *std.Build.Module,
    /// simdjson, yyjson and simdutf, with the absent bindings of a host without cargo or go.
    library: *std.Build.Step.Compile,
    /// serde_json, built by cargo, where the host has cargo.
    rust: ?std.Build.LazyPath,
    /// Go's jsontext, built by go, where the host has go.
    go: ?std.Build.LazyPath,
};

/// The baselines, or null when the build fetched no oracles.
pub fn add_baselines(b: *std.Build) ?Baselines {
    const baseline = b.resolveTargetQuery(.{ .cpu_model = .baseline });
    const abi = b.createModule(.{ .root_source_file = b.path("bench/json/baselines/baselines_abi.zig") });
    const std_json = b.createModule(.{
        .root_source_file = b.path("bench/json/baselines/baselines_std.zig"),
        .target = baseline,
        .optimize = .ReleaseFast,
    });
    std_json.addImport("abi", abi);
    // A host without cargo or go takes the absent bindings, and bench-json reports the baseline as
    // not built.
    const has_cargo = toolchains.has(b, "cargo");
    const has_go = toolchains.has(b, "go");
    return .{
        .abi = abi,
        .std_json = std_json,
        .library = add_json_baselines(b, has_cargo, has_go) orelse return null,
        .rust = if (has_cargo) toolchains.cargo_archive(b, "bench/json/rust", "libstdx_bench_json_rust.a", &.{"src/lib.rs"}) else null,
        .go = if (has_go) toolchains.go_archive(b, "bench/json/go", "go_jsontext.a", &.{ "jsontext.go", "go.mod" }) else null,
    };
}

/// A bench-json program: its name, the target that `graph`'s stdx is built for, and that target's
/// name for the report, or null for the architecture's baseline CPU, which prints every table.
pub const Program = struct { name: []const u8, target: std.Build.ResolvedTarget, stdx_cpu: ?[]const u8 };

/// `bench/json/json.zig` over the corpus files and CLDR's JSON texts: the json module's vector paths
/// against its scalar ones (decision 27), built as the other benchmarks build stdx. With
/// `program.stdx_cpu`, it times the decoder beside the baselines alone, with stdx built for that
/// x86-64 level (decision 95). `timing` must import `graph`'s `platform`.
pub fn add_bench_json(b: *std.Build, timing: *std.Build.Module, graph: modules.Modules, baselines: Baselines, program: Program) *std.Build.Step.Compile {
    const module = b.createModule(.{
        .root_source_file = b.path("bench/json/json.zig"),
        .target = program.target,
        .optimize = .ReleaseSafe,
        .link_libcpp = builds_cpp(b),
    });
    const options = b.addOptions();
    options.addOption(?[]const u8, "stdx_cpu", program.stdx_cpu);
    module.addOptions("bench_json_options", options);
    module.addImport("timing", timing);
    module.addImport("json", graph.json);
    // The check over a whole buffer that the UTF-8 section times (decision 86 as amended).
    module.addImport("utf8", graph.utf8);
    module.addImport("codec", graph.codec);
    module.addImport("platform", graph.platform);
    module.addImport("abi", baselines.abi);
    module.addImport("std_json_baseline", baselines.std_json);
    module.linkLibrary(baselines.library);
    if (baselines.rust) |archive| module.addObjectFile(archive);
    if (baselines.go) |archive| module.addObjectFile(archive);
    if (baselines.rust != null or baselines.go != null) toolchains.link_runtimes(module, program.target);
    const executable = b.addExecutable(.{ .name = program.name, .root_module = module });
    b.installArtifact(executable);
    return executable;
}

/// What a run of bench-json does: time every candidate, or count the hardware counters per token.
pub const Mode = enum { time, profile };

/// A run of bench-json over the corpus files and CLDR's JSON texts.
pub fn run(b: *std.Build, program: *std.Build.Step.Compile, corpus: oracle_corpus.Corpus, mode: Mode) *std.Build.Step.Run {
    const program_run = b.addRunArtifact(program);
    program_run.has_side_effects = true;
    if (mode == .profile) program_run.addArg("--profile");
    oracle_corpus.add_args(b, program_run, corpus);
    program_run.addPrefixedDirectoryArg("cldr=", corpus.cldr_supplemental);
    return program_run;
}

/// simdjson, yyjson and simdutf, bench-json's C and C++ baselines, with their bindings in
/// bench/json/baselines/. simdjson and simdutf build from their sources, whose main file includes
/// the rest.
fn add_json_baselines(b: *std.Build, has_cargo: bool, has_go: bool) ?*std.Build.Step.Compile {
    const simdjson = b.lazyDependency("simdjson", .{}) orelse return null;
    const yyjson = b.lazyDependency("yyjson", .{}) orelse return null;
    const simdutf = b.lazyDependency("simdutf", .{}) orelse return null;
    const library = b.addLibrary(.{
        .name = "json_baselines",
        .linkage = .static,
        .root_module = b.createModule(.{
            .target = baseline_target(b),
            .optimize = .ReleaseFast,
            .link_libc = true,
            .link_libcpp = builds_cpp(b),
        }),
    });
    const root = library.root_module;
    root.addIncludePath(b.path("bench/json/baselines"));
    if (builds_cpp(b)) {
        root.addIncludePath(simdjson.path("include"));
        root.addIncludePath(simdjson.path("src"));
        const flags = &simdjson_flags;
        root.addCSourceFile(.{ .file = simdjson.path("src/simdjson.cpp"), .flags = flags });
        root.addCSourceFile(.{ .file = b.path("bench/json/baselines/baselines_simdjson.cpp"), .flags = flags });
        // simdutf, the UTF-8 check's baseline (decision 38), from its sources as simdjson.
        root.addIncludePath(simdutf.path("include"));
        root.addIncludePath(simdutf.path("src"));
        const utf8_flags = &simdutf_flags;
        root.addCSourceFile(.{ .file = simdutf.path("src/simdutf.cpp"), .flags = utf8_flags });
        root.addCSourceFile(.{ .file = b.path("bench/json/baselines/baselines_simdutf.cpp"), .flags = utf8_flags });
    } else {
        root.addCSourceFile(.{ .file = b.path("bench/json/baselines/baselines_simdjson_absent.c") });
        root.addCSourceFile(.{ .file = b.path("bench/json/baselines/baselines_simdutf_absent.c") });
    }
    root.addIncludePath(yyjson.path("src"));
    root.addCSourceFile(.{ .file = yyjson.path("src/yyjson.c") });
    root.addCSourceFile(.{ .file = b.path("bench/json/baselines/baselines_yyjson.c") });
    if (!has_cargo) root.addCSourceFile(.{ .file = b.path("bench/json/baselines/baselines_serde_absent.c") });
    if (!has_go) root.addCSourceFile(.{ .file = b.path("bench/json/baselines/baselines_go_absent.c") });
    return library;
}

/// Whether the host builds C++: Zig 0.16.0 does not build its libc++ for macOS 26, where
/// `INFINITY` is undeclared in libcxx's random.cpp. There simdjson's bindings are absent, and
/// bench-json reports simdjson as not built; its numbers come from the Linux runners (decision 10).
fn builds_cpp(b: *std.Build) bool {
    return b.graph.host.result.os.tag != .macos;
}

/// The architecture's baseline CPU for the C and C++ baselines (decision 75), as build/baselines.zig
/// builds libdeflate and zlib-ng. simdjson and simdutf pick their kernel at run time, so neither
/// needs the host's CPU model. On x86-64 the target adds LLVM's `evex512`, which names no
/// instruction: without it Clang does not compile their AVX-512 kernels.
fn baseline_target(b: *std.Build) std.Build.ResolvedTarget {
    var query: std.Target.Query = .{ .cpu_model = .baseline };
    if (b.graph.host.result.cpu.arch == .x86_64) query.cpu_features_add.addFeatureSet(std.Target.x86.featureSet(&.{.evex512}));
    return b.resolveTargetQuery(query);
}

/// simdjson's flags: C++20, which its string builder's `view` needs; error codes in place of
/// exceptions; and NDEBUG, which its doc/performance.md asks of a release build.
const simdjson_flags = [_][]const u8{ "-std=c++20", "-DSIMDJSON_EXCEPTIONS=0", "-DNDEBUG" };

/// simdutf's flags: C++17, which it needs, and NDEBUG for a release build.
const simdutf_flags = [_][]const u8{ "-std=c++17", "-DNDEBUG" };
