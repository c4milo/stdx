//! Runs stdx's XML parser over the XML Conformance Test Suite of the W3C (decision 109).
//!
//! The suite's index is an XML document, which the parser under test reads. For each test, the tool gives the
//! document to the parser whole, and again in pieces of 1 byte and of 7. The three runs must give the same
//! events or the same refusal at the same place. Then:
//!
//! - The parser must refuse a document that is not well-formed. The suite says which ones it knows to be so only
//!   from an external entity, and the parser reads none: it may take those.
//! - It must take each valid document, and each one that is well-formed and invalid, since it does not validate.
//!   When the suite holds the document in canonical form, the parser's events must give that form.
//! - The suite asks for nothing where a document holds an error that a processor may pass.
//!
//! It passes over the tests of editions of XML 1.0 before the fifth, whose rules for names differ.
//!
//! Usage: `xml_suite <the suite's index> <its folder>`. It names each document that fails, and exits 1 when one
//! does or when a count differs from `expected_counts`.

const std = @import("std");
const xml = @import("xml");
const canonical = @import("xml_suite_canonical.zig");

const file_len_max = 1 << 22;
const edition = "5";

/// The tests of each kind at the version that build.zig.zon pins, so that none goes unread.
const expected_counts: Counts = .{ .refused = 1091, .taken = 1028, .canonical = 278, .external = 88, .encoding = 33, .optional = 32, .edition = 313 };

const Counts = struct {
    refused: usize = 0,
    taken: usize = 0,
    canonical: usize = 0,
    /// Not well-formed because of an external entity alone.
    external: usize = 0,
    /// In an encoding other than UTF-8 and UTF-16, which are the two that XML §4.3.3 asks for.
    encoding: usize = 0,
    optional: usize = 0,
    edition: usize = 0,
};

/// Tests whose fault stands in an external entity, though the index says that they read none.
const external_faults = [_][]const u8{
    "ibm-1-1-not-wf-P77-ibm77n13.xml", "ibm-1-1-not-wf-P77-ibm77n14.xml", "ibm-1-1-not-wf-P77-ibm77n15.xml",
};

var storage: xml.Storage(.{}) = undefined;
var failed: usize = 0;

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const arguments = try init.minimal.args.toSlice(arena);
    if (arguments.len != 3) return error.TestUsage;
    const cwd = std.Io.Dir.cwd();
    var suite: Suite = .{ .io = init.io, .arena = arena, .directory = try cwd.openDir(init.io, arguments[2], .{}) };
    const index = try cwd.readFileAlloc(init.io, arguments[1], arena, .limited(file_len_max));
    try suite.run(index);
    std.debug.print("XML conformance: {any}, {d} failed\n", .{ suite.counts, failed });
    if (failed > 0 or !std.meta.eql(suite.counts, expected_counts)) std.process.exit(1);
}

const Test = struct {
    id: []const u8,
    kind: []const u8,
    path: []const u8,
    output: ?[]const u8,
    reads_external: bool,
    has_namespaces: bool,
    has_edition: bool,
};

