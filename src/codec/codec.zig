//! codec: the streaming contract every codec in stdx shares (decision 11, design §3).
//!
//! - `Status`, `Progress`, `Flush` and `Refusal`: how a call ends, what it did, what an encoder's
//!   caller says about its input, and the two classes of refusal.
//! - `check_entry` and `check_progress`: the assertions every call makes at its entry and its exit
//!   (invariants 7 and 8), over `overlap` and `violation`, which name what they check.
//! - `Reader`, `Writer` and `BitReader`: the checked paths every codec parses and writes through
//!   (decision 16).
//! - `Window`: the history a decoder's back-references reach, which reads only octets written
//!   since `init` (invariant 10).
//! - `Field`: a container's header or trailer field, read through the checked reader across
//!   calls.
//! - `IoReader` and `IoWriter`: a decoder behind Zig's `std.Io.Reader` interface, and an encoder
//!   behind its `std.Io.Writer` (decision 56).
//! - `testing`: what stdx's own tests, tools and benchmarks use, and no part of the API (decision
//!   64): `split`, the seeded split driver every codec's tests run their streams under (decision
//!   15), and `io_parts`, the source and the destination the `std.Io` tests give octets and space
//!   to in parts.
//! - `proofs`: sapo's proofs of the types above, which only `zig build verify` compiles (decision 97 as
//!   amended).
//!
//! The module imports `platform` alone, for `platform.CpuFeatures`, the CPU features the caller
//! detects once and passes to each codec's `init` (decision 21 as amended on 2026-11-24).
//! `IoReader` and `IoWriter` take it at `init` and hand it to the codec they drive.

const status = @import("status.zig");

pub const constants = @import("constants.zig");
pub const Status = status.Status;
pub const Progress = status.Progress;
pub const Flush = status.Flush;
pub const Refusal = status.Refusal;
pub const Whole = status.Whole;
pub const Incomplete = status.Incomplete;
pub const whole = status.whole;
pub const Violation = status.Violation;
pub const overlap = status.overlap;
pub const violation = status.violation;
pub const check_entry = status.check_entry;
pub const check_progress = status.check_progress;
pub const Reader = @import("reader.zig").Reader;
pub const Writer = @import("writer.zig").Writer;
pub const BitReader = @import("bit_reader.zig").BitReader;
pub const Bits = @import("bit_reader.zig").Bits;
pub const BackwardBitReader = @import("bit_reader_backward.zig").BackwardBitReader;
pub const backward_read_bits_max = @import("bit_reader_backward.zig").read_bits_max;
pub const BitWriter = @import("bit_writer.zig").BitWriter;
pub const Window = @import("window.zig").Window;
pub const Field = @import("field.zig").Field;
pub const IoReader = @import("io_reader.zig").IoReader;
pub const AfterDone = @import("io_reader.zig").AfterDone;
pub const Ended = @import("io_reader.zig").Ended;
pub const IoWriter = @import("io_writer.zig").IoWriter;
pub const testing = @import("testing.zig");
pub const match_finder = @import("match_finder.zig");
pub const prefix_code = @import("prefix_code.zig");

/// sapo's proofs of the checked readers and writers, the window and the field (decision 97 as amended on
/// 2026-12-25). sapo's proof build alone uses a proof, and gives the module `sapo`. Code in another
/// build that uses a proof fails to compile, since that build has no module `sapo`.
pub const proofs = @import("codec_proofs.zig");

test {
    _ = status;
    _ = constants;
    _ = @import("reader.zig");
    _ = @import("writer.zig");
    _ = @import("bit_reader.zig");
    _ = @import("bit_reader_backward.zig");
    _ = @import("bit_writer.zig");
    _ = testing;
    _ = @import("window.zig");
    _ = @import("field.zig");
    _ = match_finder;
    _ = prefix_code;
    _ = @import("io_reader_test.zig");
    _ = @import("io_writer_test.zig");
}
