//! The encoder: one JSON text (RFC 8259 §2 to §7), or one text of a sequence (RFC 7464 §2.2) or
//! of JSON Lines, from the tokens a caller passes in order, one token per call or across several.
//!
//! The encoder places the separators, so a caller passes values, names and the ends of objects and
//! arrays. It writes the insignificant whitespace that `Whitespace` names and no other, so its
//! output is a pure function of the tokens, their input, the framing, the escapes and the
//! whitespace, whatever the output space of each call (invariant 5). What a call cannot write, it
//! leaves in `pending` for the next: a token's opening, an escape, a pair of hex digits, a number,
//! or a token's closing. It counts the spaces that start a line of an indented text in
//! `indent_len` (encoder_whitespace.zig).

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const platform = @import("platform");
const constants = @import("../constants.zig");
const format = @import("../format.zig");
const Claims = @import("../claims.zig").Claims;
const framing_file = @import("../framing.zig");
const Framing = framing_file.Framing;
const Validator = @import("utf8").Validator;
const Containers = @import("../containers.zig").Containers;
const Number = @import("../number.zig").Number;
const wide = @import("../wide.zig");
const content = @import("encoder_content.zig");
const fast = @import("encoder_fast.zig");
const batch = @import("encoder_batch.zig");
const layout = @import("encoder_whitespace.zig");
const token_loop = @import("encoder_loop/encoder_loop.zig");

/// Whether the octets of a name, a string, a hex string or a number end with a call's input.
pub const Piece = framing_file.Piece;

/// One token of the text, in the order RFC 8259's grammar puts it (§2 to §5).
pub const Token = union(enum) {
    begin_object,
    end_object,
    begin_array,
    end_array,
    /// A member's name (RFC 8259 §4): a string of the call's input, which must be UTF-8.
    name: Piece,
    /// A string (RFC 8259 §7) of the call's input, which must be UTF-8.
    string: Piece,
    /// A string of two lowercase hexadecimal digits for each octet of the call's input, the more
    /// significant first.
    hex: Piece,
    /// A number (RFC 8259 §6) whose text is the call's input.
    number: Piece,
    unsigned: u64,
    signed: i64,
    /// A fixed-point decimal, written with its fraction's digits.
    decimal: format.Decimal,
    /// The literal name `true` or `false` (RFC 8259 §3).
    boolean: bool,
    /// The literal name `null` (RFC 8259 §3).
    null,
};

/// The kind of a token, with no value.
pub const Kind = std.meta.Tag(Token);

/// The characters of a name or a string that the encoder writes as escapes.
pub const Escapes = enum(u8) {
    /// The quotation mark, the reverse solidus and the controls U+0000 to U+001F, which RFC 8259
    /// §7 requires.
    required,
    /// Also DEL, the C1 controls U+0080 to U+009F, U+2028 and U+2029, as `\u` and four lowercase
    /// digits (decision 94). A terminal that shows the text then gets no control character from
    /// a string. Each token then takes the checked path, which writes these escapes alone.
    controls_and_separators,
    /// Also DEL and each character outside ASCII, so a string goes out in printable ASCII alone
    /// (decision 98 as amended). A character past U+FFFF goes out as a surrogate pair, two such
    /// escapes. Each token takes the checked path here too.
    non_ascii,
};

/// The insignificant whitespace the encoder writes between tokens (decision 98).
pub const Whitespace = layout.Whitespace;

/// Every way a caller's input breaks RFC 8259, and the one limit the encoder sets.
pub const Error = error{
    /// A name or a string holds octets that are not UTF-8 (RFC 8259 §8.1, RFC 3629 §4).
    InvalidUtf8,
    /// A number's text is not one number of RFC 8259 §6's grammar.
    InvalidNumber,
    /// An object or an array opened past `constants.depth_max` levels (RFC 8259 §9).
    DepthTooLarge,
};

/// Where the next token goes in RFC 8259's grammar.
pub const Position = enum(u8) {
    /// Before the text's value.
    text_start,
    /// After `{`: a name, or `}`.
    object_first,
    /// After a member's value: a value separator and a name, or `}`.
    object_next,
    /// After a name: the member's value.
    member_value,
    /// After `[`: a value, or `]`.
    array_first,
    /// After an element: a value separator and a value, or `]`.
    array_next,
    /// After the text's value: no token.
    text_end,
};

