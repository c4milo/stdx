//! bench-log's claims (decision 91, **Where the speed comes from**): a logger with a writer, with
//! each claim off against all on (decision 91 as amended on 2026-12-07). A ratio above 1 is the
//! claim's gain.
//!
//! - L1, L3 and L4 turn off through `Config.claims`.
//! - L2 turns off with no `init_with`: each call passes the fields of the context.
//! - L5 is the capture, which the strategies time and `zig build instructions` counts.
//!
//! `report_served` times records of the 8 fields of `log_count.zig`'s `capture-8`, under a context
//! of 3 fields, in logfmt and in JSON. `report_text` times claim L4 alone, with the corpus's text
//! files as values. Each set of claims must write the bytes of all on before the timing starts.

const std = @import("std");
const timing = @import("timing");
const platform = @import("platform");
const log = @import("log");

/// A column of the claims' table: all on, one claim off, or all off.
pub const Claim = enum { all_on, comptime_names, init_with, digit_pairs, string_vectors, all_off };

/// The name of each column.
const claim_names = [_][]const u8{ "all on", "L1 off", "L2 off", "L3 off", "L4 off", "all off" };

const claim_count = @typeInfo(Claim).@"enum".field_names.len;

comptime {
    std.debug.assert(claim_names.len == claim_count);
}

/// The formats that each claim is timed in.
const formats = [_]log.Format{ .logfmt, .json };

/// The switches of `claim`.
fn claims_of(comptime claim: Claim) log.Claims {
    return switch (claim) {
        .all_on, .init_with => .{},
        .comptime_names => .{ .comptime_names = false },
        .digit_pairs => .{ .digit_pairs = false },
        .string_vectors => .{ .string_vectors = false },
        .all_off => .{ .comptime_names = false, .digit_pairs = false, .string_vectors = false },
    };
}

/// Whether each call passes the fields of the context, as with claim L2 off.
fn passes_context(comptime claim: Claim) bool {
    return claim == .init_with or claim == .all_off;
}

const prefix = "api";
const message = "served";

/// The time of the first record: 2026-12-06T17:04:05.123Z. Each record after it is a millisecond
/// later.
const first_milliseconds = 1_796_576_645_123;

/// The bytes of the first record. Each record after it counts one byte more.
const first_bytes = 1_536;

/// The values of the context and of the fields, which the program reads at run time.
var service: []const u8 = "orders";
var region: []const u8 = "eu-west-1";
var pid: u32 = 4242;
var status: u16 = 200;
var path: []const u8 = "/api/orders";
var cached: bool = true;
var method: []const u8 = "GET";
var worker: u32 = 3;
var latency_microseconds: u64 = 412;
var attempt: u8 = 1;

const Context = struct { service: []const u8, region: []const u8, pid: u32 };

const Fields = struct { status: u16, path: []const u8, bytes: u64, cached: bool, method: []const u8, worker: u32, latency_us: u64, attempt: u8 };

/// The fields of the context, then those of the call, as a call passes them with claim L2 off.
const ContextAndFields = struct { service: []const u8, region: []const u8, pid: u32, status: u16, path: []const u8, bytes: u64, cached: bool, method: []const u8, worker: u32, latency_us: u64, attempt: u8 };

fn context() Context {
    return .{ .service = service, .region = region, .pid = pid };
}

fn fields(index: usize) Fields {
    return .{ .status = status, .path = path, .bytes = first_bytes + index, .cached = cached, .method = method, .worker = worker, .latency_us = latency_microseconds, .attempt = attempt };
}

fn context_and_fields(index: usize) ContextAndFields {
    return .{ .service = service, .region = region, .pid = pid, .status = status, .path = path, .bytes = first_bytes + index, .cached = cached, .method = method, .worker = worker, .latency_us = latency_microseconds, .attempt = attempt };
}

fn stamp_of(index: usize) log.Stamp {
    return .{ .time = .{ .unix_milliseconds = first_milliseconds + @as(i64, @intCast(index)) } };
}

