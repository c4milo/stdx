//! `Span`: one operation of a program, with its start, its end and its attributes. The program
//! keeps the span where it keeps the state of the operation: on the stack, or in the state of a
//! request. `end` copies the span and its attributes into the tracer's ring, in one record.

const std = @import("std");
const assert = std.debug.assert;
const codec = @import("codec");
const attribute = @import("attribute.zig");
const constants = @import("constants.zig");
const context_file = @import("context.zig");
const otlp = @import("otlp.zig");
const tracer_file = @import("tracer.zig");

const Context = context_file.Context;
const Tracer = tracer_file.Tracer;
const Header = tracer_file.Header;
const Site = tracer_file.Site;

/// The library or the part of a program that makes a span: OpenTelemetry's instrumentation scope.
pub const Scope = struct {
    name: []const u8,
    version: []const u8 = "",
};

/// The side of a call that a span is, with the numbers of OTLP's `SpanKind`.
pub const Kind = enum(u8) {
    /// Work inside the program.
    internal = 1,
    /// The answer to a request from another program.
    server = 2,
    /// A request to another program.
    client = 3,
    /// A message sent, which another program reads later.
    producer = 4,
    /// The work on a message that a producer sent.
    consumer = 5,
};

/// What each span of one type has in common.
pub const Config = struct {
    scope: Scope,
    /// The name of the operation, of few different values: "GET /orders/{id}", and not
    /// "GET /orders/7".
    name: []const u8,
    kind: Kind = .internal,
};

/// How a span ends.
pub const End = struct {
    /// Nanoseconds, by the clock of the start.
    time: u64,
    status: tracer_file.Status = .unset,
    /// What went wrong, for a person. OTLP reads it with `.err` alone.
    message: []const u8 = "",
    /// A name in place of the type's, where only the running program knows it.
    name: []const u8 = "",
};

/// The type of the spans of `config`.
pub fn Span(comptime config: Config) type {
    comptime check(config);
    return struct {
        const Self = @This();

        /// The tracer that takes the span, or null when nothing records it.
        tracer: ?*Tracer,
        /// What a child of this span needs, in this program or in another one.
        context: Context,
        parent_id: [constants.span_id_len]u8,
        parent_remote: bool,
        started: u64,

        /// Starts a span at `time`, in nanoseconds. With no parent, it starts a new trace. Start
        /// and end a span on the thread of its tracer.
        pub inline fn start(tracer: *Tracer, parent: ?*const Context, time: u64) Self {
            const context = tracer.new_context(parent);
            return .{
                .tracer = if (context.flags.sampled and tracer.records()) tracer else null,
                .context = context,
                .parent_id = if (parent) |known| known.span_id else @splat(0),
                .parent_remote = if (parent) |known| known.remote else false,
                .started = time,
            };
        }

        /// Whether `end` will record the span. Where it will not, a program can leave out the work
        /// that only the attributes need, and the read of the clock.
        pub inline fn recording(span: *const Self) bool {
            return span.tracer != null;
        }

        /// Ends the span. `attributes` is a struct literal, whose fields become the attributes: a
        /// bool, an integer, a float, a string, an enum, an error, or an optional of one. A null
        /// writes no attribute. `end` copies the strings. A second call does nothing.
        pub inline fn end(span: *Self, how: *const End, attributes: anytype) void {
            const tracer = span.tracer orelse return;
            span.tracer = null;
            copy_into_ring(config, tracer, span, how, &attributes);
        }
    };
}

/// Copies the span of `config` and its attributes into the ring of `tracer`, or drops it when the ring
/// is full.
fn copy_into_ring(comptime config: Config, tracer: *Tracer, span: *const Span(config), how: *const End, attributes: anytype) void {
    const Attributes = @TypeOf(attributes.*);
    const Struct = attribute.Captured(Attributes);
    const name = how.name[0..@min(how.name.len, constants.text_len_max)];
    const message = how.message[0..@min(how.message.len, constants.text_len_max)];
    const value_len_max = tracer.producer.options.value_len_max;
    const strings_len = attribute.strings_len(attributes, value_len_max);
    const bytes_start = @sizeOf(Header) + @sizeOf(Struct);
    const len = std.mem.alignForward(usize, bytes_start + strings_len + name.len + message.len, constants.record_align);
    const reserved = tracer.reserve(len) orelse return;
    const started = tracer.unix_time(span.started);
    reserved.header().* = .{
        .site = &Sites(config, Attributes).site,
        .trace_id = span.context.trace_id,
        .span_id = span.context.span_id,
        .parent_id = span.parent_id,
        .start = started,
        // A clock that went back gives a span of no length (trace.proto, end_time_unix_nano).
        .end = @max(started, tracer.unix_time(how.time)),
        .len = @intCast(len),
        .name_len = @intCast(name.len),
        .message_len = @intCast(message.len),
        .flags = span.context.flags,
        .status = how.status,
        .parent_remote = span.parent_remote,
    };
    const captured: *Struct = @ptrCast(@alignCast(reserved.bytes[@sizeOf(Header)..].ptr));
    // Most strings are short, and the writer copies such a string with no call.
    var strings: codec.Writer = .init(reserved.bytes[bytes_start..]);
    if (name.len + message.len > 0) {
        strings.write_all_short(name) catch unreachable;
        strings.write_all_short(message) catch unreachable;
    }
    attribute.capture(Attributes, captured, &strings, attributes, value_len_max);
    assert(strings.position == strings_len + name.len + message.len);
    tracer.commit(&reserved);
}

