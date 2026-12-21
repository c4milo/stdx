//! bench-json's UTF-8 section (decisions 38 and 39): the utf8 module's `is_valid`, the check every
//! string's octets go through in json's loops, run alone over each string workload's octets, beside
//! simdutf's `validate_utf8`, the way decisions 10, 20 and 21 fix: every candidate interleaved in
//! one run, five runs each, the median and the spread, and the losses listed. `is_valid` runs at the
//! width the host's features pick; on a host with AVX-512 it runs a second time with AVX2 alone, so
//! one job compares the two widths. Before any is timed, every copy of the check this CPU runs and
//! simdutf must judge seeded buffers and each workload, whole and with an octet changed, alike: on a
//! runner with AVX-512 that is the only run of its copy, which the M-series host and Rosetta lack.

const std = @import("std");
const timing = @import("timing");
const json = @import("json");
const utf8 = @import("utf8");
const codec = @import("codec");
const platform = @import("platform");
const baselines = @import("baselines/baselines.zig");
const workloads = @import("json_workloads.zig");
const Workload = workloads.Workload;

/// The candidates, in the order the table shows them; the third runs only on a host with AVX-512.
/// The A/B probe: `before` is stdx main's copy of the check (ca70f688), timed in turns with the
/// branch's copy over the same buffers, in one program.
const Candidate = enum { before, stdx, simdutf, before_avx2, stdx_avx2 };
const candidate_count = std.enums.values(Candidate).len;

/// One candidate's validation of one buffer, as a `timing.Operation`.
const Validate = struct {
    octets: []const u8,
    candidate: Candidate,
    features: platform.CpuFeatures,

    fn run_once(context: *const anyopaque) void {
        const self: *const Validate = @ptrCast(@alignCast(context));
        std.mem.doNotOptimizeAway(self.verdict(self.octets));
    }

    fn verdict(self: *const Validate, octets: []const u8) bool {
        return switch (self.candidate) {
            .simdutf => baselines.simdutf_validate_utf8(octets),
            .stdx, .stdx_avx2 => utf8.is_valid(octets, self.features),
            .before, .before_avx2 => utf8.is_valid_before(octets, self.features),
        };
    }
};

/// The host's features, and the same with AVX-512 off: `is_valid`'s copy at AVX2's width.
fn features_of(candidate: Candidate) platform.CpuFeatures {
    var features = platform.CpuFeatures.detect();
    if (candidate == .stdx_avx2 or candidate == .before_avx2) features.avx512 = false;
    return features;
}

/// The candidates this host runs: the third where the host has AVX-512.
fn candidates_run() []const Candidate {
    const all = comptime std.enums.values(Candidate);
    return if (platform.CpuFeatures.detect().avx512) all else all[0 .. candidate_count - 2];
}

/// Seeded buffers the cross-check judges: their count and longest length, past the widest copy's
/// groups of 256 octets, and the share of them with an octet drawn at random.
const cross_check_buffers = 20000;
const cross_check_len_max = 1100;
const random_octet_per_mille = 5;
const per_mille = 1000;

/// A character of 1 to 4 octets drawn from the ranges RFC 3629 §4 allows, or with `random_octets`
/// now and then any octet at all.
fn draw(random: std.Random, random_octets: bool, out: []u8) usize {
    if (random_octets and random.uintLessThan(u32, per_mille) < random_octet_per_mille) {
        out[0] = random.int(u8);
        return 1;
    }
    const code_point: u21 = switch (random.uintLessThan(u8, 8)) {
        0 => random.intRangeLessThan(u21, 0x80, 0x800),
        1 => random.intRangeLessThan(u21, 0x800, 0xd800),
        2 => random.intRangeLessThan(u21, 0xe000, 0x10000),
        3 => random.intRangeLessThan(u21, 0x10000, 0x110000),
        else => random.intRangeLessThan(u21, 0x20, 0x7f),
    };
    return std.unicode.utf8Encode(code_point, out) catch unreachable;
}

/// Requires every candidate this host runs, and `is_valid` with no features, the module's own 16
/// lanes, to judge `octets` alike.
fn expect_alike(octets: []const u8) !void {
    const reference = utf8.is_valid(octets, platform.CpuFeatures.none());
    for (candidates_run()) |candidate| {
        if (candidate == .simdutf and !baselines.simdutf_built()) continue;
        const validate: Validate = .{ .octets = octets, .candidate = candidate, .features = features_of(candidate) };
        if (validate.verdict(octets) == reference) continue;
        std.debug.print("bench-json: {t} judges {d} octets {} and the module's own 16 lanes {}\n", .{ candidate, octets.len, !reference, reference });
        return error.CandidatesDiffer;
    }
}

