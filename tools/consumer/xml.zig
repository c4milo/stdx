//! The examples of src/encoding/xml/README.md. The program reads an XML document as events, into structs and in pieces.
//! It writes one from structs, one token after another, and into a stream.
//! `zig build readme-check` runs it.

const std = @import("std");
const stdx = @import("stdx");

const xml = stdx.encoding.xml;

const document =
    \\<?xml version="1.0" encoding="UTF-8"?>
    \\<orders xmlns="urn:example:orders">
    \\  <order id="7">
    \\    <item>bread &amp; butter</item>
    \\    <note>before noon</note>
    \\  </order>
    \\  <order id="8">
    \\    <item>coffee</item>
    \\  </order>
    \\</orders>
    \\
;

const orders_namespace = "urn:example:orders";

/// The parser's memory. This document's format has no document type, so the parser needs no memory for one.
var storage: xml.Storage(.{ .declarations = 0, .declarations_len = 0 }) = undefined;

/// Writes each item of the orders as a line.
fn write_items(parser: *xml.Parser, output: *std.Io.Writer) !void {
    var in_item = false;
    while (try parser.next()) |event| switch (event) {
        .start_element => |tag| {
            if (tag.name.is(orders_namespace, "order")) {
                try output.print("order {s}\n", .{tag.attribute("", "id") orelse return error.MissingId});
            } else if (tag.name.is(orders_namespace, "item")) {
                in_item = true;
            } else if (tag.name.is(orders_namespace, "note")) {
                parser.skip();
            }
        },
        // The text of one element can come in several events.
        .text => |text| if (in_item) try output.writeAll(text),
        .end_element => |name| if (name.is(orders_namespace, "item")) {
            in_item = false;
            try output.writeByte('\n');
        },
        else => {},
    };
}

const Order = struct {
    id: u32,
    items: []const []const u8,
    note: ?[]const u8,

    pub const xml_fields: xml.Fields(Order) = .{ .id = .{ .kind = .attribute }, .items = .{ .name = "item" } };
};

const Orders = struct {
    orders: []const Order,

    pub const xml_fields: xml.Fields(Orders) = .{ .orders = .{ .name = "order" } };
};

/// Writes one order after another, and keeps one of them in memory at a time.
fn write_orders(parser: *xml.Parser, output: *std.Io.Writer) !void {
    var bytes: [4096]u8 = undefined;
    while (try parser.next()) |event| {
        if (event != .start_element or !event.start_element.name.is(orders_namespace, "order")) continue;
        var decoder: xml.ValueDecoder(Order) = .init_element(event.start_element, &bytes);
        // The value is null only when the document arrives in pieces, and the parser needs the next one.
        const order = (try decoder.decode(parser)).?;
        try output.print("order {d}: {d} items\n", .{ order.id, order.items.len });
    }
}

/// Counts the elements of a document that arrives in pieces.
fn count_elements(parser: *xml.Parser, input: *std.Io.Reader) !usize {
    var count: usize = 0;
    while (try parser.next()) |event| switch (event) {
        .start_element => count += 1,
        .needs_input => {
            const piece = input.peekGreedy(1) catch |reason| switch (reason) {
                error.EndOfStream => {
                    parser.end_input();
                    continue;
                },
                error.ReadFailed => return reason,
            };
            input.toss(parser.feed(piece));
        },
        else => {},
    };
    return count;
}

/// Reads a document to its end, and says where it is wrong.
fn check(parser: *xml.Parser, output: *std.Io.Writer) !void {
    while (parser.next()) |event| {
        if (event == null) return;
    } else |reason| {
        const place = parser.position();
        try output.print("line {d}, column {d}: {s}\n", .{ place.line, place.column, xml.explain(reason) });
    }
}

/// The memory of an encoder. This document has two elements inside each other.
var encoder_storage: xml.EncoderStorage(.{ .depth = 2 }) = undefined;

/// Writes the tokens of a document of any length to a stream.
fn write_names(encoder: *xml.Encoder, output: *std.Io.Writer, names: []const []const u8) !void {
    try write_token(encoder, output, .{ .start_element = "names" });
    for (names) |name| {
        try write_token(encoder, output, .{ .start_element = "name" });
        try write_token(encoder, output, .{ .text = name });
        try write_token(encoder, output, .end_element);
    }
    try write_token(encoder, output, .end_element);
}

