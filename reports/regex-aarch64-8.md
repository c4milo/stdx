# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261207.209.1 |
| CPU model | Neoverse-V3 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/49892012034 |
| Date | 2026-12-16 |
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
| literal: a word | 217 | 21845.65 ± 0.1% | 12581.81 ± 0.1% | 34.57 ± 0.2% | 19110.38 ± 0.3% | 12284.05 ± 2.4% | 20.14 ± 0.2% | 122.60 ± 0.2% | 21829.32 ± 0.1% | 1.74 | 1.00 | 1.14 | 1.78 |
| literal: a word that is not there | 0 | 24660.19 ± 0.1% | 11889.18 ± 0.2% | 34.16 ± 0.1% | 20377.27 ± 0.3% | 28740.75 ± 0.2% | 19.92 ± 0.0% | 117.61 ± 0.3% | 24656.54 ± 0.1% | 2.07 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7119.04 ± 1.3% | 2178.30 ± 1.2% | 18.00 ± 0.5% | 3835.33 ± 0.2% | 28.27 ± 3.4% | 5.98 ± 0.1% | 8.36 ± 5.1% | 7106.38 ± 0.5% | 3.27 | 1.00 | 1.86 | 251.83 |
| literal: a word in any case | 217 | 14271.41 ± 0.1% | 2371.11 ± 3.8% | 25.67 ± 0.4% | 3839.98 ± 0.2% | 55.88 ± 1.7% | refused | differs | 14276.56 ± 0.1% | 6.02 | 1.00 | 3.72 | 255.38 |
| literal: an href attribute | 33 | 19110.78 ± 0.1% | 626.56 ± 0.5% | 32.90 ± 0.4% | 18160.10 ± 0.1% | 2261.02 ± 5.4% | 15.24 ± 0.3% | 109.49 ± 0.2% | 19113.37 ± 0.1% | 30.50 | 1.00 | 1.05 | 8.45 |
| literal: a word, second text | 123 | 22801.06 ± 0.1% | 6813.37 ± 2.5% | 34.61 ± 0.3% | 18934.19 ± 0.1% | 9580.96 ± 1.4% | 23.27 ± 0.1% | 106.91 ± 1.5% | 22803.22 ± 0.4% | 3.35 | 1.00 | 1.20 | 2.38 |
| class: two capitalized words | 1331 | 1272.35 ± 0.5% | 626.65 ± 0.2% | 32.79 ± 0.1% | 569.54 ± 0.4% | 51.40 ± 9.0% | 17.01 ± 0.3% | 96.89 ± 0.9% | 1274.81 ± 1.0% | 2.03 | 1.00 | 2.23 | 24.75 |
| class: a word that ends in ing | 3399 | 594.19 ± 0.4% | 593.47 ± 0.3% | 23.27 ± 0.5% | 533.37 ± 0.3% | 37.57 ± 3.4% | 9.31 ± 0.1% | 27.81 ± 1.2% | 596.43 ± 0.7% | 1.00 | 1.00 | 1.11 | 15.81 |
| class: a word in capitals | 2332 | 1788.13 ± 0.9% | 622.59 ± 0.7% | 33.72 ± 0.2% | 556.91 ± 0.5% | 55.09 ± 5.2% | 19.55 ± 0.2% | 117.68 ± 1.1% | 1796.18 ± 1.1% | 2.87 | 1.00 | 3.21 | 32.46 |
| class: a number | 8288 | 3516.10 ± 0.3% | 844.98 ± 0.3% | 34.18 ± 0.2% | 1941.75 ± 0.2% | 49.14 ± 15.8% | 0.64 ± 0.0% | 83.22 ± 1.0% | 3521.99 ± 1.1% | 4.16 | 1.00 | 1.81 | 71.56 |
| class: two capitalized words, second text | 5359 | 544.48 ± 1.2% | 546.12 ± 0.5% | 29.99 ± 0.1% | 478.01 ± 0.1% | 43.98 ± 14.7% | 19.47 ± 0.2% | 89.23 ± 0.8% | 546.47 ± 2.0% | 1.00 | 1.00 | 1.14 | 12.38 |
| other: a word between two words | 6104 | 796.13 ± 0.2% | 627.40 ± 0.4% | 29.97 ± 0.1% | 781.39 ± 0.7% | 137.77 ± 12.2% | 12.97 ± 0.2% | 98.25 ± 0.1% | 797.20 ± 1.1% | 1.27 | 1.00 | 1.02 | 5.78 |
| other: a number before a unit, second text | 1481 | 7714.80 ± 0.7% | 1400.68 ± 0.3% | 32.95 ± 0.2% | 7467.19 ± 0.5% | 52.20 ± 8.2% | 20.85 ± 0.2% | 92.91 ± 1.3% | 7670.80 ± 1.6% | 5.51 | 1.01 | 1.03 | 147.79 |
| other: a heading's start tag | 110 | 16173.86 ± 0.2% | 753.36 ± 0.4% | 34.36 ± 0.2% | 1762.50 ± 0.3% | 1614.14 ± 5.8% | 18.55 ± 0.3% | 123.62 ± 0.1% | 16175.24 ± 0.1% | 21.47 | 1.00 | 9.18 | 10.02 |
| other: a whole word | 217 | 18913.91 ± 0.3% | 618.07 ± 0.3% | 33.61 ± 0.2% | 16166.81 ± 0.2% | 65.65 ± 0.2% | 17.39 ± 0.1% | 76.21 ± 0.2% | 18916.70 ± 0.2% | 30.60 | 1.00 | 1.17 | 288.09 |
| other: a line's first word, second text | 3716 | 3474.54 ± 6.6% | 621.29 ± 0.4% | 37.83 ± 0.4% | 2209.41 ± 0.6% | 85.85 ± 3.8% | refused | refused | 3375.10 ± 4.8% | 5.59 | 1.03 | 1.57 | 40.47 |
| other: fourteen octets before an x | 87 | 28692.25 ± 0.2% | 337.60 ± 0.3% | 10.20 ± 0.1% | 4422.58 ± 0.2% | 13.26 ± 0.3% | differs | 25.61 ± 0.4% | 28751.11 ± 0.3% | 84.99 | 1.00 | 6.49 | 2164.48 |
| other: a Greek word | 21815 | 543.97 ± 0.1% | 412.99 ± 0.1% | 47.96 ± 0.4% | 300.76 ± 0.3% | 55.32 ± 10.9% | differs | refused | 545.11 ± 0.4% | 1.32 | 1.00 | 1.81 | 9.83 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.81 ± 0.3% | 33.83 ± 0.3% | 1.31 ± 0.1% | 18.69 ± 0.2% | 3.44 ± 0.3% | differs | 5.79 ± 0.7% | 33.86 ± 0.3% | 1.00 | 1.00 | 1.81 | 9.82 |
| a UUID | 32895 | 28.42 ± 0.1% | 28.45 ± 0.1% | 1.10 ± 0.5% | 14.33 ± 0.3% | 3.50 ± 0.4% | 0.83 ± 0.2% | 4.69 ± 1.0% | 28.28 ± 0.2% | 1.00 | 1.01 | 1.98 | 8.11 |
| an IPv4 address | 33176 | 44.94 ± 0.1% | 44.99 ± 0.5% | 2.96 ± 0.2% | 27.51 ± 0.3% | 8.34 ± 0.1% | differs | 5.79 ± 0.4% | 45.05 ± 0.5% | 1.00 | 1.00 | 1.63 | 5.39 |
| a date and time | 32954 | 39.52 ± 0.6% | 39.57 ± 0.7% | 2.19 ± 0.0% | 20.46 ± 0.2% | 9.21 ± 0.1% | 1.46 ± 0.1% | 9.85 ± 0.5% | 39.55 ± 0.7% | 1.00 | 1.00 | 1.93 | 4.29 |
| a field path | 32606 | 37.79 ± 0.2% | 37.88 ± 0.3% | 1.49 ± 0.1% | 22.11 ± 0.1% | 4.32 ± 0.2% | differs | 3.78 ± 2.3% | 37.81 ± 0.6% | 1.00 | 1.00 | 1.71 | 8.75 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 14.46 ± 0.3% | 14.53 ± 1.8% | 14.59 ± 1.4% | 13.21 ± 0.2% | 6.61 ± 1.1% | 1.09 ± 0.2% | none | 14.55 ± 1.6% | 0.99 | 0.99 | 1.09 | 2.19 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 255.39 ± 0.1% | 255.70 ± 0.5% | 298.14 ± 0.7% | 110.14 ± 0.2% | 287.39 ± 1.4% | 597.74 ± 0.6% | 5210.43 ± 1.2% | 255.76 ± 0.2% | 1.00 | 1.00 | 2.32 | 0.89 |
| a UUID | 62 | 172.63 ± 0.5% | 172.86 ± 0.4% | 191.73 ± 0.4% | 56.02 ± 0.8% | 133.31 ± 1.2% | 213.42 ± 1.5% | 6317.20 ± 4.1% | 172.80 ± 0.3% | 1.00 | 1.00 | 3.08 | 1.29 |
| an IPv4 address | 29 | 515.18 ± 0.8% | 516.85 ± 1.3% | 730.23 ± 0.3% | 95.04 ± 0.2% | 179.73 ± 1.8% | 364.15 ± 0.3% | 10077.04 ± 0.8% | 515.83 ± 0.8% | 1.00 | 1.00 | 5.42 | 2.87 |
| a date and time | 56 | 333.38 ± 0.4% | 334.20 ± 0.8% | 412.41 ± 0.4% | 90.86 ± 0.2% | 188.41 ± 1.6% | 378.77 ± 1.0% | 6998.86 ± 1.7% | 333.11 ± 0.8% | 1.00 | 1.00 | 3.67 | 1.77 |
| a field path | 39 | 252.13 ± 0.3% | 252.55 ± 0.5% | 294.49 ± 0.5% | 101.33 ± 0.3% | 268.82 ± 0.5% | 591.57 ± 1.7% | 6699.18 ± 0.2% | 253.06 ± 0.3% | 1.00 | 1.00 | 2.49 | 0.94 |
| literal: a word | 7 | 706.13 ± 0.4% | 754.34 ± 1.1% | 1285.03 ± 0.3% | 641.92 ± 0.3% | 856.76 ± 5.1% | 1166.82 ± 0.3% | 34698.39 ± 0.3% | 706.36 ± 0.2% | 0.94 | 1.00 | 1.10 | 0.82 |
| literal: a word that is not there | 8 | 667.09 ± 0.9% | 713.28 ± 1.0% | 1186.75 ± 0.1% | 581.07 ± 0.1% | 817.99 ± 1.4% | 1087.80 ± 0.5% | 33655.53 ± 0.2% | 668.73 ± 0.5% | 0.94 | 1.00 | 1.15 | 0.82 |
| literal: one of four words | 26 | 277.57 ± 0.4% | 428.92 ± 0.5% | 564.26 ± 0.1% | 55.61 ± 0.5% | 326.52 ± 0.7% | 410.55 ± 0.3% | 21988.90 ± 1.9% | 277.77 ± 0.4% | 0.65 | 1.00 | 4.99 | 0.85 |
| literal: a word in any case | 11 | 527.12 ± 0.8% | 559.85 ± 0.4% | 816.53 ± 0.3% | 18.30 ± 0.3% | 896.13 ± 0.9% | refused | 30173.59 ± 0.2% | 527.61 ± 0.7% | 0.94 | 1.00 | 28.80 | 0.59 |
| literal: an href attribute | 12 | 369.64 ± 0.4% | 379.93 ± 0.5% | 484.98 ± 0.2% | 44.02 ± 0.7% | 654.05 ± 2.7% | 956.13 ± 1.9% | 26822.29 ± 0.2% | 369.62 ± 0.5% | 0.97 | 1.00 | 8.40 | 0.57 |
| literal: a word, second text | 10 | 607.04 ± 1.7% | 656.26 ± 0.5% | 1036.66 ± 0.9% | 528.47 ± 0.5% | 716.58 ± 1.7% | 980.11 ± 0.5% | 33075.14 ± 0.0% | 608.63 ± 1.0% | 0.93 | 1.00 | 1.15 | 0.85 |
| class: two capitalized words | 23 | 539.25 ± 0.1% | 576.06 ± 1.0% | 845.96 ± 0.1% | 125.49 ± 0.8% | 685.61 ± 0.6% | 904.53 ± 0.6% | 8768.74 ± 0.6% | 540.01 ± 0.1% | 0.94 | 1.00 | 4.30 | 0.79 |
| class: a word that ends in ing | 9 | 655.31 ± 0.3% | 736.22 ± 0.8% | 1283.24 ± 0.2% | 167.45 ± 0.9% | 1006.75 ± 0.6% | 1399.67 ± 1.4% | 21405.62 ± 0.2% | 655.57 ± 0.2% | 0.89 | 1.00 | 3.91 | 0.65 |
| class: a word in capitals | 16 | 612.58 ± 0.3% | 657.27 ± 0.4% | 1087.74 ± 0.2% | 172.70 ± 2.3% | 1000.77 ± 0.8% | 1274.84 ± 1.4% | 11413.94 ± 0.1% | 612.45 ± 0.6% | 0.93 | 1.00 | 3.55 | 0.61 |
| class: a number | 6 | 773.90 ± 1.0% | 846.86 ± 1.2% | 1673.24 ± 0.1% | 47.24 ± 1.4% | 1840.99 ± 0.6% | 2343.36 ± 1.0% | 29720.40 ± 0.3% | 773.33 ± 1.0% | 0.91 | 1.00 | 16.38 | 0.42 |
| class: two capitalized words, second text | 23 | 538.91 ± 0.3% | 577.03 ± 0.3% | 845.96 ± 0.0% | 127.67 ± 1.1% | 683.61 ± 0.7% | 898.71 ± 0.8% | 8783.25 ± 0.3% | 539.55 ± 0.2% | 0.93 | 1.00 | 4.22 | 0.79 |
| other: a word between two words | 13 | 604.20 ± 0.1% | 622.94 ± 1.0% | 954.54 ± 0.1% | 168.73 ± 0.3% | 669.89 ± 0.6% | 997.61 ± 0.5% | 19615.22 ± 0.3% | 604.64 ± 0.3% | 0.97 | 1.00 | 3.58 | 0.90 |
| other: a number before a unit, second text | 15 | 464.81 ± 0.1% | 508.82 ± 0.7% | 725.52 ± 0.2% | 45.34 ± 0.2% | 850.41 ± 0.4% | 1134.70 ± 0.2% | 20926.17 ± 1.2% | 464.84 ± 0.4% | 0.91 | 1.00 | 10.25 | 0.55 |
| other: a heading's start tag | 13 | 391.78 ± 0.1% | 397.83 ± 0.5% | 513.82 ± 0.3% | 42.44 ± 0.4% | 823.16 ± 0.9% | 1078.99 ± 1.2% | 23851.38 ± 0.4% | 392.05 ± 0.1% | 0.98 | 1.00 | 9.23 | 0.48 |
| other: a whole word | 11 | 628.36 ± 0.7% | 664.09 ± 0.6% | 1050.17 ± 0.2% | 152.48 ± 0.2% | 755.71 ± 1.1% | 1005.12 ± 1.0% | 33951.39 ± 0.5% | 627.98 ± 0.4% | 0.95 | 1.00 | 4.12 | 0.83 |
| other: a line's first word, second text | 17 | 617.76 ± 0.6% | 658.72 ± 0.4% | 1070.32 ± 0.2% | 162.97 ± 0.1% | 933.83 ± 1.6% | refused | refused | 619.01 ± 0.6% | 0.94 | 1.00 | 3.79 | 0.66 |
| other: fourteen octets before an x | 16 | 129.60 ± 0.2% | 175.98 ± 0.1% | 201.40 ± 0.1% | 16.07 ± 0.4% | 594.54 ± 1.2% | 506.37 ± 0.6% | 17375.15 ± 2.5% | 129.75 ± 0.2% | 0.74 | 1.00 | 8.06 | 0.22 |
| other: a Greek word | 8 | 546.02 ± 0.6% | 728.90 ± 1.8% | 1311.36 ± 0.9% | 54.10 ± 0.7% | 1827.73 ± 2.0% | 2186.41 ± 0.2% | refused | 545.74 ± 1.1% | 0.75 | 1.00 | 10.09 | 0.30 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22327.16 ± 0.2% | not timed | not timed | 17725.66 ± 0.1% | 3070.36 ± 15.3% | not timed | not timed | 22327.85 ± 0.1% | | 1.00 | 1.26 | 7.27 |
| 01-literal/sherlock-casei-en | 522 | 14030.81 ± 0.3% | not timed | not timed | 3620.09 ± 0.1% | 42.02 ± 8.2% | not timed | not timed | 14039.82 ± 0.2% | | 1.00 | 3.88 | 333.88 |
| 01-literal/sherlock-ru | 724 | 22320.67 ± 0.2% | not timed | not timed | 17936.85 ± 0.1% | 1956.64 ± 7.2% | not timed | not timed | 22315.67 ± 0.1% | | 1.00 | 1.24 | 11.41 |
| 01-literal/sherlock-casei-ru | 746 | 6179.48 ± 0.2% | not timed | not timed | 3404.72 ± 0.3% | 42.40 ± 1.7% | not timed | not timed | 6184.27 ± 0.2% | | 1.00 | 1.81 | 145.74 |
| 01-literal/sherlock-zh | 30 | 22949.44 ± 0.1% | not timed | not timed | 19840.47 ± 0.0% | 3052.49 ± 0.4% | not timed | not timed | 22968.57 ± 0.1% | | 1.00 | 1.16 | 7.52 |
| 02-literal-alternate/sherlock-en | 714 | 6915.32 ± 0.8% | not timed | not timed | 3808.58 ± 0.1% | 22.63 ± 11.5% | not timed | not timed | 6921.27 ± 0.3% | | 1.00 | 1.82 | 305.52 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2552.06 ± 7.2% | not timed | not timed | 797.14 ± 0.7% | 14.26 ± 0.2% | not timed | not timed | 2592.07 ± 5.1% | | 0.98 | 3.20 | 178.95 |
| 02-literal-alternate/sherlock-ru | 899 | 5827.96 ± 0.8% | not timed | not timed | 3190.22 ± 0.8% | 29.85 ± 0.1% | not timed | not timed | 5833.72 ± 0.6% | | 1.00 | 1.83 | 195.27 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2172.53 ± 6.1% | not timed | not timed | 1275.29 ± 0.7% | 11.96 ± 0.4% | not timed | not timed | 2211.24 ± 2.7% | | 0.98 | 1.70 | 181.67 |
| 02-literal-alternate/sherlock-zh | 207 | 7623.28 ± 0.2% | not timed | not timed | 3970.18 ± 0.1% | 41.97 ± 0.3% | not timed | not timed | 7629.49 ± 0.2% | | 1.00 | 1.92 | 181.64 |
| 03-date/ascii | 111817 | 142.68 ± 1.6% | not timed | not timed | 106.54 ± 0.2% | 0.31 ± 8.4% | not timed | not timed | 143.21 ± 1.4% | | 1.00 | 1.34 | 466.92 |
| 04-ruff-noqa/real | 84 | 545.33 ± 0.2% | not timed | not timed | 514.24 ± 0.3% | 23.99 ± 0.6% | not timed | not timed | 545.69 ± 0.1% | | 1.00 | 1.06 | 22.73 |
| 04-ruff-noqa/tweaked | 44 | 1039.03 ± 0.4% | not timed | not timed | 512.87 ± 0.3% | 459.65 ± 1.4% | not timed | not timed | 1039.96 ± 0.3% | | 1.00 | 2.03 | 2.26 |
| 05-lexer-veryl/single | 124800 | 6.43 ± 1.0% | not timed | not timed | 6.48 ± 0.2% | 0.30 ± 5.9% | not timed | not timed | 6.25 ± 1.7% | | 1.03 | 0.99 | 21.18 |
| 06-cloud-flare-redos/original | 107 | 472.27 ± 0.1% | not timed | not timed | 233.11 ± 0.1% | 29.23 ± 0.3% | not timed | not timed | 470.79 ± 0.3% | | 1.00 | 2.03 | 16.15 |
| 06-cloud-flare-redos/simplified-short | 102 | 472.27 ± 0.3% | not timed | not timed | 239.63 ± 0.0% | 31.32 ± 0.3% | not timed | not timed | 470.50 ± 0.1% | | 1.00 | 1.97 | 15.08 |
| 06-cloud-flare-redos/simplified-long | 10000 | 579.09 ± 0.1% | not timed | not timed | 265.04 ± 0.1% | 32.96 ± 0.1% | not timed | not timed | 579.63 ± 0.2% | | 1.00 | 2.18 | 17.57 |
| 07-unicode-character-data/parse-line | 558784 | 292.72 ± 0.7% | not timed | not timed | 202.95 ± 0.2% | 57.15 ± 9.5% | not timed | not timed | 293.88 ± 1.4% | | 1.00 | 1.44 | 5.12 |
| 08-words/all-english | 56691 | 144.10 ± 1.1% | not timed | not timed | 87.20 ± 0.5% | 18.26 ± 14.0% | not timed | not timed | 144.98 ± 1.1% | | 0.99 | 1.65 | 7.89 |
| 08-words/long-english | 839 | 639.44 ± 0.3% | not timed | not timed | 578.92 ± 0.4% | 42.48 ± 0.5% | not timed | not timed | 640.76 ± 0.3% | | 1.00 | 1.10 | 15.05 |
| 09-aws-keys/full | 0 | 1086.48 ± 5.5% | not timed | not timed | 555.64 ± 0.4% | 77.30 ± 3.3% | not timed | not timed | 1088.15 ± 0.5% | | 1.00 | 1.96 | 14.06 |
| 09-aws-keys/quick | 0 | 1254.33 ± 0.1% | not timed | not timed | 1079.75 ± 0.5% | 536.02 ± 16.3% | not timed | not timed | 1256.19 ± 0.2% | | 1.00 | 1.16 | 2.34 |
| 10-bounded-repeat/letters-en | 1833 | 687.43 ± 2.3% | not timed | not timed | 581.91 ± 1.1% | 27.11 ± 0.2% | not timed | not timed | 688.55 ± 1.2% | | 1.00 | 1.18 | 25.36 |
| 10-bounded-repeat/letters-ru | 3475 | 569.77 ± 3.1% | not timed | not timed | 530.11 ± 6.2% | 29.44 ± 14.6% | not timed | not timed | 570.23 ± 1.8% | | 1.00 | 1.07 | 19.35 |
| 10-bounded-repeat/context | 53 | 136.16 ± 2.5% | not timed | not timed | 80.63 ± 0.6% | 26.54 ± 0.5% | not timed | not timed | 136.54 ± 2.2% | | 1.00 | 1.69 | 5.13 |
| 10-bounded-repeat/capitals | 11 | 653.43 ± 14.2% | not timed | not timed | 596.77 ± 0.5% | 46.45 ± 0.2% | not timed | not timed | 657.05 ± 18.7% | | 0.99 | 1.09 | 14.07 |
| 11-unstructured-to-json/extract | 600 | 114.08 ± 0.6% | not timed | not timed | 85.59 ± 0.2% | 58.92 ± 0.4% | not timed | not timed | 114.17 ± 0.3% | | 1.00 | 1.33 | 1.94 |
| 12-dictionary/single | 1 | 581.76 ± 1.9% | not timed | not timed | 547.23 ± 0.1% | 0.59 ± 0.3% | not timed | not timed | 585.12 ± 1.5% | | 0.99 | 1.06 | 985.00 |
| 14-quadratic/1x | 100 | 33.07 ± 0.5% | not timed | not timed | 12.38 ± 0.1% | 1.19 ± 0.6% | not timed | not timed | 33.27 ± 0.3% | | 0.99 | 2.67 | 27.89 |
| 14-quadratic/2x | 200 | 30.18 ± 0.9% | not timed | not timed | 6.15 ± 0.0% | 0.64 ± 0.4% | not timed | not timed | 30.44 ± 1.6% | | 0.99 | 4.90 | 47.28 |
| 14-quadratic/10x | 1000 | 17.60 ± 1.7% | not timed | not timed | 1.21 ± 0.1% | 0.14 ± 0.8% | not timed | not timed | 17.63 ± 0.3% | | 1.00 | 14.54 | 129.61 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.38 ± 0.4% | not timed | not timed | 0.39 ± 0.4% | 0.75 ± 2.4% | not timed | not timed | 1.38 ± 0.4% | | 1.01 | 3.52 | 1.85 |
| 04-ruff-noqa/compile-real | 1 | 119.63 ± 0.8% | not timed | not timed | 16.27 ± 0.5% | 191.92 ± 2.9% | not timed | not timed | 119.86 ± 0.1% | | 1.00 | 7.35 | 0.62 |
| 05-lexer-veryl/compile-single | 1 | 17.32 ± 0.9% | not timed | not timed | 3.10 ± 0.6% | 9.06 ± 1.3% | not timed | not timed | 17.25 ± 1.1% | | 1.00 | 5.58 | 1.91 |
| 07-unicode-character-data/compile | 1 | 139.10 ± 0.9% | not timed | not timed | 32.30 ± 0.3% | 50.01 ± 2.4% | not timed | not timed | 138.78 ± 0.5% | | 1.00 | 4.31 | 2.78 |
| 09-aws-keys/compile-full | 1 | 67.48 ± 1.2% | not timed | not timed | 9.66 ± 0.6% | 32.03 ± 2.4% | not timed | not timed | 67.66 ± 0.3% | | 1.00 | 6.98 | 2.11 |
| 09-aws-keys/compile-quick | 1 | 224.76 ± 0.3% | not timed | not timed | 58.13 ± 0.3% | 182.10 ± 3.1% | not timed | not timed | 224.62 ± 0.7% | | 1.00 | 3.87 | 1.23 |
| 10-bounded-repeat/compile-context | 1 | 83.68 ± 0.2% | not timed | not timed | 12.56 ± 0.3% | 21.75 ± 0.9% | not timed | not timed | 83.85 ± 0.2% | | 1.00 | 6.66 | 3.85 |
| 10-bounded-repeat/compile-capitals | 1 | 101.56 ± 0.5% | not timed | not timed | 9.19 ± 0.5% | 31.53 ± 2.7% | not timed | not timed | 101.40 ± 1.7% | | 1.00 | 11.06 | 3.22 |
| 11-unstructured-to-json/compile | 1 | 210.02 ± 1.2% | not timed | not timed | 50.72 ± 0.3% | 94.71 ± 1.4% | not timed | not timed | 210.12 ± 1.0% | | 1.00 | 4.14 | 2.22 |
| 12-dictionary/compile-single | 1 | 0.40 ± 1.2% | not timed | not timed | 0.08 ± 12.8% | 0.12 ± 20.1% | not timed | not timed | 0.40 ± 1.2% | | 1.00 | 5.13 | 3.43 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.75 ± 0.9% | not timed | not timed | 8.37 ± 0.3% | 0.83 ± 26.3% | not timed | not timed | 9.73 ± 1.0% | | 1.00 | 1.16 | 11.77 |
| dictionary/search/english-10 | 690 | 466.04 ± 6.6% | not timed | not timed | 195.97 ± 2.3% | 0.01 ± 0.3% | not timed | not timed | 467.27 ± 6.7% | | 1.00 | 2.38 | 39157.48 |
| dictionary/search/english-15 | 15 | 584.30 ± 1.5% | not timed | not timed | 542.25 ± 0.4% | 0.55 ± 0.1% | not timed | not timed | 587.42 ± 1.6% | | 0.99 | 1.08 | 1057.91 |
| folly/awyer-inn-busted | 1 | 32949.84 ± 0.3% | not timed | not timed | 149.16 ± 0.1% | 58.55 ± 0.1% | not timed | not timed | 32988.25 ± 0.9% | | 1.00 | 220.90 | 562.79 |
| folly/literal-never-match-rare | 0 | 24555.38 ± 0.4% | not timed | not timed | 20327.27 ± 0.2% | 38766.32 ± 0.7% | not timed | not timed | 24583.91 ± 0.9% | | 1.00 | 1.21 | 0.63 |
| folly/literal-never-match-frequent | 0 | 14953.86 ± 9.0% | not timed | not timed | 20277.01 ± 0.4% | 2019.51 ± 2.0% | not timed | not timed | 15072.59 ± 7.5% | | 0.99 | 0.74 | 7.40 |
| folly/literal-never-match-tricksy | 1 | 11223.25 ± 0.1% | not timed | not timed | 5895.16 ± 0.7% | 2902.90 ± 0.2% | not timed | not timed | 11227.46 ± 0.1% | | 1.00 | 1.90 | 3.87 |
| grep/every-line | 239963 | 1494.84 ± 3.3% | not timed | not timed | 1035.69 ± 0.0% | 432.24 ± 15.8% | not timed | not timed | 1499.64 ± 2.1% | | 1.00 | 1.44 | 3.46 |
| grep/long-words-ascii | 5073 | 585.16 ± 0.2% | not timed | not timed | 494.23 ± 0.8% | 59.61 ± 6.7% | not timed | not timed | 584.57 ± 0.2% | | 1.00 | 1.18 | 9.82 |
| imported/leipzig/twain | 811 | 22511.49 ± 1.0% | not timed | not timed | 19786.35 ± 0.5% | 12339.19 ± 3.8% | not timed | not timed | 22543.35 ± 3.5% | | 1.00 | 1.14 | 1.82 |
| imported/leipzig/twain-insensitive | 965 | 10109.39 ± 5.0% | not timed | not timed | 3987.91 ± 1.8% | 50.98 ± 0.1% | not timed | not timed | 10123.26 ± 4.5% | | 1.00 | 2.54 | 198.29 |
| imported/leipzig/shing | 1540 | 17235.31 ± 6.5% | not timed | not timed | 14346.08 ± 1.1% | 44.44 ± 3.2% | not timed | not timed | 17728.94 ± 8.7% | | 0.97 | 1.20 | 387.83 |
| imported/leipzig/huck-saw | 262 | 7711.53 ± 4.8% | not timed | not timed | 5292.99 ± 0.4% | 43.18 ± 0.2% | not timed | not timed | 7969.65 ± 3.0% | | 0.97 | 1.46 | 178.58 |
| imported/leipzig/word-ending-nn | 262 | 620.50 ± 0.9% | not timed | not timed | 593.72 ± 0.8% | 33.56 ± 0.3% | not timed | not timed | 622.68 ± 0.5% | | 1.00 | 1.05 | 18.49 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11463.08 ± 0.4% | not timed | not timed | 4672.53 ± 0.4% | 14.33 ± 0.2% | not timed | not timed | 11555.39 ± 1.7% | | 0.99 | 2.45 | 799.95 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7524.88 ± 2.0% | not timed | not timed | 5138.40 ± 3.2% | 22.00 ± 5.0% | not timed | not timed | 7638.72 ± 4.6% | | 0.99 | 1.46 | 342.07 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4044.65 ± 3.4% | not timed | not timed | 506.37 ± 0.8% | 14.21 ± 0.1% | not timed | not timed | 4067.07 ± 2.6% | | 0.99 | 7.99 | 284.57 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7070.42 ± 2.3% | not timed | not timed | 593.70 ± 1.1% | 14.69 ± 0.1% | not timed | not timed | 7089.10 ± 7.5% | | 1.00 | 11.91 | 481.20 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6931.05 ± 3.6% | not timed | not timed | 593.81 ± 1.1% | 12.04 ± 0.6% | not timed | not timed | 7112.28 ± 3.3% | | 0.97 | 11.67 | 575.90 |
| imported/leipzig/tom-river | 2 | 6369.76 ± 3.6% | not timed | not timed | 4982.09 ± 1.1% | 41.39 ± 0.1% | not timed | not timed | 6446.13 ± 1.8% | | 0.99 | 1.28 | 153.90 |
| imported/leipzig/ing | 78424 | 610.21 ± 1.1% | not timed | not timed | 550.81 ± 0.5% | 35.58 ± 3.9% | not timed | not timed | 609.73 ± 0.9% | | 1.00 | 1.11 | 17.15 |
| imported/leipzig/ing-whitespace | 55248 | 1980.66 ± 2.1% | not timed | not timed | 2229.24 ± 0.5% | 27.04 ± 3.6% | not timed | not timed | 1985.13 ± 1.2% | | 1.00 | 0.89 | 73.25 |
| imported/leipzig/awyer-inn | 209 | 6079.27 ± 3.8% | not timed | not timed | 4027.46 ± 3.0% | 29.88 ± 0.0% | not timed | not timed | 6151.62 ± 1.8% | | 0.99 | 1.51 | 203.48 |
| imported/leipzig/quotes-bounded | 8886 | 2535.65 ± 1.2% | not timed | not timed | 3055.20 ± 1.1% | 48.93 ± 0.3% | not timed | not timed | 2547.19 ± 1.4% | | 1.00 | 0.83 | 51.82 |
| imported/leipzig/non-ascii-alternate | 2 | 11922.47 ± 3.9% | not timed | not timed | 5358.36 ± 1.0% | 67.50 ± 0.4% | not timed | not timed | 12264.95 ± 3.0% | | 0.97 | 2.23 | 176.63 |
| imported/leipzig/math-symbols | 69 | 2668.35 ± 2.1% | not timed | not timed | 596.00 ± 0.5% | 46.80 ± 0.6% | not timed | not timed | 2677.60 ± 3.8% | | 1.00 | 4.48 | 57.01 |
| imported/leipzig/bounded-strings-ending-z | 0 | 605.24 ± 0.2% | not timed | not timed | 594.05 ± 0.5% | 30.61 ± 0.1% | not timed | not timed | 616.86 ± 1.1% | | 0.98 | 1.02 | 19.77 |
| imported/lh3lh3-reb/uri | 17549 | 1201.89 ± 0.3% | not timed | not timed | 1196.13 ± 0.1% | 35.50 ± 2.1% | not timed | not timed | 1201.21 ± 0.3% | | 1.00 | 1.00 | 33.85 |
| imported/lh3lh3-reb/email | 15057 | 1610.58 ± 0.2% | not timed | not timed | 1245.81 ± 0.3% | 39.58 ± 2.5% | not timed | not timed | 1612.88 ± 0.8% | | 1.00 | 1.29 | 40.70 |
| imported/lh3lh3-reb/date | 668 | 1313.22 ± 0.7% | not timed | not timed | 1107.42 ± 0.1% | 61.36 ± 3.9% | not timed | not timed | 1314.79 ± 0.7% | | 1.00 | 1.19 | 21.40 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 763.31 ± 0.2% | not timed | not timed | 438.24 ± 0.3% | 20.02 ± 1.4% | not timed | not timed | 762.77 ± 0.1% | | 1.00 | 1.74 | 38.13 |
| imported/mariomka/email | 92 | 31575.01 ± 3.2% | not timed | not timed | 33377.70 ± 0.9% | 42.37 ± 0.2% | not timed | not timed | 32173.03 ± 2.4% | | 0.98 | 0.95 | 745.28 |
| imported/mariomka/uri | 5301 | 6204.96 ± 0.6% | not timed | not timed | 6416.01 ± 0.6% | 42.68 ± 0.1% | not timed | not timed | 6236.36 ± 1.2% | | 0.99 | 0.97 | 145.38 |
| imported/mariomka/ip | 5 | 2900.87 ± 3.5% | not timed | not timed | 3061.19 ± 0.8% | 27.57 ± 0.5% | not timed | not timed | 2896.50 ± 5.2% | | 1.00 | 0.95 | 105.23 |
| imported/rsc/no-exponential | 0 | 824.16 ± 0.3% | not timed | not timed | 374.85 ± 0.1% | 29.62 ± 0.5% | not timed | not timed | 827.84 ± 0.2% | | 1.00 | 2.20 | 27.83 |
| imported/rsc/literal | 1 | 3038.82 ± 6.7% | not timed | not timed | 1756.87 ± 0.3% | 259.74 ± 11.5% | not timed | not timed | 3049.85 ± 4.9% | | 1.00 | 1.73 | 11.70 |
| imported/rsc/not-literal | 2 | 1182.80 ± 1.3% | not timed | not timed | 978.89 ± 0.3% | 59.09 ± 10.6% | not timed | not timed | 1187.20 ± 0.7% | | 1.00 | 1.21 | 20.02 |
| imported/rsc/match-class | 1 | 2310.01 ± 0.2% | not timed | not timed | 2182.27 ± 0.1% | 76.23 ± 2.8% | not timed | not timed | 2311.46 ± 5.5% | | 1.00 | 1.06 | 30.30 |
| imported/rsc/match-class-in-range | 1 | 2320.56 ± 0.3% | not timed | not timed | 2746.20 ± 0.2% | 77.86 ± 8.7% | not timed | not timed | 2290.56 ± 1.5% | | 1.01 | 0.85 | 29.80 |
| imported/rsc/match-class-unicode | 1 | 596.95 ± 0.4% | not timed | not timed | 512.34 ± 0.2% | 86.49 ± 0.3% | not timed | not timed | 595.72 ± 0.7% | | 1.00 | 1.17 | 6.90 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1893.23 ± 0.2% | not timed | not timed | 1010.44 ± 0.2% | 310.01 ± 0.7% | not timed | not timed | 1892.00 ± 0.2% | | 1.00 | 1.87 | 6.11 |
| imported/rsc/anchored-literal-long-non-match | 0 | 28300.69 ± 0.2% | not timed | not timed | 15221.09 ± 0.0% | 4639.01 ± 0.9% | not timed | not timed | 28488.10 ± 0.1% | | 0.99 | 1.86 | 6.10 |
| imported/rsc/anchored-literal-short-match | 4 | 931.98 ± 2.8% | not timed | not timed | 515.48 ± 0.1% | 107.11 ± 4.3% | not timed | not timed | 961.89 ± 10.7% | | 0.97 | 1.81 | 8.70 |
| imported/rsc/anchored-literal-long-match | 4 | 13901.66 ± 2.5% | not timed | not timed | 7745.64 ± 0.0% | 1595.29 ± 1.8% | not timed | not timed | 14465.25 ± 11.6% | | 0.96 | 1.79 | 8.71 |
| imported/rsc/one-pass-short | 17 | 520.87 ± 7.1% | not timed | not timed | 238.16 ± 0.2% | 40.79 ± 13.9% | not timed | not timed | 527.82 ± 0.2% | | 0.99 | 2.19 | 12.77 |
| imported/rsc/one-pass-short-not | 17 | 308.81 ± 1.8% | not timed | not timed | 254.78 ± 0.7% | 39.75 ± 14.7% | not timed | not timed | 310.57 ± 8.3% | | 0.99 | 1.21 | 7.77 |
| imported/rsc/one-pass-long-prefix | 26 | 485.85 ± 1.6% | not timed | not timed | 294.37 ± 0.1% | 126.80 ± 10.2% | not timed | not timed | 486.79 ± 6.0% | | 1.00 | 1.65 | 3.83 |
| imported/rsc/one-pass-long-prefix-not | 26 | 482.77 ± 2.1% | not timed | not timed | 292.34 ± 0.2% | 87.21 ± 12.7% | not timed | not timed | 479.21 ± 1.6% | | 1.01 | 1.65 | 5.54 |
| imported/rsc/long-needle1 | 31 | 24570.81 ± 0.0% | not timed | not timed | 20301.51 ± 0.1% | 5.07 ± 0.4% | not timed | not timed | 24579.13 ± 0.1% | | 1.00 | 1.21 | 4847.79 |
| imported/rsc/long-needle2 | 31 | 24573.47 ± 0.1% | not timed | not timed | 297.86 ± 0.2% | 5.07 ± 0.4% | not timed | not timed | 24577.91 ± 0.1% | | 1.00 | 82.50 | 4849.11 |
| imported/rsc/easy0-32 | 26 | 1857.45 ± 2.0% | not timed | not timed | 1825.27 ± 0.0% | 184.13 ± 8.9% | not timed | not timed | 1833.34 ± 1.4% | | 1.01 | 1.02 | 10.09 |
| imported/rsc/easy0-1k | 26 | 16004.19 ± 1.6% | not timed | not timed | 13666.03 ± 0.1% | 2762.63 ± 16.3% | not timed | not timed | 16015.52 ± 1.2% | | 1.00 | 1.17 | 5.79 |
| imported/rsc/easy0-32k | 26 | 24337.27 ± 0.1% | not timed | not timed | 20112.02 ± 0.0% | 21986.88 ± 0.2% | not timed | not timed | 24337.75 ± 0.0% | | 1.00 | 1.21 | 1.11 |
| imported/rsc/easy0-1mb | 26 | 24735.00 ± 0.1% | not timed | not timed | 20411.62 ± 0.0% | 39515.81 ± 0.1% | not timed | not timed | 24736.33 ± 0.1% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 898.41 ± 8.6% | not timed | not timed | 696.18 ± 0.2% | 187.17 ± 12.2% | not timed | not timed | 902.52 ± 7.6% | | 1.00 | 1.29 | 4.80 |
| imported/rsc/easy1-1k | 19 | 18461.45 ± 1.7% | not timed | not timed | 14276.77 ± 0.1% | 3010.87 ± 19.5% | not timed | not timed | 18441.72 ± 1.7% | | 1.00 | 1.29 | 6.13 |
| imported/rsc/easy1-32k | 19 | 577762.12 ± 2.0% | not timed | not timed | 445664.85 ± 0.5% | 23595.53 ± 16.9% | not timed | not timed | 573755.62 ± 0.1% | | 1.01 | 1.30 | 24.49 |
| imported/rsc/easy1-1mb | 19 | 18584564.81 ± 0.5% | not timed | not timed | 14286499.29 ± 0.2% | 39593.67 ± 0.1% | not timed | not timed | 18520185.15 ± 0.1% | | 1.00 | 1.30 | 469.38 |
| imported/rsc/medium-32 | 27 | 811.09 ± 0.8% | not timed | not timed | 681.90 ± 0.1% | 90.54 ± 6.1% | not timed | not timed | 817.70 ± 0.4% | | 0.99 | 1.19 | 8.96 |
| imported/rsc/medium-1k | 27 | 14554.02 ± 0.4% | not timed | not timed | 12021.58 ± 0.2% | 91.91 ± 0.4% | not timed | not timed | 14640.72 ± 0.8% | | 0.99 | 1.21 | 158.36 |
| imported/rsc/medium-32k | 27 | 452658.75 ± 0.2% | not timed | not timed | 374945.32 ± 0.1% | 64.24 ± 0.2% | not timed | not timed | 455484.40 ± 0.2% | | 0.99 | 1.21 | 7046.36 |
| imported/rsc/medium-1mb | 27 | 14476934.22 ± 0.1% | not timed | not timed | 12076325.20 ± 0.1% | 64.50 ± 0.1% | not timed | not timed | 14670946.06 ± 1.3% | | 0.99 | 1.20 | 224458.28 |
| imported/rsc/hard-32 | 58 | 432.01 ± 0.2% | not timed | not timed | 409.11 ± 0.1% | 63.37 ± 8.4% | not timed | not timed | 436.09 ± 1.7% | | 0.99 | 1.06 | 6.82 |
| imported/rsc/hard-1k | 27 | 13867.23 ± 0.5% | not timed | not timed | 12187.47 ± 0.3% | 52.39 ± 0.2% | not timed | not timed | 14074.86 ± 0.5% | | 0.99 | 1.14 | 264.71 |
| imported/rsc/hard-32k | 27 | 432750.40 ± 0.2% | not timed | not timed | 379328.41 ± 0.0% | 39.20 ± 0.1% | not timed | not timed | 438054.78 ± 0.6% | | 0.99 | 1.14 | 11038.60 |
| imported/rsc/hard-1mb | 51 | 8613273.59 ± 0.3% | not timed | not timed | 8075998.85 ± 0.0% | 39.21 ± 0.0% | not timed | not timed | 8674859.23 ± 0.3% | | 0.99 | 1.07 | 219671.21 |
| imported/rsc/reallyhard0-32 | 58 | 296.76 ± 7.7% | not timed | not timed | 256.65 ± 0.1% | 62.74 ± 2.6% | not timed | not timed | 295.52 ± 0.4% | | 1.00 | 1.16 | 4.73 |
| imported/rsc/reallyhard0-1k | 27 | 615.88 ± 0.5% | not timed | not timed | 577.57 ± 0.0% | 52.13 ± 0.3% | not timed | not timed | 607.65 ± 0.6% | | 1.01 | 1.07 | 11.81 |
| imported/rsc/reallyhard0-32k | 27 | 625.14 ± 0.5% | not timed | not timed | 593.67 ± 0.1% | 39.22 ± 0.2% | not timed | not timed | 621.04 ± 0.4% | | 1.01 | 1.05 | 15.94 |
| imported/rsc/reallyhard0-1mb | 51 | 620.01 ± 0.1% | not timed | not timed | 599.14 ± 0.3% | 39.23 ± 0.1% | not timed | not timed | 614.56 ± 0.1% | | 1.01 | 1.03 | 15.81 |
| imported/rsc/reallyreallyhard0-32 | 47 | 331.47 ± 1.3% | not timed | not timed | 219.68 ± 0.1% | 80.27 ± 8.1% | not timed | not timed | 333.58 ± 0.7% | | 0.99 | 1.51 | 4.13 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8064.17 ± 0.4% | not timed | not timed | 6854.18 ± 1.3% | 44.24 ± 0.3% | not timed | not timed | 8084.69 ± 0.2% | | 1.00 | 1.18 | 182.28 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23166.95 ± 0.1% | not timed | not timed | 19228.79 ± 0.1% | 33.25 ± 0.1% | not timed | not timed | 23242.64 ± 0.1% | | 1.00 | 1.20 | 696.74 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24659.30 ± 0.1% | not timed | not timed | 20332.47 ± 0.1% | 33.32 ± 0.1% | not timed | not timed | 24666.04 ± 0.1% | | 1.00 | 1.21 | 740.08 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 331.75 ± 1.5% | not timed | not timed | 241.48 ± 0.1% | 79.39 ± 9.4% | not timed | not timed | 331.22 ± 1.4% | | 1.00 | 1.37 | 4.18 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6923.80 ± 0.1% | not timed | not timed | 7278.37 ± 0.0% | 44.30 ± 0.2% | not timed | not timed | 6581.27 ± 0.1% | | 1.05 | 0.95 | 156.29 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22874.03 ± 0.1% | not timed | not timed | 19262.50 ± 0.0% | 33.25 ± 0.1% | not timed | not timed | 22882.48 ± 0.0% | | 1.00 | 1.19 | 687.91 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24617.12 ± 0.0% | not timed | not timed | 20320.72 ± 0.1% | 33.32 ± 0.1% | not timed | not timed | 24616.19 ± 0.0% | | 1.00 | 1.21 | 738.83 |
| imported/sherlock/name-sherlock | 776 | 22061.92 ± 4.2% | not timed | not timed | 19083.08 ± 0.2% | 11674.50 ± 23.3% | not timed | not timed | 22390.31 ± 2.1% | | 0.99 | 1.16 | 1.89 |
| imported/sherlock/name-holmes | 2766 | 16320.49 ± 1.2% | not timed | not timed | 16523.30 ± 0.3% | 3926.48 ± 2.0% | not timed | not timed | 16490.52 ± 1.2% | | 0.99 | 0.99 | 4.16 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22498.96 ± 1.6% | not timed | not timed | 19153.34 ± 0.1% | 10242.88 ± 24.8% | not timed | not timed | 22506.01 ± 1.7% | | 1.00 | 1.17 | 2.20 |
| imported/sherlock/name-sherlock-casei | 816 | 15191.59 ± 0.1% | not timed | not timed | 3867.43 ± 0.1% | 42.11 ± 0.1% | not timed | not timed | 15193.13 ± 0.0% | | 1.00 | 3.93 | 360.78 |
| imported/sherlock/name-holmes-casei | 2802 | 10716.31 ± 0.1% | not timed | not timed | 3302.95 ± 0.2% | 52.96 ± 0.7% | not timed | not timed | 10718.06 ± 0.1% | | 1.00 | 3.24 | 202.35 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12926.96 ± 0.1% | not timed | not timed | 3830.70 ± 0.1% | 42.03 ± 0.1% | not timed | not timed | 12935.38 ± 0.0% | | 1.00 | 3.37 | 307.58 |
| imported/sherlock/name-whitespace | 1461 | 17976.24 ± 1.3% | not timed | not timed | 15978.56 ± 0.1% | 8421.60 ± 17.5% | not timed | not timed | 17848.61 ± 1.4% | | 1.01 | 1.13 | 2.13 |
| imported/sherlock/name-alt1 | 1142 | 11452.52 ± 1.9% | not timed | not timed | 19768.47 ± 0.3% | 5647.08 ± 34.6% | not timed | not timed | 11462.61 ± 0.6% | | 1.00 | 0.58 | 2.03 |
| imported/sherlock/name-alt2 | 3542 | 9729.91 ± 0.0% | not timed | not timed | 3706.81 ± 0.1% | 42.94 ± 0.2% | not timed | not timed | 9728.50 ± 0.1% | | 1.00 | 2.62 | 226.60 |
| imported/sherlock/name-alt3 | 4507 | 6510.89 ± 0.3% | not timed | not timed | 3611.15 ± 0.1% | 13.44 ± 0.1% | not timed | not timed | 6516.85 ± 0.2% | | 1.00 | 1.80 | 484.59 |
| imported/sherlock/name-alt3-casei | 4593 | 2086.79 ± 10.0% | not timed | not timed | 333.28 ± 0.4% | 8.38 ± 2.7% | not timed | not timed | 2067.47 ± 7.3% | | 1.01 | 6.26 | 248.96 |
| imported/sherlock/name-alt4 | 3686 | 7289.25 ± 0.2% | not timed | not timed | 3922.45 ± 0.1% | 42.81 ± 0.4% | not timed | not timed | 7298.22 ± 0.3% | | 1.00 | 1.86 | 170.27 |
| imported/sherlock/name-alt4-casei | 4254 | 4061.26 ± 3.2% | not timed | not timed | 2863.64 ± 0.3% | 25.33 ± 15.2% | not timed | not timed | 4062.14 ± 2.3% | | 1.00 | 1.42 | 160.32 |
| imported/sherlock/name-alt5 | 4028 | 6824.17 ± 0.1% | not timed | not timed | 3666.41 ± 0.1% | 28.43 ± 5.0% | not timed | not timed | 6825.68 ± 0.1% | | 1.00 | 1.86 | 240.08 |
| imported/sherlock/name-alt5-casei | 4104 | 5022.38 ± 2.1% | not timed | not timed | 2409.93 ± 0.3% | 18.31 ± 0.4% | not timed | not timed | 5027.46 ± 0.5% | | 1.00 | 2.08 | 274.30 |
| imported/sherlock/no-match-uncommon | 0 | 24703.73 ± 0.1% | not timed | not timed | 20400.36 ± 0.1% | 36089.37 ± 0.2% | not timed | not timed | 24719.01 ± 0.1% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23261.98 ± 0.1% | not timed | not timed | 20396.46 ± 0.1% | 1216.42 ± 1.8% | not timed | not timed | 23252.53 ± 0.2% | | 1.00 | 1.14 | 19.12 |
| imported/sherlock/no-match-really-common | 0 | 18785.49 ± 0.1% | not timed | not timed | 19717.55 ± 2.3% | 1211.95 ± 1.0% | not timed | not timed | 18784.32 ± 0.1% | | 1.00 | 0.95 | 15.50 |
| imported/sherlock/the-lower | 21654 | 2348.02 ± 6.3% | not timed | not timed | 2952.28 ± 17.4% | 301.11 ± 30.7% | not timed | not timed | 2393.39 ± 4.9% | | 0.98 | 0.80 | 7.80 |
| imported/sherlock/the-upper | 2223 | 13747.49 ± 2.3% | not timed | not timed | 15132.26 ± 2.5% | 3042.78 ± 19.1% | not timed | not timed | 13771.12 ± 0.8% | | 1.00 | 0.91 | 4.52 |
| imported/sherlock/the-casei | 23961 | 2046.93 ± 4.7% | not timed | not timed | 1377.88 ± 0.3% | 48.31 ± 15.3% | not timed | not timed | 2042.42 ± 4.7% | | 1.00 | 1.49 | 42.37 |
| imported/sherlock/everything-greedy | 581881 | 313.73 ± 0.6% | not timed | not timed | 191.82 ± 0.1% | 39.98 ± 45.8% | not timed | not timed | 313.94 ± 6.6% | | 1.00 | 1.64 | 7.85 |
| imported/sherlock/everything-greedy-nl | 594933 | 509.45 ± 0.1% | not timed | not timed | 240.87 ± 0.1% | 45.06 ± 0.1% | not timed | not timed | 509.05 ± 0.1% | | 1.00 | 2.12 | 11.31 |
| imported/sherlock/letters | 447175 | 66.77 ± 0.1% | not timed | not timed | 37.20 ± 0.2% | 6.59 ± 2.9% | not timed | not timed | 67.13 ± 0.4% | | 0.99 | 1.79 | 10.13 |
| imported/sherlock/letters-upper | 14180 | 473.33 ± 1.4% | not timed | not timed | 368.34 ± 0.3% | 35.42 ± 30.9% | not timed | not timed | 477.98 ± 0.8% | | 0.99 | 1.29 | 13.36 |
| imported/sherlock/letters-lower | 432995 | 67.56 ± 0.9% | not timed | not timed | 37.97 ± 0.2% | 7.11 ± 36.7% | not timed | not timed | 68.10 ± 0.5% | | 0.99 | 1.78 | 9.50 |
| imported/sherlock/words | 447639 | 109.11 ± 4.6% | not timed | not timed | 87.96 ± 0.1% | 19.43 ± 17.7% | not timed | not timed | 110.90 ± 5.1% | | 0.98 | 1.24 | 5.62 |
| imported/sherlock/before-holmes | 4073 | 11983.00 ± 0.4% | not timed | not timed | 10796.86 ± 0.2% | 31.12 ± 0.3% | not timed | not timed | 11996.74 ± 0.1% | | 1.00 | 1.11 | 385.02 |
| imported/sherlock/before-after-holmes | 2593 | 12022.52 ± 0.2% | not timed | not timed | 11880.97 ± 0.7% | 31.16 ± 0.4% | not timed | not timed | 12024.09 ± 0.3% | | 1.00 | 1.01 | 385.79 |
| imported/sherlock/holmes-cochar-watson | 150 | 5962.67 ± 0.5% | not timed | not timed | 3487.93 ± 0.1% | 40.25 ± 3.6% | not timed | not timed | 5947.45 ± 0.4% | | 1.00 | 1.71 | 148.14 |
| imported/sherlock/holmes-coword-watson | 14309 | 1154.95 ± 0.4% | not timed | not timed | 1112.20 ± 0.3% | 9.04 ± 0.3% | not timed | not timed | 1151.98 ± 0.1% | | 1.00 | 1.04 | 127.82 |
| imported/sherlock/quotes | 14437 | 1772.84 ± 3.4% | not timed | not timed | 1899.37 ± 0.6% | 45.20 ± 0.5% | not timed | not timed | 1789.17 ± 1.6% | | 0.99 | 0.93 | 39.22 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20193.21 ± 0.1% | not timed | not timed | 17321.85 ± 0.1% | 50.66 ± 0.3% | not timed | not timed | 20137.88 ± 0.1% | | 1.00 | 1.17 | 398.58 |
| imported/sherlock/word-ending-n | 35297 | 509.30 ± 2.4% | not timed | not timed | 407.13 ± 1.1% | 31.75 ± 0.5% | not timed | not timed | 511.00 ± 2.7% | | 1.00 | 1.25 | 16.04 |
| imported/sherlock/repeated-class-negation | 2130 | 15577.06 ± 0.5% | not timed | not timed | 14104.97 ± 0.2% | 14.45 ± 0.3% | not timed | not timed | 15597.96 ± 0.1% | | 1.00 | 1.10 | 1078.13 |
| imported/sherlock/ing-suffix | 20547 | 584.87 ± 0.9% | not timed | not timed | 507.06 ± 1.3% | 36.53 ± 38.9% | not timed | not timed | 582.33 ± 1.2% | | 1.00 | 1.15 | 16.01 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1888.38 ± 3.5% | not timed | not timed | 3135.61 ± 4.1% | 26.78 ± 0.9% | not timed | not timed | 1908.94 ± 3.5% | | 0.99 | 0.60 | 70.51 |
| opt/accelerate/whole-line | 239963 | 535.04 ± 0.3% | not timed | not timed | 403.99 ± 0.2% | 102.39 ± 16.4% | not timed | not timed | 534.54 ± 0.1% | | 1.00 | 1.32 | 5.23 |
| opt/accelerate/non-dna | 16745 | 425.36 ± 0.5% | not timed | not timed | 412.36 ± 0.1% | 39.02 ± 15.4% | not timed | not timed | 426.17 ± 6.0% | | 1.00 | 1.03 | 10.90 |
| opt/backtrack/words-english | 40536 | 187.67 ± 0.8% | not timed | not timed | 117.61 ± 0.1% | 26.57 ± 8.4% | not timed | not timed | 188.55 ± 2.9% | | 1.00 | 1.60 | 7.06 |
| opt/fixed-length/too-small-ascii | 0 | 1442.47 ± 8.3% | not timed | not timed | 689.21 ± 0.5% | 99.78 ± 0.4% | not timed | not timed | 1422.28 ± 7.3% | | 1.01 | 2.09 | 14.46 |
| opt/fixed-length/too-big-ascii | 0 | 13157.97 ± 5.1% | not timed | not timed | 5790.09 ± 0.3% | 167.56 ± 0.2% | not timed | not timed | 13271.44 ± 1.9% | | 0.99 | 2.27 | 78.53 |
| opt/fixed-length/go33484-1 | 0 | 2558361.92 ± 2.5% | not timed | not timed | 1115972.40 ± 0.1% | 82709.64 ± 1.1% | not timed | not timed | 2488309.33 ± 2.6% | | 1.03 | 2.29 | 30.93 |
| opt/fixed-length/go33484-2 | 0 | 2544196.87 ± 3.3% | not timed | not timed | 1116224.39 ± 0.1% | 39660.45 ± 0.4% | not timed | not timed | 2521648.90 ± 1.1% | | 1.01 | 2.28 | 64.15 |
| opt/fixed-length/go33484-3 | 0 | 252068.23 ± 2.4% | not timed | not timed | 113045.69 ± 0.2% | 981.15 ± 0.7% | not timed | not timed | 252516.52 ± 1.8% | | 1.00 | 2.23 | 256.91 |
| opt/literal-alt/one-pattern | 1 | 642.06 ± 1.7% | not timed | not timed | 563.29 ± 0.1% | 0.58 ± 0.2% | not timed | not timed | 644.94 ± 1.6% | | 1.00 | 1.14 | 1114.51 |
| opt/onepass/fn-predicate | 916 | 477.70 ± 1.1% | not timed | not timed | 388.44 ± 0.1% | 247.51 ± 16.7% | not timed | not timed | 478.43 ± 0.6% | | 1.00 | 1.23 | 1.93 |
| opt/onepass/first-three-words-english | 35128 | 256.12 ± 2.0% | not timed | not timed | 239.23 ± 0.1% | 100.58 ± 11.6% | not timed | not timed | 255.85 ± 2.0% | | 1.00 | 1.07 | 2.55 |
| opt/prefilter/literal-english | 1 | 23818.93 ± 0.2% | not timed | not timed | 20385.87 ± 0.1% | 17520.93 ± 0.3% | not timed | not timed | 23817.18 ± 0.1% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 13997.36 ± 0.0% | not timed | not timed | 4082.61 ± 0.0% | 42.34 ± 0.2% | not timed | not timed | 14000.34 ± 0.1% | | 1.00 | 3.43 | 330.56 |
| opt/prefilter/literal-russian | 1 | 24668.96 ± 0.0% | not timed | not timed | 20381.68 ± 0.1% | 3069.60 ± 0.4% | not timed | not timed | 24674.20 ± 0.0% | | 1.00 | 1.21 | 8.04 |
| opt/prefilter/literal-casei-russian | 1 | 8135.67 ± 0.1% | not timed | not timed | 3805.76 ± 0.1% | 42.65 ± 0.2% | not timed | not timed | 8137.59 ± 0.1% | | 1.00 | 2.14 | 190.77 |
| opt/prefilter/rust-functions | 948 | 6929.72 ± 0.7% | not timed | not timed | 10075.44 ± 0.4% | 2135.54 ± 1.1% | not timed | not timed | 6919.57 ± 1.2% | | 1.00 | 0.69 | 3.24 |
| opt/reverse-anchored/word-end | 1 | 40277478.65 ± 0.2% | not timed | not timed | 24444188.21 ± 0.3% | 67.17 ± 0.2% | not timed | not timed | 39572180.24 ± 0.2% | | 1.02 | 1.65 | 599631.35 |
| opt/reverse-inner/holmes | 2593 | 12030.88 ± 0.2% | not timed | not timed | 11842.93 ± 0.1% | 30.90 ± 0.1% | not timed | not timed | 12036.20 ± 0.2% | | 1.00 | 1.02 | 389.36 |
| opt/reverse-inner/email | 47 | 44542.07 ± 2.3% | not timed | not timed | 43600.05 ± 1.1% | 41.38 ± 0.1% | not timed | not timed | 44634.19 ± 1.4% | | 1.00 | 1.02 | 1076.35 |
| opt/reverse-inner/factored-prefix | 3542 | 613.56 ± 0.5% | not timed | not timed | 574.17 ± 0.9% | 16.78 ± 0.3% | not timed | not timed | 613.51 ± 0.4% | | 1.00 | 1.07 | 36.56 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31333.18 ± 0.2% | not timed | not timed | 589.83 ± 0.6% | 97.35 ± 0.2% | not timed | not timed | 31312.20 ± 0.3% | | 1.00 | 53.12 | 321.88 |
| opt/reverse-inner/no-quadratic-forward | 0 | 708.86 ± 2.1% | not timed | not timed | 273.17 ± 0.5% | 31.13 ± 0.3% | not timed | not timed | 703.67 ± 2.1% | | 1.01 | 2.59 | 22.77 |
| opt/reverse-suffix/holmes | 4073 | 11985.91 ± 0.1% | not timed | not timed | 10834.98 ± 0.3% | 31.01 ± 0.6% | not timed | not timed | 11997.71 ± 0.1% | | 1.00 | 1.11 | 386.48 |
| opt/reverse-suffix/no-quadratic | 0 | 31306.18 ± 0.4% | not timed | not timed | 593.15 ± 0.9% | 97.74 ± 0.1% | not timed | not timed | 31322.25 ± 0.4% | | 1.00 | 52.78 | 320.30 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 214.29 ± 2.3% | not timed | not timed | 203.01 ± 0.5% | 17.74 ± 15.8% | not timed | not timed | 215.78 ± 2.3% | | 0.99 | 1.06 | 12.08 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 217.06 ± 1.7% | not timed | not timed | 203.35 ± 0.4% | 17.88 ± 17.4% | not timed | not timed | 213.03 ± 3.2% | | 1.02 | 1.07 | 12.14 |
| reported/i1095-word-repetition/unicode-search | 512 | 256.45 ± 24.0% | not timed | not timed | 0.74 ± 0.6% | 140.42 ± 9.8% | not timed | not timed | 251.80 ± 24.2% | | 1.02 | 345.25 | 1.83 |
| reported/i1095-word-repetition/ascii-search | 256 | 318.92 ± 0.5% | not timed | not timed | 292.20 ± 0.3% | 133.04 ± 0.4% | not timed | not timed | 319.15 ± 0.3% | | 1.00 | 1.09 | 2.40 |
| reported/i13-subset-regex/original-ascii | 4094 | 11486.46 ± 1.9% | not timed | not timed | 4685.70 ± 1.2% | 14.29 ± 0.3% | not timed | not timed | 11465.38 ± 1.5% | | 1.00 | 2.45 | 803.83 |
| reported/i13-subset-regex/original-unicode | 4094 | 11433.30 ± 2.3% | not timed | not timed | 324.52 ± 2.3% | 14.28 ± 0.2% | not timed | not timed | 11479.02 ± 2.7% | | 1.00 | 35.23 | 800.41 |
| reported/i13-subset-regex/big-ascii | 1955 | 10843.30 ± 0.8% | not timed | not timed | 88.53 ± 3.8% | 12.30 ± 1.8% | not timed | not timed | 10844.04 ± 2.0% | | 1.00 | 122.48 | 881.62 |
| reported/i13-subset-regex/big-unicode | 1955 | 10817.45 ± 0.9% | not timed | not timed | 16.10 ± 54.8% | 12.28 ± 0.4% | not timed | not timed | 10879.52 ± 2.1% | | 0.99 | 671.92 | 881.09 |
| reported/i13-subset-regex/huge-ascii | 55 | 10190.19 ± 3.6% | not timed | not timed | 15.10 ± 0.1% | 11.27 ± 0.1% | not timed | not timed | 10165.24 ± 2.1% | | 1.00 | 674.73 | 904.10 |
| reported/i13-subset-regex/huge-unicode | 55 | 10136.09 ± 3.0% | not timed | not timed | 14.88 ± 0.3% | 11.26 ± 0.0% | not timed | not timed | 10191.00 ± 1.3% | | 0.99 | 681.35 | 900.31 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.98 ± 0.1% | not timed | not timed | 14.86 ± 0.0% | 11.28 ± 0.1% | not timed | not timed | 7.98 ± 0.1% | | 1.00 | 0.54 | 0.71 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.99 ± 0.1% | not timed | not timed | 15.00 ± 0.4% | 11.27 ± 1.5% | not timed | not timed | 8.00 ± 0.1% | | 1.00 | 0.53 | 0.71 |
| reported/i787-keywords/ascii | 5674 | 580.63 ± 1.2% | not timed | not timed | 124.95 ± 0.2% | 8.95 ± 0.2% | not timed | not timed | 576.58 ± 2.5% | | 1.01 | 4.65 | 64.87 |
| reported/i787-keywords/opt-ascii | 5674 | 586.36 ± 1.9% | not timed | not timed | 303.13 ± 0.7% | 14.64 ± 23.2% | not timed | not timed | 585.24 ± 8.2% | | 1.00 | 1.93 | 40.05 |
| slow/quadratic-regex-1x | 100 | 8.29 ± 0.3% | not timed | not timed | 6.08 ± 0.2% | 0.06 ± 0.2% | not timed | not timed | 8.28 ± 0.4% | | 1.00 | 1.36 | 140.56 |
| slow/quadratic-regex-2x | 199 | 3.76 ± 0.1% | not timed | not timed | 3.05 ± 0.2% | 0.02 ± 0.2% | not timed | not timed | 3.75 ± 0.3% | | 1.00 | 1.23 | 246.42 |
| slow/quadratic-haystack-1x | 100 | 33.21 ± 1.9% | not timed | not timed | 12.35 ± 0.3% | 1.22 ± 8.2% | not timed | not timed | 33.07 ± 3.4% | | 1.00 | 2.69 | 27.16 |
| slow/quadratic-haystack-2x | 200 | 30.32 ± 2.6% | not timed | not timed | 6.16 ± 0.0% | 0.66 ± 6.9% | not timed | not timed | 30.12 ± 0.8% | | 1.01 | 4.92 | 46.22 |
| unicode/codepoints/any-one | 1112064 | 405.87 ± 0.2% | not timed | not timed | 260.77 ± 0.6% | 23.82 ± 2.6% | not timed | not timed | 406.07 ± 0.6% | | 1.00 | 1.56 | 17.04 |
| unicode/codepoints/any-all | 4382592 | 279.94 ± 0.6% | not timed | not timed | 259.84 ± 0.4% | 163.71 ± 0.2% | not timed | not timed | 280.10 ± 0.2% | | 1.00 | 1.08 | 1.71 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.69 ± 3.3% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 625.92 ± 0.8% | not timed | not timed | 597.46 ± 0.4% | 179.20 ± 3.6% | not timed | not timed | 626.01 ± 0.4% | | 1.00 | 1.05 | 3.49 |
| unicode/overlapping-words/ascii | 6156 | 63.43 ± 0.4% | not timed | not timed | 47.24 ± 0.2% | 5.25 ± 0.5% | not timed | not timed | 63.71 ± 0.3% | | 1.00 | 1.34 | 12.08 |
| unicode/overlapping-words/english | 6156 | 23.72 ± 2.6% | not timed | not timed | 3.56 ± 0.6% | 3.15 ± 0.4% | not timed | not timed | 20.54 ± 2.3% | | 1.15 | 6.66 | 7.53 |
| unicode/overlapping-words/russian | 5710 | 10.45 ± 4.7% | not timed | not timed | 3.82 ± 0.2% | 8.14 ± 11.7% | not timed | not timed | 9.29 ± 0.6% | | 1.13 | 2.73 | 1.28 |
| unicode/word/boundary-any-english | 450561 | 143.16 ± 1.0% | not timed | not timed | 86.96 ± 0.4% | 15.85 ± 3.5% | not timed | not timed | 143.66 ± 1.6% | | 1.00 | 1.65 | 9.03 |
| unicode/word/boundary-long-english | 3466 | 630.56 ± 0.7% | not timed | not timed | 588.15 ± 0.6% | 42.52 ± 0.3% | not timed | not timed | 631.02 ± 0.5% | | 1.00 | 1.07 | 14.83 |
| unicode/word/around-holmes-english | 27 | 22439.06 ± 0.1% | not timed | not timed | 20170.83 ± 0.1% | 28.86 ± 0.2% | not timed | not timed | 22434.15 ± 0.2% | | 1.00 | 1.11 | 777.60 |
| wild/bibleref/long | 874 | 596.58 ± 0.4% | not timed | not timed | 572.90 ± 0.3% | 9.24 ± 0.1% | not timed | not timed | 596.81 ± 0.5% | | 1.00 | 1.04 | 64.55 |
| wild/bibleref/short | 30 | 35.50 ± 6.7% | not timed | not timed | 36.50 ± 0.2% | 19.19 ± 5.5% | not timed | not timed | 36.01 ± 8.6% | | 0.99 | 0.97 | 1.85 |
| wild/bibleref/line | 874 | 555.40 ± 2.3% | not timed | not timed | 260.86 ± 0.1% | 11.09 ± 1.8% | not timed | not timed | 556.14 ± 0.3% | | 1.00 | 2.13 | 50.10 |
| wild/caddy/caddy | 6 | 571.01 ± 0.9% | not timed | not timed | 290.87 ± 1.2% | 83.02 ± 7.2% | not timed | not timed | 570.27 ± 3.2% | | 1.00 | 1.96 | 6.88 |
| wild/dot-star-capture/rust-src-tools | 6 | 1566.56 ± 0.2% | not timed | not timed | 387.71 ± 0.1% | 17.75 ± 0.4% | not timed | not timed | 1571.41 ± 0.6% | | 1.00 | 4.04 | 88.25 |
| wild/ruff/noqa | 84 | 545.81 ± 0.2% | not timed | not timed | 503.56 ± 0.2% | 22.51 ± 2.3% | not timed | not timed | 545.68 ± 0.1% | | 1.00 | 1.08 | 24.24 |
| wild/ruff/unnecessary-coding-comment | 16 | 1105.93 ± 0.6% | not timed | not timed | 737.52 ± 0.9% | 170.78 ± 11.8% | not timed | not timed | 1108.72 ± 0.6% | | 1.00 | 1.50 | 6.48 |
| wild/ruff/string-quote-prefix | 2972 | 1668.18 ± 1.0% | not timed | not timed | 483.88 ± 0.2% | 366.20 ± 25.1% | not timed | not timed | 1670.57 ± 0.7% | | 1.00 | 3.45 | 4.56 |
| wild/ruff/space-around-operator | 1224378 | 286.22 ± 1.9% | not timed | not timed | 227.92 ± 0.1% | 22.92 ± 1.7% | not timed | not timed | 286.07 ± 2.1% | | 1.00 | 1.26 | 12.49 |
| wild/ruff/shebang | 282 | 1176.51 ± 0.6% | not timed | not timed | 392.71 ± 0.2% | 144.56 ± 12.9% | not timed | not timed | 1179.38 ± 0.4% | | 1.00 | 3.00 | 8.14 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15813.82 ± 0.5% | not timed | not timed | 14455.32 ± 0.2% | 8387.84 ± 1.5% | not timed | not timed | 15838.14 ± 0.6% | | 1.00 | 1.09 | 1.89 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15234.05 ± 0.2% | not timed | not timed | 14049.71 ± 0.2% | 8032.53 ± 1.6% | not timed | not timed | 15227.18 ± 0.2% | | 1.00 | 1.08 | 1.90 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15447.11 ± 0.8% | not timed | not timed | 14430.02 ± 0.3% | 8144.82 ± 1.4% | not timed | not timed | 15452.32 ± 0.4% | | 1.00 | 1.07 | 1.90 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9759.63 ± 6.0% | not timed | not timed | 14412.14 ± 0.2% | 8203.63 ± 18.9% | not timed | not timed | 9771.85 ± 0.3% | | 1.00 | 0.68 | 1.19 |
| wild/url/search | 234965 | 489.97 ± 0.7% | not timed | not timed | 77.26 ± 0.1% | 3.01 ± 1.1% | not timed | not timed | 473.78 ± 0.7% | | 1.03 | 6.34 | 162.91 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 10.2% | not timed | not timed | 0.01 ± 0.8% | 0.01 ± 22.9% | not timed | not timed | 0.03 ± 2.3% | | 0.99 | 3.19 | 3.55 |
| dictionary/compile/english-15 | 1 | 0.40 ± 9.9% | not timed | not timed | 0.08 ± 0.5% | 0.14 ± 13.3% | not timed | not timed | 0.40 ± 12.2% | | 0.99 | 5.12 | 2.87 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.28 ± 10.9% | not timed | not timed | 0.02 ± 1.4% | 42.78 ± 11.9% | not timed | not timed | 0.28 ± 18.1% | | 0.98 | 12.79 | 0.0065 |
| reported/i1095-word-repetition/ascii-compile | 1 | 61.36 ± 7.6% | not timed | not timed | 12.54 ± 0.3% | 68.46 ± 26.7% | not timed | not timed | 62.40 ± 2.4% | | 0.98 | 4.89 | 0.90 |
| reported/i787-keywords/compile | 1 | 41.85 ± 9.7% | not timed | not timed | 2.61 ± 0.7% | 22.61 ± 18.8% | not timed | not timed | 42.04 ± 10.5% | | 1.00 | 16.02 | 1.85 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 434.42 ± 2.1% | not timed | not timed | 144.59 ± 0.2% | 692.49 ± 17.9% | not timed | not timed | 440.77 ± 13.1% | | 0.99 | 3.00 | 0.63 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 51.50 ± 6.4% | not timed | not timed | 4.90 ± 0.7% | 54.01 ± 15.4% | not timed | not timed | 52.79 ± 3.3% | | 0.98 | 10.52 | 0.95 |
| unicode/compile/one-letter | 53 | 7.99 ± 8.4% | not timed | not timed | 5.56 ± 0.9% | 79.87 ± 19.9% | not timed | not timed | 7.96 ± 3.5% | | 1.00 | 1.44 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.32 ± 17.2% | not timed | not timed | 0.11 ± 1.0% | 74.38 ± 18.5% | not timed | not timed | 1.30 ± 6.1% | | 1.01 | 11.67 | 0.0177 |
| unicode/compile/fifty-letters-ascii | 1 | 274.90 ± 4.4% | not timed | not timed | 60.30 ± 0.2% | 244.38 ± 21.1% | not timed | not timed | 279.23 ± 4.6% | | 0.98 | 4.56 | 1.12 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 420.05 ± 7.5% | not timed | not timed | 44.81 ± 1.4% | 807.88 ± 11.5% | not timed | not timed | 435.04 ± 4.7% | | 0.97 | 9.37 | 0.52 |
| unicode/compile/match-every-line-ascii | 4 | 756.11 ± 7.5% | not timed | not timed | 180.93 ± 0.2% | 797.14 ± 9.2% | not timed | not timed | 775.09 ± 3.6% | | 0.98 | 4.18 | 0.95 |
| unicode/compile/negated-class-matches-codepoint | 1 | 368.80 ± 3.1% | not timed | not timed | 45.78 ± 1.1% | 1470.91 ± 1.9% | not timed | not timed | 378.08 ± 2.6% | | 0.98 | 8.06 | 0.25 |
| wild/bibleref/compile | 3 | 7.04 ± 3.9% | not timed | not timed | 2.43 ± 0.8% | 38.74 ± 10.7% | not timed | not timed | 7.06 ± 3.1% | | 1.00 | 2.89 | 0.18 |
| wild/url/compile | 1 | 0.71 ± 7.6% | not timed | not timed | 0.16 ± 0.5% | 0.55 ± 26.5% | not timed | not timed | 0.71 ± 1.3% | | 1.01 | 4.49 | 1.29 |

