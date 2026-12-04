# stdx's benchmarks at v0.6.0

The bench workflow drew these charts from the jobs of [its run](https://github.com/c4milo/stdx/actions/runs/47290499140) for v0.6.0. Each chart marks the rows that changed since v0.5.0, where both ran on one CPU model. [docs/benchmarks.md](https://github.com/c4milo/stdx/blob/main/docs/benchmarks.md) says how to read them and how to run each benchmark again.

## stdx's DEFLATE against its baselines, on Neoverse-N2

![stdx's DEFLATE against its baselines, on Neoverse-N2](deflate-aarch64.svg)

- gzip decoding, in multiples of libdeflate's speed: ahead on 33, level on 3, behind on 3 of 39 files; 0.94 to 1.70
- gzip encoding: speed in multiples of libdeflate's level 6, against compression ratio: no other library's point is both faster and smaller than any of stdx's 3 levels

Since v0.5.0: 0 rows faster and 0 slower by 5% or more, of 42.

## stdx's DEFLATE against its baselines, on AMD EPYC 7763 64-Core Processor

![stdx's DEFLATE against its baselines, on AMD EPYC 7763 64-Core Processor](deflate-x86_64.svg)

- gzip decoding, in multiples of libdeflate's speed: ahead on 24, level on 11, behind on 4 of 39 files; 0.92 to 2.09
- gzip encoding: speed in multiples of libdeflate's level 6, against compression ratio: no other library's point is both faster and smaller than any of stdx's 3 levels

v0.5.0 ran this chart on another CPU model, so it marks no change since v0.5.0.

## stdx's Zstandard against its baselines, on Neoverse-N2

![stdx's Zstandard against its baselines, on Neoverse-N2](zstd-aarch64.svg)

- Zstandard decoding, in multiples of libzstd's speed: ahead on 11, level on 7, behind on 21 of 39 files; 0.92 to 1.10
- Zstandard encoding: speed in multiples of libzstd's level 3, against compression ratio: 2 of stdx's 2 levels have a faster and smaller point: level 1 by libzstd 3; level 3 by libzstd 3

Since v0.5.0: 1 rows faster and 1 slower by 5% or more, of 41.

| Panel | Row | Change |
| --- | --- | --- |
| Zstandard decoding, in multiples of libzstd's speed | http/js-1m | ▼ 7% slower |
| Zstandard encoding: speed in multiples of libzstd's level 3, against compression ratio | stdx level 1 | ▲ 7% faster |

## stdx's Zstandard against its baselines, on AMD EPYC 9V45 96-Core Processor

![stdx's Zstandard against its baselines, on AMD EPYC 9V45 96-Core Processor](zstd-x86_64.svg)

- Zstandard decoding, in multiples of libzstd's speed: ahead on 33, level on 5, behind on 1 of 39 files; 0.92 to 1.39
- Zstandard encoding: speed in multiples of libzstd's level 3, against compression ratio: 2 of stdx's 2 levels have a faster and smaller point: level 1 by libzstd 3; level 3 by libzstd 3

Since v0.5.0: 0 rows faster and 0 slower by 5% or more, of 41.

## stdx's brotli against its baselines, on Neoverse-N2

![stdx's brotli against its baselines, on Neoverse-N2](brotli-aarch64.svg)

- brotli decoding, in multiples of Google's speed: ahead on 38, level on 1, behind on 0 of 39 files; 1.09 to 3.33
- brotli encoding: speed in multiples of Google's quality 5, against compression ratio: no other library's point is both faster and smaller than any of stdx's 2 levels

Since v0.5.0: 0 rows faster and 0 slower by 5% or more, of 41.

## stdx's brotli against its baselines, on AMD EPYC 9V45 96-Core Processor

![stdx's brotli against its baselines, on AMD EPYC 9V45 96-Core Processor](brotli-x86_64.svg)

- brotli decoding, in multiples of Google's speed: ahead on 35, level on 3, behind on 1 of 39 files; 0.96 to 3.87
- brotli encoding: speed in multiples of Google's quality 5, against compression ratio: no other library's point is both faster and smaller than any of stdx's 2 levels

v0.5.0 ran this chart on another CPU model, so it marks no change since v0.5.0.

## stdx's JSON against its baselines, on Neoverse-N2

![stdx's JSON against its baselines, on Neoverse-N2](json-aarch64.svg)

- JSON decoding, in multiples of simdjson's speed: ahead on 8, level on 0, behind on 1 of 9 rows (of 63 workloads, 1 behind); 0.86 to 5.33
- JSON encoding, in multiples of simdjson's speed: ahead on 7, level on 0, behind on 1 of 8 rows (of 62 workloads, 1 behind); 0.79 to 11.18
- TextWriter's methods, in multiples of serde_json's speed: ahead on 8, level on 0, behind on 0 of 8 rows (of 62 workloads, 0 behind); 1.62 to 16.31

Since v0.5.0: 0 rows faster and 0 slower by 5% or more, of 25.

## stdx's JSON against its baselines, on AMD EPYC 7763 64-Core Processor

![stdx's JSON against its baselines, on AMD EPYC 7763 64-Core Processor](json-x86_64.svg)

- JSON decoding, in multiples of simdjson's speed: ahead on 5, level on 3, behind on 1 of 9 rows (of 63 workloads, 1 behind); 0.79 to 5.21
- JSON encoding, in multiples of simdjson's speed: ahead on 7, level on 0, behind on 1 of 8 rows (of 62 workloads, 1 behind); 0.76 to 23.45
- TextWriter's methods, in multiples of serde_json's speed: ahead on 8, level on 0, behind on 0 of 8 rows (of 62 workloads, 0 behind); 1.70 to 35.45

v0.5.0 ran this chart on another CPU model, so it marks no change since v0.5.0.

## stdx's UTF-8 check against its baselines, on Neoverse-N2

![stdx's UTF-8 check against its baselines, on Neoverse-N2](utf8-aarch64.svg)

- UTF-8 validation, in multiples of simdutf's speed: ahead on 8, level on 10, behind on 0 of 18 files; 1.01 to 1.09

Since v0.5.0: 0 rows faster and 0 slower by 5% or more, of 18.

## stdx's UTF-8 check against its baselines, on AMD EPYC 7763 64-Core Processor

![stdx's UTF-8 check against its baselines, on AMD EPYC 7763 64-Core Processor](utf8-x86_64.svg)

- UTF-8 validation, in multiples of simdutf's speed: ahead on 1, level on 13, behind on 4 of 18 files; 0.93 to 1.02

v0.5.0 ran this chart on another CPU model, so it marks no change since v0.5.0.

## stdx's checksums against its baselines, on Neoverse-N2

![stdx's checksums against its baselines, on Neoverse-N2](checksum-aarch64.svg)

- CRC-32 by octets a call, the path the CPU runs, in multiples of libdeflate's speed: ahead on 3, level on 0, behind on 1 of 4 sizes; 0.68 to 1.68
- Adler-32 by octets a call, the path the CPU runs, in multiples of libdeflate's speed: ahead on 2, level on 0, behind on 2 of 4 sizes; 0.67 to 1.31
- XXH64 by octets a call, the path the CPU runs, in multiples of libzstd's speed: ahead on 1, level on 2, behind on 1 of 4 sizes; 0.86 to 1.03

Since v0.5.0: 0 rows faster and 0 slower by 5% or more, of 12.

## stdx's checksums against its baselines, on AMD EPYC 9V45 96-Core Processor

![stdx's checksums against its baselines, on AMD EPYC 9V45 96-Core Processor](checksum-x86_64.svg)

- CRC-32 by octets a call, the path the CPU runs, in multiples of libdeflate's speed: ahead on 0, level on 2, behind on 2 of 4 sizes; 0.79 to 1.00
- Adler-32 by octets a call, the path the CPU runs, in multiples of libdeflate's speed: ahead on 0, level on 1, behind on 3 of 4 sizes; 0.50 to 1.03
- XXH64 by octets a call, the path the CPU runs, in multiples of libzstd's speed: ahead on 0, level on 0, behind on 4 of 4 sizes; 0.67 to 0.83

v0.5.0 ran this chart on another CPU model, so it marks no change since v0.5.0.

## stdx's base64 against its baselines, on Neoverse-N2

![stdx's base64 against its baselines, on Neoverse-N2](base64-aarch64.svg)

- base64 encoding by octets a call, in multiples of Rust's base64 crate's speed: ahead on 4, level on 0, behind on 1 of 5 sizes; 0.84 to 1.19
- base64 decoding by octets a call, in multiples of Rust's base64 crate's speed: ahead on 4, level on 0, behind on 1 of 5 sizes; 0.84 to 1.69

Since v0.5.0: 0 rows faster and 0 slower by 5% or more, of 10.

## stdx's base64 against its baselines, on AMD EPYC 9V45 96-Core Processor

![stdx's base64 against its baselines, on AMD EPYC 9V45 96-Core Processor](base64-x86_64.svg)

- base64 encoding by octets a call, in multiples of Rust's base64 crate's speed: ahead on 5, level on 0, behind on 0 of 5 sizes; 1.26 to 2.92
- base64 decoding by octets a call, in multiples of Rust's base64 crate's speed: ahead on 4, level on 0, behind on 1 of 5 sizes; 0.89 to 3.98

v0.5.0 ran this chart on another CPU model, so it marks no change since v0.5.0.

## stdx's regular expressions against libraries in Rust, Go and Zig, on Neoverse-N2

![stdx's regular expressions against libraries in Rust, Go and Zig, on Neoverse-N2](regex-aarch64.svg)

- search for a literal: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 1 of 6 rows, 5 patterns; geometric mean over these rows 1.37; from 0.93 to 3.57; against Go regexp: ahead on 5, level on 0, behind on 1 of 6; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 5, level on 0, behind on 0 of 5
- search that starts with a class: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 0 of 5 rows, 4 patterns; geometric mean over these rows 1.56; from 1.06 to 2.68; against Go regexp: ahead on 5, level on 0, behind on 0 of 5; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 5, level on 0, behind on 0 of 5
- search of other shapes: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 7, level on 0, behind on 0 of 7 rows, 7 patterns; from 1.06 to 8.14; against Go regexp: ahead on 7, level on 0, behind on 0 of 7; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 4, level on 0, behind on 0 of 4
- a pattern that validates each of 65,536 short texts, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 0 of 5 rows, 5 patterns; geometric mean over these rows 1.49; from 1.33 to 1.60; against Go regexp: ahead on 5, level on 0, behind on 0 of 5; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 2, level on 0, behind on 0 of 2
- the capture groups of each of 65,536 short texts, in multiples of Rust regex's speed: against Rust regex: behind, at 0.966, 0.93 to 0.969; against Go regexp: ahead on 1, level on 0, behind on 0 of 1; mvzr: no pattern timed; zig-regex: ahead on 1, level on 0, behind on 0 of 1
- a pattern compiled and made ready for its first search, in multiples of Rust regex's speed: against Rust regex: ahead on 23, level on 0, behind on 0 of 23 rows, 21 patterns; from 1.08 to 27.15; against Go regexp: ahead on 4, level on 1, behind on 18 of 23; mvzr: ahead on 0, level on 0, behind on 21 of 21; zig-regex: ahead on 1, level on 0, behind on 20 of 21

Since v0.5.0: 0 rows faster and 0 slower by 5% or more, of 47.

## stdx's regular expressions against libraries in Rust, Go and Zig, on AMD EPYC 9V74 80-Core Processor

![stdx's regular expressions against libraries in Rust, Go and Zig, on AMD EPYC 9V74 80-Core Processor](regex-x86_64.svg)

- search for a literal: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 6, level on 0, behind on 0 of 6 rows, 5 patterns; geometric mean over these rows 1.57; from 1.19 to 3.81; against Go regexp: ahead on 6, level on 0, behind on 0 of 6; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 5, level on 0, behind on 0 of 5
- search that starts with a class: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 0 of 5 rows, 4 patterns; geometric mean over these rows 1.61; from 1.08 to 2.74; against Go regexp: ahead on 5, level on 0, behind on 0 of 5; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 5, level on 0, behind on 0 of 5
- search of other shapes: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 7, level on 0, behind on 0 of 7 rows, 7 patterns; from 1.06 to 9.86; against Go regexp: ahead on 7, level on 0, behind on 0 of 7; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 4, level on 0, behind on 0 of 4
- a pattern that validates each of 65,536 short texts, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 0 of 5 rows, 5 patterns; geometric mean over these rows 1.63; from 1.43 to 1.83; against Go regexp: ahead on 5, level on 0, behind on 0 of 5; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 2, level on 0, behind on 0 of 2
- the capture groups of each of 65,536 short texts, in multiples of Rust regex's speed: against Rust regex: behind, at 0.83, 0.82 to 0.84; against Go regexp: ahead on 1, level on 0, behind on 0 of 1; mvzr: no pattern timed; zig-regex: ahead on 1, level on 0, behind on 0 of 1
- a pattern compiled and made ready for its first search, in multiples of Rust regex's speed: against Rust regex: ahead on 23, level on 0, behind on 0 of 23 rows, 21 patterns; from 1.07 to 25.38; against Go regexp: ahead on 4, level on 1, behind on 18 (1 inside 5%) of 23; mvzr: ahead on 0, level on 0, behind on 21 of 21; zig-regex: ahead on 1, level on 0, behind on 20 of 21

Since v0.5.0: 0 rows faster and 0 slower by 5% or more, of 47.

## stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, on Neoverse-N2

![stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, on Neoverse-N2](regex-rebar-aarch64.svg)

- rebar's curated searches, in multiples of Rust regex's speed: against Rust regex: ahead on 27 (2 inside 5%), level on 1, behind on 3 (2 inside 5%) of 31 rows, 31 patterns; geometric mean over these rows 1.61; from 0.94 to 10.26; against Go regexp: ahead on 31, level on 0, behind on 0 of 31
- rebar's curated compiles, in multiples of Rust regex's speed: against Rust regex: ahead on 10, level on 0, behind on 0 of 10 rows, 10 patterns; geometric mean over these rows 5.34; from 3.21 to 9.64; against Go regexp: ahead on 9, level on 0, behind on 1 of 10

Since v0.5.0: 0 rows faster and 1 slower by 5% or more, of 41.

| Panel | Row | Change |
| --- | --- | --- |
| rebar's curated searches | 07-unicode-character-data/parse-line | ▼ 6% slower |

## stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, on AMD EPYC 9V74 80-Core Processor

![stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, on AMD EPYC 9V74 80-Core Processor](regex-rebar-x86_64.svg)

- rebar's curated searches, in multiples of Rust regex's speed: against Rust regex: ahead on 28, level on 0, unclear on 1, behind on 2 of 31 rows, 31 patterns; geometric mean over these rows 1.66; from 0.87 to 12.30; against Go regexp: ahead on 31, level on 0, behind on 0 of 31
- rebar's curated compiles, in multiples of Rust regex's speed: against Rust regex: ahead on 10, level on 0, behind on 0 of 10 rows, 10 patterns; geometric mean over these rows 4.62; from 2.63 to 8.17; against Go regexp: ahead on 9, level on 0, behind on 1 of 10

Since v0.5.0: 0 rows faster and 0 slower by 5% or more, of 41.

## stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, on Neoverse-N2

![stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, on Neoverse-N2](regex-rebar-others-aarch64.svg)

- searches of rebar's imported definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 84 (3 inside 5%), level on 1, behind on 21 (3 inside 5%) of 106 rows, 106 patterns; geometric mean over these rows 1.41; from 0.71 to 102; against Go regexp: ahead on 104, level on 0, behind on 2 of 106
- searches of rebar's opt definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 22 (3 inside 5%), level on 1, behind on 3 of 26 rows, 26 patterns; geometric mean over these rows 1.72; from 0.76 to 33.94; against Go regexp: ahead on 26, level on 0, behind on 0 of 26
- searches of rebar's reported definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 10, level on 0, behind on 2 of 12 rows, 12 patterns; geometric mean over these rows 20.84; from 0.53 to 831; against Go regexp: ahead on 10, level on 0, behind on 2 of 12
- searches of rebar's unicode definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 7 (1 inside 5%), level on 0, behind on 2 (1 inside 5%) of 9 rows, 9 patterns; geometric mean over these rows 1.55; from 0.93 to 5.89; stdx gives no answer on 1: unicode/codepoints/letters-one; against Go regexp: ahead on 9, level on 0, behind on 0 of 9
- searches of rebar's wild definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 8, level on 0, behind on 7 (3 inside 5%) of 15 rows, 15 patterns; geometric mean over these rows 1.53; from 0.72 to 7.13; against Go regexp: ahead on 15, level on 0, behind on 0 of 15
- searches of rebar's other definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 12 (1 inside 5%), level on 0, behind on 1 of 13 rows, 13 patterns; geometric mean over these rows 2.09; from 0.65 to 151; against Go regexp: ahead on 11, level on 0, behind on 1 of 12
- rebar's other compiles, in multiples of Rust regex's speed: against Rust regex: ahead on 15, level on 0, behind on 0 of 15 rows, 15 patterns; geometric mean over these rows 5.09; from 1.43 to 16.78; against Go regexp: ahead on 6, level on 0, behind on 9 of 15

Since v0.5.0: 1 rows faster and 1 slower by 5% or more, of 196.

| Panel | Row | Change |
| --- | --- | --- |
| searches of rebar's unicode definitions | unicode/overlapping-words/english | ▲ 33% faster |
| rebar's other compiles | wild/url/compile | ▼ 10% slower |

## stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, on AMD EPYC 9V74 80-Core Processor

![stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, on AMD EPYC 9V74 80-Core Processor](regex-rebar-others-x86_64.svg)

- searches of rebar's imported definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 88 (9 inside 5%), level on 2, unclear on 1, behind on 15 (2 inside 5%) of 106 rows, 106 patterns; geometric mean over these rows 1.44; from 0.60 to 302; against Go regexp: ahead on 106, level on 0, behind on 0 of 106
- searches of rebar's opt definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 21 (3 inside 5%), level on 2, behind on 3 of 26 rows, 26 patterns; geometric mean over these rows 1.75; from 0.75 to 38.46; against Go regexp: ahead on 26, level on 0, behind on 0 of 26
- searches of rebar's reported definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 10, level on 0, behind on 2 of 12 rows, 12 patterns; geometric mean over these rows 25.01; from 0.81 to 1120; against Go regexp: ahead on 10, level on 0, behind on 2 of 12
- searches of rebar's unicode definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 8 (2 inside 5%), level on 0, behind on 1 of 9 rows, 9 patterns; geometric mean over these rows 1.47; from 0.93 to 4.77; stdx gives no answer on 1: unicode/codepoints/letters-one; against Go regexp: ahead on 8, level on 0, unclear on 1, behind on 0 of 9
- searches of rebar's wild definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 8, level on 1, unclear on 3, behind on 3 of 15 rows, 15 patterns; geometric mean over these rows 1.54; from 0.78 to 7.26; against Go regexp: ahead on 15, level on 0, behind on 0 of 15
- searches of rebar's other definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 13, level on 0, behind on 0 of 13 rows, 13 patterns; geometric mean over these rows 2.42; from 1.05 to 182; against Go regexp: ahead on 12, level on 0, behind on 1 (1 inside 5%) of 13
- rebar's other compiles, in multiples of Rust regex's speed: against Rust regex: ahead on 15, level on 0, behind on 0 of 15 rows, 15 patterns; geometric mean over these rows 4.53; from 1.18 to 16.01; against Go regexp: ahead on 4, level on 0, unclear on 2, behind on 9 of 15

Since v0.5.0: 0 rows faster and 0 slower by 5% or more, of 196.
