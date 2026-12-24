//! What must hold for each document, which the fuzzer and the drawn documents check (decision 105):
//!
//! - The verdict and the values come from the document's bytes alone. The seed, the CPU's features, what
//!   the memory held before, and the bytes that follow the document change nothing.
//! - A document that the parser takes, written again from its values, gives the same values.
//! - A search by each key finds its member.
//! - No document of a length needs more memory than `Storage` of that length has.

const std = @import("std");
const testing = std.testing;
const codec = @import("codec");
const fuzz_input = @import("fuzz_input");
const platform = @import("platform");
const toml = @import("toml.zig");
const document_writer = @import("document_writer_test.zig");
const Generator = codec.testing.split.Generator;

const document_len_max = 1024;

/// The most bytes that one byte of a document takes when it is written again.
const written_growth = 32;
const written_len_max = written_growth * document_len_max;

/// What the memory of the second parse holds before it, and the seeds of the later parses.
const old_byte = 0xA5;
const second_seed = 0x5EED_5EED_5EED_5EED;
const round_trip_seed = 2;

const seeds = [_][]const u8{
    "a = 1\n[b.c]\nd = [1, 2.5, 'x', {e.f = true}]\n[[g]]\n[[g]]\nh = 1979-05-27T07:32:00Z\n",
    "\"\\u00e9\" = \"\"\"\n a \\\n  b\"\"\"\"\"\n'' = '''it''s'''\n",
    "a.b.c = 0x1F\na.b.d = 1_000\na.e = -1.5e-7\n# comment\r\n",
    "k0=0\nk1=1\nk2=2\nk3=3\nk4=4\nk5=5\nk6=6\nk7=7\nk8=8\nk9=9\nk3=0\n",
    "a = [[[[]], {}], {b = {c = [{}]}}]\n",
    "t = 07:32\nu = 1987-07-05 17:45:59.99999999999\nv = 1987-07-05\nw = 1987-07-05T17:45:00.5-23:59",
    "[a]\n[a.b]\n[a]\n",
    "key-of-more-than-sixteen-bytes = \"a string of more than sixteen bytes\"   # text\n",
};

test "fuzz each property of a parsed document" {
    try testing.fuzz({}, fuzz_one, .{ .corpus = fuzz_input.slices(&seeds) });
}

fn fuzz_one(_: void, smith: *testing.Smith) anyerror!void {
    var source: [document_len_max]u8 = undefined;
    const len = smith.slice(&source);
    try expect_properties(source[0..len]);
}

const Memory = struct {
    storage: toml.Storage(document_len_max + follow.len),

    /// Memory whose bytes all are `byte`.
    fn filled(self: *Memory, byte: u8) toml.Memory {
        @memset(std.mem.asBytes(&self.storage), byte);
        return self.storage.memory();
    }
};

const Taken = struct { document: ?toml.Document, position: toml.Position };

fn parse(memory: toml.Memory, features: platform.CpuFeatures, seed: u64, source: []const u8) !Taken {
    var parser: toml.Parser = .init(memory, .{ .features = features, .seed = seed });
    const document = parser.parse(source) catch |reason| {
        // `Storage` holds each document of its length.
        try testing.expect(reason != error.NoSpaceLeft);
        return .{ .document = null, .position = parser.failure() };
    };
    return .{ .document = document, .position = .{ .line = 0, .column = 0 } };
}

/// Newlines after a document change no verdict, and move its end away from its last values.
const follow_len = 40;
const follow = "\n" ** follow_len;

