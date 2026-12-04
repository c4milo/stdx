# bench-regex

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261129.201.1 |
| CPU model | Neoverse-N2 |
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
| literal: a word | 217 | 18717.44 ± 1.1% | 10715.02 ± 0.8% | 29.47 ± 0.8% | 17770.80 ± 2.8% | 9083.68 ± 7.8% | 17.59 ± 0.3% | 86.70 ± 0.2% | 18702.79 ± 1.4% | 1.75 | 1.00 | 1.05 | 2.06 |
| literal: a word that is not there | 0 | 20850.54 ± 4.7% | 9856.30 ± 1.3% | 28.83 ± 0.2% | 18973.91 ± 1.7% | 26927.45 ± 4.6% | 17.33 ± 0.3% | 83.30 ± 0.2% | 20626.75 ± 4.2% | 2.12 | 1.01 | 1.10 | 0.77 |
| literal: one of four words | 661 | 6388.23 ± 0.4% | 1777.69 ± 0.4% | 15.66 ± 0.5% | 3950.51 ± 0.5% | 21.88 ± 0.1% | 5.29 ± 0.1% | 6.70 ± 0.2% | 6396.22 ± 0.4% | 3.59 | 1.00 | 1.62 | 291.93 |
| literal: a word in any case | 217 | 14206.61 ± 0.6% | 1905.83 ± 0.3% | 22.06 ± 0.1% | 3960.18 ± 0.3% | 38.02 ± 0.3% | refused | differs | 14261.92 ± 0.4% | 7.45 | 1.00 | 3.59 | 373.63 |
| literal: an href attribute | 33 | 15393.26 ± 1.2% | 617.84 ± 0.1% | 27.22 ± 0.2% | 16605.27 ± 2.8% | 2256.20 ± 0.5% | 12.96 ± 0.8% | 75.81 ± 0.2% | 15391.39 ± 1.1% | 24.91 | 1.00 | 0.93 | 6.82 |
| literal: a word, second text | 123 | 19715.33 ± 4.4% | 4576.85 ± 0.4% | 28.90 ± 0.3% | 18083.20 ± 2.2% | 7690.84 ± 6.9% | 19.75 ± 0.2% | 69.96 ± 0.8% | 19466.60 ± 5.0% | 4.31 | 1.01 | 1.09 | 2.56 |
| class: two capitalized words | 1331 | 1153.46 ± 0.7% | 608.88 ± 0.2% | 27.24 ± 0.3% | 585.44 ± 0.3% | 40.57 ± 6.9% | 15.04 ± 0.3% | 69.06 ± 0.3% | 1153.76 ± 0.6% | 1.89 | 1.00 | 1.97 | 28.43 |
| class: a word that ends in ing | 3399 | 581.43 ± 0.1% | 580.58 ± 0.2% | 18.83 ± 0.1% | 548.10 ± 0.0% | 29.67 ± 3.1% | 8.20 ± 0.2% | 18.46 ± 0.2% | 581.93 ± 0.1% | 1.00 | 1.00 | 1.06 | 19.59 |
| class: a word in capitals | 2332 | 1538.42 ± 0.3% | 611.36 ± 1.2% | 28.70 ± 0.3% | 577.86 ± 0.1% | 43.59 ± 3.4% | 17.20 ± 0.1% | 84.08 ± 0.4% | 1537.30 ± 0.2% | 2.52 | 1.00 | 2.66 | 35.29 |
| class: a number | 8288 | 2621.59 ± 0.7% | 841.15 ± 0.1% | 28.41 ± 0.6% | 1722.21 ± 0.1% | 41.71 ± 15.6% | 0.56 ± 0.1% | 57.46 ± 0.2% | 2595.30 ± 0.3% | 3.12 | 1.01 | 1.52 | 62.85 |
| class: two capitalized words, second text | 5359 | 526.15 ± 0.2% | 531.93 ± 0.2% | 24.72 ± 0.2% | 484.71 ± 0.0% | 33.63 ± 12.4% | 16.71 ± 0.3% | 64.16 ± 0.1% | 524.54 ± 0.2% | 0.99 | 1.00 | 1.09 | 15.65 |
| other: a word between two words | 6104 | 774.25 ± 0.2% | 602.82 ± 0.1% | 24.75 ± 0.2% | 732.62 ± 0.4% | 108.70 ± 13.7% | 11.38 ± 0.2% | 69.84 ± 0.2% | 773.53 ± 0.3% | 1.28 | 1.00 | 1.06 | 7.12 |
| other: a number before a unit, second text | 1481 | 6172.27 ± 0.9% | 1144.31 ± 0.2% | 27.65 ± 0.1% | 5655.45 ± 0.6% | 40.83 ± 1.8% | 17.85 ± 0.2% | 67.51 ± 0.2% | 6166.94 ± 0.2% | 5.39 | 1.00 | 1.09 | 151.18 |
| other: a heading's start tag | 110 | 14028.42 ± 2.9% | 749.79 ± 0.1% | 28.38 ± 0.1% | 1713.88 ± 0.5% | 1585.53 ± 6.5% | 16.27 ± 0.4% | 89.89 ± 0.6% | 13859.31 ± 1.3% | 18.71 | 1.01 | 8.19 | 8.85 |
| other: a whole word | 217 | 15532.76 ± 0.7% | 608.63 ± 0.1% | 29.70 ± 0.4% | 14197.08 ± 0.5% | 49.54 ± 0.1% | 13.66 ± 0.1% | 56.01 ± 0.2% | 15571.95 ± 1.5% | 25.52 | 1.00 | 1.09 | 313.52 |
| other: a line's first word, second text | 3716 | 2578.00 ± 0.3% | 598.46 ± 0.2% | 31.33 ± 0.4% | 1730.49 ± 0.3% | 62.32 ± 7.3% | refused | refused | 2583.07 ± 1.1% | 4.31 | 1.00 | 1.49 | 41.37 |
| other: fourteen octets before an x | 87 | 20247.44 ± 3.8% | 227.57 ± 0.5% | 7.59 ± 0.1% | 4036.68 ± 0.7% | 10.65 ± 0.1% | differs | 17.89 ± 0.2% | 20075.95 ± 4.0% | 88.97 | 1.01 | 5.02 | 1901.78 |
| other: a Greek word | 21815 | 530.43 ± 0.4% | 421.68 ± 0.3% | 39.02 ± 0.1% | 289.64 ± 0.2% | 48.11 ± 8.0% | differs | refused | 531.32 ± 0.3% | 1.26 | 1.00 | 1.83 | 11.03 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.65 ± 0.1% | 29.66 ± 0.2% | 1.01 ± 0.2% | 19.71 ± 0.4% | 2.77 ± 0.6% | differs | 4.03 ± 0.3% | 29.66 ± 0.1% | 1.00 | 1.00 | 1.50 | 10.71 |
| a UUID | 32895 | 24.33 ± 0.2% | 24.18 ± 0.3% | 0.84 ± 0.2% | 15.12 ± 0.6% | 3.11 ± 0.6% | 0.72 ± 0.4% | 3.62 ± 0.6% | 24.22 ± 0.4% | 1.01 | 1.00 | 1.61 | 7.81 |
| an IPv4 address | 33176 | 38.95 ± 0.1% | 39.16 ± 0.3% | 2.31 ± 0.3% | 29.05 ± 0.6% | 6.63 ± 0.1% | differs | 4.14 ± 0.2% | 39.19 ± 0.3% | 0.99 | 0.99 | 1.34 | 5.87 |
| a date and time | 32954 | 34.26 ± 0.3% | 34.19 ± 0.2% | 1.61 ± 0.3% | 21.31 ± 0.7% | 7.06 ± 0.2% | 1.19 ± 0.3% | 7.08 ± 0.1% | 34.21 ± 0.4% | 1.00 | 1.00 | 1.61 | 4.86 |
| a field path | 32606 | 33.02 ± 0.2% | 33.02 ± 0.4% | 1.14 ± 0.1% | 23.00 ± 0.3% | 3.48 ± 1.2% | differs | 2.95 ± 0.2% | 33.05 ± 0.3% | 1.00 | 1.00 | 1.44 | 9.49 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.08 ± 0.1% | 11.09 ± 0.4% | 11.07 ± 0.3% | 11.46 ± 0.2% | 5.04 ± 2.7% | 0.91 ± 0.2% | none | 11.10 ± 0.2% | 1.00 | 1.00 | 0.97 | 2.20 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 221.69 ± 0.6% | 222.74 ± 0.5% | 269.06 ± 0.6% | 87.98 ± 1.0% | 223.05 ± 0.5% | 438.53 ± 2.3% | 3811.41 ± 0.4% | 222.56 ± 1.3% | 1.00 | 1.00 | 2.52 | 0.99 |
| a UUID | 62 | 154.00 ± 1.4% | 153.87 ± 0.7% | 175.56 ± 0.9% | 46.17 ± 0.5% | 100.07 ± 2.0% | 173.43 ± 2.7% | 4336.35 ± 0.5% | 153.59 ± 1.1% | 1.00 | 1.00 | 3.34 | 1.54 |
| an IPv4 address | 29 | 394.19 ± 0.5% | 396.00 ± 0.3% | 569.08 ± 0.8% | 76.98 ± 0.3% | 133.49 ± 2.0% | 275.01 ± 0.3% | 7611.09 ± 0.5% | 394.15 ± 0.5% | 1.00 | 1.00 | 5.12 | 2.95 |
| a date and time | 56 | 273.48 ± 0.1% | 274.20 ± 0.2% | 346.12 ± 0.3% | 72.39 ± 0.3% | 138.48 ± 1.9% | 303.47 ± 0.6% | 4883.99 ± 0.4% | 273.73 ± 0.2% | 1.00 | 1.00 | 3.78 | 1.97 |
| a field path | 39 | 226.03 ± 0.6% | 225.76 ± 1.0% | 274.45 ± 0.4% | 80.75 ± 1.3% | 207.94 ± 0.9% | 453.49 ± 0.7% | 4864.24 ± 2.5% | 225.25 ± 1.0% | 1.00 | 1.00 | 2.80 | 1.09 |
| literal: a word | 7 | 531.70 ± 0.8% | 569.23 ± 0.4% | 1010.88 ± 0.5% | 519.76 ± 0.2% | 643.02 ± 3.1% | 851.53 ± 0.2% | 29531.62 ± 0.1% | 534.23 ± 0.2% | 0.93 | 1.00 | 1.02 | 0.83 |
| literal: a word that is not there | 8 | 508.77 ± 0.8% | 543.93 ± 0.5% | 944.39 ± 0.6% | 465.67 ± 0.2% | 610.73 ± 1.9% | 807.31 ± 0.4% | 28503.82 ± 0.1% | 508.54 ± 0.5% | 0.94 | 1.00 | 1.09 | 0.83 |
| literal: one of four words | 26 | 221.24 ± 0.1% | 337.38 ± 0.2% | 458.48 ± 0.5% | 49.44 ± 1.5% | 245.22 ± 6.0% | 325.86 ± 2.8% | 15632.12 ± 0.2% | 221.32 ± 0.2% | 0.66 | 1.00 | 4.48 | 0.90 |
| literal: a word in any case | 11 | 412.62 ± 0.3% | 438.81 ± 0.2% | 658.69 ± 0.4% | 15.65 ± 0.3% | 664.92 ± 1.7% | refused | 23311.70 ± 0.2% | 412.90 ± 0.6% | 0.94 | 1.00 | 26.37 | 0.62 |
| literal: an href attribute | 12 | 288.59 ± 1.0% | 298.49 ± 0.5% | 388.41 ± 0.7% | 45.23 ± 0.8% | 505.89 ± 0.9% | 717.12 ± 1.3% | 21422.04 ± 0.8% | 289.45 ± 0.8% | 0.97 | 1.00 | 6.38 | 0.57 |
| literal: a word, second text | 10 | 467.71 ± 0.9% | 506.75 ± 0.4% | 833.98 ± 0.5% | 414.19 ± 2.7% | 548.59 ± 1.2% | 740.19 ± 0.8% | 26515.57 ± 0.2% | 468.67 ± 0.5% | 0.92 | 1.00 | 1.13 | 0.85 |
| class: two capitalized words | 23 | 407.60 ± 0.5% | 437.82 ± 0.4% | 654.36 ± 0.6% | 102.15 ± 0.5% | 510.27 ± 1.3% | 694.73 ± 1.4% | 6475.09 ± 0.4% | 408.58 ± 0.6% | 0.93 | 1.00 | 3.99 | 0.80 |
| class: a word that ends in ing | 9 | 493.14 ± 0.4% | 553.64 ± 0.3% | 987.46 ± 0.2% | 133.62 ± 0.7% | 767.47 ± 1.0% | 1042.83 ± 1.4% | 15887.26 ± 0.1% | 493.01 ± 0.3% | 0.89 | 1.00 | 3.69 | 0.64 |
| class: a word in capitals | 16 | 464.25 ± 0.3% | 503.93 ± 0.3% | 856.39 ± 0.1% | 136.80 ± 1.6% | 763.59 ± 1.6% | 959.96 ± 0.6% | 8501.58 ± 0.7% | 464.12 ± 0.1% | 0.92 | 1.00 | 3.39 | 0.61 |
| class: a number | 6 | 580.01 ± 0.4% | 642.24 ± 0.2% | 1296.19 ± 0.1% | 42.03 ± 0.2% | 1420.16 ± 0.9% | 1694.02 ± 1.0% | 22513.73 ± 0.3% | 580.27 ± 0.5% | 0.90 | 1.00 | 13.80 | 0.41 |
| class: two capitalized words, second text | 23 | 408.29 ± 0.2% | 438.46 ± 0.4% | 655.48 ± 0.4% | 102.23 ± 1.5% | 511.54 ± 1.3% | 708.54 ± 0.4% | 6481.31 ± 0.4% | 408.64 ± 0.3% | 0.93 | 1.00 | 3.99 | 0.80 |
| other: a word between two words | 13 | 465.39 ± 0.3% | 481.52 ± 0.2% | 758.02 ± 0.4% | 135.15 ± 0.9% | 513.00 ± 1.0% | 752.24 ± 0.2% | 14670.75 ± 0.6% | 465.77 ± 0.3% | 0.97 | 1.00 | 3.44 | 0.91 |
| other: a number before a unit, second text | 15 | 372.89 ± 0.9% | 412.52 ± 0.7% | 617.65 ± 0.2% | 39.75 ± 0.1% | 644.68 ± 1.7% | 823.30 ± 2.6% | 15123.82 ± 0.2% | 373.81 ± 0.6% | 0.90 | 1.00 | 9.38 | 0.58 |
| other: a heading's start tag | 13 | 305.48 ± 1.1% | 309.99 ± 0.7% | 408.69 ± 0.5% | 43.96 ± 0.3% | 636.75 ± 0.9% | 792.26 ± 0.2% | 17862.67 ± 0.1% | 305.06 ± 0.9% | 0.99 | 1.00 | 6.95 | 0.48 |
| other: a whole word | 11 | 485.56 ± 0.7% | 512.36 ± 0.3% | 848.62 ± 0.1% | 122.01 ± 0.8% | 577.25 ± 2.1% | 752.47 ± 0.5% | 26752.69 ± 0.1% | 485.19 ± 0.2% | 0.95 | 1.00 | 3.98 | 0.84 |
| other: a line's first word, second text | 17 | 471.99 ± 0.7% | 502.73 ± 0.3% | 834.49 ± 0.2% | 129.12 ± 0.1% | 721.13 ± 1.2% | refused | refused | 474.53 ± 0.6% | 0.94 | 0.99 | 3.66 | 0.65 |
| other: fourteen octets before an x | 16 | 100.10 ± 0.7% | 142.34 ± 1.3% | 164.33 ± 1.4% | 15.17 ± 0.3% | 461.65 ± 1.1% | 385.12 ± 0.6% | 12629.77 ± 0.5% | 100.15 ± 0.6% | 0.70 | 1.00 | 6.60 | 0.22 |
| other: a Greek word | 8 | 409.97 ± 0.4% | 546.87 ± 0.5% | 1013.05 ± 0.5% | 59.19 ± 0.1% | 1403.40 ± 0.8% | 1685.23 ± 0.5% | refused | 409.42 ± 0.2% | 0.75 | 1.00 | 6.93 | 0.29 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17289.48 ± 1.4% | not timed | not timed | 16191.71 ± 1.0% | 2166.84 ± 3.7% | not timed | not timed | 17262.94 ± 2.2% | | 1.00 | 1.07 | 7.98 |
| 01-literal/sherlock-casei-en | 522 | 11808.87 ± 2.0% | not timed | not timed | 3584.63 ± 0.1% | 32.52 ± 0.2% | not timed | not timed | 11867.19 ± 1.1% | | 1.00 | 3.29 | 363.14 |
| 01-literal/sherlock-ru | 724 | 18011.21 ± 0.9% | not timed | not timed | 17247.54 ± 0.5% | 1586.61 ± 4.8% | not timed | not timed | 18007.08 ± 0.4% | | 1.00 | 1.04 | 11.35 |
| 01-literal/sherlock-casei-ru | 746 | 6163.77 ± 0.2% | not timed | not timed | 3335.71 ± 0.1% | 31.73 ± 1.1% | not timed | not timed | 6159.33 ± 0.3% | | 1.00 | 1.85 | 194.24 |
| 01-literal/sherlock-zh | 30 | 18290.21 ± 0.9% | not timed | not timed | 18545.01 ± 0.6% | 2873.46 ± 21.6% | not timed | not timed | 18271.39 ± 1.0% | | 1.00 | 0.99 | 6.37 |
| 02-literal-alternate/sherlock-en | 714 | 6114.17 ± 0.5% | not timed | not timed | 3941.69 ± 0.1% | 16.54 ± 6.9% | not timed | not timed | 6119.80 ± 0.1% | | 1.00 | 1.55 | 369.57 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1968.44 ± 1.3% | not timed | not timed | 698.10 ± 0.2% | 11.12 ± 0.2% | not timed | not timed | 1976.43 ± 0.8% | | 1.00 | 2.82 | 177.05 |
| 02-literal-alternate/sherlock-ru | 899 | 5549.04 ± 0.4% | not timed | not timed | 3256.62 ± 0.2% | 22.63 ± 0.2% | not timed | not timed | 5546.06 ± 0.1% | | 1.00 | 1.70 | 245.25 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2048.07 ± 0.6% | not timed | not timed | 1231.78 ± 0.3% | 9.15 ± 0.2% | not timed | not timed | 2051.19 ± 0.4% | | 1.00 | 1.66 | 223.91 |
| 02-literal-alternate/sherlock-zh | 207 | 7326.02 ± 0.2% | not timed | not timed | 4169.20 ± 0.1% | 31.52 ± 0.1% | not timed | not timed | 7337.58 ± 0.2% | | 1.00 | 1.76 | 232.39 |
| 03-date/ascii | 111817 | 132.35 ± 1.1% | not timed | not timed | 94.45 ± 0.2% | 0.21 ± 2.7% | not timed | not timed | 132.52 ± 1.2% | | 1.00 | 1.40 | 640.53 |
| 04-ruff-noqa/real | 84 | 440.79 ± 0.2% | not timed | not timed | 463.92 ± 0.1% | 19.58 ± 1.1% | not timed | not timed | 441.02 ± 0.2% | | 1.00 | 0.95 | 22.51 |
| 04-ruff-noqa/tweaked | 44 | 834.70 ± 0.1% | not timed | not timed | 462.37 ± 0.1% | 369.66 ± 0.5% | not timed | not timed | 833.21 ± 0.2% | | 1.00 | 1.81 | 2.26 |
| 05-lexer-veryl/single | 124800 | 5.51 ± 0.2% | not timed | not timed | 5.04 ± 0.5% | 0.21 ± 3.2% | not timed | not timed | 5.56 ± 3.3% | | 0.99 | 1.09 | 26.78 |
| 06-cloud-flare-redos/original | 107 | 443.87 ± 5.0% | not timed | not timed | 214.49 ± 9.2% | 24.97 ± 3.1% | not timed | not timed | 444.87 ± 0.2% | | 1.00 | 2.07 | 17.78 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.19 ± 0.3% | not timed | not timed | 228.58 ± 0.1% | 26.75 ± 3.0% | not timed | not timed | 446.10 ± 0.2% | | 1.00 | 1.95 | 16.68 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.79 ± 0.4% | not timed | not timed | 254.30 ± 0.2% | 28.78 ± 0.2% | not timed | not timed | 627.93 ± 0.1% | | 1.00 | 2.47 | 21.81 |
| 07-unicode-character-data/parse-line | 558784 | 240.97 ± 0.5% | not timed | not timed | 171.11 ± 0.2% | 43.63 ± 0.2% | not timed | not timed | 238.80 ± 0.5% | | 1.01 | 1.41 | 5.52 |
| 08-words/all-english | 56691 | 125.21 ± 0.8% | not timed | not timed | 81.66 ± 0.2% | 12.70 ± 14.1% | not timed | not timed | 125.90 ± 0.8% | | 0.99 | 1.53 | 9.86 |
| 08-words/long-english | 839 | 622.28 ± 0.3% | not timed | not timed | 594.94 ± 0.1% | 32.61 ± 0.3% | not timed | not timed | 624.19 ± 0.1% | | 1.00 | 1.05 | 19.08 |
| 09-aws-keys/full | 0 | 991.98 ± 0.2% | not timed | not timed | 463.70 ± 0.2% | 64.81 ± 2.0% | not timed | not timed | 990.19 ± 0.1% | | 1.00 | 2.14 | 15.31 |
| 09-aws-keys/quick | 0 | 968.38 ± 0.2% | not timed | not timed | 985.83 ± 0.3% | 427.78 ± 0.5% | not timed | not timed | 968.93 ± 0.2% | | 1.00 | 0.98 | 2.26 |
| 10-bounded-repeat/letters-en | 1833 | 578.99 ± 1.0% | not timed | not timed | 516.43 ± 0.5% | 19.54 ± 0.6% | not timed | not timed | 580.41 ± 3.4% | | 1.00 | 1.12 | 29.63 |
| 10-bounded-repeat/letters-ru | 3475 | 501.43 ± 1.3% | not timed | not timed | 479.46 ± 0.1% | 23.67 ± 4.2% | not timed | not timed | 501.33 ± 0.9% | | 1.00 | 1.05 | 21.19 |
| 10-bounded-repeat/context | 53 | 109.63 ± 2.7% | not timed | not timed | 66.42 ± 0.2% | 19.84 ± 0.1% | not timed | not timed | 108.85 ± 1.9% | | 1.01 | 1.65 | 5.53 |
| 10-bounded-repeat/capitals | 11 | 635.44 ± 8.9% | not timed | not timed | 617.02 ± 0.1% | 36.57 ± 0.2% | not timed | not timed | 637.29 ± 7.9% | | 1.00 | 1.03 | 17.37 |
| 11-unstructured-to-json/extract | 600 | 89.76 ± 0.3% | not timed | not timed | 77.68 ± 0.1% | 49.46 ± 2.4% | not timed | not timed | 89.19 ± 0.2% | | 1.01 | 1.16 | 1.81 |
| 12-dictionary/single | 1 | 559.24 ± 1.0% | not timed | not timed | 558.96 ± 0.1% | 0.40 ± 0.1% | not timed | not timed | 559.10 ± 1.7% | | 1.00 | 1.00 | 1389.86 |
| 14-quadratic/1x | 100 | 22.47 ± 2.1% | not timed | not timed | 9.99 ± 0.2% | 0.99 ± 3.4% | not timed | not timed | 22.57 ± 2.0% | | 1.00 | 2.25 | 22.61 |
| 14-quadratic/2x | 200 | 19.90 ± 1.0% | not timed | not timed | 5.54 ± 0.2% | 0.54 ± 0.7% | not timed | not timed | 19.91 ± 1.1% | | 1.00 | 3.59 | 36.93 |
| 14-quadratic/10x | 1000 | 12.45 ± 0.5% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.5% | not timed | not timed | 12.42 ± 0.9% | | 1.00 | 10.26 | 107.57 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.11 ± 2.3% | not timed | not timed | 0.34 ± 0.5% | 0.56 ± 1.9% | not timed | not timed | 1.11 ± 0.8% | | 1.00 | 3.22 | 1.98 |
| 04-ruff-noqa/compile-real | 1 | 104.29 ± 0.6% | not timed | not timed | 13.92 ± 0.7% | 142.83 ± 2.6% | not timed | not timed | 104.04 ± 0.5% | | 1.00 | 7.49 | 0.73 |
| 05-lexer-veryl/compile-single | 1 | 14.52 ± 1.4% | not timed | not timed | 2.51 ± 0.3% | 6.58 ± 2.0% | not timed | not timed | 14.52 ± 0.8% | | 1.00 | 5.77 | 2.21 |
| 07-unicode-character-data/compile | 1 | 116.48 ± 0.8% | not timed | not timed | 26.16 ± 0.2% | 36.96 ± 3.1% | not timed | not timed | 116.28 ± 0.5% | | 1.00 | 4.45 | 3.15 |
| 09-aws-keys/compile-full | 1 | 53.92 ± 0.8% | not timed | not timed | 8.24 ± 0.7% | 23.73 ± 1.2% | not timed | not timed | 54.02 ± 0.4% | | 1.00 | 6.54 | 2.27 |
| 09-aws-keys/compile-quick | 1 | 182.74 ± 0.1% | not timed | not timed | 47.28 ± 0.3% | 135.90 ± 2.8% | not timed | not timed | 181.53 ± 0.1% | | 1.01 | 3.87 | 1.34 |
| 10-bounded-repeat/compile-context | 1 | 63.76 ± 2.0% | not timed | not timed | 11.26 ± 0.2% | 16.44 ± 3.3% | not timed | not timed | 63.86 ± 1.2% | | 1.00 | 5.66 | 3.88 |
| 10-bounded-repeat/compile-capitals | 1 | 78.63 ± 1.6% | not timed | not timed | 8.14 ± 0.3% | 24.31 ± 2.0% | not timed | not timed | 78.08 ± 0.5% | | 1.01 | 9.65 | 3.23 |
| 11-unstructured-to-json/compile | 1 | 179.98 ± 1.2% | not timed | not timed | 40.92 ± 0.7% | 69.98 ± 2.4% | not timed | not timed | 178.65 ± 0.7% | | 1.01 | 4.40 | 2.57 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.5% | not timed | not timed | 0.07 ± 1.0% | 0.10 ± 14.4% | not timed | not timed | 0.35 ± 0.2% | | 0.99 | 4.94 | 3.53 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.79 ± 4.0% | not timed | not timed | 6.47 ± 0.2% | 0.55 ± 15.5% | not timed | not timed | 7.81 ± 0.7% | | 1.00 | 1.21 | 14.14 |
| dictionary/search/english-10 | 690 | 432.31 ± 6.6% | not timed | not timed | 167.48 ± 0.6% | 0.00 ± 0.1% | not timed | not timed | 431.74 ± 6.7% | | 1.00 | 2.58 | 162208.57 |
| dictionary/search/english-15 | 15 | 565.95 ± 1.4% | not timed | not timed | 559.40 ± 0.1% | 0.37 ± 0.2% | not timed | not timed | 566.26 ± 1.5% | | 1.00 | 1.01 | 1541.66 |
| folly/awyer-inn-busted | 1 | 21521.86 ± 0.2% | not timed | not timed | 142.19 ± 0.1% | 44.02 ± 0.3% | not timed | not timed | 21532.24 ± 0.2% | | 1.00 | 151.36 | 488.95 |
| folly/literal-never-match-rare | 0 | 21158.49 ± 1.5% | not timed | not timed | 19976.20 ± 0.2% | 41079.91 ± 0.1% | not timed | not timed | 21163.28 ± 0.2% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12851.78 ± 3.6% | not timed | not timed | 19922.75 ± 0.1% | 2183.39 ± 1.2% | not timed | not timed | 12873.30 ± 3.3% | | 1.00 | 0.65 | 5.89 |
| folly/literal-never-match-tricksy | 1 | 8891.86 ± 0.2% | not timed | not timed | 4412.42 ± 0.2% | 2807.39 ± 8.9% | not timed | not timed | 8904.52 ± 0.4% | | 1.00 | 2.02 | 3.17 |
| grep/every-line | 239963 | 1304.82 ± 0.4% | not timed | not timed | 947.89 ± 1.0% | 387.74 ± 17.6% | not timed | not timed | 1309.20 ± 0.4% | | 1.00 | 1.38 | 3.37 |
| grep/long-words-ascii | 5073 | 526.57 ± 0.2% | not timed | not timed | 468.03 ± 0.2% | 46.23 ± 7.9% | not timed | not timed | 526.29 ± 0.3% | | 1.00 | 1.13 | 11.39 |
| imported/leipzig/twain | 811 | 19079.12 ± 5.9% | not timed | not timed | 19634.37 ± 0.4% | 12034.95 ± 9.6% | not timed | not timed | 19106.60 ± 0.7% | | 1.00 | 0.97 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9758.70 ± 1.5% | not timed | not timed | 4254.70 ± 0.1% | 37.78 ± 0.3% | not timed | not timed | 9806.24 ± 0.8% | | 1.00 | 2.29 | 258.32 |
| imported/leipzig/shing | 1540 | 14586.04 ± 2.7% | not timed | not timed | 13540.38 ± 0.3% | 34.08 ± 0.1% | not timed | not timed | 14809.85 ± 2.1% | | 0.98 | 1.08 | 427.97 |
| imported/leipzig/huck-saw | 262 | 8432.48 ± 1.4% | not timed | not timed | 5609.17 ± 0.1% | 31.81 ± 0.1% | not timed | not timed | 8473.94 ± 1.7% | | 1.00 | 1.50 | 265.09 |
| imported/leipzig/word-ending-nn | 262 | 602.33 ± 0.7% | not timed | not timed | 616.13 ± 0.4% | 24.87 ± 0.1% | not timed | not timed | 604.39 ± 0.8% | | 1.00 | 0.98 | 24.22 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10203.32 ± 1.1% | not timed | not timed | 4553.66 ± 0.5% | 11.52 ± 0.1% | not timed | not timed | 10276.10 ± 1.5% | | 0.99 | 2.24 | 885.86 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7805.06 ± 2.8% | not timed | not timed | 5493.03 ± 0.3% | 16.88 ± 0.0% | not timed | not timed | 7877.55 ± 2.9% | | 0.99 | 1.42 | 462.46 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4171.01 ± 1.3% | not timed | not timed | 423.50 ± 1.0% | 11.12 ± 0.2% | not timed | not timed | 4190.93 ± 1.1% | | 1.00 | 9.85 | 375.19 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7262.22 ± 4.4% | not timed | not timed | 615.14 ± 0.1% | 10.76 ± 0.0% | not timed | not timed | 7447.20 ± 4.2% | | 0.98 | 11.81 | 674.83 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7059.83 ± 4.5% | not timed | not timed | 615.61 ± 0.1% | 9.74 ± 0.1% | not timed | not timed | 7316.56 ± 4.5% | | 0.96 | 11.47 | 724.72 |
| imported/leipzig/tom-river | 2 | 6599.40 ± 1.4% | not timed | not timed | 5155.54 ± 0.1% | 31.03 ± 0.1% | not timed | not timed | 6615.48 ± 1.1% | | 1.00 | 1.28 | 212.70 |
| imported/leipzig/ing | 78424 | 601.25 ± 0.2% | not timed | not timed | 570.23 ± 0.1% | 28.17 ± 3.4% | not timed | not timed | 601.41 ± 0.6% | | 1.00 | 1.05 | 21.34 |
| imported/leipzig/ing-whitespace | 55248 | 1943.90 ± 0.8% | not timed | not timed | 2082.16 ± 0.6% | 20.61 ± 2.9% | not timed | not timed | 1945.39 ± 0.3% | | 1.00 | 0.93 | 94.32 |
| imported/leipzig/awyer-inn | 209 | 6360.60 ± 1.1% | not timed | not timed | 4288.02 ± 0.1% | 22.74 ± 0.1% | not timed | not timed | 6412.65 ± 0.9% | | 0.99 | 1.48 | 279.73 |
| imported/leipzig/quotes-bounded | 8886 | 2422.56 ± 0.4% | not timed | not timed | 3019.90 ± 0.3% | 38.27 ± 0.1% | not timed | not timed | 2424.71 ± 0.8% | | 1.00 | 0.80 | 63.29 |
| imported/leipzig/non-ascii-alternate | 2 | 13083.16 ± 0.8% | not timed | not timed | 5674.12 ± 0.1% | 50.62 ± 0.2% | not timed | not timed | 13105.16 ± 0.3% | | 1.00 | 2.31 | 258.46 |
| imported/leipzig/math-symbols | 69 | 1971.79 ± 0.4% | not timed | not timed | 614.73 ± 0.1% | 36.46 ± 0.0% | not timed | not timed | 1974.78 ± 0.7% | | 1.00 | 3.21 | 54.08 |
| imported/leipzig/bounded-strings-ending-z | 0 | 570.15 ± 1.2% | not timed | not timed | 615.17 ± 0.1% | 22.50 ± 0.1% | not timed | not timed | 568.62 ± 1.7% | | 1.00 | 0.93 | 25.34 |
| imported/lh3lh3-reb/uri | 17549 | 914.47 ± 0.4% | not timed | not timed | 1063.33 ± 0.2% | 28.41 ± 1.0% | not timed | not timed | 915.32 ± 0.1% | | 1.00 | 0.86 | 32.19 |
| imported/lh3lh3-reb/email | 15057 | 1313.98 ± 0.2% | not timed | not timed | 1153.84 ± 0.1% | 31.06 ± 2.4% | not timed | not timed | 1317.02 ± 0.1% | | 1.00 | 1.14 | 42.31 |
| imported/lh3lh3-reb/date | 668 | 1096.01 ± 0.2% | not timed | not timed | 1030.85 ± 0.1% | 51.54 ± 3.8% | not timed | not timed | 1098.11 ± 0.3% | | 1.00 | 1.06 | 21.27 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 655.55 ± 0.2% | not timed | not timed | 421.56 ± 0.1% | 15.84 ± 1.2% | not timed | not timed | 654.35 ± 0.2% | | 1.00 | 1.56 | 41.38 |
| imported/mariomka/email | 92 | 23355.80 ± 0.7% | not timed | not timed | 29243.99 ± 1.0% | 32.84 ± 0.1% | not timed | not timed | 23178.45 ± 0.6% | | 1.01 | 0.80 | 711.09 |
| imported/mariomka/uri | 5301 | 5616.12 ± 0.3% | not timed | not timed | 6083.22 ± 0.3% | 32.74 ± 0.4% | not timed | not timed | 5631.46 ± 0.2% | | 1.00 | 0.92 | 171.55 |
| imported/mariomka/ip | 5 | 2585.67 ± 2.6% | not timed | not timed | 2970.79 ± 0.1% | 21.09 ± 0.2% | not timed | not timed | 2579.67 ± 3.0% | | 1.00 | 0.87 | 122.58 |
| imported/rsc/no-exponential | 0 | 597.19 ± 0.2% | not timed | not timed | 319.85 ± 0.1% | 23.85 ± 0.1% | not timed | not timed | 596.78 ± 0.1% | | 1.00 | 1.87 | 25.03 |
| imported/rsc/literal | 1 | 2430.87 ± 1.8% | not timed | not timed | 1426.16 ± 6.0% | 187.70 ± 15.1% | not timed | not timed | 2427.08 ± 2.9% | | 1.00 | 1.70 | 12.95 |
| imported/rsc/not-literal | 2 | 888.21 ± 0.4% | not timed | not timed | 734.71 ± 0.3% | 46.34 ± 2.1% | not timed | not timed | 887.61 ± 9.4% | | 1.00 | 1.21 | 19.17 |
| imported/rsc/match-class | 1 | 1742.51 ± 0.2% | not timed | not timed | 1595.37 ± 0.4% | 58.71 ± 11.8% | not timed | not timed | 1745.35 ± 1.3% | | 1.00 | 1.09 | 29.68 |
| imported/rsc/match-class-in-range | 1 | 1748.02 ± 0.3% | not timed | not timed | 2217.30 ± 6.0% | 59.88 ± 5.7% | not timed | not timed | 1740.80 ± 1.2% | | 1.00 | 0.79 | 29.19 |
| imported/rsc/match-class-unicode | 1 | 556.00 ± 0.2% | not timed | not timed | 508.43 ± 0.3% | 72.69 ± 0.7% | not timed | not timed | 556.24 ± 0.2% | | 1.00 | 1.09 | 7.65 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1440.28 ± 0.1% | not timed | not timed | 946.22 ± 0.2% | 227.74 ± 1.2% | not timed | not timed | 1444.02 ± 0.2% | | 1.00 | 1.52 | 6.32 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21489.54 ± 0.1% | not timed | not timed | 14116.77 ± 0.2% | 3411.85 ± 1.1% | not timed | not timed | 21630.69 ± 0.2% | | 0.99 | 1.52 | 6.30 |
| imported/rsc/anchored-literal-short-match | 4 | 716.28 ± 1.1% | not timed | not timed | 492.87 ± 0.1% | 81.85 ± 11.3% | not timed | not timed | 720.62 ± 1.4% | | 0.99 | 1.45 | 8.75 |
| imported/rsc/anchored-literal-long-match | 4 | 10762.39 ± 1.3% | not timed | not timed | 7314.81 ± 0.1% | 1247.88 ± 12.4% | not timed | not timed | 10819.33 ± 2.1% | | 0.99 | 1.47 | 8.62 |
| imported/rsc/one-pass-short | 17 | 418.12 ± 0.9% | not timed | not timed | 219.56 ± 0.3% | 31.91 ± 11.3% | not timed | not timed | 416.27 ± 6.3% | | 1.00 | 1.90 | 13.10 |
| imported/rsc/one-pass-short-not | 17 | 280.79 ± 6.8% | not timed | not timed | 225.23 ± 0.2% | 31.14 ± 11.9% | not timed | not timed | 280.62 ± 2.0% | | 1.00 | 1.25 | 9.02 |
| imported/rsc/one-pass-long-prefix | 26 | 379.50 ± 1.7% | not timed | not timed | 287.82 ± 0.2% | 98.45 ± 11.4% | not timed | not timed | 385.00 ± 1.9% | | 0.99 | 1.32 | 3.85 |
| imported/rsc/one-pass-long-prefix-not | 26 | 384.23 ± 2.1% | not timed | not timed | 286.34 ± 0.4% | 64.13 ± 14.7% | not timed | not timed | 386.08 ± 2.3% | | 1.00 | 1.34 | 5.99 |
| imported/rsc/long-needle1 | 31 | 21867.65 ± 0.1% | not timed | not timed | 20154.31 ± 0.0% | 3.76 ± 0.1% | not timed | not timed | 21858.15 ± 0.1% | | 1.00 | 1.09 | 5813.43 |
| imported/rsc/long-needle2 | 31 | 22099.01 ± 0.1% | not timed | not timed | 216.06 ± 0.3% | 3.76 ± 0.2% | not timed | not timed | 22098.35 ± 0.2% | | 1.00 | 102.28 | 5875.25 |
| imported/rsc/easy0-32 | 26 | 1375.00 ± 2.5% | not timed | not timed | 1540.55 ± 4.1% | 149.10 ± 18.5% | not timed | not timed | 1377.38 ± 1.0% | | 1.00 | 0.89 | 9.22 |
| imported/rsc/easy0-1k | 26 | 12906.42 ± 1.6% | not timed | not timed | 12429.78 ± 2.0% | 2309.85 ± 12.8% | not timed | not timed | 12902.41 ± 0.8% | | 1.00 | 1.04 | 5.59 |
| imported/rsc/easy0-32k | 26 | 22722.72 ± 0.3% | not timed | not timed | 20260.66 ± 0.2% | 18829.15 ± 0.1% | not timed | not timed | 22712.35 ± 0.3% | | 1.00 | 1.12 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21357.88 ± 3.4% | not timed | not timed | 19479.71 ± 1.6% | 36613.83 ± 8.7% | not timed | not timed | 21447.91 ± 2.2% | | 1.00 | 1.10 | 0.58 |
| imported/rsc/easy1-32 | 19 | 802.62 ± 2.0% | not timed | not timed | 630.58 ± 0.1% | 131.99 ± 16.3% | not timed | not timed | 809.83 ± 1.9% | | 0.99 | 1.27 | 6.08 |
| imported/rsc/easy1-1k | 19 | 16460.55 ± 2.1% | not timed | not timed | 12930.74 ± 0.4% | 2469.46 ± 14.8% | not timed | not timed | 16566.62 ± 1.8% | | 0.99 | 1.27 | 6.67 |
| imported/rsc/easy1-32k | 19 | 515915.81 ± 2.1% | not timed | not timed | 403751.93 ± 0.2% | 20619.81 ± 23.7% | not timed | not timed | 521136.05 ± 0.1% | | 0.99 | 1.28 | 25.02 |
| imported/rsc/easy1-1mb | 19 | 16547623.43 ± 0.2% | not timed | not timed | 12933378.52 ± 0.2% | 36631.10 ± 6.0% | not timed | not timed | 16662407.13 ± 0.2% | | 0.99 | 1.28 | 451.74 |
| imported/rsc/medium-32 | 27 | 784.78 ± 7.3% | not timed | not timed | 638.93 ± 0.5% | 69.98 ± 0.7% | not timed | not timed | 775.46 ± 0.4% | | 1.01 | 1.23 | 11.22 |
| imported/rsc/medium-1k | 27 | 14018.06 ± 0.4% | not timed | not timed | 10789.88 ± 0.1% | 72.44 ± 0.1% | not timed | not timed | 13862.01 ± 0.2% | | 1.01 | 1.30 | 193.51 |
| imported/rsc/medium-32k | 27 | 436059.17 ± 0.5% | not timed | not timed | 351372.27 ± 0.2% | 48.64 ± 0.1% | not timed | not timed | 430764.65 ± 0.5% | | 1.01 | 1.24 | 8964.89 |
| imported/rsc/medium-1mb | 27 | 14052613.00 ± 0.2% | not timed | not timed | 11338573.75 ± 0.2% | 48.55 ± 0.4% | not timed | not timed | 13861535.39 ± 0.2% | | 1.01 | 1.24 | 289457.60 |
| imported/rsc/hard-32 | 58 | 423.23 ± 0.2% | not timed | not timed | 367.46 ± 0.1% | 49.74 ± 9.1% | not timed | not timed | 423.84 ± 0.2% | | 1.00 | 1.15 | 8.51 |
| imported/rsc/hard-1k | 27 | 13671.65 ± 0.1% | not timed | not timed | 11555.42 ± 0.2% | 40.76 ± 0.2% | not timed | not timed | 13613.47 ± 0.2% | | 1.00 | 1.18 | 335.42 |
| imported/rsc/hard-32k | 27 | 426830.63 ± 0.1% | not timed | not timed | 360691.44 ± 0.1% | 29.42 ± 0.1% | not timed | not timed | 425113.61 ± 0.2% | | 1.00 | 1.18 | 14508.07 |
| imported/rsc/hard-1mb | 51 | 8456129.69 ± 0.1% | not timed | not timed | 7282242.50 ± 0.1% | 29.46 ± 0.1% | not timed | not timed | 8427570.48 ± 0.3% | | 1.00 | 1.16 | 287076.78 |
| imported/rsc/reallyhard0-32 | 58 | 269.21 ± 2.1% | not timed | not timed | 222.33 ± 0.2% | 49.82 ± 7.1% | not timed | not timed | 270.00 ± 0.1% | | 1.00 | 1.21 | 5.40 |
| imported/rsc/reallyhard0-1k | 27 | 590.99 ± 0.2% | not timed | not timed | 582.67 ± 0.2% | 40.63 ± 0.2% | not timed | not timed | 588.27 ± 0.2% | | 1.00 | 1.01 | 14.55 |
| imported/rsc/reallyhard0-32k | 27 | 609.78 ± 0.3% | not timed | not timed | 617.62 ± 0.0% | 28.84 ± 0.1% | not timed | not timed | 606.92 ± 0.1% | | 1.00 | 0.99 | 21.14 |
| imported/rsc/reallyhard0-1mb | 51 | 567.17 ± 0.7% | not timed | not timed | 617.42 ± 0.0% | 29.46 ± 0.1% | not timed | not timed | 566.44 ± 1.5% | | 1.00 | 0.92 | 19.25 |
| imported/rsc/reallyreallyhard0-32 | 47 | 295.27 ± 5.3% | not timed | not timed | 196.32 ± 0.5% | 60.94 ± 7.8% | not timed | not timed | 294.99 ± 2.0% | | 1.00 | 1.50 | 4.85 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6948.53 ± 0.1% | not timed | not timed | 5901.37 ± 0.3% | 33.86 ± 4.2% | not timed | not timed | 6971.10 ± 0.1% | | 1.00 | 1.18 | 205.22 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21789.12 ± 0.0% | not timed | not timed | 19219.90 ± 0.0% | 24.71 ± 1.3% | not timed | not timed | 21808.77 ± 0.1% | | 1.00 | 1.13 | 881.72 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 20628.67 ± 1.9% | not timed | not timed | 19062.23 ± 1.6% | 24.58 ± 3.4% | not timed | not timed | 20659.52 ± 1.6% | | 1.00 | 1.08 | 839.08 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 287.65 ± 1.9% | not timed | not timed | 214.38 ± 0.7% | 60.22 ± 14.4% | not timed | not timed | 287.69 ± 1.7% | | 1.00 | 1.34 | 4.78 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5933.63 ± 0.3% | not timed | not timed | 6219.52 ± 0.1% | 34.47 ± 0.5% | not timed | not timed | 5930.68 ± 0.1% | | 1.00 | 0.95 | 172.14 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 20955.50 ± 0.4% | not timed | not timed | 19193.30 ± 0.2% | 25.06 ± 4.4% | not timed | not timed | 21116.91 ± 0.4% | | 0.99 | 1.09 | 836.11 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20560.39 ± 2.6% | not timed | not timed | 19128.71 ± 2.4% | 25.10 ± 0.4% | not timed | not timed | 20495.89 ± 1.4% | | 1.00 | 1.07 | 819.03 |
| imported/sherlock/name-sherlock | 776 | 19592.44 ± 2.1% | not timed | not timed | 18584.50 ± 0.4% | 10141.25 ± 27.9% | not timed | not timed | 19589.74 ± 1.5% | | 1.00 | 1.05 | 1.93 |
| imported/sherlock/name-holmes | 2766 | 14608.54 ± 1.3% | not timed | not timed | 15480.38 ± 0.3% | 3104.10 ± 16.0% | not timed | not timed | 14735.06 ± 1.6% | | 0.99 | 0.94 | 4.71 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19552.89 ± 1.4% | not timed | not timed | 18462.43 ± 0.4% | 8097.33 ± 20.1% | not timed | not timed | 19547.44 ± 1.8% | | 1.00 | 1.06 | 2.41 |
| imported/sherlock/name-sherlock-casei | 816 | 15159.95 ± 0.3% | not timed | not timed | 4008.98 ± 0.2% | 32.51 ± 0.7% | not timed | not timed | 15147.11 ± 0.2% | | 1.00 | 3.78 | 466.31 |
| imported/sherlock/name-holmes-casei | 2802 | 9133.09 ± 3.4% | not timed | not timed | 3304.03 ± 0.1% | 37.56 ± 0.3% | not timed | not timed | 9147.93 ± 1.3% | | 1.00 | 2.76 | 243.19 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12069.93 ± 0.4% | not timed | not timed | 3931.07 ± 0.3% | 32.58 ± 0.1% | not timed | not timed | 12073.33 ± 0.2% | | 1.00 | 3.07 | 370.44 |
| imported/sherlock/name-whitespace | 1461 | 15171.97 ± 6.4% | not timed | not timed | 14434.33 ± 0.2% | 7067.83 ± 29.7% | not timed | not timed | 15199.00 ± 5.7% | | 1.00 | 1.05 | 2.15 |
| imported/sherlock/name-alt1 | 1142 | 11597.89 ± 0.2% | not timed | not timed | 16451.75 ± 0.8% | 4183.32 ± 19.6% | not timed | not timed | 11587.55 ± 2.0% | | 1.00 | 0.70 | 2.77 |
| imported/sherlock/name-alt2 | 3542 | 8826.41 ± 0.4% | not timed | not timed | 3828.33 ± 0.1% | 31.18 ± 0.1% | not timed | not timed | 8808.56 ± 0.5% | | 1.00 | 2.31 | 283.12 |
| imported/sherlock/name-alt3 | 4507 | 5525.29 ± 0.6% | not timed | not timed | 3629.33 ± 0.1% | 9.95 ± 2.2% | not timed | not timed | 5532.49 ± 0.3% | | 1.00 | 1.52 | 555.07 |
| imported/sherlock/name-alt3-casei | 4593 | 1524.56 ± 2.5% | not timed | not timed | 285.27 ± 0.3% | 6.48 ± 0.2% | not timed | not timed | 1523.38 ± 1.9% | | 1.00 | 5.34 | 235.09 |
| imported/sherlock/name-alt4 | 3686 | 6410.66 ± 0.2% | not timed | not timed | 3756.47 ± 0.2% | 31.36 ± 0.3% | not timed | not timed | 6398.49 ± 0.5% | | 1.00 | 1.71 | 204.42 |
| imported/sherlock/name-alt4-casei | 4254 | 2794.66 ± 2.0% | not timed | not timed | 2563.96 ± 0.2% | 19.92 ± 0.4% | not timed | not timed | 2793.33 ± 1.3% | | 1.00 | 1.09 | 140.31 |
| imported/sherlock/name-alt5 | 4028 | 6351.91 ± 0.3% | not timed | not timed | 3741.19 ± 0.1% | 21.76 ± 0.1% | not timed | not timed | 6356.50 ± 0.4% | | 1.00 | 1.70 | 291.96 |
| imported/sherlock/name-alt5-casei | 4104 | 3462.08 ± 1.8% | not timed | not timed | 2228.83 ± 0.1% | 14.39 ± 0.1% | not timed | not timed | 3471.26 ± 0.7% | | 1.00 | 1.55 | 240.58 |
| imported/sherlock/no-match-uncommon | 0 | 21710.17 ± 0.3% | not timed | not timed | 19590.09 ± 0.7% | 36650.12 ± 0.4% | not timed | not timed | 21745.79 ± 0.3% | | 1.00 | 1.11 | 0.59 |
| imported/sherlock/no-match-common | 0 | 19395.87 ± 0.7% | not timed | not timed | 19672.55 ± 0.7% | 1280.30 ± 0.3% | not timed | not timed | 19404.29 ± 0.1% | | 1.00 | 0.99 | 15.15 |
| imported/sherlock/no-match-really-common | 0 | 15108.00 ± 0.5% | not timed | not timed | 18772.14 ± 0.7% | 1279.12 ± 1.1% | not timed | not timed | 15129.89 ± 0.2% | | 1.00 | 0.80 | 11.81 |
| imported/sherlock/the-lower | 21654 | 2226.03 ± 0.3% | not timed | not timed | 2328.55 ± 0.5% | 243.05 ± 15.6% | not timed | not timed | 2231.59 ± 1.4% | | 1.00 | 0.96 | 9.16 |
| imported/sherlock/the-upper | 2223 | 12253.10 ± 1.7% | not timed | not timed | 13551.01 ± 0.6% | 2570.35 ± 22.7% | not timed | not timed | 12239.35 ± 1.3% | | 1.00 | 0.90 | 4.77 |
| imported/sherlock/the-casei | 23961 | 1919.39 ± 0.3% | not timed | not timed | 1315.71 ± 0.5% | 34.63 ± 34.8% | not timed | not timed | 1916.51 ± 1.0% | | 1.00 | 1.46 | 55.42 |
| imported/sherlock/everything-greedy | 581881 | 279.54 ± 0.9% | not timed | not timed | 165.36 ± 0.2% | 28.85 ± 35.2% | not timed | not timed | 279.96 ± 1.1% | | 1.00 | 1.69 | 9.69 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.81 ± 0.1% | not timed | not timed | 211.69 ± 0.5% | 33.03 ± 0.3% | not timed | not timed | 491.44 ± 0.1% | | 1.00 | 2.33 | 14.92 |
| imported/sherlock/letters | 447175 | 60.99 ± 0.5% | not timed | not timed | 32.25 ± 0.1% | 6.68 ± 2.6% | not timed | not timed | 61.08 ± 0.3% | | 1.00 | 1.89 | 9.13 |
| imported/sherlock/letters-upper | 14180 | 447.24 ± 1.2% | not timed | not timed | 366.78 ± 0.1% | 29.62 ± 21.6% | not timed | not timed | 451.17 ± 0.1% | | 0.99 | 1.22 | 15.10 |
| imported/sherlock/letters-lower | 432995 | 62.01 ± 1.3% | not timed | not timed | 32.98 ± 0.1% | 5.25 ± 32.6% | not timed | not timed | 62.28 ± 1.0% | | 1.00 | 1.88 | 11.81 |
| imported/sherlock/words | 447639 | 111.12 ± 1.9% | not timed | not timed | 81.33 ± 0.2% | 13.91 ± 6.0% | not timed | not timed | 110.87 ± 0.5% | | 1.00 | 1.37 | 7.99 |
| imported/sherlock/before-holmes | 4073 | 10328.05 ± 0.6% | not timed | not timed | 8440.50 ± 0.1% | 24.00 ± 1.7% | not timed | not timed | 10336.37 ± 0.5% | | 1.00 | 1.22 | 430.29 |
| imported/sherlock/before-after-holmes | 2593 | 9761.51 ± 0.8% | not timed | not timed | 9463.41 ± 0.2% | 23.91 ± 1.5% | not timed | not timed | 9774.79 ± 0.6% | | 1.00 | 1.03 | 408.24 |
| imported/sherlock/holmes-cochar-watson | 150 | 5243.87 ± 0.3% | not timed | not timed | 3426.04 ± 0.1% | 30.98 ± 0.1% | not timed | not timed | 5226.80 ± 0.7% | | 1.00 | 1.53 | 169.24 |
| imported/sherlock/holmes-coword-watson | 14309 | 1265.97 ± 6.1% | not timed | not timed | 1123.22 ± 0.3% | 6.79 ± 0.3% | not timed | not timed | 1265.19 ± 6.0% | | 1.00 | 1.13 | 186.42 |
| imported/sherlock/quotes | 14437 | 1460.17 ± 0.5% | not timed | not timed | 1756.85 ± 1.0% | 35.09 ± 0.3% | not timed | not timed | 1468.61 ± 0.4% | | 0.99 | 0.83 | 41.61 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17172.54 ± 0.4% | not timed | not timed | 16105.15 ± 0.2% | 36.80 ± 0.1% | not timed | not timed | 17107.04 ± 0.4% | | 1.00 | 1.07 | 466.61 |
| imported/sherlock/word-ending-n | 35297 | 478.57 ± 0.9% | not timed | not timed | 407.90 ± 0.1% | 23.58 ± 20.8% | not timed | not timed | 477.53 ± 0.3% | | 1.00 | 1.17 | 20.30 |
| imported/sherlock/repeated-class-negation | 2130 | 12319.00 ± 1.0% | not timed | not timed | 10950.35 ± 0.6% | 11.59 ± 0.4% | not timed | not timed | 12288.92 ± 0.8% | | 1.00 | 1.12 | 1062.58 |
| imported/sherlock/ing-suffix | 20547 | 562.09 ± 0.2% | not timed | not timed | 517.49 ± 0.1% | 28.92 ± 0.1% | not timed | not timed | 562.94 ± 0.2% | | 1.00 | 1.09 | 19.44 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1655.69 ± 0.3% | not timed | not timed | 2102.58 ± 0.3% | 20.51 ± 0.2% | not timed | not timed | 1655.25 ± 0.3% | | 1.00 | 0.79 | 80.71 |
| opt/accelerate/whole-line | 239963 | 458.08 ± 0.2% | not timed | not timed | 373.70 ± 0.2% | 92.43 ± 16.3% | not timed | not timed | 457.43 ± 0.3% | | 1.00 | 1.23 | 4.96 |
| opt/accelerate/non-dna | 16745 | 420.77 ± 1.7% | not timed | not timed | 398.57 ± 0.2% | 29.65 ± 13.7% | not timed | not timed | 423.17 ± 0.3% | | 0.99 | 1.06 | 14.19 |
| opt/backtrack/words-english | 40536 | 130.04 ± 0.9% | not timed | not timed | 94.23 ± 0.2% | 19.86 ± 8.5% | not timed | not timed | 130.20 ± 1.7% | | 1.00 | 1.38 | 6.55 |
| opt/fixed-length/too-small-ascii | 0 | 1322.41 ± 0.8% | not timed | not timed | 691.93 ± 1.5% | 80.17 ± 0.8% | not timed | not timed | 1322.84 ± 0.3% | | 1.00 | 1.91 | 16.49 |
| opt/fixed-length/too-big-ascii | 0 | 10453.58 ± 0.5% | not timed | not timed | 5735.35 ± 0.8% | 127.17 ± 0.4% | not timed | not timed | 10464.00 ± 0.6% | | 1.00 | 1.82 | 82.20 |
| opt/fixed-length/go33484-1 | 0 | 2018140.32 ± 0.4% | not timed | not timed | 1099453.96 ± 0.2% | 61673.76 ± 0.5% | not timed | not timed | 1997795.33 ± 0.3% | | 1.01 | 1.84 | 32.72 |
| opt/fixed-length/go33484-2 | 0 | 2012641.16 ± 0.3% | not timed | not timed | 1099778.38 ± 0.4% | 32171.87 ± 2.0% | not timed | not timed | 1996969.51 ± 0.4% | | 1.01 | 1.83 | 62.56 |
| opt/fixed-length/go33484-3 | 0 | 201464.94 ± 0.7% | not timed | not timed | 110080.09 ± 0.4% | 763.40 ± 1.0% | not timed | not timed | 199528.64 ± 1.2% | | 1.01 | 1.83 | 263.90 |
| opt/literal-alt/one-pattern | 1 | 559.35 ± 12.5% | not timed | not timed | 544.09 ± 0.1% | 0.39 ± 0.9% | not timed | not timed | 555.88 ± 1.3% | | 1.01 | 1.03 | 1419.87 |
| opt/onepass/fn-predicate | 916 | 379.49 ± 0.5% | not timed | not timed | 337.95 ± 0.2% | 199.91 ± 15.5% | not timed | not timed | 377.33 ± 0.8% | | 1.01 | 1.12 | 1.90 |
| opt/onepass/first-three-words-english | 35128 | 181.96 ± 6.4% | not timed | not timed | 201.95 ± 0.2% | 83.21 ± 11.3% | not timed | not timed | 183.76 ± 8.5% | | 0.99 | 0.90 | 2.19 |
| opt/prefilter/literal-english | 1 | 18677.00 ± 0.3% | not timed | not timed | 18587.23 ± 0.4% | 17026.68 ± 1.0% | not timed | not timed | 18718.65 ± 0.3% | | 1.00 | 1.00 | 1.10 |
| opt/prefilter/literal-casei-english | 1 | 13317.06 ± 0.3% | not timed | not timed | 4317.70 ± 0.0% | 32.71 ± 0.5% | not timed | not timed | 13327.14 ± 0.4% | | 1.00 | 3.08 | 407.12 |
| opt/prefilter/literal-russian | 1 | 21596.91 ± 0.8% | not timed | not timed | 20087.23 ± 0.3% | 3332.51 ± 0.3% | not timed | not timed | 21504.75 ± 0.7% | | 1.00 | 1.08 | 6.48 |
| opt/prefilter/literal-casei-russian | 1 | 8592.75 ± 0.4% | not timed | not timed | 3893.88 ± 0.1% | 31.75 ± 0.8% | not timed | not timed | 8569.23 ± 0.4% | | 1.00 | 2.21 | 270.67 |
| opt/prefilter/rust-functions | 948 | 6823.04 ± 0.4% | not timed | not timed | 8919.85 ± 0.5% | 1837.08 ± 0.7% | not timed | not timed | 6821.23 ± 0.3% | | 1.00 | 0.76 | 3.71 |
| opt/reverse-anchored/word-end | 1 | 29608665.23 ± 0.3% | not timed | not timed | 21461162.24 ± 0.1% | 49.91 ± 0.1% | not timed | not timed | 29615177.90 ± 0.1% | | 1.00 | 1.38 | 593239.38 |
| opt/reverse-inner/holmes | 2593 | 9768.67 ± 1.0% | not timed | not timed | 9449.69 ± 0.4% | 24.14 ± 0.6% | not timed | not timed | 9758.91 ± 0.7% | | 1.00 | 1.03 | 404.72 |
| opt/reverse-inner/email | 47 | 36092.93 ± 1.3% | not timed | not timed | 44975.88 ± 0.8% | 32.21 ± 0.5% | not timed | not timed | 36178.75 ± 0.6% | | 1.00 | 0.80 | 1120.61 |
| opt/reverse-inner/factored-prefix | 3542 | 600.93 ± 0.1% | not timed | not timed | 597.48 ± 0.0% | 11.97 ± 0.1% | not timed | not timed | 601.71 ± 0.1% | | 1.00 | 1.01 | 50.20 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20889.91 ± 0.2% | not timed | not timed | 617.03 ± 0.1% | 75.11 ± 0.2% | not timed | not timed | 20540.08 ± 0.4% | | 1.02 | 33.86 | 278.14 |
| opt/reverse-inner/no-quadratic-forward | 0 | 639.79 ± 3.9% | not timed | not timed | 287.99 ± 0.2% | 24.85 ± 0.1% | not timed | not timed | 662.60 ± 4.7% | | 0.97 | 2.22 | 25.74 |
| opt/reverse-suffix/holmes | 4073 | 10333.71 ± 0.6% | not timed | not timed | 8417.94 ± 0.2% | 23.99 ± 1.1% | not timed | not timed | 10347.54 ± 0.3% | | 1.00 | 1.23 | 430.81 |
| opt/reverse-suffix/no-quadratic | 0 | 20542.26 ± 0.1% | not timed | not timed | 618.63 ± 0.3% | 75.09 ± 0.1% | not timed | not timed | 20795.37 ± 0.1% | | 0.99 | 33.21 | 273.57 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.92 ± 2.8% | not timed | not timed | 132.05 ± 0.1% | 12.80 ± 14.2% | not timed | not timed | 158.78 ± 1.8% | | 1.01 | 1.21 | 12.50 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 159.27 ± 2.0% | not timed | not timed | 130.70 ± 0.2% | 12.81 ± 12.5% | not timed | not timed | 158.67 ± 0.5% | | 1.00 | 1.22 | 12.43 |
| reported/i1095-word-repetition/unicode-search | 512 | 205.20 ± 23.4% | not timed | not timed | 0.55 ± 0.2% | 112.92 ± 0.7% | not timed | not timed | 199.09 ± 22.0% | | 1.03 | 371.70 | 1.82 |
| reported/i1095-word-repetition/ascii-search | 256 | 322.94 ± 0.3% | not timed | not timed | 293.41 ± 0.1% | 95.36 ± 8.9% | not timed | not timed | 323.18 ± 3.2% | | 1.00 | 1.10 | 3.39 |
| reported/i13-subset-regex/original-ascii | 4094 | 10155.32 ± 1.3% | not timed | not timed | 4541.28 ± 0.3% | 11.49 ± 0.3% | not timed | not timed | 10262.21 ± 1.5% | | 0.99 | 2.24 | 883.59 |
| reported/i13-subset-regex/original-unicode | 4094 | 10169.43 ± 1.4% | not timed | not timed | 253.41 ± 3.0% | 11.50 ± 0.3% | not timed | not timed | 10253.95 ± 1.6% | | 0.99 | 40.13 | 883.99 |
| reported/i13-subset-regex/big-ascii | 1955 | 9661.70 ± 2.8% | not timed | not timed | 68.34 ± 3.6% | 9.84 ± 0.2% | not timed | not timed | 9838.57 ± 3.0% | | 0.98 | 141.38 | 982.20 |
| reported/i13-subset-regex/big-unicode | 1955 | 9615.15 ± 3.0% | not timed | not timed | 12.22 ± 55.0% | 9.82 ± 0.1% | not timed | not timed | 9728.58 ± 2.7% | | 0.99 | 786.87 | 979.12 |
| reported/i13-subset-regex/huge-ascii | 55 | 9203.53 ± 2.7% | not timed | not timed | 11.04 ± 0.0% | 8.76 ± 0.2% | not timed | not timed | 9247.52 ± 2.7% | | 1.00 | 833.35 | 1051.14 |
| reported/i13-subset-regex/huge-unicode | 55 | 9135.59 ± 2.5% | not timed | not timed | 11.05 ± 0.3% | 8.75 ± 0.1% | not timed | not timed | 9231.74 ± 2.7% | | 0.99 | 826.92 | 1043.49 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.86 ± 0.1% | not timed | not timed | 11.05 ± 0.1% | 8.75 ± 1.0% | not timed | not timed | 5.88 ± 0.0% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.83 ± 0.0% | not timed | not timed | 10.99 ± 0.4% | 8.76 ± 0.3% | not timed | not timed | 5.86 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 488.32 ± 0.2% | not timed | not timed | 104.23 ± 0.1% | 6.56 ± 0.2% | not timed | not timed | 488.56 ± 0.3% | | 1.00 | 4.68 | 74.43 |
| reported/i787-keywords/opt-ascii | 5674 | 488.32 ± 0.2% | not timed | not timed | 275.61 ± 0.2% | 10.26 ± 0.2% | not timed | not timed | 488.67 ± 0.3% | | 1.00 | 1.77 | 47.58 |
| slow/quadratic-regex-1x | 100 | 7.20 ± 0.2% | not timed | not timed | 4.97 ± 0.1% | 0.05 ± 0.3% | not timed | not timed | 7.21 ± 0.2% | | 1.00 | 1.45 | 145.64 |
| slow/quadratic-regex-2x | 199 | 3.45 ± 0.2% | not timed | not timed | 2.75 ± 0.1% | 0.01 ± 0.2% | not timed | not timed | 3.45 ± 0.2% | | 1.00 | 1.26 | 270.98 |
| slow/quadratic-haystack-1x | 100 | 22.39 ± 6.9% | not timed | not timed | 10.04 ± 0.2% | 1.02 ± 12.4% | not timed | not timed | 22.62 ± 1.8% | | 0.99 | 2.23 | 22.02 |
| slow/quadratic-haystack-2x | 200 | 20.01 ± 1.1% | not timed | not timed | 5.55 ± 0.2% | 0.55 ± 0.8% | not timed | not timed | 20.01 ± 6.8% | | 1.00 | 3.61 | 36.65 |
| unicode/codepoints/any-one | 1112064 | 288.13 ± 0.4% | not timed | not timed | 175.25 ± 0.0% | 18.61 ± 2.6% | not timed | not timed | 288.38 ± 0.5% | | 1.00 | 1.64 | 15.49 |
| unicode/codepoints/any-all | 4382592 | 287.47 ± 0.1% | not timed | not timed | 246.99 ± 0.1% | 117.38 ± 0.2% | not timed | not timed | 288.28 ± 0.2% | | 1.00 | 1.16 | 2.45 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.73 ± 1.0% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 599.94 ± 1.2% | not timed | not timed | 616.80 ± 0.3% | 135.45 ± 0.2% | not timed | not timed | 600.71 ± 1.1% | | 1.00 | 0.97 | 4.43 |
| unicode/overlapping-words/ascii | 6156 | 44.92 ± 0.2% | not timed | not timed | 38.63 ± 0.1% | 3.96 ± 0.3% | not timed | not timed | 44.89 ± 0.3% | | 1.00 | 1.16 | 11.34 |
| unicode/overlapping-words/english | 6156 | 18.11 ± 0.2% | not timed | not timed | 4.47 ± 0.1% | 2.35 ± 0.7% | not timed | not timed | 17.33 ± 0.2% | | 1.05 | 4.05 | 7.69 |
| unicode/overlapping-words/russian | 5710 | 8.95 ± 10.1% | not timed | not timed | 4.14 ± 0.1% | 6.34 ± 8.9% | not timed | not timed | 6.80 ± 0.8% | | 1.32 | 2.16 | 1.41 |
| unicode/word/boundary-any-english | 450561 | 125.17 ± 6.9% | not timed | not timed | 81.46 ± 0.1% | 12.22 ± 24.0% | not timed | not timed | 126.81 ± 1.0% | | 0.99 | 1.54 | 10.24 |
| unicode/word/boundary-long-english | 3466 | 615.28 ± 0.2% | not timed | not timed | 603.29 ± 0.1% | 32.47 ± 0.8% | not timed | not timed | 615.60 ± 0.4% | | 1.00 | 1.02 | 18.95 |
| unicode/word/around-holmes-english | 27 | 17283.88 ± 0.5% | not timed | not timed | 18330.27 ± 0.6% | 22.16 ± 1.0% | not timed | not timed | 17259.42 ± 0.9% | | 1.00 | 0.94 | 779.88 |
| wild/bibleref/long | 874 | 568.50 ± 0.2% | not timed | not timed | 584.16 ± 0.1% | 6.84 ± 0.2% | not timed | not timed | 568.47 ± 0.1% | | 1.00 | 0.97 | 83.14 |
| wild/bibleref/short | 30 | 28.84 ± 1.2% | not timed | not timed | 30.93 ± 0.2% | 14.83 ± 15.8% | not timed | not timed | 28.82 ± 7.3% | | 1.00 | 0.93 | 1.94 |
| wild/bibleref/line | 874 | 394.19 ± 1.6% | not timed | not timed | 213.12 ± 0.1% | 9.23 ± 8.0% | not timed | not timed | 393.58 ± 0.1% | | 1.00 | 1.85 | 42.69 |
| wild/caddy/caddy | 6 | 409.62 ± 2.6% | not timed | not timed | 247.76 ± 0.0% | 69.70 ± 13.9% | not timed | not timed | 415.10 ± 0.2% | | 0.99 | 1.65 | 5.88 |
| wild/dot-star-capture/rust-src-tools | 6 | 1052.55 ± 0.3% | not timed | not timed | 348.16 ± 0.3% | 13.49 ± 0.3% | not timed | not timed | 1052.35 ± 0.4% | | 1.00 | 3.02 | 78.03 |
| wild/ruff/noqa | 84 | 440.65 ± 0.3% | not timed | not timed | 461.06 ± 0.2% | 19.54 ± 2.1% | not timed | not timed | 439.52 ± 1.4% | | 1.00 | 0.96 | 22.55 |
| wild/ruff/unnecessary-coding-comment | 16 | 975.41 ± 0.4% | not timed | not timed | 701.70 ± 0.1% | 136.63 ± 10.9% | not timed | not timed | 973.43 ± 0.5% | | 1.00 | 1.39 | 7.14 |
| wild/ruff/string-quote-prefix | 2972 | 1420.82 ± 0.5% | not timed | not timed | 438.02 ± 0.1% | 319.70 ± 25.3% | not timed | not timed | 1421.04 ± 0.5% | | 1.00 | 3.24 | 4.44 |
| wild/ruff/space-around-operator | 1224378 | 222.06 ± 1.6% | not timed | not timed | 186.44 ± 0.2% | 18.45 ± 1.7% | not timed | not timed | 222.28 ± 1.8% | | 1.00 | 1.19 | 12.03 |
| wild/ruff/shebang | 282 | 1021.93 ± 0.4% | not timed | not timed | 328.51 ± 0.1% | 112.31 ± 9.5% | not timed | not timed | 1021.80 ± 0.4% | | 1.00 | 3.11 | 9.10 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13634.58 ± 1.0% | not timed | not timed | 13877.99 ± 0.3% | 6949.36 ± 0.6% | not timed | not timed | 13625.14 ± 0.1% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12921.07 ± 0.7% | not timed | not timed | 13398.16 ± 0.5% | 6444.87 ± 1.2% | not timed | not timed | 12943.37 ± 0.2% | | 1.00 | 0.96 | 2.00 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12714.85 ± 1.4% | not timed | not timed | 13673.54 ± 0.5% | 6686.72 ± 1.1% | not timed | not timed | 12719.18 ± 0.2% | | 1.00 | 0.93 | 1.90 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9780.03 ± 0.2% | not timed | not timed | 13592.92 ± 0.2% | 6800.28 ± 1.1% | not timed | not timed | 9783.95 ± 0.2% | | 1.00 | 0.72 | 1.44 |
| wild/url/search | 234965 | 469.04 ± 0.6% | not timed | not timed | 65.74 ± 0.7% | 2.24 ± 0.9% | not timed | not timed | 470.43 ± 0.4% | | 1.00 | 7.14 | 209.79 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 8.2% | not timed | not timed | 0.01 ± 1.0% | 0.01 ± 18.5% | not timed | not timed | 0.03 ± 58.8% | | 0.98 | 2.96 | 3.48 |
| dictionary/compile/english-15 | 1 | 0.35 ± 0.5% | not timed | not timed | 0.07 ± 1.6% | 0.10 ± 13.5% | not timed | not timed | 0.35 ± 31.3% | | 1.00 | 4.94 | 3.42 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 1.3% | not timed | not timed | 0.02 ± 2.0% | 36.77 ± 5.1% | not timed | not timed | 0.23 ± 1.4% | | 1.03 | 11.96 | 0.0063 |
| reported/i1095-word-repetition/ascii-compile | 1 | 45.66 ± 18.9% | not timed | not timed | 11.54 ± 0.3% | 62.65 ± 23.1% | not timed | not timed | 46.08 ± 1.7% | | 0.99 | 3.96 | 0.73 |
| reported/i787-keywords/compile | 1 | 35.97 ± 2.3% | not timed | not timed | 2.12 ± 0.5% | 17.70 ± 25.4% | not timed | not timed | 35.96 ± 1.2% | | 1.00 | 16.94 | 2.03 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 349.12 ± 2.8% | not timed | not timed | 121.29 ± 0.2% | 526.73 ± 23.8% | not timed | not timed | 345.64 ± 2.3% | | 1.01 | 2.88 | 0.66 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.28 ± 1.8% | not timed | not timed | 4.10 ± 0.8% | 46.40 ± 4.0% | not timed | not timed | 45.88 ± 1.8% | | 0.99 | 11.04 | 0.98 |
| unicode/compile/one-letter | 53 | 6.42 ± 3.2% | not timed | not timed | 4.58 ± 0.4% | 70.93 ± 18.0% | not timed | not timed | 6.44 ± 2.9% | | 1.00 | 1.40 | 0.0905 |
| unicode/compile/fifty-letters | 1 | 1.03 ± 11.6% | not timed | not timed | 0.10 ± 0.6% | 68.66 ± 10.7% | not timed | not timed | 1.04 ± 13.3% | | 0.99 | 10.28 | 0.0150 |
| unicode/compile/fifty-letters-ascii | 1 | 215.92 ± 11.6% | not timed | not timed | 52.41 ± 0.2% | 207.78 ± 20.0% | not timed | not timed | 216.05 ± 6.5% | | 1.00 | 4.12 | 1.04 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 341.42 ± 5.3% | not timed | not timed | 46.89 ± 1.0% | 710.32 ± 27.8% | not timed | not timed | 337.06 ± 1.7% | | 1.01 | 7.28 | 0.48 |
| unicode/compile/match-every-line-ascii | 4 | 587.79 ± 12.2% | not timed | not timed | 144.12 ± 0.2% | 690.47 ± 27.2% | not timed | not timed | 588.66 ± 1.8% | | 1.00 | 4.08 | 0.85 |
| unicode/compile/negated-class-matches-codepoint | 1 | 287.83 ± 12.0% | not timed | not timed | 51.05 ± 0.3% | 1412.48 ± 19.9% | not timed | not timed | 288.31 ± 11.4% | | 1.00 | 5.64 | 0.20 |
| wild/bibleref/compile | 3 | 5.67 ± 1.6% | not timed | not timed | 1.91 ± 1.2% | 32.59 ± 7.4% | not timed | not timed | 5.71 ± 2.3% | | 0.99 | 2.98 | 0.17 |
| wild/url/compile | 1 | 0.49 ± 13.4% | not timed | not timed | 0.15 ± 0.7% | 0.46 ± 37.0% | not timed | not timed | 0.56 ± 14.8% | | 0.88 | 3.40 | 1.07 |

