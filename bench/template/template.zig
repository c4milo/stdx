//! `zig build bench-template -Doracles`: what a page takes to write, by the `template` module and by
//! the most used template libraries of Zig, Rust and Go (decision 102, design §8 step 67).
//! `template_data.zig` says what the pages hold, and `template_libraries.zig` how each library writes
//! them.
//!
//! Before it times a page, the program requires each library to write the page that stdx writes. A
//! library may spell a reference another way, as `&#34;` for `&quot;`, or give one to a character that
//! needs none. zmpl also writes a line feed after each line of its page file, and no other library
//! does. No other byte may differ.
//!
//! Each number is the median of `timing.run_count` runs with the spread. Every library runs in each
//! round, from one place later than the round before (decision 20).
const std = @import("std");
const template_data = @import("template_data");
const template_libraries = @import("template_libraries.zig");
const timing = @import("timing");
const Libraries = template_libraries.Libraries;
const Library = template_libraries.Library;
const Page = template_data.Page;
const Writer = std.Io.Writer;

const libraries_all = std.enums.values(Library);

/// The most bytes of a page by any library.
const output_len = 1 << 20;

/// The pages that one timed call writes: a short page many times, so that the call from Zig into
/// Rust or Go is a small part of the time.
fn times_of(page: Page) u32 {
    return switch (page) {
        .table, .text => 1,
        .order => 64,
    };
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const libraries = try arena.create(Libraries);
    try libraries.init(init.io, arena, output_len);
    var buffer: [4096]u8 = undefined;
    var stdout = std.Io.File.stdout().writerStreaming(init.io, &buffer);
    const output = &stdout.interface;
    try output.writeAll("## One page, µs\n\n| Page | Bytes |");
    for (libraries_all) |library| try output.print(" {s} |", .{library.title()});
    try output.writeAll("\n| --- | --- |" ++ " --- |" ** libraries_all.len ++ "\n");
    inline for (comptime std.enums.values(Page)) |page| {
        try check_page(arena, libraries, page);
        try time_page(init.io, output, libraries, page);
    }
    try output.flush();
}

/// Refuses to time a library that writes another page.
fn check_page(arena: std.mem.Allocator, libraries: *Libraries, comptime page: Page) !void {
    const expected = libraries.finished.get(page);
    inline for (libraries_all) |library| {
        const len = try libraries.write(library, page, 1);
        const found = try with_references_of_stdx(arena, libraries.written(library, len));
        if (!std.mem.eql(u8, expected, found)) {
            const place = std.mem.indexOfDiff(u8, expected, found).?;
            std.debug.print("bench-template: {s} writes the page {t} otherwise at {d}:\n{s}\n{s}\n", .{ library.title(), page, place, near(expected, place), near(found, place) });
            return error.PagesDiffer;
        }
    }
}

fn near(page: []const u8, place: usize) []const u8 {
    const reach = 60;
    return page[place -| reach..@min(page.len, place + reach)];
}

/// How other libraries spell a reference, and what stdx writes in its place.
const spellings = [_][2][]const u8{
    .{ "&#34;", "&quot;" }, .{ "&#x27;", "&#39;" }, .{ "&#x2f;", "/" },
    .{ "&#x2F;", "/" },     .{ "&#x3D;", "=" },     .{ "&#60;", "&lt;" },
    .{ "&#62;", "&gt;" },   .{ "&#38;", "&amp;" },  .{ "&#039;", "&#39;" },
};

/// `page` with each reference as stdx spells it, and with no line feed. No page of stdx has one.
fn with_references_of_stdx(arena: std.mem.Allocator, page: []const u8) ![]const u8 {
    const spelled = try arena.alloc(u8, page.len * 2);
    var writer: Writer = .fixed(spelled);
    var rest = page;
    while (std.mem.indexOfAny(u8, rest, "&\n")) |start| {
        try writer.writeAll(rest[0..start]);
        rest = rest[start..];
        const other, const own = for (spellings) |spelling| {
            if (std.mem.startsWith(u8, rest, spelling[0])) break spelling;
        } else if (rest[0] == '\n') .{ "\n", "" } else .{ "&", "&" };
        try writer.writeAll(own);
        rest = rest[other.len..];
    }
    try writer.writeAll(rest);
    return writer.buffered();
}

fn Timed(comptime library: Library, comptime page: Page) type {
    return struct {
        fn run_once(context: *const anyopaque) void {
            const libraries: *Libraries = @ptrCast(@alignCast(@constCast(context)));
            std.mem.doNotOptimizeAway(libraries.write(library, page, times_of(page)) catch unreachable);
        }
    };
}

fn time_page(io: std.Io, output: *Writer, libraries: *Libraries, comptime page: Page) !void {
    var operations: [libraries_all.len]timing.Operation = undefined;
    inline for (&operations, libraries_all) |*operation, library| operation.* = .{ .context = libraries, .run_once = Timed(library, page).run_once };
    var runs: [libraries_all.len][timing.run_count]f64 = undefined;
    timing.time_rotated(io, &operations, &runs, libraries_all.len);
    try output.print("| {t} | {d} |", .{ page, libraries.finished.get(page).len });
    for (runs) |library_runs| {
        const summary = timing.summarize(library_runs);
        const page_ns = summary.median / @as(f64, @floatFromInt(times_of(page)));
        try output.print(" {d:.3} ± {d:.1}% |", .{ page_ns / std.time.ns_per_us, summary.spread * 100 });
    }
    try output.writeByte('\n');
}
