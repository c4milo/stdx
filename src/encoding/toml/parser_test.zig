//! Tests of whole documents: what each rule takes, what it refuses, and where.

const std = @import("std");
const toml = @import("toml.zig");
const testing = std.testing;

const document_len = 4096;

const Fixture = struct {
    storage: toml.Storage(document_len) = undefined,
    parser: toml.Parser = undefined,

    fn parse(self: *Fixture, source: []const u8) toml.Error!toml.Document {
        self.parser = .init(self.storage.memory(), .{ .features = .none(), .seed = 1 });
        return self.parser.parse(source);
    }
};

test "a document of each kind of value" {
    var fixture: Fixture = .{};
    const document = try fixture.parse(
        \\title = "TOML" # a comment
        \\count = 3
        \\ratio = 2.5
        \\on = true
        \\[owner.home]
        \\born = 1979-05-27 07:32:00-08:00
        \\ports = [ 8000, 8001, [ "a" ], ]
        \\point = { x = 1, y.z = 2 }
    );
    const root = document.root();
    try testing.expectEqualStrings("TOML", root.get("title").?.value().string);
    try testing.expectEqual(3, root.get("count").?.value().integer);
    try testing.expectEqual(2.5, root.get("ratio").?.value().float);
    try testing.expect(root.get("on").?.value().boolean);
    try testing.expectEqual(null, root.get("owner.home"));
    const home = root.get("owner").?.value().table.get("home").?.value().table;
    try testing.expectEqual(-480, home.get("born").?.value().offset_date_time.offset_minutes);
    var ports = home.get("ports").?.value().array.elements();
    try testing.expectEqual(8000, ports.next().?.integer);
    try testing.expectEqual(8001, ports.next().?.integer);
    var inner = ports.next().?.array.elements();
    try testing.expectEqualStrings("a", inner.next().?.string);
    try testing.expectEqual(null, inner.next());
    try testing.expectEqual(null, ports.next());
    const point = home.get("point").?.value().table;
    try testing.expectEqual(2, point.get("y").?.value().table.get("z").?.value().integer);
}

fn expect_string(source: []const u8, expected: []const u8) !void {
    var fixture: Fixture = .{};
    const document = try fixture.parse(source);
    try testing.expectEqualStrings(expected, document.root().get("a").?.value().string);
}

test "strings of each form, with their escapes" {
    try expect_string("a = \"\"", "");
    try expect_string("a = ''", "");
    try expect_string("a = \"\"\"\"\"\"", "");
    try expect_string("a = 'C:\\n'", "C:\\n");
    try expect_string("a = \"\tb\"", "\tb");
    try expect_string("a = \"\\b\\t\\n\\f\\r\\e\\\"\\\\\"", "\x08\t\n\x0C\r\x1B\"\\");
    try expect_string("a = \"\\x41\\u00e9\\U0001F600z\"", "A\u{e9}\u{1F600}z");
    try expect_string("a = \"\"\"\nb\nc\"\"\"", "b\nc");
    try expect_string("a = '''\r\nb\r\nc'''", "b\r\nc");
    try expect_string("a = \"\"\"\n\nb\"\"\"", "\nb");
    try expect_string("a = \"\"\"b\\  \t\r\n \n\t c\"\"\"", "bc");
    try expect_string("a = \"\"\"b\\\n\"\"\"", "b");
    try expect_string("a = \"\"\"b\"\"c\"\"\"\"\"", "b\"\"c\"\"");
    try expect_string("a = '''''b''''", "''b'");
    try expect_string("a = \"a string of more than one block of bytes, \\u0021\"", "a string of more than one block of bytes, !");
}

test "keys of each form name one member" {
    var fixture: Fixture = .{};
    const document = try fixture.parse(
        \\"b c" . 'd"' = 1
        \\"" = 2
        \\1.2 = 3
        \\"\u006bey" = 4
        \\a-bare_key-of-more-than-16-bytes=5
        \\sixteen-letters- = 6
    );
    const root = document.root();
    try testing.expectEqual(1, root.get("b c").?.value().table.get("d\"").?.value().integer);
    try testing.expectEqual(2, root.get("").?.value().integer);
    try testing.expectEqual(3, root.get("1").?.value().table.get("2").?.value().integer);
    try testing.expectEqual(4, root.get("key").?.value().integer);
    try testing.expectEqual(5, root.get("a-bare_key-of-more-than-16-bytes").?.value().integer);
    try testing.expectEqual(6, root.get("sixteen-letters-").?.value().integer);
}

