//! standard-terms: a name uses the term that programmers already know (CLAUDE.md, Conventions).
//!
//! The rule is pepegrillo's `standard_terms`, with its own list of made-up words. This file says which
//! files it reads. It leaves out `src/crypto`, which must use the names of the chapulin that stdx pins.

const std = @import("std");
const lint = @import("pepegrillo").lint;

const Rule = lint.rules.standard_terms.Rule(.{ .scope = .{ .extensions = &.{".zig"}, .exclude_directories = &.{"src/crypto"} } });

pub const name = Rule.name;
pub const check = Rule.check;

// Tests.

const testing = std.testing;

test "a made-up word in a name is refused, and the standard term is not" {
    var arena_state = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena_state.deinit();
    const arena = arena_state.allocator();
    for ([_][]const u8{ "src/codec/writer.zig", "bench/json/json.zig", "tools/lint/main.zig" }) |path| {
        try testing.expectEqual(1, (try lint.harness.run(arena, Rule, path, "const room_len = 1;")).len);
        try testing.expectEqual(0, (try lint.harness.run(arena, Rule, path, "const space_len = 1;")).len);
    }
}
