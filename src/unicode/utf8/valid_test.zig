//! Tests of valid.zig's `valid`, the check over a whole buffer (decision 38), of its levels
//! (valid_level.zig), and of block.zig's `cut_character_len`, beside the files: block.zig holds the
//! block check, its tables and their tests, and would pass 500 lines with these.

const std = @import("std");
const builtin = @import("builtin");
const testing = std.testing;
const fuzz_input = @import("fuzz_input");
const platform = @import("platform");
const constants = @import("constants.zig");
const Validator = @import("validator.zig").Validator;
const block_file = @import("block.zig");
const valid_file = @import("valid.zig");
const valid_level = @import("valid_level.zig");
const valid = valid_file.valid;
const cut_character_len = block_file.cut_character_len;

/// The edge octets of RFC 3629 §4's ranges, with one inside each, as block.zig lists them.
const edge_octets = "\x00\x41\x7f\x80\x9f\xa0\xbf\xc0\xc1\xc2\xdf\xe0\xe1\xec\xed\xee\xef\xf0\xf1\xf3\xf4\xf5\xf7\xf8\xff";
const sequence_len = 3;

/// `valid` an octet at a time, the reference: `Validator` over the whole buffer.
fn valid_scalar(octets: []const u8) bool {
    var machine: Validator = .{};
    for (octets) |octet| {
        if (!machine.accept(octet)) return false;
    }
    return machine.between_characters();
}

/// Buffers of letters with an edge sequence at each offset across two groups and a block, and at
/// the end: a sequence takes each group through the ASCII test or the lookups, and through the cut
/// the block before an ASCII group leaves.
const valid_buffer_groups = 2;
const valid_buffer_blocks = valid_buffer_groups * constants.group_blocks + 1;
const valid_buffer_len = valid_buffer_blocks * constants.vector_len + 1;

test "valid judges a buffer as the machine does, with a sequence at every offset" {
    var buffer: [valid_buffer_len]u8 = undefined;
    for (0..valid_buffer_len - sequence_len + 1) |offset| for (edge_octets) |first| for (edge_octets) |second| for (edge_octets) |third| {
        buffer = @splat('a');
        buffer[offset..][0..sequence_len].* = .{ first, second, third };
        for ([_]usize{ offset + sequence_len, valid_buffer_len }) |len| try testing.expectEqual(valid_scalar(buffer[0..len]), valid(buffer[0..len]));
    };
}

test "valid takes whole characters that blocks cut, and refuses a cut one at the end" {
    try testing.expect(valid(""));
    try testing.expect(valid(fuzz_input.repeat("a", 15) ++ "\xe2\x82\xac" ++ fuzz_input.repeat("b", 14)));
    try testing.expect(valid(fuzz_input.repeat("\xf0\x9f\x98\x80", 5)));
    try testing.expect(!valid(fuzz_input.repeat("a", 16) ++ "\xe2\x82"));
    try testing.expect(!valid(fuzz_input.repeat("a", 15) ++ "\xe2\x82"));
    try testing.expect(!valid("\x80"));
    try testing.expect(!valid(fuzz_input.repeat("a", 17) ++ "\xc0\xaf"));
}

test "valid takes a group of ASCII in one test, and finds the character the block before it cut" {
    const group = fuzz_input.repeat("a", constants.group_len);
    try testing.expect(valid(fuzz_input.repeat(group, 3)));
    try testing.expect(valid(fuzz_input.repeat(group, 2) ++ "b"));
    try testing.expect(valid(fuzz_input.repeat("a", constants.group_len - 3) ++ "\xe2\x82\xac" ++ group));
    try testing.expect(valid(fuzz_input.repeat("a", constants.group_len - 1) ++ "\xc3\xa9" ++ group));
    try testing.expect(!valid(fuzz_input.repeat("a", constants.group_len - 2) ++ "\xe2\x82" ++ group));
    try testing.expect(!valid(fuzz_input.repeat("a", constants.group_len - 1) ++ "\xf0" ++ group));
    try testing.expect(!valid(fuzz_input.repeat("a", constants.group_len - 1) ++ "\x80" ++ group));
    try testing.expect(!valid(group ++ "\x80"));
    try testing.expect(!valid(group ++ fuzz_input.repeat("a", constants.vector_len - 1) ++ "\xc3"));
    try testing.expect(!valid(fuzz_input.repeat(group, 2) ++ "\xed\xa0\x80" ++ group));
    // The one octet from 0x80 up in a group of NUL octets: the ORed group is exactly 0x80.
    try testing.expect(!valid(fuzz_input.repeat("\x00", constants.group_len - 1) ++ "\x80" ++ group));
    // A continuation octet after an ASCII group, whose block before ended with a whole character:
    // judged against the ASCII group's last block, not the character's.
    try testing.expect(!valid(fuzz_input.repeat("a", constants.group_len - 3) ++ "\xe2\x82\xac" ++ group ++ "\x80" ++ fuzz_input.repeat("a", constants.group_len - 1)));
}

/// The longest input the fuzzer gives the check: every boundary the widest copy crosses.
const fuzz_input_len_max = placed_buffer_len(constants.avx512_vector_len);