const Suite = struct {
    io: std.Io,
    arena: std.mem.Allocator,
    directory: std.Io.Dir,
    counts: Counts = .{},

    /// Reads the index, whose `xml:base` attributes name the folder of the tests inside an element.
    fn run(self: *Suite, index: []const u8) !void {
        const index_storage = try self.arena.create(xml.Storage(.{}));
        var parser: xml.Parser = .init(index_storage.memory(), .{ .features = .none() });
        parser.set_input(index);
        var bases: [16][]const u8 = undefined;
        while (try parser.next()) |event| {
            const tag = if (event == .start_element) event.start_element else continue;
            const depth = parser.depth();
            const outer = if (depth > 1) bases[depth - 2] else "";
            const base = tag.attribute(xml.constants.xml_namespace, "base") orelse "";
            bases[depth - 1] = try std.mem.concat(self.arena, u8, &.{ outer, base });
            if (tag.name.is("", "TEST")) try self.check(try self.read_test(tag, bases[depth - 1]));
        }
    }

    fn read_test(self: *Suite, tag: xml.StartElement, base: []const u8) !Test {
        const entities = tag.attribute("", "ENTITIES") orelse "none";
        const editions = tag.attribute("", "EDITION") orelse edition;
        const output = tag.attribute("", "OUTPUT");
        const id = tag.attribute("", "ID").?;
        return .{
            .id = try self.arena.dupe(u8, id),
            .kind = try self.arena.dupe(u8, tag.attribute("", "TYPE").?),
            .path = try std.mem.concat(self.arena, u8, &.{ base, tag.attribute("", "URI").? }),
            .output = if (output) |path| try std.mem.concat(self.arena, u8, &.{ base, path }) else null,
            .reads_external = !std.mem.eql(u8, entities, "none") or is_external(id),
            .has_namespaces = !std.mem.eql(u8, tag.attribute("", "NAMESPACE") orelse "yes", "no"),
            .has_edition = std.mem.indexOf(u8, editions, edition) != null,
        };
    }

    fn read(self: *Suite, path: []const u8) ![]const u8 {
        return self.directory.readFileAlloc(self.io, path, self.arena, .limited(file_len_max));
    }

    fn check(self: *Suite, one: Test) !void {
        if (!one.has_edition) {
            self.counts.edition += 1;
            return;
        }
        const document = try self.read(one.path);
        const result = try self.parse(one, document, null);
        for ([_]usize{ 1, 7 }) |piece_len| {
            const other = try self.parse(one, document, piece_len);
            if (!result.eql(&other)) fail(one, "differs in pieces", &other);
        }
        try self.judge(one, &result);
    }

    fn judge(self: *Suite, one: Test, result: *const canonical.Result) !void {
        const is_wrong = std.mem.eql(u8, one.kind, "not-wf");
        if (std.mem.eql(u8, one.kind, "error")) {
            self.counts.optional += 1;
        } else if (is_refused_for_encoding(result)) {
            self.counts.encoding += 1;
        } else if (is_wrong and result.refused == null) {
            if (one.reads_external) self.counts.external += 1 else fail(one, "taken, and must be refused", result);
        } else if (is_wrong) {
            self.counts.refused += 1;
        } else if (result.refused != null) {
            fail(one, "refused, and must be taken", result);
        } else {
            self.counts.taken += 1;
            try self.compare(one, result);
        }
    }

    /// Holds the events to the document in canonical form. One that names an unread entity has another form.
    fn compare(self: *Suite, one: Test, result: *const canonical.Result) !void {
        const path = one.output orelse return;
        if (result.has_skipped or one.reads_external) return;
        self.counts.canonical += 1;
        const expected = try canonical.without_doctype(self.arena, try self.read(path));
        if (!std.mem.eql(u8, expected, result.text)) fail(one, "has another canonical form", result);
    }

    /// Reads a document whole, or in pieces of `piece_len`.
    fn parse(self: *Suite, one: Test, document: []const u8, piece_len: ?usize) !canonical.Result {
        var parser: xml.Parser = .init(storage.memory(), .{ .features = .none(), .namespaces = one.has_namespaces });
        var writer: canonical.Writer = .{ .arena = self.arena };
        var left = document;
        if (piece_len == null) parser.set_input(document);
        while (parser.next() catch |reason| return writer.result(reason, parser.position())) |event| {
            if (event != .needs_input) {
                try writer.add(event);
            } else if (left.len == 0) {
                parser.end_input();
            } else {
                left = left[parser.feed(left[0..@min(piece_len.?, left.len)])..];
            }
        }
        return writer.result(null, parser.position());
    }
};

fn is_external(id: []const u8) bool {
    for (external_faults) |external| {
        if (std.mem.eql(u8, id, external)) return true;
    }
    return false;
}

fn is_refused_for_encoding(result: *const canonical.Result) bool {
    const reason = result.refused orelse return false;
    return reason == error.UnsupportedEncoding;
}

fn fail(one: Test, what: []const u8, result: *const canonical.Result) void {
    failed += 1;
    std.debug.print("{s} ({s}): {s}: {?t} at {d}:{d} {s}\n", .{ one.path, one.id, what, result.refused, result.position.line, result.position.column, result.text[0..@min(result.text.len, 200)] });
}
