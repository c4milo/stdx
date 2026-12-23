//! The libraries that bench-template times, each behind one call that writes a page a number of times.
//! Each writes into memory that it keeps from page to page, as a server that reuses its buffers does.
//!
//! - `stdx`, askama, zt, zmpl, templ and quicktemplate turn a page into code when the program is built.
//! - MiniJinja, Handlebars, ztl and Go's html/template read the page when the program starts, and
//!   then follow it for each page that they write. That start is not timed.
//! - MiniJinja, Handlebars and zmpl read values of their own types, so each page that they write
//!   first turns the data into those.
//! - `print` is the page by `std.Io.Writer.print`, with an escape that reads a byte at a time.
//! - `copy` is one copy of the finished page, which no library can beat.
const std = @import("std");
const assert = std.debug.assert;
const template = @import("template");
const template_data = @import("template_data");
const template_zmpl = @import("template_zmpl.zig");
const zt_pages = @import("zt_pages");
const ztl = @import("ztl");
const Data = template_data.Data;
const Page = template_data.Page;
const Writer = std.Io.Writer;

pub const Library = enum {
    stdx,
    zt,
    zmpl,
    ztl,
    askama,
    minijinja,
    handlebars,
    html_template,
    templ,
    quicktemplate,
    print,
    copy,

    /// The name of the column of the report.
    pub fn title(library: Library) []const u8 {
        return switch (library) {
            .minijinja => "MiniJinja",
            .handlebars => "Handlebars",
            .html_template => "Go html/template",
            .print => "std print",
            .copy => "one copy",
            else => @tagName(library),
        };
    }
};

const TablePage = template.Page(@embedFile("pages/table.html"), &.{});
const TextPage = template.Page(@embedFile("pages/text.html"), &.{});
const OrderPage = template.Page(@embedFile("pages/order.html"), &.{});

/// The configuration of ztl: each value is escaped, as the other libraries do.
const ZtlApp = struct {
    pub const ZtlConfig = struct {
        pub const escape_by_default: bool = true;
    };
};

const RustState = opaque {};

extern fn rust_template_new() callconv(.c) *RustState;
extern fn rust_template_add_person(state: *RustState, id: u32, name: [*]const u8, name_len: usize, slug: [*]const u8, slug_len: usize, note: [*]const u8, note_len: usize) callconv(.c) void;
extern fn rust_template_set_text(state: *RustState, title: [*]const u8, title_len: usize, text: [*]const u8, text_len: usize) callconv(.c) void;
extern fn rust_template_set_order(state: *RustState, number: u32, name: [*]const u8, name_len: usize, is_late: bool, note: [*]const u8, note_len: usize) callconv(.c) void;
extern fn rust_template_add_item(state: *RustState, name: [*]const u8, name_len: usize, count: u32, price: [*]const u8, price_len: usize) callconv(.c) void;
extern fn rust_template_write(state: *RustState, library: u32, page: usize, times: u32) callconv(.c) usize;
extern fn rust_template_copy(state: *const RustState, output: [*]u8, output_len: usize) callconv(.c) void;

extern fn go_template_add_person(id: c_uint, name: [*]const u8, name_len: c_int, slug: [*]const u8, slug_len: c_int, note: [*]const u8, note_len: c_int) callconv(.c) void;
extern fn go_template_set_text(title: [*]const u8, title_len: c_int, text: [*]const u8, text_len: c_int) callconv(.c) void;
extern fn go_template_set_order(number: c_uint, name: [*]const u8, name_len: c_int, is_late: c_int, note: [*]const u8, note_len: c_int) callconv(.c) void;
extern fn go_template_add_item(name: [*]const u8, name_len: c_int, count: c_uint, price: [*]const u8, price_len: c_int) callconv(.c) void;
extern fn go_template_write(library: c_int, page: c_int, times: c_int) callconv(.c) c_longlong;
extern fn go_template_copy(output: [*]u8, output_len: usize) callconv(.c) void;

