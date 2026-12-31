//! The READMEs' examples, as a program that depends on stdx the way the README says: build.zig
//! beside it holds the README's two lines. `zig build readme-check` builds it with a nested `zig
//! build` and runs it, and requires every Zig block of the README and of each module's README to
//! be an excerpt of this file, of build.zig or of crypto.zig, or of a module's examples, as
//! `src/log/examples/server.zig` (`tools/readme_examples.zig`). It exits 0 when each example gives
//! its answer.
const std = @import("std");
const stdx = @import("stdx");

/// The text the gzip example encodes and decodes again.
const text = "stdx decodes what it encodes, octet for octet.\n";

/// The log the regex example searches.
const log =
    \\12:00:01 E1001 disk full
    \\12:00:02 ok
    \\12:00:03 E2002 retried, then E2003
    \\
;

/// The UUID of version 7 of the first millisecond of Unix time, with no random bit set.
const first_uuid = "00000000-0001-7000-8000-000000000000";

/// The error codes in `log`.
const log_codes = 3;

/// The instructions a pattern of the regex example may take.
const instructions_len = 256;

/// A record as a file holds it. A later version can use the reserved bytes.
const Record = extern struct {
    id: u64,
    len: u32,
    reserved: [4]u8,

    comptime {
        std.debug.assert(stdx.bytes.no_padding(Record));
    }

    fn valid(record: *const Record) bool {
        return stdx.bytes.zeroed(&record.reserved);
    }
};

/// The text of a new UUID. A program reads the time and the random bytes from its system.
fn new_uuid(unix_nanoseconds: u64, random: *const [8]u8) [36]u8 {
    const uuid: stdx.uuid.Uuid = .version_7(unix_nanoseconds, random);
    return uuid.write_text();
}

/// The nanoseconds of a clock that does not go back. The program calls `Clock.find` once, at start.
fn now(clock: stdx.platform.Clock, io: std.Io) u64 {
    return clock.read(.monotonic) orelse @intCast(std.Io.Clock.awake.now(io).nanoseconds);
}

/// Decodes the gzip file `body` into `output`, and returns the decoded octets.
fn gunzip(features: stdx.platform.CpuFeatures, body: []const u8, output: []u8) ![]u8 {
    var decoder: stdx.compress.gzip.Decoder = undefined; // about 43 KiB
    decoder.init(features);
    const whole = try decoder.decode_all(body, output);
    return output[0..whole.written];
}

/// Decodes the gzip file that arrives as `pieces` into `output`, and returns the decoded bytes.
/// Each call takes the input and the space that the program has, and says what it needs next.
fn gunzip_pieces(features: stdx.platform.CpuFeatures, pieces: []const []const u8, output: []u8) ![]u8 {
    var decoder: stdx.compress.gzip.Decoder = undefined;
    decoder.init(features);
    var written: usize = 0;
    for (pieces) |piece| {
        const progress = try decoder.decode(piece, output[written..]);
        written += progress.written;
        switch (progress.status) {
            .needs_input => {},
            .needs_space => return error.NoSpaceLeft,
            .done => return output[0..written],
        }
    }
    return error.Truncated;
}

/// Decodes the zlib stream `body`, which HTTP names `deflate`, into `output`.
fn inflate(features: stdx.platform.CpuFeatures, body: []const u8, output: []u8) ![]u8 {
    var decoder: stdx.compress.zlib.Decoder = undefined; // about 43 KiB
    decoder.init(features);
    const whole = try decoder.decode_all(body, output);
    return output[0..whole.written];
}

/// Encodes `input` as one raw DEFLATE stream at level 9 into `output`, and returns the stream.
fn deflate_smallest(gpa: std.mem.Allocator, features: stdx.platform.CpuFeatures, input: []const u8, output: []u8) ![]u8 {
    const Encoder = stdx.compress.deflate.Encoder(.{ .level = 9 });
    const encoder = try gpa.create(Encoder); // about 293 KiB
    defer gpa.destroy(encoder);
    encoder.init(features);
    const len = try encoder.encode_all(input, output);
    return output[0..len];
}

