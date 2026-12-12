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
| literal: a word | 217 | 19134.35 ± 3.1% | 10593.95 ± 0.7% | 28.77 ± 0.4% | 17659.64 ± 4.1% | 9132.92 ± 6.8% | 17.30 ± 0.5% | 86.01 ± 0.1% | 18839.75 ± 2.4% | 1.81 | 1.02 | 1.08 | 2.10 |
| literal: a word that is not there | 0 | 21127.10 ± 4.3% | 9725.38 ± 0.5% | 28.77 ± 0.6% | 19246.45 ± 6.4% | 28223.65 ± 4.4% | 17.06 ± 0.2% | 82.05 ± 0.3% | 20932.57 ± 2.1% | 2.17 | 1.01 | 1.10 | 0.75 |
| literal: one of four words | 661 | 6423.11 ± 0.3% | 1773.73 ± 0.1% | 15.50 ± 0.4% | 3934.84 ± 0.3% | 21.80 ± 0.1% | 5.43 ± 0.1% | 6.74 ± 0.2% | 6430.53 ± 0.3% | 3.62 | 1.00 | 1.63 | 294.67 |
| literal: a word in any case | 217 | 14109.95 ± 0.5% | 1904.80 ± 0.1% | 21.62 ± 0.5% | 3960.72 ± 0.3% | 37.84 ± 1.1% | refused | differs | 14132.85 ± 0.9% | 7.41 | 1.00 | 3.56 | 372.84 |
| literal: an href attribute | 33 | 15599.53 ± 0.8% | 610.32 ± 0.3% | 26.67 ± 0.1% | 16783.18 ± 1.7% | 2244.11 ± 0.6% | 13.04 ± 0.1% | 75.34 ± 0.4% | 15558.70 ± 0.8% | 25.56 | 1.00 | 0.93 | 6.95 |
| literal: a word, second text | 123 | 19497.02 ± 2.2% | 4522.54 ± 0.3% | 28.17 ± 0.2% | 18109.96 ± 2.8% | 7634.71 ± 4.1% | 20.01 ± 0.4% | 69.62 ± 0.2% | 19256.91 ± 2.5% | 4.31 | 1.01 | 1.08 | 2.55 |
| class: two capitalized words | 1331 | 1153.49 ± 0.4% | 601.31 ± 0.4% | 26.80 ± 0.5% | 584.59 ± 0.2% | 40.31 ± 2.2% | 14.68 ± 0.3% | 68.43 ± 0.6% | 1152.79 ± 0.2% | 1.92 | 1.00 | 1.97 | 28.62 |
| class: a word that ends in ing | 3399 | 574.52 ± 0.2% | 574.77 ± 0.4% | 18.46 ± 0.2% | 547.35 ± 0.0% | 29.54 ± 5.6% | 8.19 ± 0.2% | 18.19 ± 0.3% | 576.07 ± 0.7% | 1.00 | 1.00 | 1.05 | 19.45 |
| class: a word in capitals | 2332 | 1526.03 ± 0.6% | 606.06 ± 0.3% | 28.17 ± 0.4% | 571.85 ± 0.1% | 43.42 ± 2.8% | 17.14 ± 0.2% | 83.18 ± 0.5% | 1530.58 ± 0.4% | 2.52 | 1.00 | 2.67 | 35.14 |
| class: a number | 8288 | 2577.38 ± 0.4% | 848.43 ± 0.1% | 27.88 ± 0.2% | 1722.52 ± 0.3% | 40.99 ± 16.2% | 0.54 ± 0.7% | 56.62 ± 1.4% | 2590.14 ± 0.6% | 3.04 | 1.00 | 1.50 | 62.89 |
| class: two capitalized words, second text | 5359 | 521.50 ± 0.5% | 527.81 ± 0.3% | 24.31 ± 0.1% | 484.92 ± 0.1% | 35.20 ± 10.4% | 17.02 ± 0.3% | 63.68 ± 0.4% | 520.45 ± 0.4% | 0.99 | 1.00 | 1.08 | 14.81 |
| other: a word between two words | 6104 | 779.58 ± 0.3% | 598.47 ± 0.3% | 24.31 ± 0.2% | 732.07 ± 0.2% | 109.03 ± 13.7% | 11.16 ± 0.2% | 69.53 ± 0.2% | 784.16 ± 0.3% | 1.30 | 0.99 | 1.06 | 7.15 |
| other: a number before a unit, second text | 1481 | 6141.13 ± 0.5% | 1129.18 ± 0.3% | 27.06 ± 0.2% | 5636.24 ± 0.8% | 40.64 ± 0.2% | 18.05 ± 0.2% | 66.88 ± 0.3% | 6136.95 ± 0.8% | 5.44 | 1.00 | 1.09 | 151.13 |
| other: a heading's start tag | 110 | 14025.65 ± 1.6% | 743.76 ± 0.3% | 27.87 ± 0.2% | 1707.45 ± 0.5% | 1580.86 ± 2.4% | 16.05 ± 0.3% | 88.32 ± 0.4% | 14123.12 ± 1.7% | 18.86 | 0.99 | 8.21 | 8.87 |
| other: a whole word | 217 | 15838.81 ± 0.9% | 602.84 ± 0.4% | 28.85 ± 0.5% | 14224.96 ± 3.0% | 49.38 ± 0.3% | 13.15 ± 0.1% | 55.92 ± 0.2% | 15779.47 ± 1.7% | 26.27 | 1.00 | 1.11 | 320.74 |
| other: a line's first word, second text | 3716 | 2575.51 ± 0.9% | 591.43 ± 0.3% | 30.29 ± 0.2% | 1717.51 ± 0.7% | 62.27 ± 4.6% | refused | refused | 2584.12 ± 0.8% | 4.35 | 1.00 | 1.50 | 41.36 |
| other: fourteen octets before an x | 87 | 21896.53 ± 1.0% | 231.93 ± 0.5% | 7.55 ± 0.1% | 4002.08 ± 1.2% | 10.64 ± 0.2% | differs | 17.61 ± 0.0% | 21799.22 ± 8.8% | 94.41 | 1.00 | 5.47 | 2057.78 |
| other: a Greek word | 21815 | 528.24 ± 0.4% | 422.45 ± 0.3% | 38.56 ± 0.1% | 289.40 ± 0.3% | 44.25 ± 10.8% | differs | refused | 530.97 ± 0.9% | 1.25 | 0.99 | 1.83 | 11.94 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.66 ± 0.3% | 29.63 ± 0.1% | 1.00 ± 0.1% | 19.72 ± 0.5% | 2.78 ± 1.0% | differs | 4.00 ± 0.3% | 29.63 ± 0.2% | 1.00 | 1.00 | 1.50 | 10.69 |
| a UUID | 32895 | 24.41 ± 0.1% | 24.24 ± 0.3% | 0.83 ± 0.1% | 15.09 ± 0.6% | 3.10 ± 0.3% | 0.73 ± 0.4% | 3.62 ± 0.4% | 24.25 ± 0.1% | 1.01 | 1.01 | 1.62 | 7.86 |
| an IPv4 address | 33176 | 38.93 ± 0.3% | 38.52 ± 0.4% | 2.27 ± 0.1% | 29.17 ± 0.5% | 6.64 ± 0.1% | differs | 4.13 ± 0.1% | 38.91 ± 0.4% | 1.01 | 1.00 | 1.33 | 5.87 |
| a date and time | 32954 | 34.42 ± 0.2% | 34.21 ± 0.2% | 1.59 ± 0.3% | 21.53 ± 0.5% | 7.03 ± 0.2% | 1.25 ± 0.1% | 7.13 ± 0.8% | 34.19 ± 0.4% | 1.01 | 1.01 | 1.60 | 4.90 |
| a field path | 32606 | 33.01 ± 0.1% | 33.05 ± 0.1% | 1.14 ± 0.1% | 23.28 ± 0.5% | 3.49 ± 0.7% | differs | 2.89 ± 0.1% | 33.05 ± 0.2% | 1.00 | 1.00 | 1.42 | 9.45 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.04 ± 0.2% | 11.01 ± 0.3% | 11.04 ± 0.3% | 11.67 ± 0.0% | 4.97 ± 1.2% | 0.94 ± 0.7% | none | 11.00 ± 0.4% | 1.00 | 1.00 | 0.95 | 2.22 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 229.40 ± 0.1% | 229.35 ± 0.2% | 271.60 ± 0.3% | 86.60 ± 0.7% | 217.28 ± 4.3% | 480.38 ± 0.5% | 3772.18 ± 0.6% | 229.69 ± 0.3% | 1.00 | 1.00 | 2.65 | 1.06 |
| a UUID | 62 | 158.63 ± 0.5% | 158.56 ± 0.5% | 177.57 ± 0.3% | 45.95 ± 0.6% | 98.64 ± 0.8% | 187.37 ± 2.2% | 4505.57 ± 1.4% | 158.64 ± 0.4% | 1.00 | 1.00 | 3.45 | 1.61 |
| an IPv4 address | 29 | 414.93 ± 0.9% | 415.67 ± 0.5% | 577.61 ± 0.8% | 79.27 ± 0.6% | 129.96 ± 1.1% | 306.08 ± 1.7% | 7668.27 ± 0.2% | 415.38 ± 0.6% | 1.00 | 1.00 | 5.23 | 3.19 |
| a date and time | 56 | 284.57 ± 0.2% | 284.39 ± 0.5% | 350.50 ± 0.4% | 72.99 ± 0.2% | 136.08 ± 1.0% | 324.46 ± 3.2% | 4961.68 ± 0.7% | 284.49 ± 0.6% | 1.00 | 1.00 | 3.90 | 2.09 |
| a field path | 39 | 234.34 ± 0.3% | 234.38 ± 0.3% | 278.44 ± 0.4% | 79.29 ± 1.4% | 202.77 ± 1.0% | 491.66 ± 1.9% | 4851.94 ± 0.1% | 234.29 ± 0.5% | 1.00 | 1.00 | 2.96 | 1.16 |
| literal: a word | 7 | 569.54 ± 0.3% | 613.94 ± 0.5% | 1043.58 ± 0.3% | 496.26 ± 0.2% | 627.25 ± 1.6% | 939.09 ± 0.6% | 30919.23 ± 0.1% | 570.15 ± 0.4% | 0.93 | 1.00 | 1.15 | 0.91 |
| literal: a word that is not there | 8 | 541.73 ± 0.6% | 583.50 ± 0.8% | 970.43 ± 0.5% | 455.83 ± 0.3% | 602.09 ± 1.9% | 885.48 ± 0.8% | 29274.34 ± 0.2% | 541.32 ± 0.3% | 0.93 | 1.00 | 1.19 | 0.90 |
| literal: one of four words | 26 | 231.95 ± 0.7% | 352.49 ± 0.7% | 461.77 ± 0.8% | 50.87 ± 0.6% | 242.27 ± 1.9% | 365.02 ± 0.7% | 15691.09 ± 0.2% | 232.65 ± 0.7% | 0.66 | 1.00 | 4.56 | 0.96 |
| literal: a word in any case | 11 | 430.42 ± 0.4% | 458.85 ± 0.2% | 664.00 ± 0.3% | 15.68 ± 0.3% | 645.74 ± 2.9% | refused | 23660.79 ± 0.4% | 430.52 ± 0.3% | 0.94 | 1.00 | 27.44 | 0.67 |
| literal: an href attribute | 12 | 301.46 ± 0.4% | 310.36 ± 0.4% | 392.94 ± 0.3% | 45.60 ± 1.2% | 496.24 ± 1.7% | 780.14 ± 0.6% | 22001.71 ± 0.2% | 301.40 ± 0.3% | 0.97 | 1.00 | 6.61 | 0.61 |
| literal: a word, second text | 10 | 494.83 ± 0.4% | 540.37 ± 0.4% | 858.39 ± 0.1% | 414.49 ± 1.6% | 533.15 ± 1.6% | 808.01 ± 0.7% | 27440.46 ± 0.1% | 495.57 ± 0.4% | 0.92 | 1.00 | 1.19 | 0.93 |
| class: two capitalized words | 23 | 434.70 ± 0.3% | 461.64 ± 0.3% | 669.21 ± 0.2% | 101.54 ± 0.5% | 499.30 ± 1.7% | 744.28 ± 0.7% | 6369.12 ± 0.1% | 435.25 ± 0.2% | 0.94 | 1.00 | 4.28 | 0.87 |
| class: a word that ends in ing | 9 | 539.00 ± 0.4% | 597.17 ± 0.3% | 1020.34 ± 0.1% | 133.02 ± 0.4% | 752.11 ± 1.5% | 1107.99 ± 0.7% | 15916.21 ± 0.1% | 538.83 ± 0.3% | 0.90 | 1.00 | 4.05 | 0.72 |
| class: a word in capitals | 16 | 507.53 ± 0.3% | 543.97 ± 0.1% | 877.50 ± 0.1% | 135.23 ± 0.7% | 744.60 ± 0.7% | 1014.26 ± 2.4% | 8377.16 ± 0.1% | 507.23 ± 0.3% | 0.93 | 1.00 | 3.75 | 0.68 |
| class: a number | 6 | 640.69 ± 0.4% | 700.73 ± 0.3% | 1342.54 ± 0.1% | 41.86 ± 1.4% | 1383.03 ± 1.0% | 1837.52 ± 0.5% | 22869.66 ± 0.2% | 640.94 ± 0.2% | 0.91 | 1.00 | 15.31 | 0.46 |
| class: two capitalized words, second text | 23 | 434.82 ± 0.4% | 461.42 ± 0.4% | 669.51 ± 0.3% | 101.82 ± 1.4% | 498.31 ± 2.4% | 734.91 ± 0.8% | 6370.12 ± 0.1% | 435.53 ± 0.4% | 0.94 | 1.00 | 4.27 | 0.87 |
| other: a word between two words | 13 | 491.87 ± 0.4% | 509.69 ± 0.4% | 774.76 ± 0.4% | 133.09 ± 0.4% | 500.61 ± 1.5% | 801.05 ± 2.5% | 14775.89 ± 0.1% | 491.85 ± 0.2% | 0.97 | 1.00 | 3.70 | 0.98 |
| other: a number before a unit, second text | 15 | 400.34 ± 0.2% | 437.79 ± 0.2% | 631.31 ± 0.3% | 39.26 ± 0.6% | 630.29 ± 1.0% | 879.82 ± 0.4% | 15409.94 ± 0.4% | 400.42 ± 0.3% | 0.91 | 1.00 | 10.20 | 0.64 |
| other: a heading's start tag | 13 | 320.46 ± 0.3% | 325.12 ± 0.6% | 417.98 ± 0.5% | 43.93 ± 0.4% | 623.95 ± 0.8% | 865.35 ± 0.9% | 18446.57 ± 0.1% | 320.53 ± 0.3% | 0.99 | 1.00 | 7.30 | 0.51 |
| other: a whole word | 11 | 515.03 ± 0.3% | 547.03 ± 0.3% | 863.67 ± 0.5% | 118.29 ± 0.6% | 564.18 ± 1.8% | 828.17 ± 0.3% | 26828.79 ± 0.1% | 515.85 ± 0.2% | 0.94 | 1.00 | 4.35 | 0.91 |
| other: a line's first word, second text | 17 | 504.48 ± 0.1% | 536.83 ± 0.7% | 849.57 ± 0.1% | 129.33 ± 0.2% | 704.35 ± 1.0% | refused | refused | 505.05 ± 0.6% | 0.94 | 1.00 | 3.90 | 0.72 |
| other: fourteen octets before an x | 16 | 102.28 ± 0.3% | 145.71 ± 0.5% | 164.42 ± 0.5% | 14.93 ± 0.3% | 450.69 ± 1.4% | 414.77 ± 0.8% | 12831.29 ± 0.3% | 102.36 ± 0.5% | 0.70 | 1.00 | 6.85 | 0.23 |
| other: a Greek word | 8 | 458.25 ± 0.2% | 599.74 ± 0.5% | 1051.34 ± 0.1% | 59.00 ± 0.3% | 1384.76 ± 1.6% | 1820.54 ± 0.1% | refused | 458.54 ± 0.1% | 0.76 | 1.00 | 7.77 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 16829.39 ± 1.4% | not timed | not timed | 15701.90 ± 1.0% | 1968.99 ± 18.3% | not timed | not timed | 16751.18 ± 0.8% | | 1.00 | 1.07 | 8.55 |
| 01-literal/sherlock-casei-en | 522 | 11735.23 ± 1.4% | not timed | not timed | 3582.50 ± 0.3% | 32.44 ± 0.3% | not timed | not timed | 11784.04 ± 0.9% | | 1.00 | 3.28 | 361.80 |
| 01-literal/sherlock-ru | 724 | 17908.22 ± 1.1% | not timed | not timed | 17095.90 ± 1.4% | 1559.29 ± 11.7% | not timed | not timed | 17948.00 ± 1.0% | | 1.00 | 1.05 | 11.48 |
| 01-literal/sherlock-casei-ru | 746 | 6145.26 ± 0.1% | not timed | not timed | 3324.08 ± 0.1% | 31.69 ± 0.1% | not timed | not timed | 6155.40 ± 0.1% | | 1.00 | 1.85 | 193.94 |
| 01-literal/sherlock-zh | 30 | 18205.56 ± 0.5% | not timed | not timed | 18408.83 ± 1.2% | 2788.78 ± 7.7% | not timed | not timed | 18258.05 ± 0.7% | | 1.00 | 0.99 | 6.53 |
| 02-literal-alternate/sherlock-en | 714 | 6095.49 ± 0.3% | not timed | not timed | 3930.81 ± 0.2% | 16.59 ± 0.1% | not timed | not timed | 6108.65 ± 0.5% | | 1.00 | 1.55 | 367.50 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1971.07 ± 1.8% | not timed | not timed | 697.18 ± 0.3% | 11.09 ± 0.1% | not timed | not timed | 1978.98 ± 1.0% | | 1.00 | 2.83 | 177.67 |
| 02-literal-alternate/sherlock-ru | 899 | 5554.26 ± 0.2% | not timed | not timed | 3244.17 ± 0.3% | 22.59 ± 0.1% | not timed | not timed | 5551.92 ± 0.1% | | 1.00 | 1.71 | 245.88 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2052.98 ± 0.8% | not timed | not timed | 1221.58 ± 0.7% | 9.12 ± 0.1% | not timed | not timed | 2048.56 ± 0.8% | | 1.00 | 1.68 | 225.13 |
| 02-literal-alternate/sherlock-zh | 207 | 7278.51 ± 0.5% | not timed | not timed | 4157.41 ± 0.2% | 31.46 ± 0.1% | not timed | not timed | 7291.05 ± 0.6% | | 1.00 | 1.75 | 231.35 |
| 03-date/ascii | 111817 | 132.41 ± 1.2% | not timed | not timed | 96.20 ± 0.1% | 0.20 ± 5.4% | not timed | not timed | 132.47 ± 0.5% | | 1.00 | 1.38 | 653.37 |
| 04-ruff-noqa/real | 84 | 441.07 ± 0.2% | not timed | not timed | 464.46 ± 0.1% | 19.52 ± 0.2% | not timed | not timed | 441.48 ± 0.2% | | 1.00 | 0.95 | 22.59 |
| 04-ruff-noqa/tweaked | 44 | 831.58 ± 0.2% | not timed | not timed | 459.32 ± 2.9% | 365.80 ± 0.4% | not timed | not timed | 829.96 ± 0.2% | | 1.00 | 1.81 | 2.27 |
| 05-lexer-veryl/single | 124800 | 5.19 ± 3.1% | not timed | not timed | 5.20 ± 0.2% | 0.21 ± 3.3% | not timed | not timed | 5.30 ± 0.6% | | 0.98 | 1.00 | 25.10 |
| 06-cloud-flare-redos/original | 107 | 444.45 ± 0.3% | not timed | not timed | 216.82 ± 0.1% | 24.88 ± 0.8% | not timed | not timed | 443.78 ± 7.0% | | 1.00 | 2.05 | 17.86 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.93 ± 3.0% | not timed | not timed | 227.83 ± 0.1% | 26.26 ± 5.2% | not timed | not timed | 444.63 ± 2.7% | | 1.01 | 1.96 | 17.02 |
| 06-cloud-flare-redos/simplified-long | 10000 | 626.53 ± 0.2% | not timed | not timed | 254.41 ± 0.1% | 28.74 ± 0.1% | not timed | not timed | 626.81 ± 0.2% | | 1.00 | 2.46 | 21.80 |
| 07-unicode-character-data/parse-line | 558784 | 230.80 ± 1.0% | not timed | not timed | 177.54 ± 0.2% | 42.77 ± 1.2% | not timed | not timed | 232.35 ± 0.4% | | 0.99 | 1.30 | 5.40 |
| 08-words/all-english | 56691 | 125.12 ± 0.4% | not timed | not timed | 82.70 ± 0.1% | 12.74 ± 9.9% | not timed | not timed | 125.21 ± 0.9% | | 1.00 | 1.51 | 9.82 |
| 08-words/long-english | 839 | 613.27 ± 0.5% | not timed | not timed | 595.47 ± 0.1% | 32.31 ± 1.1% | not timed | not timed | 615.45 ± 0.6% | | 1.00 | 1.03 | 18.98 |
| 09-aws-keys/full | 0 | 993.44 ± 0.1% | not timed | not timed | 474.69 ± 0.1% | 61.27 ± 3.4% | not timed | not timed | 992.96 ± 0.1% | | 1.00 | 2.09 | 16.21 |
| 09-aws-keys/quick | 0 | 958.87 ± 0.1% | not timed | not timed | 987.64 ± 0.2% | 423.26 ± 1.0% | not timed | not timed | 960.04 ± 0.2% | | 1.00 | 0.97 | 2.27 |
| 10-bounded-repeat/letters-en | 1833 | 578.60 ± 2.5% | not timed | not timed | 514.64 ± 0.6% | 19.48 ± 0.4% | not timed | not timed | 577.20 ± 2.0% | | 1.00 | 1.12 | 29.71 |
| 10-bounded-repeat/letters-ru | 3475 | 504.66 ± 0.9% | not timed | not timed | 478.20 ± 0.2% | 21.92 ± 9.5% | not timed | not timed | 504.72 ± 1.1% | | 1.00 | 1.06 | 23.02 |
| 10-bounded-repeat/context | 53 | 107.26 ± 1.9% | not timed | not timed | 65.04 ± 0.6% | 19.78 ± 0.2% | not timed | not timed | 107.26 ± 2.1% | | 1.00 | 1.65 | 5.42 |
| 10-bounded-repeat/capitals | 11 | 636.29 ± 8.2% | not timed | not timed | 616.05 ± 0.3% | 36.52 ± 0.2% | not timed | not timed | 638.82 ± 8.3% | | 1.00 | 1.03 | 17.42 |
| 11-unstructured-to-json/extract | 600 | 90.12 ± 1.0% | not timed | not timed | 76.62 ± 0.2% | 48.83 ± 0.4% | not timed | not timed | 90.14 ± 0.2% | | 1.00 | 1.18 | 1.85 |
| 12-dictionary/single | 1 | 560.15 ± 1.4% | not timed | not timed | 562.51 ± 0.0% | 0.40 ± 0.1% | not timed | not timed | 562.68 ± 2.1% | | 1.00 | 1.00 | 1383.43 |
| 14-quadratic/1x | 100 | 22.31 ± 1.2% | not timed | not timed | 10.00 ± 0.2% | 0.98 ± 3.5% | not timed | not timed | 22.30 ± 1.9% | | 1.00 | 2.23 | 22.87 |
| 14-quadratic/2x | 200 | 19.93 ± 1.0% | not timed | not timed | 5.56 ± 0.1% | 0.53 ± 1.7% | not timed | not timed | 19.89 ± 0.2% | | 1.00 | 3.59 | 37.56 |
| 14-quadratic/10x | 1000 | 12.41 ± 0.4% | not timed | not timed | 1.21 ± 0.2% | 0.12 ± 1.9% | not timed | not timed | 12.40 ± 0.5% | | 1.00 | 10.24 | 107.48 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.08 ± 1.1% | not timed | not timed | 0.34 ± 0.7% | 0.54 ± 6.1% | not timed | not timed | 1.09 ± 1.1% | | 1.00 | 3.20 | 2.00 |
| 04-ruff-noqa/compile-real | 1 | 103.82 ± 1.2% | not timed | not timed | 13.79 ± 0.6% | 140.02 ± 2.6% | not timed | not timed | 104.54 ± 0.5% | | 0.99 | 7.53 | 0.74 |
| 05-lexer-veryl/compile-single | 1 | 14.42 ± 0.3% | not timed | not timed | 2.50 ± 1.1% | 6.42 ± 2.5% | not timed | not timed | 14.43 ± 1.3% | | 1.00 | 5.78 | 2.25 |
| 07-unicode-character-data/compile | 1 | 115.63 ± 1.8% | not timed | not timed | 26.00 ± 0.2% | 36.22 ± 2.3% | not timed | not timed | 116.95 ± 1.2% | | 0.99 | 4.45 | 3.19 |
| 09-aws-keys/compile-full | 1 | 53.53 ± 1.1% | not timed | not timed | 8.16 ± 0.2% | 23.25 ± 1.1% | not timed | not timed | 53.59 ± 0.9% | | 1.00 | 6.56 | 2.30 |
| 09-aws-keys/compile-quick | 1 | 186.14 ± 1.4% | not timed | not timed | 47.15 ± 0.5% | 133.50 ± 2.3% | not timed | not timed | 186.89 ± 0.4% | | 1.00 | 3.95 | 1.39 |
| 10-bounded-repeat/compile-context | 1 | 62.71 ± 2.1% | not timed | not timed | 11.04 ± 0.3% | 15.86 ± 2.9% | not timed | not timed | 62.93 ± 0.6% | | 1.00 | 5.68 | 3.95 |
| 10-bounded-repeat/compile-capitals | 1 | 77.51 ± 0.9% | not timed | not timed | 8.04 ± 0.3% | 23.65 ± 1.8% | not timed | not timed | 77.67 ± 2.4% | | 1.00 | 9.64 | 3.28 |
| 11-unstructured-to-json/compile | 1 | 179.39 ± 0.6% | not timed | not timed | 41.05 ± 0.7% | 68.11 ± 2.9% | not timed | not timed | 180.23 ± 0.5% | | 1.00 | 4.37 | 2.63 |
| 12-dictionary/compile-single | 1 | 0.34 ± 0.5% | not timed | not timed | 0.07 ± 0.2% | 0.10 ± 7.3% | not timed | not timed | 0.34 ± 2.4% | | 1.00 | 4.90 | 3.52 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.42 ± 2.2% | not timed | not timed | 6.54 ± 0.1% | 0.59 ± 21.2% | not timed | not timed | 7.53 ± 0.4% | | 0.99 | 1.13 | 12.49 |
| dictionary/search/english-10 | 690 | 346.65 ± 13.0% | not timed | not timed | 165.10 ± 0.9% | 0.00 ± 0.3% | not timed | not timed | 419.43 ± 9.1% | | 0.83 | 2.10 | 133194.36 |
| dictionary/search/english-15 | 15 | 556.92 ± 1.5% | not timed | not timed | 559.05 ± 0.1% | 0.37 ± 0.2% | not timed | not timed | 558.97 ± 1.7% | | 1.00 | 1.00 | 1518.81 |
| folly/awyer-inn-busted | 1 | 21160.16 ± 0.1% | not timed | not timed | 143.17 ± 0.1% | 43.82 ± 0.2% | not timed | not timed | 21124.74 ± 0.0% | | 1.00 | 147.79 | 482.84 |
| folly/literal-never-match-rare | 0 | 21092.51 ± 0.9% | not timed | not timed | 19899.40 ± 0.5% | 40833.15 ± 0.4% | not timed | not timed | 21106.05 ± 0.2% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12787.90 ± 3.3% | not timed | not timed | 19816.18 ± 0.2% | 2183.80 ± 0.9% | not timed | not timed | 12777.33 ± 2.9% | | 1.00 | 0.65 | 5.86 |
| folly/literal-never-match-tricksy | 1 | 8915.76 ± 0.2% | not timed | not timed | 4406.18 ± 0.2% | 2808.29 ± 3.4% | not timed | not timed | 8920.03 ± 0.1% | | 1.00 | 2.02 | 3.17 |
| grep/every-line | 239963 | 1305.01 ± 0.4% | not timed | not timed | 960.69 ± 0.2% | 384.71 ± 17.3% | not timed | not timed | 1313.05 ± 0.6% | | 0.99 | 1.36 | 3.39 |
| grep/long-words-ascii | 5073 | 527.62 ± 0.2% | not timed | not timed | 468.96 ± 0.2% | 46.15 ± 7.5% | not timed | not timed | 527.88 ± 0.4% | | 1.00 | 1.13 | 11.43 |
| imported/leipzig/twain | 811 | 18904.70 ± 2.8% | not timed | not timed | 19530.92 ± 1.3% | 11924.57 ± 10.2% | not timed | not timed | 18977.37 ± 1.3% | | 1.00 | 0.97 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9647.61 ± 1.8% | not timed | not timed | 4244.96 ± 0.2% | 37.64 ± 0.7% | not timed | not timed | 9755.15 ± 1.9% | | 0.99 | 2.27 | 256.31 |
| imported/leipzig/shing | 1540 | 14264.69 ± 3.1% | not timed | not timed | 13451.85 ± 0.9% | 34.01 ± 0.1% | not timed | not timed | 14681.43 ± 4.2% | | 0.97 | 1.06 | 419.38 |
| imported/leipzig/huck-saw | 262 | 8285.25 ± 2.9% | not timed | not timed | 5587.58 ± 0.1% | 31.63 ± 0.2% | not timed | not timed | 8449.49 ± 2.9% | | 0.98 | 1.48 | 261.95 |
| imported/leipzig/word-ending-nn | 262 | 601.76 ± 0.5% | not timed | not timed | 616.27 ± 0.3% | 24.80 ± 0.2% | not timed | not timed | 602.58 ± 0.3% | | 1.00 | 0.98 | 24.27 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10187.50 ± 1.1% | not timed | not timed | 4508.48 ± 0.3% | 11.48 ± 0.1% | not timed | not timed | 10228.06 ± 0.4% | | 1.00 | 2.26 | 887.45 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7807.76 ± 1.8% | not timed | not timed | 5473.25 ± 0.2% | 16.84 ± 0.0% | not timed | not timed | 7937.15 ± 2.1% | | 0.98 | 1.43 | 463.76 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4184.92 ± 0.8% | not timed | not timed | 416.88 ± 1.0% | 11.10 ± 0.0% | not timed | not timed | 4197.78 ± 0.9% | | 1.00 | 10.04 | 377.17 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7316.07 ± 2.7% | not timed | not timed | 614.52 ± 0.1% | 11.09 ± 0.0% | not timed | not timed | 7491.51 ± 2.4% | | 0.98 | 11.91 | 659.51 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7179.52 ± 3.0% | not timed | not timed | 614.65 ± 0.1% | 9.73 ± 0.1% | not timed | not timed | 7350.55 ± 3.1% | | 0.98 | 11.68 | 737.85 |
| imported/leipzig/tom-river | 2 | 6503.83 ± 1.6% | not timed | not timed | 5138.09 ± 0.1% | 30.94 ± 0.1% | not timed | not timed | 6607.31 ± 2.1% | | 0.98 | 1.27 | 210.18 |
| imported/leipzig/ing | 78424 | 601.09 ± 0.8% | not timed | not timed | 570.85 ± 0.1% | 28.08 ± 3.4% | not timed | not timed | 601.87 ± 1.0% | | 1.00 | 1.05 | 21.41 |
| imported/leipzig/ing-whitespace | 55248 | 1921.18 ± 1.5% | not timed | not timed | 2084.68 ± 0.4% | 20.49 ± 2.9% | not timed | not timed | 1928.39 ± 0.6% | | 1.00 | 0.92 | 93.78 |
| imported/leipzig/awyer-inn | 209 | 6335.25 ± 1.2% | not timed | not timed | 4275.24 ± 0.1% | 22.71 ± 0.1% | not timed | not timed | 6387.54 ± 0.7% | | 0.99 | 1.48 | 278.99 |
| imported/leipzig/quotes-bounded | 8886 | 2390.88 ± 0.8% | not timed | not timed | 3025.93 ± 0.3% | 38.08 ± 0.3% | not timed | not timed | 2407.44 ± 1.0% | | 0.99 | 0.79 | 62.78 |
| imported/leipzig/non-ascii-alternate | 2 | 12840.02 ± 2.0% | not timed | not timed | 5651.44 ± 0.2% | 50.88 ± 0.1% | not timed | not timed | 13054.71 ± 2.2% | | 0.98 | 2.27 | 252.34 |
| imported/leipzig/math-symbols | 69 | 1979.06 ± 0.6% | not timed | not timed | 614.13 ± 0.1% | 36.45 ± 0.3% | not timed | not timed | 1979.80 ± 1.0% | | 1.00 | 3.22 | 54.30 |
| imported/leipzig/bounded-strings-ending-z | 0 | 574.82 ± 0.2% | not timed | not timed | 614.50 ± 0.3% | 22.54 ± 0.1% | not timed | not timed | 573.99 ± 0.4% | | 1.00 | 0.94 | 25.50 |
| imported/lh3lh3-reb/uri | 17549 | 914.41 ± 0.1% | not timed | not timed | 1079.18 ± 0.1% | 27.89 ± 2.4% | not timed | not timed | 915.09 ± 0.2% | | 1.00 | 0.85 | 32.79 |
| imported/lh3lh3-reb/email | 15057 | 1325.47 ± 0.1% | not timed | not timed | 1169.16 ± 0.2% | 30.94 ± 2.3% | not timed | not timed | 1327.32 ± 0.2% | | 1.00 | 1.13 | 42.83 |
| imported/lh3lh3-reb/date | 668 | 1104.37 ± 0.2% | not timed | not timed | 1041.80 ± 0.2% | 51.30 ± 3.8% | not timed | not timed | 1105.78 ± 0.3% | | 1.00 | 1.06 | 21.53 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 660.14 ± 0.2% | not timed | not timed | 423.93 ± 0.1% | 15.77 ± 1.2% | not timed | not timed | 658.76 ± 0.1% | | 1.00 | 1.56 | 41.85 |
| imported/mariomka/email | 92 | 23411.38 ± 1.2% | not timed | not timed | 29176.81 ± 1.1% | 32.80 ± 0.2% | not timed | not timed | 23332.71 ± 1.4% | | 1.00 | 0.80 | 713.74 |
| imported/mariomka/uri | 5301 | 5555.16 ± 0.7% | not timed | not timed | 6056.86 ± 0.3% | 32.67 ± 0.4% | not timed | not timed | 5594.00 ± 0.7% | | 0.99 | 0.92 | 170.03 |
| imported/mariomka/ip | 5 | 2560.14 ± 2.6% | not timed | not timed | 2941.48 ± 0.1% | 21.05 ± 0.2% | not timed | not timed | 2558.10 ± 3.2% | | 1.00 | 0.87 | 121.61 |
| imported/rsc/no-exponential | 0 | 609.71 ± 0.1% | not timed | not timed | 320.89 ± 0.1% | 23.81 ± 0.4% | not timed | not timed | 608.88 ± 0.1% | | 1.00 | 1.90 | 25.60 |
| imported/rsc/literal | 1 | 2366.25 ± 2.1% | not timed | not timed | 1612.52 ± 2.5% | 187.40 ± 17.5% | not timed | not timed | 2373.86 ± 6.3% | | 1.00 | 1.47 | 12.63 |
| imported/rsc/not-literal | 2 | 879.98 ± 0.2% | not timed | not timed | 719.59 ± 0.2% | 46.11 ± 3.1% | not timed | not timed | 879.26 ± 9.9% | | 1.00 | 1.22 | 19.08 |
| imported/rsc/match-class | 1 | 1723.97 ± 0.1% | not timed | not timed | 1662.87 ± 0.2% | 58.25 ± 13.9% | not timed | not timed | 1725.94 ± 3.2% | | 1.00 | 1.04 | 29.59 |
| imported/rsc/match-class-in-range | 1 | 1724.64 ± 0.3% | not timed | not timed | 2371.87 ± 1.0% | 59.99 ± 6.9% | not timed | not timed | 1727.68 ± 3.2% | | 1.00 | 0.73 | 28.75 |
| imported/rsc/match-class-unicode | 1 | 552.65 ± 0.4% | not timed | not timed | 508.94 ± 0.1% | 72.56 ± 0.3% | not timed | not timed | 552.20 ± 2.6% | | 1.00 | 1.09 | 7.62 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1439.93 ± 0.2% | not timed | not timed | 942.44 ± 0.1% | 227.96 ± 0.8% | not timed | not timed | 1440.89 ± 0.1% | | 1.00 | 1.53 | 6.32 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21555.07 ± 0.2% | not timed | not timed | 14193.27 ± 0.1% | 3423.67 ± 0.5% | not timed | not timed | 21609.73 ± 0.2% | | 1.00 | 1.52 | 6.30 |
| imported/rsc/anchored-literal-short-match | 4 | 714.60 ± 2.4% | not timed | not timed | 488.06 ± 0.5% | 83.07 ± 7.0% | not timed | not timed | 717.26 ± 6.2% | | 1.00 | 1.46 | 8.60 |
| imported/rsc/anchored-literal-long-match | 4 | 10614.32 ± 2.6% | not timed | not timed | 7240.68 ± 0.2% | 1247.60 ± 12.1% | not timed | not timed | 10766.93 ± 3.5% | | 0.99 | 1.47 | 8.51 |
| imported/rsc/one-pass-short | 17 | 421.49 ± 1.4% | not timed | not timed | 213.60 ± 0.1% | 31.12 ± 10.1% | not timed | not timed | 429.14 ± 6.5% | | 0.98 | 1.97 | 13.54 |
| imported/rsc/one-pass-short-not | 17 | 279.80 ± 7.2% | not timed | not timed | 224.76 ± 0.1% | 30.47 ± 8.9% | not timed | not timed | 279.53 ± 2.5% | | 1.00 | 1.24 | 9.18 |
| imported/rsc/one-pass-long-prefix | 26 | 382.10 ± 8.3% | not timed | not timed | 283.42 ± 0.4% | 96.60 ± 13.8% | not timed | not timed | 388.09 ± 1.4% | | 0.98 | 1.35 | 3.96 |
| imported/rsc/one-pass-long-prefix-not | 26 | 386.62 ± 2.1% | not timed | not timed | 279.57 ± 0.1% | 70.11 ± 21.8% | not timed | not timed | 389.72 ± 8.3% | | 0.99 | 1.38 | 5.51 |
| imported/rsc/long-needle1 | 31 | 21874.84 ± 0.3% | not timed | not timed | 20097.37 ± 0.1% | 3.76 ± 0.0% | not timed | not timed | 21871.78 ± 0.1% | | 1.00 | 1.09 | 5812.28 |
| imported/rsc/long-needle2 | 31 | 22034.79 ± 0.1% | not timed | not timed | 216.10 ± 0.2% | 3.77 ± 0.1% | not timed | not timed | 22032.13 ± 0.1% | | 1.00 | 101.96 | 5849.85 |
| imported/rsc/easy0-32 | 26 | 1410.67 ± 0.2% | not timed | not timed | 1559.22 ± 4.8% | 148.02 ± 17.3% | not timed | not timed | 1393.68 ± 1.8% | | 1.01 | 0.90 | 9.53 |
| imported/rsc/easy0-1k | 26 | 12820.85 ± 0.2% | not timed | not timed | 12484.92 ± 0.6% | 2307.07 ± 15.4% | not timed | not timed | 12818.07 ± 2.0% | | 1.00 | 1.03 | 5.56 |
| imported/rsc/easy0-32k | 26 | 22594.69 ± 1.8% | not timed | not timed | 20409.93 ± 0.2% | 18666.78 ± 17.0% | not timed | not timed | 22669.57 ± 0.1% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 20320.70 ± 5.1% | not timed | not timed | 18897.90 ± 2.1% | 34542.52 ± 10.1% | not timed | not timed | 20460.67 ± 2.5% | | 0.99 | 1.08 | 0.59 |
| imported/rsc/easy1-32 | 19 | 803.94 ± 2.2% | not timed | not timed | 626.57 ± 0.2% | 138.51 ± 17.1% | not timed | not timed | 804.84 ± 9.1% | | 1.00 | 1.28 | 5.80 |
| imported/rsc/easy1-1k | 19 | 16523.32 ± 2.6% | not timed | not timed | 12680.21 ± 0.1% | 2471.99 ± 16.5% | not timed | not timed | 16485.85 ± 0.1% | | 1.00 | 1.30 | 6.68 |
| imported/rsc/easy1-32k | 19 | 517958.87 ± 0.1% | not timed | not timed | 410901.57 ± 0.2% | 20461.61 ± 0.5% | not timed | not timed | 517451.30 ± 0.1% | | 1.00 | 1.26 | 25.31 |
| imported/rsc/easy1-1mb | 19 | 16618906.49 ± 0.1% | not timed | not timed | 12902965.50 ± 0.1% | 39034.33 ± 1.9% | not timed | not timed | 16588780.30 ± 0.3% | | 1.00 | 1.29 | 425.75 |
| imported/rsc/medium-32 | 27 | 775.43 ± 1.9% | not timed | not timed | 632.17 ± 0.2% | 69.89 ± 12.3% | not timed | not timed | 773.50 ± 0.3% | | 1.00 | 1.23 | 11.10 |
| imported/rsc/medium-1k | 27 | 13819.65 ± 0.5% | not timed | not timed | 11232.73 ± 0.3% | 72.19 ± 0.1% | not timed | not timed | 13732.59 ± 0.1% | | 1.01 | 1.23 | 191.42 |
| imported/rsc/medium-32k | 27 | 428757.94 ± 0.2% | not timed | not timed | 349826.99 ± 0.1% | 48.77 ± 0.1% | not timed | not timed | 429082.72 ± 0.2% | | 1.00 | 1.23 | 8790.58 |
| imported/rsc/medium-1mb | 27 | 13863189.23 ± 0.3% | not timed | not timed | 11101188.67 ± 0.5% | 48.79 ± 0.3% | not timed | not timed | 13853215.75 ± 0.2% | | 1.00 | 1.25 | 284139.88 |
| imported/rsc/hard-32 | 58 | 421.41 ± 0.1% | not timed | not timed | 368.41 ± 0.1% | 49.59 ± 9.8% | not timed | not timed | 419.47 ± 0.4% | | 1.00 | 1.14 | 8.50 |
| imported/rsc/hard-1k | 27 | 13513.95 ± 0.6% | not timed | not timed | 11588.94 ± 0.2% | 40.73 ± 0.2% | not timed | not timed | 13466.90 ± 0.4% | | 1.00 | 1.17 | 331.80 |
| imported/rsc/hard-32k | 27 | 423740.59 ± 0.3% | not timed | not timed | 360619.59 ± 0.1% | 29.36 ± 0.1% | not timed | not timed | 422040.61 ± 0.6% | | 1.00 | 1.18 | 14434.90 |
| imported/rsc/hard-1mb | 51 | 8434916.22 ± 0.1% | not timed | not timed | 7272658.44 ± 0.1% | 29.38 ± 0.1% | not timed | not timed | 8375798.32 ± 0.2% | | 1.01 | 1.16 | 287122.31 |
| imported/rsc/reallyhard0-32 | 58 | 267.43 ± 0.3% | not timed | not timed | 224.26 ± 0.1% | 49.40 ± 7.0% | not timed | not timed | 267.23 ± 3.3% | | 1.00 | 1.19 | 5.41 |
| imported/rsc/reallyhard0-1k | 27 | 584.85 ± 0.5% | not timed | not timed | 582.46 ± 0.2% | 40.58 ± 0.1% | not timed | not timed | 583.02 ± 0.1% | | 1.00 | 1.00 | 14.41 |
| imported/rsc/reallyhard0-32k | 27 | 604.70 ± 0.5% | not timed | not timed | 617.20 ± 0.1% | 29.32 ± 0.2% | not timed | not timed | 600.68 ± 0.4% | | 1.01 | 0.98 | 20.62 |
| imported/rsc/reallyhard0-1mb | 51 | 574.52 ± 0.2% | not timed | not timed | 615.32 ± 0.1% | 29.33 ± 0.1% | not timed | not timed | 569.58 ± 0.4% | | 1.01 | 0.93 | 19.59 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.87 ± 2.0% | not timed | not timed | 196.02 ± 0.1% | 60.70 ± 15.1% | not timed | not timed | 291.58 ± 3.9% | | 1.00 | 1.49 | 4.81 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6904.60 ± 0.1% | not timed | not timed | 5935.32 ± 0.1% | 34.39 ± 0.1% | not timed | not timed | 6921.75 ± 0.1% | | 1.00 | 1.16 | 200.75 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21675.87 ± 0.1% | not timed | not timed | 19222.23 ± 0.1% | 24.48 ± 4.8% | not timed | not timed | 21727.09 ± 0.1% | | 1.00 | 1.13 | 885.60 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 20724.85 ± 1.4% | not timed | not timed | 19141.23 ± 0.6% | 24.03 ± 2.1% | not timed | not timed | 20740.24 ± 2.1% | | 1.00 | 1.08 | 862.48 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.66 ± 1.8% | not timed | not timed | 211.72 ± 0.5% | 60.41 ± 10.6% | not timed | not timed | 284.59 ± 1.8% | | 1.00 | 1.34 | 4.71 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5872.32 ± 0.1% | not timed | not timed | 6207.36 ± 0.1% | 34.14 ± 1.5% | not timed | not timed | 5877.02 ± 0.0% | | 1.00 | 0.95 | 171.98 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21048.44 ± 0.1% | not timed | not timed | 19328.22 ± 0.2% | 24.46 ± 3.3% | not timed | not timed | 21054.69 ± 0.1% | | 1.00 | 1.09 | 860.35 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20901.52 ± 1.6% | not timed | not timed | 19094.88 ± 1.9% | 24.60 ± 2.8% | not timed | not timed | 20882.53 ± 0.9% | | 1.00 | 1.09 | 849.64 |
| imported/sherlock/name-sherlock | 776 | 19659.95 ± 2.5% | not timed | not timed | 18560.15 ± 0.5% | 8857.29 ± 22.6% | not timed | not timed | 19656.75 ± 2.5% | | 1.00 | 1.06 | 2.22 |
| imported/sherlock/name-holmes | 2766 | 14361.38 ± 4.8% | not timed | not timed | 15530.09 ± 0.2% | 3161.43 ± 6.4% | not timed | not timed | 14642.08 ± 5.2% | | 0.98 | 0.92 | 4.54 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19700.91 ± 5.6% | not timed | not timed | 18604.46 ± 0.1% | 7992.77 ± 35.4% | not timed | not timed | 19656.81 ± 0.2% | | 1.00 | 1.06 | 2.46 |
| imported/sherlock/name-sherlock-casei | 816 | 15359.77 ± 0.1% | not timed | not timed | 3995.36 ± 0.3% | 32.53 ± 0.1% | not timed | not timed | 15359.99 ± 0.3% | | 1.00 | 3.84 | 472.15 |
| imported/sherlock/name-holmes-casei | 2802 | 9241.71 ± 5.4% | not timed | not timed | 3302.77 ± 0.2% | 37.54 ± 0.9% | not timed | not timed | 9278.42 ± 1.2% | | 1.00 | 2.80 | 246.19 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12204.38 ± 0.5% | not timed | not timed | 3935.42 ± 0.2% | 32.42 ± 0.4% | not timed | not timed | 12225.64 ± 0.3% | | 1.00 | 3.10 | 376.45 |
| imported/sherlock/name-whitespace | 1461 | 15395.69 ± 5.7% | not timed | not timed | 14454.86 ± 0.3% | 7336.24 ± 33.8% | not timed | not timed | 15326.49 ± 7.8% | | 1.00 | 1.07 | 2.10 |
| imported/sherlock/name-alt1 | 1142 | 11568.54 ± 2.2% | not timed | not timed | 16613.62 ± 0.8% | 4135.47 ± 14.3% | not timed | not timed | 11564.17 ± 0.3% | | 1.00 | 0.70 | 2.80 |
| imported/sherlock/name-alt2 | 3542 | 8831.19 ± 0.2% | not timed | not timed | 3811.82 ± 0.2% | 31.25 ± 0.1% | not timed | not timed | 8844.62 ± 0.5% | | 1.00 | 2.32 | 282.60 |
| imported/sherlock/name-alt3 | 4507 | 5524.14 ± 0.4% | not timed | not timed | 3614.17 ± 0.0% | 9.95 ± 0.6% | not timed | not timed | 5535.84 ± 0.1% | | 1.00 | 1.53 | 555.45 |
| imported/sherlock/name-alt3-casei | 4593 | 1508.30 ± 1.5% | not timed | not timed | 284.60 ± 0.2% | 6.47 ± 0.1% | not timed | not timed | 1517.57 ± 1.2% | | 0.99 | 5.30 | 233.08 |
| imported/sherlock/name-alt4 | 3686 | 6359.16 ± 12.0% | not timed | not timed | 3775.12 ± 0.2% | 31.04 ± 6.5% | not timed | not timed | 6362.42 ± 0.1% | | 1.00 | 1.68 | 204.86 |
| imported/sherlock/name-alt4-casei | 4254 | 2774.29 ± 2.5% | not timed | not timed | 2577.41 ± 0.3% | 19.87 ± 0.2% | not timed | not timed | 2793.50 ± 1.8% | | 0.99 | 1.08 | 139.63 |
| imported/sherlock/name-alt5 | 4028 | 6349.26 ± 0.3% | not timed | not timed | 3731.27 ± 0.1% | 21.75 ± 0.2% | not timed | not timed | 6352.75 ± 0.1% | | 1.00 | 1.70 | 291.93 |
| imported/sherlock/name-alt5-casei | 4104 | 3494.98 ± 2.3% | not timed | not timed | 2223.17 ± 0.2% | 14.34 ± 0.1% | not timed | not timed | 3506.35 ± 1.1% | | 1.00 | 1.57 | 243.65 |
| imported/sherlock/no-match-uncommon | 0 | 21856.07 ± 0.2% | not timed | not timed | 19795.95 ± 0.2% | 36139.81 ± 0.5% | not timed | not timed | 21776.97 ± 0.2% | | 1.00 | 1.10 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19604.45 ± 0.2% | not timed | not timed | 19740.54 ± 0.6% | 1284.45 ± 1.1% | not timed | not timed | 19567.45 ± 0.6% | | 1.00 | 0.99 | 15.26 |
| imported/sherlock/no-match-really-common | 0 | 15281.97 ± 0.4% | not timed | not timed | 18775.76 ± 1.1% | 1277.08 ± 0.6% | not timed | not timed | 15261.80 ± 0.3% | | 1.00 | 0.81 | 11.97 |
| imported/sherlock/the-lower | 21654 | 2190.77 ± 1.1% | not timed | not timed | 2312.67 ± 0.3% | 238.79 ± 19.6% | not timed | not timed | 2188.43 ± 0.8% | | 1.00 | 0.95 | 9.17 |
| imported/sherlock/the-upper | 2223 | 12008.50 ± 2.1% | not timed | not timed | 13602.19 ± 0.7% | 2642.27 ± 16.1% | not timed | not timed | 12191.44 ± 1.9% | | 0.98 | 0.88 | 4.54 |
| imported/sherlock/the-casei | 23961 | 1899.31 ± 0.5% | not timed | not timed | 1309.09 ± 0.3% | 34.64 ± 37.5% | not timed | not timed | 1899.11 ± 1.4% | | 1.00 | 1.45 | 54.83 |
| imported/sherlock/everything-greedy | 581881 | 277.92 ± 0.6% | not timed | not timed | 164.71 ± 0.2% | 28.41 ± 32.9% | not timed | not timed | 279.56 ± 0.3% | | 0.99 | 1.69 | 9.78 |
| imported/sherlock/everything-greedy-nl | 594933 | 490.61 ± 0.2% | not timed | not timed | 212.73 ± 0.2% | 32.53 ± 0.1% | not timed | not timed | 488.29 ± 0.1% | | 1.00 | 2.31 | 15.08 |
| imported/sherlock/letters | 447175 | 59.96 ± 0.4% | not timed | not timed | 32.93 ± 0.1% | 6.64 ± 0.6% | not timed | not timed | 60.14 ± 0.6% | | 1.00 | 1.82 | 9.03 |
| imported/sherlock/letters-upper | 14180 | 441.54 ± 2.2% | not timed | not timed | 370.15 ± 0.1% | 29.48 ± 21.9% | not timed | not timed | 444.59 ± 0.2% | | 0.99 | 1.19 | 14.98 |
| imported/sherlock/letters-lower | 432995 | 60.97 ± 1.1% | not timed | not timed | 34.00 ± 0.2% | 5.33 ± 37.4% | not timed | not timed | 61.37 ± 0.6% | | 0.99 | 1.79 | 11.43 |
| imported/sherlock/words | 447639 | 113.01 ± 1.1% | not timed | not timed | 82.75 ± 0.2% | 13.86 ± 12.9% | not timed | not timed | 113.25 ± 1.0% | | 1.00 | 1.37 | 8.16 |
| imported/sherlock/before-holmes | 4073 | 10319.15 ± 0.4% | not timed | not timed | 8488.63 ± 0.4% | 23.78 ± 1.3% | not timed | not timed | 10288.15 ± 0.3% | | 1.00 | 1.22 | 433.87 |
| imported/sherlock/before-after-holmes | 2593 | 9720.35 ± 1.0% | not timed | not timed | 9520.22 ± 0.5% | 23.82 ± 0.8% | not timed | not timed | 9688.93 ± 0.8% | | 1.00 | 1.02 | 408.11 |
| imported/sherlock/holmes-cochar-watson | 150 | 5211.87 ± 0.4% | not timed | not timed | 3411.24 ± 0.2% | 30.93 ± 0.2% | not timed | not timed | 5214.69 ± 0.4% | | 1.00 | 1.53 | 168.53 |
| imported/sherlock/holmes-coword-watson | 14309 | 1264.90 ± 2.9% | not timed | not timed | 1119.08 ± 0.2% | 6.66 ± 0.2% | not timed | not timed | 1265.79 ± 3.5% | | 1.00 | 1.13 | 190.02 |
| imported/sherlock/quotes | 14437 | 1464.77 ± 0.3% | not timed | not timed | 1755.09 ± 0.6% | 35.01 ± 0.2% | not timed | not timed | 1461.19 ± 0.2% | | 1.00 | 0.83 | 41.84 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17439.10 ± 0.3% | not timed | not timed | 16113.28 ± 0.2% | 36.58 ± 0.4% | not timed | not timed | 17371.54 ± 0.4% | | 1.00 | 1.08 | 476.79 |
| imported/sherlock/word-ending-n | 35297 | 474.58 ± 0.3% | not timed | not timed | 409.70 ± 0.1% | 23.54 ± 0.6% | not timed | not timed | 473.91 ± 0.2% | | 1.00 | 1.16 | 20.16 |
| imported/sherlock/repeated-class-negation | 2130 | 12565.17 ± 0.7% | not timed | not timed | 10842.89 ± 1.3% | 11.56 ± 0.1% | not timed | not timed | 12539.26 ± 0.4% | | 1.00 | 1.16 | 1086.94 |
| imported/sherlock/ing-suffix | 20547 | 558.51 ± 0.3% | not timed | not timed | 517.16 ± 0.1% | 28.64 ± 19.8% | not timed | not timed | 559.43 ± 1.5% | | 1.00 | 1.08 | 19.50 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1652.58 ± 0.2% | not timed | not timed | 2103.29 ± 0.6% | 20.51 ± 0.2% | not timed | not timed | 1653.65 ± 0.5% | | 1.00 | 0.79 | 80.57 |
| opt/accelerate/whole-line | 239963 | 457.71 ± 0.1% | not timed | not timed | 372.15 ± 0.6% | 92.12 ± 16.0% | not timed | not timed | 458.72 ± 0.4% | | 1.00 | 1.23 | 4.97 |
| opt/accelerate/non-dna | 16745 | 425.53 ± 1.2% | not timed | not timed | 400.99 ± 0.3% | 28.40 ± 16.7% | not timed | not timed | 429.77 ± 0.6% | | 0.99 | 1.06 | 14.98 |
| opt/backtrack/words-english | 40536 | 130.26 ± 1.2% | not timed | not timed | 94.41 ± 0.1% | 19.66 ± 9.0% | not timed | not timed | 130.35 ± 2.4% | | 1.00 | 1.38 | 6.62 |
| opt/fixed-length/too-small-ascii | 0 | 1344.07 ± 0.8% | not timed | not timed | 688.37 ± 2.5% | 79.67 ± 0.6% | not timed | not timed | 1349.75 ± 0.5% | | 1.00 | 1.95 | 16.87 |
| opt/fixed-length/too-big-ascii | 0 | 10553.17 ± 0.1% | not timed | not timed | 5720.57 ± 0.2% | 126.88 ± 4.5% | not timed | not timed | 10543.45 ± 0.5% | | 1.00 | 1.84 | 83.17 |
| opt/fixed-length/go33484-1 | 0 | 2026118.28 ± 1.0% | not timed | not timed | 1101348.70 ± 0.0% | 61596.99 ± 0.7% | not timed | not timed | 2012741.10 ± 0.7% | | 1.01 | 1.84 | 32.89 |
| opt/fixed-length/go33484-2 | 0 | 2030539.31 ± 0.7% | not timed | not timed | 1101342.97 ± 0.1% | 32139.16 ± 1.0% | not timed | not timed | 2017292.05 ± 1.2% | | 1.01 | 1.84 | 63.18 |
| opt/fixed-length/go33484-3 | 0 | 200732.06 ± 1.4% | not timed | not timed | 110821.92 ± 0.3% | 765.57 ± 0.3% | not timed | not timed | 200330.06 ± 1.4% | | 1.00 | 1.81 | 262.20 |
| opt/literal-alt/one-pattern | 1 | 558.62 ± 1.8% | not timed | not timed | 541.26 ± 0.2% | 0.40 ± 0.1% | not timed | not timed | 558.21 ± 1.9% | | 1.00 | 1.03 | 1413.38 |
| opt/onepass/fn-predicate | 916 | 373.24 ± 0.7% | not timed | not timed | 327.03 ± 0.1% | 201.12 ± 13.9% | not timed | not timed | 373.72 ± 0.2% | | 1.00 | 1.14 | 1.86 |
| opt/onepass/first-three-words-english | 35128 | 180.64 ± 3.1% | not timed | not timed | 200.21 ± 0.1% | 81.85 ± 17.9% | not timed | not timed | 182.76 ± 2.7% | | 0.99 | 0.90 | 2.21 |
| opt/prefilter/literal-english | 1 | 19065.27 ± 1.0% | not timed | not timed | 19408.83 ± 0.7% | 17168.47 ± 0.1% | not timed | not timed | 19075.67 ± 0.3% | | 1.00 | 0.98 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13331.09 ± 0.4% | not timed | not timed | 4305.07 ± 0.1% | 32.65 ± 0.3% | not timed | not timed | 13341.53 ± 0.3% | | 1.00 | 3.10 | 408.26 |
| opt/prefilter/literal-russian | 1 | 21539.48 ± 0.3% | not timed | not timed | 20014.26 ± 0.2% | 3312.26 ± 0.5% | not timed | not timed | 21573.21 ± 0.3% | | 1.00 | 1.08 | 6.50 |
| opt/prefilter/literal-casei-russian | 1 | 8568.91 ± 0.3% | not timed | not timed | 3879.67 ± 0.1% | 31.61 ± 0.2% | not timed | not timed | 8547.52 ± 0.3% | | 1.00 | 2.21 | 271.08 |
| opt/prefilter/rust-functions | 948 | 6788.84 ± 0.1% | not timed | not timed | 8880.58 ± 0.4% | 1871.93 ± 0.3% | not timed | not timed | 6783.33 ± 0.3% | | 1.00 | 0.76 | 3.63 |
| opt/reverse-anchored/word-end | 1 | 29575678.90 ± 0.1% | not timed | not timed | 20788754.97 ± 0.1% | 50.03 ± 0.3% | not timed | not timed | 29607029.15 ± 0.1% | | 1.00 | 1.42 | 591132.99 |
| opt/reverse-inner/holmes | 2593 | 9721.84 ± 0.7% | not timed | not timed | 9460.87 ± 0.2% | 24.06 ± 1.2% | not timed | not timed | 9694.34 ± 0.5% | | 1.00 | 1.03 | 404.03 |
| opt/reverse-inner/email | 47 | 35682.28 ± 2.1% | not timed | not timed | 44766.02 ± 0.5% | 32.38 ± 0.0% | not timed | not timed | 36135.86 ± 2.4% | | 0.99 | 0.80 | 1101.93 |
| opt/reverse-inner/factored-prefix | 3542 | 592.53 ± 0.6% | not timed | not timed | 593.92 ± 0.3% | 11.79 ± 0.3% | not timed | not timed | 592.49 ± 0.6% | | 1.00 | 1.00 | 50.27 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20310.13 ± 0.3% | not timed | not timed | 609.62 ± 0.1% | 75.16 ± 0.1% | not timed | not timed | 20432.72 ± 0.1% | | 0.99 | 33.32 | 270.21 |
| opt/reverse-inner/no-quadratic-forward | 0 | 643.30 ± 5.6% | not timed | not timed | 287.55 ± 0.1% | 24.72 ± 0.1% | not timed | not timed | 671.12 ± 4.7% | | 0.96 | 2.24 | 26.02 |
| opt/reverse-suffix/holmes | 4073 | 10300.27 ± 0.3% | not timed | not timed | 8381.71 ± 0.4% | 23.87 ± 0.9% | not timed | not timed | 10273.20 ± 0.4% | | 1.00 | 1.23 | 431.46 |
| opt/reverse-suffix/no-quadratic | 0 | 20444.52 ± 0.2% | not timed | not timed | 609.08 ± 0.2% | 75.04 ± 0.2% | not timed | not timed | 20584.64 ± 0.1% | | 0.99 | 33.57 | 272.46 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 158.91 ± 3.4% | not timed | not timed | 134.92 ± 0.1% | 13.48 ± 14.4% | not timed | not timed | 160.02 ± 2.3% | | 0.99 | 1.18 | 11.79 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 161.11 ± 3.7% | not timed | not timed | 132.94 ± 0.5% | 13.04 ± 14.1% | not timed | not timed | 161.49 ± 2.8% | | 1.00 | 1.21 | 12.35 |
| reported/i1095-word-repetition/unicode-search | 512 | 205.59 ± 22.8% | not timed | not timed | 0.54 ± 0.2% | 112.39 ± 2.1% | not timed | not timed | 205.41 ± 22.4% | | 1.00 | 379.80 | 1.83 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.68 ± 0.3% | not timed | not timed | 289.72 ± 0.1% | 100.00 ± 0.2% | not timed | not timed | 321.64 ± 0.4% | | 1.00 | 1.11 | 3.22 |
| reported/i13-subset-regex/original-ascii | 4094 | 10188.32 ± 12.6% | not timed | not timed | 4470.55 ± 6.2% | 11.50 ± 0.1% | not timed | not timed | 10246.60 ± 1.1% | | 0.99 | 2.28 | 885.94 |
| reported/i13-subset-regex/original-unicode | 4094 | 10200.62 ± 0.9% | not timed | not timed | 250.90 ± 3.5% | 11.52 ± 1.6% | not timed | not timed | 10171.75 ± 4.9% | | 1.00 | 40.66 | 885.55 |
| reported/i13-subset-regex/big-ascii | 1955 | 9655.05 ± 2.3% | not timed | not timed | 67.83 ± 3.6% | 9.84 ± 0.3% | not timed | not timed | 9668.75 ± 2.7% | | 1.00 | 142.34 | 981.52 |
| reported/i13-subset-regex/big-unicode | 1955 | 9669.79 ± 2.4% | not timed | not timed | 12.18 ± 54.9% | 9.85 ± 0.1% | not timed | not timed | 9766.41 ± 1.9% | | 0.99 | 793.59 | 981.85 |
| reported/i13-subset-regex/huge-ascii | 55 | 9232.86 ± 2.2% | not timed | not timed | 11.03 ± 0.1% | 8.76 ± 0.2% | not timed | not timed | 9229.10 ± 2.6% | | 1.00 | 836.81 | 1054.53 |
| reported/i13-subset-regex/huge-unicode | 55 | 9154.56 ± 2.6% | not timed | not timed | 10.96 ± 0.3% | 8.74 ± 0.1% | not timed | not timed | 9236.04 ± 2.0% | | 0.99 | 835.10 | 1047.08 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.1% | not timed | not timed | 11.06 ± 0.1% | 8.67 ± 1.2% | not timed | not timed | 5.84 ± 0.1% | | 1.01 | 0.53 | 0.68 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.87 ± 0.1% | not timed | not timed | 11.02 ± 0.4% | 8.76 ± 0.1% | not timed | not timed | 5.87 ± 0.0% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 481.25 ± 0.4% | not timed | not timed | 104.33 ± 0.2% | 6.49 ± 0.2% | not timed | not timed | 481.30 ± 0.5% | | 1.00 | 4.61 | 74.10 |
| reported/i787-keywords/opt-ascii | 5674 | 482.15 ± 0.4% | not timed | not timed | 275.98 ± 0.2% | 10.27 ± 0.3% | not timed | not timed | 481.54 ± 0.3% | | 1.00 | 1.75 | 46.93 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.1% | not timed | not timed | 4.83 ± 0.6% | 0.05 ± 0.1% | not timed | not timed | 7.17 ± 0.2% | | 1.00 | 1.49 | 145.73 |
| slow/quadratic-regex-2x | 199 | 3.43 ± 0.1% | not timed | not timed | 2.75 ± 0.0% | 0.01 ± 0.2% | not timed | not timed | 3.43 ± 0.4% | | 1.00 | 1.25 | 268.94 |
| slow/quadratic-haystack-1x | 100 | 22.16 ± 6.3% | not timed | not timed | 10.08 ± 0.6% | 1.01 ± 13.6% | not timed | not timed | 22.19 ± 1.8% | | 1.00 | 2.20 | 21.91 |
| slow/quadratic-haystack-2x | 200 | 19.90 ± 1.0% | not timed | not timed | 5.55 ± 0.1% | 0.55 ± 1.1% | not timed | not timed | 19.90 ± 7.1% | | 1.00 | 3.59 | 36.50 |
| unicode/codepoints/any-one | 1112064 | 291.37 ± 0.6% | not timed | not timed | 175.44 ± 0.1% | 18.30 ± 24.5% | not timed | not timed | 292.34 ± 0.5% | | 1.00 | 1.66 | 15.92 |
| unicode/codepoints/any-all | 4382592 | 291.70 ± 0.2% | not timed | not timed | 246.46 ± 0.2% | 117.03 ± 0.1% | not timed | not timed | 291.42 ± 0.4% | | 1.00 | 1.18 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.78 ± 0.4% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 602.51 ± 0.4% | not timed | not timed | 614.30 ± 0.4% | 135.15 ± 0.1% | not timed | not timed | 602.76 ± 0.1% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.04 ± 0.3% | not timed | not timed | 38.25 ± 0.0% | 3.93 ± 0.3% | not timed | not timed | 45.01 ± 0.2% | | 1.00 | 1.18 | 11.46 |
| unicode/overlapping-words/english | 6156 | 20.00 ± 2.4% | not timed | not timed | 3.39 ± 1.3% | 2.35 ± 0.6% | not timed | not timed | 18.14 ± 0.3% | | 1.10 | 5.89 | 8.53 |
| unicode/overlapping-words/russian | 5710 | 9.82 ± 5.4% | not timed | not timed | 3.19 ± 0.2% | 6.33 ± 9.0% | not timed | not timed | 9.01 ± 0.1% | | 1.09 | 3.08 | 1.55 |
| unicode/word/boundary-any-english | 450561 | 125.86 ± 7.6% | not timed | not timed | 83.26 ± 0.1% | 12.10 ± 25.6% | not timed | not timed | 125.85 ± 0.4% | | 1.00 | 1.51 | 10.40 |
| unicode/word/boundary-long-english | 3466 | 606.14 ± 0.9% | not timed | not timed | 603.68 ± 0.3% | 31.51 ± 1.1% | not timed | not timed | 607.25 ± 1.0% | | 1.00 | 1.00 | 19.24 |
| unicode/word/around-holmes-english | 27 | 17762.16 ± 0.3% | not timed | not timed | 19139.41 ± 0.5% | 22.11 ± 1.2% | not timed | not timed | 17733.04 ± 0.5% | | 1.00 | 0.93 | 803.46 |
| wild/bibleref/long | 874 | 566.07 ± 0.2% | not timed | not timed | 583.92 ± 0.2% | 6.72 ± 0.1% | not timed | not timed | 566.19 ± 0.1% | | 1.00 | 0.97 | 84.19 |
| wild/bibleref/short | 30 | 27.38 ± 4.6% | not timed | not timed | 31.50 ± 0.4% | 14.15 ± 13.4% | not timed | not timed | 27.90 ± 3.1% | | 0.98 | 0.87 | 1.93 |
| wild/bibleref/line | 874 | 393.62 ± 0.1% | not timed | not timed | 219.84 ± 0.1% | 9.22 ± 0.3% | not timed | not timed | 392.59 ± 0.2% | | 1.00 | 1.79 | 42.71 |
| wild/caddy/caddy | 6 | 413.04 ± 0.2% | not timed | not timed | 241.88 ± 0.1% | 67.83 ± 13.3% | not timed | not timed | 412.20 ± 2.6% | | 1.00 | 1.71 | 6.09 |
| wild/dot-star-capture/rust-src-tools | 6 | 1058.24 ± 0.4% | not timed | not timed | 344.24 ± 0.3% | 13.48 ± 0.1% | not timed | not timed | 1057.33 ± 0.5% | | 1.00 | 3.07 | 78.50 |
| wild/ruff/noqa | 84 | 440.49 ± 0.3% | not timed | not timed | 476.01 ± 0.1% | 19.60 ± 2.2% | not timed | not timed | 440.00 ± 1.2% | | 1.00 | 0.93 | 22.48 |
| wild/ruff/unnecessary-coding-comment | 16 | 980.76 ± 0.5% | not timed | not timed | 702.18 ± 0.4% | 133.86 ± 10.7% | not timed | not timed | 980.65 ± 0.5% | | 1.00 | 1.40 | 7.33 |
| wild/ruff/string-quote-prefix | 2972 | 1413.72 ± 0.8% | not timed | not timed | 437.91 ± 0.1% | 317.11 ± 25.4% | not timed | not timed | 1414.94 ± 0.7% | | 1.00 | 3.23 | 4.46 |
| wild/ruff/space-around-operator | 1224378 | 222.78 ± 2.0% | not timed | not timed | 186.51 ± 0.1% | 18.38 ± 1.7% | not timed | not timed | 223.12 ± 1.7% | | 1.00 | 1.19 | 12.12 |
| wild/ruff/shebang | 282 | 1017.33 ± 0.6% | not timed | not timed | 314.92 ± 0.1% | 111.35 ± 9.2% | not timed | not timed | 1017.48 ± 0.5% | | 1.00 | 3.23 | 9.14 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13486.78 ± 0.3% | not timed | not timed | 13751.58 ± 0.4% | 6901.38 ± 0.5% | not timed | not timed | 13470.07 ± 0.2% | | 1.00 | 0.98 | 1.95 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12850.60 ± 0.3% | not timed | not timed | 13426.93 ± 0.8% | 6361.73 ± 1.1% | not timed | not timed | 12831.14 ± 0.3% | | 1.00 | 0.96 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12642.45 ± 0.5% | not timed | not timed | 13620.67 ± 0.5% | 6593.20 ± 0.6% | not timed | not timed | 12622.41 ± 0.6% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9707.40 ± 0.4% | not timed | not timed | 13519.02 ± 0.6% | 6683.96 ± 1.9% | not timed | not timed | 9721.15 ± 0.2% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 464.07 ± 0.6% | not timed | not timed | 64.60 ± 0.4% | 2.20 ± 0.8% | not timed | not timed | 463.39 ± 1.0% | | 1.00 | 7.18 | 210.53 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 36.1% | not timed | not timed | 0.01 ± 1.7% | 0.01 ± 12.2% | not timed | not timed | 0.03 ± 1.6% | | 0.99 | 2.97 | 3.92 |
| dictionary/compile/english-15 | 1 | 0.34 ± 18.9% | not timed | not timed | 0.07 ± 0.6% | 0.11 ± 17.2% | not timed | not timed | 0.34 ± 4.2% | | 0.99 | 4.90 | 3.15 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 1.1% | not timed | not timed | 0.02 ± 1.1% | 35.41 ± 1.5% | not timed | not timed | 0.22 ± 0.6% | | 1.02 | 11.93 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.24 ± 1.9% | not timed | not timed | 11.47 ± 0.4% | 52.13 ± 17.4% | not timed | not timed | 46.49 ± 2.4% | | 0.99 | 4.03 | 0.89 |
| reported/i787-keywords/compile | 1 | 35.74 ± 3.7% | not timed | not timed | 2.09 ± 1.0% | 17.49 ± 26.6% | not timed | not timed | 35.88 ± 3.3% | | 1.00 | 17.07 | 2.04 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 366.31 ± 1.5% | not timed | not timed | 124.27 ± 0.3% | 561.71 ± 25.5% | not timed | not timed | 368.70 ± 3.7% | | 0.99 | 2.95 | 0.65 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 44.49 ± 1.8% | not timed | not timed | 4.09 ± 2.5% | 43.88 ± 17.6% | not timed | not timed | 45.09 ± 19.1% | | 0.99 | 10.88 | 1.01 |
| unicode/compile/one-letter | 53 | 6.40 ± 11.7% | not timed | not timed | 4.52 ± 0.6% | 64.99 ± 5.7% | not timed | not timed | 6.55 ± 1.9% | | 0.98 | 1.42 | 0.0985 |
| unicode/compile/fifty-letters | 1 | 1.01 ± 17.3% | not timed | not timed | 0.10 ± 0.3% | 65.99 ± 17.1% | not timed | not timed | 1.01 ± 5.5% | | 1.00 | 10.31 | 0.0154 |
| unicode/compile/fifty-letters-ascii | 1 | 221.54 ± 11.2% | not timed | not timed | 53.13 ± 0.1% | 193.13 ± 10.5% | not timed | not timed | 224.58 ± 6.5% | | 0.99 | 4.17 | 1.15 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 352.91 ± 4.5% | not timed | not timed | 47.05 ± 0.6% | 670.18 ± 33.2% | not timed | not timed | 356.65 ± 2.3% | | 0.99 | 7.50 | 0.53 |
| unicode/compile/match-every-line-ascii | 4 | 603.46 ± 20.5% | not timed | not timed | 142.47 ± 0.2% | 661.00 ± 29.7% | not timed | not timed | 625.90 ± 8.2% | | 0.96 | 4.24 | 0.91 |
| unicode/compile/negated-class-matches-codepoint | 1 | 308.12 ± 1.7% | not timed | not timed | 48.78 ± 1.0% | 1259.65 ± 27.7% | not timed | not timed | 312.45 ± 6.8% | | 0.99 | 6.32 | 0.24 |
| wild/bibleref/compile | 3 | 5.74 ± 5.0% | not timed | not timed | 1.93 ± 0.8% | 30.37 ± 25.4% | not timed | not timed | 5.79 ± 1.6% | | 0.99 | 2.97 | 0.19 |
| wild/url/compile | 1 | 0.47 ± 14.8% | not timed | not timed | 0.14 ± 0.8% | 0.46 ± 38.9% | not timed | not timed | 0.54 ± 13.6% | | 0.88 | 3.29 | 1.03 |

