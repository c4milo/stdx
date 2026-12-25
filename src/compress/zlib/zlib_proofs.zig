//! Proofs of the zlib container with sapo under CBMC (decision 97 as amended): each part of a stream
//! that `decoder.zig` reads (RFC 1950 §2.2). Only `zig build verify` compiles this file, over the
//! module `zlib` with a stand-in for the DEFLATE decoder and a stub for the Adler-32.
//!
//! Each proof makes one call for one part, from any place in it and in the call's input. So the
//! proofs hold for each split of a stream into calls.
const std = @import("std");
const sapo = @import("sapo");
const checksum = @import("hash");
const zlib = @import("zlib");

const constants = zlib.constants;
const Decoder = zlib.Decoder;
const Error = zlib.Error;
const Phase = @FieldType(Decoder, "phase");
const Cursor = sapo.private(zlib, "decoder.Cursor");
const read_header = sapo.private(zlib, "decoder.read_header");
const decode_stream = sapo.private(zlib, "decoder.decode_stream");
const read_trailer = sapo.private(zlib, "decoder.read_trailer");

/// The numbers of RFC 1950 §2.2, apart from the module's own, so that a wrong one there fails.
const rfc = struct {
    const cmf_weight = 256;
    const check_divisor = 31;
    const cm_mask = 0b0000_1111;
    const cm_deflate = 8;
    const cinfo_shift = 4;
    const cinfo_max = 7;
    const fdict = 0b0010_0000;
    /// The window of CINFO 0.
    const window_len_min = 256;
};

/// The most that a proof may hold. A smaller limit than sapo's own lets more proofs run at once.
const memory_mib = 1024;

/// The bytes after a field, and the bytes that one call gives to the DEFLATE decoder.
const rest_len_max = 2;
const stream_len_max = 12;

/// The value that the Adler-32 went on from, the bytes that it took, and what it gave.
threadlocal var hashed_from: u32 = 0;
threadlocal var hashed: []const u8 = &.{};
threadlocal var hash: u32 = 0;

/// Takes the place of `checksum.adler32`, which has no proof here: any value for any bytes.
fn any_adler32(path: checksum.Adler32Path, before: u32, octets: []const u8) u32 {
    _ = path;
    hashed_from = before;
    hashed = octets;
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
        .stubs = &.{sapo.stub(checksum.adler32, any_adler32)},
    };
}

/// One call in the middle of a stream: `stream` begins at the part that the decoder reads.
const Call = struct {
    decoder: Decoder,
    stream: []const u8,
    input: []const u8,
    cursor: Cursor,

    /// A call whose field holds the first bytes of `stream`, fewer than `field_len`, and whose input
    /// begins at any one of them.
    fn init(call: *Call, phase: Phase, stream: []const u8, field_len: usize) void {
        call.decoder.init(.none());
        call.decoder.phase = phase;
        call.decoder.adler32 = sapo.any(u32);
        call.decoder.field.octets = sapo.any(@FieldType(@FieldType(Decoder, "field"), "octets"));
        const held = sapo.any(usize);
        sapo.assume(held < field_len and held <= stream.len);
        call.decoder.field.held_len = @intCast(held);
        for (call.decoder.field.held(), 0..) |byte, at| sapo.assume(byte == stream[at]);
        const start = sapo.any(usize);
        sapo.assume(start <= held);
        call.stream = stream;
        call.input = stream[start..];
        call.cursor = .{ .consumed = held - start, .written = 0 };
    }

    /// The bytes of `stream` before the place where the call ended.
    fn end(call: *const Call) usize {
        return call.stream.len - (call.input.len - call.cursor.consumed);
    }
};

/// The cause that RFC 1950 §2.2 and §2.3 give to refuse a header, or null for one to take.
fn header_refusal(cmf: u8, flg: u8) ?Error {
    // RFC 1950 §2.2: CMF * 256 + FLG is a multiple of 31.
    if ((@as(u32, cmf) * rfc.cmf_weight + flg) % rfc.check_divisor != 0) return error.InvalidHeaderCheck;
    // RFC 1950 §2.3: a decompressor must give an error if CM is not 8.
    if (cmf & rfc.cm_mask != rfc.cm_deflate) return error.InvalidMethod;
    // RFC 1950 §2.2: values of CINFO above 7 are not allowed.
    if (cmf >> rfc.cinfo_shift > rfc.cinfo_max) return error.InvalidWindowSize;
    // RFC 1950 §2.3: a decompressor must reject FDICT when no preset dictionary is in use.
    return if (flg & rfc.fdict != 0) error.PresetDictionary else null;
}

