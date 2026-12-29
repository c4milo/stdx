//! The content that a declaration allows an element (XML §3.2.1, §3.2.2). The parser checks its grammar alone: it does
//! not validate, so nothing reads the model later.

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("../constants.zig");
const TokenError = @import("../cursor.zig").TokenError;
const Scanner = @import("parser_scanner.zig").Scanner;

/// XML §3.2, production 46.
pub fn read(scanner: *Scanner) TokenError!void {
    if (try scanner.take("EMPTY") or try scanner.take("ANY")) return;
    if (!try scanner.take("(")) return scanner.refuse();
    _ = scanner.skip_spaces();
    if (try scanner.take("#PCDATA")) return read_mixed(scanner);
    try read_children(scanner);
}

/// The rest of a model that starts with `#PCDATA` (XML §3.2.2, production 51).
fn read_mixed(scanner: *Scanner) TokenError!void {
    var has_names = false;
    _ = scanner.skip_spaces();
    while (!try scanner.take(")")) {
        if (!try scanner.take("|")) return scanner.refuse();
        _ = scanner.skip_spaces();
        _ = try scanner.qualified_name();
        _ = scanner.skip_spaces();
        has_names = true;
    }
    // A model that names an element ends with `)*`.
    if (!try scanner.take("*") and has_names) return scanner.refuse();
}

/// The rest of a model of elements, after its first `(` (XML §3.2.1, productions 47 to 50).
fn read_children(scanner: *Scanner) TokenError!void {
    // The mark that parts the items of each open parenthesis, or zero before the first one.
    var separators: [constants.content_model_depth_max]u8 = undefined;
    var depth: usize = 1;
    separators[0] = 0;
    while (depth > 0) {
        _ = scanner.skip_spaces();
        if (try scanner.take("(")) {
            if (depth == separators.len) return error.TooManyDeclarations;
            separators[depth] = 0;
            depth += 1;
            continue;
        }
        _ = try scanner.qualified_name();
        try skip_occurrence(scanner);
        depth = try read_separators(scanner, &separators, depth);
    }
}

/// Reads what follows an item: the ends of parentheses, and the mark before the next item. Gives the depth.
fn read_separators(scanner: *Scanner, separators: *[constants.content_model_depth_max]u8, open: usize) TokenError!usize {
    var depth = open;
    assert(depth > 0 and depth <= separators.len);
    while (depth > 0) {
        _ = scanner.skip_spaces();
        const mark = try scanner.byte();
        if (mark == ')') {
            scanner.at += 1;
            depth -= 1;
            try skip_occurrence(scanner);
            continue;
        }
        const first = separators[depth - 1];
        // XML §3.2.1, productions 49 and 50: one mark parts all the items of a parenthesis.
        if ((mark != '|' and mark != ',') or (first != 0 and first != mark)) return scanner.refuse();
        separators[depth - 1] = mark;
        scanner.at += 1;
        break;
    }
    return depth;
}

/// Passes the `?`, `*` or `+` that may follow an item.
fn skip_occurrence(scanner: *Scanner) TokenError!void {
    switch (try scanner.byte()) {
        '?', '*', '+' => scanner.at += 1,
        else => {},
    }
}
