//! The parser: one event of a document for each call.

const std = @import("std");
const assert = std.debug.assert;
const characters = @import("../characters.zig");
const constants = @import("../constants.zig");
const Cursor = @import("../cursor.zig").Cursor;
const declaration = @import("../declaration.zig");
const event_module = @import("../event.zig");
const Input = @import("../input.zig").Input;
const memory_module = @import("../memory.zig");
const parser_content = @import("parser_content.zig");
const parser_doctype = @import("parser_doctype.zig");
const parser_prolog = @import("parser_prolog.zig");
const Pending = @import("../pending.zig").Pending;
const platform = @import("platform");
const refusal = @import("../refusal.zig");
const TokenError = @import("../cursor.zig").TokenError;
const utf8 = @import("utf8");

const Error = refusal.Error;
const Event = event_module.Event;

/// What a parser may do with a document.
pub const Options = struct {
    /// The program's one `platform.CpuFeatures.detect()`. The check of the document's UTF-8 takes it.
    features: platform.CpuFeatures,
    /// Whether the parser follows Namespaces in XML. When false, a colon is a letter like any other.
    namespaces: bool = true,
    /// Whether a document may have a document type declaration (XML §2.8). When false, one gives
    /// `error.DoctypeNotAllowed`. Set this to false for a format that has none, since only a document type can declare
    /// entities.
    allow_doctype: bool = true,
    /// The bytes that the entities and the default attributes of a document may add to it.
    entity_bytes_max: u64 = constants.entity_bytes_max_default,
};

/// The part of a document that comes next (XML §2.1, §2.8).
pub const Stage = enum {
    /// Its first byte.
    start,
    /// Before the document type declaration, and after it.
    prolog,
    /// Between the brackets of the document type declaration, and after them.
    subset,
    subset_end,
    /// Inside the root element.
    content,
    /// After the root element.
    epilog,
};