/// The part of the token in progress that a call writes next.
const Part = enum(u8) { between_tokens, indent, opening, content, closing, done, refused };

pub const Encoder = struct {
    /// The kind of each open container.
    containers: Containers,
    depth: u16,
    position: Position,
    framing: Framing,
    escapes: Escapes,
    whitespace: Whitespace,
    /// Whether the text takes the required escapes and no whitespace. Claims J9, J11 and J15
    /// write such a text alone, and each reads this one byte before it takes a token.
    plain: bool,
    /// The spaces still to write before the opening of the token in progress, while `part` is
    /// `indent`.
    indent_len: u16,
    part: Part,
    /// The token in progress, while `part` is `opening`, `content` or `closing`.
    kind: Kind,
    /// Whether the token in progress ends the text.
    ends_text: bool,
    /// Octets a call has to write before any other: `pending[written..len]`.
    pending: [constants.pending_len_max]u8,
    pending_len: u8,
    pending_written: u8,
    /// Where the validation of a name's or a string's octets stands (RFC 3629 §4).
    utf8: Validator,
    /// The octets of the character in progress, `character[0..character_len]`, which each
    /// `Escapes` but `.required` holds until the character is whole.
    character: [constants.utf8_len_max]u8,
    character_len: u8,
    /// Where a number's text stands in RFC 8259 §6's grammar.
    number: Number,
    /// The widest vector the caller's CPU features allow the vector paths (claim J7).
    level: wide.Level,

    /// Starts a text, with the escapes and the whitespace it writes and the CPU features the
    /// caller detected once or took from the build target (`platform.CpuFeatures`). `init` again
    /// after `done` or after an error. An indented text holds line feeds, so `Framing.lines` with
    /// `Whitespace.indent_2` is a programmer error.
    pub fn init(self: *Encoder, framing: Framing, escapes: Escapes, whitespace: Whitespace, features: platform.CpuFeatures) void {
        assert(framing != .lines or whitespace == .minified);
        self.* = .{
            .containers = .empty,
            .depth = 0,
            .position = .text_start,
            .framing = framing,
            .escapes = escapes,
            .whitespace = whitespace,
            .plain = escapes == .required and whitespace == .minified,
            .indent_len = 0,
            .part = .between_tokens,
            .kind = .null,
            .ends_text = false,
            .pending = undefined,
            .pending_len = 0,
            .pending_written = 0,
            .utf8 = .{},
            .character = undefined,
            .character_len = 0,
            .number = .{},
            .level = .of(features),
        };
    }

    /// Writes as much of `token` into `output` as fits, with the octets `input` holds of a name, a
    /// string, a hex string or a number (decision 11). The status is:
    /// - `needs_input` when the token is written, or all of `input` is taken and the token goes on
    ///   in the next call's (`Piece.more`), and the text is not finished;
    /// - `needs_space` when `output` is full first: call again with the same token and the input
    ///   not consumed;
    /// - `done` when the token ended the text.
    ///
    /// Tokens come in the order RFC 8259's grammar allows, and a token that takes no octets comes
    /// with an empty `input`: anything else is a programmer error that an assertion catches.
    pub fn encode(self: *Encoder, token: Token, input: []const u8, output: []u8) Error!codec.Progress {
        return self.encode_with(.{}, token, input, output);
    }

    /// `encode`, with the claims the tests and the benchmark switch (claims.zig).
    pub fn encode_with(self: *Encoder, comptime claims: Claims, token: Token, input: []const u8, output: []u8) Error!codec.Progress {
        codec.check_entry(input, output);
        // A call after `done` or after an error, without `init`, is a programmer error.
        assert(self.part != .done and self.part != .refused);
        assert(input.len == 0 or takes_input(token));
        // The token loop writes the escapes of `Escapes.required` alone, and no whitespace.
        if (claims.encoder_token_entry and self.part == .between_tokens and self.plain) {
            if (whole(self, claims, token, input, output)) |progress| return progress;
        }
        var reader = codec.Reader.init(input);
        var writer = codec.Writer.init(output);
        const status = run(self, comptime after_entry(claims), token, &reader, &writer) catch |err| {
            self.part = .refused;
            return err;
        };
        const progress: codec.Progress = .{ .consumed = reader.consumed(), .written = writer.position, .status = status };
        codec.check_progress(input.len, output.len, progress);
        return progress;
    }

    /// Many tokens a call (decision 33): `encode`'s tokens one after another, from a list of items.
    pub const Item = batch.Item;
    pub const Batch = batch.Batch;
    pub fn encode_batch(self: *Encoder, items: []const Item, output: []u8) Error!Batch {
        return batch.encode_batch_with(self, .{}, items, output);
    }
    pub const encode_batch_with = batch.encode_batch_with;

    /// True when the text has ended.
    pub fn is_done(self: *const Encoder) bool {
        return self.part == .done;
    }

    /// Starts a call. Between tokens, it writes `token` whole on claim J9's fast path, and returns
    /// the status, or opens the token for `run`'s loop. Inside one, the token goes on.
    inline fn start(self: *Encoder, comptime claims: Claims, token: Token, reader: *codec.Reader, writer: *codec.Writer) Error!?codec.Status {
        if (self.part != .between_tokens) {
            assert(self.kind == std.meta.activeTag(token));
            return null;
        }
        // Claim J9 writes the escapes of `Escapes.required` alone, and no whitespace.
        if (claims.encoder_fast_path and self.plain) {
            if (fast.token(self, claims, token, reader, writer)) |status| return status;
        }
        try self.open(token);
        return null;
    }

    /// Starts `token`: checks where it goes, moves the grammar past it, and appends its opening
    /// to `pending`. In an indented text, a token that starts a line appends its line feed and waits
    /// in `indent`: `run` appends its opening once the line's spaces are written.
    fn open(self: *Encoder, token: Token) Error!void {
        const kind = std.meta.activeTag(token);
        assert(allowed(self.position, kind));
        // A string ends between characters, so no character stays held past it.
        assert(self.character_len == 0);
        const opening_depth = self.depth;
        if (kind == .begin_object or kind == .begin_array) {
            // RFC 8259 §9: an implementation may limit the depth of nesting.
            if (self.depth == constants.depth_max) return error.DepthTooLarge;
        }
        if (self.framing == .sequence and self.position == .text_start) append_pending(self, &.{constants.record_separator});
        if (self.position == .object_next or self.position == .array_next) {
            if (kind != .end_object and kind != .end_array) append_pending(self, &.{constants.value_separator});
        }
        const starts_line = self.whitespace != .minified and layout.begin_line(self, kind);
        if (!starts_line) self.append_opening(token);
        advance(self, kind);
        assert(self.depth <= opening_depth + 1);
        self.kind = kind;
        self.ends_text = self.position == .text_end;
        self.utf8 = .{};
        self.number = .{};
        self.part = if (starts_line) .indent else .opening;
    }

    /// Appends to `pending` the octets that start `token`: a structural character, a quotation
    /// mark, or the whole text of a number or a literal name.
    fn append_opening(self: *Encoder, token: Token) void {
        var buffer: format.Buffer = undefined;
        switch (token) {
            .begin_object => append_pending(self, &.{constants.begin_object}),
            .end_object => append_pending(self, &.{constants.end_object}),
            .begin_array => append_pending(self, &.{constants.begin_array}),
            .end_array => append_pending(self, &.{constants.end_array}),
            .name, .string, .hex => append_pending(self, &.{constants.quotation_mark}),
            .number => {},
            .unsigned => |value| append_pending(self, format.unsigned(&buffer, value)),
            .signed => |value| append_pending(self, format.signed(&buffer, value)),
            .decimal => |value| append_pending(self, format.decimal(&buffer, value)),
            .boolean => |value| append_pending(self, if (value) constants.literal_true else constants.literal_false),
            .null => append_pending(self, constants.literal_null),
        }
    }

    fn finish(self: *Encoder) codec.Status {
        assert(self.pending_len == 0);
        if (self.ends_text) {
            self.part = .done;
            return .done;
        }
        self.part = .between_tokens;
        return .needs_input;
    }
};

