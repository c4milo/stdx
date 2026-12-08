//! Decision 91's claims L1, L3 and L4, each switchable at comptime in `Config.claims`, so that
//! `bench-log` times a logger with one claim off against all on (decision 91 as amended on
//! 2026-12-07). Each claim is on by default. The tests and the fuzzer turn each one off, and the
//! bytes of each record must stay the same. A claim that does not win by more than the noise on
//! each runner leaves with its code (decision 21).
//!
//! L2 has no switch: its A/B passes the fields of `init_with` in each call. L5 is the capture, and
//! `zig build instructions` counts it against a logger with a writer.

const json = @import("json");

pub const Claims = struct {
    /// L1: each field's name, with its separators and its styles, is one comptime string, which a
    /// record writes with one copy. Off, a record writes the separator, the name and the "=" apart,
    /// and checks each byte of the name at run time.
    comptime_names: bool = true,
    /// L3: an integer's digits come two at a time from the `json` module's table. Off,
    /// `std.fmt.printInt` writes them.
    digit_pairs: bool = true,
    /// L4: the run of a string's bytes that need no quote and no escape is found a vector at a
    /// time: claim J1 of the `json` module in JSON, and its twin in logfmt.zig and list.zig, in
    /// logfmt_run.zig. The `.text` format keeps its walk. Off, a byte at a time. It is on by default
    /// where the target's vector registers hold 16 bytes, as J1 is.
    string_vectors: bool = json.constants.vectors,
};

/// The sets of claims that a test writes each record with: all on, each one off in turn, and all
/// off. Each set must give the same bytes.
pub const test_sets = [_]Claims{
    .{},
    .{ .comptime_names = false },
    .{ .digit_pairs = false },
    .{ .string_vectors = false },
    .{ .comptime_names = false, .digit_pairs = false, .string_vectors = false },
};
