//! utf8: RFC 3629's UTF-8, for the modules that read or write characters (decision 86, design §3).
//!
//! - `is_valid` checks a whole slice at the widest vector the caller's features allow: 16 lanes
//!   on every target, and on x86-64 32 with AVX2 and 64 with AVX-512 (decisions 38 and 39). A
//!   slice shorter than `constants.short_len_max` is checked by words and octets instead.
//! - `character_count` counts the characters of a slice that is UTF-8 whole.
//! - `Validator` checks a text one octet at a time, and keeps a character that two calls split.
//!   `spec/lean/Stdx/Utf8.lean` proves it against RFC 3629 §4's syntax (decision 28).
//! - `block` judges a block of octets in a vector loop of the caller's, given the block before it,
//!   and `cut_character_len` gives the octets of a character that a slice's end cuts.
//! - `character_len` gives the octets of the one character that starts a slice.
//! - `encoded_len`, `encode` and `encoded` write a code point as octets, and `decode` reads the
//!   code point of one checked character (RFC 3629 §3).
//! - `proofs` holds sapo's proofs of the checks, which only `zig build verify` compiles (decision
//!   97 as amended on 2026-12-17).
//!
//! The module imports `platform` alone, for the type `CpuFeatures` that `is_valid` takes (decision
//! 86 as amended on 2026-12-01). The wider copies of the check run in its variant objects
//! (variants.zig, decision 21). `json` checks its strings with `block` and writes its `\u`
//! escapes, and `regex` reads a pattern's characters and writes the octets its programs take.
//!
//! ```zig
//! if (!utf8.is_valid(text, features)) return error.InvalidUtf8;
//!
//! var validator: utf8.Validator = .{};
//! for (piece) |octet| {
//!     if (!validator.accept(octet)) return error.InvalidUtf8;
//! }
//! // At the text's end: validator.between_characters() says no character is cut.
//! ```

pub const constants = @import("constants.zig");

const valid_level = @import("valid_level.zig");
/// Whether a slice is UTF-8 whole (RFC 3629 §4), at the widest vector the caller's
/// `platform.CpuFeatures` allow (decisions 38 and 39).
pub const is_valid = valid_level.is_valid;
/// The A/B probe: `is_valid` through main's copy of the check.
pub const is_valid_before = valid_level.is_valid_before;

const count = @import("count.zig");
/// The characters of a slice, its code points, when it is UTF-8 whole; null when it is not.
pub const character_count = count.character_count;

const validator = @import("validator.zig");
/// Where a check of UTF-8 stands between octets: `accept` takes the next octet, and
/// `between_characters` says whether a character is whole.
pub const Validator = validator.Validator;
/// The octets of the character that starts a slice, when the slice holds all of it and it is
/// UTF-8, or null.
pub const character_len = validator.character_len;

const encoding = @import("encoding.zig");
/// The octets of a code point's UTF-8 (RFC 3629 §3).
pub const encoded_len = encoding.encoded_len;
/// Writes a code point's UTF-8 into a slice of `encoded_len` octets.
pub const encode = encoding.encode;
/// A code point's UTF-8 as an array of a length the caller knows at compile time.
pub const encoded = encoding.encoded;
/// The code point of one whole character that the caller checked.
pub const decode = encoding.decode;

const block_file = @import("block.zig");
/// The check of one block of 16, 32 or 64 octets, for a vector loop of the caller's: the lanes on
/// which a block's octets break RFC 3629 §4, given the block before it (decision 37).
pub const block = struct {
    /// How a block is judged: by compares, on every target, or by the lookup, where `has_lookup`
    /// holds at 16 lanes and in a variant object of x86-64 at 32 and 64.
    pub const Form = block_file.Form;
    /// Whether this target looks 16 lanes up in a table of 16 in one instruction.
    pub const has_lookup = block_file.has_lookup;
    /// The lanes of a block that UTF-8 rules out there, as bools, by the lookup where the target has
    /// it at 16 lanes and by the compares otherwise.
    pub const error_lanes = block_file.error_lanes;
    /// The same verdict as octets, nonzero on a lane the check flags, by the form the caller names.
    pub const error_octets = block_file.error_octets;
};
/// The octets at the end of a slice that start a character it cuts, when all before them is whole
/// UTF-8.
pub const cut_character_len = block_file.cut_character_len;

/// sapo's proofs of the module's checks (decision 97 as amended on 2026-12-17). sapo's proof build
/// alone uses a proof, and gives the module `sapo`. Code in another build that uses a proof fails
/// to compile, since that build has no module `sapo`.
pub const proofs = @import("utf8_proofs.zig");

test {
    _ = constants;
    _ = valid_level;
    _ = @import("valid_short.zig");
    _ = count;
    _ = @import("valid.zig");
    _ = @import("valid_test.zig");
    _ = block_file;
    _ = validator;
    _ = encoding;
}
