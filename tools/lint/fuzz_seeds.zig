//! fuzz-seeds: each entry of a fuzz property's corpus is written with `fuzz_input`, in the form
//! `std.testing.Smith` reads (decision 90). A Smith reads the first four bytes of plain text as a
//! slice's length, so it gives "Wikipedia" as "pedia", and "Zg==" as an empty slice. A corpus of
//! plain text gives its property none of its seeds as written, in `zig build test` or as the
//! fuzzer's start, and no test fails.
//!
//! The rule is pepegrillo's `fuzz_seeds` (decision 7). This file holds stdx's configuration of it,
//! the library's files and the reason its finding gives, and a test that pins both.

const std = @import("std");
const pepegrillo = @import("pepegrillo");
const lint = pepegrillo.lint;

const Rule = lint.rules.fuzz_seeds.Rule(.{
    .scope = .{ .extensions = &.{lint.paths.zig_extension}, .include_directories = &.{"src"} },
    .reason = "std.testing.Smith reads the first four bytes of plain text as a length (decision 90)",
});

pub const name = Rule.name;
pub const check = Rule.check;

// Tests. pepegrillo tests the rule; this one pins stdx's configuration of it.

const testing = std.testing;

test "fuzz-seeds reads the library's properties, and cites decision 90" {
    var arena_state = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena_state.deinit();
    const arena = arena_state.allocator();
    const source = "test {\n    try testing.fuzz({}, one, .{ .corpus = &texts });\n}\n";
    const found = try lint.harness.run(arena, @This(), "src/encoding/base64/base64_fuzz_test.zig", source);
    try testing.expectEqual(1, found.len);
    try testing.expectEqualStrings("fuzz-seeds", found[0].rule);
    try testing.expectEqualStrings("a fuzz corpus entry is written with fuzz_input: std.testing.Smith reads the first " ++
        "four bytes of plain text as a length (decision 90)", found[0].message);
    try testing.expectEqual(0, (try lint.harness.run(arena, @This(), "tools/oracle/selftest.zig", source)).len);
}
