//! The checked bit writer of every codec that packs its codes least significant bit first: DEFLATE
//! (RFC 1951 §3.1.1) and brotli (RFC 7932 §1.5.1). Codes go into a 64-bit buffer, the oldest bit at
//! bit 0, and whole octets leave it through `Writer`, one at a time, while the output has space.
//!
//! A streaming call builds a `BitWriter` over its output and the `Bits` its state kept from the
//! call before, and hands the `Bits` back at the end. An encoder puts a code only when the buffer
//! has space for it, draining whole octets first (`make_space`). When the output fills, the bits
//! wait in the state for the next call's space, so any space, down to one octet, makes progress
//! (decision 11).

const std = @import("std");
const assert = std.debug.assert;
const constants = @import("constants.zig");
const Writer = @import("writer.zig").Writer;
const Bits = @import("bit_reader.zig").Bits;

pub const BitWriter = struct {
    writer: Writer,
    bits: Bits,

    /// A writer over one call's `output`, continuing from the `bits` the state kept.
    pub fn init(output: []u8, bits: Bits) BitWriter {
        assert(bits.count == constants.bit_buffer_bits or bits.buffer >> @intCast(bits.count) == 0);
        return .{ .writer = Writer.init(output), .bits = bits };
    }

    /// Whether `count` more bits fit the buffer.
    pub inline fn has_space(self: *const BitWriter, count: u7) bool {
        return self.bits.count + count <= constants.bit_buffer_bits;
    }

    /// Makes space for `count` bits, writing whole octets to the output as needed. Returns false
    /// when the output fills first; the bits stay in the buffer, and the caller returns
    /// `needs_space`.
    pub fn make_space(self: *BitWriter, count: u7) bool {
        assert(count <= constants.bit_buffer_bits - @bitSizeOf(u8) + 1);
        if (self.has_space(count)) return true;
        _ = self.drain();
        return self.has_space(count);
    }

    /// Puts the low `count` bits of `value`, the least significant first. The buffer must have
    /// space, and `value` no bit above `count`.
    pub inline fn put(self: *BitWriter, value: u64, count: u7) void {
        assert(self.has_space(count));
        assert(count == constants.bit_buffer_bits or value >> @intCast(count) == 0);
        if (count == 0) return;
        self.bits.buffer |= value << @intCast(self.bits.count);
        self.bits.count += count;
    }

    /// Writes whole octets while the output has space. Returns whether no whole octet is left in
    /// the buffer.
    pub fn drain(self: *BitWriter) bool {
        for (0..constants.bit_buffer_bits / @bitSizeOf(u8)) |_| {
            if (self.bits.count < @bitSizeOf(u8)) return true;
            self.writer.write_octet(@truncate(self.bits.buffer)) catch return false;
            self.bits.buffer >>= @bitSizeOf(u8);
            self.bits.count -= @bitSizeOf(u8);
        }
        return self.bits.count < @bitSizeOf(u8);
    }

    /// The octets one `store` writes at once: the whole buffer.
    pub const store_len = constants.bit_buffer_bits / @bitSizeOf(u8);

    /// Whether the output has space for a `store`.
    pub inline fn has_store_space(self: *const BitWriter) bool {
        return self.writer.space_len() >= store_len;
    }

    /// Writes the whole buffer to the output at once, its whole octets counting as written and the
    /// bits above them staying, so a caller that checked `has_store_space` may put up to 57 bits
    /// between stores and never drains an octet at a time (decision 14, E5). The octets written
    /// past the count lie in the output's space, which the next write fills.
    pub inline fn store(self: *BitWriter) void {
        assert(self.has_store_space());
        const octets = self.bits.count / @bitSizeOf(u8);
        std.mem.writeInt(u64, self.writer.octets[self.writer.position..][0..store_len], self.bits.buffer, .little);
        self.writer.position += octets;
        self.bits.buffer = if (octets == store_len) 0 else self.bits.buffer >> @intCast(octets * @bitSizeOf(u8));
        self.bits.count -= @intCast(octets * @bitSizeOf(u8));
    }

    /// The bits that bring the buffer to an octet boundary, which `put` fills with zeros.
    pub fn bits_to_octet(self: *const BitWriter) u7 {
        return (@bitSizeOf(u8) - self.bits.count % @bitSizeOf(u8)) % @bitSizeOf(u8);
    }
};

// Tests.

const testing = std.testing;

test "codes leave least significant bit first, a whole octet at a time" {
    var output: [4]u8 = undefined;
    var writer = BitWriter.init(&output, .{});
    // 3 bits of 0b101, then 7 of 0b1100110: bits 0-2 and 3-9 of the stream (RFC 1951 §3.1.1).
    writer.put(0b101, 3);
    writer.put(0b1100110, 7);
    try testing.expect(writer.drain());
    try testing.expectEqualSlices(u8, &.{0b00110101}, writer.writer.written());
    try testing.expectEqual(2, writer.bits.count);
    try testing.expectEqual(6, writer.bits_to_octet());
    writer.put(0, writer.bits_to_octet());
    try testing.expect(writer.drain());
    try testing.expectEqualSlices(u8, &.{ 0b00110101, 0b11 }, writer.writer.written());
}

test "a full output keeps the bits in the buffer for the next call" {
    var output: [1]u8 = undefined;
    var writer = BitWriter.init(&output, .{});
    writer.put(0xabcd, 16);
    try testing.expect(!writer.drain());
    try testing.expectEqualSlices(u8, &.{0xcd}, writer.writer.written());
    var next: [1]u8 = undefined;
    writer = BitWriter.init(&next, writer.bits);
    try testing.expect(writer.drain());
    try testing.expectEqualSlices(u8, &.{0xab}, writer.writer.written());
}

test "a store writes the buffer's whole octets at once and keeps the bits above them" {
    var output: [12]u8 = @splat(0xaa);
    var writer = BitWriter.init(&output, .{});
    writer.put(0x1_2345_6789, 33);
    try testing.expect(writer.has_store_space());
    writer.store();
    // 33 bits: 4 octets written, one bit kept; the octets past the count are space.
    try testing.expectEqualSlices(u8, &.{ 0x89, 0x67, 0x45, 0x23 }, writer.writer.written());
    try testing.expectEqual(1, writer.bits.count);
    try testing.expectEqual(1, writer.bits.buffer);
    writer.put(0x7f, 7);
    writer.store();
    try testing.expectEqualSlices(u8, &.{ 0x89, 0x67, 0x45, 0x23, 0xff }, writer.writer.written());
    try testing.expectEqual(0, writer.bits.count);
    // With 7 octets of space a full buffer cannot store; the drain writes the 7 and keeps one.
    writer.put(std.math.maxInt(u64), 64);
    try testing.expect(!writer.has_store_space());
    try testing.expect(!writer.drain());
    try testing.expectEqual(12, writer.writer.position);
    try testing.expectEqual(@bitSizeOf(u8), writer.bits.count);
}

test "make_space drains to fit a code, and says when the output is full" {
    var output: [1]u8 = undefined;
    var writer = BitWriter.init(&output, .{});
    writer.put(0xffff_ffff_ffff, 48);
    try testing.expect(!writer.has_space(20));
    // One octet of space brings the buffer to 40 bits, and 20 more fit; 32 more do not.
    try testing.expect(writer.make_space(20));
    try testing.expect(!writer.make_space(32));
    try testing.expectEqual(40, writer.bits.count);
}