/// Claim J15: `token` whole through the token loop's step, with all of its octets in `input`. Null,
/// with nothing written and the state as it was, when the loop leaves the token to the checked
/// path: an output without the space, a token that goes on in a later call, and every refusal.
inline fn whole(encoder: *Encoder, comptime claims: Claims, token: Token, input: []const u8, output: []u8) ?codec.Progress {
    const item: batch.Item = .{ .token = token, .octets = input };
    var written: usize = 0;
    const taken = @call(.always_inline, token_loop.take, .{ encoder, claims, @as(*const [1]batch.Item, &item), output, &written });
    if (taken == 0) return null;
    return .{ .consumed = input.len, .written = written, .status = if (encoder.part == .done) .done else .needs_input };
}

/// The claims the checked path takes a token with once J15's step left it: the step writes every
/// token J9's fast path writes, so J9 would only try the token again and fail.
fn after_entry(claims: Claims) Claims {
    var run_claims = claims;
    if (claims.encoder_token_entry) run_claims.encoder_fast_path = false;
    return run_claims;
}

/// The call's loop, inline in `encode_with`, its one caller. Out of line, as LLVM left it in
/// the benchmark's build with every claim off, where it had a second caller, each token paid a
/// call of its own.
pub inline fn run(encoder: *Encoder, comptime claims: Claims, token: Token, reader: *codec.Reader, writer: *codec.Writer) Error!codec.Status {
    if (try encoder.start(claims, token, reader, writer)) |status| return status;
    if (encoder.part == .indent and !start_line(encoder, token, writer)) return .needs_space;
    for (0..constants.token_parts) |_| {
        if (!write_pending(encoder, writer)) return .needs_space;
        switch (encoder.part) {
            .opening => if (takes_input(token)) {
                encoder.part = .content;
            } else close_token(encoder),
            .content => {
                // Out of line, so a name's or a string's octets that need the checked path
                // compile alike whatever else the build inlines: bench-json at 1dde0ba ran long
                // strings 4% to 8% faster on the N2 with any one claim off, J7's included,
                // which the N2 never takes (design §8 step 18).
                if (try @call(.never_inline, content.write, .{ claims, encoder, piece_of(token), reader, writer })) |status| return status;
                close_token(encoder);
            },
            .closing => return encoder.finish(),
            .between_tokens, .indent, .done, .refused => unreachable,
        }
    }
    // The closing ends every token, and a call reaches it within the parts it passes.
    unreachable;
}