/// Writes one token. The stream sends what its buffer holds each time that it is full.
fn write_token(encoder: *xml.Encoder, output: *std.Io.Writer, token: xml.Token) !void {
    while (true) {
        const progress = try encoder.encode(token, try output.writableSliceGreedy(1));
        output.advance(progress.written);
        if (progress.status == .done) return;
    }
}

const expected_orders =
    \\<?xml version="1.0" encoding="UTF-8"?><orders xmlns="urn:example:orders"><order id="7"><item>bread &amp; butter</item></order></orders>
;

const expected_policy =
    \\<?xml version="1.0" encoding="UTF-8"?><policy xmlns:x="urn:example:policy" x:state="on"><rule>size &lt; 10</rule><default/></policy>
;

const expected_names = "<names><name>Ada &amp; Grace</name><name>Edsger</name></names>";

const expected_items =
    \\order 7
    \\bread & butter
    \\order 8
    \\coffee
    \\
;

pub fn main() !void {
    const features = stdx.platform.CpuFeatures.detect();
    var bytes: [256]u8 = undefined;
    var output: std.Io.Writer = .fixed(&bytes);

    var parser: xml.Parser = .init(storage.memory(), .{ .features = features, .allow_doctype = false });
    parser.set_input(document);
    try write_items(&parser, &output);
    if (!std.mem.eql(u8, output.buffered(), expected_items)) return error.ItemsDiffer;

    var value_bytes: [4096]u8 = undefined;
    var orders_parser: xml.Parser = .init(storage.memory(), .{ .features = features, .allow_doctype = false });
    orders_parser.set_input(document);
    const orders = try xml.decode_value(Orders, "orders", &orders_parser, &value_bytes);
    if (orders.orders.len != 2 or orders.orders[0].id != 7 or orders.orders[1].note != null) return error.OrdersDiffer;
    if (!std.mem.eql(u8, orders.orders[0].items[0], "bread & butter")) return error.OrdersDiffer;

    output.end = 0;
    orders_parser = .init(storage.memory(), .{ .features = features, .allow_doctype = false });
    orders_parser.set_input(document);
    try write_orders(&orders_parser, &output);
    if (!std.mem.eql(u8, output.buffered(), "order 7: 1 items\norder 8: 1 items\n")) return error.OrdersDiffer;

    var pieces: xml.Parser = .init(storage.memory(), .{ .features = features, .allow_doctype = false });
    var input: std.Io.Reader = .fixed(document);
    if (try count_elements(&pieces, &input) != 6) return error.CountDiffers;

    output.end = 0;
    var wrong: xml.Parser = .init(storage.memory(), .{ .features = features });
    wrong.set_input("<order>\n  <item>bread</order>");
    try check(&wrong, &output);
    const mistake = "line 2, column 16: the end tag does not match the element's start tag\n";
    if (!std.mem.eql(u8, output.buffered(), mistake)) return error.MistakeDiffers;

    var document_bytes: [4096]u8 = undefined;
    const order: Order = .{ .id = 7, .items = &.{"bread & butter"}, .note = null };
    const new_orders: Orders = .{ .orders = &.{order} };
    const new_document = try xml.encode_value(Orders, "orders", &new_orders, &document_bytes, .{ .features = features, .namespace = orders_namespace });
    if (!std.mem.eql(u8, new_document, expected_orders)) return error.OrdersDiffer;

    var writer: xml.DocumentWriter = .init(&document_bytes, encoder_storage.memory(), .{ .features = features });
    try writer.start_element("policy");
    try writer.attribute("xmlns:x", "urn:example:policy");
    try writer.attribute("x:state", "on");
    try writer.text_element("rule", "size < 10");
    try writer.start_element("default");
    try writer.end_element();
    try writer.end_element();
    const policy = writer.written();
    if (!std.mem.eql(u8, policy, expected_policy)) return error.PolicyDiffers;

    // A stream that sends its bytes to `output`, 16 at a time.
    output.end = 0;
    var stream_buffer: [16]u8 = undefined;
    var sending = output.hashed(std.hash.Crc32.init(), &stream_buffer);
    const stream = &sending.writer;
    var encoder: xml.Encoder = .init(encoder_storage.memory(), .{ .features = features, .xml_declaration = false });
    try write_names(&encoder, stream, &.{ "Ada & Grace", "Edsger" });
    try stream.flush();
    if (!std.mem.eql(u8, output.buffered(), expected_names)) return error.NamesDiffer;
}
