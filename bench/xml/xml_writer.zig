//! The second table of `zig build bench-xml -Doracles`: how fast stdx and two other libraries write the documents that
//! the first one parses (decision 111). Each library gets the same list of tags, attributes and texts, and writes a
//! document into memory. The parser must read the same list back from each document before any is timed.

const std = @import("std");
const platform = @import("platform");
const timing = @import("timing");
const xml = @import("xml");

/// A tag, an attribute, a text or the end of an element, as the bindings in C and Rust read it. A zero byte follows each
/// name and each value, since libxml2 takes no lengths.
const Part = extern struct {
    kind: enum(c_int) { start_element, attribute, text, end_element },
    /// The name of a tag or an attribute. An end has the name of its element.
    name: [*]const u8,
    name_len: usize,
    /// The value of an attribute, or a text.
    value: [*]const u8,
    value_len: usize,

    fn init(kind: @FieldType(Part, "kind"), name: [:0]const u8, value: [:0]const u8) Part {
        return .{ .kind = kind, .name = name.ptr, .name_len = name.len, .value = value.ptr, .value_len = value.len };
    }

    fn eql(self: Part, other: Part) bool {
        return self.kind == other.kind and std.mem.eql(u8, self.name[0..self.name_len], other.name[0..other.name_len]) and
            std.mem.eql(u8, self.value[0..self.value_len], other.value[0..other.value_len]);
    }
};

/// Writes a document into `output`, and returns its length, or 0 when the library refused a part.
const Write = *const fn (parts: [*]const Part, count: usize, output: [*]u8, capacity: usize) callconv(.c) usize;

const Writer = struct { []const u8, Write };

const writers = [_]Writer{
    .{ "stdx", write_stdx },
    .{ "quick-xml", bench_quick_xml_write },
    .{ "libxml2", bench_libxml2_write },
};

extern fn bench_quick_xml_write(parts: [*]const Part, count: usize, output: [*]u8, capacity: usize) callconv(.c) usize;
extern fn bench_libxml2_write(parts: [*]const Part, count: usize, output: [*]u8, capacity: usize) callconv(.c) usize;

/// The bytes of the output for each byte of the source, more than any writer needs.
const growth = 2;

var storage: xml.EncoderStorage(.{}) = undefined;
var features: platform.CpuFeatures = .{};

fn write_stdx(parts: [*]const Part, count: usize, output: [*]u8, capacity: usize) callconv(.c) usize {
    var writer: xml.DocumentWriter = .init(output[0..capacity], storage.memory(), .{ .features = features });
    for (parts[0..count]) |*part| write_part(&writer, part) catch return 0;
    return writer.written().len;
}

inline fn write_part(writer: *xml.DocumentWriter, part: *const Part) !void {
    return switch (part.kind) {
        .start_element => writer.start_element(part.name[0..part.name_len]),
        .attribute => writer.attribute(part.name[0..part.name_len], part.value[0..part.value_len]),
        .text => writer.text(part.value[0..part.value_len]),
        .end_element => writer.end_element(),
    };
}

const Call = struct {
    write: Write,
    parts: []const Part,
    output: []u8,

    fn run_once(context: *const anyopaque) void {
        const self: *const Call = @ptrCast(@alignCast(context));
        std.mem.doNotOptimizeAway(self.write(self.parts.ptr, self.parts.len, self.output.ptr, self.output.len));
    }
};

pub fn write_heading(output: *std.Io.Writer, detected: platform.CpuFeatures) !void {
    features = detected;
    try output.writeAll("\n## Writing, MB/s\n\n| Document | Bytes |");
    for (writers) |writer| try output.print(" {s} |", .{writer[0]});
    try output.writeAll("\n| --- | --- |" ++ " --- |" ** writers.len ++ "\n");
}

/// Times each writer over the parts of `source`. The rate counts the bytes that stdx writes, so each writer of a row has
/// the same count.
pub fn time_document(io: std.Io, arena: std.mem.Allocator, output: *std.Io.Writer, name: []const u8, source: []const u8) !void {
    const parts = try read_parts(arena, source);
    var calls: [writers.len]Call = undefined;
    var operations: [writers.len]timing.Operation = undefined;
    var len: usize = 0;
    for (&calls, &operations, writers) |*call, *operation, writer| {
        call.* = .{ .write = writer[1], .parts = parts, .output = try arena.alloc(u8, source.len * growth) };
        operation.* = .{ .context = call, .run_once = Call.run_once };
        const document = call.output[0..call.write(parts.ptr, parts.len, call.output.ptr, call.output.len)];
        try expect_parts(parts, try read_parts(arena, document));
        if (len == 0) len = document.len;
    }
    var runs: [writers.len][timing.run_count]f64 = undefined;
    timing.time_rotated(io, &operations, &runs, writers.len);
    try output.print("| {s} | {d} |", .{ name, len });
    for (runs) |writer_runs| {
        const summary = timing.summarize(writer_runs);
        try output.print(" {d:.0} ± {d:.1}% |", .{ timing.megabytes_per_second(len, summary.median), summary.spread * 100 });
    }
    try output.writeByte('\n');
}

fn expect_parts(expected: []const Part, actual: []const Part) !void {
    if (expected.len != actual.len) return error.DocumentDiffers;
    for (expected, actual) |part, other| if (!part.eql(other)) return error.DocumentDiffers;
}

/// The parts of a document, without its comments, its processing instructions and its document type. A text that comes
/// in several events is one part.
fn read_parts(arena: std.mem.Allocator, source: []const u8) ![]const Part {
    const memory = try arena.create(xml.Storage(.{}));
    var parser: xml.Parser = .init(memory.memory(), .{ .features = features });
    parser.set_input(source);
    var parts: std.ArrayList(Part) = .empty;
    var text: std.ArrayList(u8) = .empty;
    while (try parser.next()) |event| {
        if (event == .text) {
            try text.appendSlice(arena, event.text);
            continue;
        }
        if (event != .start_element and event != .end_element) continue;
        if (text.items.len > 0) try parts.append(arena, .init(.text, "", try text.toOwnedSliceSentinel(arena, 0)));
        switch (event) {
            .start_element => |tag| {
                try parts.append(arena, .init(.start_element, try arena.dupeZ(u8, tag.name.qualified), ""));
                for (tag.attributes) |attribute| {
                    try parts.append(arena, .init(.attribute, try arena.dupeZ(u8, attribute.name.qualified), try arena.dupeZ(u8, attribute.value)));
                }
            },
            .end_element => |name| try parts.append(arena, .init(.end_element, try arena.dupeZ(u8, name.qualified), "")),
            else => unreachable,
        }
    }
    return parts.items;
}
