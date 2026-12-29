//! What must hold for each document, which the fuzzer and the drawn documents check (decision 109):
//!
//! - The events, the refusal and their places come from the document's bytes alone. The CPU's features and what
//!   the memory held before change nothing. The pieces that the document arrives in change only where a text is cut.
//! - Each byte that an event gives is UTF-8, and the start tags and the end tags are pairs.
//! - A document that the parser takes, written again from its events, gives the same events. Some documents are left
//!   out (`expect_round_trip`).

const std = @import("std");
const testing = std.testing;
const characters = @import("characters.zig");
const codec = @import("codec");
const fuzz_input = @import("fuzz_input");
const platform = @import("platform");
const xml = @import("xml.zig");
const Digest = @import("event_digest_test.zig").Digest;
const Generator = codec.testing.split.Generator;

const document_len_max = 1024;
const entity_bytes_max = 4096;
/// One control character becomes the 6 bytes of `&#x1F;`. Twice that covers an element's name, which two tags hold.
const written_growth = 12;
const written_len_max = written_growth * (document_len_max + entity_bytes_max);
/// What the memory of a parser holds before it.
const old_byte = 0xA5;

const seeds = [_][]const u8{
    "<?xml version='1.0' encoding='UTF-8'?>\n<!-- c --><a b='1' c=\"&lt;\">text &amp; <![CDATA[<x>]]><?p d?></a>\n",
    "<!DOCTYPE a [<!ENTITY e 'x<b/>&#38;#38;'><!ATTLIST a c CDATA 'd'><!ELEMENT a (#PCDATA|b)*>]><a>&e;</a>",
    "<p:a xmlns:p='u' xmlns='v'><b p:c='1' c='2'/></p:a>",
    "<?xml version='1.1'?><a>\xC2\x85&#1;\xE2\x80\xA8\r\n</a>",
    "\xFF\xFE<\x00a\x00>\x00x\x00<\x00/\x00a\x00>\x00",
    "<!DOCTYPE a PUBLIC 'p' 's' [<!NOTATION n SYSTEM 'n'><!ENTITY u SYSTEM 'u' NDATA n><!ENTITY % q ''>%q;]><a>&x;</a>",
    "<a.name-of-more-than-sixteen-bytes attribute-of-more-than-sixteen='a value of more than sixteen bytes'/>",
};

test "fuzz each property of a document" {
    try testing.fuzz({}, fuzz_one, .{ .corpus = fuzz_input.slices(&seeds) });
}

fn fuzz_one(_: void, smith: *testing.Smith) anyerror!void {
    var source: [document_len_max]u8 = undefined;
    const len = smith.slice(&source);
    try expect_properties(source[0..len], std.hash.Wyhash.hash(0, source[0..len]));
}

/// How a parser read a document: the hashes of its events, and its refusal, with its place.
const Outcome = struct {
    events: u64,
    events_with_places: u64,
    has_skipped_entities: bool,
    refusal: ?xml.Error,
    position: xml.Position,
};

/// Enough for each document of `document_len_max` bytes, and little enough to fill for each one.
const token_len = document_len_max + document_len_max;
const names_len = 4096;
const text_len = 8192;
const declarations_max = 64;
const Storage = xml.Storage(.{
    .token_len = token_len,
    .names_len = names_len,
    .decoded_text_len = text_len,
    .declarations = declarations_max,
    .declarations_len = names_len,
});

/// A limit that a few entities pass, for one document in this many.
const small_entity_limit = 16;
const small_limit_every = 2;

fn options(features: platform.CpuFeatures, source: []const u8) xml.Options {
    return .{ .features = features, .entity_bytes_max = if (source.len % small_limit_every == 0) small_entity_limit else entity_bytes_max };
}

fn read_whole(memory: xml.Memory, features: platform.CpuFeatures, source: []const u8) !Outcome {
    var parser: xml.Parser = .init(memory, options(features, source));
    parser.set_input(source);
    var digest: Digest = .{};
    while (parser.next()) |event| {
        try digest.add(event orelse return outcome(&parser, digest, null), parser.position().offset);
    } else |reason| return outcome(&parser, digest, reason);
}

/// The most bytes of the pieces of one document.
const piece_len_limit = 64;
/// A program may feed before the parser asks for it. It does so after one event in this many.
const early_feed_every = 4;

