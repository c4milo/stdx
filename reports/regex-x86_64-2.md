# bench-regex

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 7763 64-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/47290499140 |
| Date | 2026-12-04 |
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
| literal: a word | 217 | 36502.41 ± 5.6% | 9474.11 ± 1.0% | 22.85 ± 11.2% | 30900.80 ± 1.6% | 8765.51 ± 15.6% | 10.70 ± 0.2% | 76.38 ± 2.1% | 37406.84 ± 3.4% | 3.85 | 0.98 | 1.18 | 4.16 |
| literal: a word that is not there | 0 | 52587.08 ± 1.1% | 8380.57 ± 2.8% | 22.81 ± 0.2% | 39525.47 ± 1.1% | 29966.92 ± 0.9% | 10.70 ± 0.1% | 72.62 ± 0.7% | 52644.42 ± 3.5% | 6.27 | 1.00 | 1.33 | 1.75 |
| literal: one of four words | 661 | 11728.79 ± 1.1% | 1373.41 ± 1.4% | 11.10 ± 3.9% | 9096.96 ± 0.2% | 19.05 ± 1.5% | 3.97 ± 0.6% | 6.52 ± 0.3% | 11653.88 ± 4.8% | 8.54 | 1.01 | 1.29 | 615.63 |
| literal: a word in any case | 217 | 32508.45 ± 2.5% | 1467.09 ± 3.2% | 15.75 ± 2.6% | 9210.79 ± 0.7% | 37.29 ± 1.1% | refused | differs | 32560.04 ± 2.3% | 22.16 | 1.00 | 3.53 | 871.71 |
| literal: an href attribute | 33 | 29985.05 ± 3.9% | 532.88 ± 1.4% | 20.98 ± 2.6% | 27276.11 ± 2.4% | 2046.87 ± 3.0% | 8.19 ± 10.5% | 66.78 ± 7.1% | 30035.51 ± 3.7% | 56.27 | 1.00 | 1.10 | 14.65 |
| literal: a word, second text | 123 | 38450.94 ± 2.6% | 3741.75 ± 1.0% | 22.61 ± 0.3% | 31752.90 ± 1.4% | 7219.82 ± 3.2% | 11.87 ± 0.2% | 65.89 ± 6.6% | 38264.88 ± 1.3% | 10.28 | 1.00 | 1.21 | 5.33 |
| class: two capitalized words | 1331 | 937.32 ± 3.9% | 525.55 ± 0.8% | 20.91 ± 5.3% | 505.82 ± 0.4% | 34.29 ± 10.5% | 9.28 ± 0.3% | 59.16 ± 13.9% | 937.99 ± 0.6% | 1.78 | 1.00 | 1.85 | 27.34 |
| class: a word that ends in ing | 3399 | 502.64 ± 0.8% | 502.14 ± 0.8% | 14.26 ± 0.4% | 472.76 ± 0.7% | 25.77 ± 0.9% | 5.29 ± 0.4% | 17.17 ± 0.7% | 501.95 ± 0.7% | 1.00 | 1.00 | 1.06 | 19.50 |
| class: a word in capitals | 2332 | 1280.43 ± 9.7% | 530.67 ± 1.6% | 22.16 ± 14.0% | 497.33 ± 0.3% | 36.79 ± 0.9% | 10.35 ± 1.5% | 77.15 ± 0.3% | 1286.27 ± 0.5% | 2.41 | 1.00 | 2.57 | 34.80 |
| class: a number | 8288 | 2254.55 ± 0.3% | 725.57 ± 0.8% | 22.25 ± 0.5% | 1483.15 ± 1.1% | 36.31 ± 12.5% | 0.33 ± 0.3% | 56.49 ± 0.5% | 2250.12 ± 0.4% | 3.11 | 1.00 | 1.52 | 62.10 |
| class: two capitalized words, second text | 5359 | 443.75 ± 0.4% | 443.28 ± 1.3% | 18.93 ± 1.3% | 416.88 ± 15.6% | 30.14 ± 13.7% | 10.51 ± 0.1% | 54.15 ± 1.8% | 442.08 ± 0.9% | 1.00 | 1.00 | 1.06 | 14.72 |
| other: a word between two words | 6104 | 708.49 ± 0.6% | 521.18 ± 0.5% | 18.64 ± 0.6% | 702.02 ± 0.4% | 97.31 ± 10.2% | 7.26 ± 0.2% | 60.85 ± 1.1% | 717.46 ± 1.6% | 1.36 | 0.99 | 1.01 | 7.28 |
| other: a number before a unit, second text | 1481 | 7455.28 ± 0.7% | 937.94 ± 0.3% | 20.91 ± 4.9% | 6347.65 ± 0.5% | 34.98 ± 10.5% | 10.86 ± 0.8% | 58.93 ± 1.5% | 7466.87 ± 0.7% | 7.95 | 1.00 | 1.17 | 213.13 |
| other: a heading's start tag | 110 | 18575.84 ± 2.1% | 649.58 ± 1.1% | 21.71 ± 1.4% | 2045.23 ± 1.2% | 1474.10 ± 3.5% | 10.00 ± 0.7% | 78.46 ± 0.6% | 18705.30 ± 0.6% | 28.60 | 0.99 | 9.08 | 12.60 |
| other: a whole word | 217 | 22865.10 ± 5.4% | 528.36 ± 1.4% | 20.87 ± 1.3% | 22632.14 ± 2.3% | 41.04 ± 2.6% | 9.40 ± 1.8% | 46.25 ± 2.9% | 23272.38 ± 1.4% | 43.28 | 0.98 | 1.01 | 557.18 |
| other: a line's first word, second text | 3716 | 2239.12 ± 0.9% | 517.31 ± 0.1% | 24.41 ± 0.4% | 1715.50 ± 2.5% | 53.13 ± 1.6% | refused | refused | 2248.42 ± 0.9% | 4.33 | 1.00 | 1.31 | 42.15 |
| other: fourteen octets before an x | 87 | 24452.63 ± 1.2% | 197.35 ± 0.8% | 6.58 ± 5.3% | 2958.68 ± 2.2% | 8.97 ± 2.0% | differs | 17.05 ± 3.0% | 24488.96 ± 1.0% | 123.90 | 1.00 | 8.26 | 2725.83 |
| other: a Greek word | 21815 | 437.31 ± 0.5% | 332.51 ± 0.3% | 29.94 ± 0.2% | 264.57 ± 0.7% | 44.42 ± 7.7% | differs | refused | 438.11 ± 8.2% | 1.32 | 1.00 | 1.65 | 9.85 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 26.47 ± 0.3% | 26.37 ± 9.8% | 0.85 ± 2.2% | 16.80 ± 5.0% | 2.29 ± 5.3% | differs | 3.47 ± 13.0% | 26.42 ± 0.8% | 1.00 | 1.00 | 1.58 | 11.58 |
| a UUID | 32895 | 23.13 ± 2.1% | 23.17 ± 0.1% | 0.67 ± 0.7% | 12.80 ± 3.0% | 2.50 ± 0.4% | 0.44 ± 0.1% | 3.20 ± 1.7% | 23.14 ± 0.2% | 1.00 | 1.00 | 1.81 | 9.27 |
| an IPv4 address | 33176 | 33.73 ± 1.2% | 33.91 ± 2.3% | 1.86 ± 0.9% | 24.01 ± 0.6% | 5.66 ± 1.2% | differs | 3.47 ± 4.6% | 33.93 ± 0.2% | 0.99 | 0.99 | 1.40 | 5.96 |
| a date and time | 32954 | 31.18 ± 0.3% | 31.29 ± 1.9% | 1.33 ± 2.7% | 17.88 ± 0.2% | 6.59 ± 2.7% | 0.76 ± 0.2% | 6.02 ± 4.6% | 31.15 ± 1.1% | 1.00 | 1.00 | 1.74 | 4.73 |
| a field path | 32606 | 28.86 ± 0.2% | 28.85 ± 4.6% | 0.94 ± 1.3% | 19.37 ± 0.5% | 2.92 ± 11.3% | differs | 2.33 ± 1.2% | 28.80 ± 12.1% | 1.00 | 1.00 | 1.49 | 9.87 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 8.48 ± 0.5% | 8.48 ± 0.4% | 8.50 ± 0.6% | 10.66 ± 4.7% | 4.79 ± 2.9% | 0.63 ± 0.3% | none | 8.52 ± 0.2% | 1.00 | 1.00 | 0.80 | 1.77 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 188.52 ± 0.9% | 187.92 ± 18.7% | 221.35 ± 0.6% | 79.24 ± 2.6% | 181.18 ± 1.6% | 538.12 ± 2.6% | 3979.41 ± 0.9% | 188.47 ± 0.5% | 1.00 | 1.00 | 2.38 | 1.04 |
| a UUID | 62 | 128.31 ± 0.6% | 128.69 ± 0.5% | 143.68 ± 1.4% | 46.09 ± 2.7% | 90.48 ± 3.8% | 200.98 ± 1.6% | 4135.97 ± 0.2% | 128.41 ± 0.8% | 1.00 | 1.00 | 2.78 | 1.42 |
| an IPv4 address | 29 | 354.08 ± 2.5% | 354.70 ± 1.3% | 485.58 ± 15.0% | 70.53 ± 0.7% | 112.62 ± 2.0% | 335.05 ± 8.9% | 7145.73 ± 0.7% | 353.67 ± 9.9% | 1.00 | 1.00 | 5.02 | 3.14 |
| a date and time | 56 | 261.89 ± 0.7% | 263.01 ± 0.3% | 327.09 ± 0.4% | 68.31 ± 1.1% | 123.03 ± 0.8% | 371.54 ± 2.4% | 4265.98 ± 15.6% | 262.52 ± 0.2% | 1.00 | 1.00 | 3.83 | 2.13 |
| a field path | 39 | 190.61 ± 0.8% | 190.95 ± 0.2% | 222.69 ± 0.4% | 73.74 ± 4.0% | 171.83 ± 26.1% | 574.26 ± 1.8% | 4882.55 ± 1.1% | 190.95 ± 0.8% | 1.00 | 1.00 | 2.58 | 1.11 |
| literal: a word | 7 | 548.40 ± 0.5% | 585.43 ± 3.8% | 1044.56 ± 1.1% | 495.77 ± 1.6% | 572.37 ± 1.2% | 1286.64 ± 0.2% | 25012.33 ± 1.5% | 545.14 ± 17.8% | 0.94 | 1.01 | 1.11 | 0.96 |
| literal: a word that is not there | 8 | 521.94 ± 0.5% | 562.63 ± 0.8% | 975.99 ± 0.7% | 447.93 ± 0.5% | 548.10 ± 2.1% | 1204.34 ± 0.6% | 23856.31 ± 2.7% | 524.16 ± 0.3% | 0.93 | 1.00 | 1.17 | 0.95 |
| literal: one of four words | 26 | 211.98 ± 1.1% | 331.36 ± 4.7% | 441.41 ± 7.6% | 41.86 ± 8.9% | 215.74 ± 1.6% | 455.75 ± 0.7% | 12494.09 ± 0.6% | 212.64 ± 0.7% | 0.64 | 1.00 | 5.06 | 0.98 |
| literal: a word in any case | 11 | 376.93 ± 19.7% | 395.91 ± 0.3% | 569.07 ± 14.3% | 14.60 ± 0.7% | 597.67 ± 2.8% | refused | 19682.71 ± 1.1% | 375.17 ± 2.0% | 0.95 | 1.00 | 25.82 | 0.63 |
| literal: an href attribute | 12 | 300.35 ± 0.2% | 309.87 ± 1.3% | 406.90 ± 12.1% | 36.74 ± 0.5% | 421.18 ± 2.0% | 997.96 ± 0.6% | 18710.27 ± 0.9% | 299.98 ± 2.1% | 0.97 | 1.00 | 8.18 | 0.71 |
| literal: a word, second text | 10 | 462.52 ± 2.5% | 495.99 ± 7.2% | 814.61 ± 29.6% | 402.32 ± 3.7% | 476.51 ± 4.4% | 1032.15 ± 3.7% | 21618.24 ± 1.8% | 467.14 ± 2.6% | 0.93 | 0.99 | 1.15 | 0.97 |
| class: two capitalized words | 23 | 400.87 ± 1.4% | 425.03 ± 0.4% | 623.47 ± 0.3% | 94.31 ± 1.8% | 445.12 ± 1.9% | 948.33 ± 1.4% | 6452.60 ± 10.5% | 401.72 ± 0.7% | 0.94 | 1.00 | 4.25 | 0.90 |
| class: a word that ends in ing | 9 | 475.83 ± 1.1% | 530.93 ± 2.7% | 937.75 ± 0.5% | 114.58 ± 4.3% | 622.10 ± 2.9% | 1479.21 ± 3.1% | 15417.62 ± 0.3% | 475.63 ± 2.8% | 0.90 | 1.00 | 4.15 | 0.76 |
| class: a word in capitals | 16 | 425.36 ± 0.4% | 451.72 ± 0.3% | 738.63 ± 0.3% | 121.69 ± 3.0% | 635.79 ± 0.8% | 1355.82 ± 0.5% | 8446.24 ± 2.9% | 426.20 ± 0.8% | 0.94 | 1.00 | 3.50 | 0.67 |
| class: a number | 6 | 533.41 ± 0.8% | 573.71 ± 0.6% | 1085.98 ± 0.3% | 36.82 ± 0.4% | 1157.36 ± 1.7% | 2301.24 ± 19.7% | 20432.07 ± 0.8% | 531.61 ± 1.4% | 0.93 | 1.00 | 14.49 | 0.46 |
| class: two capitalized words, second text | 23 | 399.25 ± 11.5% | 419.96 ± 7.8% | 621.64 ± 3.6% | 94.48 ± 1.2% | 444.70 ± 1.7% | 927.88 ± 1.9% | 6455.26 ± 0.3% | 401.06 ± 1.3% | 0.95 | 1.00 | 4.23 | 0.90 |
| other: a word between two words | 13 | 463.49 ± 0.5% | 479.27 ± 1.4% | 754.54 ± 1.7% | 120.42 ± 1.2% | 433.86 ± 2.3% | 1012.98 ± 3.0% | 14191.47 ± 0.2% | 463.72 ± 0.8% | 0.97 | 1.00 | 3.85 | 1.07 |
| other: a number before a unit, second text | 15 | 343.72 ± 0.6% | 379.53 ± 0.1% | 556.15 ± 1.3% | 33.65 ± 11.5% | 528.13 ± 22.5% | 1126.84 ± 0.4% | 13377.01 ± 0.9% | 343.99 ± 0.5% | 0.91 | 1.00 | 10.21 | 0.65 |
| other: a heading's start tag | 13 | 310.29 ± 0.8% | 315.70 ± 0.6% | 417.99 ± 0.7% | 35.01 ± 0.8% | 517.17 ± 16.2% | 1077.57 ± 0.2% | 16404.68 ± 0.6% | 309.59 ± 4.6% | 0.98 | 1.00 | 8.86 | 0.60 |
| other: a whole word | 11 | 476.75 ± 14.7% | 503.42 ± 0.3% | 807.10 ± 0.5% | 110.93 ± 2.1% | 500.07 ± 5.4% | 1048.43 ± 1.5% | 21515.99 ± 1.2% | 476.27 ± 1.8% | 0.95 | 1.00 | 4.30 | 0.95 |
| other: a line's first word, second text | 17 | 442.02 ± 0.6% | 474.88 ± 0.7% | 771.35 ± 6.0% | 113.40 ± 1.1% | 586.04 ± 20.3% | refused | refused | 442.01 ± 0.9% | 0.93 | 1.00 | 3.90 | 0.75 |
| other: fourteen octets before an x | 16 | 79.32 ± 1.1% | 110.05 ± 2.1% | 125.18 ± 0.2% | 14.20 ± 0.3% | 387.17 ± 2.5% | 452.56 ± 1.8% | 12236.00 ± 0.4% | 79.35 ± 1.6% | 0.72 | 1.00 | 5.59 | 0.20 |
| other: a Greek word | 8 | 368.57 ± 2.4% | 498.62 ± 0.6% | 883.02 ± 0.4% | 46.18 ± 0.7% | 1142.12 ± 2.2% | 2157.65 ± 0.9% | refused | 368.58 ± 0.8% | 0.74 | 1.00 | 7.98 | 0.32 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 38658.63 ± 1.5% | not timed | not timed | 26639.65 ± 2.6% | 1912.79 ± 26.3% | not timed | not timed | 38838.67 ± 21.5% | | 1.00 | 1.45 | 20.21 |
| 01-literal/sherlock-casei-en | 522 | 35530.35 ± 0.9% | not timed | not timed | 7032.59 ± 2.2% | 28.26 ± 15.8% | not timed | not timed | 35533.38 ± 1.8% | | 1.00 | 5.05 | 1257.44 |
| 01-literal/sherlock-ru | 724 | 38451.29 ± 1.6% | not timed | not timed | 27624.43 ± 0.7% | 1058.39 ± 15.3% | not timed | not timed | 38244.37 ± 1.7% | | 1.01 | 1.39 | 36.33 |
| 01-literal/sherlock-casei-ru | 746 | 9339.32 ± 0.9% | not timed | not timed | 5493.61 ± 0.6% | 30.43 ± 3.5% | not timed | not timed | 9352.84 ± 0.4% | | 1.00 | 1.70 | 306.94 |
| 01-literal/sherlock-zh | 30 | 44951.48 ± 0.8% | not timed | not timed | 36279.53 ± 1.4% | 1261.79 ± 0.7% | not timed | not timed | 45081.88 ± 1.6% | | 1.00 | 1.24 | 35.63 |
| 02-literal-alternate/sherlock-en | 714 | 10229.01 ± 0.7% | not timed | not timed | 8743.47 ± 0.9% | 14.78 ± 4.9% | not timed | not timed | 10297.21 ± 0.9% | | 0.99 | 1.17 | 691.94 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2098.69 ± 0.5% | not timed | not timed | 1818.03 ± 0.4% | 9.52 ± 0.8% | not timed | not timed | 2101.10 ± 1.2% | | 1.00 | 1.15 | 220.48 |
| 02-literal-alternate/sherlock-ru | 899 | 7904.27 ± 0.3% | not timed | not timed | 4250.46 ± 0.9% | 19.46 ± 0.6% | not timed | not timed | 7888.61 ± 0.7% | | 1.00 | 1.86 | 406.26 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2076.10 ± 0.6% | not timed | not timed | 1046.69 ± 0.1% | 8.51 ± 0.7% | not timed | not timed | 2077.43 ± 0.3% | | 1.00 | 1.98 | 243.99 |
| 02-literal-alternate/sherlock-zh | 207 | 14494.62 ± 1.3% | not timed | not timed | 10411.84 ± 2.4% | 27.73 ± 4.5% | not timed | not timed | 14615.96 ± 0.4% | | 0.99 | 1.39 | 522.71 |
| 03-date/ascii | 111817 | 109.10 ± 0.6% | not timed | not timed | 83.75 ± 3.1% | 0.18 ± 2.6% | not timed | not timed | 110.47 ± 4.3% | | 0.99 | 1.30 | 616.04 |
| 04-ruff-noqa/real | 84 | 435.10 ± 0.5% | not timed | not timed | 436.15 ± 0.3% | 14.64 ± 0.9% | not timed | not timed | 435.87 ± 0.3% | | 1.00 | 1.00 | 29.71 |
| 04-ruff-noqa/tweaked | 44 | 738.73 ± 0.8% | not timed | not timed | 432.07 ± 1.7% | 293.85 ± 13.6% | not timed | not timed | 740.02 ± 0.4% | | 1.00 | 1.71 | 2.51 |
| 05-lexer-veryl/single | 124800 | 3.54 ± 2.2% | not timed | not timed | 4.13 ± 0.8% | 0.22 ± 4.9% | not timed | not timed | 3.51 ± 2.4% | | 1.01 | 0.86 | 16.37 |
| 06-cloud-flare-redos/original | 107 | 382.50 ± 0.4% | not timed | not timed | 192.55 ± 4.9% | 20.56 ± 2.9% | not timed | not timed | 382.91 ± 0.4% | | 1.00 | 1.99 | 18.61 |
| 06-cloud-flare-redos/simplified-short | 102 | 352.69 ± 6.6% | not timed | not timed | 192.49 ± 0.3% | 21.76 ± 0.7% | not timed | not timed | 362.99 ± 0.5% | | 0.97 | 1.83 | 16.21 |
| 06-cloud-flare-redos/simplified-long | 10000 | 511.67 ± 0.2% | not timed | not timed | 211.67 ± 0.3% | 23.98 ± 0.2% | not timed | not timed | 511.71 ± 0.4% | | 1.00 | 2.42 | 21.34 |
| 07-unicode-character-data/parse-line | 558784 | 198.02 ± 3.1% | not timed | not timed | 162.00 ± 1.0% | 36.73 ± 9.5% | not timed | not timed | 192.44 ± 2.0% | | 1.03 | 1.22 | 5.39 |
| 08-words/all-english | 56691 | 106.65 ± 0.7% | not timed | not timed | 74.17 ± 2.4% | 10.17 ± 11.7% | not timed | not timed | 98.26 ± 13.2% | | 1.09 | 1.44 | 10.48 |
| 08-words/long-english | 839 | 535.20 ± 1.6% | not timed | not timed | 513.18 ± 0.4% | 26.71 ± 0.2% | not timed | not timed | 536.72 ± 0.2% | | 1.00 | 1.04 | 20.04 |
| 09-aws-keys/full | 0 | 944.94 ± 0.5% | not timed | not timed | 449.27 ± 1.6% | 48.83 ± 4.3% | not timed | not timed | 946.59 ± 0.4% | | 1.00 | 2.10 | 19.35 |
| 09-aws-keys/quick | 0 | 987.05 ± 0.3% | not timed | not timed | 803.62 ± 0.8% | 329.72 ± 0.5% | not timed | not timed | 986.65 ± 0.3% | | 1.00 | 1.23 | 2.99 |
| 10-bounded-repeat/letters-en | 1833 | 485.80 ± 1.0% | not timed | not timed | 431.81 ± 0.8% | 16.94 ± 1.4% | not timed | not timed | 486.33 ± 0.2% | | 1.00 | 1.13 | 28.67 |
| 10-bounded-repeat/letters-ru | 3475 | 430.76 ± 0.4% | not timed | not timed | 402.18 ± 0.5% | 19.74 ± 5.3% | not timed | not timed | 430.93 ± 2.6% | | 1.00 | 1.07 | 21.82 |
| 10-bounded-repeat/context | 53 | 85.25 ± 3.2% | not timed | not timed | 55.26 ± 0.7% | 16.95 ± 8.2% | not timed | not timed | 85.91 ± 3.7% | | 0.99 | 1.54 | 5.03 |
| 10-bounded-repeat/capitals | 11 | 559.12 ± 9.6% | not timed | not timed | 531.66 ± 1.2% | 30.58 ± 2.4% | not timed | not timed | 559.91 ± 9.2% | | 1.00 | 1.05 | 18.28 |
| 11-unstructured-to-json/extract | 600 | 60.27 ± 1.8% | not timed | not timed | 62.27 ± 9.6% | 40.21 ± 0.5% | not timed | not timed | 60.71 ± 15.9% | | 0.99 | 0.97 | 1.50 |
| 12-dictionary/single | 1 | 460.33 ± 1.4% | not timed | not timed | 442.08 ± 0.7% | 0.33 ± 4.5% | not timed | not timed | 464.66 ± 1.6% | | 0.99 | 1.04 | 1404.35 |
| 14-quadratic/1x | 100 | 21.85 ± 37.2% | not timed | not timed | 9.10 ± 4.6% | 0.78 ± 6.2% | not timed | not timed | 22.02 ± 1.0% | | 0.99 | 2.40 | 27.86 |
| 14-quadratic/2x | 200 | 19.85 ± 0.3% | not timed | not timed | 4.91 ± 1.6% | 0.43 ± 2.9% | not timed | not timed | 19.81 ± 1.0% | | 1.00 | 4.04 | 45.91 |
| 14-quadratic/10x | 1000 | 11.59 ± 2.7% | not timed | not timed | 1.05 ± 0.3% | 0.09 ± 1.4% | not timed | not timed | 11.57 ± 1.4% | | 1.00 | 11.05 | 124.93 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 0.97 ± 0.6% | not timed | not timed | 0.39 ± 0.4% | 0.48 ± 3.4% | not timed | not timed | 0.97 ± 1.1% | | 1.00 | 2.50 | 2.04 |
| 04-ruff-noqa/compile-real | 1 | 93.20 ± 22.5% | not timed | not timed | 12.82 ± 1.2% | 124.77 ± 1.8% | not timed | not timed | 94.46 ± 4.8% | | 0.99 | 7.27 | 0.75 |
| 05-lexer-veryl/compile-single | 1 | 11.94 ± 0.5% | not timed | not timed | 2.36 ± 1.6% | 5.96 ± 2.0% | not timed | not timed | 11.99 ± 0.5% | | 1.00 | 5.05 | 2.00 |
| 07-unicode-character-data/compile | 1 | 103.13 ± 0.7% | not timed | not timed | 24.19 ± 1.1% | 33.01 ± 1.7% | not timed | not timed | 104.26 ± 1.0% | | 0.99 | 4.26 | 3.12 |
| 09-aws-keys/compile-full | 1 | 42.34 ± 1.2% | not timed | not timed | 7.48 ± 1.1% | 20.69 ± 4.0% | not timed | not timed | 42.65 ± 1.1% | | 0.99 | 5.66 | 2.05 |
| 09-aws-keys/compile-quick | 1 | 146.32 ± 1.1% | not timed | not timed | 44.66 ± 1.4% | 118.37 ± 2.3% | not timed | not timed | 149.53 ± 2.2% | | 0.98 | 3.28 | 1.24 |
| 10-bounded-repeat/compile-context | 1 | 46.19 ± 0.8% | not timed | not timed | 11.52 ± 0.8% | 14.96 ± 1.9% | not timed | not timed | 46.57 ± 1.5% | | 0.99 | 4.01 | 3.09 |
| 10-bounded-repeat/compile-capitals | 1 | 65.06 ± 0.9% | not timed | not timed | 8.73 ± 1.1% | 22.32 ± 2.2% | not timed | not timed | 65.96 ± 1.0% | | 0.99 | 7.46 | 2.91 |
| 11-unstructured-to-json/compile | 1 | 152.76 ± 0.8% | not timed | not timed | 36.34 ± 1.4% | 60.16 ± 4.9% | not timed | not timed | 155.74 ± 0.6% | | 0.98 | 4.20 | 2.54 |
| 12-dictionary/compile-single | 1 | 0.28 ± 1.9% | not timed | not timed | 0.07 ± 23.4% | 0.08 ± 25.9% | not timed | not timed | 0.28 ± 1.2% | | 1.00 | 4.18 | 3.41 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 5.33 ± 1.0% | not timed | not timed | 5.65 ± 0.5% | 0.49 ± 18.3% | not timed | not timed | 5.28 ± 0.8% | | 1.01 | 0.94 | 10.85 |
| dictionary/search/english-10 | 690 | 333.87 ± 14.6% | not timed | not timed | 108.40 ± 0.4% | 0.00 ± 0.4% | not timed | not timed | 335.02 ± 14.2% | | 1.00 | 3.08 | 73937.89 |
| dictionary/search/english-15 | 15 | 456.26 ± 1.5% | not timed | not timed | 443.04 ± 0.2% | 0.29 ± 4.3% | not timed | not timed | 460.01 ± 1.7% | | 0.99 | 1.03 | 1574.92 |
| folly/awyer-inn-busted | 1 | 18879.43 ± 5.5% | not timed | not timed | 112.86 ± 11.4% | 37.37 ± 0.3% | not timed | not timed | 18875.32 ± 0.5% | | 1.00 | 167.28 | 505.26 |
| folly/literal-never-match-rare | 0 | 54159.75 ± 16.5% | not timed | not timed | 39999.54 ± 26.7% | 53453.46 ± 1.4% | not timed | not timed | 54434.48 ± 0.9% | | 0.99 | 1.35 | 1.01 |
| folly/literal-never-match-frequent | 0 | 20342.18 ± 0.4% | not timed | not timed | 39596.75 ± 0.6% | 2085.39 ± 0.2% | not timed | not timed | 20280.92 ± 0.5% | | 1.00 | 0.51 | 9.75 |
| folly/literal-never-match-tricksy | 1 | 22541.96 ± 0.5% | not timed | not timed | 4725.93 ± 0.9% | 1499.77 ± 1.2% | not timed | not timed | 22493.98 ± 1.1% | | 1.00 | 4.77 | 15.03 |
| grep/every-line | 239963 | 1200.71 ± 2.7% | not timed | not timed | 789.84 ± 0.3% | 274.59 ± 30.5% | not timed | not timed | 1208.57 ± 1.9% | | 0.99 | 1.52 | 4.37 |
| grep/long-words-ascii | 5073 | 490.00 ± 0.4% | not timed | not timed | 413.37 ± 0.1% | 37.95 ± 14.5% | not timed | not timed | 491.18 ± 0.6% | | 1.00 | 1.19 | 12.91 |
| imported/leipzig/twain | 811 | 42785.18 ± 23.3% | not timed | not timed | 36602.48 ± 2.1% | 9886.45 ± 18.7% | not timed | not timed | 43916.35 ± 3.6% | | 0.97 | 1.17 | 4.33 |
| imported/leipzig/twain-insensitive | 965 | 14869.67 ± 1.6% | not timed | not timed | 11160.31 ± 0.2% | 35.18 ± 4.5% | not timed | not timed | 14868.32 ± 2.2% | | 1.00 | 1.33 | 422.64 |
| imported/leipzig/shing | 1540 | 22183.80 ± 5.0% | not timed | not timed | 18635.48 ± 2.3% | 29.59 ± 3.8% | not timed | not timed | 22287.16 ± 3.3% | | 1.00 | 1.19 | 749.62 |
| imported/leipzig/huck-saw | 262 | 20437.05 ± 10.8% | not timed | not timed | 15572.40 ± 1.4% | 24.97 ± 0.6% | not timed | not timed | 20461.30 ± 10.3% | | 1.00 | 1.31 | 818.48 |
| imported/leipzig/word-ending-nn | 262 | 534.36 ± 0.2% | not timed | not timed | 532.11 ± 0.2% | 20.85 ± 0.4% | not timed | not timed | 534.64 ± 0.1% | | 1.00 | 1.00 | 25.63 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9384.99 ± 2.8% | not timed | not timed | 3087.57 ± 2.4% | 9.66 ± 2.3% | not timed | not timed | 9421.29 ± 2.8% | | 1.00 | 3.04 | 971.60 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 16700.41 ± 9.1% | not timed | not timed | 14117.76 ± 2.2% | 14.89 ± 4.9% | not timed | not timed | 16841.59 ± 12.0% | | 0.99 | 1.18 | 1121.58 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4946.60 ± 0.6% | not timed | not timed | 704.85 ± 0.3% | 9.39 ± 0.9% | not timed | not timed | 4965.93 ± 0.4% | | 1.00 | 7.02 | 526.70 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 14517.29 ± 7.7% | not timed | not timed | 530.83 ± 0.3% | 9.85 ± 1.2% | not timed | not timed | 14411.84 ± 2.6% | | 1.01 | 27.35 | 1473.68 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 13655.19 ± 3.0% | not timed | not timed | 530.89 ± 0.7% | 8.49 ± 0.7% | not timed | not timed | 13799.67 ± 4.5% | | 0.99 | 25.72 | 1608.45 |
| imported/leipzig/tom-river | 2 | 10693.69 ± 1.2% | not timed | not timed | 11104.39 ± 23.4% | 26.80 ± 5.2% | not timed | not timed | 10791.04 ± 11.4% | | 0.99 | 0.96 | 399.00 |
| imported/leipzig/ing | 78424 | 526.00 ± 0.8% | not timed | not timed | 491.90 ± 0.1% | 24.89 ± 2.7% | not timed | not timed | 508.12 ± 0.5% | | 1.04 | 1.07 | 21.14 |
| imported/leipzig/ing-whitespace | 55248 | 1555.90 ± 2.6% | not timed | not timed | 1883.79 ± 0.3% | 17.57 ± 3.2% | not timed | not timed | 1555.04 ± 2.6% | | 1.00 | 0.83 | 88.53 |
| imported/leipzig/awyer-inn | 209 | 8957.02 ± 0.8% | not timed | not timed | 11387.33 ± 0.4% | 19.42 ± 2.1% | not timed | not timed | 9003.27 ± 1.1% | | 0.99 | 0.79 | 461.29 |
| imported/leipzig/quotes-bounded | 8886 | 2010.55 ± 0.5% | not timed | not timed | 2794.85 ± 0.6% | 31.06 ± 0.5% | not timed | not timed | 2008.69 ± 0.6% | | 1.00 | 0.72 | 64.72 |
| imported/leipzig/non-ascii-alternate | 2 | 28554.93 ± 6.6% | not timed | not timed | 16249.25 ± 2.4% | 42.57 ± 5.3% | not timed | not timed | 29405.29 ± 4.4% | | 0.97 | 1.76 | 670.72 |
| imported/leipzig/math-symbols | 69 | 2129.41 ± 0.3% | not timed | not timed | 531.33 ± 0.2% | 31.34 ± 0.7% | not timed | not timed | 2129.35 ± 1.2% | | 1.00 | 4.01 | 67.94 |
| imported/leipzig/bounded-strings-ending-z | 0 | 534.79 ± 0.1% | not timed | not timed | 531.87 ± 0.6% | 20.02 ± 1.5% | not timed | not timed | 534.46 ± 0.8% | | 1.00 | 1.01 | 26.71 |
| imported/lh3lh3-reb/uri | 17549 | 754.13 ± 0.3% | not timed | not timed | 890.79 ± 3.6% | 23.57 ± 3.2% | not timed | not timed | 752.56 ± 2.0% | | 1.00 | 0.85 | 32.00 |
| imported/lh3lh3-reb/email | 15057 | 1219.82 ± 0.9% | not timed | not timed | 918.69 ± 0.5% | 25.73 ± 3.6% | not timed | not timed | 1218.17 ± 1.9% | | 1.00 | 1.33 | 47.40 |
| imported/lh3lh3-reb/date | 668 | 976.29 ± 13.8% | not timed | not timed | 815.89 ± 21.6% | 43.64 ± 2.3% | not timed | not timed | 976.21 ± 3.1% | | 1.00 | 1.20 | 22.37 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 631.86 ± 7.2% | not timed | not timed | 367.85 ± 1.2% | 12.78 ± 0.5% | not timed | not timed | 632.33 ± 0.5% | | 1.00 | 1.72 | 49.45 |
| imported/mariomka/email | 92 | 27239.61 ± 8.0% | not timed | not timed | 38480.39 ± 1.7% | 28.31 ± 0.3% | not timed | not timed | 28539.59 ± 3.6% | | 0.95 | 0.71 | 962.19 |
| imported/mariomka/uri | 5301 | 5156.14 ± 0.5% | not timed | not timed | 6403.57 ± 0.3% | 28.47 ± 0.6% | not timed | not timed | 5154.99 ± 1.0% | | 1.00 | 0.81 | 181.10 |
| imported/mariomka/ip | 5 | 2135.98 ± 3.0% | not timed | not timed | 2039.96 ± 0.8% | 18.00 ± 0.9% | not timed | not timed | 2134.23 ± 3.2% | | 1.00 | 1.05 | 118.64 |
| imported/rsc/no-exponential | 0 | 662.74 ± 6.5% | not timed | not timed | 328.63 ± 0.3% | 19.69 ± 0.9% | not timed | not timed | 657.54 ± 33.7% | | 1.01 | 2.02 | 33.66 |
| imported/rsc/literal | 1 | 1996.99 ± 3.7% | not timed | not timed | 1609.45 ± 1.2% | 159.78 ± 15.7% | not timed | not timed | 2042.12 ± 3.4% | | 0.98 | 1.24 | 12.50 |
| imported/rsc/not-literal | 2 | 806.95 ± 39.2% | not timed | not timed | 726.45 ± 3.8% | 41.56 ± 8.9% | not timed | not timed | 813.47 ± 0.5% | | 0.99 | 1.11 | 19.42 |
| imported/rsc/match-class | 1 | 1581.97 ± 1.8% | not timed | not timed | 1530.72 ± 0.9% | 50.11 ± 0.3% | not timed | not timed | 1583.40 ± 0.4% | | 1.00 | 1.03 | 31.57 |
| imported/rsc/match-class-in-range | 1 | 1580.96 ± 1.7% | not timed | not timed | 2623.70 ± 1.3% | 51.39 ± 12.8% | not timed | not timed | 1572.49 ± 1.8% | | 1.01 | 0.60 | 30.77 |
| imported/rsc/match-class-unicode | 1 | 482.51 ± 1.8% | not timed | not timed | 456.26 ± 0.2% | 51.19 ± 12.3% | not timed | not timed | 483.04 ± 3.4% | | 1.00 | 1.06 | 9.43 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1223.22 ± 1.2% | not timed | not timed | 896.49 ± 8.0% | 205.26 ± 2.8% | not timed | not timed | 1227.02 ± 0.5% | | 1.00 | 1.36 | 5.96 |
| imported/rsc/anchored-literal-long-non-match | 0 | 18347.99 ± 16.5% | not timed | not timed | 13430.79 ± 1.3% | 3101.41 ± 2.1% | not timed | not timed | 18408.53 ± 0.5% | | 1.00 | 1.37 | 5.92 |
| imported/rsc/anchored-literal-short-match | 4 | 637.63 ± 1.2% | not timed | not timed | 510.34 ± 16.5% | 80.20 ± 23.3% | not timed | not timed | 636.54 ± 8.4% | | 1.00 | 1.25 | 7.95 |
| imported/rsc/anchored-literal-long-match | 4 | 9578.06 ± 26.6% | not timed | not timed | 7541.74 ± 0.7% | 1190.88 ± 20.7% | not timed | not timed | 9657.31 ± 2.2% | | 0.99 | 1.27 | 8.04 |
| imported/rsc/one-pass-short | 17 | 446.08 ± 1.4% | not timed | not timed | 219.09 ± 0.7% | 26.32 ± 30.9% | not timed | not timed | 448.16 ± 3.5% | | 1.00 | 2.04 | 16.95 |
| imported/rsc/one-pass-short-not | 17 | 239.47 ± 1.4% | not timed | not timed | 228.83 ± 0.9% | 25.04 ± 9.2% | not timed | not timed | 245.15 ± 1.6% | | 0.98 | 1.05 | 9.56 |
| imported/rsc/one-pass-long-prefix | 26 | 381.41 ± 0.5% | not timed | not timed | 280.34 ± 7.6% | 76.89 ± 36.6% | not timed | not timed | 377.12 ± 11.1% | | 1.01 | 1.36 | 4.96 |
| imported/rsc/one-pass-long-prefix-not | 26 | 382.22 ± 7.8% | not timed | not timed | 266.47 ± 6.7% | 56.07 ± 12.6% | not timed | not timed | 378.83 ± 0.8% | | 1.01 | 1.43 | 6.82 |
| imported/rsc/long-needle1 | 31 | 53757.61 ± 1.7% | not timed | not timed | 39445.11 ± 5.9% | 3.31 ± 0.5% | not timed | not timed | 53966.08 ± 1.2% | | 1.00 | 1.36 | 16228.13 |
| imported/rsc/long-needle2 | 31 | 56538.67 ± 2.1% | not timed | not timed | 172.07 ± 0.6% | 3.32 ± 0.2% | not timed | not timed | 56505.67 ± 0.8% | | 1.00 | 328.59 | 17030.05 |
| imported/rsc/easy0-32 | 26 | 1431.15 ± 7.8% | not timed | not timed | 1431.29 ± 2.0% | 126.15 ± 12.2% | not timed | not timed | 1441.13 ± 0.4% | | 0.99 | 1.00 | 11.34 |
| imported/rsc/easy0-1k | 26 | 16670.13 ± 2.9% | not timed | not timed | 15492.86 ± 3.8% | 1859.36 ± 18.8% | not timed | not timed | 16723.86 ± 2.5% | | 1.00 | 1.08 | 8.97 |
| imported/rsc/easy0-32k | 26 | 53591.06 ± 0.2% | not timed | not timed | 38386.37 ± 1.5% | 20453.16 ± 33.7% | not timed | not timed | 53682.86 ± 1.7% | | 1.00 | 1.40 | 2.62 |
| imported/rsc/easy0-1mb | 26 | 55273.45 ± 43.8% | not timed | not timed | 39737.77 ± 1.0% | 53629.87 ± 0.9% | not timed | not timed | 55629.62 ± 1.2% | | 0.99 | 1.39 | 1.03 |
| imported/rsc/easy1-32 | 19 | 667.77 ± 1.5% | not timed | not timed | 646.81 ± 0.3% | 119.21 ± 21.0% | not timed | not timed | 690.85 ± 0.4% | | 0.97 | 1.03 | 5.60 |
| imported/rsc/easy1-1k | 19 | 13960.98 ± 2.2% | not timed | not timed | 13185.78 ± 1.3% | 1882.24 ± 9.9% | not timed | not timed | 14166.87 ± 11.4% | | 0.99 | 1.06 | 7.42 |
| imported/rsc/easy1-32k | 19 | 440390.07 ± 39.4% | not timed | not timed | 406404.06 ± 0.7% | 22577.96 ± 41.4% | not timed | not timed | 444846.48 ± 1.0% | | 0.99 | 1.08 | 19.51 |
| imported/rsc/easy1-1mb | 19 | 14162845.54 ± 1.5% | not timed | not timed | 13331688.17 ± 0.9% | 53273.71 ± 0.9% | not timed | not timed | 14250957.13 ± 0.4% | | 0.99 | 1.06 | 265.85 |
| imported/rsc/medium-32 | 27 | 660.05 ± 4.9% | not timed | not timed | 627.69 ± 0.5% | 60.28 ± 9.6% | not timed | not timed | 665.28 ± 1.3% | | 0.99 | 1.05 | 10.95 |
| imported/rsc/medium-1k | 27 | 11746.05 ± 6.0% | not timed | not timed | 11190.90 ± 0.5% | 61.16 ± 1.2% | not timed | not timed | 11862.78 ± 0.7% | | 0.99 | 1.05 | 192.05 |
| imported/rsc/medium-32k | 27 | 367992.22 ± 0.1% | not timed | not timed | 348243.26 ± 13.2% | 41.32 ± 4.6% | not timed | not timed | 370475.35 ± 0.3% | | 0.99 | 1.06 | 8906.39 |
| imported/rsc/medium-1mb | 27 | 11816248.57 ± 0.2% | not timed | not timed | 11146754.14 ± 0.8% | 41.59 ± 1.1% | not timed | not timed | 11822438.47 ± 3.5% | | 1.00 | 1.06 | 284088.38 |
| imported/rsc/hard-32 | 58 | 357.68 ± 0.6% | not timed | not timed | 340.81 ± 22.2% | 41.42 ± 14.4% | not timed | not timed | 365.88 ± 1.1% | | 0.98 | 1.05 | 8.63 |
| imported/rsc/hard-1k | 27 | 11427.36 ± 0.5% | not timed | not timed | 11180.05 ± 3.1% | 33.34 ± 0.6% | not timed | not timed | 11470.69 ± 17.5% | | 1.00 | 1.02 | 342.80 |
| imported/rsc/hard-32k | 27 | 357948.73 ± 5.7% | not timed | not timed | 348259.88 ± 1.1% | 25.62 ± 1.1% | not timed | not timed | 359254.61 ± 9.1% | | 1.00 | 1.03 | 13973.16 |
| imported/rsc/hard-1mb | 51 | 7271743.05 ± 0.4% | not timed | not timed | 6706771.39 ± 2.1% | 25.69 ± 1.0% | not timed | not timed | 7290201.77 ± 0.3% | | 1.00 | 1.08 | 283044.57 |
| imported/rsc/reallyhard0-32 | 58 | 255.32 ± 2.3% | not timed | not timed | 213.41 ± 1.1% | 41.07 ± 7.6% | not timed | not timed | 257.86 ± 2.4% | | 0.99 | 1.20 | 6.22 |
| imported/rsc/reallyhard0-1k | 27 | 511.73 ± 14.6% | not timed | not timed | 511.95 ± 1.5% | 33.31 ± 1.1% | not timed | not timed | 509.90 ± 5.5% | | 1.00 | 1.00 | 15.36 |
| imported/rsc/reallyhard0-32k | 27 | 529.32 ± 0.4% | not timed | not timed | 531.65 ± 0.4% | 25.51 ± 1.3% | not timed | not timed | 530.00 ± 3.1% | | 1.00 | 1.00 | 20.75 |
| imported/rsc/reallyhard0-1mb | 51 | 534.36 ± 0.4% | not timed | not timed | 533.02 ± 1.1% | 25.66 ± 0.4% | not timed | not timed | 533.95 ± 0.3% | | 1.00 | 1.00 | 20.83 |
| imported/rsc/reallyreallyhard0-32 | 47 | 272.58 ± 2.6% | not timed | not timed | 183.35 ± 0.3% | 50.62 ± 11.4% | not timed | not timed | 275.95 ± 1.6% | | 0.99 | 1.49 | 5.38 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6352.80 ± 1.1% | not timed | not timed | 6428.44 ± 0.4% | 28.22 ± 0.4% | not timed | not timed | 6365.91 ± 0.3% | | 1.00 | 0.99 | 225.12 |
| imported/rsc/reallyreallyhard0-32k | 16 | 45277.88 ± 0.1% | not timed | not timed | 32526.07 ± 1.8% | 21.01 ± 0.4% | not timed | not timed | 45291.73 ± 0.7% | | 1.00 | 1.39 | 2155.51 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 50431.49 ± 2.6% | not timed | not timed | 39174.69 ± 0.7% | 20.87 ± 0.7% | not timed | not timed | 50810.70 ± 4.5% | | 0.99 | 1.29 | 2415.96 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 260.23 ± 12.6% | not timed | not timed | 189.06 ± 1.4% | 51.13 ± 3.7% | not timed | not timed | 269.51 ± 3.4% | | 0.97 | 1.38 | 5.09 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5146.72 ± 0.9% | not timed | not timed | 6608.21 ± 35.1% | 28.21 ± 0.7% | not timed | not timed | 5199.48 ± 0.5% | | 0.99 | 0.78 | 182.47 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 41988.48 ± 0.4% | not timed | not timed | 32897.94 ± 0.4% | 21.01 ± 7.0% | not timed | not timed | 41923.26 ± 0.3% | | 1.00 | 1.28 | 1998.81 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 50335.60 ± 2.4% | not timed | not timed | 39354.26 ± 1.8% | 20.94 ± 0.3% | not timed | not timed | 50619.37 ± 1.3% | | 0.99 | 1.28 | 2403.92 |
| imported/sherlock/name-sherlock | 776 | 37021.52 ± 7.5% | not timed | not timed | 31534.28 ± 0.4% | 9394.74 ± 16.4% | not timed | not timed | 37267.36 ± 0.7% | | 0.99 | 1.17 | 3.94 |
| imported/sherlock/name-holmes | 2766 | 21362.49 ± 2.3% | not timed | not timed | 18412.60 ± 0.6% | 2946.21 ± 5.2% | not timed | not timed | 21371.49 ± 13.7% | | 1.00 | 1.16 | 7.25 |
| imported/sherlock/name-sherlock-holmes | 1365 | 37829.81 ± 1.6% | not timed | not timed | 31807.15 ± 51.4% | 7332.07 ± 20.5% | not timed | not timed | 37919.66 ± 2.3% | | 1.00 | 1.19 | 5.16 |
| imported/sherlock/name-sherlock-casei | 816 | 34092.79 ± 2.0% | not timed | not timed | 9393.37 ± 0.6% | 28.08 ± 1.7% | not timed | not timed | 34162.80 ± 0.7% | | 1.00 | 3.63 | 1213.99 |
| imported/sherlock/name-holmes-casei | 2802 | 18084.28 ± 1.4% | not timed | not timed | 5855.41 ± 0.3% | 35.23 ± 0.5% | not timed | not timed | 18173.78 ± 0.8% | | 1.00 | 3.09 | 513.38 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 29387.80 ± 3.5% | not timed | not timed | 8997.57 ± 15.2% | 28.35 ± 35.2% | not timed | not timed | 29355.00 ± 1.8% | | 1.00 | 3.27 | 1036.65 |
| imported/sherlock/name-whitespace | 1461 | 21235.60 ± 10.4% | not timed | not timed | 22179.21 ± 1.4% | 6305.38 ± 36.2% | not timed | not timed | 21271.25 ± 4.8% | | 1.00 | 0.96 | 3.37 |
| imported/sherlock/name-alt1 | 1142 | 20426.24 ± 1.6% | not timed | not timed | 22597.05 ± 0.9% | 3744.35 ± 18.3% | not timed | not timed | 20395.05 ± 2.5% | | 1.00 | 0.90 | 5.46 |
| imported/sherlock/name-alt2 | 3542 | 12227.92 ± 0.7% | not timed | not timed | 7725.37 ± 0.2% | 27.06 ± 32.9% | not timed | not timed | 12210.15 ± 0.7% | | 1.00 | 1.58 | 451.95 |
| imported/sherlock/name-alt3 | 4507 | 8434.72 ± 2.5% | not timed | not timed | 6955.49 ± 3.0% | 8.70 ± 23.6% | not timed | not timed | 8488.40 ± 6.2% | | 0.99 | 1.21 | 969.99 |
| imported/sherlock/name-alt3-casei | 4593 | 1586.73 ± 0.4% | not timed | not timed | 1086.96 ± 0.2% | 5.67 ± 10.4% | not timed | not timed | 1574.79 ± 4.3% | | 1.01 | 1.46 | 279.78 |
| imported/sherlock/name-alt4 | 3686 | 7069.33 ± 3.2% | not timed | not timed | 5859.36 ± 3.9% | 26.86 ± 2.4% | not timed | not timed | 6907.61 ± 2.5% | | 1.02 | 1.21 | 263.23 |
| imported/sherlock/name-alt4-casei | 4254 | 3162.78 ± 3.0% | not timed | not timed | 3120.14 ± 31.1% | 16.57 ± 6.4% | not timed | not timed | 3166.71 ± 1.3% | | 1.00 | 1.01 | 190.85 |
| imported/sherlock/name-alt5 | 4028 | 10437.50 ± 1.1% | not timed | not timed | 7374.42 ± 0.6% | 19.09 ± 2.2% | not timed | not timed | 10400.13 ± 1.9% | | 1.00 | 1.42 | 546.76 |
| imported/sherlock/name-alt5-casei | 4104 | 4803.95 ± 1.2% | not timed | not timed | 2392.95 ± 0.4% | 12.30 ± 0.4% | not timed | not timed | 4799.89 ± 19.1% | | 1.00 | 2.01 | 390.44 |
| imported/sherlock/no-match-uncommon | 0 | 54770.39 ± 2.6% | not timed | not timed | 46092.53 ± 43.0% | 44593.74 ± 1.3% | not timed | not timed | 54874.50 ± 0.7% | | 1.00 | 1.19 | 1.23 |
| imported/sherlock/no-match-common | 0 | 52899.97 ± 1.4% | not timed | not timed | 46227.16 ± 0.9% | 1572.80 ± 0.5% | not timed | not timed | 52378.66 ± 1.6% | | 1.01 | 1.14 | 33.63 |
| imported/sherlock/no-match-really-common | 0 | 41745.75 ± 2.2% | not timed | not timed | 28586.21 ± 0.6% | 1571.38 ± 1.3% | not timed | not timed | 41629.14 ± 3.5% | | 1.00 | 1.46 | 26.57 |
| imported/sherlock/the-lower | 21654 | 2437.55 ± 10.9% | not timed | not timed | 2190.68 ± 1.5% | 208.59 ± 13.2% | not timed | not timed | 2443.36 ± 4.6% | | 1.00 | 1.11 | 11.69 |
| imported/sherlock/the-upper | 2223 | 16747.47 ± 6.8% | not timed | not timed | 18409.36 ± 0.8% | 2572.32 ± 21.0% | not timed | not timed | 16994.09 ± 11.4% | | 0.99 | 0.91 | 6.51 |
| imported/sherlock/the-casei | 23961 | 2299.07 ± 11.7% | not timed | not timed | 1129.86 ± 8.6% | 32.27 ± 17.6% | not timed | not timed | 2298.90 ± 0.7% | | 1.00 | 2.03 | 71.24 |
| imported/sherlock/everything-greedy | 581881 | 236.08 ± 7.2% | not timed | not timed | 145.91 ± 0.3% | 23.87 ± 29.9% | not timed | not timed | 240.66 ± 13.0% | | 0.98 | 1.62 | 9.89 |
| imported/sherlock/everything-greedy-nl | 594933 | 446.83 ± 0.2% | not timed | not timed | 186.42 ± 32.3% | 27.09 ± 4.5% | not timed | not timed | 447.05 ± 0.2% | | 1.00 | 2.40 | 16.49 |
| imported/sherlock/letters | 447175 | 48.88 ± 3.1% | not timed | not timed | 29.46 ± 1.4% | 4.52 ± 21.6% | not timed | not timed | 52.53 ± 10.7% | | 0.93 | 1.66 | 10.82 |
| imported/sherlock/letters-upper | 14180 | 383.07 ± 0.4% | not timed | not timed | 324.85 ± 0.3% | 25.13 ± 17.0% | not timed | not timed | 379.93 ± 1.0% | | 1.01 | 1.18 | 15.25 |
| imported/sherlock/letters-lower | 432995 | 49.68 ± 2.3% | not timed | not timed | 30.67 ± 0.4% | 6.18 ± 42.1% | not timed | not timed | 53.37 ± 1.4% | | 0.93 | 1.62 | 8.04 |
| imported/sherlock/words | 447639 | 91.56 ± 4.6% | not timed | not timed | 72.75 ± 0.3% | 11.78 ± 21.4% | not timed | not timed | 92.04 ± 2.2% | | 0.99 | 1.26 | 7.77 |
| imported/sherlock/before-holmes | 4073 | 9493.82 ± 1.2% | not timed | not timed | 9758.83 ± 8.3% | 20.28 ± 22.9% | not timed | not timed | 9518.05 ± 2.2% | | 1.00 | 0.97 | 468.04 |
| imported/sherlock/before-after-holmes | 2593 | 9210.55 ± 2.4% | not timed | not timed | 10935.30 ± 0.9% | 20.30 ± 1.0% | not timed | not timed | 9309.47 ± 1.1% | | 0.99 | 0.84 | 453.74 |
| imported/sherlock/holmes-cochar-watson | 150 | 7368.55 ± 0.5% | not timed | not timed | 5897.31 ± 0.4% | 26.92 ± 33.7% | not timed | not timed | 7360.09 ± 4.6% | | 1.00 | 1.25 | 273.73 |
| imported/sherlock/holmes-coword-watson | 14309 | 1116.29 ± 0.8% | not timed | not timed | 1076.36 ± 0.4% | 5.92 ± 0.6% | not timed | not timed | 1108.55 ± 0.2% | | 1.01 | 1.04 | 188.67 |
| imported/sherlock/quotes | 14437 | 1242.34 ± 0.9% | not timed | not timed | 1553.91 ± 0.9% | 29.29 ± 1.7% | not timed | not timed | 1234.28 ± 0.6% | | 1.01 | 0.80 | 42.41 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 25816.11 ± 1.6% | not timed | not timed | 24791.98 ± 1.2% | 31.68 ± 0.7% | not timed | not timed | 26220.89 ± 1.6% | | 0.98 | 1.04 | 814.99 |
| imported/sherlock/word-ending-n | 35297 | 403.78 ± 0.7% | not timed | not timed | 337.80 ± 1.4% | 20.20 ± 17.9% | not timed | not timed | 401.40 ± 1.4% | | 1.01 | 1.20 | 19.99 |
| imported/sherlock/repeated-class-negation | 2130 | 10790.29 ± 3.6% | not timed | not timed | 11730.64 ± 0.7% | 9.73 ± 0.5% | not timed | not timed | 10768.34 ± 1.0% | | 1.00 | 0.92 | 1108.49 |
| imported/sherlock/ing-suffix | 20547 | 487.27 ± 0.6% | not timed | not timed | 445.66 ± 3.6% | 24.70 ± 14.1% | not timed | not timed | 472.61 ± 2.5% | | 1.03 | 1.09 | 19.73 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1335.29 ± 0.4% | not timed | not timed | 1925.11 ± 0.3% | 17.84 ± 1.2% | not timed | not timed | 1334.10 ± 0.4% | | 1.00 | 0.69 | 74.85 |
| opt/accelerate/whole-line | 239963 | 436.51 ± 11.1% | not timed | not timed | 343.46 ± 6.7% | 65.40 ± 14.9% | not timed | not timed | 355.78 ± 0.5% | | 1.23 | 1.27 | 6.67 |
| opt/accelerate/non-dna | 16745 | 379.15 ± 2.1% | not timed | not timed | 362.75 ± 1.4% | 24.38 ± 20.4% | not timed | not timed | 358.29 ± 0.3% | | 1.06 | 1.05 | 15.55 |
| opt/backtrack/words-english | 40536 | 97.89 ± 2.7% | not timed | not timed | 85.24 ± 6.5% | 16.56 ± 17.9% | not timed | not timed | 96.70 ± 1.1% | | 1.01 | 1.15 | 5.91 |
| opt/fixed-length/too-small-ascii | 0 | 960.89 ± 0.5% | not timed | not timed | 621.11 ± 0.3% | 100.01 ± 31.5% | not timed | not timed | 964.01 ± 0.8% | | 1.00 | 1.55 | 9.61 |
| opt/fixed-length/too-big-ascii | 0 | 7953.61 ± 13.9% | not timed | not timed | 4918.18 ± 1.3% | 114.52 ± 0.5% | not timed | not timed | 7950.74 ± 28.7% | | 1.00 | 1.62 | 69.45 |
| opt/fixed-length/go33484-1 | 0 | 1529790.76 ± 0.2% | not timed | not timed | 945748.96 ± 3.2% | 59368.00 ± 0.8% | not timed | not timed | 1529263.80 ± 1.5% | | 1.00 | 1.62 | 25.77 |
| opt/fixed-length/go33484-2 | 0 | 1527249.01 ± 0.1% | not timed | not timed | 946491.32 ± 54.7% | 23702.04 ± 1.3% | not timed | not timed | 1530528.96 ± 0.4% | | 1.00 | 1.61 | 64.44 |
| opt/fixed-length/go33484-3 | 0 | 152804.14 ± 55.1% | not timed | not timed | 94576.25 ± 32.8% | 736.35 ± 3.9% | not timed | not timed | 152975.30 ± 0.8% | | 1.00 | 1.62 | 207.51 |
| opt/literal-alt/one-pattern | 1 | 508.04 ± 2.2% | not timed | not timed | 483.75 ± 0.9% | 0.32 ± 1.4% | not timed | not timed | 508.95 ± 2.3% | | 1.00 | 1.05 | 1606.83 |
| opt/onepass/fn-predicate | 916 | 323.63 ± 0.2% | not timed | not timed | 327.45 ± 2.8% | 176.20 ± 43.5% | not timed | not timed | 324.58 ± 0.4% | | 1.00 | 0.99 | 1.84 |
| opt/onepass/first-three-words-english | 35128 | 129.42 ± 10.6% | not timed | not timed | 189.08 ± 0.2% | 59.35 ± 15.0% | not timed | not timed | 129.70 ± 1.4% | | 1.00 | 0.68 | 2.18 |
| opt/prefilter/literal-english | 1 | 53614.55 ± 2.0% | not timed | not timed | 39593.82 ± 0.8% | 19126.57 ± 0.7% | not timed | not timed | 53873.14 ± 0.5% | | 1.00 | 1.35 | 2.80 |
| opt/prefilter/literal-casei-english | 1 | 36536.86 ± 10.8% | not timed | not timed | 11841.44 ± 0.6% | 28.37 ± 1.8% | not timed | not timed | 36871.52 ± 2.0% | | 0.99 | 3.09 | 1288.08 |
| opt/prefilter/literal-russian | 1 | 52394.59 ± 3.1% | not timed | not timed | 38020.73 ± 16.2% | 1501.54 ± 20.7% | not timed | not timed | 52687.43 ± 16.4% | | 0.99 | 1.38 | 34.89 |
| opt/prefilter/literal-casei-russian | 1 | 21671.58 ± 1.5% | not timed | not timed | 8172.46 ± 0.6% | 30.55 ± 0.6% | not timed | not timed | 21695.64 ± 1.1% | | 1.00 | 2.65 | 709.33 |
| opt/prefilter/rust-functions | 948 | 11736.70 ± 0.3% | not timed | not timed | 10260.88 ± 1.3% | 1547.03 ± 0.7% | not timed | not timed | 11722.16 ± 1.5% | | 1.00 | 1.14 | 7.59 |
| opt/reverse-anchored/word-end | 1 | 28204809.11 ± 4.1% | not timed | not timed | 22743451.69 ± 0.5% | 41.86 ± 0.3% | not timed | not timed | 29326785.96 ± 5.0% | | 0.96 | 1.24 | 673818.60 |
| opt/reverse-inner/holmes | 2593 | 9287.81 ± 0.6% | not timed | not timed | 10994.04 ± 0.3% | 19.79 ± 1.4% | not timed | not timed | 9330.03 ± 0.9% | | 1.00 | 0.84 | 469.43 |
| opt/reverse-inner/email | 47 | 52333.37 ± 4.7% | not timed | not timed | 57288.06 ± 10.6% | 27.08 ± 0.4% | not timed | not timed | 52999.43 ± 2.8% | | 0.99 | 0.91 | 1932.19 |
| opt/reverse-inner/factored-prefix | 3542 | 520.27 ± 0.4% | not timed | not timed | 516.14 ± 0.2% | 10.91 ± 0.6% | not timed | not timed | 518.70 ± 0.5% | | 1.00 | 1.01 | 47.67 |
| opt/reverse-inner/no-quadratic-backward | 0 | 17828.90 ± 16.1% | not timed | not timed | 533.47 ± 0.2% | 64.15 ± 1.1% | not timed | not timed | 17860.36 ± 0.4% | | 1.00 | 33.42 | 277.93 |
| opt/reverse-inner/no-quadratic-forward | 0 | 623.09 ± 4.8% | not timed | not timed | 245.68 ± 0.3% | 20.97 ± 3.7% | not timed | not timed | 622.29 ± 5.0% | | 1.00 | 2.54 | 29.72 |
| opt/reverse-suffix/holmes | 4073 | 9429.15 ± 2.3% | not timed | not timed | 9721.00 ± 0.7% | 19.81 ± 3.1% | not timed | not timed | 9455.11 ± 1.1% | | 1.00 | 0.97 | 476.03 |
| opt/reverse-suffix/no-quadratic | 0 | 17876.99 ± 0.2% | not timed | not timed | 533.31 ± 0.4% | 63.49 ± 1.9% | not timed | not timed | 17838.35 ± 9.6% | | 1.00 | 33.52 | 281.59 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 138.75 ± 3.1% | not timed | not timed | 136.84 ± 0.9% | 12.13 ± 29.4% | not timed | not timed | 138.76 ± 2.5% | | 1.00 | 1.01 | 11.44 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 139.16 ± 2.1% | not timed | not timed | 137.05 ± 1.0% | 11.94 ± 26.1% | not timed | not timed | 138.99 ± 14.3% | | 1.00 | 1.02 | 11.66 |
| reported/i1095-word-repetition/unicode-search | 512 | 143.31 ± 77.9% | not timed | not timed | 0.40 ± 2.0% | 91.49 ± 1.2% | not timed | not timed | 143.47 ± 77.8% | | 1.00 | 360.00 | 1.57 |
| reported/i1095-word-repetition/ascii-search | 256 | 268.56 ± 2.5% | not timed | not timed | 245.17 ± 0.2% | 78.32 ± 13.8% | not timed | not timed | 267.64 ± 1.2% | | 1.00 | 1.10 | 3.43 |
| reported/i13-subset-regex/original-ascii | 4094 | 9378.87 ± 2.1% | not timed | not timed | 3139.61 ± 1.7% | 9.65 ± 0.9% | not timed | not timed | 9457.91 ± 2.1% | | 0.99 | 2.99 | 972.19 |
| reported/i13-subset-regex/original-unicode | 4094 | 9385.66 ± 1.2% | not timed | not timed | 172.20 ± 2.0% | 9.65 ± 0.6% | not timed | not timed | 9356.26 ± 1.8% | | 1.00 | 54.50 | 972.18 |
| reported/i13-subset-regex/big-ascii | 1955 | 8689.71 ± 4.7% | not timed | not timed | 43.77 ± 4.1% | 8.19 ± 0.8% | not timed | not timed | 8874.26 ± 2.6% | | 0.98 | 198.55 | 1061.03 |
| reported/i13-subset-regex/big-unicode | 1955 | 8810.24 ± 2.2% | not timed | not timed | 7.76 ± 55.7% | 8.27 ± 0.7% | not timed | not timed | 8888.06 ± 1.6% | | 0.99 | 1135.20 | 1065.63 |
| reported/i13-subset-regex/huge-ascii | 55 | 8255.88 ± 2.8% | not timed | not timed | 7.24 ± 0.8% | 7.28 ± 0.9% | not timed | not timed | 8298.89 ± 3.2% | | 0.99 | 1140.44 | 1133.43 |
| reported/i13-subset-regex/huge-unicode | 55 | 8173.22 ± 1.3% | not timed | not timed | 7.22 ± 0.6% | 7.27 ± 2.2% | not timed | not timed | 8202.29 ± 2.9% | | 1.00 | 1132.57 | 1123.71 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.04 ± 0.5% | not timed | not timed | 7.19 ± 1.2% | 7.30 ± 1.8% | not timed | not timed | 4.96 ± 0.9% | | 1.02 | 0.70 | 0.69 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 4.64 ± 0.5% | not timed | not timed | 7.17 ± 0.8% | 7.26 ± 1.8% | not timed | not timed | 4.87 ± 0.5% | | 0.95 | 0.65 | 0.64 |
| reported/i787-keywords/ascii | 5674 | 412.54 ± 0.6% | not timed | not timed | 122.09 ± 0.4% | 4.61 ± 0.3% | not timed | not timed | 411.88 ± 0.9% | | 1.00 | 3.38 | 89.52 |
| reported/i787-keywords/opt-ascii | 5674 | 413.46 ± 0.3% | not timed | not timed | 214.01 ± 1.2% | 8.83 ± 0.8% | not timed | not timed | 412.43 ± 0.4% | | 1.00 | 1.93 | 46.84 |
| slow/quadratic-regex-1x | 100 | 6.15 ± 0.2% | not timed | not timed | 4.60 ± 0.5% | 0.04 ± 0.6% | not timed | not timed | 6.14 ± 0.4% | | 1.00 | 1.34 | 145.93 |
| slow/quadratic-regex-2x | 199 | 2.65 ± 1.1% | not timed | not timed | 2.49 ± 5.0% | 0.01 ± 2.8% | not timed | not timed | 2.93 ± 5.6% | | 0.91 | 1.06 | 247.41 |
| slow/quadratic-haystack-1x | 100 | 21.78 ± 10.0% | not timed | not timed | 9.11 ± 1.2% | 0.82 ± 15.1% | not timed | not timed | 21.96 ± 1.5% | | 0.99 | 2.39 | 26.44 |
| slow/quadratic-haystack-2x | 200 | 19.72 ± 12.6% | not timed | not timed | 4.91 ± 31.5% | 0.43 ± 25.9% | not timed | not timed | 19.84 ± 1.2% | | 0.99 | 4.01 | 45.45 |
| unicode/codepoints/any-one | 1112064 | 260.80 ± 39.1% | not timed | not timed | 181.36 ± 1.5% | 16.20 ± 27.8% | not timed | not timed | 261.64 ± 40.7% | | 1.00 | 1.44 | 16.10 |
| unicode/codepoints/any-all | 4382592 | 250.22 ± 8.4% | not timed | not timed | 234.43 ± 2.0% | 98.65 ± 0.5% | not timed | not timed | 250.00 ± 0.9% | | 1.00 | 1.07 | 2.54 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 6.30 ± 3.7% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 533.89 ± 0.9% | not timed | not timed | 531.70 ± 0.5% | 121.20 ± 0.8% | not timed | not timed | 534.76 ± 0.2% | | 1.00 | 1.00 | 4.40 |
| unicode/overlapping-words/ascii | 6156 | 30.62 ± 2.0% | not timed | not timed | 34.03 ± 3.5% | 3.49 ± 32.7% | not timed | not timed | 30.57 ± 3.0% | | 1.00 | 0.90 | 8.78 |
| unicode/overlapping-words/english | 6156 | 13.04 ± 10.8% | not timed | not timed | 2.47 ± 3.4% | 2.17 ± 0.3% | not timed | not timed | 12.15 ± 0.3% | | 1.07 | 5.28 | 6.00 |
| unicode/overlapping-words/russian | 5710 | 6.62 ± 0.2% | not timed | not timed | 2.34 ± 3.0% | 5.21 ± 13.8% | not timed | not timed | 6.15 ± 9.4% | | 1.08 | 2.84 | 1.27 |
| unicode/word/boundary-any-english | 450561 | 108.20 ± 3.0% | not timed | not timed | 73.55 ± 1.3% | 10.27 ± 15.3% | not timed | not timed | 107.89 ± 4.2% | | 1.00 | 1.47 | 10.54 |
| unicode/word/boundary-long-english | 3466 | 529.71 ± 1.6% | not timed | not timed | 521.98 ± 0.9% | 26.76 ± 14.3% | not timed | not timed | 532.63 ± 1.4% | | 0.99 | 1.01 | 19.80 |
| unicode/word/around-holmes-english | 27 | 41291.03 ± 2.8% | not timed | not timed | 37097.92 ± 3.7% | 18.48 ± 1.1% | not timed | not timed | 40852.53 ± 2.7% | | 1.01 | 1.11 | 2234.06 |
| wild/bibleref/long | 874 | 488.13 ± 0.5% | not timed | not timed | 497.84 ± 0.6% | 6.48 ± 0.4% | not timed | not timed | 489.40 ± 0.5% | | 1.00 | 0.98 | 75.34 |
| wild/bibleref/short | 30 | 19.38 ± 1.4% | not timed | not timed | 26.64 ± 1.1% | 11.61 ± 21.6% | not timed | not timed | 19.13 ± 2.5% | | 1.01 | 0.73 | 1.67 |
| wild/bibleref/line | 874 | 396.86 ± 25.8% | not timed | not timed | 218.76 ± 0.4% | 7.71 ± 1.6% | not timed | not timed | 397.24 ± 1.9% | | 1.00 | 1.81 | 51.44 |
| wild/caddy/caddy | 6 | 355.15 ± 1.2% | not timed | not timed | 246.48 ± 1.2% | 61.41 ± 13.5% | not timed | not timed | 355.59 ± 0.8% | | 1.00 | 1.44 | 5.78 |
| wild/dot-star-capture/rust-src-tools | 6 | 1276.40 ± 0.3% | not timed | not timed | 353.98 ± 0.2% | 11.47 ± 0.3% | not timed | not timed | 1274.65 ± 0.7% | | 1.00 | 3.61 | 111.32 |
| wild/ruff/noqa | 84 | 435.88 ± 2.5% | not timed | not timed | 434.15 ± 0.2% | 16.50 ± 3.6% | not timed | not timed | 435.58 ± 3.0% | | 1.00 | 1.00 | 26.42 |
| wild/ruff/unnecessary-coding-comment | 16 | 913.83 ± 1.0% | not timed | not timed | 600.00 ± 0.5% | 116.45 ± 19.9% | not timed | not timed | 911.70 ± 0.4% | | 1.00 | 1.52 | 7.85 |
| wild/ruff/string-quote-prefix | 2972 | 1337.73 ± 0.7% | not timed | not timed | 323.82 ± 0.4% | 307.86 ± 17.8% | not timed | not timed | 1342.47 ± 1.0% | | 1.00 | 4.13 | 4.35 |
| wild/ruff/space-around-operator | 1224378 | 187.29 ± 1.4% | not timed | not timed | 184.24 ± 0.5% | 14.85 ± 3.5% | not timed | not timed | 188.05 ± 1.2% | | 1.00 | 1.02 | 12.61 |
| wild/ruff/shebang | 282 | 907.57 ± 0.6% | not timed | not timed | 327.23 ± 0.6% | 95.01 ± 3.8% | not timed | not timed | 892.25 ± 10.6% | | 1.02 | 2.77 | 9.55 |
| wild/rustsec-cargo-audit/original-unix | 471 | 17681.48 ± 5.2% | not timed | not timed | 19680.84 ± 1.0% | 6349.63 ± 39.1% | not timed | not timed | 17017.87 ± 0.8% | | 1.04 | 0.90 | 2.78 |
| wild/rustsec-cargo-audit/original-windows | 462 | 16415.40 ± 1.9% | not timed | not timed | 18584.19 ± 1.6% | 5935.52 ± 1.4% | not timed | not timed | 16525.79 ± 1.1% | | 0.99 | 0.88 | 2.77 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 17130.83 ± 1.5% | not timed | not timed | 19323.73 ± 0.6% | 6021.20 ± 2.0% | not timed | not timed | 17107.33 ± 2.0% | | 1.00 | 0.89 | 2.85 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 14616.96 ± 1.2% | not timed | not timed | 18978.56 ± 2.1% | 6237.68 ± 40.2% | not timed | not timed | 14395.96 ± 1.4% | | 1.02 | 0.77 | 2.34 |
| wild/url/search | 234965 | 379.76 ± 2.4% | not timed | not timed | 49.00 ± 1.0% | 1.91 ± 0.9% | not timed | not timed | 378.98 ± 1.6% | | 1.00 | 7.75 | 198.63 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 42.1% | not timed | not timed | 0.01 ± 0.8% | 0.01 ± 26.9% | not timed | not timed | 0.02 ± 3.9% | | 0.99 | 2.49 | 4.13 |
| dictionary/compile/english-15 | 1 | 0.28 ± 4.4% | not timed | not timed | 0.07 ± 21.9% | 0.09 ± 32.0% | not timed | not timed | 0.28 ± 4.0% | | 1.00 | 3.84 | 3.05 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.18 ± 7.7% | not timed | not timed | 0.02 ± 1.8% | 30.77 ± 25.5% | not timed | not timed | 0.18 ± 24.1% | | 1.01 | 9.61 | 0.0058 |
| reported/i1095-word-repetition/ascii-compile | 1 | 34.34 ± 16.4% | not timed | not timed | 13.76 ± 2.9% | 46.56 ± 17.2% | not timed | not timed | 34.78 ± 9.0% | | 0.99 | 2.49 | 0.74 |
| reported/i787-keywords/compile | 1 | 28.65 ± 3.4% | not timed | not timed | 1.96 ± 0.4% | 15.09 ± 31.6% | not timed | not timed | 28.81 ± 3.6% | | 0.99 | 14.60 | 1.90 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 268.15 ± 19.8% | not timed | not timed | 118.78 ± 2.2% | 483.09 ± 11.8% | not timed | not timed | 282.32 ± 3.8% | | 0.95 | 2.26 | 0.56 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 38.96 ± 2.4% | not timed | not timed | 4.24 ± 0.7% | 36.38 ± 3.8% | not timed | not timed | 39.56 ± 2.8% | | 0.98 | 9.20 | 1.07 |
| unicode/compile/one-letter | 53 | 5.33 ± 14.4% | not timed | not timed | 4.52 ± 2.6% | 54.25 ± 10.3% | not timed | not timed | 5.40 ± 1.8% | | 0.99 | 1.18 | 0.0982 |
| unicode/compile/fifty-letters | 1 | 0.83 ± 5.8% | not timed | not timed | 0.10 ± 0.4% | 55.30 ± 16.0% | not timed | not timed | 0.82 ± 3.1% | | 1.01 | 8.01 | 0.0150 |
| unicode/compile/fifty-letters-ascii | 1 | 153.66 ± 16.1% | not timed | not timed | 54.25 ± 0.5% | 162.77 ± 30.8% | not timed | not timed | 156.79 ± 3.5% | | 0.98 | 2.83 | 0.94 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 320.39 ± 5.5% | not timed | not timed | 36.84 ± 5.9% | 566.85 ± 23.8% | not timed | not timed | 323.29 ± 27.1% | | 0.99 | 8.70 | 0.57 |
| unicode/compile/match-every-line-ascii | 4 | 475.92 ± 1.9% | not timed | not timed | 130.44 ± 0.8% | 569.96 ± 11.9% | not timed | not timed | 517.15 ± 3.7% | | 0.92 | 3.65 | 0.84 |
| unicode/compile/negated-class-matches-codepoint | 1 | 254.86 ± 5.7% | not timed | not timed | 40.94 ± 1.1% | 1073.65 ± 25.6% | not timed | not timed | 277.50 ± 10.7% | | 0.92 | 6.23 | 0.24 |
| wild/bibleref/compile | 3 | 4.49 ± 15.4% | not timed | not timed | 1.94 ± 0.6% | 29.08 ± 8.8% | not timed | not timed | 4.62 ± 14.5% | | 0.97 | 2.32 | 0.15 |
| wild/url/compile | 1 | 0.49 ± 11.8% | not timed | not timed | 0.16 ± 0.8% | 0.35 ± 24.7% | not timed | not timed | 0.50 ± 15.4% | | 0.99 | 3.02 | 1.40 |

