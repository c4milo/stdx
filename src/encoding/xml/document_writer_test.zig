//! Writes a document from the events of another one, for the round trip of the properties.

const std = @import("std");
const xml = @import("xml.zig");

const Writer = std.Io.Writer;

/// Writes one event. The document type is left out: its entities and its default attributes are in the events
/// already. `.skipped_entity` has no form without it.
pub fn write(writer: *Writer, event: xml.Event) !void {
    switch (event) {
        .xml_declaration => |declaration| try writer.print("<?xml version='{s}'?>", .{declaration.version}),
        .doctype, .needs_input => {},
        .skipped_entity => unreachable,
        .start_element => |tag| {
            try writer.print("<{s}", .{tag.name.qualified});
            for (tag.attributes) |attribute| {
                try writer.print(" {s}=\"", .{attribute.name.qualified});
                try escape(writer, attribute.value);
                try writer.writeByte('"');
            }
            try writer.writeByte('>');
        },
        .end_element => |name| try writer.print("</{s}>", .{name.qualified}),
        .text => |text| try escape(writer, text),
        .comment => |text| try writer.print("<!--{s}-->", .{text}),
        .processing_instruction => |instruction| try writer.print("<?{s} {s}?>", .{ instruction.target, instruction.data }),
    }
}

/// Writes each character as itself, or as a reference where the character would read as something else: markup,
/// a line end of either version, or a control character (XML 1.1 §2.2, §2.11).
fn escape(writer: *Writer, text: []const u8) !void {
    var characters = (std.unicode.Utf8View.init(text) catch unreachable).iterator();
    while (characters.nextCodepointSlice()) |bytes| {
        const character = std.unicode.utf8Decode(bytes) catch unreachable;
        const is_plain = switch (character) {
            '<', '>', '&', '"', 0...' ' - 1, '\u{7F}'...'\u{9F}', '\u{2028}' => false,
            else => true,
        };
        if (is_plain) try writer.writeAll(bytes) else try writer.print("&#x{X};", .{character});
    }
}
