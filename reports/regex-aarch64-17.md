# bench-regex

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261129.201.1 |
| CPU model | Neoverse-V3 |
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
| literal: a word | 217 | 21874.04 ± 0.1% | 12564.45 ± 0.1% | 34.31 ± 0.2% | 19135.28 ± 0.1% | 12213.74 ± 1.8% | 20.18 ± 0.3% | 122.83 ± 0.0% | 21884.73 ± 0.1% | 1.74 | 1.00 | 1.14 | 1.79 |
| literal: a word that is not there | 0 | 24699.09 ± 0.1% | 11891.33 ± 0.2% | 34.36 ± 0.2% | 20398.30 ± 0.0% | 28762.21 ± 0.1% | 19.95 ± 0.1% | 118.01 ± 0.3% | 24702.40 ± 0.1% | 2.08 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7111.10 ± 1.1% | 2166.89 ± 1.5% | 17.90 ± 0.2% | 3838.39 ± 0.4% | 29.45 ± 5.2% | 6.07 ± 0.1% | 8.88 ± 3.7% | 7081.19 ± 0.8% | 3.28 | 1.00 | 1.85 | 241.44 |
| literal: a word in any case | 217 | 14286.22 ± 0.1% | 2330.63 ± 2.9% | 25.81 ± 0.5% | 3841.68 ± 0.0% | 56.42 ± 0.7% | refused | differs | 14292.04 ± 0.0% | 6.13 | 1.00 | 3.72 | 253.22 |
| literal: an href attribute | 33 | 19036.23 ± 0.3% | 632.76 ± 0.2% | 33.09 ± 0.4% | 17969.66 ± 1.0% | 2438.47 ± 6.8% | 15.21 ± 0.4% | 110.89 ± 0.1% | 19059.78 ± 0.1% | 30.08 | 1.00 | 1.06 | 7.81 |
| literal: a word, second text | 123 | 22799.41 ± 0.2% | 6211.94 ± 4.3% | 34.34 ± 0.2% | 18947.88 ± 0.1% | 9538.49 ± 8.1% | 23.29 ± 0.2% | 107.73 ± 1.0% | 22804.56 ± 0.1% | 3.67 | 1.00 | 1.20 | 2.39 |
| class: two capitalized words | 1331 | 1267.24 ± 0.7% | 626.41 ± 0.5% | 32.57 ± 0.2% | 568.96 ± 0.3% | 51.68 ± 11.6% | 17.01 ± 0.2% | 97.60 ± 0.2% | 1273.47 ± 1.9% | 2.02 | 1.00 | 2.23 | 24.52 |
| class: a word that ends in ing | 3399 | 595.83 ± 0.2% | 594.35 ± 0.2% | 23.26 ± 0.2% | 534.28 ± 0.4% | 37.73 ± 14.6% | 9.32 ± 0.1% | 28.04 ± 1.0% | 596.83 ± 0.3% | 1.00 | 1.00 | 1.12 | 15.79 |
| class: a word in capitals | 2332 | 1790.49 ± 1.8% | 624.61 ± 0.2% | 33.84 ± 0.2% | 560.78 ± 0.4% | 55.17 ± 0.2% | 19.54 ± 0.1% | 119.91 ± 1.5% | 1803.10 ± 2.1% | 2.87 | 0.99 | 3.19 | 32.45 |
| class: a number | 8288 | 3528.74 ± 0.3% | 846.39 ± 0.3% | 33.88 ± 0.2% | 1952.42 ± 0.1% | 52.35 ± 16.5% | 0.64 ± 0.0% | 84.72 ± 0.4% | 3538.68 ± 1.3% | 4.17 | 1.00 | 1.81 | 67.41 |
| class: two capitalized words, second text | 5359 | 543.49 ± 0.3% | 546.51 ± 0.2% | 30.07 ± 0.2% | 475.99 ± 0.3% | 43.21 ± 14.7% | 19.43 ± 0.2% | 89.83 ± 0.3% | 544.96 ± 1.8% | 0.99 | 1.00 | 1.14 | 12.58 |
| other: a word between two words | 6104 | 795.41 ± 0.5% | 629.99 ± 0.1% | 30.04 ± 0.2% | 778.16 ± 0.5% | 133.92 ± 10.2% | 13.00 ± 0.1% | 99.27 ± 0.1% | 798.21 ± 0.5% | 1.26 | 1.00 | 1.02 | 5.94 |
| other: a number before a unit, second text | 1481 | 7809.45 ± 0.7% | 1381.88 ± 0.2% | 32.90 ± 0.1% | 7506.19 ± 0.6% | 52.48 ± 15.0% | 20.69 ± 0.3% | 93.00 ± 0.9% | 7782.27 ± 0.4% | 5.65 | 1.00 | 1.04 | 148.80 |
| other: a heading's start tag | 110 | 16158.16 ± 0.1% | 755.65 ± 0.3% | 33.80 ± 0.1% | 1765.99 ± 0.3% | 1674.80 ± 7.8% | 18.75 ± 0.3% | 124.00 ± 0.1% | 16168.11 ± 0.1% | 21.38 | 1.00 | 9.15 | 9.65 |
| other: a whole word | 217 | 18847.61 ± 0.1% | 622.51 ± 0.2% | 34.43 ± 0.3% | 16201.94 ± 0.2% | 65.18 ± 0.1% | 17.45 ± 0.0% | 77.18 ± 0.4% | 18853.96 ± 0.2% | 30.28 | 1.00 | 1.16 | 289.17 |
| other: a line's first word, second text | 3716 | 3166.87 ± 0.8% | 618.00 ± 0.4% | 38.48 ± 0.3% | 2276.83 ± 1.6% | 85.43 ± 3.5% | refused | refused | 3188.79 ± 2.1% | 5.12 | 0.99 | 1.39 | 37.07 |
| other: fourteen octets before an x | 87 | 28781.66 ± 0.1% | 328.95 ± 0.2% | 10.15 ± 0.2% | 4403.47 ± 0.2% | 13.31 ± 0.3% | differs | 25.48 ± 0.3% | 28728.52 ± 0.2% | 87.50 | 1.00 | 6.54 | 2161.96 |
| other: a Greek word | 21815 | 544.35 ± 0.1% | 415.67 ± 0.1% | 47.20 ± 0.1% | 301.56 ± 0.1% | 62.83 ± 10.8% | differs | refused | 544.16 ± 0.6% | 1.31 | 1.00 | 1.81 | 8.66 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.67 ± 0.2% | 33.57 ± 0.5% | 1.30 ± 0.1% | 19.29 ± 0.2% | 3.44 ± 0.2% | differs | 5.71 ± 0.7% | 33.61 ± 0.3% | 1.00 | 1.00 | 1.75 | 9.79 |
| a UUID | 32895 | 28.23 ± 0.1% | 28.35 ± 0.2% | 1.07 ± 0.4% | 14.70 ± 0.1% | 3.53 ± 0.3% | 0.80 ± 0.2% | 4.63 ± 1.1% | 28.30 ± 0.4% | 1.00 | 1.00 | 1.92 | 8.00 |
| an IPv4 address | 33176 | 43.71 ± 0.5% | 44.74 ± 0.2% | 2.93 ± 0.3% | 28.53 ± 0.1% | 8.36 ± 0.1% | differs | 5.91 ± 0.3% | 44.67 ± 0.7% | 0.98 | 0.98 | 1.53 | 5.23 |
| a date and time | 32954 | 39.06 ± 0.5% | 39.26 ± 0.4% | 2.14 ± 0.3% | 21.22 ± 0.2% | 9.32 ± 2.8% | 1.41 ± 0.1% | 9.65 ± 0.5% | 39.23 ± 0.4% | 0.99 | 1.00 | 1.84 | 4.19 |
| a field path | 32606 | 37.54 ± 0.2% | 37.60 ± 0.1% | 1.49 ± 0.1% | 22.87 ± 0.1% | 4.32 ± 0.2% | differs | 3.95 ± 0.8% | 37.61 ± 0.3% | 1.00 | 1.00 | 1.64 | 8.68 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 14.29 ± 0.5% | 14.34 ± 0.1% | 14.35 ± 0.1% | 13.18 ± 0.1% | 6.60 ± 1.5% | 1.06 ± 0.6% | none | 14.36 ± 0.1% | 1.00 | 1.00 | 1.08 | 2.16 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 252.31 ± 0.5% | 252.54 ± 0.6% | 293.95 ± 0.2% | 109.32 ± 0.8% | 287.11 ± 2.9% | 583.87 ± 1.9% | 4538.46 ± 0.5% | 252.53 ± 0.7% | 1.00 | 1.00 | 2.31 | 0.88 |
| a UUID | 62 | 173.60 ± 0.6% | 173.56 ± 1.0% | 192.59 ± 0.6% | 55.93 ± 0.7% | 134.45 ± 2.4% | 213.77 ± 1.2% | 5895.37 ± 0.8% | 174.10 ± 0.5% | 1.00 | 1.00 | 3.10 | 1.29 |
| an IPv4 address | 29 | 498.81 ± 0.6% | 499.81 ± 0.9% | 693.94 ± 0.3% | 95.50 ± 0.2% | 179.63 ± 1.1% | 367.76 ± 0.6% | 10035.70 ± 3.0% | 498.38 ± 0.9% | 1.00 | 1.00 | 5.22 | 2.78 |
| a date and time | 56 | 327.74 ± 0.6% | 328.21 ± 0.7% | 401.81 ± 0.1% | 90.37 ± 2.3% | 185.74 ± 1.5% | 382.27 ± 1.9% | 7026.17 ± 0.9% | 327.98 ± 0.6% | 1.00 | 1.00 | 3.63 | 1.76 |
| a field path | 39 | 251.56 ± 0.2% | 251.20 ± 0.3% | 291.87 ± 0.2% | 101.36 ± 0.2% | 261.14 ± 0.2% | 597.18 ± 3.3% | 5892.43 ± 0.6% | 251.44 ± 0.2% | 1.00 | 1.00 | 2.48 | 0.96 |
| literal: a word | 7 | 665.74 ± 0.5% | 712.23 ± 1.0% | 1169.01 ± 0.1% | 633.08 ± 0.3% | 834.73 ± 2.3% | 1161.92 ± 0.7% | 32290.53 ± 0.3% | 665.68 ± 0.5% | 0.93 | 1.00 | 1.05 | 0.80 |
| literal: a word that is not there | 8 | 632.54 ± 1.2% | 679.34 ± 0.5% | 1088.46 ± 0.6% | 575.52 ± 0.2% | 794.29 ± 0.5% | 1083.97 ± 0.4% | 32984.34 ± 0.2% | 632.28 ± 1.1% | 0.93 | 1.00 | 1.10 | 0.80 |
| literal: one of four words | 26 | 271.85 ± 0.1% | 415.16 ± 0.2% | 538.50 ± 0.1% | 54.68 ± 0.8% | 318.61 ± 1.6% | 413.16 ± 0.3% | 22277.02 ± 0.6% | 271.96 ± 0.1% | 0.65 | 1.00 | 4.97 | 0.85 |
| literal: a word in any case | 11 | 506.96 ± 1.2% | 540.32 ± 1.3% | 774.24 ± 0.6% | 17.80 ± 0.4% | 881.69 ± 0.9% | refused | 29321.35 ± 0.5% | 507.62 ± 0.6% | 0.94 | 1.00 | 28.48 | 0.57 |
| literal: an href attribute | 12 | 359.21 ± 0.5% | 366.42 ± 0.2% | 465.56 ± 0.2% | 43.72 ± 0.9% | 642.78 ± 1.3% | 960.47 ± 1.5% | 25950.95 ± 0.5% | 359.03 ± 0.3% | 0.98 | 1.00 | 8.22 | 0.56 |
| literal: a word, second text | 10 | 576.69 ± 1.3% | 626.09 ± 1.1% | 958.41 ± 0.0% | 535.93 ± 0.8% | 704.21 ± 3.0% | 980.89 ± 0.6% | 32276.36 ± 0.4% | 576.78 ± 0.8% | 0.92 | 1.00 | 1.08 | 0.82 |
| class: two capitalized words | 23 | 521.89 ± 0.2% | 556.64 ± 0.6% | 796.84 ± 0.2% | 126.78 ± 0.9% | 671.24 ± 0.5% | 923.05 ± 0.5% | 7816.35 ± 1.2% | 522.03 ± 0.2% | 0.94 | 1.00 | 4.12 | 0.78 |
| class: a word that ends in ing | 9 | 629.35 ± 0.2% | 698.22 ± 0.6% | 1174.44 ± 0.1% | 167.94 ± 1.5% | 975.93 ± 2.2% | 1395.55 ± 0.4% | 20404.86 ± 1.0% | 629.69 ± 0.3% | 0.90 | 1.00 | 3.75 | 0.64 |
| class: a word in capitals | 16 | 595.86 ± 0.3% | 634.07 ± 1.0% | 1033.51 ± 0.5% | 172.95 ± 0.3% | 972.08 ± 1.1% | 1289.40 ± 0.8% | 10161.37 ± 3.3% | 596.95 ± 0.3% | 0.94 | 1.00 | 3.45 | 0.61 |
| class: a number | 6 | 745.16 ± 0.3% | 802.73 ± 0.8% | 1534.87 ± 0.2% | 47.41 ± 1.3% | 1807.64 ± 1.0% | 2313.84 ± 0.6% | 29504.37 ± 0.3% | 745.30 ± 0.4% | 0.93 | 1.00 | 15.72 | 0.41 |
| class: two capitalized words, second text | 23 | 521.08 ± 0.6% | 555.51 ± 0.7% | 796.54 ± 0.2% | 128.07 ± 0.9% | 672.47 ± 1.0% | 925.31 ± 1.0% | 7805.96 ± 1.4% | 521.69 ± 0.5% | 0.94 | 1.00 | 4.07 | 0.77 |
| other: a word between two words | 13 | 577.13 ± 0.7% | 593.99 ± 0.8% | 884.34 ± 0.2% | 170.01 ± 0.6% | 649.78 ± 0.7% | 1002.26 ± 0.3% | 18273.40 ± 2.0% | 577.36 ± 1.5% | 0.97 | 1.00 | 3.39 | 0.89 |
| other: a number before a unit, second text | 15 | 454.12 ± 0.5% | 493.81 ± 0.4% | 696.66 ± 0.1% | 45.14 ± 0.6% | 825.49 ± 39.2% | 1127.92 ± 0.4% | 20489.98 ± 3.6% | 454.65 ± 0.3% | 0.92 | 1.00 | 10.06 | 0.55 |
| other: a heading's start tag | 13 | 380.27 ± 0.3% | 382.91 ± 0.8% | 493.58 ± 0.1% | 42.62 ± 2.6% | 805.12 ± 0.9% | 1102.05 ± 0.4% | 23788.73 ± 1.7% | 380.78 ± 0.5% | 0.99 | 1.00 | 8.92 | 0.47 |
| other: a whole word | 11 | 597.03 ± 0.9% | 627.06 ± 1.1% | 968.73 ± 0.1% | 153.86 ± 0.6% | 741.81 ± 0.5% | 1032.14 ± 0.6% | 32524.31 ± 0.2% | 598.19 ± 1.0% | 0.95 | 1.00 | 3.88 | 0.80 |
| other: a line's first word, second text | 17 | 596.04 ± 1.0% | 630.79 ± 0.7% | 1001.11 ± 0.2% | 165.25 ± 0.3% | 914.64 ± 0.6% | refused | refused | 596.82 ± 0.8% | 0.94 | 1.00 | 3.61 | 0.65 |
| other: fourteen octets before an x | 16 | 128.17 ± 0.2% | 173.07 ± 0.2% | 197.89 ± 0.1% | 16.13 ± 0.6% | 581.27 ± 1.3% | 513.75 ± 0.6% | 16500.10 ± 0.3% | 128.18 ± 0.4% | 0.74 | 1.00 | 7.95 | 0.22 |
| other: a Greek word | 8 | 526.33 ± 0.4% | 693.05 ± 0.7% | 1200.49 ± 0.5% | 53.66 ± 0.5% | 1806.87 ± 1.4% | 2184.68 ± 0.4% | refused | 526.50 ± 0.3% | 0.76 | 1.00 | 9.81 | 0.29 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22307.68 ± 0.2% | not timed | not timed | 17720.64 ± 0.1% | 2956.60 ± 12.7% | not timed | not timed | 22319.53 ± 0.4% | | 1.00 | 1.26 | 7.55 |
| 01-literal/sherlock-casei-en | 522 | 14033.52 ± 0.2% | not timed | not timed | 3612.32 ± 0.1% | 41.62 ± 3.1% | not timed | not timed | 14035.71 ± 0.4% | | 1.00 | 3.88 | 337.22 |
| 01-literal/sherlock-ru | 724 | 22315.96 ± 0.3% | not timed | not timed | 17959.22 ± 0.1% | 1867.05 ± 13.7% | not timed | not timed | 22361.97 ± 0.2% | | 1.00 | 1.24 | 11.95 |
| 01-literal/sherlock-casei-ru | 746 | 6148.01 ± 0.6% | not timed | not timed | 3380.93 ± 0.7% | 42.33 ± 7.3% | not timed | not timed | 6171.05 ± 0.5% | | 1.00 | 1.82 | 145.23 |
| 01-literal/sherlock-zh | 30 | 22965.86 ± 0.1% | not timed | not timed | 19826.77 ± 0.0% | 3051.67 ± 41.9% | not timed | not timed | 22968.05 ± 0.1% | | 1.00 | 1.16 | 7.53 |
| 02-literal-alternate/sherlock-en | 714 | 6892.80 ± 0.8% | not timed | not timed | 3802.07 ± 0.1% | 22.22 ± 4.1% | not timed | not timed | 6901.36 ± 0.6% | | 1.00 | 1.81 | 310.15 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2511.20 ± 17.0% | not timed | not timed | 792.64 ± 0.4% | 14.21 ± 0.3% | not timed | not timed | 2541.08 ± 6.4% | | 0.99 | 3.17 | 176.70 |
| 02-literal-alternate/sherlock-ru | 899 | 5827.24 ± 1.3% | not timed | not timed | 3150.04 ± 0.8% | 29.52 ± 0.3% | not timed | not timed | 5843.12 ± 0.8% | | 1.00 | 1.85 | 197.38 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2215.27 ± 4.7% | not timed | not timed | 1266.60 ± 0.5% | 11.91 ± 0.4% | not timed | not timed | 2214.36 ± 5.3% | | 1.00 | 1.75 | 186.02 |
| 02-literal-alternate/sherlock-zh | 207 | 7617.97 ± 0.2% | not timed | not timed | 3966.41 ± 0.0% | 41.79 ± 0.2% | not timed | not timed | 7622.86 ± 0.2% | | 1.00 | 1.92 | 182.31 |
| 03-date/ascii | 111817 | 141.21 ± 1.8% | not timed | not timed | 106.89 ± 0.2% | 0.30 ± 7.3% | not timed | not timed | 141.13 ± 1.5% | | 1.00 | 1.32 | 465.41 |
| 04-ruff-noqa/real | 84 | 546.17 ± 0.3% | not timed | not timed | 507.62 ± 0.2% | 23.53 ± 0.2% | not timed | not timed | 546.77 ± 0.2% | | 1.00 | 1.08 | 23.21 |
| 04-ruff-noqa/tweaked | 44 | 1038.98 ± 0.2% | not timed | not timed | 410.20 ± 0.1% | 457.89 ± 1.6% | not timed | not timed | 1037.82 ± 0.3% | | 1.00 | 2.53 | 2.27 |
| 05-lexer-veryl/single | 124800 | 6.59 ± 5.2% | not timed | not timed | 6.40 ± 0.6% | 0.31 ± 6.6% | not timed | not timed | 6.77 ± 1.8% | | 0.97 | 1.03 | 21.28 |
| 06-cloud-flare-redos/original | 107 | 469.91 ± 3.6% | not timed | not timed | 234.58 ± 1.1% | 29.22 ± 6.6% | not timed | not timed | 468.73 ± 0.2% | | 1.00 | 2.00 | 16.08 |
| 06-cloud-flare-redos/simplified-short | 102 | 470.65 ± 6.9% | not timed | not timed | 239.56 ± 0.0% | 30.70 ± 4.8% | not timed | not timed | 467.78 ± 1.4% | | 1.01 | 1.96 | 15.33 |
| 06-cloud-flare-redos/simplified-long | 10000 | 600.50 ± 1.1% | not timed | not timed | 266.43 ± 0.5% | 32.90 ± 0.4% | not timed | not timed | 602.29 ± 3.0% | | 1.00 | 2.25 | 18.25 |
| 07-unicode-character-data/parse-line | 558784 | 300.70 ± 0.8% | not timed | not timed | 203.44 ± 0.1% | 56.89 ± 0.7% | not timed | not timed | 298.81 ± 0.7% | | 1.01 | 1.48 | 5.29 |
| 08-words/all-english | 56691 | 141.43 ± 1.0% | not timed | not timed | 86.75 ± 0.2% | 15.89 ± 3.5% | not timed | not timed | 140.99 ± 1.1% | | 1.00 | 1.63 | 8.90 |
| 08-words/long-english | 839 | 638.26 ± 0.1% | not timed | not timed | 579.09 ± 0.2% | 42.24 ± 0.1% | not timed | not timed | 639.83 ± 0.2% | | 1.00 | 1.10 | 15.11 |
| 09-aws-keys/full | 0 | 1087.71 ± 0.5% | not timed | not timed | 553.42 ± 0.2% | 78.31 ± 1.6% | not timed | not timed | 1088.00 ± 0.3% | | 1.00 | 1.97 | 13.89 |
| 09-aws-keys/quick | 0 | 1247.42 ± 0.3% | not timed | not timed | 1090.07 ± 0.1% | 531.63 ± 2.1% | not timed | not timed | 1249.11 ± 0.5% | | 1.00 | 1.14 | 2.35 |
| 10-bounded-repeat/letters-en | 1833 | 693.92 ± 2.4% | not timed | not timed | 582.67 ± 1.7% | 27.05 ± 0.6% | not timed | not timed | 695.67 ± 1.2% | | 1.00 | 1.19 | 25.65 |
| 10-bounded-repeat/letters-ru | 3475 | 564.22 ± 3.9% | not timed | not timed | 504.40 ± 8.7% | 27.77 ± 25.7% | not timed | not timed | 559.67 ± 2.6% | | 1.01 | 1.12 | 20.32 |
| 10-bounded-repeat/context | 53 | 136.08 ± 2.5% | not timed | not timed | 80.39 ± 0.5% | 26.46 ± 0.6% | not timed | not timed | 136.27 ± 2.7% | | 1.00 | 1.69 | 5.14 |
| 10-bounded-repeat/capitals | 11 | 651.67 ± 7.0% | not timed | not timed | 595.17 ± 0.4% | 46.46 ± 0.2% | not timed | not timed | 654.14 ± 7.1% | | 1.00 | 1.09 | 14.02 |
| 11-unstructured-to-json/extract | 600 | 114.22 ± 1.4% | not timed | not timed | 85.36 ± 0.1% | 59.06 ± 0.5% | not timed | not timed | 114.33 ± 0.5% | | 1.00 | 1.34 | 1.93 |
| 12-dictionary/single | 1 | 582.74 ± 1.4% | not timed | not timed | 546.69 ± 0.2% | 0.59 ± 0.3% | not timed | not timed | 581.77 ± 1.4% | | 1.00 | 1.07 | 982.50 |
| 14-quadratic/1x | 100 | 33.30 ± 0.1% | not timed | not timed | 12.36 ± 0.2% | 1.18 ± 1.5% | not timed | not timed | 32.99 ± 0.1% | | 1.01 | 2.69 | 28.33 |
| 14-quadratic/2x | 200 | 30.62 ± 0.5% | not timed | not timed | 6.16 ± 0.0% | 0.64 ± 0.7% | not timed | not timed | 30.42 ± 0.4% | | 1.01 | 4.97 | 47.86 |
| 14-quadratic/10x | 1000 | 17.79 ± 0.2% | not timed | not timed | 1.21 ± 0.1% | 0.14 ± 1.3% | not timed | not timed | 17.72 ± 0.1% | | 1.00 | 14.68 | 130.00 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.36 ± 0.5% | not timed | not timed | 0.39 ± 0.6% | 0.74 ± 1.9% | not timed | not timed | 1.36 ± 0.3% | | 1.00 | 3.47 | 1.84 |
| 04-ruff-noqa/compile-real | 1 | 115.38 ± 1.4% | not timed | not timed | 16.25 ± 0.5% | 190.25 ± 0.4% | not timed | not timed | 115.40 ± 0.2% | | 1.00 | 7.10 | 0.61 |
| 05-lexer-veryl/compile-single | 1 | 16.96 ± 1.1% | not timed | not timed | 3.11 ± 0.6% | 8.97 ± 2.0% | not timed | not timed | 17.04 ± 0.7% | | 1.00 | 5.46 | 1.89 |
| 07-unicode-character-data/compile | 1 | 135.50 ± 1.2% | not timed | not timed | 32.48 ± 0.3% | 49.69 ± 1.4% | not timed | not timed | 135.55 ± 0.5% | | 1.00 | 4.17 | 2.73 |
| 09-aws-keys/compile-full | 1 | 66.00 ± 1.4% | not timed | not timed | 9.67 ± 0.9% | 31.93 ± 2.1% | not timed | not timed | 66.24 ± 1.7% | | 1.00 | 6.83 | 2.07 |
| 09-aws-keys/compile-quick | 1 | 218.37 ± 0.9% | not timed | not timed | 58.46 ± 0.3% | 180.87 ± 2.0% | not timed | not timed | 219.35 ± 0.9% | | 1.00 | 3.74 | 1.21 |
| 10-bounded-repeat/compile-context | 1 | 81.96 ± 1.2% | not timed | not timed | 12.66 ± 0.3% | 21.42 ± 0.8% | not timed | not timed | 82.22 ± 0.2% | | 1.00 | 6.47 | 3.83 |
| 10-bounded-repeat/compile-capitals | 1 | 99.47 ± 0.7% | not timed | not timed | 9.27 ± 0.3% | 31.48 ± 1.6% | not timed | not timed | 99.70 ± 0.9% | | 1.00 | 10.73 | 3.16 |
| 11-unstructured-to-json/compile | 1 | 204.87 ± 0.3% | not timed | not timed | 50.51 ± 0.4% | 93.66 ± 2.0% | not timed | not timed | 205.66 ± 0.3% | | 1.00 | 4.06 | 2.19 |
| 12-dictionary/compile-single | 1 | 0.39 ± 1.9% | not timed | not timed | 0.08 ± 1.3% | 0.12 ± 14.7% | not timed | not timed | 0.39 ± 3.1% | | 1.00 | 5.07 | 3.37 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.86 ± 0.3% | not timed | not timed | 8.46 ± 0.3% | 0.70 ± 13.5% | not timed | not timed | 10.25 ± 0.4% | | 0.96 | 1.17 | 14.00 |
| dictionary/search/english-10 | 690 | 467.29 ± 6.4% | not timed | not timed | 250.89 ± 3.5% | 0.01 ± 0.4% | not timed | not timed | 478.47 ± 6.8% | | 0.98 | 1.86 | 41171.94 |
| dictionary/search/english-15 | 15 | 582.63 ± 3.8% | not timed | not timed | 546.98 ± 1.5% | 0.56 ± 1.4% | not timed | not timed | 582.02 ± 1.4% | | 1.00 | 1.07 | 1047.62 |
| folly/awyer-inn-busted | 1 | 32992.26 ± 0.3% | not timed | not timed | 148.94 ± 0.1% | 56.10 ± 0.1% | not timed | not timed | 32989.01 ± 0.3% | | 1.00 | 221.52 | 588.06 |
| folly/literal-never-match-rare | 0 | 24445.51 ± 0.7% | not timed | not timed | 20327.49 ± 0.8% | 38752.37 ± 0.3% | not timed | not timed | 24504.78 ± 0.5% | | 1.00 | 1.20 | 0.63 |
| folly/literal-never-match-frequent | 0 | 14691.11 ± 6.8% | not timed | not timed | 20280.39 ± 0.2% | 2027.81 ± 2.0% | not timed | not timed | 14879.81 ± 6.0% | | 0.99 | 0.72 | 7.24 |
| folly/literal-never-match-tricksy | 1 | 11223.18 ± 0.0% | not timed | not timed | 5901.95 ± 0.1% | 2903.33 ± 0.1% | not timed | not timed | 11228.72 ± 0.0% | | 1.00 | 1.90 | 3.87 |
| grep/every-line | 239963 | 1486.65 ± 2.2% | not timed | not timed | 1034.16 ± 0.2% | 421.16 ± 16.5% | not timed | not timed | 1486.01 ± 0.6% | | 1.00 | 1.44 | 3.53 |
| grep/long-words-ascii | 5073 | 584.45 ± 0.7% | not timed | not timed | 495.69 ± 0.3% | 59.60 ± 6.8% | not timed | not timed | 584.17 ± 0.2% | | 1.00 | 1.18 | 9.81 |
| imported/leipzig/twain | 811 | 22248.67 ± 2.0% | not timed | not timed | 19670.81 ± 0.8% | 12213.58 ± 10.2% | not timed | not timed | 22388.21 ± 0.9% | | 0.99 | 1.13 | 1.82 |
| imported/leipzig/twain-insensitive | 965 | 9169.78 ± 5.7% | not timed | not timed | 3913.95 ± 1.8% | 52.31 ± 0.2% | not timed | not timed | 9575.91 ± 3.5% | | 0.96 | 2.34 | 175.29 |
| imported/leipzig/shing | 1540 | 16230.39 ± 4.7% | not timed | not timed | 14047.00 ± 1.6% | 44.40 ± 0.1% | not timed | not timed | 16937.88 ± 9.0% | | 0.96 | 1.16 | 365.56 |
| imported/leipzig/huck-saw | 262 | 7362.17 ± 6.5% | not timed | not timed | 5002.44 ± 2.7% | 40.95 ± 5.9% | not timed | not timed | 7709.30 ± 11.6% | | 0.95 | 1.47 | 179.79 |
| imported/leipzig/word-ending-nn | 262 | 617.88 ± 0.6% | not timed | not timed | 593.59 ± 0.6% | 33.47 ± 0.1% | not timed | not timed | 615.76 ± 0.7% | | 1.00 | 1.04 | 18.46 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11489.87 ± 1.7% | not timed | not timed | 4644.77 ± 1.3% | 14.22 ± 0.1% | not timed | not timed | 11630.31 ± 2.6% | | 0.99 | 2.47 | 808.05 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7271.46 ± 5.2% | not timed | not timed | 5087.73 ± 1.9% | 22.02 ± 6.0% | not timed | not timed | 7523.11 ± 6.3% | | 0.97 | 1.43 | 330.22 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4000.97 ± 2.4% | not timed | not timed | 506.84 ± 1.0% | 14.21 ± 0.1% | not timed | not timed | 3994.53 ± 2.8% | | 1.00 | 7.89 | 281.50 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7013.93 ± 3.4% | not timed | not timed | 593.06 ± 0.4% | 14.63 ± 0.0% | not timed | not timed | 7068.73 ± 3.9% | | 0.99 | 11.83 | 479.44 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6863.73 ± 3.9% | not timed | not timed | 594.90 ± 0.5% | 12.30 ± 0.3% | not timed | not timed | 6998.64 ± 4.1% | | 0.98 | 11.54 | 558.22 |
| imported/leipzig/tom-river | 2 | 6286.78 ± 3.3% | not timed | not timed | 4972.75 ± 0.7% | 41.76 ± 0.1% | not timed | not timed | 6375.57 ± 3.3% | | 0.99 | 1.26 | 150.54 |
| imported/leipzig/ing | 78424 | 608.68 ± 0.8% | not timed | not timed | 549.93 ± 0.4% | 35.67 ± 4.4% | not timed | not timed | 608.94 ± 0.5% | | 1.00 | 1.11 | 17.07 |
| imported/leipzig/ing-whitespace | 55248 | 1929.40 ± 1.8% | not timed | not timed | 2238.37 ± 0.9% | 27.10 ± 4.3% | not timed | not timed | 1936.88 ± 0.9% | | 1.00 | 0.86 | 71.19 |
| imported/leipzig/awyer-inn | 209 | 5997.89 ± 3.0% | not timed | not timed | 3995.37 ± 1.2% | 29.93 ± 0.0% | not timed | not timed | 6051.55 ± 2.2% | | 0.99 | 1.50 | 200.38 |
| imported/leipzig/quotes-bounded | 8886 | 2442.03 ± 2.0% | not timed | not timed | 3067.10 ± 1.0% | 48.77 ± 0.1% | not timed | not timed | 2449.22 ± 2.1% | | 1.00 | 0.80 | 50.07 |
| imported/leipzig/non-ascii-alternate | 2 | 11998.63 ± 3.0% | not timed | not timed | 5321.21 ± 1.9% | 67.11 ± 3.9% | not timed | not timed | 12268.30 ± 3.6% | | 0.98 | 2.25 | 178.79 |
| imported/leipzig/math-symbols | 69 | 2755.28 ± 1.6% | not timed | not timed | 596.29 ± 1.2% | 46.50 ± 0.7% | not timed | not timed | 2765.99 ± 0.5% | | 1.00 | 4.62 | 59.26 |
| imported/leipzig/bounded-strings-ending-z | 0 | 603.81 ± 0.4% | not timed | not timed | 595.40 ± 0.3% | 30.80 ± 0.1% | not timed | not timed | 599.65 ± 0.5% | | 1.01 | 1.01 | 19.60 |
| imported/lh3lh3-reb/uri | 17549 | 1175.38 ± 0.7% | not timed | not timed | 1202.35 ± 0.5% | 35.39 ± 2.2% | not timed | not timed | 1176.48 ± 0.3% | | 1.00 | 0.98 | 33.21 |
| imported/lh3lh3-reb/email | 15057 | 1557.93 ± 0.9% | not timed | not timed | 1256.43 ± 0.3% | 39.66 ± 2.5% | not timed | not timed | 1560.72 ± 0.8% | | 1.00 | 1.24 | 39.28 |
| imported/lh3lh3-reb/date | 668 | 1290.47 ± 0.9% | not timed | not timed | 1120.06 ± 0.1% | 59.66 ± 3.8% | not timed | not timed | 1293.43 ± 0.6% | | 1.00 | 1.15 | 21.63 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 767.18 ± 0.2% | not timed | not timed | 441.11 ± 0.3% | 19.97 ± 1.3% | not timed | not timed | 766.44 ± 0.3% | | 1.00 | 1.74 | 38.41 |
| imported/mariomka/email | 92 | 31910.82 ± 1.6% | not timed | not timed | 33263.75 ± 0.7% | 42.43 ± 0.3% | not timed | not timed | 32383.50 ± 1.6% | | 0.99 | 0.96 | 752.09 |
| imported/mariomka/uri | 5301 | 6157.56 ± 1.8% | not timed | not timed | 6378.53 ± 1.0% | 42.64 ± 0.2% | not timed | not timed | 6200.65 ± 1.5% | | 0.99 | 0.97 | 144.39 |
| imported/mariomka/ip | 5 | 2923.22 ± 3.5% | not timed | not timed | 2980.14 ± 0.6% | 27.65 ± 0.9% | not timed | not timed | 2920.87 ± 5.2% | | 1.00 | 0.98 | 105.73 |
| imported/rsc/no-exponential | 0 | 818.62 ± 0.1% | not timed | not timed | 363.66 ± 0.2% | 29.14 ± 0.1% | not timed | not timed | 820.07 ± 0.1% | | 1.00 | 2.25 | 28.09 |
| imported/rsc/literal | 1 | 3038.33 ± 6.1% | not timed | not timed | 1716.86 ± 0.3% | 258.85 ± 9.0% | not timed | not timed | 3050.31 ± 4.9% | | 1.00 | 1.77 | 11.74 |
| imported/rsc/not-literal | 2 | 1191.55 ± 1.4% | not timed | not timed | 956.04 ± 0.1% | 59.23 ± 10.6% | not timed | not timed | 1186.01 ± 0.1% | | 1.00 | 1.25 | 20.12 |
| imported/rsc/match-class | 1 | 2295.56 ± 1.2% | not timed | not timed | 2113.61 ± 0.0% | 75.95 ± 15.2% | not timed | not timed | 2274.79 ± 0.2% | | 1.01 | 1.09 | 30.22 |
| imported/rsc/match-class-in-range | 1 | 2296.61 ± 0.2% | not timed | not timed | 2690.71 ± 0.2% | 78.12 ± 8.5% | not timed | not timed | 2306.20 ± 1.2% | | 1.00 | 0.85 | 29.40 |
| imported/rsc/match-class-unicode | 1 | 590.21 ± 0.7% | not timed | not timed | 511.30 ± 0.1% | 86.65 ± 0.6% | not timed | not timed | 591.84 ± 0.4% | | 1.00 | 1.15 | 6.81 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1854.18 ± 0.5% | not timed | not timed | 1006.55 ± 0.1% | 310.49 ± 0.6% | not timed | not timed | 1836.81 ± 0.3% | | 1.01 | 1.84 | 5.97 |
| imported/rsc/anchored-literal-long-non-match | 0 | 27771.14 ± 0.3% | not timed | not timed | 15099.93 ± 0.1% | 4649.94 ± 0.5% | not timed | not timed | 27688.06 ± 0.3% | | 1.00 | 1.84 | 5.97 |
| imported/rsc/anchored-literal-short-match | 4 | 928.78 ± 9.5% | not timed | not timed | 502.87 ± 0.2% | 108.24 ± 9.1% | not timed | not timed | 933.24 ± 8.2% | | 1.00 | 1.85 | 8.58 |
| imported/rsc/anchored-literal-long-match | 4 | 13138.19 ± 7.4% | not timed | not timed | 7515.23 ± 0.1% | 1634.88 ± 7.9% | not timed | not timed | 13965.83 ± 8.3% | | 0.94 | 1.75 | 8.04 |
| imported/rsc/one-pass-short | 17 | 511.63 ± 6.9% | not timed | not timed | 228.98 ± 0.2% | 42.12 ± 16.5% | not timed | not timed | 514.17 ± 0.3% | | 1.00 | 2.23 | 12.15 |
| imported/rsc/one-pass-short-not | 17 | 306.19 ± 2.4% | not timed | not timed | 252.58 ± 0.3% | 36.79 ± 12.1% | not timed | not timed | 311.19 ± 1.7% | | 0.98 | 1.21 | 8.32 |
| imported/rsc/one-pass-long-prefix | 26 | 472.15 ± 5.1% | not timed | not timed | 290.99 ± 0.3% | 125.86 ± 13.5% | not timed | not timed | 483.86 ± 1.7% | | 0.98 | 1.62 | 3.75 |
| imported/rsc/one-pass-long-prefix-not | 26 | 483.22 ± 6.1% | not timed | not timed | 288.58 ± 0.3% | 88.02 ± 11.2% | not timed | not timed | 481.45 ± 1.9% | | 1.00 | 1.67 | 5.49 |
| imported/rsc/long-needle1 | 31 | 24547.04 ± 0.1% | not timed | not timed | 20286.69 ± 0.0% | 5.09 ± 0.6% | not timed | not timed | 24550.62 ± 0.1% | | 1.00 | 1.21 | 4820.86 |
| imported/rsc/long-needle2 | 31 | 24573.39 ± 0.3% | not timed | not timed | 297.89 ± 0.1% | 5.09 ± 0.4% | not timed | not timed | 24580.96 ± 0.1% | | 1.00 | 82.49 | 4830.76 |
| imported/rsc/easy0-32 | 26 | 1778.39 ± 1.9% | not timed | not timed | 1779.30 ± 0.1% | 177.82 ± 11.7% | not timed | not timed | 1797.05 ± 0.2% | | 0.99 | 1.00 | 10.00 |
| imported/rsc/easy0-1k | 26 | 15772.14 ± 1.5% | not timed | not timed | 13246.69 ± 0.1% | 2702.48 ± 28.0% | not timed | not timed | 15765.60 ± 1.8% | | 1.00 | 1.19 | 5.84 |
| imported/rsc/easy0-32k | 26 | 24331.44 ± 0.1% | not timed | not timed | 20085.03 ± 0.1% | 21846.55 ± 13.9% | not timed | not timed | 24322.87 ± 1.2% | | 1.00 | 1.21 | 1.11 |
| imported/rsc/easy0-1mb | 26 | 24736.54 ± 0.1% | not timed | not timed | 20415.76 ± 0.1% | 39505.66 ± 9.6% | not timed | not timed | 24735.90 ± 1.2% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 887.18 ± 2.5% | not timed | not timed | 685.69 ± 0.1% | 175.54 ± 8.7% | not timed | not timed | 895.87 ± 1.9% | | 0.99 | 1.29 | 5.05 |
| imported/rsc/easy1-1k | 19 | 18008.48 ± 8.9% | not timed | not timed | 14108.56 ± 0.2% | 3006.20 ± 6.2% | not timed | not timed | 18330.06 ± 0.6% | | 0.98 | 1.28 | 5.99 |
| imported/rsc/easy1-32k | 19 | 572239.44 ± 1.9% | not timed | not timed | 439839.23 ± 0.1% | 23163.31 ± 14.3% | not timed | not timed | 575711.72 ± 0.1% | | 0.99 | 1.30 | 24.70 |
| imported/rsc/easy1-1mb | 19 | 18358832.40 ± 0.1% | not timed | not timed | 14153051.50 ± 0.2% | 39605.79 ± 0.0% | not timed | not timed | 18466385.03 ± 0.0% | | 0.99 | 1.30 | 463.54 |
| imported/rsc/medium-32 | 27 | 814.88 ± 2.4% | not timed | not timed | 671.50 ± 0.1% | 91.77 ± 8.4% | not timed | not timed | 812.47 ± 1.8% | | 1.00 | 1.21 | 8.88 |
| imported/rsc/medium-1k | 27 | 14508.94 ± 1.3% | not timed | not timed | 11944.00 ± 0.1% | 92.02 ± 4.2% | not timed | not timed | 14531.44 ± 0.3% | | 1.00 | 1.21 | 157.67 |
| imported/rsc/medium-32k | 27 | 454053.18 ± 0.6% | not timed | not timed | 374423.78 ± 0.1% | 64.24 ± 0.1% | not timed | not timed | 452555.06 ± 0.2% | | 1.00 | 1.21 | 7068.19 |
| imported/rsc/medium-1mb | 27 | 14507617.54 ± 0.3% | not timed | not timed | 11975819.29 ± 0.2% | 64.37 ± 0.1% | not timed | not timed | 14506888.08 ± 0.3% | | 1.00 | 1.21 | 225388.97 |
| imported/rsc/hard-32 | 58 | 435.41 ± 1.6% | not timed | not timed | 405.04 ± 0.1% | 63.51 ± 7.6% | not timed | not timed | 436.31 ± 0.1% | | 1.00 | 1.07 | 6.86 |
| imported/rsc/hard-1k | 27 | 14048.09 ± 0.2% | not timed | not timed | 12062.16 ± 0.2% | 52.52 ± 0.1% | not timed | not timed | 14052.34 ± 0.1% | | 1.00 | 1.16 | 267.50 |
| imported/rsc/hard-32k | 27 | 438676.10 ± 0.2% | not timed | not timed | 380260.56 ± 0.2% | 39.18 ± 0.1% | not timed | not timed | 442002.55 ± 0.1% | | 0.99 | 1.15 | 11196.22 |
| imported/rsc/hard-1mb | 51 | 8681499.64 ± 0.0% | not timed | not timed | 8068556.15 ± 0.1% | 39.21 ± 0.2% | not timed | not timed | 8642751.51 ± 0.0% | | 1.00 | 1.08 | 221417.41 |
| imported/rsc/reallyhard0-32 | 58 | 296.09 ± 2.1% | not timed | not timed | 255.63 ± 0.1% | 63.50 ± 9.3% | not timed | not timed | 296.61 ± 0.3% | | 1.00 | 1.16 | 4.66 |
| imported/rsc/reallyhard0-1k | 27 | 613.89 ± 0.3% | not timed | not timed | 571.98 ± 0.4% | 52.36 ± 0.1% | not timed | not timed | 595.35 ± 1.4% | | 1.03 | 1.07 | 11.72 |
| imported/rsc/reallyhard0-32k | 27 | 622.19 ± 0.3% | not timed | not timed | 596.31 ± 0.1% | 39.15 ± 0.1% | not timed | not timed | 617.49 ± 0.1% | | 1.01 | 1.04 | 15.89 |
| imported/rsc/reallyhard0-1mb | 51 | 609.63 ± 0.1% | not timed | not timed | 599.54 ± 0.2% | 39.23 ± 0.1% | not timed | not timed | 598.01 ± 0.3% | | 1.02 | 1.02 | 15.54 |
| imported/rsc/reallyreallyhard0-32 | 47 | 345.38 ± 1.6% | not timed | not timed | 215.95 ± 0.2% | 80.56 ± 8.7% | not timed | not timed | 344.31 ± 1.6% | | 1.00 | 1.60 | 4.29 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8101.42 ± 0.3% | not timed | not timed | 6698.31 ± 1.3% | 44.30 ± 8.2% | not timed | not timed | 8127.37 ± 2.1% | | 1.00 | 1.21 | 182.86 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23246.10 ± 0.1% | not timed | not timed | 19210.60 ± 0.1% | 33.27 ± 0.2% | not timed | not timed | 23249.77 ± 0.0% | | 1.00 | 1.21 | 698.64 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24663.27 ± 0.1% | not timed | not timed | 20324.29 ± 0.0% | 33.32 ± 0.1% | not timed | not timed | 24670.91 ± 0.2% | | 1.00 | 1.21 | 740.21 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 332.07 ± 5.6% | not timed | not timed | 239.14 ± 0.1% | 80.05 ± 6.8% | not timed | not timed | 336.93 ± 1.5% | | 0.99 | 1.39 | 4.15 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6951.45 ± 0.1% | not timed | not timed | 7221.32 ± 0.1% | 44.55 ± 0.1% | not timed | not timed | 6930.06 ± 0.0% | | 1.00 | 0.96 | 156.05 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22851.49 ± 0.0% | not timed | not timed | 19233.74 ± 0.0% | 33.32 ± 0.2% | not timed | not timed | 22883.05 ± 0.0% | | 1.00 | 1.19 | 685.82 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24615.58 ± 0.0% | not timed | not timed | 20331.71 ± 0.1% | 33.35 ± 0.2% | not timed | not timed | 24617.80 ± 0.1% | | 1.00 | 1.21 | 738.01 |
| imported/sherlock/name-sherlock | 776 | 22286.80 ± 2.4% | not timed | not timed | 19065.32 ± 0.1% | 11380.26 ± 16.2% | not timed | not timed | 22297.55 ± 2.0% | | 1.00 | 1.17 | 1.96 |
| imported/sherlock/name-holmes | 2766 | 16047.37 ± 1.3% | not timed | not timed | 16462.80 ± 0.2% | 4035.43 ± 3.0% | not timed | not timed | 16242.08 ± 1.3% | | 0.99 | 0.97 | 3.98 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22405.16 ± 1.8% | not timed | not timed | 19158.21 ± 0.1% | 10162.58 ± 17.3% | not timed | not timed | 22413.91 ± 1.7% | | 1.00 | 1.17 | 2.20 |
| imported/sherlock/name-sherlock-casei | 816 | 15140.49 ± 0.1% | not timed | not timed | 3865.64 ± 0.1% | 42.04 ± 0.1% | not timed | not timed | 15141.91 ± 0.1% | | 1.00 | 3.92 | 360.17 |
| imported/sherlock/name-holmes-casei | 2802 | 10646.73 ± 0.1% | not timed | not timed | 3310.74 ± 0.2% | 52.79 ± 0.4% | not timed | not timed | 10653.64 ± 0.1% | | 1.00 | 3.22 | 201.70 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12909.01 ± 0.0% | not timed | not timed | 3833.43 ± 0.0% | 41.99 ± 0.1% | not timed | not timed | 12910.28 ± 0.1% | | 1.00 | 3.37 | 307.46 |
| imported/sherlock/name-whitespace | 1461 | 18024.44 ± 1.1% | not timed | not timed | 15964.72 ± 0.1% | 9442.71 ± 18.5% | not timed | not timed | 17998.41 ± 7.3% | | 1.00 | 1.13 | 1.91 |
| imported/sherlock/name-alt1 | 1142 | 11435.84 ± 2.3% | not timed | not timed | 19777.35 ± 1.2% | 5671.00 ± 16.6% | not timed | not timed | 11426.81 ± 0.3% | | 1.00 | 0.58 | 2.02 |
| imported/sherlock/name-alt2 | 3542 | 9672.09 ± 0.1% | not timed | not timed | 3698.53 ± 0.1% | 41.94 ± 1.0% | not timed | not timed | 9670.30 ± 0.0% | | 1.00 | 2.62 | 230.61 |
| imported/sherlock/name-alt3 | 4507 | 6489.75 ± 0.9% | not timed | not timed | 3596.36 ± 0.1% | 13.29 ± 4.2% | not timed | not timed | 6493.92 ± 0.2% | | 1.00 | 1.80 | 488.49 |
| imported/sherlock/name-alt3-casei | 4593 | 2103.10 ± 10.0% | not timed | not timed | 332.81 ± 0.6% | 8.61 ± 0.1% | not timed | not timed | 2109.08 ± 5.4% | | 1.00 | 6.32 | 244.21 |
| imported/sherlock/name-alt4 | 3686 | 7299.22 ± 0.3% | not timed | not timed | 3931.23 ± 0.1% | 42.87 ± 22.3% | not timed | not timed | 7292.55 ± 1.8% | | 1.00 | 1.86 | 170.25 |
| imported/sherlock/name-alt4-casei | 4254 | 4134.38 ± 3.2% | not timed | not timed | 2883.30 ± 0.6% | 25.19 ± 0.3% | not timed | not timed | 4138.87 ± 1.6% | | 1.00 | 1.43 | 164.14 |
| imported/sherlock/name-alt5 | 4028 | 6788.64 ± 0.0% | not timed | not timed | 3651.24 ± 0.5% | 29.79 ± 3.8% | not timed | not timed | 6789.03 ± 0.1% | | 1.00 | 1.86 | 227.87 |
| imported/sherlock/name-alt5-casei | 4104 | 5009.49 ± 2.3% | not timed | not timed | 2409.93 ± 0.2% | 18.34 ± 0.3% | not timed | not timed | 5015.02 ± 0.9% | | 1.00 | 2.08 | 273.10 |
| imported/sherlock/no-match-uncommon | 0 | 24737.60 ± 0.0% | not timed | not timed | 20397.33 ± 0.1% | 36119.89 ± 0.2% | not timed | not timed | 24738.68 ± 0.2% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23300.94 ± 0.1% | not timed | not timed | 20397.49 ± 0.1% | 1220.87 ± 2.2% | not timed | not timed | 23297.60 ± 0.1% | | 1.00 | 1.14 | 19.09 |
| imported/sherlock/no-match-really-common | 0 | 18789.26 ± 0.1% | not timed | not timed | 20067.74 ± 2.3% | 1224.28 ± 0.7% | not timed | not timed | 18795.04 ± 0.0% | | 1.00 | 0.94 | 15.35 |
| imported/sherlock/the-lower | 21654 | 2317.95 ± 2.8% | not timed | not timed | 2895.20 ± 1.8% | 288.64 ± 23.9% | not timed | not timed | 2331.36 ± 2.4% | | 0.99 | 0.80 | 8.03 |
| imported/sherlock/the-upper | 2223 | 13333.42 ± 2.2% | not timed | not timed | 14995.66 ± 1.5% | 3041.84 ± 18.5% | not timed | not timed | 13417.50 ± 0.5% | | 0.99 | 0.89 | 4.38 |
| imported/sherlock/the-casei | 23961 | 2026.28 ± 3.2% | not timed | not timed | 1372.10 ± 1.4% | 47.97 ± 20.7% | not timed | not timed | 2033.83 ± 8.0% | | 1.00 | 1.48 | 42.24 |
| imported/sherlock/everything-greedy | 581881 | 312.36 ± 0.6% | not timed | not timed | 192.33 ± 0.1% | 35.44 ± 40.7% | not timed | not timed | 312.65 ± 0.5% | | 1.00 | 1.62 | 8.81 |
| imported/sherlock/everything-greedy-nl | 594933 | 508.81 ± 0.2% | not timed | not timed | 244.46 ± 0.0% | 45.06 ± 0.5% | not timed | not timed | 507.70 ± 0.3% | | 1.00 | 2.08 | 11.29 |
| imported/sherlock/letters | 447175 | 64.82 ± 6.6% | not timed | not timed | 36.63 ± 0.2% | 6.41 ± 37.6% | not timed | not timed | 65.36 ± 1.3% | | 0.99 | 1.77 | 10.11 |
| imported/sherlock/letters-upper | 14180 | 471.68 ± 6.0% | not timed | not timed | 366.03 ± 0.4% | 35.40 ± 29.2% | not timed | not timed | 474.05 ± 0.3% | | 1.00 | 1.29 | 13.32 |
| imported/sherlock/letters-lower | 432995 | 66.00 ± 2.0% | not timed | not timed | 37.71 ± 0.4% | 7.01 ± 1.3% | not timed | not timed | 66.42 ± 0.4% | | 0.99 | 1.75 | 9.41 |
| imported/sherlock/words | 447639 | 109.49 ± 0.4% | not timed | not timed | 87.52 ± 0.2% | 18.59 ± 14.8% | not timed | not timed | 109.49 ± 0.6% | | 1.00 | 1.25 | 5.89 |
| imported/sherlock/before-holmes | 4073 | 11974.58 ± 0.1% | not timed | not timed | 10794.90 ± 0.1% | 31.31 ± 0.2% | not timed | not timed | 11985.95 ± 0.1% | | 1.00 | 1.11 | 382.48 |
| imported/sherlock/before-after-holmes | 2593 | 12022.37 ± 0.1% | not timed | not timed | 11862.95 ± 0.1% | 31.33 ± 0.4% | not timed | not timed | 12003.80 ± 0.2% | | 1.00 | 1.01 | 383.78 |
| imported/sherlock/holmes-cochar-watson | 150 | 5936.71 ± 1.0% | not timed | not timed | 3485.11 ± 0.1% | 41.25 ± 3.8% | not timed | not timed | 5956.37 ± 1.2% | | 1.00 | 1.70 | 143.92 |
| imported/sherlock/holmes-coword-watson | 14309 | 1157.64 ± 0.8% | not timed | not timed | 1108.71 ± 0.3% | 9.00 ± 0.3% | not timed | not timed | 1154.31 ± 0.1% | | 1.00 | 1.04 | 128.69 |
| imported/sherlock/quotes | 14437 | 1741.96 ± 3.3% | not timed | not timed | 1895.28 ± 1.8% | 45.24 ± 0.3% | not timed | not timed | 1740.35 ± 2.0% | | 1.00 | 0.92 | 38.50 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20181.27 ± 0.1% | not timed | not timed | 17312.67 ± 0.1% | 50.01 ± 1.5% | not timed | not timed | 19979.88 ± 0.1% | | 1.01 | 1.17 | 403.54 |
| imported/sherlock/word-ending-n | 35297 | 506.47 ± 2.1% | not timed | not timed | 405.22 ± 1.8% | 31.97 ± 22.0% | not timed | not timed | 506.13 ± 2.7% | | 1.00 | 1.25 | 15.84 |
| imported/sherlock/repeated-class-negation | 2130 | 15729.09 ± 0.4% | not timed | not timed | 14014.54 ± 0.0% | 14.39 ± 0.1% | not timed | not timed | 15739.01 ± 0.5% | | 1.00 | 1.12 | 1092.82 |
| imported/sherlock/ing-suffix | 20547 | 580.06 ± 1.2% | not timed | not timed | 507.76 ± 0.9% | 36.74 ± 16.0% | not timed | not timed | 581.04 ± 0.4% | | 1.00 | 1.14 | 15.79 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1907.50 ± 3.0% | not timed | not timed | 3164.29 ± 1.1% | 27.06 ± 2.1% | not timed | not timed | 1918.56 ± 2.2% | | 0.99 | 0.60 | 70.50 |
| opt/accelerate/whole-line | 239963 | 534.64 ± 0.5% | not timed | not timed | 406.97 ± 0.2% | 104.17 ± 15.9% | not timed | not timed | 534.36 ± 0.4% | | 1.00 | 1.31 | 5.13 |
| opt/accelerate/non-dna | 16745 | 426.35 ± 3.2% | not timed | not timed | 408.21 ± 0.1% | 40.16 ± 22.0% | not timed | not timed | 429.56 ± 0.2% | | 0.99 | 1.04 | 10.62 |
| opt/backtrack/words-english | 40536 | 188.87 ± 1.2% | not timed | not timed | 116.69 ± 0.2% | 26.72 ± 8.1% | not timed | not timed | 189.49 ± 1.7% | | 1.00 | 1.62 | 7.07 |
| opt/fixed-length/too-small-ascii | 0 | 1545.01 ± 5.1% | not timed | not timed | 701.20 ± 0.3% | 100.27 ± 0.8% | not timed | not timed | 1554.31 ± 2.9% | | 0.99 | 2.20 | 15.41 |
| opt/fixed-length/too-big-ascii | 0 | 13452.81 ± 0.7% | not timed | not timed | 5872.42 ± 0.2% | 167.31 ± 0.3% | not timed | not timed | 13406.86 ± 1.7% | | 1.00 | 2.29 | 80.41 |
| opt/fixed-length/go33484-1 | 0 | 2576203.60 ± 0.8% | not timed | not timed | 1146081.80 ± 0.1% | 84014.94 ± 0.6% | not timed | not timed | 2607612.34 ± 0.9% | | 0.99 | 2.25 | 30.66 |
| opt/fixed-length/go33484-2 | 0 | 2571918.89 ± 0.6% | not timed | not timed | 1133614.43 ± 0.3% | 39699.26 ± 0.5% | not timed | not timed | 2606846.83 ± 0.4% | | 0.99 | 2.27 | 64.79 |
| opt/fixed-length/go33484-3 | 0 | 259921.21 ± 2.5% | not timed | not timed | 113857.27 ± 0.0% | 976.78 ± 0.6% | not timed | not timed | 259637.71 ± 0.8% | | 1.00 | 2.28 | 266.10 |
| opt/literal-alt/one-pattern | 1 | 641.90 ± 4.0% | not timed | not timed | 565.11 ± 0.1% | 0.57 ± 0.3% | not timed | not timed | 645.71 ± 2.0% | | 0.99 | 1.14 | 1124.21 |
| opt/onepass/fn-predicate | 916 | 478.85 ± 0.2% | not timed | not timed | 379.34 ± 0.2% | 252.40 ± 16.3% | not timed | not timed | 481.36 ± 0.4% | | 0.99 | 1.26 | 1.90 |
| opt/onepass/first-three-words-english | 35128 | 255.54 ± 2.1% | not timed | not timed | 240.34 ± 0.2% | 100.81 ± 9.7% | not timed | not timed | 258.90 ± 4.8% | | 0.99 | 1.06 | 2.53 |
| opt/prefilter/literal-english | 1 | 23812.63 ± 0.1% | not timed | not timed | 20395.95 ± 0.1% | 17550.91 ± 0.1% | not timed | not timed | 23817.88 ± 0.1% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 14000.53 ± 0.1% | not timed | not timed | 4082.78 ± 0.0% | 42.30 ± 0.1% | not timed | not timed | 14004.02 ± 0.1% | | 1.00 | 3.43 | 331.01 |
| opt/prefilter/literal-russian | 1 | 24693.48 ± 0.1% | not timed | not timed | 20387.00 ± 0.0% | 3168.05 ± 0.0% | not timed | not timed | 24696.80 ± 0.2% | | 1.00 | 1.21 | 7.79 |
| opt/prefilter/literal-casei-russian | 1 | 8134.63 ± 0.1% | not timed | not timed | 3797.50 ± 0.0% | 42.65 ± 0.1% | not timed | not timed | 8134.39 ± 0.2% | | 1.00 | 2.14 | 190.74 |
| opt/prefilter/rust-functions | 948 | 6742.20 ± 2.2% | not timed | not timed | 9916.53 ± 1.2% | 2122.28 ± 0.4% | not timed | not timed | 6820.04 ± 1.0% | | 0.99 | 0.68 | 3.18 |
| opt/reverse-anchored/word-end | 1 | 39330249.63 ± 0.2% | not timed | not timed | 24033295.97 ± 0.2% | 65.34 ± 1.1% | not timed | not timed | 39531918.52 ± 0.2% | | 0.99 | 1.64 | 601935.84 |
| opt/reverse-inner/holmes | 2593 | 12027.62 ± 0.4% | not timed | not timed | 11883.91 ± 0.4% | 31.11 ± 0.4% | not timed | not timed | 12005.10 ± 0.0% | | 1.00 | 1.01 | 386.67 |
| opt/reverse-inner/email | 47 | 44769.96 ± 0.8% | not timed | not timed | 43723.63 ± 0.2% | 41.44 ± 0.1% | not timed | not timed | 45036.44 ± 0.9% | | 0.99 | 1.02 | 1080.46 |
| opt/reverse-inner/factored-prefix | 3542 | 613.91 ± 0.6% | not timed | not timed | 577.88 ± 0.5% | 16.61 ± 0.6% | not timed | not timed | 614.85 ± 0.8% | | 1.00 | 1.06 | 36.97 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31312.06 ± 0.2% | not timed | not timed | 590.05 ± 0.5% | 97.68 ± 0.6% | not timed | not timed | 31341.31 ± 0.3% | | 1.00 | 53.07 | 320.57 |
| opt/reverse-inner/no-quadratic-forward | 0 | 692.62 ± 1.2% | not timed | not timed | 278.27 ± 1.1% | 31.04 ± 0.1% | not timed | not timed | 695.74 ± 1.7% | | 1.00 | 2.49 | 22.31 |
| opt/reverse-suffix/holmes | 4073 | 11969.95 ± 0.2% | not timed | not timed | 10798.15 ± 0.1% | 31.16 ± 0.4% | not timed | not timed | 11988.75 ± 0.1% | | 1.00 | 1.11 | 384.09 |
| opt/reverse-suffix/no-quadratic | 0 | 31278.65 ± 0.1% | not timed | not timed | 593.09 ± 0.5% | 97.62 ± 0.3% | not timed | not timed | 31315.58 ± 0.2% | | 1.00 | 52.74 | 320.42 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 214.00 ± 1.8% | not timed | not timed | 202.36 ± 0.0% | 17.83 ± 15.2% | not timed | not timed | 213.99 ± 8.9% | | 1.00 | 1.06 | 12.00 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 213.58 ± 1.7% | not timed | not timed | 203.20 ± 0.1% | 18.71 ± 15.6% | not timed | not timed | 208.22 ± 7.1% | | 1.03 | 1.05 | 11.41 |
| reported/i1095-word-repetition/unicode-search | 512 | 251.12 ± 23.0% | not timed | not timed | 0.75 ± 0.1% | 143.30 ± 8.6% | not timed | not timed | 254.69 ± 23.2% | | 0.99 | 336.72 | 1.75 |
| reported/i1095-word-repetition/ascii-search | 256 | 317.70 ± 0.7% | not timed | not timed | 292.72 ± 0.0% | 132.27 ± 0.2% | not timed | not timed | 316.36 ± 0.2% | | 1.00 | 1.09 | 2.40 |
| reported/i13-subset-regex/original-ascii | 4094 | 11525.52 ± 6.9% | not timed | not timed | 4658.94 ± 3.1% | 14.21 ± 0.1% | not timed | not timed | 11545.29 ± 5.2% | | 1.00 | 2.47 | 811.09 |
| reported/i13-subset-regex/original-unicode | 4094 | 10544.43 ± 3.9% | not timed | not timed | 326.19 ± 3.1% | 14.23 ± 0.2% | not timed | not timed | 10587.00 ± 5.7% | | 1.00 | 32.33 | 740.93 |
| reported/i13-subset-regex/big-ascii | 1955 | 10859.62 ± 1.5% | not timed | not timed | 89.64 ± 3.9% | 12.27 ± 0.1% | not timed | not timed | 10892.28 ± 1.8% | | 1.00 | 121.15 | 885.07 |
| reported/i13-subset-regex/big-unicode | 1955 | 10853.26 ± 1.5% | not timed | not timed | 16.12 ± 54.8% | 12.28 ± 0.0% | not timed | not timed | 10846.15 ± 2.4% | | 1.00 | 673.41 | 883.48 |
| reported/i13-subset-regex/huge-ascii | 55 | 10176.99 ± 1.3% | not timed | not timed | 15.27 ± 0.1% | 11.29 ± 0.1% | not timed | not timed | 10167.31 ± 4.6% | | 1.00 | 666.48 | 901.02 |
| reported/i13-subset-regex/huge-unicode | 55 | 10155.14 ± 1.4% | not timed | not timed | 15.34 ± 0.3% | 11.29 ± 0.0% | not timed | not timed | 10259.77 ± 2.2% | | 0.99 | 662.21 | 899.62 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.98 ± 0.0% | not timed | not timed | 15.23 ± 0.1% | 11.31 ± 1.0% | not timed | not timed | 7.99 ± 0.0% | | 1.00 | 0.52 | 0.71 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.94 ± 0.0% | not timed | not timed | 15.34 ± 0.4% | 11.30 ± 0.0% | not timed | not timed | 7.96 ± 0.1% | | 1.00 | 0.52 | 0.70 |
| reported/i787-keywords/ascii | 5674 | 591.82 ± 1.8% | not timed | not timed | 125.28 ± 0.4% | 8.95 ± 0.2% | not timed | not timed | 591.38 ± 0.9% | | 1.00 | 4.72 | 66.12 |
| reported/i787-keywords/opt-ascii | 5674 | 589.10 ± 1.5% | not timed | not timed | 308.48 ± 1.1% | 14.73 ± 0.1% | not timed | not timed | 587.52 ± 0.8% | | 1.00 | 1.91 | 40.00 |
| slow/quadratic-regex-1x | 100 | 8.36 ± 0.4% | not timed | not timed | 6.11 ± 0.2% | 0.06 ± 5.1% | not timed | not timed | 8.33 ± 5.3% | | 1.00 | 1.37 | 140.56 |
| slow/quadratic-regex-2x | 199 | 3.78 ± 0.1% | not timed | not timed | 3.05 ± 0.2% | 0.02 ± 0.3% | not timed | not timed | 3.77 ± 0.1% | | 1.00 | 1.24 | 246.07 |
| slow/quadratic-haystack-1x | 100 | 33.05 ± 2.3% | not timed | not timed | 12.32 ± 0.2% | 1.23 ± 7.9% | not timed | not timed | 33.12 ± 0.1% | | 1.00 | 2.68 | 26.86 |
| slow/quadratic-haystack-2x | 200 | 30.56 ± 0.2% | not timed | not timed | 6.15 ± 0.2% | 0.65 ± 6.5% | not timed | not timed | 30.47 ± 2.4% | | 1.00 | 4.97 | 46.78 |
| unicode/codepoints/any-one | 1112064 | 398.85 ± 0.9% | not timed | not timed | 260.62 ± 0.1% | 23.69 ± 2.9% | not timed | not timed | 397.93 ± 1.0% | | 1.00 | 1.53 | 16.83 |
| unicode/codepoints/any-all | 4382592 | 280.21 ± 0.3% | not timed | not timed | 260.59 ± 1.4% | 162.80 ± 0.3% | not timed | not timed | 280.18 ± 0.4% | | 1.00 | 1.08 | 1.72 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.46 ± 4.1% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 623.08 ± 0.6% | not timed | not timed | 594.76 ± 0.4% | 180.21 ± 2.2% | not timed | not timed | 624.64 ± 0.6% | | 1.00 | 1.05 | 3.46 |
| unicode/overlapping-words/ascii | 6156 | 63.48 ± 0.3% | not timed | not timed | 47.88 ± 0.4% | 5.20 ± 0.9% | not timed | not timed | 63.46 ± 0.3% | | 1.00 | 1.33 | 12.20 |
| unicode/overlapping-words/english | 6156 | 23.95 ± 2.8% | not timed | not timed | 3.68 ± 0.2% | 3.13 ± 1.1% | not timed | not timed | 20.83 ± 2.4% | | 1.15 | 6.50 | 7.65 |
| unicode/overlapping-words/russian | 5710 | 10.44 ± 4.5% | not timed | not timed | 3.29 ± 0.7% | 8.33 ± 10.3% | not timed | not timed | 9.31 ± 0.2% | | 1.12 | 3.17 | 1.25 |
| unicode/word/boundary-any-english | 450561 | 138.25 ± 1.3% | not timed | not timed | 86.43 ± 0.4% | 15.85 ± 8.2% | not timed | not timed | 139.92 ± 1.1% | | 0.99 | 1.60 | 8.72 |
| unicode/word/boundary-long-english | 3466 | 626.43 ± 0.6% | not timed | not timed | 581.88 ± 0.2% | 41.95 ± 0.1% | not timed | not timed | 625.59 ± 0.4% | | 1.00 | 1.08 | 14.93 |
| unicode/word/around-holmes-english | 27 | 22436.53 ± 0.0% | not timed | not timed | 20171.89 ± 0.2% | 29.10 ± 0.2% | not timed | not timed | 22444.08 ± 0.1% | | 1.00 | 1.11 | 771.03 |
| wild/bibleref/long | 874 | 592.53 ± 0.5% | not timed | not timed | 568.27 ± 0.4% | 9.28 ± 0.3% | not timed | not timed | 592.84 ± 0.4% | | 1.00 | 1.04 | 63.83 |
| wild/bibleref/short | 30 | 36.87 ± 2.5% | not timed | not timed | 37.12 ± 0.6% | 19.55 ± 8.4% | not timed | not timed | 36.98 ± 9.0% | | 1.00 | 0.99 | 1.89 |
| wild/bibleref/line | 874 | 560.64 ± 2.1% | not timed | not timed | 259.77 ± 0.2% | 11.14 ± 1.9% | not timed | not timed | 556.95 ± 0.3% | | 1.01 | 2.16 | 50.32 |
| wild/caddy/caddy | 6 | 555.45 ± 1.1% | not timed | not timed | 289.94 ± 0.1% | 81.59 ± 8.1% | not timed | not timed | 556.36 ± 2.1% | | 1.00 | 1.92 | 6.81 |
| wild/dot-star-capture/rust-src-tools | 6 | 1552.35 ± 0.9% | not timed | not timed | 387.18 ± 0.1% | 17.73 ± 0.1% | not timed | not timed | 1548.64 ± 0.4% | | 1.00 | 4.01 | 87.58 |
| wild/ruff/noqa | 84 | 545.92 ± 0.2% | not timed | not timed | 507.26 ± 0.2% | 22.70 ± 2.4% | not timed | not timed | 545.72 ± 0.2% | | 1.00 | 1.08 | 24.05 |
| wild/ruff/unnecessary-coding-comment | 16 | 1098.11 ± 0.7% | not timed | not timed | 753.76 ± 0.2% | 170.77 ± 12.1% | not timed | not timed | 1096.71 ± 1.1% | | 1.00 | 1.46 | 6.43 |
| wild/ruff/string-quote-prefix | 2972 | 1663.59 ± 1.8% | not timed | not timed | 478.87 ± 0.2% | 361.82 ± 26.2% | not timed | not timed | 1679.18 ± 1.9% | | 0.99 | 3.47 | 4.60 |
| wild/ruff/space-around-operator | 1224378 | 288.23 ± 2.2% | not timed | not timed | 230.64 ± 0.2% | 22.51 ± 2.4% | not timed | not timed | 287.62 ± 1.9% | | 1.00 | 1.25 | 12.80 |
| wild/ruff/shebang | 282 | 1167.81 ± 0.8% | not timed | not timed | 390.12 ± 0.7% | 135.45 ± 11.1% | not timed | not timed | 1169.96 ± 1.2% | | 1.00 | 2.99 | 8.62 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15870.27 ± 0.7% | not timed | not timed | 14543.31 ± 0.5% | 8461.70 ± 1.4% | not timed | not timed | 15868.60 ± 0.9% | | 1.00 | 1.09 | 1.88 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15271.07 ± 0.3% | not timed | not timed | 14095.32 ± 0.2% | 8091.10 ± 0.9% | not timed | not timed | 15275.18 ± 0.1% | | 1.00 | 1.08 | 1.89 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15504.41 ± 0.5% | not timed | not timed | 14429.96 ± 0.2% | 8281.03 ± 1.4% | not timed | not timed | 15488.65 ± 0.3% | | 1.00 | 1.07 | 1.87 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9729.45 ± 5.6% | not timed | not timed | 14485.34 ± 0.3% | 8279.23 ± 18.9% | not timed | not timed | 9785.34 ± 0.1% | | 0.99 | 0.67 | 1.18 |
| wild/url/search | 234965 | 487.61 ± 0.6% | not timed | not timed | 77.13 ± 18.9% | 3.01 ± 1.3% | not timed | not timed | 487.36 ± 27.0% | | 1.00 | 6.32 | 161.84 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 10.1% | not timed | not timed | 0.01 ± 5.0% | 0.01 ± 21.7% | not timed | not timed | 0.03 ± 2.2% | | 0.99 | 3.12 | 3.47 |
| dictionary/compile/english-15 | 1 | 0.39 ± 1.4% | not timed | not timed | 0.08 ± 0.2% | 0.13 ± 20.5% | not timed | not timed | 0.39 ± 2.5% | | 1.00 | 5.05 | 3.08 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.28 ± 13.1% | not timed | not timed | 0.02 ± 0.9% | 43.94 ± 12.4% | not timed | not timed | 0.28 ± 12.0% | | 0.99 | 12.70 | 0.0063 |
| reported/i1095-word-repetition/ascii-compile | 1 | 62.09 ± 3.0% | not timed | not timed | 12.59 ± 0.4% | 69.43 ± 20.9% | not timed | not timed | 61.99 ± 2.6% | | 1.00 | 4.93 | 0.89 |
| reported/i787-keywords/compile | 1 | 41.31 ± 3.0% | not timed | not timed | 2.61 ± 0.8% | 21.66 ± 30.3% | not timed | not timed | 41.41 ± 4.7% | | 1.00 | 15.83 | 1.91 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 413.63 ± 7.3% | not timed | not timed | 145.40 ± 0.4% | 700.70 ± 18.5% | not timed | not timed | 424.00 ± 1.9% | | 0.98 | 2.84 | 0.59 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 50.73 ± 6.4% | not timed | not timed | 4.91 ± 0.9% | 56.84 ± 8.5% | not timed | not timed | 52.13 ± 5.4% | | 0.97 | 10.34 | 0.89 |
| unicode/compile/one-letter | 53 | 7.93 ± 12.0% | not timed | not timed | 5.51 ± 0.7% | 80.28 ± 8.7% | not timed | not timed | 8.04 ± 3.2% | | 0.99 | 1.44 | 0.0987 |
| unicode/compile/fifty-letters | 1 | 1.30 ± 17.9% | not timed | not timed | 0.11 ± 1.0% | 80.20 ± 3.8% | not timed | not timed | 1.32 ± 12.5% | | 0.98 | 11.51 | 0.0162 |
| unicode/compile/fifty-letters-ascii | 1 | 268.28 ± 13.9% | not timed | not timed | 59.77 ± 0.2% | 247.20 ± 20.8% | not timed | not timed | 270.25 ± 14.8% | | 0.99 | 4.49 | 1.09 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 405.41 ± 4.3% | not timed | not timed | 44.85 ± 0.7% | 797.34 ± 10.5% | not timed | not timed | 417.88 ± 8.2% | | 0.97 | 9.04 | 0.51 |
| unicode/compile/match-every-line-ascii | 4 | 717.32 ± 3.0% | not timed | not timed | 183.64 ± 0.2% | 786.15 ± 2.1% | not timed | not timed | 728.45 ± 4.0% | | 0.98 | 3.91 | 0.91 |
| unicode/compile/negated-class-matches-codepoint | 1 | 358.11 ± 2.9% | not timed | not timed | 47.77 ± 0.3% | 1496.38 ± 15.2% | not timed | not timed | 367.80 ± 4.2% | | 0.97 | 7.50 | 0.24 |
| wild/bibleref/compile | 3 | 6.93 ± 3.8% | not timed | not timed | 2.38 ± 0.8% | 40.78 ± 11.5% | not timed | not timed | 7.13 ± 10.8% | | 0.97 | 2.91 | 0.17 |
| wild/url/compile | 1 | 0.70 ± 18.9% | not timed | not timed | 0.16 ± 0.3% | 0.57 ± 24.1% | not timed | not timed | 0.70 ± 1.0% | | 1.00 | 4.46 | 1.23 |

