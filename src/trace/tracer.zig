//! `Tracer`: what one thread needs to make spans. It gives the IDs, decides which traces are
//! recorded, and holds the ring that the thread's finished spans go into. Another thread, or the
//! same one when it is idle, takes the spans out with a `Batch`.
//!
//! The ring has one producer and one consumer. A record is a `Header`, the values of the span's
//! attributes, and the bytes of its strings (attribute.zig). No record wraps past the end of the
//! storage: when one does not fit before the end, the producer writes a null site there, and
//! starts the record at the start of the storage.

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const constants = @import("constants.zig");
const context_file = @import("context.zig");
const otlp = @import("otlp.zig");

const Context = context_file.Context;
const Flags = context_file.Flags;
const cache_line = std.atomic.cache_line;

/// The status of a span, with the numbers of OTLP's `StatusCode`. `.unset` is the status of a
/// span that found no error.
pub const Status = enum(u8) { unset = 0, ok = 1, err = 2 };

/// Which new traces a tracer records. A span with a parent follows its parent.
pub const Sampling = struct {
    /// The least random part of a trace ID that is recorded: OpenTelemetry's rejection threshold
    /// T, of the document "TraceState: Probability Sampling". Two programs with the same rate
    /// record the same traces.
    threshold: u64,

    const values = 1 << constants.random_bits;

    pub const always: Sampling = .{ .threshold = 0 };
    pub const never: Sampling = .{ .threshold = values };

    /// One trace of each `count`, on average.
    pub fn one_in(count: u64) Sampling {
        assert(count > 0);
        return .{ .threshold = values - @max(1, values / count) };
    }

    /// Whether a trace is recorded whose ID has `random` as its random part.
    inline fn records(sampling: Sampling, random: u64) bool {
        return random >= sampling.threshold;
    }
};

pub const Options = struct {
    sampling: Sampling = .always,
    /// What the tracer adds to each time to make it nanoseconds since 1970-01-01T00:00:00Z. Leave
    /// it 0 when the program gives such times. With a monotonic clock, read both clocks at once
    /// and give their difference.
    unix_offset: i64 = 0,
    /// The bytes of a string attribute that a span keeps.
    value_len_max: u32 = constants.value_len_max_default,
};

/// The part of a record that the span's type decides.
pub const Site = struct {
    /// The `InstrumentationScope` of the span, as a field of `ScopeSpans`.
    scope: []const u8,
    /// Writes the fields of the span whose record `header` starts.
    write: *const fn (writer: *codec.Writer, header: *Header) otlp.Error!void,
};

/// The start of each record.
pub const Header = struct {
    /// Null at the end of the storage, where the bytes that follow hold no record.
    site: ?*const Site,
    trace_id: [constants.trace_id_len]u8,
    span_id: [constants.span_id_len]u8,
    /// Zeros for a span with no parent.
    parent_id: [constants.span_id_len]u8,
    /// Nanoseconds since 1970-01-01T00:00:00Z.
    start: u64,
    end: u64,
    /// The bytes of the record, this header included.
    len: u32,
    /// The bytes of the name that takes the place of the type's, or 0.
    name_len: u8,
    message_len: u8,
    flags: Flags,
    status: Status,
    parent_remote: bool,
};

comptime {
    assert(@alignOf(Header) <= constants.record_align);
    assert(@sizeOf(Header) % constants.record_align == 0);
}

/// The IDs of new spans. Each ID is a counter that starts at a random number, which the finalizer
/// of SplitMix64 spreads over all bits. The finalizer is a bijection, so one tracer gives no span
/// ID twice before its counter wraps.
const Ids = struct {
    trace_high: u64,
    trace_low: u64,
    span: u64,

    fn init(random: *const [constants.random_len]u8) Ids {
        const Parts = extern struct { trace_high: u64, trace_low: u64, span: u64 };
        const parts: Parts = @bitCast(random.*);
        return .{ .trace_high = parts.trace_high, .trace_low = parts.trace_low, .span = parts.span };
    }

    fn next_trace_id(ids: *Ids) [constants.trace_id_len]u8 {
        // The one pair of counters that gives an ID of zeros, which W3C Trace Context §3.2.2.3
        // forbids.
        const zeros = ids.trace_high +% constants.mix_increment | ids.trace_low +% constants.mix_increment;
        const step: u64 = if (zeros == 0) constants.mix_increment +% @as(u64, constants.mix_increment) else constants.mix_increment;
        ids.trace_high +%= step;
        ids.trace_low +%= step;
        return @bitCast([_]u64{ mix(ids.trace_high), mix(ids.trace_low) });
    }

    fn next_span_id(ids: *Ids) u64 {
        ids.span +%= constants.mix_increment;
        // The one counter that gives an ID of zeros (W3C Trace Context §3.2.2.4).
        if (ids.span == 0) ids.span = constants.mix_increment;
        return mix(ids.span);
    }
};

