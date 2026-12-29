//! The content of the root element (XML §3.1, production 43).

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("../constants.zig");
const event_module = @import("../event.zig");
const Parser = @import("parser.zig").Parser;
const parser_markup = @import("parser_markup.zig");
const parser_name = @import("parser_name.zig");
const parser_namespace = @import("parser_namespace.zig");
const parser_reference = @import("parser_reference.zig");
const parser_tag = @import("parser_tag.zig");
const refusal = @import("../refusal.zig");
const scan = @import("../scan.zig");
const TokenError = @import("../cursor.zig").TokenError;
const utf8 = @import("utf8");

const Event = event_module.Event;

const cdata_start = "<![CDATA[";
const cdata_end = "]]>";

/// Who reads the content. Both get the same events.
pub const Caller = enum {
    /// The program, by `Parser.next`. When there is no event at once, `next` calls `Parser.next_slow`.
    program,
    /// `Parser.next_slow`. It gets null when the parser passed something that is no event.
    parser,

    fn Result(comptime caller: Caller) type {
        return if (caller == .program) refusal.Error!?Event else TokenError!?Event;
    }

    /// The result when a token gave `reason`.
    inline fn fail(comptime caller: Caller, self: *Parser, reason: TokenError) caller.Result() {
        return if (caller == .program) fail_program(self, reason) else reason;
    }

    /// The result when the parser passed something that is no event.
    inline fn pass(comptime caller: Caller, self: *Parser) caller.Result() {
        return if (caller == .program) self.next_slow() else null;
    }
};

fn fail_program(self: *Parser, reason: TokenError) refusal.Error!?Event {
    @branchHint(.cold);
    // The token starts again, and the parser waits for the rest of it.
    if (reason == error.NeedsMore) return self.next_slow();
    return self.keep_refusal(@errorCast(reason));
}

/// The next event of the content.
///
/// This function builds each common event itself, where the program reads it. An event that another function gives
/// back is copied.
pub fn next(comptime caller: Caller, self: *Parser) caller.Result() {
    if (caller == .program and !self.can_use_fast_path) return self.next_slow();
    assert(self.element_count > 0);
    if (self.is_empty_element) {
        self.is_empty_element = false;
        return .{ .end_element = close(self) };
    }
    self.note_token(self.cursor.at);
    const source = self.view();
    const at = self.cursor.at;
    if (!has_two_bytes(self, source, at)) return next_uncommon(caller, self, source, at);
    switch (source[at]) {
        '<' => switch (source[at + 1]) {
            '/' => {
                end_tag(self, source, at) catch |reason| return caller.fail(self, reason);
                return .{ .end_element = close(self) };
            },
            '?', '!' => return next_uncommon(caller, self, source, at),
            else => {
                const tag = parser_tag.start_tag(self, source, at) catch |reason| return caller.fail(self, reason);
                return .{ .start_element = tag };
            },
        },
        '&' => {
            const predefined = parser_reference.read_predefined(source, at) orelse return next_uncommon(caller, self, source, at);
            self.cursor.at = at + predefined.len;
            return .{ .text = predefined.character };
        },
        else => {
            const found = whole_text(self, source, at) orelse return next_uncommon(caller, self, source, at);
            return .{ .text = found };
        },
    }
}

/// Whether two bytes of content stand at `at`. The byte after `<` tells most of the markup.
inline fn has_two_bytes(self: *const Parser, source: []const u8, at: usize) bool {
    return source.len - at > 1 and !self.is_in_cdata;
}

/// Passes the text at `at`, or gives null when `read_uncommon` must read it.
inline fn whole_text(self: *Parser, source: []const u8, at: usize) ?[]const u8 {
    // XML §2.11: a line end of two bytes is one line feed, its second byte.
    const is_line_end = source[at] == '\r' and source[at + 1] == '\n' and self.has_line_ends();
    const start = at + @intFromBool(is_line_end);
    const end = scan.run_end(.text, source, start);
    if (end == start or !ends_text(self, source, end)) return null;
    // The line feed is the first byte of the text, as it is where `text` reads it.
    if (is_line_end) self.note_token(start);
    self.cursor.at = end;
    return source[start..end];
}

