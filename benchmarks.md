# stdx's benchmarks at v0.12.0

The bench workflow drew these charts from the jobs of [its run](https://github.com/c4milo/stdx/actions/runs/49892012034) for v0.12.0. Each chart marks the rows that changed since v0.11.0, where both ran on one CPU model. [docs/benchmarks.md](https://github.com/c4milo/stdx/blob/main/docs/benchmarks.md) says how to read them and how to run each benchmark again.

## stdx's DEFLATE against its baselines, on Neoverse-N2

![stdx's DEFLATE against its baselines, on Neoverse-N2](deflate-aarch64.svg)

- gzip decoding, in multiples of libdeflate's speed: ahead on 23, level on 16, behind on 0 of 39 files; 0.96 to 1.78
- gzip encoding: speed in multiples of libdeflate's level 6, against compression ratio: no other library's point is both faster and smaller than any of stdx's 3 levels

Since v0.11.0: 2 rows faster and 0 slower by 5% or more, of 42.

| Panel | Row | Change |
| --- | --- | --- |
| gzip decoding, in multiples of libdeflate's speed | silesia/nci | ▲ 8% faster |
| gzip decoding, in multiples of libdeflate's speed | http/json-1kx1024 | ▲ 5% faster |

## stdx's DEFLATE against its baselines, on AMD EPYC 7763 64-Core Processor

![stdx's DEFLATE against its baselines, on AMD EPYC 7763 64-Core Processor](deflate-x86_64.svg)

- gzip decoding, in multiples of libdeflate's speed: ahead on 23, level on 15, behind on 1 of 39 files; 0.92 to 2.10
- gzip encoding: speed in multiples of libdeflate's level 6, against compression ratio: no other library's point is both faster and smaller than any of stdx's 3 levels

Since v0.11.0: 0 rows faster and 0 slower by 5% or more, of 42.

## stdx's Zstandard against its baselines, on Neoverse-V3

![stdx's Zstandard against its baselines, on Neoverse-V3](zstd-aarch64.svg)

- Zstandard decoding, in multiples of libzstd's speed: ahead on 7, level on 27, behind on 5 of 39 files; 0.91 to 1.17
- Zstandard encoding: speed in multiples of libzstd's level 3, against compression ratio: 2 of stdx's 2 levels have a faster and smaller point: level 1 by libzstd 3; level 3 by libzstd 3

v0.11.0 ran this chart on another CPU model, so it marks no change since v0.11.0.

## stdx's Zstandard against its baselines, on AMD EPYC 9V74 80-Core Processor

![stdx's Zstandard against its baselines, on AMD EPYC 9V74 80-Core Processor](zstd-x86_64.svg)

- Zstandard decoding, in multiples of libzstd's speed: ahead on 36, level on 2, behind on 1 of 39 files; 0.94 to 1.38
- Zstandard encoding: speed in multiples of libzstd's level 3, against compression ratio: 2 of stdx's 2 levels have a faster and smaller point: level 1 by libzstd 3; level 3 by libzstd 3

v0.11.0 ran this chart on another CPU model, so it marks no change since v0.11.0.

## stdx's brotli against its baselines, on Neoverse-N2

![stdx's brotli against its baselines, on Neoverse-N2](brotli-aarch64.svg)

- brotli decoding, in multiples of Google's speed: ahead on 39, level on 0, behind on 0 of 39 files; 1.09 to 3.33
- brotli encoding: speed in multiples of Google's quality 5, against compression ratio: no other library's point is both faster and smaller than any of stdx's 2 levels

v0.11.0 ran this chart on another CPU model, so it marks no change since v0.11.0.

## stdx's brotli against its baselines, on AMD EPYC 9V74 80-Core Processor

![stdx's brotli against its baselines, on AMD EPYC 9V74 80-Core Processor](brotli-x86_64.svg)

- brotli decoding, in multiples of Google's speed: ahead on 37, level on 2, behind on 0 of 39 files; 0.96 to 3.50
- brotli encoding: speed in multiples of Google's quality 5, against compression ratio: no other library's point is both faster and smaller than any of stdx's 2 levels

v0.11.0 ran this chart on another CPU model, so it marks no change since v0.11.0.

## stdx's JSON against its baselines, on Neoverse-N2

![stdx's JSON against its baselines, on Neoverse-N2](json-aarch64.svg)

- JSON decoding, in multiples of simdjson's speed: ahead on 8, level on 1, behind on 0 of 9 rows (of 63 workloads, 0 behind); 1.01 to 5.37
- JSON encoding, in multiples of simdjson's speed: ahead on 7, level on 0, behind on 1 of 8 rows (of 62 workloads, 1 behind); 0.78 to 10.86
- TextWriter's methods, in multiples of serde_json's speed: ahead on 8, level on 0, behind on 0 of 8 rows (of 62 workloads, 0 behind); 1.64 to 15.95

Since v0.11.0: 0 rows faster and 0 slower by 5% or more, of 25.

## stdx's JSON against its baselines, on AMD EPYC 7763 64-Core Processor

![stdx's JSON against its baselines, on AMD EPYC 7763 64-Core Processor](json-x86_64.svg)

- JSON decoding, in multiples of simdjson's speed: ahead on 4, level on 4, behind on 1 of 9 rows (of 63 workloads, 1 behind); 0.82 to 5.54
- JSON encoding, in multiples of simdjson's speed: ahead on 6, level on 1, behind on 1 of 8 rows (of 62 workloads, 1 behind); 0.77 to 23.47
- TextWriter's methods, in multiples of serde_json's speed: ahead on 8, level on 0, behind on 0 of 8 rows (of 62 workloads, 0 behind); 1.66 to 35.73

v0.11.0 ran this chart on another CPU model, so it marks no change since v0.11.0.

## stdx's UTF-8 check against its baselines, on Neoverse-N2

![stdx's UTF-8 check against its baselines, on Neoverse-N2](utf8-aarch64.svg)

- UTF-8 validation, in multiples of simdutf's speed: ahead on 8, level on 10, behind on 0 of 18 files; 1.01 to 1.09

Since v0.11.0: 0 rows faster and 0 slower by 5% or more, of 18.

## stdx's UTF-8 check against its baselines, on AMD EPYC 7763 64-Core Processor

![stdx's UTF-8 check against its baselines, on AMD EPYC 7763 64-Core Processor](utf8-x86_64.svg)

- UTF-8 validation, in multiples of simdutf's speed: ahead on 0, level on 17, behind on 1 of 18 files; 0.93 to 1.01

v0.11.0 ran this chart on another CPU model, so it marks no change since v0.11.0.

## stdx's checksums against its baselines, on Neoverse-N2

![stdx's checksums against its baselines, on Neoverse-N2](checksum-aarch64.svg)

- CRC-32 by octets a call, the path the CPU runs, in multiples of libdeflate's speed: ahead on 3, level on 0, behind on 1 of 4 sizes; 0.72 to 1.68
- Adler-32 by octets a call, the path the CPU runs, in multiples of libdeflate's speed: ahead on 2, level on 1, behind on 1 of 4 sizes; 0.68 to 1.31
- XXH64 by octets a call, the path the CPU runs, in multiples of libzstd's speed: ahead on 0, level on 3, behind on 1 of 4 sizes; 0.86 to 1.03

Since v0.11.0: 0 rows faster and 0 slower by 5% or more, of 12.

## stdx's checksums against its baselines, on AMD EPYC 9V74 80-Core Processor

![stdx's checksums against its baselines, on AMD EPYC 9V74 80-Core Processor](checksum-x86_64.svg)

- CRC-32 by octets a call, the path the CPU runs, in multiples of libdeflate's speed: ahead on 0, level on 2, behind on 2 of 4 sizes; 0.54 to 0.99
- Adler-32 by octets a call, the path the CPU runs, in multiples of libdeflate's speed: ahead on 0, level on 2, behind on 2 of 4 sizes; 0.56 to 1.04
- XXH64 by octets a call, the path the CPU runs, in multiples of libzstd's speed: ahead on 2, level on 1, behind on 1 of 4 sizes; 0.92 to 1.27

Since v0.11.0: 0 rows faster and 0 slower by 5% or more, of 12.

## stdx's base64 against its baselines, on Neoverse-N2

![stdx's base64 against its baselines, on Neoverse-N2](base64-aarch64.svg)

- base64 encoding by octets a call, in multiples of Rust's base64 crate's speed: ahead on 4, level on 0, behind on 1 of 5 sizes; 0.85 to 1.19
- base64 decoding by octets a call, in multiples of Rust's base64 crate's speed: ahead on 4, level on 0, behind on 1 of 5 sizes; 0.84 to 1.70

Since v0.11.0: 0 rows faster and 0 slower by 5% or more, of 10.

## stdx's base64 against its baselines, on Intel(R) Xeon(R) 6973P-C

![stdx's base64 against its baselines, on Intel(R) Xeon(R) 6973P-C](base64-x86_64.svg)

- base64 encoding by octets a call, in multiples of Rust's base64 crate's speed: ahead on 4, level on 1, behind on 0 of 5 sizes; 0.99 to 1.84
- base64 decoding by octets a call, in multiples of Rust's base64 crate's speed: ahead on 4, level on 1, behind on 0 of 5 sizes; 0.98 to 3.90

v0.11.0 ran this chart on another CPU model, so it marks no change since v0.11.0.

## What one record of stdx's log costs the thread that logs it, on Neoverse-N2

![What one record of stdx's log costs the thread that logs it, on Neoverse-N2](log-aarch64.svg)

- One record alone, ns a record: a dot further left is better: the capture takes 17.0 ns, 5.1 ns over level off; net of level off, each strategy takes this many times the capture: into a buffer 21×; flush when full 23×; flush each record 72×; std.fmt 65×; std.log 79×

v0.11.0 ran this chart on another CPU model, so it marks no change since v0.11.0.

## What one record of stdx's log costs the thread that logs it, on AMD EPYC 9V74 80-Core Processor

![What one record of stdx's log costs the thread that logs it, on AMD EPYC 9V74 80-Core Processor](log-x86_64.svg)

- One record alone, ns a record: a dot further left is better: the capture takes 17.5 ns, 7.5 ns over level off; net of level off, each strategy takes this many times the capture: into a buffer 14×; flush when full 16×; flush each record 78×; std.fmt 49×; std.log 100×

v0.11.0 ran this chart on another CPU model, so it marks no change since v0.11.0.

## stdx's regular expressions against libraries in Rust, Go and Zig, on Neoverse-N2

![stdx's regular expressions against libraries in Rust, Go and Zig, on Neoverse-N2](regex-aarch64.svg)

- search for a literal: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 1 of 6 rows, 5 patterns; geometric mean over these rows 1.38; from 0.92 to 3.57; against Go regexp: ahead on 5, level on 0, behind on 1 of 6; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 5, level on 0, behind on 0 of 5
- search that starts with a class: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 0 of 5 rows, 4 patterns; geometric mean over these rows 1.55; from 1.05 to 2.68; against Go regexp: ahead on 5, level on 0, behind on 0 of 5; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 5, level on 0, behind on 0 of 5
- search of other shapes: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 7, level on 0, behind on 0 of 7 rows, 7 patterns; from 1.06 to 8.19; against Go regexp: ahead on 7, level on 0, behind on 0 of 7; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 4, level on 0, behind on 0 of 4
- a pattern that validates each of 65,536 short texts, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 0 of 5 rows, 5 patterns; geometric mean over these rows 1.49; from 1.34 to 1.64; against Go regexp: ahead on 5, level on 0, behind on 0 of 5; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 2, level on 0, behind on 0 of 2
- the capture groups of each of 65,536 short texts, in multiples of Rust regex's speed: against Rust regex: behind, at 0.969, 0.94 to 0.980; against Go regexp: ahead on 1, level on 0, behind on 0 of 1; mvzr: no pattern timed; zig-regex: ahead on 1, level on 0, behind on 0 of 1
- a pattern compiled and made ready for its first search, in multiples of Rust regex's speed: against Rust regex: ahead on 23, level on 0, behind on 0 of 23 rows, 21 patterns; from 1.10 to 27.65; against Go regexp: ahead on 4, level on 1, behind on 18 of 23; mvzr: ahead on 0, level on 0, behind on 21 of 21; zig-regex: ahead on 1, level on 0, behind on 20 of 21

Since v0.11.0: 0 rows faster and 0 slower by 5% or more, of 47.

## stdx's regular expressions against libraries in Rust, Go and Zig, on Intel(R) Xeon(R) 6975P-C

![stdx's regular expressions against libraries in Rust, Go and Zig, on Intel(R) Xeon(R) 6975P-C](regex-x86_64.svg)

- search for a literal: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 1 (1 inside 5%) of 6 rows, 5 patterns; geometric mean over these rows 1.36; from 0.986 to 3.07; against Go regexp: ahead on 6, level on 0, behind on 0 of 6; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 5, level on 0, behind on 0 of 5
- search that starts with a class: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 0 of 5 rows, 4 patterns; geometric mean over these rows 1.51; from 1.06 to 2.64; against Go regexp: ahead on 5, level on 0, behind on 0 of 5; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 5, level on 0, behind on 0 of 5
- search of other shapes: every match in 1 MiB, in multiples of Rust regex's speed: against Rust regex: ahead on 6 (1 inside 5%), level on 1, behind on 0 of 7 rows, 7 patterns; from 1.002 to 7.88; against Go regexp: ahead on 7, level on 0, behind on 0 of 7; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 4, level on 0, behind on 0 of 4
- a pattern that validates each of 65,536 short texts, in multiples of Rust regex's speed: against Rust regex: ahead on 5, level on 0, behind on 0 of 5 rows, 5 patterns; geometric mean over these rows 1.50; from 1.24 to 1.80; against Go regexp: ahead on 5, level on 0, behind on 0 of 5; mvzr: ahead on 5, level on 0, behind on 0 of 5; zig-regex: ahead on 2, level on 0, behind on 0 of 2
- the capture groups of each of 65,536 short texts, in multiples of Rust regex's speed: against Rust regex: behind, at 0.88, 0.87 to 0.89; against Go regexp: ahead on 1, level on 0, behind on 0 of 1; mvzr: no pattern timed; zig-regex: ahead on 1, level on 0, behind on 0 of 1
- a pattern compiled and made ready for its first search, in multiples of Rust regex's speed: against Rust regex: ahead on 23, level on 0, behind on 0 of 23 rows, 21 patterns; from 1.14 to 31.55; against Go regexp: ahead on 8, level on 2, unclear on 1, behind on 12 of 23; mvzr: ahead on 0, level on 0, behind on 21 of 21; zig-regex: ahead on 1, level on 0, behind on 20 of 21

v0.11.0 ran this chart on another CPU model, so it marks no change since v0.11.0.

## stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, on Neoverse-N2

![stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, on Neoverse-N2](regex-rebar-aarch64.svg)

- rebar's curated searches, in multiples of Rust regex's speed: against Rust regex: ahead on 27 (3 inside 5%), level on 1, behind on 3 (2 inside 5%) of 31 rows, 31 patterns; geometric mean over these rows 1.62; from 0.954 to 10.29; against Go regexp: ahead on 31, level on 0, behind on 0 of 31
- rebar's curated compiles, in multiples of Rust regex's speed: against Rust regex: ahead on 10, level on 0, behind on 0 of 10 rows, 10 patterns; geometric mean over these rows 5.38; from 3.25 to 9.69; against Go regexp: ahead on 9, level on 0, behind on 1 of 10

Since v0.11.0: 2 rows faster and 0 slower by 5% or more, of 41.

| Panel | Row | Change |
| --- | --- | --- |
| rebar's curated searches | 06-cloud-flare-redos/original | ▲ 7% faster |
| rebar's curated searches | 06-cloud-flare-redos/simplified-long | ▲ 7% faster |

## stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, on Intel(R) Xeon(R) 6975P-C

![stdx's regular expressions on rebar's curated set against Rust's regex and Go's regexp, on Intel(R) Xeon(R) 6975P-C](regex-rebar-x86_64.svg)

- rebar's curated searches, in multiples of Rust regex's speed: against Rust regex: ahead on 28 (3 inside 5%), level on 1, behind on 2 (1 inside 5%) of 31 rows, 31 patterns; geometric mean over these rows 1.59; from 0.93 to 11.18; against Go regexp: ahead on 31, level on 0, behind on 0 of 31
- rebar's curated compiles, in multiples of Rust regex's speed: against Rust regex: ahead on 10, level on 0, behind on 0 of 10 rows, 10 patterns; geometric mean over these rows 5.22; from 3.11 to 9.29; against Go regexp: ahead on 9, level on 0, behind on 1 of 10

v0.11.0 ran this chart on another CPU model, so it marks no change since v0.11.0.

## stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, on Neoverse-N2

![stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, on Neoverse-N2](regex-rebar-others-aarch64.svg)

- searches of rebar's imported definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 83 (2 inside 5%), level on 1, behind on 22 (4 inside 5%) of 106 rows, 106 patterns; geometric mean over these rows 1.41; from 0.70 to 102; against Go regexp: ahead on 104, level on 0, behind on 2 of 106
- searches of rebar's opt definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 21 (2 inside 5%), level on 0, behind on 5 (2 inside 5%) of 26 rows, 26 patterns; geometric mean over these rows 1.70; from 0.76 to 33.28; against Go regexp: ahead on 26, level on 0, behind on 0 of 26
- searches of rebar's reported definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 10, level on 0, behind on 2 of 12 rows, 12 patterns; geometric mean over these rows 20.84; from 0.53 to 837; against Go regexp: ahead on 10, level on 0, behind on 2 of 12
- searches of rebar's unicode definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 7 (1 inside 5%), level on 0, behind on 2 (1 inside 5%) of 9 rows, 9 patterns; geometric mean over these rows 1.50; from 0.93 to 4.84; stdx gives no answer on 1: unicode/codepoints/letters-one; against Go regexp: ahead on 9, level on 0, behind on 0 of 9
- searches of rebar's wild definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 8, level on 0, behind on 7 (3 inside 5%) of 15 rows, 15 patterns; geometric mean over these rows 1.53; from 0.72 to 7.04; against Go regexp: ahead on 15, level on 0, behind on 0 of 15
- searches of rebar's other definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 11, level on 1, behind on 1 of 13 rows, 13 patterns; geometric mean over these rows 2.08; from 0.65 to 147; against Go regexp: ahead on 11, level on 0, behind on 1 of 12
- rebar's other compiles, in multiples of Rust regex's speed: against Rust regex: ahead on 15, level on 0, behind on 0 of 15 rows, 15 patterns; geometric mean over these rows 5.15; from 1.43 to 16.92; against Go regexp: ahead on 6, level on 0, behind on 9 of 15

Since v0.11.0: 1 rows faster and 3 slower by 5% or more, of 196.

| Panel | Row | Change |
| --- | --- | --- |
| searches of rebar's imported definitions | imported/sherlock/everything-greedy-nl | ▼ 7% slower |
| searches of rebar's imported definitions | imported/sherlock/holmes-coword-watson | ▲ 7% faster |
| searches of rebar's opt definitions | opt/fixed-length/too-big-ascii | ▼ 5% slower |
| searches of rebar's opt definitions | opt/reverse-inner/no-quadratic-forward | ▼ 9% slower |

## stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, on Intel(R) Xeon(R) 6975P-C

![stdx's regular expressions on rebar's other benchmarks against Rust's regex and Go's regexp, on Intel(R) Xeon(R) 6975P-C](regex-rebar-others-x86_64.svg)

- searches of rebar's imported definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 69 (6 inside 5%), level on 4, unclear on 2, behind on 31 (11 inside 5%) of 106 rows, 106 patterns; geometric mean over these rows 1.30; from 0.56 to 163; against Go regexp: ahead on 104, level on 0, behind on 2 of 106
- searches of rebar's opt definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 20 (2 inside 5%), level on 0, behind on 6 (1 inside 5%) of 26 rows, 26 patterns; geometric mean over these rows 1.61; from 0.79 to 35.86; against Go regexp: ahead on 26, level on 0, behind on 0 of 26
- searches of rebar's reported definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 10, level on 0, behind on 2 of 12 rows, 12 patterns; geometric mean over these rows 20.59; from 0.69 to 788; against Go regexp: ahead on 10, level on 0, behind on 2 of 12
- searches of rebar's unicode definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 6 (2 inside 5%), level on 1, behind on 2 (1 inside 5%) of 9 rows, 9 patterns; geometric mean over these rows 1.40; from 0.77 to 5.68; stdx gives no answer on 1: unicode/codepoints/letters-one; against Go regexp: ahead on 8, level on 0, unclear on 1, behind on 0 of 9
- searches of rebar's wild definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 9 (1 inside 5%), level on 0, behind on 6 (1 inside 5%) of 15 rows, 15 patterns; geometric mean over these rows 1.49; from 0.76 to 6.42; against Go regexp: ahead on 15, level on 0, behind on 0 of 15
- searches of rebar's other definitions, in multiples of Rust regex's speed: against Rust regex: ahead on 11 (1 inside 5%), level on 0, behind on 2 of 13 rows, 13 patterns; geometric mean over these rows 2.29; from 0.69 to 174; against Go regexp: ahead on 12, level on 1, behind on 0 of 13
- rebar's other compiles, in multiples of Rust regex's speed: against Rust regex: ahead on 15, level on 0, behind on 0 of 15 rows, 15 patterns; geometric mean over these rows 4.92; from 1.27 to 18.08; against Go regexp: ahead on 5, level on 0, unclear on 2, behind on 8 of 15

v0.11.0 ran this chart on another CPU model, so it marks no change since v0.11.0.
