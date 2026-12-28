//! UUIDs (RFC 9562): a new UUID of version 7, and the text of a UUID of any version (decision 99).
//!
//! A UUID of version 7 begins with the Unix time, so UUIDs sort by the time of their creation. The
//! caller gives the time and the random bytes, because stdx reads no clock and no random source.
//!
//! ```zig
//! const id: stdx.uuid.Uuid = .version_7(unix_nanoseconds, &random);
//! const text = id.write_text();
//! ```
const std = @import("std");
const assert = std.debug.assert;
const uuid_constants = @import("constants.zig");

pub const constants = uuid_constants;

pub const ParseError = error{
    /// The text does not have `constants.text_len` bytes.
    InvalidLength,
    /// A place of a hyphen holds another byte.
    InvalidSeparator,
    /// A byte where a digit must be is no hexadecimal digit, or `parse_lowercase` found an uppercase one.
    InvalidDigit,
};

pub const Uuid = struct {
    /// Most significant byte first (RFC 9562 §4), so the order of the bytes is the order of the UUIDs.
    bytes: [uuid_constants.uuid_len]u8,

    /// The UUID whose bits are all 0 (RFC 9562 §5.9). No generator gives it.
    pub const nil: Uuid = .{ .bytes = @splat(0) };

    /// A UUID of version 7 (RFC 9562 §5.7) for the Unix time `unix_nanoseconds`, with 62 bits of
    /// `random`, which come from a cryptographically secure source (RFC 9562 §6.9).
    ///
    /// The time takes 60 bits: the milliseconds, and then the fraction of the millisecond in 4096
    /// parts (RFC 9562 §6.2, method 3). So of two UUIDs made 245 ns apart or more, the later one is
    /// greater. Two that are closer can have either order, and so can two when the clock steps back.
    ///
    /// A reader of the UUID learns when it was made. Do not use one as a secret.
    pub fn version_7(unix_nanoseconds: u64, random: *const [uuid_constants.random_len]u8) Uuid {
        const milliseconds: u48 = @intCast(unix_nanoseconds / uuid_constants.nanoseconds_per_millisecond);
        const fraction: u12 = @intCast(unix_nanoseconds % uuid_constants.nanoseconds_per_millisecond * uuid_constants.fraction_parts / uuid_constants.nanoseconds_per_millisecond);
        const layout: Version7 = .{
            .unix_ts_ms = milliseconds,
            .ver = uuid_constants.version_unix_time,
            .rand_a = fraction,
            .@"var" = variant,
            .rand_b = @truncate(std.mem.readInt(u64, random, .big)),
        };
        const uuid = from_int(@bitCast(layout));
        assert(uuid.version() == uuid_constants.version_unix_time);
        assert(uuid.unix_milliseconds() == milliseconds);
        return uuid;
    }

    /// Reads the text of a UUID of any version. A digit may have either case (RFC 9562 §4).
    pub fn parse(text: []const u8) ParseError!Uuid {
        // RFC 9562 §4: the text is 32 digits in 5 groups, with a hyphen between two groups.
        if (text.len != uuid_constants.text_len) return error.InvalidLength;
        var value: u128 = 0;
        for (text, 0..) |byte, place| {
            if (is_hyphen(place)) {
                // RFC 9562 §4: the groups have 8, 4, 4, 4 and 12 digits.
                if (byte != '-') return error.InvalidSeparator;
                continue;
            }
            // RFC 9562 §4: a digit is 0 to 9, a to f or A to F.
            const digit = std.fmt.charToDigit(byte, digit_base) catch return error.InvalidDigit;
            value = value * digit_base + digit;
        }
        return from_int(value);
    }

    /// Reads the text of a UUID as `parse` does, and refuses an uppercase digit. So each UUID has one
    /// text, and a program that compares texts compares the UUIDs.
    pub fn parse_lowercase(text: []const u8) ParseError!Uuid {
        const uuid = try parse(text);
        // Stricter than RFC 9562 §4, which allows both cases.
        for (text) |byte| if (std.ascii.isUpper(byte)) return error.InvalidDigit;
        return uuid;
    }

    /// The UUID with the bits of `value`. The most significant bits become the first digits of the text.
    pub fn from_int(value: u128) Uuid {
        var uuid: Uuid = undefined;
        std.mem.writeInt(u128, &uuid.bytes, value, .big);
        return uuid;
    }

    /// The bits of the UUID as a number, which sorts as the UUIDs do.
    pub fn to_int(uuid: Uuid) u128 {
        return std.mem.readInt(u128, &uuid.bytes, .big);
    }

    /// The text of the UUID, in lowercase.
    pub fn write_text(uuid: Uuid) [uuid_constants.text_len]u8 {
        var text: [uuid_constants.text_len]u8 = undefined;
        var rest = uuid.to_int();
        var place: usize = text.len;
        while (place > 0) {
            place -= 1;
            if (is_hyphen(place)) {
                text[place] = '-';
                continue;
            }
            text[place] = std.fmt.digitToChar(@intCast(rest % digit_base), .lower);
            rest /= digit_base;
        }
        assert(rest == 0);
        return text;
    }

    /// The version, or null when the UUID has another variant than RFC 9562's (§4.1), as the nil
    /// UUID has.
    pub fn version(uuid: Uuid) ?u4 {
        const layout = uuid.as_version_7();
        return if (layout.@"var" == variant) layout.ver else null;
    }

    /// The Unix time of a UUID of version 7 in milliseconds, or null for another version. Whoever
    /// made the UUID chose it, so it proves no time.
    pub fn unix_milliseconds(uuid: Uuid) ?u48 {
        return if (uuid.version() == uuid_constants.version_unix_time) uuid.as_version_7().unix_ts_ms else null;
    }

    fn as_version_7(uuid: Uuid) Version7 {
        return @bitCast(uuid.to_int());
    }
};