/// Whether text surely ends at `end`: at markup, at a reference, or at the carriage return of a line end.
inline fn ends_text(self: *const Parser, source: []const u8, end: usize) bool {
    if (end == source.len) return false;
    return source[end] == '<' or source[end] == '&' or (source[end] == '\r' and self.has_line_ends());
}

/// `next` for each token that it does not read itself.
fn next_uncommon(comptime caller: Caller, self: *Parser, source: []const u8, at: usize) caller.Result() {
    @branchHint(.unlikely);
    const event = read_uncommon(self, source, at) catch |reason| return caller.fail(self, reason);
    return event orelse caller.pass(self);
}

fn read_uncommon(self: *Parser, source: []const u8, at: usize) TokenError!?Event {
    if (self.is_in_cdata) return cdata(self, source, at);
    if (at == source.len) return text_end(self);
    return switch (source[at]) {
        '<' => markup(self, source, at),
        '&' => reference(self, source, at),
        else => text(self, source, at),
    };
}

fn text_end(self: *Parser) TokenError!?Event {
    if (self.open_entity_count == 0) return error.NeedsMore;
    // XML §4.3.2: an element that starts in an entity ends in it.
    if (self.element_count != self.memory.open_entities[self.open_entity_count - 1].depth) return error.EntityNotNested;
    self.leave_entity();
    return null;
}

/// A comment, an instruction or the start of a CDATA section.
fn markup(self: *Parser, source: []const u8, at: usize) TokenError!?Event {
    if (try parser_markup.next(self, source, at)) |event| return event;
    // XML §3.1, production 43: content holds no other markup that starts with `<!`.
    if (!try parser_name.starts_with(source, at, cdata_start)) return self.refuse(at, error.InvalidMarkup);
    self.is_in_cdata = true;
    self.cursor.at = at + cdata_start.len;
    return null;
}

/// Passes the end tag at `at`.
inline fn end_tag(self: *Parser, source: []const u8, at: usize) TokenError!void {
    const name_start = at + "</".len;
    const name = self.memory.elements[self.element_count - 1].name.qualified;
    const name_end = name_start + name.len;
    if (name_end >= source.len or !scan.eql(source[name_start..name_end], name)) return refuse_end_tag(self, source, name_start);
    const end = if (source[name_end] == '>') name_end else scan.space_end(source, name_end);
    if (end == source.len or source[end] != '>') return refuse_end_tag(self, source, name_start);
    // XML §4.3.2: an entity ends no element that starts outside it.
    if (self.open_entity_count > 0 and self.element_count == self.memory.open_entities[self.open_entity_count - 1].depth) return error.EntityNotNested;
    self.cursor.at = end + 1;
}

/// Finds what is wrong with an end tag, or that the text cuts it.
fn refuse_end_tag(self: *Parser, source: []const u8, name_start: usize) TokenError {
    @branchHint(.cold);
    const name = self.memory.elements[self.element_count - 1].name.qualified;
    const end = parser_name.name_end(self, source, name_start) catch |reason| return reason;
    // XML §3, Element Type Match.
    if (!std.mem.eql(u8, source[name_start..end], name)) return self.refuse(name_start, error.MismatchedEndTag);
    const bracket_at = scan.space_end(source, end);
    // XML §3.1, production 42: spaces alone stand between the name and the `>`.
    return if (bracket_at == source.len) error.NeedsMore else self.refuse(bracket_at, error.InvalidTag);
}

/// Closes the innermost element, and gives its name.
inline fn close(self: *Parser) *const event_module.Name {
    assert(self.element_count > 0);
    self.element_count -= 1;
    const element = &self.memory.elements[self.element_count];
    self.names_len = element.names_len;
    if (self.namespace_count != element.namespace_count) {
        self.namespace_count = element.namespace_count;
        self.default_namespace = parser_namespace.find(self, "") orelse "";
    }
    if (self.element_count == 0) {
        self.stage = .epilog;
        self.can_use_fast_path = false;
    }
    return &element.name;
}

