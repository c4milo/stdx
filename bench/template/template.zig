//! `zig build bench-template -Doracles`: what a page of the `template` module takes to write (decision
//! 102, design §8 step 67). Its rows are two pages:
//!
//! - `table`: 1000 rows, each with a number and four short texts. One text in five has three
//!   characters that need a reference.
//! - `text`: one text of 64 KiB, with such a character in every 200 bytes.
//!
//! Each row has three candidates: `stdx.template`, the same page by `std.Io.Writer.print` with an
//! escape that reads a byte at a time, and one copy of the finished page, which no writer can beat.
const std = @import("std");
const assert = std.debug.assert;
const template = @import("template");
const timing = @import("timing");
const Writer = std.Io.Writer;

const Person = struct { id: u32, name: []const u8, slug: []const u8, note: []const u8 };
const People = struct { title: []const u8, rows: []const Person };
const Article = struct { text: []const u8 };

const TablePage = template.Page(@embedFile("table.html"), &.{});
const TextPage = template.Page("<article>{{text}}</article>\n", &.{});

const rows_len = 1000;
const text_len = 64 * 1024;
/// The distance between two characters of the text that need a reference.
const special_distance = 200;
const page_len_max = 256 * 1024;

const Candidate = enum { template, print, copy };
const candidates = std.enums.values(Candidate);
const PageName = enum { table, text };

/// The data of the pages, the finished page, and the room that each candidate writes to.
const Bench = struct {
    people: People,
    article: Article,
    finished: []const u8,
    room: []u8,

    fn run(comptime page: PageName, comptime candidate: Candidate) fn (*const anyopaque) void {
        return struct {
            fn run_once(context: *const anyopaque) void {
                const bench: *const Bench = @ptrCast(@alignCast(context));
                var writer: Writer = .fixed(bench.room);
                bench.write(page, candidate, &writer) catch unreachable;
                assert(writer.end == bench.finished.len);
                std.mem.doNotOptimizeAway(bench.room.ptr);
            }
        }.run_once;
    }

    fn write(bench: *const Bench, comptime page: PageName, comptime candidate: Candidate, writer: *Writer) Writer.Error!void {
        switch (candidate) {
            .template => switch (page) {
                .table => try TablePage.write(writer, &bench.people),
                .text => try TextPage.write(writer, &bench.article),
            },
            .print => switch (page) {
                .table => try print_table(writer, &bench.people),
                .text => try writer.print("<article>{f}</article>\n", .{Escaped{ .text = bench.article.text }}),
            },
            .copy => try writer.writeAll(bench.finished),
        }
    }
};

/// A text whose special characters become references, a byte at a time.
const Escaped = struct {
    text: []const u8,

    pub fn format(escaped: Escaped, writer: *Writer) Writer.Error!void {
        for (escaped.text) |byte| {
            switch (byte) {
                '&' => try writer.writeAll("&amp;"),
                '<' => try writer.writeAll("&lt;"),
                '>' => try writer.writeAll("&gt;"),
                '"' => try writer.writeAll("&quot;"),
                '\'' => try writer.writeAll("&#39;"),
                else => try writer.writeByte(byte),
            }
        }
    }
};

fn print_table(writer: *Writer, people: *const People) Writer.Error!void {
    const title: Escaped = .{ .text = people.title };
    try writer.print("<!doctype html>\n<html><head><title>{f}</title></head><body><h1>{f}</h1>\n<table>\n", .{ title, title });
    for (people.rows) |*person| {
        const slug: Escaped = .{ .text = person.slug };
        try writer.print("<tr><td>{d}</td><td>{f}</td><td><a href=\"/people/{f}\">{f}</a></td><td>{f}</td></tr>\n", .{
            person.id, Escaped{ .text = person.name }, slug, slug, Escaped{ .text = person.note },
        });
    }
    try writer.writeAll("</table></body></html>\n");
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    var bench: Bench = .{
        .people = .{ .title = "People", .rows = try people_rows(arena) },
        .article = .{ .text = try article_text(arena) },
        .finished = "",
        .room = try arena.alloc(u8, page_len_max),
    };
    var buffer: [4096]u8 = undefined;
    var output = std.Io.File.stdout().writer(init.io, &buffer);
    try output.interface.writeAll("## Pages\n\n| Page | Bytes | `stdx.template` | `print` | One copy of the page |\n| --- | --- | --- | --- | --- |\n");
    inline for (comptime std.enums.values(PageName)) |page| try time_page(init.io, arena, &bench, page, &output.interface);
    try output.interface.flush();
}

fn time_page(io: std.Io, arena: std.mem.Allocator, bench: *Bench, comptime page: PageName, output: *Writer) !void {
    const storage = try arena.alloc(u8, page_len_max);
    var writer: Writer = .fixed(storage);
    try bench.write(page, .print, &writer);
    bench.finished = writer.buffered();
    var check: Writer = .fixed(bench.room);
    try bench.write(page, .template, &check);
    if (!std.mem.eql(u8, bench.finished, check.buffered())) return error.PagesDiffer;

    var operations: [candidates.len]timing.Operation = undefined;
    inline for (&operations, comptime candidates) |*operation, candidate| operation.* = .{ .context = bench, .run_once = Bench.run(page, candidate) };
    var runs: [candidates.len][timing.run_count]f64 = undefined;
    timing.time_interleaved(io, &operations, &runs);
    try output.print("| {t} | {d} |", .{ page, bench.finished.len });
    for (runs) |candidate_runs| {
        const summary = timing.summarize(candidate_runs);
        try output.print(" {d:.1} µs, {d:.2} GB/s ({d:.0}%) |", .{
            summary.median / std.time.ns_per_us, timing.gigabytes_per_second(bench.finished.len, summary.median), summary.spread * 100,
        });
    }
    try output.writeByte('\n');
}

fn people_rows(arena: std.mem.Allocator) ![]const Person {
    const names = [_][]const u8{ "Ada", "Grace Hopper" };
    const notes = [_][]const u8{ "Tom & Jerry <tom@example.org>", "short", "a note", "a longer note about this person", "" };
    const rows = try arena.alloc(Person, rows_len);
    for (rows, 0..) |*row, index| {
        row.* = .{ .id = @intCast(index * index), .name = names[index % names.len], .slug = "a-slug-of-some-length", .note = notes[index % notes.len] };
    }
    return rows;
}

fn article_text(arena: std.mem.Allocator) ![]const u8 {
    const text = try arena.alloc(u8, text_len);
    for (text, 0..) |*byte, index| byte.* = if (index % special_distance == special_distance - 1) '\'' else "a word of text "[index % "a word of text ".len];
    return text;
}
