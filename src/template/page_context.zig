//! Follows the HTML of a page when the program compiles, and refuses a value where the references of
//! `html_text.zig` do not hold it: in a script, a style, a comment, a tag outside the quotes of an
//! attribute, or an attribute whose text is itself a script, a style or a page.
//!
//! It knows the states of WHATWG HTML §13.2.5 that decide this, and no more. Where it cannot follow a
//! page, it takes the state that refuses a value.
const std = @import("std");
const constants = @import("constants.zig");
const page_parser = @import("page_parser.zig");
const Part = page_parser.Part;
const Refusal = page_parser.Refusal;

const State = enum {
    text,
    /// After `<`, up to the end of the element's name.
    tag_name,
    /// In a tag, outside the quotes of an attribute.
    tag,
    /// The same, in the tag that starts a script or a style.
    script_tag,
    style_tag,
    double_quoted,
    single_quoted,
    /// In the quotes of an attribute that takes no value: a script, a style or a page.
    closed_double_quoted,
    closed_single_quoted,
    comment,
    script,
    style,
};

const Context = struct {
    state: State = .text,
    /// The state to go back to at the end of a quoted attribute.
    tag: State = .tag,
    /// The text ended right after the name of an element, so what follows must not make it longer.
    is_name_open: bool = false,
};

/// What ends the name of an element (§13.2.5.8).
const name_ends = " \t\r\n/>";

/// Refuses a page that has a value where its text could become something else, or a section after
/// which the page is in another state than before it.
pub fn check(comptime parts: []const Part, comptime refusal: *Refusal) error{Refused}!void {
    const end = try follow_parts(parts, .{}, refusal);
    if (end.state != .text) return refusal.refuse("the page ends inside " ++ words_of(end));
}

fn follow_parts(comptime parts: []const Part, comptime start: Context, comptime refusal: *Refusal) error{Refused}!Context {
    var context = start;
    for (parts) |part| {
        switch (part) {
            .text => |text| context = try follow_text(text, context, refusal),
            .value => |name| if (!takes_value(context.state)) return refusal.refuse("the value " ++ name ++ " is inside " ++ words_of(context)),
            .section => |section| try check_section(section, context, refusal),
        }
    }
    return context;
}

/// A page can leave a section out, so the state before it is also the state after it.
fn check_section(comptime section: page_parser.Section, comptime start: Context, comptime refusal: *Refusal) error{Refused}!void {
    if (start.state == .tag_name) return refusal.refuse("the section " ++ section.name ++ " is inside " ++ words_of(start));
    const end = try follow_parts(section.parts, start, refusal);
    const is_same = end.state == start.state and end.tag == start.tag and (start.is_name_open or !end.is_name_open);
    if (!is_same) return refusal.refuse("the section " ++ section.name ++ " starts inside " ++ words_of(start) ++ " and ends inside " ++ words_of(end));
}

fn takes_value(state: State) bool {
    return switch (state) {
        .text, .double_quoted, .single_quoted => true,
        .tag_name, .tag, .script_tag, .style_tag, .closed_double_quoted, .closed_single_quoted, .comment, .script, .style => false,
    };
}

fn words_of(context: Context) []const u8 {
    if (context.is_name_open) return "the name of an element";
    return switch (context.state) {
        .text => "the text",
        .tag_name => "the name of an element",
        .tag, .script_tag, .style_tag => "a tag, outside the quotes of an attribute",
        .double_quoted, .single_quoted => "an attribute",
        .closed_double_quoted, .closed_single_quoted => "an attribute that holds a script, a style or a page",
        .comment => "a comment",
        .script => "a script",
        .style => "a style",
    };
}

fn follow_text(comptime text: []const u8, comptime start: Context, comptime refusal: *Refusal) error{Refused}!Context {
    var context = start;
    if (context.is_name_open and std.mem.indexOfScalar(u8, name_ends, text[0]) == null) return refusal.refuse("a section is inside the name of an element");
    context.is_name_open = false;
    var index: usize = 0;
    while (index < text.len) index = step(text, index, &context);
    return context;
}

