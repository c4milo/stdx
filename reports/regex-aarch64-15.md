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
| literal: a word | 217 | 18827.35 ± 3.9% | 10601.29 ± 1.3% | 33.94 ± 0.4% | 17932.76 ± 2.9% | 9092.95 ± 6.1% | 17.59 ± 0.9% | 85.86 ± 0.1% | 19079.83 ± 2.4% | 1.78 | 0.99 | 1.05 | 2.07 |
| literal: a word that is not there | 0 | 21483.86 ± 4.0% | 9743.87 ± 0.8% | 34.11 ± 0.1% | 19546.88 ± 1.2% | 29006.31 ± 1.9% | 17.38 ± 0.1% | 82.06 ± 0.4% | 21253.35 ± 2.9% | 2.20 | 1.01 | 1.10 | 0.74 |
| literal: one of four words | 661 | 6439.69 ± 0.6% | 1774.51 ± 0.3% | 16.85 ± 0.5% | 3942.42 ± 0.2% | 21.89 ± 0.1% | 5.48 ± 0.2% | 6.79 ± 0.4% | 6435.93 ± 0.4% | 3.63 | 1.00 | 1.63 | 294.16 |
| literal: a word in any case | 217 | 14192.01 ± 0.9% | 1902.85 ± 0.2% | 24.29 ± 0.2% | 3971.15 ± 0.2% | 37.99 ± 0.9% | refused | differs | 14228.11 ± 0.6% | 7.46 | 1.00 | 3.57 | 373.56 |
| literal: an href attribute | 33 | 15672.40 ± 1.3% | 610.17 ± 0.4% | 31.18 ± 0.4% | 17132.59 ± 2.0% | 2252.28 ± 0.5% | 13.41 ± 0.1% | 75.34 ± 0.8% | 15717.29 ± 0.7% | 25.69 | 1.00 | 0.91 | 6.96 |
| literal: a word, second text | 123 | 19774.06 ± 2.5% | 4526.17 ± 0.2% | 33.44 ± 0.2% | 18264.66 ± 0.7% | 7522.09 ± 4.5% | 20.33 ± 0.4% | 69.56 ± 0.3% | 19568.85 ± 1.9% | 4.37 | 1.01 | 1.08 | 2.63 |
| class: two capitalized words | 1331 | 1150.46 ± 0.8% | 601.58 ± 0.4% | 31.28 ± 0.3% | 585.32 ± 0.1% | 40.66 ± 0.2% | 14.91 ± 0.2% | 68.48 ± 0.2% | 1148.62 ± 0.1% | 1.91 | 1.00 | 1.97 | 28.29 |
| class: a word that ends in ing | 3399 | 575.53 ± 0.4% | 574.81 ± 0.5% | 20.90 ± 0.2% | 547.45 ± 0.1% | 29.60 ± 1.7% | 8.27 ± 0.2% | 18.25 ± 0.6% | 575.70 ± 0.7% | 1.00 | 1.00 | 1.05 | 19.45 |
| class: a word in capitals | 2332 | 1530.72 ± 0.5% | 607.23 ± 0.4% | 33.39 ± 0.1% | 572.41 ± 0.1% | 43.46 ± 16.0% | 17.32 ± 0.3% | 82.98 ± 0.2% | 1528.11 ± 0.2% | 2.52 | 1.00 | 2.67 | 35.22 |
| class: a number | 8288 | 2587.10 ± 0.3% | 846.46 ± 0.1% | 33.00 ± 0.1% | 1723.58 ± 0.1% | 43.02 ± 17.1% | 0.56 ± 0.1% | 56.89 ± 0.3% | 2596.21 ± 0.5% | 3.06 | 1.00 | 1.50 | 60.13 |
| class: two capitalized words, second text | 5359 | 522.85 ± 0.2% | 527.97 ± 0.2% | 27.87 ± 0.1% | 484.28 ± 0.1% | 35.37 ± 6.6% | 17.30 ± 0.3% | 63.73 ± 0.1% | 521.21 ± 0.4% | 0.99 | 1.00 | 1.08 | 14.78 |
| other: a word between two words | 6104 | 770.90 ± 0.1% | 601.07 ± 0.1% | 28.15 ± 0.1% | 736.94 ± 0.3% | 108.77 ± 14.6% | 11.31 ± 0.2% | 69.40 ± 0.4% | 785.80 ± 0.3% | 1.28 | 0.98 | 1.05 | 7.09 |
| other: a number before a unit, second text | 1481 | 6154.05 ± 1.1% | 1132.41 ± 0.2% | 31.67 ± 0.3% | 5655.41 ± 0.3% | 40.76 ± 0.2% | 18.39 ± 0.1% | 66.99 ± 0.2% | 6131.67 ± 0.6% | 5.43 | 1.00 | 1.09 | 150.97 |
| other: a heading's start tag | 110 | 14093.78 ± 1.4% | 743.14 ± 0.3% | 32.79 ± 0.1% | 1711.31 ± 0.5% | 1576.79 ± 6.8% | 16.42 ± 0.3% | 88.35 ± 0.2% | 14108.54 ± 0.9% | 18.97 | 1.00 | 8.24 | 8.94 |
| other: a whole word | 217 | 15931.49 ± 5.4% | 601.03 ± 0.7% | 34.54 ± 0.7% | 14403.52 ± 1.8% | 49.36 ± 0.3% | 13.32 ± 0.1% | 55.85 ± 0.2% | 15969.41 ± 3.3% | 26.51 | 1.00 | 1.11 | 322.75 |
| other: a line's first word, second text | 3716 | 2595.06 ± 0.6% | 591.68 ± 0.1% | 36.61 ± 0.5% | 1710.47 ± 0.4% | 62.00 ± 4.8% | refused | refused | 2607.95 ± 0.9% | 4.39 | 1.00 | 1.52 | 41.86 |
| other: fourteen octets before an x | 87 | 21602.64 ± 2.0% | 233.49 ± 1.0% | 7.86 ± 0.1% | 4002.99 ± 4.1% | 10.65 ± 0.1% | differs | 17.70 ± 0.1% | 21135.46 ± 6.5% | 92.52 | 1.02 | 5.40 | 2027.76 |
| other: a Greek word | 21815 | 527.92 ± 0.5% | 424.07 ± 0.2% | 42.12 ± 0.1% | 290.01 ± 0.2% | 43.62 ± 9.6% | differs | refused | 529.69 ± 0.7% | 1.24 | 1.00 | 1.82 | 12.10 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.58 ± 0.2% | 29.59 ± 0.2% | 1.03 ± 0.1% | 19.80 ± 0.2% | 2.77 ± 10.8% | differs | 4.01 ± 0.7% | 29.59 ± 0.5% | 1.00 | 1.00 | 1.49 | 10.69 |
| a UUID | 32895 | 24.81 ± 0.3% | 24.66 ± 0.1% | 0.85 ± 0.1% | 15.15 ± 0.1% | 3.10 ± 0.5% | 0.75 ± 0.4% | 3.61 ± 0.3% | 24.66 ± 0.1% | 1.01 | 1.01 | 1.64 | 8.00 |
| an IPv4 address | 33176 | 39.15 ± 0.1% | 39.05 ± 0.2% | 2.36 ± 0.2% | 29.42 ± 0.8% | 6.66 ± 0.3% | differs | 4.16 ± 0.2% | 39.11 ± 0.2% | 1.00 | 1.00 | 1.33 | 5.88 |
| a date and time | 32954 | 34.07 ± 0.1% | 34.29 ± 0.1% | 1.67 ± 0.2% | 21.53 ± 0.1% | 7.02 ± 0.2% | 1.30 ± 0.1% | 7.12 ± 0.2% | 34.12 ± 0.3% | 0.99 | 1.00 | 1.58 | 4.85 |
| a field path | 32606 | 32.94 ± 0.3% | 32.93 ± 0.2% | 1.16 ± 0.1% | 23.28 ± 0.6% | 3.53 ± 0.5% | differs | 2.91 ± 0.4% | 32.97 ± 0.3% | 1.00 | 1.00 | 1.42 | 9.33 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.22 ± 0.4% | 11.29 ± 0.5% | 11.34 ± 0.5% | 12.08 ± 0.1% | 4.94 ± 1.8% | 0.98 ± 0.8% | none | 11.26 ± 1.6% | 0.99 | 1.00 | 0.93 | 2.27 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 275.11 ± 0.2% | 275.16 ± 0.3% | 329.11 ± 0.2% | 87.39 ± 0.2% | 219.55 ± 2.5% | 515.65 ± 0.1% | 3757.26 ± 2.3% | 275.15 ± 0.2% | 1.00 | 1.00 | 3.15 | 1.25 |
| a UUID | 62 | 191.05 ± 0.4% | 191.09 ± 0.5% | 216.89 ± 0.4% | 46.18 ± 1.0% | 98.87 ± 2.9% | 196.44 ± 1.2% | 4509.58 ± 0.8% | 191.11 ± 0.2% | 1.00 | 1.00 | 4.14 | 1.93 |
| an IPv4 address | 29 | 434.92 ± 0.4% | 435.08 ± 0.2% | 584.14 ± 0.5% | 77.14 ± 0.8% | 129.64 ± 2.2% | 309.83 ± 0.7% | 7682.71 ± 0.3% | 434.99 ± 0.3% | 1.00 | 1.00 | 5.64 | 3.35 |
| a date and time | 56 | 291.29 ± 0.4% | 291.49 ± 0.3% | 351.91 ± 0.3% | 72.95 ± 1.1% | 136.23 ± 4.9% | 340.32 ± 1.3% | 4975.40 ± 0.3% | 291.29 ± 0.2% | 1.00 | 1.00 | 3.99 | 2.14 |
| a field path | 39 | 298.44 ± 0.7% | 297.55 ± 0.4% | 363.25 ± 0.6% | 79.89 ± 1.3% | 203.80 ± 1.8% | 510.65 ± 1.9% | 4855.80 ± 0.6% | 298.71 ± 0.5% | 1.00 | 1.00 | 3.74 | 1.46 |
| literal: a word | 7 | 602.22 ± 0.4% | 646.93 ± 0.4% | 1054.59 ± 0.7% | 498.90 ± 0.3% | 630.48 ± 1.6% | 958.12 ± 0.6% | 30987.09 ± 0.3% | 602.26 ± 0.2% | 0.93 | 1.00 | 1.21 | 0.96 |
| literal: a word that is not there | 8 | 571.19 ± 0.3% | 616.96 ± 0.3% | 982.44 ± 0.1% | 451.81 ± 0.7% | 602.55 ± 1.6% | 912.97 ± 0.5% | 29310.07 ± 0.1% | 571.32 ± 0.4% | 0.93 | 1.00 | 1.26 | 0.95 |
| literal: one of four words | 26 | 243.17 ± 0.3% | 365.50 ± 0.4% | 469.44 ± 0.4% | 50.31 ± 1.0% | 241.87 ± 1.8% | 365.67 ± 0.2% | 15709.70 ± 0.1% | 243.30 ± 0.5% | 0.67 | 1.00 | 4.83 | 1.01 |
| literal: a word in any case | 11 | 454.25 ± 0.1% | 487.01 ± 0.3% | 682.15 ± 0.1% | 15.85 ± 0.3% | 652.99 ± 3.0% | refused | 23677.57 ± 0.3% | 453.99 ± 0.2% | 0.93 | 1.00 | 28.66 | 0.70 |
| literal: an href attribute | 12 | 315.76 ± 0.2% | 326.85 ± 0.4% | 404.23 ± 0.4% | 9.90 ± 31.6% | 499.56 ± 1.4% | 775.70 ± 3.2% | 22064.81 ± 0.2% | 315.52 ± 0.5% | 0.97 | 1.00 | 31.89 | 0.63 |
| literal: a word, second text | 10 | 519.49 ± 0.2% | 568.53 ± 0.3% | 866.78 ± 0.4% | 419.55 ± 0.4% | 532.89 ± 2.6% | 832.55 ± 0.2% | 27441.50 ± 0.2% | 519.10 ± 0.7% | 0.91 | 1.00 | 1.24 | 0.97 |
| class: two capitalized words | 23 | 457.39 ± 0.4% | 479.89 ± 0.4% | 672.39 ± 0.7% | 99.20 ± 0.7% | 502.08 ± 1.3% | 790.48 ± 0.9% | 6376.81 ± 0.1% | 456.46 ± 0.5% | 0.95 | 1.00 | 4.61 | 0.91 |
| class: a word that ends in ing | 9 | 576.35 ± 0.4% | 637.84 ± 0.3% | 1025.17 ± 0.1% | 133.78 ± 0.6% | 760.47 ± 1.9% | 1126.56 ± 0.7% | 15933.49 ± 0.1% | 576.68 ± 0.3% | 0.90 | 1.00 | 4.31 | 0.76 |
| class: a word in capitals | 16 | 553.23 ± 0.2% | 586.30 ± 0.1% | 895.03 ± 0.3% | 137.31 ± 1.8% | 753.26 ± 1.1% | 1048.17 ± 1.7% | 8384.14 ± 0.1% | 552.53 ± 0.4% | 0.94 | 1.00 | 4.03 | 0.73 |
| class: a number | 6 | 706.45 ± 0.4% | 762.28 ± 0.3% | 1363.99 ± 0.1% | 42.54 ± 0.6% | 1397.53 ± 1.3% | 2008.92 ± 1.0% | 22885.43 ± 0.1% | 706.13 ± 0.2% | 0.93 | 1.00 | 16.61 | 0.51 |
| class: two capitalized words, second text | 23 | 456.82 ± 0.3% | 480.87 ± 0.3% | 672.76 ± 0.3% | 100.43 ± 1.1% | 500.75 ± 6.1% | 777.59 ± 0.8% | 6373.39 ± 0.1% | 456.99 ± 0.3% | 0.95 | 1.00 | 4.55 | 0.91 |
| other: a word between two words | 13 | 512.56 ± 0.1% | 532.88 ± 0.5% | 779.13 ± 0.1% | 134.19 ± 0.5% | 502.94 ± 1.6% | 839.48 ± 0.6% | 14796.89 ± 0.1% | 512.27 ± 0.5% | 0.96 | 1.00 | 3.82 | 1.02 |
| other: a number before a unit, second text | 15 | 465.63 ± 0.5% | 511.15 ± 0.7% | 733.00 ± 0.3% | 39.69 ± 0.6% | 634.32 ± 2.1% | 932.70 ± 1.4% | 15437.44 ± 0.1% | 465.32 ± 0.4% | 0.91 | 1.00 | 11.73 | 0.73 |
| other: a heading's start tag | 13 | 336.75 ± 0.3% | 341.98 ± 0.4% | 430.29 ± 0.3% | 9.76 ± 43.0% | 625.99 ± 1.5% | 893.31 ± 0.3% | 18463.75 ± 0.1% | 336.94 ± 0.3% | 0.98 | 1.00 | 34.50 | 0.54 |
| other: a whole word | 11 | 538.34 ± 0.4% | 576.33 ± 0.4% | 874.96 ± 0.2% | 121.50 ± 1.2% | 565.85 ± 2.0% | 848.29 ± 0.6% | 26907.02 ± 0.2% | 539.24 ± 0.2% | 0.93 | 1.00 | 4.43 | 0.95 |
| other: a line's first word, second text | 17 | 537.44 ± 0.4% | 574.02 ± 0.6% | 873.29 ± 1.0% | 129.85 ± 0.2% | 710.93 ± 0.9% | refused | refused | 539.00 ± 0.6% | 0.94 | 1.00 | 4.14 | 0.76 |
| other: fourteen octets before an x | 16 | 105.70 ± 0.1% | 152.27 ± 0.3% | 168.78 ± 0.5% | 7.95 ± 3.4% | 454.96 ± 1.4% | 446.44 ± 0.9% | 12971.67 ± 0.3% | 105.77 ± 0.9% | 0.69 | 1.00 | 13.29 | 0.23 |
| other: a Greek word | 8 | 531.15 ± 0.6% | 672.34 ± 0.5% | 1116.36 ± 0.1% | 11.00 ± 38.7% | 1370.68 ± 1.0% | 1894.27 ± 2.6% | refused | 530.58 ± 0.3% | 0.79 | 1.00 | 48.31 | 0.39 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17303.40 ± 1.3% | not timed | not timed | 16045.01 ± 0.4% | 2098.03 ± 26.0% | not timed | not timed | 17200.89 ± 1.3% | | 1.01 | 1.08 | 8.25 |
| 01-literal/sherlock-casei-en | 522 | 11830.71 ± 3.4% | not timed | not timed | 3590.12 ± 0.2% | 32.55 ± 10.8% | not timed | not timed | 11845.53 ± 1.2% | | 1.00 | 3.30 | 363.42 |
| 01-literal/sherlock-ru | 724 | 17873.75 ± 1.2% | not timed | not timed | 17340.58 ± 1.1% | 1370.84 ± 8.7% | not timed | not timed | 17983.18 ± 0.5% | | 0.99 | 1.03 | 13.04 |
| 01-literal/sherlock-casei-ru | 746 | 6156.98 ± 4.8% | not timed | not timed | 3330.58 ± 1.3% | 31.65 ± 1.5% | not timed | not timed | 6167.17 ± 1.2% | | 1.00 | 1.85 | 194.51 |
| 01-literal/sherlock-zh | 30 | 18183.12 ± 2.2% | not timed | not timed | 18605.67 ± 1.3% | 2973.20 ± 17.0% | not timed | not timed | 18176.17 ± 1.1% | | 1.00 | 0.98 | 6.12 |
| 02-literal-alternate/sherlock-en | 714 | 6133.59 ± 1.3% | not timed | not timed | 3929.83 ± 0.3% | 16.58 ± 0.1% | not timed | not timed | 6152.35 ± 1.6% | | 1.00 | 1.56 | 369.87 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1974.93 ± 1.2% | not timed | not timed | 697.88 ± 0.3% | 11.05 ± 0.1% | not timed | not timed | 1982.06 ± 0.9% | | 1.00 | 2.83 | 178.80 |
| 02-literal-alternate/sherlock-ru | 899 | 5559.54 ± 0.4% | not timed | not timed | 3249.95 ± 0.2% | 22.64 ± 3.8% | not timed | not timed | 5567.40 ± 0.1% | | 1.00 | 1.71 | 245.55 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2054.43 ± 0.5% | not timed | not timed | 1232.69 ± 0.2% | 9.12 ± 0.1% | not timed | not timed | 2055.30 ± 0.7% | | 1.00 | 1.67 | 225.21 |
| 02-literal-alternate/sherlock-zh | 207 | 7331.26 ± 0.3% | not timed | not timed | 4160.38 ± 0.3% | 31.50 ± 0.1% | not timed | not timed | 7334.84 ± 0.5% | | 1.00 | 1.76 | 232.70 |
| 03-date/ascii | 111817 | 132.47 ± 0.8% | not timed | not timed | 95.23 ± 0.2% | 0.20 ± 3.7% | not timed | not timed | 133.17 ± 0.7% | | 0.99 | 1.39 | 663.70 |
| 04-ruff-noqa/real | 84 | 444.48 ± 0.2% | not timed | not timed | 479.09 ± 0.1% | 19.51 ± 1.5% | not timed | not timed | 445.08 ± 0.2% | | 1.00 | 0.93 | 22.79 |
| 04-ruff-noqa/tweaked | 44 | 841.60 ± 0.2% | not timed | not timed | 472.32 ± 0.1% | 363.53 ± 1.7% | not timed | not timed | 839.85 ± 0.2% | | 1.00 | 1.78 | 2.32 |
| 05-lexer-veryl/single | 124800 | 5.90 ± 0.4% | not timed | not timed | 5.42 ± 0.3% | 0.21 ± 4.2% | not timed | not timed | 5.90 ± 0.4% | | 1.00 | 1.09 | 28.64 |
| 06-cloud-flare-redos/original | 107 | 444.67 ± 0.2% | not timed | not timed | 217.22 ± 0.0% | 24.92 ± 0.3% | not timed | not timed | 445.95 ± 0.3% | | 1.00 | 2.05 | 17.85 |
| 06-cloud-flare-redos/simplified-short | 102 | 444.91 ± 0.4% | not timed | not timed | 229.87 ± 0.0% | 26.73 ± 0.2% | not timed | not timed | 445.00 ± 0.3% | | 1.00 | 1.94 | 16.65 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.84 ± 0.4% | not timed | not timed | 255.17 ± 0.1% | 28.99 ± 0.2% | not timed | not timed | 627.73 ± 0.1% | | 1.00 | 2.46 | 21.66 |
| 07-unicode-character-data/parse-line | 558784 | 235.21 ± 2.3% | not timed | not timed | 182.10 ± 0.1% | 42.03 ± 5.7% | not timed | not timed | 243.78 ± 2.5% | | 0.96 | 1.29 | 5.60 |
| 08-words/all-english | 56691 | 124.91 ± 0.6% | not timed | not timed | 83.06 ± 0.2% | 12.26 ± 9.4% | not timed | not timed | 124.96 ± 0.7% | | 1.00 | 1.50 | 10.19 |
| 08-words/long-english | 839 | 616.31 ± 0.7% | not timed | not timed | 596.29 ± 0.2% | 32.61 ± 11.8% | not timed | not timed | 617.86 ± 0.5% | | 1.00 | 1.03 | 18.90 |
| 09-aws-keys/full | 0 | 999.10 ± 1.1% | not timed | not timed | 496.40 ± 0.1% | 64.77 ± 3.5% | not timed | not timed | 1000.87 ± 0.7% | | 1.00 | 2.01 | 15.43 |
| 09-aws-keys/quick | 0 | 962.52 ± 0.4% | not timed | not timed | 998.44 ± 0.2% | 418.71 ± 1.1% | not timed | not timed | 964.07 ± 0.2% | | 1.00 | 0.96 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 577.09 ± 3.4% | not timed | not timed | 515.87 ± 0.6% | 19.54 ± 0.6% | not timed | not timed | 578.23 ± 1.9% | | 1.00 | 1.12 | 29.54 |
| 10-bounded-repeat/letters-ru | 3475 | 505.73 ± 1.6% | not timed | not timed | 477.97 ± 0.1% | 21.76 ± 12.5% | not timed | not timed | 506.62 ± 1.3% | | 1.00 | 1.06 | 23.24 |
| 10-bounded-repeat/context | 53 | 106.65 ± 2.2% | not timed | not timed | 65.85 ± 0.8% | 19.82 ± 0.0% | not timed | not timed | 106.17 ± 1.8% | | 1.00 | 1.62 | 5.38 |
| 10-bounded-repeat/capitals | 11 | 633.91 ± 8.2% | not timed | not timed | 617.91 ± 0.1% | 36.59 ± 0.1% | not timed | not timed | 634.92 ± 8.2% | | 1.00 | 1.03 | 17.33 |
| 11-unstructured-to-json/extract | 600 | 90.50 ± 0.7% | not timed | not timed | 78.65 ± 0.2% | 48.84 ± 0.8% | not timed | not timed | 90.69 ± 0.3% | | 1.00 | 1.15 | 1.85 |
| 12-dictionary/single | 1 | 559.57 ± 1.4% | not timed | not timed | 560.39 ± 0.1% | 0.40 ± 0.3% | not timed | not timed | 561.66 ± 2.0% | | 1.00 | 1.00 | 1396.16 |
| 14-quadratic/1x | 100 | 22.61 ± 1.4% | not timed | not timed | 10.07 ± 0.1% | 0.96 ± 2.6% | not timed | not timed | 22.66 ± 1.8% | | 1.00 | 2.25 | 23.53 |
| 14-quadratic/2x | 200 | 20.15 ± 1.4% | not timed | not timed | 5.56 ± 0.1% | 0.53 ± 0.5% | not timed | not timed | 20.11 ± 0.7% | | 1.00 | 3.63 | 37.89 |
| 14-quadratic/10x | 1000 | 12.43 ± 0.7% | not timed | not timed | 1.21 ± 0.1% | 0.11 ± 1.5% | not timed | not timed | 12.41 ± 0.8% | | 1.00 | 10.25 | 108.35 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.06 ± 2.0% | not timed | not timed | 0.34 ± 3.3% | 0.53 ± 6.9% | not timed | not timed | 1.06 ± 1.0% | | 1.00 | 3.15 | 2.00 |
| 04-ruff-noqa/compile-real | 1 | 121.34 ± 0.5% | not timed | not timed | 13.96 ± 0.4% | 134.60 ± 3.7% | not timed | not timed | 121.19 ± 0.5% | | 1.00 | 8.69 | 0.90 |
| 05-lexer-veryl/compile-single | 1 | 15.09 ± 2.0% | not timed | not timed | 2.51 ± 0.4% | 6.29 ± 3.9% | not timed | not timed | 14.94 ± 1.1% | | 1.01 | 6.01 | 2.40 |
| 07-unicode-character-data/compile | 1 | 125.55 ± 0.5% | not timed | not timed | 25.99 ± 0.3% | 35.37 ± 5.0% | not timed | not timed | 125.10 ± 0.4% | | 1.00 | 4.83 | 3.55 |
| 09-aws-keys/compile-full | 1 | 56.54 ± 1.4% | not timed | not timed | 8.30 ± 0.2% | 22.25 ± 5.1% | not timed | not timed | 56.49 ± 0.8% | | 1.00 | 6.81 | 2.54 |
| 09-aws-keys/compile-quick | 1 | 200.66 ± 1.6% | not timed | not timed | 47.91 ± 0.2% | 126.46 ± 5.1% | not timed | not timed | 200.35 ± 0.5% | | 1.00 | 4.19 | 1.59 |
| 10-bounded-repeat/compile-context | 1 | 68.65 ± 1.7% | not timed | not timed | 11.19 ± 0.3% | 15.75 ± 2.0% | not timed | not timed | 68.83 ± 1.8% | | 1.00 | 6.14 | 4.36 |
| 10-bounded-repeat/compile-capitals | 1 | 82.56 ± 0.5% | not timed | not timed | 8.11 ± 0.4% | 23.21 ± 3.9% | not timed | not timed | 81.66 ± 2.1% | | 1.01 | 10.17 | 3.56 |
| 11-unstructured-to-json/compile | 1 | 195.31 ± 0.8% | not timed | not timed | 40.63 ± 0.2% | 66.17 ± 2.4% | not timed | not timed | 195.13 ± 0.6% | | 1.00 | 4.81 | 2.95 |
| 12-dictionary/compile-single | 1 | 0.34 ± 1.1% | not timed | not timed | 0.07 ± 1.5% | 0.10 ± 20.3% | not timed | not timed | 0.34 ± 1.6% | | 1.00 | 5.13 | 3.56 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.82 ± 2.1% | not timed | not timed | 6.69 ± 0.1% | 0.58 ± 18.6% | not timed | not timed | 7.81 ± 2.8% | | 1.00 | 1.17 | 13.40 |
| dictionary/search/english-10 | 690 | 397.72 ± 5.8% | not timed | not timed | 165.09 ± 0.7% | 0.00 ± 0.5% | not timed | not timed | 427.90 ± 6.4% | | 0.93 | 2.41 | 146950.37 |
| dictionary/search/english-15 | 15 | 559.22 ± 1.6% | not timed | not timed | 561.24 ± 0.1% | 0.37 ± 0.2% | not timed | not timed | 561.97 ± 1.5% | | 1.00 | 1.00 | 1520.07 |
| folly/awyer-inn-busted | 1 | 21103.38 ± 0.1% | not timed | not timed | 143.25 ± 0.1% | 43.70 ± 0.2% | not timed | not timed | 21172.73 ± 0.1% | | 1.00 | 147.32 | 482.92 |
| folly/literal-never-match-rare | 0 | 21050.24 ± 0.5% | not timed | not timed | 19865.78 ± 0.7% | 40834.05 ± 0.3% | not timed | not timed | 21056.63 ± 6.2% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12660.83 ± 1.0% | not timed | not timed | 19833.12 ± 0.5% | 2191.44 ± 0.9% | not timed | not timed | 12717.20 ± 0.6% | | 1.00 | 0.64 | 5.78 |
| folly/literal-never-match-tricksy | 1 | 8966.78 ± 0.3% | not timed | not timed | 4409.97 ± 0.2% | 3050.46 ± 0.1% | not timed | not timed | 8988.72 ± 0.1% | | 1.00 | 2.03 | 2.94 |
| grep/every-line | 239963 | 1305.19 ± 0.7% | not timed | not timed | 961.27 ± 0.1% | 370.78 ± 18.6% | not timed | not timed | 1308.95 ± 0.5% | | 1.00 | 1.36 | 3.52 |
| grep/long-words-ascii | 5073 | 527.00 ± 0.4% | not timed | not timed | 470.88 ± 0.2% | 46.31 ± 6.4% | not timed | not timed | 525.50 ± 0.1% | | 1.00 | 1.12 | 11.38 |
| imported/leipzig/twain | 811 | 18840.75 ± 1.4% | not timed | not timed | 19498.76 ± 1.3% | 11960.28 ± 9.4% | not timed | not timed | 18957.58 ± 0.8% | | 0.99 | 0.97 | 1.58 |
| imported/leipzig/twain-insensitive | 965 | 9665.14 ± 2.3% | not timed | not timed | 4249.73 ± 0.1% | 37.79 ± 3.0% | not timed | not timed | 9772.45 ± 1.9% | | 0.99 | 2.27 | 255.74 |
| imported/leipzig/shing | 1540 | 14381.09 ± 3.1% | not timed | not timed | 13512.19 ± 0.9% | 34.04 ± 0.2% | not timed | not timed | 14809.59 ± 4.0% | | 0.97 | 1.06 | 422.47 |
| imported/leipzig/huck-saw | 262 | 8272.42 ± 3.8% | not timed | not timed | 5602.68 ± 0.1% | 31.71 ± 0.1% | not timed | not timed | 8327.35 ± 2.9% | | 0.99 | 1.48 | 260.91 |
| imported/leipzig/word-ending-nn | 262 | 602.75 ± 0.1% | not timed | not timed | 616.17 ± 0.4% | 24.64 ± 0.3% | not timed | not timed | 603.89 ± 0.1% | | 1.00 | 0.98 | 24.46 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10239.73 ± 0.6% | not timed | not timed | 4468.97 ± 1.7% | 11.50 ± 1.0% | not timed | not timed | 10275.04 ± 1.8% | | 1.00 | 2.29 | 890.77 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7815.57 ± 2.0% | not timed | not timed | 5483.55 ± 0.2% | 16.86 ± 0.1% | not timed | not timed | 7905.17 ± 2.0% | | 0.99 | 1.43 | 463.63 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4198.68 ± 0.9% | not timed | not timed | 413.02 ± 0.5% | 10.86 ± 0.1% | not timed | not timed | 4173.70 ± 1.4% | | 1.01 | 10.17 | 386.79 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7356.02 ± 2.6% | not timed | not timed | 614.27 ± 0.1% | 10.95 ± 0.0% | not timed | not timed | 7389.81 ± 2.4% | | 1.00 | 11.98 | 672.07 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7172.94 ± 2.6% | not timed | not timed | 615.25 ± 0.0% | 9.74 ± 0.1% | not timed | not timed | 7226.73 ± 3.1% | | 0.99 | 11.66 | 736.67 |
| imported/leipzig/tom-river | 2 | 6476.23 ± 2.5% | not timed | not timed | 5134.82 ± 1.8% | 30.93 ± 0.1% | not timed | not timed | 6448.60 ± 3.3% | | 1.00 | 1.26 | 209.38 |
| imported/leipzig/ing | 78424 | 601.82 ± 0.7% | not timed | not timed | 572.34 ± 0.1% | 28.28 ± 2.7% | not timed | not timed | 602.68 ± 0.6% | | 1.00 | 1.05 | 21.28 |
| imported/leipzig/ing-whitespace | 55248 | 1923.52 ± 1.0% | not timed | not timed | 2065.12 ± 1.3% | 20.54 ± 2.8% | not timed | not timed | 1921.22 ± 1.3% | | 1.00 | 0.93 | 93.63 |
| imported/leipzig/awyer-inn | 209 | 6356.13 ± 1.1% | not timed | not timed | 4269.62 ± 0.4% | 22.62 ± 0.1% | not timed | not timed | 6368.81 ± 0.7% | | 1.00 | 1.49 | 280.94 |
| imported/leipzig/quotes-bounded | 8886 | 2385.85 ± 0.9% | not timed | not timed | 2993.47 ± 2.3% | 38.30 ± 0.2% | not timed | not timed | 2378.76 ± 2.2% | | 1.00 | 0.80 | 62.30 |
| imported/leipzig/non-ascii-alternate | 2 | 12795.00 ± 1.1% | not timed | not timed | 5657.04 ± 0.3% | 50.85 ± 0.1% | not timed | not timed | 12938.47 ± 1.9% | | 0.99 | 2.26 | 251.61 |
| imported/leipzig/math-symbols | 69 | 1987.75 ± 0.6% | not timed | not timed | 613.39 ± 0.3% | 36.51 ± 0.0% | not timed | not timed | 1984.01 ± 0.1% | | 1.00 | 3.24 | 54.44 |
| imported/leipzig/bounded-strings-ending-z | 0 | 572.90 ± 0.1% | not timed | not timed | 618.03 ± 0.1% | 22.44 ± 0.1% | not timed | not timed | 575.06 ± 0.1% | | 1.00 | 0.93 | 25.53 |
| imported/lh3lh3-reb/uri | 17549 | 906.57 ± 0.3% | not timed | not timed | 1072.53 ± 0.2% | 28.27 ± 2.3% | not timed | not timed | 916.13 ± 0.1% | | 0.99 | 0.85 | 32.07 |
| imported/lh3lh3-reb/email | 15057 | 1298.08 ± 0.6% | not timed | not timed | 1173.30 ± 0.2% | 29.51 ± 7.2% | not timed | not timed | 1327.33 ± 0.1% | | 0.98 | 1.11 | 43.99 |
| imported/lh3lh3-reb/date | 668 | 1085.99 ± 0.3% | not timed | not timed | 1044.96 ± 0.3% | 51.33 ± 3.9% | not timed | not timed | 1105.75 ± 0.3% | | 0.98 | 1.04 | 21.16 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 658.03 ± 0.1% | not timed | not timed | 424.87 ± 0.1% | 15.72 ± 1.3% | not timed | not timed | 658.07 ± 0.1% | | 1.00 | 1.55 | 41.85 |
| imported/mariomka/email | 92 | 23617.03 ± 6.4% | not timed | not timed | 29646.77 ± 3.5% | 32.78 ± 0.1% | not timed | not timed | 23578.75 ± 6.6% | | 1.00 | 0.80 | 720.53 |
| imported/mariomka/uri | 5301 | 5497.71 ± 3.5% | not timed | not timed | 6085.57 ± 8.7% | 32.73 ± 0.1% | not timed | not timed | 5568.39 ± 2.5% | | 0.99 | 0.90 | 167.96 |
| imported/mariomka/ip | 5 | 2568.23 ± 3.1% | not timed | not timed | 2933.39 ± 1.5% | 21.00 ± 0.1% | not timed | not timed | 2567.61 ± 2.6% | | 1.00 | 0.88 | 122.32 |
| imported/rsc/no-exponential | 0 | 602.66 ± 0.4% | not timed | not timed | 323.21 ± 0.1% | 23.83 ± 0.1% | not timed | not timed | 609.62 ± 0.1% | | 0.99 | 1.86 | 25.29 |
| imported/rsc/literal | 1 | 2368.27 ± 4.7% | not timed | not timed | 1620.39 ± 3.0% | 191.57 ± 16.9% | not timed | not timed | 2376.12 ± 12.7% | | 1.00 | 1.46 | 12.36 |
| imported/rsc/not-literal | 2 | 875.62 ± 2.4% | not timed | not timed | 729.10 ± 0.2% | 46.26 ± 9.3% | not timed | not timed | 876.65 ± 0.2% | | 1.00 | 1.20 | 18.93 |
| imported/rsc/match-class | 1 | 1717.91 ± 0.4% | not timed | not timed | 1622.70 ± 0.1% | 58.45 ± 1.8% | not timed | not timed | 1723.35 ± 11.6% | | 1.00 | 1.06 | 29.39 |
| imported/rsc/match-class-in-range | 1 | 1727.93 ± 11.1% | not timed | not timed | 2290.81 ± 2.8% | 59.83 ± 0.4% | not timed | not timed | 1724.51 ± 0.1% | | 1.00 | 0.75 | 28.88 |
| imported/rsc/match-class-unicode | 1 | 551.91 ± 1.8% | not timed | not timed | 513.26 ± 0.0% | 72.33 ± 7.3% | not timed | not timed | 551.91 ± 0.4% | | 1.00 | 1.08 | 7.63 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1441.50 ± 0.3% | not timed | not timed | 947.75 ± 0.2% | 229.38 ± 0.6% | not timed | not timed | 1445.77 ± 0.1% | | 1.00 | 1.52 | 6.28 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21572.25 ± 0.1% | not timed | not timed | 14287.39 ± 0.1% | 3443.04 ± 0.7% | not timed | not timed | 21638.92 ± 0.1% | | 1.00 | 1.51 | 6.27 |
| imported/rsc/anchored-literal-short-match | 4 | 715.25 ± 1.3% | not timed | not timed | 492.17 ± 0.4% | 85.21 ± 5.7% | not timed | not timed | 717.44 ± 7.1% | | 1.00 | 1.45 | 8.39 |
| imported/rsc/anchored-literal-long-match | 4 | 10740.64 ± 1.3% | not timed | not timed | 7252.06 ± 0.0% | 1242.84 ± 6.5% | not timed | not timed | 10771.56 ± 0.7% | | 1.00 | 1.48 | 8.64 |
| imported/rsc/one-pass-short | 17 | 431.89 ± 7.5% | not timed | not timed | 212.99 ± 0.1% | 31.15 ± 12.8% | not timed | not timed | 430.11 ± 1.6% | | 1.00 | 2.03 | 13.86 |
| imported/rsc/one-pass-short-not | 17 | 280.08 ± 9.4% | not timed | not timed | 226.81 ± 0.6% | 32.35 ± 13.4% | not timed | not timed | 278.53 ± 2.2% | | 1.01 | 1.23 | 8.66 |
| imported/rsc/one-pass-long-prefix | 26 | 378.63 ± 2.2% | not timed | not timed | 278.64 ± 0.2% | 98.02 ± 14.9% | not timed | not timed | 388.96 ± 2.3% | | 0.97 | 1.36 | 3.86 |
| imported/rsc/one-pass-long-prefix-not | 26 | 385.42 ± 2.0% | not timed | not timed | 283.60 ± 0.2% | 63.99 ± 13.1% | not timed | not timed | 384.30 ± 1.7% | | 1.00 | 1.36 | 6.02 |
| imported/rsc/long-needle1 | 31 | 21899.78 ± 0.3% | not timed | not timed | 20141.39 ± 0.1% | 3.75 ± 0.1% | not timed | not timed | 21900.03 ± 0.1% | | 1.00 | 1.09 | 5845.56 |
| imported/rsc/long-needle2 | 31 | 22083.67 ± 0.0% | not timed | not timed | 216.20 ± 0.2% | 3.74 ± 0.1% | not timed | not timed | 22085.30 ± 0.1% | | 1.00 | 102.15 | 5897.04 |
| imported/rsc/easy0-32 | 26 | 1404.20 ± 1.8% | not timed | not timed | 1600.55 ± 4.0% | 148.71 ± 16.6% | not timed | not timed | 1406.75 ± 1.1% | | 1.00 | 0.88 | 9.44 |
| imported/rsc/easy0-1k | 26 | 12797.27 ± 2.0% | not timed | not timed | 12643.83 ± 1.2% | 2305.87 ± 15.0% | not timed | not timed | 12814.02 ± 1.5% | | 1.00 | 1.01 | 5.55 |
| imported/rsc/easy0-32k | 26 | 22672.12 ± 1.7% | not timed | not timed | 20375.78 ± 0.2% | 18761.21 ± 21.9% | not timed | not timed | 22677.63 ± 0.1% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21219.96 ± 3.7% | not timed | not timed | 19665.13 ± 3.2% | 35873.19 ± 3.4% | not timed | not timed | 21073.60 ± 2.6% | | 1.01 | 1.08 | 0.59 |
| imported/rsc/easy1-32 | 19 | 803.77 ± 2.0% | not timed | not timed | 634.62 ± 0.3% | 130.05 ± 14.6% | not timed | not timed | 810.89 ± 4.1% | | 0.99 | 1.27 | 6.18 |
| imported/rsc/easy1-1k | 19 | 16512.89 ± 0.1% | not timed | not timed | 12873.63 ± 0.3% | 2473.75 ± 16.9% | not timed | not timed | 16619.66 ± 2.9% | | 0.99 | 1.28 | 6.68 |
| imported/rsc/easy1-32k | 19 | 517466.75 ± 2.2% | not timed | not timed | 401294.30 ± 0.3% | 20545.98 ± 32.6% | not timed | not timed | 521379.55 ± 0.2% | | 0.99 | 1.29 | 25.19 |
| imported/rsc/easy1-1mb | 19 | 16596221.88 ± 0.5% | not timed | not timed | 12813863.23 ± 0.0% | 37954.41 ± 1.7% | not timed | not timed | 16719231.60 ± 0.2% | | 0.99 | 1.30 | 437.27 |
| imported/rsc/medium-32 | 27 | 782.59 ± 1.6% | not timed | not timed | 631.63 ± 0.2% | 69.99 ± 12.2% | not timed | not timed | 777.68 ± 0.3% | | 1.01 | 1.24 | 11.18 |
| imported/rsc/medium-1k | 27 | 13956.01 ± 0.2% | not timed | not timed | 11267.90 ± 0.2% | 72.26 ± 0.1% | not timed | not timed | 13862.12 ± 0.2% | | 1.01 | 1.24 | 193.14 |
| imported/rsc/medium-32k | 27 | 433169.05 ± 0.3% | not timed | not timed | 349961.71 ± 0.1% | 49.00 ± 0.1% | not timed | not timed | 432727.95 ± 0.3% | | 1.00 | 1.24 | 8839.28 |
| imported/rsc/medium-1mb | 27 | 13939983.47 ± 0.4% | not timed | not timed | 11278620.10 ± 0.6% | 48.99 ± 0.1% | not timed | not timed | 13846718.82 ± 0.3% | | 1.01 | 1.24 | 284549.33 |
| imported/rsc/hard-32 | 58 | 420.44 ± 1.8% | not timed | not timed | 365.10 ± 0.3% | 49.61 ± 21.1% | not timed | not timed | 419.51 ± 0.2% | | 1.00 | 1.15 | 8.48 |
| imported/rsc/hard-1k | 27 | 13612.80 ± 0.7% | not timed | not timed | 11706.78 ± 0.1% | 36.69 ± 10.1% | not timed | not timed | 13511.78 ± 0.5% | | 1.01 | 1.16 | 370.98 |
| imported/rsc/hard-32k | 27 | 425080.14 ± 0.4% | not timed | not timed | 362514.64 ± 0.2% | 29.37 ± 0.0% | not timed | not timed | 423364.17 ± 0.4% | | 1.00 | 1.17 | 14471.71 |
| imported/rsc/hard-1mb | 51 | 8425452.70 ± 0.2% | not timed | not timed | 7235556.65 ± 0.0% | 29.40 ± 0.1% | not timed | not timed | 8426830.93 ± 0.2% | | 1.00 | 1.16 | 286593.71 |
| imported/rsc/reallyhard0-32 | 58 | 268.22 ± 2.3% | not timed | not timed | 222.88 ± 0.0% | 49.75 ± 7.1% | not timed | not timed | 268.10 ± 0.1% | | 1.00 | 1.20 | 5.39 |
| imported/rsc/reallyhard0-1k | 27 | 584.23 ± 0.6% | not timed | not timed | 581.43 ± 0.1% | 40.72 ± 0.1% | not timed | not timed | 581.14 ± 0.3% | | 1.01 | 1.00 | 14.35 |
| imported/rsc/reallyhard0-32k | 27 | 604.38 ± 0.5% | not timed | not timed | 616.95 ± 0.0% | 28.68 ± 0.1% | not timed | not timed | 600.13 ± 0.6% | | 1.01 | 0.98 | 21.08 |
| imported/rsc/reallyhard0-1mb | 51 | 576.42 ± 0.3% | not timed | not timed | 618.53 ± 0.1% | 29.36 ± 0.1% | not timed | not timed | 569.86 ± 0.4% | | 1.01 | 0.93 | 19.63 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.70 ± 2.0% | not timed | not timed | 197.05 ± 0.3% | 60.80 ± 14.1% | not timed | not timed | 291.66 ± 2.1% | | 1.00 | 1.48 | 4.80 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6865.50 ± 0.1% | not timed | not timed | 5921.27 ± 0.4% | 34.37 ± 1.3% | not timed | not timed | 6910.99 ± 0.1% | | 0.99 | 1.16 | 199.76 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21704.27 ± 0.2% | not timed | not timed | 19235.98 ± 0.1% | 24.85 ± 0.9% | not timed | not timed | 21747.84 ± 0.1% | | 1.00 | 1.13 | 873.29 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21923.03 ± 1.3% | not timed | not timed | 20099.42 ± 1.0% | 25.04 ± 0.5% | not timed | not timed | 21899.68 ± 1.4% | | 1.00 | 1.09 | 875.67 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.45 ± 2.0% | not timed | not timed | 210.96 ± 0.2% | 60.69 ± 13.7% | not timed | not timed | 285.80 ± 1.9% | | 1.00 | 1.35 | 4.70 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5869.40 ± 0.2% | not timed | not timed | 6195.91 ± 0.1% | 33.98 ± 1.4% | not timed | not timed | 5862.07 ± 0.1% | | 1.00 | 0.95 | 172.73 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21137.79 ± 0.6% | not timed | not timed | 19269.23 ± 0.2% | 24.74 ± 2.1% | not timed | not timed | 21152.31 ± 0.3% | | 1.00 | 1.10 | 854.41 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21238.18 ± 0.6% | not timed | not timed | 19506.00 ± 1.3% | 24.95 ± 2.3% | not timed | not timed | 21343.78 ± 0.6% | | 1.00 | 1.09 | 851.38 |
| imported/sherlock/name-sherlock | 776 | 19425.74 ± 2.0% | not timed | not timed | 18254.25 ± 0.9% | 10092.19 ± 26.9% | not timed | not timed | 19448.06 ± 0.4% | | 1.00 | 1.06 | 1.92 |
| imported/sherlock/name-holmes | 2766 | 14384.72 ± 1.7% | not timed | not timed | 15344.22 ± 0.6% | 3102.46 ± 2.1% | not timed | not timed | 14590.54 ± 1.7% | | 0.99 | 0.94 | 4.64 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19483.60 ± 1.9% | not timed | not timed | 18271.78 ± 0.4% | 8042.91 ± 17.8% | not timed | not timed | 19438.29 ± 1.8% | | 1.00 | 1.07 | 2.42 |
| imported/sherlock/name-sherlock-casei | 816 | 15294.97 ± 0.3% | not timed | not timed | 4016.75 ± 0.2% | 32.50 ± 0.5% | not timed | not timed | 15330.38 ± 0.2% | | 1.00 | 3.81 | 470.67 |
| imported/sherlock/name-holmes-casei | 2802 | 9215.70 ± 6.8% | not timed | not timed | 3322.34 ± 0.2% | 37.29 ± 3.2% | not timed | not timed | 9232.88 ± 1.8% | | 1.00 | 2.77 | 247.17 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12225.63 ± 0.2% | not timed | not timed | 3952.50 ± 0.2% | 32.48 ± 0.1% | not timed | not timed | 12218.98 ± 0.2% | | 1.00 | 3.09 | 376.37 |
| imported/sherlock/name-whitespace | 1461 | 15259.73 ± 7.6% | not timed | not timed | 14386.79 ± 0.2% | 7161.30 ± 43.5% | not timed | not timed | 15287.00 ± 1.4% | | 1.00 | 1.06 | 2.13 |
| imported/sherlock/name-alt1 | 1142 | 11570.93 ± 0.6% | not timed | not timed | 16287.61 ± 1.2% | 4150.36 ± 17.7% | not timed | not timed | 11548.68 ± 2.8% | | 1.00 | 0.71 | 2.79 |
| imported/sherlock/name-alt2 | 3542 | 8850.67 ± 0.5% | not timed | not timed | 3825.82 ± 0.2% | 31.20 ± 0.4% | not timed | not timed | 8855.42 ± 0.6% | | 1.00 | 2.31 | 283.66 |
| imported/sherlock/name-alt3 | 4507 | 5538.73 ± 0.6% | not timed | not timed | 3628.57 ± 0.2% | 9.95 ± 0.5% | not timed | not timed | 5558.43 ± 0.4% | | 1.00 | 1.53 | 556.79 |
| imported/sherlock/name-alt3-casei | 4593 | 1524.11 ± 2.0% | not timed | not timed | 284.48 ± 0.2% | 6.44 ± 0.1% | not timed | not timed | 1527.40 ± 0.7% | | 1.00 | 5.36 | 236.67 |
| imported/sherlock/name-alt4 | 3686 | 6374.04 ± 0.3% | not timed | not timed | 3790.50 ± 0.3% | 31.23 ± 0.2% | not timed | not timed | 6371.15 ± 0.2% | | 1.00 | 1.68 | 204.11 |
| imported/sherlock/name-alt4-casei | 4254 | 2785.01 ± 2.1% | not timed | not timed | 2581.30 ± 0.3% | 19.83 ± 0.2% | not timed | not timed | 2788.83 ± 1.6% | | 1.00 | 1.08 | 140.45 |
| imported/sherlock/name-alt5 | 4028 | 6342.09 ± 0.7% | not timed | not timed | 3745.35 ± 0.1% | 21.81 ± 0.2% | not timed | not timed | 6354.75 ± 0.2% | | 1.00 | 1.69 | 290.84 |
| imported/sherlock/name-alt5-casei | 4104 | 3491.27 ± 2.1% | not timed | not timed | 2230.23 ± 0.3% | 14.32 ± 0.1% | not timed | not timed | 3502.67 ± 1.3% | | 1.00 | 1.57 | 243.87 |
| imported/sherlock/no-match-uncommon | 0 | 21312.73 ± 0.3% | not timed | not timed | 19158.59 ± 1.6% | 34807.01 ± 2.5% | not timed | not timed | 21280.41 ± 0.6% | | 1.00 | 1.11 | 0.61 |
| imported/sherlock/no-match-common | 0 | 19278.21 ± 0.5% | not timed | not timed | 19165.73 ± 0.4% | 1277.48 ± 0.8% | not timed | not timed | 19247.92 ± 0.5% | | 1.00 | 1.01 | 15.09 |
| imported/sherlock/no-match-really-common | 0 | 15170.31 ± 0.4% | not timed | not timed | 18439.24 ± 0.9% | 1275.84 ± 0.1% | not timed | not timed | 15154.40 ± 0.3% | | 1.00 | 0.82 | 11.89 |
| imported/sherlock/the-lower | 21654 | 2199.69 ± 1.2% | not timed | not timed | 2316.49 ± 0.3% | 242.26 ± 15.6% | not timed | not timed | 2204.60 ± 1.5% | | 1.00 | 0.95 | 9.08 |
| imported/sherlock/the-upper | 2223 | 11895.04 ± 1.7% | not timed | not timed | 13329.20 ± 0.7% | 2755.10 ± 2.2% | not timed | not timed | 12019.07 ± 2.1% | | 0.99 | 0.89 | 4.32 |
| imported/sherlock/the-casei | 23961 | 1908.63 ± 1.2% | not timed | not timed | 1322.05 ± 0.2% | 34.72 ± 36.5% | not timed | not timed | 1906.01 ± 0.4% | | 1.00 | 1.44 | 54.97 |
| imported/sherlock/everything-greedy | 581881 | 279.95 ± 0.4% | not timed | not timed | 165.67 ± 0.1% | 29.05 ± 30.9% | not timed | not timed | 279.27 ± 0.9% | | 1.00 | 1.69 | 9.64 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.45 ± 0.2% | not timed | not timed | 212.99 ± 0.3% | 32.98 ± 0.2% | not timed | not timed | 490.73 ± 0.2% | | 1.00 | 2.31 | 14.90 |
| imported/sherlock/letters | 447175 | 60.04 ± 1.1% | not timed | not timed | 33.07 ± 0.1% | 6.33 ± 26.2% | not timed | not timed | 59.82 ± 1.0% | | 1.00 | 1.82 | 9.49 |
| imported/sherlock/letters-upper | 14180 | 442.18 ± 3.6% | not timed | not timed | 370.26 ± 0.1% | 29.82 ± 20.5% | not timed | not timed | 445.25 ± 0.1% | | 0.99 | 1.19 | 14.83 |
| imported/sherlock/letters-lower | 432995 | 60.67 ± 1.3% | not timed | not timed | 33.84 ± 0.1% | 6.52 ± 47.4% | not timed | not timed | 61.05 ± 0.8% | | 0.99 | 1.79 | 9.30 |
| imported/sherlock/words | 447639 | 112.89 ± 6.9% | not timed | not timed | 83.11 ± 0.2% | 13.92 ± 21.1% | not timed | not timed | 113.58 ± 0.7% | | 0.99 | 1.36 | 8.11 |
| imported/sherlock/before-holmes | 4073 | 10288.23 ± 0.4% | not timed | not timed | 8427.38 ± 0.2% | 24.05 ± 0.9% | not timed | not timed | 10290.12 ± 0.3% | | 1.00 | 1.22 | 427.87 |
| imported/sherlock/before-after-holmes | 2593 | 9672.07 ± 0.9% | not timed | not timed | 9492.35 ± 0.3% | 24.08 ± 1.1% | not timed | not timed | 9706.29 ± 0.6% | | 1.00 | 1.02 | 401.70 |
| imported/sherlock/holmes-cochar-watson | 150 | 5225.31 ± 0.7% | not timed | not timed | 3412.60 ± 0.1% | 30.96 ± 0.2% | not timed | not timed | 5236.91 ± 0.2% | | 1.00 | 1.53 | 168.76 |
| imported/sherlock/holmes-coword-watson | 14309 | 1188.28 ± 6.2% | not timed | not timed | 1123.10 ± 0.1% | 6.77 ± 0.1% | not timed | not timed | 1254.35 ± 6.8% | | 0.95 | 1.06 | 175.41 |
| imported/sherlock/quotes | 14437 | 1451.46 ± 0.7% | not timed | not timed | 1767.21 ± 0.6% | 35.15 ± 0.3% | not timed | not timed | 1455.84 ± 0.2% | | 1.00 | 0.82 | 41.30 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17165.18 ± 0.4% | not timed | not timed | 15969.04 ± 0.2% | 36.90 ± 0.1% | not timed | not timed | 17195.67 ± 0.5% | | 1.00 | 1.07 | 465.16 |
| imported/sherlock/word-ending-n | 35297 | 472.41 ± 0.2% | not timed | not timed | 409.98 ± 0.1% | 23.33 ± 1.0% | not timed | not timed | 473.50 ± 0.3% | | 1.00 | 1.15 | 20.25 |
| imported/sherlock/repeated-class-negation | 2130 | 12492.19 ± 0.8% | not timed | not timed | 10692.82 ± 0.8% | 11.58 ± 0.3% | not timed | not timed | 12495.55 ± 0.9% | | 1.00 | 1.17 | 1078.76 |
| imported/sherlock/ing-suffix | 20547 | 561.62 ± 0.3% | not timed | not timed | 517.38 ± 0.1% | 28.86 ± 29.3% | not timed | not timed | 560.56 ± 1.6% | | 1.00 | 1.09 | 19.46 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1658.91 ± 0.5% | not timed | not timed | 2076.79 ± 0.3% | 20.30 ± 0.1% | not timed | not timed | 1659.91 ± 0.6% | | 1.00 | 0.80 | 81.71 |
| opt/accelerate/whole-line | 239963 | 458.05 ± 0.1% | not timed | not timed | 374.18 ± 0.3% | 92.44 ± 17.0% | not timed | not timed | 456.92 ± 0.4% | | 1.00 | 1.22 | 4.95 |
| opt/accelerate/non-dna | 16745 | 428.31 ± 0.9% | not timed | not timed | 402.32 ± 0.1% | 29.34 ± 14.8% | not timed | not timed | 430.17 ± 1.8% | | 1.00 | 1.06 | 14.60 |
| opt/backtrack/words-english | 40536 | 134.14 ± 1.0% | not timed | not timed | 98.08 ± 0.2% | 19.87 ± 6.4% | not timed | not timed | 134.51 ± 2.0% | | 1.00 | 1.37 | 6.75 |
| opt/fixed-length/too-small-ascii | 0 | 1337.96 ± 0.6% | not timed | not timed | 685.51 ± 2.5% | 80.22 ± 1.3% | not timed | not timed | 1341.75 ± 2.1% | | 1.00 | 1.95 | 16.68 |
| opt/fixed-length/too-big-ascii | 0 | 10340.31 ± 0.9% | not timed | not timed | 5764.76 ± 0.3% | 125.19 ± 0.9% | not timed | not timed | 10462.08 ± 1.2% | | 0.99 | 1.79 | 82.60 |
| opt/fixed-length/go33484-1 | 0 | 2004595.30 ± 0.8% | not timed | not timed | 1095151.86 ± 0.2% | 61545.42 ± 0.5% | not timed | not timed | 2002707.86 ± 0.8% | | 1.00 | 1.83 | 32.57 |
| opt/fixed-length/go33484-2 | 0 | 2010531.24 ± 0.8% | not timed | not timed | 1109198.80 ± 0.1% | 32638.50 ± 1.3% | not timed | not timed | 1995099.13 ± 0.5% | | 1.01 | 1.81 | 61.60 |
| opt/fixed-length/go33484-3 | 0 | 200764.04 ± 1.1% | not timed | not timed | 110439.84 ± 0.2% | 761.58 ± 0.4% | not timed | not timed | 199418.06 ± 1.2% | | 1.01 | 1.82 | 263.62 |
| opt/literal-alt/one-pattern | 1 | 559.12 ± 3.2% | not timed | not timed | 543.58 ± 0.2% | 0.39 ± 0.3% | not timed | not timed | 560.64 ± 1.7% | | 1.00 | 1.03 | 1418.59 |
| opt/onepass/fn-predicate | 916 | 359.66 ± 1.4% | not timed | not timed | 342.49 ± 0.1% | 201.29 ± 14.4% | not timed | not timed | 384.54 ± 1.1% | | 0.94 | 1.05 | 1.79 |
| opt/onepass/first-three-words-english | 35128 | 181.03 ± 10.9% | not timed | not timed | 206.21 ± 0.3% | 79.90 ± 13.9% | not timed | not timed | 185.74 ± 2.1% | | 0.97 | 0.88 | 2.27 |
| opt/prefilter/literal-english | 1 | 19293.82 ± 0.7% | not timed | not timed | 19514.18 ± 0.5% | 17305.03 ± 0.9% | not timed | not timed | 19332.84 ± 0.3% | | 1.00 | 0.99 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13435.13 ± 0.3% | not timed | not timed | 4318.00 ± 0.2% | 32.75 ± 0.4% | not timed | not timed | 13446.24 ± 0.2% | | 1.00 | 3.11 | 410.24 |
| opt/prefilter/literal-russian | 1 | 21020.93 ± 0.8% | not timed | not timed | 19702.83 ± 0.6% | 3329.46 ± 0.2% | not timed | not timed | 21099.69 ± 1.1% | | 1.00 | 1.07 | 6.31 |
| opt/prefilter/literal-casei-russian | 1 | 8557.62 ± 0.7% | not timed | not timed | 3882.20 ± 0.2% | 31.80 ± 0.2% | not timed | not timed | 8559.21 ± 0.6% | | 1.00 | 2.20 | 269.14 |
| opt/prefilter/rust-functions | 948 | 6805.89 ± 0.1% | not timed | not timed | 8989.87 ± 0.4% | 1879.16 ± 0.8% | not timed | not timed | 6818.35 ± 0.6% | | 1.00 | 0.76 | 3.62 |
| opt/reverse-anchored/word-end | 1 | 29606947.23 ± 0.1% | not timed | not timed | 21120309.83 ± 0.1% | 50.31 ± 0.2% | not timed | not timed | 29543844.33 ± 0.1% | | 1.00 | 1.40 | 588497.14 |
| opt/reverse-inner/holmes | 2593 | 9705.93 ± 0.3% | not timed | not timed | 9503.76 ± 0.4% | 23.81 ± 1.3% | not timed | not timed | 9721.31 ± 0.6% | | 1.00 | 1.02 | 407.66 |
| opt/reverse-inner/email | 47 | 35800.58 ± 2.0% | not timed | not timed | 44958.95 ± 0.5% | 32.47 ± 0.2% | not timed | not timed | 36306.73 ± 2.2% | | 0.99 | 0.80 | 1102.67 |
| opt/reverse-inner/factored-prefix | 3542 | 595.51 ± 0.7% | not timed | not timed | 596.27 ± 0.1% | 12.57 ± 0.4% | not timed | not timed | 593.35 ± 0.8% | | 1.00 | 1.00 | 47.37 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20335.63 ± 0.2% | not timed | not timed | 618.73 ± 0.7% | 74.52 ± 0.1% | not timed | not timed | 20600.64 ± 0.1% | | 0.99 | 32.87 | 272.87 |
| opt/reverse-inner/no-quadratic-forward | 0 | 674.45 ± 4.8% | not timed | not timed | 288.88 ± 0.3% | 23.14 ± 6.8% | not timed | not timed | 665.58 ± 3.8% | | 1.01 | 2.33 | 29.15 |
| opt/reverse-suffix/holmes | 4073 | 10278.64 ± 0.5% | not timed | not timed | 8438.50 ± 0.3% | 23.92 ± 1.1% | not timed | not timed | 10296.35 ± 0.1% | | 1.00 | 1.22 | 429.72 |
| opt/reverse-suffix/no-quadratic | 0 | 20459.28 ± 0.3% | not timed | not timed | 615.77 ± 0.2% | 75.15 ± 0.1% | not timed | not timed | 20603.63 ± 0.1% | | 0.99 | 33.23 | 272.24 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.49 ± 0.2% | not timed | not timed | 134.29 ± 0.6% | 12.90 ± 15.4% | not timed | not timed | 158.78 ± 3.4% | | 1.01 | 1.20 | 12.44 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 160.46 ± 4.2% | not timed | not timed | 130.07 ± 1.5% | 12.85 ± 14.4% | not timed | not timed | 160.39 ± 2.7% | | 1.00 | 1.23 | 12.49 |
| reported/i1095-word-repetition/unicode-search | 512 | 206.97 ± 25.2% | not timed | not timed | 0.55 ± 0.2% | 112.26 ± 1.6% | not timed | not timed | 211.67 ± 25.2% | | 0.98 | 374.08 | 1.84 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.13 ± 0.1% | not timed | not timed | 291.05 ± 0.0% | 104.10 ± 3.4% | not timed | not timed | 320.57 ± 0.2% | | 1.00 | 1.10 | 3.08 |
| reported/i13-subset-regex/original-ascii | 4094 | 10236.22 ± 0.9% | not timed | not timed | 4500.33 ± 0.8% | 11.51 ± 0.1% | not timed | not timed | 10290.16 ± 1.2% | | 0.99 | 2.27 | 889.44 |
| reported/i13-subset-regex/original-unicode | 4094 | 10204.03 ± 5.0% | not timed | not timed | 251.86 ± 3.3% | 11.53 ± 1.5% | not timed | not timed | 10198.42 ± 1.3% | | 1.00 | 40.51 | 884.81 |
| reported/i13-subset-regex/big-ascii | 1955 | 9712.06 ± 41.3% | not timed | not timed | 68.12 ± 3.6% | 9.87 ± 0.0% | not timed | not timed | 9658.87 ± 39.7% | | 1.01 | 142.58 | 983.76 |
| reported/i13-subset-regex/big-unicode | 1955 | 9707.57 ± 2.6% | not timed | not timed | 12.22 ± 54.9% | 9.86 ± 0.1% | not timed | not timed | 9765.76 ± 2.4% | | 0.99 | 794.61 | 984.89 |
| reported/i13-subset-regex/huge-ascii | 55 | 9263.06 ± 2.3% | not timed | not timed | 11.05 ± 0.1% | 8.58 ± 0.2% | not timed | not timed | 9270.94 ± 2.3% | | 1.00 | 838.25 | 1079.97 |
| reported/i13-subset-regex/huge-unicode | 55 | 9234.62 ± 2.3% | not timed | not timed | 10.95 ± 0.3% | 8.77 ± 0.3% | not timed | not timed | 9304.69 ± 2.5% | | 0.99 | 843.56 | 1053.44 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.09 ± 0.1% | not timed | not timed | 11.06 ± 0.1% | 8.76 ± 1.0% | not timed | not timed | 6.04 ± 0.0% | | 1.01 | 0.55 | 0.69 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.08 ± 0.0% | not timed | not timed | 10.95 ± 0.3% | 8.78 ± 0.3% | not timed | not timed | 6.04 ± 0.1% | | 1.01 | 0.55 | 0.69 |
| reported/i787-keywords/ascii | 5674 | 480.95 ± 0.2% | not timed | not timed | 104.27 ± 0.2% | 6.53 ± 0.3% | not timed | not timed | 479.91 ± 0.3% | | 1.00 | 4.61 | 73.60 |
| reported/i787-keywords/opt-ascii | 5674 | 481.20 ± 0.3% | not timed | not timed | 278.29 ± 0.3% | 10.28 ± 0.4% | not timed | not timed | 481.27 ± 0.2% | | 1.00 | 1.73 | 46.82 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.4% | not timed | not timed | 4.97 ± 0.5% | 0.05 ± 0.2% | not timed | not timed | 7.10 ± 0.2% | | 1.01 | 1.44 | 145.98 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.76 ± 0.3% | 0.01 ± 0.3% | not timed | not timed | 3.42 ± 0.2% | | 1.01 | 1.25 | 270.31 |
| slow/quadratic-haystack-1x | 100 | 22.76 ± 7.2% | not timed | not timed | 10.06 ± 0.2% | 1.01 ± 14.0% | not timed | not timed | 22.80 ± 1.8% | | 1.00 | 2.26 | 22.59 |
| slow/quadratic-haystack-2x | 200 | 20.11 ± 1.0% | not timed | not timed | 5.55 ± 0.1% | 0.54 ± 1.4% | not timed | not timed | 20.11 ± 6.9% | | 1.00 | 3.62 | 37.01 |
| unicode/codepoints/any-one | 1112064 | 291.42 ± 0.6% | not timed | not timed | 175.14 ± 0.1% | 18.52 ± 3.3% | not timed | not timed | 292.17 ± 0.2% | | 1.00 | 1.66 | 15.74 |
| unicode/codepoints/any-all | 4382592 | 292.38 ± 0.4% | not timed | not timed | 246.46 ± 0.2% | 117.74 ± 0.1% | not timed | not timed | 291.56 ± 0.3% | | 1.00 | 1.19 | 2.48 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.74 ± 1.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.70 ± 0.4% | not timed | not timed | 615.06 ± 0.3% | 135.55 ± 0.2% | not timed | not timed | 603.10 ± 0.4% | | 1.00 | 0.98 | 4.45 |
| unicode/overlapping-words/ascii | 6156 | 45.35 ± 0.2% | not timed | not timed | 39.34 ± 0.2% | 3.93 ± 1.2% | not timed | not timed | 45.45 ± 0.2% | | 1.00 | 1.15 | 11.53 |
| unicode/overlapping-words/english | 6156 | 26.47 ± 3.3% | not timed | not timed | 6.13 ± 0.1% | 2.34 ± 0.4% | not timed | not timed | 26.24 ± 3.7% | | 1.01 | 4.32 | 11.31 |
| unicode/overlapping-words/russian | 5710 | 13.04 ± 7.0% | not timed | not timed | 5.38 ± 0.3% | 6.32 ± 10.5% | not timed | not timed | 12.85 ± 0.6% | | 1.01 | 2.42 | 2.06 |
| unicode/word/boundary-any-english | 450561 | 125.87 ± 3.6% | not timed | not timed | 83.05 ± 0.2% | 11.35 ± 15.0% | not timed | not timed | 125.86 ± 0.4% | | 1.00 | 1.52 | 11.09 |
| unicode/word/boundary-long-english | 3466 | 607.81 ± 0.6% | not timed | not timed | 606.84 ± 0.1% | 32.30 ± 1.0% | not timed | not timed | 608.34 ± 0.6% | | 1.00 | 1.00 | 18.82 |
| unicode/word/around-holmes-english | 27 | 17915.99 ± 0.9% | not timed | not timed | 19320.96 ± 0.7% | 22.15 ± 0.4% | not timed | not timed | 18035.45 ± 0.4% | | 0.99 | 0.93 | 809.03 |
| wild/bibleref/long | 874 | 567.92 ± 0.5% | not timed | not timed | 582.71 ± 0.1% | 6.80 ± 0.1% | not timed | not timed | 566.97 ± 0.2% | | 1.00 | 0.97 | 83.54 |
| wild/bibleref/short | 30 | 29.13 ± 2.6% | not timed | not timed | 32.24 ± 0.4% | 14.11 ± 9.8% | not timed | not timed | 29.61 ± 6.6% | | 0.98 | 0.90 | 2.06 |
| wild/bibleref/line | 874 | 396.92 ± 0.1% | not timed | not timed | 224.90 ± 0.4% | 9.07 ± 0.3% | not timed | not timed | 395.53 ± 0.1% | | 1.00 | 1.76 | 43.78 |
| wild/caddy/caddy | 6 | 418.61 ± 2.8% | not timed | not timed | 250.29 ± 0.1% | 67.90 ± 11.4% | not timed | not timed | 418.08 ± 9.4% | | 1.00 | 1.67 | 6.16 |
| wild/dot-star-capture/rust-src-tools | 6 | 1058.37 ± 0.9% | not timed | not timed | 343.90 ± 0.3% | 13.52 ± 0.1% | not timed | not timed | 1059.52 ± 0.8% | | 1.00 | 3.08 | 78.29 |
| wild/ruff/noqa | 84 | 443.63 ± 0.1% | not timed | not timed | 476.20 ± 0.1% | 19.60 ± 2.1% | not timed | not timed | 444.06 ± 0.2% | | 1.00 | 0.93 | 22.63 |
| wild/ruff/unnecessary-coding-comment | 16 | 978.41 ± 0.4% | not timed | not timed | 706.00 ± 0.2% | 136.91 ± 12.8% | not timed | not timed | 980.25 ± 0.4% | | 1.00 | 1.39 | 7.15 |
| wild/ruff/string-quote-prefix | 2972 | 1411.61 ± 0.7% | not timed | not timed | 503.02 ± 0.2% | 377.77 ± 30.5% | not timed | not timed | 1410.81 ± 0.6% | | 1.00 | 2.81 | 3.74 |
| wild/ruff/space-around-operator | 1224378 | 225.10 ± 2.0% | not timed | not timed | 187.39 ± 0.0% | 18.18 ± 2.0% | not timed | not timed | 226.43 ± 1.7% | | 0.99 | 1.20 | 12.38 |
| wild/ruff/shebang | 282 | 1020.57 ± 0.5% | not timed | not timed | 329.50 ± 0.1% | 121.20 ± 9.7% | not timed | not timed | 1020.51 ± 0.4% | | 1.00 | 3.10 | 8.42 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13547.01 ± 0.3% | not timed | not timed | 13897.09 ± 0.1% | 6906.21 ± 0.6% | not timed | not timed | 13530.64 ± 0.2% | | 1.00 | 0.97 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12868.14 ± 0.3% | not timed | not timed | 13540.10 ± 0.4% | 6401.30 ± 0.5% | not timed | not timed | 12846.88 ± 0.3% | | 1.00 | 0.95 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12685.09 ± 0.2% | not timed | not timed | 13707.34 ± 0.6% | 6633.51 ± 36.9% | not timed | not timed | 12652.10 ± 5.1% | | 1.00 | 0.93 | 1.91 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9745.90 ± 0.2% | not timed | not timed | 13713.29 ± 0.3% | 6776.49 ± 0.6% | not timed | not timed | 9761.75 ± 0.2% | | 1.00 | 0.71 | 1.44 |
| wild/url/search | 234965 | 464.33 ± 0.9% | not timed | not timed | 65.70 ± 0.5% | 2.21 ± 0.7% | not timed | not timed | 465.06 ± 0.7% | | 1.00 | 7.07 | 209.74 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 1.8% | not timed | not timed | 0.01 ± 1.7% | 0.01 ± 19.8% | not timed | not timed | 0.03 ± 1.7% | | 1.00 | 3.05 | 4.03 |
| dictionary/compile/english-15 | 1 | 0.34 ± 25.8% | not timed | not timed | 0.07 ± 0.3% | 0.11 ± 9.1% | not timed | not timed | 0.34 ± 1.1% | | 1.00 | 4.93 | 3.25 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 1.6% | not timed | not timed | 0.02 ± 0.5% | 35.32 ± 12.3% | not timed | not timed | 0.23 ± 3.4% | | 0.99 | 12.17 | 0.0066 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.63 ± 4.6% | not timed | not timed | 11.55 ± 0.2% | 53.91 ± 20.3% | not timed | not timed | 47.94 ± 2.6% | | 0.99 | 4.12 | 0.88 |
| reported/i787-keywords/compile | 1 | 36.34 ± 3.3% | not timed | not timed | 2.12 ± 0.5% | 17.31 ± 24.2% | not timed | not timed | 36.13 ± 5.5% | | 1.01 | 17.11 | 2.10 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 422.76 ± 2.8% | not timed | not timed | 123.70 ± 0.2% | 560.38 ± 23.2% | not timed | not timed | 430.29 ± 3.6% | | 0.98 | 3.42 | 0.75 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 47.86 ± 2.3% | not timed | not timed | 4.11 ± 0.4% | 43.78 ± 14.8% | not timed | not timed | 48.48 ± 1.8% | | 0.99 | 11.63 | 1.09 |
| unicode/compile/one-letter | 53 | 6.55 ± 12.7% | not timed | not timed | 4.53 ± 0.6% | 65.69 ± 2.0% | not timed | not timed | 6.59 ± 13.4% | | 0.99 | 1.45 | 0.0998 |
| unicode/compile/fifty-letters | 1 | 1.03 ± 16.2% | not timed | not timed | 0.10 ± 0.2% | 68.14 ± 14.6% | not timed | not timed | 1.06 ± 16.5% | | 0.97 | 10.31 | 0.0151 |
| unicode/compile/fifty-letters-ascii | 1 | 243.54 ± 5.2% | not timed | not timed | 52.77 ± 0.6% | 183.73 ± 14.9% | not timed | not timed | 247.94 ± 3.5% | | 0.98 | 4.61 | 1.33 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 375.95 ± 22.0% | not timed | not timed | 46.48 ± 0.1% | 686.92 ± 10.5% | not timed | not timed | 376.95 ± 2.6% | | 1.00 | 8.09 | 0.55 |
| unicode/compile/match-every-line-ascii | 4 | 677.48 ± 23.1% | not timed | not timed | 144.70 ± 0.2% | 670.52 ± 16.9% | not timed | not timed | 692.09 ± 20.1% | | 0.98 | 4.68 | 1.01 |
| unicode/compile/negated-class-matches-codepoint | 1 | 339.44 ± 7.1% | not timed | not timed | 51.53 ± 0.3% | 1262.44 ± 27.4% | not timed | not timed | 340.51 ± 0.9% | | 1.00 | 6.59 | 0.27 |
| wild/bibleref/compile | 3 | 5.89 ± 5.4% | not timed | not timed | 1.93 ± 1.0% | 31.79 ± 20.7% | not timed | not timed | 5.92 ± 20.5% | | 0.99 | 3.06 | 0.19 |
| wild/url/compile | 1 | 0.53 ± 10.9% | not timed | not timed | 0.14 ± 0.9% | 0.43 ± 29.2% | not timed | not timed | 0.53 ± 24.0% | | 1.00 | 3.66 | 1.23 |

