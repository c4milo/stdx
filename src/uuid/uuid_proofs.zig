//! Proofs of `uuid.zig` with sapo under CBMC (decision 97 as amended): each holds for every UUID,
//! every time and every random byte. Only `zig build verify` compiles this file. It reads no constant
//! of the module, so that a wrong one there fails.
const std = @import("std");
const sapo = @import("sapo");
const uuid_module = @import("uuid.zig");
const Uuid = uuid_module.Uuid;

/// The bytes of a UUID (RFC 9562 §4).
const uuid_len = 16;

/// The form of the text: 32 digits in 5 groups, and a hyphen between two groups (RFC 9562 §4).
const form = "00000000-0000-0000-0000-000000000000";
const text_len = form.len;

/// The places of the hyphens in it.
const hyphens = places: {
    var places: [std.mem.count(u8, form, "-")]usize = undefined;
    var from: usize = 0;
    for (&places) |*place| {
        place.* = std.mem.indexOfScalarPos(u8, form, from, '-').?;
        from = place.* + 1;
    }
    break :places places;
};

/// The bits of a digit, and the digits of a byte.
const digit_bits = 4;
const digits_per_byte = 2;
const digit_count = uuid_len * digits_per_byte;

/// The value of the digit `a`.
const digit_a = 10;

/// The bytes of the UUID that hold the version and the variant (RFC 9562 §4), and the bits below the
/// variant.
const version_byte = 6;
const variant_byte = 8;
const variant_shift = 6;
const variant_rfc_9562 = 0b10;

/// Version 7: its number, the nanoseconds of a millisecond, the parts of one that 12 bits count, and
/// the bytes after the variant (RFC 9562 §5.7 and §6.2, method 3).
const version_unix_time = 7;
const nanoseconds_per_millisecond = 1_000_000;
const fraction_parts = 4096;
const random_len = 8;

/// The passes past the bytes of the text: the test that ends the loop, and one to spare.
const unwind_margin = 2;
const text_loops: sapo.Options = .{
    .unwind = text_len + unwind_margin,
    .solver = .cadical,
};

/// The place of the digit `index` in the text: each hyphen before it moves it by one (RFC 9562 §4).
fn digit_place(index: usize) usize {
    var place = index;
    for (hyphens) |hyphen| {
        if (place >= hyphen) place += 1;
    }
    return place;
}

/// The digit `index` of a UUID, the most significant one first.
fn digit_of(uuid: Uuid, index: usize) u4 {
    const byte = uuid.bytes[index / digits_per_byte];
    return @truncate(if (index % digits_per_byte == 0) byte >> digit_bits else byte);
}

/// The value of a digit in either case, or null for another byte (RFC 9562 §4).
fn digit_value(byte: u8) ?u4 {
    return switch (byte) {
        '0'...'9' => @intCast(byte - '0'),
        'a'...'f' => @intCast(byte - 'a' + digit_a),
        'A'...'F' => @intCast(byte - 'A' + digit_a),
        else => null,
    };
}

/// The cause of the first place that breaks RFC 9562 §4, or null for a text to take.
fn refusal(text: []const u8) ?uuid_module.ParseError {
    // RFC 9562 §4: the text has 32 digits and 4 hyphens.
    if (text.len != text_len) return error.InvalidLength;
    for (text, form) |byte, formed| {
        if (formed == '-') {
            // RFC 9562 §4: a hyphen stands between two groups.
            if (byte != '-') return error.InvalidSeparator;
        } else {
            // RFC 9562 §4: every other byte is a hexadecimal digit, in either case.
            if (digit_value(byte) == null) return error.InvalidDigit;
        }
    }
    return null;
}

/// The text holds each digit of the UUID at its place, in lowercase, and the four hyphens.
pub fn proof_write_text() void {
    const uuid = sapo.any(Uuid);
    const text = uuid.write_text();
    const index = sapo.any(usize);
    sapo.assume(index < digit_count);
    sapo.assert(text[digit_place(index)] == "0123456789abcdef"[digit_of(uuid, index)], "each digit stands at its place");
    for (hyphens) |hyphen| sapo.assert(text[hyphen] == '-', "a hyphen stands between two groups");
}

pub const proof_write_text_options = text_loops;

