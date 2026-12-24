//! Reads the text of a page when the program compiles, and gives its parts: the text that never
//! changes, the values and the sections. It puts each file that the page names in its place, and
//! joins the texts that then lie beside each other, so a page writes each run of text with one copy.
//!
//! The syntax is a subset of Mustache (docs of `template.zig`).
const std = @import("std");
const constants = @import("constants.zig");

/// A file that a page can hold, by the name that `{{>name}}` gives.
pub const File = struct { name: []const u8, source: []const u8 };

pub const Part = union(enum) {
    text: []const u8,
    /// The name of a value, or `.` for the item of the section.
    value: []const u8,
    /// A value that can start an address. The parser gives `.value`, and `page_context.zig` this.
    url_value: []const u8,
    section: Section,
};

pub const Section = struct {
    name: []const u8,
    /// `{{^name}}`: the parts are for a value that is missing, false or empty.
    inverted: bool,
    parts: []const Part,
};

const open = "{{";
const close = "}}";
const blank = " \t";

/// Why a page does not compile. The parser runs at comptime alone, where a caller turns the message
/// into a compile error.
pub const Refusal = struct {
    message: []const u8 = "",

    pub fn refuse(comptime refusal: *Refusal, comptime message: []const u8) error{Refused} {
        refusal.message = message;
        return refused;
    }

    /// The author of a page made a mistake. No input of a running program reaches it, and no RFC
    /// states it.
    const refused = error.Refused;
};

/// The parts of `source`, with each file of `files` that it names in its place.
pub fn parse(comptime source: []const u8, comptime files: []const File, comptime refusal: *Refusal) error{Refused}![]const Part {
    var parser: Parser = .{ .files = files, .refusal = refusal };
    return parser.parse_file(source, 0);
}

const Parser = struct {
    files: []const File,
    refusal: *Refusal,
    section_depth: usize = 0,

    fn parse_file(comptime parser: *Parser, comptime source: []const u8, comptime depth: usize) error{Refused}![]const Part {
        if (depth == constants.file_depth_max) return parser.refusal.refuse("the files hold each other too deep, or a file holds itself");
        var cursor: Cursor = .{ .source = source };
        return parser.parse_parts(&cursor, null, depth);
    }

    /// The parts up to the end of `section`, or to the end of the file where it is null.
    fn parse_parts(comptime parser: *Parser, comptime cursor: *Cursor, comptime section: ?[]const u8, comptime depth: usize) error{Refused}![]const Part {
        var parts: []const Part = &.{};
        while (try cursor.next(parser.refusal)) |found| {
            parts = join(parts, &.{.{ .text = found.text }});
            switch (found.kind) {
                .comment => {},
                .value => parts = parts ++ [_]Part{.{ .value = found.name }},
                .file => parts = join(parts, try parser.parse_file(try parser.source_of(found.name), depth + 1)),
                .section, .inverted_section => parts = parts ++ [_]Part{.{ .section = try parser.parse_section(cursor, found, depth) }},
                .section_end => {
                    const name = section orelse return parser.refusal.refuse("{{/" ++ found.name ++ "}} ends no section");
                    if (!std.mem.eql(u8, name, found.name)) return parser.refusal.refuse("{{/" ++ found.name ++ "}} is inside the section " ++ name);
                    return parts;
                },
            }
        }
        if (section) |name| return parser.refusal.refuse("the section " ++ name ++ " has no {{/" ++ name ++ "}}");
        return join(parts, &.{.{ .text = cursor.rest() }});
    }

    fn parse_section(comptime parser: *Parser, comptime cursor: *Cursor, comptime found: Tag, comptime depth: usize) error{Refused}!Section {
        if (parser.section_depth == constants.section_depth_max) return parser.refusal.refuse("the sections hold each other too deep");
        parser.section_depth += 1;
        const parts = try parser.parse_parts(cursor, found.name, depth);
        parser.section_depth -= 1;
        return .{ .name = found.name, .inverted = found.kind == .inverted_section, .parts = parts };
    }

    fn source_of(comptime parser: *Parser, comptime name: []const u8) error{Refused}![]const u8 {
        for (parser.files) |file| {
            if (std.mem.eql(u8, file.name, name)) return file.source;
        }
        return parser.refusal.refuse("the page names a file that it was not given: " ++ name);
    }
};

