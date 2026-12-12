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
| literal: a word | 217 | 19245.94 ± 1.4% | 10629.28 ± 1.4% | 28.80 ± 1.0% | 18057.08 ± 1.4% | 9052.38 ± 7.5% | 17.31 ± 0.3% | 86.02 ± 0.3% | 19058.34 ± 1.7% | 1.81 | 1.01 | 1.07 | 2.13 |
| literal: a word that is not there | 0 | 21380.72 ± 0.8% | 9708.82 ± 0.4% | 28.75 ± 0.2% | 19652.65 ± 1.6% | 27836.96 ± 1.2% | 17.06 ± 0.3% | 82.05 ± 0.2% | 21361.90 ± 1.0% | 2.20 | 1.00 | 1.09 | 0.77 |
| literal: one of four words | 661 | 6412.69 ± 0.3% | 1776.80 ± 0.2% | 15.47 ± 0.4% | 3925.28 ± 0.3% | 21.87 ± 0.1% | 5.44 ± 0.1% | 6.75 ± 0.3% | 6421.44 ± 0.4% | 3.61 | 1.00 | 1.63 | 293.29 |
| literal: a word in any case | 217 | 14116.71 ± 0.7% | 1906.21 ± 0.6% | 21.64 ± 0.1% | 3946.03 ± 0.4% | 37.92 ± 2.4% | refused | differs | 14156.17 ± 0.6% | 7.41 | 1.00 | 3.58 | 372.31 |
| literal: an href attribute | 33 | 15657.45 ± 0.7% | 609.74 ± 0.2% | 26.72 ± 0.2% | 16846.18 ± 1.5% | 2241.13 ± 7.3% | 13.07 ± 0.3% | 75.35 ± 0.4% | 15572.31 ± 0.9% | 25.68 | 1.01 | 0.93 | 6.99 |
| literal: a word, second text | 123 | 19610.78 ± 0.6% | 4527.42 ± 0.3% | 28.19 ± 0.4% | 18268.34 ± 1.2% | 7554.02 ± 3.6% | 20.05 ± 0.3% | 69.52 ± 0.1% | 19673.16 ± 1.4% | 4.33 | 1.00 | 1.07 | 2.60 |
| class: two capitalized words | 1331 | 1149.23 ± 0.3% | 601.24 ± 0.3% | 26.82 ± 0.3% | 584.21 ± 0.2% | 38.18 ± 8.0% | 14.71 ± 0.4% | 68.52 ± 0.2% | 1149.27 ± 0.3% | 1.91 | 1.00 | 1.97 | 30.10 |
| class: a word that ends in ing | 3399 | 573.64 ± 0.6% | 574.89 ± 0.3% | 18.46 ± 0.1% | 546.84 ± 0.2% | 29.57 ± 9.3% | 8.19 ± 0.1% | 18.21 ± 0.1% | 576.01 ± 0.3% | 1.00 | 1.00 | 1.05 | 19.40 |
| class: a word in capitals | 2332 | 1524.73 ± 0.3% | 605.93 ± 0.2% | 28.18 ± 0.4% | 571.73 ± 0.3% | 43.46 ± 0.2% | 17.13 ± 0.2% | 83.16 ± 0.9% | 1530.67 ± 0.2% | 2.52 | 1.00 | 2.67 | 35.09 |
| class: a number | 8288 | 2580.62 ± 0.6% | 848.30 ± 0.2% | 27.90 ± 0.6% | 1722.10 ± 0.3% | 40.07 ± 16.1% | 0.54 ± 0.7% | 56.89 ± 0.0% | 2584.75 ± 0.6% | 3.04 | 1.00 | 1.50 | 64.40 |
| class: two capitalized words, second text | 5359 | 520.51 ± 0.4% | 527.29 ± 0.1% | 24.31 ± 0.1% | 484.71 ± 0.1% | 34.30 ± 13.0% | 17.01 ± 0.4% | 63.67 ± 0.4% | 519.79 ± 0.2% | 0.99 | 1.00 | 1.07 | 15.18 |
| other: a word between two words | 6104 | 779.38 ± 0.3% | 598.51 ± 0.2% | 24.30 ± 0.2% | 731.84 ± 0.2% | 109.43 ± 10.8% | 11.17 ± 0.2% | 69.54 ± 1.4% | 783.22 ± 0.2% | 1.30 | 1.00 | 1.06 | 7.12 |
| other: a number before a unit, second text | 1481 | 6174.17 ± 0.6% | 1130.04 ± 0.2% | 27.06 ± 0.1% | 5679.81 ± 0.4% | 40.59 ± 1.4% | 18.11 ± 0.1% | 66.87 ± 0.2% | 6156.07 ± 0.9% | 5.46 | 1.00 | 1.09 | 152.12 |
| other: a heading's start tag | 110 | 14038.46 ± 0.7% | 743.77 ± 0.1% | 27.85 ± 0.1% | 1705.10 ± 0.1% | 1576.62 ± 6.3% | 16.02 ± 8.7% | 88.48 ± 0.1% | 14113.14 ± 5.3% | 18.87 | 0.99 | 8.23 | 8.90 |
| other: a whole word | 217 | 15909.15 ± 1.3% | 599.62 ± 0.5% | 28.82 ± 0.3% | 14398.58 ± 1.1% | 49.32 ± 0.2% | 13.22 ± 0.2% | 55.91 ± 0.2% | 16013.67 ± 0.9% | 26.53 | 0.99 | 1.10 | 322.60 |
| other: a line's first word, second text | 3716 | 2581.28 ± 0.2% | 591.16 ± 0.3% | 30.27 ± 0.2% | 1719.56 ± 1.7% | 62.02 ± 5.9% | refused | refused | 2584.35 ± 1.1% | 4.37 | 1.00 | 1.50 | 41.62 |
| other: fourteen octets before an x | 87 | 21857.46 ± 0.6% | 218.85 ± 0.5% | 7.55 ± 0.1% | 3971.27 ± 0.5% | 10.63 ± 0.2% | differs | 17.64 ± 0.1% | 21766.98 ± 6.0% | 99.87 | 1.00 | 5.50 | 2055.26 |
| other: a Greek word | 21815 | 528.77 ± 0.3% | 422.21 ± 0.4% | 38.58 ± 0.2% | 289.31 ± 0.2% | 47.42 ± 11.2% | differs | refused | 531.45 ± 0.9% | 1.25 | 0.99 | 1.83 | 11.15 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.63 ± 0.2% | 29.68 ± 0.2% | 1.00 ± 0.1% | 19.78 ± 0.3% | 2.76 ± 0.4% | differs | 4.00 ± 0.2% | 29.66 ± 0.2% | 1.00 | 1.00 | 1.50 | 10.75 |
| a UUID | 32895 | 24.44 ± 0.2% | 24.27 ± 0.1% | 0.83 ± 0.3% | 14.90 ± 0.2% | 3.09 ± 0.5% | 0.73 ± 0.4% | 3.61 ± 0.4% | 24.27 ± 0.2% | 1.01 | 1.01 | 1.64 | 7.91 |
| an IPv4 address | 33176 | 39.07 ± 0.5% | 39.05 ± 0.4% | 2.27 ± 0.3% | 29.33 ± 0.4% | 6.64 ± 0.3% | differs | 4.13 ± 0.2% | 39.05 ± 0.3% | 1.00 | 1.00 | 1.33 | 5.88 |
| a date and time | 32954 | 34.40 ± 0.2% | 34.17 ± 0.2% | 1.59 ± 0.3% | 21.44 ± 0.6% | 7.02 ± 0.2% | 1.25 ± 0.3% | 7.13 ± 0.6% | 34.18 ± 0.2% | 1.01 | 1.01 | 1.60 | 4.90 |
| a field path | 32606 | 33.01 ± 0.2% | 33.04 ± 0.2% | 1.14 ± 0.4% | 23.26 ± 0.4% | 3.49 ± 0.3% | differs | 2.90 ± 0.1% | 33.06 ± 0.4% | 1.00 | 1.00 | 1.42 | 9.45 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.06 ± 0.3% | 11.02 ± 0.4% | 11.05 ± 0.3% | 11.77 ± 0.1% | 4.92 ± 1.4% | 0.93 ± 0.7% | none | 11.02 ± 0.3% | 1.00 | 1.00 | 0.94 | 2.25 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 229.04 ± 0.2% | 228.86 ± 0.2% | 271.03 ± 0.1% | 87.03 ± 0.1% | 219.64 ± 0.9% | 483.37 ± 0.6% | 3776.83 ± 0.7% | 229.00 ± 0.2% | 1.00 | 1.00 | 2.63 | 1.04 |
| a UUID | 62 | 158.14 ± 0.3% | 158.16 ± 0.3% | 177.11 ± 0.0% | 46.04 ± 0.7% | 99.55 ± 0.9% | 183.00 ± 0.8% | 4495.71 ± 2.4% | 158.24 ± 0.3% | 1.00 | 1.00 | 3.43 | 1.59 |
| an IPv4 address | 29 | 414.31 ± 0.4% | 416.33 ± 0.4% | 576.96 ± 0.5% | 76.45 ± 0.7% | 131.09 ± 1.5% | 294.30 ± 0.7% | 7678.53 ± 0.2% | 415.23 ± 0.4% | 1.00 | 1.00 | 5.42 | 3.16 |
| a date and time | 56 | 283.93 ± 0.3% | 283.59 ± 0.4% | 349.45 ± 0.2% | 72.53 ± 1.2% | 135.05 ± 1.6% | 320.53 ± 1.6% | 4965.34 ± 0.5% | 283.69 ± 0.2% | 1.00 | 1.00 | 3.91 | 2.10 |
| a field path | 39 | 233.54 ± 0.2% | 233.75 ± 0.2% | 277.52 ± 0.4% | 79.69 ± 0.3% | 202.54 ± 1.8% | 480.39 ± 2.1% | 4840.92 ± 0.6% | 233.87 ± 0.2% | 1.00 | 1.00 | 2.93 | 1.15 |
| literal: a word | 7 | 569.79 ± 0.6% | 613.56 ± 0.3% | 1042.05 ± 0.5% | 504.16 ± 1.4% | 632.71 ± 2.6% | 918.37 ± 0.3% | 30951.85 ± 0.1% | 570.87 ± 0.3% | 0.93 | 1.00 | 1.13 | 0.90 |
| literal: a word that is not there | 8 | 539.26 ± 0.5% | 582.43 ± 0.4% | 969.49 ± 0.2% | 464.33 ± 0.1% | 605.36 ± 2.2% | 867.25 ± 0.3% | 29256.68 ± 0.2% | 539.85 ± 0.3% | 0.93 | 1.00 | 1.16 | 0.89 |
| literal: one of four words | 26 | 232.64 ± 0.3% | 352.30 ± 0.4% | 462.86 ± 0.5% | 49.42 ± 0.1% | 241.83 ± 2.7% | 353.32 ± 0.3% | 15697.25 ± 0.1% | 232.28 ± 0.5% | 0.66 | 1.00 | 4.71 | 0.96 |
| literal: a word in any case | 11 | 431.38 ± 0.3% | 460.17 ± 0.4% | 665.02 ± 0.2% | 15.67 ± 0.8% | 653.87 ± 2.3% | refused | 23625.75 ± 0.5% | 431.17 ± 0.1% | 0.94 | 1.00 | 27.53 | 0.66 |
| literal: an href attribute | 12 | 301.51 ± 0.4% | 310.57 ± 0.4% | 393.16 ± 0.2% | 44.95 ± 0.4% | 497.83 ± 2.3% | 745.83 ± 0.3% | 21973.23 ± 0.2% | 301.47 ± 0.4% | 0.97 | 1.00 | 6.71 | 0.61 |
| literal: a word, second text | 10 | 494.99 ± 0.3% | 540.54 ± 0.3% | 856.37 ± 2.8% | 422.56 ± 1.8% | 535.81 ± 1.5% | 775.33 ± 0.7% | 27389.15 ± 0.1% | 495.61 ± 0.4% | 0.92 | 1.00 | 1.17 | 0.92 |
| class: two capitalized words | 23 | 435.46 ± 0.6% | 461.14 ± 0.4% | 669.82 ± 0.6% | 100.31 ± 1.2% | 498.68 ± 2.4% | 757.85 ± 0.5% | 6369.59 ± 0.1% | 435.05 ± 0.3% | 0.94 | 1.00 | 4.34 | 0.87 |
| class: a word that ends in ing | 9 | 538.82 ± 0.1% | 597.00 ± 0.1% | 1019.92 ± 0.3% | 132.91 ± 0.4% | 761.09 ± 1.3% | 1086.10 ± 0.3% | 15926.27 ± 0.1% | 538.79 ± 0.1% | 0.90 | 1.00 | 4.05 | 0.71 |
| class: a word in capitals | 16 | 508.05 ± 0.3% | 544.59 ± 0.4% | 877.82 ± 0.1% | 134.45 ± 0.5% | 745.89 ± 6.2% | 996.87 ± 1.1% | 8379.41 ± 0.1% | 507.96 ± 0.2% | 0.93 | 1.00 | 3.78 | 0.68 |
| class: a number | 6 | 642.11 ± 0.3% | 703.00 ± 0.4% | 1342.52 ± 0.2% | 42.02 ± 1.0% | 1382.38 ± 1.7% | 1873.24 ± 0.7% | 22872.10 ± 0.0% | 641.58 ± 0.2% | 0.91 | 1.00 | 15.28 | 0.46 |
| class: two capitalized words, second text | 23 | 435.07 ± 0.5% | 461.46 ± 0.3% | 669.86 ± 0.3% | 101.38 ± 3.5% | 501.12 ± 2.2% | 748.61 ± 0.6% | 6372.82 ± 0.1% | 435.35 ± 0.4% | 0.94 | 1.00 | 4.29 | 0.87 |
| other: a word between two words | 13 | 491.74 ± 0.4% | 509.40 ± 0.2% | 774.66 ± 0.1% | 134.62 ± 0.9% | 499.91 ± 0.4% | 813.80 ± 0.7% | 14770.73 ± 0.1% | 491.59 ± 0.4% | 0.97 | 1.00 | 3.65 | 0.98 |
| other: a number before a unit, second text | 15 | 400.55 ± 0.5% | 437.84 ± 0.6% | 630.58 ± 0.3% | 39.43 ± 0.2% | 631.59 ± 0.4% | 888.49 ± 0.5% | 15416.20 ± 0.1% | 400.27 ± 0.1% | 0.91 | 1.00 | 10.16 | 0.63 |
| other: a heading's start tag | 13 | 321.11 ± 0.6% | 325.41 ± 0.3% | 418.65 ± 0.5% | 43.29 ± 0.5% | 627.85 ± 1.0% | 865.11 ± 0.6% | 18441.67 ± 0.1% | 321.23 ± 0.6% | 0.99 | 1.00 | 7.42 | 0.51 |
| other: a whole word | 11 | 515.91 ± 0.6% | 546.85 ± 0.5% | 862.97 ± 0.2% | 120.39 ± 0.4% | 565.22 ± 1.8% | 825.88 ± 1.4% | 26815.11 ± 1.8% | 515.74 ± 0.2% | 0.94 | 1.00 | 4.29 | 0.91 |
| other: a line's first word, second text | 17 | 504.49 ± 1.0% | 538.76 ± 0.4% | 854.46 ± 0.5% | 129.60 ± 0.2% | 702.67 ± 0.7% | refused | refused | 505.99 ± 0.5% | 0.94 | 1.00 | 3.89 | 0.72 |
| other: fourteen octets before an x | 16 | 102.24 ± 0.7% | 145.33 ± 0.8% | 164.29 ± 1.0% | 15.11 ± 0.6% | 450.94 ± 1.0% | 418.59 ± 0.3% | 12843.52 ± 0.2% | 102.40 ± 0.4% | 0.70 | 1.00 | 6.77 | 0.23 |
| other: a Greek word | 8 | 456.56 ± 0.2% | 599.25 ± 0.4% | 1050.33 ± 0.2% | 58.86 ± 0.6% | 1368.52 ± 4.5% | 1766.98 ± 1.0% | refused | 456.30 ± 0.2% | 0.76 | 1.00 | 7.76 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17359.38 ± 0.5% | not timed | not timed | 16408.31 ± 1.8% | 2094.74 ± 12.2% | not timed | not timed | 17469.64 ± 1.2% | | 0.99 | 1.06 | 8.29 |
| 01-literal/sherlock-casei-en | 522 | 11924.54 ± 3.0% | not timed | not timed | 3591.46 ± 0.2% | 32.51 ± 0.2% | not timed | not timed | 11895.64 ± 2.9% | | 1.00 | 3.32 | 366.80 |
| 01-literal/sherlock-ru | 724 | 17910.06 ± 0.6% | not timed | not timed | 17237.75 ± 0.4% | 1529.52 ± 6.1% | not timed | not timed | 17897.08 ± 0.9% | | 1.00 | 1.04 | 11.71 |
| 01-literal/sherlock-casei-ru | 746 | 6130.74 ± 0.1% | not timed | not timed | 3323.91 ± 0.2% | 31.73 ± 0.2% | not timed | not timed | 6146.58 ± 0.2% | | 1.00 | 1.84 | 193.24 |
| 01-literal/sherlock-zh | 30 | 18461.22 ± 0.6% | not timed | not timed | 18722.01 ± 0.9% | 2618.14 ± 11.2% | not timed | not timed | 18470.83 ± 0.2% | | 1.00 | 0.99 | 7.05 |
| 02-literal-alternate/sherlock-en | 714 | 6112.62 ± 0.7% | not timed | not timed | 3927.23 ± 0.3% | 16.61 ± 0.1% | not timed | not timed | 6129.12 ± 0.5% | | 1.00 | 1.56 | 368.07 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1969.21 ± 1.6% | not timed | not timed | 696.62 ± 0.4% | 11.11 ± 0.0% | not timed | not timed | 1982.45 ± 0.9% | | 0.99 | 2.83 | 177.22 |
| 02-literal-alternate/sherlock-ru | 899 | 5546.76 ± 0.2% | not timed | not timed | 3242.70 ± 0.2% | 22.58 ± 0.1% | not timed | not timed | 5547.97 ± 0.3% | | 1.00 | 1.71 | 245.68 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2046.88 ± 0.7% | not timed | not timed | 1227.23 ± 0.5% | 9.13 ± 0.2% | not timed | not timed | 2050.83 ± 0.6% | | 1.00 | 1.67 | 224.14 |
| 02-literal-alternate/sherlock-zh | 207 | 7306.72 ± 0.2% | not timed | not timed | 4152.50 ± 0.3% | 31.43 ± 0.2% | not timed | not timed | 7313.74 ± 0.4% | | 1.00 | 1.76 | 232.46 |
| 03-date/ascii | 111817 | 132.65 ± 0.7% | not timed | not timed | 96.18 ± 0.1% | 0.20 ± 2.1% | not timed | not timed | 132.62 ± 0.9% | | 1.00 | 1.38 | 654.56 |
| 04-ruff-noqa/real | 84 | 440.94 ± 0.2% | not timed | not timed | 472.10 ± 0.1% | 19.47 ± 1.7% | not timed | not timed | 440.77 ± 0.4% | | 1.00 | 0.93 | 22.65 |
| 04-ruff-noqa/tweaked | 44 | 831.67 ± 0.2% | not timed | not timed | 459.08 ± 0.1% | 362.83 ± 0.5% | not timed | not timed | 829.96 ± 0.2% | | 1.00 | 1.81 | 2.29 |
| 05-lexer-veryl/single | 124800 | 5.19 ± 4.5% | not timed | not timed | 5.19 ± 0.1% | 0.21 ± 2.6% | not timed | not timed | 5.30 ± 0.4% | | 0.98 | 1.00 | 25.01 |
| 06-cloud-flare-redos/original | 107 | 443.95 ± 0.2% | not timed | not timed | 215.02 ± 0.1% | 24.80 ± 0.1% | not timed | not timed | 443.61 ± 0.1% | | 1.00 | 2.06 | 17.90 |
| 06-cloud-flare-redos/simplified-short | 102 | 447.31 ± 8.9% | not timed | not timed | 226.34 ± 0.1% | 26.65 ± 4.9% | not timed | not timed | 446.02 ± 0.2% | | 1.00 | 1.98 | 16.79 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.21 ± 0.1% | not timed | not timed | 254.49 ± 0.2% | 28.71 ± 1.4% | not timed | not timed | 627.49 ± 0.3% | | 1.00 | 2.46 | 21.85 |
| 07-unicode-character-data/parse-line | 558784 | 232.08 ± 0.4% | not timed | not timed | 178.05 ± 0.1% | 42.96 ± 1.4% | not timed | not timed | 232.73 ± 0.5% | | 1.00 | 1.30 | 5.40 |
| 08-words/all-english | 56691 | 125.24 ± 0.5% | not timed | not timed | 82.99 ± 0.2% | 11.76 ± 12.6% | not timed | not timed | 125.53 ± 0.7% | | 1.00 | 1.51 | 10.65 |
| 08-words/long-english | 839 | 614.04 ± 0.1% | not timed | not timed | 595.60 ± 0.3% | 32.60 ± 0.6% | not timed | not timed | 616.61 ± 0.6% | | 1.00 | 1.03 | 18.83 |
| 09-aws-keys/full | 0 | 993.19 ± 0.2% | not timed | not timed | 480.36 ± 0.3% | 64.22 ± 3.5% | not timed | not timed | 993.42 ± 0.4% | | 1.00 | 2.07 | 15.47 |
| 09-aws-keys/quick | 0 | 958.39 ± 0.3% | not timed | not timed | 990.83 ± 0.3% | 416.34 ± 1.4% | not timed | not timed | 958.54 ± 0.4% | | 1.00 | 0.97 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 579.68 ± 2.4% | not timed | not timed | 515.54 ± 0.5% | 19.51 ± 0.5% | not timed | not timed | 585.48 ± 2.1% | | 0.99 | 1.12 | 29.72 |
| 10-bounded-repeat/letters-ru | 3475 | 505.82 ± 1.6% | not timed | not timed | 479.23 ± 0.1% | 21.97 ± 9.4% | not timed | not timed | 503.71 ± 0.8% | | 1.00 | 1.06 | 23.02 |
| 10-bounded-repeat/context | 53 | 107.09 ± 1.9% | not timed | not timed | 66.22 ± 0.5% | 19.79 ± 0.3% | not timed | not timed | 107.35 ± 1.7% | | 1.00 | 1.62 | 5.41 |
| 10-bounded-repeat/capitals | 11 | 634.73 ± 8.4% | not timed | not timed | 615.90 ± 0.1% | 36.44 ± 0.2% | not timed | not timed | 637.92 ± 8.0% | | 1.00 | 1.03 | 17.42 |
| 11-unstructured-to-json/extract | 600 | 90.23 ± 0.3% | not timed | not timed | 76.47 ± 0.2% | 48.90 ± 0.5% | not timed | not timed | 90.26 ± 0.3% | | 1.00 | 1.18 | 1.85 |
| 12-dictionary/single | 1 | 561.57 ± 1.3% | not timed | not timed | 560.46 ± 0.1% | 0.40 ± 0.2% | not timed | not timed | 561.49 ± 1.9% | | 1.00 | 1.00 | 1406.05 |
| 14-quadratic/1x | 100 | 22.37 ± 1.2% | not timed | not timed | 10.08 ± 0.3% | 0.97 ± 4.5% | not timed | not timed | 22.29 ± 1.2% | | 1.00 | 2.22 | 22.95 |
| 14-quadratic/2x | 200 | 19.93 ± 1.4% | not timed | not timed | 5.55 ± 0.1% | 0.53 ± 2.0% | not timed | not timed | 19.89 ± 0.9% | | 1.00 | 3.59 | 37.42 |
| 14-quadratic/10x | 1000 | 12.40 ± 0.3% | not timed | not timed | 1.21 ± 0.0% | 0.12 ± 2.1% | not timed | not timed | 12.40 ± 0.6% | | 1.00 | 10.22 | 107.60 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.08 ± 3.4% | not timed | not timed | 0.34 ± 0.6% | 0.53 ± 5.0% | not timed | not timed | 1.09 ± 1.0% | | 1.00 | 3.17 | 2.04 |
| 04-ruff-noqa/compile-real | 1 | 104.75 ± 1.2% | not timed | not timed | 14.00 ± 0.4% | 138.10 ± 1.9% | not timed | not timed | 105.01 ± 0.3% | | 1.00 | 7.48 | 0.76 |
| 05-lexer-veryl/compile-single | 1 | 14.45 ± 1.4% | not timed | not timed | 2.52 ± 0.8% | 6.40 ± 2.7% | not timed | not timed | 14.49 ± 1.3% | | 1.00 | 5.75 | 2.26 |
| 07-unicode-character-data/compile | 1 | 116.63 ± 1.3% | not timed | not timed | 26.02 ± 0.7% | 36.06 ± 2.1% | not timed | not timed | 117.58 ± 1.2% | | 0.99 | 4.48 | 3.23 |
| 09-aws-keys/compile-full | 1 | 53.75 ± 0.6% | not timed | not timed | 8.32 ± 0.7% | 23.28 ± 1.0% | not timed | not timed | 53.64 ± 0.5% | | 1.00 | 6.46 | 2.31 |
| 09-aws-keys/compile-quick | 1 | 186.59 ± 0.7% | not timed | not timed | 48.24 ± 0.1% | 132.78 ± 3.0% | not timed | not timed | 187.17 ± 1.4% | | 1.00 | 3.87 | 1.41 |
| 10-bounded-repeat/compile-context | 1 | 62.81 ± 1.7% | not timed | not timed | 11.22 ± 0.3% | 15.98 ± 1.7% | not timed | not timed | 62.87 ± 0.6% | | 1.00 | 5.60 | 3.93 |
| 10-bounded-repeat/compile-capitals | 1 | 77.41 ± 1.2% | not timed | not timed | 8.14 ± 0.3% | 23.76 ± 1.5% | not timed | not timed | 77.47 ± 2.1% | | 1.00 | 9.51 | 3.26 |
| 11-unstructured-to-json/compile | 1 | 180.02 ± 1.3% | not timed | not timed | 40.88 ± 0.4% | 68.22 ± 3.7% | not timed | not timed | 180.54 ± 1.3% | | 1.00 | 4.40 | 2.64 |
| 12-dictionary/compile-single | 1 | 0.34 ± 0.9% | not timed | not timed | 0.07 ± 47.6% | 0.09 ± 15.5% | not timed | not timed | 0.34 ± 0.6% | | 1.00 | 4.97 | 3.69 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.42 ± 5.2% | not timed | not timed | 6.47 ± 0.2% | 0.55 ± 20.1% | not timed | not timed | 7.54 ± 0.5% | | 0.98 | 1.15 | 13.58 |
| dictionary/search/english-10 | 690 | 426.99 ± 6.4% | not timed | not timed | 165.78 ± 1.2% | 0.00 ± 0.6% | not timed | not timed | 375.74 ± 6.3% | | 1.14 | 2.58 | 153563.37 |
| dictionary/search/english-15 | 15 | 559.43 ± 1.2% | not timed | not timed | 558.87 ± 0.1% | 0.37 ± 0.2% | not timed | not timed | 560.91 ± 1.7% | | 1.00 | 1.00 | 1529.58 |
| folly/awyer-inn-busted | 1 | 21151.26 ± 0.0% | not timed | not timed | 142.86 ± 0.2% | 43.98 ± 0.3% | not timed | not timed | 21130.09 ± 0.1% | | 1.00 | 148.06 | 480.96 |
| folly/literal-never-match-rare | 0 | 20973.75 ± 0.4% | not timed | not timed | 19796.38 ± 0.5% | 40587.51 ± 0.4% | not timed | not timed | 20988.88 ± 0.2% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12766.88 ± 3.4% | not timed | not timed | 19756.80 ± 0.2% | 2188.39 ± 1.0% | not timed | not timed | 12814.87 ± 3.2% | | 1.00 | 0.65 | 5.83 |
| folly/literal-never-match-tricksy | 1 | 8922.41 ± 0.3% | not timed | not timed | 4411.36 ± 0.6% | 3044.11 ± 0.1% | not timed | not timed | 8924.43 ± 0.1% | | 1.00 | 2.02 | 2.93 |
| grep/every-line | 239963 | 1304.45 ± 0.6% | not timed | not timed | 957.58 ± 0.3% | 382.74 ± 16.4% | not timed | not timed | 1311.34 ± 0.8% | | 0.99 | 1.36 | 3.41 |
| grep/long-words-ascii | 5073 | 527.01 ± 0.4% | not timed | not timed | 469.90 ± 0.2% | 46.10 ± 8.1% | not timed | not timed | 527.25 ± 0.3% | | 1.00 | 1.12 | 11.43 |
| imported/leipzig/twain | 811 | 18881.85 ± 2.4% | not timed | not timed | 19477.91 ± 0.4% | 11816.75 ± 11.5% | not timed | not timed | 18901.29 ± 0.7% | | 1.00 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9593.38 ± 2.2% | not timed | not timed | 4234.11 ± 0.4% | 37.59 ± 0.4% | not timed | not timed | 9711.37 ± 2.9% | | 0.99 | 2.27 | 255.19 |
| imported/leipzig/shing | 1540 | 14204.56 ± 4.1% | not timed | not timed | 13487.43 ± 0.5% | 33.99 ± 0.0% | not timed | not timed | 14629.16 ± 3.3% | | 0.97 | 1.05 | 417.92 |
| imported/leipzig/huck-saw | 262 | 8164.42 ± 2.9% | not timed | not timed | 5580.17 ± 0.3% | 31.73 ± 0.2% | not timed | not timed | 8287.34 ± 4.4% | | 0.99 | 1.46 | 257.32 |
| imported/leipzig/word-ending-nn | 262 | 601.76 ± 0.3% | not timed | not timed | 614.84 ± 0.2% | 24.79 ± 0.3% | not timed | not timed | 603.05 ± 0.3% | | 1.00 | 0.98 | 24.27 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10227.57 ± 0.9% | not timed | not timed | 4516.48 ± 0.3% | 11.49 ± 0.1% | not timed | not timed | 10265.75 ± 1.2% | | 1.00 | 2.26 | 890.38 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7746.28 ± 2.4% | not timed | not timed | 5471.30 ± 0.3% | 16.85 ± 0.1% | not timed | not timed | 7827.20 ± 1.9% | | 0.99 | 1.42 | 459.67 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4149.82 ± 1.8% | not timed | not timed | 417.68 ± 0.4% | 11.10 ± 0.0% | not timed | not timed | 4157.61 ± 2.2% | | 1.00 | 9.94 | 373.73 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7059.08 ± 5.2% | not timed | not timed | 613.76 ± 0.1% | 11.12 ± 0.2% | not timed | not timed | 7181.49 ± 4.9% | | 0.98 | 11.50 | 634.67 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6830.90 ± 5.3% | not timed | not timed | 614.21 ± 0.3% | 9.73 ± 0.1% | not timed | not timed | 6815.82 ± 6.8% | | 1.00 | 11.12 | 702.00 |
| imported/leipzig/tom-river | 2 | 6087.94 ± 4.2% | not timed | not timed | 4894.57 ± 0.8% | 30.96 ± 0.1% | not timed | not timed | 6098.46 ± 4.3% | | 1.00 | 1.24 | 196.65 |
| imported/leipzig/ing | 78424 | 601.48 ± 0.7% | not timed | not timed | 570.29 ± 0.4% | 28.05 ± 3.3% | not timed | not timed | 601.18 ± 0.9% | | 1.00 | 1.05 | 21.44 |
| imported/leipzig/ing-whitespace | 55248 | 1898.24 ± 1.2% | not timed | not timed | 2054.52 ± 0.7% | 20.44 ± 2.8% | not timed | not timed | 1906.07 ± 0.3% | | 1.00 | 0.92 | 92.86 |
| imported/leipzig/awyer-inn | 209 | 5956.98 ± 3.5% | not timed | not timed | 4093.59 ± 1.2% | 22.69 ± 0.1% | not timed | not timed | 5916.00 ± 3.4% | | 1.01 | 1.46 | 262.50 |
| imported/leipzig/quotes-bounded | 8886 | 2344.19 ± 0.9% | not timed | not timed | 2911.10 ± 1.0% | 38.06 ± 0.2% | not timed | not timed | 2344.29 ± 0.4% | | 1.00 | 0.81 | 61.59 |
| imported/leipzig/non-ascii-alternate | 2 | 12515.26 ± 1.5% | not timed | not timed | 5562.75 ± 1.1% | 50.50 ± 0.2% | not timed | not timed | 12635.98 ± 1.9% | | 0.99 | 2.25 | 247.85 |
| imported/leipzig/math-symbols | 69 | 1982.84 ± 0.8% | not timed | not timed | 618.22 ± 0.0% | 36.51 ± 0.2% | not timed | not timed | 1979.53 ± 0.5% | | 1.00 | 3.21 | 54.31 |
| imported/leipzig/bounded-strings-ending-z | 0 | 573.55 ± 0.1% | not timed | not timed | 617.00 ± 0.1% | 22.55 ± 0.0% | not timed | not timed | 573.04 ± 0.2% | | 1.00 | 0.93 | 25.44 |
| imported/lh3lh3-reb/uri | 17549 | 913.16 ± 0.6% | not timed | not timed | 1076.40 ± 0.2% | 27.85 ± 2.2% | not timed | not timed | 914.38 ± 0.2% | | 1.00 | 0.85 | 32.78 |
| imported/lh3lh3-reb/email | 15057 | 1324.59 ± 0.2% | not timed | not timed | 1167.84 ± 0.1% | 30.77 ± 2.8% | not timed | not timed | 1326.47 ± 0.2% | | 1.00 | 1.13 | 43.04 |
| imported/lh3lh3-reb/date | 668 | 1103.51 ± 0.3% | not timed | not timed | 1045.06 ± 0.2% | 50.13 ± 3.8% | not timed | not timed | 1105.57 ± 0.3% | | 1.00 | 1.06 | 22.01 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 659.26 ± 0.2% | not timed | not timed | 421.82 ± 0.0% | 15.79 ± 1.4% | not timed | not timed | 658.52 ± 0.2% | | 1.00 | 1.56 | 41.76 |
| imported/mariomka/email | 92 | 23277.62 ± 1.3% | not timed | not timed | 28943.91 ± 1.1% | 32.81 ± 0.1% | not timed | not timed | 23317.17 ± 1.4% | | 1.00 | 0.80 | 709.55 |
| imported/mariomka/uri | 5301 | 5531.44 ± 1.1% | not timed | not timed | 6010.76 ± 0.2% | 32.67 ± 0.4% | not timed | not timed | 5578.63 ± 1.3% | | 0.99 | 0.92 | 169.32 |
| imported/mariomka/ip | 5 | 2547.62 ± 3.2% | not timed | not timed | 2928.73 ± 0.6% | 21.03 ± 0.2% | not timed | not timed | 2544.55 ± 4.0% | | 1.00 | 0.87 | 121.12 |
| imported/rsc/no-exponential | 0 | 607.72 ± 0.1% | not timed | not timed | 322.66 ± 0.1% | 23.86 ± 0.3% | not timed | not timed | 608.60 ± 0.1% | | 1.00 | 1.88 | 25.47 |
| imported/rsc/literal | 1 | 2110.48 ± 12.2% | not timed | not timed | 1606.34 ± 4.0% | 212.11 ± 13.3% | not timed | not timed | 2373.26 ± 12.9% | | 0.89 | 1.31 | 9.95 |
| imported/rsc/not-literal | 2 | 879.80 ± 0.2% | not timed | not timed | 732.21 ± 0.2% | 46.25 ± 1.6% | not timed | not timed | 880.32 ± 8.4% | | 1.00 | 1.20 | 19.02 |
| imported/rsc/match-class | 1 | 1719.90 ± 3.1% | not timed | not timed | 1647.32 ± 0.1% | 58.63 ± 13.6% | not timed | not timed | 1720.60 ± 0.3% | | 1.00 | 1.04 | 29.33 |
| imported/rsc/match-class-in-range | 1 | 1720.93 ± 0.3% | not timed | not timed | 2348.93 ± 1.1% | 59.81 ± 0.1% | not timed | not timed | 1722.01 ± 0.1% | | 1.00 | 0.73 | 28.78 |
| imported/rsc/match-class-unicode | 1 | 551.95 ± 0.4% | not timed | not timed | 514.08 ± 0.1% | 72.48 ± 7.9% | not timed | not timed | 551.94 ± 2.3% | | 1.00 | 1.07 | 7.62 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1439.30 ± 0.2% | not timed | not timed | 940.38 ± 0.1% | 228.14 ± 0.6% | not timed | not timed | 1441.88 ± 0.1% | | 1.00 | 1.53 | 6.31 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21526.23 ± 0.2% | not timed | not timed | 14078.95 ± 0.1% | 3427.38 ± 0.5% | not timed | not timed | 21609.56 ± 0.5% | | 1.00 | 1.53 | 6.28 |
| imported/rsc/anchored-literal-short-match | 4 | 716.35 ± 3.5% | not timed | not timed | 490.95 ± 0.1% | 83.38 ± 13.7% | not timed | not timed | 717.19 ± 2.4% | | 1.00 | 1.46 | 8.59 |
| imported/rsc/anchored-literal-long-match | 4 | 10677.64 ± 0.8% | not timed | not timed | 7409.83 ± 0.5% | 1224.16 ± 7.0% | not timed | not timed | 10766.24 ± 0.7% | | 0.99 | 1.44 | 8.72 |
| imported/rsc/one-pass-short | 17 | 423.53 ± 6.2% | not timed | not timed | 213.84 ± 0.1% | 30.05 ± 10.3% | not timed | not timed | 429.05 ± 2.2% | | 0.99 | 1.98 | 14.10 |
| imported/rsc/one-pass-short-not | 17 | 279.77 ± 3.1% | not timed | not timed | 224.11 ± 0.1% | 29.87 ± 12.6% | not timed | not timed | 279.71 ± 1.8% | | 1.00 | 1.25 | 9.37 |
| imported/rsc/one-pass-long-prefix | 26 | 381.65 ± 2.5% | not timed | not timed | 278.61 ± 1.3% | 107.03 ± 15.7% | not timed | not timed | 388.52 ± 8.8% | | 0.98 | 1.37 | 3.57 |
| imported/rsc/one-pass-long-prefix-not | 26 | 385.28 ± 2.2% | not timed | not timed | 278.48 ± 0.6% | 64.56 ± 13.9% | not timed | not timed | 389.58 ± 2.1% | | 0.99 | 1.38 | 5.97 |
| imported/rsc/long-needle1 | 31 | 21835.42 ± 0.1% | not timed | not timed | 20042.45 ± 0.1% | 3.75 ± 0.1% | not timed | not timed | 21882.07 ± 0.4% | | 1.00 | 1.09 | 5822.19 |
| imported/rsc/long-needle2 | 31 | 22041.44 ± 0.1% | not timed | not timed | 216.31 ± 0.2% | 3.75 ± 0.3% | not timed | not timed | 22047.12 ± 0.2% | | 1.00 | 101.90 | 5871.65 |
| imported/rsc/easy0-32 | 26 | 1412.19 ± 0.6% | not timed | not timed | 1567.58 ± 3.3% | 148.12 ± 19.8% | not timed | not timed | 1402.64 ± 0.6% | | 1.01 | 0.90 | 9.53 |
| imported/rsc/easy0-1k | 26 | 12785.54 ± 1.8% | not timed | not timed | 12398.24 ± 0.8% | 2301.70 ± 14.2% | not timed | not timed | 12776.33 ± 1.5% | | 1.00 | 1.03 | 5.55 |
| imported/rsc/easy0-32k | 26 | 22639.08 ± 1.6% | not timed | not timed | 20331.45 ± 0.1% | 18780.71 ± 22.9% | not timed | not timed | 22667.11 ± 0.1% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21072.98 ± 1.4% | not timed | not timed | 19407.53 ± 2.1% | 33791.84 ± 4.9% | not timed | not timed | 21066.11 ± 1.3% | | 1.00 | 1.09 | 0.62 |
| imported/rsc/easy1-32 | 19 | 802.52 ± 4.1% | not timed | not timed | 632.53 ± 0.1% | 132.50 ± 15.1% | not timed | not timed | 804.56 ± 2.3% | | 1.00 | 1.27 | 6.06 |
| imported/rsc/easy1-1k | 19 | 16536.56 ± 2.9% | not timed | not timed | 12756.69 ± 0.3% | 2476.08 ± 14.5% | not timed | not timed | 16525.17 ± 0.4% | | 1.00 | 1.30 | 6.68 |
| imported/rsc/easy1-32k | 19 | 517737.40 ± 2.4% | not timed | not timed | 408969.09 ± 0.4% | 20523.58 ± 23.6% | not timed | not timed | 518714.96 ± 0.4% | | 1.00 | 1.27 | 25.23 |
| imported/rsc/easy1-1mb | 19 | 16577489.97 ± 0.2% | not timed | not timed | 12876351.31 ± 0.2% | 36642.13 ± 0.6% | not timed | not timed | 16564456.27 ± 0.2% | | 1.00 | 1.29 | 452.42 |
| imported/rsc/medium-32 | 27 | 773.73 ± 0.6% | not timed | not timed | 641.62 ± 0.4% | 69.64 ± 11.2% | not timed | not timed | 774.12 ± 1.7% | | 1.00 | 1.21 | 11.11 |
| imported/rsc/medium-1k | 27 | 13787.97 ± 0.3% | not timed | not timed | 11295.02 ± 0.3% | 72.17 ± 0.1% | not timed | not timed | 13769.41 ± 0.3% | | 1.00 | 1.22 | 191.04 |
| imported/rsc/medium-32k | 27 | 430010.23 ± 0.2% | not timed | not timed | 352065.80 ± 0.6% | 48.54 ± 0.2% | not timed | not timed | 429437.82 ± 0.2% | | 1.00 | 1.22 | 8859.47 |
| imported/rsc/medium-1mb | 27 | 13772168.16 ± 0.6% | not timed | not timed | 11317202.62 ± 0.9% | 48.44 ± 0.4% | not timed | not timed | 13726837.71 ± 0.3% | | 1.00 | 1.22 | 284291.39 |
| imported/rsc/hard-32 | 58 | 420.40 ± 1.7% | not timed | not timed | 368.86 ± 0.2% | 49.58 ± 7.6% | not timed | not timed | 416.57 ± 0.3% | | 1.01 | 1.14 | 8.48 |
| imported/rsc/hard-1k | 27 | 13441.11 ± 0.3% | not timed | not timed | 11560.65 ± 0.3% | 40.81 ± 0.0% | not timed | not timed | 13100.05 ± 0.2% | | 1.03 | 1.16 | 329.36 |
| imported/rsc/hard-32k | 27 | 421741.76 ± 0.4% | not timed | not timed | 360471.27 ± 0.2% | 29.39 ± 0.3% | not timed | not timed | 420417.23 ± 0.4% | | 1.00 | 1.17 | 14351.28 |
| imported/rsc/hard-1mb | 51 | 8418843.90 ± 0.4% | not timed | not timed | 7279598.02 ± 0.2% | 29.37 ± 0.1% | not timed | not timed | 8383832.97 ± 0.3% | | 1.00 | 1.16 | 286657.95 |
| imported/rsc/reallyhard0-32 | 58 | 266.52 ± 2.4% | not timed | not timed | 224.03 ± 0.1% | 49.37 ± 8.5% | not timed | not timed | 267.87 ± 0.3% | | 0.99 | 1.19 | 5.40 |
| imported/rsc/reallyhard0-1k | 27 | 583.82 ± 0.5% | not timed | not timed | 584.43 ± 0.1% | 40.72 ± 0.2% | not timed | not timed | 581.64 ± 0.5% | | 1.00 | 1.00 | 14.34 |
| imported/rsc/reallyhard0-32k | 27 | 602.47 ± 0.8% | not timed | not timed | 616.39 ± 0.1% | 29.38 ± 0.2% | not timed | not timed | 600.69 ± 0.6% | | 1.00 | 0.98 | 20.51 |
| imported/rsc/reallyhard0-1mb | 51 | 566.57 ± 0.2% | not timed | not timed | 617.04 ± 0.2% | 29.38 ± 0.1% | not timed | not timed | 570.03 ± 0.3% | | 0.99 | 0.92 | 19.28 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.03 ± 5.5% | not timed | not timed | 196.28 ± 0.3% | 60.99 ± 8.2% | not timed | not timed | 291.71 ± 2.0% | | 1.00 | 1.49 | 4.79 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6913.01 ± 0.1% | not timed | not timed | 5923.51 ± 0.1% | 34.22 ± 0.7% | not timed | not timed | 6930.60 ± 0.1% | | 1.00 | 1.17 | 202.02 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21708.35 ± 0.1% | not timed | not timed | 19201.60 ± 0.1% | 25.03 ± 0.4% | not timed | not timed | 21725.68 ± 0.1% | | 1.00 | 1.13 | 867.18 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21311.73 ± 1.1% | not timed | not timed | 19677.85 ± 0.4% | 25.07 ± 0.2% | not timed | not timed | 21299.24 ± 1.2% | | 1.00 | 1.08 | 849.98 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.73 ± 1.8% | not timed | not timed | 210.56 ± 0.1% | 58.53 ± 6.1% | not timed | not timed | 284.33 ± 1.6% | | 1.00 | 1.35 | 4.86 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5872.02 ± 0.2% | not timed | not timed | 6157.23 ± 0.0% | 34.38 ± 1.7% | not timed | not timed | 5877.36 ± 1.8% | | 1.00 | 0.95 | 170.79 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21041.43 ± 0.1% | not timed | not timed | 19273.98 ± 0.1% | 24.32 ± 2.9% | not timed | not timed | 21055.41 ± 0.1% | | 1.00 | 1.09 | 865.21 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21599.94 ± 1.3% | not timed | not timed | 19857.08 ± 1.2% | 25.05 ± 0.3% | not timed | not timed | 21466.34 ± 1.3% | | 1.01 | 1.09 | 862.19 |
| imported/sherlock/name-sherlock | 776 | 19812.23 ± 1.9% | not timed | not timed | 18759.12 ± 0.1% | 10071.13 ± 21.6% | not timed | not timed | 19865.53 ± 2.1% | | 1.00 | 1.06 | 1.97 |
| imported/sherlock/name-holmes | 2766 | 14574.02 ± 2.1% | not timed | not timed | 15660.65 ± 0.3% | 3058.32 ± 16.9% | not timed | not timed | 14764.64 ± 2.0% | | 0.99 | 0.93 | 4.77 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19824.92 ± 1.9% | not timed | not timed | 18716.52 ± 0.1% | 8037.38 ± 25.6% | not timed | not timed | 19811.96 ± 2.1% | | 1.00 | 1.06 | 2.47 |
| imported/sherlock/name-sherlock-casei | 816 | 15435.40 ± 0.2% | not timed | not timed | 4011.29 ± 0.1% | 32.43 ± 0.5% | not timed | not timed | 15440.55 ± 0.2% | | 1.00 | 3.85 | 475.96 |
| imported/sherlock/name-holmes-casei | 2802 | 9286.80 ± 5.4% | not timed | not timed | 3320.62 ± 0.1% | 37.60 ± 1.2% | not timed | not timed | 9301.76 ± 4.8% | | 1.00 | 2.80 | 247.01 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12249.79 ± 0.5% | not timed | not timed | 3940.46 ± 0.1% | 32.46 ± 0.5% | not timed | not timed | 12275.26 ± 0.1% | | 1.00 | 3.11 | 377.36 |
| imported/sherlock/name-whitespace | 1461 | 15481.47 ± 1.8% | not timed | not timed | 14671.97 ± 0.3% | 6494.56 ± 20.1% | not timed | not timed | 15468.91 ± 1.8% | | 1.00 | 1.06 | 2.38 |
| imported/sherlock/name-alt1 | 1142 | 11600.55 ± 0.5% | not timed | not timed | 16711.37 ± 0.8% | 4127.91 ± 25.5% | not timed | not timed | 11636.38 ± 2.6% | | 1.00 | 0.69 | 2.81 |
| imported/sherlock/name-alt2 | 3542 | 8864.61 ± 0.4% | not timed | not timed | 3821.91 ± 0.1% | 31.29 ± 0.1% | not timed | not timed | 8886.30 ± 0.3% | | 1.00 | 2.32 | 283.35 |
| imported/sherlock/name-alt3 | 4507 | 5531.78 ± 0.4% | not timed | not timed | 3626.54 ± 0.2% | 9.95 ± 0.2% | not timed | not timed | 5554.24 ± 0.4% | | 1.00 | 1.53 | 555.89 |
| imported/sherlock/name-alt3-casei | 4593 | 1519.72 ± 2.5% | not timed | not timed | 284.55 ± 0.2% | 6.47 ± 0.1% | not timed | not timed | 1521.62 ± 1.8% | | 1.00 | 5.34 | 234.83 |
| imported/sherlock/name-alt4 | 3686 | 6371.92 ± 0.1% | not timed | not timed | 3778.21 ± 0.0% | 31.07 ± 0.1% | not timed | not timed | 6379.85 ± 0.1% | | 1.00 | 1.69 | 205.10 |
| imported/sherlock/name-alt4-casei | 4254 | 2786.13 ± 2.5% | not timed | not timed | 2584.53 ± 0.1% | 19.83 ± 0.5% | not timed | not timed | 2799.18 ± 1.1% | | 1.00 | 1.08 | 140.49 |
| imported/sherlock/name-alt5 | 4028 | 6361.39 ± 0.3% | not timed | not timed | 3737.57 ± 0.1% | 21.75 ± 0.0% | not timed | not timed | 6369.61 ± 0.3% | | 1.00 | 1.70 | 292.45 |
| imported/sherlock/name-alt5-casei | 4104 | 3509.20 ± 2.7% | not timed | not timed | 2231.21 ± 0.3% | 14.36 ± 0.1% | not timed | not timed | 3520.94 ± 1.3% | | 1.00 | 1.57 | 244.45 |
| imported/sherlock/no-match-uncommon | 0 | 21951.38 ± 0.2% | not timed | not timed | 19856.74 ± 0.2% | 37319.58 ± 0.5% | not timed | not timed | 21992.82 ± 0.2% | | 1.00 | 1.11 | 0.59 |
| imported/sherlock/no-match-common | 0 | 19669.11 ± 0.3% | not timed | not timed | 19875.17 ± 0.3% | 1278.51 ± 1.1% | not timed | not timed | 19694.33 ± 0.1% | | 1.00 | 0.99 | 15.38 |
| imported/sherlock/no-match-really-common | 0 | 15343.80 ± 0.3% | not timed | not timed | 18955.61 ± 0.9% | 1276.80 ± 1.0% | not timed | not timed | 15376.64 ± 0.4% | | 1.00 | 0.81 | 12.02 |
| imported/sherlock/the-lower | 21654 | 2192.98 ± 1.2% | not timed | not timed | 2331.27 ± 0.3% | 233.42 ± 13.0% | not timed | not timed | 2194.41 ± 2.7% | | 1.00 | 0.94 | 9.39 |
| imported/sherlock/the-upper | 2223 | 11255.29 ± 9.3% | not timed | not timed | 13616.74 ± 1.2% | 2973.25 ± 20.5% | not timed | not timed | 12240.25 ± 9.2% | | 0.92 | 0.83 | 3.79 |
| imported/sherlock/the-casei | 23961 | 1902.32 ± 0.2% | not timed | not timed | 1314.10 ± 0.4% | 34.69 ± 0.9% | not timed | not timed | 1906.86 ± 0.3% | | 1.00 | 1.45 | 54.84 |
| imported/sherlock/everything-greedy | 581881 | 277.89 ± 0.9% | not timed | not timed | 164.25 ± 0.2% | 28.77 ± 28.9% | not timed | not timed | 279.96 ± 0.2% | | 0.99 | 1.69 | 9.66 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.46 ± 0.2% | not timed | not timed | 212.36 ± 0.3% | 32.98 ± 0.2% | not timed | not timed | 489.43 ± 0.1% | | 1.00 | 2.31 | 14.90 |
| imported/sherlock/letters | 447175 | 59.84 ± 1.4% | not timed | not timed | 33.12 ± 0.2% | 6.30 ± 14.2% | not timed | not timed | 60.18 ± 0.5% | | 0.99 | 1.81 | 9.50 |
| imported/sherlock/letters-upper | 14180 | 441.41 ± 1.9% | not timed | not timed | 368.43 ± 0.5% | 29.20 ± 22.9% | not timed | not timed | 444.71 ± 0.3% | | 0.99 | 1.20 | 15.12 |
| imported/sherlock/letters-lower | 432995 | 60.85 ± 1.2% | not timed | not timed | 33.65 ± 0.1% | 5.30 ± 33.6% | not timed | not timed | 61.38 ± 1.1% | | 0.99 | 1.81 | 11.48 |
| imported/sherlock/words | 447639 | 113.13 ± 0.6% | not timed | not timed | 82.65 ± 0.2% | 13.85 ± 25.6% | not timed | not timed | 113.07 ± 0.6% | | 1.00 | 1.37 | 8.17 |
| imported/sherlock/before-holmes | 4073 | 10347.97 ± 0.5% | not timed | not timed | 8494.12 ± 0.6% | 24.05 ± 2.0% | not timed | not timed | 10314.71 ± 0.5% | | 1.00 | 1.22 | 430.23 |
| imported/sherlock/before-after-holmes | 2593 | 9753.03 ± 1.0% | not timed | not timed | 9525.50 ± 0.4% | 24.01 ± 1.7% | not timed | not timed | 9742.21 ± 0.7% | | 1.00 | 1.02 | 406.25 |
| imported/sherlock/holmes-cochar-watson | 150 | 5222.67 ± 0.2% | not timed | not timed | 3423.59 ± 0.2% | 31.01 ± 0.2% | not timed | not timed | 5233.14 ± 0.5% | | 1.00 | 1.53 | 168.44 |
| imported/sherlock/holmes-coword-watson | 14309 | 1240.34 ± 6.5% | not timed | not timed | 1121.56 ± 0.3% | 6.72 ± 0.2% | not timed | not timed | 1247.36 ± 3.3% | | 0.99 | 1.11 | 184.69 |
| imported/sherlock/quotes | 14437 | 1469.74 ± 0.3% | not timed | not timed | 1757.43 ± 0.8% | 34.96 ± 0.1% | not timed | not timed | 1460.59 ± 0.3% | | 1.01 | 0.84 | 42.05 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17541.56 ± 0.8% | not timed | not timed | 16254.75 ± 0.2% | 36.80 ± 0.1% | not timed | not timed | 17531.16 ± 0.2% | | 1.00 | 1.08 | 476.65 |
| imported/sherlock/word-ending-n | 35297 | 474.45 ± 1.0% | not timed | not timed | 409.33 ± 0.1% | 23.48 ± 24.1% | not timed | not timed | 473.76 ± 0.3% | | 1.00 | 1.16 | 20.21 |
| imported/sherlock/repeated-class-negation | 2130 | 12623.51 ± 1.0% | not timed | not timed | 11127.03 ± 0.4% | 11.55 ± 0.2% | not timed | not timed | 12601.86 ± 0.5% | | 1.00 | 1.13 | 1092.84 |
| imported/sherlock/ing-suffix | 20547 | 558.02 ± 0.4% | not timed | not timed | 516.38 ± 0.1% | 28.79 ± 0.1% | not timed | not timed | 558.96 ± 0.5% | | 1.00 | 1.08 | 19.38 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1657.95 ± 0.4% | not timed | not timed | 2107.87 ± 0.5% | 20.50 ± 2.2% | not timed | not timed | 1659.34 ± 0.2% | | 1.00 | 0.79 | 80.87 |
| opt/accelerate/whole-line | 239963 | 457.84 ± 0.4% | not timed | not timed | 373.05 ± 0.3% | 91.69 ± 16.0% | not timed | not timed | 458.68 ± 0.1% | | 1.00 | 1.23 | 4.99 |
| opt/accelerate/non-dna | 16745 | 426.35 ± 0.2% | not timed | not timed | 400.98 ± 0.2% | 29.16 ± 17.8% | not timed | not timed | 429.35 ± 1.2% | | 0.99 | 1.06 | 14.62 |
| opt/backtrack/words-english | 40536 | 130.13 ± 8.5% | not timed | not timed | 94.61 ± 0.1% | 19.57 ± 7.2% | not timed | not timed | 130.35 ± 1.7% | | 1.00 | 1.38 | 6.65 |
| opt/fixed-length/too-small-ascii | 0 | 1346.99 ± 0.4% | not timed | not timed | 683.71 ± 1.6% | 79.70 ± 0.4% | not timed | not timed | 1344.62 ± 0.9% | | 1.00 | 1.97 | 16.90 |
| opt/fixed-length/too-big-ascii | 0 | 10518.99 ± 1.2% | not timed | not timed | 5783.47 ± 0.1% | 122.88 ± 0.6% | not timed | not timed | 10551.63 ± 1.2% | | 1.00 | 1.82 | 85.60 |
| opt/fixed-length/go33484-1 | 0 | 2020572.66 ± 1.4% | not timed | not timed | 1114192.53 ± 0.2% | 61619.66 ± 0.7% | not timed | not timed | 2005404.47 ± 0.7% | | 1.01 | 1.81 | 32.79 |
| opt/fixed-length/go33484-2 | 0 | 2021331.34 ± 1.1% | not timed | not timed | 1110048.70 ± 0.3% | 32545.95 ± 1.1% | not timed | not timed | 2014005.01 ± 1.1% | | 1.00 | 1.82 | 62.11 |
| opt/fixed-length/go33484-3 | 0 | 202237.52 ± 0.9% | not timed | not timed | 110917.86 ± 0.2% | 765.06 ± 0.3% | not timed | not timed | 200775.73 ± 1.3% | | 1.01 | 1.82 | 264.34 |
| opt/literal-alt/one-pattern | 1 | 557.19 ± 3.4% | not timed | not timed | 544.21 ± 0.2% | 0.40 ± 0.3% | not timed | not timed | 559.30 ± 1.5% | | 1.00 | 1.02 | 1394.08 |
| opt/onepass/fn-predicate | 916 | 374.77 ± 0.7% | not timed | not timed | 333.70 ± 0.1% | 200.71 ± 14.4% | not timed | not timed | 373.71 ± 0.8% | | 1.00 | 1.12 | 1.87 |
| opt/onepass/first-three-words-english | 35128 | 178.90 ± 7.1% | not timed | not timed | 199.68 ± 0.1% | 79.64 ± 9.2% | not timed | not timed | 182.88 ± 1.8% | | 0.98 | 0.90 | 2.25 |
| opt/prefilter/literal-english | 1 | 19414.62 ± 0.3% | not timed | not timed | 19575.84 ± 0.3% | 17256.31 ± 0.7% | not timed | not timed | 19365.41 ± 0.6% | | 1.00 | 0.99 | 1.13 |
| opt/prefilter/literal-casei-english | 1 | 13467.52 ± 0.3% | not timed | not timed | 4300.22 ± 0.1% | 31.23 ± 0.7% | not timed | not timed | 13480.91 ± 0.2% | | 1.00 | 3.13 | 431.17 |
| opt/prefilter/literal-russian | 1 | 21417.35 ± 0.3% | not timed | not timed | 20179.22 ± 0.3% | 3311.54 ± 0.3% | not timed | not timed | 21351.41 ± 0.2% | | 1.00 | 1.06 | 6.47 |
| opt/prefilter/literal-casei-russian | 1 | 8556.99 ± 0.3% | not timed | not timed | 3879.37 ± 0.1% | 31.40 ± 0.4% | not timed | not timed | 8588.49 ± 0.3% | | 1.00 | 2.21 | 272.54 |
| opt/prefilter/rust-functions | 948 | 6785.60 ± 0.2% | not timed | not timed | 8955.63 ± 0.2% | 1841.77 ± 0.4% | not timed | not timed | 6789.52 ± 0.3% | | 1.00 | 0.76 | 3.68 |
| opt/reverse-anchored/word-end | 1 | 29590524.65 ± 0.1% | not timed | not timed | 21049775.51 ± 0.5% | 46.91 ± 0.2% | not timed | not timed | 29640370.78 ± 0.3% | | 1.00 | 1.41 | 630759.73 |
| opt/reverse-inner/holmes | 2593 | 9748.85 ± 0.4% | not timed | not timed | 9538.46 ± 0.3% | 23.08 ± 2.3% | not timed | not timed | 9729.34 ± 0.4% | | 1.00 | 1.02 | 422.44 |
| opt/reverse-inner/email | 47 | 35592.59 ± 1.7% | not timed | not timed | 44730.52 ± 1.0% | 31.57 ± 0.9% | not timed | not timed | 36059.22 ± 2.4% | | 0.99 | 0.80 | 1127.40 |
| opt/reverse-inner/factored-prefix | 3542 | 592.66 ± 0.3% | not timed | not timed | 596.85 ± 0.1% | 12.23 ± 0.3% | not timed | not timed | 592.58 ± 0.4% | | 1.00 | 0.99 | 48.45 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20302.30 ± 0.2% | not timed | not timed | 609.93 ± 0.4% | 75.13 ± 0.1% | not timed | not timed | 20448.90 ± 0.2% | | 0.99 | 33.29 | 270.24 |
| opt/reverse-inner/no-quadratic-forward | 0 | 669.39 ± 4.9% | not timed | not timed | 286.98 ± 0.1% | 24.77 ± 0.0% | not timed | not timed | 672.27 ± 4.9% | | 1.00 | 2.33 | 27.03 |
| opt/reverse-suffix/holmes | 4073 | 10336.55 ± 0.5% | not timed | not timed | 8508.27 ± 0.6% | 23.06 ± 1.6% | not timed | not timed | 10318.20 ± 0.7% | | 1.00 | 1.21 | 448.22 |
| opt/reverse-suffix/no-quadratic | 0 | 20406.16 ± 0.4% | not timed | not timed | 618.61 ± 0.5% | 75.06 ± 0.1% | not timed | not timed | 20597.65 ± 0.1% | | 0.99 | 32.99 | 271.87 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.71 ± 3.8% | not timed | not timed | 133.53 ± 0.1% | 13.01 ± 16.4% | not timed | not timed | 160.34 ± 2.5% | | 1.00 | 1.20 | 12.35 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 157.65 ± 2.9% | not timed | not timed | 132.36 ± 0.1% | 13.22 ± 14.7% | not timed | not timed | 161.59 ± 0.3% | | 0.98 | 1.19 | 11.92 |
| reported/i1095-word-repetition/unicode-search | 512 | 200.00 ± 25.1% | not timed | not timed | 0.55 ± 0.2% | 111.50 ± 0.7% | not timed | not timed | 205.32 ± 26.9% | | 0.97 | 365.84 | 1.79 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.26 ± 0.5% | not timed | not timed | 290.20 ± 0.3% | 102.11 ± 7.3% | not timed | not timed | 321.26 ± 3.4% | | 1.00 | 1.11 | 3.15 |
| reported/i13-subset-regex/original-ascii | 4094 | 10247.99 ± 1.7% | not timed | not timed | 4527.19 ± 0.5% | 11.49 ± 0.2% | not timed | not timed | 10308.72 ± 1.1% | | 0.99 | 2.26 | 892.12 |
| reported/i13-subset-regex/original-unicode | 4094 | 10206.91 ± 1.1% | not timed | not timed | 247.74 ± 1.9% | 11.48 ± 0.2% | not timed | not timed | 10168.84 ± 1.6% | | 1.00 | 41.20 | 888.94 |
| reported/i13-subset-regex/big-ascii | 1955 | 8246.00 ± 29.2% | not timed | not timed | 67.62 ± 3.4% | 9.84 ± 0.2% | not timed | not timed | 7630.68 ± 32.5% | | 1.08 | 121.94 | 838.25 |
| reported/i13-subset-regex/big-unicode | 1955 | 9658.08 ± 2.8% | not timed | not timed | 12.26 ± 55.0% | 9.84 ± 0.1% | not timed | not timed | 9744.00 ± 3.2% | | 0.99 | 788.01 | 981.26 |
| reported/i13-subset-regex/huge-ascii | 55 | 9252.91 ± 2.9% | not timed | not timed | 11.02 ± 0.1% | 8.74 ± 0.1% | not timed | not timed | 9250.52 ± 2.5% | | 1.00 | 839.59 | 1058.62 |
| reported/i13-subset-regex/huge-unicode | 55 | 9114.52 ± 5.1% | not timed | not timed | 11.00 ± 0.4% | 8.71 ± 0.2% | not timed | not timed | 9144.50 ± 17.9% | | 1.00 | 828.82 | 1046.34 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.1% | not timed | not timed | 11.05 ± 0.1% | 8.70 ± 1.7% | not timed | not timed | 5.87 ± 0.1% | | 1.00 | 0.53 | 0.68 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.87 ± 0.2% | not timed | not timed | 10.92 ± 0.3% | 8.73 ± 0.5% | not timed | not timed | 5.87 ± 0.1% | | 1.00 | 0.54 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 482.04 ± 0.5% | not timed | not timed | 104.04 ± 0.1% | 6.59 ± 0.2% | not timed | not timed | 481.14 ± 0.3% | | 1.00 | 4.63 | 73.18 |
| reported/i787-keywords/opt-ascii | 5674 | 482.56 ± 0.4% | not timed | not timed | 275.87 ± 0.2% | 10.24 ± 0.4% | not timed | not timed | 481.51 ± 0.3% | | 1.00 | 1.75 | 47.14 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.3% | not timed | not timed | 4.99 ± 0.5% | 0.05 ± 0.2% | not timed | not timed | 7.18 ± 0.1% | | 1.00 | 1.44 | 145.57 |
| slow/quadratic-regex-2x | 199 | 3.42 ± 0.2% | not timed | not timed | 2.76 ± 0.2% | 0.01 ± 0.2% | not timed | not timed | 3.43 ± 0.3% | | 1.00 | 1.24 | 269.05 |
| slow/quadratic-haystack-1x | 100 | 22.24 ± 7.8% | not timed | not timed | 10.12 ± 0.4% | 1.01 ± 13.7% | not timed | not timed | 22.30 ± 1.5% | | 1.00 | 2.20 | 21.93 |
| slow/quadratic-haystack-2x | 200 | 19.91 ± 1.1% | not timed | not timed | 5.54 ± 0.1% | 0.54 ± 0.9% | not timed | not timed | 19.92 ± 7.2% | | 1.00 | 3.59 | 36.81 |
| unicode/codepoints/any-one | 1112064 | 291.29 ± 0.3% | not timed | not timed | 175.52 ± 0.2% | 17.92 ± 8.5% | not timed | not timed | 292.22 ± 0.5% | | 1.00 | 1.66 | 16.26 |
| unicode/codepoints/any-all | 4382592 | 291.91 ± 0.5% | not timed | not timed | 245.75 ± 0.1% | 117.12 ± 0.1% | not timed | not timed | 291.87 ± 0.2% | | 1.00 | 1.19 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.72 ± 0.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.48 ± 0.1% | not timed | not timed | 615.58 ± 0.1% | 135.16 ± 0.2% | not timed | not timed | 602.48 ± 0.4% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 44.93 ± 0.3% | not timed | not timed | 38.97 ± 0.1% | 3.87 ± 8.0% | not timed | not timed | 45.00 ± 3.4% | | 1.00 | 1.15 | 11.60 |
| unicode/overlapping-words/english | 6156 | 20.02 ± 4.7% | not timed | not timed | 2.98 ± 0.2% | 2.34 ± 11.1% | not timed | not timed | 18.16 ± 0.3% | | 1.10 | 6.71 | 8.55 |
| unicode/overlapping-words/russian | 5710 | 9.81 ± 4.1% | not timed | not timed | 3.17 ± 0.2% | 6.33 ± 5.7% | not timed | not timed | 9.00 ± 0.2% | | 1.09 | 3.09 | 1.55 |
| unicode/word/boundary-any-english | 450561 | 125.64 ± 5.5% | not timed | not timed | 82.98 ± 0.2% | 13.43 ± 22.0% | not timed | not timed | 125.70 ± 0.9% | | 1.00 | 1.51 | 9.35 |
| unicode/word/boundary-long-english | 3466 | 607.48 ± 0.5% | not timed | not timed | 603.79 ± 0.1% | 32.17 ± 0.4% | not timed | not timed | 607.64 ± 0.3% | | 1.00 | 1.01 | 18.88 |
| unicode/word/around-holmes-english | 27 | 18119.92 ± 0.4% | not timed | not timed | 19352.91 ± 0.2% | 21.64 ± 0.7% | not timed | not timed | 18000.55 ± 0.4% | | 1.01 | 0.94 | 837.21 |
| wild/bibleref/long | 874 | 564.99 ± 0.2% | not timed | not timed | 580.83 ± 0.1% | 6.83 ± 0.1% | not timed | not timed | 565.76 ± 0.2% | | 1.00 | 0.97 | 82.77 |
| wild/bibleref/short | 30 | 27.74 ± 4.5% | not timed | not timed | 31.37 ± 0.2% | 14.10 ± 8.5% | not timed | not timed | 28.03 ± 6.1% | | 0.99 | 0.88 | 1.97 |
| wild/bibleref/line | 874 | 393.58 ± 0.6% | not timed | not timed | 218.07 ± 0.1% | 9.21 ± 3.0% | not timed | not timed | 392.38 ± 0.1% | | 1.00 | 1.80 | 42.73 |
| wild/caddy/caddy | 6 | 411.86 ± 2.9% | not timed | not timed | 243.05 ± 0.1% | 67.79 ± 12.0% | not timed | not timed | 413.13 ± 9.6% | | 1.00 | 1.69 | 6.08 |
| wild/dot-star-capture/rust-src-tools | 6 | 1056.61 ± 0.5% | not timed | not timed | 350.04 ± 0.2% | 13.57 ± 0.2% | not timed | not timed | 1053.20 ± 0.2% | | 1.00 | 3.02 | 77.85 |
| wild/ruff/noqa | 84 | 440.62 ± 0.2% | not timed | not timed | 472.83 ± 0.1% | 19.60 ± 2.1% | not timed | not timed | 440.06 ± 0.3% | | 1.00 | 0.93 | 22.49 |
| wild/ruff/unnecessary-coding-comment | 16 | 979.88 ± 0.5% | not timed | not timed | 703.52 ± 0.1% | 136.20 ± 11.2% | not timed | not timed | 980.65 ± 0.6% | | 1.00 | 1.39 | 7.19 |
| wild/ruff/string-quote-prefix | 2972 | 1413.27 ± 0.8% | not timed | not timed | 437.77 ± 0.1% | 313.01 ± 25.2% | not timed | not timed | 1413.36 ± 0.8% | | 1.00 | 3.23 | 4.52 |
| wild/ruff/space-around-operator | 1224378 | 222.70 ± 2.0% | not timed | not timed | 187.53 ± 0.1% | 17.59 ± 1.7% | not timed | not timed | 223.18 ± 2.0% | | 1.00 | 1.19 | 12.66 |
| wild/ruff/shebang | 282 | 1017.17 ± 0.6% | not timed | not timed | 329.46 ± 0.0% | 111.89 ± 12.6% | not timed | not timed | 1017.96 ± 0.5% | | 1.00 | 3.09 | 9.09 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13516.06 ± 0.2% | not timed | not timed | 13811.79 ± 0.3% | 6902.80 ± 0.9% | not timed | not timed | 13512.91 ± 0.1% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12831.67 ± 0.4% | not timed | not timed | 13464.54 ± 0.3% | 6358.90 ± 0.7% | not timed | not timed | 12853.65 ± 0.1% | | 1.00 | 0.95 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12650.09 ± 0.5% | not timed | not timed | 13651.42 ± 0.6% | 6617.98 ± 0.4% | not timed | not timed | 12635.65 ± 0.5% | | 1.00 | 0.93 | 1.91 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9735.66 ± 0.2% | not timed | not timed | 13559.85 ± 0.3% | 6659.72 ± 1.2% | not timed | not timed | 9732.58 ± 0.3% | | 1.00 | 0.72 | 1.46 |
| wild/url/search | 234965 | 460.12 ± 0.7% | not timed | not timed | 65.55 ± 0.4% | 2.20 ± 0.6% | not timed | not timed | 462.26 ± 0.9% | | 1.00 | 7.02 | 209.59 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 5.3% | not timed | not timed | 0.01 ± 1.3% | 0.01 ± 30.7% | not timed | not timed | 0.03 ± 10.5% | | 0.99 | 3.02 | 3.60 |
| dictionary/compile/english-15 | 1 | 0.34 ± 22.6% | not timed | not timed | 0.07 ± 1.4% | 0.10 ± 9.8% | not timed | not timed | 0.34 ± 1.5% | | 1.00 | 4.94 | 3.28 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 1.5% | not timed | not timed | 0.02 ± 1.1% | 35.22 ± 13.7% | not timed | not timed | 0.22 ± 3.6% | | 1.03 | 12.07 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.31 ± 2.3% | not timed | not timed | 11.55 ± 0.6% | 51.47 ± 18.6% | not timed | not timed | 46.29 ± 2.8% | | 1.00 | 4.01 | 0.90 |
| reported/i787-keywords/compile | 1 | 35.63 ± 4.5% | not timed | not timed | 2.12 ± 0.7% | 16.68 ± 36.1% | not timed | not timed | 35.86 ± 5.7% | | 0.99 | 16.81 | 2.14 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 368.03 ± 4.4% | not timed | not timed | 120.72 ± 0.2% | 570.74 ± 23.1% | not timed | not timed | 371.08 ± 5.3% | | 0.99 | 3.05 | 0.64 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 44.89 ± 1.6% | not timed | not timed | 4.07 ± 0.5% | 43.32 ± 5.5% | not timed | not timed | 45.42 ± 2.1% | | 0.99 | 11.03 | 1.04 |
| unicode/compile/one-letter | 53 | 6.53 ± 13.8% | not timed | not timed | 4.50 ± 0.3% | 65.38 ± 4.2% | not timed | not timed | 6.56 ± 13.0% | | 1.00 | 1.45 | 0.1000 |
| unicode/compile/fifty-letters | 1 | 1.01 ± 15.6% | not timed | not timed | 0.10 ± 0.7% | 65.81 ± 11.4% | not timed | not timed | 1.03 ± 11.7% | | 0.98 | 10.16 | 0.0153 |
| unicode/compile/fifty-letters-ascii | 1 | 224.67 ± 3.9% | not timed | not timed | 52.29 ± 0.1% | 177.60 ± 17.0% | not timed | not timed | 225.37 ± 4.1% | | 1.00 | 4.30 | 1.26 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 352.38 ± 10.8% | not timed | not timed | 47.67 ± 0.3% | 668.53 ± 28.4% | not timed | not timed | 355.69 ± 3.0% | | 0.99 | 7.39 | 0.53 |
| unicode/compile/match-every-line-ascii | 4 | 621.62 ± 8.2% | not timed | not timed | 144.64 ± 0.2% | 671.74 ± 29.0% | not timed | not timed | 628.13 ± 4.2% | | 0.99 | 4.30 | 0.93 |
| unicode/compile/negated-class-matches-codepoint | 1 | 309.68 ± 13.6% | not timed | not timed | 51.52 ± 0.5% | 1256.39 ± 29.8% | not timed | not timed | 312.80 ± 7.1% | | 0.99 | 6.01 | 0.25 |
| wild/bibleref/compile | 3 | 5.73 ± 3.7% | not timed | not timed | 1.92 ± 0.8% | 31.05 ± 7.3% | not timed | not timed | 5.79 ± 2.9% | | 0.99 | 2.98 | 0.18 |
| wild/url/compile | 1 | 0.47 ± 13.7% | not timed | not timed | 0.14 ± 0.8% | 0.46 ± 14.0% | not timed | not timed | 0.55 ± 16.7% | | 0.87 | 3.30 | 1.03 |

