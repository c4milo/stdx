//! A project of its own that depends on stdx the way the README says, with this tree as the
//! dependency. `zig build readme-check` builds it with a nested `zig build` and runs the program
//! it builds, so the README's two `build.zig` lines are shown to work, and not only to parse.
const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const exe = b.addExecutable(.{
        .name = "consumer",
        .root_module = b.createModule(.{ .root_source_file = b.path("main.zig"), .target = target }),
    });
    const stdx = b.dependency("stdx", .{ .target = target, .release = true });
    exe.root_module.addImport("stdx", stdx.module("stdx"));
    b.installArtifact(exe);

    // `stdx.crypto` (src/crypto/README.md): a program of its own, so the README's lines above stay
    // the ones a program with no cryptography writes, and fetch no chapulin.
    const crypto_exe = b.addExecutable(.{
        .name = "consumer-crypto",
        .root_module = b.createModule(.{ .root_source_file = b.path("crypto.zig"), .target = target }),
    });
    const stdx_crypto = b.dependency("stdx", .{ .target = target, .release = true, .crypto = true });
    crypto_exe.root_module.addImport("stdx", stdx_crypto.module("stdx"));
    // The private authority of its example is the one of stdx's own tests.
    for ([_][]const u8{ "authority.pem", "authority.key.pem" }) |name| {
        crypto_exe.root_module.addAnonymousImport(name, .{ .root_source_file = stdx_crypto.path(b.fmt("src/crypto/testdata/{s}", .{name})) });
    }
    b.installArtifact(crypto_exe);

    // The adapter of `stdx.log` to `std.log` (src/log/README.md): a program of its own, since
    // its root sets the `logFn` of its `std_options`.
    const std_log_exe = b.addExecutable(.{
        .name = "consumer-std-log",
        .root_module = b.createModule(.{ .root_source_file = b.path("std_log.zig"), .target = target }),
    });
    std_log_exe.root_module.addImport("stdx", stdx.module("stdx"));
    b.installArtifact(std_log_exe);

    // `stdx.trace` (src/trace/README.md): a program of its own, since it reads the clock and the
    // system's random source through its `main`'s `std.process.Init`.
    const trace_exe = b.addExecutable(.{
        .name = "consumer-trace",
        .root_module = b.createModule(.{ .root_source_file = b.path("trace.zig"), .target = target }),
    });
    trace_exe.root_module.addImport("stdx", stdx.module("stdx"));
    b.installArtifact(trace_exe);

    // `stdx.template` (src/template/README.md): a program of its own, with its page beside it.
    const template_exe = b.addExecutable(.{
        .name = "consumer-template",
        .root_module = b.createModule(.{ .root_source_file = b.path("template.zig"), .target = target }),
    });
    template_exe.root_module.addImport("stdx", stdx.module("stdx"));
    b.installArtifact(template_exe);

    // `stdx.encoding.toml` (src/encoding/toml/README.md): a program of its own, with its settings.
    const toml_exe = b.addExecutable(.{
        .name = "consumer-toml",
        .root_module = b.createModule(.{ .root_source_file = b.path("toml.zig"), .target = target }),
    });
    toml_exe.root_module.addImport("stdx", stdx.module("stdx"));
    b.installArtifact(toml_exe);

    // `stdx.encoding.xml` (src/encoding/xml/README.md): a program of its own, with its document.
    const xml_exe = b.addExecutable(.{
        .name = "consumer-xml",
        .root_module = b.createModule(.{ .root_source_file = b.path("xml.zig"), .target = target }),
    });
    xml_exe.root_module.addImport("stdx", stdx.module("stdx"));
    b.installArtifact(xml_exe);

    // `stdx.regex` (src/regex/README.md): a program of its own, for a pattern that it does not trust.
    const regex_exe = b.addExecutable(.{
        .name = "consumer-regex",
        .root_module = b.createModule(.{ .root_source_file = b.path("regex.zig"), .target = target }),
    });
    regex_exe.root_module.addImport("stdx", stdx.module("stdx"));
    b.installArtifact(regex_exe);

    // The records of the picture of `std.log`'s messages (src/log/README.md), which
    // `tools/log_picture.py` draws: a program of its own, since its root sets a `logFn` too.
    const std_log_picture_exe = b.addExecutable(.{
        .name = "consumer-std-log-picture",
        .root_module = b.createModule(.{ .root_source_file = b.path("std_log_picture.zig"), .target = target }),
    });
    std_log_picture_exe.root_module.addImport("stdx", stdx.module("stdx"));
    b.installArtifact(std_log_picture_exe);

    // `stdx.log`'s examples (src/log/README.md): tests in stdx's tree, which this project builds
    // over the module `stdx`, as it builds its own programs (decision 88 as amended). Its keyed
    // hash needs `stdx.crypto` (decision 92).
    const log_examples = b.addTest(.{
        .name = "log-examples",
        .root_module = b.createModule(.{ .root_source_file = stdx_crypto.path("src/log/examples/server.zig"), .target = target }),
    });
    log_examples.root_module.addImport("stdx", stdx_crypto.module("stdx"));
    b.installArtifact(log_examples);

    // `stdx.rate_limit`'s examples (src/rate_limit/README.md), built as those of `stdx.log`.
    const rate_limit_examples = b.addTest(.{
        .name = "rate-limit-examples",
        .root_module = b.createModule(.{ .root_source_file = stdx.path("src/rate_limit/examples/server.zig"), .target = target }),
    });
    rate_limit_examples.root_module.addImport("stdx", stdx.module("stdx"));
    b.installArtifact(rate_limit_examples);

    // The document of `stdx.encoding.json` (src/encoding/json/README.md), built as those of `stdx.log`.
    const json_examples = b.addTest(.{
        .name = "json-examples",
        .root_module = b.createModule(.{ .root_source_file = stdx.path("src/encoding/json/examples/orders.zig"), .target = target }),
    });
    json_examples.root_module.addImport("stdx", stdx.module("stdx"));
    b.installArtifact(json_examples);

    // The first program over the stdx of `.crypto = true`: it names no `stdx.crypto`, but it links
    // chapulin's objects, and with them their hook, `ch_assert_fail`.
    const unnamed_exe = b.addExecutable(.{
        .name = "consumer-crypto-unnamed",
        .root_module = b.createModule(.{ .root_source_file = b.path("main.zig"), .target = target }),
    });
    unnamed_exe.root_module.addImport("stdx", stdx_crypto.module("stdx"));
    b.installArtifact(unnamed_exe);
}
