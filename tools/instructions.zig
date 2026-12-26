//! `zig build instructions`: pepegrillo's `instructions` tool over `bench/log/log_count.zig`. It
//! holds each case to the instructions that one call takes, against `bench/instructions.zon`
//! (decision 91, **The proof**). It counts under cachegrind, which runs on Linux. Anywhere else it
//! says that it cannot count, and exits 2.
//!
//! The names are the cases that `bench/log/log_count.zig` takes, each the argument of its case.
const std = @import("std");
const pepegrillo = @import("pepegrillo");

/// 2%, the floor of pepegrillo's method: only the code moves a count, so a move past it is the
/// code's.
const threshold_per_mille = 20;

/// The end of the name of a claim's case with one claim off, as `-l1-off`.
const claim_off_end_len = "-l1-off".len;

/// The rounds of a short run of a case whose call costs 20 instructions or fewer. The two short
/// runs must agree within a tenth of the threshold's space, and the start of the program moves by a
/// few instructions from run to run. So such a case needs more rounds than 1000.
const few_instructions_rounds = 100_000;

/// The cases, in the order that the engine counts and writes them.
const cases = [_]pepegrillo.instructions.Case{
    .{ .name = "no-call", .arguments = &.{"no-call"}, .rounds = few_instructions_rounds },
    .{ .name = "off-comptime", .arguments = &.{"off-comptime"}, .rounds = few_instructions_rounds },
    .{ .name = "off-runtime", .arguments = &.{"off-runtime"}, .rounds = few_instructions_rounds },
    .{ .name = "capture-0", .arguments = &.{"capture-0"} },
    .{ .name = "capture-4", .arguments = &.{"capture-4"} },
    .{ .name = "capture-8", .arguments = &.{"capture-8"} },
    .{ .name = "format-0", .arguments = &.{"format-0"} },
    .{ .name = "format-4", .arguments = &.{"format-4"} },
    .{ .name = "format-8", .arguments = &.{"format-8"} },
    .{ .name = "format-8-l1-off", .arguments = &.{"format-8-l1-off"} },
    .{ .name = "format-8-l3-off", .arguments = &.{"format-8-l3-off"} },
    .{ .name = "format-long", .arguments = &.{"format-long"} },
    .{ .name = "format-long-l4-off", .arguments = &.{"format-long-l4-off"} },
    .{ .name = "json-8", .arguments = &.{"json-8"} },
    .{ .name = "json-8-l1-off", .arguments = &.{"json-8-l1-off"} },
    .{ .name = "json-long", .arguments = &.{"json-long"} },
    .{ .name = "json-long-l4-off", .arguments = &.{"json-long-l4-off"} },
    .{ .name = "text-8", .arguments = &.{"text-8"} },
    .{ .name = "text-8-l1-off", .arguments = &.{"text-8-l1-off"} },
    .{ .name = "text-blocks", .arguments = &.{"text-blocks"} },
    .{ .name = "text-blocks-l1-off", .arguments = &.{"text-blocks-l1-off"} },
};

pub fn main(init: std.process.Init) !void {
    return pepegrillo.instructions.main(init, .{
        .cases = &cases,
        .threshold_per_mille = threshold_per_mille,
    });
}

/// The baseline as the engine writes it.
const Baseline = struct {
    counter: []const u8,
    zig: []const u8,
    target: []const u8,
    cases: []const struct { name: []const u8, rounds: u64, instructions: u64 },
};

fn counted(baseline: *const Baseline, name: []const u8) !u64 {
    for (baseline.cases) |case| {
        if (std.mem.eql(u8, case.name, name)) return case.instructions;
    }
    return error.TestCaseMissing;
}

fn rounds_of(baseline: *const Baseline, name: []const u8) !u64 {
    for (baseline.cases) |case| {
        if (std.mem.eql(u8, case.name, name)) return case.rounds;
    }
    return error.TestCaseMissing;
}

test "a call whose level the build removes counts what the loop with no call counts" {
    const baseline: Baseline = @import("instructions_baseline");
    try std.testing.expectEqual(try counted(&baseline, "no-call"), try counted(&baseline, "off-comptime"));
}

test "the baseline names each case, in the order of the cases" {
    const baseline: Baseline = @import("instructions_baseline");
    try std.testing.expectEqual(cases.len, baseline.cases.len);
    for (cases, baseline.cases) |case, written| try std.testing.expectEqualStrings(case.name, written.name);
}

/// Whether `first` and `second` instructions over the same rounds differ by more than the
/// threshold, as the engine compares a count with its baseline.
fn apart(first: u64, second: u64) bool {
    const per_mille_whole = 1000;
    const low = @min(first, second);
    const high = @max(first, second);
    return @as(u128, high) * per_mille_whole > @as(u128, low) * (per_mille_whole + threshold_per_mille);
}

test "each claim's case with the claim off counts apart from its case with each claim on" {
    const baseline: Baseline = @import("instructions_baseline");
    var pairs: usize = 0;
    for (baseline.cases) |case| {
        if (!std.mem.endsWith(u8, case.name, "-off")) continue;
        const on_name = case.name[0 .. case.name.len - claim_off_end_len];
        const on = try counted(&baseline, on_name);
        try std.testing.expectEqual(case.rounds, try rounds_of(&baseline, on_name));
        std.testing.expect(apart(case.instructions, on)) catch |failure| {
            std.debug.print("{s} counts {d}, and {s} counts {d}\n", .{ case.name, case.instructions, on_name, on });
            return failure;
        };
        pairs += 1;
    }
    // L1 in each format and in the blocks of `.text`, L3 in logfmt, and L4 in logfmt and in JSON.
    const pairs_expected = 7;
    try std.testing.expectEqual(pairs_expected, pairs);
}

test "apart holds a difference past the threshold alone" {
    try std.testing.expect(!apart(1000, 1020));
    try std.testing.expect(apart(1000, 1021));
    try std.testing.expect(apart(1021, 1000));
}