/// The cross-check: seeded buffers of characters, half with random octets among them, then each
/// workload whole and with its middle octet and its last changed.
fn cross_check(arena: std.mem.Allocator, strings: []const []const u8) !void {
    var prng = std.Random.DefaultPrng.init(0x38_39);
    const random = prng.random();
    const buffer = try arena.alloc(u8, cross_check_len_max + json.constants.utf8_len_max);
    for (0..cross_check_buffers) |index| {
        const len_wanted = random.uintAtMost(usize, cross_check_len_max);
        var len: usize = 0;
        while (len < len_wanted) len += draw(random, index % 2 == 0, buffer[len..]);
        try expect_alike(buffer[0..len]);
    }
    for (strings) |octets| {
        try expect_alike(octets);
        if (octets.len == 0) continue;
        const changed = try arena.dupe(u8, octets);
        for ([_]usize{ changed.len / 2, changed.len - 1 }) |at| {
            const kept = changed[at];
            changed[at] = 0x80;
            try expect_alike(changed);
            changed[at] = kept;
        }
    }
}

/// The octets of each string workload: one string of a file's octets. The text of `\u` escapes
/// decodes to the same octets as the text it came from, and is left out.
fn strings_of(arena: std.mem.Allocator, all: []const Workload) ![]const []const u8 {
    var strings: std.ArrayList([]const u8) = .empty;
    for (all) |*workload| {
        if (workload.decode_only or workload.items.len != 1 or workload.items[0].len != 1 or workload.items[0][0].token != .string) continue;
        try strings.append(arena, workload.items[0][0].octets);
    }
    return strings.items;
}

/// Prints the section: every string workload's octets, the raw UTF-8 of each, validated whole.
pub fn report(arena: std.mem.Allocator, io: std.Io, out: *std.Io.Writer, all: []const Workload) !void {
    try out.print("\n## UTF-8 validation against simdutf\n\n", .{});
    try out.print("stdx's `utf8.is_valid`, the check json's loops apply to every string's octets, run alone over each string workload's octets at the width the host's features pick (16 lanes on aarch64, AVX2's 32 or AVX-512's 64 on x86-64, decision 39), beside simdutf 9.5.1's `validate_utf8` in the same run; on a host with AVX-512, again with AVX2 alone. Each ratio is stdx's throughput over the other's. simdutf picks its kernel at run time. Before timing, every copy of the check and simdutf judged {d} seeded buffers and each workload, whole and changed, alike.\n\n", .{cross_check_buffers});
    if (!baselines.simdutf_built()) {
        try out.print("simdutf is not built on this host (decision 10).\n", .{});
        return;
    }
    const strings = try strings_of(arena, all);
    try cross_check(arena, strings);
    try out.print("| Workload | Octets | main, MB/s | branch, MB/s | branch / main | simdutf, MB/s | AVX2 main, MB/s | AVX2 branch, MB/s | AVX2 branch / main |\n|---|---|---|---|---|---|---|---|---|\n", .{});
    var losses: std.ArrayList([]const u8) = .empty;
    var string_index: usize = 0;
    for (all) |*workload| {
        if (workload.decode_only or workload.items.len != 1 or workload.items[0].len != 1 or workload.items[0][0].token != .string) continue;
        const octets = strings[string_index];
        string_index += 1;
        const row = try time_row(arena, io, octets);
        try print_row(out, workload.name, octets.len, row);
        // Decision 20's noise floor: the larger of 5% and the two spreads.
        const ratio = row.median[@intFromEnum(Candidate.stdx)] / row.median[@intFromEnum(Candidate.simdutf)];
        if (ratio < 1 - @max(0.05, @max(row.spread[@intFromEnum(Candidate.stdx)], row.spread[@intFromEnum(Candidate.simdutf)]))) try losses.append(arena, try std.fmt.allocPrint(arena, "- {s}: stdx runs at {d:.3} of simdutf.\n", .{ workload.name, ratio }));
        try out.flush();
    }
    try out.print("\n## Losses to simdutf\n\n", .{});
    if (losses.items.len == 0) try out.print("None.\n", .{});
    for (losses.items) |loss| try out.print("{s}", .{loss});
    try report_offsets(arena, io, out, all, strings);
}

/// The offsets from a 64-octet line at which the sweep places a buffer, and the octets it takes.
const sweep_offsets = [_]usize{ 0, 1, 8, 16, 32, 48 };
const line_len = 64;
const sweep_len_max = 1 << 20;
/// The longest label of a sweep's row: the workload's name, its octets and the offset.
const label_len_max = 128;

/// The longest prefix of `octets`, at most `sweep_len_max`, that ends between characters, so that
/// no candidate stops early at a cut character.
fn whole_prefix(octets: []const u8) []const u8 {
    var len = @min(octets.len, sweep_len_max);
    while (len > 0 and len < octets.len and octets[len] & 0xc0 == 0x80) len -= 1;
    return octets[0..len];
}

