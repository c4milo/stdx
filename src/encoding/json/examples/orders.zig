//! The example of a document in `src/encoding/json/README.md`: a program that reads the orders of a shop.
//! `zig build readme-check` builds this file over the module `stdx`, as a dependent's program builds, and
//! runs its test. No module imports it. The README's block is an excerpt of this file
//! (`tools/readme_examples.zig`, decision 88 as amended).
const std = @import("std");
const stdx = @import("stdx");
const testing = std.testing;

/// The city of the first order in `json` with the state `state`, or null. `memory` holds the document.
fn city_of_order(features: stdx.platform.CpuFeatures, json: []const u8, state: []const u8, memory: stdx.encoding.json.DocumentMemory) !?[]const u8 {
    const document = try stdx.encoding.json.parse_document(json, memory, features);
    if (document.root() != .object) return null;
    const orders = document.root().object.get("orders") orelse return null;
    if (orders != .array) return null;
    var elements = orders.array.elements();
    while (elements.next()) |order| {
        if (order != .object) continue;
        const found = order.object.get("state") orelse continue;
        if (found != .string or !std.mem.eql(u8, found.string, state)) continue;
        const city = order.object.find(&.{ "customer", "address", "city" }) orelse return null;
        return if (city == .string) city.string else null;
    }
    return null;
}

const orders_text =
    \\{"orders":[
    \\  {"state":"paid","customer":{"address":{"city":"Quito"}}},
    \\  {"state":"sent","customer":{"address":{"city":"Bogot\u00e1"}}}
    \\]}
;

test "the city of an order comes from the first order with the state" {
    var storage: stdx.encoding.json.DocumentStorage(orders_text.len) = undefined;
    const features: stdx.platform.CpuFeatures = .detect();
    try testing.expectEqualStrings("Bogot\u{e1}", (try city_of_order(features, orders_text, "sent", storage.memory())).?);
    try testing.expectEqualStrings("Quito", (try city_of_order(features, orders_text, "paid", storage.memory())).?);
    try testing.expectEqual(null, try city_of_order(features, orders_text, "lost", storage.memory()));
    try testing.expectError(error.Truncated, city_of_order(features, orders_text[0 .. orders_text.len - 1], "sent", storage.memory()));
}
