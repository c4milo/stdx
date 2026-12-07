//! log: the records of a structured log, a level, a comptime message and fields each, written in
//! logfmt with no heap and no I/O (decision 91, design §3).
//!
//! - `Logger(config)` holds a prefix, a level and fields that each of its records repeats.
//!   `format` writes one record into a slice the caller owns: the direct path.
//! - `Stamp` holds what a call adds: a `Time` from the caller's clock and the call's location.
//! - A field's value is a bool, an integer of at most 64 bits, a `json.Decimal`, an enum, an
//!   error, a string, a `Hex`, or an optional of one of these. Another type is a compile error.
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
pub const Stamp = logger.Stamp;

const time = @import("time.zig");
pub const Time = time.Time;

const value = @import("value.zig");
pub const Hex = value.Hex;

test {
    _ = constants;
    _ = @import("logfmt.zig");
    _ = time;
    _ = value;
    _ = @import("record.zig");
    _ = logger;
    _ = @import("logfmt_parser_test.zig");
    _ = @import("log_fuzz_test.zig");
    _ = @import("testdata_test.zig");
    _ = @import("logfmt_charm_test.zig");
}