/// Prints the sweep: an ASCII text and the non-ASCII text, each copied to every offset of
/// `sweep_offsets` from a 64-octet line, so a row shows what a block that crosses a line costs
/// each candidate. The workloads' own buffers sit wherever the arena put each file.
fn report_offsets(arena: std.mem.Allocator, io: std.Io, out: *std.Io.Writer, all: []const Workload, strings: []const []const u8) !void {
    try out.print("\n## UTF-8 validation by the buffer's offset from a 64-octet line\n\n", .{});
    try out.print("| Buffer | Octets | Offset | main, MB/s | branch, MB/s | branch / main | simdutf, MB/s | AVX2 main, MB/s | AVX2 branch, MB/s | AVX2 branch / main |\n|---|---|---|---|---|---|---|---|---|---|\n", .{});
    var string_index: usize = 0;
    for (all) |*workload| {
        if (workload.decode_only or workload.items.len != 1 or workload.items[0].len != 1 or workload.items[0][0].token != .string) continue;
        const octets = strings[string_index];
        string_index += 1;
        const swept = std.mem.endsWith(u8, workload.name, "bible.txt") or std.mem.endsWith(u8, workload.name, "Cyrillic and CJK");
        if (!swept) continue;
        const prefix = whole_prefix(octets);
        const storage = try arena.alignedAlloc(u8, .fromByteUnits(line_len), prefix.len + line_len);
        for (sweep_offsets) |offset| {
            const placed = storage[offset..][0..prefix.len];
            @memcpy(placed, prefix);
            const row = try time_row(arena, io, placed);
            var label_buffer: [label_len_max]u8 = undefined;
            const label = try std.fmt.bufPrint(&label_buffer, "{s} | {d} | {d}", .{ workload.name, prefix.len, offset });
            try print_row(out, label, 0, row);
            try out.flush();
        }
    }
}

/// One workload's medians and spreads, by `Candidate`; a candidate this host does not run is 0.
const Row = struct { median: [candidate_count]f64 = @splat(0), spread: [candidate_count]f64 = @splat(0) };

/// Times every candidate on every host, so that each call of the shared timing loop takes a
/// slice of fixed length, as the other sections' calls do: a call with a length known only at run
/// time left a check in `timing.time_interleaved` that every row then ran. On a host without
/// AVX-512 the third candidate runs what the first runs, and its column shows none.
fn time_row(arena: std.mem.Allocator, io: std.Io, octets: []const u8) !Row {
    const all = comptime std.enums.values(Candidate);
    var operations: [candidate_count]timing.Operation = undefined;
    for (all, &operations) |candidate, *operation| {
        const state = try arena.create(Validate);
        state.* = .{ .octets = octets, .candidate = candidate, .features = features_of(candidate) };
        operation.* = .{ .context = state, .run_once = Validate.run_once };
    }
    var runs: [candidate_count][timing.run_count]f64 = undefined;
    timing.time_interleaved(io, &operations, &runs);
    var row: Row = .{};
    const with_avx512 = platform.CpuFeatures.detect().avx512;
    for (all, runs) |candidate, candidate_runs| {
        if ((candidate == .stdx_avx2 or candidate == .before_avx2) and !with_avx512) continue;
        const summary = timing.summarize(candidate_runs);
        row.median[@intFromEnum(candidate)] = timing.megabytes_per_second(octets.len, summary.median);
        row.spread[@intFromEnum(candidate)] = summary.spread;
    }
    return row;
}

fn print_row(out: *std.Io.Writer, name: []const u8, len: usize, row: Row) !void {
    const before = @intFromEnum(Candidate.before);
    const stdx = @intFromEnum(Candidate.stdx);
    const simdutf = @intFromEnum(Candidate.simdutf);
    const before_avx2 = @intFromEnum(Candidate.before_avx2);
    const avx2 = @intFromEnum(Candidate.stdx_avx2);
    if (len == 0) try out.print("| {s} |", .{name}) else try out.print("| {s} | {d} |", .{ name, len });
    try out.print(" {d:.1} ± {d:.1}% | {d:.1} ± {d:.1}% | {d:.4} | {d:.1} ± {d:.1}% |", .{ row.median[before], row.spread[before] * 100, row.median[stdx], row.spread[stdx] * 100, row.median[stdx] / row.median[before], row.median[simdutf], row.spread[simdutf] * 100 });
    if (row.median[avx2] == 0) return out.print(" — | — | — |\n", .{});
    try out.print(" {d:.1} ± {d:.1}% | {d:.1} ± {d:.1}% | {d:.4} |\n", .{ row.median[before_avx2], row.spread[before_avx2] * 100, row.median[avx2], row.spread[avx2] * 100, row.median[avx2] / row.median[before_avx2] });
}
