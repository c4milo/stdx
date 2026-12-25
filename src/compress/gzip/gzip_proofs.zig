//! Proofs of the gzip container with sapo under CBMC (decision 97 as amended): each part of a member
//! that `decoder.zig` reads (RFC 1952 §2.3). Only `zig build verify` compiles this file, over the
//! module `gzip` with a stand-in for the DEFLATE decoder and a stub for the CRC-32.
//!
//! Each proof makes one call for one part, from any place in it and in the call's input. So the
//! proofs hold for each split of a member into calls.
const std = @import("std");
const sapo = @import("sapo");
const checksum = @import("hash");
const gzip = @import("gzip");

const constants = gzip.constants;
const Decoder = gzip.Decoder;
const Error = gzip.Error;
const Phase = @FieldType(Decoder, "phase");
const Cursor = sapo.private(gzip, "decoder.Cursor");
const read_header = sapo.private(gzip, "decoder.read_header");
const read_extra_len = sapo.private(gzip, "decoder.read_extra_len");
const skip_extra = sapo.private(gzip, "decoder.skip_extra");
const skip_terminated = sapo.private(gzip, "decoder.skip_terminated");
const read_header_crc = sapo.private(gzip, "decoder.read_header_crc");
const decode_stream = sapo.private(gzip, "decoder.decode_stream");
const read_trailer = sapo.private(gzip, "decoder.read_trailer");

/// The numbers of RFC 1952 §2.3.1, apart from the module's own, so that a wrong one there fails.
const rfc = struct {
    const id1 = 0x1f;
    const id2 = 0x8b;
    const cm_deflate = 8;
    const cm_place = 2;
    const flg_place = 3;
    const fhcrc = 0b0000_0010;
    const fextra = 0b0000_0100;
    const fname = 0b0000_1000;
    const fcomment = 0b0001_0000;
    const reserved = 0b1110_0000;
    const xlen_high = 256;
    const crc32_len = 4;
    const trailer_len = 8;
};

/// The most that a proof may hold. A smaller limit than sapo's own lets more proofs run at once.
const memory_mib = 1024;

/// The bytes after a field, and the bytes of a part with no fixed length.
const rest_len_max = 2;
const skipped_len_max = 12;

/// The CRC-32 so far, and the bytes that it took: their count, and the one at any place `probe`.
threadlocal var hash: u32 = 0;
threadlocal var hashed_len: usize = 0;
threadlocal var probe: usize = 0;
threadlocal var probed: u8 = 0;

/// Takes the place of `checksum.crc32`, which has no proof here. It gives any value, and requires
/// that each call goes on from the value of the one before.
fn any_crc32(path: checksum.Crc32Path, before: u32, octets: []const u8) u32 {
    _ = path;
    sapo.assert(before == hash, "the CRC-32 goes on from the bytes before");
    if (probe >= hashed_len and probe - hashed_len < octets.len) probed = octets[probe - hashed_len];
    hashed_len += octets.len;
    hash = sapo.any(u32);
    return hash;
}

/// The options of a call that reads a part of at most `part_len` bytes: a pass for each byte, the
/// test that ends the loop, and one pass to spare.
fn one_call(comptime part_len: usize) sapo.Options {
    const unwind_margin = 2;
    return .{
        .unwind = part_len + rest_len_max + unwind_margin,
        .memory_mib = memory_mib,
        .stubs = &.{sapo.stub(checksum.crc32, any_crc32)},
    };
}

