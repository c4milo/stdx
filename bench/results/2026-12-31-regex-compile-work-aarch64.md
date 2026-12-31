# bench-regex

| Field | Value |
|---|---|
| Commit | 2a522e6e |
| Version | v0.14.0+41 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/52899762960 |
| Date | 2026-12-31 |
| Rust regex | 1.13.2, rustc 1.100.0 |
| Go regexp | 1.27.4 |
| zig-regex | 49c5694 |
| mvzr | 3efcfe3 |

`stdx` is a searcher with its cache and the CPU features it detected at start, as Rust's regex detects them, `stdx, no skip` the same with claims R1 to R5 off, and `stdx, matcher alone` the matcher with no DFA (decision 86). `stdx, again` is a second searcher like the first, timed last in each round: `stdx / stdx, again` shows how far one code path differs from itself. Each round times the other candidates from one place later than the round before, so none of them takes one place in every round. A candidate that refuses a pattern, gives another answer than Go's regexp or has no such call is named so and not timed. A search finds both ends of each match, and its answer is the count of the matches and the sum of their offsets.

The patterns of the search table:

- literal: a word, in canterbury-large/bible.txt: `Pharaoh`
- literal: a word that is not there, in canterbury-large/bible.txt: `Sherlock`
- literal: one of four words, in canterbury-large/bible.txt: `Abraham|Isaac|Jacob|Joseph`
- literal: a word in any case, in canterbury-large/bible.txt: `(?i)pharaoh`
- literal: an href attribute, in http/html-1m: `href="[^"]*"`
- literal: a word, second text, in canterbury-large/world192.txt: `Population`
- class: two capitalized words, in canterbury-large/bible.txt: `[A-Z][a-z]+ [A-Z][a-z]+`
- class: a word that ends in ing, in canterbury-large/bible.txt: `[a-z]+ing`
- class: a word in capitals, in canterbury-large/bible.txt: `[A-Z][A-Z][A-Z]+`
- class: a number, in http/html-1m: `[0-9]+`
- class: two capitalized words, second text, in canterbury-large/world192.txt: `[A-Z][a-z]+ [A-Z][a-z]+`
- other: a word between two words, in canterbury-large/bible.txt: `the [a-z]+ of`
- other: a number before a unit, second text, in canterbury-large/world192.txt: `[0-9][0-9,]* km`
- other: a heading's start tag, in http/html-1m: `<h[1-6][^>]*>`
- other: a whole word, in canterbury-large/bible.txt: `\bPharaoh\b`, which Rust's regex takes as `(?-u:\b)Pharaoh(?-u:\b)`
- other: a line's first word, second text, in canterbury-large/world192.txt: `(?m)^[A-Z][a-z]+:`
- other: fourteen octets before an x, in canterbury-large/bible.txt: `[a-q][^u-z]{13}x`
- other: a Greek word, in generated: words in four scripts: `[α-ω]+`

## Search in 1 MiB, MB/s

