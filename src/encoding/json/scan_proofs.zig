//! Proofs of the scans that the readers of strings run on many bytes at once, with sapo under CBMC
//! (decision 97 as amended). Only `zig build verify` compiles this file.
//!
//! Each scan has a path of one byte at a time and a path of vectors, and each proof holds one of them to
//! what a string may carry (RFC 8259 §7), for each text of up to two vectors and a part of a third.
const std = @import("std");
const sapo = @import("sapo");
const json = @import("json");
const utf8 = @import("utf8");

/// The search for a path in this many files costs more branches than Zig allows by default.
const search_quota = 10_000;
const scan = struct {
    const plain_len_scalar = blk: {
        @setEvalBranchQuota(search_quota);
        break :blk sapo.private(json, "scan.plain_len_scalar");
    };
    const plain_len_vector = blk: {
        @setEvalBranchQuota(search_quota);
        break :blk sapo.private(json, "scan.plain_len_vector");
    };
    const content_len_scalar = blk: {
        @setEvalBranchQuota(search_quota);
        break :blk sapo.private(json, "scan.content_len_scalar");
    };
    const content_len_vector = blk: {
        @setEvalBranchQuota(search_quota);
        break :blk sapo.private(json, "scan.content_len_vector");
    };
    const utf8_run = blk: {
        @setEvalBranchQuota(search_quota);
        break :blk sapo.private(json, "scan.utf8_run");
    };
    const whitespace_len_scalar = blk: {
        @setEvalBranchQuota(search_quota);
        break :blk sapo.private(json, "scan.whitespace_len_scalar");
    };
    const copy = blk: {
        @setEvalBranchQuota(search_quota);
        break :blk sapo.private(json, "scan.copy");
    };
};

/// Whether a string carries `byte` as it is, and the byte is ASCII.
fn is_plain(byte: u8) bool {
    return byte >= ' ' and byte < '\x80' and byte != '"' and byte != '\\';
}

/// A run of plain bytes ends at the first byte that is not plain, or with the text.
fn check_plain_len(text: []const u8, len: usize) void {
    const place = sapo.any(usize);
    sapo.assert(len <= text.len, "the run lies in the text");
    if (place < len) sapo.assert(is_plain(text[place]), "the run holds plain bytes alone");
    if (len < text.len) sapo.assert(!is_plain(text[len]), "the byte after the run is not plain");
}

const byte_text_len_max = 8;

/// The lanes of a vector, and of the one that a CPU with AVX2 has.
const lanes = 16;
const wide_lanes = 32;

/// Two vectors, and the bytes past them.
const vectors = 2;
const tail_len = 8;

/// The passes that a loop over a text takes past its bytes: the one that ends it, and one more.
const unwind_margin = 2;

/// Two of the longest characters of UTF-8, less a byte.
const content_text_len = 7;

pub fn proof_plain_len_scalar() void {
    var storage: [byte_text_len_max]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    check_plain_len(text, scan.plain_len_scalar(text));
}
pub const proof_plain_len_scalar_options: sapo.Options = .{ .unwind = byte_text_len_max + 1 };

pub fn proof_plain_len_vector() void {
    var storage: [vectors * lanes + tail_len]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    const len = scan.plain_len_vector(lanes, text);
    check_plain_len(text, len);
    sapo.cover(len == storage.len - 1 and text.len == storage.len, "a run ends in the third vector");
}
pub const proof_plain_len_vector_options: sapo.Options = .{ .unwind = lanes + unwind_margin };

/// The same with the vectors that a CPU with AVX2 takes.
pub fn proof_plain_len_wide_vector() void {
    var storage: [vectors * wide_lanes + tail_len]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    const len = scan.plain_len_vector(wide_lanes, text);
    check_plain_len(text, len);
    sapo.cover(len == storage.len - 1 and text.len == storage.len, "a run ends in the third vector");
}
pub const proof_plain_len_wide_vector_options: sapo.Options = .{ .unwind = wide_lanes + unwind_margin };

