//! The UTF-8 check over a whole buffer (RFC 3629 §4), beside block.zig: `valid` at 16 lanes, the
//! module's `is_valid` on a target with no wider copy (decision 38), and `valid_by` at any width,
//! which the x86-64 variant object runs at 32 and 64 lanes (decision 39). Each judges a block with
//! block.zig's `error_octets`, and ends with one block over the buffer's last octets (decision 39
//! as amended on 2026-12-21).

const std = @import("std");
const builtin = @import("builtin");
const assert = std.debug.assert;
const constants = @import("constants.zig");
const Validator = @import("validator.zig").Validator;
const block_file = @import("block.zig");
const Form = block_file.Form;
const error_octets = block_file.error_octets;

fn Block(comptime width: usize) type {
    return @Vector(width, u8);
}

fn splat(comptime width: usize, octet: u8) Block(width) {
    return @splat(octet);
}

/// The form `valid` takes at 16 lanes on this target.
const form_16: Form = if (block_file.has_lookup) .lookup else .compares;

/// Whether `octets` is UTF-8 whole (RFC 3629 §4): the check json's walk gives a string's octets,
/// run alone over a buffer (decision 38), at 16 lanes. The module's `is_valid` where the caller's
/// features name no wider level.
pub fn valid(octets: []const u8) bool {
    return valid_by(constants.vector_len, form_16, octets);
}

/// `valid` at `width` lanes a block, by `form`: groups of `group_blocks` blocks, then blocks of
/// `width`, then one block over the last `width` octets. A buffer shorter than `width` goes at 16
/// lanes, and one shorter than 16 octets through `Validator`. The x86-64 variant object runs it at
/// 32 and 64 lanes by the lookup (decision 39).
pub fn valid_by(comptime width: usize, comptime form: Form, octets: []const u8) bool {
    if (octets.len >= width) return blocks_and_last_valid(width, form, octets);
    if (octets.len >= constants.vector_len) return blocks_and_last_valid(constants.vector_len, form_16, octets);
    return machine_valid(octets);
}

/// `valid_by` over a buffer of `width` octets or more. The last block may overlap the blocks
/// before it, so the count of a buffer does not depend on where the blocks end (decision 39 as
/// amended on 2026-12-21).
fn blocks_and_last_valid(comptime width: usize, comptime form: Form, octets: []const u8) bool {
    assert(octets.len >= width);
    const start = if (width == constants.vector_len) 0 else aligned_start(width, octets);
    // The octets before `start` go through one block from the buffer's first octet, unaligned.
    if (start > 0 and @reduce(.Max, error_octets(width, form, @splat(0), loaded_by(width, form, octets[0..width].*))) != 0) return false;
    if (!blocks_valid(width, form, octets, start)) return false;
    return last_block_valid(width, form, octets);
}

/// Where a wider copy's loads start: the buffer's first octet on a line of `width` octets, where it
/// holds a block before that octet and one after it; else its first octet. A block that crosses a
/// 64-octet line cost the 64-lane copy two thirds of its speed on an Intel Xeon Platinum 8370C
/// (decision 39). The verdict does not depend on where the loads start.
fn aligned_start(comptime width: usize, octets: []const u8) usize {
    comptime std.debug.assert(constants.aligned_len_min >= 2 * width);
    if (octets.len < constants.aligned_len_min) return 0;
    return (width - @intFromPtr(octets.ptr) % width) % width;
}

/// The block before `start`, as far as the check reads it: the octets before `start` on its last
/// lanes, and zeros for the octets before the buffer. The check reads its last three lanes alone
/// (`shifted_in`, `incomplete_octets`), so a start inside the first block places those three in
/// one shuffle.
fn block_before(comptime width: usize, octets: []const u8, start: usize) Block(width) {
    if (start >= width) return octets[start - width ..][0..width].*;
    var before: [constants.utf8_len_max]u8 = @splat(0);
    inline for (1..constants.utf8_len_max) |back| before[constants.utf8_len_max - back] = if (start >= back) octets[start - back] else 0;
    return @shuffle(u8, splat(width, 0), @as(@Vector(constants.utf8_len_max, u8), before), last_lanes(width));
}

/// The `@shuffle` mask that keeps a block of zeros and puts the last three lanes of a vector of
/// `utf8_len_max` lanes on the block's last three.
fn last_lanes(comptime width: usize) @Vector(width, i32) {
    var mask: [width]i32 = @splat(0);
    for (1..constants.utf8_len_max) |back| mask[width - back] = ~@as(i32, @intCast(constants.utf8_len_max - back));
    return mask;
}

