//! `zig build bench-template -Doracles`'s program: bench/template/template.zig, which times what a
//! page of the `template` module takes to write beside the most used template libraries of Zig, Rust
//! and Go (decision 102, design §8 step 67). cargo builds the Rust crates and go the Go packages,
//! each from its pinned sources under bench/template/, and the three Zig libraries are lazy packages of
//! build.zig.zon. Each is built ReleaseFast, or in its release form, for the architecture's baseline
//! CPU (decision 75). Like every baseline, they build only with `-Doracles`, and only on a host with
//! cargo and go on its path.
const std = @import("std");
const modules = @import("modules.zig");
const toolchains = @import("oracle_toolchains.zig");

/// What the step says on a host without both toolchains.
const missing_message = "bench-template builds its baselines with cargo and go; put both on the path";

const pages = [_][]const u8{ "table", "text", "order" };

/// Built as the other benchmarks build stdx: for the architecture's baseline CPU and ReleaseSafe.
pub fn add(b: *std.Build, step: *std.Build.Step, timing: *std.Build.Module, graph: modules.Modules, baseline: std.Build.ResolvedTarget) void {
    if (!toolchains.has(b, "cargo") or !toolchains.has(b, "go")) {
        step.dependOn(&b.addFail(missing_message).step);
        return;
    }
    const zt = b.lazyDependency("zt", .{}) orelse return;
    const ztl = b.lazyDependency("ztl", .{}) orelse return;
    const zmpl = zmpl_module(b, baseline) orelse return;
    const template_data = b.createModule(.{
        .root_source_file = b.path("bench/template/template_data.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
    });
    const module = b.createModule(.{
        .root_source_file = b.path("bench/template/template.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
    });
    module.addImport("timing", timing);
    module.addImport("template", graph.template);
    module.addImport("template_data", template_data);
    module.addImport("zt_pages", zt_pages(b, zt, template_data, baseline));
    module.addImport("zmpl", zmpl);
    module.addImport("ztl", baseline_module(b, ztl.path("src/ztl.zig"), baseline));
    module.addObjectFile(rust_archive(b));
    module.addObjectFile(go_archive(b));
    toolchains.link_runtimes(module, baseline);
    const program = b.addExecutable(.{ .name = "bench_template", .root_module = module });
    b.installArtifact(program);
    const run = b.addRunArtifact(program);
    run.has_side_effects = true;
    step.dependOn(&run.step);
}

fn baseline_module(b: *std.Build, root: std.Build.LazyPath, target: std.Build.ResolvedTarget) *std.Build.Module {
    return b.createModule(.{ .root_source_file = root, .target = target, .optimize = .ReleaseFast });
}

/// The Zig code that zt's compiler writes from bench/template/pages.zt.
fn zt_pages(b: *std.Build, zt: *std.Build.Dependency, template_data: *std.Build.Module, target: std.Build.ResolvedTarget) *std.Build.Module {
    const compile = b.addRunArtifact(zt.artifact("zt-compile"));
    compile.addFileArg(b.path("bench/template/pages.zt"));
    const module = baseline_module(b, compile.addOutputFileArg("pages.zig"), target);
    module.addImport("zt", baseline_module(b, zt.path("src/zt.zig"), target));
    module.addImport("template_data", template_data);
    return module;
}

/// zmpl with the pages of bench/template/pages/zmpl/ in it. Its own build finds them and compiles them.
fn zmpl_module(b: *std.Build, target: std.Build.ResolvedTarget) ?*std.Build.Module {
    const templates = b.fmt("prefix=templates,path={s}", .{b.pathFromRoot("bench/template/pages/zmpl")});
    const paths = b.allocator.dupe([]const u8, &.{templates}) catch @panic("OOM");
    const zmpl = b.lazyDependency("zmpl", .{
        .target = target,
        .optimize = std.builtin.OptimizeMode.ReleaseFast,
        .zmpl_templates_paths = @as([]const []const u8, paths),
        .zmpl_auto_build = false,
    }) orelse return null;
    const module = zmpl.module("zmpl");
    module.resolved_target = target;
    module.optimize = .ReleaseFast;
    return module;
}

fn rust_archive(b: *std.Build) std.Build.LazyPath {
    const libraries = [_][]const u8{ "askama", "minijinja", "handlebars" };
    var sources: [1 + libraries.len * pages.len][]const u8 = undefined;
    sources[0] = "src/lib.rs";
    for (libraries, 0..) |library, library_index| {
        for (pages, 0..) |page, page_index| sources[1 + library_index * pages.len + page_index] = b.fmt("templates/{s}_{s}.html", .{ library, page });
    }
    return toolchains.cargo_archive(b, "bench/template/rust", "libstdx_bench_template_rust.a", &sources);
}

fn go_archive(b: *std.Build) std.Build.LazyPath {
    return toolchains.go_archive(b, "bench/template/go", "go_template.a", &.{
        "template.go",    "pages_templ.go",  "pages_quick.qtpl.go", "html_table.html",
        "html_text.html", "html_order.html", "go.mod",              "go.sum",
    });
}
