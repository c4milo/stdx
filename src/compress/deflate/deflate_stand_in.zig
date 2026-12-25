//! A small stand-in for the module `deflate`, which the proofs of `zlib` and `gzip` build in its
//! place (decision 97 as amended). The real decoder holds its window and its tables, and CBMC copies
//! them at each write. This one records what a container gives it, and gives what the proof chose.
const std = @import("std");
const codec = @import("codec");
const platform = @import("platform");
const assert = std.debug.assert;

pub const constants = @import("constants.zig");

pub const Corrupt = error{InvalidBlockType};
pub const Unsupported = error{};
pub const Error = Corrupt || Unsupported;

pub const Decoder = struct {
    features: platform.CpuFeatures,
    /// The window that the container set, or the whole one.
    window_len: usize,
    /// What `decode` gives, which the proof sets: the progress, or an error where `refuses` is set.
    progress: codec.Progress,
    refuses: bool,
    /// The input and the output of the last call.
    input: []const u8,
    output: []u8,

    pub fn init(self: *Decoder, features: platform.CpuFeatures) void {
        self.features = features;
        self.window_len = constants.window_len;
    }

    /// Asserts what the real one asserts of a window.
    pub fn limit_window(self: *Decoder, window_len: usize) void {
        assert(std.math.isPowerOfTwo(window_len) and window_len <= constants.window_len);
        self.window_len = window_len;
    }

    pub fn decode(self: *Decoder, input: []const u8, output: []u8) Error!codec.Progress {
        codec.check_entry(input, output);
        self.input = input;
        self.output = output;
        return if (self.refuses) error.InvalidBlockType else self.progress;
    }

    /// Whether the last call got these two slices.
    pub fn took(self: *const Decoder, input: []const u8, output: []const u8) bool {
        return std.meta.eql(self.input, input) and self.output.ptr == output.ptr and self.output.len == output.len;
    }
};
