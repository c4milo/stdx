//! The data of bench-template's pages. Each library writes the same three pages from the same data:
//!
//! - `table`: 1000 rows, each with a number and four short texts. One text in five has three
//!   characters that need a reference.
//! - `text`: one text of 64 KiB, with such a character in every 200 bytes.
//! - `order`: a page as a shop shows it, mostly text that never changes, with 5 items and 2 sections.
const std = @import("std");

pub const Person = struct { id: u32, name: []const u8, slug: []const u8, note: []const u8 };
pub const Table = struct { title: []const u8, rows: []const Person };
pub const Text = struct { text: []const u8 };
pub const Customer = struct { name: []const u8 };
pub const Item = struct { name: []const u8, count: u32, price: []const u8 };
pub const Order = struct { number: u32, customer: Customer, is_late: bool, note: ?[]const u8, items: []const Item };

pub const Page = enum(u32) { table, text, order };

pub const Data = struct { table: Table, text: Text, order: Order };

const rows_len = 1000;
const text_len = 64 * 1024;
/// The distance between two characters of the text that need a reference.
const special_distance = 200;

const items = [_]Item{
    .{ .name = "Coffee beans, 1 kg", .count = 2, .price = "31.00" },
    .{ .name = "Salt & pepper mill", .count = 1, .price = "24.50" },
    .{ .name = "Tea towel", .count = 6, .price = "18.00" },
    .{ .name = "Glass jar", .count = 12, .price = "40.80" },
    .{ .name = "Wooden spoon", .count = 1, .price = "3.20" },
};

pub fn init(arena: std.mem.Allocator) !Data {
    return .{
        .table = .{ .title = "People", .rows = try people(arena) },
        .text = .{ .text = try article(arena) },
        .order = .{ .number = 48_213, .customer = .{ .name = "Grace Hopper" }, .is_late = true, .note = "Leave it at the neighbor's door.", .items = &items },
    };
}

fn people(arena: std.mem.Allocator) ![]const Person {
    const names = [_][]const u8{ "Ada", "Grace Hopper" };
    const notes = [_][]const u8{ "Tom & Jerry <tom@example.org>", "short", "a note", "a longer note about this person", "" };
    const rows = try arena.alloc(Person, rows_len);
    for (rows, 0..) |*row, index| {
        row.* = .{ .id = @intCast(index * index), .name = names[index % names.len], .slug = "a-slug-of-some-length", .note = notes[index % notes.len] };
    }
    return rows;
}

fn article(arena: std.mem.Allocator) ![]const u8 {
    const text = try arena.alloc(u8, text_len);
    for (text, 0..) |*byte, index| byte.* = if (index % special_distance == special_distance - 1) '\'' else "a word of text "[index % "a word of text ".len];
    return text;
}