fn expect_properties(source: []const u8) !void {
    var memories: struct { Memory, Memory } = undefined;
    const first = try parse(memories[0].filled(0), .none(), 0, source);
    const second = try parse(memories[1].filled(old_byte), platform.CpuFeatures.detect(), second_seed, source);
    try testing.expectEqual(first.position, second.position);
    try expect_same(first, second);
    const ends_in_part = std.mem.endsWith(u8, source, "\r") or std.mem.endsWith(u8, source, "\\");
    if (!ends_in_part) {
        var longer: [document_len_max + follow.len]u8 = undefined;
        const followed = try std.fmt.bufPrint(&longer, "{s}{s}", .{ source, follow });
        try expect_same(first, try parse(memories[1].filled(0), .none(), 1, followed));
    }
    const document = first.document orelse return;
    try expect_lookups(document.root());
    try expect_round_trip(document);
}

fn expect_same(first: Taken, second: Taken) !void {
    try testing.expectEqual(first.document == null, second.document == null);
    const document = first.document orelse return;
    try expect_equal_tables(document.root(), second.document.?.root());
}

fn expect_round_trip(document: toml.Document) !void {
    var bytes: [written_len_max]u8 = undefined;
    var storage: toml.Storage(written_len_max) = undefined;
    var writer: std.Io.Writer = .fixed(&bytes);
    try document_writer.write(&writer, document.root());
    var parser: toml.Parser = .init(storage.memory(), .{ .features = .none(), .seed = round_trip_seed });
    const again = try parser.parse(writer.buffered());
    try expect_equal_tables(document.root(), again.root());
}

fn expect_equal_tables(left: toml.Table, right: toml.Table) anyerror!void {
    var left_members = left.members();
    var right_members = right.members();
    while (left_members.next()) |member| {
        const other = right_members.next() orelse return error.TestUnexpectedResult;
        try testing.expectEqualStrings(member.key(), other.key());
        try expect_equal(member.value(), other.value());
    }
    try testing.expectEqual(null, right_members.next());
}

fn expect_equal_arrays(left: toml.Array, right: toml.Array) anyerror!void {
    var left_elements = left.elements();
    var right_elements = right.elements();
    while (left_elements.next()) |element| {
        try expect_equal(element, right_elements.next() orelse return error.TestUnexpectedResult);
    }
    try testing.expectEqual(null, right_elements.next());
}

fn expect_equal(left: toml.Value, right: toml.Value) anyerror!void {
    try testing.expectEqual(std.meta.activeTag(left), std.meta.activeTag(right));
    switch (left) {
        .table => |table| try expect_equal_tables(table, right.table),
        .array => |array| try expect_equal_arrays(array, right.array),
        .string => |string| try testing.expectEqualStrings(string, right.string),
        .float => |float| try expect_equal_floats(float, right.float),
        .integer => |integer| try testing.expectEqual(integer, right.integer),
        .boolean => |boolean| try testing.expectEqual(boolean, right.boolean),
        .offset_date_time => |moment| try testing.expectEqual(moment, right.offset_date_time),
        .local_date_time => |moment| try testing.expectEqual(moment, right.local_date_time),
        .local_date => |date| try testing.expectEqual(date, right.local_date),
        .local_time => |time| try testing.expectEqual(time, right.local_time),
    }
}

/// Two values that are no number are equal here, whatever their other bits.
fn expect_equal_floats(left: f64, right: f64) !void {
    try testing.expectEqual(std.math.signbit(left), std.math.signbit(right));
    if (std.math.isNan(left) and std.math.isNan(right)) return;
    try testing.expectEqual(left, right);
}

fn expect_lookups(table: toml.Table) anyerror!void {
    var members = table.members();
    while (members.next()) |member| {
        const found = table.get(member.key()) orelse return error.TestUnexpectedResult;
        try testing.expectEqual(member.node, found.node);
        switch (member.value()) {
            .table => |inner| try expect_lookups(inner),
            else => {},
        }
    }
    try testing.expectEqual(null, table.get("a key that no seed holds"));
}

/// The next text of the letters of `alphabet`, in the order of a counter whose first digit is its
/// first byte. False after the last one.
fn next_text(text: []u8, alphabet: []const u8) bool {
    for (text) |*letter| {
        const place = std.mem.indexOfScalar(u8, alphabet, letter.*).? + 1;
        letter.* = alphabet[place % alphabet.len];
        if (place < alphabet.len) return true;
    }
    return false;
}