/// `parts` and then `more`, with one text where a text follows a text.
fn join(comptime parts: []const Part, comptime more: []const Part) []const Part {
    if (more.len == 0) return parts;
    if (more[0] != .text) return parts ++ more;
    if (more[0].text.len == 0) return join(parts, more[1..]);
    if (parts.len == 0 or parts[parts.len - 1] != .text) return parts ++ more;
    const text = parts[parts.len - 1].text ++ more[0].text;
    return parts[0 .. parts.len - 1] ++ [_]Part{.{ .text = text }} ++ more[1..];
}

const TagKind = enum { value, section, inverted_section, section_end, file, comment };

/// A tag, and the text between the tag before it and this one.
const Tag = struct { text: []const u8, kind: TagKind, name: []const u8 };

const Cursor = struct {
    source: []const u8,
    position: usize = 0,

    fn rest(cursor: *const Cursor) []const u8 {
        return cursor.source[cursor.position..];
    }

    /// The next tag, or null where only text is left.
    fn next(comptime cursor: *Cursor, comptime refusal: *Refusal) error{Refused}!?Tag {
        const source = cursor.source;
        const start = std.mem.indexOfPos(u8, source, cursor.position, open) orelse return null;
        const inside = start + open.len;
        const end = std.mem.indexOfPos(u8, source, inside, close) orelse return refusal.refuse("a tag has no }}: " ++ first_line(source[start..]));
        const kind, const name = try read_tag(source[inside..end], refusal);
        var text_end = start;
        var after = end + close.len;
        if (kind != .value) {
            if (line_around(source, start, after)) |line| {
                text_end = line.start;
                after = line.end;
            }
        }
        const text = source[cursor.position..text_end];
        cursor.position = after;
        return .{ .text = text, .kind = kind, .name = name };
    }
};

fn read_tag(comptime inside: []const u8, comptime refusal: *Refusal) error{Refused}!struct { TagKind, []const u8 } {
    if (inside.len == 0) return refusal.refuse("a tag has no name");
    const kind: TagKind = switch (inside[0]) {
        '#' => .section,
        '^' => .inverted_section,
        '/' => .section_end,
        '>' => .file,
        '!' => return .{ .comment, "" },
        '{', '&' => return refusal.refuse("a value is always escaped: {{" ++ inside ++ "}}. A type with `write_html` writes HTML"),
        '=', '<', '$' => return refusal.refuse("a tag that is not supported: {{" ++ inside ++ "}}"),
        else => .value,
    };
    const name = std.mem.trim(u8, if (kind == .value) inside else inside[1..], blank);
    if (name.len == 0) return refusal.refuse("a tag has no name");
    if (std.mem.indexOfAny(u8, name, " \t\r\n{}") != null) return refusal.refuse("a name has a space or a brace: " ++ first_line(name));
    return .{ kind, name };
}

pub fn first_line(text: []const u8) []const u8 {
    return text[0 .. std.mem.indexOfAny(u8, text, "\r\n") orelse text.len];
}

/// The line of the tag at `start..end`, its line end included, where the line holds that tag alone.
/// Such a line writes nothing, as Mustache's "standalone" tags do.
fn line_around(source: []const u8, start: usize, end: usize) ?struct { start: usize, end: usize } {
    const before = std.mem.trimEnd(u8, source[0..start], blank);
    if (before.len > 0 and before[before.len - 1] != '\n') return null;
    const after = std.mem.trimStart(u8, source[end..], blank);
    const after_start = source.len - after.len;
    if (after.len == 0) return .{ .start = before.len, .end = source.len };
    for ([_][]const u8{ "\n", "\r\n" }) |line_end| {
        if (std.mem.startsWith(u8, after, line_end)) return .{ .start = before.len, .end = after_start + line_end.len };
    }
    return null;
}

const testing = std.testing;

