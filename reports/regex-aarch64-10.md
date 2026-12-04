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
| literal: a word | 217 | 18822.77 ± 2.5% | 10722.79 ± 0.6% | 28.62 ± 0.6% | 17529.83 ± 1.4% | 9096.12 ± 7.3% | 17.35 ± 0.2% | 86.19 ± 0.2% | 18715.45 ± 1.9% | 1.76 | 1.01 | 1.07 | 2.07 |
| literal: a word that is not there | 0 | 20775.05 ± 4.4% | 9813.53 ± 0.7% | 28.68 ± 0.1% | 19116.54 ± 20.1% | 26955.29 ± 2.9% | 17.05 ± 0.3% | 82.46 ± 0.3% | 20723.06 ± 23.6% | 2.12 | 1.00 | 1.09 | 0.77 |
| literal: one of four words | 661 | 6361.93 ± 0.3% | 1780.42 ± 0.3% | 15.43 ± 0.4% | 3936.15 ± 0.2% | 21.80 ± 0.1% | 5.37 ± 0.2% | 6.74 ± 0.4% | 6380.60 ± 0.5% | 3.57 | 1.00 | 1.62 | 291.83 |
| literal: a word in any case | 217 | 14089.68 ± 1.3% | 1910.19 ± 0.2% | 21.64 ± 0.6% | 3962.13 ± 0.2% | 37.94 ± 0.7% | refused | differs | 14128.01 ± 0.5% | 7.38 | 1.00 | 3.56 | 371.34 |
| literal: an href attribute | 33 | 15691.71 ± 1.2% | 616.76 ± 0.1% | 26.59 ± 0.4% | 16753.06 ± 1.6% | 2241.12 ± 0.3% | 12.76 ± 1.2% | 75.27 ± 0.6% | 15557.58 ± 1.4% | 25.44 | 1.01 | 0.94 | 7.00 |
| literal: a word, second text | 123 | 19020.09 ± 1.0% | 4556.90 ± 0.4% | 28.05 ± 0.7% | 17541.46 ± 2.8% | 7440.07 ± 4.9% | 20.10 ± 0.2% | 70.22 ± 0.2% | 18874.91 ± 2.5% | 4.17 | 1.01 | 1.08 | 2.56 |
| class: two capitalized words | 1331 | 1153.55 ± 0.4% | 607.69 ± 0.1% | 26.67 ± 0.4% | 584.76 ± 0.4% | 40.43 ± 12.1% | 14.78 ± 0.3% | 69.02 ± 0.4% | 1153.17 ± 0.6% | 1.90 | 1.00 | 1.97 | 28.53 |
| class: a word that ends in ing | 3399 | 579.95 ± 0.2% | 579.57 ± 0.3% | 18.61 ± 0.1% | 547.66 ± 0.1% | 29.55 ± 7.9% | 8.14 ± 0.2% | 18.46 ± 0.3% | 580.73 ± 0.3% | 1.00 | 1.00 | 1.06 | 19.63 |
| class: a word in capitals | 2332 | 1535.53 ± 0.3% | 610.30 ± 0.2% | 27.98 ± 0.7% | 576.76 ± 0.2% | 43.47 ± 17.0% | 17.07 ± 0.2% | 83.79 ± 0.5% | 1534.94 ± 0.3% | 2.52 | 1.00 | 2.66 | 35.33 |
| class: a number | 8288 | 2621.46 ± 0.5% | 839.36 ± 0.1% | 27.79 ± 0.4% | 1729.60 ± 0.3% | 42.16 ± 16.4% | 0.55 ± 0.2% | 57.37 ± 0.4% | 2622.46 ± 0.8% | 3.12 | 1.00 | 1.52 | 62.17 |
| class: two capitalized words, second text | 5359 | 525.19 ± 0.2% | 530.92 ± 0.2% | 24.11 ± 0.3% | 484.63 ± 0.1% | 35.29 ± 14.2% | 17.13 ± 0.3% | 64.09 ± 0.2% | 523.58 ± 0.4% | 0.99 | 1.00 | 1.08 | 14.88 |
| other: a word between two words | 6104 | 780.04 ± 0.4% | 602.02 ± 0.4% | 24.23 ± 0.3% | 734.10 ± 0.2% | 111.73 ± 17.4% | 11.23 ± 0.5% | 69.61 ± 0.2% | 779.56 ± 0.3% | 1.30 | 1.00 | 1.06 | 6.98 |
| other: a number before a unit, second text | 1481 | 6084.48 ± 1.2% | 1142.20 ± 0.1% | 27.01 ± 0.8% | 5621.24 ± 0.9% | 40.64 ± 0.1% | 18.20 ± 0.3% | 67.36 ± 0.3% | 6061.84 ± 0.4% | 5.33 | 1.00 | 1.08 | 149.70 |
| other: a heading's start tag | 110 | 13814.40 ± 0.8% | 748.34 ± 0.1% | 27.48 ± 0.4% | 1705.86 ± 0.4% | 1572.98 ± 4.6% | 15.99 ± 0.5% | 89.73 ± 0.2% | 13962.77 ± 2.4% | 18.46 | 0.99 | 8.10 | 8.78 |
| other: a whole word | 217 | 16045.04 ± 3.5% | 607.70 ± 0.1% | 28.85 ± 0.2% | 14440.83 ± 2.3% | 49.39 ± 0.4% | 13.13 ± 0.3% | 56.12 ± 0.5% | 15918.75 ± 3.1% | 26.40 | 1.01 | 1.11 | 324.88 |
| other: a line's first word, second text | 3716 | 2554.91 ± 1.4% | 597.46 ± 0.2% | 30.53 ± 0.5% | 1723.95 ± 0.3% | 62.49 ± 3.0% | refused | refused | 2566.47 ± 1.0% | 4.28 | 1.00 | 1.48 | 40.88 |
| other: fourteen octets before an x | 87 | 20619.80 ± 5.6% | 240.69 ± 0.6% | 7.51 ± 0.2% | 4002.60 ± 0.5% | 10.64 ± 0.2% | differs | 17.84 ± 0.1% | 20466.70 ± 5.5% | 85.67 | 1.01 | 5.15 | 1938.31 |
| other: a Greek word | 21815 | 528.66 ± 0.4% | 420.16 ± 0.1% | 38.18 ± 0.2% | 289.04 ± 0.2% | 44.58 ± 12.0% | differs | refused | 531.04 ± 0.9% | 1.26 | 1.00 | 1.83 | 11.86 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.65 ± 0.2% | 29.68 ± 0.3% | 1.01 ± 0.2% | 19.74 ± 0.4% | 2.76 ± 0.8% | differs | 4.04 ± 0.2% | 29.66 ± 0.2% | 1.00 | 1.00 | 1.50 | 10.73 |
| a UUID | 32895 | 24.16 ± 0.2% | 24.16 ± 0.1% | 0.83 ± 0.2% | 15.15 ± 0.5% | 3.11 ± 0.3% | 0.73 ± 0.3% | 3.63 ± 0.4% | 24.18 ± 0.2% | 1.00 | 1.00 | 1.60 | 7.78 |
| an IPv4 address | 33176 | 39.09 ± 0.2% | 39.17 ± 0.2% | 2.30 ± 0.3% | 29.13 ± 0.3% | 6.65 ± 0.2% | differs | 4.14 ± 0.2% | 39.15 ± 0.1% | 1.00 | 1.00 | 1.34 | 5.88 |
| a date and time | 32954 | 34.19 ± 0.3% | 34.13 ± 0.2% | 1.61 ± 0.2% | 21.68 ± 0.9% | 7.04 ± 0.1% | 1.26 ± 0.1% | 7.16 ± 0.1% | 34.11 ± 0.3% | 1.00 | 1.00 | 1.58 | 4.86 |
| a field path | 32606 | 33.00 ± 0.3% | 33.04 ± 0.6% | 1.14 ± 0.1% | 23.15 ± 0.4% | 3.49 ± 0.8% | differs | 2.96 ± 0.3% | 33.01 ± 0.4% | 1.00 | 1.00 | 1.43 | 9.46 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.04 ± 0.3% | 11.02 ± 0.2% | 11.05 ± 0.4% | 11.54 ± 0.2% | 5.00 ± 1.2% | 0.94 ± 0.5% | none | 11.00 ± 0.4% | 1.00 | 1.00 | 0.96 | 2.21 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 221.61 ± 0.3% | 221.69 ± 0.3% | 260.01 ± 0.3% | 87.61 ± 1.3% | 220.22 ± 1.3% | 469.86 ± 3.0% | 3822.20 ± 0.9% | 222.02 ± 0.5% | 1.00 | 1.00 | 2.53 | 1.01 |
| a UUID | 62 | 152.72 ± 0.8% | 153.18 ± 0.3% | 170.60 ± 0.4% | 46.13 ± 0.6% | 98.89 ± 0.8% | 182.57 ± 3.3% | 4340.34 ± 0.7% | 153.55 ± 0.2% | 1.00 | 0.99 | 3.31 | 1.54 |
| an IPv4 address | 29 | 407.30 ± 0.6% | 408.13 ± 0.3% | 560.58 ± 0.6% | 76.60 ± 0.6% | 131.45 ± 0.5% | 294.44 ± 0.7% | 7659.07 ± 0.1% | 407.14 ± 0.4% | 1.00 | 1.00 | 5.32 | 3.10 |
| a date and time | 56 | 279.26 ± 0.3% | 279.39 ± 0.2% | 342.45 ± 0.3% | 72.13 ± 0.3% | 137.72 ± 1.3% | 321.63 ± 1.0% | 4912.13 ± 0.7% | 279.46 ± 0.5% | 1.00 | 1.00 | 3.87 | 2.03 |
| a field path | 39 | 224.48 ± 0.6% | 224.47 ± 0.3% | 263.59 ± 0.3% | 80.19 ± 1.3% | 206.73 ± 0.9% | 485.50 ± 1.1% | 4912.97 ± 1.2% | 224.21 ± 1.1% | 1.00 | 1.00 | 2.80 | 1.09 |
| literal: a word | 7 | 560.49 ± 1.1% | 601.39 ± 0.7% | 985.91 ± 0.4% | 521.33 ± 0.2% | 615.64 ± 17.9% | 930.37 ± 0.4% | 30783.05 ± 0.5% | 560.88 ± 0.5% | 0.93 | 1.00 | 1.08 | 0.91 |
| literal: a word that is not there | 8 | 534.58 ± 0.4% | 574.93 ± 0.4% | 934.39 ± 0.4% | 468.42 ± 0.3% | 606.22 ± 1.3% | 882.93 ± 0.4% | 29612.08 ± 0.1% | 534.10 ± 0.3% | 0.93 | 1.00 | 1.14 | 0.88 |
| literal: one of four words | 26 | 230.92 ± 0.1% | 350.51 ± 0.3% | 457.72 ± 0.8% | 49.57 ± 1.3% | 242.68 ± 3.7% | 354.67 ± 0.4% | 15998.48 ± 0.5% | 230.96 ± 0.4% | 0.66 | 1.00 | 4.66 | 0.95 |
| literal: a word in any case | 11 | 424.37 ± 0.6% | 451.59 ± 0.3% | 647.42 ± 0.2% | 15.59 ± 0.2% | 651.01 ± 3.0% | refused | 23663.93 ± 0.3% | 424.53 ± 0.2% | 0.94 | 1.00 | 27.22 | 0.65 |
| literal: an href attribute | 12 | 297.48 ± 0.4% | 306.74 ± 0.1% | 386.04 ± 0.5% | 45.33 ± 0.4% | 498.88 ± 1.5% | 772.84 ± 0.3% | 22410.35 ± 0.3% | 298.13 ± 0.6% | 0.97 | 1.00 | 6.56 | 0.60 |
| literal: a word, second text | 10 | 490.53 ± 0.5% | 533.86 ± 0.5% | 829.73 ± 0.5% | 417.41 ± 0.3% | 537.58 ± 1.7% | 798.69 ± 0.3% | 27713.69 ± 0.1% | 490.64 ± 0.5% | 0.92 | 1.00 | 1.18 | 0.91 |
| class: two capitalized words | 23 | 425.03 ± 0.6% | 451.25 ± 0.7% | 642.94 ± 1.0% | 101.21 ± 0.2% | 499.90 ± 0.9% | 749.77 ± 1.8% | 6506.85 ± 0.5% | 425.04 ± 0.3% | 0.94 | 1.00 | 4.20 | 0.85 |
| class: a word that ends in ing | 9 | 523.23 ± 0.3% | 582.96 ± 0.2% | 966.06 ± 0.2% | 133.08 ± 0.4% | 756.41 ± 1.5% | 1093.47 ± 2.8% | 16151.04 ± 0.7% | 523.33 ± 0.3% | 0.90 | 1.00 | 3.93 | 0.69 |
| class: a word in capitals | 16 | 497.52 ± 0.2% | 533.58 ± 0.5% | 836.94 ± 0.3% | 134.51 ± 1.2% | 750.24 ± 1.0% | 997.47 ± 1.0% | 8593.46 ± 0.7% | 497.86 ± 0.2% | 0.93 | 1.00 | 3.70 | 0.66 |
| class: a number | 6 | 627.32 ± 0.1% | 685.51 ± 0.5% | 1257.24 ± 0.1% | 41.11 ± 3.4% | 1407.43 ± 1.1% | 1822.68 ± 1.0% | 23353.31 ± 0.2% | 627.20 ± 0.1% | 0.92 | 1.00 | 15.26 | 0.45 |
| class: two capitalized words, second text | 23 | 425.45 ± 0.3% | 452.11 ± 0.1% | 642.60 ± 0.3% | 102.34 ± 0.9% | 504.67 ± 3.3% | 757.81 ± 0.6% | 6496.48 ± 0.9% | 424.98 ± 0.5% | 0.94 | 1.00 | 4.16 | 0.84 |
| other: a word between two words | 13 | 482.85 ± 0.3% | 500.38 ± 0.2% | 745.86 ± 0.1% | 133.97 ± 0.6% | 505.23 ± 1.4% | 793.58 ± 0.6% | 14903.33 ± 0.2% | 483.20 ± 0.1% | 0.96 | 1.00 | 3.60 | 0.96 |
| other: a number before a unit, second text | 15 | 387.46 ± 0.3% | 423.99 ± 0.7% | 596.58 ± 0.5% | 38.81 ± 0.3% | 635.71 ± 1.4% | 875.50 ± 0.6% | 14635.59 ± 1.7% | 387.60 ± 0.3% | 0.91 | 1.00 | 9.98 | 0.61 |
| other: a heading's start tag | 13 | 316.39 ± 0.3% | 321.60 ± 0.4% | 408.37 ± 0.3% | 44.04 ± 0.4% | 628.71 ± 0.9% | 856.05 ± 0.6% | 18580.93 ± 0.4% | 316.55 ± 0.5% | 0.98 | 1.00 | 7.18 | 0.50 |
| other: a whole word | 11 | 505.80 ± 0.4% | 536.26 ± 0.2% | 830.04 ± 0.1% | 121.37 ± 0.3% | 568.30 ± 2.1% | 819.22 ± 0.4% | 27410.80 ± 0.7% | 506.14 ± 0.3% | 0.94 | 1.00 | 4.17 | 0.89 |
| other: a line's first word, second text | 17 | 489.69 ± 0.7% | 520.83 ± 0.1% | 802.70 ± 0.5% | 128.48 ± 0.2% | 709.30 ± 1.2% | refused | refused | 490.84 ± 0.3% | 0.94 | 1.00 | 3.81 | 0.69 |
| other: fourteen octets before an x | 16 | 101.78 ± 0.2% | 145.42 ± 0.1% | 163.74 ± 0.5% | 15.08 ± 0.2% | 454.48 ± 1.7% | 412.03 ± 0.6% | 12956.41 ± 0.1% | 101.59 ± 0.5% | 0.70 | 1.00 | 6.75 | 0.22 |
| other: a Greek word | 8 | 447.84 ± 0.4% | 585.71 ± 0.5% | 992.75 ± 0.6% | 59.04 ± 0.4% | 1386.53 ± 1.1% | 1785.61 ± 0.5% | refused | 448.20 ± 0.3% | 0.76 | 1.00 | 7.59 | 0.32 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 16977.47 ± 0.7% | not timed | not timed | 16004.49 ± 1.7% | 2114.61 ± 13.0% | not timed | not timed | 17010.11 ± 1.5% | | 1.00 | 1.06 | 8.03 |
| 01-literal/sherlock-casei-en | 522 | 11738.86 ± 3.4% | not timed | not timed | 3589.31 ± 0.2% | 32.52 ± 0.2% | not timed | not timed | 11768.25 ± 1.7% | | 1.00 | 3.27 | 360.98 |
| 01-literal/sherlock-ru | 724 | 17997.41 ± 0.4% | not timed | not timed | 17259.69 ± 0.6% | 1542.09 ± 9.8% | not timed | not timed | 18009.55 ± 0.3% | | 1.00 | 1.04 | 11.67 |
| 01-literal/sherlock-casei-ru | 746 | 6155.15 ± 0.4% | not timed | not timed | 3328.20 ± 0.5% | 31.81 ± 0.2% | not timed | not timed | 6144.58 ± 0.4% | | 1.00 | 1.85 | 193.47 |
| 01-literal/sherlock-zh | 30 | 18007.43 ± 0.8% | not timed | not timed | 18229.29 ± 1.4% | 2540.85 ± 6.4% | not timed | not timed | 17865.08 ± 0.4% | | 1.01 | 0.99 | 7.09 |
| 02-literal-alternate/sherlock-en | 714 | 6092.04 ± 0.5% | not timed | not timed | 3929.78 ± 0.2% | 16.59 ± 0.1% | not timed | not timed | 6089.77 ± 0.3% | | 1.00 | 1.55 | 367.11 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1959.92 ± 1.3% | not timed | not timed | 696.14 ± 0.2% | 11.01 ± 0.3% | not timed | not timed | 1968.10 ± 1.4% | | 1.00 | 2.82 | 177.99 |
| 02-literal-alternate/sherlock-ru | 899 | 5532.85 ± 0.1% | not timed | not timed | 3246.36 ± 0.1% | 22.17 ± 0.2% | not timed | not timed | 5533.81 ± 0.1% | | 1.00 | 1.70 | 249.62 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2041.95 ± 1.9% | not timed | not timed | 1228.17 ± 0.3% | 9.13 ± 2.5% | not timed | not timed | 2048.16 ± 0.4% | | 1.00 | 1.66 | 223.59 |
| 02-literal-alternate/sherlock-zh | 207 | 7299.60 ± 0.3% | not timed | not timed | 4155.11 ± 0.1% | 31.41 ± 0.1% | not timed | not timed | 7291.02 ± 0.5% | | 1.00 | 1.76 | 232.37 |
| 03-date/ascii | 111817 | 131.86 ± 1.1% | not timed | not timed | 96.10 ± 0.1% | 0.20 ± 1.5% | not timed | not timed | 132.09 ± 0.7% | | 1.00 | 1.37 | 649.66 |
| 04-ruff-noqa/real | 84 | 441.13 ± 0.1% | not timed | not timed | 466.99 ± 0.1% | 19.50 ± 1.0% | not timed | not timed | 440.78 ± 0.2% | | 1.00 | 0.94 | 22.62 |
| 04-ruff-noqa/tweaked | 44 | 835.44 ± 0.2% | not timed | not timed | 463.03 ± 0.2% | 368.84 ± 0.3% | not timed | not timed | 832.30 ± 0.2% | | 1.00 | 1.80 | 2.27 |
| 05-lexer-veryl/single | 124800 | 5.22 ± 0.3% | not timed | not timed | 5.18 ± 0.2% | 0.20 ± 5.5% | not timed | not timed | 5.43 ± 1.6% | | 0.96 | 1.01 | 25.64 |
| 06-cloud-flare-redos/original | 107 | 444.59 ± 0.2% | not timed | not timed | 215.64 ± 0.0% | 24.89 ± 0.1% | not timed | not timed | 444.64 ± 0.2% | | 1.00 | 2.06 | 17.87 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.53 ± 0.1% | not timed | not timed | 228.28 ± 0.1% | 26.69 ± 0.1% | not timed | not timed | 445.88 ± 0.2% | | 1.00 | 1.96 | 16.73 |
| 06-cloud-flare-redos/simplified-long | 10000 | 626.96 ± 0.1% | not timed | not timed | 255.68 ± 0.3% | 28.77 ± 0.3% | not timed | not timed | 627.25 ± 0.1% | | 1.00 | 2.45 | 21.79 |
| 07-unicode-character-data/parse-line | 558784 | 233.67 ± 0.5% | not timed | not timed | 178.55 ± 0.2% | 42.80 ± 7.3% | not timed | not timed | 233.12 ± 2.3% | | 1.00 | 1.31 | 5.46 |
| 08-words/all-english | 56691 | 124.66 ± 0.3% | not timed | not timed | 83.02 ± 0.1% | 13.08 ± 10.2% | not timed | not timed | 125.48 ± 0.6% | | 0.99 | 1.50 | 9.53 |
| 08-words/long-english | 839 | 621.40 ± 0.2% | not timed | not timed | 595.01 ± 0.1% | 32.44 ± 0.4% | not timed | not timed | 623.82 ± 0.2% | | 1.00 | 1.04 | 19.15 |
| 09-aws-keys/full | 0 | 990.46 ± 0.2% | not timed | not timed | 479.83 ± 0.2% | 64.67 ± 0.2% | not timed | not timed | 988.76 ± 0.2% | | 1.00 | 2.06 | 15.32 |
| 09-aws-keys/quick | 0 | 965.76 ± 0.2% | not timed | not timed | 989.39 ± 0.2% | 423.10 ± 0.6% | not timed | not timed | 966.77 ± 0.2% | | 1.00 | 0.98 | 2.28 |
| 10-bounded-repeat/letters-en | 1833 | 580.99 ± 2.6% | not timed | not timed | 517.78 ± 0.6% | 19.54 ± 0.3% | not timed | not timed | 579.49 ± 0.9% | | 1.00 | 1.12 | 29.73 |
| 10-bounded-repeat/letters-ru | 3475 | 503.69 ± 1.6% | not timed | not timed | 478.89 ± 0.1% | 23.64 ± 5.8% | not timed | not timed | 503.01 ± 1.3% | | 1.00 | 1.05 | 21.31 |
| 10-bounded-repeat/context | 53 | 107.41 ± 3.9% | not timed | not timed | 65.98 ± 0.6% | 19.82 ± 0.1% | not timed | not timed | 107.62 ± 1.9% | | 1.00 | 1.63 | 5.42 |
| 10-bounded-repeat/capitals | 11 | 635.02 ± 8.8% | not timed | not timed | 618.05 ± 0.1% | 36.53 ± 0.1% | not timed | not timed | 633.82 ± 8.3% | | 1.00 | 1.03 | 17.39 |
| 11-unstructured-to-json/extract | 600 | 89.54 ± 0.6% | not timed | not timed | 77.18 ± 0.1% | 49.03 ± 1.7% | not timed | not timed | 89.76 ± 2.0% | | 1.00 | 1.16 | 1.83 |
| 12-dictionary/single | 1 | 559.60 ± 1.4% | not timed | not timed | 560.93 ± 0.2% | 0.40 ± 0.2% | not timed | not timed | 559.26 ± 2.3% | | 1.00 | 1.00 | 1408.28 |
| 14-quadratic/1x | 100 | 22.48 ± 1.9% | not timed | not timed | 9.99 ± 0.2% | 0.97 ± 2.7% | not timed | not timed | 22.57 ± 0.9% | | 1.00 | 2.25 | 23.28 |
| 14-quadratic/2x | 200 | 19.94 ± 0.7% | not timed | not timed | 5.51 ± 0.2% | 0.53 ± 0.7% | not timed | not timed | 19.96 ± 0.9% | | 1.00 | 3.62 | 37.41 |
| 14-quadratic/10x | 1000 | 12.43 ± 0.4% | not timed | not timed | 1.21 ± 0.4% | 0.11 ± 1.4% | not timed | not timed | 12.40 ± 0.4% | | 1.00 | 10.26 | 108.17 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.08 ± 0.9% | not timed | not timed | 0.34 ± 0.6% | 0.55 ± 2.0% | not timed | not timed | 1.08 ± 1.2% | | 1.00 | 3.16 | 1.98 |
| 04-ruff-noqa/compile-real | 1 | 107.63 ± 0.3% | not timed | not timed | 13.78 ± 0.1% | 140.85 ± 2.9% | not timed | not timed | 107.84 ± 0.8% | | 1.00 | 7.81 | 0.76 |
| 05-lexer-veryl/compile-single | 1 | 14.36 ± 1.3% | not timed | not timed | 2.56 ± 0.7% | 6.38 ± 2.1% | not timed | not timed | 14.36 ± 0.5% | | 1.00 | 5.62 | 2.25 |
| 07-unicode-character-data/compile | 1 | 117.88 ± 1.2% | not timed | not timed | 25.89 ± 0.5% | 36.09 ± 2.4% | not timed | not timed | 118.40 ± 2.2% | | 1.00 | 4.55 | 3.27 |
| 09-aws-keys/compile-full | 1 | 53.88 ± 1.3% | not timed | not timed | 8.28 ± 0.4% | 23.23 ± 1.7% | not timed | not timed | 53.97 ± 0.5% | | 1.00 | 6.51 | 2.32 |
| 09-aws-keys/compile-quick | 1 | 187.10 ± 0.3% | not timed | not timed | 46.75 ± 0.1% | 133.56 ± 2.0% | not timed | not timed | 187.56 ± 0.3% | | 1.00 | 4.00 | 1.40 |
| 10-bounded-repeat/compile-context | 1 | 63.36 ± 1.6% | not timed | not timed | 11.14 ± 0.2% | 15.95 ± 2.5% | not timed | not timed | 63.44 ± 2.1% | | 1.00 | 5.69 | 3.97 |
| 10-bounded-repeat/compile-capitals | 1 | 77.85 ± 2.2% | not timed | not timed | 8.09 ± 0.4% | 23.61 ± 2.0% | not timed | not timed | 78.31 ± 2.3% | | 0.99 | 9.63 | 3.30 |
| 11-unstructured-to-json/compile | 1 | 179.34 ± 1.0% | not timed | not timed | 40.80 ± 0.5% | 68.62 ± 2.7% | not timed | not timed | 180.37 ± 0.4% | | 0.99 | 4.40 | 2.61 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.1% | not timed | not timed | 0.07 ± 0.4% | 0.09 ± 8.8% | not timed | not timed | 0.35 ± 3.0% | | 1.00 | 5.00 | 3.77 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.55 ± 6.4% | not timed | not timed | 6.56 ± 0.1% | 0.58 ± 21.0% | not timed | not timed | 7.71 ± 2.2% | | 0.98 | 1.15 | 13.03 |
| dictionary/search/english-10 | 690 | 430.62 ± 7.1% | not timed | not timed | 166.04 ± 0.9% | 0.00 ± 0.0% | not timed | not timed | 420.98 ± 8.3% | | 1.02 | 2.59 | 167924.73 |
| dictionary/search/english-15 | 15 | 564.24 ± 1.5% | not timed | not timed | 560.53 ± 0.0% | 0.37 ± 0.1% | not timed | not timed | 566.11 ± 1.6% | | 1.00 | 1.01 | 1543.10 |
| folly/awyer-inn-busted | 1 | 21491.04 ± 0.1% | not timed | not timed | 129.41 ± 0.1% | 43.79 ± 0.2% | not timed | not timed | 21503.01 ± 0.1% | | 1.00 | 166.07 | 490.80 |
| folly/literal-never-match-rare | 0 | 21050.62 ± 1.1% | not timed | not timed | 19926.05 ± 0.3% | 40897.10 ± 0.3% | not timed | not timed | 21105.34 ± 0.3% | | 1.00 | 1.06 | 0.51 |
| folly/literal-never-match-frequent | 0 | 12798.59 ± 3.6% | not timed | not timed | 19865.98 ± 0.2% | 2180.72 ± 1.3% | not timed | not timed | 12809.16 ± 3.1% | | 1.00 | 0.64 | 5.87 |
| folly/literal-never-match-tricksy | 1 | 8871.72 ± 0.6% | not timed | not timed | 4409.62 ± 0.1% | 3042.26 ± 1.4% | not timed | not timed | 8863.74 ± 0.4% | | 1.00 | 2.01 | 2.92 |
| grep/every-line | 239963 | 1301.69 ± 0.4% | not timed | not timed | 953.80 ± 0.6% | 387.93 ± 18.3% | not timed | not timed | 1307.27 ± 0.4% | | 1.00 | 1.36 | 3.36 |
| grep/long-words-ascii | 5073 | 525.52 ± 0.3% | not timed | not timed | 469.18 ± 0.2% | 46.14 ± 6.3% | not timed | not timed | 525.44 ± 0.3% | | 1.00 | 1.12 | 11.39 |
| imported/leipzig/twain | 811 | 19022.07 ± 5.4% | not timed | not timed | 19614.67 ± 0.4% | 11844.20 ± 11.2% | not timed | not timed | 19051.61 ± 0.8% | | 1.00 | 0.97 | 1.61 |
| imported/leipzig/twain-insensitive | 965 | 9704.80 ± 1.8% | not timed | not timed | 4244.21 ± 0.1% | 37.65 ± 0.4% | not timed | not timed | 9763.63 ± 0.9% | | 0.99 | 2.29 | 257.75 |
| imported/leipzig/shing | 1540 | 14298.73 ± 3.5% | not timed | not timed | 13317.98 ± 0.4% | 34.02 ± 0.1% | not timed | not timed | 14768.67 ± 4.5% | | 0.97 | 1.07 | 420.31 |
| imported/leipzig/huck-saw | 262 | 8301.69 ± 2.1% | not timed | not timed | 5596.40 ± 0.2% | 31.87 ± 0.2% | not timed | not timed | 8441.48 ± 3.1% | | 0.98 | 1.48 | 260.46 |
| imported/leipzig/word-ending-nn | 262 | 601.02 ± 1.2% | not timed | not timed | 614.87 ± 0.5% | 24.80 ± 0.2% | not timed | not timed | 605.32 ± 0.2% | | 0.99 | 0.98 | 24.23 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10125.57 ± 1.1% | not timed | not timed | 4407.43 ± 0.1% | 11.51 ± 0.1% | not timed | not timed | 10188.61 ± 1.6% | | 0.99 | 2.30 | 880.08 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7730.54 ± 3.0% | not timed | not timed | 5480.29 ± 0.2% | 16.82 ± 0.0% | not timed | not timed | 7918.16 ± 2.4% | | 0.98 | 1.41 | 459.64 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4166.43 ± 0.9% | not timed | not timed | 424.78 ± 0.3% | 11.11 ± 0.1% | not timed | not timed | 4195.31 ± 1.2% | | 0.99 | 9.81 | 375.13 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7291.72 ± 3.1% | not timed | not timed | 614.65 ± 0.1% | 11.06 ± 0.1% | not timed | not timed | 7496.50 ± 4.0% | | 0.97 | 11.86 | 659.54 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7102.63 ± 3.7% | not timed | not timed | 615.10 ± 0.1% | 9.73 ± 0.1% | not timed | not timed | 7351.44 ± 3.6% | | 0.97 | 11.55 | 730.27 |
| imported/leipzig/tom-river | 2 | 6476.08 ± 2.1% | not timed | not timed | 5140.60 ± 0.3% | 30.99 ± 0.1% | not timed | not timed | 6588.01 ± 2.3% | | 0.98 | 1.26 | 208.95 |
| imported/leipzig/ing | 78424 | 601.49 ± 0.6% | not timed | not timed | 570.96 ± 0.1% | 28.25 ± 3.2% | not timed | not timed | 601.37 ± 1.3% | | 1.00 | 1.05 | 21.29 |
| imported/leipzig/ing-whitespace | 55248 | 1939.00 ± 1.3% | not timed | not timed | 1967.47 ± 0.5% | 20.53 ± 2.9% | not timed | not timed | 1949.59 ± 0.6% | | 0.99 | 0.99 | 94.43 |
| imported/leipzig/awyer-inn | 209 | 6339.61 ± 1.0% | not timed | not timed | 4270.14 ± 0.1% | 22.69 ± 0.1% | not timed | not timed | 6397.11 ± 2.2% | | 0.99 | 1.48 | 279.36 |
| imported/leipzig/quotes-bounded | 8886 | 2398.56 ± 2.5% | not timed | not timed | 3024.49 ± 0.2% | 38.22 ± 0.1% | not timed | not timed | 2417.07 ± 1.1% | | 0.99 | 0.79 | 62.76 |
| imported/leipzig/non-ascii-alternate | 2 | 12782.81 ± 3.0% | not timed | not timed | 5660.62 ± 0.5% | 50.33 ± 0.1% | not timed | not timed | 13054.18 ± 2.4% | | 0.98 | 2.26 | 253.98 |
| imported/leipzig/math-symbols | 69 | 1973.82 ± 0.8% | not timed | not timed | 618.05 ± 0.2% | 36.42 ± 0.1% | not timed | not timed | 1976.59 ± 0.3% | | 1.00 | 3.19 | 54.19 |
| imported/leipzig/bounded-strings-ending-z | 0 | 564.50 ± 1.1% | not timed | not timed | 617.43 ± 0.1% | 22.48 ± 0.1% | not timed | not timed | 557.19 ± 0.4% | | 1.01 | 0.91 | 25.11 |
| imported/lh3lh3-reb/uri | 17549 | 909.70 ± 0.2% | not timed | not timed | 1075.10 ± 0.3% | 27.90 ± 2.1% | not timed | not timed | 910.01 ± 0.5% | | 1.00 | 0.85 | 32.60 |
| imported/lh3lh3-reb/email | 15057 | 1310.26 ± 0.1% | not timed | not timed | 1165.32 ± 0.2% | 30.87 ± 2.5% | not timed | not timed | 1314.80 ± 0.2% | | 1.00 | 1.12 | 42.45 |
| imported/lh3lh3-reb/date | 668 | 1092.04 ± 0.4% | not timed | not timed | 1035.64 ± 0.3% | 51.58 ± 3.9% | not timed | not timed | 1095.05 ± 0.3% | | 1.00 | 1.05 | 21.17 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 654.58 ± 1.9% | not timed | not timed | 422.41 ± 0.3% | 15.81 ± 1.3% | not timed | not timed | 654.08 ± 0.2% | | 1.00 | 1.55 | 41.40 |
| imported/mariomka/email | 92 | 23343.55 ± 0.9% | not timed | not timed | 29073.73 ± 1.6% | 32.78 ± 0.0% | not timed | not timed | 23378.12 ± 1.4% | | 1.00 | 0.80 | 712.15 |
| imported/mariomka/uri | 5301 | 5586.12 ± 0.9% | not timed | not timed | 5838.08 ± 0.2% | 32.66 ± 0.4% | not timed | not timed | 5611.74 ± 0.8% | | 1.00 | 0.96 | 171.05 |
| imported/mariomka/ip | 5 | 2586.58 ± 3.0% | not timed | not timed | 2957.21 ± 0.1% | 21.02 ± 0.2% | not timed | not timed | 2579.70 ± 3.3% | | 1.00 | 0.87 | 123.04 |
| imported/rsc/no-exponential | 0 | 595.79 ± 0.1% | not timed | not timed | 319.31 ± 0.1% | 23.85 ± 0.3% | not timed | not timed | 595.19 ± 0.1% | | 1.00 | 1.87 | 24.98 |
| imported/rsc/literal | 1 | 2390.39 ± 2.4% | not timed | not timed | 1467.39 ± 7.9% | 185.23 ± 17.6% | not timed | not timed | 2391.18 ± 3.5% | | 1.00 | 1.63 | 12.91 |
| imported/rsc/not-literal | 2 | 886.04 ± 2.9% | not timed | not timed | 718.83 ± 0.4% | 46.30 ± 8.9% | not timed | not timed | 889.01 ± 0.1% | | 1.00 | 1.23 | 19.14 |
| imported/rsc/match-class | 1 | 1740.89 ± 0.4% | not timed | not timed | 1641.92 ± 0.4% | 58.38 ± 7.2% | not timed | not timed | 1744.99 ± 3.1% | | 1.00 | 1.06 | 29.82 |
| imported/rsc/match-class-in-range | 1 | 1744.56 ± 0.5% | not timed | not timed | 2294.98 ± 5.9% | 60.04 ± 6.4% | not timed | not timed | 1733.34 ± 2.4% | | 1.01 | 0.76 | 29.06 |
| imported/rsc/match-class-unicode | 1 | 556.60 ± 0.2% | not timed | not timed | 509.15 ± 0.1% | 72.64 ± 0.2% | not timed | not timed | 557.01 ± 0.2% | | 1.00 | 1.09 | 7.66 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1440.92 ± 0.3% | not timed | not timed | 938.47 ± 0.1% | 228.01 ± 0.9% | not timed | not timed | 1436.58 ± 0.2% | | 1.00 | 1.54 | 6.32 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21565.57 ± 0.1% | not timed | not timed | 14169.51 ± 0.0% | 3418.57 ± 0.7% | not timed | not timed | 21602.50 ± 0.1% | | 1.00 | 1.52 | 6.31 |
| imported/rsc/anchored-literal-short-match | 4 | 704.99 ± 1.8% | not timed | not timed | 482.50 ± 0.3% | 82.88 ± 6.2% | not timed | not timed | 716.45 ± 5.6% | | 0.98 | 1.46 | 8.51 |
| imported/rsc/anchored-literal-long-match | 4 | 10736.47 ± 0.4% | not timed | not timed | 7229.92 ± 0.3% | 1218.70 ± 6.9% | not timed | not timed | 10784.62 ± 0.6% | | 1.00 | 1.49 | 8.81 |
| imported/rsc/one-pass-short | 17 | 415.48 ± 5.4% | not timed | not timed | 217.61 ± 0.3% | 29.97 ± 11.2% | not timed | not timed | 416.81 ± 2.0% | | 1.00 | 1.91 | 13.86 |
| imported/rsc/one-pass-short-not | 17 | 280.71 ± 3.0% | not timed | not timed | 224.79 ± 0.1% | 29.73 ± 10.8% | not timed | not timed | 280.16 ± 1.7% | | 1.00 | 1.25 | 9.44 |
| imported/rsc/one-pass-long-prefix | 26 | 378.73 ± 2.0% | not timed | not timed | 283.70 ± 0.2% | 102.36 ± 16.8% | not timed | not timed | 384.64 ± 7.1% | | 0.98 | 1.33 | 3.70 |
| imported/rsc/one-pass-long-prefix-not | 26 | 384.32 ± 2.0% | not timed | not timed | 284.04 ± 0.7% | 65.51 ± 19.5% | not timed | not timed | 385.49 ± 2.4% | | 1.00 | 1.35 | 5.87 |
| imported/rsc/long-needle1 | 31 | 21876.43 ± 0.2% | not timed | not timed | 20148.97 ± 0.1% | 3.76 ± 0.2% | not timed | not timed | 21864.68 ± 0.2% | | 1.00 | 1.09 | 5816.40 |
| imported/rsc/long-needle2 | 31 | 22073.51 ± 0.1% | not timed | not timed | 215.79 ± 0.2% | 3.77 ± 0.1% | not timed | not timed | 22063.95 ± 0.1% | | 1.00 | 102.29 | 5855.70 |
| imported/rsc/easy0-32 | 26 | 1385.43 ± 1.2% | not timed | not timed | 1515.37 ± 0.5% | 148.32 ± 14.8% | not timed | not timed | 1380.34 ± 1.4% | | 1.00 | 0.91 | 9.34 |
| imported/rsc/easy0-1k | 26 | 12898.76 ± 0.6% | not timed | not timed | 12453.13 ± 0.6% | 2297.62 ± 13.0% | not timed | not timed | 12849.45 ± 2.3% | | 1.00 | 1.04 | 5.61 |
| imported/rsc/easy0-32k | 26 | 22680.56 ± 1.3% | not timed | not timed | 20336.96 ± 0.1% | 18720.20 ± 17.1% | not timed | not timed | 22706.83 ± 0.4% | | 1.00 | 1.12 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21109.69 ± 3.3% | not timed | not timed | 19095.76 ± 3.0% | 36715.08 ± 2.6% | not timed | not timed | 20962.19 ± 4.6% | | 1.01 | 1.11 | 0.57 |
| imported/rsc/easy1-32 | 19 | 795.77 ± 2.1% | not timed | not timed | 621.99 ± 0.6% | 132.31 ± 16.9% | not timed | not timed | 814.22 ± 0.1% | | 0.98 | 1.28 | 6.01 |
| imported/rsc/easy1-1k | 19 | 16591.87 ± 8.9% | not timed | not timed | 12614.33 ± 0.2% | 2472.79 ± 17.3% | not timed | not timed | 16670.58 ± 0.1% | | 1.00 | 1.32 | 6.71 |
| imported/rsc/easy1-32k | 19 | 520270.50 ± 0.1% | not timed | not timed | 397859.43 ± 0.2% | 20539.51 ± 0.1% | not timed | not timed | 523637.84 ± 0.1% | | 0.99 | 1.31 | 25.33 |
| imported/rsc/easy1-1mb | 19 | 16684042.46 ± 0.1% | not timed | not timed | 12881916.88 ± 0.3% | 36679.95 ± 2.0% | not timed | not timed | 16763188.43 ± 0.3% | | 1.00 | 1.30 | 454.85 |
| imported/rsc/medium-32 | 27 | 780.34 ± 1.9% | not timed | not timed | 629.91 ± 0.5% | 69.81 ± 11.2% | not timed | not timed | 776.61 ± 0.5% | | 1.00 | 1.24 | 11.18 |
| imported/rsc/medium-1k | 27 | 13890.54 ± 1.8% | not timed | not timed | 11108.18 ± 0.3% | 70.86 ± 0.1% | not timed | not timed | 13846.05 ± 0.8% | | 1.00 | 1.25 | 196.04 |
| imported/rsc/medium-32k | 27 | 435653.79 ± 0.2% | not timed | not timed | 347525.06 ± 0.4% | 48.44 ± 0.2% | not timed | not timed | 432433.10 ± 0.5% | | 1.01 | 1.25 | 8993.79 |
| imported/rsc/medium-1mb | 27 | 13983342.55 ± 0.3% | not timed | not timed | 11192281.74 ± 0.2% | 48.61 ± 0.3% | not timed | not timed | 13840600.28 ± 0.6% | | 1.01 | 1.25 | 287669.75 |
| imported/rsc/hard-32 | 58 | 424.04 ± 0.2% | not timed | not timed | 365.27 ± 0.2% | 49.61 ± 10.6% | not timed | not timed | 425.33 ± 0.5% | | 1.00 | 1.16 | 8.55 |
| imported/rsc/hard-1k | 27 | 13627.93 ± 0.2% | not timed | not timed | 11558.37 ± 0.5% | 40.73 ± 0.1% | not timed | not timed | 13616.09 ± 0.4% | | 1.00 | 1.18 | 334.63 |
| imported/rsc/hard-32k | 27 | 425676.80 ± 0.1% | not timed | not timed | 360340.05 ± 0.1% | 29.30 ± 0.1% | not timed | not timed | 424517.81 ± 0.2% | | 1.00 | 1.18 | 14526.58 |
| imported/rsc/hard-1mb | 51 | 8476440.67 ± 0.2% | not timed | not timed | 7289796.06 ± 0.1% | 29.37 ± 0.1% | not timed | not timed | 8488762.77 ± 0.1% | | 1.00 | 1.16 | 288563.32 |
| imported/rsc/reallyhard0-32 | 58 | 268.79 ± 0.6% | not timed | not timed | 223.15 ± 0.1% | 49.56 ± 8.8% | not timed | not timed | 269.30 ± 2.5% | | 1.00 | 1.20 | 5.42 |
| imported/rsc/reallyhard0-1k | 27 | 591.07 ± 0.2% | not timed | not timed | 583.56 ± 0.2% | 40.74 ± 0.1% | not timed | not timed | 586.89 ± 0.1% | | 1.01 | 1.01 | 14.51 |
| imported/rsc/reallyhard0-32k | 27 | 609.07 ± 0.2% | not timed | not timed | 617.02 ± 0.2% | 29.35 ± 0.1% | not timed | not timed | 605.99 ± 0.2% | | 1.01 | 0.99 | 20.75 |
| imported/rsc/reallyhard0-1mb | 51 | 563.15 ± 0.4% | not timed | not timed | 616.09 ± 0.2% | 29.36 ± 0.1% | not timed | not timed | 559.71 ± 0.7% | | 1.01 | 0.91 | 19.18 |
| imported/rsc/reallyreallyhard0-32 | 47 | 294.36 ± 1.9% | not timed | not timed | 196.22 ± 0.6% | 60.87 ± 16.0% | not timed | not timed | 294.48 ± 3.8% | | 1.00 | 1.50 | 4.84 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6922.13 ± 0.1% | not timed | not timed | 5929.13 ± 0.2% | 34.00 ± 1.4% | not timed | not timed | 6944.23 ± 0.1% | | 1.00 | 1.17 | 203.58 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21771.18 ± 0.1% | not timed | not timed | 19247.36 ± 0.1% | 24.96 ± 1.0% | not timed | not timed | 21778.90 ± 0.1% | | 1.00 | 1.13 | 872.29 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 20838.08 ± 3.4% | not timed | not timed | 19150.14 ± 4.2% | 25.03 ± 0.9% | not timed | not timed | 20908.62 ± 1.9% | | 1.00 | 1.09 | 832.51 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 287.90 ± 1.8% | not timed | not timed | 211.82 ± 0.1% | 61.14 ± 14.2% | not timed | not timed | 287.19 ± 3.6% | | 1.00 | 1.36 | 4.71 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5896.08 ± 0.1% | not timed | not timed | 6153.55 ± 0.2% | 34.24 ± 1.0% | not timed | not timed | 5899.18 ± 0.1% | | 1.00 | 0.96 | 172.21 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 20907.44 ± 0.2% | not timed | not timed | 19298.07 ± 0.1% | 24.91 ± 1.1% | not timed | not timed | 21042.28 ± 0.1% | | 0.99 | 1.08 | 839.47 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20335.47 ± 1.6% | not timed | not timed | 18630.99 ± 3.1% | 25.04 ± 0.1% | not timed | not timed | 20472.98 ± 5.2% | | 0.99 | 1.09 | 812.28 |
| imported/sherlock/name-sherlock | 776 | 19265.05 ± 2.2% | not timed | not timed | 18105.88 ± 0.6% | 8720.93 ± 22.9% | not timed | not timed | 19271.97 ± 2.1% | | 1.00 | 1.06 | 2.21 |
| imported/sherlock/name-holmes | 2766 | 14450.71 ± 4.8% | not timed | not timed | 15244.40 ± 0.7% | 3074.68 ± 5.4% | not timed | not timed | 14643.77 ± 1.9% | | 0.99 | 0.95 | 4.70 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19200.28 ± 1.9% | not timed | not timed | 18024.15 ± 0.3% | 7983.80 ± 36.0% | not timed | not timed | 19262.34 ± 0.6% | | 1.00 | 1.07 | 2.40 |
| imported/sherlock/name-sherlock-casei | 816 | 15165.50 ± 0.2% | not timed | not timed | 4011.41 ± 0.1% | 32.56 ± 0.5% | not timed | not timed | 15168.16 ± 0.2% | | 1.00 | 3.78 | 465.80 |
| imported/sherlock/name-holmes-casei | 2802 | 9121.04 ± 4.5% | not timed | not timed | 3317.81 ± 0.1% | 37.50 ± 0.7% | not timed | not timed | 9156.10 ± 4.6% | | 1.00 | 2.75 | 243.22 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12168.30 ± 0.5% | not timed | not timed | 3944.70 ± 0.4% | 32.50 ± 0.2% | not timed | not timed | 12159.37 ± 0.5% | | 1.00 | 3.08 | 374.46 |
| imported/sherlock/name-whitespace | 1461 | 14909.08 ± 5.6% | not timed | not timed | 14294.78 ± 0.2% | 7327.86 ± 35.6% | not timed | not timed | 14929.43 ± 0.3% | | 1.00 | 1.04 | 2.03 |
| imported/sherlock/name-alt1 | 1142 | 11527.98 ± 2.6% | not timed | not timed | 16139.42 ± 0.4% | 4134.89 ± 22.2% | not timed | not timed | 11558.00 ± 0.4% | | 1.00 | 0.71 | 2.79 |
| imported/sherlock/name-alt2 | 3542 | 8804.43 ± 0.9% | not timed | not timed | 3821.63 ± 0.2% | 31.17 ± 0.1% | not timed | not timed | 8814.23 ± 0.9% | | 1.00 | 2.30 | 282.43 |
| imported/sherlock/name-alt3 | 4507 | 5500.24 ± 0.5% | not timed | not timed | 3624.98 ± 0.1% | 9.94 ± 4.1% | not timed | not timed | 5505.55 ± 0.4% | | 1.00 | 1.52 | 553.25 |
| imported/sherlock/name-alt3-casei | 4593 | 1504.34 ± 1.7% | not timed | not timed | 284.67 ± 0.3% | 6.45 ± 0.2% | not timed | not timed | 1515.32 ± 1.3% | | 0.99 | 5.28 | 233.20 |
| imported/sherlock/name-alt4 | 3686 | 6306.19 ± 0.1% | not timed | not timed | 3782.73 ± 0.1% | 31.12 ± 0.2% | not timed | not timed | 6310.28 ± 0.3% | | 1.00 | 1.67 | 202.65 |
| imported/sherlock/name-alt4-casei | 4254 | 2767.09 ± 2.7% | not timed | not timed | 2582.78 ± 0.1% | 19.51 ± 0.2% | not timed | not timed | 2780.14 ± 1.4% | | 1.00 | 1.07 | 141.86 |
| imported/sherlock/name-alt5 | 4028 | 6348.54 ± 0.4% | not timed | not timed | 3744.53 ± 0.1% | 21.70 ± 0.1% | not timed | not timed | 6353.21 ± 0.6% | | 1.00 | 1.70 | 292.57 |
| imported/sherlock/name-alt5-casei | 4104 | 3417.79 ± 1.9% | not timed | not timed | 2227.91 ± 0.2% | 14.35 ± 0.2% | not timed | not timed | 3440.52 ± 1.1% | | 0.99 | 1.53 | 238.15 |
| imported/sherlock/no-match-uncommon | 0 | 21154.83 ± 0.6% | not timed | not timed | 19132.35 ± 0.8% | 34390.45 ± 0.7% | not timed | not timed | 21076.71 ± 0.4% | | 1.00 | 1.11 | 0.62 |
| imported/sherlock/no-match-common | 0 | 19061.76 ± 0.5% | not timed | not timed | 19146.85 ± 1.0% | 1279.95 ± 1.4% | not timed | not timed | 19136.31 ± 0.6% | | 1.00 | 1.00 | 14.89 |
| imported/sherlock/no-match-really-common | 0 | 15014.43 ± 0.4% | not timed | not timed | 18236.55 ± 1.5% | 1271.35 ± 0.4% | not timed | not timed | 15016.47 ± 0.7% | | 1.00 | 0.82 | 11.81 |
| imported/sherlock/the-lower | 21654 | 2227.63 ± 1.3% | not timed | not timed | 2334.98 ± 0.3% | 233.51 ± 14.6% | not timed | not timed | 2235.94 ± 1.2% | | 1.00 | 0.95 | 9.54 |
| imported/sherlock/the-upper | 2223 | 11905.87 ± 11.6% | not timed | not timed | 13340.37 ± 1.0% | 2774.51 ± 26.8% | not timed | not timed | 12185.85 ± 8.0% | | 0.98 | 0.89 | 4.29 |
| imported/sherlock/the-casei | 23961 | 1917.18 ± 0.4% | not timed | not timed | 1315.40 ± 0.7% | 34.87 ± 1.1% | not timed | not timed | 1919.10 ± 0.1% | | 1.00 | 1.46 | 54.98 |
| imported/sherlock/everything-greedy | 581881 | 278.43 ± 0.9% | not timed | not timed | 165.22 ± 0.1% | 28.75 ± 37.6% | not timed | not timed | 279.40 ± 0.9% | | 1.00 | 1.69 | 9.69 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.33 ± 0.2% | not timed | not timed | 212.42 ± 0.4% | 32.93 ± 0.0% | not timed | not timed | 490.46 ± 0.2% | | 1.00 | 2.32 | 14.95 |
| imported/sherlock/letters | 447175 | 60.55 ± 1.0% | not timed | not timed | 32.98 ± 0.2% | 6.81 ± 16.8% | not timed | not timed | 60.95 ± 0.4% | | 0.99 | 1.84 | 8.90 |
| imported/sherlock/letters-upper | 14180 | 446.69 ± 1.2% | not timed | not timed | 367.02 ± 0.1% | 29.68 ± 22.4% | not timed | not timed | 450.23 ± 0.2% | | 0.99 | 1.22 | 15.05 |
| imported/sherlock/letters-lower | 432995 | 61.84 ± 1.1% | not timed | not timed | 33.83 ± 0.1% | 6.23 ± 40.5% | not timed | not timed | 61.90 ± 1.1% | | 1.00 | 1.83 | 9.92 |
| imported/sherlock/words | 447639 | 111.03 ± 0.4% | not timed | not timed | 82.72 ± 0.3% | 13.95 ± 1.5% | not timed | not timed | 110.56 ± 0.7% | | 1.00 | 1.34 | 7.96 |
| imported/sherlock/before-holmes | 4073 | 10211.75 ± 0.6% | not timed | not timed | 8423.22 ± 0.3% | 23.99 ± 1.4% | not timed | not timed | 10211.63 ± 0.2% | | 1.00 | 1.21 | 425.74 |
| imported/sherlock/before-after-holmes | 2593 | 9677.46 ± 1.1% | not timed | not timed | 9458.26 ± 0.4% | 23.97 ± 1.6% | not timed | not timed | 9675.43 ± 0.8% | | 1.00 | 1.02 | 403.67 |
| imported/sherlock/holmes-cochar-watson | 150 | 5243.62 ± 0.8% | not timed | not timed | 3420.05 ± 0.2% | 31.01 ± 0.2% | not timed | not timed | 5236.26 ± 0.8% | | 1.00 | 1.53 | 169.10 |
| imported/sherlock/holmes-coword-watson | 14309 | 1254.76 ± 4.8% | not timed | not timed | 1121.57 ± 0.1% | 6.77 ± 0.2% | not timed | not timed | 1257.55 ± 4.0% | | 1.00 | 1.12 | 185.32 |
| imported/sherlock/quotes | 14437 | 1462.08 ± 0.3% | not timed | not timed | 1749.01 ± 0.8% | 35.06 ± 0.2% | not timed | not timed | 1462.10 ± 0.4% | | 1.00 | 0.84 | 41.70 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 16997.33 ± 0.2% | not timed | not timed | 15715.14 ± 0.3% | 36.60 ± 0.1% | not timed | not timed | 17012.28 ± 0.4% | | 1.00 | 1.08 | 464.38 |
| imported/sherlock/word-ending-n | 35297 | 477.17 ± 0.2% | not timed | not timed | 408.29 ± 0.1% | 23.48 ± 0.7% | not timed | not timed | 476.54 ± 0.1% | | 1.00 | 1.17 | 20.33 |
| imported/sherlock/repeated-class-negation | 2130 | 12050.07 ± 1.1% | not timed | not timed | 10725.72 ± 2.3% | 11.56 ± 0.1% | not timed | not timed | 12048.29 ± 0.5% | | 1.00 | 1.12 | 1042.45 |
| imported/sherlock/ing-suffix | 20547 | 560.66 ± 1.2% | not timed | not timed | 516.18 ± 0.1% | 28.73 ± 2.0% | not timed | not timed | 561.92 ± 0.2% | | 1.00 | 1.09 | 19.51 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1650.67 ± 0.2% | not timed | not timed | 2096.16 ± 0.2% | 20.50 ± 0.2% | not timed | not timed | 1651.76 ± 0.5% | | 1.00 | 0.79 | 80.54 |
| opt/accelerate/whole-line | 239963 | 456.72 ± 0.1% | not timed | not timed | 371.66 ± 0.6% | 92.62 ± 15.9% | not timed | not timed | 457.82 ± 0.3% | | 1.00 | 1.23 | 4.93 |
| opt/accelerate/non-dna | 16745 | 419.81 ± 0.7% | not timed | not timed | 397.00 ± 0.1% | 29.55 ± 18.2% | not timed | not timed | 422.38 ± 0.2% | | 0.99 | 1.06 | 14.20 |
| opt/backtrack/words-english | 40536 | 130.28 ± 0.1% | not timed | not timed | 93.85 ± 0.2% | 19.83 ± 6.5% | not timed | not timed | 130.38 ± 5.9% | | 1.00 | 1.39 | 6.57 |
| opt/fixed-length/too-small-ascii | 0 | 1325.07 ± 1.0% | not timed | not timed | 668.68 ± 2.9% | 80.02 ± 1.0% | not timed | not timed | 1336.17 ± 1.1% | | 0.99 | 1.98 | 16.56 |
| opt/fixed-length/too-big-ascii | 0 | 10596.69 ± 1.0% | not timed | not timed | 5708.48 ± 0.4% | 125.63 ± 0.3% | not timed | not timed | 10488.99 ± 0.7% | | 1.01 | 1.86 | 84.35 |
| opt/fixed-length/go33484-1 | 0 | 2026557.01 ± 0.8% | not timed | not timed | 1092543.46 ± 0.3% | 61499.56 ± 0.6% | not timed | not timed | 2012551.27 ± 0.8% | | 1.01 | 1.85 | 32.95 |
| opt/fixed-length/go33484-2 | 0 | 2032425.75 ± 0.9% | not timed | not timed | 1089264.91 ± 0.3% | 32317.01 ± 2.9% | not timed | not timed | 2017480.10 ± 0.4% | | 1.01 | 1.87 | 62.89 |
| opt/fixed-length/go33484-3 | 0 | 202346.96 ± 0.8% | not timed | not timed | 107810.96 ± 0.2% | 761.70 ± 0.3% | not timed | not timed | 201267.64 ± 1.1% | | 1.01 | 1.88 | 265.65 |
| opt/literal-alt/one-pattern | 1 | 561.99 ± 4.0% | not timed | not timed | 542.05 ± 0.4% | 0.39 ± 0.2% | not timed | not timed | 561.37 ± 1.7% | | 1.00 | 1.04 | 1424.25 |
| opt/onepass/fn-predicate | 916 | 374.74 ± 0.9% | not timed | not timed | 338.19 ± 0.1% | 201.52 ± 16.6% | not timed | not timed | 374.23 ± 0.8% | | 1.00 | 1.11 | 1.86 |
| opt/onepass/first-three-words-english | 35128 | 182.86 ± 1.8% | not timed | not timed | 199.55 ± 0.1% | 76.84 ± 14.4% | not timed | not timed | 182.99 ± 2.0% | | 1.00 | 0.92 | 2.38 |
| opt/prefilter/literal-english | 1 | 19322.25 ± 1.1% | not timed | not timed | 19577.98 ± 0.7% | 17139.03 ± 0.3% | not timed | not timed | 19440.10 ± 0.9% | | 0.99 | 0.99 | 1.13 |
| opt/prefilter/literal-casei-english | 1 | 13446.89 ± 1.3% | not timed | not timed | 4301.19 ± 0.2% | 32.70 ± 0.2% | not timed | not timed | 13444.86 ± 0.1% | | 1.00 | 3.13 | 411.21 |
| opt/prefilter/literal-russian | 1 | 21198.68 ± 0.4% | not timed | not timed | 19653.02 ± 0.8% | 3312.84 ± 0.3% | not timed | not timed | 21247.03 ± 0.4% | | 1.00 | 1.08 | 6.40 |
| opt/prefilter/literal-casei-russian | 1 | 8513.98 ± 0.5% | not timed | not timed | 3876.88 ± 0.1% | 31.77 ± 0.6% | not timed | not timed | 8558.51 ± 0.6% | | 0.99 | 2.20 | 268.00 |
| opt/prefilter/rust-functions | 948 | 6789.88 ± 0.4% | not timed | not timed | 8928.94 ± 0.2% | 1873.07 ± 0.6% | not timed | not timed | 6792.52 ± 0.3% | | 1.00 | 0.76 | 3.63 |
| opt/reverse-anchored/word-end | 1 | 29575313.94 ± 0.1% | not timed | not timed | 20563525.81 ± 0.1% | 50.19 ± 0.2% | not timed | not timed | 29559051.00 ± 0.1% | | 1.00 | 1.44 | 589313.43 |
| opt/reverse-inner/holmes | 2593 | 9668.17 ± 0.9% | not timed | not timed | 9452.20 ± 0.4% | 23.75 ± 1.9% | not timed | not timed | 9678.22 ± 1.1% | | 1.00 | 1.02 | 407.12 |
| opt/reverse-inner/email | 47 | 35470.21 ± 2.1% | not timed | not timed | 44876.81 ± 0.7% | 32.40 ± 0.3% | not timed | not timed | 36003.27 ± 2.4% | | 0.99 | 0.79 | 1094.69 |
| opt/reverse-inner/factored-prefix | 3542 | 599.33 ± 0.2% | not timed | not timed | 594.28 ± 0.1% | 12.55 ± 0.7% | not timed | not timed | 600.54 ± 0.3% | | 1.00 | 1.01 | 47.76 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20866.83 ± 0.1% | not timed | not timed | 615.26 ± 0.2% | 75.08 ± 0.1% | not timed | not timed | 20521.12 ± 0.2% | | 1.02 | 33.92 | 277.92 |
| opt/reverse-inner/no-quadratic-forward | 0 | 663.16 ± 2.2% | not timed | not timed | 288.86 ± 0.1% | 24.73 ± 0.1% | not timed | not timed | 660.56 ± 4.8% | | 1.00 | 2.30 | 26.82 |
| opt/reverse-suffix/holmes | 4073 | 10198.04 ± 0.4% | not timed | not timed | 8418.71 ± 0.2% | 24.20 ± 0.9% | not timed | not timed | 10190.00 ± 0.2% | | 1.00 | 1.21 | 421.41 |
| opt/reverse-suffix/no-quadratic | 0 | 20509.25 ± 0.1% | not timed | not timed | 614.46 ± 0.6% | 75.26 ± 0.2% | not timed | not timed | 20781.56 ± 0.2% | | 0.99 | 33.38 | 272.50 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 158.98 ± 2.7% | not timed | not timed | 130.97 ± 0.2% | 12.75 ± 14.7% | not timed | not timed | 160.01 ± 2.7% | | 0.99 | 1.21 | 12.47 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 160.42 ± 0.5% | not timed | not timed | 130.81 ± 0.2% | 12.92 ± 14.4% | not timed | not timed | 159.90 ± 4.3% | | 1.00 | 1.23 | 12.42 |
| reported/i1095-word-repetition/unicode-search | 512 | 206.96 ± 24.6% | not timed | not timed | 0.54 ± 0.3% | 112.60 ± 8.2% | not timed | not timed | 200.77 ± 21.9% | | 1.03 | 380.09 | 1.84 |
| reported/i1095-word-repetition/ascii-search | 256 | 322.47 ± 0.5% | not timed | not timed | 293.66 ± 0.1% | 102.79 ± 0.9% | not timed | not timed | 322.85 ± 0.2% | | 1.00 | 1.10 | 3.14 |
| reported/i13-subset-regex/original-ascii | 4094 | 10157.42 ± 0.7% | not timed | not timed | 4397.76 ± 0.7% | 11.50 ± 0.2% | not timed | not timed | 10194.70 ± 1.1% | | 1.00 | 2.31 | 883.16 |
| reported/i13-subset-regex/original-unicode | 4094 | 10117.31 ± 1.1% | not timed | not timed | 251.71 ± 3.1% | 11.49 ± 0.3% | not timed | not timed | 10142.30 ± 1.2% | | 1.00 | 40.19 | 880.84 |
| reported/i13-subset-regex/big-ascii | 1955 | 9625.69 ± 2.3% | not timed | not timed | 67.09 ± 3.6% | 9.84 ± 0.0% | not timed | not timed | 9764.08 ± 2.9% | | 0.99 | 143.47 | 977.81 |
| reported/i13-subset-regex/big-unicode | 1955 | 9590.41 ± 4.4% | not timed | not timed | 12.26 ± 54.9% | 9.82 ± 0.8% | not timed | not timed | 9629.99 ± 2.4% | | 1.00 | 782.52 | 976.20 |
| reported/i13-subset-regex/huge-ascii | 55 | 9193.12 ± 2.5% | not timed | not timed | 10.99 ± 0.1% | 8.76 ± 0.1% | not timed | not timed | 9184.05 ± 2.1% | | 1.00 | 836.36 | 1049.72 |
| reported/i13-subset-regex/huge-unicode | 55 | 9113.79 ± 2.5% | not timed | not timed | 10.89 ± 0.4% | 8.74 ± 0.2% | not timed | not timed | 9166.10 ± 2.2% | | 0.99 | 836.94 | 1042.22 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.86 ± 0.2% | not timed | not timed | 11.03 ± 0.1% | 8.75 ± 0.2% | not timed | not timed | 5.86 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.86 ± 0.1% | not timed | not timed | 10.97 ± 0.3% | 8.75 ± 0.2% | not timed | not timed | 5.84 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 487.20 ± 0.3% | not timed | not timed | 104.19 ± 0.4% | 6.64 ± 0.2% | not timed | not timed | 487.81 ± 0.3% | | 1.00 | 4.68 | 73.33 |
| reported/i787-keywords/opt-ascii | 5674 | 487.23 ± 0.2% | not timed | not timed | 268.65 ± 0.1% | 10.28 ± 0.3% | not timed | not timed | 487.98 ± 0.3% | | 1.00 | 1.81 | 47.41 |
| slow/quadratic-regex-1x | 100 | 7.19 ± 0.1% | not timed | not timed | 4.96 ± 0.2% | 0.05 ± 0.2% | not timed | not timed | 7.21 ± 0.3% | | 1.00 | 1.45 | 145.73 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.75 ± 0.3% | 0.01 ± 0.3% | not timed | not timed | 3.44 ± 0.2% | | 1.00 | 1.25 | 269.61 |
| slow/quadratic-haystack-1x | 100 | 22.56 ± 2.4% | not timed | not timed | 9.94 ± 0.3% | 1.01 ± 10.0% | not timed | not timed | 22.48 ± 5.2% | | 1.00 | 2.27 | 22.30 |
| slow/quadratic-haystack-2x | 200 | 19.96 ± 1.3% | not timed | not timed | 5.54 ± 0.1% | 0.54 ± 7.2% | not timed | not timed | 19.97 ± 2.5% | | 1.00 | 3.60 | 36.74 |
| unicode/codepoints/any-one | 1112064 | 288.71 ± 0.4% | not timed | not timed | 174.43 ± 0.2% | 18.16 ± 3.3% | not timed | not timed | 288.61 ± 0.3% | | 1.00 | 1.66 | 15.90 |
| unicode/codepoints/any-all | 4382592 | 287.08 ± 0.5% | not timed | not timed | 246.19 ± 1.1% | 116.83 ± 0.5% | not timed | not timed | 287.24 ± 0.5% | | 1.00 | 1.17 | 2.46 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.75 ± 1.0% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 601.69 ± 1.5% | not timed | not timed | 614.20 ± 0.3% | 135.22 ± 0.2% | not timed | not timed | 603.65 ± 1.0% | | 1.00 | 0.98 | 4.45 |
| unicode/overlapping-words/ascii | 6156 | 45.42 ± 0.2% | not timed | not timed | 38.91 ± 0.3% | 3.93 ± 1.3% | not timed | not timed | 45.32 ± 0.3% | | 1.00 | 1.17 | 11.56 |
| unicode/overlapping-words/english | 6156 | 20.04 ± 2.5% | not timed | not timed | 3.31 ± 0.3% | 2.34 ± 0.2% | not timed | not timed | 18.18 ± 0.3% | | 1.10 | 6.05 | 8.56 |
| unicode/overlapping-words/russian | 5710 | 9.84 ± 5.0% | not timed | not timed | 3.56 ± 0.6% | 6.20 ± 10.8% | not timed | not timed | 9.01 ± 0.6% | | 1.09 | 2.76 | 1.59 |
| unicode/word/boundary-any-english | 450561 | 125.04 ± 8.0% | not timed | not timed | 82.44 ± 0.3% | 12.18 ± 26.7% | not timed | not timed | 126.02 ± 1.6% | | 0.99 | 1.52 | 10.27 |
| unicode/word/boundary-long-english | 3466 | 614.05 ± 0.2% | not timed | not timed | 602.62 ± 0.1% | 32.71 ± 0.4% | not timed | not timed | 613.80 ± 0.2% | | 1.00 | 1.02 | 18.77 |
| unicode/word/around-holmes-english | 27 | 17783.13 ± 0.1% | not timed | not timed | 19229.90 ± 0.4% | 22.08 ± 1.9% | not timed | not timed | 17800.85 ± 0.6% | | 1.00 | 0.92 | 805.29 |
| wild/bibleref/long | 874 | 566.15 ± 0.2% | not timed | not timed | 583.70 ± 0.3% | 6.54 ± 0.1% | not timed | not timed | 566.42 ± 0.3% | | 1.00 | 0.97 | 86.62 |
| wild/bibleref/short | 30 | 28.00 ± 8.4% | not timed | not timed | 30.82 ± 0.4% | 14.19 ± 10.8% | not timed | not timed | 28.42 ± 2.8% | | 0.99 | 0.91 | 1.97 |
| wild/bibleref/line | 874 | 392.84 ± 0.3% | not timed | not timed | 215.82 ± 0.2% | 9.25 ± 0.2% | not timed | not timed | 392.88 ± 0.2% | | 1.00 | 1.82 | 42.48 |
| wild/caddy/caddy | 6 | 414.15 ± 8.7% | not timed | not timed | 243.65 ± 0.2% | 67.93 ± 13.8% | not timed | not timed | 414.28 ± 0.2% | | 1.00 | 1.70 | 6.10 |
| wild/dot-star-capture/rust-src-tools | 6 | 1047.62 ± 0.3% | not timed | not timed | 344.37 ± 0.3% | 13.57 ± 0.1% | not timed | not timed | 1046.74 ± 0.3% | | 1.00 | 3.04 | 77.22 |
| wild/ruff/noqa | 84 | 440.27 ± 0.4% | not timed | not timed | 468.23 ± 0.1% | 19.56 ± 2.2% | not timed | not timed | 439.77 ± 0.2% | | 1.00 | 0.94 | 22.51 |
| wild/ruff/unnecessary-coding-comment | 16 | 973.07 ± 0.5% | not timed | not timed | 704.30 ± 0.5% | 136.22 ± 10.8% | not timed | not timed | 973.50 ± 0.5% | | 1.00 | 1.38 | 7.14 |
| wild/ruff/string-quote-prefix | 2972 | 1414.01 ± 0.9% | not timed | not timed | 437.32 ± 0.1% | 317.86 ± 25.8% | not timed | not timed | 1415.58 ± 0.8% | | 1.00 | 3.23 | 4.45 |
| wild/ruff/space-around-operator | 1224378 | 222.10 ± 1.8% | not timed | not timed | 186.73 ± 0.2% | 18.41 ± 1.8% | not timed | not timed | 222.42 ± 1.8% | | 1.00 | 1.19 | 12.06 |
| wild/ruff/shebang | 282 | 1017.09 ± 0.5% | not timed | not timed | 313.60 ± 0.1% | 111.25 ± 9.1% | not timed | not timed | 1003.26 ± 0.5% | | 1.01 | 3.24 | 9.14 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13561.01 ± 0.2% | not timed | not timed | 13774.52 ± 0.7% | 6897.70 ± 0.6% | not timed | not timed | 13541.64 ± 0.2% | | 1.00 | 0.98 | 1.97 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12865.36 ± 0.3% | not timed | not timed | 13386.25 ± 1.0% | 6367.75 ± 0.4% | not timed | not timed | 12865.86 ± 0.3% | | 1.00 | 0.96 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12674.52 ± 0.2% | not timed | not timed | 13484.67 ± 0.5% | 6547.93 ± 1.0% | not timed | not timed | 12694.88 ± 0.4% | | 1.00 | 0.94 | 1.94 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9723.68 ± 0.4% | not timed | not timed | 13530.18 ± 0.2% | 6701.24 ± 1.1% | not timed | not timed | 9712.47 ± 0.4% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 467.01 ± 0.5% | not timed | not timed | 65.49 ± 0.2% | 2.22 ± 0.9% | not timed | not timed | 466.26 ± 1.0% | | 1.00 | 7.13 | 209.97 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 2.3% | not timed | not timed | 0.01 ± 3.1% | 0.01 ± 9.0% | not timed | not timed | 0.03 ± 62.1% | | 0.99 | 3.06 | 3.96 |
| dictionary/compile/english-15 | 1 | 0.35 ± 24.6% | not timed | not timed | 0.07 ± 0.6% | 0.10 ± 28.2% | not timed | not timed | 0.35 ± 5.4% | | 1.00 | 4.97 | 3.37 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.20 ± 28.9% | not timed | not timed | 0.02 ± 17.1% | 32.93 ± 27.7% | not timed | not timed | 0.21 ± 20.3% | | 0.95 | 10.88 | 0.0062 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.13 ± 1.9% | not timed | not timed | 11.54 ± 0.6% | 62.46 ± 23.5% | not timed | not timed | 46.27 ± 1.9% | | 1.00 | 4.00 | 0.74 |
| reported/i787-keywords/compile | 1 | 34.49 ± 15.6% | not timed | not timed | 2.11 ± 0.6% | 17.06 ± 40.1% | not timed | not timed | 35.52 ± 1.0% | | 0.97 | 16.35 | 2.02 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 359.10 ± 1.6% | not timed | not timed | 117.60 ± 0.3% | 560.70 ± 14.3% | not timed | not timed | 367.11 ± 2.6% | | 0.98 | 3.05 | 0.64 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.63 ± 4.2% | not timed | not timed | 4.09 ± 0.7% | 42.89 ± 8.1% | not timed | not timed | 45.85 ± 2.9% | | 1.00 | 11.15 | 1.06 |
| unicode/compile/one-letter | 53 | 6.42 ± 12.1% | not timed | not timed | 4.54 ± 0.2% | 66.10 ± 9.1% | not timed | not timed | 6.53 ± 8.2% | | 0.98 | 1.41 | 0.0972 |
| unicode/compile/fifty-letters | 1 | 1.01 ± 12.9% | not timed | not timed | 0.10 ± 0.6% | 65.21 ± 4.2% | not timed | not timed | 1.01 ± 2.6% | | 1.00 | 10.30 | 0.0155 |
| unicode/compile/fifty-letters-ascii | 1 | 220.63 ± 7.4% | not timed | not timed | 53.21 ± 0.2% | 198.93 ± 27.3% | not timed | not timed | 224.90 ± 12.8% | | 0.98 | 4.15 | 1.11 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 349.83 ± 15.7% | not timed | not timed | 47.12 ± 0.3% | 672.01 ± 20.2% | not timed | not timed | 353.14 ± 2.6% | | 0.99 | 7.43 | 0.52 |
| unicode/compile/match-every-line-ascii | 4 | 614.55 ± 11.6% | not timed | not timed | 144.37 ± 0.2% | 671.12 ± 23.8% | not timed | not timed | 622.74 ± 12.4% | | 0.99 | 4.26 | 0.92 |
| unicode/compile/negated-class-matches-codepoint | 1 | 309.38 ± 12.4% | not timed | not timed | 49.76 ± 1.2% | 1219.14 ± 28.8% | not timed | not timed | 309.99 ± 5.7% | | 1.00 | 6.22 | 0.25 |
| wild/bibleref/compile | 3 | 5.72 ± 25.1% | not timed | not timed | 1.91 ± 0.5% | 30.57 ± 19.7% | not timed | not timed | 5.78 ± 5.4% | | 0.99 | 3.00 | 0.19 |
| wild/url/compile | 1 | 0.47 ± 14.3% | not timed | not timed | 0.14 ± 1.0% | 0.45 ± 9.4% | not timed | not timed | 0.54 ± 20.0% | | 0.87 | 3.31 | 1.04 |

