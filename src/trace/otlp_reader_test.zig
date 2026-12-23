//! A reader of OTLP's protobuf for the tests of `trace`, written apart from the encoder: it takes
//! each field by its number, and refuses a field, a wire type or a length that the encoder must not
//! write. tools/trace_ring_check.zig reads the batches of its threads with it.

const std = @import("std");
const testing = std.testing;

pub const Value = union(enum) { string: []const u8, boolean: bool, integer: i64, double: f64 };
pub const Attribute = struct { key: []const u8, value: Value };

const attributes_max = 16;
const spans_max = 256;

pub const Attributes = struct {
    items: [attributes_max]Attribute = undefined,
    len: usize = 0,

    fn add(attributes: *Attributes, bytes: []const u8) !void {
        if (attributes.len == attributes_max) return error.TestTooManyAttributes;
        attributes.items[attributes.len] = try read_attribute(bytes);
        attributes.len += 1;
    }

    /// The value of the one attribute `key`, or null when there is none.
    pub fn get(attributes: *const Attributes, key: []const u8) !?Value {
        var found: ?Value = null;
        for (attributes.items[0..attributes.len]) |attribute| {
            if (!std.mem.eql(u8, attribute.key, key)) continue;
            if (found != null) return error.TestKeyTwice;
            found = attribute.value;
        }
        return found;
    }
};

pub const Span = struct {
    scope: []const u8 = "",
    scope_version: []const u8 = "",
    trace_id: []const u8 = "",
    span_id: []const u8 = "",
    parent_id: []const u8 = "",
    name: []const u8 = "",
    kind: u64 = 0,
    start: u64 = 0,
    end: u64 = 0,
    flags: u32 = 0,
    status: u64 = 0,
    message: []const u8 = "",
    attributes: Attributes = .{},
};

pub const Request = struct {
    resource: Attributes = .{},
    spans: [spans_max]Span = undefined,
    len: usize = 0,
    /// The `ScopeSpans` messages.
    scopes: usize = 0,
};

/// The field numbers of `opentelemetry.proto` 1.x, written here apart from constants.zig.
const ScopeField = enum(u64) { name = 1, version = 2, _ };
const ScopeSpansField = enum(u64) { scope = 1, spans = 2, _ };
const ResourceSpansField = enum(u64) { resource = 1, scope_spans = 2, _ };
const key_value_fields = 2;
const KeyValueField = enum(u64) { key = 1, value = 2, _ };
const AnyValueField = enum(u64) { string = 1, boolean = 2, integer = 3, double = 4, _ };
const StatusField = enum(u64) { message = 2, code = 3, _ };
const SpanField = enum(u64) {
    trace_id = 1,
    span_id = 2,
    parent_span_id = 4,
    name = 5,
    kind = 6,
    start = 7,
    end = 8,
    attributes = 9,
    status = 15,
    flags = 16,
    _,
};

/// The first byte of each field: a wire type in 3 bits, below the number.
const wire_type_bits = 3;
const WireType = enum(u3) { varint = 0, fixed64 = 1, bytes = 2, fixed32 = 5, _ };
const varint_bits = 7;
const varint_more = 1 << varint_bits;
const varint_len_max = 10;

const Field = struct { number: u64, value: union(enum) { varint: u64, fixed64: u64, fixed32: u32, bytes: []const u8 } };

const Fields = struct {
    bytes: []const u8,

    fn take(fields: *Fields, len: usize) ![]const u8 {
        if (len > fields.bytes.len) return error.TestFieldPastEnd;
        defer fields.bytes = fields.bytes[len..];
        return fields.bytes[0..len];
    }

    fn varint(fields: *Fields) !u64 {
        var value: u64 = 0;
        for (0..varint_len_max) |index| {
            const byte = (try fields.take(1))[0];
            value |= @as(u64, byte & (varint_more - 1)) << @intCast(varint_bits * index);
            if (byte < varint_more) return value;
        }
        return error.TestVarintTooLong;
    }

    fn next(fields: *Fields) !?Field {
        if (fields.bytes.len == 0) return null;
        const tag = try fields.varint();
        return .{ .number = tag >> wire_type_bits, .value = switch (@as(WireType, @enumFromInt(tag & std.math.maxInt(u3)))) {
            .varint => .{ .varint = try fields.varint() },
            .fixed64 => .{ .fixed64 = std.mem.readInt(u64, (try fields.take(@sizeOf(u64)))[0..@sizeOf(u64)], .little) },
            .bytes => .{ .bytes = try fields.take(try fields.varint()) },
            .fixed32 => .{ .fixed32 = std.mem.readInt(u32, (try fields.take(@sizeOf(u32)))[0..@sizeOf(u32)], .little) },
            else => return error.TestWireType,
        } };
    }
};

