# stdx.encoding.xml

`stdx.encoding.xml` reads [XML](https://www.w3.org/TR/xml/). It gives a document as a sequence of events. An
event is the start of an element with its attributes, some text, the end of an element, and so on. It also reads a
document into your Zig structs.

The parser takes XML 1.0 and XML 1.1, with [namespaces](https://www.w3.org/TR/xml-names/). It takes a document
whole or in pieces. It allocates nothing, opens no file, and says at which line and column a document is wrong.

## Read a document

This is the document:

```text
<?xml version="1.0" encoding="UTF-8"?>
<orders xmlns="urn:example:orders">
  <order id="7">
    <item>bread &amp; butter</item>
    <note>before noon</note>
  </order>
  <order id="8">
    <item>coffee</item>
  </order>
</orders>
```

In these examples, `xml` is `stdx.encoding.xml`, `document` holds the text above, `output` is a
`std.Io.Writer`, and `orders_namespace` is `"urn:example:orders"`. The program gives the parser its memory:

```zig
/// The parser's memory. This document's format has no document type, so the parser needs no memory for one.
var storage: xml.Storage(.{ .declarations = 0, .declarations_len = 0 }) = undefined;
```

```zig
    var parser: xml.Parser = .init(storage.memory(), .{ .features = features, .allow_doctype = false });
    parser.set_input(document);
    try write_items(&parser, &output);
```

`features` is the program's one `stdx.platform.CpuFeatures.detect()`. The program then asks for one event after
another, until `next` gives null:

```zig
/// Writes each item of the orders as a line.
fn write_items(parser: *xml.Parser, output: *std.Io.Writer) !void {
    var in_item = false;
    while (try parser.next()) |event| switch (event) {
        .start_element => |tag| {
            if (tag.name.is(orders_namespace, "order")) {
                try output.print("order {s}\n", .{tag.attribute("", "id") orelse return error.MissingId});
            } else if (tag.name.is(orders_namespace, "item")) {
                in_item = true;
            } else if (tag.name.is(orders_namespace, "note")) {
                parser.skip();
            }
        },
        // The text of one element can come in several events.
        .text => |text| if (in_item) try output.writeAll(text),
        .end_element => |name| if (name.is(orders_namespace, "item")) {
            in_item = false;
            try output.writeByte('\n');
        },
        else => {},
    };
}
```

`skip` passes over the element `note`, whose `end_element` still comes. The program writes these lines:

```text
order 7
bread & butter
order 8
coffee
```

## Read a document into structs

A struct says what the document holds. Each field takes the child element with its name, unless
`xml_fields` says otherwise:

```zig
const Order = struct {
    id: u32,
    items: []const []const u8,
    note: ?[]const u8,

    pub const xml_fields: xml.Fields(Order) = .{ .id = .{ .kind = .attribute }, .items = .{ .name = "item" } };
};

const Orders = struct {
    orders: []const Order,

    pub const xml_fields: xml.Fields(Orders) = .{ .orders = .{ .name = "order" } };
};
```

```zig
    var value_bytes: [4096]u8 = undefined;
    var orders_parser: xml.Parser = .init(storage.memory(), .{ .features = features, .allow_doctype = false });
    orders_parser.set_input(document);
    const orders = try xml.decode_value(Orders, "orders", &orders_parser, &value_bytes);
```

`"orders"` is the local name of the root element, in any namespace. Another name gives
`error.UnexpectedRootElement`. `orders.orders[0].items[0]` is now `bread & butter`. The value keeps its strings and
its lists in `value_bytes`, and points to nothing in the document or in the parser. Memory that is too small gives
`error.NoSpaceLeft`.

A field has one of these types:

| Type of the field | What the document has |
| --- | --- |
| `[]const u8` | Text, with each reference such as `&amp;` replaced |
| `bool` | `true`, `false`, `1` or `0` |
| An integer | Decimal digits, with or without a sign |
| An enum | The name of one of its tags |
| A struct | An element with child elements, attributes or text of its own |
| `[]const T` | An element for each item |
| `?T`, where `T` is no list | The same as `T` |

A string keeps its white space. White space around a boolean, an integer or an enum is ignored.

When the document leaves a field out, the field gets its default value. With no default value, an optional is null, a
list is empty, and any other field gives `error.MissingField`. Two elements for a field that
is no list give `error.DuplicateField`.

An empty element is not left out. It gives an empty string, or `error.TypeMismatch` for a boolean or a number. The text
of the struct's own element is different: an element with no text leaves it out. With no default value, a
`[]const u8` is then empty, and a boolean or a number gives `error.TypeMismatch`.

The decoder passes over the elements and the attributes that the struct does not name, so a service can add some.
Anywhere else, an entity that the parser did not read gives `error.SkippedEntity`.

`xml_fields` has a `FieldOptions` for each field that needs more than its own name:

| Member of `FieldOptions` | What it says |
| --- | --- |
| `kind` | Where the value is: `.element`, `.attribute`, or `.text` for the text of the struct's own element. A struct with a `.text` field has no field for a child element |
| `name` | The local name in the document |
| `namespace` | The namespace. Without it, an element has the namespace of its parent, and an attribute has none |
| `item_name` | The name of each item, for a list whose items are inside an element of their own, as in `<tagSet><item>` |

For a format that writes `vpcId` or `VpcId` where the field is `vpc_id`, declare `pub const xml_name_style:
xml.NameStyle = .camel_case;` or `.pascal_case` in the struct. Each struct has its own `xml_name_style`.

To read a long list with little memory, decode one element at a time. `init_element` takes the `start_element`
that the parser gave last:

```zig
/// Writes one order after another, and keeps one of them in memory at a time.
fn write_orders(parser: *xml.Parser, output: *std.Io.Writer) !void {
    var bytes: [4096]u8 = undefined;
    while (try parser.next()) |event| {
        if (event != .start_element or !event.start_element.name.is(orders_namespace, "order")) continue;
        var decoder: xml.ValueDecoder(Order) = .init_element(event.start_element, &bytes);
        // The value is null only when the document arrives in pieces, and the parser needs the next one.
        const order = (try decoder.decode(parser)).?;
        try output.print("order {d}: {d} items\n", .{ order.id, order.items.len });
    }
}
```

For a document in pieces, start with `ValueDecoder.init`. Call `decode` with the same parser after each `feed` and after
`end_input`, until it gives the value.

After an error, `failed_field` gives the name of the struct's field, or null when the error is about no field.
`Parser.position` gives the place where the decoder found the error. For a wrong text or a missing field, that is the
end tag. For a wrong attribute, it is the start tag.

The compiler refuses a field of any other type, such as a float, an array or a union. For a decimal number, or for an
enum that can get new names, use `[]const u8` and convert the text yourself.

## Read a document in pieces

A document from the network arrives in pieces. `next` gives `needs_input` when it needs the next piece. `feed`
takes as much of a piece as fits, and `end_input` says that no more comes:

```zig
/// Counts the elements of a document that arrives in pieces.
fn count_elements(parser: *xml.Parser, input: *std.Io.Reader) !usize {
    var count: usize = 0;
    while (try parser.next()) |event| switch (event) {
        .start_element => count += 1,
        .needs_input => {
            const piece = input.peekGreedy(1) catch |reason| switch (reason) {
                error.EndOfStream => {
                    parser.end_input();
                    continue;
                },
                error.ReadFailed => return reason,
            };
            input.toss(parser.feed(piece));
        },
        else => {},
    };
    return count;
}
```

## Say where a document is wrong

After an error, `position` gives the place of the mistake, or the start of the tag, comment, processing instruction
or declaration that holds it. For an encoding that the parser does not support, or that differs from the declared
one, it gives the start of the document. For a mistake inside an entity, it gives the place of the reference.
`explain` gives the message:

```zig
/// Reads a document to its end, and says where it is wrong.
fn check(parser: *xml.Parser, output: *std.Io.Writer) !void {
    while (parser.next()) |event| {
        if (event == null) return;
    } else |reason| {
        const place = parser.position();
        try output.print("line {d}, column {d}: {s}\n", .{ place.line, place.column, xml.explain(reason) });
    }
}
```

For an `<item>` that a `</order>` ends, it writes `line 2, column 16: the end tag does not match the element's
start tag`.

Each example is an excerpt of [`tools/consumer/xml.zig`](../../../tools/consumer/xml.zig), a program that `zig
build test` builds against this tree and runs.

## What it holds

- `Parser`: `init` takes the memory and the options, for one document. `set_input` takes a whole document, and
  `feed` and `end_input` take one in pieces. `next` gives the next event.
- `Parser.skip`: passes over the rest of the element that is open.
- `Parser.depth` and `Parser.position`: how many elements are open, and where the last event starts.
- `Parser.parent_namespace`: the namespace of the parent of the innermost open element.
- `Parser.notation` and `Parser.unparsed_entity`: what the document type declares under a name.
- `decode_value` and `ValueDecoder`: read a whole document, or one element, into a struct. `Fields`, `FieldOptions`
  and `NameStyle` map the fields of a struct to names in the document.
- `Event`: a union of the parts of a document. `Name` has a prefix, a local name and a namespace, and
  `Name.is` compares the last two.
- `Storage(limits)`: the memory for the limits that you choose. With the default limits it takes 140 KiB, and
  98 KiB with no memory for a document type.
- `Error` and `explain`: why a document is refused, and the message for it. `ValueDecodeError` adds the errors of a
  document that does not fit the struct.

## Its rules

- The bytes of an event stay until the next call of `next` or `feed`. Copy what you want to keep.
- The text of an element can come in several events, also for a whole document. Join them if you need the whole
  text.
- `set_input` makes no copy of a document of XML 1.0 in UTF-8.
- A column counts bytes of UTF-8, and a line ends at a line feed.

## Limits

`Limits` says how much memory a parser has. A document that passes a limit gives an error:

| Limit | Default | What it counts | Error |
| --- | --- | --- | --- |
| `token_len` | 16 KiB | The bytes of a tag, a comment, a processing instruction or a declaration | `TokenTooLong` |
| `depth` | 256 | The elements that are open | `TooDeep` |
| `attributes` | 256 | The attributes of a tag | `TooManyAttributes` |
| `namespaces` | 64 | The namespace declarations in scope | `TooManyNamespaces` |
| `names_len` | 16 KiB | The bytes of the names and namespaces in use | `NamesTooLong` |
| `decoded_text_len` | 16 KiB | The bytes that the parser writes for one tag, as for `&amp;`, or for one comment, processing instruction or `<!DOCTYPE` | `DecodedTextTooLong` |
| `declarations` | 256 | The declarations of the document type | `TooManyDeclarations` |
| `declarations_len` | 16 KiB | The bytes of those declarations | `TooManyDeclarations` |

`token_len` applies to a document in pieces, in UTF-16 or of XML 1.1. It may be 0 for a program that never calls
`feed`. The parser then refuses UTF-16 and XML 1.1 with `TokenTooLong`. Text can be of any length.

Two limits are fixed. At most 32 entities may be open inside each other, or the document gives `EntitiesTooDeep`. A
content model may have at most 256 parentheses inside each other, or the document gives `TooManyDeclarations`.

A struct for `ValueDecoder` may have at most 128 fields, or the program does not compile.

## Untrusted documents

- The parser never opens a file or an address. An external entity in the text comes as the event
  `skipped_entity`, and your program decides what to do. XML does not allow one in the value of an attribute, and
  the parser refuses it there.
- A short document can name entities that expand to gigabytes. `Options.entity_bytes_max` limits what the
  entities and the default attributes of a document may add to it. It is 8 MiB unless you choose otherwise.
- Only a document type can declare entities. If your format has none, set `.allow_doctype = false`.
- The parser does not recurse, so nested elements cannot overflow the stack.

## What it does not do

- It does not validate. It reads the document type for the entities, the defaults of attributes and their
  types, but it does not check the elements against it.
- It reads UTF-8 and UTF-16. UTF-16 needs its byte order mark. A document that declares another encoding,
  such as ISO-8859-1, gives `error.UnsupportedEncoding`.
- It does not read the external part of a document type. When a document has one, an attribute may miss its
  default, and nothing says so. A default can declare a namespace, so the namespace of a name can then be wrong.
  `Attribute.has_skipped_entity` tells when a value leaves an entity out. In the name of a namespace, such an
  entity gives `error.SkippedEntityInNamespace`.
- It does not write XML.

`zig build xml-suite -Doracles` runs the
[conformance test suite](https://www.w3.org/XML/Test/) of the W3C. The parser refuses 1,091 documents that
are not well-formed, and takes 1,028 that are. The step does not judge 153 others:

- 88 are wrong only in an external entity.
- 33 have another encoding.
- 32 have an error that a parser may ignore.

It leaves out the 313 tests of editions before the fifth.

## Performance

The parser compares 16 bytes at a time with SSE2 or NEON to find the end of a text, a value or a name.

`zig build bench-xml -Doracles` times it beside six others, in C, C++ and Rust. The charts show stdx,
pugixml, quick-xml and libxml2 as multiples of the speed of expat, a parser in C that many programs use. In the
first run ([x86-64](../../../bench/results/2026-12-29-xml-x86_64.md),
[Arm](../../../bench/results/2026-12-29-xml-aarch64.md)), stdx was faster than quick-xml, expat, libxml2 and
roxmltree on each document. pugixml and simdxml were faster than stdx, and leave out checks that XML asks for.
[`docs/benchmarks.md`](../../../docs/benchmarks.md#xml) says what the benchmark times.

![stdx's XML against parsers in C, C++ and Rust, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/xml-aarch64.svg)


![stdx's XML against parsers in C, C++ and Rust, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/xml-x86_64.svg)
