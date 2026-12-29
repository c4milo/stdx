# Benchmarks

stdx's benchmarks time it beside other libraries on GitHub's hosted runners. Each runner gives a CPU
model that can change from job to job: the Arm runner gives a Neoverse N2 or a Neoverse V3. Each
chart names the model of its jobs. Every library of a row runs in the same job, and a result is
stdx's speed over another library's speed in that job ([decision 20](decisions.md)).

Each release runs every benchmark again ([decision 85](decisions.md)). On each release tag the
`bench` workflow runs each benchmark on both runners, once for each codec and for `log`, 5
times for `trace` and for `template`, and 18 times for the regular expressions. It keeps each job's report with the release. The workflow then
draws each chart, compares it with the previous release's reports, attaches it to the release, and
writes it to the branch [`charts`](https://github.com/c4milo/stdx/tree/charts). Each chart on this
page and in each module's README comes from that branch, so it is the latest release's chart.

No page on main gives a count of a chart, since the next release would make it stale. The
[page of the branch `charts`](https://github.com/c4milo/stdx/blob/charts/benchmarks.md) lists the
verdicts of each panel, and each release's notes list the rows that changed.

## How to read a chart

The charts are of five kinds ([decision 85](decisions.md)).

- The compression, JSON, UTF-8, checksum and base 64 charts each draw one job.
  - A bar is stdx's speed in multiples of the baseline that the panel's title names.
  - A blue bar is ahead, a gray bar is level, and an orange bar is behind. A row is level when
    its ratio is inside 5% of 1, or inside the noise where the noise is wider. The noise is the
    spread of the two cells, combined.
  - An encoder's panel plots each library's speed against its compression ratio.
- The log chart draws one job ([decision 91](decisions.md)).
  - A dot is the ns of one record of a strategy, on a logarithmic axis. A dot further left is
    better.
  - The capture's dot is blue. A gray dot is a strategy that formats each record on the thread that
    logs it.
  - A dashed line marks `level off`, a call that writes nothing. Each multiple of the capture is
    net of it.
- The trace chart draws the ns of one span ([Trace](#trace)).
- The template chart draws the median of the jobs on the CPU model that most jobs drew
  ([decision 102](decisions.md)).
  - A dot is a library's time over stdx's time in the same job, on a logarithmic axis. A dot
    further left is faster, and the line at 1 is stdx.
  - The rows of a panel go from the fastest library to the slowest. So a library that is faster than
    stdx stands above it.
- The regular expression charts draw the median of the jobs on the CPU model that most jobs drew.
  - A bar is the median job, and its whisker is a 95% interval of that median.
  - A row is ahead or behind when its interval is above or below 1. It is level when the
    interval holds 1 and stays inside 5% of 1. It is unclear when the interval holds 1 and goes
    past 5%.
  - A row ahead or behind inside 5% is lighter, and a shaded band marks 5% of 1.
- Each chart marks the rows that changed since the previous release.
  - A row's change is its ratio at the release over its ratio at the previous release. With 18
    jobs, each ratio is the median of the jobs. The log chart marks the capture and `into a
    buffer` alone, each as its ratio to `std.fmt` in its job, and compares two releases with one
    Zig version. The template chart marks stdx alone, as its speed over that of askama.
  - A green ▲ after a row's name marks a row 5% or more faster, and a red ▼ one 5% or more
    slower. The change must also pass the noise of both releases: the spread of a row's cells,
    or the half width of its interval.
  - Two releases compare only where both ran on one CPU model. A chart of another model marks
    nothing, and its foot says so.
  - A dashed line marks the row's ratio at the previous release.

## Compression

### DEFLATE, zlib and gzip

`zig build bench-deflate -Doracles` times the gzip decoders of zlib, zlib-ng, libdeflate, Wuffs
and stdx over the corpus files. It also times the gzip encoders of zlib, zlib-ng, libdeflate and
stdx at levels 1, 6 and 9.

![stdx's DEFLATE against its baselines, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/deflate-aarch64.svg)


![stdx's DEFLATE against its baselines, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/deflate-x86_64.svg)


### Zstandard

`zig build bench-zstd -Doracles` times libzstd's decoder and stdx's over frames that libzstd
encodes at level 3. It also times both encoders, stdx at levels 1 and 3.

![stdx's Zstandard against its baselines, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/zstd-aarch64.svg)


![stdx's Zstandard against its baselines, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/zstd-x86_64.svg)


### brotli

`zig build bench-brotli -Doracles` times Google's brotli decoder and stdx's over streams that
Google's encoder writes at quality 11. It also times both encoders, stdx at levels 1 and 5.

![stdx's brotli against its baselines, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/brotli-aarch64.svg)


![stdx's brotli against its baselines, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/brotli-x86_64.svg)


## JSON

`zig build bench-json -Doracles` times the `json` module's decoder and encoder beside simdjson,
yyjson, Zig's std.json, serde_json and Go's jsontext.

![stdx's JSON against its baselines, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/json-aarch64.svg)


![stdx's JSON against its baselines, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/json-x86_64.svg)


## UTF-8

`zig build bench-json -Doracles` also times the `utf8` module's `is_valid` alone, at the width the
runner's features pick, beside simdutf's `validate_utf8`
([decisions 38 and 39](decisions.md)).

![stdx's UTF-8 check against simdutf, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/utf8-aarch64.svg)


![stdx's UTF-8 check against simdutf, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/utf8-x86_64.svg)


## Checksums

`zig build bench-checksum -Doracles` times each CRC-32 and Adler-32 path the CPU runs beside zlib,
Wuffs, libdeflate and zlib-ng, XXH64, and CRC-32C beside std's `std.hash.crc.Crc32Iscsi`, from 64
octets to 1 MiB. The chart shows CRC-32, Adler-32 and XXH64.

![stdx's checksums against its baselines, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/checksum-aarch64.svg)


![stdx's checksums against its baselines, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/checksum-x86_64.svg)


## Base 64

`zig build bench-base64 -Doracles` times base 64 encoding and decoding beside Rust's `base64`
crate, Go's encoding/base64 and Zig's std.base64, from 60 octets to 1 MiB.

![stdx's base64 against its baselines, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/base64-aarch64.svg)


![stdx's base64 against its baselines, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/base64-x86_64.svg)


## Log

`zig build bench-log -Doracles` times what one record of `log` costs the thread that logs it. The
chart gives the ns of one record alone for each strategy: a capture into a ring, `into a buffer`,
`flush when full`, `flush each record`, `std.fmt.bufPrint` and `std.log`'s default `logFn`. The
three strategies with a writer give a logger a writer: over a buffer that nothing flushes, over a
buffer of 4 KiB with a `write` when it is full, and with a `write` of each record. The reports of
v0.8.0 and before name them `format`, `format, write each 4 KiB` and `format and write`, and the
chart reads those names as the new ones. The drain thread still formats and writes each
capture. The report's
table "A capture while a drain thread empties the ring" gives the drain thread's CPU time for each
record. It also gives a capture's ns while a drain thread on another core reads the lines of the
ring.

![What one record of stdx's log costs the thread that logs it, against its baselines, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/log-aarch64.svg)


![What one record of stdx's log costs the thread that logs it, against its baselines, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/log-x86_64.svg)


## Trace

`zig build bench-trace -Doracles` times what one span of `trace` costs the thread that makes it. The
chart gives the ns of the start and the end of one span: not sampled, a child, one that starts a
trace, and a child with 4 attributes. The gray rows are other work to compare: a capture of `log`
with the same values, the two reads of the clock that a program makes for a span, and the encoding
of a span on another thread. One row holds a span and its reads of the clock.

- Each release runs it 5 times on each runner. The chart draws the CPU model that the most jobs
  drew. A dot is the median of those jobs, and each tick is one job.
- The clock is read through libc, and also by Zig's standard library without libc. On arm64, the
  second makes a system call.

No other library runs here, so the chart marks no change between releases.

![What one span of stdx's trace costs, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/trace-aarch64.svg)


![What one span of stdx's trace costs, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/trace-x86_64.svg)


## Pages of HTML

`zig build bench-template -Doracles` times what `template` takes to write three pages: a small page
with a few values, a table of 1,000 rows, and one long text. Beside it stand these libraries:

- Rust: askama, MiniJinja and Handlebars.
- Go: `html/template`, templ and quicktemplate.
- Zig: zt, zmpl and ztl. The row `std print` is `std.Io.Writer.print` with an escape of one byte at a
  time, and no library.

Each library must write the page that stdx writes before it is timed. stdx, zt, zmpl, askama,
templ and quicktemplate turn a page into code when the program is built. MiniJinja, Handlebars, ztl and
`html/template` read it when the program starts, and that is not timed.

- Each release runs it 5 times on each runner. A dot is the median of the jobs, and each tick is one
  job.
- The pages were written for this benchmark, so they can favor stdx.

![stdx's pages of HTML against libraries in Rust, Go and Zig, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/template-aarch64.svg)


![stdx's pages of HTML against libraries in Rust, Go and Zig, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/template-x86_64.svg)


## TOML

`zig build bench-toml -Doracles` times the parse of nine documents, from 485 bytes to 278 KB. Beside
stdx stand these parsers:

- C and C++: teptris, tomlc17 and toml++.
- Rust: toml-spanner, toml and toml_edit.
- Go: go-toml and BurntSushi's toml.
- Zig: z-toml.

Each parser reads the whole text into its own tree of values, and must take the document before it is
timed. The time holds what the parser allocates and frees. stdx allocates nothing, because its caller
gives it memory once.

- The chart leaves out the four slowest.
- Eight documents come from the benchmarks and the sources of toml-spanner, go-toml and toml++. The
  first is stdx's own. stdx was tuned on them, so they can favor it.
- toml_edit also keeps each comment and space, so that a program can write the file again. The others
  drop them.

![stdx's TOML against parsers in C, Rust and Go, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/toml-aarch64.svg)


![stdx's TOML against parsers in C, Rust and Go, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/toml-x86_64.svg)


## XML

`zig build bench-xml -Doracles` times the parse of seven documents, from 207 KB to 543 KB. Beside stdx stand these
parsers:

- C and C++: expat, libxml2 and pugixml.
- Rust: quick-xml, roxmltree and simdxml.

They do different amounts of work:

- stdx, expat and libxml2 check that a document follows XML, and find its namespaces. stdx and expat give
  events, and libxml2 builds a tree.
- quick-xml gives events with namespaces, and leaves out many of XML's checks.
- roxmltree builds a tree with namespaces.
- pugixml builds a tree in a copy of the document. It does not check the document's UTF-8, its characters, its
  namespaces or whether a tag names an attribute twice.
- simdxml lists the places of the tags and of the text. It decodes no text.

The report writes `refused` for a parser that does not take a document. The time holds what the parser allocates
and frees, and for the Rust crates a check of the document's UTF-8. stdx allocates nothing, because its caller
gives it memory once.

- Five documents were made for this benchmark. The others are the source of the XML specification and a
  Japanese translation of its draft of 1997. stdx was tuned on all seven, so they can favor it.
- The report also times stdx with the document in pieces of 16 KiB.
- A chart draws four parsers beside stdx at most. This one leaves out simdxml and roxmltree. The report
  has both.

![stdx's XML against parsers in C, C++ and Rust, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/xml-aarch64.svg)


![stdx's XML against parsers in C, C++ and Rust, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/xml-x86_64.svg)

The report has a second table, of writers. Each writer gets the tags, the attributes and the texts of a document, and
writes them into memory. Before the timing starts, stdx's parser must read the same parts back from each output.

- stdx checks each name, each character and each namespace, and refuses a tag with two attributes of one name.
- quick-xml escapes texts and values, and checks nothing.
- libxml2 escapes texts and values too. Its writer writes into a buffer that the library allocates. Its time includes that
  allocation, and the copy out of the buffer.

The rate counts the bytes that stdx writes.

## Regular expressions

`zig build bench-regex -Doracles` times the `regex` module beside Rust's regex crate, Go's
regexp, mvzr and zig-regex. Each library's answer must equal Go's before it is timed.

- Each release runs it 18 times on each runner. The N2 runner gives one model. The x86-64 chart
  draws the jobs of the model that the most jobs drew, and needs 5 or more of them.
- These patterns were written for this benchmark, and stdx was tuned on them. So they can favor
  stdx.
- Since the runs at commit 1df5f9f, stdx runs each pattern of rebar's sets that leaves `unicode`
  off in bytes (decision 86).

![stdx's regular expressions against libraries in Rust, Go and Zig, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/regex-aarch64.svg)


![stdx's regular expressions against libraries in Rust, Go and Zig, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/regex-x86_64.svg)


### rebar's curated set

The same runs time every benchmark of rebar's curated set whose engines name Go's regexp or RE2,
each under rebar's own model, pattern and haystack.

- rebar's author chose these benchmarks, not this benchmark's
  ([#44](https://github.com/c4milo/stdx/issues/44)).
- Design §8 part 22n then measured every row and changed stdx by what the rows showed. So this set
  is tuned now, as the set above is. It no longer shows how stdx runs on patterns that its tuning
  did not see.
- rebar's author also wrote Rust's regex crate, and rebar's `BIAS.md` says that the set can favor
  that crate.

![stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/regex-rebar-aarch64.svg)


![stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/regex-rebar-x86_64.svg)


### rebar's other benchmarks

The same runs time every benchmark of rebar's definitions outside its curated set and its tests
whose engines name Go's regexp or RE2, each under rebar's own model, pattern and haystack. The README of [`src/regex`](../src/regex/README.md#performance) draws this chart, by
the owner's ruling of 2026-11-23 (decisions 85 and 88).

- The owner ruled on 2026-11-24 to tune stdx on this set, and design §8 part 22q judges each
  change on its rows. So this set is tuned now, as the two sets above are, and it no longer shows
  how stdx runs on patterns that its tuning did not see.
- The runs at commit 1df5f9f are the last that came before any work on these rows
  (`bench/results/2026-11-24-regex-bytes-*`), and the README at commit
  [1744e4a](https://github.com/c4milo/stdx/blob/1744e4a/README.md#regular-expressions) draws
  them. No work on stdx had timed these rows, and no constant was chosen with one
  ([#44](https://github.com/c4milo/stdx/issues/44)). stdx was behind Rust's crate on 90 of the
  181 searches on the N2 there.
- One change came before those runs: the bytes mode, for the answer of
  `unicode/compile/match-every-line-ascii`. It was judged on that answer and on no speed.
- stdx gives no answer on `unicode/codepoints/letters-one`. stdx and Go's regexp count Unicode
  17.0.0's letters, and rebar's count comes from older tables.
- rebar's README says that these benchmarks mostly serve to make Rust's regex crate faster. So the
  set can favor that crate, and not stdx.

![stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, at the latest release, on GitHub's Arm runner](https://raw.githubusercontent.com/c4milo/stdx/charts/regex-rebar-others-aarch64.svg)


![stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, at the latest release, on GitHub's x86-64 runner](https://raw.githubusercontent.com/c4milo/stdx/charts/regex-rebar-others-x86_64.svg)


## Run a benchmark again

1. Run `zig build bench-<name> -Doracles` on a Linux host. The first build with `-Doracles`
   fetches about 265 MB of other libraries and corpora. `bench-json`, `bench-base64`,
   `bench-regex`, `bench-template` and `bench-toml` need cargo and go on the path too, and `bench-xml`
   needs cargo.
2. Or start the `bench` workflow on GitHub, which runs on both hosted runners. Its `base` input
   names a commit to time first in the same job, for an A/B on one CPU. Its `release` input names
   a release tag, and runs every job of that release, as the tag's push does. With `release`,
   its `reports` input names an earlier run for that tag, and the workflow draws that run's
   reports again without a new job.
3. `python3 tools/charts.py <chart> <out.svg> <report>...` draws one chart from a run's reports.

[`CLAUDE.md`](../CLAUDE.md) says what each benchmark times, and
[`docs/performance.md`](performance.md) holds the method.
