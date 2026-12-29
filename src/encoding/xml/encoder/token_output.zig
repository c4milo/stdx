//! Writes tokens that are already checked, as much of each one as the output holds.
//!
//! `emit` gives the pieces of a token, in one place. `Direct` writes them at once when the output has space for the most
//! bytes that they can take. If not, `TokenOutput` keeps them, and writes what fits at each call.

const std = @import("std");
const assert = std.debug.assert;
const characters = @import("../characters.zig");
const escape = @import("escape.zig");
const event = @import("../event.zig");
const scan = @import("../scan.zig");

/// A namespace declaration. `name` is `xmlns`, or `xmlns:` and a prefix.
pub const Declaration = struct { name: []const u8, namespace: []const u8 };

/// A part of a document. `TokenOutput` writes it without a check.
pub const CheckedToken = union(enum) {
    start_element: struct { name: []const u8, default_namespace: ?[]const u8 = null },
    attribute: struct { name: []const u8, value: []const u8, declaration: ?Declaration = null },
    text: []const u8,
    /// An element that holds a text alone.
    text_element: struct { name: []const u8, default_namespace: ?[]const u8, text: []const u8 },
    /// The name of the innermost element that is open.
    end_element: []const u8,
    comment: []const u8,
    processing_instruction: event.ProcessingInstruction,
    doctype: event.Doctype,
};

/// How far a call came.
pub const Progress = struct {
    /// The bytes that the call wrote at the start of the output.
    written: usize,
    status: Status,

    pub const Status = enum {
        /// The token is written, or the document of a `ValueEncoder`.
        done,
        /// The output is full. Call again with the same token or value, and more space.
        needs_space,
    };
};

const Piece = union(enum) {
    /// Bytes that go into the document as they are.
    raw: []const u8,
    text: []const u8,
    value: []const u8,
};

/// The most pieces of a token. An element that holds a text alone and declares its namespace has the most. The XML
/// declaration, or the end of the tag before it, is one more.
const pieces_max = 13;

/// The branches that the compiler may take in a function that calls `TokenOutput.write`, which is inline.
pub const write_branch_quota = 10_000;

pub const TokenOutput = struct {
    version: characters.Version,
    /// The XML declaration, until a token takes it.
    xml_declaration: []const u8,
    /// Whether the last tag has no `>` yet.
    is_tag_open: bool = false,
    /// The pieces of the token that did not fit, from `index` to `count`.
    pieces: [pieces_max]Piece = undefined,
    count: usize = 0,
    index: usize = 0,
    place: escape.Place = .{},

    pub fn init(version: characters.Version, has_xml_declaration: bool) TokenOutput {
        const xml_declaration = switch (version) {
            .@"1.0" => "<?xml version=\"1.0\" encoding=\"UTF-8\"?>",
            .@"1.1" => "<?xml version=\"1.1\" encoding=\"UTF-8\"?>",
        };
        return .{ .version = version, .xml_declaration = if (has_xml_declaration) xml_declaration else "" };
    }

    /// Whether a part of the last token is not written yet.
    pub inline fn is_pending(self: *const TokenOutput) bool {
        return self.index < self.count;
    }

    /// Writes the start of a token. When it does not fit, `write_pending` writes the next part. The bytes of the token
    /// must stay until all of it is written.
    pub inline fn write(self: *TokenOutput, token: CheckedToken, output: []u8) Progress {
        assert(!self.is_pending());
        const space = output.len -| self.xml_declaration.len;
        if (space >= len_max(token)) {
            var direct: Direct = .{ .version = self.version, .output = output };
            self.emit(token, &direct);
            return .{ .written = direct.written, .status = .done };
        }
        return self.write_part(token, output);
    }

    fn write_part(self: *TokenOutput, token: CheckedToken, output: []u8) Progress {
        @branchHint(.unlikely);
        self.count = 0;
        self.index = 0;
        self.emit(token, self);
        return self.write_pending(output);
    }

    pub fn write_pending(self: *TokenOutput, output: []u8) Progress {
        var written: usize = 0;
        while (self.index < self.count) : (self.index += 1) {
            const left = output[written..];
            const source, const len = switch (self.pieces[self.index]) {
                .raw => |bytes| .{ bytes, write_raw(bytes, &self.place, left) },
                .text => |bytes| .{ bytes, write_escaped(.text, self.version, bytes, &self.place, left) },
                .value => |bytes| .{ bytes, write_escaped(.value, self.version, bytes, &self.place, left) },
            };
            written += len;
            if (self.place.taken < source.len) return .{ .written = written, .status = .needs_space };
            self.place = .{};
        }
        return .{ .written = written, .status = .done };
    }

    fn literal(self: *TokenOutput, comptime bytes: []const u8) void {
        self.put(.{ .raw = bytes });
    }

    fn put(self: *TokenOutput, piece: Piece) void {
        self.pieces[self.count] = piece;
        self.count += 1;
    }

    /// Gives the pieces of a token to `target`, one after another.
    inline fn emit(self: *TokenOutput, token: CheckedToken, target: anytype) void {
        if (self.xml_declaration.len > 0) {
            target.put(.{ .raw = self.xml_declaration });
            self.xml_declaration = "";
        }
        const was_tag_open = self.is_tag_open;
        if (was_tag_open and token != .attribute and token != .end_element) target.literal(">");
        self.is_tag_open = token == .start_element or token == .attribute;
        switch (token) {
            .start_element => |tag| emit_tag(target, tag.name, tag.default_namespace),
            .attribute => |attribute| {
                if (attribute.declaration) |declaration| emit_attribute(target, declaration.name, declaration.namespace);
                emit_attribute(target, attribute.name, attribute.value);
            },
            .text => |text| target.put(.{ .text = text }),
            .text_element => |element| {
                emit_tag(target, element.name, element.default_namespace);
                if (element.text.len == 0) return target.literal("/>");
                target.literal(">");
                target.put(.{ .text = element.text });
                emit_end_tag(target, element.name);
            },
            .end_element => |name| if (was_tag_open) target.literal("/>") else emit_end_tag(target, name),
            .comment => |text| {
                target.literal("<!--");
                target.put(.{ .raw = text });
                target.literal("-->");
            },
            .processing_instruction => |instruction| {
                target.literal("<?");
                target.put(.{ .raw = instruction.target });
                if (instruction.data.len > 0) target.literal(" ");
                target.put(.{ .raw = instruction.data });
                target.literal("?>");
            },
            .doctype => |doctype| emit_doctype(target, doctype),
        }
    }
};

