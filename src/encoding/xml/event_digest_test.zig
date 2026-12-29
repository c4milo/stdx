//! Folds the events of a document into two hashes, so that two readings of any length can be compared.

const std = @import("std");
const testing = std.testing;
const xml = @import("xml.zig");

pub const Digest = struct {
    /// The hash of the events, and the hash of the events with their places.
    alone: std.hash.Wyhash = .init(0),
    with_places: std.hash.Wyhash = .init(0),
    text_len: usize = 0,
    depth: usize = 0,
    has_skipped_entities: bool = false,

    fn number(self: *Digest, value: u64) void {
        self.alone.update(std.mem.asBytes(&value));
        self.with_places.update(std.mem.asBytes(&value));
    }

    fn bytes(self: *Digest, value: []const u8) void {
        self.alone.update(value);
        self.with_places.update(value);
    }

    fn field(self: *Digest, value: []const u8) !void {
        try testing.expect(std.unicode.utf8ValidateSlice(value));
        self.bytes(value);
        self.number(value.len);
    }

    fn name(self: *Digest, value: xml.Name) !void {
        try self.field(value.qualified);
        try self.field(value.local());
        try self.field(value.namespace);
    }

    /// The pieces that a text comes in depend on how the document arrives, so they are one here.
    pub fn end_text(self: *Digest) void {
        if (self.text_len > 0) self.number(self.text_len);
        self.text_len = 0;
    }

    /// Adds what the writer of the round trip leaves out to the hash with the places alone.
    fn add_unwritten(self: *Digest, value: anytype) void {
        std.hash.autoHashStrat(&self.with_places, value, .Deep);
    }

    pub fn add(self: *Digest, event: xml.Event, offset: u64) !void {
        if (event == .text) {
            try testing.expect(event.text.len > 0);
            try testing.expect(std.unicode.utf8ValidateSlice(event.text));
            if (self.text_len == 0) self.with_places.update(std.mem.asBytes(&offset));
            self.bytes(event.text);
            self.text_len += event.text.len;
            return;
        }
        self.end_text();
        self.with_places.update(std.mem.asBytes(&offset));
        if (event == .doctype) return self.add_unwritten(event.doctype);
        self.number(@intFromEnum(event));
        switch (event) {
            .start_element => |tag| {
                self.depth += 1;
                try self.name(tag.name.*);
                for (tag.attributes) |attribute| {
                    try self.name(attribute.name);
                    try self.field(attribute.value);
                    self.add_unwritten(attribute.has_skipped_entity);
                }
            },
            .end_element => |ended| {
                try testing.expect(self.depth > 0);
                self.depth -= 1;
                try self.name(ended.*);
            },
            .comment => |text| try self.field(text),
            .processing_instruction => |instruction| {
                try self.field(instruction.target);
                try self.field(instruction.data);
            },
            .skipped_entity => |entity| {
                self.has_skipped_entities = true;
                try self.field(entity.name);
                self.add_unwritten(entity.external_id);
            },
            .xml_declaration => |declaration| {
                try self.field(declaration.version);
                self.add_unwritten(declaration);
            },
            .text, .doctype, .needs_input => unreachable,
        }
    }
};
