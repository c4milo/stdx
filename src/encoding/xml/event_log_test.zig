//! Writes the events of a document as one line of text, for the tests.

const std = @import("std");
const testing = std.testing;
const platform = @import("platform");
const xml = @import("xml.zig");

/// The most bytes that the events of one document take as text.
const log_len_max = 4096;

/// The lengths of the pieces that cut tags, names and characters in most places.
const short_piece_len = 7;
const odd_piece_len = 3;

/// What starts a document in UTF-16 (XML §4.3.3).
const byte_order_mark = 0xFEFF;

pub const Log = struct {
    bytes: [log_len_max]u8 = undefined,
    len: usize = 0,
    is_in_text: bool = false,

    fn print(self: *Log, comptime format: []const u8, values: anytype) !void {
        const written = try std.fmt.bufPrint(self.bytes[self.len..], format, values);
        self.len += written.len;
    }

    fn external_id(self: *Log, id: xml.ExternalId) !void {
        if (id.public_id) |public| try self.print(" public={s}", .{public});
        if (id.system_id) |system| try self.print(" system={s}", .{system});
    }

    fn name(self: *Log, value: xml.Name) !void {
        if (value.namespace.len > 0) try self.print("{{{s}}}", .{value.namespace});
        try self.print("{s}", .{value.qualified});
    }

    /// Adds an event. The pieces of one text come out as one.
    pub fn add(self: *Log, event: xml.Event) !void {
        if (event == .needs_input) return;
        if (event == .text) {
            try testing.expect(event.text.len > 0);
            if (!self.is_in_text) try self.print(" \"", .{});
            self.is_in_text = true;
            return self.print("{s}", .{event.text});
        }
        if (self.is_in_text) try self.print("\"", .{});
        self.is_in_text = false;
        switch (event) {
            .xml_declaration => |one| try self.print(" xml={s},{?s},{?}", .{ one.version, one.encoding, one.standalone }),
            .doctype => |one| {
                try self.print(" doctype={s}", .{one.name});
                try self.external_id(one.external_id);
            },
            .start_element => |tag| {
                try self.print(" (", .{});
                try self.name(tag.name.*);
                for (tag.attributes) |attribute| {
                    try self.print(" ", .{});
                    try self.name(attribute.name);
                    try self.print("=\"{s}\"", .{attribute.value});
                }
            },
            .end_element => |one| {
                try self.print(" ", .{});
                try self.name(one.*);
                try self.print(")", .{});
            },
            .comment => |one| try self.print(" --{s}--", .{one}),
            .processing_instruction => |one| try self.print(" ?{s}[{s}]", .{ one.target, one.data }),
            .skipped_entity => |one| {
                try self.print(" &{s}", .{one.name});
                try self.external_id(one.external_id);
            },
            .text, .needs_input => unreachable,
        }
    }

    pub fn text(self: *const Log) []const u8 {
        return std.mem.trimStart(u8, self.bytes[0..self.len], " ");
    }
};

pub const options: xml.Options = .{ .features = platform.CpuFeatures.target() };

/// How a test gives a document to the parser. The events, the refusals and their places are the same for each.
pub const InputMode = struct {
    encoding: enum { utf8, utf16_little, utf16_big } = .utf8,
    pieces: union(enum) {
        whole,
        /// Pieces of so many bytes.
        each: usize,
        /// Two pieces, the first of so many bytes.
        cut: usize,
    } = .whole,
};

/// The modes that each document is read in. `for_each_mode` adds those that cut it in two.
const input_modes = [_]InputMode{
    .{},
    .{ .pieces = .{ .each = 1 } },
    .{ .pieces = .{ .each = short_piece_len } },
    .{ .encoding = .utf16_little },
    .{ .encoding = .utf16_little, .pieces = .{ .each = 1 } },
    .{ .encoding = .utf16_big },
    .{ .encoding = .utf16_big, .pieces = .{ .each = odd_piece_len } },
};

const document_len_max = 4096;
/// The longest document that the tests cut in two at each byte. A longer one takes a test too much time.
const cut_len_max = 256;

/// A parser of a document, and the part of the document that it did not get yet.
const Reading = struct {
    parser: xml.Parser,
    mode: InputMode,
    left: []const u8,
    is_uncut: bool = true,

    fn start(self: *Reading, memory: xml.Memory, chosen: xml.Options, mode: InputMode, document: []const u8, buffer: *[document_len_max]u8) !void {
        const bytes = switch (mode.encoding) {
            .utf8 => document,
            .utf16_little => try to_utf16(document, .little, buffer),
            .utf16_big => try to_utf16(document, .big, buffer),
        };
        self.* = .{ .parser = .init(memory, chosen), .mode = mode, .left = bytes };
        if (mode.pieces == .whole) self.parser.set_input(bytes);
    }

    /// The next event that is not `needs_input`.
    fn next(self: *Reading) xml.Error!?xml.Event {
        while (try self.parser.next()) |event| {
            if (event != .needs_input) return event;
            if (self.left.len == 0) {
                self.parser.end_input();
                continue;
            }
            const len = switch (self.mode.pieces) {
                .each => |piece_len| piece_len,
                .cut => |first_len| if (self.is_uncut) first_len else self.left.len,
                .whole => unreachable,
            };
            self.is_uncut = false;
            self.left = self.left[self.parser.feed(self.left[0..@min(len, self.left.len)])..];
        }
        return null;
    }
};

