//! The document as the parser sees it: UTF-8 whose characters are checked.
//!
//! A document of XML 1.0 in UTF-8 that a program gives whole stays where it is. The parser copies any other one into
//! `Memory.input`: one that arrives in pieces, one in UTF-16, and one of XML 1.1, whose line ends change.

const std = @import("std");
const assert = std.debug.assert;
const characters = @import("characters.zig");
const constants = @import("constants.zig");
const Cursor = @import("cursor.zig").Cursor;
const line_ends = @import("line_ends.zig");
const platform = @import("platform");
const refusal = @import("refusal.zig");
const utf16 = @import("utf16.zig");

/// The byte order marks (XML §4.3.3, RFC 3629 §6, RFC 2781 §3.2).
const mark_utf8 = "\xEF\xBB\xBF";
const mark_big = "\xFE\xFF";
const mark_little = "\xFF\xFE";

pub const Encoding = enum {
    /// Too few bytes came to tell.
    unknown,
    utf8,
    utf16_little,
    utf16_big,

    /// The encoding that the first bytes of a document tell, and the length of its mark (XML §4.3.3).
    fn of(start: []const u8) struct { Encoding, usize } {
        inline for (.{ mark_utf8, mark_little, mark_big }, .{ .utf8, .utf16_little, .utf16_big }) |mark, encoding| {
            if (std.mem.startsWith(u8, start, mark)) return .{ encoding, mark.len };
            if (std.mem.startsWith(u8, mark, start)) return .{ .unknown, 0 };
        }
        return .{ .utf8, 0 };
    }
};

/// `Input.token_at` when `Input.moved_position` has the place.
const token_moved = std.math.maxInt(usize);