/// Reads a document as a sequence of events. Its fields are the parser's own: a program calls its methods.
pub const Parser = struct {
    memory: memory_module.Memory,
    options: Options,
    input: Input,
    /// The text that the parser reads: the document, or the text of the innermost open entity.
    cursor: Cursor = .{},
    /// The longest token that the parser takes. Text is no token.
    token_len_max: usize,
    stage: Stage = .start,
    version: characters.Version = .@"1.0",

    /// The elements that are open.
    element_count: usize = 0,
    names_len: usize = 0,
    namespace_count: usize = 0,
    /// The namespace of a name with no prefix.
    default_namespace: []const u8 = "",
    /// Whether the last event was an empty-element tag, as `<a/>` (XML §3.1).
    is_empty_element: bool = false,
    is_in_cdata: bool = false,
    /// The bytes of a character that a reference named.
    character: [constants.character_len_max]u8 = undefined,

    declarations: declaration.Table,
    has_doctype: bool = false,
    is_standalone: bool = false,
    /// Whether the document type has a part outside the document, or names a parameter entity. Another
    /// processor may find declarations there that this one does not (XML §4.1).
    may_declare_more: bool = false,
    /// Whether the parser passed such a part without reading it. It then takes no later declaration of an entity or
    /// an attribute, since the part may hold an earlier one of the same name (XML §5.1). A document that says
    /// `standalone="yes"` is the exception.
    has_unread_part: bool = false,
    /// The entities of `Memory.open_entities` whose text the parser reads.
    open_entity_count: usize = 0,
    /// The bytes that entities and default attributes gave to the document.
    entity_bytes: u64 = 0,

    /// Whether the text ends inside the token at the cursor, and the bytes of it that the parser saw.
    is_waiting: bool = false,
    seen_len: usize = 0,
    pending: Pending = .{},
    /// Whether `parser_content.next` may read the next token itself. When false, it calls `next_slow`. It is
    /// false when the next token is not content, and when the parser refused the document, waits or skips.
    can_use_fast_path: bool = false,
    /// The depth at which `skip` ends.
    skip_depth: ?usize = null,
    refused: ?Error = null,

    /// A parser for one document. `memory` stays the program's, and must outlive the parser.
    pub fn init(memory: memory_module.Memory, options: Options) Parser {
        assert(memory.elements.len > 0);
        assert(memory.input.len == 0 or memory.input.len >= constants.input_len_min);
        return .{
            .memory = memory,
            .options = options,
            .input = .{ .features = options.features, .buffer = memory.input },
            .token_len_max = memory.input.len / constants.input_len_per_token_byte,
            .declarations = .{ .slots = memory.declarations, .text = memory.declarations_text },
        };
    }

    /// Takes a whole document, which must stay until the program is done with the parser. Call it once,
    /// before `next`, or call `feed` instead.
    pub fn set_input(self: *Parser, document: []const u8) void {
        self.input.start(document);
        // The document is its own memory, so no token is too long.
        if (self.input.is_direct) self.token_len_max = std.math.maxInt(usize);
    }

    /// Takes the next piece of a document, as much of it as fits, and gives the bytes that it took. When it
    /// took fewer than all, call `next` until it gives `needs_input`, and then `feed` with the rest.
    /// The bytes of earlier events are gone after the call. `Limits.token_len` must not be zero.
    /// After an error, the parser takes all of a piece and reads none of it.
    pub fn feed(self: *Parser, bytes: []const u8) usize {
        assert(self.memory.input.len > 0 and !self.input.is_whole);
        if (self.refused != null) return bytes.len;
        return self.input.feed(self.document_cursor(), bytes);
    }

    /// Says that the last piece of the document came. Do not call `feed` after it. After `set_input` it does nothing.
    pub fn end_input(self: *Parser) void {
        if (!self.input.is_whole) self.input.end(self.document_cursor());
    }

    /// The next event, or null after the end of the document. After an error, each later call gives the same
    /// error.
    pub fn next(self: *Parser) Error!?Event {
        return parser_content.next(.program, self);
    }

    /// `next`, for every state of the parser.
    pub noinline fn next_slow(self: *Parser) Error!?Event {
        @branchHint(.unlikely);
        self.can_use_fast_path = false;
        while (try self.next_unskipped()) |event| {
            const skip_depth = self.skip_depth orelse {
                self.can_use_fast_path = self.stage == .content and event != .needs_input;
                return event;
            };
            if (event == .needs_input) return event;
            if (self.element_count > skip_depth or event != .end_element) continue;
            self.skip_depth = null;
            return event;
        }
        return null;
    }

    /// Passes over the rest of the innermost element that is open. The next event is its `end_element`, or
    /// `needs_input` when the parser needs a piece first. The parser still checks what it passes. Right after a
    /// `start_element`, this passes over that element.
    pub fn skip(self: *Parser) void {
        assert(self.element_count > 0);
        if (self.skip_depth == null) self.skip_depth = self.element_count - 1;
        self.can_use_fast_path = false;
    }

    /// The elements that are open. It counts an element from its `start_element` until its `end_element`.
    pub fn depth(self: *const Parser) usize {
        return self.element_count;
    }

    /// Where the last event starts, or where the document ends. After an error, it is the place of the mistake, or
    /// the start of the tag, comment, processing instruction or declaration that holds it. For
    /// `error.UnsupportedEncoding` and `error.EncodingMismatch`, it is the start of the document. For an event inside
    /// an entity, it is the place of the reference.
    pub fn position(self: *Parser) refusal.Position {
        return self.input.token_position(self.document_cursor().source);
    }

    /// The identifiers of a notation that the document type declares (XML §4.7), or null.
    pub fn notation(self: *const Parser, name: []const u8) ?event_module.ExternalId {
        const found = self.declarations.find(.notation, name) orelse return null;
        return found.external_id;
    }

    /// An unparsed entity that the document type declares (XML §4.2.2), or null. An attribute of the type ENTITY
    /// names one.
    pub fn unparsed_entity(self: *const Parser, name: []const u8) ?event_module.UnparsedEntity {
        const found = self.declarations.find(.entity, name) orelse return null;
        return .{ .external_id = found.external_id, .notation = found.notation orelse return null };
    }

    /// The namespace of the parent of the innermost open element, or no bytes when it has none.
    pub fn parent_namespace(self: *const Parser) []const u8 {
        const parent_count = self.element_count -| 1;
        return if (parent_count > 0) self.memory.elements[parent_count - 1].name.namespace else "";
    }

    fn document_cursor(self: *Parser) *Cursor {
        return if (self.open_entity_count > 0) &self.memory.open_entities[0].return_cursor else &self.cursor;
    }

    fn next_unskipped(self: *Parser) Error!?Event {
        if (self.refused) |reason| return reason;
        while (!self.is_waiting or try self.wait()) {
            if (self.advance()) |event| return event else |reason| switch (reason) {
                error.NeedsMore => try self.start_wait(),
                else => |refused| return self.keep_refusal(refused),
            }
        }
        return .needs_input;
    }

    pub fn keep_refusal(self: *Parser, reason: Error) Error {
        @branchHint(.cold);
        self.can_use_fast_path = false;
        self.refused = reason;
        return reason;
    }

    /// Notes that the text ends inside the token at the cursor.
    fn start_wait(self: *Parser) Error!void {
        const left = self.cursor.source.len - self.cursor.at;
        // XML §4.3.2: a part of the grammar that starts in an entity ends in it.
        if (self.open_entity_count > 0) return self.keep_refusal(if (left > self.token_len_max) error.TokenTooLong else error.EntityNotNested);
        self.note_token(self.cursor.at);
        self.is_waiting = true;
        self.seen_len = @min(left, self.token_len_max);
        self.pending = .{ .kind = if (self.is_in_cdata) .text else .any, .is_in_subset = self.stage == .subset };
    }

    /// Reads more of the document while the token at the cursor needs it. False when the program must give the
    /// next piece.
    fn wait(self: *Parser) Error!bool {
        const can_go_on = self.extend_token() catch |reason| return self.keep_refusal(reason);
        self.is_waiting = !can_go_on;
        return can_go_on;
    }

    /// Reads more of the document until the token at the cursor may be whole, or until nothing more can
    /// change what the parser finds. False when the program must give the next piece.
    fn extend_token(self: *Parser) Error!bool {
        while (!self.pending.may_be_whole(self.view()[self.cursor.at..], self.seen_len)) {
            const is_too_long = self.cursor.source.len - self.cursor.at > self.token_len_max or self.input.has_no_buffer();
            if (is_too_long or self.input.is_final(&self.cursor)) {
                // The parser did not see all of the token yet, and may find something wrong in it. After the
                // root element, a document may end.
                if (self.view().len - self.cursor.at > self.seen_len or self.is_at_end()) return true;
                return self.refuse_cut_token(is_too_long);
            }
            if (!self.input.extend(&self.cursor)) return false;
        }
        return true;
    }

    /// The refusal of a token that never ends.
    fn refuse_cut_token(self: *Parser, is_too_long: bool) Error {
        self.input.token_at = if (is_too_long) self.cursor.at else self.cursor.source.len;
        // XML §2.1: a document holds one whole root element.
        return if (is_too_long) error.TokenTooLong else self.input.refused orelse error.Truncated;
    }

    fn is_at_end(self: *const Parser) bool {
        return self.stage == .epilog and self.cursor.at == self.cursor.source.len and
            self.input.refused == null and self.input.is_final(&self.cursor);
    }

    /// The text from its start to the last byte that a token at the cursor may have.
    pub inline fn view(self: *const Parser) []const u8 {
        const source = self.cursor.source;
        if (source.len - self.cursor.at <= self.token_len_max) return source;
        const end = self.cursor.at + self.token_len_max;
        // The view ends between two characters.
        return if (source[end] < constants.non_ascii_min) source[0..end] else source[0 .. end - utf8.cut_character_len(source[self.cursor.at..end])];
    }

    fn advance(self: *Parser) TokenError!?Event {
        while (!self.is_at_end()) {
            const event = switch (self.stage) {
                .content => try parser_content.next(.parser, self),
                .start => try parser_prolog.start(self),
                .prolog, .epilog => try parser_prolog.next(self),
                .subset => try parser_doctype.next(self),
                .subset_end => try parser_doctype.end(self),
            };
            if (event) |found| return found;
        }
        self.input.token_at = self.cursor.at;
        return null;
    }

    // What the other files of the parser call.

    /// Gives `reason` back, after it notes the place. An entity is wrong where the document names it.
    pub fn refuse(self: *Parser, at: usize, reason: Error) Error {
        self.note_token(at);
        return reason;
    }

    /// Notes the place that `position` gives: the start of a token, or a mistake. Inside an entity, the place stays
    /// that of the reference.
    pub inline fn note_token(self: *Parser, at: usize) void {
        if (self.open_entity_count == 0) self.input.token_at = at;
    }

    /// Counts bytes that the document did not hold itself.
    pub fn count_expansion(self: *Parser, len: usize) Error!void {
        self.entity_bytes += len;
        // No rule of XML: a small document may name an entity that expands to gigabytes.
        if (self.entity_bytes > self.options.entity_bytes_max) return error.EntityLimitExceeded;
    }

    /// Goes on with the text of an entity, and then at `back` in the text that names it.
    pub fn enter_entity(self: *Parser, kind: declaration.Kind, name: []const u8, text: []const u8, back: usize) Error!void {
        self.cursor.at = back;
        try self.open_entity(kind, name, text, self.cursor);
        self.cursor = .{ .source = text };
    }

    /// Opens an entity, and refuses one that is open already.
    pub fn open_entity(self: *Parser, kind: declaration.Kind, name: []const u8, text: []const u8, back: Cursor) Error!void {
        for (self.memory.open_entities[0..self.open_entity_count]) |open| {
            // XML §4.1: no entity holds itself.
            if (open.kind == kind and std.mem.eql(u8, open.name, name)) return error.RecursiveEntity;
        }
        if (self.open_entity_count == self.memory.open_entities.len) return error.EntitiesTooDeep;
        try self.count_expansion(text.len);
        self.memory.open_entities[self.open_entity_count] = .{ .kind = kind, .name = name, .return_cursor = back, .depth = self.element_count };
        self.open_entity_count += 1;
    }

    /// Whether the parser reads the text of a parameter entity, which holds each other entity that is open.
    pub fn is_in_parameter_entity(self: *const Parser) bool {
        return self.open_entity_count > 0 and self.memory.open_entities[0].kind == .parameter_entity;
    }

    /// Whether a carriage return is a line end (XML §2.11). The text of an entity holds one only where a reference
    /// put it there.
    pub inline fn has_line_ends(self: *const Parser) bool {
        return self.open_entity_count == 0;
    }

    pub fn leave_entity(self: *Parser) void {
        assert(self.open_entity_count > 0 and self.cursor.at == self.cursor.source.len);
        self.open_entity_count -= 1;
        self.cursor = self.memory.open_entities[self.open_entity_count].return_cursor;
    }

    /// Reads the rest of the document by the rules of XML 1.1, which its declaration named.
    pub fn follow_version(self: *Parser) void {
        if (self.version == .@"1.0" or self.input.is_version_1_1) return;
        assert(self.open_entity_count == 0);
        self.input.set_version_1_1(&self.cursor);
        self.token_len_max = self.memory.input.len / constants.input_len_per_token_byte;
    }

    /// Whether the slices of the document move when the parser reads more of it.
    pub fn is_buffered(self: *const Parser) bool {
        return !self.input.is_direct;
    }
};