fn read_pieces(memory: xml.Memory, source: []const u8, seed: u64) !Outcome {
    var parser: xml.Parser = .init(memory, options(platform.CpuFeatures.detect(), source));
    var generator: Generator = .init(seed);
    const piece_len_max = 1 + generator.below(piece_len_limit);
    var left = source;
    var digest: Digest = .{};
    while (parser.next()) |found| {
        const event = found orelse return outcome(&parser, digest, null);
        if (event != .needs_input) {
            try digest.add(event, parser.position().offset);
            if (generator.below(early_feed_every) != 0) continue;
        }
        if (left.len > 0) {
            left = left[parser.feed(left[0..@min(left.len, 1 + generator.below(piece_len_max))])..];
        } else if (event == .needs_input) {
            parser.end_input();
        }
    } else |reason| return outcome(&parser, digest, reason);
}

fn outcome(parser: *xml.Parser, digest: Digest, refusal: ?xml.Error) Outcome {
    var ended = digest;
    ended.end_text();
    return .{
        .events = ended.alone.final(),
        .events_with_places = ended.with_places.final(),
        .has_skipped_entities = ended.has_skipped_entities,
        .refusal = refusal,
        .position = parser.position(),
    };
}

fn expect_same(first: Outcome, second: Outcome) !void {
    try testing.expectEqual(first.refusal, second.refusal);
    try testing.expectEqual(first.position, second.position);
    try testing.expectEqual(first.events_with_places, second.events_with_places);
}

fn expect_properties(source: []const u8, seed: u64) !void {
    var storage: Storage = undefined;
    @memset(std.mem.asBytes(&storage), 0);
    const first = try read_whole(storage.memory(), .none(), source);
    @memset(std.mem.asBytes(&storage), old_byte);
    try expect_same(first, try read_whole(storage.memory(), platform.CpuFeatures.detect(), source));
    try expect_same(first, try read_pieces(storage.memory(), source, seed));
    if (first.refusal == null) try expect_round_trip(&storage, source, first);
}

const EncoderStorage = xml.EncoderStorage(.{});

/// Writes a document again from its events, and reads that. It leaves out a document of another version than 1.0 and 1.1,
/// and one with a `.skipped_entity` event. It also leaves out a document whose comment or processing instruction has
/// a character that only a reference inside an entity can give.
fn expect_round_trip(storage: *Storage, source: []const u8, expected: Outcome) !void {
    if (expected.has_skipped_entities) return;
    var bytes: [written_len_max]u8 = undefined;
    var parser: xml.Parser = .init(storage.memory(), options(.none(), source));
    parser.set_input(source);
    var event = (try parser.next()).?;
    const declaration = if (event == .xml_declaration) event.xml_declaration else null;
    const version = if (declaration) |known| std.meta.stringToEnum(xml.Version, known.version) orelse return else .@"1.0";
    if (declaration != null) event = (try parser.next()).?;
    var encoder_storage: EncoderStorage = undefined;
    var writer: xml.DocumentWriter = .init(&bytes, encoder_storage.memory(), .{ .features = .none(), .version = version, .xml_declaration = declaration != null });
    var next: ?xml.Event = event;
    while (next) |found| : (next = try parser.next()) {
        write_event(&writer, found) catch |reason| switch (reason) {
            error.InvalidComment, error.InvalidProcessingInstruction => return expect_reference(found, version),
            else => return reason,
        };
    }
    const again = try read_whole(storage.memory(), .none(), writer.written());
    try testing.expectEqual(null, again.refusal);
    try testing.expectEqual(expected.events, again.events);
}

fn write_event(writer: *xml.DocumentWriter, event: xml.Event) !void {
    switch (event) {
        .doctype => |doctype| try writer.doctype(doctype.name, doctype.external_id),
        .start_element => |tag| {
            try writer.start_element(tag.name.qualified);
            for (tag.attributes) |attribute| try writer.attribute(attribute.name.qualified, attribute.value);
        },
        .end_element => try writer.end_element(),
        .text => |text| try writer.text(text),
        .comment => |text| try writer.comment(text),
        .processing_instruction => |instruction| try writer.processing_instruction(instruction.target, instruction.data),
        .xml_declaration, .skipped_entity, .needs_input => unreachable,
    }
}

