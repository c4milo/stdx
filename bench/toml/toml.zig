//! `zig build bench-toml -Doracles`: how fast the `toml` module and nine other parsers read whole
//! documents (decision 105, design §8 step 70). The timing is bench/timing/timing.zig's: each number is
//! the median of `timing.run_count` runs with the spread, and every parser runs in each round, from one
//! place later than the round before (decision 20).
//!
//! Each parser reads the bytes of a document into its own tree of values, and frees what it allocated.
//! Each one checks that the bytes are UTF-8 where it can. Rust's parsers take a `str`, so Rust's own check
//! runs first, in the time. teptris reads TOML 1.0. No document here needs more.
//!
//! No document is stdx's own but the first. The others come from the benchmarks and the sources of
//! toml-spanner, go-toml and toml++.
//!
//! Usage: `bench_toml <name>=<file>...`. It prints a Markdown table to standard output.

const std = @import("std");
const platform = @import("platform");
const timing = @import("timing");
const toml = @import("toml");
const z_toml = @import("z_toml");

const document_len_max = 1 << 20;

/// What one parser does with a document: it returns whether it took it.
const Parse = *const fn (source: [*]const u8, len: usize) callconv(.c) bool;

/// A parser, by the title of its column.
const Parser = struct { []const u8, Parse };

const parsers = [_]Parser{
    .{ "stdx", parse_stdx },
    .{ "teptris", bench_teptris_parse },
    .{ "toml-spanner", bench_toml_spanner_parse },
    .{ "tomlc17", bench_tomlc17_parse },
    .{ "toml++", bench_tomlplusplus_parse },
    .{ "Rust toml", bench_rust_toml_parse },
    .{ "toml_edit", bench_toml_edit_parse },
    .{ "go-toml", bench_go_toml_parse },
    .{ "BurntSushi", bench_burntsushi_parse },
    .{ "z-toml", parse_z_toml },
};

extern fn bench_teptris_parse(source: [*]const u8, len: usize) callconv(.c) bool;
extern fn bench_tomlc17_parse(source: [*]const u8, len: usize) callconv(.c) bool;
extern fn bench_tomlplusplus_parse(source: [*]const u8, len: usize) callconv(.c) bool;
extern fn bench_toml_spanner_parse(source: [*]const u8, len: usize) callconv(.c) bool;
extern fn bench_rust_toml_parse(source: [*]const u8, len: usize) callconv(.c) bool;
extern fn bench_toml_edit_parse(source: [*]const u8, len: usize) callconv(.c) bool;
extern fn bench_go_toml_parse(source: [*]const u8, len: usize) callconv(.c) bool;
extern fn bench_burntsushi_parse(source: [*]const u8, len: usize) callconv(.c) bool;

var storage: toml.Storage(document_len_max) = undefined;
var features: platform.CpuFeatures = .{};

fn parse_stdx(source: [*]const u8, len: usize) callconv(.c) bool {
    var parser: toml.Parser = .init(storage.memory(), .{ .features = features, .seed = 0 });
    const document = parser.parse(source[0..len]) catch return false;
    std.mem.doNotOptimizeAway(&document);
    return true;
}

/// z-toml's own advice: a view of the text, in an arena that the caller frees whole.
fn parse_z_toml(source: [*]const u8, len: usize) callconv(.c) bool {
    var arena: std.heap.ArenaAllocator = .init(std.heap.c_allocator);
    defer arena.deinit();
    const document = z_toml.parseSliceView(arena.allocator(), source[0..len], null) catch return false;
    std.mem.doNotOptimizeAway(document);
    return true;
}

const Call = struct {
    parse: Parse,
    source: []const u8,

    fn run_once(context: *const anyopaque) void {
        const self: *const Call = @ptrCast(@alignCast(context));
        std.mem.doNotOptimizeAway(self.parse(self.source.ptr, self.source.len));
    }
};

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const arguments = try init.minimal.args.toSlice(arena);
    features = platform.CpuFeatures.detect();
    var buffer: [4096]u8 = undefined;
    var stdout = std.Io.File.stdout().writerStreaming(init.io, &buffer);
    const output = &stdout.interface;
    try output.writeAll("## Parsing, MB/s\n\n| Document | Octets |");
    for (parsers) |parser| try output.print(" {s} |", .{parser[0]});
    try output.writeAll("\n| --- | --- |" ++ " --- |" ** parsers.len ++ "\n");
    for (arguments[1..]) |argument| {
        const name, const path = std.mem.cutScalar(u8, argument, '=') orelse return error.Usage;
        const source = try std.Io.Dir.cwd().readFileAlloc(init.io, path, arena, .limited(document_len_max));
        try time_document(init.io, output, name, source);
    }
    try output.flush();
}

fn time_document(io: std.Io, output: *std.Io.Writer, name: []const u8, source: []const u8) !void {
    var calls: [parsers.len]Call = undefined;
    var operations: [parsers.len]timing.Operation = undefined;
    for (&calls, &operations, parsers) |*call, *operation, parser| {
        call.* = .{ .parse = parser[1], .source = source };
        operation.* = .{ .context = call, .run_once = Call.run_once };
        if (!call.parse(source.ptr, source.len)) {
            std.debug.print("bench-toml: {s} refuses {s}\n", .{ parser[0], name });
            return error.DocumentRefused;
        }
    }
    var runs: [parsers.len][timing.run_count]f64 = undefined;
    timing.time_rotated(io, &operations, &runs, parsers.len);
    try output.print("| {s} | {d} |", .{ name, source.len });
    for (runs) |parser_runs| {
        const summary = timing.summarize(parser_runs);
        const rate = @as(f64, @floatFromInt(source.len)) * std.time.ns_per_s / summary.median / timing.octets_per_megabyte;
        try output.print(" {d:.0} ± {d:.1}% |", .{ rate, summary.spread * 100 });
    }
    try output.writeByte('\n');
}
