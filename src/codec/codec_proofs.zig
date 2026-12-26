//! sapo's proofs of the module `codec` (decision 97 as amended on 2026-12-25). `codec.zig` names this
//! file as `pub const proofs`. Only sapo's proof build uses a proof, and that build alone gives the
//! module `sapo`, as `src/unicode/utf8/utf8_proofs.zig` explains.
//!
//! A decoder reads bytes from a peer through these types, call after call. So a proof starts from any
//! state that the type can hold, and not from `init` alone, and it takes one step. Any run of steps
//! is then covered: each step leaves a state that the next proof starts from.
//!
//! The reference of the bit readers and the bit writer is a stream of bits: the bits that the state
//! kept, and then those of the bytes. `kept_then_octets` gives one bit of it. A proof takes any place in
//! the stream, so a fact about the bit at that place holds for each bit.

const std = @import("std");
const sapo = @import("sapo");
const constants = @import("constants.zig");
const status = @import("status.zig");
const Reader = @import("reader.zig").Reader;
const Writer = @import("writer.zig").Writer;
const Bits = @import("bit_reader.zig").Bits;
const BitReader = @import("bit_reader.zig").BitReader;
const BitWriter = @import("bit_writer.zig").BitWriter;
const backward = @import("bit_reader_backward.zig");
const Window = @import("window.zig").Window;
const Field = @import("field.zig").Field;

const octet_bits = @bitSizeOf(u8);

/// The most bytes that a proof of the readers and the writers gives them. `Writer` takes three paths
/// for a copy, and the longest starts at 17 bytes.
const octets_len_max = 40;

/// The most bytes in the proof of one read of bits. A refill takes 8 at most.
const bit_input_len_max = 12;

/// The most bytes of a backward stream. A read takes one path in the last 7 bytes and one before
/// them, so this holds both.
const backward_len_max = 24;

/// The ring of the window's proofs. The code is one text for each capacity.
const window_len = 16;

/// The most bytes of one append, more than two rings.
const append_len_max = 40;

/// The capacity of the field in its proof: the longest field of a container is gzip's header, of 10
/// bytes (RFC 1952 §2.3).
const field_len = 10;

/// The passes past the bytes of one bit buffer: the test that ends the loop, and one to spare.
const unwind_margin = 2;
const buffer_unwind = constants.bit_buffer_bits / octet_bits + unwind_margin;
const buffer_loops: sapo.Options = .{ .unwind = buffer_unwind };

/// The same for a proof that CaDiCaL ends sooner than sapo's own choice of a solver.
const buffer_loops_cadical: sapo.Options = .{ .unwind = buffer_unwind, .solver = .cadical };

/// Any place in a slice of `len` bytes. The proof ends here for an empty slice.
fn any_place(len: usize) usize {
    const at = sapo.any(usize);
    sapo.assume(at < len);
    return at;
}

/// A reader of `octets` that has read any number of them.
fn any_reader(octets: []const u8) Reader {
    const reader: Reader = .{ .octets = octets, .position = sapo.any(usize) };
    sapo.assume(reader.position <= octets.len);
    return reader;
}

/// A writer into the first bytes of `storage`, any number of them, some of them written.
fn any_writer(storage: []u8) Writer {
    const space_len = sapo.any(usize);
    sapo.assume(space_len <= storage.len);
    const writer: Writer = .{ .octets = storage[0..space_len], .position = sapo.any(usize) };
    sapo.assume(writer.position <= space_len);
    return writer;
}

/// Any bits that a state can keep: none is set above the count.
fn any_bits() Bits {
    const kept: Bits = .{ .buffer = sapo.any(u64), .count = sapo.any(u7) };
    sapo.assume(is_bits(kept));
    return kept;
}

fn is_bits(kept: Bits) bool {
    if (kept.count > constants.bit_buffer_bits) return false;
    return kept.count == constants.bit_buffer_bits or kept.buffer >> @intCast(kept.count) == 0;
}

