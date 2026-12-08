//! log: the records of a structured log, a level, a comptime message and fields each, written in
//! logfmt, JSON or text with no heap and no I/O (decision 91, design §3).
//!
//! - `Logger(config)` holds a prefix, a level and fields that each of its records repeats, and its
//!   `Destination`: a `Ring` or a `std.Io.Writer` (decision 91 as amended on 2026-12-08).
//! - `always`, `err`, `warn`, `info` and `debug` write a record to the destination. Into a ring,
//!   they copy its raw values, and format nothing. On another thread, `Ring.drain` formats the
//!   records into a buffer the caller owns (decision 91, **Capture and drain**). Into a writer,
//!   they write the record whole into its buffer, and flush as `Options.flush` says.
//! - A record that does not go out drops, and the ring or the logger counts it. The next record
//!   that goes out follows a record of the count.
//! - `Config.format` picks logfmt, one JSON object (RFC 8259), one text of a JSON text sequence
//!   (RFC 7464), or a line of text for people. The `json` module writes each JSON string, with the
//!   features of `Options.features`. Text writes its time in the layout of `Config.time_layout`,
//!   at the offset of `Options.utc_offset_minutes` (decisions 93 and 94).
//! - Text writes the level's word, the caller, the prefix and each field's name in styles of
//!   ECMA-48: those of `Config.styles`, in the `ColorProfile` of `Options.color_profile`. The
//!   default, `.none`, writes no ESC byte (decision 94).
//! - A `LevelCell` changes the level of a logger and of its children while the program runs, and
//!   a record at `always` passes each level and holds no level pair (decision 93).
//! - `enabled(level)` returns whether a call at `level` passes `Config.level`, then the level of
//!   the logger or of its cell (decision 91 as amended on 2026-12-08).
//! - `Stamp` holds what a call adds: a `Time` from the caller's clock and the call's location.
//! - A field's value is a bool, an integer of at most 64 bits, a `json.Decimal`, an enum, an
//!   error, a string, a `Hex`, a list of strings, or an optional of one of these. Another type is
//!   a compile error. logfmt writes a list as one value in brackets, and JSON as an array. Text
//!   writes a list, and a string with a line feed, as a block of lines under the first line.
//! - `std_log_fn(sink, adapter)` is a `logFn` for a program's `std_options`. Each message of
//!   `std.log` goes to `sink` as a record, or into the ring of the thread of the call. The scope
//!   joins the prefix, as `app.http` (decision 91, design §8 steps 49 and 50).
//! - `Config.masks` names the fields that hold personal data. Each record writes a mask's text in
//!   place of their values: `[redacted]`, or a keyed hash in a build with `crypto` (decision 92).
//!
//! No value changes the shape of its record: a record of logfmt or JSON holds one line feed, its
//! last byte, each line of a text record after the first starts with two spaces, and no control
//! character goes out raw (invariant 22).

pub const constants = @import("constants.zig");

const logger = @import("logger.zig");
pub const Logger = logger.Logger;
pub const Claims = @import("claims.zig").Claims;
pub const Config = logger.Config;
pub const Options = logger.Options;
pub const Format = logger.Format;
pub const Level = logger.Level;
pub const LevelCell = logger.LevelCell;
pub const Stamp = logger.Stamp;
pub const Destination = logger.Destination;
pub const Flush = logger.Flush;

const ring = @import("ring.zig");
pub const Ring = ring.Ring;
pub const Drain = ring.Drain;

const std_log = @import("std_log.zig");
/// The adapter to `std.log`: a program sets `std_log_fn(sink, adapter)` as `logFn` in its root's
/// `std_options`, and each message of `std.log` reaches `sink` as a record (decision 91).
pub const std_log_fn = std_log.std_log_fn;
pub const Adapter = std_log.Adapter;

const time = @import("time.zig");
pub const Time = time.Time;
pub const TimeLayout = time.Layout;

const style = @import("style.zig");
pub const ColorProfile = style.ColorProfile;
pub const Style = style.Style;
pub const Styles = style.Styles;
pub const FieldStyle = style.FieldStyle;
/// The four colors of decision 94's styles, of the 256: those of `DEBUG`, `INFO`, `WARN` and
/// `ERROR`. A `Style` takes one of them or none.
pub const debug_color = style.debug_color;
pub const info_color = style.info_color;
pub const warn_color = style.warn_color;
pub const error_color = style.error_color;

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
    _ = @import("list.zig");
    _ = @import("text.zig");
    _ = time;
    _ = style;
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
    _ = @import("record_text_block.zig");
    _ = logger;
    _ = @import("logger_writer_test.zig");
    _ = @import("logger_test.zig");
    _ = ring;
    _ = @import("capture.zig");
    _ = @import("ring_test.zig");
    _ = std_log;
    _ = @import("std_log_test.zig");
    _ = @import("logfmt_parser_test.zig");
    _ = @import("text_oracle_test.zig");
}
