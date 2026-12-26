//! bench-log: what a record of the `log` module costs the thread that logs it, for decision 91's
//! claims L1 to L5 (design §8 step 48). The timing is bench/timing/timing.zig's: every candidate
//! of a row interleaved in one run, the median of five runs with the spread.
//!
//! Usage: `bench_log <name>=<path>...`, with the corpus files that build/oracle_log.zig names. It
//! prints Markdown tables to standard output:
//! 1. Decision 91's loop: one record for each 16 KiB HTTP body that gzip decodes, each strategy as
//!    a ratio of the loop with no call (log_strategies.zig).
//! 2. The cost of one record in that loop, and of one record alone.
//! 3. A capture while a drain thread empties the ring, and the drain thread's CPU time for each
//!    record (log_drained.zig).
//! 4. Claims L1 to L4, each off against all on (log_claims.zig).
//! 5. The trace of the ring under load, for the demo: a steady load, a burst, and the steady load
//!    again (log_trace.zig).
//!
//! On Linux, bench/run.sh pins the program to two cores, and the drain thread takes the second.

const std = @import("std");
const timing = @import("timing");
const platform = @import("platform");
const gzip = @import("gzip");
const strategies = @import("log_strategies.zig");
const claims = @import("log_claims.zig");
const trace = @import("log_trace.zig");
const drained = @import("log_drained.zig");

const inputs = timing.inputs;

/// The gzip level of each body: zlib's default, which a server's gzip writes unless told otherwise.
const gzip_level = 6;
const GzipEncoder = gzip.Encoder(.{ .level = gzip_level });

/// An encode of one body by stdx's gzip encoder, for `inputs.streams`.
const Encode = struct {
    encoder: *GzipEncoder,
    features: platform.CpuFeatures,

    pub fn bound(_: Encode, part_len: usize) usize {
        return GzipEncoder.encoded_len_max(part_len);
    }

    pub fn encode(self: Encode, part: []const u8, space: []u8) ?usize {
        self.encoder.init(self.features);
        return self.encoder.encode_all(part, space) catch null;
    }
};

const column_count = strategies.loop_columns.len;

/// The strategies of `Alone`: each except `no call`.
const alone_strategies = std.enums.values(strategies.Strategy)[1..];

/// One row of decision 91's loop: its timed passes, before the timing, and their summaries after.
const LoopRow = struct {
    name: []const u8,
    bodies: usize,
    /// The bodies of the row, which the trace logs too.
    load: trace.Load,
    operations: [column_count]timing.Operation,
    summaries: [column_count]timing.Summary = undefined,
};

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const io = init.io;
    var stdout_buffer: [4096]u8 = undefined;
    var stdout = std.Io.File.stdout().writerStreaming(io, &stdout_buffer);
    const out = &stdout.interface;
    const args = try init.minimal.args.toSlice(arena);
    const files = try load(arena, io, args[1..]);
    const features = platform.CpuFeatures.detect();
    const sink = try strategies.open_sink();
    const loggers = try arena.create(strategies.Loggers);
    loggers.init(features, sink);
    try check_std_fmt(loggers);
    // The cores of the process, read before the thread that logs is pinned to one of them.
    const cores = strategies.Cores.of_process();
    const rows = try report_loop(arena, io, out, loggers, files, features, sink, cores);
    try report_alone(arena, io, out, loggers, sink);
    try drained.report(io, out, loggers, sink, cores);
    try loggers.check_writers();
    try claims.report_served(arena, io, out, features);
    try claims.report_text(arena, io, out, files, features);
    try trace.report(arena, io, out, &rows[0].load, sink, cores);
    try loggers.check_writers();
    try out.flush();
}

/// The corpus files of `args`, each `<name>=<path>`.
fn load(arena: std.mem.Allocator, io: std.Io, args: []const [:0]const u8) ![]const inputs.File {
    const files = try arena.alloc(inputs.File, args.len);
    for (args, files) |argument, *file| {
        const split = std.mem.indexOfScalar(u8, argument, '=') orelse return error.UsageNameEqualsPath;
        file.* = .{ .name = argument[0..split], .octets = try std.Io.Dir.cwd().readFileAlloc(io, argument[split + 1 ..], arena, .unlimited) };
    }
    return files;
}

