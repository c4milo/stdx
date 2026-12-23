//! The part of `zig build platform-check` that holds `platform.Clock` to the kernel's clocks (decision
//! 101). Where the kernel maps a vDSO, `Clock.find` must find its function, on arm64 without a
//! `DT_HASH` table too. Each read must then lie between two reads of the same clock through
//! `std.Io`, which makes a system call where std finds no function.
const std = @import("std");
const builtin = @import("builtin");
const platform = @import("platform");

/// The reads of each clock.
const rounds = 1000;

pub const Failure = error{ NoFunction, NoTime, OutOfOrder };

/// Whether this system must give a function: Linux on an architecture whose vDSO `Clock` knows,
/// where the kernel mapped one.
fn has_vdso() bool {
    if (builtin.os.tag != .linux) return false;
    if (builtin.cpu.arch != .aarch64 and builtin.cpu.arch != .x86_64) return false;
    const entry = std.elf.AT_SYSINFO_EHDR;
    return (if (builtin.link_libc) std.c.getauxval(entry) else std.os.linux.getauxval(entry)) != 0;
}

/// Checks both clocks, and returns false where this system has no function to find.
pub fn check(io: std.Io) Failure!bool {
    const clock: platform.Clock = .find();
    if (!has_vdso()) return if (clock.read(.monotonic) == null) false else error.OutOfOrder;
    if (clock.read(.monotonic) == null) return error.NoFunction;
    for (0..rounds) |_| {
        try check_read(io, clock, .monotonic, .awake);
        try check_read(io, clock, .realtime, .real);
    }
    return true;
}

fn check_read(io: std.Io, clock: platform.Clock, source: platform.Clock.Source, reference: std.Io.Clock) Failure!void {
    const before = reference.now(io).nanoseconds;
    const time = clock.read(source) orelse return error.NoTime;
    if (!between(before, time, reference.now(io).nanoseconds)) return error.OutOfOrder;
}

fn between(before: i96, time: u64, after: i96) bool {
    return before <= time and time <= after;
}

test "the clocks' numbers are the kernel's" {
    // A machine that never slept gives CLOCK_BOOTTIME and CLOCK_MONOTONIC one time, so no read tells
    // them apart.
    try std.testing.expectEqual(@intFromEnum(std.os.linux.CLOCK.MONOTONIC), platform.constants.clock_monotonic);
    try std.testing.expectEqual(@intFromEnum(std.os.linux.CLOCK.REALTIME), platform.constants.clock_realtime);
}

test "a time between the two reads passes, and one outside them does not" {
    try std.testing.expect(between(5, 5, 5));
    try std.testing.expect(!between(5, 4, 6));
    try std.testing.expect(!between(5, 7, 6));
}
