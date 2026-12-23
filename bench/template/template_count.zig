//! The program that `zig build instructions` counts for the `template` module
//! (tools/instructions_template.zig): it writes one page of bench-template a given number of times, so
//! that pepegrillo's `instructions` tool can count what one page takes under cachegrind (decision 102).
//!
//!     template_count <page> <rounds>
//!
//! The pages and their data are those that `zig build bench-template` times (`template_data.zig`). A
//! count is the same on a busy runner as on a quiet one, so it can hold a commit where a time cannot
//! (docs/performance.md).
const std = @import("std");
const template = @import("template");
const template_data = @import("template_data.zig");
const Page = template_data.Page;

/// The space for the longest page.
const output_len = 1 << 18;

var output: [output_len]u8 = undefined;

fn run(comptime page: Page, data: *const template_data.Data, rounds: usize) !void {
    const Compiled = template.Page(@embedFile("pages/" ++ @tagName(page) ++ ".html"), &.{});
    var writer: std.Io.Writer = .fixed(&output);
    for (0..rounds) |_| {
        writer.end = 0;
        std.mem.doNotOptimizeAway(data);
        try Compiled.write(&writer, &@field(data, @tagName(page)));
        std.mem.doNotOptimizeAway(writer.buffered());
    }
}

fn usage() noreturn {
    std.debug.print("usage: template_count <page> <rounds>\n", .{});
    std.process.exit(2);
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const arguments = try init.minimal.args.toSlice(arena);
    const arguments_len = 3;
    if (arguments.len != arguments_len) usage();
    const page = std.meta.stringToEnum(Page, arguments[1]) orelse usage();
    const rounds = std.fmt.parseInt(usize, arguments[2], 10) catch usage();
    const data = try template_data.init(arena);
    switch (page) {
        inline else => |known| try run(known, &data, rounds),
    }
}
