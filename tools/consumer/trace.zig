//! The example of `stdx.trace` (src/trace/README.md): a server that records two spans for a
//! request, and the exporter that encodes them as one request to a collector. `zig build
//! readme-check` builds it and runs it. It exits 0 when the body holds both spans, in the trace
//! that the client's `traceparent` names (design §8 step 65).
const std = @import("std");
const stdx = @import("stdx");
const trace = stdx.trace;

/// The spans of the server, one type for each operation.
const Request = trace.Span(.{ .scope = .{ .name = "shop" }, .name = "GET /orders/{id}", .kind = .server });
const Query = trace.Span(.{ .scope = .{ .name = "shop" }, .name = "SELECT orders", .kind = .client });

/// The ring of the thread that answers requests, for about 500 spans.
var storage: [64 * 1024]u8 align(trace.constants.record_align) = undefined;
var tracer: trace.Tracer = undefined;

/// The space for what the program is, and for one request to the collector.
var resource_buffer: [256]u8 = undefined;
var body: [64 * 1024]u8 = undefined;

/// Answers one request. `traceparent` is the value of its header, or null.
fn answer(io: std.Io, order_id: u64, traceparent: ?[]const u8) [trace.constants.traceparent_len]u8 {
    const parent: ?trace.Context = if (traceparent) |text| trace.Context.parse_traceparent(text) catch null else null;
    var request: Request = .start(&tracer, if (parent) |*known| known else null, now(io));

    var query: Query = .start(&tracer, &request.context, now(io));
    const rows: u32 = 1;
    query.end(&.{ .time = now(io) }, .{ .@"db.system.name" = "postgresql", .@"db.response.returned_rows" = rows });

    // A call to another program carries this header, so that its spans join the trace.
    const header = request.context.write_traceparent();
    request.end(&.{ .time = now(io) }, .{ .@"http.response.status_code" = 200, .@"order.id" = order_id });
    return header;
}

fn now(io: std.Io) u64 {
    return @intCast(std.Io.Clock.awake.now(io).nanoseconds);
}

/// Encodes the spans that ended since the last call. The caller sends the result to its collector.
fn export_spans(resource: []const u8) !?[]const u8 {
    var batch: trace.Batch = undefined;
    try batch.init(&body, resource);
    // `.full` leaves the other spans in the ring, for the next batch.
    _ = batch.take(&tracer);
    return batch.finish();
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var random: [trace.constants.random_len]u8 = undefined;
    io.random(&random);
    const unix_offset = std.Io.Clock.real.now(io).nanoseconds - std.Io.Clock.awake.now(io).nanoseconds;
    tracer.init(&storage, &random, &.{ .sampling = .always, .unix_offset = @intCast(unix_offset) });
    const resource = try trace.encode_resource(&resource_buffer, .{ .@"service.name" = "shop" });

    const client = "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01";
    const order_id = 7;
    const header = answer(io, order_id, client);
    const trace_id_end = client.len - "-00f067aa0ba902b7-01".len;
    if (!std.mem.eql(u8, client[0..trace_id_end], header[0..trace_id_end])) return error.TraceDiffers;

    const sent = try export_spans(resource) orelse return error.NoSpans;
    for ([_][]const u8{ "GET /orders/{id}", "SELECT orders", "service.name", "db.system.name", "order.id" }) |text| {
        if (std.mem.indexOf(u8, sent, text) == null) return error.SpanLost;
    }
    if (tracer.dropped_spans() != 0) return error.SpanDropped;
    if (try export_spans(resource) != null) return error.SpanTwice;
}
