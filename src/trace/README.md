# trace

`trace` records what a program does, so that you can see later where the time of a request went. It
writes the format of [OpenTelemetry](https://opentelemetry.io), which most tracing tools read.

- A **span** is one operation, such as a request or a query. It has a name, a start, an end and
  attributes.
- A **trace** is all the spans of one request, in each program that the request reached.
- A **collector** is the program or the service that takes the spans, stores them and shows them.

`trace` is for the hot path of a server. The end of a span copies its values into memory that you
give, and encodes nothing. Another thread encodes the spans later. `trace` takes no lock, uses no
heap, and makes no syscall. It reads no clock and no random source, and it sends nothing: your
program gives the times and sends the bytes.

## Record a span

Declare one type for each operation:

```zig
const Request = trace.Span(.{ .scope = .{ .name = "shop" }, .name = "GET /orders/{id}", .kind = .server });
const Query = trace.Span(.{ .scope = .{ .name = "shop" }, .name = "SELECT orders", .kind = .client });
```

The scope is the library or the part of the program that makes the span. Give a name that has few
different values: `GET /orders/{id}`, and not `GET /orders/7`.

Each thread that makes spans has a `Tracer`, with a ring in storage that you own:

```zig
var storage: [64 * 1024]u8 align(trace.constants.record_align) = undefined;
var tracer: trace.Tracer = undefined;
```

Start the tracer with random bytes, one set for each tracer, from the system's random source:

```zig
    var random: [trace.constants.random_len]u8 = undefined;
    io.random(&random);
    const unix_offset = std.Io.Clock.real.now(io).nanoseconds - std.Io.Clock.awake.now(io).nanoseconds;
    tracer.init(&storage, &random, &.{ .sampling = .always, .unix_offset = @intCast(unix_offset) });
```

The times of a span are nanoseconds, from a clock that you choose. On Linux,
[`stdx.platform.Clock`](../platform/README.md#read-the-clock) reads one with no system call. `unix_offset` is what the tracer
adds to them to make them times since 1970. A clock that does not go back is better for durations,
but it can stop while the computer sleeps. Then call `set_unix_offset` with the new difference.

Start and end the spans:

```zig
    var request: Request = .start(&tracer, if (parent) |*known| known else null, now(io));

    var query: Query = .start(&tracer, &request.context, now(io));
    const rows: u32 = 1;
    query.end(&.{ .time = now(io) }, .{ .@"db.system.name" = "postgresql", .@"db.response.returned_rows" = rows });
```

The second argument of `start` is the context of the parent span, or null for a new trace. The
attributes are the fields of a struct literal: a bool, a number, a string, an enum, an error, or an
optional of one of these. A null writes no attribute. The compiler encodes each attribute whose
value it knows, so such an attribute costs the span nothing.

`end` takes a status too. Give `.status = .err` and a `message` when the operation fails.

A span is plain data. Keep it on the stack, or in the state of a request that waits. Use it on the
thread of its tracer.

## Join the traces of other programs

A program gives its trace to another one in the header `traceparent` of
[W3C Trace Context](https://www.w3.org/TR/trace-context/). Read it from a request that arrives, and
write it into each call that you make:

```zig
    const parent: ?trace.Context = if (traceparent) |text| trace.Context.parse_traceparent(text) catch null else null;
    const header = request.context.write_traceparent();
```

The client decides whether the trace is recorded. If strangers can reach your program, start a new
trace in place of theirs. If a request has the header `tracestate`, copy that header into your calls
as it is.

## Send the spans

What the program is goes into each request to the collector. Encode it once:

```zig
    const resource = try trace.encode_resource(&resource_buffer, .{ .@"service.name" = "shop" });
```

Then, on any thread, take the spans that ended:

```zig
fn export_spans(resource: []const u8) !?[]const u8 {
    var batch: trace.Batch = undefined;
    try batch.init(&body, resource);
    _ = batch.take(&tracer);
    return batch.finish();
}
```

One batch can take the spans of many tracers. `take` gives `.full` when the batch has no space for
the next span. Then send the batch, and start another. `finish` gives null when no span ended.

The result is the body of one request of OTLP, the protocol of OpenTelemetry, in protobuf. Send it
with `POST` to the path `/v1/traces` of the collector, by default on port 4318, with the header
`Content-Type: application/x-protobuf`. `stdx.compress.gzip` can make it smaller: add
`Content-Encoding: gzip`.

## Choose what to record

| Option | Default | What it does |
| --- | --- | --- |
| `sampling` | `.always` | Which new traces are recorded: `.always`, `.never` or `.one_in(n)`. A span with a parent follows its parent. |
| `unix_offset` | 0 | What the tracer adds to each time. |
| `value_len_max` | 1,024 | The bytes of a string that the program computes. A longer one is cut. |

- `set_sampling` changes the sampling while the program runs.
- A tracer with empty storage records nothing. Its spans still have a context, so a library can
  always take a tracer.
- `recording` tells whether `end` will record the span. Where it is false, you can leave out the
  work that only the attributes need.
- When the ring is full, new spans drop, and the program does not wait. `dropped_spans` counts them.

## Keep the whole trace when a span fails

Storage often costs more than all else here. You can store each trace that has an error, with all
its spans, and few or none of the others.

A program can not decide that alone. A span can fail in one program after another program ended its
part of the trace. OpenTelemetry's collector receives the spans of each program, so it can decide
for the whole trace, before the trace reaches your storage:

1. Leave `sampling` at `.always` in each program.
2. Send the spans to a collector that you run. Use its contrib build, which has the processor
   `tail_sampling`.
3. Give the collector this configuration, and name `tail_sampling` in its pipeline of traces:

```yaml
processors:
  tail_sampling:
    # How long the collector waits for the spans of a trace, from its first span.
    decision_wait: 10s
    # The traces that it holds in memory while it waits.
    num_traces: 50000
    policies:
      - name: errors
        type: status_code
        status_code: { status_codes: [ERROR] }
```

- To store a part of the good traces too, add a policy of the type `probabilistic`.
- The collector holds each trace in memory for `decision_wait`. A trace that takes longer is decided
  without its last spans, so make it longer than your slowest request.
- With several collectors, send all spans of one trace to the same one.

## Speed

`zig build bench-trace` measured one span on GitHub's hosted runners, in nanoseconds. Each number is
the median of three jobs:

| Work | Neoverse N2 | EPYC 9V74 |
| --- | --- | --- |
| A span of a trace that is not sampled | 4.8 | 3.8 |
| A child span | 11.3 | 9.0 |
| A child span with 4 attributes | 17.1 | 14.7 |
| That span and its two reads of the clock, with libc | 84.2 | 64.7 |
| The two reads of the clock alone, with libc | 72.7 | 59.2 |
| The two reads of the clock alone, without libc | 472.5 | 59.4 |

The clock costs more than the span, so:

- When one operation ends and the next one starts, read the clock once and give both spans that
  time.
- On arm64 Linux, a program without libc makes a system call for each read of the clock through the
  standard library of Zig 0.16. Read [`stdx.platform.Clock`](../platform/README.md#read-the-clock)
  there, which makes none.

The spans of the benchmark follow one another, and their memory is in the cache. A span between
other work can cost more.

The chart is the latest release's. [`docs/benchmarks.md`](../../docs/benchmarks.md#trace) says how
to read it and run the benchmark again.

![What one span of stdx's trace costs, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/trace-aarch64.svg)

<details>
<summary>x86-64: the CPU model of the release's job</summary>

![What one span of stdx's trace costs, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/trace-x86_64.svg)

</details>

The thread that sends the spans encodes one with 4 attributes in 65.9 ns on the Neoverse N2.
[Design §8 step 65](../../docs/design.md) names the ten jobs, of five CPU models, and their ranges.

## Limits

- One thread makes the spans of a tracer, and one thread at a time takes them.
- The storage of a tracer is a power of two, and 4,096 bytes or more. A span takes 72 bytes, and
  the bytes of its attributes.
- A span has 128 attributes at most. A name or a message that the program computes keeps 255 bytes.
- The buffer of a batch has 4,096 bytes or more.
- An integer above the greatest `i64` goes out as a string of digits.
- A byte that is not UTF-8 becomes `?`, because a collector may refuse the whole request for it.
- There are no span events and no links. For events, write a record with [`log`](../log/README.md),
  and give it the trace ID as `stdx.log.Hex{ .bytes = &span.context.trace_id }`.
