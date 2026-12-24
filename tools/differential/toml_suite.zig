//! Runs stdx's TOML parser over toml-test, the test suite of the TOML project (decision 105).
//!
//! The suite's list `files-toml-1.1.0` names the documents of TOML 1.1.0. The parser must refuse each
//! one under `invalid/`. It must take each one under `valid/`, and give the values of the JSON file
//! beside it, where each value is an object of its `type` and its `value`.
//!
//! Usage: `toml_suite <directory of the suite's tests>`. It names each document that fails, and exits
//! 1 when one does.

const std = @import("std");
const toml = @import("toml");
const json = std.json;

const document_len_max = 1 << 20;
const list_name = "files-toml-1.1.0";

/// The documents of the list at the commit that build.zig.zon pins, so that none goes unread.
const valid_count = 218;
const invalid_count = 502;

var storage: toml.Storage(document_len_max) = undefined;

const Counts = struct { valid: usize = 0, invalid: usize = 0, failed: usize = 0 };

pub fn main(init: std.process.Init) !void {
    const arguments = try init.minimal.args.toSlice(init.arena.allocator());
    if (arguments.len != 2) return error.TestUsage;
    var suite: Suite = .{ .io = init.io, .arena = init.arena.allocator(), .directory = try std.Io.Dir.cwd().openDir(init.io, arguments[1], .{}) };
    const list = try suite.read(list_name);
    var lines = std.mem.tokenizeAny(u8, list, "\r\n");
    while (lines.next()) |name| {
        if (std.mem.endsWith(u8, name, ".toml")) try suite.check(name);
    }
    std.debug.print("toml-test: {d} valid and {d} invalid documents, {d} failed\n", .{ suite.counts.valid, suite.counts.invalid, suite.counts.failed });
    if (suite.counts.failed > 0 or suite.counts.valid != valid_count or suite.counts.invalid != invalid_count) std.process.exit(1);
}

const Suite = struct {
    io: std.Io,
    arena: std.mem.Allocator,
    directory: std.Io.Dir,
    counts: Counts = .{},

    fn read(self: *Suite, name: []const u8) ![]const u8 {
        return self.directory.readFileAlloc(self.io, name, self.arena, .limited(document_len_max));
    }

    fn check(self: *Suite, name: []const u8) !void {
        var parser: toml.Parser = .init(storage.memory(), .{ .features = .none(), .seed = 0 });
        const result = parser.parse(try self.read(name));
        if (std.mem.startsWith(u8, name, "invalid/")) {
            self.counts.invalid += 1;
            if (result) |_| self.fail(name, "taken, and must be refused") else |_| {}
            return;
        }
        self.counts.valid += 1;
        const document = result catch |reason| {
            std.debug.print("{s}: {t} at {any}\n", .{ name, reason, parser.failure() });
            self.counts.failed += 1;
            return;
        };
        const stem = name[0 .. name.len - ".toml".len];
        const expected_text = try self.read(try std.mem.concat(self.arena, u8, &.{ stem, ".json" }));
        const expected = try json.parseFromSliceLeaky(json.Value, self.arena, expected_text, .{});
        if (!equal_table(document.root(), expected.object)) self.fail(name, "has other values");
    }

    fn fail(self: *Suite, name: []const u8, what: []const u8) void {
        self.counts.failed += 1;
        std.debug.print("{s}: {s}\n", .{ name, what });
    }
};

fn equal_table(table: toml.Table, expected: json.ObjectMap) bool {
    var members = table.members();
    var count: usize = 0;
    while (members.next()) |member| : (count += 1) {
        const value = expected.get(member.key()) orelse return false;
        const found = table.get(member.key()) orelse return false;
        if (found.node != member.node or !equal(member.value(), value)) return false;
    }
    return count == expected.count();
}

fn equal_array(array: toml.Array, expected: []const json.Value) bool {
    var elements = array.elements();
    for (expected) |value| {
        if (!equal(elements.next() orelse return false, value)) return false;
    }
    return elements.next() == null;
}

fn equal(value: toml.Value, expected: json.Value) bool {
    switch (value) {
        .table => |table| return expected == .object and equal_table(table, expected.object),
        .array => |array| return expected == .array and equal_array(array, expected.array.items),
        else => {},
    }
    if (expected != .object) return false;
    const kind = expected.object.get("type") orelse return false;
    const text = expected.object.get("value") orelse return false;
    if (!std.mem.eql(u8, kind.string, type_name(value))) return false;
    return equal_scalar(value, text.string);
}

fn type_name(value: toml.Value) []const u8 {
    return switch (value) {
        .string => "string",
        .integer => "integer",
        .float => "float",
        .boolean => "bool",
        .offset_date_time => "datetime",
        .local_date_time => "datetime-local",
        .local_date => "date-local",
        .local_time => "time-local",
        .array, .table => unreachable,
    };
}

fn equal_scalar(value: toml.Value, text: []const u8) bool {
    switch (value) {
        .string => |string| return std.mem.eql(u8, string, text),
        .integer => |integer| return integer == std.fmt.parseInt(i64, text, 10) catch return false,
        .boolean => |boolean| return std.mem.eql(u8, text, if (boolean) "true" else "false"),
        .float => |float| {
            const expected = std.fmt.parseFloat(f64, text) catch return false;
            return float == expected or (std.math.isNan(float) and std.math.isNan(expected));
        },
        else => return equal_date_time(value, text),
    }
}

/// The suite writes a date or a time as TOML does, so the parser reads that text too.
fn equal_date_time(value: toml.Value, text: []const u8) bool {
    var small: toml.Storage(128) = undefined;
    var buffer: [128]u8 = undefined;
    const source = std.fmt.bufPrint(&buffer, "time = {s}", .{text}) catch return false;
    var parser: toml.Parser = .init(small.memory(), .{ .features = .none(), .seed = 0 });
    const document = parser.parse(source) catch return false;
    return std.meta.eql(document.root().get("time").?.value(), value);
}
