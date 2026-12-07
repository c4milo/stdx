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
//! The claims' cases format a record with one of claims L1, L3 and L4 off, or with each claim on,
//! in logfmt (`format-`), JSON (`json-`) and `.text` (`text-`). A case with a claim off ends in
//! `-l<n>-off`, and its name less that end names its case with each claim on. The two must count
//! apart, so a switch that the code ignores fails the count (decision 91 as amended on 2026-12-07).
//! Each place of a switch has a case: L1 has four, L3 has one that each format shares, and L4 has
//! two in logfmt and one in JSON.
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

/// A long path, each byte of which logfmt writes bare, and a long User-Agent, which logfmt quotes.
/// Claim L4 takes each 16 bytes of a run at a time.
var long_path: []const u8 = "/api/v2/accounts/8f14e45f-ceea-467f-a0e6-8e2d1c9b7a31/orders/2026/12/06/items/5d41402a-bc4b-4a76-b971-9d911a3e7c42/shipments/labels";
var user_agent: []const u8 = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.1 Safari/605.1.15";

/// Two strings of several lines: `.text` writes each as a block under the first line of the record,
/// and the name of a block takes a path of claim L1 of its own.
var query: []const u8 = "SELECT id, status, total\nFROM orders\nWHERE account = $1";
var trace: []const u8 = "decode: bad header\nread: stream ended";

var storage: [ring_len]u8 align(log.constants.record_align) = undefined;
var buffer: [log.constants.record_len_max]u8 = undefined;

const Case = enum {
    @"no-call",
    @"off-comptime",
    @"off-runtime",
    @"capture-0",
    @"capture-4",
    @"capture-8",
    @"format-0",
    @"format-4",
    @"format-8",
};

/// The claims' cases, apart from `Case`, so that `run` stays as it was before them.
const ClaimCase = enum {
    @"format-8-l1-off",
    @"format-8-l3-off",
    @"format-long",
    @"format-long-l4-off",
    @"json-8",
    @"json-8-l1-off",
    @"json-long",
    @"json-long-l4-off",
    @"text-8",
    @"text-8-l1-off",
    @"text-blocks",
    @"text-blocks-l1-off",
};

/// The fields of each record of a claim's case: those of `fields_8`, `fields_long` or
/// `fields_blocks`.
const Fields = enum { eight, long, blocks };

/// What a claim's case formats: the logger's config, and the fields of each record.
const Formatted = struct { config: log.Config, fields: Fields };

fn formatted(comptime case: ClaimCase) Formatted {
    const l1_off: log.Claims = .{ .comptime_names = false };
    const l3_off: log.Claims = .{ .digit_pairs = false };
    const l4_off: log.Claims = .{ .string_vectors = false };
    return switch (case) {
        .@"format-8-l1-off" => .{ .config = .{ .level = .info, .claims = l1_off }, .fields = .eight },
        .@"format-8-l3-off" => .{ .config = .{ .level = .info, .claims = l3_off }, .fields = .eight },
        .@"format-long" => .{ .config = .{ .level = .info }, .fields = .long },
        .@"format-long-l4-off" => .{ .config = .{ .level = .info, .claims = l4_off }, .fields = .long },
        .@"json-8" => .{ .config = .{ .level = .info, .format = .json }, .fields = .eight },
        .@"json-8-l1-off" => .{ .config = .{ .level = .info, .format = .json, .claims = l1_off }, .fields = .eight },
        .@"json-long" => .{ .config = .{ .level = .info, .format = .json }, .fields = .long },
        .@"json-long-l4-off" => .{ .config = .{ .level = .info, .format = .json, .claims = l4_off }, .fields = .long },
        .@"text-8" => .{ .config = .{ .level = .info, .format = .text }, .fields = .eight },
        .@"text-8-l1-off" => .{ .config = .{ .level = .info, .format = .text, .claims = l1_off }, .fields = .eight },
        .@"text-blocks" => .{ .config = .{ .level = .info, .format = .text }, .fields = .blocks },
        .@"text-blocks-l1-off" => .{ .config = .{ .level = .info, .format = .text, .claims = l1_off }, .fields = .blocks },
    };
}

fn fields_4() @TypeOf(.{ .status = status, .path = path, .bytes = bytes, .cached = cached }) {
    return .{ .status = status, .path = path, .bytes = bytes, .cached = cached };
}

fn fields_8() @TypeOf(.{ .status = status, .path = path, .bytes = bytes, .cached = cached, .method = method, .worker = worker, .latency_us = latency_microseconds, .attempt = attempt }) {
    return .{ .status = status, .path = path, .bytes = bytes, .cached = cached, .method = method, .worker = worker, .latency_us = latency_microseconds, .attempt = attempt };
}

fn fields_long() @TypeOf(.{ .status = status, .path = long_path, .user_agent = user_agent }) {
    return .{ .status = status, .path = long_path, .user_agent = user_agent };
}

fn fields_blocks() @TypeOf(.{ .status = status, .query = query, .trace = trace }) {
    return .{ .status = status, .query = query, .trace = trace };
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

/// Runs `rounds` rounds of a claim's case. A logger of the case's config formats each record, as
/// the logger of `format-8` does, with the same ring and the same cell.
fn run_claim(case: ClaimCase, ring: *log.Ring, cell: *const log.LevelCell, rounds: usize) void {
    switch (case) {
        inline else => |known| format_rounds(comptime formatted(known), ring, cell, rounds),
    }
}

fn format_rounds(comptime claim: Formatted, ring: *log.Ring, cell: *const log.LevelCell, rounds: usize) void {
    var logger: log.Logger(claim.config) = undefined;
    logger.init(ring, &.{ .prefix = "api", .level_cell = cell });
    const stamp: log.Stamp = .{ .time = .{ .unix_milliseconds = served_milliseconds } };
    for (0..rounds) |round| {
        std.mem.doNotOptimizeAway(round);
        const record = switch (claim.fields) {
            .eight => logger.format(.info, &buffer, &stamp, "served", fields_8()),
            .long => logger.format(.info, &buffer, &stamp, "served", fields_long()),
            .blocks => logger.format(.info, &buffer, &stamp, "served", fields_blocks()),
        };
        std.mem.doNotOptimizeAway(record catch unreachable);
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
    const case = std.meta.stringToEnum(Case, arguments[1]);
    const claim_case = std.meta.stringToEnum(ClaimCase, arguments[1]);
    if (case == null and claim_case == null) usage();
    const rounds = std.fmt.parseInt(usize, arguments[2], 10) catch usage();
    const captures = if (case) |known| switch (known) {
        .@"capture-0", .@"capture-4", .@"capture-8" => true,
        else => false,
    } else false;
    if (captures and rounds > rounds_max) usage();
    var ring: log.Ring = undefined;
    ring.init(&storage);
    // A cell at `warn` turns `info` off at run time, in `off-runtime` alone.
    var cell: log.LevelCell = undefined;
    cell.init(if (case == Case.@"off-runtime") .warn else .info);
    var logger: Counted = undefined;
    logger.init(&ring, &.{ .prefix = "api", .level_cell = &cell });
    if (claim_case) |claim| run_claim(claim, &ring, &cell, rounds) else run(case.?, &logger, rounds);
    if (ring.producer.dropped != 0) {
        std.debug.print("log_count: {d} captures dropped\n", .{ring.producer.dropped});
        std.process.exit(1);
    }
}