pub const Input = struct {
    features: platform.CpuFeatures,
    /// `Memory.input`.
    buffer: []u8,
    /// The bytes of `buffer` in use. The last ones may be a part of a character.
    filled: usize = 0,
    encoding: Encoding = .unknown,
    /// The bytes that came but that tell no encoding yet, or that are a part of a character of UTF-16.
    carry: [constants.utf16_pair_len]u8 = undefined,
    carry_len: usize = 0,
    /// The part of a whole document that the parser did not take yet.
    document: []const u8 = "",
    /// Whether the program gave the document whole.
    is_whole: bool = false,
    /// Whether the parser reads `document` where it stands.
    is_direct: bool = false,
    /// Whether `document` is all that will come, or the program called `Parser.end_input`.
    has_ended: bool = false,
    /// Whether the rules of XML 1.1 for line ends and control characters hold (XML 1.1 §2.11).
    is_version_1_1: bool = false,
    /// What is wrong with the bytes after the cursor's source.
    refused: ?refusal.Error = null,
    /// Whether half a pair of surrogates came after the bytes of `buffer`.
    has_invalid_utf16: bool = false,
    /// The place in the document where the cursor's source starts.
    base_position: refusal.Position = .{},
    /// The last place that `position` gave, and where it stands in the cursor's source.
    counted: refusal.Position = .{},
    counted_at: usize = 0,
    /// Where the last token of the document starts, or the mistake in it, in the cursor's source, or `token_moved`.
    token_at: usize = 0,
    /// The place of the last token, once its bytes left the cursor's source.
    moved_position: refusal.Position = .{},

    /// Takes a whole document.
    pub fn start(self: *Input, document: []const u8) void {
        assert(self.encoding == .unknown and self.carry_len == 0);
        const encoding, const mark_len = Encoding.of(document);
        // A document of one or two bytes is no document in any encoding, so its bytes are read as UTF-8.
        self.encoding = if (encoding == .unknown) .utf8 else encoding;
        self.is_whole = true;
        self.document = document[mark_len..];
        self.is_direct = self.encoding == .utf8;
        self.has_ended = !self.is_direct and self.document.len == 0;
    }

    /// Whether the cursor's source is all that the parser can ever read.
    pub fn is_final(self: *const Input, cursor: *const Cursor) bool {
        if (self.refused != null) return true;
        if (self.is_direct) return cursor.source.len == self.document.len;
        return self.has_ended and self.carry_len == 0 and cursor.source.len == self.filled;
    }

    /// Whether the parser must copy the document and has no memory for it.
    pub fn has_no_buffer(self: *const Input) bool {
        return self.buffer.len == 0 and !self.is_direct and self.document.len > 0;
    }

    /// Makes more of a whole document visible to the cursor. False when the program must give the next piece.
    pub fn extend(self: *Input, cursor: *Cursor) bool {
        assert(!self.is_final(cursor));
        if (self.is_direct) {
            self.extend_direct(cursor);
            return true;
        }
        if (self.document.len > 0) {
            const taken = self.feed(cursor, self.document);
            self.document = self.document[taken..];
            if (self.document.len == 0) self.end(cursor);
            return true;
        }
        return false;
    }

    fn extend_direct(self: *Input, cursor: *Cursor) void {
        const visible = cursor.source.len;
        const len = @min(constants.checked_len, self.document.len - visible);
        const is_last = visible + len == self.document.len;
        const checked = characters.check(self.document[visible..][0..len], is_last, self.features);
        self.refused = checked.refused;
        cursor.source = self.document[0 .. visible + checked.len];
        assert(checked.len > 0 or checked.refused != null);
    }

    /// Copies as much of `bytes` as fits, and gives how much that is.
    pub fn feed(self: *Input, cursor: *Cursor, bytes: []const u8) usize {
        assert(!self.is_direct and !self.has_ended);
        self.make_space(cursor);
        var taken: usize = 0;
        while (self.encoding == .unknown and taken < bytes.len) : (taken += 1) self.find_encoding(bytes[taken]);
        const free = self.buffer[self.filled..];
        if (self.encoding == .utf8) {
            const len = @min(free.len, bytes.len - taken);
            @memcpy(free[0..len], bytes[taken..][0..len]);
            self.filled += len;
            taken += len;
        } else if (self.encoding != .unknown) {
            taken += self.convert(bytes[taken..]);
        }
        self.check(cursor);
        return taken;
    }

    /// Adds one byte to those that tell the encoding.
    fn find_encoding(self: *Input, byte: u8) void {
        self.carry[self.carry_len] = byte;
        self.carry_len += 1;
        const encoding, const mark_len = Encoding.of(self.carry[0..self.carry_len]);
        if (encoding == .unknown) return;
        self.encoding = encoding;
        if (mark_len == 0) self.fill_from_carry();
        self.carry_len = 0;
    }

    /// Reads the bytes that told no encoding as UTF-8.
    fn fill_from_carry(self: *Input) void {
        assert(self.filled == 0);
        @memcpy(self.buffer[0..self.carry_len], self.carry[0..self.carry_len]);
        self.filled = self.carry_len;
    }

    /// Takes UTF-16, and gives how many bytes it took. It takes all of them when they are wrong.
    fn convert(self: *Input, bytes: []const u8) usize {
        const endian: std.builtin.Endian = if (self.encoding == .utf16_little) .little else .big;
        var taken = self.finish_character(bytes, endian);
        if (self.has_invalid_utf16) return bytes.len;
        // The bytes ended inside the character that the carry holds, or the buffer is full.
        if (self.carry_len > 0) return taken;
        taken += self.convert_to_buffer(bytes[taken..], endian);
        if (self.has_invalid_utf16) return bytes.len;
        const left = bytes[taken..];
        const has_space = self.buffer.len - self.filled >= constants.character_len_max;
        if (left.len >= constants.utf16_pair_len or (left.len >= constants.utf16_unit_len and !has_space)) return taken;
        @memcpy(self.carry[0..left.len], left);
        self.carry_len = left.len;
        return bytes.len;
    }

    /// Completes the character that the last piece cut, a byte at a time, and gives the bytes that it took.
    fn finish_character(self: *Input, bytes: []const u8, endian: std.builtin.Endian) usize {
        var taken: usize = 0;
        while (self.carry_len > 0 and taken < bytes.len and !self.has_invalid_utf16) : (taken += 1) {
            if (self.buffer.len - self.filled < constants.character_len_max) break;
            self.carry[self.carry_len] = bytes[taken];
            self.carry_len += 1;
            if (self.convert_to_buffer(self.carry[0..self.carry_len], endian) > 0) self.carry_len = 0;
        }
        return taken;
    }

    fn convert_to_buffer(self: *Input, bytes: []const u8, endian: std.builtin.Endian) usize {
        const converted = utf16.convert(bytes, endian, self.buffer[self.filled..]);
        self.filled += converted.written;
        self.has_invalid_utf16 = converted.has_unpaired_surrogate;
        return converted.read;
    }

    /// Says that no byte follows.
    pub fn end(self: *Input, cursor: *Cursor) void {
        self.has_ended = true;
        if (self.encoding == .unknown) {
            self.encoding = .utf8;
            self.fill_from_carry();
            self.carry_len = 0;
        }
        self.has_invalid_utf16 = self.has_invalid_utf16 or self.carry_len > 0;
        self.check(cursor);
    }

    /// Checks the bytes of the buffer that the cursor does not see yet, and shows it those that are right.
    fn check(self: *Input, cursor: *Cursor) void {
        if (self.refused != null) return;
        const visible = cursor.source.len;
        const fresh = self.buffer[visible..self.filled];
        const checked = characters.check(fresh, self.has_ended or self.has_invalid_utf16, self.features);
        self.refused = checked.refused;
        self.show(cursor, visible, checked.len);
        if (self.has_invalid_utf16 and self.refused == null) self.refused = error.InvalidUtf16;
    }

    /// Shows the cursor `len` more bytes, after the changes that XML 1.1 asks for.
    fn show(self: *Input, cursor: *Cursor, visible: usize, len: usize) void {
        var shown = visible + len;
        if (self.is_version_1_1) {
            const rewritten = line_ends.rewrite(self.buffer[0..shown], visible);
            // The refusal of a character stands before what is wrong after it.
            if (rewritten.has_invalid_character) self.refused = error.InvalidCharacter;
            const rest = self.buffer[shown..self.filled];
            shown = rewritten.len;
            @memmove(self.buffer[shown..][0..rest.len], rest);
            self.filled = shown + rest.len;
        }
        cursor.source = self.buffer[0..shown -| @intFromBool(self.holds_return(visible, shown))];
    }

    /// Whether the last byte to show is a carriage return that the next character may change (XML 1.1 §2.11).
    fn holds_return(self: *const Input, visible: usize, shown: usize) bool {
        const may_have_more = !self.has_ended and self.refused == null and !self.has_invalid_utf16;
        return self.is_version_1_1 and may_have_more and shown > visible and self.buffer[shown - 1] == '\r';
    }

    /// The place of the byte `at` of `source`, the cursor's source. It counts the lines from the place before, so
    /// to ask for the place of each event takes time that grows with the document's length alone.
    pub fn position(self: *Input, source: []const u8, at: usize) refusal.Position {
        if (at < self.counted_at) return self.base_position.after(source[0..at]);
        self.counted = self.counted.after(source[self.counted_at..at]);
        self.counted_at = at;
        return self.counted;
    }

    /// The place of the last token.
    pub fn token_position(self: *Input, source: []const u8) refusal.Position {
        return if (self.token_at == token_moved) self.moved_position else self.position(source, self.token_at);
    }

    /// Counts the bytes before the cursor, which leave its source, and keeps the place of the last token.
    fn pass(self: *Input, cursor: *const Cursor) void {
        self.moved_position = self.token_position(cursor.source);
        self.token_at = token_moved;
        self.base_position = self.position(cursor.source, cursor.at);
        self.counted = self.base_position;
        self.counted_at = 0;
    }

    /// Moves the unread bytes to the front of the buffer in two cases. The buffer is full, or at least as many read
    /// bytes come before them.
    fn make_space(self: *Input, cursor: *Cursor) void {
        const left = self.filled - cursor.at;
        const is_full = self.buffer.len - self.filled < constants.character_len_max;
        if (cursor.at == 0 or (cursor.at < left and !is_full)) return;
        self.pass(cursor);
        const visible = cursor.source.len - cursor.at;
        @memmove(self.buffer[0..left], self.buffer[cursor.at..self.filled]);
        self.filled = left;
        cursor.* = .{ .source = self.buffer[0..visible] };
    }

    /// Reads the rest of the document by the rules of XML 1.1. The document says its version before any
    /// character that the two versions treat differently.
    pub fn set_version_1_1(self: *Input, cursor: *Cursor) void {
        assert(!self.is_version_1_1);
        self.is_version_1_1 = true;
        if (self.is_direct) {
            self.pass(cursor);
            self.document = self.document[cursor.at..];
            self.is_direct = false;
            self.refused = null;
            self.filled = 0;
            cursor.* = .{ .source = self.buffer[0..0] };
            if (self.document.len == 0) self.end(cursor);
            return;
        }
        self.show(cursor, cursor.at, cursor.source.len - cursor.at);
    }
};

const testing = std.testing;

test "position counts again for a place before the last one" {
    const source = "a\nbc\nd";
    var input: Input = .{ .features = .target(), .buffer = &.{} };
    try testing.expectEqual(refusal.Position{ .offset = 6, .line = 3, .column = 2 }, input.position(source, 6));
    try testing.expectEqual(refusal.Position{ .offset = 3, .line = 2, .column = 2 }, input.position(source, 3));
    input.pass(&.{ .source = source, .at = 3 });
    try testing.expectEqual(refusal.Position{ .offset = 4, .line = 2, .column = 3 }, input.position(source[3..], 1));
}
