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
| literal: a word | 217 | 18860.62 ± 2.3% | 10615.01 ± 0.4% | 28.85 ± 0.6% | 17998.09 ± 1.4% | 8997.75 ± 9.0% | 17.33 ± 0.3% | 85.68 ± 0.4% | 18934.38 ± 0.9% | 1.78 | 1.00 | 1.05 | 2.10 |
| literal: a word that is not there | 0 | 21243.46 ± 2.9% | 9726.47 ± 0.8% | 28.89 ± 0.5% | 19525.28 ± 2.2% | 28630.15 ± 1.9% | 17.09 ± 0.1% | 81.98 ± 0.2% | 21258.15 ± 2.6% | 2.18 | 1.00 | 1.09 | 0.74 |
| literal: one of four words | 661 | 6425.87 ± 0.3% | 1774.00 ± 0.1% | 15.52 ± 0.2% | 3940.07 ± 0.4% | 21.87 ± 0.1% | 5.45 ± 0.1% | 6.67 ± 0.1% | 6438.66 ± 0.2% | 3.62 | 1.00 | 1.63 | 293.77 |
| literal: a word in any case | 217 | 14118.94 ± 0.7% | 1894.59 ± 0.5% | 21.65 ± 0.4% | 3924.95 ± 0.5% | 38.05 ± 0.2% | refused | differs | 14213.54 ± 1.2% | 7.45 | 0.99 | 3.60 | 371.10 |
| literal: an href attribute | 33 | 15640.60 ± 1.6% | 611.52 ± 0.4% | 26.94 ± 0.2% | 16858.80 ± 1.8% | 2253.58 ± 1.1% | 13.13 ± 0.2% | 75.43 ± 0.2% | 15683.06 ± 0.9% | 25.58 | 1.00 | 0.93 | 6.94 |
| literal: a word, second text | 123 | 19294.22 ± 2.1% | 4524.45 ± 0.4% | 28.53 ± 0.2% | 18164.28 ± 0.7% | 7530.64 ± 6.2% | 20.00 ± 0.4% | 69.56 ± 0.1% | 19445.71 ± 0.6% | 4.26 | 0.99 | 1.06 | 2.56 |
| class: two capitalized words | 1331 | 1148.71 ± 0.4% | 601.42 ± 0.3% | 26.96 ± 0.3% | 582.73 ± 0.1% | 40.67 ± 2.0% | 14.72 ± 0.3% | 68.49 ± 0.3% | 1149.68 ± 0.4% | 1.91 | 1.00 | 1.97 | 28.24 |
| class: a word that ends in ing | 3399 | 574.32 ± 0.5% | 575.04 ± 0.3% | 18.51 ± 0.3% | 542.49 ± 0.1% | 29.63 ± 9.5% | 8.19 ± 0.2% | 18.22 ± 0.5% | 576.15 ± 0.3% | 1.00 | 1.00 | 1.06 | 19.38 |
| class: a word in capitals | 2332 | 1530.21 ± 0.3% | 606.87 ± 0.3% | 28.43 ± 0.4% | 567.42 ± 0.2% | 43.54 ± 4.5% | 17.17 ± 0.2% | 83.02 ± 0.5% | 1528.57 ± 0.3% | 2.52 | 1.00 | 2.70 | 35.14 |
| class: a number | 8288 | 2589.90 ± 0.6% | 846.89 ± 0.1% | 28.01 ± 0.3% | 1580.14 ± 0.3% | 38.83 ± 15.4% | 0.55 ± 0.1% | 56.93 ± 0.3% | 2597.72 ± 0.5% | 3.06 | 1.00 | 1.64 | 66.70 |
| class: two capitalized words, second text | 5359 | 522.50 ± 0.4% | 527.51 ± 0.2% | 24.35 ± 0.2% | 480.26 ± 0.1% | 33.58 ± 14.2% | 17.03 ± 0.2% | 63.73 ± 0.3% | 521.85 ± 0.2% | 0.99 | 1.00 | 1.09 | 15.56 |
| other: a word between two words | 6104 | 785.66 ± 0.5% | 600.45 ± 0.2% | 24.40 ± 0.3% | 720.63 ± 0.2% | 106.43 ± 18.2% | 11.18 ± 0.2% | 69.49 ± 0.2% | 773.88 ± 0.4% | 1.31 | 1.02 | 1.09 | 7.38 |
| other: a number before a unit, second text | 1481 | 6142.00 ± 0.7% | 1133.29 ± 0.0% | 27.16 ± 0.3% | 5661.81 ± 0.5% | 40.86 ± 0.3% | 18.11 ± 0.2% | 66.98 ± 0.4% | 6134.17 ± 0.6% | 5.42 | 1.00 | 1.08 | 150.30 |
| other: a heading's start tag | 110 | 14046.05 ± 0.8% | 743.51 ± 0.1% | 28.05 ± 0.3% | 1708.69 ± 0.8% | 1564.40 ± 3.8% | 16.13 ± 0.3% | 88.26 ± 0.4% | 14115.07 ± 0.6% | 18.89 | 1.00 | 8.22 | 8.98 |
| other: a whole word | 217 | 16005.89 ± 0.8% | 601.45 ± 0.4% | 28.92 ± 0.5% | 13895.44 ± 1.6% | 49.44 ± 0.2% | 13.24 ± 0.2% | 55.83 ± 0.2% | 16002.54 ± 1.1% | 26.61 | 1.00 | 1.15 | 323.72 |
| other: a line's first word, second text | 3716 | 2602.84 ± 0.7% | 592.55 ± 0.2% | 30.84 ± 0.4% | 1711.49 ± 0.5% | 62.65 ± 7.3% | refused | refused | 2608.97 ± 0.6% | 4.39 | 1.00 | 1.52 | 41.54 |
| other: fourteen octets before an x | 87 | 21551.55 ± 1.6% | 220.55 ± 0.4% | 7.53 ± 0.1% | 4025.12 ± 1.2% | 10.63 ± 0.2% | differs | 17.71 ± 0.3% | 21300.89 ± 4.9% | 97.72 | 1.01 | 5.35 | 2028.11 |
| other: a Greek word | 21815 | 529.64 ± 0.1% | 424.23 ± 0.2% | 38.67 ± 0.2% | 282.84 ± 0.3% | 49.35 ± 13.2% | differs | refused | 529.23 ± 0.5% | 1.25 | 1.00 | 1.87 | 10.73 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.62 ± 0.4% | 29.66 ± 0.5% | 1.01 ± 0.5% | 19.79 ± 0.4% | 2.77 ± 0.6% | differs | 4.01 ± 0.4% | 29.65 ± 0.5% | 1.00 | 1.00 | 1.50 | 10.71 |
| a UUID | 32895 | 24.87 ± 0.2% | 24.42 ± 0.3% | 0.83 ± 0.1% | 15.09 ± 0.3% | 3.09 ± 0.3% | 0.73 ± 0.2% | 3.60 ± 0.3% | 24.67 ± 0.2% | 1.02 | 1.01 | 1.65 | 8.04 |
| an IPv4 address | 33176 | 39.22 ± 0.1% | 39.14 ± 0.3% | 2.30 ± 0.2% | 29.48 ± 0.6% | 6.67 ± 0.1% | differs | 4.16 ± 0.2% | 39.27 ± 0.4% | 1.00 | 1.00 | 1.33 | 5.88 |
| a date and time | 32954 | 34.08 ± 0.2% | 34.22 ± 0.4% | 1.62 ± 0.2% | 21.47 ± 0.6% | 7.04 ± 0.1% | 1.25 ± 0.2% | 7.13 ± 0.2% | 34.13 ± 0.2% | 1.00 | 1.00 | 1.59 | 4.84 |
| a field path | 32606 | 33.00 ± 0.4% | 33.02 ± 0.3% | 1.14 ± 0.2% | 23.35 ± 0.3% | 3.51 ± 0.5% | differs | 2.91 ± 0.2% | 33.06 ± 0.2% | 1.00 | 1.00 | 1.41 | 9.40 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.03 ± 0.6% | 11.09 ± 0.4% | 11.16 ± 0.4% | 11.79 ± 0.1% | 4.99 ± 1.9% | 0.94 ± 0.4% | none | 11.10 ± 0.4% | 0.99 | 0.99 | 0.94 | 2.21 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 230.08 ± 0.3% | 229.72 ± 0.3% | 273.09 ± 0.3% | 86.46 ± 0.5% | 220.38 ± 1.1% | 477.31 ± 1.8% | 3766.92 ± 3.0% | 230.12 ± 0.4% | 1.00 | 1.00 | 2.66 | 1.04 |
| a UUID | 62 | 157.02 ± 0.3% | 157.18 ± 0.1% | 176.33 ± 0.2% | 46.00 ± 1.0% | 99.42 ± 1.5% | 190.21 ± 2.7% | 4525.72 ± 0.5% | 157.23 ± 0.1% | 1.00 | 1.00 | 3.41 | 1.58 |
| an IPv4 address | 29 | 417.42 ± 0.3% | 416.93 ± 0.3% | 581.63 ± 0.5% | 77.27 ± 0.9% | 131.36 ± 3.1% | 296.02 ± 0.7% | 7678.50 ± 0.2% | 417.43 ± 0.2% | 1.00 | 1.00 | 5.40 | 3.18 |
| a date and time | 56 | 283.91 ± 0.6% | 283.57 ± 0.2% | 351.00 ± 0.1% | 72.43 ± 0.2% | 136.73 ± 1.6% | 326.61 ± 2.1% | 4973.41 ± 0.2% | 284.09 ± 0.3% | 1.00 | 1.00 | 3.92 | 2.08 |
| a field path | 39 | 234.72 ± 0.8% | 234.92 ± 0.4% | 279.31 ± 0.3% | 79.63 ± 2.4% | 204.26 ± 1.3% | 510.01 ± 4.4% | 4860.32 ± 0.1% | 235.01 ± 0.2% | 1.00 | 1.00 | 2.95 | 1.15 |
| literal: a word | 7 | 569.39 ± 0.2% | 612.03 ± 0.3% | 1046.75 ± 0.1% | 503.94 ± 0.2% | 626.99 ± 2.2% | 964.16 ± 0.5% | 30954.40 ± 0.1% | 569.68 ± 0.2% | 0.93 | 1.00 | 1.13 | 0.91 |
| literal: a word that is not there | 8 | 539.92 ± 0.4% | 582.49 ± 0.2% | 975.60 ± 0.1% | 460.33 ± 0.3% | 590.62 ± 9.5% | 909.43 ± 0.5% | 29294.34 ± 0.2% | 539.60 ± 0.3% | 0.93 | 1.00 | 1.17 | 0.91 |
| literal: one of four words | 26 | 232.45 ± 0.2% | 351.91 ± 0.4% | 465.92 ± 0.6% | 49.64 ± 0.6% | 237.39 ± 1.5% | 367.19 ± 0.6% | 15711.55 ± 0.1% | 232.78 ± 0.6% | 0.66 | 1.00 | 4.68 | 0.98 |
| literal: a word in any case | 11 | 431.21 ± 0.4% | 460.08 ± 0.4% | 670.75 ± 0.5% | 15.23 ± 0.3% | 642.72 ± 0.8% | refused | 23681.64 ± 0.4% | 430.72 ± 0.3% | 0.94 | 1.00 | 28.31 | 0.67 |
| literal: an href attribute | 12 | 302.09 ± 0.4% | 311.27 ± 0.3% | 396.76 ± 0.3% | 42.04 ± 0.8% | 494.96 ± 1.1% | 773.53 ± 0.5% | 22051.23 ± 0.1% | 302.48 ± 0.2% | 0.97 | 1.00 | 7.19 | 0.61 |
| literal: a word, second text | 10 | 493.41 ± 0.4% | 537.67 ± 0.6% | 858.21 ± 0.5% | 416.69 ± 2.2% | 532.15 ± 0.8% | 789.41 ± 0.6% | 27459.38 ± 0.1% | 494.25 ± 0.5% | 0.92 | 1.00 | 1.18 | 0.93 |
| class: two capitalized words | 23 | 433.44 ± 0.3% | 459.35 ± 0.4% | 671.08 ± 0.5% | 100.16 ± 0.2% | 501.42 ± 1.0% | 734.92 ± 0.5% | 6376.72 ± 0.1% | 433.49 ± 0.2% | 0.94 | 1.00 | 4.33 | 0.86 |
| class: a word that ends in ing | 9 | 534.13 ± 0.2% | 593.96 ± 0.3% | 1025.21 ± 0.1% | 133.10 ± 1.7% | 757.88 ± 1.1% | 1141.20 ± 0.4% | 15942.66 ± 0.1% | 534.22 ± 0.2% | 0.90 | 1.00 | 4.01 | 0.70 |
| class: a word in capitals | 16 | 505.51 ± 0.2% | 541.69 ± 0.2% | 882.64 ± 0.1% | 136.96 ± 1.2% | 752.23 ± 0.9% | 1049.69 ± 0.5% | 8384.17 ± 0.4% | 505.82 ± 0.1% | 0.93 | 1.00 | 3.69 | 0.67 |
| class: a number | 6 | 637.37 ± 0.5% | 696.33 ± 0.3% | 1343.10 ± 0.2% | 41.84 ± 0.9% | 1391.60 ± 1.4% | 1866.38 ± 1.0% | 22895.57 ± 0.1% | 637.13 ± 0.2% | 0.92 | 1.00 | 15.23 | 0.46 |
| class: two capitalized words, second text | 23 | 434.08 ± 0.4% | 459.71 ± 0.5% | 671.56 ± 0.4% | 99.77 ± 0.4% | 501.75 ± 0.8% | 733.74 ± 0.7% | 6378.39 ± 0.1% | 433.81 ± 0.5% | 0.94 | 1.00 | 4.35 | 0.87 |
| other: a word between two words | 13 | 489.84 ± 0.2% | 507.36 ± 0.4% | 776.51 ± 0.1% | 131.68 ± 0.2% | 502.41 ± 1.0% | 807.72 ± 0.9% | 14806.60 ± 0.1% | 489.49 ± 0.5% | 0.97 | 1.00 | 3.72 | 0.97 |
| other: a number before a unit, second text | 15 | 399.57 ± 0.2% | 437.83 ± 0.3% | 633.59 ± 0.3% | 39.39 ± 1.1% | 631.13 ± 1.0% | 895.23 ± 1.6% | 15445.50 ± 0.1% | 399.93 ± 0.4% | 0.91 | 1.00 | 10.14 | 0.63 |
| other: a heading's start tag | 13 | 321.12 ± 0.4% | 326.74 ± 0.7% | 421.42 ± 0.7% | 12.11 ± 23.7% | 628.04 ± 1.2% | 870.98 ± 0.7% | 18463.73 ± 0.0% | 320.65 ± 0.2% | 0.98 | 1.00 | 26.51 | 0.51 |
| other: a whole word | 11 | 514.68 ± 0.1% | 548.40 ± 0.3% | 868.30 ± 0.2% | 120.32 ± 1.5% | 560.97 ± 1.6% | 835.03 ± 0.6% | 26898.83 ± 0.1% | 514.70 ± 0.3% | 0.94 | 1.00 | 4.28 | 0.92 |
| other: a line's first word, second text | 17 | 503.82 ± 0.3% | 537.84 ± 0.5% | 855.85 ± 0.6% | 128.62 ± 0.2% | 707.76 ± 1.3% | refused | refused | 505.07 ± 1.2% | 0.94 | 1.00 | 3.92 | 0.71 |
| other: fourteen octets before an x | 16 | 102.34 ± 0.3% | 145.81 ± 0.5% | 164.58 ± 0.5% | 6.87 ± 23.4% | 451.11 ± 1.1% | 421.36 ± 1.6% | 12972.56 ± 0.2% | 102.00 ± 0.5% | 0.70 | 1.00 | 14.90 | 0.23 |
| other: a Greek word | 8 | 457.01 ± 0.8% | 599.01 ± 0.4% | 1061.22 ± 0.2% | 11.29 ± 37.9% | 1384.20 ± 1.4% | 1769.77 ± 0.4% | refused | 457.31 ± 0.4% | 0.76 | 1.00 | 40.49 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17367.96 ± 0.9% | not timed | not timed | 16209.98 ± 0.9% | 1945.68 ± 14.3% | not timed | not timed | 17316.41 ± 1.4% | | 1.00 | 1.07 | 8.93 |
| 01-literal/sherlock-casei-en | 522 | 11769.74 ± 2.3% | not timed | not timed | 3591.69 ± 0.2% | 32.40 ± 5.5% | not timed | not timed | 11809.79 ± 1.9% | | 1.00 | 3.28 | 363.25 |
| 01-literal/sherlock-ru | 724 | 18017.15 ± 0.5% | not timed | not timed | 17354.54 ± 0.3% | 1374.59 ± 17.0% | not timed | not timed | 18001.27 ± 0.6% | | 1.00 | 1.04 | 13.11 |
| 01-literal/sherlock-casei-ru | 746 | 6162.72 ± 0.6% | not timed | not timed | 3324.90 ± 0.1% | 31.79 ± 0.5% | not timed | not timed | 6174.45 ± 0.1% | | 1.00 | 1.85 | 193.84 |
| 01-literal/sherlock-zh | 30 | 18429.41 ± 0.5% | not timed | not timed | 18708.28 ± 0.9% | 2592.00 ± 10.5% | not timed | not timed | 18401.48 ± 0.8% | | 1.00 | 0.99 | 7.11 |
| 02-literal-alternate/sherlock-en | 714 | 6127.25 ± 0.4% | not timed | not timed | 3928.81 ± 0.2% | 16.62 ± 0.2% | not timed | not timed | 6131.14 ± 0.9% | | 1.00 | 1.56 | 368.71 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1973.18 ± 1.1% | not timed | not timed | 698.86 ± 0.2% | 11.03 ± 0.2% | not timed | not timed | 1981.09 ± 0.9% | | 1.00 | 2.82 | 178.96 |
| 02-literal-alternate/sherlock-ru | 899 | 5565.47 ± 0.1% | not timed | not timed | 3248.67 ± 0.2% | 22.66 ± 0.1% | not timed | not timed | 5574.58 ± 0.1% | | 1.00 | 1.71 | 245.57 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2053.99 ± 0.7% | not timed | not timed | 1231.79 ± 0.3% | 9.15 ± 0.1% | not timed | not timed | 2056.42 ± 0.4% | | 1.00 | 1.67 | 224.40 |
| 02-literal-alternate/sherlock-zh | 207 | 7329.78 ± 0.3% | not timed | not timed | 4158.12 ± 0.9% | 31.51 ± 0.2% | not timed | not timed | 7341.68 ± 0.8% | | 1.00 | 1.76 | 232.63 |
| 03-date/ascii | 111817 | 133.08 ± 0.7% | not timed | not timed | 96.49 ± 0.1% | 0.21 ± 6.1% | not timed | not timed | 133.21 ± 0.4% | | 1.00 | 1.38 | 632.89 |
| 04-ruff-noqa/real | 84 | 444.79 ± 0.2% | not timed | not timed | 468.66 ± 0.1% | 19.64 ± 0.2% | not timed | not timed | 445.28 ± 0.2% | | 1.00 | 0.95 | 22.65 |
| 04-ruff-noqa/tweaked | 44 | 841.35 ± 0.1% | not timed | not timed | 462.52 ± 0.2% | 365.57 ± 0.2% | not timed | not timed | 840.51 ± 0.1% | | 1.00 | 1.82 | 2.30 |
| 05-lexer-veryl/single | 124800 | 5.34 ± 3.5% | not timed | not timed | 5.18 ± 0.2% | 0.20 ± 2.2% | not timed | not timed | 5.24 ± 1.7% | | 1.02 | 1.03 | 26.25 |
| 06-cloud-flare-redos/original | 107 | 444.48 ± 0.1% | not timed | not timed | 217.09 ± 0.1% | 24.87 ± 0.3% | not timed | not timed | 445.62 ± 0.0% | | 1.00 | 2.05 | 17.87 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.70 ± 0.3% | not timed | not timed | 227.77 ± 0.4% | 26.69 ± 0.1% | not timed | not timed | 445.74 ± 0.1% | | 1.00 | 1.96 | 16.70 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.59 ± 0.3% | not timed | not timed | 257.20 ± 0.2% | 28.88 ± 0.1% | not timed | not timed | 628.04 ± 0.1% | | 1.00 | 2.44 | 21.73 |
| 07-unicode-character-data/parse-line | 558784 | 231.17 ± 1.3% | not timed | not timed | 182.68 ± 0.1% | 43.15 ± 5.9% | not timed | not timed | 238.04 ± 2.3% | | 0.97 | 1.27 | 5.36 |
| 08-words/all-english | 56691 | 125.06 ± 0.8% | not timed | not timed | 82.88 ± 0.2% | 11.96 ± 6.9% | not timed | not timed | 124.93 ± 0.6% | | 1.00 | 1.51 | 10.46 |
| 08-words/long-english | 839 | 617.05 ± 0.6% | not timed | not timed | 595.86 ± 0.1% | 32.50 ± 0.4% | not timed | not timed | 617.78 ± 0.5% | | 1.00 | 1.04 | 18.98 |
| 09-aws-keys/full | 0 | 1000.02 ± 0.2% | not timed | not timed | 474.48 ± 0.1% | 64.43 ± 0.1% | not timed | not timed | 1001.72 ± 0.1% | | 1.00 | 2.11 | 15.52 |
| 09-aws-keys/quick | 0 | 963.36 ± 0.2% | not timed | not timed | 999.67 ± 0.3% | 420.88 ± 1.2% | not timed | not timed | 964.33 ± 0.2% | | 1.00 | 0.96 | 2.29 |
| 10-bounded-repeat/letters-en | 1833 | 576.64 ± 1.6% | not timed | not timed | 516.99 ± 0.6% | 19.59 ± 0.4% | not timed | not timed | 578.16 ± 2.3% | | 1.00 | 1.12 | 29.44 |
| 10-bounded-repeat/letters-ru | 3475 | 506.33 ± 1.1% | not timed | not timed | 480.14 ± 0.2% | 21.95 ± 17.7% | not timed | not timed | 507.21 ± 1.1% | | 1.00 | 1.05 | 23.07 |
| 10-bounded-repeat/context | 53 | 108.57 ± 2.6% | not timed | not timed | 66.40 ± 0.3% | 19.81 ± 0.1% | not timed | not timed | 108.81 ± 1.8% | | 1.00 | 1.64 | 5.48 |
| 10-bounded-repeat/capitals | 11 | 634.64 ± 8.4% | not timed | not timed | 618.25 ± 0.1% | 36.67 ± 0.1% | not timed | not timed | 636.62 ± 8.2% | | 1.00 | 1.03 | 17.31 |
| 11-unstructured-to-json/extract | 600 | 90.09 ± 1.1% | not timed | not timed | 76.30 ± 0.5% | 48.94 ± 0.6% | not timed | not timed | 90.19 ± 0.3% | | 1.00 | 1.18 | 1.84 |
| 12-dictionary/single | 1 | 559.30 ± 1.3% | not timed | not timed | 560.91 ± 0.3% | 0.41 ± 0.2% | not timed | not timed | 560.53 ± 1.2% | | 1.00 | 1.00 | 1377.97 |
| 14-quadratic/1x | 100 | 22.40 ± 2.2% | not timed | not timed | 10.06 ± 0.2% | 0.98 ± 2.8% | not timed | not timed | 22.41 ± 1.4% | | 1.00 | 2.23 | 22.83 |
| 14-quadratic/2x | 200 | 20.18 ± 1.5% | not timed | not timed | 5.56 ± 0.1% | 0.53 ± 0.5% | not timed | not timed | 20.13 ± 1.0% | | 1.00 | 3.63 | 37.82 |
| 14-quadratic/10x | 1000 | 12.43 ± 0.3% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.6% | not timed | not timed | 12.41 ± 0.4% | | 1.00 | 10.24 | 107.72 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.10 ± 2.2% | not timed | not timed | 0.34 ± 0.9% | 0.55 ± 4.5% | not timed | not timed | 1.09 ± 0.9% | | 1.01 | 3.21 | 1.98 |
| 04-ruff-noqa/compile-real | 1 | 103.91 ± 1.6% | not timed | not timed | 13.73 ± 0.4% | 140.11 ± 1.7% | not timed | not timed | 104.79 ± 1.6% | | 0.99 | 7.57 | 0.74 |
| 05-lexer-veryl/compile-single | 1 | 14.55 ± 0.9% | not timed | not timed | 2.52 ± 0.6% | 6.45 ± 1.9% | not timed | not timed | 14.48 ± 0.3% | | 1.01 | 5.77 | 2.25 |
| 07-unicode-character-data/compile | 1 | 115.81 ± 2.0% | not timed | not timed | 25.64 ± 0.8% | 36.22 ± 2.9% | not timed | not timed | 116.54 ± 1.7% | | 0.99 | 4.52 | 3.20 |
| 09-aws-keys/compile-full | 1 | 53.76 ± 0.5% | not timed | not timed | 8.26 ± 0.5% | 23.41 ± 0.9% | not timed | not timed | 53.60 ± 0.8% | | 1.00 | 6.51 | 2.30 |
| 09-aws-keys/compile-quick | 1 | 186.65 ± 1.1% | not timed | not timed | 47.28 ± 0.2% | 134.38 ± 1.8% | not timed | not timed | 186.97 ± 0.8% | | 1.00 | 3.95 | 1.39 |
| 10-bounded-repeat/compile-context | 1 | 62.88 ± 1.4% | not timed | not timed | 11.10 ± 0.2% | 16.28 ± 4.3% | not timed | not timed | 63.32 ± 0.3% | | 0.99 | 5.67 | 3.86 |
| 10-bounded-repeat/compile-capitals | 1 | 78.51 ± 2.4% | not timed | not timed | 7.96 ± 0.2% | 24.02 ± 2.1% | not timed | not timed | 78.03 ± 0.7% | | 1.01 | 9.86 | 3.27 |
| 11-unstructured-to-json/compile | 1 | 181.07 ± 0.9% | not timed | not timed | 40.92 ± 1.3% | 68.47 ± 1.3% | not timed | not timed | 181.03 ± 1.0% | | 1.00 | 4.43 | 2.64 |
| 12-dictionary/compile-single | 1 | 0.34 ± 1.1% | not timed | not timed | 0.07 ± 1.0% | 0.10 ± 22.3% | not timed | not timed | 0.34 ± 1.2% | | 1.00 | 5.02 | 3.60 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.56 ± 2.0% | not timed | not timed | 6.56 ± 0.1% | 0.58 ± 23.4% | not timed | not timed | 7.45 ± 2.4% | | 1.01 | 1.15 | 13.13 |
| dictionary/search/english-10 | 690 | 424.06 ± 7.0% | not timed | not timed | 163.71 ± 0.5% | 0.00 ± 0.1% | not timed | not timed | 426.42 ± 7.0% | | 0.99 | 2.59 | 149669.76 |
| dictionary/search/english-15 | 15 | 559.47 ± 1.5% | not timed | not timed | 558.46 ± 0.1% | 0.37 ± 0.3% | not timed | not timed | 561.46 ± 1.5% | | 1.00 | 1.00 | 1512.65 |
| folly/awyer-inn-busted | 1 | 21101.26 ± 0.1% | not timed | not timed | 142.96 ± 0.1% | 43.94 ± 6.9% | not timed | not timed | 21183.42 ± 0.1% | | 1.00 | 147.60 | 480.25 |
| folly/literal-never-match-rare | 0 | 21135.44 ± 0.5% | not timed | not timed | 19951.67 ± 0.1% | 40965.51 ± 0.4% | not timed | not timed | 21158.95 ± 0.2% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12724.39 ± 1.0% | not timed | not timed | 19910.57 ± 0.2% | 2188.86 ± 0.7% | not timed | not timed | 12744.51 ± 0.8% | | 1.00 | 0.64 | 5.81 |
| folly/literal-never-match-tricksy | 1 | 8978.28 ± 0.4% | not timed | not timed | 4409.15 ± 0.2% | 3055.75 ± 0.1% | not timed | not timed | 8991.54 ± 0.2% | | 1.00 | 2.04 | 2.94 |
| grep/every-line | 239963 | 1307.67 ± 0.7% | not timed | not timed | 960.31 ± 0.2% | 383.65 ± 19.6% | not timed | not timed | 1312.53 ± 0.5% | | 1.00 | 1.36 | 3.41 |
| grep/long-words-ascii | 5073 | 527.46 ± 0.2% | not timed | not timed | 470.20 ± 0.1% | 46.24 ± 7.6% | not timed | not timed | 526.08 ± 0.4% | | 1.00 | 1.12 | 11.41 |
| imported/leipzig/twain | 811 | 18993.64 ± 2.0% | not timed | not timed | 19629.67 ± 0.2% | 11820.45 ± 11.8% | not timed | not timed | 19019.65 ± 1.2% | | 1.00 | 0.97 | 1.61 |
| imported/leipzig/twain-insensitive | 965 | 9660.34 ± 1.8% | not timed | not timed | 4248.02 ± 0.1% | 37.43 ± 0.4% | not timed | not timed | 9792.01 ± 1.7% | | 0.99 | 2.27 | 258.12 |
| imported/leipzig/shing | 1540 | 14336.08 ± 3.7% | not timed | not timed | 13481.11 ± 0.6% | 33.62 ± 0.1% | not timed | not timed | 14713.94 ± 3.0% | | 0.97 | 1.06 | 426.39 |
| imported/leipzig/huck-saw | 262 | 8215.36 ± 3.4% | not timed | not timed | 5600.49 ± 0.1% | 30.79 ± 0.2% | not timed | not timed | 8432.12 ± 3.5% | | 0.97 | 1.47 | 266.79 |
| imported/leipzig/word-ending-nn | 262 | 602.74 ± 0.2% | not timed | not timed | 618.40 ± 0.2% | 24.69 ± 0.4% | not timed | not timed | 603.95 ± 0.2% | | 1.00 | 0.97 | 24.41 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10242.41 ± 0.3% | not timed | not timed | 4493.78 ± 1.7% | 11.41 ± 0.1% | not timed | not timed | 10283.30 ± 1.6% | | 1.00 | 2.28 | 897.32 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7827.52 ± 2.2% | not timed | not timed | 5487.33 ± 0.2% | 16.45 ± 0.1% | not timed | not timed | 7934.62 ± 2.5% | | 0.99 | 1.43 | 475.79 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4171.88 ± 0.6% | not timed | not timed | 415.06 ± 1.1% | 10.82 ± 0.1% | not timed | not timed | 4173.42 ± 1.1% | | 1.00 | 10.05 | 385.63 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7287.77 ± 3.2% | not timed | not timed | 614.71 ± 0.1% | 11.14 ± 0.0% | not timed | not timed | 7418.68 ± 2.7% | | 0.98 | 11.86 | 654.11 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7208.11 ± 2.9% | not timed | not timed | 615.72 ± 0.1% | 9.72 ± 0.0% | not timed | not timed | 7268.88 ± 1.9% | | 0.99 | 11.71 | 741.64 |
| imported/leipzig/tom-river | 2 | 6519.75 ± 1.8% | not timed | not timed | 5144.83 ± 0.4% | 31.06 ± 0.0% | not timed | not timed | 6618.21 ± 2.0% | | 0.99 | 1.27 | 209.91 |
| imported/leipzig/ing | 78424 | 602.75 ± 0.7% | not timed | not timed | 570.41 ± 0.4% | 27.78 ± 2.9% | not timed | not timed | 601.72 ± 0.7% | | 1.00 | 1.06 | 21.70 |
| imported/leipzig/ing-whitespace | 55248 | 1917.62 ± 1.4% | not timed | not timed | 2078.63 ± 0.5% | 20.53 ± 2.8% | not timed | not timed | 1929.04 ± 1.0% | | 0.99 | 0.92 | 93.42 |
| imported/leipzig/awyer-inn | 209 | 6346.55 ± 0.7% | not timed | not timed | 4283.77 ± 0.1% | 22.59 ± 0.1% | not timed | not timed | 6404.07 ± 1.0% | | 0.99 | 1.48 | 280.89 |
| imported/leipzig/quotes-bounded | 8886 | 2389.94 ± 1.4% | not timed | not timed | 3025.89 ± 0.5% | 38.15 ± 0.1% | not timed | not timed | 2390.48 ± 0.9% | | 1.00 | 0.79 | 62.64 |
| imported/leipzig/non-ascii-alternate | 2 | 12839.48 ± 1.9% | not timed | not timed | 5665.93 ± 0.1% | 50.54 ± 0.1% | not timed | not timed | 13010.13 ± 2.4% | | 0.99 | 2.27 | 254.04 |
| imported/leipzig/math-symbols | 69 | 1979.25 ± 0.4% | not timed | not timed | 613.47 ± 0.1% | 36.40 ± 0.1% | not timed | not timed | 1978.87 ± 1.2% | | 1.00 | 3.23 | 54.38 |
| imported/leipzig/bounded-strings-ending-z | 0 | 573.20 ± 0.1% | not timed | not timed | 614.96 ± 0.0% | 22.45 ± 0.2% | not timed | not timed | 575.79 ± 0.1% | | 1.00 | 0.93 | 25.53 |
| imported/lh3lh3-reb/uri | 17549 | 915.85 ± 0.1% | not timed | not timed | 1078.01 ± 0.1% | 28.53 ± 2.1% | not timed | not timed | 917.05 ± 0.1% | | 1.00 | 0.85 | 32.10 |
| imported/lh3lh3-reb/email | 15057 | 1324.51 ± 0.1% | not timed | not timed | 1169.88 ± 0.2% | 30.88 ± 2.3% | not timed | not timed | 1328.24 ± 0.1% | | 1.00 | 1.13 | 42.89 |
| imported/lh3lh3-reb/date | 668 | 1104.62 ± 0.3% | not timed | not timed | 1044.34 ± 0.1% | 50.08 ± 3.8% | not timed | not timed | 1106.52 ± 0.3% | | 1.00 | 1.06 | 22.06 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 657.33 ± 0.2% | not timed | not timed | 425.13 ± 0.1% | 15.74 ± 1.2% | not timed | not timed | 658.00 ± 0.0% | | 1.00 | 1.55 | 41.76 |
| imported/mariomka/email | 92 | 23684.28 ± 1.1% | not timed | not timed | 29501.32 ± 1.4% | 32.86 ± 0.1% | not timed | not timed | 23672.99 ± 1.3% | | 1.00 | 0.80 | 720.84 |
| imported/mariomka/uri | 5301 | 5544.99 ± 1.4% | not timed | not timed | 6107.99 ± 0.1% | 32.77 ± 0.2% | not timed | not timed | 5597.71 ± 1.1% | | 0.99 | 0.91 | 169.21 |
| imported/mariomka/ip | 5 | 2570.70 ± 2.7% | not timed | not timed | 2944.94 ± 0.2% | 21.02 ± 0.3% | not timed | not timed | 2569.89 ± 3.2% | | 1.00 | 0.87 | 122.28 |
| imported/rsc/no-exponential | 0 | 605.70 ± 0.4% | not timed | not timed | 322.39 ± 0.2% | 23.81 ± 0.4% | not timed | not timed | 609.46 ± 0.5% | | 0.99 | 1.88 | 25.44 |
| imported/rsc/literal | 1 | 2252.67 ± 11.7% | not timed | not timed | 1562.06 ± 6.3% | 204.60 ± 17.7% | not timed | not timed | 2374.55 ± 11.8% | | 0.95 | 1.44 | 11.01 |
| imported/rsc/not-literal | 2 | 876.08 ± 0.5% | not timed | not timed | 733.89 ± 0.4% | 46.15 ± 2.3% | not timed | not timed | 875.93 ± 8.6% | | 1.00 | 1.19 | 18.98 |
| imported/rsc/match-class | 1 | 1722.16 ± 3.1% | not timed | not timed | 1652.66 ± 0.4% | 58.91 ± 12.4% | not timed | not timed | 1727.22 ± 0.5% | | 1.00 | 1.04 | 29.23 |
| imported/rsc/match-class-in-range | 1 | 1728.65 ± 0.2% | not timed | not timed | 2289.81 ± 4.1% | 60.14 ± 0.2% | not timed | not timed | 1723.79 ± 0.2% | | 1.00 | 0.75 | 28.74 |
| imported/rsc/match-class-unicode | 1 | 552.80 ± 0.2% | not timed | not timed | 513.58 ± 0.2% | 72.41 ± 7.4% | not timed | not timed | 551.35 ± 2.3% | | 1.00 | 1.08 | 7.63 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1440.70 ± 0.1% | not timed | not timed | 951.71 ± 0.1% | 229.79 ± 0.7% | not timed | not timed | 1445.41 ± 0.1% | | 1.00 | 1.51 | 6.27 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21553.25 ± 0.1% | not timed | not timed | 14134.41 ± 0.1% | 3452.06 ± 0.7% | not timed | not timed | 21649.89 ± 0.0% | | 1.00 | 1.52 | 6.24 |
| imported/rsc/anchored-literal-short-match | 4 | 715.88 ± 1.9% | not timed | not timed | 487.87 ± 0.2% | 81.02 ± 15.9% | not timed | not timed | 719.49 ± 0.1% | | 0.99 | 1.47 | 8.84 |
| imported/rsc/anchored-literal-long-match | 4 | 10625.61 ± 1.7% | not timed | not timed | 7325.31 ± 0.3% | 1231.49 ± 6.1% | not timed | not timed | 10788.59 ± 2.2% | | 0.98 | 1.45 | 8.63 |
| imported/rsc/one-pass-short | 17 | 432.30 ± 1.5% | not timed | not timed | 214.05 ± 0.1% | 32.00 ± 10.9% | not timed | not timed | 430.24 ± 6.8% | | 1.00 | 2.02 | 13.51 |
| imported/rsc/one-pass-short-not | 17 | 280.53 ± 2.9% | not timed | not timed | 226.34 ± 0.1% | 29.65 ± 9.3% | not timed | not timed | 278.47 ± 2.3% | | 1.01 | 1.24 | 9.46 |
| imported/rsc/one-pass-long-prefix | 26 | 381.50 ± 8.0% | not timed | not timed | 280.35 ± 0.5% | 94.31 ± 15.3% | not timed | not timed | 389.05 ± 0.3% | | 0.98 | 1.36 | 4.05 |
| imported/rsc/one-pass-long-prefix-not | 26 | 387.20 ± 1.8% | not timed | not timed | 282.58 ± 0.3% | 64.97 ± 20.4% | not timed | not timed | 384.39 ± 2.4% | | 1.01 | 1.37 | 5.96 |
| imported/rsc/long-needle1 | 31 | 21939.10 ± 0.4% | not timed | not timed | 20139.40 ± 0.3% | 3.75 ± 0.2% | not timed | not timed | 21950.02 ± 0.2% | | 1.00 | 1.09 | 5844.83 |
| imported/rsc/long-needle2 | 31 | 22075.42 ± 0.1% | not timed | not timed | 215.97 ± 0.1% | 3.74 ± 0.2% | not timed | not timed | 22082.14 ± 0.1% | | 1.00 | 102.21 | 5898.77 |
| imported/rsc/easy0-32 | 26 | 1407.02 ± 0.6% | not timed | not timed | 1584.90 ± 4.4% | 148.26 ± 15.9% | not timed | not timed | 1406.32 ± 2.1% | | 1.00 | 0.89 | 9.49 |
| imported/rsc/easy0-1k | 26 | 12833.82 ± 0.1% | not timed | not timed | 12603.06 ± 1.5% | 2310.09 ± 14.4% | not timed | not timed | 12810.28 ± 2.3% | | 1.00 | 1.02 | 5.56 |
| imported/rsc/easy0-32k | 26 | 22686.07 ± 0.1% | not timed | not timed | 20399.71 ± 0.2% | 18790.29 ± 21.6% | not timed | not timed | 22691.09 ± 6.0% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21484.12 ± 1.5% | not timed | not timed | 19831.92 ± 1.1% | 36411.92 ± 3.7% | not timed | not timed | 21423.45 ± 0.8% | | 1.00 | 1.08 | 0.59 |
| imported/rsc/easy1-32 | 19 | 790.80 ± 2.2% | not timed | not timed | 635.84 ± 0.3% | 130.24 ± 15.5% | not timed | not timed | 809.08 ± 0.3% | | 0.98 | 1.24 | 6.07 |
| imported/rsc/easy1-1k | 19 | 16499.08 ± 2.2% | not timed | not timed | 13010.90 ± 0.1% | 2487.89 ± 14.0% | not timed | not timed | 16606.48 ± 0.4% | | 0.99 | 1.27 | 6.63 |
| imported/rsc/easy1-32k | 19 | 517438.88 ± 0.2% | not timed | not timed | 403198.84 ± 0.1% | 20475.86 ± 0.2% | not timed | not timed | 520553.70 ± 0.5% | | 0.99 | 1.28 | 25.27 |
| imported/rsc/easy1-1mb | 19 | 16591680.77 ± 0.2% | not timed | not timed | 13088356.98 ± 0.1% | 34843.17 ± 2.8% | not timed | not timed | 16711757.30 ± 0.2% | | 0.99 | 1.27 | 476.18 |
| imported/rsc/medium-32 | 27 | 778.29 ± 7.8% | not timed | not timed | 641.56 ± 0.3% | 69.75 ± 0.9% | not timed | not timed | 777.76 ± 0.3% | | 1.00 | 1.21 | 11.16 |
| imported/rsc/medium-1k | 27 | 13855.96 ± 0.2% | not timed | not timed | 11206.45 ± 0.2% | 72.10 ± 0.1% | not timed | not timed | 13852.24 ± 0.2% | | 1.00 | 1.24 | 192.18 |
| imported/rsc/medium-32k | 27 | 431148.23 ± 0.7% | not timed | not timed | 351839.12 ± 0.2% | 48.80 ± 0.2% | not timed | not timed | 431551.80 ± 0.4% | | 1.00 | 1.23 | 8835.12 |
| imported/rsc/medium-1mb | 27 | 13828330.53 ± 0.4% | not timed | not timed | 11080520.55 ± 0.0% | 48.52 ± 0.2% | not timed | not timed | 13816415.33 ± 0.2% | | 1.00 | 1.25 | 284980.19 |
| imported/rsc/hard-32 | 58 | 420.75 ± 1.8% | not timed | not timed | 367.60 ± 0.1% | 49.63 ± 7.7% | not timed | not timed | 420.46 ± 0.2% | | 1.00 | 1.14 | 8.48 |
| imported/rsc/hard-1k | 27 | 13615.64 ± 0.1% | not timed | not timed | 11750.03 ± 0.2% | 40.77 ± 0.1% | not timed | not timed | 13600.25 ± 0.1% | | 1.00 | 1.16 | 333.96 |
| imported/rsc/hard-32k | 27 | 425090.95 ± 0.0% | not timed | not timed | 362926.34 ± 0.1% | 29.38 ± 0.4% | not timed | not timed | 424967.14 ± 0.2% | | 1.00 | 1.17 | 14468.97 |
| imported/rsc/hard-1mb | 51 | 8425858.94 ± 0.1% | not timed | not timed | 7134805.74 ± 0.1% | 29.41 ± 0.1% | not timed | not timed | 8317727.95 ± 0.3% | | 1.01 | 1.18 | 286533.68 |
| imported/rsc/reallyhard0-32 | 58 | 268.44 ± 2.3% | not timed | not timed | 224.18 ± 0.1% | 49.70 ± 7.3% | not timed | not timed | 267.53 ± 0.2% | | 1.00 | 1.20 | 5.40 |
| imported/rsc/reallyhard0-1k | 27 | 583.87 ± 0.3% | not timed | not timed | 584.80 ± 0.1% | 40.80 ± 0.1% | not timed | not timed | 581.30 ± 0.5% | | 1.00 | 1.00 | 14.31 |
| imported/rsc/reallyhard0-32k | 27 | 602.38 ± 0.3% | not timed | not timed | 617.26 ± 0.2% | 29.36 ± 0.5% | not timed | not timed | 599.89 ± 0.3% | | 1.00 | 0.98 | 20.52 |
| imported/rsc/reallyhard0-1mb | 51 | 575.36 ± 0.4% | not timed | not timed | 618.27 ± 0.1% | 29.38 ± 0.2% | not timed | not timed | 570.24 ± 0.4% | | 1.01 | 0.93 | 19.58 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.02 ± 2.1% | not timed | not timed | 196.87 ± 0.1% | 61.47 ± 1.4% | not timed | not timed | 291.62 ± 8.7% | | 1.00 | 1.48 | 4.75 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6877.24 ± 0.1% | not timed | not timed | 5952.85 ± 0.1% | 34.25 ± 3.4% | not timed | not timed | 6911.21 ± 0.1% | | 1.00 | 1.16 | 200.78 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21735.58 ± 0.2% | not timed | not timed | 19242.86 ± 0.1% | 25.01 ± 0.6% | not timed | not timed | 21752.58 ± 0.0% | | 1.00 | 1.13 | 869.17 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21601.31 ± 1.6% | not timed | not timed | 19659.70 ± 2.5% | 25.11 ± 0.1% | not timed | not timed | 21511.09 ± 2.7% | | 1.00 | 1.10 | 860.34 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.22 ± 1.8% | not timed | not timed | 211.75 ± 0.5% | 61.16 ± 13.6% | not timed | not timed | 285.54 ± 3.2% | | 1.00 | 1.35 | 4.66 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5871.93 ± 0.1% | not timed | not timed | 6150.72 ± 0.1% | 33.90 ± 8.8% | not timed | not timed | 5873.53 ± 0.1% | | 1.00 | 0.95 | 173.23 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21204.32 ± 0.1% | not timed | not timed | 19355.91 ± 0.1% | 25.06 ± 0.7% | not timed | not timed | 21153.04 ± 0.3% | | 1.00 | 1.10 | 846.19 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21126.58 ± 1.7% | not timed | not timed | 19581.72 ± 1.5% | 25.06 ± 3.0% | not timed | not timed | 21116.65 ± 1.1% | | 1.00 | 1.08 | 843.06 |
| imported/sherlock/name-sherlock | 776 | 19528.46 ± 2.3% | not timed | not timed | 18422.44 ± 0.3% | 8686.59 ± 21.5% | not timed | not timed | 19506.60 ± 2.4% | | 1.00 | 1.06 | 2.25 |
| imported/sherlock/name-holmes | 2766 | 14304.95 ± 5.2% | not timed | not timed | 15485.95 ± 0.3% | 3121.80 ± 9.0% | not timed | not timed | 14582.31 ± 1.8% | | 0.98 | 0.92 | 4.58 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19427.87 ± 1.6% | not timed | not timed | 18422.55 ± 0.6% | 8021.52 ± 36.4% | not timed | not timed | 19468.99 ± 0.8% | | 1.00 | 1.05 | 2.42 |
| imported/sherlock/name-sherlock-casei | 816 | 15312.35 ± 0.4% | not timed | not timed | 4009.08 ± 0.2% | 32.50 ± 0.4% | not timed | not timed | 15353.44 ± 0.3% | | 1.00 | 3.82 | 471.12 |
| imported/sherlock/name-holmes-casei | 2802 | 9240.63 ± 3.0% | not timed | not timed | 3314.75 ± 0.1% | 37.41 ± 0.1% | not timed | not timed | 9272.24 ± 2.2% | | 1.00 | 2.79 | 247.01 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12225.86 ± 0.9% | not timed | not timed | 3945.14 ± 0.1% | 32.44 ± 0.5% | not timed | not timed | 12241.65 ± 0.2% | | 1.00 | 3.10 | 376.85 |
| imported/sherlock/name-whitespace | 1461 | 15187.59 ± 1.6% | not timed | not timed | 14458.20 ± 0.5% | 7371.42 ± 44.6% | not timed | not timed | 15261.28 ± 7.7% | | 1.00 | 1.05 | 2.06 |
| imported/sherlock/name-alt1 | 1142 | 11603.84 ± 2.1% | not timed | not timed | 16339.86 ± 0.9% | 4093.71 ± 25.7% | not timed | not timed | 11625.30 ± 0.5% | | 1.00 | 0.71 | 2.83 |
| imported/sherlock/name-alt2 | 3542 | 8852.80 ± 0.4% | not timed | not timed | 3822.34 ± 0.1% | 31.21 ± 0.2% | not timed | not timed | 8881.44 ± 0.5% | | 1.00 | 2.32 | 283.66 |
| imported/sherlock/name-alt3 | 4507 | 5555.32 ± 0.3% | not timed | not timed | 3627.23 ± 0.1% | 9.94 ± 4.1% | not timed | not timed | 5568.80 ± 0.5% | | 1.00 | 1.53 | 559.14 |
| imported/sherlock/name-alt3-casei | 4593 | 1520.22 ± 1.9% | not timed | not timed | 286.03 ± 0.1% | 6.43 ± 0.2% | not timed | not timed | 1521.87 ± 0.6% | | 1.00 | 5.31 | 236.28 |
| imported/sherlock/name-alt4 | 3686 | 6386.32 ± 0.1% | not timed | not timed | 3782.92 ± 0.1% | 31.36 ± 0.1% | not timed | not timed | 6386.03 ± 0.3% | | 1.00 | 1.69 | 203.65 |
| imported/sherlock/name-alt4-casei | 4254 | 2778.50 ± 11.7% | not timed | not timed | 2582.47 ± 0.3% | 19.82 ± 2.5% | not timed | not timed | 2795.27 ± 1.0% | | 0.99 | 1.08 | 140.16 |
| imported/sherlock/name-alt5 | 4028 | 6359.09 ± 0.3% | not timed | not timed | 3741.11 ± 0.1% | 21.81 ± 0.2% | not timed | not timed | 6356.19 ± 0.3% | | 1.00 | 1.70 | 291.56 |
| imported/sherlock/name-alt5-casei | 4104 | 3497.40 ± 2.0% | not timed | not timed | 2223.60 ± 0.5% | 14.29 ± 0.1% | not timed | not timed | 3495.51 ± 1.2% | | 1.00 | 1.57 | 244.83 |
| imported/sherlock/no-match-uncommon | 0 | 21554.58 ± 0.7% | not timed | not timed | 19460.64 ± 0.4% | 35399.06 ± 1.0% | not timed | not timed | 21590.20 ± 1.0% | | 1.00 | 1.11 | 0.61 |
| imported/sherlock/no-match-common | 0 | 19334.34 ± 0.5% | not timed | not timed | 19428.50 ± 0.4% | 1238.10 ± 0.9% | not timed | not timed | 19333.42 ± 1.0% | | 1.00 | 1.00 | 15.62 |
| imported/sherlock/no-match-really-common | 0 | 15218.88 ± 0.2% | not timed | not timed | 18588.63 ± 0.7% | 1237.37 ± 0.8% | not timed | not timed | 15221.17 ± 0.3% | | 1.00 | 0.82 | 12.30 |
| imported/sherlock/the-lower | 21654 | 2200.28 ± 1.0% | not timed | not timed | 2325.42 ± 1.1% | 237.98 ± 16.2% | not timed | not timed | 2198.88 ± 0.8% | | 1.00 | 0.95 | 9.25 |
| imported/sherlock/the-upper | 2223 | 11929.53 ± 1.5% | not timed | not timed | 13473.33 ± 0.4% | 2695.75 ± 17.8% | not timed | not timed | 12022.08 ± 1.7% | | 0.99 | 0.89 | 4.43 |
| imported/sherlock/the-casei | 23961 | 1907.75 ± 0.5% | not timed | not timed | 1319.78 ± 0.5% | 34.71 ± 37.2% | not timed | not timed | 1906.20 ± 1.7% | | 1.00 | 1.45 | 54.96 |
| imported/sherlock/everything-greedy | 581881 | 279.32 ± 1.1% | not timed | not timed | 164.86 ± 0.3% | 29.03 ± 33.8% | not timed | not timed | 278.94 ± 0.2% | | 1.00 | 1.69 | 9.62 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.20 ± 0.1% | not timed | not timed | 213.30 ± 0.3% | 33.11 ± 0.1% | not timed | not timed | 490.88 ± 0.1% | | 1.00 | 2.31 | 14.86 |
| imported/sherlock/letters | 447175 | 60.12 ± 1.0% | not timed | not timed | 32.98 ± 0.1% | 6.34 ± 31.7% | not timed | not timed | 59.79 ± 0.5% | | 1.01 | 1.82 | 9.49 |
| imported/sherlock/letters-upper | 14180 | 442.50 ± 1.1% | not timed | not timed | 370.86 ± 0.1% | 29.62 ± 20.1% | not timed | not timed | 445.63 ± 1.0% | | 0.99 | 1.19 | 14.94 |
| imported/sherlock/letters-lower | 432995 | 61.12 ± 0.5% | not timed | not timed | 34.03 ± 0.1% | 5.79 ± 25.4% | not timed | not timed | 61.10 ± 0.6% | | 1.00 | 1.80 | 10.55 |
| imported/sherlock/words | 447639 | 113.33 ± 6.8% | not timed | not timed | 82.95 ± 0.2% | 14.35 ± 17.1% | not timed | not timed | 113.81 ± 0.7% | | 1.00 | 1.37 | 7.90 |
| imported/sherlock/before-holmes | 4073 | 10200.13 ± 0.5% | not timed | not timed | 8383.18 ± 0.3% | 24.07 ± 1.5% | not timed | not timed | 10225.78 ± 0.4% | | 1.00 | 1.22 | 423.70 |
| imported/sherlock/before-after-holmes | 2593 | 9579.71 ± 0.6% | not timed | not timed | 9500.23 ± 0.3% | 23.83 ± 1.3% | not timed | not timed | 9681.86 ± 0.9% | | 0.99 | 1.01 | 401.96 |
| imported/sherlock/holmes-cochar-watson | 150 | 5240.72 ± 0.6% | not timed | not timed | 3421.25 ± 0.1% | 31.05 ± 0.1% | not timed | not timed | 5234.57 ± 0.4% | | 1.00 | 1.53 | 168.77 |
| imported/sherlock/holmes-coword-watson | 14309 | 1265.25 ± 1.2% | not timed | not timed | 1124.88 ± 0.3% | 6.78 ± 0.3% | not timed | not timed | 1267.34 ± 2.0% | | 1.00 | 1.12 | 186.71 |
| imported/sherlock/quotes | 14437 | 1451.87 ± 0.4% | not timed | not timed | 1753.81 ± 0.8% | 35.12 ± 0.1% | not timed | not timed | 1454.86 ± 0.3% | | 1.00 | 0.83 | 41.35 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17138.61 ± 0.5% | not timed | not timed | 15858.64 ± 0.7% | 36.86 ± 0.3% | not timed | not timed | 17168.90 ± 0.4% | | 1.00 | 1.08 | 465.03 |
| imported/sherlock/word-ending-n | 35297 | 471.72 ± 2.1% | not timed | not timed | 410.25 ± 0.1% | 23.58 ± 17.3% | not timed | not timed | 472.99 ± 0.4% | | 1.00 | 1.15 | 20.00 |
| imported/sherlock/repeated-class-negation | 2130 | 12489.47 ± 0.7% | not timed | not timed | 10707.26 ± 0.5% | 11.60 ± 0.0% | not timed | not timed | 12490.12 ± 0.3% | | 1.00 | 1.17 | 1077.12 |
| imported/sherlock/ing-suffix | 20547 | 560.96 ± 0.3% | not timed | not timed | 518.42 ± 0.1% | 28.91 ± 0.2% | not timed | not timed | 560.65 ± 0.2% | | 1.00 | 1.08 | 19.40 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1661.16 ± 0.3% | not timed | not timed | 2094.26 ± 0.2% | 20.55 ± 0.2% | not timed | not timed | 1657.53 ± 0.3% | | 1.00 | 0.79 | 80.85 |
| opt/accelerate/whole-line | 239963 | 458.48 ± 0.1% | not timed | not timed | 376.91 ± 0.2% | 92.06 ± 16.5% | not timed | not timed | 457.36 ± 0.4% | | 1.00 | 1.22 | 4.98 |
| opt/accelerate/non-dna | 16745 | 428.52 ± 0.7% | not timed | not timed | 399.64 ± 0.2% | 29.56 ± 17.0% | not timed | not timed | 430.90 ± 2.4% | | 0.99 | 1.07 | 14.50 |
| opt/backtrack/words-english | 40536 | 130.96 ± 0.2% | not timed | not timed | 94.32 ± 0.2% | 19.81 ± 8.7% | not timed | not timed | 131.07 ± 2.1% | | 1.00 | 1.39 | 6.61 |
| opt/fixed-length/too-small-ascii | 0 | 1337.94 ± 0.6% | not timed | not timed | 694.74 ± 1.5% | 80.43 ± 0.3% | not timed | not timed | 1345.73 ± 1.8% | | 0.99 | 1.93 | 16.63 |
| opt/fixed-length/too-big-ascii | 0 | 10394.26 ± 0.6% | not timed | not timed | 5764.72 ± 0.1% | 125.85 ± 0.9% | not timed | not timed | 10491.00 ± 0.5% | | 0.99 | 1.80 | 82.59 |
| opt/fixed-length/go33484-1 | 0 | 2007345.38 ± 0.3% | not timed | not timed | 1101966.09 ± 0.2% | 60443.63 ± 0.8% | not timed | not timed | 1999287.02 ± 0.3% | | 1.00 | 1.82 | 33.21 |
| opt/fixed-length/go33484-2 | 0 | 2010021.16 ± 0.2% | not timed | not timed | 1100604.64 ± 0.2% | 32240.71 ± 1.1% | not timed | not timed | 1999428.53 ± 0.3% | | 1.01 | 1.83 | 62.34 |
| opt/fixed-length/go33484-3 | 0 | 200463.68 ± 0.8% | not timed | not timed | 110854.46 ± 0.2% | 760.39 ± 0.3% | not timed | not timed | 199413.80 ± 0.7% | | 1.01 | 1.81 | 263.63 |
| opt/literal-alt/one-pattern | 1 | 557.08 ± 3.9% | not timed | not timed | 541.90 ± 0.2% | 0.40 ± 0.2% | not timed | not timed | 556.60 ± 1.6% | | 1.00 | 1.03 | 1390.63 |
| opt/onepass/fn-predicate | 916 | 372.46 ± 0.7% | not timed | not timed | 333.75 ± 0.2% | 200.01 ± 16.5% | not timed | not timed | 373.15 ± 1.2% | | 1.00 | 1.12 | 1.86 |
| opt/onepass/first-three-words-english | 35128 | 183.18 ± 11.7% | not timed | not timed | 202.54 ± 0.1% | 80.33 ± 15.1% | not timed | not timed | 184.21 ± 1.9% | | 0.99 | 0.90 | 2.28 |
| opt/prefilter/literal-english | 1 | 19387.39 ± 0.1% | not timed | not timed | 19618.08 ± 0.4% | 17376.68 ± 0.7% | not timed | not timed | 19396.42 ± 0.5% | | 1.00 | 0.99 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13473.27 ± 0.2% | not timed | not timed | 4315.21 ± 0.1% | 32.60 ± 0.2% | not timed | not timed | 13501.24 ± 0.3% | | 1.00 | 3.12 | 413.25 |
| opt/prefilter/literal-russian | 1 | 21539.85 ± 0.2% | not timed | not timed | 20059.04 ± 0.4% | 3319.02 ± 2.4% | not timed | not timed | 21540.06 ± 0.3% | | 1.00 | 1.07 | 6.49 |
| opt/prefilter/literal-casei-russian | 1 | 8596.07 ± 0.4% | not timed | not timed | 3894.02 ± 0.2% | 31.74 ± 0.4% | not timed | not timed | 8587.20 ± 0.2% | | 1.00 | 2.21 | 270.84 |
| opt/prefilter/rust-functions | 948 | 6754.49 ± 1.1% | not timed | not timed | 8936.53 ± 0.9% | 1863.15 ± 0.3% | not timed | not timed | 6790.20 ± 1.2% | | 0.99 | 0.76 | 3.63 |
| opt/reverse-anchored/word-end | 1 | 29551637.26 ± 0.3% | not timed | not timed | 21299504.14 ± 0.5% | 50.00 ± 0.3% | not timed | not timed | 29491619.00 ± 0.1% | | 1.00 | 1.39 | 590996.79 |
| opt/reverse-inner/holmes | 2593 | 9576.84 ± 0.7% | not timed | not timed | 9506.06 ± 0.3% | 24.02 ± 1.5% | not timed | not timed | 9659.47 ± 0.9% | | 0.99 | 1.01 | 398.65 |
| opt/reverse-inner/email | 47 | 35788.60 ± 0.8% | not timed | not timed | 44716.81 ± 0.9% | 32.41 ± 0.2% | not timed | not timed | 36023.36 ± 2.4% | | 0.99 | 0.80 | 1104.37 |
| opt/reverse-inner/factored-prefix | 3542 | 594.84 ± 0.2% | not timed | not timed | 594.24 ± 0.2% | 11.99 ± 0.1% | not timed | not timed | 594.04 ± 0.8% | | 1.00 | 1.00 | 49.62 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20338.13 ± 0.2% | not timed | not timed | 616.66 ± 0.6% | 74.95 ± 0.2% | not timed | not timed | 20599.40 ± 0.1% | | 0.99 | 32.98 | 271.35 |
| opt/reverse-inner/no-quadratic-forward | 0 | 599.70 ± 6.6% | not timed | not timed | 288.11 ± 0.1% | 24.83 ± 0.1% | not timed | not timed | 669.52 ± 4.4% | | 0.90 | 2.08 | 24.15 |
| opt/reverse-suffix/holmes | 4073 | 10189.02 ± 0.5% | not timed | not timed | 8412.49 ± 0.3% | 23.80 ± 2.5% | not timed | not timed | 10240.86 ± 0.6% | | 0.99 | 1.21 | 428.10 |
| opt/reverse-suffix/no-quadratic | 0 | 20491.26 ± 0.2% | not timed | not timed | 614.08 ± 0.1% | 75.14 ± 0.2% | not timed | not timed | 20607.19 ± 0.1% | | 0.99 | 33.37 | 272.70 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.52 ± 8.2% | not timed | not timed | 135.07 ± 0.1% | 13.52 ± 15.6% | not timed | not timed | 159.04 ± 3.3% | | 1.01 | 1.19 | 11.88 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 157.96 ± 3.0% | not timed | not timed | 131.66 ± 0.3% | 13.31 ± 14.5% | not timed | not timed | 160.37 ± 0.3% | | 0.98 | 1.20 | 11.87 |
| reported/i1095-word-repetition/unicode-search | 512 | 203.62 ± 20.9% | not timed | not timed | 0.56 ± 0.2% | 112.65 ± 0.3% | not timed | not timed | 198.40 ± 22.7% | | 1.03 | 366.84 | 1.81 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.53 ± 0.3% | not timed | not timed | 291.99 ± 0.4% | 102.84 ± 12.7% | not timed | not timed | 321.61 ± 3.4% | | 1.00 | 1.10 | 3.13 |
| reported/i13-subset-regex/original-ascii | 4094 | 10246.33 ± 1.1% | not timed | not timed | 4509.38 ± 0.7% | 11.49 ± 0.1% | not timed | not timed | 10293.96 ± 1.5% | | 1.00 | 2.27 | 891.41 |
| reported/i13-subset-regex/original-unicode | 4094 | 10235.61 ± 1.3% | not timed | not timed | 252.80 ± 3.2% | 11.50 ± 0.1% | not timed | not timed | 10280.92 ± 1.4% | | 1.00 | 40.49 | 890.01 |
| reported/i13-subset-regex/big-ascii | 1955 | 9721.79 ± 2.8% | not timed | not timed | 67.93 ± 3.5% | 9.86 ± 0.1% | not timed | not timed | 9670.95 ± 3.0% | | 1.01 | 143.11 | 986.38 |
| reported/i13-subset-regex/big-unicode | 1955 | 9662.60 ± 3.2% | not timed | not timed | 12.22 ± 54.9% | 9.85 ± 0.2% | not timed | not timed | 9756.14 ± 2.3% | | 0.99 | 790.70 | 981.17 |
| reported/i13-subset-regex/huge-ascii | 55 | 9274.63 ± 2.5% | not timed | not timed | 11.01 ± 0.0% | 8.75 ± 0.0% | not timed | not timed | 9280.34 ± 2.6% | | 1.00 | 842.03 | 1060.07 |
| reported/i13-subset-regex/huge-unicode | 55 | 9248.04 ± 2.5% | not timed | not timed | 10.97 ± 0.4% | 8.77 ± 0.1% | not timed | not timed | 9282.23 ± 2.4% | | 1.00 | 842.95 | 1054.28 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.1% | not timed | not timed | 11.01 ± 0.2% | 8.75 ± 1.1% | not timed | not timed | 5.83 ± 0.0% | | 1.01 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.87 ± 0.0% | not timed | not timed | 11.04 ± 0.3% | 8.75 ± 0.2% | not timed | not timed | 5.85 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 482.12 ± 0.3% | not timed | not timed | 104.53 ± 0.2% | 6.61 ± 0.3% | not timed | not timed | 480.84 ± 0.3% | | 1.00 | 4.61 | 72.90 |
| reported/i787-keywords/opt-ascii | 5674 | 482.05 ± 0.4% | not timed | not timed | 275.37 ± 0.1% | 10.36 ± 0.2% | not timed | not timed | 482.22 ± 0.5% | | 1.00 | 1.75 | 46.54 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.3% | not timed | not timed | 5.00 ± 0.7% | 0.05 ± 0.3% | not timed | not timed | 7.11 ± 0.1% | | 1.01 | 1.44 | 145.80 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.77 ± 0.2% | 0.01 ± 0.4% | not timed | not timed | 3.42 ± 0.2% | | 1.01 | 1.24 | 270.45 |
| slow/quadratic-haystack-1x | 100 | 22.63 ± 5.9% | not timed | not timed | 10.13 ± 0.3% | 1.01 ± 13.4% | not timed | not timed | 22.72 ± 2.8% | | 1.00 | 2.23 | 22.31 |
| slow/quadratic-haystack-2x | 200 | 20.16 ± 0.9% | not timed | not timed | 5.55 ± 0.2% | 0.55 ± 1.1% | not timed | not timed | 19.73 ± 6.8% | | 1.02 | 3.63 | 36.94 |
| unicode/codepoints/any-one | 1112064 | 291.58 ± 0.3% | not timed | not timed | 177.35 ± 0.2% | 18.50 ± 5.9% | not timed | not timed | 292.11 ± 0.4% | | 1.00 | 1.64 | 15.76 |
| unicode/codepoints/any-all | 4382592 | 291.93 ± 0.4% | not timed | not timed | 246.98 ± 0.2% | 117.48 ± 0.2% | not timed | not timed | 291.79 ± 0.6% | | 1.00 | 1.18 | 2.48 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.74 ± 0.9% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.04 ± 0.2% | not timed | not timed | 616.33 ± 0.2% | 135.54 ± 0.1% | not timed | not timed | 602.70 ± 0.3% | | 1.00 | 0.98 | 4.45 |
| unicode/overlapping-words/ascii | 6156 | 45.00 ± 0.3% | not timed | not timed | 39.01 ± 0.1% | 3.90 ± 8.4% | not timed | not timed | 45.08 ± 2.6% | | 1.00 | 1.15 | 11.53 |
| unicode/overlapping-words/english | 6156 | 20.00 ± 3.4% | not timed | not timed | 3.41 ± 0.3% | 2.36 ± 9.4% | not timed | not timed | 18.11 ± 0.2% | | 1.10 | 5.87 | 8.48 |
| unicode/overlapping-words/russian | 5710 | 9.91 ± 4.9% | not timed | not timed | 2.87 ± 0.2% | 6.35 ± 3.8% | not timed | not timed | 9.00 ± 0.2% | | 1.10 | 3.45 | 1.56 |
| unicode/word/boundary-any-english | 450561 | 126.25 ± 2.1% | not timed | not timed | 83.44 ± 0.2% | 13.02 ± 16.5% | not timed | not timed | 125.93 ± 1.6% | | 1.00 | 1.51 | 9.70 |
| unicode/word/boundary-long-english | 3466 | 609.07 ± 0.2% | not timed | not timed | 606.60 ± 0.1% | 32.59 ± 0.7% | not timed | not timed | 609.17 ± 2.0% | | 1.00 | 1.00 | 18.69 |
| unicode/word/around-holmes-english | 27 | 18091.70 ± 0.4% | not timed | not timed | 19364.49 ± 0.4% | 22.31 ± 0.4% | not timed | not timed | 18054.25 ± 0.6% | | 1.00 | 0.93 | 810.86 |
| wild/bibleref/long | 874 | 567.06 ± 0.2% | not timed | not timed | 580.84 ± 0.2% | 6.81 ± 0.2% | not timed | not timed | 565.17 ± 0.4% | | 1.00 | 0.98 | 83.25 |
| wild/bibleref/short | 30 | 27.58 ± 4.1% | not timed | not timed | 31.40 ± 0.3% | 14.05 ± 9.8% | not timed | not timed | 27.96 ± 1.5% | | 0.99 | 0.88 | 1.96 |
| wild/bibleref/line | 874 | 397.10 ± 0.1% | not timed | not timed | 218.13 ± 0.1% | 9.20 ± 0.3% | not timed | not timed | 395.73 ± 0.1% | | 1.00 | 1.82 | 43.14 |
| wild/caddy/caddy | 6 | 414.68 ± 1.9% | not timed | not timed | 246.45 ± 0.1% | 68.12 ± 16.5% | not timed | not timed | 414.08 ± 0.0% | | 1.00 | 1.68 | 6.09 |
| wild/dot-star-capture/rust-src-tools | 6 | 1061.39 ± 0.8% | not timed | not timed | 344.97 ± 0.3% | 13.52 ± 0.3% | not timed | not timed | 1062.45 ± 0.8% | | 1.00 | 3.08 | 78.52 |
| wild/ruff/noqa | 84 | 443.92 ± 0.2% | not timed | not timed | 474.85 ± 0.1% | 19.84 ± 2.2% | not timed | not timed | 444.23 ± 0.1% | | 1.00 | 0.93 | 22.37 |
| wild/ruff/unnecessary-coding-comment | 16 | 978.98 ± 0.4% | not timed | not timed | 706.36 ± 0.1% | 136.67 ± 10.9% | not timed | not timed | 980.01 ± 0.6% | | 1.00 | 1.39 | 7.16 |
| wild/ruff/string-quote-prefix | 2972 | 1414.70 ± 0.8% | not timed | not timed | 444.00 ± 0.1% | 317.42 ± 25.2% | not timed | not timed | 1412.70 ± 0.7% | | 1.00 | 3.19 | 4.46 |
| wild/ruff/space-around-operator | 1224378 | 222.56 ± 1.9% | not timed | not timed | 188.23 ± 0.1% | 18.23 ± 1.4% | not timed | not timed | 223.15 ± 2.0% | | 1.00 | 1.18 | 12.21 |
| wild/ruff/shebang | 282 | 1020.39 ± 0.5% | not timed | not timed | 330.66 ± 0.1% | 112.17 ± 12.1% | not timed | not timed | 1020.56 ± 0.4% | | 1.00 | 3.09 | 9.10 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13579.43 ± 0.2% | not timed | not timed | 13900.91 ± 0.5% | 6924.80 ± 0.6% | not timed | not timed | 13564.82 ± 0.3% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12899.12 ± 0.1% | not timed | not timed | 13545.89 ± 0.5% | 6419.88 ± 0.3% | not timed | not timed | 12884.62 ± 0.4% | | 1.00 | 0.95 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12678.74 ± 0.4% | not timed | not timed | 13752.25 ± 0.3% | 6673.51 ± 1.3% | not timed | not timed | 12697.35 ± 0.4% | | 1.00 | 0.92 | 1.90 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9751.97 ± 0.2% | not timed | not timed | 13700.26 ± 0.2% | 6743.26 ± 1.3% | not timed | not timed | 9744.47 ± 0.2% | | 1.00 | 0.71 | 1.45 |
| wild/url/search | 234965 | 464.66 ± 0.3% | not timed | not timed | 66.31 ± 0.6% | 2.22 ± 0.8% | not timed | not timed | 465.23 ± 0.4% | | 1.00 | 7.01 | 209.53 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 43.2% | not timed | not timed | 0.01 ± 1.2% | 0.01 ± 18.4% | not timed | not timed | 0.03 ± 63.6% | | 1.00 | 3.08 | 3.60 |
| dictionary/compile/english-15 | 1 | 0.34 ± 20.7% | not timed | not timed | 0.07 ± 0.4% | 0.10 ± 17.8% | not timed | not timed | 0.34 ± 0.4% | | 0.99 | 4.91 | 3.31 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 11.5% | not timed | not timed | 0.02 ± 0.4% | 35.60 ± 4.5% | not timed | not timed | 0.22 ± 2.9% | | 1.02 | 11.74 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.35 ± 3.6% | not timed | not timed | 11.55 ± 0.3% | 61.53 ± 21.4% | not timed | not timed | 46.41 ± 2.6% | | 1.00 | 4.01 | 0.75 |
| reported/i787-keywords/compile | 1 | 35.66 ± 17.7% | not timed | not timed | 2.13 ± 1.0% | 17.16 ± 26.6% | not timed | not timed | 35.86 ± 0.5% | | 0.99 | 16.78 | 2.08 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 368.21 ± 1.7% | not timed | not timed | 127.54 ± 0.2% | 570.49 ± 8.3% | not timed | not timed | 370.71 ± 1.6% | | 0.99 | 2.89 | 0.65 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.25 ± 1.7% | not timed | not timed | 4.06 ± 1.1% | 44.25 ± 18.0% | not timed | not timed | 45.34 ± 19.6% | | 1.00 | 11.13 | 1.02 |
| unicode/compile/one-letter | 53 | 6.47 ± 10.4% | not timed | not timed | 4.59 ± 0.5% | 66.07 ± 2.2% | not timed | not timed | 6.50 ± 12.5% | | 1.00 | 1.41 | 0.0980 |
| unicode/compile/fifty-letters | 1 | 1.01 ± 17.2% | not timed | not timed | 0.10 ± 0.7% | 68.48 ± 8.4% | not timed | not timed | 1.02 ± 16.9% | | 0.99 | 10.13 | 0.0148 |
| unicode/compile/fifty-letters-ascii | 1 | 220.01 ± 7.7% | not timed | not timed | 52.92 ± 0.7% | 193.62 ± 7.9% | not timed | not timed | 225.52 ± 6.7% | | 0.98 | 4.16 | 1.14 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 354.48 ± 12.9% | not timed | not timed | 45.41 ± 0.1% | 687.07 ± 24.3% | not timed | not timed | 356.43 ± 2.6% | | 0.99 | 7.81 | 0.52 |
| unicode/compile/match-every-line-ascii | 4 | 609.62 ± 20.3% | not timed | not timed | 145.16 ± 0.1% | 662.03 ± 28.5% | not timed | not timed | 628.39 ± 6.4% | | 0.97 | 4.20 | 0.92 |
| unicode/compile/negated-class-matches-codepoint | 1 | 308.84 ± 12.7% | not timed | not timed | 51.13 ± 0.1% | 1254.56 ± 16.6% | not timed | not timed | 314.79 ± 4.9% | | 0.98 | 6.04 | 0.25 |
| wild/bibleref/compile | 3 | 5.64 ± 4.5% | not timed | not timed | 1.95 ± 0.6% | 31.60 ± 18.4% | not timed | not timed | 5.73 ± 20.4% | | 0.98 | 2.90 | 0.18 |
| wild/url/compile | 1 | 0.49 ± 14.4% | not timed | not timed | 0.15 ± 0.5% | 0.46 ± 12.0% | not timed | not timed | 0.55 ± 17.1% | | 0.90 | 3.40 | 1.07 |