/// Writes the line feed and the spaces of a token that starts a line, then appends the token's
/// opening. False when `writer` has no space for all of them: the next call goes on from there.
fn start_line(encoder: *Encoder, token: Token, writer: *codec.Writer) bool {
    assert(encoder.part == .indent);
    if (!layout.write_indent(encoder, writer)) return false;
    encoder.append_opening(token);
    encoder.part = .opening;
    return true;
}

/// Moves the grammar past a token of `kind`, which `allowed` let through.
pub fn advance(encoder: *Encoder, kind: Kind) void {
    advance_with(&encoder.position, &encoder.depth, &encoder.containers, kind);
}

/// Appends to `pending` the octets that end the token in progress: a name's quotation mark
/// and name separator, with the space an indented text puts after it, a string's quotation mark, and
/// the line feed after a sequence's text (RFC 7464 §2.2) or a line.
pub fn close_token(encoder: *Encoder) void {
    switch (encoder.kind) {
        .name => append_pending(encoder, layout.name_end(encoder.whitespace)),
        .string, .hex => append_pending(encoder, &.{constants.quotation_mark}),
        else => {},
    }
    if (encoder.ends_text and encoder.framing != .text) append_pending(encoder, &.{constants.line_feed});
    encoder.part = .closing;
}

/// Appends `octets` to `pending`, which the encoder writes before anything else.
pub fn append_pending(encoder: *Encoder, octets: []const u8) void {
    assert(encoder.pending_len + octets.len <= encoder.pending.len);
    @memcpy(encoder.pending[encoder.pending_len..][0..octets.len], octets);
    encoder.pending_len += @intCast(octets.len);
}

