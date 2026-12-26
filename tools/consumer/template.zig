//! The example of `src/template/README.md`: a page of a shop, from `orders.html`.
const std = @import("std");
const stdx = @import("stdx");

const template = stdx.template;

const OrdersPage = template.Page(@embedFile("orders.html"), &.{
    .{ .name = "footer", .source = "<footer>A shop</footer>\n" },
});

const Order = struct { number: u32, title: []const u8, is_late: bool };
const Customer = struct { name: []const u8 };

/// Writes the page to the body of a response.
fn write_orders(body: *std.Io.Writer, customer: *const Customer, orders: []const Order) !void {
    try OrdersPage.write(body, &.{ .customer = customer, .orders = orders });
}

/// A price in cents. Its digits and its point need no escape.
const Price = struct {
    cents: u64,

    pub fn write_html(price: *const Price, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        try writer.print("{d}.{d:0>2}", .{ price.cents / 100, price.cents % 100 });
    }
};

const orders_text =
    \\<h1>Orders of Ada</h1>
    \\<p>7: Nuts &amp; bolts <strong>late</strong></p>
    \\<footer>A shop</footer>
    \\
;

pub fn main() !void {
    var space: [256]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&space);
    try write_orders(&writer, &.{ .name = "Ada" }, &.{.{ .number = 7, .title = "Nuts & bolts", .is_late = true }});
    if (!std.mem.eql(u8, writer.buffered(), orders_text)) return error.PageDiffers;
    writer = .fixed(&space);
    try template.Page("<b>{{price}}</b>", &.{}).write(&writer, &.{ .price = Price{ .cents = 1205 } });
    if (!std.mem.eql(u8, writer.buffered(), "<b>12.05</b>")) return error.PriceDiffers;
}
