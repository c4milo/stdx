//! Build graph for stdx (docs/design.md §8 step 0): `zig build` compiles every module,
//! `zig build lint` scores every function's cognitive complexity and runs the rules of tools/lint
//! over the tree, `zig build test` runs the lint and then every module's unit tests, and
//! `zig build test-<module>` runs one module's tests with nothing else in the graph, which is
//! what a mutation is measured against.
//!
//! `zig build graph-check` is step 0's own check: it compiles sources that import a wrapper or
//! another codec from inside `src/compress/deflate/` and requires each compile to fail, which shows the
//! module graph of design §3 is enforced by the build rather than by review.
//!
//! `zig build lint-commits` checks the commit messages this branch adds and `zig build hooks`
//! points this clone's core.hooksPath at .githooks; neither is part of `zig build test`, because
//! commit shape is a property of the history, not of the code.
//!
//! The library has no dependencies (CLAUDE.md, Ask before). The tools take one: pepegrillo, a lazy
//! package in build.zig.zon that only the root build requests, so a project depending on stdx
//! never fetches it (decision 7). The module graph is build/modules.zig.
const std = @import("std");
const assert = std.debug.assert;
const modules = @import("build/modules.zig");
const lint = @import("build/lint.zig");
const oracle = @import("build/oracle.zig");
const oracle_regex = @import("build/oracle_regex.zig");
const differential_json = @import("build/differential_json.zig");
const self_hosted = @import("build/self_hosted.zig");
const avx512 = @import("build/avx512.zig");
const brotli_tables = @import("build/brotli_tables.zig");
const unicode_tables = @import("build/unicode_tables.zig");
const lean = @import("build/lean.zig");
const proofs = @import("build/proofs.zig");
const platform_check = @import("build/platform_check.zig");
const matcher_replay = @import("build/matcher_replay.zig");
const checkfree = @import("build/checkfree.zig");
const coverage = @import("build/coverage.zig");
const readme = @import("build/readme.zig");
const log_refusals = @import("build/log_refusals.zig");
const log_ring_check = @import("build/log_ring_check.zig");
const trace_refusals = @import("build/trace_refusals.zig");
const xml_refusals = @import("build/xml_refusals.zig");
const template_refusals = @import("build/template_refusals.zig");
const trace_ring_check = @import("build/trace_ring_check.zig");
const instructions = @import("build/instructions.zig");
const crypto = @import("build/crypto.zig");

/// Every directory `zig build lint` scores and `zig build fmt` checks, beside build.zig itself.
const source_directories = [_][]const u8{ "bench", "build", "src", "tools" };

/// Every directory the tools/lint rules read: the sources above plus the documents, which the
/// markdown rule covers.
const lint_rule_directories = [_][]const u8{ "bench", "build", "src", "tools", "docs" };

/// Every Markdown file at the top of the tree, which the markdown rule reads beside `docs/`.
const lint_rule_files = [_][]const u8{ "CLAUDE.md", "README.md", "REVIEW.md" };

/// Every tool built on pepegrillo whose own tests `zig build test` runs. A build that does not run
/// the checkers' own tests lets a rule lose its own test without the build reporting it.
const tool_test_roots = [_][]const u8{
    "tools/lint/main.zig",
    "tools/cognitive_complexity.zig",
    "tools/commit_lint.zig",
    "tools/checkfree.zig",
};

/// Every tool that needs neither pepegrillo nor a package, whose own tests `zig build test` runs.
const plain_tool_test_roots = [_][]const u8{
    "tools/graph_check.zig",
    "tools/corpus/cut.zig",
    "tools/brotli_tables.zig",
    "tools/unicode/unicode_tables.zig",
};

/// The git revision range `zig build lint-commits` checks.
const commit_lint_range = "origin/main..HEAD";

/// The environment variable that names the CPU to build for, as `-Dcpu` does. It also covers the
/// tools that run during the build.
const cpu_variable = "STDX_CPU";

/// The directory `zig build hooks` points this clone's core.hooksPath at.
const hooks_directory = ".githooks";

/// The pre-push hook: a copy of pepegrillo's, which `zig build test` compares byte for byte.
const pre_push_hook = hooks_directory ++ "/pre-push";