/// Requires that a token which the encoder refused holds a character that only a reference can give.
fn expect_reference(event: xml.Event, version: xml.Version) !void {
    const text = if (event == .comment) event.comment else event.processing_instruction.data;
    var code_points = (try std.unicode.Utf8View.init(text)).iterator();
    while (code_points.nextCodepoint()) |code_point| if (characters.is_reference_only(code_point, version)) return;
    return error.TestUnexpectedResult;
}

/// Pieces of documents that are right in most places. A seed puts pieces together.
const right_pieces = [_][]const u8{
    "<a>",           "</a>",          "<b x='1'>",     "</b>",       "<c/>",    "<p:d xmlns:p='u'/>",
    "<e y='&lt;'/>", "<e y=\"\n\"/>", "<f xmlns='v'>", "</f>",       "text",    "&amp;",
    "&#65;",         "&e;",           "&g;",           "<!-- c -->", "<?p d?>", "<![CDATA[]]]]>",
    "\r\n",          "\r",            " ",             "\xC3\xA9",
};

/// Pieces that are wrong in most places.
const wrong_pieces = [_][]const u8{
    "\xE2\x80\xA8",          "\xF0\x9F\x90\x9D",   "]]>",      "<",      "&",            "\xFF",
    "\x01",                  "<b x='1' x='2'/>",   "\xC2\x85", "<q:r/>", "<e z='&e;'/>", "0123456789abcdef",
    "<name-of-17-bytes/>",   "&#1;",               "'",        "\"",     "=",            ">",
    "<e  k = 'v'\tl='w' />", "<e k='1' l=\"2\"/>",
};

const prologs = [_][]const u8{
    "",
    "<?xml version='1.0'?>",
    "<?xml version='1.1'?>",
    "<!DOCTYPE a [<!ENTITY e 'x<c/>'><!ENTITY g '&e;&e;'><!ATTLIST b y NMTOKENS ' 1  2 ' x CDATA #IMPLIED>]>",
    "<!DOCTYPE a [<!ENTITY e '1&#13;'><!ENTITY g SYSTEM 's'>]>",
    "<?xml version='1.1'?><!DOCTYPE a [<!ENTITY e '&#38;#1;'>]>",
    "<!DOCTYPE a [<!ENTITY e 'a text longer than the document after it, and then a reference with no name: &#38; '>]>",
    "<!DOCTYPE a [<!ENTITY e '<!--&#13;--><?p &#13;?>'>]>",
    "<?xml version='1.1'?><!DOCTYPE a [<!ENTITY e '<!--&#1;-->'>]>",
    "<!DOCTYPE a SYSTEM 's'>",
};

const drawn_seed = 0x5EED_0109;
const drawn_documents = 1000;
const drawn_pieces_max = 12;

test "each property holds for documents that a seed draws" {
    var generator: Generator = .init(drawn_seed);
    var taken: usize = 0;
    for (0..drawn_documents) |_| {
        var buffer: [document_len_max]u8 = undefined;
        var writer: std.Io.Writer = .fixed(&buffer);
        try writer.print("{s}<a>", .{prologs[generator.below(prologs.len)]});
        const has_wrong_pieces = generator.below(2) == 0;
        for (0..generator.below(drawn_pieces_max)) |_| {
            const choices: []const []const u8 = if (has_wrong_pieces and generator.below(2) == 0) &wrong_pieces else &right_pieces;
            try write_piece(&writer, choices[generator.below(choices.len)]);
        }
        try writer.writeAll("</a>");
        const source = writer.buffered();
        try expect_properties(source, generator.next());
        var storage: Storage = undefined;
        if ((try read_whole(storage.memory(), .none(), source)).refusal == null) taken += 1;
    }
    // Both verdicts must come often, or the test shows little.
    try testing.expect(taken > drawn_documents / 10);
    try testing.expect(taken < drawn_documents * 9 / 10);
}

/// Writes a piece. A start tag brings its end tag, so that a document is right more often.
fn write_piece(writer: *std.Io.Writer, piece: []const u8) !void {
    try writer.writeAll(piece);
    const is_tag = piece.len > "<>".len and piece[0] == '<' and std.ascii.isAlphabetic(piece[1]) and std.mem.endsWith(u8, piece, ">");
    if (is_tag and !std.mem.endsWith(u8, piece, "/>")) try writer.print("x</{c}>", .{piece[1]});
}
