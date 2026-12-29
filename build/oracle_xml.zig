//! The two steps of `xml` that read lazy packages (decision 109, design §8 step 81), so both need `-Doracles`:
//!
//! - `zig build xml-suite` holds the parser to the XML Conformance Test Suite of the W3C
//!   (tools/differential/xml_suite.zig).
//! - `zig build bench-xml` times it beside six other parsers and two writers (bench/xml/xml.zig). cargo builds the Rust
//!   crates from their pinned sources under bench/xml/rust/. The parsers in C and C++ are lazy packages of
//!   build.zig.zon. Each is built ReleaseFast, or in its release form, for the architecture's baseline CPU (decision 75).
const std = @import("std");
const modules = @import("modules.zig");
const toolchains = @import("oracle_toolchains.zig");

/// What the benchmark's step says on a host that can't build each parser. Zig 0.16.0 builds no libc++ on
/// macOS (build/oracle_json.zig), and no number comes from there (decision 10).
const missing_message = "bench-xml builds its baselines with cargo and libc++; run it on Linux, with cargo on the path";

pub const Steps = struct { suite: *std.Build.Step, bench: *std.Build.Step };

pub fn steps(b: *std.Build) Steps {
    return .{
        .suite = b.step("xml-suite", "Require the XML parser to pass the W3C's conformance suite (-Doracles)"),
        .bench = b.step("bench-xml", "Time the XML parser and encoder beside others in C, C++ and Rust (-Doracles)"),
    };
}

/// Built as a caller builds stdx: for the architecture's baseline CPU, and ReleaseSafe.
pub fn add(b: *std.Build, of: Steps, timing: *std.Build.Module, graph: modules.Modules, baseline: std.Build.ResolvedTarget) void {
    const suite = b.lazyDependency("xml_conformance_suite", .{}) orelse return;
    add_suite(b, of.suite, suite, graph, baseline);
    add_bench(b, of.bench, suite, timing, graph, baseline);
}

