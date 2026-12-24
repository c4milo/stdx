//! The sizes and the places of the fields of a UUID (RFC 9562 §4 and §5.7).

/// Bytes of a UUID (RFC 9562 §4).
pub const uuid_len = 16;

/// Bytes of the text of a UUID: 32 digits and 4 hyphens (RFC 9562 §4).
pub const text_len = 36;

/// The places of the hyphens in the text (RFC 9562 §4).
pub const hyphens = [_]usize{ 8, 13, 18, 23 };

/// Random bytes that a caller gives for one UUID of version 7. The UUID keeps 62 of the 64 bits.
pub const random_len = 8;

/// The parts of a millisecond that the 12 bits of `rand_a` count (RFC 9562 §6.2, method 3).
pub const fraction_parts = 1 << 12;

/// The version of a UUID whose first field is the Unix time in milliseconds (RFC 9562 §5.7).
pub const version_unix_time = 7;

/// Nanoseconds of a millisecond, the unit of `unix_ts_ms` (RFC 9562 §5.7).
pub const nanoseconds_per_millisecond = 1_000_000;