/// The bit at `at` of `octets`, the least significant bit of a byte first (RFC 1951 §3.1.1).
fn octet_bit(octets: []const u8, at: usize) u1 {
    return @truncate(octets[at / octet_bits] >> @intCast(at % octet_bits));
}

/// The bit at `at` of the stream: the bits that the state kept, and then the bits of `octets`.
fn kept_then_octets(kept: Bits, octets: []const u8, at: usize) u1 {
    if (at < kept.count) return @truncate(kept.buffer >> @intCast(at));
    return octet_bit(octets, at - kept.count);
}

/// `take` gives the next bytes and moves past them, or refuses and moves nothing. `unread` gives them
/// back.
pub fn proof_take() void {
    var storage: [octets_len_max]u8 = undefined;
    var reader = any_reader(sapo.any_slice(u8, &storage));
    const start = reader.position;
    const len = sapo.any(usize);
    const taken = reader.take(len) catch {
        sapo.assert(len > reader.octets.len - start and reader.position == start, "a refused read reads nothing");
        return;
    };
    sapo.assert(taken.ptr == reader.octets.ptr + start and taken.len == len, "the bytes are the next ones");
    sapo.assert(reader.consumed() == start + len, "the count is right");
    reader.unread(len);
    sapo.assert(reader.position == start, "unread gives the bytes back");
}

/// `take_partial` gives as many of the next bytes as are left.
pub fn proof_take_partial() void {
    var storage: [octets_len_max]u8 = undefined;
    var reader = any_reader(sapo.any_slice(u8, &storage));
    const start = reader.position;
    const len_max = sapo.any(usize);
    const taken = reader.take_partial(len_max);
    sapo.assert(taken.ptr == reader.octets.ptr + start, "the bytes are the next ones");
    sapo.assert(taken.len == @min(len_max, reader.octets.len - start), "it takes no more than are left");
    sapo.assert(reader.consumed() == start + taken.len, "the count is right");
}

/// An integer that `write_int` writes in either byte order reads back through `take_int`.
fn int_reads_back(comptime T: type, endian: std.builtin.Endian) void {
    var storage: [octets_len_max]u8 = undefined;
    var writer = any_writer(&storage);
    const start = writer.position;
    const value = sapo.any(T);
    writer.write_int(T, value, endian) catch {
        sapo.assert(writer.octets.len - start < @sizeOf(T) and writer.position == start, "a refused write writes nothing");
        return;
    };
    var reader: Reader = .{ .octets = writer.written(), .position = start };
    const back = reader.take_int(T, endian) catch unreachable;
    sapo.assert(back == value and reader.remaining_len() == 0, "the integer reads back");
    const first = writer.octets[start];
    const least: u8 = @truncate(value);
    if (endian == .little) sapo.assert(first == least, "the least significant byte comes first");
}

pub fn proof_int_reads_back() void {
    int_reads_back(u16, .big);
    int_reads_back(u16, .little);
    int_reads_back(u32, .big);
    int_reads_back(u32, .little);
    int_reads_back(u64, .little);
}

/// What a write of the first `len` bytes of `source` must do to `storage`, whose bytes were `before`.
fn check_write(writer: Writer, start: usize, storage: []const u8, before: []const u8, source: []const u8, len: usize, spill: usize) void {
    sapo.assert(writer.position == start + len, "the count is right");
    const at = any_place(storage.len);
    if (at >= start and at < start + len) {
        sapo.assert(storage[at] == source[at - start], "the bytes are the source's");
    } else if (at < start or at >= writer.octets.len or at >= start + @max(len, spill)) {
        sapo.assert(storage[at] == before[at], "no other byte changes");
    }
}

