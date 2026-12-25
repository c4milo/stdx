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
| literal: a word | 217 | 36997.81 ± 2.7% | 9477.06 ± 0.5% | 28.37 ± 1.4% | 30702.88 ± 3.8% | 8925.31 ± 9.8% | 10.85 ± 0.2% | 75.80 ± 2.4% | 37717.05 ± 2.3% | 3.90 | 0.98 | 1.21 | 4.15 |
| literal: a word that is not there | 0 | 52962.24 ± 5.2% | 8453.63 ± 3.1% | 28.40 ± 2.7% | 39650.32 ± 3.6% | 29727.72 ± 2.3% | 10.80 ± 1.3% | 72.22 ± 1.2% | 53422.91 ± 3.3% | 6.27 | 0.99 | 1.34 | 1.78 |
| literal: one of four words | 661 | 11855.78 ± 1.1% | 1387.10 ± 0.2% | 13.19 ± 0.4% | 9141.03 ± 4.4% | 19.30 ± 1.8% | 4.04 ± 0.5% | 6.03 ± 0.6% | 11788.19 ± 0.8% | 8.55 | 1.01 | 1.30 | 614.28 |
| literal: a word in any case | 217 | 32824.51 ± 2.0% | 1474.14 ± 0.4% | 20.21 ± 0.9% | 9210.01 ± 0.5% | 37.28 ± 0.6% | refused | differs | 32968.42 ± 1.6% | 22.27 | 1.00 | 3.56 | 880.55 |
| literal: an href attribute | 33 | 30070.02 ± 4.1% | 539.87 ± 0.1% | 25.77 ± 0.4% | 27488.53 ± 0.8% | 2064.40 ± 5.3% | 8.33 ± 0.3% | 63.44 ± 13.7% | 30453.66 ± 1.9% | 55.70 | 0.99 | 1.09 | 14.57 |
| literal: a word, second text | 123 | 38218.14 ± 4.8% | 3767.23 ± 1.9% | 28.17 ± 6.2% | 31709.16 ± 7.4% | 7187.11 ± 6.8% | 11.92 ± 0.3% | 65.16 ± 1.9% | 38212.59 ± 3.4% | 10.14 | 1.00 | 1.21 | 5.32 |
| class: two capitalized words | 1331 | 955.33 ± 0.7% | 528.39 ± 0.1% | 25.81 ± 0.9% | 503.55 ± 0.6% | 34.34 ± 5.6% | 9.40 ± 0.2% | 57.16 ± 1.5% | 952.31 ± 0.3% | 1.81 | 1.00 | 1.90 | 27.82 |
| class: a word that ends in ing | 3399 | 505.24 ± 0.2% | 504.73 ± 0.4% | 17.79 ± 0.9% | 473.10 ± 0.4% | 25.73 ± 5.8% | 5.39 ± 0.4% | 16.54 ± 0.5% | 505.41 ± 0.2% | 1.00 | 1.00 | 1.07 | 19.64 |
| class: a word in capitals | 2332 | 1317.22 ± 0.3% | 535.04 ± 0.5% | 27.76 ± 0.9% | 497.40 ± 0.6% | 36.14 ± 10.3% | 10.40 ± 0.5% | 77.75 ± 0.4% | 1317.81 ± 0.3% | 2.46 | 1.00 | 2.65 | 36.45 |
| class: a number | 8288 | 2256.80 ± 0.3% | 724.71 ± 0.1% | 27.43 ± 0.6% | 1489.25 ± 0.2% | 36.60 ± 11.0% | 0.34 ± 0.3% | 55.58 ± 0.2% | 2253.73 ± 0.7% | 3.11 | 1.00 | 1.52 | 61.67 |
| class: two capitalized words, second text | 5359 | 447.31 ± 0.1% | 449.70 ± 0.2% | 23.65 ± 1.7% | 417.47 ± 0.8% | 30.32 ± 0.7% | 10.55 ± 0.3% | 52.50 ± 0.3% | 446.63 ± 0.1% | 0.99 | 1.00 | 1.07 | 14.75 |
| other: a word between two words | 6104 | 723.89 ± 0.8% | 522.05 ± 2.2% | 23.39 ± 2.7% | 689.24 ± 2.1% | 99.33 ± 4.6% | 7.31 ± 1.3% | 57.82 ± 1.1% | 723.26 ± 12.8% | 1.39 | 1.00 | 1.05 | 7.29 |
| other: a number before a unit, second text | 1481 | 7532.88 ± 0.3% | 970.83 ± 0.1% | 26.47 ± 0.3% | 6340.56 ± 4.4% | 35.23 ± 13.7% | 10.97 ± 1.1% | 56.47 ± 0.5% | 7486.25 ± 1.7% | 7.76 | 1.01 | 1.19 | 213.83 |
| other: a heading's start tag | 110 | 18732.76 ± 4.2% | 653.42 ± 1.7% | 27.42 ± 8.7% | 2008.36 ± 0.4% | 1483.08 ± 15.4% | 10.15 ± 0.8% | 74.28 ± 1.8% | 18550.45 ± 0.5% | 28.67 | 1.01 | 9.33 | 12.63 |
| other: a whole word | 217 | 23576.68 ± 0.8% | 532.58 ± 0.0% | 26.42 ± 1.9% | 22411.41 ± 3.4% | 41.34 ± 0.3% | 9.55 ± 0.4% | 46.70 ± 0.9% | 23643.63 ± 1.8% | 44.27 | 1.00 | 1.05 | 570.37 |
| other: a line's first word, second text | 3716 | 2244.72 ± 0.6% | 521.50 ± 0.1% | 29.45 ± 1.4% | 1696.48 ± 0.7% | 53.26 ± 2.6% | refused | refused | 2247.08 ± 0.3% | 4.30 | 1.00 | 1.32 | 42.15 |
| other: fourteen octets before an x | 87 | 24601.39 ± 1.5% | 236.00 ± 2.5% | 7.07 ± 0.5% | 3112.17 ± 0.4% | 8.99 ± 0.8% | differs | 14.71 ± 2.6% | 24377.34 ± 5.9% | 104.24 | 1.01 | 7.90 | 2735.94 |
| other: a Greek word | 21815 | 444.03 ± 5.2% | 351.21 ± 0.2% | 36.19 ± 12.8% | 265.32 ± 0.4% | 44.14 ± 6.6% | differs | refused | 443.99 ± 0.4% | 1.26 | 1.00 | 1.67 | 10.06 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 26.85 ± 0.3% | 26.80 ± 1.2% | 0.88 ± 1.5% | 16.81 ± 1.0% | 2.33 ± 0.5% | differs | 3.61 ± 0.2% | 26.82 ± 0.9% | 1.00 | 1.00 | 1.60 | 11.51 |
| a UUID | 32895 | 23.10 ± 0.8% | 23.42 ± 0.3% | 0.68 ± 3.1% | 12.88 ± 0.3% | 2.51 ± 1.3% | 0.45 ± 0.3% | 3.04 ± 2.1% | 23.39 ± 0.1% | 0.99 | 0.99 | 1.79 | 9.20 |
| an IPv4 address | 33176 | 34.40 ± 0.5% | 34.73 ± 2.7% | 1.86 ± 3.1% | 24.05 ± 0.3% | 5.79 ± 2.0% | differs | 3.43 ± 1.0% | 34.60 ± 8.9% | 0.99 | 0.99 | 1.43 | 5.95 |
| a date and time | 32954 | 31.83 ± 0.1% | 31.77 ± 2.4% | 1.38 ± 1.7% | 17.99 ± 0.2% | 6.69 ± 1.5% | 0.57 ± 1.1% | 5.94 ± 1.3% | 31.79 ± 0.5% | 1.00 | 1.00 | 1.77 | 4.76 |
| a field path | 32606 | 29.30 ± 0.3% | 29.25 ± 0.2% | 0.97 ± 1.3% | 19.38 ± 0.3% | 2.94 ± 0.3% | differs | 2.44 ± 1.8% | 29.28 ± 0.2% | 1.00 | 1.00 | 1.51 | 9.96 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 8.63 ± 3.3% | 8.62 ± 6.0% | 8.53 ± 13.2% | 10.70 ± 24.2% | 4.70 ± 1.3% | 0.65 ± 0.2% | none | 8.71 ± 3.9% | 1.00 | 0.99 | 0.81 | 1.84 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 214.25 ± 3.5% | 214.45 ± 0.4% | 248.76 ± 1.4% | 78.61 ± 7.5% | 186.12 ± 3.7% | 574.21 ± 5.4% | 3530.57 ± 1.8% | 214.17 ± 1.1% | 1.00 | 1.00 | 2.73 | 1.15 |
| a UUID | 62 | 146.14 ± 2.1% | 146.70 ± 0.4% | 162.97 ± 0.8% | 46.31 ± 1.3% | 90.40 ± 27.4% | 216.16 ± 2.0% | 3916.82 ± 0.3% | 146.57 ± 0.2% | 1.00 | 1.00 | 3.16 | 1.62 |
| an IPv4 address | 29 | 379.41 ± 1.2% | 380.58 ± 0.5% | 507.92 ± 1.7% | 69.96 ± 0.8% | 115.28 ± 24.5% | 350.40 ± 5.3% | 6633.06 ± 11.8% | 380.53 ± 2.3% | 1.00 | 1.00 | 5.42 | 3.29 |
| a date and time | 56 | 275.82 ± 2.5% | 276.12 ± 0.3% | 332.67 ± 0.8% | 68.68 ± 9.7% | 122.88 ± 1.1% | 379.51 ± 0.8% | 3865.94 ± 22.0% | 276.38 ± 0.5% | 1.00 | 1.00 | 4.02 | 2.24 |
| a field path | 39 | 222.05 ± 0.1% | 222.39 ± 0.3% | 260.13 ± 0.5% | 74.18 ± 17.6% | 173.85 ± 3.3% | 595.61 ± 0.7% | 4440.77 ± 1.6% | 222.30 ± 0.4% | 1.00 | 1.00 | 2.99 | 1.28 |
| literal: a word | 7 | 566.22 ± 2.2% | 622.53 ± 0.5% | 1035.88 ± 1.8% | 478.72 ± 3.3% | 567.76 ± 5.3% | 1296.35 ± 3.6% | 24467.37 ± 0.4% | 567.10 ± 2.0% | 0.91 | 1.00 | 1.18 | 1.00 |
| literal: a word that is not there | 8 | 541.18 ± 2.0% | 595.81 ± 2.6% | 944.70 ± 6.0% | 429.02 ± 15.3% | 535.04 ± 6.8% | 1230.05 ± 4.8% | 23271.60 ± 2.5% | 541.38 ± 2.5% | 0.91 | 1.00 | 1.26 | 1.01 |
| literal: one of four words | 26 | 219.13 ± 6.9% | 352.84 ± 1.6% | 457.62 ± 0.8% | 41.76 ± 1.2% | 221.74 ± 1.9% | 484.72 ± 4.6% | 9455.61 ± 6.2% | 220.01 ± 1.0% | 0.62 | 1.00 | 5.25 | 0.99 |
| literal: a word in any case | 11 | 389.20 ± 22.1% | 417.06 ± 0.6% | 583.32 ± 0.4% | 14.73 ± 1.2% | 613.32 ± 1.4% | refused | 18076.13 ± 0.9% | 389.33 ± 2.4% | 0.93 | 1.00 | 26.41 | 0.63 |
| literal: an href attribute | 12 | 313.65 ± 0.4% | 328.45 ± 0.4% | 417.75 ± 9.0% | 36.66 ± 6.8% | 428.75 ± 18.0% | 1021.77 ± 2.9% | 16778.49 ± 0.9% | 313.48 ± 0.5% | 0.95 | 1.00 | 8.56 | 0.73 |
| literal: a word, second text | 10 | 495.22 ± 10.5% | 554.47 ± 0.3% | 860.80 ± 0.5% | 403.79 ± 1.7% | 475.30 ± 1.6% | 1046.11 ± 2.6% | 20508.78 ± 2.5% | 497.00 ± 17.4% | 0.89 | 1.00 | 1.23 | 1.04 |
| class: two capitalized words | 23 | 417.77 ± 0.4% | 439.29 ± 2.2% | 612.26 ± 2.8% | 94.41 ± 0.5% | 454.93 ± 2.8% | 947.35 ± 0.7% | 6063.41 ± 0.7% | 412.85 ± 3.1% | 0.95 | 1.01 | 4.43 | 0.92 |
| class: a word that ends in ing | 9 | 516.80 ± 0.4% | 594.35 ± 1.7% | 952.04 ± 1.0% | 115.66 ± 1.6% | 639.36 ± 4.2% | 1411.73 ± 1.5% | 14569.96 ± 1.1% | 517.67 ± 0.7% | 0.87 | 1.00 | 4.47 | 0.81 |
| class: a word in capitals | 16 | 476.76 ± 0.5% | 512.76 ± 0.5% | 763.96 ± 0.3% | 121.59 ± 2.4% | 660.08 ± 3.1% | 1286.22 ± 4.6% | 8097.28 ± 0.3% | 477.24 ± 0.3% | 0.93 | 1.00 | 3.92 | 0.72 |
| class: a number | 6 | 606.86 ± 1.1% | 664.30 ± 0.8% | 1150.30 ± 0.4% | 36.55 ± 1.1% | 1207.27 ± 1.9% | 2375.30 ± 0.7% | 19746.36 ± 1.5% | 607.38 ± 0.3% | 0.91 | 1.00 | 16.60 | 0.50 |
| class: two capitalized words, second text | 23 | 416.92 ± 0.7% | 437.42 ± 3.5% | 611.75 ± 3.0% | 94.06 ± 8.7% | 452.86 ± 1.1% | 982.67 ± 0.8% | 6065.37 ± 0.5% | 417.51 ± 9.6% | 0.95 | 1.00 | 4.43 | 0.92 |
| other: a word between two words | 13 | 487.46 ± 0.5% | 514.76 ± 0.6% | 761.41 ± 0.8% | 121.01 ± 1.2% | 428.89 ± 19.4% | 1064.79 ± 0.4% | 12361.53 ± 1.1% | 488.02 ± 16.8% | 0.95 | 1.00 | 4.03 | 1.14 |
| other: a number before a unit, second text | 15 | 383.08 ± 20.2% | 436.54 ± 9.1% | 608.41 ± 0.9% | 33.51 ± 0.3% | 548.70 ± 4.4% | 1168.53 ± 3.4% | 12504.38 ± 8.3% | 388.24 ± 0.7% | 0.88 | 0.99 | 11.43 | 0.70 |
| other: a heading's start tag | 13 | 323.07 ± 2.5% | 334.55 ± 0.3% | 429.28 ± 0.3% | 34.95 ± 18.9% | 523.08 ± 0.9% | 1106.27 ± 0.7% | 14879.80 ± 7.4% | 322.73 ± 9.5% | 0.97 | 1.00 | 9.24 | 0.62 |
| other: a whole word | 11 | 498.53 ± 2.8% | 537.51 ± 1.9% | 813.15 ± 0.3% | 109.07 ± 10.1% | 502.81 ± 3.7% | 1055.36 ± 0.8% | 19039.94 ± 4.1% | 498.90 ± 0.7% | 0.93 | 1.00 | 4.57 | 0.99 |
| other: a line's first word, second text | 17 | 482.06 ± 0.5% | 523.69 ± 1.3% | 786.06 ± 0.4% | 114.44 ± 0.3% | 595.19 ± 1.7% | refused | refused | 482.55 ± 0.2% | 0.92 | 1.00 | 4.21 | 0.81 |
| other: fourteen octets before an x | 16 | 82.34 ± 0.7% | 115.98 ± 0.2% | 129.64 ± 0.3% | 14.13 ± 0.6% | 399.49 ± 1.0% | 484.29 ± 1.6% | 11863.34 ± 0.1% | 82.51 ± 1.1% | 0.71 | 1.00 | 5.83 | 0.21 |
| other: a Greek word | 8 | 422.02 ± 0.4% | 578.14 ± 0.4% | 943.08 ± 0.4% | 46.08 ± 4.0% | 1181.61 ± 2.2% | 2189.61 ± 0.8% | refused | 422.08 ± 2.6% | 0.73 | 1.00 | 9.16 | 0.36 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 39603.40 ± 1.8% | not timed | not timed | 26822.58 ± 0.6% | 1853.66 ± 21.1% | not timed | not timed | 39641.98 ± 0.8% | | 1.00 | 1.48 | 21.36 |
| 01-literal/sherlock-casei-en | 522 | 36367.24 ± 7.6% | not timed | not timed | 7071.83 ± 1.9% | 24.07 ± 0.7% | not timed | not timed | 36348.32 ± 6.1% | | 1.00 | 5.14 | 1510.87 |
| 01-literal/sherlock-ru | 724 | 38157.76 ± 3.0% | not timed | not timed | 27841.12 ± 0.7% | 1045.16 ± 4.3% | not timed | not timed | 38146.61 ± 1.4% | | 1.00 | 1.37 | 36.51 |
| 01-literal/sherlock-casei-ru | 746 | 9360.54 ± 1.1% | not timed | not timed | 5517.83 ± 0.8% | 30.48 ± 0.8% | not timed | not timed | 9397.65 ± 11.7% | | 1.00 | 1.70 | 307.08 |
| 01-literal/sherlock-zh | 30 | 44927.15 ± 0.8% | not timed | not timed | 36609.36 ± 0.7% | 1262.26 ± 1.5% | not timed | not timed | 44977.53 ± 0.8% | | 1.00 | 1.23 | 35.59 |
| 02-literal-alternate/sherlock-en | 714 | 10353.12 ± 10.0% | not timed | not timed | 8903.63 ± 2.4% | 14.55 ± 4.3% | not timed | not timed | 10369.24 ± 1.7% | | 1.00 | 1.16 | 711.37 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2096.31 ± 0.4% | not timed | not timed | 1816.83 ± 15.8% | 8.99 ± 1.6% | not timed | not timed | 2094.33 ± 0.3% | | 1.00 | 1.15 | 233.19 |
| 02-literal-alternate/sherlock-ru | 899 | 7910.85 ± 0.4% | not timed | not timed | 4257.25 ± 0.2% | 19.50 ± 21.1% | not timed | not timed | 7902.53 ± 1.7% | | 1.00 | 1.86 | 405.63 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2058.08 ± 5.8% | not timed | not timed | 1031.12 ± 6.9% | 8.48 ± 3.7% | not timed | not timed | 2070.70 ± 3.0% | | 0.99 | 2.00 | 242.74 |
| 02-literal-alternate/sherlock-zh | 207 | 14653.82 ± 0.4% | not timed | not timed | 10446.41 ± 0.3% | 27.14 ± 4.2% | not timed | not timed | 14681.00 ± 0.9% | | 1.00 | 1.40 | 539.87 |
| 03-date/ascii | 111817 | 111.50 ± 2.6% | not timed | not timed | 84.18 ± 0.2% | 0.17 ± 4.6% | not timed | not timed | 112.39 ± 1.1% | | 0.99 | 1.32 | 656.69 |
| 04-ruff-noqa/real | 84 | 431.05 ± 4.1% | not timed | not timed | 439.18 ± 0.6% | 15.59 ± 2.1% | not timed | not timed | 436.40 ± 0.3% | | 0.99 | 0.98 | 27.64 |
| 04-ruff-noqa/tweaked | 44 | 742.33 ± 8.8% | not timed | not timed | 434.42 ± 2.8% | 294.84 ± 0.5% | not timed | not timed | 737.78 ± 8.5% | | 1.01 | 1.71 | 2.52 |
| 05-lexer-veryl/single | 124800 | 3.56 ± 2.7% | not timed | not timed | 4.38 ± 1.2% | 0.21 ± 1.4% | not timed | not timed | 3.56 ± 6.3% | | 1.00 | 0.81 | 16.75 |
| 06-cloud-flare-redos/original | 107 | 386.60 ± 0.5% | not timed | not timed | 191.46 ± 1.5% | 20.61 ± 1.1% | not timed | not timed | 386.96 ± 1.3% | | 1.00 | 2.02 | 18.76 |
| 06-cloud-flare-redos/simplified-short | 102 | 356.52 ± 0.7% | not timed | not timed | 192.35 ± 1.0% | 21.95 ± 0.1% | not timed | not timed | 364.93 ± 1.4% | | 0.98 | 1.85 | 16.24 |
| 06-cloud-flare-redos/simplified-long | 10000 | 511.54 ± 0.4% | not timed | not timed | 211.72 ± 0.2% | 24.13 ± 0.5% | not timed | not timed | 511.68 ± 0.2% | | 1.00 | 2.42 | 21.20 |
| 07-unicode-character-data/parse-line | 558784 | 208.77 ± 2.0% | not timed | not timed | 165.84 ± 1.9% | 37.79 ± 2.8% | not timed | not timed | 208.31 ± 2.0% | | 1.00 | 1.26 | 5.53 |
| 08-words/all-english | 56691 | 107.89 ± 1.0% | not timed | not timed | 73.77 ± 0.3% | 10.39 ± 13.8% | not timed | not timed | 105.05 ± 0.5% | | 1.03 | 1.46 | 10.39 |
| 08-words/long-english | 839 | 538.87 ± 1.0% | not timed | not timed | 515.02 ± 0.6% | 26.68 ± 0.2% | not timed | not timed | 538.71 ± 0.1% | | 1.00 | 1.05 | 20.20 |
| 09-aws-keys/full | 0 | 945.11 ± 0.2% | not timed | not timed | 474.68 ± 0.8% | 52.41 ± 5.3% | not timed | not timed | 949.89 ± 1.2% | | 0.99 | 1.99 | 18.03 |
| 09-aws-keys/quick | 0 | 990.86 ± 0.8% | not timed | not timed | 802.29 ± 0.3% | 329.60 ± 14.4% | not timed | not timed | 991.26 ± 1.2% | | 1.00 | 1.24 | 3.01 |
| 10-bounded-repeat/letters-en | 1833 | 477.04 ± 3.1% | not timed | not timed | 425.88 ± 1.4% | 16.62 ± 7.0% | not timed | not timed | 478.57 ± 1.9% | | 1.00 | 1.12 | 28.70 |
| 10-bounded-repeat/letters-ru | 3475 | 429.38 ± 1.5% | not timed | not timed | 408.85 ± 0.9% | 19.71 ± 18.2% | not timed | not timed | 430.61 ± 0.8% | | 1.00 | 1.05 | 21.79 |
| 10-bounded-repeat/context | 53 | 89.72 ± 2.4% | not timed | not timed | 56.12 ± 1.0% | 16.93 ± 3.6% | not timed | not timed | 87.26 ± 3.3% | | 1.03 | 1.60 | 5.30 |
| 10-bounded-repeat/capitals | 11 | 558.23 ± 8.0% | not timed | not timed | 532.55 ± 0.2% | 30.94 ± 7.5% | not timed | not timed | 558.31 ± 7.9% | | 1.00 | 1.05 | 18.04 |
| 11-unstructured-to-json/extract | 600 | 58.80 ± 1.1% | not timed | not timed | 62.68 ± 11.5% | 40.94 ± 0.7% | not timed | not timed | 59.15 ± 1.5% | | 0.99 | 0.94 | 1.44 |
| 12-dictionary/single | 1 | 462.51 ± 2.0% | not timed | not timed | 443.30 ± 0.6% | 0.31 ± 6.7% | not timed | not timed | 464.23 ± 2.8% | | 1.00 | 1.04 | 1491.09 |
| 14-quadratic/1x | 100 | 22.50 ± 2.6% | not timed | not timed | 9.09 ± 5.0% | 0.80 ± 2.7% | not timed | not timed | 22.59 ± 1.4% | | 1.00 | 2.48 | 27.98 |
| 14-quadratic/2x | 200 | 20.30 ± 0.7% | not timed | not timed | 4.92 ± 0.1% | 0.43 ± 1.0% | not timed | not timed | 20.31 ± 43.3% | | 1.00 | 4.13 | 46.87 |
| 14-quadratic/10x | 1000 | 11.75 ± 1.4% | not timed | not timed | 1.05 ± 0.4% | 0.09 ± 0.5% | not timed | not timed | 11.79 ± 0.6% | | 1.00 | 11.18 | 126.23 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 0.99 ± 1.4% | not timed | not timed | 0.39 ± 0.7% | 0.48 ± 4.8% | not timed | not timed | 0.99 ± 0.5% | | 1.00 | 2.54 | 2.07 |
| 04-ruff-noqa/compile-real | 1 | 103.85 ± 0.4% | not timed | not timed | 12.99 ± 1.2% | 126.06 ± 4.0% | not timed | not timed | 104.23 ± 1.2% | | 1.00 | 8.00 | 0.82 |
| 05-lexer-veryl/compile-single | 1 | 12.05 ± 2.1% | not timed | not timed | 2.36 ± 0.8% | 5.96 ± 11.1% | not timed | not timed | 12.03 ± 1.8% | | 1.00 | 5.09 | 2.02 |
| 07-unicode-character-data/compile | 1 | 108.65 ± 2.7% | not timed | not timed | 24.44 ± 0.6% | 33.04 ± 2.0% | not timed | not timed | 109.01 ± 12.5% | | 1.00 | 4.45 | 3.29 |
| 09-aws-keys/compile-full | 1 | 44.30 ± 22.7% | not timed | not timed | 7.40 ± 1.0% | 20.68 ± 3.5% | not timed | not timed | 44.58 ± 0.4% | | 0.99 | 5.99 | 2.14 |
| 09-aws-keys/compile-quick | 1 | 158.96 ± 1.0% | not timed | not timed | 45.12 ± 0.5% | 116.47 ± 9.0% | not timed | not timed | 160.61 ± 1.6% | | 0.99 | 3.52 | 1.36 |
| 10-bounded-repeat/compile-context | 1 | 50.30 ± 0.3% | not timed | not timed | 11.56 ± 0.4% | 15.14 ± 3.4% | not timed | not timed | 50.57 ± 0.7% | | 0.99 | 4.35 | 3.32 |
| 10-bounded-repeat/compile-capitals | 1 | 69.48 ± 0.5% | not timed | not timed | 8.87 ± 1.2% | 22.53 ± 2.5% | not timed | not timed | 71.03 ± 0.4% | | 0.98 | 7.83 | 3.08 |
| 11-unstructured-to-json/compile | 1 | 166.21 ± 0.8% | not timed | not timed | 36.73 ± 0.7% | 60.65 ± 2.7% | not timed | not timed | 166.75 ± 1.7% | | 1.00 | 4.53 | 2.74 |
| 12-dictionary/compile-single | 1 | 0.28 ± 1.2% | not timed | not timed | 0.07 ± 0.6% | 0.09 ± 17.8% | not timed | not timed | 0.28 ± 7.7% | | 1.00 | 4.06 | 3.15 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 5.40 ± 1.3% | not timed | not timed | 5.70 ± 0.3% | 0.50 ± 13.3% | not timed | not timed | 5.41 ± 3.8% | | 1.00 | 0.95 | 10.79 |
| dictionary/search/english-10 | 690 | 357.67 ± 17.0% | not timed | not timed | 109.29 ± 3.2% | 0.00 ± 0.3% | not timed | not timed | 346.27 ± 16.5% | | 1.03 | 3.27 | 77783.82 |
| dictionary/search/english-15 | 15 | 462.90 ± 1.7% | not timed | not timed | 440.51 ± 2.3% | 0.28 ± 3.0% | not timed | not timed | 464.29 ± 1.9% | | 1.00 | 1.05 | 1642.97 |
| folly/awyer-inn-busted | 1 | 19838.91 ± 0.2% | not timed | not timed | 112.36 ± 1.6% | 37.36 ± 1.7% | not timed | not timed | 19821.13 ± 0.6% | | 1.00 | 176.56 | 531.06 |
| folly/literal-never-match-rare | 0 | 54323.89 ± 2.1% | not timed | not timed | 40275.09 ± 0.8% | 53551.62 ± 1.3% | not timed | not timed | 53741.46 ± 2.1% | | 1.01 | 1.35 | 1.01 |
| folly/literal-never-match-frequent | 0 | 20398.50 ± 0.5% | not timed | not timed | 39567.94 ± 1.9% | 2084.59 ± 0.3% | not timed | not timed | 20381.39 ± 0.5% | | 1.00 | 0.52 | 9.79 |
| folly/literal-never-match-tricksy | 1 | 22636.40 ± 14.6% | not timed | not timed | 4764.29 ± 13.1% | 1508.75 ± 1.4% | not timed | not timed | 22727.16 ± 0.5% | | 1.00 | 4.75 | 15.00 |
| grep/every-line | 239963 | 1206.69 ± 1.8% | not timed | not timed | 792.51 ± 0.4% | 309.97 ± 33.6% | not timed | not timed | 1216.92 ± 0.4% | | 0.99 | 1.52 | 3.89 |
| grep/long-words-ascii | 5073 | 502.55 ± 3.1% | not timed | not timed | 413.19 ± 9.6% | 37.81 ± 6.9% | not timed | not timed | 503.15 ± 1.3% | | 1.00 | 1.22 | 13.29 |
| imported/leipzig/twain | 811 | 43710.42 ± 0.9% | not timed | not timed | 36532.26 ± 2.3% | 10283.40 ± 11.9% | not timed | not timed | 43652.27 ± 1.9% | | 1.00 | 1.20 | 4.25 |
| imported/leipzig/twain-insensitive | 965 | 15317.95 ± 2.3% | not timed | not timed | 11165.56 ± 1.0% | 35.28 ± 4.6% | not timed | not timed | 15369.21 ± 3.1% | | 1.00 | 1.37 | 434.20 |
| imported/leipzig/shing | 1540 | 22172.23 ± 3.0% | not timed | not timed | 18609.95 ± 2.1% | 30.04 ± 0.2% | not timed | not timed | 21189.21 ± 1.4% | | 1.05 | 1.19 | 737.98 |
| imported/leipzig/huck-saw | 262 | 20614.68 ± 1.2% | not timed | not timed | 15681.98 ± 12.2% | 27.44 ± 2.0% | not timed | not timed | 20672.89 ± 0.7% | | 1.00 | 1.31 | 751.38 |
| imported/leipzig/word-ending-nn | 262 | 532.65 ± 0.1% | not timed | not timed | 532.74 ± 0.1% | 21.62 ± 1.8% | not timed | not timed | 532.51 ± 0.1% | | 1.00 | 1.00 | 24.63 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9417.07 ± 1.6% | not timed | not timed | 3174.23 ± 3.0% | 9.61 ± 3.6% | not timed | not timed | 9476.97 ± 3.9% | | 0.99 | 2.97 | 979.50 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 17008.44 ± 2.7% | not timed | not timed | 14296.05 ± 0.6% | 14.91 ± 3.2% | not timed | not timed | 17081.28 ± 7.1% | | 1.00 | 1.19 | 1140.82 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4966.90 ± 0.4% | not timed | not timed | 705.46 ± 0.4% | 9.00 ± 1.7% | not timed | not timed | 4966.84 ± 0.5% | | 1.00 | 7.04 | 551.88 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 14573.08 ± 1.5% | not timed | not timed | 530.45 ± 0.2% | 9.89 ± 1.2% | not timed | not timed | 14651.32 ± 6.6% | | 0.99 | 27.47 | 1473.15 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 13993.65 ± 3.2% | not timed | not timed | 531.58 ± 0.1% | 8.41 ± 0.9% | not timed | not timed | 13981.10 ± 2.6% | | 1.00 | 26.32 | 1663.17 |
| imported/leipzig/tom-river | 2 | 10922.64 ± 1.6% | not timed | not timed | 11173.28 ± 3.9% | 26.83 ± 4.6% | not timed | not timed | 10927.17 ± 8.0% | | 1.00 | 0.98 | 407.14 |
| imported/leipzig/ing | 78424 | 524.26 ± 2.9% | not timed | not timed | 491.92 ± 1.3% | 24.14 ± 5.4% | not timed | not timed | 516.99 ± 1.1% | | 1.01 | 1.07 | 21.72 |
| imported/leipzig/ing-whitespace | 55248 | 1550.12 ± 2.0% | not timed | not timed | 1884.36 ± 2.0% | 17.61 ± 2.7% | not timed | not timed | 1537.63 ± 1.6% | | 1.01 | 0.82 | 88.02 |
| imported/leipzig/awyer-inn | 209 | 9061.16 ± 0.6% | not timed | not timed | 11393.59 ± 4.8% | 19.46 ± 1.1% | not timed | not timed | 9062.92 ± 1.0% | | 1.00 | 0.80 | 465.75 |
| imported/leipzig/quotes-bounded | 8886 | 2044.10 ± 1.2% | not timed | not timed | 2840.82 ± 3.2% | 32.00 ± 0.4% | not timed | not timed | 2041.69 ± 0.3% | | 1.00 | 0.72 | 63.87 |
| imported/leipzig/non-ascii-alternate | 2 | 30348.73 ± 17.1% | not timed | not timed | 16508.32 ± 1.0% | 42.65 ± 0.4% | not timed | not timed | 30552.12 ± 2.6% | | 0.99 | 1.84 | 711.52 |
| imported/leipzig/math-symbols | 69 | 2128.36 ± 0.5% | not timed | not timed | 533.46 ± 0.2% | 31.30 ± 2.2% | not timed | not timed | 2122.85 ± 1.0% | | 1.00 | 3.99 | 67.99 |
| imported/leipzig/bounded-strings-ending-z | 0 | 534.55 ± 3.9% | not timed | not timed | 531.43 ± 0.3% | 20.07 ± 2.4% | not timed | not timed | 534.04 ± 0.4% | | 1.00 | 1.01 | 26.64 |
| imported/lh3lh3-reb/uri | 17549 | 761.74 ± 11.2% | not timed | not timed | 885.02 ± 4.0% | 23.97 ± 3.3% | not timed | not timed | 762.21 ± 0.3% | | 1.00 | 0.86 | 31.78 |
| imported/lh3lh3-reb/email | 15057 | 1193.75 ± 0.3% | not timed | not timed | 914.30 ± 6.0% | 25.70 ± 3.4% | not timed | not timed | 1192.51 ± 9.3% | | 1.00 | 1.31 | 46.46 |
| imported/lh3lh3-reb/date | 668 | 960.78 ± 0.6% | not timed | not timed | 814.04 ± 2.9% | 43.94 ± 2.4% | not timed | not timed | 961.91 ± 0.5% | | 1.00 | 1.18 | 21.87 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 630.21 ± 0.6% | not timed | not timed | 370.93 ± 0.1% | 12.92 ± 0.9% | not timed | not timed | 633.84 ± 1.1% | | 0.99 | 1.70 | 48.76 |
| imported/mariomka/email | 92 | 28106.22 ± 2.7% | not timed | not timed | 38228.54 ± 1.1% | 28.28 ± 0.8% | not timed | not timed | 28211.91 ± 3.6% | | 1.00 | 0.74 | 993.71 |
| imported/mariomka/uri | 5301 | 5317.40 ± 2.3% | not timed | not timed | 6474.01 ± 0.4% | 28.17 ± 0.3% | not timed | not timed | 5325.97 ± 1.1% | | 1.00 | 0.82 | 188.78 |
| imported/mariomka/ip | 5 | 2159.38 ± 2.5% | not timed | not timed | 2042.60 ± 0.3% | 17.97 ± 0.8% | not timed | not timed | 2166.63 ± 3.9% | | 1.00 | 1.06 | 120.16 |
| imported/rsc/no-exponential | 0 | 657.51 ± 0.8% | not timed | not timed | 332.05 ± 3.5% | 16.83 ± 0.7% | not timed | not timed | 658.94 ± 1.0% | | 1.00 | 1.98 | 39.06 |
| imported/rsc/literal | 1 | 2014.97 ± 5.8% | not timed | not timed | 1615.05 ± 0.4% | 160.69 ± 51.5% | not timed | not timed | 2071.19 ± 0.3% | | 0.97 | 1.25 | 12.54 |
| imported/rsc/not-literal | 2 | 833.13 ± 1.8% | not timed | not timed | 719.65 ± 3.4% | 41.05 ± 8.6% | not timed | not timed | 830.90 ± 0.4% | | 1.00 | 1.16 | 20.30 |
| imported/rsc/match-class | 1 | 1558.04 ± 2.7% | not timed | not timed | 1521.82 ± 1.6% | 49.62 ± 12.2% | not timed | not timed | 1555.65 ± 0.3% | | 1.00 | 1.02 | 31.40 |
| imported/rsc/match-class-in-range | 1 | 1557.81 ± 3.6% | not timed | not timed | 2634.08 ± 0.3% | 51.23 ± 2.0% | not timed | not timed | 1557.45 ± 0.6% | | 1.00 | 0.59 | 30.41 |
| imported/rsc/match-class-unicode | 1 | 490.67 ± 1.3% | not timed | not timed | 449.64 ± 0.7% | 61.63 ± 6.9% | not timed | not timed | 489.69 ± 0.4% | | 1.00 | 1.09 | 7.96 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1142.38 ± 3.7% | not timed | not timed | 897.44 ± 2.3% | 206.83 ± 2.2% | not timed | not timed | 1141.34 ± 4.6% | | 1.00 | 1.27 | 5.52 |
| imported/rsc/anchored-literal-long-non-match | 0 | 17131.65 ± 14.1% | not timed | not timed | 13473.50 ± 0.1% | 3104.40 ± 1.5% | not timed | not timed | 17714.65 ± 4.5% | | 0.97 | 1.27 | 5.52 |
| imported/rsc/anchored-literal-short-match | 4 | 636.49 ± 1.3% | not timed | not timed | 497.06 ± 18.9% | 80.02 ± 34.5% | not timed | not timed | 641.57 ± 1.7% | | 0.99 | 1.28 | 7.95 |
| imported/rsc/anchored-literal-long-match | 4 | 9462.47 ± 2.2% | not timed | not timed | 7432.54 ± 0.6% | 1186.19 ± 3.4% | not timed | not timed | 9513.96 ± 27.8% | | 0.99 | 1.27 | 7.98 |
| imported/rsc/one-pass-short | 17 | 437.07 ± 11.5% | not timed | not timed | 216.40 ± 3.0% | 25.86 ± 11.5% | not timed | not timed | 439.83 ± 5.7% | | 0.99 | 2.02 | 16.90 |
| imported/rsc/one-pass-short-not | 17 | 244.26 ± 1.0% | not timed | not timed | 229.36 ± 0.5% | 24.70 ± 10.4% | not timed | not timed | 240.22 ± 1.5% | | 1.02 | 1.06 | 9.89 |
| imported/rsc/one-pass-long-prefix | 26 | 361.89 ± 4.7% | not timed | not timed | 279.25 ± 0.2% | 77.09 ± 11.6% | not timed | not timed | 379.70 ± 1.4% | | 0.95 | 1.30 | 4.69 |
| imported/rsc/one-pass-long-prefix-not | 26 | 386.07 ± 2.0% | not timed | not timed | 281.14 ± 0.5% | 58.63 ± 16.5% | not timed | not timed | 377.35 ± 0.3% | | 1.02 | 1.37 | 6.59 |
| imported/rsc/long-needle1 | 31 | 54265.37 ± 0.5% | not timed | not timed | 39856.01 ± 0.4% | 3.31 ± 0.7% | not timed | not timed | 54074.37 ± 2.5% | | 1.00 | 1.36 | 16387.43 |
| imported/rsc/long-needle2 | 31 | 56387.31 ± 0.3% | not timed | not timed | 171.80 ± 0.4% | 3.32 ± 10.7% | not timed | not timed | 56375.49 ± 0.4% | | 1.00 | 328.22 | 16997.30 |
| imported/rsc/easy0-32 | 26 | 1416.10 ± 21.7% | not timed | not timed | 1339.33 ± 1.5% | 125.98 ± 13.7% | not timed | not timed | 1429.57 ± 2.2% | | 0.99 | 1.06 | 11.24 |
| imported/rsc/easy0-1k | 26 | 16826.85 ± 1.9% | not timed | not timed | 15878.48 ± 4.2% | 1866.45 ± 14.3% | not timed | not timed | 16986.76 ± 0.3% | | 0.99 | 1.06 | 9.02 |
| imported/rsc/easy0-32k | 26 | 53622.51 ± 0.1% | not timed | not timed | 38288.38 ± 2.3% | 20754.31 ± 0.4% | not timed | not timed | 53579.48 ± 0.3% | | 1.00 | 1.40 | 2.58 |
| imported/rsc/easy0-1mb | 26 | 55630.71 ± 2.4% | not timed | not timed | 39684.52 ± 2.6% | 53623.80 ± 1.9% | not timed | not timed | 55366.68 ± 1.8% | | 1.00 | 1.40 | 1.04 |
| imported/rsc/easy1-32 | 19 | 690.16 ± 2.3% | not timed | not timed | 646.45 ± 0.9% | 114.60 ± 14.8% | not timed | not timed | 677.14 ± 1.8% | | 1.02 | 1.07 | 6.02 |
| imported/rsc/easy1-1k | 19 | 14112.71 ± 2.3% | not timed | not timed | 13157.85 ± 0.7% | 1886.13 ± 15.9% | not timed | not timed | 13995.79 ± 2.7% | | 1.01 | 1.07 | 7.48 |
| imported/rsc/easy1-32k | 19 | 443497.16 ± 1.1% | not timed | not timed | 414622.67 ± 0.5% | 22495.95 ± 38.7% | not timed | not timed | 437511.62 ± 2.1% | | 1.01 | 1.07 | 19.71 |
| imported/rsc/easy1-1mb | 19 | 14209668.98 ± 0.5% | not timed | not timed | 13292270.35 ± 1.0% | 53340.63 ± 1.2% | not timed | not timed | 14031073.75 ± 0.4% | | 1.01 | 1.07 | 266.39 |
| imported/rsc/medium-32 | 27 | 643.13 ± 0.4% | not timed | not timed | 627.74 ± 0.8% | 58.59 ± 11.7% | not timed | not timed | 652.33 ± 1.5% | | 0.99 | 1.02 | 10.98 |
| imported/rsc/medium-1k | 27 | 11461.94 ± 0.8% | not timed | not timed | 11194.08 ± 0.4% | 61.06 ± 0.8% | not timed | not timed | 11641.22 ± 0.6% | | 0.98 | 1.02 | 187.71 |
| imported/rsc/medium-32k | 27 | 357061.07 ± 0.7% | not timed | not timed | 347617.93 ± 4.6% | 41.55 ± 0.9% | not timed | not timed | 363403.52 ± 0.3% | | 0.98 | 1.03 | 8593.75 |
| imported/rsc/medium-1mb | 27 | 11409438.81 ± 15.0% | not timed | not timed | 11159051.69 ± 0.4% | 41.56 ± 2.3% | not timed | not timed | 11598268.90 ± 3.7% | | 0.98 | 1.02 | 274497.05 |
| imported/rsc/hard-32 | 58 | 364.91 ± 0.5% | not timed | not timed | 342.29 ± 0.2% | 40.97 ± 15.3% | not timed | not timed | 364.80 ± 1.9% | | 1.00 | 1.07 | 8.91 |
| imported/rsc/hard-1k | 27 | 11405.03 ± 0.6% | not timed | not timed | 11171.22 ± 0.3% | 33.41 ± 15.1% | not timed | not timed | 11395.96 ± 10.3% | | 1.00 | 1.02 | 341.39 |
| imported/rsc/hard-32k | 27 | 356612.31 ± 0.7% | not timed | not timed | 348891.32 ± 1.7% | 25.56 ± 0.5% | not timed | not timed | 356531.82 ± 0.2% | | 1.00 | 1.02 | 13953.90 |
| imported/rsc/hard-1mb | 51 | 7190615.24 ± 0.7% | not timed | not timed | 6797386.05 ± 14.4% | 25.72 ± 0.2% | not timed | not timed | 7138412.54 ± 0.6% | | 1.01 | 1.06 | 279590.74 |
| imported/rsc/reallyhard0-32 | 58 | 247.81 ± 0.3% | not timed | not timed | 213.42 ± 2.1% | 40.45 ± 9.1% | not timed | not timed | 246.89 ± 2.1% | | 1.00 | 1.16 | 6.13 |
| imported/rsc/reallyhard0-1k | 27 | 517.19 ± 0.3% | not timed | not timed | 512.00 ± 0.2% | 33.29 ± 0.7% | not timed | not timed | 517.15 ± 2.7% | | 1.00 | 1.01 | 15.54 |
| imported/rsc/reallyhard0-32k | 27 | 532.52 ± 0.2% | not timed | not timed | 530.60 ± 1.2% | 25.45 ± 0.3% | not timed | not timed | 532.87 ± 1.3% | | 1.00 | 1.00 | 20.93 |
| imported/rsc/reallyhard0-1mb | 51 | 533.89 ± 0.2% | not timed | not timed | 533.67 ± 0.9% | 25.62 ± 1.2% | not timed | not timed | 534.49 ± 0.3% | | 1.00 | 1.00 | 20.84 |
| imported/rsc/reallyreallyhard0-32 | 47 | 281.89 ± 2.3% | not timed | not timed | 183.99 ± 0.5% | 50.13 ± 12.7% | not timed | not timed | 279.14 ± 2.2% | | 1.01 | 1.53 | 5.62 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6291.51 ± 0.7% | not timed | not timed | 6418.91 ± 16.9% | 28.16 ± 0.3% | not timed | not timed | 6276.26 ± 0.3% | | 1.00 | 0.98 | 223.41 |
| imported/rsc/reallyreallyhard0-32k | 16 | 45338.74 ± 0.5% | not timed | not timed | 32410.83 ± 7.0% | 21.00 ± 26.9% | not timed | not timed | 45124.10 ± 0.2% | | 1.00 | 1.40 | 2159.22 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 52947.27 ± 2.4% | not timed | not timed | 39126.19 ± 1.1% | 20.94 ± 28.2% | not timed | not timed | 52665.51 ± 1.6% | | 1.01 | 1.35 | 2528.35 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 258.53 ± 2.9% | not timed | not timed | 181.57 ± 5.3% | 50.53 ± 9.9% | not timed | not timed | 263.25 ± 3.3% | | 0.98 | 1.42 | 5.12 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5105.07 ± 16.1% | not timed | not timed | 6395.21 ± 0.8% | 28.21 ± 0.5% | not timed | not timed | 5077.10 ± 4.6% | | 1.01 | 0.80 | 180.95 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 42119.11 ± 1.2% | not timed | not timed | 32102.19 ± 0.7% | 20.97 ± 14.9% | not timed | not timed | 41924.21 ± 1.3% | | 1.00 | 1.31 | 2008.54 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 52463.47 ± 9.7% | not timed | not timed | 39432.11 ± 17.6% | 20.90 ± 0.4% | not timed | not timed | 52627.07 ± 1.9% | | 1.00 | 1.33 | 2510.05 |
| imported/sherlock/name-sherlock | 776 | 37763.35 ± 3.2% | not timed | not timed | 31443.48 ± 1.1% | 9376.01 ± 24.4% | not timed | not timed | 37633.60 ± 2.1% | | 1.00 | 1.20 | 4.03 |
| imported/sherlock/name-holmes | 2766 | 21586.22 ± 12.9% | not timed | not timed | 18954.94 ± 2.2% | 3021.85 ± 2.7% | not timed | not timed | 21756.91 ± 1.5% | | 0.99 | 1.14 | 7.14 |
| imported/sherlock/name-sherlock-holmes | 1365 | 38451.19 ± 11.7% | not timed | not timed | 31953.04 ± 0.8% | 6852.18 ± 13.0% | not timed | not timed | 38087.66 ± 1.6% | | 1.01 | 1.20 | 5.61 |
| imported/sherlock/name-sherlock-casei | 816 | 35060.07 ± 1.5% | not timed | not timed | 9480.39 ± 0.6% | 24.01 ± 2.6% | not timed | not timed | 35164.47 ± 0.5% | | 1.00 | 3.70 | 1460.04 |
| imported/sherlock/name-holmes-casei | 2802 | 18420.23 ± 1.6% | not timed | not timed | 5900.60 ± 0.3% | 35.31 ± 0.2% | not timed | not timed | 18609.96 ± 0.7% | | 0.99 | 3.12 | 521.70 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 29572.07 ± 4.4% | not timed | not timed | 8891.91 ± 2.2% | 23.59 ± 2.9% | not timed | not timed | 29532.63 ± 20.9% | | 1.00 | 3.33 | 1253.35 |
| imported/sherlock/name-whitespace | 1461 | 21899.62 ± 12.1% | not timed | not timed | 22535.69 ± 1.2% | 6819.01 ± 18.6% | not timed | not timed | 21937.57 ± 2.1% | | 1.00 | 0.97 | 3.21 |
| imported/sherlock/name-alt1 | 1142 | 20744.67 ± 1.8% | not timed | not timed | 22735.83 ± 4.7% | 3795.00 ± 53.9% | not timed | not timed | 20769.81 ± 3.7% | | 1.00 | 0.91 | 5.47 |
| imported/sherlock/name-alt2 | 3542 | 12252.43 ± 0.6% | not timed | not timed | 7722.28 ± 3.3% | 27.17 ± 0.4% | not timed | not timed | 12317.43 ± 1.2% | | 0.99 | 1.59 | 450.94 |
| imported/sherlock/name-alt3 | 4507 | 8510.96 ± 0.4% | not timed | not timed | 6959.52 ± 0.9% | 8.67 ± 1.6% | not timed | not timed | 8554.42 ± 1.3% | | 0.99 | 1.22 | 982.01 |
| imported/sherlock/name-alt3-casei | 4593 | 1588.46 ± 0.3% | not timed | not timed | 1087.10 ± 3.2% | 5.45 ± 0.4% | not timed | not timed | 1565.92 ± 7.9% | | 1.01 | 1.46 | 291.22 |
| imported/sherlock/name-alt4 | 3686 | 7147.80 ± 0.2% | not timed | not timed | 6011.05 ± 0.5% | 27.16 ± 1.7% | not timed | not timed | 7092.57 ± 0.3% | | 1.01 | 1.19 | 263.15 |
| imported/sherlock/name-alt4-casei | 4254 | 3148.03 ± 0.9% | not timed | not timed | 3159.06 ± 1.8% | 15.03 ± 0.7% | not timed | not timed | 3135.91 ± 1.5% | | 1.00 | 1.00 | 209.46 |
| imported/sherlock/name-alt5 | 4028 | 10360.75 ± 0.6% | not timed | not timed | 7374.95 ± 21.5% | 19.19 ± 1.8% | not timed | not timed | 10499.17 ± 0.5% | | 0.99 | 1.40 | 539.97 |
| imported/sherlock/name-alt5-casei | 4104 | 4777.69 ± 2.4% | not timed | not timed | 2387.84 ± 7.1% | 11.30 ± 1.1% | not timed | not timed | 4794.37 ± 1.3% | | 1.00 | 2.00 | 422.86 |
| imported/sherlock/no-match-uncommon | 0 | 54646.74 ± 6.1% | not timed | not timed | 49027.03 ± 1.3% | 44346.71 ± 0.7% | not timed | not timed | 54583.30 ± 1.5% | | 1.00 | 1.11 | 1.23 |
| imported/sherlock/no-match-common | 0 | 53167.80 ± 1.7% | not timed | not timed | 47775.66 ± 50.9% | 1576.23 ± 0.3% | not timed | not timed | 53336.44 ± 1.5% | | 1.00 | 1.11 | 33.73 |
| imported/sherlock/no-match-really-common | 0 | 41482.78 ± 0.7% | not timed | not timed | 30163.04 ± 2.0% | 1574.02 ± 0.8% | not timed | not timed | 41442.87 ± 1.0% | | 1.00 | 1.38 | 26.35 |
| imported/sherlock/the-lower | 21654 | 2452.76 ± 1.0% | not timed | not timed | 2197.75 ± 3.7% | 221.53 ± 20.3% | not timed | not timed | 2448.93 ± 1.1% | | 1.00 | 1.12 | 11.07 |
| imported/sherlock/the-upper | 2223 | 17189.33 ± 1.5% | not timed | not timed | 18600.86 ± 1.9% | 2502.44 ± 16.9% | not timed | not timed | 17208.52 ± 0.5% | | 1.00 | 0.92 | 6.87 |
| imported/sherlock/the-casei | 23961 | 2308.05 ± 0.4% | not timed | not timed | 1104.38 ± 0.8% | 32.53 ± 35.3% | not timed | not timed | 2310.38 ± 1.9% | | 1.00 | 2.09 | 70.94 |
| imported/sherlock/everything-greedy | 581881 | 243.08 ± 1.0% | not timed | not timed | 122.91 ± 5.7% | 24.20 ± 23.5% | not timed | not timed | 242.95 ± 0.2% | | 1.00 | 1.98 | 10.05 |
| imported/sherlock/everything-greedy-nl | 594933 | 447.82 ± 1.0% | not timed | not timed | 187.66 ± 0.9% | 27.12 ± 0.5% | not timed | not timed | 448.35 ± 3.2% | | 1.00 | 2.39 | 16.51 |
| imported/sherlock/letters | 447175 | 52.20 ± 0.4% | not timed | not timed | 28.84 ± 0.5% | 4.39 ± 27.8% | not timed | not timed | 52.30 ± 78.2% | | 1.00 | 1.81 | 11.88 |
| imported/sherlock/letters-upper | 14180 | 384.08 ± 2.5% | not timed | not timed | 324.12 ± 0.3% | 25.08 ± 17.0% | not timed | not timed | 382.54 ± 12.4% | | 1.00 | 1.18 | 15.32 |
| imported/sherlock/letters-lower | 432995 | 53.04 ± 1.0% | not timed | not timed | 30.49 ± 0.1% | 6.76 ± 47.6% | not timed | not timed | 53.23 ± 4.1% | | 1.00 | 1.74 | 7.85 |
| imported/sherlock/words | 447639 | 91.97 ± 22.2% | not timed | not timed | 72.22 ± 6.3% | 12.20 ± 18.7% | not timed | not timed | 92.31 ± 2.7% | | 1.00 | 1.27 | 7.54 |
| imported/sherlock/before-holmes | 4073 | 9651.67 ± 0.8% | not timed | not timed | 9796.72 ± 0.4% | 20.27 ± 7.6% | not timed | not timed | 9647.44 ± 0.9% | | 1.00 | 0.99 | 476.26 |
| imported/sherlock/before-after-holmes | 2593 | 9313.00 ± 1.8% | not timed | not timed | 11037.21 ± 0.8% | 20.28 ± 2.0% | not timed | not timed | 9313.23 ± 13.0% | | 1.00 | 0.84 | 459.14 |
| imported/sherlock/holmes-cochar-watson | 150 | 7421.47 ± 40.0% | not timed | not timed | 5980.30 ± 0.6% | 27.11 ± 3.9% | not timed | not timed | 7392.70 ± 2.2% | | 1.00 | 1.24 | 273.72 |
| imported/sherlock/holmes-coword-watson | 14309 | 1120.01 ± 0.2% | not timed | not timed | 1079.32 ± 0.2% | 5.88 ± 0.6% | not timed | not timed | 1119.52 ± 3.8% | | 1.00 | 1.04 | 190.45 |
| imported/sherlock/quotes | 14437 | 1266.90 ± 0.2% | not timed | not timed | 1556.75 ± 0.3% | 29.30 ± 0.7% | not timed | not timed | 1265.75 ± 0.6% | | 1.00 | 0.81 | 43.24 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 26522.95 ± 0.4% | not timed | not timed | 25020.99 ± 1.0% | 31.84 ± 0.3% | not timed | not timed | 26207.61 ± 13.0% | | 1.01 | 1.06 | 832.97 |
| imported/sherlock/word-ending-n | 35297 | 408.90 ± 0.1% | not timed | not timed | 353.21 ± 1.3% | 20.29 ± 1.2% | not timed | not timed | 407.88 ± 2.3% | | 1.00 | 1.16 | 20.15 |
| imported/sherlock/repeated-class-negation | 2130 | 10812.92 ± 0.6% | not timed | not timed | 11997.96 ± 7.6% | 9.75 ± 0.9% | not timed | not timed | 10812.54 ± 1.3% | | 1.00 | 0.90 | 1108.84 |
| imported/sherlock/ing-suffix | 20547 | 488.94 ± 0.3% | not timed | not timed | 446.21 ± 0.6% | 24.25 ± 28.2% | not timed | not timed | 484.18 ± 0.9% | | 1.01 | 1.10 | 20.16 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1330.12 ± 0.3% | not timed | not timed | 1938.49 ± 2.9% | 17.77 ± 0.1% | not timed | not timed | 1309.91 ± 0.2% | | 1.02 | 0.69 | 74.85 |
| opt/accelerate/whole-line | 239963 | 441.92 ± 4.6% | not timed | not timed | 342.84 ± 2.4% | 75.52 ± 17.6% | not timed | not timed | 444.47 ± 0.7% | | 0.99 | 1.29 | 5.85 |
| opt/accelerate/non-dna | 16745 | 383.63 ± 0.4% | not timed | not timed | 369.29 ± 0.4% | 24.65 ± 44.0% | not timed | not timed | 382.69 ± 12.8% | | 1.00 | 1.04 | 15.56 |
| opt/backtrack/words-english | 40536 | 100.24 ± 6.2% | not timed | not timed | 87.70 ± 6.2% | 15.87 ± 8.4% | not timed | not timed | 99.19 ± 4.3% | | 1.01 | 1.14 | 6.32 |
| opt/fixed-length/too-small-ascii | 0 | 962.53 ± 0.3% | not timed | not timed | 620.76 ± 1.7% | 99.20 ± 3.6% | not timed | not timed | 962.29 ± 0.1% | | 1.00 | 1.55 | 9.70 |
| opt/fixed-length/too-big-ascii | 0 | 8340.94 ± 0.4% | not timed | not timed | 4920.60 ± 0.2% | 112.08 ± 1.0% | not timed | not timed | 8338.45 ± 1.7% | | 1.00 | 1.70 | 74.42 |
| opt/fixed-length/go33484-1 | 0 | 1572615.22 ± 9.4% | not timed | not timed | 939198.63 ± 2.2% | 58489.12 ± 3.0% | not timed | not timed | 1587091.64 ± 1.9% | | 0.99 | 1.67 | 26.89 |
| opt/fixed-length/go33484-2 | 0 | 1568254.10 ± 7.4% | not timed | not timed | 933417.79 ± 4.3% | 22450.34 ± 7.2% | not timed | not timed | 1580765.17 ± 9.6% | | 0.99 | 1.68 | 69.85 |
| opt/fixed-length/go33484-3 | 0 | 160514.62 ± 1.8% | not timed | not timed | 94543.60 ± 0.4% | 738.68 ± 6.3% | not timed | not timed | 160565.71 ± 1.2% | | 1.00 | 1.70 | 217.30 |
| opt/literal-alt/one-pattern | 1 | 507.16 ± 3.4% | not timed | not timed | 483.84 ± 0.2% | 0.31 ± 8.5% | not timed | not timed | 499.60 ± 2.1% | | 1.02 | 1.05 | 1630.57 |
| opt/onepass/fn-predicate | 916 | 315.79 ± 0.8% | not timed | not timed | 333.35 ± 0.8% | 164.12 ± 43.5% | not timed | not timed | 316.53 ± 0.8% | | 1.00 | 0.95 | 1.92 |
| opt/onepass/first-three-words-english | 35128 | 126.08 ± 1.6% | not timed | not timed | 193.19 ± 0.3% | 63.64 ± 17.4% | not timed | not timed | 126.53 ± 2.1% | | 1.00 | 0.65 | 1.98 |
| opt/prefilter/literal-english | 1 | 53169.90 ± 1.7% | not timed | not timed | 39523.63 ± 0.6% | 18883.73 ± 2.1% | not timed | not timed | 53356.69 ± 1.2% | | 1.00 | 1.35 | 2.82 |
| opt/prefilter/literal-casei-english | 1 | 37081.71 ± 2.4% | not timed | not timed | 11895.45 ± 0.4% | 24.26 ± 2.8% | not timed | not timed | 37204.03 ± 0.9% | | 1.00 | 3.12 | 1528.63 |
| opt/prefilter/literal-russian | 1 | 52612.20 ± 2.0% | not timed | not timed | 39495.59 ± 0.6% | 1582.98 ± 0.2% | not timed | not timed | 53574.24 ± 0.9% | | 0.98 | 1.33 | 33.24 |
| opt/prefilter/literal-casei-russian | 1 | 21782.52 ± 29.3% | not timed | not timed | 8252.62 ± 0.2% | 30.53 ± 0.8% | not timed | not timed | 21826.77 ± 1.0% | | 1.00 | 2.64 | 713.57 |
| opt/prefilter/rust-functions | 948 | 11790.23 ± 0.9% | not timed | not timed | 10413.80 ± 2.1% | 1526.78 ± 0.6% | not timed | not timed | 11767.12 ± 1.2% | | 1.00 | 1.13 | 7.72 |
| opt/reverse-anchored/word-end | 1 | 28307843.50 ± 1.5% | not timed | not timed | 22681364.01 ± 0.7% | 39.56 ± 0.5% | not timed | not timed | 28189713.83 ± 1.3% | | 1.00 | 1.25 | 715615.68 |
| opt/reverse-inner/holmes | 2593 | 9340.81 ± 1.1% | not timed | not timed | 11080.29 ± 2.5% | 19.34 ± 0.8% | not timed | not timed | 9380.22 ± 1.7% | | 1.00 | 0.84 | 483.05 |
| opt/reverse-inner/email | 47 | 52532.21 ± 3.9% | not timed | not timed | 57242.50 ± 1.7% | 27.24 ± 0.1% | not timed | not timed | 53558.30 ± 5.3% | | 0.98 | 0.92 | 1928.17 |
| opt/reverse-inner/factored-prefix | 3542 | 525.13 ± 0.8% | not timed | not timed | 515.50 ± 0.2% | 10.77 ± 1.4% | not timed | not timed | 523.75 ± 1.3% | | 1.00 | 1.02 | 48.76 |
| opt/reverse-inner/no-quadratic-backward | 0 | 18591.33 ± 30.5% | not timed | not timed | 533.62 ± 0.2% | 63.46 ± 2.1% | not timed | not timed | 18627.18 ± 0.2% | | 1.00 | 34.84 | 292.97 |
| opt/reverse-inner/no-quadratic-forward | 0 | 621.82 ± 6.0% | not timed | not timed | 246.40 ± 3.2% | 18.71 ± 0.1% | not timed | not timed | 620.78 ± 4.8% | | 1.00 | 2.52 | 33.24 |
| opt/reverse-suffix/holmes | 4073 | 9592.72 ± 0.4% | not timed | not timed | 9778.59 ± 0.7% | 19.17 ± 5.6% | not timed | not timed | 9550.15 ± 1.9% | | 1.00 | 0.98 | 500.41 |
| opt/reverse-suffix/no-quadratic | 0 | 18632.04 ± 0.9% | not timed | not timed | 529.81 ± 1.7% | 59.14 ± 12.4% | not timed | not timed | 18650.56 ± 0.1% | | 1.00 | 35.17 | 315.06 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 143.25 ± 1.9% | not timed | not timed | 135.13 ± 0.5% | 11.64 ± 10.5% | not timed | not timed | 143.99 ± 1.4% | | 0.99 | 1.06 | 12.30 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 143.86 ± 2.1% | not timed | not timed | 136.05 ± 0.4% | 11.21 ± 37.3% | not timed | not timed | 143.78 ± 3.8% | | 1.00 | 1.06 | 12.84 |
| reported/i1095-word-repetition/unicode-search | 512 | 143.25 ± 77.7% | not timed | not timed | 0.38 ± 0.4% | 92.99 ± 10.5% | not timed | not timed | 149.72 ± 81.0% | | 0.96 | 377.61 | 1.54 |
| reported/i1095-word-repetition/ascii-search | 256 | 267.60 ± 0.3% | not timed | not timed | 239.22 ± 0.3% | 79.92 ± 1.4% | not timed | not timed | 267.22 ± 0.5% | | 1.00 | 1.12 | 3.35 |
| reported/i13-subset-regex/original-ascii | 4094 | 9445.05 ± 1.6% | not timed | not timed | 3298.52 ± 2.5% | 9.69 ± 0.8% | not timed | not timed | 9461.04 ± 1.1% | | 1.00 | 2.86 | 974.73 |
| reported/i13-subset-regex/original-unicode | 4094 | 9438.03 ± 0.5% | not timed | not timed | 171.87 ± 1.7% | 9.70 ± 0.9% | not timed | not timed | 9441.60 ± 2.8% | | 1.00 | 54.91 | 972.90 |
| reported/i13-subset-regex/big-ascii | 1955 | 8910.90 ± 0.3% | not timed | not timed | 43.98 ± 2.3% | 8.28 ± 1.0% | not timed | not timed | 8914.71 ± 0.5% | | 1.00 | 202.59 | 1076.33 |
| reported/i13-subset-regex/big-unicode | 1955 | 8855.62 ± 2.3% | not timed | not timed | 7.86 ± 54.9% | 8.22 ± 1.8% | not timed | not timed | 8900.85 ± 1.0% | | 0.99 | 1126.45 | 1077.14 |
| reported/i13-subset-regex/huge-ascii | 55 | 8307.65 ± 2.4% | not timed | not timed | 7.27 ± 1.6% | 7.32 ± 2.0% | not timed | not timed | 8331.64 ± 3.0% | | 1.00 | 1143.49 | 1135.10 |
| reported/i13-subset-regex/huge-unicode | 55 | 8274.25 ± 0.8% | not timed | not timed | 7.23 ± 1.1% | 7.32 ± 2.3% | not timed | not timed | 8314.79 ± 0.4% | | 1.00 | 1144.64 | 1130.59 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.53 ± 0.6% | not timed | not timed | 7.22 ± 1.0% | 7.33 ± 1.2% | not timed | not timed | 5.55 ± 0.7% | | 1.00 | 0.77 | 0.75 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.52 ± 1.4% | not timed | not timed | 7.10 ± 0.3% | 7.32 ± 0.7% | not timed | not timed | 5.41 ± 0.5% | | 1.02 | 0.78 | 0.75 |
| reported/i787-keywords/ascii | 5674 | 418.09 ± 2.7% | not timed | not timed | 121.00 ± 1.0% | 5.55 ± 12.4% | not timed | not timed | 417.66 ± 0.3% | | 1.00 | 3.46 | 75.39 |
| reported/i787-keywords/opt-ascii | 5674 | 417.14 ± 1.0% | not timed | not timed | 212.83 ± 0.3% | 9.17 ± 1.1% | not timed | not timed | 404.76 ± 0.3% | | 1.03 | 1.96 | 45.47 |
| slow/quadratic-regex-1x | 100 | 6.11 ± 0.7% | not timed | not timed | 4.62 ± 0.2% | 0.04 ± 1.3% | not timed | not timed | 6.15 ± 1.2% | | 0.99 | 1.32 | 145.17 |
| slow/quadratic-regex-2x | 199 | 3.02 ± 4.4% | not timed | not timed | 2.48 ± 0.1% | 0.01 ± 1.7% | not timed | not timed | 2.89 ± 4.3% | | 1.04 | 1.22 | 280.26 |
| slow/quadratic-haystack-1x | 100 | 22.11 ± 9.0% | not timed | not timed | 9.11 ± 0.5% | 0.81 ± 15.6% | not timed | not timed | 22.55 ± 1.0% | | 0.98 | 2.43 | 27.20 |
| slow/quadratic-haystack-2x | 200 | 20.33 ± 0.4% | not timed | not timed | 4.91 ± 2.6% | 0.43 ± 0.7% | not timed | not timed | 20.38 ± 0.4% | | 1.00 | 4.14 | 46.93 |
| unicode/codepoints/any-one | 1112064 | 258.68 ± 9.4% | not timed | not timed | 184.94 ± 0.2% | 15.72 ± 18.9% | not timed | not timed | 258.41 ± 6.2% | | 1.00 | 1.40 | 16.46 |
| unicode/codepoints/any-all | 4382592 | 250.95 ± 0.4% | not timed | not timed | 235.46 ± 0.6% | 98.92 ± 56.5% | not timed | not timed | 250.77 ± 0.2% | | 1.00 | 1.07 | 2.54 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 6.19 ± 0.4% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 534.02 ± 0.2% | not timed | not timed | 533.17 ± 0.3% | 114.02 ± 1.0% | not timed | not timed | 534.30 ± 0.2% | | 1.00 | 1.00 | 4.68 |
| unicode/overlapping-words/ascii | 6156 | 29.87 ± 0.5% | not timed | not timed | 34.20 ± 0.5% | 3.50 ± 2.6% | not timed | not timed | 29.89 ± 33.1% | | 1.00 | 0.87 | 8.54 |
| unicode/overlapping-words/english | 6156 | 15.05 ± 9.4% | not timed | not timed | 2.95 ± 0.3% | 2.12 ± 1.5% | not timed | not timed | 14.29 ± 0.7% | | 1.05 | 5.10 | 7.10 |
| unicode/overlapping-words/russian | 5710 | 7.61 ± 6.9% | not timed | not timed | 2.89 ± 0.5% | 5.24 ± 7.6% | not timed | not timed | 7.07 ± 0.4% | | 1.08 | 2.63 | 1.45 |
| unicode/word/boundary-any-english | 450561 | 109.30 ± 1.5% | not timed | not timed | 72.67 ± 2.2% | 9.44 ± 27.1% | not timed | not timed | 110.26 ± 4.8% | | 0.99 | 1.50 | 11.58 |
| unicode/word/boundary-long-english | 3466 | 535.20 ± 0.8% | not timed | not timed | 523.23 ± 0.3% | 26.67 ± 1.4% | not timed | not timed | 535.18 ± 0.1% | | 1.00 | 1.02 | 20.07 |
| unicode/word/around-holmes-english | 27 | 41884.53 ± 4.5% | not timed | not timed | 38018.40 ± 0.8% | 18.58 ± 25.3% | not timed | not timed | 41678.92 ± 1.0% | | 1.00 | 1.10 | 2253.83 |
| wild/bibleref/long | 874 | 489.24 ± 4.3% | not timed | not timed | 495.96 ± 10.9% | 6.48 ± 9.3% | not timed | not timed | 487.87 ± 0.4% | | 1.00 | 0.99 | 75.55 |
| wild/bibleref/short | 30 | 19.71 ± 1.8% | not timed | not timed | 27.80 ± 0.8% | 12.36 ± 17.0% | not timed | not timed | 19.81 ± 1.3% | | 1.00 | 0.71 | 1.59 |
| wild/bibleref/line | 874 | 393.00 ± 0.4% | not timed | not timed | 219.46 ± 27.6% | 7.70 ± 1.8% | not timed | not timed | 395.73 ± 14.1% | | 0.99 | 1.79 | 51.04 |
| wild/caddy/caddy | 6 | 355.27 ± 9.2% | not timed | not timed | 247.88 ± 3.9% | 59.83 ± 14.6% | not timed | not timed | 351.19 ± 0.5% | | 1.01 | 1.43 | 5.94 |
| wild/dot-star-capture/rust-src-tools | 6 | 1275.32 ± 20.5% | not timed | not timed | 353.87 ± 0.2% | 11.31 ± 1.6% | not timed | not timed | 1273.59 ± 0.3% | | 1.00 | 3.60 | 112.72 |
| wild/ruff/noqa | 84 | 431.09 ± 6.2% | not timed | not timed | 435.72 ± 2.4% | 16.27 ± 1.8% | not timed | not timed | 432.57 ± 1.9% | | 1.00 | 0.99 | 26.49 |
| wild/ruff/unnecessary-coding-comment | 16 | 926.98 ± 1.5% | not timed | not timed | 601.07 ± 1.4% | 116.79 ± 20.3% | not timed | not timed | 931.84 ± 0.8% | | 0.99 | 1.54 | 7.94 |
| wild/ruff/string-quote-prefix | 2972 | 1311.29 ± 1.0% | not timed | not timed | 469.59 ± 0.9% | 307.65 ± 34.8% | not timed | not timed | 1318.65 ± 5.2% | | 0.99 | 2.79 | 4.26 |
| wild/ruff/space-around-operator | 1224378 | 192.20 ± 5.0% | not timed | not timed | 184.87 ± 2.4% | 15.36 ± 2.5% | not timed | not timed | 193.05 ± 1.2% | | 1.00 | 1.04 | 12.52 |
| wild/ruff/shebang | 282 | 909.48 ± 1.5% | not timed | not timed | 329.74 ± 0.9% | 88.44 ± 14.1% | not timed | not timed | 925.48 ± 0.3% | | 0.98 | 2.76 | 10.28 |
| wild/rustsec-cargo-audit/original-unix | 471 | 17812.41 ± 2.7% | not timed | not timed | 19809.29 ± 0.8% | 6382.77 ± 0.3% | not timed | not timed | 17831.90 ± 2.8% | | 1.00 | 0.90 | 2.79 |
| wild/rustsec-cargo-audit/original-windows | 462 | 16417.82 ± 3.9% | not timed | not timed | 18750.31 ± 1.2% | 5963.19 ± 0.8% | not timed | not timed | 16479.83 ± 1.0% | | 1.00 | 0.88 | 2.75 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 16887.17 ± 2.6% | not timed | not timed | 19436.81 ± 1.8% | 6075.82 ± 0.6% | not timed | not timed | 16912.82 ± 1.8% | | 1.00 | 0.87 | 2.78 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 14529.19 ± 2.6% | not timed | not timed | 19249.34 ± 7.2% | 6184.68 ± 2.1% | not timed | not timed | 14333.30 ± 1.5% | | 1.01 | 0.75 | 2.35 |
| wild/url/search | 234965 | 390.62 ± 1.3% | not timed | not timed | 49.74 ± 2.5% | 1.91 ± 1.2% | not timed | not timed | 389.86 ± 2.9% | | 1.00 | 7.85 | 204.60 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 25.5% | not timed | not timed | 0.01 ± 2.1% | 0.01 ± 23.7% | not timed | not timed | 0.02 ± 14.6% | | 0.99 | 2.43 | 3.61 |
| dictionary/compile/english-15 | 1 | 0.28 ± 20.7% | not timed | not timed | 0.08 ± 1.4% | 0.09 ± 10.5% | not timed | not timed | 0.28 ± 24.5% | | 1.00 | 3.67 | 3.05 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.19 ± 12.1% | not timed | not timed | 0.02 ± 1.5% | 30.10 ± 10.8% | not timed | not timed | 0.19 ± 2.9% | | 1.00 | 10.05 | 0.0063 |
| reported/i1095-word-repetition/ascii-compile | 1 | 36.05 ± 13.6% | not timed | not timed | 13.32 ± 1.1% | 50.86 ± 8.3% | not timed | not timed | 36.56 ± 18.2% | | 0.99 | 2.71 | 0.71 |
| reported/i787-keywords/compile | 1 | 28.08 ± 15.8% | not timed | not timed | 1.99 ± 3.2% | 17.40 ± 21.2% | not timed | not timed | 27.81 ± 14.3% | | 1.01 | 14.13 | 1.61 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 332.79 ± 33.8% | not timed | not timed | 114.61 ± 1.4% | 489.80 ± 22.2% | not timed | not timed | 337.28 ± 24.9% | | 0.99 | 2.90 | 0.68 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 40.70 ± 18.5% | not timed | not timed | 4.31 ± 0.6% | 38.94 ± 16.6% | not timed | not timed | 40.23 ± 13.7% | | 1.01 | 9.44 | 1.05 |
| unicode/compile/one-letter | 53 | 5.43 ± 18.5% | not timed | not timed | 4.49 ± 10.4% | 54.22 ± 42.3% | not timed | not timed | 5.50 ± 4.5% | | 0.99 | 1.21 | 0.10 |
| unicode/compile/fifty-letters | 1 | 0.84 ± 55.3% | not timed | not timed | 0.10 ± 1.2% | 57.13 ± 18.0% | not timed | not timed | 0.85 ± 2.8% | | 0.99 | 8.56 | 0.0147 |
| unicode/compile/fifty-letters-ascii | 1 | 170.22 ± 8.8% | not timed | not timed | 55.35 ± 0.5% | 172.39 ± 31.3% | not timed | not timed | 172.37 ± 51.1% | | 0.99 | 3.08 | 0.99 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 352.87 ± 11.8% | not timed | not timed | 37.48 ± 16.6% | 569.85 ± 29.0% | not timed | not timed | 365.75 ± 2.1% | | 0.96 | 9.41 | 0.62 |
| unicode/compile/match-every-line-ascii | 4 | 600.32 ± 3.1% | not timed | not timed | 132.02 ± 0.5% | 620.70 ± 12.7% | not timed | not timed | 607.52 ± 21.9% | | 0.99 | 4.55 | 0.97 |
| unicode/compile/negated-class-matches-codepoint | 1 | 298.62 ± 10.3% | not timed | not timed | 41.13 ± 2.7% | 1073.70 ± 20.6% | not timed | not timed | 311.33 ± 2.0% | | 0.96 | 7.26 | 0.28 |
| wild/bibleref/compile | 3 | 4.43 ± 14.5% | not timed | not timed | 1.90 ± 3.0% | 29.71 ± 5.8% | not timed | not timed | 4.91 ± 12.7% | | 0.90 | 2.33 | 0.15 |
| wild/url/compile | 1 | 0.51 ± 9.3% | not timed | not timed | 0.17 ± 32.5% | 0.37 ± 19.5% | not timed | not timed | 0.51 ± 9.0% | | 1.00 | 3.07 | 1.37 |

