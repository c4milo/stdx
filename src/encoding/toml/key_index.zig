//! The search of a table's member by its key (decision 105), for the parser, which must refuse a key
//! that a table has already, and for the caller, who asks for a member.
//!
//! A search reads the members of a small table one by one. One hash table, the index, holds the
//! members of all the others. So a document of small tables has no index to fill.

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");
const node_file = @import("node.zig");
const scan = @import("scan.zig");
const Node = node_file.Node;
const Slot = node_file.Slot;
const Block = scan.Block;

/// The hash of a key before its table is known, so the parser makes it while it reads the key.
pub const KeyHash = struct { value: u64 };

inline fn mixed(left: u64, right: u64) u64 {
    const product = @as(u128, left) * right;
    return @as(u64, @truncate(product)) ^ @as(u64, @truncate(product >> @bitSizeOf(u64)));
}

/// The hash of a key shorter than a block, whose bytes `block` holds with zeros after them.
pub inline fn short_hash(seed: u64, block: Block, len: usize) KeyHash {
    assert(len < constants.block_len);
    const words: [constants.block_words]u64 = @bitCast(block);
    return .{ .value = mixed(words[0] ^ constants.hash_first ^ seed, words[1] ^ constants.hash_second ^ len) };
}

/// The hash of a key of any length.
pub fn hash(seed: u64, key: []const u8) KeyHash {
    if (key.len < constants.block_len) return short_hash(seed, scan.load(key, 0), key.len);
    var long: LongHash = .{ .value = seed };
    var at: usize = 0;
    while (at < key.len) : (at += constants.block_len) long.add(scan.load(key, at));
    return long.finish(key.len);
}

/// The hash of a key of a block or more, one block at a time. The last block has zeros after the key.
pub const LongHash = struct {
    value: u64,

    pub inline fn add(self: *LongHash, block: Block) void {
        const words: [constants.block_words]u64 = @bitCast(block);
        self.value = mixed(words[0] ^ constants.hash_first ^ self.value, words[1] ^ constants.hash_second);
    }

    pub inline fn finish(self: LongHash, len: usize) KeyHash {
        assert(len >= constants.block_len);
        return .{ .value = mixed(self.value ^ len, constants.hash_first) };
    }
};

/// The part of a key's hash that a search compares before it compares the keys.
pub inline fn tag_of(key_hash: KeyHash) u32 {
    return @truncate(key_hash.value >> @bitSizeOf(u32));
}

/// Finds the member of a table that has at most `constants.listed_max`, or zero.
pub inline fn find_listed(nodes: []const Node, sources: Sources, table: u32, key: []const u8) u32 {
    var member = nodes[table].payload.children.first;
    while (member != 0) {
        const node = &nodes[member];
        if (node.key.len == key.len and std.mem.eql(u8, sources.key_of(node), key)) return member;
        member = node.next;
    }
    return 0;
}