/// One call in the middle of a member: `stream` begins at the part that the decoder reads.
const Call = struct {
    decoder: Decoder,
    stream: []const u8,
    /// The bytes of the part that the calls before this one read.
    held: usize,
    input: []const u8,
    cursor: Cursor,

    /// A call whose field holds the first bytes of `stream`, fewer than `field_len`, and whose input
    /// begins at any one of them.
    fn init(call: *Call, phase: Phase, stream: []const u8, field_len: usize) void {
        call.decoder.init(.none());
        call.decoder.phase = phase;
        call.decoder.flags = sapo.any(u8);
        call.decoder.header_crc = sapo.any(u32);
        hash = call.decoder.header_crc;
        probe = sapo.any(usize);
        call.decoder.field.octets = sapo.any(@FieldType(@FieldType(Decoder, "field"), "octets"));
        call.held = sapo.any(usize);
        sapo.assume(call.held < field_len and call.held <= stream.len);
        call.decoder.field.held_len = @intCast(call.held);
        for (call.decoder.field.held(), 0..) |byte, at| sapo.assume(byte == stream[at]);
        const start = sapo.any(usize);
        sapo.assume(start <= call.held);
        call.stream = stream;
        call.input = stream[start..];
        call.cursor = .{ .consumed = call.held - start, .written = 0 };
    }

    /// The bytes of `stream` before the place where the call ended.
    fn end(call: *const Call) usize {
        return call.stream.len - (call.input.len - call.cursor.consumed);
    }

    /// Requires that the decoder reads `phase` next, with an empty field.
    fn check_next(call: *const Call, phase: Phase) void {
        sapo.assert(call.decoder.phase == phase, "the next part is the one that RFC 1952 names");
        sapo.assert(call.decoder.field.held().len == 0, "its field is empty");
    }

    /// Requires that the CRC16 covers the first `len` bytes of `stream`, or none where FLG names no
    /// CRC16.
    fn check_hashed(call: *const Call, len: usize) void {
        const covered = if (call.decoder.flags & rfc.fhcrc != 0) len else 0;
        sapo.assert(hashed_len == covered, "the CRC16 covers each byte of the header once");
        if (probe < covered) sapo.assert(probed == call.stream[probe], "it covers the bytes in their order");
        sapo.assert(call.decoder.header_crc == hash, "the decoder keeps the CRC-32");
    }
};

/// The first part that FLG names of those from `first` on, or the DEFLATE stream. RFC 1952 §2.3: XLEN
/// and the extra field, the name, the comment and the CRC16 come in this order.
fn part_from(flags: u8, first: Phase) Phase {
    if (first == .extra_len and flags & rfc.fextra != 0) return .extra_len;
    if ((first == .extra_len or first == .name) and flags & rfc.fname != 0) return .name;
    if (first != .header_crc and flags & rfc.fcomment != 0) return .comment;
    return if (flags & rfc.fhcrc != 0) .header_crc else .stream;
}

/// The cause that RFC 1952 §2.3.1 and §2.3.1.2 give to refuse a header, or null for one to take.
fn header_refusal(header: []const u8) ?Error {
    // RFC 1952 §2.3.1.2: a decompressor must check ID1, ID2 and CM.
    if (header[0] != rfc.id1 or header[1] != rfc.id2) return error.InvalidIdentification;
    // RFC 1952 §2.3.1: CM 8 is DEFLATE.
    if (header[rfc.cm_place] != rfc.cm_deflate) return error.InvalidMethod;
    // RFC 1952 §2.3.1.2: a decompressor must give an error if any reserved bit is nonzero.
    return if (header[rfc.flg_place] & rfc.reserved != 0) error.ReservedFlagSet else null;
}

/// The fixed header is taken or refused as RFC 1952 says, and FLG names the next part.
pub fn proof_fixed_header() void {
    var storage: [constants.fixed_header_len + rest_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.header, sapo.any_slice(u8, &storage), constants.fixed_header_len);
    call.decoder.flags = 0;
    const stream = call.stream;
    const status = read_header(&call.decoder, call.input, &call.cursor) catch |err| {
        sapo.assert(stream.len >= constants.fixed_header_len, "a part of a header is not refused");
        const cause = header_refusal(stream) orelse return sapo.assert(false, "a header of the RFC's form is taken");
        return sapo.assert(err == cause, "the refusal has the RFC's cause");
    };
    if (stream.len < constants.fixed_header_len) {
        return sapo.assert(status == .needs_input and call.end() == stream.len and call.decoder.phase == .header, "a part of a header waits");
    }
    sapo.assert(status == null and header_refusal(stream) == null, "no other header is taken");
    sapo.assert(call.end() == constants.fixed_header_len, "the bytes after the header stay");
    sapo.assert(call.decoder.flags == stream[rfc.flg_place], "the flags are those of FLG");
    call.check_next(part_from(stream[rfc.flg_place], .extra_len));
    call.check_hashed(constants.fixed_header_len);
}

