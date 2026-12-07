//! io: stdx owns no I/O (CLAUDE.md, Non-negotiables; decision 2; invariant 2). A codec reads
//! octets the caller already has and writes into storage the caller owns. It opens no file or
//! socket, starts no thread, and makes no syscall.
//!
//! Over every `.zig` file under `src/`, the rule flags a chain that starts with one of
//! `forbidden_prefixes` at a dot boundary: the syscall surface (`std.posix`, `std.os`, `std.c`),
//! the filesystem, the network, threads, the `std.Io` interface every blocking call takes, the
//! process table, and the two ways to write to standard error, `std.log` and `std.debug.print`.
//! `std.debug.assert` stays allowed: it is on the list of neither.
//!
//! Three names under `std.Io` are allowed, each only as the whole chain: `std.Io.Reader` and
//! `std.Io.Writer`, the interfaces `codec.IoReader` and `codec.IoWriter` implement, and
//! `std.Io.Limit`, the count their `stream` takes (decision 56). They move octets between the
//! caller's buffers through the caller's vtables, and reach no host on their own. A chain past them,
//! such as `std.Io.Reader.fixed`, stays forbidden, and so do `std.Io.File` and `std.Io.net`.
//!
//! One name under `std.log` is allowed, only as the whole chain: `std.log.Level`, the type of the
//! levels in the signature of `std.options.logFn`. The adapter of `log` to `std.log` names it
//! (decision 91). A type reaches no host. `std.log.info`, `std.log.scoped` and `std.log.defaultLog`
//! write to standard error, and stay forbidden.
//!
//! `src/platform/` is the one exception (decision 40). Its detection reads the auxiliary vector
//! on aarch64 Linux with `getauxval`, which reads memory and makes no syscall. The rule reads that
//! directory under a configuration of its own, which allows that call and refuses every other
//! chain the list names, so detection opens no file, makes no syscall, starts no thread and
//! prints nothing. Every other directory refuses `getauxval` too: the CPU's reads all sit in
//! `platform` (decisions 21 and 40 as amended on 2026-11-24). The codecs import `platform` for the
//! type `CpuFeatures`, and the `cpu-probe` rule refuses a call of its detection outside it
//! (invariant 14).
//!
//! The rule reads what a file names, not what it reaches. A module that received another module
//! from build/modules.zig can call through it, and this rule cannot see where that call ends up.
//! The module graph bounds that, and no library module receives a package (invariant 14).
//!
//! The rule is pepegrillo's `forbidden_references` (decision 7). This file holds stdx's
//! configuration of it and the fixtures that pin that configuration.

const std = @import("std");
const pepegrillo = @import("pepegrillo");
const lint = pepegrillo.lint;
const forbidden_references = lint.rules.forbidden_references;

/// A chain that starts with one of these at a dot boundary is a finding. Each names a way to
/// reach the host.
const forbidden_prefixes = [_][]const u8{
    "std.posix",
    "std.os",
    "std.c",
    "std.fs",
    "std.net",
    "std.Thread",
    "std.Io",
    "std.process",
    "std.log",
    "std.debug.print",
};

/// The chains under a forbidden prefix that every module may name: the interfaces and the levels
/// below.
const exceptions = io_interfaces ++ log_levels;

/// The three chains under `std.Io` that reach no host (decision 56). Each exception's prefix is the
/// whole chain, and its last segment is the chain's own, so it allows that chain and nothing past
/// it.
const io_interfaces = [_]forbidden_references.Exception{
    .{ .prefix = "std.Io.Reader", .last_segment_prefixes = &.{"Reader"} },
    .{ .prefix = "std.Io.Writer", .last_segment_prefixes = &.{"Writer"} },
    .{ .prefix = "std.Io.Limit", .last_segment_prefixes = &.{"Limit"} },
};

/// The one chain under `std.log` that reaches no host: the type of its levels (decision 91). The
/// exception allows that chain and nothing past it, as `io_interfaces` does.
const log_levels = [_]forbidden_references.Exception{
    .{ .prefix = "std.log.Level", .last_segment_prefixes = &.{"Level"} },
};

/// The one directory under `src/` that may read the auxiliary vector: the `platform` module
/// (decision 40).
const platform_directory = "src/platform";

