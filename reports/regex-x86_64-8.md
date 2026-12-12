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
| literal: a word | 217 | 50138.42 ± 0.5% | 11781.51 ± 0.2% | 33.14 ± 0.5% | 39126.09 ± 0.6% | 11897.23 ± 3.8% | 12.77 ± 0.3% | 107.28 ± 2.3% | 50144.25 ± 1.2% | 4.26 | 1.00 | 1.28 | 4.21 |
| literal: a word that is not there | 0 | 65120.58 ± 0.3% | 10997.05 ± 1.5% | 34.27 ± 62.6% | 45858.88 ± 67.9% | 43454.56 ± 3.3% | 12.59 ± 2.2% | 101.25 ± 0.2% | 65169.82 ± 0.4% | 5.92 | 1.00 | 1.42 | 1.50 |
| literal: one of four words | 661 | 15631.34 ± 0.2% | 1653.90 ± 0.2% | 18.35 ± 0.8% | 11212.31 ± 5.2% | 24.94 ± 2.0% | 4.48 ± 4.8% | 7.67 ± 4.1% | 15605.50 ± 1.6% | 9.45 | 1.00 | 1.39 | 626.70 |
| literal: a word in any case | 217 | 43807.48 ± 0.9% | 1768.64 ± 1.4% | 25.59 ± 0.4% | 11380.55 ± 3.9% | 47.17 ± 2.0% | refused | differs | 43890.46 ± 2.6% | 24.77 | 1.00 | 3.85 | 928.66 |
| literal: an href attribute | 33 | 41447.62 ± 0.4% | 616.41 ± 0.7% | 32.98 ± 0.8% | 34966.72 ± 1.6% | 2981.03 ± 4.4% | 9.53 ± 0.4% | 93.53 ± 1.1% | 41440.08 ± 0.8% | 67.24 | 1.00 | 1.19 | 13.90 |
| literal: a word, second text | 123 | 52988.98 ± 0.1% | 6336.61 ± 1.4% | 31.69 ± 0.3% | 39361.52 ± 0.7% | 11496.93 ± 4.9% | 14.48 ± 0.4% | 90.84 ± 0.6% | 53014.46 ± 0.3% | 8.36 | 1.00 | 1.35 | 4.61 |
| class: two capitalized words | 1331 | 1128.57 ± 0.2% | 612.47 ± 0.2% | 31.85 ± 0.9% | 574.95 ± 0.2% | 43.96 ± 9.9% | 10.99 ± 0.3% | 79.77 ± 1.5% | 1126.57 ± 0.6% | 1.84 | 1.00 | 1.96 | 25.67 |
| class: a word that ends in ing | 3399 | 585.00 ± 0.3% | 584.53 ± 0.7% | 22.50 ± 0.4% | 540.24 ± 0.3% | 32.46 ± 9.0% | 6.19 ± 0.2% | 20.51 ± 0.9% | 584.33 ± 0.4% | 1.00 | 1.00 | 1.08 | 18.02 |
| class: a word in capitals | 2332 | 1563.22 ± 0.6% | 617.30 ± 4.2% | 33.26 ± 1.9% | 566.04 ± 0.2% | 47.66 ± 2.2% | 12.43 ± 0.4% | 101.78 ± 1.0% | 1559.86 ± 0.5% | 2.53 | 1.00 | 2.76 | 32.80 |
| class: a number | 8288 | 3049.14 ± 0.6% | 848.84 ± 0.5% | 32.95 ± 0.5% | 1801.06 ± 6.3% | 48.10 ± 15.7% | 0.38 ± 1.2% | 75.26 ± 0.5% | 3067.57 ± 0.6% | 3.59 | 0.99 | 1.69 | 63.40 |
| class: two capitalized words, second text | 5359 | 522.06 ± 0.4% | 525.62 ± 0.2% | 29.11 ± 7.8% | 475.40 ± 2.3% | 36.87 ± 10.1% | 12.77 ± 0.2% | 74.43 ± 0.4% | 523.08 ± 0.4% | 0.99 | 1.00 | 1.10 | 14.16 |
| other: a word between two words | 6104 | 855.76 ± 0.8% | 604.96 ± 0.1% | 28.35 ± 16.3% | 816.34 ± 1.0% | 124.71 ± 13.9% | 8.48 ± 0.2% | 83.32 ± 0.7% | 856.44 ± 7.8% | 1.41 | 1.00 | 1.05 | 6.86 |
| other: a number before a unit, second text | 1481 | 10642.23 ± 0.7% | 1177.55 ± 2.4% | 32.37 ± 1.0% | 8225.01 ± 1.0% | 44.96 ± 6.0% | 13.32 ± 3.2% | 77.90 ± 0.7% | 10668.32 ± 0.8% | 9.04 | 1.00 | 1.29 | 236.71 |
| other: a heading's start tag | 110 | 24406.83 ± 0.2% | 748.06 ± 0.2% | 34.03 ± 1.9% | 2627.59 ± 2.0% | 2012.87 ± 4.7% | 11.71 ± 0.5% | 110.23 ± 1.0% | 24826.42 ± 0.7% | 32.63 | 0.98 | 9.29 | 12.13 |
| other: a whole word | 217 | 31687.53 ± 0.2% | 608.95 ± 0.1% | 32.51 ± 0.2% | 28443.12 ± 1.1% | 53.58 ± 0.7% | 11.00 ± 0.2% | 62.65 ± 0.2% | 31677.89 ± 0.2% | 52.04 | 1.00 | 1.11 | 591.40 |
| other: a line's first word, second text | 3716 | 3011.36 ± 1.3% | 599.61 ± 0.3% | 35.51 ± 0.1% | 2320.88 ± 1.3% | 70.28 ± 3.7% | refused | refused | 3025.00 ± 2.1% | 5.02 | 1.00 | 1.30 | 42.85 |
| other: fourteen octets before an x | 87 | 35231.60 ± 0.7% | 246.05 ± 0.4% | 9.29 ± 0.4% | 3490.44 ± 1.0% | 11.65 ± 0.7% | differs | 19.69 ± 1.3% | 35281.60 ± 0.4% | 143.19 | 1.00 | 10.09 | 3023.01 |
| other: a Greek word | 21815 | 567.71 ± 0.4% | 442.20 ± 0.2% | 43.98 ± 0.6% | 304.93 ± 0.6% | 57.27 ± 9.2% | differs | refused | 568.41 ± 2.6% | 1.28 | 1.00 | 1.86 | 9.91 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 31.75 ± 1.6% | 31.20 ± 0.3% | 1.13 ± 10.4% | 19.71 ± 0.5% | 2.71 ± 0.9% | differs | 4.07 ± 0.8% | 31.34 ± 1.9% | 1.02 | 1.01 | 1.61 | 11.71 |
| a UUID | 32895 | 27.50 ± 6.4% | 27.71 ± 0.1% | 0.91 ± 0.2% | 15.11 ± 0.1% | 3.07 ± 2.9% | 0.52 ± 0.5% | 3.52 ± 5.3% | 27.74 ± 0.5% | 0.99 | 0.99 | 1.82 | 8.95 |
| an IPv4 address | 33176 | 39.23 ± 0.4% | 40.35 ± 0.4% | 2.47 ± 0.9% | 28.41 ± 0.3% | 6.92 ± 2.2% | differs | 4.16 ± 0.6% | 40.28 ± 1.0% | 0.97 | 0.97 | 1.38 | 5.67 |
| a date and time | 32954 | 37.87 ± 2.5% | 37.72 ± 1.0% | 1.86 ± 0.6% | 21.64 ± 0.7% | 8.22 ± 2.7% | 0.90 ± 0.4% | 7.16 ± 1.8% | 37.54 ± 0.7% | 1.00 | 1.01 | 1.75 | 4.61 |
| a field path | 32606 | 34.03 ± 13.2% | 34.00 ± 0.9% | 1.24 ± 0.5% | 22.90 ± 0.0% | 3.55 ± 2.6% | differs | 3.00 ± 0.7% | 34.06 ± 13.3% | 1.00 | 1.00 | 1.49 | 9.58 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 10.92 ± 0.5% | 10.93 ± 0.4% | 10.92 ± 8.9% | 13.43 ± 1.4% | 5.80 ± 2.5% | 0.75 ± 0.2% | none | 10.92 ± 1.4% | 1.00 | 1.00 | 0.81 | 1.88 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 240.91 ± 0.2% | 241.35 ± 0.4% | 283.54 ± 0.2% | 102.71 ± 1.6% | 244.89 ± 24.5% | 712.27 ± 4.7% | 4808.56 ± 1.6% | 241.12 ± 0.8% | 1.00 | 1.00 | 2.35 | 0.98 |
| a UUID | 62 | 162.18 ± 0.5% | 162.32 ± 0.2% | 181.04 ± 0.4% | 57.50 ± 1.5% | 118.64 ± 0.4% | 253.97 ± 4.8% | 5203.12 ± 1.7% | 162.34 ± 0.2% | 1.00 | 1.00 | 2.82 | 1.37 |
| an IPv4 address | 29 | 457.08 ± 0.2% | 455.91 ± 12.1% | 645.91 ± 0.9% | 87.55 ± 1.5% | 148.70 ± 1.5% | 410.19 ± 2.7% | 8959.79 ± 1.1% | 457.07 ± 0.7% | 1.00 | 1.00 | 5.22 | 3.07 |
| a date and time | 56 | 339.99 ± 18.3% | 337.73 ± 0.7% | 430.72 ± 0.3% | 86.44 ± 0.4% | 159.91 ± 9.2% | 476.16 ± 1.8% | 5289.11 ± 1.3% | 340.19 ± 0.1% | 1.01 | 1.00 | 3.93 | 2.13 |
| a field path | 39 | 236.50 ± 1.1% | 236.93 ± 0.4% | 278.12 ± 0.2% | 95.39 ± 1.6% | 227.79 ± 5.6% | 748.10 ± 2.7% | 5851.33 ± 1.3% | 237.06 ± 0.6% | 1.00 | 1.00 | 2.48 | 1.04 |
| literal: a word | 7 | 700.13 ± 4.7% | 748.94 ± 5.8% | 1365.23 ± 0.2% | 651.86 ± 0.7% | 789.72 ± 0.8% | 1605.70 ± 12.0% | 34393.25 ± 0.2% | 699.45 ± 2.0% | 0.93 | 1.00 | 1.07 | 0.89 |
| literal: a word that is not there | 8 | 670.97 ± 0.5% | 721.48 ± 0.9% | 1285.68 ± 0.9% | 599.12 ± 1.3% | 757.42 ± 9.8% | 1506.91 ± 3.8% | 32645.07 ± 20.9% | 673.53 ± 0.3% | 0.93 | 1.00 | 1.12 | 0.89 |
| literal: one of four words | 26 | 256.92 ± 0.5% | 432.92 ± 12.0% | 587.02 ± 0.5% | 53.43 ± 0.5% | 289.70 ± 2.7% | 593.87 ± 2.2% | 16025.63 ± 1.6% | 257.52 ± 0.6% | 0.59 | 1.00 | 4.81 | 0.89 |
| literal: a word in any case | 11 | 484.27 ± 0.6% | 514.45 ± 0.7% | 761.51 ± 0.6% | 18.83 ± 1.4% | 826.66 ± 2.9% | refused | 21641.18 ± 0.9% | 484.83 ± 0.3% | 0.94 | 1.00 | 25.72 | 0.59 |
| literal: an href attribute | 12 | 376.74 ± 0.3% | 389.56 ± 0.2% | 519.17 ± 0.3% | 51.03 ± 1.1% | 563.01 ± 2.3% | 1262.83 ± 2.5% | 24361.92 ± 2.0% | 376.83 ± 1.3% | 0.97 | 1.00 | 7.38 | 0.67 |
| literal: a word, second text | 10 | 622.32 ± 17.9% | 679.11 ± 0.4% | 1153.02 ± 0.4% | 537.33 ± 1.6% | 663.64 ± 4.9% | 1337.43 ± 17.3% | 29497.79 ± 2.3% | 624.96 ± 0.4% | 0.92 | 1.00 | 1.16 | 0.94 |
| class: two capitalized words | 23 | 489.30 ± 0.8% | 524.68 ± 0.7% | 782.94 ± 0.9% | 121.44 ± 0.7% | 599.21 ± 2.4% | 1226.78 ± 0.3% | 7863.67 ± 0.9% | 491.28 ± 1.1% | 0.93 | 1.00 | 4.03 | 0.82 |
| class: a word that ends in ing | 9 | 593.04 ± 0.8% | 680.73 ± 0.8% | 1197.83 ± 2.8% | 150.45 ± 15.1% | 860.99 ± 3.9% | 1759.57 ± 2.6% | 19126.60 ± 0.3% | 593.19 ± 0.8% | 0.87 | 1.00 | 3.94 | 0.69 |
| class: a word in capitals | 16 | 545.89 ± 0.6% | 591.36 ± 13.4% | 971.87 ± 1.3% | 154.71 ± 2.0% | 884.21 ± 1.4% | 1696.96 ± 0.6% | 10516.41 ± 0.4% | 545.58 ± 1.8% | 0.92 | 1.00 | 3.53 | 0.62 |
| class: a number | 6 | 661.18 ± 0.3% | 738.04 ± 0.5% | 1375.63 ± 1.2% | 46.44 ± 0.5% | 1607.08 ± 9.8% | 3000.53 ± 5.7% | 25860.25 ± 0.2% | 662.36 ± 0.2% | 0.90 | 1.00 | 14.24 | 0.41 |
| class: two capitalized words, second text | 23 | 489.51 ± 1.3% | 525.00 ± 1.3% | 782.69 ± 1.1% | 121.89 ± 1.0% | 596.59 ± 1.7% | 1216.51 ± 1.6% | 7859.52 ± 0.2% | 490.69 ± 0.5% | 0.93 | 1.00 | 4.02 | 0.82 |
| other: a word between two words | 13 | 589.05 ± 0.5% | 610.14 ± 0.5% | 973.22 ± 0.6% | 158.54 ± 1.5% | 579.84 ± 2.7% | 1340.64 ± 1.2% | 17134.26 ± 0.4% | 589.20 ± 0.4% | 0.97 | 1.00 | 3.72 | 1.02 |
| other: a number before a unit, second text | 15 | 419.09 ± 0.3% | 470.68 ± 0.2% | 681.86 ± 11.4% | 43.70 ± 12.7% | 724.03 ± 20.5% | 1488.78 ± 1.0% | 16834.14 ± 0.6% | 418.95 ± 0.3% | 0.89 | 1.00 | 9.59 | 0.58 |
| other: a heading's start tag | 13 | 384.97 ± 0.9% | 392.69 ± 0.4% | 522.92 ± 1.6% | 49.14 ± 1.1% | 714.49 ± 2.7% | 1383.80 ± 3.0% | 20507.97 ± 0.4% | 384.92 ± 0.5% | 0.98 | 1.00 | 7.83 | 0.54 |
| other: a whole word | 11 | 601.05 ± 0.6% | 640.01 ± 0.4% | 1033.51 ± 1.1% | 141.55 ± 1.5% | 679.81 ± 1.5% | 1340.49 ± 1.7% | 29208.48 ± 1.1% | 600.47 ± 0.8% | 0.94 | 1.00 | 4.25 | 0.88 |
| other: a line's first word, second text | 17 | 551.54 ± 0.5% | 602.45 ± 1.8% | 974.70 ± 16.1% | 147.26 ± 2.7% | 798.03 ± 2.7% | refused | refused | 548.56 ± 7.7% | 0.92 | 1.01 | 3.75 | 0.69 |
| other: fourteen octets before an x | 16 | 106.00 ± 2.0% | 154.26 ± 1.2% | 177.98 ± 2.7% | 17.91 ± 1.1% | 522.76 ± 13.5% | 578.46 ± 0.7% | 14668.93 ± 1.1% | 104.93 ± 2.7% | 0.69 | 1.01 | 5.92 | 0.20 |
| other: a Greek word | 8 | 447.80 ± 1.3% | 630.01 ± 0.6% | 1085.45 ± 2.3% | 63.03 ± 0.3% | 1605.91 ± 1.4% | 2784.99 ± 1.0% | refused | 447.90 ± 1.7% | 0.71 | 1.00 | 7.10 | 0.28 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 54720.07 ± 0.4% | not timed | not timed | 32534.56 ± 0.8% | 2746.79 ± 51.5% | not timed | not timed | 54879.84 ± 0.6% | | 1.00 | 1.68 | 19.92 |
| 01-literal/sherlock-casei-en | 522 | 45115.96 ± 0.6% | not timed | not timed | 9050.13 ± 0.7% | 34.10 ± 1.1% | not timed | not timed | 45430.51 ± 1.3% | | 0.99 | 4.99 | 1322.91 |
| 01-literal/sherlock-ru | 724 | 53033.45 ± 4.3% | not timed | not timed | 34551.31 ± 1.5% | 1279.05 ± 5.2% | not timed | not timed | 53026.88 ± 6.4% | | 1.00 | 1.53 | 41.46 |
| 01-literal/sherlock-casei-ru | 746 | 11691.36 ± 1.3% | not timed | not timed | 7798.87 ± 0.6% | 37.95 ± 0.4% | not timed | not timed | 12098.60 ± 1.2% | | 0.97 | 1.50 | 308.09 |
| 01-literal/sherlock-zh | 30 | 59285.23 ± 0.5% | not timed | not timed | 43021.26 ± 0.5% | 1626.33 ± 1.1% | not timed | not timed | 59351.64 ± 0.4% | | 1.00 | 1.38 | 36.45 |
| 02-literal-alternate/sherlock-en | 714 | 14192.82 ± 0.4% | not timed | not timed | 10941.25 ± 0.7% | 19.08 ± 1.8% | not timed | not timed | 14185.64 ± 0.4% | | 1.00 | 1.30 | 743.79 |
| 02-literal-alternate/sherlock-casei-en | 725 | 4973.11 ± 2.2% | not timed | not timed | 2323.51 ± 0.8% | 12.16 ± 1.4% | not timed | not timed | 5113.97 ± 4.2% | | 0.97 | 2.14 | 408.81 |
| 02-literal-alternate/sherlock-ru | 899 | 10224.46 ± 0.6% | not timed | not timed | 9634.08 ± 2.3% | 25.45 ± 6.8% | not timed | not timed | 10619.24 ± 4.9% | | 0.96 | 1.06 | 401.82 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2490.01 ± 4.0% | not timed | not timed | 1195.92 ± 0.2% | 10.62 ± 1.2% | not timed | not timed | 2521.07 ± 3.3% | | 0.99 | 2.08 | 234.41 |
| 02-literal-alternate/sherlock-zh | 207 | 19826.88 ± 0.8% | not timed | not timed | 12599.85 ± 1.2% | 35.48 ± 0.5% | not timed | not timed | 19854.46 ± 0.5% | | 1.00 | 1.57 | 558.76 |
| 03-date/ascii | 111817 | 131.60 ± 1.6% | not timed | not timed | 100.37 ± 0.5% | 0.22 ± 2.7% | not timed | not timed | 145.40 ± 0.8% | | 0.91 | 1.31 | 584.93 |
| 04-ruff-noqa/real | 84 | 501.36 ± 2.2% | not timed | not timed | 507.63 ± 0.3% | 18.30 ± 2.4% | not timed | not timed | 503.35 ± 0.2% | | 1.00 | 0.99 | 27.39 |
| 04-ruff-noqa/tweaked | 44 | 912.30 ± 1.1% | not timed | not timed | 516.42 ± 0.2% | 349.66 ± 1.7% | not timed | not timed | 914.08 ± 0.2% | | 1.00 | 1.77 | 2.61 |
| 05-lexer-veryl/single | 124800 | 4.11 ± 10.7% | not timed | not timed | 5.44 ± 0.9% | 0.26 ± 6.8% | not timed | not timed | 4.43 ± 1.8% | | 0.93 | 0.76 | 15.96 |
| 06-cloud-flare-redos/original | 107 | 445.55 ± 2.4% | not timed | not timed | 228.52 ± 0.3% | 25.12 ± 4.5% | not timed | not timed | 457.08 ± 2.3% | | 0.97 | 1.95 | 17.74 |
| 06-cloud-flare-redos/simplified-short | 102 | 443.24 ± 0.8% | not timed | not timed | 236.13 ± 1.2% | 27.72 ± 1.4% | not timed | not timed | 459.44 ± 0.3% | | 0.96 | 1.88 | 15.99 |
| 06-cloud-flare-redos/simplified-long | 10000 | 583.33 ± 0.4% | not timed | not timed | 259.42 ± 0.3% | 29.85 ± 0.2% | not timed | not timed | 584.26 ± 0.5% | | 1.00 | 2.25 | 19.54 |
| 07-unicode-character-data/parse-line | 558784 | 215.82 ± 0.9% | not timed | not timed | 199.58 ± 1.1% | 47.19 ± 4.4% | not timed | not timed | 244.51 ± 0.2% | | 0.88 | 1.08 | 4.57 |
| 08-words/all-english | 56691 | 120.56 ± 2.2% | not timed | not timed | 84.16 ± 1.6% | 14.20 ± 11.4% | not timed | not timed | 128.50 ± 1.3% | | 0.94 | 1.43 | 8.49 |
| 08-words/long-english | 839 | 619.05 ± 0.1% | not timed | not timed | 584.17 ± 0.3% | 35.08 ± 1.6% | not timed | not timed | 620.30 ± 0.1% | | 1.00 | 1.06 | 17.64 |
| 09-aws-keys/full | 0 | 1079.15 ± 0.8% | not timed | not timed | 538.45 ± 0.8% | 67.65 ± 2.7% | not timed | not timed | 1083.20 ± 8.6% | | 1.00 | 2.00 | 15.95 |
| 09-aws-keys/quick | 0 | 1196.85 ± 14.9% | not timed | not timed | 963.01 ± 0.7% | 418.99 ± 1.0% | not timed | not timed | 1219.87 ± 0.6% | | 0.98 | 1.24 | 2.86 |
| 10-bounded-repeat/letters-en | 1833 | 676.86 ± 0.7% | not timed | not timed | 556.79 ± 6.2% | 22.93 ± 1.4% | not timed | not timed | 680.88 ± 1.0% | | 0.99 | 1.22 | 29.51 |
| 10-bounded-repeat/letters-ru | 3475 | 518.17 ± 1.3% | not timed | not timed | 481.10 ± 0.8% | 25.22 ± 23.0% | not timed | not timed | 524.49 ± 1.8% | | 0.99 | 1.08 | 20.55 |
| 10-bounded-repeat/context | 53 | 108.47 ± 2.6% | not timed | not timed | 70.53 ± 10.9% | 22.48 ± 5.5% | not timed | not timed | 111.13 ± 1.5% | | 0.98 | 1.54 | 4.82 |
| 10-bounded-repeat/capitals | 11 | 639.93 ± 9.5% | not timed | not timed | 602.57 ± 2.1% | 40.10 ± 1.3% | not timed | not timed | 640.68 ± 8.0% | | 1.00 | 1.06 | 15.96 |
| 11-unstructured-to-json/extract | 600 | 73.02 ± 5.4% | not timed | not timed | 80.76 ± 9.8% | 52.09 ± 0.7% | not timed | not timed | 74.79 ± 1.6% | | 0.98 | 0.90 | 1.40 |
| 12-dictionary/single | 1 | 509.44 ± 1.4% | not timed | not timed | 481.08 ± 0.6% | 0.40 ± 7.4% | not timed | not timed | 513.03 ± 1.4% | | 0.99 | 1.06 | 1285.55 |
| 14-quadratic/1x | 100 | 26.84 ± 0.9% | not timed | not timed | 12.20 ± 0.2% | 1.04 ± 0.8% | not timed | not timed | 28.18 ± 0.6% | | 0.95 | 2.20 | 25.86 |
| 14-quadratic/2x | 200 | 24.45 ± 3.7% | not timed | not timed | 6.13 ± 0.4% | 0.56 ± 1.7% | not timed | not timed | 25.30 ± 0.8% | | 0.97 | 3.99 | 43.75 |
| 14-quadratic/10x | 1000 | 14.47 ± 0.7% | not timed | not timed | 1.22 ± 0.1% | 0.12 ± 1.6% | not timed | not timed | 14.91 ± 1.5% | | 0.97 | 11.89 | 120.15 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.24 ± 0.7% | not timed | not timed | 0.47 ± 0.7% | 0.65 ± 3.8% | not timed | not timed | 1.24 ± 0.6% | | 1.00 | 2.61 | 1.92 |
| 04-ruff-noqa/compile-real | 1 | 119.21 ± 1.3% | not timed | not timed | 17.28 ± 2.1% | 169.74 ± 5.2% | not timed | not timed | 118.56 ± 1.0% | | 1.01 | 6.90 | 0.70 |
| 05-lexer-veryl/compile-single | 1 | 15.80 ± 0.7% | not timed | not timed | 2.99 ± 0.4% | 7.92 ± 1.5% | not timed | not timed | 15.68 ± 2.6% | | 1.01 | 5.28 | 1.99 |
| 07-unicode-character-data/compile | 1 | 129.51 ± 0.7% | not timed | not timed | 30.53 ± 0.1% | 44.83 ± 1.8% | not timed | not timed | 130.05 ± 0.3% | | 1.00 | 4.24 | 2.89 |
| 09-aws-keys/compile-full | 1 | 54.55 ± 1.0% | not timed | not timed | 10.01 ± 0.7% | 28.02 ± 2.2% | not timed | not timed | 54.96 ± 1.3% | | 0.99 | 5.45 | 1.95 |
| 09-aws-keys/compile-quick | 1 | 186.22 ± 0.7% | not timed | not timed | 58.34 ± 0.5% | 157.98 ± 4.4% | not timed | not timed | 186.67 ± 0.3% | | 1.00 | 3.19 | 1.18 |
| 10-bounded-repeat/compile-context | 1 | 57.41 ± 0.6% | not timed | not timed | 13.71 ± 1.7% | 20.33 ± 2.8% | not timed | not timed | 58.09 ± 0.7% | | 0.99 | 4.19 | 2.82 |
| 10-bounded-repeat/compile-capitals | 1 | 85.33 ± 1.6% | not timed | not timed | 10.53 ± 0.2% | 29.40 ± 1.9% | not timed | not timed | 86.17 ± 0.4% | | 0.99 | 8.11 | 2.90 |
| 11-unstructured-to-json/compile | 1 | 192.53 ± 0.8% | not timed | not timed | 47.70 ± 12.0% | 80.19 ± 2.7% | not timed | not timed | 193.51 ± 1.1% | | 0.99 | 4.04 | 2.40 |
| 12-dictionary/compile-single | 1 | 0.34 ± 2.2% | not timed | not timed | 0.09 ± 7.4% | 0.11 ± 25.3% | not timed | not timed | 0.34 ± 13.2% | | 1.00 | 4.00 | 3.03 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 5.92 ± 16.9% | not timed | not timed | 6.80 ± 3.1% | 0.63 ± 15.6% | not timed | not timed | 7.06 ± 1.5% | | 0.84 | 0.87 | 9.45 |
| dictionary/search/english-10 | 690 | 372.00 ± 6.8% | not timed | not timed | 155.24 ± 1.7% | 0.01 ± 0.8% | not timed | not timed | 371.31 ± 6.0% | | 1.00 | 2.40 | 51599.93 |
| dictionary/search/english-15 | 15 | 508.47 ± 1.4% | not timed | not timed | 482.83 ± 1.9% | 0.37 ± 1.7% | not timed | not timed | 513.13 ± 1.4% | | 0.99 | 1.05 | 1375.57 |
| folly/awyer-inn-busted | 1 | 24071.28 ± 0.2% | not timed | not timed | 132.33 ± 1.2% | 48.49 ± 0.8% | not timed | not timed | 24130.58 ± 31.8% | | 1.00 | 181.91 | 496.44 |
| folly/literal-never-match-rare | 0 | 67383.72 ± 0.8% | not timed | not timed | 46439.86 ± 0.2% | 69444.99 ± 1.2% | not timed | not timed | 67364.33 ± 1.8% | | 1.00 | 1.45 | 0.97 |
| folly/literal-never-match-frequent | 0 | 52625.33 ± 1.4% | not timed | not timed | 46126.93 ± 0.3% | 2588.40 ± 0.3% | not timed | not timed | 53291.57 ± 8.6% | | 0.99 | 1.14 | 20.33 |
| folly/literal-never-match-tricksy | 1 | 27275.45 ± 1.1% | not timed | not timed | 6158.47 ± 1.0% | 1724.83 ± 0.2% | not timed | not timed | 27235.69 ± 1.3% | | 1.00 | 4.43 | 15.81 |
| grep/every-line | 239963 | 1412.23 ± 0.5% | not timed | not timed | 971.84 ± 1.0% | 380.39 ± 20.5% | not timed | not timed | 1415.36 ± 0.8% | | 1.00 | 1.45 | 3.71 |
| grep/long-words-ascii | 5073 | 559.12 ± 0.4% | not timed | not timed | 497.65 ± 0.5% | 52.36 ± 8.0% | not timed | not timed | 559.30 ± 0.2% | | 1.00 | 1.12 | 10.68 |
| imported/leipzig/twain | 811 | 57417.19 ± 2.8% | not timed | not timed | 43708.34 ± 1.6% | 13073.37 ± 11.8% | not timed | not timed | 57750.07 ± 1.5% | | 0.99 | 1.31 | 4.39 |
| imported/leipzig/twain-insensitive | 965 | 16874.98 ± 3.4% | not timed | not timed | 13464.28 ± 1.6% | 44.61 ± 5.8% | not timed | not timed | 16895.39 ± 4.2% | | 1.00 | 1.25 | 378.26 |
| imported/leipzig/shing | 1540 | 28717.17 ± 1.3% | not timed | not timed | 22276.93 ± 0.3% | 37.27 ± 1.3% | not timed | not timed | 29788.85 ± 2.4% | | 0.96 | 1.29 | 770.51 |
| imported/leipzig/huck-saw | 262 | 24850.85 ± 1.5% | not timed | not timed | 18746.61 ± 0.5% | 34.84 ± 0.2% | not timed | not timed | 24873.31 ± 0.5% | | 1.00 | 1.33 | 713.38 |
| imported/leipzig/word-ending-nn | 262 | 609.40 ± 0.1% | not timed | not timed | 603.60 ± 0.5% | 26.98 ± 0.3% | not timed | not timed | 609.95 ± 0.1% | | 1.00 | 1.01 | 22.59 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10450.01 ± 6.3% | not timed | not timed | 3947.26 ± 0.8% | 12.05 ± 2.9% | not timed | not timed | 11362.51 ± 0.7% | | 0.92 | 2.65 | 867.13 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 21383.12 ± 21.4% | not timed | not timed | 17577.76 ± 2.5% | 19.13 ± 0.9% | not timed | not timed | 21488.97 ± 1.8% | | 1.00 | 1.22 | 1117.82 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5424.82 ± 0.3% | not timed | not timed | 791.14 ± 1.2% | 12.19 ± 3.3% | not timed | not timed | 5506.11 ± 0.3% | | 0.99 | 6.86 | 444.92 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 17331.97 ± 1.1% | not timed | not timed | 602.36 ± 0.2% | 12.22 ± 2.4% | not timed | not timed | 17827.91 ± 1.9% | | 0.97 | 28.77 | 1418.11 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 16487.98 ± 1.1% | not timed | not timed | 603.47 ± 0.1% | 10.45 ± 0.9% | not timed | not timed | 16918.80 ± 0.8% | | 0.97 | 27.32 | 1577.70 |
| imported/leipzig/tom-river | 2 | 12865.48 ± 1.4% | not timed | not timed | 13394.46 ± 0.3% | 34.86 ± 4.5% | not timed | not timed | 12918.86 ± 1.5% | | 1.00 | 0.96 | 369.04 |
| imported/leipzig/ing | 78424 | 596.63 ± 0.6% | not timed | not timed | 560.63 ± 0.3% | 30.72 ± 4.6% | not timed | not timed | 596.55 ± 1.2% | | 1.00 | 1.06 | 19.42 |
| imported/leipzig/ing-whitespace | 55248 | 1792.24 ± 0.7% | not timed | not timed | 2156.71 ± 6.9% | 22.49 ± 3.5% | not timed | not timed | 1919.13 ± 1.1% | | 0.93 | 0.83 | 79.70 |
| imported/leipzig/awyer-inn | 209 | 10941.90 ± 0.7% | not timed | not timed | 13795.81 ± 1.6% | 24.43 ± 1.2% | not timed | not timed | 10934.93 ± 0.1% | | 1.00 | 0.79 | 447.88 |
| imported/leipzig/quotes-bounded | 8886 | 2293.02 ± 5.0% | not timed | not timed | 3295.06 ± 7.1% | 41.00 ± 0.7% | not timed | not timed | 2305.77 ± 3.7% | | 0.99 | 0.70 | 55.93 |
| imported/leipzig/non-ascii-alternate | 2 | 40639.92 ± 1.2% | not timed | not timed | 19577.17 ± 0.3% | 57.08 ± 0.5% | not timed | not timed | 40415.77 ± 0.7% | | 1.01 | 2.08 | 711.97 |
| imported/leipzig/math-symbols | 69 | 1823.44 ± 0.4% | not timed | not timed | 605.24 ± 0.3% | 39.42 ± 3.3% | not timed | not timed | 1826.21 ± 0.9% | | 1.00 | 3.01 | 46.26 |
| imported/leipzig/bounded-strings-ending-z | 0 | 610.08 ± 0.1% | not timed | not timed | 603.47 ± 0.3% | 25.66 ± 0.5% | not timed | not timed | 610.31 ± 0.1% | | 1.00 | 1.01 | 23.78 |
| imported/lh3lh3-reb/uri | 17549 | 849.42 ± 0.2% | not timed | not timed | 1137.14 ± 1.7% | 30.93 ± 4.2% | not timed | not timed | 962.90 ± 0.3% | | 0.88 | 0.75 | 27.47 |
| imported/lh3lh3-reb/email | 15057 | 1287.00 ± 0.2% | not timed | not timed | 1132.17 ± 1.5% | 33.52 ± 3.1% | not timed | not timed | 1454.13 ± 1.1% | | 0.89 | 1.14 | 38.40 |
| imported/lh3lh3-reb/date | 668 | 999.01 ± 0.8% | not timed | not timed | 1012.26 ± 1.1% | 54.38 ± 6.8% | not timed | not timed | 1169.32 ± 0.6% | | 0.85 | 0.99 | 18.37 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 758.51 ± 1.0% | not timed | not timed | 443.39 ± 0.3% | 16.73 ± 1.6% | not timed | not timed | 751.82 ± 0.7% | | 1.01 | 1.71 | 45.34 |
| imported/mariomka/email | 92 | 39614.59 ± 1.0% | not timed | not timed | 60328.57 ± 2.2% | 35.86 ± 0.5% | not timed | not timed | 38678.87 ± 0.6% | | 1.02 | 0.66 | 1104.72 |
| imported/mariomka/uri | 5301 | 6249.89 ± 1.2% | not timed | not timed | 7858.88 ± 1.1% | 35.87 ± 7.5% | not timed | not timed | 6651.03 ± 0.4% | | 0.94 | 0.80 | 174.25 |
| imported/mariomka/ip | 5 | 2532.48 ± 3.3% | not timed | not timed | 2332.37 ± 0.1% | 22.96 ± 7.1% | not timed | not timed | 2518.39 ± 3.4% | | 1.01 | 1.09 | 110.30 |
| imported/rsc/no-exponential | 0 | 750.10 ± 1.5% | not timed | not timed | 420.17 ± 3.6% | 24.55 ± 0.2% | not timed | not timed | 808.87 ± 23.7% | | 0.93 | 1.79 | 30.55 |
| imported/rsc/literal | 1 | 2662.74 ± 2.8% | not timed | not timed | 2041.36 ± 0.7% | 232.09 ± 12.2% | not timed | not timed | 2682.93 ± 3.2% | | 0.99 | 1.30 | 11.47 |
| imported/rsc/not-literal | 2 | 885.78 ± 4.0% | not timed | not timed | 849.07 ± 0.6% | 53.90 ± 8.7% | not timed | not timed | 1077.54 ± 17.4% | | 0.82 | 1.04 | 16.43 |
| imported/rsc/match-class | 1 | 2026.94 ± 0.3% | not timed | not timed | 1824.88 ± 1.4% | 67.90 ± 6.7% | not timed | not timed | 1997.88 ± 1.4% | | 1.01 | 1.11 | 29.85 |
| imported/rsc/match-class-in-range | 1 | 2030.13 ± 1.5% | not timed | not timed | 3139.93 ± 0.8% | 69.72 ± 6.9% | not timed | not timed | 1982.69 ± 1.2% | | 1.02 | 0.65 | 29.12 |
| imported/rsc/match-class-unicode | 1 | 549.73 ± 1.2% | not timed | not timed | 520.21 ± 3.3% | 82.90 ± 7.1% | not timed | not timed | 577.14 ± 0.3% | | 0.95 | 1.06 | 6.63 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1300.76 ± 10.8% | not timed | not timed | 1132.97 ± 26.5% | 344.73 ± 7.4% | not timed | not timed | 1511.05 ± 0.5% | | 0.86 | 1.15 | 3.77 |
| imported/rsc/anchored-literal-long-non-match | 0 | 19141.96 ± 11.2% | not timed | not timed | 17015.57 ± 0.3% | 5080.22 ± 15.3% | not timed | not timed | 22558.08 ± 14.5% | | 0.85 | 1.12 | 3.77 |
| imported/rsc/anchored-literal-short-match | 4 | 636.29 ± 19.3% | not timed | not timed | 549.14 ± 2.5% | 109.90 ± 13.8% | not timed | not timed | 777.82 ± 2.5% | | 0.82 | 1.16 | 5.79 |
| imported/rsc/anchored-literal-long-match | 4 | 9572.38 ± 8.6% | not timed | not timed | 8245.85 ± 4.6% | 1673.12 ± 2.3% | not timed | not timed | 11815.81 ± 46.5% | | 0.81 | 1.16 | 5.72 |
| imported/rsc/one-pass-short | 17 | 401.29 ± 1.9% | not timed | not timed | 258.93 ± 0.9% | 37.82 ± 13.9% | not timed | not timed | 512.50 ± 1.4% | | 0.78 | 1.55 | 10.61 |
| imported/rsc/one-pass-short-not | 17 | 302.00 ± 4.4% | not timed | not timed | 270.52 ± 0.5% | 36.99 ± 15.4% | not timed | not timed | 325.49 ± 13.4% | | 0.93 | 1.12 | 8.16 |
| imported/rsc/one-pass-long-prefix | 26 | 439.19 ± 7.3% | not timed | not timed | 322.22 ± 1.5% | 133.76 ± 12.4% | not timed | not timed | 468.01 ± 1.7% | | 0.94 | 1.36 | 3.28 |
| imported/rsc/one-pass-long-prefix-not | 26 | 434.06 ± 10.0% | not timed | not timed | 321.14 ± 3.5% | 85.84 ± 9.7% | not timed | not timed | 468.27 ± 2.0% | | 0.93 | 1.35 | 5.06 |
| imported/rsc/long-needle1 | 31 | 68712.29 ± 0.4% | not timed | not timed | 45862.04 ± 0.4% | 4.12 ± 1.3% | not timed | not timed | 68933.41 ± 0.2% | | 1.00 | 1.50 | 16663.65 |
| imported/rsc/long-needle2 | 31 | 68686.12 ± 0.8% | not timed | not timed | 227.40 ± 0.5% | 4.13 ± 1.0% | not timed | not timed | 68854.42 ± 2.8% | | 1.00 | 302.04 | 16613.43 |
| imported/rsc/easy0-32 | 26 | 1853.25 ± 5.0% | not timed | not timed | 1917.46 ± 2.3% | 158.29 ± 18.0% | not timed | not timed | 1878.22 ± 1.5% | | 0.99 | 0.97 | 11.71 |
| imported/rsc/easy0-1k | 26 | 19703.59 ± 1.3% | not timed | not timed | 20588.24 ± 0.7% | 2623.61 ± 18.6% | not timed | not timed | 21491.90 ± 2.2% | | 0.92 | 0.96 | 7.51 |
| imported/rsc/easy0-32k | 26 | 64933.17 ± 0.4% | not timed | not timed | 44054.71 ± 0.2% | 25862.54 ± 43.7% | not timed | not timed | 65378.15 ± 2.2% | | 0.99 | 1.47 | 2.51 |
| imported/rsc/easy0-1mb | 26 | 72525.44 ± 0.4% | not timed | not timed | 46171.83 ± 0.6% | 67735.23 ± 1.7% | not timed | not timed | 72494.04 ± 0.4% | | 1.00 | 1.57 | 1.07 |
| imported/rsc/easy1-32 | 19 | 796.00 ± 4.9% | not timed | not timed | 765.58 ± 0.9% | 151.44 ± 6.5% | not timed | not timed | 901.57 ± 5.6% | | 0.88 | 1.04 | 5.26 |
| imported/rsc/easy1-1k | 19 | 16497.52 ± 4.9% | not timed | not timed | 15730.21 ± 0.6% | 2621.95 ± 16.4% | not timed | not timed | 18557.30 ± 2.2% | | 0.89 | 1.05 | 6.29 |
| imported/rsc/easy1-32k | 19 | 521625.04 ± 3.7% | not timed | not timed | 492890.47 ± 11.7% | 29199.07 ± 42.5% | not timed | not timed | 583609.55 ± 12.8% | | 0.89 | 1.06 | 17.86 |
| imported/rsc/easy1-1mb | 19 | 16507935.18 ± 7.3% | not timed | not timed | 15765769.15 ± 0.5% | 68500.22 ± 8.8% | not timed | not timed | 18671116.33 ± 2.7% | | 0.88 | 1.05 | 240.99 |
| imported/rsc/medium-32 | 27 | 769.78 ± 0.8% | not timed | not timed | 739.07 ± 0.9% | 82.84 ± 12.8% | not timed | not timed | 858.82 ± 0.9% | | 0.90 | 1.04 | 9.29 |
| imported/rsc/medium-1k | 27 | 13675.29 ± 1.0% | not timed | not timed | 13158.36 ± 8.1% | 82.71 ± 19.2% | not timed | not timed | 15252.38 ± 1.1% | | 0.90 | 1.04 | 165.35 |
| imported/rsc/medium-32k | 27 | 426896.69 ± 8.5% | not timed | not timed | 409515.12 ± 1.8% | 53.53 ± 1.8% | not timed | not timed | 475736.41 ± 1.1% | | 0.90 | 1.04 | 7974.65 |
| imported/rsc/medium-1mb | 27 | 13930211.60 ± 2.9% | not timed | not timed | 13137188.97 ± 1.7% | 53.26 ± 33.0% | not timed | not timed | 15160089.16 ± 0.9% | | 0.92 | 1.06 | 261539.61 |
| imported/rsc/hard-32 | 58 | 440.91 ± 0.3% | not timed | not timed | 389.55 ± 14.6% | 53.32 ± 11.2% | not timed | not timed | 449.95 ± 0.3% | | 0.98 | 1.13 | 8.27 |
| imported/rsc/hard-1k | 27 | 13680.00 ± 1.8% | not timed | not timed | 12991.89 ± 1.5% | 44.97 ± 4.3% | not timed | not timed | 14722.89 ± 0.9% | | 0.93 | 1.05 | 304.20 |
| imported/rsc/hard-32k | 27 | 427389.47 ± 1.3% | not timed | not timed | 406320.17 ± 0.4% | 33.01 ± 0.4% | not timed | not timed | 462316.01 ± 0.4% | | 0.92 | 1.05 | 12948.47 |
| imported/rsc/hard-1mb | 51 | 8072662.32 ± 1.7% | not timed | not timed | 7843532.32 ± 14.5% | 33.17 ± 20.3% | not timed | not timed | 8947815.51 ± 0.7% | | 0.90 | 1.03 | 243407.04 |
| imported/rsc/reallyhard0-32 | 58 | 283.57 ± 9.1% | not timed | not timed | 243.47 ± 1.8% | 53.21 ± 0.4% | not timed | not timed | 285.63 ± 0.5% | | 0.99 | 1.16 | 5.33 |
| imported/rsc/reallyhard0-1k | 27 | 592.90 ± 0.9% | not timed | not timed | 581.37 ± 0.3% | 44.95 ± 25.6% | not timed | not timed | 592.96 ± 0.1% | | 1.00 | 1.02 | 13.19 |
| imported/rsc/reallyhard0-32k | 27 | 609.33 ± 0.8% | not timed | not timed | 603.65 ± 0.2% | 32.96 ± 14.3% | not timed | not timed | 609.32 ± 0.1% | | 1.00 | 1.01 | 18.48 |
| imported/rsc/reallyhard0-1mb | 51 | 609.68 ± 0.3% | not timed | not timed | 603.05 ± 0.6% | 33.13 ± 21.2% | not timed | not timed | 610.23 ± 0.3% | | 1.00 | 1.01 | 18.40 |
| imported/rsc/reallyreallyhard0-32 | 47 | 328.51 ± 3.7% | not timed | not timed | 210.75 ± 0.4% | 66.59 ± 8.6% | not timed | not timed | 340.30 ± 2.5% | | 0.97 | 1.56 | 4.93 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6794.73 ± 2.0% | not timed | not timed | 7769.64 ± 0.3% | 36.87 ± 1.1% | not timed | not timed | 7873.59 ± 0.5% | | 0.86 | 0.87 | 184.31 |
| imported/rsc/reallyreallyhard0-32k | 16 | 50811.26 ± 0.4% | not timed | not timed | 36820.65 ± 1.1% | 26.83 ± 1.1% | not timed | not timed | 52026.20 ± 0.3% | | 0.98 | 1.38 | 1894.13 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 64930.20 ± 0.3% | not timed | not timed | 45448.17 ± 0.5% | 27.19 ± 1.1% | not timed | not timed | 64879.56 ± 0.4% | | 1.00 | 1.43 | 2388.25 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 316.81 ± 11.2% | not timed | not timed | 215.26 ± 0.2% | 65.51 ± 10.5% | not timed | not timed | 328.85 ± 2.1% | | 0.96 | 1.47 | 4.84 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5565.59 ± 1.7% | not timed | not timed | 7532.39 ± 0.5% | 35.32 ± 0.3% | not timed | not timed | 6264.77 ± 1.1% | | 0.89 | 0.74 | 157.59 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 46927.42 ± 0.5% | not timed | not timed | 36600.10 ± 0.5% | 26.47 ± 0.3% | not timed | not timed | 48156.50 ± 0.2% | | 0.97 | 1.28 | 1773.18 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 64811.25 ± 0.2% | not timed | not timed | 45550.31 ± 0.5% | 26.56 ± 0.7% | not timed | not timed | 64994.66 ± 0.6% | | 1.00 | 1.42 | 2439.93 |
| imported/sherlock/name-sherlock | 776 | 47056.26 ± 24.4% | not timed | not timed | 39940.91 ± 1.2% | 12751.82 ± 22.1% | not timed | not timed | 52648.13 ± 1.3% | | 0.89 | 1.18 | 3.69 |
| imported/sherlock/name-holmes | 2766 | 23347.21 ± 6.3% | not timed | not timed | 30356.60 ± 0.4% | 3940.13 ± 5.6% | not timed | not timed | 29811.34 ± 4.3% | | 0.78 | 0.77 | 5.93 |
| imported/sherlock/name-sherlock-holmes | 1365 | 48280.14 ± 18.8% | not timed | not timed | 40219.41 ± 2.1% | 10563.96 ± 29.8% | not timed | not timed | 53060.61 ± 1.5% | | 0.91 | 1.20 | 4.57 |
| imported/sherlock/name-sherlock-casei | 816 | 40573.92 ± 0.2% | not timed | not timed | 11581.92 ± 2.3% | 33.81 ± 1.1% | not timed | not timed | 46981.56 ± 0.3% | | 0.86 | 3.50 | 1199.88 |
| imported/sherlock/name-holmes-casei | 2802 | 16937.53 ± 1.1% | not timed | not timed | 7646.56 ± 4.9% | 44.50 ± 0.9% | not timed | not timed | 23559.16 ± 0.4% | | 0.72 | 2.22 | 380.59 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 28327.22 ± 0.2% | not timed | not timed | 11097.91 ± 0.6% | 33.81 ± 1.9% | not timed | not timed | 37763.85 ± 0.7% | | 0.75 | 2.55 | 837.71 |
| imported/sherlock/name-whitespace | 1461 | 27555.84 ± 1.0% | not timed | not timed | 28026.31 ± 0.8% | 8430.57 ± 17.8% | not timed | not timed | 28072.02 ± 11.0% | | 0.98 | 0.98 | 3.27 |
| imported/sherlock/name-alt1 | 1142 | 29206.35 ± 1.9% | not timed | not timed | 29614.56 ± 30.1% | 5646.94 ± 32.8% | not timed | not timed | 29272.95 ± 1.0% | | 1.00 | 0.99 | 5.17 |
| imported/sherlock/name-alt2 | 3542 | 17921.99 ± 0.3% | not timed | not timed | 10103.15 ± 0.2% | 35.53 ± 4.6% | not timed | not timed | 17914.32 ± 0.3% | | 1.00 | 1.77 | 504.36 |
| imported/sherlock/name-alt3 | 4507 | 11823.80 ± 0.4% | not timed | not timed | 9227.23 ± 0.4% | 11.30 ± 0.5% | not timed | not timed | 11848.72 ± 0.8% | | 1.00 | 1.28 | 1046.22 |
| imported/sherlock/name-alt3-casei | 4593 | 3461.62 ± 0.9% | not timed | not timed | 1305.05 ± 0.5% | 7.44 ± 1.2% | not timed | not timed | 3582.33 ± 3.5% | | 0.97 | 2.65 | 465.29 |
| imported/sherlock/name-alt4 | 3686 | 9737.81 ± 4.0% | not timed | not timed | 8083.79 ± 0.1% | 35.66 ± 33.6% | not timed | not timed | 9946.80 ± 0.3% | | 0.98 | 1.20 | 273.07 |
| imported/sherlock/name-alt4-casei | 4254 | 5206.63 ± 1.6% | not timed | not timed | 4502.95 ± 0.5% | 20.75 ± 1.3% | not timed | not timed | 5463.18 ± 1.8% | | 0.95 | 1.16 | 250.95 |
| imported/sherlock/name-alt5 | 4028 | 14845.36 ± 0.8% | not timed | not timed | 9184.90 ± 0.5% | 24.83 ± 0.9% | not timed | not timed | 14857.00 ± 0.4% | | 1.00 | 1.62 | 597.89 |
| imported/sherlock/name-alt5-casei | 4104 | 6642.08 ± 0.4% | not timed | not timed | 3010.74 ± 30.1% | 15.55 ± 2.1% | not timed | not timed | 6996.90 ± 0.7% | | 0.95 | 2.21 | 427.03 |
| imported/sherlock/no-match-uncommon | 0 | 67796.67 ± 0.9% | not timed | not timed | 57955.01 ± 0.5% | 58359.79 ± 2.0% | not timed | not timed | 67843.39 ± 0.2% | | 1.00 | 1.17 | 1.16 |
| imported/sherlock/no-match-common | 0 | 66214.80 ± 1.0% | not timed | not timed | 57933.96 ± 0.4% | 2143.87 ± 0.4% | not timed | not timed | 66478.49 ± 0.5% | | 1.00 | 1.14 | 30.89 |
| imported/sherlock/no-match-really-common | 0 | 41462.69 ± 0.8% | not timed | not timed | 49874.61 ± 0.9% | 2147.40 ± 0.6% | not timed | not timed | 51828.62 ± 0.2% | | 0.80 | 0.83 | 19.31 |
| imported/sherlock/the-lower | 21654 | 2613.60 ± 2.9% | not timed | not timed | 4597.74 ± 1.4% | 270.80 ± 21.0% | not timed | not timed | 3326.04 ± 1.2% | | 0.79 | 0.57 | 9.65 |
| imported/sherlock/the-upper | 2223 | 18294.53 ± 2.5% | not timed | not timed | 29191.61 ± 0.3% | 3107.60 ± 17.9% | not timed | not timed | 22353.07 ± 1.4% | | 0.82 | 0.63 | 5.89 |
| imported/sherlock/the-casei | 23961 | 2347.05 ± 1.3% | not timed | not timed | 1336.25 ± 1.9% | 41.12 ± 22.0% | not timed | not timed | 2998.37 ± 11.1% | | 0.78 | 1.76 | 57.08 |
| imported/sherlock/everything-greedy | 581881 | 281.83 ± 0.4% | not timed | not timed | 171.83 ± 0.3% | 30.86 ± 20.5% | not timed | not timed | 290.27 ± 0.5% | | 0.97 | 1.64 | 9.13 |
| imported/sherlock/everything-greedy-nl | 594933 | 511.14 ± 0.1% | not timed | not timed | 225.09 ± 0.6% | 34.69 ± 1.3% | not timed | not timed | 510.68 ± 0.2% | | 1.00 | 2.27 | 14.73 |
| imported/sherlock/letters | 447175 | 52.91 ± 17.6% | not timed | not timed | 33.32 ± 0.2% | 5.81 ± 29.2% | not timed | not timed | 66.31 ± 8.7% | | 0.80 | 1.59 | 9.11 |
| imported/sherlock/letters-upper | 14180 | 438.56 ± 3.1% | not timed | not timed | 368.00 ± 3.7% | 31.08 ± 25.2% | not timed | not timed | 449.31 ± 0.4% | | 0.98 | 1.19 | 14.11 |
| imported/sherlock/letters-lower | 432995 | 54.45 ± 5.8% | not timed | not timed | 34.53 ± 0.7% | 7.85 ± 37.1% | not timed | not timed | 67.56 ± 0.6% | | 0.81 | 1.58 | 6.94 |
| imported/sherlock/words | 447639 | 114.64 ± 0.8% | not timed | not timed | 82.06 ± 3.4% | 15.58 ± 5.7% | not timed | not timed | 123.13 ± 6.3% | | 0.93 | 1.40 | 7.36 |
| imported/sherlock/before-holmes | 4073 | 12422.50 ± 9.8% | not timed | not timed | 13249.84 ± 0.3% | 25.73 ± 0.2% | not timed | not timed | 13138.83 ± 0.4% | | 0.95 | 0.94 | 482.81 |
| imported/sherlock/before-after-holmes | 2593 | 12720.84 ± 0.3% | not timed | not timed | 15001.46 ± 0.2% | 25.85 ± 1.3% | not timed | not timed | 12481.50 ± 0.2% | | 1.02 | 0.85 | 492.03 |
| imported/sherlock/holmes-cochar-watson | 150 | 10052.71 ± 0.4% | not timed | not timed | 7669.59 ± 0.3% | 35.17 ± 0.8% | not timed | not timed | 10078.60 ± 0.7% | | 1.00 | 1.31 | 285.87 |
| imported/sherlock/holmes-coword-watson | 14309 | 1274.57 ± 1.3% | not timed | not timed | 1232.88 ± 2.3% | 6.34 ± 0.5% | not timed | not timed | 1271.47 ± 0.1% | | 1.00 | 1.03 | 201.07 |
| imported/sherlock/quotes | 14437 | 1503.86 ± 1.8% | not timed | not timed | 2259.95 ± 2.7% | 37.41 ± 17.5% | not timed | not timed | 1518.26 ± 1.7% | | 0.99 | 0.67 | 40.20 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 34881.16 ± 6.1% | not timed | not timed | 31060.11 ± 4.6% | 40.34 ± 1.1% | not timed | not timed | 35032.60 ± 0.4% | | 1.00 | 1.12 | 864.73 |
| imported/sherlock/word-ending-n | 35297 | 463.88 ± 0.5% | not timed | not timed | 399.27 ± 0.2% | 25.85 ± 24.4% | not timed | not timed | 472.49 ± 0.3% | | 0.98 | 1.16 | 17.94 |
| imported/sherlock/repeated-class-negation | 2130 | 15381.19 ± 0.6% | not timed | not timed | 16456.73 ± 0.9% | 12.29 ± 1.9% | not timed | not timed | 16367.16 ± 0.3% | | 0.94 | 0.93 | 1251.79 |
| imported/sherlock/ing-suffix | 20547 | 567.63 ± 0.6% | not timed | not timed | 507.75 ± 0.6% | 31.00 ± 0.5% | not timed | not timed | 569.48 ± 0.5% | | 1.00 | 1.12 | 18.31 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1638.22 ± 0.9% | not timed | not timed | 2872.00 ± 1.4% | 22.19 ± 26.3% | not timed | not timed | 1732.18 ± 6.4% | | 0.95 | 0.57 | 73.83 |
| opt/accelerate/whole-line | 239963 | 497.25 ± 9.3% | not timed | not timed | 415.29 ± 0.1% | 92.46 ± 17.1% | not timed | not timed | 502.30 ± 0.3% | | 0.99 | 1.20 | 5.38 |
| opt/accelerate/non-dna | 16745 | 445.97 ± 1.1% | not timed | not timed | 435.32 ± 0.6% | 32.30 ± 17.9% | not timed | not timed | 447.24 ± 0.3% | | 1.00 | 1.02 | 13.81 |
| opt/backtrack/words-english | 40536 | 111.01 ± 4.6% | not timed | not timed | 111.27 ± 0.8% | 22.25 ± 8.6% | not timed | not timed | 130.58 ± 6.5% | | 0.85 | 1.00 | 4.99 |
| opt/fixed-length/too-small-ascii | 0 | 1371.73 ± 0.4% | not timed | not timed | 708.89 ± 0.3% | 121.23 ± 3.1% | not timed | not timed | 1371.75 ± 0.3% | | 1.00 | 1.94 | 11.32 |
| opt/fixed-length/too-big-ascii | 0 | 11202.66 ± 1.2% | not timed | not timed | 6317.30 ± 0.3% | 145.83 ± 0.3% | not timed | not timed | 11205.47 ± 0.6% | | 1.00 | 1.77 | 76.82 |
| opt/fixed-length/go33484-1 | 0 | 2154771.67 ± 0.2% | not timed | not timed | 1206486.77 ± 0.2% | 89293.58 ± 3.8% | not timed | not timed | 2152511.24 ± 3.4% | | 1.00 | 1.79 | 24.13 |
| opt/fixed-length/go33484-2 | 0 | 2153639.07 ± 0.4% | not timed | not timed | 1206028.18 ± 0.3% | 30234.11 ± 13.4% | not timed | not timed | 2152261.89 ± 0.2% | | 1.00 | 1.79 | 71.23 |
| opt/fixed-length/go33484-3 | 0 | 215430.98 ± 1.1% | not timed | not timed | 120770.19 ± 0.3% | 936.27 ± 0.9% | not timed | not timed | 215538.99 ± 0.8% | | 1.00 | 1.78 | 230.09 |
| opt/literal-alt/one-pattern | 1 | 603.88 ± 2.8% | not timed | not timed | 569.99 ± 0.5% | 0.38 ± 0.8% | not timed | not timed | 606.41 ± 2.0% | | 1.00 | 1.06 | 1578.46 |
| opt/onepass/fn-predicate | 916 | 370.75 ± 1.4% | not timed | not timed | 399.04 ± 0.4% | 210.54 ± 23.5% | not timed | not timed | 430.61 ± 1.9% | | 0.86 | 0.93 | 1.76 |
| opt/onepass/first-three-words-english | 35128 | 162.36 ± 2.5% | not timed | not timed | 233.80 ± 2.1% | 77.70 ± 13.1% | not timed | not timed | 175.60 ± 2.8% | | 0.92 | 0.69 | 2.09 |
| opt/prefilter/literal-english | 1 | 68183.72 ± 1.1% | not timed | not timed | 46500.82 ± 1.3% | 26630.57 ± 1.0% | not timed | not timed | 68236.45 ± 0.5% | | 1.00 | 1.47 | 2.56 |
| opt/prefilter/literal-casei-english | 1 | 42340.56 ± 0.5% | not timed | not timed | 14286.73 ± 0.5% | 33.92 ± 1.3% | not timed | not timed | 48604.23 ± 0.4% | | 0.87 | 2.96 | 1248.33 |
| opt/prefilter/literal-russian | 1 | 68942.24 ± 0.2% | not timed | not timed | 46438.70 ± 3.0% | 1808.73 ± 0.4% | not timed | not timed | 69037.98 ± 18.2% | | 1.00 | 1.48 | 38.12 |
| opt/prefilter/literal-casei-russian | 1 | 26178.30 ± 0.2% | not timed | not timed | 11039.18 ± 0.2% | 38.10 ± 0.8% | not timed | not timed | 26162.87 ± 0.4% | | 1.00 | 2.37 | 687.18 |
| opt/prefilter/rust-functions | 948 | 14157.87 ± 24.6% | not timed | not timed | 12630.54 ± 0.6% | 1933.58 ± 0.9% | not timed | not timed | 14562.95 ± 1.7% | | 0.97 | 1.12 | 7.32 |
| opt/reverse-anchored/word-end | 1 | 27961868.68 ± 8.2% | not timed | not timed | 26088144.81 ± 0.6% | 56.15 ± 2.0% | not timed | not timed | 34703431.88 ± 0.4% | | 0.81 | 1.07 | 498007.87 |
| opt/reverse-inner/holmes | 2593 | 12740.60 ± 19.8% | not timed | not timed | 14993.90 ± 0.1% | 25.55 ± 0.2% | not timed | not timed | 12474.03 ± 0.2% | | 1.02 | 0.85 | 498.73 |
| opt/reverse-inner/email | 47 | 83061.83 ± 0.8% | not timed | not timed | 92781.38 ± 0.3% | 35.25 ± 0.4% | not timed | not timed | 82620.68 ± 1.4% | | 1.01 | 0.90 | 2356.59 |
| opt/reverse-inner/factored-prefix | 3542 | 598.83 ± 0.1% | not timed | not timed | 585.69 ± 0.6% | 13.83 ± 29.6% | not timed | not timed | 599.53 ± 0.1% | | 1.00 | 1.02 | 43.31 |
| opt/reverse-inner/no-quadratic-backward | 0 | 23073.74 ± 0.2% | not timed | not timed | 605.42 ± 0.4% | 84.87 ± 0.9% | not timed | not timed | 23272.61 ± 0.8% | | 0.99 | 38.11 | 271.88 |
| opt/reverse-inner/no-quadratic-forward | 0 | 707.33 ± 2.2% | not timed | not timed | 278.95 ± 0.2% | 26.80 ± 2.0% | not timed | not timed | 710.03 ± 2.1% | | 1.00 | 2.54 | 26.39 |
| opt/reverse-suffix/holmes | 4073 | 12437.67 ± 0.2% | not timed | not timed | 13255.94 ± 7.6% | 25.20 ± 0.6% | not timed | not timed | 13137.47 ± 1.2% | | 0.95 | 0.94 | 493.52 |
| opt/reverse-suffix/no-quadratic | 0 | 23072.95 ± 0.2% | not timed | not timed | 604.49 ± 1.0% | 84.71 ± 0.7% | not timed | not timed | 23254.97 ± 16.2% | | 0.99 | 38.17 | 272.38 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 165.93 ± 3.1% | not timed | not timed | 182.84 ± 1.4% | 16.36 ± 14.5% | not timed | not timed | 178.35 ± 1.7% | | 0.93 | 0.91 | 10.14 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 167.17 ± 9.3% | not timed | not timed | 182.60 ± 3.0% | 17.46 ± 18.4% | not timed | not timed | 175.84 ± 11.8% | | 0.95 | 0.92 | 9.58 |
| reported/i1095-word-repetition/unicode-search | 512 | 144.85 ± 30.4% | not timed | not timed | 0.48 ± 0.4% | 119.89 ± 7.1% | not timed | not timed | 148.05 ± 30.3% | | 0.98 | 298.88 | 1.21 |
| reported/i1095-word-repetition/ascii-search | 256 | 301.90 ± 0.8% | not timed | not timed | 284.65 ± 0.5% | 109.19 ± 0.8% | not timed | not timed | 302.32 ± 0.5% | | 1.00 | 1.06 | 2.76 |
| reported/i13-subset-regex/original-ascii | 4094 | 10505.02 ± 1.3% | not timed | not timed | 3939.15 ± 0.7% | 11.29 ± 1.1% | not timed | not timed | 11379.14 ± 0.9% | | 0.92 | 2.67 | 930.39 |
| reported/i13-subset-regex/original-unicode | 4094 | 10504.26 ± 0.5% | not timed | not timed | 210.00 ± 1.2% | 11.27 ± 1.5% | not timed | not timed | 11295.38 ± 1.0% | | 0.93 | 50.02 | 932.03 |
| reported/i13-subset-regex/big-ascii | 1955 | 10064.90 ± 0.5% | not timed | not timed | 53.84 ± 2.6% | 10.01 ± 1.3% | not timed | not timed | 10704.86 ± 0.4% | | 0.94 | 186.92 | 1005.78 |
| reported/i13-subset-regex/big-unicode | 1955 | 10047.57 ± 1.6% | not timed | not timed | 9.54 ± 56.0% | 10.01 ± 1.1% | not timed | not timed | 10690.29 ± 0.8% | | 0.94 | 1053.04 | 1004.23 |
| reported/i13-subset-regex/huge-ascii | 55 | 9500.16 ± 2.4% | not timed | not timed | 9.00 ± 0.8% | 8.83 ± 1.3% | not timed | not timed | 9921.83 ± 1.1% | | 0.96 | 1055.40 | 1075.56 |
| reported/i13-subset-regex/huge-unicode | 55 | 9402.51 ± 1.7% | not timed | not timed | 8.89 ± 0.4% | 9.04 ± 1.6% | not timed | not timed | 9845.91 ± 0.9% | | 0.95 | 1057.32 | 1040.33 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.31 ± 1.2% | not timed | not timed | 9.02 ± 0.7% | 9.00 ± 1.3% | not timed | not timed | 7.29 ± 1.5% | | 1.00 | 0.81 | 0.81 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.31 ± 0.1% | not timed | not timed | 8.70 ± 1.0% | 9.06 ± 0.9% | not timed | not timed | 7.30 ± 0.7% | | 1.00 | 0.84 | 0.81 |
| reported/i787-keywords/ascii | 5674 | 543.37 ± 0.5% | not timed | not timed | 169.63 ± 1.4% | 6.77 ± 18.5% | not timed | not timed | 557.83 ± 0.9% | | 0.97 | 3.20 | 80.21 |
| reported/i787-keywords/opt-ascii | 5674 | 538.92 ± 0.8% | not timed | not timed | 272.25 ± 0.5% | 11.72 ± 0.8% | not timed | not timed | 556.53 ± 1.0% | | 0.97 | 1.98 | 46.00 |
| slow/quadratic-regex-1x | 100 | 7.81 ± 0.1% | not timed | not timed | 6.01 ± 0.4% | 0.05 ± 0.4% | not timed | not timed | 7.90 ± 0.7% | | 0.99 | 1.30 | 149.96 |
| slow/quadratic-regex-2x | 199 | 3.62 ± 1.1% | not timed | not timed | 3.05 ± 0.2% | 0.01 ± 0.3% | not timed | not timed | 3.63 ± 0.3% | | 1.00 | 1.18 | 270.91 |
| slow/quadratic-haystack-1x | 100 | 27.05 ± 8.5% | not timed | not timed | 12.17 ± 12.6% | 1.06 ± 18.5% | not timed | not timed | 28.20 ± 1.2% | | 0.96 | 2.22 | 25.52 |
| slow/quadratic-haystack-2x | 200 | 24.45 ± 3.3% | not timed | not timed | 6.12 ± 0.2% | 0.57 ± 5.8% | not timed | not timed | 25.33 ± 0.5% | | 0.97 | 3.99 | 42.85 |
| unicode/codepoints/any-one | 1112064 | 295.29 ± 18.0% | not timed | not timed | 240.54 ± 1.0% | 21.45 ± 32.9% | not timed | not timed | 323.19 ± 0.4% | | 0.91 | 1.23 | 13.76 |
| unicode/codepoints/any-all | 4382592 | 286.23 ± 0.2% | not timed | not timed | 257.98 ± 1.8% | 124.68 ± 9.9% | not timed | not timed | 286.38 ± 3.0% | | 1.00 | 1.11 | 2.30 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.96 ± 1.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 609.78 ± 0.4% | not timed | not timed | 603.97 ± 0.1% | 153.72 ± 1.3% | not timed | not timed | 610.50 ± 0.2% | | 1.00 | 1.01 | 3.97 |
| unicode/overlapping-words/ascii | 6156 | 36.87 ± 3.6% | not timed | not timed | 43.33 ± 0.5% | 4.37 ± 20.8% | not timed | not timed | 39.49 ± 5.5% | | 0.93 | 0.85 | 8.43 |
| unicode/overlapping-words/english | 6156 | 17.31 ± 0.4% | not timed | not timed | 2.99 ± 0.6% | 2.97 ± 0.6% | not timed | not timed | 14.95 ± 0.3% | | 1.16 | 5.79 | 5.84 |
| unicode/overlapping-words/russian | 5710 | 8.32 ± 13.0% | not timed | not timed | 2.99 ± 0.3% | 7.38 ± 10.5% | not timed | not timed | 7.14 ± 4.4% | | 1.17 | 2.78 | 1.13 |
| unicode/word/boundary-any-english | 450561 | 122.34 ± 1.3% | not timed | not timed | 85.04 ± 0.5% | 13.34 ± 17.0% | not timed | not timed | 134.16 ± 2.0% | | 0.91 | 1.44 | 9.17 |
| unicode/word/boundary-long-english | 3466 | 612.10 ± 0.1% | not timed | not timed | 593.35 ± 0.3% | 35.20 ± 1.3% | not timed | not timed | 612.48 ± 0.4% | | 1.00 | 1.03 | 17.39 |
| unicode/word/around-holmes-english | 27 | 62946.56 ± 0.4% | not timed | not timed | 45029.45 ± 0.5% | 23.89 ± 0.6% | not timed | not timed | 63295.22 ± 1.2% | | 0.99 | 1.40 | 2634.32 |
| wild/bibleref/long | 874 | 569.05 ± 0.2% | not timed | not timed | 573.73 ± 0.4% | 7.49 ± 1.2% | not timed | not timed | 571.70 ± 0.9% | | 1.00 | 0.99 | 75.97 |
| wild/bibleref/short | 30 | 23.50 ± 5.9% | not timed | not timed | 31.05 ± 20.3% | 17.17 ± 18.2% | not timed | not timed | 24.61 ± 23.0% | | 0.95 | 0.76 | 1.37 |
| wild/bibleref/line | 874 | 492.36 ± 1.3% | not timed | not timed | 269.58 ± 0.3% | 10.03 ± 8.2% | not timed | not timed | 498.49 ± 1.7% | | 0.99 | 1.83 | 49.08 |
| wild/caddy/caddy | 6 | 385.65 ± 6.2% | not timed | not timed | 294.01 ± 0.6% | 76.49 ± 12.9% | not timed | not timed | 450.56 ± 0.4% | | 0.86 | 1.31 | 5.04 |
| wild/dot-star-capture/rust-src-tools | 6 | 1451.45 ± 41.5% | not timed | not timed | 404.99 ± 1.4% | 15.88 ± 4.3% | not timed | not timed | 1457.16 ± 0.3% | | 1.00 | 3.58 | 91.39 |
| wild/ruff/noqa | 84 | 500.71 ± 0.3% | not timed | not timed | 499.87 ± 0.7% | 21.34 ± 4.7% | not timed | not timed | 502.87 ± 5.6% | | 1.00 | 1.00 | 23.47 |
| wild/ruff/unnecessary-coding-comment | 16 | 1083.10 ± 0.6% | not timed | not timed | 725.89 ± 0.4% | 142.14 ± 13.8% | not timed | not timed | 1084.86 ± 0.7% | | 1.00 | 1.49 | 7.62 |
| wild/ruff/string-quote-prefix | 2972 | 1562.32 ± 0.7% | not timed | not timed | 460.23 ± 0.4% | 322.17 ± 30.0% | not timed | not timed | 1578.68 ± 1.6% | | 0.99 | 3.39 | 4.85 |
| wild/ruff/space-around-operator | 1224378 | 211.57 ± 1.6% | not timed | not timed | 226.68 ± 0.1% | 19.17 ± 2.2% | not timed | not timed | 232.79 ± 1.5% | | 0.91 | 0.93 | 11.03 |
| wild/ruff/shebang | 282 | 1065.54 ± 13.7% | not timed | not timed | 388.71 ± 0.2% | 109.77 ± 12.9% | not timed | not timed | 1112.28 ± 8.4% | | 0.96 | 2.74 | 9.71 |
| wild/rustsec-cargo-audit/original-unix | 471 | 22842.06 ± 1.0% | not timed | not timed | 23542.32 ± 0.6% | 8823.23 ± 2.7% | not timed | not timed | 22057.36 ± 1.4% | | 1.04 | 0.97 | 2.59 |
| wild/rustsec-cargo-audit/original-windows | 462 | 20825.61 ± 27.9% | not timed | not timed | 22497.44 ± 0.5% | 8409.49 ± 8.6% | not timed | not timed | 21633.76 ± 8.2% | | 0.96 | 0.93 | 2.48 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 21671.55 ± 1.4% | not timed | not timed | 23507.69 ± 0.1% | 8511.39 ± 3.7% | not timed | not timed | 22123.39 ± 1.0% | | 0.98 | 0.92 | 2.55 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 18297.33 ± 4.9% | not timed | not timed | 22873.38 ± 1.6% | 8645.70 ± 22.7% | not timed | not timed | 18118.47 ± 0.6% | | 1.01 | 0.80 | 2.12 |
| wild/url/search | 234965 | 440.63 ± 1.4% | not timed | not timed | 61.85 ± 2.2% | 2.46 ± 0.4% | not timed | not timed | 452.25 ± 1.5% | | 0.97 | 7.12 | 179.04 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 2.0% | not timed | not timed | 0.01 ± 4.4% | 0.01 ± 22.2% | not timed | not timed | 0.03 ± 2.0% | | 1.00 | 2.55 | 3.99 |
| dictionary/compile/english-15 | 1 | 0.34 ± 20.7% | not timed | not timed | 0.10 ± 0.9% | 0.12 ± 8.7% | not timed | not timed | 0.34 ± 0.6% | | 1.00 | 3.57 | 2.91 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.26 ± 21.9% | not timed | not timed | 0.02 ± 23.5% | 35.77 ± 15.7% | not timed | not timed | 0.26 ± 1.7% | | 1.00 | 11.43 | 0.0073 |
| reported/i1095-word-repetition/ascii-compile | 1 | 43.13 ± 1.5% | not timed | not timed | 17.10 ± 0.4% | 64.07 ± 21.8% | not timed | not timed | 43.33 ± 1.9% | | 1.00 | 2.52 | 0.67 |
| reported/i787-keywords/compile | 1 | 38.51 ± 24.1% | not timed | not timed | 2.37 ± 1.6% | 19.20 ± 8.0% | not timed | not timed | 38.30 ± 14.9% | | 1.01 | 16.22 | 2.01 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 349.24 ± 12.4% | not timed | not timed | 152.93 ± 11.4% | 592.46 ± 26.7% | not timed | not timed | 341.74 ± 8.7% | | 1.02 | 2.28 | 0.59 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 50.45 ± 2.6% | not timed | not timed | 5.62 ± 8.9% | 47.78 ± 20.4% | not timed | not timed | 51.50 ± 3.0% | | 0.98 | 8.98 | 1.06 |
| unicode/compile/one-letter | 53 | 6.74 ± 12.5% | not timed | not timed | 5.74 ± 0.8% | 65.83 ± 3.9% | not timed | not timed | 6.97 ± 19.7% | | 0.97 | 1.17 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.14 ± 12.8% | not timed | not timed | 0.12 ± 1.3% | 64.26 ± 6.2% | not timed | not timed | 1.17 ± 14.0% | | 0.98 | 9.16 | 0.0178 |
| unicode/compile/fifty-letters-ascii | 1 | 183.34 ± 18.9% | not timed | not timed | 69.94 ± 0.6% | 211.86 ± 7.3% | not timed | not timed | 192.65 ± 6.9% | | 0.95 | 2.62 | 0.87 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 405.42 ± 4.4% | not timed | not timed | 50.91 ± 0.4% | 726.48 ± 14.3% | not timed | not timed | 406.64 ± 2.4% | | 1.00 | 7.96 | 0.56 |
| unicode/compile/match-every-line-ascii | 4 | 621.87 ± 7.7% | not timed | not timed | 167.66 ± 0.6% | 749.00 ± 13.5% | not timed | not timed | 621.09 ± 4.9% | | 1.00 | 3.71 | 0.83 |
| unicode/compile/negated-class-matches-codepoint | 1 | 337.98 ± 5.3% | not timed | not timed | 55.28 ± 1.2% | 1403.78 ± 19.9% | not timed | not timed | 331.80 ± 14.6% | | 1.02 | 6.11 | 0.24 |
| wild/bibleref/compile | 3 | 6.12 ± 3.3% | not timed | not timed | 2.45 ± 0.7% | 33.87 ± 5.8% | not timed | not timed | 6.20 ± 2.8% | | 0.99 | 2.50 | 0.18 |
| wild/url/compile | 1 | 0.64 ± 15.8% | not timed | not timed | 0.20 ± 1.2% | 0.47 ± 22.4% | not timed | not timed | 0.65 ± 2.0% | | 0.99 | 3.15 | 1.36 |

