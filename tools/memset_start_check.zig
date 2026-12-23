//! A static musl program that exports `platform.memset`, which `zig build platform-check` builds in
//! ReleaseSafe and runs (build/platform_check.zig). musl calls `memset` before it sets up
//! thread-local storage, and a stack protector reads its guard from there. So a `memset` with a
//! stack protector stops the program before `main` (decision 41 as amended on 2026-12-22).
const std = @import("std");
const platform = @import("platform");

comptime {
    if (platform.memset_applies) @export(&platform.memset, .{ .name = "memset" });
}

pub fn main() void {
    std.debug.assert(platform.memset_applies);
}