pub const proof_fixed_header_options = one_call(constants.fixed_header_len);

/// XLEN has two bytes, least significant first (RFC 1952 §2.1).
pub fn proof_extra_len() void {
    var storage: [constants.extra_len_len + rest_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.extra_len, sapo.any_slice(u8, &storage), constants.extra_len_len);
    const status = read_extra_len(&call.decoder, call.input, &call.cursor);
    if (call.stream.len < constants.extra_len_len) {
        return sapo.assert(status == .needs_input and call.end() == call.stream.len and call.decoder.phase == .extra_len, "a part of XLEN waits");
    }
    sapo.assert(status == null, "XLEN is whole");
    call.check_next(.extra);
    sapo.assert(call.end() == constants.extra_len_len, "the bytes after XLEN stay");
    sapo.assert(call.decoder.extra_left == call.stream[0] + @as(u16, rfc.xlen_high) * call.stream[1], "XLEN is the length of the extra field");
    call.check_hashed(constants.extra_len_len);
}

pub const proof_extra_len_options = one_call(constants.extra_len_len);

/// The extra field takes as many bytes as XLEN says, over any count of calls.
pub fn proof_extra() void {
    var storage: [skipped_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.extra, sapo.any_slice(u8, &storage), 1);
    call.decoder.extra_left = sapo.any(u16);
    const left = call.decoder.extra_left;
    const status = skip_extra(&call.decoder, call.input, &call.cursor);
    const skipped = @min(left, call.stream.len);
    sapo.assert(call.end() == skipped and call.decoder.extra_left == left - skipped, "the call skips what the field and the input have");
    sapo.assert(status == if (skipped < left) @as(@TypeOf(status), .needs_input) else null, "the field ends with its last byte");
    call.check_next(if (skipped < left) .extra else part_from(call.decoder.flags, .name));
    call.check_hashed(skipped);
}

pub const proof_extra_options = one_call(skipped_len_max);

/// The name and the comment each end with the first zero byte (RFC 1952 §2.3.1).
pub fn proof_terminated() void {
    var storage: [skipped_len_max]u8 = undefined;
    var call: Call = undefined;
    const phase: Phase = if (sapo.any(bool)) .name else .comment;
    call.init(phase, sapo.any_slice(u8, &storage), 1);
    const status = skip_terminated(&call.decoder, call.input, &call.cursor);
    call.check_hashed(call.end());
    const at = sapo.any(usize);
    if (at < call.end() and at != call.end() - 1) sapo.assert(call.stream[at] != 0, "the call skips no zero but the last byte");
    if (status != null) {
        sapo.assert(status == .needs_input and call.end() == call.stream.len and call.decoder.phase == phase, "a text with no zero waits");
        return sapo.assert(call.end() == 0 or call.stream[call.end() - 1] != 0, "the last byte is no zero");
    }
    sapo.assert(call.end() > 0 and call.stream[call.end() - 1] == 0, "the text ends with its zero");
    call.check_next(part_from(call.decoder.flags, if (phase == .name) .comment else .header_crc));
}

pub const proof_terminated_options = one_call(skipped_len_max);

/// The CRC16 is the two least significant bytes of the header's CRC-32 (RFC 1952 §2.3.1).
pub fn proof_header_crc() void {
    var storage: [constants.header_crc_len + rest_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.header_crc, sapo.any_slice(u8, &storage), constants.header_crc_len);
    const is_whole = call.stream.len >= constants.header_crc_len;
    const is_right = is_whole and std.mem.readInt(u16, call.stream[0..constants.header_crc_len], .little) == @as(u16, @truncate(call.decoder.header_crc));
    const status = read_header_crc(&call.decoder, call.input, &call.cursor) catch |err| {
        return sapo.assert(err == error.HeaderChecksumMismatch and is_whole and !is_right, "only another CRC16 is refused");
    };
    if (!is_whole) return sapo.assert(status == .needs_input and call.end() == call.stream.len, "a part of the CRC16 waits");
    sapo.assert(status == null and is_right, "the CRC16 is the header's");
    call.check_next(.stream);
    sapo.assert(call.end() == constants.header_crc_len, "the bytes after the CRC16 stay");
}

