//! `Ring`: a queue of one producer and one consumer, in storage that the caller gives it (decision
//! 91, **Capture and drain**). On the application's thread, a logger's capture writes each record
//! into the ring as a `Header` and the raw values of its fields (capture.zig). On another thread,
//! `drain` formats the records into the caller's buffer.
//!
//! The bytes of each record are a multiple of `record_align`, and no record wraps past the end of
//! the storage. When a record does not fit before the end, the producer skips the bytes there and
//! starts the record at the start of the storage. It writes a header that marks the skipped bytes
//! when they hold one, and both sides skip fewer bytes than a header with no mark.

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const constants = @import("constants.zig");
const record = @import("record.zig");

const cache_line = std.atomic.cache_line;

/// The functions that format the records of one call of a logger, which each header of that call
/// names. `record` writes the record, and `dropped` writes a record of a count of dropped records,
/// in the format of the same logger.
pub const Writers = struct {
    record: *const fn (writer: *codec.Writer, header: *const Header) error{NoSpaceLeft}!void,
    dropped: *const fn (writer: *codec.Writer, header: *const Header, count: u64) error{NoSpaceLeft}!void,
};

/// The start of each record in a ring. The captured fields follow it.
pub const Header = struct {
    /// The functions of the call that captured the record, or null for skipped bytes.
    writers: ?*const Writers,
    /// The logger of the record, whose prefix and context the drain writes.
    logger: *const anyopaque,
    stamp: record.Stamp,
    /// The bytes of the record, its header included.
    len: usize,
    /// The records that dropped after the record before this one.
    dropped: u64,
};

/// The bytes of a header, before the captured fields of its record.
pub const header_len = @sizeOf(Header);

comptime {
    assert(@alignOf(Header) <= constants.record_align);
    assert(header_len % constants.record_align == 0);
}

/// The captured fields of the record of `header`, of the type `Captured`.
pub fn body(comptime Captured: type, header: *const Header) *const Captured {
    comptime assert(@alignOf(Captured) <= constants.record_align);
    const bytes: [*]const u8 = @ptrCast(header);
    return @ptrCast(@alignCast(bytes + header_len));
}

/// A queue of records from one thread, the producer, to one other, the consumer. The two indices
/// each sit on a cache line of their own, so the two threads write no shared line. Each index
/// counts the bytes that its side took since `init`, and wraps.
pub const Ring = struct {
    producer: Producer align(cache_line),
    consumer: Consumer align(cache_line),

    /// The fields that the producer's thread writes: a capture writes them.
    pub const Producer = struct {
        /// The producer stores it with release order after the bytes of each record.
        index: std.atomic.Value(usize),
        /// The consumer's index as the producer last loaded it.
        consumer_index: usize,
        /// The records that dropped since the last record that the ring took, which the header of
        /// the next record takes.
        dropped: u64,
        storage: []align(constants.record_align) u8,
    };

    /// The fields that the consumer's thread writes: a drain writes them.
    pub const Consumer = struct {
        /// The consumer stores it with release order after it took the bytes of the records.
        index: std.atomic.Value(usize),
        /// The records that the drain dropped since its last record of dropped records, each too
        /// long for an empty buffer.
        dropped: u64,
        storage: []align(constants.record_align) u8,
    };

    comptime {
        assert(@offsetOf(Ring, "consumer") - @offsetOf(Ring, "producer") >= cache_line);
    }

    /// Starts an empty ring in `storage`, whose length is a power of two, and at least
    /// `record_len_max` bytes. Keep the storage alive while the ring holds a record.
    pub fn init(ring: *Ring, storage: []align(constants.record_align) u8) void {
        assert(std.math.isPowerOfTwo(storage.len));
        assert(storage.len >= constants.record_len_max);
        ring.* = .{
            .producer = .{ .index = .init(0), .consumer_index = 0, .dropped = 0, .storage = storage },
            .consumer = .{ .index = .init(0), .dropped = 0, .storage = storage },
        };
    }

    /// The records that the producer wrote before this call, which `Drain.next` formats into
    /// `buffer`, at least `record_len_max` bytes. Call it on the consumer's thread alone.
    pub fn drain(ring: *Ring, buffer: []u8) Drain {
        assert(buffer.len >= constants.record_len_max);
        return .{ .ring = ring, .buffer = buffer, .end = ring.producer.index.load(.acquire) };
    }
};

