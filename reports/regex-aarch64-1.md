# bench-regex

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51794278127 |
| Date | 2026-12-25 |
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
| literal: a word | 217 | 19461.26 ± 3.5% | 10673.06 ± 1.2% | 33.91 ± 0.5% | 18003.37 ± 3.4% | 9130.38 ± 10.4% | 17.72 ± 0.2% | 85.95 ± 0.2% | 19277.68 ± 3.9% | 1.82 | 1.01 | 1.08 | 2.13 |
| literal: a word that is not there | 0 | 21489.98 ± 1.5% | 9775.43 ± 0.9% | 33.95 ± 0.2% | 19437.62 ± 1.9% | 28546.24 ± 1.5% | 17.57 ± 0.3% | 82.09 ± 0.2% | 21364.38 ± 2.5% | 2.20 | 1.01 | 1.11 | 0.75 |
| literal: one of four words | 661 | 6434.64 ± 0.3% | 1771.82 ± 0.3% | 16.84 ± 0.1% | 3948.57 ± 0.2% | 21.84 ± 0.0% | 5.43 ± 0.1% | 6.76 ± 0.3% | 6439.47 ± 0.2% | 3.63 | 1.00 | 1.63 | 294.62 |
| literal: a word in any case | 217 | 14126.25 ± 1.0% | 1899.28 ± 0.4% | 24.32 ± 0.2% | 3971.89 ± 0.3% | 37.86 ± 1.4% | refused | differs | 14166.25 ± 0.6% | 7.44 | 1.00 | 3.56 | 373.07 |
| literal: an href attribute | 33 | 15514.77 ± 2.9% | 611.41 ± 0.7% | 31.14 ± 0.1% | 16909.89 ± 1.2% | 2252.37 ± 2.9% | 13.51 ± 0.4% | 75.28 ± 0.3% | 15536.56 ± 1.4% | 25.38 | 1.00 | 0.92 | 6.89 |
| literal: a word, second text | 123 | 19278.09 ± 1.4% | 4514.60 ± 0.3% | 33.40 ± 0.3% | 17835.39 ± 3.0% | 7471.24 ± 6.3% | 20.54 ± 0.2% | 69.23 ± 0.6% | 19409.23 ± 1.1% | 4.27 | 0.99 | 1.08 | 2.58 |
| class: two capitalized words | 1331 | 1152.07 ± 0.3% | 602.98 ± 0.7% | 31.27 ± 0.2% | 585.80 ± 0.1% | 40.03 ± 0.1% | 15.04 ± 0.1% | 68.58 ± 0.4% | 1151.74 ± 0.2% | 1.91 | 1.00 | 1.97 | 28.78 |
| class: a word that ends in ing | 3399 | 575.64 ± 0.2% | 575.03 ± 0.7% | 20.86 ± 0.1% | 548.31 ± 0.1% | 29.61 ± 6.9% | 8.33 ± 0.1% | 18.17 ± 0.8% | 576.65 ± 0.5% | 1.00 | 1.00 | 1.05 | 19.44 |
| class: a word in capitals | 2332 | 1533.62 ± 0.3% | 606.30 ± 0.3% | 33.31 ± 0.4% | 572.67 ± 0.1% | 43.44 ± 13.3% | 17.41 ± 0.4% | 82.97 ± 0.1% | 1533.29 ± 0.3% | 2.53 | 1.00 | 2.68 | 35.31 |
| class: a number | 8288 | 2564.18 ± 0.8% | 847.97 ± 0.1% | 32.85 ± 0.2% | 1729.21 ± 1.2% | 42.85 ± 7.4% | 0.57 ± 0.2% | 56.69 ± 0.1% | 2594.01 ± 0.6% | 3.02 | 0.99 | 1.48 | 59.84 |
| class: two capitalized words, second text | 5359 | 523.06 ± 0.5% | 527.51 ± 0.3% | 27.88 ± 0.1% | 485.29 ± 0.1% | 35.38 ± 15.2% | 17.49 ± 0.2% | 63.71 ± 0.2% | 521.43 ± 0.4% | 0.99 | 1.00 | 1.08 | 14.78 |
| other: a word between two words | 6104 | 788.43 ± 0.1% | 603.03 ± 0.6% | 28.04 ± 0.2% | 738.32 ± 0.3% | 109.64 ± 13.8% | 11.48 ± 0.2% | 69.49 ± 0.3% | 787.32 ± 0.2% | 1.31 | 1.00 | 1.07 | 7.19 |
| other: a number before a unit, second text | 1481 | 6139.32 ± 2.2% | 1132.12 ± 0.1% | 31.60 ± 0.3% | 5633.19 ± 1.0% | 40.75 ± 0.1% | 18.57 ± 0.2% | 66.98 ± 0.1% | 6132.37 ± 0.6% | 5.42 | 1.00 | 1.09 | 150.64 |
| other: a heading's start tag | 110 | 14061.47 ± 1.8% | 743.74 ± 0.2% | 32.76 ± 0.0% | 1709.34 ± 0.1% | 1583.52 ± 2.1% | 16.52 ± 0.2% | 88.39 ± 0.4% | 14066.91 ± 1.1% | 18.91 | 1.00 | 8.23 | 8.88 |
| other: a whole word | 217 | 16273.84 ± 2.2% | 602.91 ± 0.3% | 34.52 ± 0.5% | 14536.66 ± 1.3% | 49.46 ± 0.4% | 13.58 ± 0.2% | 55.88 ± 0.2% | 16058.57 ± 2.8% | 26.99 | 1.01 | 1.12 | 329.02 |
| other: a line's first word, second text | 3716 | 2598.14 ± 0.4% | 592.20 ± 0.2% | 36.43 ± 0.6% | 1705.46 ± 0.7% | 62.36 ± 6.5% | refused | refused | 2599.72 ± 1.1% | 4.39 | 1.00 | 1.52 | 41.66 |
| other: fourteen octets before an x | 87 | 21849.19 ± 4.4% | 237.14 ± 0.4% | 7.86 ± 0.2% | 3877.83 ± 1.6% | 10.67 ± 0.0% | differs | 17.65 ± 0.4% | 21363.89 ± 8.3% | 92.14 | 1.02 | 5.63 | 2048.39 |
| other: a Greek word | 21815 | 529.92 ± 0.2% | 425.49 ± 0.1% | 41.96 ± 0.1% | 289.85 ± 0.4% | 49.10 ± 10.9% | differs | refused | 531.00 ± 0.5% | 1.25 | 1.00 | 1.83 | 10.79 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.65 ± 0.2% | 29.67 ± 0.1% | 1.03 ± 0.1% | 19.80 ± 0.3% | 2.78 ± 0.3% | differs | 3.99 ± 0.2% | 29.64 ± 0.1% | 1.00 | 1.00 | 1.50 | 10.65 |
| a UUID | 32895 | 24.86 ± 0.1% | 24.67 ± 0.1% | 0.86 ± 0.2% | 15.22 ± 0.3% | 3.11 ± 0.2% | 0.75 ± 0.2% | 3.59 ± 0.4% | 24.40 ± 0.0% | 1.01 | 1.02 | 1.63 | 8.00 |
| an IPv4 address | 33176 | 39.18 ± 0.4% | 39.20 ± 0.3% | 2.36 ± 0.2% | 28.98 ± 0.6% | 6.65 ± 0.2% | differs | 4.15 ± 0.1% | 39.16 ± 0.4% | 1.00 | 1.00 | 1.35 | 5.89 |
| a date and time | 32954 | 34.15 ± 0.3% | 34.32 ± 0.3% | 1.66 ± 0.1% | 21.21 ± 0.5% | 7.04 ± 0.2% | 1.33 ± 0.2% | 7.07 ± 0.3% | 34.18 ± 0.3% | 1.00 | 1.00 | 1.61 | 4.85 |
| a field path | 32606 | 33.06 ± 0.3% | 33.02 ± 0.5% | 1.16 ± 0.2% | 23.02 ± 0.2% | 3.51 ± 1.0% | differs | 2.89 ± 0.4% | 33.01 ± 0.2% | 1.00 | 1.00 | 1.44 | 9.42 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.28 ± 0.3% | 11.40 ± 0.5% | 11.25 ± 0.6% | 12.07 ± 0.2% | 4.99 ± 1.2% | 0.99 ± 0.5% | none | 11.36 ± 0.7% | 0.99 | 0.99 | 0.93 | 2.26 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 271.60 ± 0.3% | 271.57 ± 0.4% | 324.46 ± 0.2% | 86.44 ± 0.2% | 220.56 ± 2.6% | 517.05 ± 0.2% | 3758.34 ± 2.5% | 271.64 ± 0.3% | 1.00 | 1.00 | 3.14 | 1.23 |
| a UUID | 62 | 189.43 ± 0.2% | 189.31 ± 0.2% | 213.97 ± 0.2% | 45.73 ± 0.8% | 98.75 ± 1.6% | 196.64 ± 1.2% | 4480.65 ± 0.8% | 189.22 ± 0.2% | 1.00 | 1.00 | 4.14 | 1.92 |
| an IPv4 address | 29 | 431.17 ± 0.1% | 431.45 ± 0.2% | 579.28 ± 0.5% | 76.25 ± 0.5% | 130.18 ± 0.6% | 312.18 ± 0.5% | 7659.41 ± 0.2% | 431.51 ± 0.3% | 1.00 | 1.00 | 5.65 | 3.31 |
| a date and time | 56 | 289.28 ± 0.1% | 289.41 ± 0.4% | 349.12 ± 0.3% | 72.17 ± 1.0% | 136.16 ± 1.7% | 340.71 ± 1.6% | 4954.21 ± 0.4% | 289.50 ± 0.1% | 1.00 | 1.00 | 4.01 | 2.12 |
| a field path | 39 | 293.09 ± 0.3% | 293.16 ± 0.4% | 355.49 ± 0.2% | 78.73 ± 1.2% | 204.56 ± 2.0% | 511.52 ± 1.1% | 4848.19 ± 0.5% | 293.21 ± 0.3% | 1.00 | 1.00 | 3.72 | 1.43 |
| literal: a word | 7 | 599.23 ± 0.2% | 642.48 ± 0.3% | 1044.34 ± 0.1% | 481.70 ± 0.2% | 625.14 ± 2.1% | 981.92 ± 0.5% | 30367.32 ± 0.1% | 598.60 ± 0.4% | 0.93 | 1.00 | 1.24 | 0.96 |
| literal: a word that is not there | 8 | 568.42 ± 0.3% | 612.06 ± 0.2% | 971.08 ± 0.2% | 437.36 ± 0.2% | 598.63 ± 7.5% | 928.02 ± 1.0% | 29083.33 ± 0.1% | 568.19 ± 0.4% | 0.93 | 1.00 | 1.30 | 0.95 |
| literal: one of four words | 26 | 241.52 ± 0.2% | 362.66 ± 0.0% | 465.53 ± 0.1% | 50.02 ± 1.1% | 240.16 ± 1.6% | 371.50 ± 0.3% | 15562.07 ± 0.2% | 241.73 ± 0.3% | 0.67 | 1.00 | 4.83 | 1.01 |
| literal: a word in any case | 11 | 453.55 ± 0.2% | 485.39 ± 0.5% | 681.42 ± 0.1% | 15.79 ± 0.1% | 647.96 ± 1.7% | refused | 23615.60 ± 0.3% | 454.05 ± 0.2% | 0.93 | 1.00 | 28.72 | 0.70 |
| literal: an href attribute | 12 | 312.98 ± 0.3% | 323.04 ± 0.5% | 400.89 ± 0.5% | 44.70 ± 0.7% | 496.87 ± 2.0% | 797.46 ± 2.3% | 21625.21 ± 0.2% | 313.65 ± 0.3% | 0.97 | 1.00 | 7.00 | 0.63 |
| literal: a word, second text | 10 | 516.34 ± 0.4% | 562.27 ± 0.2% | 856.19 ± 0.1% | 397.64 ± 1.4% | 536.01 ± 1.4% | 840.56 ± 1.5% | 27008.24 ± 0.2% | 516.24 ± 0.2% | 0.92 | 1.00 | 1.30 | 0.96 |
| class: two capitalized words | 23 | 454.49 ± 0.5% | 477.57 ± 0.5% | 664.89 ± 0.8% | 99.17 ± 2.1% | 501.50 ± 0.8% | 783.87 ± 2.3% | 6352.91 ± 0.1% | 454.88 ± 0.6% | 0.95 | 1.00 | 4.58 | 0.91 |
| class: a word that ends in ing | 9 | 571.50 ± 0.2% | 629.51 ± 0.2% | 1003.46 ± 0.3% | 132.99 ± 1.3% | 756.57 ± 2.2% | 1139.14 ± 1.0% | 15783.72 ± 0.0% | 572.20 ± 0.3% | 0.91 | 1.00 | 4.30 | 0.76 |
| class: a word in capitals | 16 | 546.29 ± 0.3% | 579.01 ± 0.3% | 876.57 ± 0.2% | 134.96 ± 0.8% | 746.97 ± 1.2% | 1043.39 ± 1.2% | 8339.16 ± 0.0% | 546.28 ± 0.2% | 0.94 | 1.00 | 4.05 | 0.73 |
| class: a number | 6 | 700.14 ± 0.2% | 753.13 ± 0.4% | 1331.41 ± 0.2% | 42.02 ± 0.6% | 1402.14 ± 0.7% | 1974.82 ± 1.9% | 22719.14 ± 0.1% | 700.53 ± 0.3% | 0.93 | 1.00 | 16.66 | 0.50 |
| class: two capitalized words, second text | 23 | 454.83 ± 0.3% | 476.99 ± 0.2% | 665.06 ± 0.5% | 98.38 ± 0.3% | 504.40 ± 0.6% | 799.47 ± 2.9% | 6353.18 ± 0.1% | 454.76 ± 0.5% | 0.95 | 1.00 | 4.62 | 0.90 |
| other: a word between two words | 13 | 510.70 ± 0.3% | 529.32 ± 0.3% | 772.27 ± 0.2% | 132.60 ± 0.4% | 500.41 ± 3.7% | 852.31 ± 0.5% | 14664.78 ± 0.1% | 510.47 ± 0.3% | 0.96 | 1.00 | 3.85 | 1.02 |
| other: a number before a unit, second text | 15 | 461.03 ± 0.3% | 504.34 ± 0.3% | 720.09 ± 0.3% | 39.58 ± 0.6% | 633.91 ± 1.2% | 945.35 ± 0.8% | 15229.90 ± 0.1% | 460.63 ± 0.4% | 0.91 | 1.00 | 11.65 | 0.73 |
| other: a heading's start tag | 13 | 332.42 ± 0.5% | 337.60 ± 0.4% | 422.90 ± 0.5% | 43.12 ± 0.5% | 628.60 ± 1.2% | 927.31 ± 1.4% | 18084.26 ± 0.1% | 332.52 ± 0.4% | 0.98 | 1.00 | 7.71 | 0.53 |
| other: a whole word | 11 | 533.13 ± 0.3% | 568.31 ± 0.4% | 858.49 ± 0.1% | 119.73 ± 0.6% | 562.84 ± 2.3% | 877.08 ± 1.0% | 26679.41 ± 0.8% | 533.75 ± 0.2% | 0.94 | 1.00 | 4.45 | 0.95 |
| other: a line's first word, second text | 17 | 532.26 ± 0.8% | 567.97 ± 0.6% | 859.37 ± 0.9% | 128.33 ± 0.3% | 707.19 ± 1.7% | refused | refused | 534.52 ± 0.8% | 0.94 | 1.00 | 4.15 | 0.75 |
| other: fourteen octets before an x | 16 | 105.56 ± 0.3% | 150.98 ± 1.1% | 166.96 ± 0.7% | 15.00 ± 0.3% | 449.84 ± 2.2% | 446.60 ± 0.6% | 12744.04 ± 0.2% | 105.40 ± 0.4% | 0.70 | 1.00 | 7.04 | 0.23 |
| other: a Greek word | 8 | 522.00 ± 0.5% | 660.75 ± 0.3% | 1086.75 ± 0.2% | 58.01 ± 0.8% | 1382.55 ± 1.7% | 1954.15 ± 0.6% | refused | 522.40 ± 0.1% | 0.79 | 1.00 | 9.00 | 0.38 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17015.65 ± 1.0% | not timed | not timed | 15932.26 ± 2.9% | 2082.20 ± 16.1% | not timed | not timed | 17077.17 ± 1.4% | | 1.00 | 1.07 | 8.17 |
| 01-literal/sherlock-casei-en | 522 | 11823.40 ± 3.2% | not timed | not timed | 3595.73 ± 0.2% | 32.53 ± 0.1% | not timed | not timed | 11794.07 ± 1.3% | | 1.00 | 3.29 | 363.45 |
| 01-literal/sherlock-ru | 724 | 17998.72 ± 0.2% | not timed | not timed | 17325.75 ± 0.2% | 1372.47 ± 13.0% | not timed | not timed | 18011.19 ± 0.8% | | 1.00 | 1.04 | 13.11 |
| 01-literal/sherlock-casei-ru | 746 | 6168.05 ± 0.2% | not timed | not timed | 3331.25 ± 0.1% | 31.69 ± 1.0% | not timed | not timed | 6168.78 ± 0.5% | | 1.00 | 1.85 | 194.65 |
| 01-literal/sherlock-zh | 30 | 18140.88 ± 0.5% | not timed | not timed | 18343.72 ± 2.0% | 2543.50 ± 16.5% | not timed | not timed | 18074.91 ± 1.0% | | 1.00 | 0.99 | 7.13 |
| 02-literal-alternate/sherlock-en | 714 | 6130.24 ± 0.5% | not timed | not timed | 3940.85 ± 0.2% | 16.61 ± 0.2% | not timed | not timed | 6141.72 ± 0.5% | | 1.00 | 1.56 | 369.10 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1974.91 ± 1.4% | not timed | not timed | 696.44 ± 0.1% | 11.06 ± 7.2% | not timed | not timed | 1982.02 ± 1.3% | | 1.00 | 2.84 | 178.64 |
| 02-literal-alternate/sherlock-ru | 899 | 5560.68 ± 0.1% | not timed | not timed | 3255.66 ± 0.1% | 22.67 ± 0.1% | not timed | not timed | 5566.55 ± 0.1% | | 1.00 | 1.71 | 245.25 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2053.00 ± 0.7% | not timed | not timed | 1227.23 ± 0.1% | 9.15 ± 0.1% | not timed | not timed | 2056.32 ± 0.4% | | 1.00 | 1.67 | 224.42 |
| 02-literal-alternate/sherlock-zh | 207 | 7342.65 ± 0.1% | not timed | not timed | 4161.58 ± 0.1% | 31.54 ± 0.1% | not timed | not timed | 7353.36 ± 0.3% | | 1.00 | 1.76 | 232.81 |
| 03-date/ascii | 111817 | 132.19 ± 0.6% | not timed | not timed | 95.79 ± 0.2% | 0.21 ± 4.0% | not timed | not timed | 132.82 ± 0.8% | | 1.00 | 1.38 | 637.10 |
| 04-ruff-noqa/real | 84 | 444.92 ± 0.1% | not timed | not timed | 475.34 ± 0.1% | 19.50 ± 1.2% | not timed | not timed | 445.39 ± 0.1% | | 1.00 | 0.94 | 22.81 |
| 04-ruff-noqa/tweaked | 44 | 842.81 ± 0.1% | not timed | not timed | 469.01 ± 0.1% | 364.68 ± 0.4% | not timed | not timed | 842.63 ± 0.1% | | 1.00 | 1.80 | 2.31 |
| 05-lexer-veryl/single | 124800 | 5.90 ± 0.6% | not timed | not timed | 5.41 ± 0.4% | 0.20 ± 4.1% | not timed | not timed | 5.90 ± 13.6% | | 1.00 | 1.09 | 28.98 |
| 06-cloud-flare-redos/original | 107 | 444.65 ± 0.3% | not timed | not timed | 214.87 ± 0.1% | 24.93 ± 0.3% | not timed | not timed | 444.69 ± 0.1% | | 1.00 | 2.07 | 17.84 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.28 ± 0.1% | not timed | not timed | 229.01 ± 0.1% | 26.75 ± 0.4% | not timed | not timed | 445.06 ± 0.1% | | 1.00 | 1.95 | 16.68 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.87 ± 0.3% | not timed | not timed | 255.10 ± 0.1% | 28.99 ± 0.3% | not timed | not timed | 627.73 ± 0.4% | | 1.00 | 2.46 | 21.66 |
| 07-unicode-character-data/parse-line | 558784 | 235.79 ± 2.2% | not timed | not timed | 184.87 ± 0.1% | 41.85 ± 12.7% | not timed | not timed | 237.64 ± 2.1% | | 0.99 | 1.28 | 5.63 |
| 08-words/all-english | 56691 | 125.35 ± 0.4% | not timed | not timed | 83.16 ± 0.0% | 13.01 ± 10.9% | not timed | not timed | 125.09 ± 0.5% | | 1.00 | 1.51 | 9.63 |
| 08-words/long-english | 839 | 617.78 ± 1.2% | not timed | not timed | 595.97 ± 0.1% | 32.42 ± 0.6% | not timed | not timed | 618.13 ± 1.7% | | 1.00 | 1.04 | 19.06 |
| 09-aws-keys/full | 0 | 999.95 ± 0.2% | not timed | not timed | 498.31 ± 0.1% | 64.61 ± 0.1% | not timed | not timed | 1001.11 ± 0.2% | | 1.00 | 2.01 | 15.48 |
| 09-aws-keys/quick | 0 | 962.93 ± 0.2% | not timed | not timed | 991.40 ± 0.2% | 418.11 ± 0.4% | not timed | not timed | 963.99 ± 0.1% | | 1.00 | 0.97 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 577.54 ± 3.6% | not timed | not timed | 518.45 ± 0.5% | 19.55 ± 0.3% | not timed | not timed | 579.21 ± 1.9% | | 1.00 | 1.11 | 29.54 |
| 10-bounded-repeat/letters-ru | 3475 | 505.46 ± 1.6% | not timed | not timed | 477.94 ± 0.1% | 22.07 ± 9.5% | not timed | not timed | 507.98 ± 1.2% | | 1.00 | 1.06 | 22.90 |
| 10-bounded-repeat/context | 53 | 106.95 ± 1.7% | not timed | not timed | 65.62 ± 0.6% | 19.84 ± 0.2% | not timed | not timed | 106.63 ± 2.2% | | 1.00 | 1.63 | 5.39 |
| 10-bounded-repeat/capitals | 11 | 636.59 ± 8.2% | not timed | not timed | 618.52 ± 0.0% | 36.60 ± 0.1% | not timed | not timed | 636.93 ± 8.3% | | 1.00 | 1.03 | 17.39 |
| 11-unstructured-to-json/extract | 600 | 90.65 ± 0.4% | not timed | not timed | 78.54 ± 0.5% | 48.62 ± 0.4% | not timed | not timed | 90.68 ± 0.3% | | 1.00 | 1.15 | 1.86 |
| 12-dictionary/single | 1 | 559.25 ± 1.5% | not timed | not timed | 553.88 ± 0.3% | 0.40 ± 0.1% | not timed | not timed | 561.62 ± 1.8% | | 1.00 | 1.01 | 1392.36 |
| 14-quadratic/1x | 100 | 22.60 ± 1.4% | not timed | not timed | 10.03 ± 0.4% | 0.96 ± 3.2% | not timed | not timed | 22.51 ± 2.4% | | 1.00 | 2.25 | 23.46 |
| 14-quadratic/2x | 200 | 20.04 ± 1.3% | not timed | not timed | 5.55 ± 0.1% | 0.53 ± 1.4% | not timed | not timed | 20.10 ± 0.4% | | 1.00 | 3.61 | 37.54 |
| 14-quadratic/10x | 1000 | 12.40 ± 0.9% | not timed | not timed | 1.21 ± 0.0% | 0.12 ± 1.7% | not timed | not timed | 12.37 ± 0.8% | | 1.00 | 10.22 | 107.56 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.14 ± 0.3% | not timed | not timed | 0.34 ± 0.6% | 0.54 ± 3.7% | not timed | not timed | 1.14 ± 2.8% | | 1.00 | 3.31 | 2.12 |
| 04-ruff-noqa/compile-real | 1 | 119.30 ± 0.9% | not timed | not timed | 13.92 ± 0.5% | 137.76 ± 1.4% | not timed | not timed | 119.58 ± 1.2% | | 1.00 | 8.57 | 0.87 |
| 05-lexer-veryl/compile-single | 1 | 15.00 ± 1.5% | not timed | not timed | 2.54 ± 1.3% | 6.38 ± 2.1% | not timed | not timed | 14.99 ± 0.3% | | 1.00 | 5.91 | 2.35 |
| 07-unicode-character-data/compile | 1 | 123.82 ± 0.4% | not timed | not timed | 26.19 ± 0.3% | 35.98 ± 3.2% | not timed | not timed | 123.77 ± 1.2% | | 1.00 | 4.73 | 3.44 |
| 09-aws-keys/compile-full | 1 | 56.55 ± 0.8% | not timed | not timed | 8.34 ± 0.4% | 23.15 ± 1.0% | not timed | not timed | 56.54 ± 0.2% | | 1.00 | 6.78 | 2.44 |
| 09-aws-keys/compile-quick | 1 | 200.90 ± 0.7% | not timed | not timed | 48.26 ± 0.2% | 131.87 ± 4.4% | not timed | not timed | 200.85 ± 1.3% | | 1.00 | 4.16 | 1.52 |
| 10-bounded-repeat/compile-context | 1 | 69.39 ± 3.1% | not timed | not timed | 11.20 ± 0.2% | 15.79 ± 3.9% | not timed | not timed | 69.09 ± 1.6% | | 1.00 | 6.20 | 4.39 |
| 10-bounded-repeat/compile-capitals | 1 | 82.23 ± 0.8% | not timed | not timed | 8.15 ± 0.2% | 23.38 ± 2.3% | not timed | not timed | 82.09 ± 0.6% | | 1.00 | 10.09 | 3.52 |
| 11-unstructured-to-json/compile | 1 | 193.05 ± 1.8% | not timed | not timed | 41.10 ± 1.4% | 67.00 ± 13.5% | not timed | not timed | 194.06 ± 0.4% | | 0.99 | 4.70 | 2.88 |
| 12-dictionary/compile-single | 1 | 0.35 ± 0.9% | not timed | not timed | 0.07 ± 26.6% | 0.09 ± 15.3% | not timed | not timed | 0.35 ± 1.9% | | 1.00 | 5.10 | 3.74 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.79 ± 2.7% | not timed | not timed | 6.71 ± 0.2% | 0.58 ± 15.4% | not timed | not timed | 7.84 ± 1.6% | | 0.99 | 1.16 | 13.54 |
| dictionary/search/english-10 | 690 | 427.89 ± 6.5% | not timed | not timed | 164.62 ± 0.6% | 0.00 ± 0.3% | not timed | not timed | 426.95 ± 6.5% | | 1.00 | 2.60 | 163244.15 |
| dictionary/search/english-15 | 15 | 558.20 ± 1.6% | not timed | not timed | 559.10 ± 0.1% | 0.37 ± 0.2% | not timed | not timed | 559.84 ± 1.3% | | 1.00 | 1.00 | 1525.84 |
| folly/awyer-inn-busted | 1 | 21107.11 ± 0.0% | not timed | not timed | 143.49 ± 0.0% | 43.82 ± 0.1% | not timed | not timed | 21184.18 ± 0.1% | | 1.00 | 147.10 | 481.73 |
| folly/literal-never-match-rare | 0 | 21113.42 ± 0.2% | not timed | not timed | 19927.10 ± 0.3% | 40916.07 ± 0.6% | not timed | not timed | 21121.69 ± 0.2% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12790.56 ± 1.1% | not timed | not timed | 19840.39 ± 0.4% | 2183.19 ± 1.2% | not timed | not timed | 12793.65 ± 0.6% | | 1.00 | 0.64 | 5.86 |
| folly/literal-never-match-tricksy | 1 | 8973.11 ± 0.2% | not timed | not timed | 4414.96 ± 0.4% | 3056.45 ± 0.1% | not timed | not timed | 8987.77 ± 0.1% | | 1.00 | 2.03 | 2.94 |
| grep/every-line | 239963 | 1307.56 ± 0.6% | not timed | not timed | 956.02 ± 0.2% | 379.44 ± 21.6% | not timed | not timed | 1311.54 ± 0.4% | | 1.00 | 1.37 | 3.45 |
| grep/long-words-ascii | 5073 | 526.75 ± 0.1% | not timed | not timed | 469.63 ± 0.1% | 46.35 ± 6.6% | not timed | not timed | 525.75 ± 0.3% | | 1.00 | 1.12 | 11.37 |
| imported/leipzig/twain | 811 | 18888.44 ± 4.5% | not timed | not timed | 19461.13 ± 1.0% | 11834.76 ± 11.6% | not timed | not timed | 18842.01 ± 0.9% | | 1.00 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9606.21 ± 1.8% | not timed | not timed | 4242.96 ± 0.2% | 37.72 ± 0.1% | not timed | not timed | 9768.55 ± 1.7% | | 0.98 | 2.26 | 254.70 |
| imported/leipzig/shing | 1540 | 14246.47 ± 50.1% | not timed | not timed | 13330.31 ± 34.8% | 34.16 ± 0.1% | not timed | not timed | 14655.26 ± 2.9% | | 0.97 | 1.07 | 417.08 |
| imported/leipzig/huck-saw | 262 | 8244.83 ± 3.0% | not timed | not timed | 5587.05 ± 0.3% | 31.72 ± 0.2% | not timed | not timed | 8361.28 ± 3.6% | | 0.99 | 1.48 | 259.94 |
| imported/leipzig/word-ending-nn | 262 | 603.49 ± 0.3% | not timed | not timed | 615.41 ± 0.2% | 24.77 ± 0.2% | not timed | not timed | 604.29 ± 0.3% | | 1.00 | 0.98 | 24.36 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10109.07 ± 0.4% | not timed | not timed | 4430.25 ± 0.4% | 11.50 ± 0.1% | not timed | not timed | 10140.14 ± 1.0% | | 1.00 | 2.28 | 878.92 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7776.65 ± 1.7% | not timed | not timed | 5478.91 ± 0.2% | 16.93 ± 0.1% | not timed | not timed | 7881.11 ± 1.4% | | 0.99 | 1.42 | 459.32 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4168.21 ± 1.2% | not timed | not timed | 416.21 ± 0.5% | 11.09 ± 0.1% | not timed | not timed | 4165.83 ± 0.8% | | 1.00 | 10.01 | 375.71 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7250.66 ± 2.7% | not timed | not timed | 615.39 ± 0.0% | 11.15 ± 0.0% | not timed | not timed | 7270.32 ± 3.7% | | 1.00 | 11.78 | 650.35 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7106.30 ± 4.8% | not timed | not timed | 615.19 ± 0.2% | 9.74 ± 0.0% | not timed | not timed | 7195.22 ± 31.1% | | 0.99 | 11.55 | 729.71 |
| imported/leipzig/tom-river | 2 | 6476.34 ± 2.8% | not timed | not timed | 5132.03 ± 0.3% | 31.03 ± 0.1% | not timed | not timed | 6560.40 ± 2.0% | | 0.99 | 1.26 | 208.71 |
| imported/leipzig/ing | 78424 | 602.84 ± 0.5% | not timed | not timed | 570.22 ± 0.1% | 28.14 ± 3.2% | not timed | not timed | 602.23 ± 0.6% | | 1.00 | 1.06 | 21.42 |
| imported/leipzig/ing-whitespace | 55248 | 1922.09 ± 1.2% | not timed | not timed | 2071.99 ± 0.4% | 20.53 ± 2.9% | not timed | not timed | 1940.48 ± 0.5% | | 0.99 | 0.93 | 93.61 |
| imported/leipzig/awyer-inn | 209 | 6306.29 ± 0.9% | not timed | not timed | 4273.99 ± 0.3% | 22.69 ± 0.0% | not timed | not timed | 6380.52 ± 1.3% | | 0.99 | 1.48 | 277.87 |
| imported/leipzig/quotes-bounded | 8886 | 2378.13 ± 0.6% | not timed | not timed | 2970.50 ± 1.1% | 38.27 ± 0.1% | not timed | not timed | 2370.32 ± 0.7% | | 1.00 | 0.80 | 62.14 |
| imported/leipzig/non-ascii-alternate | 2 | 12792.23 ± 1.4% | not timed | not timed | 5660.59 ± 0.1% | 50.88 ± 0.1% | not timed | not timed | 12959.32 ± 2.1% | | 0.99 | 2.26 | 251.42 |
| imported/leipzig/math-symbols | 69 | 1986.56 ± 0.8% | not timed | not timed | 613.64 ± 0.0% | 36.59 ± 0.6% | not timed | not timed | 1988.36 ± 0.8% | | 1.00 | 3.24 | 54.30 |
| imported/leipzig/bounded-strings-ending-z | 0 | 571.94 ± 0.2% | not timed | not timed | 617.81 ± 0.3% | 22.49 ± 0.1% | not timed | not timed | 575.41 ± 0.2% | | 0.99 | 0.93 | 25.43 |
| imported/lh3lh3-reb/uri | 17549 | 916.38 ± 0.1% | not timed | not timed | 1061.59 ± 0.2% | 28.03 ± 4.7% | not timed | not timed | 917.01 ± 0.1% | | 1.00 | 0.86 | 32.69 |
| imported/lh3lh3-reb/email | 15057 | 1321.24 ± 0.1% | not timed | not timed | 1164.92 ± 0.1% | 30.79 ± 2.4% | not timed | not timed | 1323.04 ± 0.2% | | 1.00 | 1.13 | 42.91 |
| imported/lh3lh3-reb/date | 668 | 1100.38 ± 0.2% | not timed | not timed | 1038.11 ± 0.3% | 51.20 ± 3.8% | not timed | not timed | 1102.07 ± 0.2% | | 1.00 | 1.06 | 21.49 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 657.51 ± 0.1% | not timed | not timed | 424.28 ± 0.1% | 15.75 ± 1.2% | not timed | not timed | 656.75 ± 0.2% | | 1.00 | 1.55 | 41.75 |
| imported/mariomka/email | 92 | 23484.83 ± 0.7% | not timed | not timed | 29586.37 ± 0.8% | 32.82 ± 0.1% | not timed | not timed | 23637.43 ± 0.7% | | 0.99 | 0.79 | 715.51 |
| imported/mariomka/uri | 5301 | 5563.65 ± 1.0% | not timed | not timed | 6094.01 ± 0.2% | 32.59 ± 0.5% | not timed | not timed | 5590.33 ± 1.6% | | 1.00 | 0.91 | 170.72 |
| imported/mariomka/ip | 5 | 2564.87 ± 2.7% | not timed | not timed | 2962.24 ± 0.4% | 21.02 ± 0.2% | not timed | not timed | 2565.20 ± 3.5% | | 1.00 | 0.87 | 122.00 |
| imported/rsc/no-exponential | 0 | 604.09 ± 0.2% | not timed | not timed | 318.63 ± 0.1% | 23.84 ± 0.2% | not timed | not timed | 608.79 ± 0.1% | | 0.99 | 1.90 | 25.34 |
| imported/rsc/literal | 1 | 2225.07 ± 12.1% | not timed | not timed | 1558.30 ± 0.9% | 212.27 ± 13.1% | not timed | not timed | 2405.63 ± 12.6% | | 0.92 | 1.43 | 10.48 |
| imported/rsc/not-literal | 2 | 875.15 ± 0.2% | not timed | not timed | 728.88 ± 0.5% | 46.38 ± 1.1% | not timed | not timed | 876.26 ± 8.7% | | 1.00 | 1.20 | 18.87 |
| imported/rsc/match-class | 1 | 1718.49 ± 2.8% | not timed | not timed | 1579.43 ± 0.2% | 58.45 ± 12.9% | not timed | not timed | 1718.43 ± 0.3% | | 1.00 | 1.09 | 29.40 |
| imported/rsc/match-class-in-range | 1 | 1726.48 ± 0.3% | not timed | not timed | 2311.34 ± 2.2% | 59.89 ± 0.2% | not timed | not timed | 1726.52 ± 0.3% | | 1.00 | 0.75 | 28.83 |
| imported/rsc/match-class-unicode | 1 | 553.67 ± 0.3% | not timed | not timed | 508.84 ± 0.1% | 72.62 ± 7.9% | not timed | not timed | 552.20 ± 2.2% | | 1.00 | 1.09 | 7.62 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1445.14 ± 0.1% | not timed | not timed | 958.71 ± 0.1% | 228.83 ± 0.7% | not timed | not timed | 1442.85 ± 0.1% | | 1.00 | 1.51 | 6.32 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21636.74 ± 0.1% | not timed | not timed | 14363.45 ± 0.1% | 3442.41 ± 0.7% | not timed | not timed | 21663.55 ± 0.2% | | 1.00 | 1.51 | 6.29 |
| imported/rsc/anchored-literal-short-match | 4 | 717.90 ± 2.3% | not timed | not timed | 486.97 ± 0.3% | 82.72 ± 15.4% | not timed | not timed | 719.03 ± 4.3% | | 1.00 | 1.47 | 8.68 |
| imported/rsc/anchored-literal-long-match | 4 | 10787.66 ± 2.3% | not timed | not timed | 7431.74 ± 0.4% | 1226.95 ± 5.0% | not timed | not timed | 10795.27 ± 2.2% | | 1.00 | 1.45 | 8.79 |
| imported/rsc/one-pass-short | 17 | 426.58 ± 1.6% | not timed | not timed | 215.73 ± 0.1% | 31.01 ± 10.0% | not timed | not timed | 426.03 ± 6.3% | | 1.00 | 1.98 | 13.76 |
| imported/rsc/one-pass-short-not | 17 | 280.35 ± 7.8% | not timed | not timed | 225.48 ± 0.5% | 30.80 ± 9.8% | not timed | not timed | 278.27 ± 2.5% | | 1.01 | 1.24 | 9.10 |
| imported/rsc/one-pass-long-prefix | 26 | 376.48 ± 7.7% | not timed | not timed | 279.79 ± 0.1% | 95.13 ± 14.2% | not timed | not timed | 383.92 ± 1.8% | | 0.98 | 1.35 | 3.96 |
| imported/rsc/one-pass-long-prefix-not | 26 | 382.00 ± 2.5% | not timed | not timed | 286.45 ± 0.1% | 66.18 ± 15.7% | not timed | not timed | 380.93 ± 2.1% | | 1.00 | 1.33 | 5.77 |
| imported/rsc/long-needle1 | 31 | 21928.62 ± 0.1% | not timed | not timed | 20132.05 ± 0.1% | 3.75 ± 0.2% | not timed | not timed | 21940.12 ± 0.1% | | 1.00 | 1.09 | 5840.02 |
| imported/rsc/long-needle2 | 31 | 22073.00 ± 0.1% | not timed | not timed | 216.14 ± 0.4% | 3.77 ± 0.2% | not timed | not timed | 22068.55 ± 0.1% | | 1.00 | 102.12 | 5856.03 |
| imported/rsc/easy0-32 | 26 | 1394.46 ± 1.7% | not timed | not timed | 1652.67 ± 0.9% | 148.19 ± 19.9% | not timed | not timed | 1407.45 ± 0.1% | | 0.99 | 0.84 | 9.41 |
| imported/rsc/easy0-1k | 26 | 12863.04 ± 0.1% | not timed | not timed | 12704.06 ± 0.6% | 2295.60 ± 16.5% | not timed | not timed | 12842.08 ± 1.9% | | 1.00 | 1.01 | 5.60 |
| imported/rsc/easy0-32k | 26 | 22689.78 ± 1.6% | not timed | not timed | 20377.91 ± 0.1% | 18718.57 ± 24.0% | not timed | not timed | 22701.28 ± 0.1% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21366.50 ± 4.8% | not timed | not timed | 19513.00 ± 2.8% | 36356.27 ± 9.8% | not timed | not timed | 21002.40 ± 4.1% | | 1.02 | 1.09 | 0.59 |
| imported/rsc/easy1-32 | 19 | 796.72 ± 2.6% | not timed | not timed | 637.95 ± 0.2% | 128.05 ± 17.6% | not timed | not timed | 796.92 ± 2.4% | | 1.00 | 1.25 | 6.22 |
| imported/rsc/easy1-1k | 19 | 16413.87 ± 2.4% | not timed | not timed | 13233.28 ± 0.1% | 2474.62 ± 17.4% | not timed | not timed | 16351.03 ± 0.1% | | 1.00 | 1.24 | 6.63 |
| imported/rsc/easy1-32k | 19 | 512916.08 ± 0.1% | not timed | not timed | 408466.02 ± 0.1% | 20668.35 ± 0.1% | not timed | not timed | 512265.28 ± 0.1% | | 1.00 | 1.26 | 24.82 |
| imported/rsc/easy1-1mb | 19 | 16491121.25 ± 0.1% | not timed | not timed | 13224032.40 ± 0.1% | 38126.61 ± 4.3% | not timed | not timed | 16448313.36 ± 0.2% | | 1.00 | 1.25 | 432.54 |
| imported/rsc/medium-32 | 27 | 772.57 ± 2.7% | not timed | not timed | 642.36 ± 0.4% | 69.75 ± 11.9% | not timed | not timed | 781.36 ± 0.3% | | 0.99 | 1.20 | 11.08 |
| imported/rsc/medium-1k | 27 | 13753.46 ± 0.2% | not timed | not timed | 11305.63 ± 0.3% | 72.15 ± 0.1% | not timed | not timed | 13918.60 ± 0.3% | | 0.99 | 1.22 | 190.64 |
| imported/rsc/medium-32k | 27 | 429951.24 ± 0.4% | not timed | not timed | 356392.54 ± 0.1% | 48.87 ± 0.1% | not timed | not timed | 434906.63 ± 0.2% | | 0.99 | 1.21 | 8797.70 |
| imported/rsc/medium-1mb | 27 | 13720384.79 ± 0.4% | not timed | not timed | 11441199.24 ± 0.1% | 48.70 ± 0.2% | not timed | not timed | 13906696.25 ± 0.1% | | 0.99 | 1.20 | 281737.87 |
| imported/rsc/hard-32 | 58 | 423.18 ± 2.0% | not timed | not timed | 366.40 ± 0.0% | 43.47 ± 19.2% | not timed | not timed | 419.76 ± 0.1% | | 1.01 | 1.15 | 9.73 |
| imported/rsc/hard-1k | 27 | 13538.35 ± 0.2% | not timed | not timed | 11744.18 ± 0.3% | 36.73 ± 10.1% | not timed | not timed | 13534.19 ± 0.2% | | 1.00 | 1.15 | 368.56 |
| imported/rsc/hard-32k | 27 | 422783.45 ± 0.1% | not timed | not timed | 359912.88 ± 0.3% | 29.40 ± 0.1% | not timed | not timed | 422641.91 ± 0.2% | | 1.00 | 1.17 | 14379.41 |
| imported/rsc/hard-1mb | 51 | 8440511.01 ± 0.0% | not timed | not timed | 7244917.45 ± 0.2% | 29.46 ± 0.1% | not timed | not timed | 8392424.18 ± 0.1% | | 1.01 | 1.17 | 286523.50 |
| imported/rsc/reallyhard0-32 | 58 | 268.39 ± 2.4% | not timed | not timed | 222.65 ± 0.4% | 49.84 ± 7.4% | not timed | not timed | 267.79 ± 0.2% | | 1.00 | 1.21 | 5.39 |
| imported/rsc/reallyhard0-1k | 27 | 585.62 ± 0.3% | not timed | not timed | 583.14 ± 0.4% | 40.73 ± 11.2% | not timed | not timed | 578.43 ± 0.4% | | 1.01 | 1.00 | 14.38 |
| imported/rsc/reallyhard0-32k | 27 | 604.39 ± 0.5% | not timed | not timed | 613.24 ± 0.1% | 29.39 ± 0.1% | not timed | not timed | 600.00 ± 0.3% | | 1.01 | 0.99 | 20.56 |
| imported/rsc/reallyhard0-1mb | 51 | 565.53 ± 0.6% | not timed | not timed | 617.41 ± 0.2% | 29.44 ± 0.1% | not timed | not timed | 571.37 ± 0.1% | | 0.99 | 0.92 | 19.21 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.98 ± 2.0% | not timed | not timed | 197.37 ± 0.3% | 61.19 ± 10.0% | not timed | not timed | 291.96 ± 7.4% | | 1.00 | 1.48 | 4.77 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6915.23 ± 0.1% | not timed | not timed | 5968.26 ± 0.4% | 34.10 ± 1.0% | not timed | not timed | 6935.78 ± 0.0% | | 1.00 | 1.16 | 202.77 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21751.57 ± 0.1% | not timed | not timed | 19261.41 ± 0.0% | 24.70 ± 0.2% | not timed | not timed | 21763.71 ± 0.0% | | 1.00 | 1.13 | 880.48 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21564.53 ± 2.8% | not timed | not timed | 19635.62 ± 1.0% | 24.74 ± 0.2% | not timed | not timed | 21511.93 ± 1.9% | | 1.00 | 1.10 | 871.75 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.74 ± 1.8% | not timed | not timed | 213.45 ± 0.1% | 61.33 ± 12.4% | not timed | not timed | 285.51 ± 1.9% | | 1.00 | 1.33 | 4.64 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5857.22 ± 0.1% | not timed | not timed | 6194.37 ± 0.2% | 34.15 ± 4.5% | not timed | not timed | 5876.16 ± 0.0% | | 1.00 | 0.95 | 171.53 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21200.72 ± 0.1% | not timed | not timed | 19315.56 ± 0.0% | 24.39 ± 1.2% | not timed | not timed | 21157.46 ± 0.0% | | 1.00 | 1.10 | 869.32 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20664.83 ± 1.3% | not timed | not timed | 19115.31 ± 1.2% | 24.33 ± 2.8% | not timed | not timed | 20723.09 ± 2.7% | | 1.00 | 1.08 | 849.23 |
| imported/sherlock/name-sherlock | 776 | 19833.48 ± 3.0% | not timed | not timed | 18694.32 ± 0.6% | 8389.57 ± 24.2% | not timed | not timed | 19868.46 ± 2.6% | | 1.00 | 1.06 | 2.36 |
| imported/sherlock/name-holmes | 2766 | 14543.25 ± 4.6% | not timed | not timed | 15645.77 ± 0.6% | 3223.07 ± 8.8% | not timed | not timed | 14768.81 ± 6.0% | | 0.98 | 0.93 | 4.51 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19797.08 ± 2.1% | not timed | not timed | 18710.42 ± 0.2% | 8080.17 ± 34.2% | not timed | not timed | 19808.85 ± 0.2% | | 1.00 | 1.06 | 2.45 |
| imported/sherlock/name-sherlock-casei | 816 | 15359.11 ± 0.2% | not timed | not timed | 4021.17 ± 0.1% | 32.48 ± 0.2% | not timed | not timed | 15358.16 ± 0.3% | | 1.00 | 3.82 | 472.83 |
| imported/sherlock/name-holmes-casei | 2802 | 9302.38 ± 5.2% | not timed | not timed | 3317.88 ± 0.1% | 37.40 ± 1.0% | not timed | not timed | 9306.50 ± 2.6% | | 1.00 | 2.80 | 248.76 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12218.55 ± 0.5% | not timed | not timed | 3951.03 ± 0.1% | 32.52 ± 0.2% | not timed | not timed | 12221.18 ± 0.2% | | 1.00 | 3.09 | 375.67 |
| imported/sherlock/name-whitespace | 1461 | 15358.25 ± 5.5% | not timed | not timed | 14652.90 ± 0.2% | 7401.87 ± 35.0% | not timed | not timed | 15290.36 ± 0.3% | | 1.00 | 1.05 | 2.07 |
| imported/sherlock/name-alt1 | 1142 | 11610.72 ± 2.5% | not timed | not timed | 16679.96 ± 0.8% | 4149.09 ± 20.0% | not timed | not timed | 11620.34 ± 0.3% | | 1.00 | 0.70 | 2.80 |
| imported/sherlock/name-alt2 | 3542 | 8873.76 ± 0.5% | not timed | not timed | 3808.78 ± 0.1% | 31.38 ± 0.1% | not timed | not timed | 8873.73 ± 0.3% | | 1.00 | 2.33 | 282.75 |
| imported/sherlock/name-alt3 | 4507 | 5548.68 ± 0.6% | not timed | not timed | 3634.89 ± 0.1% | 9.95 ± 0.2% | not timed | not timed | 5566.79 ± 0.3% | | 1.00 | 1.53 | 557.44 |
| imported/sherlock/name-alt3-casei | 4593 | 1524.05 ± 1.8% | not timed | not timed | 285.85 ± 0.4% | 6.44 ± 0.1% | not timed | not timed | 1528.19 ± 0.8% | | 1.00 | 5.33 | 236.57 |
| imported/sherlock/name-alt4 | 3686 | 6402.80 ± 0.1% | not timed | not timed | 3784.20 ± 0.6% | 31.37 ± 0.1% | not timed | not timed | 6407.52 ± 0.2% | | 1.00 | 1.69 | 204.13 |
| imported/sherlock/name-alt4-casei | 4254 | 2798.96 ± 2.9% | not timed | not timed | 2588.49 ± 0.0% | 19.85 ± 0.1% | not timed | not timed | 2797.63 ± 1.7% | | 1.00 | 1.08 | 140.99 |
| imported/sherlock/name-alt5 | 4028 | 6354.15 ± 0.3% | not timed | not timed | 3747.13 ± 0.1% | 21.85 ± 0.1% | not timed | not timed | 6357.02 ± 0.2% | | 1.00 | 1.70 | 290.75 |
| imported/sherlock/name-alt5-casei | 4104 | 3484.11 ± 1.5% | not timed | not timed | 2228.38 ± 0.3% | 14.34 ± 0.1% | not timed | not timed | 3488.66 ± 0.4% | | 1.00 | 1.56 | 243.00 |
| imported/sherlock/no-match-uncommon | 0 | 21872.37 ± 0.4% | not timed | not timed | 19813.55 ± 0.3% | 37640.67 ± 0.3% | not timed | not timed | 21943.95 ± 0.1% | | 1.00 | 1.10 | 0.58 |
| imported/sherlock/no-match-common | 0 | 19425.01 ± 0.5% | not timed | not timed | 19877.80 ± 0.3% | 1287.83 ± 1.4% | not timed | not timed | 19451.24 ± 0.1% | | 1.00 | 0.98 | 15.08 |
| imported/sherlock/no-match-really-common | 0 | 15169.33 ± 0.2% | not timed | not timed | 18892.80 ± 0.7% | 1277.32 ± 1.4% | not timed | not timed | 15209.28 ± 0.2% | | 1.00 | 0.80 | 11.88 |
| imported/sherlock/the-lower | 21654 | 2204.05 ± 1.4% | not timed | not timed | 2315.70 ± 0.3% | 234.90 ± 16.9% | not timed | not timed | 2228.90 ± 1.2% | | 0.99 | 0.95 | 9.38 |
| imported/sherlock/the-upper | 2223 | 11934.69 ± 12.5% | not timed | not timed | 13559.38 ± 1.2% | 2583.08 ± 21.9% | not timed | not timed | 12261.17 ± 2.3% | | 0.97 | 0.88 | 4.62 |
| imported/sherlock/the-casei | 23961 | 1937.84 ± 0.4% | not timed | not timed | 1316.53 ± 0.4% | 35.18 ± 1.3% | not timed | not timed | 1937.96 ± 0.2% | | 1.00 | 1.47 | 55.09 |
| imported/sherlock/everything-greedy | 581881 | 279.59 ± 1.1% | not timed | not timed | 164.48 ± 0.1% | 28.99 ± 33.4% | not timed | not timed | 280.10 ± 1.1% | | 1.00 | 1.70 | 9.64 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.42 ± 0.1% | not timed | not timed | 212.14 ± 0.1% | 32.97 ± 0.0% | not timed | not timed | 491.08 ± 0.1% | | 1.00 | 2.32 | 14.93 |
| imported/sherlock/letters | 447175 | 60.12 ± 0.4% | not timed | not timed | 32.92 ± 0.1% | 6.55 ± 6.2% | not timed | not timed | 60.07 ± 0.3% | | 1.00 | 1.83 | 9.18 |
| imported/sherlock/letters-upper | 14180 | 442.40 ± 1.3% | not timed | not timed | 371.54 ± 0.0% | 29.58 ± 24.2% | not timed | not timed | 443.93 ± 0.1% | | 1.00 | 1.19 | 14.95 |
| imported/sherlock/letters-lower | 432995 | 61.13 ± 1.1% | not timed | not timed | 34.00 ± 0.1% | 5.32 ± 40.2% | not timed | not timed | 61.36 ± 1.1% | | 1.00 | 1.80 | 11.49 |
| imported/sherlock/words | 447639 | 112.46 ± 0.5% | not timed | not timed | 83.09 ± 0.1% | 13.91 ± 4.2% | not timed | not timed | 112.42 ± 1.1% | | 1.00 | 1.35 | 8.08 |
| imported/sherlock/before-holmes | 4073 | 10246.52 ± 0.2% | not timed | not timed | 8513.86 ± 0.7% | 24.11 ± 1.5% | not timed | not timed | 10237.15 ± 0.6% | | 1.00 | 1.20 | 424.95 |
| imported/sherlock/before-after-holmes | 2593 | 9608.96 ± 0.7% | not timed | not timed | 9566.19 ± 0.4% | 23.81 ± 1.3% | not timed | not timed | 9678.94 ± 0.7% | | 0.99 | 1.00 | 403.56 |
| imported/sherlock/holmes-cochar-watson | 150 | 5236.87 ± 0.3% | not timed | not timed | 3416.45 ± 0.2% | 31.01 ± 0.2% | not timed | not timed | 5227.11 ± 0.2% | | 1.00 | 1.53 | 168.86 |
| imported/sherlock/holmes-coword-watson | 14309 | 1269.09 ± 2.7% | not timed | not timed | 1123.61 ± 0.2% | 6.75 ± 0.4% | not timed | not timed | 1272.07 ± 0.4% | | 1.00 | 1.13 | 187.90 |
| imported/sherlock/quotes | 14437 | 1460.94 ± 0.2% | not timed | not timed | 1757.50 ± 0.6% | 35.18 ± 0.3% | not timed | not timed | 1446.70 ± 0.1% | | 1.01 | 0.83 | 41.52 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17224.09 ± 0.5% | not timed | not timed | 16277.16 ± 0.1% | 36.72 ± 0.1% | not timed | not timed | 17350.06 ± 0.5% | | 0.99 | 1.06 | 469.04 |
| imported/sherlock/word-ending-n | 35297 | 472.27 ± 0.1% | not timed | not timed | 409.86 ± 0.1% | 23.46 ± 0.4% | not timed | not timed | 473.76 ± 0.2% | | 1.00 | 1.15 | 20.13 |
| imported/sherlock/repeated-class-negation | 2130 | 12633.18 ± 0.3% | not timed | not timed | 10812.60 ± 0.5% | 11.56 ± 0.4% | not timed | not timed | 12616.55 ± 0.3% | | 1.00 | 1.17 | 1092.68 |
| imported/sherlock/ing-suffix | 20547 | 559.54 ± 1.6% | not timed | not timed | 518.55 ± 0.1% | 28.90 ± 2.1% | not timed | not timed | 560.55 ± 0.7% | | 1.00 | 1.08 | 19.36 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1662.72 ± 0.3% | not timed | not timed | 2076.65 ± 0.5% | 20.52 ± 0.2% | not timed | not timed | 1665.79 ± 0.3% | | 1.00 | 0.80 | 81.03 |
| opt/accelerate/whole-line | 239963 | 457.60 ± 0.1% | not timed | not timed | 373.05 ± 0.2% | 92.06 ± 17.3% | not timed | not timed | 457.32 ± 0.4% | | 1.00 | 1.23 | 4.97 |
| opt/accelerate/non-dna | 16745 | 428.05 ± 1.0% | not timed | not timed | 398.90 ± 0.1% | 29.29 ± 45.8% | not timed | not timed | 429.64 ± 0.4% | | 1.00 | 1.07 | 14.62 |
| opt/backtrack/words-english | 40536 | 134.39 ± 1.6% | not timed | not timed | 97.77 ± 0.1% | 19.92 ± 7.2% | not timed | not timed | 134.39 ± 2.3% | | 1.00 | 1.37 | 6.75 |
| opt/fixed-length/too-small-ascii | 0 | 1342.97 ± 0.4% | not timed | not timed | 707.22 ± 0.4% | 79.75 ± 1.0% | not timed | not timed | 1348.86 ± 0.2% | | 1.00 | 1.90 | 16.84 |
| opt/fixed-length/too-big-ascii | 0 | 10405.75 ± 0.3% | not timed | not timed | 5804.30 ± 0.3% | 126.57 ± 0.1% | not timed | not timed | 10453.55 ± 0.3% | | 1.00 | 1.79 | 82.21 |
| opt/fixed-length/go33484-1 | 0 | 2013061.90 ± 0.2% | not timed | not timed | 1106670.40 ± 0.2% | 61536.09 ± 0.5% | not timed | not timed | 2001713.01 ± 0.2% | | 1.01 | 1.82 | 32.71 |
| opt/fixed-length/go33484-2 | 0 | 2009196.65 ± 0.5% | not timed | not timed | 1108303.12 ± 0.8% | 32794.70 ± 1.0% | not timed | not timed | 1999745.52 ± 0.4% | | 1.00 | 1.81 | 61.27 |
| opt/fixed-length/go33484-3 | 0 | 201365.00 ± 1.0% | not timed | not timed | 110777.93 ± 0.4% | 762.76 ± 0.2% | not timed | not timed | 199913.92 ± 0.6% | | 1.01 | 1.82 | 264.00 |
| opt/literal-alt/one-pattern | 1 | 560.69 ± 10.3% | not timed | not timed | 533.29 ± 0.1% | 0.39 ± 0.4% | not timed | not timed | 556.04 ± 1.6% | | 1.01 | 1.05 | 1430.96 |
| opt/onepass/fn-predicate | 916 | 382.94 ± 0.6% | not timed | not timed | 337.65 ± 0.1% | 195.16 ± 13.4% | not timed | not timed | 381.72 ± 0.8% | | 1.00 | 1.13 | 1.96 |
| opt/onepass/first-three-words-english | 35128 | 185.06 ± 2.6% | not timed | not timed | 202.88 ± 0.1% | 83.07 ± 11.4% | not timed | not timed | 185.60 ± 1.9% | | 1.00 | 0.91 | 2.23 |
| opt/prefilter/literal-english | 1 | 19070.80 ± 0.6% | not timed | not timed | 19263.29 ± 0.5% | 17245.40 ± 0.3% | not timed | not timed | 19117.27 ± 0.6% | | 1.00 | 0.99 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13420.75 ± 0.5% | not timed | not timed | 4308.62 ± 0.2% | 32.73 ± 0.2% | not timed | not timed | 13425.77 ± 0.3% | | 1.00 | 3.11 | 410.10 |
| opt/prefilter/literal-russian | 1 | 21094.35 ± 0.4% | not timed | not timed | 19928.64 ± 0.2% | 3326.19 ± 0.1% | not timed | not timed | 21128.48 ± 0.1% | | 1.00 | 1.06 | 6.34 |
| opt/prefilter/literal-casei-russian | 1 | 8597.86 ± 0.2% | not timed | not timed | 3892.23 ± 0.2% | 31.77 ± 0.5% | not timed | not timed | 8607.03 ± 0.1% | | 1.00 | 2.21 | 270.60 |
| opt/prefilter/rust-functions | 948 | 6769.48 ± 2.3% | not timed | not timed | 8888.93 ± 1.0% | 1869.50 ± 31.5% | not timed | not timed | 6792.55 ± 0.8% | | 1.00 | 0.76 | 3.62 |
| opt/reverse-anchored/word-end | 1 | 29378155.75 ± 0.1% | not timed | not timed | 22182315.86 ± 0.4% | 50.06 ± 0.2% | not timed | not timed | 29288267.96 ± 0.1% | | 1.00 | 1.32 | 586873.08 |
| opt/reverse-inner/holmes | 2593 | 9628.63 ± 0.7% | not timed | not timed | 9603.70 ± 0.3% | 23.79 ± 1.0% | not timed | not timed | 9700.95 ± 0.2% | | 0.99 | 1.00 | 404.66 |
| opt/reverse-inner/email | 47 | 35725.41 ± 1.7% | not timed | not timed | 44859.36 ± 0.7% | 32.26 ± 0.7% | not timed | not timed | 36051.40 ± 1.4% | | 0.99 | 0.80 | 1107.38 |
| opt/reverse-inner/factored-prefix | 3542 | 593.77 ± 0.3% | not timed | not timed | 597.62 ± 0.1% | 12.55 ± 0.1% | not timed | not timed | 595.17 ± 0.8% | | 1.00 | 0.99 | 47.30 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20391.98 ± 0.3% | not timed | not timed | 615.62 ± 0.1% | 74.84 ± 0.2% | not timed | not timed | 20621.77 ± 0.2% | | 0.99 | 33.12 | 272.46 |
| opt/reverse-inner/no-quadratic-forward | 0 | 598.95 ± 6.4% | not timed | not timed | 288.08 ± 0.0% | 24.91 ± 0.1% | not timed | not timed | 669.40 ± 4.2% | | 0.89 | 2.08 | 24.04 |
| opt/reverse-suffix/holmes | 4073 | 10234.85 ± 0.5% | not timed | not timed | 8489.72 ± 0.4% | 24.14 ± 0.7% | not timed | not timed | 10231.12 ± 0.4% | | 1.00 | 1.21 | 423.94 |
| opt/reverse-suffix/no-quadratic | 0 | 20515.65 ± 0.1% | not timed | not timed | 612.53 ± 0.4% | 75.14 ± 0.2% | not timed | not timed | 20623.34 ± 0.0% | | 0.99 | 33.49 | 273.04 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.03 ± 0.3% | not timed | not timed | 132.63 ± 0.1% | 13.18 ± 18.9% | not timed | not timed | 159.50 ± 4.0% | | 1.00 | 1.21 | 12.14 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 160.12 ± 3.7% | not timed | not timed | 131.13 ± 0.2% | 12.94 ± 13.7% | not timed | not timed | 160.84 ± 2.7% | | 1.00 | 1.22 | 12.37 |
| reported/i1095-word-repetition/unicode-search | 512 | 202.61 ± 21.1% | not timed | not timed | 0.55 ± 0.4% | 112.38 ± 0.8% | not timed | not timed | 202.21 ± 23.2% | | 1.00 | 369.96 | 1.80 |
| reported/i1095-word-repetition/ascii-search | 256 | 320.96 ± 0.4% | not timed | not timed | 294.01 ± 0.1% | 103.41 ± 1.7% | not timed | not timed | 321.31 ± 0.3% | | 1.00 | 1.09 | 3.10 |
| reported/i13-subset-regex/original-ascii | 4094 | 10148.98 ± 1.0% | not timed | not timed | 4450.05 ± 1.2% | 11.54 ± 0.2% | not timed | not timed | 10158.36 ± 1.3% | | 1.00 | 2.28 | 879.32 |
| reported/i13-subset-regex/original-unicode | 4094 | 10092.03 ± 3.7% | not timed | not timed | 248.90 ± 3.3% | 11.51 ± 1.3% | not timed | not timed | 10074.40 ± 6.9% | | 1.00 | 40.55 | 877.04 |
| reported/i13-subset-regex/big-ascii | 1955 | 9639.54 ± 3.1% | not timed | not timed | 67.91 ± 3.7% | 9.86 ± 0.2% | not timed | not timed | 9583.00 ± 14.8% | | 1.01 | 141.95 | 977.55 |
| reported/i13-subset-regex/big-unicode | 1955 | 9521.49 ± 26.1% | not timed | not timed | 12.28 ± 54.9% | 9.89 ± 0.1% | not timed | not timed | 9614.37 ± 30.2% | | 0.99 | 775.17 | 962.57 |
| reported/i13-subset-regex/huge-ascii | 55 | 9167.08 ± 3.4% | not timed | not timed | 11.01 ± 0.1% | 8.76 ± 0.1% | not timed | not timed | 9173.99 ± 2.7% | | 1.00 | 832.95 | 1046.46 |
| reported/i13-subset-regex/huge-unicode | 55 | 9144.70 ± 2.5% | not timed | not timed | 11.04 ± 0.4% | 8.76 ± 0.1% | not timed | not timed | 9181.53 ± 2.9% | | 1.00 | 828.63 | 1044.21 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.08 ± 0.1% | not timed | not timed | 11.02 ± 0.1% | 8.79 ± 1.0% | not timed | not timed | 6.01 ± 0.1% | | 1.01 | 0.55 | 0.69 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.07 ± 0.1% | not timed | not timed | 10.96 ± 0.3% | 8.77 ± 0.1% | not timed | not timed | 6.04 ± 0.0% | | 1.01 | 0.55 | 0.69 |
| reported/i787-keywords/ascii | 5674 | 480.82 ± 0.3% | not timed | not timed | 104.37 ± 0.2% | 6.67 ± 0.1% | not timed | not timed | 480.16 ± 0.3% | | 1.00 | 4.61 | 72.13 |
| reported/i787-keywords/opt-ascii | 5674 | 481.09 ± 0.3% | not timed | not timed | 273.10 ± 0.2% | 10.32 ± 0.2% | not timed | not timed | 481.66 ± 0.3% | | 1.00 | 1.76 | 46.61 |
| slow/quadratic-regex-1x | 100 | 7.17 ± 0.1% | not timed | not timed | 4.98 ± 0.2% | 0.05 ± 0.1% | not timed | not timed | 7.10 ± 0.1% | | 1.01 | 1.44 | 144.86 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.1% | not timed | not timed | 2.76 ± 0.2% | 0.01 ± 0.4% | not timed | not timed | 3.35 ± 0.3% | | 1.03 | 1.25 | 270.29 |
| slow/quadratic-haystack-1x | 100 | 22.48 ± 7.4% | not timed | not timed | 10.02 ± 0.2% | 1.01 ± 14.0% | not timed | not timed | 22.76 ± 2.0% | | 0.99 | 2.24 | 22.22 |
| slow/quadratic-haystack-2x | 200 | 20.27 ± 1.1% | not timed | not timed | 5.55 ± 0.1% | 0.54 ± 1.6% | not timed | not timed | 20.17 ± 7.4% | | 1.00 | 3.65 | 37.41 |
| unicode/codepoints/any-one | 1112064 | 292.93 ± 0.7% | not timed | not timed | 174.85 ± 0.1% | 18.02 ± 5.0% | not timed | not timed | 292.65 ± 0.4% | | 1.00 | 1.68 | 16.26 |
| unicode/codepoints/any-all | 4382592 | 292.52 ± 0.6% | not timed | not timed | 246.95 ± 0.3% | 117.41 ± 0.3% | not timed | not timed | 291.59 ± 0.3% | | 1.00 | 1.18 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.73 ± 0.6% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.51 ± 0.3% | not timed | not timed | 616.06 ± 0.2% | 135.27 ± 0.6% | not timed | not timed | 603.16 ± 0.3% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.39 ± 0.3% | not timed | not timed | 39.38 ± 0.2% | 3.94 ± 1.6% | not timed | not timed | 45.42 ± 0.3% | | 1.00 | 1.15 | 11.51 |
| unicode/overlapping-words/english | 6156 | 26.49 ± 3.4% | not timed | not timed | 6.15 ± 0.3% | 2.34 ± 0.6% | not timed | not timed | 26.22 ± 3.5% | | 1.01 | 4.31 | 11.34 |
| unicode/overlapping-words/russian | 5710 | 13.05 ± 7.5% | not timed | not timed | 5.31 ± 0.2% | 6.32 ± 10.5% | not timed | not timed | 12.81 ± 0.1% | | 1.02 | 2.46 | 2.07 |
| unicode/word/boundary-any-english | 450561 | 124.67 ± 9.6% | not timed | not timed | 82.87 ± 0.1% | 11.58 ± 21.4% | not timed | not timed | 117.33 ± 0.6% | | 1.06 | 1.50 | 10.77 |
| unicode/word/boundary-long-english | 3466 | 608.02 ± 0.8% | not timed | not timed | 605.23 ± 0.3% | 32.57 ± 0.3% | not timed | not timed | 608.88 ± 0.7% | | 1.00 | 1.00 | 18.67 |
| unicode/word/around-holmes-english | 27 | 17829.56 ± 0.7% | not timed | not timed | 18957.46 ± 0.5% | 22.37 ± 0.6% | not timed | not timed | 17833.26 ± 0.4% | | 1.00 | 0.94 | 796.99 |
| wild/bibleref/long | 874 | 568.65 ± 0.2% | not timed | not timed | 585.25 ± 0.2% | 6.74 ± 0.2% | not timed | not timed | 567.24 ± 0.2% | | 1.00 | 0.97 | 84.33 |
| wild/bibleref/short | 30 | 29.51 ± 2.2% | not timed | not timed | 32.58 ± 0.4% | 14.13 ± 12.7% | not timed | not timed | 29.70 ± 2.5% | | 0.99 | 0.91 | 2.09 |
| wild/bibleref/line | 874 | 396.81 ± 0.1% | not timed | not timed | 223.73 ± 0.1% | 9.14 ± 8.4% | not timed | not timed | 395.38 ± 1.7% | | 1.00 | 1.77 | 43.41 |
| wild/caddy/caddy | 6 | 418.04 ± 2.6% | not timed | not timed | 250.06 ± 0.1% | 68.20 ± 15.2% | not timed | not timed | 419.48 ± 0.2% | | 1.00 | 1.67 | 6.13 |
| wild/dot-star-capture/rust-src-tools | 6 | 1058.92 ± 0.3% | not timed | not timed | 350.87 ± 0.4% | 13.49 ± 0.2% | not timed | not timed | 1059.66 ± 0.2% | | 1.00 | 3.02 | 78.49 |
| wild/ruff/noqa | 84 | 443.85 ± 0.1% | not timed | not timed | 483.42 ± 0.1% | 19.20 ± 2.2% | not timed | not timed | 444.51 ± 0.2% | | 1.00 | 0.92 | 23.12 |
| wild/ruff/unnecessary-coding-comment | 16 | 978.11 ± 0.4% | not timed | not timed | 701.55 ± 0.1% | 136.38 ± 11.0% | not timed | not timed | 978.86 ± 0.5% | | 1.00 | 1.39 | 7.17 |
| wild/ruff/string-quote-prefix | 2972 | 1411.37 ± 0.7% | not timed | not timed | 500.73 ± 0.1% | 315.38 ± 25.4% | not timed | not timed | 1411.44 ± 0.6% | | 1.00 | 2.82 | 4.48 |
| wild/ruff/space-around-operator | 1224378 | 226.35 ± 2.0% | not timed | not timed | 189.39 ± 0.1% | 18.26 ± 1.6% | not timed | not timed | 226.42 ± 1.5% | | 1.00 | 1.20 | 12.40 |
| wild/ruff/shebang | 282 | 1019.82 ± 0.4% | not timed | not timed | 326.82 ± 0.4% | 114.54 ± 14.0% | not timed | not timed | 1021.44 ± 0.3% | | 1.00 | 3.12 | 8.90 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13557.98 ± 0.3% | not timed | not timed | 13832.70 ± 0.4% | 6902.98 ± 1.2% | not timed | not timed | 13542.92 ± 0.2% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12908.10 ± 0.2% | not timed | not timed | 13427.96 ± 0.8% | 6414.13 ± 0.5% | not timed | not timed | 12909.56 ± 0.3% | | 1.00 | 0.96 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12619.73 ± 0.4% | not timed | not timed | 13563.44 ± 1.4% | 6611.83 ± 36.1% | not timed | not timed | 12575.23 ± 5.6% | | 1.00 | 0.93 | 1.91 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9746.43 ± 0.3% | not timed | not timed | 13494.90 ± 0.3% | 6754.72 ± 1.1% | not timed | not timed | 9754.21 ± 0.3% | | 1.00 | 0.72 | 1.44 |
| wild/url/search | 234965 | 463.04 ± 0.3% | not timed | not timed | 65.38 ± 0.5% | 2.21 ± 0.6% | not timed | not timed | 462.85 ± 0.6% | | 1.00 | 7.08 | 209.93 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 67.8% | not timed | not timed | 0.01 ± 1.0% | 0.01 ± 25.9% | not timed | not timed | 0.03 ± 44.4% | | 1.01 | 3.08 | 3.93 |
| dictionary/compile/english-15 | 1 | 0.35 ± 3.8% | not timed | not timed | 0.07 ± 0.4% | 0.10 ± 10.7% | not timed | not timed | 0.35 ± 21.7% | | 1.00 | 5.02 | 3.40 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 8.8% | not timed | not timed | 0.02 ± 1.1% | 35.66 ± 12.8% | not timed | not timed | 0.23 ± 4.6% | | 0.97 | 11.98 | 0.0063 |
| reported/i1095-word-repetition/ascii-compile | 1 | 48.07 ± 2.1% | not timed | not timed | 11.58 ± 0.3% | 63.05 ± 22.5% | not timed | not timed | 47.97 ± 1.8% | | 1.00 | 4.15 | 0.76 |
| reported/i787-keywords/compile | 1 | 36.67 ± 5.2% | not timed | not timed | 2.13 ± 0.6% | 16.55 ± 35.4% | not timed | not timed | 36.65 ± 6.3% | | 1.00 | 17.22 | 2.22 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 424.58 ± 1.7% | not timed | not timed | 118.81 ± 0.2% | 567.09 ± 5.4% | not timed | not timed | 427.11 ± 1.3% | | 0.99 | 3.57 | 0.75 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 49.33 ± 2.4% | not timed | not timed | 4.16 ± 0.7% | 44.10 ± 14.5% | not timed | not timed | 50.04 ± 26.0% | | 0.99 | 11.87 | 1.12 |
| unicode/compile/one-letter | 53 | 6.64 ± 14.4% | not timed | not timed | 4.60 ± 0.2% | 65.14 ± 2.6% | not timed | not timed | 6.71 ± 14.4% | | 0.99 | 1.44 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.05 ± 18.6% | not timed | not timed | 0.10 ± 0.4% | 65.54 ± 6.4% | not timed | not timed | 1.06 ± 3.3% | | 0.99 | 10.48 | 0.0160 |
| unicode/compile/fifty-letters-ascii | 1 | 238.55 ± 13.3% | not timed | not timed | 52.81 ± 0.2% | 190.43 ± 18.3% | not timed | not timed | 246.95 ± 8.1% | | 0.97 | 4.52 | 1.25 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 370.55 ± 23.5% | not timed | not timed | 45.99 ± 0.3% | 665.98 ± 27.2% | not timed | not timed | 374.94 ± 2.4% | | 0.99 | 8.06 | 0.56 |
| unicode/compile/match-every-line-ascii | 4 | 672.74 ± 19.4% | not timed | not timed | 144.97 ± 0.1% | 646.44 ± 10.0% | not timed | not timed | 680.73 ± 1.7% | | 0.99 | 4.64 | 1.04 |
| unicode/compile/negated-class-matches-codepoint | 1 | 336.89 ± 7.2% | not timed | not timed | 50.47 ± 0.7% | 1208.52 ± 27.5% | not timed | not timed | 336.99 ± 0.7% | | 1.00 | 6.68 | 0.28 |
| wild/bibleref/compile | 3 | 5.86 ± 22.2% | not timed | not timed | 1.91 ± 0.9% | 32.12 ± 15.9% | not timed | not timed | 6.00 ± 5.1% | | 0.98 | 3.07 | 0.18 |
| wild/url/compile | 1 | 0.56 ± 12.9% | not timed | not timed | 0.14 ± 1.7% | 0.42 ± 15.9% | not timed | not timed | 0.56 ± 13.6% | | 1.00 | 3.89 | 1.34 |

