//! `zig build readme-check`: the READMEs' code, shown to work. It builds `tools/consumer/`, a
//! project of its own that depends on this tree the way the README says, with a nested `zig build`,
//! and runs the programs it built, which exit 0 when each example gives its answer. Then it
//! requires every Zig block of the README, and of the README in each module's folder, to be an
//! excerpt of that project's files or of a module's examples, and every text block to be whole
//! lines of one string of them. It requires the README to link each of those, and each
//! module that the module `stdx` names to have one (`tools/readme_examples.zig`, decision 88).
//! `zig build test` runs it.
//!
//! The nested build reads this tree's package folder, `zig-pkg`, through `--system`. Its one
//! package is chapulin, for the consumer's program over `stdx.crypto`, and this build fetched it
//! already (decision 87). Without `--system` Zig copies every package of stdx's manifest, some
//! 340 MB, into `tools/consumer/zig-pkg`, which the lint would read.
const std = @import("std");

/// Every file `tools/readme_examples.zig` reads: the README, the README of each module's folder,
/// the root of the module `stdx`, and the files that a block is an excerpt of.
const excerpted_files = [_][]const u8{
    "README.md",
    "src/encoding/base64/README.md",
    "src/encoding/toml/README.md",
    "src/encoding/xml/README.md",
    "src/compress/brotli/README.md",
    "src/hash/README.md",
    "src/codec/README.md",
    "src/compress/deflate/README.md",
    "src/compress/gzip/README.md",
    "src/encoding/json/README.md",
    "src/platform/README.md",
    "src/crypto/README.md",
    "src/regex/README.md",
    "src/log/README.md",
    "src/trace/README.md",
    "src/unicode/README.md",
    "src/unicode/utf8/README.md",
    "src/uuid/README.md",
    "src/template/README.md",
    "src/bytes/README.md",
    "src/rate_limit/README.md",
    "src/compress/zlib/README.md",
    "src/compress/zstd/README.md",
    "src/testing/fuzz_input/README.md",
    "src/stdx.zig",
    "tools/consumer/build.zig",
    "tools/consumer/main.zig",
    "tools/consumer/crypto.zig",
    "tools/consumer/std_log.zig",
    "tools/consumer/trace.zig",
    "tools/consumer/template.zig",
    "tools/consumer/toml.zig",
    "tools/consumer/xml.zig",
    "tools/consumer/regex.zig",
    "src/log/examples/server.zig",
    "src/rate_limit/examples/server.zig",
    "src/encoding/json/examples/orders.zig",
};

pub fn add(b: *std.Build) *std.Build.Step {
    const check = b.step("readme-check", "Build and run the README's examples, and hold its Zig blocks to them");
    check.dependOn(add_consumer(b));
    check.dependOn(add_excerpts(b));
    return check;
}

/// The README's install and examples, followed as a dependent would follow them.
fn add_consumer(b: *std.Build) *std.Build.Step {
    const build = b.addSystemCommand(&.{ b.graph.zig_exe, "build", "--build-file" });
    build.addFileArg(b.path("tools/consumer/build.zig"));
    build.addArg("--system");
    build.addArg(b.pathFromRoot("zig-pkg"));
    build.addArg("--cache-dir");
    _ = build.addOutputDirectoryArg("consumer-cache");
    build.addArg("--prefix");
    const prefix = build.addOutputDirectoryArg("consumer");
    // The nested build reads the whole tree, which no list of inputs here names.
    build.has_side_effects = true;
    const run = std.Build.Step.Run.create(b, "run the README's examples");
    run.addFileArg(prefix.path(b, "bin/consumer"));
    run.has_side_effects = true;
    const run_crypto = std.Build.Step.Run.create(b, "run stdx.crypto's example");
    run_crypto.addFileArg(prefix.path(b, "bin/consumer-crypto"));
    run_crypto.has_side_effects = true;
    const run_log = std.Build.Step.Run.create(b, "run stdx.log's examples");
    run_log.addFileArg(prefix.path(b, "bin/log-examples"));
    run_log.has_side_effects = true;
    run_log.step.dependOn(&run.step);
    const run_std_log = std.Build.Step.Run.create(b, "run stdx.log's adapter to std.log");
    run_std_log.addFileArg(prefix.path(b, "bin/consumer-std-log"));
    run_std_log.has_side_effects = true;
    run_std_log.step.dependOn(&run_log.step);
    const run_std_log_picture = std.Build.Step.Run.create(b, "run the records of the picture of std.log");
    run_std_log_picture.addFileArg(prefix.path(b, "bin/consumer-std-log-picture"));
    run_std_log_picture.has_side_effects = true;
    run_std_log_picture.step.dependOn(&run_std_log.step);
    const run_trace = std.Build.Step.Run.create(b, "run stdx.trace's example");
    run_trace.addFileArg(prefix.path(b, "bin/consumer-trace"));
    run_trace.has_side_effects = true;
    run_trace.step.dependOn(&run_std_log_picture.step);
    const run_template = std.Build.Step.Run.create(b, "run stdx.template's example");
    run_template.addFileArg(prefix.path(b, "bin/consumer-template"));
    run_template.has_side_effects = true;
    run_template.step.dependOn(&run_trace.step);
    const run_toml = std.Build.Step.Run.create(b, "run stdx.encoding.toml's example");
    run_toml.addFileArg(prefix.path(b, "bin/consumer-toml"));
    run_toml.has_side_effects = true;
    run_toml.step.dependOn(&run_template.step);
    const run_xml = std.Build.Step.Run.create(b, "run stdx.encoding.xml's example");
    run_xml.addFileArg(prefix.path(b, "bin/consumer-xml"));
    run_xml.has_side_effects = true;
    run_xml.step.dependOn(&run_toml.step);
    const run_regex = std.Build.Step.Run.create(b, "run stdx.regex's example of a search with a limit");
    run_regex.addFileArg(prefix.path(b, "bin/consumer-regex"));
    run_regex.has_side_effects = true;
    run_regex.step.dependOn(&run_xml.step);
    const run_rate_limit = std.Build.Step.Run.create(b, "run stdx.rate_limit's examples");
    run_rate_limit.addFileArg(prefix.path(b, "bin/rate-limit-examples"));
    run_rate_limit.has_side_effects = true;
    run_rate_limit.step.dependOn(&run_regex.step);
    const run_json = std.Build.Step.Run.create(b, "run stdx.encoding.json's example of a document");
    run_json.addFileArg(prefix.path(b, "bin/json-examples"));
    run_json.has_side_effects = true;
    run_json.step.dependOn(&run_rate_limit.step);
    run_crypto.step.dependOn(&run_json.step);
    const run_unnamed = std.Build.Step.Run.create(b, "run the README's examples over stdx.crypto's build");
    run_unnamed.addFileArg(prefix.path(b, "bin/consumer-crypto-unnamed"));
    run_unnamed.has_side_effects = true;
    run_unnamed.step.dependOn(&run_crypto.step);
    return &run_unnamed.step;
}

/// The test that holds the README's blocks to the consumer's files.
fn add_excerpts(b: *std.Build) *std.Build.Step {
    const tests = b.addTest(.{
        .name = "readme_examples",
        .root_module = b.createModule(.{
            .root_source_file = b.path("tools/readme_examples.zig"),
            .target = b.graph.host,
            .optimize = .Debug,
        }),
    });
    for (excerpted_files) |path| {
        tests.root_module.addAnonymousImport(path, .{ .root_source_file = b.path(path) });
    }
    return &b.addRunArtifact(tests).step;
}