pub fn build(b: *std.Build) void {
    if (b.pkg_hash.len == 0) use_named_cpu(b);
    const target = b.standardTargetOptions(.{ .default_target = b.graph.host.query });
    // Assertions stay on in production (CLAUDE.md, Non-negotiables), so the build offers Debug and
    // ReleaseSafe only: `-Drelease` selects ReleaseSafe, and the `-Doptimize` option that would
    // admit ReleaseFast or ReleaseSmall is never declared.
    const optimize = b.standardOptimizeOption(.{ .preferred_optimize_mode = .ReleaseSafe });
    assert(optimize == .Debug or optimize == .ReleaseSafe);

    const chapulin = crypto.chapulin(b, target, crypto.options(b));
    const graph = modules.add(b, .{ .target = target, .optimize = optimize, .visibility = .exported, .chapulin = chapulin });

    // Everything below is stdx's own build: the tests, the checks and the tools. A project that
    // depends on stdx stops here, before the tools request pepegrillo.
    if (b.pkg_hash.len != 0) return;
    const pepegrillo_dependency = b.lazyDependency("pepegrillo", .{}) orelse return;
    const pepegrillo = pepegrillo_dependency.module("pepegrillo");
    // `zig build guide`: pepegrillo's guides, at the commit build.zig.zon pins, to zig-out/docs/, so
    // that a reader finds them at that commit without a clone of pepegrillo beside this one
    // (CLAUDE.md, Read before changing behaviour). pepegrillo's build.zig holds the step.
    const pepegrillo_build = b.lazyImport(@This(), "pepegrillo") orelse return;
    pepegrillo_build.add_guide_step(b, pepegrillo_dependency);

    const install_step = b.getInstallStep();
    const test_step = b.step("test", "Run the lint, then every module's unit tests");
    const lint_step = lint.add(b, .{
        .source_directories = &source_directories,
        .rule_directories = &lint_rule_directories,
        .rule_files = &lint_rule_files,
        .complexity = b.addExecutable(.{
            .name = "cognitive_complexity",
            .root_module = tool_module(b, pepegrillo, "tools/cognitive_complexity.zig"),
        }),
        .rules = b.addExecutable(.{
            .name = "lint",
            .root_module = tool_module(b, pepegrillo, "tools/lint/main.zig"),
        }),
    });
    test_step.dependOn(lint_step);

    // `log` again in a graph with no `crypto`, as a dependent without `.crypto = true` builds it
    // (decision 92). Its other modules compile only as that test needs them.
    const bare_graph = modules.add(b, .{ .target = target, .optimize = optimize, .visibility = .private });
    const unit_test_modules = [_]UnitTests{
        .{ .name = "codec", .module = graph.codec },
        .{ .name = "hash", .module = graph.hash },
        .{ .name = "deflate", .module = graph.deflate },
        .{ .name = "zlib", .module = graph.zlib },
        .{ .name = "gzip", .module = graph.gzip },
        .{ .name = "zstd", .module = graph.zstd },
        .{ .name = "brotli", .module = graph.brotli },
        .{ .name = "json", .module = graph.json },
        .{ .name = "base64", .module = graph.base64 },
        .{ .name = "toml", .module = graph.toml },
        .{ .name = "xml", .module = graph.xml },
        .{ .name = "platform", .module = graph.platform },
        .{ .name = "fuzz_input", .module = graph.fuzz_input },
        .{ .name = "regex", .module = graph.regex },
        .{ .name = "log", .module = graph.log, .without_crypto = bare_graph.log },
        .{ .name = "trace", .module = graph.trace },
        .{ .name = "utf8", .module = graph.utf8 },
        .{ .name = "uuid", .module = graph.uuid },
        .{ .name = "template", .module = graph.template },
        .{ .name = "bytes", .module = graph.bytes },
        .{ .name = "rate_limit", .module = graph.rate_limit },
        .{ .name = "unicode", .module = graph.unicode },
        .{ .name = "stdx", .module = graph.stdx },
    };
    for (unit_test_modules) |entry| add_unit_tests(b, install_step, test_step, entry);
    // chapulin's module, which stdx's own build always asks for (decision 87).
    if (graph.crypto) |module| add_unit_tests(b, install_step, test_step, .{ .name = "crypto", .module = module });

    // The tools verify the tree, so they run on the host in Debug: a tool never ships.
    const tool_test_step = add_narrow_test_step(b, "tools");
    for (tool_test_roots) |root| {
        const tool_tests = b.addTest(.{
            .name = std.fs.path.stem(root),
            .root_module = tool_module(b, pepegrillo, root),
        });
        const run = &b.addRunArtifact(tool_tests).step;
        test_step.dependOn(run);
        tool_test_step.dependOn(run);
    }
    for (plain_tool_test_roots) |root| {
        const tool_tests = b.addTest(.{
            .name = std.fs.path.stem(root),
            .root_module = host_module(b, root),
        });
        const run = &b.addRunArtifact(tool_tests).step;
        test_step.dependOn(run);
        tool_test_step.dependOn(run);
    }
    // The parts of differential-regex that need no oracle (decision 86).
    const regex_check_tests = oracle_regex.add_tests(b);
    test_step.dependOn(regex_check_tests);
    tool_test_step.dependOn(regex_check_tests);
    // The value encoder's text against std.json's, which needs no oracle (decision 98).
    const json_check_tests = differential_json.add(b);
    test_step.dependOn(json_check_tests);
    tool_test_step.dependOn(json_check_tests);
    // The replay of the Lean model's vectors against the matcher (decision 86).
    const matcher_replay_tests = matcher_replay.add(b);
    test_step.dependOn(matcher_replay_tests);
    tool_test_step.dependOn(matcher_replay_tests);

    // The tests again, built by Zig's own x86-64 backend, the Debug default on x86-64 Linux; and
    // built by LLVM in Debug for a CPU with AVX-512.
    _ = self_hosted.add(b);
    _ = avx512.add(b);

    // Decisions 8 and 15: the oracles and the corpora are lazy packages, requested only when the
    // build is given -Doracles, so a plain `zig build test` fetches none of them.
    const host_graph = modules.add(b, .{ .target = b.graph.host, .optimize = .ReleaseFast, .visibility = .private });
    const costs_tests = add_costs_step(b, host_graph.platform);
    test_step.dependOn(costs_tests);
    tool_test_step.dependOn(costs_tests);
    oracle.add(b, .{
        .enabled = b.option(bool, "oracles", "Fetch the oracles and the corpora (decisions 8, 15)") orelse false,
        .encode_optimize = b.option(std.builtin.OptimizeMode, "encode-optimize", "The mode differential-encode builds stdx in (invariant 5)") orelse .ReleaseSafe,
    });

    test_step.dependOn(add_graph_check_step(b));
    test_step.dependOn(readme.add(b));
    const platform_steps = platform_check.add(b);
    test_step.dependOn(platform_steps.check);
    test_step.dependOn(platform_steps.tests);
    tool_test_step.dependOn(platform_steps.tests);
    test_step.dependOn(brotli_tables.add(b, host_module(b, "tools/brotli_tables.zig")));
    test_step.dependOn(unicode_tables.add(b, host_module(b, "tools/unicode/unicode_tables.zig")));
    test_step.dependOn(brotli_tables.add_budget_check(b, host_graph.brotli));
    test_step.dependOn(log_refusals.add(b, host_graph.log, host_graph.json));
    const log_ring_steps = log_ring_check.add(b, target);
    test_step.dependOn(log_ring_steps.check);
    test_step.dependOn(log_ring_steps.tests);
    tool_test_step.dependOn(log_ring_steps.tests);
    test_step.dependOn(trace_refusals.add(b, host_graph.trace));
    test_step.dependOn(xml_refusals.add(b, host_graph.xml));
    test_step.dependOn(trace_ring_check.add(b, target));
    test_step.dependOn(template_refusals.add(b, host_graph.template));
    const instructions_tests = instructions.add(b, target, pepegrillo, test_step);
    test_step.dependOn(instructions_tests);
    tool_test_step.dependOn(instructions_tests);
    test_step.dependOn(add_hook_check_step(b, pepegrillo_dependency));
    _ = checkfree.add(b, tool_module(b, pepegrillo, "tools/checkfree.zig"));
    add_commit_lint_step(b, pepegrillo, install_step);
    lean.add(b, tool_module(b, pepegrillo, "tools/lean.zig"));
    proofs.add(b, @This(), graph);
    _ = coverage.add(b, tool_module(b, pepegrillo, "tools/coverage.zig"));
    add_hooks_step(b);

    const fmt_step = b.step("fmt", "Check formatting of every Zig source");
    fmt_step.dependOn(&b.addFmt(.{
        .paths = &(.{"build.zig"} ++ source_directories),
        .check = true,
    }).step);

    const pre_push_step = b.step("pre-push", "Run the quick checks that " ++ pre_push_hook ++ " runs");
    pre_push_step.dependOn(fmt_step);
    pre_push_step.dependOn(lint_step);
}