test "fuzz valid against the machine" {
    try testing.fuzz({}, fuzz_valid, .{ .corpus = fuzz_input.slices(&.{ "", fuzz_input.repeat("a", constants.group_len), "\xe2\x82\xac", fuzz_input.repeat("a", constants.group_len - 2) ++ "\xe2\x82" ++ fuzz_input.repeat("b", constants.group_len), fuzz_input.repeat("\x00", constants.group_len - 1) ++ "\x80" }) });
}

fn fuzz_valid(_: void, smith: *testing.Smith) anyerror!void {
    var input: [fuzz_input_len_max]u8 = undefined;
    const octets = input[0..smith.slice(&input)];
    const expected = valid_scalar(octets);
    try testing.expectEqual(expected, valid(octets));
    try testing.expectEqual(expected, valid_file.valid_by(constants.avx2_vector_len, .compares, octets));
    try testing.expectEqual(expected, valid_file.valid_by(constants.avx512_vector_len, .compares, octets));
    for (levels_run()) |level| try testing.expectEqual(expected, valid_level.valid_at(level, octets));
}

// The wider copies (decision 39): a sequence on every lane of a buffer that crosses every boundary a
// width has, by the compares on every target, by the lookup where LLVM builds it for this CPU, and
// through the variant object's copies at every level this CPU runs.

/// Characters and faults a wider check must meet on every lane: whole characters of each length at
/// the edges of their ranges, and each fault RFC 3629 §4 names, cut ones included.
const placed_sequences = [_][]const u8{
    "\xc2\x80",         "\xdf\xbf",         "\xe0\xa0\x80",     "\xed\x9f\xbf",         "\xee\x80\x80",
    "\xef\xbf\xbf",     "\xf0\x90\x80\x80", "\xf4\x8f\xbf\xbf", "\xc3\xa9\xe2\x82\xac", "\x80",
    "\xbf",             "\xc0\xaf",         "\xc1\xbf",         "\xe0\x9f\xbf",         "\xed\xa0\x80",
    "\xf0\x8f\xbf\xbf", "\xf4\x90\x80\x80", "\xf5\x80\x80\x80", "\xff",                 "\xc3",
    "\xe2\x82",         "\xf0\x9f\x98",     "\xc3\xa9\xa9",     "\xe2\x82\xac\x80",     "\xc3\xc3",
};

/// The groups a placed buffer holds at its width.
const placed_groups = 2;

/// Groups at `width`, a block of it, and 20 octets more: every boundary the check crosses at that
/// width, from a group to a group, to a block, and to the last block, which overlaps the block
/// before it.
fn placed_buffer_len(comptime width: usize) usize {
    return placed_groups * constants.group_blocks * width + width + constants.vector_len + constants.utf8_len_max;
}

/// Requires `judge.valid` to judge each of `placed_sequences` at every offset of a buffer of
/// letters as the machine does, the buffer whole and cut after the sequence.
fn expect_placed(comptime width: usize, judge: anytype) !void {
    var buffer: [placed_buffer_len(width)]u8 = undefined;
    for (placed_sequences) |sequence| for (0..buffer.len - sequence.len + 1) |offset| {
        buffer = @splat('a');
        @memcpy(buffer[offset..][0..sequence.len], sequence);
        for ([_]usize{ offset + sequence.len, buffer.len }) |len| try testing.expectEqual(valid_scalar(buffer[0..len]), judge.valid(buffer[0..len]));
    };
}

fn By(comptime width: usize, comptime form: block_file.Form) type {
    return struct {
        fn valid(_: @This(), octets: []const u8) bool {
            return valid_file.valid_by(width, form, octets);
        }
    };
}

const AtLevel = struct {
    level: valid_level.Level,

    fn valid(self: AtLevel, octets: []const u8) bool {
        return valid_level.valid_at(self.level, octets);
    }
};

/// Every level of the check this CPU runs, the widest its features name and those below it.
fn levels_run() []const valid_level.Level {
    const levels = comptime std.enums.values(valid_level.Level);
    return levels[0 .. @backingInt(valid_level.Level.of(platform.CpuFeatures.detect())) + 1];
}

test "valid_by judges a sequence on every lane at 32 and 64 lanes as the machine does, by the compares" {
    try expect_placed(constants.avx2_vector_len, By(constants.avx2_vector_len, .compares){});
    try expect_placed(constants.avx512_vector_len, By(constants.avx512_vector_len, .compares){});
}

test "valid_by's lookup at 32 and 64 lanes judges as the machine does, where LLVM builds it for this CPU" {
    // Zig's own x86-64 backend cannot place the wider lookup's operands (`block.Form`).
    if (comptime builtin.target.cpu.arch == .x86_64 and builtin.zig_backend == .stage2_llvm) {
        const features = builtin.target.cpu.features;
        if (comptime std.Target.x86.featureSetHas(features, .avx2)) try expect_placed(constants.avx2_vector_len, By(constants.avx2_vector_len, .lookup){});
        if (comptime std.Target.x86.featureSetHas(features, .avx512bw)) try expect_placed(constants.avx512_vector_len, By(constants.avx512_vector_len, .lookup){});
    } else return error.SkipZigTest;
}