/// The records of one run of `Served`.
const records_per_run = 64;

/// A run of `records_per_run` records of 8 fields, in `format`, with the claims of `claim`.
fn Served(comptime format: log.Format, comptime claim: Claim) type {
    return struct {
        const Self = @This();
        const Logger = log.Logger(.{ .format = format, .level = .info, .claims = claims_of(claim) });

        logger: Logger,
        buffer: [log.constants.record_len_max]u8,
        writer: std.Io.Writer,

        fn init(self: *Self, features: platform.CpuFeatures) error{NoSpaceLeft}!void {
            self.writer = .fixed(&self.buffer);
            const options: log.Options = .{ .prefix = prefix, .features = features };
            if (comptime passes_context(claim)) return self.logger.init(.{ .writer = &self.writer }, &options);
            var root: Logger = undefined;
            root.init(.{ .writer = &self.writer }, &options);
            try self.logger.init_with(&root, .{ .writer = &self.writer }, context());
        }

        /// The record at `index` of a run. The writer holds it alone.
        fn write(self: *Self, index: usize) []const u8 {
            const stamp = stamp_of(index);
            self.writer.end = 0;
            if (comptime passes_context(claim)) {
                self.logger.info(&stamp, message, context_and_fields(index));
            } else {
                self.logger.info(&stamp, message, fields(index));
            }
            return self.writer.buffered();
        }

        fn run_once(context_pointer: *const anyopaque) void {
            const self: *Self = @ptrCast(@alignCast(@constCast(context_pointer)));
            for (0..records_per_run) |index| std.mem.doNotOptimizeAway(self.write(index));
        }
    };
}

/// Times each claim's column in `format`, after each one writes the bytes of all on.
fn time_served(comptime format: log.Format, arena: std.mem.Allocator, io: std.Io, features: platform.CpuFeatures) ![claim_count]timing.Summary {
    var operations: [claim_count]timing.Operation = undefined;
    var expected: [records_per_run][]const u8 = undefined;
    inline for (comptime std.enums.values(Claim), 0..) |claim, column| {
        const T = Served(format, claim);
        const served = try arena.create(T);
        try served.init(features);
        for (&expected, 0..) |*record, index| {
            const written = served.write(index);
            if (claim == .all_on) record.* = try arena.dupe(u8, written);
            if (!std.mem.eql(u8, record.*, written)) {
                std.debug.print("bench-log: {s} writes another record in {s}:\n{s}{s}", .{ claim_names[column], @tagName(format), record.*, written });
                return error.ClaimsDisagree;
            }
        }
        operations[column] = .{ .context = served, .run_once = T.run_once };
    }
    var runs: [claim_count][timing.run_count]f64 = undefined;
    timing.time_interleaved(io, &operations, &runs);
    var summaries: [claim_count]timing.Summary = undefined;
    for (runs, &summaries) |column_runs, *summary| summary.* = timing.summarize(column_runs);
    return summaries;
}

/// Prints the table of claims L1 to L4 over records of 8 fields.
pub fn report_served(arena: std.mem.Allocator, io: std.Io, out: *std.Io.Writer, features: platform.CpuFeatures) !void {
    try out.print("## Claims L1 to L4: a record of 8 fields under a context of 3, ns a record\n\n", .{});
    try out.print("Each claim off against all on, {d} records a run, with a logger whose writer is a buffer. `L2 off` passes the context's fields in each call, with no `init_with`. A ratio above 1 is the claim's gain.\n\n| Format |", .{records_per_run});
    for (claim_names) |name| try out.print(" {s} |", .{name});
    for (claim_names[1..]) |name| try out.print(" {s} / all on |", .{name});
    try out.print("\n|---|", .{});
    for (0..2 * claim_count - 1) |_| try out.print("---|", .{});
    try out.print("\n", .{});
    inline for (formats) |format| {
        const summaries = try time_served(format, arena, io, features);
        try out.print("| {s} |", .{@tagName(format)});
        for (summaries) |summary| try out.print(" {d:.1} ± {d:.1}% |", .{ summary.median / records_per_run, summary.spread * 100 });
        for (summaries[1..]) |summary| try out.print(" {d:.3} |", .{summary.median / summaries[0].median});
        try out.print("\n", .{});
        try out.flush();
    }
    try out.print("\n", .{});
}

