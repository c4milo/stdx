//! How the characters of a text or of a value go into a document: as they are, or as a reference (XML §2.4, §4.1).
//!
//! A parser gives back each character that this file writes. It would read a carriage return as a line feed (XML §2.11).
//! It would read a tab or a line feed in a value as a space (XML §3.3.3). So those become references too.

const std = @import("std");
const assert = std.debug.assert;
const characters = @import("../characters.zig");
const constants = @import("../constants.zig");
const scan = @import("../scan.zig");
const utf8 = @import("utf8");

const block_len = constants.block_len;

/// Where the characters go, and in which version of XML.
pub const Context = struct {
    kind: enum { text, value },
    version: characters.Version,

    /// The lanes that can start a character which needs a reference. `reference_of` decides on each one.
    inline fn stops(comptime context: Context, block: scan.Block) scan.Lanes {
        const has_controls = context.kind == .value or context.version == .@"1.1";
        var lanes = scan.any_of(block, if (context.kind == .value) "&<>\"" else "&<>\r");
        if (has_controls) lanes |= scan.below(block, ' ');
        if (context.version == .@"1.1") lanes |= scan.any_of(block, [_]u8{ constants.delete, c1_lead, separator_lead });
        return lanes;
    }

    /// Whether a character that is no markup needs a reference.
    fn needs_reference(comptime context: Context, code_point: u21) bool {
        // XML §3.3.3: a parser reads a tab and a line feed in a value as spaces.
        const is_space = code_point == '\t' or code_point == '\n';
        return (is_space and context.kind == .value) or characters.is_reference_only(code_point, context.version);
    }
};

/// The first bytes in UTF-8 of U+0080 to U+009F, and of U+2028 (RFC 3629 §3).
const c1_lead = 0xC2;
const separator_lead = 0xE2;

/// The longest reference that `reference_of` gives, `&#x2028;`.
const reference_len_max = 8;
/// The most bytes that one byte of a text becomes, as in `&quot;`.
pub const growth_max = 6;

const Reference = struct {
    bytes: [reference_len_max]u8 = undefined,
    len: usize,
    /// The bytes of the character that it stands for.
    source_len: usize,

    fn of(text: []const u8) Reference {
        var reference: Reference = .{ .len = text.len, .source_len = 1 };
        @memcpy(reference.bytes[0..text.len], text);
        return reference;
    }

    fn numeric(code_point: u21, source_len: usize) Reference {
        var reference: Reference = .{ .len = undefined, .source_len = source_len };
        reference.len = (std.fmt.bufPrint(&reference.bytes, "&#x{X};", .{code_point}) catch unreachable).len;
        return reference;
    }
};

/// The reference for the character at the start of `source`, or null when it goes into the document as it is.
fn reference_of(comptime context: Context, source: []const u8) ?Reference {
    switch (source[0]) {
        '&' => return .of("&amp;"),
        '<' => return .of("&lt;"),
        // Text may not hold `]]>` (XML §2.4). A program can cut `]]>` between two
        // tokens, so each `>` is a reference.
        '>' => return .of("&gt;"),
        '"' => return if (context.kind == .value) .of("&quot;") else null,
        else => {},
    }
    // A stop is always the first byte of its character.
    const len = utf8.character_len(source).?;
    const code_point = utf8.decode(source[0..len]);
    return if (context.needs_reference(code_point)) .numeric(code_point, len) else null;
}

/// How much of a text `write` wrote.
pub const Place = struct {
    /// The bytes of the text.
    taken: usize = 0,
    /// The bytes of the reference for the character at `taken`.
    reference_written: usize = 0,
};

/// Writes all of `source`, and gives the bytes written. `output` must have space for `growth_max` bytes for each byte of
/// `source`. Most texts and values are shorter than a block and need no reference, so one store writes them.
pub inline fn write_all(comptime context: Context, source: []const u8, output: []u8) usize {
    if (source.len <= block_len and output.len >= block_len) {
        const block = scan.load(source, 0);
        if (scan.first_true(context.stops(block)) >= source.len) {
            output[0..block_len].* = block;
            return source.len;
        }
    }
    var place: Place = .{};
    const written = write(context, source, &place, output);
    assert(place.taken == source.len);
    return written;
}

