//! fuzz_input: the entries of a fuzz property's corpus, written in the form `std.testing.Smith`
//! reads (decision 90). `zig build test` runs each property over each entry of its corpus, and Zig's
//! fuzzer starts from each entry. Both read the entry through a Smith.
//!
//! A Smith reads a slice as its length, in four bytes, little-endian, and then that many bytes,
//! cut at the end of the input. It reads an integer as eight bytes, little-endian. So it reads the
//! first four bytes of plain text as a length, which for most text passes the end: "Wikipedia"
//! reads as "pedia", and "Zg==" as an empty slice. A corpus of plain text gives its property none
//! of its seeds as written, and no test fails. The `fuzz-seeds` rule of tools/lint refuses such a
//! corpus.
//!
//! The module imports nothing, and only tests call it. Each module that holds a fuzz property
//! imports it (design §3). Its folder is under `src/testing/`, which holds the test-only modules
//! (decision 90 as amended).

const std = @import("std");

/// The bytes of a slice's length in an entry (`std.testing.Smith.slice`): an entry of `n` bytes
/// takes `slice_len_len + n` bytes.
pub const slice_len_len = @sizeOf(u32);
/// The bytes of an integer in an entry (`std.testing.Smith.value`).
const value_len = @sizeOf(u64);
/// The comptime branches `repeat` may take beyond one for each byte it copies: Zig's default quota.
const repeat_branch_quota_min = 1000;

/// The entry that `smith.slice` reads as `bytes`.
pub fn slice(comptime bytes: []const u8) *const [slice_len_len + bytes.len]u8 {
    return comptime entry: {
        std.debug.assert(bytes.len <= std.math.maxInt(u32));
        const written = std.mem.toBytes(std.mem.nativeToLittle(u32, bytes.len)) ++ bytes[0..bytes.len].*;
        break :entry &written;
    };
}

/// The entry that `smith.slice` reads as `bytes`, written into the start of `entry`, for a seed a
/// test builds as it runs. `entry` holds at least `slice_len_len + bytes.len` bytes.
pub fn slice_into(entry: []u8, bytes: []const u8) []const u8 {
    std.debug.assert(bytes.len <= std.math.maxInt(u32));
    std.debug.assert(entry.len >= slice_len_len + bytes.len);
    std.mem.writeInt(u32, entry[0..slice_len_len], @intCast(bytes.len), .little);
    @memcpy(entry[slice_len_len..][0..bytes.len], bytes);
    return entry[0 .. slice_len_len + bytes.len];
}

/// The entry that `smith.value`, `smith.index` and `smith.valueRangeAtMost` of an unsigned
/// integer read as `number`.
pub fn value(comptime number: u64) *const [value_len]u8 {
    return comptime entry: {
        const written = std.mem.toBytes(std.mem.nativeToLittle(u64, number));
        break :entry &written;
    };
}

/// The corpus of a property whose first read is a slice: for each of `texts`, the entry that
/// `smith.slice` reads as that text.
pub fn slices(comptime texts: []const []const u8) *const [texts.len][]const u8 {
    return comptime corpus: {
        var entries: [texts.len][]const u8 = @splat("");
        for (texts, &entries) |text, *entry| entry.* = slice(text);
        const written = entries;
        break :corpus &written;
    };
}

/// `text` written `count` times, end to end, as a string built at compile time: the text of a
/// seed or a test that Zig 0.16 wrote with `**`, which Zig 0.17 removed (decision 96). It is inline,
/// so that the caller gets a value known at compile time.
pub inline fn repeat(comptime text: []const u8, comptime count: usize) *const [text.len * count:0]u8 {
    const repeated = comptime build: {
        @setEvalBranchQuota((text.len + 1) * count + repeat_branch_quota_min);
        var out: [text.len * count:0]u8 = @splat(0);
        for (0..count) |index| @memcpy(out[index * text.len ..][0..text.len], text);
        break :build out;
    };
    return &repeated;
}

// Tests.

const testing = std.testing;

test "a Smith reads a slice's entry as its bytes, and plain text without its first four bytes" {
    var buffer: [16]u8 = undefined;
    var written: testing.Smith = .{ .in = slice("Wikipedia") };
    try testing.expectEqualStrings("Wikipedia", buffer[0..written.slice(&buffer)]);
    var plain: testing.Smith = .{ .in = "Wikipedia" };
    try testing.expectEqualStrings("pedia", buffer[0..plain.slice(&buffer)]);
    var short: testing.Smith = .{ .in = "Zg==" };
    try testing.expectEqual(0, short.slice(&buffer));
    // An empty text is an entry of its length alone.
    var empty: testing.Smith = .{ .in = slice("") };
    try testing.expectEqual(0, empty.slice(&buffer));
    try testing.expectEqual(slice_len_len, slice("").len);
}

test "a Smith reads slices and integers in the order an entry joins them" {
    var buffer: [16]u8 = undefined;
    var smith: testing.Smith = .{ .in = slice("ab") ++ slice("cde") ++ value(300) };
    try testing.expectEqualStrings("ab", buffer[0..smith.slice(&buffer)]);
    try testing.expectEqualStrings("cde", buffer[0..smith.slice(&buffer)]);
    try testing.expectEqual(300, smith.value(u64));
    // The entry is spent: each read after it gives the least value.
    try testing.expectEqual(0, smith.value(u64));
}

test "slice_into writes at run time the entry slice writes at compile time" {
    var room: [slice_len_len + 8]u8 = undefined;
    var bytes: [5]u8 = "\x1f\x8b\x08\x00\xff".*;
    const entry = slice_into(&room, &bytes);
    try testing.expectEqualSlices(u8, slice("\x1f\x8b\x08\x00\xff"), entry);
    var buffer: [16]u8 = undefined;
    var smith: testing.Smith = .{ .in = entry };
    try testing.expectEqualSlices(u8, &bytes, buffer[0..smith.slice(&buffer)]);
}

test "slices gives an entry for each text, in order" {
    const texts = [_][]const u8{ "a", "", "bcd" };
    const entries = slices(&texts);
    var buffer: [16]u8 = undefined;
    for (entries, texts) |entry, text| {
        var smith: testing.Smith = .{ .in = entry };
        try testing.expectEqualStrings(text, buffer[0..smith.slice(&buffer)]);
    }
}

test "repeat writes the text end to end, the count of times asked, and ends in a zero" {
    try testing.expectEqualStrings("abab", repeat("ab", 2));
    try testing.expectEqualStrings("", repeat("ab", 0));
    try testing.expectEqual(0, repeat("x", 3)[3]);
    try testing.expectEqual(3 * 501, repeat("//\n", 501).len);
}
