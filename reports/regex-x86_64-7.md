# bench-regex

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | AMD EPYC 7763 64-Core Processor |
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
| literal: a word | 217 | 38264.09 ± 1.4% | 9474.18 ± 0.4% | 28.37 ± 2.5% | 31345.88 ± 0.7% | 9114.62 ± 6.2% | 10.93 ± 0.3% | 75.80 ± 0.3% | 38348.85 ± 1.9% | 4.04 | 1.00 | 1.22 | 4.20 |
| literal: a word that is not there | 0 | 54528.93 ± 1.3% | 8421.08 ± 2.0% | 28.39 ± 0.5% | 39841.05 ± 2.0% | 30173.87 ± 0.3% | 10.84 ± 0.3% | 71.06 ± 0.8% | 54723.36 ± 4.1% | 6.48 | 1.00 | 1.37 | 1.81 |
| literal: one of four words | 661 | 11761.34 ± 0.9% | 1377.90 ± 2.5% | 12.83 ± 0.3% | 9053.01 ± 4.6% | 19.26 ± 1.7% | 4.01 ± 0.3% | 6.04 ± 0.6% | 11707.17 ± 1.6% | 8.54 | 1.00 | 1.30 | 610.72 |
| literal: a word in any case | 217 | 32245.11 ± 2.2% | 1472.12 ± 0.2% | 20.08 ± 0.7% | 9247.62 ± 0.3% | 37.30 ± 7.8% | refused | differs | 32495.04 ± 2.3% | 21.90 | 0.99 | 3.49 | 864.49 |
| literal: an href attribute | 33 | 29973.06 ± 1.1% | 539.84 ± 0.1% | 25.74 ± 1.0% | 27117.59 ± 0.5% | 2052.97 ± 1.4% | 8.32 ± 0.3% | 63.37 ± 0.5% | 30224.23 ± 1.6% | 55.52 | 0.99 | 1.11 | 14.60 |
| literal: a word, second text | 123 | 38549.02 ± 3.0% | 3779.02 ± 2.4% | 28.13 ± 3.1% | 31914.67 ± 2.3% | 7224.80 ± 4.6% | 12.15 ± 0.8% | 65.58 ± 3.0% | 38368.75 ± 3.4% | 10.20 | 1.00 | 1.21 | 5.34 |
| class: two capitalized words | 1331 | 953.85 ± 1.7% | 528.32 ± 0.3% | 26.29 ± 6.2% | 503.35 ± 0.2% | 34.46 ± 0.5% | 9.47 ± 1.3% | 57.46 ± 9.6% | 947.89 ± 1.1% | 1.81 | 1.01 | 1.90 | 27.68 |
| class: a word that ends in ing | 3399 | 505.28 ± 0.2% | 505.50 ± 0.2% | 17.79 ± 0.7% | 473.08 ± 0.4% | 25.75 ± 31.8% | 5.38 ± 0.3% | 16.51 ± 1.4% | 505.23 ± 0.1% | 1.00 | 1.00 | 1.07 | 19.62 |
| class: a word in capitals | 2332 | 1317.67 ± 0.6% | 534.31 ± 0.1% | 27.84 ± 0.2% | 497.27 ± 0.5% | 36.80 ± 5.7% | 10.54 ± 1.1% | 77.64 ± 0.1% | 1318.95 ± 0.5% | 2.47 | 1.00 | 2.65 | 35.80 |
| class: a number | 8288 | 2245.53 ± 1.0% | 724.61 ± 0.5% | 27.44 ± 0.4% | 1471.92 ± 0.3% | 36.96 ± 6.5% | 0.34 ± 0.6% | 55.57 ± 14.2% | 2259.91 ± 14.3% | 3.10 | 0.99 | 1.53 | 60.76 |
| class: two capitalized words, second text | 5359 | 447.26 ± 0.1% | 449.83 ± 0.2% | 23.76 ± 0.3% | 417.42 ± 1.9% | 29.02 ± 9.9% | 10.80 ± 0.9% | 52.82 ± 0.3% | 447.01 ± 0.1% | 0.99 | 1.00 | 1.07 | 15.41 |
| other: a word between two words | 6104 | 718.90 ± 0.4% | 523.74 ± 0.7% | 23.31 ± 0.6% | 699.07 ± 0.8% | 102.19 ± 7.8% | 7.35 ± 0.4% | 58.11 ± 0.2% | 715.53 ± 0.4% | 1.37 | 1.00 | 1.03 | 7.03 |
| other: a number before a unit, second text | 1481 | 7293.45 ± 0.6% | 969.41 ± 0.3% | 26.85 ± 0.3% | 6431.66 ± 0.3% | 35.26 ± 13.6% | 11.23 ± 0.8% | 56.57 ± 0.8% | 7284.65 ± 1.5% | 7.52 | 1.00 | 1.13 | 206.87 |
| other: a heading's start tag | 110 | 18715.41 ± 3.1% | 653.83 ± 1.4% | 27.43 ± 6.8% | 2012.10 ± 3.2% | 1483.88 ± 4.7% | 10.19 ± 1.2% | 74.30 ± 2.4% | 18732.87 ± 3.9% | 28.62 | 1.00 | 9.30 | 12.61 |
| other: a whole word | 217 | 23905.52 ± 1.9% | 532.46 ± 0.2% | 26.13 ± 0.7% | 22703.37 ± 1.4% | 41.36 ± 13.8% | 9.56 ± 0.1% | 46.05 ± 14.5% | 24023.58 ± 1.5% | 44.90 | 1.00 | 1.05 | 577.93 |
| other: a line's first word, second text | 3716 | 2211.09 ± 0.3% | 521.20 ± 0.4% | 29.24 ± 10.3% | 1705.78 ± 1.5% | 53.38 ± 3.3% | refused | refused | 2222.22 ± 0.5% | 4.24 | 0.99 | 1.30 | 41.42 |
| other: fourteen octets before an x | 87 | 24629.32 ± 1.3% | 235.40 ± 0.7% | 7.02 ± 3.3% | 2961.60 ± 1.1% | 9.03 ± 0.5% | differs | 14.60 ± 2.0% | 24658.82 ± 1.3% | 104.63 | 1.00 | 8.32 | 2727.26 |
| other: a Greek word | 21815 | 443.73 ± 1.7% | 351.88 ± 0.1% | 36.19 ± 0.4% | 265.27 ± 0.6% | 45.49 ± 12.4% | differs | refused | 444.56 ± 0.3% | 1.26 | 1.00 | 1.67 | 9.75 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 26.85 ± 0.3% | 26.81 ± 11.1% | 0.88 ± 1.4% | 16.78 ± 0.2% | 2.34 ± 0.4% | differs | 3.61 ± 2.4% | 26.76 ± 0.6% | 1.00 | 1.00 | 1.60 | 11.48 |
| a UUID | 32895 | 23.39 ± 0.2% | 22.83 ± 2.5% | 0.69 ± 12.7% | 12.80 ± 0.3% | 2.53 ± 6.3% | 0.44 ± 1.2% | 3.08 ± 1.7% | 23.42 ± 0.3% | 1.02 | 1.00 | 1.83 | 9.26 |
| an IPv4 address | 33176 | 34.70 ± 14.6% | 34.67 ± 0.4% | 1.93 ± 11.8% | 23.95 ± 0.1% | 5.80 ± 1.4% | differs | 3.44 ± 0.4% | 34.70 ± 0.5% | 1.00 | 1.00 | 1.45 | 5.98 |
| a date and time | 32954 | 31.61 ± 0.2% | 31.76 ± 12.7% | 1.36 ± 1.1% | 17.77 ± 0.5% | 6.69 ± 1.2% | 0.77 ± 0.1% | 5.89 ± 14.7% | 31.76 ± 0.4% | 1.00 | 1.00 | 1.78 | 4.73 |
| a field path | 32606 | 29.28 ± 0.3% | 25.86 ± 0.5% | 0.98 ± 1.0% | 19.37 ± 0.3% | 2.94 ± 0.3% | differs | 2.44 ± 0.4% | 29.26 ± 0.2% | 1.13 | 1.00 | 1.51 | 9.95 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 8.73 ± 24.6% | 8.65 ± 3.5% | 8.64 ± 20.1% | 10.81 ± 0.2% | 4.78 ± 1.3% | 0.64 ± 0.5% | none | 8.66 ± 8.5% | 1.01 | 1.01 | 0.81 | 1.83 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 217.76 ± 12.7% | 218.02 ± 0.2% | 253.85 ± 0.4% | 78.96 ± 2.1% | 182.24 ± 2.5% | 573.30 ± 4.0% | 3510.55 ± 13.0% | 217.66 ± 1.0% | 1.00 | 1.00 | 2.76 | 1.19 |
| a UUID | 62 | 148.20 ± 0.3% | 148.52 ± 0.5% | 164.24 ± 10.1% | 46.45 ± 7.2% | 89.71 ± 3.2% | 214.35 ± 2.5% | 3852.68 ± 0.2% | 147.91 ± 0.7% | 1.00 | 1.00 | 3.19 | 1.65 |
| an IPv4 address | 29 | 381.98 ± 0.4% | 381.53 ± 12.8% | 512.14 ± 0.3% | 70.63 ± 0.7% | 114.30 ± 17.0% | 342.76 ± 1.0% | 6655.68 ± 8.1% | 381.81 ± 0.3% | 1.00 | 1.00 | 5.41 | 3.34 |
| a date and time | 56 | 279.96 ± 0.1% | 280.62 ± 0.2% | 341.83 ± 0.2% | 68.88 ± 0.9% | 121.33 ± 1.3% | 379.09 ± 1.9% | 3887.21 ± 1.0% | 280.15 ± 0.2% | 1.00 | 1.00 | 4.06 | 2.31 |
| a field path | 39 | 231.28 ± 1.0% | 231.35 ± 1.1% | 272.95 ± 0.5% | 74.14 ± 1.5% | 172.37 ± 3.4% | 620.81 ± 0.9% | 4428.31 ± 0.6% | 230.72 ± 12.3% | 1.00 | 1.00 | 3.12 | 1.34 |
| literal: a word | 7 | 568.50 ± 0.6% | 623.33 ± 0.6% | 1043.71 ± 0.5% | 474.01 ± 0.8% | 564.14 ± 2.0% | 1283.03 ± 0.3% | 24357.54 ± 0.6% | 568.97 ± 10.1% | 0.91 | 1.00 | 1.20 | 1.01 |
| literal: a word that is not there | 8 | 545.34 ± 0.8% | 602.23 ± 0.2% | 982.27 ± 0.5% | 435.94 ± 1.0% | 536.99 ± 2.5% | 1208.17 ± 0.4% | 23162.15 ± 2.3% | 544.01 ± 1.4% | 0.91 | 1.00 | 1.25 | 1.02 |
| literal: one of four words | 26 | 220.07 ± 0.7% | 352.02 ± 3.2% | 454.14 ± 2.5% | 41.63 ± 0.8% | 218.51 ± 1.9% | 471.61 ± 0.4% | 9691.60 ± 0.4% | 220.68 ± 0.9% | 0.63 | 1.00 | 5.29 | 1.01 |
| literal: a word in any case | 11 | 393.95 ± 2.4% | 420.13 ± 4.4% | 586.46 ± 0.4% | 14.82 ± 15.3% | 614.46 ± 2.1% | refused | 18251.56 ± 1.5% | 394.01 ± 6.9% | 0.94 | 1.00 | 26.59 | 0.64 |
| literal: an href attribute | 12 | 313.97 ± 2.7% | 328.61 ± 9.6% | 417.74 ± 2.7% | 36.36 ± 3.5% | 415.62 ± 5.2% | 984.82 ± 3.4% | 16855.36 ± 1.9% | 313.64 ± 2.9% | 0.96 | 1.00 | 8.63 | 0.76 |
| literal: a word, second text | 10 | 498.89 ± 2.1% | 555.21 ± 0.4% | 864.40 ± 0.3% | 394.60 ± 2.3% | 472.17 ± 2.5% | 1032.97 ± 2.2% | 20094.49 ± 2.7% | 497.52 ± 11.2% | 0.90 | 1.00 | 1.26 | 1.06 |
| class: two capitalized words | 23 | 425.33 ± 20.5% | 458.18 ± 1.3% | 644.08 ± 2.3% | 93.65 ± 0.4% | 449.84 ± 2.3% | 924.75 ± 1.1% | 6053.23 ± 1.4% | 425.24 ± 0.7% | 0.93 | 1.00 | 4.54 | 0.95 |
| class: a word that ends in ing | 9 | 518.05 ± 0.6% | 598.25 ± 1.5% | 967.08 ± 3.0% | 113.64 ± 1.1% | 627.51 ± 3.2% | 1415.95 ± 3.1% | 14553.76 ± 0.9% | 519.06 ± 0.7% | 0.87 | 1.00 | 4.56 | 0.83 |
| class: a word in capitals | 16 | 487.89 ± 1.8% | 525.91 ± 6.5% | 800.45 ± 26.2% | 119.66 ± 2.3% | 644.18 ± 1.5% | 1264.37 ± 3.8% | 8114.91 ± 2.3% | 489.02 ± 0.7% | 0.93 | 1.00 | 4.08 | 0.76 |
| class: a number | 6 | 608.52 ± 13.0% | 669.54 ± 0.8% | 1166.30 ± 9.7% | 36.69 ± 0.3% | 1195.17 ± 1.1% | 2253.54 ± 1.9% | 19825.79 ± 11.0% | 611.84 ± 7.8% | 0.91 | 0.99 | 16.58 | 0.51 |
| class: two capitalized words, second text | 23 | 427.81 ± 1.2% | 448.30 ± 2.2% | 624.91 ± 4.2% | 95.23 ± 0.9% | 445.01 ± 3.3% | 922.01 ± 0.2% | 6043.16 ± 25.8% | 423.79 ± 1.8% | 0.95 | 1.01 | 4.49 | 0.96 |
| other: a word between two words | 13 | 488.19 ± 0.4% | 511.51 ± 2.0% | 771.24 ± 0.2% | 120.16 ± 1.0% | 428.98 ± 1.9% | 1009.49 ± 0.6% | 12445.82 ± 0.7% | 489.24 ± 0.8% | 0.95 | 1.00 | 4.06 | 1.14 |
| other: a number before a unit, second text | 15 | 393.30 ± 2.5% | 444.97 ± 4.0% | 626.55 ± 0.9% | 33.92 ± 0.5% | 534.37 ± 1.4% | 1149.06 ± 3.4% | 12587.62 ± 2.0% | 392.33 ± 0.7% | 0.88 | 1.00 | 11.59 | 0.74 |
| other: a heading's start tag | 13 | 326.28 ± 2.0% | 337.63 ± 0.5% | 432.30 ± 1.8% | 35.52 ± 0.7% | 514.55 ± 0.7% | 1089.47 ± 0.3% | 15050.13 ± 1.6% | 326.54 ± 21.9% | 0.97 | 1.00 | 9.19 | 0.63 |
| other: a whole word | 11 | 500.55 ± 0.6% | 536.79 ± 0.5% | 818.01 ± 1.0% | 108.43 ± 2.9% | 499.12 ± 1.5% | 1052.44 ± 1.3% | 18715.72 ± 4.4% | 498.18 ± 18.8% | 0.93 | 1.00 | 4.62 | 1.00 |
| other: a line's first word, second text | 17 | 483.81 ± 0.2% | 528.40 ± 1.0% | 795.73 ± 13.3% | 115.91 ± 1.0% | 582.99 ± 2.2% | refused | refused | 483.97 ± 0.1% | 0.92 | 1.00 | 4.17 | 0.83 |
| other: fourteen octets before an x | 16 | 82.72 ± 1.7% | 116.31 ± 2.7% | 129.77 ± 1.5% | 13.95 ± 1.6% | 394.61 ± 7.2% | 464.06 ± 2.8% | 11806.03 ± 3.5% | 82.78 ± 1.6% | 0.71 | 1.00 | 5.93 | 0.21 |
| other: a Greek word | 8 | 421.88 ± 0.2% | 579.13 ± 0.4% | 949.54 ± 1.8% | 46.30 ± 0.6% | 1182.20 ± 24.7% | 2078.69 ± 1.8% | refused | 422.72 ± 0.7% | 0.73 | 1.00 | 9.11 | 0.36 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 40106.61 ± 1.7% | not timed | not timed | 27042.42 ± 2.4% | 1886.84 ± 12.5% | not timed | not timed | 40439.48 ± 0.7% | | 0.99 | 1.48 | 21.26 |
| 01-literal/sherlock-casei-en | 522 | 35850.17 ± 2.2% | not timed | not timed | 6584.05 ± 0.1% | 24.12 ± 8.6% | not timed | not timed | 35675.77 ± 3.3% | | 1.00 | 5.44 | 1486.53 |
| 01-literal/sherlock-ru | 724 | 39920.33 ± 1.2% | not timed | not timed | 27876.96 ± 12.3% | 1053.68 ± 7.3% | not timed | not timed | 39836.29 ± 2.5% | | 1.00 | 1.43 | 37.89 |
| 01-literal/sherlock-casei-ru | 746 | 9424.86 ± 1.4% | not timed | not timed | 5536.93 ± 0.5% | 30.60 ± 1.3% | not timed | not timed | 9396.76 ± 0.3% | | 1.00 | 1.70 | 308.04 |
| 01-literal/sherlock-zh | 30 | 45387.39 ± 1.9% | not timed | not timed | 36769.95 ± 0.4% | 1264.44 ± 0.5% | not timed | not timed | 45110.37 ± 0.8% | | 1.01 | 1.23 | 35.90 |
| 02-literal-alternate/sherlock-en | 714 | 10306.90 ± 1.3% | not timed | not timed | 8903.22 ± 0.4% | 14.38 ± 2.1% | not timed | not timed | 9894.44 ± 0.6% | | 1.04 | 1.16 | 716.98 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2095.72 ± 0.3% | not timed | not timed | 1814.49 ± 0.8% | 8.93 ± 0.7% | not timed | not timed | 2103.32 ± 0.6% | | 1.00 | 1.15 | 234.69 |
| 02-literal-alternate/sherlock-ru | 899 | 7948.41 ± 0.2% | not timed | not timed | 4273.15 ± 0.3% | 19.44 ± 6.3% | not timed | not timed | 7976.37 ± 0.3% | | 1.00 | 1.86 | 408.86 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2066.37 ± 1.0% | not timed | not timed | 1047.01 ± 3.0% | 8.54 ± 0.8% | not timed | not timed | 2060.12 ± 1.7% | | 1.00 | 1.97 | 242.01 |
| 02-literal-alternate/sherlock-zh | 207 | 14503.19 ± 1.0% | not timed | not timed | 10427.44 ± 0.3% | 26.38 ± 2.9% | not timed | not timed | 14364.90 ± 0.8% | | 1.01 | 1.39 | 549.73 |
| 03-date/ascii | 111817 | 112.11 ± 2.1% | not timed | not timed | 85.12 ± 0.4% | 0.18 ± 3.1% | not timed | not timed | 111.84 ± 1.3% | | 1.00 | 1.32 | 631.61 |
| 04-ruff-noqa/real | 84 | 433.13 ± 0.4% | not timed | not timed | 437.26 ± 0.8% | 14.21 ± 2.2% | not timed | not timed | 437.55 ± 0.2% | | 0.99 | 0.99 | 30.48 |
| 04-ruff-noqa/tweaked | 44 | 742.31 ± 1.1% | not timed | not timed | 420.87 ± 0.6% | 295.10 ± 0.3% | not timed | not timed | 742.56 ± 10.3% | | 1.00 | 1.76 | 2.52 |
| 05-lexer-veryl/single | 124800 | 3.60 ± 2.7% | not timed | not timed | 4.35 ± 2.3% | 0.21 ± 7.1% | not timed | not timed | 3.64 ± 2.2% | | 0.99 | 0.83 | 16.74 |
| 06-cloud-flare-redos/original | 107 | 386.66 ± 1.5% | not timed | not timed | 192.91 ± 0.4% | 20.55 ± 40.3% | not timed | not timed | 386.51 ± 0.5% | | 1.00 | 2.00 | 18.81 |
| 06-cloud-flare-redos/simplified-short | 102 | 355.48 ± 0.6% | not timed | not timed | 191.95 ± 0.3% | 20.59 ± 0.6% | not timed | not timed | 365.42 ± 1.3% | | 0.97 | 1.85 | 17.27 |
| 06-cloud-flare-redos/simplified-long | 10000 | 512.03 ± 0.1% | not timed | not timed | 211.54 ± 0.6% | 24.19 ± 0.4% | not timed | not timed | 511.61 ± 0.6% | | 1.00 | 2.42 | 21.16 |
| 07-unicode-character-data/parse-line | 558784 | 208.87 ± 25.9% | not timed | not timed | 164.88 ± 0.8% | 36.35 ± 3.1% | not timed | not timed | 205.68 ± 2.2% | | 1.02 | 1.27 | 5.75 |
| 08-words/all-english | 56691 | 108.23 ± 2.4% | not timed | not timed | 73.98 ± 1.0% | 10.06 ± 4.9% | not timed | not timed | 99.35 ± 0.8% | | 1.09 | 1.46 | 10.76 |
| 08-words/long-english | 839 | 539.12 ± 0.3% | not timed | not timed | 512.45 ± 0.2% | 26.70 ± 2.2% | not timed | not timed | 538.87 ± 0.2% | | 1.00 | 1.05 | 20.19 |
| 09-aws-keys/full | 0 | 950.41 ± 1.2% | not timed | not timed | 461.28 ± 0.3% | 50.43 ± 4.7% | not timed | not timed | 950.35 ± 0.5% | | 1.00 | 2.06 | 18.85 |
| 09-aws-keys/quick | 0 | 993.95 ± 1.0% | not timed | not timed | 804.62 ± 10.8% | 331.50 ± 0.4% | not timed | not timed | 994.90 ± 8.9% | | 1.00 | 1.24 | 3.00 |
| 10-bounded-repeat/letters-en | 1833 | 486.23 ± 0.2% | not timed | not timed | 432.19 ± 4.1% | 16.92 ± 1.2% | not timed | not timed | 486.92 ± 0.4% | | 1.00 | 1.13 | 28.74 |
| 10-bounded-repeat/letters-ru | 3475 | 430.34 ± 0.7% | not timed | not timed | 407.85 ± 0.2% | 19.65 ± 14.2% | not timed | not timed | 430.64 ± 0.7% | | 1.00 | 1.06 | 21.90 |
| 10-bounded-repeat/context | 53 | 88.94 ± 2.5% | not timed | not timed | 55.54 ± 1.1% | 16.91 ± 0.6% | not timed | not timed | 88.52 ± 2.3% | | 1.00 | 1.60 | 5.26 |
| 10-bounded-repeat/capitals | 11 | 559.24 ± 8.4% | not timed | not timed | 531.39 ± 1.2% | 30.55 ± 7.5% | not timed | not timed | 558.86 ± 7.4% | | 1.00 | 1.05 | 18.31 |
| 11-unstructured-to-json/extract | 600 | 58.69 ± 3.3% | not timed | not timed | 62.20 ± 20.2% | 40.87 ± 2.6% | not timed | not timed | 58.82 ± 2.1% | | 1.00 | 0.94 | 1.44 |
| 12-dictionary/single | 1 | 462.66 ± 1.7% | not timed | not timed | 442.18 ± 0.2% | 0.32 ± 7.3% | not timed | not timed | 464.26 ± 2.0% | | 1.00 | 1.05 | 1465.93 |
| 14-quadratic/1x | 100 | 22.55 ± 0.9% | not timed | not timed | 9.13 ± 0.2% | 0.80 ± 15.3% | not timed | not timed | 22.65 ± 24.4% | | 1.00 | 2.47 | 28.31 |
| 14-quadratic/2x | 200 | 20.34 ± 0.4% | not timed | not timed | 4.92 ± 3.2% | 0.43 ± 1.1% | not timed | not timed | 20.35 ± 0.4% | | 1.00 | 4.14 | 46.99 |
| 14-quadratic/10x | 1000 | 11.76 ± 3.9% | not timed | not timed | 1.05 ± 0.2% | 0.09 ± 1.7% | not timed | not timed | 11.77 ± 1.2% | | 1.00 | 11.19 | 126.19 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 0.99 ± 0.4% | not timed | not timed | 0.39 ± 0.6% | 0.48 ± 4.8% | not timed | not timed | 0.99 ± 0.7% | | 1.00 | 2.55 | 2.07 |
| 04-ruff-noqa/compile-real | 1 | 104.10 ± 1.4% | not timed | not timed | 12.95 ± 0.7% | 123.98 ± 23.9% | not timed | not timed | 104.18 ± 0.6% | | 1.00 | 8.04 | 0.84 |
| 05-lexer-veryl/compile-single | 1 | 12.28 ± 0.3% | not timed | not timed | 2.36 ± 0.9% | 5.90 ± 1.6% | not timed | not timed | 12.11 ± 12.6% | | 1.01 | 5.20 | 2.08 |
| 07-unicode-character-data/compile | 1 | 109.65 ± 0.8% | not timed | not timed | 24.50 ± 0.7% | 32.14 ± 2.1% | not timed | not timed | 110.50 ± 1.1% | | 0.99 | 4.48 | 3.41 |
| 09-aws-keys/compile-full | 1 | 44.85 ± 0.8% | not timed | not timed | 7.41 ± 0.5% | 20.38 ± 4.6% | not timed | not timed | 44.85 ± 1.4% | | 1.00 | 6.05 | 2.20 |
| 09-aws-keys/compile-quick | 1 | 160.66 ± 3.1% | not timed | not timed | 45.35 ± 0.7% | 116.38 ± 2.5% | not timed | not timed | 160.47 ± 1.1% | | 1.00 | 3.54 | 1.38 |
| 10-bounded-repeat/compile-context | 1 | 50.22 ± 5.4% | not timed | not timed | 11.68 ± 34.9% | 15.18 ± 2.8% | not timed | not timed | 50.26 ± 1.7% | | 1.00 | 4.30 | 3.31 |
| 10-bounded-repeat/compile-capitals | 1 | 69.03 ± 2.9% | not timed | not timed | 8.97 ± 0.6% | 22.34 ± 1.8% | not timed | not timed | 70.83 ± 0.3% | | 0.97 | 7.69 | 3.09 |
| 11-unstructured-to-json/compile | 1 | 163.50 ± 1.1% | not timed | not timed | 36.92 ± 3.4% | 59.26 ± 3.5% | not timed | not timed | 167.31 ± 0.9% | | 0.98 | 4.43 | 2.76 |
| 12-dictionary/compile-single | 1 | 0.28 ± 4.8% | not timed | not timed | 0.07 ± 53.5% | 0.09 ± 8.4% | not timed | not timed | 0.28 ± 4.9% | | 1.00 | 4.15 | 3.28 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 5.32 ± 1.8% | not timed | not timed | 5.72 ± 22.7% | 0.55 ± 16.3% | not timed | not timed | 5.45 ± 0.6% | | 0.98 | 0.93 | 9.60 |
| dictionary/search/english-10 | 690 | 332.84 ± 17.0% | not timed | not timed | 108.62 ± 6.5% | 0.00 ± 0.3% | not timed | not timed | 332.86 ± 18.0% | | 1.00 | 3.06 | 67504.76 |
| dictionary/search/english-15 | 15 | 461.70 ± 1.6% | not timed | not timed | 440.97 ± 0.4% | 0.29 ± 4.0% | not timed | not timed | 464.39 ± 1.7% | | 0.99 | 1.05 | 1598.70 |
| folly/awyer-inn-busted | 1 | 19720.23 ± 2.2% | not timed | not timed | 108.34 ± 7.2% | 37.07 ± 3.3% | not timed | not timed | 19422.82 ± 2.7% | | 1.02 | 182.02 | 532.00 |
| folly/literal-never-match-rare | 0 | 55244.60 ± 5.6% | not timed | not timed | 40047.54 ± 3.5% | 55478.25 ± 2.6% | not timed | not timed | 54967.70 ± 5.7% | | 1.01 | 1.38 | 1.00 |
| folly/literal-never-match-frequent | 0 | 20399.85 ± 0.4% | not timed | not timed | 39783.18 ± 1.4% | 2085.42 ± 0.4% | not timed | not timed | 20289.84 ± 0.2% | | 1.01 | 0.51 | 9.78 |
| folly/literal-never-match-tricksy | 1 | 22569.97 ± 3.0% | not timed | not timed | 4778.17 ± 1.8% | 1510.58 ± 0.7% | not timed | not timed | 22732.39 ± 0.6% | | 0.99 | 4.72 | 14.94 |
| grep/every-line | 239963 | 1209.48 ± 1.8% | not timed | not timed | 791.97 ± 11.9% | 291.94 ± 29.7% | not timed | not timed | 1213.56 ± 0.5% | | 1.00 | 1.53 | 4.14 |
| grep/long-words-ascii | 5073 | 503.46 ± 14.7% | not timed | not timed | 414.79 ± 0.5% | 37.45 ± 6.5% | not timed | not timed | 502.49 ± 1.0% | | 1.00 | 1.21 | 13.44 |
| imported/leipzig/twain | 811 | 34828.12 ± 25.2% | not timed | not timed | 31819.88 ± 5.8% | 10040.85 ± 5.5% | not timed | not timed | 37630.59 ± 23.0% | | 0.93 | 1.09 | 3.47 |
| imported/leipzig/twain-insensitive | 965 | 14513.90 ± 1.6% | not timed | not timed | 11008.75 ± 0.4% | 35.38 ± 0.6% | not timed | not timed | 14498.60 ± 3.7% | | 1.00 | 1.32 | 410.27 |
| imported/leipzig/shing | 1540 | 19724.98 ± 11.6% | not timed | not timed | 17242.81 ± 8.1% | 29.65 ± 3.6% | not timed | not timed | 20156.48 ± 10.4% | | 0.98 | 1.14 | 665.32 |
| imported/leipzig/huck-saw | 262 | 19193.12 ± 5.3% | not timed | not timed | 15128.76 ± 4.0% | 27.01 ± 0.3% | not timed | not timed | 19210.51 ± 10.6% | | 1.00 | 1.27 | 710.55 |
| imported/leipzig/word-ending-nn | 262 | 532.54 ± 0.1% | not timed | not timed | 532.21 ± 0.1% | 21.42 ± 1.6% | not timed | not timed | 533.12 ± 0.2% | | 1.00 | 1.00 | 24.86 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9169.82 ± 2.6% | not timed | not timed | 3084.55 ± 3.4% | 9.70 ± 1.0% | not timed | not timed | 9256.42 ± 6.0% | | 0.99 | 2.97 | 944.98 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 15959.74 ± 3.9% | not timed | not timed | 13841.47 ± 2.1% | 14.65 ± 4.5% | not timed | not timed | 15740.50 ± 5.5% | | 1.01 | 1.15 | 1089.48 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4943.44 ± 8.3% | not timed | not timed | 705.00 ± 13.3% | 8.76 ± 2.7% | not timed | not timed | 4953.18 ± 1.2% | | 1.00 | 7.01 | 564.51 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 13994.07 ± 2.6% | not timed | not timed | 530.36 ± 0.9% | 9.82 ± 1.2% | not timed | not timed | 13997.08 ± 11.8% | | 1.00 | 26.39 | 1425.62 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 13379.29 ± 5.5% | not timed | not timed | 531.24 ± 0.4% | 8.49 ± 1.0% | not timed | not timed | 13267.73 ± 37.4% | | 1.01 | 25.18 | 1576.68 |
| imported/leipzig/tom-river | 2 | 10480.81 ± 1.5% | not timed | not timed | 10657.83 ± 0.7% | 26.72 ± 1.6% | not timed | not timed | 10443.45 ± 2.9% | | 1.00 | 0.98 | 392.30 |
| imported/leipzig/ing | 78424 | 524.83 ± 0.6% | not timed | not timed | 492.66 ± 0.3% | 24.86 ± 3.3% | not timed | not timed | 507.87 ± 1.1% | | 1.03 | 1.07 | 21.11 |
| imported/leipzig/ing-whitespace | 55248 | 1555.65 ± 0.3% | not timed | not timed | 1871.11 ± 0.8% | 17.52 ± 4.1% | not timed | not timed | 1552.44 ± 0.9% | | 1.00 | 0.83 | 88.80 |
| imported/leipzig/awyer-inn | 209 | 8948.97 ± 4.3% | not timed | not timed | 11261.13 ± 3.7% | 19.41 ± 2.5% | not timed | not timed | 8933.34 ± 3.7% | | 1.00 | 0.79 | 461.05 |
| imported/leipzig/quotes-bounded | 8886 | 2035.39 ± 0.2% | not timed | not timed | 2811.34 ± 0.5% | 31.97 ± 3.9% | not timed | not timed | 2036.65 ± 1.0% | | 1.00 | 0.72 | 63.66 |
| imported/leipzig/non-ascii-alternate | 2 | 27090.44 ± 9.5% | not timed | not timed | 16174.61 ± 5.5% | 42.63 ± 4.2% | not timed | not timed | 28036.78 ± 12.8% | | 0.97 | 1.67 | 635.53 |
| imported/leipzig/math-symbols | 69 | 2122.91 ± 1.3% | not timed | not timed | 530.88 ± 1.2% | 31.38 ± 1.4% | not timed | not timed | 2124.09 ± 0.7% | | 1.00 | 4.00 | 67.65 |
| imported/leipzig/bounded-strings-ending-z | 0 | 533.99 ± 0.8% | not timed | not timed | 531.48 ± 0.7% | 20.13 ± 1.9% | not timed | not timed | 533.83 ± 5.8% | | 1.00 | 1.00 | 26.53 |
| imported/lh3lh3-reb/uri | 17549 | 762.10 ± 5.8% | not timed | not timed | 888.61 ± 0.5% | 23.63 ± 3.2% | not timed | not timed | 762.05 ± 0.3% | | 1.00 | 0.86 | 32.25 |
| imported/lh3lh3-reb/email | 15057 | 1196.04 ± 0.3% | not timed | not timed | 922.55 ± 0.6% | 25.53 ± 2.6% | not timed | not timed | 1192.63 ± 0.5% | | 1.00 | 1.30 | 46.85 |
| imported/lh3lh3-reb/date | 668 | 969.95 ± 6.9% | not timed | not timed | 819.52 ± 0.7% | 43.64 ± 5.4% | not timed | not timed | 970.09 ± 0.6% | | 1.00 | 1.18 | 22.22 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 637.94 ± 0.7% | not timed | not timed | 373.37 ± 0.3% | 12.75 ± 0.8% | not timed | not timed | 636.93 ± 0.5% | | 1.00 | 1.71 | 50.02 |
| imported/mariomka/email | 92 | 28387.82 ± 3.5% | not timed | not timed | 42226.60 ± 2.0% | 28.34 ± 6.5% | not timed | not timed | 29707.93 ± 5.3% | | 0.96 | 0.67 | 1001.55 |
| imported/mariomka/uri | 5301 | 5276.95 ± 1.0% | not timed | not timed | 6368.31 ± 1.1% | 28.20 ± 0.8% | not timed | not timed | 5200.43 ± 1.8% | | 1.01 | 0.83 | 187.12 |
| imported/mariomka/ip | 5 | 2160.21 ± 3.3% | not timed | not timed | 2033.29 ± 1.1% | 17.71 ± 0.4% | not timed | not timed | 2163.89 ± 2.9% | | 1.00 | 1.06 | 122.00 |
| imported/rsc/no-exponential | 0 | 668.68 ± 1.6% | not timed | not timed | 332.89 ± 3.6% | 19.56 ± 0.7% | not timed | not timed | 669.28 ± 6.5% | | 1.00 | 2.01 | 34.19 |
| imported/rsc/literal | 1 | 2037.77 ± 31.5% | not timed | not timed | 1684.29 ± 2.3% | 163.53 ± 10.9% | not timed | not timed | 2070.34 ± 4.8% | | 0.98 | 1.21 | 12.46 |
| imported/rsc/not-literal | 2 | 829.95 ± 2.1% | not timed | not timed | 722.64 ± 0.3% | 40.89 ± 8.3% | not timed | not timed | 831.44 ± 1.2% | | 1.00 | 1.15 | 20.30 |
| imported/rsc/match-class | 1 | 1551.96 ± 0.5% | not timed | not timed | 1468.79 ± 0.1% | 49.48 ± 0.3% | not timed | not timed | 1550.34 ± 1.0% | | 1.00 | 1.06 | 31.36 |
| imported/rsc/match-class-in-range | 1 | 1556.00 ± 2.4% | not timed | not timed | 2648.20 ± 1.2% | 50.82 ± 11.8% | not timed | not timed | 1556.44 ± 1.7% | | 1.00 | 0.59 | 30.62 |
| imported/rsc/match-class-unicode | 1 | 489.98 ± 0.6% | not timed | not timed | 456.40 ± 0.6% | 61.62 ± 0.6% | not timed | not timed | 489.10 ± 0.2% | | 1.00 | 1.07 | 7.95 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1190.05 ± 1.2% | not timed | not timed | 896.99 ± 1.2% | 208.77 ± 1.2% | not timed | not timed | 1192.24 ± 1.4% | | 1.00 | 1.33 | 5.70 |
| imported/rsc/anchored-literal-long-non-match | 0 | 17839.20 ± 4.2% | not timed | not timed | 13417.92 ± 24.4% | 3097.57 ± 3.0% | not timed | not timed | 17816.80 ± 10.5% | | 1.00 | 1.33 | 5.76 |
| imported/rsc/anchored-literal-short-match | 4 | 639.77 ± 1.4% | not timed | not timed | 519.27 ± 27.8% | 79.80 ± 32.2% | not timed | not timed | 639.52 ± 1.3% | | 1.00 | 1.23 | 8.02 |
| imported/rsc/anchored-literal-long-match | 4 | 9551.80 ± 1.5% | not timed | not timed | 7706.19 ± 1.4% | 1199.95 ± 21.5% | not timed | not timed | 9501.67 ± 54.0% | | 1.01 | 1.24 | 7.96 |
| imported/rsc/one-pass-short | 17 | 421.76 ± 8.9% | not timed | not timed | 221.89 ± 0.7% | 26.21 ± 10.5% | not timed | not timed | 419.83 ± 1.8% | | 1.00 | 1.90 | 16.09 |
| imported/rsc/one-pass-short-not | 17 | 263.23 ± 7.2% | not timed | not timed | 230.11 ± 0.6% | 26.16 ± 27.2% | not timed | not timed | 254.23 ± 2.3% | | 1.04 | 1.14 | 10.06 |
| imported/rsc/one-pass-long-prefix | 26 | 381.32 ± 2.0% | not timed | not timed | 284.70 ± 0.8% | 77.19 ± 12.2% | not timed | not timed | 379.10 ± 1.3% | | 1.01 | 1.34 | 4.94 |
| imported/rsc/one-pass-long-prefix-not | 26 | 386.72 ± 0.6% | not timed | not timed | 285.32 ± 0.4% | 64.00 ± 22.6% | not timed | not timed | 385.97 ± 1.8% | | 1.00 | 1.36 | 6.04 |
| imported/rsc/long-needle1 | 31 | 54219.44 ± 1.2% | not timed | not timed | 39647.87 ± 35.7% | 3.32 ± 15.8% | not timed | not timed | 53970.08 ± 1.9% | | 1.00 | 1.37 | 16353.39 |
| imported/rsc/long-needle2 | 31 | 56430.42 ± 14.5% | not timed | not timed | 171.45 ± 0.6% | 3.32 ± 0.3% | not timed | not timed | 56501.70 ± 14.9% | | 1.00 | 329.13 | 17008.98 |
| imported/rsc/easy0-32 | 26 | 1430.21 ± 0.4% | not timed | not timed | 1334.10 ± 19.7% | 107.64 ± 36.9% | not timed | not timed | 1430.42 ± 8.2% | | 1.00 | 1.07 | 13.29 |
| imported/rsc/easy0-1k | 26 | 16497.55 ± 2.0% | not timed | not timed | 15875.21 ± 2.6% | 1512.23 ± 22.9% | not timed | not timed | 16771.40 ± 0.7% | | 0.98 | 1.04 | 10.91 |
| imported/rsc/easy0-32k | 26 | 53604.31 ± 1.3% | not timed | not timed | 38549.66 ± 0.4% | 20671.71 ± 1.3% | not timed | not timed | 53547.44 ± 1.3% | | 1.00 | 1.39 | 2.59 |
| imported/rsc/easy0-1mb | 26 | 56250.87 ± 5.1% | not timed | not timed | 40196.82 ± 4.4% | 56376.04 ± 0.9% | not timed | not timed | 56360.60 ± 1.1% | | 1.00 | 1.40 | 1.00 |
| imported/rsc/easy1-32 | 19 | 707.39 ± 2.0% | not timed | not timed | 644.32 ± 2.0% | 115.85 ± 17.4% | not timed | not timed | 708.52 ± 2.3% | | 1.00 | 1.10 | 6.11 |
| imported/rsc/easy1-1k | 19 | 14497.84 ± 2.4% | not timed | not timed | 13130.70 ± 12.0% | 1804.55 ± 9.1% | not timed | not timed | 14558.77 ± 10.3% | | 1.00 | 1.10 | 8.03 |
| imported/rsc/easy1-32k | 19 | 456101.71 ± 3.4% | not timed | not timed | 416182.28 ± 0.6% | 22530.49 ± 12.0% | not timed | not timed | 458779.22 ± 0.8% | | 0.99 | 1.10 | 20.24 |
| imported/rsc/easy1-1mb | 19 | 14570742.62 ± 0.4% | not timed | not timed | 13276273.89 ± 10.9% | 55234.88 ± 2.7% | not timed | not timed | 14818076.96 ± 0.5% | | 0.98 | 1.10 | 263.80 |
| imported/rsc/medium-32 | 27 | 683.08 ± 12.2% | not timed | not timed | 629.84 ± 0.2% | 58.95 ± 3.0% | not timed | not timed | 684.25 ± 14.4% | | 1.00 | 1.08 | 11.59 |
| imported/rsc/medium-1k | 27 | 12181.81 ± 1.6% | not timed | not timed | 11237.26 ± 6.7% | 61.15 ± 1.8% | not timed | not timed | 12165.43 ± 3.0% | | 1.00 | 1.08 | 199.23 |
| imported/rsc/medium-32k | 27 | 378413.98 ± 1.5% | not timed | not timed | 349885.41 ± 1.1% | 41.20 ± 44.8% | not timed | not timed | 380338.48 ± 1.1% | | 0.99 | 1.08 | 9183.77 |
| imported/rsc/medium-1mb | 27 | 12103185.35 ± 1.4% | not timed | not timed | 11173818.13 ± 0.5% | 41.49 ± 29.1% | not timed | not timed | 12199919.00 ± 1.2% | | 0.99 | 1.08 | 291709.44 |
| imported/rsc/hard-32 | 58 | 372.60 ± 4.7% | not timed | not timed | 340.88 ± 0.8% | 40.72 ± 14.5% | not timed | not timed | 372.25 ± 1.3% | | 1.00 | 1.09 | 9.15 |
| imported/rsc/hard-1k | 27 | 11676.16 ± 0.6% | not timed | not timed | 11133.93 ± 2.0% | 33.43 ± 0.3% | not timed | not timed | 11676.61 ± 0.5% | | 1.00 | 1.05 | 349.29 |
| imported/rsc/hard-32k | 27 | 364067.76 ± 0.3% | not timed | not timed | 347289.15 ± 0.7% | 25.57 ± 4.1% | not timed | not timed | 365704.78 ± 0.8% | | 1.00 | 1.05 | 14235.91 |
| imported/rsc/hard-1mb | 51 | 7217468.12 ± 7.8% | not timed | not timed | 6799837.56 ± 0.3% | 25.72 ± 0.2% | not timed | not timed | 7234370.97 ± 0.9% | | 1.00 | 1.06 | 280631.11 |
| imported/rsc/reallyhard0-32 | 58 | 248.02 ± 0.3% | not timed | not timed | 216.34 ± 16.8% | 39.83 ± 7.0% | not timed | not timed | 245.82 ± 2.3% | | 1.01 | 1.15 | 6.23 |
| imported/rsc/reallyhard0-1k | 27 | 516.77 ± 0.3% | not timed | not timed | 510.82 ± 0.4% | 33.38 ± 1.7% | not timed | not timed | 516.95 ± 1.9% | | 1.00 | 1.01 | 15.48 |
| imported/rsc/reallyhard0-32k | 27 | 532.65 ± 1.0% | not timed | not timed | 529.62 ± 1.3% | 25.52 ± 0.5% | not timed | not timed | 532.97 ± 0.9% | | 1.00 | 1.01 | 20.87 |
| imported/rsc/reallyhard0-1mb | 51 | 532.86 ± 0.5% | not timed | not timed | 531.37 ± 0.4% | 25.64 ± 0.2% | not timed | not timed | 533.49 ± 9.5% | | 1.00 | 1.00 | 20.78 |
| imported/rsc/reallyreallyhard0-32 | 47 | 279.36 ± 6.7% | not timed | not timed | 184.10 ± 2.5% | 49.68 ± 13.1% | not timed | not timed | 281.32 ± 2.3% | | 0.99 | 1.52 | 5.62 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6231.19 ± 2.0% | not timed | not timed | 6419.39 ± 1.0% | 28.20 ± 0.2% | not timed | not timed | 6376.45 ± 0.7% | | 0.98 | 0.97 | 220.94 |
| imported/rsc/reallyreallyhard0-32k | 16 | 44998.99 ± 0.2% | not timed | not timed | 32467.93 ± 1.5% | 20.96 ± 15.3% | not timed | not timed | 45053.13 ± 9.8% | | 1.00 | 1.39 | 2146.63 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 53381.36 ± 1.3% | not timed | not timed | 39361.94 ± 0.3% | 20.88 ± 3.5% | not timed | not timed | 53413.03 ± 16.1% | | 1.00 | 1.36 | 2556.49 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 272.72 ± 13.4% | not timed | not timed | 189.91 ± 3.9% | 50.23 ± 18.6% | not timed | not timed | 272.47 ± 15.3% | | 1.00 | 1.44 | 5.43 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5184.88 ± 0.5% | not timed | not timed | 6584.50 ± 2.2% | 28.24 ± 0.2% | not timed | not timed | 5190.31 ± 1.4% | | 1.00 | 0.79 | 183.62 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 42207.16 ± 2.1% | not timed | not timed | 32473.03 ± 14.0% | 21.01 ± 3.5% | not timed | not timed | 42162.83 ± 15.4% | | 1.00 | 1.30 | 2009.24 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 53382.16 ± 3.1% | not timed | not timed | 39512.63 ± 27.7% | 20.90 ± 0.6% | not timed | not timed | 53724.80 ± 1.5% | | 0.99 | 1.35 | 2554.58 |
| imported/sherlock/name-sherlock | 776 | 36580.29 ± 2.8% | not timed | not timed | 31528.13 ± 4.1% | 9483.53 ± 24.7% | not timed | not timed | 36755.26 ± 1.3% | | 1.00 | 1.16 | 3.86 |
| imported/sherlock/name-holmes | 2766 | 21089.24 ± 1.6% | not timed | not timed | 18476.04 ± 1.5% | 3051.91 ± 12.4% | not timed | not timed | 21316.28 ± 1.9% | | 0.99 | 1.14 | 6.91 |
| imported/sherlock/name-sherlock-holmes | 1365 | 37341.56 ± 2.0% | not timed | not timed | 31755.84 ± 2.3% | 7536.00 ± 26.6% | not timed | not timed | 37184.25 ± 3.6% | | 1.00 | 1.18 | 4.96 |
| imported/sherlock/name-sherlock-casei | 816 | 34620.66 ± 0.5% | not timed | not timed | 9376.18 ± 0.3% | 24.06 ± 0.4% | not timed | not timed | 34846.00 ± 0.8% | | 0.99 | 3.69 | 1438.93 |
| imported/sherlock/name-holmes-casei | 2802 | 18170.73 ± 0.5% | not timed | not timed | 5846.22 ± 12.0% | 35.35 ± 21.4% | not timed | not timed | 18213.26 ± 0.6% | | 1.00 | 3.11 | 514.05 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 29415.59 ± 10.9% | not timed | not timed | 8977.82 ± 6.8% | 24.04 ± 25.7% | not timed | not timed | 29499.80 ± 1.0% | | 1.00 | 3.28 | 1223.85 |
| imported/sherlock/name-whitespace | 1461 | 21546.01 ± 3.2% | not timed | not timed | 22384.42 ± 2.5% | 5868.18 ± 22.0% | not timed | not timed | 21361.90 ± 1.2% | | 1.01 | 0.96 | 3.67 |
| imported/sherlock/name-alt1 | 1142 | 20645.47 ± 0.6% | not timed | not timed | 22754.80 ± 26.5% | 3745.33 ± 21.5% | not timed | not timed | 20658.50 ± 2.5% | | 1.00 | 0.91 | 5.51 |
| imported/sherlock/name-alt2 | 3542 | 12161.28 ± 8.9% | not timed | not timed | 7750.69 ± 0.5% | 27.10 ± 1.4% | not timed | not timed | 12184.20 ± 1.7% | | 1.00 | 1.57 | 448.71 |
| imported/sherlock/name-alt3 | 4507 | 8457.54 ± 6.8% | not timed | not timed | 6938.29 ± 0.1% | 8.70 ± 32.9% | not timed | not timed | 8274.28 ± 1.4% | | 1.02 | 1.22 | 972.18 |
| imported/sherlock/name-alt3-casei | 4593 | 1586.22 ± 0.6% | not timed | not timed | 1082.96 ± 0.6% | 5.47 ± 2.0% | not timed | not timed | 1588.01 ± 1.3% | | 1.00 | 1.46 | 289.88 |
| imported/sherlock/name-alt4 | 3686 | 7105.35 ± 0.9% | not timed | not timed | 5609.04 ± 1.4% | 27.15 ± 0.3% | not timed | not timed | 7107.55 ± 0.2% | | 1.00 | 1.27 | 261.71 |
| imported/sherlock/name-alt4-casei | 4254 | 3132.40 ± 18.0% | not timed | not timed | 3149.89 ± 1.6% | 15.02 ± 0.6% | not timed | not timed | 3129.43 ± 4.7% | | 1.00 | 0.99 | 208.61 |
| imported/sherlock/name-alt5 | 4028 | 10437.88 ± 8.8% | not timed | not timed | 7358.26 ± 0.2% | 19.06 ± 1.6% | not timed | not timed | 10382.87 ± 15.5% | | 1.01 | 1.42 | 547.59 |
| imported/sherlock/name-alt5-casei | 4104 | 4789.94 ± 3.8% | not timed | not timed | 2387.52 ± 1.7% | 11.20 ± 2.5% | not timed | not timed | 4811.54 ± 1.6% | | 1.00 | 2.01 | 427.60 |
| imported/sherlock/no-match-uncommon | 0 | 52648.04 ± 2.7% | not timed | not timed | 48257.10 ± 6.3% | 44298.79 ± 2.1% | not timed | not timed | 52650.41 ± 11.2% | | 1.00 | 1.09 | 1.19 |
| imported/sherlock/no-match-common | 0 | 50389.89 ± 0.8% | not timed | not timed | 49344.72 ± 17.2% | 1572.81 ± 0.3% | not timed | not timed | 50441.52 ± 0.8% | | 1.00 | 1.02 | 32.04 |
| imported/sherlock/no-match-really-common | 0 | 39731.56 ± 1.4% | not timed | not timed | 30858.25 ± 2.0% | 1571.58 ± 0.5% | not timed | not timed | 39884.99 ± 2.5% | | 1.00 | 1.29 | 25.28 |
| imported/sherlock/the-lower | 21654 | 2430.94 ± 1.2% | not timed | not timed | 2190.29 ± 1.0% | 226.00 ± 16.8% | not timed | not timed | 2423.74 ± 3.4% | | 1.00 | 1.11 | 10.76 |
| imported/sherlock/the-upper | 2223 | 16852.59 ± 0.9% | not timed | not timed | 18095.47 ± 0.8% | 2450.86 ± 2.4% | not timed | not timed | 16899.71 ± 11.7% | | 1.00 | 0.93 | 6.88 |
| imported/sherlock/the-casei | 23961 | 2293.40 ± 11.4% | not timed | not timed | 1128.37 ± 0.1% | 32.34 ± 24.4% | not timed | not timed | 2295.51 ± 1.9% | | 1.00 | 2.03 | 70.92 |
| imported/sherlock/everything-greedy | 581881 | 245.26 ± 1.0% | not timed | not timed | 145.33 ± 29.3% | 24.05 ± 22.1% | not timed | not timed | 245.76 ± 16.2% | | 1.00 | 1.69 | 10.20 |
| imported/sherlock/everything-greedy-nl | 594933 | 447.53 ± 0.1% | not timed | not timed | 188.46 ± 5.5% | 27.14 ± 0.2% | not timed | not timed | 447.48 ± 0.4% | | 1.00 | 2.37 | 16.49 |
| imported/sherlock/letters | 447175 | 51.93 ± 0.8% | not timed | not timed | 29.92 ± 0.5% | 5.31 ± 44.4% | not timed | not timed | 52.15 ± 9.0% | | 1.00 | 1.74 | 9.78 |
| imported/sherlock/letters-upper | 14180 | 385.06 ± 17.0% | not timed | not timed | 323.95 ± 0.7% | 24.69 ± 26.1% | not timed | not timed | 385.88 ± 0.4% | | 1.00 | 1.19 | 15.60 |
| imported/sherlock/letters-lower | 432995 | 52.80 ± 0.5% | not timed | not timed | 30.69 ± 0.7% | 4.61 ± 30.8% | not timed | not timed | 53.11 ± 1.0% | | 0.99 | 1.72 | 11.45 |
| imported/sherlock/words | 447639 | 92.18 ± 0.6% | not timed | not timed | 72.65 ± 11.0% | 10.25 ± 40.5% | not timed | not timed | 91.43 ± 1.5% | | 1.01 | 1.27 | 9.00 |
| imported/sherlock/before-holmes | 4073 | 9553.82 ± 1.1% | not timed | not timed | 9774.77 ± 24.4% | 20.27 ± 0.3% | not timed | not timed | 9624.01 ± 1.7% | | 0.99 | 0.98 | 471.40 |
| imported/sherlock/before-after-holmes | 2593 | 9215.85 ± 2.0% | not timed | not timed | 10955.63 ± 1.6% | 20.32 ± 5.9% | not timed | not timed | 9184.93 ± 0.5% | | 1.00 | 0.84 | 453.44 |
| imported/sherlock/holmes-cochar-watson | 150 | 7361.65 ± 0.7% | not timed | not timed | 5942.21 ± 10.3% | 26.97 ± 9.9% | not timed | not timed | 7361.62 ± 0.3% | | 1.00 | 1.24 | 272.91 |
| imported/sherlock/holmes-coword-watson | 14309 | 1117.94 ± 17.6% | not timed | not timed | 1075.75 ± 2.0% | 5.88 ± 9.5% | not timed | not timed | 1120.06 ± 0.5% | | 1.00 | 1.04 | 190.07 |
| imported/sherlock/quotes | 14437 | 1264.92 ± 14.9% | not timed | not timed | 1540.22 ± 0.4% | 29.30 ± 0.3% | not timed | not timed | 1262.54 ± 0.4% | | 1.00 | 0.82 | 43.17 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 25659.36 ± 1.2% | not timed | not timed | 24814.62 ± 0.5% | 31.75 ± 0.3% | not timed | not timed | 25645.85 ± 1.2% | | 1.00 | 1.03 | 808.19 |
| imported/sherlock/word-ending-n | 35297 | 407.60 ± 0.9% | not timed | not timed | 349.89 ± 0.2% | 20.35 ± 25.2% | not timed | not timed | 404.48 ± 0.0% | | 1.01 | 1.16 | 20.03 |
| imported/sherlock/repeated-class-negation | 2130 | 10796.92 ± 1.3% | not timed | not timed | 11840.68 ± 1.4% | 9.77 ± 2.7% | not timed | not timed | 10842.25 ± 1.6% | | 1.00 | 0.91 | 1105.00 |
| imported/sherlock/ing-suffix | 20547 | 488.86 ± 0.3% | not timed | not timed | 446.54 ± 0.3% | 24.69 ± 0.8% | not timed | not timed | 474.63 ± 0.2% | | 1.03 | 1.09 | 19.80 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1320.26 ± 0.4% | not timed | not timed | 1930.77 ± 0.8% | 17.81 ± 15.2% | not timed | not timed | 1311.33 ± 22.1% | | 1.01 | 0.68 | 74.12 |
| opt/accelerate/whole-line | 239963 | 442.52 ± 19.7% | not timed | not timed | 345.47 ± 0.2% | 74.97 ± 17.2% | not timed | not timed | 371.29 ± 8.0% | | 1.19 | 1.28 | 5.90 |
| opt/accelerate/non-dna | 16745 | 384.27 ± 0.8% | not timed | not timed | 368.91 ± 1.7% | 23.58 ± 13.1% | not timed | not timed | 362.30 ± 0.6% | | 1.06 | 1.04 | 16.30 |
| opt/backtrack/words-english | 40536 | 98.47 ± 6.2% | not timed | not timed | 87.57 ± 5.6% | 16.32 ± 8.4% | not timed | not timed | 97.58 ± 22.1% | | 1.01 | 1.12 | 6.03 |
| opt/fixed-length/too-small-ascii | 0 | 963.27 ± 7.1% | not timed | not timed | 622.82 ± 11.1% | 99.80 ± 1.0% | not timed | not timed | 963.87 ± 0.1% | | 1.00 | 1.55 | 9.65 |
| opt/fixed-length/too-big-ascii | 0 | 8343.74 ± 0.2% | not timed | not timed | 4915.86 ± 0.2% | 114.28 ± 30.3% | not timed | not timed | 8350.30 ± 0.4% | | 1.00 | 1.70 | 73.01 |
| opt/fixed-length/go33484-1 | 0 | 1604715.60 ± 1.2% | not timed | not timed | 946657.77 ± 0.2% | 58750.30 ± 23.6% | not timed | not timed | 1603929.88 ± 0.3% | | 1.00 | 1.70 | 27.31 |
| opt/fixed-length/go33484-2 | 0 | 1603702.33 ± 11.1% | not timed | not timed | 944521.17 ± 16.7% | 23032.24 ± 1.3% | not timed | not timed | 1606289.76 ± 0.2% | | 1.00 | 1.70 | 69.63 |
| opt/fixed-length/go33484-3 | 0 | 160334.39 ± 1.3% | not timed | not timed | 94478.36 ± 25.2% | 743.32 ± 0.2% | not timed | not timed | 160321.90 ± 0.8% | | 1.00 | 1.70 | 215.70 |
| opt/literal-alt/one-pattern | 1 | 504.49 ± 2.3% | not timed | not timed | 484.46 ± 0.2% | 0.31 ± 1.2% | not timed | not timed | 508.75 ± 2.6% | | 0.99 | 1.04 | 1622.05 |
| opt/onepass/fn-predicate | 916 | 315.54 ± 2.1% | not timed | not timed | 326.37 ± 1.6% | 177.65 ± 37.0% | not timed | not timed | 315.81 ± 0.7% | | 1.00 | 0.97 | 1.78 |
| opt/onepass/first-three-words-english | 35128 | 126.61 ± 29.0% | not timed | not timed | 192.95 ± 0.9% | 64.19 ± 17.0% | not timed | not timed | 126.84 ± 3.2% | | 1.00 | 0.66 | 1.97 |
| opt/prefilter/literal-english | 1 | 50338.31 ± 4.6% | not timed | not timed | 39302.06 ± 1.2% | 19093.80 ± 2.7% | not timed | not timed | 50747.59 ± 1.6% | | 0.99 | 1.28 | 2.64 |
| opt/prefilter/literal-casei-english | 1 | 35927.39 ± 1.4% | not timed | not timed | 11858.29 ± 0.6% | 23.97 ± 0.6% | not timed | not timed | 35898.56 ± 1.2% | | 1.00 | 3.03 | 1498.61 |
| opt/prefilter/literal-russian | 1 | 53336.39 ± 15.8% | not timed | not timed | 39477.88 ± 5.0% | 1581.44 ± 0.5% | not timed | not timed | 53709.74 ± 2.0% | | 0.99 | 1.35 | 33.73 |
| opt/prefilter/literal-casei-russian | 1 | 21703.38 ± 0.6% | not timed | not timed | 8250.28 ± 0.3% | 30.41 ± 34.0% | not timed | not timed | 21678.76 ± 0.5% | | 1.00 | 2.63 | 713.77 |
| opt/prefilter/rust-functions | 948 | 11698.50 ± 1.3% | not timed | not timed | 10351.75 ± 33.1% | 1556.86 ± 0.9% | not timed | not timed | 11712.23 ± 0.8% | | 1.00 | 1.13 | 7.51 |
| opt/reverse-anchored/word-end | 1 | 28129958.77 ± 3.0% | not timed | not timed | 21538448.13 ± 2.0% | 40.85 ± 2.6% | not timed | not timed | 28146481.06 ± 1.9% | | 1.00 | 1.31 | 688562.02 |
| opt/reverse-inner/holmes | 2593 | 9263.72 ± 0.5% | not timed | not timed | 11055.19 ± 3.1% | 20.24 ± 15.2% | not timed | not timed | 9235.18 ± 0.7% | | 1.00 | 0.84 | 457.70 |
| opt/reverse-inner/email | 47 | 61032.49 ± 12.2% | not timed | not timed | 72037.69 ± 1.9% | 27.77 ± 0.3% | not timed | not timed | 61411.03 ± 7.4% | | 0.99 | 0.85 | 2198.02 |
| opt/reverse-inner/factored-prefix | 3542 | 524.12 ± 1.8% | not timed | not timed | 514.96 ± 0.3% | 11.08 ± 0.2% | not timed | not timed | 522.17 ± 0.2% | | 1.00 | 1.02 | 47.29 |
| opt/reverse-inner/no-quadratic-backward | 0 | 18582.31 ± 2.2% | not timed | not timed | 531.12 ± 0.5% | 64.33 ± 1.4% | not timed | not timed | 18634.20 ± 0.1% | | 1.00 | 34.99 | 288.87 |
| opt/reverse-inner/no-quadratic-forward | 0 | 619.94 ± 4.7% | not timed | not timed | 246.41 ± 0.2% | 21.05 ± 1.2% | not timed | not timed | 622.27 ± 4.9% | | 1.00 | 2.52 | 29.45 |
| opt/reverse-suffix/holmes | 4073 | 9637.57 ± 1.6% | not timed | not timed | 9839.20 ± 0.4% | 20.11 ± 15.9% | not timed | not timed | 9611.71 ± 1.0% | | 1.00 | 0.98 | 479.32 |
| opt/reverse-suffix/no-quadratic | 0 | 18584.55 ± 8.3% | not timed | not timed | 532.26 ± 0.4% | 64.41 ± 0.5% | not timed | not timed | 18636.86 ± 0.8% | | 1.00 | 34.92 | 288.52 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 143.29 ± 2.5% | not timed | not timed | 137.05 ± 0.2% | 11.48 ± 27.7% | not timed | not timed | 144.03 ± 36.7% | | 0.99 | 1.05 | 12.48 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 143.87 ± 2.2% | not timed | not timed | 136.40 ± 32.9% | 12.62 ± 25.3% | not timed | not timed | 144.18 ± 2.5% | | 1.00 | 1.05 | 11.40 |
| reported/i1095-word-repetition/unicode-search | 512 | 143.29 ± 76.8% | not timed | not timed | 0.40 ± 4.6% | 92.87 ± 47.8% | not timed | not timed | 143.57 ± 81.8% | | 1.00 | 358.96 | 1.54 |
| reported/i1095-word-repetition/ascii-search | 256 | 267.59 ± 0.3% | not timed | not timed | 242.70 ± 3.1% | 80.90 ± 0.1% | not timed | not timed | 268.89 ± 0.3% | | 1.00 | 1.10 | 3.31 |
| reported/i13-subset-regex/original-ascii | 4094 | 9456.85 ± 1.6% | not timed | not timed | 3155.20 ± 2.4% | 9.62 ± 1.3% | not timed | not timed | 9474.43 ± 0.6% | | 1.00 | 3.00 | 982.55 |
| reported/i13-subset-regex/original-unicode | 4094 | 9445.06 ± 19.0% | not timed | not timed | 171.46 ± 1.7% | 9.66 ± 1.3% | not timed | not timed | 9436.66 ± 0.5% | | 1.00 | 55.09 | 977.41 |
| reported/i13-subset-regex/big-ascii | 1955 | 8945.14 ± 0.3% | not timed | not timed | 42.80 ± 4.7% | 8.18 ± 1.2% | not timed | not timed | 8916.62 ± 3.0% | | 1.00 | 209.01 | 1093.10 |
| reported/i13-subset-regex/big-unicode | 1955 | 8858.14 ± 1.3% | not timed | not timed | 7.80 ± 55.5% | 8.29 ± 1.3% | not timed | not timed | 8894.48 ± 3.1% | | 1.00 | 1135.61 | 1069.16 |
| reported/i13-subset-regex/huge-ascii | 55 | 8353.75 ± 1.0% | not timed | not timed | 7.27 ± 0.6% | 7.33 ± 0.7% | not timed | not timed | 8333.65 ± 2.7% | | 1.00 | 1149.47 | 1140.15 |
| reported/i13-subset-regex/huge-unicode | 55 | 8111.58 ± 3.2% | not timed | not timed | 6.94 ± 0.4% | 7.31 ± 1.6% | not timed | not timed | 8228.14 ± 3.3% | | 0.99 | 1169.46 | 1109.91 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.30 ± 0.9% | not timed | not timed | 7.24 ± 0.2% | 7.30 ± 1.9% | not timed | not timed | 5.51 ± 0.9% | | 0.96 | 0.73 | 0.73 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.48 ± 1.7% | not timed | not timed | 7.11 ± 0.8% | 7.30 ± 1.4% | not timed | not timed | 5.50 ± 1.0% | | 1.00 | 0.77 | 0.75 |
| reported/i787-keywords/ascii | 5674 | 417.78 ± 9.2% | not timed | not timed | 123.29 ± 3.1% | 5.42 ± 0.3% | not timed | not timed | 418.72 ± 0.4% | | 1.00 | 3.39 | 77.04 |
| reported/i787-keywords/opt-ascii | 5674 | 418.64 ± 8.7% | not timed | not timed | 213.38 ± 1.8% | 9.19 ± 0.2% | not timed | not timed | 418.25 ± 0.3% | | 1.00 | 1.96 | 45.55 |
| slow/quadratic-regex-1x | 100 | 6.19 ± 2.6% | not timed | not timed | 4.59 ± 0.2% | 0.04 ± 0.5% | not timed | not timed | 6.16 ± 3.7% | | 1.00 | 1.35 | 146.58 |
| slow/quadratic-regex-2x | 199 | 2.95 ± 10.0% | not timed | not timed | 2.48 ± 0.1% | 0.01 ± 0.7% | not timed | not timed | 2.94 ± 3.3% | | 1.00 | 1.19 | 273.09 |
| slow/quadratic-haystack-1x | 100 | 22.51 ± 9.2% | not timed | not timed | 9.14 ± 0.7% | 0.83 ± 14.4% | not timed | not timed | 22.56 ± 0.8% | | 1.00 | 2.46 | 27.22 |
| slow/quadratic-haystack-2x | 200 | 20.27 ± 2.4% | not timed | not timed | 4.88 ± 1.3% | 0.44 ± 269.0% | not timed | not timed | 19.90 ± 3.0% | | 1.02 | 4.15 | 46.14 |
| unicode/codepoints/any-one | 1112064 | 260.65 ± 2.3% | not timed | not timed | 184.87 ± 0.7% | 15.97 ± 18.2% | not timed | not timed | 261.17 ± 6.5% | | 1.00 | 1.41 | 16.32 |
| unicode/codepoints/any-all | 4382592 | 249.34 ± 1.4% | not timed | not timed | 235.88 ± 0.2% | 98.93 ± 0.2% | not timed | not timed | 250.91 ± 0.7% | | 0.99 | 1.06 | 2.52 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 6.30 ± 0.4% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 534.47 ± 0.2% | not timed | not timed | 531.66 ± 0.6% | 120.31 ± 1.3% | not timed | not timed | 533.87 ± 0.3% | | 1.00 | 1.01 | 4.44 |
| unicode/overlapping-words/ascii | 6156 | 30.26 ± 2.9% | not timed | not timed | 32.29 ± 0.2% | 3.48 ± 3.3% | not timed | not timed | 30.10 ± 0.8% | | 1.01 | 0.94 | 8.68 |
| unicode/overlapping-words/english | 6156 | 15.05 ± 1.3% | not timed | not timed | 2.92 ± 0.5% | 2.15 ± 24.1% | not timed | not timed | 14.02 ± 4.8% | | 1.07 | 5.15 | 6.99 |
| unicode/overlapping-words/russian | 5710 | 7.64 ± 0.5% | not timed | not timed | 2.88 ± 0.3% | 5.17 ± 3.5% | not timed | not timed | 7.21 ± 17.2% | | 1.06 | 2.65 | 1.48 |
| unicode/word/boundary-any-english | 450561 | 106.78 ± 26.1% | not timed | not timed | 73.99 ± 8.2% | 10.62 ± 18.3% | not timed | not timed | 109.67 ± 34.7% | | 0.97 | 1.44 | 10.05 |
| unicode/word/boundary-long-english | 3466 | 535.50 ± 1.8% | not timed | not timed | 523.28 ± 0.1% | 26.75 ± 1.4% | not timed | not timed | 535.24 ± 0.3% | | 1.00 | 1.02 | 20.02 |
| unicode/word/around-holmes-english | 27 | 42162.35 ± 2.8% | not timed | not timed | 37859.85 ± 1.1% | 18.29 ± 19.8% | not timed | not timed | 42144.25 ± 4.6% | | 1.00 | 1.11 | 2305.31 |
| wild/bibleref/long | 874 | 495.08 ± 0.4% | not timed | not timed | 501.24 ± 0.4% | 6.48 ± 0.6% | not timed | not timed | 494.74 ± 0.4% | | 1.00 | 0.99 | 76.37 |
| wild/bibleref/short | 30 | 18.96 ± 8.7% | not timed | not timed | 27.10 ± 9.6% | 12.03 ± 24.6% | not timed | not timed | 19.78 ± 1.7% | | 0.96 | 0.70 | 1.58 |
| wild/bibleref/line | 874 | 392.07 ± 0.9% | not timed | not timed | 220.99 ± 0.3% | 7.73 ± 1.5% | not timed | not timed | 396.40 ± 13.2% | | 0.99 | 1.77 | 50.74 |
| wild/caddy/caddy | 6 | 355.29 ± 1.2% | not timed | not timed | 247.98 ± 0.4% | 61.15 ± 12.9% | not timed | not timed | 356.35 ± 1.0% | | 1.00 | 1.43 | 5.81 |
| wild/dot-star-capture/rust-src-tools | 6 | 1274.00 ± 1.3% | not timed | not timed | 353.99 ± 0.4% | 11.40 ± 1.7% | not timed | not timed | 1275.63 ± 0.4% | | 1.00 | 3.60 | 111.79 |
| wild/ruff/noqa | 84 | 437.30 ± 0.4% | not timed | not timed | 439.72 ± 0.6% | 16.28 ± 2.4% | not timed | not timed | 437.36 ± 0.8% | | 1.00 | 0.99 | 26.86 |
| wild/ruff/unnecessary-coding-comment | 16 | 932.52 ± 3.9% | not timed | not timed | 602.32 ± 0.4% | 112.85 ± 16.8% | not timed | not timed | 934.44 ± 0.5% | | 1.00 | 1.55 | 8.26 |
| wild/ruff/string-quote-prefix | 2972 | 1313.31 ± 3.9% | not timed | not timed | 466.50 ± 0.8% | 307.27 ± 33.9% | not timed | not timed | 1319.92 ± 0.5% | | 0.99 | 2.82 | 4.27 |
| wild/ruff/space-around-operator | 1224378 | 192.75 ± 1.6% | not timed | not timed | 167.74 ± 6.4% | 15.29 ± 2.2% | not timed | not timed | 193.32 ± 6.7% | | 1.00 | 1.15 | 12.61 |
| wild/ruff/shebang | 282 | 924.46 ± 0.2% | not timed | not timed | 326.73 ± 15.2% | 94.68 ± 10.4% | not timed | not timed | 925.08 ± 0.6% | | 1.00 | 2.83 | 9.76 |
| wild/rustsec-cargo-audit/original-unix | 471 | 17841.18 ± 1.5% | not timed | not timed | 19775.92 ± 0.8% | 6353.47 ± 0.4% | not timed | not timed | 17271.17 ± 1.4% | | 1.03 | 0.90 | 2.81 |
| wild/rustsec-cargo-audit/original-windows | 462 | 16377.02 ± 7.6% | not timed | not timed | 18078.76 ± 1.3% | 5996.24 ± 4.4% | not timed | not timed | 16340.89 ± 1.7% | | 1.00 | 0.91 | 2.73 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 16797.42 ± 2.1% | not timed | not timed | 19354.69 ± 4.9% | 6079.85 ± 1.7% | not timed | not timed | 16849.62 ± 0.8% | | 1.00 | 0.87 | 2.76 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 14698.97 ± 2.2% | not timed | not timed | 19275.82 ± 27.3% | 6241.00 ± 37.1% | not timed | not timed | 14404.92 ± 1.2% | | 1.02 | 0.76 | 2.36 |
| wild/url/search | 234965 | 391.39 ± 1.7% | not timed | not timed | 49.83 ± 0.2% | 1.91 ± 1.4% | not timed | not timed | 399.11 ± 0.7% | | 0.98 | 7.85 | 204.59 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 26.8% | not timed | not timed | 0.01 ± 2.8% | 0.01 ± 18.1% | not timed | not timed | 0.02 ± 1.2% | | 1.00 | 2.46 | 4.01 |
| dictionary/compile/english-15 | 1 | 0.28 ± 20.5% | not timed | not timed | 0.08 ± 2.6% | 0.09 ± 7.9% | not timed | not timed | 0.28 ± 4.6% | | 1.00 | 3.67 | 3.00 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.18 ± 6.0% | not timed | not timed | 0.02 ± 9.9% | 28.77 ± 16.3% | not timed | not timed | 0.18 ± 12.8% | | 1.00 | 9.22 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 35.97 ± 14.0% | not timed | not timed | 13.16 ± 5.1% | 50.32 ± 16.9% | not timed | not timed | 36.51 ± 4.0% | | 0.99 | 2.73 | 0.71 |
| reported/i787-keywords/compile | 1 | 28.71 ± 14.3% | not timed | not timed | 1.98 ± 1.0% | 14.95 ± 29.7% | not timed | not timed | 29.08 ± 5.7% | | 0.99 | 14.47 | 1.92 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 340.74 ± 42.1% | not timed | not timed | 111.09 ± 0.5% | 478.31 ± 3.7% | not timed | not timed | 341.28 ± 5.8% | | 1.00 | 3.07 | 0.71 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 42.21 ± 1.8% | not timed | not timed | 4.21 ± 9.6% | 38.51 ± 100.1% | not timed | not timed | 42.61 ± 10.2% | | 0.99 | 10.02 | 1.10 |
| unicode/compile/one-letter | 53 | 5.41 ± 1.6% | not timed | not timed | 4.53 ± 0.7% | 55.02 ± 4.1% | not timed | not timed | 5.47 ± 20.4% | | 0.99 | 1.20 | 0.0984 |
| unicode/compile/fifty-letters | 1 | 0.84 ± 3.2% | not timed | not timed | 0.10 ± 0.7% | 55.90 ± 14.0% | not timed | not timed | 0.85 ± 3.6% | | 0.98 | 7.99 | 0.0150 |
| unicode/compile/fifty-letters-ascii | 1 | 162.15 ± 12.3% | not timed | not timed | 54.96 ± 0.6% | 163.00 ± 25.1% | not timed | not timed | 173.35 ± 26.5% | | 0.94 | 2.95 | 0.99 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 362.40 ± 3.0% | not timed | not timed | 37.48 ± 1.0% | 596.34 ± 28.5% | not timed | not timed | 365.33 ± 5.2% | | 0.99 | 9.67 | 0.61 |
| unicode/compile/match-every-line-ascii | 4 | 606.36 ± 1.4% | not timed | not timed | 126.05 ± 1.0% | 578.36 ± 12.0% | not timed | not timed | 607.07 ± 4.6% | | 1.00 | 4.81 | 1.05 |
| unicode/compile/negated-class-matches-codepoint | 1 | 310.71 ± 5.9% | not timed | not timed | 41.88 ± 38.6% | 1084.00 ± 23.2% | not timed | not timed | 312.87 ± 11.5% | | 0.99 | 7.42 | 0.29 |
| wild/bibleref/compile | 3 | 4.67 ± 20.3% | not timed | not timed | 1.96 ± 22.3% | 27.26 ± 16.7% | not timed | not timed | 4.88 ± 5.1% | | 0.96 | 2.39 | 0.17 |
| wild/url/compile | 1 | 0.50 ± 10.6% | not timed | not timed | 0.17 ± 0.6% | 0.35 ± 31.7% | not timed | not timed | 0.50 ± 14.3% | | 1.00 | 3.04 | 1.46 |