/// The header is taken or refused as RFC 1950 says, and sets the window of the DEFLATE decoder.
pub fn proof_header() void {
    var storage: [constants.header_len + rest_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.header, sapo.any_slice(u8, &storage), constants.header_len);
    const stream = call.stream;
    const status = read_header(&call.decoder, call.input, &call.cursor) catch |err| {
        sapo.assert(stream.len >= constants.header_len, "a part of a header is not refused");
        const cause = header_refusal(stream[0], stream[1]) orelse return sapo.assert(false, "a header of the RFC's form is taken");
        return sapo.assert(err == cause, "the refusal has the RFC's cause");
    };
    if (stream.len < constants.header_len) {
        return sapo.assert(status == .needs_input and call.end() == stream.len and call.decoder.phase == .header, "a part of a header waits");
    }
    sapo.assert(status == null and header_refusal(stream[0], stream[1]) == null, "no other header is taken");
    sapo.assert(call.end() == constants.header_len and call.decoder.phase == .stream, "the DEFLATE stream comes next");
    sapo.assert(call.decoder.field.held().len == 0, "the trailer's field is empty");
    sapo.assert(call.decoder.stream.window_len == @as(usize, rfc.window_len_min) << @intCast(stream[0] >> rfc.cinfo_shift), "the window is the one of CINFO");
}

pub const proof_header_options = one_call(constants.header_len);

/// The DEFLATE decoder takes the rest of the input and of the output, and the Adler-32 covers each
/// byte that it wrote.
pub fn proof_stream() void {
    var storage: [stream_len_max]u8 = undefined;
    var output_storage: [stream_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.stream, sapo.any_slice(u8, &storage), 1);
    const before = call.decoder.adler32;
    const output = sapo.any_slice(u8, &output_storage);
    const given = sapo.any(@FieldType(@FieldType(Decoder, "stream"), "progress"));
    sapo.assume(given.consumed <= call.stream.len and given.written <= output.len);
    call.decoder.stream.progress = given;
    call.decoder.stream.refuses = sapo.any(bool);
    const status = decode_stream(&call.decoder, call.input, output, &call.cursor) catch {
        return sapo.assert(call.decoder.stream.refuses, "a refusal is the DEFLATE decoder's");
    };
    sapo.assert(!call.decoder.stream.refuses, "a refusal of the DEFLATE decoder ends the stream");
    sapo.assert(call.decoder.stream.input.ptr == call.stream.ptr and call.decoder.stream.input.len == call.stream.len, "it takes the rest of the input");
    sapo.assert(call.end() == given.consumed and call.cursor.written == given.written, "the call counts what it took and wrote");
    sapo.assert(hashed_from == before and hashed.ptr == output.ptr and hashed.len == given.written, "the Adler-32 covers each byte written");
    sapo.assert(call.decoder.adler32 == hash, "the decoder keeps the Adler-32");
    if (given.status == .done) return sapo.assert(status == null and call.decoder.phase == .trailer and call.decoder.field.held().len == 0, "the trailer follows the stream");
    sapo.assert(status == given.status and call.decoder.phase == .stream, "the call ends as the DEFLATE decoder ends");
}

pub const proof_stream_options = one_call(stream_len_max);

/// The trailer ends the stream when it holds the Adler-32 of what the calls wrote, most significant
/// byte first (RFC 1950 §2.2).
pub fn proof_trailer() void {
    var storage: [constants.trailer_len + rest_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.trailer, sapo.any_slice(u8, &storage), constants.trailer_len);
    const is_whole = call.stream.len >= constants.trailer_len;
    const is_right = is_whole and std.mem.readInt(u32, call.stream[0..constants.trailer_len], .big) == call.decoder.adler32;
    const status = read_trailer(&call.decoder, call.input, &call.cursor) catch |err| {
        return sapo.assert(err == error.ChecksumMismatch and is_whole and !is_right, "only another Adler-32 is refused");
    };
    if (!is_whole) return sapo.assert(status == .needs_input and call.end() == call.stream.len, "a part of a trailer waits");
    sapo.assert(status == .done and is_right and call.decoder.phase == .done, "the trailer is the stream's");
    sapo.assert(call.end() == constants.trailer_len, "the bytes after the stream stay");
}

pub const proof_trailer_options = one_call(constants.trailer_len);