fn check(comptime config: Config) void {
    if (config.name.len == 0) @compileError("decision 100: a span needs a name");
    if (config.scope.name.len == 0) @compileError("decision 100: a scope needs a name");
    for ([_][]const u8{ config.name, config.scope.name, config.scope.version }) |text| {
        if (!std.unicode.utf8ValidateSlice(text)) @compileError("decision 100: a name that is not UTF-8");
    }
}

/// The site of the spans of `config` with attributes of one type.
fn Sites(comptime config: Config, comptime Attributes: type) type {
    return struct {
        const site: Site = .{ .scope = &encoded_scope(config.scope), .write = write };

        const Struct = attribute.Captured(Attributes);

        /// The fields that each span of the type repeats.
        const name = otlp.encoded_bytes(constants.span_name, config.name);
        const fixed = otlp.tag(constants.span_kind, .varint).* ++ [1]u8{@intFromEnum(config.kind)} ++
            attribute.encoded_comptime(Attributes, constants.span_attributes)[0..].*;

        fn write(writer: *codec.Writer, header: *Header) otlp.Error!void {
            const record: [*]align(constants.record_align) u8 = @ptrCast(header);
            const captured: *const Struct = @ptrCast(@alignCast(record + @sizeOf(Header)));
            const bytes = record[@sizeOf(Header) + @sizeOf(Struct) .. header.len];
            const own_name = bytes[0..header.name_len];
            const message = bytes[header.name_len..][0..header.message_len];
            // The strings end before the bytes that align the next record.
            const strings = bytes[own_name.len + message.len ..];
            try write_ids(writer, header);
            if (own_name.len > 0) {
                try otlp.write_bytes(writer, constants.span_name, attribute.make_utf8(own_name));
            } else {
                try otlp.write_array(writer, comptime name);
            }
            try otlp.write_array(writer, comptime fixed);
            try attribute.write_captured(writer, constants.span_attributes, captured, strings);
            try write_status(writer, header.status, attribute.make_utf8(message));
        }
    };
}

/// The `InstrumentationScope` of `scope`, as a field of `ScopeSpans`.
fn encoded_scope(comptime scope: Scope) [scope_len(scope)]u8 {
    comptime {
        @setEvalBranchQuota(constants.comptime_quota);
        var encoded: [scope_len(scope)]u8 = undefined;
        var writer: codec.Writer = .init(&encoded);
        otlp.write_bytes(&writer, constants.scope_spans_scope, &scope_fields(scope)) catch unreachable;
        assert(writer.position == encoded.len);
        return encoded;
    }
}

fn scope_len(comptime scope: Scope) usize {
    const len = scope_fields(scope).len;
    return otlp.tag(constants.scope_spans_scope, .bytes).len + otlp.varint_len(len) + len;
}

fn scope_fields(comptime scope: Scope) [scope_fields_len(scope)]u8 {
    const name = otlp.encoded_bytes(constants.scope_name, scope.name);
    return if (scope.version.len == 0) name else name ++ otlp.encoded_bytes(constants.scope_version, scope.version);
}

fn scope_fields_len(comptime scope: Scope) usize {
    const name_len = otlp.encoded_bytes(constants.scope_name, scope.name).len;
    return if (scope.version.len == 0) name_len else name_len + otlp.encoded_bytes(constants.scope_version, scope.version).len;
}

/// Writes the fields of a fixed length: the IDs, the times and the flags.
fn write_ids(writer: *codec.Writer, header: *const Header) otlp.Error!void {
    const remote: u32 = if (header.parent_remote) constants.flag_is_remote else 0;
    const flags: u8 = @bitCast(header.flags);
    try otlp.write_array(writer, bytes_field(constants.span_trace_id, header.trace_id) ++
        bytes_field(constants.span_span_id, header.span_id) ++
        fixed_field(constants.span_start_time, header.start) ++
        fixed_field(constants.span_end_time, header.end) ++
        fixed_field(constants.span_flags, constants.flag_has_is_remote | remote | flags));
    const no_parent: u64 = 0;
    if (@as(u64, @bitCast(header.parent_id)) != no_parent) {
        try otlp.write_array(writer, bytes_field(constants.span_parent_span_id, header.parent_id));
    }
}

/// A `bytes` field of an ID, whose length fits one byte.
inline fn bytes_field(comptime number: u32, id: anytype) [otlp.tag(number, .bytes).len + 1 + id.len]u8 {
    return otlp.tag(number, .bytes).* ++ [1]u8{id.len} ++ id;
}

/// A field of a fixed number, least significant byte first.
inline fn fixed_field(comptime number: u32, value: anytype) [otlp.fixed_tag(number, @TypeOf(value)).len + @sizeOf(@TypeOf(value))]u8 {
    const bytes: [@sizeOf(@TypeOf(value))]u8 = @bitCast(std.mem.nativeToLittle(@TypeOf(value), value));
    return otlp.fixed_tag(number, @TypeOf(value)).* ++ bytes;
}

/// Writes the `Status` message, or nothing for `.unset`, its default (trace.proto, Status).
fn write_status(writer: *codec.Writer, status: tracer_file.Status, message: []const u8) otlp.Error!void {
    if (status == .unset) return;
    const status_message: otlp.Message = try .begin(writer, constants.span_status);
    if (status == .err and message.len > 0) try otlp.write_bytes(writer, constants.status_message, message);
    try writer.write_all_short(otlp.tag(constants.status_code, .varint));
    try writer.write_octet(@intFromEnum(status));
    status_message.finish(writer);
}
