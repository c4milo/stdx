# bench-regex

| Field | Value |
|---|---|
| Commit | 793beb4 |
| Version | v0.10.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 9V74 80-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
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
| literal: a word | 217 | 48019.13 ± 1.6% | 11802.68 ± 0.1% | 34.25 ± 0.8% | 38180.40 ± 7.6% | 11834.89 ± 2.4% | 12.73 ± 0.2% | 106.87 ± 2.4% | 48240.20 ± 0.5% | 4.07 | 1.00 | 1.26 | 4.06 |
| literal: a word that is not there | 0 | 62096.09 ± 1.9% | 10986.72 ± 0.5% | 31.97 ± 0.7% | 45362.12 ± 1.3% | 43179.22 ± 2.4% | 12.55 ± 0.8% | 100.83 ± 19.3% | 61417.11 ± 1.7% | 5.65 | 1.01 | 1.37 | 1.44 |
| literal: one of four words | 661 | 15400.80 ± 2.5% | 1646.54 ± 0.6% | 18.19 ± 9.6% | 11108.12 ± 0.6% | 24.87 ± 2.3% | 4.48 ± 0.8% | 7.61 ± 1.6% | 15482.11 ± 1.0% | 9.35 | 0.99 | 1.39 | 619.14 |
| literal: a word in any case | 217 | 42903.17 ± 0.7% | 1765.64 ± 2.2% | 25.58 ± 1.8% | 11270.13 ± 1.5% | 46.85 ± 1.9% | refused | differs | 42923.77 ± 0.8% | 24.30 | 1.00 | 3.81 | 915.80 |
| literal: an href attribute | 33 | 41247.54 ± 2.9% | 615.27 ± 0.4% | 32.82 ± 0.4% | 34895.78 ± 2.6% | 2748.25 ± 15.4% | 9.50 ± 8.0% | 93.19 ± 1.3% | 41228.50 ± 0.4% | 67.04 | 1.00 | 1.18 | 15.01 |
| literal: a word, second text | 123 | 53653.90 ± 1.3% | 6279.99 ± 8.1% | 33.79 ± 1.0% | 39196.87 ± 2.2% | 11175.28 ± 6.8% | 14.36 ± 1.1% | 90.65 ± 2.5% | 53574.74 ± 0.8% | 8.54 | 1.00 | 1.37 | 4.80 |
| class: two capitalized words | 1331 | 1125.47 ± 1.6% | 611.68 ± 0.3% | 31.67 ± 0.5% | 574.81 ± 0.4% | 44.18 ± 2.6% | 10.94 ± 1.7% | 79.74 ± 0.4% | 1126.29 ± 1.4% | 1.84 | 1.00 | 1.96 | 25.47 |
| class: a word that ends in ing | 3399 | 581.52 ± 0.7% | 581.90 ± 2.4% | 22.51 ± 0.8% | 539.76 ± 0.8% | 32.76 ± 7.5% | 6.17 ± 0.4% | 20.46 ± 0.3% | 580.61 ± 1.2% | 1.00 | 1.00 | 1.08 | 17.75 |
| class: a word in capitals | 2332 | 1562.75 ± 0.5% | 617.19 ± 0.2% | 31.45 ± 1.0% | 565.75 ± 0.5% | 47.90 ± 2.7% | 12.39 ± 0.7% | 101.54 ± 13.4% | 1560.27 ± 0.7% | 2.53 | 1.00 | 2.76 | 32.62 |
| class: a number | 8288 | 3044.99 ± 0.7% | 846.04 ± 0.2% | 34.02 ± 3.3% | 1794.57 ± 5.9% | 44.97 ± 12.1% | 0.38 ± 0.7% | 75.14 ± 1.7% | 3045.22 ± 0.8% | 3.60 | 1.00 | 1.70 | 67.71 |
| class: two capitalized words, second text | 5359 | 519.08 ± 1.7% | 523.90 ± 0.2% | 27.09 ± 0.2% | 478.68 ± 0.3% | 38.00 ± 17.7% | 12.73 ± 0.3% | 74.22 ± 1.5% | 522.24 ± 1.4% | 0.99 | 0.99 | 1.08 | 13.66 |
| other: a word between two words | 6104 | 855.96 ± 4.5% | 587.16 ± 2.0% | 28.42 ± 8.6% | 806.37 ± 1.9% | 120.56 ± 11.2% | 8.43 ± 0.8% | 83.08 ± 1.4% | 859.01 ± 0.7% | 1.46 | 1.00 | 1.06 | 7.10 |
| other: a number before a unit, second text | 1481 | 10661.82 ± 2.1% | 1169.47 ± 2.6% | 32.32 ± 1.7% | 8227.26 ± 0.4% | 44.33 ± 7.3% | 13.27 ± 0.7% | 77.30 ± 7.5% | 10683.57 ± 2.1% | 9.12 | 1.00 | 1.30 | 240.51 |
| other: a heading's start tag | 110 | 24590.01 ± 1.0% | 747.13 ± 0.1% | 33.99 ± 0.6% | 2621.59 ± 16.5% | 2028.10 ± 4.2% | 11.68 ± 3.7% | 110.10 ± 3.7% | 24668.83 ± 0.3% | 32.91 | 1.00 | 9.38 | 12.12 |
| other: a whole word | 217 | 31062.03 ± 1.6% | 607.81 ± 0.3% | 31.25 ± 0.6% | 28020.68 ± 1.7% | 53.96 ± 11.8% | 11.01 ± 0.2% | 62.61 ± 0.5% | 31090.69 ± 1.4% | 51.11 | 1.00 | 1.11 | 575.62 |
| other: a line's first word, second text | 3716 | 2991.50 ± 3.4% | 597.64 ± 0.3% | 36.22 ± 0.5% | 2325.58 ± 2.9% | 69.86 ± 4.1% | refused | refused | 2942.12 ± 1.5% | 5.01 | 1.02 | 1.29 | 42.82 |
| other: fourteen octets before an x | 87 | 34709.28 ± 0.7% | 244.92 ± 4.3% | 8.87 ± 1.1% | 3448.10 ± 1.0% | 11.52 ± 1.4% | differs | 19.73 ± 2.2% | 34427.08 ± 0.7% | 141.72 | 1.01 | 10.07 | 3013.48 |
| other: a Greek word | 21815 | 567.36 ± 0.4% | 437.40 ± 1.5% | 44.00 ± 1.9% | 304.54 ± 0.9% | 56.38 ± 8.5% | differs | refused | 566.31 ± 1.4% | 1.30 | 1.00 | 1.86 | 10.06 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 32.08 ± 3.4% | 31.02 ± 0.3% | 1.13 ± 1.2% | 19.88 ± 0.7% | 2.34 ± 1.4% | differs | 4.09 ± 1.3% | 31.14 ± 5.6% | 1.03 | 1.03 | 1.61 | 13.72 |
| a UUID | 32895 | 27.57 ± 0.3% | 27.65 ± 1.1% | 0.90 ± 1.1% | 15.12 ± 0.2% | 3.01 ± 11.7% | 0.52 ± 0.6% | 3.52 ± 0.4% | 27.27 ± 0.9% | 1.00 | 1.01 | 1.82 | 9.15 |
| an IPv4 address | 33176 | 40.23 ± 0.7% | 40.17 ± 0.5% | 2.47 ± 2.1% | 28.50 ± 7.7% | 6.98 ± 1.6% | differs | 4.16 ± 0.7% | 40.27 ± 0.4% | 1.00 | 1.00 | 1.41 | 5.76 |
| a date and time | 32954 | 37.93 ± 1.0% | 37.85 ± 1.7% | 1.86 ± 0.8% | 21.62 ± 0.5% | 8.19 ± 2.9% | 0.91 ± 0.7% | 7.15 ± 5.1% | 37.99 ± 0.9% | 1.00 | 1.00 | 1.75 | 4.63 |
| a field path | 32606 | 33.57 ± 1.3% | 33.87 ± 0.3% | 1.24 ± 1.0% | 22.46 ± 0.7% | 3.50 ± 6.3% | differs | 2.97 ± 2.5% | 34.01 ± 2.0% | 0.99 | 0.99 | 1.49 | 9.60 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 10.85 ± 1.1% | 10.90 ± 0.3% | 10.16 ± 2.4% | 13.27 ± 0.6% | 5.85 ± 1.6% | 0.75 ± 0.8% | none | 10.90 ± 0.2% | 1.00 | 1.00 | 0.82 | 1.86 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 242.32 ± 0.2% | 242.58 ± 11.2% | 282.61 ± 0.6% | 102.05 ± 0.9% | 240.68 ± 16.3% | 694.08 ± 1.1% | 4834.13 ± 0.5% | 242.28 ± 1.4% | 1.00 | 1.00 | 2.37 | 1.01 |
| a UUID | 62 | 163.00 ± 0.5% | 163.26 ± 0.8% | 181.39 ± 0.6% | 57.13 ± 11.6% | 117.72 ± 18.6% | 248.50 ± 3.0% | 5216.40 ± 0.3% | 163.06 ± 0.7% | 1.00 | 1.00 | 2.85 | 1.38 |
| an IPv4 address | 29 | 463.50 ± 6.1% | 464.89 ± 0.3% | 650.14 ± 3.2% | 87.06 ± 0.3% | 134.29 ± 30.2% | 411.84 ± 10.9% | 8877.08 ± 12.3% | 465.13 ± 6.8% | 1.00 | 1.00 | 5.32 | 3.45 |
| a date and time | 56 | 343.64 ± 2.0% | 344.36 ± 1.4% | 434.30 ± 1.0% | 85.73 ± 0.9% | 156.69 ± 3.5% | 471.44 ± 2.7% | 5277.91 ± 2.9% | 346.38 ± 0.9% | 1.00 | 0.99 | 4.01 | 2.19 |
| a field path | 39 | 238.31 ± 1.2% | 238.31 ± 2.1% | 277.47 ± 0.2% | 94.71 ± 1.8% | 222.63 ± 4.4% | 739.52 ± 12.2% | 5839.15 ± 0.3% | 238.15 ± 0.5% | 1.00 | 1.00 | 2.52 | 1.07 |
| literal: a word | 7 | 711.01 ± 1.3% | 761.66 ± 0.5% | 1357.95 ± 2.4% | 645.74 ± 1.5% | 782.74 ± 2.8% | 1569.54 ± 1.2% | 34429.95 ± 0.6% | 711.30 ± 0.5% | 0.93 | 1.00 | 1.10 | 0.91 |
| literal: a word that is not there | 8 | 684.57 ± 0.7% | 738.22 ± 2.6% | 1268.55 ± 2.4% | 598.99 ± 1.5% | 756.65 ± 1.8% | 1475.11 ± 0.8% | 32712.80 ± 1.5% | 685.24 ± 0.8% | 0.93 | 1.00 | 1.14 | 0.90 |
| literal: one of four words | 26 | 273.74 ± 0.8% | 438.31 ± 0.4% | 588.06 ± 0.7% | 53.60 ± 1.8% | 281.42 ± 24.4% | 566.37 ± 1.1% | 15964.14 ± 20.3% | 274.63 ± 1.0% | 0.62 | 1.00 | 5.11 | 0.97 |
| literal: a word in any case | 11 | 492.26 ± 1.2% | 520.89 ± 0.2% | 760.11 ± 0.4% | 18.50 ± 17.2% | 824.93 ± 17.4% | refused | 21644.70 ± 2.6% | 491.56 ± 1.0% | 0.95 | 1.00 | 26.61 | 0.60 |
| literal: an href attribute | 12 | 382.97 ± 0.7% | 395.00 ± 0.6% | 516.46 ± 1.9% | 50.57 ± 1.2% | 564.32 ± 1.3% | 1236.01 ± 1.6% | 24081.54 ± 0.6% | 382.00 ± 0.9% | 0.97 | 1.00 | 7.57 | 0.68 |
| literal: a word, second text | 10 | 635.83 ± 0.4% | 691.81 ± 0.9% | 1144.82 ± 0.8% | 537.93 ± 1.4% | 648.77 ± 2.9% | 1300.62 ± 0.9% | 29451.45 ± 1.1% | 635.60 ± 0.9% | 0.92 | 1.00 | 1.18 | 0.98 |
| class: two capitalized words | 23 | 502.02 ± 1.7% | 543.80 ± 0.5% | 790.28 ± 1.5% | 120.67 ± 0.5% | 596.19 ± 1.6% | 1212.20 ± 15.7% | 7835.95 ± 10.4% | 503.17 ± 1.9% | 0.92 | 1.00 | 4.16 | 0.84 |
| class: a word that ends in ing | 9 | 616.86 ± 16.6% | 700.21 ± 0.6% | 1214.23 ± 0.2% | 148.14 ± 1.4% | 844.05 ± 8.8% | 1749.33 ± 14.5% | 19089.66 ± 0.7% | 616.84 ± 0.8% | 0.88 | 1.00 | 4.16 | 0.73 |
| class: a word in capitals | 16 | 563.00 ± 1.0% | 613.68 ± 0.2% | 984.44 ± 0.2% | 152.99 ± 0.9% | 877.85 ± 7.2% | 1658.37 ± 14.1% | 10495.47 ± 0.1% | 563.48 ± 0.7% | 0.92 | 1.00 | 3.68 | 0.64 |
| class: a number | 6 | 687.79 ± 1.2% | 763.66 ± 0.8% | 1410.25 ± 0.3% | 46.75 ± 1.5% | 1622.19 ± 1.7% | 3004.12 ± 1.3% | 25730.94 ± 19.4% | 688.66 ± 1.6% | 0.90 | 1.00 | 14.71 | 0.42 |
| class: two capitalized words, second text | 23 | 503.01 ± 0.3% | 544.23 ± 0.7% | 795.80 ± 1.0% | 119.78 ± 1.1% | 588.69 ± 2.4% | 1243.34 ± 14.3% | 7839.63 ± 7.0% | 502.15 ± 1.4% | 0.92 | 1.00 | 4.20 | 0.85 |
| other: a word between two words | 13 | 602.80 ± 2.1% | 628.40 ± 0.2% | 984.89 ± 1.1% | 154.77 ± 4.6% | 574.91 ± 6.0% | 1318.30 ± 2.7% | 17129.55 ± 1.9% | 604.12 ± 0.7% | 0.96 | 1.00 | 3.89 | 1.05 |
| other: a number before a unit, second text | 15 | 428.49 ± 1.6% | 479.65 ± 1.4% | 686.77 ± 2.1% | 43.62 ± 1.3% | 714.42 ± 2.0% | 1425.21 ± 9.6% | 16791.59 ± 5.3% | 428.68 ± 5.4% | 0.89 | 1.00 | 9.82 | 0.60 |
| other: a heading's start tag | 13 | 391.59 ± 0.5% | 399.34 ± 0.5% | 530.50 ± 0.3% | 48.26 ± 0.8% | 705.67 ± 33.7% | 1357.09 ± 1.3% | 20630.68 ± 1.4% | 391.88 ± 0.3% | 0.98 | 1.00 | 8.11 | 0.55 |
| other: a whole word | 11 | 617.07 ± 1.2% | 659.70 ± 1.3% | 1053.20 ± 0.7% | 140.91 ± 0.8% | 672.55 ± 2.2% | 1357.05 ± 2.1% | 29028.95 ± 1.6% | 611.04 ± 2.4% | 0.94 | 1.01 | 4.38 | 0.92 |
| other: a line's first word, second text | 17 | 569.24 ± 1.8% | 619.72 ± 2.8% | 993.30 ± 0.6% | 147.25 ± 0.7% | 799.18 ± 2.3% | refused | refused | 571.57 ± 0.6% | 0.92 | 1.00 | 3.87 | 0.71 |
| other: fourteen octets before an x | 16 | 104.98 ± 1.5% | 156.32 ± 0.6% | 180.75 ± 26.4% | 17.81 ± 16.2% | 513.06 ± 11.7% | 560.71 ± 6.1% | 15642.28 ± 0.4% | 104.83 ± 1.0% | 0.67 | 1.00 | 5.89 | 0.20 |
| other: a Greek word | 8 | 468.38 ± 0.4% | 650.29 ± 1.9% | 1096.29 ± 1.4% | 62.33 ± 0.8% | 1611.52 ± 12.6% | 2809.63 ± 2.0% | refused | 467.29 ± 2.2% | 0.72 | 1.00 | 7.51 | 0.29 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 53756.11 ± 1.6% | not timed | not timed | 33639.02 ± 0.7% | 2655.90 ± 18.1% | not timed | not timed | 53874.90 ± 0.8% | | 1.00 | 1.60 | 20.24 |
| 01-literal/sherlock-casei-en | 522 | 43770.10 ± 6.6% | not timed | not timed | 8990.97 ± 0.8% | 33.54 ± 12.2% | not timed | not timed | 43716.10 ± 4.4% | | 1.00 | 4.87 | 1305.03 |
| 01-literal/sherlock-ru | 724 | 53010.93 ± 4.5% | not timed | not timed | 34390.29 ± 0.9% | 1265.55 ± 7.3% | not timed | not timed | 54469.53 ± 4.7% | | 0.97 | 1.54 | 41.89 |
| 01-literal/sherlock-casei-ru | 746 | 12074.53 ± 0.7% | not timed | not timed | 7767.06 ± 0.5% | 37.55 ± 6.3% | not timed | not timed | 12132.92 ± 1.0% | | 1.00 | 1.55 | 321.54 |
| 01-literal/sherlock-zh | 30 | 60522.73 ± 0.6% | not timed | not timed | 43175.22 ± 1.2% | 1630.61 ± 1.3% | not timed | not timed | 60698.95 ± 0.3% | | 1.00 | 1.40 | 37.12 |
| 02-literal-alternate/sherlock-en | 714 | 14034.38 ± 0.3% | not timed | not timed | 10888.71 ± 0.2% | 19.00 ± 1.8% | not timed | not timed | 14095.26 ± 0.2% | | 1.00 | 1.29 | 738.75 |
| 02-literal-alternate/sherlock-casei-en | 725 | 5048.42 ± 29.0% | not timed | not timed | 2301.21 ± 0.8% | 12.07 ± 6.8% | not timed | not timed | 5106.40 ± 3.1% | | 0.99 | 2.19 | 418.18 |
| 02-literal-alternate/sherlock-ru | 899 | 10603.59 ± 0.4% | not timed | not timed | 9745.34 ± 1.1% | 25.19 ± 25.8% | not timed | not timed | 10593.23 ± 4.9% | | 1.00 | 1.09 | 420.95 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2495.43 ± 2.6% | not timed | not timed | 1193.70 ± 1.1% | 10.60 ± 3.9% | not timed | not timed | 2511.96 ± 6.4% | | 0.99 | 2.09 | 235.38 |
| 02-literal-alternate/sherlock-zh | 207 | 19729.05 ± 21.2% | not timed | not timed | 12570.32 ± 5.2% | 35.39 ± 12.1% | not timed | not timed | 19828.86 ± 1.6% | | 0.99 | 1.57 | 557.54 |
| 03-date/ascii | 111817 | 141.84 ± 0.7% | not timed | not timed | 99.77 ± 3.4% | 0.23 ± 4.6% | not timed | not timed | 144.33 ± 0.7% | | 0.98 | 1.42 | 627.46 |
| 04-ruff-noqa/real | 84 | 501.09 ± 0.9% | not timed | not timed | 511.63 ± 0.4% | 20.71 ± 1.3% | not timed | not timed | 502.79 ± 0.3% | | 1.00 | 0.98 | 24.20 |
| 04-ruff-noqa/tweaked | 44 | 902.65 ± 0.6% | not timed | not timed | 514.53 ± 2.6% | 366.48 ± 1.2% | not timed | not timed | 914.23 ± 0.5% | | 0.99 | 1.75 | 2.46 |
| 05-lexer-veryl/single | 124800 | 4.32 ± 2.4% | not timed | not timed | 5.45 ± 0.4% | 0.25 ± 5.2% | not timed | not timed | 4.40 ± 1.1% | | 0.98 | 0.79 | 17.01 |
| 06-cloud-flare-redos/original | 107 | 457.07 ± 1.7% | not timed | not timed | 227.95 ± 2.1% | 25.84 ± 5.4% | not timed | not timed | 456.58 ± 0.8% | | 1.00 | 2.01 | 17.69 |
| 06-cloud-flare-redos/simplified-short | 102 | 448.35 ± 1.2% | not timed | not timed | 235.83 ± 0.8% | 27.65 ± 0.7% | not timed | not timed | 458.11 ± 1.2% | | 0.98 | 1.90 | 16.22 |
| 06-cloud-flare-redos/simplified-long | 10000 | 583.60 ± 0.1% | not timed | not timed | 259.24 ± 7.8% | 29.90 ± 20.2% | not timed | not timed | 583.39 ± 3.6% | | 1.00 | 2.25 | 19.52 |
| 07-unicode-character-data/parse-line | 558784 | 247.55 ± 1.8% | not timed | not timed | 191.25 ± 0.1% | 45.79 ± 9.1% | not timed | not timed | 248.30 ± 1.8% | | 1.00 | 1.29 | 5.41 |
| 08-words/all-english | 56691 | 129.62 ± 0.7% | not timed | not timed | 83.71 ± 0.5% | 12.42 ± 14.1% | not timed | not timed | 120.07 ± 3.4% | | 1.08 | 1.55 | 10.44 |
| 08-words/long-english | 839 | 620.23 ± 0.4% | not timed | not timed | 584.33 ± 0.5% | 33.18 ± 0.6% | not timed | not timed | 619.04 ± 0.5% | | 1.00 | 1.06 | 18.69 |
| 09-aws-keys/full | 0 | 1079.80 ± 0.7% | not timed | not timed | 544.32 ± 1.0% | 67.27 ± 0.6% | not timed | not timed | 1081.56 ± 0.3% | | 1.00 | 1.98 | 16.05 |
| 09-aws-keys/quick | 0 | 1211.04 ± 0.3% | not timed | not timed | 958.88 ± 2.7% | 417.14 ± 3.8% | not timed | not timed | 1213.80 ± 5.7% | | 1.00 | 1.26 | 2.90 |
| 10-bounded-repeat/letters-en | 1833 | 679.14 ± 0.6% | not timed | not timed | 556.03 ± 0.7% | 22.89 ± 1.5% | not timed | not timed | 678.48 ± 0.9% | | 1.00 | 1.22 | 29.68 |
| 10-bounded-repeat/letters-ru | 3475 | 524.48 ± 0.9% | not timed | not timed | 482.79 ± 1.0% | 25.05 ± 9.4% | not timed | not timed | 521.93 ± 2.0% | | 1.00 | 1.09 | 20.94 |
| 10-bounded-repeat/context | 53 | 109.82 ± 3.0% | not timed | not timed | 68.67 ± 6.5% | 22.35 ± 4.0% | not timed | not timed | 110.22 ± 3.3% | | 1.00 | 1.60 | 4.91 |
| 10-bounded-repeat/capitals | 11 | 638.15 ± 8.9% | not timed | not timed | 602.52 ± 0.8% | 40.12 ± 1.1% | not timed | not timed | 639.53 ± 8.2% | | 1.00 | 1.06 | 15.90 |
| 11-unstructured-to-json/extract | 600 | 73.02 ± 5.1% | not timed | not timed | 80.69 ± 0.9% | 51.87 ± 13.2% | not timed | not timed | 73.77 ± 5.5% | | 0.99 | 0.90 | 1.41 |
| 12-dictionary/single | 1 | 508.10 ± 1.4% | not timed | not timed | 480.43 ± 0.2% | 0.38 ± 8.4% | not timed | not timed | 513.18 ± 1.3% | | 0.99 | 1.06 | 1331.64 |
| 14-quadratic/1x | 100 | 27.94 ± 2.2% | not timed | not timed | 12.14 ± 1.0% | 1.01 ± 1.9% | not timed | not timed | 28.01 ± 1.8% | | 1.00 | 2.30 | 27.69 |
| 14-quadratic/2x | 200 | 25.16 ± 0.8% | not timed | not timed | 6.12 ± 1.0% | 0.55 ± 1.8% | not timed | not timed | 25.09 ± 2.1% | | 1.00 | 4.11 | 45.71 |
| 14-quadratic/10x | 1000 | 14.77 ± 1.2% | not timed | not timed | 1.21 ± 0.5% | 0.12 ± 2.9% | not timed | not timed | 14.93 ± 1.9% | | 0.99 | 12.19 | 125.21 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.23 ± 2.4% | not timed | not timed | 0.47 ± 0.7% | 0.63 ± 4.9% | not timed | not timed | 1.24 ± 2.6% | | 0.99 | 2.59 | 1.94 |
| 04-ruff-noqa/compile-real | 1 | 120.41 ± 1.3% | not timed | not timed | 16.88 ± 0.4% | 161.01 ± 6.3% | not timed | not timed | 121.10 ± 1.0% | | 0.99 | 7.13 | 0.75 |
| 05-lexer-veryl/compile-single | 1 | 15.95 ± 0.8% | not timed | not timed | 2.95 ± 1.5% | 7.85 ± 2.5% | not timed | not timed | 15.97 ± 0.7% | | 1.00 | 5.40 | 2.03 |
| 07-unicode-character-data/compile | 1 | 129.29 ± 1.1% | not timed | not timed | 29.40 ± 1.9% | 44.04 ± 4.1% | not timed | not timed | 130.37 ± 1.0% | | 0.99 | 4.40 | 2.94 |
| 09-aws-keys/compile-full | 1 | 55.28 ± 0.6% | not timed | not timed | 9.79 ± 0.8% | 27.60 ± 0.5% | not timed | not timed | 55.20 ± 1.0% | | 1.00 | 5.65 | 2.00 |
| 09-aws-keys/compile-quick | 1 | 188.86 ± 1.3% | not timed | not timed | 57.54 ± 0.9% | 155.54 ± 4.6% | not timed | not timed | 191.72 ± 0.7% | | 0.99 | 3.28 | 1.21 |
| 10-bounded-repeat/compile-context | 1 | 58.13 ± 0.5% | not timed | not timed | 14.15 ± 1.6% | 20.18 ± 3.6% | not timed | not timed | 58.26 ± 1.1% | | 1.00 | 4.11 | 2.88 |
| 10-bounded-repeat/compile-capitals | 1 | 85.99 ± 15.2% | not timed | not timed | 10.39 ± 0.7% | 29.27 ± 2.4% | not timed | not timed | 86.38 ± 1.5% | | 1.00 | 8.27 | 2.94 |
| 11-unstructured-to-json/compile | 1 | 195.09 ± 1.0% | not timed | not timed | 47.01 ± 0.6% | 78.88 ± 2.0% | not timed | not timed | 197.18 ± 12.6% | | 0.99 | 4.15 | 2.47 |
| 12-dictionary/compile-single | 1 | 0.34 ± 1.1% | not timed | not timed | 0.08 ± 49.9% | 0.12 ± 28.6% | not timed | not timed | 0.34 ± 3.4% | | 1.00 | 4.13 | 2.94 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.15 ± 1.6% | not timed | not timed | 6.93 ± 1.4% | 0.58 ± 19.7% | not timed | not timed | 7.03 ± 4.2% | | 1.02 | 1.03 | 12.35 |
| dictionary/search/english-10 | 690 | 371.41 ± 6.4% | not timed | not timed | 152.29 ± 2.9% | 0.01 ± 1.1% | not timed | not timed | 370.31 ± 6.6% | | 1.00 | 2.44 | 54035.34 |
| dictionary/search/english-15 | 15 | 507.94 ± 2.1% | not timed | not timed | 481.95 ± 2.0% | 0.37 ± 1.2% | not timed | not timed | 512.56 ± 1.4% | | 0.99 | 1.05 | 1388.16 |
| folly/awyer-inn-busted | 1 | 24063.90 ± 0.3% | not timed | not timed | 132.19 ± 0.2% | 48.45 ± 1.7% | not timed | not timed | 24086.97 ± 31.6% | | 1.00 | 182.03 | 496.67 |
| folly/literal-never-match-rare | 0 | 67541.76 ± 0.5% | not timed | not timed | 46263.52 ± 1.3% | 69080.50 ± 1.2% | not timed | not timed | 67434.56 ± 0.2% | | 1.00 | 1.46 | 0.98 |
| folly/literal-never-match-frequent | 0 | 52867.35 ± 1.6% | not timed | not timed | 45968.98 ± 15.0% | 2586.17 ± 0.4% | not timed | not timed | 53397.00 ± 2.4% | | 0.99 | 1.15 | 20.44 |
| folly/literal-never-match-tricksy | 1 | 27202.49 ± 1.1% | not timed | not timed | 6149.26 ± 46.3% | 1724.27 ± 0.3% | not timed | not timed | 27136.01 ± 0.8% | | 1.00 | 4.42 | 15.78 |
| grep/every-line | 239963 | 1371.84 ± 1.0% | not timed | not timed | 966.57 ± 1.3% | 380.33 ± 21.1% | not timed | not timed | 1415.02 ± 0.8% | | 0.97 | 1.42 | 3.61 |
| grep/long-words-ascii | 5073 | 558.42 ± 2.5% | not timed | not timed | 495.38 ± 4.3% | 51.88 ± 7.9% | not timed | not timed | 557.98 ± 0.7% | | 1.00 | 1.13 | 10.76 |
| imported/leipzig/twain | 811 | 55493.22 ± 3.1% | not timed | not timed | 42792.97 ± 37.6% | 13006.67 ± 11.1% | not timed | not timed | 55952.10 ± 3.9% | | 0.99 | 1.30 | 4.27 |
| imported/leipzig/twain-insensitive | 965 | 16255.35 ± 3.6% | not timed | not timed | 13368.60 ± 2.0% | 42.76 ± 2.7% | not timed | not timed | 16303.26 ± 5.3% | | 1.00 | 1.22 | 380.12 |
| imported/leipzig/shing | 1540 | 29639.86 ± 3.2% | not timed | not timed | 22092.53 ± 1.4% | 35.95 ± 4.3% | not timed | not timed | 29576.08 ± 1.6% | | 1.00 | 1.34 | 824.55 |
| imported/leipzig/huck-saw | 262 | 24679.74 ± 3.1% | not timed | not timed | 18693.61 ± 1.5% | 35.48 ± 0.6% | not timed | not timed | 24698.00 ± 19.5% | | 1.00 | 1.32 | 695.68 |
| imported/leipzig/word-ending-nn | 262 | 606.14 ± 1.2% | not timed | not timed | 602.84 ± 1.9% | 24.94 ± 2.0% | not timed | not timed | 608.74 ± 0.2% | | 1.00 | 1.01 | 24.30 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11309.18 ± 1.2% | not timed | not timed | 3857.27 ± 2.0% | 11.63 ± 1.6% | not timed | not timed | 11344.03 ± 0.7% | | 1.00 | 2.93 | 972.38 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 21175.86 ± 1.6% | not timed | not timed | 17458.95 ± 2.9% | 17.81 ± 1.3% | not timed | not timed | 21101.52 ± 2.7% | | 1.00 | 1.21 | 1189.03 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5480.68 ± 1.6% | not timed | not timed | 788.23 ± 0.5% | 11.28 ± 3.5% | not timed | not timed | 5459.97 ± 1.7% | | 1.00 | 6.95 | 485.85 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 17338.45 ± 5.0% | not timed | not timed | 600.87 ± 0.6% | 7.82 ± 0.3% | not timed | not timed | 17076.66 ± 15.7% | | 1.02 | 28.86 | 2217.35 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 16235.28 ± 3.4% | not timed | not timed | 599.93 ± 0.4% | 7.92 ± 0.9% | not timed | not timed | 16478.27 ± 6.6% | | 0.99 | 27.06 | 2050.75 |
| imported/leipzig/tom-river | 2 | 12704.89 ± 1.1% | not timed | not timed | 13056.96 ± 2.0% | 34.61 ± 0.7% | not timed | not timed | 12676.69 ± 2.6% | | 1.00 | 0.97 | 367.10 |
| imported/leipzig/ing | 78424 | 593.82 ± 1.1% | not timed | not timed | 560.15 ± 0.3% | 28.39 ± 3.2% | not timed | not timed | 572.00 ± 0.7% | | 1.04 | 1.06 | 20.91 |
| imported/leipzig/ing-whitespace | 55248 | 1903.73 ± 1.7% | not timed | not timed | 2149.73 ± 5.0% | 20.52 ± 3.7% | not timed | not timed | 1909.54 ± 6.3% | | 1.00 | 0.89 | 92.77 |
| imported/leipzig/awyer-inn | 209 | 10663.71 ± 0.8% | not timed | not timed | 13404.16 ± 2.9% | 22.02 ± 0.4% | not timed | not timed | 10616.26 ± 9.4% | | 1.00 | 0.80 | 484.37 |
| imported/leipzig/quotes-bounded | 8886 | 2297.08 ± 1.2% | not timed | not timed | 3276.75 ± 0.2% | 40.40 ± 1.5% | not timed | not timed | 2291.87 ± 5.1% | | 1.00 | 0.70 | 56.85 |
| imported/leipzig/non-ascii-alternate | 2 | 39629.24 ± 5.2% | not timed | not timed | 19459.37 ± 1.7% | 56.68 ± 7.9% | not timed | not timed | 39653.13 ± 1.5% | | 1.00 | 2.04 | 699.21 |
| imported/leipzig/math-symbols | 69 | 1819.45 ± 0.5% | not timed | not timed | 603.73 ± 0.8% | 39.12 ± 6.0% | not timed | not timed | 1820.68 ± 2.5% | | 1.00 | 3.01 | 46.51 |
| imported/leipzig/bounded-strings-ending-z | 0 | 604.75 ± 3.3% | not timed | not timed | 603.91 ± 0.3% | 20.44 ± 1.9% | not timed | not timed | 608.64 ± 0.4% | | 0.99 | 1.00 | 29.59 |
| imported/lh3lh3-reb/uri | 17549 | 961.01 ± 1.3% | not timed | not timed | 1122.98 ± 1.5% | 30.64 ± 4.1% | not timed | not timed | 959.12 ± 31.7% | | 1.00 | 0.86 | 31.37 |
| imported/lh3lh3-reb/email | 15057 | 1448.25 ± 0.7% | not timed | not timed | 1122.21 ± 1.6% | 33.61 ± 2.1% | not timed | not timed | 1448.61 ± 1.3% | | 1.00 | 1.29 | 43.09 |
| imported/lh3lh3-reb/date | 668 | 1164.82 ± 1.1% | not timed | not timed | 1016.67 ± 2.1% | 54.58 ± 5.5% | not timed | not timed | 1169.59 ± 0.4% | | 1.00 | 1.15 | 21.34 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 748.79 ± 1.7% | not timed | not timed | 442.99 ± 1.1% | 16.76 ± 2.1% | not timed | not timed | 757.76 ± 2.5% | | 0.99 | 1.69 | 44.67 |
| imported/mariomka/email | 92 | 39328.68 ± 1.8% | not timed | not timed | 59385.44 ± 0.9% | 35.85 ± 0.8% | not timed | not timed | 39615.10 ± 1.9% | | 0.99 | 0.66 | 1097.16 |
| imported/mariomka/uri | 5301 | 6642.89 ± 0.7% | not timed | not timed | 7764.54 ± 1.2% | 35.69 ± 2.4% | not timed | not timed | 6670.61 ± 0.8% | | 1.00 | 0.86 | 186.14 |
| imported/mariomka/ip | 5 | 2517.06 ± 5.0% | not timed | not timed | 2315.73 ± 1.5% | 22.97 ± 5.3% | not timed | not timed | 2515.46 ± 4.3% | | 1.00 | 1.09 | 109.60 |
| imported/rsc/no-exponential | 0 | 863.07 ± 1.9% | not timed | not timed | 420.68 ± 2.5% | 24.50 ± 1.5% | not timed | not timed | 874.52 ± 0.9% | | 0.99 | 2.05 | 35.22 |
| imported/rsc/literal | 1 | 2661.46 ± 7.7% | not timed | not timed | 2158.13 ± 1.3% | 237.76 ± 14.2% | not timed | not timed | 2640.67 ± 4.7% | | 1.01 | 1.23 | 11.19 |
| imported/rsc/not-literal | 2 | 1072.98 ± 3.9% | not timed | not timed | 843.85 ± 19.1% | 54.25 ± 8.6% | not timed | not timed | 1077.01 ± 4.4% | | 1.00 | 1.27 | 19.78 |
| imported/rsc/match-class | 1 | 1999.03 ± 2.6% | not timed | not timed | 1808.03 ± 1.7% | 67.83 ± 7.2% | not timed | not timed | 1980.89 ± 1.6% | | 1.01 | 1.11 | 29.47 |
| imported/rsc/match-class-in-range | 1 | 1994.49 ± 2.0% | not timed | not timed | 3324.79 ± 1.1% | 69.89 ± 6.9% | not timed | not timed | 1991.45 ± 2.2% | | 1.00 | 0.60 | 28.54 |
| imported/rsc/match-class-unicode | 1 | 574.39 ± 1.7% | not timed | not timed | 518.85 ± 1.5% | 82.74 ± 2.8% | not timed | not timed | 560.03 ± 1.5% | | 1.03 | 1.11 | 6.94 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1504.77 ± 0.5% | not timed | not timed | 1135.41 ± 0.7% | 342.51 ± 0.8% | not timed | not timed | 1507.20 ± 0.5% | | 1.00 | 1.33 | 4.39 |
| imported/rsc/anchored-literal-long-non-match | 0 | 22628.83 ± 0.4% | not timed | not timed | 17122.29 ± 0.9% | 5181.57 ± 0.7% | not timed | not timed | 22620.94 ± 0.3% | | 1.00 | 1.32 | 4.37 |
| imported/rsc/anchored-literal-short-match | 4 | 772.55 ± 2.9% | not timed | not timed | 568.15 ± 1.7% | 109.47 ± 13.8% | not timed | not timed | 768.26 ± 21.4% | | 1.01 | 1.36 | 7.06 |
| imported/rsc/anchored-literal-long-match | 4 | 11603.11 ± 6.9% | not timed | not timed | 8389.00 ± 6.2% | 1613.51 ± 21.4% | not timed | not timed | 11768.09 ± 24.3% | | 0.99 | 1.38 | 7.19 |
| imported/rsc/one-pass-short | 17 | 491.33 ± 5.7% | not timed | not timed | 260.30 ± 4.6% | 38.15 ± 11.8% | not timed | not timed | 528.33 ± 28.0% | | 0.93 | 1.89 | 12.88 |
| imported/rsc/one-pass-short-not | 17 | 320.91 ± 3.1% | not timed | not timed | 270.46 ± 0.8% | 33.36 ± 13.4% | not timed | not timed | 319.25 ± 21.8% | | 1.01 | 1.19 | 9.62 |
| imported/rsc/one-pass-long-prefix | 26 | 453.28 ± 5.9% | not timed | not timed | 323.35 ± 0.6% | 129.88 ± 13.7% | not timed | not timed | 460.85 ± 3.4% | | 0.98 | 1.40 | 3.49 |
| imported/rsc/one-pass-long-prefix-not | 26 | 461.73 ± 3.7% | not timed | not timed | 323.25 ± 0.8% | 89.51 ± 11.1% | not timed | not timed | 467.95 ± 10.0% | | 0.99 | 1.43 | 5.16 |
| imported/rsc/long-needle1 | 31 | 68502.48 ± 0.6% | not timed | not timed | 45782.95 ± 0.5% | 4.19 ± 1.7% | not timed | not timed | 68687.29 ± 2.5% | | 1.00 | 1.50 | 16333.40 |
| imported/rsc/long-needle2 | 31 | 68081.55 ± 0.9% | not timed | not timed | 225.94 ± 13.2% | 4.19 ± 1.3% | not timed | not timed | 67446.20 ± 22.1% | | 1.01 | 301.33 | 16237.68 |
| imported/rsc/easy0-32 | 26 | 1873.36 ± 5.7% | not timed | not timed | 1920.96 ± 1.4% | 145.43 ± 34.5% | not timed | not timed | 1838.22 ± 16.4% | | 1.02 | 0.98 | 12.88 |
| imported/rsc/easy0-1k | 26 | 21510.68 ± 13.7% | not timed | not timed | 20632.48 ± 0.4% | 2601.81 ± 14.1% | not timed | not timed | 21134.43 ± 2.8% | | 1.02 | 1.04 | 8.27 |
| imported/rsc/easy0-32k | 26 | 65567.78 ± 1.7% | not timed | not timed | 43458.04 ± 26.2% | 26030.19 ± 29.3% | not timed | not timed | 65158.17 ± 1.5% | | 1.01 | 1.51 | 2.52 |
| imported/rsc/easy0-1mb | 26 | 72993.14 ± 3.0% | not timed | not timed | 45519.09 ± 1.8% | 67094.97 ± 1.6% | not timed | not timed | 73091.25 ± 1.6% | | 1.00 | 1.60 | 1.09 |
| imported/rsc/easy1-32 | 19 | 900.68 ± 3.7% | not timed | not timed | 765.66 ± 1.6% | 150.39 ± 9.2% | not timed | not timed | 911.16 ± 2.3% | | 0.99 | 1.18 | 5.99 |
| imported/rsc/easy1-1k | 19 | 18584.89 ± 3.8% | not timed | not timed | 15608.04 ± 4.6% | 2675.18 ± 16.7% | not timed | not timed | 18462.63 ± 4.1% | | 1.01 | 1.19 | 6.95 |
| imported/rsc/easy1-32k | 19 | 584380.04 ± 2.1% | not timed | not timed | 492116.40 ± 0.9% | 28924.76 ± 22.9% | not timed | not timed | 590150.71 ± 3.2% | | 0.99 | 1.19 | 20.20 |
| imported/rsc/easy1-1mb | 19 | 18790795.08 ± 0.6% | not timed | not timed | 15647913.78 ± 1.8% | 67425.44 ± 9.9% | not timed | not timed | 18741984.95 ± 2.5% | | 1.00 | 1.20 | 278.69 |
| imported/rsc/medium-32 | 27 | 849.37 ± 1.8% | not timed | not timed | 697.05 ± 2.0% | 82.92 ± 13.2% | not timed | not timed | 855.53 ± 0.3% | | 0.99 | 1.22 | 10.24 |
| imported/rsc/medium-1k | 27 | 15302.35 ± 1.5% | not timed | not timed | 13203.39 ± 1.0% | 82.83 ± 0.5% | not timed | not timed | 15238.06 ± 0.7% | | 1.00 | 1.16 | 184.73 |
| imported/rsc/medium-32k | 27 | 477070.62 ± 4.8% | not timed | not timed | 412424.33 ± 2.9% | 53.89 ± 1.3% | not timed | not timed | 469304.26 ± 2.7% | | 1.02 | 1.16 | 8851.92 |
| imported/rsc/medium-1mb | 27 | 15039295.02 ± 2.1% | not timed | not timed | 13181640.90 ± 1.7% | 53.96 ± 2.1% | not timed | not timed | 15074313.68 ± 2.4% | | 1.00 | 1.14 | 278688.56 |
| imported/rsc/hard-32 | 58 | 446.66 ± 16.3% | not timed | not timed | 390.81 ± 1.5% | 51.94 ± 9.9% | not timed | not timed | 442.13 ± 2.9% | | 1.01 | 1.14 | 8.60 |
| imported/rsc/hard-1k | 27 | 14353.91 ± 1.3% | not timed | not timed | 12892.36 ± 1.6% | 44.89 ± 7.7% | not timed | not timed | 14469.45 ± 1.8% | | 0.99 | 1.11 | 319.78 |
| imported/rsc/hard-32k | 27 | 461092.34 ± 0.7% | not timed | not timed | 398137.72 ± 2.9% | 29.43 ± 2.8% | not timed | not timed | 460441.05 ± 0.6% | | 1.00 | 1.16 | 15669.65 |
| imported/rsc/hard-1mb | 51 | 8922562.45 ± 0.8% | not timed | not timed | 7811513.58 ± 2.7% | 29.59 ± 0.5% | not timed | not timed | 8962514.43 ± 12.2% | | 1.00 | 1.14 | 301522.39 |
| imported/rsc/reallyhard0-32 | 58 | 282.97 ± 19.4% | not timed | not timed | 244.96 ± 22.2% | 52.80 ± 2.0% | not timed | not timed | 284.73 ± 0.4% | | 0.99 | 1.16 | 5.36 |
| imported/rsc/reallyhard0-1k | 27 | 592.66 ± 0.6% | not timed | not timed | 578.95 ± 0.7% | 45.04 ± 42.7% | not timed | not timed | 592.38 ± 0.2% | | 1.00 | 1.02 | 13.16 |
| imported/rsc/reallyhard0-32k | 27 | 608.53 ± 0.2% | not timed | not timed | 603.16 ± 0.1% | 19.57 ± 0.6% | not timed | not timed | 608.63 ± 0.3% | | 1.00 | 1.01 | 31.10 |
| imported/rsc/reallyhard0-1mb | 51 | 608.55 ± 0.2% | not timed | not timed | 603.38 ± 1.5% | 29.61 ± 5.6% | not timed | not timed | 608.02 ± 14.6% | | 1.00 | 1.01 | 20.55 |
| imported/rsc/reallyreallyhard0-32 | 47 | 339.06 ± 2.0% | not timed | not timed | 209.71 ± 0.9% | 66.46 ± 14.9% | not timed | not timed | 339.12 ± 6.0% | | 1.00 | 1.62 | 5.10 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7871.50 ± 0.4% | not timed | not timed | 7726.62 ± 0.6% | 36.51 ± 1.3% | not timed | not timed | 7853.58 ± 0.7% | | 1.00 | 1.02 | 215.59 |
| imported/rsc/reallyreallyhard0-32k | 16 | 52394.49 ± 0.3% | not timed | not timed | 36690.96 ± 0.7% | 24.69 ± 2.1% | not timed | not timed | 52116.46 ± 0.8% | | 1.01 | 1.43 | 2121.99 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 64106.37 ± 1.4% | not timed | not timed | 45659.99 ± 20.0% | 24.91 ± 0.9% | not timed | not timed | 63857.18 ± 0.8% | | 1.00 | 1.40 | 2573.95 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 326.89 ± 8.3% | not timed | not timed | 216.23 ± 0.8% | 66.31 ± 14.3% | not timed | not timed | 319.46 ± 2.9% | | 1.02 | 1.51 | 4.93 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6275.18 ± 0.8% | not timed | not timed | 7491.40 ± 0.3% | 36.92 ± 1.0% | not timed | not timed | 6281.16 ± 12.5% | | 1.00 | 0.84 | 169.95 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 48261.38 ± 0.6% | not timed | not timed | 36103.16 ± 4.8% | 24.90 ± 10.1% | not timed | not timed | 48202.90 ± 0.3% | | 1.00 | 1.34 | 1938.28 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 63519.44 ± 0.5% | not timed | not timed | 45161.68 ± 0.6% | 24.96 ± 0.6% | not timed | not timed | 63100.00 ± 0.9% | | 1.01 | 1.41 | 2544.41 |
| imported/sherlock/name-sherlock | 776 | 52792.26 ± 0.7% | not timed | not timed | 40209.47 ± 1.0% | 11320.47 ± 18.8% | not timed | not timed | 53292.11 ± 1.2% | | 0.99 | 1.31 | 4.66 |
| imported/sherlock/name-holmes | 2766 | 30039.85 ± 1.3% | not timed | not timed | 30215.18 ± 2.6% | 3772.34 ± 27.8% | not timed | not timed | 29765.04 ± 2.2% | | 1.01 | 0.99 | 7.96 |
| imported/sherlock/name-sherlock-holmes | 1365 | 53084.81 ± 5.0% | not timed | not timed | 40406.91 ± 1.7% | 8928.89 ± 23.5% | not timed | not timed | 53717.55 ± 2.9% | | 0.99 | 1.31 | 5.95 |
| imported/sherlock/name-sherlock-casei | 816 | 47528.81 ± 0.2% | not timed | not timed | 11530.49 ± 0.2% | 33.24 ± 2.6% | not timed | not timed | 47616.37 ± 0.4% | | 1.00 | 4.12 | 1429.82 |
| imported/sherlock/name-holmes-casei | 2802 | 23708.34 ± 0.6% | not timed | not timed | 7633.66 ± 0.4% | 43.58 ± 1.1% | not timed | not timed | 23765.12 ± 2.0% | | 1.00 | 3.11 | 544.03 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 37962.82 ± 0.4% | not timed | not timed | 11205.38 ± 0.5% | 33.01 ± 3.0% | not timed | not timed | 37963.63 ± 1.0% | | 1.00 | 3.39 | 1149.95 |
| imported/sherlock/name-whitespace | 1461 | 27757.25 ± 1.1% | not timed | not timed | 27988.45 ± 0.7% | 9357.28 ± 17.5% | not timed | not timed | 27933.16 ± 1.3% | | 0.99 | 0.99 | 2.97 |
| imported/sherlock/name-alt1 | 1142 | 28696.39 ± 1.7% | not timed | not timed | 29735.84 ± 7.5% | 5326.70 ± 17.6% | not timed | not timed | 28849.51 ± 3.7% | | 0.99 | 0.97 | 5.39 |
| imported/sherlock/name-alt2 | 3542 | 17344.18 ± 0.9% | not timed | not timed | 10091.38 ± 0.6% | 34.80 ± 0.9% | not timed | not timed | 17776.00 ± 3.2% | | 0.98 | 1.72 | 498.33 |
| imported/sherlock/name-alt3 | 4507 | 11801.41 ± 1.1% | not timed | not timed | 9214.25 ± 0.3% | 10.17 ± 0.8% | not timed | not timed | 11820.45 ± 1.2% | | 1.00 | 1.28 | 1159.91 |
| imported/sherlock/name-alt3-casei | 4593 | 3510.15 ± 4.5% | not timed | not timed | 1301.45 ± 1.2% | 6.92 ± 16.8% | not timed | not timed | 3498.61 ± 3.9% | | 1.00 | 2.70 | 507.04 |
| imported/sherlock/name-alt4 | 3686 | 9928.20 ± 0.7% | not timed | not timed | 8043.19 ± 4.0% | 34.78 ± 2.3% | not timed | not timed | 9683.64 ± 1.2% | | 1.03 | 1.23 | 285.45 |
| imported/sherlock/name-alt4-casei | 4254 | 5407.24 ± 3.2% | not timed | not timed | 4466.06 ± 1.9% | 20.60 ± 2.5% | not timed | not timed | 5397.70 ± 1.3% | | 1.00 | 1.21 | 262.53 |
| imported/sherlock/name-alt5 | 4028 | 14422.32 ± 1.0% | not timed | not timed | 9678.86 ± 0.5% | 23.67 ± 0.9% | not timed | not timed | 14760.68 ± 0.7% | | 0.98 | 1.49 | 609.21 |
| imported/sherlock/name-alt5-casei | 4104 | 6973.89 ± 0.6% | not timed | not timed | 2996.24 ± 1.8% | 14.97 ± 35.5% | not timed | not timed | 6856.81 ± 1.5% | | 1.02 | 2.33 | 466.00 |
| imported/sherlock/no-match-uncommon | 0 | 69008.90 ± 0.5% | not timed | not timed | 58062.31 ± 0.7% | 58125.81 ± 1.1% | not timed | not timed | 68780.61 ± 0.6% | | 1.00 | 1.19 | 1.19 |
| imported/sherlock/no-match-common | 0 | 66550.46 ± 2.4% | not timed | not timed | 58010.36 ± 0.2% | 2132.91 ± 14.1% | not timed | not timed | 67229.93 ± 0.6% | | 0.99 | 1.15 | 31.20 |
| imported/sherlock/no-match-really-common | 0 | 52244.83 ± 1.1% | not timed | not timed | 49639.62 ± 2.0% | 2146.82 ± 0.8% | not timed | not timed | 52215.07 ± 1.0% | | 1.00 | 1.05 | 24.34 |
| imported/sherlock/the-lower | 21654 | 3318.44 ± 1.7% | not timed | not timed | 4578.33 ± 1.8% | 275.08 ± 28.6% | not timed | not timed | 3317.84 ± 0.9% | | 1.00 | 0.72 | 12.06 |
| imported/sherlock/the-upper | 2223 | 22327.39 ± 1.6% | not timed | not timed | 29295.55 ± 0.5% | 2991.61 ± 21.2% | not timed | not timed | 22466.93 ± 1.1% | | 0.99 | 0.76 | 7.46 |
| imported/sherlock/the-casei | 23961 | 2988.88 ± 1.4% | not timed | not timed | 1361.44 ± 0.4% | 39.83 ± 22.0% | not timed | not timed | 3001.01 ± 12.9% | | 1.00 | 2.20 | 75.05 |
| imported/sherlock/everything-greedy | 581881 | 288.68 ± 1.5% | not timed | not timed | 173.21 ± 2.0% | 27.74 ± 26.1% | not timed | not timed | 288.42 ± 0.9% | | 1.00 | 1.67 | 10.41 |
| imported/sherlock/everything-greedy-nl | 594933 | 509.34 ± 0.7% | not timed | not timed | 222.76 ± 2.4% | 30.88 ± 1.4% | not timed | not timed | 506.79 ± 1.9% | | 1.01 | 2.29 | 16.49 |
| imported/sherlock/letters | 447175 | 60.20 ± 16.3% | not timed | not timed | 33.60 ± 1.6% | 5.95 ± 19.0% | not timed | not timed | 64.74 ± 10.5% | | 0.93 | 1.79 | 10.11 |
| imported/sherlock/letters-upper | 14180 | 444.28 ± 0.6% | not timed | not timed | 369.44 ± 1.8% | 31.11 ± 1.6% | not timed | not timed | 447.64 ± 0.5% | | 0.99 | 1.20 | 14.28 |
| imported/sherlock/letters-lower | 432995 | 66.39 ± 1.7% | not timed | not timed | 34.59 ± 3.5% | 6.60 ± 46.5% | not timed | not timed | 66.85 ± 1.6% | | 0.99 | 1.92 | 10.06 |
| imported/sherlock/words | 447639 | 121.33 ± 1.1% | not timed | not timed | 83.71 ± 0.9% | 14.61 ± 36.6% | not timed | not timed | 122.55 ± 0.7% | | 0.99 | 1.45 | 8.31 |
| imported/sherlock/before-holmes | 4073 | 13616.17 ± 0.7% | not timed | not timed | 13323.63 ± 1.2% | 23.68 ± 1.1% | not timed | not timed | 13620.49 ± 0.9% | | 1.00 | 1.02 | 575.04 |
| imported/sherlock/before-after-holmes | 2593 | 13146.91 ± 0.4% | not timed | not timed | 14995.14 ± 0.3% | 23.79 ± 2.6% | not timed | not timed | 13196.26 ± 0.7% | | 1.00 | 0.88 | 552.57 |
| imported/sherlock/holmes-cochar-watson | 150 | 10046.18 ± 1.3% | not timed | not timed | 7652.23 ± 1.0% | 35.15 ± 0.7% | not timed | not timed | 9907.34 ± 2.6% | | 1.01 | 1.31 | 285.79 |
| imported/sherlock/holmes-coword-watson | 14309 | 1270.41 ± 3.6% | not timed | not timed | 1230.58 ± 1.2% | 7.62 ± 0.5% | not timed | not timed | 1268.92 ± 0.8% | | 1.00 | 1.03 | 166.79 |
| imported/sherlock/quotes | 14437 | 1524.66 ± 0.9% | not timed | not timed | 2271.05 ± 4.2% | 37.27 ± 1.5% | not timed | not timed | 1524.23 ± 1.7% | | 1.00 | 0.67 | 40.90 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 35437.39 ± 0.5% | not timed | not timed | 31017.38 ± 0.6% | 40.11 ± 1.5% | not timed | not timed | 35112.39 ± 0.4% | | 1.01 | 1.14 | 883.43 |
| imported/sherlock/word-ending-n | 35297 | 469.85 ± 1.1% | not timed | not timed | 404.54 ± 0.1% | 23.48 ± 21.8% | not timed | not timed | 471.96 ± 1.0% | | 1.00 | 1.16 | 20.01 |
| imported/sherlock/repeated-class-negation | 2130 | 16764.03 ± 0.3% | not timed | not timed | 16546.41 ± 0.6% | 11.85 ± 3.1% | not timed | not timed | 16717.76 ± 15.1% | | 1.00 | 1.01 | 1414.13 |
| imported/sherlock/ing-suffix | 20547 | 569.43 ± 6.1% | not timed | not timed | 510.59 ± 0.7% | 28.87 ± 24.6% | not timed | not timed | 550.81 ± 1.3% | | 1.03 | 1.12 | 19.72 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1674.09 ± 2.4% | not timed | not timed | 2893.01 ± 2.9% | 20.98 ± 0.7% | not timed | not timed | 1678.16 ± 5.0% | | 1.00 | 0.58 | 79.80 |
| opt/accelerate/whole-line | 239963 | 500.39 ± 9.7% | not timed | not timed | 413.99 ± 0.4% | 92.30 ± 16.4% | not timed | not timed | 432.79 ± 0.8% | | 1.16 | 1.21 | 5.42 |
| opt/accelerate/non-dna | 16745 | 449.43 ± 0.9% | not timed | not timed | 437.14 ± 3.1% | 33.32 ± 23.1% | not timed | not timed | 416.42 ± 0.6% | | 1.08 | 1.03 | 13.49 |
| opt/backtrack/words-english | 40536 | 130.94 ± 6.7% | not timed | not timed | 110.21 ± 0.8% | 22.46 ± 8.7% | not timed | not timed | 132.03 ± 4.4% | | 0.99 | 1.19 | 5.83 |
| opt/fixed-length/too-small-ascii | 0 | 1370.19 ± 2.6% | not timed | not timed | 707.98 ± 2.2% | 123.51 ± 2.7% | not timed | not timed | 1363.04 ± 1.5% | | 1.01 | 1.94 | 11.09 |
| opt/fixed-length/too-big-ascii | 0 | 11185.52 ± 0.8% | not timed | not timed | 6271.66 ± 0.6% | 151.36 ± 6.0% | not timed | not timed | 11207.56 ± 2.3% | | 1.00 | 1.78 | 73.90 |
| opt/fixed-length/go33484-1 | 0 | 2148884.45 ± 0.3% | not timed | not timed | 1207780.02 ± 1.2% | 90080.97 ± 0.6% | not timed | not timed | 2153574.29 ± 1.0% | | 1.00 | 1.78 | 23.86 |
| opt/fixed-length/go33484-2 | 0 | 2151648.26 ± 0.6% | not timed | not timed | 1206835.08 ± 0.8% | 29929.53 ± 0.8% | not timed | not timed | 2154455.32 ± 0.7% | | 1.00 | 1.78 | 71.89 |
| opt/fixed-length/go33484-3 | 0 | 215096.02 ± 0.5% | not timed | not timed | 120681.77 ± 0.3% | 937.60 ± 0.9% | not timed | not timed | 214612.00 ± 1.3% | | 1.00 | 1.78 | 229.41 |
| opt/literal-alt/one-pattern | 1 | 606.83 ± 2.1% | not timed | not timed | 562.71 ± 0.3% | 0.39 ± 3.8% | not timed | not timed | 606.34 ± 2.3% | | 1.00 | 1.08 | 1567.24 |
| opt/onepass/fn-predicate | 916 | 427.20 ± 2.7% | not timed | not timed | 394.07 ± 1.8% | 208.64 ± 13.6% | not timed | not timed | 427.47 ± 1.2% | | 1.00 | 1.08 | 2.05 |
| opt/onepass/first-three-words-english | 35128 | 171.57 ± 9.3% | not timed | not timed | 223.96 ± 7.0% | 85.85 ± 12.3% | not timed | not timed | 173.14 ± 2.8% | | 0.99 | 0.77 | 2.00 |
| opt/prefilter/literal-english | 1 | 68443.79 ± 19.1% | not timed | not timed | 46320.04 ± 0.7% | 26865.49 ± 2.3% | not timed | not timed | 68249.74 ± 3.3% | | 1.00 | 1.48 | 2.55 |
| opt/prefilter/literal-casei-english | 1 | 49113.42 ± 1.1% | not timed | not timed | 14223.07 ± 14.7% | 32.76 ± 18.8% | not timed | not timed | 48893.56 ± 1.4% | | 1.00 | 3.45 | 1499.09 |
| opt/prefilter/literal-russian | 1 | 64966.14 ± 17.8% | not timed | not timed | 45645.40 ± 0.8% | 1803.97 ± 1.3% | not timed | not timed | 65984.10 ± 2.2% | | 0.98 | 1.42 | 36.01 |
| opt/prefilter/literal-casei-russian | 1 | 26059.07 ± 1.0% | not timed | not timed | 10985.27 ± 0.8% | 37.28 ± 9.5% | not timed | not timed | 26085.47 ± 39.5% | | 1.00 | 2.37 | 698.94 |
| opt/prefilter/rust-functions | 948 | 14413.72 ± 26.5% | not timed | not timed | 12897.46 ± 0.9% | 1936.48 ± 31.1% | not timed | not timed | 14504.09 ± 1.9% | | 0.99 | 1.12 | 7.44 |
| opt/reverse-anchored/word-end | 1 | 34826411.52 ± 1.1% | not timed | not timed | 27080837.35 ± 32.5% | 56.36 ± 4.1% | not timed | not timed | 34875378.22 ± 0.3% | | 1.00 | 1.29 | 617978.35 |
| opt/reverse-inner/holmes | 2593 | 13115.51 ± 2.2% | not timed | not timed | 14936.41 ± 1.1% | 25.48 ± 2.2% | not timed | not timed | 13185.09 ± 0.3% | | 0.99 | 0.88 | 514.69 |
| opt/reverse-inner/email | 47 | 82311.40 ± 1.4% | not timed | not timed | 91939.51 ± 0.6% | 34.77 ± 0.5% | not timed | not timed | 81594.30 ± 2.4% | | 1.01 | 0.90 | 2367.32 |
| opt/reverse-inner/factored-prefix | 3542 | 598.33 ± 0.5% | not timed | not timed | 585.83 ± 0.5% | 13.96 ± 0.6% | not timed | not timed | 596.85 ± 1.2% | | 1.00 | 1.02 | 42.85 |
| opt/reverse-inner/no-quadratic-backward | 0 | 22921.64 ± 23.9% | not timed | not timed | 601.92 ± 0.4% | 85.86 ± 1.2% | not timed | not timed | 23215.08 ± 3.3% | | 0.99 | 38.08 | 266.96 |
| opt/reverse-inner/no-quadratic-forward | 0 | 706.10 ± 2.4% | not timed | not timed | 278.56 ± 0.7% | 27.01 ± 25.8% | not timed | not timed | 707.66 ± 2.9% | | 1.00 | 2.53 | 26.15 |
| opt/reverse-suffix/holmes | 4073 | 13588.35 ± 1.0% | not timed | not timed | 13286.11 ± 1.0% | 24.27 ± 0.3% | not timed | not timed | 13637.44 ± 0.7% | | 1.00 | 1.02 | 559.87 |
| opt/reverse-suffix/no-quadratic | 0 | 23240.71 ± 1.8% | not timed | not timed | 603.36 ± 0.6% | 85.25 ± 25.0% | not timed | not timed | 23048.52 ± 1.1% | | 1.01 | 38.52 | 272.61 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 181.37 ± 1.9% | not timed | not timed | 182.52 ± 0.3% | 17.78 ± 22.0% | not timed | not timed | 179.30 ± 10.7% | | 1.01 | 0.99 | 10.20 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 180.64 ± 3.2% | not timed | not timed | 180.08 ± 0.5% | 16.81 ± 17.1% | not timed | not timed | 180.73 ± 1.6% | | 1.00 | 1.00 | 10.75 |
| reported/i1095-word-repetition/unicode-search | 512 | 148.39 ± 30.9% | not timed | not timed | 0.50 ± 1.0% | 119.89 ± 47.0% | not timed | not timed | 148.91 ± 31.7% | | 1.00 | 297.81 | 1.24 |
| reported/i1095-word-repetition/ascii-search | 256 | 290.08 ± 0.2% | not timed | not timed | 285.93 ± 0.5% | 109.74 ± 0.8% | not timed | not timed | 303.45 ± 4.5% | | 0.96 | 1.01 | 2.64 |
| reported/i13-subset-regex/original-ascii | 4094 | 11301.27 ± 0.8% | not timed | not timed | 3893.62 ± 0.6% | 12.05 ± 0.5% | not timed | not timed | 11310.56 ± 0.6% | | 1.00 | 2.90 | 937.78 |
| reported/i13-subset-regex/original-unicode | 4094 | 11214.56 ± 2.0% | not timed | not timed | 201.12 ± 4.4% | 11.95 ± 1.0% | not timed | not timed | 11251.42 ± 4.4% | | 1.00 | 55.76 | 938.35 |
| reported/i13-subset-regex/big-ascii | 1955 | 10448.19 ± 3.6% | not timed | not timed | 53.69 ± 3.1% | 10.48 ± 1.9% | not timed | not timed | 10601.05 ± 1.0% | | 0.99 | 194.58 | 996.87 |
| reported/i13-subset-regex/big-unicode | 1955 | 10561.97 ± 1.6% | not timed | not timed | 9.66 ± 56.1% | 10.43 ± 2.7% | not timed | not timed | 10620.29 ± 1.1% | | 0.99 | 1093.90 | 1012.59 |
| reported/i13-subset-regex/huge-ascii | 55 | 9651.27 ± 6.5% | not timed | not timed | 8.73 ± 0.7% | 9.46 ± 2.3% | not timed | not timed | 9583.24 ± 2.5% | | 1.01 | 1106.10 | 1020.05 |
| reported/i13-subset-regex/huge-unicode | 55 | 9612.25 ± 1.7% | not timed | not timed | 8.79 ± 1.4% | 9.42 ± 1.6% | not timed | not timed | 9670.94 ± 1.8% | | 0.99 | 1093.66 | 1020.55 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.30 ± 1.3% | not timed | not timed | 8.97 ± 0.6% | 9.41 ± 1.5% | not timed | not timed | 7.27 ± 0.6% | | 1.00 | 0.81 | 0.78 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.23 ± 0.5% | not timed | not timed | 9.03 ± 0.4% | 9.41 ± 2.9% | not timed | not timed | 6.74 ± 0.5% | | 1.07 | 0.80 | 0.77 |
| reported/i787-keywords/ascii | 5674 | 554.52 ± 0.8% | not timed | not timed | 171.11 ± 0.3% | 7.30 ± 0.7% | not timed | not timed | 556.00 ± 0.8% | | 1.00 | 3.24 | 75.92 |
| reported/i787-keywords/opt-ascii | 5674 | 555.35 ± 1.3% | not timed | not timed | 271.13 ± 0.8% | 12.15 ± 2.6% | not timed | not timed | 556.84 ± 1.9% | | 1.00 | 2.05 | 45.70 |
| slow/quadratic-regex-1x | 100 | 7.92 ± 1.6% | not timed | not timed | 5.97 ± 0.9% | 0.05 ± 1.1% | not timed | not timed | 7.92 ± 0.1% | | 1.00 | 1.33 | 152.87 |
| slow/quadratic-regex-2x | 199 | 3.64 ± 0.7% | not timed | not timed | 3.05 ± 0.2% | 0.01 ± 0.2% | not timed | not timed | 3.64 ± 0.3% | | 1.00 | 1.19 | 270.43 |
| slow/quadratic-haystack-1x | 100 | 28.18 ± 2.8% | not timed | not timed | 12.17 ± 0.3% | 1.02 ± 12.3% | not timed | not timed | 28.14 ± 0.8% | | 1.00 | 2.31 | 27.66 |
| slow/quadratic-haystack-2x | 200 | 25.28 ± 2.7% | not timed | not timed | 6.12 ± 0.3% | 0.57 ± 20.9% | not timed | not timed | 25.30 ± 1.6% | | 1.00 | 4.13 | 44.33 |
| unicode/codepoints/any-one | 1112064 | 321.88 ± 0.3% | not timed | not timed | 231.05 ± 0.4% | 21.53 ± 5.5% | not timed | not timed | 323.09 ± 0.8% | | 1.00 | 1.39 | 14.95 |
| unicode/codepoints/any-all | 4382592 | 285.77 ± 3.9% | not timed | not timed | 263.26 ± 0.8% | 125.65 ± 1.8% | not timed | not timed | 286.05 ± 0.2% | | 1.00 | 1.09 | 2.27 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.94 ± 0.5% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 608.47 ± 0.8% | not timed | not timed | 603.78 ± 0.9% | 153.12 ± 1.0% | not timed | not timed | 609.39 ± 2.0% | | 1.00 | 1.01 | 3.97 |
| unicode/overlapping-words/ascii | 6156 | 40.64 ± 8.6% | not timed | not timed | 42.92 ± 1.0% | 4.41 ± 4.2% | not timed | not timed | 39.20 ± 2.6% | | 1.04 | 0.95 | 9.22 |
| unicode/overlapping-words/english | 6156 | 17.62 ± 27.7% | not timed | not timed | 2.98 ± 1.9% | 2.90 ± 2.8% | not timed | not timed | 14.89 ± 0.4% | | 1.18 | 5.92 | 6.08 |
| unicode/overlapping-words/russian | 5710 | 8.29 ± 17.9% | not timed | not timed | 2.95 ± 14.9% | 7.18 ± 10.5% | not timed | not timed | 7.14 ± 2.8% | | 1.16 | 2.81 | 1.16 |
| unicode/word/boundary-any-english | 450561 | 132.50 ± 22.4% | not timed | not timed | 82.23 ± 0.4% | 12.23 ± 20.2% | not timed | not timed | 134.52 ± 3.7% | | 0.98 | 1.61 | 10.83 |
| unicode/word/boundary-long-english | 3466 | 612.16 ± 0.4% | not timed | not timed | 592.33 ± 0.2% | 35.23 ± 1.2% | not timed | not timed | 612.21 ± 1.3% | | 1.00 | 1.03 | 17.37 |
| unicode/word/around-holmes-english | 27 | 62827.80 ± 0.3% | not timed | not timed | 45018.87 ± 1.0% | 23.67 ± 11.1% | not timed | not timed | 62722.79 ± 7.2% | | 1.00 | 1.40 | 2654.29 |
| wild/bibleref/long | 874 | 570.52 ± 1.1% | not timed | not timed | 572.62 ± 0.4% | 7.96 ± 1.1% | not timed | not timed | 571.03 ± 0.6% | | 1.00 | 1.00 | 71.64 |
| wild/bibleref/short | 30 | 24.01 ± 8.3% | not timed | not timed | 32.46 ± 0.3% | 16.89 ± 6.8% | not timed | not timed | 23.90 ± 21.5% | | 1.00 | 0.74 | 1.42 |
| wild/bibleref/line | 874 | 498.59 ± 1.2% | not timed | not timed | 266.21 ± 0.7% | 10.00 ± 0.6% | not timed | not timed | 498.43 ± 0.5% | | 1.00 | 1.87 | 49.86 |
| wild/caddy/caddy | 6 | 448.77 ± 6.0% | not timed | not timed | 292.67 ± 1.0% | 75.54 ± 32.5% | not timed | not timed | 446.68 ± 7.7% | | 1.00 | 1.53 | 5.94 |
| wild/dot-star-capture/rust-src-tools | 6 | 1451.11 ± 1.2% | not timed | not timed | 404.31 ± 10.2% | 15.63 ± 1.9% | not timed | not timed | 1453.93 ± 0.9% | | 1.00 | 3.59 | 92.83 |
| wild/ruff/noqa | 84 | 502.00 ± 0.3% | not timed | not timed | 504.17 ± 0.4% | 21.46 ± 3.2% | not timed | not timed | 502.95 ± 0.2% | | 1.00 | 1.00 | 23.40 |
| wild/ruff/unnecessary-coding-comment | 16 | 1081.60 ± 0.5% | not timed | not timed | 723.22 ± 0.5% | 142.72 ± 13.7% | not timed | not timed | 1078.41 ± 1.2% | | 1.00 | 1.50 | 7.58 |
| wild/ruff/string-quote-prefix | 2972 | 1558.00 ± 2.0% | not timed | not timed | 462.44 ± 0.3% | 316.51 ± 33.6% | not timed | not timed | 1566.73 ± 5.3% | | 0.99 | 3.37 | 4.92 |
| wild/ruff/space-around-operator | 1224378 | 231.11 ± 1.9% | not timed | not timed | 223.76 ± 0.4% | 19.59 ± 3.0% | not timed | not timed | 229.14 ± 9.8% | | 1.01 | 1.03 | 11.80 |
| wild/ruff/shebang | 282 | 1105.45 ± 1.1% | not timed | not timed | 387.75 ± 10.0% | 124.18 ± 14.0% | not timed | not timed | 1106.43 ± 5.7% | | 1.00 | 2.85 | 8.90 |
| wild/rustsec-cargo-audit/original-unix | 471 | 23349.11 ± 1.8% | not timed | not timed | 23746.22 ± 0.4% | 8789.23 ± 2.0% | not timed | not timed | 22308.69 ± 2.3% | | 1.05 | 0.98 | 2.66 |
| wild/rustsec-cargo-audit/original-windows | 462 | 21533.50 ± 1.9% | not timed | not timed | 22178.57 ± 2.1% | 8265.84 ± 1.6% | not timed | not timed | 21494.34 ± 2.8% | | 1.00 | 0.97 | 2.61 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 21922.69 ± 4.5% | not timed | not timed | 23391.32 ± 1.3% | 8531.77 ± 2.7% | not timed | not timed | 22026.05 ± 3.6% | | 1.00 | 0.94 | 2.57 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 18641.48 ± 5.2% | not timed | not timed | 23416.83 ± 0.6% | 8447.34 ± 22.6% | not timed | not timed | 18482.72 ± 2.3% | | 1.01 | 0.80 | 2.21 |
| wild/url/search | 234965 | 440.69 ± 1.3% | not timed | not timed | 60.58 ± 1.1% | 2.43 ± 1.8% | not timed | not timed | 442.44 ± 2.6% | | 1.00 | 7.28 | 181.23 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 1.9% | not timed | not timed | 0.01 ± 1.9% | 0.01 ± 18.7% | not timed | not timed | 0.03 ± 44.2% | | 0.99 | 2.61 | 5.14 |
| dictionary/compile/english-15 | 1 | 0.34 ± 21.2% | not timed | not timed | 0.09 ± 1.6% | 0.11 ± 14.1% | not timed | not timed | 0.34 ± 1.6% | | 1.00 | 3.90 | 2.98 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.25 ± 2.8% | not timed | not timed | 0.02 ± 1.1% | 34.73 ± 5.2% | not timed | not timed | 0.25 ± 1.9% | | 1.00 | 10.69 | 0.0072 |
| reported/i1095-word-repetition/ascii-compile | 1 | 43.27 ± 3.1% | not timed | not timed | 16.58 ± 0.3% | 52.77 ± 21.3% | not timed | not timed | 43.66 ± 27.5% | | 0.99 | 2.61 | 0.82 |
| reported/i787-keywords/compile | 1 | 38.95 ± 19.6% | not timed | not timed | 2.35 ± 28.6% | 19.80 ± 12.9% | not timed | not timed | 38.95 ± 2.6% | | 1.00 | 16.58 | 1.97 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 356.67 ± 12.0% | not timed | not timed | 156.09 ± 0.5% | 618.49 ± 29.2% | not timed | not timed | 355.78 ± 3.6% | | 1.00 | 2.29 | 0.58 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 50.72 ± 2.5% | not timed | not timed | 5.47 ± 0.3% | 47.53 ± 13.5% | not timed | not timed | 51.88 ± 8.4% | | 0.98 | 9.27 | 1.07 |
| unicode/compile/one-letter | 53 | 6.41 ± 11.9% | not timed | not timed | 5.69 ± 1.4% | 60.51 ± 7.4% | not timed | not timed | 6.85 ± 13.5% | | 0.94 | 1.13 | 0.11 |
| unicode/compile/fifty-letters | 1 | 1.14 ± 18.8% | not timed | not timed | 0.13 ± 1.0% | 63.48 ± 25.7% | not timed | not timed | 1.17 ± 19.9% | | 0.97 | 9.07 | 0.0179 |
| unicode/compile/fifty-letters-ascii | 1 | 182.74 ± 21.9% | not timed | not timed | 68.91 ± 7.6% | 203.18 ± 7.6% | not timed | not timed | 199.10 ± 3.1% | | 0.92 | 2.65 | 0.90 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 413.02 ± 5.3% | not timed | not timed | 50.98 ± 0.5% | 699.60 ± 13.7% | not timed | not timed | 426.99 ± 23.8% | | 0.97 | 8.10 | 0.59 |
| unicode/compile/match-every-line-ascii | 4 | 608.02 ± 11.0% | not timed | not timed | 167.07 ± 1.1% | 658.74 ± 26.6% | not timed | not timed | 662.26 ± 9.0% | | 0.92 | 3.64 | 0.92 |
| unicode/compile/negated-class-matches-codepoint | 1 | 335.58 ± 9.2% | not timed | not timed | 55.34 ± 0.3% | 1339.50 ± 19.0% | not timed | not timed | 348.08 ± 11.1% | | 0.96 | 6.06 | 0.25 |
| wild/bibleref/compile | 3 | 6.08 ± 4.6% | not timed | not timed | 2.42 ± 1.5% | 32.68 ± 35.3% | not timed | not timed | 6.18 ± 4.3% | | 0.98 | 2.51 | 0.19 |
| wild/url/compile | 1 | 0.64 ± 1.9% | not timed | not timed | 0.20 ± 3.6% | 0.47 ± 36.0% | not timed | not timed | 0.64 ± 37.4% | | 1.00 | 3.23 | 1.37 |

