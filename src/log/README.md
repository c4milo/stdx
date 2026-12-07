# stdx.log

`stdx.log` writes the records of a structured log: a level, a message and fields, in logfmt
([decision 91](../../docs/decisions.md)). It reads no clock, makes no syscall and allocates nothing.
Each record is one line, which the caller gives to its own sink.

## Use

```zig
/// The program's logger: records in logfmt, at `info` and the levels more severe.
const Logger = stdx.log.Logger(.{ .format = .logfmt, .level = .info });
```

```zig
/// Writes the record of a request that the worker `worker_index` served at `now` into `output`,
/// and returns it. Each record of `worker` repeats the prefix of `root` and the field `worker`.
fn served_record(root: *const Logger, worker_index: u32, now: stdx.log.Time, path: []const u8, output: []u8) ![]const u8 {
    var worker: Logger = undefined;
    try worker.init_with(root, .{ .worker = worker_index });
    return worker.format(.info, output, &.{ .time = now }, "served", .{ .status = 200, .path = path });
}
```

With `root.init(&.{ .prefix = "api" })`, worker 3, the time 2026-12-06T17:04:05.123Z and the path
"/a b", the record is this line and its line feed:

```text
time=2026-12-06T17:04:05.123Z level=info prefix=api msg=served worker=3 status=200 path="/a b"
```

Each example is an excerpt of [`tools/consumer/main.zig`](../../tools/consumer/main.zig), a program
that `zig build test` builds against this tree and runs.

## What it holds

- `Logger(config)`: a type for each comptime `Config`. `Config.format` is the format of each
  record, and `Config.level` is the least severe level that the binary keeps. A call below it
  compiles to nothing, as a `std.log` call below `std.options.log_level` does.
- `Logger.init` copies an `Options`: the level that the logger writes at run time, the prefix,
  and `value_len_max`. The logger keeps no pointer to the options.
- `Logger.init_with` copies a parent logger, and encodes its fields once. Each record of the child
  copies their bytes.
- `Logger.format` writes one record into a slice that the caller owns, and returns it. It returns
  an empty slice for a level that is off, and `error.NoSpaceLeft` when the record does not fit.
- `Stamp`: a `Time` from the caller's clock, and the location of the call from `@src()`. The
  `caller` pair writes its last directory and its file, a colon and the line, as `sub/inner.zig:42`.
  A stamp of `.{}` writes neither.
- `Level`: `err`, `warn`, `info` and `debug`, as `std.log` has them.
- `Hex`: bytes that a field writes as hex digits.

A field's value is a bool, an integer of at most 64 bits, a `json.Decimal`, an enum, an error, a
string, a `Hex`, or an optional of one of these. A float, a pointer, a struct or a union is a
compile error, and so is a field name outside the grammar of decision 91. The message is comptime.
A message that holds a control character, or that is not UTF-8, is a compile error too.

A record writes its own pairs in this order: `time`, `level`, `caller`, `prefix` and `msg`. The
fields of `init_with`, then the fields of the call, follow. An empty message writes no `msg`. The
empty string goes out as `name=`, null as the bare `null`, and the string "null" quoted. Each
record holds the bytes of Charm's `log` v2.0.1 for the same call, but where a rule of stdx differs
([decision 94](../../docs/decisions.md)).

Later steps of design §8 add the masks of a field that holds personal data
([decision 92](../../docs/decisions.md)), and the capture into a ring, which formats each record on
another thread. They also add the JSON and text formats, the adapter to `std.log`, and four features
of Charm's `log` ([decision 93](../../docs/decisions.md)): its text layout, a time layout, a level
change at run time, and a record with no level.

## Values from the network

A value can come from a peer, so no value changes the shape of its record:

- Each record holds one line feed, its last byte.
- No C0 or C1 control character and no DEL goes out raw. Each goes out as an escape.
- Each byte outside a UTF-8 character goes out as `\ufffd`, the escape of U+FFFD, and does not
  refuse the record.
- A string longer than `Options.value_len_max` bytes is cut at the start of a character, and ends
  with `...`.

A reader turns each escape back into its character. So a record keeps each value but the bytes
that a cut takes away, and each byte outside a character reads back as U+FFFD.

## Limits

Each limit is a constant of `stdx.log.constants`.

| Constant | Bytes | What it bounds |
|---|---|---|
| `prefix_len_max` | 32 | A logger's prefix |
| `context_len_max` | 512 | The fields of `init_with`, encoded |
| `record_len_max` | 4,096 | The largest `value_len_max` |
| `value_len_max_default` | 1,024 | The default of `Options.value_len_max` |
