//! The masks of a field that holds personal data (decision 92). `Config.masks` names fields, each
//! with a mask. Each record of the logger then writes the mask's text in place of the value of each
//! field of that name: the fields of a call, and the fields of `init_with`.
//!
//! `.keyed_hash` calls `stdx.crypto.hash.hmac`, so it needs a build with `crypto`. In a build
//! without it, `log` works as before, and a `.keyed_hash` mask is a compile error. A list takes a
//! token for each item (decision 92 as amended on 2026-12-07).

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const json = @import("json");
const stdx_options = @import("stdx_options");
const constants = @import("constants.zig");
const list = @import("list.zig");
const logfmt = @import("logfmt.zig");
const value = @import("value.zig");

/// Whether the build gives `log` the module `crypto`, which `.keyed_hash` calls.
pub const has_crypto = stdx_options.crypto;
const crypto = if (has_crypto) @import("crypto") else struct {};

/// The text of a record in place of a masked value. Each mask is deterministic: one value gives one
/// text (decision 92, **The masks**).
pub const Mask = enum {
    /// The fixed mark `[redacted]`, for each value and for no value.
    redact,
    /// The first `keyed_hash_tag_len` bytes of HMAC-SHA-256 of the value under the program's key,
    /// as lowercase hex digits, and a token for each item of a list. No value writes null, and no
    /// key writes the mark of `.redact`.
    keyed_hash,
};

/// The form of a mask's text: a bare value of `.logfmt`, or a JSON value of `.json`, in which the
/// mark and the token are strings, and no value is `null`.
pub const Form = enum { logfmt, json };

/// A name of `Config.masks`, and the mask of each field of that name.
pub const FieldMask = struct {
    name: []const u8,
    mask: Mask,
};

/// The key of `.keyed_hash`, and the `hash` value of the program's `stdx.crypto` context, which
/// computes the HMAC (decision 92, **The key**).
pub const KeyedHash = if (has_crypto) struct {
    key: [constants.keyed_hash_key_len]u8,
    hash: crypto.hash,
} else @compileError(without_crypto);

/// `Options.keyed_hash`: a key, or none. A build without `crypto` holds nothing.
pub const OptionalKeyedHash = if (has_crypto) ?KeyedHash else void;

/// No key, which a logger with no `.keyed_hash` mask hands each record.
pub const no_keyed_hash: OptionalKeyedHash = if (has_crypto) null else {};

const without_crypto = "decision 92: .keyed_hash needs stdx.crypto: pass .crypto = true to stdx's dependency";

comptime {
    if (has_crypto) {
        assert(constants.keyed_hash_key_len == crypto.hash.sha256_len);
        assert(constants.keyed_hash_tag_len <= crypto.hash.sha256_len);
    }
    // A bare value, which no format quotes.
    assert(logfmt.all_bare(constants.redact_mark));
}

/// Checks `masks`. A name outside decision 94's grammar, a name that a record writes itself, a
/// name twice, and `.keyed_hash` in a build without `crypto` are compile errors that name
/// decision 92.
pub fn check(comptime masks: []const FieldMask) void {
    for (masks, 0..) |field_mask, index| {
        const name = field_mask.name;
        if (!logfmt.is_name(name)) @compileError("decision 92: a masked name outside the grammar: \"" ++ name ++ "\"");
        if (value.is_reserved(name)) @compileError("decision 92: a masked name that a record writes itself: " ++ name);
        if (of(masks[0..index], name) != null) @compileError("decision 92: a name that the masks hold twice: " ++ name);
        if (field_mask.mask == .keyed_hash and !has_crypto) @compileError(without_crypto);
    }
}

/// The mask of the field `name`, or null when `masks` names no such field. A name matches byte for
/// byte.
pub fn of(comptime masks: []const FieldMask, comptime name: []const u8) ?Mask {
    for (masks) |field_mask| {
        if (std.mem.eql(u8, field_mask.name, name)) return field_mask.mask;
    }
    return null;
}

/// Whether `masks` holds a `.keyed_hash`, so that a logger keeps a key.
pub fn needs_key(comptime masks: []const FieldMask) bool {
    for (masks) |field_mask| {
        if (field_mask.mask == .keyed_hash) return true;
    }
    return false;
}

/// Writes the text of `mask` in place of `field_value`, in `form`.
pub fn write(
    writer: *codec.Writer,
    comptime mask: Mask,
    comptime form: Form,
    keyed_hash: *const OptionalKeyedHash,
    field_value: anytype,
    value_len_max: u32,
) error{NoSpaceLeft}!void {
    assert(value_len_max >= constants.value_len_min);
    switch (mask) {
        .redact => try write_mark(writer, form),
        .keyed_hash => if (comptime has_crypto)
            try write_token(writer, form, keyed_hash, field_value, value_len_max)
        else
            @compileError(without_crypto),
    }
}

/// Writes the mark of `.redact`, which a JSON string holds as it is.
fn write_mark(writer: *codec.Writer, comptime form: Form) error{NoSpaceLeft}!void {
    try writer.write_all(comptime quoted(form, constants.redact_mark));
}

/// `text` as a value of `form`: as it is, or in the quotation marks of a JSON string.
fn quoted(comptime form: Form, comptime text: []const u8) []const u8 {
    return switch (form) {
        .logfmt => text,
        .json => "\"" ++ text ++ "\"",
    };
}

/// The bytes of a token: two hex digits for each byte of the tag that it keeps.
pub const token_len = constants.keyed_hash_tag_len * constants.hex_digits_per_byte;

/// What a write of tokens did: it wrote each token, or an HMAC failed.
const Outcome = enum { written, hash_failed };

