//! The kernel's clock, read with no system call (decision 101).
//!
//! Linux maps a function into each process that reads the clock from the CPU's counter: the vDSO's
//! `clock_gettime`. libc calls it. Zig 0.16's std looks it up in a table that the vDSO of Linux 7.0
//! on arm64 does not have, and then makes a system call for each read. A program without libc
//! that calls `Clock.find` once and reads this `Clock` makes none.
//!
//! No module of stdx reads a clock, and none names this type: a program reads its clock, and passes
//! the time to the call that needs it.

const std = @import("std");
const builtin = @import("builtin");
const constants = @import("constants.zig");
const platform_vdso = @import("platform_vdso.zig");

/// The kernel's `struct __kernel_timespec`.
const Timespec = extern struct { seconds: i64, nanoseconds: i64 };

/// The vDSO's function. It returns 0, or a negative error number.
const Function = *const fn (clock: i32, time: *Timespec) callconv(.c) c_int;

/// The name of the vDSO's function, or null on a system for which this file knows none.
const function_name: ?[]const u8 = if (builtin.os.tag != .linux) null else switch (builtin.cpu.arch) {
    .aarch64 => "__kernel_clock_gettime",
    .x86_64 => if (builtin.abi == .gnux32 or builtin.abi == .muslx32) null else "__vdso_clock_gettime",
    else => null,
};

/// A clock of Linux that a program reads with no system call. Call `find` once, when the program
/// starts, and copy the value to each thread.
pub const Clock = struct {
    function: ?Function,

    /// The clocks that `read` reads.
    pub const Source = enum(i32) {
        /// The time since 1970, which can go back when the system sets it.
        realtime = constants.clock_realtime,
        /// The time since a start that the kernel chose. It does not go back, and it stands still
        /// while the system sleeps.
        monotonic = constants.clock_monotonic,
    };

    /// Finds the kernel's function in the process's memory. It makes no system call.
    pub fn find() Clock {
        const name = function_name orelse return .{ .function = null };
        const address = platform_vdso.find(vdso_base(), name) orelse return .{ .function = null };
        return .{ .function = @ptrFromInt(address) };
    }

    /// The nanoseconds of `source`, or null where the system gives no such function: read the clock
    /// through `std.Io` there. The kernel's function makes a system call by itself on a machine whose
    /// counter a program must not read.
    pub inline fn read(clock: Clock, source: Source) ?u64 {
        const function = clock.function orelse return null;
        var time: Timespec = undefined;
        if (function(@intFromEnum(source), &time) != 0) return null;
        return nanoseconds_of(time);
    }
};

/// Null for a time before 1970, and for one past the greatest u64, in the year 2554.
fn nanoseconds_of(time: Timespec) ?u64 {
    const seconds = std.math.cast(u64, time.seconds) orelse return null;
    const nanoseconds = std.math.cast(u64, time.nanoseconds) orelse return null;
    const whole = std.math.mul(u64, seconds, constants.nanoseconds_per_second) catch return null;
    return std.math.add(u64, whole, nanoseconds) catch null;
}

/// The address of the vDSO, or 0 when the kernel mapped none. In a program that links libc, libc
/// alone holds the auxiliary vector.
fn vdso_base() usize {
    if (comptime function_name == null) return 0;
    if (builtin.link_libc) return std.c.getauxval(std.elf.AT_SYSINFO_EHDR);
    return std.os.linux.getauxval(std.elf.AT_SYSINFO_EHDR);
}

const testing = std.testing;

test "a time is its nanoseconds, and null outside the range of u64" {
    try testing.expectEqual(1_000_000_002, nanoseconds_of(.{ .seconds = 1, .nanoseconds = 2 }));
    try testing.expectEqual(null, nanoseconds_of(.{ .seconds = -1, .nanoseconds = 0 }));
    try testing.expectEqual(null, nanoseconds_of(.{ .seconds = std.math.maxInt(i64), .nanoseconds = 0 }));
}

/// The nanoseconds past the second that `give_time` gives.
const given_nanoseconds = 5;

/// Gives the clock's number as the seconds.
fn give_time(clock: i32, time: *Timespec) callconv(.c) c_int {
    time.* = .{ .seconds = clock, .nanoseconds = given_nanoseconds };
    return 0;
}

fn refuse(_: i32, time: *Timespec) callconv(.c) c_int {
    time.* = .{ .seconds = 1, .nanoseconds = 0 };
    return -1;
}

test "a read passes the clock's number, and gives null with no function or an error" {
    const clock: Clock = .{ .function = give_time };
    try testing.expectEqual(5, clock.read(.realtime));
    try testing.expectEqual(1_000_000_005, clock.read(.monotonic));
    try testing.expectEqual(null, (Clock{ .function = refuse }).read(.monotonic));
    try testing.expectEqual(null, (Clock{ .function = null }).read(.monotonic));
}

test "a clock of this host does not go back" {
    const clock: Clock = .find();
    const first = clock.read(.monotonic) orelse return error.SkipZigTest;
    try testing.expect(clock.read(.monotonic).? >= first);
}
