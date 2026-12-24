//! The limits and the sizes of the `template` module (decision 102).
const std = @import("std");
const assert = std.debug.assert;

/// The most files that can hold each other: a file that names itself is refused at this depth.
pub const file_depth_max = 16;

/// The most sections that can hold each other in one page, its files included.
pub const section_depth_max = 32;

/// The backward branches that the compiler may take to read one page. A page of some hundred KiB
/// needs fewer.
pub const compile_branches_max = 20_000_000;

/// The bytes that the search for HTML's special characters reads at a time: one register of the
/// baseline of x86-64 and of aarch64.
pub const block_len = 16;

/// The bytes that a long text moves at a time. Four blocks take one branch between them.
pub const wide_len = 4 * block_len;

/// The most bytes that a 64-bit integer takes in decimal, its sign included.
pub const integer_len_max = 20;

comptime {
    assert(std.math.isPowerOfTwo(block_len));
    assert(file_depth_max > 0 and section_depth_max > 0);
}