/// Judges `octets` from `start`, groups of blocks and then a block at a time, with the octets
/// before `start` as the block before the first. Returns false where a block breaks RFC 3629 §4.
/// The octets after the last block wait for `last_block_valid`.
fn blocks_valid(comptime width: usize, comptime form: Form, octets: []const u8, start: usize) bool {
    const group_len = constants.group_blocks * width;
    const groups_end = start + (octets.len - start) / group_len * group_len;
    var previous = block_before(width, octets, start);
    // The verdicts are ORed and read once: a group's verdict read as a scalar would cost the ASCII
    // path a second transfer out of the vector unit, and the verdict is the same at the end.
    var errors: Block(width) = @splat(0);
    var index = groups_errors(width, form, octets[0..groups_end], start, &previous, &errors);
    for (0..(octets.len - index) / width) |_| {
        const block = loaded_by(width, form, octets[index..][0..width].*);
        errors |= error_octets(width, form, previous, block);
        previous = block;
        index += width;
    }
    assert(octets.len - index < width);
    return @reduce(.Max, errors) == 0;
}

/// Whether the last `width` octets of `octets` break no rule and end between characters. They go
/// as one block, with the octets before them as the block before, so the block may overlap the
/// blocks before it. The check of an octet reads at most the three octets before it, so an octet
/// that two blocks judge gets the same verdict from each.
fn last_block_valid(comptime width: usize, comptime form: Form, octets: []const u8) bool {
    assert(octets.len >= width);
    const last = octets.len - width;
    const block = loaded_by(width, form, octets[last..][0..width].*);
    const errors = error_octets(width, form, block_before(width, octets, last), block) | incomplete_octets(width, block);
    return @reduce(.Max, errors) == 0;
}

/// Whether `octets`, shorter than a block of 16, is UTF-8 whole: `Validator` an octet at a time.
fn machine_valid(octets: []const u8) bool {
    assert(octets.len < constants.vector_len);
    var machine: Validator = .{};
    for (octets) |octet| {
        if (!machine.accept(octet)) return false;
    }
    return machine.between_characters();
}

/// ORs into `errors` the verdict on the groups of `octets` from `start` to its end, a whole number
/// of groups, nonzero on a lane the check flags, and returns that end. A group of other text costs
/// one test and `or_group_errors`. A group of ASCII starts a run, which `ascii_groups_rest` takes at
/// one test a group.
///
/// A run of ASCII breaks nothing but a character `previous` cuts, which `incomplete_octets` flags
/// once for the run, and leaves `previous` as it is. Where no block so far was flagged, `previous`
/// then ends between characters, as a block of ASCII does. The check reads its last three lanes
/// alone, so it judges the next block alike after either; elsewhere the buffer is refused whatever
/// comes next. A run's groups change no vector: an OR or a copy a group cost each group of ASCII a
/// third more cycles on llvm-mca's Neoverse N2 model (https://github.com/c4milo/stdx/issues/25).
fn groups_errors(comptime width: usize, comptime form: Form, octets: []const u8, start: usize, previous: *Block(width), errors: *Block(width)) usize {
    const group_len = constants.group_blocks * width;
    assert((octets.len - start) % group_len == 0);
    var rest = octets[start..];
    for (0..rest.len / group_len) |_| {
        if (rest.len == 0) break;
        var group = rest[0..group_len];
        if (!has_non_ascii(width, group_or(width, form, group))) {
            errors.* |= incomplete_octets(width, previous.*);
            rest = ascii_groups_rest(width, form, rest[group_len..]);
            if (rest.len == 0) break;
            group = rest[0..group_len];
        }
        or_group_errors(width, form, errors, previous, group);
        rest = rest[group_len..];
    }
    assert(rest.len == 0);
    return octets.len;
}

/// The groups of `octets`, a whole number of groups, from the first that holds an octet from 0x80
/// up: one test a group, on the OR of its blocks.
fn ascii_groups_rest(comptime width: usize, comptime form: Form, octets: []const u8) []const u8 {
    const group_len = constants.group_blocks * width;
    // The groups left, as a slice: an index that grows a group a pass adds ReleaseSafe's check of
    // the sum, a fourth branch a group.
    var rest = octets;
    for (0..octets.len / group_len) |_| {
        if (has_non_ascii(width, group_or(width, form, rest[0..group_len]))) break;
        rest = rest[group_len..];
    }
    return rest;
}