fn to_utf16(document: []const u8, endian: std.builtin.Endian, buffer: *[document_len_max]u8) ![]const u8 {
    var units: [document_len_max / @sizeOf(u16)]u16 = undefined;
    units[0] = byte_order_mark;
    const len = 1 + try std.unicode.utf8ToUtf16Le(units[1..], document);
    for (units[0..len], 0..) |unit, index| {
        const value = if (index == 0) unit else std.mem.littleToNative(u16, unit);
        std.mem.writeInt(u16, buffer[index * @sizeOf(u16) ..][0..@sizeOf(u16)], value, endian);
    }
    return buffer[0 .. len * @sizeOf(u16)];
}

/// Whether a document can come in UTF-16: it is UTF-8, and it does not say that it is.
fn supports_document(mode: InputMode, document: []const u8) bool {
    if (mode.encoding == .utf8) return true;
    return std.unicode.utf8ValidateSlice(document) and std.mem.find(u8, document, "encoding=") == null;
}

/// Requires the events of a document, however it arrives.
pub fn expect(document: []const u8, expected: []const u8) !void {
    return expect_with(options, document, expected);
}

pub fn expect_with(chosen: xml.Options, document: []const u8, expected: []const u8) !void {
    return for_each_mode(expect_events, chosen, document, .{expected});
}

/// Calls `check` for each mode in which the document can arrive.
fn for_each_mode(comptime check: anytype, chosen: xml.Options, document: []const u8, expected: anytype) !void {
    var storage: xml.Storage(.{}) = undefined;
    for (input_modes) |mode| {
        if (supports_document(mode, document)) try @call(.auto, check, .{ storage.memory(), chosen, mode, document } ++ expected);
    }
    if (document.len == 0 or document.len > cut_len_max) return;
    for (1..document.len) |first_len| {
        const mode: InputMode = .{ .pieces = .{ .cut = first_len } };
        try @call(.auto, check, .{ storage.memory(), chosen, mode, document } ++ expected);
    }
}

fn expect_events(memory: xml.Memory, chosen: xml.Options, mode: InputMode, document: []const u8, expected: []const u8) !void {
    var buffer: [document_len_max]u8 = undefined;
    var reading: Reading = undefined;
    try reading.start(memory, chosen, mode, document, &buffer);
    var log: Log = .{};
    while (try reading.next()) |event| try log.add(event);
    try testing.expectEqualStrings(expected, log.text());
    try testing.expectEqual(0, reading.parser.depth());
}

/// Requires the place of the first text, however the document arrives.
pub fn expect_text_offset(document: []const u8, offset: usize) !void {
    return for_each_mode(expect_text, options, document, .{offset});
}

fn expect_text(memory: xml.Memory, chosen: xml.Options, mode: InputMode, document: []const u8, offset: usize) !void {
    var buffer: [document_len_max]u8 = undefined;
    var reading: Reading = undefined;
    try reading.start(memory, chosen, mode, document, &buffer);
    while (try reading.next()) |event| {
        if (event == .text) break;
    } else return error.TestUnexpectedResult;
    try testing.expectEqual(offset, reading.parser.position().offset);
}

/// Requires a refusal, and the byte that it names, however the document arrives.
pub fn expect_refused(document: []const u8, expected: xml.Error, offset: usize) !void {
    return expect_refused_with(options, document, expected, offset);
}

pub fn expect_refused_with(chosen: xml.Options, document: []const u8, expected: xml.Error, offset: usize) !void {
    return for_each_mode(expect_refusal, chosen, document, .{ expected, offset });
}

/// `expect_refused` for one mode and one memory.
pub fn expect_refusal(memory: xml.Memory, chosen: xml.Options, mode: InputMode, document: []const u8, expected: xml.Error, offset: usize) !void {
    var buffer: [document_len_max]u8 = undefined;
    var reading: Reading = undefined;
    try reading.start(memory, chosen, mode, document, &buffer);
    while (reading.next()) |event| {
        if (event == null) return error.TestExpectedError;
    } else |reason| try testing.expectEqual(expected, reason);
    try testing.expectEqual(offset, reading.parser.position().offset);
    try testing.expectError(expected, reading.parser.next());
}
