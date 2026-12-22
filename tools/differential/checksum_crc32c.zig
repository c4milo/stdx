//! differential-checksum's CRC-32C part (design §8 step 62, decision 96). RFC 9260 Appendix A's
//! generate_crc32c starts from no bytes and takes no running value, so std's
//! `std.hash.crc.@"CRC-32/ISCSI"` stands in for it from any other start. For every corpus file, and
//! every CRC-32C path of stdx's that this CPU runs:
//! - at every length from 0 to `Limits.len_max`, at an offset the file's seed draws, the path's
//!   `crc32c` from 0 against RFC 9260's code, and from a start the seed draws against std's;
//! - the whole file, the same way;
//! - the path's state `Crc32c` fed the whole file in the pieces a seeded split draws, against RFC
//!   9260's code over the whole file.

const std = @import("std");
const builtin = @import("builtin");
const oracle = @import("oracle");
const codec = @import("codec");
const checksum = @import("hash");
const checksum_xxh64 = @import("checksum_xxh64.zig");

pub const Limits = checksum_xxh64.Limits;
pub const Counts = checksum_xxh64.Counts;

/// CRC-32C of bytes from a start, as the check calls it: stdx's `crc32c` by a path, or a wrong one
/// in a test.
pub const Update = *const fn (u32, []const u8) u32;

/// One CRC-32C path of stdx's: its name, its one call, and the path its state takes.
pub const Candidate = struct {
    name: []const u8,
    update: Update,
    path: checksum.Crc32cPath,
};

/// The candidate of `path`.
pub fn candidate(comptime path: checksum.Crc32cPath) Candidate {
    const Call = struct {
        fn update(crc: u32, bytes: []const u8) u32 {
            return checksum.crc32c(path, crc, bytes);
        }
    };
    return .{ .name = "stdx " ++ @tagName(path), .update = Call.update, .path = path };
}

/// std's CRC-32C in its generic form, Zig 0.16's `std.hash.crc.Crc32Iscsi` on every target. Zig
/// 0.17's `@"CRC-32/ISCSI"` on x86-64 with SSE4.2 is std's CRC32 path instead, whose state holds the
/// CRC itself (decision 99).
const StdCrc32c = std.hash.crc.Generic(u32, .{
    .polynomial = checksum.constants.crc32c_polynomial,
    .initial = checksum.constants.crc32c_conditioning,
    .reflect_input = true,
    .reflect_output = true,
    .xor_output = checksum.constants.crc32c_conditioning,
});

/// std's CRC-32C of `bytes` from `start`. std's state holds the register, the one's complement of
/// the CRC (RFC 7143 §13.1).
fn std_crc32c(start: u32, bytes: []const u8) u32 {
    var state: StdCrc32c = .{ .crc = start ^ checksum.constants.crc32c_conditioning };
    state.update(bytes);
    return state.final();
}

/// Every comparison of one file by one candidate.
pub fn check_file(by: Candidate, name: []const u8, input: []const u8, limits: Limits, seed: u64) Counts {
    var counts: Counts = .{};
    var generator = codec.testing.split.Generator.init(seed);
    for (0..@min(input.len, limits.len_max) + 1) |len| {
        const offset: usize = @intCast(generator.below(input.len - len + 1));
        const case: Case = .{ .file = name, .offset = offset, .len = len, .start = 0 };
        compare(by, &counts, case, input[offset..][0..len]);
        var drawn = case;
        drawn.start = @truncate(generator.next());
        compare(by, &counts, drawn, input[offset..][0..len]);
    }
    compare(by, &counts, .{ .file = name, .offset = 0, .len = input.len, .start = 0 }, input);
    compare(by, &counts, .{ .file = name, .offset = 0, .len = input.len, .start = @truncate(generator.next()) }, input);
    compare_split(by, &counts, name, input, limits, seed);
    return counts;
}

/// Where a compared piece lies, and the start of its CRC.
const Case = struct {
    file: []const u8,
    offset: usize,
    len: usize,
    start: u32,
};