/// Writes as much of `source` from `place` as `output` holds, and gives the bytes written. `source` is UTF-8 with
/// characters that a document may hold.
pub fn write(comptime context: Context, source: []const u8, place: *Place, output: []u8) usize {
    var written: usize = 0;
    // Each round takes a byte of the text at least, or ends the loop.
    while (place.taken < source.len and written < output.len) {
        written += write_run(context, source, place, output[written..]);
        if (place.taken == source.len or written == output.len) break;
        const reference = reference_of(context, source[place.taken..]) orelse {
            output[written] = source[place.taken];
            place.taken += 1;
            written += 1;
            continue;
        };
        const left = reference.bytes[place.reference_written..reference.len];
        const len = @min(left.len, output.len - written);
        @memcpy(output[written..][0..len], left[0..len]);
        written += len;
        place.reference_written += len;
        if (place.reference_written < reference.len) break;
        place.* = .{ .taken = place.taken + reference.source_len };
    }
    assert(place.taken <= source.len);
    return written;
}

/// Copies the bytes before the next stop.
inline fn write_run(comptime context: Context, source: []const u8, place: *Place, output: []u8) usize {
    var written: usize = 0;
    while (source.len - place.taken > 0) {
        const block = scan.load(source, place.taken);
        const space = @min(source.len - place.taken, output.len - written);
        const len = @min(scan.first_true(context.stops(block)), space);
        if (output.len - written >= block_len) {
            output[written..][0..block_len].* = block;
        } else {
            const bytes: [block_len]u8 = block;
            scan.copy(output[written..][0..len], bytes[0..len]);
        }
        written += len;
        place.taken += len;
        if (len < block_len) break;
    }
    return written;
}

const testing = std.testing;

const buffer_len = 512;

const contexts = [_]Context{
    .{ .kind = .text, .version = .@"1.0" },  .{ .kind = .text, .version = .@"1.1" },
    .{ .kind = .value, .version = .@"1.0" }, .{ .kind = .value, .version = .@"1.1" },
};

fn expect_written(comptime context: Context, expected: []const u8, source: []const u8) !void {
    var buffer: [buffer_len]u8 = undefined;
    var place: Place = .{};
    try testing.expectEqualStrings(expected, buffer[0..write(context, source, &place, &buffer)]);
    try testing.expectEqual(Place{ .taken = source.len }, place);
    try testing.expectEqualStrings(expected, buffer[0..write_all(context, source, &buffer)]);
    // Any other sizes of the output give the same bytes.
    for (1..expected.len + 1) |step| {
        place = .{};
        var len: usize = 0;
        while (place.taken < source.len) len += write(context, source, &place, buffer[len..][0..@min(step, buffer.len - len)]);
        try testing.expectEqualStrings(expected, buffer[0..len]);
    }
}

test "markup and the characters that a parser changes become references" {
    const source = "a&b<c>d\"e'f\tg\nh\ri";
    try expect_written(contexts[0], "a&amp;b&lt;c&gt;d\"e'f\tg\nh&#xD;i", source);
    try expect_written(contexts[2], "a&amp;b&lt;c&gt;d&quot;e'f&#x9;g&#xA;h&#xD;i", source);
}

test "XML 1.1 writes its control characters and its line ends as references" {
    const source = "\x01\x1F\x7F\u{80}\u{85}\u{9F}\u{A0}\u{2027}\u{2028}\u{2029}\u{E9}\n";
    try expect_written(contexts[1], "&#x1;&#x1F;&#x7F;&#x80;&#x85;&#x9F;\u{A0}\u{2027}&#x2028;\u{2029}\u{E9}\n", source);
    try expect_written(contexts[3], "&#x1;&#x1F;&#x7F;&#x80;&#x85;&#x9F;\u{A0}\u{2027}&#x2028;\u{2029}\u{E9}&#xA;", source);
    const plain = source[2..];
    try expect_written(contexts[0], plain, plain);
}

test "a reference stands at each place of a text" {
    inline for (contexts) |context| {
        for (0..40) |place| {
            var source: [41]u8 = @splat('a');
            source[place] = '&';
            var expected: [45]u8 = @splat('a');
            expected[place..][0..5].* = "&amp;".*;
            try expect_written(context, &expected, &source);
        }
    }
}

test "no byte becomes more than growth_max bytes" {
    var buffer: [reference_len_max]u8 = undefined;
    inline for (contexts) |context| {
        for (1..constants.code_point_max + 1) |value| {
            if (!characters.is_character(@intCast(value), context.version)) continue;
            const code_point: u21 = @intCast(value);
            const source = buffer[0..utf8.encoded_len(code_point)];
            utf8.encode(code_point, source);
            if (reference_of(context, source)) |reference| try testing.expect(reference.len <= growth_max * source.len);
        }
    }
}
