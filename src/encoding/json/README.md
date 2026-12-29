# stdx.encoding.json

`stdx.encoding.json` is JSON ([RFC 8259](https://www.rfc-editor.org/rfc/rfc8259)) with JSON text sequences
([RFC 7464](https://www.rfc-editor.org/rfc/rfc7464)) and [JSON Lines](https://jsonlines.org): an
encoder and a pull decoder ([decision 27](../../../docs/decisions.md)).

## Use

```zig
/// Writes the JSON text `{"code":<code>,"message":"<message>"}` into `output`, and returns it.
fn write_event(features: stdx.platform.CpuFeatures, code: u64, message: []const u8, output: []u8) ![]const u8 {
    var writer = stdx.encoding.json.TextWriter.init(output, .text, features);
    try writer.begin_object();
    try writer.member_unsigned("code", code);
    try writer.member_string("message", message);
    try writer.end_object();
    return writer.written();
}
```

```zig
/// The string that the first member `name` with a string for its value holds in the JSON text
/// `json`, or null. `storage` takes the bytes of a string that the text escapes.
fn string_member(features: stdx.platform.CpuFeatures, json: []const u8, name: []const u8, storage: []u8) !?[]const u8 {
    var reader = stdx.encoding.json.TextReader.init(json, storage, .text, features);
    if (!reader.next_text()) return null;
    var named = false;
    while (try reader.next()) |item| {
        switch (item) {
            .name => |bytes| named = std.mem.eql(u8, bytes, name),
            .string => |bytes| if (named) return bytes,
            else => named = false,
        }
    }
    return null;
}
```

- `TextWriter` returns `error.NoSpaceLeft` when a token does not fit, and writes nothing past the
  buffer.
- `TextReader.next` gives a text's next token, or null at its end. Call `next_text` before the
  first `next`.
- The bytes of a name, a string or a number stay in the input. Where the text escapes them, they
  go into `storage`, and they stay there until the next call.

A program that wants one member of an object finds it by its name:

```zig
/// The URL of the token endpoint that the JSON text `json` of an OAuth server names, or null.
/// `storage` takes the bytes of a string that the text escapes.
fn token_endpoint(features: stdx.platform.CpuFeatures, json: []const u8, storage: []u8) !?[]const u8 {
    const member = try stdx.encoding.json.find_member(json, "token_endpoint", storage, features) orelse return null;
    return switch (member) {
        .string => |url| url,
        .number, .other => null,
    };
}
```

- `find_member` looks at the object's own members alone, and not at those of an object inside it.
- It ends at the value that it finds, and does not check the text after it. For a text that must be
  valid to its end, use `TextReader` or `decode_value`.

A program that looks at several values of a text, and has no Zig type for it, reads the text into a
document and searches that by name:

```zig
/// The city of the first order in `json` with the state `state`, or null. `memory` holds the document.
fn city_of_order(features: stdx.platform.CpuFeatures, json: []const u8, state: []const u8, memory: stdx.encoding.json.DocumentMemory) !?[]const u8 {
    const document = try stdx.encoding.json.parse_document(json, memory, features);
    if (document.root() != .object) return null;
    const orders = document.root().object.get("orders") orelse return null;
    if (orders != .array) return null;
    var elements = orders.array.elements();
    while (elements.next()) |order| {
        if (order != .object) continue;
        const found = order.object.get("state") orelse continue;
        if (found != .string or !std.mem.eql(u8, found.string, state)) continue;
        const city = order.object.find(&.{ "customer", "address", "city" }) orelse return null;
        return if (city == .string) city.string else null;
    }
    return null;
}
```

For these orders and the state `sent`, it returns `Bogotá`:

```text
{"orders":[
  {"state":"paid","customer":{"address":{"city":"Quito"}}},
  {"state":"sent","customer":{"address":{"city":"Bogot\u00e1"}}}
]}
```

- `DocumentStorage(len)` holds the document of each text of up to `len` bytes. It takes about 21 bytes for
  each byte of `len` on a 64-bit CPU. Its `memory` function gives the `DocumentMemory`.
- The names, strings and numbers of a document are slices of the text or of that memory. Keep both
  while you use the document. The next call with the same memory overwrites it.
- `parse_document` checks the text to its end.
- `get` looks at each member until it finds the name. Of a repeated name, it finds the first.
- `find` takes a list of names, one for each level. It returns `null` when a member is missing, or when
  a value on the path is not an object. A member whose value is JSON's `null` gives `.null`.

A value of a Zig type becomes a text with `ValueEncoder`, in as many calls as the text needs:

```zig
/// Writes `report` to `writer` as an indented JSON text, `report_chunk_len` bytes at a time. It
/// leaves out a member whose value is null.
fn write_report(features: stdx.platform.CpuFeatures, report: *const Report, writer: *std.Io.Writer) !void {
    var encoder: stdx.encoding.json.ValueEncoder(Report) = undefined;
    encoder.init(.{ .framing = .text, .escapes = .required, .whitespace = .indent_2, .null_members = .omitted }, features);
    var chunk: [report_chunk_len]u8 = undefined;
    while (true) {
        const progress = try encoder.encode(report, &chunk);
        try writer.writeAll(chunk[0..progress.written]);
        if (progress.status == .done) return;
    }
}
```

For a job of two steps, the first with no note, it writes this text:

```text
{
  "job": "nightly",
  "steps": [
    {
      "name": "build",
      "seconds": 12
    },
    {
      "name": "test",
      "seconds": 40,
      "note": "2 skipped"
    }
  ]
}
```

- `encode` returns `needs_space` until the text ends, and then `done`. Each call takes the same
  value, at the same address.
- The text is the same bytes for each size of `chunk`.

A file of JSON Lines, also called NDJSON or JSONL, holds one value on each line. `encode_value`
writes a line, and `decode_line` reads one:

```zig
/// Writes `step` to `space` as one line of JSON Lines, and returns the line, its line feed included.
fn write_step(features: stdx.platform.CpuFeatures, step: *const Step, space: []u8) ![]const u8 {
    return stdx.encoding.json.encode_value(Step, step, space, .{ .framing = .lines, .escapes = .required, .whitespace = .minified, .null_members = .omitted }, features);
}
```

```zig
/// The seconds of all the steps that `lines` holds, one on each line. `storage` takes the strings
/// of one step.
fn total_seconds(features: stdx.platform.CpuFeatures, lines: []const u8, storage: []u8) !u64 {
    var total: u64 = 0;
    var rest = lines;
    while (try stdx.encoding.json.decode_line(Step, rest, storage, features)) |line| {
        total += line.value.seconds;
        rest = rest[line.consumed..];
    }
    return total;
}
```

The two steps of the job above make these lines:

```text
{"name":"build","seconds":12}
{"name":"test","seconds":40,"note":"2 skipped"}
```

- `decode_line` returns null when `lines` is empty. The bytes after the first line do not change the
  result, so `lines` may end inside a later line.
- A line with no line feed at its end is `error.Truncated`, because `12` may be the start of `123`.
  jsonlines.org lets a file's last line have none. For such a file, give the bytes that remain to
  `decode_value` with `.text`.
- If you read a file in pieces, `error.Truncated` can mean that the line is not complete yet. Read
  more of the file, and call `decode_line` again from the start of that line.
- The strings of a value are slices of `storage`. The next call with the same `storage` writes over
  them, so copy a string that you keep.
- An error does not say how long the line is. To skip a line that `decode_line` refuses, continue
  after the next line feed in `lines`.
- A blank line is `error.IncompleteText`. The decoder takes a carriage return before the line feed.
- `Framing.lines` with `Whitespace.indent_2` halts the program, because an indented text has more
  than one line.

Each example is an excerpt of [`tools/consumer/main.zig`](../../../tools/consumer/main.zig) or of
[`examples/orders.zig`](examples/orders.zig), which `zig build test` builds against this tree and runs.

## What it holds

- `TextWriter`: writes one text into one buffer, a token for each call. A `member_` call writes a
  member's name and its value.
- `TextReader`: reads the tokens of a text that one buffer holds. `next_items` gives every token
  that the reader has ready in one call.
- `find_member`: the value of one member of an object, by its name
  ([decision 104](../../../docs/decisions.md)). `find_first_element` gives the first element of a member
  that is an array.
- `parse_document`: a whole text as a `Document`, whose objects and arrays the program searches
  ([decision 108](../../../docs/decisions.md)).
- `Encoder` and `Decoder`: the streaming calls that the two helpers are built on, for a text that
  arrives or leaves in pieces.
- `Framing`: one text (`.text`), a text of a sequence (`.sequence`), or a line of JSON Lines
  (`.lines`, [decision 107](../../../docs/decisions.md)).
- `Escapes`: the characters that `Encoder` and `ValueEncoder` escape in names and strings.
  `TextWriter` uses `.required`.
  - `.required` escapes what RFC 8259 §7 requires.
  - `.controls_and_separators` also escapes DEL, the C1 controls, U+2028 and U+2029, so a terminal
    that shows the text gets no control character from a string
    ([decision 94](../../../docs/decisions.md)).
  - `.non_ascii` also escapes DEL and every character outside ASCII, for a reader that does not
    take all of UTF-8 ([decision 98](../../../docs/decisions.md)). `é` goes out as `\u00e9`, and a
    character past U+FFFF as a surrogate pair, such as `\ud83d\ude00`.
- `Whitespace`: the whitespace that the `Encoder` writes between tokens
  ([decision 98](../../../docs/decisions.md)). `.minified` writes none. `.indent_2` writes each
  member and each element on a line of its own, with two spaces for each level and a space after
  each `:`. `TextWriter` writes `.minified`.
- `encode_value` and `decode_value`: a text from a Zig value, and a Zig value from a text
  ([decision 61](../../../docs/decisions.md)). `ValueEncoder` and `ValueDecoder` are their
  streaming calls.
- `decode_line`: a Zig value from one line of JSON Lines. It returns a
  `DecodedLine`: the `value`, and in `consumed` the number of bytes that the line took.
- `ValueEncoderOptions`: the `framing`, the `escapes`, the `whitespace` and the `null_members` of a
  value's text. A caller names all four, and none has a default.
- `NullMembers`: what a text holds for a field that is an optional with no value. `.written`
  writes the member with `null`. `.omitted` leaves the member out, and `decode_value` reads a
  member that is not there as null.

## Texts that a program stores

With `.required`, `.minified` and `.written`, each encoder writes the bytes that it wrote before
these options existed. With `.indent_2`, `ValueEncoder` writes the bytes that Zig's `std.json`
writes with `.whitespace = .indent_2`. With `.omitted`, it leaves out the members that `std.json`
leaves out with `.emit_null_optional_fields = false`. With `.non_ascii`, it writes the escapes that
`std.json` writes with `.escape_unicode = true`. `zig build test-differential-json` compares the two
for each shape of value, whole and under seeded splits of the output.

stdx and `std.json` differ on these shapes:

- `[N]u8` and `[:0]const u8`: stdx writes an array of numbers, and `std.json` writes a string.
  stdx takes `[]const u8` alone as a string.
- A tuple: stdx writes an object whose names are `"0"`, `"1"` and so on, and `std.json` writes an
  array.
- A string that is not UTF-8: stdx returns `error.InvalidUtf8`, and `std.json` writes an array of
  numbers.
- A type with a `jsonStringify` function: `std.json` calls it, and stdx does not.
- A float, a union and a `void` field: stdx refuses the type when it compiles. `Decimal` holds a
  fraction.

A text may hold 1,024 objects and arrays open at once. A deeper text is `error.DepthTooLarge`.

## Performance

The chart is the latest release's: one job on each of GitHub's runners, which the `bench` workflow
runs on each release tag. A blue bar is ahead, a gray bar is level inside 5% or the noise, and an
orange bar is behind. A green ▲ or a red ▼ after a row's name marks a row 5% or more faster or
slower than at the previous release, where both ran on one CPU model. [The page of the branch
`charts`](https://github.com/c4milo/stdx/blob/charts/benchmarks.md) lists the counts of each panel,
and [`docs/benchmarks.md`](../../../docs/benchmarks.md#json) says how to read the chart and run the
benchmark again.

![stdx's JSON against its baselines, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/json-aarch64.svg)

<details>
<summary>x86-64: the CPU model of the release's job</summary>

![stdx's JSON against its baselines, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/json-x86_64.svg)

</details>