/// Moves `context` past what is at `index`, and returns the index after it.
fn step(comptime text: []const u8, comptime index: usize, comptime context: *Context) usize {
    switch (context.state) {
        .text => return step_text(text, index, context),
        .comment => return step_past(text, index, "-->", context, .text),
        // §13.1.2.6: a script or a style ends at its end tag alone.
        .script => return step_past(text, index, "</script", context, .tag),
        .style => return step_past(text, index, "</style", context, .tag),
        .double_quoted, .closed_double_quoted => return step_past(text, index, "\"", context, context.tag),
        .single_quoted, .closed_single_quoted => return step_past(text, index, "'", context, context.tag),
        .tag_name => return step_tag_name(text, index, context),
        .tag, .script_tag, .style_tag => return step_tag(text, index, context),
    }
}

/// Goes to `next` after `end`, or to the end of `text` in the same state.
fn step_past(comptime text: []const u8, comptime index: usize, comptime end: []const u8, comptime context: *Context, comptime next: State) usize {
    const found = std.ascii.indexOfIgnoreCasePos(text, index, end) orelse return text.len;
    context.state = next;
    return found + end.len;
}

fn step_text(comptime text: []const u8, comptime index: usize, comptime context: *Context) usize {
    const start = std.mem.indexOfScalarPos(u8, text, index, '<') orelse return text.len;
    const comment = "<!--";
    if (std.mem.startsWith(u8, text[start..], comment)) {
        context.state = .comment;
        return start + comment.len;
    }
    const after = start + 1;
    // §13.2.5.6: `<` starts a tag before a letter, `/` or `!`, and else it is text. At the end of the
    // text what follows is not known, so nothing may follow.
    if (after == text.len or std.ascii.isAlphabetic(text[after]) or text[after] == '/' or text[after] == '!') context.state = .tag_name;
    return after;
}

/// The text holds the whole name, because no value and no section can be inside it.
fn step_tag_name(comptime text: []const u8, comptime index: usize, comptime context: *Context) usize {
    // An end tag starts with `/`, and its name follows.
    if (text[index] == '/') return index + 1;
    const end = std.mem.indexOfAnyPos(u8, text, index, name_ends) orelse text.len;
    const is_end_tag = text[index - 1] == '/';
    const name = text[index..end];
    context.state = .tag;
    if (!is_end_tag and std.ascii.eqlIgnoreCase(name, "script")) context.state = .script_tag;
    if (!is_end_tag and std.ascii.eqlIgnoreCase(name, "style")) context.state = .style_tag;
    context.tag = context.state;
    context.is_name_open = end == text.len;
    return end;
}

fn step_tag(comptime text: []const u8, comptime index: usize, comptime context: *Context) usize {
    const found = std.mem.indexOfAnyPos(u8, text, index, "\"'>") orelse return text.len;
    const is_closed = !takes_value_named(attribute_before(text[index..found]));
    context.state = switch (text[found]) {
        '>' => switch (context.state) {
            .script_tag => .script,
            .style_tag => .style,
            else => .text,
        },
        '"' => if (is_closed) .closed_double_quoted else .double_quoted,
        else => if (is_closed) .closed_single_quoted else .single_quoted,
    };
    // The next tag starts as any other.
    if (text[found] == '>') context.tag = .tag;
    return found + 1;
}

/// The name of the attribute whose quote follows `text`, or an empty one where there is none.
fn attribute_before(text: []const u8) []const u8 {
    const space = " \t\r\n";
    const before_equals = std.mem.trimEnd(u8, text, space);
    if (!std.mem.endsWith(u8, before_equals, "=")) return "";
    const name = std.mem.trimEnd(u8, before_equals[0 .. before_equals.len - 1], space);
    const start = if (std.mem.lastIndexOfAny(u8, name, space ++ "/\"'")) |last| last + 1 else 0;
    return name[start..];
}

