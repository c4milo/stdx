# stdx.bytes

`stdx.bytes` holds two checks for a program that reads or writes a struct as its bytes in memory
([decision 103](../../docs/decisions.md)).

## Use

```zig
/// A record as a file holds it. A later version can use the reserved bytes.
const Record = extern struct {
    id: u64,
    len: u32,
    reserved: [4]u8,

    comptime {
        std.debug.assert(stdx.bytes.no_padding(Record));
    }

    fn valid(record: *const Record) bool {
        return stdx.bytes.zeroed(&record.reserved);
    }
};
```

- `zeroed` tells whether each byte of a slice is zero. An empty slice passes.
- `no_padding` tells whether each byte of a type in memory belongs to a field. A byte of padding has
  no defined value, so a type with padding gives a different checksum for equal values.

## Limits

- `zeroed` ends at the first part that is not zero, so its time depends on the bytes. Do not use it on
  a secret.
- `no_padding` refuses a type with a float, because two floats can be equal with different bytes.