fn string(bytes: []const u8) ![]const u8 {
    if (!std.unicode.utf8ValidateSlice(bytes)) return error.TestStringNotUtf8;
    return bytes;
}

fn read_attribute(bytes: []const u8) !Attribute {
    var attribute: Attribute = undefined;
    var fields: Fields = .{ .bytes = bytes };
    var seen: usize = 0;
    while (try fields.next()) |field| : (seen += 1) {
        switch (@as(KeyValueField, @enumFromInt(field.number))) {
            .key => attribute.key = try string(field.value.bytes),
            .value => attribute.value = try read_value(field.value.bytes),
            else => return error.TestUnknownField,
        }
    }
    try testing.expectEqual(key_value_fields, seen);
    return attribute;
}

fn read_value(bytes: []const u8) !Value {
    var fields: Fields = .{ .bytes = bytes };
    const field = (try fields.next()) orelse return error.TestNoValue;
    try testing.expectEqual(0, fields.bytes.len);
    return switch (@as(AnyValueField, @enumFromInt(field.number))) {
        .string => .{ .string = try string(field.value.bytes) },
        .boolean => .{ .boolean = field.value.varint == 1 },
        .integer => .{ .integer = @bitCast(field.value.varint) },
        .double => .{ .double = @bitCast(field.value.fixed64) },
        else => error.TestUnknownField,
    };
}

fn read_status(span: *Span, bytes: []const u8) !void {
    var fields: Fields = .{ .bytes = bytes };
    while (try fields.next()) |field| {
        switch (@as(StatusField, @enumFromInt(field.number))) {
            .message => span.message = try string(field.value.bytes),
            .code => span.status = field.value.varint,
            else => return error.TestUnknownField,
        }
    }
}

fn read_span(span: *Span, bytes: []const u8) !void {
    var fields: Fields = .{ .bytes = bytes };
    while (try fields.next()) |field| {
        switch (@as(SpanField, @enumFromInt(field.number))) {
            .trace_id => span.trace_id = field.value.bytes,
            .span_id => span.span_id = field.value.bytes,
            .parent_span_id => span.parent_id = field.value.bytes,
            .name => span.name = try string(field.value.bytes),
            .kind => span.kind = field.value.varint,
            .start => span.start = field.value.fixed64,
            .end => span.end = field.value.fixed64,
            .attributes => try span.attributes.add(field.value.bytes),
            .status => try read_status(span, field.value.bytes),
            .flags => span.flags = field.value.fixed32,
            else => return error.TestUnknownField,
        }
    }
}

fn read_scope_spans(request: *Request, bytes: []const u8) !void {
    var scope: Span = .{};
    var fields: Fields = .{ .bytes = bytes };
    request.scopes += 1;
    while (try fields.next()) |field| {
        switch (@as(ScopeSpansField, @enumFromInt(field.number))) {
            .scope => {
                var scope_fields: Fields = .{ .bytes = field.value.bytes };
                while (try scope_fields.next()) |scope_field| switch (@as(ScopeField, @enumFromInt(scope_field.number))) {
                    .name => scope.scope = try string(scope_field.value.bytes),
                    .version => scope.scope_version = try string(scope_field.value.bytes),
                    else => return error.TestUnknownField,
                };
            },
            .spans => {
                if (request.len == spans_max) return error.TestTooManySpans;
                const span = &request.spans[request.len];
                span.* = scope;
                try read_span(span, field.value.bytes);
                request.len += 1;
            },
            else => return error.TestUnknownField,
        }
    }
}

fn read_resource_spans(request: *Request, bytes: []const u8) !void {
    var fields: Fields = .{ .bytes = bytes };
    while (try fields.next()) |field| {
        switch (@as(ResourceSpansField, @enumFromInt(field.number))) {
            .resource => {
                var resource: Fields = .{ .bytes = field.value.bytes };
                while (try resource.next()) |attribute| {
                    if (attribute.number != 1) return error.TestUnknownField;
                    try request.resource.add(attribute.value.bytes);
                }
            },
            .scope_spans => try read_scope_spans(request, field.value.bytes),
            else => return error.TestUnknownField,
        }
    }
}

/// Reads the body of a request with one `ResourceSpans`.
pub fn read(request: *Request, body: []const u8) !void {
    request.* = .{};
    var fields: Fields = .{ .bytes = body };
    const field = (try fields.next()) orelse return error.TestNoResourceSpans;
    if (field.number != 1) return error.TestUnknownField;
    try testing.expectEqual(0, fields.bytes.len);
    try read_resource_spans(request, field.value.bytes);
}
