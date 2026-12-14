# stdx.testing.fuzz_input

`stdx.testing.fuzz_input` writes the corpus of a fuzz property in the form that
`std.testing.Smith` reads ([decision 90](../../../docs/decisions.md)). Only tests call it.

## The fault it prevents

A Smith reads a slice as its length, in four bytes, little-endian, and then that many bytes. So it
reads the first four bytes of plain text as a length, which for most text passes the end. A
property then gets "Wikipedia" as "pedia", and a seed of four bytes or fewer as an empty slice. No
test fails. pepegrillo's lint rule `fuzz-seeds` refuses a corpus of plain text.

## Use

```zig
/// The corpus of a fuzz property whose first read is a slice. Each text is written in the form
/// `std.testing.Smith` reads, so the property reads "Wikipedia" and not "pedia".
const fuzz_corpus = stdx.testing.fuzz_input.slices(&.{ "Wikipedia", "Zg==" });

/// The slice that a fuzz property reads first from `entry`, as `std.testing.fuzz` gives it the
/// entry. It writes the slice into `buffer`.
fn first_slice(entry: []const u8, buffer: []u8) []const u8 {
    var smith: std.testing.Smith = .{ .in = entry };
    return buffer[0..smith.slice(buffer)];
}
```

A test gives the corpus to `std.testing.fuzz` as its `.corpus` option.

- `slices` writes one entry for each text, at compile time.
- `slice` writes one entry, at compile time.
- `slice_into` writes one entry into a buffer, for a seed that a test builds as it runs.
- `value` writes the entry that `smith.value` reads as an unsigned integer.
- `repeat` writes a text a number of times, end to end, at compile time: the text of a seed
  that Zig 0.16 wrote with `**`, which Zig 0.17 removed ([decision 96](../../../docs/decisions.md)).

Each example is an excerpt of [`tools/consumer/main.zig`](../../../tools/consumer/main.zig), a
program that `zig build test` builds against this tree and runs.