fn reference(self: *Parser, source: []const u8, at: usize) TokenError!?Event {
    const found = try parser_reference.read(self, source, at);
    const code_point = switch (found.target) {
        .character => |code_point| code_point,
        .entity => |name| return entity(self, name, found.end),
    };
    const bytes = self.character[0..utf8.encoded_len(code_point)];
    utf8.encode(code_point, bytes);
    self.cursor.at = found.end;
    return .{ .text = bytes };
}

/// Reads the text of the entity `name` next, or gives the event of one that the parser does not read. The document
/// goes on at `end`.
fn entity(self: *Parser, name: []const u8, end: usize) TokenError!?Event {
    const declared = try parser_reference.find_entity(self, name) orelse {
        self.cursor.at = end;
        return .{ .skipped_entity = .{ .name = name, .external_id = .{} } };
    };
    // XML §4.1, Parsed Entity.
    if (declared.notation != null) return error.UnparsedEntityReference;
    if (declared.value) |replacement| {
        try self.enter_entity(.entity, declared.name, replacement, end);
        return null;
    }
    self.cursor.at = end;
    return .{ .skipped_entity = .{ .name = name, .external_id = declared.external_id } };
}

/// Text up to the next markup, reference or carriage return.
fn text(self: *Parser, source: []const u8, start: usize) TokenError!?Event {
    if (source[start] == '\r' and self.has_line_ends()) return line_end(self, source, start);
    var at = scan.run_end(.text, source, start);
    while (at < source.len and !ends_text(self, source, at)) : (at = scan.run_end(.text, source, at + 1)) {
        // A reference put a carriage return into the text of the entity, so it is no line end (XML §2.11).
        if (source[at] == '\r') continue;
        if (has_cdata_end(source, at)) {
            // The text before it comes first, as it does when the document arrives in pieces.
            if (at > start) break;
            // XML §2.4: `]]>` stands in no text.
            return self.refuse(at, error.MisplacedCdataEnd);
        }
        if (is_cut_cdata_end(self, source, at)) break;
    }
    return emit(self, source, start, at);
}

fn has_cdata_end(source: []const u8, at: usize) bool {
    return std.mem.startsWith(u8, source[at..], cdata_end);
}

/// Whether the text ends where a `]]>` may start. The text of an entity has no more to come.
fn is_cut_cdata_end(self: *const Parser, source: []const u8, at: usize) bool {
    return self.open_entity_count == 0 and std.mem.startsWith(u8, cdata_end, source[at..]);
}

/// Gives the text between two places. When there is none, the text ends where more of it must decide.
fn emit(self: *Parser, source: []const u8, start: usize, end: usize) TokenError!?Event {
    if (start == end) return error.NeedsMore;
    self.cursor.at = end;
    return .{ .text = source[start..end] };
}

/// Reads a carriage return of the document, which with a line feed after it is one line feed (XML §2.11).
fn line_end(self: *Parser, source: []const u8, at: usize) TokenError!?Event {
    assert(source[at] == '\r');
    if (at + 1 == source.len) return error.NeedsMore;
    self.cursor.at = at + 1;
    // The line feed that follows is the text's next byte.
    return if (source[at + 1] == '\n') null else .{ .text = "\n" };
}

/// The next text of a CDATA section (XML §2.7).
fn cdata(self: *Parser, source: []const u8, start: usize) TokenError!?Event {
    if (start < source.len and source[start] == '\r' and self.has_line_ends()) return line_end(self, source, start);
    var end = scan.run_end(.cdata, source, start);
    while (end < source.len and !ends_cdata_text(self, source, end)) end = scan.run_end(.cdata, source, end + 1);
    if (end > start or !has_cdata_end(source, end)) return emit(self, source, start, end);
    self.is_in_cdata = false;
    self.cursor.at = end + cdata_end.len;
    return null;
}

/// Whether the text of a CDATA section ends at the `]` or the carriage return at `at`.
fn ends_cdata_text(self: *const Parser, source: []const u8, at: usize) bool {
    if (source[at] == '\r') return self.has_line_ends();
    return has_cdata_end(source, at) or is_cut_cdata_end(self, source, at);
}

comptime {
    // The longest start of markup that the parser must see whole fits in the smallest input.
    assert(cdata_start.len < constants.input_len_min / constants.input_len_per_token_byte);
}
