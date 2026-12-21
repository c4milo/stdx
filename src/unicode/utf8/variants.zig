//! The root of the utf8 module's variant objects (decisions 21 and 39). The build compiles this file
//! for x86-64's AVX2 and AVX-512 levels, each for a CPU with its features and with
//! `@import("variant_level").level` naming it, and links each object into the utf8 module. Each
//! object holds `valid_by` at its level's width, by the lookup, VPSHUFB, which the module's own
//! x86-64 target lacks. Its copy is exported under a name that carries the level, and `is_valid`
//! calls it when the caller's features name the level (valid_level.zig).

const std = @import("std");
const level = @import("variant_level").level;
const constants = @import("constants.zig");
const valid = @import("valid.zig");

/// The object traps on a panic, with none of std's stack-trace code, which each object would
/// otherwise carry a copy of: some 430 KB of text in each (decision 21 as amended on
/// 2026-11-22). The program's own handler reports the trap, and the stack through the kernel.
/// Each check still calls a panic function, out of line, which decision 51's count reads.
pub const panic = std.debug.FullPanic(panic_trap);

noinline fn panic_trap(message: []const u8, first_trace_address: ?usize) noreturn {
    _ = message;
    _ = first_trace_address;
    @trap();
}

/// The lanes this level's check takes a block.
const width = switch (level) {
    .x86_64_avx2 => constants.avx2_vector_len,
    .x86_64_avx512 => constants.avx512_vector_len,
    else => @compileError("decision 39's check has no kernel at this level"),
};

fn is_valid(octets: [*]const u8, len: usize) align(constants.kernel_alignment) callconv(.c) bool {
    return @call(.always_inline, valid.valid_by, .{ width, .lookup, octets[0..len] });
}

comptime {
    @export(&is_valid, .{ .name = "stdx_utf8_is_valid_" ++ @tagName(level) });
}

/// The A/B probe: main's copy of the check, built with the same flags in the same object.
const valid_before = @import("valid_before.zig");
fn is_valid_before(octets: [*]const u8, len: usize) align(constants.kernel_alignment) callconv(.c) bool {
    return @call(.always_inline, valid_before.valid_by, .{ width, .lookup, octets[0..len] });
}

comptime {
    @export(&is_valid_before, .{ .name = "stdx_utf8_is_valid_before_" ++ @tagName(level) });
}
