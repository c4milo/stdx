//! Follows the HTML of a page when the program compiles, and refuses a value where the references of
//! `html_text.zig` do not hold it: in a script, a style, a comment, a tag outside the quotes of an
//! attribute, or an attribute whose text is itself a script, a style or a page. It also marks each
//! value that can start an address, which `url_text.zig` checks when the program runs.
//!
//! `page_state.zig` knows the states of the HTML.
const std = @import("std");
const constants = @import("constants.zig");
const page_parser = @import("page_parser.zig");
const page_state = @import("page_state.zig");
const Context = page_state.Context;
const Part = page_parser.Part;
const Refusal = page_parser.Refusal;
const Section = page_parser.Section;

/// Parts, and the context after them.
const Followed = struct { parts: []const Part, end: Context };

/// The parts of a page with each `.value` that can start an address as a `.url_value`. Refuses a page
/// that has a value where its text could become something else, or a section after which the page is
/// in another state than before it.
pub fn check(comptime parts: []const Part, comptime refusal: *Refusal) error{Refused}![]const Part {
    const followed = try follow_parts(parts, .{}, refusal);
    if (followed.end.state != .text) return refusal.refuse("the page ends inside " ++ followed.end.words());
    return followed.parts;
}

fn follow_parts(comptime parts: []const Part, comptime start: Context, comptime refusal: *Refusal) error{Refused}!Followed {
    var context = start;
    var checked: []const Part = &.{};
    for (parts) |part| {
        switch (part) {
            .text => |text| context = try page_state.follow(text, context, refusal),
            .value, .url_value => |name| {
                if (!context.takes_value()) return refusal.refuse("the value " ++ name ++ " is inside " ++ context.words());
                if (context.starts_url()) {
                    context.scheme = .from_value;
                    checked = checked ++ [_]Part{.{ .url_value = name }};
                    continue;
                }
            },
            .section => |section| {
                const followed = try follow_section(section, context, refusal);
                context = followed.end;
                checked = checked ++ [_]Part{.{ .section = .{ .name = section.name, .inverted = section.inverted, .parts = followed.parts } }};
                continue;
            },
        }
        checked = checked ++ [_]Part{part};
    }
    return .{ .parts = checked, .end = context };
}

/// A page can leave a section out, so the state before it is also the state after it.
fn follow_section(comptime section: Section, comptime start: Context, comptime refusal: *Refusal) error{Refused}!Followed {
    switch (start.state) {
        .tag_open, .before_value, .comment, .declaration => return refusal.refuse("the section " ++ section.name ++ " is inside " ++ start.words()),
        else => {},
    }
    var followed = try follow_parts(section.parts, start, refusal);
    const end = &followed.end;
    // The page can go on after the section or without it, so the end takes what is worse of the two.
    end.open_word = if (@intFromEnum(start.open_word) > @intFromEnum(end.open_word)) start.open_word else end.open_word;
    end.scheme = if (@intFromEnum(start.scheme) < @intFromEnum(end.scheme)) start.scheme else end.scheme;
    const is_same = end.state == start.state and end.element == start.element and
        (start.state != .quoted or (end.attribute == start.attribute and end.quote == start.quote));
    if (!is_same) return refusal.refuse("the section " ++ section.name ++ " starts inside " ++ start.words() ++ " and ends inside " ++ end.words());
    return followed;
}

const testing = std.testing;

