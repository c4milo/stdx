# stdx's benchmarks at v0.10.0

The bench workflow drew these charts from the jobs of [its run](https://github.com/c4milo/stdx/actions/runs/48990963291) for v0.10.0. Each chart marks the rows that changed since v0.9.0, where both ran on one CPU model. [docs/benchmarks.md](https://github.com/c4milo/stdx/blob/main/docs/benchmarks.md) says how to read them and how to run each benchmark again.

## stdx's DEFLATE against its baselines, on Neoverse-N2

![stdx's DEFLATE against its baselines, on Neoverse-N2](deflate-aarch64.svg)

- gzip decoding, in multiples of libdeflate's speed: ahead on 22, level on 16, behind on 1 of 39 files; 0.94 to 1.70
- gzip encoding: speed in multiples of libdeflate's level 6, against compression ratio: no other library's point is both faster and smaller than any of stdx's 3 levels

Since v0.9.0: 0 rows faster and 0 slower by 5% or more, of 42.

## stdx's DEFLATE against its baselines, on AMD EPYC 9V74 80-Core Processor

![stdx's DEFLATE against its baselines, on AMD EPYC 9V74 80-Core Processor](deflate-x86_64.svg)

- gzip decoding, in multiples of libdeflate's speed: ahead on 23, level on 11, behind on 5 of 39 files; 0.84 to 2.06
- gzip encoding: speed in multiples of libdeflate's level 6, against compression ratio: no other library's point is both faster and smaller than any of stdx's 3 levels

v0.9.0 ran this chart on another CPU model, so it marks no change since v0.9.0.

## stdx's Zstandard against its baselines, on Neoverse-N2

![stdx's Zstandard against its baselines, on Neoverse-N2](zstd-aarch64.svg)

- Zstandard decoding, in multiples of libzstd's speed: ahead on 3, level on 29, behind on 7 of 39 files; 0.92 to 1.09
- Zstandard encoding: speed in multiples of libzstd's level 3, against compression ratio: 2 of stdx's 2 levels have a faster and smaller point: level 1 by libzstd 3; level 3 by libzstd 3

Since v0.9.0: 1 rows faster and 0 slower by 5% or more, of 41.

| Panel | Row | Change |
| --- | --- | --- |
| Zstandard decoding, in multiples of libzstd's speed | canterbury-large/world192.txt | ▲ 7% faster |

## stdx's Zstandard against its baselines, on Intel(R) Xeon(R) 6975P-C

![stdx's Zstandard against its baselines, on Intel(R) Xeon(R) 6975P-C](zstd-x86_64.svg)

- Zstandard decoding, in multiples of libzstd's speed: ahead on 24, level on 14, behind on 1 of 39 files; 0.93 to 1.29
- Zstandard encoding: speed in multiples of libzstd's level 3, against compression ratio: 2 of stdx's 2 levels have a faster and smaller point: level 1 by libzstd 3; level 3 by libzstd 3

Since v0.9.0: 0 rows faster and 0 slower by 5% or more, of 41.

## stdx's brotli against its baselines, on Neoverse-N2

![stdx's brotli against its baselines, on Neoverse-N2](brotli-aarch64.svg)

- brotli decoding, in multiples of Google's speed: ahead on 39, level on 0, behind on 0 of 39 files; 1.09 to 3.33
- brotli encoding: speed in multiples of Google's quality 5, against compression ratio: no other library's point is both faster and smaller than any of stdx's 2 levels

v0.9.0 ran this chart on another CPU model, so it marks no change since v0.9.0.

## stdx's brotli against its baselines, on Intel(R) Xeon(R) 6973P-C

![stdx's brotli against its baselines, on Intel(R) Xeon(R) 6973P-C](brotli-x86_64.svg)

- brotli decoding, in multiples of Google's speed: ahead on 35, level on 4, behind on 0 of 39 files; 0.97 to 2.79
- brotli encoding: speed in multiples of Google's quality 5, against compression ratio: no other library's point is both faster and smaller than any of stdx's 2 levels

v0.9.0 ran this chart on another CPU model, so it marks no change since v0.9.0.

## stdx's JSON against its baselines, on Neoverse-N2

![stdx's JSON against its baselines, on Neoverse-N2](json-aarch64.svg)

- JSON decoding, in multiples of simdjson's speed: ahead on 8, level on 1, behind on 0 of 9 rows (of 63 workloads, 0 behind); 1.02 to 5.37
- JSON encoding, in multiples of simdjson's speed: ahead on 6, level on 1, behind on 1 of 8 rows (of 62 workloads, 1 behind); 0.79 to 10.79
- TextWriter's methods, in multiples of serde_json's speed: ahead on 8, level on 0, behind on 0 of 8 rows (of 62 workloads, 0 behind); 1.65 to 15.97

Since v0.9.0: 2 rows faster and 2 slower by 5% or more, of 25.

| Panel | Row | Change |
| --- | --- | --- |
| JSON decoding, in multiples of simdjson's speed | qlog records, JSON text sequence | ▲ 9% faster |
| JSON decoding, in multiples of simdjson's speed | messages: 11 string members | ▲ 17% faster |
| JSON decoding, in multiples of simdjson's speed | corpus texts as strings (17) | ▼ 24% slower |
| JSON decoding, in multiples of simdjson's speed | string: dickens as Cyrillic and CJK | ▼ 13% slower |

## stdx's JSON against its baselines, on Intel(R) Xeon(R) 6975P-C

![stdx's JSON against its baselines, on Intel(R) Xeon(R) 6975P-C](json-x86_64.svg)

- JSON decoding, in multiples of simdjson's speed: ahead on 3, level on 1, behind on 5 of 9 rows (of 63 workloads, 7 behind); 0.62 to 3.61
- JSON encoding, in multiples of simdjson's speed: ahead on 6, level on 1, behind on 1 of 8 rows (of 62 workloads, 1 behind); 0.89 to 17.08
- TextWriter's methods, in multiples of serde_json's speed: ahead on 8, level on 0, behind on 0 of 8 rows (of 62 workloads, 0 behind); 1.65 to 29.27

Since v0.9.0: 2 rows faster and 3 slower by 5% or more, of 25.

| Panel | Row | Change |
| --- | --- | --- |
| JSON decoding, in multiples of simdjson's speed | messages: 11 string members | ▲ 20% faster |
| JSON decoding, in multiples of simdjson's speed | corpus texts as strings (17) | ▼ 34% slower |
| JSON decoding, in multiples of simdjson's speed | string: dickens as Cyrillic and CJK | ▼ 34% slower |
| JSON encoding, in multiples of simdjson's speed | corpus texts as strings (17) | ▲ 7% faster |
| TextWriter's methods, in multiples of serde_json's speed | corpus texts as strings (17) | ▼ 8% slower |

## stdx's UTF-8 check against its baselines, on Neoverse-N2

![stdx's UTF-8 check against its baselines, on Neoverse-N2](utf8-aarch64.svg)

- UTF-8 validation, in multiples of simdutf's speed: ahead on 7, level on 11, behind on 0 of 18 files; 1.01 to 1.09

Since v0.9.0: 0 rows faster and 0 slower by 5% or more, of 18.

## stdx's UTF-8 check against its baselines, on Intel(R) Xeon(R) 6975P-C

![stdx's UTF-8 check against its baselines, on Intel(R) Xeon(R) 6975P-C](utf8-x86_64.svg)

- UTF-8 validation, in multiples of simdutf's speed: ahead on 18, level on 0, behind on 0 of 18 files; 1.14 to 1.50

Since v0.9.0: 0 rows faster and 1 slower by 5% or more, of 18.

| Panel | Row | Change |
| --- | --- | --- |
| UTF-8 validation, in multiples of simdutf's speed | string: silesia/nci | ▼ 6% slower |

## stdx's checksums against its baselines, on Neoverse-N2

![stdx's checksums against its baselines, on Neoverse-N2](checksum-aarch64.svg)

- CRC-32 by octets a call, the path the CPU runs, in multiples of libdeflate's speed: ahead on 3, level on 0, behind on 1 of 4 sizes; 0.68 to 1.68
- Adler-32 by octets a call, the path the CPU runs, in multiples of libdeflate's speed: ahead on 2, level on 1, behind on 1 of 4 sizes; 0.67 to 1.31
- XXH64 by octets a call, the path the CPU runs, in multiples of libzstd's speed: ahead on 0, level on 3, behind on 1 of 4 sizes; 0.86 to 1.02

Since v0.9.0: 0 rows faster and 1 slower by 5% or more, of 12.

| Panel | Row | Change |
| --- | --- | --- |
| CRC-32 by octets a call, the path the CPU runs, in multiples of libdeflate's speed | 1048576 | ▼ 6% slower |

## stdx's checksums against its baselines, on AMD EPYC 7763 64-Core Processor

![stdx's checksums against its baselines, on AMD EPYC 7763 64-Core Processor](checksum-x86_64.svg)

- CRC-32 by octets a call, the path the CPU runs, in multiples of libdeflate's speed: ahead on 0, level on 3, behind on 1 of 4 sizes; 0.66 to 1.00
- Adler-32 by octets a call, the path the CPU runs, in multiples of libdeflate's speed: ahead on 2, level on 0, behind on 2 of 4 sizes; 0.72 to 1.19
- XXH64 by octets a call, the path the CPU runs, in multiples of libzstd's speed: ahead on 0, level on 3, behind on 1 of 4 sizes; 0.83 to 1.00

Since v0.9.0: 0 rows faster and 0 slower by 5% or more, of 12.

## stdx's base64 against its baselines, on Neoverse-N2

![stdx's base64 against its baselines, on Neoverse-N2](base64-aarch64.svg)

- base64 encoding by octets a call, in multiples of Rust's base64 crate's speed: ahead on 4, level on 0, behind on 1 of 5 sizes; 0.85 to 1.19
- base64 decoding by octets a call, in multiples of Rust's base64 crate's speed: ahead on 4, level on 0, behind on 1 of 5 sizes; 0.84 to 1.69

Since v0.9.0: 0 rows faster and 0 slower by 5% or more, of 10.

## stdx's base64 against its baselines, on Intel(R) Xeon(R) 6975P-C

![stdx's base64 against its baselines, on Intel(R) Xeon(R) 6975P-C](base64-x86_64.svg)

- base64 encoding by octets a call, in multiples of Rust's base64 crate's speed: ahead on 4, level on 1, behind on 0 of 5 sizes; 1.02 to 1.85
- base64 decoding by octets a call, in multiples of Rust's base64 crate's speed: ahead on 4, level on 1, behind on 0 of 5 sizes; 0.98 to 3.90

Since v0.9.0: 0 rows faster and 0 slower by 5% or more, of 10.

## What one record of stdx's log costs the thread that logs it, on Neoverse-N2

![What one record of stdx's log costs the thread that logs it, on Neoverse-N2](log-aarch64.svg)

- One record alone, ns a record: a dot further left is better: the capture takes 17.5 ns, 5.4 ns over level off; net of level off, each strategy takes this many times the capture: into a buffer 19×; flush when full 21×; flush each record 70×; std.fmt 61×; std.log 75×

Since v0.9.0: 0 rows faster and 0 slower by 5% or more, of 2.

## What one record of stdx's log costs the thread that logs it, on Intel(R) Xeon(R) 6973P-C

![What one record of stdx's log costs the thread that logs it, on Intel(R) Xeon(R) 6973P-C](log-x86_64.svg)

- One record alone, ns a record: a dot further left is better: the capture takes 14.7 ns, 6.9 ns over level off; net of level off, each strategy takes this many times the capture: into a buffer 11×; flush when full 13×; flush each record 35×; std.fmt 45×; std.log 38×

v0.9.0 ran this chart on another CPU model, so it marks no change since v0.9.0.

## stdx's regular expressions against libraries in Rust, Go and Zig, on Neoverse-N2

![stdx's regular expressions against libraries in Rust, Go and Zig, on Neoverse-N2](regex-aarch64.svg)

- search for a literal: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 1 of 6 rows, 5 patterns; geometric mean over these rows 1.38; from 0.92 to 3.57; against Go regexp: ahead on 5, level on 0, behind on 1 of 6; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 5, level on 0, behind on 0 of 5
- search that starts with a class: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 0 of 5 rows, 4 patterns; geometric mean over these rows 1.55; from 1.05 to 2.68; against Go regexp: ahead on 5, level on 0, behind on 0 of 5; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 5, level on 0, behind on 0 of 5
- search of other shapes: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 7, level on 0, behind on 0 of 7 rows, 7 patterns; from 1.07 to 8.21; against Go regexp: ahead on 7, level on 0, behind on 0 of 7; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 4, level on 0, behind on 0 of 4
- a pattern that validates each of 65,536 short texts, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 0 of 5 rows, 5 patterns; geometric mean over these rows 1.49; from 1.34 to 1.62; against Go regexp: ahead on 5, level on 0, behind on 0 of 5; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 2, level on 0, behind on 0 of 2
- the capture groups of each of 65,536 short texts, in multiples of Rust regex's speed: against Rust regex: behind, at 0.964, 0.94 to 0.969; against Go regexp: ahead on 1, level on 0, behind on 0 of 1; mvzr: no pattern timed; zig-regex: ahead on 1, level on 0, behind on 0 of 1
- a pattern compiled and made ready for its first search, in multiples of Rust regex's speed: against Rust regex: ahead on 23, level on 0, behind on 0 of 23 rows, 21 patterns; from 1.10 to 27.38; against Go regexp: ahead on 5 (1 inside 5%), level on 0, behind on 18 of 23; mvzr: ahead on 0, level on 0, behind on 21 of 21; zig-regex: ahead on 1, level on 0, behind on 20 of 21

Since v0.9.0: 0 rows faster and 0 slower by 5% or more, of 47.

## stdx's regular expressions against libraries in Rust, Go and Zig, on AMD EPYC 9V74 80-Core Processor

![stdx's regular expressions against libraries in Rust, Go and Zig, on AMD EPYC 9V74 80-Core Processor](regex-x86_64.svg)

- search for a literal: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 6, level on 0, behind on 0 of 6 rows, 5 patterns; geometric mean over these rows 1.57; from 1.19 to 3.80; against Go regexp: ahead on 6, level on 0, behind on 0 of 6; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 5, level on 0, behind on 0 of 5
- search that starts with a class: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 0 of 5 rows, 4 patterns; geometric mean over these rows 1.61; from 1.08 to 2.76; against Go regexp: ahead on 5, level on 0, behind on 0 of 5; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 5, level on 0, behind on 0 of 5
- search of other shapes: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 7, level on 0, behind on 0 of 7 rows, 7 patterns; from 1.06 to 10.09; against Go regexp: ahead on 7, level on 0, behind on 0 of 7; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 4, level on 0, behind on 0 of 4
- a pattern that validates each of 65,536 short texts, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 0 of 5 rows, 5 patterns; geometric mean over these rows 1.61; from 1.41 to 1.83; against Go regexp: ahead on 5, level on 0, behind on 0 of 5; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 2, level on 0, behind on 0 of 2
- the capture groups of each of 65,536 short texts, in multiples of Rust regex's speed: against Rust regex: behind, at 0.82, 0.81 to 0.84; against Go regexp: ahead on 1, level on 0, behind on 0 of 1; mvzr: no pattern timed; zig-regex: ahead on 1, level on 0, behind on 0 of 1
- a pattern compiled and made ready for its first search, in multiples of Rust regex's speed: against Rust regex: ahead on 23, level on 0, behind on 0 of 23 rows, 21 patterns; from 1.10 to 26.02; against Go regexp: ahead on 4, level on 2, behind on 17 of 23; mvzr: ahead on 0, level on 0, behind on 21 of 21; zig-regex: ahead on 1, level on 0, behind on 20 of 21

Since v0.9.0: 0 rows faster and 0 slower by 5% or more, of 47.

## stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, on Neoverse-N2

![stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, on Neoverse-N2](regex-rebar-aarch64.svg)

- rebar's curated searches, in multiples of Rust regex's speed: against Rust regex: ahead on 26 (3 inside 5%), level on 1, unclear on 1, behind on 3 (2 inside 5%) of 31 rows, 31 patterns; geometric mean over these rows 1.61; from 0.95 to 10.26; against Go regexp: ahead on 31, level on 0, behind on 0 of 31
- rebar's curated compiles, in multiples of Rust regex's speed: against Rust regex: ahead on 10, level on 0, behind on 0 of 10 rows, 10 patterns; geometric mean over these rows 5.33; from 3.21 to 9.62; against Go regexp: ahead on 9, level on 0, behind on 1 of 10

Since v0.9.0: 0 rows faster and 1 slower by 5% or more, of 41.

| Panel | Row | Change |
| --- | --- | --- |
| rebar's curated searches | 07-unicode-character-data/parse-line | ▼ 6% slower |

## stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, on AMD EPYC 9V74 80-Core Processor

![stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, on AMD EPYC 9V74 80-Core Processor](regex-rebar-x86_64.svg)

- rebar's curated searches, in multiples of Rust regex's speed: against Rust regex: ahead on 28, level on 0, behind on 3 (1 inside 5%) of 31 rows, 31 patterns; geometric mean over these rows 1.65; from 0.79 to 12.21; against Go regexp: ahead on 31, level on 0, behind on 0 of 31
- rebar's curated compiles, in multiples of Rust regex's speed: against Rust regex: ahead on 10, level on 0, behind on 0 of 10 rows, 10 patterns; geometric mean over these rows 4.64; from 2.62 to 8.29; against Go regexp: ahead on 9, level on 0, behind on 1 of 10

Since v0.9.0: 0 rows faster and 0 slower by 5% or more, of 41.

## stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, on Neoverse-N2

![stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, on Neoverse-N2](regex-rebar-others-aarch64.svg)

- searches of rebar's imported definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 83 (2 inside 5%), level on 1, behind on 22 (4 inside 5%) of 106 rows, 106 patterns; geometric mean over these rows 1.41; from 0.71 to 102; against Go regexp: ahead on 104, level on 0, behind on 2 of 106
- searches of rebar's opt definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 21 (2 inside 5%), level on 0, behind on 5 (2 inside 5%) of 26 rows, 26 patterns; geometric mean over these rows 1.71; from 0.76 to 33.21; against Go regexp: ahead on 26, level on 0, behind on 0 of 26
- searches of rebar's reported definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 10, level on 0, behind on 2 of 12 rows, 12 patterns; geometric mean over these rows 20.87; from 0.53 to 834; against Go regexp: ahead on 10, level on 0, behind on 2 of 12
- searches of rebar's unicode definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 7 (1 inside 5%), level on 0, behind on 2 (1 inside 5%) of 9 rows, 9 patterns; geometric mean over these rows 1.53; from 0.93 to 5.32; stdx gives no answer on 1: unicode/codepoints/letters-one; against Go regexp: ahead on 9, level on 0, behind on 0 of 9
- searches of rebar's wild definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 8, level on 0, behind on 7 (3 inside 5%) of 15 rows, 15 patterns; geometric mean over these rows 1.53; from 0.72 to 7.08; against Go regexp: ahead on 15, level on 0, behind on 0 of 15
- searches of rebar's other definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 11, level on 1, behind on 1 of 13 rows, 13 patterns; geometric mean over these rows 2.07; from 0.65 to 148; against Go regexp: ahead on 11, level on 0, behind on 1 of 12
- rebar's other compiles, in multiples of Rust regex's speed: against Rust regex: ahead on 15, level on 0, behind on 0 of 15 rows, 15 patterns; geometric mean over these rows 5.15; from 1.44 to 16.97; against Go regexp: ahead on 6, level on 0, behind on 9 of 15

Since v0.9.0: 0 rows faster and 0 slower by 5% or more, of 196.

## stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, on AMD EPYC 9V74 80-Core Processor

![stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, on AMD EPYC 9V74 80-Core Processor](regex-rebar-others-x86_64.svg)

- searches of rebar's imported definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 86 (8 inside 5%), level on 4, unclear on 1, behind on 15 (2 inside 5%) of 106 rows, 106 patterns; geometric mean over these rows 1.43; from 0.59 to 302; against Go regexp: ahead on 106, level on 0, behind on 0 of 106
- searches of rebar's opt definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 21 (3 inside 5%), level on 2, behind on 3 of 26 rows, 26 patterns; geometric mean over these rows 1.74; from 0.74 to 38.43; against Go regexp: ahead on 26, level on 0, behind on 0 of 26
- searches of rebar's reported definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 10, level on 0, behind on 2 of 12 rows, 12 patterns; geometric mean over these rows 24.96; from 0.81 to 1104; against Go regexp: ahead on 10, level on 0, behind on 2 of 12
- searches of rebar's unicode definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 8 (2 inside 5%), level on 0, behind on 1 of 9 rows, 9 patterns; geometric mean over these rows 1.55; from 0.92 to 5.85; stdx gives no answer on 1: unicode/codepoints/letters-one; against Go regexp: ahead on 9, level on 0, behind on 0 of 9
- searches of rebar's wild definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 8 (1 inside 5%), level on 0, behind on 7 (3 inside 5%) of 15 rows, 15 patterns; geometric mean over these rows 1.52; from 0.75 to 7.20; against Go regexp: ahead on 15, level on 0, behind on 0 of 15
- searches of rebar's other definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 12, level on 0, unclear on 1, behind on 0 of 13 rows, 13 patterns; geometric mean over these rows 2.40; from 1.032 to 183; against Go regexp: ahead on 12, level on 0, behind on 1 (1 inside 5%) of 13
- rebar's other compiles, in multiples of Rust regex's speed: against Rust regex: ahead on 15, level on 0, behind on 0 of 15 rows, 15 patterns; geometric mean over these rows 4.48; from 1.18 to 16.22; against Go regexp: ahead on 5, level on 0, behind on 10 of 15

Since v0.9.0: 2 rows faster and 0 slower by 5% or more, of 196.

| Panel | Row | Change |
| --- | --- | --- |
| rebar's other compiles | dictionary/compile/english-15 | ▲ 11% faster |
| rebar's other compiles | unicode/compile/fifty-letters | ▲ 7% faster |
