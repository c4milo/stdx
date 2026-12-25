# stdx's benchmarks at v0.14.0

The bench workflow drew these charts from the jobs of [its run](https://github.com/c4milo/stdx/actions/runs/51794278127) for v0.14.0. Each chart marks the rows that changed since v0.13.0, where both ran on one CPU model. [docs/benchmarks.md](https://github.com/c4milo/stdx/blob/main/docs/benchmarks.md) says how to read them and how to run each benchmark again.

## stdx's DEFLATE against its baselines, on Neoverse-N2

![stdx's DEFLATE against its baselines, on Neoverse-N2](deflate-aarch64.svg)

- gzip decoding, in multiples of libdeflate's speed: ahead on 22, level on 16, behind on 1 of 39 files; 0.94 to 1.63
- gzip encoding: speed in multiples of libdeflate's level 6, against compression ratio: no other library's point is both faster and smaller than any of stdx's 3 levels

Since v0.13.0: 0 rows faster and 3 slower by 5% or more, of 42.

| Panel | Row | Change |
| --- | --- | --- |
| gzip decoding, in multiples of libdeflate's speed | http/html-1kx1024 | ▼ 5% slower |
| gzip decoding, in multiples of libdeflate's speed | http/json-1kx1024 | ▼ 6% slower |
| gzip decoding, in multiples of libdeflate's speed | http/css-1kx1024 | ▼ 6% slower |

## stdx's DEFLATE against its baselines, on AMD EPYC 9V45 96-Core Processor

![stdx's DEFLATE against its baselines, on AMD EPYC 9V45 96-Core Processor](deflate-x86_64.svg)

- gzip decoding, in multiples of libdeflate's speed: ahead on 18, level on 17, behind on 4 of 39 files; 0.88 to 1.88
- gzip encoding: speed in multiples of libdeflate's level 6, against compression ratio: no other library's point is both faster and smaller than any of stdx's 3 levels

Since v0.13.0: 0 rows faster and 0 slower by 5% or more, of 42.

## stdx's Zstandard against its baselines, on Neoverse-V3

![stdx's Zstandard against its baselines, on Neoverse-V3](zstd-aarch64.svg)

- Zstandard decoding, in multiples of libzstd's speed: ahead on 7, level on 26, behind on 6 of 39 files; 0.93 to 1.18
- Zstandard encoding: speed in multiples of libzstd's level 3, against compression ratio: 2 of stdx's 2 levels have a faster and smaller point: level 1 by libzstd 3; level 3 by libzstd 3

v0.13.0 ran this chart on another CPU model, so it marks no change since v0.13.0.

## stdx's Zstandard against its baselines, on AMD EPYC 7763 64-Core Processor

![stdx's Zstandard against its baselines, on AMD EPYC 7763 64-Core Processor](zstd-x86_64.svg)

- Zstandard decoding, in multiples of libzstd's speed: ahead on 34, level on 5, behind on 0 of 39 files; 0.96 to 1.37
- Zstandard encoding: speed in multiples of libzstd's level 3, against compression ratio: 2 of stdx's 2 levels have a faster and smaller point: level 1 by libzstd 3; level 3 by libzstd 3

v0.13.0 ran this chart on another CPU model, so it marks no change since v0.13.0.

## stdx's brotli against its baselines, on Neoverse-N2

![stdx's brotli against its baselines, on Neoverse-N2](brotli-aarch64.svg)

- brotli decoding, in multiples of Google's speed: ahead on 39, level on 0, behind on 0 of 39 files; 1.08 to 3.32
- brotli encoding: speed in multiples of Google's quality 5, against compression ratio: no other library's point is both faster and smaller than any of stdx's 2 levels

v0.13.0 ran this chart on another CPU model, so it marks no change since v0.13.0.

## stdx's brotli against its baselines, on AMD EPYC 9V45 96-Core Processor

![stdx's brotli against its baselines, on AMD EPYC 9V45 96-Core Processor](brotli-x86_64.svg)

- brotli decoding, in multiples of Google's speed: ahead on 37, level on 1, behind on 1 of 39 files; 0.95 to 3.66
- brotli encoding: speed in multiples of Google's quality 5, against compression ratio: no other library's point is both faster and smaller than any of stdx's 2 levels

v0.13.0 ran this chart on another CPU model, so it marks no change since v0.13.0.

## stdx's JSON against its baselines, on Neoverse-N2

![stdx's JSON against its baselines, on Neoverse-N2](json-aarch64.svg)

- JSON decoding, in multiples of simdjson's speed: ahead on 8, level on 1, behind on 0 of 9 rows (of 63 workloads, 0 behind); 1.02 to 5.33
- JSON encoding, in multiples of simdjson's speed: ahead on 7, level on 0, behind on 1 of 8 rows (of 62 workloads, 1 behind); 0.76 to 10.92
- TextWriter's methods, in multiples of serde_json's speed: ahead on 8, level on 0, behind on 0 of 8 rows (of 62 workloads, 0 behind); 1.27 to 15.93

v0.13.0 ran this chart on another CPU model, so it marks no change since v0.13.0.

## stdx's JSON against its baselines, on Intel(R) Xeon(R) Platinum 8370C CPU @ 2.80GHz

![stdx's JSON against its baselines, on Intel(R) Xeon(R) Platinum 8370C CPU @ 2.80GHz](json-x86_64.svg)

- JSON decoding, in multiples of simdjson's speed: ahead on 3, level on 1, behind on 5 of 9 rows (of 63 workloads, 6 behind); 0.76 to 3.97
- JSON encoding, in multiples of simdjson's speed: ahead on 7, level on 0, behind on 1 of 8 rows (of 62 workloads, 1 behind); 0.76 to 20.39
- TextWriter's methods, in multiples of serde_json's speed: ahead on 8, level on 0, behind on 0 of 8 rows (of 62 workloads, 0 behind); 1.63 to 37.34

v0.13.0 ran this chart on another CPU model, so it marks no change since v0.13.0.

## stdx's UTF-8 check against its baselines, on Neoverse-N2

![stdx's UTF-8 check against its baselines, on Neoverse-N2](utf8-aarch64.svg)

- UTF-8 validation, in multiples of simdutf's speed: ahead on 8, level on 10, behind on 0 of 18 files; 1.01 to 1.09

v0.13.0 ran this chart on another CPU model, so it marks no change since v0.13.0.

## stdx's UTF-8 check against its baselines, on Intel(R) Xeon(R) Platinum 8370C CPU @ 2.80GHz

![stdx's UTF-8 check against its baselines, on Intel(R) Xeon(R) Platinum 8370C CPU @ 2.80GHz](utf8-x86_64.svg)

- UTF-8 validation, in multiples of simdutf's speed: ahead on 17, level on 1, behind on 0 of 18 files; 1.07 to 2.09

v0.13.0 ran this chart on another CPU model, so it marks no change since v0.13.0.

## stdx's checksums against its baselines, on Neoverse-N2

![stdx's checksums against its baselines, on Neoverse-N2](checksum-aarch64.svg)

- CRC-32 by octets a call, the path the CPU runs, in multiples of libdeflate's speed: ahead on 3, level on 0, behind on 1 of 4 sizes; 0.68 to 1.68
- Adler-32 by octets a call, the path the CPU runs, in multiples of libdeflate's speed: ahead on 2, level on 1, behind on 1 of 4 sizes; 0.68 to 1.31
- XXH64 by octets a call, the path the CPU runs, in multiples of libzstd's speed: ahead on 0, level on 3, behind on 1 of 4 sizes; 0.86 to 1.03

Since v0.13.0: 0 rows faster and 0 slower by 5% or more, of 12.

## stdx's checksums against its baselines, on Intel(R) Xeon(R) 6975P-C

![stdx's checksums against its baselines, on Intel(R) Xeon(R) 6975P-C](checksum-x86_64.svg)

- CRC-32 by octets a call, the path the CPU runs, in multiples of libdeflate's speed: ahead on 0, level on 0, behind on 4 of 4 sizes; 0.76 to 0.95
- Adler-32 by octets a call, the path the CPU runs, in multiples of libdeflate's speed: ahead on 0, level on 1, behind on 3 of 4 sizes; 0.55 to 0.97
- XXH64 by octets a call, the path the CPU runs, in multiples of libzstd's speed: ahead on 0, level on 3, behind on 1 of 4 sizes; 0.84 to 1.01

v0.13.0 ran this chart on another CPU model, so it marks no change since v0.13.0.

## stdx's base64 against its baselines, on Neoverse-V3

![stdx's base64 against its baselines, on Neoverse-V3](base64-aarch64.svg)

- base64 encoding by octets a call, in multiples of Rust's base64 crate's speed: ahead on 0, level on 3, behind on 2 of 5 sizes; 0.90 to 0.96
- base64 decoding by octets a call, in multiples of Rust's base64 crate's speed: ahead on 4, level on 0, behind on 1 of 5 sizes; 0.86 to 1.26

v0.13.0 ran this chart on another CPU model, so it marks no change since v0.13.0.

## stdx's base64 against its baselines, on Intel(R) Xeon(R) 6973P-C

![stdx's base64 against its baselines, on Intel(R) Xeon(R) 6973P-C](base64-x86_64.svg)

- base64 encoding by octets a call, in multiples of Rust's base64 crate's speed: ahead on 4, level on 1, behind on 0 of 5 sizes; 0.99 to 1.83
- base64 decoding by octets a call, in multiples of Rust's base64 crate's speed: ahead on 4, level on 1, behind on 0 of 5 sizes; 1.00 to 3.91

v0.13.0 ran this chart on another CPU model, so it marks no change since v0.13.0.

## What one record of stdx's log costs the thread that logs it, on Neoverse-N2

![What one record of stdx's log costs the thread that logs it, on Neoverse-N2](log-aarch64.svg)

- One record alone, ns a record: a dot further left is better: the capture takes 16.8 ns, 4.8 ns over level off; net of level off, each strategy takes this many times the capture: into a buffer 22×; flush when full 24×; flush each record 78×; std.fmt 68×; std.log 84×

Since v0.13.0: 0 rows faster and 0 slower by 5% or more, of 2.

## What one record of stdx's log costs the thread that logs it, on AMD EPYC 9V45 96-Core Processor

![What one record of stdx's log costs the thread that logs it, on AMD EPYC 9V45 96-Core Processor](log-x86_64.svg)

- One record alone, ns a record: a dot further left is better: the capture takes 10.9 ns, 4.8 ns over level off; net of level off, each strategy takes this many times the capture: into a buffer 15×; flush when full 17×; flush each record 75×; std.fmt 56×; std.log 96×

v0.13.0 ran this chart on another CPU model, so it marks no change since v0.13.0.

## What one span of stdx's trace costs, on Neoverse-N2

![What one span of stdx's trace costs, on Neoverse-N2](trace-aarch64.svg)

- One span, ns: a dot further left is better: a child span with 4 attributes takes 16.3 ns, and 84.6 ns with the two reads of the clock that it needs

This chart times no work of another library, so it marks no change since v0.13.0.

## What one span of stdx's trace costs, on INTEL(R) XEON(R) PLATINUM 8573C

![What one span of stdx's trace costs, on INTEL(R) XEON(R) PLATINUM 8573C](trace-x86_64.svg)

- One span, ns: a dot further left is better: a child span with 4 attributes takes 19.8 ns, and 68.6 ns with the two reads of the clock that it needs

This chart times no work of another library, so it marks no change since v0.13.0.

## stdx's template against libraries in Zig, Rust and Go, on Neoverse-N2

![stdx's template against libraries in Zig, Rust and Go, on Neoverse-N2](template-aarch64.svg)

- A small page with a few values, 1 KB: stdx is faster than 9 of 9 libraries
- A table of 1,000 rows, 139 KB: stdx is faster than 9 of 9 libraries
- One long text, 67 KB: stdx is faster than 9 of 9 libraries

v0.13.0 left no reports of this chart, so it marks no change since v0.13.0.

## stdx's template against libraries in Zig, Rust and Go, on AMD EPYC 9V45 96-Core Processor

![stdx's template against libraries in Zig, Rust and Go, on AMD EPYC 9V45 96-Core Processor](template-x86_64.svg)

- A small page with a few values, 1 KB: stdx is faster than 9 of 9 libraries
- A table of 1,000 rows, 139 KB: stdx is faster than 9 of 9 libraries
- One long text, 67 KB: stdx is faster than 7 of 9 libraries, level with MiniJinja, slower than zt

v0.13.0 left no reports of this chart, so it marks no change since v0.13.0.

## stdx's TOML against its baselines, on Neoverse-V3

![stdx's TOML against its baselines, on Neoverse-V3](toml-aarch64.svg)

- TOML parsing by document, in multiples of teptris's speed: ahead on 5, level on 3, behind on 1 of 9 files; 0.75 to 1.58

v0.13.0 left no reports of this chart, so it marks no change since v0.13.0.

## stdx's TOML against its baselines, on INTEL(R) XEON(R) PLATINUM 8573C

![stdx's TOML against its baselines, on INTEL(R) XEON(R) PLATINUM 8573C](toml-x86_64.svg)

- TOML parsing by document, in multiples of teptris's speed: ahead on 6, level on 3, behind on 0 of 9 files; 0.97 to 1.86

v0.13.0 left no reports of this chart, so it marks no change since v0.13.0.

## stdx's regular expressions against libraries in Rust, Go and Zig, on Neoverse-N2

![stdx's regular expressions against libraries in Rust, Go and Zig, on Neoverse-N2](regex-aarch64.svg)

- search for a literal: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 1 of 6 rows, 5 patterns; geometric mean over these rows 1.37; from 0.92 to 3.57; against Go regexp: ahead on 5, level on 0, behind on 1 of 6; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 5, level on 0, behind on 0 of 5
- search that starts with a class: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 0 of 5 rows, 4 patterns; geometric mean over these rows 1.55; from 1.05 to 2.67; against Go regexp: ahead on 5, level on 0, behind on 0 of 5; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 5, level on 0, behind on 0 of 5
- search of other shapes: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 7, level on 0, behind on 0 of 7 rows, 7 patterns; from 1.06 to 8.22; against Go regexp: ahead on 7, level on 0, behind on 0 of 7; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 4, level on 0, behind on 0 of 4
- a pattern that validates each of 65,536 short texts, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 0 of 5 rows, 5 patterns; geometric mean over these rows 1.50; from 1.35 to 1.64; against Go regexp: ahead on 5, level on 0, behind on 0 of 5; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 2, level on 0, behind on 0 of 2
- the capture groups of each of 65,536 short texts, in multiples of Rust regex's speed: against Rust regex: behind, at 0.93, 0.92 to 0.93; against Go regexp: ahead on 1, level on 0, behind on 0 of 1; mvzr: no pattern timed; zig-regex: ahead on 1, level on 0, behind on 0 of 1
- a pattern compiled and made ready for its first search, in multiples of Rust regex's speed: against Rust regex: ahead on 23, level on 0, behind on 0 of 23 rows, 21 patterns; from 1.19 to 28.93; against Go regexp: ahead on 6 (1 inside 5%), level on 1, behind on 16 (1 inside 5%) of 23; mvzr: ahead on 0, level on 0, behind on 21 of 21; zig-regex: ahead on 1, level on 0, behind on 20 of 21

Since v0.13.0: 19 rows faster and 0 slower by 5% or more, of 47.

| Panel | Row | Change |
| --- | --- | --- |
| a pattern compiled and made ready for its first search | an email address | ▲ 24% faster |
| a pattern compiled and made ready for its first search | a UUID | ▲ 24% faster |
| a pattern compiled and made ready for its first search | an IPv4 address | ▲ 6% faster |
| a pattern compiled and made ready for its first search | a field path | ▲ 32% faster |
| a pattern compiled and made ready for its first search | a word | ▲ 8% faster |
| a pattern compiled and made ready for its first search | a word that is not there | ▲ 7% faster |
| a pattern compiled and made ready for its first search | one of four words | ▲ 7% faster |
| a pattern compiled and made ready for its first search | a word in any case | ▲ 6% faster |
| a pattern compiled and made ready for its first search | an href attribute | ▲ 5% faster |
| a pattern compiled and made ready for its first search | a word, second text | ▲ 10% faster |
| a pattern compiled and made ready for its first search | two capitalized words | ▲ 8% faster |
| a pattern compiled and made ready for its first search | a word that ends in ing | ▲ 12% faster |
| a pattern compiled and made ready for its first search | a word in capitals | ▲ 12% faster |
| a pattern compiled and made ready for its first search | a number | ▲ 15% faster |
| a pattern compiled and made ready for its first search | two capitalized words, second text | ▲ 7% faster |
| a pattern compiled and made ready for its first search | a word between two words | ▲ 8% faster |
| a pattern compiled and made ready for its first search | a number before a unit, second text | ▲ 22% faster |
| a pattern compiled and made ready for its first search | a whole word | ▲ 7% faster |
| a pattern compiled and made ready for its first search | a line's first word, second text | ▲ 9% faster |

## stdx's regular expressions against libraries in Rust, Go and Zig, on AMD EPYC 7763 64-Core Processor

![stdx's regular expressions against libraries in Rust, Go and Zig, on AMD EPYC 7763 64-Core Processor](regex-x86_64.svg)

- search for a literal: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 6, level on 0, behind on 0 of 6 rows, 5 patterns; geometric mean over these rows 1.47; from 1.11 to 3.56; against Go regexp: ahead on 6, level on 0, behind on 0 of 6; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 5, level on 0, behind on 0 of 5
- search that starts with a class: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 0 of 5 rows, 4 patterns; geometric mean over these rows 1.54; from 1.07 to 2.65; against Go regexp: ahead on 5, level on 0, behind on 0 of 5; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 5, level on 0, behind on 0 of 5
- search of other shapes: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 7, level on 0, behind on 0 of 7 rows, 7 patterns; from 1.028 to 9.30; against Go regexp: ahead on 7, level on 0, behind on 0 of 7; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 4, level on 0, behind on 0 of 4
- a pattern that validates each of 65,536 short texts, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 0 of 5 rows, 5 patterns; geometric mean over these rows 1.62; from 1.45 to 1.80; against Go regexp: ahead on 5, level on 0, behind on 0 of 5; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 2, level on 0, behind on 0 of 2
- the capture groups of each of 65,536 short texts, in multiples of Rust regex's speed: against Rust regex: behind, at 0.81, 0.80 to 0.83; against Go regexp: ahead on 1, level on 0, behind on 0 of 1; mvzr: no pattern timed; zig-regex: ahead on 1, level on 0, behind on 0 of 1
- a pattern compiled and made ready for its first search, in multiples of Rust regex's speed: against Rust regex: ahead on 23, level on 0, behind on 0 of 23 rows, 21 patterns; from 1.19 to 26.47; against Go regexp: ahead on 7, level on 4, behind on 12 of 23; mvzr: ahead on 0, level on 0, behind on 21 of 21; zig-regex: ahead on 1, level on 0, behind on 20 of 21

v0.13.0 ran this chart on another CPU model, so it marks no change since v0.13.0.

## stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, on Neoverse-N2

![stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, on Neoverse-N2](regex-rebar-aarch64.svg)

- rebar's curated searches, in multiples of Rust regex's speed: against Rust regex: ahead on 27 (3 inside 5%), level on 1, behind on 3 (2 inside 5%) of 31 rows, 31 patterns; geometric mean over these rows 1.61; from 0.93 to 10.27; against Go regexp: ahead on 31, level on 0, behind on 0 of 31
- rebar's curated compiles, in multiples of Rust regex's speed: against Rust regex: ahead on 10, level on 0, behind on 0 of 10 rows, 10 patterns; geometric mean over these rows 5.67; from 3.31 to 10.16; against Go regexp: ahead on 9, level on 0, behind on 1 of 10

Since v0.13.0: 5 rows faster and 2 slower by 5% or more, of 41.

| Panel | Row | Change |
| --- | --- | --- |
| rebar's curated searches | 07-unicode-character-data/parse-line | ▼ 6% slower |
| rebar's curated searches | 09-aws-keys/full | ▼ 7% slower |
| rebar's curated compiles | 04-ruff-noqa/compile-real | ▲ 13% faster |
| rebar's curated compiles | 07-unicode-character-data/compile | ▲ 6% faster |
| rebar's curated compiles | 09-aws-keys/compile-quick | ▲ 7% faster |
| rebar's curated compiles | 10-bounded-repeat/compile-context | ▲ 8% faster |
| rebar's curated compiles | 11-unstructured-to-json/compile | ▲ 7% faster |

## stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, on AMD EPYC 7763 64-Core Processor

![stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, on AMD EPYC 7763 64-Core Processor](regex-rebar-x86_64.svg)

- rebar's curated searches, in multiples of Rust regex's speed: against Rust regex: ahead on 28 (1 inside 5%), level on 0, unclear on 1, behind on 2 (1 inside 5%) of 31 rows, 31 patterns; geometric mean over these rows 1.62; from 0.83 to 11.19; against Go regexp: ahead on 31, level on 0, behind on 0 of 31
- rebar's curated compiles, in multiples of Rust regex's speed: against Rust regex: ahead on 10, level on 0, behind on 0 of 10 rows, 10 patterns; geometric mean over these rows 4.78; from 2.54 to 8.04; against Go regexp: ahead on 9, level on 0, behind on 1 of 10

v0.13.0 ran this chart on another CPU model, so it marks no change since v0.13.0.

## stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, on Neoverse-N2

![stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, on Neoverse-N2](regex-rebar-others-aarch64.svg)

- searches of rebar's imported definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 83 (2 inside 5%), level on 1, behind on 22 (4 inside 5%) of 106 rows, 106 patterns; geometric mean over these rows 1.41; from 0.70 to 102; against Go regexp: ahead on 104, level on 0, behind on 2 of 106
- searches of rebar's opt definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 21 (2 inside 5%), level on 0, behind on 5 (2 inside 5%) of 26 rows, 26 patterns; geometric mean over these rows 1.70; from 0.76 to 33.29; against Go regexp: ahead on 26, level on 0, behind on 0 of 26
- searches of rebar's reported definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 10, level on 0, behind on 2 of 12 rows, 12 patterns; geometric mean over these rows 20.95; from 0.55 to 837; against Go regexp: ahead on 10, level on 0, behind on 2 of 12
- searches of rebar's unicode definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 7 (1 inside 5%), level on 0, behind on 2 (1 inside 5%) of 9 rows, 9 patterns; geometric mean over these rows 1.47; from 0.93 to 4.30; stdx gives no answer on 1: unicode/codepoints/letters-one; against Go regexp: ahead on 9, level on 0, behind on 0 of 9
- searches of rebar's wild definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 8, level on 0, behind on 7 (2 inside 5%) of 15 rows, 15 patterns; geometric mean over these rows 1.51; from 0.71 to 7.07; against Go regexp: ahead on 15, level on 0, behind on 0 of 15
- searches of rebar's other definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 11, level on 1, behind on 1 of 13 rows, 13 patterns; geometric mean over these rows 2.08; from 0.64 to 147; against Go regexp: ahead on 11, level on 0, behind on 1 of 12
- rebar's other compiles, in multiples of Rust regex's speed: against Rust regex: ahead on 15, level on 0, behind on 0 of 15 rows, 15 patterns; geometric mean over these rows 5.42; from 1.45 to 17.16; against Go regexp: ahead on 6, level on 1, behind on 8 of 15

Since v0.13.0: 6 rows faster and 1 slower by 5% or more, of 196.

| Panel | Row | Change |
| --- | --- | --- |
| searches of rebar's wild definitions | wild/ruff/string-quote-prefix | ▼ 13% slower |
| rebar's other compiles | reported/i988-cloudflare-compile/javascript-obfuscation | ▲ 17% faster |
| rebar's other compiles | reported/i988-cloudflare-compile/sql-injection | ▲ 7% faster |
| rebar's other compiles | unicode/compile/fifty-letters-ascii | ▲ 12% faster |
| rebar's other compiles | unicode/compile/match-every-line | ▲ 6% faster |
| rebar's other compiles | unicode/compile/match-every-line-ascii | ▲ 13% faster |
| rebar's other compiles | unicode/compile/negated-class-matches-codepoint | ▲ 15% faster |

## stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, on AMD EPYC 7763 64-Core Processor

![stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, on AMD EPYC 7763 64-Core Processor](regex-rebar-others-x86_64.svg)

- searches of rebar's imported definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 84 (6 inside 5%), level on 4, unclear on 1, behind on 17 (3 inside 5%) of 106 rows, 106 patterns; geometric mean over these rows 1.39; from 0.59 to 328; against Go regexp: ahead on 105, level on 1, behind on 0 of 106
- searches of rebar's opt definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 21 (2 inside 5%), level on 1, behind on 4 of 26 rows, 26 patterns; geometric mean over these rows 1.68; from 0.66 to 34.92; against Go regexp: ahead on 26, level on 0, behind on 0 of 26
- searches of rebar's reported definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 10, level on 0, behind on 2 of 12 rows, 12 patterns; geometric mean over these rows 25.64; from 0.76 to 1159; against Go regexp: ahead on 10, level on 0, behind on 2 of 12
- searches of rebar's unicode definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 8 (2 inside 5%), level on 0, behind on 1 of 9 rows, 9 patterns; geometric mean over these rows 1.46; from 0.88 to 5.15; stdx gives no answer on 1: unicode/codepoints/letters-one; against Go regexp: ahead on 9, level on 0, behind on 0 of 9
- searches of rebar's wild definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 8, level on 1, behind on 6 (1 inside 5%) of 15 rows, 15 patterns; geometric mean over these rows 1.47; from 0.70 to 7.85; against Go regexp: ahead on 15, level on 0, behind on 0 of 15
- searches of rebar's other definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 11, level on 0, behind on 2 of 13 rows, 13 patterns; geometric mean over these rows 2.31; from 0.51 to 177; against Go regexp: ahead on 12, level on 1, behind on 0 of 13
- rebar's other compiles, in multiples of Rust regex's speed: against Rust regex: ahead on 15, level on 0, behind on 0 of 15 rows, 15 patterns; geometric mean over these rows 4.46; from 1.19 to 14.50; against Go regexp: ahead on 5, level on 0, unclear on 2, behind on 8 of 15

v0.13.0 ran this chart on another CPU model, so it marks no change since v0.13.0.
