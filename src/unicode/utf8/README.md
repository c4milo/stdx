# stdx.unicode.utf8

`stdx.unicode.utf8` is UTF-8 ([RFC 3629](https://www.rfc-editor.org/rfc/rfc3629)). Its folder is
`src/unicode/utf8`. `stdx.encoding.json` and `stdx.regex` read and write characters through it.

## Use

```zig
/// True when `bytes` is UTF-8 whole, checked at the widest vector `features` allow.
fn is_utf8(features: stdx.platform.CpuFeatures, bytes: []const u8) bool {
    return stdx.unicode.utf8.is_valid(bytes, features);
}
```

A text that arrives in pieces goes through `Validator`, which keeps a character that two pieces
split:

```zig
/// True when the pieces of a text, which arrive one after another, are UTF-8 whole together.
fn pieces_are_utf8(pieces: []const []const u8) bool {
    var validator: stdx.unicode.utf8.Validator = .{};
    for (pieces) |piece| {
        for (piece) |byte| {
            if (!validator.accept(byte)) return false;
        }
    }
    return validator.between_characters();
}
```

Each example is an excerpt of [`tools/consumer/main.zig`](../../../tools/consumer/main.zig), a program
that `zig build test` builds against this tree and runs.

## What it holds

- `is_valid`: checks a whole slice at the widest vector the program's `CpuFeatures` allow: 16
  bytes a step on every target, and on x86-64 32 with AVX2 and 64 with AVX-512
  ([decisions 38 and 39](../../../docs/decisions.md)).
  A slice shorter than 32 bytes is tested for ASCII 8 bytes at a time, and any other one byte at
  a time: below that length the vector check costs more than it saves.
- `character_count`: the characters of a slice, its code points, when it is UTF-8 whole, or null.
- `Validator`: checks a text one byte at a time, and keeps a character that two calls split.
  [`spec/lean/Stdx/Utf8.lean`](../../../spec/lean/Stdx/Utf8.lean) proves it against RFC 3629 §4's
  syntax ([decision 28](../../../docs/decisions.md)).
- `character_len`: the bytes of the one character that starts a slice, or null.
- `encoded_len`, `encode` and `encoded`: a code point as UTF-8.
- `decode`: the code point of one character that the program checked.
- `block`: the check of one block of 16, 32 or 64 bytes, for a vector loop of the program's: the
  lanes whose bytes break RFC 3629 §4, given the block before. `cut_character_len` gives the bytes
  of a character that a slice's end cuts.

The module imports `platform` alone, for the type `CpuFeatures` that `is_valid` takes. On x86-64
the wider copies of the check run in variant objects of their own, which the module links
([decision 21](../../../docs/decisions.md)).

## Performance

The chart is the latest release's: one job on each of GitHub's runners, which the `bench` workflow
runs on each release tag. It times `is_valid` over each file whole, at the width the runner's
features pick, beside simdutf's `validate_utf8` in the same job
([decision 38](../../../docs/decisions.md)). A blue bar is ahead, a gray bar is level inside the
noise, and an orange bar is behind. A green ▲ or a red ▼ after a row's name marks a row 5% or more
faster or slower than at the previous release, where both ran on one CPU model.
[The page of the branch `charts`](https://github.com/c4milo/stdx/blob/charts/benchmarks.md) lists the counts of each panel, and
[`docs/benchmarks.md`](../../../docs/benchmarks.md#utf-8) says how to read the chart and run the
benchmark again.

![stdx's UTF-8 check against simdutf, at the latest release, on GitHub's Arm Neoverse N2 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/utf8-aarch64.svg)

<details>
<summary>x86-64: the CPU model of the release's job</summary>

![stdx's UTF-8 check against simdutf, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/utf8-x86_64.svg)

</details>