/// `write_all`, `write_all_short` and `write_first` write all the bytes or none. `write_first` may write
/// past them, up to its one move and inside the space.
fn writes_all(comptime write: enum { all, all_short, first }) void {
    var storage = sapo.any([octets_len_max]u8);
    const before = storage;
    var source_storage: [octets_len_max]u8 = undefined;
    const source = sapo.any_slice(u8, &source_storage);
    var writer = any_writer(&storage);
    const start = writer.position;
    const len = if (write == .first) sapo.any(usize) else source.len;
    sapo.assume(len <= source.len);
    const result = switch (write) {
        .all => writer.write_all(source),
        .all_short => writer.write_all_short(source),
        .first => writer.write_first(source, len),
    };
    result catch {
        sapo.assert(len > writer.octets.len - start and writer.position == start, "a refusal is for a lack of space");
        const at = any_place(storage.len);
        sapo.assert(storage[at] == before[at], "a refused write writes nothing");
        return;
    };
    check_write(writer, start, &storage, &before, source, len, if (write == .first) constants.write_first_move_len else 0);
}

pub fn proof_write_all() void {
    writes_all(.all);
}

pub fn proof_write_all_short() void {
    writes_all(.all_short);
}

pub fn proof_write_first() void {
    writes_all(.first);
}

/// `write_partial` and `write_partial_short` write as many of the bytes as fit.
fn writes_what_fits(comptime short: bool) void {
    var storage = sapo.any([octets_len_max]u8);
    const before = storage;
    var source_storage: [octets_len_max]u8 = undefined;
    const source = sapo.any_slice(u8, &source_storage);
    var writer = any_writer(&storage);
    const start = writer.position;
    const len = if (short) writer.write_partial_short(source) else writer.write_partial(source);
    sapo.assert(len == @min(source.len, writer.octets.len - start), "it writes no more than fit");
    check_write(writer, start, &storage, &before, source, len, 0);
}

pub fn proof_write_partial() void {
    writes_what_fits(false);
}

pub fn proof_write_partial_short() void {
    writes_what_fits(true);
}

/// The bits that a reader has left: those in its buffer, and those of the bytes that it has not read.
fn left_len(reader: BitReader) usize {
    return reader.bits.count + reader.reader.remaining_len() * octet_bits;
}

fn left_bit(reader: BitReader, at: usize) u1 {
    var rest = reader.reader;
    return kept_then_octets(reader.bits, rest.take_partial(rest.remaining_len()), at);
}

/// Whether the bit at `at` agrees with the bytes that this call read. The last bits of the buffer came
/// from those bytes, and the bits below them came from an earlier call.
fn is_from_input(reader: BitReader, at: usize) bool {
    if (at >= reader.bits.count) return true;
    const from_end = reader.bits.count - at;
    const read = reader.reader.position * octet_bits;
    return from_end > read or left_bit(reader, at) == octet_bit(reader.reader.octets, read - from_end);
}

/// A reader in the middle of a call, and any place in the bits that it has left. The proof takes each
/// place, so the reader need agree with its input at this one alone.
fn any_bit_reader(storage: []u8, at: *usize) BitReader {
    const reader: BitReader = .{ .reader = any_reader(sapo.any_slice(u8, storage)), .bits = any_bits() };
    at.* = sapo.any(usize);
    sapo.assume(at.* >= left_len(reader) or is_from_input(reader, at.*));
    return reader;
}

/// Requires that `after` has the bits of `before` left, but for the first `used` ones.
fn check_left(before: BitReader, after: BitReader, used: usize, at: usize) void {
    sapo.assert(is_bits(after.bits), "no bit is set above the count");
    sapo.assert(left_len(after) + used == left_len(before), "no bit is lost, and none comes twice");
    if (at < used or at >= left_len(before)) return;
    sapo.assert(left_bit(after, at - used) == left_bit(before, at), "each bit that is left stays");
    sapo.assert(is_from_input(after, at - used), "the buffer still agrees with the input");
}