/// `zig build test-<name>`: the tests of one module, or of the tools, with nothing else in the
/// graph. `zig build test` is the check that must pass; these steps are the inner loop of a
/// mutation, which is run against the narrowest target that can catch it.
/// A module's unit tests, and the same module in a graph with no `crypto` where that differs.
const UnitTests = struct {
    name: []const u8,
    module: *std.Build.Module,
    without_crypto: ?*std.Build.Module = null,
};

/// A module's unit tests, in `zig build test` and in `zig build test-<name>` alone.
fn add_unit_tests(b: *std.Build, install_step: *std.Build.Step, test_step: *std.Build.Step, entry: UnitTests) void {
    const narrow_step = add_narrow_test_step(b, entry.name);
    const run = add_unit_test_run(b, install_step, entry.name, entry.module);
    test_step.dependOn(run);
    narrow_step.dependOn(run);
    const module = entry.without_crypto orelse return;
    const bare_run = add_unit_test_run(b, install_step, b.fmt("{s}_without_crypto", .{entry.name}), module);
    test_step.dependOn(bare_run);
    narrow_step.dependOn(bare_run);
}

/// Builds the tests of `module` and returns the step that runs them.
fn add_unit_test_run(b: *std.Build, install_step: *std.Build.Step, name: []const u8, module: *std.Build.Module) *std.Build.Step {
    // LLVM compiles the tests, as it compiles every release build: its assembler takes the fast
    // paths' assembly (decision 23), and Zig's own x86-64 backend, the Debug default there, takes
    // none, which would leave that assembly untested.
    const unit_tests = b.addTest(.{ .name = name, .root_module = module, .use_llvm = true });
    install_step.dependOn(&unit_tests.step);
    return &b.addRunArtifact(unit_tests).step;
}