inline fn emit_tag(target: anytype, name: []const u8, default_namespace: ?[]const u8) void {
    target.literal("<");
    target.put(.{ .raw = name });
    if (default_namespace) |namespace| emit_attribute(target, "xmlns", namespace);
}

inline fn emit_end_tag(target: anytype, name: []const u8) void {
    target.literal("</");
    target.put(.{ .raw = name });
    target.literal(">");
}

inline fn emit_attribute(target: anytype, name: []const u8, value: []const u8) void {
    target.literal(" ");
    target.put(.{ .raw = name });
    target.literal("=\"");
    target.put(.{ .value = value });
    target.literal("\"");
}

fn emit_doctype(target: anytype, doctype: event.Doctype) void {
    target.literal("<!DOCTYPE ");
    target.put(.{ .raw = doctype.name });
    if (doctype.external_id.system_id) |system_id| {
        if (doctype.external_id.public_id) |public_id| {
            target.literal(" PUBLIC \"");
            target.put(.{ .raw = public_id });
            target.literal("\"");
        } else target.literal(" SYSTEM");
        const has_quote = std.mem.indexOfScalar(u8, system_id, '"') != null;
        target.put(.{ .raw = if (has_quote) " '" else " \"" });
        target.put(.{ .raw = system_id });
        target.put(.{ .raw = if (has_quote) "'" else "\"" });
    }
    target.literal(">");
}

/// The most bytes of all the markup of a token, without its names, texts and values.
const markup_len_max = "><!DOCTYPE  PUBLIC \"\" \"\">".len + "xmlns".len;

/// An upper bound on the bytes of a token, without the XML declaration.
inline fn len_max(token: CheckedToken) usize {
    const raw_len, const escaped_len = switch (token) {
        .start_element => |tag| .{ tag.name.len, optional_len(tag.default_namespace) },
        .attribute => |attribute| .{
            attribute.name.len + if (attribute.declaration) |declaration| declaration.name.len else 0,
            attribute.value.len + if (attribute.declaration) |declaration| declaration.namespace.len else 0,
        },
        .text => |text| .{ 0, text.len },
        .text_element => |element| .{ element.name.len + element.name.len, element.text.len + optional_len(element.default_namespace) },
        .end_element => |name| .{ name.len, 0 },
        .comment => |text| .{ text.len, 0 },
        .processing_instruction => |instruction| .{ instruction.target.len + instruction.data.len, 0 },
        .doctype => |doctype| .{ doctype.name.len + optional_len(doctype.external_id.public_id) + optional_len(doctype.external_id.system_id), 0 },
    };
    return markup_len_max + raw_len +| escaped_len *| escape.growth_max;
}

inline fn optional_len(bytes: ?[]const u8) usize {
    return if (bytes) |known| known.len else 0;
}

/// Writes each piece at once.
const Direct = struct {
    version: characters.Version,
    output: []u8,
    written: usize = 0,

    inline fn literal(self: *Direct, comptime bytes: []const u8) void {
        self.output[self.written..][0..bytes.len].* = bytes[0..bytes.len].*;
        self.written += bytes.len;
    }

    inline fn put(self: *Direct, piece: Piece) void {
        const left = self.output[self.written..];
        self.written += switch (piece) {
            .raw => |bytes| raw: {
                scan.copy(left[0..bytes.len], bytes);
                break :raw bytes.len;
            },
            .text => |bytes| write_all(.text, self.version, bytes, left),
            .value => |bytes| write_all(.value, self.version, bytes, left),
        };
    }
};

fn write_raw(source: []const u8, place: *escape.Place, output: []u8) usize {
    const len = @min(source.len - place.taken, output.len);
    @memcpy(output[0..len], source[place.taken..][0..len]);
    place.taken += len;
    return len;
}

inline fn write_all(comptime kind: @FieldType(escape.Context, "kind"), version: characters.Version, source: []const u8, output: []u8) usize {
    return switch (version) {
        inline else => |known| escape.write_all(.{ .kind = kind, .version = known }, source, output),
    };
}

fn write_escaped(comptime kind: @FieldType(escape.Context, "kind"), version: characters.Version, source: []const u8, place: *escape.Place, output: []u8) usize {
    return switch (version) {
        inline else => |known| escape.write(.{ .kind = kind, .version = known }, source, place, output),
    };
}