pub const KeyIndex = struct {
    /// The slots in use, a power of two of them, or none before the first table enters.
    slots: []Slot = &.{},
    count: usize = 0,
    /// Makes the hashes of one run differ from those of another, when the caller draws it.
    seed: u64,

    pub const Found = struct {
        /// The member, or zero.
        node: u32,
        /// The slot of the member, or the empty one where it goes.
        slot: usize,
        tag: u32,
    };

    /// Looks for the member of `table`, which is in the index, with the key `key`.
    pub inline fn find(self: *const KeyIndex, nodes: []const Node, sources: Sources, table: u32, key: []const u8, key_hash: KeyHash) Found {
        const place = mixed(key_hash.value ^ table, constants.hash_second);
        const tag: u32 = @truncate(place >> @bitSizeOf(u32));
        const mask = self.slots.len - 1;
        var at = @as(usize, @truncate(place)) & mask;
        for (0..self.slots.len) |_| {
            const slot = self.slots[at];
            if (slot.node == 0) return .{ .node = 0, .slot = at, .tag = tag };
            if (slot.tag == tag and matches(&nodes[slot.node], sources, table, key)) {
                return .{ .node = slot.node, .slot = at, .tag = tag };
            }
            at = (at + 1) & mask;
        }
        unreachable; // `reserve` keeps slots empty.
    }

    /// Puts `node` where `find` said it goes.
    pub inline fn put(self: *KeyIndex, found: Found, node: u32) void {
        assert(found.node == 0 and node != 0);
        self.slots[found.slot] = .{ .node = node, .tag = found.tag };
        self.count += 1;
    }

    /// Whether `more` keys fit with slots left empty.
    pub inline fn has_space(self: *const KeyIndex, more: usize) bool {
        return self.count + more <= self.slots.len / constants.slot_load_whole * constants.slot_load_part;
    }

    /// Takes more of `slots`, and puts the members of each table that is in the index into them.
    /// False when there are no more. The first time, it takes about `first_count`.
    pub noinline fn grow(self: *KeyIndex, slots: []Slot, first_count: usize, nodes: []const Node, sources: Sources) bool {
        const wanted = if (self.slots.len > 0) self.slots.len * constants.slot_growth else @max(first_count, constants.slot_count_min);
        const count = @min(std.math.ceilPowerOfTwoAssert(usize, wanted), std.math.floorPowerOfTwo(usize, slots.len));
        if (count <= self.slots.len) return false;
        self.slots = slots[0..count];
        self.count = 0;
        @memset(self.slots, .{ .node = 0, .tag = 0 });
        for (nodes, 0..) |*node, index| {
            if (node.marks.has_key and nodes[node.parent].is_indexed()) self.add(nodes, sources, @intCast(index));
        }
        return true;
    }

    /// Puts each member of a table into the index, which has space for them.
    pub fn add_members(self: *KeyIndex, nodes: []const Node, sources: Sources, table: u32) void {
        var member = nodes[table].payload.children.first;
        while (member != 0) : (member = nodes[member].next) self.add(nodes, sources, member);
    }

    fn add(self: *KeyIndex, nodes: []const Node, sources: Sources, member: u32) void {
        const node = &nodes[member];
        const key = sources.key_of(node);
        self.put(self.find(nodes, sources, node.parent, key, hash(self.seed, key)), member);
    }
};

/// Where the bytes of keys and strings lie.
pub const Sources = struct {
    document: []const u8,
    text: []const u8,

    pub inline fn key_of(self: Sources, node: *const Node) []const u8 {
        return bytes_of(if (node.marks.key_unescaped) self.text else self.document, node.key);
    }

    /// The bytes of a string, or the text of a date or a time.
    pub inline fn string_of(self: Sources, node: *const Node) []const u8 {
        return bytes_of(if (node.marks.string_unescaped) self.text else self.document, node.payload.span);
    }

    inline fn bytes_of(source: []const u8, span: node_file.Span) []const u8 {
        return source[span.start..][0..span.len];
    }
};

inline fn matches(node: *const Node, sources: Sources, table: u32, key: []const u8) bool {
    return node.parent == table and node.key.len == key.len and std.mem.eql(u8, sources.key_of(node), key);
}

const testing = std.testing;

test "a short key has one hash, from a block or from a slice" {
    const text = "abcdefghijklmnopqrstuvwxyz";
    for (0..constants.block_len) |len| {
        const block = scan.first_bytes(scan.load(text, 0), len);
        try testing.expectEqual(hash(9, text[0..len]), short_hash(9, block, len));
    }
}

test "keys that differ in one byte, in length or in seed have other hashes" {
    var key: [40]u8 = @splat('k');
    for (0..key.len + 1) |len| {
        const before = hash(1, key[0..len]).value;
        try testing.expect(before != hash(2, key[0..len]).value);
        if (len < key.len) try testing.expect(before != hash(1, key[0 .. len + 1]).value);
        for (0..len) |place| {
            key[place] = 'x';
            try testing.expect(before != hash(1, key[0..len]).value);
            key[place] = 'k';
        }
    }
}

test "a key matches in its own table alone, whatever the hashes say" {
    const sources: Sources = .{ .document = "key", .text = "" };
    const node: Node = .{
        .payload = .{ .integer = 0 },
        .key = .{ .start = 0, .len = sources.document.len },
        .parent = 1,
        .next = 0,
        .at = 0,
        .kind = .integer,
        .marks = .{ .has_key = true },
    };
    try testing.expect(matches(&node, sources, node.parent, sources.document));
    try testing.expect(!matches(&node, sources, node.parent + 1, sources.document));
}
