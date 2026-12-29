//! The oracles and the corpora of design §8 step 2, wired for `tools/` and `bench/` only.
//!
//! - `zig build oracle-selftest -Doracles` runs `tools/oracle/selftest.zig` over every corpus file:
//!   zlib and Wuffs must decode every stream zlib encodes, at every level and strategy in all three
//!   containers, to the same octets.
//! - `zig build corpus -Doracles` cuts the HTTP-shaped payloads into their three sizes, shuffles
//!   dickens's first MiB, and installs them, with every other corpus file, under `zig-out/corpus/`
//!   (build/oracle_corpus.zig).
//! - `zig build test-oracle -Doracles` runs the tests of the oracle bindings and the self-test.
//! - `zig build bench-deflate -Doracles` times DEFLATE decoding and encoding over the corpora
//!   (`bench/deflate/deflate.zig`), and on an x86-64 host with x86-64-v3's instructions, decoding
//!   again with stdx built for x86-64-v3 (decision 34).
//! - `zig build bench-checksum -Doracles` times CRC-32 and Adler-32 against zlib, Wuffs,
//!   libdeflate and zlib-ng (`bench/checksum/checksum.zig`).
//! - `zig build bench-zstd -Doracles` times Zstandard decoding against libzstd over the corpora
//!   (`bench/zstd/zstd.zig`).
//! - `zig build bench-brotli -Doracles` times brotli decoding against Google's brotli over the
//!   corpora (`bench/brotli/brotli.zig`).
//! - `zig build bench-profile -Doracles` counts cycles, instructions and branch misses per gzip,
//!   Zstandard and brotli decoder and per gzip and Zstandard encoder, where the host exposes the
//!   counters (`bench/profile/profile.zig`), and then per JSON token (`bench/json/json_profile.zig`).
//! - `zig build bench-json -Doracles` times the json module's vector paths against its scalar ones
//!   and beside simdjson, yyjson and Zig's std.json, over CLDR's JSON texts and texts made from the
//!   corpus (`bench/json/json.zig`, build/oracle_json.zig).
//! - `zig build bench-log -Doracles` times what a record of the `log` module costs the thread that
//!   logs it, and each claim of decision 91 off against all on (`bench/log/log.zig`,
//!   build/oracle_log.zig).
//! - `zig build bench-trace -Doracles` times what a span of the `trace` module costs the thread
//!   that makes it, and the thread that encodes it (`bench/trace/trace.zig`, build/oracle_trace.zig).
//! - `zig build bench-template -Doracles` times what a page of the `template` module takes to write
//!   (`bench/template/template.zig`, build/oracle_template.zig).
//! - `zig build toml-suite -Doracles` holds the `toml` module to toml-test, and `zig build bench-toml
//!   -Doracles` times it beside nine other parsers (build/oracle_toml.zig).
//! - `zig build xml-suite -Doracles` holds the `xml` module to the W3C's conformance suite, and `zig build
//!   bench-xml -Doracles` times it beside six other parsers (build/oracle_xml.zig).
//! - `zig build differential-deflate -Doracles` requires the DEFLATE, zlib and gzip decoders to
//!   agree with zlib and Wuffs over the corpora, and on seeded corruptions
//!   (`tools/differential/deflate.zig`).
//! - `zig build differential-brotli -Doracles` requires the brotli decoder to agree with Google's
//!   brotli over the corpora, and on seeded corruptions (`tools/differential/brotli.zig`).
//! - `zig build differential-checksum -Doracles` requires stdx's CRC-32 and Adler-32 to equal the
//!   RFCs' sample code, zlib and Wuffs over the corpora, its XXH64 libzstd's, and its CRC-32C RFC
//!   9260's sample code and std's (`tools/differential/checksum.zig`).
//!
//! The oracles and the corpora are lazy packages (decisions 8 and 15), fetched only when a build
//! passes `-Doracles`, so `zig build test` on a fresh clone downloads none of their 260 MB. A step
//! run without the option fails and says so. None of this reaches a library module: the modules
//! are built in build/modules.zig, and `zig build graph-check` shows `deflate` cannot import
//! `oracle` (invariant 14).
const std = @import("std");
const modules = @import("modules.zig");
const baselines = @import("baselines.zig");
const oracle_corpus = @import("oracle_corpus.zig");
const oracle_zstd_encode = @import("oracle_zstd_encode.zig");
const oracle_brotli_encode = @import("oracle_brotli_encode.zig");
const oracle_json = @import("oracle_json.zig");
const oracle_base64 = @import("oracle_base64.zig");
const oracle_log = @import("oracle_log.zig");
const oracle_trace = @import("oracle_trace.zig");
const oracle_template = @import("oracle_template.zig");
const oracle_toml = @import("oracle_toml.zig");
const oracle_xml = @import("oracle_xml.zig");
const oracle_regex = @import("oracle_regex.zig");
const oracle_bindings = @import("oracle_bindings.zig");

