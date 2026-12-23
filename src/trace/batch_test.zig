//! The tests of a span from its start to the request that carries it: `Span`, the ring of `Tracer`
//! and `Batch`, through the reader of otlp_reader_test.zig.

const std = @import("std");
const testing = std.testing;
const trace = @import("trace.zig");
const tracer_file = @import("tracer.zig");
const reader = @import("otlp_reader_test.zig");

const constants = trace.constants;

const Serve = trace.Span(.{ .scope = .{ .name = "server", .version = "1.2" }, .name = "GET /orders/{id}", .kind = .server });
const Query = trace.Span(.{ .scope = .{ .name = "database" }, .name = "query", .kind = .client });
const Step = trace.Span(.{ .scope = .{ .name = "server", .version = "1.2" }, .name = "step" });

const random = "0123456789abcdefghijklmn";

const body_len_max = 16384;

/// A tracer, a batch and the request that a test reads.
const Fixture = struct {
    storage: [constants.storage_len_min]u8 align(constants.record_align),
    tracer: trace.Tracer,
    buffer: [body_len_max]u8,
    batch: trace.Batch,
    request: reader.Request,

    fn init(fixture: *Fixture, options: *const trace.Options) !void {
        fixture.tracer.init(&fixture.storage, random, options);
        try fixture.batch.init(&fixture.buffer, "");
    }

    /// The spans that the tracer holds, as a collector reads them.
    fn drain(fixture: *Fixture) ![]const reader.Span {
        try fixture.batch.init(&fixture.buffer, "");
        try testing.expectEqual(.all, fixture.batch.take(&fixture.tracer));
        const body = fixture.batch.finish() orelse return &.{};
        try reader.read(&fixture.request, body);
        return fixture.request.spans[0..fixture.request.len];
    }
};

test "a request and its query arrive with their IDs, times and scopes" {
    var fixture: Fixture = undefined;
    try fixture.init(&.{ .unix_offset = 1000 });
    const remote = try trace.Context.parse_traceparent("00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01");
    var serve: Serve = .start(&fixture.tracer, &remote, 5);
    var query: Query = .start(&fixture.tracer, &serve.context, 6);
    try testing.expect(serve.recording() and query.recording());
    query.end(&.{ .time = 8 }, .{});
    serve.end(&.{ .time = 9 }, .{});
    try testing.expect(!serve.recording());
    try testing.expect(!std.mem.eql(u8, &serve.context.span_id, &query.context.span_id));
    try testing.expect(!std.mem.eql(u8, &serve.context.span_id, &remote.span_id));
    const spans = try fixture.drain();
    try testing.expectEqual(2, spans.len);
    try testing.expectEqual(2, fixture.request.scopes);
    const first, const second = .{ &spans[0], &spans[1] };
    try testing.expectEqualStrings("query", first.name);
    try testing.expectEqualStrings("database", first.scope);
    try testing.expectEqualStrings("", first.scope_version);
    try testing.expectEqualSlices(u8, &remote.trace_id, first.trace_id);
    try testing.expectEqualSlices(u8, &query.context.span_id, first.span_id);
    try testing.expectEqualSlices(u8, &serve.context.span_id, first.parent_id);
    try testing.expectEqual(@intFromEnum(trace.Kind.client), first.kind);
    try testing.expectEqual(1006, first.start);
    try testing.expectEqual(1008, first.end);
    try testing.expectEqual(0x101, first.flags);
    try testing.expectEqualStrings("GET /orders/{id}", second.name);
    try testing.expectEqualStrings("server", second.scope);
    try testing.expectEqualStrings("1.2", second.scope_version);
    try testing.expectEqualSlices(u8, &remote.span_id, second.parent_id);
    try testing.expectEqual(@intFromEnum(trace.Kind.server), second.kind);
    // The parent of this span is in another program.
    try testing.expectEqual(0x301, second.flags);
}

test "a span of more than half the ring drops, at any place in the ring" {
    var fixture: Fixture = undefined;
    try fixture.init(&.{ .value_len_max = constants.storage_len_min });
    // The compiler knows a constant text, which takes no space in the ring.
    var text: []const u8 = &@as([constants.storage_len_min / 2]u8, @splat('a'));
    _ = &text;
    var span: Step = .start(&fixture.tracer, null, 1);
    span.end(&.{ .time = 2 }, .{ .text = text });
    try testing.expectEqual(1, fixture.tracer.dropped_spans());
    try testing.expectEqual(0, (try fixture.drain()).len);
}