pub const Libraries = struct {
    data: Data,
    /// The page of each `Page` by stdx, which `copy` copies.
    finished: std.EnumArray(Page, []const u8),
    /// The memory that the libraries in Zig write to.
    output: []u8,
    rust: *RustState,
    ztl_pages: std.EnumArray(Page, ztl.Template(ZtlApp)),
    /// The memory of ztl for one page, which the next page uses again.
    ztl_arena: std.heap.ArenaAllocator,
    zmpl_pages: template_zmpl.Pages,
    /// The page that zmpl wrote last.
    zmpl_page: []const u8,

    pub fn init(libraries: *Libraries, io: std.Io, arena: std.mem.Allocator, output_len: usize) !void {
        libraries.data = try template_data.init(arena);
        libraries.output = try arena.alloc(u8, output_len);
        libraries.ztl_arena = .init(std.heap.page_allocator);
        libraries.zmpl_pages = .init(io);
        libraries.rust = rust_template_new();
        libraries.give_rust();
        libraries.give_go();
        inline for (comptime std.enums.values(Page)) |page| {
            const compiled = libraries.ztl_pages.getPtr(page);
            compiled.* = .init(arena, .{});
            try compiled.compile(@embedFile("pages/" ++ @tagName(page) ++ ".ztl"), .{});
            libraries.finished.set(page, "");
            const len = try libraries.write(.stdx, page, 1);
            libraries.finished.set(page, try arena.dupe(u8, libraries.output[0..len]));
        }
    }

    fn give_rust(libraries: *Libraries) void {
        const data = &libraries.data;
        const rust = libraries.rust;
        for (data.table.rows) |*row| rust_template_add_person(rust, row.id, row.name.ptr, row.name.len, row.slug.ptr, row.slug.len, row.note.ptr, row.note.len);
        rust_template_set_text(rust, data.table.title.ptr, data.table.title.len, data.text.text.ptr, data.text.text.len);
        const note = data.order.note.?;
        rust_template_set_order(rust, data.order.number, data.order.customer.name.ptr, data.order.customer.name.len, data.order.is_late, note.ptr, note.len);
        for (data.order.items) |*item| rust_template_add_item(rust, item.name.ptr, item.name.len, item.count, item.price.ptr, item.price.len);
    }

    fn give_go(libraries: *Libraries) void {
        const data = &libraries.data;
        for (data.table.rows) |*row| go_template_add_person(row.id, row.name.ptr, @intCast(row.name.len), row.slug.ptr, @intCast(row.slug.len), row.note.ptr, @intCast(row.note.len));
        go_template_set_text(data.table.title.ptr, @intCast(data.table.title.len), data.text.text.ptr, @intCast(data.text.text.len));
        const note = data.order.note.?;
        go_template_set_order(data.order.number, data.order.customer.name.ptr, @intCast(data.order.customer.name.len), @intFromBool(data.order.is_late), note.ptr, @intCast(note.len));
        for (data.order.items) |*item| go_template_add_item(item.name.ptr, @intCast(item.name.len), item.count, item.price.ptr, @intCast(item.price.len));
    }

    /// Writes `page` `times` times, each over the one before, and returns its length.
    pub fn write(libraries: *Libraries, comptime library: Library, comptime page: Page, times: u32) !usize {
        switch (library) {
            .askama, .minijinja, .handlebars => return rust_template_write(libraries.rust, @intFromEnum(library) - @intFromEnum(Library.askama), @intFromEnum(page), times),
            .html_template, .templ, .quicktemplate => {
                const len = go_template_write(@intFromEnum(library) - @intFromEnum(Library.html_template), @intFromEnum(page), @intCast(times));
                return if (len < 0) error.GoRefused else @intCast(len);
            },
            .zmpl => {
                for (0..times) |_| {
                    std.mem.doNotOptimizeAway(&libraries.data);
                    libraries.zmpl_page = try libraries.zmpl_pages.write(page, &libraries.data);
                    std.mem.doNotOptimizeAway(libraries.zmpl_page.ptr);
                }
                return libraries.zmpl_page.len;
            },
            else => {},
        }
        var writer: Writer = .fixed(libraries.output);
        for (0..times) |_| {
            writer.end = 0;
            std.mem.doNotOptimizeAway(&libraries.data);
            try libraries.write_zig(library, page, &writer);
            std.mem.doNotOptimizeAway(libraries.output.ptr);
        }
        return writer.end;
    }

    /// The page that the last `write` of `library` wrote.
    pub fn written(libraries: *Libraries, library: Library, len: usize) []const u8 {
        const page = libraries.output[0..len];
        switch (library) {
            .askama, .minijinja, .handlebars => rust_template_copy(libraries.rust, page.ptr, page.len),
            .html_template, .templ, .quicktemplate => go_template_copy(page.ptr, page.len),
            .zmpl => return libraries.zmpl_page,
            else => {},
        }
        return page;
    }

    fn write_zig(libraries: *Libraries, comptime library: Library, comptime page: Page, writer: *Writer) !void {
        const data = &@field(libraries.data, @tagName(page));
        switch (library) {
            .stdx => switch (page) {
                .table => try TablePage.write(writer, data),
                .text => try TextPage.write(writer, data),
                .order => try OrderPage.write(writer, data),
            },
            .zt => switch (page) {
                .table => try zt_pages.Table.render(.{data}, writer),
                .text => try zt_pages.Text.render(.{data}, writer),
                .order => try zt_pages.Order.render(.{data}, writer),
            },
            .ztl => {
                _ = libraries.ztl_arena.reset(.retain_capacity);
                try libraries.ztl_pages.getPtr(page).render(writer, data.*, .{ .allocator = libraries.ztl_arena.allocator() });
            },
            .print => switch (page) {
                .table => try print_table(writer, data),
                .text => try writer.print("<article>{f}</article>", .{escaped(data.text)}),
                .order => try print_order(writer, data),
            },
            .copy => try writer.writeAll(libraries.finished.get(page)),
            else => comptime unreachable,
        }
    }
};

