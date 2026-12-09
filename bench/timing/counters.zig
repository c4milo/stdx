//! Hardware counters through Linux's perf_event_open, in user space only: cycles, instructions,
//! branches and branch misses around the code a benchmark counts (bench-profile), and on an
//! aarch64 host the stall counters of its PMU. A host that is not Linux has none, which `available`
//! says at comptime, and a Linux host may refuse them, which `Counters.open` says.

const std = @import("std");
const builtin = @import("builtin");
const linux = std.os.linux;

/// Whether this host can have the counters at all.
pub const available = builtin.os.tag == .linux;

/// Whether this host can have the stall counters of `stall_events`: their numbers are the Arm
/// architecture's common events of PMUv3.
pub const stalls_available = available and builtin.cpu.arch == .aarch64;

/// One counter, as perf_event_open names it.
pub const Event = struct { type: linux.PERF.TYPE, config: u64 };

fn hardware(event: linux.PERF.COUNT.HW) Event {
    return .{ .type = .HARDWARE, .config = @intFromEnum(event) };
}

fn raw(number: u64) Event {
    return .{ .type = .RAW, .config = number };
}

/// The counters `Counters.open` opens, and where each stands in `Counters.stop`'s counts.
pub const events = [_]Event{ hardware(.CPU_CYCLES), hardware(.INSTRUCTIONS), hardware(.BRANCH_INSTRUCTIONS), hardware(.BRANCH_MISSES) };
pub const cycles = 0;
pub const instructions = 1;
pub const branches = 2;
pub const branch_misses = 3;

/// The stall counters, by their PMUv3 event numbers: CPU_CYCLES, STALL_FRONTEND (cycles the front
/// end gave the back end no operation), STALL_BACKEND (cycles the back end took none),
/// STALL_BACKEND_MEM (of those, the cycles that waited on memory), L1D_CACHE_REFILL and
/// L1I_CACHE_REFILL. `Counters.open_events(&stall_events)` opens them.
pub const stall_events = [_]Event{ raw(0x11), raw(0x23), raw(0x24), raw(0x4005), raw(0x03), raw(0x01) };
pub const stall_cycles = 0;
pub const stall_frontend = 1;
pub const stall_backend = 2;
pub const stall_backend_memory = 3;
pub const l1d_refills = 4;
pub const l1i_refills = 5;

/// The most counters one set opens.
pub const events_max = 6;

comptime {
    std.debug.assert(events.len <= events_max and stall_events.len <= events_max);
}

/// perf_event_open's PERF_FORMAT_TOTAL_TIME_ENABLED and PERF_FORMAT_TOTAL_TIME_RUNNING: a read
/// gives the count, then the time the counter was enabled, then the time it counted.
const format_total_time_enabled = 1 << 0;
const format_total_time_running = 1 << 1;

/// The counts of one set, and whether each counted the whole time it was enabled. A counter that
/// shared a hardware counter with another counts part of the time, and its count is scaled to the
/// whole time.
pub const Counts = struct { values: [events_max]u64, whole: bool };

pub const Counters = struct {
    fds: [events_max]i32,
    len: usize,

    /// Opens every counter of `events` for this thread, disabled, in user space alone.
    pub fn open() error{Unavailable}!Counters {
        return open_events(&events);
    }

    /// Opens every counter of `list` for this thread, disabled, in user space alone.
    pub fn open_events(list: []const Event) error{Unavailable}!Counters {
        std.debug.assert(list.len > 0 and list.len <= events_max);
        var counters: Counters = .{ .fds = @splat(-1), .len = list.len };
        for (list, counters.fds[0..list.len]) |event, *fd| {
            var attr: linux.perf_event_attr = .{
                .type = event.type,
                .config = event.config,
                .read_format = format_total_time_enabled | format_total_time_running,
                .flags = .{ .disabled = true, .exclude_kernel = true, .exclude_hv = true },
            };
            const result = linux.perf_event_open(&attr, 0, -1, -1, linux.PERF.FLAG.FD_CLOEXEC);
            if (linux.errno(result) != .SUCCESS) {
                std.debug.print("counters: perf_event_open for {t} 0x{x}: {t}\n", .{ event.type, event.config, linux.errno(result) });
                return error.Unavailable;
            }
            fd.* = @intCast(result);
        }
        return counters;
    }

    pub fn start(self: *const Counters) void {
        for (self.fds[0..self.len]) |fd| _ = linux.ioctl(fd, linux.PERF.EVENT_IOC.RESET, 0);
        for (self.fds[0..self.len]) |fd| _ = linux.ioctl(fd, linux.PERF.EVENT_IOC.ENABLE, 0);
    }

    pub fn stop(self: *const Counters) [events_max]u64 {
        return self.stop_counts().values;
    }

    pub fn stop_counts(self: *const Counters) Counts {
        for (self.fds[0..self.len]) |fd| _ = linux.ioctl(fd, linux.PERF.EVENT_IOC.DISABLE, 0);
        var counts: Counts = .{ .values = @splat(0), .whole = true };
        for (self.fds[0..self.len], counts.values[0..self.len]) |fd, *count| {
            // The count, the time enabled and the time it counted, each in the host's order.
            var bytes: [3 * @sizeOf(u64)]u8 = undefined;
            if (linux.read(fd, &bytes, bytes.len) != bytes.len) continue;
            const endian = builtin.cpu.arch.endian();
            const value = std.mem.readInt(u64, bytes[0..8], endian);
            const enabled = std.mem.readInt(u64, bytes[8..16], endian);
            const running = std.mem.readInt(u64, bytes[16..24], endian);
            if (running == enabled) {
                count.* = value;
                continue;
            }
            counts.whole = false;
            count.* = if (running == 0) 0 else @intCast(@as(u128, value) * enabled / running);
        }
        return counts;
    }
};
