//! Comments and processing instructions (XML §2.5, §2.6), which stand in the content, around it, and in a document
//! type declaration.

const std = @import("std");
const Event = @import("../event.zig").Event;
const Parser = @import("parser.zig").Parser;
const parser_name = @import("parser_name.zig");
const parser_value = @import("parser_value.zig");
const refusal = @import("../refusal.zig");
const scan = @import("../scan.zig");
const TokenError = @import("../cursor.zig").TokenError;

/// The comment or the processing instruction that starts at `at`, or null when neither does.
pub fn next(self: *Parser, source: []const u8, at: usize) TokenError!?Event {
    if (try parser_name.starts_with(source, at, "<?")) return try instruction(self, source, at);
    if (try parser_name.starts_with(source, at, "<!--")) return try comment(self, source, at);
    return null;
}

/// The comment that starts at `at`.
fn comment(self: *Parser, source: []const u8, at: usize) TokenError!Event {
    const start = at + "<!--".len;
    const end = try find_pair(.comment, source, start, '-');
    // XML §2.5, production 15: `--` stands at the end of a comment alone.
    if (try parser_name.require_byte(source, end + "--".len) != '>') return self.refuse(end, error.InvalidComment);
    const text = try without_returns(self, source[start..end]);
    self.cursor.at = end + "-->".len;
    return .{ .comment = text };
}

/// The processing instruction that starts at `at`.
fn instruction(self: *Parser, source: []const u8, at: usize) TokenError!Event {
    const name_start = at + "<?".len;
    const name_end = try parser_name.ncname_end(self, source, name_start);
    const target = source[name_start..name_end];
    // XML §2.6, production 17: `xml` is no target, in any case of its letters.
    if (std.ascii.eqlIgnoreCase(target, "xml")) return self.refuse(name_start, error.ReservedTarget);
    const start = scan.space_end(source, name_end);
    if (start == name_end and !try parser_name.starts_with(source, name_end, "?>")) {
        // XML §2.6, production 16: white space parts the target from the data.
        return self.refuse(name_end, error.InvalidName);
    }
    const end = try find_pair(.instruction, source, start, '>');
    const data = try without_returns(self, source[start..end]);
    self.cursor.at = end + "?>".len;
    return .{ .processing_instruction = .{ .target = target, .data = data } };
}

/// The place of the first byte that ends a run of `run` and has `second` after it.
fn find_pair(comptime run: scan.Run, source: []const u8, start: usize, second: u8) TokenError!usize {
    var at = scan.run_end(run, source, start);
    while (try parser_name.require_byte(source, at) == '\r' or try parser_name.require_byte(source, at + 1) != second) {
        at = scan.run_end(run, source, at + 1);
    }
    return at;
}

/// `parser_value.without_returns` into `Memory.decoded_text`.
fn without_returns(self: *Parser, source: []const u8) refusal.Error![]const u8 {
    var out: parser_value.Output = .{ .buffer = self.memory.decoded_text, .full_error = error.DecodedTextTooLong };
    return parser_value.without_returns(self, source, &out);
}