test "spaces and tabs may stand around a key, its equals sign and its value" {
    var fixture: Fixture = .{};
    const lines = [_][]const u8{ "a=1", "a =1", "a= 1", "a =  1", "a =\t1", "a  = 1", "\ta\t=\t1\t", "a-key-of-sixteen =  1" };
    for (lines) |line| {
        // Text after the line, so that the parser may read it a block at a time.
        for ([_][]const u8{ "", "\n# a comment that is longer than one block" }) |after| {
            var source: [128]u8 = undefined;
            const document = try fixture.parse(try std.fmt.bufPrint(&source, "{s}{s}", .{ line, after }));
            var members = document.root().members();
            try testing.expectEqual(1, members.next().?.value().integer);
        }
    }
}

test "an array of tables takes a table for each header, and headers under it go to its last" {
    var fixture: Fixture = .{};
    const document = try fixture.parse(
        \\[[fruit]]
        \\name = "apple"
        \\[fruit.shape]
        \\round = true
        \\[[fruit]]
        \\[[fruit.kind]]
        \\[[fruit.kind]]
    );
    var fruits = document.root().get("fruit").?.value().array.elements();
    const apple = fruits.next().?.table;
    try testing.expect(apple.get("shape").?.value().table.get("round").?.value().boolean);
    const second = fruits.next().?.table;
    try testing.expectEqual(null, second.get("name"));
    var kinds = second.get("kind").?.value().array.elements();
    try testing.expect(kinds.next().?.table.is_empty());
    try testing.expect(kinds.next().?.table.is_empty());
    try testing.expectEqual(null, kinds.next());
    try testing.expectEqual(null, fruits.next());
}

test "a header may define a table that a longer header named first" {
    var fixture: Fixture = .{};
    const document = try fixture.parse("[a.b]\nc = 1\n[a]\nd = 2\n[a.e]\n");
    const a = document.root().get("a").?.value().table;
    try testing.expectEqual(1, a.get("b").?.value().table.get("c").?.value().integer);
    try testing.expectEqual(2, a.get("d").?.value().integer);
    try testing.expect(a.get("e").?.value().table.is_empty());
}

test "a document may start with a byte order mark, and be empty" {
    var fixture: Fixture = .{};
    for ([_][]const u8{ "", "\u{FEFF}", "\u{FEFF}# text" }) |source| {
        const document = try fixture.parse(source);
        try testing.expect(document.root().is_empty());
    }
    const document = try fixture.parse("\u{FEFF}a = 1");
    try testing.expectEqual(1, document.root().get("a").?.value().integer);
}

test "a position names the place of a value" {
    var fixture: Fixture = .{};
    const document = try fixture.parse("a = 1\n  b = 'c'\n[d]\n");
    const root = document.root();
    try testing.expectEqual(toml.Position{ .line = 1, .column = 5 }, root.get("a").?.position());
    try testing.expectEqual(toml.Position{ .line = 2, .column = 7 }, root.get("b").?.position());
    try testing.expectEqual(toml.Position{ .line = 3, .column = 2 }, root.get("d").?.position());
}

test "after an array or a table under a dotted key, the inline table goes on" {
    var fixture: Fixture = .{};
    for ([_][]const u8{ "a = {b.c.d = [1], e = 2}", "a = {b.c.d = {}, e = 2}", "a = {b.c = {d = {}}, e = 2}" }) |source| {
        const document = try fixture.parse(source);
        const table = document.root().get("a").?.value().table;
        try testing.expectEqual(2, table.get("e").?.value().integer);
        try testing.expectEqual(null, table.get("d"));
    }
}

