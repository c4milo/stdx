//! The state of the HTML that surrounds each place of a page, while the compiler reads the page's
//! text. `page_context.zig` asks it where a value and a section may stand.
//!
//! It knows the states of the tokenizer of WHATWG HTML §13.2.5 that decide this, and no more. Where
//! it cannot follow a page, it takes a state that refuses a value.
const std = @import("std");
const page_parser = @import("page_parser.zig");
const Refusal = page_parser.Refusal;

pub const State = enum {
    text,
    /// After `<` or `</`, before the first letter of a name that this text does not hold.
    tag_open,
    /// In a tag, before the name of an attribute.
    tag,
    /// After the `=` of an attribute, before its value.
    before_value,
    /// In the value of an attribute that has no quotes.
    unquoted,
    quoted,
    comment,
    /// `<!doctype>`, and what a browser reads as a comment: it ends at the first `>` (§13.2.5.41).
    declaration,
    /// What `Element` holds in place of tags.
    content,
};

/// The elements that hold no tags (§13.2.6.2). Each ends at its own end tag alone.
pub const Element = enum {
    /// Any other element, which holds text and tags.
    other,
    /// Its text can have references, so it takes a value.
    title,
    textarea,
    script,
    style,
    xmp,
    iframe,
    noembed,
    noframes,
    /// No tag ends this one.
    plaintext,
};

pub const Attribute = enum {
    text,
    /// A script, a style or a page.
    code,
    /// An address that a browser can open, where `javascript:` would run a script.
    url,
};

/// What is known of the scheme of an address. The order is from the least known.
pub const Scheme = enum {
    /// A value may have started it.
    from_value,
    /// Nothing, or a text that no `:` ends.
    none,
    /// The page's own text gave the scheme, or showed that there is none.
    known,
};

/// The word that the text ended in. What follows must not make it longer.
pub const Word = enum { none, name, value };

pub const Context = struct {
    state: State = .text,
    /// The element whose tag or content this is.
    element: Element = .other,
    /// The attribute whose value this is, its quote, and the scheme of its address.
    attribute: Attribute = .text,
    quote: u8 = 0,
    scheme: Scheme = .known,
    open_word: Word = .none,

    /// Whether the references of a value hold it here.
    pub fn takes_value(context: *const Context) bool {
        return switch (context.state) {
            .text => true,
            .quoted => context.attribute != .code,
            .content => context.element == .title or context.element == .textarea,
            else => false,
        };
    }

    /// Whether a value here can start an address, so its scheme needs a check.
    pub fn starts_url(context: *const Context) bool {
        return context.state == .quoted and context.attribute == .url and context.scheme != .known;
    }

    pub fn words(context: *const Context) []const u8 {
        if (context.open_word == .name) return "the name of an element or of an attribute";
        return switch (context.state) {
            .text => "the text",
            .tag_open => "the name of an element",
            .tag, .before_value, .unquoted => "a tag, outside the quotes of an attribute",
            .quoted => if (context.attribute == .code) "an attribute that holds a script, a style or a page" else "an attribute",
            .comment => "a comment",
            .declaration => "a declaration",
            .content => "the element " ++ @tagName(context.element),
        };
    }
};

const space = " \t\r\n\x0c";
/// What ends the name of an element or of an attribute (§13.2.5.8, §13.2.5.33).
const name_ends = space ++ "/>";
/// What settles whether an address has a scheme (RFC 3986 §4.2).
const scheme_ends = ":/?#";

/// The context after `text`, which starts in `start`.
pub fn follow(comptime text: []const u8, comptime start: Context, comptime refusal: *Refusal) error{Refused}!Context {
    var tokenizer: Tokenizer = .{ .text = text, .context = start, .refusal = refusal };
    if (start.open_word != .none and !ends_word(start.open_word, text[0])) return refusal.refuse("a part of the page is inside a word of a tag: " ++ page_parser.first_line(text));
    tokenizer.context.open_word = .none;
    while (tokenizer.index < text.len) try tokenizer.step();
    return tokenizer.context;
}

fn ends_word(word: Word, byte: u8) bool {
    // §13.2.5.37: a `/` does not end a value that has no quotes.
    return std.mem.indexOfScalar(u8, if (word == .value) space ++ ">" else name_ends, byte) != null;
}