/// The bytes of a record of one value of text: room for each byte of the value as an escape.
const text_buffer_len = 1 << 13;

/// The longest text that a row takes from one corpus file, and the shortest it takes at all, as
/// bench-json takes its strings.
const text_len_max = 1 << 20;
const text_len_min = 1 << 16;

comptime {
    std.debug.assert(log.constants.value_len_max_default * "\\u0000".len < text_buffer_len);
}

/// A run over a row's values, one record a value, in `format`, with claim L4 on or off.
fn Text(comptime format: log.Format, comptime vectors: bool) type {
    return struct {
        const Self = @This();
        const Logger = log.Logger(.{ .format = format, .level = .info, .claims = .{ .string_vectors = vectors } });

        logger: Logger,
        values: []const []const u8,
        buffer: [text_buffer_len]u8,
        writer: std.Io.Writer,

        fn init(self: *Self, values: []const []const u8, features: platform.CpuFeatures) void {
            self.values = values;
            self.writer = .fixed(&self.buffer);
            self.logger.init(.{ .writer = &self.writer }, &.{ .prefix = prefix, .features = features });
        }

        /// The record of `value`. The writer holds it alone.
        fn write(self: *Self, value: []const u8, index: usize) []const u8 {
            const stamp = stamp_of(index);
            self.writer.end = 0;
            self.logger.info(&stamp, "text", .{ .text = value });
            return self.writer.buffered();
        }

        fn run_once(context_pointer: *const anyopaque) void {
            const self: *Self = @ptrCast(@alignCast(@constCast(context_pointer)));
            for (self.values, 0..) |value, index| std.mem.doNotOptimizeAway(self.write(value, index));
        }
    };
}

/// The columns of the table of claim L4: each format with L4 on, then off.
const text_columns = [_]struct { format: log.Format, vectors: bool, name: []const u8 }{
    .{ .format = .logfmt, .vectors = true, .name = "logfmt" },
    .{ .format = .logfmt, .vectors = false, .name = "logfmt, L4 off" },
    .{ .format = .json, .vectors = true, .name = "JSON" },
    .{ .format = .json, .vectors = false, .name = "JSON, L4 off" },
};

/// A corpus file: its name and bytes.
const File = timing.inputs.File;

/// Times each column over `values`, after both claims write the same bytes in each format.
fn time_text(arena: std.mem.Allocator, io: std.Io, values: []const []const u8, features: platform.CpuFeatures) ![text_columns.len]timing.Summary {
    var operations: [text_columns.len]timing.Operation = undefined;
    var expected: []const []const u8 = &.{};
    inline for (text_columns, 0..) |column, index| {
        const T = Text(column.format, column.vectors);
        const text = try arena.create(T);
        text.init(values, features);
        if (column.vectors) expected = try written_all(arena, T, text);
        try expect_same(T, text, expected, column.name);
        operations[index] = .{ .context = text, .run_once = T.run_once };
    }
    var runs: [text_columns.len][timing.run_count]f64 = undefined;
    timing.time_interleaved(io, &operations, &runs);
    var summaries: [text_columns.len]timing.Summary = undefined;
    for (runs, &summaries) |column_runs, *summary| summary.* = timing.summarize(column_runs);
    return summaries;
}

/// The record of each value that `text` writes, kept.
fn written_all(arena: std.mem.Allocator, comptime T: type, text: *T) ![]const []const u8 {
    const records = try arena.alloc([]const u8, text.values.len);
    for (text.values, records, 0..) |value, *record, index| record.* = try arena.dupe(u8, text.write(value, index));
    return records;
}

