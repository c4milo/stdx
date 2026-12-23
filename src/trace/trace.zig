//! `trace` records what a program does as OpenTelemetry spans, and writes them as OTLP requests
//! (decision 100).
//!
//! A thread that makes spans has a `Tracer`. `Span(...).start` starts a span, and `end` copies it
//! into the tracer's ring as raw values: it encodes nothing, takes no lock and makes no syscall.
//! Later, on any thread, a `Batch` takes the spans of each tracer and encodes them as the body of
//! one request, which the program sends to its collector.
//!
//! `trace` reads no clock and no random source, and sends nothing: the program gives the times and
//! the random bytes, and it owns the connection.

pub const constants = @import("constants.zig");
const attribute = @import("attribute.zig");
const batch_file = @import("batch.zig");
const context_file = @import("context.zig");
const otlp = @import("otlp.zig");
const span_file = @import("span.zig");
const tracer_file = @import("tracer.zig");

pub const Tracer = tracer_file.Tracer;
pub const Options = tracer_file.Options;
pub const Sampling = tracer_file.Sampling;
pub const Span = span_file.Span;
pub const Config = span_file.Config;
pub const Scope = span_file.Scope;
pub const Kind = span_file.Kind;
pub const End = span_file.End;
pub const Status = tracer_file.Status;
pub const Context = context_file.Context;
pub const Flags = context_file.Flags;
pub const TraceparentError = context_file.TraceparentError;
pub const Batch = batch_file.Batch;
pub const Taken = batch_file.Taken;
pub const encode_resource = batch_file.encode_resource;
pub const ResourceError = batch_file.ResourceError;

test {
    _ = attribute;
    _ = context_file;
    _ = otlp;
    _ = span_file;
    _ = tracer_file;
    _ = @import("batch_test.zig");
    _ = @import("trace_fuzz_test.zig");
}
