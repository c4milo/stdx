//! log: the records of a structured log, a level, a comptime message and fields each, written in
//! logfmt, JSON or text with no heap and no I/O (decision 91, design §3).
//!
//! - `Logger(config)` holds a prefix, a level and fields that each of its records repeats.
//!   `format` writes one record into a slice the caller owns: the direct path.
//! - `Config.format` picks logfmt, one JSON object (RFC 8259), one text of a JSON text sequence
//!   (RFC 7464), or a line of text for people. The `json` module writes each JSON string, with the
//!   features of `Options.features`. Text writes its time in the layout of `Config.time_layout`,
//!   at the offset of `Options.utc_offset_minutes` (decisions 93 and 94).
//! - A `LevelCell` changes the level of a logger and of its children while the program runs, and
//!   a record at `always` passes each level and holds no level pair (decision 93).
//! - `Stamp` holds what a call adds: a `Time` from the caller's clock and the call's location.
//! - A field's value is a bool, an integer of at most 64 bits, a `json.Decimal`, an enum, an
//!   error, a string, a `Hex`, or an optional of one of these. Another type is a compile error.
//! - `Config.masks` names the fields that hold personal data. Each record writes a mask's text in
//!   place of their values: `[redacted]`, or a keyed hash in a build with `crypto` (decision 92).
//!
//! No value changes the shape of its record: each record holds one line feed, its last byte, and
//! no control character goes out raw (invariant 22).

pub const constants = @import("constants.zig");

const logger = @import("logger.zig");
pub const Logger = logger.Logger;
pub const Config = logger.Config;
pub const Options = logger.Options;
pub const Format = logger.Format;
pub const Level = logger.Level;
pub const LevelCell = logger.LevelCell;
pub const Stamp = logger.Stamp;

const time = @import("time.zig");
pub const Time = time.Time;
pub const TimeLayout = time.Layout;

const value = @import("value.zig");
pub const Hex = value.Hex;

const mask = @import("mask.zig");
pub const Mask = mask.Mask;
pub const FieldMask = mask.FieldMask;
/// The key of `.keyed_hash` and the hash that computes it. A build without `crypto` names
/// decision 92 in a compile error.
pub const KeyedHash = mask.KeyedHash;

test {
    _ = constants;
    _ = @import("logfmt.zig");
    _ = @import("text.zig");
    _ = time;
    _ = value;
    _ = mask;
    // These two need `crypto`, which a build of `log` may not have (decision 92).
    if (mask.has_crypto) {
        _ = @import("mask_crypto_test.zig");
        _ = @import("log_fuzz_test.zig");
    }
    _ = @import("record.zig");
    _ = @import("record_json.zig");
    _ = @import("record_text.zig");
    _ = logger;
    _ = @import("logfmt_parser_test.zig");
    _ = @import("text_oracle_test.zig");
}