/// The OR of a group's blocks.
inline fn group_or(comptime width: usize, comptime form: Form, group: *const [constants.group_blocks * width]u8) Block(width) {
    var all: Block(width) = @splat(0);
    inline for (0..constants.group_blocks) |block_index| all |= loaded_by(width, form, group[block_index * width ..][0..width].*);
    return all;
}

/// ORs into `errors` the verdict on a group, `error_octets` a block at a time, and moves `previous`
/// to its last block.
fn or_group_errors(comptime width: usize, comptime form: Form, errors: *Block(width), previous: *Block(width), group: *const [constants.group_blocks * width]u8) void {
    inline for (0..constants.group_blocks) |block_index| {
        const block = loaded_by(width, form, group[block_index * width ..][0..width].*);
        errors.* |= error_octets(width, form, previous.*, block);
        previous.* = block;
    }
}

/// `block` as one register, as block.zig's `loaded` gives it at 16 lanes, and at a wider width
/// too where the check judges by the lookup, which the variant object alone runs there (`Form`): a
/// wider block the module's own code judges by the compares passes as it is.
inline fn loaded_by(comptime width: usize, comptime form: Form, block: Block(width)) Block(width) {
    if (width == constants.vector_len or form != .lookup) return block_file.loaded(width, block);
    return switch (builtin.target.cpu.arch) {
        .x86_64 => if (width == constants.avx512_vector_len) asm (""
            : [ret] "=v" (-> Block(width)),
            : [block] "0" (block),
        ) else asm (""
            : [ret] "=x" (-> Block(width)),
            : [block] "0" (block),
        ),
        else => block,
    };
}

/// Whether `block` holds an octet from 0x80 up: on x86-64 from the sign bits, which one instruction
/// gathers into a mask; elsewhere from the largest octet, which one instruction gives, and which ran
/// 4% faster than a compare on an M-series host.
inline fn has_non_ascii(comptime width: usize, block: Block(width)) bool {
    if (comptime builtin.target.cpu.arch == .x86_64) return @reduce(.Or, @as(@Vector(width, i8), @bitCast(block)) < @as(@Vector(width, i8), @splat(0)));
    return @reduce(.Max, block) >= constants.non_ascii_min;
}

/// Nonzero on the lanes of `block` that start a character the block cuts: a first octet on the last
/// lane, one that asks for two continuation octets on the lane before, and one that asks for three
/// on the lane before that (RFC 3629 §3). `cut_character_len` as lanes, for a block whose every
/// other octet is judged.
fn incomplete_octets(comptime width: usize, block: Block(width)) Block(width) {
    return @select(u8, block > comptime incomplete_max(width), splat(width, std.math.maxInt(u8)), splat(width, 0));
}

/// The largest octet each lane of a block holds without starting a character the block cuts: on
/// the last lane, one below the least first octet that reaches one octet past itself, and so on
/// back; and every octet on the lanes before those.
fn incomplete_max(comptime width: usize) Block(width) {
    var lanes: [width]u8 = @splat(std.math.maxInt(u8));
    for (1..constants.utf8_len_max) |back| lanes[width - back] = constants.reaching_lead_min[back] - 1;
    return lanes;
}

// Tests. valid_test.zig tests the check through `valid`; this one tests `groups_errors` alone, at
// a start whose block before cuts a character, which `valid` never gives it before a group of
// ASCII: a wider copy's unaligned first block judges that character first.

const fuzz_input = @import("fuzz_input");

test "groups_errors flags a character the block before cuts, where a group of ASCII follows" {
    var previous: Block(constants.vector_len) = @splat('a');
    previous[constants.vector_len - 1] = 0xc3;
    var errors: Block(constants.vector_len) = @splat(0);
    const group = fuzz_input.repeat("a", constants.group_len);
    try std.testing.expectEqual(group.len, groups_errors(constants.vector_len, form_16, group, 0, &previous, &errors));
    try std.testing.expect(@reduce(.Max, errors) != 0);
    // A group of other text that goes on with the character breaks nothing.
    previous = @splat('a');
    previous[constants.vector_len - 1] = 0xc3;
    errors = @splat(0);
    const going_on = "\xa9" ++ fuzz_input.repeat("a", constants.group_len - 1);
    try std.testing.expectEqual(going_on.len, groups_errors(constants.vector_len, form_16, going_on, 0, &previous, &errors));
    try std.testing.expectEqual(0, @reduce(.Max, errors));
}
