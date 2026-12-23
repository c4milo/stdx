//! `zig build instructions` for the `template` module: pepegrillo's `instructions` tool over
//! `bench/template/template_count.zig`. It holds each page to the instructions that one write takes,
//! against `bench/instructions_template.zon` (decision 102). `tools/instructions.zig` does the same for
//! the `log` module.
const std = @import("std");
const pepegrillo = @import("pepegrillo");

/// 2%, the floor of pepegrillo's method: only the code moves a count, so a move past it is the code's.
const threshold_per_mille = 20;

/// The rounds of a short run of a page that takes tens of thousands of instructions or more.
const long_page_rounds = 20;

/// The cases, in the order that the engine counts and writes them: the pages of bench-template.
const cases = [_]pepegrillo.instructions.Case{
    .{ .name = "table", .arguments = &.{"table"}, .rounds = long_page_rounds },
    .{ .name = "text", .arguments = &.{"text"}, .rounds = long_page_rounds },
    .{ .name = "order", .arguments = &.{"order"} },
};

pub fn main(init: std.process.Init) !void {
    return pepegrillo.instructions.main(init, .{
        .cases = &cases,
        .threshold_per_mille = threshold_per_mille,
        .baseline = "bench/instructions_template.zon",
    });
}

/// The part of the baseline that the test reads, as the engine writes it.
const Baseline = struct {
    counter: []const u8,
    zig: []const u8,
    target: []const u8,
    cases: []const struct { name: []const u8, rounds: u64, instructions: u64 },
};

test "the baseline names each case, in the order of the cases" {
    const baseline: Baseline = @import("instructions_baseline");
    try std.testing.expectEqual(cases.len, baseline.cases.len);
    for (cases, baseline.cases) |case, written| try std.testing.expectEqualStrings(case.name, written.name);
}