/// Writes the token of `field_value`, or a token for each item of a list: null for no value, and
/// the mark with no key or when HMAC fails, so a fault never sends a raw value (decision 92,
/// **The key**).
fn write_token(writer: *codec.Writer, comptime form: Form, keyed_hash: *const OptionalKeyedHash, field_value: anytype, value_len_max: u32) error{NoSpaceLeft}!void {
    const key = if (keyed_hash.*) |*present| present else return write_mark(writer, form);
    const start = writer.position;
    switch (try write_tokens(writer, form, key, field_value, value_len_max)) {
        .written => {},
        .hash_failed => {
            // The writer takes back the tokens of a list that went out before the HMAC failed.
            assert(start <= writer.position);
            writer.position = start;
            try write_mark(writer, form);
        },
    }
}

/// Writes the token of `field_value` under `key`, or a token for each item of a list.
fn write_tokens(writer: *codec.Writer, comptime form: Form, key: *const KeyedHash, field_value: anytype, value_len_max: u32) error{NoSpaceLeft}!Outcome {
    switch (comptime value.kind_of(@TypeOf(field_value))) {
        .list => return write_list_tokens(writer, form, key, &field_value, value_len_max),
        .optional => {
            const inner = field_value orelse {
                try writer.write_all(logfmt.null_text);
                return .written;
            };
            return write_tokens(writer, form, key, inner, value_len_max);
        },
        else => {},
    }
    var digits: json.number_text.Buffer = undefined;
    const bytes = value.plain_bytes(&digits, field_value, value_len_max) orelse {
        try writer.write_all(logfmt.null_text);
        return .written;
    };
    const text = token(key, bytes) orelse return .hash_failed;
    // Hex digits are ASCII that a JSON string holds as it is.
    if (form == .json) try writer.write_octet('"');
    try writer.write_all(&text);
    if (form == .json) try writer.write_octet('"');
    return .written;
}

/// Writes a token for each item of the list that `list_value` points at: a logfmt list, as
/// `[token,token]`, or a JSON array of strings. Each token hashes its item as the token of a
/// string does, up to the cut. The tokens take the cut of a list (`list.Cut`), so the tokens and
/// their commas hold `value_len_max` bytes at most (decision 92 as amended on 2026-12-07).
fn write_list_tokens(writer: *codec.Writer, comptime form: Form, key: *const KeyedHash, list_value: anytype, value_len_max: u32) error{NoSpaceLeft}!Outcome {
    var cut = list.cut_of(value_len_max);
    var digits: json.number_text.Buffer = undefined;
    try writer.write_octet('[');
    for (list.items_of(list_value), 0..) |item, index| {
        // No item follows the cut, so no HMAC runs for it.
        if (cut.ended) break;
        const text = token(key, value.plain_bytes(&digits, item, value_len_max).?) orelse return .hash_failed;
        const kept = cut.keep(&text);
        if (index > 0) try writer.write_octet(',');
        if (form == .json) try writer.write_octet('"');
        try writer.write_all(kept.bytes);
        try writer.write_all(list.mark(kept));
        if (form == .json) try writer.write_octet('"');
    }
    try writer.write_octet(']');
    return .written;
}

/// The token of `bytes`: the first `keyed_hash_tag_len` bytes of HMAC-SHA-256 of `bytes` under the
/// key, as lowercase hex digits. Null when the HMAC fails.
fn token(key: *const KeyedHash, bytes: []const u8) ?[token_len]u8 {
    var tag: [crypto.hash.sha256_len]u8 = undefined;
    key.hash.hmac(&tag, &.{ .algorithm = .sha256, .key = &key.key, .message = bytes }) catch return null;
    var text: [token_len]u8 = undefined;
    var writer: codec.Writer = .init(&text);
    // `text` holds each digit of the tag that a token keeps.
    logfmt.write_hex(&writer, tag[0..constants.keyed_hash_tag_len], token_len) catch unreachable;
    assert(writer.written().len == token_len);
    return text;
}

// Tests. Those of `.keyed_hash` are in mask_crypto_test.zig, which a build with `crypto` runs.

const testing = std.testing;

/// The space of each value that a test writes.
const test_buffer_len = 64;

fn expect_redacted(field_value: anytype) !void {
    var buffer: [test_buffer_len]u8 = undefined;
    var writer: codec.Writer = .init(&buffer);
    try write(&writer, .redact, .logfmt, &no_keyed_hash, field_value, constants.value_len_max_default);
    try testing.expectEqualStrings("[redacted]", writer.written());
    var json_writer: codec.Writer = .init(&buffer);
    try write(&json_writer, .redact, .json, &no_keyed_hash, field_value, constants.value_len_max_default);
    try testing.expectEqualStrings("\"[redacted]\"", json_writer.written());
}

test "redact writes the mark for each kind of value and for no value" {
    const absent: ?[]const u8 = null;
    try expect_redacted("alice@example.com");
    try expect_redacted("");
    try expect_redacted(@as(u64, 4111));
    try expect_redacted(-1);
    try expect_redacted(true);
    try expect_redacted(error.Refused);
    try expect_redacted(value.Hex{ .bytes = "\x00\xff" });
    try expect_redacted(absent);
    try expect_redacted(null);
}

test "a name matches byte for byte, and a mask list may be empty" {
    const masks = [_]FieldMask{ .{ .name = "email", .mask = .redact }, .{ .name = "card", .mask = .redact } };
    try testing.expectEqual(Mask.redact, comptime of(&masks, "card").?);
    try testing.expectEqual(null, comptime of(&masks, "e_mail"));
    try testing.expectEqual(null, comptime of(&masks, "Email"));
    try testing.expectEqual(null, comptime of(&.{}, "email"));
    try testing.expect(!comptime needs_key(&masks));
    comptime check(&masks);
    comptime check(&.{});
}
