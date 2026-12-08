//! The example of the adapter of `stdx.log` to `std.log` (src/log/README.md): a program whose root
//! sets `stdx.log.std_log_fn` as the `logFn` of its `std_options`. `zig build readme-check` builds
//! it and runs it. It exits 0 when each message of `std.log` reaches the sink, or the ring of its
//! thread, as the record that it checks (design §8 step 49).
const std = @import("std");
const stdx = @import("stdx");

pub const std_options: std.Options = .{
    .logFn = stdx.log.std_log_fn(keep_record, .{ .options = .{ .prefix = "app" }, .ring = ring_of_thread }),
};

/// The bytes of the records that the sink keeps.
const records_len_max = 1024;

/// The records that reached the sink, one after the other.
var records: [records_len_max]u8 = undefined;
var records_len: usize = 0;

/// The program's sink, which takes each record that the adapter writes with no ring. A server
/// writes the record to its output, under a lock. This one keeps it, for `main` to check.
fn keep_record(record: []const u8) void {
    @memcpy(records[records_len..][0..record.len], record);
    records_len += record.len;
}

/// The storage of the ring of the thread of `main`: the least that a ring takes.
var storage: [stdx.log.constants.record_len_max]u8 align(stdx.log.constants.record_align) = undefined;
var ring: stdx.log.Ring = undefined;
var ring_started = false;

/// The ring of the thread that calls it: that of `main`, once `main` starts it.
fn ring_of_thread() ?*stdx.log.Ring {
    return if (ring_started) &ring else null;
}

/// The port of the first message.
const port = 8080;

/// The milliseconds of the message of the ring.
const slow_milliseconds = 950;

fn expect_records(expected: []const u8, written: []const u8) !void {
    if (!std.mem.eql(u8, expected, written)) {
        std.debug.print("expected:\n{s}written:\n{s}", .{ expected, written });
        return error.RecordDiffers;
    }
}

pub fn main() !void {
    std.log.scoped(.http).info("listening on port {d}", .{port});
    std.log.warn("no certificate in {s}", .{"/etc/app"});
    try expect_records(
        \\level=info prefix=app.http msg="listening on port 8080"
        \\level=warn prefix=app msg="no certificate in /etc/app"
        \\
    , records[0..records_len]);

    // From here, the thread has a ring, and its messages go into it, not to the sink.
    const direct_len = records_len;
    ring.init(&storage);
    ring_started = true;
    std.log.scoped(.http).warn("slow request: {d} ms", .{slow_milliseconds});
    if (records_len != direct_len) return error.SinkTookARecordOfTheRing;
    var buffer: [stdx.log.constants.record_len_max]u8 = undefined;
    var drain = ring.drain(&buffer);
    try expect_records("level=warn prefix=app.http msg=\"slow request: 950 ms\"\n", drain.next() orelse "");
    if (drain.next() != null) return error.RecordAfterTheLast;
}
