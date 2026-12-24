//! bench-template's baseline zmpl, the template language of the web framework Jetzig. zmpl reads a tree
//! of its own values, which a server builds for each request and drops after it. So each page here
//! builds its tree, as MiniJinja and Handlebars build theirs from the data.
const std = @import("std");
const template_data = @import("template_data");
const zmpl = @import("zmpl");
const Page = template_data.Page;

pub const Pages = struct {
    /// The memory of one page, which the next page uses again.
    arena: std.heap.ArenaAllocator,
    io: std.Io,

    pub fn init(io: std.Io) Pages {
        return .{ .arena = .init(std.heap.page_allocator), .io = io };
    }

    /// Writes `page` and returns it. It lives until the next call.
    pub fn write(pages: *Pages, page: Page, data: *const template_data.Data) ![]const u8 {
        _ = pages.arena.reset(.retain_capacity);
        var tree: zmpl.Data = .init(pages.io, pages.arena.allocator());
        const root = try tree.object();
        switch (page) {
            .table => try put_table(&tree, root, &data.table),
            .text => try root.put("text", data.text.text),
            .order => try put_order(&tree, root, &data.order),
        }
        return zmpl.find(@tagName(page)).?.render(pages.io, &tree, null, null, &.{}, .{});
    }
};

fn put_table(tree: *zmpl.Data, root: *zmpl.Data.Value, table: *const template_data.Table) !void {
    try root.put("title", table.title);
    const rows = try tree.array();
    for (table.rows) |*row| {
        const values = try tree.object();
        try values.put("id", row.id);
        try values.put("name", row.name);
        try values.put("slug", row.slug);
        try values.put("note", row.note);
        try rows.append(values);
    }
    try root.put("rows", rows);
}

fn put_order(tree: *zmpl.Data, root: *zmpl.Data.Value, order: *const template_data.Order) !void {
    try root.put("number", order.number);
    try root.put("is_late", order.is_late);
    try root.put("note", order.note);
    const customer = try tree.object();
    try customer.put("name", order.customer.name);
    try root.put("customer", customer);
    const items = try tree.array();
    for (order.items) |*item| {
        const values = try tree.object();
        try values.put("name", item.name);
        try values.put("count", item.count);
        try values.put("price", item.price);
        try items.append(values);
    }
    try root.put("items", items);
}