/// The candidate's CRC-32C over `bytes` against RFC 9260's code from 0, or std's from another start.
fn compare(by: Candidate, counts: *Counts, case: Case, bytes: []const u8) void {
    counts.compared += 1;
    const wanted = if (case.start == 0) oracle.rfc9260_crc32c(bytes) else std_crc32c(case.start, bytes);
    const got = by.update(case.start, bytes);
    if (wanted == got) return;
    counts.failures += 1;
    // The tests break the CRC on purpose, and count its failures rather than print them.
    if (builtin.is_test) return;
    std.debug.print("differential-checksum FAILED: {s}: CRC-32C by {s}, offset {d} length {d} from 0x{x:0>8}: " ++
        "0x{x:0>8}, {s} gives 0x{x:0>8}\n", .{
        case.file, by.name, case.offset, case.len, case.start, got, if (case.start == 0) "the RFC's code" else "std", wanted,
    });
}

/// The candidate's state fed `input` in seeded pieces, against RFC 9260's code over the whole input.
fn compare_split(by: Candidate, counts: *Counts, name: []const u8, input: []const u8, limits: Limits, seed: u64) void {
    var schedule = codec.testing.split.Schedule.init(seed);
    var state = checksum.Crc32c.init(by.path);
    var position: usize = 0;
    for (0..limits.split_calls_max) |_| {
        if (position == input.len) break;
        const piece_len = schedule.piece_len(input.len - position);
        state.update(input[position..][0..piece_len]);
        position += piece_len;
    }
    counts.compared += 1;
    const wanted = oracle.rfc9260_crc32c(input);
    if (position == input.len and state.final() == wanted) return;
    counts.failures += 1;
    if (builtin.is_test) return;
    std.debug.print("differential-checksum FAILED: {s}: CRC-32C by {s}'s state under a split: 0x{x:0>8}, the RFC's " ++
        "code gives 0x{x:0>8}\n", .{ name, by.name, state.final(), wanted });
}

// Tests. They check the check: that it compares what it says, and that a wrong CRC-32C fails it.

const testing = std.testing;

const test_limits: Limits = .{ .len_max = 300, .split_calls_max = 1 << 16 };

fn sample(bytes: []u8) void {
    for (bytes, 0..) |*byte, index| byte.* = @truncate(index *% 2654435761 >> 13);
}

test "stdx, RFC 9260's code and std agree over a sample, and every length is compared" {
    var input: [test_limits.len_max + 100]u8 = undefined;
    sample(&input);
    const counts = check_file(candidate(.table), "sample", &input, test_limits, 1);
    try testing.expectEqual(0, counts.failures);
    // Every length from two starts, then the whole input from two starts, then the split.
    try testing.expectEqual(2 * (test_limits.len_max + 1) + 3, counts.compared);
}

fn wrong_update(crc: u32, bytes: []const u8) u32 {
    const right = checksum.crc32c(.table, crc, bytes);
    return if (bytes.len == test_limits.len_max / 2) right ^ 1 else right;
}

fn wrong_start(crc: u32, bytes: []const u8) u32 {
    _ = crc;
    return checksum.crc32c(.table, 0, bytes);
}

test "a CRC-32C wrong at one length fails the check, and one that drops its start fails std's" {
    var input: [test_limits.len_max + 100]u8 = undefined;
    sample(&input);
    // Wrong at one length: RFC 9260's code and std both see it.
    const wrong: Candidate = .{ .name = "wrong", .update = wrong_update, .path = .table };
    try testing.expectEqual(2, check_file(wrong, "sample", &input, test_limits, 1).failures);
    // A CRC that drops its start agrees with the RFC's code from 0, and fails at each drawn start:
    // one for each length and one for the whole input.
    const dropped: Candidate = .{ .name = "wrong start", .update = wrong_start, .path = .table };
    try testing.expectEqual(test_limits.len_max + 2, check_file(dropped, "sample", &input, test_limits, 1).failures);
}
