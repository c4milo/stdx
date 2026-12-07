//! `zig build bench-log -Doracles`'s program: bench/log/log.zig, which times what a record of the
//! `log` module costs the thread that logs it, and each of decision 91's claims off against all on
//! (design §8 step 48). Split from build/oracle.zig, which wires it into its step.
const std = @import("std");
const modules = @import("modules.zig");
const oracle_corpus = @import("oracle_corpus.zig");

/// The program over the corpus files, built as the other benchmarks build stdx: for the
/// architecture's baseline CPU and ReleaseSafe. It links libc for /dev/null, where its drain thread
/// and `std.log` write.
pub fn add(b: *std.Build, step: *std.Build.Step, timing: *std.Build.Module, graph: modules.Modules, baseline: std.Build.ResolvedTarget, corpus: oracle_corpus.Corpus) void {
    const module = b.createModule(.{
        .root_source_file = b.path("bench/log/log.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
        .link_libc = true,
    });
    module.addImport("timing", timing);
    module.addImport("platform", graph.platform);
    module.addImport("gzip", graph.gzip);
    module.addImport("log", graph.log);
    const program = b.addExecutable(.{ .name = "bench_log", .root_module = module });
    b.installArtifact(program);
    const run = b.addRunArtifact(program);
    run.has_side_effects = true;
    oracle_corpus.add_args(b, run, corpus);
    step.dependOn(&run.step);
}
