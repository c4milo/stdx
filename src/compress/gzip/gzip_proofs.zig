//! Proofs of the gzip container with sapo under CBMC (decision 97 as amended): each part of a member
//! that `decoder.zig` reads (RFC 1952 §2.3). Only `zig build verify` compiles this file, over the
//! module `gzip` with a stand-in for the DEFLATE decoder and a stub for the CRC-32.
//!
//! Each proof makes one call for one part, from any place in it and in the call's input. A call that
//! waits keeps all that the next one goes on from. So the proofs hold for each split into calls.
const std = @import("std");
const sapo = @import("sapo");
const checksum = @import("hash");
const codec = @import("codec");
const gzip = @import("gzip");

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

/// The numbers of RFC 1952 §2.3, and no constant of the module, so that a wrong one there fails.
const rfc = struct {
    const fixed_header_len = 10;
    const xlen_len = 2;
    const crc16_len = 2;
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

/// The bytes of a call before the part and after it, and the bytes of a part with no fixed length.
const earlier_len = 2;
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

/// The options of a call that reads a part of at most `part_len` bytes. A loop makes a pass for each
/// byte, or in `init` for each path of the checksum, the test that ends it, and one pass to spare. The
/// one copy of a call fills the field.
fn one_call(comptime part_len: usize) sapo.Options {
    const unwind_margin: u32 = 2;
    return .{
        .unwind = @max(part_len, std.enums.values(checksum.Crc32Path).len) + unwind_margin,
        .copy_len_max = part_len,
        .stubs = &.{sapo.stub(checksum.crc32, any_crc32)},
    };
}

/// The numbers that one call leaves for the next, beside the CRC-32 of the header.
const Kept = struct { flags: u8, extra_left: u16, crc32: u32, size: u32 };

/// One call in the middle of a member: `stream` begins at the part that the decoder reads.
const Call = struct {
    decoder: Decoder,
    /// The numbers that the call must leave. A proof changes those that its part writes.
    kept: Kept,
    stream: []const u8,
    input: []const u8,
    cursor: Cursor,

    /// A call for the part after the first `earlier_len` bytes of `storage`. The field holds fewer than
    /// `field_len` bytes of the part, and the input begins at any byte that the field has or before.
    fn init(call: *Call, phase: Phase, storage: []u8, field_len: usize) void {
        call.kept = sapo.any(Kept);
        call.decoder.init(.none());
        call.decoder.phase = phase;
        call.decoder.flags = call.kept.flags;
        call.decoder.extra_left = call.kept.extra_left;
        call.decoder.crc32 = call.kept.crc32;
        call.decoder.size = call.kept.size;
        call.decoder.header_crc = sapo.any(u32);
        hash = call.decoder.header_crc;
        probe = sapo.any(usize);
        const given = sapo.any_slice(u8, storage);
        sapo.assume(given.len >= earlier_len);
        call.stream = given[earlier_len..];
        call.decoder.field = sapo.any(@FieldType(Decoder, "field"));
        const held: usize = call.decoder.field.held_len;
        sapo.assume(held < field_len and held <= call.stream.len);
        for (call.decoder.field.held(), 0..) |byte, at| sapo.assume(byte == call.stream[at]);
        const start = sapo.any(usize);
        sapo.assume(start <= earlier_len + held);
        call.input = given[start..];
        call.cursor = .{ .consumed = earlier_len + held - start, .written = 0 };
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

    /// Requires that the call leaves the numbers of `kept`.
    fn check_kept(call: *const Call) void {
        const decoder = &call.decoder;
        const kept = &call.kept;
        sapo.assert(decoder.flags == kept.flags and decoder.extra_left == kept.extra_left, "the numbers of the header stay");
        sapo.assert(decoder.crc32 == kept.crc32 and decoder.size == kept.size, "the numbers of the output stay");
    }

    /// Requires that a call which read a piece of the field of `phase` keeps each byte of it, and
    /// changes nothing else.
    fn check_waits(call: *const Call, status: ?codec.Status, phase: Phase) void {
        sapo.assert(status == .needs_input and call.decoder.phase == phase, "a piece of a field waits");
        const field = call.decoder.field.held();
        sapo.assert(call.end() == call.stream.len and field.len == call.stream.len, "the field takes each byte");
        if (probe < field.len) sapo.assert(field[probe] == call.stream[probe], "it holds the bytes in their order");
        sapo.assert(hashed_len == 0 and call.decoder.header_crc == hash, "the CRC16 waits for the whole field");
        call.check_kept();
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

/// The cause that RFC 1952 §2.3.1 and §2.3.1.2 give to refuse a header, or null for one to take and for
/// a piece of one.
fn header_refusal(header: []const u8) ?Error {
    if (header.len < rfc.fixed_header_len) return null;
    // RFC 1952 §2.3.1.2: a decompressor must check ID1, ID2 and CM.
    if (header[0] != rfc.id1 or header[1] != rfc.id2) return error.InvalidIdentification;
    // RFC 1952 §2.3.1: CM 8 is DEFLATE.
    if (header[rfc.cm_place] != rfc.cm_deflate) return error.InvalidMethod;
    // RFC 1952 §2.3.1.2: a decompressor must give an error if any reserved bit is nonzero.
    return if (header[rfc.flg_place] & rfc.reserved != 0) error.ReservedFlagSet else null;
}

/// The fixed header is taken or refused as RFC 1952 says, and FLG names the next part.
pub fn proof_fixed_header() void {
    var storage: [earlier_len + rfc.fixed_header_len + rest_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.header, &storage, rfc.fixed_header_len);
    const stream = call.stream;
    const status = read_header(&call.decoder, call.input, &call.cursor) catch |err| {
        return sapo.assert(header_refusal(stream) == @as(?Error, err), "the refusal has the RFC's cause");
    };
    sapo.assert(header_refusal(stream) == null, "no other header is taken");
    if (stream.len < rfc.fixed_header_len) return call.check_waits(status, .header);
    sapo.assert(status == null, "the header is whole");
    sapo.assert(call.end() == rfc.fixed_header_len, "the bytes after the header stay");
    call.kept.flags = stream[rfc.flg_place];
    call.check_kept();
    call.check_next(part_from(stream[rfc.flg_place], .extra_len));
    call.check_hashed(rfc.fixed_header_len);
}

pub const proof_fixed_header_options = one_call(rfc.fixed_header_len);

/// XLEN has two bytes, least significant first (RFC 1952 §2.1).
pub fn proof_extra_len() void {
    var storage: [earlier_len + rfc.xlen_len + rest_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.extra_len, &storage, rfc.xlen_len);
    const status = read_extra_len(&call.decoder, call.input, &call.cursor);
    if (call.stream.len < rfc.xlen_len) return call.check_waits(status, .extra_len);
    sapo.assert(status == null, "XLEN is whole");
    call.check_next(.extra);
    sapo.assert(call.end() == rfc.xlen_len, "the bytes after XLEN stay");
    call.kept.extra_left = call.stream[0] + @as(u16, rfc.xlen_high) * call.stream[1];
    call.check_kept();
    call.check_hashed(rfc.xlen_len);
}

pub const proof_extra_len_options = one_call(rfc.xlen_len);

/// The extra field takes as many bytes as XLEN says, over any count of calls.
pub fn proof_extra() void {
    var storage: [earlier_len + skipped_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.extra, &storage, 1);
    const status = skip_extra(&call.decoder, call.input, &call.cursor);
    const skipped = @min(call.kept.extra_left, call.stream.len);
    sapo.assert(call.end() == skipped, "the call skips what the field and the input have");
    call.check_hashed(skipped);
    call.kept.extra_left -= @intCast(skipped);
    call.check_kept();
    const is_whole = call.kept.extra_left == 0;
    const expected: ?codec.Status = if (is_whole) null else .needs_input;
    sapo.assert(status == expected, "the field ends with its last byte");
    call.check_next(if (is_whole) part_from(call.decoder.flags, .name) else .extra);
}

pub const proof_extra_options = one_call(skipped_len_max);

/// The name and the comment each end with the first zero byte (RFC 1952 §2.3.1).
pub fn proof_terminated() void {
    var storage: [earlier_len + skipped_len_max]u8 = undefined;
    var call: Call = undefined;
    const phase: Phase = if (sapo.any(bool)) .name else .comment;
    call.init(phase, &storage, 1);
    const status = skip_terminated(&call.decoder, call.input, &call.cursor);
    const skipped = call.end();
    call.check_hashed(skipped);
    call.check_kept();
    const at = sapo.any(usize);
    if (at < skipped and at != skipped - 1) sapo.assert(call.stream[at] != 0, "the call skips no zero but the last byte");
    if (skipped == 0 or call.stream[skipped - 1] != 0) {
        sapo.assert(status == .needs_input and skipped == call.stream.len, "a text with no zero waits");
        return call.check_next(phase);
    }
    sapo.assert(status == null, "the text ends with its zero");
    call.check_next(part_from(call.decoder.flags, if (phase == .name) .comment else .header_crc));
}

pub const proof_terminated_options = one_call(skipped_len_max);

/// The CRC16 is the two least significant bytes of the header's CRC-32 (RFC 1952 §2.3.1).
pub fn proof_header_crc() void {
    var storage: [earlier_len + rfc.crc16_len + rest_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.header_crc, &storage, rfc.crc16_len);
    const is_whole = call.stream.len >= rfc.crc16_len;
    const is_right = is_whole and std.mem.readInt(u16, call.stream[0..rfc.crc16_len], .little) == @as(u16, @truncate(call.decoder.header_crc));
    const status = read_header_crc(&call.decoder, call.input, &call.cursor) catch |err| {
        return sapo.assert(err == error.HeaderChecksumMismatch and is_whole and !is_right, "only another CRC16 is refused");
    };
    if (!is_whole) return call.check_waits(status, .header_crc);
    sapo.assert(status == null and is_right, "the CRC16 is the header's");
    call.check_next(.stream);
    call.check_kept();
    sapo.assert(call.end() == rfc.crc16_len, "the bytes after the CRC16 stay");
}

pub const proof_header_crc_options = one_call(rfc.crc16_len);

/// The DEFLATE decoder takes the rest of the input and of the output. The CRC-32 and the length
/// cover each byte that it wrote.
pub fn proof_stream() void {
    var storage: [earlier_len + skipped_len_max]u8 = undefined;
    var output_storage: [earlier_len + skipped_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.stream, &storage, 1);
    hash = call.kept.crc32;
    const output = sapo.any_slice(u8, &output_storage);
    const written = sapo.any(usize);
    sapo.assume(written <= earlier_len and written <= output.len);
    call.cursor.written = written;
    const space = output[written..];
    const given = sapo.any(codec.Progress);
    sapo.assume(given.consumed <= call.stream.len and given.written <= space.len);
    const stream = &call.decoder.stream;
    stream.progress = given;
    stream.refuses = sapo.any(bool);
    const status = decode_stream(&call.decoder, call.input, output, &call.cursor) catch {
        return sapo.assert(stream.refuses, "a refusal is the DEFLATE decoder's");
    };
    sapo.assert(!stream.refuses, "a refusal of the DEFLATE decoder ends the member");
    sapo.assert(stream.took(call.stream, space), "it takes the rest of the input and of the output");
    sapo.assert(call.end() == given.consumed and call.cursor.written == written + given.written, "the call counts what it took and wrote");
    sapo.assert(hashed_len == given.written, "the CRC-32 covers each byte written");
    if (probe < given.written) sapo.assert(probed == space[probe], "it covers the bytes in their order");
    call.kept.crc32 = hash;
    call.kept.size +%= @intCast(given.written);
    call.check_kept();
    if (given.status == .done) {
        sapo.assert(status == null, "the stream is whole");
        return call.check_next(.trailer);
    }
    sapo.assert(status == given.status and call.decoder.phase == .stream, "the call ends as the DEFLATE decoder ends");
}

pub const proof_stream_options = one_call(skipped_len_max);

/// The cause that RFC 1952 §2.3.1 gives to refuse a trailer as far as `trailer` holds it, or null.
fn trailer_refusal(trailer: []const u8, kept: Kept) ?Error {
    if (trailer.len < rfc.crc32_len) return null;
    // RFC 1952 §2.1: each number has its least significant byte first.
    if (std.mem.readInt(u32, trailer[0..rfc.crc32_len], .little) != kept.crc32) return error.ChecksumMismatch;
    if (trailer.len < rfc.trailer_len) return null;
    return if (std.mem.readInt(u32, trailer[rfc.crc32_len..rfc.trailer_len], .little) != kept.size) error.SizeMismatch else null;
}

/// The trailer ends the member when it holds the CRC-32 and the length of what the calls wrote. Each
/// of the two is refused as soon as it is whole.
pub fn proof_trailer() void {
    var storage: [earlier_len + rfc.trailer_len + rest_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.trailer, &storage, rfc.trailer_len);
    const cause = trailer_refusal(call.stream, call.kept);
    // The call that read the last byte of another CRC-32 refused it.
    sapo.assume(call.decoder.field.held().len < rfc.crc32_len or cause != @as(?Error, error.ChecksumMismatch));
    const status = read_trailer(&call.decoder, call.input, &call.cursor) catch |err| {
        return sapo.assert(cause == @as(?Error, err), "the refusal has the RFC's cause");
    };
    sapo.assert(cause == null, "no other trailer is taken");
    if (call.stream.len < rfc.trailer_len) return call.check_waits(status, .trailer);
    sapo.assert(status == .done and call.decoder.phase == .done, "a whole trailer ends the member");
    sapo.assert(call.end() == rfc.trailer_len, "the bytes after the member stay");
}

pub const proof_trailer_options = one_call(rfc.trailer_len);
