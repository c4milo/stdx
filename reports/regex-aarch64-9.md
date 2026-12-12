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
| literal: a word | 217 | 19094.44 ± 2.5% | 10582.44 ± 0.6% | 28.81 ± 0.8% | 17842.87 ± 1.9% | 9114.65 ± 7.3% | 17.35 ± 0.4% | 86.13 ± 0.3% | 18897.69 ± 3.6% | 1.80 | 1.01 | 1.07 | 2.09 |
| literal: a word that is not there | 0 | 21256.54 ± 3.6% | 9708.91 ± 0.4% | 28.80 ± 0.4% | 19469.83 ± 1.7% | 28184.10 ± 2.7% | 17.10 ± 0.1% | 82.17 ± 0.2% | 20999.06 ± 3.3% | 2.19 | 1.01 | 1.09 | 0.75 |
| literal: one of four words | 661 | 6434.61 ± 0.5% | 1777.00 ± 0.2% | 15.53 ± 0.5% | 3946.45 ± 0.8% | 21.86 ± 0.0% | 5.45 ± 0.0% | 6.75 ± 1.1% | 6443.54 ± 0.5% | 3.62 | 1.00 | 1.63 | 294.39 |
| literal: a word in any case | 217 | 14139.76 ± 2.8% | 1907.34 ± 0.2% | 21.66 ± 0.3% | 3965.45 ± 0.1% | 38.00 ± 1.0% | refused | differs | 14172.44 ± 0.5% | 7.41 | 1.00 | 3.57 | 372.11 |
| literal: an href attribute | 33 | 15452.36 ± 0.6% | 610.79 ± 0.4% | 26.74 ± 0.5% | 16732.64 ± 2.9% | 2254.39 ± 0.4% | 13.13 ± 0.2% | 75.37 ± 0.4% | 15459.57 ± 1.8% | 25.30 | 1.00 | 0.92 | 6.85 |
| literal: a word, second text | 123 | 19901.42 ± 2.1% | 4532.61 ± 0.4% | 28.23 ± 0.4% | 18449.28 ± 2.2% | 7701.66 ± 10.4% | 20.10 ± 0.4% | 69.68 ± 0.4% | 19806.08 ± 1.7% | 4.39 | 1.00 | 1.08 | 2.58 |
| class: two capitalized words | 1331 | 1150.93 ± 0.4% | 602.65 ± 0.6% | 26.87 ± 0.4% | 585.27 ± 0.1% | 40.58 ± 2.3% | 14.74 ± 0.3% | 68.48 ± 0.4% | 1152.63 ± 0.7% | 1.91 | 1.00 | 1.97 | 28.36 |
| class: a word that ends in ing | 3399 | 573.24 ± 0.4% | 575.29 ± 0.5% | 18.48 ± 0.3% | 547.94 ± 0.1% | 29.63 ± 2.7% | 8.22 ± 0.1% | 18.24 ± 0.5% | 576.64 ± 0.4% | 1.00 | 0.99 | 1.05 | 19.34 |
| class: a word in capitals | 2332 | 1532.00 ± 0.3% | 606.18 ± 0.3% | 28.22 ± 0.4% | 572.63 ± 0.1% | 43.50 ± 13.2% | 17.17 ± 0.2% | 83.45 ± 0.3% | 1535.21 ± 0.2% | 2.53 | 1.00 | 2.68 | 35.22 |
| class: a number | 8288 | 2587.83 ± 0.5% | 849.80 ± 0.1% | 27.96 ± 0.2% | 1726.59 ± 0.3% | 43.13 ± 5.8% | 0.55 ± 0.1% | 56.96 ± 0.2% | 2597.00 ± 0.6% | 3.05 | 1.00 | 1.50 | 60.01 |
| class: two capitalized words, second text | 5359 | 522.14 ± 0.3% | 528.72 ± 0.1% | 24.34 ± 0.1% | 485.54 ± 0.1% | 35.39 ± 8.1% | 17.07 ± 0.2% | 63.81 ± 0.3% | 520.60 ± 0.4% | 0.99 | 1.00 | 1.08 | 14.76 |
| other: a word between two words | 6104 | 779.76 ± 0.3% | 599.16 ± 0.2% | 24.36 ± 0.3% | 722.01 ± 0.3% | 108.89 ± 13.4% | 11.19 ± 0.1% | 69.68 ± 0.1% | 784.90 ± 0.1% | 1.30 | 0.99 | 1.08 | 7.16 |
| other: a number before a unit, second text | 1481 | 6167.79 ± 1.0% | 1132.63 ± 0.3% | 27.15 ± 0.3% | 5693.46 ± 0.5% | 40.72 ± 0.2% | 18.14 ± 0.1% | 66.92 ± 0.2% | 6160.94 ± 0.4% | 5.45 | 1.00 | 1.08 | 151.46 |
| other: a heading's start tag | 110 | 13891.87 ± 1.6% | 745.05 ± 0.3% | 27.92 ± 0.3% | 1708.39 ± 0.1% | 1581.96 ± 4.0% | 16.14 ± 0.5% | 88.44 ± 0.3% | 13957.53 ± 1.1% | 18.65 | 1.00 | 8.13 | 8.78 |
| other: a whole word | 217 | 15819.54 ± 1.4% | 600.09 ± 0.8% | 28.87 ± 0.3% | 14328.76 ± 1.7% | 49.48 ± 0.3% | 13.23 ± 0.4% | 56.02 ± 0.8% | 15896.46 ± 1.1% | 26.36 | 1.00 | 1.10 | 319.69 |
| other: a line's first word, second text | 3716 | 2584.17 ± 0.6% | 592.30 ± 0.2% | 30.34 ± 0.2% | 1721.67 ± 0.4% | 62.82 ± 6.4% | refused | refused | 2584.65 ± 1.2% | 4.36 | 1.00 | 1.50 | 41.14 |
| other: fourteen octets before an x | 87 | 21437.97 ± 2.6% | 236.11 ± 0.8% | 7.56 ± 0.2% | 4004.13 ± 1.5% | 10.65 ± 0.3% | differs | 17.62 ± 0.1% | 21284.81 ± 7.4% | 90.80 | 1.01 | 5.35 | 2013.86 |
| other: a Greek word | 21815 | 530.96 ± 0.5% | 423.50 ± 0.1% | 38.64 ± 0.1% | 289.73 ± 0.7% | 47.55 ± 12.7% | differs | refused | 531.62 ± 0.3% | 1.25 | 1.00 | 1.83 | 11.17 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.69 ± 0.2% | 29.65 ± 0.2% | 1.00 ± 0.1% | 19.83 ± 0.1% | 2.77 ± 0.9% | differs | 4.01 ± 0.2% | 29.65 ± 0.1% | 1.00 | 1.00 | 1.50 | 10.72 |
| a UUID | 32895 | 24.50 ± 0.2% | 24.34 ± 0.2% | 0.83 ± 0.2% | 15.14 ± 0.2% | 3.10 ± 1.3% | 0.73 ± 0.0% | 3.62 ± 0.4% | 24.35 ± 0.2% | 1.01 | 1.01 | 1.62 | 7.90 |
| an IPv4 address | 33176 | 39.11 ± 0.3% | 39.07 ± 0.3% | 2.27 ± 0.2% | 29.37 ± 0.4% | 6.66 ± 0.4% | differs | 4.14 ± 0.2% | 39.09 ± 0.2% | 1.00 | 1.00 | 1.33 | 5.87 |
| a date and time | 32954 | 34.48 ± 0.1% | 34.28 ± 0.1% | 1.59 ± 0.2% | 21.54 ± 0.4% | 7.04 ± 0.1% | 1.25 ± 0.3% | 7.13 ± 0.2% | 34.26 ± 0.1% | 1.01 | 1.01 | 1.60 | 4.90 |
| a field path | 32606 | 32.99 ± 0.3% | 33.05 ± 0.2% | 1.14 ± 0.2% | 23.21 ± 0.6% | 3.50 ± 0.6% | differs | 2.89 ± 0.4% | 33.05 ± 0.2% | 1.00 | 1.00 | 1.42 | 9.43 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.07 ± 0.2% | 11.04 ± 0.3% | 11.06 ± 0.4% | 11.78 ± 0.1% | 4.97 ± 2.2% | 0.93 ± 0.3% | none | 11.04 ± 0.2% | 1.00 | 1.00 | 0.94 | 2.23 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 229.17 ± 0.2% | 229.26 ± 0.3% | 271.05 ± 0.1% | 87.15 ± 0.1% | 219.40 ± 0.9% | 485.97 ± 0.7% | 3782.15 ± 0.6% | 229.36 ± 0.5% | 1.00 | 1.00 | 2.63 | 1.04 |
| a UUID | 62 | 158.34 ± 0.3% | 158.25 ± 0.3% | 177.46 ± 0.3% | 46.19 ± 0.7% | 98.56 ± 0.7% | 183.70 ± 0.6% | 4508.00 ± 0.3% | 158.52 ± 0.4% | 1.00 | 1.00 | 3.43 | 1.61 |
| an IPv4 address | 29 | 416.24 ± 0.2% | 416.67 ± 0.6% | 577.54 ± 0.3% | 77.00 ± 0.9% | 129.98 ± 2.5% | 295.29 ± 1.0% | 7687.18 ± 0.3% | 416.30 ± 0.3% | 1.00 | 1.00 | 5.41 | 3.20 |
| a date and time | 56 | 284.56 ± 0.9% | 284.20 ± 0.2% | 350.04 ± 0.0% | 72.66 ± 1.1% | 136.16 ± 1.8% | 319.99 ± 1.0% | 4966.88 ± 0.4% | 284.88 ± 0.4% | 1.00 | 1.00 | 3.92 | 2.09 |
| a field path | 39 | 233.94 ± 0.3% | 234.25 ± 0.4% | 277.99 ± 0.5% | 79.49 ± 0.3% | 204.41 ± 1.0% | 481.07 ± 0.8% | 4853.46 ± 0.3% | 234.27 ± 0.3% | 1.00 | 1.00 | 2.94 | 1.14 |
| literal: a word | 7 | 568.63 ± 0.4% | 610.95 ± 0.5% | 1035.06 ± 0.1% | 509.25 ± 1.5% | 627.77 ± 1.7% | 923.98 ± 0.8% | 30995.39 ± 0.1% | 569.01 ± 0.4% | 0.93 | 1.00 | 1.12 | 0.91 |
| literal: a word that is not there | 8 | 539.68 ± 0.4% | 581.52 ± 0.7% | 965.41 ± 0.4% | 468.31 ± 0.1% | 605.29 ± 1.6% | 872.29 ± 0.5% | 29257.04 ± 0.2% | 539.99 ± 0.3% | 0.93 | 1.00 | 1.15 | 0.89 |
| literal: one of four words | 26 | 232.14 ± 0.7% | 351.31 ± 0.2% | 459.67 ± 1.1% | 49.64 ± 0.4% | 241.87 ± 1.6% | 354.16 ± 0.2% | 15714.18 ± 0.1% | 232.31 ± 0.7% | 0.66 | 1.00 | 4.68 | 0.96 |
| literal: a word in any case | 11 | 430.11 ± 0.3% | 458.99 ± 0.4% | 661.96 ± 0.2% | 15.71 ± 0.9% | 645.89 ± 3.8% | refused | 23669.63 ± 0.3% | 430.42 ± 0.4% | 0.94 | 1.00 | 27.37 | 0.67 |
| literal: an href attribute | 12 | 301.29 ± 0.5% | 310.87 ± 0.5% | 392.92 ± 0.4% | 10.98 ± 24.3% | 497.94 ± 0.8% | 753.98 ± 0.5% | 22005.97 ± 0.2% | 301.74 ± 0.3% | 0.97 | 1.00 | 27.44 | 0.61 |
| literal: a word, second text | 10 | 494.30 ± 0.4% | 539.12 ± 0.3% | 853.35 ± 0.1% | 423.19 ± 1.0% | 536.44 ± 1.6% | 781.92 ± 0.9% | 27415.36 ± 0.1% | 494.09 ± 0.4% | 0.92 | 1.00 | 1.17 | 0.92 |
| class: two capitalized words | 23 | 435.92 ± 0.6% | 461.39 ± 0.3% | 671.34 ± 0.5% | 99.80 ± 0.8% | 498.78 ± 1.6% | 736.49 ± 0.6% | 6378.02 ± 0.1% | 435.85 ± 0.3% | 0.94 | 1.00 | 4.37 | 0.87 |
| class: a word that ends in ing | 9 | 539.30 ± 0.2% | 598.00 ± 0.2% | 1022.11 ± 0.1% | 133.78 ± 0.8% | 755.18 ± 4.0% | 1077.72 ± 1.8% | 15939.33 ± 0.1% | 539.30 ± 0.2% | 0.90 | 1.00 | 4.03 | 0.71 |
| class: a word in capitals | 16 | 506.21 ± 0.2% | 543.16 ± 0.3% | 873.88 ± 0.2% | 136.30 ± 1.9% | 753.08 ± 1.6% | 1017.24 ± 2.7% | 8387.03 ± 0.1% | 506.04 ± 0.4% | 0.93 | 1.00 | 3.71 | 0.67 |
| class: a number | 6 | 640.36 ± 0.3% | 699.41 ± 0.2% | 1334.59 ± 0.1% | 42.14 ± 1.1% | 1387.42 ± 1.5% | 1907.58 ± 2.8% | 22873.11 ± 0.2% | 639.12 ± 0.3% | 0.92 | 1.00 | 15.20 | 0.46 |
| class: two capitalized words, second text | 23 | 435.67 ± 0.3% | 462.47 ± 0.6% | 671.03 ± 1.0% | 100.72 ± 0.7% | 498.29 ± 3.0% | 763.07 ± 0.6% | 6376.43 ± 0.1% | 435.86 ± 0.5% | 0.94 | 1.00 | 4.33 | 0.87 |
| other: a word between two words | 13 | 492.92 ± 0.2% | 510.16 ± 0.7% | 776.22 ± 0.2% | 136.17 ± 0.6% | 502.64 ± 1.2% | 816.09 ± 0.7% | 14783.58 ± 0.1% | 492.46 ± 0.3% | 0.97 | 1.00 | 3.62 | 0.98 |
| other: a number before a unit, second text | 15 | 400.24 ± 0.2% | 437.72 ± 0.3% | 631.19 ± 0.5% | 39.79 ± 0.2% | 631.71 ± 0.4% | 893.31 ± 0.0% | 15422.47 ± 0.1% | 400.27 ± 0.3% | 0.91 | 1.00 | 10.06 | 0.63 |
| other: a heading's start tag | 13 | 320.92 ± 0.4% | 326.44 ± 0.3% | 418.30 ± 0.6% | 9.84 ± 26.1% | 627.00 ± 1.4% | 866.46 ± 0.4% | 18446.50 ± 0.0% | 321.10 ± 0.6% | 0.98 | 1.00 | 32.60 | 0.51 |
| other: a whole word | 11 | 516.51 ± 0.5% | 547.89 ± 0.4% | 864.40 ± 0.1% | 121.75 ± 0.4% | 560.96 ± 3.0% | 828.21 ± 0.5% | 26851.51 ± 0.3% | 516.10 ± 0.2% | 0.94 | 1.00 | 4.24 | 0.92 |
| other: a line's first word, second text | 17 | 505.40 ± 0.9% | 538.23 ± 0.5% | 852.14 ± 0.9% | 130.09 ± 0.4% | 702.77 ± 0.5% | refused | refused | 506.93 ± 0.5% | 0.94 | 1.00 | 3.89 | 0.72 |
| other: fourteen octets before an x | 16 | 102.42 ± 0.5% | 145.78 ± 0.9% | 164.56 ± 1.2% | 7.57 ± 10.3% | 451.02 ± 2.1% | 418.32 ± 0.2% | 12848.21 ± 0.2% | 102.42 ± 1.2% | 0.70 | 1.00 | 13.54 | 0.23 |
| other: a Greek word | 8 | 458.75 ± 0.2% | 598.31 ± 0.4% | 1049.93 ± 0.2% | 14.05 ± 33.9% | 1373.93 ± 0.6% | 1798.38 ± 0.6% | refused | 458.85 ± 0.2% | 0.77 | 1.00 | 32.65 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17262.67 ± 2.1% | not timed | not timed | 15881.19 ± 2.3% | 2129.60 ± 16.7% | not timed | not timed | 17176.74 ± 2.3% | | 1.01 | 1.09 | 8.11 |
| 01-literal/sherlock-casei-en | 522 | 11923.80 ± 2.3% | not timed | not timed | 3594.64 ± 0.2% | 32.50 ± 0.8% | not timed | not timed | 11924.26 ± 0.7% | | 1.00 | 3.32 | 366.85 |
| 01-literal/sherlock-ru | 724 | 17986.68 ± 0.8% | not timed | not timed | 17153.88 ± 1.0% | 1531.39 ± 11.0% | not timed | not timed | 17977.85 ± 0.5% | | 1.00 | 1.05 | 11.75 |
| 01-literal/sherlock-casei-ru | 746 | 6167.25 ± 0.6% | not timed | not timed | 3328.60 ± 0.1% | 31.78 ± 0.4% | not timed | not timed | 6171.38 ± 0.2% | | 1.00 | 1.85 | 194.06 |
| 01-literal/sherlock-zh | 30 | 18039.42 ± 0.6% | not timed | not timed | 18480.23 ± 0.8% | 2725.67 ± 15.8% | not timed | not timed | 17948.45 ± 1.4% | | 1.01 | 0.98 | 6.62 |
| 02-literal-alternate/sherlock-en | 714 | 6126.16 ± 0.4% | not timed | not timed | 3939.67 ± 0.1% | 16.63 ± 0.0% | not timed | not timed | 6140.18 ± 0.3% | | 1.00 | 1.55 | 368.43 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1976.42 ± 1.0% | not timed | not timed | 698.14 ± 0.4% | 11.11 ± 9.7% | not timed | not timed | 1985.41 ± 1.3% | | 1.00 | 2.83 | 177.85 |
| 02-literal-alternate/sherlock-ru | 899 | 5562.62 ± 0.6% | not timed | not timed | 3254.77 ± 0.1% | 22.61 ± 0.2% | not timed | not timed | 5559.09 ± 0.1% | | 1.00 | 1.71 | 245.98 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2061.59 ± 0.3% | not timed | not timed | 1229.21 ± 0.6% | 9.14 ± 0.1% | not timed | not timed | 2057.03 ± 0.4% | | 1.00 | 1.68 | 225.52 |
| 02-literal-alternate/sherlock-zh | 207 | 7286.82 ± 0.3% | not timed | not timed | 4162.41 ± 0.1% | 31.43 ± 0.1% | not timed | not timed | 7289.33 ± 0.4% | | 1.00 | 1.75 | 231.82 |
| 03-date/ascii | 111817 | 132.61 ± 0.9% | not timed | not timed | 96.14 ± 0.2% | 0.20 ± 3.8% | not timed | not timed | 132.88 ± 0.8% | | 1.00 | 1.38 | 654.51 |
| 04-ruff-noqa/real | 84 | 441.62 ± 0.2% | not timed | not timed | 468.83 ± 0.1% | 19.57 ± 0.1% | not timed | not timed | 441.82 ± 0.1% | | 1.00 | 0.94 | 22.57 |
| 04-ruff-noqa/tweaked | 44 | 833.31 ± 0.1% | not timed | not timed | 459.43 ± 0.1% | 364.05 ± 6.3% | not timed | not timed | 830.85 ± 0.5% | | 1.00 | 1.81 | 2.29 |
| 05-lexer-veryl/single | 124800 | 5.19 ± 2.1% | not timed | not timed | 5.25 ± 0.2% | 0.20 ± 2.7% | not timed | not timed | 5.31 ± 0.6% | | 0.98 | 0.99 | 25.46 |
| 06-cloud-flare-redos/original | 107 | 444.79 ± 0.2% | not timed | not timed | 215.28 ± 0.1% | 24.78 ± 0.6% | not timed | not timed | 444.50 ± 0.1% | | 1.00 | 2.07 | 17.95 |
| 06-cloud-flare-redos/simplified-short | 102 | 448.27 ± 0.1% | not timed | not timed | 228.03 ± 0.2% | 26.67 ± 0.4% | not timed | not timed | 446.83 ± 0.1% | | 1.00 | 1.97 | 16.81 |
| 06-cloud-flare-redos/simplified-long | 10000 | 628.13 ± 0.3% | not timed | not timed | 255.38 ± 0.2% | 28.80 ± 0.1% | not timed | not timed | 627.61 ± 0.2% | | 1.00 | 2.46 | 21.81 |
| 07-unicode-character-data/parse-line | 558784 | 232.69 ± 0.3% | not timed | not timed | 177.73 ± 0.4% | 43.04 ± 9.1% | not timed | not timed | 233.61 ± 1.6% | | 1.00 | 1.31 | 5.41 |
| 08-words/all-english | 56691 | 125.55 ± 0.3% | not timed | not timed | 82.98 ± 0.1% | 11.90 ± 15.0% | not timed | not timed | 125.54 ± 0.4% | | 1.00 | 1.51 | 10.55 |
| 08-words/long-english | 839 | 615.46 ± 0.3% | not timed | not timed | 596.30 ± 0.1% | 32.43 ± 0.7% | not timed | not timed | 616.76 ± 0.6% | | 1.00 | 1.03 | 18.98 |
| 09-aws-keys/full | 0 | 995.70 ± 0.1% | not timed | not timed | 491.13 ± 0.2% | 64.59 ± 3.4% | not timed | not timed | 995.71 ± 0.1% | | 1.00 | 2.03 | 15.42 |
| 09-aws-keys/quick | 0 | 960.28 ± 0.2% | not timed | not timed | 992.49 ± 0.2% | 418.55 ± 0.3% | not timed | not timed | 960.83 ± 0.1% | | 1.00 | 0.97 | 2.29 |
| 10-bounded-repeat/letters-en | 1833 | 582.89 ± 2.2% | not timed | not timed | 516.88 ± 0.6% | 19.52 ± 0.5% | not timed | not timed | 581.41 ± 2.1% | | 1.00 | 1.13 | 29.87 |
| 10-bounded-repeat/letters-ru | 3475 | 505.30 ± 1.5% | not timed | not timed | 478.96 ± 0.1% | 21.72 ± 8.9% | not timed | not timed | 508.04 ± 1.2% | | 0.99 | 1.05 | 23.26 |
| 10-bounded-repeat/context | 53 | 107.29 ± 2.1% | not timed | not timed | 66.20 ± 0.4% | 19.84 ± 0.2% | not timed | not timed | 106.74 ± 1.8% | | 1.01 | 1.62 | 5.41 |
| 10-bounded-repeat/capitals | 11 | 634.47 ± 8.2% | not timed | not timed | 616.75 ± 0.0% | 36.49 ± 0.1% | not timed | not timed | 636.18 ± 8.0% | | 1.00 | 1.03 | 17.39 |
| 11-unstructured-to-json/extract | 600 | 90.23 ± 0.2% | not timed | not timed | 76.20 ± 0.3% | 49.10 ± 0.1% | not timed | not timed | 90.29 ± 0.1% | | 1.00 | 1.18 | 1.84 |
| 12-dictionary/single | 1 | 560.88 ± 1.3% | not timed | not timed | 558.73 ± 0.1% | 0.40 ± 0.3% | not timed | not timed | 561.56 ± 1.7% | | 1.00 | 1.00 | 1400.48 |
| 14-quadratic/1x | 100 | 22.27 ± 2.1% | not timed | not timed | 10.02 ± 0.2% | 0.98 ± 3.0% | not timed | not timed | 22.23 ± 1.5% | | 1.00 | 2.22 | 22.73 |
| 14-quadratic/2x | 200 | 19.86 ± 1.8% | not timed | not timed | 5.55 ± 0.1% | 0.53 ± 0.7% | not timed | not timed | 19.93 ± 0.3% | | 1.00 | 3.58 | 37.20 |
| 14-quadratic/10x | 1000 | 12.41 ± 0.3% | not timed | not timed | 1.21 ± 0.0% | 0.12 ± 1.8% | not timed | not timed | 12.41 ± 0.1% | | 1.00 | 10.22 | 107.41 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.03 ± 0.4% | not timed | not timed | 0.34 ± 0.4% | 0.54 ± 6.9% | not timed | not timed | 1.03 ± 1.0% | | 1.00 | 3.04 | 1.90 |
| 04-ruff-noqa/compile-real | 1 | 70.92 ± 0.2% | not timed | not timed | 13.88 ± 0.3% | 136.71 ± 2.3% | not timed | not timed | 70.94 ± 1.2% | | 1.00 | 5.11 | 0.52 |
| 05-lexer-veryl/compile-single | 1 | 13.16 ± 1.6% | not timed | not timed | 2.52 ± 0.7% | 6.27 ± 2.1% | not timed | not timed | 13.17 ± 0.6% | | 1.00 | 5.23 | 2.10 |
| 07-unicode-character-data/compile | 1 | 96.26 ± 0.5% | not timed | not timed | 26.10 ± 0.4% | 35.29 ± 4.2% | not timed | not timed | 96.19 ± 0.7% | | 1.00 | 3.69 | 2.73 |
| 09-aws-keys/compile-full | 1 | 46.96 ± 0.4% | not timed | not timed | 8.31 ± 0.6% | 22.91 ± 0.6% | not timed | not timed | 47.16 ± 0.8% | | 1.00 | 5.65 | 2.05 |
| 09-aws-keys/compile-quick | 1 | 167.14 ± 0.8% | not timed | not timed | 47.65 ± 0.2% | 132.24 ± 2.2% | not timed | not timed | 167.59 ± 0.2% | | 1.00 | 3.51 | 1.26 |
| 10-bounded-repeat/compile-context | 1 | 49.84 ± 1.8% | not timed | not timed | 11.16 ± 0.2% | 15.56 ± 2.5% | not timed | not timed | 49.85 ± 1.7% | | 1.00 | 4.46 | 3.20 |
| 10-bounded-repeat/compile-capitals | 1 | 73.57 ± 0.8% | not timed | not timed | 8.10 ± 0.3% | 23.45 ± 2.9% | not timed | not timed | 73.45 ± 0.9% | | 1.00 | 9.08 | 3.14 |
| 11-unstructured-to-json/compile | 1 | 146.38 ± 2.4% | not timed | not timed | 41.04 ± 0.6% | 67.53 ± 2.4% | not timed | not timed | 146.59 ± 2.4% | | 1.00 | 3.57 | 2.17 |
| 12-dictionary/compile-single | 1 | 0.34 ± 2.8% | not timed | not timed | 0.07 ± 45.2% | 0.09 ± 19.9% | not timed | not timed | 0.34 ± 0.5% | | 1.00 | 5.08 | 3.61 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.32 ± 4.0% | not timed | not timed | 6.55 ± 0.1% | 0.56 ± 17.8% | not timed | not timed | 7.54 ± 2.3% | | 0.97 | 1.12 | 12.99 |
| dictionary/search/english-10 | 690 | 428.64 ± 7.0% | not timed | not timed | 167.25 ± 0.5% | 0.00 ± 0.3% | not timed | not timed | 391.74 ± 5.9% | | 1.09 | 2.56 | 165209.73 |
| dictionary/search/english-15 | 15 | 560.45 ± 1.8% | not timed | not timed | 559.07 ± 0.1% | 0.37 ± 0.2% | not timed | not timed | 561.27 ± 1.5% | | 1.00 | 1.00 | 1525.84 |
| folly/awyer-inn-busted | 1 | 21174.32 ± 0.1% | not timed | not timed | 143.34 ± 0.1% | 43.75 ± 0.5% | not timed | not timed | 21156.55 ± 0.1% | | 1.00 | 147.72 | 484.04 |
| folly/literal-never-match-rare | 0 | 21075.74 ± 0.2% | not timed | not timed | 19856.24 ± 0.2% | 40830.24 ± 0.7% | not timed | not timed | 21062.29 ± 0.3% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12828.00 ± 3.4% | not timed | not timed | 19826.58 ± 0.3% | 2189.45 ± 1.2% | not timed | not timed | 12800.56 ± 3.0% | | 1.00 | 0.65 | 5.86 |
| folly/literal-never-match-tricksy | 1 | 8921.27 ± 0.6% | not timed | not timed | 4412.06 ± 0.2% | 3055.89 ± 0.2% | not timed | not timed | 8940.46 ± 0.9% | | 1.00 | 2.02 | 2.92 |
| grep/every-line | 239963 | 1306.95 ± 0.6% | not timed | not timed | 954.50 ± 1.7% | 374.00 ± 18.7% | not timed | not timed | 1314.96 ± 0.5% | | 0.99 | 1.37 | 3.49 |
| grep/long-words-ascii | 5073 | 527.91 ± 0.4% | not timed | not timed | 470.27 ± 0.1% | 46.15 ± 6.1% | not timed | not timed | 528.21 ± 0.0% | | 1.00 | 1.12 | 11.44 |
| imported/leipzig/twain | 811 | 18906.92 ± 0.8% | not timed | not timed | 19513.23 ± 1.0% | 11871.74 ± 11.7% | not timed | not timed | 18940.24 ± 0.3% | | 1.00 | 0.97 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9586.38 ± 28.9% | not timed | not timed | 4240.09 ± 22.5% | 37.58 ± 3.1% | not timed | not timed | 9620.28 ± 23.1% | | 1.00 | 2.26 | 255.12 |
| imported/leipzig/shing | 1540 | 14407.75 ± 3.4% | not timed | not timed | 13408.29 ± 0.8% | 34.06 ± 0.1% | not timed | not timed | 14685.37 ± 3.4% | | 0.98 | 1.07 | 423.00 |
| imported/leipzig/huck-saw | 262 | 8255.22 ± 1.6% | not timed | not timed | 5582.81 ± 0.4% | 31.83 ± 0.2% | not timed | not timed | 8311.79 ± 1.4% | | 0.99 | 1.48 | 259.38 |
| imported/leipzig/word-ending-nn | 262 | 602.93 ± 0.3% | not timed | not timed | 616.37 ± 0.1% | 24.81 ± 0.4% | not timed | not timed | 604.37 ± 0.3% | | 1.00 | 0.98 | 24.31 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10208.61 ± 0.7% | not timed | not timed | 4500.20 ± 0.8% | 11.51 ± 0.1% | not timed | not timed | 10249.99 ± 1.2% | | 1.00 | 2.27 | 887.09 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7787.58 ± 8.2% | not timed | not timed | 5474.30 ± 24.0% | 16.84 ± 2.4% | not timed | not timed | 7860.22 ± 2.8% | | 0.99 | 1.42 | 462.47 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4182.42 ± 0.8% | not timed | not timed | 415.90 ± 1.9% | 10.91 ± 0.0% | not timed | not timed | 4175.48 ± 1.0% | | 1.00 | 10.06 | 383.26 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7307.46 ± 3.0% | not timed | not timed | 615.45 ± 0.1% | 10.79 ± 0.1% | not timed | not timed | 7346.98 ± 3.3% | | 0.99 | 11.87 | 677.06 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7112.93 ± 3.0% | not timed | not timed | 615.98 ± 0.0% | 9.75 ± 0.1% | not timed | not timed | 7138.62 ± 2.7% | | 1.00 | 11.55 | 729.45 |
| imported/leipzig/tom-river | 2 | 6416.10 ± 1.7% | not timed | not timed | 5117.73 ± 0.3% | 31.00 ± 0.1% | not timed | not timed | 6451.10 ± 0.8% | | 0.99 | 1.25 | 206.98 |
| imported/leipzig/ing | 78424 | 601.84 ± 0.7% | not timed | not timed | 571.20 ± 0.1% | 28.28 ± 4.4% | not timed | not timed | 602.10 ± 0.5% | | 1.00 | 1.05 | 21.28 |
| imported/leipzig/ing-whitespace | 55248 | 1921.12 ± 0.9% | not timed | not timed | 2068.45 ± 0.7% | 20.02 ± 2.5% | not timed | not timed | 1916.96 ± 0.9% | | 1.00 | 0.93 | 95.94 |
| imported/leipzig/awyer-inn | 209 | 6289.53 ± 0.8% | not timed | not timed | 4266.49 ± 0.4% | 22.73 ± 0.1% | not timed | not timed | 6353.43 ± 1.5% | | 0.99 | 1.47 | 276.66 |
| imported/leipzig/quotes-bounded | 8886 | 2371.07 ± 0.8% | not timed | not timed | 2963.90 ± 0.9% | 38.25 ± 0.2% | not timed | not timed | 2373.56 ± 1.0% | | 1.00 | 0.80 | 62.00 |
| imported/leipzig/non-ascii-alternate | 2 | 12734.24 ± 2.5% | not timed | not timed | 5642.13 ± 6.4% | 50.73 ± 0.1% | not timed | not timed | 12747.23 ± 12.4% | | 1.00 | 2.26 | 251.03 |
| imported/leipzig/math-symbols | 69 | 1987.02 ± 0.7% | not timed | not timed | 614.80 ± 0.0% | 36.40 ± 0.2% | not timed | not timed | 1984.91 ± 0.8% | | 1.00 | 3.23 | 54.59 |
| imported/leipzig/bounded-strings-ending-z | 0 | 574.78 ± 0.3% | not timed | not timed | 618.16 ± 0.1% | 22.56 ± 0.1% | not timed | not timed | 574.28 ± 0.1% | | 1.00 | 0.93 | 25.47 |
| imported/lh3lh3-reb/uri | 17549 | 916.24 ± 0.1% | not timed | not timed | 1080.25 ± 0.3% | 28.21 ± 2.2% | not timed | not timed | 917.36 ± 0.1% | | 1.00 | 0.85 | 32.48 |
| imported/lh3lh3-reb/email | 15057 | 1327.83 ± 0.1% | not timed | not timed | 1170.04 ± 0.4% | 30.97 ± 2.7% | not timed | not timed | 1328.93 ± 0.2% | | 1.00 | 1.13 | 42.88 |
| imported/lh3lh3-reb/date | 668 | 1104.85 ± 0.3% | not timed | not timed | 1043.52 ± 0.1% | 51.35 ± 3.9% | not timed | not timed | 1106.51 ± 0.3% | | 1.00 | 1.06 | 21.52 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 660.87 ± 0.2% | not timed | not timed | 423.24 ± 0.2% | 15.84 ± 1.3% | not timed | not timed | 659.56 ± 0.0% | | 1.00 | 1.56 | 41.73 |
| imported/mariomka/email | 92 | 23624.26 ± 0.5% | not timed | not timed | 29649.94 ± 0.9% | 32.85 ± 0.2% | not timed | not timed | 23564.03 ± 1.0% | | 1.00 | 0.80 | 719.19 |
| imported/mariomka/uri | 5301 | 5540.46 ± 0.5% | not timed | not timed | 6105.48 ± 0.3% | 32.73 ± 0.1% | not timed | not timed | 5572.60 ± 0.8% | | 0.99 | 0.91 | 169.29 |
| imported/mariomka/ip | 5 | 2559.65 ± 2.5% | not timed | not timed | 2942.37 ± 0.4% | 21.06 ± 0.2% | not timed | not timed | 2558.44 ± 3.3% | | 1.00 | 0.87 | 121.54 |
| imported/rsc/no-exponential | 0 | 610.35 ± 0.2% | not timed | not timed | 321.88 ± 0.2% | 23.88 ± 0.4% | not timed | not timed | 609.75 ± 0.5% | | 1.00 | 1.90 | 25.56 |
| imported/rsc/literal | 1 | 2367.34 ± 13.6% | not timed | not timed | 1634.76 ± 0.8% | 190.95 ± 13.2% | not timed | not timed | 2371.67 ± 5.7% | | 1.00 | 1.45 | 12.40 |
| imported/rsc/not-literal | 2 | 880.21 ± 1.9% | not timed | not timed | 727.49 ± 0.3% | 46.31 ± 9.0% | not timed | not timed | 881.21 ± 0.1% | | 1.00 | 1.21 | 19.01 |
| imported/rsc/match-class | 1 | 1721.76 ± 0.2% | not timed | not timed | 1647.67 ± 0.2% | 58.79 ± 6.0% | not timed | not timed | 1724.17 ± 2.8% | | 1.00 | 1.04 | 29.29 |
| imported/rsc/match-class-in-range | 1 | 1723.52 ± 11.9% | not timed | not timed | 2391.10 ± 1.1% | 60.29 ± 0.8% | not timed | not timed | 1725.03 ± 0.1% | | 1.00 | 0.72 | 28.58 |
| imported/rsc/match-class-unicode | 1 | 553.34 ± 1.7% | not timed | not timed | 511.49 ± 0.0% | 72.80 ± 7.3% | not timed | not timed | 553.85 ± 0.3% | | 1.00 | 1.08 | 7.60 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1442.36 ± 0.2% | not timed | not timed | 947.66 ± 0.5% | 228.41 ± 1.2% | not timed | not timed | 1443.15 ± 0.2% | | 1.00 | 1.52 | 6.31 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21598.50 ± 0.1% | not timed | not timed | 14140.62 ± 0.0% | 3434.96 ± 0.7% | not timed | not timed | 21645.29 ± 0.1% | | 1.00 | 1.53 | 6.29 |
| imported/rsc/anchored-literal-short-match | 4 | 715.21 ± 2.3% | not timed | not timed | 489.92 ± 0.3% | 84.41 ± 14.1% | not timed | not timed | 717.44 ± 3.0% | | 1.00 | 1.46 | 8.47 |
| imported/rsc/anchored-literal-long-match | 4 | 10748.47 ± 1.8% | not timed | not timed | 7350.13 ± 0.4% | 1249.38 ± 6.3% | not timed | not timed | 10776.19 ± 2.1% | | 1.00 | 1.46 | 8.60 |
| imported/rsc/one-pass-short | 17 | 425.05 ± 6.7% | not timed | not timed | 214.57 ± 0.3% | 30.22 ± 13.8% | not timed | not timed | 429.09 ± 1.8% | | 0.99 | 1.98 | 14.07 |
| imported/rsc/one-pass-short-not | 17 | 280.33 ± 4.2% | not timed | not timed | 226.97 ± 0.2% | 29.80 ± 9.9% | not timed | not timed | 280.10 ± 1.7% | | 1.00 | 1.24 | 9.41 |
| imported/rsc/one-pass-long-prefix | 26 | 382.23 ± 2.7% | not timed | not timed | 281.88 ± 0.3% | 106.79 ± 20.9% | not timed | not timed | 388.78 ± 8.7% | | 0.98 | 1.36 | 3.58 |
| imported/rsc/one-pass-long-prefix-not | 26 | 385.70 ± 2.4% | not timed | not timed | 283.78 ± 0.6% | 64.61 ± 18.6% | not timed | not timed | 388.07 ± 2.6% | | 0.99 | 1.36 | 5.97 |
| imported/rsc/long-needle1 | 31 | 21904.83 ± 0.4% | not timed | not timed | 20106.83 ± 0.0% | 3.76 ± 0.1% | not timed | not timed | 21899.73 ± 0.3% | | 1.00 | 1.09 | 5829.40 |
| imported/rsc/long-needle2 | 31 | 22064.28 ± 0.1% | not timed | not timed | 216.51 ± 0.1% | 3.76 ± 0.2% | not timed | not timed | 22070.90 ± 0.1% | | 1.00 | 101.91 | 5872.68 |
| imported/rsc/easy0-32 | 26 | 1413.61 ± 0.2% | not timed | not timed | 1614.40 ± 0.5% | 148.35 ± 24.2% | not timed | not timed | 1407.57 ± 1.9% | | 1.00 | 0.88 | 9.53 |
| imported/rsc/easy0-1k | 26 | 12816.06 ± 2.0% | not timed | not timed | 12354.61 ± 0.4% | 2303.21 ± 15.7% | not timed | not timed | 12840.19 ± 0.2% | | 1.00 | 1.04 | 5.56 |
| imported/rsc/easy0-32k | 26 | 22675.42 ± 0.1% | not timed | not timed | 20408.82 ± 0.2% | 18811.09 ± 0.3% | not timed | not timed | 22692.47 ± 0.3% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21390.28 ± 2.4% | not timed | not timed | 19846.61 ± 1.6% | 36819.96 ± 3.5% | not timed | not timed | 21451.80 ± 2.6% | | 1.00 | 1.08 | 0.58 |
| imported/rsc/easy1-32 | 19 | 805.92 ± 0.2% | not timed | not timed | 637.86 ± 0.2% | 130.99 ± 19.3% | not timed | not timed | 807.27 ± 2.4% | | 1.00 | 1.26 | 6.15 |
| imported/rsc/easy1-1k | 19 | 16547.38 ± 0.2% | not timed | not timed | 13126.78 ± 0.3% | 2480.33 ± 20.6% | not timed | not timed | 16541.62 ± 2.1% | | 1.00 | 1.26 | 6.67 |
| imported/rsc/easy1-32k | 19 | 517662.18 ± 2.0% | not timed | not timed | 402982.27 ± 0.2% | 20597.06 ± 19.9% | not timed | not timed | 518741.80 ± 0.2% | | 1.00 | 1.28 | 25.13 |
| imported/rsc/easy1-1mb | 19 | 16616022.86 ± 0.1% | not timed | not timed | 13068763.86 ± 0.3% | 37783.67 ± 2.3% | not timed | not timed | 16618371.23 ± 0.1% | | 1.00 | 1.27 | 439.77 |
| imported/rsc/medium-32 | 27 | 778.67 ± 0.6% | not timed | not timed | 639.06 ± 0.4% | 70.01 ± 13.7% | not timed | not timed | 773.75 ± 2.0% | | 1.01 | 1.22 | 11.12 |
| imported/rsc/medium-1k | 27 | 13921.45 ± 0.7% | not timed | not timed | 11290.54 ± 0.2% | 72.14 ± 0.1% | not timed | not timed | 13839.07 ± 0.3% | | 1.01 | 1.23 | 192.97 |
| imported/rsc/medium-32k | 27 | 433591.46 ± 0.3% | not timed | not timed | 350392.01 ± 0.5% | 48.62 ± 0.1% | not timed | not timed | 430287.87 ± 0.5% | | 1.01 | 1.24 | 8917.91 |
| imported/rsc/medium-1mb | 27 | 13827255.49 ± 0.2% | not timed | not timed | 11302016.46 ± 0.2% | 48.65 ± 0.1% | not timed | not timed | 13908295.78 ± 0.2% | | 0.99 | 1.22 | 284198.77 |
| imported/rsc/hard-32 | 58 | 422.99 ± 0.2% | not timed | not timed | 365.98 ± 0.2% | 49.59 ± 10.0% | not timed | not timed | 422.45 ± 0.1% | | 1.00 | 1.16 | 8.53 |
| imported/rsc/hard-1k | 27 | 13592.03 ± 0.2% | not timed | not timed | 11706.58 ± 0.2% | 40.85 ± 0.0% | not timed | not timed | 13595.15 ± 0.1% | | 1.00 | 1.16 | 332.77 |
| imported/rsc/hard-32k | 27 | 424136.72 ± 0.4% | not timed | not timed | 357287.67 ± 0.1% | 29.40 ± 0.1% | not timed | not timed | 424082.16 ± 0.2% | | 1.00 | 1.19 | 14428.65 |
| imported/rsc/hard-1mb | 51 | 8456715.15 ± 0.1% | not timed | not timed | 7340562.89 ± 0.2% | 29.38 ± 0.3% | not timed | not timed | 8435960.20 ± 0.1% | | 1.00 | 1.15 | 287842.20 |
| imported/rsc/reallyhard0-32 | 58 | 267.60 ± 0.1% | not timed | not timed | 224.93 ± 0.1% | 49.71 ± 8.7% | not timed | not timed | 267.99 ± 2.6% | | 1.00 | 1.19 | 5.38 |
| imported/rsc/reallyhard0-1k | 27 | 585.28 ± 0.1% | not timed | not timed | 581.01 ± 0.1% | 40.65 ± 0.1% | not timed | not timed | 583.32 ± 0.3% | | 1.00 | 1.01 | 14.40 |
| imported/rsc/reallyhard0-32k | 27 | 603.69 ± 0.7% | not timed | not timed | 618.37 ± 0.0% | 29.40 ± 0.2% | not timed | not timed | 602.17 ± 0.2% | | 1.00 | 0.98 | 20.53 |
| imported/rsc/reallyhard0-1mb | 51 | 567.36 ± 0.2% | not timed | not timed | 617.99 ± 0.0% | 29.41 ± 0.0% | not timed | not timed | 571.77 ± 0.5% | | 0.99 | 0.92 | 19.29 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.33 ± 2.0% | not timed | not timed | 196.90 ± 0.5% | 60.52 ± 11.9% | not timed | not timed | 291.95 ± 1.9% | | 1.00 | 1.48 | 4.83 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6929.91 ± 0.2% | not timed | not timed | 5967.17 ± 0.1% | 34.36 ± 1.5% | not timed | not timed | 6941.27 ± 0.1% | | 1.00 | 1.16 | 201.66 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21735.57 ± 0.1% | not timed | not timed | 19258.49 ± 0.1% | 24.99 ± 0.5% | not timed | not timed | 21752.91 ± 0.1% | | 1.00 | 1.13 | 869.83 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21704.91 ± 1.3% | not timed | not timed | 19871.18 ± 0.4% | 24.83 ± 1.5% | not timed | not timed | 21653.40 ± 0.6% | | 1.00 | 1.09 | 874.22 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.97 ± 1.7% | not timed | not timed | 212.59 ± 0.2% | 61.35 ± 12.4% | not timed | not timed | 284.64 ± 1.7% | | 1.00 | 1.34 | 4.64 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5878.87 ± 0.1% | not timed | not timed | 6198.04 ± 0.1% | 34.28 ± 0.8% | not timed | not timed | 5883.12 ± 0.1% | | 1.00 | 0.95 | 171.51 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 20945.69 ± 0.2% | not timed | not timed | 19079.13 ± 0.2% | 24.24 ± 2.4% | not timed | not timed | 21092.49 ± 0.1% | | 0.99 | 1.10 | 864.17 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21478.45 ± 3.0% | not timed | not timed | 19852.25 ± 2.3% | 24.23 ± 4.5% | not timed | not timed | 21605.24 ± 3.4% | | 0.99 | 1.08 | 886.54 |
| imported/sherlock/name-sherlock | 776 | 19659.60 ± 2.7% | not timed | not timed | 18564.04 ± 0.6% | 10076.59 ± 29.6% | not timed | not timed | 19667.45 ± 2.9% | | 1.00 | 1.06 | 1.95 |
| imported/sherlock/name-holmes | 2766 | 14545.61 ± 1.2% | not timed | not timed | 15554.64 ± 0.3% | 3185.97 ± 1.2% | not timed | not timed | 14685.74 ± 1.5% | | 0.99 | 0.94 | 4.57 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19604.06 ± 1.4% | not timed | not timed | 18490.99 ± 0.8% | 8050.38 ± 50.3% | not timed | not timed | 19629.22 ± 2.1% | | 1.00 | 1.06 | 2.44 |
| imported/sherlock/name-sherlock-casei | 816 | 15370.74 ± 0.2% | not timed | not timed | 4013.00 ± 0.1% | 32.53 ± 0.6% | not timed | not timed | 15386.07 ± 0.1% | | 1.00 | 3.83 | 472.44 |
| imported/sherlock/name-holmes-casei | 2802 | 9317.25 ± 4.6% | not timed | not timed | 3321.37 ± 0.1% | 37.66 ± 0.2% | not timed | not timed | 9340.74 ± 1.4% | | 1.00 | 2.81 | 247.41 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12255.62 ± 0.4% | not timed | not timed | 3946.94 ± 0.0% | 31.72 ± 0.1% | not timed | not timed | 12276.46 ± 0.2% | | 1.00 | 3.11 | 386.35 |
| imported/sherlock/name-whitespace | 1461 | 15329.00 ± 1.6% | not timed | not timed | 14381.53 ± 0.2% | 6609.47 ± 19.8% | not timed | not timed | 15415.63 ± 1.7% | | 0.99 | 1.07 | 2.32 |
| imported/sherlock/name-alt1 | 1142 | 11575.58 ± 0.4% | not timed | not timed | 16385.53 ± 1.3% | 4167.03 ± 26.8% | not timed | not timed | 11580.21 ± 2.3% | | 1.00 | 0.71 | 2.78 |
| imported/sherlock/name-alt2 | 3542 | 8875.59 ± 0.4% | not timed | not timed | 3817.94 ± 0.1% | 31.30 ± 0.1% | not timed | not timed | 8880.46 ± 0.3% | | 1.00 | 2.32 | 283.55 |
| imported/sherlock/name-alt3 | 4507 | 5542.42 ± 0.5% | not timed | not timed | 3623.38 ± 0.1% | 9.96 ± 0.1% | not timed | not timed | 5559.02 ± 0.4% | | 1.00 | 1.53 | 556.41 |
| imported/sherlock/name-alt3-casei | 4593 | 1527.43 ± 2.5% | not timed | not timed | 286.06 ± 0.2% | 6.49 ± 0.1% | not timed | not timed | 1530.20 ± 1.9% | | 1.00 | 5.34 | 235.40 |
| imported/sherlock/name-alt4 | 3686 | 6388.10 ± 0.2% | not timed | not timed | 3801.48 ± 0.2% | 31.32 ± 0.1% | not timed | not timed | 6380.03 ± 0.2% | | 1.00 | 1.68 | 203.93 |
| imported/sherlock/name-alt4-casei | 4254 | 2806.35 ± 2.4% | not timed | not timed | 2586.22 ± 0.2% | 19.93 ± 0.2% | not timed | not timed | 2813.60 ± 1.2% | | 1.00 | 1.09 | 140.78 |
| imported/sherlock/name-alt5 | 4028 | 6374.76 ± 0.2% | not timed | not timed | 3737.93 ± 0.3% | 21.80 ± 0.6% | not timed | not timed | 6375.96 ± 0.4% | | 1.00 | 1.71 | 292.38 |
| imported/sherlock/name-alt5-casei | 4104 | 3509.85 ± 2.4% | not timed | not timed | 2230.30 ± 0.1% | 14.38 ± 0.1% | not timed | not timed | 3528.57 ± 0.8% | | 0.99 | 1.57 | 244.00 |
| imported/sherlock/no-match-uncommon | 0 | 21622.46 ± 0.6% | not timed | not timed | 19474.49 ± 0.8% | 36363.96 ± 1.1% | not timed | not timed | 21611.80 ± 0.5% | | 1.00 | 1.11 | 0.59 |
| imported/sherlock/no-match-common | 0 | 19458.18 ± 0.9% | not timed | not timed | 19570.75 ± 0.5% | 1285.83 ± 0.7% | not timed | not timed | 19428.33 ± 0.4% | | 1.00 | 0.99 | 15.13 |
| imported/sherlock/no-match-really-common | 0 | 15257.82 ± 0.3% | not timed | not timed | 18658.02 ± 0.7% | 1283.10 ± 0.9% | not timed | not timed | 15281.31 ± 0.5% | | 1.00 | 0.82 | 11.89 |
| imported/sherlock/the-lower | 21654 | 2197.77 ± 1.3% | not timed | not timed | 2335.68 ± 0.4% | 236.69 ± 13.1% | not timed | not timed | 2203.33 ± 1.6% | | 1.00 | 0.94 | 9.29 |
| imported/sherlock/the-upper | 2223 | 12095.61 ± 2.1% | not timed | not timed | 13556.42 ± 0.8% | 2697.87 ± 23.3% | not timed | not timed | 12163.81 ± 9.2% | | 0.99 | 0.89 | 4.48 |
| imported/sherlock/the-casei | 23961 | 1906.37 ± 1.5% | not timed | not timed | 1319.55 ± 0.3% | 34.78 ± 31.6% | not timed | not timed | 1911.02 ± 0.3% | | 1.00 | 1.44 | 54.81 |
| imported/sherlock/everything-greedy | 581881 | 278.90 ± 0.9% | not timed | not timed | 164.13 ± 0.1% | 28.54 ± 34.0% | not timed | not timed | 280.36 ± 0.1% | | 0.99 | 1.70 | 9.77 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.74 ± 0.2% | not timed | not timed | 212.63 ± 0.2% | 32.91 ± 0.5% | not timed | not timed | 490.28 ± 0.6% | | 1.01 | 2.32 | 14.97 |
| imported/sherlock/letters | 447175 | 59.74 ± 10.9% | not timed | not timed | 33.19 ± 0.1% | 5.75 ± 19.3% | not timed | not timed | 60.21 ± 8.2% | | 0.99 | 1.80 | 10.39 |
| imported/sherlock/letters-upper | 14180 | 442.53 ± 1.0% | not timed | not timed | 371.64 ± 0.1% | 29.35 ± 31.7% | not timed | not timed | 446.03 ± 0.2% | | 0.99 | 1.19 | 15.08 |
| imported/sherlock/letters-lower | 432995 | 61.01 ± 1.1% | not timed | not timed | 33.45 ± 0.1% | 5.56 ± 31.9% | not timed | not timed | 61.33 ± 0.8% | | 0.99 | 1.82 | 10.97 |
| imported/sherlock/words | 447639 | 113.40 ± 1.1% | not timed | not timed | 82.58 ± 0.2% | 13.28 ± 23.4% | not timed | not timed | 113.48 ± 0.7% | | 1.00 | 1.37 | 8.54 |
| imported/sherlock/before-holmes | 4073 | 10326.56 ± 0.1% | not timed | not timed | 8519.58 ± 0.2% | 23.84 ± 1.5% | not timed | not timed | 10317.36 ± 0.2% | | 1.00 | 1.21 | 433.21 |
| imported/sherlock/before-after-holmes | 2593 | 9686.58 ± 0.5% | not timed | not timed | 9494.85 ± 0.2% | 23.90 ± 0.4% | not timed | not timed | 9712.05 ± 0.6% | | 1.00 | 1.02 | 405.22 |
| imported/sherlock/holmes-cochar-watson | 150 | 5234.58 ± 0.2% | not timed | not timed | 3427.29 ± 0.3% | 31.09 ± 0.1% | not timed | not timed | 5231.12 ± 0.1% | | 1.00 | 1.53 | 168.36 |
| imported/sherlock/holmes-coword-watson | 14309 | 1234.54 ± 5.2% | not timed | not timed | 1122.12 ± 0.3% | 6.78 ± 0.1% | not timed | not timed | 1271.09 ± 4.2% | | 0.97 | 1.10 | 181.96 |
| imported/sherlock/quotes | 14437 | 1472.75 ± 0.3% | not timed | not timed | 1750.27 ± 0.3% | 35.15 ± 0.2% | not timed | not timed | 1465.19 ± 0.2% | | 1.01 | 0.84 | 41.90 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17377.41 ± 0.6% | not timed | not timed | 16163.78 ± 0.5% | 36.81 ± 0.1% | not timed | not timed | 17371.60 ± 0.3% | | 1.00 | 1.08 | 472.09 |
| imported/sherlock/word-ending-n | 35297 | 476.06 ± 1.1% | not timed | not timed | 410.08 ± 0.1% | 23.50 ± 24.5% | not timed | not timed | 475.22 ± 0.4% | | 1.00 | 1.16 | 20.26 |
| imported/sherlock/repeated-class-negation | 2130 | 12514.97 ± 1.1% | not timed | not timed | 11012.51 ± 1.0% | 11.61 ± 0.3% | not timed | not timed | 12564.26 ± 0.9% | | 1.00 | 1.14 | 1078.28 |
| imported/sherlock/ing-suffix | 20547 | 558.84 ± 0.9% | not timed | not timed | 517.20 ± 0.2% | 28.85 ± 0.1% | not timed | not timed | 560.64 ± 0.1% | | 1.00 | 1.08 | 19.37 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1659.19 ± 0.4% | not timed | not timed | 2099.79 ± 0.4% | 20.51 ± 0.1% | not timed | not timed | 1663.05 ± 0.5% | | 1.00 | 0.79 | 80.90 |
| opt/accelerate/whole-line | 239963 | 458.50 ± 0.1% | not timed | not timed | 373.35 ± 0.3% | 92.90 ± 12.4% | not timed | not timed | 459.37 ± 0.4% | | 1.00 | 1.23 | 4.94 |
| opt/accelerate/non-dna | 16745 | 427.33 ± 9.5% | not timed | not timed | 397.07 ± 0.1% | 29.65 ± 21.8% | not timed | not timed | 430.52 ± 0.2% | | 0.99 | 1.08 | 14.41 |
| opt/backtrack/words-english | 40536 | 130.44 ± 0.2% | not timed | not timed | 94.60 ± 0.1% | 19.81 ± 6.5% | not timed | not timed | 130.52 ± 8.6% | | 1.00 | 1.38 | 6.59 |
| opt/fixed-length/too-small-ascii | 0 | 1343.36 ± 0.4% | not timed | not timed | 674.30 ± 2.8% | 79.91 ± 0.4% | not timed | not timed | 1349.41 ± 0.6% | | 1.00 | 1.99 | 16.81 |
| opt/fixed-length/too-big-ascii | 0 | 10554.06 ± 0.8% | not timed | not timed | 5809.52 ± 0.3% | 125.30 ± 0.3% | not timed | not timed | 10565.65 ± 0.5% | | 1.00 | 1.82 | 84.23 |
| opt/fixed-length/go33484-1 | 0 | 2037546.36 ± 0.5% | not timed | not timed | 1104788.72 ± 0.1% | 61498.27 ± 0.7% | not timed | not timed | 2017544.42 ± 0.1% | | 1.01 | 1.84 | 33.13 |
| opt/fixed-length/go33484-2 | 0 | 2035853.35 ± 0.6% | not timed | not timed | 1115421.76 ± 0.1% | 32318.26 ± 0.7% | not timed | not timed | 2018111.92 ± 0.2% | | 1.01 | 1.83 | 62.99 |
| opt/fixed-length/go33484-3 | 0 | 203246.44 ± 0.8% | not timed | not timed | 110769.12 ± 0.3% | 764.12 ± 0.1% | not timed | not timed | 201283.11 ± 0.7% | | 1.01 | 1.83 | 265.99 |
| opt/literal-alt/one-pattern | 1 | 558.25 ± 3.5% | not timed | not timed | 545.25 ± 0.1% | 0.39 ± 0.2% | not timed | not timed | 561.63 ± 1.8% | | 0.99 | 1.02 | 1419.47 |
| opt/onepass/fn-predicate | 916 | 374.91 ± 0.9% | not timed | not timed | 332.22 ± 0.2% | 200.01 ± 14.6% | not timed | not timed | 373.59 ± 1.1% | | 1.00 | 1.13 | 1.87 |
| opt/onepass/first-three-words-english | 35128 | 181.82 ± 12.1% | not timed | not timed | 200.95 ± 0.1% | 82.06 ± 13.3% | not timed | not timed | 183.37 ± 7.4% | | 0.99 | 0.90 | 2.22 |
| opt/prefilter/literal-english | 1 | 19827.68 ± 0.3% | not timed | not timed | 20352.90 ± 0.1% | 17830.00 ± 0.9% | not timed | not timed | 19848.99 ± 0.4% | | 1.00 | 0.97 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13653.61 ± 0.2% | not timed | not timed | 4319.80 ± 0.1% | 32.80 ± 0.3% | not timed | not timed | 13665.42 ± 0.2% | | 1.00 | 3.16 | 416.24 |
| opt/prefilter/literal-russian | 1 | 21074.80 ± 0.7% | not timed | not timed | 19686.33 ± 0.6% | 3319.74 ± 0.4% | not timed | not timed | 21111.18 ± 0.7% | | 1.00 | 1.07 | 6.35 |
| opt/prefilter/literal-casei-russian | 1 | 8586.37 ± 0.2% | not timed | not timed | 3882.45 ± 0.2% | 31.72 ± 0.2% | not timed | not timed | 8590.66 ± 0.2% | | 1.00 | 2.21 | 270.70 |
| opt/prefilter/rust-functions | 948 | 6794.12 ± 0.4% | not timed | not timed | 8904.04 ± 0.4% | 1867.55 ± 0.3% | not timed | not timed | 6778.12 ± 0.6% | | 1.00 | 0.76 | 3.64 |
| opt/reverse-anchored/word-end | 1 | 29599937.66 ± 0.0% | not timed | not timed | 20962120.72 ± 0.1% | 50.47 ± 0.2% | not timed | not timed | 29627437.90 ± 0.1% | | 1.00 | 1.41 | 586522.30 |
| opt/reverse-inner/holmes | 2593 | 9701.92 ± 0.9% | not timed | not timed | 9491.31 ± 0.5% | 24.18 ± 0.3% | not timed | not timed | 9718.60 ± 0.9% | | 1.00 | 1.02 | 401.21 |
| opt/reverse-inner/email | 47 | 35814.26 ± 1.5% | not timed | not timed | 44711.12 ± 3.1% | 32.39 ± 0.3% | not timed | not timed | 35760.02 ± 1.3% | | 1.00 | 0.80 | 1105.70 |
| opt/reverse-inner/factored-prefix | 3542 | 594.82 ± 0.6% | not timed | not timed | 594.79 ± 0.1% | 11.88 ± 0.5% | not timed | not timed | 596.38 ± 0.4% | | 1.00 | 1.00 | 50.08 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20370.37 ± 0.2% | not timed | not timed | 615.36 ± 0.1% | 75.09 ± 0.1% | not timed | not timed | 20482.81 ± 0.1% | | 0.99 | 33.10 | 271.27 |
| opt/reverse-inner/no-quadratic-forward | 0 | 644.98 ± 5.5% | not timed | not timed | 289.00 ± 0.3% | 24.78 ± 0.1% | not timed | not timed | 670.89 ± 4.5% | | 0.96 | 2.23 | 26.03 |
| opt/reverse-suffix/holmes | 4073 | 10294.87 ± 0.8% | not timed | not timed | 8261.91 ± 0.3% | 23.93 ± 0.8% | not timed | not timed | 10319.60 ± 0.4% | | 1.00 | 1.25 | 430.27 |
| opt/reverse-suffix/no-quadratic | 0 | 20505.39 ± 0.3% | not timed | not timed | 610.06 ± 0.1% | 75.01 ± 0.1% | not timed | not timed | 20606.05 ± 0.1% | | 1.00 | 33.61 | 273.38 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 161.66 ± 3.7% | not timed | not timed | 133.12 ± 0.1% | 13.23 ± 14.1% | not timed | not timed | 160.59 ± 2.6% | | 1.01 | 1.21 | 12.22 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 158.04 ± 3.8% | not timed | not timed | 133.26 ± 0.0% | 13.25 ± 14.0% | not timed | not timed | 161.69 ± 0.5% | | 0.98 | 1.19 | 11.93 |
| reported/i1095-word-repetition/unicode-search | 512 | 207.40 ± 27.3% | not timed | not timed | 0.55 ± 0.2% | 109.05 ± 3.8% | not timed | not timed | 202.48 ± 24.1% | | 1.02 | 380.16 | 1.90 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.53 ± 0.2% | not timed | not timed | 295.46 ± 0.1% | 102.84 ± 7.3% | not timed | not timed | 321.44 ± 3.2% | | 1.00 | 1.09 | 3.13 |
| reported/i13-subset-regex/original-ascii | 4094 | 10173.75 ± 1.0% | not timed | not timed | 4451.57 ± 0.7% | 11.51 ± 0.2% | not timed | not timed | 10202.20 ± 1.9% | | 1.00 | 2.29 | 883.78 |
| reported/i13-subset-regex/original-unicode | 4094 | 10139.63 ± 2.1% | not timed | not timed | 249.86 ± 3.2% | 11.50 ± 0.0% | not timed | not timed | 10143.04 ± 3.2% | | 1.00 | 40.58 | 881.43 |
| reported/i13-subset-regex/big-ascii | 1955 | 9662.74 ± 3.7% | not timed | not timed | 67.70 ± 3.7% | 9.86 ± 0.1% | not timed | not timed | 9645.98 ± 3.1% | | 1.00 | 142.74 | 980.35 |
| reported/i13-subset-regex/big-unicode | 1955 | 9653.18 ± 3.1% | not timed | not timed | 12.27 ± 54.9% | 9.85 ± 0.2% | not timed | not timed | 9701.15 ± 2.8% | | 1.00 | 786.97 | 980.03 |
| reported/i13-subset-regex/huge-ascii | 55 | 9103.67 ± 3.5% | not timed | not timed | 11.04 ± 0.0% | 8.75 ± 0.1% | not timed | not timed | 9126.88 ± 3.2% | | 1.00 | 824.33 | 1040.11 |
| reported/i13-subset-regex/huge-unicode | 55 | 9049.20 ± 2.8% | not timed | not timed | 10.98 ± 0.3% | 8.76 ± 0.1% | not timed | not timed | 9178.88 ± 2.5% | | 0.99 | 824.08 | 1032.83 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.1% | not timed | not timed | 11.08 ± 0.1% | 8.74 ± 1.1% | not timed | not timed | 5.88 ± 0.0% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.87 ± 0.1% | not timed | not timed | 11.05 ± 0.3% | 8.76 ± 0.3% | not timed | not timed | 5.87 ± 0.0% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 482.59 ± 0.3% | not timed | not timed | 104.20 ± 0.0% | 6.67 ± 0.2% | not timed | not timed | 482.34 ± 0.3% | | 1.00 | 4.63 | 72.35 |
| reported/i787-keywords/opt-ascii | 5674 | 482.68 ± 0.1% | not timed | not timed | 272.92 ± 0.4% | 10.32 ± 0.1% | not timed | not timed | 481.62 ± 0.1% | | 1.00 | 1.77 | 46.76 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.2% | not timed | not timed | 5.01 ± 0.1% | 0.05 ± 0.2% | not timed | not timed | 7.18 ± 0.2% | | 1.00 | 1.43 | 145.82 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.0% | not timed | not timed | 2.77 ± 0.2% | 0.01 ± 0.3% | not timed | not timed | 3.44 ± 0.3% | | 1.00 | 1.24 | 269.93 |
| slow/quadratic-haystack-1x | 100 | 22.18 ± 7.1% | not timed | not timed | 9.22 ± 1.1% | 1.02 ± 13.6% | not timed | not timed | 21.84 ± 1.7% | | 1.02 | 2.41 | 21.81 |
| slow/quadratic-haystack-2x | 200 | 19.94 ± 1.2% | not timed | not timed | 5.55 ± 0.2% | 0.55 ± 0.7% | not timed | not timed | 19.59 ± 7.2% | | 1.02 | 3.59 | 36.47 |
| unicode/codepoints/any-one | 1112064 | 291.58 ± 0.2% | not timed | not timed | 176.00 ± 0.1% | 18.37 ± 2.9% | not timed | not timed | 292.53 ± 0.2% | | 1.00 | 1.66 | 15.87 |
| unicode/codepoints/any-all | 4382592 | 292.06 ± 0.2% | not timed | not timed | 246.23 ± 0.1% | 117.41 ± 0.2% | not timed | not timed | 292.33 ± 0.1% | | 1.00 | 1.19 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.72 ± 1.0% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.21 ± 0.4% | not timed | not timed | 615.67 ± 0.5% | 135.18 ± 0.3% | not timed | not timed | 603.44 ± 0.5% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.05 ± 0.2% | not timed | not timed | 39.01 ± 0.1% | 3.96 ± 1.5% | not timed | not timed | 45.03 ± 0.3% | | 1.00 | 1.15 | 11.37 |
| unicode/overlapping-words/english | 6156 | 20.04 ± 2.5% | not timed | not timed | 2.99 ± 0.3% | 2.37 ± 0.1% | not timed | not timed | 18.18 ± 0.3% | | 1.10 | 6.70 | 8.47 |
| unicode/overlapping-words/russian | 5710 | 9.83 ± 5.1% | not timed | not timed | 3.19 ± 0.3% | 6.31 ± 10.5% | not timed | not timed | 9.02 ± 0.2% | | 1.09 | 3.08 | 1.56 |
| unicode/word/boundary-any-english | 450561 | 125.89 ± 7.9% | not timed | not timed | 83.05 ± 0.2% | 11.99 ± 23.2% | not timed | not timed | 126.01 ± 0.4% | | 1.00 | 1.52 | 10.50 |
| unicode/word/boundary-long-english | 3466 | 608.78 ± 0.1% | not timed | not timed | 604.89 ± 0.0% | 32.51 ± 1.0% | not timed | not timed | 609.35 ± 0.4% | | 1.00 | 1.01 | 18.73 |
| unicode/word/around-holmes-english | 27 | 18536.54 ± 0.1% | not timed | not timed | 20074.05 ± 0.2% | 22.45 ± 0.5% | not timed | not timed | 18531.17 ± 0.3% | | 1.00 | 0.92 | 825.57 |
| wild/bibleref/long | 874 | 567.48 ± 0.1% | not timed | not timed | 585.42 ± 0.2% | 6.60 ± 0.2% | not timed | not timed | 567.26 ± 0.2% | | 1.00 | 0.97 | 86.00 |
| wild/bibleref/short | 30 | 28.00 ± 1.6% | not timed | not timed | 30.93 ± 0.5% | 13.98 ± 12.7% | not timed | not timed | 27.93 ± 2.9% | | 1.00 | 0.91 | 2.00 |
| wild/bibleref/line | 874 | 394.47 ± 0.1% | not timed | not timed | 218.32 ± 0.1% | 9.18 ± 10.9% | not timed | not timed | 392.58 ± 5.9% | | 1.00 | 1.81 | 42.96 |
| wild/caddy/caddy | 6 | 393.04 ± 4.6% | not timed | not timed | 243.45 ± 0.1% | 67.50 ± 13.0% | not timed | not timed | 413.43 ± 0.2% | | 0.95 | 1.61 | 5.82 |
| wild/dot-star-capture/rust-src-tools | 6 | 1059.64 ± 0.7% | not timed | not timed | 344.84 ± 0.1% | 13.49 ± 0.2% | not timed | not timed | 1061.42 ± 0.9% | | 1.00 | 3.07 | 78.54 |
| wild/ruff/noqa | 84 | 441.69 ± 0.1% | not timed | not timed | 471.61 ± 0.1% | 19.55 ± 2.0% | not timed | not timed | 440.70 ± 0.2% | | 1.00 | 0.94 | 22.59 |
| wild/ruff/unnecessary-coding-comment | 16 | 981.23 ± 0.4% | not timed | not timed | 706.04 ± 0.0% | 135.21 ± 10.8% | not timed | not timed | 974.24 ± 0.5% | | 1.01 | 1.39 | 7.26 |
| wild/ruff/string-quote-prefix | 2972 | 1416.39 ± 0.8% | not timed | not timed | 440.69 ± 0.2% | 315.29 ± 25.2% | not timed | not timed | 1416.37 ± 0.7% | | 1.00 | 3.21 | 4.49 |
| wild/ruff/space-around-operator | 1224378 | 223.14 ± 2.5% | not timed | not timed | 187.09 ± 0.0% | 18.27 ± 2.2% | not timed | not timed | 223.54 ± 1.8% | | 1.00 | 1.19 | 12.21 |
| wild/ruff/shebang | 282 | 1019.60 ± 0.6% | not timed | not timed | 329.32 ± 0.1% | 118.86 ± 9.5% | not timed | not timed | 1019.53 ± 0.4% | | 1.00 | 3.10 | 8.58 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13486.03 ± 0.5% | not timed | not timed | 13739.61 ± 0.8% | 6896.73 ± 0.4% | not timed | not timed | 13461.42 ± 0.5% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12843.20 ± 0.4% | not timed | not timed | 13417.58 ± 0.6% | 6376.29 ± 0.2% | not timed | not timed | 12834.60 ± 0.3% | | 1.00 | 0.96 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12597.76 ± 0.7% | not timed | not timed | 13549.75 ± 0.8% | 6552.27 ± 1.6% | not timed | not timed | 12613.50 ± 0.4% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9727.12 ± 0.3% | not timed | not timed | 13494.26 ± 0.9% | 6674.72 ± 1.3% | not timed | not timed | 9725.15 ± 0.3% | | 1.00 | 0.72 | 1.46 |
| wild/url/search | 234965 | 459.19 ± 0.7% | not timed | not timed | 64.51 ± 0.2% | 2.20 ± 0.8% | not timed | not timed | 461.06 ± 1.0% | | 1.00 | 7.12 | 208.78 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 44.9% | not timed | not timed | 0.01 ± 0.9% | 0.01 ± 23.1% | not timed | not timed | 0.03 ± 67.6% | | 0.99 | 3.03 | 3.93 |
| dictionary/compile/english-15 | 1 | 0.34 ± 0.5% | not timed | not timed | 0.07 ± 2.3% | 0.10 ± 12.1% | not timed | not timed | 0.34 ± 28.9% | | 1.00 | 5.07 | 3.42 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 16.7% | not timed | not timed | 0.02 ± 0.6% | 34.73 ± 6.9% | not timed | not timed | 0.21 ± 1.8% | | 1.05 | 12.28 | 0.0065 |
| reported/i1095-word-repetition/ascii-compile | 1 | 44.92 ± 13.2% | not timed | not timed | 11.55 ± 0.2% | 55.48 ± 27.6% | not timed | not timed | 44.84 ± 2.3% | | 1.00 | 3.89 | 0.81 |
| reported/i787-keywords/compile | 1 | 35.81 ± 17.0% | not timed | not timed | 2.11 ± 0.7% | 17.07 ± 26.7% | not timed | not timed | 35.88 ± 4.1% | | 1.00 | 16.97 | 2.10 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 293.69 ± 9.6% | not timed | not timed | 121.70 ± 1.2% | 577.64 ± 28.9% | not timed | not timed | 300.74 ± 4.4% | | 0.98 | 2.41 | 0.51 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 34.58 ± 2.8% | not timed | not timed | 4.09 ± 0.7% | 43.34 ± 6.0% | not timed | not timed | 35.14 ± 3.6% | | 0.98 | 8.46 | 0.80 |
| unicode/compile/one-letter | 53 | 6.46 ± 13.8% | not timed | not timed | 4.51 ± 0.4% | 63.87 ± 3.8% | not timed | not timed | 6.55 ± 1.8% | | 0.99 | 1.43 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.00 ± 16.3% | not timed | not timed | 0.10 ± 0.5% | 63.55 ± 9.8% | not timed | not timed | 1.02 ± 2.6% | | 0.98 | 10.23 | 0.0158 |
| unicode/compile/fifty-letters-ascii | 1 | 194.63 ± 3.4% | not timed | not timed | 52.86 ± 0.2% | 182.28 ± 15.0% | not timed | not timed | 197.17 ± 5.3% | | 0.99 | 3.68 | 1.07 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 353.46 ± 9.3% | not timed | not timed | 47.27 ± 1.4% | 672.37 ± 28.1% | not timed | not timed | 356.20 ± 2.8% | | 0.99 | 7.48 | 0.53 |
| unicode/compile/match-every-line-ascii | 4 | 620.00 ± 4.5% | not timed | not timed | 146.80 ± 0.4% | 670.25 ± 23.6% | not timed | not timed | 627.21 ± 15.6% | | 0.99 | 4.22 | 0.93 |
| unicode/compile/negated-class-matches-codepoint | 1 | 307.85 ± 2.3% | not timed | not timed | 49.33 ± 0.5% | 1212.87 ± 26.5% | not timed | not timed | 312.81 ± 7.1% | | 0.98 | 6.24 | 0.25 |
| wild/bibleref/compile | 3 | 5.71 ± 2.0% | not timed | not timed | 1.95 ± 1.0% | 30.64 ± 4.9% | not timed | not timed | 5.75 ± 1.2% | | 0.99 | 2.93 | 0.19 |
| wild/url/compile | 1 | 0.54 ± 15.4% | not timed | not timed | 0.14 ± 0.3% | 0.42 ± 31.4% | not timed | not timed | 0.54 ± 16.3% | | 1.00 | 3.79 | 1.27 |