fn add_narrow_test_step(b: *std.Build, name: []const u8) *std.Build.Step {
    return b.step(
        b.fmt("test-{s}", .{name}),
        b.fmt("Run the {s} tests alone, with nothing else in the graph", .{name}),
    );
}

/// A module compiled for the build host in Debug: every tool, and nothing else.
fn host_module(b: *std.Build, root_source_file: []const u8) *std.Build.Module {
    return b.createModule(.{
        .root_source_file = b.path(root_source_file),
        .target = b.graph.host,
        .optimize = .Debug,
    });
}

/// A host module that imports `pepegrillo`: every tool built on pepegrillo's engines.
fn tool_module(
    b: *std.Build,
    pepegrillo: *std.Build.Module,
    root_source_file: []const u8,
) *std.Build.Module {
    const module = host_module(b, root_source_file);
    module.addImport("pepegrillo", pepegrillo);
    return module;
}

/// `zig build graph-check`: design §8 step 0's check. A module can import only what
/// build/modules.zig gives it, and the way to show that is to try the imports that must fail.
/// `tools/graph_check.zig` first compiles the controls `tools/fixtures/deflate_imports_codec.zig`
/// and `deflate_imports_platform.zig` as modules of the `deflate` shape and requires each to
/// compile, then compiles one fixture per module `deflate` must not reach and requires each compile
/// to fail. A check that asserted the
/// rule in a linter would only be checking what the source says; this checks what the build does.
fn add_graph_check_step(b: *std.Build) *std.Build.Step {
    const check = b.addExecutable(.{
        .name = "graph_check",
        .root_module = host_module(b, "tools/graph_check.zig"),
    });
    const check_run = b.addRunArtifact(check);
    check_run.addArg(b.graph.zig_exe);
    check_run.addDirectoryArg(b.path("src"));
    check_run.addDirectoryArg(b.path("tools/fixtures"));
    // Re-run the check when the graph it checks changes, not only when the tool does.
    check_run.addFileInput(b.path("build/modules.zig"));

    const step = b.step("graph-check", "Require that src/compress/deflate/ cannot import a wrapper or codec");
    step.dependOn(&check_run.step);
    return step;
}