/// `parse` takes a text of any length and any bytes. It gives the UUID that the text names, or the
/// cause at the first place that breaks RFC 9562 §4.
pub fn proof_parse() void {
    var storage: [text_len + 1]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    const cause = refusal(text);
    const uuid = Uuid.parse(text) catch |err| {
        return sapo.assert(cause == @as(?uuid_module.ParseError, err), "the cause is the one of the first wrong place");
    };
    sapo.assert(cause == null, "no other text is taken");
    const index = sapo.any(usize);
    sapo.assume(index < digit_count);
    sapo.assert(digit_of(uuid, index) == digit_value(text[digit_place(index)]).?, "each digit goes to its place");
}

pub const proof_parse_options = text_loops;

/// `parse_lowercase` takes a text of the form of RFC 9562 §4 when no digit in it is uppercase, and no other
/// text. It gives the UUID that the text names.
pub fn proof_parse_lowercase() void {
    const text = sapo.any([text_len]u8);
    var is_lowercase = true;
    for (text) |byte| is_lowercase = is_lowercase and (byte < 'A' or byte > 'Z');
    const uuid = Uuid.parse_lowercase(&text) catch {
        return sapo.assert(refusal(&text) != null or !is_lowercase, "it refuses no lowercase text of the form");
    };
    sapo.assert(is_lowercase, "it takes no uppercase digit");
    const index = sapo.any(usize);
    sapo.assume(index < digit_count);
    sapo.assert(digit_of(uuid, index) == digit_value(text[digit_place(index)]).?, "each digit goes to its place");
}

pub const proof_parse_lowercase_options = text_loops;

/// A UUID and its number name each other, and the first byte is the most significant one.
pub fn proof_int() void {
    const value = sapo.any(u128);
    const uuid: Uuid = .from_int(value);
    sapo.assert(uuid.to_int() == value, "the number comes back");
    const at = sapo.any(usize);
    sapo.assume(at < uuid_len);
    const shift: u7 = @intCast((uuid_len - 1 - at) * @bitSizeOf(u8));
    sapo.assert(uuid.bytes[at] == @as(u8, @truncate(value >> shift)), "the first byte is the most significant one");
}

/// `version` reads the version of RFC 9562's variant alone, and `unix_milliseconds` the time of
/// version 7 alone.
pub fn proof_version() void {
    const uuid = sapo.any(Uuid);
    const is_rfc_9562 = uuid.bytes[variant_byte] >> variant_shift == variant_rfc_9562;
    const version: ?u4 = if (is_rfc_9562) @truncate(uuid.bytes[version_byte] >> digit_bits) else null;
    sapo.assert(uuid.version() == version, "the version stands in the high bits of its byte");
    const milliseconds: ?u48 = if (version == version_unix_time) std.mem.readInt(u48, uuid.bytes[0..version_byte], .big) else null;
    sapo.assert(uuid.unix_milliseconds() == milliseconds, "the time is the first 48 bits");
}

/// A UUID of version 7 holds its time in milliseconds, the fraction and 62 of the random bits. So of
/// two times 245 ns apart, the later one has more parts of 244.14 ns, and its UUID is greater.
pub fn proof_version_7() void {
    const nanoseconds = sapo.any(u64);
    const random = sapo.any([random_len]u8);
    const uuid: Uuid = .version_7(nanoseconds, &random);
    const unit = nanoseconds_per_millisecond;
    sapo.assert(uuid.version() == version_unix_time, "the version is 7");
    sapo.assert(uuid.unix_milliseconds().? == nanoseconds / unit, "the UUID holds its time");
    const fraction: u64 = std.mem.readInt(u16, uuid.bytes[version_byte..variant_byte], .big) % fraction_parts;
    sapo.assert(fraction == nanoseconds % unit * fraction_parts / unit, "the fraction is the part of the millisecond");
    const below_variant = 1 << variant_shift;
    sapo.assert(uuid.bytes[variant_byte] % below_variant == random[0] % below_variant, "it keeps 6 bits of the first random byte");
    const at = sapo.any(usize);
    if (at > 0 and at < random.len) sapo.assert(uuid.bytes[variant_byte + at] == random[at], "it keeps each other random byte");
}

/// Z3 alone ends this proof, whose fraction is a product and a quotient of 64 bits.
pub const proof_version_7_options: sapo.Options = .{ .solver = .z3 };

/// The unit is exact: the UUID counts a millisecond at its last nanosecond, and not at the one before.
pub fn proof_unit() void {
    const random = sapo.any([random_len]u8);
    const before: Uuid = .version_7(nanoseconds_per_millisecond - 1, &random);
    const at: Uuid = .version_7(nanoseconds_per_millisecond, &random);
    sapo.assert(before.unix_milliseconds() == 0 and at.unix_milliseconds() == 1, "a millisecond has a million nanoseconds");
}
