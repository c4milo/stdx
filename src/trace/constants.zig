//! The limits of the `trace` module (decision 100), the sizes that W3C Trace Context fixes, and the
//! numbers of OTLP's protobuf messages.

const std = @import("std");

/// The bytes of a trace ID and of a span ID (W3C Trace Context §3.2.2.3 and §3.2.2.4).
pub const trace_id_len = 16;
pub const span_id_len = 8;

/// The random bytes that `Tracer.init` takes: 16 for the trace IDs and 8 for the span IDs.
pub const random_len = trace_id_len + span_id_len;

/// The bytes of a `traceparent` of version 00 (W3C Trace Context §3.2.2).
pub const traceparent_len = 55;

/// The low bits of a trace ID that are random, which the sampling compares with its threshold (W3C
/// Trace Context §3.2.2.5.2; OpenTelemetry, TraceState: Probability Sampling, Randomness Value).
pub const random_bits = 56;

/// The alignment of each record in a ring, and of a ring's storage: that of the widest value that
/// a capture copies, a pointer or a number of 64 bits.
pub const record_align = 8;

/// The least storage of a tracer that records.
pub const storage_len_min = 4096;

/// The part of a ring that one record may take: a record of half the storage or less fits an empty
/// ring at each offset, since the bytes that it skips at the end are fewer than its own.
pub const storage_per_record_min = 2;

/// The least and the most bytes of a batch's buffer. The most is what a length of 4 bytes holds.
pub const batch_len_min = 4096;
pub const batch_len_max = (1 << (varint_bits * message_length_len)) - 1;

/// The default of `Options.value_len_max`: the bytes of a string attribute that a span keeps.
pub const value_len_max_default = 1024;

/// The bytes of a span's name and of its status message that a span keeps.
pub const text_len_max = std.math.maxInt(u8);

/// The most attributes of a span: OpenTelemetry's default `AttributeCountLimit`.
pub const attributes_max = 128;

/// The branches that the compiler may take to encode the comptime part of a span or a resource.
pub const comptime_quota = 200_000;

/// The most bits of an integer attribute.
pub const integer_bits_max = 64;

/// The digits of the greatest u64.
pub const decimal_digits_max = 20;

/// The byte that takes the place of each byte outside a UTF-8 character. It has the length of the
/// byte that it replaces, so the drain writes it in place.
pub const replacement = '?';

/// The increment and the finalizer of SplitMix64 (Steele, Lea and Flood, "Fast Splittable
/// Pseudorandom Number Generators", 2014, §3), which `Ids` spreads its counters with.
pub const mix_increment = 0x9e3779b97f4a7c15;
pub const mix_first_shift = 30;
pub const mix_first_factor = 0xbf58476d1ce4e5b9;
pub const mix_second_shift = 27;
pub const mix_second_factor = 0x94d049bb133111eb;
pub const mix_third_shift = 31;

/// The bits of a protobuf varint's byte that hold the number, and the bit that says that another
/// byte follows.
pub const varint_bits = 7;
pub const varint_more = 0x80;

/// The most bytes of a varint of 64 bits.
pub const varint_len_max = 10;

/// The bytes of the length of a message whose length its writer learns last: the length goes out
/// with zeros in its high bits, so that it always takes this many bytes.
pub const message_length_len = 4;

/// The wire types of protobuf that OTLP's messages use, and the bits that a tag holds them in.
pub const WireType = enum(u3) { varint = 0, fixed64 = 1, bytes = 2, fixed32 = 5 };
pub const wire_type_bits = 3;

/// The field numbers of `opentelemetry.proto` 1.x, by message. `docs/specs/` holds the files.
pub const request_resource_spans = 1;
pub const resource_spans_resource = 1;
pub const resource_spans_scope_spans = 2;
pub const resource_attributes = 1;
pub const scope_spans_scope = 1;
pub const scope_spans_spans = 2;
pub const scope_name = 1;
pub const scope_version = 2;
pub const span_trace_id = 1;
pub const span_span_id = 2;
pub const span_parent_span_id = 4;
pub const span_name = 5;
pub const span_kind = 6;
pub const span_start_time = 7;
pub const span_end_time = 8;
pub const span_attributes = 9;
pub const span_status = 15;
pub const span_flags = 16;
pub const status_message = 2;
pub const status_code = 3;
pub const key_value_key = 1;
pub const key_value_value = 2;
pub const any_value_string = 1;
pub const any_value_bool = 2;
pub const any_value_int = 3;
pub const any_value_double = 4;

/// Bits 8 and 9 of a span's `flags`: whether the parent's place is known, and whether the parent
/// is in another process (`SpanFlags`, trace.proto).
pub const flag_has_is_remote = 0x100;
pub const flag_is_remote = 0x200;

comptime {
    std.debug.assert(traceparent_len == "00-".len + 2 * trace_id_len + "-".len + 2 * span_id_len + "-00".len);
    std.debug.assert(batch_len_min <= batch_len_max);
    std.debug.assert(@alignOf(usize) <= record_align);
    std.debug.assert(varint_len_max * varint_bits >= integer_bits_max);
}