/// Checks the page `source`, and compares the refusal with `expected`, which is empty for a page
/// that passes.
fn expect_check(expected: []const u8, comptime source: []const u8) !void {
    const found = comptime found: {
        @setEvalBranchQuota(constants.compile_branches_max);
        var refusal: Refusal = .{};
        const parts = page_parser.parse(source, &.{}, &refusal) catch unreachable;
        _ = check(parts, &refusal) catch {};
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
    try expect_check("the value a is inside the element script", "<script>{{a}}</script>");
    try expect_check("the value a is inside the element script", "<SCRIPT defer>'</scr' {{a}}</SCRIPT>");
    try expect_check("the value a is inside the element style", "<style media=\"print\">{{a}}</style>");
    try expect_check("the value a is inside a comment", "<!-- {{a}} -->");
    try expect_check("the value a is inside a declaration", "<!b {{a}}>");
    try expect_check("the value a is inside a declaration", "</ b {{a}}>");
    const outside = "the value a is inside a tag, outside the quotes of an attribute";
    try expect_check(outside, "<p {{a}}>");
    try expect_check(outside, "<p id={{a}}>");
    try expect_check(outside, "<p id= b\"{{a}}\">");
    try expect_check("the value a is inside the name of an element", "<{{a}}>");
    try expect_check("the value a is inside the name of an element", "</{{a}}>");
    try expect_check("the value a is inside the name of an element or of an attribute", "<p{{a}}>");
    try expect_check("the value a is inside the name of an element or of an attribute", "<p \"{{a}}\">");
    const code = "the value a is inside an attribute that holds a script, a style or a page";
    try expect_check(code, "<p onclick=\"{{a}}\">");
    try expect_check(code, "<p id=\"b\" STYLE = '{{a}}'>");
    try expect_check(code, "<p id=\"b\"onclick='{{a}}'>");
    try expect_check(code, "<iframe srcdoc=\"{{a}}\"></iframe>");
    try expect_check(code, "<a href=\" JavaScript:f('{{a}}')\">");
    try expect_check(code, "<a href=\"data:text/html,{{a}}\">");
    try expect_check(code, "<a href=\"vbscript:{{a}}\">");
}

test "the end of a comment, of a script and of a tag is where a browser finds it" {
    const script = "the value a is inside the element script";
    try expect_check(script, "<!--><script>-->{{a}}</script>");
    try expect_check(script, "<!---><script>-->{{a}}</script>");
    try expect_check(script, "<!-- b --!><script>/* --> */ {{a}}</script>");
    try expect_check(script, "<script>'</scripts>' {{a}}</script>");
    try expect_check(script, "<script\x0c>{{a}}</script>");
    try expect_check(script, "<!b c=\"><script>{{a}}</script>\">");
    try expect_check(script, "<?b c=\"><script>{{a}}</script>\">");
    try expect_check("the value a is inside the element style", "<style>'</styles>' {{a}}</style>");
    try expect_check("a script holds <!--", "<script><!-- <script></script>{{a}}--></script>");
    try expect_check("the value a is inside an attribute that holds a script, a style or a page", "<p b\x0conclick=\"{{a}}\">");
    // The value of `onclick` is `title="..."`, since it has no quotes.
    try expect_check("the value a is inside a tag, outside the quotes of an attribute", "<p onclick= title=\"{{a}}\">");
    try expect_check("", "<!----><p>{{a}}</p><!-- b --!>{{c}}</>{{d}}</ e\">{{f}}");
    try expect_check("", "<p id=>{{a}}</p><p id>{{b}}</p>");
}

test "an element that holds no tags takes a value where its text can have references" {
    try expect_check("", "<title>{{a}} </b></title><textarea rows=2>{{b}}</textarea>{{c}}");
    try expect_check("a < is inside the element title: write &lt;", "<title><a b=\"</title><script>{{v}}</script>\"></a>");
    try expect_check("a < is inside the element textarea: write &lt;", "<textarea><!--</textarea><script>-->{{a}}</script>");
    try expect_check("the value a is inside the element xmp", "<xmp><b>{{a}}</xmp>");
    try expect_check("the value a is inside the element iframe", "<iframe>{{a}}</iframe>");
    try expect_check("the page ends inside the element plaintext", "<plaintext></plaintext>");
}

test "a section leaves the page in the state that it found" {
    try expect_check("the section a starts inside the text and ends inside a tag, outside the quotes of an attribute", "{{#a}}<p {{/a}}>");
    try expect_check("the section a starts inside an attribute and ends inside a tag, outside the quotes of an attribute", "<p id=\"{{#a}}\"{{/a}}>");
    try expect_check("the section a starts inside an attribute and ends inside an attribute", "<p id=\"{{#a}}\" b='{{/a}}'>");
    try expect_check("the section a is inside the name of an element", "<{{#a}}script{{/a}}>");
    try expect_check("the section a is inside a tag, outside the quotes of an attribute", "<p id={{#a}}\"b\"{{/a}}>");
    try expect_check("the section a is inside a comment", "<!-- --{{#a}}{{/a}}><script>--> {{b}}</script>");
    try expect_check("the section a is inside the name of an element", "<script></scr{{#a}}{{/a}}ipt></script>");
    try expect_check("the section a is inside the name of an element", "<script><!-{{#a}}{{/a}}-</script>");
    const in_tag = "a tag, outside the quotes of an attribute";
    try expect_check("the section a starts inside " ++ in_tag ++ " and ends inside " ++ in_tag, "<p {{#a}}><script {{/a}}></script>");
    try expect_check("the page ends inside the element script", "<script>");
}

test "a section does not make a word of a tag longer" {
    const refused = "a part of the page is inside a word of a tag: ";
    try expect_check(refused ++ "ipt", "<scr{{#a}}ipt{{/a}}>");
    try expect_check(refused ++ "ipt>", "<scr{{#a}} b{{/a}}ipt>");
    try expect_check(refused ++ "click=\"", "<p on{{#a}}{{/a}}click=\"{{b}}\">");
    try expect_check(refused ++ "click=\"", "<p {{#a}}on{{/a}}click=\"{{b}}\">");
    try expect_check(refused ++ "/onclick=\"", "<p b=c{{#a}}{{/a}}/onclick=\"{{b}}\">");
    try expect_check("the value b is inside the name of an element or of an attribute", "<p{{#a}} {{/a}}{{b}}>");
    try expect_check("", "<input type=checkbox{{#a}} checked{{/a}}{{#b}} disabled{{/b}}><br{{#a}} id=\"b\"{{/a}}/>{{c}}");
}

/// What the page `source` marks as the start of an address.
fn expect_urls(expected: []const u8, comptime source: []const u8) !void {
    const found = comptime found: {
        @setEvalBranchQuota(constants.compile_branches_max);
        var refusal: Refusal = .{};
        const parts = page_parser.parse(source, &.{}, &refusal) catch unreachable;
        break :found urls_of(check(parts, &refusal) catch break :found refusal.message);
    };
    try testing.expectEqualStrings(expected, found);
}

fn urls_of(comptime parts: []const Part) []const u8 {
    var names: []const u8 = "";
    for (parts) |part| {
        switch (part) {
            .url_value => |name| names = names ++ name ++ " ",
            .section => |section| names = names ++ urls_of(section.parts),
            .text, .value => {},
        }
    }
    return names;
}

test "a value that can start an address is marked" {
    try expect_urls("a b c ", "<a href=\"{{a}}\"></a><form ACTION='{{b}}'></form><img src=\"{{#d}}{{c}}{{/d}}\">");
    try expect_urls("a b ", "<a href=\"{{a}}{{b}}/{{c}}\" title=\"{{d}}\">{{e}}</a>");
    try expect_urls("", "<a href=\"/a/{{b}}\"><a href=\"https://{{c}}\"><a href='#{{d}}'><img src=\"data:image/png;base64,{{e}}\">");
    try expect_urls("b ", "<a href=\"{{#a}}/{{/a}}{{b}}\">");
    try expect_urls("a value gives the scheme of an address: write the whole address as one value", "<a href=\"{{a}}:{{b}}\">");
}
