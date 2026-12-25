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
| literal: a word | 217 | 19271.63 ± 1.0% | 10695.30 ± 0.2% | 33.99 ± 0.4% | 18284.45 ± 2.3% | 9184.68 ± 9.9% | 17.62 ± 0.2% | 85.83 ± 0.3% | 19300.29 ± 1.1% | 1.80 | 1.00 | 1.05 | 2.10 |
| literal: a word that is not there | 0 | 21526.18 ± 1.1% | 9769.53 ± 0.3% | 34.12 ± 0.2% | 19622.90 ± 1.9% | 28834.47 ± 2.2% | 17.40 ± 0.1% | 81.93 ± 0.4% | 21501.47 ± 1.5% | 2.20 | 1.00 | 1.10 | 0.75 |
| literal: one of four words | 661 | 6443.09 ± 0.1% | 1772.28 ± 0.3% | 16.85 ± 0.4% | 3945.49 ± 0.1% | 21.86 ± 0.1% | 5.49 ± 0.1% | 6.78 ± 0.2% | 6453.02 ± 0.3% | 3.64 | 1.00 | 1.63 | 294.80 |
| literal: a word in any case | 217 | 14246.36 ± 0.6% | 1903.75 ± 0.1% | 24.31 ± 0.3% | 3971.93 ± 0.2% | 38.07 ± 0.2% | refused | differs | 14263.78 ± 0.7% | 7.48 | 1.00 | 3.59 | 374.26 |
| literal: an href attribute | 33 | 15607.16 ± 0.5% | 612.10 ± 0.6% | 31.20 ± 0.4% | 16896.46 ± 1.8% | 2252.75 ± 5.0% | 13.37 ± 0.4% | 75.34 ± 0.3% | 15662.28 ± 0.8% | 25.50 | 1.00 | 0.92 | 6.93 |
| literal: a word, second text | 123 | 19694.70 ± 2.5% | 4522.26 ± 0.2% | 33.40 ± 0.3% | 18308.46 ± 1.2% | 7520.36 ± 2.7% | 20.36 ± 0.3% | 69.55 ± 0.3% | 19552.75 ± 1.5% | 4.36 | 1.01 | 1.08 | 2.62 |
| class: two capitalized words | 1331 | 1150.24 ± 0.2% | 602.62 ± 0.3% | 31.29 ± 0.2% | 585.48 ± 0.0% | 40.63 ± 5.1% | 14.93 ± 0.3% | 68.47 ± 0.5% | 1150.35 ± 0.4% | 1.91 | 1.00 | 1.96 | 28.31 |
| class: a word that ends in ing | 3399 | 440.13 ± 3.8% | 576.76 ± 0.4% | 20.91 ± 0.1% | 547.93 ± 0.1% | 29.64 ± 9.4% | 8.28 ± 0.2% | 17.88 ± 0.3% | 574.74 ± 0.4% | 0.76 | 0.77 | 0.80 | 14.85 |
| class: a word in capitals | 2332 | 1530.03 ± 0.9% | 607.24 ± 0.3% | 33.38 ± 0.2% | 572.50 ± 0.0% | 43.72 ± 0.2% | 17.34 ± 0.3% | 83.15 ± 0.4% | 1526.38 ± 0.3% | 2.52 | 1.00 | 2.67 | 34.99 |
| class: a number | 8288 | 2590.05 ± 0.4% | 847.44 ± 0.2% | 32.96 ± 0.2% | 1709.47 ± 0.7% | 40.98 ± 16.0% | 0.56 ± 0.7% | 56.95 ± 0.1% | 2601.35 ± 0.8% | 3.06 | 1.00 | 1.52 | 63.20 |
| class: two capitalized words, second text | 5359 | 523.03 ± 0.6% | 528.24 ± 0.3% | 27.88 ± 0.1% | 484.36 ± 0.1% | 35.27 ± 7.2% | 17.34 ± 0.1% | 63.72 ± 0.6% | 521.91 ± 0.1% | 0.99 | 1.00 | 1.08 | 14.83 |
| other: a word between two words | 6104 | 785.85 ± 0.3% | 600.75 ± 0.2% | 28.17 ± 0.1% | 737.51 ± 0.3% | 107.28 ± 10.1% | 11.33 ± 0.2% | 69.39 ± 0.2% | 785.83 ± 0.1% | 1.31 | 1.00 | 1.07 | 7.33 |
| other: a number before a unit, second text | 1481 | 6122.74 ± 1.0% | 1133.19 ± 0.1% | 31.66 ± 0.1% | 5672.22 ± 0.6% | 40.73 ± 1.5% | 18.41 ± 0.3% | 66.91 ± 0.3% | 6141.53 ± 0.5% | 5.40 | 1.00 | 1.08 | 150.33 |
| other: a heading's start tag | 110 | 14076.41 ± 0.8% | 744.24 ± 0.1% | 32.81 ± 0.2% | 1712.10 ± 0.4% | 1585.88 ± 0.7% | 16.34 ± 0.4% | 88.34 ± 0.4% | 14159.38 ± 1.0% | 18.91 | 0.99 | 8.22 | 8.88 |
| other: a whole word | 217 | 16031.89 ± 0.8% | 601.69 ± 0.2% | 34.47 ± 0.3% | 14532.62 ± 1.3% | 49.42 ± 0.4% | 13.28 ± 0.1% | 55.79 ± 0.1% | 16096.25 ± 1.0% | 26.64 | 1.00 | 1.10 | 324.43 |
| other: a line's first word, second text | 3716 | 2595.32 ± 0.3% | 592.67 ± 0.2% | 36.53 ± 0.3% | 1708.40 ± 0.4% | 62.20 ± 6.8% | refused | refused | 2604.13 ± 0.8% | 4.38 | 1.00 | 1.52 | 41.73 |
| other: fourteen octets before an x | 87 | 21800.03 ± 2.0% | 249.56 ± 0.4% | 7.86 ± 0.2% | 4047.89 ± 0.8% | 10.64 ± 0.3% | differs | 17.71 ± 0.1% | 21715.47 ± 7.3% | 87.35 | 1.00 | 5.39 | 2047.92 |
| other: a Greek word | 21815 | 529.80 ± 0.3% | 424.42 ± 0.2% | 42.12 ± 0.1% | 289.96 ± 0.2% | 44.43 ± 10.0% | differs | refused | 530.17 ± 0.9% | 1.25 | 1.00 | 1.83 | 11.92 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.64 ± 0.2% | 29.64 ± 0.1% | 1.03 ± 0.2% | 19.81 ± 0.1% | 2.75 ± 0.8% | differs | 4.01 ± 0.6% | 29.64 ± 0.3% | 1.00 | 1.00 | 1.50 | 10.78 |
| a UUID | 32895 | 24.87 ± 0.3% | 24.67 ± 0.2% | 0.85 ± 0.0% | 15.13 ± 0.2% | 3.10 ± 0.4% | 0.75 ± 0.4% | 3.61 ± 0.3% | 24.69 ± 0.2% | 1.01 | 1.01 | 1.64 | 8.03 |
| an IPv4 address | 33176 | 39.13 ± 0.5% | 39.09 ± 0.2% | 2.36 ± 0.1% | 29.48 ± 0.2% | 6.65 ± 0.2% | differs | 4.09 ± 0.1% | 39.10 ± 0.3% | 1.00 | 1.00 | 1.33 | 5.88 |
| a date and time | 32954 | 34.08 ± 0.1% | 34.33 ± 0.5% | 1.66 ± 0.2% | 21.51 ± 0.5% | 7.03 ± 0.3% | 1.31 ± 0.3% | 7.13 ± 0.1% | 34.17 ± 0.1% | 0.99 | 1.00 | 1.58 | 4.85 |
| a field path | 32606 | 33.02 ± 0.2% | 33.01 ± 0.2% | 1.16 ± 0.1% | 23.29 ± 0.2% | 3.50 ± 0.6% | differs | 2.91 ± 0.1% | 33.06 ± 0.2% | 1.00 | 1.00 | 1.42 | 9.44 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.22 ± 0.3% | 11.30 ± 0.8% | 11.35 ± 0.4% | 12.09 ± 0.2% | 4.98 ± 1.1% | 0.98 ± 0.7% | none | 11.31 ± 0.2% | 0.99 | 0.99 | 0.93 | 2.25 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 275.35 ± 1.0% | 275.03 ± 0.1% | 328.97 ± 0.1% | 87.17 ± 0.3% | 221.83 ± 0.5% | 513.69 ± 0.3% | 3758.53 ± 2.7% | 275.36 ± 0.1% | 1.00 | 1.00 | 3.16 | 1.24 |
| a UUID | 62 | 191.60 ± 0.2% | 191.60 ± 0.2% | 216.91 ± 0.3% | 46.03 ± 0.6% | 99.85 ± 1.2% | 196.31 ± 1.2% | 4513.83 ± 0.9% | 191.58 ± 0.2% | 1.00 | 1.00 | 4.16 | 1.92 |
| an IPv4 address | 29 | 435.22 ± 0.2% | 435.25 ± 0.2% | 584.79 ± 0.2% | 76.87 ± 0.7% | 131.21 ± 0.9% | 309.60 ± 0.7% | 7688.65 ± 0.2% | 435.57 ± 0.3% | 1.00 | 1.00 | 5.66 | 3.32 |
| a date and time | 56 | 291.27 ± 0.1% | 291.55 ± 0.3% | 351.32 ± 0.3% | 72.76 ± 0.9% | 138.06 ± 2.1% | 338.29 ± 1.6% | 4978.59 ± 0.4% | 291.36 ± 0.2% | 1.00 | 1.00 | 4.00 | 2.11 |
| a field path | 39 | 299.55 ± 0.3% | 299.47 ± 0.2% | 363.52 ± 0.5% | 79.77 ± 1.3% | 206.16 ± 2.1% | 509.92 ± 2.5% | 4862.78 ± 0.4% | 299.26 ± 0.3% | 1.00 | 1.00 | 3.76 | 1.45 |
| literal: a word | 7 | 600.09 ± 0.3% | 646.94 ± 0.5% | 1052.69 ± 0.7% | 493.65 ± 0.5% | 632.30 ± 1.5% | 956.31 ± 0.2% | 30994.66 ± 0.2% | 600.13 ± 0.4% | 0.93 | 1.00 | 1.22 | 0.95 |
| literal: a word that is not there | 8 | 571.24 ± 0.5% | 616.59 ± 0.5% | 979.48 ± 0.1% | 447.41 ± 0.4% | 597.90 ± 3.5% | 910.53 ± 0.7% | 29310.11 ± 0.2% | 571.75 ± 0.6% | 0.93 | 1.00 | 1.28 | 0.96 |
| literal: one of four words | 26 | 242.16 ± 0.4% | 364.71 ± 0.9% | 467.42 ± 0.4% | 50.25 ± 0.8% | 240.82 ± 1.8% | 364.94 ± 0.2% | 15717.27 ± 0.2% | 242.57 ± 0.1% | 0.66 | 1.00 | 4.82 | 1.01 |
| literal: a word in any case | 11 | 453.82 ± 0.2% | 486.76 ± 0.2% | 682.02 ± 0.1% | 15.88 ± 0.3% | 649.95 ± 1.2% | refused | 23626.72 ± 0.6% | 454.00 ± 0.2% | 0.93 | 1.00 | 28.58 | 0.70 |
| literal: an href attribute | 12 | 315.73 ± 0.4% | 326.44 ± 0.5% | 403.83 ± 0.6% | 44.67 ± 2.1% | 500.25 ± 1.0% | 804.46 ± 1.6% | 22069.76 ± 0.5% | 315.42 ± 0.6% | 0.97 | 1.00 | 7.07 | 0.63 |
| literal: a word, second text | 10 | 518.81 ± 0.3% | 567.75 ± 0.5% | 861.31 ± 0.7% | 414.69 ± 1.3% | 535.47 ± 2.0% | 823.28 ± 0.4% | 27423.45 ± 0.2% | 519.14 ± 0.2% | 0.91 | 1.00 | 1.25 | 0.97 |
| class: two capitalized words | 23 | 458.16 ± 0.3% | 481.86 ± 0.3% | 673.08 ± 0.2% | 100.72 ± 1.0% | 505.86 ± 2.4% | 791.88 ± 1.5% | 6377.50 ± 0.1% | 457.74 ± 0.1% | 0.95 | 1.00 | 4.55 | 0.91 |
| class: a word that ends in ing | 9 | 577.54 ± 0.3% | 638.62 ± 0.4% | 1026.71 ± 0.1% | 132.66 ± 1.3% | 760.99 ± 0.8% | 1118.14 ± 0.6% | 15955.54 ± 0.1% | 578.13 ± 0.3% | 0.90 | 1.00 | 4.35 | 0.76 |
| class: a word in capitals | 16 | 553.75 ± 0.2% | 586.98 ± 0.3% | 894.50 ± 0.1% | 135.92 ± 1.9% | 756.88 ± 0.3% | 1040.92 ± 0.7% | 8386.01 ± 0.1% | 553.57 ± 0.2% | 0.94 | 1.00 | 4.07 | 0.73 |
| class: a number | 6 | 706.41 ± 0.3% | 762.54 ± 0.4% | 1364.35 ± 0.2% | 42.08 ± 1.1% | 1401.52 ± 2.0% | 2053.05 ± 3.7% | 22902.21 ± 0.1% | 706.00 ± 0.5% | 0.93 | 1.00 | 16.79 | 0.50 |
| class: two capitalized words, second text | 23 | 458.47 ± 0.1% | 481.88 ± 0.8% | 672.97 ± 0.6% | 100.68 ± 1.9% | 505.91 ± 0.7% | 780.02 ± 0.9% | 6378.90 ± 0.1% | 457.10 ± 0.2% | 0.95 | 1.00 | 4.55 | 0.91 |
| other: a word between two words | 13 | 512.55 ± 0.3% | 532.99 ± 0.6% | 779.06 ± 0.3% | 134.59 ± 1.3% | 504.43 ± 1.9% | 837.89 ± 0.6% | 14806.11 ± 0.1% | 513.15 ± 0.3% | 0.96 | 1.00 | 3.81 | 1.02 |
| other: a number before a unit, second text | 15 | 465.14 ± 0.5% | 510.50 ± 0.3% | 733.90 ± 0.4% | 39.71 ± 0.4% | 636.52 ± 0.6% | 948.51 ± 0.4% | 15447.94 ± 0.0% | 465.48 ± 0.2% | 0.91 | 1.00 | 11.71 | 0.73 |
| other: a heading's start tag | 13 | 336.58 ± 0.5% | 341.98 ± 0.1% | 430.32 ± 0.7% | 44.08 ± 0.2% | 625.35 ± 7.7% | 903.18 ± 0.2% | 18459.67 ± 0.1% | 336.95 ± 0.5% | 0.98 | 1.00 | 7.64 | 0.54 |
| other: a whole word | 11 | 538.62 ± 0.3% | 575.14 ± 0.4% | 874.07 ± 0.4% | 121.34 ± 0.3% | 563.38 ± 1.2% | 847.55 ± 0.3% | 26912.67 ± 1.1% | 538.41 ± 0.1% | 0.94 | 1.00 | 4.44 | 0.96 |
| other: a line's first word, second text | 17 | 537.71 ± 0.6% | 574.81 ± 0.4% | 873.20 ± 0.7% | 129.26 ± 0.2% | 710.02 ± 1.3% | refused | refused | 539.13 ± 0.6% | 0.94 | 1.00 | 4.16 | 0.76 |
| other: fourteen octets before an x | 16 | 105.62 ± 0.4% | 151.46 ± 0.9% | 168.05 ± 0.6% | 15.11 ± 0.4% | 453.94 ± 1.2% | 447.47 ± 0.6% | 12959.00 ± 0.1% | 105.45 ± 0.5% | 0.70 | 1.00 | 6.99 | 0.23 |
| other: a Greek word | 8 | 529.70 ± 0.4% | 671.18 ± 0.5% | 1115.64 ± 0.1% | 59.09 ± 0.9% | 1390.67 ± 1.3% | 1934.47 ± 0.4% | refused | 529.80 ± 0.4% | 0.79 | 1.00 | 8.96 | 0.38 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17288.65 ± 0.7% | not timed | not timed | 16198.53 ± 1.6% | 2069.33 ± 7.6% | not timed | not timed | 17312.11 ± 1.6% | | 1.00 | 1.07 | 8.35 |
| 01-literal/sherlock-casei-en | 522 | 11792.93 ± 3.8% | not timed | not timed | 3585.76 ± 0.5% | 32.47 ± 8.4% | not timed | not timed | 11816.17 ± 2.5% | | 1.00 | 3.29 | 363.23 |
| 01-literal/sherlock-ru | 724 | 17949.18 ± 0.4% | not timed | not timed | 17324.92 ± 0.5% | 1482.84 ± 16.8% | not timed | not timed | 17987.87 ± 0.1% | | 1.00 | 1.04 | 12.10 |
| 01-literal/sherlock-casei-ru | 746 | 6162.81 ± 0.4% | not timed | not timed | 3334.68 ± 0.2% | 31.59 ± 0.7% | not timed | not timed | 6170.15 ± 0.3% | | 1.00 | 1.85 | 195.08 |
| 01-literal/sherlock-zh | 30 | 18434.84 ± 0.7% | not timed | not timed | 18461.62 ± 3.2% | 2626.83 ± 18.6% | not timed | not timed | 18371.36 ± 0.9% | | 1.00 | 1.00 | 7.02 |
| 02-literal-alternate/sherlock-en | 714 | 6121.23 ± 0.4% | not timed | not timed | 3931.83 ± 0.4% | 16.66 ± 0.1% | not timed | not timed | 6131.66 ± 0.2% | | 1.00 | 1.56 | 367.48 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1972.00 ± 1.1% | not timed | not timed | 698.15 ± 0.3% | 11.04 ± 5.9% | not timed | not timed | 1978.85 ± 0.8% | | 1.00 | 2.82 | 178.68 |
| 02-literal-alternate/sherlock-ru | 899 | 5560.73 ± 0.1% | not timed | not timed | 3243.51 ± 0.1% | 22.65 ± 0.1% | not timed | not timed | 5571.29 ± 0.1% | | 1.00 | 1.71 | 245.47 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2053.47 ± 0.6% | not timed | not timed | 1223.26 ± 0.2% | 9.14 ± 0.2% | not timed | not timed | 2056.02 ± 0.5% | | 1.00 | 1.68 | 224.65 |
| 02-literal-alternate/sherlock-zh | 207 | 7361.85 ± 0.8% | not timed | not timed | 4167.36 ± 0.1% | 31.55 ± 0.1% | not timed | not timed | 7357.80 ± 0.3% | | 1.00 | 1.77 | 233.30 |
| 03-date/ascii | 111817 | 132.77 ± 0.8% | not timed | not timed | 95.45 ± 0.2% | 0.20 ± 3.0% | not timed | not timed | 133.22 ± 0.7% | | 1.00 | 1.39 | 665.39 |
| 04-ruff-noqa/real | 84 | 444.56 ± 0.1% | not timed | not timed | 479.18 ± 0.1% | 19.53 ± 0.2% | not timed | not timed | 445.52 ± 0.2% | | 1.00 | 0.93 | 22.77 |
| 04-ruff-noqa/tweaked | 44 | 842.09 ± 0.6% | not timed | not timed | 469.74 ± 0.2% | 365.62 ± 1.3% | not timed | not timed | 840.55 ± 0.5% | | 1.00 | 1.79 | 2.30 |
| 05-lexer-veryl/single | 124800 | 5.89 ± 0.5% | not timed | not timed | 5.35 ± 0.2% | 0.20 ± 2.2% | not timed | not timed | 5.90 ± 0.5% | | 1.00 | 1.10 | 28.96 |
| 06-cloud-flare-redos/original | 107 | 444.85 ± 0.3% | not timed | not timed | 217.54 ± 0.0% | 24.75 ± 0.3% | not timed | not timed | 446.04 ± 0.1% | | 1.00 | 2.04 | 17.97 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.93 ± 0.4% | not timed | not timed | 228.83 ± 0.1% | 26.64 ± 0.2% | not timed | not timed | 445.58 ± 0.3% | | 1.00 | 1.95 | 16.74 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.55 ± 0.3% | not timed | not timed | 257.02 ± 0.2% | 28.97 ± 0.1% | not timed | not timed | 627.31 ± 0.2% | | 1.00 | 2.44 | 21.66 |
| 07-unicode-character-data/parse-line | 558784 | 236.76 ± 0.3% | not timed | not timed | 181.86 ± 0.1% | 43.15 ± 4.8% | not timed | not timed | 243.04 ± 2.6% | | 0.97 | 1.30 | 5.49 |
| 08-words/all-english | 56691 | 125.16 ± 0.9% | not timed | not timed | 83.48 ± 0.2% | 12.53 ± 7.5% | not timed | not timed | 125.08 ± 1.0% | | 1.00 | 1.50 | 9.99 |
| 08-words/long-english | 839 | 616.84 ± 0.3% | not timed | not timed | 465.03 ± 4.1% | 32.51 ± 0.9% | not timed | not timed | 616.97 ± 0.2% | | 1.00 | 1.33 | 18.97 |
| 09-aws-keys/full | 0 | 1000.79 ± 0.1% | not timed | not timed | 510.33 ± 0.1% | 64.65 ± 3.5% | not timed | not timed | 1002.17 ± 0.2% | | 1.00 | 1.96 | 15.48 |
| 09-aws-keys/quick | 0 | 963.43 ± 0.1% | not timed | not timed | 999.92 ± 0.1% | 418.78 ± 0.2% | not timed | not timed | 963.87 ± 0.3% | | 1.00 | 0.96 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 580.39 ± 2.9% | not timed | not timed | 516.23 ± 0.6% | 19.53 ± 0.6% | not timed | not timed | 578.37 ± 1.8% | | 1.00 | 1.12 | 29.71 |
| 10-bounded-repeat/letters-ru | 3475 | 506.02 ± 0.6% | not timed | not timed | 478.13 ± 0.4% | 22.54 ± 17.9% | not timed | not timed | 507.34 ± 0.5% | | 1.00 | 1.06 | 22.45 |
| 10-bounded-repeat/context | 53 | 107.40 ± 2.2% | not timed | not timed | 66.17 ± 0.3% | 19.82 ± 0.2% | not timed | not timed | 107.64 ± 1.5% | | 1.00 | 1.62 | 5.42 |
| 10-bounded-repeat/capitals | 11 | 635.03 ± 8.0% | not timed | not timed | 618.67 ± 0.1% | 36.72 ± 0.1% | not timed | not timed | 635.72 ± 8.4% | | 1.00 | 1.03 | 17.30 |
| 11-unstructured-to-json/extract | 600 | 90.58 ± 0.3% | not timed | not timed | 78.23 ± 0.2% | 49.02 ± 1.7% | not timed | not timed | 90.56 ± 1.0% | | 1.00 | 1.16 | 1.85 |
| 12-dictionary/single | 1 | 558.50 ± 1.2% | not timed | not timed | 561.03 ± 0.1% | 0.41 ± 0.2% | not timed | not timed | 559.69 ± 1.2% | | 1.00 | 1.00 | 1368.31 |
| 14-quadratic/1x | 100 | 22.62 ± 1.9% | not timed | not timed | 10.05 ± 0.2% | 0.97 ± 2.6% | not timed | not timed | 22.51 ± 1.1% | | 1.00 | 2.25 | 23.21 |
| 14-quadratic/2x | 200 | 20.10 ± 1.0% | not timed | not timed | 5.55 ± 0.1% | 0.53 ± 1.5% | not timed | not timed | 20.05 ± 1.5% | | 1.00 | 3.62 | 37.97 |
| 14-quadratic/10x | 1000 | 12.43 ± 0.7% | not timed | not timed | 1.21 ± 0.0% | 0.11 ± 1.7% | not timed | not timed | 12.41 ± 0.9% | | 1.00 | 10.24 | 108.25 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.13 ± 1.6% | not timed | not timed | 0.34 ± 0.8% | 0.55 ± 4.5% | not timed | not timed | 1.11 ± 0.6% | | 1.01 | 3.29 | 2.05 |
| 04-ruff-noqa/compile-real | 1 | 120.94 ± 0.4% | not timed | not timed | 13.84 ± 0.5% | 138.76 ± 2.9% | not timed | not timed | 120.79 ± 1.8% | | 1.00 | 8.74 | 0.87 |
| 05-lexer-veryl/compile-single | 1 | 14.95 ± 1.5% | not timed | not timed | 2.54 ± 1.2% | 6.49 ± 2.3% | not timed | not timed | 14.89 ± 1.5% | | 1.00 | 5.89 | 2.30 |
| 07-unicode-character-data/compile | 1 | 124.37 ± 1.9% | not timed | not timed | 26.20 ± 0.2% | 36.41 ± 3.5% | not timed | not timed | 124.32 ± 0.4% | | 1.00 | 4.75 | 3.42 |
| 09-aws-keys/compile-full | 1 | 56.42 ± 0.5% | not timed | not timed | 8.34 ± 0.7% | 23.49 ± 0.5% | not timed | not timed | 56.40 ± 0.4% | | 1.00 | 6.77 | 2.40 |
| 09-aws-keys/compile-quick | 1 | 200.20 ± 1.5% | not timed | not timed | 47.90 ± 0.5% | 135.45 ± 0.7% | not timed | not timed | 200.26 ± 1.4% | | 1.00 | 4.18 | 1.48 |
| 10-bounded-repeat/compile-context | 1 | 68.64 ± 0.9% | not timed | not timed | 11.14 ± 0.3% | 16.25 ± 2.4% | not timed | not timed | 68.69 ± 1.5% | | 1.00 | 6.16 | 4.22 |
| 10-bounded-repeat/compile-capitals | 1 | 81.88 ± 0.7% | not timed | not timed | 8.06 ± 0.4% | 23.82 ± 1.0% | not timed | not timed | 81.79 ± 2.9% | | 1.00 | 10.16 | 3.44 |
| 11-unstructured-to-json/compile | 1 | 194.39 ± 0.8% | not timed | not timed | 41.46 ± 0.2% | 68.35 ± 2.1% | not timed | not timed | 193.88 ± 1.2% | | 1.00 | 4.69 | 2.84 |
| 12-dictionary/compile-single | 1 | 0.34 ± 1.9% | not timed | not timed | 0.07 ± 0.8% | 0.09 ± 12.8% | not timed | not timed | 0.34 ± 1.3% | | 1.00 | 5.04 | 3.71 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.83 ± 1.9% | not timed | not timed | 6.66 ± 0.5% | 0.57 ± 12.4% | not timed | not timed | 7.83 ± 0.4% | | 1.00 | 1.18 | 13.63 |
| dictionary/search/english-10 | 690 | 393.97 ± 6.3% | not timed | not timed | 164.72 ± 0.8% | 0.00 ± 0.6% | not timed | not timed | 392.70 ± 4.6% | | 1.00 | 2.39 | 140224.32 |
| dictionary/search/english-15 | 15 | 558.90 ± 1.4% | not timed | not timed | 557.62 ± 0.1% | 0.37 ± 0.1% | not timed | not timed | 560.70 ± 1.8% | | 1.00 | 1.00 | 1517.88 |
| folly/awyer-inn-busted | 1 | 21105.43 ± 0.1% | not timed | not timed | 144.03 ± 0.1% | 43.83 ± 0.1% | not timed | not timed | 21161.83 ± 0.1% | | 1.00 | 146.53 | 481.49 |
| folly/literal-never-match-rare | 0 | 21058.14 ± 0.3% | not timed | not timed | 19861.20 ± 0.3% | 40692.43 ± 0.8% | not timed | not timed | 21062.98 ± 0.2% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12693.18 ± 1.8% | not timed | not timed | 19811.82 ± 0.4% | 2182.82 ± 0.5% | not timed | not timed | 12703.92 ± 1.4% | | 1.00 | 0.64 | 5.82 |
| folly/literal-never-match-tricksy | 1 | 8969.02 ± 0.2% | not timed | not timed | 4414.23 ± 0.1% | 3051.52 ± 0.3% | not timed | not timed | 8982.96 ± 0.2% | | 1.00 | 2.03 | 2.94 |
| grep/every-line | 239963 | 1307.52 ± 0.5% | not timed | not timed | 965.95 ± 0.3% | 379.98 ± 20.4% | not timed | not timed | 1311.77 ± 0.6% | | 1.00 | 1.35 | 3.44 |
| grep/long-words-ascii | 5073 | 526.91 ± 0.2% | not timed | not timed | 468.69 ± 0.1% | 44.78 ± 6.4% | not timed | not timed | 526.00 ± 0.5% | | 1.00 | 1.12 | 11.77 |
| imported/leipzig/twain | 811 | 18700.33 ± 4.0% | not timed | not timed | 19340.54 ± 2.6% | 11720.95 ± 10.9% | not timed | not timed | 18667.01 ± 1.4% | | 1.00 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9544.25 ± 2.1% | not timed | not timed | 4234.57 ± 0.8% | 37.59 ± 0.5% | not timed | not timed | 9660.16 ± 2.1% | | 0.99 | 2.25 | 253.89 |
| imported/leipzig/shing | 1540 | 14088.91 ± 3.9% | not timed | not timed | 13314.41 ± 1.2% | 34.09 ± 0.1% | not timed | not timed | 14397.37 ± 3.9% | | 0.98 | 1.06 | 413.30 |
| imported/leipzig/huck-saw | 262 | 8134.02 ± 3.3% | not timed | not timed | 5575.32 ± 0.3% | 31.78 ± 0.2% | not timed | not timed | 8256.72 ± 3.9% | | 0.99 | 1.46 | 255.97 |
| imported/leipzig/word-ending-nn | 262 | 602.74 ± 0.1% | not timed | not timed | 615.78 ± 0.1% | 24.62 ± 1.1% | not timed | not timed | 604.32 ± 0.3% | | 1.00 | 0.98 | 24.48 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10186.56 ± 1.0% | not timed | not timed | 4473.23 ± 1.4% | 11.52 ± 0.2% | not timed | not timed | 10219.31 ± 1.7% | | 1.00 | 2.28 | 884.39 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7760.83 ± 2.1% | not timed | not timed | 5476.10 ± 0.2% | 16.93 ± 0.1% | not timed | not timed | 7904.80 ± 2.4% | | 0.98 | 1.42 | 458.51 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4169.61 ± 0.9% | not timed | not timed | 419.93 ± 1.9% | 11.07 ± 0.1% | not timed | not timed | 4158.58 ± 1.4% | | 1.00 | 9.93 | 376.58 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7323.83 ± 3.2% | not timed | not timed | 616.55 ± 0.0% | 11.15 ± 0.2% | not timed | not timed | 7292.78 ± 3.7% | | 1.00 | 11.88 | 657.06 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7154.82 ± 4.4% | not timed | not timed | 615.39 ± 0.0% | 9.75 ± 0.2% | not timed | not timed | 7249.80 ± 3.6% | | 0.99 | 11.63 | 733.93 |
| imported/leipzig/tom-river | 2 | 6452.12 ± 2.3% | not timed | not timed | 5132.84 ± 0.3% | 30.93 ± 0.1% | not timed | not timed | 6573.37 ± 2.3% | | 0.98 | 1.26 | 208.62 |
| imported/leipzig/ing | 78424 | 602.89 ± 0.4% | not timed | not timed | 570.45 ± 0.0% | 28.21 ± 3.3% | not timed | not timed | 602.96 ± 0.7% | | 1.00 | 1.06 | 21.38 |
| imported/leipzig/ing-whitespace | 55248 | 1912.45 ± 1.4% | not timed | not timed | 2060.01 ± 0.3% | 20.51 ± 2.8% | not timed | not timed | 1931.91 ± 0.8% | | 0.99 | 0.93 | 93.26 |
| imported/leipzig/awyer-inn | 209 | 6350.12 ± 1.4% | not timed | not timed | 4278.76 ± 0.1% | 22.69 ± 0.1% | not timed | not timed | 6395.91 ± 1.3% | | 0.99 | 1.48 | 279.82 |
| imported/leipzig/quotes-bounded | 8886 | 2395.86 ± 0.7% | not timed | not timed | 2992.27 ± 0.6% | 38.26 ± 0.1% | not timed | not timed | 2392.95 ± 0.8% | | 1.00 | 0.80 | 62.62 |
| imported/leipzig/non-ascii-alternate | 2 | 12777.94 ± 2.4% | not timed | not timed | 5651.68 ± 13.4% | 50.57 ± 0.1% | not timed | not timed | 12998.03 ± 20.8% | | 0.98 | 2.26 | 252.70 |
| imported/leipzig/math-symbols | 69 | 1978.11 ± 0.7% | not timed | not timed | 614.65 ± 0.0% | 36.50 ± 0.1% | not timed | not timed | 1977.49 ± 0.9% | | 1.00 | 3.22 | 54.20 |
| imported/leipzig/bounded-strings-ending-z | 0 | 573.28 ± 0.2% | not timed | not timed | 616.39 ± 0.1% | 22.46 ± 0.1% | not timed | not timed | 575.37 ± 0.1% | | 1.00 | 0.93 | 25.52 |
| imported/lh3lh3-reb/uri | 17549 | 916.08 ± 0.2% | not timed | not timed | 1073.10 ± 0.2% | 27.92 ± 2.2% | not timed | not timed | 917.21 ± 0.1% | | 1.00 | 0.85 | 32.81 |
| imported/lh3lh3-reb/email | 15057 | 1323.90 ± 0.1% | not timed | not timed | 1172.84 ± 0.1% | 30.77 ± 2.6% | not timed | not timed | 1327.13 ± 0.1% | | 1.00 | 1.13 | 43.02 |
| imported/lh3lh3-reb/date | 668 | 1104.59 ± 0.2% | not timed | not timed | 1044.20 ± 0.5% | 50.00 ± 3.9% | not timed | not timed | 1106.05 ± 0.2% | | 1.00 | 1.06 | 22.09 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 657.68 ± 0.2% | not timed | not timed | 423.39 ± 0.1% | 15.83 ± 1.3% | not timed | not timed | 657.73 ± 0.1% | | 1.00 | 1.55 | 41.56 |
| imported/mariomka/email | 92 | 23562.04 ± 1.3% | not timed | not timed | 29803.74 ± 0.6% | 32.80 ± 0.2% | not timed | not timed | 23637.14 ± 1.2% | | 1.00 | 0.79 | 718.32 |
| imported/mariomka/uri | 5301 | 5565.46 ± 1.1% | not timed | not timed | 6123.61 ± 0.3% | 32.58 ± 0.5% | not timed | not timed | 5609.37 ± 0.8% | | 0.99 | 0.91 | 170.83 |
| imported/mariomka/ip | 5 | 2567.31 ± 2.8% | not timed | not timed | 2951.35 ± 0.1% | 21.04 ± 0.3% | not timed | not timed | 2567.65 ± 3.1% | | 1.00 | 0.87 | 122.03 |
| imported/rsc/no-exponential | 0 | 605.89 ± 0.1% | not timed | not timed | 321.99 ± 0.1% | 23.87 ± 0.1% | not timed | not timed | 609.76 ± 0.1% | | 0.99 | 1.88 | 25.38 |
| imported/rsc/literal | 1 | 2123.99 ± 13.1% | not timed | not timed | 1532.32 ± 1.2% | 213.28 ± 14.3% | not timed | not timed | 2376.00 ± 12.8% | | 0.89 | 1.39 | 9.96 |
| imported/rsc/not-literal | 2 | 876.95 ± 0.1% | not timed | not timed | 723.91 ± 0.6% | 46.52 ± 0.6% | not timed | not timed | 876.71 ± 9.3% | | 1.00 | 1.21 | 18.85 |
| imported/rsc/match-class | 1 | 1717.84 ± 3.2% | not timed | not timed | 1613.04 ± 0.2% | 58.34 ± 13.9% | not timed | not timed | 1722.74 ± 0.3% | | 1.00 | 1.06 | 29.44 |
| imported/rsc/match-class-in-range | 1 | 1728.55 ± 0.0% | not timed | not timed | 2307.63 ± 5.0% | 59.68 ± 0.3% | not timed | not timed | 1722.87 ± 0.2% | | 1.00 | 0.75 | 28.96 |
| imported/rsc/match-class-unicode | 1 | 552.92 ± 0.4% | not timed | not timed | 513.04 ± 0.1% | 72.45 ± 8.1% | not timed | not timed | 550.89 ± 2.4% | | 1.00 | 1.08 | 7.63 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1442.66 ± 0.2% | not timed | not timed | 939.84 ± 0.1% | 229.54 ± 0.7% | not timed | not timed | 1446.77 ± 0.2% | | 1.00 | 1.54 | 6.29 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21578.65 ± 0.1% | not timed | not timed | 14337.55 ± 0.1% | 3506.99 ± 0.7% | not timed | not timed | 21651.91 ± 0.1% | | 1.00 | 1.51 | 6.15 |
| imported/rsc/anchored-literal-short-match | 4 | 716.27 ± 1.7% | not timed | not timed | 487.57 ± 0.2% | 82.03 ± 11.0% | not timed | not timed | 718.74 ± 1.3% | | 1.00 | 1.47 | 8.73 |
| imported/rsc/anchored-literal-long-match | 4 | 10765.02 ± 0.7% | not timed | not timed | 7303.73 ± 0.3% | 1222.77 ± 5.0% | not timed | not timed | 10777.51 ± 0.5% | | 1.00 | 1.47 | 8.80 |
| imported/rsc/one-pass-short | 17 | 431.79 ± 6.1% | not timed | not timed | 212.15 ± 0.1% | 30.75 ± 13.7% | not timed | not timed | 430.73 ± 1.8% | | 1.00 | 2.04 | 14.04 |
| imported/rsc/one-pass-short-not | 17 | 280.06 ± 2.5% | not timed | not timed | 226.04 ± 0.2% | 29.81 ± 10.1% | not timed | not timed | 278.59 ± 1.3% | | 1.01 | 1.24 | 9.39 |
| imported/rsc/one-pass-long-prefix | 26 | 381.36 ± 2.6% | not timed | not timed | 283.13 ± 0.7% | 108.12 ± 16.6% | not timed | not timed | 388.00 ± 8.3% | | 0.98 | 1.35 | 3.53 |
| imported/rsc/one-pass-long-prefix-not | 26 | 386.06 ± 2.0% | not timed | not timed | 282.85 ± 0.1% | 64.19 ± 19.8% | not timed | not timed | 384.35 ± 2.5% | | 1.00 | 1.36 | 6.01 |
| imported/rsc/long-needle1 | 31 | 21931.31 ± 0.1% | not timed | not timed | 20147.33 ± 0.1% | 3.76 ± 0.1% | not timed | not timed | 21911.76 ± 0.3% | | 1.00 | 1.09 | 5840.16 |
| imported/rsc/long-needle2 | 31 | 22086.08 ± 0.1% | not timed | not timed | 216.40 ± 0.3% | 3.75 ± 0.2% | not timed | not timed | 22075.50 ± 0.2% | | 1.00 | 102.06 | 5892.13 |
| imported/rsc/easy0-32 | 26 | 1405.77 ± 0.9% | not timed | not timed | 1602.84 ± 1.6% | 148.86 ± 15.6% | not timed | not timed | 1395.82 ± 1.6% | | 1.01 | 0.88 | 9.44 |
| imported/rsc/easy0-1k | 26 | 12826.77 ± 0.3% | not timed | not timed | 12607.89 ± 1.1% | 2312.25 ± 15.1% | not timed | not timed | 12820.92 ± 1.8% | | 1.00 | 1.02 | 5.55 |
| imported/rsc/easy0-32k | 26 | 22687.97 ± 1.5% | not timed | not timed | 20401.86 ± 0.1% | 18823.98 ± 22.4% | not timed | not timed | 22693.64 ± 0.1% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21574.44 ± 2.1% | not timed | not timed | 19936.88 ± 0.5% | 37475.10 ± 1.3% | not timed | not timed | 21656.31 ± 0.3% | | 1.00 | 1.08 | 0.58 |
| imported/rsc/easy1-32 | 19 | 790.66 ± 2.4% | not timed | not timed | 631.67 ± 0.3% | 130.24 ± 15.2% | not timed | not timed | 810.54 ± 0.1% | | 0.98 | 1.25 | 6.07 |
| imported/rsc/easy1-1k | 19 | 16511.24 ± 2.1% | not timed | not timed | 12846.68 ± 0.3% | 2467.14 ± 17.8% | not timed | not timed | 16631.13 ± 0.1% | | 0.99 | 1.29 | 6.69 |
| imported/rsc/easy1-32k | 19 | 517252.69 ± 0.2% | not timed | not timed | 408923.29 ± 0.2% | 20568.89 ± 25.2% | not timed | not timed | 521328.04 ± 0.1% | | 0.99 | 1.26 | 25.15 |
| imported/rsc/easy1-1mb | 19 | 16589933.66 ± 0.2% | not timed | not timed | 12906923.52 ± 0.0% | 37386.94 ± 2.5% | not timed | not timed | 16668984.68 ± 0.2% | | 1.00 | 1.29 | 443.74 |
| imported/rsc/medium-32 | 27 | 780.85 ± 1.9% | not timed | not timed | 633.71 ± 0.4% | 69.57 ± 12.3% | not timed | not timed | 779.06 ± 0.4% | | 1.00 | 1.23 | 11.22 |
| imported/rsc/medium-1k | 27 | 13907.67 ± 0.4% | not timed | not timed | 11303.33 ± 0.2% | 72.13 ± 0.1% | not timed | not timed | 13938.38 ± 0.4% | | 1.00 | 1.23 | 192.81 |
| imported/rsc/medium-32k | 27 | 431913.29 ± 0.7% | not timed | not timed | 347812.12 ± 0.1% | 48.77 ± 0.2% | not timed | not timed | 433704.94 ± 0.3% | | 1.00 | 1.24 | 8856.66 |
| imported/rsc/medium-1mb | 27 | 13806993.93 ± 1.4% | not timed | not timed | 11237045.16 ± 0.1% | 47.32 ± 0.2% | not timed | not timed | 13872963.71 ± 0.6% | | 1.00 | 1.23 | 291793.53 |
| imported/rsc/hard-32 | 58 | 420.38 ± 2.1% | not timed | not timed | 365.58 ± 0.5% | 49.59 ± 8.7% | not timed | not timed | 419.21 ± 0.4% | | 1.00 | 1.15 | 8.48 |
| imported/rsc/hard-1k | 27 | 13536.90 ± 0.5% | not timed | not timed | 11416.98 ± 0.3% | 36.52 ± 9.8% | not timed | not timed | 13513.29 ± 0.5% | | 1.00 | 1.19 | 370.70 |
| imported/rsc/hard-32k | 27 | 422649.91 ± 0.4% | not timed | not timed | 363597.70 ± 0.2% | 29.38 ± 0.1% | not timed | not timed | 421830.93 ± 0.4% | | 1.00 | 1.16 | 14383.93 |
| imported/rsc/hard-1mb | 51 | 8398101.65 ± 0.1% | not timed | not timed | 7252235.79 ± 0.3% | 29.42 ± 0.3% | not timed | not timed | 8277607.17 ± 0.2% | | 1.01 | 1.16 | 285491.57 |
| imported/rsc/reallyhard0-32 | 58 | 268.84 ± 2.5% | not timed | not timed | 225.97 ± 0.0% | 49.55 ± 9.0% | not timed | not timed | 267.72 ± 0.4% | | 1.00 | 1.19 | 5.43 |
| imported/rsc/reallyhard0-1k | 27 | 584.67 ± 0.3% | not timed | not timed | 585.39 ± 0.1% | 40.84 ± 0.1% | not timed | not timed | 582.04 ± 0.6% | | 1.00 | 1.00 | 14.32 |
| imported/rsc/reallyhard0-32k | 27 | 602.13 ± 0.2% | not timed | not timed | 617.38 ± 0.0% | 29.36 ± 0.2% | not timed | not timed | 598.78 ± 0.2% | | 1.01 | 0.98 | 20.51 |
| imported/rsc/reallyhard0-1mb | 51 | 573.83 ± 1.3% | not timed | not timed | 613.15 ± 0.1% | 29.42 ± 0.1% | not timed | not timed | 570.91 ± 0.2% | | 1.01 | 0.94 | 19.51 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.95 ± 1.9% | not timed | not timed | 195.63 ± 0.1% | 60.72 ± 15.8% | not timed | not timed | 291.63 ± 2.0% | | 1.00 | 1.49 | 4.81 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6889.05 ± 0.1% | not timed | not timed | 5894.09 ± 0.2% | 34.49 ± 0.6% | not timed | not timed | 6917.74 ± 0.1% | | 1.00 | 1.17 | 199.74 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21676.41 ± 0.1% | not timed | not timed | 19277.77 ± 0.1% | 24.91 ± 1.7% | not timed | not timed | 21757.29 ± 0.0% | | 1.00 | 1.12 | 870.18 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21886.38 ± 0.4% | not timed | not timed | 20042.41 ± 0.6% | 24.99 ± 3.8% | not timed | not timed | 21889.40 ± 0.7% | | 1.00 | 1.09 | 875.97 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.30 ± 2.3% | not timed | not timed | 212.48 ± 0.4% | 60.28 ± 13.1% | not timed | not timed | 286.22 ± 1.9% | | 1.00 | 1.34 | 4.73 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5871.12 ± 0.1% | not timed | not timed | 6170.55 ± 0.1% | 34.57 ± 0.5% | not timed | not timed | 5876.22 ± 0.2% | | 1.00 | 0.95 | 169.82 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21083.41 ± 0.1% | not timed | not timed | 19343.87 ± 0.1% | 25.12 ± 0.0% | not timed | not timed | 21160.21 ± 0.0% | | 1.00 | 1.09 | 839.36 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21025.37 ± 0.7% | not timed | not timed | 19296.41 ± 0.3% | 25.08 ± 1.6% | not timed | not timed | 21083.26 ± 0.3% | | 1.00 | 1.09 | 838.17 |
| imported/sherlock/name-sherlock | 776 | 19532.49 ± 2.1% | not timed | not timed | 18501.65 ± 0.3% | 10133.01 ± 29.2% | not timed | not timed | 19545.60 ± 2.0% | | 1.00 | 1.06 | 1.93 |
| imported/sherlock/name-holmes | 2766 | 14451.18 ± 1.5% | not timed | not timed | 15533.51 ± 0.7% | 3262.21 ± 11.8% | not timed | not timed | 14595.44 ± 1.3% | | 0.99 | 0.93 | 4.43 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19553.47 ± 2.1% | not timed | not timed | 18536.60 ± 0.3% | 8079.78 ± 23.9% | not timed | not timed | 19579.96 ± 2.4% | | 1.00 | 1.05 | 2.42 |
| imported/sherlock/name-sherlock-casei | 816 | 15344.16 ± 0.2% | not timed | not timed | 4016.25 ± 0.2% | 32.44 ± 0.2% | not timed | not timed | 15345.02 ± 0.3% | | 1.00 | 3.82 | 473.02 |
| imported/sherlock/name-holmes-casei | 2802 | 9282.45 ± 4.0% | not timed | not timed | 3312.27 ± 0.1% | 37.30 ± 0.3% | not timed | not timed | 9267.02 ± 1.4% | | 1.00 | 2.80 | 248.84 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12229.36 ± 0.3% | not timed | not timed | 3951.29 ± 0.1% | 32.45 ± 0.2% | not timed | not timed | 12227.93 ± 0.3% | | 1.00 | 3.10 | 376.83 |
| imported/sherlock/name-whitespace | 1461 | 15354.93 ± 0.3% | not timed | not timed | 14426.77 ± 0.2% | 7385.63 ± 28.9% | not timed | not timed | 15337.05 ± 1.6% | | 1.00 | 1.06 | 2.08 |
| imported/sherlock/name-alt1 | 1142 | 11614.10 ± 2.4% | not timed | not timed | 16170.33 ± 0.8% | 4157.73 ± 16.9% | not timed | not timed | 11638.12 ± 0.2% | | 1.00 | 0.72 | 2.79 |
| imported/sherlock/name-alt2 | 3542 | 8861.16 ± 0.4% | not timed | not timed | 3829.60 ± 0.1% | 31.18 ± 0.1% | not timed | not timed | 8873.62 ± 0.4% | | 1.00 | 2.31 | 284.19 |
| imported/sherlock/name-alt3 | 4507 | 5552.32 ± 0.5% | not timed | not timed | 3635.49 ± 0.1% | 9.84 ± 3.8% | not timed | not timed | 5565.11 ± 0.3% | | 1.00 | 1.53 | 564.38 |
| imported/sherlock/name-alt3-casei | 4593 | 1525.72 ± 1.9% | not timed | not timed | 285.46 ± 0.1% | 6.45 ± 0.2% | not timed | not timed | 1525.43 ± 1.4% | | 1.00 | 5.34 | 236.52 |
| imported/sherlock/name-alt4 | 3686 | 6398.28 ± 0.3% | not timed | not timed | 3777.80 ± 0.6% | 31.28 ± 0.2% | not timed | not timed | 6394.14 ± 0.3% | | 1.00 | 1.69 | 204.53 |
| imported/sherlock/name-alt4-casei | 4254 | 2794.67 ± 2.3% | not timed | not timed | 2584.66 ± 0.2% | 19.82 ± 0.1% | not timed | not timed | 2804.50 ± 1.1% | | 1.00 | 1.08 | 141.01 |
| imported/sherlock/name-alt5 | 4028 | 6366.99 ± 0.3% | not timed | not timed | 3744.42 ± 0.1% | 21.84 ± 0.1% | not timed | not timed | 6367.92 ± 0.2% | | 1.00 | 1.70 | 291.51 |
| imported/sherlock/name-alt5-casei | 4104 | 3496.22 ± 2.1% | not timed | not timed | 2234.24 ± 0.1% | 14.31 ± 0.3% | not timed | not timed | 3502.50 ± 0.6% | | 1.00 | 1.56 | 244.34 |
| imported/sherlock/no-match-uncommon | 0 | 21592.25 ± 0.8% | not timed | not timed | 19533.14 ± 1.2% | 35852.12 ± 0.7% | not timed | not timed | 21554.63 ± 0.5% | | 1.00 | 1.11 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19416.06 ± 0.3% | not timed | not timed | 19481.68 ± 0.6% | 1293.33 ± 0.2% | not timed | not timed | 19375.03 ± 0.3% | | 1.00 | 1.00 | 15.01 |
| imported/sherlock/no-match-really-common | 0 | 15243.57 ± 0.3% | not timed | not timed | 18624.65 ± 1.0% | 1277.30 ± 1.5% | not timed | not timed | 15244.02 ± 0.3% | | 1.00 | 0.82 | 11.93 |
| imported/sherlock/the-lower | 21654 | 2200.28 ± 6.9% | not timed | not timed | 2316.89 ± 0.5% | 232.91 ± 18.9% | not timed | not timed | 2202.32 ± 0.8% | | 1.00 | 0.95 | 9.45 |
| imported/sherlock/the-upper | 2223 | 11207.03 ± 8.5% | not timed | not timed | 13555.59 ± 0.9% | 2952.58 ± 24.6% | not timed | not timed | 12130.72 ± 8.5% | | 0.92 | 0.83 | 3.80 |
| imported/sherlock/the-casei | 23961 | 1910.69 ± 0.5% | not timed | not timed | 1320.24 ± 0.4% | 34.73 ± 0.3% | not timed | not timed | 1910.47 ± 0.1% | | 1.00 | 1.45 | 55.02 |
| imported/sherlock/everything-greedy | 581881 | 279.44 ± 1.1% | not timed | not timed | 164.22 ± 0.1% | 29.03 ± 32.9% | not timed | not timed | 278.96 ± 0.1% | | 1.00 | 1.70 | 9.62 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.45 ± 0.1% | not timed | not timed | 213.33 ± 0.7% | 33.08 ± 0.1% | not timed | not timed | 490.73 ± 0.1% | | 1.00 | 2.31 | 14.89 |
| imported/sherlock/letters | 447175 | 60.20 ± 0.4% | not timed | not timed | 33.22 ± 0.2% | 6.60 ± 2.8% | not timed | not timed | 59.80 ± 0.5% | | 1.01 | 1.81 | 9.11 |
| imported/sherlock/letters-upper | 14180 | 442.79 ± 2.3% | not timed | not timed | 370.74 ± 0.3% | 29.74 ± 24.1% | not timed | not timed | 445.23 ± 0.3% | | 0.99 | 1.19 | 14.89 |
| imported/sherlock/letters-lower | 432995 | 61.05 ± 1.1% | not timed | not timed | 33.73 ± 0.1% | 5.29 ± 35.0% | not timed | not timed | 61.14 ± 1.0% | | 1.00 | 1.81 | 11.55 |
| imported/sherlock/words | 447639 | 113.67 ± 0.4% | not timed | not timed | 82.89 ± 0.2% | 15.63 ± 34.1% | not timed | not timed | 113.72 ± 0.7% | | 1.00 | 1.37 | 7.27 |
| imported/sherlock/before-holmes | 4073 | 10324.84 ± 0.4% | not timed | not timed | 8416.84 ± 0.5% | 23.80 ± 2.5% | not timed | not timed | 10328.29 ± 0.6% | | 1.00 | 1.23 | 433.79 |
| imported/sherlock/before-after-holmes | 2593 | 9747.33 ± 0.9% | not timed | not timed | 9510.01 ± 0.2% | 24.02 ± 0.9% | not timed | not timed | 9765.19 ± 0.4% | | 1.00 | 1.02 | 405.78 |
| imported/sherlock/holmes-cochar-watson | 150 | 5221.46 ± 0.2% | not timed | not timed | 3427.86 ± 0.2% | 31.03 ± 0.1% | not timed | not timed | 5232.11 ± 0.2% | | 1.00 | 1.52 | 168.28 |
| imported/sherlock/holmes-coword-watson | 14309 | 1269.58 ± 4.2% | not timed | not timed | 1122.84 ± 0.2% | 6.78 ± 0.2% | not timed | not timed | 1274.78 ± 0.3% | | 1.00 | 1.13 | 187.12 |
| imported/sherlock/quotes | 14437 | 1453.06 ± 0.1% | not timed | not timed | 1765.09 ± 1.0% | 35.08 ± 0.3% | not timed | not timed | 1455.98 ± 0.3% | | 1.00 | 0.82 | 41.42 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17284.19 ± 0.3% | not timed | not timed | 15911.82 ± 1.0% | 36.76 ± 0.2% | not timed | not timed | 17268.02 ± 0.3% | | 1.00 | 1.09 | 470.17 |
| imported/sherlock/word-ending-n | 35297 | 471.61 ± 0.9% | not timed | not timed | 409.73 ± 0.1% | 23.35 ± 24.0% | not timed | not timed | 473.80 ± 0.2% | | 1.00 | 1.15 | 20.20 |
| imported/sherlock/repeated-class-negation | 2130 | 12512.96 ± 0.8% | not timed | not timed | 10786.52 ± 0.4% | 11.60 ± 0.1% | not timed | not timed | 12530.11 ± 0.4% | | 1.00 | 1.16 | 1078.37 |
| imported/sherlock/ing-suffix | 20547 | 560.80 ± 0.5% | not timed | not timed | 516.43 ± 0.1% | 28.90 ± 0.2% | not timed | not timed | 560.29 ± 0.2% | | 1.00 | 1.09 | 19.41 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1663.20 ± 0.8% | not timed | not timed | 2093.08 ± 0.3% | 20.53 ± 0.2% | not timed | not timed | 1661.38 ± 0.3% | | 1.00 | 0.79 | 81.00 |
| opt/accelerate/whole-line | 239963 | 458.12 ± 0.1% | not timed | not timed | 374.25 ± 0.4% | 92.32 ± 16.3% | not timed | not timed | 456.96 ± 0.3% | | 1.00 | 1.22 | 4.96 |
| opt/accelerate/non-dna | 16745 | 428.95 ± 0.8% | not timed | not timed | 400.21 ± 0.2% | 29.22 ± 21.3% | not timed | not timed | 431.06 ± 0.3% | | 1.00 | 1.07 | 14.68 |
| opt/backtrack/words-english | 40536 | 134.47 ± 0.2% | not timed | not timed | 98.01 ± 0.2% | 19.90 ± 6.4% | not timed | not timed | 133.97 ± 8.3% | | 1.00 | 1.37 | 6.76 |
| opt/fixed-length/too-small-ascii | 0 | 1337.99 ± 1.3% | not timed | not timed | 691.26 ± 2.0% | 80.21 ± 0.8% | not timed | not timed | 1336.43 ± 2.9% | | 1.00 | 1.94 | 16.68 |
| opt/fixed-length/too-big-ascii | 0 | 10341.78 ± 1.0% | not timed | not timed | 5751.95 ± 0.1% | 126.84 ± 3.1% | not timed | not timed | 10449.82 ± 0.9% | | 0.99 | 1.80 | 81.54 |
| opt/fixed-length/go33484-1 | 0 | 2005117.51 ± 0.7% | not timed | not timed | 1103315.82 ± 0.3% | 61545.58 ± 0.5% | not timed | not timed | 1998328.50 ± 0.4% | | 1.00 | 1.82 | 32.58 |
| opt/fixed-length/go33484-2 | 0 | 2005783.35 ± 0.9% | not timed | not timed | 1105475.84 ± 0.3% | 32178.39 ± 0.9% | not timed | not timed | 2001178.33 ± 0.6% | | 1.00 | 1.81 | 62.33 |
| opt/fixed-length/go33484-3 | 0 | 199898.72 ± 0.7% | not timed | not timed | 110506.83 ± 0.2% | 763.20 ± 0.7% | not timed | not timed | 199287.99 ± 1.3% | | 1.00 | 1.81 | 261.92 |
| opt/literal-alt/one-pattern | 1 | 561.03 ± 2.9% | not timed | not timed | 544.40 ± 0.3% | 0.40 ± 0.3% | not timed | not timed | 557.61 ± 1.6% | | 1.01 | 1.03 | 1389.30 |
| opt/onepass/fn-predicate | 916 | 380.24 ± 0.9% | not timed | not timed | 339.81 ± 0.3% | 199.58 ± 14.9% | not timed | not timed | 386.75 ± 0.4% | | 0.98 | 1.12 | 1.91 |
| opt/onepass/first-three-words-english | 35128 | 185.38 ± 1.5% | not timed | not timed | 205.97 ± 0.1% | 77.99 ± 14.4% | not timed | not timed | 185.59 ± 2.0% | | 1.00 | 0.90 | 2.38 |
| opt/prefilter/literal-english | 1 | 19475.89 ± 0.5% | not timed | not timed | 19750.86 ± 0.4% | 17299.72 ± 0.5% | not timed | not timed | 19471.75 ± 0.2% | | 1.00 | 0.99 | 1.13 |
| opt/prefilter/literal-casei-english | 1 | 13511.16 ± 0.2% | not timed | not timed | 4319.35 ± 0.2% | 32.63 ± 0.3% | not timed | not timed | 13519.85 ± 0.4% | | 1.00 | 3.13 | 414.05 |
| opt/prefilter/literal-russian | 1 | 21074.89 ± 0.5% | not timed | not timed | 19626.86 ± 0.5% | 3329.57 ± 0.6% | not timed | not timed | 21050.80 ± 0.5% | | 1.00 | 1.07 | 6.33 |
| opt/prefilter/literal-casei-russian | 1 | 8552.25 ± 0.7% | not timed | not timed | 3889.86 ± 0.2% | 31.78 ± 0.3% | not timed | not timed | 8558.07 ± 0.6% | | 1.00 | 2.20 | 269.08 |
| opt/prefilter/rust-functions | 948 | 6814.33 ± 0.2% | not timed | not timed | 9024.30 ± 0.5% | 1832.97 ± 5.3% | not timed | not timed | 6816.10 ± 10.0% | | 1.00 | 0.76 | 3.72 |
| opt/reverse-anchored/word-end | 1 | 29582896.06 ± 0.1% | not timed | not timed | 21063704.06 ± 0.3% | 50.50 ± 0.2% | not timed | not timed | 29534832.98 ± 0.1% | | 1.00 | 1.40 | 585796.30 |
| opt/reverse-inner/holmes | 2593 | 9723.12 ± 0.9% | not timed | not timed | 9540.06 ± 0.4% | 23.83 ± 1.1% | not timed | not timed | 9751.75 ± 0.6% | | 1.00 | 1.02 | 407.96 |
| opt/reverse-inner/email | 47 | 35776.62 ± 2.7% | not timed | not timed | 44917.92 ± 0.4% | 32.31 ± 0.5% | not timed | not timed | 36241.80 ± 1.7% | | 0.99 | 0.80 | 1107.24 |
| opt/reverse-inner/factored-prefix | 3542 | 594.85 ± 0.5% | not timed | not timed | 597.39 ± 0.2% | 12.53 ± 0.4% | not timed | not timed | 594.13 ± 1.1% | | 1.00 | 1.00 | 47.46 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20347.35 ± 0.1% | not timed | not timed | 611.72 ± 0.2% | 74.75 ± 0.1% | not timed | not timed | 20608.14 ± 0.2% | | 0.99 | 33.26 | 272.20 |
| opt/reverse-inner/no-quadratic-forward | 0 | 674.65 ± 4.8% | not timed | not timed | 288.02 ± 0.1% | 23.13 ± 0.6% | not timed | not timed | 670.11 ± 4.5% | | 1.01 | 2.34 | 29.16 |
| opt/reverse-suffix/holmes | 4073 | 10303.54 ± 0.5% | not timed | not timed | 8466.61 ± 0.2% | 23.97 ± 1.1% | not timed | not timed | 10324.45 ± 0.4% | | 1.00 | 1.22 | 429.89 |
| opt/reverse-suffix/no-quadratic | 0 | 20450.67 ± 0.2% | not timed | not timed | 611.29 ± 0.2% | 74.66 ± 0.0% | not timed | not timed | 20604.61 ± 0.1% | | 0.99 | 33.45 | 273.92 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.46 ± 2.4% | not timed | not timed | 133.74 ± 0.1% | 13.63 ± 13.1% | not timed | not timed | 158.84 ± 2.9% | | 1.01 | 1.20 | 11.77 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 160.83 ± 3.5% | not timed | not timed | 131.36 ± 0.1% | 12.95 ± 14.3% | not timed | not timed | 160.33 ± 2.6% | | 1.00 | 1.22 | 12.42 |
| reported/i1095-word-repetition/unicode-search | 512 | 202.73 ± 21.5% | not timed | not timed | 0.55 ± 0.5% | 112.43 ± 0.4% | not timed | not timed | 206.84 ± 23.3% | | 0.98 | 365.60 | 1.80 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.69 ± 0.2% | not timed | not timed | 294.45 ± 0.0% | 103.56 ± 3.2% | not timed | not timed | 321.20 ± 0.2% | | 1.00 | 1.09 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10236.64 ± 1.2% | not timed | not timed | 4521.79 ± 0.4% | 11.53 ± 0.1% | not timed | not timed | 10296.81 ± 1.3% | | 0.99 | 2.26 | 887.60 |
| reported/i13-subset-regex/original-unicode | 4094 | 10207.02 ± 5.7% | not timed | not timed | 252.01 ± 3.1% | 11.52 ± 1.5% | not timed | not timed | 10207.52 ± 1.5% | | 1.00 | 40.50 | 885.88 |
| reported/i13-subset-regex/big-ascii | 1955 | 9692.68 ± 2.8% | not timed | not timed | 68.01 ± 3.5% | 9.85 ± 0.2% | not timed | not timed | 9674.19 ± 2.8% | | 1.00 | 142.51 | 983.54 |
| reported/i13-subset-regex/big-unicode | 1955 | 9684.96 ± 3.3% | not timed | not timed | 12.29 ± 55.0% | 9.72 ± 0.1% | not timed | not timed | 9699.91 ± 2.9% | | 1.00 | 787.74 | 996.84 |
| reported/i13-subset-regex/huge-ascii | 55 | 9237.20 ± 2.7% | not timed | not timed | 10.99 ± 0.1% | 8.78 ± 0.0% | not timed | not timed | 9263.85 ± 2.9% | | 1.00 | 840.80 | 1052.14 |
| reported/i13-subset-regex/huge-unicode | 55 | 9240.71 ± 2.5% | not timed | not timed | 11.00 ± 0.3% | 8.78 ± 0.1% | not timed | not timed | 9272.66 ± 2.8% | | 1.00 | 839.90 | 1052.77 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.09 ± 0.1% | not timed | not timed | 11.05 ± 0.0% | 8.73 ± 1.0% | not timed | not timed | 6.04 ± 0.0% | | 1.01 | 0.55 | 0.70 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.08 ± 0.0% | not timed | not timed | 11.02 ± 0.3% | 8.74 ± 0.3% | not timed | not timed | 6.05 ± 0.0% | | 1.01 | 0.55 | 0.70 |
| reported/i787-keywords/ascii | 5674 | 481.20 ± 0.3% | not timed | not timed | 104.46 ± 0.1% | 6.59 ± 0.2% | not timed | not timed | 479.99 ± 0.3% | | 1.00 | 4.61 | 73.04 |
| reported/i787-keywords/opt-ascii | 5674 | 481.97 ± 0.2% | not timed | not timed | 275.79 ± 0.1% | 10.32 ± 0.2% | not timed | not timed | 479.92 ± 0.3% | | 1.00 | 1.75 | 46.69 |
| slow/quadratic-regex-1x | 100 | 7.17 ± 0.1% | not timed | not timed | 4.98 ± 0.3% | 0.05 ± 0.2% | not timed | not timed | 7.11 ± 0.2% | | 1.01 | 1.44 | 145.11 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.76 ± 0.3% | 0.01 ± 0.2% | not timed | not timed | 3.42 ± 0.1% | | 1.01 | 1.25 | 269.49 |
| slow/quadratic-haystack-1x | 100 | 22.45 ± 6.2% | not timed | not timed | 10.08 ± 0.2% | 1.01 ± 14.4% | not timed | not timed | 22.53 ± 1.8% | | 1.00 | 2.23 | 22.22 |
| slow/quadratic-haystack-2x | 200 | 20.13 ± 1.8% | not timed | not timed | 5.56 ± 0.1% | 0.55 ± 11.7% | not timed | not timed | 20.22 ± 1.6% | | 1.00 | 3.62 | 36.88 |
| unicode/codepoints/any-one | 1112064 | 291.88 ± 0.4% | not timed | not timed | 178.95 ± 0.2% | 18.21 ± 2.1% | not timed | not timed | 292.20 ± 0.3% | | 1.00 | 1.63 | 16.03 |
| unicode/codepoints/any-all | 4382592 | 291.72 ± 0.7% | not timed | not timed | 246.60 ± 0.4% | 116.50 ± 0.1% | not timed | not timed | 291.56 ± 0.5% | | 1.00 | 1.18 | 2.50 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.72 ± 0.3% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.82 ± 0.3% | not timed | not timed | 616.79 ± 0.1% | 134.87 ± 0.6% | not timed | not timed | 603.25 ± 0.4% | | 1.00 | 0.98 | 4.48 |
| unicode/overlapping-words/ascii | 6156 | 45.36 ± 0.4% | not timed | not timed | 39.37 ± 0.1% | 3.94 ± 0.3% | not timed | not timed | 45.36 ± 0.3% | | 1.00 | 1.15 | 11.52 |
| unicode/overlapping-words/english | 6156 | 26.50 ± 3.4% | not timed | not timed | 6.14 ± 0.4% | 2.33 ± 0.3% | not timed | not timed | 26.26 ± 3.7% | | 1.01 | 4.31 | 11.37 |
| unicode/overlapping-words/russian | 5710 | 13.03 ± 7.0% | not timed | not timed | 5.38 ± 0.2% | 6.22 ± 10.9% | not timed | not timed | 12.82 ± 0.2% | | 1.02 | 2.42 | 2.09 |
| unicode/word/boundary-any-english | 450561 | 125.88 ± 7.6% | not timed | not timed | 82.49 ± 0.1% | 12.02 ± 29.1% | not timed | not timed | 125.83 ± 1.6% | | 1.00 | 1.53 | 10.47 |
| unicode/word/boundary-long-english | 3466 | 608.29 ± 0.7% | not timed | not timed | 604.77 ± 0.1% | 32.76 ± 0.4% | not timed | not timed | 608.01 ± 1.9% | | 1.00 | 1.01 | 18.57 |
| unicode/word/around-holmes-english | 27 | 18116.04 ± 0.4% | not timed | not timed | 19387.90 ± 0.5% | 22.27 ± 1.6% | not timed | not timed | 18107.75 ± 0.6% | | 1.00 | 0.93 | 813.42 |
| wild/bibleref/long | 874 | 568.87 ± 0.2% | not timed | not timed | 586.42 ± 0.1% | 6.82 ± 0.4% | not timed | not timed | 567.21 ± 0.3% | | 1.00 | 0.97 | 83.46 |
| wild/bibleref/short | 30 | 29.43 ± 2.1% | not timed | not timed | 32.46 ± 0.5% | 14.08 ± 10.5% | not timed | not timed | 29.70 ± 2.2% | | 0.99 | 0.91 | 2.09 |
| wild/bibleref/line | 874 | 397.30 ± 0.1% | not timed | not timed | 223.88 ± 0.2% | 9.10 ± 0.1% | not timed | not timed | 395.84 ± 0.2% | | 1.00 | 1.77 | 43.67 |
| wild/caddy/caddy | 6 | 419.70 ± 2.6% | not timed | not timed | 248.26 ± 0.0% | 67.07 ± 13.7% | not timed | not timed | 419.15 ± 0.2% | | 1.00 | 1.69 | 6.26 |
| wild/dot-star-capture/rust-src-tools | 6 | 1057.75 ± 0.7% | not timed | not timed | 344.38 ± 0.4% | 13.52 ± 0.1% | not timed | not timed | 1057.03 ± 0.9% | | 1.00 | 3.07 | 78.24 |
| wild/ruff/noqa | 84 | 443.99 ± 0.3% | not timed | not timed | 478.97 ± 0.2% | 19.64 ± 2.2% | not timed | not timed | 443.96 ± 0.1% | | 1.00 | 0.93 | 22.60 |
| wild/ruff/unnecessary-coding-comment | 16 | 978.54 ± 0.4% | not timed | not timed | 704.17 ± 0.1% | 136.16 ± 10.9% | not timed | not timed | 979.77 ± 0.4% | | 1.00 | 1.39 | 7.19 |
| wild/ruff/string-quote-prefix | 2972 | 1413.27 ± 0.6% | not timed | not timed | 502.85 ± 0.1% | 316.80 ± 25.4% | not timed | not timed | 1412.88 ± 0.6% | | 1.00 | 2.81 | 4.46 |
| wild/ruff/space-around-operator | 1224378 | 226.19 ± 1.8% | not timed | not timed | 190.00 ± 0.1% | 18.48 ± 2.3% | not timed | not timed | 226.50 ± 1.8% | | 1.00 | 1.19 | 12.24 |
| wild/ruff/shebang | 282 | 1020.70 ± 0.3% | not timed | not timed | 328.27 ± 0.3% | 111.87 ± 9.6% | not timed | not timed | 1020.25 ± 0.4% | | 1.00 | 3.11 | 9.12 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13590.35 ± 0.1% | not timed | not timed | 13847.64 ± 0.4% | 6926.28 ± 0.8% | not timed | not timed | 13562.37 ± 0.4% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12914.93 ± 0.1% | not timed | not timed | 13487.85 ± 0.7% | 6424.12 ± 0.6% | not timed | not timed | 12885.90 ± 0.3% | | 1.00 | 0.96 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12702.85 ± 0.4% | not timed | not timed | 13707.24 ± 0.5% | 6627.85 ± 1.2% | not timed | not timed | 12695.02 ± 0.3% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9755.02 ± 0.4% | not timed | not timed | 13665.51 ± 0.4% | 6762.51 ± 1.3% | not timed | not timed | 9740.21 ± 0.1% | | 1.00 | 0.71 | 1.44 |
| wild/url/search | 234965 | 458.96 ± 0.4% | not timed | not timed | 65.69 ± 0.8% | 2.19 ± 0.6% | not timed | not timed | 464.58 ± 0.6% | | 0.99 | 6.99 | 209.67 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 56.6% | not timed | not timed | 0.01 ± 1.3% | 0.01 ± 15.8% | not timed | not timed | 0.03 ± 67.1% | | 1.00 | 3.04 | 3.87 |
| dictionary/compile/english-15 | 1 | 0.34 ± 26.9% | not timed | not timed | 0.07 ± 0.9% | 0.11 ± 15.2% | not timed | not timed | 0.34 ± 0.8% | | 1.00 | 4.94 | 3.20 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 1.2% | not timed | not timed | 0.02 ± 1.3% | 35.34 ± 3.1% | not timed | not timed | 0.23 ± 1.5% | | 1.00 | 12.15 | 0.0066 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.92 ± 4.7% | not timed | not timed | 11.55 ± 0.5% | 53.23 ± 18.5% | not timed | not timed | 47.95 ± 2.1% | | 1.00 | 4.15 | 0.90 |
| reported/i787-keywords/compile | 1 | 36.33 ± 3.1% | not timed | not timed | 2.14 ± 0.8% | 17.12 ± 19.5% | not timed | not timed | 35.95 ± 16.6% | | 1.01 | 17.01 | 2.12 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 424.11 ± 4.3% | not timed | not timed | 122.39 ± 0.1% | 577.48 ± 23.1% | not timed | not timed | 431.50 ± 2.2% | | 0.98 | 3.47 | 0.73 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 49.94 ± 1.3% | not timed | not timed | 4.10 ± 0.6% | 42.75 ± 7.5% | not timed | not timed | 49.71 ± 3.2% | | 1.00 | 12.17 | 1.17 |
| unicode/compile/one-letter | 53 | 6.62 ± 3.3% | not timed | not timed | 4.56 ± 0.5% | 64.92 ± 7.3% | not timed | not timed | 6.61 ± 11.1% | | 1.00 | 1.45 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.04 ± 17.9% | not timed | not timed | 0.10 ± 0.3% | 65.52 ± 7.3% | not timed | not timed | 1.06 ± 17.9% | | 0.98 | 10.41 | 0.0158 |
| unicode/compile/fifty-letters-ascii | 1 | 244.58 ± 9.7% | not timed | not timed | 53.19 ± 0.7% | 197.75 ± 8.3% | not timed | not timed | 248.11 ± 15.6% | | 0.99 | 4.60 | 1.24 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 373.18 ± 24.2% | not timed | not timed | 47.53 ± 0.6% | 691.96 ± 10.2% | not timed | not timed | 377.66 ± 20.4% | | 0.99 | 7.85 | 0.54 |
| unicode/compile/match-every-line-ascii | 4 | 678.78 ± 2.7% | not timed | not timed | 146.03 ± 0.2% | 648.13 ± 14.8% | not timed | not timed | 688.08 ± 15.5% | | 0.99 | 4.65 | 1.05 |
| unicode/compile/negated-class-matches-codepoint | 1 | 325.75 ± 5.2% | not timed | not timed | 51.06 ± 0.3% | 1249.87 ± 2.7% | not timed | not timed | 341.12 ± 6.4% | | 0.95 | 6.38 | 0.26 |
| wild/bibleref/compile | 3 | 5.90 ± 4.9% | not timed | not timed | 1.95 ± 0.7% | 31.05 ± 9.8% | not timed | not timed | 5.92 ± 2.5% | | 1.00 | 3.03 | 0.19 |
| wild/url/compile | 1 | 0.55 ± 16.2% | not timed | not timed | 0.14 ± 0.4% | 0.45 ± 34.4% | not timed | not timed | 0.55 ± 14.8% | | 1.00 | 3.82 | 1.23 |

