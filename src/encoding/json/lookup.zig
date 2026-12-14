//! The two vector steps json's escapes and its string walk share: `lookup`, 16 entries a lane in one
//! instruction (decision 37), and `loaded`, a block held whole in one register. The utf8 module
//! keeps its own copies for its block check, as regex keeps its own `lookup`: a module exports no
//! step of its loops.

const std = @import("std");
const builtin = @import("builtin");
const assert = std.debug.assert;
const constants = @import("constants.zig");

fn Block(comptime width: usize) type {
    return @Vector(width, u8);
}

/// The entries of one table `lookup` reads: one for each value of a nibble.
const nibbles = 1 << constants.nibble_bits;

/// Whether this target looks 16 lanes up in a table of 16 in one instruction: NEON's TBL on
/// aarch64, and VPSHUFB on x86-64 with AVX2, which the module's baseline target lacks and its AVX2
/// variant object has (decision 37, string_walk.zig).
pub const has_lookup = builtin.target.cpu.arch == .aarch64 or (builtin.target.cpu.arch == .x86_64 and std.Target.x86.featureSetHas(builtin.target.cpu.features, .avx2));

/// `block` as one register. A loop's shuffles that read a block's low lanes alone made LLVM split
/// each block's load into a load of 13 lanes and three loads of one lane, with a copy of the
/// register between them: 24 loads and 12 copies a group of four blocks in place of 4 loads. An
/// empty assembly statement that takes the block in a vector register and gives it back makes the
/// whole register the value the shuffles read. scan.zig's `utf8_run` and the encoder's escapes take
/// each block of 16 lanes through it; a wider block passes as it is.
pub inline fn loaded(comptime width: usize, block: Block(width)) Block(width) {
    if (comptime width != constants.vector_len) return block;
    return switch (builtin.target.cpu.arch) {
        .aarch64 => asm (""
            : [ret] "=w" (-> Block(width)),
            : [block] "0" (block),
        ),
        .x86_64 => asm (""
            : [ret] "=x" (-> Block(width)),
            : [block] "0" (block),
        ),
        else => block,
    };
}

/// Each lane of `indices`, a nibble, looked up in `table`, whose 16 entries repeat for each 16
/// lanes: NEON's TBL at 16 lanes, or x86-64's VPSHUFB, which looks each 16 lanes up in their own 16
/// entries, at 16 and at AVX2's 32. Register operands only, as decision 16 admits.
pub inline fn lookup(comptime width: usize, table: Block(width), indices: Block(width)) Block(width) {
    comptime assert(width % nibbles == 0 and width <= constants.avx2_vector_len);
    return switch (builtin.target.cpu.arch) {
        .aarch64 => asm ("tbl %[result].16b, {%[table].16b}, %[indices].16b"
            : [result] "=w" (-> Block(width)),
            : [table] "w" (table),
              [indices] "w" (indices),
        ),
        .x86_64 => asm ("vpshufb %[indices], %[table], %[result]"
            : [result] "=x" (-> Block(width)),
            : [table] "x" (table),
              [indices] "x" (indices),
        ),
        else => unreachable,
    };
}