/// Encodes `input` as one Zstandard frame at level 3, with its checksum, into `output`.
fn zstd_frame(gpa: std.mem.Allocator, features: stdx.platform.CpuFeatures, input: []const u8, output: []u8) ![]u8 {
    const Encoder = stdx.compress.zstd.Encoder(.{ .level = 3, .checksum = true });
    const encoder = try gpa.create(Encoder); // about 3.8 MiB
    defer gpa.destroy(encoder);
    encoder.init(features);
    const len = try encoder.encode_all(input, output);
    return output[0..len];
}

/// Decodes the Zstandard frames of `body` into `output`, within the window that HTTP allows.
fn unzstd(gpa: std.mem.Allocator, features: stdx.platform.CpuFeatures, body: []const u8, output: []u8) ![]u8 {
    const decoder = try gpa.create(stdx.compress.zstd.HttpDecoder); // about 8.3 MiB, its window included
    defer gpa.destroy(decoder);
    decoder.init(features);
    const whole = try decoder.decode_all(body, output);
    return output[0..whole.written];
}

/// Encodes `input` as one brotli stream at level 1 into `output`, and returns the stream.
fn brotli_stream(gpa: std.mem.Allocator, features: stdx.platform.CpuFeatures, input: []const u8, output: []u8) ![]u8 {
    const Encoder = stdx.compress.brotli.Encoder(.{});
    const encoder = try gpa.create(Encoder); // about 650 KiB
    defer gpa.destroy(encoder);
    encoder.init(features);
    const len = try encoder.encode_all(input, output);
    return output[0..len];
}

/// Decodes the brotli stream `body` into `output`, at any window that RFC 7932 allows.
fn unbrotli(gpa: std.mem.Allocator, features: stdx.platform.CpuFeatures, body: []const u8, output: []u8) ![]u8 {
    const decoder = try gpa.create(stdx.compress.brotli.HttpDecoder); // about 18.6 MiB, its window included
    defer gpa.destroy(decoder);
    decoder.init(features);
    const whole = try decoder.decode_all(body, output);
    return output[0..whole.written];
}

/// The CRC-32 of `bytes`, by the fastest path that the CPU runs.
fn crc32_of(features: stdx.platform.CpuFeatures, bytes: []const u8) u32 {
    const path = stdx.hash.Crc32Path.fastest(stdx.hash.Features.from(features));
    return stdx.hash.crc32(path, 0, bytes);
}

/// The CRC-32C of a record that arrives in pieces, by the fastest path that the CPU runs.
fn crc32c_of(features: stdx.platform.CpuFeatures, pieces: []const []const u8) u32 {
    var crc: stdx.hash.Crc32c = .init(stdx.hash.Crc32cPath.fastest(stdx.hash.Features.from(features)));
    for (pieces) |piece| crc.update(piece);
    return crc.final();
}

/// Writes `bytes` as base 64 into `output`, and returns the text.
fn base64_text(features: stdx.platform.CpuFeatures, bytes: []const u8, output: []u8) ![]u8 {
    var encoder: stdx.encoding.base64.Encoder = undefined;
    encoder.init(.{}, features);
    const len = try encoder.encode_all(bytes, output);
    return output[0..len];
}

/// Decodes the base 64 `letters` into `output`, in either alphabet, and returns the bytes.
fn base64_bytes(features: stdx.platform.CpuFeatures, letters: []const u8, output: []u8) ![]u8 {
    var decoder: stdx.encoding.base64.Decoder = undefined;
    decoder.init(.{}, features);
    const len = try decoder.decode_all(letters, output);
    return output[0..len];
}

/// Writes the JSON text `{"code":<code>,"message":"<message>"}` into `output`, and returns it.
fn write_event(features: stdx.platform.CpuFeatures, code: u64, message: []const u8, output: []u8) ![]const u8 {
    var writer = stdx.encoding.json.TextWriter.init(output, .text, features);
    try writer.begin_object();
    try writer.member_unsigned("code", code);
    try writer.member_string("message", message);
    try writer.end_object();
    return writer.written();
}

/// The URL of the token endpoint that the JSON text `json` of an OAuth server names, or null.
/// `storage` takes the bytes of a string that the text escapes.
fn token_endpoint(features: stdx.platform.CpuFeatures, json: []const u8, storage: []u8) !?[]const u8 {
    const member = try stdx.encoding.json.find_member(json, "token_endpoint", storage, features) orelse return null;
    return switch (member) {
        .string => |url| url,
        .number, .other => null,
    };
}