const digit_base = 16;

/// The two bits that say a UUID has the layout of RFC 9562 (§4.1).
const variant: u2 = 0b10;

/// The fields of version 7, by the names of RFC 9562 §5.7, the least significant one first.
const Version7 = packed struct(u128) {
    rand_b: u62,
    @"var": u2,
    rand_a: u12,
    ver: u4,
    unix_ts_ms: u48,
};

fn is_hyphen(place: usize) bool {
    return std.mem.indexOfScalar(usize, &uuid_constants.hyphens, place) != null;
}

const testing = std.testing;

/// The time and the random bits of the example of RFC 9562 §A.6, and its text. The example's
/// `rand_a` is random, so the test gives a time whose fraction has the same 12 bits.
const example_milliseconds = 1_645_557_742_000;
const example_fraction = 0xcc3;
const example_rand_b = 0x18c4dc0c0c07398f;
const example_text = "017f22e2-79b0-7cc3-98c4-dc0c0c07398f";

fn expect_text(expected: []const u8, uuid: Uuid) !void {
    try testing.expectEqualStrings(expected, &uuid.write_text());
}

test "version_7 gives the example of RFC 9562 §A.6" {
    // The first nanosecond of that part of the millisecond.
    const fraction_ns = (example_fraction * uuid_constants.nanoseconds_per_millisecond + uuid_constants.fraction_parts - 1) / uuid_constants.fraction_parts;
    var random: [uuid_constants.random_len]u8 = undefined;
    std.mem.writeInt(u64, &random, example_rand_b, .big);
    const uuid: Uuid = .version_7(example_milliseconds * uuid_constants.nanoseconds_per_millisecond + fraction_ns, &random);
    try expect_text(example_text, uuid);
    try testing.expectEqual(@as(?u48, example_milliseconds), uuid.unix_milliseconds());
}

test "version_7 fills each field at its limits" {
    const zeros: [uuid_constants.random_len]u8 = @splat(0);
    const ones: [uuid_constants.random_len]u8 = @splat(0xff);
    try expect_text("00000000-0000-7000-8000-000000000000", .version_7(0, &zeros));
    try expect_text("00000000-0000-7fff-bfff-ffffffffffff", .version_7(uuid_constants.nanoseconds_per_millisecond - 1, &ones));
    try expect_text("00000000-0001-7000-8000-000000000000", .version_7(uuid_constants.nanoseconds_per_millisecond, &zeros));
    const last: Uuid = .version_7(std.math.maxInt(u64), &zeros);
    try testing.expectEqual(@as(?u48, std.math.maxInt(u64) / uuid_constants.nanoseconds_per_millisecond), last.unix_milliseconds());
}

