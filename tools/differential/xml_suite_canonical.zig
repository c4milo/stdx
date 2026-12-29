//! The canonical form in which the XML Conformance Test Suite states the content of a document: each element with a
//! start tag and an end tag, attributes in the order of their names, and no comment.

const std = @import("std");
const xml = @import("xml");

/// What a parser made of a document.
pub const Result = struct {
    text: []const u8,
    refused: ?xml.Error,
    position: xml.Position,
    has_skipped: bool,

    pub fn eql(self: *const Result, other: *const Result) bool {
        return std.mem.eql(u8, self.text, other.text) and self.refused == other.refused and
            std.meta.eql(self.position, other.position) and self.has_skipped == other.has_skipped;
    }
};

pub const Writer = struct {
    arena: std.mem.Allocator,
    text: std.ArrayList(u8) = .empty,
    has_skipped: bool = false,
    /// Whether the document is one of XML 1.1, whose form names its version and escapes each control character.
    is_version_1_1: bool = false,

    pub fn result(self: *const Writer, refused: ?xml.Error, position: xml.Position) Result {
        return .{ .text = self.text.items, .refused = refused, .position = position, .has_skipped = self.has_skipped };
    }

    fn append(self: *Writer, parts: []const []const u8) !void {
        for (parts) |part| try self.text.appendSlice(self.arena, part);
    }

    pub fn add(self: *Writer, event: xml.Event) !void {
        switch (event) {
            .start_element => |tag| try self.add_tag(tag),
            .end_element => |name| try self.append(&.{ "</", name.qualified, ">" }),
            .text => |text| try self.escape(text),
            .processing_instruction => |one| try self.append(&.{ "<?", one.target, " ", one.data, "?>" }),
            .skipped_entity => |one| {
                self.has_skipped = true;
                try self.append(&.{ "&", one.name, ";" });
            },
            .xml_declaration => |one| {
                self.is_version_1_1 = std.mem.eql(u8, one.version, "1.1");
                if (self.is_version_1_1) try self.append(&.{"<?xml version=\"1.1\"?>"});
            },
            .doctype, .comment, .needs_input => {},
        }
    }

    fn add_tag(self: *Writer, tag: xml.StartElement) !void {
        const attributes = try self.arena.dupe(xml.Attribute, tag.attributes);
        std.mem.sort(xml.Attribute, attributes, {}, is_before);
        try self.append(&.{ "<", tag.name.qualified });
        for (attributes) |attribute| {
            try self.append(&.{ " ", attribute.name.qualified, "=\"" });
            try self.escape(attribute.value);
            try self.append(&.{"\""});
        }
        try self.append(&.{">"});
    }

    fn escape(self: *Writer, text: []const u8) !void {
        const view: std.unicode.Utf8View = try .init(text);
        var characters = view.iterator();
        while (characters.nextCodepointSlice()) |character| {
            const code_point = try std.unicode.utf8Decode(character);
            const is_escaped = switch (code_point) {
                '\t', '\n', '\r' => true,
                0...'\t' - 1, '\n' + 1...'\r' - 1, '\r' + 1...' ' - 1, delete...control_max => self.is_version_1_1,
                else => false,
            };
            if (is_escaped) try self.text.print(self.arena, "&#{d};", .{code_point}) else try self.append(&.{switch (code_point) {
                '&' => "&amp;",
                '<' => "&lt;",
                '>' => "&gt;",
                '"' => "&quot;",
                else => character,
            }});
        }
    }
};

/// The last control character of Latin-1, and the last one of ASCII.
const control_max = 0x9F;
const delete = 0x7F;

fn is_before(_: void, left: xml.Attribute, right: xml.Attribute) bool {
    return std.mem.lessThan(u8, left.name.qualified, right.name.qualified);
}

/// The canonical form without the notations that some of the suite's files state before the root element.
pub fn without_doctype(arena: std.mem.Allocator, text: []const u8) ![]const u8 {
    const start = std.mem.indexOf(u8, text, "<!DOCTYPE") orelse return text;
    const mark = "]>\n";
    const end = std.mem.indexOfPos(u8, text, start, mark) orelse return text;
    return std.mem.concat(arena, u8, &.{ text[0..start], text[end + mark.len ..] });
}
