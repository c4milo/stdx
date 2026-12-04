# bench-regex

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 9V74 80-Core Processor |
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
| literal: a word | 217 | 49416.69 ± 11.4% | 11923.28 ± 0.2% | 34.43 ± 1.0% | 39023.42 ± 0.9% | 12341.44 ± 3.9% | 12.96 ± 4.6% | 103.99 ± 13.8% | 49284.50 ± 0.6% | 4.14 | 1.00 | 1.27 | 4.00 |
| literal: a word that is not there | 0 | 64251.43 ± 0.4% | 11121.84 ± 0.2% | 34.52 ± 0.7% | 46110.31 ± 0.3% | 44502.26 ± 0.2% | 12.85 ± 0.2% | 96.89 ± 0.3% | 64253.63 ± 0.3% | 5.78 | 1.00 | 1.39 | 1.44 |
| literal: one of four words | 661 | 15591.79 ± 7.8% | 1667.71 ± 3.6% | 18.28 ± 1.5% | 11161.48 ± 1.1% | 24.92 ± 0.9% | 4.49 ± 0.3% | 7.98 ± 3.3% | 15581.14 ± 7.8% | 9.35 | 1.00 | 1.40 | 625.56 |
| literal: a word in any case | 217 | 43758.76 ± 0.8% | 1782.14 ± 0.7% | 25.57 ± 0.9% | 11357.11 ± 0.2% | 47.20 ± 0.5% | refused | differs | 43735.04 ± 0.2% | 24.55 | 1.00 | 3.85 | 927.05 |
| literal: an href attribute | 33 | 41577.47 ± 0.9% | 616.09 ± 0.1% | 33.13 ± 0.3% | 34970.41 ± 0.5% | 2913.32 ± 6.5% | 9.73 ± 0.3% | 90.04 ± 0.2% | 41532.29 ± 0.7% | 67.49 | 1.00 | 1.19 | 14.27 |
| literal: a word, second text | 123 | 53306.70 ± 0.9% | 6351.63 ± 0.5% | 34.01 ± 1.7% | 39847.53 ± 1.2% | 11104.34 ± 7.5% | 14.50 ± 0.9% | 87.47 ± 0.3% | 53240.38 ± 0.3% | 8.39 | 1.00 | 1.34 | 4.80 |
| class: two capitalized words | 1331 | 1109.29 ± 0.8% | 612.27 ± 0.3% | 31.88 ± 8.1% | 576.37 ± 0.6% | 44.45 ± 0.8% | 11.06 ± 0.2% | 80.21 ± 0.3% | 1109.11 ± 0.4% | 1.81 | 1.00 | 1.92 | 24.95 |
| class: a word that ends in ing | 3399 | 583.92 ± 0.3% | 583.53 ± 0.4% | 22.51 ± 1.0% | 540.14 ± 0.4% | 32.81 ± 3.4% | 6.23 ± 0.6% | 20.12 ± 0.3% | 584.00 ± 1.7% | 1.00 | 1.00 | 1.08 | 17.80 |
| class: a word in capitals | 2332 | 1545.92 ± 0.5% | 617.17 ± 1.0% | 33.64 ± 1.6% | 564.88 ± 0.4% | 47.99 ± 17.2% | 12.45 ± 1.0% | 101.59 ± 10.5% | 1541.22 ± 6.6% | 2.50 | 1.00 | 2.74 | 32.21 |
| class: a number | 8288 | 3084.93 ± 0.9% | 849.56 ± 0.4% | 34.20 ± 0.7% | 1798.32 ± 2.2% | 46.82 ± 12.2% | 0.39 ± 0.7% | 72.29 ± 1.0% | 3043.29 ± 1.1% | 3.63 | 1.01 | 1.72 | 65.89 |
| class: two capitalized words, second text | 5359 | 521.50 ± 0.2% | 525.02 ± 0.4% | 29.05 ± 0.2% | 478.22 ± 0.4% | 38.47 ± 5.4% | 12.70 ± 0.3% | 74.30 ± 0.3% | 520.54 ± 0.6% | 0.99 | 1.00 | 1.09 | 13.56 |
| other: a word between two words | 6104 | 863.70 ± 2.2% | 602.63 ± 3.6% | 28.83 ± 0.3% | 814.63 ± 0.2% | 122.84 ± 10.0% | 8.59 ± 0.3% | 81.82 ± 0.4% | 868.22 ± 4.5% | 1.43 | 0.99 | 1.06 | 7.03 |
| other: a number before a unit, second text | 1481 | 10568.55 ± 0.7% | 1179.71 ± 0.5% | 32.50 ± 0.2% | 8302.00 ± 0.6% | 44.90 ± 1.1% | 13.28 ± 0.2% | 77.23 ± 0.9% | 10578.10 ± 1.1% | 8.96 | 1.00 | 1.27 | 235.40 |
| other: a heading's start tag | 110 | 24736.52 ± 0.4% | 747.58 ± 0.3% | 34.30 ± 0.6% | 2628.17 ± 1.7% | 1972.31 ± 7.6% | 11.88 ± 0.4% | 107.06 ± 1.2% | 24792.41 ± 0.3% | 33.09 | 1.00 | 9.41 | 12.54 |
| other: a whole word | 217 | 31056.56 ± 0.6% | 608.75 ± 0.1% | 32.78 ± 0.9% | 28362.54 ± 0.8% | 54.19 ± 0.5% | 11.20 ± 0.3% | 62.91 ± 0.4% | 31163.32 ± 0.2% | 51.02 | 1.00 | 1.09 | 573.10 |
| other: a line's first word, second text | 3716 | 3056.31 ± 4.1% | 598.02 ± 0.4% | 35.76 ± 0.8% | 2320.37 ± 3.2% | 70.47 ± 3.1% | refused | refused | 3077.64 ± 2.7% | 5.11 | 0.99 | 1.32 | 43.37 |
| other: fourteen octets before an x | 87 | 35172.60 ± 0.6% | 249.11 ± 0.5% | 9.10 ± 6.8% | 3572.21 ± 2.1% | 11.60 ± 3.7% | differs | 21.83 ± 1.1% | 35087.46 ± 2.6% | 141.19 | 1.00 | 9.85 | 3031.25 |
| other: a Greek word | 21815 | 566.10 ± 0.5% | 437.98 ± 3.2% | 44.37 ± 0.6% | 304.32 ± 0.3% | 57.13 ± 30.3% | differs | refused | 568.73 ± 0.3% | 1.29 | 1.00 | 1.86 | 9.91 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 32.25 ± 0.6% | 32.38 ± 2.6% | 1.12 ± 0.3% | 19.83 ± 0.3% | 2.69 ± 1.3% | differs | 4.00 ± 0.6% | 32.18 ± 2.9% | 1.00 | 1.00 | 1.63 | 11.99 |
| a UUID | 32895 | 27.74 ± 0.2% | 27.72 ± 1.7% | 0.89 ± 2.4% | 15.08 ± 2.8% | 3.02 ± 5.9% | 0.52 ± 0.9% | 3.73 ± 2.2% | 27.73 ± 0.2% | 1.00 | 1.00 | 1.84 | 9.18 |
| an IPv4 address | 33176 | 39.92 ± 1.3% | 40.63 ± 14.3% | 2.44 ± 1.3% | 28.43 ± 0.2% | 6.96 ± 1.1% | differs | 4.28 ± 0.7% | 40.74 ± 0.6% | 0.98 | 0.98 | 1.40 | 5.74 |
| a date and time | 32954 | 37.72 ± 0.4% | 38.10 ± 0.5% | 1.84 ± 9.3% | 21.68 ± 0.6% | 8.22 ± 1.8% | 0.92 ± 0.1% | 7.69 ± 3.5% | 38.05 ± 7.4% | 0.99 | 0.99 | 1.74 | 4.59 |
| a field path | 32606 | 35.01 ± 0.4% | 35.10 ± 0.1% | 1.20 ± 1.9% | 22.93 ± 3.9% | 3.51 ± 17.1% | differs | 2.98 ± 1.7% | 34.73 ± 0.3% | 1.00 | 1.01 | 1.53 | 9.97 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.07 ± 0.8% | 11.02 ± 0.7% | 11.04 ± 1.1% | 13.41 ± 1.3% | 5.84 ± 2.4% | 0.76 ± 0.4% | none | 11.09 ± 1.0% | 1.00 | 1.00 | 0.83 | 1.89 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 240.23 ± 0.3% | 240.38 ± 0.3% | 285.53 ± 0.8% | 99.70 ± 12.3% | 241.41 ± 1.6% | 705.61 ± 4.3% | 4965.83 ± 1.6% | 240.25 ± 0.1% | 1.00 | 1.00 | 2.41 | 1.00 |
| a UUID | 62 | 161.59 ± 0.2% | 161.73 ± 0.3% | 182.88 ± 0.1% | 59.09 ± 1.5% | 117.58 ± 1.0% | 255.23 ± 2.2% | 5592.64 ± 0.8% | 161.64 ± 0.3% | 1.00 | 1.00 | 2.73 | 1.37 |
| an IPv4 address | 29 | 454.78 ± 0.2% | 455.32 ± 0.1% | 650.80 ± 0.3% | 87.36 ± 0.7% | 148.97 ± 5.3% | 412.49 ± 10.9% | 8946.16 ± 2.3% | 455.04 ± 0.2% | 1.00 | 1.00 | 5.21 | 3.05 |
| a date and time | 56 | 335.63 ± 0.9% | 336.90 ± 0.7% | 435.37 ± 0.8% | 85.06 ± 0.6% | 160.00 ± 1.4% | 470.84 ± 0.5% | 5761.74 ± 1.7% | 335.63 ± 16.5% | 1.00 | 1.00 | 3.95 | 2.10 |
| a field path | 39 | 238.30 ± 0.2% | 238.60 ± 1.1% | 283.35 ± 0.2% | 93.88 ± 2.1% | 227.43 ± 4.7% | 753.36 ± 1.3% | 6091.83 ± 0.9% | 238.58 ± 1.4% | 1.00 | 1.00 | 2.54 | 1.05 |
| literal: a word | 7 | 685.96 ± 0.2% | 730.57 ± 2.5% | 1368.41 ± 16.4% | 642.46 ± 19.1% | 785.11 ± 7.2% | 1597.16 ± 0.4% | 34081.14 ± 0.4% | 685.91 ± 0.3% | 0.94 | 1.00 | 1.07 | 0.87 |
| literal: a word that is not there | 8 | 659.43 ± 6.0% | 707.24 ± 0.5% | 1284.04 ± 10.9% | 586.72 ± 0.8% | 753.40 ± 1.0% | 1488.29 ± 0.3% | 33407.95 ± 0.3% | 661.82 ± 0.7% | 0.93 | 1.00 | 1.12 | 0.88 |
| literal: one of four words | 26 | 265.86 ± 0.8% | 426.32 ± 5.8% | 589.72 ± 4.3% | 52.99 ± 1.0% | 289.44 ± 1.7% | 577.77 ± 1.8% | 20881.55 ± 2.9% | 264.84 ± 4.1% | 0.62 | 1.00 | 5.02 | 0.92 |
| literal: a word in any case | 11 | 475.38 ± 0.5% | 504.56 ± 12.3% | 761.74 ± 0.5% | 18.80 ± 17.3% | 818.30 ± 2.4% | refused | 27703.92 ± 0.2% | 475.39 ± 0.5% | 0.94 | 1.00 | 25.29 | 0.58 |
| literal: an href attribute | 12 | 369.63 ± 10.4% | 384.38 ± 0.1% | 517.52 ± 0.7% | 50.28 ± 0.9% | 565.95 ± 0.8% | 1244.60 ± 2.0% | 24393.51 ± 0.7% | 370.15 ± 0.2% | 0.96 | 1.00 | 7.35 | 0.65 |
| literal: a word, second text | 10 | 612.90 ± 1.3% | 662.97 ± 1.7% | 1146.00 ± 0.5% | 541.48 ± 2.7% | 645.02 ± 2.7% | 1290.35 ± 2.4% | 31903.75 ± 1.6% | 608.06 ± 1.4% | 0.92 | 1.01 | 1.13 | 0.95 |
| class: two capitalized words | 23 | 479.46 ± 2.1% | 526.24 ± 3.8% | 797.27 ± 2.1% | 118.59 ± 1.3% | 589.61 ± 3.5% | 1221.88 ± 1.9% | 8096.52 ± 2.1% | 474.09 ± 1.8% | 0.91 | 1.01 | 4.04 | 0.81 |
| class: a word that ends in ing | 9 | 576.78 ± 2.7% | 664.06 ± 1.3% | 1232.31 ± 3.0% | 149.35 ± 2.0% | 837.98 ± 3.9% | 1837.88 ± 4.4% | 19092.89 ± 4.3% | 576.19 ± 2.1% | 0.87 | 1.00 | 3.86 | 0.69 |
| class: a word in capitals | 16 | 524.87 ± 2.6% | 579.58 ± 2.2% | 1005.95 ± 1.4% | 153.70 ± 1.8% | 874.85 ± 4.6% | 1689.63 ± 1.3% | 10510.57 ± 2.1% | 529.08 ± 1.6% | 0.91 | 0.99 | 3.41 | 0.60 |
| class: a number | 6 | 644.96 ± 5.0% | 730.04 ± 3.6% | 1459.31 ± 4.3% | 46.49 ± 3.9% | 1596.22 ± 5.6% | 2781.00 ± 8.9% | 25465.79 ± 4.1% | 642.94 ± 5.8% | 0.88 | 1.00 | 13.87 | 0.40 |
| class: two capitalized words, second text | 23 | 463.16 ± 4.7% | 506.74 ± 3.0% | 765.06 ± 2.9% | 113.79 ± 1.2% | 563.45 ± 19.1% | 1127.27 ± 1.9% | 7753.64 ± 1.3% | 461.62 ± 3.4% | 0.91 | 1.00 | 4.07 | 0.82 |
| other: a word between two words | 13 | 563.85 ± 11.4% | 581.15 ± 12.3% | 956.00 ± 7.8% | 153.25 ± 6.4% | 565.61 ± 6.1% | 1298.74 ± 5.4% | 17479.16 ± 6.4% | 568.38 ± 8.4% | 0.97 | 0.99 | 3.68 | 1.00 |
| other: a number before a unit, second text | 15 | 393.42 ± 7.3% | 438.72 ± 6.5% | 653.74 ± 8.5% | 40.66 ± 3.4% | 679.49 ± 10.3% | 1352.43 ± 8.4% | 16539.13 ± 6.3% | 390.98 ± 5.7% | 0.90 | 1.01 | 9.68 | 0.58 |
| other: a heading's start tag | 13 | 362.52 ± 6.8% | 369.23 ± 4.9% | 500.88 ± 5.8% | 46.44 ± 3.7% | 682.92 ± 4.2% | 1370.45 ± 3.9% | 20176.42 ± 5.6% | 363.58 ± 4.2% | 0.98 | 1.00 | 7.81 | 0.53 |
| other: a whole word | 11 | 588.92 ± 5.1% | 615.24 ± 4.4% | 1029.54 ± 5.0% | 136.21 ± 6.9% | 651.72 ± 6.5% | 1308.99 ± 3.1% | 30967.33 ± 21.0% | 582.02 ± 3.0% | 0.96 | 1.01 | 4.32 | 0.90 |
| other: a line's first word, second text | 17 | 541.62 ± 1.0% | 579.88 ± 2.9% | 969.14 ± 1.4% | 143.03 ± 14.2% | 777.07 ± 7.5% | refused | refused | 545.81 ± 2.7% | 0.93 | 0.99 | 3.79 | 0.70 |
| other: fourteen octets before an x | 16 | 102.15 ± 3.7% | 153.59 ± 2.6% | 181.18 ± 1.3% | 17.77 ± 2.8% | 513.05 ± 27.1% | 565.98 ± 0.7% | 15342.36 ± 2.3% | 104.40 ± 2.6% | 0.67 | 0.98 | 5.75 | 0.20 |
| other: a Greek word | 8 | 428.18 ± 2.4% | 608.08 ± 4.0% | 1089.86 ± 3.8% | 62.02 ± 2.4% | 1619.71 ± 5.8% | 2823.37 ± 3.2% | refused | 430.10 ± 2.4% | 0.70 | 1.00 | 6.90 | 0.26 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 50346.06 ± 1.5% | not timed | not timed | 32097.93 ± 2.9% | 2811.98 ± 14.0% | not timed | not timed | 50275.24 ± 4.8% | | 1.00 | 1.57 | 17.90 |
| 01-literal/sherlock-casei-en | 522 | 42775.91 ± 2.7% | not timed | not timed | 8804.47 ± 3.6% | 33.03 ± 4.0% | not timed | not timed | 42718.45 ± 10.1% | | 1.00 | 4.86 | 1294.97 |
| 01-literal/sherlock-ru | 724 | 53910.08 ± 6.1% | not timed | not timed | 33219.25 ± 29.5% | 1258.05 ± 8.3% | not timed | not timed | 53461.37 ± 20.3% | | 1.01 | 1.62 | 42.85 |
| 01-literal/sherlock-casei-ru | 746 | 11995.82 ± 1.3% | not timed | not timed | 7825.67 ± 2.1% | 37.64 ± 2.4% | not timed | not timed | 12004.46 ± 13.2% | | 1.00 | 1.53 | 318.67 |
| 01-literal/sherlock-zh | 30 | 59094.68 ± 2.4% | not timed | not timed | 41340.68 ± 33.5% | 1635.61 ± 19.9% | not timed | not timed | 58021.53 ± 3.2% | | 1.02 | 1.43 | 36.13 |
| 02-literal-alternate/sherlock-en | 714 | 13911.24 ± 2.8% | not timed | not timed | 10691.03 ± 1.2% | 17.25 ± 3.5% | not timed | not timed | 13726.59 ± 15.8% | | 1.01 | 1.30 | 806.29 |
| 02-literal-alternate/sherlock-casei-en | 725 | 4915.63 ± 6.6% | not timed | not timed | 2234.30 ± 5.3% | 11.69 ± 2.3% | not timed | not timed | 4962.91 ± 27.8% | | 0.99 | 2.20 | 420.60 |
| 02-literal-alternate/sherlock-ru | 899 | 10375.13 ± 1.7% | not timed | not timed | 9558.28 ± 4.1% | 23.91 ± 2.0% | not timed | not timed | 10382.10 ± 9.1% | | 1.00 | 1.09 | 433.97 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2476.40 ± 3.1% | not timed | not timed | 1186.31 ± 0.8% | 10.38 ± 3.5% | not timed | not timed | 2394.47 ± 1.4% | | 1.03 | 2.09 | 238.48 |
| 02-literal-alternate/sherlock-zh | 207 | 19783.62 ± 0.8% | not timed | not timed | 12613.00 ± 1.2% | 33.88 ± 0.4% | not timed | not timed | 19839.17 ± 0.4% | | 1.00 | 1.57 | 583.96 |
| 03-date/ascii | 111817 | 144.12 ± 2.5% | not timed | not timed | 99.81 ± 1.1% | 0.23 ± 3.5% | not timed | not timed | 144.41 ± 1.2% | | 1.00 | 1.44 | 638.33 |
| 04-ruff-noqa/real | 84 | 504.93 ± 1.9% | not timed | not timed | 511.39 ± 0.5% | 21.24 ± 2.1% | not timed | not timed | 505.35 ± 5.9% | | 1.00 | 0.99 | 23.77 |
| 04-ruff-noqa/tweaked | 44 | 893.29 ± 9.9% | not timed | not timed | 489.06 ± 0.7% | 364.01 ± 4.9% | not timed | not timed | 886.86 ± 3.7% | | 1.01 | 1.83 | 2.45 |
| 05-lexer-veryl/single | 124800 | 4.76 ± 8.3% | not timed | not timed | 5.21 ± 10.1% | 0.25 ± 5.5% | not timed | not timed | 4.83 ± 23.7% | | 0.99 | 0.91 | 19.19 |
| 06-cloud-flare-redos/original | 107 | 458.84 ± 2.1% | not timed | not timed | 224.57 ± 1.7% | 25.50 ± 1.7% | not timed | not timed | 452.51 ± 1.6% | | 1.01 | 2.04 | 17.99 |
| 06-cloud-flare-redos/simplified-short | 102 | 447.15 ± 0.4% | not timed | not timed | 235.81 ± 0.4% | 27.55 ± 2.0% | not timed | not timed | 458.07 ± 0.7% | | 0.98 | 1.90 | 16.23 |
| 06-cloud-flare-redos/simplified-long | 10000 | 580.62 ± 1.0% | not timed | not timed | 258.96 ± 1.5% | 29.23 ± 2.3% | not timed | not timed | 579.83 ± 3.9% | | 1.00 | 2.24 | 19.87 |
| 07-unicode-character-data/parse-line | 558784 | 247.24 ± 3.3% | not timed | not timed | 195.60 ± 4.5% | 46.06 ± 9.9% | not timed | not timed | 247.81 ± 4.0% | | 1.00 | 1.26 | 5.37 |
| 08-words/all-english | 56691 | 127.07 ± 1.0% | not timed | not timed | 84.52 ± 0.6% | 13.58 ± 11.5% | not timed | not timed | 118.83 ± 2.1% | | 1.07 | 1.50 | 9.36 |
| 08-words/long-english | 839 | 619.98 ± 0.1% | not timed | not timed | 582.58 ± 1.9% | 32.62 ± 1.7% | not timed | not timed | 619.68 ± 0.1% | | 1.00 | 1.06 | 19.01 |
| 09-aws-keys/full | 0 | 1085.76 ± 0.1% | not timed | not timed | 531.77 ± 0.4% | 66.48 ± 3.2% | not timed | not timed | 1085.21 ± 0.4% | | 1.00 | 2.04 | 16.33 |
| 09-aws-keys/quick | 0 | 1203.94 ± 0.4% | not timed | not timed | 962.39 ± 1.0% | 418.23 ± 1.5% | not timed | not timed | 1205.53 ± 0.4% | | 1.00 | 1.25 | 2.88 |
| 10-bounded-repeat/letters-en | 1833 | 678.63 ± 1.0% | not timed | not timed | 555.84 ± 0.9% | 22.80 ± 0.4% | not timed | not timed | 681.06 ± 0.7% | | 1.00 | 1.22 | 29.76 |
| 10-bounded-repeat/letters-ru | 3475 | 523.77 ± 2.8% | not timed | not timed | 482.03 ± 1.4% | 24.65 ± 8.7% | not timed | not timed | 524.34 ± 2.5% | | 1.00 | 1.09 | 21.25 |
| 10-bounded-repeat/context | 53 | 109.05 ± 2.4% | not timed | not timed | 70.05 ± 3.6% | 22.24 ± 2.6% | not timed | not timed | 108.89 ± 2.6% | | 1.00 | 1.56 | 4.90 |
| 10-bounded-repeat/capitals | 11 | 641.38 ± 7.8% | not timed | not timed | 603.61 ± 2.0% | 39.96 ± 1.6% | not timed | not timed | 642.47 ± 9.2% | | 1.00 | 1.06 | 16.05 |
| 11-unstructured-to-json/extract | 600 | 69.54 ± 0.5% | not timed | not timed | 81.06 ± 2.4% | 49.47 ± 3.1% | not timed | not timed | 70.04 ± 1.5% | | 0.99 | 0.86 | 1.41 |
| 12-dictionary/single | 1 | 508.57 ± 2.5% | not timed | not timed | 477.82 ± 2.0% | 0.39 ± 2.6% | not timed | not timed | 512.00 ± 1.1% | | 0.99 | 1.06 | 1298.19 |
| 14-quadratic/1x | 100 | 27.89 ± 2.4% | not timed | not timed | 12.12 ± 0.9% | 1.02 ± 4.9% | not timed | not timed | 27.63 ± 2.1% | | 1.01 | 2.30 | 27.30 |
| 14-quadratic/2x | 200 | 25.00 ± 7.5% | not timed | not timed | 6.12 ± 0.7% | 0.56 ± 6.6% | not timed | not timed | 24.90 ± 3.1% | | 1.00 | 4.09 | 44.76 |
| 14-quadratic/10x | 1000 | 14.94 ± 3.4% | not timed | not timed | 1.21 ± 1.4% | 0.12 ± 2.0% | not timed | not timed | 14.73 ± 1.3% | | 1.01 | 12.33 | 125.26 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.25 ± 3.4% | not timed | not timed | 0.46 ± 1.7% | 0.64 ± 18.2% | not timed | not timed | 1.25 ± 2.7% | | 1.00 | 2.72 | 1.97 |
| 04-ruff-noqa/compile-real | 1 | 120.06 ± 1.1% | not timed | not timed | 17.13 ± 1.6% | 171.23 ± 6.9% | not timed | not timed | 121.07 ± 0.8% | | 0.99 | 7.01 | 0.70 |
| 05-lexer-veryl/compile-single | 1 | 15.65 ± 1.6% | not timed | not timed | 2.92 ± 0.8% | 7.96 ± 2.4% | not timed | not timed | 15.63 ± 1.0% | | 1.00 | 5.36 | 1.97 |
| 07-unicode-character-data/compile | 1 | 129.00 ± 0.7% | not timed | not timed | 29.76 ± 1.6% | 44.54 ± 1.3% | not timed | not timed | 129.61 ± 1.1% | | 1.00 | 4.34 | 2.90 |
| 09-aws-keys/compile-full | 1 | 54.94 ± 1.3% | not timed | not timed | 9.80 ± 1.5% | 28.22 ± 0.6% | not timed | not timed | 54.82 ± 0.1% | | 1.00 | 5.61 | 1.95 |
| 09-aws-keys/compile-quick | 1 | 189.62 ± 1.2% | not timed | not timed | 57.73 ± 0.7% | 158.16 ± 4.1% | not timed | not timed | 191.26 ± 11.6% | | 0.99 | 3.28 | 1.20 |
| 10-bounded-repeat/compile-context | 1 | 57.96 ± 1.2% | not timed | not timed | 13.81 ± 0.8% | 20.28 ± 26.2% | not timed | not timed | 58.42 ± 1.0% | | 0.99 | 4.20 | 2.86 |
| 10-bounded-repeat/compile-capitals | 1 | 85.73 ± 0.9% | not timed | not timed | 10.42 ± 0.4% | 29.40 ± 13.5% | not timed | not timed | 86.05 ± 9.8% | | 1.00 | 8.23 | 2.92 |
| 11-unstructured-to-json/compile | 1 | 194.68 ± 0.7% | not timed | not timed | 45.88 ± 0.5% | 82.75 ± 3.8% | not timed | not timed | 196.22 ± 1.2% | | 0.99 | 4.24 | 2.35 |
| 12-dictionary/compile-single | 1 | 0.34 ± 1.9% | not timed | not timed | 0.08 ± 1.3% | 0.11 ± 13.7% | not timed | not timed | 0.34 ± 1.4% | | 0.99 | 4.08 | 3.14 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.76 ± 2.5% | not timed | not timed | 6.69 ± 1.4% | 0.64 ± 9.2% | not timed | not timed | 7.51 ± 2.3% | | 1.03 | 1.16 | 12.16 |
| dictionary/search/english-10 | 690 | 371.55 ± 6.0% | not timed | not timed | 153.55 ± 1.9% | 0.01 ± 1.1% | not timed | not timed | 370.14 ± 6.6% | | 1.00 | 2.42 | 54073.01 |
| dictionary/search/english-15 | 15 | 505.18 ± 1.1% | not timed | not timed | 478.66 ± 1.5% | 0.36 ± 2.2% | not timed | not timed | 510.07 ± 1.3% | | 0.99 | 1.06 | 1406.61 |
| folly/awyer-inn-busted | 1 | 24021.98 ± 0.9% | not timed | not timed | 120.44 ± 0.4% | 48.08 ± 2.3% | not timed | not timed | 24009.30 ± 3.3% | | 1.00 | 199.45 | 499.62 |
| folly/literal-never-match-rare | 0 | 67712.49 ± 2.0% | not timed | not timed | 46361.17 ± 1.5% | 69014.73 ± 1.0% | not timed | not timed | 67593.95 ± 1.1% | | 1.00 | 1.46 | 0.98 |
| folly/literal-never-match-frequent | 0 | 52812.66 ± 1.6% | not timed | not timed | 46116.81 ± 1.1% | 2589.08 ± 0.2% | not timed | not timed | 52984.76 ± 1.2% | | 1.00 | 1.15 | 20.40 |
| folly/literal-never-match-tricksy | 1 | 27259.47 ± 0.8% | not timed | not timed | 6144.21 ± 0.3% | 1723.56 ± 0.9% | not timed | not timed | 27228.67 ± 0.9% | | 1.00 | 4.44 | 15.82 |
| grep/every-line | 239963 | 1435.91 ± 0.5% | not timed | not timed | 969.43 ± 3.7% | 391.44 ± 15.5% | not timed | not timed | 1438.59 ± 1.6% | | 1.00 | 1.48 | 3.67 |
| grep/long-words-ascii | 5073 | 558.25 ± 0.3% | not timed | not timed | 494.93 ± 0.2% | 52.73 ± 8.9% | not timed | not timed | 558.29 ± 0.5% | | 1.00 | 1.13 | 10.59 |
| imported/leipzig/twain | 811 | 58108.47 ± 1.2% | not timed | not timed | 43734.65 ± 0.6% | 13086.28 ± 8.8% | not timed | not timed | 58110.28 ± 9.9% | | 1.00 | 1.33 | 4.44 |
| imported/leipzig/twain-insensitive | 965 | 16440.34 ± 10.4% | not timed | not timed | 13187.14 ± 5.9% | 43.77 ± 4.6% | not timed | not timed | 16361.05 ± 7.3% | | 1.00 | 1.25 | 375.58 |
| imported/leipzig/shing | 1540 | 29563.89 ± 7.5% | not timed | not timed | 22150.80 ± 11.8% | 37.23 ± 3.6% | not timed | not timed | 29888.14 ± 0.4% | | 0.99 | 1.33 | 794.13 |
| imported/leipzig/huck-saw | 262 | 24704.20 ± 2.8% | not timed | not timed | 18643.71 ± 3.4% | 35.07 ± 3.8% | not timed | not timed | 24689.10 ± 3.0% | | 1.00 | 1.33 | 704.33 |
| imported/leipzig/word-ending-nn | 262 | 609.20 ± 0.2% | not timed | not timed | 603.46 ± 0.2% | 26.86 ± 2.0% | not timed | not timed | 609.53 ± 0.5% | | 1.00 | 1.01 | 22.68 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11479.02 ± 0.4% | not timed | not timed | 3966.90 ± 0.5% | 12.06 ± 1.2% | not timed | not timed | 11472.17 ± 0.5% | | 1.00 | 2.89 | 952.12 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 21427.52 ± 2.0% | not timed | not timed | 17546.18 ± 1.1% | 19.28 ± 1.3% | not timed | not timed | 21520.07 ± 3.0% | | 1.00 | 1.22 | 1111.30 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5488.08 ± 1.9% | not timed | not timed | 791.42 ± 1.7% | 12.34 ± 0.6% | not timed | not timed | 5481.38 ± 0.5% | | 1.00 | 6.93 | 444.86 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 17938.77 ± 1.2% | not timed | not timed | 602.37 ± 0.1% | 12.14 ± 1.3% | not timed | not timed | 17975.18 ± 1.0% | | 1.00 | 29.78 | 1477.12 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 16793.83 ± 2.5% | not timed | not timed | 592.27 ± 3.3% | 10.28 ± 2.3% | not timed | not timed | 16732.64 ± 3.5% | | 1.00 | 28.35 | 1633.34 |
| imported/leipzig/tom-river | 2 | 12519.10 ± 7.1% | not timed | not timed | 12248.06 ± 9.3% | 33.74 ± 7.5% | not timed | not timed | 12740.84 ± 12.0% | | 0.98 | 1.02 | 371.02 |
| imported/leipzig/ing | 78424 | 594.26 ± 1.7% | not timed | not timed | 555.66 ± 2.9% | 29.89 ± 6.6% | not timed | not timed | 565.92 ± 5.5% | | 1.05 | 1.07 | 19.88 |
| imported/leipzig/ing-whitespace | 55248 | 1866.05 ± 6.8% | not timed | not timed | 2120.67 ± 3.2% | 21.69 ± 2.2% | not timed | not timed | 1890.97 ± 4.1% | | 0.99 | 0.88 | 86.02 |
| imported/leipzig/awyer-inn | 209 | 10774.80 ± 2.3% | not timed | not timed | 13511.68 ± 2.9% | 24.03 ± 2.6% | not timed | not timed | 10757.53 ± 4.1% | | 1.00 | 0.80 | 448.42 |
| imported/leipzig/quotes-bounded | 8886 | 2293.67 ± 1.9% | not timed | not timed | 3290.38 ± 0.7% | 39.84 ± 4.5% | not timed | not timed | 2294.21 ± 0.6% | | 1.00 | 0.70 | 57.57 |
| imported/leipzig/non-ascii-alternate | 2 | 40594.27 ± 1.0% | not timed | not timed | 19543.61 ± 1.4% | 56.97 ± 2.2% | not timed | not timed | 40775.00 ± 0.5% | | 1.00 | 2.08 | 712.53 |
| imported/leipzig/math-symbols | 69 | 2428.69 ± 0.3% | not timed | not timed | 604.30 ± 0.5% | 39.38 ± 0.4% | not timed | not timed | 2430.81 ± 1.2% | | 1.00 | 4.02 | 61.67 |
| imported/leipzig/bounded-strings-ending-z | 0 | 609.32 ± 1.5% | not timed | not timed | 604.83 ± 0.3% | 25.49 ± 0.9% | not timed | not timed | 609.85 ± 0.3% | | 1.00 | 1.01 | 23.91 |
| imported/lh3lh3-reb/uri | 17549 | 959.08 ± 2.1% | not timed | not timed | 1129.77 ± 1.7% | 29.78 ± 3.9% | not timed | not timed | 965.89 ± 1.6% | | 0.99 | 0.85 | 32.21 |
| imported/lh3lh3-reb/email | 15057 | 1512.51 ± 0.3% | not timed | not timed | 1133.40 ± 0.6% | 33.53 ± 3.1% | not timed | not timed | 1511.46 ± 1.9% | | 1.00 | 1.33 | 45.11 |
| imported/lh3lh3-reb/date | 668 | 1175.29 ± 51.1% | not timed | not timed | 1017.00 ± 8.9% | 55.19 ± 5.2% | not timed | not timed | 1208.47 ± 3.7% | | 0.97 | 1.16 | 21.29 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 750.83 ± 5.3% | not timed | not timed | 441.05 ± 5.2% | 16.55 ± 3.4% | not timed | not timed | 752.79 ± 5.4% | | 1.00 | 1.70 | 45.37 |
| imported/mariomka/email | 92 | 37796.21 ± 4.0% | not timed | not timed | 58058.70 ± 5.1% | 34.78 ± 3.1% | not timed | not timed | 38140.80 ± 2.7% | | 0.99 | 0.65 | 1086.65 |
| imported/mariomka/uri | 5301 | 6595.45 ± 19.4% | not timed | not timed | 7929.08 ± 0.3% | 35.81 ± 3.2% | not timed | not timed | 6604.17 ± 1.4% | | 1.00 | 0.83 | 184.18 |
| imported/mariomka/ip | 5 | 2507.62 ± 3.0% | not timed | not timed | 2328.14 ± 0.3% | 22.92 ± 1.5% | not timed | not timed | 2506.48 ± 10.0% | | 1.00 | 1.08 | 109.40 |
| imported/rsc/no-exponential | 0 | 878.52 ± 0.9% | not timed | not timed | 423.03 ± 15.2% | 25.94 ± 0.9% | not timed | not timed | 872.38 ± 0.2% | | 1.01 | 2.08 | 33.87 |
| imported/rsc/literal | 1 | 2692.27 ± 5.9% | not timed | not timed | 2189.38 ± 0.4% | 249.23 ± 13.7% | not timed | not timed | 2703.46 ± 3.2% | | 1.00 | 1.23 | 10.80 |
| imported/rsc/not-literal | 2 | 1068.47 ± 1.5% | not timed | not timed | 849.68 ± 0.9% | 53.74 ± 7.8% | not timed | not timed | 1069.01 ± 2.0% | | 1.00 | 1.26 | 19.88 |
| imported/rsc/match-class | 1 | 2026.59 ± 1.3% | not timed | not timed | 1798.58 ± 1.4% | 68.24 ± 7.7% | not timed | not timed | 2023.13 ± 1.1% | | 1.00 | 1.13 | 29.70 |
| imported/rsc/match-class-in-range | 1 | 2042.55 ± 1.7% | not timed | not timed | 3367.58 ± 5.7% | 69.87 ± 7.2% | not timed | not timed | 2032.77 ± 1.1% | | 1.00 | 0.61 | 29.23 |
| imported/rsc/match-class-unicode | 1 | 572.10 ± 3.0% | not timed | not timed | 520.58 ± 0.4% | 65.52 ± 5.8% | not timed | not timed | 561.67 ± 0.4% | | 1.02 | 1.10 | 8.73 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1532.39 ± 1.4% | not timed | not timed | 1144.43 ± 0.1% | 342.90 ± 1.7% | not timed | not timed | 1533.50 ± 0.6% | | 1.00 | 1.34 | 4.47 |
| imported/rsc/anchored-literal-long-non-match | 0 | 23002.78 ± 0.8% | not timed | not timed | 17089.93 ± 2.1% | 5139.41 ± 2.2% | not timed | not timed | 23004.66 ± 0.4% | | 1.00 | 1.35 | 4.48 |
| imported/rsc/anchored-literal-short-match | 4 | 797.98 ± 1.0% | not timed | not timed | 571.10 ± 0.8% | 109.05 ± 4.0% | not timed | not timed | 805.25 ± 1.1% | | 0.99 | 1.40 | 7.32 |
| imported/rsc/anchored-literal-long-match | 4 | 12009.47 ± 16.1% | not timed | not timed | 8606.28 ± 1.4% | 1639.90 ± 3.5% | not timed | not timed | 12027.72 ± 13.4% | | 1.00 | 1.40 | 7.32 |
| imported/rsc/one-pass-short | 17 | 516.41 ± 7.4% | not timed | not timed | 261.00 ± 0.8% | 38.83 ± 13.2% | not timed | not timed | 514.90 ± 1.0% | | 1.00 | 1.98 | 13.30 |
| imported/rsc/one-pass-short-not | 17 | 316.24 ± 1.3% | not timed | not timed | 270.05 ± 11.5% | 36.88 ± 13.9% | not timed | not timed | 325.07 ± 10.4% | | 0.97 | 1.17 | 8.57 |
| imported/rsc/one-pass-long-prefix | 26 | 433.40 ± 6.1% | not timed | not timed | 316.37 ± 0.3% | 129.02 ± 11.5% | not timed | not timed | 455.63 ± 2.5% | | 0.95 | 1.37 | 3.36 |
| imported/rsc/one-pass-long-prefix-not | 26 | 452.17 ± 7.8% | not timed | not timed | 322.74 ± 7.7% | 86.87 ± 11.9% | not timed | not timed | 447.09 ± 0.9% | | 1.01 | 1.40 | 5.21 |
| imported/rsc/long-needle1 | 31 | 68705.01 ± 0.9% | not timed | not timed | 45669.54 ± 1.6% | 4.13 ± 0.8% | not timed | not timed | 68885.81 ± 0.7% | | 1.00 | 1.50 | 16622.28 |
| imported/rsc/long-needle2 | 31 | 68801.42 ± 1.0% | not timed | not timed | 227.29 ± 1.8% | 4.14 ± 27.1% | not timed | not timed | 68659.04 ± 25.9% | | 1.00 | 302.71 | 16612.23 |
| imported/rsc/easy0-32 | 26 | 1867.50 ± 1.4% | not timed | not timed | 1906.57 ± 0.7% | 167.50 ± 9.2% | not timed | not timed | 1866.43 ± 1.9% | | 1.00 | 0.98 | 11.15 |
| imported/rsc/easy0-1k | 26 | 20913.82 ± 2.6% | not timed | not timed | 20591.83 ± 0.8% | 2600.95 ± 12.9% | not timed | not timed | 21129.76 ± 3.9% | | 0.99 | 1.02 | 8.04 |
| imported/rsc/easy0-32k | 26 | 65959.16 ± 0.5% | not timed | not timed | 43932.18 ± 0.9% | 25713.18 ± 40.1% | not timed | not timed | 65503.25 ± 2.2% | | 1.01 | 1.50 | 2.57 |
| imported/rsc/easy0-1mb | 26 | 72295.20 ± 0.3% | not timed | not timed | 45824.11 ± 1.7% | 67605.40 ± 2.5% | not timed | not timed | 72202.25 ± 8.7% | | 1.00 | 1.58 | 1.07 |
| imported/rsc/easy1-32 | 19 | 918.94 ± 2.0% | not timed | not timed | 757.94 ± 0.5% | 155.04 ± 9.0% | not timed | not timed | 917.10 ± 3.7% | | 1.00 | 1.21 | 5.93 |
| imported/rsc/easy1-1k | 19 | 18666.92 ± 1.9% | not timed | not timed | 15476.56 ± 4.6% | 2610.61 ± 14.1% | not timed | not timed | 18571.30 ± 4.3% | | 1.01 | 1.21 | 7.15 |
| imported/rsc/easy1-32k | 19 | 589935.21 ± 0.9% | not timed | not timed | 490105.51 ± 0.3% | 28410.88 ± 21.0% | not timed | not timed | 582285.28 ± 1.8% | | 1.01 | 1.20 | 20.76 |
| imported/rsc/easy1-1mb | 19 | 18734176.63 ± 3.3% | not timed | not timed | 15605099.47 ± 1.6% | 66134.11 ± 9.6% | not timed | not timed | 18610445.77 ± 3.7% | | 1.01 | 1.20 | 283.28 |
| imported/rsc/medium-32 | 27 | 847.23 ± 1.2% | not timed | not timed | 739.12 ± 2.3% | 78.25 ± 7.1% | not timed | not timed | 845.68 ± 4.0% | | 1.00 | 1.15 | 10.83 |
| imported/rsc/medium-1k | 27 | 14861.38 ± 7.6% | not timed | not timed | 12461.89 ± 8.5% | 76.66 ± 8.5% | not timed | not timed | 14713.04 ± 6.7% | | 1.01 | 1.19 | 193.87 |
| imported/rsc/medium-32k | 27 | 461359.94 ± 7.5% | not timed | not timed | 394514.59 ± 6.9% | 52.13 ± 7.3% | not timed | not timed | 463574.47 ± 6.4% | | 1.00 | 1.17 | 8850.78 |
| imported/rsc/medium-1mb | 27 | 15094036.58 ± 3.4% | not timed | not timed | 13012677.86 ± 3.2% | 53.76 ± 3.4% | not timed | not timed | 14940203.13 ± 1.0% | | 1.01 | 1.16 | 280769.67 |
| imported/rsc/hard-32 | 58 | 443.94 ± 2.8% | not timed | not timed | 391.71 ± 2.6% | 52.46 ± 8.2% | not timed | not timed | 447.56 ± 1.1% | | 0.99 | 1.13 | 8.46 |
| imported/rsc/hard-1k | 27 | 14294.57 ± 4.8% | not timed | not timed | 12916.25 ± 4.0% | 42.17 ± 8.8% | not timed | not timed | 14230.19 ± 5.2% | | 1.00 | 1.11 | 339.01 |
| imported/rsc/hard-32k | 27 | 448520.70 ± 5.2% | not timed | not timed | 391759.77 ± 3.3% | 31.47 ± 2.6% | not timed | not timed | 450117.92 ± 4.1% | | 1.00 | 1.14 | 14251.96 |
| imported/rsc/hard-1mb | 51 | 8935285.36 ± 2.1% | not timed | not timed | 7477167.55 ± 4.2% | 32.77 ± 1.6% | not timed | not timed | 8860386.70 ± 2.1% | | 1.01 | 1.20 | 272672.41 |
| imported/rsc/reallyhard0-32 | 58 | 276.08 ± 4.9% | not timed | not timed | 240.71 ± 4.7% | 51.33 ± 9.8% | not timed | not timed | 275.38 ± 6.0% | | 1.00 | 1.15 | 5.38 |
| imported/rsc/reallyhard0-1k | 27 | 569.79 ± 3.2% | not timed | not timed | 560.03 ± 4.7% | 42.90 ± 2.3% | not timed | not timed | 569.48 ± 0.9% | | 1.00 | 1.02 | 13.28 |
| imported/rsc/reallyhard0-32k | 27 | 586.89 ± 4.0% | not timed | not timed | 580.26 ± 2.4% | 30.78 ± 2.1% | not timed | not timed | 586.54 ± 6.3% | | 1.00 | 1.01 | 19.07 |
| imported/rsc/reallyhard0-1mb | 51 | 606.37 ± 2.3% | not timed | not timed | 601.00 ± 2.4% | 32.97 ± 1.2% | not timed | not timed | 606.60 ± 1.6% | | 1.00 | 1.01 | 18.39 |
| imported/rsc/reallyreallyhard0-32 | 47 | 331.52 ± 4.5% | not timed | not timed | 208.28 ± 2.9% | 64.42 ± 12.2% | not timed | not timed | 325.00 ± 4.8% | | 1.02 | 1.59 | 5.15 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7757.75 ± 2.4% | not timed | not timed | 7601.38 ± 1.7% | 35.73 ± 4.2% | not timed | not timed | 7855.92 ± 3.5% | | 0.99 | 1.02 | 217.13 |
| imported/rsc/reallyreallyhard0-32k | 16 | 51141.37 ± 2.7% | not timed | not timed | 35915.81 ± 3.2% | 26.23 ± 1.6% | not timed | not timed | 51060.02 ± 2.2% | | 1.00 | 1.42 | 1949.93 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 61798.94 ± 6.6% | not timed | not timed | 43963.88 ± 1.4% | 26.15 ± 4.4% | not timed | not timed | 60614.66 ± 3.1% | | 1.02 | 1.41 | 2363.07 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 313.47 ± 2.5% | not timed | not timed | 210.81 ± 4.5% | 62.37 ± 13.5% | not timed | not timed | 313.05 ± 2.6% | | 1.00 | 1.49 | 5.03 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6013.58 ± 23.1% | not timed | not timed | 7157.79 ± 4.1% | 35.15 ± 3.8% | not timed | not timed | 5967.37 ± 1.8% | | 1.01 | 0.84 | 171.07 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 45867.88 ± 22.4% | not timed | not timed | 35218.00 ± 2.0% | 25.26 ± 13.9% | not timed | not timed | 45508.04 ± 5.0% | | 1.01 | 1.30 | 1815.59 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 61742.71 ± 6.3% | not timed | not timed | 43898.55 ± 4.5% | 26.25 ± 2.6% | not timed | not timed | 61616.58 ± 1.2% | | 1.00 | 1.41 | 2352.53 |
| imported/sherlock/name-sherlock | 776 | 51517.24 ± 10.9% | not timed | not timed | 39177.38 ± 18.5% | 11665.67 ± 24.3% | not timed | not timed | 52688.78 ± 1.8% | | 0.98 | 1.31 | 4.42 |
| imported/sherlock/name-holmes | 2766 | 29558.42 ± 1.6% | not timed | not timed | 30058.18 ± 2.3% | 3927.79 ± 4.1% | not timed | not timed | 29708.45 ± 2.2% | | 0.99 | 0.98 | 7.53 |
| imported/sherlock/name-sherlock-holmes | 1365 | 53317.51 ± 3.0% | not timed | not timed | 40291.28 ± 2.5% | 10504.09 ± 25.5% | not timed | not timed | 53756.12 ± 2.0% | | 0.99 | 1.32 | 5.08 |
| imported/sherlock/name-sherlock-casei | 816 | 47404.18 ± 0.6% | not timed | not timed | 11575.61 ± 0.6% | 33.69 ± 1.4% | not timed | not timed | 47472.81 ± 0.7% | | 1.00 | 4.10 | 1407.22 |
| imported/sherlock/name-holmes-casei | 2802 | 23640.70 ± 0.2% | not timed | not timed | 7563.03 ± 0.5% | 44.81 ± 21.6% | not timed | not timed | 23576.32 ± 0.7% | | 1.00 | 3.13 | 527.62 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 37671.63 ± 24.9% | not timed | not timed | 11181.14 ± 0.1% | 33.86 ± 28.0% | not timed | not timed | 37918.32 ± 0.4% | | 0.99 | 3.37 | 1112.54 |
| imported/sherlock/name-whitespace | 1461 | 27951.39 ± 1.3% | not timed | not timed | 28026.89 ± 0.9% | 8284.50 ± 24.5% | not timed | not timed | 28371.80 ± 0.9% | | 0.99 | 1.00 | 3.37 |
| imported/sherlock/name-alt1 | 1142 | 29226.68 ± 1.0% | not timed | not timed | 30305.05 ± 16.0% | 5481.77 ± 24.5% | not timed | not timed | 29246.87 ± 0.8% | | 1.00 | 0.96 | 5.33 |
| imported/sherlock/name-alt2 | 3542 | 17914.93 ± 0.3% | not timed | not timed | 10017.54 ± 0.5% | 35.89 ± 1.5% | not timed | not timed | 17905.95 ± 49.3% | | 1.00 | 1.79 | 499.17 |
| imported/sherlock/name-alt3 | 4507 | 11791.64 ± 0.6% | not timed | not timed | 9190.00 ± 11.1% | 11.25 ± 14.5% | not timed | not timed | 11742.00 ± 0.4% | | 1.00 | 1.28 | 1048.28 |
| imported/sherlock/name-alt3-casei | 4593 | 3523.21 ± 7.5% | not timed | not timed | 1304.09 ± 1.9% | 7.37 ± 1.3% | not timed | not timed | 3544.52 ± 1.9% | | 0.99 | 2.70 | 478.09 |
| imported/sherlock/name-alt4 | 3686 | 9938.23 ± 0.4% | not timed | not timed | 8130.81 ± 0.3% | 35.68 ± 0.9% | not timed | not timed | 9916.87 ± 1.0% | | 1.00 | 1.22 | 278.51 |
| imported/sherlock/name-alt4-casei | 4254 | 5451.55 ± 1.5% | not timed | not timed | 4457.14 ± 0.7% | 20.74 ± 1.4% | not timed | not timed | 5442.15 ± 1.7% | | 1.00 | 1.22 | 262.91 |
| imported/sherlock/name-alt5 | 4028 | 14840.10 ± 0.2% | not timed | not timed | 9654.15 ± 0.4% | 24.85 ± 0.5% | not timed | not timed | 14838.20 ± 1.0% | | 1.00 | 1.54 | 597.07 |
| imported/sherlock/name-alt5-casei | 4104 | 6936.32 ± 0.9% | not timed | not timed | 2997.01 ± 1.5% | 15.49 ± 0.8% | not timed | not timed | 6927.82 ± 0.5% | | 1.00 | 2.31 | 447.69 |
| imported/sherlock/no-match-uncommon | 0 | 69408.27 ± 0.6% | not timed | not timed | 58079.49 ± 1.6% | 57515.14 ± 0.5% | not timed | not timed | 69403.16 ± 0.5% | | 1.00 | 1.20 | 1.21 |
| imported/sherlock/no-match-common | 0 | 67765.76 ± 2.1% | not timed | not timed | 58094.71 ± 0.3% | 2139.22 ± 0.4% | not timed | not timed | 67839.13 ± 0.3% | | 1.00 | 1.17 | 31.68 |
| imported/sherlock/no-match-really-common | 0 | 52680.70 ± 1.0% | not timed | not timed | 49782.60 ± 0.2% | 2137.61 ± 0.2% | not timed | not timed | 52660.20 ± 1.5% | | 1.00 | 1.06 | 24.64 |
| imported/sherlock/the-lower | 21654 | 3320.16 ± 0.5% | not timed | not timed | 4582.72 ± 0.7% | 270.50 ± 12.3% | not timed | not timed | 3284.97 ± 8.0% | | 1.01 | 0.72 | 12.27 |
| imported/sherlock/the-upper | 2223 | 22438.67 ± 1.4% | not timed | not timed | 29244.16 ± 20.0% | 3048.67 ± 13.7% | not timed | not timed | 22267.49 ± 9.7% | | 1.01 | 0.77 | 7.36 |
| imported/sherlock/the-casei | 23961 | 2990.31 ± 1.0% | not timed | not timed | 1362.24 ± 1.6% | 41.24 ± 20.5% | not timed | not timed | 2998.63 ± 0.7% | | 1.00 | 2.20 | 72.52 |
| imported/sherlock/everything-greedy | 581881 | 289.92 ± 0.8% | not timed | not timed | 171.57 ± 29.7% | 30.67 ± 35.0% | not timed | not timed | 288.99 ± 0.4% | | 1.00 | 1.69 | 9.45 |
| imported/sherlock/everything-greedy-nl | 594933 | 510.02 ± 1.2% | not timed | not timed | 223.24 ± 0.7% | 34.65 ± 0.9% | not timed | not timed | 510.70 ± 0.2% | | 1.00 | 2.28 | 14.72 |
| imported/sherlock/letters | 447175 | 64.60 ± 7.7% | not timed | not timed | 34.12 ± 0.8% | 6.62 ± 40.7% | not timed | not timed | 64.56 ± 28.6% | | 1.00 | 1.89 | 9.76 |
| imported/sherlock/letters-upper | 14180 | 436.80 ± 6.2% | not timed | not timed | 363.54 ± 3.4% | 30.81 ± 30.2% | not timed | not timed | 434.55 ± 3.4% | | 1.01 | 1.20 | 14.18 |
| imported/sherlock/letters-lower | 432995 | 65.35 ± 29.6% | not timed | not timed | 32.71 ± 2.2% | 6.49 ± 5.8% | not timed | not timed | 65.23 ± 8.0% | | 1.00 | 2.00 | 10.06 |
| imported/sherlock/words | 447639 | 121.80 ± 4.9% | not timed | not timed | 82.01 ± 0.6% | 15.21 ± 16.1% | not timed | not timed | 121.95 ± 6.6% | | 1.00 | 1.49 | 8.01 |
| imported/sherlock/before-holmes | 4073 | 13704.89 ± 0.2% | not timed | not timed | 13303.35 ± 0.2% | 25.58 ± 0.4% | not timed | not timed | 13651.77 ± 10.7% | | 1.00 | 1.03 | 535.81 |
| imported/sherlock/before-after-holmes | 2593 | 13258.20 ± 0.4% | not timed | not timed | 15037.05 ± 0.3% | 25.77 ± 0.6% | not timed | not timed | 13305.99 ± 6.3% | | 1.00 | 0.88 | 514.43 |
| imported/sherlock/holmes-cochar-watson | 150 | 10043.73 ± 0.5% | not timed | not timed | 7624.60 ± 0.8% | 34.79 ± 0.9% | not timed | not timed | 10076.37 ± 0.4% | | 1.00 | 1.32 | 288.69 |
| imported/sherlock/holmes-coword-watson | 14309 | 1274.96 ± 0.3% | not timed | not timed | 1232.25 ± 0.0% | 7.60 ± 9.2% | not timed | not timed | 1275.56 ± 0.3% | | 1.00 | 1.03 | 167.75 |
| imported/sherlock/quotes | 14437 | 1515.85 ± 1.0% | not timed | not timed | 2226.27 ± 1.6% | 37.63 ± 0.2% | not timed | not timed | 1505.37 ± 1.6% | | 1.01 | 0.68 | 40.28 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 35447.31 ± 0.3% | not timed | not timed | 31463.64 ± 0.7% | 40.13 ± 1.4% | not timed | not timed | 35210.16 ± 0.3% | | 1.01 | 1.13 | 883.30 |
| imported/sherlock/word-ending-n | 35297 | 469.14 ± 0.5% | not timed | not timed | 403.96 ± 0.2% | 25.17 ± 29.9% | not timed | not timed | 469.82 ± 0.3% | | 1.00 | 1.16 | 18.64 |
| imported/sherlock/repeated-class-negation | 2130 | 16717.86 ± 0.3% | not timed | not timed | 16532.78 ± 0.2% | 12.30 ± 18.1% | not timed | not timed | 16774.44 ± 7.2% | | 1.00 | 1.01 | 1358.94 |
| imported/sherlock/ing-suffix | 20547 | 569.24 ± 1.6% | not timed | not timed | 513.40 ± 0.4% | 30.16 ± 28.5% | not timed | not timed | 550.71 ± 0.8% | | 1.03 | 1.11 | 18.88 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1724.04 ± 0.7% | not timed | not timed | 2880.95 ± 0.9% | 22.20 ± 2.1% | not timed | not timed | 1723.29 ± 1.3% | | 1.00 | 0.60 | 77.65 |
| opt/accelerate/whole-line | 239963 | 501.53 ± 0.2% | not timed | not timed | 413.78 ± 0.6% | 92.89 ± 16.3% | not timed | not timed | 435.38 ± 0.8% | | 1.15 | 1.21 | 5.40 |
| opt/accelerate/non-dna | 16745 | 449.41 ± 1.4% | not timed | not timed | 438.46 ± 0.6% | 33.35 ± 23.4% | not timed | not timed | 417.31 ± 0.4% | | 1.08 | 1.02 | 13.47 |
| opt/backtrack/words-english | 40536 | 135.61 ± 3.8% | not timed | not timed | 109.13 ± 0.3% | 22.52 ± 6.4% | not timed | not timed | 131.38 ± 6.4% | | 1.03 | 1.24 | 6.02 |
| opt/fixed-length/too-small-ascii | 0 | 1370.69 ± 6.2% | not timed | not timed | 707.08 ± 1.0% | 123.96 ± 2.9% | not timed | not timed | 1367.99 ± 6.5% | | 1.00 | 1.94 | 11.06 |
| opt/fixed-length/too-big-ascii | 0 | 11194.13 ± 0.3% | not timed | not timed | 6316.14 ± 1.5% | 151.07 ± 0.7% | not timed | not timed | 11178.48 ± 1.2% | | 1.00 | 1.77 | 74.10 |
| opt/fixed-length/go33484-1 | 0 | 2148931.41 ± 1.1% | not timed | not timed | 1221285.91 ± 0.8% | 89340.57 ± 1.1% | not timed | not timed | 2147944.30 ± 28.9% | | 1.00 | 1.76 | 24.05 |
| opt/fixed-length/go33484-2 | 0 | 2151115.44 ± 12.6% | not timed | not timed | 1220719.19 ± 22.7% | 29768.94 ± 1.2% | not timed | not timed | 2152676.03 ± 0.2% | | 1.00 | 1.76 | 72.26 |
| opt/fixed-length/go33484-3 | 0 | 215120.26 ± 0.7% | not timed | not timed | 122058.35 ± 0.4% | 935.97 ± 25.0% | not timed | not timed | 215343.45 ± 0.7% | | 1.00 | 1.76 | 229.84 |
| opt/literal-alt/one-pattern | 1 | 606.63 ± 1.9% | not timed | not timed | 566.66 ± 0.9% | 0.38 ± 1.8% | not timed | not timed | 607.01 ± 2.1% | | 1.00 | 1.07 | 1600.42 |
| opt/onepass/fn-predicate | 916 | 433.51 ± 1.0% | not timed | not timed | 392.18 ± 1.8% | 215.51 ± 17.3% | not timed | not timed | 430.78 ± 1.0% | | 1.01 | 1.11 | 2.01 |
| opt/onepass/first-three-words-english | 35128 | 174.46 ± 5.6% | not timed | not timed | 233.24 ± 0.8% | 83.65 ± 17.1% | not timed | not timed | 175.50 ± 10.7% | | 0.99 | 0.75 | 2.09 |
| opt/prefilter/literal-english | 1 | 68535.60 ± 2.2% | not timed | not timed | 46375.65 ± 0.5% | 26715.50 ± 0.4% | not timed | not timed | 68816.74 ± 1.0% | | 1.00 | 1.48 | 2.57 |
| opt/prefilter/literal-casei-english | 1 | 49369.42 ± 0.6% | not timed | not timed | 14294.71 ± 0.1% | 33.78 ± 2.2% | not timed | not timed | 49212.29 ± 1.6% | | 1.00 | 3.45 | 1461.47 |
| opt/prefilter/literal-russian | 1 | 68798.23 ± 1.4% | not timed | not timed | 46399.88 ± 0.9% | 1806.74 ± 0.5% | not timed | not timed | 69030.73 ± 3.2% | | 1.00 | 1.48 | 38.08 |
| opt/prefilter/literal-casei-russian | 1 | 25956.35 ± 11.1% | not timed | not timed | 11029.83 ± 0.8% | 37.69 ± 1.1% | not timed | not timed | 26102.19 ± 19.2% | | 0.99 | 2.35 | 688.70 |
| opt/prefilter/rust-functions | 948 | 14581.14 ± 1.2% | not timed | not timed | 12840.44 ± 1.1% | 1931.94 ± 0.7% | not timed | not timed | 14626.30 ± 2.0% | | 1.00 | 1.14 | 7.55 |
| opt/reverse-anchored/word-end | 1 | 35545213.55 ± 3.1% | not timed | not timed | 26989223.38 ± 2.4% | 55.23 ± 3.5% | not timed | not timed | 35371695.00 ± 2.0% | | 1.00 | 1.32 | 643603.55 |
| opt/reverse-inner/holmes | 2593 | 13185.66 ± 2.4% | not timed | not timed | 14702.25 ± 2.3% | 25.03 ± 1.3% | not timed | not timed | 13126.24 ± 4.1% | | 1.00 | 0.90 | 526.72 |
| opt/reverse-inner/email | 47 | 83178.68 ± 0.7% | not timed | not timed | 92449.85 ± 1.2% | 35.13 ± 3.1% | not timed | not timed | 83007.60 ± 1.1% | | 1.00 | 0.90 | 2367.73 |
| opt/reverse-inner/factored-prefix | 3542 | 595.64 ± 2.0% | not timed | not timed | 580.14 ± 3.6% | 13.77 ± 1.1% | not timed | not timed | 589.28 ± 1.4% | | 1.01 | 1.03 | 43.24 |
| opt/reverse-inner/no-quadratic-backward | 0 | 22939.13 ± 3.0% | not timed | not timed | 598.81 ± 2.0% | 85.10 ± 1.9% | not timed | not timed | 22833.73 ± 2.5% | | 1.00 | 38.31 | 269.55 |
| opt/reverse-inner/no-quadratic-forward | 0 | 700.12 ± 1.3% | not timed | not timed | 278.19 ± 3.3% | 26.72 ± 1.9% | not timed | not timed | 708.15 ± 2.7% | | 0.99 | 2.52 | 26.20 |
| opt/reverse-suffix/holmes | 4073 | 13640.05 ± 8.1% | not timed | not timed | 13309.03 ± 1.8% | 25.48 ± 1.5% | not timed | not timed | 13663.16 ± 1.7% | | 1.00 | 1.02 | 535.23 |
| opt/reverse-suffix/no-quadratic | 0 | 23182.19 ± 1.0% | not timed | not timed | 602.93 ± 2.2% | 84.53 ± 4.3% | not timed | not timed | 23010.19 ± 4.6% | | 1.01 | 38.45 | 274.23 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 176.47 ± 4.6% | not timed | not timed | 174.66 ± 4.1% | 16.43 ± 20.5% | not timed | not timed | 173.13 ± 9.5% | | 1.02 | 1.01 | 10.74 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 177.34 ± 4.7% | not timed | not timed | 178.20 ± 1.4% | 16.64 ± 17.9% | not timed | not timed | 179.31 ± 2.6% | | 0.99 | 1.00 | 10.66 |
| reported/i1095-word-repetition/unicode-search | 512 | 144.30 ± 29.8% | not timed | not timed | 0.47 ± 2.6% | 118.93 ± 2.6% | not timed | not timed | 146.01 ± 30.5% | | 0.99 | 306.10 | 1.21 |
| reported/i1095-word-repetition/ascii-search | 256 | 303.19 ± 3.9% | not timed | not timed | 283.74 ± 2.4% | 108.94 ± 0.5% | not timed | not timed | 301.82 ± 3.6% | | 1.00 | 1.07 | 2.78 |
| reported/i13-subset-regex/original-ascii | 4094 | 11420.26 ± 3.5% | not timed | not timed | 3921.75 ± 3.3% | 11.92 ± 1.6% | not timed | not timed | 11404.20 ± 2.6% | | 1.00 | 2.91 | 958.47 |
| reported/i13-subset-regex/original-unicode | 4094 | 11435.72 ± 1.9% | not timed | not timed | 209.87 ± 2.4% | 12.01 ± 1.9% | not timed | not timed | 11415.17 ± 1.9% | | 1.00 | 54.49 | 951.95 |
| reported/i13-subset-regex/big-ascii | 1955 | 10623.03 ± 5.5% | not timed | not timed | 53.36 ± 3.5% | 9.90 ± 3.1% | not timed | not timed | 10490.79 ± 3.7% | | 1.01 | 199.10 | 1073.37 |
| reported/i13-subset-regex/big-unicode | 1955 | 10752.14 ± 2.9% | not timed | not timed | 9.69 ± 54.9% | 10.48 ± 2.2% | not timed | not timed | 10780.45 ± 0.6% | | 1.00 | 1110.03 | 1026.35 |
| reported/i13-subset-regex/huge-ascii | 55 | 10026.45 ± 2.5% | not timed | not timed | 8.79 ± 1.0% | 9.44 ± 3.6% | not timed | not timed | 9997.75 ± 0.6% | | 1.00 | 1140.28 | 1062.06 |
| reported/i13-subset-regex/huge-unicode | 55 | 9749.94 ± 1.2% | not timed | not timed | 8.48 ± 2.8% | 9.30 ± 2.3% | not timed | not timed | 9797.34 ± 4.0% | | 1.00 | 1149.10 | 1048.64 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.00 ± 5.1% | not timed | not timed | 8.76 ± 5.1% | 9.32 ± 8.1% | not timed | not timed | 6.97 ± 5.4% | | 1.00 | 0.80 | 0.75 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.06 ± 7.0% | not timed | not timed | 8.77 ± 3.8% | 9.28 ± 2.8% | not timed | not timed | 7.21 ± 4.0% | | 0.98 | 0.80 | 0.76 |
| reported/i787-keywords/ascii | 5674 | 553.51 ± 0.8% | not timed | not timed | 172.18 ± 1.1% | 7.24 ± 0.7% | not timed | not timed | 551.88 ± 0.7% | | 1.00 | 3.21 | 76.48 |
| reported/i787-keywords/opt-ascii | 5674 | 555.38 ± 3.5% | not timed | not timed | 265.54 ± 0.3% | 11.89 ± 1.8% | not timed | not timed | 553.46 ± 1.8% | | 1.00 | 2.09 | 46.72 |
| slow/quadratic-regex-1x | 100 | 7.71 ± 0.3% | not timed | not timed | 5.87 ± 10.5% | 0.05 ± 0.4% | not timed | not timed | 7.66 ± 2.5% | | 1.01 | 1.31 | 148.17 |
| slow/quadratic-regex-2x | 199 | 3.64 ± 0.4% | not timed | not timed | 3.03 ± 1.0% | 0.01 ± 0.9% | not timed | not timed | 3.62 ± 1.3% | | 1.00 | 1.20 | 274.36 |
| slow/quadratic-haystack-1x | 100 | 27.99 ± 3.6% | not timed | not timed | 12.16 ± 1.9% | 1.01 ± 15.1% | not timed | not timed | 27.57 ± 3.7% | | 1.02 | 2.30 | 27.67 |
| slow/quadratic-haystack-2x | 200 | 25.20 ± 5.0% | not timed | not timed | 6.11 ± 1.6% | 0.56 ± 31.6% | not timed | not timed | 24.83 ± 2.4% | | 1.01 | 4.12 | 44.92 |
| unicode/codepoints/any-one | 1112064 | 320.45 ± 7.5% | not timed | not timed | 238.84 ± 32.7% | 19.69 ± 24.9% | not timed | not timed | 321.96 ± 3.1% | | 1.00 | 1.34 | 16.27 |
| unicode/codepoints/any-all | 4382592 | 278.79 ± 2.4% | not timed | not timed | 255.79 ± 3.4% | 122.49 ± 2.0% | not timed | not timed | 277.02 ± 6.2% | | 1.01 | 1.09 | 2.28 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.70 ± 1.9% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 589.99 ± 3.8% | not timed | not timed | 588.90 ± 2.8% | 149.04 ± 3.7% | not timed | not timed | 597.87 ± 2.4% | | 0.99 | 1.00 | 3.96 |
| unicode/overlapping-words/ascii | 6156 | 41.10 ± 4.3% | not timed | not timed | 42.32 ± 5.0% | 4.36 ± 24.4% | not timed | not timed | 40.77 ± 14.8% | | 1.01 | 0.97 | 9.43 |
| unicode/overlapping-words/english | 6156 | 14.69 ± 3.8% | not timed | not timed | 3.08 ± 1.4% | 2.87 ± 2.2% | not timed | not timed | 12.72 ± 1.3% | | 1.15 | 4.77 | 5.12 |
| unicode/overlapping-words/russian | 5710 | 6.90 ± 3.1% | not timed | not timed | 3.27 ± 3.9% | 6.84 ± 7.2% | not timed | not timed | 6.09 ± 3.3% | | 1.13 | 2.11 | 1.01 |
| unicode/word/boundary-any-english | 450561 | 126.49 ± 15.9% | not timed | not timed | 83.46 ± 3.9% | 9.95 ± 25.5% | not timed | not timed | 128.14 ± 8.4% | | 0.99 | 1.52 | 12.71 |
| unicode/word/boundary-long-english | 3466 | 609.29 ± 1.2% | not timed | not timed | 589.85 ± 1.5% | 34.97 ± 1.3% | not timed | not timed | 608.19 ± 1.5% | | 1.00 | 1.03 | 17.42 |
| unicode/word/around-holmes-english | 27 | 62978.70 ± 2.2% | not timed | not timed | 44183.68 ± 3.1% | 23.72 ± 2.5% | not timed | not timed | 62317.96 ± 2.8% | | 1.01 | 1.43 | 2655.28 |
| wild/bibleref/long | 874 | 571.54 ± 0.5% | not timed | not timed | 568.90 ± 1.3% | 7.96 ± 0.9% | not timed | not timed | 568.59 ± 1.1% | | 1.01 | 1.00 | 71.77 |
| wild/bibleref/short | 30 | 25.08 ± 8.0% | not timed | not timed | 31.92 ± 1.8% | 16.71 ± 8.9% | not timed | not timed | 24.94 ± 4.3% | | 1.01 | 0.79 | 1.50 |
| wild/bibleref/line | 874 | 496.32 ± 2.0% | not timed | not timed | 280.22 ± 2.8% | 9.94 ± 2.8% | not timed | not timed | 499.63 ± 2.2% | | 0.99 | 1.77 | 49.94 |
| wild/caddy/caddy | 6 | 453.83 ± 5.3% | not timed | not timed | 287.73 ± 2.1% | 78.69 ± 19.7% | not timed | not timed | 455.10 ± 11.1% | | 1.00 | 1.58 | 5.77 |
| wild/dot-star-capture/rust-src-tools | 6 | 1444.30 ± 3.0% | not timed | not timed | 401.72 ± 0.9% | 15.78 ± 1.1% | not timed | not timed | 1453.34 ± 1.0% | | 0.99 | 3.60 | 91.54 |
| wild/ruff/noqa | 84 | 503.78 ± 6.4% | not timed | not timed | 510.12 ± 0.9% | 21.36 ± 7.2% | not timed | not timed | 502.68 ± 6.6% | | 1.00 | 0.99 | 23.58 |
| wild/ruff/unnecessary-coding-comment | 16 | 1068.07 ± 1.2% | not timed | not timed | 720.58 ± 2.2% | 141.83 ± 15.6% | not timed | not timed | 1063.37 ± 3.0% | | 1.00 | 1.48 | 7.53 |
| wild/ruff/string-quote-prefix | 2972 | 1600.40 ± 3.0% | not timed | not timed | 484.95 ± 1.5% | 400.17 ± 39.8% | not timed | not timed | 1590.18 ± 19.8% | | 1.01 | 3.30 | 4.00 |
| wild/ruff/space-around-operator | 1224378 | 230.69 ± 3.4% | not timed | not timed | 223.63 ± 1.2% | 18.89 ± 3.4% | not timed | not timed | 225.55 ± 11.2% | | 1.02 | 1.03 | 12.21 |
| wild/ruff/shebang | 282 | 1083.05 ± 3.2% | not timed | not timed | 378.26 ± 2.4% | 119.89 ± 13.2% | not timed | not timed | 1094.45 ± 1.0% | | 0.99 | 2.86 | 9.03 |
| wild/rustsec-cargo-audit/original-unix | 471 | 22175.77 ± 4.8% | not timed | not timed | 23709.57 ± 0.9% | 8839.74 ± 1.0% | not timed | not timed | 21746.55 ± 2.3% | | 1.02 | 0.94 | 2.51 |
| wild/rustsec-cargo-audit/original-windows | 462 | 20751.92 ± 1.6% | not timed | not timed | 22191.62 ± 1.1% | 8276.05 ± 2.4% | not timed | not timed | 20744.46 ± 2.6% | | 1.00 | 0.94 | 2.51 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 21755.97 ± 3.2% | not timed | not timed | 23062.38 ± 1.9% | 8658.31 ± 58.2% | not timed | not timed | 20979.78 ± 4.7% | | 1.04 | 0.94 | 2.51 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 18278.38 ± 6.2% | not timed | not timed | 22871.84 ± 2.8% | 8562.49 ± 4.5% | not timed | not timed | 18105.99 ± 5.8% | | 1.01 | 0.80 | 2.13 |
| wild/url/search | 234965 | 442.21 ± 4.1% | not timed | not timed | 61.19 ± 5.0% | 2.45 ± 1.6% | not timed | not timed | 451.47 ± 3.0% | | 0.98 | 7.23 | 180.77 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 6.3% | not timed | not timed | 0.01 ± 2.4% | 0.01 ± 33.5% | not timed | not timed | 0.03 ± 43.7% | | 0.99 | 2.66 | 4.09 |
| dictionary/compile/english-15 | 1 | 0.34 ± 21.1% | not timed | not timed | 0.09 ± 0.9% | 0.12 ± 26.5% | not timed | not timed | 0.34 ± 3.4% | | 0.99 | 3.67 | 2.93 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.26 ± 6.8% | not timed | not timed | 0.02 ± 30.6% | 37.85 ± 11.0% | not timed | not timed | 0.26 ± 5.8% | | 0.99 | 10.75 | 0.0069 |
| reported/i1095-word-repetition/ascii-compile | 1 | 42.57 ± 13.1% | not timed | not timed | 16.78 ± 5.0% | 62.31 ± 21.2% | not timed | not timed | 43.12 ± 20.6% | | 0.99 | 2.54 | 0.68 |
| reported/i787-keywords/compile | 1 | 37.50 ± 2.8% | not timed | not timed | 2.36 ± 1.9% | 18.71 ± 23.3% | not timed | not timed | 37.44 ± 3.2% | | 1.00 | 15.91 | 2.00 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 362.08 ± 13.6% | not timed | not timed | 143.66 ± 6.4% | 585.48 ± 21.9% | not timed | not timed | 367.90 ± 15.1% | | 0.98 | 2.52 | 0.62 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 50.98 ± 2.8% | not timed | not timed | 5.52 ± 0.7% | 49.33 ± 1.5% | not timed | not timed | 51.88 ± 3.0% | | 0.98 | 9.24 | 1.03 |
| unicode/compile/one-letter | 53 | 6.96 ± 15.2% | not timed | not timed | 5.83 ± 0.4% | 64.69 ± 3.8% | not timed | not timed | 6.96 ± 2.4% | | 1.00 | 1.19 | 0.11 |
| unicode/compile/fifty-letters | 1 | 1.16 ± 14.4% | not timed | not timed | 0.13 ± 0.5% | 65.86 ± 3.9% | not timed | not timed | 1.18 ± 17.2% | | 0.98 | 9.19 | 0.0175 |
| unicode/compile/fifty-letters-ascii | 1 | 199.33 ± 5.8% | not timed | not timed | 68.73 ± 1.1% | 211.01 ± 13.3% | not timed | not timed | 201.52 ± 8.5% | | 0.99 | 2.90 | 0.94 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 425.24 ± 4.2% | not timed | not timed | 51.02 ± 19.7% | 763.82 ± 15.9% | not timed | not timed | 442.05 ± 57.4% | | 0.96 | 8.34 | 0.56 |
| unicode/compile/match-every-line-ascii | 4 | 697.89 ± 2.4% | not timed | not timed | 165.42 ± 0.2% | 758.56 ± 3.0% | not timed | not timed | 710.46 ± 28.4% | | 0.98 | 4.22 | 0.92 |
| unicode/compile/negated-class-matches-codepoint | 1 | 343.90 ± 3.4% | not timed | not timed | 56.00 ± 0.6% | 1394.78 ± 13.7% | not timed | not timed | 350.66 ± 2.8% | | 0.98 | 6.14 | 0.25 |
| wild/bibleref/compile | 3 | 6.06 ± 4.0% | not timed | not timed | 2.43 ± 1.0% | 33.49 ± 3.3% | not timed | not timed | 6.18 ± 3.1% | | 0.98 | 2.49 | 0.18 |
| wild/url/compile | 1 | 0.65 ± 15.4% | not timed | not timed | 0.20 ± 3.0% | 0.50 ± 25.5% | not timed | not timed | 0.65 ± 18.4% | | 1.00 | 3.25 | 1.32 |

