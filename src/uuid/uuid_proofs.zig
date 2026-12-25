//! Proofs of `uuid.zig` with sapo under CBMC (decision 97 as amended): each holds for every UUID,
//! every time and every random byte. `uuid.zig` names this file as `pub const proofs`, and only
//! `zig build verify` compiles it.
const std = @import("std");
const sapo = @import("sapo");
const constants = @import("constants.zig");
const uuid_module = @import("uuid.zig");
const Uuid = uuid_module.Uuid;

/// The bits of a digit, and the digits of a byte.
const digit_bits = 4;
const digits_per_byte = 2;
const digit_count = constants.uuid_len * digits_per_byte;

/// The value of the digit `a`.
const digit_a = 10;

/// The bytes of the UUID that hold the version and the variant (RFC 9562 §4), and the bits below the
/// variant.
const version_byte = 6;
const variant_byte = 8;
const variant_shift = 6;
const variant_rfc_9562 = 0b10;

/// The most that a proof may hold. A smaller limit than sapo's own lets more proofs run at once.
const memory_mib = 1024;

/// The passes past the bytes of the text: the test that ends the loop, and one to spare.
const unwind_margin = 2;
const text_loops: sapo.Options = .{
    .unwind = constants.text_len + unwind_margin,
    .solver = .cadical,
    .memory_mib = memory_mib,
};

fn any_uuid() Uuid {
    return .{ .bytes = sapo.any([constants.uuid_len]u8) };
}

comptime {
    // RFC 9562 §4: the groups have 8, 4, 4, 4 and 12 digits.
    std.debug.assert(std.mem.eql(usize, &constants.hyphens, &.{ 8, 13, 18, 23 }));
}

/// The place of the digit `index` in the text: each hyphen before it moves it by one (RFC 9562 §4).
fn digit_place(index: usize) usize {
    var place = index;
    for (constants.hyphens) |hyphen| {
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

fn is_hyphen(place: usize) bool {
    for (constants.hyphens) |hyphen| {
        if (place == hyphen) return true;
    }
    return false;
}

/// Whether the byte at `place` may stand there in the text of a UUID.
fn is_allowed(text: []const u8, place: usize) bool {
    return if (is_hyphen(place)) text[place] == '-' else digit_value(text[place]) != null;
}

/// The text holds each digit of the UUID at its place, in lowercase, and the four hyphens.
pub fn proof_write_text() void {
    const uuid = any_uuid();
    const text = uuid.write_text();
    const index = sapo.any(usize);
    sapo.assume(index < digit_count);
    sapo.assert(text[digit_place(index)] == "0123456789abcdef"[digit_of(uuid, index)], "each digit stands at its place");
    const place = sapo.any(usize);
    if (place < text.len and is_hyphen(place)) sapo.assert(text[place] == '-', "a hyphen stands between two groups");
}

pub const proof_write_text_options = text_loops;

/// `parse` takes a text of any length and any bytes. It gives the UUID that the text names, or the
/// cause at the first place that breaks RFC 9562 §4.
pub fn proof_parse() void {
    var storage: [constants.text_len + 1]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    const uuid = Uuid.parse(text) catch |err| {
        if (text.len != constants.text_len) return sapo.assert(err == error.InvalidLength, "another length has its own cause");
        const wrong = first_wrong(text) orelse return sapo.assert(false, "a text of the RFC's form is taken");
        const cause: uuid_module.ParseError = if (is_hyphen(wrong)) error.InvalidSeparator else error.InvalidDigit;
        return sapo.assert(err == cause, "the cause is the one of the first wrong place");
    };
    sapo.assert(text.len == constants.text_len and first_wrong(text) == null, "no other text is taken");
    const index = sapo.any(usize);
    sapo.assume(index < digit_count);
    sapo.assert(digit_of(uuid, index) == digit_value(text[digit_place(index)]).?, "each digit goes to its place");
}

pub const proof_parse_options = text_loops;

fn first_wrong(text: []const u8) ?usize {
    for (0..constants.text_len) |place| {
        if (!is_allowed(text, place)) return place;
    }
    return null;
}

/// `version` reads the version of RFC 9562's variant alone, and `unix_milliseconds` the time of
/// version 7 alone.
pub fn proof_version() void {
    const uuid = any_uuid();
    const is_rfc_9562 = uuid.bytes[variant_byte] >> variant_shift == variant_rfc_9562;
    const version: ?u4 = if (is_rfc_9562) @truncate(uuid.bytes[version_byte] >> digit_bits) else null;
    sapo.assert(uuid.version() == version, "the version stands in the high bits of its byte");
    const milliseconds: ?u48 = if (version == constants.version_unix_time) std.mem.readInt(u48, uuid.bytes[0..version_byte], .big) else null;
    sapo.assert(uuid.unix_milliseconds() == milliseconds, "the time is the first 48 bits");
}

/// A UUID of version 7 holds its time in milliseconds, the fraction and 62 of the random bits. So of
/// two times 245 ns apart, the later one has more parts of 244.14 ns, and its UUID is greater.
pub fn proof_version_7() void {
    const nanoseconds = sapo.any(u64);
    const random = sapo.any([constants.random_len]u8);
    const uuid: Uuid = .version_7(nanoseconds, &random);
    const unit = constants.nanoseconds_per_millisecond;
    sapo.assert(uuid.version() == constants.version_unix_time, "the version is 7");
    sapo.assert(uuid.unix_milliseconds().? == nanoseconds / unit, "the UUID holds its time");
    const fraction: u64 = std.mem.readInt(u16, uuid.bytes[version_byte..variant_byte], .big) % constants.fraction_parts;
    const parts = nanoseconds % unit * constants.fraction_parts;
    sapo.assert(fraction * unit <= parts and parts < (fraction + 1) * unit, "the fraction is the part of the millisecond");
    const below_variant = 1 << variant_shift;
    sapo.assert(uuid.bytes[variant_byte] % below_variant == random[0] % below_variant, "it keeps 6 bits of the first random byte");
    const at = sapo.any(usize);
    if (at > 0 and at < random.len) sapo.assert(uuid.bytes[variant_byte + at] == random[at], "it keeps each other random byte");
}

/// Z3 ends this proof, whose fraction is a product and a quotient of 64 bits.
pub const proof_version_7_options: sapo.Options = .{ .solver = .z3, .memory_mib = memory_mib };
