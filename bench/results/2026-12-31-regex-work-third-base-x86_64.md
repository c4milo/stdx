# bench-regex

| Field | Value |
|---|---|
| Commit | e80c806c |
| Version | v0.14.0+39 |
| Runner label | ubuntu-26.04 |
| Image version | 20261220.41.1 |
| CPU model | INTEL(R) XEON(R) PLATINUM 8573C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/52969251503 |
| Date | 2026-12-31 |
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
| literal: a word | 217 | 25316.90 ± 0.6% | 9232.87 ± 1.0% | 29.44 ± 1.9% | 23149.97 ± 1.1% | 8868.08 ± 8.0% | 11.75 ± 0.7% | 88.42 ± 0.9% | 25345.66 ± 1.5% | 2.74 | 1.00 | 1.09 | 2.85 |
| literal: a word that is not there | 0 | 29018.94 ± 1.6% | 8297.55 ± 2.1% | 29.48 ± 2.8% | 25532.13 ± 1.6% | 28780.20 ± 2.1% | 11.43 ± 1.4% | 83.52 ± 1.2% | 29008.42 ± 1.3% | 3.50 | 1.00 | 1.14 | 1.01 |
| literal: one of four words | 661 | 10127.31 ± 2.3% | 1374.81 ± 0.6% | 16.80 ± 1.5% | 7586.58 ± 1.9% | 22.59 ± 1.2% | 3.46 ± 0.4% | 6.45 ± 0.7% | 10159.04 ± 4.7% | 7.37 | 1.00 | 1.33 | 448.34 |
| literal: a word in any case | 217 | 22298.39 ± 1.8% | 1482.84 ± 1.3% | 21.77 ± 1.7% | 7794.33 ± 1.7% | 42.77 ± 1.1% | refused | differs | 22136.52 ± 1.9% | 15.04 | 1.01 | 2.86 | 521.38 |
| literal: an href attribute | 33 | 22062.43 ± 2.1% | 501.34 ± 0.5% | 26.27 ± 1.3% | 20942.29 ± 2.2% | 2001.31 ± 1.0% | 8.44 ± 0.4% | 76.99 ± 0.7% | 22173.50 ± 2.1% | 44.01 | 0.99 | 1.05 | 11.02 |
| literal: a word, second text | 123 | 26753.18 ± 3.1% | 3871.46 ± 1.1% | 28.55 ± 5.8% | 23207.85 ± 26.9% | 6731.25 ± 6.4% | 15.48 ± 0.8% | 74.99 ± 1.3% | 26621.81 ± 3.3% | 6.91 | 1.00 | 1.15 | 3.97 |
| class: two capitalized words | 1331 | 860.73 ± 1.2% | 493.40 ± 0.3% | 27.06 ± 1.1% | 473.56 ± 0.8% | 37.48 ± 5.5% | 9.98 ± 3.9% | 63.46 ± 2.9% | 863.22 ± 4.5% | 1.74 | 1.00 | 1.82 | 22.96 |
| class: a word that ends in ing | 3399 | 472.58 ± 0.1% | 472.72 ± 1.2% | 18.34 ± 0.7% | 445.52 ± 0.6% | 27.25 ± 7.3% | 5.63 ± 0.5% | 16.97 ± 1.7% | 473.81 ± 1.1% | 1.00 | 1.00 | 1.06 | 17.34 |
| class: a word in capitals | 2332 | 1220.93 ± 1.3% | 502.26 ± 0.9% | 28.84 ± 1.1% | 466.48 ± 1.0% | 40.49 ± 4.6% | 11.97 ± 0.3% | 80.36 ± 0.6% | 1219.40 ± 0.7% | 2.43 | 1.00 | 2.62 | 30.15 |
| class: a number | 8288 | 2475.52 ± 0.3% | 693.96 ± 0.9% | 27.95 ± 3.3% | 1632.32 ± 0.9% | 40.05 ± 10.6% | 0.33 ± 0.3% | 56.04 ± 0.9% | 2465.90 ± 1.0% | 3.57 | 1.00 | 1.52 | 61.82 |
| class: two capitalized words, second text | 5359 | 422.81 ± 0.6% | 429.47 ± 0.7% | 24.57 ± 0.6% | 392.82 ± 0.9% | 31.52 ± 11.7% | 13.02 ± 0.3% | 57.99 ± 1.0% | 423.24 ± 0.4% | 0.98 | 1.00 | 1.08 | 13.42 |
| other: a word between two words | 6104 | 709.31 ± 0.6% | 491.39 ± 0.2% | 24.39 ± 2.6% | 670.95 ± 0.9% | 101.11 ± 8.2% | 7.64 ± 0.6% | 67.09 ± 3.3% | 706.84 ± 0.7% | 1.44 | 1.00 | 1.06 | 7.02 |
| other: a number before a unit, second text | 1481 | 7310.04 ± 5.1% | 926.58 ± 3.2% | 27.25 ± 1.8% | 7018.98 ± 1.6% | 38.39 ± 0.9% | 13.67 ± 0.8% | 62.33 ± 1.5% | 7440.02 ± 2.5% | 7.89 | 0.98 | 1.04 | 190.44 |
| other: a heading's start tag | 110 | 15411.57 ± 0.9% | 605.94 ± 0.8% | 28.58 ± 0.5% | 2043.64 ± 0.8% | 1492.14 ± 6.2% | 10.45 ± 0.9% | 90.60 ± 1.1% | 15470.78 ± 1.7% | 25.43 | 1.00 | 7.54 | 10.33 |
| other: a whole word | 217 | 19521.95 ± 2.3% | 493.94 ± 0.6% | 28.39 ± 0.5% | 18484.10 ± 4.8% | 44.10 ± 1.1% | 9.97 ± 1.0% | 52.35 ± 3.6% | 19441.20 ± 2.2% | 39.52 | 1.00 | 1.06 | 442.65 |
| other: a line's first word, second text | 3716 | 2089.12 ± 4.6% | 487.50 ± 0.5% | 28.42 ± 0.5% | 1915.08 ± 0.6% | 60.92 ± 7.7% | refused | refused | 2083.86 ± 4.7% | 4.29 | 1.00 | 1.09 | 34.29 |
| other: fourteen octets before an x | 87 | 23973.82 ± 2.5% | 242.68 ± 0.7% | 7.28 ± 1.9% | 3276.23 ± 0.7% | 8.86 ± 0.9% | differs | 15.76 ± 3.7% | 24021.55 ± 2.7% | 98.79 | 1.00 | 7.32 | 2706.87 |
| other: a Greek word | 21815 | 481.83 ± 1.7% | 367.91 ± 1.1% | 37.75 ± 3.0% | 239.32 ± 3.3% | 43.39 ± 10.4% | differs | refused | 481.71 ± 3.5% | 1.31 | 1.00 | 2.01 | 11.10 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 23.62 ± 9.2% | 23.54 ± 2.6% | 0.91 ± 2.4% | 16.41 ± 0.9% | 2.44 ± 1.8% | differs | 3.73 ± 0.5% | 23.59 ± 0.9% | 1.00 | 1.00 | 1.44 | 9.68 |
| a UUID | 32895 | 22.56 ± 0.7% | 22.52 ± 0.6% | 0.68 ± 3.6% | 12.65 ± 0.9% | 2.46 ± 2.4% | 0.57 ± 1.7% | 3.07 ± 1.7% | 22.55 ± 0.9% | 1.00 | 1.00 | 1.78 | 9.18 |
| an IPv4 address | 33176 | 29.94 ± 1.1% | 29.99 ± 0.6% | 1.95 ± 0.5% | 23.93 ± 0.8% | 5.84 ± 0.6% | differs | 3.43 ± 0.8% | 29.84 ± 1.5% | 1.00 | 1.00 | 1.25 | 5.12 |
| a date and time | 32954 | 29.50 ± 1.0% | 29.50 ± 0.8% | 1.46 ± 0.7% | 18.36 ± 1.3% | 7.55 ± 1.0% | 1.05 ± 0.9% | 6.76 ± 3.1% | 29.50 ± 0.6% | 1.00 | 1.00 | 1.61 | 3.91 |
| a field path | 32606 | 25.26 ± 2.7% | 25.25 ± 3.9% | 1.01 ± 2.3% | 18.88 ± 1.5% | 2.73 ± 3.7% | differs | 2.32 ± 1.7% | 25.27 ± 0.5% | 1.00 | 1.00 | 1.34 | 9.26 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 9.63 ± 1.3% | 9.65 ± 1.0% | 9.61 ± 0.8% | 11.66 ± 0.8% | 5.01 ± 4.8% | 0.85 ± 4.0% | none | 9.66 ± 1.2% | 1.00 | 1.00 | 0.83 | 1.92 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 267.54 ± 0.5% | 268.00 ± 0.5% | 312.27 ± 1.8% | 84.25 ± 5.9% | 196.69 ± 4.4% | 550.15 ± 2.2% | 3224.52 ± 0.9% | 267.31 ± 0.9% | 1.00 | 1.00 | 3.18 | 1.36 |
| a UUID | 62 | 175.11 ± 0.7% | 175.04 ± 5.3% | 194.18 ± 0.3% | 45.40 ± 1.1% | 90.34 ± 1.3% | 199.22 ± 1.0% | 4050.16 ± 3.0% | 175.43 ± 0.5% | 1.00 | 1.00 | 3.86 | 1.94 |
| an IPv4 address | 29 | 456.23 ± 0.6% | 454.60 ± 2.2% | 597.19 ± 1.1% | 75.08 ± 0.7% | 118.56 ± 1.2% | 342.75 ± 1.7% | 6942.94 ± 1.1% | 454.96 ± 0.8% | 1.00 | 1.00 | 6.08 | 3.85 |
| a date and time | 56 | 324.89 ± 0.7% | 324.20 ± 10.1% | 390.79 ± 0.4% | 71.16 ± 0.6% | 124.53 ± 1.1% | 356.37 ± 3.6% | 4342.70 ± 1.4% | 324.97 ± 0.7% | 1.00 | 1.00 | 4.57 | 2.61 |
| a field path | 39 | 284.88 ± 0.6% | 284.14 ± 0.8% | 334.10 ± 0.9% | 78.31 ± 2.4% | 183.52 ± 40.0% | 582.92 ± 3.6% | 4131.91 ± 0.8% | 283.28 ± 1.5% | 1.00 | 1.01 | 3.64 | 1.55 |
| literal: a word | 7 | 714.29 ± 1.1% | 767.40 ± 0.8% | 1251.18 ± 2.0% | 534.01 ± 1.9% | 600.86 ± 3.3% | 1171.95 ± 0.8% | 24807.63 ± 0.7% | 711.62 ± 0.3% | 0.93 | 1.00 | 1.34 | 1.19 |
| literal: a word that is not there | 8 | 681.13 ± 0.9% | 740.04 ± 0.9% | 1169.07 ± 2.6% | 489.93 ± 0.8% | 575.79 ± 16.2% | 1086.45 ± 2.6% | 24367.81 ± 2.1% | 679.04 ± 0.7% | 0.92 | 1.00 | 1.39 | 1.18 |
| literal: one of four words | 26 | 268.46 ± 1.8% | 427.57 ± 0.8% | 545.05 ± 0.9% | 37.61 ± 1.2% | 226.37 ± 1.7% | 417.25 ± 1.0% | 15731.19 ± 1.6% | 270.39 ± 0.6% | 0.63 | 0.99 | 7.14 | 1.19 |
| literal: a word in any case | 11 | 482.71 ± 0.7% | 521.74 ± 0.8% | 710.79 ± 0.3% | 12.96 ± 1.3% | 628.48 ± 1.8% | refused | 21955.17 ± 1.8% | 483.63 ± 0.5% | 0.93 | 1.00 | 37.23 | 0.77 |
| literal: an href attribute | 12 | 363.24 ± 0.7% | 380.82 ± 0.9% | 482.86 ± 0.9% | 37.41 ± 0.6% | 459.92 ± 1.1% | 917.44 ± 0.6% | 18335.82 ± 2.9% | 362.97 ± 1.3% | 0.95 | 1.00 | 9.71 | 0.79 |
| literal: a word, second text | 10 | 615.84 ± 0.9% | 680.25 ± 1.6% | 1039.64 ± 1.8% | 443.89 ± 2.5% | 507.14 ± 5.0% | 947.57 ± 1.0% | 23595.70 ± 0.3% | 613.11 ± 3.5% | 0.91 | 1.00 | 1.39 | 1.21 |
| class: two capitalized words | 23 | 505.44 ± 0.9% | 530.55 ± 0.5% | 733.08 ± 0.9% | 102.10 ± 0.5% | 472.27 ± 0.8% | 866.90 ± 6.7% | 5895.72 ± 0.8% | 505.64 ± 0.7% | 0.95 | 1.00 | 4.95 | 1.07 |
| class: a word that ends in ing | 9 | 640.46 ± 0.6% | 728.08 ± 0.4% | 1150.91 ± 0.8% | 131.76 ± 1.3% | 688.04 ± 0.9% | 1352.12 ± 0.6% | 15180.10 ± 1.6% | 639.69 ± 0.5% | 0.88 | 1.00 | 4.86 | 0.93 |
| class: a word in capitals | 16 | 581.51 ± 2.4% | 616.45 ± 1.5% | 917.82 ± 0.5% | 134.59 ± 3.7% | 694.25 ± 1.6% | 1230.63 ± 0.8% | 7828.95 ± 2.1% | 581.62 ± 5.7% | 0.94 | 1.00 | 4.32 | 0.84 |
| class: a number | 6 | 745.54 ± 6.2% | 815.47 ± 5.6% | 1392.75 ± 3.7% | 33.82 ± 0.2% | 1274.50 ± 1.8% | 2428.88 ± 2.5% | 20441.98 ± 0.3% | 747.66 ± 0.6% | 0.91 | 1.00 | 22.04 | 0.58 |
| class: two capitalized words, second text | 23 | 503.70 ± 1.0% | 531.98 ± 0.6% | 732.19 ± 4.3% | 98.70 ± 1.2% | 463.09 ± 12.0% | 905.29 ± 0.9% | 5882.10 ± 0.6% | 504.44 ± 1.0% | 0.95 | 1.00 | 5.10 | 1.09 |
| other: a word between two words | 13 | 592.80 ± 2.3% | 620.55 ± 0.5% | 918.86 ± 0.3% | 135.07 ± 1.0% | 463.76 ± 2.2% | 973.40 ± 0.7% | 13572.18 ± 1.6% | 593.92 ± 1.2% | 0.96 | 1.00 | 4.39 | 1.28 |
| other: a number before a unit, second text | 15 | 485.61 ± 8.2% | 546.00 ± 2.5% | 758.96 ± 1.4% | 32.11 ± 2.0% | 576.88 ± 0.8% | 1104.88 ± 2.0% | 14153.93 ± 6.9% | 486.26 ± 9.3% | 0.89 | 1.00 | 15.12 | 0.84 |
| other: a heading's start tag | 13 | 376.84 ± 0.6% | 386.54 ± 0.4% | 492.37 ± 8.1% | 36.78 ± 7.2% | 559.92 ± 17.2% | 1021.87 ± 1.6% | 15717.60 ± 0.7% | 376.74 ± 2.0% | 0.97 | 1.00 | 10.25 | 0.67 |
| other: a whole word | 11 | 637.95 ± 0.6% | 685.55 ± 0.8% | 1042.32 ± 2.4% | 117.18 ± 0.4% | 532.52 ± 2.0% | 978.39 ± 2.1% | 23963.71 ± 0.4% | 638.13 ± 1.0% | 0.93 | 1.00 | 5.44 | 1.20 |
| other: a line's first word, second text | 17 | 584.48 ± 0.8% | 644.70 ± 0.7% | 953.17 ± 0.7% | 128.36 ± 0.6% | 636.81 ± 3.2% | refused | refused | 588.70 ± 9.3% | 0.91 | 0.99 | 4.55 | 0.92 |
| other: fourteen octets before an x | 16 | 95.52 ± 0.9% | 135.69 ± 1.2% | 154.24 ± 1.9% | 14.23 ± 0.3% | 406.54 ± 12.0% | 477.35 ± 0.8% | 11990.49 ± 0.6% | 95.60 ± 0.7% | 0.70 | 1.00 | 6.71 | 0.23 |
| other: a Greek word | 8 | 533.46 ± 0.9% | 705.26 ± 0.7% | 1137.09 ± 0.2% | 46.72 ± 0.6% | 1241.18 ± 13.0% | 2299.30 ± 0.6% | refused | 533.68 ± 1.0% | 0.76 | 1.00 | 11.42 | 0.43 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 26460.78 ± 1.3% | not timed | not timed | 20247.02 ± 0.8% | 1978.71 ± 9.2% | not timed | not timed | 26443.89 ± 1.0% | | 1.00 | 1.31 | 13.37 |
| 01-literal/sherlock-casei-en | 522 | 21763.46 ± 1.0% | not timed | not timed | 6488.84 ± 0.5% | 29.18 ± 10.1% | not timed | not timed | 21861.02 ± 0.9% | | 1.00 | 3.35 | 745.88 |
| 01-literal/sherlock-ru | 724 | 25503.04 ± 0.8% | not timed | not timed | 20316.71 ± 1.2% | 1094.24 ± 6.1% | not timed | not timed | 25633.19 ± 1.1% | | 0.99 | 1.26 | 23.31 |
| 01-literal/sherlock-casei-ru | 746 | 8672.49 ± 4.1% | not timed | not timed | 5122.09 ± 1.0% | 31.89 ± 1.8% | not timed | not timed | 8675.28 ± 0.4% | | 1.00 | 1.69 | 271.94 |
| 01-literal/sherlock-zh | 30 | 27474.71 ± 4.4% | not timed | not timed | 24341.31 ± 0.5% | 1229.48 ± 0.7% | not timed | not timed | 27480.19 ± 0.2% | | 1.00 | 1.13 | 22.35 |
| 02-literal-alternate/sherlock-en | 714 | 9448.29 ± 1.8% | not timed | not timed | 7235.80 ± 0.6% | 17.14 ± 1.8% | not timed | not timed | 9417.78 ± 1.3% | | 1.00 | 1.31 | 551.23 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1763.21 ± 1.1% | not timed | not timed | 1857.49 ± 0.2% | 10.11 ± 0.5% | not timed | not timed | 1758.36 ± 2.6% | | 1.00 | 0.95 | 174.37 |
| 02-literal-alternate/sherlock-ru | 899 | 7553.43 ± 1.4% | not timed | not timed | 3951.29 ± 3.9% | 20.36 ± 1.0% | not timed | not timed | 7560.42 ± 1.5% | | 1.00 | 1.91 | 370.93 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 1824.68 ± 1.0% | not timed | not timed | 954.18 ± 0.5% | 8.51 ± 1.7% | not timed | not timed | 1830.19 ± 4.0% | | 1.00 | 1.91 | 214.46 |
| 02-literal-alternate/sherlock-zh | 207 | 12711.35 ± 1.1% | not timed | not timed | 8267.73 ± 1.5% | 29.84 ± 0.5% | not timed | not timed | 12769.22 ± 1.3% | | 1.00 | 1.54 | 425.97 |
| 03-date/ascii | 111817 | 114.90 ± 0.4% | not timed | not timed | 85.05 ± 1.3% | 0.19 ± 1.4% | not timed | not timed | 115.03 ± 0.5% | | 1.00 | 1.35 | 596.75 |
| 04-ruff-noqa/real | 84 | 435.16 ± 0.3% | not timed | not timed | 437.83 ± 0.4% | 19.02 ± 1.3% | not timed | not timed | 434.43 ± 4.7% | | 1.00 | 0.99 | 22.88 |
| 04-ruff-noqa/tweaked | 44 | 750.35 ± 1.5% | not timed | not timed | 435.96 ± 0.5% | 305.74 ± 0.9% | not timed | not timed | 749.18 ± 4.6% | | 1.00 | 1.72 | 2.45 |
| 05-lexer-veryl/single | 124800 | 4.36 ± 0.4% | not timed | not timed | 4.61 ± 1.4% | 0.20 ± 2.4% | not timed | not timed | 4.38 ± 0.4% | | 1.00 | 0.95 | 21.66 |
| 06-cloud-flare-redos/original | 107 | 401.18 ± 0.7% | not timed | not timed | 190.19 ± 1.3% | 23.93 ± 1.8% | not timed | not timed | 401.32 ± 0.6% | | 1.00 | 2.11 | 16.76 |
| 06-cloud-flare-redos/simplified-short | 102 | 392.05 ± 1.1% | not timed | not timed | 174.13 ± 1.6% | 25.29 ± 0.8% | not timed | not timed | 391.74 ± 1.0% | | 1.00 | 2.25 | 15.50 |
| 06-cloud-flare-redos/simplified-long | 10000 | 472.55 ± 0.8% | not timed | not timed | 205.48 ± 0.7% | 28.21 ± 0.4% | not timed | not timed | 472.38 ± 0.2% | | 1.00 | 2.30 | 16.75 |
| 07-unicode-character-data/parse-line | 558784 | 220.52 ± 1.8% | not timed | not timed | 168.27 ± 0.4% | 38.76 ± 6.5% | not timed | not timed | 216.18 ± 10.7% | | 1.02 | 1.31 | 5.69 |
| 08-words/all-english | 56691 | 105.87 ± 1.1% | not timed | not timed | 71.50 ± 3.5% | 10.18 ± 2.8% | not timed | not timed | 106.05 ± 1.2% | | 1.00 | 1.48 | 10.40 |
| 08-words/long-english | 839 | 503.98 ± 1.0% | not timed | not timed | 480.26 ± 0.2% | 28.50 ± 9.1% | not timed | not timed | 503.39 ± 0.7% | | 1.00 | 1.05 | 17.68 |
| 09-aws-keys/full | 0 | 914.63 ± 0.7% | not timed | not timed | 460.74 ± 0.2% | 59.49 ± 4.5% | not timed | not timed | 916.88 ± 0.4% | | 1.00 | 1.99 | 15.37 |
| 09-aws-keys/quick | 0 | 987.94 ± 1.0% | not timed | not timed | 725.71 ± 0.4% | 353.99 ± 13.8% | not timed | not timed | 990.95 ± 0.5% | | 1.00 | 1.36 | 2.79 |
| 10-bounded-repeat/letters-en | 1833 | 502.65 ± 3.7% | not timed | not timed | 439.12 ± 0.6% | 18.58 ± 1.3% | not timed | not timed | 506.49 ± 2.9% | | 0.99 | 1.14 | 27.06 |
| 10-bounded-repeat/letters-ru | 3475 | 426.11 ± 3.5% | not timed | not timed | 393.41 ± 0.7% | 20.50 ± 15.1% | not timed | not timed | 426.67 ± 1.4% | | 1.00 | 1.08 | 20.79 |
| 10-bounded-repeat/context | 53 | 91.63 ± 3.4% | not timed | not timed | 58.08 ± 0.7% | 18.60 ± 0.6% | not timed | not timed | 93.03 ± 2.2% | | 0.98 | 1.58 | 4.93 |
| 10-bounded-repeat/capitals | 11 | 518.02 ± 8.1% | not timed | not timed | 494.76 ± 0.6% | 33.77 ± 0.7% | not timed | not timed | 519.31 ± 8.4% | | 1.00 | 1.05 | 15.34 |
| 11-unstructured-to-json/extract | 600 | 64.11 ± 9.6% | not timed | not timed | 62.31 ± 0.9% | 48.50 ± 1.3% | not timed | not timed | 64.38 ± 0.3% | | 1.00 | 1.03 | 1.32 |
| 12-dictionary/single | 1 | 441.64 ± 2.6% | not timed | not timed | 422.57 ± 1.5% | 0.37 ± 0.4% | not timed | not timed | 440.77 ± 2.0% | | 1.00 | 1.05 | 1209.04 |
| 14-quadratic/1x | 100 | 21.58 ± 3.0% | not timed | not timed | 10.55 ± 5.7% | 0.89 ± 8.4% | not timed | not timed | 21.65 ± 4.1% | | 1.00 | 2.05 | 24.12 |
| 14-quadratic/2x | 200 | 20.14 ± 0.8% | not timed | not timed | 5.17 ± 0.6% | 0.50 ± 7.2% | not timed | not timed | 20.16 ± 1.6% | | 1.00 | 3.89 | 40.65 |
| 14-quadratic/10x | 1000 | 10.67 ± 1.2% | not timed | not timed | 1.00 ± 0.9% | 0.11 ± 7.2% | not timed | not timed | 10.67 ± 6.2% | | 1.00 | 10.69 | 93.84 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.08 ± 8.5% | not timed | not timed | 0.33 ± 0.5% | 0.51 ± 4.9% | not timed | not timed | 1.08 ± 4.9% | | 1.00 | 3.25 | 2.13 |
| 04-ruff-noqa/compile-real | 1 | 121.37 ± 2.0% | not timed | not timed | 11.69 ± 5.1% | 130.90 ± 3.3% | not timed | not timed | 122.41 ± 1.2% | | 0.99 | 10.38 | 0.93 |
| 05-lexer-veryl/compile-single | 1 | 13.64 ± 4.4% | not timed | not timed | 2.23 ± 1.3% | 5.93 ± 1.3% | not timed | not timed | 13.65 ± 0.6% | | 1.00 | 6.13 | 2.30 |
| 07-unicode-character-data/compile | 1 | 118.82 ± 2.3% | not timed | not timed | 24.33 ± 0.6% | 33.13 ± 3.1% | not timed | not timed | 119.48 ± 0.5% | | 0.99 | 4.88 | 3.59 |
| 09-aws-keys/compile-full | 1 | 45.58 ± 3.3% | not timed | not timed | 6.70 ± 3.1% | 21.00 ± 4.6% | not timed | not timed | 45.78 ± 4.7% | | 1.00 | 6.81 | 2.17 |
| 09-aws-keys/compile-quick | 1 | 181.82 ± 5.4% | not timed | not timed | 45.01 ± 6.2% | 121.76 ± 3.4% | not timed | not timed | 181.75 ± 1.1% | | 1.00 | 4.04 | 1.49 |
| 10-bounded-repeat/compile-context | 1 | 48.31 ± 1.0% | not timed | not timed | 10.69 ± 0.9% | 15.67 ± 0.8% | not timed | not timed | 48.27 ± 1.6% | | 1.00 | 4.52 | 3.08 |
| 10-bounded-repeat/compile-capitals | 1 | 66.23 ± 2.3% | not timed | not timed | 8.01 ± 1.8% | 22.45 ± 0.7% | not timed | not timed | 66.27 ± 0.5% | | 1.00 | 8.27 | 2.95 |
| 11-unstructured-to-json/compile | 1 | 183.46 ± 3.6% | not timed | not timed | 37.79 ± 0.7% | 62.36 ± 1.6% | not timed | not timed | 184.11 ± 1.3% | | 1.00 | 4.85 | 2.94 |
| 12-dictionary/compile-single | 1 | 0.28 ± 2.4% | not timed | not timed | 0.06 ± 1.8% | 0.09 ± 18.1% | not timed | not timed | 0.28 ± 2.1% | | 0.99 | 4.76 | 2.99 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 5.96 ± 5.2% | not timed | not timed | 6.06 ± 1.0% | 0.57 ± 7.7% | not timed | not timed | 5.98 ± 2.0% | | 1.00 | 0.98 | 10.49 |
| dictionary/search/english-10 | 690 | 329.37 ± 13.6% | not timed | not timed | 96.10 ± 2.3% | 0.01 ± 0.4% | not timed | not timed | 326.73 ± 13.8% | | 1.01 | 3.43 | 56134.90 |
| dictionary/search/english-15 | 15 | 440.42 ± 1.4% | not timed | not timed | 422.53 ± 0.3% | 0.35 ± 0.8% | not timed | not timed | 438.30 ± 1.4% | | 1.00 | 1.04 | 1272.16 |
| folly/awyer-inn-busted | 1 | 17597.27 ± 1.6% | not timed | not timed | 104.23 ± 0.6% | 40.35 ± 1.6% | not timed | not timed | 17592.79 ± 1.1% | | 1.00 | 168.83 | 436.17 |
| folly/literal-never-match-rare | 0 | 23042.05 ± 0.6% | not timed | not timed | 21018.18 ± 10.4% | 26561.23 ± 5.0% | not timed | not timed | 22986.45 ± 1.1% | | 1.00 | 1.10 | 0.87 |
| folly/literal-never-match-frequent | 0 | 15032.44 ± 1.1% | not timed | not timed | 21155.87 ± 0.3% | 2022.80 ± 0.4% | not timed | not timed | 15095.52 ± 2.3% | | 1.00 | 0.71 | 7.43 |
| folly/literal-never-match-tricksy | 1 | 16470.14 ± 2.7% | not timed | not timed | 4219.37 ± 7.9% | 1257.14 ± 0.3% | not timed | not timed | 16495.51 ± 1.9% | | 1.00 | 3.90 | 13.10 |
| grep/every-line | 239963 | 1148.32 ± 4.8% | not timed | not timed | 727.73 ± 0.4% | 324.81 ± 27.9% | not timed | not timed | 1150.02 ± 1.0% | | 1.00 | 1.58 | 3.54 |
| grep/long-words-ascii | 5073 | 478.42 ± 0.4% | not timed | not timed | 401.22 ± 0.2% | 39.81 ± 6.0% | not timed | not timed | 478.49 ± 1.5% | | 1.00 | 1.19 | 12.02 |
| imported/leipzig/twain | 811 | 21834.88 ± 0.8% | not timed | not timed | 20590.41 ± 0.8% | 9622.61 ± 2.3% | not timed | not timed | 21875.54 ± 0.6% | | 1.00 | 1.06 | 2.27 |
| imported/leipzig/twain-insensitive | 965 | 10586.48 ± 0.5% | not timed | not timed | 8701.80 ± 1.4% | 38.90 ± 0.5% | not timed | not timed | 10740.79 ± 1.7% | | 0.99 | 1.22 | 272.13 |
| imported/leipzig/shing | 1540 | 15801.62 ± 3.9% | not timed | not timed | 13423.22 ± 0.8% | 31.41 ± 1.2% | not timed | not timed | 15917.71 ± 3.7% | | 0.99 | 1.18 | 503.14 |
| imported/leipzig/huck-saw | 262 | 14102.70 ± 3.2% | not timed | not timed | 13338.50 ± 0.5% | 31.38 ± 2.0% | not timed | not timed | 14507.43 ± 4.6% | | 0.97 | 1.06 | 449.48 |
| imported/leipzig/word-ending-nn | 262 | 494.86 ± 0.7% | not timed | not timed | 493.74 ± 0.6% | 21.47 ± 0.9% | not timed | not timed | 494.75 ± 0.6% | | 1.00 | 1.00 | 23.05 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 7777.55 ± 2.0% | not timed | not timed | 3417.88 ± 1.1% | 9.54 ± 0.6% | not timed | not timed | 7774.54 ± 2.1% | | 1.00 | 2.28 | 814.88 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 12429.81 ± 3.0% | not timed | not timed | 12233.12 ± 0.9% | 17.47 ± 0.8% | not timed | not timed | 12704.92 ± 2.9% | | 0.98 | 1.02 | 711.66 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4354.75 ± 2.3% | not timed | not timed | 772.48 ± 1.3% | 9.88 ± 0.7% | not timed | not timed | 4430.42 ± 3.2% | | 0.98 | 5.64 | 440.55 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 11193.15 ± 3.0% | not timed | not timed | 491.13 ± 0.4% | 11.02 ± 0.9% | not timed | not timed | 11292.89 ± 3.9% | | 0.99 | 22.79 | 1015.86 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 10766.16 ± 2.3% | not timed | not timed | 492.96 ± 0.9% | 9.19 ± 0.5% | not timed | not timed | 10883.96 ± 2.7% | | 0.99 | 21.84 | 1172.04 |
| imported/leipzig/tom-river | 2 | 8919.27 ± 4.3% | not timed | not timed | 9994.13 ± 0.9% | 31.28 ± 2.3% | not timed | not timed | 9140.13 ± 5.1% | | 0.98 | 0.89 | 285.14 |
| imported/leipzig/ing | 78424 | 484.85 ± 1.0% | not timed | not timed | 457.68 ± 0.9% | 25.44 ± 3.2% | not timed | not timed | 485.70 ± 0.5% | | 1.00 | 1.06 | 19.06 |
| imported/leipzig/ing-whitespace | 55248 | 1518.03 ± 1.7% | not timed | not timed | 1751.06 ± 1.0% | 18.67 ± 3.0% | not timed | not timed | 1535.55 ± 1.9% | | 0.99 | 0.87 | 81.30 |
| imported/leipzig/awyer-inn | 209 | 7010.20 ± 2.7% | not timed | not timed | 8826.49 ± 2.7% | 20.85 ± 0.9% | not timed | not timed | 7116.48 ± 2.2% | | 0.99 | 0.79 | 336.25 |
| imported/leipzig/quotes-bounded | 8886 | 1927.64 ± 2.2% | not timed | not timed | 2617.88 ± 2.0% | 34.22 ± 2.0% | not timed | not timed | 1926.57 ± 2.8% | | 1.00 | 0.74 | 56.33 |
| imported/leipzig/non-ascii-alternate | 2 | 17139.89 ± 7.1% | not timed | not timed | 13676.46 ± 0.8% | 46.28 ± 1.5% | not timed | not timed | 17713.83 ± 5.2% | | 0.97 | 1.25 | 370.34 |
| imported/leipzig/math-symbols | 69 | 1849.44 ± 13.9% | not timed | not timed | 490.73 ± 0.9% | 33.29 ± 0.4% | not timed | not timed | 1892.27 ± 16.9% | | 0.98 | 3.77 | 55.56 |
| imported/leipzig/bounded-strings-ending-z | 0 | 493.48 ± 0.7% | not timed | not timed | 491.48 ± 0.3% | 23.06 ± 0.7% | not timed | not timed | 494.06 ± 0.7% | | 1.00 | 1.00 | 21.40 |
| imported/lh3lh3-reb/uri | 17549 | 793.61 ± 3.4% | not timed | not timed | 821.79 ± 1.0% | 24.25 ± 2.8% | not timed | not timed | 793.28 ± 4.4% | | 1.00 | 0.97 | 32.72 |
| imported/lh3lh3-reb/email | 15057 | 1219.98 ± 1.9% | not timed | not timed | 824.90 ± 1.3% | 27.92 ± 3.7% | not timed | not timed | 1236.54 ± 1.4% | | 0.99 | 1.48 | 43.70 |
| imported/lh3lh3-reb/date | 668 | 957.37 ± 1.3% | not timed | not timed | 739.37 ± 1.1% | 43.11 ± 4.0% | not timed | not timed | 958.95 ± 1.1% | | 1.00 | 1.29 | 22.21 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 623.90 ± 6.6% | not timed | not timed | 365.74 ± 2.2% | 13.84 ± 1.3% | not timed | not timed | 624.62 ± 1.1% | | 1.00 | 1.71 | 45.08 |
| imported/mariomka/email | 92 | 18872.56 ± 1.4% | not timed | not timed | 23645.05 ± 1.0% | 29.54 ± 3.1% | not timed | not timed | 19094.89 ± 1.2% | | 0.99 | 0.80 | 638.87 |
| imported/mariomka/uri | 5301 | 4877.37 ± 1.4% | not timed | not timed | 5665.19 ± 0.5% | 29.99 ± 4.5% | not timed | not timed | 4876.26 ± 6.0% | | 1.00 | 0.86 | 162.65 |
| imported/mariomka/ip | 5 | 1880.61 ± 4.5% | not timed | not timed | 1885.90 ± 0.9% | 20.14 ± 0.9% | not timed | not timed | 1889.30 ± 5.5% | | 1.00 | 1.00 | 93.39 |
| imported/rsc/no-exponential | 0 | 803.95 ± 1.2% | not timed | not timed | 499.64 ± 1.6% | 21.87 ± 3.0% | not timed | not timed | 803.90 ± 1.1% | | 1.00 | 1.61 | 36.76 |
| imported/rsc/literal | 1 | 1920.95 ± 16.6% | not timed | not timed | 2122.11 ± 0.6% | 215.99 ± 18.1% | not timed | not timed | 2204.97 ± 15.1% | | 0.87 | 0.91 | 8.89 |
| imported/rsc/not-literal | 2 | 823.20 ± 2.6% | not timed | not timed | 1038.65 ± 2.1% | 44.03 ± 7.6% | not timed | not timed | 827.93 ± 6.1% | | 0.99 | 0.79 | 18.70 |
| imported/rsc/match-class | 1 | 1722.22 ± 1.6% | not timed | not timed | 2169.99 ± 1.5% | 51.07 ± 1.9% | not timed | not timed | 1727.95 ± 1.4% | | 1.00 | 0.79 | 33.72 |
| imported/rsc/match-class-in-range | 1 | 1725.86 ± 5.4% | not timed | not timed | 3372.67 ± 0.8% | 55.71 ± 9.8% | not timed | not timed | 1724.43 ± 1.9% | | 1.00 | 0.51 | 30.98 |
| imported/rsc/match-class-unicode | 1 | 492.62 ± 1.9% | not timed | not timed | 459.22 ± 0.1% | 61.05 ± 7.4% | not timed | not timed | 495.15 ± 0.2% | | 0.99 | 1.07 | 8.07 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1212.95 ± 3.4% | not timed | not timed | 1082.52 ± 5.6% | 272.58 ± 5.2% | not timed | not timed | 1200.02 ± 3.2% | | 1.01 | 1.12 | 4.45 |
| imported/rsc/anchored-literal-long-non-match | 0 | 17987.06 ± 3.2% | not timed | not timed | 16525.17 ± 3.1% | 4064.45 ± 5.2% | not timed | not timed | 18237.34 ± 3.7% | | 0.99 | 1.09 | 4.43 |
| imported/rsc/anchored-literal-short-match | 4 | 624.68 ± 3.3% | not timed | not timed | 766.60 ± 7.4% | 80.58 ± 10.1% | not timed | not timed | 618.94 ± 1.7% | | 1.01 | 0.81 | 7.75 |
| imported/rsc/anchored-literal-long-match | 4 | 9143.80 ± 3.9% | not timed | not timed | 11467.26 ± 5.3% | 1221.86 ± 13.5% | not timed | not timed | 9200.26 ± 4.0% | | 0.99 | 0.80 | 7.48 |
| imported/rsc/one-pass-short | 17 | 537.81 ± 3.1% | not timed | not timed | 357.09 ± 0.8% | 30.37 ± 14.8% | not timed | not timed | 538.04 ± 10.1% | | 1.00 | 1.51 | 17.71 |
| imported/rsc/one-pass-short-not | 17 | 352.10 ± 3.1% | not timed | not timed | 348.06 ± 0.3% | 27.37 ± 11.5% | not timed | not timed | 346.54 ± 3.3% | | 1.02 | 1.01 | 12.86 |
| imported/rsc/one-pass-long-prefix | 26 | 510.38 ± 11.8% | not timed | not timed | 412.64 ± 0.4% | 96.49 ± 16.3% | not timed | not timed | 513.13 ± 2.6% | | 0.99 | 1.24 | 5.29 |
| imported/rsc/one-pass-long-prefix-not | 26 | 513.97 ± 11.8% | not timed | not timed | 414.97 ± 0.4% | 75.36 ± 26.1% | not timed | not timed | 513.11 ± 3.4% | | 1.00 | 1.24 | 6.82 |
| imported/rsc/long-needle1 | 31 | 28754.77 ± 0.8% | not timed | not timed | 25654.95 ± 1.9% | 3.77 ± 1.9% | not timed | not timed | 28656.17 ± 1.9% | | 1.00 | 1.12 | 7633.09 |
| imported/rsc/long-needle2 | 31 | 28521.79 ± 0.8% | not timed | not timed | 164.80 ± 1.8% | 3.78 ± 0.9% | not timed | not timed | 28494.49 ± 1.3% | | 1.00 | 173.07 | 7554.92 |
| imported/rsc/easy0-32 | 26 | 1767.69 ± 2.6% | not timed | not timed | 1894.26 ± 0.8% | 134.22 ± 22.1% | not timed | not timed | 1775.91 ± 2.7% | | 1.00 | 0.93 | 13.17 |
| imported/rsc/easy0-1k | 26 | 17845.93 ± 11.2% | not timed | not timed | 17555.50 ± 14.4% | 2489.05 ± 20.5% | not timed | not timed | 17880.74 ± 0.4% | | 1.00 | 1.02 | 7.17 |
| imported/rsc/easy0-32k | 26 | 36403.66 ± 3.2% | not timed | not timed | 30458.85 ± 0.3% | 19621.72 ± 22.2% | not timed | not timed | 36275.86 ± 0.8% | | 1.00 | 1.20 | 1.86 |
| imported/rsc/easy0-1mb | 26 | 33135.38 ± 0.4% | not timed | not timed | 25355.15 ± 0.8% | 38592.77 ± 1.0% | not timed | not timed | 33167.40 ± 1.7% | | 1.00 | 1.31 | 0.86 |
| imported/rsc/easy1-32 | 19 | 1007.03 ± 13.1% | not timed | not timed | 1031.27 ± 1.3% | 139.04 ± 21.5% | not timed | not timed | 1009.18 ± 2.8% | | 1.00 | 0.98 | 7.24 |
| imported/rsc/easy1-1k | 19 | 20621.89 ± 4.1% | not timed | not timed | 21032.55 ± 0.3% | 2466.84 ± 20.0% | not timed | not timed | 20612.82 ± 1.2% | | 1.00 | 0.98 | 8.36 |
| imported/rsc/easy1-32k | 19 | 646253.87 ± 3.6% | not timed | not timed | 654537.30 ± 0.6% | 21312.00 ± 37.6% | not timed | not timed | 647409.51 ± 0.7% | | 1.00 | 0.99 | 30.32 |
| imported/rsc/easy1-1mb | 19 | 20733008.76 ± 1.1% | not timed | not timed | 21210739.10 ± 1.5% | 40668.58 ± 0.2% | not timed | not timed | 20705518.32 ± 0.7% | | 1.00 | 0.98 | 509.80 |
| imported/rsc/medium-32 | 27 | 932.93 ± 2.3% | not timed | not timed | 951.58 ± 0.6% | 66.05 ± 11.6% | not timed | not timed | 934.78 ± 3.0% | | 1.00 | 0.98 | 14.12 |
| imported/rsc/medium-1k | 27 | 16614.75 ± 1.0% | not timed | not timed | 17140.87 ± 2.5% | 69.17 ± 1.3% | not timed | not timed | 16634.47 ± 9.7% | | 1.00 | 0.97 | 240.21 |
| imported/rsc/medium-32k | 27 | 518992.69 ± 1.8% | not timed | not timed | 534699.40 ± 1.7% | 49.75 ± 0.5% | not timed | not timed | 519458.37 ± 0.5% | | 1.00 | 0.97 | 10432.63 |
| imported/rsc/medium-1mb | 27 | 16618163.21 ± 1.3% | not timed | not timed | 17097979.08 ± 0.6% | 50.52 ± 1.1% | not timed | not timed | 16621356.10 ± 1.8% | | 1.00 | 0.97 | 328961.36 |
| imported/rsc/hard-32 | 58 | 443.93 ± 3.0% | not timed | not timed | 384.51 ± 12.2% | 48.12 ± 10.9% | not timed | not timed | 443.45 ± 6.1% | | 1.00 | 1.15 | 9.23 |
| imported/rsc/hard-1k | 27 | 16115.28 ± 1.0% | not timed | not timed | 15032.56 ± 0.4% | 40.02 ± 1.1% | not timed | not timed | 16049.03 ± 7.8% | | 1.00 | 1.07 | 402.70 |
| imported/rsc/hard-32k | 27 | 501933.59 ± 0.3% | not timed | not timed | 470955.08 ± 9.3% | 28.31 ± 2.0% | not timed | not timed | 504203.54 ± 0.6% | | 1.00 | 1.07 | 17728.54 |
| imported/rsc/hard-1mb | 51 | 8991320.70 ± 4.8% | not timed | not timed | 7855362.44 ± 0.5% | 28.29 ± 1.4% | not timed | not timed | 8983079.01 ± 0.7% | | 1.00 | 1.14 | 317780.79 |
| imported/rsc/reallyhard0-32 | 58 | 274.55 ± 8.5% | not timed | not timed | 231.92 ± 0.9% | 49.21 ± 11.6% | not timed | not timed | 274.15 ± 2.0% | | 1.00 | 1.18 | 5.58 |
| imported/rsc/reallyhard0-1k | 27 | 487.02 ± 0.9% | not timed | not timed | 483.08 ± 1.4% | 39.93 ± 0.9% | not timed | not timed | 486.02 ± 0.6% | | 1.00 | 1.01 | 12.20 |
| imported/rsc/reallyhard0-32k | 27 | 493.96 ± 0.5% | not timed | not timed | 494.65 ± 0.3% | 28.38 ± 0.6% | not timed | not timed | 493.85 ± 0.7% | | 1.00 | 1.00 | 17.40 |
| imported/rsc/reallyhard0-1mb | 51 | 494.43 ± 0.3% | not timed | not timed | 494.97 ± 1.0% | 28.61 ± 2.2% | not timed | not timed | 495.17 ± 0.6% | | 1.00 | 1.00 | 17.28 |
| imported/rsc/reallyreallyhard0-32 | 47 | 299.15 ± 1.8% | not timed | not timed | 210.72 ± 0.4% | 57.24 ± 14.9% | not timed | not timed | 301.06 ± 2.0% | | 0.99 | 1.42 | 5.23 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7068.78 ± 1.1% | not timed | not timed | 8102.62 ± 1.3% | 31.54 ± 0.9% | not timed | not timed | 7063.53 ± 1.5% | | 1.00 | 0.87 | 224.12 |
| imported/rsc/reallyreallyhard0-32k | 16 | 33367.66 ± 0.7% | not timed | not timed | 28550.49 ± 0.5% | 23.37 ± 0.3% | not timed | not timed | 33280.39 ± 0.7% | | 1.00 | 1.17 | 1427.75 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 28805.87 ± 0.7% | not timed | not timed | 25156.18 ± 0.7% | 23.34 ± 1.3% | not timed | not timed | 28858.41 ± 0.3% | | 1.00 | 1.15 | 1233.93 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 291.01 ± 2.1% | not timed | not timed | 212.45 ± 1.1% | 57.33 ± 12.5% | not timed | not timed | 291.00 ± 1.7% | | 1.00 | 1.37 | 5.08 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5651.17 ± 0.2% | not timed | not timed | 7702.82 ± 2.2% | 31.56 ± 3.1% | not timed | not timed | 5665.26 ± 0.7% | | 1.00 | 0.73 | 179.07 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 32049.05 ± 0.3% | not timed | not timed | 28546.89 ± 0.8% | 23.32 ± 1.6% | not timed | not timed | 32066.12 ± 0.4% | | 1.00 | 1.12 | 1374.19 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 28748.58 ± 1.3% | not timed | not timed | 25310.73 ± 0.4% | 23.36 ± 0.8% | not timed | not timed | 28743.03 ± 0.4% | | 1.00 | 1.14 | 1230.64 |
| imported/sherlock/name-sherlock | 776 | 25486.37 ± 2.5% | not timed | not timed | 23444.34 ± 0.2% | 9613.45 ± 59.9% | not timed | not timed | 25378.17 ± 14.7% | | 1.00 | 1.09 | 2.65 |
| imported/sherlock/name-holmes | 2766 | 17959.38 ± 9.0% | not timed | not timed | 18720.17 ± 1.1% | 3033.28 ± 1.7% | not timed | not timed | 18269.76 ± 2.3% | | 0.98 | 0.96 | 5.92 |
| imported/sherlock/name-sherlock-holmes | 1365 | 25426.37 ± 16.5% | not timed | not timed | 22966.26 ± 0.6% | 7838.50 ± 25.3% | not timed | not timed | 25428.70 ± 1.5% | | 1.00 | 1.11 | 3.24 |
| imported/sherlock/name-sherlock-casei | 816 | 22726.29 ± 0.6% | not timed | not timed | 7872.90 ± 0.6% | 29.05 ± 1.8% | not timed | not timed | 22809.85 ± 1.7% | | 1.00 | 2.89 | 782.25 |
| imported/sherlock/name-holmes-casei | 2802 | 14599.29 ± 0.8% | not timed | not timed | 5499.00 ± 1.9% | 39.41 ± 1.0% | not timed | not timed | 14613.39 ± 0.8% | | 1.00 | 2.65 | 370.43 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 20033.87 ± 5.2% | not timed | not timed | 7706.48 ± 0.3% | 28.98 ± 2.9% | not timed | not timed | 20081.91 ± 1.9% | | 1.00 | 2.60 | 691.29 |
| imported/sherlock/name-whitespace | 1461 | 17999.20 ± 2.0% | not timed | not timed | 18651.29 ± 1.6% | 6301.74 ± 15.2% | not timed | not timed | 18041.76 ± 2.0% | | 1.00 | 0.97 | 2.86 |
| imported/sherlock/name-alt1 | 1142 | 16501.16 ± 4.6% | not timed | not timed | 26889.56 ± 2.8% | 3857.09 ± 31.4% | not timed | not timed | 16413.03 ± 4.8% | | 1.01 | 0.61 | 4.28 |
| imported/sherlock/name-alt2 | 3542 | 11053.35 ± 3.8% | not timed | not timed | 6910.86 ± 4.6% | 31.55 ± 9.5% | not timed | not timed | 11111.31 ± 1.8% | | 0.99 | 1.60 | 350.35 |
| imported/sherlock/name-alt3 | 4507 | 8275.80 ± 2.2% | not timed | not timed | 6200.78 ± 6.5% | 10.04 ± 1.1% | not timed | not timed | 8234.37 ± 3.7% | | 1.01 | 1.33 | 824.15 |
| imported/sherlock/name-alt3-casei | 4593 | 1376.76 ± 3.3% | not timed | not timed | 1104.97 ± 9.3% | 6.08 ± 6.6% | not timed | not timed | 1362.03 ± 2.6% | | 1.01 | 1.25 | 226.43 |
| imported/sherlock/name-alt4 | 3686 | 7667.08 ± 2.6% | not timed | not timed | 6415.62 ± 7.7% | 31.65 ± 1.4% | not timed | not timed | 7671.96 ± 0.6% | | 1.00 | 1.20 | 242.24 |
| imported/sherlock/name-alt4-casei | 4254 | 3152.21 ± 1.6% | not timed | not timed | 3279.09 ± 0.9% | 17.44 ± 1.2% | not timed | not timed | 3171.18 ± 1.9% | | 0.99 | 0.96 | 180.73 |
| imported/sherlock/name-alt5 | 4028 | 9934.42 ± 2.0% | not timed | not timed | 6637.57 ± 2.1% | 22.10 ± 4.2% | not timed | not timed | 9930.42 ± 2.0% | | 1.00 | 1.50 | 449.46 |
| imported/sherlock/name-alt5-casei | 4104 | 4833.90 ± 6.8% | not timed | not timed | 2295.11 ± 0.9% | 12.68 ± 4.3% | not timed | not timed | 4971.29 ± 3.6% | | 0.97 | 2.11 | 381.32 |
| imported/sherlock/no-match-uncommon | 0 | 29098.75 ± 2.6% | not timed | not timed | 24544.08 ± 3.9% | 36301.36 ± 1.4% | not timed | not timed | 28941.49 ± 1.3% | | 1.01 | 1.19 | 0.80 |
| imported/sherlock/no-match-common | 0 | 28847.77 ± 0.7% | not timed | not timed | 24602.71 ± 2.0% | 1558.01 ± 1.0% | not timed | not timed | 28851.09 ± 1.3% | | 1.00 | 1.17 | 18.52 |
| imported/sherlock/no-match-really-common | 0 | 24850.25 ± 0.7% | not timed | not timed | 23997.42 ± 4.6% | 1556.31 ± 1.3% | not timed | not timed | 24862.60 ± 0.6% | | 1.00 | 1.04 | 15.97 |
| imported/sherlock/the-lower | 21654 | 2184.58 ± 1.6% | not timed | not timed | 1880.88 ± 1.8% | 220.49 ± 13.4% | not timed | not timed | 2190.87 ± 6.5% | | 1.00 | 1.16 | 9.91 |
| imported/sherlock/the-upper | 2223 | 14249.68 ± 7.8% | not timed | not timed | 16321.24 ± 1.9% | 2692.15 ± 25.9% | not timed | not timed | 14680.08 ± 6.2% | | 0.97 | 0.87 | 5.29 |
| imported/sherlock/the-casei | 23961 | 2034.34 ± 1.7% | not timed | not timed | 1120.93 ± 6.1% | 35.51 ± 42.7% | not timed | not timed | 2037.82 ± 2.4% | | 1.00 | 1.81 | 57.29 |
| imported/sherlock/everything-greedy | 581881 | 253.93 ± 4.6% | not timed | not timed | 145.31 ± 1.1% | 24.38 ± 17.4% | not timed | not timed | 254.65 ± 5.8% | | 1.00 | 1.75 | 10.41 |
| imported/sherlock/everything-greedy-nl | 594933 | 414.55 ± 0.9% | not timed | not timed | 186.72 ± 1.0% | 26.55 ± 5.1% | not timed | not timed | 415.19 ± 0.5% | | 1.00 | 2.22 | 15.61 |
| imported/sherlock/letters | 447175 | 58.21 ± 2.8% | not timed | not timed | 32.42 ± 8.8% | 4.90 ± 27.9% | not timed | not timed | 58.26 ± 1.6% | | 1.00 | 1.80 | 11.88 |
| imported/sherlock/letters-upper | 14180 | 370.29 ± 4.3% | not timed | not timed | 309.77 ± 0.6% | 25.19 ± 18.2% | not timed | not timed | 374.03 ± 3.9% | | 0.99 | 1.20 | 14.70 |
| imported/sherlock/letters-lower | 432995 | 59.00 ± 1.3% | not timed | not timed | 33.25 ± 0.4% | 5.01 ± 9.1% | not timed | not timed | 59.21 ± 0.9% | | 1.00 | 1.77 | 11.77 |
| imported/sherlock/words | 447639 | 100.74 ± 5.7% | not timed | not timed | 72.40 ± 0.5% | 11.76 ± 33.4% | not timed | not timed | 102.46 ± 0.4% | | 0.98 | 1.39 | 8.57 |
| imported/sherlock/before-holmes | 4073 | 9975.66 ± 7.6% | not timed | not timed | 11287.10 ± 0.8% | 21.58 ± 0.8% | not timed | not timed | 9942.91 ± 2.3% | | 1.00 | 0.88 | 462.21 |
| imported/sherlock/before-after-holmes | 2593 | 9797.51 ± 1.7% | not timed | not timed | 11814.14 ± 12.1% | 21.55 ± 7.6% | not timed | not timed | 9838.50 ± 1.5% | | 1.00 | 0.83 | 454.70 |
| imported/sherlock/holmes-cochar-watson | 150 | 7417.26 ± 1.9% | not timed | not timed | 5653.04 ± 2.7% | 31.66 ± 0.6% | not timed | not timed | 7392.43 ± 4.0% | | 1.00 | 1.31 | 234.25 |
| imported/sherlock/holmes-coword-watson | 14309 | 1018.64 ± 0.6% | not timed | not timed | 1008.83 ± 0.9% | 5.95 ± 0.6% | not timed | not timed | 1016.92 ± 1.8% | | 1.00 | 1.01 | 171.16 |
| imported/sherlock/quotes | 14437 | 1234.04 ± 1.1% | not timed | not timed | 1579.27 ± 3.5% | 31.24 ± 0.9% | not timed | not timed | 1237.68 ± 0.8% | | 1.00 | 0.78 | 39.50 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20837.35 ± 0.3% | not timed | not timed | 19947.23 ± 0.6% | 36.95 ± 4.0% | not timed | not timed | 20827.07 ± 2.1% | | 1.00 | 1.04 | 563.93 |
| imported/sherlock/word-ending-n | 35297 | 379.11 ± 1.1% | not timed | not timed | 334.16 ± 0.8% | 20.67 ± 1.7% | not timed | not timed | 380.58 ± 1.0% | | 1.00 | 1.13 | 18.34 |
| imported/sherlock/repeated-class-negation | 2130 | 11163.11 ± 3.8% | not timed | not timed | 14305.20 ± 3.3% | 9.58 ± 0.7% | not timed | not timed | 11323.50 ± 2.8% | | 0.99 | 0.78 | 1165.00 |
| imported/sherlock/ing-suffix | 20547 | 460.22 ± 7.8% | not timed | not timed | 421.85 ± 1.2% | 25.86 ± 9.0% | not timed | not timed | 460.53 ± 1.2% | | 1.00 | 1.09 | 17.80 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1335.96 ± 1.1% | not timed | not timed | 2084.24 ± 1.1% | 18.71 ± 0.4% | not timed | not timed | 1336.95 ± 1.7% | | 1.00 | 0.64 | 71.40 |
| opt/accelerate/whole-line | 239963 | 427.64 ± 0.9% | not timed | not timed | 341.10 ± 0.9% | 86.59 ± 18.1% | not timed | not timed | 428.42 ± 1.6% | | 1.00 | 1.25 | 4.94 |
| opt/accelerate/non-dna | 16745 | 410.57 ± 6.0% | not timed | not timed | 387.45 ± 1.6% | 28.77 ± 22.4% | not timed | not timed | 413.26 ± 1.0% | | 0.99 | 1.06 | 14.27 |
| opt/backtrack/words-english | 40536 | 114.28 ± 1.4% | not timed | not timed | 98.77 ± 0.6% | 17.24 ± 11.9% | not timed | not timed | 114.57 ± 2.2% | | 1.00 | 1.16 | 6.63 |
| opt/fixed-length/too-small-ascii | 0 | 1055.73 ± 2.4% | not timed | not timed | 744.78 ± 2.7% | 102.87 ± 8.7% | not timed | not timed | 1055.05 ± 1.3% | | 1.00 | 1.42 | 10.26 |
| opt/fixed-length/too-big-ascii | 0 | 9105.26 ± 0.6% | not timed | not timed | 6152.13 ± 1.3% | 129.28 ± 6.9% | not timed | not timed | 9124.86 ± 7.0% | | 1.00 | 1.48 | 70.43 |
| opt/fixed-length/go33484-1 | 0 | 1745882.12 ± 9.7% | not timed | not timed | 1176491.83 ± 1.6% | 66713.56 ± 2.3% | not timed | not timed | 1753017.99 ± 0.7% | | 1.00 | 1.48 | 26.17 |
| opt/fixed-length/go33484-2 | 0 | 1754462.32 ± 1.4% | not timed | not timed | 1182101.11 ± 1.4% | 36295.10 ± 0.8% | not timed | not timed | 1742721.08 ± 14.7% | | 1.01 | 1.48 | 48.34 |
| opt/fixed-length/go33484-3 | 0 | 174499.74 ± 2.2% | not timed | not timed | 118506.33 ± 15.8% | 853.70 ± 0.5% | not timed | not timed | 174497.80 ± 1.8% | | 1.00 | 1.47 | 204.40 |
| opt/literal-alt/one-pattern | 1 | 512.49 ± 3.6% | not timed | not timed | 505.11 ± 0.2% | 0.36 ± 0.8% | not timed | not timed | 512.56 ± 1.9% | | 1.00 | 1.01 | 1411.24 |
| opt/onepass/fn-predicate | 916 | 361.79 ± 1.0% | not timed | not timed | 338.11 ± 5.1% | 175.63 ± 40.4% | not timed | not timed | 362.85 ± 5.0% | | 1.00 | 1.07 | 2.06 |
| opt/onepass/first-three-words-english | 35128 | 142.32 ± 6.7% | not timed | not timed | 187.36 ± 4.2% | 69.05 ± 18.0% | not timed | not timed | 142.33 ± 4.4% | | 1.00 | 0.76 | 2.06 |
| opt/prefilter/literal-english | 1 | 28507.95 ± 2.5% | not timed | not timed | 25305.80 ± 3.1% | 18501.55 ± 2.5% | not timed | not timed | 28426.54 ± 0.4% | | 1.00 | 1.13 | 1.54 |
| opt/prefilter/literal-casei-english | 1 | 22576.62 ± 0.9% | not timed | not timed | 9138.38 ± 0.9% | 29.59 ± 1.7% | not timed | not timed | 22656.09 ± 0.9% | | 1.00 | 2.47 | 763.01 |
| opt/prefilter/literal-russian | 1 | 29366.98 ± 0.6% | not timed | not timed | 25543.14 ± 1.0% | 1476.23 ± 2.4% | not timed | not timed | 29416.04 ± 4.4% | | 1.00 | 1.15 | 19.89 |
| opt/prefilter/literal-casei-russian | 1 | 16748.00 ± 5.5% | not timed | not timed | 7241.37 ± 1.4% | 32.07 ± 0.8% | not timed | not timed | 16779.24 ± 1.9% | | 1.00 | 2.31 | 522.28 |
| opt/prefilter/rust-functions | 948 | 9904.11 ± 2.1% | not timed | not timed | 8696.33 ± 0.7% | 1607.24 ± 0.8% | not timed | not timed | 9829.23 ± 1.5% | | 1.01 | 1.14 | 6.16 |
| opt/reverse-anchored/word-end | 1 | 29937190.55 ± 8.0% | not timed | not timed | 29362790.89 ± 3.0% | 46.67 ± 1.5% | not timed | not timed | 29624892.85 ± 2.9% | | 1.01 | 1.02 | 641491.77 |
| opt/reverse-inner/holmes | 2593 | 9827.79 ± 2.5% | not timed | not timed | 11873.33 ± 2.8% | 21.65 ± 0.9% | not timed | not timed | 9818.95 ± 1.7% | | 1.00 | 0.83 | 453.99 |
| opt/reverse-inner/email | 47 | 27438.27 ± 0.6% | not timed | not timed | 28138.53 ± 0.5% | 29.65 ± 3.4% | not timed | not timed | 27610.02 ± 2.0% | | 0.99 | 0.98 | 925.37 |
| opt/reverse-inner/factored-prefix | 3542 | 486.89 ± 0.3% | not timed | not timed | 483.13 ± 1.0% | 11.38 ± 11.7% | not timed | not timed | 487.00 ± 0.6% | | 1.00 | 1.01 | 42.77 |
| opt/reverse-inner/no-quadratic-backward | 0 | 17033.87 ± 0.3% | not timed | not timed | 495.09 ± 0.6% | 66.19 ± 3.2% | not timed | not timed | 17011.55 ± 9.7% | | 1.00 | 34.41 | 257.34 |
| opt/reverse-inner/no-quadratic-forward | 0 | 578.98 ± 5.1% | not timed | not timed | 228.46 ± 0.5% | 25.15 ± 1.8% | not timed | not timed | 576.87 ± 4.9% | | 1.00 | 2.53 | 23.02 |
| opt/reverse-suffix/holmes | 4073 | 9988.08 ± 2.1% | not timed | not timed | 11222.64 ± 2.7% | 21.56 ± 3.0% | not timed | not timed | 10049.12 ± 2.4% | | 0.99 | 0.89 | 463.20 |
| opt/reverse-suffix/no-quadratic | 0 | 17037.48 ± 2.1% | not timed | not timed | 494.71 ± 0.3% | 66.89 ± 2.1% | not timed | not timed | 17102.06 ± 0.5% | | 1.00 | 34.44 | 254.71 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 144.36 ± 12.1% | not timed | not timed | 160.90 ± 2.2% | 12.92 ± 16.2% | not timed | not timed | 144.45 ± 3.5% | | 1.00 | 0.90 | 11.17 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 143.58 ± 4.1% | not timed | not timed | 161.76 ± 2.8% | 12.62 ± 16.3% | not timed | not timed | 144.57 ± 1.0% | | 0.99 | 0.89 | 11.38 |
| reported/i1095-word-repetition/unicode-search | 512 | 118.96 ± 65.6% | not timed | not timed | 0.47 ± 1.4% | 96.04 ± 1.8% | not timed | not timed | 119.13 ± 65.7% | | 1.00 | 253.06 | 1.24 |
| reported/i1095-word-repetition/ascii-search | 256 | 266.94 ± 12.8% | not timed | not timed | 247.76 ± 0.7% | 91.21 ± 0.5% | not timed | not timed | 265.62 ± 4.2% | | 1.00 | 1.08 | 2.93 |
| reported/i13-subset-regex/original-ascii | 4094 | 7764.95 ± 1.1% | not timed | not timed | 3422.32 ± 1.6% | 9.28 ± 0.5% | not timed | not timed | 7849.48 ± 2.0% | | 0.99 | 2.27 | 836.30 |
| reported/i13-subset-regex/original-unicode | 4094 | 7777.93 ± 2.9% | not timed | not timed | 189.72 ± 2.7% | 9.28 ± 0.4% | not timed | not timed | 7746.99 ± 2.5% | | 1.00 | 41.00 | 837.69 |
| reported/i13-subset-regex/big-ascii | 1955 | 7353.32 ± 2.4% | not timed | not timed | 44.66 ± 2.5% | 8.09 ± 1.2% | not timed | not timed | 7389.47 ± 1.8% | | 1.00 | 164.65 | 908.76 |
| reported/i13-subset-regex/big-unicode | 1955 | 7322.53 ± 2.2% | not timed | not timed | 9.11 ± 55.3% | 8.09 ± 0.7% | not timed | not timed | 7341.26 ± 1.9% | | 1.00 | 803.68 | 905.46 |
| reported/i13-subset-regex/huge-ascii | 55 | 6922.03 ± 1.8% | not timed | not timed | 8.61 ± 0.3% | 7.63 ± 1.1% | not timed | not timed | 6930.91 ± 1.9% | | 1.00 | 804.12 | 907.18 |
| reported/i13-subset-regex/huge-unicode | 55 | 6859.77 ± 2.5% | not timed | not timed | 8.59 ± 0.3% | 7.63 ± 0.9% | not timed | not timed | 6848.87 ± 2.7% | | 1.00 | 798.55 | 898.68 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.95 ± 0.2% | not timed | not timed | 8.61 ± 0.3% | 7.64 ± 0.7% | not timed | not timed | 6.07 ± 0.5% | | 0.98 | 0.69 | 0.78 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.08 ± 0.6% | not timed | not timed | 8.59 ± 0.7% | 7.61 ± 1.1% | not timed | not timed | 6.08 ± 0.6% | | 1.00 | 0.71 | 0.80 |
| reported/i787-keywords/ascii | 5674 | 449.06 ± 1.9% | not timed | not timed | 112.94 ± 0.6% | 6.40 ± 13.7% | not timed | not timed | 449.72 ± 2.9% | | 1.00 | 3.98 | 70.21 |
| reported/i787-keywords/opt-ascii | 5674 | 444.03 ± 3.4% | not timed | not timed | 232.62 ± 0.6% | 10.15 ± 5.9% | not timed | not timed | 447.29 ± 3.3% | | 0.99 | 1.91 | 43.76 |
| slow/quadratic-regex-1x | 100 | 7.05 ± 2.6% | not timed | not timed | 5.31 ± 1.2% | 0.05 ± 2.1% | not timed | not timed | 7.03 ± 0.6% | | 1.00 | 1.33 | 145.44 |
| slow/quadratic-regex-2x | 199 | 3.08 ± 0.7% | not timed | not timed | 2.59 ± 1.0% | 0.01 ± 0.4% | not timed | not timed | 3.09 ± 0.7% | | 1.00 | 1.19 | 244.26 |
| slow/quadratic-haystack-1x | 100 | 21.77 ± 1.8% | not timed | not timed | 10.54 ± 1.4% | 0.93 ± 16.2% | not timed | not timed | 21.66 ± 3.3% | | 1.00 | 2.06 | 23.44 |
| slow/quadratic-haystack-2x | 200 | 20.12 ± 1.3% | not timed | not timed | 5.16 ± 0.9% | 0.50 ± 0.6% | not timed | not timed | 20.23 ± 1.5% | | 0.99 | 3.90 | 39.87 |
| unicode/codepoints/any-one | 1112064 | 281.99 ± 1.8% | not timed | not timed | 232.33 ± 3.5% | 14.96 ± 8.6% | not timed | not timed | 282.56 ± 12.4% | | 1.00 | 1.21 | 18.85 |
| unicode/codepoints/any-all | 4382592 | 225.63 ± 0.6% | not timed | not timed | 224.87 ± 1.3% | 111.06 ± 0.8% | not timed | not timed | 225.64 ± 0.8% | | 1.00 | 1.00 | 2.03 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.42 ± 0.9% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 494.37 ± 0.9% | not timed | not timed | 495.66 ± 0.8% | 135.41 ± 1.3% | not timed | not timed | 494.70 ± 1.6% | | 1.00 | 1.00 | 3.65 |
| unicode/overlapping-words/ascii | 6156 | 32.62 ± 4.3% | not timed | not timed | 39.35 ± 11.9% | 3.96 ± 15.0% | not timed | not timed | 32.73 ± 4.7% | | 1.00 | 0.83 | 8.25 |
| unicode/overlapping-words/english | 6156 | 19.53 ± 2.8% | not timed | not timed | 2.95 ± 0.5% | 2.24 ± 0.9% | not timed | not timed | 16.56 ± 15.1% | | 1.18 | 6.61 | 8.70 |
| unicode/overlapping-words/russian | 5710 | 6.86 ± 0.9% | not timed | not timed | 2.07 ± 1.9% | 5.68 ± 1.0% | not timed | not timed | 4.67 ± 0.9% | | 1.47 | 3.31 | 1.21 |
| unicode/word/boundary-any-english | 450561 | 106.09 ± 7.6% | not timed | not timed | 71.43 ± 1.9% | 10.55 ± 17.6% | not timed | not timed | 106.52 ± 1.7% | | 1.00 | 1.49 | 10.06 |
| unicode/word/boundary-long-english | 3466 | 498.16 ± 1.2% | not timed | not timed | 488.79 ± 0.9% | 28.32 ± 0.8% | not timed | not timed | 498.28 ± 1.1% | | 1.00 | 1.02 | 17.59 |
| unicode/word/around-holmes-english | 27 | 27523.25 ± 1.2% | not timed | not timed | 25436.79 ± 1.0% | 19.09 ± 0.4% | not timed | not timed | 27426.57 ± 1.4% | | 1.00 | 1.08 | 1441.91 |
| wild/bibleref/long | 874 | 464.83 ± 1.0% | not timed | not timed | 473.80 ± 0.8% | 5.47 ± 1.5% | not timed | not timed | 464.83 ± 0.6% | | 1.00 | 0.98 | 84.96 |
| wild/bibleref/short | 30 | 20.92 ± 5.5% | not timed | not timed | 30.75 ± 17.3% | 11.18 ± 16.1% | not timed | not timed | 21.21 ± 10.5% | | 0.99 | 0.68 | 1.87 |
| wild/bibleref/line | 874 | 408.44 ± 0.9% | not timed | not timed | 225.29 ± 0.3% | 7.89 ± 0.3% | not timed | not timed | 408.02 ± 1.2% | | 1.00 | 1.81 | 51.77 |
| wild/caddy/caddy | 6 | 403.40 ± 7.9% | not timed | not timed | 223.47 ± 0.5% | 69.53 ± 16.8% | not timed | not timed | 404.98 ± 2.9% | | 1.00 | 1.81 | 5.80 |
| wild/dot-star-capture/rust-src-tools | 6 | 989.63 ± 1.1% | not timed | not timed | 282.99 ± 1.0% | 12.77 ± 1.0% | not timed | not timed | 990.96 ± 2.4% | | 1.00 | 3.50 | 77.48 |
| wild/ruff/noqa | 84 | 435.87 ± 0.7% | not timed | not timed | 441.82 ± 0.9% | 19.03 ± 2.5% | not timed | not timed | 436.37 ± 0.3% | | 1.00 | 0.99 | 22.90 |
| wild/ruff/unnecessary-coding-comment | 16 | 867.25 ± 4.6% | not timed | not timed | 566.01 ± 0.3% | 123.09 ± 12.7% | not timed | not timed | 873.69 ± 0.7% | | 0.99 | 1.53 | 7.05 |
| wild/ruff/string-quote-prefix | 2972 | 1266.26 ± 2.2% | not timed | not timed | 460.60 ± 1.2% | 323.12 ± 30.0% | not timed | not timed | 1272.90 ± 1.4% | | 0.99 | 2.75 | 3.92 |
| wild/ruff/space-around-operator | 1224378 | 195.50 ± 2.6% | not timed | not timed | 189.71 ± 0.6% | 16.23 ± 2.7% | not timed | not timed | 195.77 ± 8.5% | | 1.00 | 1.03 | 12.05 |
| wild/ruff/shebang | 282 | 868.91 ± 1.9% | not timed | not timed | 338.37 ± 0.8% | 110.61 ± 9.9% | not timed | not timed | 870.31 ± 0.2% | | 1.00 | 2.57 | 7.86 |
| wild/rustsec-cargo-audit/original-unix | 471 | 12848.39 ± 0.7% | not timed | not timed | 14079.60 ± 0.6% | 6072.37 ± 1.4% | not timed | not timed | 12831.67 ± 0.4% | | 1.00 | 0.91 | 2.12 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12283.96 ± 13.9% | not timed | not timed | 13574.16 ± 2.0% | 5599.97 ± 12.9% | not timed | not timed | 12292.35 ± 0.6% | | 1.00 | 0.90 | 2.19 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12349.05 ± 4.7% | not timed | not timed | 13807.80 ± 1.1% | 5813.67 ± 0.5% | not timed | not timed | 12393.85 ± 4.8% | | 1.00 | 0.89 | 2.12 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 11123.24 ± 2.6% | not timed | not timed | 13788.78 ± 4.4% | 5844.90 ± 29.5% | not timed | not timed | 11129.72 ± 4.9% | | 1.00 | 0.81 | 1.90 |
| wild/url/search | 234965 | 371.67 ± 0.8% | not timed | not timed | 56.42 ± 2.5% | 1.99 ± 0.8% | not timed | not timed | 371.41 ± 0.6% | | 1.00 | 6.59 | 186.31 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 2.3% | not timed | not timed | 0.01 ± 3.9% | 0.01 ± 24.4% | not timed | not timed | 0.02 ± 2.9% | | 1.00 | 3.32 | 3.82 |
| dictionary/compile/english-15 | 1 | 0.28 ± 2.9% | not timed | not timed | 0.06 ± 2.3% | 0.10 ± 7.3% | not timed | not timed | 0.28 ± 25.9% | | 1.01 | 4.49 | 2.93 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.18 ± 34.4% | not timed | not timed | 0.02 ± 0.8% | 28.95 ± 9.2% | not timed | not timed | 0.18 ± 4.7% | | 1.01 | 9.89 | 0.0063 |
| reported/i1095-word-repetition/ascii-compile | 1 | 34.35 ± 17.2% | not timed | not timed | 11.80 ± 0.4% | 53.63 ± 20.7% | not timed | not timed | 34.62 ± 3.1% | | 0.99 | 2.91 | 0.64 |
| reported/i787-keywords/compile | 1 | 32.36 ± 20.0% | not timed | not timed | 1.71 ± 0.8% | 17.19 ± 17.3% | not timed | not timed | 32.62 ± 20.3% | | 0.99 | 18.95 | 1.88 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 405.96 ± 5.8% | not timed | not timed | 123.23 ± 2.3% | 533.54 ± 30.1% | not timed | not timed | 402.50 ± 5.2% | | 1.01 | 3.29 | 0.76 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 48.71 ± 2.6% | not timed | not timed | 3.62 ± 6.1% | 38.94 ± 10.7% | not timed | not timed | 49.40 ± 3.2% | | 0.99 | 13.46 | 1.25 |
| unicode/compile/one-letter | 53 | 6.03 ± 3.8% | not timed | not timed | 4.64 ± 1.9% | 51.03 ± 7.4% | not timed | not timed | 5.93 ± 30.9% | | 1.02 | 1.30 | 0.12 |
| unicode/compile/fifty-letters | 1 | 0.86 ± 4.1% | not timed | not timed | 0.10 ± 0.7% | 55.15 ± 17.2% | not timed | not timed | 0.88 ± 10.1% | | 0.99 | 8.54 | 0.0157 |
| unicode/compile/fifty-letters-ascii | 1 | 188.00 ± 7.3% | not timed | not timed | 52.64 ± 1.6% | 192.28 ± 19.6% | not timed | not timed | 187.67 ± 28.1% | | 1.00 | 3.57 | 0.98 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 414.44 ± 30.7% | not timed | not timed | 38.60 ± 1.9% | 628.78 ± 28.6% | not timed | not timed | 425.28 ± 34.1% | | 0.97 | 10.74 | 0.66 |
| unicode/compile/match-every-line-ascii | 4 | 737.41 ± 0.9% | not timed | not timed | 146.14 ± 0.8% | 587.17 ± 26.6% | not timed | not timed | 728.09 ± 9.3% | | 1.01 | 5.05 | 1.26 |
| unicode/compile/negated-class-matches-codepoint | 1 | 354.01 ± 5.5% | not timed | not timed | 41.80 ± 1.6% | 1114.68 ± 19.1% | not timed | not timed | 366.48 ± 13.8% | | 0.97 | 8.47 | 0.32 |
| wild/bibleref/compile | 3 | 4.49 ± 15.0% | not timed | not timed | 1.75 ± 5.4% | 29.29 ± 10.1% | not timed | not timed | 4.95 ± 23.1% | | 0.91 | 2.56 | 0.15 |
| wild/url/compile | 1 | 0.55 ± 2.8% | not timed | not timed | 0.14 ± 1.2% | 0.37 ± 33.2% | not timed | not timed | 0.55 ± 18.4% | | 1.00 | 4.07 | 1.48 |