/// The calls `platform` may make beside the interfaces. `getauxval` reads the auxiliary vector the
/// kernel wrote into the process's memory at start, with no syscall. Zig's reader,
/// `std.os.linux.getauxval`, and libc's, `std.c.getauxval`, read the same memory; a program that
/// links libc has only libc's filled. `CpuFeatures.detect` reads the CPU's features from it on
/// aarch64 Linux (decisions 21 and 40).
const platform_exceptions = exceptions ++ [_]forbidden_references.Exception{
    .{ .prefix = "std.os.linux", .last_segment_prefixes = &.{"getauxval"} },
    .{ .prefix = "std.c", .last_segment_prefixes = &.{"getauxval"} },
};

/// The configuration of every module but `platform`. It reads every other file under `src/`:
/// stdx has no test-only endpoint, so no other directory is exempt.
pub const config: forbidden_references.Config = .{
    .name = "io",
    .scope = .{
        .extensions = &.{lint.paths.zig_extension},
        .include_directories = &.{"src"},
        .exclude_directories = &.{platform_directory},
    },
    .prefixes = &forbidden_prefixes,
    .exceptions = &exceptions,
    .reason = "stdx owns no I/O (decision 2, invariant 2)",
};

/// The configuration of `platform`: the same list, with `getauxval` allowed.
pub const platform_config: forbidden_references.Config = .{
    .name = config.name,
    .scope = .{ .extensions = &.{lint.paths.zig_extension}, .include_directories = &.{platform_directory} },
    .prefixes = &forbidden_prefixes,
    .exceptions = &platform_exceptions,
    .reason = "platform reads the CPU and nothing else (decision 40, invariant 2)",
};

const Rule = forbidden_references.Rule(config);
const PlatformRule = forbidden_references.Rule(platform_config);
pub const name = Rule.name;

/// Both configurations, under the one name. Their scopes do not overlap, so each file is read
/// under one of them.
pub fn check(context: *lint.report.Context, file: *const lint.report.File) !void {
    try Rule.check(context, file);
    try PlatformRule.check(context, file);
}

// Tests. Each fixture pins one shape from the header.

const testing = std.testing;
const harness = lint.harness;

const module_graph = @import("module_graph.zig");

const reason = "stdx owns no I/O (decision 2, invariant 2)";
const platform_reason = "platform reads the CPU and nothing else (decision 40, invariant 2)";

fn findings_of(
    arena: std.mem.Allocator,
    path: []const u8,
    source: [:0]const u8,
) ![]const lint.report.Finding {
    return harness.run(arena, @This(), path, source);
}

const passing_fixture: [:0]const u8 =
    \\const std = @import("std");
    \\const codec = @import("codec");
    \\
    \\/// Reads a stored block's length out of octets the caller has already read.
    \\pub fn read_length(input: []const u8) !u16 {
    \\    if (input.len < 2) return error.Truncated;
    \\    std.debug.assert(input.len >= 2);
    \\    return std.mem.readInt(u16, input[0..2], .little);
    \\}
;

const failing_fixture: [:0]const u8 =
    \\const std = @import("std");
    \\
    \\pub fn decode_file(path: []const u8) !void {
    \\    const file = try std.fs.cwd().openFile(path, .{});
    \\    const thread = try std.Thread.spawn(.{}, run, .{file});
    \\    thread.join();
    \\    std.debug.print("done\n", .{});
    \\}
;

test "io passes a file that decodes octets the caller read" {
    var arena_state = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena_state.deinit();
    const findings = try findings_of(arena_state.allocator(), "src/compress/deflate/stored.zig", passing_fixture);
    try harness.expect_messages(findings, &.{});
}

test "io flags the filesystem, a thread and a print" {
    var arena_state = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena_state.deinit();
    const findings = try findings_of(arena_state.allocator(), "src/compress/deflate/stored.zig", failing_fixture);
    try harness.expect_messages(findings, &.{
        "reference to std.fs.cwd: " ++ reason,
        "reference to std.Thread.spawn: " ++ reason,
        "reference to std.debug.print: " ++ reason,
    });
    try testing.expectEqual(4, findings[0].line);
}