/// The string that the first member `name` with a string for its value holds in the JSON text
/// `json`, or null. `storage` takes the bytes of a string that the text escapes.
fn string_member(features: stdx.platform.CpuFeatures, json: []const u8, name: []const u8, storage: []u8) !?[]const u8 {
    var reader = stdx.encoding.json.TextReader.init(json, storage, .text, features);
    if (!reader.next_text()) return null;
    var named = false;
    while (try reader.next()) |item| {
        switch (item) {
            .name => |bytes| named = std.mem.eql(u8, bytes, name),
            .string => |bytes| if (named) return bytes,
            else => named = false,
        }
    }
    return null;
}

/// One step of a job, and the report of the job that the next example writes.
const Step = struct { name: []const u8, seconds: u32, note: ?[]const u8 };
const Report = struct { job: []const u8, steps: []const Step };

/// The space that `write_report` gives the encoder for each call.
const report_chunk_len = 4096;

/// Writes `report` to `writer` as an indented JSON text, `report_chunk_len` bytes at a time. It
/// leaves out a member whose value is null.
fn write_report(features: stdx.platform.CpuFeatures, report: *const Report, writer: *std.Io.Writer) !void {
    var encoder: stdx.encoding.json.ValueEncoder(Report) = undefined;
    encoder.init(.{ .framing = .text, .escapes = .required, .whitespace = .indent_2, .null_members = .omitted }, features);
    var chunk: [report_chunk_len]u8 = undefined;
    while (true) {
        const progress = try encoder.encode(report, &chunk);
        try writer.writeAll(chunk[0..progress.written]);
        if (progress.status == .done) return;
    }
}

/// Writes `step` to `space` as one line of JSON Lines, and returns the line, its line feed included.
fn write_step(features: stdx.platform.CpuFeatures, step: *const Step, space: []u8) ![]const u8 {
    return stdx.encoding.json.encode_value(Step, step, space, .{ .framing = .lines, .escapes = .required, .whitespace = .minified, .null_members = .omitted }, features);
}

/// The seconds of all the steps that `lines` holds, one on each line. `storage` takes the strings
/// of one step.
fn total_seconds(features: stdx.platform.CpuFeatures, lines: []const u8, storage: []u8) !u64 {
    var total: u64 = 0;
    var rest = lines;
    while (try stdx.encoding.json.decode_line(Step, rest, storage, features)) |line| {
        total += line.value.seconds;
        rest = rest[line.consumed..];
    }
    return total;
}

/// True when `bytes` is UTF-8 whole, checked at the widest vector `features` allow.
fn is_utf8(features: stdx.platform.CpuFeatures, bytes: []const u8) bool {
    return stdx.unicode.utf8.is_valid(bytes, features);
}

/// True when the pieces of a text, which arrive one after another, are UTF-8 whole together.
fn pieces_are_utf8(pieces: []const []const u8) bool {
    var validator: stdx.unicode.utf8.Validator = .{};
    for (pieces) |piece| {
        for (piece) |byte| {
            if (!validator.accept(byte)) return false;
        }
    }
    return validator.between_characters();
}

/// True when the code point `scalar` has the property `name`, such as the script "Greek".
fn has_property(name: []const u8, scalar: u32) bool {
    const ranges = stdx.unicode.property(name) orelse return false;
    for (ranges) |range| {
        if (scalar >= range.lo and scalar <= range.hi) return true;
    }
    return false;
}

/// Counts the matches of `pattern` in `haystack`. The program gives the searcher its memory: 8 MiB
/// of it is the default cache, and a smaller cache costs speed, never an answer.
fn count_matches(gpa: std.mem.Allocator, features: stdx.platform.CpuFeatures, pattern: []const u8, haystack: []const u8) !u64 {
    var storage: [instructions_len]stdx.regex.Instruction = undefined;
    const program = try stdx.regex.compile(pattern, .{}, &storage);
    const cache_words = stdx.regex.constants.cache_words_default;
    const memory = try gpa.alloc(u64, stdx.regex.Searcher.memory_len(program.forward_len, program.slot_count(), cache_words));
    defer gpa.free(memory);
    var searcher: stdx.regex.Searcher = undefined;
    searcher.init(&program, &.{ .features = features }, memory);
    var matches: stdx.regex.Matches = .{ .searcher = &searcher, .haystack = haystack };
    return matches.count();
}

