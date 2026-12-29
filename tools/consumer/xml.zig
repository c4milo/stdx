//! The examples of src/encoding/xml/README.md: a program that reads an XML document, whole and in pieces.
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

    var pieces: xml.Parser = .init(storage.memory(), .{ .features = features, .allow_doctype = false });
    var input: std.Io.Reader = .fixed(document);
    if (try count_elements(&pieces, &input) != 6) return error.CountDiffers;

    output.end = 0;
    var wrong: xml.Parser = .init(storage.memory(), .{ .features = features });
    wrong.set_input("<order>\n  <item>bread</order>");
    try check(&wrong, &output);
    const mistake = "line 2, column 16: the end tag does not match the element's start tag\n";
    if (!std.mem.eql(u8, output.buffered(), mistake)) return error.MistakeDiffers;
}