/// Writes what `output` takes of the pending octets. Returns whether all of them are written.
pub fn write_pending(encoder: *Encoder, writer: *codec.Writer) bool {
    assert(encoder.pending_written <= encoder.pending_len);
    encoder.pending_written += @intCast(writer.write_partial_short(encoder.pending[encoder.pending_written..encoder.pending_len]));
    if (encoder.pending_written < encoder.pending_len) return false;
    encoder.pending_len = 0;
    encoder.pending_written = 0;
    return true;
}

/// `advance` on the fields it moves, which the token loop keeps in its own locals. A value
/// that is no container's end leaves the position its own position names: its container is an
/// object after a name, an array at an array's first or next value, and none at the text's start.
pub inline fn advance_with(position: *Position, depth: *u16, containers: *Containers, kind: Kind) void {
    switch (kind) {
        .begin_object, .begin_array => {
            containers.set(depth.*, kind == .begin_object);
            depth.* += 1;
            position.* = if (kind == .begin_object) .object_first else .array_first;
        },
        .end_object, .end_array => {
            assert(depth.* > 0 and containers.is_object(depth.* - 1) == (kind == .end_object));
            depth.* -= 1;
            position.* = if (depth.* == 0) .text_end else if (containers.is_object(depth.* - 1)) .object_next else .array_next;
        },
        .name => position.* = .member_value,
        else => position.* = switch (position.*) {
            .text_start => .text_end,
            .member_value => .object_next,
            .array_first, .array_next => .array_next,
            .object_first, .object_next, .text_end => unreachable,
        },
    }
}

/// True when a token of `kind` may come at `position` (RFC 8259 §2 to §5).
pub fn allowed(position: Position, kind: Kind) bool {
    return allowed_table[@intFromEnum(position)][@intFromEnum(kind)];
}

/// `allowed_by_grammar` for each position and kind, read in one load: its switches took about 25
/// instructions of each item in the encoder's token loop, which asserts it (design §8 step 18).
const allowed_table = table: {
    const positions = std.enums.values(Position);
    const kinds = std.enums.values(Kind);
    var table: [positions.len][kinds.len]bool = undefined;
    for (positions) |position| {
        for (kinds) |kind| table[@intFromEnum(position)][@intFromEnum(kind)] = allowed_by_grammar(position, kind);
    }
    break :table table;
};

/// The positions a token of `kind` may come at, a bit for each (`allowed`), for a caller that knows
/// the kind at compile time: its check is a shift and a test, with no table to index.
pub fn positions_allowed(comptime kind: Kind) u8 {
    return comptime positions: {
        var mask: u8 = 0;
        for (std.enums.values(Position)) |position| {
            if (allowed_by_grammar(position, kind)) mask |= 1 << @intFromEnum(position);
        }
        break :positions mask;
    };
}

fn allowed_by_grammar(position: Position, kind: Kind) bool {
    return switch (position) {
        .text_start, .member_value => is_value(kind),
        .object_first, .object_next => kind == .name or kind == .end_object,
        .array_first, .array_next => is_value(kind) or kind == .end_array,
        .text_end => false,
    };
}

/// True for a token that starts a value (RFC 8259 §3).
fn is_value(kind: Kind) bool {
    return switch (kind) {
        .end_object, .end_array, .name => false,
        else => true,
    };
}

/// True for a token whose octets come in the call's input.
pub fn takes_input(token: Token) bool {
    return switch (token) {
        .name, .string, .hex, .number => true,
        else => false,
    };
}

fn piece_of(token: Token) Piece {
    return switch (token) {
        .name, .string, .hex, .number => |piece| piece,
        else => unreachable,
    };
}

test {
    _ = content;
    _ = fast;
    _ = batch;
    _ = layout;
    _ = @import("encoder_test.zig");
    _ = @import("encoder_escapes_test.zig");
    _ = @import("encoder_batch_test.zig");
    _ = @import("encoder_loop/encoder_loop.zig");
    _ = @import("encoder_loop/encoder_loop_test.zig");
    _ = @import("encoder_loop/encoder_loop_escapes_test.zig");
    _ = @import("encoder_loop/encoder_loop_plain_test.zig");
    _ = @import("encoder_fast_test.zig");
    _ = @import("text_writer_test.zig");
    _ = @import("text_writer_member_test.zig");
    _ = @import("text_writer_empty_test.zig");
}
