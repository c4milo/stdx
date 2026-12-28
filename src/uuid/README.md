# stdx.uuid

`stdx.uuid` makes UUIDs of version 7, and reads and writes the text of a UUID of any version
([RFC 9562](https://www.rfc-editor.org/rfc/rfc9562),
[decision 99](../../docs/decisions.md)). A UUID is a number of 128 bits that a program makes on its
own, and that no other program is likely to make.

## Use

```zig
/// The text of a new UUID. A program reads the time and the random bytes from its system.
fn new_uuid(unix_nanoseconds: u64, random: *const [8]u8) [36]u8 {
    const uuid: stdx.uuid.Uuid = .version_7(unix_nanoseconds, random);
    return uuid.write_text();
}
```

`Uuid.parse` reads a text again. Its errors are `InvalidLength`, `InvalidSeparator` and
`InvalidDigit`.

- `Uuid.parse_lowercase` also refuses an uppercase digit. Use it where a program compares or stores the
  texts, so that each UUID has one text.
- `Uuid.to_int` and `Uuid.from_int` turn a UUID into a `u128` and back. The numbers sort as the UUIDs do.

## Why version 7

A UUID of version 4 is random. One of version 7 begins with the time, so new ones sort after old
ones. A database then adds new rows at the end of an index, not at random places in it.

- The first 48 bits are the Unix time in milliseconds.
- The next 12 bits, after the version, are the fraction of the millisecond in 4096 parts. So of two
  UUIDs made 245 ns apart or more, the later one is greater.
- The last 62 bits are random.

## Limits

- stdx reads no clock and no random source. The caller gives both, and the random bytes must come
  from a cryptographically secure source.
- Two UUIDs of the same 245 ns can have either order. So can two UUIDs when the clock steps back.
- A UUID of version 7 shows when it was made. Do not use one as a secret.
- `Uuid.unix_milliseconds` gives the time that a UUID states. Whoever made it chose that time.