/// A text whose special characters become references, a byte at a time.
const Escaped = struct {
    text: []const u8,

    pub fn format(self: Escaped, writer: *Writer) Writer.Error!void {
        for (self.text) |byte| {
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

fn escaped(text: []const u8) Escaped {
    return .{ .text = text };
}

fn print_table(writer: *Writer, table: *const template_data.Table) Writer.Error!void {
    const title = escaped(table.title);
    try writer.print("<!DOCTYPE html><html><head><title>{f}</title></head><body><h1>{f}</h1><table>", .{ title, title });
    for (table.rows) |*row| {
        const slug = escaped(row.slug);
        try writer.print("<tr><td>{d}</td><td>{f}</td><td><a href=\"/people/{f}\">{f}</a></td><td>{f}</td></tr>", .{ row.id, escaped(row.name), slug, slug, escaped(row.note) });
    }
    try writer.writeAll("</table></body></html>");
}

/// The fixed texts of the page `order`: what lies between its tags, in order.
const order_texts = texts: {
    const source = @embedFile("pages/order.html");
    var texts: []const []const u8 = &.{};
    var rest: []const u8 = source;
    @setEvalBranchQuota(source.len * 10);
    while (std.mem.indexOf(u8, rest, "{{")) |start| {
        texts = texts ++ .{rest[0..start]};
        rest = rest[start + std.mem.indexOf(u8, rest[start..], "}}").? + 2 ..];
    }
    break :texts texts ++ .{rest};
};

fn print_order(writer: *Writer, order: *const template_data.Order) Writer.Error!void {
    const texts = order_texts;
    try writer.print("{s}{d}{s}{d}{s}{f}{s}", .{ texts[0], order.number, texts[1], order.number, texts[2], escaped(order.customer.name), texts[3] });
    if (order.is_late) try writer.writeAll(texts[4]);
    try writer.writeAll(texts[5]);
    if (order.note) |note| try writer.print("{s}{f}{s}", .{ texts[6], escaped(note), texts[7] });
    try writer.writeAll(texts[8]);
    for (order.items) |*item| try writer.print("{s}{f}{s}{d}{s}{f}{s}", .{ texts[9], escaped(item.name), texts[10], item.count, texts[11], escaped(item.price), texts[12] });
    try writer.writeAll(texts[13]);
}

comptime {
    assert(order_texts.len == 14);
}