/// `parts` as one text, where a value is `<name>`, a section `#name[...]` and an inverted one
/// `^name[...]`.
fn describe(comptime parts: []const Part) []const u8 {
    var text: []const u8 = "";
    for (parts) |part| {
        text = text ++ switch (part) {
            .text => |held| "'" ++ held ++ "'",
            .value, .url_value => |name| "<" ++ name ++ ">",
            .section => |section| (if (section.inverted) "^" else "#") ++ section.name ++ "[" ++ describe(section.parts) ++ "]",
        };
    }
    return text;
}

const test_files = [_]File{
    .{ .name = "head", .source = "<head>{{title}}</head>\n" },
    .{ .name = "text", .source = "b{{>end}}" },
    .{ .name = "end", .source = "c" },
    .{ .name = "itself", .source = "{{>itself}}" },
    .{ .name = "open", .source = "{{#a}}" },
};

fn expect_parts(expected: []const u8, comptime source: []const u8) !void {
    const found = comptime found: {
        @setEvalBranchQuota(constants.compile_branches_max);
        var refusal: Refusal = .{};
        const parts = parse(source, &test_files, &refusal) catch break :found "refused: " ++ refusal.message;
        break :found describe(parts);
    };
    try testing.expectEqualStrings(expected, found);
}

test "a page has texts, values and sections" {
    try expect_parts("", "");
    try expect_parts("'a'", "a");
    try expect_parts("'a'<b>'c'<d>", "a{{b}}c{{ d }}");
    try expect_parts("#a['x'<.>^b['y']]'z'", "{{#a}}x{{.}}{{^b}}y{{/b}}{{/a}}z");
    try expect_parts("<a.b>", "{{a.b}}");
}

test "the sections of a page can be more than those that hold each other" {
    const count = constants.section_depth_max + 1;
    try expect_parts("#a[]" ** count, "{{#a}}{{/a}}" ** count);
}

test "a file and a comment leave one text with what surrounds them" {
    try expect_parts("'abcd'", "a{{>text}}{{! a note }}d");
    try expect_parts("'<head>'<title>'</head>\nx'", "  {{>head}}\nx");
}

test "a tag alone on its line takes the line with it" {
    try expect_parts("'a\n'#b['  c\n']'d'", "a\n  {{#b}}\n  c\n  {{/b}}\t\nd");
    try expect_parts("'a\r\n'#b['c\r\n']", "a\r\n{{#b}}\r\nc\r\n{{/b}}");
    try expect_parts("'a\n  '<b>'\nc'", "a\n  {{b}}\nc");
    try expect_parts("'  '#b['c']'\n'", "  {{#b}}c{{/b}}\n");
    try expect_parts("'x '#b['\n']", "x {{#b}}\n{{/b}}");
}

test "each mistake has its message" {
    try expect_parts("refused: a tag has no }}: {{a", "x{{a\nb");
    try expect_parts("refused: a tag has no name", "{{}}");
    try expect_parts("refused: a tag has no name", "{{# }}");
    try expect_parts("refused: a name has a space or a brace: a b", "{{a b}}");
    try expect_parts("refused: a value is always escaped: {{{a}}. A type with `write_html` writes HTML", "{{{a}}}");
    try expect_parts("refused: a value is always escaped: {{&a}}. A type with `write_html` writes HTML", "{{&a}}");
    try expect_parts("refused: a tag that is not supported: {{=a}}", "{{=a}}");
    try expect_parts("refused: {{/a}} ends no section", "{{/a}}");
    try expect_parts("refused: {{/b}} is inside the section a", "{{#a}}{{/b}}{{/a}}");
    try expect_parts("refused: the section a has no {{/a}}", "{{#a}}");
    try expect_parts("refused: the section a has no {{/a}}", "{{>open}}{{/a}}");
    try expect_parts("refused: the page names a file that it was not given: none", "{{>none}}");
    try expect_parts("refused: the files hold each other too deep, or a file holds itself", "{{>itself}}");
    try expect_parts("refused: the sections hold each other too deep", "{{#a}}" ** (constants.section_depth_max + 1));
}
