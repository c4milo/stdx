# bench-regex

| Field | Value |
|---|---|
| Commit | 793beb4 |
| Version | v0.10.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261207.209.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/48990963291 |
| Date | 2026-12-12 |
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
| literal: a word | 217 | 19406.18 ± 2.7% | 10674.03 ± 0.7% | 29.19 ± 0.3% | 18288.16 ± 1.0% | 9085.33 ± 11.5% | 17.63 ± 0.2% | 86.14 ± 0.3% | 19402.54 ± 2.0% | 1.82 | 1.00 | 1.06 | 2.14 |
| literal: a word that is not there | 0 | 21818.82 ± 3.3% | 9783.13 ± 1.0% | 29.15 ± 0.0% | 19770.16 ± 2.3% | 29285.93 ± 4.4% | 17.44 ± 0.2% | 81.95 ± 0.4% | 21647.78 ± 1.8% | 2.23 | 1.01 | 1.10 | 0.75 |
| literal: one of four words | 661 | 6448.29 ± 0.5% | 1777.72 ± 0.3% | 15.64 ± 0.5% | 3949.63 ± 0.3% | 21.87 ± 0.1% | 5.30 ± 0.1% | 6.71 ± 0.1% | 6449.26 ± 0.3% | 3.63 | 1.00 | 1.63 | 294.82 |
| literal: a word in any case | 217 | 14245.53 ± 0.7% | 1909.41 ± 0.5% | 21.84 ± 0.1% | 3965.75 ± 0.4% | 38.05 ± 0.4% | refused | differs | 14292.12 ± 0.4% | 7.46 | 1.00 | 3.59 | 374.39 |
| literal: an href attribute | 33 | 15608.65 ± 0.9% | 612.05 ± 1.2% | 27.06 ± 0.3% | 16890.48 ± 0.7% | 2258.49 ± 5.9% | 13.45 ± 0.3% | 75.32 ± 0.1% | 15571.94 ± 1.0% | 25.50 | 1.00 | 0.92 | 6.91 |
| literal: a word, second text | 123 | 19603.93 ± 4.4% | 4539.03 ± 0.3% | 28.64 ± 0.2% | 18181.25 ± 0.8% | 7544.74 ± 5.1% | 19.69 ± 0.6% | 68.89 ± 0.2% | 19549.38 ± 1.0% | 4.32 | 1.00 | 1.08 | 2.60 |
| class: two capitalized words | 1331 | 1155.38 ± 1.1% | 603.63 ± 0.6% | 27.17 ± 0.2% | 585.12 ± 0.2% | 40.57 ± 0.8% | 14.98 ± 0.3% | 68.49 ± 0.1% | 1157.83 ± 1.1% | 1.91 | 1.00 | 1.97 | 28.48 |
| class: a word that ends in ing | 3399 | 576.38 ± 0.5% | 575.68 ± 0.3% | 18.68 ± 0.2% | 547.99 ± 0.1% | 29.65 ± 8.5% | 8.23 ± 0.2% | 18.22 ± 0.6% | 506.63 ± 0.3% | 1.00 | 1.14 | 1.05 | 19.44 |
| class: a word in capitals | 2332 | 1539.23 ± 0.5% | 606.22 ± 0.4% | 28.52 ± 0.4% | 572.77 ± 0.2% | 43.49 ± 3.5% | 17.24 ± 0.3% | 83.39 ± 0.6% | 1536.29 ± 0.4% | 2.54 | 1.00 | 2.69 | 35.39 |
| class: a number | 8288 | 2570.85 ± 0.3% | 850.14 ± 0.2% | 28.01 ± 0.3% | 1728.05 ± 0.1% | 42.93 ± 9.1% | 0.57 ± 0.1% | 56.81 ± 0.1% | 2597.59 ± 0.9% | 3.02 | 0.99 | 1.49 | 59.88 |
| class: two capitalized words, second text | 5359 | 520.83 ± 0.2% | 527.75 ± 0.1% | 24.60 ± 0.2% | 485.56 ± 0.0% | 35.32 ± 15.4% | 16.66 ± 0.6% | 63.61 ± 0.2% | 520.21 ± 0.4% | 0.99 | 1.00 | 1.07 | 14.75 |
| other: a word between two words | 6104 | 778.75 ± 0.2% | 600.12 ± 0.2% | 24.61 ± 0.5% | 726.29 ± 0.2% | 109.63 ± 8.2% | 11.34 ± 0.0% | 69.45 ± 0.1% | 779.16 ± 0.3% | 1.30 | 1.00 | 1.07 | 7.10 |
| other: a number before a unit, second text | 1481 | 6166.62 ± 0.6% | 1132.63 ± 0.1% | 27.45 ± 0.0% | 5660.35 ± 0.8% | 40.75 ± 0.3% | 17.75 ± 0.4% | 66.70 ± 0.4% | 6158.56 ± 0.5% | 5.44 | 1.00 | 1.09 | 151.33 |
| other: a heading's start tag | 110 | 14141.85 ± 0.9% | 744.72 ± 0.5% | 28.22 ± 0.4% | 1709.98 ± 0.4% | 1584.11 ± 8.1% | 16.38 ± 0.3% | 88.47 ± 0.3% | 14141.73 ± 0.6% | 18.99 | 1.00 | 8.27 | 8.93 |
| other: a whole word | 217 | 16167.34 ± 1.1% | 601.10 ± 0.3% | 29.12 ± 0.9% | 14596.99 ± 0.7% | 49.35 ± 0.4% | 13.79 ± 0.1% | 55.49 ± 0.3% | 16238.76 ± 0.9% | 26.90 | 1.00 | 1.11 | 327.60 |
| other: a line's first word, second text | 3716 | 2589.95 ± 0.5% | 592.16 ± 0.2% | 30.64 ± 0.2% | 1722.09 ± 0.5% | 63.01 ± 7.2% | refused | refused | 2595.35 ± 0.8% | 4.37 | 1.00 | 1.50 | 41.10 |
| other: fourteen octets before an x | 87 | 21771.94 ± 1.5% | 240.05 ± 0.2% | 7.58 ± 0.0% | 4016.81 ± 0.6% | 10.65 ± 0.2% | differs | 17.62 ± 0.2% | 21679.30 ± 6.2% | 90.70 | 1.00 | 5.42 | 2044.48 |
| other: a Greek word | 21815 | 531.25 ± 0.3% | 424.00 ± 0.3% | 38.79 ± 0.1% | 289.29 ± 0.2% | 49.36 ± 11.4% | differs | refused | 531.12 ± 0.6% | 1.25 | 1.00 | 1.84 | 10.76 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.66 ± 0.2% | 29.70 ± 0.3% | 1.00 ± 0.6% | 19.76 ± 0.6% | 2.77 ± 0.7% | differs | 4.00 ± 0.2% | 29.69 ± 0.4% | 1.00 | 1.00 | 1.50 | 10.70 |
| a UUID | 32895 | 24.50 ± 0.1% | 24.34 ± 0.1% | 0.83 ± 0.3% | 15.12 ± 0.4% | 3.10 ± 1.1% | 0.72 ± 0.4% | 3.60 ± 0.3% | 24.30 ± 0.3% | 1.01 | 1.01 | 1.62 | 7.91 |
| an IPv4 address | 33176 | 39.09 ± 0.6% | 39.03 ± 0.4% | 2.27 ± 0.2% | 28.97 ± 0.6% | 6.64 ± 0.1% | differs | 4.12 ± 0.1% | 38.85 ± 0.3% | 1.00 | 1.01 | 1.35 | 5.89 |
| a date and time | 32954 | 34.46 ± 0.3% | 34.36 ± 0.1% | 1.59 ± 0.3% | 21.16 ± 0.4% | 7.05 ± 0.2% | 1.20 ± 0.1% | 7.03 ± 0.8% | 34.35 ± 0.1% | 1.00 | 1.00 | 1.63 | 4.89 |
| a field path | 32606 | 33.06 ± 0.2% | 33.14 ± 0.3% | 1.13 ± 0.2% | 23.02 ± 0.2% | 3.50 ± 0.3% | differs | 2.89 ± 0.4% | 33.14 ± 0.4% | 1.00 | 1.00 | 1.44 | 9.43 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 10.67 ± 0.3% | 10.70 ± 0.4% | 10.66 ± 0.3% | 11.46 ± 0.1% | 4.97 ± 1.3% | 0.92 ± 0.5% | none | 10.71 ± 0.5% | 1.00 | 1.00 | 0.93 | 2.15 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 222.23 ± 0.6% | 222.02 ± 1.2% | 270.07 ± 0.4% | 86.04 ± 0.7% | 220.31 ± 1.2% | 474.26 ± 1.3% | 3760.58 ± 2.5% | 221.22 ± 0.6% | 1.00 | 1.00 | 2.58 | 1.01 |
| a UUID | 62 | 154.38 ± 1.9% | 154.35 ± 1.0% | 176.39 ± 0.5% | 45.94 ± 0.9% | 98.76 ± 1.4% | 187.63 ± 2.8% | 4469.09 ± 0.5% | 153.29 ± 0.7% | 1.00 | 1.01 | 3.36 | 1.56 |
| an IPv4 address | 29 | 398.77 ± 0.7% | 399.92 ± 0.5% | 575.53 ± 1.0% | 77.20 ± 0.8% | 130.47 ± 1.1% | 292.34 ± 0.5% | 7625.97 ± 0.4% | 398.34 ± 0.6% | 1.00 | 1.00 | 5.17 | 3.06 |
| a date and time | 56 | 275.33 ± 0.4% | 275.78 ± 0.2% | 349.11 ± 0.2% | 72.14 ± 0.6% | 134.67 ± 1.8% | 320.43 ± 3.9% | 4942.96 ± 0.7% | 275.97 ± 0.2% | 1.00 | 1.00 | 3.82 | 2.04 |
| a field path | 39 | 225.46 ± 2.0% | 224.12 ± 1.7% | 276.01 ± 0.5% | 79.07 ± 1.5% | 201.86 ± 2.2% | 500.04 ± 5.4% | 4812.76 ± 0.7% | 226.56 ± 1.7% | 1.01 | 1.00 | 2.85 | 1.12 |
| literal: a word | 7 | 540.78 ± 0.6% | 574.00 ± 0.6% | 1027.54 ± 0.6% | 506.08 ± 0.4% | 624.33 ± 2.6% | 945.59 ± 0.7% | 29568.76 ± 0.1% | 540.45 ± 0.6% | 0.94 | 1.00 | 1.07 | 0.87 |
| literal: a word that is not there | 8 | 513.94 ± 0.7% | 550.12 ± 0.2% | 955.16 ± 0.2% | 462.07 ± 0.1% | 595.25 ± 2.3% | 892.25 ± 0.7% | 28438.90 ± 0.1% | 514.56 ± 0.4% | 0.93 | 1.00 | 1.11 | 0.86 |
| literal: one of four words | 26 | 221.31 ± 0.5% | 337.77 ± 0.4% | 458.68 ± 0.8% | 49.65 ± 0.8% | 237.57 ± 2.7% | 365.50 ± 0.4% | 15386.18 ± 0.1% | 221.57 ± 0.4% | 0.66 | 1.00 | 4.46 | 0.93 |
| literal: a word in any case | 11 | 415.49 ± 0.3% | 440.65 ± 0.5% | 664.35 ± 0.2% | 15.87 ± 1.7% | 640.89 ± 0.6% | refused | 23215.45 ± 0.5% | 415.34 ± 0.4% | 0.94 | 1.00 | 26.19 | 0.65 |
| literal: an href attribute | 12 | 290.88 ± 0.5% | 299.93 ± 0.3% | 390.97 ± 0.7% | 44.50 ± 1.0% | 495.78 ± 2.0% | 763.55 ± 0.5% | 21511.97 ± 0.2% | 290.57 ± 0.2% | 0.97 | 1.00 | 6.54 | 0.59 |
| literal: a word, second text | 10 | 472.15 ± 0.4% | 510.70 ± 0.3% | 842.01 ± 0.2% | 416.51 ± 1.0% | 532.59 ± 1.4% | 788.76 ± 0.5% | 26478.45 ± 0.3% | 472.49 ± 0.4% | 0.92 | 1.00 | 1.13 | 0.89 |
| class: two capitalized words | 23 | 413.37 ± 0.6% | 442.33 ± 0.5% | 666.38 ± 0.3% | 100.09 ± 1.2% | 502.87 ± 1.6% | 738.28 ± 0.4% | 6339.49 ± 0.1% | 412.72 ± 0.4% | 0.93 | 1.00 | 4.13 | 0.82 |
| class: a word that ends in ing | 9 | 496.76 ± 0.3% | 559.23 ± 0.2% | 1002.03 ± 0.1% | 132.13 ± 0.7% | 754.92 ± 0.7% | 1098.97 ± 0.7% | 15694.36 ± 0.1% | 497.19 ± 0.2% | 0.89 | 1.00 | 3.76 | 0.66 |
| class: a word in capitals | 16 | 465.86 ± 0.3% | 507.22 ± 0.1% | 868.45 ± 0.1% | 134.78 ± 1.1% | 750.24 ± 1.9% | 1017.64 ± 0.4% | 8325.34 ± 0.1% | 465.56 ± 0.4% | 0.92 | 1.00 | 3.46 | 0.62 |
| class: a number | 6 | 583.27 ± 0.2% | 648.72 ± 0.2% | 1316.80 ± 0.1% | 41.62 ± 1.2% | 1399.31 ± 1.1% | 1856.14 ± 1.4% | 22413.40 ± 0.2% | 581.36 ± 0.4% | 0.90 | 1.00 | 14.01 | 0.42 |
| class: two capitalized words, second text | 23 | 413.27 ± 0.5% | 443.03 ± 0.4% | 666.04 ± 0.3% | 100.50 ± 1.0% | 498.75 ± 2.4% | 758.69 ± 0.4% | 6340.16 ± 0.0% | 412.68 ± 0.3% | 0.93 | 1.00 | 4.11 | 0.83 |
| other: a word between two words | 13 | 469.67 ± 0.2% | 484.89 ± 0.3% | 766.15 ± 0.2% | 133.62 ± 1.1% | 500.45 ± 1.5% | 809.47 ± 0.6% | 14547.98 ± 0.1% | 470.09 ± 0.2% | 0.97 | 1.00 | 3.51 | 0.94 |
| other: a number before a unit, second text | 15 | 375.70 ± 0.6% | 413.74 ± 0.8% | 623.92 ± 0.7% | 39.29 ± 1.1% | 631.62 ± 1.0% | 883.31 ± 3.0% | 15131.22 ± 0.1% | 376.10 ± 0.6% | 0.91 | 1.00 | 9.56 | 0.59 |
| other: a heading's start tag | 13 | 306.69 ± 0.6% | 313.07 ± 0.3% | 414.95 ± 0.2% | 43.83 ± 0.3% | 625.99 ± 0.7% | 869.70 ± 0.8% | 17914.80 ± 0.2% | 306.96 ± 0.6% | 0.98 | 1.00 | 7.00 | 0.49 |
| other: a whole word | 11 | 489.47 ± 0.1% | 516.06 ± 0.1% | 850.01 ± 0.2% | 119.58 ± 0.7% | 562.96 ± 1.7% | 826.82 ± 1.1% | 26370.89 ± 0.3% | 489.49 ± 0.1% | 0.95 | 1.00 | 4.09 | 0.87 |
| other: a line's first word, second text | 17 | 477.24 ± 0.4% | 507.51 ± 0.4% | 846.86 ± 0.4% | 128.89 ± 0.3% | 709.21 ± 1.2% | refused | refused | 479.02 ± 0.6% | 0.94 | 1.00 | 3.70 | 0.67 |
| other: fourteen octets before an x | 16 | 100.04 ± 0.2% | 142.66 ± 0.4% | 164.23 ± 0.7% | 15.04 ± 0.5% | 452.87 ± 1.8% | 408.46 ± 0.9% | 12656.93 ± 0.2% | 99.98 ± 0.6% | 0.70 | 1.00 | 6.65 | 0.22 |
| other: a Greek word | 8 | 412.11 ± 0.1% | 550.23 ± 0.6% | 1025.33 ± 0.8% | 58.82 ± 0.3% | 1389.28 ± 1.0% | 1811.00 ± 0.6% | refused | 412.49 ± 0.2% | 0.75 | 1.00 | 7.01 | 0.30 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17318.00 ± 1.4% | not timed | not timed | 16378.46 ± 1.4% | 2085.14 ± 11.3% | not timed | not timed | 17410.25 ± 2.0% | | 0.99 | 1.06 | 8.31 |
| 01-literal/sherlock-casei-en | 522 | 11830.25 ± 2.3% | not timed | not timed | 3592.70 ± 0.2% | 32.53 ± 1.5% | not timed | not timed | 11885.96 ± 1.5% | | 1.00 | 3.29 | 363.69 |
| 01-literal/sherlock-ru | 724 | 17956.86 ± 0.5% | not timed | not timed | 17330.74 ± 0.4% | 1559.92 ± 8.3% | not timed | not timed | 17978.03 ± 0.4% | | 1.00 | 1.04 | 11.51 |
| 01-literal/sherlock-casei-ru | 746 | 6156.68 ± 0.4% | not timed | not timed | 3334.75 ± 0.2% | 31.79 ± 0.8% | not timed | not timed | 6154.22 ± 0.3% | | 1.00 | 1.85 | 193.66 |
| 01-literal/sherlock-zh | 30 | 18283.75 ± 1.0% | not timed | not timed | 18743.77 ± 1.6% | 2640.96 ± 14.2% | not timed | not timed | 18380.57 ± 1.0% | | 0.99 | 0.98 | 6.92 |
| 02-literal-alternate/sherlock-en | 714 | 6113.10 ± 0.2% | not timed | not timed | 3943.70 ± 0.2% | 16.59 ± 0.1% | not timed | not timed | 6110.44 ± 0.3% | | 1.00 | 1.55 | 368.56 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1973.58 ± 1.4% | not timed | not timed | 698.61 ± 0.3% | 11.13 ± 0.1% | not timed | not timed | 1980.97 ± 0.9% | | 1.00 | 2.83 | 177.31 |
| 02-literal-alternate/sherlock-ru | 899 | 5556.13 ± 0.6% | not timed | not timed | 3249.70 ± 0.2% | 22.61 ± 22.1% | not timed | not timed | 5550.07 ± 0.3% | | 1.00 | 1.71 | 245.71 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2055.88 ± 0.5% | not timed | not timed | 1222.61 ± 0.1% | 9.12 ± 0.3% | not timed | not timed | 2055.79 ± 0.5% | | 1.00 | 1.68 | 225.52 |
| 02-literal-alternate/sherlock-zh | 207 | 7335.59 ± 0.6% | not timed | not timed | 4165.24 ± 0.0% | 31.46 ± 0.1% | not timed | not timed | 7344.64 ± 0.3% | | 1.00 | 1.76 | 233.21 |
| 03-date/ascii | 111817 | 132.41 ± 0.8% | not timed | not timed | 95.98 ± 0.5% | 0.20 ± 3.1% | not timed | not timed | 132.89 ± 0.7% | | 1.00 | 1.38 | 654.35 |
| 04-ruff-noqa/real | 84 | 441.23 ± 0.2% | not timed | not timed | 463.79 ± 0.1% | 19.57 ± 1.3% | not timed | not timed | 441.14 ± 0.1% | | 1.00 | 0.95 | 22.55 |
| 04-ruff-noqa/tweaked | 44 | 833.69 ± 0.2% | not timed | not timed | 462.27 ± 0.1% | 362.65 ± 1.0% | not timed | not timed | 832.37 ± 0.1% | | 1.00 | 1.80 | 2.30 |
| 05-lexer-veryl/single | 124800 | 5.49 ± 4.9% | not timed | not timed | 5.10 ± 0.5% | 0.20 ± 2.5% | not timed | not timed | 5.52 ± 2.9% | | 0.99 | 1.08 | 26.87 |
| 06-cloud-flare-redos/original | 107 | 444.17 ± 0.1% | not timed | not timed | 217.15 ± 0.0% | 25.04 ± 0.3% | not timed | not timed | 444.91 ± 0.1% | | 1.00 | 2.05 | 17.74 |
| 06-cloud-flare-redos/simplified-short | 102 | 447.00 ± 0.1% | not timed | not timed | 228.08 ± 0.0% | 26.71 ± 0.2% | not timed | not timed | 447.13 ± 0.1% | | 1.00 | 1.96 | 16.73 |
| 06-cloud-flare-redos/simplified-long | 10000 | 628.06 ± 0.1% | not timed | not timed | 253.39 ± 0.0% | 28.72 ± 0.1% | not timed | not timed | 628.05 ± 0.1% | | 1.00 | 2.48 | 21.87 |
| 07-unicode-character-data/parse-line | 558784 | 239.51 ± 0.5% | not timed | not timed | 169.35 ± 0.1% | 42.85 ± 6.4% | not timed | not timed | 235.53 ± 2.1% | | 1.02 | 1.41 | 5.59 |
| 08-words/all-english | 56691 | 124.85 ± 0.6% | not timed | not timed | 83.15 ± 0.1% | 11.58 ± 7.2% | not timed | not timed | 125.23 ± 0.4% | | 1.00 | 1.50 | 10.78 |
| 08-words/long-english | 839 | 614.18 ± 0.7% | not timed | not timed | 596.43 ± 0.1% | 32.64 ± 12.7% | not timed | not timed | 617.29 ± 0.4% | | 0.99 | 1.03 | 18.82 |
| 09-aws-keys/full | 0 | 996.58 ± 0.2% | not timed | not timed | 462.26 ± 0.1% | 64.51 ± 3.5% | not timed | not timed | 996.87 ± 0.1% | | 1.00 | 2.16 | 15.45 |
| 09-aws-keys/quick | 0 | 967.37 ± 0.4% | not timed | not timed | 981.41 ± 0.4% | 419.23 ± 0.5% | not timed | not timed | 968.42 ± 0.1% | | 1.00 | 0.99 | 2.31 |
| 10-bounded-repeat/letters-en | 1833 | 579.08 ± 1.5% | not timed | not timed | 517.55 ± 0.6% | 19.47 ± 0.2% | not timed | not timed | 578.61 ± 1.0% | | 1.00 | 1.12 | 29.74 |
| 10-bounded-repeat/letters-ru | 3475 | 505.34 ± 1.1% | not timed | not timed | 478.72 ± 0.2% | 21.70 ± 11.9% | not timed | not timed | 505.15 ± 1.4% | | 1.00 | 1.06 | 23.28 |
| 10-bounded-repeat/context | 53 | 107.71 ± 3.4% | not timed | not timed | 66.07 ± 0.5% | 19.82 ± 0.2% | not timed | not timed | 106.94 ± 1.6% | | 1.01 | 1.63 | 5.44 |
| 10-bounded-repeat/capitals | 11 | 634.05 ± 8.4% | not timed | not timed | 615.72 ± 0.1% | 36.50 ± 0.3% | not timed | not timed | 637.41 ± 8.1% | | 0.99 | 1.03 | 17.37 |
| 11-unstructured-to-json/extract | 600 | 90.14 ± 0.5% | not timed | not timed | 77.91 ± 0.5% | 48.99 ± 1.2% | not timed | not timed | 89.54 ± 0.3% | | 1.01 | 1.16 | 1.84 |
| 12-dictionary/single | 1 | 560.45 ± 1.6% | not timed | not timed | 562.24 ± 0.1% | 0.40 ± 0.1% | not timed | not timed | 560.88 ± 1.2% | | 1.00 | 1.00 | 1384.09 |
| 14-quadratic/1x | 100 | 22.38 ± 1.6% | not timed | not timed | 10.03 ± 0.3% | 0.98 ± 3.4% | not timed | not timed | 22.26 ± 1.7% | | 1.01 | 2.23 | 22.85 |
| 14-quadratic/2x | 200 | 19.95 ± 1.0% | not timed | not timed | 5.55 ± 0.4% | 0.53 ± 1.7% | not timed | not timed | 19.85 ± 0.9% | | 1.01 | 3.59 | 37.52 |
| 14-quadratic/10x | 1000 | 12.43 ± 0.3% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 2.0% | not timed | not timed | 12.36 ± 1.1% | | 1.01 | 10.24 | 107.29 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.12 ± 0.6% | not timed | not timed | 0.34 ± 0.8% | 0.55 ± 3.1% | not timed | not timed | 1.12 ± 1.0% | | 1.00 | 3.24 | 2.02 |
| 04-ruff-noqa/compile-real | 1 | 104.52 ± 1.0% | not timed | not timed | 13.80 ± 0.3% | 139.12 ± 3.4% | not timed | not timed | 104.14 ± 0.5% | | 1.00 | 7.58 | 0.75 |
| 05-lexer-veryl/compile-single | 1 | 14.63 ± 2.3% | not timed | not timed | 2.54 ± 1.3% | 6.46 ± 2.1% | not timed | not timed | 14.59 ± 0.9% | | 1.00 | 5.77 | 2.27 |
| 07-unicode-character-data/compile | 1 | 117.69 ± 0.3% | not timed | not timed | 25.69 ± 0.3% | 36.26 ± 2.2% | not timed | not timed | 117.40 ± 1.2% | | 1.00 | 4.58 | 3.25 |
| 09-aws-keys/compile-full | 1 | 54.19 ± 1.6% | not timed | not timed | 8.30 ± 0.5% | 23.37 ± 3.2% | not timed | not timed | 54.29 ± 0.2% | | 1.00 | 6.53 | 2.32 |
| 09-aws-keys/compile-quick | 1 | 183.79 ± 1.0% | not timed | not timed | 46.54 ± 0.2% | 133.04 ± 8.6% | not timed | not timed | 182.50 ± 0.4% | | 1.01 | 3.95 | 1.38 |
| 10-bounded-repeat/compile-context | 1 | 63.35 ± 1.8% | not timed | not timed | 11.17 ± 0.3% | 15.97 ± 3.4% | not timed | not timed | 63.95 ± 1.8% | | 0.99 | 5.67 | 3.97 |
| 10-bounded-repeat/compile-capitals | 1 | 78.68 ± 0.8% | not timed | not timed | 8.10 ± 0.5% | 24.07 ± 2.0% | not timed | not timed | 78.10 ± 0.6% | | 1.01 | 9.71 | 3.27 |
| 11-unstructured-to-json/compile | 1 | 181.00 ± 0.4% | not timed | not timed | 40.56 ± 0.6% | 68.67 ± 2.5% | not timed | not timed | 179.48 ± 1.2% | | 1.01 | 4.46 | 2.64 |
| 12-dictionary/compile-single | 1 | 0.34 ± 1.3% | not timed | not timed | 0.07 ± 0.8% | 0.10 ± 12.3% | not timed | not timed | 0.35 ± 1.0% | | 1.00 | 5.01 | 3.63 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.62 ± 0.4% | not timed | not timed | 6.49 ± 0.2% | 0.55 ± 15.3% | not timed | not timed | 7.59 ± 5.0% | | 1.00 | 1.17 | 13.96 |
| dictionary/search/english-10 | 690 | 379.49 ± 10.1% | not timed | not timed | 167.01 ± 0.6% | 0.00 ± 0.4% | not timed | not timed | 424.81 ± 6.3% | | 0.89 | 2.27 | 134889.95 |
| dictionary/search/english-15 | 15 | 559.47 ± 1.3% | not timed | not timed | 559.86 ± 0.1% | 0.37 ± 0.1% | not timed | not timed | 561.20 ± 2.2% | | 1.00 | 1.00 | 1532.49 |
| folly/awyer-inn-busted | 1 | 21175.70 ± 0.1% | not timed | not timed | 142.08 ± 0.1% | 43.87 ± 0.2% | not timed | not timed | 21150.28 ± 0.0% | | 1.00 | 149.04 | 482.67 |
| folly/literal-never-match-rare | 0 | 21087.03 ± 0.6% | not timed | not timed | 19887.82 ± 0.1% | 40828.87 ± 0.3% | not timed | not timed | 21109.95 ± 0.1% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12850.60 ± 3.4% | not timed | not timed | 19864.60 ± 0.3% | 2179.59 ± 1.2% | not timed | not timed | 12846.40 ± 3.1% | | 1.00 | 0.65 | 5.90 |
| folly/literal-never-match-tricksy | 1 | 8940.97 ± 0.2% | not timed | not timed | 4400.90 ± 0.6% | 2941.50 ± 2.3% | not timed | not timed | 8937.66 ± 0.1% | | 1.00 | 2.03 | 3.04 |
| grep/every-line | 239963 | 1311.11 ± 0.5% | not timed | not timed | 950.20 ± 0.4% | 377.75 ± 16.5% | not timed | not timed | 1316.49 ± 0.5% | | 1.00 | 1.38 | 3.47 |
| grep/long-words-ascii | 5073 | 528.31 ± 0.4% | not timed | not timed | 467.74 ± 0.3% | 46.04 ± 6.2% | not timed | not timed | 527.98 ± 0.2% | | 1.00 | 1.13 | 11.47 |
| imported/leipzig/twain | 811 | 18898.38 ± 1.3% | not timed | not timed | 19528.05 ± 0.5% | 11976.76 ± 10.3% | not timed | not timed | 18986.13 ± 0.5% | | 1.00 | 0.97 | 1.58 |
| imported/leipzig/twain-insensitive | 965 | 9640.85 ± 1.9% | not timed | not timed | 4245.81 ± 0.1% | 37.69 ± 0.4% | not timed | not timed | 9753.70 ± 1.9% | | 0.99 | 2.27 | 255.78 |
| imported/leipzig/shing | 1540 | 14369.90 ± 3.4% | not timed | not timed | 13500.82 ± 0.4% | 34.03 ± 0.1% | not timed | not timed | 14752.94 ± 3.3% | | 0.97 | 1.06 | 422.22 |
| imported/leipzig/huck-saw | 262 | 8222.15 ± 3.1% | not timed | not timed | 5600.53 ± 0.5% | 31.81 ± 0.1% | not timed | not timed | 8371.27 ± 4.9% | | 0.98 | 1.47 | 258.50 |
| imported/leipzig/word-ending-nn | 262 | 604.67 ± 0.5% | not timed | not timed | 615.74 ± 0.4% | 24.89 ± 0.2% | not timed | not timed | 603.45 ± 0.7% | | 1.00 | 0.98 | 24.29 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10228.28 ± 0.8% | not timed | not timed | 4527.06 ± 0.9% | 11.50 ± 1.2% | not timed | not timed | 10303.15 ± 4.6% | | 0.99 | 2.26 | 889.08 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7756.85 ± 1.5% | not timed | not timed | 5480.70 ± 0.2% | 16.92 ± 0.1% | not timed | not timed | 7885.39 ± 2.2% | | 0.98 | 1.42 | 458.56 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4170.47 ± 0.7% | not timed | not timed | 416.61 ± 1.7% | 11.10 ± 0.1% | not timed | not timed | 4175.06 ± 0.9% | | 1.00 | 10.01 | 375.85 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7350.55 ± 3.5% | not timed | not timed | 615.48 ± 0.1% | 11.14 ± 0.0% | not timed | not timed | 7377.43 ± 2.9% | | 1.00 | 11.94 | 660.02 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7155.99 ± 3.6% | not timed | not timed | 615.96 ± 0.0% | 9.74 ± 0.1% | not timed | not timed | 7234.58 ± 3.3% | | 0.99 | 11.62 | 734.86 |
| imported/leipzig/tom-river | 2 | 6467.27 ± 1.2% | not timed | not timed | 5137.64 ± 0.2% | 31.07 ± 0.2% | not timed | not timed | 6571.61 ± 2.0% | | 0.98 | 1.26 | 208.15 |
| imported/leipzig/ing | 78424 | 602.00 ± 0.9% | not timed | not timed | 571.01 ± 0.1% | 28.29 ± 2.9% | not timed | not timed | 601.98 ± 0.8% | | 1.00 | 1.05 | 21.28 |
| imported/leipzig/ing-whitespace | 55248 | 1928.41 ± 1.1% | not timed | not timed | 2074.59 ± 1.2% | 20.56 ± 2.9% | not timed | not timed | 1936.77 ± 1.0% | | 1.00 | 0.93 | 93.77 |
| imported/leipzig/awyer-inn | 209 | 6327.36 ± 1.3% | not timed | not timed | 4278.41 ± 0.2% | 22.70 ± 0.1% | not timed | not timed | 6398.39 ± 1.2% | | 0.99 | 1.48 | 278.75 |
| imported/leipzig/quotes-bounded | 8886 | 2381.99 ± 1.0% | not timed | not timed | 2997.77 ± 0.5% | 38.25 ± 0.1% | not timed | not timed | 2391.07 ± 1.1% | | 1.00 | 0.79 | 62.27 |
| imported/leipzig/non-ascii-alternate | 2 | 12771.44 ± 2.2% | not timed | not timed | 5661.98 ± 0.5% | 50.79 ± 0.1% | not timed | not timed | 12951.11 ± 2.3% | | 0.99 | 2.26 | 251.46 |
| imported/leipzig/math-symbols | 69 | 1984.63 ± 0.6% | not timed | not timed | 619.24 ± 0.0% | 36.56 ± 0.9% | not timed | not timed | 1984.78 ± 1.1% | | 1.00 | 3.20 | 54.29 |
| imported/leipzig/bounded-strings-ending-z | 0 | 576.37 ± 0.2% | not timed | not timed | 617.95 ± 0.1% | 22.57 ± 0.1% | not timed | not timed | 574.21 ± 0.2% | | 1.00 | 0.93 | 25.54 |
| imported/lh3lh3-reb/uri | 17549 | 917.85 ± 0.1% | not timed | not timed | 1068.00 ± 0.1% | 28.46 ± 2.5% | not timed | not timed | 920.05 ± 0.1% | | 1.00 | 0.86 | 32.25 |
| imported/lh3lh3-reb/email | 15057 | 1325.90 ± 0.2% | not timed | not timed | 1155.27 ± 0.2% | 31.02 ± 2.5% | not timed | not timed | 1328.61 ± 0.3% | | 1.00 | 1.15 | 42.75 |
| imported/lh3lh3-reb/date | 668 | 1104.30 ± 0.3% | not timed | not timed | 1029.93 ± 0.3% | 51.13 ± 3.8% | not timed | not timed | 1106.01 ± 0.2% | | 1.00 | 1.07 | 21.60 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 659.88 ± 0.1% | not timed | not timed | 422.88 ± 0.3% | 15.75 ± 1.5% | not timed | not timed | 659.33 ± 0.2% | | 1.00 | 1.56 | 41.90 |
| imported/mariomka/email | 92 | 23654.20 ± 0.9% | not timed | not timed | 29669.29 ± 0.5% | 32.86 ± 0.1% | not timed | not timed | 23741.25 ± 1.3% | | 1.00 | 0.80 | 719.75 |
| imported/mariomka/uri | 5301 | 5547.97 ± 1.7% | not timed | not timed | 6097.61 ± 0.6% | 32.70 ± 0.3% | not timed | not timed | 5584.34 ± 1.1% | | 0.99 | 0.91 | 169.65 |
| imported/mariomka/ip | 5 | 2559.04 ± 2.5% | not timed | not timed | 2965.89 ± 0.1% | 21.00 ± 0.3% | not timed | not timed | 2564.72 ± 3.1% | | 1.00 | 0.86 | 121.84 |
| imported/rsc/no-exponential | 0 | 607.48 ± 0.1% | not timed | not timed | 318.55 ± 0.1% | 23.82 ± 0.1% | not timed | not timed | 606.47 ± 0.0% | | 1.00 | 1.91 | 25.50 |
| imported/rsc/literal | 1 | 2424.77 ± 2.2% | not timed | not timed | 1663.47 ± 7.1% | 188.00 ± 17.6% | not timed | not timed | 2420.52 ± 3.3% | | 1.00 | 1.46 | 12.90 |
| imported/rsc/not-literal | 2 | 882.08 ± 0.2% | not timed | not timed | 724.40 ± 0.8% | 46.06 ± 9.4% | not timed | not timed | 881.96 ± 2.6% | | 1.00 | 1.22 | 19.15 |
| imported/rsc/match-class | 1 | 1726.71 ± 12.0% | not timed | not timed | 1612.55 ± 0.2% | 58.89 ± 1.2% | not timed | not timed | 1729.65 ± 0.2% | | 1.00 | 1.07 | 29.32 |
| imported/rsc/match-class-in-range | 1 | 1726.99 ± 3.1% | not timed | not timed | 2399.33 ± 5.5% | 59.83 ± 7.1% | not timed | not timed | 1721.35 ± 0.2% | | 1.00 | 0.72 | 28.86 |
| imported/rsc/match-class-unicode | 1 | 552.07 ± 7.2% | not timed | not timed | 514.85 ± 0.1% | 72.76 ± 1.6% | not timed | not timed | 551.96 ± 0.6% | | 1.00 | 1.07 | 7.59 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1443.75 ± 0.1% | not timed | not timed | 935.21 ± 0.1% | 227.52 ± 0.7% | not timed | not timed | 1448.66 ± 0.2% | | 1.00 | 1.54 | 6.35 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21557.12 ± 0.0% | not timed | not timed | 14191.40 ± 0.1% | 3420.62 ± 0.4% | not timed | not timed | 21688.25 ± 0.1% | | 0.99 | 1.52 | 6.30 |
| imported/rsc/anchored-literal-short-match | 4 | 712.60 ± 1.7% | not timed | not timed | 484.97 ± 0.1% | 85.13 ± 4.5% | not timed | not timed | 717.24 ± 1.7% | | 0.99 | 1.47 | 8.37 |
| imported/rsc/anchored-literal-long-match | 4 | 10739.52 ± 0.7% | not timed | not timed | 7280.70 ± 0.1% | 1233.73 ± 2.3% | not timed | not timed | 10796.28 ± 0.7% | | 0.99 | 1.48 | 8.70 |
| imported/rsc/one-pass-short | 17 | 426.34 ± 6.5% | not timed | not timed | 214.56 ± 0.1% | 31.17 ± 11.2% | not timed | not timed | 428.43 ± 2.0% | | 1.00 | 1.99 | 13.68 |
| imported/rsc/one-pass-short-not | 17 | 280.97 ± 2.5% | not timed | not timed | 225.46 ± 0.1% | 30.13 ± 10.6% | not timed | not timed | 280.94 ± 1.7% | | 1.00 | 1.25 | 9.33 |
| imported/rsc/one-pass-long-prefix | 26 | 379.76 ± 2.3% | not timed | not timed | 281.39 ± 0.5% | 105.17 ± 19.6% | not timed | not timed | 384.27 ± 8.2% | | 0.99 | 1.35 | 3.61 |
| imported/rsc/one-pass-long-prefix-not | 26 | 382.63 ± 2.4% | not timed | not timed | 283.38 ± 0.2% | 64.13 ± 18.8% | not timed | not timed | 385.70 ± 2.2% | | 0.99 | 1.35 | 5.97 |
| imported/rsc/long-needle1 | 31 | 21933.03 ± 0.1% | not timed | not timed | 20100.83 ± 0.1% | 3.77 ± 0.1% | not timed | not timed | 21938.04 ± 0.2% | | 1.00 | 1.09 | 5818.91 |
| imported/rsc/long-needle2 | 31 | 22070.17 ± 0.2% | not timed | not timed | 216.22 ± 0.3% | 3.77 ± 0.2% | not timed | not timed | 22080.12 ± 0.1% | | 1.00 | 102.07 | 5856.18 |
| imported/rsc/easy0-32 | 26 | 1407.17 ± 0.6% | not timed | not timed | 1640.26 ± 4.2% | 149.23 ± 23.6% | not timed | not timed | 1400.54 ± 1.7% | | 1.00 | 0.86 | 9.43 |
| imported/rsc/easy0-1k | 26 | 12954.67 ± 0.3% | not timed | not timed | 12689.74 ± 1.3% | 2308.65 ± 15.9% | not timed | not timed | 12929.54 ± 1.8% | | 1.00 | 1.02 | 5.61 |
| imported/rsc/easy0-32k | 26 | 22655.04 ± 1.7% | not timed | not timed | 20500.10 ± 0.1% | 18716.78 ± 26.8% | not timed | not timed | 22833.48 ± 0.1% | | 0.99 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21449.63 ± 1.8% | not timed | not timed | 19520.70 ± 1.8% | 35475.57 ± 3.2% | not timed | not timed | 21248.06 ± 1.2% | | 1.01 | 1.10 | 0.60 |
| imported/rsc/easy1-32 | 19 | 793.21 ± 2.2% | not timed | not timed | 647.53 ± 0.2% | 129.33 ± 15.4% | not timed | not timed | 812.43 ± 0.2% | | 0.98 | 1.22 | 6.13 |
| imported/rsc/easy1-1k | 19 | 16521.69 ± 2.2% | not timed | not timed | 13289.13 ± 0.4% | 2484.96 ± 17.7% | not timed | not timed | 16626.57 ± 0.1% | | 0.99 | 1.24 | 6.65 |
| imported/rsc/easy1-32k | 19 | 517770.30 ± 0.1% | not timed | not timed | 406261.40 ± 0.6% | 20644.81 ± 21.0% | not timed | not timed | 522763.79 ± 2.4% | | 0.99 | 1.27 | 25.08 |
| imported/rsc/easy1-1mb | 19 | 16535964.52 ± 0.6% | not timed | not timed | 13013542.69 ± 0.4% | 37855.92 ± 1.0% | not timed | not timed | 16715438.85 ± 0.1% | | 0.99 | 1.27 | 436.81 |
| imported/rsc/medium-32 | 27 | 784.34 ± 1.7% | not timed | not timed | 634.01 ± 0.3% | 69.91 ± 12.3% | not timed | not timed | 775.18 ± 0.3% | | 1.01 | 1.24 | 11.22 |
| imported/rsc/medium-1k | 27 | 13968.89 ± 0.5% | not timed | not timed | 11302.58 ± 0.4% | 72.15 ± 0.1% | not timed | not timed | 13804.86 ± 0.1% | | 1.01 | 1.24 | 193.62 |
| imported/rsc/medium-32k | 27 | 434774.69 ± 0.3% | not timed | not timed | 354546.27 ± 0.4% | 48.57 ± 0.1% | not timed | not timed | 431386.49 ± 0.2% | | 1.01 | 1.23 | 8952.29 |
| imported/rsc/medium-1mb | 27 | 13931765.71 ± 0.5% | not timed | not timed | 11357125.51 ± 0.3% | 48.49 ± 0.1% | not timed | not timed | 13906347.47 ± 0.1% | | 1.00 | 1.23 | 287295.59 |
| imported/rsc/hard-32 | 58 | 423.16 ± 2.0% | not timed | not timed | 365.19 ± 0.1% | 49.66 ± 8.3% | not timed | not timed | 424.10 ± 0.2% | | 1.00 | 1.16 | 8.52 |
| imported/rsc/hard-1k | 27 | 13644.73 ± 0.2% | not timed | not timed | 11543.29 ± 0.1% | 39.98 ± 0.1% | not timed | not timed | 13549.75 ± 0.6% | | 1.01 | 1.18 | 341.33 |
| imported/rsc/hard-32k | 27 | 426431.60 ± 0.4% | not timed | not timed | 358818.88 ± 0.1% | 29.46 ± 0.1% | not timed | not timed | 423467.43 ± 0.7% | | 1.01 | 1.19 | 14477.32 |
| imported/rsc/hard-1mb | 51 | 8432568.01 ± 0.1% | not timed | not timed | 7210775.15 ± 0.1% | 29.49 ± 0.1% | not timed | not timed | 8453874.95 ± 0.1% | | 1.00 | 1.17 | 285908.25 |
| imported/rsc/reallyhard0-32 | 58 | 267.52 ± 2.4% | not timed | not timed | 223.56 ± 0.1% | 49.75 ± 8.7% | not timed | not timed | 268.79 ± 0.3% | | 1.00 | 1.20 | 5.38 |
| imported/rsc/reallyhard0-1k | 27 | 584.11 ± 0.8% | not timed | not timed | 583.74 ± 0.1% | 40.84 ± 0.1% | not timed | not timed | 578.74 ± 0.3% | | 1.01 | 1.00 | 14.30 |
| imported/rsc/reallyhard0-32k | 27 | 602.45 ± 0.7% | not timed | not timed | 614.56 ± 0.3% | 29.45 ± 0.1% | not timed | not timed | 600.90 ± 0.3% | | 1.00 | 0.98 | 20.46 |
| imported/rsc/reallyhard0-1mb | 51 | 575.53 ± 0.1% | not timed | not timed | 617.56 ± 0.1% | 29.43 ± 0.2% | not timed | not timed | 570.62 ± 0.8% | | 1.01 | 0.93 | 19.56 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.54 ± 2.0% | not timed | not timed | 196.61 ± 0.1% | 60.27 ± 12.6% | not timed | not timed | 292.32 ± 2.1% | | 1.00 | 1.49 | 4.85 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6962.06 ± 0.2% | not timed | not timed | 5950.08 ± 0.1% | 34.50 ± 0.4% | not timed | not timed | 6978.75 ± 0.2% | | 1.00 | 1.17 | 201.82 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21744.62 ± 0.0% | not timed | not timed | 19141.83 ± 0.1% | 25.13 ± 0.8% | not timed | not timed | 21758.32 ± 0.1% | | 1.00 | 1.14 | 865.40 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21712.69 ± 1.2% | not timed | not timed | 19919.17 ± 0.6% | 25.06 ± 0.8% | not timed | not timed | 21710.45 ± 0.6% | | 1.00 | 1.09 | 866.27 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.12 ± 1.7% | not timed | not timed | 213.85 ± 0.3% | 60.47 ± 13.0% | not timed | not timed | 285.08 ± 1.7% | | 1.00 | 1.33 | 4.72 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5887.95 ± 0.1% | not timed | not timed | 6241.71 ± 0.3% | 34.35 ± 1.4% | not timed | not timed | 5867.97 ± 0.0% | | 1.00 | 0.94 | 171.41 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21078.86 ± 0.1% | not timed | not timed | 19212.94 ± 0.1% | 24.96 ± 1.0% | not timed | not timed | 21056.29 ± 0.1% | | 1.00 | 1.10 | 844.53 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21169.67 ± 2.2% | not timed | not timed | 19487.50 ± 1.2% | 25.13 ± 0.1% | not timed | not timed | 21142.72 ± 0.9% | | 1.00 | 1.09 | 842.44 |
| imported/sherlock/name-sherlock | 776 | 19652.62 ± 2.1% | not timed | not timed | 18430.54 ± 1.4% | 10103.21 ± 26.6% | not timed | not timed | 19685.45 ± 2.0% | | 1.00 | 1.07 | 1.95 |
| imported/sherlock/name-holmes | 2766 | 14652.25 ± 1.6% | not timed | not timed | 15544.19 ± 0.8% | 3145.46 ± 16.0% | not timed | not timed | 14845.28 ± 1.4% | | 0.99 | 0.94 | 4.66 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19685.62 ± 1.9% | not timed | not timed | 18499.53 ± 0.2% | 8094.01 ± 17.0% | not timed | not timed | 19716.38 ± 1.9% | | 1.00 | 1.06 | 2.43 |
| imported/sherlock/name-sherlock-casei | 816 | 15416.98 ± 0.3% | not timed | not timed | 4022.32 ± 0.1% | 32.58 ± 0.4% | not timed | not timed | 15420.69 ± 0.4% | | 1.00 | 3.83 | 473.22 |
| imported/sherlock/name-holmes-casei | 2802 | 9376.91 ± 4.2% | not timed | not timed | 3312.86 ± 0.1% | 37.60 ± 0.1% | not timed | not timed | 9360.75 ± 2.8% | | 1.00 | 2.83 | 249.39 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12261.21 ± 0.3% | not timed | not timed | 3955.84 ± 0.2% | 32.54 ± 0.2% | not timed | not timed | 12267.12 ± 0.3% | | 1.00 | 3.10 | 376.79 |
| imported/sherlock/name-whitespace | 1461 | 15344.68 ± 1.4% | not timed | not timed | 14495.27 ± 0.4% | 6592.86 ± 17.1% | not timed | not timed | 15351.90 ± 1.3% | | 1.00 | 1.06 | 2.33 |
| imported/sherlock/name-alt1 | 1142 | 11596.02 ± 0.5% | not timed | not timed | 16309.91 ± 1.2% | 4170.18 ± 15.4% | not timed | not timed | 11594.40 ± 2.3% | | 1.00 | 0.71 | 2.78 |
| imported/sherlock/name-alt2 | 3542 | 8854.58 ± 0.3% | not timed | not timed | 3826.53 ± 0.1% | 31.31 ± 0.2% | not timed | not timed | 8831.60 ± 0.4% | | 1.00 | 2.31 | 282.81 |
| imported/sherlock/name-alt3 | 4507 | 5560.90 ± 0.5% | not timed | not timed | 3631.40 ± 0.1% | 9.95 ± 2.3% | not timed | not timed | 5565.28 ± 0.4% | | 1.00 | 1.53 | 558.88 |
| imported/sherlock/name-alt3-casei | 4593 | 1526.66 ± 1.8% | not timed | not timed | 284.36 ± 0.1% | 6.48 ± 0.2% | not timed | not timed | 1525.88 ± 1.3% | | 1.00 | 5.37 | 235.52 |
| imported/sherlock/name-alt4 | 3686 | 6410.86 ± 0.2% | not timed | not timed | 3779.32 ± 0.2% | 31.35 ± 0.3% | not timed | not timed | 6399.60 ± 0.2% | | 1.00 | 1.70 | 204.48 |
| imported/sherlock/name-alt4-casei | 4254 | 2806.98 ± 2.9% | not timed | not timed | 2587.77 ± 0.1% | 19.88 ± 0.1% | not timed | not timed | 2807.02 ± 1.2% | | 1.00 | 1.08 | 141.19 |
| imported/sherlock/name-alt5 | 4028 | 6365.35 ± 0.3% | not timed | not timed | 3743.63 ± 0.1% | 21.71 ± 0.1% | not timed | not timed | 6359.85 ± 0.3% | | 1.00 | 1.70 | 293.16 |
| imported/sherlock/name-alt5-casei | 4104 | 3512.26 ± 2.4% | not timed | not timed | 2215.65 ± 0.2% | 14.37 ± 0.1% | not timed | not timed | 3521.42 ± 1.3% | | 1.00 | 1.59 | 244.44 |
| imported/sherlock/no-match-uncommon | 0 | 21681.78 ± 0.7% | not timed | not timed | 19600.15 ± 0.8% | 35905.05 ± 0.5% | not timed | not timed | 21665.66 ± 0.6% | | 1.00 | 1.11 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19559.38 ± 0.5% | not timed | not timed | 19547.51 ± 0.4% | 1286.34 ± 0.9% | not timed | not timed | 19554.25 ± 0.7% | | 1.00 | 1.00 | 15.21 |
| imported/sherlock/no-match-really-common | 0 | 15264.47 ± 0.4% | not timed | not timed | 18649.37 ± 0.5% | 1286.13 ± 1.5% | not timed | not timed | 15295.12 ± 0.4% | | 1.00 | 0.82 | 11.87 |
| imported/sherlock/the-lower | 21654 | 2220.15 ± 1.5% | not timed | not timed | 2333.51 ± 0.3% | 231.23 ± 16.6% | not timed | not timed | 2238.97 ± 1.0% | | 0.99 | 0.95 | 9.60 |
| imported/sherlock/the-upper | 2223 | 12303.94 ± 0.9% | not timed | not timed | 13518.18 ± 0.6% | 2717.20 ± 17.0% | not timed | not timed | 12332.87 ± 2.5% | | 1.00 | 0.91 | 4.53 |
| imported/sherlock/the-casei | 23961 | 1933.93 ± 0.5% | not timed | not timed | 1314.71 ± 0.3% | 34.69 ± 30.6% | not timed | not timed | 1935.43 ± 1.2% | | 1.00 | 1.47 | 55.75 |
| imported/sherlock/everything-greedy | 581881 | 279.23 ± 1.0% | not timed | not timed | 165.85 ± 0.7% | 28.76 ± 35.1% | not timed | not timed | 279.82 ± 0.8% | | 1.00 | 1.68 | 9.71 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.27 ± 0.1% | not timed | not timed | 214.02 ± 0.4% | 32.98 ± 0.1% | not timed | not timed | 490.04 ± 0.1% | | 1.00 | 2.30 | 14.93 |
| imported/sherlock/letters | 447175 | 60.17 ± 0.5% | not timed | not timed | 32.84 ± 0.1% | 6.64 ± 25.2% | not timed | not timed | 60.13 ± 0.4% | | 1.00 | 1.83 | 9.07 |
| imported/sherlock/letters-upper | 14180 | 442.49 ± 1.2% | not timed | not timed | 368.94 ± 0.5% | 29.59 ± 21.9% | not timed | not timed | 445.91 ± 0.2% | | 0.99 | 1.20 | 14.95 |
| imported/sherlock/letters-lower | 432995 | 61.10 ± 1.2% | not timed | not timed | 33.75 ± 0.1% | 6.27 ± 40.0% | not timed | not timed | 61.35 ± 0.4% | | 1.00 | 1.81 | 9.74 |
| imported/sherlock/words | 447639 | 113.04 ± 2.4% | not timed | not timed | 83.20 ± 0.1% | 13.74 ± 6.2% | not timed | not timed | 112.84 ± 0.9% | | 1.00 | 1.36 | 8.23 |
| imported/sherlock/before-holmes | 4073 | 10346.34 ± 0.5% | not timed | not timed | 8477.12 ± 0.3% | 23.93 ± 1.9% | not timed | not timed | 10357.49 ± 0.4% | | 1.00 | 1.22 | 432.33 |
| imported/sherlock/before-after-holmes | 2593 | 9742.44 ± 0.7% | not timed | not timed | 9529.52 ± 0.1% | 24.15 ± 0.6% | not timed | not timed | 9558.76 ± 0.8% | | 1.02 | 1.02 | 403.39 |
| imported/sherlock/holmes-cochar-watson | 150 | 5222.06 ± 0.2% | not timed | not timed | 3431.43 ± 0.1% | 30.36 ± 0.2% | not timed | not timed | 5239.57 ± 0.4% | | 1.00 | 1.52 | 171.98 |
| imported/sherlock/holmes-coword-watson | 14309 | 1270.00 ± 0.7% | not timed | not timed | 1124.14 ± 0.3% | 6.78 ± 0.2% | not timed | not timed | 1271.39 ± 7.6% | | 1.00 | 1.13 | 187.23 |
| imported/sherlock/quotes | 14437 | 1462.71 ± 0.2% | not timed | not timed | 1751.33 ± 0.5% | 35.07 ± 0.2% | not timed | not timed | 1474.27 ± 0.3% | | 0.99 | 0.84 | 41.70 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17301.47 ± 0.2% | not timed | not timed | 16056.46 ± 1.4% | 36.64 ± 0.1% | not timed | not timed | 17276.54 ± 0.2% | | 1.00 | 1.08 | 472.21 |
| imported/sherlock/word-ending-n | 35297 | 476.07 ± 0.9% | not timed | not timed | 410.02 ± 0.0% | 23.43 ± 17.1% | not timed | not timed | 475.45 ± 0.1% | | 1.00 | 1.16 | 20.32 |
| imported/sherlock/repeated-class-negation | 2130 | 12499.62 ± 0.6% | not timed | not timed | 10978.86 ± 0.3% | 11.59 ± 0.1% | not timed | not timed | 12506.29 ± 0.6% | | 1.00 | 1.14 | 1078.60 |
| imported/sherlock/ing-suffix | 20547 | 559.94 ± 0.2% | not timed | not timed | 518.12 ± 0.1% | 28.84 ± 0.2% | not timed | not timed | 560.86 ± 0.3% | | 1.00 | 1.08 | 19.41 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1658.46 ± 0.1% | not timed | not timed | 2099.90 ± 0.5% | 20.51 ± 0.2% | not timed | not timed | 1657.18 ± 0.3% | | 1.00 | 0.79 | 80.86 |
| opt/accelerate/whole-line | 239963 | 459.10 ± 0.3% | not timed | not timed | 370.45 ± 0.4% | 91.98 ± 17.0% | not timed | not timed | 458.65 ± 0.0% | | 1.00 | 1.24 | 4.99 |
| opt/accelerate/non-dna | 16745 | 427.04 ± 0.3% | not timed | not timed | 400.19 ± 0.2% | 29.00 ± 20.0% | not timed | not timed | 429.68 ± 0.8% | | 0.99 | 1.07 | 14.73 |
| opt/backtrack/words-english | 40536 | 130.19 ± 7.0% | not timed | not timed | 94.61 ± 0.1% | 19.39 ± 7.3% | not timed | not timed | 130.36 ± 1.5% | | 1.00 | 1.38 | 6.72 |
| opt/fixed-length/too-small-ascii | 0 | 1327.01 ± 1.5% | not timed | not timed | 694.83 ± 2.7% | 79.77 ± 0.3% | not timed | not timed | 1329.86 ± 0.5% | | 1.00 | 1.91 | 16.64 |
| opt/fixed-length/too-big-ascii | 0 | 10390.64 ± 0.8% | not timed | not timed | 5728.59 ± 0.2% | 125.70 ± 3.5% | not timed | not timed | 10422.41 ± 0.2% | | 1.00 | 1.81 | 82.66 |
| opt/fixed-length/go33484-1 | 0 | 2000493.32 ± 1.2% | not timed | not timed | 1103860.57 ± 0.2% | 61635.62 ± 0.4% | not timed | not timed | 1990381.00 ± 0.8% | | 1.01 | 1.81 | 32.46 |
| opt/fixed-length/go33484-2 | 0 | 1996199.56 ± 1.0% | not timed | not timed | 1112685.63 ± 0.2% | 32708.46 ± 2.0% | not timed | not timed | 1994648.53 ± 0.9% | | 1.00 | 1.79 | 61.03 |
| opt/fixed-length/go33484-3 | 0 | 200301.87 ± 1.3% | not timed | not timed | 111137.73 ± 0.1% | 767.82 ± 0.4% | not timed | not timed | 199425.13 ± 1.2% | | 1.00 | 1.80 | 260.87 |
| opt/literal-alt/one-pattern | 1 | 558.70 ± 1.9% | not timed | not timed | 535.01 ± 0.2% | 0.40 ± 0.2% | not timed | not timed | 560.74 ± 1.8% | | 1.00 | 1.04 | 1400.80 |
| opt/onepass/fn-predicate | 916 | 378.14 ± 0.9% | not timed | not timed | 331.05 ± 0.1% | 202.97 ± 12.4% | not timed | not timed | 377.73 ± 0.2% | | 1.00 | 1.14 | 1.86 |
| opt/onepass/first-three-words-english | 35128 | 180.98 ± 10.3% | not timed | not timed | 200.48 ± 0.2% | 81.40 ± 10.6% | not timed | not timed | 183.48 ± 1.5% | | 0.99 | 0.90 | 2.22 |
| opt/prefilter/literal-english | 1 | 19783.90 ± 0.1% | not timed | not timed | 20145.79 ± 0.7% | 17426.28 ± 0.4% | not timed | not timed | 19785.57 ± 0.2% | | 1.00 | 0.98 | 1.14 |
| opt/prefilter/literal-casei-english | 1 | 13611.93 ± 0.2% | not timed | not timed | 4317.94 ± 0.3% | 32.65 ± 0.2% | not timed | not timed | 13598.47 ± 0.2% | | 1.00 | 3.15 | 416.86 |
| opt/prefilter/literal-russian | 1 | 21697.82 ± 0.5% | not timed | not timed | 20165.15 ± 0.2% | 3323.50 ± 0.3% | not timed | not timed | 21717.97 ± 0.1% | | 1.00 | 1.08 | 6.53 |
| opt/prefilter/literal-casei-russian | 1 | 8554.87 ± 0.3% | not timed | not timed | 3890.90 ± 0.2% | 31.70 ± 0.4% | not timed | not timed | 8548.27 ± 0.3% | | 1.00 | 2.20 | 269.86 |
| opt/prefilter/rust-functions | 948 | 6796.25 ± 0.6% | not timed | not timed | 8945.19 ± 0.3% | 1878.97 ± 0.7% | not timed | not timed | 6795.70 ± 0.4% | | 1.00 | 0.76 | 3.62 |
| opt/reverse-anchored/word-end | 1 | 29690905.93 ± 0.1% | not timed | not timed | 21350143.53 ± 0.1% | 50.10 ± 0.1% | not timed | not timed | 29703817.30 ± 0.2% | | 1.00 | 1.39 | 592611.16 |
| opt/reverse-inner/holmes | 2593 | 9728.17 ± 0.9% | not timed | not timed | 9468.26 ± 0.3% | 24.08 ± 0.9% | not timed | not timed | 9553.47 ± 0.7% | | 1.02 | 1.03 | 403.96 |
| opt/reverse-inner/email | 47 | 35703.00 ± 1.8% | not timed | not timed | 44954.42 ± 0.4% | 32.42 ± 0.1% | not timed | not timed | 36180.92 ± 2.0% | | 0.99 | 0.79 | 1101.34 |
| opt/reverse-inner/factored-prefix | 3542 | 595.22 ± 0.3% | not timed | not timed | 596.32 ± 0.1% | 12.57 ± 0.1% | not timed | not timed | 595.18 ± 0.4% | | 1.00 | 1.00 | 47.37 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20322.02 ± 0.3% | not timed | not timed | 616.38 ± 0.1% | 75.18 ± 0.2% | not timed | not timed | 20478.18 ± 0.2% | | 0.99 | 32.97 | 270.32 |
| opt/reverse-inner/no-quadratic-forward | 0 | 646.59 ± 2.5% | not timed | not timed | 288.83 ± 0.5% | 24.84 ± 0.1% | not timed | not timed | 673.70 ± 4.1% | | 0.96 | 2.24 | 26.03 |
| opt/reverse-suffix/holmes | 4073 | 10330.20 ± 0.5% | not timed | not timed | 8466.41 ± 0.2% | 23.97 ± 0.7% | not timed | not timed | 10342.77 ± 0.3% | | 1.00 | 1.22 | 430.91 |
| opt/reverse-suffix/no-quadratic | 0 | 20504.23 ± 0.4% | not timed | not timed | 616.14 ± 0.2% | 75.21 ± 0.1% | not timed | not timed | 20624.41 ± 0.0% | | 0.99 | 33.28 | 272.64 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 161.22 ± 0.3% | not timed | not timed | 132.18 ± 0.1% | 13.71 ± 15.7% | not timed | not timed | 159.28 ± 10.2% | | 1.01 | 1.22 | 11.76 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 160.92 ± 3.3% | not timed | not timed | 131.94 ± 0.1% | 13.26 ± 14.8% | not timed | not timed | 160.13 ± 2.8% | | 1.00 | 1.22 | 12.14 |
| reported/i1095-word-repetition/unicode-search | 512 | 206.32 ± 23.8% | not timed | not timed | 0.56 ± 0.3% | 112.29 ± 1.3% | not timed | not timed | 204.55 ± 24.4% | | 1.01 | 370.89 | 1.84 |
| reported/i1095-word-repetition/ascii-search | 256 | 322.15 ± 0.2% | not timed | not timed | 294.86 ± 0.1% | 103.37 ± 0.2% | not timed | not timed | 321.98 ± 0.2% | | 1.00 | 1.09 | 3.12 |
| reported/i13-subset-regex/original-ascii | 4094 | 10235.54 ± 0.9% | not timed | not timed | 4508.25 ± 0.2% | 11.50 ± 0.0% | not timed | not timed | 10292.75 ± 1.3% | | 0.99 | 2.27 | 890.08 |
| reported/i13-subset-regex/original-unicode | 4094 | 10207.70 ± 1.1% | not timed | not timed | 252.71 ± 3.6% | 11.49 ± 1.0% | not timed | not timed | 10194.09 ± 5.4% | | 1.00 | 40.39 | 888.08 |
| reported/i13-subset-regex/big-ascii | 1955 | 9632.04 ± 2.9% | not timed | not timed | 67.99 ± 3.6% | 9.84 ± 0.1% | not timed | not timed | 9668.64 ± 3.5% | | 1.00 | 141.67 | 978.65 |
| reported/i13-subset-regex/big-unicode | 1955 | 9668.35 ± 3.1% | not timed | not timed | 12.29 ± 54.9% | 9.84 ± 0.1% | not timed | not timed | 9749.74 ± 2.6% | | 0.99 | 786.70 | 982.07 |
| reported/i13-subset-regex/huge-ascii | 55 | 9178.63 ± 3.1% | not timed | not timed | 11.00 ± 0.1% | 8.76 ± 0.5% | not timed | not timed | 9231.56 ± 2.7% | | 0.99 | 834.64 | 1048.17 |
| reported/i13-subset-regex/huge-unicode | 55 | 9140.77 ± 2.8% | not timed | not timed | 10.96 ± 0.3% | 8.77 ± 0.2% | not timed | not timed | 9238.92 ± 2.5% | | 0.99 | 833.89 | 1042.82 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.0% | not timed | not timed | 11.01 ± 0.0% | 8.76 ± 1.0% | not timed | not timed | 5.89 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.88 ± 0.0% | not timed | not timed | 10.94 ± 0.4% | 8.75 ± 0.3% | not timed | not timed | 5.88 ± 0.1% | | 1.00 | 0.54 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 482.88 ± 0.4% | not timed | not timed | 103.90 ± 0.1% | 6.62 ± 0.3% | not timed | not timed | 482.46 ± 0.4% | | 1.00 | 4.65 | 72.93 |
| reported/i787-keywords/opt-ascii | 5674 | 482.80 ± 0.3% | not timed | not timed | 271.15 ± 0.3% | 10.30 ± 0.1% | not timed | not timed | 482.39 ± 0.5% | | 1.00 | 1.78 | 46.88 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.2% | not timed | not timed | 4.97 ± 0.2% | 0.05 ± 0.2% | not timed | not timed | 7.18 ± 0.3% | | 1.00 | 1.45 | 145.25 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.75 ± 0.1% | 0.01 ± 0.1% | not timed | not timed | 3.44 ± 0.3% | | 1.00 | 1.25 | 269.55 |
| slow/quadratic-haystack-1x | 100 | 22.23 ± 6.8% | not timed | not timed | 10.04 ± 0.3% | 1.02 ± 12.7% | not timed | not timed | 22.24 ± 1.3% | | 1.00 | 2.21 | 21.88 |
| slow/quadratic-haystack-2x | 200 | 19.87 ± 1.7% | not timed | not timed | 5.54 ± 0.3% | 0.55 ± 12.1% | not timed | not timed | 19.90 ± 0.5% | | 1.00 | 3.59 | 36.30 |
| unicode/codepoints/any-one | 1112064 | 294.33 ± 0.6% | not timed | not timed | 176.02 ± 0.3% | 18.39 ± 2.4% | not timed | not timed | 294.09 ± 0.6% | | 1.00 | 1.67 | 16.00 |
| unicode/codepoints/any-all | 4382592 | 292.34 ± 0.6% | not timed | not timed | 246.36 ± 0.1% | 117.28 ± 0.1% | not timed | not timed | 292.39 ± 0.3% | | 1.00 | 1.19 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.72 ± 0.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 604.01 ± 0.4% | not timed | not timed | 616.67 ± 0.1% | 135.32 ± 0.1% | not timed | not timed | 603.62 ± 0.5% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 44.65 ± 0.4% | not timed | not timed | 39.00 ± 0.2% | 3.95 ± 1.3% | not timed | not timed | 44.67 ± 0.3% | | 1.00 | 1.14 | 11.31 |
| unicode/overlapping-words/english | 6156 | 18.09 ± 0.3% | not timed | not timed | 4.11 ± 0.2% | 2.36 ± 0.7% | not timed | not timed | 17.35 ± 0.2% | | 1.04 | 4.40 | 7.66 |
| unicode/overlapping-words/russian | 5710 | 8.92 ± 10.0% | not timed | not timed | 4.09 ± 0.1% | 6.27 ± 9.2% | not timed | not timed | 6.84 ± 1.6% | | 1.30 | 2.18 | 1.42 |
| unicode/word/boundary-any-english | 450561 | 123.15 ± 6.7% | not timed | not timed | 83.19 ± 0.1% | 11.51 ± 19.2% | not timed | not timed | 126.66 ± 0.5% | | 0.97 | 1.48 | 10.70 |
| unicode/word/boundary-long-english | 3466 | 608.63 ± 0.7% | not timed | not timed | 606.54 ± 0.5% | 31.72 ± 1.0% | not timed | not timed | 609.42 ± 0.6% | | 1.00 | 1.00 | 19.19 |
| unicode/word/around-holmes-english | 27 | 18190.79 ± 0.6% | not timed | not timed | 19631.10 ± 0.2% | 22.27 ± 0.2% | not timed | not timed | 18283.82 ± 0.9% | | 0.99 | 0.93 | 816.76 |
| wild/bibleref/long | 874 | 567.97 ± 0.1% | not timed | not timed | 582.20 ± 0.2% | 6.84 ± 0.2% | not timed | not timed | 567.69 ± 0.2% | | 1.00 | 0.98 | 83.08 |
| wild/bibleref/short | 30 | 28.82 ± 5.8% | not timed | not timed | 30.96 ± 0.1% | 13.86 ± 9.4% | not timed | not timed | 28.66 ± 2.6% | | 1.01 | 0.93 | 2.08 |
| wild/bibleref/line | 874 | 393.48 ± 0.2% | not timed | not timed | 213.34 ± 0.2% | 9.20 ± 0.3% | not timed | not timed | 392.61 ± 0.2% | | 1.00 | 1.84 | 42.77 |
| wild/caddy/caddy | 6 | 413.75 ± 2.3% | not timed | not timed | 248.50 ± 0.1% | 68.72 ± 11.8% | not timed | not timed | 414.70 ± 0.3% | | 1.00 | 1.67 | 6.02 |
| wild/dot-star-capture/rust-src-tools | 6 | 1057.99 ± 0.6% | not timed | not timed | 348.15 ± 0.4% | 13.51 ± 0.3% | not timed | not timed | 1061.87 ± 0.8% | | 1.00 | 3.04 | 78.32 |
| wild/ruff/noqa | 84 | 440.90 ± 0.1% | not timed | not timed | 464.24 ± 0.1% | 19.54 ± 2.1% | not timed | not timed | 440.03 ± 1.4% | | 1.00 | 0.95 | 22.57 |
| wild/ruff/unnecessary-coding-comment | 16 | 984.00 ± 0.4% | not timed | not timed | 700.29 ± 0.1% | 136.59 ± 11.3% | not timed | not timed | 981.53 ± 0.5% | | 1.00 | 1.41 | 7.20 |
| wild/ruff/string-quote-prefix | 2972 | 1420.11 ± 0.6% | not timed | not timed | 435.07 ± 0.2% | 315.39 ± 25.5% | not timed | not timed | 1425.61 ± 0.6% | | 1.00 | 3.26 | 4.50 |
| wild/ruff/space-around-operator | 1224378 | 222.42 ± 1.9% | not timed | not timed | 186.68 ± 0.1% | 18.43 ± 1.7% | not timed | not timed | 222.86 ± 1.9% | | 1.00 | 1.19 | 12.07 |
| wild/ruff/shebang | 282 | 1021.19 ± 0.4% | not timed | not timed | 329.92 ± 0.1% | 112.19 ± 9.2% | not timed | not timed | 1021.13 ± 0.4% | | 1.00 | 3.10 | 9.10 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13552.89 ± 0.2% | not timed | not timed | 13855.34 ± 0.3% | 6929.45 ± 0.7% | not timed | not timed | 13544.55 ± 0.2% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12839.54 ± 0.2% | not timed | not timed | 13425.69 ± 0.5% | 6397.09 ± 0.5% | not timed | not timed | 12853.89 ± 0.6% | | 1.00 | 0.96 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12702.20 ± 0.5% | not timed | not timed | 13731.86 ± 0.2% | 6661.47 ± 1.0% | not timed | not timed | 12707.96 ± 0.3% | | 1.00 | 0.93 | 1.91 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9755.73 ± 0.3% | not timed | not timed | 13610.69 ± 0.3% | 6759.81 ± 2.3% | not timed | not timed | 9756.02 ± 0.2% | | 1.00 | 0.72 | 1.44 |
| wild/url/search | 234965 | 464.93 ± 0.9% | not timed | not timed | 65.98 ± 0.4% | 2.21 ± 0.6% | not timed | not timed | 463.82 ± 0.7% | | 1.00 | 7.05 | 210.16 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 68.1% | not timed | not timed | 0.01 ± 1.5% | 0.01 ± 18.2% | not timed | not timed | 0.03 ± 2.5% | | 1.00 | 3.06 | 3.81 |
| dictionary/compile/english-15 | 1 | 0.34 ± 7.9% | not timed | not timed | 0.07 ± 0.5% | 0.11 ± 28.7% | not timed | not timed | 0.35 ± 0.7% | | 0.99 | 4.94 | 3.21 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 0.5% | not timed | not timed | 0.02 ± 0.7% | 35.66 ± 1.1% | not timed | not timed | 0.22 ± 1.6% | | 1.02 | 12.11 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.11 ± 2.2% | not timed | not timed | 11.51 ± 0.4% | 52.99 ± 19.1% | not timed | not timed | 46.45 ± 2.3% | | 0.99 | 4.01 | 0.87 |
| reported/i787-keywords/compile | 1 | 36.33 ± 15.4% | not timed | not timed | 2.13 ± 1.0% | 17.39 ± 22.5% | not timed | not timed | 36.35 ± 4.1% | | 1.00 | 17.02 | 2.09 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 346.55 ± 2.0% | not timed | not timed | 119.67 ± 0.2% | 562.83 ± 24.2% | not timed | not timed | 348.37 ± 8.1% | | 0.99 | 2.90 | 0.62 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.54 ± 1.4% | not timed | not timed | 4.13 ± 0.7% | 42.93 ± 6.8% | not timed | not timed | 45.92 ± 3.0% | | 0.99 | 11.04 | 1.06 |
| unicode/compile/one-letter | 53 | 6.57 ± 3.8% | not timed | not timed | 4.56 ± 0.5% | 66.02 ± 8.4% | not timed | not timed | 6.62 ± 12.2% | | 0.99 | 1.44 | 0.0994 |
| unicode/compile/fifty-letters | 1 | 1.00 ± 15.4% | not timed | not timed | 0.10 ± 0.6% | 65.33 ± 2.2% | not timed | not timed | 1.04 ± 16.1% | | 0.96 | 10.06 | 0.0154 |
| unicode/compile/fifty-letters-ascii | 1 | 217.34 ± 3.5% | not timed | not timed | 53.03 ± 0.2% | 201.39 ± 19.2% | not timed | not timed | 217.39 ± 9.4% | | 1.00 | 4.10 | 1.08 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 340.24 ± 17.1% | not timed | not timed | 47.49 ± 0.3% | 682.77 ± 29.3% | not timed | not timed | 337.08 ± 4.8% | | 1.01 | 7.16 | 0.50 |
| unicode/compile/match-every-line-ascii | 4 | 600.84 ± 7.4% | not timed | not timed | 140.66 ± 0.2% | 695.09 ± 29.3% | not timed | not timed | 593.37 ± 6.4% | | 1.01 | 4.27 | 0.86 |
| unicode/compile/negated-class-matches-codepoint | 1 | 281.81 ± 3.9% | not timed | not timed | 51.30 ± 0.2% | 1251.20 ± 2.6% | not timed | not timed | 287.34 ± 3.7% | | 0.98 | 5.49 | 0.23 |
| wild/bibleref/compile | 3 | 5.80 ± 2.1% | not timed | not timed | 1.95 ± 1.2% | 31.36 ± 4.6% | not timed | not timed | 5.86 ± 1.8% | | 0.99 | 2.97 | 0.18 |
| wild/url/compile | 1 | 0.55 ± 17.7% | not timed | not timed | 0.14 ± 0.7% | 0.44 ± 32.8% | not timed | not timed | 0.56 ± 15.3% | | 0.99 | 3.82 | 1.25 |