test "a string of each length comes back whole, where its lengths take one byte and where they take two" {
    var fixture: Fixture = undefined;
    try fixture.init(&.{});
    const text: [2 << @bitSizeOf(u7)]u8 = @splat('a');
    for (0..text.len + 1) |len| {
        var span: Step = .start(&fixture.tracer, null, 1);
        span.end(&.{ .time = 2 }, .{ .text = text[0..len] });
        const spans = try fixture.drain();
        try testing.expectEqual(1, spans.len);
        try testing.expectEqualStrings(text[0..len], (try spans[0].attributes.get("text")).?.string);
    }
}

test "a span with no parent starts a trace of its own" {
    var fixture: Fixture = undefined;
    try fixture.init(&.{});
    var first: Step = .start(&fixture.tracer, null, 1);
    var second: Step = .start(&fixture.tracer, null, 2);
    try testing.expect(!std.mem.eql(u8, &first.context.trace_id, &second.context.trace_id));
    try testing.expect(!std.mem.eql(u8, &first.context.span_id, &second.context.span_id));
    first.end(&.{ .time = 3 }, .{});
    second.end(&.{ .time = 4 }, .{});
    const spans = try fixture.drain();
    // Two spans of one scope share a `ScopeSpans`.
    try testing.expectEqual(1, fixture.request.scopes);
    try testing.expectEqual(2, spans.len);
    try testing.expectEqualStrings("", spans[0].parent_id);
    // The sampled flag, the random flag, and a parent whose place is known.
    try testing.expectEqual(0x103, spans[0].flags);
}

const Method = enum { get, post };
const Code = enum(u16) { fine = 200, _ };

test "an attribute of each type arrives as OTLP's type" {
    var fixture: Fixture = undefined;
    try fixture.init(&.{});
    var large: u64 = std.math.maxInt(u64);
    var small: i64 = std.math.minInt(i64);
    var half: f32 = 0.5;
    var route: []const u8 = "/orders";
    var state: [5]u8 = "40001".*;
    var some: ?[]const u8 = "ana";
    var none: ?u32 = null;
    var method: Method = .post;
    var code: Code = @enumFromInt(299);
    var failure: anyerror = error.Timeout;
    var retried = true;
    _ = .{ &large, &small, &half, &route, &state, &some, &none, &method, &code, &failure, &retried };
    var step: Step = .start(&fixture.tracer, null, 1);
    step.end(&.{ .time = 2 }, .{
        .@"db.system.name" = "postgresql",
        .literal = 200,
        .large = large,
        .small = small,
        .half = half,
        .@"http.route" = route,
        .@"db.response.status_code" = &state,
        .array = state,
        .some = some,
        .none = none,
        .nothing = null,
        .method = method,
        .code = code,
        .@"error.type" = failure,
        .retried = retried,
    });
    const spans = try fixture.drain();
    const attributes = &spans[0].attributes;
    try testing.expectEqual(13, attributes.len);
    const strings = [_][2][]const u8{
        .{ "db.system.name", "postgresql" }, .{ "large", "18446744073709551615" },
        .{ "http.route", "/orders" },        .{ "db.response.status_code", "40001" },
        .{ "array", "40001" },               .{ "some", "ana" },
        .{ "method", "post" },               .{ "error.type", "Timeout" },
    };
    for (strings) |pair| try testing.expectEqualStrings(pair[1], (try attributes.get(pair[0])).?.string);
    try testing.expectEqual(200, (try attributes.get("literal")).?.integer);
    try testing.expectEqual(std.math.minInt(i64), (try attributes.get("small")).?.integer);
    try testing.expectEqual(299, (try attributes.get("code")).?.integer);
    try testing.expectEqual(0.5, (try attributes.get("half")).?.double);
    try testing.expectEqual(true, (try attributes.get("retried")).?.boolean);
    try testing.expectEqual(null, try attributes.get("none"));
    try testing.expectEqual(null, try attributes.get("nothing"));
}

test "a status, its message and a name of the running program" {
    var fixture: Fixture = undefined;
    try fixture.init(&.{});
    const long = "n" ** 300;
    const cases = [_]trace.End{
        .{ .time = 2, .status = .err, .message = "no \xff route", .name = "GET /a" },
        .{ .time = 2, .status = .ok, .message = "not for ok" },
        .{ .time = 2, .message = "not for unset" },
        .{ .time = 2, .status = .err, .name = long, .message = long },
    };
    for (&cases) |*how| {
        var step: Step = .start(&fixture.tracer, null, 1);
        step.end(how, .{ .after = @as([]const u8, "x") });
    }
    const spans = try fixture.drain();
    try testing.expectEqualStrings("GET /a", spans[0].name);
    try testing.expectEqual(2, spans[0].status);
    try testing.expectEqualStrings("no ? route", spans[0].message);
    try testing.expectEqual(1, spans[1].status);
    try testing.expectEqualStrings("", spans[1].message);
    try testing.expectEqualStrings("step", spans[1].name);
    try testing.expectEqual(0, spans[2].status);
    try testing.expectEqualStrings(long[0..constants.text_len_max], spans[3].name);
    try testing.expectEqualStrings(long[0..constants.text_len_max], spans[3].message);
    for (spans) |*span| try testing.expectEqualStrings("x", (try span.attributes.get("after")).?.string);
}

