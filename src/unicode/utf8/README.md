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
