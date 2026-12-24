//! The parser's values (TOML §Key/Value Pair): strings, numbers, dates, arrays and inline tables.
//!
//! Arrays and inline tables may hold each other to any depth. One loop reads them, and each node's
//! parent leads back out, so no depth can use up the program's stack.

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");
const date_time = @import("date_time.zig");
const fast_scalar = @import("fast_scalar.zig");
const node_file = @import("node.zig");
const number = @import("number.zig");
const parser_file = @import("parser.zig");
const parser_string = @import("parser_string.zig");
const scan = @import("scan.zig");
const Error = parser_file.Error;
const Parser = parser_file.Parser;
const Value = Parser.Value;

/// Reads the value at `at` into `node`, and returns the byte after it.
pub inline fn read(parser: *Parser, node: u32, at: usize) Error!usize {
    // Most values of most documents.
    if (scan.byte_at(parser.source, at) == '"') return read_string(parser, node, at, '"');
    return read_other(parser, node, at);
}

noinline fn read_other(parser: *Parser, node: u32, at: usize) Error!usize {
    const step = try read_value(parser, node, at);
    return if (step.is_open) read_container(parser, node, step.end) else step.end;
}

/// What a container may hold next: a value of an array, a member of an inline table, or the comma or
/// the bracket after either.
const State = enum { element, member, separator };

inline fn state_of(kind: node_file.Kind) State {
    return if (kind == .array) .element else .member;
}

/// Reads what an array or an inline table holds, from the byte after its opening bracket
/// (TOML §Array, §Inline Table). Each step passes a byte of the document at least, so the steps end.
fn read_container(parser: *Parser, outermost: u32, start: usize) Error!usize {
    const nodes = parser.memory.nodes;
    var holder = outermost;
    var at = start;
    next: switch (state_of(nodes[holder].kind)) {
        .element, .member => |state| {
            at = try entry_start(parser, state, at);
            // A comma may stand before the closing bracket.
            if (scan.byte_at(parser.source, at) == closing(state)) continue :next .separator;
            const entry = try add_entry(parser, holder, state, at);
            const step = try read_value(parser, entry.node, entry.value_at);
            at = step.end;
            if (step.is_open) holder = entry.node;
            continue :next step.next(nodes[holder].kind);
        },
        .separator => {
            at = try blank_end(parser, at);
            const byte = scan.byte_at(parser.source, at);
            const state = state_of(nodes[holder].kind);
            if (byte == ',') {
                at += 1;
                continue :next state;
            }
            if (byte != closing(state)) return refuse_separator(parser, state, at);
            at += 1;
            if (holder == outermost) return at;
            holder = holder_of(nodes, holder);
            continue :next .separator;
        },
    }
}

/// Where the next value, member or closing bracket starts.
inline fn entry_start(parser: *Parser, state: State, start: usize) Error!usize {
    const at = try blank_end(parser, start);
    return if (at < parser.source.len) at else refuse_separator(parser, state, at);
}

/// Adds an element to an array, or reads a key and adds its member to an inline table.
inline fn add_entry(parser: *Parser, holder: u32, state: State, at: usize) Error!Parser.Member {
    if (state == .member) return parser.add_member_at(holder, at);
    return .{ .node = try parser.add_element(holder, at), .value_at = at };
}

fn refuse_separator(parser: *Parser, state: State, at: usize) Error {
    if (at < parser.source.len) return parser.refuse(at, error.MissingComma); // TOML §Array, §Inline Table
    return parser.refuse(at, if (state == .element) error.UnterminatedArray else error.UnterminatedTable);
}

inline fn closing(state: State) u8 {
    return if (state == .element) ']' else '}';
}

/// The array or the inline table that holds `node`. Between them may stand the tables that a dotted
/// key made inside the inline table.
fn holder_of(nodes: []const node_file.Node, node: u32) u32 {
    var holder = nodes[node].parent;
    while (nodes[holder].marks.origin == .dotted) holder = nodes[holder].parent;
    assert(nodes[holder].marks.origin == .value and holder < node);
    return holder;
}

const Step = struct {
    /// Whether the value is an array or an inline table, of which the opening bracket alone was read.
    is_open: bool,
    /// The byte after what was read.
    end: usize,

    /// What stands after the step, inside a container of kind `holder`.
    inline fn next(self: Step, holder: node_file.Kind) State {
        return if (self.is_open) state_of(holder) else .separator;
    }
};

inline fn read_value(parser: *Parser, node: u32, at: usize) Error!Step {
    const byte = scan.byte_at(parser.source, at);
    if (byte == '[' or byte == '{') {
        parser.set(node, .empty(if (byte == '[') .array else .table, .value, at));
        return .{ .is_open = true, .end = at + 1 };
    }
    return .{ .is_open = false, .end = if (byte == '"') try read_string(parser, node, at, '"') else try read_scalar(parser, node, at) };
}

