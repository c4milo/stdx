# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261207.209.1 |
| CPU model | Neoverse-N2 |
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
| literal: a word | 217 | 19131.19 ± 2.1% | 10610.65 ± 0.6% | 28.80 ± 0.4% | 17935.27 ± 1.4% | 9177.00 ± 7.6% | 17.35 ± 0.3% | 85.91 ± 0.4% | 19109.43 ± 3.0% | 1.80 | 1.00 | 1.07 | 2.08 |
| literal: a word that is not there | 0 | 21705.29 ± 2.5% | 9763.28 ± 0.8% | 28.89 ± 0.6% | 19520.84 ± 2.1% | 28433.26 ± 2.3% | 17.09 ± 0.1% | 81.99 ± 0.3% | 21263.23 ± 2.9% | 2.22 | 1.02 | 1.11 | 0.76 |
| literal: one of four words | 661 | 6436.43 ± 0.2% | 1773.47 ± 0.4% | 15.54 ± 0.5% | 3941.37 ± 0.3% | 21.83 ± 0.1% | 5.45 ± 0.1% | 6.78 ± 0.3% | 6443.04 ± 0.3% | 3.63 | 1.00 | 1.63 | 294.82 |
| literal: a word in any case | 217 | 14207.48 ± 0.2% | 1898.96 ± 0.4% | 21.63 ± 0.3% | 3969.24 ± 0.1% | 38.04 ± 0.9% | refused | differs | 14184.67 ± 1.0% | 7.48 | 1.00 | 3.58 | 373.44 |
| literal: an href attribute | 33 | 15664.13 ± 1.6% | 610.00 ± 0.6% | 26.86 ± 0.5% | 17105.65 ± 2.5% | 2253.06 ± 0.6% | 13.12 ± 0.2% | 75.38 ± 0.4% | 15831.92 ± 1.2% | 25.68 | 0.99 | 0.92 | 6.95 |
| literal: a word, second text | 123 | 19507.44 ± 4.2% | 4514.39 ± 0.4% | 28.53 ± 0.4% | 18232.13 ± 2.2% | 7630.04 ± 9.3% | 20.03 ± 0.4% | 69.57 ± 0.1% | 19547.11 ± 1.7% | 4.32 | 1.00 | 1.07 | 2.56 |
| class: two capitalized words | 1331 | 1151.35 ± 0.5% | 601.81 ± 0.4% | 26.94 ± 0.3% | 585.61 ± 0.1% | 40.67 ± 2.4% | 14.74 ± 0.3% | 68.53 ± 0.6% | 1150.80 ± 0.2% | 1.91 | 1.00 | 1.97 | 28.31 |
| class: a word that ends in ing | 3399 | 576.30 ± 0.4% | 575.50 ± 0.4% | 18.51 ± 0.1% | 548.33 ± 0.4% | 29.63 ± 2.5% | 8.20 ± 0.1% | 18.25 ± 0.3% | 575.80 ± 0.3% | 1.00 | 1.00 | 1.05 | 19.45 |
| class: a word in capitals | 2332 | 1531.29 ± 0.2% | 606.87 ± 0.2% | 28.42 ± 0.1% | 572.57 ± 0.1% | 43.51 ± 13.7% | 17.15 ± 0.2% | 83.10 ± 0.3% | 1526.37 ± 0.2% | 2.52 | 1.00 | 2.67 | 35.19 |
| class: a number | 8288 | 2589.53 ± 0.9% | 846.78 ± 0.1% | 28.00 ± 0.3% | 1724.31 ± 0.2% | 41.48 ± 17.2% | 0.55 ± 0.1% | 56.94 ± 0.1% | 2594.60 ± 0.6% | 3.06 | 1.00 | 1.50 | 62.43 |
| class: two capitalized words, second text | 5359 | 522.07 ± 0.5% | 528.06 ± 0.3% | 24.35 ± 0.1% | 485.47 ± 0.1% | 34.23 ± 14.7% | 17.02 ± 0.1% | 63.70 ± 0.7% | 521.50 ± 0.2% | 0.99 | 1.00 | 1.08 | 15.25 |
| other: a word between two words | 6104 | 786.25 ± 0.2% | 600.41 ± 0.3% | 24.42 ± 0.2% | 738.18 ± 0.1% | 108.95 ± 12.4% | 11.19 ± 0.2% | 69.47 ± 0.3% | 786.06 ± 0.1% | 1.31 | 1.00 | 1.07 | 7.22 |
| other: a number before a unit, second text | 1481 | 6123.13 ± 1.3% | 1131.69 ± 0.4% | 27.20 ± 0.2% | 5659.75 ± 0.6% | 40.86 ± 16.1% | 18.07 ± 0.2% | 66.94 ± 0.3% | 6138.50 ± 0.5% | 5.41 | 1.00 | 1.08 | 149.87 |
| other: a heading's start tag | 110 | 14151.69 ± 2.1% | 743.51 ± 0.2% | 28.02 ± 0.3% | 1710.88 ± 0.2% | 1568.84 ± 6.1% | 16.13 ± 0.5% | 88.30 ± 0.3% | 14162.64 ± 1.0% | 19.03 | 1.00 | 8.27 | 9.02 |
| other: a whole word | 217 | 15965.31 ± 1.2% | 601.93 ± 0.3% | 28.91 ± 0.4% | 14458.38 ± 1.4% | 49.34 ± 0.3% | 13.24 ± 0.1% | 55.84 ± 0.1% | 16004.16 ± 2.3% | 26.52 | 1.00 | 1.10 | 323.61 |
| other: a line's first word, second text | 3716 | 2592.74 ± 0.5% | 592.35 ± 0.2% | 30.81 ± 0.3% | 1711.94 ± 0.3% | 62.10 ± 6.8% | refused | refused | 2608.47 ± 0.5% | 4.38 | 0.99 | 1.51 | 41.75 |
| other: fourteen octets before an x | 87 | 21353.83 ± 3.2% | 252.47 ± 0.3% | 7.53 ± 0.1% | 3986.07 ± 1.2% | 10.63 ± 0.1% | differs | 17.71 ± 0.1% | 21270.35 ± 6.8% | 84.58 | 1.00 | 5.36 | 2008.17 |
| other: a Greek word | 21815 | 528.00 ± 0.8% | 424.27 ± 0.1% | 38.68 ± 0.2% | 290.00 ± 0.2% | 44.59 ± 8.1% | differs | refused | 528.53 ± 0.8% | 1.24 | 1.00 | 1.82 | 11.84 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.60 ± 0.2% | 29.61 ± 0.1% | 1.01 ± 0.1% | 19.89 ± 0.2% | 2.77 ± 0.7% | differs | 4.01 ± 0.2% | 29.61 ± 0.2% | 1.00 | 1.00 | 1.49 | 10.69 |
| a UUID | 32895 | 24.85 ± 0.2% | 24.63 ± 0.2% | 0.83 ± 0.1% | 15.09 ± 0.1% | 3.10 ± 0.1% | 0.73 ± 0.3% | 3.60 ± 0.5% | 24.70 ± 0.1% | 1.01 | 1.01 | 1.65 | 8.03 |
| an IPv4 address | 33176 | 39.16 ± 0.4% | 39.11 ± 0.2% | 2.30 ± 0.2% | 29.46 ± 0.4% | 6.66 ± 0.1% | differs | 4.16 ± 0.1% | 39.14 ± 0.3% | 1.00 | 1.00 | 1.33 | 5.88 |
| a date and time | 32954 | 34.12 ± 0.2% | 33.91 ± 0.1% | 1.62 ± 0.2% | 21.50 ± 0.3% | 7.04 ± 0.2% | 1.25 ± 0.3% | 7.13 ± 0.1% | 34.18 ± 0.1% | 1.01 | 1.00 | 1.59 | 4.85 |
| a field path | 32606 | 33.03 ± 0.2% | 33.04 ± 0.2% | 1.14 ± 0.1% | 23.35 ± 0.5% | 3.51 ± 0.5% | differs | 2.91 ± 0.2% | 33.07 ± 0.1% | 1.00 | 1.00 | 1.41 | 9.41 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.06 ± 0.2% | 11.09 ± 0.4% | 11.13 ± 0.3% | 11.79 ± 0.1% | 4.96 ± 1.3% | 0.94 ± 0.4% | none | 11.10 ± 0.2% | 1.00 | 1.00 | 0.94 | 2.23 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 230.18 ± 0.1% | 230.00 ± 0.1% | 273.53 ± 0.0% | 87.53 ± 1.0% | 220.30 ± 1.2% | 488.91 ± 3.9% | 3754.31 ± 2.8% | 230.34 ± 0.1% | 1.00 | 1.00 | 2.63 | 1.04 |
| a UUID | 62 | 158.18 ± 0.3% | 158.15 ± 0.3% | 177.41 ± 0.3% | 46.36 ± 0.9% | 99.55 ± 0.5% | 192.31 ± 1.9% | 4530.44 ± 0.6% | 158.11 ± 0.3% | 1.00 | 1.00 | 3.41 | 1.59 |
| an IPv4 address | 29 | 417.24 ± 1.1% | 417.34 ± 0.5% | 580.71 ± 0.3% | 77.97 ± 0.1% | 130.25 ± 1.8% | 305.00 ± 0.8% | 7687.14 ± 0.3% | 417.96 ± 0.4% | 1.00 | 1.00 | 5.35 | 3.20 |
| a date and time | 56 | 283.68 ± 0.3% | 283.54 ± 0.2% | 351.12 ± 0.2% | 73.76 ± 0.2% | 136.36 ± 2.1% | 330.02 ± 0.4% | 4976.67 ± 0.6% | 283.94 ± 0.1% | 1.00 | 1.00 | 3.85 | 2.08 |
| a field path | 39 | 235.36 ± 0.4% | 235.28 ± 0.2% | 279.98 ± 0.4% | 79.93 ± 1.2% | 204.19 ± 1.5% | 490.71 ± 2.3% | 4853.39 ± 0.3% | 235.12 ± 0.4% | 1.00 | 1.00 | 2.94 | 1.15 |
| literal: a word | 7 | 570.59 ± 0.3% | 613.57 ± 0.4% | 1047.19 ± 0.7% | 516.98 ± 0.1% | 625.69 ± 2.8% | 945.92 ± 0.3% | 30868.97 ± 0.2% | 569.99 ± 0.4% | 0.93 | 1.00 | 1.10 | 0.91 |
| literal: a word that is not there | 8 | 539.46 ± 0.4% | 581.55 ± 0.5% | 974.94 ± 0.4% | 468.21 ± 0.3% | 600.62 ± 1.9% | 890.51 ± 0.4% | 29325.87 ± 0.2% | 537.97 ± 0.5% | 0.93 | 1.00 | 1.15 | 0.90 |
| literal: one of four words | 26 | 232.98 ± 0.2% | 352.79 ± 0.1% | 466.40 ± 0.2% | 50.37 ± 0.3% | 241.59 ± 3.4% | 376.95 ± 2.0% | 15719.60 ± 0.1% | 233.26 ± 0.2% | 0.66 | 1.00 | 4.63 | 0.96 |
| literal: a word in any case | 11 | 430.33 ± 0.2% | 458.63 ± 0.7% | 669.34 ± 0.2% | 15.33 ± 0.1% | 645.42 ± 3.1% | refused | 23669.65 ± 0.3% | 430.40 ± 0.1% | 0.94 | 1.00 | 28.06 | 0.67 |
| literal: an href attribute | 12 | 301.25 ± 0.3% | 310.38 ± 0.3% | 396.01 ± 0.6% | 45.38 ± 0.4% | 493.03 ± 1.2% | 779.36 ± 1.0% | 22052.21 ± 0.3% | 301.74 ± 0.6% | 0.97 | 1.00 | 6.64 | 0.61 |
| literal: a word, second text | 10 | 493.95 ± 0.3% | 538.97 ± 0.2% | 860.38 ± 0.1% | 421.16 ± 0.2% | 534.36 ± 2.1% | 813.01 ± 0.5% | 27412.61 ± 0.2% | 493.25 ± 0.3% | 0.92 | 1.00 | 1.17 | 0.92 |
| class: two capitalized words | 23 | 433.28 ± 0.8% | 459.60 ± 0.6% | 671.64 ± 0.5% | 102.85 ± 0.3% | 501.22 ± 1.4% | 765.17 ± 0.2% | 6376.44 ± 0.1% | 433.87 ± 0.4% | 0.94 | 1.00 | 4.21 | 0.86 |
| class: a word that ends in ing | 9 | 534.47 ± 0.2% | 593.63 ± 0.8% | 1025.14 ± 0.2% | 133.06 ± 0.7% | 754.85 ± 1.4% | 1114.75 ± 0.7% | 15950.30 ± 0.1% | 534.71 ± 0.2% | 0.90 | 1.00 | 4.02 | 0.71 |
| class: a word in capitals | 16 | 505.36 ± 0.3% | 541.52 ± 0.2% | 882.89 ± 0.1% | 138.41 ± 0.5% | 752.94 ± 1.2% | 1016.23 ± 0.6% | 8385.95 ± 0.1% | 505.28 ± 0.3% | 0.93 | 1.00 | 3.65 | 0.67 |
| class: a number | 6 | 637.65 ± 0.2% | 696.28 ± 0.4% | 1343.44 ± 0.1% | 42.20 ± 0.3% | 1387.49 ± 0.8% | 1914.96 ± 0.8% | 22881.32 ± 0.0% | 637.33 ± 0.3% | 0.92 | 1.00 | 15.11 | 0.46 |
| class: two capitalized words, second text | 23 | 433.51 ± 0.5% | 460.38 ± 0.3% | 673.13 ± 0.6% | 101.53 ± 0.4% | 501.94 ± 1.9% | 755.76 ± 1.4% | 6375.47 ± 0.3% | 433.93 ± 0.3% | 0.94 | 1.00 | 4.27 | 0.86 |
| other: a word between two words | 13 | 489.60 ± 0.3% | 506.57 ± 0.2% | 777.00 ± 0.2% | 134.71 ± 1.1% | 503.15 ± 1.2% | 809.72 ± 2.9% | 14791.91 ± 0.0% | 489.40 ± 0.6% | 0.97 | 1.00 | 3.63 | 0.97 |
| other: a number before a unit, second text | 15 | 400.96 ± 0.2% | 438.32 ± 0.3% | 634.23 ± 0.3% | 39.78 ± 0.4% | 635.14 ± 1.1% | 879.31 ± 0.7% | 15443.76 ± 0.1% | 400.80 ± 0.1% | 0.91 | 1.00 | 10.08 | 0.63 |
| other: a heading's start tag | 13 | 321.34 ± 0.4% | 326.47 ± 0.3% | 422.16 ± 0.3% | 44.12 ± 0.5% | 625.58 ± 1.3% | 876.17 ± 0.3% | 18469.58 ± 0.2% | 321.15 ± 0.3% | 0.98 | 1.00 | 7.28 | 0.51 |
| other: a whole word | 11 | 513.69 ± 0.2% | 547.01 ± 0.3% | 869.25 ± 0.3% | 120.79 ± 0.8% | 559.59 ± 2.4% | 839.87 ± 1.2% | 26843.46 ± 1.4% | 514.62 ± 0.2% | 0.94 | 1.00 | 4.25 | 0.92 |
| other: a line's first word, second text | 17 | 502.84 ± 0.6% | 536.51 ± 0.5% | 852.96 ± 0.5% | 128.44 ± 0.2% | 712.45 ± 0.9% | refused | refused | 504.30 ± 0.4% | 0.94 | 1.00 | 3.91 | 0.71 |
| other: fourteen octets before an x | 16 | 102.44 ± 0.5% | 145.74 ± 0.4% | 165.11 ± 0.4% | 15.20 ± 0.9% | 451.19 ± 1.6% | 421.01 ± 1.0% | 12963.60 ± 0.1% | 102.33 ± 0.5% | 0.70 | 1.00 | 6.74 | 0.23 |
| other: a Greek word | 8 | 457.61 ± 0.2% | 598.82 ± 0.2% | 1062.93 ± 0.1% | 58.79 ± 0.2% | 1386.08 ± 1.4% | 1793.15 ± 0.6% | refused | 457.36 ± 0.2% | 0.76 | 1.00 | 7.78 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17261.81 ± 1.4% | not timed | not timed | 16140.42 ± 2.0% | 1951.53 ± 12.9% | not timed | not timed | 17277.30 ± 1.5% | | 1.00 | 1.07 | 8.85 |
| 01-literal/sherlock-casei-en | 522 | 11714.60 ± 3.5% | not timed | not timed | 3589.30 ± 0.2% | 32.38 ± 0.4% | not timed | not timed | 11648.20 ± 1.9% | | 1.01 | 3.26 | 361.74 |
| 01-literal/sherlock-ru | 724 | 17954.64 ± 0.6% | not timed | not timed | 17243.53 ± 0.5% | 1325.88 ± 9.5% | not timed | not timed | 17918.82 ± 0.6% | | 1.00 | 1.04 | 13.54 |
| 01-literal/sherlock-casei-ru | 746 | 6166.59 ± 0.2% | not timed | not timed | 3332.54 ± 0.2% | 31.62 ± 1.0% | not timed | not timed | 6164.34 ± 0.4% | | 1.00 | 1.85 | 195.04 |
| 01-literal/sherlock-zh | 30 | 18444.77 ± 0.5% | not timed | not timed | 18855.87 ± 1.2% | 2671.51 ± 8.0% | not timed | not timed | 18486.32 ± 0.3% | | 1.00 | 0.98 | 6.90 |
| 02-literal-alternate/sherlock-en | 714 | 6120.59 ± 0.4% | not timed | not timed | 3915.96 ± 0.4% | 16.51 ± 0.2% | not timed | not timed | 6133.06 ± 0.6% | | 1.00 | 1.56 | 370.73 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1975.58 ± 1.1% | not timed | not timed | 697.90 ± 0.2% | 11.02 ± 0.2% | not timed | not timed | 1979.98 ± 1.2% | | 1.00 | 2.83 | 179.26 |
| 02-literal-alternate/sherlock-ru | 899 | 5562.09 ± 0.3% | not timed | not timed | 3248.84 ± 0.1% | 22.67 ± 0.1% | not timed | not timed | 5572.31 ± 0.3% | | 1.00 | 1.71 | 245.32 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2056.50 ± 0.5% | not timed | not timed | 1230.98 ± 0.4% | 9.15 ± 0.2% | not timed | not timed | 2061.09 ± 0.5% | | 1.00 | 1.67 | 224.87 |
| 02-literal-alternate/sherlock-zh | 207 | 7307.58 ± 0.4% | not timed | not timed | 4164.09 ± 0.2% | 31.47 ± 0.1% | not timed | not timed | 7317.04 ± 0.4% | | 1.00 | 1.75 | 232.18 |
| 03-date/ascii | 111817 | 132.62 ± 0.9% | not timed | not timed | 96.40 ± 0.1% | 0.20 ± 2.7% | not timed | not timed | 132.92 ± 0.7% | | 1.00 | 1.38 | 656.39 |
| 04-ruff-noqa/real | 84 | 444.48 ± 0.1% | not timed | not timed | 471.29 ± 0.0% | 19.51 ± 0.9% | not timed | not timed | 444.98 ± 0.4% | | 1.00 | 0.94 | 22.79 |
| 04-ruff-noqa/tweaked | 44 | 837.64 ± 0.3% | not timed | not timed | 463.05 ± 0.1% | 364.67 ± 0.3% | not timed | not timed | 840.91 ± 0.1% | | 1.00 | 1.81 | 2.30 |
| 05-lexer-veryl/single | 124800 | 5.34 ± 0.3% | not timed | not timed | 5.20 ± 0.2% | 0.20 ± 1.8% | not timed | not timed | 5.24 ± 0.5% | | 1.02 | 1.03 | 26.31 |
| 06-cloud-flare-redos/original | 107 | 444.45 ± 0.2% | not timed | not timed | 213.06 ± 0.0% | 24.76 ± 0.2% | not timed | not timed | 445.94 ± 0.1% | | 1.00 | 2.09 | 17.95 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.78 ± 0.2% | not timed | not timed | 229.03 ± 0.1% | 26.65 ± 0.0% | not timed | not timed | 445.68 ± 0.2% | | 1.00 | 1.95 | 16.73 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.90 ± 0.1% | not timed | not timed | 257.29 ± 0.1% | 28.95 ± 0.1% | not timed | not timed | 627.96 ± 0.1% | | 1.00 | 2.44 | 21.69 |
| 07-unicode-character-data/parse-line | 558784 | 230.79 ± 2.8% | not timed | not timed | 180.68 ± 1.7% | 43.13 ± 4.2% | not timed | not timed | 238.45 ± 0.8% | | 0.97 | 1.28 | 5.35 |
| 08-words/all-english | 56691 | 124.89 ± 0.6% | not timed | not timed | 83.69 ± 0.1% | 12.67 ± 11.3% | not timed | not timed | 125.06 ± 0.3% | | 1.00 | 1.49 | 9.86 |
| 08-words/long-english | 839 | 617.02 ± 0.3% | not timed | not timed | 597.82 ± 0.1% | 32.62 ± 0.1% | not timed | not timed | 617.04 ± 0.9% | | 1.00 | 1.03 | 18.92 |
| 09-aws-keys/full | 0 | 999.54 ± 0.1% | not timed | not timed | 494.28 ± 0.1% | 64.65 ± 0.1% | not timed | not timed | 1001.19 ± 0.2% | | 1.00 | 2.02 | 15.46 |
| 09-aws-keys/quick | 0 | 963.54 ± 0.1% | not timed | not timed | 998.47 ± 0.2% | 419.10 ± 0.4% | not timed | not timed | 964.56 ± 0.2% | | 1.00 | 0.97 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 581.44 ± 2.7% | not timed | not timed | 518.08 ± 0.6% | 19.48 ± 0.6% | not timed | not timed | 584.88 ± 2.8% | | 0.99 | 1.12 | 29.84 |
| 10-bounded-repeat/letters-ru | 3475 | 504.98 ± 1.6% | not timed | not timed | 480.62 ± 0.2% | 21.69 ± 9.8% | not timed | not timed | 507.46 ± 0.7% | | 1.00 | 1.05 | 23.29 |
| 10-bounded-repeat/context | 53 | 107.71 ± 2.2% | not timed | not timed | 66.18 ± 0.6% | 19.74 ± 0.3% | not timed | not timed | 106.51 ± 1.6% | | 1.01 | 1.63 | 5.46 |
| 10-bounded-repeat/capitals | 11 | 634.67 ± 8.1% | not timed | not timed | 615.49 ± 0.1% | 35.63 ± 0.1% | not timed | not timed | 637.59 ± 8.1% | | 1.00 | 1.03 | 17.81 |
| 11-unstructured-to-json/extract | 600 | 90.01 ± 0.8% | not timed | not timed | 76.85 ± 0.6% | 48.67 ± 1.2% | not timed | not timed | 90.00 ± 1.1% | | 1.00 | 1.17 | 1.85 |
| 12-dictionary/single | 1 | 559.82 ± 1.6% | not timed | not timed | 563.22 ± 0.2% | 0.41 ± 0.1% | not timed | not timed | 560.91 ± 0.9% | | 1.00 | 0.99 | 1369.78 |
| 14-quadratic/1x | 100 | 22.69 ± 1.7% | not timed | not timed | 10.08 ± 0.1% | 0.98 ± 3.5% | not timed | not timed | 22.68 ± 2.7% | | 1.00 | 2.25 | 23.19 |
| 14-quadratic/2x | 200 | 20.13 ± 0.8% | not timed | not timed | 5.56 ± 0.1% | 0.53 ± 1.7% | not timed | not timed | 20.12 ± 0.5% | | 1.00 | 3.62 | 37.92 |
| 14-quadratic/10x | 1000 | 12.45 ± 0.6% | not timed | not timed | 1.21 ± 0.0% | 0.12 ± 2.0% | not timed | not timed | 12.42 ± 0.3% | | 1.00 | 10.26 | 107.51 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.09 ± 1.7% | not timed | not timed | 0.34 ± 0.5% | 0.55 ± 3.5% | not timed | not timed | 1.08 ± 2.7% | | 1.00 | 3.17 | 1.98 |
| 04-ruff-noqa/compile-real | 1 | 104.71 ± 0.6% | not timed | not timed | 13.65 ± 0.3% | 138.29 ± 1.5% | not timed | not timed | 104.60 ± 0.5% | | 1.00 | 7.67 | 0.76 |
| 05-lexer-veryl/compile-single | 1 | 14.41 ± 1.7% | not timed | not timed | 2.54 ± 1.1% | 6.41 ± 1.9% | not timed | not timed | 14.38 ± 1.6% | | 1.00 | 5.68 | 2.25 |
| 07-unicode-character-data/compile | 1 | 116.00 ± 1.2% | not timed | not timed | 25.57 ± 0.6% | 35.57 ± 3.2% | not timed | not timed | 115.78 ± 0.6% | | 1.00 | 4.54 | 3.26 |
| 09-aws-keys/compile-full | 1 | 52.87 ± 1.7% | not timed | not timed | 8.21 ± 0.5% | 23.31 ± 1.6% | not timed | not timed | 52.75 ± 1.0% | | 1.00 | 6.44 | 2.27 |
| 09-aws-keys/compile-quick | 1 | 185.56 ± 0.6% | not timed | not timed | 47.27 ± 0.3% | 132.76 ± 1.9% | not timed | not timed | 185.31 ± 1.1% | | 1.00 | 3.93 | 1.40 |
| 10-bounded-repeat/compile-context | 1 | 61.58 ± 1.9% | not timed | not timed | 11.13 ± 0.3% | 15.86 ± 1.6% | not timed | not timed | 61.77 ± 1.0% | | 1.00 | 5.53 | 3.88 |
| 10-bounded-repeat/compile-capitals | 1 | 75.33 ± 2.1% | not timed | not timed | 8.06 ± 0.2% | 23.81 ± 2.7% | not timed | not timed | 74.85 ± 0.9% | | 1.01 | 9.34 | 3.16 |
| 11-unstructured-to-json/compile | 1 | 179.58 ± 1.4% | not timed | not timed | 41.68 ± 0.3% | 68.07 ± 1.7% | not timed | not timed | 179.79 ± 0.6% | | 1.00 | 4.31 | 2.64 |
| 12-dictionary/compile-single | 1 | 0.34 ± 2.4% | not timed | not timed | 0.07 ± 0.8% | 0.10 ± 10.2% | not timed | not timed | 0.34 ± 1.1% | | 1.00 | 5.00 | 3.58 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.57 ± 0.3% | not timed | not timed | 6.42 ± 0.4% | 0.60 ± 19.5% | not timed | not timed | 7.47 ± 0.3% | | 1.01 | 1.18 | 12.55 |
| dictionary/search/english-10 | 690 | 427.77 ± 6.3% | not timed | not timed | 164.03 ± 0.6% | 0.00 ± 0.8% | not timed | not timed | 426.88 ± 6.8% | | 1.00 | 2.61 | 160115.96 |
| dictionary/search/english-15 | 15 | 560.12 ± 1.3% | not timed | not timed | 558.84 ± 0.6% | 0.37 ± 0.3% | not timed | not timed | 561.23 ± 1.7% | | 1.00 | 1.00 | 1532.33 |
| folly/awyer-inn-busted | 1 | 21104.84 ± 0.1% | not timed | not timed | 141.47 ± 1.7% | 43.82 ± 0.1% | not timed | not timed | 21174.77 ± 0.1% | | 1.00 | 149.18 | 481.64 |
| folly/literal-never-match-rare | 0 | 21107.00 ± 0.3% | not timed | not timed | 19901.48 ± 0.3% | 40965.08 ± 1.6% | not timed | not timed | 21116.54 ± 0.3% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12711.68 ± 1.1% | not timed | not timed | 19838.54 ± 0.2% | 2183.90 ± 0.9% | not timed | not timed | 12736.33 ± 0.6% | | 1.00 | 0.64 | 5.82 |
| folly/literal-never-match-tricksy | 1 | 8968.87 ± 0.1% | not timed | not timed | 4412.04 ± 0.2% | 3051.64 ± 0.5% | not timed | not timed | 8980.78 ± 0.1% | | 1.00 | 2.03 | 2.94 |
| grep/every-line | 239963 | 1307.02 ± 0.5% | not timed | not timed | 960.54 ± 0.6% | 382.29 ± 18.8% | not timed | not timed | 1312.35 ± 1.0% | | 1.00 | 1.36 | 3.42 |
| grep/long-words-ascii | 5073 | 527.39 ± 0.2% | not timed | not timed | 468.81 ± 0.1% | 46.32 ± 6.5% | not timed | not timed | 526.25 ± 0.4% | | 1.00 | 1.12 | 11.39 |
| imported/leipzig/twain | 811 | 18860.46 ± 2.0% | not timed | not timed | 19502.41 ± 0.7% | 11807.10 ± 9.7% | not timed | not timed | 18919.72 ± 0.6% | | 1.00 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9637.24 ± 2.1% | not timed | not timed | 4246.61 ± 0.1% | 37.62 ± 0.6% | not timed | not timed | 9723.31 ± 1.9% | | 0.99 | 2.27 | 256.18 |
| imported/leipzig/shing | 1540 | 14393.38 ± 2.8% | not timed | not timed | 13487.04 ± 0.1% | 34.03 ± 0.0% | not timed | not timed | 14706.04 ± 2.9% | | 0.98 | 1.07 | 422.96 |
| imported/leipzig/huck-saw | 262 | 8233.03 ± 2.7% | not timed | not timed | 5600.72 ± 0.1% | 31.52 ± 0.2% | not timed | not timed | 8425.24 ± 3.1% | | 0.98 | 1.47 | 261.17 |
| imported/leipzig/word-ending-nn | 262 | 603.67 ± 0.4% | not timed | not timed | 617.04 ± 0.1% | 24.84 ± 0.3% | not timed | not timed | 604.16 ± 0.5% | | 1.00 | 0.98 | 24.30 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10234.42 ± 0.6% | not timed | not timed | 4484.72 ± 1.4% | 11.51 ± 0.1% | not timed | not timed | 10237.75 ± 1.3% | | 1.00 | 2.28 | 889.32 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7824.98 ± 1.6% | not timed | not timed | 5479.09 ± 0.3% | 16.84 ± 0.0% | not timed | not timed | 7878.02 ± 1.7% | | 0.99 | 1.43 | 464.65 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4194.64 ± 1.0% | not timed | not timed | 415.68 ± 1.2% | 11.05 ± 0.1% | not timed | not timed | 4185.41 ± 1.4% | | 1.00 | 10.09 | 379.57 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7369.43 ± 2.1% | not timed | not timed | 614.27 ± 0.2% | 11.14 ± 0.1% | not timed | not timed | 7499.55 ± 19.5% | | 0.98 | 12.00 | 661.47 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7230.83 ± 1.9% | not timed | not timed | 615.27 ± 0.1% | 9.73 ± 0.1% | not timed | not timed | 7368.28 ± 2.1% | | 0.98 | 11.75 | 742.88 |
| imported/leipzig/tom-river | 2 | 6528.76 ± 2.0% | not timed | not timed | 5146.74 ± 0.2% | 30.87 ± 0.1% | not timed | not timed | 6611.98 ± 1.9% | | 0.99 | 1.27 | 211.51 |
| imported/leipzig/ing | 78424 | 603.00 ± 0.4% | not timed | not timed | 571.57 ± 0.1% | 28.14 ± 3.3% | not timed | not timed | 603.54 ± 0.9% | | 1.00 | 1.06 | 21.43 |
| imported/leipzig/ing-whitespace | 55248 | 1926.45 ± 1.5% | not timed | not timed | 2082.54 ± 0.3% | 20.51 ± 2.8% | not timed | not timed | 1937.15 ± 0.5% | | 0.99 | 0.93 | 93.93 |
| imported/leipzig/awyer-inn | 209 | 6333.02 ± 1.6% | not timed | not timed | 4281.96 ± 0.1% | 22.55 ± 0.1% | not timed | not timed | 6416.80 ± 1.1% | | 0.99 | 1.48 | 280.89 |
| imported/leipzig/quotes-bounded | 8886 | 2393.74 ± 1.2% | not timed | not timed | 3018.60 ± 1.1% | 38.26 ± 0.2% | not timed | not timed | 2403.33 ± 0.6% | | 1.00 | 0.79 | 62.57 |
| imported/leipzig/non-ascii-alternate | 2 | 12851.50 ± 2.1% | not timed | not timed | 5670.21 ± 0.1% | 50.75 ± 0.1% | not timed | not timed | 13077.46 ± 2.0% | | 0.98 | 2.27 | 253.22 |
| imported/leipzig/math-symbols | 69 | 1984.82 ± 0.9% | not timed | not timed | 619.21 ± 0.1% | 36.36 ± 0.1% | not timed | not timed | 1978.01 ± 0.6% | | 1.00 | 3.21 | 54.59 |
| imported/leipzig/bounded-strings-ending-z | 0 | 572.80 ± 0.1% | not timed | not timed | 617.69 ± 0.1% | 22.43 ± 0.2% | not timed | not timed | 575.13 ± 0.2% | | 1.00 | 0.93 | 25.54 |
| imported/lh3lh3-reb/uri | 17549 | 908.26 ± 0.2% | not timed | not timed | 1078.98 ± 0.3% | 27.95 ± 2.3% | not timed | not timed | 917.46 ± 0.1% | | 0.99 | 0.84 | 32.50 |
| imported/lh3lh3-reb/email | 15057 | 1300.50 ± 0.4% | not timed | not timed | 1170.66 ± 0.2% | 30.97 ± 2.4% | not timed | not timed | 1328.65 ± 0.1% | | 0.98 | 1.11 | 42.00 |
| imported/lh3lh3-reb/date | 668 | 1086.11 ± 0.2% | not timed | not timed | 1043.87 ± 0.1% | 51.51 ± 1.2% | not timed | not timed | 1105.83 ± 0.2% | | 0.98 | 1.04 | 21.08 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 658.48 ± 0.2% | not timed | not timed | 424.76 ± 0.2% | 15.80 ± 1.3% | not timed | not timed | 658.25 ± 0.1% | | 1.00 | 1.55 | 41.67 |
| imported/mariomka/email | 92 | 23594.95 ± 0.9% | not timed | not timed | 29418.63 ± 0.6% | 32.84 ± 0.1% | not timed | not timed | 23682.79 ± 0.9% | | 1.00 | 0.80 | 718.55 |
| imported/mariomka/uri | 5301 | 5571.49 ± 1.0% | not timed | not timed | 6095.89 ± 0.2% | 32.70 ± 0.7% | not timed | not timed | 5617.33 ± 1.0% | | 0.99 | 0.91 | 170.37 |
| imported/mariomka/ip | 5 | 2569.31 ± 2.8% | not timed | not timed | 2946.20 ± 0.2% | 21.03 ± 0.4% | not timed | not timed | 2568.34 ± 3.2% | | 1.00 | 0.87 | 122.17 |
| imported/rsc/no-exponential | 0 | 606.09 ± 0.1% | not timed | not timed | 325.01 ± 0.6% | 23.84 ± 0.1% | not timed | not timed | 609.48 ± 0.4% | | 0.99 | 1.86 | 25.42 |
| imported/rsc/literal | 1 | 2367.73 ± 2.4% | not timed | not timed | 1541.19 ± 6.1% | 186.27 ± 17.2% | not timed | not timed | 2373.86 ± 5.7% | | 1.00 | 1.54 | 12.71 |
| imported/rsc/not-literal | 2 | 876.71 ± 0.1% | not timed | not timed | 721.22 ± 0.4% | 46.23 ± 3.2% | not timed | not timed | 876.47 ± 9.3% | | 1.00 | 1.22 | 18.97 |
| imported/rsc/match-class | 1 | 1712.14 ± 0.4% | not timed | not timed | 1645.89 ± 0.2% | 58.49 ± 14.2% | not timed | not timed | 1723.21 ± 3.0% | | 0.99 | 1.04 | 29.27 |
| imported/rsc/match-class-in-range | 1 | 1725.15 ± 0.7% | not timed | not timed | 2222.62 ± 6.8% | 59.79 ± 6.0% | not timed | not timed | 1718.04 ± 2.7% | | 1.00 | 0.78 | 28.86 |
| imported/rsc/match-class-unicode | 1 | 552.17 ± 0.8% | not timed | not timed | 512.52 ± 0.2% | 72.52 ± 0.1% | not timed | not timed | 550.28 ± 0.5% | | 1.00 | 1.08 | 7.61 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1440.82 ± 0.2% | not timed | not timed | 937.43 ± 0.1% | 229.55 ± 0.3% | not timed | not timed | 1446.74 ± 0.6% | | 1.00 | 1.54 | 6.28 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21550.58 ± 0.1% | not timed | not timed | 14216.47 ± 0.1% | 3430.97 ± 0.9% | not timed | not timed | 21654.80 ± 0.0% | | 1.00 | 1.52 | 6.28 |
| imported/rsc/anchored-literal-short-match | 4 | 717.81 ± 2.1% | not timed | not timed | 493.71 ± 0.5% | 83.87 ± 8.5% | not timed | not timed | 719.37 ± 5.7% | | 1.00 | 1.45 | 8.56 |
| imported/rsc/anchored-literal-long-match | 4 | 10629.47 ± 2.3% | not timed | not timed | 7309.79 ± 0.1% | 1231.35 ± 3.6% | not timed | not timed | 10786.61 ± 7.2% | | 0.99 | 1.45 | 8.63 |
| imported/rsc/one-pass-short | 17 | 432.02 ± 1.4% | not timed | not timed | 214.56 ± 0.1% | 31.14 ± 9.8% | not timed | not timed | 428.63 ± 6.4% | | 1.01 | 2.01 | 13.88 |
| imported/rsc/one-pass-short-not | 17 | 280.12 ± 9.3% | not timed | not timed | 226.75 ± 0.1% | 32.11 ± 11.8% | not timed | not timed | 278.55 ± 2.1% | | 1.01 | 1.24 | 8.72 |
| imported/rsc/one-pass-long-prefix | 26 | 382.21 ± 2.8% | not timed | not timed | 281.35 ± 0.5% | 93.25 ± 17.0% | not timed | not timed | 387.75 ± 2.2% | | 0.99 | 1.36 | 4.10 |
| imported/rsc/one-pass-long-prefix-not | 26 | 386.60 ± 1.5% | not timed | not timed | 282.14 ± 0.1% | 69.98 ± 14.3% | not timed | not timed | 384.22 ± 8.5% | | 1.01 | 1.37 | 5.52 |
| imported/rsc/long-needle1 | 31 | 21908.71 ± 0.3% | not timed | not timed | 20161.78 ± 0.1% | 3.74 ± 0.1% | not timed | not timed | 21898.23 ± 0.1% | | 1.00 | 1.09 | 5854.37 |
| imported/rsc/long-needle2 | 31 | 22087.19 ± 0.1% | not timed | not timed | 216.03 ± 0.3% | 3.74 ± 0.1% | not timed | not timed | 22075.78 ± 0.1% | | 1.00 | 102.24 | 5901.46 |
| imported/rsc/easy0-32 | 26 | 1402.20 ± 1.1% | not timed | not timed | 1571.80 ± 4.8% | 148.03 ± 20.1% | not timed | not timed | 1392.25 ± 2.9% | | 1.01 | 0.89 | 9.47 |
| imported/rsc/easy0-1k | 26 | 12802.04 ± 2.1% | not timed | not timed | 12569.69 ± 1.3% | 2323.13 ± 16.3% | not timed | not timed | 12806.01 ± 0.4% | | 1.00 | 1.02 | 5.51 |
| imported/rsc/easy0-32k | 26 | 22685.67 ± 0.1% | not timed | not timed | 20398.31 ± 0.2% | 18836.59 ± 0.1% | not timed | not timed | 22698.76 ± 0.1% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21204.95 ± 4.2% | not timed | not timed | 19654.13 ± 2.3% | 35420.73 ± 5.0% | not timed | not timed | 21127.28 ± 4.0% | | 1.00 | 1.08 | 0.60 |
| imported/rsc/easy1-32 | 19 | 802.73 ± 2.6% | not timed | not timed | 637.54 ± 0.2% | 128.51 ± 17.5% | not timed | not timed | 809.80 ± 2.7% | | 0.99 | 1.26 | 6.25 |
| imported/rsc/easy1-1k | 19 | 16514.08 ± 0.2% | not timed | not timed | 13025.00 ± 0.2% | 2481.62 ± 16.2% | not timed | not timed | 16619.95 ± 2.2% | | 0.99 | 1.27 | 6.65 |
| imported/rsc/easy1-32k | 19 | 515805.48 ± 2.4% | not timed | not timed | 406758.94 ± 0.2% | 20060.65 ± 19.5% | not timed | not timed | 521081.96 ± 0.1% | | 0.99 | 1.27 | 25.71 |
| imported/rsc/easy1-1mb | 19 | 16458050.66 ± 0.1% | not timed | not timed | 12948696.42 ± 0.3% | 38016.10 ± 4.6% | not timed | not timed | 16586326.94 ± 0.1% | | 0.99 | 1.27 | 432.92 |
| imported/rsc/medium-32 | 27 | 778.12 ± 0.6% | not timed | not timed | 635.20 ± 0.1% | 70.13 ± 13.2% | not timed | not timed | 761.21 ± 1.7% | | 1.02 | 1.23 | 11.09 |
| imported/rsc/medium-1k | 27 | 13875.48 ± 0.7% | not timed | not timed | 11203.41 ± 0.2% | 72.02 ± 0.1% | not timed | not timed | 13811.49 ± 0.3% | | 1.00 | 1.24 | 192.67 |
| imported/rsc/medium-32k | 27 | 430673.73 ± 0.7% | not timed | not timed | 354087.47 ± 0.1% | 48.86 ± 0.2% | not timed | not timed | 430310.53 ± 0.8% | | 1.00 | 1.22 | 8815.11 |
| imported/rsc/medium-1mb | 27 | 13899632.99 ± 0.1% | not timed | not timed | 11247364.40 ± 0.3% | 48.86 ± 0.4% | not timed | not timed | 13751868.77 ± 0.7% | | 1.01 | 1.24 | 284469.66 |
| imported/rsc/hard-32 | 58 | 421.12 ± 0.1% | not timed | not timed | 368.63 ± 0.1% | 49.70 ± 9.0% | not timed | not timed | 419.60 ± 1.8% | | 1.00 | 1.14 | 8.47 |
| imported/rsc/hard-1k | 27 | 13622.38 ± 0.6% | not timed | not timed | 11549.06 ± 0.3% | 40.83 ± 0.2% | not timed | not timed | 13544.17 ± 0.5% | | 1.01 | 1.18 | 333.66 |
| imported/rsc/hard-32k | 27 | 425301.52 ± 0.1% | not timed | not timed | 361029.45 ± 0.2% | 29.37 ± 0.1% | not timed | not timed | 421178.29 ± 0.3% | | 1.01 | 1.18 | 14480.54 |
| imported/rsc/hard-1mb | 51 | 8426550.40 ± 0.2% | not timed | not timed | 7272658.06 ± 0.2% | 29.35 ± 0.1% | not timed | not timed | 8282282.14 ± 0.4% | | 1.02 | 1.16 | 287108.06 |
| imported/rsc/reallyhard0-32 | 58 | 268.80 ± 0.3% | not timed | not timed | 226.09 ± 0.1% | 49.58 ± 9.0% | not timed | not timed | 267.31 ± 2.7% | | 1.01 | 1.19 | 5.42 |
| imported/rsc/reallyhard0-1k | 27 | 585.17 ± 0.5% | not timed | not timed | 584.07 ± 0.2% | 40.68 ± 0.1% | not timed | not timed | 581.57 ± 0.5% | | 1.01 | 1.00 | 14.38 |
| imported/rsc/reallyhard0-32k | 27 | 603.25 ± 0.5% | not timed | not timed | 618.32 ± 0.1% | 29.38 ± 0.2% | not timed | not timed | 599.96 ± 0.6% | | 1.01 | 0.98 | 20.53 |
| imported/rsc/reallyhard0-1mb | 51 | 575.93 ± 0.5% | not timed | not timed | 617.75 ± 0.1% | 29.33 ± 0.1% | not timed | not timed | 570.12 ± 0.5% | | 1.01 | 0.93 | 19.64 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.06 ± 2.0% | not timed | not timed | 196.55 ± 0.0% | 60.18 ± 15.5% | not timed | not timed | 291.56 ± 2.2% | | 1.00 | 1.49 | 4.85 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6868.39 ± 0.1% | not timed | not timed | 5916.87 ± 0.5% | 34.45 ± 0.8% | not timed | not timed | 6911.85 ± 0.1% | | 0.99 | 1.16 | 199.36 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21825.79 ± 0.1% | not timed | not timed | 19142.67 ± 0.1% | 24.31 ± 2.0% | not timed | not timed | 21756.69 ± 0.1% | | 1.00 | 1.14 | 897.87 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21428.53 ± 1.7% | not timed | not timed | 19659.35 ± 0.8% | 24.96 ± 1.3% | not timed | not timed | 21426.66 ± 2.3% | | 1.00 | 1.09 | 858.68 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.72 ± 1.8% | not timed | not timed | 212.66 ± 0.3% | 61.51 ± 15.8% | not timed | not timed | 285.68 ± 1.9% | | 1.00 | 1.34 | 4.63 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5870.19 ± 0.1% | not timed | not timed | 6043.30 ± 0.1% | 33.12 ± 5.1% | not timed | not timed | 5871.47 ± 0.1% | | 1.00 | 0.97 | 177.27 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 20963.22 ± 0.1% | not timed | not timed | 19278.53 ± 0.0% | 23.82 ± 3.9% | not timed | not timed | 21104.51 ± 0.1% | | 0.99 | 1.09 | 880.01 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20888.92 ± 0.6% | not timed | not timed | 19410.02 ± 1.2% | 24.13 ± 1.5% | not timed | not timed | 20888.53 ± 1.6% | | 1.00 | 1.08 | 865.84 |
| imported/sherlock/name-sherlock | 776 | 19359.27 ± 6.5% | not timed | not timed | 18441.28 ± 0.5% | 9913.77 ± 20.3% | not timed | not timed | 19431.42 ± 0.5% | | 1.00 | 1.05 | 1.95 |
| imported/sherlock/name-holmes | 2766 | 14417.97 ± 1.4% | not timed | not timed | 15479.15 ± 0.3% | 3245.56 ± 1.4% | not timed | not timed | 14606.66 ± 1.4% | | 0.99 | 0.93 | 4.44 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19406.45 ± 1.9% | not timed | not timed | 18392.39 ± 0.3% | 8021.21 ± 46.4% | not timed | not timed | 19444.53 ± 2.4% | | 1.00 | 1.06 | 2.42 |
| imported/sherlock/name-sherlock-casei | 816 | 15291.41 ± 0.2% | not timed | not timed | 4011.96 ± 0.5% | 32.52 ± 0.3% | not timed | not timed | 15312.17 ± 0.5% | | 1.00 | 3.81 | 470.23 |
| imported/sherlock/name-holmes-casei | 2802 | 9266.43 ± 8.0% | not timed | not timed | 3310.99 ± 0.3% | 37.32 ± 0.8% | not timed | not timed | 9310.63 ± 2.3% | | 1.00 | 2.80 | 248.28 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12225.20 ± 0.9% | not timed | not timed | 3946.75 ± 0.1% | 32.50 ± 0.1% | not timed | not timed | 12244.31 ± 0.4% | | 1.00 | 3.10 | 376.18 |
| imported/sherlock/name-whitespace | 1461 | 15232.17 ± 1.9% | not timed | not timed | 14462.19 ± 0.4% | 7359.56 ± 23.2% | not timed | not timed | 15312.89 ± 2.0% | | 0.99 | 1.05 | 2.07 |
| imported/sherlock/name-alt1 | 1142 | 11600.56 ± 0.4% | not timed | not timed | 16163.50 ± 1.5% | 4086.08 ± 17.5% | not timed | not timed | 11587.85 ± 2.9% | | 1.00 | 0.72 | 2.84 |
| imported/sherlock/name-alt2 | 3542 | 8857.94 ± 0.2% | not timed | not timed | 3822.62 ± 0.2% | 31.27 ± 0.1% | not timed | not timed | 8871.69 ± 0.4% | | 1.00 | 2.32 | 283.32 |
| imported/sherlock/name-alt3 | 4507 | 5542.82 ± 0.5% | not timed | not timed | 3624.33 ± 0.2% | 9.96 ± 4.6% | not timed | not timed | 5556.55 ± 0.6% | | 1.00 | 1.53 | 556.47 |
| imported/sherlock/name-alt3-casei | 4593 | 1522.05 ± 2.3% | not timed | not timed | 285.37 ± 0.1% | 6.43 ± 0.2% | not timed | not timed | 1527.53 ± 0.9% | | 1.00 | 5.33 | 236.61 |
| imported/sherlock/name-alt4 | 3686 | 6394.33 ± 0.1% | not timed | not timed | 3794.00 ± 0.3% | 31.14 ± 0.2% | not timed | not timed | 6387.85 ± 0.3% | | 1.00 | 1.69 | 205.36 |
| imported/sherlock/name-alt4-casei | 4254 | 2793.45 ± 2.4% | not timed | not timed | 2584.79 ± 0.3% | 19.79 ± 0.2% | not timed | not timed | 2802.99 ± 1.4% | | 1.00 | 1.08 | 141.17 |
| imported/sherlock/name-alt5 | 4028 | 6344.70 ± 0.5% | not timed | not timed | 3741.00 ± 0.3% | 21.86 ± 0.1% | not timed | not timed | 6347.91 ± 0.2% | | 1.00 | 1.70 | 290.20 |
| imported/sherlock/name-alt5-casei | 4104 | 3474.85 ± 2.1% | not timed | not timed | 2228.40 ± 0.3% | 14.33 ± 0.1% | not timed | not timed | 3498.29 ± 1.0% | | 0.99 | 1.56 | 242.55 |
| imported/sherlock/no-match-uncommon | 0 | 21374.66 ± 0.7% | not timed | not timed | 19303.87 ± 0.8% | 34921.61 ± 0.9% | not timed | not timed | 21281.52 ± 0.3% | | 1.00 | 1.11 | 0.61 |
| imported/sherlock/no-match-common | 0 | 19186.21 ± 0.7% | not timed | not timed | 19263.87 ± 0.8% | 1243.41 ± 0.1% | not timed | not timed | 19252.82 ± 0.6% | | 1.00 | 1.00 | 15.43 |
| imported/sherlock/no-match-really-common | 0 | 15184.60 ± 0.4% | not timed | not timed | 18542.01 ± 0.8% | 1230.16 ± 0.4% | not timed | not timed | 15204.65 ± 0.7% | | 1.00 | 0.82 | 12.34 |
| imported/sherlock/the-lower | 21654 | 2197.77 ± 0.7% | not timed | not timed | 2328.80 ± 0.2% | 237.06 ± 14.1% | not timed | not timed | 2198.41 ± 1.4% | | 1.00 | 0.94 | 9.27 |
| imported/sherlock/the-upper | 2223 | 11910.04 ± 1.7% | not timed | not timed | 13494.68 ± 0.4% | 2700.17 ± 2.6% | not timed | not timed | 12065.37 ± 1.8% | | 0.99 | 0.88 | 4.41 |
| imported/sherlock/the-casei | 23961 | 1906.81 ± 0.9% | not timed | not timed | 1320.34 ± 0.4% | 34.51 ± 23.5% | not timed | not timed | 1906.58 ± 0.1% | | 1.00 | 1.44 | 55.26 |
| imported/sherlock/everything-greedy | 581881 | 279.65 ± 0.3% | not timed | not timed | 165.49 ± 0.5% | 28.90 ± 18.1% | not timed | not timed | 278.94 ± 0.9% | | 1.00 | 1.69 | 9.68 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.90 ± 0.3% | not timed | not timed | 211.94 ± 0.1% | 32.96 ± 0.1% | not timed | not timed | 490.58 ± 0.1% | | 1.00 | 2.32 | 14.92 |
| imported/sherlock/letters | 447175 | 59.96 ± 1.3% | not timed | not timed | 32.87 ± 0.2% | 6.09 ± 18.2% | not timed | not timed | 59.81 ± 0.5% | | 1.00 | 1.82 | 9.84 |
| imported/sherlock/letters-upper | 14180 | 442.37 ± 1.9% | not timed | not timed | 368.40 ± 0.2% | 29.57 ± 22.9% | not timed | not timed | 445.05 ± 0.2% | | 0.99 | 1.20 | 14.96 |
| imported/sherlock/letters-lower | 432995 | 61.08 ± 0.7% | not timed | not timed | 33.84 ± 0.2% | 5.32 ± 35.3% | not timed | not timed | 61.11 ± 1.2% | | 1.00 | 1.80 | 11.48 |
| imported/sherlock/words | 447639 | 113.54 ± 0.4% | not timed | not timed | 82.81 ± 0.4% | 15.66 ± 15.3% | not timed | not timed | 113.64 ± 0.8% | | 1.00 | 1.37 | 7.25 |
| imported/sherlock/before-holmes | 4073 | 10265.56 ± 0.4% | not timed | not timed | 8456.15 ± 0.5% | 24.13 ± 1.0% | not timed | not timed | 10288.83 ± 0.3% | | 1.00 | 1.21 | 425.49 |
| imported/sherlock/before-after-holmes | 2593 | 9412.88 ± 0.8% | not timed | not timed | 9553.22 ± 0.3% | 24.08 ± 0.9% | not timed | not timed | 9611.59 ± 0.5% | | 0.98 | 0.99 | 390.90 |
| imported/sherlock/holmes-cochar-watson | 150 | 5230.64 ± 0.4% | not timed | not timed | 3427.16 ± 0.2% | 30.98 ± 0.1% | not timed | not timed | 5222.77 ± 0.3% | | 1.00 | 1.53 | 168.84 |
| imported/sherlock/holmes-coword-watson | 14309 | 1268.67 ± 4.4% | not timed | not timed | 1123.17 ± 0.1% | 6.78 ± 0.2% | not timed | not timed | 1269.25 ± 4.2% | | 1.00 | 1.13 | 187.03 |
| imported/sherlock/quotes | 14437 | 1448.87 ± 0.3% | not timed | not timed | 1761.37 ± 1.3% | 35.13 ± 0.4% | not timed | not timed | 1452.76 ± 0.2% | | 1.00 | 0.82 | 41.25 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17179.29 ± 0.2% | not timed | not timed | 15964.31 ± 1.1% | 36.82 ± 0.1% | not timed | not timed | 17200.56 ± 0.3% | | 1.00 | 1.08 | 466.60 |
| imported/sherlock/word-ending-n | 35297 | 472.44 ± 0.3% | not timed | not timed | 410.52 ± 0.1% | 23.62 ± 21.6% | not timed | not timed | 472.92 ± 1.2% | | 1.00 | 1.15 | 20.00 |
| imported/sherlock/repeated-class-negation | 2130 | 12468.67 ± 0.4% | not timed | not timed | 10712.36 ± 0.2% | 11.57 ± 0.1% | not timed | not timed | 12463.34 ± 0.4% | | 1.00 | 1.16 | 1077.32 |
| imported/sherlock/ing-suffix | 20547 | 560.10 ± 0.8% | not timed | not timed | 517.04 ± 0.1% | 28.71 ± 22.6% | not timed | not timed | 559.71 ± 0.6% | | 1.00 | 1.08 | 19.51 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1662.81 ± 0.3% | not timed | not timed | 2091.77 ± 0.2% | 20.54 ± 0.2% | not timed | not timed | 1660.07 ± 0.3% | | 1.00 | 0.79 | 80.95 |
| opt/accelerate/whole-line | 239963 | 458.53 ± 0.0% | not timed | not timed | 373.04 ± 0.3% | 92.85 ± 17.1% | not timed | not timed | 457.17 ± 0.3% | | 1.00 | 1.23 | 4.94 |
| opt/accelerate/non-dna | 16745 | 429.20 ± 0.9% | not timed | not timed | 400.44 ± 0.4% | 29.36 ± 23.7% | not timed | not timed | 431.31 ± 0.3% | | 1.00 | 1.07 | 14.62 |
| opt/backtrack/words-english | 40536 | 130.54 ± 1.6% | not timed | not timed | 94.39 ± 0.1% | 19.69 ± 6.9% | not timed | not timed | 131.05 ± 4.4% | | 1.00 | 1.38 | 6.63 |
| opt/fixed-length/too-small-ascii | 0 | 1325.36 ± 1.2% | not timed | not timed | 686.74 ± 2.3% | 80.46 ± 0.9% | not timed | not timed | 1313.83 ± 3.4% | | 1.01 | 1.93 | 16.47 |
| opt/fixed-length/too-big-ascii | 0 | 10319.22 ± 1.2% | not timed | not timed | 5802.61 ± 0.4% | 126.09 ± 0.7% | not timed | not timed | 10479.42 ± 1.4% | | 0.98 | 1.78 | 81.84 |
| opt/fixed-length/go33484-1 | 0 | 2006770.16 ± 0.9% | not timed | not timed | 1078961.70 ± 0.4% | 61699.69 ± 0.3% | not timed | not timed | 2001274.58 ± 1.1% | | 1.00 | 1.86 | 32.52 |
| opt/fixed-length/go33484-2 | 0 | 1995754.04 ± 0.9% | not timed | not timed | 1103784.19 ± 0.4% | 32443.71 ± 1.6% | not timed | not timed | 1993082.18 ± 0.7% | | 1.00 | 1.81 | 61.51 |
| opt/fixed-length/go33484-3 | 0 | 201104.00 ± 1.1% | not timed | not timed | 110796.12 ± 0.2% | 753.97 ± 0.4% | not timed | not timed | 198930.51 ± 1.3% | | 1.01 | 1.82 | 266.73 |
| opt/literal-alt/one-pattern | 1 | 560.21 ± 1.7% | not timed | not timed | 542.24 ± 0.1% | 0.40 ± 0.1% | not timed | not timed | 561.99 ± 1.4% | | 1.00 | 1.03 | 1391.13 |
| opt/onepass/fn-predicate | 916 | 348.80 ± 0.6% | not timed | not timed | 329.32 ± 0.1% | 202.26 ± 14.1% | not timed | not timed | 374.45 ± 0.5% | | 0.93 | 1.06 | 1.72 |
| opt/onepass/first-three-words-english | 35128 | 180.88 ± 3.3% | not timed | not timed | 203.39 ± 0.2% | 82.02 ± 13.9% | not timed | not timed | 184.31 ± 2.9% | | 0.98 | 0.89 | 2.21 |
| opt/prefilter/literal-english | 1 | 19837.00 ± 0.4% | not timed | not timed | 20258.91 ± 0.2% | 17576.95 ± 0.6% | not timed | not timed | 19752.26 ± 0.5% | | 1.00 | 0.98 | 1.13 |
| opt/prefilter/literal-casei-english | 1 | 13630.20 ± 0.1% | not timed | not timed | 4318.37 ± 0.1% | 32.53 ± 0.1% | not timed | not timed | 13608.26 ± 0.1% | | 1.00 | 3.16 | 418.99 |
| opt/prefilter/literal-russian | 1 | 20692.16 ± 1.1% | not timed | not timed | 19497.16 ± 0.9% | 3327.27 ± 0.1% | not timed | not timed | 20731.53 ± 0.6% | | 1.00 | 1.06 | 6.22 |
| opt/prefilter/literal-casei-russian | 1 | 8533.53 ± 0.3% | not timed | not timed | 3893.49 ± 0.1% | 31.78 ± 0.5% | not timed | not timed | 8544.44 ± 0.3% | | 1.00 | 2.19 | 268.53 |
| opt/prefilter/rust-functions | 948 | 6804.27 ± 0.4% | not timed | not timed | 8946.35 ± 0.5% | 1867.98 ± 0.6% | not timed | not timed | 6804.71 ± 0.2% | | 1.00 | 0.76 | 3.64 |
| opt/reverse-anchored/word-end | 1 | 29607179.21 ± 0.1% | not timed | not timed | 20998010.30 ± 0.2% | 50.25 ± 0.1% | not timed | not timed | 29166296.28 ± 0.1% | | 1.02 | 1.41 | 589234.63 |
| opt/reverse-inner/holmes | 2593 | 9432.85 ± 0.9% | not timed | not timed | 9526.69 ± 0.3% | 23.98 ± 2.0% | not timed | not timed | 9626.37 ± 0.8% | | 0.98 | 0.99 | 393.32 |
| opt/reverse-inner/email | 47 | 35814.33 ± 1.9% | not timed | not timed | 45043.16 ± 0.4% | 32.31 ± 0.6% | not timed | not timed | 36226.61 ± 1.7% | | 0.99 | 0.80 | 1108.56 |
| opt/reverse-inner/factored-prefix | 3542 | 592.22 ± 0.6% | not timed | not timed | 594.25 ± 0.1% | 12.52 ± 0.2% | not timed | not timed | 592.44 ± 1.1% | | 1.00 | 1.00 | 47.29 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20355.64 ± 0.3% | not timed | not timed | 616.45 ± 0.1% | 75.00 ± 0.1% | not timed | not timed | 20616.97 ± 0.0% | | 0.99 | 33.02 | 271.40 |
| opt/reverse-inner/no-quadratic-forward | 0 | 601.72 ± 7.3% | not timed | not timed | 289.46 ± 0.3% | 24.86 ± 0.0% | not timed | not timed | 669.00 ± 4.3% | | 0.90 | 2.08 | 24.20 |
| opt/reverse-suffix/holmes | 4073 | 10278.00 ± 0.4% | not timed | not timed | 8474.66 ± 0.7% | 23.75 ± 1.4% | not timed | not timed | 10280.75 ± 0.4% | | 1.00 | 1.21 | 432.69 |
| opt/reverse-suffix/no-quadratic | 0 | 20504.25 ± 0.1% | not timed | not timed | 616.39 ± 0.1% | 74.68 ± 0.0% | not timed | not timed | 20632.11 ± 0.1% | | 0.99 | 33.26 | 274.57 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 156.42 ± 9.7% | not timed | not timed | 132.60 ± 0.2% | 13.51 ± 16.2% | not timed | not timed | 159.00 ± 0.4% | | 0.98 | 1.18 | 11.58 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 160.33 ± 11.8% | not timed | not timed | 131.18 ± 0.1% | 13.45 ± 12.8% | not timed | not timed | 160.23 ± 3.6% | | 1.00 | 1.22 | 11.92 |
| reported/i1095-word-repetition/unicode-search | 512 | 204.96 ± 23.2% | not timed | not timed | 0.55 ± 0.1% | 113.31 ± 1.2% | not timed | not timed | 205.39 ± 23.4% | | 1.00 | 373.26 | 1.81 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.03 ± 0.2% | not timed | not timed | 294.59 ± 0.1% | 103.26 ± 1.1% | not timed | not timed | 321.73 ± 0.3% | | 1.00 | 1.09 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10224.04 ± 0.6% | not timed | not timed | 4486.68 ± 0.9% | 11.52 ± 0.1% | not timed | not timed | 10278.32 ± 1.3% | | 0.99 | 2.28 | 887.56 |
| reported/i13-subset-regex/original-unicode | 4094 | 10205.96 ± 4.6% | not timed | not timed | 251.21 ± 3.3% | 11.51 ± 1.4% | not timed | not timed | 10188.45 ± 1.2% | | 1.00 | 40.63 | 886.55 |
| reported/i13-subset-regex/big-ascii | 1955 | 9654.32 ± 2.8% | not timed | not timed | 67.87 ± 3.5% | 9.86 ± 0.1% | not timed | not timed | 9690.63 ± 2.7% | | 1.00 | 142.25 | 979.12 |
| reported/i13-subset-regex/big-unicode | 1955 | 9614.80 ± 3.1% | not timed | not timed | 12.22 ± 54.9% | 9.85 ± 0.3% | not timed | not timed | 9706.71 ± 3.4% | | 0.99 | 786.72 | 976.16 |
| reported/i13-subset-regex/huge-ascii | 55 | 9175.21 ± 3.2% | not timed | not timed | 11.02 ± 0.0% | 8.79 ± 0.1% | not timed | not timed | 9211.25 ± 3.1% | | 1.00 | 832.51 | 1044.31 |
| reported/i13-subset-regex/huge-unicode | 55 | 9007.23 ± 2.0% | not timed | not timed | 11.01 ± 0.2% | 8.78 ± 0.1% | not timed | not timed | 9116.56 ± 4.2% | | 0.99 | 818.03 | 1025.82 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.0% | not timed | not timed | 11.10 ± 0.1% | 8.76 ± 1.2% | not timed | not timed | 5.83 ± 0.1% | | 1.01 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.87 ± 0.1% | not timed | not timed | 10.97 ± 0.3% | 8.78 ± 0.3% | not timed | not timed | 5.84 ± 0.1% | | 1.01 | 0.54 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 481.15 ± 0.3% | not timed | not timed | 104.87 ± 0.2% | 6.60 ± 0.1% | not timed | not timed | 480.52 ± 0.4% | | 1.00 | 4.59 | 72.85 |
| reported/i787-keywords/opt-ascii | 5674 | 482.39 ± 0.4% | not timed | not timed | 270.42 ± 0.4% | 10.28 ± 0.3% | not timed | not timed | 481.91 ± 0.3% | | 1.00 | 1.78 | 46.91 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.2% | not timed | not timed | 4.99 ± 0.7% | 0.05 ± 0.4% | not timed | not timed | 7.10 ± 0.2% | | 1.01 | 1.44 | 145.37 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.3% | not timed | not timed | 2.76 ± 0.2% | 0.01 ± 0.1% | not timed | not timed | 3.42 ± 0.1% | | 1.01 | 1.25 | 270.40 |
| slow/quadratic-haystack-1x | 100 | 22.52 ± 6.9% | not timed | not timed | 10.12 ± 0.4% | 1.02 ± 12.8% | not timed | not timed | 22.59 ± 1.7% | | 1.00 | 2.23 | 22.17 |
| slow/quadratic-haystack-2x | 200 | 20.11 ± 1.7% | not timed | not timed | 5.54 ± 0.0% | 0.55 ± 12.0% | not timed | not timed | 20.13 ± 0.5% | | 1.00 | 3.63 | 36.85 |
| unicode/codepoints/any-one | 1112064 | 291.73 ± 0.4% | not timed | not timed | 176.35 ± 0.1% | 18.38 ± 3.7% | not timed | not timed | 292.06 ± 0.4% | | 1.00 | 1.65 | 15.88 |
| unicode/codepoints/any-all | 4382592 | 291.84 ± 0.5% | not timed | not timed | 246.83 ± 0.1% | 117.55 ± 0.1% | not timed | not timed | 291.98 ± 0.4% | | 1.00 | 1.18 | 2.48 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.64 ± 0.6% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.54 ± 0.2% | not timed | not timed | 615.95 ± 0.2% | 135.46 ± 0.3% | not timed | not timed | 602.81 ± 0.4% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 44.93 ± 0.1% | not timed | not timed | 39.00 ± 0.1% | 3.95 ± 0.3% | not timed | not timed | 44.96 ± 0.3% | | 1.00 | 1.15 | 11.38 |
| unicode/overlapping-words/english | 6156 | 20.02 ± 2.7% | not timed | not timed | 3.40 ± 0.1% | 2.34 ± 0.6% | not timed | not timed | 18.12 ± 0.2% | | 1.10 | 5.90 | 8.54 |
| unicode/overlapping-words/russian | 5710 | 9.91 ± 5.0% | not timed | not timed | 3.19 ± 0.2% | 6.24 ± 9.9% | not timed | not timed | 9.04 ± 0.4% | | 1.10 | 3.10 | 1.59 |
| unicode/word/boundary-any-english | 450561 | 122.04 ± 7.4% | not timed | not timed | 82.75 ± 0.1% | 11.55 ± 21.5% | not timed | not timed | 125.66 ± 0.5% | | 0.97 | 1.47 | 10.56 |
| unicode/word/boundary-long-english | 3466 | 607.55 ± 0.4% | not timed | not timed | 605.71 ± 0.0% | 32.70 ± 0.3% | not timed | not timed | 607.74 ± 0.3% | | 1.00 | 1.00 | 18.58 |
| unicode/word/around-holmes-english | 27 | 18442.96 ± 0.1% | not timed | not timed | 19956.15 ± 0.3% | 22.24 ± 0.9% | not timed | not timed | 18367.00 ± 0.3% | | 1.00 | 0.92 | 829.29 |
| wild/bibleref/long | 874 | 567.34 ± 0.2% | not timed | not timed | 584.58 ± 0.1% | 6.60 ± 0.1% | not timed | not timed | 565.83 ± 0.1% | | 1.00 | 0.97 | 85.93 |
| wild/bibleref/short | 30 | 28.01 ± 4.5% | not timed | not timed | 31.30 ± 0.5% | 14.05 ± 11.9% | not timed | not timed | 28.02 ± 2.4% | | 1.00 | 0.89 | 1.99 |
| wild/bibleref/line | 874 | 397.09 ± 0.2% | not timed | not timed | 219.03 ± 0.1% | 9.24 ± 0.3% | not timed | not timed | 395.66 ± 0.1% | | 1.00 | 1.81 | 42.99 |
| wild/caddy/caddy | 6 | 399.56 ± 2.2% | not timed | not timed | 244.26 ± 0.1% | 67.03 ± 11.8% | not timed | not timed | 414.09 ± 0.2% | | 0.96 | 1.64 | 5.96 |
| wild/dot-star-capture/rust-src-tools | 6 | 1059.81 ± 0.8% | not timed | not timed | 350.27 ± 0.3% | 13.57 ± 0.2% | not timed | not timed | 1060.77 ± 0.9% | | 1.00 | 3.03 | 78.12 |
| wild/ruff/noqa | 84 | 444.02 ± 0.2% | not timed | not timed | 465.94 ± 0.3% | 19.63 ± 2.2% | not timed | not timed | 444.13 ± 0.1% | | 1.00 | 0.95 | 22.61 |
| wild/ruff/unnecessary-coding-comment | 16 | 978.79 ± 0.4% | not timed | not timed | 690.02 ± 0.3% | 125.27 ± 14.8% | not timed | not timed | 979.71 ± 0.4% | | 1.00 | 1.42 | 7.81 |
| wild/ruff/string-quote-prefix | 2972 | 1413.13 ± 0.8% | not timed | not timed | 442.75 ± 0.1% | 375.57 ± 30.1% | not timed | not timed | 1411.76 ± 0.7% | | 1.00 | 3.19 | 3.76 |
| wild/ruff/space-around-operator | 1224378 | 221.89 ± 1.8% | not timed | not timed | 186.86 ± 0.1% | 18.41 ± 1.9% | not timed | not timed | 223.15 ± 1.9% | | 0.99 | 1.19 | 12.05 |
| wild/ruff/shebang | 282 | 1019.63 ± 0.4% | not timed | not timed | 328.30 ± 0.1% | 111.33 ± 12.9% | not timed | not timed | 1019.54 ± 0.4% | | 1.00 | 3.11 | 9.16 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13496.09 ± 0.4% | not timed | not timed | 13814.45 ± 0.4% | 6907.44 ± 0.5% | not timed | not timed | 13524.21 ± 0.2% | | 1.00 | 0.98 | 1.95 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12817.75 ± 0.2% | not timed | not timed | 13417.66 ± 0.5% | 6415.48 ± 0.6% | not timed | not timed | 12881.57 ± 0.6% | | 1.00 | 0.96 | 2.00 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12645.40 ± 0.2% | not timed | not timed | 13641.16 ± 0.2% | 6597.51 ± 0.4% | not timed | not timed | 12665.97 ± 0.6% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9714.69 ± 0.2% | not timed | not timed | 13571.89 ± 0.4% | 6741.47 ± 1.4% | not timed | not timed | 9735.43 ± 0.3% | | 1.00 | 0.72 | 1.44 |
| wild/url/search | 234965 | 461.09 ± 0.2% | not timed | not timed | 65.83 ± 0.5% | 2.20 ± 0.7% | not timed | not timed | 463.20 ± 0.5% | | 1.00 | 7.00 | 209.55 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 69.7% | not timed | not timed | 0.01 ± 0.9% | 0.01 ± 20.7% | not timed | not timed | 0.03 ± 3.4% | | 1.00 | 3.06 | 3.81 |
| dictionary/compile/english-15 | 1 | 0.34 ± 2.5% | not timed | not timed | 0.07 ± 0.7% | 0.11 ± 24.2% | not timed | not timed | 0.34 ± 1.0% | | 0.99 | 4.87 | 3.18 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.21 ± 2.3% | not timed | not timed | 0.02 ± 0.9% | 35.32 ± 10.5% | not timed | not timed | 0.22 ± 13.5% | | 0.99 | 11.35 | 0.0061 |
| reported/i1095-word-repetition/ascii-compile | 1 | 44.71 ± 2.7% | not timed | not timed | 11.54 ± 0.2% | 52.86 ± 20.3% | not timed | not timed | 45.25 ± 2.1% | | 0.99 | 3.87 | 0.85 |
| reported/i787-keywords/compile | 1 | 35.71 ± 2.9% | not timed | not timed | 2.13 ± 0.7% | 17.34 ± 23.9% | not timed | not timed | 35.36 ± 15.8% | | 1.01 | 16.76 | 2.06 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 364.63 ± 4.3% | not timed | not timed | 119.23 ± 0.2% | 583.95 ± 31.3% | not timed | not timed | 370.52 ± 1.5% | | 0.98 | 3.06 | 0.62 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 44.93 ± 1.8% | not timed | not timed | 4.08 ± 0.8% | 42.63 ± 11.9% | not timed | not timed | 45.11 ± 2.8% | | 1.00 | 11.02 | 1.05 |
| unicode/compile/one-letter | 53 | 6.51 ± 3.0% | not timed | not timed | 4.54 ± 0.4% | 64.89 ± 7.1% | not timed | not timed | 6.50 ± 12.8% | | 1.00 | 1.43 | 0.10 |
| unicode/compile/fifty-letters | 1 | 0.97 ± 16.6% | not timed | not timed | 0.10 ± 0.7% | 66.20 ± 8.6% | not timed | not timed | 1.00 ± 16.8% | | 0.97 | 9.87 | 0.0147 |
| unicode/compile/fifty-letters-ascii | 1 | 218.70 ± 12.7% | not timed | not timed | 52.23 ± 1.7% | 198.14 ± 11.9% | not timed | not timed | 221.05 ± 8.6% | | 0.99 | 4.19 | 1.10 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 351.19 ± 2.8% | not timed | not timed | 46.43 ± 0.2% | 655.18 ± 29.8% | not timed | not timed | 354.95 ± 9.6% | | 0.99 | 7.56 | 0.54 |
| unicode/compile/match-every-line-ascii | 4 | 599.83 ± 7.7% | not timed | not timed | 145.48 ± 0.2% | 677.94 ± 30.3% | not timed | not timed | 629.14 ± 2.4% | | 0.95 | 4.12 | 0.88 |
| unicode/compile/negated-class-matches-codepoint | 1 | 309.26 ± 11.1% | not timed | not timed | 49.64 ± 0.5% | 1205.42 ± 24.1% | not timed | not timed | 313.10 ± 2.0% | | 0.99 | 6.23 | 0.26 |
| wild/bibleref/compile | 3 | 5.03 ± 14.1% | not timed | not timed | 1.94 ± 0.7% | 32.94 ± 7.8% | not timed | not timed | 5.75 ± 13.8% | | 0.87 | 2.59 | 0.15 |
| wild/url/compile | 1 | 0.55 ± 14.5% | not timed | not timed | 0.14 ± 0.4% | 0.43 ± 27.6% | not timed | not timed | 0.55 ± 1.7% | | 1.00 | 3.77 | 1.28 |

