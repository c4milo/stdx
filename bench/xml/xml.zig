//! `zig build bench-xml -Doracles`: how fast the `xml` module and six other parsers read whole documents
//! (decision 109, design §8 step 81). It then times how fast the module and two other libraries write them
//! (xml_writer.zig). The timing is bench/timing/timing.zig's: each number is the median of `timing.run_count` runs with
//! the spread. Every parser or writer runs in each round, from one place later than the round before (decision 20).
//!
//! stdx, expat and quick-xml give events. pugixml, libxml2 and roxmltree build a tree, and simdxml builds an index.
//! Each one frees it inside the time. docs/benchmarks.md says how much work each parser does.
//!
//! Usage: `bench_xml <name>=<file>...`. It prints Markdown tables to standard output.

const std = @import("std");
const builtin = @import("builtin");
const documents = @import("xml_documents.zig");
const platform = @import("platform");
const timing = @import("timing");
const xml_writer = @import("xml_writer.zig");
const xml = @import("xml");

const document_len_max = 1 << 22;

/// The bytes of a piece, as a server reads them from a socket.
const piece_len = 16 * 1024;

/// What one parser does with a document: it returns whether it took it.
const Parse = *const fn (source: [*]const u8, len: usize) callconv(.c) bool;

/// A parser, by the title of its column.
const Parser = struct { []const u8, Parse };

const parsers = [_]Parser{
    .{ "stdx", parse_stdx },
    .{ "stdx, in pieces", parse_stdx_pieces },
    .{ "pugixml", bench_pugixml_parse },
    .{ "simdxml", bench_simdxml_parse },
    .{ "quick-xml", bench_quick_xml_parse },
    .{ "expat", bench_expat_parse },
    .{ "libxml2", bench_libxml2_parse },
    .{ "roxmltree", bench_roxmltree_parse },
};

extern fn bench_pugixml_parse(source: [*]const u8, len: usize) callconv(.c) bool;
extern fn bench_simdxml_parse(source: [*]const u8, len: usize) callconv(.c) bool;
extern fn bench_quick_xml_parse(source: [*]const u8, len: usize) callconv(.c) bool;
extern fn bench_expat_parse(source: [*]const u8, len: usize) callconv(.c) bool;
extern fn bench_libxml2_parse(source: [*]const u8, len: usize) callconv(.c) bool;
extern fn bench_roxmltree_parse(source: [*]const u8, len: usize) callconv(.c) bool;

var storage: xml.Storage(.{}) = undefined;
var features: platform.CpuFeatures = .{};

/// Reads the length of each name, value and text, so that the compiler keeps the work.
inline fn read(event: xml.Event) usize {
    switch (event) {
        .start_element => |tag| {
            var sum = tag.name.qualified.len + tag.name.namespace.len;
            for (tag.attributes) |attribute| sum +%= attribute.name.qualified.len + attribute.name.namespace.len + attribute.value.len;
            return sum;
        },
        .end_element => |name| return name.qualified.len + name.namespace.len,
        .text, .comment => |text| return text.len,
        else => return 1,
    }
}

fn parse_stdx(source: [*]const u8, len: usize) callconv(.c) bool {
    var parser: xml.Parser = .init(storage.memory(), .{ .features = features });
    parser.set_input(source[0..len]);
    var sum: usize = 0;
    while (parser.next() catch return false) |event| sum +%= read(event);
    std.mem.doNotOptimizeAway(sum);
    return true;
}

fn parse_stdx_pieces(source: [*]const u8, len: usize) callconv(.c) bool {
    var parser: xml.Parser = .init(storage.memory(), .{ .features = features });
    var left = source[0..len];
    var sum: usize = 0;
    while (parser.next() catch return false) |event| {
        sum +%= read(event);
        if (event != .needs_input) continue;
        if (left.len == 0) parser.end_input() else left = left[parser.feed(left[0..@min(piece_len, left.len)])..];
    }
    std.mem.doNotOptimizeAway(sum);
    return true;
}

const Source = struct { name: []const u8, text: []const u8 };

const Call = struct {
    parse: Parse,
    source: []const u8,

    fn run_once(context: *const anyopaque) void {
        const self: *const Call = @ptrCast(@alignCast(context));
        clear_wide_registers();
        std.mem.doNotOptimizeAway(self.parse(self.source.ptr, self.source.len));
    }
};

/// Clears the upper halves of the vector registers. A library that leaves bits there slows each vector instruction of
/// the parser after it.
fn clear_wide_registers() void {
    if (builtin.cpu.arch == .x86_64 and features.avx2) asm volatile ("vzeroupper");
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const arguments = try init.minimal.args.toSlice(arena);
    features = platform.CpuFeatures.detect();
    var buffer: [4096]u8 = undefined;
    var stdout = std.Io.File.stdout().writerStreaming(init.io, &buffer);
    const output = &stdout.interface;
    try output.writeAll("## Parsing, MB/s\n\n| Document | Bytes |");
    for (parsers) |parser| try output.print(" {s} |", .{parser[0]});
    try output.writeAll("\n| --- | --- |" ++ " --- |" ** parsers.len ++ "\n");
    var sources: std.ArrayList(Source) = .empty;
    for (documents.documents) |document| {
        try sources.append(arena, .{ .name = document.name, .text = try documents.generate(arena, document) });
    }
    for (arguments[1..]) |argument| {
        const name, const path = std.mem.cutScalar(u8, argument, '=') orelse return error.Usage;
        const text = try std.Io.Dir.cwd().readFileAlloc(init.io, path, arena, .limited(document_len_max));
        try sources.append(arena, .{ .name = name, .text = text });
    }
    for (sources.items) |source| try time_document(init.io, output, source.name, source.text);
    try xml_writer.write_heading(output, features);
    for (sources.items) |source| try xml_writer.time_document(init.io, arena, output, source.name, source.text);
    try output.flush();
}

/// Times each parser. One that refuses the document has `refused` in its column.
fn time_document(io: std.Io, output: *std.Io.Writer, name: []const u8, source: []const u8) !void {
    var calls: [parsers.len]Call = undefined;
    var operations: [parsers.len]timing.Operation = undefined;
    var is_taken: [parsers.len]bool = undefined;
    for (&calls, &operations, &is_taken, parsers) |*call, *operation, *taken, parser| {
        call.* = .{ .parse = parser[1], .source = source };
        operation.* = .{ .context = call, .run_once = Call.run_once };
        taken.* = call.parse(source.ptr, source.len);
    }
    if (!is_taken[0] or !is_taken[1]) return error.DocumentRefused;
    var runs: [parsers.len][timing.run_count]f64 = undefined;
    timing.time_rotated(io, &operations, &runs, parsers.len);
    try output.print("| {s} | {d} |", .{ name, source.len });
    for (runs, is_taken) |parser_runs, taken| {
        const summary = timing.summarize(parser_runs);
        const rate = timing.megabytes_per_second(source.len, summary.median);
        if (taken) try output.print(" {d:.0} ± {d:.1}% |", .{ rate, summary.spread * 100 }) else try output.writeAll(" refused |");
    }
    try output.writeByte('\n');
}