/// Refuses to time `std.fmt` unless it prints the line that a logger writes.
fn check_std_fmt(loggers: *strategies.Loggers) !void {
    const record = strategies.first_record("http/html-16kx64", 1 << 14);
    var printed: [@sizeOf(@TypeOf(loggers.buffer))]u8 = undefined;
    const line = try strategies.std_fmt_line(&printed, &record);
    const written = strategies.written_line(loggers, &record);
    if (std.mem.eql(u8, written, line)) return;
    std.debug.print("bench-log: std.fmt prints another line:\n{s}{s}", .{ written, line });
    return error.BaselineDisagrees;
}

/// Whether a row of `inputs.of` is a 16 KiB HTTP body: the bodies of decision 91's loop.
fn is_body_row(input: inputs.Input) bool {
    return std.mem.startsWith(u8, input.name, "http/") and std.mem.indexOf(u8, input.name, "-16k") != null;
}

/// The passes of each strategy over `input`'s bodies, after stdx's gzip decoder decodes each body
/// back.
fn prepare_loop(arena: std.mem.Allocator, loggers: *strategies.Loggers, input: inputs.Input, features: platform.CpuFeatures) !LoopRow {
    const encoder = try arena.create(GzipEncoder);
    const streams = try inputs.streams(arena, input, Encode{ .encoder = encoder, .features = features });
    const decode: strategies.Decode = .{ .output = try arena.alloc(u8, input.part_len), .decoder = try arena.create(gzip.Decoder), .features = features };
    try inputs.expect_decodes(&decode, streams, input);
    var row: LoopRow = .{ .name = input.name, .bodies = streams.len, .load = .{ .loggers = loggers, .decode = decode, .streams = streams, .path = input.name }, .operations = undefined };
    inline for (strategies.loop_columns, 0..) |column, index| {
        const Loop = strategies.Loop(column);
        const loop = try arena.create(Loop);
        loop.* = .{ .loggers = loggers, .decode = decode, .streams = streams, .path = input.name };
        row.operations[index] = .{ .context = loop, .run_once = Loop.run_once };
    }
    return row;
}

/// Times each row's strategies, with the drain thread running and stderr at /dev/null, and returns
/// the records of dropped records that the drain wrote.
fn time_loop(io: std.Io, loggers: *strategies.Loggers, rows: []LoopRow, sink: std.c.fd_t, cores: strategies.Cores) !u64 {
    var drainer: strategies.Drainer = .{ .loggers = loggers, .sink = sink, .core = cores.drain, .io = io };
    const thread = try std.Thread.spawn(.{}, strategies.Drainer.run, .{&drainer});
    defer thread.join();
    defer drainer.done.store(true, .release);
    const quiet = try strategies.Quiet.begin(sink);
    defer quiet.end();
    for (rows) |*row| {
        var runs: [column_count][timing.run_count]f64 = undefined;
        timing.time_interleaved(io, &row.operations, &runs);
        for (runs, &row.summaries) |strategy_runs, *summary| summary.* = timing.summarize(strategy_runs);
    }
    return drainer.drop_records;
}

fn print_loop_header(out: *std.Io.Writer, columns: []const strategies.LoopColumn) !void {
    try out.print("| Row |", .{});
    for (columns) |column| try out.print(" {s} |", .{column.name});
    try out.print("\n|---|", .{});
    for (columns) |_| try out.print("---|", .{});
    try out.print("\n", .{});
}