/// One read gives the next bits, and the reader then stands after them.
pub fn proof_read_bits() void {
    var storage: [bit_input_len_max]u8 = undefined;
    var at: usize = undefined;
    var reader = any_bit_reader(&storage, &at);
    const before = reader;
    const count = sapo.any(u7);
    sapo.assume(count <= constants.ensure_bits_max);
    const value = reader.read(count) orelse {
        sapo.assert(left_len(before) < count, "a read fails only where too few bits are left");
        return check_left(before, reader, 0, at);
    };
    check_left(before, reader, count, at);
    if (at < count) sapo.assert(@as(u1, @truncate(value >> @intCast(at))) == left_bit(before, at), "each bit is the next one");
    sapo.assert(value >> @intCast(count) == 0, "no other bit is set");
}

pub const proof_read_bits_options = buffer_loops_cadical;

/// `unread_whole_octets` gives back each whole byte of this call that no read used, and no other.
pub fn proof_unread_whole_octets() void {
    var storage: [bit_input_len_max]u8 = undefined;
    var at: usize = undefined;
    var reader = any_bit_reader(&storage, &at);
    const before = reader;
    reader.unread_whole_octets();
    sapo.assert(reader.consumed() == 0 or reader.bits.count < octet_bits, "no whole byte of this call is left");
    check_left(before, reader, 0, at);
}

/// `align_to_octet` drops the bits up to the next boundary of a byte (RFC 1951 §3.2.4).
pub fn proof_align_to_octet() void {
    var storage: [bit_input_len_max]u8 = undefined;
    var at: usize = undefined;
    var reader = any_bit_reader(&storage, &at);
    const before = reader;
    reader.align_to_octet();
    const dropped = before.bits.count - reader.bits.count;
    sapo.assert(reader.bits.count % octet_bits == 0 and dropped < octet_bits, "it drops less than a byte");
    check_left(before, reader, dropped, at);
}

/// `drain` moves whole bytes from the buffer to the output, and changes no bit of the stream.
pub fn proof_drain() void {
    var storage: [octets_len_max]u8 = undefined;
    const kept = any_bits();
    var writer: BitWriter = .{ .writer = any_writer(&storage), .bits = kept };
    const start = writer.writer.position;
    const drained = writer.drain();
    const written = writer.writer.written()[start..];
    sapo.assert(is_bits(writer.bits), "no bit is set above the count");
    sapo.assert(written.len * octet_bits + writer.bits.count == kept.count, "no bit is lost, and none comes twice");
    sapo.assert(drained == (writer.bits.count < octet_bits), "drain says whether a whole byte is left");
    sapo.assert(drained or writer.writer.space_len() == 0, "a byte is left only where the output is full");
    const at = any_place(kept.count);
    const bit = if (at < written.len * octet_bits) octet_bit(written, at) else kept_then_octets(writer.bits, &.{}, at - written.len * octet_bits);
    sapo.assert(bit == kept_then_octets(kept, &.{}, at), "each bit stays in its place");
}

pub const proof_drain_options = buffer_loops;

/// `store` does what `drain` does, where the output has space for the whole buffer.
pub fn proof_store_is_drain() void {
    var storage: [octets_len_max]u8 = undefined;
    var other_storage: [octets_len_max]u8 = undefined;
    const kept = any_bits();
    var writer: BitWriter = .{ .writer = any_writer(&storage), .bits = kept };
    if (!writer.has_store_space()) return;
    const start = writer.writer.position;
    var other: BitWriter = .{ .writer = .{ .octets = other_storage[0..writer.writer.octets.len], .position = start }, .bits = kept };
    writer.store();
    sapo.assert(other.drain(), "the output has space");
    sapo.assert(writer.writer.position == other.writer.position, "both write as many bytes");
    sapo.assert(writer.bits.count == other.bits.count and writer.bits.buffer == other.bits.buffer, "both keep the same bits");
    const at = any_place(writer.writer.position);
    if (at >= start) sapo.assert(storage[at] == other_storage[at], "both write the same bytes");
}

pub const proof_store_is_drain_options = buffer_loops;