test "a UUID of a later time is greater, whatever its random bits are" {
    const start = example_milliseconds * uuid_constants.nanoseconds_per_millisecond;
    for ([_]u64{ 245, uuid_constants.nanoseconds_per_millisecond - 1, uuid_constants.nanoseconds_per_millisecond, 1 << 40 }) |step| {
        const earlier: Uuid = .version_7(start, &@splat(0xff));
        const later: Uuid = .version_7(start + step, &@splat(0));
        try testing.expectEqual(.lt, std.mem.order(u8, &earlier.bytes, &later.bytes));
    }
}

test "parse reads each byte of the text, in either case, and write_text gives it back" {
    const text = "01234567-89ab-cdef-0123-456789abcdef";
    const bytes = [_]u8{ 0x01, 0x23, 0x45, 0x67, 0x89, 0xab, 0xcd, 0xef } ** 2;
    for ([_][]const u8{ text, "01234567-89AB-CDEF-0123-456789abCDEF" }) |accepted| {
        const uuid = try Uuid.parse(accepted);
        try testing.expectEqualSlices(u8, &bytes, &uuid.bytes);
        try expect_text(text, uuid);
    }
    try testing.expectEqual(Uuid.nil, try Uuid.parse("00000000-0000-0000-0000-000000000000"));
}

test "parse refuses each other text by its cause" {
    try testing.expectError(error.InvalidLength, Uuid.parse(""));
    try testing.expectError(error.InvalidLength, Uuid.parse(example_text[1..]));
    try testing.expectError(error.InvalidLength, Uuid.parse(example_text ++ "0"));
    for (0..example_text.len) |place| {
        // A sign, an underscore and the bytes beside the digits are no digits.
        for ("+_/:@G`g \x00\xff") |byte| {
            var text = example_text.*;
            text[place] = byte;
            const expected: ParseError = if (is_hyphen(place)) error.InvalidSeparator else error.InvalidDigit;
            try testing.expectError(expected, Uuid.parse(&text));
        }
    }
    var moved = example_text.*;
    std.mem.swap(u8, &moved[8], &moved[9]);
    try testing.expectError(error.InvalidSeparator, Uuid.parse(&moved));
}

test "parse_lowercase takes the text that write_text gives, and refuses an uppercase digit" {
    try testing.expectEqual(try Uuid.parse(example_text), try Uuid.parse_lowercase(example_text));
    try testing.expectError(error.InvalidLength, Uuid.parse_lowercase(example_text[1..]));
    for (example_text, 0..) |byte, place| {
        if (!std.ascii.isLower(byte)) continue;
        var text = example_text.*;
        text[place] = std.ascii.toUpper(byte);
        try testing.expectError(error.InvalidDigit, Uuid.parse_lowercase(&text));
    }
}

test "the first digit of the text is the most significant one of the number" {
    const value = 0x017f22e279b07cc398c4dc0c0c07398f;
    try expect_text(example_text, .from_int(value));
    try testing.expectEqual(value, (try Uuid.parse(example_text)).to_int());
}

test "version reads the RFC's variant alone" {
    const Case = struct { text: []const u8, version: ?u4 };
    const cases = [_]Case{
        .{ .text = "c232ab00-9414-11ec-b3c8-9f6bdeced846", .version = 1 },
        .{ .text = "919108f7-52d1-4320-9bac-f847db4148a8", .version = 4 },
        .{ .text = example_text, .version = 7 },
        .{ .text = "00000000-0000-0000-0000-000000000000", .version = null },
        .{ .text = "ffffffff-ffff-ffff-ffff-ffffffffffff", .version = null },
        .{ .text = "017f22e2-79b0-7cc3-58c4-dc0c0c07398f", .version = null },
    };
    for (cases) |case| {
        const uuid = try Uuid.parse(case.text);
        try testing.expectEqual(case.version, uuid.version());
        try testing.expectEqual(case.version == 7, uuid.unix_milliseconds() != null);
    }
}
