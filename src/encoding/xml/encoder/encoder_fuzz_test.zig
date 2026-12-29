//! What must hold for each sequence of tokens, which the fuzzer and a seed draw (decision 111):
//!
//! - The encoder refuses a token, or the parser reads the document and gives the same tokens back.
//! - The sizes of the output and the CPU's features change no byte of the document and no refusal.

const std = @import("std");
const testing = std.testing;
const codec = @import("codec");
const fuzz_input = @import("fuzz_input");
const platform = @import("platform");
const xml = @import("../xml.zig");
const Generator = codec.testing.split.Generator;

const input_len_max = 512;
/// A byte of a token becomes 6 bytes at most, and each byte of the input gives a token of a few bytes at most.
const document_len_max = 16_384;
const log_len_max = 8192;
const depth_max = 8;
const names_len = 256;
const EncoderStorage = xml.EncoderStorage(.{ .depth = depth_max, .attributes = depth_max, .namespaces = depth_max, .names_len = names_len });

const seeds = [_][]const u8{
    "\x00\x01\x02\x03\x04\x05\x06\x07",
    "\x00a\xFF\x01b\xFFc\xFF\x02<&>\"\r\n\t\xFF\x03\x04d\xFF\x05e\xFFf\xFF",
    "\x01p:a\xFF\x01xmlns:p\xFFu\xFF\x01p:b\xFF1\xFF\x00q:c\xFF",
    "\x02\xC2\x85\xE2\x80\xA8\x01\xFF\x04--\xFF",
};

test "fuzz each property of a sequence of tokens" {
    try testing.fuzz({}, fuzz_one, .{ .corpus = fuzz_input.slices(&seeds) });
}

fn fuzz_one(_: void, smith: *testing.Smith) anyerror!void {
    var input: [input_len_max]u8 = undefined;
    const len = smith.slice(&input);
    _ = try expect_properties(input[0..len], std.hash.Wyhash.hash(0, input[0..len]));
}

/// One document type in this many has no system identifier, or no public one.
const system_id_left_out_every = 3;
const public_id_left_out_every = 2;

/// The byte that ends a text of the input.
const text_end = 0xFF;

/// Draws tokens from bytes, in an order that XML allows. The names and the texts are pieces of the input.
const Source = struct {
    input: []const u8,
    depth: usize = 0,
    is_tag_open: bool = false,
    /// Whether the root element has started, and whether the document type has come.
    has_root: bool = false,
    has_doctype: bool = false,

    const Choice = enum { start_element, attribute, text, end_element, comment, processing_instruction, doctype, name };

    fn next(self: *Source) ?xml.Token {
        for (self.input) |_| {
            if (self.input.len == 0) break;
            const choice: Choice = @enumFromInt(self.input[0] % @typeInfo(Choice).@"enum".fields.len);
            self.input = self.input[1..];
            const is_allowed = switch (choice) {
                .start_element, .name => self.depth > 0 or !self.has_root,
                .attribute => self.is_tag_open,
                .text, .end_element => self.depth > 0,
                .comment, .processing_instruction => true,
                .doctype => !self.has_root and !self.has_doctype,
            };
            if (is_allowed) return self.draw(choice);
        }
        if (self.has_root and self.depth == 0) return null;
        return self.draw(if (self.has_root) .end_element else .name);
    }

    fn draw(self: *Source, choice: Choice) xml.Token {
        self.is_tag_open = switch (choice) {
            .start_element, .attribute, .name => true,
            // A text with no bytes changes nothing.
            .text => self.is_tag_open and (self.input.len == 0 or self.input[0] == text_end),
            else => false,
        };
        switch (choice) {
            .start_element, .name => {
                self.has_root = true;
                self.depth += 1;
                return .{ .start_element = if (choice == .name) "name" else self.text() };
            },
            .attribute => return .{ .attribute = .{ .name = self.text(), .value = self.text() } },
            .text => return .{ .text = self.text() },
            .end_element => {
                self.depth -= 1;
                return .end_element;
            },
            .comment => return .{ .comment = self.text() },
            .processing_instruction => return .{ .processing_instruction = .{ .target = self.text(), .data = self.text() } },
            .doctype => {
                self.has_doctype = true;
                const has_system_id = self.input.len % system_id_left_out_every > 0;
                const has_public_id = self.input.len % public_id_left_out_every > 0;
                return .{ .doctype = .{ .name = self.text(), .external_id = .{
                    .public_id = if (has_public_id) self.text() else null,
                    .system_id = if (has_system_id) self.text() else null,
                } } };
            },
        }
    }

    fn text(self: *Source) []const u8 {
        const end = std.mem.indexOfScalar(u8, self.input, text_end) orelse self.input.len;
        defer self.input = self.input[@min(end + 1, self.input.len)..];
        return self.input[0..end];
    }
};