/// The iterator of `Ring.drain`.
pub const Drain = struct {
    ring: *Ring,
    buffer: []u8,
    /// The producer's index when `drain` began: `next` takes no record past it.
    end: usize,

    /// Formats as many whole records as fit into the buffer, and returns them, or null when the
    /// ring holds no record before `end`. Before a record that follows a drop, it writes a record
    /// at `warn` that gives the count of dropped records. A record longer than the empty buffer
    /// drops, and the next such record counts it. Each call overwrites the bytes of the call
    /// before, and frees the space of the records that it took.
    pub fn next(drain: *Drain) ?[]const u8 {
        const consumer = &drain.ring.consumer;
        var writer: codec.Writer = .init(drain.buffer);
        var index = consumer.index.load(.monotonic);
        // Each step takes `record_align` bytes or more, so this many steps take each record.
        const steps_max = consumer.storage.len / constants.record_align + 1;
        for (0..steps_max) |_| {
            if (index == drain.end) break;
            index = take(consumer, &writer, index) orelse break;
        }
        consumer.index.store(index, .release);
        if (writer.position == 0) {
            assert(index == drain.end);
            return null;
        }
        return writer.written();
    }
};

/// Writes the record at `index` into `writer`, and returns the index after it, or null when it
/// does not fit after the records that the writer holds.
fn take(consumer: *Ring.Consumer, writer: *codec.Writer, index: usize) ?usize {
    const storage = consumer.storage;
    const offset = index & (storage.len - 1);
    const to_end = storage.len - offset;
    if (to_end < header_len) return index +% to_end;
    const header: *Header = @ptrCast(@alignCast(storage[offset..].ptr));
    assert(header.len % constants.record_align == 0);
    assert(header.len >= constants.record_align and header.len <= to_end);
    const writers = header.writers orelse return index +% header.len;
    const start = writer.position;
    const dropped = header.dropped +| consumer.dropped;
    if (dropped > 0) {
        writers.dropped(writer, header, dropped) catch {
            // A record of dropped records fits an empty buffer of `record_len_max` bytes.
            assert(start > 0);
            writer.position = start;
            return null;
        };
        header.dropped = 0;
        consumer.dropped = 0;
    }
    const mark = writer.position;
    writers.record(writer, header) catch {
        writer.position = mark;
        if (mark > 0) return null;
        consumer.dropped += 1;
    };
    return index +% header.len;
}

/// The space of a record that `reserve` gives, and that `commit` gives to the consumer.
pub const Reserved = struct {
    /// The record's bytes, its header first.
    bytes: []align(constants.record_align) u8,
    /// The producer's index after the record.
    end: usize,

    pub fn header(reserved: *const Reserved) *Header {
        return @ptrCast(reserved.bytes.ptr);
    }
};

/// The space of a record of `len` bytes, or null when the ring has no space for it. Call it on the
/// producer's thread alone. It loads the consumer's index only when the producer's copy of that
/// index shows too little space.
pub fn reserve(ring: *Ring, len: usize) ?Reserved {
    const producer = &ring.producer;
    const storage = producer.storage;
    assert(len % constants.record_align == 0);
    assert(len >= header_len);
    const index = producer.index.load(.monotonic);
    const offset = index & (storage.len - 1);
    const to_end = storage.len - offset;
    const skip = if (len <= to_end) 0 else to_end;
    if (!has_space(producer, index, skip + len)) {
        producer.consumer_index = ring.consumer.index.load(.acquire);
        if (!has_space(producer, index, skip + len)) return null;
    }
    if (skip >= header_len) {
        const skipped: *Header = @ptrCast(@alignCast(storage[offset..].ptr));
        skipped.* = .{ .writers = null, .logger = undefined, .stamp = .{}, .len = skip, .dropped = 0 };
    }
    const start = if (skip > 0) 0 else offset;
    return .{ .bytes = @alignCast(storage[start..][0..len]), .end = index +% skip +% len };
}

/// Whether the ring has `len` bytes of space after `index`, by the producer's copy of the
/// consumer's index.
fn has_space(producer: *const Ring.Producer, index: usize, len: usize) bool {
    const used = index -% producer.consumer_index;
    assert(used <= producer.storage.len);
    return len <= producer.storage.len - used;
}

/// Gives the record of `reserved` to the consumer, with the count of the records that dropped
/// before it.
pub fn commit(ring: *Ring, reserved: *const Reserved) void {
    const producer = &ring.producer;
    const header = reserved.header();
    assert(header.writers != null);
    assert(header.len == reserved.bytes.len);
    header.dropped = producer.dropped;
    producer.dropped = 0;
    producer.index.store(reserved.end, .release);
}

/// Counts a record that dropped, since the ring had no space for it.
pub fn drop(ring: *Ring) void {
    ring.producer.dropped += 1;
}