/// `put` adds the bits after those in the buffer, once `make_space` says that they fit.
pub fn proof_put() void {
    var storage: [octets_len_max]u8 = undefined;
    const kept = any_bits();
    var writer: BitWriter = .{ .writer = any_writer(&storage), .bits = kept };
    const count = sapo.any(u7);
    const value = sapo.any(u64);
    sapo.assume(count <= constants.ensure_bits_max and value >> @intCast(count) == 0);
    if (!writer.make_space(count)) {
        sapo.assert(writer.writer.space_len() == 0, "the output is full");
        sapo.assert(writer.bits.count + @as(usize, count) > constants.bit_buffer_bits, "the bits do not fit");
        return;
    }
    const before = writer.bits;
    writer.put(value, count);
    sapo.assert(is_bits(writer.bits) and writer.bits.count == before.count + count, "the count is right");
    const at = any_place(writer.bits.count);
    const expected: u1 = if (at < before.count) kept_then_octets(before, &.{}, at) else @truncate(value >> @intCast(at - before.count));
    sapo.assert(kept_then_octets(writer.bits, &.{}, at) == expected, "the new bits follow the old ones");
}

pub const proof_put_options = buffer_loops;

/// `init` takes each stream but an empty one and one whose last byte is 0, and stands below the final
/// 1 bit (RFC 8878 §4.2.2).
pub fn proof_backward_init() void {
    var storage: [backward_len_max]u8 = undefined;
    const octets = sapo.any_slice(u8, &storage);
    const reader = backward.BackwardBitReader.init(octets) orelse {
        sapo.assert(octets.len == 0 or octets[octets.len - 1] == 0, "it refuses no other stream");
        return;
    };
    sapo.assert(octet_bit(octets, reader.position) == 1, "the final bit is a 1");
    const above = any_place(octets.len * octet_bits);
    if (above > reader.position) sapo.assert(octet_bit(octets, above) == 0, "each bit above it is a 0");
}

/// One read from any place gives the bits below it, the first one most significant. Bits before the
/// stream's first read as zeros, and mark the reader.
pub fn proof_backward_read() void {
    var storage: [backward_len_max]u8 = undefined;
    const octets = sapo.any_slice(u8, &storage);
    var reader: backward.BackwardBitReader = .{ .octets = octets, .position = sapo.any(usize), .overflowed = sapo.any(bool) };
    const start = reader.position;
    const was_overflowed = reader.overflowed;
    sapo.assume(start < octets.len * octet_bits);
    const count = sapo.any(u6);
    sapo.assume(count <= backward.read_bits_max);
    const value = reader.read(count);
    sapo.assert(reader.overflowed == (was_overflowed or count > start), "it marks a read past the first bit");
    sapo.assert(reader.remaining_bits() == start -| count, "it moves by the bits that it read");
    // The bit at `from_top` is the one that comes after `from_top` others.
    const from_top = sapo.any(u6);
    if (from_top >= count) return;
    const bit: u1 = @truncate(value >> @intCast(count - 1 - from_top));
    sapo.assert(bit == if (from_top < start) octet_bit(octets, start - 1 - from_top) else 0, "each bit is the stream's");
    const above = sapo.any(u6);
    if (above >= count) sapo.assert(value >> above == 0, "no other bit is set");
}

pub const proof_backward_read_options = buffer_loops_cadical;

/// Fills in any state of a window: any bytes, any place and any reach.
fn any_window(window: *Window(window_len)) void {
    window.* = .{ .octets = sapo.any([window_len]u8), .position = sapo.any(usize), .filled_len = sapo.any(usize) };
    sapo.assume(window.position < window_len and window.filled_len <= window_len);
}

