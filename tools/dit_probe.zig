//! A probe of PSTATE.DIT on a Linux arm64 host whose kernel may hide FEAT_DIT (decision 40 as
//! amended a sixth time). It prints the core's MIDR_EL1 and the auxiliary vector's DIT bit. Then,
//! on this thread and on a new one, it reads the mode, sets it, gives up the core 1,000 times, reads
//! it back, clears it, and reads it again, as tools/platform_check_dit.zig does. It uses the
//! instructions themselves, since `platform` sets no mode on a core that it does not list. An
//! instruction the core lacks ends the process with SIGILL.
const std = @import("std");
const builtin = @import("builtin");

/// Linux's HWCAP_CPUID, bit 11 of AT_HWCAP on arm64: the kernel emulates a read of MIDR_EL1.
const hwcap_cpuid: usize = 1 << 11;
/// Linux's HWCAP_DIT, bit 24 of AT_HWCAP on arm64.
const hwcap_dit: usize = 1 << 24;
/// PSTATE.DIT as `mrs` reads it: bit 24.
const dit_bit: u64 = 1 << 24;
/// The times a thread gives up its core between the set and the read.
const yields_max: u32 = 1000;

fn read_midr() u64 {
    return asm volatile ("mrs %[value], midr_el1"
        : [value] "=r" (-> u64),
    );
}

fn read_dit() bool {
    const value = asm volatile ("mrs %[value], s3_3_c4_c2_5"
        : [value] "=r" (-> u64),
    );
    return value & dit_bit != 0;
}

fn set_dit() void {
    asm volatile (
        \\.inst 0xd503415f
        \\isb
        ::: .{ .memory = true });
}

fn clear_dit() void {
    asm volatile (
        \\.inst 0xd503405f
        \\isb
        ::: .{ .memory = true });
}

fn round(label: []const u8, passed: *bool) void {
    const before = read_dit();
    set_dit();
    for (0..yields_max) |_| std.Thread.yield() catch {};
    const kept = read_dit();
    clear_dit();
    const cleared = read_dit();
    passed.* = !before and kept and !cleared;
    std.debug.print("{s}: dit before={} after set and {d} yields={} after clear={} passed={}\n", .{ label, before, yields_max, kept, cleared, passed.* });
}

pub fn main() !void {
    comptime std.debug.assert(builtin.cpu.arch == .aarch64);
    const hwcap = std.os.linux.getauxval(std.elf.AT_HWCAP);
    std.debug.print("hwcap=0x{x} hwcap_cpuid={} hwcap_dit={}\n", .{ hwcap, hwcap & hwcap_cpuid != 0, hwcap & hwcap_dit != 0 });
    if (hwcap & hwcap_cpuid != 0) {
        const midr = read_midr();
        std.debug.print("midr_el1=0x{x:0>8} implementer=0x{x:0>2} part=0x{x:0>3}\n", .{ midr, (midr >> 24) & 0xff, (midr >> 4) & 0xfff });
    }
    var main_passed = false;
    round("main thread", &main_passed);
    var new_passed = false;
    const thread = try std.Thread.spawn(.{}, round, .{ "new thread", &new_passed });
    thread.join();
    std.debug.print("probe {s}\n", .{if (main_passed and new_passed) "passed" else "failed"});
    if (!(main_passed and new_passed)) std.process.exit(1);
}
