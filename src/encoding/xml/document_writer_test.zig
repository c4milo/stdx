//! Writes a document from the events of another one, for the round trip of the properties.

const std = @import("std");
const xml = @import("xml.zig");

const Writer = std.Io.Writer;

/// False for a comment or a processing instruction with a character that is not plain, except a tab or a line feed.
/// Neither one holds references, so the round trip leaves out a document with such an event.
pub fn can_write(event: xml.Event) bool {
    const text = switch (event) {
        .comment => |text| text,
        .processing_instruction => |instruction| instruction.data,
        else => return true,
    };
    var characters = (std.unicode.Utf8View.init(text) catch unreachable).iterator();
    while (characters.nextCodepoint()) |character| {
        if (character != '\t' and character != '\n' and !is_plain(character)) return false;
    }
    return true;
}

/// Writes one event, for which `can_write` is true. The document type is left out: its entities and its default
/// attributes are in the events already. `.skipped_entity` has no form without it.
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

/// Whether a character reads as itself: it is no line end of either version and no control character
/// (XML 1.1 §2.2, §2.11).
fn is_plain(character: u21) bool {
    return switch (character) {
        0...' ' - 1, '\u{7F}'...'\u{9F}', '\u{2028}' => false,
        else => true,
    };
}

/// Writes each character as itself, or as a reference where it is markup or is not plain.
fn escape(writer: *Writer, text: []const u8) !void {
    var characters = (std.unicode.Utf8View.init(text) catch unreachable).iterator();
    while (characters.nextCodepointSlice()) |bytes| {
        const character = std.unicode.utf8Decode(bytes) catch unreachable;
        const is_markup = switch (character) {
            '<', '>', '&', '"' => true,
            else => false,
        };
        if (is_plain(character) and !is_markup) try writer.writeAll(bytes) else try writer.print("&#x{X};", .{character});
    }
}
