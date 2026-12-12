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
| literal: a word | 217 | 18783.12 ± 3.2% | 10530.54 ± 0.4% | 29.21 ± 0.3% | 17812.57 ± 2.1% | 8943.81 ± 7.0% | 17.40 ± 0.3% | 86.04 ± 0.3% | 19004.45 ± 3.1% | 1.78 | 0.99 | 1.05 | 2.10 |
| literal: a word that is not there | 0 | 20781.24 ± 1.7% | 9752.34 ± 0.7% | 29.03 ± 0.6% | 19341.88 ± 1.2% | 27167.23 ± 2.5% | 17.23 ± 0.2% | 82.13 ± 0.4% | 20729.69 ± 2.2% | 2.13 | 1.00 | 1.07 | 0.76 |
| literal: one of four words | 661 | 6381.50 ± 0.4% | 1775.06 ± 0.3% | 15.63 ± 0.2% | 3933.96 ± 0.2% | 21.84 ± 0.2% | 5.23 ± 0.1% | 6.75 ± 0.1% | 6404.22 ± 2.9% | 3.60 | 1.00 | 1.62 | 292.18 |
| literal: a word in any case | 217 | 13948.57 ± 0.5% | 1903.12 ± 0.3% | 21.83 ± 0.4% | 3957.95 ± 0.3% | 37.91 ± 0.2% | refused | differs | 14024.15 ± 1.1% | 7.33 | 0.99 | 3.52 | 367.92 |
| literal: an href attribute | 33 | 15592.95 ± 1.2% | 607.51 ± 0.7% | 27.07 ± 0.5% | 16783.42 ± 1.7% | 2238.56 ± 0.6% | 13.29 ± 0.1% | 75.36 ± 0.1% | 15390.69 ± 1.5% | 25.67 | 1.01 | 0.93 | 6.97 |
| literal: a word, second text | 123 | 19008.96 ± 1.8% | 4526.35 ± 0.2% | 28.64 ± 0.2% | 17941.76 ± 1.3% | 7650.70 ± 4.2% | 19.50 ± 0.6% | 69.43 ± 0.4% | 19082.57 ± 1.3% | 4.20 | 1.00 | 1.06 | 2.48 |
| class: two capitalized words | 1331 | 1149.42 ± 0.4% | 601.25 ± 0.3% | 27.15 ± 0.4% | 580.40 ± 0.2% | 40.49 ± 7.2% | 14.92 ± 0.4% | 68.51 ± 0.4% | 1147.32 ± 0.1% | 1.91 | 1.00 | 1.98 | 28.39 |
| class: a word that ends in ing | 3399 | 573.24 ± 0.3% | 573.10 ± 0.4% | 18.65 ± 0.1% | 544.39 ± 0.1% | 29.56 ± 1.6% | 8.12 ± 0.2% | 18.15 ± 0.3% | 573.96 ± 0.6% | 1.00 | 1.00 | 1.05 | 19.39 |
| class: a word in capitals | 2332 | 1528.55 ± 0.5% | 602.86 ± 0.4% | 28.54 ± 0.2% | 570.94 ± 0.2% | 43.42 ± 7.0% | 17.09 ± 0.3% | 83.18 ± 0.6% | 1530.71 ± 0.2% | 2.54 | 1.00 | 2.68 | 35.20 |
| class: a number | 8288 | 2575.74 ± 0.5% | 845.58 ± 0.2% | 28.03 ± 0.7% | 1720.79 ± 0.4% | 39.08 ± 15.6% | 0.57 ± 0.2% | 56.22 ± 0.8% | 2580.51 ± 0.7% | 3.05 | 1.00 | 1.50 | 65.90 |
| class: two capitalized words, second text | 5359 | 519.27 ± 0.4% | 526.19 ± 0.1% | 24.59 ± 0.1% | 486.45 ± 0.2% | 34.14 ± 14.2% | 16.90 ± 0.3% | 63.68 ± 0.5% | 518.75 ± 0.2% | 0.99 | 1.00 | 1.07 | 15.21 |
| other: a word between two words | 6104 | 782.66 ± 0.3% | 597.80 ± 0.2% | 24.57 ± 0.2% | 730.91 ± 0.2% | 106.49 ± 10.3% | 11.32 ± 0.3% | 69.61 ± 0.4% | 784.04 ± 0.2% | 1.31 | 1.00 | 1.07 | 7.35 |
| other: a number before a unit, second text | 1481 | 6144.01 ± 1.3% | 1127.84 ± 0.7% | 27.43 ± 0.1% | 5640.76 ± 1.0% | 40.70 ± 0.3% | 17.69 ± 0.2% | 66.81 ± 0.2% | 6126.23 ± 1.0% | 5.45 | 1.00 | 1.09 | 150.94 |
| other: a heading's start tag | 110 | 14010.65 ± 1.8% | 742.00 ± 1.9% | 28.25 ± 0.2% | 1701.63 ± 0.8% | 1568.89 ± 8.8% | 16.17 ± 0.5% | 88.37 ± 0.4% | 13979.81 ± 2.7% | 18.88 | 1.00 | 8.23 | 8.93 |
| other: a whole word | 217 | 15855.94 ± 1.3% | 599.61 ± 0.9% | 29.05 ± 0.3% | 14408.66 ± 1.3% | 49.23 ± 0.3% | 13.45 ± 0.3% | 55.84 ± 0.1% | 15990.36 ± 1.8% | 26.44 | 0.99 | 1.10 | 322.06 |
| other: a line's first word, second text | 3716 | 2578.23 ± 1.1% | 590.58 ± 0.2% | 30.65 ± 0.2% | 1725.74 ± 0.5% | 63.11 ± 2.6% | refused | refused | 2582.62 ± 1.1% | 4.37 | 1.00 | 1.49 | 40.86 |
| other: fourteen octets before an x | 87 | 21523.96 ± 2.9% | 233.16 ± 0.5% | 7.57 ± 0.1% | 3962.75 ± 0.7% | 10.64 ± 0.1% | differs | 17.53 ± 0.1% | 21267.03 ± 4.9% | 92.31 | 1.01 | 5.43 | 2023.53 |
| other: a Greek word | 21815 | 529.31 ± 0.4% | 418.85 ± 0.4% | 38.75 ± 0.1% | 288.88 ± 0.3% | 49.28 ± 11.7% | differs | refused | 531.51 ± 0.5% | 1.26 | 1.00 | 1.83 | 10.74 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.60 ± 0.2% | 29.46 ± 0.3% | 0.99 ± 0.6% | 19.46 ± 0.3% | 2.76 ± 0.8% | differs | 3.99 ± 0.3% | 29.58 ± 0.3% | 1.00 | 1.00 | 1.52 | 10.72 |
| a UUID | 32895 | 24.38 ± 0.1% | 24.25 ± 0.2% | 0.82 ± 0.4% | 15.04 ± 0.4% | 3.11 ± 0.1% | 0.65 ± 0.2% | 3.59 ± 0.5% | 24.26 ± 0.2% | 1.01 | 1.01 | 1.62 | 7.85 |
| an IPv4 address | 33176 | 38.02 ± 0.2% | 38.97 ± 0.4% | 2.26 ± 0.2% | 28.54 ± 0.3% | 6.55 ± 0.1% | differs | 4.11 ± 0.1% | 38.95 ± 0.4% | 0.98 | 0.98 | 1.33 | 5.80 |
| a date and time | 32954 | 34.35 ± 0.3% | 34.22 ± 0.3% | 1.59 ± 0.2% | 21.18 ± 0.6% | 7.03 ± 0.2% | 1.02 ± 0.1% | 7.08 ± 0.6% | 34.20 ± 0.2% | 1.00 | 1.00 | 1.62 | 4.89 |
| a field path | 32606 | 33.02 ± 0.2% | 33.04 ± 0.3% | 1.13 ± 0.2% | 23.02 ± 0.2% | 3.48 ± 1.8% | differs | 2.88 ± 0.5% | 32.96 ± 0.6% | 1.00 | 1.00 | 1.43 | 9.50 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.09 ± 0.2% | 11.10 ± 0.2% | 11.10 ± 0.3% | 11.28 ± 0.1% | 4.88 ± 2.1% | 0.77 ± 0.4% | none | 11.09 ± 0.2% | 1.00 | 1.00 | 0.98 | 2.27 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 214.83 ± 0.2% | 214.85 ± 0.2% | 256.20 ± 0.1% | 87.16 ± 0.2% | 220.84 ± 1.7% | 481.15 ± 0.5% | 3770.91 ± 0.4% | 214.82 ± 0.1% | 1.00 | 1.00 | 2.46 | 0.97 |
| a UUID | 62 | 148.49 ± 0.2% | 148.47 ± 0.1% | 167.29 ± 0.2% | 46.03 ± 0.4% | 98.35 ± 15.8% | 182.34 ± 1.4% | 4478.91 ± 1.0% | 148.58 ± 0.3% | 1.00 | 1.00 | 3.23 | 1.51 |
| an IPv4 address | 29 | 400.34 ± 0.4% | 401.54 ± 0.4% | 574.49 ± 0.3% | 77.00 ± 1.0% | 130.47 ± 2.1% | 284.44 ± 0.3% | 7655.60 ± 0.3% | 400.42 ± 0.3% | 1.00 | 1.00 | 5.20 | 3.07 |
| a date and time | 56 | 276.89 ± 0.7% | 276.37 ± 0.6% | 348.81 ± 0.7% | 72.34 ± 0.7% | 136.62 ± 1.0% | 318.97 ± 2.6% | 4947.33 ± 0.3% | 276.88 ± 0.6% | 1.00 | 1.00 | 3.83 | 2.03 |
| a field path | 39 | 216.45 ± 0.5% | 216.54 ± 0.1% | 258.32 ± 0.1% | 79.24 ± 0.1% | 202.49 ± 1.1% | 494.15 ± 1.2% | 4824.19 ± 0.5% | 216.37 ± 0.2% | 1.00 | 1.00 | 2.73 | 1.07 |
| literal: a word | 7 | 543.81 ± 0.2% | 580.34 ± 0.5% | 1034.97 ± 0.5% | 520.57 ± 0.7% | 626.93 ± 1.0% | 922.55 ± 0.6% | 30323.77 ± 0.1% | 544.66 ± 0.5% | 0.94 | 1.00 | 1.04 | 0.87 |
| literal: a word that is not there | 8 | 517.20 ± 0.3% | 555.30 ± 0.3% | 963.55 ± 0.2% | 467.95 ± 0.4% | 602.24 ± 1.9% | 874.22 ± 0.6% | 29066.35 ± 0.1% | 517.32 ± 0.2% | 0.93 | 1.00 | 1.11 | 0.86 |
| literal: one of four words | 26 | 221.52 ± 0.4% | 339.99 ± 0.7% | 460.71 ± 0.6% | 49.15 ± 1.3% | 242.08 ± 1.5% | 346.65 ± 2.5% | 15508.68 ± 0.2% | 221.61 ± 0.5% | 0.65 | 1.00 | 4.51 | 0.92 |
| literal: a word in any case | 11 | 417.27 ± 0.2% | 443.71 ± 0.2% | 664.48 ± 0.1% | 15.60 ± 0.3% | 645.17 ± 1.6% | refused | 23484.84 ± 0.3% | 417.50 ± 0.4% | 0.94 | 1.00 | 26.74 | 0.65 |
| literal: an href attribute | 12 | 290.86 ± 0.1% | 299.77 ± 0.6% | 387.96 ± 0.4% | 45.08 ± 1.0% | 498.07 ± 1.4% | 773.52 ± 0.5% | 21625.26 ± 0.1% | 290.93 ± 0.4% | 0.97 | 1.00 | 6.45 | 0.58 |
| literal: a word, second text | 10 | 475.21 ± 1.6% | 515.51 ± 1.1% | 849.86 ± 0.6% | 411.18 ± 4.0% | 534.89 ± 1.0% | 799.33 ± 0.8% | 27053.01 ± 0.1% | 476.01 ± 0.6% | 0.92 | 1.00 | 1.16 | 0.89 |
| class: two capitalized words | 23 | 416.61 ± 0.4% | 444.58 ± 0.4% | 663.17 ± 0.5% | 101.44 ± 0.1% | 499.92 ± 1.2% | 734.56 ± 1.1% | 6346.73 ± 0.1% | 417.26 ± 0.5% | 0.94 | 1.00 | 4.11 | 0.83 |
| class: a word that ends in ing | 9 | 508.34 ± 0.2% | 566.03 ± 0.3% | 999.27 ± 0.3% | 133.25 ± 0.7% | 750.19 ± 1.0% | 1104.03 ± 0.8% | 15773.82 ± 0.1% | 508.43 ± 0.3% | 0.90 | 1.00 | 3.82 | 0.68 |
| class: a word in capitals | 16 | 478.51 ± 0.3% | 515.82 ± 0.2% | 862.41 ± 0.2% | 137.16 ± 1.5% | 748.59 ± 0.7% | 1023.68 ± 1.0% | 8329.51 ± 0.5% | 478.60 ± 0.2% | 0.93 | 1.00 | 3.49 | 0.64 |
| class: a number | 6 | 603.02 ± 0.5% | 661.34 ± 0.3% | 1310.04 ± 0.1% | 41.77 ± 0.8% | 1393.64 ± 0.9% | 1870.69 ± 1.1% | 22682.67 ± 0.1% | 602.45 ± 0.3% | 0.91 | 1.00 | 14.44 | 0.43 |
| class: two capitalized words, second text | 23 | 417.15 ± 0.3% | 444.32 ± 0.3% | 663.12 ± 0.4% | 101.20 ± 2.1% | 498.99 ± 0.5% | 765.95 ± 0.4% | 6345.62 ± 0.2% | 417.46 ± 0.4% | 0.94 | 1.00 | 4.12 | 0.84 |
| other: a word between two words | 13 | 472.19 ± 0.2% | 489.27 ± 0.4% | 769.72 ± 0.0% | 135.71 ± 0.2% | 503.45 ± 0.8% | 815.42 ± 0.6% | 14645.19 ± 0.1% | 472.40 ± 0.2% | 0.97 | 1.00 | 3.48 | 0.94 |
| other: a number before a unit, second text | 15 | 376.74 ± 0.3% | 412.45 ± 0.6% | 603.50 ± 0.4% | 39.45 ± 1.1% | 634.12 ± 0.5% | 889.38 ± 0.2% | 15214.86 ± 0.1% | 376.89 ± 0.3% | 0.91 | 1.00 | 9.55 | 0.59 |
| other: a heading's start tag | 13 | 306.51 ± 0.7% | 312.61 ± 0.2% | 410.95 ± 0.5% | 43.00 ± 0.3% | 629.32 ± 0.2% | 858.74 ± 0.2% | 18046.39 ± 0.1% | 307.22 ± 0.6% | 0.98 | 1.00 | 7.13 | 0.49 |
| other: a whole word | 11 | 491.24 ± 0.3% | 519.83 ± 0.2% | 852.71 ± 0.1% | 120.17 ± 1.4% | 566.64 ± 1.7% | 828.13 ± 0.3% | 26401.65 ± 0.7% | 491.95 ± 0.6% | 0.94 | 1.00 | 4.09 | 0.87 |
| other: a line's first word, second text | 17 | 482.94 ± 0.7% | 513.34 ± 0.1% | 843.76 ± 0.4% | 129.56 ± 0.5% | 704.71 ± 1.0% | refused | refused | 483.54 ± 0.3% | 0.94 | 1.00 | 3.73 | 0.69 |
| other: fourteen octets before an x | 16 | 101.11 ± 0.3% | 143.34 ± 0.2% | 163.72 ± 0.6% | 15.12 ± 0.1% | 453.16 ± 1.4% | 411.18 ± 0.6% | 12662.12 ± 0.2% | 101.06 ± 0.3% | 0.71 | 1.00 | 6.69 | 0.22 |
| other: a Greek word | 8 | 410.85 ± 0.4% | 560.68 ± 0.3% | 1001.55 ± 0.1% | 58.93 ± 0.3% | 1377.42 ± 1.3% | 1827.47 ± 0.5% | refused | 410.52 ± 0.2% | 0.73 | 1.00 | 6.97 | 0.30 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17172.86 ± 1.2% | not timed | not timed | 16095.75 ± 2.6% | 1975.32 ± 11.6% | not timed | not timed | 17165.85 ± 1.1% | | 1.00 | 1.07 | 8.69 |
| 01-literal/sherlock-casei-en | 522 | 11755.93 ± 2.8% | not timed | not timed | 3585.34 ± 0.2% | 32.50 ± 0.3% | not timed | not timed | 11867.97 ± 1.3% | | 0.99 | 3.28 | 361.69 |
| 01-literal/sherlock-ru | 724 | 17900.09 ± 0.8% | not timed | not timed | 17228.33 ± 0.8% | 1458.01 ± 8.2% | not timed | not timed | 17934.58 ± 0.3% | | 1.00 | 1.04 | 12.28 |
| 01-literal/sherlock-casei-ru | 746 | 6156.84 ± 0.6% | not timed | not timed | 3315.19 ± 0.2% | 31.68 ± 1.1% | not timed | not timed | 6094.79 ± 0.4% | | 1.01 | 1.86 | 194.36 |
| 01-literal/sherlock-zh | 30 | 18278.16 ± 0.4% | not timed | not timed | 18505.43 ± 2.0% | 2662.37 ± 15.3% | not timed | not timed | 18306.20 ± 0.4% | | 1.00 | 0.99 | 6.87 |
| 02-literal-alternate/sherlock-en | 714 | 6097.26 ± 0.6% | not timed | not timed | 3928.95 ± 0.1% | 16.60 ± 10.9% | not timed | not timed | 6112.54 ± 0.3% | | 1.00 | 1.55 | 367.39 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1966.75 ± 1.9% | not timed | not timed | 695.98 ± 0.3% | 11.09 ± 0.0% | not timed | not timed | 1976.98 ± 1.5% | | 0.99 | 2.83 | 177.40 |
| 02-literal-alternate/sherlock-ru | 899 | 5545.62 ± 0.2% | not timed | not timed | 3243.82 ± 0.2% | 22.58 ± 0.1% | not timed | not timed | 5546.45 ± 0.2% | | 1.00 | 1.71 | 245.59 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2051.29 ± 0.6% | not timed | not timed | 1220.99 ± 0.7% | 9.13 ± 0.1% | not timed | not timed | 2050.50 ± 0.5% | | 1.00 | 1.68 | 224.64 |
| 02-literal-alternate/sherlock-zh | 207 | 7303.14 ± 0.7% | not timed | not timed | 4152.84 ± 0.4% | 31.40 ± 0.1% | not timed | not timed | 7323.04 ± 0.4% | | 1.00 | 1.76 | 232.56 |
| 03-date/ascii | 111817 | 131.84 ± 0.7% | not timed | not timed | 96.18 ± 0.1% | 0.20 ± 3.1% | not timed | not timed | 132.26 ± 0.7% | | 1.00 | 1.37 | 651.37 |
| 04-ruff-noqa/real | 84 | 440.64 ± 0.3% | not timed | not timed | 459.81 ± 0.1% | 19.64 ± 1.3% | not timed | not timed | 441.19 ± 0.2% | | 1.00 | 0.96 | 22.43 |
| 04-ruff-noqa/tweaked | 44 | 834.35 ± 0.2% | not timed | not timed | 457.77 ± 0.1% | 364.86 ± 0.5% | not timed | not timed | 832.53 ± 0.1% | | 1.00 | 1.82 | 2.29 |
| 05-lexer-veryl/single | 124800 | 5.48 ± 0.9% | not timed | not timed | 5.11 ± 0.2% | 0.20 ± 5.2% | not timed | not timed | 5.51 ± 0.7% | | 1.00 | 1.07 | 26.98 |
| 06-cloud-flare-redos/original | 107 | 444.08 ± 0.6% | not timed | not timed | 213.68 ± 0.2% | 24.87 ± 0.1% | not timed | not timed | 444.02 ± 0.2% | | 1.00 | 2.08 | 17.86 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.70 ± 4.5% | not timed | not timed | 225.95 ± 0.1% | 26.59 ± 4.5% | not timed | not timed | 447.20 ± 0.3% | | 1.00 | 1.98 | 16.80 |
| 06-cloud-flare-redos/simplified-long | 10000 | 626.24 ± 1.9% | not timed | not timed | 252.91 ± 0.1% | 28.64 ± 0.1% | not timed | not timed | 627.13 ± 1.9% | | 1.00 | 2.48 | 21.87 |
| 07-unicode-character-data/parse-line | 558784 | 237.72 ± 0.4% | not timed | not timed | 170.20 ± 0.2% | 43.13 ± 0.7% | not timed | not timed | 235.45 ± 0.4% | | 1.01 | 1.40 | 5.51 |
| 08-words/all-english | 56691 | 124.71 ± 0.4% | not timed | not timed | 82.96 ± 0.1% | 11.87 ± 11.8% | not timed | not timed | 124.92 ± 0.6% | | 1.00 | 1.50 | 10.51 |
| 08-words/long-english | 839 | 616.18 ± 0.3% | not timed | not timed | 594.66 ± 0.2% | 32.49 ± 1.0% | not timed | not timed | 616.13 ± 0.4% | | 1.00 | 1.04 | 18.97 |
| 09-aws-keys/full | 0 | 994.91 ± 0.2% | not timed | not timed | 458.44 ± 0.1% | 64.57 ± 3.5% | not timed | not timed | 993.45 ± 0.2% | | 1.00 | 2.17 | 15.41 |
| 09-aws-keys/quick | 0 | 960.36 ± 0.2% | not timed | not timed | 979.55 ± 0.1% | 421.88 ± 0.9% | not timed | not timed | 961.27 ± 0.2% | | 1.00 | 0.98 | 2.28 |
| 10-bounded-repeat/letters-en | 1833 | 582.93 ± 2.2% | not timed | not timed | 517.44 ± 0.5% | 19.46 ± 0.6% | not timed | not timed | 581.38 ± 2.2% | | 1.00 | 1.13 | 29.95 |
| 10-bounded-repeat/letters-ru | 3475 | 503.04 ± 1.4% | not timed | not timed | 478.18 ± 0.1% | 22.07 ± 9.4% | not timed | not timed | 505.92 ± 0.6% | | 0.99 | 1.05 | 22.79 |
| 10-bounded-repeat/context | 53 | 106.93 ± 2.0% | not timed | not timed | 65.93 ± 0.6% | 19.78 ± 0.2% | not timed | not timed | 107.48 ± 1.8% | | 0.99 | 1.62 | 5.41 |
| 10-bounded-repeat/capitals | 11 | 635.54 ± 8.2% | not timed | not timed | 617.44 ± 0.1% | 36.48 ± 0.1% | not timed | not timed | 636.21 ± 8.0% | | 1.00 | 1.03 | 17.42 |
| 11-unstructured-to-json/extract | 600 | 89.84 ± 0.8% | not timed | not timed | 76.75 ± 1.1% | 48.90 ± 0.5% | not timed | not timed | 89.51 ± 0.2% | | 1.00 | 1.17 | 1.84 |
| 12-dictionary/single | 1 | 558.66 ± 1.2% | not timed | not timed | 559.91 ± 0.1% | 0.41 ± 0.1% | not timed | not timed | 560.61 ± 1.4% | | 1.00 | 1.00 | 1362.81 |
| 14-quadratic/1x | 100 | 22.23 ± 1.3% | not timed | not timed | 10.03 ± 0.0% | 0.98 ± 3.3% | not timed | not timed | 22.34 ± 1.8% | | 1.00 | 2.22 | 22.64 |
| 14-quadratic/2x | 200 | 19.95 ± 1.5% | not timed | not timed | 5.52 ± 0.1% | 0.53 ± 0.5% | not timed | not timed | 19.93 ± 1.1% | | 1.00 | 3.61 | 37.40 |
| 14-quadratic/10x | 1000 | 12.43 ± 0.4% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.5% | not timed | not timed | 12.41 ± 0.3% | | 1.00 | 10.26 | 107.62 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.11 ± 1.8% | not timed | not timed | 0.34 ± 0.8% | 0.55 ± 1.7% | not timed | not timed | 1.11 ± 2.4% | | 1.00 | 3.27 | 2.02 |
| 04-ruff-noqa/compile-real | 1 | 104.31 ± 0.4% | not timed | not timed | 13.91 ± 0.7% | 138.08 ± 3.8% | not timed | not timed | 104.45 ± 0.4% | | 1.00 | 7.50 | 0.76 |
| 05-lexer-veryl/compile-single | 1 | 14.53 ± 1.4% | not timed | not timed | 2.51 ± 0.8% | 6.48 ± 1.8% | not timed | not timed | 14.55 ± 0.4% | | 1.00 | 5.78 | 2.24 |
| 07-unicode-character-data/compile | 1 | 116.58 ± 1.1% | not timed | not timed | 26.04 ± 0.2% | 36.30 ± 5.0% | not timed | not timed | 116.51 ± 1.5% | | 1.00 | 4.48 | 3.21 |
| 09-aws-keys/compile-full | 1 | 54.09 ± 0.8% | not timed | not timed | 8.27 ± 0.5% | 23.35 ± 1.8% | not timed | not timed | 54.16 ± 0.4% | | 1.00 | 6.54 | 2.32 |
| 09-aws-keys/compile-quick | 1 | 182.60 ± 0.8% | not timed | not timed | 47.79 ± 0.2% | 133.55 ± 2.0% | not timed | not timed | 182.38 ± 0.2% | | 1.00 | 3.82 | 1.37 |
| 10-bounded-repeat/compile-context | 1 | 63.69 ± 0.7% | not timed | not timed | 11.18 ± 0.3% | 16.09 ± 2.9% | not timed | not timed | 63.71 ± 0.3% | | 1.00 | 5.70 | 3.96 |
| 10-bounded-repeat/compile-capitals | 1 | 77.64 ± 1.1% | not timed | not timed | 8.13 ± 0.2% | 23.85 ± 1.7% | not timed | not timed | 77.92 ± 2.2% | | 1.00 | 9.55 | 3.26 |
| 11-unstructured-to-json/compile | 1 | 179.69 ± 0.3% | not timed | not timed | 40.49 ± 0.3% | 68.26 ± 1.9% | not timed | not timed | 179.15 ± 0.8% | | 1.00 | 4.44 | 2.63 |
| 12-dictionary/compile-single | 1 | 0.34 ± 0.9% | not timed | not timed | 0.07 ± 0.4% | 0.09 ± 23.8% | not timed | not timed | 0.34 ± 0.3% | | 0.99 | 4.93 | 3.78 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.59 ± 4.6% | not timed | not timed | 6.47 ± 0.2% | 0.54 ± 18.2% | not timed | not timed | 7.61 ± 2.8% | | 1.00 | 1.17 | 14.17 |
| dictionary/search/english-10 | 690 | 420.61 ± 6.7% | not timed | not timed | 165.66 ± 0.9% | 0.00 ± 0.6% | not timed | not timed | 379.69 ± 5.9% | | 1.11 | 2.54 | 155212.22 |
| dictionary/search/english-15 | 15 | 558.20 ± 1.5% | not timed | not timed | 560.09 ± 0.1% | 0.37 ± 0.1% | not timed | not timed | 558.77 ± 1.3% | | 1.00 | 1.00 | 1511.06 |
| folly/awyer-inn-busted | 1 | 21150.55 ± 0.1% | not timed | not timed | 143.05 ± 0.0% | 43.70 ± 0.2% | not timed | not timed | 21119.29 ± 0.1% | | 1.00 | 147.85 | 483.95 |
| folly/literal-never-match-rare | 0 | 21090.38 ± 0.8% | not timed | not timed | 19893.30 ± 1.4% | 40825.97 ± 0.5% | not timed | not timed | 21096.69 ± 0.2% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12870.99 ± 3.0% | not timed | not timed | 19839.79 ± 0.3% | 2191.08 ± 1.2% | not timed | not timed | 12900.55 ± 2.8% | | 1.00 | 0.65 | 5.87 |
| folly/literal-never-match-tricksy | 1 | 8893.89 ± 0.2% | not timed | not timed | 4402.78 ± 0.1% | 2903.76 ± 5.7% | not timed | not timed | 8896.18 ± 0.2% | | 1.00 | 2.02 | 3.06 |
| grep/every-line | 239963 | 1306.24 ± 0.8% | not timed | not timed | 948.72 ± 1.3% | 381.99 ± 18.2% | not timed | not timed | 1312.02 ± 0.5% | | 1.00 | 1.38 | 3.42 |
| grep/long-words-ascii | 5073 | 526.75 ± 0.4% | not timed | not timed | 469.65 ± 0.1% | 45.92 ± 6.5% | not timed | not timed | 527.28 ± 0.4% | | 1.00 | 1.12 | 11.47 |
| imported/leipzig/twain | 811 | 18964.87 ± 3.0% | not timed | not timed | 19537.32 ± 0.7% | 11900.05 ± 0.8% | not timed | not timed | 18996.99 ± 0.6% | | 1.00 | 0.97 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9645.09 ± 2.2% | not timed | not timed | 4242.72 ± 0.1% | 37.55 ± 0.1% | not timed | not timed | 9746.70 ± 2.3% | | 0.99 | 2.27 | 256.84 |
| imported/leipzig/shing | 1540 | 14180.15 ± 4.5% | not timed | not timed | 13536.22 ± 0.4% | 34.01 ± 0.1% | not timed | not timed | 14767.54 ± 4.4% | | 0.96 | 1.05 | 416.90 |
| imported/leipzig/huck-saw | 262 | 8307.26 ± 3.5% | not timed | not timed | 5595.25 ± 0.1% | 31.67 ± 0.1% | not timed | not timed | 8421.09 ± 3.5% | | 0.99 | 1.48 | 262.31 |
| imported/leipzig/word-ending-nn | 262 | 600.77 ± 0.7% | not timed | not timed | 615.02 ± 0.1% | 24.79 ± 2.7% | not timed | not timed | 603.16 ± 1.9% | | 1.00 | 0.98 | 24.23 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10218.00 ± 0.5% | not timed | not timed | 4510.76 ± 0.4% | 11.50 ± 0.1% | not timed | not timed | 10253.22 ± 1.4% | | 1.00 | 2.27 | 888.87 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7780.32 ± 2.4% | not timed | not timed | 5481.50 ± 0.1% | 16.85 ± 0.0% | not timed | not timed | 7934.20 ± 2.3% | | 0.98 | 1.42 | 461.79 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4166.59 ± 1.2% | not timed | not timed | 416.24 ± 1.1% | 11.09 ± 0.1% | not timed | not timed | 4194.30 ± 1.7% | | 0.99 | 10.01 | 375.58 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7318.12 ± 3.4% | not timed | not timed | 614.36 ± 0.1% | 11.13 ± 0.0% | not timed | not timed | 7455.13 ± 2.9% | | 0.98 | 11.91 | 657.39 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7176.68 ± 2.3% | not timed | not timed | 614.05 ± 0.1% | 9.72 ± 0.1% | not timed | not timed | 7335.00 ± 3.1% | | 0.98 | 11.69 | 738.59 |
| imported/leipzig/tom-river | 2 | 6510.35 ± 1.5% | not timed | not timed | 5138.53 ± 0.2% | 30.96 ± 0.2% | not timed | not timed | 6595.19 ± 1.9% | | 0.99 | 1.27 | 210.26 |
| imported/leipzig/ing | 78424 | 600.63 ± 0.6% | not timed | not timed | 570.47 ± 0.6% | 28.11 ± 3.8% | not timed | not timed | 601.40 ± 0.6% | | 1.00 | 1.05 | 21.37 |
| imported/leipzig/ing-whitespace | 55248 | 1924.26 ± 1.4% | not timed | not timed | 2083.68 ± 0.3% | 20.50 ± 2.8% | not timed | not timed | 1939.56 ± 0.9% | | 0.99 | 0.92 | 93.86 |
| imported/leipzig/awyer-inn | 209 | 6356.98 ± 0.7% | not timed | not timed | 4274.86 ± 0.1% | 22.68 ± 0.1% | not timed | not timed | 6411.75 ± 1.1% | | 0.99 | 1.49 | 280.32 |
| imported/leipzig/quotes-bounded | 8886 | 2393.28 ± 1.0% | not timed | not timed | 3021.61 ± 0.3% | 38.09 ± 0.1% | not timed | not timed | 2394.80 ± 1.8% | | 1.00 | 0.79 | 62.83 |
| imported/leipzig/non-ascii-alternate | 2 | 12868.33 ± 1.8% | not timed | not timed | 5662.12 ± 0.2% | 50.85 ± 0.1% | not timed | not timed | 13038.34 ± 2.1% | | 0.99 | 2.27 | 253.05 |
| imported/leipzig/math-symbols | 69 | 1975.38 ± 0.7% | not timed | not timed | 618.31 ± 0.2% | 36.48 ± 0.2% | not timed | not timed | 1979.11 ± 0.4% | | 1.00 | 3.19 | 54.14 |
| imported/leipzig/bounded-strings-ending-z | 0 | 570.11 ± 0.2% | not timed | not timed | 615.30 ± 0.1% | 22.54 ± 0.3% | not timed | not timed | 571.55 ± 0.1% | | 1.00 | 0.93 | 25.30 |
| imported/lh3lh3-reb/uri | 17549 | 914.63 ± 0.2% | not timed | not timed | 1070.30 ± 0.1% | 28.30 ± 2.4% | not timed | not timed | 914.97 ± 0.1% | | 1.00 | 0.85 | 32.32 |
| imported/lh3lh3-reb/email | 15057 | 1319.67 ± 0.2% | not timed | not timed | 1162.91 ± 0.2% | 30.88 ± 2.4% | not timed | not timed | 1320.56 ± 0.1% | | 1.00 | 1.13 | 42.74 |
| imported/lh3lh3-reb/date | 668 | 1100.31 ± 0.2% | not timed | not timed | 1039.69 ± 0.2% | 49.68 ± 3.8% | not timed | not timed | 1100.37 ± 0.3% | | 1.00 | 1.06 | 22.15 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 659.15 ± 1.5% | not timed | not timed | 422.05 ± 0.6% | 15.75 ± 0.7% | not timed | not timed | 657.68 ± 1.1% | | 1.00 | 1.56 | 41.86 |
| imported/mariomka/email | 92 | 23218.06 ± 1.7% | not timed | not timed | 29142.06 ± 1.4% | 32.74 ± 0.6% | not timed | not timed | 23155.70 ± 1.6% | | 1.00 | 0.80 | 709.16 |
| imported/mariomka/uri | 5301 | 5532.56 ± 0.8% | not timed | not timed | 6031.48 ± 0.4% | 32.71 ± 0.4% | not timed | not timed | 5540.66 ± 0.9% | | 1.00 | 0.92 | 169.14 |
| imported/mariomka/ip | 5 | 2556.89 ± 3.8% | not timed | not timed | 2944.82 ± 2.0% | 20.99 ± 0.7% | not timed | not timed | 2541.98 ± 4.8% | | 1.01 | 0.87 | 121.83 |
| imported/rsc/no-exponential | 0 | 607.61 ± 0.3% | not timed | not timed | 316.19 ± 0.4% | 23.84 ± 0.2% | not timed | not timed | 606.93 ± 0.2% | | 1.00 | 1.92 | 25.49 |
| imported/rsc/literal | 1 | 2390.92 ± 15.0% | not timed | not timed | 1638.59 ± 1.1% | 189.97 ± 17.1% | not timed | not timed | 2383.47 ± 12.5% | | 1.00 | 1.46 | 12.59 |
| imported/rsc/not-literal | 2 | 878.90 ± 2.3% | not timed | not timed | 730.63 ± 0.5% | 46.26 ± 9.6% | not timed | not timed | 881.26 ± 0.2% | | 1.00 | 1.20 | 19.00 |
| imported/rsc/match-class | 1 | 1720.12 ± 0.2% | not timed | not timed | 1617.50 ± 0.2% | 58.40 ± 6.8% | not timed | not timed | 1719.30 ± 2.8% | | 1.00 | 1.06 | 29.45 |
| imported/rsc/match-class-in-range | 1 | 1715.16 ± 12.0% | not timed | not timed | 2359.68 ± 1.9% | 59.91 ± 1.5% | not timed | not timed | 1721.16 ± 0.2% | | 1.00 | 0.73 | 28.63 |
| imported/rsc/match-class-unicode | 1 | 551.49 ± 2.0% | not timed | not timed | 511.33 ± 0.3% | 72.49 ± 7.2% | not timed | not timed | 551.08 ± 0.2% | | 1.00 | 1.08 | 7.61 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1445.15 ± 0.1% | not timed | not timed | 942.03 ± 0.2% | 227.63 ± 0.8% | not timed | not timed | 1441.23 ± 0.1% | | 1.00 | 1.53 | 6.35 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21623.21 ± 0.6% | not timed | not timed | 14259.83 ± 0.1% | 3412.79 ± 0.6% | not timed | not timed | 21650.01 ± 0.0% | | 1.00 | 1.52 | 6.34 |
| imported/rsc/anchored-literal-short-match | 4 | 707.02 ± 1.9% | not timed | not timed | 495.38 ± 0.4% | 81.86 ± 9.5% | not timed | not timed | 716.95 ± 2.0% | | 0.99 | 1.43 | 8.64 |
| imported/rsc/anchored-literal-long-match | 4 | 10576.74 ± 2.1% | not timed | not timed | 7390.83 ± 0.2% | 1234.00 ± 0.8% | not timed | not timed | 10777.30 ± 2.2% | | 0.98 | 1.43 | 8.57 |
| imported/rsc/one-pass-short | 17 | 423.45 ± 1.3% | not timed | not timed | 215.09 ± 0.2% | 32.03 ± 11.2% | not timed | not timed | 424.19 ± 7.7% | | 1.00 | 1.97 | 13.22 |
| imported/rsc/one-pass-short-not | 17 | 278.16 ± 7.8% | not timed | not timed | 225.42 ± 0.3% | 30.67 ± 10.0% | not timed | not timed | 278.96 ± 2.7% | | 1.00 | 1.23 | 9.07 |
| imported/rsc/one-pass-long-prefix | 26 | 377.84 ± 5.4% | not timed | not timed | 282.01 ± 0.7% | 96.35 ± 18.5% | not timed | not timed | 383.71 ± 0.5% | | 0.98 | 1.34 | 3.92 |
| imported/rsc/one-pass-long-prefix-not | 26 | 380.67 ± 2.4% | not timed | not timed | 284.89 ± 0.9% | 65.61 ± 12.9% | not timed | not timed | 384.81 ± 2.2% | | 0.99 | 1.34 | 5.80 |
| imported/rsc/long-needle1 | 31 | 21853.31 ± 0.3% | not timed | not timed | 20086.65 ± 0.7% | 3.75 ± 0.5% | not timed | not timed | 21865.12 ± 0.4% | | 1.00 | 1.09 | 5822.95 |
| imported/rsc/long-needle2 | 31 | 21912.23 ± 0.5% | not timed | not timed | 215.30 ± 0.6% | 3.75 ± 0.6% | not timed | not timed | 21983.85 ± 0.2% | | 1.00 | 101.77 | 5837.94 |
| imported/rsc/easy0-32 | 26 | 1388.99 ± 2.4% | not timed | not timed | 1645.56 ± 0.9% | 148.10 ± 18.7% | not timed | not timed | 1389.13 ± 0.5% | | 1.00 | 0.84 | 9.38 |
| imported/rsc/easy0-1k | 26 | 12785.40 ± 2.4% | not timed | not timed | 12641.76 ± 0.8% | 2290.13 ± 14.6% | not timed | not timed | 12806.54 ± 2.1% | | 1.00 | 1.01 | 5.58 |
| imported/rsc/easy0-32k | 26 | 22638.71 ± 1.8% | not timed | not timed | 20387.33 ± 0.7% | 18738.49 ± 32.0% | not timed | not timed | 22661.38 ± 0.1% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21728.00 ± 3.4% | not timed | not timed | 19958.90 ± 4.1% | 37628.94 ± 2.4% | not timed | not timed | 21847.62 ± 2.9% | | 0.99 | 1.09 | 0.58 |
| imported/rsc/easy1-32 | 19 | 796.69 ± 8.7% | not timed | not timed | 640.25 ± 0.1% | 138.37 ± 18.1% | not timed | not timed | 803.33 ± 2.5% | | 0.99 | 1.24 | 5.76 |
| imported/rsc/easy1-1k | 19 | 16391.94 ± 3.0% | not timed | not timed | 12956.20 ± 0.2% | 2467.77 ± 17.0% | not timed | not timed | 16449.88 ± 2.1% | | 1.00 | 1.27 | 6.64 |
| imported/rsc/easy1-32k | 19 | 512485.84 ± 2.5% | not timed | not timed | 409605.08 ± 0.1% | 20537.50 ± 29.5% | not timed | not timed | 516140.32 ± 0.2% | | 0.99 | 1.25 | 24.95 |
| imported/rsc/easy1-1mb | 19 | 16467487.52 ± 0.1% | not timed | not timed | 13006764.77 ± 0.1% | 38159.99 ± 2.0% | not timed | not timed | 16526827.36 ± 0.2% | | 1.00 | 1.27 | 431.54 |
| imported/rsc/medium-32 | 27 | 772.37 ± 1.9% | not timed | not timed | 640.93 ± 0.2% | 69.77 ± 10.1% | not timed | not timed | 766.31 ± 0.2% | | 1.01 | 1.21 | 11.07 |
| imported/rsc/medium-1k | 27 | 13770.36 ± 0.7% | not timed | not timed | 11260.55 ± 0.1% | 72.19 ± 0.2% | not timed | not timed | 13651.69 ± 0.4% | | 1.01 | 1.22 | 190.75 |
| imported/rsc/medium-32k | 27 | 429858.97 ± 0.7% | not timed | not timed | 355225.73 ± 0.4% | 48.46 ± 0.1% | not timed | not timed | 427016.44 ± 0.4% | | 1.01 | 1.21 | 8869.70 |
| imported/rsc/medium-1mb | 27 | 13818062.41 ± 0.3% | not timed | not timed | 11277765.20 ± 0.1% | 48.49 ± 0.2% | not timed | not timed | 13662129.98 ± 0.3% | | 1.01 | 1.23 | 284955.61 |
| imported/rsc/hard-32 | 58 | 424.15 ± 0.2% | not timed | not timed | 369.76 ± 0.1% | 49.39 ± 9.6% | not timed | not timed | 421.63 ± 0.2% | | 1.01 | 1.15 | 8.59 |
| imported/rsc/hard-1k | 27 | 13534.81 ± 0.4% | not timed | not timed | 11621.27 ± 0.2% | 40.74 ± 0.1% | not timed | not timed | 13397.60 ± 0.4% | | 1.01 | 1.16 | 332.20 |
| imported/rsc/hard-32k | 27 | 422406.94 ± 0.1% | not timed | not timed | 362801.31 ± 0.0% | 29.37 ± 0.1% | not timed | not timed | 417717.95 ± 0.4% | | 1.01 | 1.16 | 14384.68 |
| imported/rsc/hard-1mb | 51 | 8436148.94 ± 0.2% | not timed | not timed | 7292662.51 ± 0.2% | 29.40 ± 0.1% | not timed | not timed | 8372971.26 ± 0.2% | | 1.01 | 1.16 | 286991.22 |
| imported/rsc/reallyhard0-32 | 58 | 266.79 ± 2.6% | not timed | not timed | 223.47 ± 0.1% | 49.56 ± 8.7% | not timed | not timed | 267.89 ± 0.2% | | 1.00 | 1.19 | 5.38 |
| imported/rsc/reallyhard0-1k | 27 | 583.77 ± 0.5% | not timed | not timed | 584.89 ± 0.1% | 40.57 ± 0.1% | not timed | not timed | 583.19 ± 0.4% | | 1.00 | 1.00 | 14.39 |
| imported/rsc/reallyhard0-32k | 27 | 603.24 ± 0.6% | not timed | not timed | 615.84 ± 0.1% | 29.08 ± 0.1% | not timed | not timed | 598.78 ± 0.5% | | 1.01 | 0.98 | 20.74 |
| imported/rsc/reallyhard0-1mb | 51 | 574.03 ± 0.2% | not timed | not timed | 611.74 ± 0.3% | 29.40 ± 0.1% | not timed | not timed | 559.95 ± 0.5% | | 1.03 | 0.94 | 19.53 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.01 ± 2.0% | not timed | not timed | 196.79 ± 0.1% | 60.94 ± 15.7% | not timed | not timed | 291.72 ± 1.9% | | 1.00 | 1.48 | 4.79 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6935.87 ± 0.1% | not timed | not timed | 5974.27 ± 0.1% | 34.19 ± 0.7% | not timed | not timed | 6952.53 ± 0.1% | | 1.00 | 1.16 | 202.86 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21716.26 ± 0.1% | not timed | not timed | 19252.12 ± 0.1% | 24.80 ± 0.5% | not timed | not timed | 21723.04 ± 0.2% | | 1.00 | 1.13 | 875.71 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21281.82 ± 2.6% | not timed | not timed | 19582.45 ± 3.3% | 24.56 ± 1.9% | not timed | not timed | 21290.99 ± 1.2% | | 1.00 | 1.09 | 866.56 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.40 ± 2.1% | not timed | not timed | 213.06 ± 0.3% | 61.09 ± 10.9% | not timed | not timed | 283.92 ± 1.6% | | 1.00 | 1.33 | 4.66 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5858.60 ± 0.1% | not timed | not timed | 6161.52 ± 0.2% | 34.51 ± 0.5% | not timed | not timed | 5852.63 ± 0.2% | | 1.00 | 0.95 | 169.77 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21037.98 ± 0.1% | not timed | not timed | 19305.76 ± 0.4% | 24.88 ± 0.7% | not timed | not timed | 21044.34 ± 0.1% | | 1.00 | 1.09 | 845.66 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20817.71 ± 1.0% | not timed | not timed | 19112.63 ± 1.2% | 25.01 ± 0.5% | not timed | not timed | 20770.06 ± 1.2% | | 1.00 | 1.09 | 832.38 |
| imported/sherlock/name-sherlock | 776 | 19349.38 ± 1.9% | not timed | not timed | 18322.44 ± 0.8% | 10116.56 ± 27.9% | not timed | not timed | 19403.15 ± 2.0% | | 1.00 | 1.06 | 1.91 |
| imported/sherlock/name-holmes | 2766 | 14492.32 ± 1.7% | not timed | not timed | 15414.79 ± 0.3% | 3143.57 ± 14.5% | not timed | not timed | 14681.66 ± 1.7% | | 0.99 | 0.94 | 4.61 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19397.89 ± 2.3% | not timed | not timed | 18352.41 ± 0.5% | 8059.49 ± 15.8% | not timed | not timed | 19405.44 ± 2.1% | | 1.00 | 1.06 | 2.41 |
| imported/sherlock/name-sherlock-casei | 816 | 15328.91 ± 0.1% | not timed | not timed | 4005.39 ± 0.1% | 32.51 ± 0.2% | not timed | not timed | 15337.93 ± 0.2% | | 1.00 | 3.83 | 471.55 |
| imported/sherlock/name-holmes-casei | 2802 | 9209.44 ± 6.4% | not timed | not timed | 3309.22 ± 0.1% | 37.59 ± 1.0% | not timed | not timed | 9273.99 ± 4.6% | | 0.99 | 2.78 | 245.00 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12229.01 ± 0.3% | not timed | not timed | 3943.22 ± 0.1% | 32.49 ± 0.2% | not timed | not timed | 12232.19 ± 0.3% | | 1.00 | 3.10 | 376.41 |
| imported/sherlock/name-whitespace | 1461 | 15209.91 ± 6.9% | not timed | not timed | 14413.56 ± 0.4% | 7043.26 ± 29.1% | not timed | not timed | 15184.37 ± 5.6% | | 1.00 | 1.06 | 2.16 |
| imported/sherlock/name-alt1 | 1142 | 11567.74 ± 0.2% | not timed | not timed | 16230.45 ± 1.2% | 4123.27 ± 22.0% | not timed | not timed | 11560.81 ± 2.6% | | 1.00 | 0.71 | 2.81 |
| imported/sherlock/name-alt2 | 3542 | 8844.53 ± 0.3% | not timed | not timed | 3821.23 ± 0.0% | 31.33 ± 0.1% | not timed | not timed | 8837.04 ± 0.2% | | 1.00 | 2.31 | 282.27 |
| imported/sherlock/name-alt3 | 4507 | 5532.05 ± 0.5% | not timed | not timed | 3620.71 ± 0.0% | 9.91 ± 4.1% | not timed | not timed | 5550.85 ± 0.3% | | 1.00 | 1.53 | 558.17 |
| imported/sherlock/name-alt3-casei | 4593 | 1508.51 ± 1.6% | not timed | not timed | 284.89 ± 0.3% | 6.46 ± 0.2% | not timed | not timed | 1518.36 ± 1.5% | | 0.99 | 5.30 | 233.49 |
| imported/sherlock/name-alt4 | 3686 | 6377.14 ± 0.2% | not timed | not timed | 3778.21 ± 0.1% | 31.18 ± 0.1% | not timed | not timed | 6375.39 ± 0.1% | | 1.00 | 1.69 | 204.52 |
| imported/sherlock/name-alt4-casei | 4254 | 2790.65 ± 2.8% | not timed | not timed | 2582.64 ± 0.1% | 19.86 ± 0.6% | not timed | not timed | 2800.25 ± 1.3% | | 1.00 | 1.08 | 140.50 |
| imported/sherlock/name-alt5 | 4028 | 6352.91 ± 0.4% | not timed | not timed | 3738.19 ± 0.2% | 21.59 ± 0.1% | not timed | not timed | 6352.52 ± 0.2% | | 1.00 | 1.70 | 294.22 |
| imported/sherlock/name-alt5-casei | 4104 | 3498.94 ± 2.4% | not timed | not timed | 2200.87 ± 0.1% | 14.36 ± 0.2% | not timed | not timed | 3510.34 ± 1.0% | | 1.00 | 1.59 | 243.70 |
| imported/sherlock/no-match-uncommon | 0 | 21291.73 ± 0.8% | not timed | not timed | 19312.51 ± 0.9% | 34884.22 ± 0.7% | not timed | not timed | 21309.43 ± 0.6% | | 1.00 | 1.10 | 0.61 |
| imported/sherlock/no-match-common | 0 | 19185.30 ± 0.4% | not timed | not timed | 19286.47 ± 0.4% | 1277.21 ± 0.7% | not timed | not timed | 19179.20 ± 0.2% | | 1.00 | 0.99 | 15.02 |
| imported/sherlock/no-match-really-common | 0 | 15053.35 ± 0.4% | not timed | not timed | 18470.92 ± 1.6% | 1273.69 ± 0.4% | not timed | not timed | 15061.62 ± 0.4% | | 1.00 | 0.81 | 11.82 |
| imported/sherlock/the-lower | 21654 | 2208.29 ± 1.3% | not timed | not timed | 2309.30 ± 0.7% | 237.22 ± 16.5% | not timed | not timed | 2221.68 ± 1.2% | | 0.99 | 0.96 | 9.31 |
| imported/sherlock/the-upper | 2223 | 12044.36 ± 2.1% | not timed | not timed | 13477.18 ± 0.7% | 2656.76 ± 1.3% | not timed | not timed | 12209.09 ± 1.9% | | 0.99 | 0.89 | 4.53 |
| imported/sherlock/the-casei | 23961 | 1925.17 ± 1.2% | not timed | not timed | 1316.36 ± 0.4% | 34.47 ± 34.5% | not timed | not timed | 1929.03 ± 0.2% | | 1.00 | 1.46 | 55.85 |
| imported/sherlock/everything-greedy | 581881 | 278.91 ± 8.3% | not timed | not timed | 165.58 ± 0.3% | 28.76 ± 13.4% | not timed | not timed | 279.13 ± 0.2% | | 1.00 | 1.68 | 9.70 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.01 ± 0.5% | not timed | not timed | 213.76 ± 0.2% | 32.86 ± 0.2% | not timed | not timed | 488.97 ± 0.2% | | 1.00 | 2.30 | 14.94 |
| imported/sherlock/letters | 447175 | 60.00 ± 1.0% | not timed | not timed | 33.15 ± 0.1% | 6.55 ± 33.9% | not timed | not timed | 59.97 ± 0.6% | | 1.00 | 1.81 | 9.16 |
| imported/sherlock/letters-upper | 14180 | 440.97 ± 1.7% | not timed | not timed | 371.00 ± 0.1% | 29.66 ± 18.9% | not timed | not timed | 445.03 ± 0.2% | | 0.99 | 1.19 | 14.87 |
| imported/sherlock/letters-lower | 432995 | 60.99 ± 0.8% | not timed | not timed | 33.92 ± 0.2% | 6.29 ± 38.1% | not timed | not timed | 61.25 ± 1.2% | | 1.00 | 1.80 | 9.69 |
| imported/sherlock/words | 447639 | 112.05 ± 0.7% | not timed | not timed | 82.49 ± 0.5% | 14.38 ± 10.4% | not timed | not timed | 111.88 ± 1.2% | | 1.00 | 1.36 | 7.79 |
| imported/sherlock/before-holmes | 4073 | 10202.30 ± 0.4% | not timed | not timed | 8469.55 ± 0.2% | 23.99 ± 1.2% | not timed | not timed | 10206.66 ± 0.1% | | 1.00 | 1.20 | 425.28 |
| imported/sherlock/before-after-holmes | 2593 | 9636.82 ± 0.9% | not timed | not timed | 9452.26 ± 0.5% | 24.10 ± 0.9% | not timed | not timed | 9630.36 ± 0.8% | | 1.00 | 1.02 | 399.82 |
| imported/sherlock/holmes-cochar-watson | 150 | 5217.70 ± 0.2% | not timed | not timed | 3421.63 ± 0.1% | 30.81 ± 0.1% | not timed | not timed | 5217.41 ± 0.3% | | 1.00 | 1.52 | 169.36 |
| imported/sherlock/holmes-coword-watson | 14309 | 1259.45 ± 1.8% | not timed | not timed | 1116.52 ± 0.3% | 6.70 ± 0.2% | not timed | not timed | 1269.46 ± 1.8% | | 0.99 | 1.13 | 187.93 |
| imported/sherlock/quotes | 14437 | 1463.66 ± 0.2% | not timed | not timed | 1746.43 ± 0.7% | 35.01 ± 0.1% | not timed | not timed | 1470.87 ± 0.2% | | 1.00 | 0.84 | 41.81 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17172.20 ± 0.2% | not timed | not timed | 15951.56 ± 0.7% | 36.49 ± 0.4% | not timed | not timed | 17152.43 ± 0.5% | | 1.00 | 1.08 | 470.60 |
| imported/sherlock/word-ending-n | 35297 | 473.94 ± 0.2% | not timed | not timed | 408.86 ± 0.1% | 23.53 ± 0.5% | not timed | not timed | 473.34 ± 0.2% | | 1.00 | 1.16 | 20.14 |
| imported/sherlock/repeated-class-negation | 2130 | 12401.40 ± 0.5% | not timed | not timed | 10937.06 ± 2.3% | 11.47 ± 0.2% | not timed | not timed | 12395.42 ± 0.8% | | 1.00 | 1.13 | 1081.54 |
| imported/sherlock/ing-suffix | 20547 | 557.27 ± 9.5% | not timed | not timed | 516.17 ± 0.1% | 28.72 ± 11.1% | not timed | not timed | 555.34 ± 0.5% | | 1.00 | 1.08 | 19.41 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1660.44 ± 0.6% | not timed | not timed | 2097.99 ± 0.7% | 20.50 ± 0.3% | not timed | not timed | 1663.56 ± 0.3% | | 1.00 | 0.79 | 80.98 |
| opt/accelerate/whole-line | 239963 | 457.84 ± 0.1% | not timed | not timed | 371.72 ± 0.3% | 91.69 ± 16.1% | not timed | not timed | 458.21 ± 0.5% | | 1.00 | 1.23 | 4.99 |
| opt/accelerate/non-dna | 16745 | 425.07 ± 1.1% | not timed | not timed | 397.69 ± 0.4% | 29.37 ± 14.8% | not timed | not timed | 427.83 ± 0.5% | | 0.99 | 1.07 | 14.47 |
| opt/backtrack/words-english | 40536 | 129.61 ± 6.5% | not timed | not timed | 94.33 ± 0.3% | 19.80 ± 7.2% | not timed | not timed | 130.02 ± 2.1% | | 1.00 | 1.37 | 6.54 |
| opt/fixed-length/too-small-ascii | 0 | 1350.84 ± 0.3% | not timed | not timed | 707.97 ± 0.6% | 79.62 ± 0.4% | not timed | not timed | 1346.78 ± 0.3% | | 1.00 | 1.91 | 16.97 |
| opt/fixed-length/too-big-ascii | 0 | 10515.25 ± 0.3% | not timed | not timed | 5718.87 ± 0.6% | 127.07 ± 3.2% | not timed | not timed | 10565.84 ± 0.4% | | 1.00 | 1.84 | 82.75 |
| opt/fixed-length/go33484-1 | 0 | 2031250.20 ± 0.4% | not timed | not timed | 1115228.47 ± 0.3% | 61429.61 ± 0.5% | not timed | not timed | 2014659.74 ± 0.5% | | 1.01 | 1.82 | 33.07 |
| opt/fixed-length/go33484-2 | 0 | 2033680.00 ± 0.4% | not timed | not timed | 1115497.84 ± 0.3% | 32233.00 ± 1.0% | not timed | not timed | 2012578.93 ± 0.4% | | 1.01 | 1.82 | 63.09 |
| opt/fixed-length/go33484-3 | 0 | 203043.91 ± 1.1% | not timed | not timed | 111782.02 ± 0.2% | 765.67 ± 0.2% | not timed | not timed | 201359.48 ± 1.2% | | 1.01 | 1.82 | 265.19 |
| opt/literal-alt/one-pattern | 1 | 557.63 ± 3.5% | not timed | not timed | 540.16 ± 0.0% | 0.40 ± 0.1% | not timed | not timed | 558.67 ± 1.5% | | 1.00 | 1.03 | 1411.05 |
| opt/onepass/fn-predicate | 916 | 375.84 ± 0.7% | not timed | not timed | 335.02 ± 0.1% | 202.55 ± 13.4% | not timed | not timed | 377.25 ± 1.0% | | 1.00 | 1.12 | 1.86 |
| opt/onepass/first-three-words-english | 35128 | 177.36 ± 9.8% | not timed | not timed | 200.24 ± 0.2% | 84.26 ± 12.0% | not timed | not timed | 183.11 ± 1.7% | | 0.97 | 0.89 | 2.11 |
| opt/prefilter/literal-english | 1 | 19509.06 ± 0.2% | not timed | not timed | 19950.91 ± 0.5% | 17432.54 ± 0.7% | not timed | not timed | 19507.20 ± 0.2% | | 1.00 | 0.98 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13491.18 ± 0.2% | not timed | not timed | 4305.75 ± 0.1% | 32.71 ± 0.2% | not timed | not timed | 13509.78 ± 0.1% | | 1.00 | 3.13 | 412.50 |
| opt/prefilter/literal-russian | 1 | 21696.91 ± 0.2% | not timed | not timed | 20263.25 ± 0.3% | 3256.52 ± 3.5% | not timed | not timed | 21754.60 ± 0.3% | | 1.00 | 1.07 | 6.66 |
| opt/prefilter/literal-casei-russian | 1 | 8562.90 ± 0.2% | not timed | not timed | 3880.82 ± 0.2% | 31.64 ± 0.5% | not timed | not timed | 8572.70 ± 0.1% | | 1.00 | 2.21 | 270.60 |
| opt/prefilter/rust-functions | 948 | 6775.63 ± 0.1% | not timed | not timed | 8903.23 ± 0.4% | 1871.38 ± 0.4% | not timed | not timed | 6785.67 ± 0.3% | | 1.00 | 0.76 | 3.62 |
| opt/reverse-anchored/word-end | 1 | 29376406.79 ± 0.1% | not timed | not timed | 21553838.53 ± 0.5% | 50.28 ± 0.3% | not timed | not timed | 29341297.03 ± 0.3% | | 1.00 | 1.36 | 584217.11 |
| opt/reverse-inner/holmes | 2593 | 9614.15 ± 0.8% | not timed | not timed | 9481.86 ± 0.2% | 23.80 ± 2.0% | not timed | not timed | 9612.88 ± 0.4% | | 1.00 | 1.01 | 403.91 |
| opt/reverse-inner/email | 47 | 35522.85 ± 1.9% | not timed | not timed | 44889.15 ± 0.6% | 32.34 ± 0.2% | not timed | not timed | 36126.84 ± 2.5% | | 0.98 | 0.79 | 1098.26 |
| opt/reverse-inner/factored-prefix | 3542 | 593.04 ± 0.3% | not timed | not timed | 594.93 ± 0.1% | 12.55 ± 0.3% | not timed | not timed | 594.11 ± 0.5% | | 1.00 | 1.00 | 47.24 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20332.49 ± 0.1% | not timed | not timed | 612.45 ± 0.4% | 74.94 ± 0.1% | not timed | not timed | 20441.70 ± 0.5% | | 0.99 | 33.20 | 271.31 |
| opt/reverse-inner/no-quadratic-forward | 0 | 646.30 ± 5.8% | not timed | not timed | 287.56 ± 0.3% | 24.76 ± 0.1% | not timed | not timed | 668.92 ± 4.4% | | 0.97 | 2.25 | 26.10 |
| opt/reverse-suffix/holmes | 4073 | 10191.74 ± 0.4% | not timed | not timed | 8422.76 ± 0.3% | 24.12 ± 0.6% | not timed | not timed | 10187.43 ± 0.4% | | 1.00 | 1.21 | 422.50 |
| opt/reverse-suffix/no-quadratic | 0 | 20471.43 ± 0.1% | not timed | not timed | 614.89 ± 0.6% | 74.98 ± 0.4% | not timed | not timed | 20594.78 ± 0.1% | | 0.99 | 33.29 | 273.03 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.59 ± 2.6% | not timed | not timed | 131.63 ± 0.2% | 13.41 ± 12.6% | not timed | not timed | 160.94 ± 3.4% | | 1.00 | 1.22 | 11.98 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 160.37 ± 4.5% | not timed | not timed | 131.79 ± 0.2% | 12.71 ± 15.0% | not timed | not timed | 161.50 ± 2.6% | | 0.99 | 1.22 | 12.62 |
| reported/i1095-word-repetition/unicode-search | 512 | 198.08 ± 22.6% | not timed | not timed | 0.55 ± 0.3% | 111.00 ± 1.5% | not timed | not timed | 204.16 ± 24.2% | | 0.97 | 361.20 | 1.78 |
| reported/i1095-word-repetition/ascii-search | 256 | 315.90 ± 0.2% | not timed | not timed | 294.63 ± 0.1% | 104.24 ± 0.8% | not timed | not timed | 321.65 ± 0.3% | | 0.98 | 1.07 | 3.03 |
| reported/i13-subset-regex/original-ascii | 4094 | 10160.24 ± 1.0% | not timed | not timed | 4482.19 ± 0.5% | 11.50 ± 0.1% | not timed | not timed | 10243.04 ± 1.4% | | 0.99 | 2.27 | 883.32 |
| reported/i13-subset-regex/original-unicode | 4094 | 9264.54 ± 16.3% | not timed | not timed | 246.91 ± 5.1% | 11.49 ± 0.1% | not timed | not timed | 9500.22 ± 16.7% | | 0.98 | 37.52 | 805.99 |
| reported/i13-subset-regex/big-ascii | 1955 | 9679.71 ± 2.3% | not timed | not timed | 67.63 ± 3.6% | 9.86 ± 0.2% | not timed | not timed | 9660.35 ± 2.5% | | 1.00 | 143.12 | 982.12 |
| reported/i13-subset-regex/big-unicode | 1955 | 9665.75 ± 2.6% | not timed | not timed | 12.26 ± 54.9% | 9.86 ± 0.1% | not timed | not timed | 9733.01 ± 2.4% | | 0.99 | 788.33 | 980.53 |
| reported/i13-subset-regex/huge-ascii | 55 | 9192.18 ± 2.9% | not timed | not timed | 10.96 ± 0.1% | 8.76 ± 0.1% | not timed | not timed | 9228.35 ± 2.7% | | 1.00 | 838.49 | 1049.53 |
| reported/i13-subset-regex/huge-unicode | 55 | 9169.94 ± 2.5% | not timed | not timed | 11.02 ± 0.4% | 8.75 ± 0.2% | not timed | not timed | 9236.38 ± 2.4% | | 0.99 | 832.01 | 1047.43 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.89 ± 0.1% | not timed | not timed | 11.04 ± 0.1% | 8.74 ± 0.9% | not timed | not timed | 5.88 ± 0.2% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.88 ± 0.1% | not timed | not timed | 10.93 ± 0.4% | 8.73 ± 0.4% | not timed | not timed | 5.88 ± 0.1% | | 1.00 | 0.54 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 481.42 ± 0.3% | not timed | not timed | 104.17 ± 0.2% | 6.53 ± 0.1% | not timed | not timed | 481.24 ± 0.4% | | 1.00 | 4.62 | 73.78 |
| reported/i787-keywords/opt-ascii | 5674 | 481.12 ± 0.3% | not timed | not timed | 274.44 ± 0.2% | 10.28 ± 0.2% | not timed | not timed | 479.91 ± 0.7% | | 1.00 | 1.75 | 46.78 |
| slow/quadratic-regex-1x | 100 | 7.17 ± 0.3% | not timed | not timed | 4.91 ± 0.4% | 0.05 ± 0.1% | not timed | not timed | 7.16 ± 0.3% | | 1.00 | 1.46 | 145.38 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.74 ± 0.3% | 0.01 ± 0.2% | not timed | not timed | 3.43 ± 0.2% | | 1.00 | 1.25 | 269.36 |
| slow/quadratic-haystack-1x | 100 | 22.26 ± 6.8% | not timed | not timed | 10.04 ± 0.2% | 1.01 ± 13.8% | not timed | not timed | 22.31 ± 1.9% | | 1.00 | 2.22 | 21.98 |
| slow/quadratic-haystack-2x | 200 | 19.98 ± 1.1% | not timed | not timed | 5.54 ± 0.1% | 0.54 ± 1.1% | not timed | not timed | 19.96 ± 7.5% | | 1.00 | 3.61 | 36.68 |
| unicode/codepoints/any-one | 1112064 | 293.48 ± 0.7% | not timed | not timed | 174.35 ± 0.1% | 18.19 ± 16.3% | not timed | not timed | 293.59 ± 0.8% | | 1.00 | 1.68 | 16.14 |
| unicode/codepoints/any-all | 4382592 | 293.15 ± 1.4% | not timed | not timed | 246.08 ± 0.2% | 117.23 ± 0.1% | not timed | not timed | 291.93 ± 1.0% | | 1.00 | 1.19 | 2.50 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.70 ± 0.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.85 ± 0.5% | not timed | not timed | 614.15 ± 0.5% | 135.29 ± 0.4% | not timed | not timed | 604.62 ± 0.7% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 44.71 ± 0.3% | not timed | not timed | 38.68 ± 0.0% | 3.94 ± 1.7% | not timed | not timed | 44.62 ± 0.2% | | 1.00 | 1.16 | 11.34 |
| unicode/overlapping-words/english | 6156 | 16.32 ± 0.3% | not timed | not timed | 4.11 ± 0.4% | 2.35 ± 0.6% | not timed | not timed | 14.80 ± 0.2% | | 1.10 | 3.97 | 6.93 |
| unicode/overlapping-words/russian | 5710 | 7.97 ± 2.8% | not timed | not timed | 4.11 ± 0.5% | 6.19 ± 8.8% | not timed | not timed | 6.64 ± 12.0% | | 1.20 | 1.94 | 1.29 |
| unicode/word/boundary-any-english | 450561 | 125.16 ± 2.9% | not timed | not timed | 82.51 ± 0.2% | 11.67 ± 16.8% | not timed | not timed | 125.06 ± 1.2% | | 1.00 | 1.52 | 10.73 |
| unicode/word/boundary-long-english | 3466 | 607.05 ± 0.9% | not timed | not timed | 606.06 ± 0.1% | 31.79 ± 1.3% | not timed | not timed | 607.18 ± 0.6% | | 1.00 | 1.00 | 19.09 |
| unicode/word/around-holmes-english | 27 | 18243.90 ± 0.3% | not timed | not timed | 19684.70 ± 0.2% | 22.26 ± 0.7% | not timed | not timed | 18156.54 ± 0.3% | | 1.00 | 0.93 | 819.68 |
| wild/bibleref/long | 874 | 566.66 ± 0.1% | not timed | not timed | 583.17 ± 0.2% | 6.81 ± 0.2% | not timed | not timed | 566.78 ± 0.2% | | 1.00 | 0.97 | 83.25 |
| wild/bibleref/short | 30 | 28.75 ± 3.4% | not timed | not timed | 30.89 ± 0.3% | 14.27 ± 10.0% | not timed | not timed | 28.48 ± 4.1% | | 1.01 | 0.93 | 2.01 |
| wild/bibleref/line | 874 | 392.84 ± 0.3% | not timed | not timed | 211.46 ± 0.5% | 9.20 ± 11.8% | not timed | not timed | 391.15 ± 3.6% | | 1.00 | 1.86 | 42.70 |
| wild/caddy/caddy | 6 | 412.94 ± 2.9% | not timed | not timed | 247.96 ± 0.2% | 67.69 ± 14.0% | not timed | not timed | 413.69 ± 0.3% | | 1.00 | 1.67 | 6.10 |
| wild/dot-star-capture/rust-src-tools | 6 | 1058.62 ± 0.3% | not timed | not timed | 350.31 ± 0.4% | 13.47 ± 0.3% | not timed | not timed | 1056.54 ± 0.5% | | 1.00 | 3.02 | 78.59 |
| wild/ruff/noqa | 84 | 440.25 ± 0.2% | not timed | not timed | 461.69 ± 0.1% | 19.48 ± 2.1% | not timed | not timed | 440.21 ± 3.3% | | 1.00 | 0.95 | 22.60 |
| wild/ruff/unnecessary-coding-comment | 16 | 979.55 ± 0.5% | not timed | not timed | 699.00 ± 0.3% | 136.56 ± 11.1% | not timed | not timed | 980.59 ± 0.5% | | 1.00 | 1.40 | 7.17 |
| wild/ruff/string-quote-prefix | 2972 | 1417.22 ± 0.7% | not timed | not timed | 403.23 ± 0.2% | 317.92 ± 25.5% | not timed | not timed | 1392.85 ± 0.7% | | 1.02 | 3.51 | 4.46 |
| wild/ruff/space-around-operator | 1224378 | 222.31 ± 1.8% | not timed | not timed | 185.97 ± 0.0% | 18.45 ± 1.8% | not timed | not timed | 222.53 ± 1.9% | | 1.00 | 1.20 | 12.05 |
| wild/ruff/shebang | 282 | 1018.47 ± 0.6% | not timed | not timed | 330.62 ± 0.1% | 111.81 ± 11.2% | not timed | not timed | 1017.81 ± 0.4% | | 1.00 | 3.08 | 9.11 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13492.68 ± 0.2% | not timed | not timed | 13772.56 ± 0.7% | 6891.78 ± 0.6% | not timed | not timed | 13479.24 ± 0.4% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12854.29 ± 0.1% | not timed | not timed | 13378.00 ± 0.6% | 6365.87 ± 0.4% | not timed | not timed | 12840.95 ± 0.3% | | 1.00 | 0.96 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12587.86 ± 0.7% | not timed | not timed | 13470.48 ± 0.4% | 6585.45 ± 0.7% | not timed | not timed | 12617.30 ± 0.6% | | 1.00 | 0.93 | 1.91 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9735.00 ± 0.5% | not timed | not timed | 13520.13 ± 0.2% | 6699.94 ± 0.4% | not timed | not timed | 9743.17 ± 0.3% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 462.90 ± 0.4% | not timed | not timed | 65.28 ± 1.0% | 2.20 ± 0.9% | not timed | not timed | 459.78 ± 1.4% | | 1.01 | 7.09 | 210.35 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 38.5% | not timed | not timed | 0.01 ± 0.5% | 0.01 ± 14.6% | not timed | not timed | 0.03 ± 68.6% | | 0.98 | 2.97 | 3.71 |
| dictionary/compile/english-15 | 1 | 0.34 ± 1.3% | not timed | not timed | 0.07 ± 1.8% | 0.10 ± 5.5% | not timed | not timed | 0.34 ± 26.4% | | 1.00 | 4.97 | 3.36 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 15.7% | not timed | not timed | 0.02 ± 1.9% | 35.24 ± 5.8% | not timed | not timed | 0.22 ± 1.1% | | 1.02 | 12.05 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.05 ± 5.5% | not timed | not timed | 11.52 ± 0.3% | 58.01 ± 19.9% | not timed | not timed | 46.12 ± 14.8% | | 1.00 | 4.00 | 0.79 |
| reported/i787-keywords/compile | 1 | 36.11 ± 3.2% | not timed | not timed | 2.10 ± 0.6% | 17.13 ± 27.7% | not timed | not timed | 36.09 ± 2.3% | | 1.00 | 17.21 | 2.11 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 341.09 ± 6.7% | not timed | not timed | 121.81 ± 0.2% | 572.92 ± 34.0% | not timed | not timed | 344.65 ± 8.4% | | 0.99 | 2.80 | 0.60 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.94 ± 2.8% | not timed | not timed | 4.08 ± 0.4% | 43.00 ± 13.1% | not timed | not timed | 46.02 ± 2.2% | | 1.00 | 11.25 | 1.07 |
| unicode/compile/one-letter | 53 | 6.55 ± 14.2% | not timed | not timed | 4.52 ± 0.2% | 66.04 ± 7.5% | not timed | not timed | 6.61 ± 13.5% | | 0.99 | 1.45 | 0.0992 |
| unicode/compile/fifty-letters | 1 | 1.01 ± 10.1% | not timed | not timed | 0.10 ± 0.5% | 66.61 ± 14.5% | not timed | not timed | 1.03 ± 18.5% | | 0.98 | 10.22 | 0.0151 |
| unicode/compile/fifty-letters-ascii | 1 | 216.09 ± 8.7% | not timed | not timed | 52.21 ± 0.2% | 199.68 ± 15.4% | not timed | not timed | 217.59 ± 11.9% | | 0.99 | 4.14 | 1.08 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 336.36 ± 10.5% | not timed | not timed | 47.11 ± 0.4% | 668.82 ± 30.2% | not timed | not timed | 340.24 ± 1.3% | | 0.99 | 7.14 | 0.50 |
| unicode/compile/match-every-line-ascii | 4 | 579.12 ± 11.7% | not timed | not timed | 143.83 ± 0.3% | 678.66 ± 23.9% | not timed | not timed | 577.89 ± 4.5% | | 1.00 | 4.03 | 0.85 |
| unicode/compile/negated-class-matches-codepoint | 1 | 282.76 ± 4.0% | not timed | not timed | 50.62 ± 0.5% | 1253.45 ± 5.2% | not timed | not timed | 291.52 ± 4.4% | | 0.97 | 5.59 | 0.23 |
| wild/bibleref/compile | 3 | 5.83 ± 2.0% | not timed | not timed | 1.92 ± 1.2% | 31.79 ± 2.6% | not timed | not timed | 5.86 ± 2.4% | | 1.00 | 3.04 | 0.18 |
| wild/url/compile | 1 | 0.55 ± 18.1% | not timed | not timed | 0.14 ± 0.8% | 0.42 ± 34.6% | not timed | not timed | 0.56 ± 13.0% | | 0.99 | 3.86 | 1.30 |