/// Prints decision 91's loop: each strategy as a ratio of no call, then the cost of one record.
/// Returns the rows, whose first the trace logs.
fn report_loop(arena: std.mem.Allocator, io: std.Io, out: *std.Io.Writer, loggers: *strategies.Loggers, files: []const inputs.File, features: platform.CpuFeatures, sink: std.c.fd_t, cores: strategies.Cores) ![]const LoopRow {
    var rows: std.ArrayList(LoopRow) = .empty;
    for (try inputs.of(arena, files)) |input| {
        if (is_body_row(input)) try rows.append(arena, try prepare_loop(arena, loggers, input, features));
    }
    if (rows.items.len == 0) return error.UsageNoHttpBodies;
    strategies.Cores.pin(cores.logging);
    const drop_records = try time_loop(io, loggers, rows.items, sink, cores);
    try out.print("## Decision 91's loop: one record for each 16 KiB body that gzip decodes\n\n", .{});
    try out.print("Each row decodes the slices of 16 KiB of its payload, each a gzip stream that stdx encoded at level {d}, and logs one record after each. `no call` is µs a pass; each other strategy is its time as a ratio of that of `no call`. A drain thread formats the captures and writes them to /dev/null, and pauses for the time that its column names when the ring is empty. `std.log` writes its line to /dev/null. ", .{gzip_level});
    if (cores.drain) |drain| {
        try out.print("The thread that logs runs on CPU {d}, and the drain thread on CPU {d}.\n\n", .{ cores.logging.?, drain });
    } else {
        try out.print("The scheduler places each thread.\n\n", .{});
    }
    try print_loop_header(out, &strategies.loop_columns);
    for (rows.items) |row| {
        const base = row.summaries[0];
        try out.print("| {s} | {d:.1} ± {d:.1}% |", .{ row.name, base.median / std.time.ns_per_us, base.spread * 100 });
        for (row.summaries[1..]) |summary| try out.print(" {d:.4} ± {d:.1}% |", .{ summary.median / base.median, summary.spread * 100 });
        try out.print("\n", .{});
    }
    try out.print("\nThe drain wrote {d} records of dropped records: each one follows a drop.\n\n", .{drop_records});
    try out.print("## The cost of one record in decision 91's loop, ns\n\nThe time of each strategy less that of `no call`, over the bodies of a pass.\n\n", .{});
    try print_loop_header(out, strategies.loop_columns[1..]);
    for (rows.items) |row| {
        try out.print("| {s} |", .{row.name});
        const bodies: f64 = @floatFromInt(row.bodies);
        for (row.summaries[1..]) |summary| try out.print(" {d:.1} |", .{(summary.median - row.summaries[0].median) / bodies});
        try out.print("\n", .{});
    }
    try out.print("\n", .{});
    try out.flush();
    return rows.items;
}

/// Prints the cost of one record alone, for each strategy but `no call`.
fn report_alone(arena: std.mem.Allocator, io: std.Io, out: *std.Io.Writer, loggers: *strategies.Loggers, sink: std.c.fd_t) !void {
    var operations: [alone_strategies.len]timing.Operation = undefined;
    inline for (alone_strategies, 0..) |strategy, index| {
        const Alone = strategies.Alone(strategy);
        const alone = try arena.create(Alone);
        alone.* = .{ .loggers = loggers, .path = "/api/orders" };
        operations[index] = .{ .context = alone, .run_once = Alone.run_once };
    }
    var runs: [alone_strategies.len][timing.run_count]f64 = undefined;
    {
        const quiet = try strategies.Quiet.begin(sink);
        defer quiet.end();
        timing.time_interleaved(io, &operations, &runs);
    }
    try out.print("## One record alone, ns\n\n{d} records a run with nothing between them. The captures go into a ring that each run starts anew, so no record drops and no drain runs.\n\n", .{strategies.alone_records});
    try out.print("| Strategy | ns a record | / capture |\n|---|---|---|\n", .{});
    const capture = timing.summarize(runs[@intFromEnum(strategies.Strategy.capture) - 1]).median;
    for (alone_strategies, runs) |strategy, strategy_runs| {
        const summary = timing.summarize(strategy_runs);
        try out.print("| {s} | {d:.1} ± {d:.1}% | {d:.2} |\n", .{ strategies.strategy_names[@intFromEnum(strategy)], summary.median / strategies.alone_records, summary.spread * 100, summary.median / capture });
    }
    try out.print("\n", .{});
    try out.flush();
}