test "each short text has the memory of its length, or breaks a rule" {
    const alphabet = "a=[]{},.\n";
    var nodes: [toml.node_count_max(7)]toml.Node = undefined;
    var slots: [toml.slot_count_max(7)]toml.Slot = undefined;
    for (0..7) |len| {
        var bytes: [7]u8 = @splat(alphabet[0]);
        const text = bytes[0..len];
        const memory: toml.Memory = .{ .nodes = nodes[0..toml.node_count_max(len)], .slots = &slots, .text = &.{} };
        var is_more = true;
        while (is_more) : (is_more = next_text(text, alphabet)) {
            var parser: toml.Parser = .init(memory, .{ .features = .none(), .seed = 0 });
            if (parser.parse(text)) |_| {} else |reason| try testing.expect(reason != error.NoSpaceLeft);
        }
    }
}

test "arrays that are never closed break a rule, and need no more memory" {
    const source = "a=" ++ "[" ** (document_len_max - 2);
    try expect_properties(source);
    var memory: Memory = undefined;
    var parser: toml.Parser = .init(memory.filled(0), .{ .features = .none(), .seed = 0 });
    try testing.expectError(error.UnterminatedArray, parser.parse(source));
    try testing.expectEqual(toml.Position{ .line = 1, .column = source.len + 1 }, parser.failure());
}

/// Pieces that a document is made of, so that a drawn text often holds a rule's edge.
const pieces = [_][]const u8{
    "a",    "b",    "c",        "k1",         "k2",      "a.b",   "a.b.c",                         "'q'",     "\"r\"",   "\"\\t\"",
    " = ",  "=",    " = 1\n",   " = 'v'\n",   " = {}\n", "[a]\n", "[b]\n",                         "[a.b]\n", "[[c]]\n", "[c.d]\n",
    "[",    "]",    "{",        "}",          ", ",      ".",     "\n",                            "\r\n",    " ",       "# text\n",
    "1",    "-2.5", "true",     "1979-05-27", "07:32",   "\"",    "'",                             "\"\"\"",  "\\",      "[[a.b]]\n",
    "0x1f", "1e5",  "\u{e9}\"", "_",          "\t",      "inf",   "key-longer-than-sixteen-bytes",
};

test "drawn documents have each property" {
    var generator: Generator = .init(0x746f6d6c);
    for (0..20_000) |_| {
        var source: [document_len_max]u8 = undefined;
        var writer: std.Io.Writer = .fixed(&source);
        for (0..@intCast(generator.between(1, 24))) |_| {
            try writer.writeAll(pieces[@intCast(generator.below(pieces.len))]);
        }
        try expect_properties(writer.buffered());
    }
}

test "drawn members and headers have each property" {
    var generator: Generator = .init(0x6b657973);
    var refused: usize = 0;
    for (0..2_000) |_| {
        var source: [document_len_max]u8 = undefined;
        var writer: std.Io.Writer = .fixed(&source);
        for (0..@intCast(generator.between(1, 60))) |_| {
            const name = generator.below(200);
            switch (generator.below(12)) {
                0 => try writer.print("[t{d}]\n", .{name}),
                1 => try writer.print("[[u{d}]]\n", .{name % 4}),
                2 => try writer.print("t{d}.x{d} = 1\n", .{ name % 8, name }),
                else => try writer.print("k{d} = {d}\n", .{ name, name }),
            }
        }
        const source_text = writer.buffered();
        try expect_properties(source_text);
        var memory: Memory = undefined;
        refused += @intFromBool((try parse(memory.filled(0), .none(), 0, source_text)).document == null);
    }
    // Both verdicts must come up, or the draw tests nothing.
    try testing.expect(refused > 100 and refused < 1_900);
}
