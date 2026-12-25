# bench-regex

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | AMD EPYC 9V74 80-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51794278127 |
| Date | 2026-12-25 |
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
| literal: a word | 217 | 50389.51 ± 0.1% | 11874.44 ± 23.7% | 36.73 ± 0.3% | 38470.67 ± 0.4% | 12187.78 ± 4.6% | 12.83 ± 0.2% | 107.29 ± 2.5% | 50359.74 ± 7.1% | 4.24 | 1.00 | 1.31 | 4.13 |
| literal: a word that is not there | 0 | 65338.02 ± 5.8% | 11108.99 ± 0.6% | 36.78 ± 0.8% | 45725.60 ± 0.3% | 44010.82 ± 1.4% | 12.75 ± 0.2% | 101.11 ± 2.3% | 65304.10 ± 1.0% | 5.88 | 1.00 | 1.43 | 1.48 |
| literal: one of four words | 661 | 15617.97 ± 0.9% | 1663.22 ± 0.7% | 17.24 ± 0.5% | 11174.46 ± 0.3% | 24.85 ± 5.1% | 4.51 ± 0.3% | 7.60 ± 1.7% | 15628.10 ± 0.2% | 9.39 | 1.00 | 1.40 | 628.39 |
| literal: a word in any case | 217 | 43710.12 ± 1.1% | 1780.98 ± 0.7% | 27.02 ± 0.1% | 11361.17 ± 0.3% | 47.17 ± 0.6% | refused | differs | 43778.00 ± 1.0% | 24.54 | 1.00 | 3.85 | 926.63 |
| literal: an href attribute | 33 | 41723.58 ± 0.6% | 615.59 ± 0.2% | 35.61 ± 0.5% | 35023.86 ± 3.8% | 3029.15 ± 14.0% | 9.62 ± 0.2% | 93.33 ± 0.8% | 41110.23 ± 5.7% | 67.78 | 1.01 | 1.19 | 13.77 |
| literal: a word, second text | 123 | 52735.20 ± 0.9% | 6257.66 ± 9.2% | 36.45 ± 11.8% | 39393.52 ± 0.9% | 11341.73 ± 2.9% | 14.70 ± 0.2% | 90.68 ± 1.9% | 52821.89 ± 0.2% | 8.43 | 1.00 | 1.34 | 4.65 |
| class: two capitalized words | 1331 | 1131.12 ± 0.3% | 611.28 ± 6.7% | 34.29 ± 7.1% | 574.50 ± 0.2% | 44.19 ± 10.0% | 11.11 ± 0.2% | 80.00 ± 0.3% | 1117.66 ± 0.5% | 1.85 | 1.01 | 1.97 | 25.60 |
| class: a word that ends in ing | 3399 | 583.62 ± 1.5% | 583.02 ± 0.4% | 24.21 ± 1.3% | 539.81 ± 0.2% | 32.60 ± 10.5% | 6.20 ± 3.1% | 19.75 ± 13.5% | 582.52 ± 1.9% | 1.00 | 1.00 | 1.08 | 17.90 |
| class: a word in capitals | 2332 | 1577.65 ± 3.9% | 616.13 ± 0.2% | 36.06 ± 4.9% | 563.21 ± 1.5% | 47.41 ± 19.3% | 12.57 ± 0.4% | 101.15 ± 11.6% | 1580.04 ± 3.8% | 2.56 | 1.00 | 2.80 | 33.27 |
| class: a number | 8288 | 3042.60 ± 0.9% | 846.39 ± 0.3% | 36.66 ± 1.0% | 1802.82 ± 2.9% | 48.30 ± 11.7% | 0.39 ± 0.9% | 75.13 ± 2.1% | 3056.35 ± 2.1% | 3.59 | 1.00 | 1.69 | 62.99 |
| class: two capitalized words, second text | 5359 | 520.25 ± 0.2% | 522.70 ± 0.1% | 31.28 ± 0.7% | 478.29 ± 0.4% | 38.57 ± 9.5% | 12.98 ± 0.4% | 74.38 ± 0.7% | 521.30 ± 0.2% | 1.00 | 1.00 | 1.09 | 13.49 |
| other: a word between two words | 6104 | 864.96 ± 0.4% | 603.02 ± 0.1% | 30.74 ± 15.5% | 816.36 ± 2.3% | 127.45 ± 7.5% | 8.55 ± 0.2% | 82.78 ± 0.3% | 864.81 ± 1.3% | 1.43 | 1.00 | 1.06 | 6.79 |
| other: a number before a unit, second text | 1481 | 10608.77 ± 2.4% | 1182.91 ± 0.5% | 34.85 ± 0.6% | 8298.85 ± 0.2% | 44.81 ± 10.6% | 13.57 ± 8.4% | 77.98 ± 3.7% | 10648.40 ± 8.4% | 8.97 | 1.00 | 1.28 | 236.75 |
| other: a heading's start tag | 110 | 24834.27 ± 0.2% | 747.40 ± 0.1% | 36.94 ± 0.1% | 2573.63 ± 2.2% | 1907.16 ± 11.0% | 11.83 ± 0.5% | 110.13 ± 1.1% | 24819.53 ± 0.9% | 33.23 | 1.00 | 9.65 | 13.02 |
| other: a whole word | 217 | 31585.02 ± 0.7% | 608.46 ± 0.3% | 35.72 ± 0.0% | 28125.34 ± 0.4% | 54.27 ± 0.2% | 11.04 ± 0.1% | 61.95 ± 8.7% | 31076.56 ± 0.2% | 51.91 | 1.02 | 1.12 | 582.00 |
| other: a line's first word, second text | 3716 | 3038.66 ± 2.2% | 598.02 ± 0.1% | 37.90 ± 9.4% | 2314.32 ± 0.5% | 71.09 ± 4.4% | refused | refused | 3043.76 ± 1.3% | 5.08 | 1.00 | 1.31 | 42.74 |
| other: fourteen octets before an x | 87 | 35300.94 ± 1.0% | 264.40 ± 1.4% | 9.70 ± 0.3% | 3497.63 ± 1.5% | 11.53 ± 1.0% | differs | 19.54 ± 2.7% | 35034.81 ± 1.2% | 133.51 | 1.01 | 10.09 | 3060.36 |
| other: a Greek word | 21815 | 567.71 ± 0.4% | 434.91 ± 7.7% | 46.28 ± 1.8% | 305.44 ± 0.9% | 56.96 ± 11.0% | differs | refused | 568.93 ± 4.7% | 1.31 | 1.00 | 1.86 | 9.97 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 32.62 ± 0.9% | 32.71 ± 7.3% | 1.15 ± 0.5% | 19.86 ± 5.2% | 2.50 ± 0.8% | differs | 4.02 ± 1.4% | 31.89 ± 5.8% | 1.00 | 1.02 | 1.64 | 13.03 |
| a UUID | 32895 | 27.88 ± 0.6% | 27.62 ± 0.7% | 0.92 ± 0.9% | 15.11 ± 1.0% | 3.00 ± 1.6% | 0.53 ± 1.9% | 3.61 ± 1.7% | 27.81 ± 1.3% | 1.01 | 1.00 | 1.85 | 9.28 |
| an IPv4 address | 33176 | 40.56 ± 11.0% | 40.66 ± 6.7% | 2.48 ± 1.4% | 28.55 ± 0.2% | 6.83 ± 13.6% | differs | 4.08 ± 2.1% | 40.63 ± 0.6% | 1.00 | 1.00 | 1.42 | 5.94 |
| a date and time | 32954 | 37.28 ± 1.6% | 37.42 ± 1.1% | 1.88 ± 0.5% | 20.40 ± 1.6% | 7.89 ± 7.2% | 0.93 ± 3.0% | 7.07 ± 5.2% | 37.91 ± 2.3% | 1.00 | 0.98 | 1.83 | 4.73 |
| a field path | 32606 | 35.40 ± 15.0% | 35.21 ± 2.5% | 1.25 ± 2.0% | 22.99 ± 0.4% | 3.45 ± 3.7% | differs | 3.01 ± 0.5% | 35.30 ± 1.0% | 1.01 | 1.00 | 1.54 | 10.27 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 10.97 ± 0.8% | 10.94 ± 0.5% | 10.95 ± 0.4% | 13.78 ± 0.9% | 5.78 ± 4.4% | 0.79 ± 0.3% | none | 11.03 ± 0.6% | 1.00 | 0.99 | 0.80 | 1.90 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 279.31 ± 2.0% | 279.36 ± 2.3% | 328.10 ± 0.8% | 102.40 ± 0.3% | 245.35 ± 1.3% | 761.08 ± 3.2% | 4855.29 ± 0.8% | 279.22 ± 6.5% | 1.00 | 1.00 | 2.73 | 1.14 |
| a UUID | 62 | 187.29 ± 16.5% | 189.09 ± 1.0% | 209.87 ± 0.3% | 57.16 ± 1.9% | 118.77 ± 10.6% | 246.07 ± 11.0% | 5216.15 ± 0.6% | 188.97 ± 0.2% | 0.99 | 0.99 | 3.28 | 1.58 |
| an IPv4 address | 29 | 482.46 ± 0.6% | 483.88 ± 0.3% | 645.72 ± 0.8% | 87.21 ± 1.4% | 145.04 ± 13.1% | 434.52 ± 9.3% | 8918.92 ± 15.4% | 483.58 ± 0.4% | 1.00 | 1.00 | 5.53 | 3.33 |
| a date and time | 56 | 357.07 ± 0.2% | 357.19 ± 0.4% | 440.51 ± 0.8% | 85.61 ± 3.9% | 160.28 ± 30.5% | 497.55 ± 1.3% | 5276.87 ± 1.1% | 356.84 ± 1.6% | 1.00 | 1.00 | 4.17 | 2.23 |
| a field path | 39 | 288.94 ± 0.4% | 289.18 ± 0.5% | 340.11 ± 0.7% | 95.97 ± 2.5% | 225.18 ± 11.6% | 775.51 ± 4.9% | 5819.69 ± 1.1% | 289.29 ± 0.5% | 1.00 | 1.00 | 3.01 | 1.28 |
| literal: a word | 7 | 742.32 ± 0.3% | 797.27 ± 0.3% | 1352.30 ± 0.9% | 636.01 ± 1.5% | 781.55 ± 26.3% | 1691.17 ± 0.8% | 34183.53 ± 0.4% | 742.16 ± 0.7% | 0.93 | 1.00 | 1.17 | 0.95 |
| literal: a word that is not there | 8 | 714.68 ± 0.3% | 772.32 ± 1.4% | 1270.74 ± 22.5% | 584.06 ± 0.8% | 760.57 ± 2.6% | 1571.51 ± 1.0% | 33078.80 ± 0.5% | 715.08 ± 0.3% | 0.93 | 1.00 | 1.22 | 0.94 |
| literal: one of four words | 26 | 275.43 ± 0.5% | 448.87 ± 0.5% | 584.79 ± 1.2% | 53.45 ± 0.2% | 262.56 ± 17.5% | 612.94 ± 3.3% | 15847.32 ± 11.2% | 275.74 ± 0.3% | 0.61 | 1.00 | 5.15 | 1.05 |
| literal: a word in any case | 11 | 512.64 ± 11.8% | 548.83 ± 0.3% | 773.85 ± 10.8% | 19.01 ± 1.2% | 820.63 ± 0.9% | refused | 21559.85 ± 5.3% | 513.36 ± 1.0% | 0.93 | 1.00 | 26.97 | 0.62 |
| literal: an href attribute | 12 | 397.16 ± 0.3% | 413.65 ± 0.1% | 529.14 ± 1.2% | 49.53 ± 1.4% | 572.51 ± 0.9% | 1313.07 ± 13.9% | 24468.21 ± 0.4% | 397.29 ± 0.2% | 0.96 | 1.00 | 8.02 | 0.69 |
| literal: a word, second text | 10 | 661.31 ± 1.5% | 724.02 ± 0.3% | 1144.25 ± 1.3% | 522.16 ± 2.5% | 644.34 ± 22.1% | 1391.95 ± 0.4% | 29875.20 ± 2.0% | 662.53 ± 0.2% | 0.91 | 1.00 | 1.27 | 1.03 |
| class: two capitalized words | 23 | 528.55 ± 1.4% | 569.52 ± 1.3% | 798.30 ± 1.6% | 121.15 ± 1.2% | 588.85 ± 2.8% | 1284.05 ± 0.8% | 7862.76 ± 1.2% | 531.59 ± 1.3% | 0.93 | 0.99 | 4.36 | 0.90 |
| class: a word that ends in ing | 9 | 660.77 ± 0.3% | 756.38 ± 0.3% | 1229.53 ± 0.4% | 148.72 ± 1.8% | 853.99 ± 2.6% | 1895.43 ± 0.9% | 19173.13 ± 4.7% | 661.53 ± 0.3% | 0.87 | 1.00 | 4.44 | 0.77 |
| class: a word in capitals | 16 | 620.85 ± 0.3% | 677.33 ± 0.5% | 1031.58 ± 0.8% | 155.87 ± 1.3% | 889.45 ± 1.0% | 1776.27 ± 0.6% | 10520.46 ± 1.7% | 622.28 ± 0.3% | 0.92 | 1.00 | 3.98 | 0.70 |
| class: a number | 6 | 773.93 ± 1.0% | 861.30 ± 0.5% | 1518.15 ± 1.0% | 46.85 ± 1.3% | 1611.75 ± 17.7% | 3279.48 ± 6.4% | 25930.03 ± 1.9% | 774.87 ± 0.2% | 0.90 | 1.00 | 16.52 | 0.48 |
| class: two capitalized words, second text | 23 | 529.59 ± 1.2% | 574.03 ± 1.3% | 804.59 ± 1.2% | 120.24 ± 1.0% | 589.31 ± 14.7% | 1293.45 ± 0.8% | 7866.51 ± 0.4% | 529.81 ± 1.0% | 0.92 | 1.00 | 4.40 | 0.90 |
| other: a word between two words | 13 | 630.97 ± 0.6% | 658.01 ± 1.5% | 998.79 ± 16.4% | 158.69 ± 0.4% | 580.13 ± 13.6% | 1403.94 ± 1.2% | 17216.02 ± 15.9% | 630.54 ± 0.7% | 0.96 | 1.00 | 3.98 | 1.09 |
| other: a number before a unit, second text | 15 | 490.22 ± 2.3% | 555.51 ± 0.1% | 785.97 ± 0.3% | 43.95 ± 4.7% | 708.85 ± 15.5% | 1521.81 ± 5.0% | 16897.14 ± 7.1% | 489.60 ± 7.1% | 0.88 | 1.00 | 11.15 | 0.69 |
| other: a heading's start tag | 13 | 407.50 ± 2.2% | 417.56 ± 2.3% | 537.08 ± 0.9% | 48.04 ± 1.0% | 703.43 ± 1.5% | 1456.00 ± 24.0% | 20720.86 ± 0.6% | 408.33 ± 26.0% | 0.98 | 1.00 | 8.48 | 0.58 |
| other: a whole word | 11 | 645.66 ± 0.3% | 686.98 ± 0.3% | 1057.05 ± 0.7% | 142.37 ± 1.1% | 674.57 ± 10.0% | 1434.78 ± 2.5% | 29241.64 ± 21.4% | 645.52 ± 1.2% | 0.94 | 1.00 | 4.54 | 0.96 |
| other: a line's first word, second text | 17 | 611.76 ± 1.4% | 661.30 ± 6.7% | 1015.24 ± 11.4% | 147.89 ± 6.3% | 802.72 ± 0.7% | refused | refused | 613.06 ± 13.6% | 0.93 | 1.00 | 4.14 | 0.76 |
| other: fourteen octets before an x | 16 | 112.53 ± 1.8% | 160.94 ± 2.3% | 182.33 ± 1.3% | 18.03 ± 1.9% | 521.93 ± 15.1% | 638.83 ± 3.0% | 15672.31 ± 0.7% | 112.62 ± 1.6% | 0.70 | 1.00 | 6.24 | 0.22 |
| other: a Greek word | 8 | 524.04 ± 4.1% | 717.46 ± 0.3% | 1142.35 ± 1.1% | 61.85 ± 0.2% | 1600.70 ± 8.4% | 3080.83 ± 2.4% | refused | 524.77 ± 0.2% | 0.73 | 1.00 | 8.47 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 52954.12 ± 0.9% | not timed | not timed | 33628.29 ± 1.4% | 2763.78 ± 18.3% | not timed | not timed | 53134.67 ± 0.8% | | 1.00 | 1.57 | 19.16 |
| 01-literal/sherlock-casei-en | 522 | 43840.72 ± 1.1% | not timed | not timed | 9024.38 ± 0.9% | 33.83 ± 1.3% | not timed | not timed | 44040.84 ± 0.8% | | 1.00 | 4.86 | 1295.76 |
| 01-literal/sherlock-ru | 724 | 54628.08 ± 1.9% | not timed | not timed | 34386.34 ± 1.2% | 1279.61 ± 7.2% | not timed | not timed | 54894.81 ± 0.6% | | 1.00 | 1.59 | 42.69 |
| 01-literal/sherlock-casei-ru | 746 | 11994.70 ± 0.8% | not timed | not timed | 7753.90 ± 0.4% | 37.15 ± 12.6% | not timed | not timed | 11995.59 ± 0.5% | | 1.00 | 1.55 | 322.91 |
| 01-literal/sherlock-zh | 30 | 59098.39 ± 0.6% | not timed | not timed | 43163.07 ± 1.8% | 1629.86 ± 2.7% | not timed | not timed | 58972.94 ± 1.1% | | 1.00 | 1.37 | 36.26 |
| 02-literal-alternate/sherlock-en | 714 | 14098.14 ± 0.4% | not timed | not timed | 10917.78 ± 0.3% | 19.07 ± 2.5% | not timed | not timed | 14092.01 ± 0.3% | | 1.00 | 1.29 | 739.36 |
| 02-literal-alternate/sherlock-casei-en | 725 | 5070.24 ± 4.1% | not timed | not timed | 2300.91 ± 1.6% | 12.08 ± 0.4% | not timed | not timed | 5066.68 ± 3.4% | | 1.00 | 2.20 | 419.59 |
| 02-literal-alternate/sherlock-ru | 899 | 10500.41 ± 0.2% | not timed | not timed | 9710.50 ± 0.7% | 25.34 ± 1.4% | not timed | not timed | 10540.82 ± 0.8% | | 1.00 | 1.08 | 414.32 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2489.45 ± 2.5% | not timed | not timed | 1192.09 ± 0.3% | 10.49 ± 1.2% | not timed | not timed | 2486.03 ± 3.0% | | 1.00 | 2.09 | 237.41 |
| 02-literal-alternate/sherlock-zh | 207 | 19947.11 ± 0.6% | not timed | not timed | 12607.26 ± 0.6% | 35.44 ± 23.9% | not timed | not timed | 19922.51 ± 0.3% | | 1.00 | 1.58 | 562.87 |
| 03-date/ascii | 111817 | 142.84 ± 1.4% | not timed | not timed | 100.74 ± 0.6% | 0.23 ± 3.6% | not timed | not timed | 143.54 ± 1.4% | | 1.00 | 1.42 | 618.93 |
| 04-ruff-noqa/real | 84 | 504.31 ± 14.7% | not timed | not timed | 519.87 ± 0.9% | 20.81 ± 0.8% | not timed | not timed | 505.45 ± 0.8% | | 1.00 | 0.97 | 24.23 |
| 04-ruff-noqa/tweaked | 44 | 915.75 ± 0.7% | not timed | not timed | 496.90 ± 13.0% | 365.65 ± 0.6% | not timed | not timed | 916.53 ± 0.9% | | 1.00 | 1.84 | 2.50 |
| 05-lexer-veryl/single | 124800 | 4.74 ± 1.5% | not timed | not timed | 5.48 ± 1.3% | 0.25 ± 9.2% | not timed | not timed | 4.74 ± 0.7% | | 1.00 | 0.87 | 18.90 |
| 06-cloud-flare-redos/original | 107 | 454.79 ± 0.7% | not timed | not timed | 219.77 ± 4.7% | 24.10 ± 4.9% | not timed | not timed | 456.31 ± 3.3% | | 1.00 | 2.07 | 18.87 |
| 06-cloud-flare-redos/simplified-short | 102 | 443.82 ± 0.7% | not timed | not timed | 236.38 ± 2.0% | 27.00 ± 5.5% | not timed | not timed | 457.09 ± 2.1% | | 0.97 | 1.88 | 16.44 |
| 06-cloud-flare-redos/simplified-long | 10000 | 583.33 ± 0.7% | not timed | not timed | 258.82 ± 6.6% | 27.84 ± 22.5% | not timed | not timed | 583.81 ± 0.3% | | 1.00 | 2.25 | 20.95 |
| 07-unicode-character-data/parse-line | 558784 | 255.21 ± 3.1% | not timed | not timed | 203.85 ± 0.2% | 47.22 ± 3.9% | not timed | not timed | 253.95 ± 2.7% | | 1.00 | 1.25 | 5.40 |
| 08-words/all-english | 56691 | 129.19 ± 0.7% | not timed | not timed | 84.53 ± 0.7% | 12.78 ± 7.7% | not timed | not timed | 115.46 ± 2.8% | | 1.12 | 1.53 | 10.11 |
| 08-words/long-english | 839 | 617.41 ± 0.6% | not timed | not timed | 584.16 ± 0.5% | 31.86 ± 4.9% | not timed | not timed | 619.13 ± 6.8% | | 1.00 | 1.06 | 19.38 |
| 09-aws-keys/full | 0 | 1080.36 ± 0.4% | not timed | not timed | 557.03 ± 0.9% | 67.35 ± 5.3% | not timed | not timed | 1081.46 ± 0.3% | | 1.00 | 1.94 | 16.04 |
| 09-aws-keys/quick | 0 | 1218.66 ± 0.2% | not timed | not timed | 952.14 ± 0.7% | 406.83 ± 4.1% | not timed | not timed | 1216.32 ± 0.5% | | 1.00 | 1.28 | 3.00 |
| 10-bounded-repeat/letters-en | 1833 | 674.90 ± 1.1% | not timed | not timed | 554.05 ± 0.4% | 22.80 ± 1.0% | not timed | not timed | 678.84 ± 1.0% | | 0.99 | 1.22 | 29.60 |
| 10-bounded-repeat/letters-ru | 3475 | 524.75 ± 1.5% | not timed | not timed | 482.29 ± 0.6% | 25.06 ± 15.2% | not timed | not timed | 523.29 ± 1.4% | | 1.00 | 1.09 | 20.94 |
| 10-bounded-repeat/context | 53 | 109.69 ± 1.9% | not timed | not timed | 70.49 ± 1.5% | 22.47 ± 1.4% | not timed | not timed | 110.51 ± 1.9% | | 0.99 | 1.56 | 4.88 |
| 10-bounded-repeat/capitals | 11 | 642.12 ± 7.8% | not timed | not timed | 603.46 ± 0.2% | 39.88 ± 10.7% | not timed | not timed | 643.07 ± 8.1% | | 1.00 | 1.06 | 16.10 |
| 11-unstructured-to-json/extract | 600 | 74.11 ± 38.2% | not timed | not timed | 81.70 ± 0.5% | 52.09 ± 0.8% | not timed | not timed | 74.22 ± 1.0% | | 1.00 | 0.91 | 1.42 |
| 12-dictionary/single | 1 | 511.01 ± 1.2% | not timed | not timed | 479.98 ± 10.0% | 0.37 ± 6.7% | not timed | not timed | 500.18 ± 5.5% | | 1.02 | 1.06 | 1376.86 |
| 14-quadratic/1x | 100 | 27.63 ± 2.4% | not timed | not timed | 12.18 ± 8.1% | 0.98 ± 4.3% | not timed | not timed | 27.63 ± 20.5% | | 1.00 | 2.27 | 28.33 |
| 14-quadratic/2x | 200 | 24.86 ± 0.7% | not timed | not timed | 6.08 ± 0.2% | 0.54 ± 1.5% | not timed | not timed | 24.83 ± 56.5% | | 1.00 | 4.08 | 45.71 |
| 14-quadratic/10x | 1000 | 14.81 ± 26.8% | not timed | not timed | 1.22 ± 0.2% | 0.12 ± 1.5% | not timed | not timed | 14.88 ± 0.8% | | 1.00 | 12.18 | 123.96 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.27 ± 0.3% | not timed | not timed | 0.48 ± 7.4% | 0.63 ± 3.5% | not timed | not timed | 1.23 ± 10.1% | | 1.03 | 2.67 | 2.02 |
| 04-ruff-noqa/compile-real | 1 | 135.77 ± 2.3% | not timed | not timed | 17.49 ± 1.5% | 162.10 ± 5.6% | not timed | not timed | 136.13 ± 0.3% | | 1.00 | 7.76 | 0.84 |
| 05-lexer-veryl/compile-single | 1 | 16.17 ± 1.2% | not timed | not timed | 2.98 ± 0.9% | 7.68 ± 3.3% | not timed | not timed | 16.10 ± 1.3% | | 1.00 | 5.43 | 2.11 |
| 07-unicode-character-data/compile | 1 | 137.52 ± 0.9% | not timed | not timed | 30.37 ± 18.4% | 42.95 ± 1.9% | not timed | not timed | 136.80 ± 9.4% | | 1.01 | 4.53 | 3.20 |
| 09-aws-keys/compile-full | 1 | 55.54 ± 1.2% | not timed | not timed | 10.05 ± 0.9% | 27.37 ± 4.2% | not timed | not timed | 55.94 ± 0.5% | | 0.99 | 5.53 | 2.03 |
| 09-aws-keys/compile-quick | 1 | 204.91 ± 0.9% | not timed | not timed | 58.99 ± 0.9% | 152.54 ± 1.7% | not timed | not timed | 205.87 ± 1.5% | | 1.00 | 3.47 | 1.34 |
| 10-bounded-repeat/compile-context | 1 | 60.72 ± 0.8% | not timed | not timed | 14.30 ± 0.3% | 19.76 ± 1.9% | not timed | not timed | 60.36 ± 0.8% | | 1.01 | 4.24 | 3.07 |
| 10-bounded-repeat/compile-capitals | 1 | 90.25 ± 37.2% | not timed | not timed | 10.64 ± 0.6% | 28.84 ± 2.8% | not timed | not timed | 90.46 ± 1.1% | | 1.00 | 8.48 | 3.13 |
| 11-unstructured-to-json/compile | 1 | 211.06 ± 1.0% | not timed | not timed | 47.33 ± 1.8% | 77.99 ± 2.0% | not timed | not timed | 210.49 ± 1.9% | | 1.00 | 4.46 | 2.71 |
| 12-dictionary/compile-single | 1 | 0.34 ± 2.2% | not timed | not timed | 0.08 ± 2.1% | 0.11 ± 22.8% | not timed | not timed | 0.34 ± 1.5% | | 1.00 | 4.17 | 3.15 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.07 ± 3.0% | not timed | not timed | 7.17 ± 0.2% | 0.54 ± 19.0% | not timed | not timed | 7.32 ± 2.6% | | 0.97 | 0.99 | 13.18 |
| dictionary/search/english-10 | 690 | 370.07 ± 6.3% | not timed | not timed | 153.13 ± 1.9% | 0.01 ± 0.7% | not timed | not timed | 370.32 ± 6.5% | | 1.00 | 2.42 | 54090.38 |
| dictionary/search/english-15 | 15 | 510.94 ± 1.5% | not timed | not timed | 477.83 ± 0.8% | 0.37 ± 1.3% | not timed | not timed | 511.44 ± 1.4% | | 1.00 | 1.07 | 1389.17 |
| folly/awyer-inn-busted | 1 | 24104.67 ± 0.2% | not timed | not timed | 131.95 ± 0.4% | 48.27 ± 1.8% | not timed | not timed | 24110.41 ± 0.4% | | 1.00 | 182.68 | 499.32 |
| folly/literal-never-match-rare | 0 | 67484.81 ± 2.0% | not timed | not timed | 46193.32 ± 5.4% | 69057.57 ± 1.3% | not timed | not timed | 67674.99 ± 1.7% | | 1.00 | 1.46 | 0.98 |
| folly/literal-never-match-frequent | 0 | 52668.14 ± 2.3% | not timed | not timed | 45879.55 ± 26.3% | 2580.94 ± 0.3% | not timed | not timed | 53172.23 ± 1.8% | | 0.99 | 1.15 | 20.41 |
| folly/literal-never-match-tricksy | 1 | 26485.00 ± 4.3% | not timed | not timed | 6123.41 ± 28.4% | 1724.18 ± 0.5% | not timed | not timed | 26567.02 ± 4.2% | | 1.00 | 4.33 | 15.36 |
| grep/every-line | 239963 | 1447.07 ± 0.7% | not timed | not timed | 963.40 ± 1.8% | 365.03 ± 38.6% | not timed | not timed | 1452.20 ± 1.3% | | 1.00 | 1.50 | 3.96 |
| grep/long-words-ascii | 5073 | 558.50 ± 0.6% | not timed | not timed | 497.59 ± 0.8% | 51.75 ± 5.6% | not timed | not timed | 558.71 ± 0.5% | | 1.00 | 1.12 | 10.79 |
| imported/leipzig/twain | 811 | 56838.99 ± 1.3% | not timed | not timed | 42945.28 ± 2.0% | 13109.21 ± 11.4% | not timed | not timed | 56812.53 ± 1.8% | | 1.00 | 1.32 | 4.34 |
| imported/leipzig/twain-insensitive | 965 | 17042.27 ± 2.7% | not timed | not timed | 13339.45 ± 0.9% | 44.22 ± 0.9% | not timed | not timed | 16621.08 ± 2.8% | | 1.03 | 1.28 | 385.36 |
| imported/leipzig/shing | 1540 | 29636.08 ± 2.0% | not timed | not timed | 21998.23 ± 0.3% | 37.73 ± 0.9% | not timed | not timed | 29690.84 ± 0.8% | | 1.00 | 1.35 | 785.37 |
| imported/leipzig/huck-saw | 262 | 24709.66 ± 0.7% | not timed | not timed | 18700.87 ± 0.3% | 34.58 ± 2.4% | not timed | not timed | 24818.97 ± 0.6% | | 1.00 | 1.32 | 714.49 |
| imported/leipzig/word-ending-nn | 262 | 608.57 ± 18.5% | not timed | not timed | 603.12 ± 0.2% | 27.44 ± 4.1% | not timed | not timed | 609.32 ± 1.1% | | 1.00 | 1.01 | 22.18 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11356.21 ± 0.8% | not timed | not timed | 3942.48 ± 2.9% | 12.04 ± 1.2% | not timed | not timed | 11380.45 ± 14.1% | | 1.00 | 2.88 | 943.36 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 21281.47 ± 3.4% | not timed | not timed | 17535.99 ± 7.9% | 19.25 ± 0.5% | not timed | not timed | 21103.97 ± 12.5% | | 1.01 | 1.21 | 1105.42 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5461.39 ± 0.3% | not timed | not timed | 791.84 ± 1.4% | 12.21 ± 2.8% | not timed | not timed | 5470.98 ± 0.3% | | 1.00 | 6.90 | 447.40 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 17724.56 ± 1.6% | not timed | not timed | 601.73 ± 0.3% | 12.39 ± 2.8% | not timed | not timed | 17674.65 ± 1.8% | | 1.00 | 29.46 | 1430.32 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 16717.70 ± 5.6% | not timed | not timed | 602.07 ± 0.7% | 10.71 ± 1.7% | not timed | not timed | 16745.12 ± 1.7% | | 1.00 | 27.77 | 1561.21 |
| imported/leipzig/tom-river | 2 | 12768.47 ± 0.7% | not timed | not timed | 13199.70 ± 1.6% | 34.81 ± 0.4% | not timed | not timed | 12776.22 ± 1.5% | | 1.00 | 0.97 | 366.76 |
| imported/leipzig/ing | 78424 | 596.24 ± 0.7% | not timed | not timed | 557.39 ± 0.2% | 30.65 ± 4.7% | not timed | not timed | 571.91 ± 0.5% | | 1.04 | 1.07 | 19.45 |
| imported/leipzig/ing-whitespace | 55248 | 1898.35 ± 2.2% | not timed | not timed | 2149.71 ± 1.1% | 22.68 ± 3.2% | not timed | not timed | 1902.92 ± 0.9% | | 1.00 | 0.88 | 83.69 |
| imported/leipzig/awyer-inn | 209 | 10904.51 ± 1.1% | not timed | not timed | 13692.61 ± 1.8% | 25.01 ± 2.9% | not timed | not timed | 10888.80 ± 1.0% | | 1.00 | 0.80 | 435.97 |
| imported/leipzig/quotes-bounded | 8886 | 2310.34 ± 0.1% | not timed | not timed | 3274.56 ± 0.1% | 40.93 ± 1.2% | not timed | not timed | 2312.42 ± 0.2% | | 1.00 | 0.71 | 56.45 |
| imported/leipzig/non-ascii-alternate | 2 | 40115.38 ± 1.7% | not timed | not timed | 19532.94 ± 0.4% | 56.79 ± 3.6% | not timed | not timed | 40254.72 ± 0.7% | | 1.00 | 2.05 | 706.43 |
| imported/leipzig/math-symbols | 69 | 2429.92 ± 0.1% | not timed | not timed | 603.31 ± 0.2% | 39.22 ± 4.8% | not timed | not timed | 2426.99 ± 1.0% | | 1.00 | 4.03 | 61.96 |
| imported/leipzig/bounded-strings-ending-z | 0 | 609.07 ± 0.9% | not timed | not timed | 603.89 ± 0.2% | 25.82 ± 1.2% | not timed | not timed | 609.21 ± 0.7% | | 1.00 | 1.01 | 23.59 |
| imported/lh3lh3-reb/uri | 17549 | 981.89 ± 0.8% | not timed | not timed | 1126.55 ± 14.8% | 25.29 ± 3.2% | not timed | not timed | 982.82 ± 1.4% | | 1.00 | 0.87 | 38.83 |
| imported/lh3lh3-reb/email | 15057 | 1508.87 ± 0.7% | not timed | not timed | 1133.16 ± 1.0% | 24.17 ± 2.2% | not timed | not timed | 1498.43 ± 7.7% | | 1.01 | 1.33 | 62.44 |
| imported/lh3lh3-reb/date | 668 | 1200.39 ± 11.1% | not timed | not timed | 1019.84 ± 0.3% | 48.30 ± 6.1% | not timed | not timed | 1200.31 ± 0.2% | | 1.00 | 1.18 | 24.85 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 760.25 ± 0.9% | not timed | not timed | 441.09 ± 0.8% | 13.58 ± 1.8% | not timed | not timed | 760.24 ± 1.5% | | 1.00 | 1.72 | 56.00 |
| imported/mariomka/email | 92 | 39565.59 ± 1.4% | not timed | not timed | 59616.72 ± 0.8% | 35.81 ± 0.5% | not timed | not timed | 39631.73 ± 1.8% | | 1.00 | 0.66 | 1105.02 |
| imported/mariomka/uri | 5301 | 6493.52 ± 6.6% | not timed | not timed | 7891.29 ± 27.3% | 35.53 ± 0.7% | not timed | not timed | 6514.38 ± 0.7% | | 1.00 | 0.82 | 182.76 |
| imported/mariomka/ip | 5 | 2543.12 ± 2.3% | not timed | not timed | 2320.08 ± 6.4% | 22.89 ± 7.7% | not timed | not timed | 2547.10 ± 3.0% | | 1.00 | 1.10 | 111.09 |
| imported/rsc/no-exponential | 0 | 873.63 ± 1.6% | not timed | not timed | 405.34 ± 0.6% | 18.93 ± 0.4% | not timed | not timed | 871.71 ± 2.6% | | 1.00 | 2.16 | 46.15 |
| imported/rsc/literal | 1 | 2645.22 ± 54.4% | not timed | not timed | 2202.17 ± 1.1% | 234.39 ± 16.2% | not timed | not timed | 2680.80 ± 2.5% | | 0.99 | 1.20 | 11.29 |
| imported/rsc/not-literal | 2 | 1068.30 ± 5.7% | not timed | not timed | 806.22 ± 0.4% | 42.95 ± 39.4% | not timed | not timed | 1064.33 ± 5.3% | | 1.00 | 1.33 | 24.87 |
| imported/rsc/match-class | 1 | 2044.48 ± 5.3% | not timed | not timed | 1798.31 ± 4.4% | 52.23 ± 10.2% | not timed | not timed | 1958.53 ± 2.7% | | 1.04 | 1.14 | 39.14 |
| imported/rsc/match-class-in-range | 1 | 2000.44 ± 0.4% | not timed | not timed | 3363.34 ± 0.6% | 52.98 ± 9.6% | not timed | not timed | 2008.15 ± 1.1% | | 1.00 | 0.59 | 37.75 |
| imported/rsc/match-class-unicode | 1 | 571.26 ± 0.9% | not timed | not timed | 522.17 ± 0.2% | 82.48 ± 0.3% | not timed | not timed | 570.09 ± 0.3% | | 1.00 | 1.09 | 6.93 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1532.48 ± 1.8% | not timed | not timed | 1143.93 ± 1.0% | 343.25 ± 2.4% | not timed | not timed | 1533.03 ± 1.4% | | 1.00 | 1.34 | 4.46 |
| imported/rsc/anchored-literal-long-non-match | 0 | 22882.65 ± 7.7% | not timed | not timed | 17022.57 ± 17.0% | 5145.63 ± 12.3% | not timed | not timed | 22962.92 ± 7.1% | | 1.00 | 1.34 | 4.45 |
| imported/rsc/anchored-literal-short-match | 4 | 793.67 ± 3.6% | not timed | not timed | 565.74 ± 1.0% | 108.47 ± 5.4% | not timed | not timed | 811.75 ± 7.6% | | 0.98 | 1.40 | 7.32 |
| imported/rsc/anchored-literal-long-match | 4 | 12045.13 ± 2.4% | not timed | not timed | 8478.26 ± 0.5% | 1643.86 ± 4.9% | not timed | not timed | 12161.66 ± 2.7% | | 0.99 | 1.42 | 7.33 |
| imported/rsc/one-pass-short | 17 | 529.58 ± 3.2% | not timed | not timed | 259.28 ± 3.7% | 38.40 ± 13.7% | not timed | not timed | 530.85 ± 8.1% | | 1.00 | 2.04 | 13.79 |
| imported/rsc/one-pass-short-not | 17 | 328.96 ± 2.1% | not timed | not timed | 271.64 ± 0.8% | 34.28 ± 8.9% | not timed | not timed | 313.11 ± 3.5% | | 1.05 | 1.21 | 9.60 |
| imported/rsc/one-pass-long-prefix | 26 | 450.67 ± 6.4% | not timed | not timed | 322.63 ± 0.9% | 123.97 ± 11.2% | not timed | not timed | 442.73 ± 1.9% | | 1.02 | 1.40 | 3.64 |
| imported/rsc/one-pass-long-prefix-not | 26 | 453.42 ± 2.0% | not timed | not timed | 321.94 ± 0.7% | 83.70 ± 10.8% | not timed | not timed | 452.71 ± 2.6% | | 1.00 | 1.41 | 5.42 |
| imported/rsc/long-needle1 | 31 | 68659.73 ± 0.8% | not timed | not timed | 45839.49 ± 0.0% | 4.19 ± 3.7% | not timed | not timed | 68799.92 ± 0.4% | | 1.00 | 1.50 | 16368.79 |
| imported/rsc/long-needle2 | 31 | 68356.08 ± 6.2% | not timed | not timed | 227.03 ± 24.3% | 4.20 ± 2.2% | not timed | not timed | 68702.13 ± 0.4% | | 0.99 | 301.09 | 16282.50 |
| imported/rsc/easy0-32 | 26 | 1851.75 ± 12.7% | not timed | not timed | 1913.81 ± 16.6% | 155.92 ± 15.4% | not timed | not timed | 1863.93 ± 13.7% | | 0.99 | 0.97 | 11.88 |
| imported/rsc/easy0-1k | 26 | 21822.30 ± 2.8% | not timed | not timed | 20654.23 ± 7.2% | 2576.81 ± 12.5% | not timed | not timed | 21844.37 ± 20.1% | | 1.00 | 1.06 | 8.47 |
| imported/rsc/easy0-32k | 26 | 65678.90 ± 0.3% | not timed | not timed | 43778.24 ± 13.4% | 26418.30 ± 25.5% | not timed | not timed | 65361.47 ± 16.6% | | 1.00 | 1.50 | 2.49 |
| imported/rsc/easy0-1mb | 26 | 71892.61 ± 0.5% | not timed | not timed | 45508.91 ± 5.4% | 67048.75 ± 1.2% | not timed | not timed | 71799.52 ± 1.0% | | 1.00 | 1.58 | 1.07 |
| imported/rsc/easy1-32 | 19 | 905.95 ± 22.5% | not timed | not timed | 762.86 ± 0.7% | 152.35 ± 8.9% | not timed | not timed | 922.33 ± 2.2% | | 0.98 | 1.19 | 5.95 |
| imported/rsc/easy1-1k | 19 | 18339.55 ± 2.5% | not timed | not timed | 15427.14 ± 0.6% | 2606.07 ± 13.8% | not timed | not timed | 18837.07 ± 0.4% | | 0.97 | 1.19 | 7.04 |
| imported/rsc/easy1-32k | 19 | 587965.98 ± 2.3% | not timed | not timed | 480544.69 ± 0.6% | 29055.80 ± 48.2% | not timed | not timed | 592730.28 ± 0.5% | | 0.99 | 1.22 | 20.24 |
| imported/rsc/easy1-1mb | 19 | 18746267.72 ± 1.0% | not timed | not timed | 15699371.64 ± 1.2% | 68876.24 ± 0.5% | not timed | not timed | 18991076.60 ± 0.6% | | 0.99 | 1.19 | 272.17 |
| imported/rsc/medium-32 | 27 | 848.69 ± 6.3% | not timed | not timed | 742.94 ± 0.3% | 83.30 ± 11.2% | not timed | not timed | 855.66 ± 7.4% | | 0.99 | 1.14 | 10.19 |
| imported/rsc/medium-1k | 27 | 15271.70 ± 0.7% | not timed | not timed | 13210.08 ± 0.3% | 83.01 ± 1.6% | not timed | not timed | 15292.44 ± 0.2% | | 1.00 | 1.16 | 183.96 |
| imported/rsc/medium-32k | 27 | 476467.12 ± 1.7% | not timed | not timed | 406941.68 ± 0.6% | 54.11 ± 1.5% | not timed | not timed | 477194.80 ± 0.3% | | 1.00 | 1.17 | 8805.85 |
| imported/rsc/medium-1mb | 27 | 15232489.80 ± 0.6% | not timed | not timed | 13217914.32 ± 0.5% | 54.19 ± 0.8% | not timed | not timed | 15269885.73 ± 9.0% | | 1.00 | 1.15 | 281098.30 |
| imported/rsc/hard-32 | 58 | 451.94 ± 1.7% | not timed | not timed | 389.47 ± 1.0% | 53.15 ± 7.8% | not timed | not timed | 450.78 ± 0.5% | | 1.00 | 1.16 | 8.50 |
| imported/rsc/hard-1k | 27 | 14753.07 ± 0.6% | not timed | not timed | 13064.23 ± 0.6% | 44.88 ± 0.3% | not timed | not timed | 14768.29 ± 1.5% | | 1.00 | 1.13 | 328.75 |
| imported/rsc/hard-32k | 27 | 460863.31 ± 0.7% | not timed | not timed | 409119.55 ± 7.2% | 32.89 ± 10.5% | not timed | not timed | 462816.11 ± 7.7% | | 1.00 | 1.13 | 14011.08 |
| imported/rsc/hard-1mb | 51 | 8949927.22 ± 0.6% | not timed | not timed | 7833828.54 ± 0.3% | 33.06 ± 1.3% | not timed | not timed | 8944067.95 ± 0.5% | | 1.00 | 1.14 | 270709.61 |
| imported/rsc/reallyhard0-32 | 58 | 285.68 ± 2.1% | not timed | not timed | 244.87 ± 4.7% | 52.82 ± 8.0% | not timed | not timed | 280.59 ± 11.1% | | 1.02 | 1.17 | 5.41 |
| imported/rsc/reallyhard0-1k | 27 | 589.96 ± 0.4% | not timed | not timed | 577.11 ± 1.4% | 44.90 ± 0.4% | not timed | not timed | 589.95 ± 0.3% | | 1.00 | 1.02 | 13.14 |
| imported/rsc/reallyhard0-32k | 27 | 608.20 ± 0.4% | not timed | not timed | 602.83 ± 0.7% | 32.80 ± 0.1% | not timed | not timed | 607.91 ± 0.2% | | 1.00 | 1.01 | 18.54 |
| imported/rsc/reallyhard0-1mb | 51 | 609.15 ± 0.6% | not timed | not timed | 604.13 ± 0.4% | 32.74 ± 11.4% | not timed | not timed | 609.65 ± 7.5% | | 1.00 | 1.01 | 18.60 |
| imported/rsc/reallyreallyhard0-32 | 47 | 333.17 ± 2.7% | not timed | not timed | 209.80 ± 1.1% | 66.94 ± 13.5% | not timed | not timed | 340.15 ± 1.7% | | 0.98 | 1.59 | 4.98 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7866.84 ± 0.5% | not timed | not timed | 7736.77 ± 0.9% | 36.91 ± 1.3% | not timed | not timed | 7860.38 ± 1.5% | | 1.00 | 1.02 | 213.14 |
| imported/rsc/reallyreallyhard0-32k | 16 | 52369.22 ± 10.9% | not timed | not timed | 36718.22 ± 0.3% | 26.80 ± 9.1% | not timed | not timed | 52151.92 ± 0.6% | | 1.00 | 1.43 | 1954.42 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 65717.96 ± 0.5% | not timed | not timed | 45577.23 ± 0.5% | 26.94 ± 1.0% | not timed | not timed | 65780.34 ± 0.2% | | 1.00 | 1.44 | 2439.86 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 327.08 ± 5.4% | not timed | not timed | 217.09 ± 0.2% | 65.90 ± 8.7% | not timed | not timed | 328.63 ± 5.2% | | 1.00 | 1.51 | 4.96 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6277.34 ± 0.8% | not timed | not timed | 7515.37 ± 0.3% | 36.85 ± 0.8% | not timed | not timed | 6274.37 ± 3.3% | | 1.00 | 0.84 | 170.34 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 47302.47 ± 0.5% | not timed | not timed | 36990.68 ± 0.4% | 27.05 ± 0.2% | not timed | not timed | 47101.77 ± 0.5% | | 1.00 | 1.28 | 1748.61 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 63934.04 ± 0.2% | not timed | not timed | 45396.86 ± 0.1% | 27.10 ± 1.0% | not timed | not timed | 63983.83 ± 1.1% | | 1.00 | 1.41 | 2358.99 |
| imported/sherlock/name-sherlock | 776 | 51992.64 ± 11.7% | not timed | not timed | 39800.82 ± 0.9% | 12101.81 ± 26.5% | not timed | not timed | 51995.24 ± 8.5% | | 1.00 | 1.31 | 4.30 |
| imported/sherlock/name-holmes | 2766 | 29479.51 ± 3.2% | not timed | not timed | 30078.50 ± 0.3% | 3851.23 ± 5.4% | not timed | not timed | 29952.41 ± 4.7% | | 0.98 | 0.98 | 7.65 |
| imported/sherlock/name-sherlock-holmes | 1365 | 53190.44 ± 10.4% | not timed | not timed | 39898.65 ± 2.7% | 10430.56 ± 16.6% | not timed | not timed | 53213.65 ± 2.0% | | 1.00 | 1.33 | 5.10 |
| imported/sherlock/name-sherlock-casei | 816 | 47117.09 ± 1.3% | not timed | not timed | 11528.19 ± 0.3% | 33.56 ± 2.0% | not timed | not timed | 47158.92 ± 0.4% | | 1.00 | 4.09 | 1403.86 |
| imported/sherlock/name-holmes-casei | 2802 | 23580.85 ± 1.0% | not timed | not timed | 7621.13 ± 0.3% | 44.57 ± 1.8% | not timed | not timed | 23636.74 ± 0.4% | | 1.00 | 3.09 | 529.02 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 37742.44 ± 0.2% | not timed | not timed | 11205.73 ± 9.8% | 33.68 ± 1.7% | not timed | not timed | 37783.00 ± 10.6% | | 1.00 | 3.37 | 1120.47 |
| imported/sherlock/name-whitespace | 1461 | 28004.02 ± 1.2% | not timed | not timed | 27849.59 ± 1.0% | 7998.39 ± 20.7% | not timed | not timed | 28162.98 ± 2.3% | | 0.99 | 1.01 | 3.50 |
| imported/sherlock/name-alt1 | 1142 | 28997.28 ± 0.7% | not timed | not timed | 29659.67 ± 1.8% | 5557.51 ± 30.7% | not timed | not timed | 29030.01 ± 1.6% | | 1.00 | 0.98 | 5.22 |
| imported/sherlock/name-alt2 | 3542 | 17778.64 ± 0.5% | not timed | not timed | 10090.14 ± 0.2% | 35.98 ± 1.5% | not timed | not timed | 17770.22 ± 0.3% | | 1.00 | 1.76 | 494.06 |
| imported/sherlock/name-alt3 | 4507 | 11779.07 ± 0.1% | not timed | not timed | 9211.95 ± 0.9% | 11.29 ± 0.7% | not timed | not timed | 11786.89 ± 0.2% | | 1.00 | 1.28 | 1043.33 |
| imported/sherlock/name-alt3-casei | 4593 | 3530.79 ± 3.6% | not timed | not timed | 1308.17 ± 1.5% | 7.51 ± 1.0% | not timed | not timed | 3537.03 ± 4.3% | | 1.00 | 2.70 | 470.24 |
| imported/sherlock/name-alt4 | 3686 | 9915.23 ± 1.5% | not timed | not timed | 8107.32 ± 0.5% | 35.63 ± 4.2% | not timed | not timed | 9932.88 ± 0.2% | | 1.00 | 1.22 | 278.26 |
| imported/sherlock/name-alt4-casei | 4254 | 5430.44 ± 3.5% | not timed | not timed | 4454.04 ± 1.2% | 20.80 ± 0.6% | not timed | not timed | 5468.84 ± 5.7% | | 0.99 | 1.22 | 261.03 |
| imported/sherlock/name-alt5 | 4028 | 14847.57 ± 1.0% | not timed | not timed | 9697.19 ± 0.5% | 24.76 ± 0.5% | not timed | not timed | 14881.46 ± 0.2% | | 1.00 | 1.53 | 599.71 |
| imported/sherlock/name-alt5-casei | 4104 | 6932.58 ± 1.0% | not timed | not timed | 2993.89 ± 0.3% | 15.36 ± 1.2% | not timed | not timed | 6953.09 ± 0.6% | | 1.00 | 2.32 | 451.42 |
| imported/sherlock/no-match-uncommon | 0 | 68471.68 ± 1.0% | not timed | not timed | 57454.75 ± 1.3% | 57495.36 ± 1.1% | not timed | not timed | 68617.58 ± 0.4% | | 1.00 | 1.19 | 1.19 |
| imported/sherlock/no-match-common | 0 | 67060.24 ± 0.1% | not timed | not timed | 57586.44 ± 8.9% | 2135.69 ± 1.7% | not timed | not timed | 67038.68 ± 0.5% | | 1.00 | 1.16 | 31.40 |
| imported/sherlock/no-match-really-common | 0 | 51570.76 ± 28.7% | not timed | not timed | 49441.94 ± 0.3% | 2136.93 ± 3.5% | not timed | not timed | 52194.34 ± 14.7% | | 0.99 | 1.04 | 24.13 |
| imported/sherlock/the-lower | 21654 | 3306.59 ± 2.2% | not timed | not timed | 4490.95 ± 10.2% | 274.11 ± 18.3% | not timed | not timed | 3325.38 ± 1.8% | | 0.99 | 0.74 | 12.06 |
| imported/sherlock/the-upper | 2223 | 22190.67 ± 1.8% | not timed | not timed | 28789.99 ± 0.7% | 3048.31 ± 19.4% | not timed | not timed | 22414.35 ± 0.6% | | 0.99 | 0.77 | 7.28 |
| imported/sherlock/the-casei | 23961 | 2997.08 ± 6.8% | not timed | not timed | 1346.45 ± 0.6% | 39.04 ± 42.4% | not timed | not timed | 3002.05 ± 0.5% | | 1.00 | 2.23 | 76.77 |
| imported/sherlock/everything-greedy | 581881 | 290.77 ± 10.6% | not timed | not timed | 172.67 ± 5.9% | 29.04 ± 29.6% | not timed | not timed | 290.83 ± 0.9% | | 1.00 | 1.68 | 10.01 |
| imported/sherlock/everything-greedy-nl | 594933 | 510.73 ± 0.2% | not timed | not timed | 224.98 ± 19.0% | 34.43 ± 1.7% | not timed | not timed | 510.67 ± 0.1% | | 1.00 | 2.27 | 14.83 |
| imported/sherlock/letters | 447175 | 58.33 ± 9.2% | not timed | not timed | 34.02 ± 0.4% | 6.44 ± 22.8% | not timed | not timed | 63.13 ± 10.0% | | 0.92 | 1.71 | 9.06 |
| imported/sherlock/letters-upper | 14180 | 445.20 ± 5.9% | not timed | not timed | 365.34 ± 15.7% | 30.92 ± 13.9% | not timed | not timed | 443.83 ± 9.3% | | 1.00 | 1.22 | 14.40 |
| imported/sherlock/letters-lower | 432995 | 64.04 ± 1.2% | not timed | not timed | 33.79 ± 0.6% | 7.57 ± 55.3% | not timed | not timed | 64.10 ± 2.0% | | 1.00 | 1.90 | 8.46 |
| imported/sherlock/words | 447639 | 121.71 ± 0.6% | not timed | not timed | 83.61 ± 13.5% | 15.07 ± 5.0% | not timed | not timed | 120.61 ± 4.3% | | 1.01 | 1.46 | 8.08 |
| imported/sherlock/before-holmes | 4073 | 13633.95 ± 0.4% | not timed | not timed | 13210.59 ± 1.9% | 25.78 ± 0.4% | not timed | not timed | 13627.16 ± 4.9% | | 1.00 | 1.03 | 528.87 |
| imported/sherlock/before-after-holmes | 2593 | 13116.14 ± 1.1% | not timed | not timed | 14965.83 ± 0.4% | 25.80 ± 0.3% | not timed | not timed | 13124.45 ± 0.9% | | 1.00 | 0.88 | 508.42 |
| imported/sherlock/holmes-cochar-watson | 150 | 10028.99 ± 0.4% | not timed | not timed | 7722.16 ± 0.9% | 35.11 ± 0.7% | not timed | not timed | 10048.14 ± 0.7% | | 1.00 | 1.30 | 285.64 |
| imported/sherlock/holmes-coword-watson | 14309 | 1268.64 ± 0.4% | not timed | not timed | 1232.33 ± 0.1% | 7.22 ± 1.4% | not timed | not timed | 1265.61 ± 2.4% | | 1.00 | 1.03 | 175.68 |
| imported/sherlock/quotes | 14437 | 1506.13 ± 4.6% | not timed | not timed | 2242.24 ± 4.4% | 37.12 ± 0.5% | not timed | not timed | 1533.78 ± 2.8% | | 0.98 | 0.67 | 40.58 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 35297.33 ± 0.2% | not timed | not timed | 30987.88 ± 0.5% | 40.59 ± 1.7% | not timed | not timed | 35145.89 ± 0.5% | | 1.00 | 1.14 | 869.68 |
| imported/sherlock/word-ending-n | 35297 | 470.93 ± 0.7% | not timed | not timed | 404.72 ± 0.3% | 25.94 ± 22.9% | not timed | not timed | 469.40 ± 0.6% | | 1.00 | 1.16 | 18.15 |
| imported/sherlock/repeated-class-negation | 2130 | 16705.71 ± 1.2% | not timed | not timed | 16372.69 ± 0.3% | 12.45 ± 0.8% | not timed | not timed | 16650.65 ± 0.4% | | 1.00 | 1.02 | 1341.35 |
| imported/sherlock/ing-suffix | 20547 | 569.60 ± 0.5% | not timed | not timed | 513.56 ± 0.2% | 30.89 ± 1.6% | not timed | not timed | 544.36 ± 0.6% | | 1.05 | 1.11 | 18.44 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1712.06 ± 1.8% | not timed | not timed | 2875.47 ± 1.3% | 22.90 ± 21.2% | not timed | not timed | 1729.71 ± 1.5% | | 0.99 | 0.60 | 74.77 |
| opt/accelerate/whole-line | 239963 | 500.67 ± 0.3% | not timed | not timed | 413.65 ± 0.5% | 92.16 ± 17.7% | not timed | not timed | 448.31 ± 2.7% | | 1.12 | 1.21 | 5.43 |
| opt/accelerate/non-dna | 16745 | 436.06 ± 2.5% | not timed | not timed | 438.56 ± 3.4% | 27.63 ± 16.2% | not timed | not timed | 416.94 ± 0.4% | | 1.05 | 0.99 | 15.78 |
| opt/backtrack/words-english | 40536 | 136.74 ± 1.8% | not timed | not timed | 108.54 ± 1.8% | 21.09 ± 6.9% | not timed | not timed | 136.70 ± 2.0% | | 1.00 | 1.26 | 6.48 |
| opt/fixed-length/too-small-ascii | 0 | 1291.91 ± 1.0% | not timed | not timed | 708.78 ± 1.3% | 123.15 ± 2.5% | not timed | not timed | 1289.75 ± 0.8% | | 1.00 | 1.82 | 10.49 |
| opt/fixed-length/too-big-ascii | 0 | 11174.08 ± 6.0% | not timed | not timed | 6342.01 ± 0.5% | 146.07 ± 0.8% | not timed | not timed | 11199.09 ± 3.1% | | 1.00 | 1.76 | 76.50 |
| opt/fixed-length/go33484-1 | 0 | 2154329.04 ± 0.4% | not timed | not timed | 1219969.92 ± 0.9% | 89756.31 ± 1.6% | not timed | not timed | 2153571.72 ± 0.3% | | 1.00 | 1.77 | 24.00 |
| opt/fixed-length/go33484-2 | 0 | 2153734.42 ± 0.8% | not timed | not timed | 1219275.43 ± 0.6% | 29888.67 ± 0.8% | not timed | not timed | 2151708.02 ± 0.3% | | 1.00 | 1.77 | 72.06 |
| opt/fixed-length/go33484-3 | 0 | 215201.84 ± 1.0% | not timed | not timed | 121952.25 ± 0.4% | 890.47 ± 0.4% | not timed | not timed | 215140.21 ± 2.1% | | 1.00 | 1.76 | 241.67 |
| opt/literal-alt/one-pattern | 1 | 605.70 ± 2.5% | not timed | not timed | 559.73 ± 0.4% | 0.38 ± 1.6% | not timed | not timed | 603.24 ± 2.2% | | 1.00 | 1.08 | 1589.16 |
| opt/onepass/fn-predicate | 916 | 434.58 ± 1.0% | not timed | not timed | 362.05 ± 1.2% | 212.42 ± 14.0% | not timed | not timed | 435.22 ± 0.8% | | 1.00 | 1.20 | 2.05 |
| opt/onepass/first-three-words-english | 35128 | 173.76 ± 2.1% | not timed | not timed | 231.06 ± 1.7% | 82.52 ± 11.2% | not timed | not timed | 174.43 ± 2.3% | | 1.00 | 0.75 | 2.11 |
| opt/prefilter/literal-english | 1 | 66793.18 ± 0.9% | not timed | not timed | 46502.04 ± 1.1% | 26717.32 ± 0.6% | not timed | not timed | 66830.93 ± 0.4% | | 1.00 | 1.44 | 2.50 |
| opt/prefilter/literal-casei-english | 1 | 49089.97 ± 0.8% | not timed | not timed | 14281.33 ± 9.9% | 30.79 ± 28.3% | not timed | not timed | 49172.97 ± 19.2% | | 1.00 | 3.44 | 1594.49 |
| opt/prefilter/literal-russian | 1 | 68925.86 ± 1.0% | not timed | not timed | 46437.25 ± 1.7% | 1804.63 ± 2.1% | not timed | not timed | 68955.58 ± 0.5% | | 1.00 | 1.48 | 38.19 |
| opt/prefilter/literal-casei-russian | 1 | 26131.41 ± 0.2% | not timed | not timed | 10990.43 ± 0.4% | 36.31 ± 0.8% | not timed | not timed | 26108.56 ± 1.7% | | 1.00 | 2.38 | 719.65 |
| opt/prefilter/rust-functions | 948 | 14350.10 ± 14.3% | not timed | not timed | 12851.75 ± 19.7% | 1720.79 ± 4.9% | not timed | not timed | 14535.65 ± 1.3% | | 0.99 | 1.12 | 8.34 |
| opt/reverse-anchored/word-end | 1 | 35853207.50 ± 1.4% | not timed | not timed | 25642256.76 ± 6.0% | 48.50 ± 1.5% | not timed | not timed | 35753160.83 ± 0.3% | | 1.00 | 1.40 | 739274.04 |
| opt/reverse-inner/holmes | 2593 | 13125.06 ± 0.7% | not timed | not timed | 15039.41 ± 0.2% | 20.61 ± 1.7% | not timed | not timed | 13135.51 ± 0.4% | | 1.00 | 0.87 | 636.77 |
| opt/reverse-inner/email | 47 | 82377.78 ± 4.5% | not timed | not timed | 91998.26 ± 4.0% | 28.56 ± 4.1% | not timed | not timed | 82592.37 ± 11.6% | | 1.00 | 0.90 | 2884.25 |
| opt/reverse-inner/factored-prefix | 3542 | 598.53 ± 11.0% | not timed | not timed | 585.89 ± 1.0% | 11.86 ± 16.1% | not timed | not timed | 595.86 ± 1.9% | | 1.00 | 1.02 | 50.49 |
| opt/reverse-inner/no-quadratic-backward | 0 | 23248.59 ± 1.6% | not timed | not timed | 603.84 ± 0.3% | 86.26 ± 0.4% | not timed | not timed | 23209.50 ± 5.1% | | 1.00 | 38.50 | 269.52 |
| opt/reverse-inner/no-quadratic-forward | 0 | 708.56 ± 1.9% | not timed | not timed | 279.30 ± 0.8% | 26.87 ± 1.2% | not timed | not timed | 708.52 ± 2.1% | | 1.00 | 2.54 | 26.37 |
| opt/reverse-suffix/holmes | 4073 | 13630.27 ± 0.5% | not timed | not timed | 13191.21 ± 0.1% | 20.79 ± 4.9% | not timed | not timed | 13654.19 ± 0.7% | | 1.00 | 1.03 | 655.64 |
| opt/reverse-suffix/no-quadratic | 0 | 23240.90 ± 0.8% | not timed | not timed | 604.08 ± 0.2% | 86.10 ± 1.4% | not timed | not timed | 23260.47 ± 0.4% | | 1.00 | 38.47 | 269.94 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 182.76 ± 14.9% | not timed | not timed | 177.40 ± 0.7% | 16.88 ± 35.1% | not timed | not timed | 178.25 ± 1.9% | | 1.03 | 1.03 | 10.83 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 182.46 ± 3.3% | not timed | not timed | 176.16 ± 15.0% | 16.58 ± 17.8% | not timed | not timed | 175.20 ± 18.9% | | 1.04 | 1.04 | 11.01 |
| reported/i1095-word-repetition/unicode-search | 512 | 144.57 ± 31.5% | not timed | not timed | 0.48 ± 0.6% | 120.23 ± 8.5% | not timed | not timed | 147.91 ± 31.8% | | 0.98 | 302.18 | 1.20 |
| reported/i1095-word-repetition/ascii-search | 256 | 303.38 ± 0.4% | not timed | not timed | 279.71 ± 0.6% | 109.47 ± 0.5% | not timed | not timed | 301.01 ± 0.2% | | 1.01 | 1.08 | 2.77 |
| reported/i13-subset-regex/original-ascii | 4094 | 11357.47 ± 0.6% | not timed | not timed | 3912.85 ± 1.1% | 12.22 ± 0.2% | not timed | not timed | 11276.34 ± 1.0% | | 1.01 | 2.90 | 929.71 |
| reported/i13-subset-regex/original-unicode | 4094 | 11306.85 ± 0.6% | not timed | not timed | 209.63 ± 1.5% | 12.15 ± 1.8% | not timed | not timed | 11305.32 ± 1.4% | | 1.00 | 53.94 | 930.81 |
| reported/i13-subset-regex/big-ascii | 1955 | 10671.58 ± 0.3% | not timed | not timed | 53.71 ± 1.9% | 10.50 ± 2.0% | not timed | not timed | 10641.13 ± 16.6% | | 1.00 | 198.71 | 1016.49 |
| reported/i13-subset-regex/big-unicode | 1955 | 10600.55 ± 0.9% | not timed | not timed | 9.66 ± 55.0% | 10.52 ± 0.7% | not timed | not timed | 10634.15 ± 1.7% | | 1.00 | 1097.87 | 1008.09 |
| reported/i13-subset-regex/huge-ascii | 55 | 9829.29 ± 1.8% | not timed | not timed | 8.97 ± 0.8% | 9.54 ± 1.3% | not timed | not timed | 9860.36 ± 10.6% | | 1.00 | 1095.55 | 1030.49 |
| reported/i13-subset-regex/huge-unicode | 55 | 9741.01 ± 2.2% | not timed | not timed | 8.81 ± 0.8% | 9.53 ± 1.5% | not timed | not timed | 9773.22 ± 2.3% | | 1.00 | 1105.87 | 1022.28 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.51 ± 0.9% | not timed | not timed | 8.99 ± 0.3% | 9.49 ± 1.2% | not timed | not timed | 7.37 ± 1.0% | | 1.02 | 0.84 | 0.79 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.32 ± 1.8% | not timed | not timed | 8.88 ± 1.3% | 9.52 ± 1.2% | not timed | not timed | 7.31 ± 0.6% | | 1.00 | 0.82 | 0.77 |
| reported/i787-keywords/ascii | 5674 | 551.51 ± 1.1% | not timed | not timed | 171.63 ± 1.2% | 6.74 ± 1.6% | not timed | not timed | 549.81 ± 8.5% | | 1.00 | 3.21 | 81.87 |
| reported/i787-keywords/opt-ascii | 5674 | 545.87 ± 14.4% | not timed | not timed | 271.08 ± 11.9% | 12.04 ± 16.4% | not timed | not timed | 542.87 ± 3.8% | | 1.01 | 2.01 | 45.33 |
| slow/quadratic-regex-1x | 100 | 7.93 ± 0.5% | not timed | not timed | 5.90 ± 1.2% | 0.05 ± 0.3% | not timed | not timed | 7.91 ± 0.8% | | 1.00 | 1.34 | 161.66 |
| slow/quadratic-regex-2x | 199 | 3.64 ± 0.6% | not timed | not timed | 3.04 ± 0.1% | 0.01 ± 0.1% | not timed | not timed | 3.64 ± 0.9% | | 1.00 | 1.20 | 275.18 |
| slow/quadratic-haystack-1x | 100 | 27.61 ± 1.8% | not timed | not timed | 12.15 ± 0.9% | 0.99 ± 12.5% | not timed | not timed | 27.64 ± 1.5% | | 1.00 | 2.27 | 27.85 |
| slow/quadratic-haystack-2x | 200 | 24.84 ± 8.9% | not timed | not timed | 6.12 ± 0.3% | 0.56 ± 20.4% | not timed | not timed | 24.81 ± 6.3% | | 1.00 | 4.06 | 44.02 |
| unicode/codepoints/any-one | 1112064 | 320.66 ± 0.8% | not timed | not timed | 234.93 ± 1.9% | 21.18 ± 42.7% | not timed | not timed | 321.37 ± 2.3% | | 1.00 | 1.36 | 15.14 |
| unicode/codepoints/any-all | 4382592 | 285.64 ± 0.2% | not timed | not timed | 262.89 ± 0.8% | 124.52 ± 2.5% | not timed | not timed | 285.89 ± 1.5% | | 1.00 | 1.09 | 2.29 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.92 ± 0.5% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 609.38 ± 0.3% | not timed | not timed | 603.54 ± 0.1% | 153.59 ± 0.5% | not timed | not timed | 609.70 ± 0.3% | | 1.00 | 1.01 | 3.97 |
| unicode/overlapping-words/ascii | 6156 | 40.94 ± 9.1% | not timed | not timed | 43.44 ± 0.8% | 4.39 ± 6.6% | not timed | not timed | 41.15 ± 1.2% | | 0.99 | 0.94 | 9.32 |
| unicode/overlapping-words/english | 6156 | 17.73 ± 1.0% | not timed | not timed | 3.56 ± 0.4% | 2.91 ± 5.0% | not timed | not timed | 17.78 ± 14.5% | | 1.00 | 4.99 | 6.09 |
| unicode/overlapping-words/russian | 5710 | 8.49 ± 2.7% | not timed | not timed | 3.56 ± 0.2% | 7.24 ± 12.3% | not timed | not timed | 8.27 ± 2.0% | | 1.03 | 2.39 | 1.17 |
| unicode/word/boundary-any-english | 450561 | 131.72 ± 13.8% | not timed | not timed | 82.93 ± 0.2% | 13.94 ± 17.5% | not timed | not timed | 132.42 ± 2.9% | | 0.99 | 1.59 | 9.45 |
| unicode/word/boundary-long-english | 3466 | 611.65 ± 5.6% | not timed | not timed | 591.93 ± 11.3% | 35.29 ± 1.1% | not timed | not timed | 610.94 ± 0.9% | | 1.00 | 1.03 | 17.33 |
| unicode/word/around-holmes-english | 27 | 63033.68 ± 1.2% | not timed | not timed | 44963.85 ± 85.9% | 23.76 ± 1.7% | not timed | not timed | 62791.42 ± 0.6% | | 1.00 | 1.40 | 2652.80 |
| wild/bibleref/long | 874 | 572.41 ± 0.1% | not timed | not timed | 573.92 ± 5.7% | 7.91 ± 1.5% | not timed | not timed | 572.65 ± 0.1% | | 1.00 | 1.00 | 72.36 |
| wild/bibleref/short | 30 | 25.53 ± 8.6% | not timed | not timed | 33.55 ± 0.5% | 16.96 ± 14.6% | not timed | not timed | 25.82 ± 12.7% | | 0.99 | 0.76 | 1.51 |
| wild/bibleref/line | 874 | 499.90 ± 1.4% | not timed | not timed | 279.16 ± 6.7% | 9.54 ± 8.4% | not timed | not timed | 501.57 ± 0.8% | | 1.00 | 1.79 | 52.38 |
| wild/caddy/caddy | 6 | 448.23 ± 3.7% | not timed | not timed | 295.08 ± 0.6% | 76.22 ± 16.2% | not timed | not timed | 457.39 ± 1.9% | | 0.98 | 1.52 | 5.88 |
| wild/dot-star-capture/rust-src-tools | 6 | 1453.04 ± 0.4% | not timed | not timed | 403.46 ± 0.4% | 15.87 ± 1.3% | not timed | not timed | 1452.96 ± 1.0% | | 1.00 | 3.60 | 91.55 |
| wild/ruff/noqa | 84 | 504.07 ± 2.0% | not timed | not timed | 515.00 ± 1.0% | 20.96 ± 2.4% | not timed | not timed | 505.10 ± 14.4% | | 1.00 | 0.98 | 24.05 |
| wild/ruff/unnecessary-coding-comment | 16 | 1082.52 ± 0.4% | not timed | not timed | 723.28 ± 12.7% | 132.51 ± 11.9% | not timed | not timed | 1081.34 ± 0.8% | | 1.00 | 1.50 | 8.17 |
| wild/ruff/string-quote-prefix | 2972 | 1547.14 ± 1.8% | not timed | not timed | 542.37 ± 2.4% | 321.48 ± 30.4% | not timed | not timed | 1556.30 ± 21.1% | | 0.99 | 2.85 | 4.81 |
| wild/ruff/space-around-operator | 1224378 | 237.57 ± 5.8% | not timed | not timed | 223.36 ± 0.2% | 19.64 ± 3.2% | not timed | not timed | 237.63 ± 1.6% | | 1.00 | 1.06 | 12.09 |
| wild/ruff/shebang | 282 | 1113.59 ± 0.8% | not timed | not timed | 389.94 ± 1.0% | 122.37 ± 11.7% | not timed | not timed | 1114.92 ± 1.1% | | 1.00 | 2.86 | 9.10 |
| wild/rustsec-cargo-audit/original-unix | 471 | 23388.12 ± 0.7% | not timed | not timed | 23484.97 ± 1.7% | 8832.22 ± 1.9% | not timed | not timed | 22235.79 ± 1.3% | | 1.05 | 1.00 | 2.65 |
| wild/rustsec-cargo-audit/original-windows | 462 | 21806.65 ± 0.7% | not timed | not timed | 22507.76 ± 1.9% | 8333.11 ± 2.5% | not timed | not timed | 21735.29 ± 0.7% | | 1.00 | 0.97 | 2.62 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 22654.32 ± 2.2% | not timed | not timed | 23522.69 ± 1.7% | 8647.52 ± 2.0% | not timed | not timed | 22593.16 ± 0.8% | | 1.00 | 0.96 | 2.62 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 18758.78 ± 2.9% | not timed | not timed | 23568.04 ± 32.1% | 8623.47 ± 24.5% | not timed | not timed | 18469.95 ± 2.2% | | 1.02 | 0.80 | 2.18 |
| wild/url/search | 234965 | 439.62 ± 1.3% | not timed | not timed | 61.46 ± 1.3% | 2.47 ± 0.6% | not timed | not timed | 442.80 ± 3.0% | | 0.99 | 7.15 | 177.64 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 9.3% | not timed | not timed | 0.01 ± 2.4% | 0.01 ± 26.4% | not timed | not timed | 0.03 ± 61.1% | | 0.99 | 2.56 | 4.16 |
| dictionary/compile/english-15 | 1 | 0.34 ± 21.5% | not timed | not timed | 0.09 ± 5.8% | 0.12 ± 15.0% | not timed | not timed | 0.34 ± 1.2% | | 0.99 | 3.68 | 2.80 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.25 ± 16.9% | not timed | not timed | 0.02 ± 3.6% | 35.00 ± 9.6% | not timed | not timed | 0.25 ± 20.0% | | 1.02 | 10.64 | 0.0072 |
| reported/i1095-word-repetition/ascii-compile | 1 | 43.20 ± 30.5% | not timed | not timed | 17.09 ± 2.3% | 62.23 ± 25.1% | not timed | not timed | 43.49 ± 3.2% | | 0.99 | 2.53 | 0.69 |
| reported/i787-keywords/compile | 1 | 38.78 ± 3.1% | not timed | not timed | 2.41 ± 0.2% | 19.12 ± 23.6% | not timed | not timed | 39.44 ± 3.8% | | 0.98 | 16.09 | 2.03 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 414.98 ± 3.3% | not timed | not timed | 146.34 ± 0.2% | 626.61 ± 6.1% | not timed | not timed | 424.15 ± 2.7% | | 0.98 | 2.84 | 0.66 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 53.85 ± 3.2% | not timed | not timed | 5.57 ± 12.0% | 48.13 ± 5.2% | not timed | not timed | 54.86 ± 10.3% | | 0.98 | 9.67 | 1.12 |
| unicode/compile/one-letter | 53 | 6.89 ± 14.3% | not timed | not timed | 5.82 ± 13.9% | 63.12 ± 10.5% | not timed | not timed | 6.87 ± 13.3% | | 1.00 | 1.18 | 0.11 |
| unicode/compile/fifty-letters | 1 | 1.15 ± 18.1% | not timed | not timed | 0.13 ± 21.0% | 65.02 ± 2.6% | not timed | not timed | 1.16 ± 16.9% | | 0.99 | 9.08 | 0.0177 |
| unicode/compile/fifty-letters-ascii | 1 | 213.14 ± 3.0% | not timed | not timed | 68.74 ± 1.3% | 226.45 ± 16.7% | not timed | not timed | 213.64 ± 3.4% | | 1.00 | 3.10 | 0.94 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 456.41 ± 4.0% | not timed | not timed | 51.28 ± 0.3% | 751.71 ± 15.0% | not timed | not timed | 452.44 ± 9.0% | | 1.01 | 8.90 | 0.61 |
| unicode/compile/match-every-line-ascii | 4 | 754.94 ± 5.2% | not timed | not timed | 168.57 ± 0.3% | 757.85 ± 12.5% | not timed | not timed | 774.93 ± 5.9% | | 0.97 | 4.48 | 1.00 |
| unicode/compile/negated-class-matches-codepoint | 1 | 386.08 ± 2.4% | not timed | not timed | 56.32 ± 0.6% | 1378.81 ± 10.1% | not timed | not timed | 387.72 ± 21.3% | | 1.00 | 6.85 | 0.28 |
| wild/bibleref/compile | 3 | 6.18 ± 24.3% | not timed | not timed | 2.45 ± 12.5% | 32.60 ± 30.9% | not timed | not timed | 6.16 ± 12.3% | | 1.00 | 2.53 | 0.19 |
| wild/url/compile | 1 | 0.65 ± 0.5% | not timed | not timed | 0.20 ± 0.9% | 0.48 ± 20.4% | not timed | not timed | 0.63 ± 16.8% | | 1.03 | 3.16 | 1.34 |