fn add_suite(b: *std.Build, step: *std.Build.Step, suite: *std.Build.Dependency, graph: modules.Modules, baseline: std.Build.ResolvedTarget) void {
    const module = b.createModule(.{
        .root_source_file = b.path("tools/differential/xml_suite.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
    });
    module.addImport("xml", graph.xml);
    const run = b.addRunArtifact(b.addExecutable(.{ .name = "xml_suite", .root_module = module }));
    run.addFileArg(suite.path("cleaned/xmlconf-flattened.xml"));
    run.addDirectoryArg(suite.path("xmlconf"));
    step.dependOn(&run.step);
}

fn add_bench(
    b: *std.Build,
    step: *std.Build.Step,
    suite: *std.Build.Dependency,
    timing: *std.Build.Module,
    graph: modules.Modules,
    baseline: std.Build.ResolvedTarget,
) void {
    if (b.graph.host.result.os.tag == .macos or !toolchains.has(b, "cargo")) {
        step.dependOn(&b.addFail(missing_message).step);
        return;
    }
    const module = b.createModule(.{
        .root_source_file = b.path("bench/xml/xml.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
        .link_libcpp = true,
        // Zig turns the stack protector on for a program that links libc, and a program of stdx alone has none.
        .stack_protector = false,
    });
    module.addImport("timing", timing);
    module.addImport("platform", graph.platform);
    module.addImport("xml", graph.xml);
    module.linkLibrary(c_baselines(b, baseline) orelse return);
    module.addObjectFile(toolchains.cargo_archive(b, "bench/xml/rust", "libstdx_bench_xml_rust.a", &.{"src/lib.rs"}));
    toolchains.link_runtimes(module, baseline);
    const program = b.addExecutable(.{ .name = "bench_xml", .root_module = module });
    b.installArtifact(program);
    const run = b.addRunArtifact(program);
    run.has_side_effects = true;
    run.addPrefixedFileArg("prose: the XML specification=", b.path("docs/specs/xml/REC-xml-20081126.xml"));
    run.addPrefixedFileArg("Japanese prose=", suite.path("xmlconf/japanese/pr-xml-utf-8.xml"));
    step.dependOn(&run.step);
}

/// pugixml, expat and libxml2, with their bindings in bench/xml/.
fn c_baselines(b: *std.Build, baseline: std.Build.ResolvedTarget) ?*std.Build.Step.Compile {
    const pugixml = b.lazyDependency("pugixml", .{}) orelse return null;
    const expat = b.lazyDependency("expat", .{}) orelse return null;
    const libxml2 = b.lazyDependency("libxml2", .{}) orelse return null;
    const library = b.addLibrary(.{
        .name = "xml_baselines",
        .linkage = .static,
        .root_module = b.createModule(.{ .target = baseline, .optimize = .ReleaseFast, .link_libc = true, .link_libcpp = true }),
    });
    const root = library.root_module;
    root.addIncludePath(pugixml.path("src"));
    root.addIncludePath(expat.path("lib"));
    root.addIncludePath(expat.path("."));
    root.addIncludePath(libxml2.path("include"));
    root.addConfigHeader(libxml2_version(b, libxml2));
    root.addCSourceFile(.{ .file = pugixml.path("src/pugixml.cpp"), .flags = &.{"-DNDEBUG"} });
    root.addCSourceFile(.{ .file = b.path("bench/xml/xml_baselines.cpp"), .flags = &.{ "-std=c++20", "-DNDEBUG" } });
    root.addCSourceFile(.{ .file = b.path("bench/xml/xml_baselines.c"), .flags = &.{ "-std=c23", "-DNDEBUG", "-DXML_STATIC" } });
    root.addCSourceFiles(.{ .root = expat.path("lib"), .files = &expat_files, .flags = &expat_flags });
    root.linkLibrary(libxml2_library(b, libxml2, baseline));
    return library;
}

/// expat's library, with the expat_config.h that its release holds for a host with glibc.
const expat_files = [_][]const u8{ "random_arc4random_buf.c", "xcs.c", "xmlparse.c", "xmlrole.c", "xmltok.c" };
const expat_flags = [_][]const u8{ "-DNDEBUG", "-DXML_STATIC" };

/// The parser of libxml2 and its tree, which CMakeLists.txt there always builds, and its writer.
const libxml2_files = [_][]const u8{
    "buf.c",       "chvalid.c",         "dict.c",      "encoding.c", "entities.c", "error.c", "globals.c", "hash.c",  "list.c",
    "parser.c",    "parserInternals.c", "SAX2.c",      "threads.c",  "tree.c",     "uri.c",   "valid.c",   "xmlIO.c", "xmlmemory.c",
    "xmlstring.c", "xmlsave.c",         "xmlwriter.c",
};

/// A library of its own, since its config.h and its flags are for its files alone.
fn libxml2_library(b: *std.Build, libxml2: *std.Build.Dependency, baseline: std.Build.ResolvedTarget) *std.Build.Step.Compile {
    const root = b.createModule(.{ .target = baseline, .optimize = .ReleaseFast, .link_libc = true });
    root.addConfigHeader(b.addConfigHeader(.{ .style = .{ .cmake = libxml2.path("config.h.cmake.in") }, .include_path = "config.h" }, .{
        .HAVE_DECL_GETENTROPY = true,
        .HAVE_DECL_GLOB = true,
        .HAVE_DECL_MMAP = true,
        .HAVE_FUNC_ATTRIBUTE_DESTRUCTOR = true,
        .HAVE_DLOPEN = false,
        .HAVE_LIBHISTORY = false,
        .HAVE_LIBREADLINE = false,
        .HAVE_SHLLOAD = false,
        .HAVE_STDINT_H = true,
        .XML_SYSCONFDIR = "/etc",
        .XML_THREAD_LOCAL = "_Thread_local",
    }));
    root.addConfigHeader(libxml2_version(b, libxml2));
    root.addIncludePath(libxml2.path("include"));
    root.addIncludePath(libxml2.path("."));
    root.addCSourceFiles(.{ .root = libxml2.path("."), .files = &libxml2_files, .flags = &.{ "-DNDEBUG", "-D_GNU_SOURCE" } });
    return b.addLibrary(.{ .name = "xml2", .linkage = .static, .root_module = root });
}

/// The configuration of libxml2: its parser, its writer and its threads, with no other optional part.
fn libxml2_version(b: *std.Build, libxml2: *std.Build.Dependency) *std.Build.Step.ConfigHeader {
    const header = b.addConfigHeader(.{
        .style = .{ .cmake = libxml2.path("include/libxml/xmlversion.h.in") },
        .include_path = "libxml/xmlversion.h",
    }, .{
        .VERSION = "2.15.4",
        .LIBXML_VERSION_NUMBER = 21504,
        .LIBXML_VERSION_EXTRA = "",
        .MODULE_EXTENSION = ".so",
        .WITH_THREADS = 1,
        // The writer needs the output and the push parser.
        .WITH_OUTPUT = 1,
        .WITH_PUSH = 1,
        .WITH_WRITER = 1,
    });
    for (libxml2_left_out) |part| header.addValue(part, i64, 0);
    return header;
}

const libxml2_left_out = [_][]const u8{
    "WITH_THREAD_ALLOC", "WITH_READER",   "WITH_PATTERN", "WITH_SAX1",
    "WITH_HTTP",         "WITH_VALID",    "WITH_HTML",    "WITH_C14N",
    "WITH_CATALOG",      "WITH_XPATH",    "WITH_XPTR",    "WITH_XINCLUDE",
    "WITH_ICONV",        "WITH_ICU",      "WITH_DEBUG",   "WITH_REGEXPS",
    "WITH_RELAXNG",      "WITH_ISO8859X", "WITH_SCHEMAS", "WITH_ZLIB",
    "WITH_SCHEMATRON",   "WITH_MODULES",
};
