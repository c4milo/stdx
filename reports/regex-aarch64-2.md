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
| literal: a word | 217 | 18894.51 ± 4.0% | 10593.83 ± 0.9% | 29.30 ± 0.3% | 17713.30 ± 4.6% | 9029.64 ± 9.5% | 17.57 ± 0.2% | 86.68 ± 0.3% | 18893.39 ± 4.2% | 1.78 | 1.00 | 1.07 | 2.09 |
| literal: a word that is not there | 0 | 21079.10 ± 3.1% | 9761.10 ± 0.8% | 28.71 ± 0.3% | 19213.78 ± 2.9% | 27791.34 ± 5.3% | 17.30 ± 0.4% | 83.16 ± 0.2% | 20838.68 ± 3.0% | 2.16 | 1.01 | 1.10 | 0.76 |
| literal: one of four words | 661 | 6383.05 ± 0.5% | 1772.76 ± 0.6% | 15.69 ± 0.3% | 3948.22 ± 0.4% | 21.88 ± 0.3% | 5.30 ± 0.2% | 6.72 ± 0.2% | 6390.39 ± 0.3% | 3.60 | 1.00 | 1.62 | 291.66 |
| literal: a word in any case | 217 | 14163.84 ± 0.6% | 1909.63 ± 0.5% | 22.01 ± 0.2% | 3957.49 ± 0.8% | 38.07 ± 2.7% | refused | differs | 14197.76 ± 1.2% | 7.42 | 1.00 | 3.58 | 372.08 |
| literal: an href attribute | 33 | 15110.50 ± 0.5% | 617.14 ± 0.1% | 27.20 ± 0.4% | 16438.47 ± 2.6% | 2247.46 ± 4.5% | 13.32 ± 0.4% | 75.82 ± 0.2% | 15216.69 ± 1.1% | 24.48 | 0.99 | 0.92 | 6.72 |
| literal: a word, second text | 123 | 19250.66 ± 1.2% | 4558.45 ± 0.2% | 28.84 ± 0.3% | 17928.62 ± 2.7% | 7525.19 ± 3.1% | 19.74 ± 0.8% | 69.76 ± 0.3% | 19316.48 ± 1.8% | 4.22 | 1.00 | 1.07 | 2.56 |
| class: two capitalized words | 1331 | 1150.54 ± 0.5% | 608.59 ± 0.2% | 27.20 ± 0.5% | 586.18 ± 0.3% | 40.51 ± 2.9% | 14.87 ± 0.4% | 69.06 ± 0.2% | 1151.69 ± 0.7% | 1.89 | 1.00 | 1.96 | 28.40 |
| class: a word that ends in ing | 3399 | 580.58 ± 0.6% | 579.82 ± 0.3% | 18.83 ± 0.2% | 547.62 ± 0.3% | 29.60 ± 9.7% | 8.19 ± 0.2% | 18.43 ± 0.5% | 581.64 ± 0.2% | 1.00 | 1.00 | 1.06 | 19.61 |
| class: a word in capitals | 2332 | 1538.66 ± 0.4% | 611.34 ± 0.1% | 28.69 ± 0.4% | 572.74 ± 0.2% | 43.62 ± 0.1% | 17.20 ± 0.2% | 84.02 ± 0.5% | 1538.33 ± 0.4% | 2.52 | 1.00 | 2.69 | 35.27 |
| class: a number | 8288 | 2611.96 ± 0.6% | 840.33 ± 0.0% | 28.29 ± 0.7% | 1722.63 ± 0.4% | 40.86 ± 16.2% | 0.55 ± 0.8% | 57.44 ± 0.6% | 2620.93 ± 0.8% | 3.11 | 1.00 | 1.52 | 63.93 |
| class: two capitalized words, second text | 5359 | 525.35 ± 0.3% | 531.41 ± 0.1% | 24.68 ± 0.1% | 484.31 ± 0.2% | 33.61 ± 11.3% | 16.68 ± 0.3% | 64.04 ± 0.2% | 524.19 ± 0.1% | 0.99 | 1.00 | 1.08 | 15.63 |
| other: a word between two words | 6104 | 772.68 ± 0.4% | 602.25 ± 0.1% | 24.72 ± 0.4% | 733.60 ± 0.3% | 109.16 ± 13.4% | 11.30 ± 0.2% | 69.83 ± 0.1% | 773.11 ± 0.2% | 1.28 | 1.00 | 1.05 | 7.08 |
| other: a number before a unit, second text | 1481 | 6153.69 ± 0.6% | 1141.61 ± 0.3% | 27.59 ± 0.1% | 5636.87 ± 0.3% | 40.73 ± 4.8% | 17.75 ± 0.2% | 67.45 ± 0.4% | 6150.11 ± 0.5% | 5.39 | 1.00 | 1.09 | 151.10 |
| other: a heading's start tag | 110 | 13624.43 ± 0.5% | 749.18 ± 0.1% | 28.34 ± 0.5% | 1711.15 ± 0.6% | 1583.27 ± 8.7% | 16.24 ± 0.4% | 89.94 ± 0.2% | 13675.82 ± 1.3% | 18.19 | 1.00 | 7.96 | 8.61 |
| other: a whole word | 217 | 15708.41 ± 2.3% | 607.71 ± 0.1% | 29.61 ± 0.4% | 14178.06 ± 8.3% | 49.41 ± 0.4% | 13.72 ± 0.2% | 56.04 ± 0.4% | 15856.23 ± 3.9% | 25.85 | 0.99 | 1.11 | 317.92 |
| other: a line's first word, second text | 3716 | 2570.56 ± 0.6% | 598.01 ± 0.1% | 31.28 ± 0.5% | 1722.92 ± 0.4% | 62.38 ± 6.5% | refused | refused | 2579.22 ± 0.8% | 4.30 | 1.00 | 1.49 | 41.21 |
| other: fourteen octets before an x | 87 | 21318.69 ± 1.3% | 224.19 ± 0.6% | 7.58 ± 0.3% | 3958.79 ± 0.8% | 10.65 ± 0.1% | differs | 17.89 ± 0.2% | 21256.02 ± 7.5% | 95.09 | 1.00 | 5.39 | 2001.74 |
| other: a Greek word | 21815 | 529.16 ± 0.4% | 421.44 ± 0.2% | 39.01 ± 0.5% | 289.80 ± 0.5% | 43.70 ± 10.5% | differs | refused | 531.42 ± 0.6% | 1.26 | 1.00 | 1.83 | 12.11 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.69 ± 0.3% | 29.67 ± 0.4% | 1.01 ± 0.3% | 19.71 ± 0.1% | 2.76 ± 1.0% | differs | 4.03 ± 0.2% | 29.65 ± 0.3% | 1.00 | 1.00 | 1.51 | 10.77 |
| a UUID | 32895 | 24.33 ± 0.2% | 24.20 ± 0.3% | 0.84 ± 0.1% | 15.15 ± 0.2% | 3.12 ± 0.2% | 0.72 ± 0.2% | 3.62 ± 0.7% | 24.21 ± 0.2% | 1.01 | 1.00 | 1.61 | 7.81 |
| an IPv4 address | 33176 | 38.44 ± 0.2% | 39.19 ± 0.1% | 2.30 ± 0.3% | 29.36 ± 0.2% | 6.64 ± 0.4% | differs | 4.12 ± 0.7% | 39.20 ± 0.2% | 0.98 | 0.98 | 1.31 | 5.79 |
| a date and time | 32954 | 34.28 ± 0.3% | 34.19 ± 0.2% | 1.61 ± 0.2% | 21.48 ± 0.2% | 7.04 ± 0.2% | 1.19 ± 0.2% | 7.06 ± 0.4% | 34.17 ± 0.3% | 1.00 | 1.00 | 1.60 | 4.87 |
| a field path | 32606 | 32.96 ± 0.4% | 33.00 ± 0.3% | 1.14 ± 0.2% | 23.18 ± 0.2% | 3.49 ± 1.0% | differs | 2.95 ± 0.2% | 33.01 ± 0.2% | 1.00 | 1.00 | 1.42 | 9.46 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.06 ± 0.3% | 11.07 ± 0.6% | 11.05 ± 0.4% | 11.43 ± 0.2% | 4.98 ± 1.3% | 0.91 ± 0.4% | none | 11.10 ± 0.6% | 1.00 | 1.00 | 0.97 | 2.22 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 222.43 ± 0.2% | 222.76 ± 0.1% | 269.07 ± 0.2% | 86.36 ± 0.7% | 219.83 ± 0.6% | 442.69 ± 0.2% | 3803.27 ± 0.8% | 222.55 ± 0.3% | 1.00 | 1.00 | 2.58 | 1.01 |
| a UUID | 62 | 154.39 ± 0.4% | 154.83 ± 0.3% | 175.95 ± 0.5% | 46.04 ± 0.6% | 98.21 ± 1.2% | 171.46 ± 1.2% | 4201.05 ± 1.0% | 154.68 ± 0.1% | 1.00 | 1.00 | 3.35 | 1.57 |
| an IPv4 address | 29 | 392.17 ± 0.5% | 394.98 ± 0.3% | 566.21 ± 0.6% | 76.69 ± 0.8% | 129.57 ± 2.0% | 272.57 ± 1.0% | 7557.41 ± 0.4% | 392.13 ± 0.5% | 0.99 | 1.00 | 5.11 | 3.03 |
| a date and time | 56 | 273.21 ± 0.4% | 274.16 ± 0.6% | 347.05 ± 0.4% | 71.76 ± 1.5% | 135.49 ± 1.7% | 300.59 ± 1.6% | 4799.97 ± 0.3% | 273.59 ± 0.3% | 1.00 | 1.00 | 3.81 | 2.02 |
| a field path | 39 | 226.96 ± 0.4% | 227.27 ± 0.3% | 275.10 ± 0.3% | 80.55 ± 1.3% | 203.71 ± 1.2% | 453.96 ± 1.3% | 4742.56 ± 0.7% | 226.97 ± 0.2% | 1.00 | 1.00 | 2.82 | 1.11 |
| literal: a word | 7 | 532.86 ± 0.6% | 567.35 ± 0.9% | 1010.96 ± 0.7% | 504.94 ± 0.4% | 625.03 ± 2.7% | 839.59 ± 0.3% | 29516.20 ± 0.2% | 534.45 ± 0.6% | 0.94 | 1.00 | 1.06 | 0.85 |
| literal: a word that is not there | 8 | 509.44 ± 0.4% | 544.75 ± 0.5% | 945.96 ± 0.6% | 460.56 ± 0.4% | 598.10 ± 1.1% | 803.56 ± 0.3% | 28488.80 ± 0.0% | 509.79 ± 0.4% | 0.94 | 1.00 | 1.11 | 0.85 |
| literal: one of four words | 26 | 220.79 ± 0.3% | 337.20 ± 0.5% | 457.86 ± 0.7% | 49.67 ± 0.9% | 241.20 ± 1.6% | 330.78 ± 0.3% | 15612.15 ± 0.1% | 221.21 ± 0.2% | 0.65 | 1.00 | 4.45 | 0.92 |
| literal: a word in any case | 11 | 413.38 ± 0.3% | 438.94 ± 0.3% | 658.74 ± 0.5% | 15.77 ± 0.5% | 649.60 ± 1.3% | refused | 23289.34 ± 0.3% | 413.34 ± 0.1% | 0.94 | 1.00 | 26.22 | 0.64 |
| literal: an href attribute | 12 | 289.60 ± 0.7% | 298.38 ± 0.5% | 388.53 ± 0.7% | 45.36 ± 0.6% | 495.80 ± 1.5% | 720.54 ± 1.9% | 21371.84 ± 0.2% | 289.63 ± 0.4% | 0.97 | 1.00 | 6.38 | 0.58 |
| literal: a word, second text | 10 | 469.67 ± 0.5% | 506.30 ± 0.4% | 834.37 ± 0.7% | 420.93 ± 0.3% | 531.59 ± 1.7% | 751.31 ± 0.4% | 26495.08 ± 0.1% | 469.56 ± 0.3% | 0.93 | 1.00 | 1.12 | 0.88 |
| class: two capitalized words | 23 | 408.27 ± 0.7% | 438.37 ± 0.7% | 656.96 ± 0.8% | 100.83 ± 0.3% | 499.03 ± 3.3% | 694.61 ± 0.5% | 6473.93 ± 0.7% | 408.46 ± 0.2% | 0.93 | 1.00 | 4.05 | 0.82 |
| class: a word that ends in ing | 9 | 492.34 ± 0.1% | 553.62 ± 0.2% | 988.76 ± 0.2% | 133.87 ± 0.3% | 751.74 ± 2.2% | 1037.85 ± 2.3% | 15879.71 ± 0.1% | 492.99 ± 0.1% | 0.89 | 1.00 | 3.68 | 0.65 |
| class: a word in capitals | 16 | 464.30 ± 0.4% | 503.59 ± 0.2% | 856.99 ± 0.2% | 136.44 ± 0.7% | 746.88 ± 1.1% | 961.34 ± 0.3% | 8509.68 ± 0.5% | 464.06 ± 0.1% | 0.92 | 1.00 | 3.40 | 0.62 |
| class: a number | 6 | 581.08 ± 0.1% | 642.84 ± 0.3% | 1298.01 ± 0.1% | 42.16 ± 0.7% | 1395.33 ± 1.0% | 1715.85 ± 1.5% | 22524.27 ± 0.3% | 581.17 ± 0.3% | 0.90 | 1.00 | 13.78 | 0.42 |
| class: two capitalized words, second text | 23 | 408.52 ± 0.4% | 438.47 ± 0.9% | 654.80 ± 1.1% | 101.95 ± 1.4% | 498.10 ± 0.6% | 701.66 ± 0.5% | 6471.12 ± 1.6% | 408.02 ± 0.7% | 0.93 | 1.00 | 4.01 | 0.82 |
| other: a word between two words | 13 | 466.43 ± 0.1% | 481.17 ± 0.4% | 759.56 ± 0.4% | 136.48 ± 0.6% | 494.56 ± 2.8% | 740.28 ± 0.5% | 14672.40 ± 0.1% | 466.72 ± 0.3% | 0.97 | 1.00 | 3.42 | 0.94 |
| other: a number before a unit, second text | 15 | 374.93 ± 0.2% | 414.41 ± 0.3% | 620.01 ± 0.3% | 39.51 ± 0.6% | 626.36 ± 1.0% | 818.41 ± 0.5% | 15118.05 ± 0.4% | 375.04 ± 0.2% | 0.90 | 1.00 | 9.49 | 0.60 |
| other: a heading's start tag | 13 | 304.84 ± 1.0% | 310.71 ± 0.8% | 409.09 ± 0.5% | 44.52 ± 0.6% | 623.44 ± 1.8% | 801.50 ± 0.3% | 17870.68 ± 0.1% | 305.50 ± 0.5% | 0.98 | 1.00 | 6.85 | 0.49 |
| other: a whole word | 11 | 486.33 ± 0.3% | 513.01 ± 0.2% | 851.43 ± 0.1% | 120.88 ± 0.6% | 560.53 ± 4.3% | 759.14 ± 1.1% | 26766.03 ± 0.1% | 486.38 ± 0.3% | 0.95 | 1.00 | 4.02 | 0.87 |
| other: a line's first word, second text | 17 | 474.00 ± 0.7% | 502.07 ± 0.4% | 833.98 ± 0.3% | 129.86 ± 0.2% | 704.45 ± 2.4% | refused | refused | 474.21 ± 0.8% | 0.94 | 1.00 | 3.65 | 0.67 |
| other: fourteen octets before an x | 16 | 100.27 ± 0.5% | 142.79 ± 0.7% | 164.52 ± 0.8% | 15.16 ± 0.6% | 449.67 ± 0.7% | 381.80 ± 0.9% | 12636.53 ± 0.3% | 100.33 ± 0.8% | 0.70 | 1.00 | 6.61 | 0.22 |
| other: a Greek word | 8 | 407.15 ± 0.2% | 545.59 ± 0.2% | 1000.84 ± 0.1% | 58.65 ± 1.8% | 1380.07 ± 1.0% | 1669.28 ± 0.6% | refused | 407.09 ± 0.2% | 0.75 | 1.00 | 6.94 | 0.30 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17100.11 ± 1.6% | not timed | not timed | 15975.90 ± 2.8% | 2133.58 ± 18.5% | not timed | not timed | 17042.77 ± 1.4% | | 1.00 | 1.07 | 8.01 |
| 01-literal/sherlock-casei-en | 522 | 11718.61 ± 2.7% | not timed | not timed | 3589.55 ± 0.5% | 32.45 ± 0.2% | not timed | not timed | 11785.55 ± 2.6% | | 0.99 | 3.26 | 361.11 |
| 01-literal/sherlock-ru | 724 | 17938.51 ± 0.9% | not timed | not timed | 17075.60 ± 1.0% | 1421.48 ± 9.3% | not timed | not timed | 17935.49 ± 0.6% | | 1.00 | 1.05 | 12.62 |
| 01-literal/sherlock-casei-ru | 746 | 6145.35 ± 0.2% | not timed | not timed | 3334.55 ± 0.2% | 31.56 ± 3.7% | not timed | not timed | 6148.67 ± 0.1% | | 1.00 | 1.84 | 194.69 |
| 01-literal/sherlock-zh | 30 | 18466.23 ± 0.9% | not timed | not timed | 18725.27 ± 1.1% | 2584.43 ± 12.7% | not timed | not timed | 18355.55 ± 0.8% | | 1.01 | 0.99 | 7.15 |
| 02-literal-alternate/sherlock-en | 714 | 6096.68 ± 0.5% | not timed | not timed | 3935.40 ± 0.1% | 16.61 ± 11.3% | not timed | not timed | 6090.62 ± 0.5% | | 1.00 | 1.55 | 367.01 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1960.09 ± 1.4% | not timed | not timed | 696.20 ± 0.3% | 11.09 ± 5.8% | not timed | not timed | 1969.25 ± 0.9% | | 1.00 | 2.82 | 176.72 |
| 02-literal-alternate/sherlock-ru | 899 | 5524.65 ± 0.3% | not timed | not timed | 3250.07 ± 0.1% | 22.61 ± 0.3% | not timed | not timed | 5523.05 ± 0.2% | | 1.00 | 1.70 | 244.36 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2048.60 ± 0.4% | not timed | not timed | 1230.06 ± 0.2% | 9.14 ± 0.1% | not timed | not timed | 2046.85 ± 0.5% | | 1.00 | 1.67 | 224.14 |
| 02-literal-alternate/sherlock-zh | 207 | 7321.55 ± 0.2% | not timed | not timed | 4156.69 ± 0.1% | 30.23 ± 0.1% | not timed | not timed | 7328.65 ± 0.7% | | 1.00 | 1.76 | 242.22 |
| 03-date/ascii | 111817 | 132.12 ± 0.7% | not timed | not timed | 94.01 ± 0.3% | 0.20 ± 5.6% | not timed | not timed | 132.52 ± 0.9% | | 1.00 | 1.41 | 652.27 |
| 04-ruff-noqa/real | 84 | 440.73 ± 0.2% | not timed | not timed | 466.47 ± 0.0% | 19.31 ± 1.4% | not timed | not timed | 440.93 ± 0.1% | | 1.00 | 0.94 | 22.82 |
| 04-ruff-noqa/tweaked | 44 | 834.32 ± 0.1% | not timed | not timed | 458.46 ± 0.2% | 361.74 ± 0.5% | not timed | not timed | 831.95 ± 0.1% | | 1.00 | 1.82 | 2.31 |
| 05-lexer-veryl/single | 124800 | 5.51 ± 0.1% | not timed | not timed | 4.91 ± 0.2% | 0.20 ± 4.8% | not timed | not timed | 5.55 ± 4.5% | | 0.99 | 1.12 | 26.98 |
| 06-cloud-flare-redos/original | 107 | 444.40 ± 15.4% | not timed | not timed | 213.80 ± 0.1% | 24.88 ± 7.1% | not timed | not timed | 445.14 ± 0.3% | | 1.00 | 2.08 | 17.87 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.19 ± 8.3% | not timed | not timed | 228.46 ± 0.2% | 26.61 ± 0.5% | not timed | not timed | 446.04 ± 0.2% | | 1.00 | 1.95 | 16.77 |
| 06-cloud-flare-redos/simplified-long | 10000 | 625.67 ± 0.5% | not timed | not timed | 255.27 ± 0.1% | 28.80 ± 0.2% | not timed | not timed | 626.17 ± 0.3% | | 1.00 | 2.45 | 21.72 |
| 07-unicode-character-data/parse-line | 558784 | 240.91 ± 0.8% | not timed | not timed | 168.21 ± 0.2% | 42.56 ± 0.8% | not timed | not timed | 238.00 ± 0.6% | | 1.01 | 1.43 | 5.66 |
| 08-words/all-english | 56691 | 125.51 ± 0.6% | not timed | not timed | 81.35 ± 0.2% | 11.70 ± 8.9% | not timed | not timed | 125.50 ± 1.3% | | 1.00 | 1.54 | 10.72 |
| 08-words/long-english | 839 | 621.97 ± 0.3% | not timed | not timed | 597.01 ± 0.1% | 32.45 ± 0.6% | not timed | not timed | 624.40 ± 0.1% | | 1.00 | 1.04 | 19.17 |
| 09-aws-keys/full | 0 | 990.29 ± 0.1% | not timed | not timed | 464.56 ± 0.2% | 64.56 ± 3.5% | not timed | not timed | 990.43 ± 0.1% | | 1.00 | 2.13 | 15.34 |
| 09-aws-keys/quick | 0 | 966.28 ± 0.1% | not timed | not timed | 984.19 ± 0.2% | 416.43 ± 1.4% | not timed | not timed | 967.35 ± 0.1% | | 1.00 | 0.98 | 2.32 |
| 10-bounded-repeat/letters-en | 1833 | 582.16 ± 3.0% | not timed | not timed | 515.76 ± 0.5% | 19.49 ± 0.6% | not timed | not timed | 583.22 ± 1.7% | | 1.00 | 1.13 | 29.86 |
| 10-bounded-repeat/letters-ru | 3475 | 504.25 ± 1.4% | not timed | not timed | 478.74 ± 0.2% | 21.72 ± 9.5% | not timed | not timed | 506.04 ± 0.8% | | 1.00 | 1.05 | 23.22 |
| 10-bounded-repeat/context | 53 | 107.15 ± 2.1% | not timed | not timed | 65.76 ± 0.8% | 19.82 ± 0.2% | not timed | not timed | 106.57 ± 1.7% | | 1.01 | 1.63 | 5.41 |
| 10-bounded-repeat/capitals | 11 | 635.23 ± 8.3% | not timed | not timed | 616.82 ± 0.0% | 36.53 ± 0.1% | not timed | not timed | 637.05 ± 8.2% | | 1.00 | 1.03 | 17.39 |
| 11-unstructured-to-json/extract | 600 | 89.79 ± 0.7% | not timed | not timed | 77.76 ± 0.3% | 48.88 ± 0.6% | not timed | not timed | 89.27 ± 0.3% | | 1.01 | 1.15 | 1.84 |
| 12-dictionary/single | 1 | 562.28 ± 2.0% | not timed | not timed | 559.35 ± 0.1% | 0.40 ± 0.1% | not timed | not timed | 561.82 ± 1.7% | | 1.00 | 1.01 | 1389.21 |
| 14-quadratic/1x | 100 | 22.53 ± 0.8% | not timed | not timed | 10.00 ± 0.3% | 0.98 ± 3.7% | not timed | not timed | 22.48 ± 1.5% | | 1.00 | 2.25 | 23.04 |
| 14-quadratic/2x | 200 | 19.98 ± 3.1% | not timed | not timed | 5.54 ± 0.2% | 0.53 ± 1.9% | not timed | not timed | 19.90 ± 2.4% | | 1.00 | 3.61 | 37.66 |
| 14-quadratic/10x | 1000 | 12.43 ± 0.5% | not timed | not timed | 1.21 ± 0.2% | 0.12 ± 1.8% | not timed | not timed | 12.36 ± 0.7% | | 1.00 | 10.25 | 107.38 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.11 ± 1.5% | not timed | not timed | 0.34 ± 1.4% | 0.54 ± 2.9% | not timed | not timed | 1.11 ± 0.3% | | 1.00 | 3.26 | 2.06 |
| 04-ruff-noqa/compile-real | 1 | 104.32 ± 0.6% | not timed | not timed | 13.85 ± 0.6% | 138.90 ± 2.7% | not timed | not timed | 104.06 ± 1.2% | | 1.00 | 7.53 | 0.75 |
| 05-lexer-veryl/compile-single | 1 | 14.49 ± 1.1% | not timed | not timed | 2.53 ± 1.2% | 6.42 ± 2.6% | not timed | not timed | 14.51 ± 0.4% | | 1.00 | 5.72 | 2.26 |
| 07-unicode-character-data/compile | 1 | 116.59 ± 0.3% | not timed | not timed | 25.78 ± 0.4% | 36.34 ± 2.6% | not timed | not timed | 116.18 ± 0.5% | | 1.00 | 4.52 | 3.21 |
| 09-aws-keys/compile-full | 1 | 53.94 ± 1.6% | not timed | not timed | 8.32 ± 0.4% | 23.18 ± 0.8% | not timed | not timed | 54.00 ± 1.4% | | 1.00 | 6.48 | 2.33 |
| 09-aws-keys/compile-quick | 1 | 182.91 ± 0.5% | not timed | not timed | 47.61 ± 0.3% | 135.04 ± 2.2% | not timed | not timed | 181.63 ± 1.3% | | 1.01 | 3.84 | 1.35 |
| 10-bounded-repeat/compile-context | 1 | 63.81 ± 1.5% | not timed | not timed | 11.25 ± 0.3% | 15.81 ± 2.4% | not timed | not timed | 63.69 ± 1.2% | | 1.00 | 5.67 | 4.04 |
| 10-bounded-repeat/compile-capitals | 1 | 78.68 ± 1.5% | not timed | not timed | 8.14 ± 0.2% | 23.68 ± 2.5% | not timed | not timed | 77.96 ± 1.9% | | 1.01 | 9.66 | 3.32 |
| 11-unstructured-to-json/compile | 1 | 179.01 ± 1.2% | not timed | not timed | 40.60 ± 0.5% | 68.25 ± 2.8% | not timed | not timed | 178.63 ± 1.0% | | 1.00 | 4.41 | 2.62 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.5% | not timed | not timed | 0.07 ± 24.6% | 0.10 ± 10.4% | not timed | not timed | 0.35 ± 0.6% | | 0.99 | 5.04 | 3.41 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.77 ± 2.9% | not timed | not timed | 6.51 ± 0.2% | 0.54 ± 14.5% | not timed | not timed | 7.80 ± 1.0% | | 1.00 | 1.19 | 14.50 |
| dictionary/search/english-10 | 690 | 431.76 ± 6.9% | not timed | not timed | 167.16 ± 0.8% | 0.00 ± 1.0% | not timed | not timed | 430.96 ± 6.8% | | 1.00 | 2.58 | 165322.39 |
| dictionary/search/english-15 | 15 | 565.53 ± 1.4% | not timed | not timed | 558.11 ± 0.1% | 0.37 ± 0.2% | not timed | not timed | 565.96 ± 1.6% | | 1.00 | 1.01 | 1542.38 |
| folly/awyer-inn-busted | 1 | 21529.31 ± 0.2% | not timed | not timed | 142.48 ± 0.1% | 43.97 ± 0.3% | not timed | not timed | 21525.66 ± 0.1% | | 1.00 | 151.11 | 489.69 |
| folly/literal-never-match-rare | 0 | 20953.25 ± 0.4% | not timed | not timed | 19760.04 ± 0.4% | 40308.89 ± 1.5% | not timed | not timed | 20990.02 ± 0.3% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12826.37 ± 3.2% | not timed | not timed | 19727.92 ± 1.1% | 2200.47 ± 1.1% | not timed | not timed | 12862.49 ± 2.9% | | 1.00 | 0.65 | 5.83 |
| folly/literal-never-match-tricksy | 1 | 8885.62 ± 0.3% | not timed | not timed | 4406.10 ± 0.2% | 3040.67 ± 0.2% | not timed | not timed | 8897.99 ± 0.2% | | 1.00 | 2.02 | 2.92 |
| grep/every-line | 239963 | 1302.12 ± 0.7% | not timed | not timed | 951.42 ± 0.5% | 366.05 ± 16.0% | not timed | not timed | 1307.92 ± 0.6% | | 1.00 | 1.37 | 3.56 |
| grep/long-words-ascii | 5073 | 526.45 ± 0.3% | not timed | not timed | 467.45 ± 0.2% | 46.19 ± 6.3% | not timed | not timed | 526.07 ± 0.2% | | 1.00 | 1.13 | 11.40 |
| imported/leipzig/twain | 811 | 18965.35 ± 1.4% | not timed | not timed | 19406.51 ± 1.2% | 11904.36 ± 9.5% | not timed | not timed | 18907.53 ± 0.5% | | 1.00 | 0.98 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9656.29 ± 1.5% | not timed | not timed | 4250.82 ± 0.3% | 37.77 ± 1.1% | not timed | not timed | 9797.88 ± 1.8% | | 0.99 | 2.27 | 255.69 |
| imported/leipzig/shing | 1540 | 14431.77 ± 2.8% | not timed | not timed | 13532.56 ± 0.2% | 34.12 ± 0.0% | not timed | not timed | 14767.43 ± 2.6% | | 0.98 | 1.07 | 423.01 |
| imported/leipzig/huck-saw | 262 | 8215.05 ± 3.3% | not timed | not timed | 5594.94 ± 0.5% | 31.79 ± 0.3% | not timed | not timed | 8403.38 ± 3.1% | | 0.98 | 1.47 | 258.40 |
| imported/leipzig/word-ending-nn | 262 | 603.26 ± 0.3% | not timed | not timed | 615.73 ± 0.1% | 24.85 ± 0.1% | not timed | not timed | 604.39 ± 0.6% | | 1.00 | 0.98 | 24.27 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10184.65 ± 0.8% | not timed | not timed | 4529.13 ± 0.8% | 11.51 ± 1.0% | not timed | not timed | 10223.06 ± 1.7% | | 1.00 | 2.25 | 885.02 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7827.52 ± 1.9% | not timed | not timed | 5485.50 ± 0.2% | 16.89 ± 0.0% | not timed | not timed | 7902.04 ± 2.4% | | 0.99 | 1.43 | 463.33 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4159.95 ± 1.1% | not timed | not timed | 419.11 ± 0.9% | 11.10 ± 0.0% | not timed | not timed | 4174.91 ± 1.4% | | 1.00 | 9.93 | 374.62 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7333.74 ± 2.8% | not timed | not timed | 615.23 ± 0.2% | 11.13 ± 0.1% | not timed | not timed | 7365.28 ± 11.1% | | 1.00 | 11.92 | 659.20 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7179.91 ± 3.8% | not timed | not timed | 615.70 ± 0.1% | 9.74 ± 0.1% | not timed | not timed | 7200.49 ± 4.0% | | 1.00 | 11.66 | 736.97 |
| imported/leipzig/tom-river | 2 | 6481.23 ± 2.1% | not timed | not timed | 5141.70 ± 0.2% | 31.06 ± 0.1% | not timed | not timed | 6593.20 ± 2.3% | | 0.98 | 1.26 | 208.69 |
| imported/leipzig/ing | 78424 | 602.25 ± 0.8% | not timed | not timed | 572.26 ± 0.1% | 28.26 ± 2.8% | not timed | not timed | 602.87 ± 0.6% | | 1.00 | 1.05 | 21.31 |
| imported/leipzig/ing-whitespace | 55248 | 1933.94 ± 1.2% | not timed | not timed | 2078.58 ± 0.4% | 20.54 ± 2.9% | not timed | not timed | 1936.42 ± 1.0% | | 1.00 | 0.93 | 94.15 |
| imported/leipzig/awyer-inn | 209 | 6367.46 ± 0.8% | not timed | not timed | 4280.33 ± 0.1% | 22.72 ± 0.1% | not timed | not timed | 6374.82 ± 1.3% | | 1.00 | 1.49 | 280.28 |
| imported/leipzig/quotes-bounded | 8886 | 2394.38 ± 0.8% | not timed | not timed | 3009.15 ± 0.6% | 38.20 ± 0.1% | not timed | not timed | 2402.68 ± 0.7% | | 1.00 | 0.80 | 62.67 |
| imported/leipzig/non-ascii-alternate | 2 | 12872.22 ± 1.9% | not timed | not timed | 5666.48 ± 0.2% | 50.52 ± 0.1% | not timed | not timed | 13053.00 ± 2.0% | | 0.99 | 2.27 | 254.79 |
| imported/leipzig/math-symbols | 69 | 1979.78 ± 0.4% | not timed | not timed | 618.37 ± 0.2% | 36.37 ± 0.2% | not timed | not timed | 1980.80 ± 0.4% | | 1.00 | 3.20 | 54.43 |
| imported/leipzig/bounded-strings-ending-z | 0 | 565.63 ± 0.5% | not timed | not timed | 617.74 ± 0.2% | 22.52 ± 0.1% | not timed | not timed | 562.89 ± 0.5% | | 1.00 | 0.92 | 25.11 |
| imported/lh3lh3-reb/uri | 17549 | 913.21 ± 0.1% | not timed | not timed | 1064.43 ± 0.2% | 27.91 ± 2.1% | not timed | not timed | 913.37 ± 0.3% | | 1.00 | 0.86 | 32.72 |
| imported/lh3lh3-reb/email | 15057 | 1311.88 ± 5.3% | not timed | not timed | 1149.70 ± 1.5% | 30.98 ± 0.8% | not timed | not timed | 1315.11 ± 4.2% | | 1.00 | 1.14 | 42.35 |
| imported/lh3lh3-reb/date | 668 | 1095.08 ± 0.5% | not timed | not timed | 1034.24 ± 0.2% | 51.33 ± 3.9% | not timed | not timed | 1096.52 ± 0.2% | | 1.00 | 1.06 | 21.33 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 655.30 ± 0.1% | not timed | not timed | 422.07 ± 0.4% | 15.84 ± 0.4% | not timed | not timed | 654.17 ± 0.2% | | 1.00 | 1.55 | 41.38 |
| imported/mariomka/email | 92 | 22997.88 ± 0.8% | not timed | not timed | 28641.06 ± 1.2% | 32.85 ± 0.1% | not timed | not timed | 22865.33 ± 1.3% | | 1.01 | 0.80 | 700.00 |
| imported/mariomka/uri | 5301 | 5544.37 ± 1.1% | not timed | not timed | 6074.81 ± 0.5% | 32.72 ± 0.2% | not timed | not timed | 5580.95 ± 0.9% | | 0.99 | 0.91 | 169.44 |
| imported/mariomka/ip | 5 | 2578.62 ± 3.1% | not timed | not timed | 2960.54 ± 0.3% | 21.04 ± 0.3% | not timed | not timed | 2570.94 ± 3.7% | | 1.00 | 0.87 | 122.56 |
| imported/rsc/no-exponential | 0 | 597.50 ± 0.2% | not timed | not timed | 322.15 ± 0.3% | 23.89 ± 0.2% | not timed | not timed | 596.48 ± 0.3% | | 1.00 | 1.85 | 25.01 |
| imported/rsc/literal | 1 | 2431.79 ± 15.2% | not timed | not timed | 1559.14 ± 6.5% | 191.79 ± 17.3% | not timed | not timed | 2428.41 ± 5.7% | | 1.00 | 1.56 | 12.68 |
| imported/rsc/not-literal | 2 | 888.15 ± 2.0% | not timed | not timed | 726.67 ± 0.5% | 46.30 ± 9.4% | not timed | not timed | 889.02 ± 0.4% | | 1.00 | 1.22 | 19.18 |
| imported/rsc/match-class | 1 | 1743.01 ± 0.1% | not timed | not timed | 1629.10 ± 0.2% | 58.40 ± 4.6% | not timed | not timed | 1746.10 ± 8.2% | | 1.00 | 1.07 | 29.85 |
| imported/rsc/match-class-in-range | 1 | 1749.73 ± 0.1% | not timed | not timed | 2245.78 ± 4.3% | 60.08 ± 6.3% | not timed | not timed | 1739.35 ± 2.7% | | 1.01 | 0.78 | 29.12 |
| imported/rsc/match-class-unicode | 1 | 557.25 ± 0.5% | not timed | not timed | 511.81 ± 0.3% | 72.23 ± 1.0% | not timed | not timed | 557.55 ± 0.7% | | 1.00 | 1.09 | 7.71 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1439.90 ± 0.1% | not timed | not timed | 946.77 ± 0.2% | 227.85 ± 0.5% | not timed | not timed | 1445.48 ± 0.2% | | 1.00 | 1.52 | 6.32 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21488.43 ± 0.2% | not timed | not timed | 14177.99 ± 0.2% | 3420.59 ± 0.7% | not timed | not timed | 21621.03 ± 0.2% | | 0.99 | 1.52 | 6.28 |
| imported/rsc/anchored-literal-short-match | 4 | 708.72 ± 2.5% | not timed | not timed | 492.88 ± 0.5% | 81.77 ± 1.9% | not timed | not timed | 721.28 ± 7.0% | | 0.98 | 1.44 | 8.67 |
| imported/rsc/anchored-literal-long-match | 4 | 10726.67 ± 1.4% | not timed | not timed | 7378.17 ± 0.4% | 1264.45 ± 7.5% | not timed | not timed | 10821.08 ± 2.4% | | 0.99 | 1.45 | 8.48 |
| imported/rsc/one-pass-short | 17 | 417.89 ± 6.2% | not timed | not timed | 219.30 ± 0.1% | 31.00 ± 10.3% | not timed | not timed | 418.31 ± 1.9% | | 1.00 | 1.91 | 13.48 |
| imported/rsc/one-pass-short-not | 17 | 280.73 ± 2.7% | not timed | not timed | 226.12 ± 0.1% | 30.00 ± 11.8% | not timed | not timed | 280.46 ± 1.5% | | 1.00 | 1.24 | 9.36 |
| imported/rsc/one-pass-long-prefix | 26 | 381.16 ± 2.5% | not timed | not timed | 288.19 ± 0.2% | 100.76 ± 16.4% | not timed | not timed | 385.31 ± 6.7% | | 0.99 | 1.32 | 3.78 |
| imported/rsc/one-pass-long-prefix-not | 26 | 385.80 ± 8.7% | not timed | not timed | 289.92 ± 0.4% | 64.97 ± 18.5% | not timed | not timed | 387.64 ± 2.2% | | 1.00 | 1.33 | 5.94 |
| imported/rsc/long-needle1 | 31 | 21861.97 ± 0.1% | not timed | not timed | 20114.22 ± 0.1% | 3.71 ± 0.1% | not timed | not timed | 21857.94 ± 0.1% | | 1.00 | 1.09 | 5897.69 |
| imported/rsc/long-needle2 | 31 | 22102.05 ± 0.1% | not timed | not timed | 216.27 ± 0.2% | 3.70 ± 0.1% | not timed | not timed | 22091.89 ± 0.1% | | 1.00 | 102.20 | 5967.34 |
| imported/rsc/easy0-32 | 26 | 1378.41 ± 1.5% | not timed | not timed | 1628.76 ± 0.5% | 148.64 ± 17.6% | not timed | not timed | 1382.04 ± 0.4% | | 1.00 | 0.85 | 9.27 |
| imported/rsc/easy0-1k | 26 | 12945.89 ± 1.9% | not timed | not timed | 12698.90 ± 1.2% | 2290.88 ± 14.5% | not timed | not timed | 12947.34 ± 1.5% | | 1.00 | 1.02 | 5.65 |
| imported/rsc/easy0-32k | 26 | 22691.30 ± 1.6% | not timed | not timed | 20292.12 ± 0.2% | 18742.69 ± 23.6% | not timed | not timed | 22716.61 ± 0.4% | | 1.00 | 1.12 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21239.62 ± 3.0% | not timed | not timed | 19169.92 ± 1.7% | 35348.93 ± 4.7% | not timed | not timed | 21189.22 ± 1.3% | | 1.00 | 1.11 | 0.60 |
| imported/rsc/easy1-32 | 19 | 800.19 ± 7.6% | not timed | not timed | 624.53 ± 0.1% | 138.31 ± 15.8% | not timed | not timed | 810.32 ± 1.9% | | 0.99 | 1.28 | 5.79 |
| imported/rsc/easy1-1k | 19 | 16471.82 ± 2.5% | not timed | not timed | 12952.95 ± 0.2% | 2460.75 ± 15.0% | not timed | not timed | 16563.73 ± 1.9% | | 0.99 | 1.27 | 6.69 |
| imported/rsc/easy1-32k | 19 | 514726.68 ± 3.8% | not timed | not timed | 404576.89 ± 0.3% | 20478.38 ± 15.6% | not timed | not timed | 520976.78 ± 0.2% | | 0.99 | 1.27 | 25.14 |
| imported/rsc/easy1-1mb | 19 | 16503282.98 ± 0.1% | not timed | not timed | 13067882.57 ± 0.1% | 37117.34 ± 5.4% | not timed | not timed | 16502365.53 ± 0.2% | | 1.00 | 1.26 | 444.62 |
| imported/rsc/medium-32 | 27 | 784.13 ± 1.1% | not timed | not timed | 625.31 ± 0.1% | 69.87 ± 13.5% | not timed | not timed | 771.36 ± 1.2% | | 1.02 | 1.25 | 11.22 |
| imported/rsc/medium-1k | 27 | 13958.00 ± 0.4% | not timed | not timed | 11225.74 ± 1.0% | 72.17 ± 0.3% | not timed | not timed | 13747.45 ± 0.5% | | 1.02 | 1.24 | 193.41 |
| imported/rsc/medium-32k | 27 | 435037.21 ± 0.5% | not timed | not timed | 349330.74 ± 0.2% | 48.58 ± 0.2% | not timed | not timed | 429800.08 ± 0.7% | | 1.01 | 1.25 | 8955.31 |
| imported/rsc/medium-1mb | 27 | 14022366.44 ± 0.6% | not timed | not timed | 11310331.88 ± 0.3% | 48.57 ± 0.1% | not timed | not timed | 13695298.89 ± 0.4% | | 1.02 | 1.24 | 288675.15 |
| imported/rsc/hard-32 | 58 | 421.28 ± 0.1% | not timed | not timed | 368.28 ± 0.2% | 49.75 ± 8.9% | not timed | not timed | 424.35 ± 2.2% | | 0.99 | 1.14 | 8.47 |
| imported/rsc/hard-1k | 27 | 13564.32 ± 0.3% | not timed | not timed | 11646.88 ± 0.2% | 40.70 ± 0.1% | not timed | not timed | 13594.36 ± 0.2% | | 1.00 | 1.16 | 333.31 |
| imported/rsc/hard-32k | 27 | 423765.43 ± 0.5% | not timed | not timed | 361621.00 ± 0.1% | 29.44 ± 0.1% | not timed | not timed | 424593.39 ± 0.1% | | 1.00 | 1.17 | 14395.16 |
| imported/rsc/hard-1mb | 51 | 8395991.60 ± 0.3% | not timed | not timed | 7299545.06 ± 0.1% | 29.48 ± 0.2% | not timed | not timed | 8462318.33 ± 0.1% | | 0.99 | 1.15 | 284823.99 |
| imported/rsc/reallyhard0-32 | 58 | 268.26 ± 0.2% | not timed | not timed | 220.91 ± 0.1% | 49.63 ± 7.1% | not timed | not timed | 270.22 ± 3.0% | | 0.99 | 1.21 | 5.41 |
| imported/rsc/reallyhard0-1k | 27 | 591.05 ± 0.3% | not timed | not timed | 580.76 ± 0.1% | 40.78 ± 0.1% | not timed | not timed | 587.82 ± 0.1% | | 1.01 | 1.02 | 14.49 |
| imported/rsc/reallyhard0-32k | 27 | 609.78 ± 0.6% | not timed | not timed | 615.00 ± 0.1% | 29.41 ± 0.3% | not timed | not timed | 607.18 ± 0.1% | | 1.00 | 0.99 | 20.73 |
| imported/rsc/reallyhard0-1mb | 51 | 564.12 ± 0.5% | not timed | not timed | 617.39 ± 0.1% | 29.43 ± 0.0% | not timed | not timed | 558.59 ± 0.7% | | 1.01 | 0.91 | 19.17 |
| imported/rsc/reallyreallyhard0-32 | 47 | 295.28 ± 2.0% | not timed | not timed | 196.34 ± 0.1% | 60.89 ± 13.6% | not timed | not timed | 294.86 ± 1.9% | | 1.00 | 1.50 | 4.85 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6943.08 ± 0.2% | not timed | not timed | 5941.31 ± 0.3% | 34.24 ± 1.4% | not timed | not timed | 6966.26 ± 0.1% | | 1.00 | 1.17 | 202.79 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21791.91 ± 0.1% | not timed | not timed | 19217.77 ± 0.1% | 25.01 ± 0.8% | not timed | not timed | 21811.59 ± 0.1% | | 1.00 | 1.13 | 871.43 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21519.45 ± 2.9% | not timed | not timed | 19318.73 ± 2.7% | 25.07 ± 1.7% | not timed | not timed | 21051.16 ± 2.6% | | 1.02 | 1.11 | 858.54 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 288.10 ± 1.8% | not timed | not timed | 214.14 ± 2.8% | 61.13 ± 12.1% | not timed | not timed | 287.65 ± 1.7% | | 1.00 | 1.35 | 4.71 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5925.94 ± 0.2% | not timed | not timed | 6250.80 ± 0.1% | 34.50 ± 0.5% | not timed | not timed | 5929.35 ± 0.1% | | 1.00 | 0.95 | 171.79 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 20971.05 ± 0.3% | not timed | not timed | 19292.76 ± 0.1% | 25.11 ± 3.2% | not timed | not timed | 21104.97 ± 0.1% | | 0.99 | 1.09 | 835.06 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21525.30 ± 0.8% | not timed | not timed | 19470.73 ± 2.1% | 25.18 ± 7.6% | not timed | not timed | 21351.92 ± 0.9% | | 1.01 | 1.11 | 854.86 |
| imported/sherlock/name-sherlock | 776 | 19880.78 ± 2.3% | not timed | not timed | 18751.91 ± 0.2% | 9993.01 ± 28.8% | not timed | not timed | 19858.45 ± 2.6% | | 1.00 | 1.06 | 1.99 |
| imported/sherlock/name-holmes | 2766 | 14747.91 ± 1.8% | not timed | not timed | 15663.20 ± 0.2% | 3141.76 ± 2.2% | not timed | not timed | 14899.49 ± 1.5% | | 0.99 | 0.94 | 4.69 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19878.56 ± 1.7% | not timed | not timed | 18689.81 ± 0.3% | 7984.56 ± 51.0% | not timed | not timed | 19898.93 ± 2.1% | | 1.00 | 1.06 | 2.49 |
| imported/sherlock/name-sherlock-casei | 816 | 15466.29 ± 0.2% | not timed | not timed | 4011.06 ± 0.2% | 32.57 ± 0.2% | not timed | not timed | 15480.45 ± 0.2% | | 1.00 | 3.86 | 474.87 |
| imported/sherlock/name-holmes-casei | 2802 | 9141.61 ± 3.2% | not timed | not timed | 3305.54 ± 0.2% | 37.29 ± 0.1% | not timed | not timed | 9158.33 ± 2.9% | | 1.00 | 2.77 | 245.17 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12284.79 ± 0.4% | not timed | not timed | 3942.41 ± 0.3% | 32.53 ± 0.4% | not timed | not timed | 12262.32 ± 0.3% | | 1.00 | 3.12 | 377.65 |
| imported/sherlock/name-whitespace | 1461 | 15338.35 ± 1.6% | not timed | not timed | 14608.76 ± 0.2% | 6562.66 ± 13.2% | not timed | not timed | 15388.99 ± 1.6% | | 1.00 | 1.05 | 2.34 |
| imported/sherlock/name-alt1 | 1142 | 11555.69 ± 0.2% | not timed | not timed | 16501.60 ± 1.2% | 4149.10 ± 15.3% | not timed | not timed | 11552.13 ± 2.0% | | 1.00 | 0.70 | 2.79 |
| imported/sherlock/name-alt2 | 3542 | 8805.60 ± 0.3% | not timed | not timed | 3828.13 ± 0.1% | 31.28 ± 0.1% | not timed | not timed | 8796.92 ± 0.3% | | 1.00 | 2.30 | 281.53 |
| imported/sherlock/name-alt3 | 4507 | 5496.59 ± 0.3% | not timed | not timed | 3629.51 ± 0.2% | 9.97 ± 3.6% | not timed | not timed | 5508.69 ± 0.4% | | 1.00 | 1.51 | 551.16 |
| imported/sherlock/name-alt3-casei | 4593 | 1522.28 ± 2.4% | not timed | not timed | 285.76 ± 0.2% | 6.48 ± 0.1% | not timed | not timed | 1524.97 ± 1.6% | | 1.00 | 5.33 | 234.89 |
| imported/sherlock/name-alt4 | 3686 | 6409.83 ± 0.2% | not timed | not timed | 3764.96 ± 0.2% | 31.27 ± 0.3% | not timed | not timed | 6401.82 ± 0.1% | | 1.00 | 1.70 | 204.95 |
| imported/sherlock/name-alt4-casei | 4254 | 2784.80 ± 2.3% | not timed | not timed | 2564.21 ± 0.3% | 19.89 ± 0.2% | not timed | not timed | 2797.60 ± 1.2% | | 1.00 | 1.09 | 140.00 |
| imported/sherlock/name-alt5 | 4028 | 6337.63 ± 0.3% | not timed | not timed | 3743.28 ± 0.5% | 21.75 ± 0.0% | not timed | not timed | 6340.41 ± 0.1% | | 1.00 | 1.69 | 291.43 |
| imported/sherlock/name-alt5-casei | 4104 | 3452.03 ± 1.8% | not timed | not timed | 2218.97 ± 0.3% | 14.38 ± 0.1% | not timed | not timed | 3454.46 ± 0.9% | | 1.00 | 1.56 | 239.99 |
| imported/sherlock/no-match-uncommon | 0 | 21942.98 ± 0.3% | not timed | not timed | 19843.18 ± 0.4% | 36429.35 ± 0.3% | not timed | not timed | 21924.60 ± 0.4% | | 1.00 | 1.11 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19740.91 ± 0.2% | not timed | not timed | 19814.72 ± 0.2% | 1277.16 ± 0.3% | not timed | not timed | 19781.78 ± 0.3% | | 1.00 | 1.00 | 15.46 |
| imported/sherlock/no-match-really-common | 0 | 15317.42 ± 0.3% | not timed | not timed | 18982.60 ± 0.7% | 1274.59 ± 0.1% | not timed | not timed | 15285.62 ± 0.4% | | 1.00 | 0.81 | 12.02 |
| imported/sherlock/the-lower | 21654 | 2221.83 ± 1.1% | not timed | not timed | 2339.10 ± 0.3% | 236.01 ± 16.5% | not timed | not timed | 2231.42 ± 0.8% | | 1.00 | 0.95 | 9.41 |
| imported/sherlock/the-upper | 2223 | 12147.85 ± 8.8% | not timed | not timed | 13659.93 ± 0.7% | 2639.15 ± 23.0% | not timed | not timed | 12378.86 ± 10.8% | | 0.98 | 0.89 | 4.60 |
| imported/sherlock/the-casei | 23961 | 1919.47 ± 0.3% | not timed | not timed | 1305.25 ± 0.2% | 34.82 ± 1.3% | not timed | not timed | 1918.86 ± 0.3% | | 1.00 | 1.47 | 55.12 |
| imported/sherlock/everything-greedy | 581881 | 279.42 ± 0.4% | not timed | not timed | 163.54 ± 0.2% | 28.48 ± 22.1% | not timed | not timed | 279.16 ± 1.0% | | 1.00 | 1.71 | 9.81 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.83 ± 0.4% | not timed | not timed | 212.86 ± 0.2% | 32.97 ± 0.3% | not timed | not timed | 490.86 ± 0.3% | | 1.00 | 2.31 | 14.92 |
| imported/sherlock/letters | 447175 | 60.92 ± 1.1% | not timed | not timed | 32.29 ± 0.3% | 6.34 ± 25.2% | not timed | not timed | 61.09 ± 0.9% | | 1.00 | 1.89 | 9.61 |
| imported/sherlock/letters-upper | 14180 | 447.10 ± 2.8% | not timed | not timed | 365.13 ± 0.1% | 29.87 ± 19.4% | not timed | not timed | 450.98 ± 0.3% | | 0.99 | 1.22 | 14.97 |
| imported/sherlock/letters-lower | 432995 | 61.83 ± 1.0% | not timed | not timed | 33.06 ± 0.2% | 5.31 ± 34.1% | not timed | not timed | 62.28 ± 1.3% | | 0.99 | 1.87 | 11.64 |
| imported/sherlock/words | 447639 | 111.36 ± 0.5% | not timed | not timed | 81.12 ± 0.3% | 15.84 ± 4.6% | not timed | not timed | 110.84 ± 0.5% | | 1.00 | 1.37 | 7.03 |
| imported/sherlock/before-holmes | 4073 | 10332.44 ± 0.7% | not timed | not timed | 8482.77 ± 0.4% | 23.86 ± 0.9% | not timed | not timed | 10335.86 ± 0.4% | | 1.00 | 1.22 | 433.03 |
| imported/sherlock/before-after-holmes | 2593 | 9696.28 ± 1.0% | not timed | not timed | 9532.53 ± 0.3% | 24.01 ± 0.7% | not timed | not timed | 9825.73 ± 0.6% | | 0.99 | 1.02 | 403.87 |
| imported/sherlock/holmes-cochar-watson | 150 | 5218.53 ± 0.2% | not timed | not timed | 3423.72 ± 0.1% | 31.07 ± 0.2% | not timed | not timed | 5219.80 ± 0.1% | | 1.00 | 1.52 | 167.94 |
| imported/sherlock/holmes-coword-watson | 14309 | 1263.08 ± 1.5% | not timed | not timed | 1122.69 ± 0.3% | 6.77 ± 0.4% | not timed | not timed | 1260.80 ± 3.8% | | 1.00 | 1.13 | 186.68 |
| imported/sherlock/quotes | 14437 | 1456.39 ± 0.5% | not timed | not timed | 1750.17 ± 1.0% | 35.11 ± 0.1% | not timed | not timed | 1464.85 ± 0.5% | | 0.99 | 0.83 | 41.48 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17383.17 ± 0.1% | not timed | not timed | 16132.88 ± 0.3% | 36.78 ± 0.2% | not timed | not timed | 17464.09 ± 0.1% | | 1.00 | 1.08 | 472.61 |
| imported/sherlock/word-ending-n | 35297 | 478.73 ± 0.2% | not timed | not timed | 408.71 ± 0.3% | 23.57 ± 24.2% | not timed | not timed | 477.90 ± 0.9% | | 1.00 | 1.17 | 20.31 |
| imported/sherlock/repeated-class-negation | 2130 | 12449.93 ± 0.8% | not timed | not timed | 10779.39 ± 0.7% | 11.60 ± 0.3% | not timed | not timed | 12465.97 ± 0.4% | | 1.00 | 1.15 | 1072.87 |
| imported/sherlock/ing-suffix | 20547 | 562.27 ± 0.1% | not timed | not timed | 516.63 ± 0.2% | 28.81 ± 0.2% | not timed | not timed | 562.98 ± 0.2% | | 1.00 | 1.09 | 19.51 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1654.69 ± 0.8% | not timed | not timed | 2088.59 ± 0.3% | 20.50 ± 15.7% | not timed | not timed | 1652.45 ± 0.4% | | 1.00 | 0.79 | 80.73 |
| opt/accelerate/whole-line | 239963 | 457.88 ± 0.3% | not timed | not timed | 371.42 ± 0.1% | 90.58 ± 15.6% | not timed | not timed | 457.56 ± 0.3% | | 1.00 | 1.23 | 5.05 |
| opt/accelerate/non-dna | 16745 | 420.98 ± 1.3% | not timed | not timed | 400.03 ± 0.1% | 28.40 ± 20.1% | not timed | not timed | 422.60 ± 0.3% | | 1.00 | 1.05 | 14.82 |
| opt/backtrack/words-english | 40536 | 129.86 ± 1.8% | not timed | not timed | 94.28 ± 0.2% | 19.16 ± 6.0% | not timed | not timed | 130.30 ± 0.1% | | 1.00 | 1.38 | 6.78 |
| opt/fixed-length/too-small-ascii | 0 | 1326.70 ± 0.8% | not timed | not timed | 695.97 ± 0.8% | 80.01 ± 0.6% | not timed | not timed | 1328.90 ± 0.6% | | 1.00 | 1.91 | 16.58 |
| opt/fixed-length/too-big-ascii | 0 | 10519.21 ± 1.2% | not timed | not timed | 5717.98 ± 0.3% | 125.92 ± 0.2% | not timed | not timed | 10494.77 ± 0.4% | | 1.00 | 1.84 | 83.54 |
| opt/fixed-length/go33484-1 | 0 | 2025555.78 ± 0.8% | not timed | not timed | 1096150.65 ± 0.1% | 61708.18 ± 0.3% | not timed | not timed | 2006867.33 ± 0.5% | | 1.01 | 1.85 | 32.82 |
| opt/fixed-length/go33484-2 | 0 | 2018313.22 ± 0.5% | not timed | not timed | 1103858.73 ± 0.2% | 32555.96 ± 0.5% | not timed | not timed | 2003139.30 ± 1.1% | | 1.01 | 1.83 | 62.00 |
| opt/fixed-length/go33484-3 | 0 | 201836.42 ± 0.8% | not timed | not timed | 109535.51 ± 0.2% | 766.05 ± 0.2% | not timed | not timed | 201125.62 ± 1.3% | | 1.00 | 1.84 | 263.48 |
| opt/literal-alt/one-pattern | 1 | 562.26 ± 1.6% | not timed | not timed | 544.02 ± 0.2% | 0.40 ± 0.2% | not timed | not timed | 561.71 ± 1.8% | | 1.00 | 1.03 | 1400.92 |
| opt/onepass/fn-predicate | 916 | 379.60 ± 0.6% | not timed | not timed | 335.68 ± 0.2% | 201.81 ± 11.1% | not timed | not timed | 377.58 ± 0.7% | | 1.01 | 1.13 | 1.88 |
| opt/onepass/first-three-words-english | 35128 | 182.60 ± 3.8% | not timed | not timed | 201.11 ± 0.1% | 83.61 ± 13.2% | not timed | not timed | 183.62 ± 1.8% | | 0.99 | 0.91 | 2.18 |
| opt/prefilter/literal-english | 1 | 19605.18 ± 0.3% | not timed | not timed | 19805.63 ± 0.3% | 17504.03 ± 0.4% | not timed | not timed | 19635.34 ± 0.5% | | 1.00 | 0.99 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13525.31 ± 0.5% | not timed | not timed | 4314.58 ± 0.1% | 32.72 ± 0.4% | not timed | not timed | 13531.06 ± 0.2% | | 1.00 | 3.13 | 413.42 |
| opt/prefilter/literal-russian | 1 | 21437.37 ± 0.4% | not timed | not timed | 19795.36 ± 0.6% | 3320.70 ± 0.2% | not timed | not timed | 21463.07 ± 0.5% | | 1.00 | 1.08 | 6.46 |
| opt/prefilter/literal-casei-russian | 1 | 8563.73 ± 0.7% | not timed | not timed | 3883.39 ± 0.2% | 31.66 ± 0.5% | not timed | not timed | 8539.80 ± 0.4% | | 1.00 | 2.21 | 270.49 |
| opt/prefilter/rust-functions | 948 | 6770.74 ± 4.2% | not timed | not timed | 8859.68 ± 1.1% | 1870.40 ± 29.2% | not timed | not timed | 6759.63 ± 0.8% | | 1.00 | 0.76 | 3.62 |
| opt/reverse-anchored/word-end | 1 | 29576740.46 ± 0.2% | not timed | not timed | 21433334.23 ± 0.1% | 50.03 ± 0.1% | not timed | not timed | 29602065.17 ± 0.2% | | 1.00 | 1.38 | 591186.13 |
| opt/reverse-inner/holmes | 2593 | 9687.03 ± 0.7% | not timed | not timed | 9525.34 ± 0.6% | 24.08 ± 2.0% | not timed | not timed | 9804.10 ± 0.8% | | 0.99 | 1.02 | 402.28 |
| opt/reverse-inner/email | 47 | 35422.34 ± 1.1% | not timed | not timed | 43745.99 ± 2.5% | 32.40 ± 0.1% | not timed | not timed | 35429.21 ± 3.8% | | 1.00 | 0.81 | 1093.38 |
| opt/reverse-inner/factored-prefix | 3542 | 600.20 ± 0.3% | not timed | not timed | 596.61 ± 0.2% | 12.56 ± 0.1% | not timed | not timed | 601.06 ± 0.1% | | 1.00 | 1.01 | 47.80 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20890.42 ± 0.2% | not timed | not timed | 607.45 ± 0.2% | 75.10 ± 0.2% | not timed | not timed | 20556.34 ± 0.1% | | 1.02 | 34.39 | 278.15 |
| opt/reverse-inner/no-quadratic-forward | 0 | 665.02 ± 4.2% | not timed | not timed | 287.27 ± 0.2% | 24.83 ± 0.2% | not timed | not timed | 661.97 ± 4.5% | | 1.00 | 2.31 | 26.78 |
| opt/reverse-suffix/holmes | 4073 | 10323.16 ± 0.6% | not timed | not timed | 8466.19 ± 0.1% | 23.73 ± 2.3% | not timed | not timed | 10344.73 ± 0.3% | | 1.00 | 1.22 | 435.05 |
| opt/reverse-suffix/no-quadratic | 0 | 20539.54 ± 0.2% | not timed | not timed | 616.60 ± 0.5% | 75.21 ± 0.1% | not timed | not timed | 20797.15 ± 0.1% | | 0.99 | 33.31 | 273.08 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.39 ± 2.4% | not timed | not timed | 128.81 ± 1.4% | 13.14 ± 15.7% | not timed | not timed | 158.85 ± 3.3% | | 1.01 | 1.25 | 12.21 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 160.15 ± 11.5% | not timed | not timed | 130.54 ± 0.3% | 13.02 ± 15.6% | not timed | not timed | 159.56 ± 3.2% | | 1.00 | 1.23 | 12.30 |
| reported/i1095-word-repetition/unicode-search | 512 | 204.08 ± 22.9% | not timed | not timed | 0.55 ± 0.4% | 113.68 ± 1.5% | not timed | not timed | 203.75 ± 22.4% | | 1.00 | 371.62 | 1.80 |
| reported/i1095-word-repetition/ascii-search | 256 | 322.65 ± 0.2% | not timed | not timed | 294.08 ± 0.1% | 103.63 ± 1.4% | not timed | not timed | 322.62 ± 0.1% | | 1.00 | 1.10 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10185.72 ± 1.4% | not timed | not timed | 4490.05 ± 0.5% | 11.49 ± 0.1% | not timed | not timed | 10191.02 ± 0.7% | | 1.00 | 2.27 | 886.12 |
| reported/i13-subset-regex/original-unicode | 4094 | 10098.72 ± 14.2% | not timed | not timed | 249.97 ± 3.4% | 11.53 ± 1.5% | not timed | not timed | 9896.30 ± 15.0% | | 1.02 | 40.40 | 876.19 |
| reported/i13-subset-regex/big-ascii | 1955 | 9603.07 ± 2.1% | not timed | not timed | 67.87 ± 3.7% | 9.85 ± 0.1% | not timed | not timed | 9666.47 ± 3.5% | | 0.99 | 141.48 | 974.53 |
| reported/i13-subset-regex/big-unicode | 1955 | 9616.42 ± 2.7% | not timed | not timed | 12.18 ± 55.0% | 9.82 ± 0.1% | not timed | not timed | 9650.83 ± 2.9% | | 1.00 | 789.48 | 979.21 |
| reported/i13-subset-regex/huge-ascii | 55 | 9175.92 ± 2.3% | not timed | not timed | 11.04 ± 0.2% | 8.75 ± 0.1% | not timed | not timed | 9227.54 ± 2.4% | | 0.99 | 830.86 | 1048.75 |
| reported/i13-subset-regex/huge-unicode | 55 | 9073.33 ± 2.5% | not timed | not timed | 11.02 ± 0.4% | 8.75 ± 0.1% | not timed | not timed | 9187.23 ± 1.9% | | 0.99 | 823.39 | 1037.50 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.87 ± 0.1% | not timed | not timed | 11.04 ± 0.1% | 8.76 ± 1.5% | not timed | not timed | 5.88 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.85 ± 0.1% | not timed | not timed | 10.98 ± 0.3% | 8.75 ± 0.4% | not timed | not timed | 5.86 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 488.62 ± 0.3% | not timed | not timed | 104.04 ± 0.2% | 6.65 ± 0.4% | not timed | not timed | 488.11 ± 0.3% | | 1.00 | 4.70 | 73.49 |
| reported/i787-keywords/opt-ascii | 5674 | 488.50 ± 0.3% | not timed | not timed | 270.24 ± 0.2% | 10.31 ± 0.4% | not timed | not timed | 488.73 ± 0.4% | | 1.00 | 1.81 | 47.37 |
| slow/quadratic-regex-1x | 100 | 7.21 ± 0.4% | not timed | not timed | 4.95 ± 0.2% | 0.05 ± 0.1% | not timed | not timed | 7.21 ± 0.3% | | 1.00 | 1.46 | 145.72 |
| slow/quadratic-regex-2x | 199 | 3.46 ± 0.1% | not timed | not timed | 2.74 ± 0.1% | 0.01 ± 0.2% | not timed | not timed | 3.46 ± 0.3% | | 1.00 | 1.26 | 270.29 |
| slow/quadratic-haystack-1x | 100 | 22.51 ± 7.1% | not timed | not timed | 10.01 ± 0.2% | 1.02 ± 14.0% | not timed | not timed | 22.58 ± 2.5% | | 1.00 | 2.25 | 22.15 |
| slow/quadratic-haystack-2x | 200 | 20.06 ± 1.2% | not timed | not timed | 5.51 ± 0.4% | 0.55 ± 0.9% | not timed | not timed | 20.02 ± 7.4% | | 1.00 | 3.64 | 36.68 |
| unicode/codepoints/any-one | 1112064 | 289.44 ± 0.2% | not timed | not timed | 173.03 ± 0.2% | 18.41 ± 3.9% | not timed | not timed | 289.90 ± 0.3% | | 1.00 | 1.67 | 15.73 |
| unicode/codepoints/any-all | 4382592 | 288.00 ± 0.4% | not timed | not timed | 246.12 ± 0.3% | 117.26 ± 0.3% | not timed | not timed | 287.82 ± 0.6% | | 1.00 | 1.17 | 2.46 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.73 ± 0.7% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 605.46 ± 0.4% | not timed | not timed | 616.13 ± 0.1% | 135.43 ± 0.3% | not timed | not timed | 602.99 ± 0.7% | | 1.00 | 0.98 | 4.47 |
| unicode/overlapping-words/ascii | 6156 | 44.92 ± 0.3% | not timed | not timed | 38.95 ± 0.2% | 3.92 ± 1.6% | not timed | not timed | 44.91 ± 0.4% | | 1.00 | 1.15 | 11.45 |
| unicode/overlapping-words/english | 6156 | 18.14 ± 0.3% | not timed | not timed | 4.11 ± 0.2% | 2.36 ± 0.1% | not timed | not timed | 17.37 ± 0.3% | | 1.04 | 4.41 | 7.68 |
| unicode/overlapping-words/russian | 5710 | 8.93 ± 10.0% | not timed | not timed | 4.10 ± 0.2% | 6.27 ± 8.7% | not timed | not timed | 6.86 ± 2.2% | | 1.30 | 2.18 | 1.42 |
| unicode/word/boundary-any-english | 450561 | 124.45 ± 7.6% | not timed | not timed | 81.37 ± 0.1% | 11.70 ± 22.0% | not timed | not timed | 126.96 ± 0.4% | | 0.98 | 1.53 | 10.64 |
| unicode/word/boundary-long-english | 3466 | 615.71 ± 0.4% | not timed | not timed | 605.44 ± 0.2% | 32.70 ± 0.6% | not timed | not timed | 615.06 ± 0.1% | | 1.00 | 1.02 | 18.83 |
| unicode/word/around-holmes-english | 27 | 18147.84 ± 0.5% | not timed | not timed | 19499.93 ± 0.6% | 22.11 ± 0.8% | not timed | not timed | 18114.94 ± 0.6% | | 1.00 | 0.93 | 820.77 |
| wild/bibleref/long | 874 | 568.34 ± 0.4% | not timed | not timed | 582.98 ± 0.2% | 6.83 ± 0.4% | not timed | not timed | 567.99 ± 0.1% | | 1.00 | 0.97 | 83.24 |
| wild/bibleref/short | 30 | 28.83 ± 3.2% | not timed | not timed | 30.66 ± 0.2% | 13.91 ± 11.0% | not timed | not timed | 28.68 ± 4.9% | | 1.01 | 0.94 | 2.07 |
| wild/bibleref/line | 874 | 393.40 ± 1.5% | not timed | not timed | 213.18 ± 0.2% | 9.23 ± 8.4% | not timed | not timed | 393.20 ± 0.3% | | 1.00 | 1.85 | 42.63 |
| wild/caddy/caddy | 6 | 413.85 ± 8.5% | not timed | not timed | 245.79 ± 0.1% | 67.61 ± 17.3% | not timed | not timed | 413.58 ± 0.2% | | 1.00 | 1.68 | 6.12 |
| wild/dot-star-capture/rust-src-tools | 6 | 1052.13 ± 1.0% | not timed | not timed | 344.70 ± 0.2% | 13.45 ± 0.5% | not timed | not timed | 1052.28 ± 0.5% | | 1.00 | 3.05 | 78.22 |
| wild/ruff/noqa | 84 | 440.63 ± 0.2% | not timed | not timed | 460.85 ± 0.1% | 19.51 ± 1.9% | not timed | not timed | 439.96 ± 1.5% | | 1.00 | 0.96 | 22.58 |
| wild/ruff/unnecessary-coding-comment | 16 | 975.03 ± 0.5% | not timed | not timed | 700.34 ± 0.1% | 135.87 ± 3.9% | not timed | not timed | 973.48 ± 0.5% | | 1.00 | 1.39 | 7.18 |
| wild/ruff/string-quote-prefix | 2972 | 1416.14 ± 0.7% | not timed | not timed | 436.55 ± 0.2% | 315.35 ± 25.4% | not timed | not timed | 1417.67 ± 0.5% | | 1.00 | 3.24 | 4.49 |
| wild/ruff/space-around-operator | 1224378 | 222.08 ± 1.9% | not timed | not timed | 186.64 ± 0.1% | 18.28 ± 2.2% | not timed | not timed | 222.37 ± 1.4% | | 1.00 | 1.19 | 12.15 |
| wild/ruff/shebang | 282 | 1022.22 ± 0.4% | not timed | not timed | 329.26 ± 0.1% | 120.85 ± 9.7% | not timed | not timed | 1021.45 ± 0.4% | | 1.00 | 3.10 | 8.46 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13572.67 ± 0.8% | not timed | not timed | 13709.88 ± 1.3% | 6923.18 ± 0.9% | not timed | not timed | 13537.81 ± 0.3% | | 1.00 | 0.99 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12917.56 ± 0.2% | not timed | not timed | 13410.30 ± 0.5% | 6403.04 ± 0.8% | not timed | not timed | 12916.31 ± 0.7% | | 1.00 | 0.96 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12682.54 ± 0.6% | not timed | not timed | 13471.89 ± 2.2% | 6622.96 ± 36.7% | not timed | not timed | 12635.28 ± 4.2% | | 1.00 | 0.94 | 1.91 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9747.42 ± 0.5% | not timed | not timed | 13274.66 ± 0.8% | 6720.41 ± 0.7% | not timed | not timed | 9738.03 ± 0.4% | | 1.00 | 0.73 | 1.45 |
| wild/url/search | 234965 | 464.95 ± 0.5% | not timed | not timed | 65.13 ± 0.6% | 2.25 ± 0.8% | not timed | not timed | 465.78 ± 0.7% | | 1.00 | 7.14 | 207.08 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 1.8% | not timed | not timed | 0.01 ± 0.5% | 0.01 ± 24.5% | not timed | not timed | 0.03 ± 45.9% | | 0.99 | 3.08 | 4.07 |
| dictionary/compile/english-15 | 1 | 0.35 ± 25.2% | not timed | not timed | 0.07 ± 1.5% | 0.10 ± 12.5% | not timed | not timed | 0.35 ± 1.0% | | 1.00 | 5.07 | 3.41 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 4.1% | not timed | not timed | 0.02 ± 0.9% | 34.68 ± 7.0% | not timed | not timed | 0.22 ± 16.3% | | 1.03 | 12.32 | 0.0066 |
| reported/i1095-word-repetition/ascii-compile | 1 | 45.81 ± 2.3% | not timed | not timed | 11.52 ± 0.2% | 51.66 ± 17.7% | not timed | not timed | 46.12 ± 2.6% | | 0.99 | 3.98 | 0.89 |
| reported/i787-keywords/compile | 1 | 35.72 ± 19.3% | not timed | not timed | 2.12 ± 1.3% | 17.27 ± 17.4% | not timed | not timed | 36.13 ± 19.2% | | 0.99 | 16.88 | 2.07 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 346.22 ± 8.6% | not timed | not timed | 119.42 ± 0.4% | 576.95 ± 31.6% | not timed | not timed | 345.01 ± 1.7% | | 1.00 | 2.90 | 0.60 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.52 ± 1.5% | not timed | not timed | 4.12 ± 0.7% | 42.67 ± 8.5% | not timed | not timed | 45.86 ± 2.2% | | 0.99 | 11.04 | 1.07 |
| unicode/compile/one-letter | 53 | 6.25 ± 27.3% | not timed | not timed | 4.47 ± 0.7% | 63.03 ± 13.5% | not timed | not timed | 6.44 ± 8.2% | | 0.97 | 1.40 | 0.0991 |
| unicode/compile/fifty-letters | 1 | 1.01 ± 4.9% | not timed | not timed | 0.10 ± 0.9% | 64.72 ± 17.6% | not timed | not timed | 1.03 ± 4.7% | | 0.97 | 10.27 | 0.0155 |
| unicode/compile/fifty-letters-ascii | 1 | 214.49 ± 3.3% | not timed | not timed | 52.52 ± 0.3% | 171.00 ± 18.0% | not timed | not timed | 216.20 ± 3.8% | | 0.99 | 4.08 | 1.25 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 342.06 ± 16.3% | not timed | not timed | 47.18 ± 0.7% | 662.89 ± 30.8% | not timed | not timed | 337.21 ± 4.7% | | 1.01 | 7.25 | 0.52 |
| unicode/compile/match-every-line-ascii | 4 | 584.83 ± 7.5% | not timed | not timed | 144.16 ± 0.3% | 654.75 ± 31.6% | not timed | not timed | 586.58 ± 1.4% | | 1.00 | 4.06 | 0.89 |
| unicode/compile/negated-class-matches-codepoint | 1 | 287.85 ± 1.9% | not timed | not timed | 51.54 ± 0.4% | 1222.79 ± 14.9% | not timed | not timed | 287.76 ± 2.5% | | 1.00 | 5.58 | 0.24 |
| wild/bibleref/compile | 3 | 5.69 ± 1.5% | not timed | not timed | 1.90 ± 0.8% | 30.80 ± 5.3% | not timed | not timed | 5.70 ± 2.1% | | 1.00 | 3.00 | 0.18 |
| wild/url/compile | 1 | 0.48 ± 14.5% | not timed | not timed | 0.14 ± 1.4% | 0.44 ± 33.2% | not timed | not timed | 0.56 ± 14.6% | | 0.86 | 3.40 | 1.10 |

