# stdx.log

`stdx.log` writes structured logs. Each record is one line of `name=value` pairs, in logfmt:

```text
time=2026-12-06T17:04:05.123Z level=info prefix=api msg=served worker=3 status=200 path="/a b"
```

A logger can also write each record as one JSON object, as one text of a JSON text sequence, or as
text for people, in the colors of a terminal:

![A terminal in which a server writes five text records of log, in the styles of .ansi256](https://raw.githubusercontent.com/c4milo/stdx/charts/media/log.gif)

- **No heap, no clock, and no I/O of its own.** A logger writes each record into the buffer of
  the `std.Io.Writer` that you give it, and you give it the time. Your writer sends the records to
  your sink: a file, a socket or a pipe.
- **A level that the build turns off costs nothing.** A call below `Config.level` compiles to
  nothing, as a `std.log` call below `std.options.log_level` does.
- **The hot path formats nothing.** A call can copy the values of its record into a ring. Another
  thread then formats the records and writes them to your sink ([Hot paths](#hot-paths)).
- **No value can forge a record.** A value from the network cannot start a record of its own, and
  cannot send a control sequence to a terminal.
- **Masks for personal data.** A field that `Config.masks` names goes out as `[redacted]`, or as a
  keyed hash that links records but hides the value.
- **The messages of `std.log` too.** An adapter turns each message of `std.log`, from each library
  that the program links, into a record.

Each example on this page is an excerpt of [`examples/server.zig`](examples/server.zig), except
the adapter's, which is an excerpt of
[`tools/consumer/std_log.zig`](../../tools/consumer/std_log.zig). Their tests require each record
that this page shows, and `zig build readme-check` runs them. The tests of
[`examples/demo.zig`](examples/demo.zig) require the bytes of each record that a picture shows.

## Quick start

Add stdx to your `build.zig`, as [the README of stdx](../../README.md) shows. Then declare a logger
type. Its `Config` is comptime: the format, and the least severe level that the binary keeps.

```zig
/// The program's logger: records in logfmt, at `info` and the levels more severe.
const Logger = stdx.log.Logger(.{ .format = .logfmt, .level = .info });
```

Start a logger with `init`, and give it a writer. Then write each record with the call of its
level, as `info`:

```zig
fn run_server(out: *std.Io.Writer, port: u16) !void {
    var logger: Logger = undefined;
    logger.init(.{ .writer = out }, &.{});
    logger.info(&.{}, "server started", .{ .port = port });
    // The server's work, which logs through `logger`.
    logger.info(&.{}, "server stopped", .{});
    try out.flush();
}
```

`out` is the writer of a file or of stderr. With the port 8080, it gets these records:

```text
level=info msg="server started" port=8080
level=info msg="server stopped"
```

- `init` takes the logger's writer, or its ring ([Capture and drain](#capture-and-drain)), and
  its options. `&.{}` takes the default of each option ([Config and Options](#config-and-options)).
- The first argument of `info` is the record's `Stamp`: its time and the place of the call, as
  [Time and caller](#time-and-caller) shows. `&.{}` writes neither.
- The calls `always`, `err`, `warn`, `info` and `debug` write a record at their level.
- The writer's buffer holds `record_len_max` bytes or more, 4,096. `init` asserts it.
- A logger with a writer belongs to one thread, because the writer has no lock.

Each call writes its record into the writer's buffer, whole. The record stays there until the
writer sends it:

- When the buffer has no room for the record, the call flushes the writer once and tries again.
  The flush sends the whole records before it.
- `Options.flush` says when else the logger flushes. The default, `.when_full`, flushes only to
  make room. So flush the writer at the end of your program, as `run_server` does.
- `.each_record` flushes the writer after each record, as `std.log` does.

A level call returns no error. When a record does not go out, the call drops it, and the logger
counts it in `dropped_records`. The next record that goes out follows a record of the count, at
`warn`:

```text
level=warn msg=dropped records=1
level=info msg=served status=404
```

- A record drops when the flush fails, or when the record does not fit after the flush. Give the
  writer a buffer that holds your longest record: [Limits](#limits) says what sets its length.
- When the record of the count does not go out, the call's record drops too, and the count holds
  it.
- With `.each_record`, a flush that fails after the record drops nothing. The record stays in the
  buffer, and the next flush sends it.

In the examples below, `out` is a `std.Io.Writer` with a buffer of `record_len_max` bytes, and
`Method` is `enum { get, post }`. `logger` and `root` are loggers that `init` started with `out`,
with the prefix that their records show.

## Levels

| Level | The record's `level` |
|---|---|
| `.always` | No `level` pair. No filter removes the record |
| `.err` | `error` |
| `.warn` | `warn` |
| `.info` | `info` |
| `.debug` | `debug` |

![Text records of log at each level, and one at always](https://raw.githubusercontent.com/c4milo/stdx/charts/media/log-levels.gif)

Two filters decide which records a logger writes:

- `Config.level`, at compile time. A call below it compiles to nothing. Its default is that of
  `std.log`: `debug` in a Debug build, and `info` in the others.
- `Options.level`, at run time. Its default, `debug`, keeps each level that `Config.level` keeps.
  A `LevelCell` can take its place, as the next section shows.

`logger.enabled(level)` returns whether a call at `level` passes both filters now.
[Hot paths](#hot-paths) shows when to call it. A call at a level that is off writes nothing:

```zig
var quiet: Logger = undefined;
quiet.init(.{ .writer = &out }, &.{ .level = .warn });
quiet.warn(&.{}, "disk almost full", .{ .free_percent = 4 });
quiet.info(&.{}, "cache warm", .{});
// `Config.level` is `info`, so this call compiles to nothing.
quiet.debug(&.{}, "not kept", .{});
```

`out` gets the record of `warn` alone:

```text
level=warn msg="disk almost full" free_percent=4
```

## A level that changes while the program runs

A `LevelCell` holds a level that the program changes while it runs. Start it with `init`, and give
its address to `Options.level_cell`. Then the cell's level replaces `Options.level`:

```zig
var cell: stdx.log.LevelCell = undefined;
cell.init(.warn);
var root: Logger = undefined;
root.init(.{ .writer = &out }, &.{ .prefix = "api", .level_cell = &cell });
var worker: Logger = undefined;
try worker.init_with(&root, .{ .writer = &out }, .{ .worker = 3 });
worker.info(&.{}, "cache warm", .{});
// From any thread, while the server runs:
cell.set(.info);
worker.info(&.{}, "cache warm", .{});
```

The first call writes nothing, and the second writes this record:

```text
level=info prefix=api msg="cache warm" worker=3
```

- `init_with` copies the pointer to the child. So one `set` reaches a logger and each of its
  children, the older ones too.
- A call loads the level with relaxed order, which is one plain load on x86-64 and on Arm. A
  record can see the old level for a short time after a `set`.
- `Config.level` still removes the calls below it when the program builds. No `set` turns them on.
- The cell sits on a cache line of its own. Keep it alive while a logger reads it. It holds nothing
  to release, so it has no `deinit`.

A scope is a part of the program, such as `http` or `db`. Give each scope its own logger and its
own cell. Then one `set` turns `debug` on or off for that scope alone. The type of these loggers
keeps `debug` in each build:

```zig
const ScopeLogger = stdx.log.Logger(.{ .format = .logfmt, .level = .debug });
const Scopes = struct {
    http_level: stdx.log.LevelCell,
    db_level: stdx.log.LevelCell,
    http: ScopeLogger,
    db: ScopeLogger,
    fn init(scopes: *Scopes, out: *std.Io.Writer) void {
        scopes.http_level.init(.info);
        scopes.db_level.init(.info);
        scopes.http.init(.{ .writer = out }, &.{ .prefix = "http", .level_cell = &scopes.http_level });
        scopes.db.init(.{ .writer = out }, &.{ .prefix = "db", .level_cell = &scopes.db_level });
    }
};
```

```zig
var scopes: Scopes = undefined;
scopes.init(&out);
// From any thread, while the server runs:
scopes.http_level.set(.debug);
scopes.http.debug(&.{}, "headers", .{ .count = 2 });
scopes.db.debug(&.{}, "plan", .{ .index = "orders_by_user" });
scopes.http_level.set(.info);
scopes.http.debug(&.{}, "headers", .{ .count = 2 });
```

Only the first call at `debug` writes a record:

```text
level=debug prefix=http msg=headers count=2
```

- A child that `init_with` makes copies the cell of its scope. So each thread can log through its
  own child of `http`, and one `set` reaches each child.
- While a scope is at `info`, each of its calls at `debug` costs one load and one compare
  ([Hot paths](#hot-paths)).

The picture shows two scopes in text. `debug` turns on for `http`, and then for `db` alone:

![Text records of two scopes, http and db, each with its own LevelCell: debug turns on for http, then for db alone](https://raw.githubusercontent.com/c4milo/stdx/charts/media/log-scopes.gif)

## A record with no level

A record at `.always` passes each filter, and holds no `level` pair. Use it for a record that each
log must hold, such as the version of the build:

```zig
var errors_only: Logger = undefined;
errors_only.init(.{ .writer = &out }, &.{ .level = .err });
errors_only.always(&.{}, "build", .{ .version = "0.7.0", .commit = "9328af8" });
```

The logger keeps the errors alone, and it still writes this record:

```text
msg=build version=0.7.0 commit=9328af8
```

With `Config.level = .always`, the binary keeps the calls at `.always` alone.

## Fields

The last argument of a level call is a struct literal. Each of its fields becomes a pair, in
order:

```zig
const user: ?[]const u8 = null;
logger.warn(&.{}, "slow request", .{
    .method = Method.get,
    .path = "/a b",
    .status = @as(u16, 504),
    .retried = true,
    .user = user,
    .err = error.Timeout,
    .trace = stdx.log.Hex{ .bytes = "\x0a\xf3" },
    .seconds = stdx.encoding.json.Decimal{ .integer = 2, .fraction = 50, .fraction_digits = 3 },
    .note = "",
});
```

```text
level=warn msg="slow request" method=get path="/a b" status=504 retried=true user=null err=Timeout trace=0af3 seconds=2.050 note=
```

In [text](#text), the same fields go out in three records:

![Text records of log with a field of each kind of value](https://raw.githubusercontent.com/c4milo/stdx/charts/media/log-fields.gif)

| A value of this type | goes out as |
|---|---|
| A bool | `true` or `false` |
| An integer of 64 bits or fewer | its decimal digits |
| A `stdx.encoding.json.Decimal` | its digits, with its point |
| An enum | the name of its tag, or the integer of a tag with no name |
| An error | its name, as `Timeout` |
| A string | its bytes: bare, or in quotation marks |
| A `stdx.log.Hex` | two lowercase hex digits a byte |
| A list of strings | its items in brackets, as `[GET,POST]` |
| An optional | its value, or `null` |

- A string goes out bare when it can, as `plain`. It goes out in quotation marks when it holds a
  space, `"`, `=`, a control character or U+FFFD.
- The empty string goes out as `name=`. The string "null" goes out in quotation marks, so that a
  reader can tell it from null.
- These are compile errors: a float, an integer of more than 64 bits, a struct, a union, an array
  or a slice whose items are not strings, and each other pointer. So are fields with no names, as
  in a tuple, a field name outside the grammar of decision 94, and a name that the record writes
  itself: `time`, `level`, `caller`, `prefix` and `msg`.
- A name of decision 94's grammar is one or more visible ASCII characters except `"`, `=` and
  `\`. A masked name and a styled name take the same grammar.
- The message is a comptime string. A message that holds a control character, or that is not
  UTF-8, is a compile error. An empty message writes no `msg`.

## Time and caller

`log` reads no clock. Read the time in your program, and give it to the call in a `Stamp`, as the
milliseconds since 1970-01-01T00:00:00Z:

```zig
const now: stdx.log.Time = .{ .unix_milliseconds = 1_796_576_645_123 };
```

`@src()` gives the place of the call, which the `caller` pair writes:

```zig
fn log_no_route(root: *Logger, time: stdx.log.Time) void {
    root.err(&.{ .time = time, .caller = @src() }, "no route", .{ .path = "/x" });
}
```

```text
time=2026-12-06T17:04:05.123Z level=error caller=server.zig:37 prefix=api msg="no route" path=/x
```

- The time goes out as a `date-time` of RFC 3339 in UTC, to the millisecond.
- The caller goes out as the last directory and the file of `@src().file`, a colon and the line.
  `@src().file` is the path from the root of its module.
- A stamp of `.{}` writes neither.

## Lists and blocks

A list of strings is the value of one field: an array, a slice, or a pointer to an array of
strings. logfmt writes a list as one value, in brackets:

```zig
const paths = [_][]const u8{ "/a", "/a b" };
logger.info(&.{}, "route added", .{
    .methods = [_][]const u8{ "GET", "POST" },
    .paths = &paths,
    .aliases = [_][]const u8{},
});
```

```text
level=info prefix=api msg="route added" methods=[GET,POST] paths="[/a,\"/a b\"]" aliases=[]
```

A JSON logger writes each list as an array of strings:

```text
{"level":"info","prefix":"api","msg":"route added","methods":["GET","POST"],"paths":["/a","/a b"],"aliases":[]}
```

- Each item goes out in the syntax of a logfmt value, and a comma separates two items.
- A list goes out bare when each of its items can. Else the whole list goes out in quotation
  marks, and each item in quotation marks takes its escapes again: `"/a b"` goes out as
  `\"/a b\"`.
- An empty list goes out as `[]`.
- The items of a list and the commas between them hold `Options.value_len_max` bytes at most. A
  longer list keeps each item that fits, then the start of the next item and `...`.

In [text](#text), a list of one item or more goes out as a block of lines under the first line of
its record. So does a string that holds a line feed:

```zig
logger.warn(&.{ .time = now }, "upstream failed", .{
    .status = 502,
    .hosts = [_][]const u8{ "10.0.0.1:9000", "10.0.0.2:9000" },
    .body = "upstream timed out\nretry after 5 s",
});
```

```text
2026/12/06 17:04:05 WARN  api: upstream failed status=502
  hosts=
  │ 10.0.0.1:9000
  │ 10.0.0.2:9000
  body=
  │ upstream timed out
  │ retry after 5 s
```

![Text records of log with a list of hosts, a body of two lines and a list of methods, each a block](https://raw.githubusercontent.com/c4milo/stdx/charts/media/log-lists.gif)

- The first line of a block holds the field's name and `=`. Then each item, or each line of the
  string, goes out on a line of its own, after the mark `│`, U+2502.
- Each line of a block starts with two spaces, then the name or the mark. So no value starts a
  line that reads as a record.
- A line of a block takes the escapes of a value in quotation marks, except that `"` goes out as
  it is.
- An empty list goes out as `[]` on the first line. A string with no line feed goes out on the
  first line too.
- The blocks of the fields of `init_with` come first, then the blocks of the call's fields. Each
  group keeps the order of its fields.
- A masked field writes its mask's text on the first line, and never a block.

## Loggers that add fields

`init_with` makes a child logger. The child copies its parent: the prefix, the level and the
fields of the parent's own `init_with`. It then adds its own fields, which each of its records
repeats:

```zig
var root: Logger = undefined;
root.init(.{ .writer = &out }, &.{ .prefix = "api" });
```

`init_with` takes the child's own writer or ring, as `init` does:

```zig
fn log_served(root: *const Logger, out: *std.Io.Writer, worker_index: u32, time: stdx.log.Time, status: u16, path: []const u8) !void {
    var worker: Logger = undefined;
    try worker.init_with(root, .{ .writer = out }, .{ .worker = worker_index });
    worker.info(&.{ .time = time }, "served", .{ .status = status, .path = path });
}
```

With worker 3, the status 200, the path "/a b" and the time `now` of
[Time and caller](#time-and-caller), `out` gets this record:

```text
time=2026-12-06T17:04:05.123Z level=info prefix=api msg=served worker=3 status=200 path="/a b"
```

A child of a child repeats the fields of both, as `request=7` after `worker=1`:

![Text records of a logger and of its children, each child with its own fields](https://raw.githubusercontent.com/c4milo/stdx/charts/media/log-children.gif)

`init_with` encodes the fields once, and each record of the child copies their bytes. So a call
pays for its own fields alone. A logger keeps no pointer to its parent or to its options. A child
starts with no dropped record.

## JSON

`Config.format` picks the format of each record. `.json` writes one JSON object (RFC 8259), then a
line feed: the format that log tools call JSON Lines or NDJSON. `.json_sequence` writes the same
object after a record separator, RS (0x1E), as one text of a JSON text sequence (RFC 7464, the
media type `application/json-seq`). One record in each format:

![One record of log in logfmt, in JSON, in a JSON text sequence and in text](https://raw.githubusercontent.com/c4milo/stdx/charts/media/log-formats.gif)

```zig
/// The logger of a collector that reads JSON: each record is one JSON object and a line feed.
const JsonLogger = stdx.log.Logger(.{ .format = .json, .level = .info });
```

The `json` encoder of stdx writes each string, and it takes the CPU's features. Detect them once
when the program starts, with `stdx.platform.CpuFeatures.detect()`, and give them to `init`:

```zig
fn log_json_served(out: *std.Io.Writer, features: stdx.platform.CpuFeatures, status: u16, path: []const u8) void {
    var logger: JsonLogger = undefined;
    logger.init(.{ .writer = out }, &.{ .prefix = "api", .features = features });
    logger.info(&.{}, "served", .{ .status = status, .path = path, .cached = false });
}
```

With the status 200 and the path `/a b`, `out` gets this record:

```text
{"level":"info","prefix":"api","msg":"served","status":200,"path":"/a b","cached":false}
```

- The members come in the order of the pairs of logfmt, with the same names.
- A number, a bool and null go out as JSON's own values. A string, the name of a tag or of an
  error, and a `Hex` go out as strings. A list goes out as an array of strings. A masked field
  writes its mark or its token as a string.
- A string takes the escapes that RFC 8259 requires. DEL, the C1 controls, U+2028 and U+2029 go
  out as `\u` escapes too, so no value sends a control character to a terminal.
- Each byte outside a UTF-8 character goes out as U+FFFD, and the cut of a long string is the
  same as in logfmt.
- Without `.features`, the encoder takes its scalar paths, with the same output.
- Pick `.json` for most collectors, which read one JSON object on each line.
- Pick `.json_sequence` for a reader of RFC 7464, such as `jq --seq`. JSON never holds a raw RS, so
  RS marks the start of each record. A reader drops a record that a crash or a full disk cut, and
  goes on at the next RS.

## Text

`.text` writes each record as a line for people. The time comes first, then the level in capitals,
the caller as `<file:line>`, the prefix and a colon, and the message. The fields follow, as
`name=value`. A list, and a string with a line feed, go out under this line, as blocks (see
[Lists and blocks](#lists-and-blocks)).

```zig
/// The logger of a terminal: each record is a line for people, with the date and the clock.
const TextLogger = stdx.log.Logger(.{ .format = .text, .level = .info, .time_layout = .date_clock });
```

```zig
fn log_text_served(out: *std.Io.Writer, time: stdx.log.Time, utc_offset_minutes: i16, status: u16, path: []const u8) void {
    var logger: TextLogger = undefined;
    logger.init(.{ .writer = out }, &.{ .prefix = "api", .utc_offset_minutes = utc_offset_minutes });
    logger.info(&.{ .time = time }, "served", .{ .status = status, .path = path });
}
```

At 2026-12-06T17:04:05.123Z, with an offset of 60 minutes, the status 200 and the path `/a b`,
`out` gets this record:

```text
2026/12/06 18:04:05 INFO  api: served status=200 path="/a b"
```

- The level's word takes five columns, so the messages line up. A record at `always` has no word.
- `Config.time_layout` picks the layout of the time: `.rfc3339`, the default, `.date_clock`, or
  `.clock`, as `18:04:05`.
- `Options.utc_offset_minutes` gives the offset of the local time, from -1439 to +1439 minutes.
  `.rfc3339` then writes the offset, as `2026-12-06T18:04:05.123+01:00`. `log` reads no time zone
  database, so a program that changes its offset makes a new logger.
- A value goes out in quotation marks when it is empty, or when it holds a space, `"`, `=`, a
  character that is not printable, or a byte outside a UTF-8 character. Else it goes out bare.
- In quotation marks, each control character goes out as an escape, such as `\n`, `\x1b` or
  `\u0085`. Each byte outside a character goes out as `\ufffd`. The prefix and the caller take the
  same escapes, with no quotation marks.
- A backslash goes out as it is, so a program cannot read back each text value. A program that
  reads the log back reads logfmt or JSON.
- Null goes out as `null`, an error as its name, and an enum as the name of its tag.
- logfmt and JSON write the time in UTC, as RFC 3339, whatever the layout.

## Colors

`Options.color_profile` says what the terminal shows, and `.text` writes its styles in that
profile. Your program picks the profile with its own check of its terminal: `log` reads no
environment. The default, `.none`, writes no ESC byte.

```zig
/// The logger of a terminal that shows colors. The name `status` is bold, in the color of `WARN`.
const ColorLogger = stdx.log.Logger(.{ .format = .text, .level = .info, .time_layout = .clock, .styles = .{
    .names = &.{.{ .name = "status", .style = .{ .bold = true, .color = stdx.log.warn_color } }},
} });
```

```zig
fn log_color_served(out: *std.Io.Writer, profile: stdx.log.ColorProfile, time: stdx.log.Time, status: u16) void {
    var logger: ColorLogger = undefined;
    logger.init(.{ .writer = out }, &.{ .prefix = "api", .color_profile = profile });
    logger.info(&.{ .time = time }, "served", .{ .status = status });
}
```

In `.ansi256`, at 17:04:05 UTC with the status 200, `out` gets this record, with `ESC` in place
of the byte 0x1B:

```text
17:04:05 ESC[1;38;5;86mINFOESC[m  ESC[1;2mapi:ESC[m served ESC[1;38;5;192mstatusESC[mESC[2m=ESC[m200
```

The profiles:

- `.none`: no style.
- `.ascii`: bold and faint, with no color.
- `.ansi`: bold, faint and the 16 colors.
- `.ansi256` and `.true_color`: bold, faint and the 256 colors. Both write the same bytes.

![Two text records of log in each color profile](https://raw.githubusercontent.com/c4milo/stdx/charts/media/log-profiles.gif)

The style of each part:

| Part | Style | Color in `.ansi` |
|---|---|---|
| `DEBUG` | bold, color 63 | 94 |
| `INFO` | bold, color 86 | 92 |
| `WARN` | bold, color 192 | 92 |
| `ERROR` | bold, color 204 | 91 |
| The caller | faint | |
| The prefix and its colon | bold and faint | |
| A field's name | faint | |
| The `=` after it | faint | |
| The mark `│` of a block | faint | |

- In `.ansi`, `INFO` and `WARN` both take 92, as decision 94 rules.
- A style goes out as SGR of ECMA-48: `ESC [`, then 1 for bold, 2 for faint and the color,
  joined by `;`, then `m`. In `.ansi256` and `.true_color`, color N goes out as `38;5;N`. After
  the styled text, `ESC [ m` ends the style.
- The padding of a level's word comes after the end of its style.
- The time, the message and each value have no style. A value's ESC goes out as `\x1b`, so no
  value starts a style.
- `Config.styles` changes the style of each level's word, and of each name in its list, as
  `status` above. A color is one of `debug_color`, `info_color`, `warn_color` and
  `error_color`: 63, 86, 192 and 204. The caller, the prefix, each other name and each `=` keep
  their styles.
- These are compile errors: another color, a styled name outside the grammar, a name that the
  record writes itself, and a name twice.

## Values from the network

A value can come from a peer, so no value changes the shape of its record:

```zig
const agent = "x\nlevel=error msg=forged \x1b[2J";
root.info(&.{}, "user agent", .{ .agent = agent });
```

```text
level=info prefix=api msg="user agent" agent="x\nlevel=error msg=forged \u001b[2J"
```

In text, a value with a line feed goes out as a block, with each of its lines after the mark. Each
other control character goes out as an escape, and no value starts a style:

![Text records of log whose values hold a line feed, a control sequence and a byte outside UTF-8](https://raw.githubusercontent.com/c4milo/stdx/charts/media/log-network.gif)

- A record of logfmt or JSON holds one line feed, its last byte. In text, each line after the first
  starts with two spaces, then a field's name or the mark.
- No C0 or C1 control character and no DEL goes out raw, except a line feed that ends a line of a
  text record. Each other control character goes out as an escape.
- Each byte outside a UTF-8 character goes out as `\ufffd`, the escape of U+FFFD, and does not
  refuse the record.
- A string longer than `Options.value_len_max` bytes is cut at the start of a character, and ends
  with `...`.

A reader of logfmt or JSON turns each escape back into its character. So a record keeps each
value except the bytes that a cut takes away, and each byte outside a character reads back as
U+FFFD.

## Masks for personal data

A record keeps each byte of a value. So a field with an email address, a name or a card number
puts that data in each copy of the log. `Config.masks` names such fields, each with a mask. Each
record of the logger then writes the mask's text in place of the value:

```zig
/// The logger of payments: each record hashes the field `email` and redacts the field `card`.
const PaymentLogger = stdx.log.Logger(.{ .level = .info, .masks = &.{
    .{ .name = "email", .mask = .keyed_hash },
    .{ .name = "card", .mask = .redact },
} });
```

- `.redact` writes `[redacted]`, for each value and for no value.
- `.keyed_hash` writes a token: the first 16 bytes of HMAC-SHA-256 of the value under your key, as
  32 hex digits. One key and one value give one token in each record, process and host. So a
  reader can follow one user across records, and never sees the value. Without the key, a reader
  cannot test a guess.

`.keyed_hash` needs `stdx.crypto`: pass `.crypto = true` to the dependency, and make the context
as [the README of `stdx.crypto`](../crypto/README.md) shows. Then give the logger your key and the
`hash` value of the context:

```zig
fn init_payments(logger: *PaymentLogger, out: *std.Io.Writer, crypto: *const stdx.crypto.Context, key: *const [stdx.log.constants.keyed_hash_key_len]u8) void {
    logger.init(.{ .writer = out }, &.{ .keyed_hash = .{ .key = key.*, .hash = crypto.hash } });
}
```

```zig
payments.info(&.{}, "paid", .{
    .email = "alice@example.com",
    .card = "4111 1111 1111 1111",
    .cents = 1250,
});
```

`payments` is a `PaymentLogger` that `init_payments` started. With a key of 32 bytes of 7, `out`
gets this record:

```text
level=info msg=paid email=09870f7a555563284d0f3306c0cb1294 card=[redacted] cents=1250
```

A list takes a token for each item, so a reader can follow each email:

```zig
payments.info(&.{}, "refund", .{
    .email = [_][]const u8{ "alice@example.com", "bob@example.com" },
});
```

```text
level=info msg=refund email=[09870f7a555563284d0f3306c0cb1294,d8c0c77537d81a8d9f536fd88d595f0b]
```

One email gives the same token in each record, so a reader can link the records:

![Text records of log with a redacted card, and an email as the same keyed hash in two records](https://raw.githubusercontent.com/c4milo/stdx/charts/media/log-masks.gif)

- A name matches byte for byte. A field named `e_mail` is not `email`, and goes out raw.
- The masks apply to the fields of each call and to the fields of `init_with`.
- The hash reads the bytes that the record writes before its escapes: the bytes of a string up to
  its cut, the bytes of a `Hex`, the digits of a number, or the name of a tag or an error. A field
  with no value writes `null`.
- Each item of a list takes the token of a string with its bytes. The tokens take the cut of a
  list: the tokens and their commas hold `Options.value_len_max` bytes at most. JSON writes them
  as an array of strings, and text on the first line of the record.
- With no key, or when HMAC fails, a `.keyed_hash` field writes `[redacted]`, a list too. So a
  fault never sends a raw value.
- You own the key, and you keep it apart from your logs. A new key gives new tokens, so records
  under two keys do not link.
- No mask applies to the message or to the prefix. The message is comptime, and the prefix comes
  from your options.
- These are compile errors: a masked name outside the grammar, a name that the record writes
  itself, a name twice, and `.keyed_hash` in a build without `crypto`.

## Capture and drain

A logger with a writer formats each record on the thread of the call. A server can move that work
to another thread. Give a logger a `Ring` in place of a writer, and each level call captures its
record into the ring. A capture copies the values of the record, and escapes and formats nothing.
Another thread then calls `drain`, which formats the records into a buffer that you own.

A ring is a queue in storage that you own. The length of the storage is a power of two, and
`record_len_max` bytes or more, as the 65,536 bytes of `ring_len` below. Give each worker thread a
ring of its own:

```zig
/// A worker that captures each of its records into its own ring. A thread of the program drains
/// the ring, so the worker's thread formats no record.
const Worker = struct {
    storage: [ring_len]u8 align(std.atomic.cache_line),
    ring: stdx.log.Ring,
    logger: Logger,

    /// Starts the worker `index`, whose records repeat the prefix of `root`.
    fn init(worker: *Worker, root: *const Logger, index: u32) !void {
        worker.ring.init(&worker.storage);
        try worker.logger.init_with(root, .{ .ring = &worker.ring }, .{ .worker = index });
    }

    /// Captures the record of a request that the worker served at `time`. It formats nothing.
    fn served(worker: *Worker, time: stdx.log.Time, status: u16, path: []const u8) void {
        worker.logger.info(&.{ .time = time }, "served", .{ .status = status, .path = path });
    }
};
```

On another thread, drain the ring into your sink:

```zig
fn drain_records(ring: *stdx.log.Ring, buffer: []u8, sink: *std.Io.Writer) !void {
    var drain = ring.drain(buffer);
    while (drain.next()) |records| try sink.writeAll(records);
}
```

When worker 3 serves "/a b" with the status 200, then "/x" with 404, the drain writes the records
that a logger with a writer writes:

```text
time=2026-12-06T17:04:05.123Z level=info prefix=api msg=served worker=3 status=200 path="/a b"
time=2026-12-06T17:04:05.123Z level=info prefix=api msg=served worker=3 status=404 path=/x
```

- One thread captures into a ring, and one other thread drains it. So a logger with a ring
  belongs to one thread.
- A record refers to its logger. Keep each logger alive and unchanged until the drain takes its
  last record.
- The buffer of a drain holds `record_len_max` bytes or more. Each call of `next` writes as many
  whole records as fit, so the sink makes one write for many records.
- A capture copies no byte of a field that `.redact` masks. The drain computes each keyed hash.

When the ring has no room, the capture drops the record and counts it. It never waits for room.
The drain then writes the count at `warn`, before the next record that the ring takes:

```text
time=2026-12-06T17:04:05.123Z level=warn prefix=api msg=dropped worker=3 records=2
time=2026-12-06T17:04:05.123Z level=info prefix=api msg=served worker=3 status=200 path=/
```

A record that is longer than the empty buffer of a drain drops too, and the next count holds it.

A capture takes a header, the values of the record, and the bytes of each string, `Hex` and list
item that the record writes. Each record starts at a multiple of 8 bytes. Size a ring for the
records of your largest burst: in a burst, the drain empties the ring only as fast as it formats
the records and your sink takes them. A `dropped` record shows a ring that was too small.

The picture replays a trace from one of GitHub's runners. Five strategies answer the same calls to
log, on one clock: a capture, three strategies that write each record on the thread of the call,
and `std.log`. Under steady load each strategy keeps pace, since gzip takes most of the time. In a
burst the capture ends first: its ring fills, and it drops the records that do not fit.

The trace came from stdx v0.6.1+44, before a logger held its writer. So its lanes name the call of
that release, `format`: into a buffer, with a `write` of each 4 KiB, and with a `write` for each
record. A logger with a writer does the same work as each of them.

![A race of five lanes on one clock: a capture into stdx's ring, format, format into a buffer, format with a write for each record, and std.log. In a burst the capture ends first, while its ring fills and drops records](https://raw.githubusercontent.com/c4milo/stdx/charts/media/log-race.gif)

## Messages of std.log

A library logs with `std.log`, and each of its messages goes to the `logFn` of the program's
`std_options`. Set that function to `std_log_fn(sink, adapter)` in the root of your program:

```zig
pub const std_options: std.Options = .{
    .logFn = stdx.log.std_log_fn(keep_record, .{ .options = .{ .prefix = "app" }, .ring = ring_of_thread }),
};
```

`keep_record` is your sink: a function that takes each record and writes it, and it may lock.
When a library calls `std.log` with the port 8080:

```zig
    std.log.scoped(.http).info("listening on port {d}", .{port});
```

the sink gets this record:

```text
level=info prefix=app.http msg="listening on port 8080"
```

The picture shows five calls of `std.log`, first with the `logFn` of Zig, then with the adapter in
text. Zig's function writes a line feed of a message raw, so a value from the network can forge a
line. The adapter escapes it:

![Five messages of std.log through the logFn of Zig, where a line feed forges a line, then as text records of the adapter](https://raw.githubusercontent.com/c4milo/stdx/charts/media/log-std-log.gif)

- `Adapter` holds a `Config`, an `Options`, a `clock` and a `ring`, each with a default. They are
  comptime, so a `level_cell` of the `Options` is a global of your program.
- The scope joins the prefix with a dot, as `app.http`. With no prefix, the scope is the prefix.
  The scope `.default`, of `std.log.info` and the other calls with no scope, adds nothing. A
  prefix over 32 bytes is a compile error.
- The message is the text that `std.fmt` makes from the format and its arguments. It goes out as
  a string value from the network does: escaped, and cut at `value_len_max`. No mask reaches it,
  since its arguments have no names. Put a value with personal data in a field of a `Logger`.
- `clock` is a function of your program that returns a `Time`. With none, a record holds no time.
- `std.options.log_level` removes a message before the adapter gets it. Then `Config.level` and
  the level of the `Options` filter it as they filter a call of a `Logger`.
- Without a ring, the adapter writes each record into an array of `record_len_max` bytes on its
  stack, then calls the sink. `logFn` returns no error, so when the record does not fit, its
  message goes out cut, with the cut mark at its end.
- `ring` is a function of your program that returns the ring of the thread that calls it, or null
  for a thread with none. With a ring, the adapter formats the message on the thread of the call,
  and captures its text into the ring. The sink then gets no call: your drain writes the record.

## Hot paths

A hot path is code that runs for each request, each packet or each item of a loop. A log call
there costs its time on each pass. This section gives what each kind of call costs, and how to keep
that cost low.

`zig build instructions` counts the instructions of one call on aarch64, with cachegrind. Each
count holds the loop of the count too, 3 instructions. The logger has the prefix `api`, and each
record has a time. The 8 fields are those of
[`bench/log/log_count.zig`](../../bench/log/log_count.zig): 5 integers, 2 short strings and a bool.

| The call | Instructions |
|---|---:|
| No call: the loop alone | 3 |
| A call below `Config.level` | 3 |
| A call that a `LevelCell` turns off | 16 |
| A capture into a ring, with 0, 4 and 8 fields | 88, 140 and 179 |
| A record into a writer, in logfmt, with 0, 4 and 8 fields | 851, 1,588 and 2,130 |
| A record into a writer, in text, with 8 fields | 2,924 |
| A record into a writer, in JSON with the scalar paths, with 8 fields | 6,385 |

[Run 47975857652](https://github.com/c4milo/stdx/actions/runs/47975857652) timed one record alone
on GitHub's runners, at stdx v0.7.0+8. Each time holds the loop, the values of the record and its
stamp. The first row holds those, and a call that writes nothing. In ns a record:

| Strategy | x86-64, AMD EPYC 7763 | Arm, Neoverse-N2 |
|---|---:|---:|
| A call that a `LevelCell` turns off | 13.4 | 11.5 |
| A capture into a ring | 22.9 | 17.7 |
| A writer that flushes when 4 KiB are full | 142.1 | 119.3 |
| A writer that flushes after each record | 486.4 | 362.1 |
| `std.log` | 648.2 | 416.2 |

The run timed `format`. A logger with a writer does the same work in 0.3% to 14.1% more
instructions than `format` did.

- **Remove at compile time what the build does not need.** A call below `Config.level` compiles
  to nothing, so it counts what no call counts. The default of `Config.level` removes `debug`
  from each build except Debug.
- **Give a field a value that the hot path computes anyway.** Zig evaluates each argument before
  the call, at each level. So a value that you compute for the record alone costs its time when
  the level is off too. Before you compute such a value, call `enabled`. It makes the level checks
  of a call at that level, and nothing more:

  ```zig
  fn log_headers(logger: *Logger, headers: []const []const u8) void {
      if (!logger.enabled(.info)) return;
      var bytes: usize = 0;
      for (headers) |header| bytes += header.len;
      logger.info(&.{}, "headers", .{ .count = headers.len, .bytes = bytes });
  }
  ```
- **A level that changes costs one load and one compare.** A call that a `LevelCell` turns off
  takes 13 instructions more than no call.
- **Capture on the hot path, and format on another thread.** A capture copies the values of its
  record into a ring, and the drain thread does the rest ([Capture and drain](#capture-and-drain)).
  It takes 88 to 179 instructions, against 851 to 2,130 for the same record into a writer.
- **Give each thread that logs its own logger.** A logger with a ring or a writer belongs to one
  thread, so a call takes no lock. `std.log`'s default `logFn` locks stderr for each message.
- **Size the ring for your largest burst.** A capture never waits for room. When the ring is full,
  the capture drops the record and counts it, and a `dropped` record shows the count.
- **With a writer, keep `.flush = .when_full`.** One write then sends many records. `.each_record`
  makes a write for each record, which took 3.0 to 3.4 times the time of `.when_full` above.
- **Put the fields that repeat in a child.** `init_with` encodes its fields once, and each record
  copies their bytes ([Loggers that add fields](#loggers-that-add-fields)). A call then pays for
  its own fields alone.
- **Log fewer fields and shorter values.** The cost grows with the fields of a call. A capture
  copies each byte of a string, and a writer escapes each byte. A string keeps
  `Options.value_len_max` bytes at most.
- **Pick logfmt where the thread of the call formats.** With 8 fields, text took 1.4 times the
  instructions of logfmt, and JSON 3.0 times. With a ring, the drain thread pays for the format.
- **A keyed hash costs the thread that formats.** With a ring, the drain thread computes each
  keyed hash, and a capture copies no byte of a `.redact` field. With a writer, the call's thread
  computes each hash.
- **`log` reads no clock.** A record with no time costs no read of a clock. A record with a time
  costs your read of the clock, and `log` adds none.

## Performance

The chart gives what one record costs the thread that logs it, at the latest release: a capture,
a record into a buffer, a writer that flushes when full, a writer that flushes each record,
`std.fmt.bufPrint` and `std.log`. A capture leaves the format and the write of the record to the
thread that drains. A dot further left is better. The charts of v0.8.0 and before name the
strategies with a writer by the call of that release: `format`, `format, write each 4 KiB` and
`format and write`. [`docs/benchmarks.md`](../../docs/benchmarks.md#log) says how to read
the chart and run the benchmark again.

![What one record of stdx's log costs the thread that logs it, against its baselines, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/log-aarch64.svg)

<details>
<summary>x86-64: the CPU model of the release's job</summary>

![What one record of stdx's log costs the thread that logs it, against its baselines, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/log-x86_64.svg)

</details>

The chart gives a capture's best case: each run starts its ring anew, and no other core reads
it. [Run 47975857652](https://github.com/c4milo/stdx/actions/runs/47975857652) timed captures
while a drain thread on another core emptied a ring of 1 MiB. The drain paused for 1 ms when the
ring was empty, and each of its wakes found 64 or 1,024 records. The last two columns come from
the table of one record alone, in the same jobs. In ns a record:

| Runner | Records a wake | Capture | Drain thread, CPU | Both | Flush when full | `std.log` |
|---|---:|---:|---:|---:|---:|---:|
| x86-64, AMD EPYC 7763 | 64 | 28.8 | 310.5 | 339.3 | 142.1 | 648.2 |
| x86-64, AMD EPYC 7763 | 1,024 | 25.4 | 200.3 | 225.6 | 142.1 | 648.2 |
| Arm, Neoverse-N2 | 64 | 32.7 | 208.8 | 241.5 | 119.3 | 416.2 |
| Arm, Neoverse-N2 | 1,024 | 34.2 | 167.2 | 201.4 | 119.3 | 416.2 |

- On the thread that logs, a capture costs 18% to 29% of a writer that flushes when full, and 4%
  to 8% of `std.log`.
- For the process, a writer that flushes when full costs least, then a capture with its drain,
  then `std.log`. A capture with its drain costs 1.6 to 2.4 times the writer, and 35% to 58% of
  `std.log`. The drain thread formats each record, writes it, and wakes from each pause. A writer
  and `std.log` do all their work on the thread that logs.
- The more records each wake finds, the less each record costs the process.
- Use a ring where the time of the thread that logs matters more than the CPU time of the
  process.

The run's reports are in [`bench/results/`](../../bench/results):
`2026-12-08-log-drained-x86_64.md` and `2026-12-08-log-drained-aarch64.md`. The run timed stdx
v0.7.0+8, whose strategy with a buffer of 4 KiB called `format`. A logger with a writer does the same
work in 0.3% to 14.1% more instructions, as `zig build instructions` counts them (design §8 step
54).

## Claims

Leave `Config.claims` at its default. It holds the switches of three paths that make a record
faster: `comptime_names`, `digit_pairs` and `string_vectors`. Each is on by default, and each set
of switches writes the same bytes. `bench-log` turns one off to time it, and a path that does not
beat the noise leaves with its code (decision 91).

## Config and Options

`Config` is comptime, and makes the logger's type. Each field has a default:

| Field | Default | What it sets |
|---|---|---|
| `format` | `.logfmt` | `.logfmt`, `.json`, `.json_sequence` or `.text` |
| `level` | `debug` in a Debug build, `info` in the others | The least severe level that the binary keeps |
| `masks` | none | The fields that hold personal data, each with its mask |
| `time_layout` | `.rfc3339` | The layout of the time in `.text` |
| `styles` | the table of [Colors](#colors) | The style of each level's word, and of each name in its list, in `.text` |
| `claims` | each on | The paths of [Claims](#claims) |

`Options` holds what `init` copies into a logger, which keeps no pointer to them. Each field has a
default:

| Field | Default | What it sets |
|---|---|---|
| `level` | `.debug` | The least severe level that the logger writes at run time |
| `level_cell` | null | A `LevelCell` whose level replaces `level` |
| `prefix` | `""`: no `prefix` pair | The value of the `prefix` pair |
| `value_len_max` | 1,024 | The bytes of a string value that a record keeps |
| `keyed_hash` | no key | The key of `.keyed_hash`, and the `hash` value of the `stdx.crypto` context |
| `features` | the scalar paths | The CPU's features, for `.json` and `.json_sequence` |
| `utc_offset_minutes` | 0 | The offset from UTC of the time that `.text` writes |
| `color_profile` | `.none` | What the terminal shows, for the styles of `.text` |
| `flush` | `.when_full` | When a logger with a writer flushes it: `.when_full` or `.each_record` |

`init_with` copies its parent, takes the child's writer or ring, then adds its fields. When the
fields do not fit in
`context_len_max` bytes, it returns `error.NoSpaceLeft`, and the child holds the parent's fields
alone.

## Limits

Each limit is a constant of `stdx.log.constants`.

| Constant | Bytes | What it bounds |
|---|---|---|
| `prefix_len_max` | 32 | A logger's prefix |
| `context_len_max` | 512 | The fields of `init_with`, encoded |
| `record_len_max` | 4,096 | The largest `Options.value_len_max`, and the least buffer of a logger's writer, storage of a `Ring` and buffer of a drain. It does not bound a record |
| `value_len_max_default` | 1,024 | The default of `Options.value_len_max` |
| `keyed_hash_key_len` | 32 | The key of `.keyed_hash` |
| `keyed_hash_tag_len` | 16 | The bytes of HMAC-SHA-256's tag that a token keeps |

- `init` asserts that the prefix, `Options.value_len_max` and `Options.utc_offset_minutes` keep
  their limits, and that the writer's buffer holds `record_len_max` bytes. A value outside its
  limit stops the program.
- No constant bounds a whole record: its length grows with the fields of its call. A string value
  keeps `Options.value_len_max` bytes at most, and an escape writes up to six bytes for one byte
  of a value. A test that logs your largest fields shows the room that your records need. A
  record longer than the writer's buffer drops, and `dropped_records` counts it.
