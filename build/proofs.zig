//! `zig build verify`: sapo's proofs of the module `utf8`, its `pub const proofs`, under CBMC
//! (decision 97 as amended on 2026-12-17). It is not part of `zig build test`: it needs cbmc on the
//! path, which tools/ci.sh looks for. sapo compiles the proofs to C for x86-64 with Zig's C
//! backend. The step roots a module of its own at `utf8.zig`, with `platform` and `sapo`, so the
//! library's module `utf8` receives no package (INV-14).
//!
//! sapo has no commit that builds with Zig 0.17: its build defines steps of its own, which Zig 0.17
//! removed (decision 99). The build cannot name sapo's build.zig at all until it does, since Zig
//! compiles it whenever the package is fetched. So the step fails and says why, and the code that
//! runs the proofs waits in decision 99.

const std = @import("std");

/// Adds the step, which fails until sapo builds with Zig 0.17.
pub fn add(b: *std.Build) void {
    const step = b.step("verify", "Prove the sapo proofs of the utf8 module under CBMC (waits on sapo)");
    step.dependOn(&b.addFail(waits).step);
}

/// Why `zig build verify` stops.
const waits = "verify waits on a build of sapo for Zig 0.17 (decision 99)";
