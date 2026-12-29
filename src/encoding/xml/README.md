# stdx.encoding.xml

`stdx.encoding.xml` reads and writes [XML](https://www.w3.org/TR/xml/). It gives a document as a sequence of
events. An event is the start of an element with its attributes, some text, the end of an element, and so on. It also
reads a document into your Zig structs, and writes one from them.

It takes XML 1.0 and XML 1.1, with [namespaces](https://www.w3.org/TR/xml-names/). It reads and writes a document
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

## Write structs as a document

`encode_value` writes a struct as a document, by the same names that `decode_value` reads. `"orders"` is the name of
the root element, and the option `namespace` is its namespace:

```zig
    var document_bytes: [4096]u8 = undefined;
    const order: Order = .{ .id = 7, .items = &.{"bread & butter"}, .note = null };
    const new_orders: Orders = .{ .orders = &.{order} };
    const new_document = try xml.encode_value(Orders, "orders", &new_orders, &document_bytes, .{ .features = features, .namespace = orders_namespace });
```

`new_document` is this text:

```text
<?xml version="1.0" encoding="UTF-8"?><orders xmlns="urn:example:orders"><order id="7"><item>bread &amp; butter</item></order></orders>
```

The encoder leaves out an optional that is null, an empty text of the kind `.text`, and a list with no items.
`decode_value` then gives the field its default value, or a null, an empty text or an empty list when it has none. So
a null, an empty text or an empty list does not come back when the field has another default. An empty text of the
kind `.text` in an optional comes back as null when the field has no other default. A list with `item_name` keeps its
own element when it has no items. An attribute with a namespace gets a prefix and its declaration, but the prefix
`xml` needs no declaration. The attributes of one element that share a namespace share both.

`encode_value` gives an error for a value that XML cannot hold, such as a string with the character U+0000. A document
that does not fit in the buffer gives `error.NoSpaceLeft`. To know which field was refused, use a `ValueEncoder`. After an
error, `failed_field()` gives the name of the field, or null for the root element.

`ValueEncoder(T)` also writes a struct in pieces:

1. Declare one as `undefined`, and call `init` with the name of the root element and the options. Do not move it after
   that.
2. Call `encode` with a pointer to the value and a buffer, and send the bytes that it wrote. Call it again with the same
   value until its `status` is `.done`. Do not change the value before that.

## Write a document without structs

A `DocumentWriter` has a method for each part of a document. It keeps the names of the open elements in memory that
the program gives:

```zig
/// The memory of an encoder. This document has two elements inside each other.
var encoder_storage: xml.EncoderStorage(.{ .depth = 2 }) = undefined;
```

```zig
    var writer: xml.DocumentWriter = .init(&document_bytes, encoder_storage.memory(), .{ .features = features });
    try writer.start_element("policy");
    try writer.attribute("xmlns:x", "urn:example:policy");
    try writer.attribute("x:state", "on");
    try writer.text_element("rule", "size < 10");
    try writer.start_element("default");
    try writer.end_element();
    try writer.end_element();
    const policy = writer.written();
```

The methods that write a part are `doctype`, `start_element`, `attribute`, `text`, `end_element`, `text_element`,
`comment` and `processing_instruction`. `write` takes a `Token` in place of these. `text_element` writes an element
that holds a text alone. The attributes of an element come directly after its `start_element`.

To put an element in a namespace, write the attribute `xmlns` with the namespace as its value. To use a prefix `x`, name
the element `x:policy`, and write the attribute `xmlns:x`. The prefix `xml` needs no declaration.

A document that does not fit gives `error.NoSpaceLeft`. `written` gives the whole document. It stops the program when the
root element has not ended, or when a call gave an error. `document_bytes` is the buffer of the example before, so the
first document is gone.

`policy` is this text:

```text
<?xml version="1.0" encoding="UTF-8"?><policy xmlns:x="urn:example:policy" x:state="on"><rule>size &lt; 10</rule><default/></policy>
```

## Write a document to a stream

An `Encoder` writes a document of any length, one `Token` after another. Each method that writes a part, except
`text_element`, has a member of `Token`. `encode` writes as much of a token as the output holds. When its status is
`needs_space`, call it again with the same token:

```zig
/// Writes one token. The stream sends what its buffer holds each time that it is full.
fn write_token(encoder: *xml.Encoder, output: *std.Io.Writer, token: xml.Token) !void {
    while (true) {
        const progress = try encoder.encode(token, try output.writableSliceGreedy(1));
        output.advance(progress.written);
        if (progress.status == .done) return;
    }
}
```

```zig
/// Writes the tokens of a document of any length to a stream.
fn write_names(encoder: *xml.Encoder, output: *std.Io.Writer, names: []const []const u8) !void {
    try write_token(encoder, output, .{ .start_element = "names" });
    for (names) |name| {
        try write_token(encoder, output, .{ .start_element = "name" });
        try write_token(encoder, output, .{ .text = name });
        try write_token(encoder, output, .end_element);
    }
    try write_token(encoder, output, .end_element);
}
```

`stream` is a `*std.Io.Writer` with a buffer. After the last token, flush it:

```zig
    var encoder: xml.Encoder = .init(encoder_storage.memory(), .{ .features = features, .xml_declaration = false });
    try write_names(&encoder, stream, &.{ "Ada & Grace", "Edsger" });
    try stream.flush();
```

The stream then has this text:

```text
<names><name>Ada &amp; Grace</name><name>Edsger</name></names>
```

A prefix with no declaration gives its error at the token after the tag, since a declaration can follow the name that
uses it. An error is final: each later call gives the same error. The stream may already have sent the start of the
document, so close the connection, or tell the receiver in another way.

Each example is an excerpt of [`tools/consumer/xml.zig`](../../../tools/consumer/xml.zig), a program that `zig
build test` builds against this tree and runs.

## Options of the encoders

- `xml_declaration`: write `<?xml version="1.0" encoding="UTF-8"?>` first. It is on by default. XML 1.1 requires it, so
  `init` stops the program when it is false for that version.
- `version`: `.@"1.0"` or `.@"1.1"`. A document of XML 1.1 can also hold the control characters that XML 1.0
  refuses, except U+0000. These are the ones below U+0020 other than the tab, the line feed and the carriage return. Few
  programs read such a document.
- `namespaces`, for `Encoder` and `DocumentWriter`: check prefixes and declarations. It is on by default. Without it, a
  colon is a character of a name like another.
- `namespace`, for `encode_value` and `ValueEncoder`: the namespace of the root element. By default it has none.

## What it holds

- `Parser`: `init` takes the memory and the options, for one document. `set_input` takes a whole document, and
  `feed` and `end_input` take one in pieces. `next` gives the next event.
- `Parser.skip`: passes over the rest of the element that is open.
- `Parser.depth` and `Parser.position`: how many elements are open, and where the last event starts.
- `Parser.parent_namespace`: the namespace of the parent of the innermost open element.
- `Parser.notation` and `Parser.unparsed_entity`: what the document type declares under a name.
- `decode_value` and `ValueDecoder`: read a whole document, or one element, into a struct. `Fields`, `FieldOptions`
  and `NameStyle` map the fields of a struct to names in the document.
- `encode_value` and `ValueEncoder`: write a struct as a document, whole or in pieces.
- `DocumentWriter`: writes a document into one buffer, with a method for each part.
- `Encoder`: writes a document in pieces, one `Token` after another.
- `EncoderStorage(limits)`: the memory of an `Encoder` or a `DocumentWriter`.
- `Event`: a union of the parts of a document. `Name` has a prefix, a local name and a namespace, and
  `Name.is` compares the last two.
- `Storage(limits)`: the memory for the limits that you choose. With the default limits it takes 140 KiB, and
  98 KiB with no memory for a document type.
- `Error` and `explain`: why a document is refused, and the message for it. `ValueDecodeError` adds the errors of a
  document that does not fit the struct. `EncodeError` and `ValueEncodeError` say why a token or a value is refused.

## Its rules

- The bytes of an event stay until the next call of `next` or `feed`. Copy what you want to keep.
- The text of an element can come in several events, also for a whole document. Join them if you need the whole
  text.
- `set_input` makes no copy of a document of XML 1.0 in UTF-8.
- A column counts bytes of UTF-8, and a line ends at a line feed.

What the encoder writes, the parser reads back as the same names, values and texts:

- In a text and in the value of an attribute, it writes `&`, `<`, `>` and a carriage return as references. In a value,
  it also writes a quote, a tab and a line feed as references. A parser would read most of them as markup or as other
  white space. The sequence `]]>` is not allowed in a text, so each `>` is a reference.
- In XML 1.1, it also writes the other control characters and U+2028 as references.
- A comment and a processing instruction cannot hold a reference. So a carriage return in one gives an error, and in
  XML 1.1 each of those other characters does too.
- It refuses what XML cannot hold, and `EncodeError` has an error for each case. Examples are the character U+0000, a
  name with a space, two attributes of one name, and a prefix with no declaration.
- A struct that can never be written does not compile, such as one with a field whose name is not a name
  of XML. A name with a colon does not compile either. So give `decode_value` a parser that applies namespaces, as it does
  by default, when the document has prefixes.
- A token in a place that XML does not allow, such as a text outside the root element, is a mistake of the program.
  It stops the program.
- It adds no white space between elements, since a parser would read it as text.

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

An encoder has the limits of `EncoderLimits`: `depth`, `attributes`, `namespaces` and `names_len`. Each has the
default and the error of the table. In `names_len`, the names of attributes count for one tag alone. `ValueEncoder`
needs no memory from the program, and writes at most 64 structs and lists inside each other. A deeper value gives
`TooDeep`.

A struct for `ValueDecoder` or `ValueEncoder` may have at most 128 fields, and an integer at most 128 bits. A type
that passes one of them does not compile.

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
- It writes UTF-8 alone. A document type that it writes has no declarations inside it. It writes no `<![CDATA[`, and
  no spaces that indent the elements.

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
