//! `Batch`: the finished spans of any number of tracers, as the body of one OTLP request.

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const attribute = @import("attribute.zig");
const constants = @import("constants.zig");
const otlp = @import("otlp.zig");
const tracer_file = @import("tracer.zig");

const Tracer = tracer_file.Tracer;
const Header = tracer_file.Header;

/// Why `encode_resource` stops: the buffer is too short, or a string is not UTF-8.
pub const ResourceError = attribute.ValuesError;

/// Encodes what the program is, for each batch: `service.name` and its other resource attributes.
/// It takes the types of attributes that `Span.end` takes. Call it once, when the program starts.
/// The result lies in `buffer`.
pub fn encode_resource(buffer: []u8, attributes: anytype) ResourceError![]const u8 {
    var writer: codec.Writer = .init(buffer);
    const resource: otlp.Message = try .begin(&writer, constants.resource_spans_resource);
    try writer.write_all(comptime attribute.encoded_comptime(@TypeOf(attributes), constants.resource_attributes));
    try attribute.write_values(&writer, constants.resource_attributes, &attributes);
    resource.finish(&writer);
    return writer.written();
}

/// What `Batch.take` left behind.
pub const Taken = enum {
    /// The tracer has no more spans of those that it held when the call began.
    all,
    /// The batch has no space for the next span. Send it, start another, and take again.
    full,
};

/// The body of one request, an `ExportTraceServiceRequest`, in the caller's buffer.
pub const Batch = struct {
    writer: codec.Writer,
    /// The spans of the batch.
    spans: usize,
    resource_spans: otlp.Message,
    scope_spans: ?OpenScope,

    const OpenScope = struct { message: otlp.Message, scope: []const u8 };

    /// Starts an empty batch in `buffer`, for the program that `resource` describes, which
    /// `encode_resource` gave.
    pub fn init(batch: *Batch, buffer: []u8, resource: []const u8) error{NoSpaceLeft}!void {
        assert(buffer.len >= constants.batch_len_min);
        assert(buffer.len <= constants.batch_len_max);
        batch.* = .{ .writer = .init(buffer), .spans = 0, .resource_spans = undefined, .scope_spans = null };
        batch.resource_spans = try .begin(&batch.writer, constants.request_resource_spans);
        try batch.writer.write_all(resource);
    }

    /// Moves finished spans from the ring of `tracer` into the batch. Call it on one thread at a
    /// time for each tracer. A span that no batch of this length can hold drops, and
    /// `Tracer.dropped_spans` counts it.
    pub fn take(batch: *Batch, tracer: *Tracer) Taken {
        const consumer = &tracer.consumer;
        const storage = consumer.storage;
        if (storage.len == 0) return .all;
        const end = tracer.producer.index.load(.acquire);
        var index = consumer.index.load(.monotonic);
        // Each round takes `record_align` bytes or more, so this many rounds take each record.
        for (0..storage.len / constants.record_align + 1) |_| {
            if (index == end) break;
            const offset = index & (storage.len - 1);
            if (tracer_file.site_at(storage, offset) == null) {
                index +%= storage.len - offset;
                continue;
            }
            const header: *Header = @ptrCast(@alignCast(storage[offset..].ptr));
            assert(header.len >= @sizeOf(Header) and header.len <= storage.len - offset);
            batch.write(header) catch {
                if (batch.spans > 0) break;
                _ = consumer.dropped.fetchAdd(1, .monotonic);
            };
            index +%= header.len;
        }
        consumer.index.store(index, .release);
        return if (index == end) .all else .full;
    }

    /// Writes the span of `header`, or leaves the batch as it was when the span does not fit.
    fn write(batch: *Batch, header: *Header) otlp.Error!void {
        const writer = &batch.writer;
        const site = header.site.?;
        const position = writer.position;
        errdefer writer.position = position;
        const open = batch.scope_spans;
        const same_scope = if (open) |known| same(known.scope, site.scope) else false;
        const scope: OpenScope = if (same_scope) open.? else opened: {
            const message: otlp.Message = try .begin(writer, constants.resource_spans_scope_spans);
            try writer.write_all(site.scope);
            break :opened .{ .message = message, .scope = site.scope };
        };
        const span: otlp.Message = try .begin(writer, constants.scope_spans_spans);
        try site.write(writer, header);
        span.finish(writer);
        if (!same_scope) batch.close_scope(position);
        batch.scope_spans = scope;
        batch.spans += 1;
    }

    /// Fills the length of the open `ScopeSpans`, which ends at `position`.
    fn close_scope(batch: *Batch, position: usize) void {
        const open = batch.scope_spans orelse return;
        var before: codec.Writer = batch.writer;
        before.position = position;
        open.message.finish(&before);
    }

    /// The body to send, or null when the batch holds no span. Send it with HTTP POST to the path
    /// /v1/traces of a collector, with the header `content-type: application/x-protobuf`. When the
    /// request fails, the same bytes can go again.
    pub fn finish(batch: *Batch) ?[]const u8 {
        if (batch.spans == 0) return null;
        batch.close_scope(batch.writer.position);
        batch.resource_spans.finish(&batch.writer);
        return batch.writer.written();
    }
};

/// Whether two spans have the same scope. Most often the two slices are one.
fn same(first: []const u8, second: []const u8) bool {
    return first.ptr == second.ptr and first.len == second.len or std.mem.eql(u8, first, second);
}
