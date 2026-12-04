# bench-regex

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | INTEL(R) XEON(R) PLATINUM 8573C |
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
| literal: a word | 217 | 25304.33 ± 0.9% | 9283.59 ± 0.8% | 27.10 ± 1.3% | 23102.48 ± 0.5% | 8757.77 ± 2.9% | 11.78 ± 1.7% | 88.89 ± 1.9% | 25350.51 ± 0.7% | 2.73 | 1.00 | 1.10 | 2.89 |
| literal: a word that is not there | 0 | 28936.01 ± 0.6% | 8391.98 ± 0.7% | 26.91 ± 1.9% | 25372.44 ± 1.5% | 28770.37 ± 0.4% | 11.49 ± 1.0% | 83.72 ± 1.4% | 28956.68 ± 0.6% | 3.45 | 1.00 | 1.14 | 1.01 |
| literal: one of four words | 661 | 10142.17 ± 1.5% | 1385.36 ± 0.5% | 15.62 ± 1.3% | 7448.95 ± 1.6% | 22.53 ± 1.8% | 3.43 ± 2.0% | 6.50 ± 1.8% | 10139.93 ± 4.8% | 7.32 | 1.00 | 1.36 | 450.20 |
| literal: a word in any case | 217 | 22135.41 ± 0.9% | 1483.31 ± 0.4% | 19.93 ± 6.0% | 7733.38 ± 10.7% | 42.77 ± 2.2% | refused | differs | 22137.35 ± 1.6% | 14.92 | 1.00 | 2.86 | 517.56 |
| literal: an href attribute | 33 | 20808.34 ± 0.6% | 500.07 ± 0.3% | 24.56 ± 0.4% | 20844.54 ± 1.1% | 2004.63 ± 1.1% | 8.41 ± 1.1% | 76.86 ± 0.5% | 20855.60 ± 3.0% | 41.61 | 1.00 | 1.00 | 10.38 |
| literal: a word, second text | 123 | 26497.96 ± 1.1% | 3834.95 ± 0.6% | 26.13 ± 1.8% | 23036.40 ± 0.4% | 6922.48 ± 6.8% | 15.32 ± 0.5% | 75.33 ± 2.3% | 26557.64 ± 0.7% | 6.91 | 1.00 | 1.15 | 3.83 |
| class: two capitalized words | 1331 | 856.17 ± 0.5% | 497.50 ± 0.5% | 25.65 ± 2.6% | 473.82 ± 0.6% | 37.81 ± 8.4% | 10.02 ± 0.7% | 64.00 ± 0.8% | 854.99 ± 0.7% | 1.72 | 1.00 | 1.81 | 22.64 |
| class: a word that ends in ing | 3399 | 472.61 ± 0.6% | 474.29 ± 0.2% | 17.68 ± 0.8% | 444.46 ± 0.6% | 27.12 ± 6.8% | 5.62 ± 1.1% | 17.11 ± 1.1% | 473.64 ± 0.9% | 1.00 | 1.00 | 1.06 | 17.43 |
| class: a word in capitals | 2332 | 1218.97 ± 4.3% | 503.09 ± 0.8% | 27.20 ± 1.9% | 466.45 ± 0.2% | 40.96 ± 9.4% | 12.06 ± 0.5% | 80.01 ± 0.5% | 1215.10 ± 3.5% | 2.42 | 1.00 | 2.61 | 29.76 |
| class: a number | 8288 | 2308.64 ± 1.7% | 686.87 ± 1.1% | 26.78 ± 1.0% | 1623.20 ± 0.7% | 38.51 ± 13.7% | 0.33 ± 0.7% | 55.64 ± 3.8% | 2291.53 ± 1.5% | 3.36 | 1.01 | 1.42 | 59.94 |
| class: two capitalized words, second text | 5359 | 419.47 ± 0.3% | 425.25 ± 0.4% | 23.53 ± 0.2% | 392.70 ± 0.4% | 32.05 ± 8.6% | 13.09 ± 0.4% | 58.48 ± 0.7% | 419.60 ± 0.7% | 0.99 | 1.00 | 1.07 | 13.09 |
| other: a word between two words | 6104 | 702.59 ± 0.5% | 487.94 ± 0.6% | 23.18 ± 0.3% | 667.82 ± 0.6% | 103.85 ± 9.9% | 7.64 ± 0.4% | 67.05 ± 2.0% | 701.48 ± 2.1% | 1.44 | 1.00 | 1.05 | 6.77 |
| other: a number before a unit, second text | 1481 | 7142.38 ± 2.4% | 926.51 ± 0.7% | 25.95 ± 0.3% | 6966.49 ± 0.8% | 38.22 ± 1.4% | 13.74 ± 0.6% | 61.98 ± 1.7% | 7303.53 ± 2.7% | 7.71 | 0.98 | 1.03 | 186.87 |
| other: a heading's start tag | 110 | 15449.21 ± 0.2% | 607.01 ± 0.3% | 26.48 ± 2.3% | 2045.01 ± 0.7% | 1484.43 ± 4.6% | 10.46 ± 0.3% | 90.71 ± 1.5% | 15476.24 ± 0.3% | 25.45 | 1.00 | 7.55 | 10.41 |
| other: a whole word | 217 | 19158.25 ± 0.7% | 494.09 ± 0.9% | 26.22 ± 0.7% | 18452.50 ± 0.4% | 44.33 ± 1.1% | 9.97 ± 0.5% | 52.49 ± 0.6% | 19220.53 ± 1.3% | 38.78 | 1.00 | 1.04 | 432.19 |
| other: a line's first word, second text | 3716 | 2021.76 ± 0.9% | 481.42 ± 1.0% | 27.22 ± 0.4% | 1883.18 ± 1.1% | 62.02 ± 6.9% | refused | refused | 2020.22 ± 1.0% | 4.20 | 1.00 | 1.07 | 32.60 |
| other: fourteen octets before an x | 87 | 23971.59 ± 3.2% | 234.03 ± 0.3% | 6.99 ± 2.6% | 3178.73 ± 1.0% | 8.84 ± 0.5% | differs | 15.81 ± 0.3% | 23843.31 ± 3.1% | 102.43 | 1.01 | 7.54 | 2711.49 |
| other: a Greek word | 21815 | 475.66 ± 0.9% | 362.21 ± 0.7% | 36.05 ± 0.5% | 241.31 ± 0.7% | 46.02 ± 6.3% | differs | refused | 475.40 ± 2.1% | 1.31 | 1.00 | 1.97 | 10.34 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 23.70 ± 0.6% | 23.68 ± 1.2% | 0.88 ± 1.9% | 16.33 ± 0.4% | 2.44 ± 0.5% | differs | 3.74 ± 0.5% | 23.68 ± 1.4% | 1.00 | 1.00 | 1.45 | 9.73 |
| a UUID | 32895 | 22.34 ± 0.6% | 22.36 ± 0.7% | 0.67 ± 1.4% | 12.67 ± 0.8% | 2.42 ± 1.6% | 0.56 ± 0.2% | 3.10 ± 1.3% | 22.35 ± 0.6% | 1.00 | 1.00 | 1.76 | 9.22 |
| an IPv4 address | 33176 | 29.56 ± 0.8% | 29.60 ± 0.7% | 1.89 ± 0.4% | 24.07 ± 4.3% | 5.83 ± 4.9% | differs | 3.45 ± 0.7% | 29.56 ± 1.1% | 1.00 | 1.00 | 1.23 | 5.07 |
| a date and time | 32954 | 29.37 ± 1.2% | 29.44 ± 8.5% | 1.36 ± 1.7% | 18.35 ± 0.4% | 7.56 ± 0.6% | 1.02 ± 0.2% | 6.82 ± 0.7% | 29.42 ± 1.8% | 1.00 | 1.00 | 1.60 | 3.89 |
| a field path | 32606 | 25.23 ± 0.5% | 25.26 ± 0.6% | 0.99 ± 2.1% | 18.82 ± 0.5% | 2.73 ± 1.0% | differs | 2.30 ± 0.6% | 25.27 ± 0.4% | 1.00 | 1.00 | 1.34 | 9.25 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 9.63 ± 0.8% | 9.64 ± 0.4% | 9.57 ± 2.5% | 11.37 ± 4.8% | 4.94 ± 3.5% | 0.80 ± 3.3% | none | 9.63 ± 3.7% | 1.00 | 1.00 | 0.85 | 1.95 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 213.39 ± 5.4% | 213.52 ± 0.4% | 249.41 ± 0.3% | 85.55 ± 3.8% | 193.10 ± 3.6% | 547.60 ± 0.8% | 3230.72 ± 1.4% | 213.79 ± 0.5% | 1.00 | 1.00 | 2.49 | 1.11 |
| a UUID | 62 | 139.55 ± 0.2% | 139.57 ± 0.8% | 153.67 ± 0.9% | 45.86 ± 0.9% | 88.04 ± 21.0% | 189.44 ± 0.9% | 4250.29 ± 1.6% | 139.73 ± 0.5% | 1.00 | 1.00 | 3.04 | 1.59 |
| an IPv4 address | 29 | 427.02 ± 0.9% | 427.74 ± 1.2% | 588.15 ± 0.6% | 74.41 ± 0.8% | 116.99 ± 2.7% | 335.38 ± 1.0% | 6888.21 ± 1.6% | 426.46 ± 1.2% | 1.00 | 1.00 | 5.74 | 3.65 |
| a date and time | 56 | 325.21 ± 0.4% | 326.03 ± 0.3% | 406.88 ± 1.0% | 70.89 ± 1.9% | 121.66 ± 2.7% | 350.95 ± 0.9% | 4368.39 ± 1.4% | 325.86 ± 0.3% | 1.00 | 1.00 | 4.59 | 2.67 |
| a field path | 39 | 212.02 ± 0.5% | 211.72 ± 0.3% | 245.80 ± 0.3% | 78.35 ± 2.4% | 183.93 ± 2.0% | 548.66 ± 1.3% | 4138.47 ± 2.1% | 212.10 ± 0.5% | 1.00 | 1.00 | 2.71 | 1.15 |
| literal: a word | 7 | 658.05 ± 0.7% | 700.01 ± 0.9% | 1204.09 ± 3.1% | 517.95 ± 0.9% | 600.03 ± 3.0% | 1112.43 ± 0.7% | 28096.22 ± 1.7% | 656.68 ± 2.5% | 0.94 | 1.00 | 1.27 | 1.10 |
| literal: a word that is not there | 8 | 629.67 ± 0.5% | 677.28 ± 0.9% | 1137.23 ± 0.4% | 475.53 ± 0.4% | 572.55 ± 11.0% | 1046.45 ± 0.7% | 26905.46 ± 3.7% | 629.44 ± 0.8% | 0.93 | 1.00 | 1.32 | 1.10 |
| literal: one of four words | 26 | 260.19 ± 0.9% | 409.64 ± 0.8% | 545.85 ± 7.1% | 38.10 ± 1.3% | 224.23 ± 39.6% | 395.36 ± 0.8% | 15776.53 ± 1.3% | 259.61 ± 0.5% | 0.64 | 1.00 | 6.83 | 1.16 |
| literal: a word in any case | 11 | 445.93 ± 0.1% | 478.13 ± 0.4% | 673.98 ± 1.1% | 12.99 ± 3.0% | 618.51 ± 1.4% | refused | 22055.11 ± 0.8% | 445.58 ± 1.1% | 0.93 | 1.00 | 34.33 | 0.72 |
| literal: an href attribute | 12 | 344.59 ± 0.4% | 358.88 ± 0.3% | 463.95 ± 0.5% | 37.67 ± 6.3% | 444.60 ± 19.7% | 907.80 ± 1.9% | 19604.83 ± 2.4% | 345.55 ± 1.0% | 0.96 | 1.00 | 9.15 | 0.78 |
| literal: a word, second text | 10 | 578.82 ± 2.0% | 636.58 ± 8.2% | 1024.46 ± 0.6% | 445.00 ± 0.9% | 501.79 ± 1.1% | 928.80 ± 0.7% | 25264.71 ± 5.2% | 578.42 ± 0.3% | 0.91 | 1.00 | 1.30 | 1.15 |
| class: two capitalized words | 23 | 484.12 ± 0.4% | 516.99 ± 0.9% | 756.30 ± 0.8% | 101.17 ± 1.0% | 468.03 ± 1.3% | 878.94 ± 0.7% | 5871.47 ± 0.6% | 484.52 ± 7.2% | 0.94 | 1.00 | 4.79 | 1.03 |
| class: a word that ends in ing | 9 | 573.36 ± 0.5% | 652.35 ± 0.5% | 1106.76 ± 0.5% | 134.01 ± 1.1% | 683.45 ± 1.8% | 1338.01 ± 9.3% | 14764.92 ± 5.9% | 572.60 ± 0.5% | 0.88 | 1.00 | 4.28 | 0.84 |
| class: a word in capitals | 16 | 536.98 ± 0.6% | 576.20 ± 0.4% | 927.94 ± 1.7% | 136.92 ± 1.6% | 692.61 ± 2.2% | 1213.35 ± 2.4% | 7823.85 ± 0.4% | 536.47 ± 1.9% | 0.93 | 1.00 | 3.92 | 0.78 |
| class: a number | 6 | 651.97 ± 0.8% | 719.02 ± 0.3% | 1294.00 ± 0.7% | 33.64 ± 0.9% | 1246.00 ± 2.7% | 2263.76 ± 3.4% | 21207.22 ± 3.2% | 650.93 ± 1.2% | 0.91 | 1.00 | 19.38 | 0.52 |
| class: two capitalized words, second text | 23 | 485.14 ± 1.0% | 516.95 ± 0.4% | 756.26 ± 0.3% | 102.80 ± 0.9% | 464.94 ± 0.9% | 855.65 ± 1.6% | 5883.06 ± 4.7% | 483.61 ± 0.3% | 0.94 | 1.00 | 4.72 | 1.04 |
| other: a word between two words | 13 | 561.57 ± 0.7% | 580.88 ± 0.9% | 893.48 ± 1.7% | 133.87 ± 2.4% | 464.50 ± 3.3% | 933.43 ± 1.1% | 13443.71 ± 1.8% | 559.29 ± 1.6% | 0.97 | 1.00 | 4.20 | 1.21 |
| other: a number before a unit, second text | 15 | 398.78 ± 0.4% | 444.21 ± 1.7% | 624.97 ± 0.8% | 32.19 ± 1.0% | 576.54 ± 1.1% | 1060.85 ± 1.2% | 13913.38 ± 1.0% | 399.10 ± 0.5% | 0.90 | 1.00 | 12.39 | 0.69 |
| other: a heading's start tag | 13 | 356.36 ± 1.3% | 365.78 ± 0.6% | 475.49 ± 0.7% | 36.67 ± 1.4% | 566.60 ± 0.8% | 997.46 ± 0.6% | 16881.70 ± 3.1% | 357.21 ± 0.5% | 0.97 | 1.00 | 9.72 | 0.63 |
| other: a whole word | 11 | 582.74 ± 1.8% | 620.25 ± 0.4% | 983.09 ± 1.1% | 117.29 ± 0.7% | 529.19 ± 19.9% | 939.44 ± 1.2% | 23758.55 ± 2.7% | 582.96 ± 0.6% | 0.94 | 1.00 | 4.97 | 1.10 |
| other: a line's first word, second text | 17 | 542.04 ± 1.1% | 580.99 ± 0.3% | 915.71 ± 3.5% | 130.73 ± 1.1% | 624.25 ± 6.3% | refused | refused | 543.44 ± 0.7% | 0.93 | 1.00 | 4.15 | 0.87 |
| other: fourteen octets before an x | 16 | 92.06 ± 5.1% | 130.72 ± 0.7% | 149.43 ± 5.1% | 14.18 ± 2.7% | 404.45 ± 2.1% | 459.60 ± 2.3% | 11957.55 ± 3.2% | 92.13 ± 5.7% | 0.70 | 1.00 | 6.49 | 0.23 |
| other: a Greek word | 8 | 448.30 ± 1.2% | 603.55 ± 0.4% | 1022.32 ± 0.4% | 46.74 ± 1.8% | 1250.88 ± 1.3% | 2141.21 ± 0.7% | refused | 448.69 ± 0.2% | 0.74 | 1.00 | 9.59 | 0.36 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 26763.07 ± 0.9% | not timed | not timed | 20358.28 ± 0.8% | 1921.05 ± 22.4% | not timed | not timed | 26732.81 ± 1.5% | | 1.00 | 1.31 | 13.93 |
| 01-literal/sherlock-casei-en | 522 | 21876.43 ± 1.9% | not timed | not timed | 6504.26 ± 1.5% | 29.14 ± 2.0% | not timed | not timed | 21921.46 ± 1.4% | | 1.00 | 3.36 | 750.86 |
| 01-literal/sherlock-ru | 724 | 25456.35 ± 1.8% | not timed | not timed | 20193.09 ± 0.8% | 1118.30 ± 8.0% | not timed | not timed | 25573.21 ± 0.7% | | 1.00 | 1.26 | 22.76 |
| 01-literal/sherlock-casei-ru | 746 | 8657.25 ± 0.5% | not timed | not timed | 5106.85 ± 3.2% | 32.15 ± 0.9% | not timed | not timed | 8679.59 ± 0.8% | | 1.00 | 1.70 | 269.24 |
| 01-literal/sherlock-zh | 30 | 27655.39 ± 1.3% | not timed | not timed | 24372.25 ± 0.2% | 1226.32 ± 0.6% | not timed | not timed | 27711.90 ± 0.6% | | 1.00 | 1.13 | 22.55 |
| 02-literal-alternate/sherlock-en | 714 | 9384.24 ± 1.2% | not timed | not timed | 7236.36 ± 1.0% | 17.23 ± 14.7% | not timed | not timed | 9404.58 ± 5.8% | | 1.00 | 1.30 | 544.60 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1766.10 ± 1.6% | not timed | not timed | 1861.58 ± 0.3% | 10.06 ± 0.5% | not timed | not timed | 1764.79 ± 0.9% | | 1.00 | 0.95 | 175.51 |
| 02-literal-alternate/sherlock-ru | 899 | 7531.04 ± 0.8% | not timed | not timed | 3951.19 ± 1.8% | 22.34 ± 0.6% | not timed | not timed | 7524.05 ± 1.2% | | 1.00 | 1.91 | 337.19 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 1819.19 ± 2.1% | not timed | not timed | 957.29 ± 0.7% | 8.56 ± 2.9% | not timed | not timed | 1821.84 ± 4.0% | | 1.00 | 1.90 | 212.57 |
| 02-literal-alternate/sherlock-zh | 207 | 12691.58 ± 7.4% | not timed | not timed | 8295.24 ± 2.0% | 32.11 ± 0.5% | not timed | not timed | 12706.35 ± 1.6% | | 1.00 | 1.53 | 395.24 |
| 03-date/ascii | 111817 | 109.90 ± 1.1% | not timed | not timed | 85.55 ± 1.8% | 0.19 ± 5.0% | not timed | not timed | 110.08 ± 0.8% | | 1.00 | 1.28 | 573.43 |
| 04-ruff-noqa/real | 84 | 439.88 ± 1.7% | not timed | not timed | 435.37 ± 0.7% | 18.26 ± 1.4% | not timed | not timed | 438.61 ± 1.6% | | 1.00 | 1.01 | 24.09 |
| 04-ruff-noqa/tweaked | 44 | 763.18 ± 0.8% | not timed | not timed | 438.40 ± 0.8% | 303.46 ± 13.2% | not timed | not timed | 759.97 ± 1.2% | | 1.00 | 1.74 | 2.51 |
| 05-lexer-veryl/single | 124800 | 4.27 ± 6.6% | not timed | not timed | 4.57 ± 8.9% | 0.20 ± 3.8% | not timed | not timed | 4.32 ± 6.5% | | 0.99 | 0.93 | 21.75 |
| 06-cloud-flare-redos/original | 107 | 396.54 ± 0.5% | not timed | not timed | 189.96 ± 1.5% | 23.64 ± 1.4% | not timed | not timed | 395.46 ± 0.7% | | 1.00 | 2.09 | 16.78 |
| 06-cloud-flare-redos/simplified-short | 102 | 388.17 ± 0.6% | not timed | not timed | 174.14 ± 1.7% | 25.30 ± 0.7% | not timed | not timed | 386.99 ± 1.8% | | 1.00 | 2.23 | 15.34 |
| 06-cloud-flare-redos/simplified-long | 10000 | 465.15 ± 0.9% | not timed | not timed | 206.04 ± 2.8% | 27.66 ± 5.9% | not timed | not timed | 466.49 ± 3.3% | | 1.00 | 2.26 | 16.82 |
| 07-unicode-character-data/parse-line | 558784 | 219.12 ± 1.1% | not timed | not timed | 162.54 ± 1.3% | 37.80 ± 8.5% | not timed | not timed | 217.35 ± 1.3% | | 1.01 | 1.35 | 5.80 |
| 08-words/all-english | 56691 | 104.35 ± 0.5% | not timed | not timed | 71.91 ± 0.3% | 10.47 ± 11.6% | not timed | not timed | 104.15 ± 1.2% | | 1.00 | 1.45 | 9.96 |
| 08-words/long-english | 839 | 505.20 ± 0.2% | not timed | not timed | 480.80 ± 0.8% | 28.56 ± 0.8% | not timed | not timed | 505.44 ± 0.4% | | 1.00 | 1.05 | 17.69 |
| 09-aws-keys/full | 0 | 933.06 ± 15.7% | not timed | not timed | 446.51 ± 2.4% | 60.68 ± 2.9% | not timed | not timed | 927.89 ± 6.8% | | 1.01 | 2.09 | 15.38 |
| 09-aws-keys/quick | 0 | 990.75 ± 1.0% | not timed | not timed | 736.96 ± 1.6% | 345.19 ± 18.2% | not timed | not timed | 995.40 ± 1.8% | | 1.00 | 1.34 | 2.87 |
| 10-bounded-repeat/letters-en | 1833 | 517.57 ± 2.8% | not timed | not timed | 446.00 ± 1.1% | 18.58 ± 2.3% | not timed | not timed | 515.72 ± 2.5% | | 1.00 | 1.16 | 27.86 |
| 10-bounded-repeat/letters-ru | 3475 | 422.29 ± 1.3% | not timed | not timed | 391.90 ± 0.3% | 20.52 ± 6.9% | not timed | not timed | 423.11 ± 1.7% | | 1.00 | 1.08 | 20.58 |
| 10-bounded-repeat/context | 53 | 90.19 ± 2.5% | not timed | not timed | 57.65 ± 2.4% | 18.59 ± 0.4% | not timed | not timed | 90.82 ± 1.6% | | 0.99 | 1.56 | 4.85 |
| 10-bounded-repeat/capitals | 11 | 519.41 ± 8.9% | not timed | not timed | 492.52 ± 0.6% | 34.39 ± 0.6% | not timed | not timed | 519.08 ± 8.2% | | 1.00 | 1.05 | 15.10 |
| 11-unstructured-to-json/extract | 600 | 66.73 ± 0.2% | not timed | not timed | 62.49 ± 0.3% | 48.13 ± 0.8% | not timed | not timed | 66.46 ± 1.7% | | 1.00 | 1.07 | 1.39 |
| 12-dictionary/single | 1 | 440.77 ± 2.1% | not timed | not timed | 422.78 ± 0.5% | 0.37 ± 0.9% | not timed | not timed | 443.06 ± 1.5% | | 0.99 | 1.04 | 1185.19 |
| 14-quadratic/1x | 100 | 23.26 ± 3.1% | not timed | not timed | 10.61 ± 4.5% | 0.95 ± 2.2% | not timed | not timed | 23.42 ± 2.0% | | 0.99 | 2.19 | 24.38 |
| 14-quadratic/2x | 200 | 21.15 ± 2.3% | not timed | not timed | 5.16 ± 3.1% | 0.52 ± 8.3% | not timed | not timed | 21.17 ± 1.0% | | 1.00 | 4.10 | 40.52 |
| 14-quadratic/10x | 1000 | 11.07 ± 0.6% | not timed | not timed | 1.00 ± 1.3% | 0.12 ± 1.9% | not timed | not timed | 11.06 ± 1.8% | | 1.00 | 11.09 | 95.65 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.08 ± 6.1% | not timed | not timed | 0.33 ± 3.2% | 0.50 ± 2.2% | not timed | not timed | 1.08 ± 2.1% | | 1.01 | 3.29 | 2.17 |
| 04-ruff-noqa/compile-real | 1 | 113.49 ± 2.5% | not timed | not timed | 11.78 ± 1.0% | 128.35 ± 2.4% | not timed | not timed | 114.26 ± 0.2% | | 0.99 | 9.64 | 0.88 |
| 05-lexer-veryl/compile-single | 1 | 13.93 ± 2.1% | not timed | not timed | 2.22 ± 1.1% | 5.85 ± 1.6% | not timed | not timed | 14.08 ± 1.0% | | 0.99 | 6.28 | 2.38 |
| 07-unicode-character-data/compile | 1 | 120.53 ± 1.6% | not timed | not timed | 24.19 ± 1.2% | 32.47 ± 1.0% | not timed | not timed | 120.66 ± 0.5% | | 1.00 | 4.98 | 3.71 |
| 09-aws-keys/compile-full | 1 | 45.40 ± 0.6% | not timed | not timed | 6.73 ± 0.4% | 21.04 ± 4.2% | not timed | not timed | 45.58 ± 0.9% | | 1.00 | 6.74 | 2.16 |
| 09-aws-keys/compile-quick | 1 | 173.80 ± 1.0% | not timed | not timed | 44.79 ± 0.5% | 120.86 ± 2.9% | not timed | not timed | 174.80 ± 12.7% | | 0.99 | 3.88 | 1.44 |
| 10-bounded-repeat/compile-context | 1 | 48.15 ± 1.3% | not timed | not timed | 10.58 ± 0.7% | 14.97 ± 3.0% | not timed | not timed | 48.46 ± 1.7% | | 0.99 | 4.55 | 3.22 |
| 10-bounded-repeat/compile-capitals | 1 | 64.74 ± 8.7% | not timed | not timed | 7.96 ± 0.3% | 22.08 ± 2.3% | not timed | not timed | 65.12 ± 1.6% | | 0.99 | 8.13 | 2.93 |
| 11-unstructured-to-json/compile | 1 | 181.38 ± 0.7% | not timed | not timed | 38.07 ± 1.0% | 61.26 ± 4.1% | not timed | not timed | 181.41 ± 7.0% | | 1.00 | 4.77 | 2.96 |
| 12-dictionary/compile-single | 1 | 0.28 ± 2.4% | not timed | not timed | 0.06 ± 0.9% | 0.09 ± 14.4% | not timed | not timed | 0.28 ± 1.8% | | 0.99 | 4.75 | 3.05 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 6.04 ± 2.2% | not timed | not timed | 6.07 ± 0.7% | 0.55 ± 2.8% | not timed | not timed | 6.05 ± 2.9% | | 1.00 | 1.00 | 11.00 |
| dictionary/search/english-10 | 690 | 329.02 ± 14.2% | not timed | not timed | 96.40 ± 4.8% | 0.01 ± 0.6% | not timed | not timed | 329.50 ± 13.9% | | 1.00 | 3.41 | 53962.75 |
| dictionary/search/english-15 | 15 | 440.78 ± 1.9% | not timed | not timed | 424.28 ± 1.6% | 0.35 ± 1.0% | not timed | not timed | 443.74 ± 2.8% | | 0.99 | 1.04 | 1255.73 |
| folly/awyer-inn-busted | 1 | 18380.38 ± 0.7% | not timed | not timed | 104.77 ± 0.5% | 40.31 ± 1.9% | not timed | not timed | 18280.87 ± 2.3% | | 1.01 | 175.44 | 455.98 |
| folly/literal-never-match-rare | 0 | 23955.48 ± 3.1% | not timed | not timed | 21722.08 ± 2.5% | 27490.16 ± 1.3% | not timed | not timed | 23943.43 ± 1.9% | | 1.00 | 1.10 | 0.87 |
| folly/literal-never-match-frequent | 0 | 14900.20 ± 0.9% | not timed | not timed | 21506.62 ± 2.0% | 2030.36 ± 1.4% | not timed | not timed | 14909.36 ± 0.5% | | 1.00 | 0.69 | 7.34 |
| folly/literal-never-match-tricksy | 1 | 16768.22 ± 11.6% | not timed | not timed | 4024.67 ± 5.7% | 1266.52 ± 1.0% | not timed | not timed | 16612.52 ± 2.0% | | 1.01 | 4.17 | 13.24 |
| grep/every-line | 239963 | 1096.52 ± 0.8% | not timed | not timed | 729.89 ± 1.4% | 309.15 ± 33.5% | not timed | not timed | 1104.29 ± 2.2% | | 0.99 | 1.50 | 3.55 |
| grep/long-words-ascii | 5073 | 478.81 ± 1.3% | not timed | not timed | 402.07 ± 1.6% | 40.22 ± 6.2% | not timed | not timed | 479.15 ± 0.9% | | 1.00 | 1.19 | 11.90 |
| imported/leipzig/twain | 811 | 22720.40 ± 3.1% | not timed | not timed | 21371.10 ± 2.8% | 9746.23 ± 16.9% | not timed | not timed | 22969.70 ± 1.3% | | 0.99 | 1.06 | 2.33 |
| imported/leipzig/twain-insensitive | 965 | 10860.38 ± 2.9% | not timed | not timed | 8779.95 ± 2.0% | 39.04 ± 2.0% | not timed | not timed | 10943.82 ± 1.6% | | 0.99 | 1.24 | 278.18 |
| imported/leipzig/shing | 1540 | 16127.85 ± 4.5% | not timed | not timed | 13741.56 ± 1.0% | 31.52 ± 0.4% | not timed | not timed | 16445.05 ± 3.5% | | 0.98 | 1.17 | 511.75 |
| imported/leipzig/huck-saw | 262 | 14434.21 ± 4.2% | not timed | not timed | 13557.94 ± 0.7% | 32.73 ± 1.6% | not timed | not timed | 14738.91 ± 3.5% | | 0.98 | 1.06 | 441.05 |
| imported/leipzig/word-ending-nn | 262 | 498.99 ± 1.3% | not timed | not timed | 495.69 ± 1.9% | 22.23 ± 0.9% | not timed | not timed | 496.57 ± 0.7% | | 1.00 | 1.01 | 22.44 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 7862.47 ± 2.3% | not timed | not timed | 3447.43 ± 0.5% | 9.42 ± 0.6% | not timed | not timed | 7899.27 ± 2.8% | | 1.00 | 2.28 | 834.58 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 12724.14 ± 2.0% | not timed | not timed | 12321.54 ± 1.2% | 17.60 ± 0.5% | not timed | not timed | 12924.50 ± 3.7% | | 0.98 | 1.03 | 723.04 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4421.22 ± 3.3% | not timed | not timed | 777.02 ± 2.4% | 9.91 ± 0.9% | not timed | not timed | 4453.42 ± 1.3% | | 0.99 | 5.69 | 446.01 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 11410.72 ± 2.9% | not timed | not timed | 495.86 ± 0.9% | 11.00 ± 0.6% | not timed | not timed | 11516.44 ± 2.6% | | 0.99 | 23.01 | 1036.95 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 10871.11 ± 2.8% | not timed | not timed | 494.99 ± 0.6% | 9.03 ± 1.2% | not timed | not timed | 10980.61 ± 2.6% | | 0.99 | 21.96 | 1203.29 |
| imported/leipzig/tom-river | 2 | 8941.21 ± 3.8% | not timed | not timed | 10014.50 ± 2.4% | 31.52 ± 1.2% | not timed | not timed | 9200.24 ± 3.7% | | 0.97 | 0.89 | 283.63 |
| imported/leipzig/ing | 78424 | 486.93 ± 1.2% | not timed | not timed | 457.46 ± 1.0% | 25.65 ± 3.5% | not timed | not timed | 486.99 ± 1.2% | | 1.00 | 1.06 | 18.99 |
| imported/leipzig/ing-whitespace | 55248 | 1539.50 ± 1.5% | not timed | not timed | 1776.05 ± 1.1% | 18.71 ± 2.3% | not timed | not timed | 1542.46 ± 1.4% | | 1.00 | 0.87 | 82.29 |
| imported/leipzig/awyer-inn | 209 | 7136.17 ± 1.6% | not timed | not timed | 8906.04 ± 0.7% | 21.01 ± 0.4% | not timed | not timed | 7162.64 ± 2.4% | | 1.00 | 0.80 | 339.65 |
| imported/leipzig/quotes-bounded | 8886 | 1936.36 ± 6.0% | not timed | not timed | 2684.46 ± 1.4% | 34.56 ± 2.0% | not timed | not timed | 1950.17 ± 2.8% | | 0.99 | 0.72 | 56.03 |
| imported/leipzig/non-ascii-alternate | 2 | 17670.73 ± 5.1% | not timed | not timed | 13848.23 ± 1.9% | 46.16 ± 0.4% | not timed | not timed | 18018.66 ± 4.8% | | 0.98 | 1.28 | 382.81 |
| imported/leipzig/math-symbols | 69 | 1972.62 ± 1.2% | not timed | not timed | 493.92 ± 0.4% | 33.26 ± 1.6% | not timed | not timed | 1966.10 ± 3.6% | | 1.00 | 3.99 | 59.31 |
| imported/leipzig/bounded-strings-ending-z | 0 | 498.12 ± 0.7% | not timed | not timed | 493.71 ± 0.8% | 22.98 ± 1.2% | not timed | not timed | 496.58 ± 0.8% | | 1.00 | 1.01 | 21.68 |
| imported/lh3lh3-reb/uri | 17549 | 808.74 ± 2.5% | not timed | not timed | 827.27 ± 1.4% | 24.39 ± 3.3% | not timed | not timed | 804.90 ± 1.9% | | 1.00 | 0.98 | 33.16 |
| imported/lh3lh3-reb/email | 15057 | 1223.73 ± 2.9% | not timed | not timed | 821.17 ± 1.6% | 28.04 ± 2.9% | not timed | not timed | 1224.93 ± 2.2% | | 1.00 | 1.49 | 43.64 |
| imported/lh3lh3-reb/date | 668 | 948.71 ± 0.8% | not timed | not timed | 738.72 ± 1.4% | 42.98 ± 3.9% | not timed | not timed | 947.83 ± 0.5% | | 1.00 | 1.28 | 22.07 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 627.74 ± 0.3% | not timed | not timed | 365.75 ± 0.4% | 13.76 ± 1.3% | not timed | not timed | 626.78 ± 1.2% | | 1.00 | 1.72 | 45.61 |
| imported/mariomka/email | 92 | 19094.29 ± 1.7% | not timed | not timed | 24164.84 ± 0.8% | 29.53 ± 1.6% | not timed | not timed | 19125.56 ± 1.4% | | 1.00 | 0.79 | 646.54 |
| imported/mariomka/uri | 5301 | 4957.41 ± 1.3% | not timed | not timed | 5709.22 ± 0.5% | 29.83 ± 1.1% | not timed | not timed | 4995.58 ± 1.3% | | 0.99 | 0.87 | 166.17 |
| imported/mariomka/ip | 5 | 1902.09 ± 3.5% | not timed | not timed | 1888.25 ± 0.7% | 20.17 ± 4.8% | not timed | not timed | 1913.34 ± 5.7% | | 0.99 | 1.01 | 94.29 |
| imported/rsc/no-exponential | 0 | 795.83 ± 9.3% | not timed | not timed | 456.54 ± 15.2% | 22.15 ± 14.8% | not timed | not timed | 790.91 ± 3.1% | | 1.01 | 1.74 | 35.93 |
| imported/rsc/literal | 1 | 2169.72 ± 3.2% | not timed | not timed | 2107.82 ± 4.2% | 195.20 ± 33.3% | not timed | not timed | 2166.25 ± 12.7% | | 1.00 | 1.03 | 11.12 |
| imported/rsc/not-literal | 2 | 832.01 ± 1.8% | not timed | not timed | 1064.30 ± 0.7% | 44.37 ± 10.3% | not timed | not timed | 840.72 ± 8.7% | | 0.99 | 0.78 | 18.75 |
| imported/rsc/match-class | 1 | 1675.82 ± 1.0% | not timed | not timed | 2147.49 ± 2.8% | 51.17 ± 12.8% | not timed | not timed | 1684.21 ± 1.6% | | 1.00 | 0.78 | 32.75 |
| imported/rsc/match-class-in-range | 1 | 1674.84 ± 9.1% | not timed | not timed | 3389.96 ± 0.7% | 55.51 ± 14.9% | not timed | not timed | 1678.61 ± 0.7% | | 1.00 | 0.49 | 30.17 |
| imported/rsc/match-class-unicode | 1 | 494.71 ± 1.1% | not timed | not timed | 460.08 ± 0.6% | 62.10 ± 0.9% | not timed | not timed | 495.87 ± 0.7% | | 1.00 | 1.08 | 7.97 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1220.29 ± 2.4% | not timed | not timed | 1090.03 ± 2.1% | 276.38 ± 3.9% | not timed | not timed | 1213.52 ± 1.8% | | 1.01 | 1.12 | 4.42 |
| imported/rsc/anchored-literal-long-non-match | 0 | 18218.53 ± 1.3% | not timed | not timed | 16422.00 ± 2.1% | 4161.26 ± 3.7% | not timed | not timed | 18228.87 ± 1.7% | | 1.00 | 1.11 | 4.38 |
| imported/rsc/anchored-literal-short-match | 4 | 603.34 ± 3.8% | not timed | not timed | 776.17 ± 0.8% | 81.04 ± 11.4% | not timed | not timed | 634.53 ± 2.3% | | 0.95 | 0.78 | 7.44 |
| imported/rsc/anchored-literal-long-match | 4 | 9110.83 ± 1.5% | not timed | not timed | 11616.45 ± 0.6% | 1219.82 ± 1.7% | not timed | not timed | 9541.30 ± 1.5% | | 0.95 | 0.78 | 7.47 |
| imported/rsc/one-pass-short | 17 | 543.55 ± 9.3% | not timed | not timed | 360.50 ± 2.7% | 29.03 ± 12.9% | not timed | not timed | 547.33 ± 4.5% | | 0.99 | 1.51 | 18.72 |
| imported/rsc/one-pass-short-not | 17 | 354.80 ± 13.0% | not timed | not timed | 348.86 ± 0.7% | 29.98 ± 14.0% | not timed | not timed | 355.45 ± 6.9% | | 1.00 | 1.02 | 11.83 |
| imported/rsc/one-pass-long-prefix | 26 | 514.75 ± 2.4% | not timed | not timed | 423.28 ± 1.8% | 97.61 ± 19.4% | not timed | not timed | 518.56 ± 10.5% | | 0.99 | 1.22 | 5.27 |
| imported/rsc/one-pass-long-prefix-not | 26 | 518.53 ± 18.0% | not timed | not timed | 422.80 ± 3.2% | 69.09 ± 22.3% | not timed | not timed | 515.24 ± 3.3% | | 1.01 | 1.23 | 7.50 |
| imported/rsc/long-needle1 | 31 | 28785.76 ± 0.3% | not timed | not timed | 25749.01 ± 0.9% | 3.64 ± 1.6% | not timed | not timed | 28787.96 ± 0.4% | | 1.00 | 1.12 | 7903.77 |
| imported/rsc/long-needle2 | 31 | 28587.24 ± 1.5% | not timed | not timed | 164.79 ± 1.1% | 3.67 ± 1.5% | not timed | not timed | 28508.67 ± 2.9% | | 1.00 | 173.47 | 7789.32 |
| imported/rsc/easy0-32 | 26 | 1751.73 ± 3.5% | not timed | not timed | 1971.39 ± 1.7% | 134.52 ± 21.4% | not timed | not timed | 1762.60 ± 2.2% | | 0.99 | 0.89 | 13.02 |
| imported/rsc/easy0-1k | 26 | 17842.21 ± 2.8% | not timed | not timed | 17600.42 ± 1.4% | 2495.09 ± 17.5% | not timed | not timed | 17951.98 ± 1.6% | | 0.99 | 1.01 | 7.15 |
| imported/rsc/easy0-32k | 26 | 36528.13 ± 0.9% | not timed | not timed | 30459.31 ± 1.1% | 19759.54 ± 1.9% | not timed | not timed | 36440.75 ± 0.1% | | 1.00 | 1.20 | 1.85 |
| imported/rsc/easy0-1mb | 26 | 33211.76 ± 1.4% | not timed | not timed | 25426.00 ± 6.1% | 38880.09 ± 1.1% | not timed | not timed | 33300.52 ± 0.6% | | 1.00 | 1.31 | 0.85 |
| imported/rsc/easy1-32 | 19 | 1019.74 ± 8.6% | not timed | not timed | 1032.32 ± 15.0% | 121.34 ± 21.3% | not timed | not timed | 1018.33 ± 7.6% | | 1.00 | 0.99 | 8.40 |
| imported/rsc/easy1-1k | 19 | 20821.34 ± 3.4% | not timed | not timed | 21066.21 ± 1.1% | 2454.14 ± 30.1% | not timed | not timed | 20933.92 ± 1.0% | | 0.99 | 0.99 | 8.48 |
| imported/rsc/easy1-32k | 19 | 651303.08 ± 3.2% | not timed | not timed | 661837.83 ± 1.4% | 21722.02 ± 16.8% | not timed | not timed | 657012.51 ± 0.6% | | 0.99 | 0.98 | 29.98 |
| imported/rsc/easy1-1mb | 19 | 20976800.04 ± 1.4% | not timed | not timed | 21233674.15 ± 0.9% | 40936.80 ± 1.0% | not timed | not timed | 20980581.36 ± 0.5% | | 1.00 | 0.99 | 512.42 |
| imported/rsc/medium-32 | 27 | 937.34 ± 2.1% | not timed | not timed | 957.52 ± 2.3% | 65.32 ± 23.5% | not timed | not timed | 935.83 ± 0.6% | | 1.00 | 0.98 | 14.35 |
| imported/rsc/medium-1k | 27 | 16667.69 ± 9.9% | not timed | not timed | 16067.31 ± 0.6% | 69.22 ± 1.2% | not timed | not timed | 16766.80 ± 0.5% | | 0.99 | 1.04 | 240.78 |
| imported/rsc/medium-32k | 27 | 520905.06 ± 0.1% | not timed | not timed | 531612.14 ± 0.3% | 50.38 ± 2.3% | not timed | not timed | 518131.49 ± 9.3% | | 1.01 | 0.98 | 10339.83 |
| imported/rsc/medium-1mb | 27 | 16633738.84 ± 0.4% | not timed | not timed | 17038647.30 ± 16.3% | 50.98 ± 5.6% | not timed | not timed | 16725626.27 ± 0.6% | | 0.99 | 0.98 | 326277.33 |
| imported/rsc/hard-32 | 58 | 447.25 ± 3.7% | not timed | not timed | 384.91 ± 4.2% | 46.65 ± 4.9% | not timed | not timed | 440.06 ± 6.7% | | 1.02 | 1.16 | 9.59 |
| imported/rsc/hard-1k | 27 | 16184.32 ± 1.6% | not timed | not timed | 15059.51 ± 0.6% | 39.60 ± 1.9% | not timed | not timed | 16199.53 ± 0.9% | | 1.00 | 1.07 | 408.74 |
| imported/rsc/hard-32k | 27 | 507531.53 ± 0.8% | not timed | not timed | 471947.90 ± 0.6% | 28.58 ± 2.7% | not timed | not timed | 507492.26 ± 0.9% | | 1.00 | 1.08 | 17757.56 |
| imported/rsc/hard-1mb | 51 | 8960146.47 ± 0.5% | not timed | not timed | 7848175.82 ± 0.5% | 28.78 ± 1.8% | not timed | not timed | 8979980.94 ± 1.2% | | 1.00 | 1.14 | 311315.08 |
| imported/rsc/reallyhard0-32 | 58 | 272.11 ± 3.0% | not timed | not timed | 231.85 ± 0.2% | 46.55 ± 10.7% | not timed | not timed | 271.30 ± 2.2% | | 1.00 | 1.17 | 5.85 |
| imported/rsc/reallyhard0-1k | 27 | 486.65 ± 0.2% | not timed | not timed | 482.84 ± 0.5% | 39.80 ± 3.4% | not timed | not timed | 487.57 ± 0.8% | | 1.00 | 1.01 | 12.23 |
| imported/rsc/reallyhard0-32k | 27 | 494.93 ± 0.4% | not timed | not timed | 495.57 ± 0.9% | 28.94 ± 2.1% | not timed | not timed | 494.76 ± 0.6% | | 1.00 | 1.00 | 17.10 |
| imported/rsc/reallyhard0-1mb | 51 | 495.36 ± 0.4% | not timed | not timed | 496.21 ± 0.3% | 28.82 ± 2.2% | not timed | not timed | 496.47 ± 0.7% | | 1.00 | 1.00 | 17.19 |
| imported/rsc/reallyreallyhard0-32 | 47 | 296.84 ± 6.3% | not timed | not timed | 211.84 ± 0.7% | 57.91 ± 15.4% | not timed | not timed | 297.18 ± 2.3% | | 1.00 | 1.40 | 5.13 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7103.28 ± 0.5% | not timed | not timed | 8157.56 ± 2.5% | 31.60 ± 0.9% | not timed | not timed | 7121.46 ± 7.0% | | 1.00 | 0.87 | 224.82 |
| imported/rsc/reallyreallyhard0-32k | 16 | 33340.35 ± 0.5% | not timed | not timed | 28645.75 ± 1.0% | 23.58 ± 0.4% | not timed | not timed | 33384.86 ± 0.9% | | 1.00 | 1.16 | 1413.90 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 28891.79 ± 1.5% | not timed | not timed | 25291.40 ± 0.7% | 23.69 ± 4.8% | not timed | not timed | 29092.18 ± 6.5% | | 0.99 | 1.14 | 1219.79 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 288.28 ± 2.9% | not timed | not timed | 210.94 ± 0.9% | 57.88 ± 12.4% | not timed | not timed | 287.50 ± 1.4% | | 1.00 | 1.37 | 4.98 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5711.30 ± 0.4% | not timed | not timed | 7752.80 ± 0.3% | 31.56 ± 3.4% | not timed | not timed | 5727.68 ± 0.7% | | 1.00 | 0.74 | 180.94 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 32297.18 ± 1.0% | not timed | not timed | 28562.35 ± 0.3% | 23.67 ± 0.7% | not timed | not timed | 32324.07 ± 2.0% | | 1.00 | 1.13 | 1364.72 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 28783.73 ± 5.2% | not timed | not timed | 25354.95 ± 0.5% | 23.71 ± 0.6% | not timed | not timed | 28908.46 ± 0.5% | | 1.00 | 1.14 | 1213.89 |
| imported/sherlock/name-sherlock | 776 | 25348.98 ± 2.6% | not timed | not timed | 23399.87 ± 2.8% | 9753.88 ± 36.2% | not timed | not timed | 25403.54 ± 2.6% | | 1.00 | 1.08 | 2.60 |
| imported/sherlock/name-holmes | 2766 | 17417.03 ± 6.8% | not timed | not timed | 18521.01 ± 1.2% | 3182.91 ± 8.6% | not timed | not timed | 18367.09 ± 7.1% | | 0.95 | 0.94 | 5.47 |
| imported/sherlock/name-sherlock-holmes | 1365 | 25462.83 ± 1.4% | not timed | not timed | 23063.97 ± 1.2% | 7734.09 ± 34.5% | not timed | not timed | 25580.95 ± 0.6% | | 1.00 | 1.10 | 3.29 |
| imported/sherlock/name-sherlock-casei | 816 | 22794.60 ± 0.7% | not timed | not timed | 7904.83 ± 0.3% | 28.97 ± 2.2% | not timed | not timed | 22875.33 ± 0.5% | | 1.00 | 2.88 | 786.90 |
| imported/sherlock/name-holmes-casei | 2802 | 14634.71 ± 6.4% | not timed | not timed | 5544.72 ± 0.6% | 40.31 ± 3.5% | not timed | not timed | 14695.49 ± 3.1% | | 1.00 | 2.64 | 363.04 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 20130.37 ± 0.7% | not timed | not timed | 7725.01 ± 2.5% | 29.24 ± 2.5% | not timed | not timed | 20213.03 ± 2.3% | | 1.00 | 2.61 | 688.43 |
| imported/sherlock/name-whitespace | 1461 | 17978.28 ± 1.2% | not timed | not timed | 18442.58 ± 2.9% | 7110.11 ± 43.3% | not timed | not timed | 17848.12 ± 9.1% | | 1.01 | 0.97 | 2.53 |
| imported/sherlock/name-alt1 | 1142 | 16465.50 ± 5.8% | not timed | not timed | 26594.32 ± 1.7% | 3873.20 ± 22.6% | not timed | not timed | 16538.75 ± 1.7% | | 1.00 | 0.62 | 4.25 |
| imported/sherlock/name-alt2 | 3542 | 11135.13 ± 1.4% | not timed | not timed | 6872.61 ± 1.3% | 31.76 ± 2.5% | not timed | not timed | 11095.39 ± 1.2% | | 1.00 | 1.62 | 350.60 |
| imported/sherlock/name-alt3 | 4507 | 8291.88 ± 2.3% | not timed | not timed | 6195.65 ± 1.0% | 10.10 ± 0.6% | not timed | not timed | 8313.99 ± 1.6% | | 1.00 | 1.34 | 820.72 |
| imported/sherlock/name-alt3-casei | 4593 | 1374.11 ± 1.8% | not timed | not timed | 1109.11 ± 1.6% | 6.12 ± 0.2% | not timed | not timed | 1373.06 ± 1.7% | | 1.00 | 1.24 | 224.50 |
| imported/sherlock/name-alt4 | 3686 | 7664.02 ± 0.6% | not timed | not timed | 6492.38 ± 0.6% | 31.74 ± 1.1% | not timed | not timed | 7662.11 ± 0.2% | | 1.00 | 1.18 | 241.48 |
| imported/sherlock/name-alt4-casei | 4254 | 3174.57 ± 17.8% | not timed | not timed | 3293.73 ± 0.9% | 17.52 ± 1.0% | not timed | not timed | 3183.84 ± 7.5% | | 1.00 | 0.96 | 181.16 |
| imported/sherlock/name-alt5 | 4028 | 9916.88 ± 0.6% | not timed | not timed | 6641.69 ± 0.7% | 22.36 ± 0.9% | not timed | not timed | 9906.89 ± 0.3% | | 1.00 | 1.49 | 443.48 |
| imported/sherlock/name-alt5-casei | 4104 | 4795.48 ± 6.4% | not timed | not timed | 2299.80 ± 1.0% | 12.74 ± 0.7% | not timed | not timed | 4936.83 ± 6.2% | | 0.97 | 2.09 | 376.37 |
| imported/sherlock/no-match-uncommon | 0 | 28973.94 ± 0.7% | not timed | not timed | 24621.59 ± 0.4% | 36506.19 ± 1.7% | not timed | not timed | 28951.17 ± 1.1% | | 1.00 | 1.18 | 0.79 |
| imported/sherlock/no-match-common | 0 | 28757.12 ± 0.8% | not timed | not timed | 24717.84 ± 2.5% | 1559.41 ± 0.4% | not timed | not timed | 28787.14 ± 1.0% | | 1.00 | 1.16 | 18.44 |
| imported/sherlock/no-match-really-common | 0 | 22740.63 ± 2.4% | not timed | not timed | 23229.06 ± 3.9% | 1554.83 ± 0.9% | not timed | not timed | 22434.55 ± 4.3% | | 1.01 | 0.98 | 14.63 |
| imported/sherlock/the-lower | 21654 | 2187.17 ± 1.8% | not timed | not timed | 1889.96 ± 0.6% | 226.31 ± 20.7% | not timed | not timed | 2199.67 ± 1.7% | | 0.99 | 1.16 | 9.66 |
| imported/sherlock/the-upper | 2223 | 14587.95 ± 2.5% | not timed | not timed | 16219.33 ± 4.3% | 2462.55 ± 12.1% | not timed | not timed | 14685.64 ± 5.5% | | 0.99 | 0.90 | 5.92 |
| imported/sherlock/the-casei | 23961 | 2023.77 ± 1.7% | not timed | not timed | 1125.62 ± 1.2% | 36.03 ± 31.1% | not timed | not timed | 2020.93 ± 2.0% | | 1.00 | 1.80 | 56.17 |
| imported/sherlock/everything-greedy | 581881 | 255.23 ± 1.6% | not timed | not timed | 145.58 ± 1.1% | 25.14 ± 28.0% | not timed | not timed | 254.76 ± 2.9% | | 1.00 | 1.75 | 10.15 |
| imported/sherlock/everything-greedy-nl | 594933 | 415.55 ± 0.8% | not timed | not timed | 188.09 ± 0.5% | 26.97 ± 4.4% | not timed | not timed | 415.38 ± 1.0% | | 1.00 | 2.21 | 15.41 |
| imported/sherlock/letters | 447175 | 51.36 ± 2.4% | not timed | not timed | 32.53 ± 4.1% | 4.63 ± 8.3% | not timed | not timed | 51.40 ± 1.8% | | 1.00 | 1.58 | 11.10 |
| imported/sherlock/letters-upper | 14180 | 361.49 ± 5.2% | not timed | not timed | 309.65 ± 0.9% | 25.36 ± 22.8% | not timed | not timed | 364.55 ± 0.5% | | 0.99 | 1.17 | 14.25 |
| imported/sherlock/letters-lower | 432995 | 52.00 ± 2.0% | not timed | not timed | 33.57 ± 1.0% | 4.87 ± 24.1% | not timed | not timed | 51.94 ± 1.2% | | 1.00 | 1.55 | 10.67 |
| imported/sherlock/words | 447639 | 100.40 ± 1.3% | not timed | not timed | 72.69 ± 0.8% | 12.40 ± 15.4% | not timed | not timed | 100.42 ± 1.1% | | 1.00 | 1.38 | 8.10 |
| imported/sherlock/before-holmes | 4073 | 10085.09 ± 1.4% | not timed | not timed | 11414.81 ± 3.0% | 21.67 ± 2.5% | not timed | not timed | 10042.33 ± 1.7% | | 1.00 | 0.88 | 465.30 |
| imported/sherlock/before-after-holmes | 2593 | 9535.18 ± 2.6% | not timed | not timed | 12128.67 ± 6.5% | 21.73 ± 0.5% | not timed | not timed | 9503.73 ± 3.1% | | 1.00 | 0.79 | 438.71 |
| imported/sherlock/holmes-cochar-watson | 150 | 7445.91 ± 0.9% | not timed | not timed | 5672.36 ± 0.9% | 31.95 ± 1.7% | not timed | not timed | 7458.46 ± 1.4% | | 1.00 | 1.31 | 233.07 |
| imported/sherlock/holmes-coword-watson | 14309 | 1018.61 ± 2.0% | not timed | not timed | 1013.22 ± 0.3% | 6.44 ± 0.9% | not timed | not timed | 1020.96 ± 1.0% | | 1.00 | 1.01 | 158.27 |
| imported/sherlock/quotes | 14437 | 1230.48 ± 5.4% | not timed | not timed | 1626.96 ± 4.2% | 31.55 ± 5.9% | not timed | not timed | 1231.23 ± 1.3% | | 1.00 | 0.76 | 39.00 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20822.74 ± 0.7% | not timed | not timed | 20125.32 ± 0.9% | 37.24 ± 0.9% | not timed | not timed | 20807.97 ± 2.5% | | 1.00 | 1.03 | 559.21 |
| imported/sherlock/word-ending-n | 35297 | 377.32 ± 1.0% | not timed | not timed | 336.96 ± 0.8% | 20.96 ± 0.4% | not timed | not timed | 377.36 ± 1.0% | | 1.00 | 1.12 | 18.00 |
| imported/sherlock/repeated-class-negation | 2130 | 11029.87 ± 3.2% | not timed | not timed | 14161.62 ± 4.7% | 9.59 ± 1.0% | not timed | not timed | 11147.69 ± 3.4% | | 0.99 | 0.78 | 1150.02 |
| imported/sherlock/ing-suffix | 20547 | 461.82 ± 1.0% | not timed | not timed | 423.85 ± 1.5% | 25.98 ± 31.4% | not timed | not timed | 461.82 ± 2.9% | | 1.00 | 1.09 | 17.78 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1334.24 ± 2.0% | not timed | not timed | 2104.23 ± 1.4% | 18.78 ± 7.0% | not timed | not timed | 1339.86 ± 3.1% | | 1.00 | 0.63 | 71.04 |
| opt/accelerate/whole-line | 239963 | 424.68 ± 1.1% | not timed | not timed | 340.97 ± 0.4% | 86.82 ± 17.2% | not timed | not timed | 422.81 ± 1.3% | | 1.00 | 1.25 | 4.89 |
| opt/accelerate/non-dna | 16745 | 413.08 ± 1.3% | not timed | not timed | 389.56 ± 1.4% | 29.01 ± 44.2% | not timed | not timed | 413.13 ± 0.7% | | 1.00 | 1.06 | 14.24 |
| opt/backtrack/words-english | 40536 | 113.69 ± 11.0% | not timed | not timed | 94.97 ± 1.1% | 18.01 ± 8.5% | not timed | not timed | 114.64 ± 0.7% | | 0.99 | 1.20 | 6.31 |
| opt/fixed-length/too-small-ascii | 0 | 1080.28 ± 0.8% | not timed | not timed | 741.84 ± 10.7% | 105.30 ± 1.6% | not timed | not timed | 1076.76 ± 2.0% | | 1.00 | 1.46 | 10.26 |
| opt/fixed-length/too-big-ascii | 0 | 9329.04 ± 11.0% | not timed | not timed | 6219.22 ± 2.0% | 130.26 ± 2.0% | not timed | not timed | 9309.69 ± 1.6% | | 1.00 | 1.50 | 71.62 |
| opt/fixed-length/go33484-1 | 0 | 1791841.80 ± 4.3% | not timed | not timed | 1201783.66 ± 11.1% | 67377.70 ± 1.8% | not timed | not timed | 1788018.55 ± 1.5% | | 1.00 | 1.49 | 26.59 |
| opt/fixed-length/go33484-2 | 0 | 1785752.19 ± 1.5% | not timed | not timed | 1201339.19 ± 3.1% | 36293.60 ± 3.5% | not timed | not timed | 1795750.70 ± 1.2% | | 0.99 | 1.49 | 49.20 |
| opt/fixed-length/go33484-3 | 0 | 178843.12 ± 2.3% | not timed | not timed | 119065.50 ± 3.2% | 852.51 ± 6.9% | not timed | not timed | 177135.35 ± 2.0% | | 1.01 | 1.50 | 209.78 |
| opt/literal-alt/one-pattern | 1 | 513.67 ± 3.3% | not timed | not timed | 504.23 ± 0.8% | 0.36 ± 1.2% | not timed | not timed | 513.18 ± 2.0% | | 1.00 | 1.02 | 1433.53 |
| opt/onepass/fn-predicate | 916 | 362.95 ± 1.4% | not timed | not timed | 338.15 ± 0.7% | 178.07 ± 14.0% | not timed | not timed | 362.57 ± 9.9% | | 1.00 | 1.07 | 2.04 |
| opt/onepass/first-three-words-english | 35128 | 146.29 ± 11.5% | not timed | not timed | 186.95 ± 6.0% | 74.43 ± 18.2% | not timed | not timed | 146.89 ± 9.9% | | 1.00 | 0.78 | 1.97 |
| opt/prefilter/literal-english | 1 | 28586.14 ± 0.9% | not timed | not timed | 25484.06 ± 0.4% | 18540.18 ± 0.5% | not timed | not timed | 28538.46 ± 1.2% | | 1.00 | 1.12 | 1.54 |
| opt/prefilter/literal-casei-english | 1 | 22806.67 ± 2.1% | not timed | not timed | 9171.14 ± 3.2% | 30.03 ± 4.2% | not timed | not timed | 22737.29 ± 3.1% | | 1.00 | 2.49 | 759.56 |
| opt/prefilter/literal-russian | 1 | 29227.59 ± 3.4% | not timed | not timed | 25628.93 ± 6.6% | 1481.21 ± 0.8% | not timed | not timed | 29370.48 ± 0.6% | | 1.00 | 1.14 | 19.73 |
| opt/prefilter/literal-casei-russian | 1 | 16815.78 ± 0.8% | not timed | not timed | 7219.05 ± 2.7% | 32.10 ± 10.0% | not timed | not timed | 16828.03 ± 1.6% | | 1.00 | 2.33 | 523.79 |
| opt/prefilter/rust-functions | 948 | 9920.56 ± 1.2% | not timed | not timed | 8764.49 ± 1.0% | 1617.31 ± 2.1% | not timed | not timed | 9984.19 ± 2.0% | | 0.99 | 1.13 | 6.13 |
| opt/reverse-anchored/word-end | 1 | 29975352.21 ± 1.7% | not timed | not timed | 29359598.92 ± 1.0% | 46.97 ± 2.8% | not timed | not timed | 29843965.55 ± 1.8% | | 1.00 | 1.02 | 638137.94 |
| opt/reverse-inner/holmes | 2593 | 9564.99 ± 2.2% | not timed | not timed | 12152.65 ± 3.4% | 21.64 ± 0.3% | not timed | not timed | 9554.72 ± 2.7% | | 1.00 | 0.79 | 441.94 |
| opt/reverse-inner/email | 47 | 27755.75 ± 3.9% | not timed | not timed | 28698.78 ± 1.7% | 29.79 ± 0.9% | not timed | not timed | 28222.07 ± 2.2% | | 0.98 | 0.97 | 931.64 |
| opt/reverse-inner/factored-prefix | 3542 | 489.11 ± 0.0% | not timed | not timed | 484.21 ± 0.5% | 11.44 ± 1.5% | not timed | not timed | 490.55 ± 1.5% | | 1.00 | 1.01 | 42.74 |
| opt/reverse-inner/no-quadratic-backward | 0 | 17149.43 ± 0.7% | not timed | not timed | 495.65 ± 0.5% | 66.82 ± 1.9% | not timed | not timed | 17124.13 ± 1.2% | | 1.00 | 34.60 | 256.66 |
| opt/reverse-inner/no-quadratic-forward | 0 | 578.31 ± 5.2% | not timed | not timed | 228.92 ± 0.5% | 25.60 ± 1.0% | not timed | not timed | 576.88 ± 5.4% | | 1.00 | 2.53 | 22.59 |
| opt/reverse-suffix/holmes | 4073 | 10083.96 ± 4.9% | not timed | not timed | 11408.50 ± 3.4% | 21.81 ± 0.7% | not timed | not timed | 10120.02 ± 2.2% | | 1.00 | 0.88 | 462.32 |
| opt/reverse-suffix/no-quadratic | 0 | 17254.73 ± 10.4% | not timed | not timed | 497.86 ± 0.4% | 67.36 ± 4.0% | not timed | not timed | 17290.81 ± 0.6% | | 1.00 | 34.66 | 256.15 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 156.27 ± 12.7% | not timed | not timed | 161.33 ± 1.9% | 13.41 ± 13.2% | not timed | not timed | 151.47 ± 7.8% | | 1.03 | 0.97 | 11.66 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 156.38 ± 3.9% | not timed | not timed | 160.90 ± 2.7% | 14.09 ± 18.6% | not timed | not timed | 156.68 ± 11.8% | | 1.00 | 0.97 | 11.10 |
| reported/i1095-word-repetition/unicode-search | 512 | 118.44 ± 64.4% | not timed | not timed | 0.47 ± 1.0% | 97.17 ± 4.2% | not timed | not timed | 118.92 ± 76.7% | | 1.00 | 253.67 | 1.22 |
| reported/i1095-word-repetition/ascii-search | 256 | 263.92 ± 3.8% | not timed | not timed | 248.56 ± 2.8% | 91.86 ± 0.8% | not timed | not timed | 264.10 ± 0.6% | | 1.00 | 1.06 | 2.87 |
| reported/i13-subset-regex/original-ascii | 4094 | 7744.52 ± 1.3% | not timed | not timed | 3344.70 ± 1.7% | 9.44 ± 0.1% | not timed | not timed | 7793.65 ± 2.1% | | 0.99 | 2.32 | 820.07 |
| reported/i13-subset-regex/original-unicode | 4094 | 7751.62 ± 2.6% | not timed | not timed | 186.40 ± 1.8% | 9.43 ± 0.3% | not timed | not timed | 7766.71 ± 1.6% | | 1.00 | 41.59 | 821.90 |
| reported/i13-subset-regex/big-ascii | 1955 | 7368.85 ± 2.0% | not timed | not timed | 50.98 ± 2.5% | 8.25 ± 0.3% | not timed | not timed | 7385.53 ± 2.1% | | 1.00 | 144.56 | 893.38 |
| reported/i13-subset-regex/big-unicode | 1955 | 7343.18 ± 4.8% | not timed | not timed | 8.77 ± 55.4% | 8.26 ± 0.1% | not timed | not timed | 7362.52 ± 2.4% | | 1.00 | 837.36 | 889.09 |
| reported/i13-subset-regex/huge-ascii | 55 | 6916.17 ± 1.7% | not timed | not timed | 8.57 ± 0.5% | 7.84 ± 0.3% | not timed | not timed | 6917.77 ± 2.2% | | 1.00 | 807.04 | 882.54 |
| reported/i13-subset-regex/huge-unicode | 55 | 6862.70 ± 2.0% | not timed | not timed | 8.03 ± 0.9% | 7.83 ± 0.5% | not timed | not timed | 6865.46 ± 1.9% | | 1.00 | 854.26 | 876.85 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.04 ± 0.5% | not timed | not timed | 8.63 ± 0.6% | 7.82 ± 1.2% | not timed | not timed | 6.04 ± 0.4% | | 1.00 | 0.70 | 0.77 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.04 ± 0.9% | not timed | not timed | 8.60 ± 0.7% | 7.84 ± 0.3% | not timed | not timed | 5.60 ± 0.3% | | 1.08 | 0.70 | 0.77 |
| reported/i787-keywords/ascii | 5674 | 441.95 ± 2.4% | not timed | not timed | 113.00 ± 0.7% | 6.40 ± 1.3% | not timed | not timed | 445.79 ± 2.0% | | 0.99 | 3.91 | 69.05 |
| reported/i787-keywords/opt-ascii | 5674 | 446.27 ± 2.1% | not timed | not timed | 232.52 ± 0.7% | 10.16 ± 0.9% | not timed | not timed | 444.12 ± 2.7% | | 1.00 | 1.92 | 43.92 |
| slow/quadratic-regex-1x | 100 | 7.03 ± 0.6% | not timed | not timed | 5.31 ± 0.6% | 0.05 ± 1.2% | not timed | not timed | 7.04 ± 2.0% | | 1.00 | 1.33 | 144.25 |
| slow/quadratic-regex-2x | 199 | 3.09 ± 0.7% | not timed | not timed | 2.60 ± 0.5% | 0.01 ± 1.2% | not timed | not timed | 3.09 ± 0.5% | | 1.00 | 1.19 | 244.09 |
| slow/quadratic-haystack-1x | 100 | 23.50 ± 8.4% | not timed | not timed | 10.60 ± 0.6% | 0.99 ± 16.0% | not timed | not timed | 23.51 ± 1.7% | | 1.00 | 2.22 | 23.68 |
| slow/quadratic-haystack-2x | 200 | 21.19 ± 1.6% | not timed | not timed | 5.17 ± 0.3% | 0.54 ± 0.8% | not timed | not timed | 21.21 ± 9.0% | | 1.00 | 4.10 | 38.92 |
| unicode/codepoints/any-one | 1112064 | 299.40 ± 1.0% | not timed | not timed | 231.65 ± 1.0% | 14.52 ± 29.7% | not timed | not timed | 298.89 ± 6.0% | | 1.00 | 1.29 | 20.63 |
| unicode/codepoints/any-all | 4382592 | 225.91 ± 0.7% | not timed | not timed | 225.38 ± 0.7% | 99.20 ± 4.0% | not timed | not timed | 225.77 ± 1.4% | | 1.00 | 1.00 | 2.28 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.47 ± 0.7% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 497.81 ± 0.5% | not timed | not timed | 495.12 ± 0.6% | 136.59 ± 1.7% | not timed | not timed | 497.10 ± 0.9% | | 1.00 | 1.01 | 3.64 |
| unicode/overlapping-words/ascii | 6156 | 35.27 ± 2.3% | not timed | not timed | 38.95 ± 0.4% | 4.00 ± 3.9% | not timed | not timed | 35.30 ± 2.9% | | 1.00 | 0.91 | 8.82 |
| unicode/overlapping-words/english | 6156 | 14.95 ± 0.4% | not timed | not timed | 1.88 ± 0.8% | 2.24 ± 0.9% | not timed | not timed | 13.90 ± 0.7% | | 1.08 | 7.97 | 6.67 |
| unicode/overlapping-words/russian | 5710 | 4.44 ± 6.1% | not timed | not timed | 1.85 ± 0.8% | 5.81 ± 10.6% | not timed | not timed | 4.21 ± 0.5% | | 1.06 | 2.40 | 0.76 |
| unicode/word/boundary-any-english | 450561 | 104.12 ± 0.6% | not timed | not timed | 71.96 ± 0.9% | 10.91 ± 14.3% | not timed | not timed | 104.41 ± 1.0% | | 1.00 | 1.45 | 9.54 |
| unicode/word/boundary-long-english | 3466 | 497.97 ± 0.4% | not timed | not timed | 488.19 ± 1.0% | 28.65 ± 0.8% | not timed | not timed | 498.43 ± 0.3% | | 1.00 | 1.02 | 17.38 |
| unicode/word/around-holmes-english | 27 | 27304.69 ± 1.3% | not timed | not timed | 25263.90 ± 1.0% | 19.33 ± 0.7% | not timed | not timed | 27291.71 ± 1.0% | | 1.00 | 1.08 | 1412.27 |
| wild/bibleref/long | 874 | 466.97 ± 0.9% | not timed | not timed | 472.47 ± 0.3% | 7.24 ± 22.8% | not timed | not timed | 468.43 ± 0.4% | | 1.00 | 0.99 | 64.50 |
| wild/bibleref/short | 30 | 22.84 ± 2.0% | not timed | not timed | 29.62 ± 0.8% | 13.19 ± 12.4% | not timed | not timed | 22.90 ± 9.2% | | 1.00 | 0.77 | 1.73 |
| wild/bibleref/line | 874 | 411.28 ± 1.3% | not timed | not timed | 221.08 ± 0.4% | 8.01 ± 0.9% | not timed | not timed | 411.77 ± 0.5% | | 1.00 | 1.86 | 51.37 |
| wild/caddy/caddy | 6 | 400.03 ± 0.3% | not timed | not timed | 230.28 ± 6.9% | 67.00 ± 17.1% | not timed | not timed | 399.86 ± 10.9% | | 1.00 | 1.74 | 5.97 |
| wild/dot-star-capture/rust-src-tools | 6 | 992.56 ± 8.9% | not timed | not timed | 283.70 ± 0.8% | 12.69 ± 1.4% | not timed | not timed | 1015.36 ± 3.0% | | 0.98 | 3.50 | 78.24 |
| wild/ruff/noqa | 84 | 439.09 ± 0.5% | not timed | not timed | 434.96 ± 9.5% | 19.16 ± 2.3% | not timed | not timed | 439.08 ± 3.7% | | 1.00 | 1.01 | 22.92 |
| wild/ruff/unnecessary-coding-comment | 16 | 851.85 ± 4.2% | not timed | not timed | 561.41 ± 0.4% | 122.62 ± 11.8% | not timed | not timed | 856.00 ± 2.9% | | 1.00 | 1.52 | 6.95 |
| wild/ruff/string-quote-prefix | 2972 | 1291.11 ± 7.3% | not timed | not timed | 409.57 ± 0.4% | 266.76 ± 25.2% | not timed | not timed | 1294.87 ± 1.3% | | 1.00 | 3.15 | 4.84 |
| wild/ruff/space-around-operator | 1224378 | 200.14 ± 4.1% | not timed | not timed | 189.25 ± 0.2% | 16.50 ± 1.8% | not timed | not timed | 199.41 ± 1.7% | | 1.00 | 1.06 | 12.13 |
| wild/ruff/shebang | 282 | 878.93 ± 1.0% | not timed | not timed | 335.39 ± 0.6% | 101.51 ± 12.3% | not timed | not timed | 882.45 ± 0.5% | | 1.00 | 2.62 | 8.66 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13149.60 ± 1.0% | not timed | not timed | 14094.00 ± 1.2% | 6091.43 ± 1.0% | not timed | not timed | 13161.42 ± 0.1% | | 1.00 | 0.93 | 2.16 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12569.68 ± 1.3% | not timed | not timed | 13681.64 ± 0.4% | 5740.18 ± 0.5% | not timed | not timed | 12574.94 ± 11.7% | | 1.00 | 0.92 | 2.19 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12925.06 ± 2.4% | not timed | not timed | 13867.44 ± 1.5% | 5826.55 ± 0.9% | not timed | not timed | 12927.04 ± 1.7% | | 1.00 | 0.93 | 2.22 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 11290.66 ± 0.8% | not timed | not timed | 13838.82 ± 0.4% | 5997.51 ± 0.3% | not timed | not timed | 11287.97 ± 1.2% | | 1.00 | 0.82 | 1.88 |
| wild/url/search | 234965 | 369.99 ± 2.9% | not timed | not timed | 56.67 ± 2.9% | 2.03 ± 0.7% | not timed | not timed | 371.43 ± 1.1% | | 1.00 | 6.53 | 182.17 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 52.4% | not timed | not timed | 0.01 ± 1.4% | 0.01 ± 24.7% | not timed | not timed | 0.02 ± 1.7% | | 0.99 | 3.28 | 3.72 |
| dictionary/compile/english-15 | 1 | 0.28 ± 2.0% | not timed | not timed | 0.06 ± 2.2% | 0.10 ± 6.0% | not timed | not timed | 0.28 ± 18.5% | | 1.00 | 4.41 | 2.96 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.18 ± 34.0% | not timed | not timed | 0.02 ± 2.8% | 29.17 ± 11.7% | not timed | not timed | 0.18 ± 3.0% | | 1.00 | 9.78 | 0.0061 |
| reported/i1095-word-repetition/ascii-compile | 1 | 34.34 ± 13.8% | not timed | not timed | 11.89 ± 0.6% | 50.74 ± 14.0% | not timed | not timed | 33.62 ± 11.2% | | 1.02 | 2.89 | 0.68 |
| reported/i787-keywords/compile | 1 | 32.18 ± 19.3% | not timed | not timed | 1.71 ± 0.6% | 16.06 ± 19.1% | not timed | not timed | 33.43 ± 16.1% | | 0.96 | 18.79 | 2.00 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 361.38 ± 4.3% | not timed | not timed | 123.90 ± 0.9% | 538.77 ± 27.5% | not timed | not timed | 362.49 ± 11.7% | | 1.00 | 2.92 | 0.67 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 46.18 ± 2.8% | not timed | not timed | 3.62 ± 1.2% | 39.79 ± 2.3% | not timed | not timed | 46.86 ± 2.4% | | 0.99 | 12.75 | 1.16 |
| unicode/compile/one-letter | 53 | 5.57 ± 18.5% | not timed | not timed | 4.65 ± 0.5% | 52.23 ± 8.0% | not timed | not timed | 5.64 ± 4.2% | | 0.99 | 1.20 | 0.11 |
| unicode/compile/fifty-letters | 1 | 0.81 ± 5.0% | not timed | not timed | 0.10 ± 0.9% | 53.20 ± 13.7% | not timed | not timed | 0.83 ± 14.3% | | 0.97 | 8.07 | 0.0153 |
| unicode/compile/fifty-letters-ascii | 1 | 180.79 ± 15.0% | not timed | not timed | 52.04 ± 12.3% | 180.50 ± 23.9% | not timed | not timed | 180.74 ± 6.2% | | 1.00 | 3.47 | 1.00 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 400.85 ± 4.4% | not timed | not timed | 38.61 ± 0.4% | 652.18 ± 27.8% | not timed | not timed | 403.33 ± 4.9% | | 0.99 | 10.38 | 0.61 |
| unicode/compile/match-every-line-ascii | 4 | 654.59 ± 7.5% | not timed | not timed | 145.57 ± 1.9% | 514.25 ± 22.5% | not timed | not timed | 659.62 ± 6.9% | | 0.99 | 4.50 | 1.27 |
| unicode/compile/negated-class-matches-codepoint | 1 | 335.62 ± 7.3% | not timed | not timed | 41.72 ± 1.0% | 1080.04 ± 14.4% | not timed | not timed | 336.52 ± 4.0% | | 1.00 | 8.04 | 0.31 |
| wild/bibleref/compile | 3 | 4.60 ± 18.4% | not timed | not timed | 1.79 ± 1.9% | 26.62 ± 13.0% | not timed | not timed | 4.96 ± 8.5% | | 0.93 | 2.57 | 0.17 |
| wild/url/compile | 1 | 0.54 ± 12.5% | not timed | not timed | 0.13 ± 3.3% | 0.38 ± 15.8% | not timed | not timed | 0.55 ± 11.3% | | 0.99 | 4.05 | 1.42 |