/// The run of whitespace between two tokens (RFC 8259 §2).
pub fn proof_whitespace_len() void {
    var storage: [byte_text_len_max]u8 = undefined;
    const text = sapo.any_slice(u8, &storage);
    const len = scan.whitespace_len_scalar(text);
    const place = sapo.any(usize);
    const whitespace = " \t\n\r";
    sapo.assert(len <= text.len, "the run lies in the text");
    if (place < len) sapo.assert(std.mem.findScalar(u8, whitespace, text[place]) != null, "the run holds whitespace alone");
    if (len < text.len) sapo.assert(std.mem.findScalar(u8, whitespace, text[len]) == null, "the byte after the run is no whitespace");
}
pub const proof_whitespace_len_options: sapo.Options = .{ .unwind = byte_text_len_max + 1 };

/// A text longer than the 16 bytes that `copy` moves without a call.
const copied_len_max = 20;

/// The copy of a token, by moves that overlap.
pub fn proof_copy_moves_each_byte() void {
    var storage: [copied_len_max]u8 = undefined;
    const source = sapo.any_slice(u8, &storage);
    var target = sapo.any([copied_len_max]u8);
    const before = target;
    scan.copy(target[0..source.len], source);
    const place = sapo.any(usize);
    sapo.assume(place < target.len);
    sapo.assert(target[place] == if (place < source.len) source[place] else before[place], "each byte moves, and no byte after them changes");
}
pub const proof_copy_moves_each_byte_options: sapo.Options = .{ .copy_len_max = copied_len_max };

/// What `text` holds by `Validator`, which the proofs of `utf8` hold to RFC 3629 §4, and by the bytes that
/// a string must escape (RFC 8259 §7).
const Content = struct {
    /// Whether `text[0..len]` is whole characters with no byte to escape, for the `len` of `of`.
    is_run: bool,
    /// The longest such run.
    longest: usize,

    fn of(text: []const u8, len: usize) Content {
        var machine: utf8.Validator = .{};
        var is_whole = true;
        var content: Content = .{ .is_run = len == 0, .longest = 0 };
        for (text, 1..) |byte, end| {
            is_whole = is_whole and (byte >= '\x80' or is_plain(byte)) and machine.accept(byte);
            if (!is_whole or !machine.between_characters()) continue;
            content.longest = end;
            if (end == len) content.is_run = true;
        }
        return content;
    }
};

/// The text can end inside its last character.
pub fn proof_content_len_scalar() void {
    const text = sapo.any([content_text_len]u8);
    const len = scan.content_len_scalar(&text);
    sapo.assert(len == Content.of(&text, len).longest, "the run takes each whole character that it can");
    sapo.cover(len == text.len and text[0] >= '\xf0' and text[text.len - 1] >= '\x80', "a run of long characters");
}
pub const proof_content_len_scalar_options: sapo.Options = .{ .unwind = content_text_len + unwind_margin, .solver = .kissat };

/// Two vectors, and a character less a byte past them.
const run_text_len = vectors * lanes + utf8.constants.utf8_len_max - 1;

/// The run that the vectors take, from a first byte that is not ASCII: two vectors, and three bytes that
/// they leave to the scalar path.
pub fn proof_utf8_run() void {
    const text = sapo.any([run_text_len]u8);
    sapo.assume(text[0] >= '\x80');
    const run = scan.utf8_run(lanes, &text);
    sapo.assert(run.len <= vectors * lanes, "the run lies in the vectors");
    sapo.assert(Content.of(&text, run.len).is_run, "the run holds whole characters and nothing to escape");
    if (run.ascii_next) sapo.assert(run.len >= lanes, "a run that hands back took a vector");
    sapo.cover(run.len == vectors * lanes - 1 and !run.ascii_next, "a character that the last vector cuts stays");
    sapo.cover(run.ascii_next, "a vector of ASCII ends the run");
}
pub const proof_utf8_run_options: sapo.Options = .{ .unwind = run_text_len + unwind_margin };