test "a string keeps value_len_max bytes, and never a part of a character" {
    var fixture: Fixture = undefined;
    try fixture.init(&.{ .value_len_max = 4 });
    var step: Step = .start(&fixture.tracer, null, 1);
    var values = [_][]const u8{ "abcdef", "abc\u{e9}", "abcd" };
    _ = &values;
    step.end(&.{ .time = 2 }, .{ .cut = values[0], .split = values[1], .whole = values[2] });
    const spans = try fixture.drain();
    try testing.expectEqualStrings("abcd", (try spans[0].attributes.get("cut")).?.string);
    try testing.expectEqualStrings("abc", (try spans[0].attributes.get("split")).?.string);
    try testing.expectEqualStrings("abcd", (try spans[0].attributes.get("whole")).?.string);
}

test "a clock that goes back gives a span of no length, and a second end nothing" {
    var fixture: Fixture = undefined;
    try fixture.init(&.{ .unix_offset = -3 });
    var step: Step = .start(&fixture.tracer, null, 10);
    step.end(&.{ .time = 9 }, .{});
    step.end(&.{ .time = 20 }, .{});
    const spans = try fixture.drain();
    try testing.expectEqual(1, spans.len);
    try testing.expectEqual(7, spans[0].start);
    try testing.expectEqual(7, spans[0].end);
}

test "a trace that is not sampled takes no space, and its children follow it" {
    var fixture: Fixture = undefined;
    try fixture.init(&.{ .sampling = .never });
    var serve: Serve = .start(&fixture.tracer, null, 1);
    var query: Query = .start(&fixture.tracer, &serve.context, 2);
    try testing.expect(!serve.recording() and !query.recording());
    try testing.expectEqualSlices(u8, &serve.context.trace_id, &query.context.trace_id);
    try testing.expect(query.context.is_valid() and !query.context.flags.sampled);
    query.end(&.{ .time = 3 }, .{});
    serve.end(&.{ .time = 4 }, .{});
    try testing.expectEqual(0, (try fixture.drain()).len);
    // A sampled parent decides for its children, whatever the tracer's own sampling.
    const remote = try trace.Context.parse_traceparent("00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01");
    try testing.expect(Serve.start(&fixture.tracer, &remote, 5).recording());
}

test "a tracer with no storage gives contexts and records nothing" {
    var tracer: trace.Tracer = undefined;
    tracer.init(&.{}, random, &.{});
    var step: Step = .start(&tracer, null, 1);
    try testing.expect(step.context.is_valid() and step.context.flags.sampled);
    try testing.expect(!step.recording());
    step.end(&.{ .time = 2 }, .{});
    var buffer: [constants.batch_len_min]u8 = undefined;
    var batch: trace.Batch = undefined;
    try batch.init(&buffer, "");
    try testing.expectEqual(.all, batch.take(&tracer));
    try testing.expectEqual(null, batch.finish());
    try testing.expectEqual(0, tracer.dropped_spans());
}

test "a full ring drops the new spans and counts them, and takes spans again after a drain" {
    var fixture: Fixture = undefined;
    try fixture.init(&.{});
    const len = @sizeOf(tracer_file.Header);
    const spans_held = constants.storage_len_min / len;
    const more = 5;
    // Each pass leaves the ring at another offset, so records meet the end of the storage.
    for (1..8) |pass| {
        for (0..spans_held + more) |index| {
            var step: Step = .start(&fixture.tracer, null, index);
            step.end(&.{ .time = index }, .{});
        }
        var taken: usize = 0;
        try fixture.batch.init(&fixture.buffer, "");
        try testing.expectEqual(.all, fixture.batch.take(&fixture.tracer));
        try reader.read(&fixture.request, fixture.batch.finish().?);
        for (fixture.request.spans[0..fixture.request.len], 0..) |*span, index| {
            try testing.expectEqual(index, span.start);
            taken += 1;
        }
        try testing.expect(taken == spans_held or taken == spans_held - 1);
        const dropped = pass * (spans_held + more) - (fixture.tracer.dropped_spans());
        try testing.expect(dropped <= pass * spans_held and dropped >= pass * (spans_held - 1));
    }
}