test "arrays hold each other as deep as a document can" {
    const name = "a = ";
    const depth = (document_len - name.len) / 2;
    var fixture: Fixture = .{};
    const document = try fixture.parse(name ++ "[" ** depth ++ "]" ** depth);
    var value = document.root().get("a").?.value();
    for (1..depth) |_| {
        var elements = value.array.elements();
        value = elements.next().?;
    }
    try testing.expect(value.array.is_empty());
}

test "memory that is too small for a document refuses it, and the exact memory takes it" {
    var nodes: [4]toml.Node = undefined;
    var slots: [16]toml.Slot = undefined;
    var text: [2]u8 = undefined;
    const memory: toml.Memory = .{ .nodes = &nodes, .slots = &slots, .text = &text };
    var parser: toml.Parser = .init(memory, .{ .features = .none(), .seed = 0 });
    _ = try parser.parse("a = 1\nb = 2\nc = 3");
    try testing.expectError(error.NoSpaceLeft, parser.parse("a = 1\nb = 2\nc = [3]"));
    _ = try parser.parse("a = \"\\n\\t\"");
    try testing.expectError(error.NoSpaceLeft, parser.parse("a = \"\\n\\t\\n\""));
}

/// Writes a table of `count` members, one on each line.
fn write_members(buffer: []u8, count: usize) ![]const u8 {
    var writer: std.Io.Writer = .fixed(buffer);
    for (0..count) |number| try writer.print("k{d} = {d}\n", .{ number, number });
    return writer.buffered();
}

test "an index takes three keys for four slots, and refuses the next key at its place" {
    const key_count = 12;
    for ([_]usize{ 16, 64 }) |slot_count| {
        var nodes: [64]toml.Node = undefined;
        var slots: [64]toml.Slot = undefined;
        var parser: toml.Parser = .init(.{ .nodes = &nodes, .slots = slots[0..slot_count], .text = &.{} }, .{ .features = .none(), .seed = 0 });
        const fitting = key_count * slot_count / 16;
        var source: [512]u8 = undefined;
        const document = try parser.parse(try write_members(&source, fitting));
        for (0..fitting) |number| {
            var key: [8]u8 = undefined;
            const member = document.root().get(try std.fmt.bufPrint(&key, "k{d}", .{number}));
            try testing.expectEqual(@as(i64, @intCast(number)), member.?.value().integer);
        }
        try testing.expectError(error.NoSpaceLeft, parser.parse(try write_members(&source, fitting + 1)));
        try testing.expectEqual(toml.Position{ .line = fitting + 1, .column = 1 }, parser.failure());
    }
}

test "an index that is too small refuses a document" {
    var nodes: [64]toml.Node = undefined;
    var slots: [16]toml.Slot = undefined;
    var parser: toml.Parser = .init(.{ .nodes = &nodes, .slots = &slots, .text = &.{} }, .{ .features = .none(), .seed = 0 });
    var source: [512]u8 = undefined;
    try testing.expectError(error.NoSpaceLeft, parser.parse(try write_members(&source, 40)));
    // A table that needs no index takes no slot.
    const document = try parser.parse("a = 1");
    try testing.expectEqual(1, document.root().get("a").?.value().integer);
}

test "a fraction keeps nine digits, and a time may leave its seconds out" {
    var fixture: Fixture = .{};
    const document = try fixture.parse("a = 07:32:59.1234567899\nb = 07:32\nc = 07:32:60.5\nd = 2024-02-29 23:59:59z");
    const root = document.root();
    try testing.expectEqual(toml.Time{ .hour = 7, .minute = 32, .second = 59, .nanosecond = 123_456_789 }, root.get("a").?.value().local_time);
    try testing.expectEqual(toml.Time{ .hour = 7, .minute = 32 }, root.get("b").?.value().local_time);
    try testing.expectEqual(toml.Time{ .hour = 7, .minute = 32, .second = 60, .nanosecond = 500_000_000 }, root.get("c").?.value().local_time);
    const leap = root.get("d").?.value().offset_date_time;
    try testing.expectEqual(toml.Date{ .year = 2024, .month = 2, .day = 29 }, leap.date);
    try testing.expectEqual(0, leap.offset_minutes);
}