test "io flags every prefix on its list, in a parameter type as well as a body" {
    var arena_state = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena_state.deinit();
    const findings = try findings_of(arena_state.allocator(), "src/compress/zstd/zstd.zig",
        \\fn send(socket: std.posix.socket_t, file: std.fs.File, count: u32) void {}
        \\const reader = std.Io.File;
        \\const argv = std.process.args;
        \\const listener = std.net.Server;
        \\const worker = std.Thread;
        \\const system = std.os.linux;
        \\const libc = std.c.write;
        \\const logger = std.log.scoped;
    );
    try harness.expect_messages(findings, &.{
        "reference to std.posix.socket_t: " ++ reason,
        "reference to std.fs.File: " ++ reason,
        "reference to std.Io.File: " ++ reason,
        "reference to std.process.args: " ++ reason,
        "reference to std.net.Server: " ++ reason,
        "reference to std.Thread: " ++ reason,
        "reference to std.os.linux: " ++ reason,
        "reference to std.c.write: " ++ reason,
        "reference to std.log.scoped: " ++ reason,
    });
}

/// Both readers of the auxiliary vector, then two calls beside them that make a syscall.
const auxiliary_vector_fixture: [:0]const u8 =
    \\const word = std.os.linux.getauxval(std.elf.AT_HWCAP);
    \\const libc_word = std.c.getauxval(std.elf.AT_HWCAP);
    \\const pid = std.os.linux.getpid();
    \\const libc_pid = std.c.getpid();
;

test "io allows platform getauxval, which reads memory, and nothing else under std.os or std.c" {
    var arena_state = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena_state.deinit();
    const findings = try findings_of(arena_state.allocator(), "src/platform/platform_cpu_features.zig", auxiliary_vector_fixture);
    try harness.expect_messages(findings, &.{
        "reference to std.os.linux.getpid: " ++ platform_reason,
        "reference to std.c.getpid: " ++ platform_reason,
    });
}

test "io refuses getauxval outside platform, which holds every read of the CPU" {
    var arena_state = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena_state.deinit();
    const findings = try findings_of(arena_state.allocator(), "src/codec/io_reader.zig", auxiliary_vector_fixture);
    try harness.expect_messages(findings, &.{
        "reference to std.os.linux.getauxval: " ++ reason,
        "reference to std.c.getauxval: " ++ reason,
        "reference to std.os.linux.getpid: " ++ reason,
        "reference to std.c.getpid: " ++ reason,
    });
}

test "io allows std.Io.Reader, std.Io.Writer and std.Io.Limit, and nothing past them" {
    var arena_state = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena_state.deinit();
    const findings = try findings_of(arena_state.allocator(), "src/compress/gzip/io.zig",
        \\const Reader = std.Io.Reader;
        \\const Writer = std.Io.Writer;
        \\const Limit = std.Io.Limit;
        \\const fixed = std.Io.Reader.fixed;
        \\const Discarding = std.Io.Writer.Discarding;
        \\const file_reader = std.Io.File.Reader;
        \\const stream_writer = std.Io.net.Stream.Writer;
        \\const Readers = std.Io.Readers;
    );
    try harness.expect_messages(findings, &.{
        "reference to std.Io.Reader.fixed: " ++ reason,
        "reference to std.Io.Writer.Discarding: " ++ reason,
        "reference to std.Io.File.Reader: " ++ reason,
        "reference to std.Io.net.Stream.Writer: " ++ reason,
        "reference to std.Io.Readers: " ++ reason,
    });
}

test "io allows std.log.Level, and nothing else of std.log" {
    var arena_state = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena_state.deinit();
    const findings = try findings_of(arena_state.allocator(), "src/log/std_log.zig",
        \\const Level = std.log.Level;
        \\fn log(comptime level: std.log.Level, args: anytype) void {}
        \\const text = std.log.Level.asText;
        \\const info = std.log.info;
        \\const scoped = std.log.scoped;
        \\const default_log = std.log.defaultLog;
        \\const Levels = std.log.Levels;
    );
    try harness.expect_messages(findings, &.{
        "reference to std.log.Level.asText: " ++ reason,
        "reference to std.log.info: " ++ reason,
        "reference to std.log.scoped: " ++ reason,
        "reference to std.log.defaultLog: " ++ reason,
        "reference to std.log.Levels: " ++ reason,
    });
}