/// The finalizer of SplitMix64.
fn mix(counter: u64) u64 {
    var value = counter;
    value = (value ^ value >> constants.mix_first_shift) *% constants.mix_first_factor;
    value = (value ^ value >> constants.mix_second_shift) *% constants.mix_second_factor;
    return value ^ value >> constants.mix_third_shift;
}

/// The IDs, the sampling and the ring of one thread's spans. Keep it at one address: its spans
/// point to it.
pub const Tracer = struct {
    producer: Producer align(cache_line),
    consumer: Consumer align(cache_line),

    /// What the thread that makes the spans writes.
    pub const Producer = struct {
        /// The bytes that the producer took since `init`. It stores the count with release order
        /// after the bytes of each record.
        index: std.atomic.Value(usize),
        /// The consumer's index as the producer last loaded it.
        consumer_index: usize,
        /// The spans that dropped because the ring had no space.
        dropped: std.atomic.Value(u64),
        storage: []align(constants.record_align) u8,
        ids: Ids,
        options: Options,
    };

    /// What the thread that takes the spans out writes.
    pub const Consumer = struct {
        index: std.atomic.Value(usize),
        /// The spans that dropped because no batch of their buffer's length can hold them.
        dropped: std.atomic.Value(u64),
        storage: []align(constants.record_align) u8,
    };

    comptime {
        assert(@offsetOf(Tracer, "consumer") - @offsetOf(Tracer, "producer") >= cache_line);
    }

    /// Starts a tracer whose finished spans go into `storage`. Its length is a power of two, and
    /// `storage_len_min` or more. A tracer with empty storage records nothing, but its spans still
    /// give a context for the calls of other programs.
    ///
    /// `random` holds bytes from the system's random source. Give each tracer its own: two tracers
    /// with the same bytes make the same IDs.
    pub fn init(tracer: *Tracer, storage: []align(constants.record_align) u8, random: *const [constants.random_len]u8, options: *const Options) void {
        if (storage.len > 0) {
            assert(std.math.isPowerOfTwo(storage.len));
            assert(storage.len >= constants.storage_len_min);
        }
        assert(options.sampling.threshold <= Sampling.never.threshold);
        tracer.* = .{
            .producer = .{
                .index = .init(0),
                .consumer_index = 0,
                .dropped = .init(0),
                .storage = storage,
                .ids = .init(random),
                .options = options.*,
            },
            .consumer = .{ .index = .init(0), .dropped = .init(0), .storage = storage },
        };
    }

    /// Changes the sampling of new traces. Call it on the thread that makes the spans.
    pub fn set_sampling(tracer: *Tracer, sampling: Sampling) void {
        assert(sampling.threshold <= Sampling.never.threshold);
        tracer.producer.options.sampling = sampling;
    }

    /// Changes `Options.unix_offset` for the spans that end after this call. Call it on the thread
    /// that makes the spans, after the system's time was set or the computer slept.
    pub fn set_unix_offset(tracer: *Tracer, unix_offset: i64) void {
        tracer.producer.options.unix_offset = unix_offset;
    }

    /// The sampled spans that were lost since `init`: the ring had no space for them, or no batch
    /// could hold them. Any thread may call it.
    pub fn dropped_spans(tracer: *const Tracer) u64 {
        return tracer.producer.dropped.load(.monotonic) +% tracer.consumer.dropped.load(.monotonic);
    }

    /// Whether the tracer has a ring.
    pub inline fn records(tracer: *const Tracer) bool {
        return tracer.producer.storage.len > 0;
    }

    /// The context of a new span: in the trace of `parent`, or in a new trace.
    pub inline fn new_context(tracer: *Tracer, parent: ?*const Context) Context {
        const ids = &tracer.producer.ids;
        const span_id: [constants.span_id_len]u8 = @bitCast(ids.next_span_id());
        if (parent) |known| {
            assert(known.is_valid());
            return .{ .trace_id = known.trace_id, .span_id = span_id, .flags = known.flags };
        }
        const trace_id = ids.next_trace_id();
        const low = std.mem.readInt(u64, trace_id[constants.trace_id_len - @sizeOf(u64) ..], .big);
        const random: u64 = @as(@Int(.unsigned, constants.random_bits), @truncate(low));
        return .{
            .trace_id = trace_id,
            .span_id = span_id,
            .flags = .{ .sampled = tracer.producer.options.sampling.records(random), .random = true },
        };
    }

    /// `time` as nanoseconds since 1970-01-01T00:00:00Z.
    pub inline fn unix_time(tracer: *const Tracer, time: u64) u64 {
        return time +% @as(u64, @bitCast(tracer.producer.options.unix_offset));
    }

    /// The space of a record of `len` bytes, or null when the ring has none, which counts the span
    /// as dropped. It loads the consumer's index only when the producer's copy of that index shows
    /// too little space.
    pub inline fn reserve(tracer: *Tracer, len: usize) ?Reserved {
        const producer = &tracer.producer;
        const storage = producer.storage;
        assert(len % constants.record_align == 0);
        assert(len >= @sizeOf(Header));
        const index = producer.index.load(.monotonic);
        const offset = index & (storage.len - 1);
        const to_end = storage.len - offset;
        const skip = if (len <= to_end) 0 else to_end;
        if (len > storage.len / constants.storage_per_record_min or !tracer.has_free_bytes(index, skip + len)) {
            tracer.drop();
            return null;
        }
        if (skip == 0) return .{ .bytes = @alignCast(storage[offset..][0..len]), .end = index +% len };
        const site: *?*const Site = @ptrCast(@alignCast(storage[offset..].ptr));
        site.* = null;
        return .{ .bytes = storage[0..len], .end = index +% skip +% len };
    }

    /// Gives the record of `reserved` to the consumer.
    pub inline fn commit(tracer: *Tracer, reserved: *const Reserved) void {
        assert(reserved.header().len == reserved.bytes.len);
        tracer.producer.index.store(reserved.end, .release);
    }

    inline fn has_free_bytes(tracer: *Tracer, index: usize, len: usize) bool {
        const producer = &tracer.producer;
        if (len <= producer.storage.len - (index -% producer.consumer_index)) return true;
        producer.consumer_index = tracer.consumer.index.load(.acquire);
        const used = index -% producer.consumer_index;
        assert(used <= producer.storage.len);
        return len <= producer.storage.len - used;
    }

    fn drop(tracer: *Tracer) void {
        const dropped = &tracer.producer.dropped;
        // Only this thread writes the count, so the sum needs no locked instruction.
        dropped.store(dropped.load(.monotonic) +% 1, .monotonic);
    }
};