/// Requires `judge.valid` to judge each of `placed_sequences` as the machine does in a buffer that
/// starts at every offset from a 64-octet line, the sequence around the first octet a wider copy's
/// aligned loads start on and around the end of the unaligned block before it.
fn expect_placed_at_offsets(comptime width: usize, judge: anytype) !void {
    const buffer_len = comptime constants.aligned_len_min + placed_buffer_len(width);
    var storage: [constants.avx512_vector_len + buffer_len]u8 align(constants.avx512_vector_len) = undefined;
    for (0..constants.avx512_vector_len) |line_offset| {
        const buffer = storage[line_offset..][0..buffer_len];
        const head_len = (width - line_offset % width) % width;
        for ([_]usize{ head_len, width }) |edge| try expect_around(judge, buffer, edge);
    }
}

/// Requires `judge.valid` to judge each of `placed_sequences` at every place around `edge` in
/// `buffer`, a buffer of letters, as the machine does.
fn expect_around(judge: anytype, buffer: []u8, edge: usize) !void {
    for (placed_sequences) |sequence| for (0..aligned_edge_before + aligned_edge_after) |step| {
        if (edge + step < aligned_edge_before) continue;
        const offset = edge + step - aligned_edge_before;
        if (offset + sequence.len > buffer.len) continue;
        @memset(buffer, 'a');
        @memcpy(buffer[offset..][0..sequence.len], sequence);
        try testing.expectEqual(valid_scalar(buffer), judge.valid(buffer));
    };
}

/// The places a sequence takes around an edge: from this many octets before it to as many after.
const aligned_edge_before = 5;
const aligned_edge_after = 5;

test "valid_by at 32 and 64 lanes judges as the machine does wherever the buffer starts on a line" {
    try expect_placed_at_offsets(constants.avx2_vector_len, By(constants.avx2_vector_len, .compares){});
    try expect_placed_at_offsets(constants.avx512_vector_len, By(constants.avx512_vector_len, .compares){});
    for (levels_run()) |level| try expect_placed_at_offsets(constants.avx512_vector_len, AtLevel{ .level = level });
}

test "valid_at judges a sequence on every lane as the machine does at every level this CPU runs" {
    for (levels_run()) |level| try expect_placed(constants.avx512_vector_len, AtLevel{ .level = level });
}

/// `valid` as a judge, beside `By` and `AtLevel`.
const Sixteen = struct {
    fn valid(_: Sixteen, octets: []const u8) bool {
        return valid_file.valid(octets);
    }
};

/// Requires `judge.valid` to judge two of `placed_sequences` as the machine does: the first at the
/// end of a group at `width`, the second on the first lanes after a group of ASCII, in a group or in
/// a block. A group of ASCII leaves the block before it in place, so the check judges the second
/// sequence after the first one's block (valid.zig's `groups_errors`).
fn expect_after_ascii_group(comptime width: usize, judge: anytype) !void {
    const group_len = constants.group_blocks * width;
    const after_start = after_group * group_len;
    var buffer: [after_groups * group_len]u8 = undefined;
    for (placed_sequences) |before| for (placed_sequences) |after| for (0..constants.utf8_len_max) |offset| {
        buffer = @splat('a');
        @memcpy(buffer[group_len - before.len ..][0..before.len], before);
        @memcpy(buffer[after_start + offset ..][0..after.len], after);
        for ([_]usize{ after_start + width, buffer.len }) |len| try testing.expectEqual(valid_scalar(buffer[0..len]), judge.valid(buffer[0..len]));
    };
}

/// The groups of a buffer of `expect_after_ascii_group`: one that ends with a sequence, one of
/// ASCII, and one that starts with a sequence, which is group `after_group` from the first.
const after_groups = 3;
const after_group = after_groups - 1;

test "valid judges a sequence after a group of ASCII as the machine does, whatever the group before held" {
    try expect_after_ascii_group(constants.vector_len, Sixteen{});
    try expect_after_ascii_group(constants.avx2_vector_len, By(constants.avx2_vector_len, .compares){});
    try expect_after_ascii_group(constants.avx512_vector_len, By(constants.avx512_vector_len, .compares){});
    for (levels_run()) |level| try expect_after_ascii_group(constants.avx512_vector_len, AtLevel{ .level = level });
}

test "cut_character_len takes a cut character's first octets and nothing of a whole one" {
    try testing.expectEqual(0, cut_character_len("abc"));
    try testing.expectEqual(0, cut_character_len("caf\xc3\xa9"));
    try testing.expectEqual(1, cut_character_len("caf\xc3"));
    try testing.expectEqual(2, cut_character_len("a\xe2\x82"));
    try testing.expectEqual(1, cut_character_len("a\xe2"));
    try testing.expectEqual(3, cut_character_len("\xf0\x9f\x98"));
    try testing.expectEqual(0, cut_character_len("\xf0\x9f\x98\x80"));
    try testing.expectEqual(0, cut_character_len("\x80\x80\x80\x80"));
}