test "io does not flag a name that merely starts with the same letters" {
    var arena_state = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena_state.deinit();
    const findings = try findings_of(arena_state.allocator(), "src/compress/zstd/zstd.zig",
        \\const bytes = constants.std_posix_bytes;
        \\const hash = std.crypto.hash.sha2.Sha256;
        \\const order = std.mem.readInt(u32, bytes[0..4], .big);
        \\const check = std.debug.assert;
    );
    try harness.expect_messages(findings, &.{});
}

test "io reads src/ and nothing outside it" {
    var arena_state = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena_state.deinit();
    const arena = arena_state.allocator();
    try testing.expect(config.scope.applies("src/compress/zstd/zstd.zig"));
    try testing.expect(config.scope.applies("./src/codec/deep/reader.zig"));
    try testing.expect(!config.scope.applies("tools/lint/main.zig"));
    try testing.expect(!config.scope.applies("build/modules.zig"));
    try harness.expect_messages(try findings_of(arena, "tools/graph_check.zig", failing_fixture), &.{});
}

/// A syscall, then the reader of the auxiliary vector, then a file, a libc call, a print and a
/// thread: what the detection of `platform` might be tempted to reach.
const syscall_fixture: [:0]const u8 =
    \\const found = std.c.sysctlbyname("hw.optional.arm.FEAT_AES", &value, &value_len, null, 0);
    \\const word = std.os.linux.getauxval(std.elf.AT_HWCAP);
    \\const info = try std.fs.cwd().openFile("/proc/cpuinfo", .{});
    \\const descriptor = std.c.open("/proc/cpuinfo", 0);
    \\const shown = std.debug.print("{}\n", .{value});
    \\const worker = std.Thread.spawn;
;

test "io refuses sysctlbyname everywhere, and getauxval in every module but platform" {
    var arena_state = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena_state.deinit();
    const arena = arena_state.allocator();
    var modules_read: usize = 0;
    for (module_graph.expected_graph) |module| {
        if (std.mem.eql(u8, module.name, "platform")) continue;
        const directory = module.directory orelse module.name;
        const separator = if (directory.len == 0) "" else "/";
        const path = try std.fmt.allocPrint(arena, "src/{s}{s}{s}.zig", .{ directory, separator, module.name });
        try harness.expect_messages(try findings_of(arena, path, syscall_fixture), &.{
            "reference to std.c.sysctlbyname: " ++ reason,
            "reference to std.os.linux.getauxval: " ++ reason,
            "reference to std.fs.cwd: " ++ reason,
            "reference to std.c.open: " ++ reason,
            "reference to std.debug.print: " ++ reason,
            "reference to std.Thread.spawn: " ++ reason,
        });
        modules_read += 1;
    }
    try testing.expectEqual(module_graph.expected_graph.len - 1, modules_read);
    // A file named for the platform outside its directory is another module's.
    const outside = try findings_of(arena, "src/encoding/json/platform.zig", syscall_fixture);
    try testing.expectEqualStrings("reference to std.c.sysctlbyname: " ++ reason, outside[0].message);
}

test "io allows platform getauxval, and refuses everything else there, sysctlbyname included" {
    var arena_state = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena_state.deinit();
    const arena = arena_state.allocator();
    for ([_][]const u8{ "src/platform/platform.zig", "./src/platform/deep/cpu.zig" }) |path| {
        try harness.expect_messages(try findings_of(arena, path, syscall_fixture), &.{
            "reference to std.c.sysctlbyname: " ++ platform_reason,
            "reference to std.fs.cwd: " ++ platform_reason,
            "reference to std.c.open: " ++ platform_reason,
            "reference to std.debug.print: " ++ platform_reason,
            "reference to std.Thread.spawn: " ++ platform_reason,
        });
    }
    try testing.expect(!config.scope.applies("src/platform/platform.zig"));
    try testing.expect(platform_config.scope.applies("src/platform/platform.zig"));
    try testing.expect(!platform_config.scope.applies("src/codec/io_reader.zig"));
}