| Pattern | Matches | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| literal: a word | 217 | 19481.52 ± 4.2% | 10695.96 ± 0.7% | 30.54 ± 0.1% | 18054.32 ± 3.5% | 9143.91 ± 6.3% | 17.84 ± 0.5% | 84.94 ± 0.3% | 19397.78 ± 1.7% | 1.82 | 1.00 | 1.08 | 2.13 |
| literal: a word that is not there | 0 | 21580.84 ± 2.0% | 9745.18 ± 0.6% | 30.39 ± 0.4% | 19405.10 ± 2.1% | 28809.01 ± 0.8% | 17.67 ± 0.2% | 80.38 ± 0.3% | 21225.76 ± 1.7% | 2.21 | 1.02 | 1.11 | 0.75 |
| literal: one of four words | 661 | 6409.40 ± 0.4% | 1776.62 ± 0.2% | 15.79 ± 0.3% | 3945.63 ± 0.3% | 21.89 ± 0.1% | 5.40 ± 0.2% | 6.76 ± 0.4% | 6419.68 ± 0.2% | 3.61 | 1.00 | 1.62 | 292.86 |
| literal: a word in any case | 217 | 14143.66 ± 0.2% | 1911.29 ± 0.4% | 22.51 ± 0.1% | 3967.07 ± 0.2% | 38.03 ± 2.5% | refused | differs | 14217.87 ± 1.1% | 7.40 | 0.99 | 3.57 | 371.95 |
| literal: an href attribute | 33 | 15666.66 ± 1.8% | 608.43 ± 0.4% | 28.28 ± 0.1% | 17137.35 ± 1.4% | 2258.75 ± 0.8% | 13.70 ± 0.2% | 74.50 ± 0.2% | 15574.82 ± 1.2% | 25.75 | 1.01 | 0.91 | 6.94 |
| literal: a word, second text | 123 | 19785.83 ± 2.5% | 4541.32 ± 0.6% | 30.04 ± 0.2% | 18054.59 ± 2.0% | 7579.01 ± 6.7% | 20.44 ± 0.3% | 71.26 ± 0.3% | 19623.81 ± 2.3% | 4.36 | 1.01 | 1.10 | 2.61 |
| class: two capitalized words | 1331 | 1155.54 ± 0.2% | 601.00 ± 0.1% | 28.42 ± 0.2% | 584.89 ± 0.2% | 40.50 ± 7.5% | 15.20 ± 0.2% | 67.45 ± 0.2% | 1157.49 ± 0.2% | 1.92 | 1.00 | 1.98 | 28.53 |
| class: a word that ends in ing | 3399 | 574.03 ± 0.2% | 574.20 ± 0.3% | 19.30 ± 0.1% | 547.65 ± 0.1% | 29.58 ± 6.7% | 8.35 ± 0.2% | 18.16 ± 0.1% | 574.43 ± 0.3% | 1.00 | 1.00 | 1.05 | 19.41 |
| class: a word in capitals | 2332 | 1535.93 ± 0.3% | 606.38 ± 0.2% | 30.01 ± 0.1% | 572.51 ± 0.1% | 43.44 ± 16.3% | 17.54 ± 0.3% | 82.96 ± 0.2% | 1533.48 ± 0.4% | 2.53 | 1.00 | 2.68 | 35.36 |
| class: a number | 8288 | 2652.68 ± 0.5% | 843.38 ± 0.2% | 29.48 ± 0.4% | 1735.85 ± 0.2% | 39.24 ± 15.7% | 0.58 ± 0.2% | 56.62 ± 0.1% | 2656.75 ± 0.4% | 3.15 | 1.00 | 1.53 | 67.61 |
| class: two capitalized words, second text | 5359 | 518.48 ± 0.1% | 526.80 ± 0.1% | 25.59 ± 0.2% | 485.45 ± 0.1% | 35.26 ± 10.1% | 17.37 ± 0.2% | 62.88 ± 0.1% | 518.46 ± 0.6% | 0.98 | 1.00 | 1.07 | 14.71 |
| other: a word between two words | 6104 | 760.88 ± 0.2% | 597.81 ± 0.1% | 25.50 ± 0.2% | 734.14 ± 0.1% | 105.68 ± 14.3% | 11.52 ± 0.3% | 68.49 ± 0.2% | 761.26 ± 0.3% | 1.27 | 1.00 | 1.04 | 7.20 |
| other: a number before a unit, second text | 1481 | 6168.29 ± 1.2% | 1133.84 ± 0.2% | 28.75 ± 0.0% | 5642.77 ± 0.8% | 40.71 ± 9.7% | 18.42 ± 0.2% | 65.93 ± 0.2% | 6168.83 ± 0.7% | 5.44 | 1.00 | 1.09 | 151.53 |
| other: a heading's start tag | 110 | 13920.05 ± 1.4% | 741.56 ± 0.1% | 29.58 ± 0.1% | 1705.87 ± 0.2% | 1580.99 ± 7.2% | 16.66 ± 0.4% | 86.75 ± 0.2% | 13866.79 ± 1.8% | 18.77 | 1.00 | 8.16 | 8.80 |
| other: a whole word | 217 | 15952.79 ± 3.7% | 600.57 ± 0.2% | 31.02 ± 0.5% | 14538.01 ± 0.8% | 49.36 ± 0.5% | 13.82 ± 0.3% | 55.19 ± 0.2% | 16011.69 ± 2.4% | 26.56 | 1.00 | 1.10 | 323.22 |
| other: a line's first word, second text | 3716 | 2578.07 ± 0.8% | 591.83 ± 0.2% | 32.74 ± 0.1% | 1728.79 ± 0.2% | 62.46 ± 6.8% | refused | refused | 2604.17 ± 0.8% | 4.36 | 0.99 | 1.49 | 41.27 |
| other: fourteen octets before an x | 87 | 21368.79 ± 3.8% | 236.76 ± 0.2% | 7.47 ± 0.1% | 4003.32 ± 1.6% | 10.63 ± 0.2% | differs | 17.91 ± 0.1% | 21128.75 ± 7.4% | 90.25 | 1.01 | 5.34 | 2009.77 |
| other: a Greek word | 21815 | 536.77 ± 0.5% | 422.49 ± 0.2% | 39.30 ± 0.2% | 289.87 ± 0.2% | 50.62 ± 13.3% | differs | refused | 538.88 ± 0.5% | 1.27 | 1.00 | 1.85 | 10.60 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.66 ± 0.2% | 29.71 ± 0.1% | 0.97 ± 0.3% | 19.78 ± 0.1% | 2.76 ± 0.4% | differs | 3.99 ± 0.1% | 29.67 ± 0.1% | 1.00 | 1.00 | 1.50 | 10.74 |
| a UUID | 32895 | 24.44 ± 0.1% | 24.44 ± 0.1% | 0.81 ± 0.2% | 15.14 ± 0.1% | 3.08 ± 0.8% | 0.76 ± 0.1% | 3.61 ± 0.4% | 24.38 ± 0.1% | 1.00 | 1.00 | 1.61 | 7.93 |
| an IPv4 address | 33176 | 39.15 ± 0.2% | 39.19 ± 0.1% | 2.26 ± 0.6% | 29.01 ± 0.2% | 6.67 ± 0.1% | differs | 4.15 ± 0.2% | 39.15 ± 0.2% | 1.00 | 1.00 | 1.35 | 5.87 |
| a date and time | 32954 | 33.99 ± 0.1% | 34.21 ± 0.1% | 1.58 ± 0.2% | 21.19 ± 0.1% | 7.05 ± 0.1% | 1.33 ± 0.1% | 7.04 ± 0.1% | 34.18 ± 0.1% | 0.99 | 0.99 | 1.60 | 4.82 |
| a field path | 32606 | 33.03 ± 0.2% | 33.01 ± 0.1% | 1.12 ± 0.1% | 23.05 ± 0.1% | 3.48 ± 0.6% | differs | 2.88 ± 0.1% | 33.04 ± 0.2% | 1.00 | 1.00 | 1.43 | 9.49 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.48 ± 0.6% | 11.47 ± 0.9% | 11.46 ± 0.3% | 12.19 ± 0.1% | 4.98 ± 1.1% | 0.99 ± 0.5% | none | 11.48 ± 0.5% | 1.00 | 1.00 | 0.94 | 2.31 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 254.60 ± 0.1% | 254.54 ± 0.2% | 300.18 ± 0.2% | 86.29 ± 0.4% | 219.58 ± 1.8% | 505.92 ± 0.8% | 3832.59 ± 2.9% | 254.71 ± 0.2% | 1.00 | 1.00 | 2.95 | 1.16 |
| a UUID | 62 | 181.00 ± 0.1% | 180.94 ± 0.2% | 202.72 ± 0.5% | 46.09 ± 1.0% | 98.55 ± 7.4% | 206.14 ± 2.8% | 4463.43 ± 0.5% | 180.72 ± 0.5% | 1.00 | 1.00 | 3.93 | 1.84 |
| an IPv4 address | 29 | 414.86 ± 0.5% | 415.45 ± 0.4% | 549.54 ± 0.5% | 77.54 ± 0.8% | 128.97 ± 1.2% | 314.77 ± 0.1% | 7649.38 ± 0.2% | 416.20 ± 0.1% | 1.00 | 1.00 | 5.35 | 3.22 |
| a date and time | 56 | 267.74 ± 0.7% | 267.84 ± 0.6% | 318.11 ± 0.4% | 72.30 ± 0.6% | 136.21 ± 1.3% | 352.55 ± 1.9% | 4965.41 ± 0.4% | 267.93 ± 0.1% | 1.00 | 1.00 | 3.70 | 1.97 |
| a field path | 39 | 278.53 ± 0.2% | 279.24 ± 0.7% | 335.93 ± 0.9% | 79.03 ± 1.1% | 202.13 ± 1.9% | 536.91 ± 4.8% | 4908.04 ± 3.0% | 278.61 ± 0.8% | 1.00 | 1.00 | 3.52 | 1.38 |
| literal: a word | 7 | 589.28 ± 0.9% | 634.05 ± 0.8% | 1018.32 ± 0.7% | 508.29 ± 0.1% | 623.50 ± 3.9% | 1002.82 ± 0.6% | 29503.00 ± 0.0% | 588.67 ± 0.7% | 0.93 | 1.00 | 1.16 | 0.95 |
| literal: a word that is not there | 8 | 560.44 ± 0.3% | 604.92 ± 0.4% | 947.78 ± 0.8% | 465.71 ± 0.3% | 597.08 ± 3.2% | 948.52 ± 0.9% | 28585.99 ± 1.2% | 560.77 ± 0.5% | 0.93 | 1.00 | 1.20 | 0.94 |
| literal: one of four words | 26 | 238.83 ± 0.4% | 356.20 ± 0.5% | 455.27 ± 0.4% | 49.72 ± 0.7% | 239.22 ± 1.7% | 383.95 ± 0.4% | 15385.42 ± 0.4% | 239.17 ± 0.4% | 0.67 | 1.00 | 4.80 | 1.00 |
| literal: a word in any case | 11 | 436.12 ± 0.3% | 464.42 ± 0.4% | 641.16 ± 0.2% | 15.56 ± 0.3% | 642.26 ± 2.1% | refused | 23305.61 ± 0.5% | 436.26 ± 0.3% | 0.94 | 1.00 | 28.02 | 0.68 |
| literal: an href attribute | 12 | 303.59 ± 0.6% | 313.06 ± 0.4% | 383.87 ± 0.7% | 10.85 ± 8.6% | 494.40 ± 0.9% | 793.93 ± 0.4% | 21459.89 ± 0.1% | 303.85 ± 0.5% | 0.97 | 1.00 | 27.99 | 0.61 |
| literal: a word, second text | 10 | 509.65 ± 0.3% | 556.37 ± 0.4% | 839.04 ± 0.2% | 396.71 ± 0.8% | 529.71 ± 1.2% | 822.42 ± 0.7% | 26539.10 ± 1.2% | 510.63 ± 0.3% | 0.92 | 1.00 | 1.28 | 0.96 |
| class: two capitalized words | 23 | 421.81 ± 0.5% | 441.05 ± 0.4% | 594.63 ± 0.5% | 101.17 ± 0.4% | 499.94 ± 0.7% | 763.53 ± 0.9% | 6480.63 ± 0.8% | 421.81 ± 0.3% | 0.96 | 1.00 | 4.17 | 0.84 |
| class: a word that ends in ing | 9 | 551.98 ± 0.5% | 608.64 ± 0.4% | 950.46 ± 0.3% | 133.54 ± 1.4% | 751.21 ± 0.7% | 1181.34 ± 0.4% | 15861.00 ± 0.1% | 551.51 ± 0.4% | 0.91 | 1.00 | 4.13 | 0.73 |
| class: a word in capitals | 16 | 518.12 ± 0.8% | 547.17 ± 0.4% | 802.88 ± 0.3% | 136.57 ± 1.2% | 745.98 ± 1.7% | 1089.50 ± 1.4% | 8538.15 ± 0.3% | 517.66 ± 0.4% | 0.95 | 1.00 | 3.79 | 0.69 |
| class: a number | 6 | 670.62 ± 0.3% | 719.02 ± 0.4% | 1232.04 ± 0.1% | 42.06 ± 0.8% | 1390.40 ± 1.0% | 1998.13 ± 1.1% | 22554.94 ± 0.1% | 669.97 ± 0.4% | 0.93 | 1.00 | 15.95 | 0.48 |
| class: two capitalized words, second text | 23 | 421.53 ± 0.3% | 440.89 ± 0.7% | 594.78 ± 0.4% | 103.24 ± 0.4% | 497.53 ± 1.9% | 799.94 ± 0.4% | 6455.90 ± 0.8% | 421.81 ± 0.1% | 0.96 | 1.00 | 4.08 | 0.85 |
| other: a word between two words | 13 | 485.90 ± 0.5% | 503.87 ± 0.3% | 715.36 ± 0.3% | 133.41 ± 0.4% | 495.21 ± 1.4% | 852.89 ± 0.3% | 14712.41 ± 0.2% | 485.66 ± 0.6% | 0.96 | 1.00 | 3.64 | 0.98 |
| other: a number before a unit, second text | 15 | 441.35 ± 0.2% | 482.05 ± 0.2% | 675.77 ± 0.5% | 39.60 ± 0.5% | 623.34 ± 1.3% | 958.21 ± 0.7% | 15159.29 ± 0.1% | 441.15 ± 0.3% | 0.92 | 1.00 | 11.14 | 0.71 |
| other: a heading's start tag | 13 | 321.71 ± 0.3% | 327.00 ± 0.1% | 405.59 ± 0.3% | 10.13 ± 7.5% | 622.83 ± 0.9% | 915.48 ± 0.6% | 17926.61 ± 0.1% | 321.89 ± 0.6% | 0.98 | 1.00 | 31.75 | 0.52 |
| other: a whole word | 11 | 515.47 ± 0.3% | 549.60 ± 0.4% | 813.71 ± 0.3% | 118.13 ± 0.8% | 560.75 ± 2.6% | 866.05 ± 1.2% | 26607.92 ± 0.1% | 516.14 ± 0.2% | 0.94 | 1.00 | 4.36 | 0.92 |
| other: a line's first word, second text | 17 | 512.13 ± 1.3% | 545.33 ± 0.7% | 804.54 ± 0.6% | 128.64 ± 0.5% | 705.07 ± 1.1% | refused | refused | 512.62 ± 0.5% | 0.94 | 1.00 | 3.98 | 0.73 |
| other: fourteen octets before an x | 16 | 105.57 ± 0.3% | 150.90 ± 0.4% | 166.82 ± 0.6% | 6.62 ± 36.0% | 447.92 ± 1.7% | 447.82 ± 1.6% | 12806.82 ± 0.1% | 105.63 ± 0.2% | 0.70 | 1.00 | 15.94 | 0.24 |
| other: a Greek word | 8 | 502.21 ± 0.3% | 630.91 ± 0.6% | 1006.36 ± 0.3% | 12.10 ± 7.0% | 1380.48 ± 1.3% | 1934.27 ± 1.3% | refused | 502.72 ± 0.4% | 0.80 | 1.00 | 41.49 | 0.36 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17030.79 ± 1.4% | not timed | not timed | 15871.32 ± 1.2% | 2004.73 ± 12.1% | not timed | not timed | 16959.37 ± 1.9% | | 1.00 | 1.07 | 8.50 |
| 01-literal/sherlock-casei-en | 522 | 11773.78 ± 1.9% | not timed | not timed | 3591.29 ± 0.2% | 32.40 ± 0.1% | not timed | not timed | 11775.06 ± 1.7% | | 1.00 | 3.28 | 363.35 |
| 01-literal/sherlock-ru | 724 | 17948.45 ± 0.8% | not timed | not timed | 17154.55 ± 1.4% | 1598.37 ± 20.4% | not timed | not timed | 17951.85 ± 0.3% | | 1.00 | 1.05 | 11.23 |
| 01-literal/sherlock-casei-ru | 746 | 6126.96 ± 0.2% | not timed | not timed | 3327.36 ± 0.1% | 31.57 ± 0.9% | not timed | not timed | 6130.61 ± 0.1% | | 1.00 | 1.84 | 194.10 |
| 01-literal/sherlock-zh | 30 | 18217.15 ± 0.5% | not timed | not timed | 18487.11 ± 2.0% | 2814.98 ± 14.2% | not timed | not timed | 18207.90 ± 1.2% | | 1.00 | 0.99 | 6.47 |
| 02-literal-alternate/sherlock-en | 714 | 6107.57 ± 0.3% | not timed | not timed | 3932.07 ± 0.2% | 16.57 ± 0.1% | not timed | not timed | 6104.41 ± 0.4% | | 1.00 | 1.55 | 368.55 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1961.62 ± 1.7% | not timed | not timed | 697.11 ± 0.3% | 11.12 ± 12.2% | not timed | not timed | 1968.76 ± 0.9% | | 1.00 | 2.81 | 176.47 |
| 02-literal-alternate/sherlock-ru | 899 | 5516.83 ± 0.1% | not timed | not timed | 3257.12 ± 0.2% | 22.55 ± 0.1% | not timed | not timed | 5518.93 ± 0.2% | | 1.00 | 1.69 | 244.67 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2037.20 ± 0.4% | not timed | not timed | 1233.53 ± 0.1% | 9.14 ± 0.2% | not timed | not timed | 2039.51 ± 0.4% | | 1.00 | 1.65 | 223.00 |
| 02-literal-alternate/sherlock-zh | 207 | 7339.70 ± 0.4% | not timed | not timed | 4164.70 ± 0.2% | 31.51 ± 0.0% | not timed | not timed | 7349.75 ± 0.1% | | 1.00 | 1.76 | 232.90 |
| 03-date/ascii | 111817 | 132.72 ± 1.1% | not timed | not timed | 96.64 ± 0.1% | 0.20 ± 5.0% | not timed | not timed | 133.23 ± 0.3% | | 1.00 | 1.37 | 648.29 |
| 04-ruff-noqa/real | 84 | 444.90 ± 0.4% | not timed | not timed | 483.04 ± 0.1% | 18.81 ± 1.2% | not timed | not timed | 445.45 ± 0.1% | | 1.00 | 0.92 | 23.65 |
| 04-ruff-noqa/tweaked | 44 | 833.76 ± 0.2% | not timed | not timed | 468.94 ± 0.1% | 364.38 ± 0.2% | not timed | not timed | 833.67 ± 0.2% | | 1.00 | 1.78 | 2.29 |
| 05-lexer-veryl/single | 124800 | 5.88 ± 3.9% | not timed | not timed | 5.40 ± 0.1% | 0.20 ± 4.6% | not timed | not timed | 5.89 ± 0.7% | | 1.00 | 1.09 | 28.89 |
| 06-cloud-flare-redos/original | 107 | 421.67 ± 0.1% | not timed | not timed | 217.36 ± 0.0% | 24.90 ± 0.3% | not timed | not timed | 421.85 ± 0.2% | | 1.00 | 1.94 | 16.93 |
| 06-cloud-flare-redos/simplified-short | 102 | 420.05 ± 0.1% | not timed | not timed | 228.18 ± 0.0% | 26.76 ± 0.2% | not timed | not timed | 422.42 ± 0.1% | | 0.99 | 1.84 | 15.69 |
| 06-cloud-flare-redos/simplified-long | 10000 | 577.45 ± 0.1% | not timed | not timed | 256.15 ± 0.1% | 28.87 ± 0.0% | not timed | not timed | 577.49 ± 0.1% | | 1.00 | 2.25 | 20.00 |
| 07-unicode-character-data/parse-line | 558784 | 241.90 ± 1.5% | not timed | not timed | 184.62 ± 0.1% | 42.92 ± 5.2% | not timed | not timed | 242.58 ± 2.5% | | 1.00 | 1.31 | 5.64 |
| 08-words/all-english | 56691 | 124.34 ± 0.7% | not timed | not timed | 83.64 ± 0.1% | 12.87 ± 12.9% | not timed | not timed | 124.63 ± 0.4% | | 1.00 | 1.49 | 9.66 |
| 08-words/long-english | 839 | 614.74 ± 0.4% | not timed | not timed | 596.20 ± 0.3% | 32.36 ± 0.4% | not timed | not timed | 614.02 ± 1.1% | | 1.00 | 1.03 | 19.00 |
| 09-aws-keys/full | 0 | 997.20 ± 0.1% | not timed | not timed | 490.02 ± 0.1% | 64.61 ± 0.1% | not timed | not timed | 997.53 ± 0.2% | | 1.00 | 2.04 | 15.43 |
| 09-aws-keys/quick | 0 | 965.80 ± 0.2% | not timed | not timed | 942.25 ± 0.5% | 420.54 ± 1.9% | not timed | not timed | 966.44 ± 0.2% | | 1.00 | 1.02 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 580.28 ± 2.5% | not timed | not timed | 518.40 ± 0.5% | 19.36 ± 0.2% | not timed | not timed | 575.94 ± 3.0% | | 1.01 | 1.12 | 29.97 |
| 10-bounded-repeat/letters-ru | 3475 | 507.10 ± 1.8% | not timed | not timed | 477.66 ± 0.1% | 21.53 ± 7.7% | not timed | not timed | 509.95 ± 1.2% | | 0.99 | 1.06 | 23.55 |
| 10-bounded-repeat/context | 53 | 106.56 ± 2.2% | not timed | not timed | 65.79 ± 0.4% | 19.52 ± 0.9% | not timed | not timed | 107.01 ± 1.9% | | 1.00 | 1.62 | 5.46 |
| 10-bounded-repeat/capitals | 11 | 634.63 ± 8.2% | not timed | not timed | 615.82 ± 0.0% | 36.49 ± 0.1% | not timed | not timed | 635.37 ± 8.2% | | 1.00 | 1.03 | 17.39 |
| 11-unstructured-to-json/extract | 600 | 90.58 ± 0.3% | not timed | not timed | 78.57 ± 0.2% | 48.90 ± 0.3% | not timed | not timed | 90.62 ± 0.2% | | 1.00 | 1.15 | 1.85 |
| 12-dictionary/single | 1 | 559.63 ± 1.5% | not timed | not timed | 554.12 ± 0.3% | 0.41 ± 0.1% | not timed | not timed | 558.88 ± 1.4% | | 1.00 | 1.01 | 1374.62 |
| 14-quadratic/1x | 100 | 22.49 ± 0.8% | not timed | not timed | 10.02 ± 0.2% | 0.99 ± 3.3% | not timed | not timed | 22.62 ± 1.8% | | 0.99 | 2.24 | 22.80 |
| 14-quadratic/2x | 200 | 20.09 ± 1.3% | not timed | not timed | 5.52 ± 0.1% | 0.53 ± 0.9% | not timed | not timed | 20.22 ± 0.7% | | 0.99 | 3.64 | 37.69 |
| 14-quadratic/10x | 1000 | 12.46 ± 0.3% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.7% | not timed | not timed | 12.47 ± 1.7% | | 1.00 | 10.26 | 108.02 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.08 ± 0.2% | not timed | not timed | 0.34 ± 0.2% | 0.54 ± 8.0% | not timed | not timed | 1.08 ± 0.4% | | 1.00 | 3.17 | 2.00 |
| 04-ruff-noqa/compile-real | 1 | 117.75 ± 1.3% | not timed | not timed | 13.93 ± 0.4% | 138.52 ± 2.9% | not timed | not timed | 117.88 ± 1.5% | | 1.00 | 8.45 | 0.85 |
| 05-lexer-veryl/compile-single | 1 | 14.73 ± 1.4% | not timed | not timed | 2.49 ± 0.6% | 6.38 ± 2.3% | not timed | not timed | 14.76 ± 1.5% | | 1.00 | 5.91 | 2.31 |
| 07-unicode-character-data/compile | 1 | 117.74 ± 1.2% | not timed | not timed | 26.17 ± 0.2% | 36.42 ± 5.0% | not timed | not timed | 117.44 ± 1.2% | | 1.00 | 4.50 | 3.23 |
| 09-aws-keys/compile-full | 1 | 55.97 ± 0.3% | not timed | not timed | 8.32 ± 0.6% | 23.27 ± 21.3% | not timed | not timed | 56.01 ± 1.4% | | 1.00 | 6.73 | 2.40 |
| 09-aws-keys/compile-quick | 1 | 196.23 ± 0.3% | not timed | not timed | 48.71 ± 0.3% | 132.90 ± 2.1% | not timed | not timed | 196.43 ± 0.3% | | 1.00 | 4.03 | 1.48 |
| 10-bounded-repeat/compile-context | 1 | 65.28 ± 0.6% | not timed | not timed | 11.32 ± 0.2% | 16.03 ± 2.4% | not timed | not timed | 65.52 ± 0.5% | | 1.00 | 5.77 | 4.07 |
| 10-bounded-repeat/compile-capitals | 1 | 81.66 ± 1.8% | not timed | not timed | 8.16 ± 0.3% | 23.68 ± 2.0% | not timed | not timed | 81.56 ± 1.0% | | 1.00 | 10.01 | 3.45 |
| 11-unstructured-to-json/compile | 1 | 183.30 ± 1.3% | not timed | not timed | 40.74 ± 0.5% | 68.00 ± 3.7% | not timed | not timed | 183.50 ± 0.4% | | 1.00 | 4.50 | 2.70 |
| 12-dictionary/compile-single | 1 | 0.34 ± 2.5% | not timed | not timed | 0.07 ± 0.5% | 0.09 ± 9.3% | not timed | not timed | 0.34 ± 0.6% | | 1.00 | 5.03 | 3.71 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.90 ± 1.4% | not timed | not timed | 6.73 ± 0.5% | 0.56 ± 7.4% | not timed | not timed | 7.95 ± 0.5% | | 0.99 | 1.17 | 14.05 |
| dictionary/search/english-10 | 690 | 398.92 ± 10.0% | not timed | not timed | 166.43 ± 0.6% | 0.00 ± 0.1% | not timed | not timed | 396.70 ± 6.7% | | 1.01 | 2.40 | 153889.98 |
| dictionary/search/english-15 | 15 | 557.48 ± 1.5% | not timed | not timed | 556.58 ± 0.1% | 0.37 ± 0.1% | not timed | not timed | 558.71 ± 1.7% | | 1.00 | 1.00 | 1511.60 |
| folly/awyer-inn-busted | 1 | 20951.72 ± 0.1% | not timed | not timed | 141.74 ± 0.1% | 44.08 ± 0.1% | not timed | not timed | 20955.45 ± 0.1% | | 1.00 | 147.82 | 475.34 |
| folly/literal-never-match-rare | 0 | 21118.76 ± 14.8% | not timed | not timed | 19925.90 ± 19.7% | 40817.60 ± 14.9% | not timed | not timed | 21147.74 ± 0.8% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12785.08 ± 3.4% | not timed | not timed | 19865.62 ± 1.4% | 2205.48 ± 1.2% | not timed | not timed | 12789.90 ± 3.2% | | 1.00 | 0.64 | 5.80 |
| folly/literal-never-match-tricksy | 1 | 8974.27 ± 0.2% | not timed | not timed | 4410.89 ± 0.1% | 3049.97 ± 1.0% | not timed | not timed | 8979.01 ± 0.1% | | 1.00 | 2.03 | 2.94 |
| grep/every-line | 239963 | 1309.84 ± 0.5% | not timed | not timed | 951.55 ± 0.7% | 373.89 ± 17.9% | not timed | not timed | 1315.00 ± 0.4% | | 1.00 | 1.38 | 3.50 |
| grep/long-words-ascii | 5073 | 527.81 ± 0.3% | not timed | not timed | 469.05 ± 0.1% | 46.10 ± 6.2% | not timed | not timed | 526.95 ± 0.1% | | 1.00 | 1.13 | 11.45 |
| imported/leipzig/twain | 811 | 18972.02 ± 1.4% | not timed | not timed | 19558.42 ± 0.9% | 11958.37 ± 9.9% | not timed | not timed | 19035.14 ± 1.0% | | 1.00 | 0.97 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9678.04 ± 1.5% | not timed | not timed | 4251.15 ± 0.2% | 37.83 ± 1.9% | not timed | not timed | 9777.90 ± 1.5% | | 0.99 | 2.28 | 255.81 |
| imported/leipzig/shing | 1540 | 14291.87 ± 3.0% | not timed | not timed | 13501.11 ± 0.6% | 33.51 ± 0.1% | not timed | not timed | 14583.29 ± 2.9% | | 0.98 | 1.06 | 426.52 |
| imported/leipzig/huck-saw | 262 | 8252.28 ± 2.5% | not timed | not timed | 5609.21 ± 0.0% | 31.71 ± 0.1% | not timed | not timed | 8463.41 ± 2.6% | | 0.98 | 1.47 | 260.23 |
| imported/leipzig/word-ending-nn | 262 | 602.10 ± 0.2% | not timed | not timed | 616.54 ± 0.1% | 24.76 ± 0.2% | not timed | not timed | 601.34 ± 0.4% | | 1.00 | 0.98 | 24.32 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10253.86 ± 0.6% | not timed | not timed | 4516.27 ± 1.2% | 11.50 ± 1.2% | not timed | not timed | 10266.59 ± 1.8% | | 1.00 | 2.27 | 891.42 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7847.30 ± 1.6% | not timed | not timed | 5493.48 ± 0.1% | 16.89 ± 0.0% | not timed | not timed | 7953.03 ± 2.0% | | 0.99 | 1.43 | 464.59 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4175.32 ± 0.6% | not timed | not timed | 413.91 ± 1.9% | 11.07 ± 0.1% | not timed | not timed | 4170.07 ± 1.0% | | 1.00 | 10.09 | 377.27 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7363.62 ± 2.0% | not timed | not timed | 614.16 ± 0.2% | 11.11 ± 0.1% | not timed | not timed | 7388.59 ± 2.6% | | 1.00 | 11.99 | 662.62 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7194.16 ± 2.7% | not timed | not timed | 615.54 ± 0.1% | 9.75 ± 0.1% | not timed | not timed | 7204.69 ± 2.4% | | 1.00 | 11.69 | 738.01 |
| imported/leipzig/tom-river | 2 | 6519.60 ± 1.9% | not timed | not timed | 5149.75 ± 0.3% | 30.93 ± 0.1% | not timed | not timed | 6588.25 ± 1.9% | | 0.99 | 1.27 | 210.81 |
| imported/leipzig/ing | 78424 | 601.41 ± 0.6% | not timed | not timed | 571.34 ± 0.1% | 28.24 ± 4.3% | not timed | not timed | 601.80 ± 0.7% | | 1.00 | 1.05 | 21.30 |
| imported/leipzig/ing-whitespace | 55248 | 1889.22 ± 0.9% | not timed | not timed | 2078.38 ± 0.6% | 20.57 ± 2.8% | not timed | not timed | 1887.97 ± 1.1% | | 1.00 | 0.91 | 91.86 |
| imported/leipzig/awyer-inn | 209 | 6348.75 ± 1.6% | not timed | not timed | 4283.20 ± 0.1% | 22.50 ± 0.1% | not timed | not timed | 6406.47 ± 1.0% | | 0.99 | 1.48 | 282.20 |
| imported/leipzig/quotes-bounded | 8886 | 2407.23 ± 3.0% | not timed | not timed | 3015.59 ± 0.4% | 38.09 ± 0.2% | not timed | not timed | 2417.94 ± 0.9% | | 1.00 | 0.80 | 63.20 |
| imported/leipzig/non-ascii-alternate | 2 | 12900.42 ± 1.5% | not timed | not timed | 5667.93 ± 0.2% | 50.95 ± 0.1% | not timed | not timed | 13053.52 ± 1.8% | | 0.99 | 2.28 | 253.21 |
| imported/leipzig/math-symbols | 69 | 1982.77 ± 0.7% | not timed | not timed | 614.56 ± 0.1% | 36.49 ± 0.1% | not timed | not timed | 1986.11 ± 0.8% | | 1.00 | 3.23 | 54.34 |
| imported/leipzig/bounded-strings-ending-z | 0 | 587.45 ± 0.1% | not timed | not timed | 615.03 ± 0.1% | 22.49 ± 0.1% | not timed | not timed | 593.67 ± 0.2% | | 0.99 | 0.96 | 26.12 |
| imported/lh3lh3-reb/uri | 17549 | 895.94 ± 0.4% | not timed | not timed | 1062.85 ± 0.2% | 27.92 ± 2.5% | not timed | not timed | 894.51 ± 0.4% | | 1.00 | 0.84 | 32.09 |
| imported/lh3lh3-reb/email | 15057 | 1327.30 ± 0.1% | not timed | not timed | 1154.05 ± 0.2% | 30.80 ± 2.2% | not timed | not timed | 1326.78 ± 0.1% | | 1.00 | 1.15 | 43.10 |
| imported/lh3lh3-reb/date | 668 | 1101.46 ± 0.2% | not timed | not timed | 1032.14 ± 0.7% | 50.20 ± 4.2% | not timed | not timed | 1102.05 ± 0.2% | | 1.00 | 1.07 | 21.94 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 656.76 ± 0.1% | not timed | not timed | 422.74 ± 0.3% | 15.76 ± 1.1% | not timed | not timed | 656.15 ± 0.1% | | 1.00 | 1.55 | 41.67 |
| imported/mariomka/email | 92 | 23441.87 ± 0.8% | not timed | not timed | 29324.49 ± 0.7% | 32.65 ± 0.1% | not timed | not timed | 23396.38 ± 1.5% | | 1.00 | 0.80 | 718.06 |
| imported/mariomka/uri | 5301 | 5545.93 ± 0.7% | not timed | not timed | 6089.61 ± 0.2% | 32.56 ± 0.4% | not timed | not timed | 5539.31 ± 1.2% | | 1.00 | 0.91 | 170.31 |
| imported/mariomka/ip | 5 | 2568.93 ± 3.1% | not timed | not timed | 2963.45 ± 0.1% | 21.07 ± 0.2% | not timed | not timed | 2568.22 ± 3.4% | | 1.00 | 0.87 | 121.92 |
| imported/rsc/no-exponential | 0 | 604.88 ± 0.2% | not timed | not timed | 318.51 ± 0.1% | 23.63 ± 0.1% | not timed | not timed | 603.67 ± 0.0% | | 1.00 | 1.90 | 25.59 |
| imported/rsc/literal | 1 | 2445.16 ± 7.7% | not timed | not timed | 1549.92 ± 2.8% | 190.23 ± 17.3% | not timed | not timed | 2443.18 ± 8.7% | | 1.00 | 1.58 | 12.85 |
| imported/rsc/not-literal | 2 | 873.30 ± 2.0% | not timed | not timed | 726.90 ± 0.1% | 46.55 ± 9.7% | not timed | not timed | 871.52 ± 0.2% | | 1.00 | 1.20 | 18.76 |
| imported/rsc/match-class | 1 | 1744.81 ± 0.3% | not timed | not timed | 1574.46 ± 0.1% | 58.71 ± 8.1% | not timed | not timed | 1737.91 ± 2.5% | | 1.00 | 1.11 | 29.72 |
| imported/rsc/match-class-in-range | 1 | 1735.00 ± 2.5% | not timed | not timed | 2194.10 ± 1.0% | 59.97 ± 7.1% | not timed | not timed | 1736.63 ± 0.1% | | 1.00 | 0.79 | 28.93 |
| imported/rsc/match-class-unicode | 1 | 549.76 ± 2.0% | not timed | not timed | 510.72 ± 0.1% | 72.56 ± 7.4% | not timed | not timed | 550.76 ± 0.4% | | 1.00 | 1.08 | 7.58 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1444.36 ± 0.2% | not timed | not timed | 942.38 ± 0.0% | 228.70 ± 0.9% | not timed | not timed | 1443.81 ± 0.4% | | 1.00 | 1.53 | 6.32 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21618.70 ± 0.1% | not timed | not timed | 14020.51 ± 0.2% | 3436.19 ± 1.0% | not timed | not timed | 21562.01 ± 0.2% | | 1.00 | 1.54 | 6.29 |
| imported/rsc/anchored-literal-short-match | 4 | 710.03 ± 1.8% | not timed | not timed | 485.05 ± 0.6% | 82.96 ± 7.2% | not timed | not timed | 708.43 ± 2.1% | | 1.00 | 1.46 | 8.56 |
| imported/rsc/anchored-literal-long-match | 4 | 10624.40 ± 2.0% | not timed | not timed | 7210.93 ± 0.1% | 1252.04 ± 5.3% | not timed | not timed | 10622.93 ± 1.9% | | 1.00 | 1.47 | 8.49 |
| imported/rsc/one-pass-short | 17 | 424.48 ± 6.2% | not timed | not timed | 211.28 ± 0.1% | 31.28 ± 13.7% | not timed | not timed | 424.13 ± 1.8% | | 1.00 | 2.01 | 13.57 |
| imported/rsc/one-pass-short-not | 17 | 280.85 ± 2.0% | not timed | not timed | 226.43 ± 0.1% | 29.66 ± 10.4% | not timed | not timed | 283.78 ± 2.0% | | 0.99 | 1.24 | 9.47 |
| imported/rsc/one-pass-long-prefix | 26 | 376.90 ± 2.0% | not timed | not timed | 280.71 ± 0.2% | 98.26 ± 13.6% | not timed | not timed | 381.22 ± 1.3% | | 0.99 | 1.34 | 3.84 |
| imported/rsc/one-pass-long-prefix-not | 26 | 382.85 ± 2.0% | not timed | not timed | 276.72 ± 0.1% | 62.55 ± 13.1% | not timed | not timed | 385.45 ± 5.1% | | 0.99 | 1.38 | 6.12 |
| imported/rsc/long-needle1 | 31 | 21922.85 ± 0.2% | not timed | not timed | 20119.42 ± 0.0% | 3.76 ± 0.2% | not timed | not timed | 21909.78 ± 0.3% | | 1.00 | 1.09 | 5826.02 |
| imported/rsc/long-needle2 | 31 | 22090.53 ± 0.1% | not timed | not timed | 216.32 ± 0.1% | 3.77 ± 0.1% | not timed | not timed | 22081.62 ± 0.1% | | 1.00 | 102.12 | 5863.92 |
| imported/rsc/easy0-32 | 26 | 1375.37 ± 2.3% | not timed | not timed | 1636.07 ± 2.9% | 148.45 ± 16.0% | not timed | not timed | 1379.65 ± 0.3% | | 1.00 | 0.84 | 9.26 |
| imported/rsc/easy0-1k | 26 | 12707.39 ± 1.9% | not timed | not timed | 12234.98 ± 0.8% | 2314.13 ± 12.9% | not timed | not timed | 12708.58 ± 0.1% | | 1.00 | 1.04 | 5.49 |
| imported/rsc/easy0-32k | 26 | 22644.67 ± 0.1% | not timed | not timed | 20306.15 ± 0.2% | 18710.81 ± 0.4% | not timed | not timed | 22702.96 ± 0.1% | | 1.00 | 1.12 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21214.10 ± 4.8% | not timed | not timed | 19479.07 ± 3.8% | 37270.28 ± 4.6% | not timed | not timed | 21168.66 ± 3.8% | | 1.00 | 1.09 | 0.57 |
| imported/rsc/easy1-32 | 19 | 814.69 ± 2.2% | not timed | not timed | 645.64 ± 0.5% | 131.20 ± 16.5% | not timed | not timed | 808.78 ± 2.3% | | 1.01 | 1.26 | 6.21 |
| imported/rsc/easy1-1k | 19 | 16685.60 ± 0.4% | not timed | not timed | 12976.98 ± 0.2% | 2481.39 ± 15.8% | not timed | not timed | 16556.18 ± 2.0% | | 1.01 | 1.29 | 6.72 |
| imported/rsc/easy1-32k | 19 | 523370.15 ± 2.1% | not timed | not timed | 405699.98 ± 0.6% | 20405.00 ± 29.3% | not timed | not timed | 518277.30 ± 0.2% | | 1.01 | 1.29 | 25.65 |
| imported/rsc/easy1-1mb | 19 | 16772546.66 ± 0.1% | not timed | not timed | 13081782.32 ± 0.2% | 37537.75 ± 5.1% | not timed | not timed | 16625696.09 ± 0.4% | | 1.01 | 1.28 | 446.82 |
| imported/rsc/medium-32 | 27 | 784.19 ± 0.2% | not timed | not timed | 636.79 ± 0.1% | 70.15 ± 10.3% | not timed | not timed | 778.17 ± 2.0% | | 1.01 | 1.23 | 11.18 |
| imported/rsc/medium-1k | 27 | 13946.07 ± 0.4% | not timed | not timed | 11323.32 ± 0.1% | 72.19 ± 0.1% | not timed | not timed | 13869.69 ± 0.1% | | 1.01 | 1.23 | 193.18 |
| imported/rsc/medium-32k | 27 | 434338.83 ± 0.1% | not timed | not timed | 353173.07 ± 0.1% | 48.67 ± 0.1% | not timed | not timed | 431168.83 ± 0.1% | | 1.01 | 1.23 | 8923.31 |
| imported/rsc/medium-1mb | 27 | 13918603.70 ± 0.3% | not timed | not timed | 11337960.63 ± 0.6% | 48.71 ± 0.4% | not timed | not timed | 13795690.26 ± 0.1% | | 1.01 | 1.23 | 285770.04 |
| imported/rsc/hard-32 | 58 | 423.29 ± 0.1% | not timed | not timed | 360.90 ± 0.0% | 49.74 ± 9.2% | not timed | not timed | 424.88 ± 2.1% | | 1.00 | 1.17 | 8.51 |
| imported/rsc/hard-1k | 27 | 13503.29 ± 0.6% | not timed | not timed | 11502.15 ± 0.2% | 40.84 ± 0.0% | not timed | not timed | 13675.10 ± 0.2% | | 0.99 | 1.17 | 330.65 |
| imported/rsc/hard-32k | 27 | 420553.97 ± 0.5% | not timed | not timed | 363021.23 ± 0.1% | 29.34 ± 0.0% | not timed | not timed | 427348.59 ± 0.4% | | 0.98 | 1.16 | 14333.11 |
| imported/rsc/hard-1mb | 51 | 8447380.63 ± 0.3% | not timed | not timed | 7196019.85 ± 0.2% | 29.37 ± 0.1% | not timed | not timed | 8476353.90 ± 0.2% | | 1.00 | 1.17 | 287590.64 |
| imported/rsc/reallyhard0-32 | 58 | 270.82 ± 0.2% | not timed | not timed | 224.65 ± 0.0% | 49.83 ± 7.7% | not timed | not timed | 270.11 ± 2.7% | | 1.00 | 1.21 | 5.43 |
| imported/rsc/reallyhard0-1k | 27 | 578.64 ± 0.2% | not timed | not timed | 586.01 ± 0.2% | 40.80 ± 0.1% | not timed | not timed | 577.64 ± 0.1% | | 1.00 | 0.99 | 14.18 |
| imported/rsc/reallyhard0-32k | 27 | 598.31 ± 0.2% | not timed | not timed | 617.33 ± 0.0% | 29.41 ± 0.1% | not timed | not timed | 596.91 ± 0.2% | | 1.00 | 0.97 | 20.35 |
| imported/rsc/reallyhard0-1mb | 51 | 591.04 ± 0.3% | not timed | not timed | 613.27 ± 0.1% | 29.41 ± 0.1% | not timed | not timed | 574.39 ± 0.4% | | 1.03 | 0.96 | 20.10 |
| imported/rsc/reallyreallyhard0-32 | 47 | 297.63 ± 2.0% | not timed | not timed | 196.47 ± 0.7% | 60.91 ± 11.9% | not timed | not timed | 297.35 ± 2.1% | | 1.00 | 1.51 | 4.89 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6949.15 ± 0.1% | not timed | not timed | 5907.50 ± 0.0% | 34.21 ± 0.7% | not timed | not timed | 6948.95 ± 0.1% | | 1.00 | 1.18 | 203.13 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21786.78 ± 0.1% | not timed | not timed | 19219.40 ± 0.1% | 24.74 ± 1.2% | not timed | not timed | 21780.68 ± 0.0% | | 1.00 | 1.13 | 880.50 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21257.40 ± 1.3% | not timed | not timed | 19661.97 ± 2.0% | 24.55 ± 1.2% | not timed | not timed | 21379.73 ± 0.7% | | 0.99 | 1.08 | 865.74 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 291.23 ± 1.9% | not timed | not timed | 214.53 ± 0.2% | 61.44 ± 11.8% | not timed | not timed | 290.97 ± 1.9% | | 1.00 | 1.36 | 4.74 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5844.77 ± 0.1% | not timed | not timed | 6232.78 ± 0.1% | 34.29 ± 0.4% | not timed | not timed | 5838.39 ± 0.1% | | 1.00 | 0.94 | 170.44 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 20872.60 ± 0.1% | not timed | not timed | 19305.55 ± 0.1% | 24.86 ± 1.5% | not timed | not timed | 21128.61 ± 0.0% | | 0.99 | 1.08 | 839.74 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20666.83 ± 2.2% | not timed | not timed | 18981.63 ± 2.0% | 24.70 ± 4.6% | not timed | not timed | 20569.53 ± 1.7% | | 1.00 | 1.09 | 836.69 |
| imported/sherlock/name-sherlock | 776 | 19516.80 ± 2.4% | not timed | not timed | 18405.73 ± 0.2% | 10078.32 ± 24.3% | not timed | not timed | 19508.26 ± 1.9% | | 1.00 | 1.06 | 1.94 |
| imported/sherlock/name-holmes | 2766 | 14489.80 ± 5.8% | not timed | not timed | 15443.03 ± 0.3% | 3124.92 ± 28.2% | not timed | not timed | 14746.68 ± 4.9% | | 0.98 | 0.94 | 4.64 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19437.87 ± 1.9% | not timed | not timed | 18330.92 ± 0.4% | 7856.31 ± 29.4% | not timed | not timed | 19523.90 ± 0.4% | | 1.00 | 1.06 | 2.47 |
| imported/sherlock/name-sherlock-casei | 816 | 15355.61 ± 0.2% | not timed | not timed | 4011.40 ± 0.3% | 32.48 ± 0.7% | not timed | not timed | 15382.60 ± 0.3% | | 1.00 | 3.83 | 472.82 |
| imported/sherlock/name-holmes-casei | 2802 | 9182.13 ± 3.5% | not timed | not timed | 3317.87 ± 0.1% | 37.42 ± 0.2% | not timed | not timed | 9263.69 ± 1.4% | | 0.99 | 2.77 | 245.40 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12215.13 ± 0.2% | not timed | not timed | 3951.06 ± 0.1% | 32.46 ± 0.1% | not timed | not timed | 12223.24 ± 0.1% | | 1.00 | 3.09 | 376.32 |
| imported/sherlock/name-whitespace | 1461 | 14996.11 ± 2.0% | not timed | not timed | 14370.68 ± 0.2% | 7362.36 ± 48.3% | not timed | not timed | 15002.24 ± 6.2% | | 1.00 | 1.04 | 2.04 |
| imported/sherlock/name-alt1 | 1142 | 11458.28 ± 2.3% | not timed | not timed | 16333.20 ± 1.1% | 4127.09 ± 27.3% | not timed | not timed | 11477.11 ± 0.4% | | 1.00 | 0.70 | 2.78 |
| imported/sherlock/name-alt2 | 3542 | 8743.79 ± 0.4% | not timed | not timed | 3828.60 ± 0.1% | 31.36 ± 0.1% | not timed | not timed | 8735.19 ± 0.4% | | 1.00 | 2.28 | 278.84 |
| imported/sherlock/name-alt3 | 4507 | 5515.23 ± 0.4% | not timed | not timed | 3628.48 ± 0.1% | 9.92 ± 0.4% | not timed | not timed | 5510.78 ± 0.3% | | 1.00 | 1.52 | 556.18 |
| imported/sherlock/name-alt3-casei | 4593 | 1517.00 ± 1.7% | not timed | not timed | 285.70 ± 0.4% | 6.44 ± 0.2% | not timed | not timed | 1507.98 ± 1.6% | | 1.01 | 5.31 | 235.71 |
| imported/sherlock/name-alt4 | 3686 | 6273.04 ± 0.1% | not timed | not timed | 3781.04 ± 0.1% | 31.26 ± 0.2% | not timed | not timed | 6260.95 ± 0.1% | | 1.00 | 1.66 | 200.68 |
| imported/sherlock/name-alt4-casei | 4254 | 2750.67 ± 11.5% | not timed | not timed | 2576.38 ± 0.3% | 19.70 ± 3.1% | not timed | not timed | 2770.45 ± 1.0% | | 0.99 | 1.07 | 139.65 |
| imported/sherlock/name-alt5 | 4028 | 6320.55 ± 0.2% | not timed | not timed | 3744.87 ± 0.2% | 21.71 ± 0.0% | not timed | not timed | 6319.62 ± 0.3% | | 1.00 | 1.69 | 291.13 |
| imported/sherlock/name-alt5-casei | 4104 | 3421.12 ± 2.6% | not timed | not timed | 2221.62 ± 0.1% | 14.30 ± 0.2% | not timed | not timed | 3420.52 ± 0.9% | | 1.00 | 1.54 | 239.20 |
| imported/sherlock/no-match-uncommon | 0 | 21402.60 ± 0.4% | not timed | not timed | 19386.78 ± 0.3% | 35754.68 ± 0.3% | not timed | not timed | 21438.07 ± 0.3% | | 1.00 | 1.10 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19420.16 ± 0.3% | not timed | not timed | 19326.96 ± 0.9% | 1282.71 ± 1.0% | not timed | not timed | 19418.65 ± 0.4% | | 1.00 | 1.00 | 15.14 |
| imported/sherlock/no-match-really-common | 0 | 15098.55 ± 0.2% | not timed | not timed | 18500.14 ± 0.4% | 1278.30 ± 0.5% | not timed | not timed | 15107.71 ± 0.2% | | 1.00 | 0.82 | 11.81 |
| imported/sherlock/the-lower | 21654 | 2231.41 ± 1.3% | not timed | not timed | 2322.17 ± 0.6% | 239.08 ± 18.4% | not timed | not timed | 2236.87 ± 0.8% | | 1.00 | 0.96 | 9.33 |
| imported/sherlock/the-upper | 2223 | 12242.72 ± 1.5% | not timed | not timed | 13548.23 ± 0.7% | 2698.62 ± 5.6% | not timed | not timed | 12251.62 ± 0.9% | | 1.00 | 0.90 | 4.54 |
| imported/sherlock/the-casei | 23961 | 1920.67 ± 1.3% | not timed | not timed | 1317.43 ± 0.2% | 34.87 ± 35.9% | not timed | not timed | 1921.27 ± 0.3% | | 1.00 | 1.46 | 55.08 |
| imported/sherlock/everything-greedy | 581881 | 286.39 ± 8.1% | not timed | not timed | 165.96 ± 0.2% | 28.75 ± 22.8% | not timed | not timed | 285.28 ± 0.3% | | 1.00 | 1.73 | 9.96 |
| imported/sherlock/everything-greedy-nl | 594933 | 523.79 ± 0.4% | not timed | not timed | 212.48 ± 0.3% | 33.14 ± 0.2% | not timed | not timed | 524.12 ± 0.6% | | 1.00 | 2.47 | 15.81 |
| imported/sherlock/letters | 447175 | 60.91 ± 0.4% | not timed | not timed | 33.10 ± 0.2% | 6.67 ± 3.0% | not timed | not timed | 61.03 ± 0.4% | | 1.00 | 1.84 | 9.13 |
| imported/sherlock/letters-upper | 14180 | 445.51 ± 1.4% | not timed | not timed | 370.99 ± 0.1% | 29.23 ± 20.3% | not timed | not timed | 445.54 ± 0.2% | | 1.00 | 1.20 | 15.24 |
| imported/sherlock/letters-lower | 432995 | 61.79 ± 1.0% | not timed | not timed | 33.67 ± 0.2% | 5.39 ± 37.1% | not timed | not timed | 62.09 ± 0.7% | | 1.00 | 1.84 | 11.46 |
| imported/sherlock/words | 447639 | 111.58 ± 0.4% | not timed | not timed | 83.08 ± 0.2% | 15.76 ± 13.7% | not timed | not timed | 111.89 ± 0.6% | | 1.00 | 1.34 | 7.08 |
| imported/sherlock/before-holmes | 4073 | 10161.56 ± 0.5% | not timed | not timed | 8406.96 ± 0.2% | 23.68 ± 1.8% | not timed | not timed | 10160.75 ± 0.0% | | 1.00 | 1.21 | 429.03 |
| imported/sherlock/before-after-holmes | 2593 | 9505.78 ± 0.7% | not timed | not timed | 9527.68 ± 0.4% | 23.84 ± 1.1% | not timed | not timed | 9480.62 ± 0.8% | | 1.00 | 1.00 | 398.79 |
| imported/sherlock/holmes-cochar-watson | 150 | 5200.33 ± 0.3% | not timed | not timed | 3430.84 ± 0.2% | 31.01 ± 0.1% | not timed | not timed | 5186.52 ± 0.3% | | 1.00 | 1.52 | 167.68 |
| imported/sherlock/holmes-coword-watson | 14309 | 1181.59 ± 0.6% | not timed | not timed | 1122.74 ± 0.1% | 6.79 ± 0.1% | not timed | not timed | 1188.43 ± 0.9% | | 0.99 | 1.05 | 174.14 |
| imported/sherlock/quotes | 14437 | 1490.70 ± 0.4% | not timed | not timed | 1752.20 ± 0.8% | 35.07 ± 0.1% | not timed | not timed | 1491.30 ± 0.2% | | 1.00 | 0.85 | 42.50 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17032.84 ± 0.3% | not timed | not timed | 16004.40 ± 0.3% | 36.87 ± 0.1% | not timed | not timed | 17037.94 ± 0.2% | | 1.00 | 1.06 | 461.99 |
| imported/sherlock/word-ending-n | 35297 | 476.49 ± 0.3% | not timed | not timed | 409.86 ± 0.0% | 23.44 ± 20.5% | not timed | not timed | 476.77 ± 1.0% | | 1.00 | 1.16 | 20.33 |
| imported/sherlock/repeated-class-negation | 2130 | 12388.90 ± 0.3% | not timed | not timed | 11039.97 ± 0.5% | 11.55 ± 0.2% | not timed | not timed | 12344.45 ± 0.7% | | 1.00 | 1.12 | 1072.29 |
| imported/sherlock/ing-suffix | 20547 | 557.68 ± 0.9% | not timed | not timed | 516.85 ± 0.1% | 28.72 ± 30.8% | not timed | not timed | 558.47 ± 0.3% | | 1.00 | 1.08 | 19.42 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1553.14 ± 0.2% | not timed | not timed | 2109.78 ± 0.2% | 20.54 ± 0.1% | not timed | not timed | 1616.34 ± 0.3% | | 0.96 | 0.74 | 75.60 |
| opt/accelerate/whole-line | 239963 | 459.37 ± 0.2% | not timed | not timed | 370.10 ± 0.2% | 91.79 ± 16.1% | not timed | not timed | 458.80 ± 0.3% | | 1.00 | 1.24 | 5.00 |
| opt/accelerate/non-dna | 16745 | 422.32 ± 1.0% | not timed | not timed | 401.39 ± 0.1% | 29.54 ± 21.5% | not timed | not timed | 422.01 ± 0.4% | | 1.00 | 1.05 | 14.30 |
| opt/backtrack/words-english | 40536 | 133.00 ± 1.6% | not timed | not timed | 96.88 ± 0.1% | 19.72 ± 8.7% | not timed | not timed | 132.95 ± 6.1% | | 1.00 | 1.37 | 6.74 |
| opt/fixed-length/too-small-ascii | 0 | 1332.60 ± 0.3% | not timed | not timed | 704.27 ± 2.0% | 79.66 ± 0.9% | not timed | not timed | 1332.70 ± 0.6% | | 1.00 | 1.89 | 16.73 |
| opt/fixed-length/too-big-ascii | 0 | 10252.16 ± 0.5% | not timed | not timed | 5681.14 ± 1.6% | 123.41 ± 0.5% | not timed | not timed | 10233.15 ± 0.9% | | 1.00 | 1.80 | 83.07 |
| opt/fixed-length/go33484-1 | 0 | 1980034.24 ± 0.9% | not timed | not timed | 1095227.64 ± 0.7% | 61872.48 ± 0.4% | not timed | not timed | 1986090.00 ± 1.3% | | 1.00 | 1.81 | 32.00 |
| opt/fixed-length/go33484-2 | 0 | 1976645.41 ± 1.1% | not timed | not timed | 1095507.45 ± 1.2% | 32470.64 ± 2.5% | not timed | not timed | 1988055.92 ± 1.6% | | 0.99 | 1.80 | 60.87 |
| opt/fixed-length/go33484-3 | 0 | 195938.05 ± 1.0% | not timed | not timed | 108717.33 ± 0.3% | 765.65 ± 0.2% | not timed | not timed | 198382.17 ± 2.0% | | 0.99 | 1.80 | 255.91 |
| opt/literal-alt/one-pattern | 1 | 560.93 ± 1.9% | not timed | not timed | 543.54 ± 0.2% | 0.40 ± 0.1% | not timed | not timed | 560.19 ± 1.7% | | 1.00 | 1.03 | 1409.21 |
| opt/onepass/fn-predicate | 916 | 373.68 ± 1.2% | not timed | not timed | 340.20 ± 0.1% | 201.40 ± 13.3% | not timed | not timed | 376.09 ± 0.6% | | 0.99 | 1.10 | 1.86 |
| opt/onepass/first-three-words-english | 35128 | 182.31 ± 1.7% | not timed | not timed | 203.78 ± 0.2% | 82.40 ± 12.7% | not timed | not timed | 184.58 ± 11.5% | | 0.99 | 0.89 | 2.21 |
| opt/prefilter/literal-english | 1 | 19220.77 ± 0.4% | not timed | not timed | 19355.27 ± 0.5% | 17274.43 ± 0.5% | not timed | not timed | 19252.81 ± 0.9% | | 1.00 | 0.99 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13416.41 ± 0.4% | not timed | not timed | 4310.96 ± 0.1% | 32.46 ± 1.5% | not timed | not timed | 13397.34 ± 0.7% | | 1.00 | 3.11 | 413.38 |
| opt/prefilter/literal-russian | 1 | 21372.36 ± 0.6% | not timed | not timed | 19952.33 ± 0.2% | 3325.66 ± 0.5% | not timed | not timed | 21385.42 ± 0.2% | | 1.00 | 1.07 | 6.43 |
| opt/prefilter/literal-casei-russian | 1 | 8553.10 ± 0.3% | not timed | not timed | 3891.55 ± 0.1% | 31.73 ± 0.3% | not timed | not timed | 8557.31 ± 0.1% | | 1.00 | 2.20 | 269.55 |
| opt/prefilter/rust-functions | 948 | 6816.33 ± 0.3% | not timed | not timed | 8903.24 ± 0.5% | 1866.21 ± 0.2% | not timed | not timed | 6817.01 ± 0.3% | | 1.00 | 0.77 | 3.65 |
| opt/reverse-anchored/word-end | 1 | 29613700.84 ± 0.1% | not timed | not timed | 21505775.73 ± 0.1% | 50.15 ± 0.2% | not timed | not timed | 29563822.19 ± 0.0% | | 1.00 | 1.38 | 590526.51 |
| opt/reverse-inner/holmes | 2593 | 9489.78 ± 2.0% | not timed | not timed | 9532.86 ± 0.7% | 23.89 ± 0.3% | not timed | not timed | 9450.91 ± 0.9% | | 1.00 | 1.00 | 397.25 |
| opt/reverse-inner/email | 47 | 35803.54 ± 1.6% | not timed | not timed | 44752.57 ± 0.4% | 32.29 ± 0.2% | not timed | not timed | 36121.85 ± 1.7% | | 0.99 | 0.80 | 1108.70 |
| opt/reverse-inner/factored-prefix | 3542 | 591.44 ± 0.2% | not timed | not timed | 595.28 ± 0.1% | 12.20 ± 0.2% | not timed | not timed | 590.03 ± 0.3% | | 1.00 | 0.99 | 48.50 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20250.78 ± 0.2% | not timed | not timed | 616.13 ± 0.4% | 75.03 ± 0.3% | not timed | not timed | 20266.25 ± 0.1% | | 1.00 | 32.87 | 269.91 |
| opt/reverse-inner/no-quadratic-forward | 0 | 606.79 ± 5.3% | not timed | not timed | 288.03 ± 0.4% | 24.86 ± 0.1% | not timed | not timed | 682.11 ± 1.6% | | 0.89 | 2.11 | 24.40 |
| opt/reverse-suffix/holmes | 4073 | 10147.53 ± 0.4% | not timed | not timed | 8449.00 ± 0.4% | 23.72 ± 1.0% | not timed | not timed | 10154.03 ± 0.2% | | 1.00 | 1.20 | 427.77 |
| opt/reverse-suffix/no-quadratic | 0 | 20496.26 ± 0.2% | not timed | not timed | 615.93 ± 0.1% | 75.04 ± 0.1% | not timed | not timed | 20488.62 ± 0.1% | | 1.00 | 33.28 | 273.13 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.65 ± 4.2% | not timed | not timed | 132.40 ± 0.1% | 13.07 ± 16.0% | not timed | not timed | 160.15 ± 2.5% | | 1.00 | 1.21 | 12.30 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 156.08 ± 3.0% | not timed | not timed | 130.07 ± 0.2% | 13.43 ± 15.3% | not timed | not timed | 160.75 ± 0.2% | | 0.97 | 1.20 | 11.63 |
| reported/i1095-word-repetition/unicode-search | 512 | 194.06 ± 24.0% | not timed | not timed | 0.55 ± 0.3% | 111.36 ± 1.6% | not timed | not timed | 200.26 ± 21.0% | | 0.97 | 352.60 | 1.74 |
| reported/i1095-word-repetition/ascii-search | 256 | 308.80 ± 11.9% | not timed | not timed | 295.09 ± 0.1% | 104.10 ± 0.7% | not timed | not timed | 309.30 ± 0.2% | | 1.00 | 1.05 | 2.97 |
| reported/i13-subset-regex/original-ascii | 4094 | 10216.76 ± 0.6% | not timed | not timed | 4482.70 ± 0.5% | 11.49 ± 0.3% | not timed | not timed | 10257.20 ± 1.3% | | 1.00 | 2.28 | 889.39 |
| reported/i13-subset-regex/original-unicode | 4094 | 10223.41 ± 1.1% | not timed | not timed | 250.29 ± 3.6% | 11.49 ± 0.1% | not timed | not timed | 10196.08 ± 1.1% | | 1.00 | 40.85 | 890.15 |
| reported/i13-subset-regex/big-ascii | 1955 | 9757.14 ± 2.0% | not timed | not timed | 68.05 ± 3.6% | 9.83 ± 0.1% | not timed | not timed | 9728.05 ± 2.9% | | 1.00 | 143.39 | 992.74 |
| reported/i13-subset-regex/big-unicode | 1955 | 9720.32 ± 2.3% | not timed | not timed | 12.21 ± 54.9% | 9.84 ± 0.2% | not timed | not timed | 9798.56 ± 1.9% | | 0.99 | 796.16 | 988.17 |
| reported/i13-subset-regex/huge-ascii | 55 | 9339.73 ± 2.3% | not timed | not timed | 11.01 ± 0.0% | 8.75 ± 0.1% | not timed | not timed | 9340.75 ± 2.3% | | 1.00 | 848.48 | 1067.56 |
| reported/i13-subset-regex/huge-unicode | 55 | 9274.66 ± 2.4% | not timed | not timed | 10.97 ± 0.3% | 8.74 ± 0.2% | not timed | not timed | 9349.05 ± 2.1% | | 0.99 | 845.12 | 1060.70 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.76 ± 0.1% | not timed | not timed | 11.02 ± 0.2% | 8.75 ± 1.2% | not timed | not timed | 5.73 ± 0.0% | | 1.01 | 0.52 | 0.66 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.73 ± 0.0% | not timed | not timed | 11.02 ± 0.5% | 8.73 ± 0.2% | not timed | not timed | 5.73 ± 0.1% | | 1.00 | 0.52 | 0.66 |
| reported/i787-keywords/ascii | 5674 | 481.27 ± 0.3% | not timed | not timed | 104.72 ± 0.1% | 6.57 ± 0.2% | not timed | not timed | 481.89 ± 0.6% | | 1.00 | 4.60 | 73.23 |
| reported/i787-keywords/opt-ascii | 5674 | 481.54 ± 0.3% | not timed | not timed | 271.12 ± 0.2% | 10.34 ± 0.1% | not timed | not timed | 481.60 ± 0.3% | | 1.00 | 1.78 | 46.55 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.2% | not timed | not timed | 4.92 ± 0.2% | 0.05 ± 0.5% | not timed | not timed | 7.17 ± 0.3% | | 1.00 | 1.46 | 145.57 |
| slow/quadratic-regex-2x | 199 | 3.45 ± 0.1% | not timed | not timed | 2.76 ± 0.1% | 0.01 ± 0.2% | not timed | not timed | 3.40 ± 0.5% | | 1.01 | 1.25 | 269.44 |
| slow/quadratic-haystack-1x | 100 | 22.57 ± 7.0% | not timed | not timed | 10.03 ± 0.3% | 1.02 ± 13.7% | not timed | not timed | 22.62 ± 1.5% | | 1.00 | 2.25 | 22.24 |
| slow/quadratic-haystack-2x | 200 | 20.10 ± 1.2% | not timed | not timed | 5.52 ± 0.1% | 0.55 ± 0.8% | not timed | not timed | 20.10 ± 7.0% | | 1.00 | 3.64 | 36.75 |
| unicode/codepoints/any-one | 1112064 | 291.45 ± 0.4% | not timed | not timed | 176.81 ± 0.1% | 18.49 ± 0.6% | not timed | not timed | 292.47 ± 0.7% | | 1.00 | 1.65 | 15.76 |
| unicode/codepoints/any-all | 4382592 | 284.65 ± 0.2% | not timed | not timed | 246.87 ± 0.2% | 108.83 ± 0.3% | not timed | not timed | 284.64 ± 0.1% | | 1.00 | 1.15 | 2.62 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.78 ± 1.1% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 602.09 ± 0.2% | not timed | not timed | 615.14 ± 0.2% | 132.61 ± 0.2% | not timed | not timed | 601.89 ± 0.3% | | 1.00 | 0.98 | 4.54 |
| unicode/overlapping-words/ascii | 6156 | 45.74 ± 0.3% | not timed | not timed | 39.32 ± 0.2% | 3.93 ± 1.5% | not timed | not timed | 45.70 ± 0.3% | | 1.00 | 1.16 | 11.64 |
| unicode/overlapping-words/english | 6156 | 26.66 ± 3.3% | not timed | not timed | 6.14 ± 0.3% | 2.35 ± 0.8% | not timed | not timed | 26.36 ± 3.5% | | 1.01 | 4.34 | 11.34 |
| unicode/overlapping-words/russian | 5710 | 12.97 ± 6.3% | not timed | not timed | 5.39 ± 0.2% | 6.31 ± 9.9% | not timed | not timed | 12.89 ± 0.7% | | 1.01 | 2.41 | 2.06 |
| unicode/word/boundary-any-english | 450561 | 122.80 ± 7.5% | not timed | not timed | 82.67 ± 0.5% | 12.27 ± 21.7% | not timed | not timed | 125.12 ± 0.3% | | 0.98 | 1.49 | 10.01 |
| unicode/word/boundary-long-english | 3466 | 606.39 ± 0.6% | not timed | not timed | 603.43 ± 0.1% | 32.21 ± 0.3% | not timed | not timed | 606.38 ± 0.6% | | 1.00 | 1.00 | 18.83 |
| unicode/word/around-holmes-english | 27 | 17735.73 ± 0.1% | not timed | not timed | 19027.61 ± 0.6% | 22.03 ± 0.6% | not timed | not timed | 17637.00 ± 1.2% | | 1.01 | 0.93 | 804.96 |
| wild/bibleref/long | 874 | 571.05 ± 0.2% | not timed | not timed | 585.14 ± 0.3% | 6.70 ± 0.2% | not timed | not timed | 569.68 ± 0.3% | | 1.00 | 0.98 | 85.19 |
| wild/bibleref/short | 30 | 29.70 ± 1.9% | not timed | not timed | 32.18 ± 0.6% | 14.17 ± 12.1% | not timed | not timed | 29.82 ± 2.4% | | 1.00 | 0.92 | 2.10 |
| wild/bibleref/line | 874 | 398.41 ± 1.8% | not timed | not timed | 223.50 ± 0.1% | 9.25 ± 8.1% | not timed | not timed | 398.38 ± 0.1% | | 1.00 | 1.78 | 43.08 |
| wild/caddy/caddy | 6 | 424.76 ± 2.3% | not timed | not timed | 248.80 ± 0.1% | 69.06 ± 13.4% | not timed | not timed | 424.46 ± 0.4% | | 1.00 | 1.71 | 6.15 |
| wild/dot-star-capture/rust-src-tools | 6 | 1059.00 ± 0.8% | not timed | not timed | 350.19 ± 0.2% | 13.49 ± 0.2% | not timed | not timed | 1062.87 ± 0.6% | | 1.00 | 3.02 | 78.50 |
| wild/ruff/noqa | 84 | 442.89 ± 0.2% | not timed | not timed | 481.92 ± 0.1% | 19.78 ± 2.4% | not timed | not timed | 444.68 ± 0.2% | | 1.00 | 0.92 | 22.39 |
| wild/ruff/unnecessary-coding-comment | 16 | 977.00 ± 0.5% | not timed | not timed | 701.65 ± 0.0% | 135.86 ± 10.9% | not timed | not timed | 970.56 ± 0.5% | | 1.01 | 1.39 | 7.19 |
| wild/ruff/string-quote-prefix | 2972 | 1427.95 ± 0.6% | not timed | not timed | 491.81 ± 0.3% | 375.80 ± 30.3% | not timed | not timed | 1430.33 ± 0.6% | | 1.00 | 2.90 | 3.80 |
| wild/ruff/space-around-operator | 1224378 | 225.66 ± 1.8% | not timed | not timed | 189.61 ± 0.1% | 18.23 ± 1.7% | not timed | not timed | 225.85 ± 1.3% | | 1.00 | 1.19 | 12.38 |
| wild/ruff/shebang | 282 | 1018.40 ± 0.6% | not timed | not timed | 330.63 ± 0.1% | 121.02 ± 10.0% | not timed | not timed | 1021.05 ± 0.3% | | 1.00 | 3.08 | 8.41 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13522.77 ± 0.2% | not timed | not timed | 13850.28 ± 0.5% | 6924.25 ± 0.4% | not timed | not timed | 13528.96 ± 0.2% | | 1.00 | 0.98 | 1.95 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12818.18 ± 0.5% | not timed | not timed | 13405.37 ± 0.7% | 6394.08 ± 0.5% | not timed | not timed | 12844.37 ± 0.1% | | 1.00 | 0.96 | 2.00 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12689.13 ± 0.8% | not timed | not timed | 13717.73 ± 0.7% | 6670.59 ± 36.7% | not timed | not timed | 12687.00 ± 5.5% | | 1.00 | 0.93 | 1.90 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9773.02 ± 0.4% | not timed | not timed | 13544.61 ± 0.1% | 6750.68 ± 1.1% | not timed | not timed | 9772.94 ± 0.1% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 463.05 ± 0.4% | not timed | not timed | 65.35 ± 0.4% | 2.23 ± 0.7% | not timed | not timed | 462.98 ± 0.8% | | 1.00 | 7.09 | 207.64 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 41.9% | not timed | not timed | 0.01 ± 5.7% | 0.01 ± 22.4% | not timed | not timed | 0.03 ± 1.2% | | 0.99 | 3.02 | 4.03 |
| dictionary/compile/english-15 | 1 | 0.34 ± 0.6% | not timed | not timed | 0.07 ± 0.8% | 0.10 ± 14.1% | not timed | not timed | 0.34 ± 32.6% | | 1.00 | 4.94 | 3.39 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.24 ± 1.1% | not timed | not timed | 0.02 ± 0.9% | 34.82 ± 5.2% | not timed | not timed | 0.24 ± 1.5% | | 1.00 | 12.66 | 0.0068 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.43 ± 2.6% | not timed | not timed | 11.53 ± 0.2% | 51.70 ± 16.8% | not timed | not timed | 47.77 ± 2.4% | | 0.99 | 4.11 | 0.92 |
| reported/i787-keywords/compile | 1 | 36.20 ± 4.3% | not timed | not timed | 2.14 ± 0.9% | 17.37 ± 25.7% | not timed | not timed | 36.27 ± 5.0% | | 1.00 | 16.92 | 2.08 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 408.33 ± 1.5% | not timed | not timed | 122.94 ± 0.3% | 563.42 ± 10.4% | not timed | not timed | 412.68 ± 2.3% | | 0.99 | 3.32 | 0.72 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 48.56 ± 2.2% | not timed | not timed | 4.13 ± 0.7% | 43.63 ± 17.3% | not timed | not timed | 49.16 ± 2.7% | | 0.99 | 11.77 | 1.11 |
| unicode/compile/one-letter | 53 | 6.65 ± 10.7% | not timed | not timed | 4.48 ± 0.5% | 65.56 ± 5.9% | not timed | not timed | 6.68 ± 2.8% | | 1.00 | 1.49 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.05 ± 17.9% | not timed | not timed | 0.10 ± 1.2% | 64.29 ± 8.3% | not timed | not timed | 1.08 ± 1.5% | | 0.97 | 10.64 | 0.0164 |
| unicode/compile/fifty-letters-ascii | 1 | 231.80 ± 7.8% | not timed | not timed | 52.28 ± 0.6% | 201.30 ± 16.7% | not timed | not timed | 236.51 ± 14.5% | | 0.98 | 4.43 | 1.15 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 370.45 ± 25.3% | not timed | not timed | 47.67 ± 0.3% | 700.34 ± 18.3% | not timed | not timed | 374.70 ± 16.2% | | 0.99 | 7.77 | 0.53 |
| unicode/compile/match-every-line-ascii | 4 | 648.57 ± 23.9% | not timed | not timed | 145.63 ± 0.3% | 659.27 ± 23.8% | not timed | not timed | 668.56 ± 16.3% | | 0.97 | 4.45 | 0.98 |
| unicode/compile/negated-class-matches-codepoint | 1 | 331.95 ± 7.1% | not timed | not timed | 50.09 ± 0.3% | 1252.61 ± 27.8% | not timed | not timed | 331.48 ± 1.7% | | 1.00 | 6.63 | 0.27 |
| wild/bibleref/compile | 3 | 5.72 ± 7.7% | not timed | not timed | 1.90 ± 0.5% | 31.71 ± 12.9% | not timed | not timed | 5.97 ± 23.5% | | 0.96 | 3.01 | 0.18 |
| wild/url/compile | 1 | 0.53 ± 15.8% | not timed | not timed | 0.14 ± 0.8% | 0.45 ± 32.5% | not timed | not timed | 0.54 ± 13.1% | | 0.99 | 3.68 | 1.19 |