/// Passes spaces, newlines and comments between the values of an array or an inline table.
inline fn blank_end(parser: *Parser, start: usize) Error!usize {
    const source = parser.source;
    var at = start;
    while (at < source.len) : (at += 1) {
        const byte = source[at];
        if (byte > ' ' and byte != '#') break;
        if (byte != ' ' and byte != '\n') return blank_end_rest(parser, at);
    }
    return at;
}

/// Passes the same, tabs and carriage returns too.
noinline fn blank_end_rest(parser: *Parser, start: usize) Error!usize {
    const source = parser.source;
    var at = start;
    while (at < source.len) {
        switch (source[at]) {
            ' ', '\t', '\n' => at += 1,
            '\r' => at = try parser.carriage_return_end(at),
            '#' => at = try parser.comment_line_end(at),
            else => break,
        }
    }
    return at;
}

/// A number, a date or a time, and the byte after it.
pub const Scalar = struct { value: Value, end: usize };

fn read_scalar(parser: *Parser, node: u32, at: usize) Error!usize {
    const source = parser.source;
    switch (scan.byte_at(source, at)) {
        '\'' => return read_string(parser, node, at, '\''),
        't' => return read_boolean(parser, node, at, "true"),
        'f' => return read_boolean(parser, node, at, "false"),
        '0'...'9' => {
            if (fast_scalar.date_or_time(source, at)) |scalar| return set_scalar(parser, node, scalar);
            if (fast_scalar.number(source, at)) |scalar| return set_scalar(parser, node, scalar);
            return read_date_or_number(parser, node, at);
        },
        '-' => {
            if (fast_scalar.number(source, at)) |scalar| return set_scalar(parser, node, scalar);
            return read_number(parser, node, at);
        },
        '+', 'i', 'n' => return read_number(parser, node, at),
        // TOML §Key/Value Pair: a value follows the equals sign, and a comma or `[` of an array.
        else => return parser.refuse(at, error.InvalidValue),
    }
}

inline fn set_scalar(parser: *Parser, node: u32, scalar: Scalar) usize {
    parser.set(node, scalar.value);
    return scalar.end;
}

inline fn read_string(parser: *Parser, node: u32, at: usize, comptime quote: u8) Error!usize {
    const source = parser.source;
    const start = at + 1;
    const end = scan.plain_end(source, start, quote, .line);
    // Two quotes are the empty string, unless a third one opens a string of many lines.
    const is_whole = scan.byte_at(source, end) == quote and (end != start or scan.byte_at(source, end + 1) != quote);
    if (!is_whole) return read_any_string(parser, node, at, quote);
    const span: node_file.Span = .{ .start = node_file.narrow(start), .len = node_file.narrow(end - start) };
    parser.set(node, .{ .payload = .{ .span = span }, .at = at, .kind = .string });
    return end + 1;
}

/// Reads a string of any form (TOML §String).
noinline fn read_any_string(parser: *Parser, node: u32, at: usize, comptime quote: u8) Error!usize {
    const string = try parser_string.read(parser, at, quote);
    parser.set(node, .{ .payload = .{ .span = string.span }, .at = at, .kind = .string, .unescaped = string.unescaped });
    return string.end;
}

/// TOML §Boolean: "Always lowercase."
inline fn read_boolean(parser: *Parser, node: u32, at: usize, comptime word: []const u8) Error!usize {
    const source = parser.source;
    const is_whole = source.len - at >= word.len and std.mem.eql(u8, source[at..][0..word.len], word);
    if (!is_whole or scan.is_word(scan.byte_at(source, at + word.len))) return parser.refuse(at, error.InvalidValue);
    const payload: node_file.Payload = .{ .integer = @intFromBool(word[0] == 't') };
    parser.set(node, .{ .payload = payload, .at = at, .kind = .boolean });
    return at + word.len;
}

noinline fn read_date_or_number(parser: *Parser, node: u32, at: usize) Error!usize {
    const source = parser.source;
    if (!date_time.starts(source[at..])) return read_number(parser, node, at);
    const end = date_time.text_end(source, at, scan.word_end(source, at));
    const kind = date_time.kind_of(source[at..end]) orelse return parser.refuse(at, error.InvalidDateTime);
    const span: node_file.Span = .{ .start = node_file.narrow(at), .len = node_file.narrow(end - at) };
    parser.set(node, .{ .payload = .{ .span = span }, .at = at, .kind = kind });
    return end;
}

noinline fn read_number(parser: *Parser, node: u32, at: usize) Error!usize {
    const end = scan.word_end(parser.source, at);
    const value = number.read(parser.source[at..end]) catch |reason| return parser.refuse(at, reason);
    switch (value) {
        .integer => |integer| parser.set(node, .{ .payload = .{ .integer = integer }, .at = at, .kind = .integer }),
        .float => |float| parser.set(node, .{ .payload = .{ .float = float }, .at = at, .kind = .float }),
    }
    return end;
}
