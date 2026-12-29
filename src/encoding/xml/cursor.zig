//! A place in a text, and the way out of a function that reads past the end of one.

const refusal = @import("refusal.zig");

/// What the functions that read a token return beside their result. `NeedsMore` means that the text ends
/// inside the token. The parser then reads more of the document and starts the token again, and a caller of
/// the module never sees it.
pub const TokenError = refusal.Error || error{NeedsMore};

pub const Cursor = struct {
    source: []const u8 = "",
    /// The next byte to read.
    at: usize = 0,
};