/// A list of tokens as bytes. Two texts beside each other are one there.
const Log = struct {
    bytes: [log_len_max]u8 = undefined,
    len: usize = 0,
    is_in_text: bool = false,

    fn add(self: *Log, kind: std.meta.Tag(xml.Token), parts: []const []const u8) void {
        if (kind == .text and parts[0].len == 0) return;
        if (kind != .text or !self.is_in_text) self.append(@tagName(kind));
        self.is_in_text = kind == .text;
        for (parts) |part| {
            if (kind != .text) self.append(&.{text_end});
            self.append(part);
        }
    }

    fn append(self: *Log, bytes: []const u8) void {
        @memcpy(self.bytes[self.len..][0..bytes.len], bytes);
        self.len += bytes.len;
    }

    fn add_token(self: *Log, token: xml.Token) void {
        switch (token) {
            .start_element, .text, .comment => |bytes| self.add(token, &.{bytes}),
            .attribute => |attribute| self.add(token, &.{ attribute.name, attribute.value }),
            .end_element => self.add(token, &.{}),
            .processing_instruction => |instruction| self.add(token, &.{ instruction.target, instruction.data }),
            .doctype => |doctype| self.add(token, &.{ doctype.name, doctype.external_id.public_id orelse "none", doctype.external_id.system_id orelse "none" }),
        }
    }

    fn add_event(self: *Log, event: xml.Event) void {
        switch (event) {
            .start_element => |tag| {
                self.add_token(.{ .start_element = tag.name.qualified });
                for (tag.attributes) |attribute| self.add_token(.{ .attribute = .{ .name = attribute.name.qualified, .value = attribute.value } });
            },
            .end_element => self.add_token(.end_element),
            .text => |bytes| self.add_token(.{ .text = bytes }),
            .comment => |bytes| self.add_token(.{ .comment = bytes }),
            .processing_instruction => |instruction| self.add_token(.{ .processing_instruction = instruction }),
            .doctype => |doctype| self.add_token(.{ .doctype = doctype }),
            .xml_declaration => {},
            .skipped_entity, .needs_input => unreachable,
        }
    }
};

/// What the bytes of the input choose, beside the tokens.
fn options_of(input: []const u8, features: platform.CpuFeatures) xml.EncoderOptions {
    const Choice = packed struct(u8) { is_1_1: bool, has_no_declaration: bool, has_no_namespaces: bool, unused: u5 };
    const choice: Choice = @bitCast(if (input.len > 0) input[input.len - 1] else 0);
    return .{ .features = features, .version = if (choice.is_1_1) .@"1.1" else .@"1.0", .xml_declaration = choice.is_1_1 or !choice.has_no_declaration, .namespaces = !choice.has_no_namespaces };
}

