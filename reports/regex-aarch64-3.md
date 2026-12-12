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
| literal: a word | 217 | 19499.32 ± 9.8% | 10635.48 ± 4.6% | 28.50 ± 0.4% | 18410.32 ± 2.3% | 9002.27 ± 10.9% | 17.32 ± 0.4% | 85.84 ± 0.2% | 19524.66 ± 2.6% | 1.83 | 1.00 | 1.06 | 2.17 |
| literal: a word that is not there | 0 | 21812.09 ± 2.4% | 9782.19 ± 1.0% | 28.48 ± 0.4% | 19884.71 ± 2.3% | 29260.41 ± 2.5% | 17.15 ± 1.1% | 81.71 ± 0.2% | 21645.32 ± 0.8% | 2.23 | 1.01 | 1.10 | 0.75 |
| literal: one of four words | 661 | 6441.23 ± 0.5% | 1779.15 ± 0.1% | 15.44 ± 0.6% | 3951.53 ± 0.3% | 21.82 ± 0.2% | 5.37 ± 0.3% | 6.73 ± 0.1% | 6447.98 ± 0.6% | 3.62 | 1.00 | 1.63 | 295.26 |
| literal: a word in any case | 217 | 14185.68 ± 0.1% | 1908.32 ± 0.1% | 21.56 ± 0.3% | 3974.97 ± 0.2% | 38.03 ± 0.5% | refused | differs | 14248.82 ± 0.5% | 7.43 | 1.00 | 3.57 | 373.01 |
| literal: an href attribute | 33 | 15582.56 ± 0.9% | 609.78 ± 0.6% | 26.47 ± 0.5% | 17049.45 ± 2.4% | 2255.92 ± 4.5% | 13.21 ± 0.3% | 75.21 ± 0.3% | 15663.46 ± 0.9% | 25.55 | 0.99 | 0.91 | 6.91 |
| literal: a word, second text | 123 | 19834.21 ± 1.8% | 4537.69 ± 0.3% | 27.99 ± 0.3% | 18545.55 ± 0.9% | 7573.35 ± 3.8% | 20.14 ± 0.6% | 68.40 ± 0.2% | 19833.42 ± 1.9% | 4.37 | 1.00 | 1.07 | 2.62 |
| class: two capitalized words | 1331 | 1153.55 ± 0.6% | 603.44 ± 0.4% | 26.65 ± 0.3% | 582.44 ± 0.1% | 40.54 ± 8.4% | 14.86 ± 0.3% | 68.44 ± 0.1% | 1153.93 ± 0.3% | 1.91 | 1.00 | 1.98 | 28.46 |
| class: a word that ends in ing | 3399 | 577.17 ± 0.4% | 576.27 ± 0.3% | 18.44 ± 0.2% | 545.84 ± 0.0% | 29.67 ± 12.7% | 8.16 ± 0.2% | 18.10 ± 0.3% | 576.95 ± 0.4% | 1.00 | 1.00 | 1.06 | 19.45 |
| class: a word in capitals | 2332 | 1536.63 ± 0.2% | 606.40 ± 0.4% | 27.91 ± 0.6% | 572.79 ± 0.1% | 43.56 ± 0.3% | 17.23 ± 0.3% | 83.13 ± 0.2% | 1534.28 ± 0.2% | 2.53 | 1.00 | 2.68 | 35.28 |
| class: a number | 8288 | 2585.91 ± 0.9% | 850.05 ± 0.0% | 27.65 ± 0.4% | 1728.21 ± 0.5% | 42.32 ± 13.7% | 0.56 ± 0.1% | 56.64 ± 0.2% | 2590.49 ± 0.6% | 3.04 | 1.00 | 1.50 | 61.10 |
| class: two capitalized words, second text | 5359 | 522.02 ± 0.3% | 527.96 ± 0.1% | 24.05 ± 0.3% | 487.38 ± 0.1% | 32.67 ± 14.4% | 17.34 ± 0.3% | 63.62 ± 0.1% | 521.19 ± 0.2% | 0.99 | 1.00 | 1.07 | 15.98 |
| other: a word between two words | 6104 | 785.87 ± 0.3% | 601.13 ± 0.4% | 24.15 ± 0.2% | 733.79 ± 0.4% | 108.29 ± 18.5% | 11.27 ± 0.3% | 69.29 ± 0.1% | 783.94 ± 0.2% | 1.31 | 1.00 | 1.07 | 7.26 |
| other: a number before a unit, second text | 1481 | 6107.88 ± 0.8% | 1132.65 ± 0.1% | 26.82 ± 0.3% | 5661.19 ± 0.4% | 40.72 ± 0.4% | 18.23 ± 0.0% | 66.63 ± 0.2% | 6087.82 ± 0.7% | 5.39 | 1.00 | 1.08 | 150.01 |
| other: a heading's start tag | 110 | 13983.80 ± 0.6% | 744.57 ± 0.2% | 27.45 ± 0.6% | 1711.77 ± 0.6% | 1588.42 ± 2.9% | 16.08 ± 0.3% | 88.46 ± 0.1% | 14044.84 ± 2.6% | 18.78 | 1.00 | 8.17 | 8.80 |
| other: a whole word | 217 | 16309.45 ± 3.4% | 599.94 ± 0.5% | 28.65 ± 0.2% | 14544.50 ± 1.3% | 49.37 ± 0.3% | 13.10 ± 0.3% | 55.61 ± 0.3% | 16241.21 ± 2.3% | 27.19 | 1.00 | 1.12 | 330.37 |
| other: a line's first word, second text | 3716 | 2574.75 ± 0.8% | 592.94 ± 0.5% | 30.10 ± 0.2% | 1733.37 ± 0.4% | 62.27 ± 10.0% | refused | refused | 2585.97 ± 1.1% | 4.34 | 1.00 | 1.49 | 41.35 |
| other: fourteen octets before an x | 87 | 21645.83 ± 5.3% | 231.92 ± 1.7% | 7.53 ± 0.1% | 3963.48 ± 2.3% | 10.65 ± 0.2% | differs | 17.54 ± 0.7% | 21266.95 ± 4.8% | 93.33 | 1.02 | 5.46 | 2031.53 |
| other: a Greek word | 21815 | 531.91 ± 0.2% | 423.32 ± 0.3% | 38.03 ± 0.2% | 268.09 ± 0.2% | 49.65 ± 12.7% | differs | refused | 533.11 ± 0.5% | 1.26 | 1.00 | 1.98 | 10.71 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.64 ± 0.2% | 29.66 ± 0.3% | 1.00 ± 0.6% | 19.78 ± 0.1% | 2.78 ± 0.4% | differs | 4.01 ± 0.2% | 29.68 ± 0.2% | 1.00 | 1.00 | 1.50 | 10.66 |
| a UUID | 32895 | 24.44 ± 0.3% | 24.31 ± 0.2% | 0.83 ± 0.3% | 15.17 ± 0.3% | 3.10 ± 0.4% | 0.73 ± 0.4% | 3.61 ± 0.4% | 24.31 ± 0.1% | 1.01 | 1.01 | 1.61 | 7.88 |
| an IPv4 address | 33176 | 38.98 ± 0.4% | 39.18 ± 0.5% | 2.27 ± 0.1% | 29.24 ± 0.2% | 6.64 ± 0.1% | differs | 4.14 ± 0.1% | 39.10 ± 0.4% | 0.99 | 1.00 | 1.33 | 5.87 |
| a date and time | 32954 | 34.34 ± 0.2% | 34.31 ± 0.2% | 1.60 ± 0.2% | 21.65 ± 0.1% | 7.04 ± 0.4% | 1.26 ± 0.3% | 7.12 ± 0.0% | 34.29 ± 0.1% | 1.00 | 1.00 | 1.59 | 4.88 |
| a field path | 32606 | 33.02 ± 0.1% | 33.08 ± 0.1% | 1.13 ± 0.2% | 23.34 ± 0.2% | 3.49 ± 1.7% | differs | 2.89 ± 0.2% | 33.07 ± 0.1% | 1.00 | 1.00 | 1.42 | 9.46 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.03 ± 0.5% | 10.98 ± 0.9% | 11.03 ± 0.5% | 11.42 ± 0.2% | 4.95 ± 0.7% | 0.94 ± 0.4% | none | 11.03 ± 0.4% | 1.01 | 1.00 | 0.97 | 2.23 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 224.14 ± 0.5% | 224.27 ± 0.1% | 264.11 ± 0.2% | 87.23 ± 0.2% | 220.48 ± 1.3% | 481.56 ± 0.3% | 3779.84 ± 0.5% | 224.33 ± 0.1% | 1.00 | 1.00 | 2.57 | 1.02 |
| a UUID | 62 | 154.25 ± 0.2% | 154.25 ± 0.1% | 172.13 ± 0.3% | 46.20 ± 0.2% | 98.50 ± 0.7% | 183.20 ± 0.3% | 4509.40 ± 0.5% | 154.27 ± 0.3% | 1.00 | 1.00 | 3.34 | 1.57 |
| an IPv4 address | 29 | 415.45 ± 0.3% | 415.86 ± 0.3% | 575.87 ± 0.6% | 77.45 ± 1.2% | 130.53 ± 1.1% | 294.63 ± 0.3% | 7657.87 ± 0.1% | 415.59 ± 0.3% | 1.00 | 1.00 | 5.36 | 3.18 |
| a date and time | 56 | 283.66 ± 0.2% | 283.56 ± 0.1% | 348.76 ± 0.1% | 72.66 ± 0.9% | 135.69 ± 1.5% | 317.54 ± 3.3% | 4975.36 ± 0.4% | 283.83 ± 0.2% | 1.00 | 1.00 | 3.90 | 2.09 |
| a field path | 39 | 227.17 ± 0.2% | 227.38 ± 0.2% | 267.71 ± 0.1% | 79.50 ± 0.1% | 203.81 ± 0.8% | 489.87 ± 1.4% | 4854.33 ± 0.2% | 227.06 ± 0.1% | 1.00 | 1.00 | 2.86 | 1.11 |
| literal: a word | 7 | 576.20 ± 0.5% | 617.30 ± 0.6% | 1048.32 ± 0.5% | 527.06 ± 0.4% | 626.78 ± 1.7% | 930.59 ± 0.4% | 30661.00 ± 0.1% | 575.97 ± 1.0% | 0.93 | 1.00 | 1.09 | 0.92 |
| literal: a word that is not there | 8 | 546.38 ± 0.3% | 587.36 ± 0.2% | 976.69 ± 0.1% | 474.76 ± 0.2% | 600.99 ± 2.5% | 880.62 ± 0.5% | 29527.75 ± 0.2% | 546.39 ± 0.0% | 0.93 | 1.00 | 1.15 | 0.91 |
| literal: one of four words | 26 | 233.51 ± 0.6% | 354.59 ± 0.4% | 464.61 ± 1.3% | 49.54 ± 1.3% | 242.09 ± 1.8% | 352.84 ± 2.8% | 15659.97 ± 0.2% | 234.07 ± 0.5% | 0.66 | 1.00 | 4.71 | 0.96 |
| literal: a word in any case | 11 | 432.44 ± 0.2% | 460.40 ± 0.2% | 662.48 ± 0.0% | 15.68 ± 0.4% | 644.51 ± 3.0% | refused | 23757.86 ± 0.2% | 432.85 ± 0.2% | 0.94 | 1.00 | 27.57 | 0.67 |
| literal: an href attribute | 12 | 302.36 ± 0.4% | 311.56 ± 0.3% | 394.61 ± 0.2% | 45.23 ± 1.4% | 497.12 ± 1.5% | 770.56 ± 0.3% | 22413.60 ± 0.3% | 302.34 ± 0.3% | 0.97 | 1.00 | 6.69 | 0.61 |
| literal: a word, second text | 10 | 501.45 ± 0.5% | 544.91 ± 0.5% | 863.85 ± 0.5% | 419.28 ± 3.5% | 535.68 ± 1.9% | 793.93 ± 0.7% | 27623.97 ± 0.1% | 501.99 ± 0.3% | 0.92 | 1.00 | 1.20 | 0.94 |
| class: two capitalized words | 23 | 435.98 ± 0.3% | 461.91 ± 0.3% | 669.69 ± 0.4% | 101.84 ± 0.1% | 500.48 ± 0.9% | 734.38 ± 0.6% | 6383.37 ± 0.1% | 436.70 ± 0.4% | 0.94 | 1.00 | 4.28 | 0.87 |
| class: a word that ends in ing | 9 | 539.33 ± 0.5% | 596.46 ± 0.2% | 1015.45 ± 0.4% | 133.54 ± 0.4% | 750.28 ± 4.6% | 1101.96 ± 0.6% | 15948.38 ± 0.1% | 539.28 ± 0.3% | 0.90 | 1.00 | 4.04 | 0.72 |
| class: a word in capitals | 16 | 506.44 ± 0.2% | 540.99 ± 0.2% | 870.09 ± 0.2% | 137.65 ± 1.1% | 753.53 ± 1.4% | 1013.76 ± 1.2% | 8398.75 ± 0.3% | 506.23 ± 0.4% | 0.94 | 1.00 | 3.68 | 0.67 |
| class: a number | 6 | 640.68 ± 0.3% | 697.58 ± 0.5% | 1327.84 ± 0.1% | 42.02 ± 0.4% | 1401.55 ± 2.5% | 1844.20 ± 0.6% | 23172.04 ± 0.0% | 640.74 ± 0.4% | 0.92 | 1.00 | 15.25 | 0.46 |
| class: two capitalized words, second text | 23 | 437.20 ± 0.4% | 462.79 ± 0.4% | 669.65 ± 0.5% | 101.53 ± 2.1% | 496.91 ± 2.3% | 760.72 ± 0.7% | 6383.32 ± 0.1% | 436.98 ± 0.3% | 0.94 | 1.00 | 4.31 | 0.88 |
| other: a word between two words | 13 | 494.00 ± 0.5% | 511.50 ± 0.4% | 776.29 ± 0.2% | 136.10 ± 0.4% | 502.74 ± 1.9% | 812.55 ± 0.6% | 14768.52 ± 0.1% | 493.90 ± 0.2% | 0.97 | 1.00 | 3.63 | 0.98 |
| other: a number before a unit, second text | 15 | 396.30 ± 0.2% | 430.80 ± 0.4% | 616.15 ± 0.5% | 39.59 ± 1.0% | 630.83 ± 0.9% | 891.32 ± 0.4% | 15418.84 ± 0.2% | 396.37 ± 0.2% | 0.92 | 1.00 | 10.01 | 0.63 |
| other: a heading's start tag | 13 | 321.89 ± 0.4% | 326.84 ± 0.3% | 419.13 ± 0.3% | 43.33 ± 0.5% | 627.43 ± 0.9% | 861.33 ± 0.6% | 18604.08 ± 0.1% | 322.00 ± 0.5% | 0.98 | 1.00 | 7.43 | 0.51 |
| other: a whole word | 11 | 516.09 ± 0.2% | 547.60 ± 0.3% | 862.87 ± 0.2% | 120.80 ± 1.1% | 561.54 ± 2.1% | 833.27 ± 0.7% | 26847.94 ± 0.1% | 515.89 ± 0.2% | 0.94 | 1.00 | 4.27 | 0.92 |
| other: a line's first word, second text | 17 | 504.30 ± 0.5% | 534.68 ± 0.3% | 842.02 ± 0.5% | 129.77 ± 0.4% | 705.46 ± 9.0% | refused | refused | 504.33 ± 0.6% | 0.94 | 1.00 | 3.89 | 0.71 |
| other: fourteen octets before an x | 16 | 102.52 ± 0.7% | 145.25 ± 1.0% | 164.35 ± 1.1% | 15.25 ± 0.4% | 452.90 ± 3.0% | 416.56 ± 0.3% | 12875.77 ± 0.6% | 102.59 ± 0.7% | 0.71 | 1.00 | 6.72 | 0.23 |
| other: a Greek word | 8 | 458.65 ± 0.7% | 599.79 ± 0.2% | 1049.12 ± 0.1% | 59.29 ± 1.2% | 1372.95 ± 1.9% | 1781.99 ± 0.2% | refused | 458.49 ± 0.4% | 0.76 | 1.00 | 7.74 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17123.17 ± 2.1% | not timed | not timed | 15994.89 ± 1.2% | 1898.26 ± 16.4% | not timed | not timed | 17201.55 ± 1.5% | | 1.00 | 1.07 | 9.02 |
| 01-literal/sherlock-casei-en | 522 | 11865.11 ± 1.7% | not timed | not timed | 3587.80 ± 0.1% | 32.55 ± 0.3% | not timed | not timed | 11945.77 ± 0.5% | | 0.99 | 3.31 | 364.57 |
| 01-literal/sherlock-ru | 724 | 17985.72 ± 0.3% | not timed | not timed | 17255.72 ± 0.7% | 1533.25 ± 8.2% | not timed | not timed | 17986.30 ± 0.4% | | 1.00 | 1.04 | 11.73 |
| 01-literal/sherlock-casei-ru | 746 | 6163.75 ± 0.2% | not timed | not timed | 3331.89 ± 0.2% | 31.58 ± 0.8% | not timed | not timed | 6160.93 ± 0.1% | | 1.00 | 1.85 | 195.16 |
| 01-literal/sherlock-zh | 30 | 18007.75 ± 1.9% | not timed | not timed | 18365.89 ± 1.3% | 2693.21 ± 17.7% | not timed | not timed | 18027.26 ± 1.2% | | 1.00 | 0.98 | 6.69 |
| 02-literal-alternate/sherlock-en | 714 | 6123.80 ± 0.8% | not timed | not timed | 3923.10 ± 0.2% | 16.63 ± 6.5% | not timed | not timed | 6125.99 ± 0.1% | | 1.00 | 1.56 | 368.21 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1975.77 ± 1.5% | not timed | not timed | 697.39 ± 0.5% | 11.10 ± 0.3% | not timed | not timed | 1984.47 ± 1.1% | | 1.00 | 2.83 | 178.01 |
| 02-literal-alternate/sherlock-ru | 899 | 5556.71 ± 0.2% | not timed | not timed | 3254.54 ± 0.1% | 22.57 ± 0.3% | not timed | not timed | 5561.01 ± 0.2% | | 1.00 | 1.71 | 246.15 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2055.32 ± 0.4% | not timed | not timed | 1231.08 ± 0.2% | 9.14 ± 0.1% | not timed | not timed | 2058.31 ± 0.5% | | 1.00 | 1.67 | 224.87 |
| 02-literal-alternate/sherlock-zh | 207 | 7295.35 ± 1.1% | not timed | not timed | 4162.42 ± 0.7% | 31.35 ± 0.3% | not timed | not timed | 7300.34 ± 0.6% | | 1.00 | 1.75 | 232.72 |
| 03-date/ascii | 111817 | 132.26 ± 1.1% | not timed | not timed | 95.34 ± 0.1% | 0.20 ± 5.4% | not timed | not timed | 132.54 ± 0.6% | | 1.00 | 1.39 | 651.40 |
| 04-ruff-noqa/real | 84 | 441.99 ± 0.2% | not timed | not timed | 479.21 ± 0.0% | 19.55 ± 0.1% | not timed | not timed | 441.57 ± 0.1% | | 1.00 | 0.92 | 22.60 |
| 04-ruff-noqa/tweaked | 44 | 835.28 ± 0.2% | not timed | not timed | 462.54 ± 0.1% | 364.84 ± 0.3% | not timed | not timed | 832.08 ± 0.1% | | 1.00 | 1.81 | 2.29 |
| 05-lexer-veryl/single | 124800 | 5.22 ± 0.5% | not timed | not timed | 5.16 ± 0.4% | 0.20 ± 4.1% | not timed | not timed | 5.41 ± 0.5% | | 0.96 | 1.01 | 25.69 |
| 06-cloud-flare-redos/original | 107 | 444.79 ± 0.2% | not timed | not timed | 214.41 ± 0.0% | 24.86 ± 0.1% | not timed | not timed | 444.97 ± 0.2% | | 1.00 | 2.07 | 17.89 |
| 06-cloud-flare-redos/simplified-short | 102 | 448.10 ± 0.2% | not timed | not timed | 226.20 ± 0.0% | 26.63 ± 0.2% | not timed | not timed | 447.38 ± 0.3% | | 1.00 | 1.98 | 16.83 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.33 ± 0.2% | not timed | not timed | 253.43 ± 0.0% | 28.74 ± 0.3% | not timed | not timed | 628.25 ± 0.1% | | 1.00 | 2.48 | 21.83 |
| 07-unicode-character-data/parse-line | 558784 | 232.67 ± 0.6% | not timed | not timed | 178.02 ± 0.2% | 42.87 ± 6.2% | not timed | not timed | 230.66 ± 0.4% | | 1.01 | 1.31 | 5.43 |
| 08-words/all-english | 56691 | 124.31 ± 0.9% | not timed | not timed | 82.52 ± 0.1% | 13.00 ± 4.9% | not timed | not timed | 125.35 ± 0.4% | | 0.99 | 1.51 | 9.56 |
| 08-words/long-english | 839 | 615.43 ± 0.1% | not timed | not timed | 595.63 ± 0.2% | 32.35 ± 0.5% | not timed | not timed | 616.77 ± 0.8% | | 1.00 | 1.03 | 19.03 |
| 09-aws-keys/full | 0 | 997.61 ± 0.2% | not timed | not timed | 476.68 ± 0.1% | 64.32 ± 0.2% | not timed | not timed | 997.36 ± 0.1% | | 1.00 | 2.09 | 15.51 |
| 09-aws-keys/quick | 0 | 965.80 ± 0.2% | not timed | not timed | 992.54 ± 0.2% | 417.93 ± 0.8% | not timed | not timed | 967.38 ± 0.2% | | 1.00 | 0.97 | 2.31 |
| 10-bounded-repeat/letters-en | 1833 | 580.11 ± 0.7% | not timed | not timed | 518.26 ± 0.4% | 19.54 ± 0.3% | not timed | not timed | 581.57 ± 1.8% | | 1.00 | 1.12 | 29.68 |
| 10-bounded-repeat/letters-ru | 3475 | 506.10 ± 1.4% | not timed | not timed | 479.69 ± 0.2% | 21.93 ± 9.2% | not timed | not timed | 506.65 ± 1.4% | | 1.00 | 1.06 | 23.08 |
| 10-bounded-repeat/context | 53 | 106.77 ± 2.6% | not timed | not timed | 66.14 ± 0.4% | 19.73 ± 0.2% | not timed | not timed | 107.87 ± 2.4% | | 0.99 | 1.61 | 5.41 |
| 10-bounded-repeat/capitals | 11 | 635.17 ± 8.3% | not timed | not timed | 618.64 ± 0.1% | 36.57 ± 0.2% | not timed | not timed | 636.50 ± 8.2% | | 1.00 | 1.03 | 17.37 |
| 11-unstructured-to-json/extract | 600 | 90.18 ± 1.0% | not timed | not timed | 76.93 ± 0.3% | 49.02 ± 0.6% | not timed | not timed | 90.27 ± 0.2% | | 1.00 | 1.17 | 1.84 |
| 12-dictionary/single | 1 | 560.57 ± 2.3% | not timed | not timed | 559.55 ± 0.1% | 0.41 ± 0.1% | not timed | not timed | 560.23 ± 1.8% | | 1.00 | 1.00 | 1375.61 |
| 14-quadratic/1x | 100 | 22.36 ± 1.8% | not timed | not timed | 10.01 ± 0.2% | 0.98 ± 3.5% | not timed | not timed | 22.39 ± 2.2% | | 1.00 | 2.23 | 22.83 |
| 14-quadratic/2x | 200 | 19.94 ± 1.2% | not timed | not timed | 5.55 ± 0.4% | 0.53 ± 0.8% | not timed | not timed | 19.93 ± 0.8% | | 1.00 | 3.59 | 37.34 |
| 14-quadratic/10x | 1000 | 12.41 ± 0.3% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.6% | not timed | not timed | 12.42 ± 0.3% | | 1.00 | 10.22 | 107.20 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.09 ± 2.2% | not timed | not timed | 0.34 ± 0.4% | 0.54 ± 2.9% | not timed | not timed | 1.09 ± 0.4% | | 0.99 | 3.16 | 2.01 |
| 04-ruff-noqa/compile-real | 1 | 108.04 ± 1.3% | not timed | not timed | 13.98 ± 0.3% | 138.68 ± 0.8% | not timed | not timed | 108.43 ± 1.4% | | 1.00 | 7.73 | 0.78 |
| 05-lexer-veryl/compile-single | 1 | 14.41 ± 1.5% | not timed | not timed | 2.56 ± 1.1% | 6.45 ± 0.6% | not timed | not timed | 14.53 ± 1.6% | | 0.99 | 5.63 | 2.23 |
| 07-unicode-character-data/compile | 1 | 119.61 ± 1.3% | not timed | not timed | 26.19 ± 0.3% | 35.96 ± 3.1% | not timed | not timed | 119.86 ± 0.6% | | 1.00 | 4.57 | 3.33 |
| 09-aws-keys/compile-full | 1 | 54.29 ± 0.6% | not timed | not timed | 8.31 ± 0.9% | 23.08 ± 0.6% | not timed | not timed | 54.33 ± 0.6% | | 1.00 | 6.53 | 2.35 |
| 09-aws-keys/compile-quick | 1 | 188.11 ± 1.2% | not timed | not timed | 48.43 ± 0.3% | 132.55 ± 2.3% | not timed | not timed | 188.61 ± 1.4% | | 1.00 | 3.88 | 1.42 |
| 10-bounded-repeat/compile-context | 1 | 63.87 ± 1.5% | not timed | not timed | 11.24 ± 0.2% | 15.87 ± 1.8% | not timed | not timed | 63.63 ± 1.4% | | 1.00 | 5.68 | 4.03 |
| 10-bounded-repeat/compile-capitals | 1 | 78.22 ± 1.6% | not timed | not timed | 8.11 ± 0.2% | 23.67 ± 1.2% | not timed | not timed | 78.71 ± 0.7% | | 0.99 | 9.64 | 3.30 |
| 11-unstructured-to-json/compile | 1 | 181.97 ± 1.4% | not timed | not timed | 40.65 ± 0.4% | 67.80 ± 1.6% | not timed | not timed | 184.03 ± 0.3% | | 0.99 | 4.48 | 2.68 |
| 12-dictionary/compile-single | 1 | 0.35 ± 0.6% | not timed | not timed | 0.07 ± 0.7% | 0.10 ± 22.3% | not timed | not timed | 0.35 ± 1.1% | | 1.00 | 5.04 | 3.29 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.44 ± 0.5% | not timed | not timed | 6.57 ± 0.1% | 0.58 ± 22.1% | not timed | not timed | 7.57 ± 0.5% | | 0.98 | 1.13 | 12.79 |
| dictionary/search/english-10 | 690 | 426.25 ± 6.8% | not timed | not timed | 166.82 ± 0.9% | 0.00 ± 0.5% | not timed | not timed | 428.67 ± 6.6% | | 0.99 | 2.56 | 159052.69 |
| dictionary/search/english-15 | 15 | 561.39 ± 1.3% | not timed | not timed | 561.35 ± 0.1% | 0.37 ± 0.3% | not timed | not timed | 562.17 ± 1.9% | | 1.00 | 1.00 | 1529.75 |
| folly/awyer-inn-busted | 1 | 21168.24 ± 0.1% | not timed | not timed | 143.00 ± 0.1% | 43.98 ± 0.3% | not timed | not timed | 21144.27 ± 0.1% | | 1.00 | 148.02 | 481.34 |
| folly/literal-never-match-rare | 0 | 21087.94 ± 0.2% | not timed | not timed | 19875.99 ± 0.2% | 40741.10 ± 0.5% | not timed | not timed | 21095.12 ± 0.2% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12891.37 ± 3.3% | not timed | not timed | 19824.12 ± 0.5% | 2202.02 ± 0.7% | not timed | not timed | 12896.94 ± 3.1% | | 1.00 | 0.65 | 5.85 |
| folly/literal-never-match-tricksy | 1 | 8917.71 ± 0.1% | not timed | not timed | 4414.48 ± 0.4% | 3056.07 ± 0.1% | not timed | not timed | 8906.53 ± 0.3% | | 1.00 | 2.02 | 2.92 |
| grep/every-line | 239963 | 1312.71 ± 0.5% | not timed | not timed | 958.67 ± 0.5% | 373.35 ± 16.9% | not timed | not timed | 1316.00 ± 0.5% | | 1.00 | 1.37 | 3.52 |
| grep/long-words-ascii | 5073 | 528.09 ± 0.1% | not timed | not timed | 469.53 ± 0.1% | 45.98 ± 6.4% | not timed | not timed | 528.62 ± 0.3% | | 1.00 | 1.12 | 11.49 |
| imported/leipzig/twain | 811 | 18927.62 ± 2.1% | not timed | not timed | 19571.09 ± 0.5% | 11976.85 ± 9.9% | not timed | not timed | 18973.69 ± 1.1% | | 1.00 | 0.97 | 1.58 |
| imported/leipzig/twain-insensitive | 965 | 9662.70 ± 1.6% | not timed | not timed | 4247.89 ± 1.2% | 37.74 ± 0.9% | not timed | not timed | 9764.77 ± 1.8% | | 0.99 | 2.27 | 256.01 |
| imported/leipzig/shing | 1540 | 14378.17 ± 2.9% | not timed | not timed | 13514.06 ± 0.3% | 34.06 ± 0.1% | not timed | not timed | 14784.47 ± 3.0% | | 0.97 | 1.06 | 422.17 |
| imported/leipzig/huck-saw | 262 | 8238.21 ± 3.0% | not timed | not timed | 5594.77 ± 0.3% | 31.95 ± 0.2% | not timed | not timed | 8372.32 ± 2.4% | | 0.98 | 1.47 | 257.86 |
| imported/leipzig/word-ending-nn | 262 | 603.45 ± 0.3% | not timed | not timed | 617.10 ± 0.0% | 24.66 ± 0.3% | not timed | not timed | 604.02 ± 0.2% | | 1.00 | 0.98 | 24.47 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10175.57 ± 0.7% | not timed | not timed | 4468.10 ± 0.9% | 11.50 ± 0.1% | not timed | not timed | 10212.97 ± 1.3% | | 1.00 | 2.28 | 884.59 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7743.25 ± 1.8% | not timed | not timed | 5468.90 ± 0.6% | 16.89 ± 0.2% | not timed | not timed | 7860.47 ± 1.5% | | 0.99 | 1.42 | 458.43 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4174.85 ± 0.4% | not timed | not timed | 403.30 ± 1.2% | 11.13 ± 0.1% | not timed | not timed | 4180.21 ± 0.7% | | 1.00 | 10.35 | 375.21 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7335.34 ± 3.1% | not timed | not timed | 615.38 ± 0.0% | 11.12 ± 0.1% | not timed | not timed | 7335.81 ± 2.5% | | 1.00 | 11.92 | 659.71 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7011.76 ± 3.1% | not timed | not timed | 615.96 ± 0.1% | 9.75 ± 0.0% | not timed | not timed | 7081.51 ± 2.0% | | 0.99 | 11.38 | 718.89 |
| imported/leipzig/tom-river | 2 | 6445.83 ± 2.2% | not timed | not timed | 5119.24 ± 0.2% | 30.99 ± 0.1% | not timed | not timed | 6487.46 ± 1.8% | | 0.99 | 1.26 | 207.99 |
| imported/leipzig/ing | 78424 | 602.33 ± 0.6% | not timed | not timed | 570.27 ± 0.2% | 28.13 ± 3.3% | not timed | not timed | 602.37 ± 0.5% | | 1.00 | 1.06 | 21.41 |
| imported/leipzig/ing-whitespace | 55248 | 1934.97 ± 1.4% | not timed | not timed | 2070.12 ± 0.7% | 20.59 ± 3.0% | not timed | not timed | 1940.35 ± 0.2% | | 1.00 | 0.93 | 93.96 |
| imported/leipzig/awyer-inn | 209 | 6321.13 ± 0.4% | not timed | not timed | 4270.88 ± 0.5% | 22.73 ± 0.1% | not timed | not timed | 6334.87 ± 1.5% | | 1.00 | 1.48 | 278.10 |
| imported/leipzig/quotes-bounded | 8886 | 2385.76 ± 1.0% | not timed | not timed | 3006.34 ± 0.5% | 38.20 ± 0.2% | not timed | not timed | 2384.53 ± 0.4% | | 1.00 | 0.79 | 62.45 |
| imported/leipzig/non-ascii-alternate | 2 | 12782.29 ± 2.5% | not timed | not timed | 5657.66 ± 0.2% | 50.53 ± 0.1% | not timed | not timed | 12926.32 ± 2.1% | | 0.99 | 2.26 | 252.97 |
| imported/leipzig/math-symbols | 69 | 1983.17 ± 0.2% | not timed | not timed | 619.21 ± 0.0% | 36.49 ± 0.1% | not timed | not timed | 1979.33 ± 0.6% | | 1.00 | 3.20 | 54.35 |
| imported/leipzig/bounded-strings-ending-z | 0 | 576.13 ± 0.3% | not timed | not timed | 616.41 ± 0.0% | 22.60 ± 0.1% | not timed | not timed | 568.85 ± 0.2% | | 1.01 | 0.93 | 25.49 |
| imported/lh3lh3-reb/uri | 17549 | 911.05 ± 0.2% | not timed | not timed | 1074.45 ± 0.2% | 28.32 ± 2.3% | not timed | not timed | 916.06 ± 0.1% | | 0.99 | 0.85 | 32.17 |
| imported/lh3lh3-reb/email | 15057 | 1324.99 ± 0.1% | not timed | not timed | 1166.31 ± 0.3% | 30.44 ± 2.4% | not timed | not timed | 1328.60 ± 0.2% | | 1.00 | 1.14 | 43.52 |
| imported/lh3lh3-reb/date | 668 | 1104.00 ± 0.2% | not timed | not timed | 1043.31 ± 0.1% | 51.52 ± 3.8% | not timed | not timed | 1105.63 ± 0.2% | | 1.00 | 1.06 | 21.43 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 660.90 ± 0.1% | not timed | not timed | 423.25 ± 0.1% | 15.73 ± 1.1% | not timed | not timed | 659.84 ± 0.1% | | 1.00 | 1.56 | 42.03 |
| imported/mariomka/email | 92 | 23547.49 ± 0.5% | not timed | not timed | 29370.77 ± 1.5% | 32.81 ± 0.2% | not timed | not timed | 23482.38 ± 1.1% | | 1.00 | 0.80 | 717.71 |
| imported/mariomka/uri | 5301 | 5549.48 ± 1.0% | not timed | not timed | 6076.72 ± 0.6% | 32.74 ± 0.4% | not timed | not timed | 5606.47 ± 0.7% | | 0.99 | 0.91 | 169.50 |
| imported/mariomka/ip | 5 | 2563.84 ± 3.1% | not timed | not timed | 2965.31 ± 0.1% | 21.01 ± 0.1% | not timed | not timed | 2563.74 ± 3.4% | | 1.00 | 0.86 | 122.03 |
| imported/rsc/no-exponential | 0 | 607.87 ± 0.1% | not timed | not timed | 319.28 ± 0.2% | 23.88 ± 0.3% | not timed | not timed | 604.06 ± 0.1% | | 1.01 | 1.90 | 25.46 |
| imported/rsc/literal | 1 | 2379.22 ± 3.5% | not timed | not timed | 1610.07 ± 0.5% | 187.97 ± 15.9% | not timed | not timed | 2382.75 ± 5.5% | | 1.00 | 1.48 | 12.66 |
| imported/rsc/not-literal | 2 | 881.79 ± 0.3% | not timed | not timed | 730.55 ± 0.2% | 46.28 ± 8.5% | not timed | not timed | 883.00 ± 2.5% | | 1.00 | 1.21 | 19.05 |
| imported/rsc/match-class | 1 | 1728.60 ± 10.1% | not timed | not timed | 1653.04 ± 0.3% | 58.61 ± 2.6% | not timed | not timed | 1732.31 ± 0.1% | | 1.00 | 1.05 | 29.49 |
| imported/rsc/match-class-in-range | 1 | 1734.95 ± 3.1% | not timed | not timed | 2412.01 ± 0.3% | 59.87 ± 6.7% | not timed | not timed | 1725.34 ± 0.2% | | 1.01 | 0.72 | 28.98 |
| imported/rsc/match-class-unicode | 1 | 553.66 ± 7.8% | not timed | not timed | 513.87 ± 0.0% | 72.43 ± 0.8% | not timed | not timed | 553.43 ± 0.3% | | 1.00 | 1.08 | 7.64 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1446.41 ± 0.1% | not timed | not timed | 942.40 ± 0.1% | 228.92 ± 0.2% | not timed | not timed | 1443.14 ± 0.2% | | 1.00 | 1.53 | 6.32 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21641.85 ± 0.1% | not timed | not timed | 13373.43 ± 0.1% | 3418.61 ± 0.5% | not timed | not timed | 21692.95 ± 0.1% | | 1.00 | 1.62 | 6.33 |
| imported/rsc/anchored-literal-short-match | 4 | 697.97 ± 2.9% | not timed | not timed | 487.87 ± 0.3% | 82.23 ± 1.1% | not timed | not timed | 715.89 ± 2.7% | | 0.97 | 1.43 | 8.49 |
| imported/rsc/anchored-literal-long-match | 4 | 10536.77 ± 2.7% | not timed | not timed | 7328.54 ± 0.3% | 1255.41 ± 3.9% | not timed | not timed | 10773.78 ± 2.6% | | 0.98 | 1.44 | 8.39 |
| imported/rsc/one-pass-short | 17 | 425.01 ± 1.4% | not timed | not timed | 218.41 ± 0.2% | 31.45 ± 10.4% | not timed | not timed | 427.65 ± 7.0% | | 0.99 | 1.95 | 13.51 |
| imported/rsc/one-pass-short-not | 17 | 281.34 ± 2.3% | not timed | not timed | 225.34 ± 0.2% | 29.07 ± 12.3% | not timed | not timed | 280.63 ± 2.0% | | 1.00 | 1.25 | 9.68 |
| imported/rsc/one-pass-long-prefix | 26 | 381.47 ± 4.1% | not timed | not timed | 280.70 ± 0.2% | 95.31 ± 17.7% | not timed | not timed | 384.71 ± 2.3% | | 0.99 | 1.36 | 4.00 |
| imported/rsc/one-pass-long-prefix-not | 26 | 383.81 ± 2.4% | not timed | not timed | 283.43 ± 0.4% | 65.20 ± 18.7% | not timed | not timed | 386.76 ± 2.4% | | 0.99 | 1.35 | 5.89 |
| imported/rsc/long-needle1 | 31 | 21912.46 ± 0.1% | not timed | not timed | 20116.28 ± 0.1% | 3.77 ± 0.1% | not timed | not timed | 21937.05 ± 0.3% | | 1.00 | 1.09 | 5813.84 |
| imported/rsc/long-needle2 | 31 | 22080.49 ± 0.1% | not timed | not timed | 216.64 ± 0.1% | 3.76 ± 0.1% | not timed | not timed | 22076.02 ± 0.1% | | 1.00 | 101.92 | 5864.84 |
| imported/rsc/easy0-32 | 26 | 1422.28 ± 1.7% | not timed | not timed | 1520.53 ± 0.7% | 148.93 ± 19.4% | not timed | not timed | 1414.00 ± 0.1% | | 1.01 | 0.94 | 9.55 |
| imported/rsc/easy0-1k | 26 | 12971.95 ± 0.4% | not timed | not timed | 12439.30 ± 0.7% | 2295.35 ± 15.1% | not timed | not timed | 12879.28 ± 1.9% | | 1.01 | 1.04 | 5.65 |
| imported/rsc/easy0-32k | 26 | 22680.11 ± 1.6% | not timed | not timed | 20510.94 ± 0.1% | 18729.26 ± 18.8% | not timed | not timed | 22693.67 ± 0.0% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21418.25 ± 3.5% | not timed | not timed | 19773.47 ± 2.6% | 38029.47 ± 6.2% | not timed | not timed | 21547.87 ± 3.2% | | 0.99 | 1.08 | 0.56 |
| imported/rsc/easy1-32 | 19 | 811.69 ± 2.6% | not timed | not timed | 633.64 ± 0.6% | 128.46 ± 17.3% | not timed | not timed | 816.82 ± 2.3% | | 0.99 | 1.28 | 6.32 |
| imported/rsc/easy1-1k | 19 | 16645.42 ± 2.4% | not timed | not timed | 12727.88 ± 0.3% | 2484.59 ± 16.6% | not timed | not timed | 16751.55 ± 0.0% | | 0.99 | 1.31 | 6.70 |
| imported/rsc/easy1-32k | 19 | 521760.24 ± 0.1% | not timed | not timed | 401172.44 ± 0.3% | 20287.46 ± 0.1% | not timed | not timed | 525358.61 ± 0.1% | | 0.99 | 1.30 | 25.72 |
| imported/rsc/easy1-1mb | 19 | 16739459.89 ± 0.1% | not timed | not timed | 13072434.00 ± 0.2% | 38249.75 ± 2.5% | not timed | not timed | 16829628.19 ± 0.3% | | 0.99 | 1.28 | 437.64 |
| imported/rsc/medium-32 | 27 | 781.71 ± 1.8% | not timed | not timed | 629.66 ± 0.4% | 70.15 ± 12.0% | not timed | not timed | 780.08 ± 0.3% | | 1.00 | 1.24 | 11.14 |
| imported/rsc/medium-1k | 27 | 13954.72 ± 0.2% | not timed | not timed | 11110.66 ± 0.3% | 72.25 ± 0.1% | not timed | not timed | 13877.44 ± 0.1% | | 1.01 | 1.26 | 193.13 |
| imported/rsc/medium-32k | 27 | 435655.06 ± 0.3% | not timed | not timed | 348227.75 ± 0.1% | 48.44 ± 0.1% | not timed | not timed | 433727.78 ± 0.3% | | 1.00 | 1.25 | 8993.33 |
| imported/rsc/medium-1mb | 27 | 13952200.66 ± 0.2% | not timed | not timed | 11249191.36 ± 0.2% | 48.64 ± 0.1% | not timed | not timed | 13997435.75 ± 0.1% | | 1.00 | 1.24 | 286860.12 |
| imported/rsc/hard-32 | 58 | 423.76 ± 2.0% | not timed | not timed | 362.68 ± 0.2% | 49.65 ± 8.8% | not timed | not timed | 426.42 ± 0.2% | | 0.99 | 1.17 | 8.53 |
| imported/rsc/hard-1k | 27 | 13652.25 ± 0.1% | not timed | not timed | 11467.06 ± 0.3% | 40.73 ± 0.1% | not timed | not timed | 13657.72 ± 0.0% | | 1.00 | 1.19 | 335.20 |
| imported/rsc/hard-32k | 27 | 426250.18 ± 0.2% | not timed | not timed | 363826.88 ± 0.7% | 27.32 ± 0.1% | not timed | not timed | 426587.40 ± 0.1% | | 1.00 | 1.17 | 15600.24 |
| imported/rsc/hard-1mb | 51 | 8480537.74 ± 0.1% | not timed | not timed | 7276929.75 ± 0.1% | 27.33 ± 0.1% | not timed | not timed | 8501943.99 ± 0.1% | | 1.00 | 1.17 | 310270.21 |
| imported/rsc/reallyhard0-32 | 58 | 267.55 ± 2.6% | not timed | not timed | 223.41 ± 0.2% | 49.24 ± 8.6% | not timed | not timed | 268.18 ± 0.1% | | 1.00 | 1.20 | 5.43 |
| imported/rsc/reallyhard0-1k | 27 | 584.79 ± 0.5% | not timed | not timed | 585.58 ± 0.2% | 40.75 ± 0.1% | not timed | not timed | 583.79 ± 0.3% | | 1.00 | 1.00 | 14.35 |
| imported/rsc/reallyhard0-32k | 27 | 603.09 ± 0.3% | not timed | not timed | 612.92 ± 0.0% | 27.29 ± 0.2% | not timed | not timed | 601.89 ± 0.2% | | 1.00 | 0.98 | 22.10 |
| imported/rsc/reallyhard0-1mb | 51 | 575.30 ± 0.2% | not timed | not timed | 617.70 ± 0.1% | 27.33 ± 0.2% | not timed | not timed | 570.21 ± 1.2% | | 1.01 | 0.93 | 21.05 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.83 ± 2.0% | not timed | not timed | 197.24 ± 0.2% | 60.19 ± 16.2% | not timed | not timed | 292.15 ± 1.9% | | 1.00 | 1.48 | 4.85 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6941.88 ± 0.1% | not timed | not timed | 5971.28 ± 0.2% | 33.66 ± 4.5% | not timed | not timed | 6957.31 ± 0.0% | | 1.00 | 1.16 | 206.21 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21668.65 ± 0.3% | not timed | not timed | 19344.94 ± 0.1% | 23.50 ± 1.9% | not timed | not timed | 21748.03 ± 0.1% | | 1.00 | 1.12 | 922.14 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 20790.68 ± 1.6% | not timed | not timed | 19192.36 ± 1.5% | 23.08 ± 0.2% | not timed | not timed | 20911.84 ± 0.8% | | 0.99 | 1.08 | 900.89 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.11 ± 1.9% | not timed | not timed | 212.17 ± 0.5% | 60.36 ± 11.5% | not timed | not timed | 284.71 ± 1.7% | | 1.00 | 1.34 | 4.72 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5887.03 ± 0.2% | not timed | not timed | 6165.97 ± 0.2% | 34.36 ± 5.4% | not timed | not timed | 5885.91 ± 0.1% | | 1.00 | 0.95 | 171.33 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21068.81 ± 0.2% | not timed | not timed | 19435.21 ± 0.3% | 23.43 ± 1.2% | not timed | not timed | 21075.69 ± 0.2% | | 1.00 | 1.08 | 899.18 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20907.58 ± 1.8% | not timed | not timed | 19235.26 ± 1.8% | 23.49 ± 0.1% | not timed | not timed | 21000.18 ± 1.7% | | 1.00 | 1.09 | 889.97 |
| imported/sherlock/name-sherlock | 776 | 19295.66 ± 0.6% | not timed | not timed | 18104.17 ± 0.3% | 9795.36 ± 28.4% | not timed | not timed | 19267.72 ± 2.9% | | 1.00 | 1.07 | 1.97 |
| imported/sherlock/name-holmes | 2766 | 14544.14 ± 1.7% | not timed | not timed | 15261.59 ± 0.2% | 3156.42 ± 10.1% | not timed | not timed | 14707.87 ± 1.5% | | 0.99 | 0.95 | 4.61 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19286.92 ± 2.2% | not timed | not timed | 18029.40 ± 1.0% | 7832.25 ± 49.2% | not timed | not timed | 19319.47 ± 2.4% | | 1.00 | 1.07 | 2.46 |
| imported/sherlock/name-sherlock-casei | 816 | 15344.40 ± 0.3% | not timed | not timed | 4016.45 ± 0.2% | 32.30 ± 0.4% | not timed | not timed | 15348.40 ± 0.2% | | 1.00 | 3.82 | 474.99 |
| imported/sherlock/name-holmes-casei | 2802 | 9374.11 ± 5.4% | not timed | not timed | 3322.69 ± 0.1% | 37.48 ± 0.6% | not timed | not timed | 9351.04 ± 2.8% | | 1.00 | 2.82 | 250.14 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12231.11 ± 0.6% | not timed | not timed | 3946.02 ± 0.4% | 32.38 ± 0.1% | not timed | not timed | 12240.08 ± 0.4% | | 1.00 | 3.10 | 377.79 |
| imported/sherlock/name-whitespace | 1461 | 15024.59 ± 1.8% | not timed | not timed | 14078.79 ± 0.5% | 7184.21 ± 21.8% | not timed | not timed | 15167.62 ± 1.6% | | 0.99 | 1.07 | 2.09 |
| imported/sherlock/name-alt1 | 1142 | 11540.08 ± 0.2% | not timed | not timed | 16058.97 ± 0.9% | 4041.51 ± 17.8% | not timed | not timed | 11552.23 ± 2.7% | | 1.00 | 0.72 | 2.86 |
| imported/sherlock/name-alt2 | 3542 | 8830.22 ± 0.5% | not timed | not timed | 3830.57 ± 0.1% | 31.28 ± 0.2% | not timed | not timed | 8836.64 ± 0.8% | | 1.00 | 2.31 | 282.26 |
| imported/sherlock/name-alt3 | 4507 | 5526.29 ± 0.5% | not timed | not timed | 3629.08 ± 0.1% | 9.60 ± 0.2% | not timed | not timed | 5529.51 ± 0.4% | | 1.00 | 1.52 | 575.74 |
| imported/sherlock/name-alt3-casei | 4593 | 1527.98 ± 2.5% | not timed | not timed | 285.51 ± 0.2% | 6.31 ± 0.1% | not timed | not timed | 1529.07 ± 1.6% | | 1.00 | 5.35 | 242.27 |
| imported/sherlock/name-alt4 | 3686 | 6366.86 ± 0.1% | not timed | not timed | 3778.93 ± 0.1% | 31.17 ± 0.1% | not timed | not timed | 6353.05 ± 0.1% | | 1.00 | 1.68 | 204.26 |
| imported/sherlock/name-alt4-casei | 4254 | 2798.39 ± 2.5% | not timed | not timed | 2574.79 ± 0.2% | 19.79 ± 0.2% | not timed | not timed | 2802.47 ± 1.5% | | 1.00 | 1.09 | 141.44 |
| imported/sherlock/name-alt5 | 4028 | 6342.16 ± 0.4% | not timed | not timed | 3744.06 ± 0.2% | 21.80 ± 0.2% | not timed | not timed | 6339.40 ± 0.4% | | 1.00 | 1.69 | 290.98 |
| imported/sherlock/name-alt5-casei | 4104 | 3507.67 ± 2.3% | not timed | not timed | 2223.80 ± 0.2% | 14.27 ± 0.2% | not timed | not timed | 3512.28 ± 1.1% | | 1.00 | 1.58 | 245.85 |
| imported/sherlock/no-match-uncommon | 0 | 21226.75 ± 0.6% | not timed | not timed | 19276.52 ± 0.5% | 34012.26 ± 0.6% | not timed | not timed | 21224.41 ± 0.8% | | 1.00 | 1.10 | 0.62 |
| imported/sherlock/no-match-common | 0 | 19095.96 ± 0.6% | not timed | not timed | 19205.78 ± 0.3% | 1290.46 ± 1.4% | not timed | not timed | 19113.70 ± 0.5% | | 1.00 | 0.99 | 14.80 |
| imported/sherlock/no-match-really-common | 0 | 15103.88 ± 0.3% | not timed | not timed | 18361.47 ± 1.5% | 1287.45 ± 1.3% | not timed | not timed | 15106.69 ± 0.6% | | 1.00 | 0.82 | 11.73 |
| imported/sherlock/the-lower | 21654 | 2239.21 ± 1.0% | not timed | not timed | 2327.63 ± 0.3% | 233.64 ± 15.7% | not timed | not timed | 2241.10 ± 1.2% | | 1.00 | 0.96 | 9.58 |
| imported/sherlock/the-upper | 2223 | 12078.25 ± 2.3% | not timed | not timed | 13436.50 ± 0.8% | 2610.07 ± 1.1% | not timed | not timed | 12213.17 ± 2.2% | | 0.99 | 0.90 | 4.63 |
| imported/sherlock/the-casei | 23961 | 1939.02 ± 1.1% | not timed | not timed | 1319.93 ± 0.4% | 34.57 ± 34.3% | not timed | not timed | 1939.08 ± 0.2% | | 1.00 | 1.47 | 56.09 |
| imported/sherlock/everything-greedy | 581881 | 279.19 ± 0.2% | not timed | not timed | 165.25 ± 0.2% | 26.88 ± 18.9% | not timed | not timed | 280.16 ± 0.9% | | 1.00 | 1.69 | 10.38 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.01 ± 0.1% | not timed | not timed | 213.12 ± 0.2% | 30.44 ± 0.1% | not timed | not timed | 489.74 ± 0.2% | | 1.00 | 2.31 | 16.17 |
| imported/sherlock/letters | 447175 | 59.75 ± 1.0% | not timed | not timed | 32.85 ± 0.1% | 6.52 ± 15.3% | not timed | not timed | 60.09 ± 0.4% | | 0.99 | 1.82 | 9.17 |
| imported/sherlock/letters-upper | 14180 | 443.47 ± 1.7% | not timed | not timed | 370.97 ± 0.1% | 29.71 ± 21.7% | not timed | not timed | 446.70 ± 0.2% | | 0.99 | 1.20 | 14.93 |
| imported/sherlock/letters-lower | 432995 | 60.73 ± 1.3% | not timed | not timed | 33.94 ± 0.1% | 5.27 ± 31.7% | not timed | not timed | 61.06 ± 1.0% | | 0.99 | 1.79 | 11.53 |
| imported/sherlock/words | 447639 | 113.04 ± 1.1% | not timed | not timed | 82.97 ± 0.1% | 13.23 ± 16.5% | not timed | not timed | 112.37 ± 1.0% | | 1.01 | 1.36 | 8.54 |
| imported/sherlock/before-holmes | 4073 | 10252.90 ± 0.6% | not timed | not timed | 8419.88 ± 0.4% | 22.56 ± 0.6% | not timed | not timed | 10247.78 ± 0.3% | | 1.00 | 1.22 | 454.42 |
| imported/sherlock/before-after-holmes | 2593 | 9670.17 ± 0.9% | not timed | not timed | 9479.47 ± 0.2% | 22.61 ± 1.2% | not timed | not timed | 9687.47 ± 0.6% | | 1.00 | 1.02 | 427.61 |
| imported/sherlock/holmes-cochar-watson | 150 | 5209.81 ± 0.4% | not timed | not timed | 3427.99 ± 0.6% | 31.01 ± 0.1% | not timed | not timed | 5211.76 ± 0.2% | | 1.00 | 1.52 | 167.99 |
| imported/sherlock/holmes-coword-watson | 14309 | 1267.23 ± 5.8% | not timed | not timed | 1122.02 ± 0.4% | 6.79 ± 0.0% | not timed | not timed | 1263.70 ± 7.3% | | 1.00 | 1.13 | 186.55 |
| imported/sherlock/quotes | 14437 | 1469.38 ± 0.3% | not timed | not timed | 1750.12 ± 0.6% | 34.91 ± 0.2% | not timed | not timed | 1469.32 ± 0.2% | | 1.00 | 0.84 | 42.09 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17121.64 ± 0.4% | not timed | not timed | 15813.45 ± 0.7% | 36.61 ± 0.0% | not timed | not timed | 17078.50 ± 0.5% | | 1.00 | 1.08 | 467.69 |
| imported/sherlock/word-ending-n | 35297 | 475.52 ± 0.2% | not timed | not timed | 409.73 ± 0.1% | 22.15 ± 22.0% | not timed | not timed | 474.83 ± 1.0% | | 1.00 | 1.16 | 21.47 |
| imported/sherlock/repeated-class-negation | 2130 | 12225.84 ± 1.3% | not timed | not timed | 10799.42 ± 1.6% | 11.14 ± 0.1% | not timed | not timed | 12229.32 ± 1.0% | | 1.00 | 1.13 | 1097.17 |
| imported/sherlock/ing-suffix | 20547 | 558.58 ± 0.5% | not timed | not timed | 516.94 ± 0.1% | 27.04 ± 0.1% | not timed | not timed | 559.64 ± 0.2% | | 1.00 | 1.08 | 20.66 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1658.26 ± 0.2% | not timed | not timed | 2106.77 ± 0.2% | 19.61 ± 17.4% | not timed | not timed | 1655.79 ± 1.2% | | 1.00 | 0.79 | 84.56 |
| opt/accelerate/whole-line | 239963 | 458.66 ± 0.4% | not timed | not timed | 371.75 ± 0.3% | 90.19 ± 16.6% | not timed | not timed | 459.56 ± 0.3% | | 1.00 | 1.23 | 5.09 |
| opt/accelerate/non-dna | 16745 | 425.68 ± 9.6% | not timed | not timed | 396.54 ± 0.1% | 29.57 ± 14.4% | not timed | not timed | 429.02 ± 0.3% | | 0.99 | 1.07 | 14.39 |
| opt/backtrack/words-english | 40536 | 130.58 ± 2.2% | not timed | not timed | 94.33 ± 0.1% | 18.57 ± 5.8% | not timed | not timed | 130.57 ± 0.8% | | 1.00 | 1.38 | 7.03 |
| opt/fixed-length/too-small-ascii | 0 | 1343.68 ± 0.2% | not timed | not timed | 669.80 ± 1.5% | 79.66 ± 1.2% | not timed | not timed | 1352.13 ± 0.2% | | 0.99 | 2.01 | 16.87 |
| opt/fixed-length/too-big-ascii | 0 | 10569.53 ± 0.3% | not timed | not timed | 5762.55 ± 0.1% | 126.99 ± 1.0% | not timed | not timed | 10515.33 ± 0.3% | | 1.01 | 1.83 | 83.23 |
| opt/fixed-length/go33484-1 | 0 | 2029305.93 ± 0.6% | not timed | not timed | 1098465.17 ± 0.1% | 61747.58 ± 0.4% | not timed | not timed | 2023141.99 ± 0.0% | | 1.00 | 1.85 | 32.86 |
| opt/fixed-length/go33484-2 | 0 | 2029975.05 ± 0.1% | not timed | not timed | 1109079.31 ± 0.1% | 32234.20 ± 0.9% | not timed | not timed | 2022625.92 ± 0.1% | | 1.00 | 1.83 | 62.98 |
| opt/fixed-length/go33484-3 | 0 | 203038.79 ± 0.8% | not timed | not timed | 110673.32 ± 0.1% | 771.73 ± 0.1% | not timed | not timed | 202126.67 ± 0.7% | | 1.00 | 1.83 | 263.10 |
| opt/literal-alt/one-pattern | 1 | 561.72 ± 1.8% | not timed | not timed | 544.99 ± 0.1% | 0.40 ± 0.2% | not timed | not timed | 561.02 ± 1.6% | | 1.00 | 1.03 | 1403.70 |
| opt/onepass/fn-predicate | 916 | 373.19 ± 0.7% | not timed | not timed | 334.63 ± 0.1% | 204.68 ± 12.5% | not timed | not timed | 373.85 ± 0.7% | | 1.00 | 1.12 | 1.82 |
| opt/onepass/first-three-words-english | 35128 | 181.24 ± 10.1% | not timed | not timed | 200.62 ± 0.1% | 82.42 ± 8.8% | not timed | not timed | 183.33 ± 4.2% | | 0.99 | 0.90 | 2.20 |
| opt/prefilter/literal-english | 1 | 19617.89 ± 0.2% | not timed | not timed | 19954.26 ± 0.4% | 17426.36 ± 0.4% | not timed | not timed | 19626.95 ± 0.1% | | 1.00 | 0.98 | 1.13 |
| opt/prefilter/literal-casei-english | 1 | 13574.42 ± 0.2% | not timed | not timed | 4319.80 ± 0.1% | 32.55 ± 1.0% | not timed | not timed | 13577.42 ± 0.1% | | 1.00 | 3.14 | 417.00 |
| opt/prefilter/literal-russian | 1 | 21555.54 ± 0.4% | not timed | not timed | 20315.92 ± 0.2% | 3322.79 ± 0.4% | not timed | not timed | 21573.24 ± 0.1% | | 1.00 | 1.06 | 6.49 |
| opt/prefilter/literal-casei-russian | 1 | 8609.66 ± 0.1% | not timed | not timed | 3888.14 ± 0.1% | 31.69 ± 0.4% | not timed | not timed | 8604.52 ± 0.2% | | 1.00 | 2.21 | 271.67 |
| opt/prefilter/rust-functions | 948 | 6799.99 ± 0.2% | not timed | not timed | 8887.51 ± 0.3% | 1875.91 ± 0.4% | not timed | not timed | 6805.86 ± 0.4% | | 1.00 | 0.77 | 3.62 |
| opt/reverse-anchored/word-end | 1 | 29653066.31 ± 0.1% | not timed | not timed | 20895533.11 ± 0.7% | 50.02 ± 0.6% | not timed | not timed | 29621337.80 ± 0.1% | | 1.00 | 1.42 | 592863.46 |
| opt/reverse-inner/holmes | 2593 | 9671.47 ± 0.9% | not timed | not timed | 9470.88 ± 0.7% | 23.84 ± 1.0% | not timed | not timed | 9676.46 ± 0.9% | | 1.00 | 1.02 | 405.62 |
| opt/reverse-inner/email | 47 | 35731.24 ± 1.9% | not timed | not timed | 44818.41 ± 0.4% | 32.35 ± 0.2% | not timed | not timed | 35827.45 ± 2.4% | | 1.00 | 0.80 | 1104.60 |
| opt/reverse-inner/factored-prefix | 3542 | 595.18 ± 0.4% | not timed | not timed | 597.51 ± 0.1% | 11.68 ± 0.3% | not timed | not timed | 595.43 ± 0.0% | | 1.00 | 1.00 | 50.97 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20340.10 ± 0.2% | not timed | not timed | 615.70 ± 0.3% | 75.08 ± 0.3% | not timed | not timed | 20425.88 ± 0.3% | | 1.00 | 33.04 | 270.92 |
| opt/reverse-inner/no-quadratic-forward | 0 | 646.20 ± 5.8% | not timed | not timed | 288.56 ± 0.4% | 24.89 ± 0.0% | not timed | not timed | 672.53 ± 4.1% | | 0.96 | 2.24 | 25.96 |
| opt/reverse-suffix/holmes | 4073 | 10267.20 ± 0.3% | not timed | not timed | 8420.02 ± 0.2% | 23.99 ± 1.7% | not timed | not timed | 10257.70 ± 0.3% | | 1.00 | 1.22 | 428.06 |
| opt/reverse-suffix/no-quadratic | 0 | 20448.08 ± 0.2% | not timed | not timed | 619.36 ± 0.2% | 75.03 ± 0.1% | not timed | not timed | 20581.26 ± 0.1% | | 0.99 | 33.01 | 272.53 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 161.58 ± 3.8% | not timed | not timed | 131.16 ± 0.1% | 12.83 ± 15.2% | not timed | not timed | 161.38 ± 1.5% | | 1.00 | 1.23 | 12.59 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 158.08 ± 3.3% | not timed | not timed | 131.33 ± 0.2% | 13.27 ± 12.8% | not timed | not timed | 162.17 ± 0.2% | | 0.97 | 1.20 | 11.92 |
| reported/i1095-word-repetition/unicode-search | 512 | 208.31 ± 26.8% | not timed | not timed | 0.55 ± 0.6% | 112.55 ± 0.6% | not timed | not timed | 200.70 ± 20.9% | | 1.04 | 379.59 | 1.85 |
| reported/i1095-word-repetition/ascii-search | 256 | 316.50 ± 3.9% | not timed | not timed | 286.70 ± 0.1% | 103.52 ± 7.3% | not timed | not timed | 312.42 ± 0.5% | | 1.01 | 1.10 | 3.06 |
| reported/i13-subset-regex/original-ascii | 4094 | 10176.45 ± 0.9% | not timed | not timed | 4488.14 ± 0.5% | 11.51 ± 0.1% | not timed | not timed | 10214.23 ± 1.5% | | 1.00 | 2.27 | 884.07 |
| reported/i13-subset-regex/original-unicode | 4094 | 10149.19 ± 1.3% | not timed | not timed | 250.35 ± 3.2% | 11.52 ± 0.1% | not timed | not timed | 10106.61 ± 3.1% | | 1.00 | 40.54 | 881.35 |
| reported/i13-subset-regex/big-ascii | 1955 | 9656.56 ± 2.4% | not timed | not timed | 67.95 ± 3.6% | 9.85 ± 0.2% | not timed | not timed | 9606.81 ± 3.1% | | 1.01 | 142.11 | 979.95 |
| reported/i13-subset-regex/big-unicode | 1955 | 9571.20 ± 3.3% | not timed | not timed | 12.26 ± 54.9% | 9.85 ± 0.1% | not timed | not timed | 9663.51 ± 2.8% | | 0.99 | 780.76 | 972.03 |
| reported/i13-subset-regex/huge-ascii | 55 | 9190.84 ± 2.3% | not timed | not timed | 11.08 ± 0.1% | 8.74 ± 0.1% | not timed | not timed | 9157.89 ± 3.0% | | 1.00 | 829.47 | 1052.05 |
| reported/i13-subset-regex/huge-unicode | 55 | 9172.40 ± 2.9% | not timed | not timed | 10.95 ± 0.3% | 8.74 ± 0.4% | not timed | not timed | 9194.99 ± 2.8% | | 1.00 | 837.98 | 1049.36 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.1% | not timed | not timed | 11.06 ± 0.1% | 8.75 ± 1.0% | not timed | not timed | 5.88 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.88 ± 0.0% | not timed | not timed | 10.99 ± 0.4% | 8.76 ± 0.2% | not timed | not timed | 5.87 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 482.89 ± 0.1% | not timed | not timed | 104.22 ± 0.2% | 6.63 ± 0.2% | not timed | not timed | 482.85 ± 0.3% | | 1.00 | 4.63 | 72.81 |
| reported/i787-keywords/opt-ascii | 5674 | 482.25 ± 0.2% | not timed | not timed | 276.79 ± 0.3% | 10.32 ± 0.1% | not timed | not timed | 482.74 ± 0.3% | | 1.00 | 1.74 | 46.74 |
| slow/quadratic-regex-1x | 100 | 7.16 ± 0.5% | not timed | not timed | 4.96 ± 0.1% | 0.05 ± 0.2% | not timed | not timed | 7.17 ± 0.4% | | 1.00 | 1.45 | 144.98 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.75 ± 0.2% | 0.01 ± 0.2% | not timed | not timed | 3.43 ± 0.1% | | 1.00 | 1.25 | 269.16 |
| slow/quadratic-haystack-1x | 100 | 22.28 ± 6.9% | not timed | not timed | 10.03 ± 0.1% | 1.02 ± 13.1% | not timed | not timed | 22.26 ± 1.9% | | 1.00 | 2.22 | 21.92 |
| slow/quadratic-haystack-2x | 200 | 19.95 ± 1.3% | not timed | not timed | 5.54 ± 0.1% | 0.55 ± 0.9% | not timed | not timed | 19.70 ± 8.1% | | 1.01 | 3.60 | 36.43 |
| unicode/codepoints/any-one | 1112064 | 293.83 ± 0.4% | not timed | not timed | 173.11 ± 0.5% | 17.79 ± 21.2% | not timed | not timed | 294.29 ± 0.4% | | 1.00 | 1.70 | 16.52 |
| unicode/codepoints/any-all | 4382592 | 291.88 ± 0.4% | not timed | not timed | 246.54 ± 0.3% | 116.81 ± 0.1% | not timed | not timed | 292.30 ± 0.3% | | 1.00 | 1.18 | 2.50 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.78 ± 1.0% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.97 ± 0.3% | not timed | not timed | 616.06 ± 0.2% | 135.14 ± 0.2% | not timed | not timed | 603.50 ± 0.1% | | 1.00 | 0.98 | 4.47 |
| unicode/overlapping-words/ascii | 6156 | 45.08 ± 0.3% | not timed | not timed | 37.96 ± 0.3% | 3.93 ± 1.1% | not timed | not timed | 45.07 ± 0.1% | | 1.00 | 1.19 | 11.46 |
| unicode/overlapping-words/english | 6156 | 20.05 ± 2.5% | not timed | not timed | 3.80 ± 0.2% | 2.34 ± 0.2% | not timed | not timed | 18.19 ± 0.1% | | 1.10 | 5.27 | 8.56 |
| unicode/overlapping-words/russian | 5710 | 9.83 ± 5.8% | not timed | not timed | 3.58 ± 0.4% | 6.23 ± 9.8% | not timed | not timed | 9.02 ± 0.3% | | 1.09 | 2.74 | 1.58 |
| unicode/word/boundary-any-english | 450561 | 124.58 ± 4.8% | not timed | not timed | 83.23 ± 0.2% | 11.40 ± 12.6% | not timed | not timed | 125.96 ± 0.6% | | 0.99 | 1.50 | 10.93 |
| unicode/word/boundary-long-english | 3466 | 609.47 ± 0.5% | not timed | not timed | 606.16 ± 0.1% | 32.68 ± 1.0% | not timed | not timed | 609.23 ± 0.3% | | 1.00 | 1.01 | 18.65 |
| unicode/word/around-holmes-english | 27 | 18286.24 ± 0.3% | not timed | not timed | 19552.77 ± 0.3% | 22.08 ± 1.0% | not timed | not timed | 18314.24 ± 0.5% | | 1.00 | 0.94 | 828.34 |
| wild/bibleref/long | 874 | 566.29 ± 0.1% | not timed | not timed | 584.11 ± 0.0% | 6.83 ± 0.1% | not timed | not timed | 567.60 ± 0.1% | | 1.00 | 0.97 | 82.88 |
| wild/bibleref/short | 30 | 28.04 ± 8.3% | not timed | not timed | 31.23 ± 0.4% | 14.07 ± 8.6% | not timed | not timed | 28.50 ± 7.6% | | 0.98 | 0.90 | 1.99 |
| wild/bibleref/line | 874 | 393.43 ± 0.1% | not timed | not timed | 218.07 ± 0.2% | 9.28 ± 0.3% | not timed | not timed | 393.15 ± 0.1% | | 1.00 | 1.80 | 42.39 |
| wild/caddy/caddy | 6 | 413.24 ± 9.2% | not timed | not timed | 241.56 ± 0.1% | 68.92 ± 15.7% | not timed | not timed | 413.76 ± 0.2% | | 1.00 | 1.71 | 6.00 |
| wild/dot-star-capture/rust-src-tools | 6 | 1058.83 ± 1.0% | not timed | not timed | 350.53 ± 0.3% | 13.56 ± 0.2% | not timed | not timed | 1062.56 ± 0.7% | | 1.00 | 3.02 | 78.09 |
| wild/ruff/noqa | 84 | 441.24 ± 0.0% | not timed | not timed | 479.36 ± 0.1% | 19.80 ± 2.1% | not timed | not timed | 440.92 ± 3.0% | | 1.00 | 0.92 | 22.29 |
| wild/ruff/unnecessary-coding-comment | 16 | 984.08 ± 0.4% | not timed | not timed | 703.70 ± 0.1% | 136.49 ± 10.9% | not timed | not timed | 985.14 ± 0.5% | | 1.00 | 1.40 | 7.21 |
| wild/ruff/string-quote-prefix | 2972 | 1420.21 ± 0.7% | not timed | not timed | 439.59 ± 0.1% | 376.74 ± 30.6% | not timed | not timed | 1421.95 ± 0.7% | | 1.00 | 3.23 | 3.77 |
| wild/ruff/space-around-operator | 1224378 | 223.01 ± 2.0% | not timed | not timed | 187.50 ± 0.1% | 18.28 ± 2.0% | not timed | not timed | 223.23 ± 1.5% | | 1.00 | 1.19 | 12.20 |
| wild/ruff/shebang | 282 | 1019.14 ± 0.5% | not timed | not timed | 329.55 ± 0.1% | 121.85 ± 9.9% | not timed | not timed | 1017.46 ± 0.4% | | 1.00 | 3.09 | 8.36 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13521.03 ± 0.2% | not timed | not timed | 13838.54 ± 0.4% | 6931.51 ± 0.8% | not timed | not timed | 13516.96 ± 0.3% | | 1.00 | 0.98 | 1.95 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12861.65 ± 0.5% | not timed | not timed | 13495.47 ± 0.3% | 6395.87 ± 0.6% | not timed | not timed | 12874.33 ± 0.5% | | 1.00 | 0.95 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12667.39 ± 0.7% | not timed | not timed | 13551.66 ± 1.0% | 6701.80 ± 36.8% | not timed | not timed | 12688.30 ± 5.2% | | 1.00 | 0.93 | 1.89 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9759.72 ± 0.1% | not timed | not timed | 13569.91 ± 0.3% | 6766.26 ± 0.3% | not timed | not timed | 9743.87 ± 0.4% | | 1.00 | 0.72 | 1.44 |
| wild/url/search | 234965 | 463.98 ± 1.1% | not timed | not timed | 65.45 ± 0.3% | 2.23 ± 0.7% | not timed | not timed | 464.64 ± 0.7% | | 1.00 | 7.09 | 208.09 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 1.3% | not timed | not timed | 0.01 ± 1.3% | 0.01 ± 14.5% | not timed | not timed | 0.03 ± 44.7% | | 0.99 | 3.05 | 4.03 |
| dictionary/compile/english-15 | 1 | 0.35 ± 0.4% | not timed | not timed | 0.07 ± 0.5% | 0.10 ± 10.6% | not timed | not timed | 0.35 ± 37.4% | | 1.00 | 4.95 | 3.42 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 0.9% | not timed | not timed | 0.02 ± 1.1% | 35.53 ± 5.1% | not timed | not timed | 0.22 ± 1.0% | | 1.04 | 12.10 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 45.94 ± 20.6% | not timed | not timed | 11.55 ± 0.3% | 59.21 ± 41.7% | not timed | not timed | 46.44 ± 3.1% | | 0.99 | 3.98 | 0.78 |
| reported/i787-keywords/compile | 1 | 35.91 ± 15.8% | not timed | not timed | 2.12 ± 1.1% | 17.10 ± 23.6% | not timed | not timed | 35.92 ± 2.5% | | 1.00 | 16.98 | 2.10 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 371.15 ± 2.5% | not timed | not timed | 118.09 ± 0.3% | 575.48 ± 25.6% | not timed | not timed | 376.16 ± 3.5% | | 0.99 | 3.14 | 0.64 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.70 ± 2.3% | not timed | not timed | 4.07 ± 0.9% | 43.56 ± 21.7% | not timed | not timed | 46.33 ± 16.7% | | 0.99 | 11.22 | 1.05 |
| unicode/compile/one-letter | 53 | 6.49 ± 12.5% | not timed | not timed | 4.52 ± 0.5% | 64.94 ± 3.3% | not timed | not timed | 6.58 ± 13.7% | | 0.99 | 1.44 | 0.0999 |
| unicode/compile/fifty-letters | 1 | 1.02 ± 16.3% | not timed | not timed | 0.10 ± 0.8% | 65.52 ± 3.3% | not timed | not timed | 1.01 ± 15.1% | | 1.01 | 10.31 | 0.0155 |
| unicode/compile/fifty-letters-ascii | 1 | 220.73 ± 3.8% | not timed | not timed | 53.22 ± 0.1% | 186.04 ± 15.9% | not timed | not timed | 227.29 ± 2.0% | | 0.97 | 4.15 | 1.19 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 354.26 ± 16.0% | not timed | not timed | 47.39 ± 0.2% | 678.29 ± 30.8% | not timed | not timed | 356.56 ± 4.0% | | 0.99 | 7.48 | 0.52 |
| unicode/compile/match-every-line-ascii | 4 | 622.96 ± 15.0% | not timed | not timed | 145.90 ± 0.2% | 670.14 ± 24.4% | not timed | not timed | 633.86 ± 4.1% | | 0.98 | 4.27 | 0.93 |
| unicode/compile/negated-class-matches-codepoint | 1 | 311.10 ± 4.1% | not timed | not timed | 51.48 ± 0.2% | 1212.89 ± 13.1% | not timed | not timed | 313.32 ± 3.5% | | 0.99 | 6.04 | 0.26 |
| wild/bibleref/compile | 3 | 5.75 ± 2.5% | not timed | not timed | 1.92 ± 2.1% | 30.63 ± 6.0% | not timed | not timed | 5.82 ± 2.1% | | 0.99 | 2.99 | 0.19 |
| wild/url/compile | 1 | 0.53 ± 15.0% | not timed | not timed | 0.14 ± 0.4% | 0.42 ± 27.8% | not timed | not timed | 0.55 ± 19.2% | | 0.98 | 3.70 | 1.26 |

