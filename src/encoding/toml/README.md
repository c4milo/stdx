# stdx.encoding.toml

`stdx.encoding.toml` reads [TOML](https://toml.io/en/v1.1.0), a format for configuration files that people
write by hand. A TOML file has comments, sections and typed values: strings, numbers, booleans, dates and
times, lists, and tables, which hold names and their values.

The parser takes all of TOML 1.1.0. It allocates nothing, opens no file, and names the line and the column
of each mistake.

## Read a file

This is the text of the file:

```toml
# Where the server listens.
[listen]
host = "127.0.0.1"
port = 8443
```

The program gives the parser its memory, and reads each setting by its name:

```zig
/// The largest file that the program reads.
const file_len_max = 64 * 1024;

/// The memory of the parser and of the document: about 25 bytes for each byte of `file_len_max`.
var storage: toml.Storage(file_len_max) = undefined;
```

```zig
fn read_settings(parser: *toml.Parser, source: []const u8) !Settings {
    const document = parser.parse(source) catch |reason| {
        const place = parser.failure();
        std.debug.print("line {d}, column {d}: {s}\n", .{ place.line, place.column, toml.explain(reason) });
        return reason;
    };
    const listen = document.root().get("listen") orelse return error.MissingListen;
    const table = switch (listen.value()) {
        .table => |table| table,
        else => return error.ListenIsNoTable,
    };
    const host = table.get("host") orelse return error.MissingHost;
    const port = table.get("port") orelse return error.MissingPort;
    if (host.value() != .string or port.value() != .integer) return error.WrongType;
    return .{
        .host = host.value().string,
        .port = std.math.cast(u16, port.value().integer) orelse return error.PortOutOfRange,
    };
}
```

```zig
    var parser: toml.Parser = .init(storage.memory(), .{
        .features = stdx.platform.CpuFeatures.detect(),
        .seed = 0,
    });
    const settings = try read_settings(&parser, text);
```

For `port = 80 80`, the program writes `line 1, column 11: a new line must start here`.

A header with two brackets, `[[user]]`, adds one table to a list of tables. This function counts those that
have a name:

```zig
/// Counts the tables of an array of tables that have a name.
fn count_users(document: *const toml.Document) usize {
    const users = document.root().get("user") orelse return 0;
    var count: usize = 0;
    var elements = users.value().array.elements();
    while (elements.next()) |user| {
        if (user.table.get("name") != null) count += 1;
    }
    return count;
}
```

Each example is an excerpt of [`tools/consumer/toml.zig`](../../../tools/consumer/toml.zig), a program that
`zig build test` builds against this tree and runs.

## What it holds

- `Parser`: `init` takes the memory and two options, and `parse` reads one whole document. A parser reads
  as many documents as you like, one after another.
- `Storage(len)`: memory that holds each document of up to `len` bytes. To choose other sizes, fill a
  `Memory` yourself. A document that does not fit gives `error.NoSpaceLeft`.
- `Document`: `root` gives the table that holds the whole document.
- `Table`: `get` finds a member by its name, and `members` gives each one in the order of the file.
- `Member`: its `key`, its `value` and its `position` in the file. The position lets your program point at a
  value that it refuses itself, such as a port that is out of range.
- `Value`: a union of the ten kinds of value. `Array` gives its `elements`.
- `Error`, `explain` and `Parser.failure`: one error for each cause, its words, and its place.

`Options.seed` is any number. If strangers write the files that your program reads, draw it at random when
the program starts. Then nobody can choose names that make a search slow. The seed changes no result.

## Its rules

- A document points into the text and into the parser's memory. Keep both, and don't move the `Document`,
  while you use it. The next `parse` ends the document before it.
- A string with no escape, such as `\n`, stays where it is in the text, and the parser copies nothing.
- Lists and tables may hold each other to any depth. The parser does not recurse, so no file can use up the
  program's stack.
- An integer has 64 bits with a sign, and a larger one is an error. A time keeps nine digits of a second.
- The parser reads a whole text at once, of up to 2 GiB. It does not read a file in pieces.
- It does not write TOML.

`zig build toml-suite -Doracles` runs [toml-test](https://github.com/toml-lang/toml-test), the test suite of
the TOML project, and each of its 720 documents gives the result that the suite asks for.

## Performance

`zig build bench-toml -Doracles` times the parser beside nine others, in C, C++, Rust, Go and Zig. The
charts give the speed of each one over teptris, a parser in C. [`docs/benchmarks.md`](../../../docs/benchmarks.md#toml)
says what it times.

![stdx's TOML against parsers in C, Rust and Go, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/toml-aarch64.svg)


![stdx's TOML against parsers in C, Rust and Go, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/toml-x86_64.svg)