/// The text that the first capture group of `pattern` took in its first match in `haystack`, or
/// null where no match holds the group.
fn first_group(gpa: std.mem.Allocator, features: stdx.platform.CpuFeatures, pattern: []const u8, haystack: []const u8) !?[]const u8 {
    var storage: [instructions_len]stdx.regex.Instruction = undefined;
    const program = try stdx.regex.compile(pattern, .{}, &storage);
    const cache_words = stdx.regex.constants.cache_words_default;
    const memory = try gpa.alloc(u64, stdx.regex.Searcher.memory_len(program.forward_len, program.slot_count(), cache_words));
    defer gpa.free(memory);
    var searcher: stdx.regex.Searcher = undefined;
    searcher.init(&program, &.{ .features = features }, memory);
    const groups = searcher.captures(haystack, 0) orelse return null;
    const span = groups.get(1) orelse return null;
    return haystack[@intCast(span.start)..@intCast(span.end)];
}

/// Writes into `buffer` why `compile` refuses `pattern`, and where. Gives null for a pattern that
/// compiles.
fn pattern_mistake(pattern: []const u8, buffer: []u8) !?[]const u8 {
    var storage: [instructions_len]stdx.regex.Instruction = undefined;
    var diagnostics: stdx.regex.Diagnostics = .{};
    _ = stdx.regex.compile(pattern, .{ .diagnostics = &diagnostics }, &storage) catch |err| {
        return try std.fmt.bufPrint(buffer, "{t} at byte {d}", .{ err, diagnostics.offset });
    };
    return null;
}

/// The corpus of a fuzz property whose first read is a slice. Each text is written in the form
/// `std.testing.Smith` reads, so the property reads "Wikipedia" and not "pedia".
const fuzz_corpus = stdx.testing.fuzz_input.slices(&.{ "Wikipedia", "Zg==" });

/// The slice that a fuzz property reads first from `entry`, as `std.testing.fuzz` gives it the
/// entry. It writes the slice into `buffer`.
fn first_slice(entry: []const u8, buffer: []u8) []const u8 {
    var smith: std.testing.Smith = .{ .in = entry };
    return buffer[0..smith.slice(buffer)];
}

/// The CRC-32 of "123456789", the check value of the CRC-32 that RFC 1952 §8 gives.
const crc32_of_digits = 0xCBF43926;

/// The CRC-32C of "123456789", the check value of CRC-32C.
const crc32c_of_digits = 0xE3069283;

/// A code point of the Greek script, one of the Latin script before it, and one of the Han script
/// after it.
const greek_alpha = 0x3B1;
const latin_a = 0x61;
const han_one = 0x4E00;

/// A byte that starts no character of UTF-8, and the first byte alone of a character of two
/// (RFC 3629 §4).
const not_utf8 = [_]u8{0xFF};
const cut_character = [_]u8{0xC3};

/// A text in two pieces: the first ends inside the character U+00E9, and the second finishes it.
const accented_pieces = [_][]const u8{ "caf\xC3", "\xA9 au lait" };

/// A JSON text whose member `message` holds an array, and no string.
const event_with_array = "{\"message\":[1,\"x\"]}";

/// The code the JSON example writes, and the first byte of the gzip example's second piece.
const event_code = 1001;
const piece_split = 7;

/// The space each JSON and base 64 example writes into.
const small_space_len = 128;

/// The report that the JSON value example writes, and its text.
const nightly_report: Report = .{
    .job = "nightly",
    .steps = &.{
        .{ .name = "build", .seconds = 12, .note = null },
        .{ .name = "test", .seconds = 40, .note = "2 skipped" },
    },
};
const report_text =
    \\{
    \\  "job": "nightly",
    \\  "steps": [
    \\    {
    \\      "name": "build",
    \\      "seconds": 12
    \\    },
    \\    {
    \\      "name": "test",
    \\      "seconds": 40,
    \\      "note": "2 skipped"
    \\    }
    \\  ]
    \\}
