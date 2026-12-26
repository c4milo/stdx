//! Proofs of the zlib container with sapo under CBMC (decision 97 as amended): each part of a stream
//! that `decoder.zig` reads (RFC 1950 §2.2). Only `zig build verify` compiles this file, over the
//! module `zlib` with a stand-in for the DEFLATE decoder and a stub for the Adler-32.
//!
//! Each proof makes one call for one part, from any place in it and in the call's input. A call that
//! waits keeps all that the next one goes on from. So the proofs hold for each split into calls.
const std = @import("std");
const sapo = @import("sapo");
const checksum = @import("hash");
const codec = @import("codec");
const zlib = @import("zlib");

const Decoder = zlib.Decoder;
const Error = zlib.Error;
const Phase = @FieldType(Decoder, "phase");
const Cursor = sapo.private(zlib, "decoder.Cursor");
const read_header = sapo.private(zlib, "decoder.read_header");
const decode_stream = sapo.private(zlib, "decoder.decode_stream");
const read_trailer = sapo.private(zlib, "decoder.read_trailer");

/// The numbers of RFC 1950 §2.2, and no constant of the module, so that a wrong one there fails.
const rfc = struct {
    const header_len = 2;
    const trailer_len = 4;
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

/// The bytes of a call before the part and after it, and the bytes that one call gives to the DEFLATE
/// decoder.
const earlier_len = 2;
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

/// The options of a call that reads a part of at most `part_len` bytes. A loop makes a pass for each
/// byte, or in `init` for each path of the checksum, the test that ends it, and one pass to spare. The
/// one copy of a call fills the field.
fn one_call(comptime part_len: usize) sapo.Options {
    const unwind_margin: u32 = 2;
    return .{
        .unwind = @max(part_len, std.enums.values(checksum.Adler32Path).len) + unwind_margin,
        .copy_len_max = part_len,
        .stubs = &.{sapo.stub(checksum.adler32, any_adler32)},
    };
}

/// One call in the middle of a stream: `stream` begins at the part that the decoder reads.
const Call = struct {
    decoder: Decoder,
    /// The Adler-32 before the call.
    adler32: u32,
    stream: []const u8,
    input: []const u8,
    cursor: Cursor,

    /// A call for the part after the first `earlier_len` bytes of `storage`. The field holds fewer than
    /// `field_len` bytes of the part, and the input begins at any byte that the field has or before.
    fn init(call: *Call, phase: Phase, storage: []u8, field_len: usize) void {
        call.adler32 = sapo.any(u32);
        call.decoder.init(.none());
        call.decoder.phase = phase;
        call.decoder.adler32 = call.adler32;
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

    /// Requires that a call which read a piece of the field of `phase` keeps each byte of it, and
    /// changes nothing else.
    fn check_waits(call: *const Call, status: ?codec.Status, phase: Phase) void {
        sapo.assert(status == .needs_input and call.decoder.phase == phase, "a piece of a field waits");
        const field = call.decoder.field.held();
        sapo.assert(call.end() == call.stream.len and field.len == call.stream.len, "the field takes each byte");
        const at = sapo.any(usize);
        if (at < field.len) sapo.assert(field[at] == call.stream[at], "it holds the bytes in their order");
        sapo.assert(call.decoder.adler32 == call.adler32, "the Adler-32 stays");
    }
};

/// The cause that RFC 1950 §2.2 and §2.3 give to refuse a header, or null for one to take and for a
/// piece of one.
fn header_refusal(header: []const u8) ?Error {
    if (header.len < rfc.header_len) return null;
    const cmf = header[0];
    const flg = header[1];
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
    var storage: [earlier_len + rfc.header_len + rest_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.header, &storage, rfc.header_len);
    const stream = call.stream;
    const status = read_header(&call.decoder, call.input, &call.cursor) catch |err| {
        return sapo.assert(header_refusal(stream) == @as(?Error, err), "the refusal has the RFC's cause");
    };
    sapo.assert(header_refusal(stream) == null, "no other header is taken");
    if (stream.len < rfc.header_len) return call.check_waits(status, .header);
    sapo.assert(status == null, "the header is whole");
    sapo.assert(call.end() == rfc.header_len and call.decoder.phase == .stream, "the DEFLATE stream comes next");
    sapo.assert(call.decoder.field.held().len == 0, "the trailer's field is empty");
    sapo.assert(call.decoder.adler32 == call.adler32, "the header is no part of the Adler-32");
    sapo.assert(call.decoder.stream.window_len == @as(usize, rfc.window_len_min) << @intCast(stream[0] >> rfc.cinfo_shift), "the window is the one of CINFO");
}

pub const proof_header_options = one_call(rfc.header_len);

/// The DEFLATE decoder takes the rest of the input and of the output, and the Adler-32 covers each
/// byte that it wrote.
pub fn proof_stream() void {
    var storage: [earlier_len + stream_len_max]u8 = undefined;
    var output_storage: [earlier_len + stream_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.stream, &storage, 1);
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
    sapo.assert(!stream.refuses, "a refusal of the DEFLATE decoder ends the stream");
    sapo.assert(stream.took(call.stream, space), "it takes the rest of the input and of the output");
    sapo.assert(call.end() == given.consumed and call.cursor.written == written + given.written, "the call counts what it took and wrote");
    sapo.assert(hashed_from == call.adler32 and hashed.ptr == space.ptr and hashed.len == given.written, "the Adler-32 covers each byte written");
    sapo.assert(call.decoder.adler32 == hash, "the decoder keeps the Adler-32");
    sapo.assert(call.decoder.field.held().len == 0, "the trailer's field stays empty");
    if (given.status == .done) return sapo.assert(status == null and call.decoder.phase == .trailer, "the trailer follows the stream");
    sapo.assert(status == given.status and call.decoder.phase == .stream, "the call ends as the DEFLATE decoder ends");
}

pub const proof_stream_options = one_call(stream_len_max);

/// The trailer ends the stream when it holds the Adler-32 of what the calls wrote, most significant
/// byte first (RFC 1950 §2.2).
pub fn proof_trailer() void {
    var storage: [earlier_len + rfc.trailer_len + rest_len_max]u8 = undefined;
    var call: Call = undefined;
    call.init(.trailer, &storage, rfc.trailer_len);
    const is_whole = call.stream.len >= rfc.trailer_len;
    const is_right = is_whole and std.mem.readInt(u32, call.stream[0..rfc.trailer_len], .big) == call.adler32;
    const status = read_trailer(&call.decoder, call.input, &call.cursor) catch |err| {
        return sapo.assert(err == error.ChecksumMismatch and is_whole and !is_right, "only another Adler-32 is refused");
    };
    if (!is_whole) return call.check_waits(status, .trailer);
    sapo.assert(status == .done and is_right and call.decoder.phase == .done, "the trailer is the stream's");
    sapo.assert(call.end() == rfc.trailer_len, "the bytes after the stream stay");
}

pub const proof_trailer_options = one_call(rfc.trailer_len);
