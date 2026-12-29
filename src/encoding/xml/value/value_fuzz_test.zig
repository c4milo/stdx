//! A property of the value decoder, for documents that the fuzzer or a seed gives: a document gives the same value, or
//! the same refusal at the same place, whole and in pieces. No document may stop the program.

const std = @import("std");
const testing = std.testing;
const codec = @import("codec");
const fuzz_input = @import("fuzz_input");
const platform = @import("platform");
const xml = @import("../xml.zig");
const Generator = codec.testing.split.Generator;

const Item = struct {
    id: u8,
    kind: enum { small, large } = .small,
    text: ?[]const u8,
    children: []const Item,
    pub const xml_fields: xml.Fields(Item) = .{ .id = .{ .kind = .attribute }, .children = .{ .item_name = "item" } };
};

const Report = struct {
    done: bool,
    words: []const []const u8,
    items: []const Item,
    title: ?struct {
        lang: []const u8 = "en",
        text: []const u8,
        pub const xml_fields: xml.Fields(@This()) = .{ .lang = .{ .kind = .attribute }, .text = .{ .kind = .text } };
    },
    pub const xml_fields: xml.Fields(Report) = .{ .words = .{ .name = "word" }, .items = .{ .item_name = "item" } };
};

/// The pieces of a document that a seed draws. Most of them fit the type.
const pieces = [_][]const u8{
    "<word>a&amp;b</word>",
    "<word/>",
    "<items><item id='1'/><item id='2'/></items>",
    "<title lang='de'>x<b/>y</title>",
    "<title><![CDATA[<]]></title>",
    "<other><done>no</done></other>",
    "text",
    "<!-- c -->",
    "<?p d?>",
    "\r\n",
    "<items><item id='3'><kind>large</kind><text>t</text><children><item id='4'><text/></item></children></item></items>",
};

/// Pieces that do not fit the type, or are no XML.
const wrong_pieces = [_][]const u8{
    "<done>1</done>",
    "<done>no</done>",
    "<done><b/></done>",
    "<items><item/></items>",
    "<items><item id='256'/></items>",
    "<items><item id=''/></items>",
    "<items><item id='1'><kind>huge</kind></item></items>",
    "<title>&e;</title>",
    "</word>",
    "<",
    "&#0;",
};

const document_len_max = 1024;
const storage_len = 4096;
/// One document in this many gets a small storage, which is too small for some values.
const small_storage_every = 4;
const small_storage_len = 512;
const piece_len_max = 9;
/// What the parser's memory holds before each document.
const old_byte = 0xA5;

const Outcome = struct {
    verdict: xml.ValueDecodeError!Report,
    failed_field: ?[]const u8,
    position: xml.Position,
};

fn read(storage: []u8, document: []const u8, pieces_seed: ?u64) Outcome {
    var memory: xml.Storage(.{}) = undefined;
    @memset(std.mem.asBytes(&memory), old_byte);
    var parser: xml.Parser = .init(memory.memory(), .{ .features = platform.CpuFeatures.detect() });
    var decoder: xml.ValueDecoder(Report) = .init("report", storage);
    const verdict = if (pieces_seed) |seed| decode_pieces(&decoder, &parser, document, seed) else decode_whole(&decoder, &parser, document);
    return .{ .verdict = verdict, .failed_field = decoder.failed_field(), .position = parser.position() };
}

fn decode_whole(decoder: *xml.ValueDecoder(Report), parser: *xml.Parser, document: []const u8) xml.ValueDecodeError!Report {
    parser.set_input(document);
    return (try decoder.decode(parser)).?;
}

fn decode_pieces(decoder: *xml.ValueDecoder(Report), parser: *xml.Parser, document: []const u8, seed: u64) xml.ValueDecodeError!Report {
    var generator: Generator = .init(seed);
    var left = document;
    while (left.len > 0) {
        if (try decoder.decode(parser)) |value| return value;
        const len = @min(left.len, 1 + generator.below(piece_len_max));
        left = left[parser.feed(left[0..len])..];
    }
    // The decoder first reads the last piece.
    if (try decoder.decode(parser)) |value| return value;
    parser.end_input();
    return (try decoder.decode(parser)).?;
}

/// Returns whether the document gave a value.
fn expect_same_value(document: []const u8, seed: u64) !bool {
    const len: usize = if (seed % small_storage_every == 0) small_storage_len else storage_len;
    var whole_storage: [storage_len]u8 = undefined;
    var pieces_storage: [storage_len]u8 = undefined;
    @memset(&whole_storage, 0);
    @memset(&pieces_storage, old_byte);
    const whole = read(whole_storage[0..len], document, null);
    const in_pieces = read(pieces_storage[0..len], document, seed);
    try testing.expectEqualDeep(whole.verdict, in_pieces.verdict);
    try testing.expectEqualDeep(whole.failed_field, in_pieces.failed_field);
    // A piece cuts a text into several events, so another one of them may be the first that does not fit.
    if (whole.verdict) |_| {} else |reason| if (reason == error.NoSpaceLeft) return false;
    try testing.expectEqual(whole.position, in_pieces.position);
    return if (whole.verdict) |_| true else |_| false;
}

const drawn_seed = 0x5EED_0110;
const drawn_documents = 2000;
const drawn_pieces_max = 6;
const wrong_every = 8;

test "the property holds for documents that a seed draws" {
    var generator: Generator = .init(drawn_seed);
    var taken: usize = 0;
    for (0..drawn_documents) |_| {
        var buffer: [document_len_max]u8 = undefined;
        var writer: std.Io.Writer = .fixed(&buffer);
        try writer.writeAll("<report><done>true</done>");
        for (0..generator.below(drawn_pieces_max)) |_| {
            const choices: []const []const u8 = if (generator.below(wrong_every) == 0) &wrong_pieces else &pieces;
            try writer.writeAll(choices[generator.below(choices.len)]);
        }
        try writer.writeAll("</report>");
        if (try expect_same_value(writer.buffered(), generator.next())) taken += 1;
    }
    // Both verdicts must come often, or the test shows little.
    try testing.expect(taken > drawn_documents / 4);
    try testing.expect(taken < drawn_documents * 3 / 4);
}

fn fuzz_property(_: void, smith: *testing.Smith) !void {
    var bytes: [document_len_max]u8 = undefined;
    const len = smith.slice(&bytes);
    _ = try expect_same_value(bytes[0..len], smith.value(u64));
}

test "fuzz: whole and in pieces, a document gives one value" {
    try testing.fuzz({}, fuzz_property, .{ .corpus = &.{
        fuzz_input.slice("<report><done>true</done><word>a&amp;b</word><title lang='de'>x</title></report>"),
        fuzz_input.slice("<report><done>1</done><items><item id='3'><kind>large</kind><children/></item></items></report>"),
    } });
}
