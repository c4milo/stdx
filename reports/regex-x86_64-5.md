# bench-regex

| Field | Value |
|---|---|
| Commit | 793beb4 |
| Version | v0.10.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | Intel(R) Xeon(R) 6975P-C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1018-aws |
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
| literal: a word | 217 | 35552.13 ± 0.3% | 11920.51 ± 0.3% | 38.27 ± 1.6% | 31953.87 ± 0.2% | 12567.66 ± 4.0% | 14.87 ± 0.2% | 113.60 ± 0.5% | 35566.15 ± 0.5% | 2.98 | 1.00 | 1.11 | 2.83 |
| literal: a word that is not there | 0 | 41498.65 ± 0.2% | 10553.05 ± 1.3% | 38.93 ± 0.9% | 35373.07 ± 0.1% | 39264.95 ± 0.3% | 14.46 ± 0.4% | 109.67 ± 0.6% | 41511.12 ± 0.1% | 3.93 | 1.00 | 1.17 | 1.06 |
| literal: one of four words | 661 | 13563.41 ± 0.7% | 1790.71 ± 0.3% | 20.95 ± 0.5% | 9681.92 ± 3.5% | 29.27 ± 89.2% | 4.33 ± 15.5% | 8.57 ± 34.1% | 13630.42 ± 1.7% | 7.57 | 1.00 | 1.40 | 463.35 |
| literal: a word in any case | 217 | 30085.98 ± 1.7% | 1918.91 ± 0.2% | 28.08 ± 1.5% | 10019.55 ± 0.3% | 58.34 ± 1.0% | refused | differs | 30124.40 ± 2.8% | 15.68 | 1.00 | 3.00 | 515.74 |
| literal: an href attribute | 33 | 28072.35 ± 0.5% | 647.43 ± 0.2% | 34.58 ± 1.9% | 28608.53 ± 0.5% | 2605.53 ± 1.1% | 10.65 ± 3.9% | 101.53 ± 0.6% | 28124.20 ± 0.2% | 43.36 | 1.00 | 0.98 | 10.77 |
| literal: a word, second text | 123 | 35392.81 ± 0.2% | 4731.11 ± 1.0% | 38.49 ± 0.2% | 30861.27 ± 0.2% | 9044.25 ± 9.3% | 19.39 ± 0.9% | 98.85 ± 0.3% | 35362.14 ± 0.2% | 7.48 | 1.00 | 1.15 | 3.91 |
| class: two capitalized words | 1331 | 1096.66 ± 1.7% | 643.44 ± 0.3% | 36.40 ± 1.6% | 612.80 ± 0.1% | 48.87 ± 0.8% | 12.68 ± 0.1% | 82.78 ± 1.5% | 1097.07 ± 0.3% | 1.70 | 1.00 | 1.79 | 22.44 |
| class: a word that ends in ing | 3399 | 614.26 ± 0.3% | 613.38 ± 0.2% | 24.24 ± 2.0% | 574.83 ± 0.2% | 35.45 ± 14.1% | 7.16 ± 0.6% | 22.93 ± 0.6% | 614.26 ± 1.0% | 1.00 | 1.00 | 1.07 | 17.33 |
| class: a word in capitals | 2332 | 1582.53 ± 0.4% | 651.70 ± 0.1% | 37.64 ± 3.4% | 603.85 ± 0.4% | 52.67 ± 12.6% | 15.22 ± 0.2% | 101.73 ± 0.4% | 1585.00 ± 0.5% | 2.43 | 1.00 | 2.62 | 30.04 |
| class: a number | 8288 | 3158.08 ± 0.4% | 897.32 ± 0.1% | 36.28 ± 2.1% | 2133.08 ± 0.2% | 49.03 ± 15.7% | 0.42 ± 0.2% | 74.54 ± 0.3% | 3153.66 ± 0.8% | 3.52 | 1.00 | 1.48 | 64.41 |
| class: two capitalized words, second text | 5359 | 547.25 ± 0.1% | 554.17 ± 0.4% | 32.50 ± 1.2% | 507.36 ± 0.1% | 42.38 ± 1.3% | 16.55 ± 0.1% | 75.66 ± 0.4% | 547.04 ± 0.1% | 0.99 | 1.00 | 1.08 | 12.91 |
| other: a word between two words | 6104 | 876.32 ± 0.4% | 637.86 ± 0.3% | 31.97 ± 1.6% | 876.62 ± 0.5% | 128.18 ± 9.2% | 9.65 ± 0.3% | 88.39 ± 0.9% | 876.49 ± 0.9% | 1.37 | 1.00 | 1.00 | 6.84 |
| other: a number before a unit, second text | 1481 | 9381.41 ± 0.7% | 1210.82 ± 0.6% | 36.66 ± 2.2% | 9248.05 ± 0.4% | 49.23 ± 9.5% | 17.18 ± 0.2% | 80.41 ± 0.3% | 9359.98 ± 1.7% | 7.75 | 1.00 | 1.01 | 190.55 |
| other: a heading's start tag | 110 | 20432.24 ± 0.2% | 787.49 ± 0.2% | 38.02 ± 0.2% | 2708.52 ± 1.2% | 1891.57 ± 3.9% | 13.21 ± 0.3% | 118.43 ± 1.5% | 20454.06 ± 0.3% | 25.95 | 1.00 | 7.54 | 10.80 |
| other: a whole word | 217 | 26914.57 ± 0.2% | 639.75 ± 0.2% | 36.83 ± 0.9% | 25529.25 ± 0.8% | 60.02 ± 9.1% | 12.56 ± 0.5% | 67.46 ± 0.4% | 26896.97 ± 4.6% | 42.07 | 1.00 | 1.05 | 448.41 |
| other: a line's first word, second text | 3716 | 2648.67 ± 0.4% | 631.96 ± 0.1% | 38.81 ± 2.0% | 2445.56 ± 0.3% | 81.29 ± 4.1% | refused | refused | 2659.15 ± 1.1% | 4.19 | 1.00 | 1.08 | 32.58 |
| other: fourteen octets before an x | 87 | 32179.32 ± 0.4% | 291.24 ± 0.5% | 9.61 ± 0.5% | 4152.38 ± 0.3% | 11.53 ± 1.5% | differs | 19.21 ± 0.3% | 32126.01 ± 1.4% | 110.49 | 1.00 | 7.75 | 2791.90 |
| other: a Greek word | 21815 | 627.17 ± 0.7% | 481.95 ± 0.5% | 48.40 ± 1.0% | 312.93 ± 0.2% | 56.43 ± 7.7% | differs | refused | 627.83 ± 0.9% | 1.30 | 1.00 | 2.00 | 11.11 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 32.12 ± 0.3% | 32.21 ± 0.5% | 1.25 ± 0.7% | 21.40 ± 0.1% | 3.22 ± 0.3% | differs | 4.82 ± 0.3% | 32.11 ± 2.1% | 1.00 | 1.00 | 1.50 | 9.97 |
| a UUID | 32895 | 30.38 ± 0.3% | 30.36 ± 0.1% | 0.96 ± 0.9% | 16.45 ± 0.1% | 3.24 ± 0.5% | 0.71 ± 0.3% | 3.85 ± 0.5% | 30.40 ± 4.4% | 1.00 | 1.00 | 1.85 | 9.39 |
| an IPv4 address | 33176 | 39.94 ± 1.3% | 39.97 ± 0.4% | 2.64 ± 0.4% | 31.47 ± 0.1% | 8.13 ± 1.5% | differs | 4.73 ± 1.3% | 39.93 ± 0.6% | 1.00 | 1.00 | 1.27 | 4.91 |
| a date and time | 32954 | 40.07 ± 3.4% | 40.46 ± 3.1% | 1.99 ± 0.6% | 23.93 ± 0.7% | 10.17 ± 3.4% | 1.30 ± 0.1% | 8.48 ± 3.0% | 40.47 ± 0.9% | 0.99 | 0.99 | 1.67 | 3.94 |
| a field path | 32606 | 34.42 ± 0.8% | 34.37 ± 1.4% | 1.41 ± 0.4% | 24.65 ± 1.2% | 3.69 ± 0.8% | differs | 3.10 ± 1.3% | 34.26 ± 1.6% | 1.00 | 1.00 | 1.40 | 9.33 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 12.67 ± 1.4% | 12.69 ± 2.0% | 12.62 ± 0.7% | 14.47 ± 2.2% | 6.69 ± 5.7% | 1.03 ± 1.3% | none | 12.75 ± 1.6% | 1.00 | 0.99 | 0.88 | 1.89 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 280.12 ± 1.8% | 279.37 ± 5.0% | 325.58 ± 6.6% | 115.76 ± 0.6% | 261.78 ± 11.7% | 685.99 ± 0.9% | 3595.49 ± 2.1% | 279.50 ± 5.7% | 1.00 | 1.00 | 2.42 | 1.07 |
| a UUID | 62 | 177.50 ± 0.8% | 177.73 ± 0.6% | 195.56 ± 1.3% | 60.36 ± 1.4% | 117.63 ± 3.4% | 249.32 ± 2.3% | 4473.17 ± 1.2% | 177.62 ± 3.4% | 1.00 | 1.00 | 2.94 | 1.51 |
| an IPv4 address | 29 | 552.79 ± 1.0% | 553.82 ± 0.8% | 769.56 ± 0.6% | 99.86 ± 1.0% | 154.97 ± 0.2% | 429.94 ± 0.5% | 8639.83 ± 1.6% | 552.62 ± 0.6% | 1.00 | 1.00 | 5.54 | 3.57 |
| a date and time | 56 | 413.65 ± 1.4% | 416.56 ± 1.8% | 525.90 ± 6.1% | 95.96 ± 4.2% | 163.34 ± 2.1% | 440.94 ± 0.7% | 4774.98 ± 1.2% | 414.95 ± 1.4% | 0.99 | 1.00 | 4.31 | 2.53 |
| a field path | 39 | 274.21 ± 1.8% | 274.95 ± 1.4% | 319.05 ± 1.5% | 104.55 ± 2.2% | 245.32 ± 0.4% | 702.65 ± 2.1% | 4572.71 ± 1.6% | 275.03 ± 1.1% | 1.00 | 1.00 | 2.62 | 1.12 |
| literal: a word | 7 | 841.97 ± 0.4% | 909.02 ± 0.9% | 1607.97 ± 0.8% | 721.88 ± 1.5% | 800.33 ± 2.0% | 1411.92 ± 1.0% | 32961.27 ± 2.0% | 844.81 ± 0.4% | 0.93 | 1.00 | 1.17 | 1.05 |
| literal: a word that is not there | 8 | 807.70 ± 0.6% | 877.30 ± 1.2% | 1511.39 ± 4.9% | 665.17 ± 1.4% | 767.36 ± 4.2% | 1323.24 ± 1.6% | 31001.27 ± 3.0% | 808.44 ± 1.1% | 0.92 | 1.00 | 1.21 | 1.05 |
| literal: one of four words | 26 | 325.29 ± 0.8% | 516.17 ± 0.5% | 687.98 ± 0.4% | 51.46 ± 0.7% | 303.76 ± 8.1% | 498.48 ± 2.4% | 14961.14 ± 1.0% | 326.59 ± 1.0% | 0.63 | 1.00 | 6.32 | 1.07 |
| literal: a word in any case | 11 | 568.93 ± 5.5% | 608.31 ± 0.7% | 874.94 ± 0.6% | 17.54 ± 4.2% | 847.99 ± 1.4% | refused | 24770.41 ± 0.4% | 570.60 ± 0.6% | 0.94 | 1.00 | 32.43 | 0.67 |
| literal: an href attribute | 12 | 434.38 ± 1.2% | 447.22 ± 1.9% | 588.29 ± 1.7% | 49.91 ± 1.7% | 615.47 ± 1.8% | 1145.05 ± 1.5% | 23817.78 ± 1.3% | 433.78 ± 1.0% | 0.97 | 1.00 | 8.70 | 0.71 |
| literal: a word, second text | 10 | 749.82 ± 0.3% | 827.57 ± 0.3% | 1359.48 ± 0.3% | 602.18 ± 1.1% | 678.24 ± 1.1% | 1174.14 ± 1.0% | 27974.07 ± 2.0% | 750.09 ± 0.3% | 0.91 | 1.00 | 1.25 | 1.11 |
| class: two capitalized words | 23 | 618.53 ± 0.3% | 673.12 ± 0.9% | 995.87 ± 0.2% | 134.63 ± 0.5% | 633.42 ± 1.5% | 1114.06 ± 0.9% | 7211.96 ± 2.1% | 618.69 ± 0.4% | 0.92 | 1.00 | 4.59 | 0.98 |
| class: a word that ends in ing | 9 | 744.45 ± 0.2% | 853.91 ± 0.5% | 1516.44 ± 0.8% | 172.99 ± 0.7% | 939.27 ± 1.7% | 1662.75 ± 0.5% | 19202.68 ± 1.8% | 745.16 ± 0.2% | 0.87 | 1.00 | 4.30 | 0.79 |
| class: a word in capitals | 16 | 687.98 ± 0.4% | 750.71 ± 0.9% | 1246.90 ± 0.2% | 181.74 ± 2.1% | 931.73 ± 3.6% | 1562.13 ± 0.5% | 9211.49 ± 1.4% | 688.98 ± 0.2% | 0.92 | 1.00 | 3.79 | 0.74 |
| class: a number | 6 | 831.19 ± 4.8% | 923.30 ± 0.3% | 1762.25 ± 0.5% | 44.21 ± 1.0% | 1725.97 ± 4.5% | 2809.70 ± 2.0% | 27541.40 ± 2.1% | 831.85 ± 0.2% | 0.90 | 1.00 | 18.80 | 0.48 |
| class: two capitalized words, second text | 23 | 619.00 ± 0.3% | 672.01 ± 1.0% | 995.39 ± 0.8% | 136.05 ± 1.3% | 628.69 ± 0.9% | 1082.94 ± 0.2% | 7143.42 ± 1.8% | 619.03 ± 0.8% | 0.92 | 1.00 | 4.55 | 0.98 |
| other: a word between two words | 13 | 719.84 ± 1.4% | 752.77 ± 1.2% | 1198.37 ± 1.8% | 183.51 ± 1.0% | 621.70 ± 1.1% | 1213.86 ± 1.8% | 16493.86 ± 3.1% | 717.87 ± 0.6% | 0.96 | 1.00 | 3.92 | 1.16 |
| other: a number before a unit, second text | 15 | 514.32 ± 1.0% | 571.93 ± 0.5% | 822.15 ± 0.9% | 41.58 ± 0.6% | 793.20 ± 13.4% | 1370.55 ± 0.8% | 16458.09 ± 3.5% | 514.29 ± 0.2% | 0.90 | 1.00 | 12.37 | 0.65 |
| other: a heading's start tag | 13 | 454.48 ± 1.1% | 461.76 ± 1.1% | 613.01 ± 0.8% | 48.27 ± 0.6% | 772.17 ± 1.0% | 1319.55 ± 5.9% | 20806.04 ± 2.7% | 453.50 ± 1.0% | 0.98 | 1.00 | 9.41 | 0.59 |
| other: a whole word | 11 | 750.90 ± 0.7% | 803.76 ± 0.6% | 1333.17 ± 0.7% | 158.94 ± 0.8% | 722.53 ± 13.8% | 1221.19 ± 1.5% | 28449.06 ± 0.4% | 752.18 ± 0.9% | 0.93 | 1.00 | 4.72 | 1.04 |
| other: a line's first word, second text | 17 | 699.73 ± 0.5% | 750.48 ± 0.3% | 1224.09 ± 0.9% | 171.11 ± 0.4% | 871.31 ± 9.3% | refused | refused | 702.62 ± 0.9% | 0.93 | 1.00 | 4.09 | 0.80 |
| other: fourteen octets before an x | 16 | 119.48 ± 0.9% | 166.37 ± 0.7% | 188.67 ± 0.2% | 18.66 ± 0.7% | 544.00 ± 22.9% | 596.17 ± 1.0% | 15335.80 ± 0.5% | 119.80 ± 0.9% | 0.72 | 1.00 | 6.40 | 0.22 |
| other: a Greek word | 8 | 580.66 ± 1.7% | 790.87 ± 0.7% | 1397.30 ± 0.8% | 61.29 ± 0.8% | 1716.70 ± 11.7% | 2728.79 ± 0.9% | refused | 581.44 ± 0.7% | 0.73 | 1.00 | 9.47 | 0.34 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 38289.79 ± 1.0% | not timed | not timed | 28046.64 ± 0.6% | 2757.70 ± 18.7% | not timed | not timed | 38304.46 ± 6.6% | | 1.00 | 1.37 | 13.88 |
| 01-literal/sherlock-casei-en | 522 | 30140.62 ± 1.6% | not timed | not timed | 8486.57 ± 0.5% | 40.20 ± 0.7% | not timed | not timed | 30237.32 ± 1.0% | | 1.00 | 3.55 | 749.79 |
| 01-literal/sherlock-ru | 724 | 35036.84 ± 0.6% | not timed | not timed | 27667.63 ± 0.4% | 1571.06 ± 1.2% | not timed | not timed | 35112.47 ± 1.0% | | 1.00 | 1.27 | 22.30 |
| 01-literal/sherlock-casei-ru | 746 | 11341.30 ± 0.4% | not timed | not timed | 6484.28 ± 1.2% | 42.65 ± 0.4% | not timed | not timed | 11303.18 ± 1.4% | | 1.00 | 1.75 | 265.94 |
| 01-literal/sherlock-zh | 30 | 39970.59 ± 1.1% | not timed | not timed | 34390.94 ± 0.3% | 1598.75 ± 1.8% | not timed | not timed | 40016.68 ± 0.7% | | 1.00 | 1.16 | 25.00 |
| 02-literal-alternate/sherlock-en | 714 | 12479.02 ± 0.3% | not timed | not timed | 9439.76 ± 0.5% | 22.50 ± 0.8% | not timed | not timed | 12470.38 ± 0.5% | | 1.00 | 1.32 | 554.70 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2277.48 ± 2.3% | not timed | not timed | 2299.48 ± 1.4% | 13.71 ± 1.1% | not timed | not timed | 2263.99 ± 1.3% | | 1.01 | 0.99 | 166.18 |
| 02-literal-alternate/sherlock-ru | 899 | 9544.28 ± 2.0% | not timed | not timed | 5072.37 ± 0.7% | 28.82 ± 1.1% | not timed | not timed | 9501.82 ± 0.7% | | 1.00 | 1.88 | 331.16 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2346.06 ± 1.3% | not timed | not timed | 1243.64 ± 0.6% | 11.86 ± 1.2% | not timed | not timed | 2343.36 ± 2.1% | | 1.00 | 1.89 | 197.76 |
| 02-literal-alternate/sherlock-zh | 207 | 16911.59 ± 0.4% | not timed | not timed | 10782.00 ± 0.3% | 41.70 ± 0.6% | not timed | not timed | 16929.24 ± 0.3% | | 1.00 | 1.57 | 405.53 |
| 03-date/ascii | 111817 | 150.30 ± 0.8% | not timed | not timed | 110.03 ± 1.1% | 0.27 ± 3.9% | not timed | not timed | 150.29 ± 1.4% | | 1.00 | 1.37 | 563.60 |
| 04-ruff-noqa/real | 84 | 567.46 ± 1.2% | not timed | not timed | 563.96 ± 0.3% | 25.42 ± 2.6% | not timed | not timed | 567.50 ± 6.1% | | 1.00 | 1.01 | 22.32 |
| 04-ruff-noqa/tweaked | 44 | 906.13 ± 2.3% | not timed | not timed | 564.50 ± 5.4% | 370.05 ± 4.0% | not timed | not timed | 906.34 ± 5.4% | | 1.00 | 1.61 | 2.45 |
| 05-lexer-veryl/single | 124800 | 5.04 ± 4.0% | not timed | not timed | 5.73 ± 5.8% | 0.27 ± 6.8% | not timed | not timed | 5.09 ± 4.6% | | 0.99 | 0.88 | 18.74 |
| 06-cloud-flare-redos/original | 107 | 520.32 ± 4.0% | not timed | not timed | 259.60 ± 1.4% | 32.01 ± 1.0% | not timed | not timed | 521.95 ± 1.0% | | 1.00 | 2.00 | 16.25 |
| 06-cloud-flare-redos/simplified-short | 102 | 453.56 ± 1.3% | not timed | not timed | 265.69 ± 1.3% | 34.99 ± 0.5% | not timed | not timed | 454.52 ± 0.6% | | 1.00 | 1.71 | 12.96 |
| 06-cloud-flare-redos/simplified-long | 10000 | 611.54 ± 0.9% | not timed | not timed | 277.49 ± 0.9% | 38.02 ± 0.7% | not timed | not timed | 611.69 ± 0.4% | | 1.00 | 2.20 | 16.08 |
| 07-unicode-character-data/parse-line | 558784 | 266.95 ± 5.3% | not timed | not timed | 204.95 ± 0.8% | 53.10 ± 2.6% | not timed | not timed | 267.53 ± 1.7% | | 1.00 | 1.30 | 5.03 |
| 08-words/all-english | 56691 | 136.31 ± 1.3% | not timed | not timed | 93.29 ± 1.4% | 14.62 ± 9.6% | not timed | not timed | 136.03 ± 4.7% | | 1.00 | 1.46 | 9.32 |
| 08-words/long-english | 839 | 655.93 ± 1.0% | not timed | not timed | 623.74 ± 1.2% | 37.62 ± 0.6% | not timed | not timed | 652.67 ± 1.3% | | 1.00 | 1.05 | 17.44 |
| 09-aws-keys/full | 0 | 1163.40 ± 1.5% | not timed | not timed | 574.44 ± 1.0% | 76.15 ± 4.5% | not timed | not timed | 1158.52 ± 1.5% | | 1.00 | 2.03 | 15.28 |
| 09-aws-keys/quick | 0 | 1137.96 ± 2.6% | not timed | not timed | 890.35 ± 0.7% | 408.86 ± 2.7% | not timed | not timed | 1125.91 ± 1.6% | | 1.01 | 1.28 | 2.78 |
| 10-bounded-repeat/letters-en | 1833 | 628.76 ± 2.7% | not timed | not timed | 549.92 ± 1.1% | 23.71 ± 0.5% | not timed | not timed | 633.98 ± 2.9% | | 0.99 | 1.14 | 26.52 |
| 10-bounded-repeat/letters-ru | 3475 | 533.89 ± 2.0% | not timed | not timed | 491.95 ± 0.7% | 24.81 ± 7.1% | not timed | not timed | 533.25 ± 1.6% | | 1.00 | 1.09 | 21.52 |
| 10-bounded-repeat/context | 53 | 119.64 ± 3.5% | not timed | not timed | 72.79 ± 3.8% | 24.15 ± 1.4% | not timed | not timed | 118.90 ± 2.4% | | 1.01 | 1.64 | 4.95 |
| 10-bounded-repeat/capitals | 11 | 666.97 ± 8.6% | not timed | not timed | 636.44 ± 0.4% | 44.33 ± 0.9% | not timed | not timed | 667.90 ± 8.6% | | 1.00 | 1.05 | 15.05 |
| 11-unstructured-to-json/extract | 600 | 85.69 ± 1.0% | not timed | not timed | 79.53 ± 0.5% | 60.13 ± 1.4% | not timed | not timed | 86.06 ± 0.5% | | 1.00 | 1.08 | 1.43 |
| 12-dictionary/single | 1 | 567.50 ± 2.3% | not timed | not timed | 545.13 ± 0.8% | 0.51 ± 0.6% | not timed | not timed | 572.02 ± 1.8% | | 0.99 | 1.04 | 1105.65 |
| 14-quadratic/1x | 100 | 30.17 ± 1.3% | not timed | not timed | 13.48 ± 0.6% | 1.24 ± 1.7% | not timed | not timed | 30.35 ± 0.9% | | 0.99 | 2.24 | 24.43 |
| 14-quadratic/2x | 200 | 27.56 ± 1.9% | not timed | not timed | 6.56 ± 0.8% | 0.69 ± 0.8% | not timed | not timed | 27.60 ± 1.7% | | 1.00 | 4.20 | 40.11 |
| 14-quadratic/10x | 1000 | 14.40 ± 0.6% | not timed | not timed | 1.29 ± 0.8% | 0.15 ± 3.0% | not timed | not timed | 14.45 ± 0.4% | | 1.00 | 11.18 | 96.85 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.39 ± 1.0% | not timed | not timed | 0.45 ± 1.0% | 0.65 ± 2.2% | not timed | not timed | 1.39 ± 1.2% | | 1.00 | 3.10 | 2.14 |
| 04-ruff-noqa/compile-real | 1 | 145.97 ± 1.7% | not timed | not timed | 15.76 ± 0.5% | 173.99 ± 1.4% | not timed | not timed | 145.33 ± 0.4% | | 1.00 | 9.26 | 0.84 |
| 05-lexer-veryl/compile-single | 1 | 18.11 ± 1.5% | not timed | not timed | 3.06 ± 1.0% | 7.71 ± 1.4% | not timed | not timed | 18.15 ± 1.0% | | 1.00 | 5.92 | 2.35 |
| 07-unicode-character-data/compile | 1 | 153.54 ± 0.9% | not timed | not timed | 32.40 ± 1.6% | 43.10 ± 1.3% | not timed | not timed | 152.83 ± 0.9% | | 1.00 | 4.74 | 3.56 |
| 09-aws-keys/compile-full | 1 | 59.52 ± 0.8% | not timed | not timed | 9.04 ± 0.8% | 27.60 ± 0.6% | not timed | not timed | 59.62 ± 0.7% | | 1.00 | 6.58 | 2.16 |
| 09-aws-keys/compile-quick | 1 | 222.59 ± 0.5% | not timed | not timed | 59.63 ± 0.5% | 160.21 ± 3.1% | not timed | not timed | 221.88 ± 0.7% | | 1.00 | 3.73 | 1.39 |
| 10-bounded-repeat/compile-context | 1 | 63.42 ± 1.3% | not timed | not timed | 14.32 ± 0.5% | 20.16 ± 4.0% | not timed | not timed | 63.82 ± 0.8% | | 0.99 | 4.43 | 3.15 |
| 10-bounded-repeat/compile-capitals | 1 | 89.20 ± 0.3% | not timed | not timed | 10.95 ± 0.2% | 28.94 ± 1.8% | not timed | not timed | 89.58 ± 10.9% | | 1.00 | 8.14 | 3.08 |
| 11-unstructured-to-json/compile | 1 | 232.58 ± 7.2% | not timed | not timed | 50.60 ± 0.7% | 80.58 ± 3.0% | not timed | not timed | 231.66 ± 1.1% | | 1.00 | 4.60 | 2.89 |
| 12-dictionary/compile-single | 1 | 0.37 ± 1.5% | not timed | not timed | 0.08 ± 1.0% | 0.11 ± 7.2% | not timed | not timed | 0.37 ± 4.7% | | 1.00 | 4.61 | 3.26 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 6.61 ± 6.2% | not timed | not timed | 7.36 ± 1.0% | 0.74 ± 15.2% | not timed | not timed | 6.67 ± 0.9% | | 0.99 | 0.90 | 8.92 |
| dictionary/search/english-10 | 690 | 425.98 ± 7.6% | not timed | not timed | 131.92 ± 2.9% | 0.01 ± 1.7% | not timed | not timed | 425.51 ± 9.0% | | 1.00 | 3.23 | 68733.93 |
| dictionary/search/english-15 | 15 | 567.84 ± 2.2% | not timed | not timed | 548.48 ± 0.4% | 0.49 ± 0.5% | not timed | not timed | 573.06 ± 1.6% | | 0.99 | 1.04 | 1159.05 |
| folly/awyer-inn-busted | 1 | 23194.10 ± 1.3% | not timed | not timed | 135.04 ± 0.4% | 55.63 ± 1.5% | not timed | not timed | 23125.02 ± 7.8% | | 1.00 | 171.76 | 416.92 |
| folly/literal-never-match-rare | 0 | 25109.06 ± 1.8% | not timed | not timed | 24120.61 ± 5.7% | 26960.69 ± 1.1% | not timed | not timed | 25128.79 ± 1.8% | | 1.00 | 1.04 | 0.93 |
| folly/literal-never-match-frequent | 0 | 17757.23 ± 0.4% | not timed | not timed | 24117.07 ± 0.3% | 2580.82 ± 1.4% | not timed | not timed | 17739.70 ± 0.4% | | 1.00 | 0.74 | 6.88 |
| folly/literal-never-match-tricksy | 1 | 24017.62 ± 0.5% | not timed | not timed | 4791.77 ± 33.4% | 1628.12 ± 0.1% | not timed | not timed | 23946.75 ± 0.4% | | 1.00 | 5.01 | 14.75 |
| grep/every-line | 239963 | 1401.81 ± 7.3% | not timed | not timed | 942.05 ± 1.7% | 411.19 ± 35.1% | not timed | not timed | 1416.89 ± 3.2% | | 0.99 | 1.49 | 3.41 |
| grep/long-words-ascii | 5073 | 617.47 ± 0.3% | not timed | not timed | 517.36 ± 1.3% | 52.65 ± 7.2% | not timed | not timed | 618.25 ± 0.4% | | 1.00 | 1.19 | 11.73 |
| imported/leipzig/twain | 811 | 24505.64 ± 1.1% | not timed | not timed | 23528.98 ± 0.6% | 12027.62 ± 8.5% | not timed | not timed | 24533.76 ± 0.4% | | 1.00 | 1.04 | 2.04 |
| imported/leipzig/twain-insensitive | 965 | 13463.57 ± 2.2% | not timed | not timed | 7085.99 ± 1.3% | 53.57 ± 1.0% | not timed | not timed | 13690.95 ± 2.6% | | 0.98 | 1.90 | 251.33 |
| imported/leipzig/shing | 1540 | 18745.28 ± 3.1% | not timed | not timed | 16952.46 ± 0.9% | 41.57 ± 0.9% | not timed | not timed | 19142.30 ± 3.4% | | 0.98 | 1.11 | 450.89 |
| imported/leipzig/huck-saw | 262 | 17312.09 ± 5.8% | not timed | not timed | 15221.09 ± 0.5% | 42.38 ± 1.2% | not timed | not timed | 18141.52 ± 7.0% | | 0.95 | 1.14 | 408.47 |
| imported/leipzig/word-ending-nn | 262 | 641.29 ± 0.3% | not timed | not timed | 633.52 ± 0.1% | 30.42 ± 0.9% | not timed | not timed | 641.85 ± 0.2% | | 1.00 | 1.01 | 21.08 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9711.99 ± 2.1% | not timed | not timed | 4205.54 ± 5.9% | 12.55 ± 0.2% | not timed | not timed | 9878.74 ± 2.5% | | 0.98 | 2.31 | 773.71 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 15507.12 ± 4.0% | not timed | not timed | 14061.87 ± 0.8% | 22.77 ± 0.7% | not timed | not timed | 16069.85 ± 4.4% | | 0.96 | 1.10 | 680.89 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5675.19 ± 1.8% | not timed | not timed | 933.65 ± 1.1% | 13.67 ± 0.4% | not timed | not timed | 5705.08 ± 1.7% | | 0.99 | 6.08 | 415.17 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 13673.59 ± 8.7% | not timed | not timed | 633.19 ± 1.0% | 14.52 ± 0.8% | not timed | not timed | 14234.17 ± 5.4% | | 0.96 | 21.59 | 941.62 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 13352.74 ± 4.0% | not timed | not timed | 635.02 ± 0.6% | 12.32 ± 2.0% | not timed | not timed | 13580.43 ± 5.8% | | 0.98 | 21.03 | 1083.81 |
| imported/leipzig/tom-river | 2 | 10654.26 ± 3.8% | not timed | not timed | 11710.98 ± 0.6% | 40.49 ± 1.1% | not timed | not timed | 10720.84 ± 12.0% | | 0.99 | 0.91 | 263.12 |
| imported/leipzig/ing | 78424 | 628.45 ± 0.6% | not timed | not timed | 586.01 ± 0.4% | 34.59 ± 3.4% | not timed | not timed | 630.56 ± 0.8% | | 1.00 | 1.07 | 18.17 |
| imported/leipzig/ing-whitespace | 55248 | 1895.49 ± 1.8% | not timed | not timed | 2303.04 ± 0.6% | 24.44 ± 2.8% | not timed | not timed | 1909.38 ± 3.7% | | 0.99 | 0.82 | 77.57 |
| imported/leipzig/awyer-inn | 209 | 8960.81 ± 2.2% | not timed | not timed | 7076.73 ± 0.9% | 27.61 ± 0.9% | not timed | not timed | 9156.29 ± 3.1% | | 0.98 | 1.27 | 324.59 |
| imported/leipzig/quotes-bounded | 8886 | 2098.43 ± 5.1% | not timed | not timed | 3389.70 ± 0.5% | 44.34 ± 0.2% | not timed | not timed | 2185.61 ± 4.3% | | 0.96 | 0.62 | 47.32 |
| imported/leipzig/non-ascii-alternate | 2 | 21950.29 ± 2.1% | not timed | not timed | 15814.03 ± 0.4% | 63.72 ± 0.7% | not timed | not timed | 22271.87 ± 3.0% | | 0.99 | 1.39 | 344.49 |
| imported/leipzig/math-symbols | 69 | 1985.51 ± 24.3% | not timed | not timed | 638.09 ± 0.6% | 44.60 ± 1.4% | not timed | not timed | 2098.51 ± 23.8% | | 0.95 | 3.11 | 44.52 |
| imported/leipzig/bounded-strings-ending-z | 0 | 638.74 ± 0.9% | not timed | not timed | 629.18 ± 1.2% | 30.06 ± 0.7% | not timed | not timed | 638.29 ± 0.3% | | 1.00 | 1.02 | 21.25 |
| imported/lh3lh3-reb/uri | 17549 | 1004.01 ± 2.9% | not timed | not timed | 1015.51 ± 0.8% | 34.01 ± 2.5% | not timed | not timed | 1009.98 ± 2.3% | | 0.99 | 0.99 | 29.52 |
| imported/lh3lh3-reb/email | 15057 | 1297.96 ± 0.7% | not timed | not timed | 1066.01 ± 1.1% | 37.50 ± 2.9% | not timed | not timed | 1298.00 ± 1.2% | | 1.00 | 1.22 | 34.61 |
| imported/lh3lh3-reb/date | 668 | 1062.99 ± 2.0% | not timed | not timed | 965.12 ± 1.4% | 60.25 ± 5.0% | not timed | not timed | 1060.78 ± 0.8% | | 1.00 | 1.10 | 17.64 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 813.16 ± 9.1% | not timed | not timed | 475.32 ± 0.4% | 18.97 ± 1.5% | not timed | not timed | 815.69 ± 0.8% | | 1.00 | 1.71 | 42.87 |
| imported/mariomka/email | 92 | 20812.94 ± 0.6% | not timed | not timed | 25299.53 ± 1.3% | 39.03 ± 0.5% | not timed | not timed | 20871.42 ± 1.2% | | 1.00 | 0.82 | 533.24 |
| imported/mariomka/uri | 5301 | 6022.08 ± 1.1% | not timed | not timed | 7016.01 ± 5.2% | 38.98 ± 0.6% | not timed | not timed | 5978.29 ± 2.2% | | 1.01 | 0.86 | 154.50 |
| imported/mariomka/ip | 5 | 2435.05 ± 2.8% | not timed | not timed | 2429.10 ± 0.8% | 26.40 ± 0.2% | not timed | not timed | 2440.41 ± 3.3% | | 1.00 | 1.00 | 92.24 |
| imported/rsc/no-exponential | 0 | 1002.15 ± 1.1% | not timed | not timed | 643.75 ± 0.5% | 31.03 ± 0.7% | not timed | not timed | 998.53 ± 1.6% | | 1.00 | 1.56 | 32.29 |
| imported/rsc/literal | 1 | 2951.03 ± 2.3% | not timed | not timed | 2742.74 ± 0.6% | 248.20 ± 14.5% | not timed | not timed | 2968.73 ± 7.8% | | 0.99 | 1.08 | 11.89 |
| imported/rsc/not-literal | 2 | 1197.89 ± 2.5% | not timed | not timed | 1432.42 ± 0.6% | 63.31 ± 11.6% | not timed | not timed | 1209.04 ± 2.0% | | 0.99 | 0.84 | 18.92 |
| imported/rsc/match-class | 1 | 2217.64 ± 2.0% | not timed | not timed | 2763.56 ± 1.4% | 75.09 ± 9.9% | not timed | not timed | 2226.79 ± 1.0% | | 1.00 | 0.80 | 29.53 |
| imported/rsc/match-class-in-range | 1 | 2230.43 ± 5.4% | not timed | not timed | 4366.81 ± 0.6% | 77.74 ± 9.7% | not timed | not timed | 2224.33 ± 1.3% | | 1.00 | 0.51 | 28.69 |
| imported/rsc/match-class-unicode | 1 | 638.79 ± 0.8% | not timed | not timed | 596.09 ± 1.3% | 84.25 ± 0.9% | not timed | not timed | 638.50 ± 0.6% | | 1.00 | 1.07 | 7.58 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1612.65 ± 2.6% | not timed | not timed | 1513.41 ± 1.1% | 416.46 ± 1.6% | not timed | not timed | 1594.79 ± 3.6% | | 1.01 | 1.07 | 3.87 |
| imported/rsc/anchored-literal-long-non-match | 0 | 24160.09 ± 1.4% | not timed | not timed | 22820.30 ± 2.0% | 6257.21 ± 1.7% | not timed | not timed | 24134.01 ± 3.2% | | 1.00 | 1.06 | 3.86 |
| imported/rsc/anchored-literal-short-match | 4 | 850.29 ± 1.8% | not timed | not timed | 1012.34 ± 0.5% | 107.85 ± 4.2% | not timed | not timed | 851.29 ± 2.8% | | 1.00 | 0.84 | 7.88 |
| imported/rsc/anchored-literal-long-match | 4 | 12610.58 ± 2.2% | not timed | not timed | 15149.81 ± 1.6% | 1652.01 ± 3.2% | not timed | not timed | 12692.35 ± 1.4% | | 0.99 | 0.83 | 7.63 |
| imported/rsc/one-pass-short | 17 | 689.93 ± 9.6% | not timed | not timed | 480.04 ± 0.7% | 43.28 ± 19.2% | not timed | not timed | 699.66 ± 2.0% | | 0.99 | 1.44 | 15.94 |
| imported/rsc/one-pass-short-not | 17 | 468.18 ± 2.1% | not timed | not timed | 439.72 ± 0.5% | 36.95 ± 11.8% | not timed | not timed | 468.61 ± 1.2% | | 1.00 | 1.06 | 12.67 |
| imported/rsc/one-pass-long-prefix | 26 | 663.90 ± 6.3% | not timed | not timed | 550.45 ± 8.1% | 130.57 ± 4.9% | not timed | not timed | 672.37 ± 1.8% | | 0.99 | 1.21 | 5.08 |
| imported/rsc/one-pass-long-prefix-not | 26 | 671.42 ± 5.9% | not timed | not timed | 544.22 ± 0.3% | 96.96 ± 23.4% | not timed | not timed | 677.86 ± 10.3% | | 0.99 | 1.23 | 6.92 |
| imported/rsc/long-needle1 | 31 | 42015.98 ± 0.7% | not timed | not timed | 37208.26 ± 6.7% | 4.76 ± 2.3% | not timed | not timed | 42076.64 ± 0.7% | | 1.00 | 1.13 | 8822.04 |
| imported/rsc/long-needle2 | 31 | 41755.13 ± 0.8% | not timed | not timed | 257.95 ± 0.7% | 4.71 ± 3.1% | not timed | not timed | 41800.21 ± 4.6% | | 1.00 | 161.87 | 8862.55 |
| imported/rsc/easy0-32 | 26 | 2281.08 ± 2.9% | not timed | not timed | 2632.01 ± 1.5% | 190.00 ± 11.8% | not timed | not timed | 2270.32 ± 4.1% | | 1.00 | 0.87 | 12.01 |
| imported/rsc/easy0-1k | 26 | 23950.13 ± 3.1% | not timed | not timed | 18952.00 ± 0.5% | 3102.91 ± 22.8% | not timed | not timed | 23996.36 ± 0.7% | | 1.00 | 1.26 | 7.72 |
| imported/rsc/easy0-32k | 26 | 54534.05 ± 2.7% | not timed | not timed | 39602.34 ± 0.5% | 27775.48 ± 43.5% | not timed | not timed | 54511.77 ± 0.4% | | 1.00 | 1.38 | 1.96 |
| imported/rsc/easy0-1mb | 26 | 49531.85 ± 2.4% | not timed | not timed | 36340.60 ± 0.2% | 58017.48 ± 3.5% | not timed | not timed | 49482.36 ± 5.2% | | 1.00 | 1.36 | 0.85 |
| imported/rsc/easy1-32 | 19 | 1334.96 ± 6.4% | not timed | not timed | 1367.32 ± 0.7% | 178.14 ± 13.8% | not timed | not timed | 1331.74 ± 1.6% | | 1.00 | 0.98 | 7.49 |
| imported/rsc/easy1-1k | 19 | 27178.48 ± 1.3% | not timed | not timed | 27754.08 ± 1.1% | 3201.85 ± 9.4% | not timed | not timed | 27229.21 ± 5.4% | | 1.00 | 0.98 | 8.49 |
| imported/rsc/easy1-32k | 19 | 855121.21 ± 1.8% | not timed | not timed | 876507.09 ± 0.5% | 30256.52 ± 19.7% | not timed | not timed | 856781.94 ± 2.0% | | 1.00 | 0.98 | 28.26 |
| imported/rsc/easy1-1mb | 19 | 27441214.32 ± 0.5% | not timed | not timed | 27863369.20 ± 1.2% | 60056.42 ± 0.8% | not timed | not timed | 27441324.58 ± 0.3% | | 1.00 | 0.98 | 456.92 |
| imported/rsc/medium-32 | 27 | 1204.67 ± 2.6% | not timed | not timed | 1251.44 ± 15.7% | 95.20 ± 10.1% | not timed | not timed | 1214.20 ± 4.8% | | 0.99 | 0.96 | 12.65 |
| imported/rsc/medium-1k | 27 | 21478.01 ± 1.6% | not timed | not timed | 22413.71 ± 8.0% | 98.30 ± 1.6% | not timed | not timed | 21697.18 ± 1.5% | | 0.99 | 0.96 | 218.50 |
| imported/rsc/medium-32k | 27 | 675457.88 ± 0.8% | not timed | not timed | 695462.61 ± 0.2% | 64.80 ± 1.6% | not timed | not timed | 678930.27 ± 0.8% | | 0.99 | 0.97 | 10424.41 |
| imported/rsc/medium-1mb | 27 | 21776436.27 ± 0.9% | not timed | not timed | 22471232.23 ± 0.4% | 66.10 ± 0.8% | not timed | not timed | 21723543.47 ± 15.9% | | 1.00 | 0.97 | 329470.84 |
| imported/rsc/hard-32 | 58 | 572.50 ± 2.7% | not timed | not timed | 483.91 ± 0.7% | 65.30 ± 10.6% | not timed | not timed | 573.18 ± 0.4% | | 1.00 | 1.18 | 8.77 |
| imported/rsc/hard-1k | 27 | 19677.51 ± 5.3% | not timed | not timed | 19449.09 ± 0.3% | 53.27 ± 0.2% | not timed | not timed | 19883.90 ± 2.6% | | 0.99 | 1.01 | 369.42 |
| imported/rsc/hard-32k | 27 | 625734.23 ± 5.8% | not timed | not timed | 612350.48 ± 1.6% | 39.64 ± 0.5% | not timed | not timed | 605766.03 ± 4.9% | | 1.03 | 1.02 | 15786.89 |
| imported/rsc/hard-1mb | 51 | 8808662.13 ± 0.1% | not timed | not timed | 8677991.11 ± 1.0% | 39.84 ± 0.4% | not timed | not timed | 8809164.75 ± 0.2% | | 1.00 | 1.02 | 221117.11 |
| imported/rsc/reallyhard0-32 | 58 | 351.75 ± 4.4% | not timed | not timed | 291.51 ± 2.4% | 65.43 ± 10.5% | not timed | not timed | 352.17 ± 3.2% | | 1.00 | 1.21 | 5.38 |
| imported/rsc/reallyhard0-1k | 27 | 631.53 ± 0.2% | not timed | not timed | 626.82 ± 0.3% | 53.46 ± 7.0% | not timed | not timed | 631.92 ± 0.3% | | 1.00 | 1.01 | 11.81 |
| imported/rsc/reallyhard0-32k | 27 | 641.03 ± 0.3% | not timed | not timed | 642.11 ± 0.4% | 39.63 ± 0.6% | not timed | not timed | 640.90 ± 0.3% | | 1.00 | 1.00 | 16.18 |
| imported/rsc/reallyhard0-1mb | 51 | 641.35 ± 0.7% | not timed | not timed | 641.95 ± 0.8% | 39.90 ± 0.6% | not timed | not timed | 641.40 ± 0.2% | | 1.00 | 1.00 | 16.07 |
| imported/rsc/reallyreallyhard0-32 | 47 | 393.07 ± 1.6% | not timed | not timed | 264.23 ± 0.2% | 76.36 ± 17.9% | not timed | not timed | 387.02 ± 8.7% | | 1.02 | 1.49 | 5.15 |
| imported/rsc/reallyreallyhard0-1k | 16 | 9426.10 ± 0.4% | not timed | not timed | 9471.64 ± 6.2% | 41.25 ± 9.3% | not timed | not timed | 9431.67 ± 0.2% | | 1.00 | 1.00 | 228.51 |
| imported/rsc/reallyreallyhard0-32k | 16 | 49363.79 ± 1.0% | not timed | not timed | 36969.73 ± 0.2% | 30.62 ± 0.4% | not timed | not timed | 49384.65 ± 6.0% | | 1.00 | 1.34 | 1612.21 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 42361.63 ± 0.3% | not timed | not timed | 36134.75 ± 7.9% | 30.78 ± 0.7% | not timed | not timed | 42377.87 ± 0.3% | | 1.00 | 1.17 | 1376.23 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 379.95 ± 7.7% | not timed | not timed | 246.53 ± 0.1% | 76.73 ± 6.3% | not timed | not timed | 380.00 ± 5.9% | | 1.00 | 1.54 | 4.95 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 7422.91 ± 0.2% | not timed | not timed | 8999.33 ± 1.7% | 41.30 ± 0.8% | not timed | not timed | 7446.29 ± 0.1% | | 1.00 | 0.82 | 179.75 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 47468.65 ± 0.6% | not timed | not timed | 36879.67 ± 0.5% | 30.46 ± 0.7% | not timed | not timed | 47417.07 ± 0.5% | | 1.00 | 1.29 | 1558.48 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 42028.04 ± 0.3% | not timed | not timed | 36032.47 ± 0.6% | 30.71 ± 0.1% | not timed | not timed | 42068.87 ± 0.4% | | 1.00 | 1.17 | 1368.33 |
| imported/sherlock/name-sherlock | 776 | 35833.40 ± 2.1% | not timed | not timed | 33280.83 ± 0.3% | 11917.77 ± 8.4% | not timed | not timed | 36123.81 ± 1.8% | | 0.99 | 1.08 | 3.01 |
| imported/sherlock/name-holmes | 2766 | 23938.46 ± 6.6% | not timed | not timed | 25391.65 ± 0.8% | 3995.68 ± 5.8% | not timed | not timed | 24483.60 ± 7.6% | | 0.98 | 0.94 | 5.99 |
| imported/sherlock/name-sherlock-holmes | 1365 | 36444.85 ± 6.8% | not timed | not timed | 32823.53 ± 6.7% | 10730.03 ± 28.6% | not timed | not timed | 36529.45 ± 1.8% | | 1.00 | 1.11 | 3.40 |
| imported/sherlock/name-sherlock-casei | 816 | 31832.98 ± 5.4% | not timed | not timed | 10223.87 ± 0.3% | 40.32 ± 0.7% | not timed | not timed | 31901.31 ± 0.6% | | 1.00 | 3.11 | 789.60 |
| imported/sherlock/name-holmes-casei | 2802 | 19802.37 ± 1.8% | not timed | not timed | 7099.82 ± 0.3% | 54.31 ± 6.8% | not timed | not timed | 20005.77 ± 0.5% | | 0.99 | 2.79 | 364.62 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 28642.26 ± 0.6% | not timed | not timed | 9984.22 ± 0.6% | 40.27 ± 0.5% | not timed | not timed | 28647.38 ± 0.4% | | 1.00 | 2.87 | 711.29 |
| imported/sherlock/name-whitespace | 1461 | 24805.69 ± 2.4% | not timed | not timed | 26355.80 ± 3.2% | 8152.56 ± 19.1% | not timed | not timed | 24811.05 ± 6.7% | | 1.00 | 0.94 | 3.04 |
| imported/sherlock/name-alt1 | 1142 | 22856.25 ± 0.3% | not timed | not timed | 34874.20 ± 1.6% | 5215.35 ± 29.9% | not timed | not timed | 22886.66 ± 3.4% | | 1.00 | 0.66 | 4.38 |
| imported/sherlock/name-alt2 | 3542 | 15021.26 ± 0.7% | not timed | not timed | 8762.90 ± 0.7% | 41.47 ± 1.0% | not timed | not timed | 15073.96 ± 1.4% | | 1.00 | 1.71 | 362.24 |
| imported/sherlock/name-alt3 | 4507 | 10642.92 ± 1.2% | not timed | not timed | 7878.91 ± 0.7% | 13.15 ± 0.9% | not timed | not timed | 10654.43 ± 1.7% | | 1.00 | 1.35 | 809.09 |
| imported/sherlock/name-alt3-casei | 4593 | 1766.05 ± 2.0% | not timed | not timed | 1383.07 ± 0.3% | 8.29 ± 0.8% | not timed | not timed | 1766.38 ± 1.9% | | 1.00 | 1.28 | 213.01 |
| imported/sherlock/name-alt4 | 3686 | 10226.23 ± 2.4% | not timed | not timed | 8179.90 ± 0.4% | 41.36 ± 0.7% | not timed | not timed | 10224.64 ± 0.8% | | 1.00 | 1.25 | 247.24 |
| imported/sherlock/name-alt4-casei | 4254 | 3996.53 ± 3.9% | not timed | not timed | 3952.25 ± 7.2% | 23.80 ± 0.6% | not timed | not timed | 3983.54 ± 4.1% | | 1.00 | 1.01 | 167.94 |
| imported/sherlock/name-alt5 | 4028 | 12668.87 ± 8.6% | not timed | not timed | 8385.19 ± 0.8% | 28.83 ± 0.5% | not timed | not timed | 12671.60 ± 7.9% | | 1.00 | 1.51 | 439.37 |
| imported/sherlock/name-alt5-casei | 4104 | 5815.08 ± 16.1% | not timed | not timed | 3030.45 ± 0.5% | 17.56 ± 0.6% | not timed | not timed | 5666.62 ± 10.5% | | 1.03 | 1.92 | 331.11 |
| imported/sherlock/no-match-uncommon | 0 | 42358.66 ± 1.2% | not timed | not timed | 36977.50 ± 0.4% | 54110.40 ± 0.2% | not timed | not timed | 42394.92 ± 0.4% | | 1.00 | 1.15 | 0.78 |
| imported/sherlock/no-match-common | 0 | 42036.55 ± 0.3% | not timed | not timed | 36992.14 ± 5.8% | 1994.01 ± 2.8% | not timed | not timed | 42097.61 ± 0.4% | | 1.00 | 1.14 | 21.08 |
| imported/sherlock/no-match-really-common | 0 | 31206.88 ± 2.2% | not timed | not timed | 32016.18 ± 1.3% | 1991.37 ± 0.2% | not timed | not timed | 31285.14 ± 6.4% | | 1.00 | 0.97 | 15.67 |
| imported/sherlock/the-lower | 21654 | 2676.98 ± 2.8% | not timed | not timed | 2456.43 ± 0.5% | 267.93 ± 20.9% | not timed | not timed | 2707.82 ± 1.5% | | 0.99 | 1.09 | 9.99 |
| imported/sherlock/the-upper | 2223 | 18649.33 ± 2.1% | not timed | not timed | 21166.71 ± 0.7% | 3032.31 ± 13.3% | not timed | not timed | 18797.11 ± 5.3% | | 0.99 | 0.88 | 6.15 |
| imported/sherlock/the-casei | 23961 | 2512.76 ± 1.7% | not timed | not timed | 1475.69 ± 0.7% | 47.69 ± 22.0% | not timed | not timed | 2520.66 ± 2.2% | | 1.00 | 1.70 | 52.69 |
| imported/sherlock/everything-greedy | 581881 | 331.65 ± 9.3% | not timed | not timed | 200.09 ± 0.5% | 34.67 ± 34.9% | not timed | not timed | 331.55 ± 0.8% | | 1.00 | 1.66 | 9.57 |
| imported/sherlock/everything-greedy-nl | 594933 | 537.62 ± 0.2% | not timed | not timed | 256.09 ± 0.6% | 39.80 ± 0.6% | not timed | not timed | 537.28 ± 0.2% | | 1.00 | 2.10 | 13.51 |
| imported/sherlock/letters | 447175 | 68.53 ± 20.7% | not timed | not timed | 41.74 ± 0.5% | 5.48 ± 17.2% | not timed | not timed | 73.62 ± 10.7% | | 0.93 | 1.64 | 12.50 |
| imported/sherlock/letters-upper | 14180 | 475.21 ± 5.5% | not timed | not timed | 403.87 ± 1.0% | 33.57 ± 20.1% | not timed | not timed | 476.81 ± 0.3% | | 1.00 | 1.18 | 14.15 |
| imported/sherlock/letters-lower | 432995 | 74.25 ± 1.3% | not timed | not timed | 42.31 ± 0.4% | 6.27 ± 22.8% | not timed | not timed | 74.10 ± 0.9% | | 1.00 | 1.76 | 11.85 |
| imported/sherlock/words | 447639 | 132.83 ± 8.7% | not timed | not timed | 92.57 ± 0.6% | 14.98 ± 11.3% | not timed | not timed | 133.83 ± 8.4% | | 0.99 | 1.43 | 8.87 |
| imported/sherlock/before-holmes | 4073 | 13025.05 ± 5.1% | not timed | not timed | 14645.03 ± 0.6% | 27.98 ± 2.6% | not timed | not timed | 13026.70 ± 1.2% | | 1.00 | 0.89 | 465.47 |
| imported/sherlock/before-after-holmes | 2593 | 13042.91 ± 0.8% | not timed | not timed | 15974.80 ± 1.0% | 28.10 ± 0.8% | not timed | not timed | 13071.00 ± 1.4% | | 1.00 | 0.82 | 464.17 |
| imported/sherlock/holmes-cochar-watson | 150 | 8244.58 ± 1.2% | not timed | not timed | 7070.80 ± 0.3% | 41.47 ± 4.6% | not timed | not timed | 8240.53 ± 1.2% | | 1.00 | 1.17 | 198.81 |
| imported/sherlock/holmes-coword-watson | 14309 | 1322.92 ± 1.3% | not timed | not timed | 1295.71 ± 0.5% | 8.47 ± 0.8% | not timed | not timed | 1324.25 ± 0.5% | | 1.00 | 1.02 | 156.24 |
| imported/sherlock/quotes | 14437 | 1471.56 ± 0.2% | not timed | not timed | 2044.66 ± 1.8% | 40.61 ± 4.2% | not timed | not timed | 1469.25 ± 0.5% | | 1.00 | 0.72 | 36.23 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 29178.87 ± 0.6% | not timed | not timed | 28351.80 ± 0.6% | 48.14 ± 0.6% | not timed | not timed | 29198.09 ± 1.7% | | 1.00 | 1.03 | 606.17 |
| imported/sherlock/word-ending-n | 35297 | 492.53 ± 2.9% | not timed | not timed | 436.14 ± 1.1% | 28.19 ± 1.2% | not timed | not timed | 493.28 ± 1.1% | | 1.00 | 1.13 | 17.47 |
| imported/sherlock/repeated-class-negation | 2130 | 15697.07 ± 1.7% | not timed | not timed | 17871.30 ± 3.9% | 12.65 ± 0.4% | not timed | not timed | 15704.31 ± 2.0% | | 1.00 | 0.88 | 1241.21 |
| imported/sherlock/ing-suffix | 20547 | 596.06 ± 0.4% | not timed | not timed | 545.81 ± 0.3% | 34.07 ± 37.6% | not timed | not timed | 594.93 ± 1.7% | | 1.00 | 1.09 | 17.50 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1712.32 ± 4.5% | not timed | not timed | 2713.76 ± 0.6% | 24.50 ± 6.2% | not timed | not timed | 1710.56 ± 0.3% | | 1.00 | 0.63 | 69.89 |
| opt/accelerate/whole-line | 239963 | 546.59 ± 0.2% | not timed | not timed | 442.69 ± 0.3% | 113.71 ± 18.6% | not timed | not timed | 546.58 ± 3.6% | | 1.00 | 1.23 | 4.81 |
| opt/accelerate/non-dna | 16745 | 531.84 ± 4.6% | not timed | not timed | 506.42 ± 1.4% | 38.19 ± 24.7% | not timed | not timed | 534.42 ± 14.2% | | 1.00 | 1.05 | 13.93 |
| opt/backtrack/words-english | 40536 | 140.89 ± 8.9% | not timed | not timed | 122.99 ± 0.8% | 24.40 ± 10.0% | not timed | not timed | 140.06 ± 1.5% | | 1.01 | 1.15 | 5.77 |
| opt/fixed-length/too-small-ascii | 0 | 1401.37 ± 1.8% | not timed | not timed | 1005.27 ± 2.7% | 142.57 ± 0.9% | not timed | not timed | 1395.13 ± 1.5% | | 1.00 | 1.39 | 9.83 |
| opt/fixed-length/too-big-ascii | 0 | 12652.17 ± 1.2% | not timed | not timed | 8234.62 ± 0.9% | 172.17 ± 8.8% | not timed | not timed | 12715.13 ± 0.5% | | 1.00 | 1.54 | 73.49 |
| opt/fixed-length/go33484-1 | 0 | 2452133.75 ± 1.2% | not timed | not timed | 1578179.47 ± 0.7% | 104754.28 ± 15.4% | not timed | not timed | 2447529.37 ± 1.3% | | 1.00 | 1.55 | 23.41 |
| opt/fixed-length/go33484-2 | 0 | 2454403.14 ± 1.3% | not timed | not timed | 1574385.33 ± 6.3% | 48221.85 ± 5.9% | not timed | not timed | 2440960.56 ± 1.7% | | 1.01 | 1.56 | 50.90 |
| opt/fixed-length/go33484-3 | 0 | 243394.38 ± 2.8% | not timed | not timed | 158781.03 ± 9.3% | 1097.81 ± 0.7% | not timed | not timed | 244272.12 ± 2.8% | | 1.00 | 1.53 | 221.71 |
| opt/literal-alt/one-pattern | 1 | 660.36 ± 1.2% | not timed | not timed | 650.07 ± 0.6% | 0.52 ± 0.8% | not timed | not timed | 661.75 ± 1.6% | | 1.00 | 1.02 | 1266.03 |
| opt/onepass/fn-predicate | 916 | 465.24 ± 0.5% | not timed | not timed | 439.49 ± 0.8% | 231.57 ± 14.0% | not timed | not timed | 464.68 ± 8.4% | | 1.00 | 1.06 | 2.01 |
| opt/onepass/first-three-words-english | 35128 | 181.07 ± 12.8% | not timed | not timed | 242.80 ± 1.0% | 95.46 ± 3.0% | not timed | not timed | 180.82 ± 1.2% | | 1.00 | 0.75 | 1.90 |
| opt/prefilter/literal-english | 1 | 40983.95 ± 1.4% | not timed | not timed | 35815.49 ± 1.0% | 24433.86 ± 1.6% | not timed | not timed | 41298.24 ± 1.8% | | 0.99 | 1.14 | 1.68 |
| opt/prefilter/literal-casei-english | 1 | 31439.53 ± 1.8% | not timed | not timed | 11880.86 ± 1.1% | 40.72 ± 1.4% | not timed | not timed | 31497.36 ± 0.5% | | 1.00 | 2.65 | 772.15 |
| opt/prefilter/literal-russian | 1 | 41915.18 ± 0.5% | not timed | not timed | 35661.04 ± 0.2% | 2259.77 ± 5.8% | not timed | not timed | 41953.25 ± 5.5% | | 1.00 | 1.18 | 18.55 |
| opt/prefilter/literal-casei-russian | 1 | 23538.96 ± 0.8% | not timed | not timed | 8984.71 ± 1.5% | 42.59 ± 0.4% | not timed | not timed | 23628.62 ± 1.1% | | 1.00 | 2.62 | 552.74 |
| opt/prefilter/rust-functions | 948 | 12418.50 ± 1.8% | not timed | not timed | 11048.51 ± 1.8% | 2097.37 ± 0.4% | not timed | not timed | 12420.92 ± 1.5% | | 1.00 | 1.12 | 5.92 |
| opt/reverse-anchored/word-end | 1 | 43022885.09 ± 0.8% | not timed | not timed | 37550571.12 ± 0.6% | 64.07 ± 1.2% | not timed | not timed | 43044889.80 ± 0.9% | | 1.00 | 1.15 | 671450.62 |
| opt/reverse-inner/holmes | 2593 | 13010.50 ± 0.8% | not timed | not timed | 15741.54 ± 0.5% | 28.11 ± 1.0% | not timed | not timed | 13003.90 ± 1.1% | | 1.00 | 0.83 | 462.82 |
| opt/reverse-inner/email | 47 | 27795.48 ± 4.4% | not timed | not timed | 28724.20 ± 2.2% | 38.16 ± 0.7% | not timed | not timed | 27945.16 ± 1.8% | | 0.99 | 0.97 | 728.33 |
| opt/reverse-inner/factored-prefix | 3542 | 629.04 ± 0.8% | not timed | not timed | 621.55 ± 0.9% | 15.05 ± 3.6% | not timed | not timed | 629.45 ± 0.7% | | 1.00 | 1.01 | 41.79 |
| opt/reverse-inner/no-quadratic-backward | 0 | 22289.18 ± 0.8% | not timed | not timed | 643.88 ± 1.2% | 102.94 ± 0.4% | not timed | not timed | 22260.11 ± 0.8% | | 1.00 | 34.62 | 216.52 |
| opt/reverse-inner/no-quadratic-forward | 0 | 745.41 ± 2.4% | not timed | not timed | 294.63 ± 1.2% | 34.72 ± 1.1% | not timed | not timed | 745.55 ± 1.7% | | 1.00 | 2.53 | 21.47 |
| opt/reverse-suffix/holmes | 4073 | 12931.50 ± 2.0% | not timed | not timed | 14478.19 ± 0.6% | 27.98 ± 0.8% | not timed | not timed | 12949.00 ± 2.4% | | 1.00 | 0.89 | 462.20 |
| opt/reverse-suffix/no-quadratic | 0 | 22299.81 ± 0.7% | not timed | not timed | 640.36 ± 0.8% | 102.79 ± 0.5% | not timed | not timed | 22291.10 ± 4.5% | | 1.00 | 34.82 | 216.94 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 198.17 ± 3.7% | not timed | not timed | 223.07 ± 1.8% | 17.57 ± 15.9% | not timed | not timed | 201.49 ± 2.7% | | 0.98 | 0.89 | 11.28 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 200.98 ± 4.1% | not timed | not timed | 223.61 ± 9.8% | 18.85 ± 24.8% | not timed | not timed | 200.04 ± 8.1% | | 1.00 | 0.90 | 10.66 |
| reported/i1095-word-repetition/unicode-search | 512 | 152.83 ± 32.5% | not timed | not timed | 0.61 ± 0.5% | 129.82 ± 8.4% | not timed | not timed | 153.12 ± 36.8% | | 1.00 | 251.85 | 1.18 |
| reported/i1095-word-repetition/ascii-search | 256 | 344.19 ± 0.4% | not timed | not timed | 319.71 ± 0.5% | 119.13 ± 0.6% | not timed | not timed | 344.03 ± 0.3% | | 1.00 | 1.08 | 2.89 |
| reported/i13-subset-regex/original-ascii | 4094 | 9676.60 ± 1.8% | not timed | not timed | 4187.32 ± 0.5% | 12.44 ± 0.7% | not timed | not timed | 9805.61 ± 2.6% | | 0.99 | 2.31 | 777.93 |
| reported/i13-subset-regex/original-unicode | 4094 | 9655.50 ± 1.9% | not timed | not timed | 251.00 ± 1.8% | 12.44 ± 0.3% | not timed | not timed | 9760.71 ± 2.4% | | 0.99 | 38.47 | 776.17 |
| reported/i13-subset-regex/big-ascii | 1955 | 9175.29 ± 1.7% | not timed | not timed | 67.13 ± 2.6% | 10.84 ± 0.2% | not timed | not timed | 9235.65 ± 1.9% | | 0.99 | 136.69 | 846.41 |
| reported/i13-subset-regex/big-unicode | 1955 | 9156.68 ± 4.6% | not timed | not timed | 11.90 ± 55.4% | 10.85 ± 0.5% | not timed | not timed | 9173.21 ± 2.0% | | 1.00 | 769.71 | 843.67 |
| reported/i13-subset-regex/huge-ascii | 55 | 8638.14 ± 1.6% | not timed | not timed | 11.28 ± 0.5% | 10.09 ± 0.9% | not timed | not timed | 8631.92 ± 1.6% | | 1.00 | 766.05 | 856.53 |
| reported/i13-subset-regex/huge-unicode | 55 | 8553.28 ± 3.6% | not timed | not timed | 11.26 ± 0.9% | 10.12 ± 0.7% | not timed | not timed | 8590.26 ± 4.5% | | 1.00 | 759.94 | 845.13 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.67 ± 1.0% | not timed | not timed | 10.24 ± 0.7% | 10.14 ± 0.8% | not timed | not timed | 7.83 ± 0.4% | | 0.98 | 0.75 | 0.76 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.79 ± 0.1% | not timed | not timed | 11.27 ± 0.4% | 10.13 ± 0.5% | not timed | not timed | 7.82 ± 0.5% | | 1.00 | 0.69 | 0.77 |
| reported/i787-keywords/ascii | 5674 | 563.26 ± 1.3% | not timed | not timed | 153.67 ± 0.6% | 8.15 ± 0.3% | not timed | not timed | 563.97 ± 1.4% | | 1.00 | 3.67 | 69.11 |
| reported/i787-keywords/opt-ascii | 5674 | 563.50 ± 1.1% | not timed | not timed | 293.52 ± 0.4% | 12.78 ± 30.0% | not timed | not timed | 562.79 ± 1.7% | | 1.00 | 1.92 | 44.09 |
| slow/quadratic-regex-1x | 100 | 8.93 ± 0.8% | not timed | not timed | 6.78 ± 0.4% | 0.06 ± 0.4% | not timed | not timed | 8.93 ± 0.6% | | 1.00 | 1.32 | 137.39 |
| slow/quadratic-regex-2x | 199 | 4.02 ± 0.8% | not timed | not timed | 3.34 ± 0.2% | 0.02 ± 0.4% | not timed | not timed | 4.02 ± 0.2% | | 1.00 | 1.21 | 240.21 |
| slow/quadratic-haystack-1x | 100 | 30.52 ± 1.3% | not timed | not timed | 13.56 ± 0.2% | 1.31 ± 10.0% | not timed | not timed | 30.39 ± 9.8% | | 1.00 | 2.25 | 23.31 |
| slow/quadratic-haystack-2x | 200 | 27.90 ± 8.5% | not timed | not timed | 6.63 ± 0.1% | 0.71 ± 4.2% | not timed | not timed | 27.93 ± 9.5% | | 1.00 | 4.21 | 39.18 |
| unicode/codepoints/any-one | 1112064 | 378.19 ± 0.9% | not timed | not timed | 315.85 ± 2.1% | 18.47 ± 17.1% | not timed | not timed | 378.58 ± 2.0% | | 1.00 | 1.20 | 20.48 |
| unicode/codepoints/any-all | 4382592 | 291.39 ± 0.1% | not timed | not timed | 290.26 ± 0.8% | 146.80 ± 6.3% | not timed | not timed | 291.11 ± 0.5% | | 1.00 | 1.00 | 1.98 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.12 ± 0.6% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 643.47 ± 0.2% | not timed | not timed | 642.23 ± 0.1% | 182.14 ± 0.8% | not timed | not timed | 643.27 ± 0.2% | | 1.00 | 1.00 | 3.53 |
| unicode/overlapping-words/ascii | 6156 | 41.43 ± 2.2% | not timed | not timed | 51.25 ± 0.3% | 4.97 ± 2.4% | not timed | not timed | 41.23 ± 4.1% | | 1.00 | 0.81 | 8.34 |
| unicode/overlapping-words/english | 6156 | 20.56 ± 2.3% | not timed | not timed | 3.62 ± 11.6% | 2.94 ± 1.2% | not timed | not timed | 18.64 ± 3.9% | | 1.10 | 5.67 | 7.00 |
| unicode/overlapping-words/russian | 5710 | 8.30 ± 0.6% | not timed | not timed | 3.33 ± 0.2% | 7.17 ± 1.3% | not timed | not timed | 7.66 ± 1.3% | | 1.08 | 2.49 | 1.16 |
| unicode/word/boundary-any-english | 450561 | 135.99 ± 3.2% | not timed | not timed | 93.33 ± 0.4% | 11.66 ± 13.3% | not timed | not timed | 137.06 ± 1.4% | | 0.99 | 1.46 | 11.66 |
| unicode/word/boundary-long-english | 3466 | 645.27 ± 0.7% | not timed | not timed | 629.51 ± 0.8% | 37.99 ± 1.1% | not timed | not timed | 642.65 ± 0.9% | | 1.00 | 1.03 | 16.99 |
| unicode/word/around-holmes-english | 27 | 36698.73 ± 0.7% | not timed | not timed | 35328.19 ± 8.0% | 26.12 ± 1.3% | not timed | not timed | 36577.61 ± 0.8% | | 1.00 | 1.04 | 1405.09 |
| wild/bibleref/long | 874 | 605.69 ± 1.6% | not timed | not timed | 612.87 ± 0.5% | 9.48 ± 1.0% | not timed | not timed | 604.63 ± 0.9% | | 1.00 | 0.99 | 63.86 |
| wild/bibleref/short | 30 | 27.25 ± 7.4% | not timed | not timed | 37.95 ± 0.7% | 17.94 ± 7.4% | not timed | not timed | 27.46 ± 8.3% | | 0.99 | 0.72 | 1.52 |
| wild/bibleref/line | 874 | 536.45 ± 1.1% | not timed | not timed | 288.77 ± 0.7% | 10.86 ± 0.6% | not timed | not timed | 538.44 ± 5.1% | | 1.00 | 1.86 | 49.39 |
| wild/caddy/caddy | 6 | 469.96 ± 7.2% | not timed | not timed | 283.03 ± 0.5% | 88.19 ± 12.0% | not timed | not timed | 468.42 ± 2.7% | | 1.00 | 1.66 | 5.33 |
| wild/dot-star-capture/rust-src-tools | 6 | 1525.43 ± 6.7% | not timed | not timed | 351.53 ± 2.2% | 17.82 ± 1.1% | not timed | not timed | 1528.03 ± 1.0% | | 1.00 | 4.34 | 85.59 |
| wild/ruff/noqa | 84 | 569.01 ± 0.8% | not timed | not timed | 556.06 ± 1.3% | 25.51 ± 2.7% | not timed | not timed | 565.78 ± 6.7% | | 1.01 | 1.02 | 22.30 |
| wild/ruff/unnecessary-coding-comment | 16 | 1105.57 ± 2.5% | not timed | not timed | 742.00 ± 3.3% | 160.55 ± 4.2% | not timed | not timed | 1105.50 ± 2.2% | | 1.00 | 1.49 | 6.89 |
| wild/ruff/string-quote-prefix | 2972 | 1431.44 ± 8.4% | not timed | not timed | 529.03 ± 1.1% | 405.48 ± 31.0% | not timed | not timed | 1484.05 ± 10.4% | | 0.96 | 2.71 | 3.53 |
| wild/ruff/space-around-operator | 1224378 | 253.02 ± 2.3% | not timed | not timed | 247.35 ± 0.9% | 22.13 ± 1.8% | not timed | not timed | 251.23 ± 4.1% | | 1.01 | 1.02 | 11.44 |
| wild/ruff/shebang | 282 | 1019.44 ± 2.2% | not timed | not timed | 435.89 ± 0.3% | 142.48 ± 12.6% | not timed | not timed | 1022.46 ± 2.5% | | 1.00 | 2.34 | 7.15 |
| wild/rustsec-cargo-audit/original-unix | 471 | 14817.40 ± 1.5% | not timed | not timed | 16330.08 ± 1.4% | 7572.58 ± 1.3% | not timed | not timed | 14845.58 ± 0.3% | | 1.00 | 0.91 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 13966.27 ± 4.1% | not timed | not timed | 15710.67 ± 0.7% | 7001.43 ± 0.8% | not timed | not timed | 13970.98 ± 1.6% | | 1.00 | 0.89 | 1.99 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 14403.23 ± 1.3% | not timed | not timed | 16219.27 ± 6.6% | 7167.92 ± 0.3% | not timed | not timed | 14418.24 ± 1.7% | | 1.00 | 0.89 | 2.01 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 13553.66 ± 8.9% | not timed | not timed | 16019.19 ± 4.7% | 7310.44 ± 13.9% | not timed | not timed | 13570.00 ± 0.2% | | 1.00 | 0.85 | 1.85 |
| wild/url/search | 234965 | 481.22 ± 1.9% | not timed | not timed | 75.38 ± 0.9% | 2.71 ± 1.2% | not timed | not timed | 481.69 ± 0.7% | | 1.00 | 6.38 | 177.39 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 2.0% | not timed | not timed | 0.01 ± 3.0% | 0.01 ± 17.4% | not timed | not timed | 0.03 ± 18.5% | | 0.98 | 3.50 | 4.03 |
| dictionary/compile/english-15 | 1 | 0.37 ± 1.9% | not timed | not timed | 0.08 ± 1.7% | 0.12 ± 21.2% | not timed | not timed | 0.37 ± 0.8% | | 1.00 | 4.33 | 3.09 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 6.2% | not timed | not timed | 0.02 ± 3.2% | 40.12 ± 6.0% | not timed | not timed | 0.23 ± 5.3% | | 1.00 | 9.90 | 0.0058 |
| reported/i1095-word-repetition/ascii-compile | 1 | 45.49 ± 16.6% | not timed | not timed | 16.33 ± 0.2% | 63.95 ± 30.9% | not timed | not timed | 46.23 ± 1.8% | | 0.98 | 2.79 | 0.71 |
| reported/i787-keywords/compile | 1 | 42.31 ± 4.3% | not timed | not timed | 2.34 ± 0.8% | 21.12 ± 31.2% | not timed | not timed | 42.41 ± 4.9% | | 1.00 | 18.12 | 2.00 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 450.63 ± 11.0% | not timed | not timed | 160.18 ± 0.1% | 699.61 ± 16.6% | not timed | not timed | 461.09 ± 11.7% | | 0.98 | 2.81 | 0.64 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 58.45 ± 4.4% | not timed | not timed | 5.05 ± 7.4% | 51.00 ± 4.6% | not timed | not timed | 58.10 ± 5.6% | | 1.01 | 11.58 | 1.15 |
| unicode/compile/one-letter | 53 | 7.30 ± 10.8% | not timed | not timed | 6.09 ± 1.5% | 70.84 ± 9.7% | not timed | not timed | 7.31 ± 4.2% | | 1.00 | 1.20 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.08 ± 12.2% | not timed | not timed | 0.13 ± 8.6% | 73.01 ± 19.9% | not timed | not timed | 1.10 ± 4.9% | | 0.98 | 8.43 | 0.0148 |
| unicode/compile/fifty-letters-ascii | 1 | 232.02 ± 15.7% | not timed | not timed | 70.79 ± 0.4% | 247.84 ± 24.9% | not timed | not timed | 228.76 ± 3.7% | | 1.01 | 3.28 | 0.94 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 509.14 ± 13.1% | not timed | not timed | 50.06 ± 8.2% | 821.99 ± 9.7% | not timed | not timed | 513.16 ± 6.6% | | 0.99 | 10.17 | 0.62 |
| unicode/compile/match-every-line-ascii | 4 | 826.93 ± 11.4% | not timed | not timed | 196.28 ± 0.3% | 811.52 ± 4.9% | not timed | not timed | 860.79 ± 4.9% | | 0.96 | 4.21 | 1.02 |
| unicode/compile/negated-class-matches-codepoint | 1 | 405.48 ± 4.3% | not timed | not timed | 54.74 ± 0.4% | 1543.85 ± 1.3% | not timed | not timed | 423.94 ± 4.6% | | 0.96 | 7.41 | 0.26 |
| wild/bibleref/compile | 3 | 6.06 ± 10.6% | not timed | not timed | 2.38 ± 0.7% | 38.20 ± 16.7% | not timed | not timed | 6.48 ± 10.4% | | 0.94 | 2.54 | 0.16 |
| wild/url/compile | 1 | 0.73 ± 21.0% | not timed | not timed | 0.19 ± 0.6% | 0.49 ± 28.4% | not timed | not timed | 0.73 ± 4.8% | | 0.99 | 3.92 | 1.49 |