;

/// The steps of the report as JSON Lines, and the sum of their seconds.
const step_lines =
    \\{"name":"build","seconds":12}
    \\{"name":"test","seconds":40,"note":"2 skipped"}
    \\
;
const step_seconds = 52;

fn check_deflate(gpa: std.mem.Allocator, features: stdx.platform.CpuFeatures) !void {
    const Gzip = stdx.compress.gzip.Encoder(.{});
    const gzip = try gpa.create(Gzip);
    defer gpa.destroy(gzip);
    gzip.init(features);
    var body: [Gzip.encoded_len_max(text.len)]u8 = undefined;
    const body_len = try gzip.encode_all(text, &body);
    var output: [text.len]u8 = undefined;
    const decoded = try gunzip(features, body[0..body_len], &output);
    if (!std.mem.eql(u8, decoded, text)) return error.GunzipGaveOtherOctets;
    const pieces = [_][]const u8{ body[0..piece_split], body[piece_split..body_len] };
    if (!std.mem.eql(u8, try gunzip_pieces(features, &pieces, &output), text)) return error.PiecesGaveOtherBytes;

    const Zlib = stdx.compress.zlib.Encoder(.{});
    const zlib = try gpa.create(Zlib);
    defer gpa.destroy(zlib);
    zlib.init(features);
    var stream: [Zlib.encoded_len_max(text.len)]u8 = undefined;
    const stream_len = try zlib.encode_all(text, &stream);
    if (!std.mem.eql(u8, try inflate(features, stream[0..stream_len], &output), text)) return error.InflateGaveOtherBytes;

    var raw: [stdx.compress.deflate.Encoder(.{ .level = 9 }).encoded_len_max(text.len)]u8 = undefined;
    const smallest = try deflate_smallest(gpa, features, text, &raw);
    var decoder: stdx.compress.deflate.Decoder = undefined;
    decoder.init(features);
    const whole = try decoder.decode_all(smallest, &output);
    if (!std.mem.eql(u8, output[0..whole.written], text)) return error.DeflateGaveOtherBytes;
}

fn check_zstd_and_brotli(gpa: std.mem.Allocator, features: stdx.platform.CpuFeatures) !void {
    var output: [text.len]u8 = undefined;
    var frame: [stdx.compress.zstd.Encoder(.{ .level = 3, .checksum = true }).encoded_len_max(text.len)]u8 = undefined;
    const zstd = try zstd_frame(gpa, features, text, &frame);
    if (!std.mem.eql(u8, try unzstd(gpa, features, zstd, &output), text)) return error.ZstdGaveOtherBytes;
    var stream: [stdx.compress.brotli.Encoder(.{}).encoded_len_max(text.len)]u8 = undefined;
    const brotli = try brotli_stream(gpa, features, text, &stream);
    if (!std.mem.eql(u8, try unbrotli(gpa, features, brotli, &output), text)) return error.BrotliGaveOtherBytes;
}

fn check_data(features: stdx.platform.CpuFeatures) !void {
    if (!std.mem.eql(u8, &new_uuid(std.time.ns_per_ms, &@splat(0)), first_uuid)) return error.UuidDiffers;
    if (!(Record{ .id = 1, .len = 2, .reserved = @splat(0) }).valid()) return error.RecordRefused;
    if ((Record{ .id = 1, .len = 2, .reserved = .{ 0, 0, 0, 1 } }).valid()) return error.RecordTaken;
    if (crc32_of(features, "123456789") != crc32_of_digits) return error.Crc32Differs;
    if (crc32c_of(features, &.{ "1234", "56789" }) != crc32c_of_digits) return error.Crc32cDiffers;
    var letters: [small_space_len]u8 = undefined;
    var bytes: [small_space_len]u8 = undefined;
    const encoded = try base64_text(features, text, &letters);
    if (!std.mem.eql(u8, try base64_bytes(features, encoded, &bytes), text)) return error.Base64GaveOtherBytes;
    var space: [small_space_len]u8 = undefined;
    const event = try write_event(features, event_code, "disk full", &space);
    if (!std.mem.eql(u8, event, "{\"code\":1001,\"message\":\"disk full\"}")) return error.JsonTextDiffers;
    const message = try string_member(features, event, "message", &bytes) orelse return error.JsonHoldsNoMessage;
    if (!std.mem.eql(u8, message, "disk full")) return error.JsonMessageDiffers;
    if (try string_member(features, event_with_array, "message", &bytes) != null) return error.JsonGaveAnArraysString;
}