/// After an append to any window, `back` gives the bytes appended, and the older ones before them.
pub fn proof_window_append() void {
    var window: Window(window_len) = undefined;
    any_window(&window);
    const before = window;
    var storage: [append_len_max]u8 = undefined;
    const added = sapo.any_slice(u8, &storage);
    window.append(added);
    sapo.assert(window.position == (before.position + added.len) % window_len, "the place moves as push would move it");
    sapo.assert(window.reach() == @min(before.reach() + added.len, window_len), "the reach counts each byte");
    const distance = sapo.any(usize);
    if (distance == 0 or distance > window.reach()) return;
    const expected = if (distance <= added.len) added[added.len - distance] else before.back(distance - added.len);
    sapo.assert(window.back(distance) == expected, "each byte reads back at its distance");
}

/// `push` does what `append` does with one byte.
pub fn proof_window_push() void {
    var window: Window(window_len) = undefined;
    any_window(&window);
    var other = window;
    const octet = sapo.any(u8);
    window.push(octet);
    other.append(&.{octet});
    sapo.assert(window.position == other.position and window.filled_len == other.filled_len, "both move as far");
    const at = any_place(window_len);
    sapo.assert(window.octets[at] == other.octets[at], "both write the same byte");
}

/// `copy_back` gives the bytes that `back` reads one by one, across the end of the ring too.
pub fn proof_window_copy_back() void {
    var window: Window(window_len) = undefined;
    any_window(&window);
    const distance = sapo.any(usize);
    sapo.assume(distance >= 1 and distance <= window.reach());
    var storage: [window_len]u8 = undefined;
    const into = sapo.any_slice(u8, &storage);
    sapo.assume(into.len <= distance);
    window.copy_back(distance, into);
    const at = any_place(into.len);
    sapo.assert(into[at] == window.back(distance - at), "each byte is the one that back reads");
}

/// A field that any call left in part takes the next bytes of the reader, and no byte after the field.
pub fn proof_field_fill() void {
    var field: Field(field_len) = .{ .octets = sapo.any([field_len]u8), .held_len = sapo.any(u8) };
    const len = sapo.any(usize);
    sapo.assume(len <= field_len and field.held_len <= len);
    const before = field;
    var storage: [octets_len_max]u8 = undefined;
    var reader = any_reader(sapo.any_slice(u8, &storage));
    const start = reader.position;
    const whole = field.fill(&reader, len);
    const taken = reader.position - start;
    sapo.assert(field.held().len == before.held_len + taken and whole == (field.held().len == len), "the count is right");
    sapo.assert(whole or reader.remaining_len() == 0, "a field waits only for bytes that are not there");
    const at = any_place(field.held().len);
    const expected = if (at < before.held_len) before.octets[at] else reader.octets[start + at - before.held_len];
    sapo.assert(field.held()[at] == expected, "the field holds the bytes in order");
}

/// `overlap` finds each byte that two slices of one buffer share, and only then says that they do.
pub fn proof_overlap() void {
    var storage: [octets_len_max]u8 = undefined;
    const one = sapo.any_slice(u8, &storage);
    const start = sapo.any(usize);
    const end = sapo.any(usize);
    sapo.assume(start <= end and end <= storage.len);
    const shares = start < @min(end, one.len);
    sapo.assert(status.overlap(one, storage[start..end]) == shares, "overlap says whether a byte is shared");
    sapo.assert(status.overlap(storage[start..end], one) == shares, "the order does not matter");
}

/// Invariant 8 follows from invariant 7: a call whose counts pass `violation` made progress, or it
/// ended, or the slice that it waits for was empty.
pub fn proof_a_call_makes_progress() void {
    const input_len = sapo.any(usize);
    const output_len = sapo.any(usize);
    const progress: status.Progress = .{ .consumed = sapo.any(usize), .written = sapo.any(usize), .status = sapo.any(status.Status) };
    if (status.violation(input_len, output_len, progress) != null) return;
    sapo.assert(progress.consumed <= input_len and progress.written <= output_len, "a call stays inside its slices");
    const waits_for = switch (progress.status) {
        .needs_input => input_len,
        .needs_space => output_len,
        .done => return,
    };
    sapo.assert(waits_for == 0 or progress.consumed > 0 or progress.written > 0, "the call made progress");
}
