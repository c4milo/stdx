# stdx.template

`stdx.template` writes pages of HTML from template files. The compiler reads each file and turns it
into the code that you would write by hand: a copy for each run of text, a branch for each optional
part and a loop for each list. The program that runs parses no template, looks no name up and
allocates nothing.

## Write a page

A page is an HTML file, `orders.html`. A name in `{{ }}` is a value that your program gives:

```html
<h1>Orders of {{customer.name}}</h1>
{{#orders}}
<p>{{number}}: {{title}}{{#is_late}} <strong>late</strong>{{/is_late}}</p>
{{/orders}}
{{^orders}}
<p>No orders yet.</p>
{{/orders}}
{{>footer}}
```

Declare the page once, with each file that it can hold:

```zig
const OrdersPage = template.Page(@embedFile("orders.html"), &.{
    .{ .name = "footer", .source = "<footer>A shop</footer>\n" },
});
```

Then write it with your data. The names of the page are the fields of a struct:

```zig
const Order = struct { number: u32, title: []const u8, is_late: bool };
const Customer = struct { name: []const u8 };

/// Writes the page to the body of a response.
fn write_orders(body: *std.Io.Writer, customer: *const Customer, orders: []const Order) !void {
    try OrdersPage.write(body, &.{ .customer = customer, .orders = orders });
}
```

## What a page can hold

The syntax is a part of [Mustache](https://mustache.github.io/mustache.5.html), so editors know it.

| In the page | What it writes |
| --- | --- |
| `{{name}}` | The value: a text, an integer, an enum, or an optional of one, which writes nothing when it is null |
| `{{a.b}}` | The field `b` of the field `a` |
| `{{#name}}...{{/name}}` | The part between, for each item of a list, or once for a value that is true or not null, or for a text that is not empty |
| `{{^name}}...{{/name}}` | The part between, when the list or the text is empty, or the value is false or null |
| `{{.}}` | The item of the list, or the value of the optional |
| `{{>name}}` | Another file |
| `{{! note }}` | Nothing |

- Inside `{{#name}}`, a name is a field of the item first, and then of what surrounds it.
- A line that holds only one of these tags, and not a value, writes nothing, not even its line end.

## Safety

Each value is escaped, always: `&`, `<`, `>`, `"` and `'` become character references. There is no
tag that turns this off.

References do not protect a value everywhere in a page. So these are compile errors:

- a value in a `<script>`, a `<style>` or a comment;
- a value in a tag, outside the quotes of an attribute: write `id="{{id}}"`, and not `id={{id}}`;
- a value in an attribute that holds code or a page: `style`, `srcdoc`, and each name that starts
  with `on`;
- a value in an element whose text a browser reads as it is, such as `<iframe>` or `<xmp>`;
- a section that splits a word of a tag, such as `<p on{{#a}}{{/a}}click="">`.

The compiler reads the page as a browser does, so it finds the same end of each comment, script and
tag.

These are compile errors too: a name that the data does not have, a file that the page was not given,
and a part with no end.

A link needs one more check, because `javascript:` in a link runs a script when a person clicks it.
So a value that starts the address of an `href`, `src`, `action`, `formaction`, `xlink:href` or `data`
is checked when the page is written. It goes out as `about:invalid`, unless its scheme is `https`,
`http`, `mailto` or `tel`, or it has none, as `/orders` has none. A value after the start, as in
`href="/orders/{{id}}"`, needs no check.

> [!IMPORTANT]
> The check stops scripts, and not other sites. In `<script src="{{address}}">` or `<base
> href="{{address}}">`, an address from someone else runs their code with any scheme. Give those a
> value of your own.

## A type that writes its own HTML

Give a type the method `write_html`. Nothing escapes what it writes, so it must write HTML that is
safe. `template.write_text` escapes a text inside such a method.

```zig
/// A price in cents. Its digits and its point need no escape.
const Price = struct {
    cents: u64,

    pub fn write_html(price: *const Price, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        try writer.print("{d}.{d:0>2}", .{ price.cents / 100, price.cents % 100 });
    }
};
```

## Speed

- The compiler joins the text of a page with that of its files, so each run of text is one copy.
- The escape reads and copies 64 bytes at a time while no character needs a reference, and then 16.
- A buffer that holds the whole page is the fastest. A smaller one works, and the page goes out in
  parts.

`zig build bench-template -Doracles` writes the same three pages with stdx and with nine other
libraries: askama, MiniJinja and Handlebars in Rust, `html/template`, templ and quicktemplate in Go,
and zt, zmpl and ztl in Zig. Each library must write the page that stdx writes before it is timed.

The chart is the latest release's. [`docs/benchmarks.md`](../../docs/benchmarks.md#pages-of-html) says
how to read it and run the benchmark again.

![stdx's pages of HTML against libraries in Rust, Go and Zig, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/template-aarch64.svg)

<details>
<summary>x86-64: the CPU model of the release's jobs</summary>

![stdx's pages of HTML against libraries in Rust, Go and Zig, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/template-x86_64.svg)

</details>

## Limits

- The text of a page is fixed when the program compiles. A change to a file needs a new build.
- The Mustache tags `{{{name}}}`, `{{&name}}`, `{{=<% %>=}}` and `{{<name}}` are compile errors.
- `{{>name}}` does not indent the lines of the file that it names.
- A value goes out as it is where it is not UTF-8. `stdx.unicode.utf8` checks a text.
- Files can hold each other 16 deep, and sections 32 deep.
