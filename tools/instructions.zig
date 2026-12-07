//! `zig build instructions`: pepegrillo's `instructions` tool over `bench/log/log_count.zig`. It
//! holds each case to the instructions that one call takes, against `bench/instructions.zon`
//! (decision 91, **The proof**). It counts under cachegrind, which runs on Linux. Anywhere else it
//! says that it cannot count, and exits 2.
//!
//! The names are the cases that `bench/log/log_count.zig` takes, each the argument of its case.
const std = @import("std");
const pepegrillo = @import("pepegrillo");

/// The rounds of a short run of a case whose call costs 20 instructions or fewer. The two short
/// runs must agree within a tenth of the threshold's room, and the start of the program moves by a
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
};

pub fn main(init: std.process.Init) !void {
    return pepegrillo.instructions.main(init, .{
        .cases = &cases,
        // 2%, the floor of pepegrillo's method: only the code moves a count, so a move past it is
        // the code's.
        .threshold_per_mille = 20,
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

test "a call whose level the build removes counts what the loop with no call counts" {
    const baseline: Baseline = @import("instructions_baseline");
    try std.testing.expectEqual(try counted(&baseline, "no-call"), try counted(&baseline, "off-comptime"));
}

test "the baseline names each case, in the order of the cases" {
    const baseline: Baseline = @import("instructions_baseline");
    try std.testing.expectEqual(cases.len, baseline.cases.len);
    for (cases, baseline.cases) |case, written| try std.testing.expectEqualStrings(case.name, written.name);
}