fn expect_same(comptime T: type, text: *T, expected: []const []const u8, name: []const u8) !void {
    for (text.values, expected, 0..) |value, record, index| {
        if (std.mem.eql(u8, record, text.write(value, index))) continue;
        std.debug.print("bench-log: {s} writes another record of value {d}\n", .{ name, index });
        return error.ClaimsDisagree;
    }
}

/// The values of a row: the longest prefix of `octets`, up to `text_len_max`, that is whole UTF-8
/// characters, cut at the start of a character into values of `value_len_max_default` bytes or
/// fewer. It is empty when that prefix holds fewer than `text_len_min` bytes.
fn values_of(arena: std.mem.Allocator, octets: []const u8) ![]const []const u8 {
    const text = utf8_prefix(octets[0..@min(octets.len, text_len_max)]);
    if (text.len < text_len_min) return &.{};
    var values: std.ArrayList([]const u8) = .empty;
    var start: usize = 0;
    // Each pass takes one value of one byte or more.
    for (0..text.len) |_| {
        if (start == text.len) break;
        var end = @min(text.len, start + log.constants.value_len_max_default);
        // A value ends before the continuation bytes of a character that the limit splits.
        for (0..continuation_bytes_max) |_| {
            if (end == text.len or starts_character(text[end])) break;
            end -= 1;
        }
        try values.append(arena, text[start..end]);
        start = end;
    }
    return values.toOwnedSlice(arena);
}

/// The most continuation bytes of one UTF-8 character, after its lead (RFC 3629 §3).
const continuation_bytes_max = 3;

/// Whether `byte` is the lead of a UTF-8 character: no continuation byte is.
fn starts_character(byte: u8) bool {
    _ = std.unicode.utf8ByteSequenceLength(byte) catch return false;
    return true;
}

/// The longest prefix of `octets` that is whole UTF-8 characters.
fn utf8_prefix(octets: []const u8) []const u8 {
    var index: usize = 0;
    // Each pass takes one character.
    for (0..octets.len) |_| {
        if (index == octets.len) break;
        const len = std.unicode.utf8ByteSequenceLength(octets[index]) catch break;
        if (index + len > octets.len) break;
        _ = std.unicode.utf8Decode(octets[index..][0..len]) catch break;
        index += len;
    }
    return octets[0..index];
}

/// Prints the table of claim L4 over the text files of `files`.
pub fn report_text(arena: std.mem.Allocator, io: std.Io, out: *std.Io.Writer, files: []const File, features: platform.CpuFeatures) !void {
    try out.print("## Claim L4: a value of text, MB/s of values\n\n", .{});
    try out.print("Each corpus file's first MiB, as far as it is UTF-8 and when that holds 64 KiB or more, cut into values of {d} bytes at the start of a character, one record a value. A ratio above 1 is the claim's gain.\n\n| Row | Values |", .{log.constants.value_len_max_default});
    for (text_columns) |column| try out.print(" {s} |", .{column.name});
    try out.print(" logfmt: on / off | JSON: on / off |\n|---|---|", .{});
    for (0..text_columns.len + 2) |_| try out.print("---|", .{});
    try out.print("\n", .{});
    for (files) |file| {
        const values = try values_of(arena, file.octets);
        if (values.len == 0) continue;
        var len: usize = 0;
        for (values) |value| len += value.len;
        const summaries = try time_text(arena, io, values, features);
        try out.print("| {s} | {d} |", .{ file.name, values.len });
        for (summaries) |summary| try out.print(" {d:.1} ± {d:.1}% |", .{ timing.megabytes_per_second(len, summary.median), summary.spread * 100 });
        try out.print(" {d:.3} | {d:.3} |\n", .{ summaries[1].median / summaries[0].median, summaries[3].median / summaries[2].median });
        try out.flush();
    }
    try out.print("\n", .{});
}
