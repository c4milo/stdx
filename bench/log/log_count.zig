//! The program that `zig build instructions` counts (tools/instructions.zig): one case of the log
//! module's hot path, run a given number of times, so that pepegrillo's `instructions` tool can
//! count what each call takes under cachegrind (decision 91, **The proof**).
//!
//!     log_count <case> <rounds>
//!
//! Each case runs the same loop, and the loop of `no-call` holds nothing else. `off-comptime` adds
//! a call whose level the build removes, so it must count what `no-call` counts. `off-runtime`
//! adds a call whose level a `LevelCell` turns off. `capture-<n>` captures a record of n fields
//! into a ring, and `format-<n>` formats the same record into a buffer: claim L5 compares the two.
//!
//! A count is the same on a busy runner as on a quiet one, so it can hold a commit where a time
//! cannot (docs/performance.md).

const std = @import("std");
const log = @import("log");

/// The most rounds of a run that captures: the ring holds a record of each round of a long run, so
/// no capture drops, and a drop would count other instructions.
const rounds_max = 4096;

/// The bytes of the ring: `rounds_max` records of 8 fields, each 256 bytes at most.
const ring_len = 1 << 20;

/// The most bytes of a record of 8 fields, in the ring.
const record_len_max = 256;

comptime {
    std.debug.assert(rounds_max * record_len_max <= ring_len);
}

/// The time of each record: 2026-12-06T17:04:05.123Z.
const served_milliseconds = 1_796_576_645_123;

/// The logger of every case: `info` is the least severe level that the build keeps.
const Counted = log.Logger(.{ .level = .info });

/// The values of the fields, which the program reads at run time, so a capture copies each one.
var status: u16 = 200;
var path: []const u8 = "/api/orders";
var bytes: u64 = 1_536;
var cached: bool = true;
var method: []const u8 = "GET";
var worker: u32 = 3;
var latency_microseconds: u64 = 412;
var attempt: u8 = 1;

var storage: [ring_len]u8 align(log.constants.record_align) = undefined;
var buffer: [log.constants.record_len_max]u8 = undefined;

const Case = enum { @"no-call", @"off-comptime", @"off-runtime", @"capture-0", @"capture-4", @"capture-8", @"format-0", @"format-4", @"format-8" };

fn fields_4() @TypeOf(.{ .status = status, .path = path, .bytes = bytes, .cached = cached }) {
    return .{ .status = status, .path = path, .bytes = bytes, .cached = cached };
}

fn fields_8() @TypeOf(.{ .status = status, .path = path, .bytes = bytes, .cached = cached, .method = method, .worker = worker, .latency_us = latency_microseconds, .attempt = attempt }) {
    return .{ .status = status, .path = path, .bytes = bytes, .cached = cached, .method = method, .worker = worker, .latency_us = latency_microseconds, .attempt = attempt };
}

/// Runs `rounds` rounds of `case`. Each round runs the loop's own work, then the case's call.
fn run(case: Case, logger: *const Counted, rounds: usize) void {
    const stamp: log.Stamp = .{ .time = .{ .unix_milliseconds = served_milliseconds } };
    for (0..rounds) |round| {
        std.mem.doNotOptimizeAway(round);
        switch (case) {
            .@"no-call" => {},
            .@"off-comptime" => logger.debug(&stamp, "served", fields_4()),
            .@"off-runtime", .@"capture-4" => logger.info(&stamp, "served", fields_4()),
            .@"capture-0" => logger.info(&stamp, "served", .{}),
            .@"capture-8" => logger.info(&stamp, "served", fields_8()),
            .@"format-0" => std.mem.doNotOptimizeAway(logger.format(.info, &buffer, &stamp, "served", .{}) catch unreachable),
            .@"format-4" => std.mem.doNotOptimizeAway(logger.format(.info, &buffer, &stamp, "served", fields_4()) catch unreachable),
            .@"format-8" => std.mem.doNotOptimizeAway(logger.format(.info, &buffer, &stamp, "served", fields_8()) catch unreachable),
        }
    }
}

fn usage() noreturn {
    std.debug.print("usage: log_count <case> <rounds>, with rounds at most {d} for a capture\n", .{rounds_max});
    std.process.exit(2);
}

pub fn main(init: std.process.Init) !void {
    const arguments = try init.minimal.args.toSlice(init.arena.allocator());
    const arguments_len = 3;
    if (arguments.len != arguments_len) usage();
    const case = std.meta.stringToEnum(Case, arguments[1]) orelse usage();
    const rounds = std.fmt.parseInt(usize, arguments[2], 10) catch usage();
    const captures = switch (case) {
        .@"capture-0", .@"capture-4", .@"capture-8" => true,
        else => false,
    };
    if (captures and rounds > rounds_max) usage();
    var ring: log.Ring = undefined;
    ring.init(&storage);
    // A cell at `warn` turns `info` off at run time, in `off-runtime` alone.
    var cell: log.LevelCell = undefined;
    cell.init(if (case == .@"off-runtime") .warn else .info);
    var logger: Counted = undefined;
    logger.init(&ring, &.{ .prefix = "api", .level_cell = &cell });
    run(case, &logger, rounds);
    if (ring.producer.dropped != 0) {
        std.debug.print("log_count: {d} captures dropped\n", .{ring.producer.dropped});
        std.process.exit(1);
    }
}