/// The report's text must be `report_text`, and the bytes that `std.json` prints for it.
fn check_report(features: stdx.platform.CpuFeatures) !void {
    var space: [2 * small_space_len]u8 = undefined;
    var writer: std.Io.Writer = .fixed(&space);
    try write_report(features, &nightly_report, &writer);
    if (!std.mem.eql(u8, writer.buffered(), report_text)) return error.JsonReportDiffers;
    var std_space: [2 * small_space_len]u8 = undefined;
    var std_writer: std.Io.Writer = .fixed(&std_space);
    try std_writer.print("{f}", .{std.json.fmt(nightly_report, .{ .whitespace = .indent_2, .emit_null_optional_fields = false })});
    if (!std.mem.eql(u8, writer.buffered(), std_writer.buffered())) return error.JsonReportDiffersFromStd;
}

/// The steps of the report, a line each, must be `step_lines`, and a cut last line is an error.
fn check_lines(features: stdx.platform.CpuFeatures) !void {
    var lines: [2 * small_space_len]u8 = undefined;
    var len: usize = 0;
    for (nightly_report.steps) |*step| len += (try write_step(features, step, lines[len..])).len;
    if (!std.mem.eql(u8, lines[0..len], step_lines)) return error.JsonLinesDiffer;
    var storage: [small_space_len]u8 = undefined;
    if (try total_seconds(features, lines[0..len], &storage) != step_seconds) return error.JsonLinesTotalDiffers;
    if (total_seconds(features, lines[0 .. len - 1], &storage) != error.Truncated) return error.JsonTookACutLine;
}

fn check_text(gpa: std.mem.Allocator, features: stdx.platform.CpuFeatures) !void {
    if (!is_utf8(features, text) or is_utf8(features, &not_utf8) or is_utf8(features, &cut_character)) return error.Utf8VerdictDiffers;
    if (!pieces_are_utf8(&accented_pieces) or pieces_are_utf8(&.{&cut_character})) return error.Utf8VerdictDiffers;
    if (!has_property("Greek", greek_alpha)) return error.ScriptDiffers;
    if (has_property("Greek", latin_a) or has_property("Greek", han_one)) return error.ScriptDiffers;
    if (has_property("NoSuchScript", greek_alpha)) return error.ScriptDiffers;
    const codes = try count_matches(gpa, features, "E[0-9]{4}", log);
    if (codes != log_codes) return error.CountDiffers;
    const code = try first_group(gpa, features, "E([0-9]{4})", log) orelse return error.NoGroup;
    if (!std.mem.eql(u8, code, "1001")) return error.GroupDiffers;
    var buffer: [small_space_len]u8 = undefined;
    const mistake = try pattern_mistake("ab[c", &buffer) orelse return error.NoMistake;
    if (!std.mem.eql(u8, mistake, "MissingBracket at byte 2")) return error.MistakeDiffers;
}

fn check_fuzz_corpus() !void {
    const texts = [_][]const u8{ "Wikipedia", "Zg==" };
    var buffer: [small_space_len]u8 = undefined;
    for (fuzz_corpus, texts) |entry, expected| {
        if (!std.mem.eql(u8, first_slice(entry, &buffer), expected)) return error.SeedDiffers;
    }
}

pub fn main(init: std.process.Init) !void {
    const features = stdx.platform.CpuFeatures.detect();
    const clock: stdx.platform.Clock = .find();
    const started = now(clock, init.io);
    if (now(clock, init.io) < started) return error.ClockWentBack;
    try check_deflate(init.gpa, features);
    try check_zstd_and_brotli(init.gpa, features);
    try check_data(features);
    try check_report(features);
    try check_lines(features);
    try check_text(init.gpa, features);
    try check_fuzz_corpus();
}