/// The space of a record, which `Tracer.commit` gives to the consumer.
pub const Reserved = struct {
    bytes: []align(constants.record_align) u8,
    /// The producer's index after the record.
    end: usize,

    pub inline fn header(reserved: *const Reserved) *Header {
        return @ptrCast(reserved.bytes.ptr);
    }
};

/// The site of the record at `offset`, or null where the producer skipped the end of the storage.
pub fn site_at(storage: []align(constants.record_align) u8, offset: usize) ?*const Site {
    assert(offset % constants.record_align == 0);
    assert(storage.len - offset >= @sizeOf(?*const Site));
    const site: *const ?*const Site = @ptrCast(@alignCast(storage[offset..].ptr));
    return site.*;
}

comptime {
    // `site_at` reads the first bytes of a header, or those that `reserve` wrote alone.
    assert(@offsetOf(Header, "site") == 0);
    assert(@sizeOf(?*const Site) <= constants.record_align);
}

const testing = std.testing;

test "SplitMix64 gives the numbers of its reference" {
    // The first two outputs of the published generator from the seed 1234567.
    try testing.expectEqual(6457827717110365317, mix(1234567 +% constants.mix_increment));
    try testing.expectEqual(3203168211198807973, mix(1234567 +% 2 *% @as(u64, constants.mix_increment)));
}

test "no ID is zeros, at the counters that would give them" {
    const before: u64 = 0 -% @as(u64, constants.mix_increment);
    var ids: Ids = .{ .trace_high = before, .trace_low = before, .span = before };
    try testing.expect(ids.next_span_id() != 0);
    try testing.expect(!std.mem.allEqual(u8, &ids.next_trace_id(), 0));
}

test "a sampling of one in some records that part of the traces" {
    try testing.expectEqual(Sampling.always.threshold, Sampling.one_in(1).threshold);
    try testing.expectEqual(1 << 55, Sampling.one_in(2).threshold);
    // The least rate is one of 2^56, which is not `never`.
    try testing.expectEqual((1 << 56) - 1, Sampling.one_in(std.math.maxInt(u64)).threshold);
    const half: Sampling = .one_in(2);
    try testing.expect(half.records(half.threshold) and !half.records(half.threshold - 1));
    try testing.expect(Sampling.always.records(0));
    var tracer: Tracer = undefined;
    tracer.init(&.{}, &@splat(7), &.{ .sampling = .one_in(10) });
    var sampled: usize = 0;
    for (0..10_000) |_| sampled += @intFromBool(tracer.new_context(null).flags.sampled);
    try testing.expect(sampled > 900 and sampled < 1100);
    tracer.set_sampling(.never);
    for (0..1000) |_| try testing.expect(!tracer.new_context(null).flags.sampled);
}

test "a trace is recorded when its low 56 bits reach the threshold" {
    var tracer: Tracer = undefined;
    tracer.init(&.{}, &@splat(3), &.{ .sampling = .one_in(4) });
    for (0..1000) |_| {
        const context = tracer.new_context(null);
        const random = std.mem.readInt(u56, context.trace_id[9..], .big);
        try testing.expectEqual(random >= Sampling.one_in(4).threshold, context.flags.sampled);
        try testing.expect(context.flags.random);
    }
}
