# bench-regex

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 9V74 80-Core Processor |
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
| literal: a word | 217 | 50096.92 ± 0.4% | 11934.34 ± 19.0% | 34.10 ± 1.5% | 38950.89 ± 5.9% | 11692.75 ± 9.5% | 12.69 ± 1.5% | 104.40 ± 0.1% | 50118.16 ± 1.0% | 4.20 | 1.00 | 1.29 | 4.28 |
| literal: a word that is not there | 0 | 64887.49 ± 0.2% | 11121.48 ± 0.4% | 34.16 ± 0.5% | 46139.56 ± 0.2% | 44128.08 ± 3.4% | 12.61 ± 0.1% | 97.15 ± 0.8% | 64920.95 ± 0.1% | 5.83 | 1.00 | 1.41 | 1.47 |
| literal: one of four words | 661 | 15659.88 ± 0.2% | 1664.87 ± 0.7% | 18.28 ± 0.2% | 11160.50 ± 0.3% | 24.56 ± 0.6% | 4.48 ± 0.4% | 8.02 ± 2.0% | 15649.77 ± 0.3% | 9.41 | 1.00 | 1.40 | 637.55 |
| literal: a word in any case | 217 | 43710.87 ± 18.3% | 1789.72 ± 0.9% | 24.47 ± 0.6% | 11376.94 ± 17.8% | 46.60 ± 6.6% | refused | differs | 43930.03 ± 0.4% | 24.42 | 1.00 | 3.84 | 937.93 |
| literal: an href attribute | 33 | 41743.66 ± 0.7% | 616.24 ± 0.2% | 32.71 ± 0.8% | 35064.38 ± 0.7% | 2969.62 ± 6.5% | 9.54 ± 1.2% | 91.37 ± 11.2% | 41530.45 ± 1.1% | 67.74 | 1.01 | 1.19 | 14.06 |
| literal: a word, second text | 123 | 52341.79 ± 0.5% | 6314.78 ± 0.8% | 33.61 ± 0.7% | 39184.43 ± 4.5% | 10573.89 ± 9.9% | 14.43 ± 0.1% | 87.98 ± 4.4% | 52197.17 ± 0.2% | 8.29 | 1.00 | 1.34 | 4.95 |
| class: two capitalized words | 1331 | 1110.87 ± 0.4% | 611.69 ± 0.1% | 31.59 ± 0.8% | 575.41 ± 0.5% | 42.64 ± 1.2% | 10.89 ± 1.9% | 80.19 ± 0.3% | 1108.46 ± 1.2% | 1.82 | 1.00 | 1.93 | 26.05 |
| class: a word that ends in ing | 3399 | 583.15 ± 0.7% | 584.03 ± 0.3% | 22.48 ± 0.5% | 539.30 ± 0.2% | 30.09 ± 11.3% | 6.18 ± 0.1% | 20.08 ± 1.0% | 583.87 ± 0.8% | 1.00 | 1.00 | 1.08 | 19.38 |
| class: a word in capitals | 2332 | 1548.06 ± 0.9% | 617.21 ± 0.3% | 33.02 ± 1.1% | 566.03 ± 0.2% | 47.43 ± 1.9% | 12.36 ± 0.4% | 101.16 ± 0.4% | 1549.17 ± 6.7% | 2.51 | 1.00 | 2.73 | 32.64 |
| class: a number | 8288 | 3078.05 ± 0.3% | 848.80 ± 0.3% | 33.82 ± 0.8% | 1789.45 ± 0.5% | 44.44 ± 13.3% | 0.38 ± 1.0% | 72.06 ± 1.2% | 3070.14 ± 1.6% | 3.63 | 1.00 | 1.72 | 69.26 |
| class: two capitalized words, second text | 5359 | 521.73 ± 0.3% | 523.36 ± 0.3% | 28.84 ± 0.7% | 478.32 ± 1.8% | 37.56 ± 16.0% | 12.67 ± 0.2% | 74.03 ± 0.3% | 522.18 ± 0.2% | 1.00 | 1.00 | 1.09 | 13.89 |
| other: a word between two words | 6104 | 864.73 ± 0.4% | 603.81 ± 0.2% | 28.42 ± 1.0% | 816.25 ± 0.8% | 116.14 ± 11.1% | 8.46 ± 0.3% | 81.89 ± 2.5% | 861.97 ± 4.1% | 1.43 | 1.00 | 1.06 | 7.45 |
| other: a number before a unit, second text | 1481 | 10632.60 ± 0.9% | 1178.57 ± 1.5% | 32.09 ± 0.7% | 8269.57 ± 1.2% | 44.35 ± 0.6% | 13.25 ± 0.8% | 78.08 ± 0.8% | 10623.65 ± 0.7% | 9.02 | 1.00 | 1.29 | 239.75 |
| other: a heading's start tag | 110 | 24839.66 ± 0.8% | 747.64 ± 0.1% | 33.87 ± 1.3% | 2625.97 ± 1.2% | 1980.18 ± 14.7% | 11.70 ± 0.1% | 107.06 ± 0.2% | 24882.82 ± 0.2% | 33.22 | 1.00 | 9.46 | 12.54 |
| other: a whole word | 217 | 31417.05 ± 0.1% | 608.38 ± 0.5% | 31.87 ± 0.8% | 28074.04 ± 1.5% | 51.42 ± 19.3% | 11.07 ± 0.3% | 62.93 ± 1.5% | 31390.66 ± 9.8% | 51.64 | 1.00 | 1.12 | 611.00 |
| other: a line's first word, second text | 3716 | 3062.64 ± 2.1% | 597.96 ± 0.3% | 35.61 ± 0.6% | 2307.35 ± 1.2% | 66.89 ± 3.1% | refused | refused | 3048.27 ± 0.7% | 5.12 | 1.00 | 1.33 | 45.79 |
| other: fourteen octets before an x | 87 | 34964.69 ± 0.9% | 256.26 ± 0.4% | 9.35 ± 0.4% | 3585.34 ± 4.7% | 11.05 ± 1.6% | differs | 21.84 ± 0.6% | 35033.91 ± 0.5% | 136.44 | 1.00 | 9.75 | 3163.46 |
| other: a Greek word | 21815 | 565.65 ± 0.3% | 436.50 ± 0.1% | 44.29 ± 1.0% | 295.42 ± 0.8% | 56.24 ± 9.7% | differs | refused | 569.03 ± 0.8% | 1.30 | 0.99 | 1.91 | 10.06 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 32.17 ± 0.3% | 32.29 ± 1.8% | 1.12 ± 0.7% | 19.91 ± 0.3% | 2.71 ± 1.9% | differs | 4.06 ± 3.3% | 32.25 ± 0.6% | 1.00 | 1.00 | 1.62 | 11.88 |
| a UUID | 32895 | 27.73 ± 0.2% | 27.72 ± 0.2% | 0.89 ± 15.0% | 15.12 ± 0.3% | 3.08 ± 1.6% | 0.52 ± 0.3% | 3.73 ± 1.1% | 27.77 ± 0.1% | 1.00 | 1.00 | 1.83 | 9.01 |
| an IPv4 address | 33176 | 40.44 ± 8.0% | 40.77 ± 0.6% | 2.41 ± 1.0% | 28.40 ± 9.8% | 6.95 ± 2.2% | differs | 4.30 ± 0.4% | 40.77 ± 0.8% | 0.99 | 0.99 | 1.42 | 5.82 |
| a date and time | 32954 | 38.10 ± 2.1% | 38.09 ± 0.3% | 1.78 ± 2.4% | 21.69 ± 0.7% | 8.17 ± 15.1% | 0.91 ± 2.7% | 7.70 ± 0.5% | 38.12 ± 0.1% | 1.00 | 1.00 | 1.76 | 4.66 |
| a field path | 32606 | 35.04 ± 0.2% | 34.90 ± 0.1% | 1.21 ± 0.9% | 22.53 ± 0.5% | 3.50 ± 3.4% | differs | 2.98 ± 15.1% | 33.93 ± 12.7% | 1.00 | 1.03 | 1.56 | 10.00 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.06 ± 0.6% | 11.05 ± 1.3% | 11.09 ± 0.3% | 13.37 ± 1.3% | 5.75 ± 5.3% | 0.75 ± 0.1% | none | 9.93 ± 0.9% | 1.00 | 1.11 | 0.83 | 1.92 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 243.14 ± 9.1% | 243.96 ± 0.2% | 285.16 ± 0.8% | 100.18 ± 5.6% | 243.54 ± 13.0% | 692.36 ± 5.9% | 4968.41 ± 15.5% | 243.95 ± 0.2% | 1.00 | 1.00 | 2.43 | 1.00 |
| a UUID | 62 | 164.05 ± 0.4% | 164.19 ± 3.6% | 182.57 ± 0.8% | 58.52 ± 3.1% | 118.56 ± 2.2% | 244.99 ± 1.4% | 5582.50 ± 0.6% | 164.00 ± 1.7% | 1.00 | 1.00 | 2.80 | 1.38 |
| an IPv4 address | 29 | 467.89 ± 1.1% | 467.81 ± 0.4% | 649.53 ± 0.4% | 87.49 ± 0.7% | 149.30 ± 1.5% | 411.99 ± 0.9% | 8992.36 ± 1.6% | 468.24 ± 0.2% | 1.00 | 1.00 | 5.35 | 3.13 |
| a date and time | 56 | 344.37 ± 0.8% | 345.32 ± 1.0% | 434.18 ± 0.7% | 85.47 ± 5.3% | 160.52 ± 36.9% | 465.43 ± 1.8% | 5771.65 ± 0.2% | 345.14 ± 1.1% | 1.00 | 1.00 | 4.03 | 2.15 |
| a field path | 39 | 239.08 ± 0.3% | 239.07 ± 0.2% | 279.13 ± 0.3% | 94.82 ± 1.8% | 228.50 ± 2.0% | 761.97 ± 1.4% | 6096.62 ± 1.6% | 238.96 ± 0.4% | 1.00 | 1.00 | 2.52 | 1.05 |
| literal: a word | 7 | 715.09 ± 0.2% | 764.59 ± 2.3% | 1363.39 ± 0.3% | 636.22 ± 1.5% | 791.82 ± 2.1% | 1594.84 ± 1.2% | 34024.01 ± 13.4% | 715.39 ± 0.4% | 0.94 | 1.00 | 1.12 | 0.90 |
| literal: a word that is not there | 8 | 687.35 ± 0.5% | 739.28 ± 0.2% | 1277.26 ± 0.6% | 581.36 ± 0.8% | 751.77 ± 26.2% | 1492.69 ± 0.5% | 34073.72 ± 1.1% | 688.14 ± 0.3% | 0.93 | 1.00 | 1.18 | 0.91 |
| literal: one of four words | 26 | 268.85 ± 5.3% | 440.66 ± 0.4% | 592.11 ± 2.7% | 53.22 ± 0.9% | 286.93 ± 19.9% | 572.86 ± 1.0% | 20781.76 ± 5.1% | 270.37 ± 5.6% | 0.61 | 0.99 | 5.05 | 0.94 |
| literal: a word in any case | 11 | 489.14 ± 1.1% | 518.96 ± 0.4% | 757.50 ± 7.0% | 18.88 ± 0.8% | 821.78 ± 12.8% | refused | 26806.66 ± 0.4% | 490.07 ± 0.5% | 0.94 | 1.00 | 25.90 | 0.60 |
| literal: an href attribute | 12 | 382.38 ± 0.5% | 394.08 ± 0.6% | 520.32 ± 0.4% | 50.36 ± 0.6% | 567.88 ± 2.2% | 1251.76 ± 2.0% | 24198.98 ± 0.8% | 382.44 ± 0.0% | 0.97 | 1.00 | 7.59 | 0.67 |
| literal: a word, second text | 10 | 639.59 ± 0.2% | 696.47 ± 1.1% | 1159.14 ± 0.3% | 538.56 ± 2.9% | 655.17 ± 3.1% | 1308.02 ± 0.7% | 32347.14 ± 0.3% | 639.92 ± 0.2% | 0.92 | 1.00 | 1.19 | 0.98 |
| class: two capitalized words | 23 | 507.53 ± 1.0% | 547.55 ± 1.4% | 803.13 ± 2.8% | 120.84 ± 0.6% | 596.57 ± 1.5% | 1232.05 ± 0.6% | 8154.41 ± 0.9% | 507.77 ± 0.8% | 0.93 | 1.00 | 4.20 | 0.85 |
| class: a word that ends in ing | 9 | 621.56 ± 0.5% | 702.82 ± 0.2% | 1218.49 ± 0.8% | 150.72 ± 9.8% | 852.80 ± 8.7% | 1866.29 ± 0.9% | 18951.97 ± 0.4% | 621.43 ± 0.9% | 0.88 | 1.00 | 4.12 | 0.73 |
| class: a word in capitals | 16 | 567.75 ± 0.5% | 615.37 ± 0.8% | 990.95 ± 10.3% | 155.51 ± 3.7% | 895.36 ± 2.5% | 1748.02 ± 1.8% | 10692.51 ± 0.2% | 566.27 ± 1.3% | 0.92 | 1.00 | 3.65 | 0.63 |
| class: a number | 6 | 695.21 ± 2.1% | 766.85 ± 0.1% | 1419.41 ± 1.8% | 47.20 ± 1.1% | 1635.67 ± 14.7% | 2968.85 ± 1.3% | 26016.75 ± 2.4% | 696.16 ± 0.9% | 0.91 | 1.00 | 14.73 | 0.43 |
| class: two capitalized words, second text | 23 | 505.11 ± 1.3% | 547.62 ± 0.7% | 803.33 ± 1.3% | 120.74 ± 0.6% | 599.70 ± 1.6% | 1175.83 ± 1.0% | 8176.71 ± 0.5% | 506.85 ± 1.5% | 0.92 | 1.00 | 4.18 | 0.84 |
| other: a word between two words | 13 | 602.79 ± 0.7% | 623.51 ± 1.5% | 987.56 ± 0.8% | 158.98 ± 1.8% | 577.80 ± 1.3% | 1308.60 ± 0.9% | 17342.84 ± 0.3% | 603.11 ± 1.2% | 0.97 | 1.00 | 3.79 | 1.04 |
| other: a number before a unit, second text | 15 | 432.98 ± 2.5% | 483.19 ± 0.1% | 692.52 ± 0.5% | 43.97 ± 0.6% | 732.45 ± 4.0% | 1389.17 ± 1.3% | 17814.90 ± 0.8% | 432.73 ± 0.3% | 0.90 | 1.00 | 9.85 | 0.59 |
| other: a heading's start tag | 13 | 389.88 ± 2.3% | 399.57 ± 0.7% | 528.70 ± 0.3% | 48.69 ± 0.5% | 710.14 ± 2.2% | 1415.34 ± 3.1% | 20717.54 ± 20.1% | 391.39 ± 0.9% | 0.98 | 1.00 | 8.01 | 0.55 |
| other: a whole word | 11 | 623.02 ± 0.4% | 657.71 ± 0.3% | 1056.09 ± 0.8% | 140.96 ± 0.5% | 677.63 ± 36.9% | 1356.40 ± 1.0% | 32168.47 ± 0.6% | 622.08 ± 0.4% | 0.95 | 1.00 | 4.42 | 0.92 |
| other: a line's first word, second text | 17 | 572.16 ± 1.2% | 617.53 ± 1.7% | 991.80 ± 0.6% | 146.52 ± 1.0% | 805.76 ± 1.3% | refused | refused | 573.98 ± 0.5% | 0.93 | 1.00 | 3.91 | 0.71 |
| other: fourteen octets before an x | 16 | 107.94 ± 0.9% | 153.85 ± 0.4% | 177.54 ± 0.2% | 18.27 ± 1.3% | 524.60 ± 2.6% | 569.06 ± 1.2% | 15794.41 ± 2.2% | 108.04 ± 1.4% | 0.70 | 1.00 | 5.91 | 0.21 |
| other: a Greek word | 8 | 466.70 ± 0.3% | 647.45 ± 0.7% | 1100.94 ± 1.0% | 63.14 ± 2.5% | 1633.20 ± 1.3% | 2836.71 ± 11.6% | refused | 466.92 ± 0.2% | 0.72 | 1.00 | 7.39 | 0.29 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 53002.88 ± 0.2% | not timed | not timed | 33689.87 ± 1.2% | 2788.13 ± 13.7% | not timed | not timed | 53140.80 ± 0.5% | | 1.00 | 1.57 | 19.01 |
| 01-literal/sherlock-casei-en | 522 | 45107.76 ± 0.3% | not timed | not timed | 9033.43 ± 0.7% | 33.89 ± 1.2% | not timed | not timed | 45283.98 ± 1.8% | | 1.00 | 4.99 | 1331.09 |
| 01-literal/sherlock-ru | 724 | 54948.30 ± 2.4% | not timed | not timed | 34456.63 ± 16.5% | 1284.45 ± 5.1% | not timed | not timed | 55153.80 ± 5.0% | | 1.00 | 1.59 | 42.78 |
| 01-literal/sherlock-casei-ru | 746 | 12141.12 ± 0.4% | not timed | not timed | 7775.23 ± 1.4% | 37.72 ± 1.5% | not timed | not timed | 12139.02 ± 0.9% | | 1.00 | 1.56 | 321.84 |
| 01-literal/sherlock-zh | 30 | 59303.34 ± 0.4% | not timed | not timed | 43047.15 ± 10.2% | 1640.46 ± 11.4% | not timed | not timed | 59403.72 ± 0.6% | | 1.00 | 1.38 | 36.15 |
| 02-literal-alternate/sherlock-en | 714 | 14212.18 ± 0.5% | not timed | not timed | 10919.40 ± 4.5% | 19.10 ± 0.6% | not timed | not timed | 14195.42 ± 11.4% | | 1.00 | 1.30 | 743.98 |
| 02-literal-alternate/sherlock-casei-en | 725 | 5125.95 ± 7.3% | not timed | not timed | 2296.04 ± 11.7% | 12.32 ± 0.3% | not timed | not timed | 5128.47 ± 4.2% | | 1.00 | 2.23 | 415.96 |
| 02-literal-alternate/sherlock-ru | 899 | 10618.02 ± 12.8% | not timed | not timed | 9804.19 ± 13.4% | 25.47 ± 0.5% | not timed | not timed | 10638.81 ± 0.4% | | 1.00 | 1.08 | 416.84 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2507.93 ± 2.4% | not timed | not timed | 1191.04 ± 0.3% | 10.57 ± 1.3% | not timed | not timed | 2515.66 ± 2.9% | | 1.00 | 2.11 | 237.21 |
| 02-literal-alternate/sherlock-zh | 207 | 19972.57 ± 0.7% | not timed | not timed | 12588.74 ± 1.2% | 35.40 ± 0.6% | not timed | not timed | 19960.19 ± 0.3% | | 1.00 | 1.59 | 564.27 |
| 03-date/ascii | 111817 | 144.31 ± 1.4% | not timed | not timed | 101.26 ± 0.2% | 0.23 ± 5.3% | not timed | not timed | 143.42 ± 2.7% | | 1.01 | 1.43 | 632.65 |
| 04-ruff-noqa/real | 84 | 505.85 ± 0.4% | not timed | not timed | 503.47 ± 0.9% | 13.63 ± 0.5% | not timed | not timed | 505.67 ± 0.2% | | 1.00 | 1.00 | 37.10 |
| 04-ruff-noqa/tweaked | 44 | 917.29 ± 0.4% | not timed | not timed | 500.66 ± 0.3% | 368.02 ± 2.1% | not timed | not timed | 917.04 ± 0.7% | | 1.00 | 1.83 | 2.49 |
| 05-lexer-veryl/single | 124800 | 4.75 ± 4.0% | not timed | not timed | 5.26 ± 0.5% | 0.25 ± 8.1% | not timed | not timed | 4.77 ± 1.7% | | 1.00 | 0.90 | 18.69 |
| 06-cloud-flare-redos/original | 107 | 457.85 ± 0.2% | not timed | not timed | 228.80 ± 0.5% | 25.74 ± 23.9% | not timed | not timed | 458.23 ± 0.3% | | 1.00 | 2.00 | 17.79 |
| 06-cloud-flare-redos/simplified-short | 102 | 451.17 ± 0.4% | not timed | not timed | 236.41 ± 17.1% | 27.61 ± 3.1% | not timed | not timed | 460.08 ± 11.9% | | 0.98 | 1.91 | 16.34 |
| 06-cloud-flare-redos/simplified-long | 10000 | 583.77 ± 0.6% | not timed | not timed | 259.17 ± 10.8% | 29.75 ± 1.6% | not timed | not timed | 584.50 ± 0.2% | | 1.00 | 2.25 | 19.62 |
| 07-unicode-character-data/parse-line | 558784 | 251.14 ± 2.3% | not timed | not timed | 199.94 ± 3.9% | 46.32 ± 31.8% | not timed | not timed | 251.26 ± 21.5% | | 1.00 | 1.26 | 5.42 |
| 08-words/all-english | 56691 | 129.37 ± 0.6% | not timed | not timed | 84.52 ± 15.0% | 12.98 ± 4.3% | not timed | not timed | 119.08 ± 0.8% | | 1.09 | 1.53 | 9.97 |
| 08-words/long-english | 839 | 620.63 ± 0.3% | not timed | not timed | 584.88 ± 0.1% | 35.01 ± 11.4% | not timed | not timed | 619.96 ± 0.3% | | 1.00 | 1.06 | 17.73 |
| 09-aws-keys/full | 0 | 1085.79 ± 0.2% | not timed | not timed | 544.10 ± 0.5% | 67.42 ± 0.2% | not timed | not timed | 1085.07 ± 0.1% | | 1.00 | 2.00 | 16.11 |
| 09-aws-keys/quick | 0 | 1202.55 ± 0.4% | not timed | not timed | 960.10 ± 1.0% | 415.22 ± 1.2% | not timed | not timed | 1200.41 ± 0.6% | | 1.00 | 1.25 | 2.90 |
| 10-bounded-repeat/letters-en | 1833 | 680.42 ± 2.1% | not timed | not timed | 551.59 ± 0.6% | 21.33 ± 1.2% | not timed | not timed | 680.41 ± 1.0% | | 1.00 | 1.23 | 31.91 |
| 10-bounded-repeat/letters-ru | 3475 | 522.84 ± 6.0% | not timed | not timed | 480.93 ± 0.9% | 23.27 ± 5.8% | not timed | not timed | 524.21 ± 8.1% | | 1.00 | 1.09 | 22.46 |
| 10-bounded-repeat/context | 53 | 103.30 ± 5.0% | not timed | not timed | 70.57 ± 2.3% | 22.32 ± 2.4% | not timed | not timed | 109.00 ± 3.6% | | 0.95 | 1.46 | 4.63 |
| 10-bounded-repeat/capitals | 11 | 641.20 ± 7.9% | not timed | not timed | 604.00 ± 0.4% | 40.29 ± 2.3% | not timed | not timed | 643.75 ± 8.2% | | 1.00 | 1.06 | 15.91 |
| 11-unstructured-to-json/extract | 600 | 70.00 ± 4.7% | not timed | not timed | 80.64 ± 5.7% | 51.87 ± 5.6% | not timed | not timed | 70.22 ± 0.8% | | 1.00 | 0.87 | 1.35 |
| 12-dictionary/single | 1 | 508.81 ± 1.4% | not timed | not timed | 479.90 ± 0.1% | 0.38 ± 3.6% | not timed | not timed | 512.89 ± 1.4% | | 0.99 | 1.06 | 1321.92 |
| 14-quadratic/1x | 100 | 28.16 ± 1.0% | not timed | not timed | 12.17 ± 0.1% | 1.01 ± 2.5% | not timed | not timed | 28.17 ± 2.6% | | 1.00 | 2.31 | 27.75 |
| 14-quadratic/2x | 200 | 25.36 ± 27.5% | not timed | not timed | 6.12 ± 0.2% | 0.56 ± 0.5% | not timed | not timed | 25.32 ± 0.2% | | 1.00 | 4.14 | 45.46 |
| 14-quadratic/10x | 1000 | 15.00 ± 0.5% | not timed | not timed | 1.22 ± 0.1% | 0.12 ± 29.4% | not timed | not timed | 15.00 ± 0.5% | | 1.00 | 12.34 | 124.97 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.24 ± 14.0% | not timed | not timed | 0.48 ± 2.1% | 0.64 ± 5.1% | not timed | not timed | 1.24 ± 1.2% | | 1.00 | 2.61 | 1.93 |
| 04-ruff-noqa/compile-real | 1 | 120.95 ± 14.1% | not timed | not timed | 17.15 ± 0.4% | 168.67 ± 4.9% | not timed | not timed | 121.97 ± 1.2% | | 0.99 | 7.05 | 0.72 |
| 05-lexer-veryl/compile-single | 1 | 15.92 ± 1.4% | not timed | not timed | 2.97 ± 1.0% | 7.81 ± 2.1% | not timed | not timed | 15.96 ± 1.4% | | 1.00 | 5.35 | 2.04 |
| 07-unicode-character-data/compile | 1 | 128.92 ± 1.3% | not timed | not timed | 30.52 ± 0.6% | 44.80 ± 2.6% | not timed | not timed | 129.84 ± 0.9% | | 0.99 | 4.22 | 2.88 |
| 09-aws-keys/compile-full | 1 | 54.94 ± 1.2% | not timed | not timed | 10.00 ± 1.0% | 28.05 ± 2.8% | not timed | not timed | 55.04 ± 10.6% | | 1.00 | 5.49 | 1.96 |
| 09-aws-keys/compile-quick | 1 | 190.65 ± 15.0% | not timed | not timed | 57.01 ± 19.2% | 154.14 ± 25.1% | not timed | not timed | 194.17 ± 0.7% | | 0.98 | 3.34 | 1.24 |
| 10-bounded-repeat/compile-context | 1 | 57.43 ± 1.0% | not timed | not timed | 14.21 ± 0.4% | 20.77 ± 4.0% | not timed | not timed | 58.05 ± 10.7% | | 0.99 | 4.04 | 2.76 |
| 10-bounded-repeat/compile-capitals | 1 | 84.97 ± 1.7% | not timed | not timed | 10.52 ± 23.4% | 29.76 ± 0.6% | not timed | not timed | 85.13 ± 0.3% | | 1.00 | 8.08 | 2.85 |
| 11-unstructured-to-json/compile | 1 | 192.49 ± 7.4% | not timed | not timed | 47.03 ± 0.6% | 81.39 ± 4.2% | not timed | not timed | 197.22 ± 0.8% | | 0.98 | 4.09 | 2.37 |
| 12-dictionary/compile-single | 1 | 0.34 ± 1.6% | not timed | not timed | 0.08 ± 63.7% | 0.11 ± 22.4% | not timed | not timed | 0.34 ± 0.7% | | 0.99 | 4.05 | 2.98 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.81 ± 28.6% | not timed | not timed | 6.80 ± 0.3% | 0.63 ± 18.2% | not timed | not timed | 7.61 ± 0.5% | | 1.03 | 1.15 | 12.36 |
| dictionary/search/english-10 | 690 | 372.65 ± 7.8% | not timed | not timed | 152.44 ± 4.6% | 0.01 ± 1.2% | not timed | not timed | 371.09 ± 5.8% | | 1.00 | 2.44 | 53781.13 |
| dictionary/search/english-15 | 15 | 508.32 ± 3.2% | not timed | not timed | 483.09 ± 0.3% | 0.36 ± 3.3% | not timed | not timed | 512.96 ± 1.4% | | 0.99 | 1.05 | 1414.54 |
| folly/awyer-inn-busted | 1 | 24060.91 ± 0.4% | not timed | not timed | 132.09 ± 12.1% | 47.97 ± 0.4% | not timed | not timed | 24028.34 ± 2.9% | | 1.00 | 182.15 | 501.54 |
| folly/literal-never-match-rare | 0 | 67512.72 ± 0.8% | not timed | not timed | 46383.84 ± 50.0% | 69276.11 ± 0.3% | not timed | not timed | 67771.63 ± 2.4% | | 1.00 | 1.46 | 0.97 |
| folly/literal-never-match-frequent | 0 | 52701.38 ± 3.0% | not timed | not timed | 46123.84 ± 3.3% | 2588.31 ± 8.0% | not timed | not timed | 52880.15 ± 1.3% | | 1.00 | 1.14 | 20.36 |
| folly/literal-never-match-tricksy | 1 | 27212.26 ± 0.7% | not timed | not timed | 6152.14 ± 0.5% | 1724.96 ± 0.3% | not timed | not timed | 27202.55 ± 0.9% | | 1.00 | 4.42 | 15.78 |
| grep/every-line | 239963 | 1434.87 ± 0.8% | not timed | not timed | 966.85 ± 0.9% | 371.04 ± 13.9% | not timed | not timed | 1440.90 ± 0.6% | | 1.00 | 1.48 | 3.87 |
| grep/long-words-ascii | 5073 | 558.46 ± 0.9% | not timed | not timed | 495.94 ± 0.4% | 52.27 ± 7.6% | not timed | not timed | 558.02 ± 1.0% | | 1.00 | 1.13 | 10.69 |
| imported/leipzig/twain | 811 | 57585.12 ± 1.7% | not timed | not timed | 43378.07 ± 0.9% | 12928.36 ± 11.0% | not timed | not timed | 57391.93 ± 1.4% | | 1.00 | 1.33 | 4.45 |
| imported/leipzig/twain-insensitive | 965 | 16408.89 ± 3.1% | not timed | not timed | 13468.71 ± 0.3% | 42.43 ± 5.5% | not timed | not timed | 16327.79 ± 3.4% | | 1.00 | 1.22 | 386.74 |
| imported/leipzig/shing | 1540 | 29892.84 ± 2.0% | not timed | not timed | 22208.78 ± 30.0% | 37.98 ± 5.4% | not timed | not timed | 29662.76 ± 2.7% | | 1.01 | 1.35 | 787.12 |
| imported/leipzig/huck-saw | 262 | 24793.29 ± 2.1% | not timed | not timed | 18730.16 ± 0.8% | 35.91 ± 0.7% | not timed | not timed | 24841.15 ± 1.2% | | 1.00 | 1.32 | 690.49 |
| imported/leipzig/word-ending-nn | 262 | 608.94 ± 3.1% | not timed | not timed | 603.78 ± 10.7% | 27.29 ± 1.6% | not timed | not timed | 609.17 ± 0.1% | | 1.00 | 1.01 | 22.31 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11436.82 ± 0.4% | not timed | not timed | 3917.25 ± 1.6% | 12.20 ± 4.1% | not timed | not timed | 11446.51 ± 0.6% | | 1.00 | 2.92 | 937.23 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 21425.62 ± 1.3% | not timed | not timed | 17631.71 ± 0.9% | 19.08 ± 1.2% | not timed | not timed | 21477.75 ± 2.1% | | 1.00 | 1.22 | 1122.94 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5492.52 ± 15.4% | not timed | not timed | 775.64 ± 14.0% | 12.16 ± 1.7% | not timed | not timed | 5496.28 ± 0.4% | | 1.00 | 7.08 | 451.53 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 17869.24 ± 1.2% | not timed | not timed | 601.67 ± 0.5% | 12.30 ± 1.5% | not timed | not timed | 17965.29 ± 1.7% | | 0.99 | 29.70 | 1452.30 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 16785.98 ± 2.8% | not timed | not timed | 602.69 ± 0.1% | 10.66 ± 0.4% | not timed | not timed | 16863.65 ± 1.4% | | 1.00 | 27.85 | 1575.02 |
| imported/leipzig/tom-river | 2 | 12880.35 ± 6.8% | not timed | not timed | 13379.56 ± 0.7% | 34.58 ± 4.2% | not timed | not timed | 12894.95 ± 8.6% | | 1.00 | 0.96 | 372.53 |
| imported/leipzig/ing | 78424 | 599.10 ± 0.6% | not timed | not timed | 560.94 ± 0.1% | 30.75 ± 2.9% | not timed | not timed | 572.97 ± 0.5% | | 1.05 | 1.07 | 19.48 |
| imported/leipzig/ing-whitespace | 55248 | 1900.92 ± 1.7% | not timed | not timed | 2143.86 ± 0.8% | 22.33 ± 3.5% | not timed | not timed | 1900.77 ± 12.2% | | 1.00 | 0.89 | 85.12 |
| imported/leipzig/awyer-inn | 209 | 10880.55 ± 0.8% | not timed | not timed | 13740.31 ± 1.0% | 24.95 ± 0.2% | not timed | not timed | 10914.36 ± 0.3% | | 1.00 | 0.79 | 436.06 |
| imported/leipzig/quotes-bounded | 8886 | 2294.37 ± 0.3% | not timed | not timed | 3292.95 ± 0.2% | 37.41 ± 3.0% | not timed | not timed | 2293.83 ± 0.3% | | 1.00 | 0.70 | 61.33 |
| imported/leipzig/non-ascii-alternate | 2 | 40370.13 ± 0.9% | not timed | not timed | 19586.33 ± 0.4% | 44.42 ± 4.5% | not timed | not timed | 40600.45 ± 1.1% | | 0.99 | 2.06 | 908.85 |
| imported/leipzig/math-symbols | 69 | 2422.45 ± 14.5% | not timed | not timed | 602.66 ± 5.9% | 38.87 ± 1.7% | not timed | not timed | 2427.87 ± 1.3% | | 1.00 | 4.02 | 62.33 |
| imported/leipzig/bounded-strings-ending-z | 0 | 609.99 ± 1.1% | not timed | not timed | 604.91 ± 0.1% | 24.67 ± 1.9% | not timed | not timed | 610.21 ± 0.1% | | 1.00 | 1.01 | 24.72 |
| imported/lh3lh3-reb/uri | 17549 | 970.72 ± 14.1% | not timed | not timed | 1135.07 ± 0.8% | 30.92 ± 3.3% | not timed | not timed | 969.89 ± 0.9% | | 1.00 | 0.86 | 31.39 |
| imported/lh3lh3-reb/email | 15057 | 1505.39 ± 2.7% | not timed | not timed | 1138.33 ± 1.1% | 33.02 ± 3.1% | not timed | not timed | 1507.30 ± 0.4% | | 1.00 | 1.32 | 45.59 |
| imported/lh3lh3-reb/date | 668 | 1213.87 ± 0.3% | not timed | not timed | 1017.69 ± 0.4% | 55.13 ± 5.2% | not timed | not timed | 1208.35 ± 0.3% | | 1.00 | 1.19 | 22.02 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 760.26 ± 8.9% | not timed | not timed | 442.88 ± 0.4% | 16.03 ± 2.2% | not timed | not timed | 764.40 ± 0.7% | | 0.99 | 1.72 | 47.43 |
| imported/mariomka/email | 92 | 39936.32 ± 0.8% | not timed | not timed | 59821.96 ± 0.3% | 35.92 ± 0.5% | not timed | not timed | 39946.96 ± 0.5% | | 1.00 | 0.67 | 1111.91 |
| imported/mariomka/uri | 5301 | 6563.77 ± 24.8% | not timed | not timed | 7896.39 ± 0.4% | 35.87 ± 1.3% | not timed | not timed | 6549.41 ± 8.6% | | 1.00 | 0.83 | 182.98 |
| imported/mariomka/ip | 5 | 2500.43 ± 3.2% | not timed | not timed | 2320.75 ± 0.4% | 23.00 ± 1.2% | not timed | not timed | 2502.01 ± 3.1% | | 1.00 | 1.08 | 108.69 |
| imported/rsc/no-exponential | 0 | 884.27 ± 0.3% | not timed | not timed | 392.07 ± 0.8% | 25.99 ± 0.6% | not timed | not timed | 881.17 ± 2.0% | | 1.00 | 2.26 | 34.02 |
| imported/rsc/literal | 1 | 2684.39 ± 3.0% | not timed | not timed | 2201.34 ± 1.4% | 233.51 ± 12.6% | not timed | not timed | 2697.27 ± 2.8% | | 1.00 | 1.22 | 11.50 |
| imported/rsc/not-literal | 2 | 1060.42 ± 7.5% | not timed | not timed | 850.02 ± 0.4% | 50.22 ± 8.3% | not timed | not timed | 1071.96 ± 2.6% | | 0.99 | 1.25 | 21.11 |
| imported/rsc/match-class | 1 | 2029.34 ± 1.2% | not timed | not timed | 1827.52 ± 1.1% | 68.05 ± 6.1% | not timed | not timed | 2031.42 ± 0.9% | | 1.00 | 1.11 | 29.82 |
| imported/rsc/match-class-in-range | 1 | 2030.26 ± 18.0% | not timed | not timed | 3352.60 ± 0.5% | 69.74 ± 7.7% | not timed | not timed | 2028.04 ± 32.0% | | 1.00 | 0.61 | 29.11 |
| imported/rsc/match-class-unicode | 1 | 572.14 ± 1.7% | not timed | not timed | 522.10 ± 0.4% | 65.31 ± 42.7% | not timed | not timed | 564.05 ± 1.1% | | 1.01 | 1.10 | 8.76 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1534.58 ± 12.8% | not timed | not timed | 1139.70 ± 6.5% | 341.06 ± 2.9% | not timed | not timed | 1535.48 ± 0.2% | | 1.00 | 1.35 | 4.50 |
| imported/rsc/anchored-literal-long-non-match | 0 | 22894.20 ± 11.7% | not timed | not timed | 17015.25 ± 0.8% | 5083.42 ± 2.0% | not timed | not timed | 22996.52 ± 0.4% | | 1.00 | 1.35 | 4.50 |
| imported/rsc/anchored-literal-short-match | 4 | 795.79 ± 3.9% | not timed | not timed | 567.28 ± 0.7% | 107.87 ± 7.7% | not timed | not timed | 798.55 ± 2.6% | | 1.00 | 1.40 | 7.38 |
| imported/rsc/anchored-literal-long-match | 4 | 11944.05 ± 61.7% | not timed | not timed | 8522.93 ± 0.8% | 1624.82 ± 1.3% | not timed | not timed | 12119.90 ± 3.5% | | 0.99 | 1.40 | 7.35 |
| imported/rsc/one-pass-short | 17 | 528.87 ± 8.6% | not timed | not timed | 260.32 ± 3.5% | 38.30 ± 11.9% | not timed | not timed | 533.79 ± 23.7% | | 0.99 | 2.03 | 13.81 |
| imported/rsc/one-pass-short-not | 17 | 320.51 ± 2.4% | not timed | not timed | 270.82 ± 12.4% | 36.05 ± 27.9% | not timed | not timed | 313.69 ± 9.4% | | 1.02 | 1.18 | 8.89 |
| imported/rsc/one-pass-long-prefix | 26 | 451.92 ± 1.8% | not timed | not timed | 318.65 ± 0.4% | 124.56 ± 7.0% | not timed | not timed | 454.20 ± 5.3% | | 0.99 | 1.42 | 3.63 |
| imported/rsc/one-pass-long-prefix-not | 26 | 455.22 ± 2.4% | not timed | not timed | 324.09 ± 0.1% | 82.29 ± 27.5% | not timed | not timed | 455.65 ± 2.9% | | 1.00 | 1.40 | 5.53 |
| imported/rsc/long-needle1 | 31 | 68931.42 ± 0.2% | not timed | not timed | 45850.84 ± 1.0% | 4.14 ± 1.8% | not timed | not timed | 68874.60 ± 1.8% | | 1.00 | 1.50 | 16658.22 |
| imported/rsc/long-needle2 | 31 | 68790.49 ± 0.5% | not timed | not timed | 227.61 ± 29.2% | 4.13 ± 4.2% | not timed | not timed | 68712.04 ± 0.5% | | 1.00 | 302.23 | 16642.12 |
| imported/rsc/easy0-32 | 26 | 1876.02 ± 1.9% | not timed | not timed | 1919.05 ± 12.9% | 159.69 ± 12.9% | not timed | not timed | 1842.48 ± 18.5% | | 1.02 | 0.98 | 11.75 |
| imported/rsc/easy0-1k | 26 | 21731.80 ± 1.2% | not timed | not timed | 20647.02 ± 1.3% | 2584.29 ± 11.6% | not timed | not timed | 21184.78 ± 27.9% | | 1.03 | 1.05 | 8.41 |
| imported/rsc/easy0-32k | 26 | 65715.43 ± 14.7% | not timed | not timed | 43943.51 ± 1.0% | 26045.90 ± 25.6% | not timed | not timed | 65592.62 ± 1.8% | | 1.00 | 1.50 | 2.52 |
| imported/rsc/easy0-1mb | 26 | 72684.91 ± 13.5% | not timed | not timed | 45797.34 ± 22.0% | 67529.59 ± 1.2% | not timed | not timed | 72788.24 ± 0.2% | | 1.00 | 1.59 | 1.08 |
| imported/rsc/easy1-32 | 19 | 904.74 ± 7.2% | not timed | not timed | 768.64 ± 1.6% | 152.28 ± 10.4% | not timed | not timed | 921.12 ± 1.6% | | 0.98 | 1.18 | 5.94 |
| imported/rsc/easy1-1k | 19 | 18731.16 ± 8.3% | not timed | not timed | 15762.25 ± 0.2% | 2707.22 ± 16.7% | not timed | not timed | 18782.88 ± 3.0% | | 1.00 | 1.19 | 6.92 |
| imported/rsc/easy1-32k | 19 | 588238.53 ± 1.4% | not timed | not timed | 482697.53 ± 5.0% | 28808.44 ± 46.1% | not timed | not timed | 588887.47 ± 4.6% | | 1.00 | 1.22 | 20.42 |
| imported/rsc/easy1-1mb | 19 | 18735787.13 ± 3.8% | not timed | not timed | 15607550.70 ± 0.4% | 68104.44 ± 9.6% | not timed | not timed | 18785549.89 ± 0.5% | | 1.00 | 1.20 | 275.10 |
| imported/rsc/medium-32 | 27 | 852.98 ± 1.6% | not timed | not timed | 738.26 ± 0.5% | 81.32 ± 12.8% | not timed | not timed | 857.47 ± 0.5% | | 0.99 | 1.16 | 10.49 |
| imported/rsc/medium-1k | 27 | 15224.62 ± 1.3% | not timed | not timed | 13065.19 ± 1.0% | 81.33 ± 0.4% | not timed | not timed | 15286.94 ± 0.6% | | 1.00 | 1.17 | 187.19 |
| imported/rsc/medium-32k | 27 | 473653.70 ± 11.2% | not timed | not timed | 410582.18 ± 4.0% | 53.53 ± 6.0% | not timed | not timed | 476464.40 ± 1.6% | | 0.99 | 1.15 | 8848.62 |
| imported/rsc/medium-1mb | 27 | 15203776.65 ± 0.3% | not timed | not timed | 12923136.55 ± 5.2% | 54.16 ± 1.2% | not timed | not timed | 15243425.51 ± 0.6% | | 1.00 | 1.18 | 280715.56 |
| imported/rsc/hard-32 | 58 | 448.99 ± 0.1% | not timed | not timed | 390.41 ± 0.9% | 52.09 ± 7.3% | not timed | not timed | 450.98 ± 1.9% | | 1.00 | 1.15 | 8.62 |
| imported/rsc/hard-1k | 27 | 14736.52 ± 0.4% | not timed | not timed | 13061.42 ± 0.6% | 44.87 ± 1.3% | not timed | not timed | 14762.43 ± 8.2% | | 1.00 | 1.13 | 328.43 |
| imported/rsc/hard-32k | 27 | 461049.45 ± 0.4% | not timed | not timed | 407384.95 ± 0.2% | 32.90 ± 0.6% | not timed | not timed | 461620.74 ± 1.4% | | 1.00 | 1.13 | 14015.76 |
| imported/rsc/hard-1mb | 51 | 8979430.33 ± 1.1% | not timed | not timed | 7813766.14 ± 0.2% | 33.13 ± 0.6% | not timed | not timed | 8969616.47 ± 0.5% | | 1.00 | 1.15 | 271046.75 |
| imported/rsc/reallyhard0-32 | 58 | 286.67 ± 7.9% | not timed | not timed | 246.04 ± 1.2% | 53.13 ± 3.2% | not timed | not timed | 283.75 ± 0.4% | | 1.01 | 1.17 | 5.40 |
| imported/rsc/reallyhard0-1k | 27 | 591.61 ± 0.6% | not timed | not timed | 580.97 ± 0.2% | 42.85 ± 0.5% | not timed | not timed | 592.54 ± 0.2% | | 1.00 | 1.02 | 13.81 |
| imported/rsc/reallyhard0-32k | 27 | 607.93 ± 0.8% | not timed | not timed | 602.99 ± 0.5% | 32.96 ± 3.6% | not timed | not timed | 608.45 ± 0.3% | | 1.00 | 1.01 | 18.45 |
| imported/rsc/reallyhard0-1mb | 51 | 608.97 ± 1.1% | not timed | not timed | 604.27 ± 0.1% | 33.15 ± 19.3% | not timed | not timed | 609.55 ± 0.8% | | 1.00 | 1.01 | 18.37 |
| imported/rsc/reallyreallyhard0-32 | 47 | 334.07 ± 5.3% | not timed | not timed | 209.63 ± 9.6% | 66.30 ± 5.7% | not timed | not timed | 340.92 ± 1.7% | | 0.98 | 1.59 | 5.04 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7849.14 ± 0.2% | not timed | not timed | 7745.85 ± 0.5% | 36.80 ± 0.2% | not timed | not timed | 7860.12 ± 14.7% | | 1.00 | 1.01 | 213.28 |
| imported/rsc/reallyreallyhard0-32k | 16 | 52531.61 ± 0.3% | not timed | not timed | 36788.69 ± 15.9% | 26.84 ± 0.4% | not timed | not timed | 52287.93 ± 0.5% | | 1.00 | 1.43 | 1956.87 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 65498.29 ± 0.3% | not timed | not timed | 45874.67 ± 0.2% | 27.22 ± 0.4% | not timed | not timed | 65579.76 ± 0.4% | | 1.00 | 1.43 | 2405.83 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 328.10 ± 2.4% | not timed | not timed | 217.13 ± 0.2% | 66.12 ± 13.6% | not timed | not timed | 328.71 ± 5.9% | | 1.00 | 1.51 | 4.96 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6310.53 ± 1.1% | not timed | not timed | 7516.21 ± 0.4% | 36.81 ± 0.3% | not timed | not timed | 6319.53 ± 0.6% | | 1.00 | 0.84 | 171.44 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 48364.54 ± 0.1% | not timed | not timed | 37155.98 ± 0.7% | 27.06 ± 0.5% | not timed | not timed | 48276.06 ± 1.8% | | 1.00 | 1.30 | 1787.04 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 66235.54 ± 0.8% | not timed | not timed | 45785.79 ± 0.2% | 27.22 ± 0.3% | not timed | not timed | 66079.97 ± 1.1% | | 1.00 | 1.45 | 2433.73 |
| imported/sherlock/name-sherlock | 776 | 51988.36 ± 17.9% | not timed | not timed | 40051.93 ± 22.8% | 11274.03 ± 17.6% | not timed | not timed | 52702.86 ± 17.4% | | 0.99 | 1.30 | 4.61 |
| imported/sherlock/name-holmes | 2766 | 29604.38 ± 1.0% | not timed | not timed | 30358.48 ± 1.1% | 4157.49 ± 2.4% | not timed | not timed | 29565.65 ± 1.2% | | 1.00 | 0.98 | 7.12 |
| imported/sherlock/name-sherlock-holmes | 1365 | 53005.20 ± 2.2% | not timed | not timed | 40019.11 ± 1.7% | 10623.93 ± 31.6% | not timed | not timed | 53205.89 ± 1.0% | | 1.00 | 1.32 | 4.99 |
| imported/sherlock/name-sherlock-casei | 816 | 47127.31 ± 4.1% | not timed | not timed | 11521.51 ± 0.7% | 33.49 ± 1.6% | not timed | not timed | 46528.85 ± 3.1% | | 1.01 | 4.09 | 1407.03 |
| imported/sherlock/name-holmes-casei | 2802 | 23580.53 ± 2.0% | not timed | not timed | 7654.24 ± 13.3% | 44.57 ± 2.0% | not timed | not timed | 23624.52 ± 2.1% | | 1.00 | 3.08 | 529.08 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 37673.85 ± 1.1% | not timed | not timed | 11197.42 ± 2.3% | 33.77 ± 1.7% | not timed | not timed | 37768.77 ± 0.5% | | 1.00 | 3.36 | 1115.45 |
| imported/sherlock/name-whitespace | 1461 | 27999.68 ± 1.5% | not timed | not timed | 27745.10 ± 0.5% | 8484.81 ± 18.9% | not timed | not timed | 28227.47 ± 1.2% | | 0.99 | 1.01 | 3.30 |
| imported/sherlock/name-alt1 | 1142 | 29017.81 ± 37.2% | not timed | not timed | 29294.25 ± 8.4% | 5429.57 ± 26.7% | not timed | not timed | 29112.57 ± 1.2% | | 1.00 | 0.99 | 5.34 |
| imported/sherlock/name-alt2 | 3542 | 17873.20 ± 0.5% | not timed | not timed | 10061.75 ± 0.6% | 36.07 ± 0.4% | not timed | not timed | 17880.09 ± 0.4% | | 1.00 | 1.78 | 495.46 |
| imported/sherlock/name-alt3 | 4507 | 11795.24 ± 1.2% | not timed | not timed | 9190.52 ± 0.5% | 11.24 ± 1.3% | not timed | not timed | 11833.83 ± 0.6% | | 1.00 | 1.28 | 1049.34 |
| imported/sherlock/name-alt3-casei | 4593 | 3536.49 ± 1.5% | not timed | not timed | 1309.08 ± 0.4% | 7.40 ± 1.7% | not timed | not timed | 3591.51 ± 3.2% | | 0.98 | 2.70 | 477.80 |
| imported/sherlock/name-alt4 | 3686 | 9907.12 ± 0.3% | not timed | not timed | 8188.09 ± 0.5% | 35.64 ± 8.7% | not timed | not timed | 9935.37 ± 0.2% | | 1.00 | 1.21 | 278.01 |
| imported/sherlock/name-alt4-casei | 4254 | 5430.20 ± 2.1% | not timed | not timed | 4456.20 ± 2.8% | 20.78 ± 0.9% | not timed | not timed | 5451.33 ± 1.4% | | 1.00 | 1.22 | 261.31 |
| imported/sherlock/name-alt5 | 4028 | 14823.41 ± 6.5% | not timed | not timed | 9664.18 ± 0.6% | 24.80 ± 0.9% | not timed | not timed | 14847.20 ± 0.5% | | 1.00 | 1.53 | 597.72 |
| imported/sherlock/name-alt5-casei | 4104 | 7008.20 ± 0.6% | not timed | not timed | 2991.10 ± 0.5% | 15.52 ± 0.8% | not timed | not timed | 7016.58 ± 0.4% | | 1.00 | 2.34 | 451.52 |
| imported/sherlock/no-match-uncommon | 0 | 68618.86 ± 1.0% | not timed | not timed | 57954.32 ± 0.4% | 58036.92 ± 0.5% | not timed | not timed | 68550.56 ± 8.7% | | 1.00 | 1.18 | 1.18 |
| imported/sherlock/no-match-common | 0 | 67118.43 ± 9.1% | not timed | not timed | 57898.69 ± 10.3% | 2141.02 ± 10.6% | not timed | not timed | 67063.22 ± 0.2% | | 1.00 | 1.16 | 31.35 |
| imported/sherlock/no-match-really-common | 0 | 51907.09 ± 0.6% | not timed | not timed | 49764.30 ± 0.2% | 2140.97 ± 0.6% | not timed | not timed | 51840.70 ± 0.4% | | 1.00 | 1.04 | 24.24 |
| imported/sherlock/the-lower | 21654 | 3322.91 ± 0.3% | not timed | not timed | 4583.21 ± 2.2% | 271.54 ± 20.2% | not timed | not timed | 3326.82 ± 2.9% | | 1.00 | 0.73 | 12.24 |
| imported/sherlock/the-upper | 2223 | 22320.97 ± 2.4% | not timed | not timed | 29166.66 ± 0.1% | 3062.90 ± 13.7% | not timed | not timed | 22405.45 ± 2.0% | | 1.00 | 0.77 | 7.29 |
| imported/sherlock/the-casei | 23961 | 3000.15 ± 1.6% | not timed | not timed | 1363.11 ± 1.5% | 41.40 ± 10.0% | not timed | not timed | 2997.03 ± 0.5% | | 1.00 | 2.20 | 72.46 |
| imported/sherlock/everything-greedy | 581881 | 289.35 ± 7.8% | not timed | not timed | 172.57 ± 0.5% | 30.94 ± 13.9% | not timed | not timed | 289.28 ± 0.4% | | 1.00 | 1.68 | 9.35 |
| imported/sherlock/everything-greedy-nl | 594933 | 510.62 ± 0.2% | not timed | not timed | 223.86 ± 0.4% | 34.72 ± 0.8% | not timed | not timed | 510.84 ± 0.2% | | 1.00 | 2.28 | 14.71 |
| imported/sherlock/letters | 447175 | 64.46 ± 18.3% | not timed | not timed | 33.11 ± 4.9% | 6.34 ± 39.5% | not timed | not timed | 65.24 ± 15.8% | | 0.99 | 1.95 | 10.16 |
| imported/sherlock/letters-upper | 14180 | 446.79 ± 0.2% | not timed | not timed | 370.25 ± 0.7% | 30.59 ± 24.1% | not timed | not timed | 442.40 ± 1.6% | | 1.01 | 1.21 | 14.61 |
| imported/sherlock/letters-lower | 432995 | 65.91 ± 1.2% | not timed | not timed | 34.72 ± 0.3% | 6.47 ± 37.4% | not timed | not timed | 66.00 ± 1.1% | | 1.00 | 1.90 | 10.19 |
| imported/sherlock/words | 447639 | 122.29 ± 0.8% | not timed | not timed | 82.78 ± 12.1% | 15.15 ± 66.3% | not timed | not timed | 121.90 ± 9.5% | | 1.00 | 1.48 | 8.07 |
| imported/sherlock/before-holmes | 4073 | 13644.17 ± 0.3% | not timed | not timed | 13307.50 ± 0.2% | 25.79 ± 0.6% | not timed | not timed | 13645.70 ± 7.0% | | 1.00 | 1.03 | 529.11 |
| imported/sherlock/before-after-holmes | 2593 | 13159.18 ± 4.9% | not timed | not timed | 14949.89 ± 0.8% | 25.92 ± 1.1% | not timed | not timed | 13230.07 ± 16.2% | | 0.99 | 0.88 | 507.59 |
| imported/sherlock/holmes-cochar-watson | 150 | 10037.64 ± 0.4% | not timed | not timed | 7652.80 ± 0.6% | 34.87 ± 0.5% | not timed | not timed | 10092.03 ± 0.3% | | 0.99 | 1.31 | 287.85 |
| imported/sherlock/holmes-coword-watson | 14309 | 1277.21 ± 0.4% | not timed | not timed | 1230.29 ± 0.2% | 6.76 ± 0.6% | not timed | not timed | 1277.76 ± 0.3% | | 1.00 | 1.04 | 189.03 |
| imported/sherlock/quotes | 14437 | 1510.95 ± 0.8% | not timed | not timed | 2281.25 ± 3.8% | 37.73 ± 0.9% | not timed | not timed | 1501.64 ± 5.4% | | 1.01 | 0.66 | 40.05 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 35426.22 ± 0.5% | not timed | not timed | 30984.40 ± 0.7% | 40.30 ± 1.1% | not timed | not timed | 34960.54 ± 3.0% | | 1.01 | 1.14 | 879.04 |
| imported/sherlock/word-ending-n | 35297 | 470.17 ± 0.7% | not timed | not timed | 401.64 ± 0.2% | 25.54 ± 26.1% | not timed | not timed | 471.17 ± 0.6% | | 1.00 | 1.17 | 18.41 |
| imported/sherlock/repeated-class-negation | 2130 | 16665.00 ± 0.3% | not timed | not timed | 16386.03 ± 0.8% | 12.36 ± 0.7% | not timed | not timed | 16657.62 ± 0.3% | | 1.00 | 1.02 | 1347.85 |
| imported/sherlock/ing-suffix | 20547 | 571.68 ± 1.1% | not timed | not timed | 513.07 ± 0.2% | 30.97 ± 22.3% | not timed | not timed | 551.20 ± 0.6% | | 1.04 | 1.11 | 18.46 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1709.94 ± 1.1% | not timed | not timed | 2531.90 ± 1.1% | 22.73 ± 0.6% | not timed | not timed | 1736.85 ± 2.2% | | 0.98 | 0.68 | 75.22 |
| opt/accelerate/whole-line | 239963 | 502.14 ± 0.2% | not timed | not timed | 413.60 ± 6.0% | 93.70 ± 16.2% | not timed | not timed | 435.27 ± 1.5% | | 1.15 | 1.21 | 5.36 |
| opt/accelerate/non-dna | 16745 | 449.57 ± 0.6% | not timed | not timed | 439.20 ± 0.6% | 32.84 ± 23.1% | not timed | not timed | 417.21 ± 0.9% | | 1.08 | 1.02 | 13.69 |
| opt/backtrack/words-english | 40536 | 136.89 ± 5.6% | not timed | not timed | 109.49 ± 0.3% | 22.12 ± 7.6% | not timed | not timed | 135.30 ± 2.1% | | 1.01 | 1.25 | 6.19 |
| opt/fixed-length/too-small-ascii | 0 | 1368.71 ± 6.2% | not timed | not timed | 708.66 ± 0.2% | 124.61 ± 1.4% | not timed | not timed | 1366.35 ± 7.9% | | 1.00 | 1.93 | 10.98 |
| opt/fixed-length/too-big-ascii | 0 | 11175.10 ± 12.1% | not timed | not timed | 6340.77 ± 1.5% | 150.23 ± 16.5% | not timed | not timed | 11153.03 ± 38.0% | | 1.00 | 1.76 | 74.39 |
| opt/fixed-length/go33484-1 | 0 | 2147238.30 ± 0.8% | not timed | not timed | 1220121.03 ± 0.2% | 88409.16 ± 1.6% | not timed | not timed | 2153578.43 ± 0.3% | | 1.00 | 1.76 | 24.29 |
| opt/fixed-length/go33484-2 | 0 | 2152309.12 ± 0.6% | not timed | not timed | 1217589.07 ± 0.6% | 29883.79 ± 0.8% | not timed | not timed | 2156626.64 ± 0.5% | | 1.00 | 1.77 | 72.02 |
| opt/fixed-length/go33484-3 | 0 | 213857.20 ± 1.3% | not timed | not timed | 122149.94 ± 0.4% | 933.78 ± 1.8% | not timed | not timed | 215262.65 ± 0.7% | | 0.99 | 1.75 | 229.02 |
| opt/literal-alt/one-pattern | 1 | 602.81 ± 5.8% | not timed | not timed | 558.22 ± 0.3% | 0.38 ± 2.0% | not timed | not timed | 608.18 ± 2.1% | | 0.99 | 1.08 | 1576.56 |
| opt/onepass/fn-predicate | 916 | 436.46 ± 22.1% | not timed | not timed | 388.85 ± 1.5% | 207.78 ± 20.9% | not timed | not timed | 435.49 ± 22.6% | | 1.00 | 1.12 | 2.10 |
| opt/onepass/first-three-words-english | 35128 | 173.41 ± 14.5% | not timed | not timed | 233.34 ± 7.8% | 83.00 ± 14.9% | not timed | not timed | 175.43 ± 4.4% | | 0.99 | 0.74 | 2.09 |
| opt/prefilter/literal-english | 1 | 67863.52 ± 0.3% | not timed | not timed | 46382.80 ± 0.3% | 26684.53 ± 0.4% | not timed | not timed | 67918.15 ± 0.4% | | 1.00 | 1.46 | 2.54 |
| opt/prefilter/literal-casei-english | 1 | 47666.26 ± 0.6% | not timed | not timed | 14291.46 ± 0.2% | 32.86 ± 3.8% | not timed | not timed | 47702.95 ± 1.4% | | 1.00 | 3.34 | 1450.72 |
| opt/prefilter/literal-russian | 1 | 69253.90 ± 2.4% | not timed | not timed | 46195.01 ± 1.8% | 1803.84 ± 0.9% | not timed | not timed | 69244.04 ± 0.9% | | 1.00 | 1.50 | 38.39 |
| opt/prefilter/literal-casei-russian | 1 | 26073.56 ± 26.8% | not timed | not timed | 11013.42 ± 0.2% | 36.64 ± 15.9% | not timed | not timed | 26201.72 ± 12.1% | | 1.00 | 2.37 | 711.60 |
| opt/prefilter/rust-functions | 948 | 14606.46 ± 0.8% | not timed | not timed | 12909.47 ± 1.3% | 1856.67 ± 2.0% | not timed | not timed | 14623.42 ± 1.3% | | 1.00 | 1.13 | 7.87 |
| opt/reverse-anchored/word-end | 1 | 34633512.32 ± 1.7% | not timed | not timed | 27206459.16 ± 0.8% | 45.37 ± 1.2% | not timed | not timed | 35157217.01 ± 0.5% | | 0.99 | 1.27 | 763338.10 |
| opt/reverse-inner/holmes | 2593 | 13164.96 ± 0.4% | not timed | not timed | 14871.80 ± 0.1% | 23.75 ± 0.9% | not timed | not timed | 13231.59 ± 12.4% | | 0.99 | 0.89 | 554.21 |
| opt/reverse-inner/email | 47 | 82871.92 ± 1.0% | not timed | not timed | 92448.81 ± 0.3% | 32.84 ± 5.6% | not timed | not timed | 82972.98 ± 0.7% | | 1.00 | 0.90 | 2523.35 |
| opt/reverse-inner/factored-prefix | 3542 | 600.06 ± 0.1% | not timed | not timed | 586.59 ± 0.1% | 13.19 ± 1.0% | not timed | not timed | 597.48 ± 0.1% | | 1.00 | 1.02 | 45.50 |
| opt/reverse-inner/no-quadratic-backward | 0 | 23279.41 ± 0.2% | not timed | not timed | 604.32 ± 0.2% | 84.16 ± 16.7% | not timed | not timed | 23261.60 ± 0.2% | | 1.00 | 38.52 | 276.62 |
| opt/reverse-inner/no-quadratic-forward | 0 | 709.04 ± 2.0% | not timed | not timed | 279.64 ± 0.3% | 26.86 ± 1.1% | not timed | not timed | 709.05 ± 2.0% | | 1.00 | 2.54 | 26.40 |
| opt/reverse-suffix/holmes | 4073 | 13645.57 ± 0.1% | not timed | not timed | 13308.65 ± 0.2% | 23.29 ± 0.1% | not timed | not timed | 13655.60 ± 12.3% | | 1.00 | 1.03 | 586.02 |
| opt/reverse-suffix/no-quadratic | 0 | 23270.95 ± 0.3% | not timed | not timed | 604.23 ± 0.9% | 85.84 ± 7.5% | not timed | not timed | 23252.53 ± 0.1% | | 1.00 | 38.51 | 271.11 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 179.50 ± 26.4% | not timed | not timed | 182.77 ± 0.4% | 16.62 ± 18.2% | not timed | not timed | 180.18 ± 11.9% | | 1.00 | 0.98 | 10.80 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 183.05 ± 2.1% | not timed | not timed | 181.04 ± 2.3% | 16.80 ± 16.5% | not timed | not timed | 181.64 ± 3.3% | | 1.01 | 1.01 | 10.90 |
| reported/i1095-word-repetition/unicode-search | 512 | 144.16 ± 29.7% | not timed | not timed | 0.49 ± 1.1% | 117.87 ± 7.6% | not timed | not timed | 148.04 ± 30.7% | | 0.97 | 296.93 | 1.22 |
| reported/i1095-word-repetition/ascii-search | 256 | 301.22 ± 0.4% | not timed | not timed | 284.58 ± 0.0% | 108.76 ± 1.2% | not timed | not timed | 301.20 ± 0.2% | | 1.00 | 1.06 | 2.77 |
| reported/i13-subset-regex/original-ascii | 4094 | 11402.00 ± 1.0% | not timed | not timed | 3915.77 ± 1.8% | 12.17 ± 1.0% | not timed | not timed | 11401.51 ± 1.4% | | 1.00 | 2.91 | 937.01 |
| reported/i13-subset-regex/original-unicode | 4094 | 11365.90 ± 1.2% | not timed | not timed | 200.88 ± 1.9% | 12.13 ± 3.6% | not timed | not timed | 11400.22 ± 0.4% | | 1.00 | 56.58 | 937.07 |
| reported/i13-subset-regex/big-ascii | 1955 | 10671.21 ± 1.2% | not timed | not timed | 54.12 ± 1.7% | 10.51 ± 1.1% | not timed | not timed | 10750.74 ± 0.9% | | 0.99 | 197.18 | 1015.45 |
| reported/i13-subset-regex/big-unicode | 1955 | 10657.22 ± 1.0% | not timed | not timed | 9.56 ± 55.1% | 10.48 ± 0.9% | not timed | not timed | 10729.49 ± 4.0% | | 0.99 | 1114.93 | 1016.94 |
| reported/i13-subset-regex/huge-ascii | 55 | 9906.87 ± 0.9% | not timed | not timed | 8.94 ± 0.7% | 9.41 ± 1.2% | not timed | not timed | 9855.27 ± 1.3% | | 1.01 | 1108.26 | 1053.24 |
| reported/i13-subset-regex/huge-unicode | 55 | 9871.49 ± 2.2% | not timed | not timed | 8.94 ± 0.6% | 9.51 ± 2.5% | not timed | not timed | 9864.69 ± 3.5% | | 1.00 | 1104.52 | 1038.14 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.99 ± 0.2% | not timed | not timed | 8.31 ± 0.4% | 9.37 ± 3.1% | not timed | not timed | 7.29 ± 0.8% | | 0.96 | 0.84 | 0.75 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.26 ± 1.0% | not timed | not timed | 8.96 ± 0.9% | 9.47 ± 1.7% | not timed | not timed | 7.31 ± 0.8% | | 0.99 | 0.81 | 0.77 |
| reported/i787-keywords/ascii | 5674 | 550.48 ± 0.8% | not timed | not timed | 172.26 ± 1.7% | 7.38 ± 5.3% | not timed | not timed | 554.49 ± 7.4% | | 0.99 | 3.20 | 74.58 |
| reported/i787-keywords/opt-ascii | 5674 | 548.00 ± 0.6% | not timed | not timed | 269.88 ± 1.2% | 12.03 ± 0.8% | not timed | not timed | 553.38 ± 0.7% | | 0.99 | 2.03 | 45.57 |
| slow/quadratic-regex-1x | 100 | 7.96 ± 0.6% | not timed | not timed | 6.01 ± 0.7% | 0.05 ± 0.4% | not timed | not timed | 7.94 ± 1.1% | | 1.00 | 1.32 | 152.95 |
| slow/quadratic-regex-2x | 199 | 3.61 ± 0.2% | not timed | not timed | 3.05 ± 2.8% | 0.01 ± 0.4% | not timed | not timed | 3.61 ± 0.8% | | 1.00 | 1.18 | 268.91 |
| slow/quadratic-haystack-1x | 100 | 28.19 ± 1.9% | not timed | not timed | 12.16 ± 0.4% | 1.02 ± 12.9% | not timed | not timed | 28.19 ± 1.3% | | 1.00 | 2.32 | 27.69 |
| slow/quadratic-haystack-2x | 200 | 25.34 ± 0.5% | not timed | not timed | 6.13 ± 0.2% | 0.57 ± 5.1% | not timed | not timed | 25.23 ± 2.0% | | 1.00 | 4.14 | 44.52 |
| unicode/codepoints/any-one | 1112064 | 325.53 ± 0.3% | not timed | not timed | 241.15 ± 0.3% | 22.15 ± 26.5% | not timed | not timed | 325.19 ± 37.4% | | 1.00 | 1.35 | 14.70 |
| unicode/codepoints/any-all | 4382592 | 285.83 ± 1.8% | not timed | not timed | 261.72 ± 0.6% | 112.85 ± 0.5% | not timed | not timed | 286.01 ± 3.0% | | 1.00 | 1.09 | 2.53 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.92 ± 3.1% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 609.47 ± 1.2% | not timed | not timed | 603.93 ± 0.6% | 153.31 ± 0.3% | not timed | not timed | 609.91 ± 2.1% | | 1.00 | 1.01 | 3.98 |
| unicode/overlapping-words/ascii | 6156 | 35.57 ± 5.3% | not timed | not timed | 42.69 ± 1.0% | 4.37 ± 9.2% | not timed | not timed | 40.66 ± 4.6% | | 0.87 | 0.83 | 8.15 |
| unicode/overlapping-words/english | 6156 | 17.63 ± 3.4% | not timed | not timed | 2.70 ± 0.3% | 2.81 ± 5.0% | not timed | not timed | 14.88 ± 7.1% | | 1.18 | 6.52 | 6.27 |
| unicode/overlapping-words/russian | 5710 | 8.41 ± 2.6% | not timed | not timed | 2.94 ± 0.5% | 7.26 ± 9.0% | not timed | not timed | 7.18 ± 0.2% | | 1.17 | 2.86 | 1.16 |
| unicode/word/boundary-any-english | 450561 | 132.38 ± 7.2% | not timed | not timed | 85.22 ± 6.8% | 12.71 ± 19.7% | not timed | not timed | 132.85 ± 1.3% | | 1.00 | 1.55 | 10.41 |
| unicode/word/boundary-long-english | 3466 | 612.50 ± 0.2% | not timed | not timed | 591.90 ± 0.9% | 35.25 ± 0.3% | not timed | not timed | 612.05 ± 0.3% | | 1.00 | 1.03 | 17.38 |
| unicode/word/around-holmes-english | 27 | 62690.14 ± 1.8% | not timed | not timed | 44959.56 ± 0.2% | 23.64 ± 0.7% | not timed | not timed | 62688.27 ± 2.5% | | 1.00 | 1.39 | 2652.14 |
| wild/bibleref/long | 874 | 572.38 ± 0.2% | not timed | not timed | 574.07 ± 0.2% | 7.90 ± 0.4% | not timed | not timed | 572.04 ± 0.3% | | 1.00 | 1.00 | 72.48 |
| wild/bibleref/short | 30 | 25.13 ± 9.2% | not timed | not timed | 32.30 ± 2.4% | 15.52 ± 24.6% | not timed | not timed | 25.36 ± 1.3% | | 0.99 | 0.78 | 1.62 |
| wild/bibleref/line | 874 | 501.27 ± 1.4% | not timed | not timed | 273.10 ± 16.3% | 10.05 ± 0.4% | not timed | not timed | 504.16 ± 15.0% | | 0.99 | 1.84 | 49.90 |
| wild/caddy/caddy | 6 | 461.34 ± 12.8% | not timed | not timed | 290.40 ± 25.7% | 69.00 ± 22.3% | not timed | not timed | 461.37 ± 2.0% | | 1.00 | 1.59 | 6.69 |
| wild/dot-star-capture/rust-src-tools | 6 | 1457.46 ± 0.2% | not timed | not timed | 404.19 ± 1.2% | 14.63 ± 4.5% | not timed | not timed | 1456.14 ± 4.9% | | 1.00 | 3.61 | 99.62 |
| wild/ruff/noqa | 84 | 505.26 ± 3.1% | not timed | not timed | 504.80 ± 0.4% | 21.21 ± 3.4% | not timed | not timed | 494.04 ± 10.9% | | 1.02 | 1.00 | 23.82 |
| wild/ruff/unnecessary-coding-comment | 16 | 1078.86 ± 0.7% | not timed | not timed | 723.29 ± 0.8% | 140.06 ± 13.3% | not timed | not timed | 1076.48 ± 0.9% | | 1.00 | 1.49 | 7.70 |
| wild/ruff/string-quote-prefix | 2972 | 1587.41 ± 15.7% | not timed | not timed | 455.89 ± 1.9% | 325.25 ± 30.9% | not timed | not timed | 1600.27 ± 12.4% | | 0.99 | 3.48 | 4.88 |
| wild/ruff/space-around-operator | 1224378 | 233.71 ± 6.3% | not timed | not timed | 223.32 ± 2.4% | 17.61 ± 2.8% | not timed | not timed | 233.69 ± 9.0% | | 1.00 | 1.05 | 13.28 |
| wild/ruff/shebang | 282 | 1113.80 ± 0.9% | not timed | not timed | 375.79 ± 1.0% | 110.55 ± 12.3% | not timed | not timed | 1117.96 ± 0.7% | | 1.00 | 2.96 | 10.07 |
| wild/rustsec-cargo-audit/original-unix | 471 | 23245.38 ± 1.2% | not timed | not timed | 23854.24 ± 0.8% | 8878.82 ± 5.2% | not timed | not timed | 22430.27 ± 0.8% | | 1.04 | 0.97 | 2.62 |
| wild/rustsec-cargo-audit/original-windows | 462 | 21543.77 ± 0.6% | not timed | not timed | 22348.75 ± 0.7% | 8401.35 ± 2.1% | not timed | not timed | 21663.64 ± 0.4% | | 0.99 | 0.96 | 2.56 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 22706.31 ± 1.7% | not timed | not timed | 23246.43 ± 0.3% | 8646.02 ± 1.8% | not timed | not timed | 22684.29 ± 2.2% | | 1.00 | 0.98 | 2.63 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 18504.62 ± 6.4% | not timed | not timed | 23487.17 ± 7.1% | 8421.38 ± 21.5% | not timed | not timed | 18448.69 ± 1.1% | | 1.00 | 0.79 | 2.20 |
| wild/url/search | 234965 | 451.10 ± 0.4% | not timed | not timed | 61.88 ± 1.0% | 2.44 ± 1.7% | not timed | not timed | 453.36 ± 0.4% | | 1.00 | 7.29 | 185.10 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 10.2% | not timed | not timed | 0.01 ± 3.2% | 0.01 ± 23.6% | not timed | not timed | 0.03 ± 65.6% | | 1.00 | 2.50 | 3.71 |
| dictionary/compile/english-15 | 1 | 0.34 ± 1.0% | not timed | not timed | 0.10 ± 0.8% | 0.12 ± 6.0% | not timed | not timed | 0.34 ± 1.7% | | 1.00 | 3.56 | 2.98 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.26 ± 2.3% | not timed | not timed | 0.03 ± 8.1% | 36.09 ± 33.2% | not timed | not timed | 0.26 ± 2.9% | | 0.99 | 10.41 | 0.0073 |
| reported/i1095-word-repetition/ascii-compile | 1 | 44.29 ± 12.2% | not timed | not timed | 16.94 ± 0.4% | 60.81 ± 17.6% | not timed | not timed | 43.62 ± 14.6% | | 1.02 | 2.61 | 0.73 |
| reported/i787-keywords/compile | 1 | 38.78 ± 9.6% | not timed | not timed | 2.40 ± 0.8% | 19.28 ± 26.1% | not timed | not timed | 39.06 ± 20.7% | | 0.99 | 16.14 | 2.01 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 358.59 ± 2.8% | not timed | not timed | 145.27 ± 0.4% | 607.93 ± 23.6% | not timed | not timed | 365.26 ± 1.2% | | 0.98 | 2.47 | 0.59 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 50.85 ± 2.9% | not timed | not timed | 5.59 ± 0.4% | 48.92 ± 4.9% | not timed | not timed | 51.82 ± 9.3% | | 0.98 | 9.09 | 1.04 |
| unicode/compile/one-letter | 53 | 6.98 ± 2.1% | not timed | not timed | 5.88 ± 6.7% | 65.85 ± 20.7% | not timed | not timed | 6.97 ± 11.4% | | 1.00 | 1.19 | 0.11 |
| unicode/compile/fifty-letters | 1 | 1.15 ± 15.2% | not timed | not timed | 0.13 ± 1.7% | 66.89 ± 5.1% | not timed | not timed | 1.16 ± 17.6% | | 0.99 | 9.03 | 0.0173 |
| unicode/compile/fifty-letters-ascii | 1 | 195.36 ± 2.4% | not timed | not timed | 69.62 ± 0.6% | 205.92 ± 66.5% | not timed | not timed | 199.34 ± 6.2% | | 0.98 | 2.81 | 0.95 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 411.01 ± 5.4% | not timed | not timed | 51.32 ± 0.1% | 759.65 ± 9.2% | not timed | not timed | 429.40 ± 3.7% | | 0.96 | 8.01 | 0.54 |
| unicode/compile/match-every-line-ascii | 4 | 639.13 ± 4.0% | not timed | not timed | 165.72 ± 0.6% | 764.74 ± 4.9% | not timed | not timed | 667.60 ± 5.3% | | 0.96 | 3.86 | 0.84 |
| unicode/compile/negated-class-matches-codepoint | 1 | 326.32 ± 6.6% | not timed | not timed | 55.53 ± 0.3% | 1398.23 ± 14.9% | not timed | not timed | 347.02 ± 1.4% | | 0.94 | 5.88 | 0.23 |
| wild/bibleref/compile | 3 | 6.05 ± 6.0% | not timed | not timed | 2.45 ± 1.5% | 35.07 ± 9.4% | not timed | not timed | 6.18 ± 8.6% | | 0.98 | 2.47 | 0.17 |
| wild/url/compile | 1 | 0.64 ± 14.3% | not timed | not timed | 0.21 ± 0.5% | 0.50 ± 25.7% | not timed | not timed | 0.64 ± 17.4% | | 0.99 | 3.10 | 1.28 |