const Tokenizer = struct {
    text: []const u8,
    index: usize = 0,
    context: Context,
    refusal: *Refusal,

    fn step(comptime tokenizer: *Tokenizer) error{Refused}!void {
        switch (tokenizer.context.state) {
            .text => tokenizer.step_text(),
            .tag => tokenizer.step_tag(),
            .before_value => tokenizer.step_before_value(),
            .unquoted => tokenizer.step_unquoted(),
            .quoted => try tokenizer.step_quoted(),
            .content => try tokenizer.step_content(),
            // The rest of a comment or of a declaration has no end in the text, and a part of the
            // page inside one is refused, so these states have no next text.
            .comment, .declaration, .tag_open => tokenizer.index = tokenizer.text.len,
        }
    }

    fn starts_with(comptime tokenizer: *const Tokenizer, comptime prefix: []const u8) bool {
        return std.mem.startsWith(u8, tokenizer.text[tokenizer.index..], prefix);
    }

    /// The index of the first of `bytes`, or the end of the text.
    fn find_any(comptime tokenizer: *const Tokenizer, comptime bytes: []const u8) usize {
        return std.mem.indexOfAnyPos(u8, tokenizer.text, tokenizer.index, bytes) orelse tokenizer.text.len;
    }

    fn skip(comptime tokenizer: *Tokenizer, comptime bytes: []const u8) void {
        tokenizer.index = std.mem.indexOfNonePos(u8, tokenizer.text, tokenizer.index, bytes) orelse tokenizer.text.len;
    }

    fn step_text(comptime tokenizer: *Tokenizer) void {
        tokenizer.index = tokenizer.find_any("<");
        if (tokenizer.index == tokenizer.text.len) return;
        if (tokenizer.starts_with("<!--")) return tokenizer.read_comment();
        tokenizer.index += 1;
        const is_end_tag = tokenizer.starts_with("/");
        if (is_end_tag) tokenizer.index += 1;
        if (tokenizer.index == tokenizer.text.len) {
            tokenizer.context.state = .tag_open;
        } else if (std.ascii.isAlphabetic(tokenizer.text[tokenizer.index])) {
            tokenizer.read_element(is_end_tag);
        } else if (is_end_tag or tokenizer.starts_with("!") or tokenizer.starts_with("?")) {
            // §13.2.5.6 and §13.2.5.7. Any other `<` is text.
            tokenizer.read_declaration();
        }
    }

    /// Goes past the comment that starts here. `<!-->` and `<!--->` are whole comments, and `--!>`
    /// ends one too (§13.2.5.43, §13.2.5.44 and §13.2.5.52).
    fn read_comment(comptime tokenizer: *Tokenizer) void {
        tokenizer.index += "<!--".len;
        for ([_][]const u8{ ">", "->" }) |end| {
            if (!tokenizer.starts_with(end)) continue;
            tokenizer.index += end.len;
            return;
        }
        const plain = std.mem.indexOfPos(u8, tokenizer.text, tokenizer.index, "-->") orelse tokenizer.text.len;
        const marked = std.mem.indexOfPos(u8, tokenizer.text, tokenizer.index, "--!>") orelse tokenizer.text.len;
        const end = @min(plain, marked);
        tokenizer.index = end;
        if (end == tokenizer.text.len) tokenizer.context.state = .comment else tokenizer.index += if (end == plain) "-->".len else "--!>".len;
    }

    fn read_declaration(comptime tokenizer: *Tokenizer) void {
        tokenizer.index = tokenizer.find_any(">");
        if (tokenizer.index == tokenizer.text.len) tokenizer.context.state = .declaration else tokenizer.index += 1;
    }

    fn read_element(comptime tokenizer: *Tokenizer, comptime is_end_tag: bool) void {
        const name = tokenizer.read_word(name_ends, .name);
        tokenizer.context.state = .tag;
        tokenizer.context.element = if (is_end_tag) .other else element_of(name);
    }

    /// The word up to one of `ends`. Where the text ends first, the word stays open.
    fn read_word(comptime tokenizer: *Tokenizer, comptime ends: []const u8, comptime word: Word) []const u8 {
        const start = tokenizer.index;
        tokenizer.index = tokenizer.find_any(ends);
        if (tokenizer.index == tokenizer.text.len) tokenizer.context.open_word = word;
        return tokenizer.text[start..tokenizer.index];
    }

    fn step_tag(comptime tokenizer: *Tokenizer) void {
        tokenizer.skip(space ++ "/");
        if (tokenizer.index == tokenizer.text.len) return;
        if (tokenizer.starts_with(">")) return tokenizer.end_tag();
        // §13.2.5.32: an `=` here is the first byte of a name.
        const start = tokenizer.index;
        tokenizer.index += 1;
        _ = tokenizer.read_word(name_ends ++ "=", .name);
        const name = tokenizer.text[start..tokenizer.index];
        tokenizer.skip(space);
        if (!tokenizer.starts_with("=")) return;
        tokenizer.index += 1;
        tokenizer.context.state = .before_value;
        tokenizer.context.attribute = attribute_of(name);
    }

    fn end_tag(comptime tokenizer: *Tokenizer) void {
        tokenizer.index += 1;
        tokenizer.context = .{ .element = tokenizer.context.element, .state = if (tokenizer.context.element == .other) .text else .content };
    }

    fn step_before_value(comptime tokenizer: *Tokenizer) void {
        tokenizer.skip(space);
        if (tokenizer.index == tokenizer.text.len) return;
        const byte = tokenizer.text[tokenizer.index];
        if (byte != '"' and byte != '\'') {
            tokenizer.context.state = .unquoted;
            return;
        }
        tokenizer.index += 1;
        tokenizer.context.state = .quoted;
        tokenizer.context.quote = byte;
        tokenizer.context.scheme = .none;
    }

    fn step_unquoted(comptime tokenizer: *Tokenizer) void {
        _ = tokenizer.read_word(space ++ ">", .value);
        tokenizer.context.state = .tag;
    }

    fn step_quoted(comptime tokenizer: *Tokenizer) error{Refused}!void {
        const end = tokenizer.find_any(&.{tokenizer.context.quote});
        if (tokenizer.context.starts_url()) try tokenizer.read_scheme(tokenizer.text[tokenizer.index..end]);
        tokenizer.index = end;
        if (end == tokenizer.text.len) return;
        tokenizer.index += 1;
        tokenizer.context.state = .tag;
    }

    /// Reads what `text` says of the scheme of the address that it is a part of.
    fn read_scheme(comptime tokenizer: *Tokenizer, comptime text: []const u8) error{Refused}!void {
        const end = std.mem.indexOfAny(u8, text, scheme_ends) orelse return;
        if (text[end] == ':' and tokenizer.context.scheme == .from_value) return tokenizer.refusal.refuse("a value gives the scheme of an address: write the whole address as one value");
        tokenizer.context.scheme = .known;
        // A picture runs no script, so its data can hold a value.
        if (text[end] != ':' or std.ascii.startsWithIgnoreCase(text, "data:image/")) return;
        const scheme = std.mem.trim(u8, text[0..end], space);
        for ([_][]const u8{ "javascript", "vbscript", "data" }) |code| {
            if (std.ascii.eqlIgnoreCase(scheme, code)) tokenizer.context.attribute = .code;
        }
    }

    fn step_content(comptime tokenizer: *Tokenizer) error{Refused}!void {
        const start = tokenizer.find_any("<");
        tokenizer.index = start;
        if (start == tokenizer.text.len) return;
        tokenizer.index += 1;
        const element = tokenizer.context.element;
        // §13.2.5.20: after `<!--`, a script can hold `</script>` and go on.
        if (element == .script and tokenizer.starts_with("!--")) return tokenizer.refusal.refuse("a script holds <!--");
        for ([_][]const u8{ "!", "!-" }) |part| {
            // The next part of the page could make it `<!--`.
            if (element == .script and std.mem.eql(u8, tokenizer.text[tokenizer.index..], part)) tokenizer.context.state = .tag_open;
        }
        // In an SVG, a title holds tags, and in HTML it holds none. With no tag, both read it alike.
        if (tokenizer.context.takes_value() and !tokenizer.starts_with("/")) return tokenizer.refusal.refuse("a < is inside the element " ++ @tagName(element) ++ ": write &lt;");
        if (element == .plaintext or !tokenizer.starts_with("/")) return;
        tokenizer.index += 1;
        tokenizer.read_content_end();
    }

    /// Reads the name of an end tag in the content of an element, which that element's own name alone
    /// ends (§13.2.5.11).
    fn read_content_end(comptime tokenizer: *Tokenizer) void {
        const element = tokenizer.context.element;
        const name = tokenizer.text[tokenizer.index..tokenizer.find_any(name_ends)];
        if (tokenizer.index + name.len == tokenizer.text.len and std.ascii.startsWithIgnoreCase(@tagName(element), name)) {
            // The end tag may go on in the next part of the page.
            if (name.len < @tagName(element).len) tokenizer.context.state = .tag_open;
        }
        if (!std.ascii.eqlIgnoreCase(name, @tagName(element))) return;
        tokenizer.context.state = .text;
        tokenizer.read_element(true);
    }
};

fn element_of(name: []const u8) Element {
    for (std.enums.values(Element)) |element| {
        if (element != .other and std.ascii.eqlIgnoreCase(name, @tagName(element))) return element;
    }
    return .other;
}

/// The attributes that can open or load an address as a page or a script (§6.6.3, §4.8.7, §4.10.18.6).
const url_attributes = [_][]const u8{ "href", "xlink:href", "src", "action", "formaction", "data" };

fn attribute_of(name: []const u8) Attribute {
    if (std.ascii.startsWithIgnoreCase(name, "on")) return .code;
    for ([_][]const u8{ "style", "srcdoc" }) |code| {
        if (std.ascii.eqlIgnoreCase(name, code)) return .code;
    }
    for (url_attributes) |url| {
        if (std.ascii.eqlIgnoreCase(name, url)) return .url;
    }
    return .text;
}