fn takes_value_named(attribute: []const u8) bool {
    if (attribute.len == 0) return false;
    if (std.ascii.startsWithIgnoreCase(attribute, "on")) return false;
    return !std.ascii.eqlIgnoreCase(attribute, "style") and !std.ascii.eqlIgnoreCase(attribute, "srcdoc");
}

const testing = std.testing;

/// Checks the page `source`, and compares the refusal with `expected`, which is empty for a page
/// that passes.
fn expect_check(expected: []const u8, comptime source: []const u8) !void {
    const found = comptime found: {
        @setEvalBranchQuota(constants.compile_branches_max);
        var refusal: Refusal = .{};
        const parts = page_parser.parse(source, &.{}, &refusal) catch unreachable;
        check(parts, &refusal) catch {};
        break :found refusal.message;
    };
    try testing.expectEqualStrings(expected, found);
}

test "a value can be in the text and in a quoted attribute" {
    try expect_check("", "<!doctype html><p class=\"a {{b}}\" id='{{c}}'>1 < 2 {{d}}</p>{{e}}<br/>{{f}}");
    try expect_check("", "<script src=\"{{a}}\">if (a < b) '</p>'</script>{{b}}<STYLE>a>b{}</STYLE>{{c}}");
    try expect_check("", "<!-- a > b --> {{c}} <a\n href = \"{{d}}\" data-on=\"{{e}}\">{{f}}</a>");
    try expect_check("", "<button{{#a}} class=\"b\"{{/a}}>{{c}}</button>{{#d}}<p>{{e}}</p>{{/d}}");
    try expect_check("", "<style>a{}</style>{{#a}}<p id=\"{{b}}\">{{c}}</p>{{/a}}");
    try expect_check("", "</script>{{a}}</style>{{b}}");
    try expect_check("", "<p id=\"a\"class=\"{{b}}\" title=\"{{c}}{{#d}} {{e}}{{/d}}\"></p>");
}

test "a value cannot be where it could become a script, a style, a tag or a comment" {
    try expect_check("the value a is inside a script", "<script>{{a}}</script>");
    try expect_check("the value a is inside a script", "<SCRIPT defer>'</scr' {{a}}</SCRIPT>");
    try expect_check("the value a is inside a style", "<style media=\"print\">{{a}}</style>");
    try expect_check("the value a is inside a comment", "<!-- {{a}} -->");
    try expect_check("the value a is inside a tag, outside the quotes of an attribute", "<p {{a}}>");
    try expect_check("the value a is inside a tag, outside the quotes of an attribute", "<p id={{a}}>");
    try expect_check("the value a is inside the name of an element", "<{{a}}>");
    try expect_check("the value a is inside the name of an element", "</{{a}}>");
    try expect_check("the value a is inside an attribute that holds a script, a style or a page", "<p onclick=\"{{a}}\">");
    try expect_check("the value a is inside an attribute that holds a script, a style or a page", "<p id=\"b\" STYLE = '{{a}}'>");
    try expect_check("the value a is inside an attribute that holds a script, a style or a page", "<iframe srcdoc=\"{{a}}\">");
    try expect_check("the value a is inside an attribute that holds a script, a style or a page", "<p \"{{a}}\">");
}

test "a section leaves the page in the state that it found" {
    try expect_check("the section a starts inside the text and ends inside a tag, outside the quotes of an attribute", "{{#a}}<p {{/a}}>");
    try expect_check("the section a starts inside an attribute and ends inside a tag, outside the quotes of an attribute", "<p id=\"{{#a}}\"{{/a}}>");
    try expect_check("the section a is inside the name of an element", "<{{#a}}script{{/a}}>");
    try expect_check("the section a starts inside a tag, outside the quotes of an attribute and ends inside the name of an element", "<p {{#a}}><b{{/a}}>");
    try expect_check("a section is inside the name of an element", "<scr{{#a}}ipt{{/a}}>");
    try expect_check("a section is inside the name of an element", "<scr{{#a}} b{{/a}}ipt>");
    try expect_check("the value b is inside the name of an element", "<p{{#a}} {{/a}}{{b}}>");
    try expect_check("the page ends inside a script", "<script>");
}
