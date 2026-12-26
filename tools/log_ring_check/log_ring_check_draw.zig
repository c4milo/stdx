//! The rounds and the records of `log_ring_check.zig`, each drawn from a seed. The producer and the
//! check draw each record again from its round's seed and its index, so the two get the same
//! record with no state that the threads share.

const std = @import("std");
const log = @import("log");

/// The message of each record.
pub const message = "request";

/// The salt of the seed of the thread that sets the level.
pub const level_salt: u64 = 0x9e37_79b9_7f4a_7c15;

/// What the producer saw when it captured a record.
pub const Outcome = enum {
    /// The ring took the record.
    taken,
    /// The ring had no space, so the record dropped.
    dropped,
    /// The record's level was off.
    off,
};

/// The most records of a round.
const records_max = 1024;

/// The least and the most storage of a small ring, as powers of two: 4 KiB to 64 KiB.
const storage_bits_min = 12;
const storage_bits_max = 16;

comptime {
    std.debug.assert(@as(usize, 1) << storage_bits_min == log.constants.record_len_max);
}

/// The storage of a ring that holds each record of its round, for each record: more than the
/// capture of a drawn record takes.
pub const storage_per_record = 2 * log.constants.record_len_max;

/// The rounds of 4 whose ring holds each record of the round: 1 of them.
const holds_all_in = 4;

/// The most buffers of `record_len_max` bytes in the drain's buffer.
const buffers_max = 4;

/// The least and the most `value_len_max` of a round.
const value_len_max_least = 16;
const value_len_max_most = log.constants.value_len_max_default;

/// The most bytes of a drawn text: more than `value_len_max_most`, so some texts are cut.
const text_len_max = value_len_max_most + 64;

/// The most bytes of a drawn card.
const card_len_max = 32;

/// The most items of a drawn list, and the most bytes of an item.
const items_max = 6;
const item_len_max = 12;

/// The most passes of the drain between two pauses.
const drain_pause_max = 64;

/// The time of the first record of each round: 2026-12-06T17:04:05.000Z.
const first_milliseconds = 1_796_576_645_000;

/// The letters of a text of letters, and the end of the C0 controls.
const letters = 26;
const controls_end = 0x20;

/// The digits of a card.
const digits = 10;

/// The parameters of one round.
pub const Round = struct {
    seed: u64,
    format: log.Format,
    records: usize,
    storage_len: usize,
    /// Whether the ring holds each record of the round, so no record may drop.
    holds_all: bool,
    buffer_len: usize,
    value_len_max: u32,
    /// The level of the round's `LevelCell`, or null when a third thread changes it.
    level: ?log.Level,
    /// The drain yields its core once in this many passes.
    drain_pause: usize,

    pub fn draw(seed: u64) Round {
        var prng: std.Random.DefaultPrng = .init(seed);
        const random = prng.random();
        const records = random.intRangeAtMost(usize, 1, records_max);
        const holds_all = random.uintLessThan(u8, holds_all_in) == 0;
        const small_bits = random.intRangeAtMost(u6, storage_bits_min, storage_bits_max);
        return .{
            .seed = seed,
            .format = random.enumValue(log.Format),
            .records = records,
            .storage_len = if (holds_all) std.math.ceilPowerOfTwoAssert(usize, records * storage_per_record) else @as(usize, 1) << small_bits,
            .holds_all = holds_all,
            .buffer_len = random.intRangeAtMost(usize, 1, buffers_max) * log.constants.record_len_max,
            .value_len_max = random.intRangeAtMost(u32, value_len_max_least, value_len_max_most),
            .level = if (random.boolean()) random.enumValue(log.Level) else null,
            .drain_pause = random.intRangeAtMost(usize, 1, drain_pause_max),
        };
    }
};

/// The fields of each record.
pub const Fields = struct {
    seq: usize,
    text: []const u8,
    card: []const u8,
    list: []const []const u8,
    flag: bool,
};

/// The bytes of a text: letters alone, any bytes, or C0 controls alone, which each format escapes.
const TextKind = enum { letters, bytes, controls };

/// The values of one record.
pub const Drawn = struct {
    level: log.Level,
    text: [text_len_max]u8,
    text_len: usize,
    card: [card_len_max]u8,
    card_len: usize,
    item_bytes: [items_max][item_len_max]u8,
    items: [items_max][]const u8,
    items_len: usize,
    flag: bool,

    /// Draws the record `index` of the round of `seed`. The items point into `drawn`.
    pub fn draw(drawn: *Drawn, seed: u64, index: usize) void {
        var prng: std.Random.DefaultPrng = .init(std.hash.Wyhash.hash(seed, std.mem.asBytes(&index)));
        const random = prng.random();
        drawn.level = random.enumValue(log.Level);
        drawn.text_len = random.uintAtMost(usize, text_len_max);
        draw_text(random, drawn.text[0..drawn.text_len]);
        drawn.card_len = random.uintAtMost(usize, card_len_max);
        for (drawn.card[0..drawn.card_len]) |*byte| byte.* = '0' + random.uintLessThan(u8, digits);
        drawn.items_len = random.uintAtMost(usize, items_max);
        for (drawn.items[0..drawn.items_len], drawn.item_bytes[0..drawn.items_len]) |*item, *bytes| {
            const len = random.uintAtMost(usize, item_len_max);
            random.bytes(bytes[0..len]);
            item.* = bytes[0..len];
        }
        drawn.flag = random.boolean();
    }

    pub fn fields(drawn: *const Drawn, index: usize) Fields {
        return .{
            .seq = index,
            .text = drawn.text[0..drawn.text_len],
            .card = drawn.card[0..drawn.card_len],
            .list = drawn.items[0..drawn.items_len],
            .flag = drawn.flag,
        };
    }
};

fn draw_text(random: std.Random, text: []u8) void {
    switch (random.enumValue(TextKind)) {
        .letters => for (text) |*byte| {
            byte.* = 'a' + random.uintLessThan(u8, letters);
        },
        .bytes => random.bytes(text),
        .controls => for (text) |*byte| {
            byte.* = random.uintLessThan(u8, controls_end);
        },
    }
}

/// The stamp of the record `index`: its time, and the place of this function.
pub fn stamp(index: usize) log.Stamp {
    return .{ .time = .{ .unix_milliseconds = first_milliseconds + @as(i64, @intCast(index)) }, .caller = @src() };
}

test "a record drawn twice from one seed and one index is the same record" {
    var first: Drawn = undefined;
    var second: Drawn = undefined;
    first.draw(7, 3);
    second.draw(7, 3);
    try std.testing.expectEqualDeep(first.fields(3), second.fields(3));
    try std.testing.expectEqual(first.level, second.level);
}

test "each round's ring takes a record of record_len_max bytes, and a ring that holds all is larger" {
    for (0..64) |seed| {
        const round: Round = .draw(seed);
        try std.testing.expect(std.math.isPowerOfTwo(round.storage_len));
        try std.testing.expect(round.storage_len >= log.constants.record_len_max);
        if (round.holds_all) try std.testing.expect(round.storage_len >= round.records * storage_per_record);
    }
}