/// The message a step prints when the build was not given `-Doracles`.
const disabled_message = "pass -Doracles: the oracles and the corpora are lazy packages this build " ++
    "fetches only when asked (decisions 8 and 15)";

pub const Options = struct {
    /// Whether the build was given `-Doracles`.
    enabled: bool,
    /// The mode differential-encode, differential-zstd-encode and differential-brotli-encode build stdx in: the encoders'
    /// output must be the same in every mode (invariant 5).
    encode_optimize: std.builtin.OptimizeMode,
};

pub fn add(b: *std.Build, options: Options) void {
    const selftest_step = b.step("oracle-selftest", "Require zlib and Wuffs to agree over the corpora (-Doracles)");
    const corpus_step = b.step("corpus", "Cut the HTTP payloads, shuffle dickens and install every corpus file (-Doracles)");
    const test_step = b.step("test-oracle", "Run the tests of the oracle bindings and the self-test (-Doracles)");
    const bench_step = b.step("bench-deflate", "Time DEFLATE decoding and encoding over the corpora (-Doracles)");
    const checksum_step = b.step("differential-checksum", "Require CRC-32, Adler-32, XXH64 and CRC-32C to equal the oracles (-Doracles)");
    const deflate_step = b.step("differential-deflate", "Require the DEFLATE decoder to agree with the oracles (-Doracles)");
    const encode_step = b.step("differential-encode", "Require the encoders' output to decode through the oracles (-Doracles)");
    const zstd_step = b.step("differential-zstd", "Require the Zstandard decoder to agree with libzstd (-Doracles)");
    const zstd_encode_step = b.step("differential-zstd-encode", "Require the Zstandard encoder's output to decode through libzstd (-Doracles)");
    const brotli_step = b.step("differential-brotli", "Require the brotli decoder to agree with Google's brotli (-Doracles)");
    const brotli_encode_step = b.step("differential-brotli-encode", "Require the brotli encoder's output to decode through Google's brotli (-Doracles)");
    const bench_zstd_step = b.step("bench-zstd", "Time Zstandard decoding against libzstd over the corpora (-Doracles)");
    const bench_brotli_step = b.step("bench-brotli", "Time brotli decoding against Google's brotli over the corpora (-Doracles)");
    const bench_checksum_step = b.step("bench-checksum", "Time CRC-32 and Adler-32 against the baselines (-Doracles)");
    const profile_step = b.step("bench-profile", "Count cycles, instructions and branch misses per gzip, Zstandard and brotli decoder, per gzip and Zstandard encoder, and per json token (-Doracles)");
    const bench_json_step = b.step("bench-json", "Time the json module's vector paths against its scalar ones (-Doracles)");
    const bench_base64_step = b.step("bench-base64", "Time base 64 encoding and decoding against std.base64 (-Doracles)");
    const bench_log_step = b.step("bench-log", "Time what a log record costs the thread that logs it, and each claim off (-Doracles)");
    const bench_trace_step = b.step("bench-trace", "Time what a span costs the thread that makes it and the one that encodes it (-Doracles)");
    const bench_template_step = b.step("bench-template", "Time what a page takes to write (-Doracles)");
    const regex_steps = oracle_regex.steps(b);
    const toml_steps = oracle_toml.steps(b);
    const xml_steps = oracle_xml.steps(b);
    const steps = .{ selftest_step, corpus_step, test_step, bench_step, checksum_step, bench_checksum_step, deflate_step, encode_step, zstd_step, zstd_encode_step, brotli_step, brotli_encode_step, bench_zstd_step, bench_brotli_step, profile_step, bench_json_step, bench_base64_step, bench_log_step, bench_trace_step, bench_template_step, regex_steps.check, regex_steps.bench, toml_steps.suite, toml_steps.bench, xml_steps.suite, xml_steps.bench };
    if (!options.enabled) {
        const fail = b.addFail(disabled_message);
        inline for (steps) |step| step.dependOn(&fail.step);
        return;
    }
    // The library as a caller shipping one binary for every CPU of an architecture runs it: built
    // for the architecture's baseline, so each SIMD path runs because detection found its
    // instructions and not because the target promised them (decision 21); ReleaseSafe (decision
    // 17); exported to nobody.
    const baseline = b.resolveTargetQuery(.{ .cpu_model = .baseline });
    const graph = modules.add(b, .{ .target = baseline, .optimize = .ReleaseSafe, .visibility = .private });
    const timing = timing_module(b, graph);
    oracle_toml.add(b, toml_steps, timing, graph, baseline);
    oracle_xml.add(b, xml_steps, timing, graph, baseline);
    const oracle = oracle_bindings.add(b) orelse return;
    const corpus_names = host_module(b, "tools/corpus/corpus.zig");
    // The shuffle draws its order from the codec module's generator, so it is built as the checks are.
    const shuffle_module = b.createModule(.{
        .root_source_file = b.path("tools/corpus/shuffle.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
    });
    shuffle_module.addImport("codec", graph.codec);
    shuffle_module.addImport("platform", graph.platform);
    const corpus = oracle_corpus.add(b, .{
        .cut = host_module(b, "tools/corpus/cut.zig"),
        .shuffle = shuffle_module,
    }) orelse return;
    oracle_regex.add(b, regex_steps, .{ .graph = graph, .baseline = baseline, .timing = timing, .corpus = corpus });

    const selftest_module = host_module(b, "tools/oracle/selftest.zig");
    selftest_module.addImport("oracle", oracle);
    selftest_module.addImport("corpus", corpus_names);
    const selftest = b.addExecutable(.{ .name = "oracle_selftest", .root_module = selftest_module });
    const run = b.addRunArtifact(selftest);
    // Zig runs a program every time unless its step has an output or a check. This check lets Zig keep
    // the result until the program or its input changes.
    run.expectExitCode(0);
    oracle_corpus.add_args(b, run, corpus);
    selftest_step.dependOn(&run.step);

    const inputs: BenchInputs = .{ .oracle = oracle, .timing = timing, .corpus = corpus, .baseline = baseline };
    const bench_module = deflate_bench_module(b, inputs, graph, baseline, .release_safe);
    const bench_run = run_program(b, inputs, "bench_deflate", bench_module);
    bench_step.dependOn(&bench_run.step);
    // Decision 17's measurement: the same A/B with stdx built ReleaseFast, a measuring device
    // only, run after the benchmark on the same host. The two graphs share source files, which one
    // compilation cannot hold twice, so it is a program of its own.
    const release_fast_graph = modules.add(b, .{ .target = baseline, .optimize = .ReleaseFast, .visibility = .private });
    const release_fast_module = deflate_bench_module(b, inputs, release_fast_graph, baseline, .release_fast);
    const release_fast_run = run_program(b, inputs, "bench_deflate_release_fast", release_fast_module);
    release_fast_run.step.dependOn(&bench_run.step);
    bench_step.dependOn(&release_fast_run.step);

    const install = b.addInstallDirectory(.{
        .source_dir = corpus.pieces,
        .install_dir = .prefix,
        .install_subdir = "corpus",
    });
    corpus_step.dependOn(&install.step);

    const checksum_module = b.createModule(.{
        .root_source_file = b.path("tools/differential/checksum.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
    });
    checksum_module.addImport("oracle", oracle);
    checksum_module.addImport("corpus", corpus_names);
    checksum_module.addImport("codec", graph.codec);
    checksum_module.addImport("platform", graph.platform);
    checksum_module.addImport("hash", graph.hash);
    checksum_module.addOptions("host_features", host_features(b));
    const checksum_check = b.addExecutable(.{ .name = "differential_checksum", .root_module = checksum_module });
    const checksum_run = b.addRunArtifact(checksum_check);
    oracle_corpus.add_args(b, checksum_run, corpus);
    checksum_step.dependOn(&checksum_run.step);

    const verdicts = host_module(b, "tools/oracle/verdicts.zig");
    const deflate_module = b.createModule(.{
        .root_source_file = b.path("tools/differential/deflate.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
    });
    deflate_module.addImport("oracle", oracle);
    deflate_module.addImport("corpus", corpus_names);
    deflate_module.addImport("codec", graph.codec);
    deflate_module.addImport("platform", graph.platform);
    deflate_module.addImport("deflate", graph.deflate);
    deflate_module.addImport("zlib", graph.zlib);
    deflate_module.addImport("gzip", graph.gzip);
    deflate_module.addImport("verdicts", verdicts);
    const deflate_check = b.addExecutable(.{ .name = "differential_deflate", .root_module = deflate_module });
    const deflate_run = b.addRunArtifact(deflate_check);
    oracle_corpus.add_args(b, deflate_run, corpus);
    deflate_step.dependOn(&deflate_run.step);

    const encode_module = b.createModule(.{
        .root_source_file = b.path("tools/differential/encode.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
    });
    const encode_graph = if (options.encode_optimize == .ReleaseSafe) graph else modules.add(b, .{ .target = baseline, .optimize = options.encode_optimize, .visibility = .private });
    encode_module.addImport("oracle", oracle);
    encode_module.addImport("corpus", corpus_names);
    encode_module.addImport("codec", encode_graph.codec);
    encode_module.addImport("platform", encode_graph.platform);
    encode_module.addImport("deflate", encode_graph.deflate);
    encode_module.addImport("zlib", encode_graph.zlib);
    encode_module.addImport("gzip", encode_graph.gzip);
    const encode_check = b.addExecutable(.{ .name = "differential_encode", .root_module = encode_module });
    const encode_run = b.addRunArtifact(encode_check);
    encode_run.has_side_effects = true;
    if (b.args) |args| encode_run.addArgs(args);
    // A Debug build of stdx keeps the encoder's runtime safety checks whatever a caller chose
    // (decision 49), and the check is told so.
    if (options.encode_optimize == .Debug) encode_run.addArg("--stdx-debug");
    oracle_corpus.add_args(b, encode_run, corpus);
    encode_step.dependOn(&encode_run.step);

    const zstd_module = b.createModule(.{
        .root_source_file = b.path("tools/differential/zstd.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
    });
    zstd_module.addImport("oracle", oracle);
    zstd_module.addImport("corpus", corpus_names);
    zstd_module.addImport("codec", graph.codec);
    zstd_module.addImport("platform", graph.platform);
    zstd_module.addImport("zstd", graph.zstd);
    zstd_module.addImport("verdicts", verdicts);
    const zstd_check = b.addExecutable(.{ .name = "differential_zstd", .root_module = zstd_module });
    const zstd_run = b.addRunArtifact(zstd_check);
    zstd_run.has_side_effects = true;
    oracle_corpus.add_args(b, zstd_run, corpus);
    zstd_step.dependOn(&zstd_run.step);

    oracle_zstd_encode.add(b, zstd_encode_step, .{ .oracle = oracle, .corpus_names = corpus_names, .corpus = corpus, .baseline = baseline, .graph = encode_graph });
    oracle_brotli_encode.add(b, brotli_encode_step, .{ .oracle = oracle, .corpus_names = corpus_names, .corpus = corpus, .baseline = baseline, .graph = encode_graph });

    const brotli_module = b.createModule(.{
        .root_source_file = b.path("tools/differential/brotli.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
    });
    brotli_module.addImport("oracle", oracle);
    brotli_module.addImport("corpus", corpus_names);
    brotli_module.addImport("codec", graph.codec);
    brotli_module.addImport("platform", graph.platform);
    brotli_module.addImport("brotli", graph.brotli);
    brotli_module.addImport("verdicts", verdicts);
    const brotli_check = b.addExecutable(.{ .name = "differential_brotli", .root_module = brotli_module });
    const brotli_run = b.addRunArtifact(brotli_check);
    brotli_run.has_side_effects = true;
    oracle_corpus.add_args(b, brotli_run, corpus);
    brotli_step.dependOn(&brotli_run.step);

    // Decision 17's measurement for each decoder, after its benchmark: stdx built ReleaseFast.
    inline for (.{ .{ bench_zstd_step, zstd_bench }, .{ bench_brotli_step, brotli_bench } }) |decoder_bench| {
        const safe_run = add_bench_decoder(b, inputs, graph, false, decoder_bench[1]);
        const fast_run = add_bench_decoder(b, inputs, release_fast_graph, true, decoder_bench[1]);
        fast_run.step.dependOn(&safe_run.step);
        decoder_bench[0].dependOn(&fast_run.step);
    }

    const baselines_module = host_module(b, "bench/baselines/baselines.zig");
    if (!baselines.link(b, baselines_module)) return;
    bench_module.addImport("baselines", baselines_module);
    // Decision 34: on an x86-64 host with x86-64-v3's instructions, the decoding table again with
    // stdx built for x86-64-v3, after the two programs above.
    if (x86_64_v3_host(b)) {
        const v3 = b.resolveTargetQuery(.{ .cpu_model = .{ .explicit = &std.Target.x86.cpu.x86_64_v3 } });
        const v3_graph = modules.add(b, .{ .target = v3, .optimize = .ReleaseSafe, .visibility = .private });
        const v3_module = deflate_bench_module(b, inputs, v3_graph, v3, .x86_64_v3);
        v3_module.addImport("baselines", baselines_module);
        const v3_run = run_program(b, inputs, "bench_deflate_x86_64_v3", v3_module);
        v3_run.step.dependOn(&release_fast_run.step);
        bench_step.dependOn(&v3_run.step);
    }
    const profile_module = b.createModule(.{
        .root_source_file = b.path("bench/profile/profile.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
    });
    profile_module.addImport("oracle", oracle);
    profile_module.addImport("codec", graph.codec);
    profile_module.addImport("platform", graph.platform);
    profile_module.addImport("gzip", graph.gzip);
    profile_module.addImport("deflate", graph.deflate);
    profile_module.addImport("zstd", graph.zstd);
    profile_module.addImport("brotli", graph.brotli);
    profile_module.addImport("baselines", baselines_module);
    profile_module.addImport("timing", timing);
    const profile = b.addExecutable(.{ .name = "bench_profile", .root_module = profile_module });
    b.installArtifact(profile);
    const profile_run = b.addRunArtifact(profile);
    profile_run.has_side_effects = true;
    oracle_corpus.add_args(b, profile_run, corpus);
    profile_step.dependOn(&profile_run.step);
    const bench_checksum_module = b.createModule(.{
        .root_source_file = b.path("bench/checksum/checksum.zig"),
        .target = baseline,
        .optimize = .ReleaseSafe,
    });
    bench_checksum_module.addImport("timing", timing);
    bench_checksum_module.addImport("oracle", oracle);
    bench_checksum_module.addImport("baselines", baselines_module);
    bench_checksum_module.addImport("codec", graph.codec);
    bench_checksum_module.addImport("platform", graph.platform);
    bench_checksum_module.addImport("hash", graph.hash);
    const bench_checksum = b.addExecutable(.{ .name = "bench_checksum", .root_module = bench_checksum_module });
    b.installArtifact(bench_checksum);
    const bench_checksum_run = b.addRunArtifact(bench_checksum);
    bench_checksum_run.has_side_effects = true;
    bench_checksum_step.dependOn(&bench_checksum_run.step);
    oracle_base64.add(b, bench_base64_step, timing, graph, baseline);
    oracle_log.add(b, bench_log_step, timing, graph, baseline, corpus);
    oracle_trace.add(b, bench_trace_step, timing, graph, baseline);
    oracle_template.add(b, bench_template_step, timing, graph, baseline);

    if (oracle_json.add_bench_json(b, timing, graph, baseline)) |bench_json| {
        bench_json_step.dependOn(&oracle_json.run(b, bench_json, corpus, .time).step);
        // After the decoders' counters, so the two programs neither share the core nor mix their
        // tables.
        const json_profile = oracle_json.run(b, bench_json, corpus, .profile);
        json_profile.step.dependOn(&profile_run.step);
        profile_step.dependOn(&json_profile.step);
    }

    const tested = .{ oracle, corpus_names, shuffle_module, timing, baselines_module, selftest_module, bench_module, checksum_module, verdicts, deflate_module, encode_module, zstd_module, brotli_module, profile_module };
    inline for (tested) |module| {
        const tests = b.addTest(.{ .root_module = module });
        test_step.dependOn(&b.addRunArtifact(tests).step);
    }
}

/// What each decoder benchmark program is built from.
const BenchInputs = struct {
    oracle: *std.Build.Module,
    timing: *std.Build.Module,
    corpus: oracle_corpus.Corpus,
    baseline: std.Build.ResolvedTarget,
};

/// A decoder benchmark: its program's source, the name it installs as, and the codec module it
/// times, by its name in the module graph.
const DecoderBench = struct { source: []const u8, name: []const u8, codec: []const u8 };
const zstd_bench: DecoderBench = .{ .source = "bench/zstd/zstd.zig", .name = "bench_zstd", .codec = "zstd" };
const brotli_bench: DecoderBench = .{ .source = "bench/brotli/brotli.zig", .name = "bench_brotli", .codec = "brotli" };

/// `bench`'s program over the corpora, against the library `graph` holds: ReleaseSafe, or
/// ReleaseFast for decision 17's measurement, where the root is ReleaseFast too, since Zig 0.16
/// takes runtime safety from the root module for every module the program imports.
fn add_bench_decoder(b: *std.Build, inputs: BenchInputs, graph: modules.Modules, release_fast: bool, comptime bench: DecoderBench) *std.Build.Step.Run {
    const module = b.createModule(.{
        .root_source_file = b.path(bench.source),
        .target = inputs.baseline,
        .optimize = if (release_fast) .ReleaseFast else .ReleaseSafe,
    });
    module.addImport("oracle", inputs.oracle);
    module.addImport("timing", timing_module(b, graph));
    module.addImport("codec", graph.codec);
    module.addImport("platform", graph.platform);
    module.addImport(bench.codec, @field(graph, bench.codec));
    module.addOptions("bench_options", bench_options(b, if (release_fast) .release_fast else .release_safe));
    return run_program(b, inputs, if (release_fast) bench.name ++ "_release_fast" else bench.name, module);
}

/// bench/deflate/deflate.zig over the library `graph` holds, built for `target`: ReleaseSafe, or
/// ReleaseFast for decision 17's measurement, where the root is ReleaseFast too, since Zig 0.16
/// takes runtime safety from the root module for every module the program imports.
fn deflate_bench_module(b: *std.Build, inputs: BenchInputs, graph: modules.Modules, target: std.Build.ResolvedTarget, mode: BenchMode) *std.Build.Module {
    const module = b.createModule(.{
        .root_source_file = b.path("bench/deflate/deflate.zig"),
        .target = target,
        .optimize = if (mode == .release_fast) .ReleaseFast else .ReleaseSafe,
    });
    module.addImport("oracle", inputs.oracle);
    module.addImport("timing", timing_module(b, graph));
    inline for (.{ "codec", "platform", "deflate", "gzip", "hash" }) |name| module.addImport(name, @field(graph, name));
    module.addOptions("bench_options", bench_options(b, mode));
    return module;
}

/// The timing loop over `graph`'s `platform`, whose `memset` each benchmark program exports
/// (decision 41). The timing loop runs between every repetition, so it is built as the benchmarks
/// are. Every codec of `graph` imports that `platform` for `CpuFeatures`, and a program holds one
/// module for each file, so a program over a graph of its own takes a timing loop of its own.
fn timing_module(b: *std.Build, graph: modules.Modules) *std.Build.Module {
    const timing = b.createModule(.{
        .root_source_file = b.path("bench/timing/timing.zig"),
        .target = b.graph.host,
        .optimize = .ReleaseSafe,
    });
    timing.addImport("platform", graph.platform);
    return timing;
}

/// A benchmark program named `name`, installed, and run over the corpora.
fn run_program(b: *std.Build, inputs: BenchInputs, name: []const u8, module: *std.Build.Module) *std.Build.Step.Run {
    const program = b.addExecutable(.{ .name = name, .root_module = module });
    b.installArtifact(program);
    const run = b.addRunArtifact(program);
    run.has_side_effects = true;
    oracle_corpus.add_args(b, run, inputs.corpus);
    return run;
}

/// What a benchmark program measures: stdx as a caller builds it, decision 17's ReleaseFast
/// measuring device, or DEFLATE decoding with stdx built for x86-64-v3 (decision 34).
const BenchMode = enum { release_safe, release_fast, x86_64_v3 };

/// A benchmark program's options: its mode, as one flag each.
fn bench_options(b: *std.Build, mode: BenchMode) *std.Build.Step.Options {
    const options = b.addOptions();
    options.addOption(bool, "release_fast", mode == .release_fast);
    options.addOption(bool, "x86_64_v3", mode == .x86_64_v3);
    return options;
}

/// Whether the build host runs x86-64-v3's instructions, which `bench_deflate_x86_64_v3` needs: the
/// level's instruction sets alone, since Zig's model of the level also names tuning features a
/// CPU's detection need not report.
fn x86_64_v3_host(b: *std.Build) bool {
    const cpu = b.graph.host.result.cpu;
    return cpu.arch == .x86_64 and std.Target.x86.featureSetHasAll(cpu.features, .{
        .avx2, .bmi, .bmi2, .f16c, .fma, .lzcnt, .movbe, .xsave, .cx16, .popcnt, .sahf, .sse4_2, .ssse3,
    });
}

/// The SIMD features of the build host, which runs the checks: those that Zig's own detection finds, or
/// those of the CPU that `STDX_CPU` names. They are the oracle for `platform.CpuFeatures.detect()`, which
/// the checks require to find at least as many. So tools/ci.sh unsets the variable for
/// `differential-checksum`.
fn host_features(b: *std.Build) *std.Build.Step.Options {
    const cpu = b.graph.host.result.cpu;
    const x86 = std.Target.x86;
    const aarch64 = std.Target.aarch64;
    const is_x86_64 = cpu.arch == .x86_64;
    const is_aarch64 = cpu.arch == .aarch64;
    const options = b.addOptions();
    options.addOption(bool, "pclmul", is_x86_64 and x86.featureSetHasAll(cpu.features, .{ .pclmul, .sse4_1 }));
    options.addOption(bool, "sse4_2", is_x86_64 and x86.featureSetHas(cpu.features, .sse4_2));
    options.addOption(bool, "avx2", is_x86_64 and x86.featureSetHas(cpu.features, .avx2));
    options.addOption(bool, "vpclmul", is_x86_64 and x86.featureSetHasAll(cpu.features, .{ .vpclmulqdq, .avx2 }));
    options.addOption(bool, "avx512", is_x86_64 and x86.featureSetHasAll(cpu.features, .{ .avx512f, .avx512bw, .avx512dq, .avx512vl }));
    options.addOption(bool, "vnni", is_x86_64 and x86.featureSetHas(cpu.features, .avx512vnni));
    options.addOption(bool, "vpmullq_fast", is_x86_64 and x86.featureSetHasAll(cpu.features, .{ .avx512f, .avx512bw, .avx512dq, .avx512vl }) and
        std.mem.startsWith(u8, cpu.model.name, "znver"));
    options.addOption(bool, "crc32", is_aarch64 and aarch64.featureSetHas(cpu.features, .crc));
    options.addOption(bool, "pmull", is_aarch64 and aarch64.featureSetHas(cpu.features, .aes));
    options.addOption(bool, "dotprod", is_aarch64 and aarch64.featureSetHas(cpu.features, .dotprod));
    return options;
}

/// A module compiled for the build host in Debug: every tool.
fn host_module(b: *std.Build, root_source_file: []const u8) *std.Build.Module {
    return b.createModule(.{
        .root_source_file = b.path(root_source_file),
        .target = b.graph.host,
        .optimize = .Debug,
    });
}