pub const proof_header_crc_options = one_call(constants.header_crc_len);

/// The DEFLATE decoder takes the rest of the input and of the output. The CRC-32 and the length
/// cover each byte that it wrote.
pub fn proof_stream() void {
    var storage: [skipped_len_max]u8 = undefined;
    var output_storage: [skipped_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.stream, sapo.any_slice(u8, &storage), 1);
    call.decoder.crc32 = hash;
    call.decoder.size = sapo.any(u32);
    const size = call.decoder.size;
    const output = sapo.any_slice(u8, &output_storage);
    const given = sapo.any(@FieldType(@FieldType(Decoder, "stream"), "progress"));
    sapo.assume(given.consumed <= call.stream.len and given.written <= output.len);
    call.decoder.stream.progress = given;
    call.decoder.stream.refuses = sapo.any(bool);
    const status = decode_stream(&call.decoder, call.input, output, &call.cursor) catch {
        return sapo.assert(call.decoder.stream.refuses, "a refusal is the DEFLATE decoder's");
    };
    sapo.assert(!call.decoder.stream.refuses, "a refusal of the DEFLATE decoder ends the member");
    sapo.assert(call.decoder.stream.input.ptr == call.stream.ptr and call.decoder.stream.input.len == call.stream.len, "it takes the rest of the input");
    sapo.assert(call.end() == given.consumed and call.cursor.written == given.written, "the call counts what it took and wrote");
    sapo.assert(hashed_len == given.written and call.decoder.crc32 == hash, "the CRC-32 covers each byte written");
    if (probe < given.written) sapo.assert(probed == output[probe], "it covers the bytes in their order");
    sapo.assert(call.decoder.size == size +% @as(u32, @intCast(given.written)), "the length counts each byte written");
    if (given.status == .done) {
        sapo.assert(status == null, "the stream is whole");
        return call.check_next(.trailer);
    }
    sapo.assert(status == given.status and call.decoder.phase == .stream, "the call ends as the DEFLATE decoder ends");
}

pub const proof_stream_options = one_call(skipped_len_max);

/// The trailer ends the member when it holds the CRC-32 and the length of what the calls wrote, least
/// significant byte first (RFC 1952 §2.1).
pub fn proof_trailer() void {
    var storage: [constants.trailer_len + rest_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.trailer, sapo.any_slice(u8, &storage), constants.trailer_len);
    call.decoder.crc32 = sapo.any(u32);
    call.decoder.size = sapo.any(u32);
    const stream = call.stream;
    const has_crc32 = stream.len >= rfc.crc32_len and std.mem.readInt(u32, stream[0..rfc.crc32_len], .little) == call.decoder.crc32;
    const has_size = stream.len >= rfc.trailer_len and std.mem.readInt(u32, stream[rfc.crc32_len..rfc.trailer_len], .little) == call.decoder.size;
    // The call that read the last byte of another CRC-32 refused it.
    sapo.assume(call.held < rfc.crc32_len or has_crc32);
    const status = read_trailer(&call.decoder, call.input, &call.cursor) catch |err| {
        if (err == error.ChecksumMismatch) return sapo.assert(stream.len >= rfc.crc32_len and !has_crc32, "the CRC-32 differs");
        return sapo.assert(err == error.SizeMismatch and stream.len >= rfc.trailer_len and has_crc32 and !has_size, "the length differs");
    };
    if (status != .done) {
        sapo.assert(stream.len < rfc.crc32_len or has_crc32, "another CRC-32 is refused as soon as it is whole");
        return sapo.assert(status == .needs_input and stream.len < rfc.trailer_len and call.end() == stream.len, "a part of a trailer waits");
    }
    sapo.assert(has_crc32 and has_size and call.decoder.phase == .done, "the trailer is the member's");
    sapo.assert(call.end() == constants.trailer_len, "the bytes after the member stay");
}

pub const proof_trailer_options = one_call(constants.trailer_len);