/// `zig build hook-check`: .githooks/pre-push must be byte-identical to the hook of the pinned
/// pepegrillo. After a pepegrillo bump, copy the new hook over it.
fn add_hook_check_step(b: *std.Build, pepegrillo: *std.Build.Dependency) *std.Build.Step {
    const compare = b.addSystemCommand(&.{"cmp"});
    compare.addFileArg(pepegrillo.path("hooks/pre-push"));
    compare.addFileArg(b.path(pre_push_hook));
    const step = b.step(
        "hook-check",
        "Require " ++ pre_push_hook ++ " to match pepegrillo's hooks/pre-push; copy it when not",
    );
    step.dependOn(&compare.step);
    return step;
}

/// `zig build lint-commits`: the Conventional Commit rules of CLAUDE.md over the commits this
/// branch adds. Not part of `zig build test`: commit shape is a property of the history.
/// `zig build install-commit-lint` installs the linter alone, which .githooks/pre-push runs when
/// zig-out/bin/commit_lint is missing.
fn add_commit_lint_step(
    b: *std.Build,
    pepegrillo: *std.Build.Module,
    install_step: *std.Build.Step,
) void {
    const tool = b.addExecutable(.{
        .name = "commit_lint",
        .root_module = tool_module(b, pepegrillo, "tools/commit_lint.zig"),
    });
    const install_tool = b.addInstallArtifact(tool, .{});
    install_step.dependOn(&install_tool.step);
    const install_tool_step = b.step("install-commit-lint", "Install the commit-message linter alone");
    install_tool_step.dependOn(&install_tool.step);
    const run = b.addRunArtifact(tool);
    run.addArgs(&.{ "--range", commit_lint_range });
    const step = b.step("lint-commits", "Check the commit messages this branch adds");
    step.dependOn(&run.step);
}

/// `zig build costs`: the microbenchmarks behind docs/costs.md, built ReleaseFast for the host. It
/// is a measuring device, never the library (decision 17), and decision 20's workflow runs it on
/// each hosted runner, pinned to one core. It returns the step that runs the program's own tests.
fn add_costs_step(b: *std.Build, platform: *std.Build.Module) *std.Build.Step {
    const costs = b.addExecutable(.{ .name = "costs", .root_module = costs_module(b, platform, .ReleaseFast) });
    b.installArtifact(costs);
    const run = b.addRunArtifact(costs);
    run.has_side_effects = true;
    const step = b.step("costs", "Measure the costs of docs/costs.md on this host");
    step.dependOn(&run.step);
    const tests = b.addTest(.{ .name = "costs", .root_module = costs_module(b, platform, .Debug) });
    return &b.addRunArtifact(tests).step;
}

fn costs_module(b: *std.Build, platform: *std.Build.Module, optimize: std.builtin.OptimizeMode) *std.Build.Module {
    return b.createModule(.{
        .root_source_file = b.path("bench/costs/costs.zig"),
        .target = b.graph.host,
        .optimize = optimize,
        .imports = &.{.{ .name = "platform", .module = platform }},
    });
}

fn add_hooks_step(b: *std.Build) void {
    const run = b.addSystemCommand(&.{ "git", "config", "core.hooksPath", hooks_directory });
    const step = b.step("hooks", "Point this clone's core.hooksPath at " ++ hooks_directory);
    step.dependOn(&run.step);
}

/// Makes the CPU that `cpu_variable` names the host's CPU, for stdx's own build. tools/ci.sh sets it,
/// because the hosted runners have several CPUs, and Zig's cache holds nothing for another CPU
/// (decision 19 as amended on 2026-12-29).
fn use_named_cpu(b: *std.Build) void {
    const cpu = b.graph.environ_map.get(cpu_variable) orelse return;
    const query = std.Build.parseTargetQuery(.{ .arch_os_abi = "native", .cpu_features = cpu }) catch
        std.debug.panic("{s} names no CPU of this architecture: {s}", .{ cpu_variable, cpu });
    b.graph.host = b.resolveTargetQuery(query);
}