/// Returns whether the encoder took each token.
fn expect_properties(input: []const u8, seed: u64) !bool {
    var storage: EncoderStorage = undefined;
    var buffer: [document_len_max]u8 = undefined;
    var log: Log = .{};
    const options = options_of(input, .none());
    var writer: xml.DocumentWriter = .init(&buffer, storage.memory(), options);
    var source: Source = .{ .input = input };
    const refused: ?anyerror = while (source.next()) |token| {
        writer.write(token) catch |reason| break reason;
        log.add_token(token);
    } else null;
    try expect_same_in_pieces(input, seed, buffer[0..writer.len], refused);
    if (refused != null) return false;
    var parser_storage: xml.Storage(.{}) = undefined;
    var parser: xml.Parser = .init(parser_storage.memory(), .{ .features = .none(), .namespaces = options.namespaces });
    parser.set_input(writer.written());
    var read: Log = .{};
    while (try parser.next()) |event| read.add_event(event);
    try testing.expectEqualStrings(log.bytes[0..log.len], read.bytes[0..read.len]);
    return true;
}

const piece_len_max = 20;
/// More calls than any token takes.
const steps_max = document_len_max;

fn expect_same_in_pieces(input: []const u8, seed: u64, expected: []const u8, refused: ?anyerror) !void {
    var storage: EncoderStorage = undefined;
    var buffer: [document_len_max]u8 = undefined;
    var generator: Generator = .init(seed);
    var encoder: xml.Encoder = .init(storage.memory(), options_of(input, platform.CpuFeatures.detect()));
    var source: Source = .{ .input = input };
    var len: usize = 0;
    while (source.next()) |token| {
        for (0..steps_max) |_| {
            const progress = encoder.encode(token, buffer[len..][0..generator.below(piece_len_max)]) catch |reason| {
                try testing.expectEqual(refused orelse return reason, @as(anyerror, reason));
                return testing.expectEqualStrings(expected, buffer[0..len]);
            };
            len += progress.written;
            if (progress.status == .done) break;
        } else return error.TestUnexpectedResult;
    }
    try testing.expectEqual(null, refused);
    try testing.expect(encoder.is_done());
    try testing.expectEqualStrings(expected, buffer[0..len]);
}

/// Parts of the input that a seed draws. Each one is whole, so most tokens are right.
const pieces = [_][]const u8{
    "\x00a\xFF",     "\x00p:b\xFF",        "\x01c\xFFv\xFF",      "\x01d\xFF<\"\n\xFF", "\x01xmlns:p\xFFu\xFF", "\x02a & b\xFF",
    "\x02]]>\xFF",   "\x02\r\u{2028}\xFF", "\x02\xFF",            "\x03",               "\x03",                 "\x04 c \xFF",
    "\x05p\xFF\xFF", "\x05q\xFFd ?\xFF",   "\x06a\xFFp\xFFs\xFF", "\x07",               "\x01xmlns\xFFu\xFF",   "\x02a text of more than sixteen bytes\xFF",
};
const wrong_pieces = [_][]const u8{ "\x02\x01\xFF", "\x04--\xFF", "\x05p\xFF?>\xFF", "\x01q:e\xFF\xFF", "\x00 \xFF", "\x04\r\xFF", "\x05xml\xFF\xFF" };

const drawn_seed = 0x5EED_0111;
const drawn_documents = 4000;
const drawn_pieces_max = 24;
const wrong_every = 16;

test "each property holds for tokens that a seed draws" {
    var generator: Generator = .init(drawn_seed);
    var taken: usize = 0;
    for (0..drawn_documents) |_| {
        var buffer: [input_len_max + input_len_max]u8 = undefined;
        var writer: std.Io.Writer = .fixed(&buffer);
        try writer.writeAll("\x00p:a\xFF\x01xmlns:p\xFFu\xFF");
        for (0..generator.below(drawn_pieces_max)) |_| {
            const choices: []const []const u8 = if (generator.below(wrong_every) == 0) &wrong_pieces else &pieces;
            try writer.writeAll(choices[generator.below(choices.len)]);
        }
        try writer.writeByte(@truncate(generator.next()));
        if (try expect_properties(writer.buffered(), generator.next())) taken += 1;
    }
    // Both verdicts must come often, or the test shows little.
    try testing.expect(taken > drawn_documents / 10);
    try testing.expect(taken < drawn_documents * 9 / 10);
}
