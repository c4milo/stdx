//! The memory of a value while the decoder fills it (decision 110). It has two parts:
//!
//! - The front holds the strings and the finished lists of the value.
//! - The back is a stack that grows down. It holds the value itself, the open elements, and the items of each list that
//!   is not finished.

const std = @import("std");
const assert = std.debug.assert;

pub const ValueStorage = struct {
    bytes: []u8,
    /// The bytes of the front in use.
    front: usize = 0,
    /// Where the back starts.
    back: usize,

    pub fn init(bytes: []u8) ValueStorage {
        return .{ .bytes = bytes, .back = bytes.len };
    }

    /// Adds text to the end of the front.
    pub inline fn append(self: *ValueStorage, text: []const u8) error{NoSpaceLeft}!void {
        if (self.back - self.front < text.len) return error.NoSpaceLeft;
        @memcpy(self.bytes[self.front..][0..text.len], text);
        self.front += text.len;
    }

    /// Memory at the end of the front for `count` items of `size` bytes.
    pub fn allocate(self: *ValueStorage, count: usize, size: usize, alignment: usize) error{NoSpaceLeft}![]u8 {
        const len = std.math.mul(usize, count, size) catch return error.NoSpaceLeft;
        const address = @intFromPtr(self.bytes.ptr) + self.front;
        const padding = std.mem.alignForward(usize, address, alignment) - address;
        const free = self.back - self.front;
        if (free < padding or free - padding < len) return error.NoSpaceLeft;
        const start = self.front + padding;
        self.front = start + len;
        return self.bytes[start..][0..len];
    }

    /// `size` bytes on the stack, until `release`.
    pub fn push(self: *ValueStorage, size: usize, alignment: usize) error{NoSpaceLeft}![*]u8 {
        if (self.back - self.front < size) return error.NoSpaceLeft;
        const base = @intFromPtr(self.bytes.ptr);
        const address = std.mem.alignBackward(usize, base + self.back - size, alignment);
        if (address < base + self.front) return error.NoSpaceLeft;
        self.back = address - base;
        return self.bytes[self.back..].ptr;
    }

    pub fn create(self: *ValueStorage, comptime T: type) error{NoSpaceLeft}!*T {
        return @ptrCast(@alignCast(try self.push(@sizeOf(T), @alignOf(T))));
    }

    /// Frees all that `push` gave since the back started at `back`.
    pub fn release(self: *ValueStorage, back: usize) void {
        assert(back >= self.back and back <= self.bytes.len);
        self.back = back;
    }
};

const testing = std.testing;

test "the front and the back never overlap, whatever the alignment" {
    var bytes: [64]u8 align(16) = undefined;
    for (0..16) |offset| {
        for (0..48) |len| {
            var storage: ValueStorage = .init(bytes[offset..][0..len]);
            while (storage.append("abc")) |_| {
                const front = storage.front;
                const pushed = storage.push(4, 4) catch break;
                try testing.expect(std.mem.isAligned(@intFromPtr(pushed), 4));
                const kept = storage.allocate(2, 2, 2) catch break;
                try testing.expect(std.mem.isAligned(@intFromPtr(kept.ptr), 2));
                try testing.expect(@intFromPtr(kept.ptr) >= @intFromPtr(storage.bytes.ptr) + front);
                try testing.expect(@intFromPtr(kept.ptr) + kept.len <= @intFromPtr(pushed));
                try testing.expect(storage.front <= storage.back);
            } else |reason| try testing.expectEqual(error.NoSpaceLeft, reason);
        }
    }
}

test "memory fits to the last byte" {
    var bytes: [16]u8 align(8) = undefined;
    var storage: ValueStorage = .init(&bytes);
    try storage.append("1234567");
    try storage.append("8");
    try testing.expectError(error.NoSpaceLeft, storage.push(std.math.maxInt(usize), 1));
    _ = try storage.push(7, 1);
    try storage.append("9");
    try testing.expectError(error.NoSpaceLeft, storage.append("a"));
    try testing.expectError(error.NoSpaceLeft, storage.push(1, 1));
    try testing.expectError(error.NoSpaceLeft, storage.allocate(1, 1, 1));
    storage.release(bytes.len);
    try testing.expectError(error.NoSpaceLeft, storage.allocate(std.math.maxInt(usize) / 2 + 1, 2, 1));
    // Nine bytes are in use, so seven are free, and three of them align four bytes.
    try testing.expectError(error.NoSpaceLeft, storage.allocate(3, 2, 4));
    try testing.expectEqual(4, (try storage.allocate(1, 4, 4)).len);
}
