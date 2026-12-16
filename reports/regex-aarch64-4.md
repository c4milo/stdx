# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261207.209.1 |
| CPU model | Neoverse-V3 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/49892012034 |
| Date | 2026-12-16 |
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
| literal: a word | 217 | 21738.27 ± 0.1% | 12561.38 ± 0.1% | 34.44 ± 0.1% | 19126.07 ± 0.1% | 12150.40 ± 1.9% | 20.68 ± 0.2% | 122.57 ± 0.1% | 21740.40 ± 0.1% | 1.73 | 1.00 | 1.14 | 1.79 |
| literal: a word that is not there | 0 | 24692.75 ± 0.0% | 11893.81 ± 0.2% | 34.52 ± 0.1% | 20378.67 ± 0.0% | 28724.74 ± 0.3% | 20.51 ± 0.0% | 117.82 ± 0.2% | 24691.92 ± 0.0% | 2.08 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7105.41 ± 0.3% | 2188.57 ± 1.5% | 17.77 ± 0.2% | 3843.45 ± 0.1% | 29.70 ± 4.2% | 5.91 ± 0.1% | 8.30 ± 4.8% | 7089.26 ± 0.6% | 3.25 | 1.00 | 1.85 | 239.21 |
| literal: a word in any case | 217 | 14225.49 ± 0.1% | 2369.27 ± 3.8% | 25.69 ± 1.1% | 3841.67 ± 0.1% | 55.77 ± 1.3% | refused | differs | 14228.09 ± 0.1% | 6.00 | 1.00 | 3.70 | 255.08 |
| literal: an href attribute | 33 | 19038.19 ± 0.4% | 631.78 ± 0.3% | 32.98 ± 0.2% | 18088.17 ± 0.3% | 2255.81 ± 6.1% | 15.71 ± 0.3% | 110.22 ± 0.1% | 19027.65 ± 0.2% | 30.13 | 1.00 | 1.05 | 8.44 |
| literal: a word, second text | 123 | 22704.82 ± 0.2% | 6798.91 ± 1.9% | 34.35 ± 0.1% | 18965.88 ± 0.1% | 9600.79 ± 5.1% | 23.12 ± 0.2% | 107.77 ± 1.2% | 22705.02 ± 0.0% | 3.34 | 1.00 | 1.20 | 2.36 |
| class: two capitalized words | 1331 | 1266.45 ± 1.7% | 625.71 ± 0.1% | 32.32 ± 0.1% | 570.01 ± 0.3% | 51.73 ± 11.9% | 17.34 ± 0.3% | 96.55 ± 0.5% | 1272.65 ± 0.5% | 2.02 | 1.00 | 2.22 | 24.48 |
| class: a word that ends in ing | 3399 | 594.68 ± 0.1% | 592.93 ± 0.2% | 23.17 ± 0.1% | 533.44 ± 0.6% | 37.67 ± 9.8% | 9.32 ± 0.1% | 27.23 ± 0.2% | 594.39 ± 0.8% | 1.00 | 1.00 | 1.11 | 15.79 |
| class: a word in capitals | 2332 | 1785.45 ± 1.3% | 624.80 ± 0.4% | 33.99 ± 0.1% | 556.96 ± 0.6% | 55.08 ± 0.2% | 19.81 ± 0.0% | 117.71 ± 1.3% | 1795.86 ± 1.8% | 2.86 | 0.99 | 3.21 | 32.42 |
| class: a number | 8288 | 3479.51 ± 0.5% | 843.40 ± 0.2% | 33.94 ± 0.1% | 1973.70 ± 0.0% | 52.55 ± 16.8% | 0.66 ± 0.0% | 82.86 ± 0.5% | 3485.68 ± 1.1% | 4.13 | 1.00 | 1.76 | 66.21 |
| class: two capitalized words, second text | 5359 | 542.78 ± 0.3% | 543.92 ± 0.7% | 29.76 ± 0.1% | 477.32 ± 0.6% | 43.00 ± 16.5% | 19.32 ± 0.2% | 89.27 ± 0.3% | 545.10 ± 1.9% | 1.00 | 1.00 | 1.14 | 12.62 |
| other: a word between two words | 6104 | 795.58 ± 0.2% | 627.21 ± 0.1% | 29.79 ± 0.1% | 783.29 ± 0.6% | 144.59 ± 3.5% | 13.34 ± 0.1% | 98.38 ± 0.2% | 796.40 ± 1.1% | 1.27 | 1.00 | 1.02 | 5.50 |
| other: a number before a unit, second text | 1481 | 7758.65 ± 0.5% | 1399.24 ± 0.2% | 32.78 ± 0.1% | 7513.60 ± 0.6% | 52.59 ± 17.4% | 20.59 ± 0.5% | 92.78 ± 0.2% | 7734.72 ± 0.6% | 5.54 | 1.00 | 1.03 | 147.54 |
| other: a heading's start tag | 110 | 16143.76 ± 0.2% | 753.00 ± 0.2% | 33.91 ± 0.1% | 1766.41 ± 0.9% | 1663.50 ± 3.6% | 18.93 ± 0.3% | 123.64 ± 0.1% | 16123.45 ± 0.2% | 21.44 | 1.00 | 9.14 | 9.70 |
| other: a whole word | 217 | 18808.87 ± 0.3% | 621.42 ± 0.4% | 34.90 ± 0.1% | 16262.85 ± 0.1% | 65.70 ± 0.2% | 17.41 ± 0.3% | 76.68 ± 0.4% | 18868.25 ± 0.4% | 30.27 | 1.00 | 1.16 | 286.26 |
| other: a line's first word, second text | 3716 | 3454.62 ± 4.4% | 621.33 ± 0.1% | 38.96 ± 0.1% | 2234.88 ± 0.5% | 85.52 ± 3.0% | refused | refused | 3477.49 ± 2.8% | 5.56 | 0.99 | 1.55 | 40.40 |
| other: fourteen octets before an x | 87 | 28742.17 ± 0.2% | 336.66 ± 0.2% | 10.03 ± 0.6% | 4454.25 ± 0.2% | 13.24 ± 0.4% | differs | 25.74 ± 0.4% | 28752.43 ± 0.3% | 85.37 | 1.00 | 6.45 | 2170.90 |
| other: a Greek word | 21815 | 542.72 ± 0.4% | 411.96 ± 0.1% | 47.75 ± 0.1% | 301.99 ± 0.1% | 54.67 ± 10.9% | differs | refused | 543.54 ± 0.5% | 1.32 | 1.00 | 1.80 | 9.93 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.63 ± 0.3% | 33.61 ± 0.2% | 1.30 ± 0.1% | 18.67 ± 0.2% | 3.44 ± 0.2% | differs | 5.73 ± 0.8% | 33.74 ± 0.3% | 1.00 | 1.00 | 1.80 | 9.78 |
| a UUID | 32895 | 28.00 ± 0.5% | 28.10 ± 0.3% | 1.10 ± 0.2% | 14.37 ± 0.2% | 3.47 ± 0.3% | 0.81 ± 0.2% | 4.68 ± 0.7% | 28.02 ± 0.3% | 1.00 | 1.00 | 1.95 | 8.08 |
| an IPv4 address | 33176 | 44.65 ± 0.3% | 44.75 ± 0.2% | 2.98 ± 0.1% | 28.26 ± 0.2% | 8.35 ± 0.2% | differs | 5.76 ± 0.8% | 44.62 ± 0.3% | 1.00 | 1.00 | 1.58 | 5.35 |
| a date and time | 32954 | 39.34 ± 0.2% | 39.31 ± 0.3% | 2.17 ± 0.1% | 20.60 ± 0.2% | 9.34 ± 0.1% | 1.37 ± 0.0% | 9.77 ± 0.3% | 39.34 ± 0.5% | 1.00 | 1.00 | 1.91 | 4.21 |
| a field path | 32606 | 37.64 ± 0.2% | 37.70 ± 0.3% | 1.49 ± 0.1% | 22.63 ± 0.4% | 4.31 ± 0.1% | differs | 3.81 ± 1.2% | 37.67 ± 0.5% | 1.00 | 1.00 | 1.66 | 8.74 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 14.38 ± 1.0% | 14.46 ± 0.3% | 14.46 ± 0.3% | 13.72 ± 0.1% | 6.65 ± 0.5% | 1.03 ± 0.3% | none | 14.46 ± 0.1% | 0.99 | 0.99 | 1.05 | 2.16 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 243.93 ± 0.2% | 243.74 ± 0.3% | 288.57 ± 0.1% | 110.77 ± 0.2% | 288.93 ± 0.9% | 578.31 ± 0.3% | 5184.17 ± 0.3% | 244.11 ± 0.4% | 1.00 | 1.00 | 2.20 | 0.84 |
| a UUID | 62 | 165.59 ± 0.2% | 165.55 ± 0.3% | 185.40 ± 0.1% | 55.67 ± 0.4% | 134.11 ± 0.6% | 212.97 ± 1.2% | 6231.93 ± 0.4% | 165.76 ± 0.2% | 1.00 | 1.00 | 2.97 | 1.23 |
| an IPv4 address | 29 | 494.60 ± 0.4% | 494.20 ± 0.6% | 728.01 ± 0.2% | 95.40 ± 0.7% | 178.28 ± 0.9% | 365.56 ± 0.5% | 9846.02 ± 3.5% | 494.27 ± 0.6% | 1.00 | 1.00 | 5.18 | 2.77 |
| a date and time | 56 | 323.23 ± 0.6% | 323.78 ± 0.3% | 409.11 ± 0.0% | 90.94 ± 0.6% | 187.61 ± 0.7% | 389.98 ± 0.4% | 6972.40 ± 1.1% | 324.47 ± 0.6% | 1.00 | 1.00 | 3.55 | 1.72 |
| a field path | 39 | 239.97 ± 0.8% | 240.08 ± 0.3% | 283.43 ± 0.1% | 101.51 ± 0.3% | 269.25 ± 3.2% | 587.95 ± 0.5% | 6707.69 ± 9.8% | 240.29 ± 0.4% | 1.00 | 1.00 | 2.36 | 0.89 |
| literal: a word | 7 | 659.76 ± 0.2% | 699.75 ± 0.5% | 1253.78 ± 0.2% | 635.76 ± 0.8% | 841.08 ± 1.2% | 1161.00 ± 0.3% | 33578.97 ± 1.1% | 659.89 ± 0.3% | 0.94 | 1.00 | 1.04 | 0.78 |
| literal: a word that is not there | 8 | 624.62 ± 0.1% | 668.76 ± 0.7% | 1154.71 ± 0.1% | 585.01 ± 0.2% | 803.65 ± 1.7% | 1089.57 ± 0.3% | 33242.22 ± 0.1% | 624.95 ± 0.4% | 0.93 | 1.00 | 1.07 | 0.78 |
| literal: one of four words | 26 | 257.02 ± 0.2% | 403.64 ± 0.3% | 544.98 ± 0.1% | 53.78 ± 1.2% | 316.37 ± 1.9% | 431.18 ± 1.5% | 21957.03 ± 2.3% | 257.18 ± 0.3% | 0.64 | 1.00 | 4.78 | 0.81 |
| literal: a word in any case | 11 | 508.29 ± 0.3% | 537.94 ± 0.6% | 826.07 ± 0.1% | 17.65 ± 0.2% | 865.58 ± 1.5% | refused | 29482.20 ± 0.8% | 508.24 ± 0.2% | 0.94 | 1.00 | 28.80 | 0.59 |
| literal: an href attribute | 12 | 349.23 ± 0.1% | 359.44 ± 0.1% | 469.68 ± 0.2% | 43.46 ± 0.6% | 646.35 ± 0.3% | 960.46 ± 0.5% | 26757.53 ± 0.0% | 349.42 ± 0.1% | 0.97 | 1.00 | 8.04 | 0.54 |
| literal: a word, second text | 10 | 570.03 ± 0.1% | 611.88 ± 0.7% | 1003.66 ± 0.2% | 537.55 ± 0.5% | 707.88 ± 3.5% | 997.61 ± 0.4% | 32189.27 ± 0.4% | 570.07 ± 0.5% | 0.93 | 1.00 | 1.06 | 0.81 |
| class: two capitalized words | 23 | 513.67 ± 0.2% | 552.95 ± 0.2% | 841.73 ± 0.1% | 126.90 ± 1.2% | 671.63 ± 1.3% | 918.16 ± 0.3% | 8707.45 ± 0.1% | 513.66 ± 0.1% | 0.93 | 1.00 | 4.05 | 0.76 |
| class: a word that ends in ing | 9 | 615.79 ± 0.3% | 694.92 ± 0.4% | 1270.84 ± 0.1% | 167.69 ± 0.5% | 985.02 ± 2.0% | 1372.53 ± 0.5% | 21307.62 ± 0.7% | 616.13 ± 0.2% | 0.89 | 1.00 | 3.67 | 0.63 |
| class: a word in capitals | 16 | 583.10 ± 0.8% | 632.60 ± 0.9% | 1103.10 ± 0.1% | 173.68 ± 0.8% | 985.43 ± 2.4% | 1260.76 ± 0.5% | 11329.78 ± 0.0% | 583.71 ± 0.8% | 0.92 | 1.00 | 3.36 | 0.59 |
| class: a number | 6 | 730.89 ± 0.1% | 810.44 ± 0.4% | 1708.21 ± 0.1% | 47.55 ± 0.2% | 1809.28 ± 2.2% | 2205.80 ± 1.1% | 29514.29 ± 0.4% | 731.12 ± 0.2% | 0.90 | 1.00 | 15.37 | 0.40 |
| class: two capitalized words, second text | 23 | 513.34 ± 0.4% | 553.53 ± 0.4% | 841.69 ± 0.1% | 128.11 ± 0.8% | 670.54 ± 1.0% | 907.42 ± 0.9% | 8703.65 ± 0.3% | 513.49 ± 0.3% | 0.93 | 1.00 | 4.01 | 0.77 |
| other: a word between two words | 13 | 574.14 ± 0.2% | 593.72 ± 0.6% | 945.28 ± 0.0% | 167.20 ± 0.7% | 643.58 ± 1.4% | 994.60 ± 0.2% | 19848.47 ± 0.3% | 574.52 ± 0.6% | 0.97 | 1.00 | 3.43 | 0.89 |
| other: a number before a unit, second text | 15 | 437.83 ± 0.3% | 482.24 ± 0.6% | 702.94 ± 0.1% | 44.80 ± 0.3% | 826.96 ± 1.6% | 1119.77 ± 0.6% | 20588.91 ± 2.3% | 438.16 ± 0.1% | 0.91 | 1.00 | 9.77 | 0.53 |
| other: a heading's start tag | 13 | 370.00 ± 0.2% | 376.11 ± 0.1% | 499.53 ± 0.1% | 42.33 ± 2.9% | 788.30 ± 2.7% | 1087.48 ± 0.3% | 23510.23 ± 0.2% | 370.25 ± 0.0% | 0.98 | 1.00 | 8.74 | 0.47 |
| other: a whole word | 11 | 591.27 ± 0.9% | 623.92 ± 0.9% | 1024.04 ± 0.3% | 150.27 ± 0.4% | 725.92 ± 0.7% | 1031.41 ± 0.7% | 33706.94 ± 0.5% | 591.45 ± 0.4% | 0.95 | 1.00 | 3.93 | 0.81 |
| other: a line's first word, second text | 17 | 596.26 ± 0.3% | 635.81 ± 0.6% | 1089.32 ± 0.4% | 162.66 ± 0.4% | 900.81 ± 1.4% | refused | refused | 596.77 ± 0.6% | 0.94 | 1.00 | 3.67 | 0.66 |
| other: fourteen octets before an x | 16 | 127.30 ± 0.3% | 172.00 ± 0.2% | 199.09 ± 0.1% | 16.10 ± 0.6% | 582.01 ± 2.5% | 494.18 ± 0.2% | 16866.37 ± 0.9% | 127.38 ± 0.2% | 0.74 | 1.00 | 7.91 | 0.22 |
| other: a Greek word | 8 | 478.57 ± 0.4% | 671.78 ± 0.5% | 1242.05 ± 0.9% | 54.05 ± 0.6% | 1751.69 ± 3.6% | 2129.17 ± 0.4% | refused | 478.73 ± 0.4% | 0.71 | 1.00 | 8.85 | 0.27 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22283.36 ± 0.4% | not timed | not timed | 17707.99 ± 0.2% | 2998.21 ± 15.3% | not timed | not timed | 22304.34 ± 0.1% | | 1.00 | 1.26 | 7.43 |
| 01-literal/sherlock-casei-en | 522 | 14021.36 ± 0.2% | not timed | not timed | 3613.02 ± 0.2% | 41.97 ± 0.1% | not timed | not timed | 14023.08 ± 0.1% | | 1.00 | 3.88 | 334.07 |
| 01-literal/sherlock-ru | 724 | 22349.38 ± 0.3% | not timed | not timed | 17945.42 ± 0.1% | 1928.24 ± 11.3% | not timed | not timed | 22349.85 ± 0.3% | | 1.00 | 1.25 | 11.59 |
| 01-literal/sherlock-casei-ru | 746 | 6182.87 ± 0.3% | not timed | not timed | 3402.93 ± 0.8% | 42.49 ± 0.1% | not timed | not timed | 6184.23 ± 0.1% | | 1.00 | 1.82 | 145.51 |
| 01-literal/sherlock-zh | 30 | 22927.53 ± 0.1% | not timed | not timed | 19811.18 ± 0.0% | 3050.70 ± 0.8% | not timed | not timed | 22932.98 ± 0.2% | | 1.00 | 1.16 | 7.52 |
| 02-literal-alternate/sherlock-en | 714 | 6901.59 ± 1.2% | not timed | not timed | 3804.84 ± 0.0% | 22.72 ± 12.6% | not timed | not timed | 6922.17 ± 0.3% | | 1.00 | 1.81 | 303.72 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2547.04 ± 16.8% | not timed | not timed | 796.21 ± 0.3% | 14.27 ± 0.3% | not timed | not timed | 2552.09 ± 6.6% | | 1.00 | 3.20 | 178.43 |
| 02-literal-alternate/sherlock-ru | 899 | 5828.27 ± 0.8% | not timed | not timed | 3183.07 ± 1.5% | 29.74 ± 0.1% | not timed | not timed | 5841.27 ± 0.4% | | 1.00 | 1.83 | 196.00 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2167.86 ± 5.5% | not timed | not timed | 1273.96 ± 0.9% | 11.91 ± 0.7% | not timed | not timed | 2211.48 ± 3.2% | | 0.98 | 1.70 | 182.10 |
| 02-literal-alternate/sherlock-zh | 207 | 7614.53 ± 0.2% | not timed | not timed | 3965.02 ± 0.1% | 41.95 ± 0.1% | not timed | not timed | 7615.00 ± 0.1% | | 1.00 | 1.92 | 181.49 |
| 03-date/ascii | 111817 | 142.39 ± 1.6% | not timed | not timed | 106.71 ± 0.2% | 0.30 ± 1.4% | not timed | not timed | 142.79 ± 1.8% | | 1.00 | 1.33 | 478.89 |
| 04-ruff-noqa/real | 84 | 544.61 ± 0.2% | not timed | not timed | 429.83 ± 0.0% | 23.88 ± 0.7% | not timed | not timed | 545.68 ± 0.3% | | 1.00 | 1.27 | 22.80 |
| 04-ruff-noqa/tweaked | 44 | 1042.38 ± 0.2% | not timed | not timed | 505.73 ± 0.4% | 464.29 ± 2.0% | not timed | not timed | 1041.27 ± 0.1% | | 1.00 | 2.06 | 2.25 |
| 05-lexer-veryl/single | 124800 | 6.58 ± 5.4% | not timed | not timed | 6.39 ± 0.3% | 0.30 ± 3.9% | not timed | not timed | 6.59 ± 0.7% | | 1.00 | 1.03 | 21.62 |
| 06-cloud-flare-redos/original | 107 | 471.02 ± 0.1% | not timed | not timed | 232.79 ± 0.1% | 29.24 ± 0.4% | not timed | not timed | 471.00 ± 0.1% | | 1.00 | 2.02 | 16.11 |
| 06-cloud-flare-redos/simplified-short | 102 | 471.11 ± 0.1% | not timed | not timed | 238.74 ± 0.3% | 31.34 ± 0.2% | not timed | not timed | 470.09 ± 0.3% | | 1.00 | 1.97 | 15.03 |
| 06-cloud-flare-redos/simplified-long | 10000 | 578.01 ± 0.3% | not timed | not timed | 265.30 ± 0.0% | 32.86 ± 0.2% | not timed | not timed | 578.65 ± 0.1% | | 1.00 | 2.18 | 17.59 |
| 07-unicode-character-data/parse-line | 558784 | 296.51 ± 1.0% | not timed | not timed | 201.93 ± 0.1% | 55.13 ± 5.3% | not timed | not timed | 295.45 ± 1.2% | | 1.00 | 1.47 | 5.38 |
| 08-words/all-english | 56691 | 143.64 ± 1.1% | not timed | not timed | 86.50 ± 0.7% | 17.32 ± 11.5% | not timed | not timed | 144.21 ± 0.8% | | 1.00 | 1.66 | 8.29 |
| 08-words/long-english | 839 | 638.90 ± 0.3% | not timed | not timed | 576.72 ± 0.4% | 42.19 ± 0.2% | not timed | not timed | 639.77 ± 0.3% | | 1.00 | 1.11 | 15.14 |
| 09-aws-keys/full | 0 | 1082.54 ± 0.3% | not timed | not timed | 519.66 ± 0.3% | 76.81 ± 1.6% | not timed | not timed | 1085.22 ± 0.2% | | 1.00 | 2.08 | 14.09 |
| 09-aws-keys/quick | 0 | 1242.48 ± 0.4% | not timed | not timed | 1080.84 ± 0.1% | 527.97 ± 14.4% | not timed | not timed | 1242.37 ± 0.2% | | 1.00 | 1.15 | 2.35 |
| 10-bounded-repeat/letters-en | 1833 | 685.73 ± 1.4% | not timed | not timed | 580.37 ± 1.9% | 27.11 ± 0.5% | not timed | not timed | 680.87 ± 0.6% | | 1.01 | 1.18 | 25.30 |
| 10-bounded-repeat/letters-ru | 3475 | 569.10 ± 3.8% | not timed | not timed | 530.18 ± 8.6% | 28.97 ± 9.7% | not timed | not timed | 571.94 ± 1.9% | | 1.00 | 1.07 | 19.65 |
| 10-bounded-repeat/context | 53 | 134.71 ± 2.7% | not timed | not timed | 80.20 ± 0.7% | 26.29 ± 0.4% | not timed | not timed | 134.88 ± 2.2% | | 1.00 | 1.68 | 5.12 |
| 10-bounded-repeat/capitals | 11 | 652.79 ± 6.7% | not timed | not timed | 592.93 ± 0.5% | 46.19 ± 0.2% | not timed | not timed | 650.16 ± 6.7% | | 1.00 | 1.10 | 14.13 |
| 11-unstructured-to-json/extract | 600 | 112.51 ± 0.7% | not timed | not timed | 85.60 ± 0.3% | 59.33 ± 1.5% | not timed | not timed | 113.65 ± 1.1% | | 0.99 | 1.31 | 1.90 |
| 12-dictionary/single | 1 | 583.24 ± 1.9% | not timed | not timed | 544.41 ± 0.2% | 0.59 ± 0.2% | not timed | not timed | 580.28 ± 1.5% | | 1.01 | 1.07 | 981.08 |
| 14-quadratic/1x | 100 | 33.17 ± 0.2% | not timed | not timed | 12.40 ± 0.0% | 1.19 ± 0.6% | not timed | not timed | 33.14 ± 2.7% | | 1.00 | 2.67 | 27.96 |
| 14-quadratic/2x | 200 | 30.29 ± 0.8% | not timed | not timed | 6.15 ± 0.1% | 0.64 ± 0.3% | not timed | not timed | 30.31 ± 0.9% | | 1.00 | 4.93 | 47.52 |
| 14-quadratic/10x | 1000 | 17.61 ± 0.3% | not timed | not timed | 1.21 ± 0.1% | 0.14 ± 1.8% | not timed | not timed | 17.65 ± 1.1% | | 1.00 | 14.57 | 129.44 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.38 ± 0.9% | not timed | not timed | 0.39 ± 1.0% | 0.73 ± 3.5% | not timed | not timed | 1.37 ± 0.7% | | 1.01 | 3.53 | 1.88 |
| 04-ruff-noqa/compile-real | 1 | 117.36 ± 0.3% | not timed | not timed | 16.07 ± 0.4% | 186.92 ± 1.6% | not timed | not timed | 117.53 ± 0.8% | | 1.00 | 7.30 | 0.63 |
| 05-lexer-veryl/compile-single | 1 | 16.83 ± 1.0% | not timed | not timed | 3.11 ± 0.6% | 8.86 ± 2.1% | not timed | not timed | 16.82 ± 0.4% | | 1.00 | 5.42 | 1.90 |
| 07-unicode-character-data/compile | 1 | 135.99 ± 1.4% | not timed | not timed | 32.22 ± 0.5% | 49.15 ± 1.1% | not timed | not timed | 136.27 ± 0.3% | | 1.00 | 4.22 | 2.77 |
| 09-aws-keys/compile-full | 1 | 66.06 ± 0.2% | not timed | not timed | 9.60 ± 0.9% | 31.36 ± 15.9% | not timed | not timed | 65.90 ± 1.4% | | 1.00 | 6.88 | 2.11 |
| 09-aws-keys/compile-quick | 1 | 215.11 ± 0.1% | not timed | not timed | 57.39 ± 0.4% | 179.98 ± 2.0% | not timed | not timed | 215.23 ± 0.4% | | 1.00 | 3.75 | 1.20 |
| 10-bounded-repeat/compile-context | 1 | 82.35 ± 2.0% | not timed | not timed | 12.53 ± 0.3% | 21.38 ± 2.1% | not timed | not timed | 82.76 ± 1.9% | | 1.00 | 6.57 | 3.85 |
| 10-bounded-repeat/compile-capitals | 1 | 100.09 ± 1.4% | not timed | not timed | 9.18 ± 0.4% | 31.12 ± 2.8% | not timed | not timed | 100.37 ± 1.6% | | 1.00 | 10.91 | 3.22 |
| 11-unstructured-to-json/compile | 1 | 206.03 ± 0.6% | not timed | not timed | 50.79 ± 0.2% | 92.45 ± 3.6% | not timed | not timed | 207.82 ± 0.4% | | 0.99 | 4.06 | 2.23 |
| 12-dictionary/compile-single | 1 | 0.41 ± 3.0% | not timed | not timed | 0.08 ± 11.5% | 0.13 ± 12.2% | not timed | not timed | 0.41 ± 2.8% | | 1.00 | 5.37 | 3.18 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.70 ± 1.3% | not timed | not timed | 7.81 ± 0.3% | 0.76 ± 12.1% | not timed | not timed | 9.76 ± 1.2% | | 0.99 | 1.24 | 12.71 |
| dictionary/search/english-10 | 690 | 465.21 ± 6.6% | not timed | not timed | 196.05 ± 2.4% | 0.01 ± 0.3% | not timed | not timed | 467.76 ± 6.8% | | 0.99 | 2.37 | 40830.99 |
| dictionary/search/english-15 | 15 | 584.48 ± 1.4% | not timed | not timed | 546.18 ± 0.1% | 0.55 ± 0.2% | not timed | not timed | 582.59 ± 1.3% | | 1.00 | 1.07 | 1060.83 |
| folly/awyer-inn-busted | 1 | 32645.52 ± 0.2% | not timed | not timed | 149.16 ± 0.1% | 55.65 ± 0.1% | not timed | not timed | 32845.61 ± 0.2% | | 0.99 | 218.86 | 586.60 |
| folly/literal-never-match-rare | 0 | 24292.19 ± 1.1% | not timed | not timed | 20231.69 ± 0.4% | 38474.30 ± 0.9% | not timed | not timed | 24320.95 ± 0.7% | | 1.00 | 1.20 | 0.63 |
| folly/literal-never-match-frequent | 0 | 14798.88 ± 5.6% | not timed | not timed | 20236.28 ± 0.4% | 2019.27 ± 1.7% | not timed | not timed | 14903.93 ± 4.9% | | 0.99 | 0.73 | 7.33 |
| folly/literal-never-match-tricksy | 1 | 11208.39 ± 0.1% | not timed | not timed | 5864.80 ± 0.3% | 2898.10 ± 9.4% | not timed | not timed | 11211.24 ± 0.0% | | 1.00 | 1.91 | 3.87 |
| grep/every-line | 239963 | 1489.70 ± 2.6% | not timed | not timed | 1055.88 ± 0.1% | 423.83 ± 18.3% | not timed | not timed | 1496.10 ± 0.8% | | 1.00 | 1.41 | 3.51 |
| grep/long-words-ascii | 5073 | 583.71 ± 0.5% | not timed | not timed | 494.43 ± 0.4% | 59.62 ± 7.0% | not timed | not timed | 583.47 ± 0.2% | | 1.00 | 1.18 | 9.79 |
| imported/leipzig/twain | 811 | 21675.97 ± 3.8% | not timed | not timed | 19488.89 ± 10.6% | 12137.56 ± 6.6% | not timed | not timed | 21899.09 ± 8.4% | | 0.99 | 1.11 | 1.79 |
| imported/leipzig/twain-insensitive | 965 | 9916.29 ± 3.6% | not timed | not timed | 3955.86 ± 1.9% | 52.29 ± 0.1% | not timed | not timed | 10065.71 ± 6.7% | | 0.99 | 2.51 | 189.64 |
| imported/leipzig/shing | 1540 | 17207.32 ± 3.8% | not timed | not timed | 14363.59 ± 0.8% | 44.46 ± 0.1% | not timed | not timed | 17612.80 ± 5.8% | | 0.98 | 1.20 | 387.00 |
| imported/leipzig/huck-saw | 262 | 7753.81 ± 2.6% | not timed | not timed | 5260.60 ± 1.3% | 43.18 ± 0.7% | not timed | not timed | 8005.76 ± 7.0% | | 0.97 | 1.47 | 179.57 |
| imported/leipzig/word-ending-nn | 262 | 615.79 ± 0.8% | not timed | not timed | 593.12 ± 1.1% | 33.45 ± 0.2% | not timed | not timed | 618.18 ± 1.2% | | 1.00 | 1.04 | 18.41 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11437.68 ± 0.8% | not timed | not timed | 4682.94 ± 0.1% | 14.28 ± 1.7% | not timed | not timed | 11526.68 ± 1.3% | | 0.99 | 2.44 | 801.00 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7539.64 ± 2.2% | not timed | not timed | 5205.22 ± 0.9% | 22.85 ± 5.9% | not timed | not timed | 7619.93 ± 3.8% | | 0.99 | 1.45 | 329.99 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 3924.02 ± 4.1% | not timed | not timed | 506.84 ± 0.7% | 14.23 ± 0.1% | not timed | not timed | 4035.51 ± 9.0% | | 0.97 | 7.74 | 275.85 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7045.55 ± 8.0% | not timed | not timed | 588.93 ± 1.3% | 14.67 ± 0.1% | not timed | not timed | 6869.48 ± 19.7% | | 1.03 | 11.96 | 480.39 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6875.34 ± 20.0% | not timed | not timed | 587.23 ± 0.5% | 12.27 ± 0.2% | not timed | not timed | 6886.66 ± 20.5% | | 1.00 | 11.71 | 560.40 |
| imported/leipzig/tom-river | 2 | 6277.09 ± 3.2% | not timed | not timed | 4900.09 ± 2.3% | 41.79 ± 0.0% | not timed | not timed | 6378.52 ± 4.7% | | 0.98 | 1.28 | 150.20 |
| imported/leipzig/ing | 78424 | 606.13 ± 1.4% | not timed | not timed | 549.00 ± 0.7% | 35.41 ± 4.1% | not timed | not timed | 604.77 ± 0.7% | | 1.00 | 1.10 | 17.12 |
| imported/leipzig/ing-whitespace | 55248 | 1973.80 ± 2.1% | not timed | not timed | 2228.26 ± 2.5% | 27.02 ± 3.3% | not timed | not timed | 1984.65 ± 1.9% | | 0.99 | 0.89 | 73.04 |
| imported/leipzig/awyer-inn | 209 | 6012.56 ± 2.6% | not timed | not timed | 4020.11 ± 1.7% | 29.84 ± 0.5% | not timed | not timed | 6090.99 ± 1.8% | | 0.99 | 1.50 | 201.49 |
| imported/leipzig/quotes-bounded | 8886 | 2520.22 ± 2.3% | not timed | not timed | 3019.75 ± 2.6% | 48.64 ± 0.2% | not timed | not timed | 2545.79 ± 2.9% | | 0.99 | 0.83 | 51.81 |
| imported/leipzig/non-ascii-alternate | 2 | 12020.18 ± 4.0% | not timed | not timed | 5213.69 ± 4.1% | 67.32 ± 0.4% | not timed | not timed | 12099.64 ± 6.8% | | 0.99 | 2.31 | 178.54 |
| imported/leipzig/math-symbols | 69 | 2752.35 ± 0.9% | not timed | not timed | 591.51 ± 0.8% | 46.40 ± 0.2% | not timed | not timed | 2752.67 ± 2.0% | | 1.00 | 4.65 | 59.32 |
| imported/leipzig/bounded-strings-ending-z | 0 | 603.75 ± 0.4% | not timed | not timed | 592.02 ± 1.0% | 30.80 ± 0.1% | not timed | not timed | 613.00 ± 0.5% | | 0.98 | 1.02 | 19.60 |
| imported/lh3lh3-reb/uri | 17549 | 1194.46 ± 0.3% | not timed | not timed | 1194.22 ± 0.5% | 36.06 ± 2.1% | not timed | not timed | 1193.84 ± 0.4% | | 1.00 | 1.00 | 33.12 |
| imported/lh3lh3-reb/email | 15057 | 1585.17 ± 0.6% | not timed | not timed | 1242.43 ± 0.3% | 39.65 ± 2.5% | not timed | not timed | 1587.31 ± 0.7% | | 1.00 | 1.28 | 39.98 |
| imported/lh3lh3-reb/date | 668 | 1304.88 ± 0.6% | not timed | not timed | 1103.36 ± 0.1% | 61.15 ± 4.0% | not timed | not timed | 1306.72 ± 0.9% | | 1.00 | 1.18 | 21.34 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 762.34 ± 0.2% | not timed | not timed | 440.28 ± 0.2% | 19.92 ± 0.4% | not timed | not timed | 761.17 ± 0.4% | | 1.00 | 1.73 | 38.28 |
| imported/mariomka/email | 92 | 31668.52 ± 3.8% | not timed | not timed | 33224.87 ± 1.9% | 42.34 ± 0.4% | not timed | not timed | 31918.70 ± 3.1% | | 0.99 | 0.95 | 747.89 |
| imported/mariomka/uri | 5301 | 6180.04 ± 0.8% | not timed | not timed | 6383.10 ± 0.6% | 42.60 ± 0.2% | not timed | not timed | 6219.07 ± 1.7% | | 0.99 | 0.97 | 145.07 |
| imported/mariomka/ip | 5 | 2868.77 ± 4.8% | not timed | not timed | 3046.44 ± 2.9% | 27.34 ± 0.2% | not timed | not timed | 2871.92 ± 3.8% | | 1.00 | 0.94 | 104.93 |
| imported/rsc/no-exponential | 0 | 827.33 ± 0.2% | not timed | not timed | 376.56 ± 0.2% | 29.48 ± 0.3% | not timed | not timed | 830.24 ± 0.2% | | 1.00 | 2.20 | 28.06 |
| imported/rsc/literal | 1 | 3144.14 ± 2.1% | not timed | not timed | 1801.66 ± 0.1% | 256.04 ± 9.6% | not timed | not timed | 3171.57 ± 4.9% | | 0.99 | 1.75 | 12.28 |
| imported/rsc/not-literal | 2 | 1178.35 ± 1.1% | not timed | not timed | 950.00 ± 0.1% | 60.11 ± 10.3% | not timed | not timed | 1182.77 ± 0.5% | | 1.00 | 1.24 | 19.60 |
| imported/rsc/match-class | 1 | 2307.63 ± 1.1% | not timed | not timed | 2055.96 ± 0.1% | 77.11 ± 8.0% | not timed | not timed | 2297.22 ± 0.1% | | 1.00 | 1.12 | 29.93 |
| imported/rsc/match-class-in-range | 1 | 2298.84 ± 0.1% | not timed | not timed | 2753.86 ± 0.1% | 79.78 ± 1.8% | not timed | not timed | 2303.61 ± 7.1% | | 1.00 | 0.83 | 28.82 |
| imported/rsc/match-class-unicode | 1 | 596.41 ± 0.1% | not timed | not timed | 513.61 ± 0.1% | 87.97 ± 8.0% | not timed | not timed | 595.55 ± 1.5% | | 1.00 | 1.16 | 6.78 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1880.71 ± 0.3% | not timed | not timed | 1019.22 ± 0.1% | 310.25 ± 0.5% | not timed | not timed | 1891.46 ± 0.0% | | 0.99 | 1.85 | 6.06 |
| imported/rsc/anchored-literal-long-non-match | 0 | 28116.64 ± 0.0% | not timed | not timed | 15275.97 ± 0.2% | 4646.60 ± 0.2% | not timed | not timed | 28421.94 ± 0.1% | | 0.99 | 1.84 | 6.05 |
| imported/rsc/anchored-literal-short-match | 4 | 935.30 ± 8.2% | not timed | not timed | 508.84 ± 0.0% | 105.37 ± 5.6% | not timed | not timed | 947.36 ± 8.2% | | 0.99 | 1.84 | 8.88 |
| imported/rsc/anchored-literal-long-match | 4 | 14020.08 ± 6.9% | not timed | not timed | 7653.99 ± 0.1% | 1589.08 ± 1.6% | not timed | not timed | 14244.39 ± 8.6% | | 0.98 | 1.83 | 8.82 |
| imported/rsc/one-pass-short | 17 | 529.06 ± 6.7% | not timed | not timed | 234.34 ± 0.0% | 41.28 ± 16.4% | not timed | not timed | 535.42 ± 2.0% | | 0.99 | 2.26 | 12.81 |
| imported/rsc/one-pass-short-not | 17 | 311.35 ± 8.0% | not timed | not timed | 252.82 ± 0.1% | 40.00 ± 14.5% | not timed | not timed | 311.03 ± 2.2% | | 1.00 | 1.23 | 7.78 |
| imported/rsc/one-pass-long-prefix | 26 | 487.55 ± 2.1% | not timed | not timed | 291.13 ± 0.3% | 123.02 ± 8.9% | not timed | not timed | 491.11 ± 1.6% | | 0.99 | 1.67 | 3.96 |
| imported/rsc/one-pass-long-prefix-not | 26 | 480.40 ± 8.7% | not timed | not timed | 292.03 ± 0.1% | 87.84 ± 10.1% | not timed | not timed | 480.84 ± 1.6% | | 1.00 | 1.65 | 5.47 |
| imported/rsc/long-needle1 | 31 | 24551.25 ± 0.0% | not timed | not timed | 20273.97 ± 0.0% | 5.11 ± 0.1% | not timed | not timed | 24550.52 ± 0.0% | | 1.00 | 1.21 | 4805.05 |
| imported/rsc/long-needle2 | 31 | 24556.34 ± 0.1% | not timed | not timed | 297.44 ± 0.2% | 5.12 ± 0.7% | not timed | not timed | 24564.76 ± 0.2% | | 1.00 | 82.56 | 4796.68 |
| imported/rsc/easy0-32 | 26 | 1857.95 ± 2.1% | not timed | not timed | 1826.08 ± 0.0% | 181.37 ± 11.8% | not timed | not timed | 1854.87 ± 0.5% | | 1.00 | 1.02 | 10.24 |
| imported/rsc/easy0-1k | 26 | 16079.41 ± 7.1% | not timed | not timed | 13564.94 ± 0.1% | 2927.16 ± 16.7% | not timed | not timed | 16052.54 ± 1.5% | | 1.00 | 1.19 | 5.49 |
| imported/rsc/easy0-32k | 26 | 24317.91 ± 0.0% | not timed | not timed | 20086.41 ± 0.1% | 21918.67 ± 22.5% | not timed | not timed | 24311.80 ± 1.3% | | 1.00 | 1.21 | 1.11 |
| imported/rsc/easy0-1mb | 26 | 24716.14 ± 0.1% | not timed | not timed | 20397.39 ± 0.0% | 39471.52 ± 0.3% | not timed | not timed | 24717.89 ± 0.0% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 895.30 ± 1.9% | not timed | not timed | 692.49 ± 0.1% | 176.41 ± 9.4% | not timed | not timed | 891.80 ± 5.9% | | 1.00 | 1.29 | 5.08 |
| imported/rsc/easy1-1k | 19 | 18319.50 ± 2.0% | not timed | not timed | 14133.29 ± 0.2% | 2978.11 ± 20.0% | not timed | not timed | 18234.31 ± 2.2% | | 1.00 | 1.30 | 6.15 |
| imported/rsc/easy1-32k | 19 | 573584.33 ± 0.1% | not timed | not timed | 443107.62 ± 0.1% | 23273.37 ± 14.8% | not timed | not timed | 566987.13 ± 2.0% | | 1.01 | 1.29 | 24.65 |
| imported/rsc/easy1-1mb | 19 | 18445326.44 ± 0.1% | not timed | not timed | 14334666.87 ± 0.1% | 39569.66 ± 0.1% | not timed | not timed | 18335656.85 ± 0.1% | | 1.01 | 1.29 | 466.15 |
| imported/rsc/medium-32 | 27 | 814.50 ± 1.6% | not timed | not timed | 657.23 ± 0.2% | 91.64 ± 6.2% | not timed | not timed | 811.97 ± 1.6% | | 1.00 | 1.24 | 8.89 |
| imported/rsc/medium-1k | 27 | 14503.85 ± 6.7% | not timed | not timed | 12086.04 ± 0.0% | 91.84 ± 0.3% | not timed | not timed | 14469.23 ± 0.4% | | 1.00 | 1.20 | 157.93 |
| imported/rsc/medium-32k | 27 | 451566.08 ± 0.3% | not timed | not timed | 376770.44 ± 0.0% | 64.47 ± 0.1% | not timed | not timed | 450166.12 ± 0.3% | | 1.00 | 1.20 | 7004.21 |
| imported/rsc/medium-1mb | 27 | 14460852.16 ± 0.2% | not timed | not timed | 12036281.21 ± 0.0% | 64.56 ± 0.1% | not timed | not timed | 14435655.68 ± 0.3% | | 1.00 | 1.20 | 223990.29 |
| imported/rsc/hard-32 | 58 | 441.05 ± 0.9% | not timed | not timed | 407.06 ± 0.1% | 63.37 ± 8.3% | not timed | not timed | 436.26 ± 2.2% | | 1.01 | 1.08 | 6.96 |
| imported/rsc/hard-1k | 27 | 14218.49 ± 0.1% | not timed | not timed | 11867.33 ± 0.0% | 52.23 ± 0.1% | not timed | not timed | 14126.24 ± 0.3% | | 1.01 | 1.20 | 272.25 |
| imported/rsc/hard-32k | 27 | 442195.03 ± 0.2% | not timed | not timed | 379606.98 ± 0.1% | 39.17 ± 0.1% | not timed | not timed | 438723.39 ± 0.2% | | 1.01 | 1.16 | 11288.87 |
| imported/rsc/hard-1mb | 51 | 8753031.96 ± 0.1% | not timed | not timed | 7991618.07 ± 0.0% | 39.21 ± 0.2% | not timed | not timed | 8660145.09 ± 0.3% | | 1.01 | 1.10 | 223249.74 |
| imported/rsc/reallyhard0-32 | 58 | 296.03 ± 0.3% | not timed | not timed | 253.14 ± 0.2% | 63.11 ± 2.3% | not timed | not timed | 296.88 ± 8.6% | | 1.00 | 1.17 | 4.69 |
| imported/rsc/reallyhard0-1k | 27 | 611.36 ± 0.1% | not timed | not timed | 576.89 ± 0.0% | 52.36 ± 0.4% | not timed | not timed | 606.47 ± 0.1% | | 1.01 | 1.06 | 11.68 |
| imported/rsc/reallyhard0-32k | 27 | 625.78 ± 0.5% | not timed | not timed | 594.12 ± 0.1% | 39.16 ± 0.1% | not timed | not timed | 623.14 ± 0.2% | | 1.00 | 1.05 | 15.98 |
| imported/rsc/reallyhard0-1mb | 51 | 573.42 ± 0.2% | not timed | not timed | 599.10 ± 0.3% | 39.24 ± 0.1% | not timed | not timed | 613.21 ± 0.2% | | 0.94 | 0.96 | 14.61 |
| imported/rsc/reallyreallyhard0-32 | 47 | 331.61 ± 1.7% | not timed | not timed | 214.90 ± 1.9% | 80.23 ± 6.8% | not timed | not timed | 333.36 ± 1.5% | | 0.99 | 1.54 | 4.13 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8049.25 ± 0.1% | not timed | not timed | 6830.27 ± 0.1% | 44.09 ± 0.0% | not timed | not timed | 8057.14 ± 0.1% | | 1.00 | 1.18 | 182.58 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23211.06 ± 0.0% | not timed | not timed | 19210.64 ± 0.0% | 33.22 ± 0.2% | not timed | not timed | 23217.23 ± 0.0% | | 1.00 | 1.21 | 698.69 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24637.95 ± 0.0% | not timed | not timed | 20295.55 ± 0.0% | 33.26 ± 0.0% | not timed | not timed | 24637.25 ± 0.0% | | 1.00 | 1.21 | 740.73 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 326.65 ± 1.9% | not timed | not timed | 241.13 ± 0.2% | 79.32 ± 6.7% | not timed | not timed | 326.64 ± 1.4% | | 1.00 | 1.35 | 4.12 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6920.07 ± 0.0% | not timed | not timed | 7285.27 ± 0.0% | 44.41 ± 0.1% | not timed | not timed | 6940.86 ± 0.1% | | 1.00 | 0.95 | 155.83 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22842.61 ± 0.0% | not timed | not timed | 19238.97 ± 0.0% | 33.24 ± 0.1% | not timed | not timed | 22864.12 ± 0.1% | | 1.00 | 1.19 | 687.27 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24597.37 ± 0.0% | not timed | not timed | 20308.59 ± 0.0% | 33.29 ± 0.0% | not timed | not timed | 24593.57 ± 0.1% | | 1.00 | 1.21 | 738.96 |
| imported/sherlock/name-sherlock | 776 | 22360.32 ± 5.3% | not timed | not timed | 19056.28 ± 0.1% | 11648.90 ± 22.5% | not timed | not timed | 22371.97 ± 2.3% | | 1.00 | 1.17 | 1.92 |
| imported/sherlock/name-holmes | 2766 | 16309.38 ± 1.4% | not timed | not timed | 16513.80 ± 0.2% | 4057.83 ± 6.4% | not timed | not timed | 16492.21 ± 1.4% | | 0.99 | 0.99 | 4.02 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22481.62 ± 2.1% | not timed | not timed | 19162.88 ± 0.1% | 10220.28 ± 21.6% | not timed | not timed | 22493.76 ± 1.9% | | 1.00 | 1.17 | 2.20 |
| imported/sherlock/name-sherlock-casei | 816 | 15177.48 ± 0.0% | not timed | not timed | 3863.09 ± 0.0% | 42.02 ± 0.2% | not timed | not timed | 15175.68 ± 0.1% | | 1.00 | 3.93 | 361.20 |
| imported/sherlock/name-holmes-casei | 2802 | 10734.10 ± 0.1% | not timed | not timed | 3300.03 ± 0.1% | 52.58 ± 0.3% | not timed | not timed | 10738.97 ± 0.1% | | 1.00 | 3.25 | 204.14 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12925.38 ± 0.0% | not timed | not timed | 3825.96 ± 0.0% | 41.98 ± 0.1% | not timed | not timed | 12928.05 ± 0.0% | | 1.00 | 3.38 | 307.87 |
| imported/sherlock/name-whitespace | 1461 | 18046.23 ± 7.9% | not timed | not timed | 15948.06 ± 0.1% | 9457.93 ± 28.8% | not timed | not timed | 18058.44 ± 1.7% | | 1.00 | 1.13 | 1.91 |
| imported/sherlock/name-alt1 | 1142 | 11453.22 ± 3.6% | not timed | not timed | 19711.94 ± 0.1% | 5641.19 ± 19.2% | not timed | not timed | 11460.43 ± 0.6% | | 1.00 | 0.58 | 2.03 |
| imported/sherlock/name-alt2 | 3542 | 9716.45 ± 0.1% | not timed | not timed | 3704.96 ± 0.1% | 42.96 ± 6.5% | not timed | not timed | 9716.19 ± 0.2% | | 1.00 | 2.62 | 226.15 |
| imported/sherlock/name-alt3 | 4507 | 6510.35 ± 0.9% | not timed | not timed | 3607.86 ± 0.1% | 13.42 ± 3.1% | not timed | not timed | 6513.59 ± 0.1% | | 1.00 | 1.80 | 485.18 |
| imported/sherlock/name-alt3-casei | 4593 | 2049.60 ± 11.1% | not timed | not timed | 332.08 ± 0.8% | 8.38 ± 3.2% | not timed | not timed | 2102.84 ± 4.1% | | 0.97 | 6.17 | 244.69 |
| imported/sherlock/name-alt4 | 3686 | 7304.43 ± 0.2% | not timed | not timed | 3933.99 ± 0.1% | 40.60 ± 43.6% | not timed | not timed | 7319.93 ± 1.6% | | 1.00 | 1.86 | 179.92 |
| imported/sherlock/name-alt4-casei | 4254 | 4064.81 ± 3.5% | not timed | not timed | 2873.56 ± 0.4% | 25.22 ± 0.4% | not timed | not timed | 4094.57 ± 1.3% | | 0.99 | 1.41 | 161.16 |
| imported/sherlock/name-alt5 | 4028 | 6815.72 ± 0.0% | not timed | not timed | 3663.38 ± 0.1% | 29.39 ± 2.5% | not timed | not timed | 6817.34 ± 0.0% | | 1.00 | 1.86 | 231.91 |
| imported/sherlock/name-alt5-casei | 4104 | 5013.05 ± 1.4% | not timed | not timed | 2402.31 ± 0.3% | 18.29 ± 0.1% | not timed | not timed | 5027.01 ± 0.5% | | 1.00 | 2.09 | 274.04 |
| imported/sherlock/no-match-uncommon | 0 | 24713.50 ± 0.0% | not timed | not timed | 20384.69 ± 0.0% | 36065.50 ± 0.1% | not timed | not timed | 24709.36 ± 0.1% | | 1.00 | 1.21 | 0.69 |
| imported/sherlock/no-match-common | 0 | 23266.83 ± 0.1% | not timed | not timed | 20384.45 ± 0.0% | 1215.69 ± 1.5% | not timed | not timed | 23265.75 ± 0.3% | | 1.00 | 1.14 | 19.14 |
| imported/sherlock/no-match-really-common | 0 | 18780.21 ± 0.1% | not timed | not timed | 19743.40 ± 2.6% | 1206.37 ± 1.3% | not timed | not timed | 18786.25 ± 0.2% | | 1.00 | 0.95 | 15.57 |
| imported/sherlock/the-lower | 21654 | 2367.00 ± 3.8% | not timed | not timed | 2923.06 ± 2.5% | 285.40 ± 21.3% | not timed | not timed | 2418.72 ± 2.9% | | 0.98 | 0.81 | 8.29 |
| imported/sherlock/the-upper | 2223 | 13730.40 ± 1.3% | not timed | not timed | 15320.51 ± 2.4% | 3054.10 ± 17.0% | not timed | not timed | 13754.59 ± 1.0% | | 1.00 | 0.90 | 4.50 |
| imported/sherlock/the-casei | 23961 | 2025.59 ± 5.3% | not timed | not timed | 1374.68 ± 1.7% | 48.53 ± 20.0% | not timed | not timed | 2070.02 ± 3.1% | | 0.98 | 1.47 | 41.74 |
| imported/sherlock/everything-greedy | 581881 | 312.29 ± 0.8% | not timed | not timed | 189.44 ± 0.1% | 32.57 ± 26.1% | not timed | not timed | 313.43 ± 0.8% | | 1.00 | 1.65 | 9.59 |
| imported/sherlock/everything-greedy-nl | 594933 | 508.61 ± 0.0% | not timed | not timed | 244.02 ± 0.1% | 44.98 ± 0.3% | not timed | not timed | 508.44 ± 0.1% | | 1.00 | 2.08 | 11.31 |
| imported/sherlock/letters | 447175 | 67.04 ± 8.6% | not timed | not timed | 36.63 ± 0.2% | 6.30 ± 16.8% | not timed | not timed | 67.09 ± 0.6% | | 1.00 | 1.83 | 10.65 |
| imported/sherlock/letters-upper | 14180 | 470.96 ± 1.2% | not timed | not timed | 366.17 ± 0.6% | 32.68 ± 29.3% | not timed | not timed | 478.42 ± 0.6% | | 0.98 | 1.29 | 14.41 |
| imported/sherlock/letters-lower | 432995 | 67.96 ± 1.1% | not timed | not timed | 37.79 ± 0.2% | 7.07 ± 17.9% | not timed | not timed | 68.00 ± 0.5% | | 1.00 | 1.80 | 9.61 |
| imported/sherlock/words | 447639 | 110.33 ± 5.6% | not timed | not timed | 88.52 ± 0.1% | 18.11 ± 8.5% | not timed | not timed | 110.49 ± 0.7% | | 1.00 | 1.25 | 6.09 |
| imported/sherlock/before-holmes | 4073 | 11952.66 ± 0.2% | not timed | not timed | 10770.37 ± 0.2% | 30.95 ± 0.3% | not timed | not timed | 11951.02 ± 0.1% | | 1.00 | 1.11 | 386.20 |
| imported/sherlock/before-after-holmes | 2593 | 11991.74 ± 0.2% | not timed | not timed | 11857.28 ± 0.5% | 31.08 ± 0.3% | not timed | not timed | 12045.86 ± 0.2% | | 1.00 | 1.01 | 385.81 |
| imported/sherlock/holmes-cochar-watson | 150 | 5942.54 ± 0.3% | not timed | not timed | 3494.07 ± 0.2% | 40.69 ± 4.7% | not timed | not timed | 5946.32 ± 0.3% | | 1.00 | 1.70 | 146.03 |
| imported/sherlock/holmes-coword-watson | 14309 | 1152.78 ± 0.3% | not timed | not timed | 1120.95 ± 0.2% | 9.01 ± 0.8% | not timed | not timed | 1148.02 ± 0.2% | | 1.00 | 1.03 | 127.90 |
| imported/sherlock/quotes | 14437 | 1778.34 ± 4.3% | not timed | not timed | 1886.65 ± 0.6% | 45.14 ± 0.2% | not timed | not timed | 1775.97 ± 2.2% | | 1.00 | 0.94 | 39.40 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20170.44 ± 0.1% | not timed | not timed | 17336.97 ± 0.0% | 50.66 ± 0.2% | not timed | not timed | 20209.89 ± 0.0% | | 1.00 | 1.16 | 398.17 |
| imported/sherlock/word-ending-n | 35297 | 503.81 ± 1.6% | not timed | not timed | 406.61 ± 0.8% | 31.99 ± 30.8% | not timed | not timed | 508.71 ± 2.7% | | 0.99 | 1.24 | 15.75 |
| imported/sherlock/repeated-class-negation | 2130 | 15781.07 ± 0.4% | not timed | not timed | 14021.84 ± 0.2% | 14.43 ± 0.1% | not timed | not timed | 15808.73 ± 0.3% | | 1.00 | 1.13 | 1093.49 |
| imported/sherlock/ing-suffix | 20547 | 584.03 ± 0.9% | not timed | not timed | 509.14 ± 0.8% | 36.78 ± 0.1% | not timed | not timed | 583.71 ± 1.0% | | 1.00 | 1.15 | 15.88 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1892.84 ± 3.6% | not timed | not timed | 3160.55 ± 1.1% | 26.94 ± 26.7% | not timed | not timed | 1910.22 ± 2.8% | | 0.99 | 0.60 | 70.26 |
| opt/accelerate/whole-line | 239963 | 534.09 ± 0.5% | not timed | not timed | 404.24 ± 0.2% | 102.52 ± 16.4% | not timed | not timed | 533.63 ± 0.3% | | 1.00 | 1.32 | 5.21 |
| opt/accelerate/non-dna | 16745 | 424.84 ± 0.6% | not timed | not timed | 409.08 ± 0.0% | 40.01 ± 27.4% | not timed | not timed | 425.95 ± 0.1% | | 1.00 | 1.04 | 10.62 |
| opt/backtrack/words-english | 40536 | 187.15 ± 2.9% | not timed | not timed | 117.82 ± 0.2% | 25.75 ± 9.1% | not timed | not timed | 187.56 ± 0.5% | | 1.00 | 1.59 | 7.27 |
| opt/fixed-length/too-small-ascii | 0 | 1595.04 ± 0.1% | not timed | not timed | 682.04 ± 0.9% | 98.97 ± 0.3% | not timed | not timed | 1595.11 ± 0.2% | | 1.00 | 2.34 | 16.12 |
| opt/fixed-length/too-big-ascii | 0 | 13823.48 ± 0.1% | not timed | not timed | 5976.46 ± 0.7% | 166.90 ± 0.2% | not timed | not timed | 13805.02 ± 0.1% | | 1.00 | 2.31 | 82.82 |
| opt/fixed-length/go33484-1 | 0 | 2658592.31 ± 0.1% | not timed | not timed | 1150979.94 ± 0.9% | 83932.50 ± 0.2% | not timed | not timed | 2658999.45 ± 0.0% | | 1.00 | 2.31 | 31.68 |
| opt/fixed-length/go33484-2 | 0 | 2658542.27 ± 0.0% | not timed | not timed | 1136055.52 ± 0.6% | 38631.15 ± 1.9% | not timed | not timed | 2659034.57 ± 0.0% | | 1.00 | 2.34 | 68.82 |
| opt/fixed-length/go33484-3 | 0 | 265853.24 ± 0.6% | not timed | not timed | 113272.29 ± 0.6% | 987.35 ± 0.4% | not timed | not timed | 265779.86 ± 0.6% | | 1.00 | 2.35 | 269.26 |
| opt/literal-alt/one-pattern | 1 | 643.05 ± 1.7% | not timed | not timed | 563.36 ± 0.1% | 0.56 ± 0.2% | not timed | not timed | 645.20 ± 1.7% | | 1.00 | 1.14 | 1140.81 |
| opt/onepass/fn-predicate | 916 | 476.38 ± 0.4% | not timed | not timed | 387.15 ± 0.1% | 252.55 ± 14.5% | not timed | not timed | 475.62 ± 0.9% | | 1.00 | 1.23 | 1.89 |
| opt/onepass/first-three-words-english | 35128 | 253.96 ± 1.8% | not timed | not timed | 244.75 ± 0.3% | 100.87 ± 11.2% | not timed | not timed | 256.12 ± 1.8% | | 0.99 | 1.04 | 2.52 |
| opt/prefilter/literal-english | 1 | 23796.53 ± 0.1% | not timed | not timed | 20380.71 ± 0.1% | 17530.41 ± 0.1% | not timed | not timed | 23802.03 ± 0.1% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 13987.07 ± 0.1% | not timed | not timed | 4078.31 ± 0.1% | 42.36 ± 0.2% | not timed | not timed | 13983.58 ± 0.1% | | 1.00 | 3.43 | 330.19 |
| opt/prefilter/literal-russian | 1 | 24679.34 ± 0.0% | not timed | not timed | 20370.46 ± 0.0% | 3165.42 ± 0.1% | not timed | not timed | 24677.74 ± 0.1% | | 1.00 | 1.21 | 7.80 |
| opt/prefilter/literal-casei-russian | 1 | 8129.87 ± 0.1% | not timed | not timed | 3802.90 ± 0.1% | 42.60 ± 0.1% | not timed | not timed | 8131.79 ± 0.0% | | 1.00 | 2.14 | 190.84 |
| opt/prefilter/rust-functions | 948 | 6907.83 ± 0.7% | not timed | not timed | 10118.65 ± 0.3% | 2133.89 ± 1.1% | not timed | not timed | 6903.70 ± 1.4% | | 1.00 | 0.68 | 3.24 |
| opt/reverse-anchored/word-end | 1 | 38118771.08 ± 0.4% | not timed | not timed | 24571079.06 ± 0.1% | 66.63 ± 2.4% | not timed | not timed | 38166069.12 ± 0.5% | | 1.00 | 1.55 | 572131.86 |
| opt/reverse-inner/holmes | 2593 | 11988.98 ± 0.1% | not timed | not timed | 11863.60 ± 0.0% | 31.03 ± 0.3% | not timed | not timed | 12046.36 ± 0.1% | | 1.00 | 1.01 | 386.38 |
| opt/reverse-inner/email | 47 | 44771.67 ± 0.7% | not timed | not timed | 43365.58 ± 0.9% | 41.31 ± 0.1% | not timed | not timed | 44965.48 ± 2.5% | | 1.00 | 1.03 | 1083.75 |
| opt/reverse-inner/factored-prefix | 3542 | 615.98 ± 0.3% | not timed | not timed | 576.92 ± 0.5% | 16.07 ± 0.1% | not timed | not timed | 615.99 ± 0.2% | | 1.00 | 1.07 | 38.33 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31232.07 ± 0.3% | not timed | not timed | 600.61 ± 0.1% | 97.37 ± 0.2% | not timed | not timed | 31257.73 ± 0.5% | | 1.00 | 52.00 | 320.75 |
| opt/reverse-inner/no-quadratic-forward | 0 | 632.31 ± 5.5% | not timed | not timed | 277.22 ± 0.1% | 30.37 ± 0.2% | not timed | not timed | 705.25 ± 1.4% | | 0.90 | 2.28 | 20.82 |
| opt/reverse-suffix/holmes | 4073 | 11951.56 ± 0.0% | not timed | not timed | 10761.06 ± 0.1% | 31.13 ± 0.3% | not timed | not timed | 11943.48 ± 0.1% | | 1.00 | 1.11 | 383.90 |
| opt/reverse-suffix/no-quadratic | 0 | 31289.57 ± 0.5% | not timed | not timed | 597.04 ± 0.1% | 92.58 ± 0.2% | not timed | not timed | 31309.22 ± 0.2% | | 1.00 | 52.41 | 337.97 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 216.38 ± 2.7% | not timed | not timed | 199.01 ± 0.5% | 17.44 ± 14.2% | not timed | not timed | 215.28 ± 8.8% | | 1.01 | 1.09 | 12.41 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 216.79 ± 4.4% | not timed | not timed | 201.11 ± 0.3% | 16.03 ± 53.0% | not timed | not timed | 214.04 ± 0.3% | | 1.01 | 1.08 | 13.52 |
| reported/i1095-word-repetition/unicode-search | 512 | 259.92 ± 45.3% | not timed | not timed | 0.75 ± 0.9% | 140.08 ± 0.7% | not timed | not timed | 257.16 ± 49.5% | | 1.01 | 348.47 | 1.86 |
| reported/i1095-word-repetition/ascii-search | 256 | 318.94 ± 2.6% | not timed | not timed | 289.03 ± 0.6% | 132.95 ± 9.5% | not timed | not timed | 314.56 ± 0.4% | | 1.01 | 1.10 | 2.40 |
| reported/i13-subset-regex/original-ascii | 4094 | 11344.70 ± 1.0% | not timed | not timed | 4552.68 ± 3.6% | 14.30 ± 0.1% | not timed | not timed | 11447.57 ± 1.9% | | 0.99 | 2.49 | 793.21 |
| reported/i13-subset-regex/original-unicode | 4094 | 11367.48 ± 0.8% | not timed | not timed | 322.78 ± 3.4% | 14.31 ± 0.2% | not timed | not timed | 11445.39 ± 1.9% | | 0.99 | 35.22 | 794.25 |
| reported/i13-subset-regex/big-ascii | 1955 | 10815.34 ± 4.1% | not timed | not timed | 88.32 ± 3.9% | 12.30 ± 0.1% | not timed | not timed | 10785.29 ± 2.5% | | 1.00 | 122.46 | 879.19 |
| reported/i13-subset-regex/big-unicode | 1955 | 10829.45 ± 2.0% | not timed | not timed | 15.82 ± 54.9% | 12.31 ± 0.2% | not timed | not timed | 10783.00 ± 3.7% | | 1.00 | 684.70 | 879.86 |
| reported/i13-subset-regex/huge-ascii | 55 | 9629.32 ± 3.2% | not timed | not timed | 14.82 ± 0.1% | 11.26 ± 0.1% | not timed | not timed | 10144.20 ± 1.2% | | 0.95 | 649.88 | 854.96 |
| reported/i13-subset-regex/huge-unicode | 55 | 10118.69 ± 0.6% | not timed | not timed | 14.84 ± 0.4% | 11.25 ± 0.1% | not timed | not timed | 10099.67 ± 2.1% | | 1.00 | 681.72 | 899.74 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 8.00 ± 0.1% | not timed | not timed | 15.32 ± 0.1% | 11.28 ± 1.1% | not timed | not timed | 7.98 ± 0.1% | | 1.00 | 0.52 | 0.71 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 8.01 ± 0.1% | not timed | not timed | 15.07 ± 0.5% | 11.27 ± 0.1% | not timed | not timed | 7.98 ± 0.0% | | 1.00 | 0.53 | 0.71 |
| reported/i787-keywords/ascii | 5674 | 580.70 ± 0.9% | not timed | not timed | 125.09 ± 0.1% | 8.91 ± 0.1% | not timed | not timed | 580.82 ± 0.8% | | 1.00 | 4.64 | 65.16 |
| reported/i787-keywords/opt-ascii | 5674 | 584.28 ± 3.2% | not timed | not timed | 303.05 ± 0.7% | 14.71 ± 21.9% | not timed | not timed | 584.05 ± 1.5% | | 1.00 | 1.93 | 39.72 |
| slow/quadratic-regex-1x | 100 | 8.30 ± 0.5% | not timed | not timed | 5.75 ± 0.2% | 0.06 ± 0.8% | not timed | not timed | 8.32 ± 0.1% | | 1.00 | 1.44 | 141.55 |
| slow/quadratic-regex-2x | 199 | 3.76 ± 0.2% | not timed | not timed | 3.06 ± 0.2% | 0.02 ± 0.3% | not timed | not timed | 3.75 ± 0.2% | | 1.00 | 1.23 | 245.82 |
| slow/quadratic-haystack-1x | 100 | 33.17 ± 2.1% | not timed | not timed | 12.39 ± 0.1% | 1.23 ± 8.5% | not timed | not timed | 33.21 ± 3.4% | | 1.00 | 2.68 | 26.97 |
| slow/quadratic-haystack-2x | 200 | 30.30 ± 2.8% | not timed | not timed | 6.14 ± 0.1% | 0.66 ± 6.1% | not timed | not timed | 29.95 ± 0.8% | | 1.01 | 4.93 | 46.21 |
| unicode/codepoints/any-one | 1112064 | 404.47 ± 0.7% | not timed | not timed | 259.40 ± 0.1% | 20.12 ± 29.5% | not timed | not timed | 405.05 ± 0.6% | | 1.00 | 1.56 | 20.10 |
| unicode/codepoints/any-all | 4382592 | 279.71 ± 0.5% | not timed | not timed | 260.87 ± 0.2% | 163.12 ± 0.6% | not timed | not timed | 279.96 ± 0.3% | | 1.00 | 1.07 | 1.71 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.30 ± 3.5% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 624.41 ± 0.8% | not timed | not timed | 595.18 ± 0.4% | 177.92 ± 1.7% | not timed | not timed | 622.56 ± 0.7% | | 1.00 | 1.05 | 3.51 |
| unicode/overlapping-words/ascii | 6156 | 63.70 ± 0.3% | not timed | not timed | 49.28 ± 0.2% | 5.27 ± 1.1% | not timed | not timed | 63.83 ± 0.5% | | 1.00 | 1.29 | 12.09 |
| unicode/overlapping-words/english | 6156 | 18.29 ± 0.3% | not timed | not timed | 4.42 ± 0.1% | 3.16 ± 0.7% | not timed | not timed | 16.38 ± 0.4% | | 1.12 | 4.13 | 5.78 |
| unicode/overlapping-words/russian | 5710 | 8.24 ± 8.0% | not timed | not timed | 4.14 ± 0.3% | 7.49 ± 21.0% | not timed | not timed | 7.48 ± 0.4% | | 1.10 | 1.99 | 1.10 |
| unicode/word/boundary-any-english | 450561 | 143.31 ± 7.9% | not timed | not timed | 86.43 ± 0.1% | 16.30 ± 6.9% | not timed | not timed | 143.75 ± 1.2% | | 1.00 | 1.66 | 8.79 |
| unicode/word/boundary-long-english | 3466 | 626.76 ± 0.7% | not timed | not timed | 584.72 ± 0.9% | 42.32 ± 1.2% | not timed | not timed | 628.61 ± 0.7% | | 1.00 | 1.07 | 14.81 |
| unicode/word/around-holmes-english | 27 | 22410.73 ± 0.1% | not timed | not timed | 20158.21 ± 0.1% | 28.84 ± 0.4% | not timed | not timed | 22401.92 ± 0.1% | | 1.00 | 1.11 | 777.08 |
| wild/bibleref/long | 874 | 591.76 ± 0.3% | not timed | not timed | 567.31 ± 0.5% | 9.30 ± 0.3% | not timed | not timed | 591.66 ± 0.2% | | 1.00 | 1.04 | 63.65 |
| wild/bibleref/short | 30 | 36.04 ± 6.5% | not timed | not timed | 35.87 ± 0.8% | 19.23 ± 3.4% | not timed | not timed | 36.17 ± 7.4% | | 1.00 | 1.00 | 1.87 |
| wild/bibleref/line | 874 | 553.94 ± 0.3% | not timed | not timed | 252.38 ± 0.1% | 11.05 ± 0.2% | not timed | not timed | 555.34 ± 0.3% | | 1.00 | 2.19 | 50.14 |
| wild/caddy/caddy | 6 | 569.98 ± 2.6% | not timed | not timed | 291.69 ± 0.1% | 81.02 ± 9.1% | not timed | not timed | 579.54 ± 1.5% | | 0.98 | 1.95 | 7.03 |
| wild/dot-star-capture/rust-src-tools | 6 | 1561.82 ± 0.5% | not timed | not timed | 387.20 ± 0.3% | 17.74 ± 0.1% | not timed | not timed | 1566.00 ± 0.4% | | 1.00 | 4.03 | 88.05 |
| wild/ruff/noqa | 84 | 545.18 ± 0.2% | not timed | not timed | 499.42 ± 0.1% | 22.74 ± 2.1% | not timed | not timed | 545.40 ± 0.1% | | 1.00 | 1.09 | 23.97 |
| wild/ruff/unnecessary-coding-comment | 16 | 1102.66 ± 0.6% | not timed | not timed | 748.11 ± 0.2% | 172.14 ± 4.3% | not timed | not timed | 1105.36 ± 0.7% | | 1.00 | 1.47 | 6.41 |
| wild/ruff/string-quote-prefix | 2972 | 1679.37 ± 1.8% | not timed | not timed | 436.93 ± 0.1% | 432.60 ± 30.1% | not timed | not timed | 1672.50 ± 1.0% | | 1.00 | 3.84 | 3.88 |
| wild/ruff/space-around-operator | 1224378 | 285.77 ± 2.0% | not timed | not timed | 231.07 ± 0.1% | 22.85 ± 1.6% | not timed | not timed | 286.09 ± 2.0% | | 1.00 | 1.24 | 12.51 |
| wild/ruff/shebang | 282 | 1176.06 ± 0.6% | not timed | not timed | 390.68 ± 0.4% | 136.11 ± 11.0% | not timed | not timed | 1175.04 ± 0.5% | | 1.00 | 3.01 | 8.64 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15772.39 ± 0.9% | not timed | not timed | 14446.61 ± 0.1% | 8386.17 ± 1.4% | not timed | not timed | 15819.00 ± 0.7% | | 1.00 | 1.09 | 1.88 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15244.48 ± 0.4% | not timed | not timed | 13933.08 ± 0.4% | 8057.73 ± 1.4% | not timed | not timed | 15271.67 ± 0.2% | | 1.00 | 1.09 | 1.89 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15428.24 ± 0.6% | not timed | not timed | 14337.62 ± 0.2% | 8164.98 ± 1.0% | not timed | not timed | 15462.95 ± 0.4% | | 1.00 | 1.08 | 1.89 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9750.44 ± 4.7% | not timed | not timed | 14387.57 ± 0.2% | 8205.17 ± 18.4% | not timed | not timed | 9753.06 ± 0.3% | | 1.00 | 0.68 | 1.19 |
| wild/url/search | 234965 | 486.85 ± 0.9% | not timed | not timed | 76.17 ± 0.1% | 3.02 ± 0.8% | not timed | not timed | 487.77 ± 0.9% | | 1.00 | 6.39 | 161.36 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 15.5% | not timed | not timed | 0.01 ± 1.9% | 0.01 ± 22.6% | not timed | not timed | 0.03 ± 2.5% | | 1.00 | 3.35 | 4.18 |
| dictionary/compile/english-15 | 1 | 0.41 ± 2.9% | not timed | not timed | 0.08 ± 1.4% | 0.13 ± 6.8% | not timed | not timed | 0.41 ± 3.4% | | 1.00 | 5.27 | 3.14 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.28 ± 3.6% | not timed | not timed | 0.02 ± 1.2% | 40.78 ± 7.3% | not timed | not timed | 0.28 ± 19.1% | | 0.99 | 13.11 | 0.0069 |
| reported/i1095-word-repetition/ascii-compile | 1 | 61.07 ± 2.3% | not timed | not timed | 12.53 ± 0.3% | 67.00 ± 16.5% | not timed | not timed | 61.87 ± 8.7% | | 0.99 | 4.87 | 0.91 |
| reported/i787-keywords/compile | 1 | 40.68 ± 4.9% | not timed | not timed | 2.60 ± 0.7% | 20.97 ± 30.1% | not timed | not timed | 40.48 ± 2.6% | | 1.01 | 15.67 | 1.94 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 399.69 ± 2.7% | not timed | not timed | 148.33 ± 0.4% | 696.90 ± 19.1% | not timed | not timed | 405.70 ± 11.3% | | 0.99 | 2.69 | 0.57 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 51.52 ± 3.9% | not timed | not timed | 4.88 ± 0.9% | 52.91 ± 10.6% | not timed | not timed | 52.96 ± 7.7% | | 0.97 | 10.55 | 0.97 |
| unicode/compile/one-letter | 53 | 8.15 ± 3.5% | not timed | not timed | 5.55 ± 0.5% | 80.07 ± 4.1% | not timed | not timed | 8.14 ± 3.7% | | 1.00 | 1.47 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.24 ± 16.0% | not timed | not timed | 0.11 ± 0.5% | 76.28 ± 10.0% | not timed | not timed | 1.32 ± 12.2% | | 0.94 | 10.98 | 0.0162 |
| unicode/compile/fifty-letters-ascii | 1 | 261.26 ± 4.1% | not timed | not timed | 60.07 ± 0.1% | 239.57 ± 20.0% | not timed | not timed | 264.90 ± 4.0% | | 0.99 | 4.35 | 1.09 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 406.15 ± 3.6% | not timed | not timed | 44.93 ± 3.1% | 789.43 ± 10.3% | not timed | not timed | 415.48 ± 8.2% | | 0.98 | 9.04 | 0.51 |
| unicode/compile/match-every-line-ascii | 4 | 707.54 ± 3.3% | not timed | not timed | 179.87 ± 0.2% | 774.49 ± 7.6% | not timed | not timed | 725.50 ± 15.2% | | 0.98 | 3.93 | 0.91 |
| unicode/compile/negated-class-matches-codepoint | 1 | 340.35 ± 2.8% | not timed | not timed | 47.19 ± 3.6% | 1488.69 ± 1.7% | not timed | not timed | 349.57 ± 3.2% | | 0.97 | 7.21 | 0.23 |
| wild/bibleref/compile | 3 | 7.04 ± 3.9% | not timed | not timed | 2.42 ± 0.7% | 39.14 ± 13.5% | not timed | not timed | 7.20 ± 3.0% | | 0.98 | 2.90 | 0.18 |
| wild/url/compile | 1 | 0.71 ± 1.0% | not timed | not timed | 0.16 ± 0.9% | 0.49 ± 23.9% | not timed | not timed | 0.71 ± 2.6% | | 1.01 | 4.56 | 1.44 |

