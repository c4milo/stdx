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
| literal: a word | 217 | 18940.94 ± 0.5% | 10669.80 ± 0.4% | 33.86 ± 0.4% | 17946.37 ± 2.3% | 9172.76 ± 6.4% | 17.71 ± 0.4% | 85.89 ± 0.2% | 18912.02 ± 1.9% | 1.78 | 1.00 | 1.06 | 2.06 |
| literal: a word that is not there | 0 | 20969.45 ± 2.0% | 9765.47 ± 0.4% | 33.87 ± 0.5% | 19198.07 ± 1.6% | 27853.61 ± 1.9% | 17.52 ± 0.1% | 81.94 ± 0.0% | 21145.77 ± 2.5% | 2.15 | 0.99 | 1.09 | 0.75 |
| literal: one of four words | 661 | 6419.41 ± 0.8% | 1774.05 ± 0.3% | 16.78 ± 0.3% | 3936.14 ± 0.1% | 21.87 ± 0.1% | 5.44 ± 0.3% | 6.57 ± 0.1% | 6442.58 ± 0.6% | 3.62 | 1.00 | 1.63 | 293.56 |
| literal: a word in any case | 217 | 14154.60 ± 0.7% | 1902.45 ± 0.3% | 24.27 ± 0.4% | 3959.99 ± 0.2% | 38.02 ± 2.0% | refused | differs | 14200.89 ± 0.6% | 7.44 | 1.00 | 3.57 | 372.33 |
| literal: an href attribute | 33 | 15607.06 ± 2.5% | 610.60 ± 1.0% | 31.13 ± 0.2% | 17029.90 ± 1.9% | 2247.27 ± 0.5% | 13.49 ± 0.1% | 75.26 ± 0.2% | 15629.38 ± 0.5% | 25.56 | 1.00 | 0.92 | 6.94 |
| literal: a word, second text | 123 | 19267.48 ± 1.8% | 4518.77 ± 0.2% | 33.37 ± 0.5% | 17959.34 ± 1.9% | 7559.81 ± 4.6% | 20.50 ± 0.3% | 69.15 ± 0.2% | 19260.16 ± 1.2% | 4.26 | 1.00 | 1.07 | 2.55 |
| class: two capitalized words | 1331 | 1151.42 ± 0.4% | 600.42 ± 0.6% | 31.25 ± 0.1% | 584.79 ± 0.1% | 40.28 ± 1.5% | 14.96 ± 0.4% | 68.51 ± 0.4% | 1151.03 ± 0.4% | 1.92 | 1.00 | 1.97 | 28.58 |
| class: a word that ends in ing | 3399 | 574.77 ± 0.4% | 574.44 ± 0.5% | 20.84 ± 0.2% | 547.61 ± 0.1% | 29.61 ± 12.6% | 8.32 ± 0.1% | 18.20 ± 0.5% | 576.79 ± 0.6% | 1.00 | 1.00 | 1.05 | 19.41 |
| class: a word in capitals | 2332 | 1531.24 ± 0.4% | 606.24 ± 0.4% | 33.31 ± 0.3% | 571.70 ± 0.2% | 43.45 ± 10.3% | 17.38 ± 0.3% | 82.34 ± 0.4% | 1521.98 ± 0.4% | 2.53 | 1.01 | 2.68 | 35.24 |
| class: a number | 8288 | 2597.52 ± 0.4% | 845.87 ± 0.2% | 32.80 ± 0.4% | 1726.81 ± 0.2% | 39.65 ± 15.5% | 0.57 ± 0.1% | 56.59 ± 0.3% | 2601.62 ± 0.5% | 3.07 | 1.00 | 1.50 | 65.52 |
| class: two capitalized words, second text | 5359 | 520.95 ± 0.5% | 526.99 ± 0.3% | 27.85 ± 0.2% | 485.00 ± 0.1% | 35.31 ± 14.6% | 17.44 ± 0.3% | 63.68 ± 0.6% | 520.79 ± 0.4% | 0.99 | 1.00 | 1.07 | 14.75 |
| other: a word between two words | 6104 | 786.05 ± 0.1% | 600.26 ± 0.1% | 27.98 ± 0.4% | 737.35 ± 0.3% | 109.00 ± 15.9% | 11.45 ± 0.3% | 69.30 ± 0.3% | 787.08 ± 0.2% | 1.31 | 1.00 | 1.07 | 7.21 |
| other: a number before a unit, second text | 1481 | 6133.95 ± 0.8% | 1131.45 ± 0.1% | 31.63 ± 0.2% | 5634.07 ± 0.4% | 40.64 ± 0.2% | 18.58 ± 0.1% | 66.89 ± 0.3% | 6134.21 ± 0.8% | 5.42 | 1.00 | 1.09 | 150.93 |
| other: a heading's start tag | 110 | 14083.16 ± 1.4% | 743.03 ± 0.3% | 32.74 ± 0.2% | 1706.75 ± 0.3% | 1580.59 ± 2.6% | 16.45 ± 0.4% | 88.37 ± 0.4% | 14122.77 ± 0.8% | 18.95 | 1.00 | 8.25 | 8.91 |
| other: a whole word | 217 | 15852.71 ± 0.8% | 600.98 ± 1.9% | 34.42 ± 0.3% | 14424.97 ± 1.8% | 49.32 ± 0.1% | 13.45 ± 0.2% | 55.90 ± 0.2% | 15938.58 ± 2.8% | 26.38 | 0.99 | 1.10 | 321.46 |
| other: a line's first word, second text | 3716 | 2595.02 ± 0.7% | 591.04 ± 0.3% | 36.40 ± 0.3% | 1707.68 ± 0.6% | 62.11 ± 6.6% | refused | refused | 2589.94 ± 1.1% | 4.39 | 1.00 | 1.52 | 41.78 |
| other: fourteen octets before an x | 87 | 21032.36 ± 3.6% | 243.19 ± 0.3% | 7.85 ± 0.1% | 4004.06 ± 0.5% | 10.63 ± 0.1% | differs | 17.64 ± 0.1% | 20624.93 ± 5.7% | 86.48 | 1.02 | 5.25 | 1978.82 |
| other: a Greek word | 21815 | 529.25 ± 0.5% | 424.71 ± 0.2% | 41.90 ± 0.1% | 289.22 ± 0.2% | 47.69 ± 6.5% | differs | refused | 529.31 ± 0.7% | 1.25 | 1.00 | 1.83 | 11.10 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.56 ± 0.3% | 29.58 ± 0.2% | 1.03 ± 0.2% | 19.67 ± 0.2% | 2.78 ± 0.5% | differs | 3.99 ± 0.3% | 29.39 ± 0.4% | 1.00 | 1.01 | 1.50 | 10.65 |
| a UUID | 32895 | 24.79 ± 0.2% | 24.60 ± 0.2% | 0.86 ± 0.1% | 15.09 ± 0.6% | 3.10 ± 0.2% | 0.76 ± 0.3% | 3.59 ± 0.5% | 24.59 ± 0.3% | 1.01 | 1.01 | 1.64 | 8.01 |
| an IPv4 address | 33176 | 39.12 ± 0.6% | 39.06 ± 0.5% | 2.36 ± 0.2% | 28.90 ± 0.4% | 6.63 ± 0.1% | differs | 4.14 ± 0.1% | 39.12 ± 0.4% | 1.00 | 1.00 | 1.35 | 5.90 |
| a date and time | 32954 | 34.07 ± 0.4% | 34.20 ± 0.2% | 1.66 ± 0.1% | 21.04 ± 0.8% | 7.01 ± 0.2% | 1.33 ± 0.2% | 7.07 ± 0.1% | 34.13 ± 0.1% | 1.00 | 1.00 | 1.62 | 4.86 |
| a field path | 32606 | 32.96 ± 0.3% | 32.94 ± 0.2% | 1.16 ± 0.2% | 22.93 ± 0.6% | 3.50 ± 0.5% | differs | 2.90 ± 0.3% | 32.93 ± 0.1% | 1.00 | 1.00 | 1.44 | 9.42 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.27 ± 0.8% | 11.36 ± 0.5% | 11.15 ± 0.8% | 12.12 ± 0.1% | 4.98 ± 2.1% | 0.99 ± 0.3% | none | 11.34 ± 0.5% | 0.99 | 0.99 | 0.93 | 2.27 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 270.80 ± 0.3% | 270.70 ± 0.3% | 323.88 ± 0.3% | 85.94 ± 0.5% | 220.85 ± 0.5% | 506.48 ± 1.4% | 3741.99 ± 0.9% | 271.03 ± 0.2% | 1.00 | 1.00 | 3.15 | 1.23 |
| a UUID | 62 | 189.08 ± 0.3% | 188.97 ± 0.3% | 213.92 ± 0.2% | 45.80 ± 0.9% | 100.20 ± 0.7% | 204.45 ± 3.3% | 4475.36 ± 0.6% | 189.10 ± 0.2% | 1.00 | 1.00 | 4.13 | 1.89 |
| an IPv4 address | 29 | 430.44 ± 0.3% | 430.51 ± 0.3% | 579.42 ± 0.5% | 77.41 ± 0.8% | 132.25 ± 0.9% | 313.33 ± 0.7% | 7645.02 ± 0.2% | 430.85 ± 0.4% | 1.00 | 1.00 | 5.56 | 3.25 |
| a date and time | 56 | 288.10 ± 1.0% | 288.70 ± 0.3% | 348.67 ± 0.3% | 72.04 ± 0.2% | 137.30 ± 1.1% | 351.84 ± 1.8% | 4950.66 ± 0.6% | 288.98 ± 0.2% | 1.00 | 1.00 | 4.00 | 2.10 |
| a field path | 39 | 293.36 ± 0.6% | 293.16 ± 0.6% | 355.84 ± 0.6% | 78.63 ± 1.1% | 205.79 ± 1.1% | 537.54 ± 3.7% | 4833.47 ± 0.5% | 293.60 ± 0.3% | 1.00 | 1.00 | 3.73 | 1.43 |
| literal: a word | 7 | 598.53 ± 0.3% | 641.48 ± 0.5% | 1042.56 ± 0.7% | 500.50 ± 0.4% | 631.38 ± 0.9% | 1011.43 ± 0.5% | 30359.93 ± 0.2% | 598.96 ± 0.5% | 0.93 | 1.00 | 1.20 | 0.95 |
| literal: a word that is not there | 8 | 566.89 ± 0.5% | 610.96 ± 0.6% | 969.83 ± 0.9% | 459.13 ± 0.4% | 605.76 ± 1.4% | 952.13 ± 0.8% | 29002.56 ± 0.1% | 567.82 ± 0.8% | 0.93 | 1.00 | 1.23 | 0.94 |
| literal: one of four words | 26 | 241.25 ± 0.7% | 359.84 ± 0.7% | 463.12 ± 0.7% | 49.50 ± 0.8% | 243.11 ± 1.1% | 385.51 ± 0.2% | 15545.67 ± 0.2% | 241.54 ± 0.6% | 0.67 | 1.00 | 4.87 | 0.99 |
| literal: a word in any case | 11 | 452.23 ± 0.3% | 483.00 ± 0.6% | 680.67 ± 0.4% | 15.53 ± 0.4% | 651.50 ± 1.1% | refused | 23559.83 ± 0.3% | 452.08 ± 0.3% | 0.94 | 1.00 | 29.13 | 0.69 |
| literal: an href attribute | 12 | 312.80 ± 0.5% | 322.92 ± 0.3% | 400.96 ± 0.4% | 43.07 ± 2.1% | 499.68 ± 0.9% | 787.17 ± 0.4% | 21604.20 ± 0.1% | 313.24 ± 0.7% | 0.97 | 1.00 | 7.26 | 0.63 |
| literal: a word, second text | 10 | 513.97 ± 0.4% | 561.16 ± 0.5% | 850.89 ± 0.8% | 388.93 ± 0.8% | 538.92 ± 2.3% | 817.76 ± 0.6% | 26980.47 ± 0.1% | 514.99 ± 0.5% | 0.92 | 1.00 | 1.32 | 0.95 |
| class: two capitalized words | 23 | 453.11 ± 0.9% | 476.58 ± 0.5% | 663.19 ± 0.7% | 99.76 ± 0.3% | 505.23 ± 1.4% | 779.86 ± 1.6% | 6346.85 ± 0.1% | 452.59 ± 0.7% | 0.95 | 1.00 | 4.54 | 0.90 |
| class: a word that ends in ing | 9 | 570.40 ± 0.6% | 627.00 ± 0.6% | 1000.33 ± 0.5% | 133.29 ± 2.2% | 762.79 ± 0.6% | 1179.66 ± 0.5% | 15769.51 ± 0.1% | 569.84 ± 0.4% | 0.91 | 1.00 | 4.28 | 0.75 |
| class: a word in capitals | 16 | 542.70 ± 0.9% | 576.91 ± 1.2% | 874.84 ± 0.7% | 135.86 ± 0.6% | 753.38 ± 1.8% | 1086.16 ± 0.7% | 8333.44 ± 0.1% | 542.08 ± 1.1% | 0.94 | 1.00 | 3.99 | 0.72 |
| class: a number | 6 | 699.51 ± 0.9% | 750.16 ± 1.3% | 1331.42 ± 1.9% | 42.06 ± 0.6% | 1406.49 ± 0.8% | 2011.81 ± 1.7% | 22691.51 ± 0.2% | 698.21 ± 1.2% | 0.93 | 1.00 | 16.63 | 0.50 |
| class: two capitalized words, second text | 23 | 453.55 ± 0.6% | 475.56 ± 0.6% | 663.65 ± 0.6% | 102.70 ± 0.4% | 505.45 ± 1.1% | 798.36 ± 1.3% | 6346.28 ± 0.1% | 453.83 ± 0.4% | 0.95 | 1.00 | 4.42 | 0.90 |
| other: a word between two words | 13 | 509.78 ± 0.3% | 529.19 ± 0.6% | 772.50 ± 0.5% | 131.41 ± 0.9% | 503.33 ± 0.4% | 853.77 ± 0.6% | 14649.78 ± 0.0% | 509.82 ± 0.6% | 0.96 | 1.00 | 3.88 | 1.01 |
| other: a number before a unit, second text | 15 | 459.33 ± 0.8% | 502.42 ± 0.6% | 720.00 ± 1.2% | 39.42 ± 0.4% | 634.66 ± 0.9% | 954.62 ± 0.9% | 15211.18 ± 0.2% | 461.18 ± 0.3% | 0.91 | 1.00 | 11.65 | 0.72 |
| other: a heading's start tag | 13 | 331.24 ± 0.6% | 337.19 ± 0.3% | 422.62 ± 0.2% | 10.62 ± 28.6% | 631.07 ± 1.4% | 910.38 ± 1.4% | 18065.91 ± 0.1% | 331.87 ± 0.5% | 0.98 | 1.00 | 31.18 | 0.52 |
| other: a whole word | 11 | 533.23 ± 0.2% | 568.20 ± 0.7% | 854.95 ± 0.8% | 118.23 ± 1.6% | 568.69 ± 1.4% | 851.84 ± 3.0% | 26672.30 ± 0.1% | 532.84 ± 0.6% | 0.94 | 1.00 | 4.51 | 0.94 |
| other: a line's first word, second text | 17 | 530.25 ± 0.8% | 566.68 ± 0.8% | 858.76 ± 0.7% | 127.69 ± 0.2% | 713.40 ± 0.4% | refused | refused | 533.21 ± 0.5% | 0.94 | 0.99 | 4.15 | 0.74 |
| other: fourteen octets before an x | 16 | 105.08 ± 0.4% | 150.75 ± 0.9% | 167.44 ± 0.7% | 7.54 ± 17.0% | 455.33 ± 2.4% | 444.71 ± 0.6% | 12731.32 ± 0.5% | 105.33 ± 0.7% | 0.70 | 1.00 | 13.94 | 0.23 |
| other: a Greek word | 8 | 522.89 ± 0.3% | 659.39 ± 0.9% | 1086.98 ± 1.5% | 13.56 ± 17.1% | 1380.56 ± 0.2% | 1938.40 ± 0.4% | refused | 523.17 ± 0.7% | 0.79 | 1.00 | 38.57 | 0.38 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17234.60 ± 0.9% | not timed | not timed | 16195.76 ± 0.5% | 1956.03 ± 17.5% | not timed | not timed | 17261.18 ± 1.2% | | 1.00 | 1.06 | 8.81 |
| 01-literal/sherlock-casei-en | 522 | 11840.25 ± 2.4% | not timed | not timed | 3577.85 ± 0.3% | 32.45 ± 0.2% | not timed | not timed | 11870.52 ± 1.0% | | 1.00 | 3.31 | 364.84 |
| 01-literal/sherlock-ru | 724 | 17948.52 ± 0.6% | not timed | not timed | 17277.41 ± 0.8% | 1456.42 ± 14.1% | not timed | not timed | 17978.56 ± 0.5% | | 1.00 | 1.04 | 12.32 |
| 01-literal/sherlock-casei-ru | 746 | 6157.52 ± 0.4% | not timed | not timed | 3298.33 ± 0.2% | 31.66 ± 0.5% | not timed | not timed | 6169.52 ± 0.3% | | 1.00 | 1.87 | 194.48 |
| 01-literal/sherlock-zh | 30 | 18291.01 ± 0.7% | not timed | not timed | 18599.36 ± 0.9% | 2500.12 ± 8.2% | not timed | not timed | 18311.63 ± 0.3% | | 1.00 | 0.98 | 7.32 |
| 02-literal-alternate/sherlock-en | 714 | 6115.62 ± 0.2% | not timed | not timed | 3924.79 ± 0.2% | 16.61 ± 0.1% | not timed | not timed | 6122.94 ± 0.2% | | 1.00 | 1.56 | 368.28 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1965.94 ± 1.2% | not timed | not timed | 696.83 ± 0.3% | 11.02 ± 14.5% | not timed | not timed | 1979.09 ± 1.6% | | 0.99 | 2.82 | 178.32 |
| 02-literal-alternate/sherlock-ru | 899 | 5549.31 ± 0.4% | not timed | not timed | 3243.89 ± 0.2% | 22.63 ± 0.1% | not timed | not timed | 5560.66 ± 0.2% | | 1.00 | 1.71 | 245.19 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2055.91 ± 0.4% | not timed | not timed | 1225.56 ± 0.1% | 9.13 ± 0.2% | not timed | not timed | 2053.06 ± 0.5% | | 1.00 | 1.68 | 225.26 |
| 02-literal-alternate/sherlock-zh | 207 | 7321.96 ± 0.6% | not timed | not timed | 4154.01 ± 0.3% | 31.49 ± 0.1% | not timed | not timed | 7330.31 ± 0.4% | | 1.00 | 1.76 | 232.51 |
| 03-date/ascii | 111817 | 131.92 ± 0.8% | not timed | not timed | 95.84 ± 0.2% | 0.20 ± 1.7% | not timed | not timed | 132.62 ± 0.5% | | 0.99 | 1.38 | 651.24 |
| 04-ruff-noqa/real | 84 | 444.05 ± 0.2% | not timed | not timed | 482.38 ± 0.2% | 19.45 ± 1.1% | not timed | not timed | 444.75 ± 0.2% | | 1.00 | 0.92 | 22.83 |
| 04-ruff-noqa/tweaked | 44 | 840.45 ± 0.2% | not timed | not timed | 469.55 ± 0.2% | 365.65 ± 0.7% | not timed | not timed | 841.32 ± 0.2% | | 1.00 | 1.79 | 2.30 |
| 05-lexer-veryl/single | 124800 | 5.86 ± 5.0% | not timed | not timed | 5.42 ± 0.2% | 0.21 ± 4.4% | not timed | not timed | 5.90 ± 0.6% | | 0.99 | 1.08 | 28.45 |
| 06-cloud-flare-redos/original | 107 | 444.63 ± 0.2% | not timed | not timed | 215.93 ± 0.0% | 24.76 ± 0.2% | not timed | not timed | 444.32 ± 0.2% | | 1.00 | 2.06 | 17.96 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.77 ± 0.2% | not timed | not timed | 229.04 ± 0.1% | 26.67 ± 0.2% | not timed | not timed | 444.17 ± 0.3% | | 1.00 | 1.95 | 16.71 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.17 ± 0.1% | not timed | not timed | 256.13 ± 0.4% | 28.90 ± 0.3% | not timed | not timed | 626.90 ± 0.2% | | 1.00 | 2.45 | 21.70 |
| 07-unicode-character-data/parse-line | 558784 | 235.33 ± 2.3% | not timed | not timed | 184.31 ± 0.2% | 41.72 ± 12.2% | not timed | not timed | 237.13 ± 2.6% | | 0.99 | 1.28 | 5.64 |
| 08-words/all-english | 56691 | 125.00 ± 1.3% | not timed | not timed | 82.73 ± 0.3% | 11.86 ± 12.0% | not timed | not timed | 124.81 ± 0.8% | | 1.00 | 1.51 | 10.54 |
| 08-words/long-english | 839 | 616.42 ± 0.4% | not timed | not timed | 595.39 ± 0.1% | 32.34 ± 2.0% | not timed | not timed | 616.75 ± 0.9% | | 1.00 | 1.04 | 19.06 |
| 09-aws-keys/full | 0 | 999.05 ± 0.2% | not timed | not timed | 506.15 ± 0.1% | 64.48 ± 3.5% | not timed | not timed | 1000.71 ± 0.3% | | 1.00 | 1.97 | 15.49 |
| 09-aws-keys/quick | 0 | 961.05 ± 0.3% | not timed | not timed | 988.90 ± 0.2% | 417.71 ± 0.7% | not timed | not timed | 962.71 ± 0.1% | | 1.00 | 0.97 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 579.16 ± 0.9% | not timed | not timed | 510.43 ± 0.2% | 19.47 ± 0.7% | not timed | not timed | 576.16 ± 0.9% | | 1.01 | 1.13 | 29.75 |
| 10-bounded-repeat/letters-ru | 3475 | 505.46 ± 1.8% | not timed | not timed | 477.62 ± 0.0% | 22.25 ± 9.7% | not timed | not timed | 507.14 ± 1.3% | | 1.00 | 1.06 | 22.71 |
| 10-bounded-repeat/context | 53 | 106.50 ± 1.9% | not timed | not timed | 65.82 ± 0.7% | 19.79 ± 0.2% | not timed | not timed | 108.14 ± 1.7% | | 0.98 | 1.62 | 5.38 |
| 10-bounded-repeat/capitals | 11 | 634.60 ± 8.2% | not timed | not timed | 618.08 ± 0.1% | 36.53 ± 0.1% | not timed | not timed | 634.86 ± 8.3% | | 1.00 | 1.03 | 17.37 |
| 11-unstructured-to-json/extract | 600 | 90.29 ± 1.0% | not timed | not timed | 78.61 ± 0.1% | 48.73 ± 0.3% | not timed | not timed | 90.40 ± 0.2% | | 1.00 | 1.15 | 1.85 |
| 12-dictionary/single | 1 | 559.78 ± 1.6% | not timed | not timed | 561.57 ± 0.1% | 0.41 ± 0.2% | not timed | not timed | 560.85 ± 1.7% | | 1.00 | 1.00 | 1377.86 |
| 14-quadratic/1x | 100 | 22.56 ± 2.5% | not timed | not timed | 10.00 ± 0.1% | 0.98 ± 2.9% | not timed | not timed | 22.49 ± 1.8% | | 1.00 | 2.26 | 23.10 |
| 14-quadratic/2x | 200 | 20.21 ± 1.5% | not timed | not timed | 5.54 ± 0.2% | 0.53 ± 0.4% | not timed | not timed | 20.09 ± 1.2% | | 1.01 | 3.65 | 38.01 |
| 14-quadratic/10x | 1000 | 12.42 ± 0.4% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.8% | not timed | not timed | 12.40 ± 0.8% | | 1.00 | 10.24 | 107.76 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.14 ± 1.1% | not timed | not timed | 0.34 ± 1.0% | 0.55 ± 6.2% | not timed | not timed | 1.13 ± 1.6% | | 1.00 | 3.31 | 2.07 |
| 04-ruff-noqa/compile-real | 1 | 119.03 ± 1.3% | not timed | not timed | 13.68 ± 0.5% | 139.93 ± 2.3% | not timed | not timed | 119.22 ± 1.7% | | 1.00 | 8.70 | 0.85 |
| 05-lexer-veryl/compile-single | 1 | 14.99 ± 1.1% | not timed | not timed | 2.51 ± 0.4% | 6.42 ± 1.6% | not timed | not timed | 14.95 ± 1.8% | | 1.00 | 5.97 | 2.33 |
| 07-unicode-character-data/compile | 1 | 123.37 ± 1.4% | not timed | not timed | 26.03 ± 0.3% | 35.84 ± 1.4% | not timed | not timed | 123.56 ± 0.6% | | 1.00 | 4.74 | 3.44 |
| 09-aws-keys/compile-full | 1 | 56.38 ± 1.3% | not timed | not timed | 8.21 ± 0.6% | 23.31 ± 1.5% | not timed | not timed | 56.33 ± 1.0% | | 1.00 | 6.87 | 2.42 |
| 09-aws-keys/compile-quick | 1 | 200.52 ± 1.5% | not timed | not timed | 46.98 ± 0.3% | 133.87 ± 2.5% | not timed | not timed | 200.85 ± 0.7% | | 1.00 | 4.27 | 1.50 |
| 10-bounded-repeat/compile-context | 1 | 69.63 ± 0.9% | not timed | not timed | 11.05 ± 0.3% | 16.20 ± 2.8% | not timed | not timed | 69.20 ± 1.7% | | 1.01 | 6.30 | 4.30 |
| 10-bounded-repeat/compile-capitals | 1 | 82.38 ± 0.9% | not timed | not timed | 8.05 ± 0.2% | 23.97 ± 1.7% | not timed | not timed | 82.40 ± 0.8% | | 1.00 | 10.24 | 3.44 |
| 11-unstructured-to-json/compile | 1 | 192.66 ± 1.0% | not timed | not timed | 40.87 ± 0.9% | 68.26 ± 3.3% | not timed | not timed | 193.75 ± 1.3% | | 0.99 | 4.71 | 2.82 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.9% | not timed | not timed | 0.07 ± 11.7% | 0.10 ± 17.3% | not timed | not timed | 0.35 ± 0.5% | | 1.00 | 5.05 | 3.66 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.83 ± 0.3% | not timed | not timed | 6.68 ± 0.2% | 0.57 ± 20.0% | not timed | not timed | 7.83 ± 0.4% | | 1.00 | 1.17 | 13.78 |
| dictionary/search/english-10 | 690 | 425.85 ± 6.6% | not timed | not timed | 164.63 ± 1.5% | 0.00 ± 0.4% | not timed | not timed | 423.72 ± 7.1% | | 1.01 | 2.59 | 150116.77 |
| dictionary/search/english-15 | 15 | 556.10 ± 2.1% | not timed | not timed | 558.87 ± 0.1% | 0.36 ± 0.2% | not timed | not timed | 558.93 ± 2.0% | | 0.99 | 1.00 | 1524.27 |
| folly/awyer-inn-busted | 1 | 21083.03 ± 0.0% | not timed | not timed | 143.26 ± 0.1% | 43.17 ± 0.3% | not timed | not timed | 21159.24 ± 0.2% | | 1.00 | 147.16 | 488.41 |
| folly/literal-never-match-rare | 0 | 21109.63 ± 0.9% | not timed | not timed | 19923.54 ± 0.3% | 40928.98 ± 0.4% | not timed | not timed | 21124.97 ± 0.3% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12802.47 ± 2.9% | not timed | not timed | 19856.35 ± 0.2% | 2175.29 ± 0.2% | not timed | not timed | 12797.96 ± 2.4% | | 1.00 | 0.64 | 5.89 |
| folly/literal-never-match-tricksy | 1 | 8964.71 ± 0.2% | not timed | not timed | 4407.47 ± 0.1% | 3044.97 ± 0.1% | not timed | not timed | 8979.60 ± 0.0% | | 1.00 | 2.03 | 2.94 |
| grep/every-line | 239963 | 1305.83 ± 0.5% | not timed | not timed | 955.39 ± 0.3% | 368.18 ± 17.8% | not timed | not timed | 1309.53 ± 0.2% | | 1.00 | 1.37 | 3.55 |
| grep/long-words-ascii | 5073 | 526.44 ± 0.4% | not timed | not timed | 469.77 ± 0.1% | 46.24 ± 6.2% | not timed | not timed | 525.55 ± 0.3% | | 1.00 | 1.12 | 11.39 |
| imported/leipzig/twain | 811 | 18980.66 ± 2.6% | not timed | not timed | 19571.12 ± 0.3% | 11919.88 ± 10.1% | not timed | not timed | 18964.56 ± 0.6% | | 1.00 | 0.97 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9619.54 ± 2.5% | not timed | not timed | 4246.20 ± 0.1% | 37.64 ± 0.4% | not timed | not timed | 9757.32 ± 2.1% | | 0.99 | 2.27 | 255.57 |
| imported/leipzig/shing | 1540 | 14186.07 ± 4.5% | not timed | not timed | 13492.62 ± 0.4% | 33.98 ± 0.1% | not timed | not timed | 14750.68 ± 4.0% | | 0.96 | 1.05 | 417.49 |
| imported/leipzig/huck-saw | 262 | 8221.87 ± 3.2% | not timed | not timed | 5595.54 ± 0.2% | 31.53 ± 0.1% | not timed | not timed | 8454.70 ± 3.4% | | 0.97 | 1.47 | 260.76 |
| imported/leipzig/word-ending-nn | 262 | 601.76 ± 0.7% | not timed | not timed | 616.93 ± 0.2% | 24.82 ± 0.2% | not timed | not timed | 606.01 ± 0.9% | | 0.99 | 0.98 | 24.25 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10189.88 ± 1.0% | not timed | not timed | 4503.18 ± 0.3% | 11.49 ± 1.1% | not timed | not timed | 10256.75 ± 4.3% | | 0.99 | 2.26 | 886.68 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7811.81 ± 2.2% | not timed | not timed | 5481.31 ± 0.2% | 16.87 ± 0.0% | not timed | not timed | 7944.85 ± 2.4% | | 0.98 | 1.43 | 463.16 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4192.68 ± 1.1% | not timed | not timed | 415.33 ± 0.7% | 11.08 ± 0.1% | not timed | not timed | 4211.28 ± 1.1% | | 1.00 | 10.09 | 378.29 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7333.72 ± 2.7% | not timed | not timed | 614.82 ± 0.1% | 11.10 ± 0.0% | not timed | not timed | 7500.83 ± 3.0% | | 0.98 | 11.93 | 660.40 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7209.21 ± 2.8% | not timed | not timed | 615.05 ± 0.1% | 9.65 ± 0.0% | not timed | not timed | 7336.79 ± 3.0% | | 0.98 | 11.72 | 747.41 |
| imported/leipzig/tom-river | 2 | 6471.89 ± 2.2% | not timed | not timed | 5138.49 ± 0.1% | 31.00 ± 0.1% | not timed | not timed | 6602.77 ± 1.7% | | 0.98 | 1.26 | 208.78 |
| imported/leipzig/ing | 78424 | 601.71 ± 1.2% | not timed | not timed | 570.79 ± 0.1% | 28.29 ± 2.9% | not timed | not timed | 603.21 ± 0.6% | | 1.00 | 1.05 | 21.27 |
| imported/leipzig/ing-whitespace | 55248 | 1940.94 ± 1.0% | not timed | not timed | 2075.89 ± 0.3% | 20.54 ± 2.8% | not timed | not timed | 1946.67 ± 1.3% | | 1.00 | 0.93 | 94.49 |
| imported/leipzig/awyer-inn | 209 | 6387.36 ± 0.8% | not timed | not timed | 4279.31 ± 0.1% | 22.67 ± 0.1% | not timed | not timed | 6419.88 ± 1.4% | | 0.99 | 1.49 | 281.79 |
| imported/leipzig/quotes-bounded | 8886 | 2402.58 ± 0.9% | not timed | not timed | 3025.23 ± 0.3% | 38.21 ± 0.1% | not timed | not timed | 2411.32 ± 1.0% | | 1.00 | 0.79 | 62.88 |
| imported/leipzig/non-ascii-alternate | 2 | 12857.06 ± 3.1% | not timed | not timed | 5663.74 ± 0.1% | 50.50 ± 0.1% | not timed | not timed | 13086.58 ± 3.0% | | 0.98 | 2.27 | 254.61 |
| imported/leipzig/math-symbols | 69 | 1974.82 ± 0.6% | not timed | not timed | 618.66 ± 0.1% | 36.51 ± 0.1% | not timed | not timed | 1977.74 ± 0.4% | | 1.00 | 3.19 | 54.09 |
| imported/leipzig/bounded-strings-ending-z | 0 | 571.21 ± 0.1% | not timed | not timed | 617.17 ± 0.1% | 22.44 ± 0.2% | not timed | not timed | 574.88 ± 0.1% | | 0.99 | 0.93 | 25.45 |
| imported/lh3lh3-reb/uri | 17549 | 915.99 ± 0.1% | not timed | not timed | 1065.75 ± 0.2% | 28.01 ± 2.1% | not timed | not timed | 916.83 ± 0.2% | | 1.00 | 0.86 | 32.70 |
| imported/lh3lh3-reb/email | 15057 | 1319.60 ± 0.2% | not timed | not timed | 1164.42 ± 0.2% | 30.79 ± 2.4% | not timed | not timed | 1322.28 ± 0.1% | | 1.00 | 1.13 | 42.86 |
| imported/lh3lh3-reb/date | 668 | 1099.65 ± 0.2% | not timed | not timed | 1037.12 ± 0.3% | 50.28 ± 3.8% | not timed | not timed | 1101.59 ± 0.2% | | 1.00 | 1.06 | 21.87 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 657.40 ± 0.2% | not timed | not timed | 424.28 ± 0.2% | 15.65 ± 1.2% | not timed | not timed | 656.15 ± 0.1% | | 1.00 | 1.55 | 42.00 |
| imported/mariomka/email | 92 | 23461.18 ± 0.6% | not timed | not timed | 29229.33 ± 1.7% | 32.23 ± 0.2% | not timed | not timed | 23140.45 ± 0.6% | | 1.01 | 0.80 | 727.94 |
| imported/mariomka/uri | 5301 | 5584.23 ± 0.7% | not timed | not timed | 6109.74 ± 0.2% | 32.39 ± 0.4% | not timed | not timed | 5620.64 ± 0.5% | | 0.99 | 0.91 | 172.42 |
| imported/mariomka/ip | 5 | 2571.18 ± 2.6% | not timed | not timed | 2963.70 ± 0.2% | 20.81 ± 0.2% | not timed | not timed | 2570.68 ± 3.3% | | 1.00 | 0.87 | 123.53 |
| imported/rsc/no-exponential | 0 | 600.14 ± 0.6% | not timed | not timed | 322.96 ± 0.2% | 23.79 ± 0.6% | not timed | not timed | 608.02 ± 0.1% | | 0.99 | 1.86 | 25.23 |
| imported/rsc/literal | 1 | 2402.35 ± 2.4% | not timed | not timed | 1504.40 ± 6.8% | 187.96 ± 18.4% | not timed | not timed | 2399.32 ± 5.5% | | 1.00 | 1.60 | 12.78 |
| imported/rsc/not-literal | 2 | 876.06 ± 0.1% | not timed | not timed | 737.49 ± 0.3% | 46.08 ± 2.9% | not timed | not timed | 876.67 ± 9.4% | | 1.00 | 1.19 | 19.01 |
| imported/rsc/match-class | 1 | 1719.98 ± 0.1% | not timed | not timed | 1620.50 ± 0.3% | 58.29 ± 13.9% | not timed | not timed | 1719.76 ± 3.4% | | 1.00 | 1.06 | 29.51 |
| imported/rsc/match-class-in-range | 1 | 1719.92 ± 0.4% | not timed | not timed | 2291.04 ± 6.4% | 59.71 ± 7.3% | not timed | not timed | 1722.17 ± 3.1% | | 1.00 | 0.75 | 28.80 |
| imported/rsc/match-class-unicode | 1 | 551.37 ± 0.7% | not timed | not timed | 514.36 ± 0.1% | 72.34 ± 0.1% | not timed | not timed | 550.49 ± 0.9% | | 1.00 | 1.07 | 7.62 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1444.73 ± 0.2% | not timed | not timed | 915.24 ± 0.1% | 229.04 ± 1.0% | not timed | not timed | 1442.01 ± 0.1% | | 1.00 | 1.58 | 6.31 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21641.48 ± 0.2% | not timed | not timed | 14025.71 ± 0.0% | 3438.06 ± 0.6% | not timed | not timed | 21667.45 ± 0.2% | | 1.00 | 1.54 | 6.29 |
| imported/rsc/anchored-literal-short-match | 4 | 707.08 ± 4.9% | not timed | not timed | 482.62 ± 0.2% | 85.05 ± 11.7% | not timed | not timed | 717.10 ± 4.8% | | 0.99 | 1.47 | 8.31 |
| imported/rsc/anchored-literal-long-match | 4 | 10638.32 ± 2.3% | not timed | not timed | 7266.42 ± 0.2% | 1248.97 ± 5.7% | not timed | not timed | 10772.46 ± 2.2% | | 0.99 | 1.46 | 8.52 |
| imported/rsc/one-pass-short | 17 | 425.91 ± 1.4% | not timed | not timed | 216.57 ± 0.1% | 30.62 ± 13.3% | not timed | not timed | 425.86 ± 5.2% | | 1.00 | 1.97 | 13.91 |
| imported/rsc/one-pass-short-not | 17 | 280.07 ± 6.8% | not timed | not timed | 225.93 ± 0.2% | 30.39 ± 10.3% | not timed | not timed | 278.31 ± 2.4% | | 1.01 | 1.24 | 9.21 |
| imported/rsc/one-pass-long-prefix | 26 | 378.06 ± 8.0% | not timed | not timed | 281.27 ± 0.1% | 96.03 ± 14.0% | not timed | not timed | 385.64 ± 1.7% | | 0.98 | 1.34 | 3.94 |
| imported/rsc/one-pass-long-prefix-not | 26 | 384.06 ± 3.8% | not timed | not timed | 279.41 ± 0.1% | 66.69 ± 18.8% | not timed | not timed | 372.76 ± 2.0% | | 1.03 | 1.37 | 5.76 |
| imported/rsc/long-needle1 | 31 | 21893.60 ± 0.3% | not timed | not timed | 20111.85 ± 0.1% | 3.76 ± 0.2% | not timed | not timed | 21876.07 ± 0.3% | | 1.00 | 1.09 | 5826.05 |
| imported/rsc/long-needle2 | 31 | 22065.07 ± 0.1% | not timed | not timed | 215.81 ± 0.1% | 3.75 ± 0.2% | not timed | not timed | 22069.11 ± 0.2% | | 1.00 | 102.24 | 5881.34 |
| imported/rsc/easy0-32 | 26 | 1395.94 ± 0.0% | not timed | not timed | 1596.31 ± 2.1% | 148.43 ± 20.4% | not timed | not timed | 1407.50 ± 2.0% | | 0.99 | 0.87 | 9.40 |
| imported/rsc/easy0-1k | 26 | 12850.47 ± 0.0% | not timed | not timed | 12414.02 ± 1.1% | 2309.97 ± 13.9% | not timed | not timed | 12849.96 ± 1.9% | | 1.00 | 1.04 | 5.56 |
| imported/rsc/easy0-32k | 26 | 22605.27 ± 1.6% | not timed | not timed | 20393.27 ± 0.2% | 18812.47 ± 22.1% | not timed | not timed | 22668.20 ± 0.1% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21166.92 ± 3.5% | not timed | not timed | 19403.72 ± 1.5% | 35412.15 ± 3.9% | not timed | not timed | 21293.69 ± 0.7% | | 0.99 | 1.09 | 0.60 |
| imported/rsc/easy1-32 | 19 | 784.49 ± 5.7% | not timed | not timed | 646.86 ± 0.2% | 131.70 ± 14.8% | not timed | not timed | 797.50 ± 0.6% | | 0.98 | 1.21 | 5.96 |
| imported/rsc/easy1-1k | 19 | 16397.14 ± 2.1% | not timed | not timed | 13149.88 ± 0.3% | 2481.43 ± 17.1% | not timed | not timed | 16337.75 ± 0.3% | | 1.00 | 1.25 | 6.61 |
| imported/rsc/easy1-32k | 19 | 512490.18 ± 0.1% | not timed | not timed | 417965.31 ± 0.1% | 20501.55 ± 24.4% | not timed | not timed | 512023.10 ± 2.8% | | 1.00 | 1.23 | 25.00 |
| imported/rsc/easy1-1mb | 19 | 16488893.76 ± 0.2% | not timed | not timed | 13376871.77 ± 0.3% | 38314.24 ± 1.7% | not timed | not timed | 16456184.54 ± 0.4% | | 1.00 | 1.23 | 430.36 |
| imported/rsc/medium-32 | 27 | 779.29 ± 1.8% | not timed | not timed | 643.15 ± 0.5% | 69.78 ± 12.7% | not timed | not timed | 779.14 ± 0.1% | | 1.00 | 1.21 | 11.17 |
| imported/rsc/medium-1k | 27 | 13852.93 ± 0.4% | not timed | not timed | 11449.95 ± 0.1% | 71.84 ± 0.4% | not timed | not timed | 13866.40 ± 0.2% | | 1.00 | 1.21 | 192.84 |
| imported/rsc/medium-32k | 27 | 428547.73 ± 0.8% | not timed | not timed | 355987.73 ± 0.3% | 48.80 ± 0.1% | not timed | not timed | 432304.13 ± 0.7% | | 0.99 | 1.20 | 8781.24 |
| imported/rsc/medium-1mb | 27 | 13831851.75 ± 0.3% | not timed | not timed | 11474165.08 ± 0.2% | 48.68 ± 0.1% | not timed | not timed | 13846204.78 ± 0.5% | | 1.00 | 1.21 | 284153.37 |
| imported/rsc/hard-32 | 58 | 420.26 ± 2.0% | not timed | not timed | 368.40 ± 0.1% | 49.68 ± 8.9% | not timed | not timed | 418.62 ± 0.3% | | 1.00 | 1.14 | 8.46 |
| imported/rsc/hard-1k | 27 | 13393.75 ± 1.1% | not timed | not timed | 11533.70 ± 0.3% | 40.50 ± 0.1% | not timed | not timed | 13503.23 ± 0.2% | | 0.99 | 1.16 | 330.74 |
| imported/rsc/hard-32k | 27 | 417546.30 ± 0.9% | not timed | not timed | 366438.22 ± 0.2% | 29.38 ± 0.0% | not timed | not timed | 421738.99 ± 0.2% | | 0.99 | 1.14 | 14210.68 |
| imported/rsc/hard-1mb | 51 | 8388462.73 ± 0.4% | not timed | not timed | 7327942.26 ± 0.3% | 29.40 ± 0.1% | not timed | not timed | 8375820.52 ± 0.2% | | 1.00 | 1.14 | 285323.22 |
| imported/rsc/reallyhard0-32 | 58 | 267.42 ± 2.3% | not timed | not timed | 222.04 ± 0.1% | 49.43 ± 13.7% | not timed | not timed | 267.62 ± 0.1% | | 1.00 | 1.20 | 5.41 |
| imported/rsc/reallyhard0-1k | 27 | 582.25 ± 0.8% | not timed | not timed | 582.86 ± 0.2% | 40.65 ± 0.1% | not timed | not timed | 579.54 ± 0.6% | | 1.00 | 1.00 | 14.32 |
| imported/rsc/reallyhard0-32k | 27 | 601.52 ± 0.9% | not timed | not timed | 615.90 ± 0.1% | 29.39 ± 0.1% | not timed | not timed | 596.54 ± 0.7% | | 1.01 | 0.98 | 20.46 |
| imported/rsc/reallyhard0-1mb | 51 | 562.96 ± 0.4% | not timed | not timed | 617.13 ± 0.2% | 29.36 ± 0.1% | not timed | not timed | 566.67 ± 1.8% | | 0.99 | 0.91 | 19.17 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.51 ± 2.0% | not timed | not timed | 197.74 ± 0.2% | 60.98 ± 13.7% | not timed | not timed | 291.52 ± 2.0% | | 1.00 | 1.47 | 4.78 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6907.81 ± 0.1% | not timed | not timed | 5954.60 ± 0.2% | 34.33 ± 1.5% | not timed | not timed | 6926.79 ± 0.1% | | 1.00 | 1.16 | 201.21 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21729.76 ± 0.0% | not timed | not timed | 19263.08 ± 0.1% | 25.05 ± 0.5% | not timed | not timed | 21737.28 ± 0.1% | | 1.00 | 1.13 | 867.49 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 20968.86 ± 2.3% | not timed | not timed | 19468.14 ± 2.0% | 25.00 ± 0.9% | not timed | not timed | 20974.67 ± 2.7% | | 1.00 | 1.08 | 838.70 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.41 ± 1.8% | not timed | not timed | 213.08 ± 0.2% | 60.39 ± 13.7% | not timed | not timed | 285.14 ± 1.8% | | 1.00 | 1.33 | 4.71 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5846.47 ± 0.1% | not timed | not timed | 6172.38 ± 0.2% | 33.90 ± 2.5% | not timed | not timed | 5864.13 ± 0.1% | | 1.00 | 0.95 | 172.48 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21124.05 ± 0.1% | not timed | not timed | 19164.52 ± 0.1% | 25.13 ± 0.1% | not timed | not timed | 21133.51 ± 0.1% | | 1.00 | 1.10 | 840.69 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20782.61 ± 1.2% | not timed | not timed | 18981.34 ± 2.5% | 25.17 ± 0.2% | not timed | not timed | 20847.94 ± 1.2% | | 1.00 | 1.09 | 825.79 |
| imported/sherlock/name-sherlock | 776 | 19504.82 ± 2.3% | not timed | not timed | 18376.43 ± 0.5% | 10115.18 ± 16.7% | not timed | not timed | 19539.61 ± 1.6% | | 1.00 | 1.06 | 1.93 |
| imported/sherlock/name-holmes | 2766 | 14547.71 ± 1.6% | not timed | not timed | 15404.45 ± 0.4% | 3288.46 ± 10.6% | not timed | not timed | 14693.59 ± 1.1% | | 0.99 | 0.94 | 4.42 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19530.04 ± 2.3% | not timed | not timed | 18389.96 ± 0.4% | 8070.51 ± 39.8% | not timed | not timed | 19523.05 ± 2.4% | | 1.00 | 1.06 | 2.42 |
| imported/sherlock/name-sherlock-casei | 816 | 15349.00 ± 0.4% | not timed | not timed | 4005.44 ± 0.3% | 32.38 ± 1.0% | not timed | not timed | 15358.39 ± 0.6% | | 1.00 | 3.83 | 474.10 |
| imported/sherlock/name-holmes-casei | 2802 | 9252.96 ± 5.3% | not timed | not timed | 3305.81 ± 0.1% | 37.30 ± 1.0% | not timed | not timed | 9294.12 ± 2.1% | | 1.00 | 2.80 | 248.08 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12229.39 ± 0.2% | not timed | not timed | 3944.30 ± 0.1% | 32.38 ± 0.3% | not timed | not timed | 12228.18 ± 0.7% | | 1.00 | 3.10 | 377.64 |
| imported/sherlock/name-whitespace | 1461 | 15247.72 ± 0.2% | not timed | not timed | 14499.73 ± 0.5% | 7416.36 ± 24.0% | not timed | not timed | 15284.13 ± 1.9% | | 1.00 | 1.05 | 2.06 |
| imported/sherlock/name-alt1 | 1142 | 11555.36 ± 2.2% | not timed | not timed | 16309.18 ± 1.2% | 4140.71 ± 47.7% | not timed | not timed | 11578.23 ± 0.5% | | 1.00 | 0.71 | 2.79 |
| imported/sherlock/name-alt2 | 3542 | 8857.05 ± 0.3% | not timed | not timed | 3818.04 ± 0.1% | 31.18 ± 0.1% | not timed | not timed | 8856.14 ± 0.3% | | 1.00 | 2.32 | 284.03 |
| imported/sherlock/name-alt3 | 4507 | 5538.77 ± 0.5% | not timed | not timed | 3628.05 ± 0.2% | 9.94 ± 0.4% | not timed | not timed | 5546.37 ± 0.3% | | 1.00 | 1.53 | 557.39 |
| imported/sherlock/name-alt3-casei | 4593 | 1510.48 ± 1.8% | not timed | not timed | 285.31 ± 0.3% | 6.42 ± 0.1% | not timed | not timed | 1520.22 ± 1.6% | | 0.99 | 5.29 | 235.19 |
| imported/sherlock/name-alt4 | 3686 | 6384.74 ± 0.1% | not timed | not timed | 3787.31 ± 0.2% | 31.18 ± 0.1% | not timed | not timed | 6401.50 ± 0.2% | | 1.00 | 1.69 | 204.74 |
| imported/sherlock/name-alt4-casei | 4254 | 2772.59 ± 3.6% | not timed | not timed | 2584.66 ± 0.2% | 19.76 ± 12.8% | not timed | not timed | 2787.95 ± 1.5% | | 0.99 | 1.07 | 140.28 |
| imported/sherlock/name-alt5 | 4028 | 6333.47 ± 0.4% | not timed | not timed | 3743.82 ± 0.1% | 21.79 ± 0.1% | not timed | not timed | 6341.50 ± 0.2% | | 1.00 | 1.69 | 290.72 |
| imported/sherlock/name-alt5-casei | 4104 | 3480.60 ± 1.8% | not timed | not timed | 2228.95 ± 0.2% | 14.28 ± 0.2% | not timed | not timed | 3491.00 ± 1.0% | | 1.00 | 1.56 | 243.73 |
| imported/sherlock/no-match-uncommon | 0 | 21447.64 ± 0.6% | not timed | not timed | 19506.86 ± 0.5% | 35800.44 ± 0.9% | not timed | not timed | 21423.47 ± 0.4% | | 1.00 | 1.10 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19266.12 ± 0.2% | not timed | not timed | 19508.47 ± 0.5% | 1288.43 ± 1.7% | not timed | not timed | 19238.78 ± 0.4% | | 1.00 | 0.99 | 14.95 |
| imported/sherlock/no-match-really-common | 0 | 15142.58 ± 0.3% | not timed | not timed | 18558.88 ± 1.0% | 1272.81 ± 1.5% | not timed | not timed | 15131.45 ± 0.4% | | 1.00 | 0.82 | 11.90 |
| imported/sherlock/the-lower | 21654 | 2211.88 ± 1.0% | not timed | not timed | 2309.09 ± 0.3% | 236.91 ± 16.2% | not timed | not timed | 2224.58 ± 0.9% | | 0.99 | 0.96 | 9.34 |
| imported/sherlock/the-upper | 2223 | 12019.32 ± 1.9% | not timed | not timed | 13439.09 ± 0.5% | 2648.46 ± 16.6% | not timed | not timed | 12155.36 ± 1.8% | | 0.99 | 0.89 | 4.54 |
| imported/sherlock/the-casei | 23961 | 1931.72 ± 0.4% | not timed | not timed | 1311.81 ± 0.4% | 34.71 ± 29.5% | not timed | not timed | 1932.38 ± 1.0% | | 1.00 | 1.47 | 55.65 |
| imported/sherlock/everything-greedy | 581881 | 279.10 ± 0.8% | not timed | not timed | 164.35 ± 0.1% | 28.89 ± 34.9% | not timed | not timed | 279.56 ± 0.4% | | 1.00 | 1.70 | 9.66 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.12 ± 0.1% | not timed | not timed | 213.24 ± 0.4% | 32.89 ± 0.2% | not timed | not timed | 489.99 ± 0.1% | | 1.00 | 2.30 | 14.93 |
| imported/sherlock/letters | 447175 | 60.08 ± 7.7% | not timed | not timed | 32.97 ± 0.1% | 6.18 ± 25.0% | not timed | not timed | 60.12 ± 6.6% | | 1.00 | 1.82 | 9.73 |
| imported/sherlock/letters-upper | 14180 | 441.19 ± 1.2% | not timed | not timed | 369.18 ± 0.2% | 29.62 ± 20.7% | not timed | not timed | 444.06 ± 0.4% | | 0.99 | 1.20 | 14.90 |
| imported/sherlock/letters-lower | 432995 | 61.13 ± 1.0% | not timed | not timed | 33.69 ± 0.1% | 5.32 ± 39.6% | not timed | not timed | 61.42 ± 0.6% | | 1.00 | 1.81 | 11.49 |
| imported/sherlock/words | 447639 | 112.10 ± 1.0% | not timed | not timed | 82.52 ± 0.2% | 13.88 ± 5.4% | not timed | not timed | 111.98 ± 0.7% | | 1.00 | 1.36 | 8.08 |
| imported/sherlock/before-holmes | 4073 | 10303.14 ± 0.2% | not timed | not timed | 8404.61 ± 0.4% | 24.06 ± 1.4% | not timed | not timed | 10306.06 ± 0.1% | | 1.00 | 1.23 | 428.28 |
| imported/sherlock/before-after-holmes | 2593 | 9665.51 ± 0.8% | not timed | not timed | 9499.22 ± 0.3% | 24.06 ± 1.0% | not timed | not timed | 9707.37 ± 0.9% | | 1.00 | 1.02 | 401.76 |
| imported/sherlock/holmes-cochar-watson | 150 | 5246.95 ± 0.4% | not timed | not timed | 3423.50 ± 0.1% | 30.91 ± 0.1% | not timed | not timed | 5246.13 ± 0.4% | | 1.00 | 1.53 | 169.76 |
| imported/sherlock/holmes-coword-watson | 14309 | 1263.22 ± 4.7% | not timed | not timed | 1119.37 ± 0.2% | 6.75 ± 0.3% | not timed | not timed | 1266.96 ± 5.1% | | 1.00 | 1.13 | 187.04 |
| imported/sherlock/quotes | 14437 | 1458.53 ± 0.3% | not timed | not timed | 1760.71 ± 0.8% | 35.10 ± 0.1% | not timed | not timed | 1445.31 ± 0.5% | | 1.01 | 0.83 | 41.56 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17206.60 ± 0.1% | not timed | not timed | 16006.92 ± 0.6% | 36.72 ± 0.1% | not timed | not timed | 17225.29 ± 0.1% | | 1.00 | 1.07 | 468.54 |
| imported/sherlock/word-ending-n | 35297 | 470.91 ± 1.1% | not timed | not timed | 409.00 ± 0.1% | 23.44 ± 17.5% | not timed | not timed | 472.63 ± 0.2% | | 1.00 | 1.15 | 20.09 |
| imported/sherlock/repeated-class-negation | 2130 | 12424.34 ± 0.3% | not timed | not timed | 10707.21 ± 0.5% | 11.56 ± 0.3% | not timed | not timed | 12431.51 ± 0.3% | | 1.00 | 1.16 | 1074.32 |
| imported/sherlock/ing-suffix | 20547 | 559.32 ± 0.4% | not timed | not timed | 516.29 ± 0.1% | 28.82 ± 0.1% | not timed | not timed | 558.46 ± 0.5% | | 1.00 | 1.08 | 19.40 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1659.99 ± 0.5% | not timed | not timed | 2092.49 ± 0.1% | 20.49 ± 0.3% | not timed | not timed | 1660.77 ± 0.2% | | 1.00 | 0.79 | 81.00 |
| opt/accelerate/whole-line | 239963 | 457.17 ± 0.2% | not timed | not timed | 370.71 ± 0.6% | 92.07 ± 15.5% | not timed | not timed | 457.06 ± 0.4% | | 1.00 | 1.23 | 4.97 |
| opt/accelerate/non-dna | 16745 | 427.32 ± 1.2% | not timed | not timed | 401.06 ± 0.3% | 29.23 ± 18.6% | not timed | not timed | 429.09 ± 0.3% | | 1.00 | 1.07 | 14.62 |
| opt/backtrack/words-english | 40536 | 134.32 ± 0.2% | not timed | not timed | 97.11 ± 0.3% | 19.87 ± 7.1% | not timed | not timed | 134.33 ± 1.9% | | 1.00 | 1.38 | 6.76 |
| opt/fixed-length/too-small-ascii | 0 | 1339.92 ± 0.5% | not timed | not timed | 707.57 ± 0.9% | 79.90 ± 0.7% | not timed | not timed | 1346.19 ± 0.3% | | 1.00 | 1.89 | 16.77 |
| opt/fixed-length/too-big-ascii | 0 | 10392.32 ± 0.4% | not timed | not timed | 5745.41 ± 0.7% | 126.17 ± 0.1% | not timed | not timed | 10445.32 ± 0.4% | | 0.99 | 1.81 | 82.37 |
| opt/fixed-length/go33484-1 | 0 | 2008065.08 ± 0.3% | not timed | not timed | 1103966.99 ± 0.4% | 61589.99 ± 0.5% | not timed | not timed | 1999283.48 ± 0.4% | | 1.00 | 1.82 | 32.60 |
| opt/fixed-length/go33484-2 | 0 | 2007862.36 ± 0.6% | not timed | not timed | 1096128.23 ± 0.7% | 32462.83 ± 1.6% | not timed | not timed | 1997214.81 ± 0.5% | | 1.01 | 1.83 | 61.85 |
| opt/fixed-length/go33484-3 | 0 | 200513.96 ± 0.6% | not timed | not timed | 110301.36 ± 0.5% | 763.22 ± 0.3% | not timed | not timed | 199847.45 ± 1.0% | | 1.00 | 1.82 | 262.72 |
| opt/literal-alt/one-pattern | 1 | 560.51 ± 3.8% | not timed | not timed | 539.35 ± 0.2% | 0.40 ± 0.2% | not timed | not timed | 559.92 ± 1.6% | | 1.00 | 1.04 | 1416.07 |
| opt/onepass/fn-predicate | 916 | 381.45 ± 0.8% | not timed | not timed | 340.33 ± 0.1% | 201.15 ± 16.2% | not timed | not timed | 382.38 ± 0.8% | | 1.00 | 1.12 | 1.90 |
| opt/onepass/first-three-words-english | 35128 | 183.30 ± 1.8% | not timed | not timed | 202.89 ± 0.3% | 77.97 ± 14.8% | not timed | not timed | 185.08 ± 1.4% | | 0.99 | 0.90 | 2.35 |
| opt/prefilter/literal-english | 1 | 19111.30 ± 1.0% | not timed | not timed | 19323.96 ± 0.6% | 17242.19 ± 0.3% | not timed | not timed | 19133.29 ± 0.9% | | 1.00 | 0.99 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13437.23 ± 0.4% | not timed | not timed | 4303.03 ± 0.2% | 32.71 ± 0.5% | not timed | not timed | 13448.28 ± 0.3% | | 1.00 | 3.12 | 410.84 |
| opt/prefilter/literal-russian | 1 | 21674.99 ± 0.3% | not timed | not timed | 20040.43 ± 0.4% | 3313.31 ± 0.2% | not timed | not timed | 21673.77 ± 0.3% | | 1.00 | 1.08 | 6.54 |
| opt/prefilter/literal-casei-russian | 1 | 8579.52 ± 0.2% | not timed | not timed | 3880.87 ± 0.2% | 31.77 ± 0.3% | not timed | not timed | 8581.88 ± 0.2% | | 1.00 | 2.21 | 270.04 |
| opt/prefilter/rust-functions | 948 | 6799.28 ± 0.1% | not timed | not timed | 8966.71 ± 0.5% | 1870.03 ± 0.3% | not timed | not timed | 6808.60 ± 0.3% | | 1.00 | 0.76 | 3.64 |
| opt/reverse-anchored/word-end | 1 | 29364726.55 ± 0.1% | not timed | not timed | 21682098.44 ± 0.3% | 50.39 ± 0.1% | not timed | not timed | 29228483.02 ± 0.1% | | 1.00 | 1.35 | 582737.44 |
| opt/reverse-inner/holmes | 2593 | 9677.26 ± 0.6% | not timed | not timed | 9501.28 ± 0.7% | 24.15 ± 0.5% | not timed | not timed | 9697.33 ± 0.7% | | 1.00 | 1.02 | 400.66 |
| opt/reverse-inner/email | 47 | 35629.65 ± 2.3% | not timed | not timed | 44877.95 ± 0.6% | 32.42 ± 0.1% | not timed | not timed | 36243.24 ± 3.6% | | 0.98 | 0.79 | 1099.00 |
| opt/reverse-inner/factored-prefix | 3542 | 594.45 ± 0.7% | not timed | not timed | 594.79 ± 0.2% | 12.51 ± 0.1% | not timed | not timed | 593.11 ± 0.6% | | 1.00 | 1.00 | 47.51 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20329.52 ± 0.2% | not timed | not timed | 613.19 ± 0.4% | 74.82 ± 0.1% | not timed | not timed | 20582.32 ± 0.1% | | 0.99 | 33.15 | 271.73 |
| opt/reverse-inner/no-quadratic-forward | 0 | 671.14 ± 4.8% | not timed | not timed | 287.65 ± 0.0% | 24.83 ± 0.1% | not timed | not timed | 668.68 ± 5.0% | | 1.00 | 2.33 | 27.03 |
| opt/reverse-suffix/holmes | 4073 | 10279.18 ± 0.1% | not timed | not timed | 8430.24 ± 0.2% | 24.15 ± 1.0% | not timed | not timed | 10278.85 ± 0.4% | | 1.00 | 1.22 | 425.66 |
| opt/reverse-suffix/no-quadratic | 0 | 20458.53 ± 0.2% | not timed | not timed | 616.54 ± 0.5% | 74.71 ± 0.1% | not timed | not timed | 20570.14 ± 0.2% | | 0.99 | 33.18 | 273.86 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 158.06 ± 11.3% | not timed | not timed | 131.10 ± 0.0% | 13.72 ± 12.4% | not timed | not timed | 159.05 ± 2.1% | | 0.99 | 1.21 | 11.52 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 159.55 ± 1.9% | not timed | not timed | 130.31 ± 0.2% | 13.12 ± 15.1% | not timed | not timed | 160.66 ± 3.1% | | 0.99 | 1.22 | 12.16 |
| reported/i1095-word-repetition/unicode-search | 512 | 206.62 ± 22.1% | not timed | not timed | 0.55 ± 0.3% | 111.86 ± 7.6% | not timed | not timed | 203.07 ± 22.1% | | 1.02 | 373.87 | 1.85 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.34 ± 0.2% | not timed | not timed | 294.11 ± 0.1% | 103.19 ± 3.3% | not timed | not timed | 321.54 ± 0.3% | | 1.00 | 1.09 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10211.93 ± 0.9% | not timed | not timed | 4502.60 ± 0.3% | 11.50 ± 0.1% | not timed | not timed | 10270.28 ± 2.0% | | 0.99 | 2.27 | 887.90 |
| reported/i13-subset-regex/original-unicode | 4094 | 10184.14 ± 4.2% | not timed | not timed | 252.82 ± 3.2% | 11.52 ± 1.5% | not timed | not timed | 10222.73 ± 1.2% | | 1.00 | 40.28 | 884.08 |
| reported/i13-subset-regex/big-ascii | 1955 | 9679.39 ± 2.2% | not timed | not timed | 68.09 ± 3.6% | 9.85 ± 0.2% | not timed | not timed | 9775.19 ± 2.7% | | 0.99 | 142.16 | 983.06 |
| reported/i13-subset-regex/big-unicode | 1955 | 9630.41 ± 2.7% | not timed | not timed | 12.21 ± 54.9% | 9.85 ± 0.3% | not timed | not timed | 9703.66 ± 2.5% | | 0.99 | 788.55 | 977.56 |
| reported/i13-subset-regex/huge-ascii | 55 | 9251.48 ± 2.7% | not timed | not timed | 11.02 ± 0.1% | 8.77 ± 0.1% | not timed | not timed | 9269.45 ± 2.5% | | 1.00 | 839.56 | 1054.95 |
| reported/i13-subset-regex/huge-unicode | 55 | 9186.16 ± 43.2% | not timed | not timed | 11.01 ± 0.3% | 8.77 ± 0.0% | not timed | not timed | 9257.92 ± 6.5% | | 0.99 | 834.29 | 1047.71 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.07 ± 0.0% | not timed | not timed | 11.03 ± 0.1% | 8.75 ± 1.2% | not timed | not timed | 6.00 ± 0.1% | | 1.01 | 0.55 | 0.69 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.07 ± 0.1% | not timed | not timed | 11.02 ± 0.3% | 8.75 ± 0.3% | not timed | not timed | 6.03 ± 0.1% | | 1.01 | 0.55 | 0.69 |
| reported/i787-keywords/ascii | 5674 | 480.42 ± 0.3% | not timed | not timed | 104.23 ± 0.1% | 6.55 ± 0.2% | not timed | not timed | 479.22 ± 0.4% | | 1.00 | 4.61 | 73.35 |
| reported/i787-keywords/opt-ascii | 5674 | 479.82 ± 0.3% | not timed | not timed | 275.93 ± 0.2% | 10.30 ± 0.4% | not timed | not timed | 480.80 ± 0.2% | | 1.00 | 1.74 | 46.57 |
| slow/quadratic-regex-1x | 100 | 7.17 ± 0.3% | not timed | not timed | 4.95 ± 0.4% | 0.05 ± 0.3% | not timed | not timed | 7.10 ± 0.1% | | 1.01 | 1.45 | 145.35 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.4% | not timed | not timed | 2.75 ± 0.2% | 0.01 ± 0.2% | not timed | not timed | 3.34 ± 0.4% | | 1.03 | 1.25 | 270.82 |
| slow/quadratic-haystack-1x | 100 | 22.64 ± 6.2% | not timed | not timed | 10.05 ± 0.2% | 1.01 ± 13.2% | not timed | not timed | 22.67 ± 2.2% | | 1.00 | 2.25 | 22.37 |
| slow/quadratic-haystack-2x | 200 | 20.22 ± 1.1% | not timed | not timed | 5.54 ± 0.1% | 0.55 ± 0.8% | not timed | not timed | 20.17 ± 6.9% | | 1.00 | 3.65 | 37.10 |
| unicode/codepoints/any-one | 1112064 | 293.12 ± 0.8% | not timed | not timed | 175.62 ± 0.2% | 18.48 ± 1.6% | not timed | not timed | 292.27 ± 0.6% | | 1.00 | 1.67 | 15.86 |
| unicode/codepoints/any-all | 4382592 | 290.92 ± 0.4% | not timed | not timed | 246.62 ± 0.3% | 117.25 ± 0.1% | not timed | not timed | 290.42 ± 0.8% | | 1.00 | 1.18 | 2.48 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.77 ± 0.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.37 ± 0.5% | not timed | not timed | 614.15 ± 0.3% | 134.31 ± 0.4% | not timed | not timed | 602.07 ± 0.3% | | 1.00 | 0.98 | 4.49 |
| unicode/overlapping-words/ascii | 6156 | 45.21 ± 0.5% | not timed | not timed | 39.31 ± 0.2% | 3.93 ± 0.4% | not timed | not timed | 45.15 ± 0.7% | | 1.00 | 1.15 | 11.50 |
| unicode/overlapping-words/english | 6156 | 26.47 ± 3.3% | not timed | not timed | 6.14 ± 0.1% | 2.34 ± 0.4% | not timed | not timed | 26.14 ± 3.6% | | 1.01 | 4.31 | 11.32 |
| unicode/overlapping-words/russian | 5710 | 13.02 ± 6.4% | not timed | not timed | 5.41 ± 0.5% | 6.22 ± 11.3% | not timed | not timed | 12.82 ± 0.3% | | 1.02 | 2.41 | 2.09 |
| unicode/word/boundary-any-english | 450561 | 125.13 ± 7.7% | not timed | not timed | 82.66 ± 0.1% | 12.11 ± 22.9% | not timed | not timed | 125.42 ± 0.4% | | 1.00 | 1.51 | 10.33 |
| unicode/word/boundary-long-english | 3466 | 604.91 ± 1.7% | not timed | not timed | 606.18 ± 0.3% | 32.62 ± 0.4% | not timed | not timed | 608.32 ± 1.2% | | 0.99 | 1.00 | 18.54 |
| unicode/word/around-holmes-english | 27 | 17944.19 ± 0.4% | not timed | not timed | 18927.69 ± 0.6% | 22.28 ± 0.7% | not timed | not timed | 17898.03 ± 0.4% | | 1.00 | 0.95 | 805.47 |
| wild/bibleref/long | 874 | 568.10 ± 0.2% | not timed | not timed | 584.60 ± 0.3% | 6.81 ± 0.3% | not timed | not timed | 566.85 ± 0.2% | | 1.00 | 0.97 | 83.45 |
| wild/bibleref/short | 30 | 29.27 ± 8.2% | not timed | not timed | 32.16 ± 0.4% | 14.18 ± 9.5% | not timed | not timed | 29.36 ± 1.5% | | 1.00 | 0.91 | 2.06 |
| wild/bibleref/line | 874 | 396.23 ± 0.2% | not timed | not timed | 223.01 ± 0.2% | 9.16 ± 0.2% | not timed | not timed | 395.26 ± 0.3% | | 1.00 | 1.78 | 43.27 |
| wild/caddy/caddy | 6 | 419.32 ± 9.5% | not timed | not timed | 249.02 ± 0.2% | 67.76 ± 13.0% | not timed | not timed | 419.67 ± 0.3% | | 1.00 | 1.68 | 6.19 |
| wild/dot-star-capture/rust-src-tools | 6 | 1053.82 ± 0.5% | not timed | not timed | 344.65 ± 0.4% | 13.57 ± 0.1% | not timed | not timed | 1054.12 ± 0.5% | | 1.00 | 3.06 | 77.64 |
| wild/ruff/noqa | 84 | 443.43 ± 0.5% | not timed | not timed | 475.29 ± 0.1% | 19.52 ± 3.3% | not timed | not timed | 444.46 ± 0.8% | | 1.00 | 0.93 | 22.71 |
| wild/ruff/unnecessary-coding-comment | 16 | 977.32 ± 0.5% | not timed | not timed | 691.89 ± 0.6% | 137.08 ± 13.3% | not timed | not timed | 969.71 ± 0.5% | | 1.01 | 1.41 | 7.13 |
| wild/ruff/string-quote-prefix | 2972 | 1412.06 ± 0.8% | not timed | not timed | 500.82 ± 0.1% | 378.64 ± 35.7% | not timed | not timed | 1410.98 ± 0.8% | | 1.00 | 2.82 | 3.73 |
| wild/ruff/space-around-operator | 1224378 | 226.08 ± 2.1% | not timed | not timed | 189.12 ± 0.1% | 18.41 ± 1.6% | not timed | not timed | 226.30 ± 2.0% | | 1.00 | 1.20 | 12.28 |
| wild/ruff/shebang | 282 | 1018.81 ± 0.5% | not timed | not timed | 327.13 ± 0.1% | 118.07 ± 11.0% | not timed | not timed | 1019.88 ± 0.5% | | 1.00 | 3.11 | 8.63 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13529.53 ± 0.4% | not timed | not timed | 13864.75 ± 0.5% | 6876.53 ± 0.9% | not timed | not timed | 13531.54 ± 0.2% | | 1.00 | 0.98 | 1.97 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12853.02 ± 0.6% | not timed | not timed | 13534.80 ± 0.5% | 6393.70 ± 1.1% | not timed | not timed | 12884.59 ± 0.4% | | 1.00 | 0.95 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12610.14 ± 1.0% | not timed | not timed | 13642.28 ± 0.3% | 6578.64 ± 0.3% | not timed | not timed | 12622.47 ± 0.3% | | 1.00 | 0.92 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9741.23 ± 0.2% | not timed | not timed | 13649.12 ± 0.3% | 6713.20 ± 2.2% | not timed | not timed | 9749.76 ± 0.2% | | 1.00 | 0.71 | 1.45 |
| wild/url/search | 234965 | 463.07 ± 0.5% | not timed | not timed | 65.73 ± 0.3% | 2.19 ± 0.7% | not timed | not timed | 448.22 ± 0.5% | | 1.03 | 7.04 | 211.02 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 9.2% | not timed | not timed | 0.01 ± 0.9% | 0.01 ± 13.9% | not timed | not timed | 0.03 ± 1.5% | | 1.00 | 3.03 | 4.07 |
| dictionary/compile/english-15 | 1 | 0.35 ± 0.8% | not timed | not timed | 0.07 ± 0.4% | 0.11 ± 11.0% | not timed | not timed | 0.35 ± 31.9% | | 1.00 | 4.99 | 3.29 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 13.4% | not timed | not timed | 0.02 ± 0.6% | 35.57 ± 3.3% | not timed | not timed | 0.23 ± 2.8% | | 0.98 | 11.73 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.96 ± 5.1% | not timed | not timed | 11.56 ± 0.3% | 63.18 ± 14.1% | not timed | not timed | 48.14 ± 20.7% | | 1.00 | 4.15 | 0.76 |
| reported/i787-keywords/compile | 1 | 36.67 ± 2.0% | not timed | not timed | 2.13 ± 1.2% | 16.65 ± 23.8% | not timed | not timed | 36.43 ± 18.3% | | 1.01 | 17.24 | 2.20 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 422.75 ± 3.6% | not timed | not timed | 117.64 ± 0.2% | 565.57 ± 24.4% | not timed | not timed | 426.20 ± 0.5% | | 0.99 | 3.59 | 0.75 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 49.22 ± 1.9% | not timed | not timed | 4.07 ± 0.7% | 44.32 ± 20.5% | not timed | not timed | 49.91 ± 7.9% | | 0.99 | 12.09 | 1.11 |
| unicode/compile/one-letter | 53 | 6.71 ± 2.6% | not timed | not timed | 4.56 ± 0.6% | 66.55 ± 5.8% | not timed | not timed | 6.69 ± 12.3% | | 1.00 | 1.47 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.04 ± 15.4% | not timed | not timed | 0.10 ± 0.3% | 68.21 ± 4.3% | not timed | not timed | 1.06 ± 16.0% | | 0.98 | 10.41 | 0.0152 |
| unicode/compile/fifty-letters-ascii | 1 | 244.91 ± 2.8% | not timed | not timed | 52.56 ± 0.1% | 199.57 ± 32.8% | not timed | not timed | 246.78 ± 8.6% | | 0.99 | 4.66 | 1.23 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 360.43 ± 17.6% | not timed | not timed | 47.01 ± 0.7% | 678.62 ± 17.9% | not timed | not timed | 372.53 ± 1.3% | | 0.97 | 7.67 | 0.53 |
| unicode/compile/match-every-line-ascii | 4 | 676.20 ± 12.6% | not timed | not timed | 144.09 ± 0.1% | 683.37 ± 26.5% | not timed | not timed | 682.37 ± 1.9% | | 0.99 | 4.69 | 0.99 |
| unicode/compile/negated-class-matches-codepoint | 1 | 334.27 ± 5.7% | not timed | not timed | 48.76 ± 0.2% | 1189.31 ± 26.7% | not timed | not timed | 336.48 ± 5.8% | | 0.99 | 6.86 | 0.28 |
| wild/bibleref/compile | 3 | 5.86 ± 4.0% | not timed | not timed | 1.93 ± 0.8% | 32.63 ± 3.3% | not timed | not timed | 5.99 ± 3.8% | | 0.98 | 3.04 | 0.18 |
| wild/url/compile | 1 | 0.50 ± 14.6% | not timed | not timed | 0.14 ± 0.8% | 0.46 ± 6.3% | not timed | not timed | 0.56 ± 16.6% | | 0.89 | 3.45 | 1.08 |