test "a batch that is full keeps its spans, and the next one takes the rest" {
    var fixture: Fixture = undefined;
    try fixture.init(&.{});
    const text: []const u8 = "t" ** 100;
    const count = 20;
    for (0..count) |index| {
        // Each span changes the scope, so a span that does not fit leaves a scope open.
        if (index % 2 == 0) {
            var step: Step = .start(&fixture.tracer, null, index);
            step.end(&.{ .time = index }, .{ .text = text });
        } else {
            var query: Query = .start(&fixture.tracer, null, index);
            query.end(&.{ .time = index }, .{ .text = text });
        }
    }
    var next: u64 = 0;
    for (0..count) |_| {
        try fixture.batch.init(fixture.buffer[0..constants.batch_len_min], "");
        const taken = fixture.batch.take(&fixture.tracer);
        const body = fixture.batch.finish().?;
        try reader.read(&fixture.request, body);
        try testing.expectEqual(fixture.batch.spans, fixture.request.len);
        for (fixture.request.spans[0..fixture.request.len]) |*span| {
            try testing.expectEqual(next, span.start);
            try testing.expectEqualStrings(if (next % 2 == 0) "server" else "database", span.scope);
            next += 1;
        }
        if (taken == .all) break;
    } else return error.TestBatchesDoNotEnd;
    try testing.expectEqual(count, next);
    try testing.expectEqual(0, fixture.tracer.dropped_spans());
}

test "a span that no ring or no batch can hold drops and counts" {
    var storage: [4 * constants.storage_len_min]u8 align(constants.record_align) = undefined;
    var tracer: trace.Tracer = undefined;
    tracer.init(&storage, random, &.{ .value_len_max = std.math.maxInt(u32) });
    const texts = [_][]const u8{ "t" ** (3 * constants.storage_len_min), "t" ** constants.batch_len_min, "fits" };
    for (texts) |text| {
        var step: Step = .start(&tracer, null, 1);
        step.end(&.{ .time = 2 }, .{ .text = text });
    }
    // The first is longer than half the ring.
    try testing.expectEqual(1, tracer.dropped_spans());
    var buffer: [constants.batch_len_min]u8 = undefined;
    var batch: trace.Batch = undefined;
    try batch.init(&buffer, "");
    try testing.expectEqual(.all, batch.take(&tracer));
    try testing.expectEqual(2, tracer.dropped_spans());
    var request: reader.Request = undefined;
    try reader.read(&request, batch.finish().?);
    try testing.expectEqual(1, request.len);
    try testing.expectEqualStrings("fits", (try request.spans[0].attributes.get("text")).?.string);
}

test "a batch takes the spans of several tracers, for one resource" {
    var resource_buffer: [256]u8 = undefined;
    var instance: []const u8 = "host-7";
    _ = &instance;
    const resource = try trace.encode_resource(&resource_buffer, .{ .@"service.name" = "orders", .@"service.instance.id" = instance });
    var fixtures: [2]Fixture = undefined;
    for (&fixtures) |*fixture| {
        try fixture.init(&.{});
        var step: Step = .start(&fixture.tracer, null, 1);
        step.end(&.{ .time = 2 }, .{});
    }
    const batch = &fixtures[0].batch;
    try batch.init(&fixtures[0].buffer, resource);
    for (&fixtures) |*fixture| try testing.expectEqual(.all, batch.take(&fixture.tracer));
    const request = &fixtures[0].request;
    try reader.read(request, batch.finish().?);
    try testing.expectEqual(2, request.len);
    try testing.expectEqual(1, request.scopes);
    try testing.expectEqualStrings("orders", (try request.resource.get("service.name")).?.string);
    try testing.expectEqualStrings("host-7", (try request.resource.get("service.instance.id")).?.string);
}

test "a resource refuses a short buffer and a string that is not UTF-8" {
    var buffer: [16]u8 = undefined;
    var stray: []const u8 = "\xff";
    var long: []const u8 = "a name that is too long";
    _ = .{ &stray, &long };
    try testing.expectError(error.InvalidUtf8, trace.encode_resource(&buffer, .{ .a = stray }));
    try testing.expectError(error.NoSpaceLeft, trace.encode_resource(&buffer, .{ .a = long }));
    var batch: trace.Batch = undefined;
    var batch_buffer: [constants.batch_len_min]u8 = undefined;
    try testing.expectError(error.NoSpaceLeft, batch.init(&batch_buffer, &@as([constants.batch_len_min]u8, @splat(0))));
}
