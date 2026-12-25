# bench-regex

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | Intel(R) Xeon(R) 6975P-C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1021-aws |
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
| literal: a word | 217 | 35605.16 ± 9.1% | 11980.36 ± 0.9% | 37.66 ± 1.1% | 31998.78 ± 0.4% | 12537.14 ± 3.9% | 15.05 ± 0.4% | 113.53 ± 1.1% | 35621.98 ± 0.4% | 2.97 | 1.00 | 1.11 | 2.84 |
| literal: a word that is not there | 0 | 41553.22 ± 0.6% | 10605.08 ± 0.7% | 37.67 ± 0.7% | 35446.03 ± 1.0% | 39441.01 ± 0.3% | 14.65 ± 0.1% | 109.13 ± 0.7% | 41527.20 ± 0.2% | 3.92 | 1.00 | 1.17 | 1.05 |
| literal: one of four words | 661 | 13650.81 ± 0.8% | 1816.46 ± 0.2% | 20.61 ± 1.5% | 9692.15 ± 1.9% | 29.30 ± 0.7% | 4.37 ± 0.2% | 8.57 ± 1.7% | 13657.75 ± 1.6% | 7.52 | 1.00 | 1.41 | 465.83 |
| literal: a word in any case | 217 | 30131.93 ± 0.4% | 1948.15 ± 0.4% | 27.31 ± 0.5% | 10079.83 ± 0.3% | 58.62 ± 3.6% | refused | differs | 30171.39 ± 0.3% | 15.47 | 1.00 | 2.99 | 514.03 |
| literal: an href attribute | 33 | 28121.83 ± 0.2% | 649.46 ± 0.1% | 34.50 ± 0.6% | 28652.77 ± 2.5% | 2587.36 ± 8.3% | 10.72 ± 0.4% | 95.73 ± 0.8% | 28088.79 ± 0.2% | 43.30 | 1.00 | 0.98 | 10.87 |
| literal: a word, second text | 123 | 35592.32 ± 0.4% | 4938.31 ± 1.0% | 37.19 ± 1.4% | 31041.21 ± 2.6% | 9064.06 ± 4.6% | 19.92 ± 1.7% | 92.24 ± 1.3% | 35599.10 ± 0.1% | 7.21 | 1.00 | 1.15 | 3.93 |
| class: two capitalized words | 1331 | 1103.46 ± 0.3% | 643.19 ± 0.2% | 35.45 ± 0.6% | 613.29 ± 0.6% | 49.00 ± 2.8% | 12.77 ± 0.1% | 82.98 ± 0.2% | 1103.71 ± 0.3% | 1.72 | 1.00 | 1.80 | 22.52 |
| class: a word that ends in ing | 3399 | 612.59 ± 0.3% | 612.70 ± 0.2% | 23.97 ± 0.9% | 576.67 ± 0.2% | 35.44 ± 10.1% | 7.25 ± 0.5% | 22.96 ± 0.5% | 613.27 ± 0.4% | 1.00 | 1.00 | 1.06 | 17.29 |
| class: a word in capitals | 2332 | 1591.79 ± 0.4% | 652.32 ± 0.3% | 36.99 ± 1.2% | 605.03 ± 0.2% | 52.54 ± 5.4% | 15.38 ± 0.2% | 101.31 ± 0.1% | 1592.46 ± 4.3% | 2.44 | 1.00 | 2.63 | 30.30 |
| class: a number | 8288 | 3104.91 ± 3.4% | 896.53 ± 0.2% | 36.03 ± 2.8% | 2135.94 ± 0.4% | 51.17 ± 15.2% | 0.42 ± 0.5% | 75.20 ± 0.9% | 3111.17 ± 2.8% | 3.46 | 1.00 | 1.45 | 60.67 |
| class: two capitalized words, second text | 5359 | 548.56 ± 0.1% | 556.87 ± 0.1% | 32.14 ± 0.9% | 508.56 ± 0.4% | 42.69 ± 11.3% | 16.96 ± 0.4% | 75.95 ± 0.1% | 548.83 ± 0.4% | 0.99 | 1.00 | 1.08 | 12.85 |
| other: a word between two words | 6104 | 898.51 ± 0.3% | 636.51 ± 0.2% | 31.66 ± 1.2% | 877.54 ± 0.3% | 135.97 ± 7.1% | 9.74 ± 0.2% | 85.93 ± 0.2% | 895.75 ± 0.5% | 1.41 | 1.00 | 1.02 | 6.61 |
| other: a number before a unit, second text | 1481 | 9345.02 ± 0.3% | 1227.73 ± 0.4% | 35.48 ± 2.2% | 9268.91 ± 1.2% | 49.24 ± 8.3% | 17.61 ± 0.1% | 80.58 ± 0.6% | 9340.02 ± 1.2% | 7.61 | 1.00 | 1.01 | 189.80 |
| other: a heading's start tag | 110 | 20339.94 ± 0.2% | 788.93 ± 0.3% | 36.95 ± 1.2% | 2698.39 ± 0.3% | 1902.83 ± 4.9% | 13.31 ± 0.2% | 118.77 ± 1.1% | 20360.13 ± 0.3% | 25.78 | 1.00 | 7.54 | 10.69 |
| other: a whole word | 217 | 26974.28 ± 0.2% | 640.19 ± 0.1% | 35.91 ± 1.6% | 25668.14 ± 0.3% | 60.39 ± 1.1% | 12.70 ± 0.4% | 65.08 ± 2.0% | 26964.19 ± 3.4% | 42.13 | 1.00 | 1.05 | 446.65 |
| other: a line's first word, second text | 3716 | 2682.95 ± 2.5% | 630.80 ± 0.2% | 37.47 ± 0.8% | 2258.64 ± 0.9% | 82.16 ± 3.0% | refused | refused | 2690.25 ± 0.7% | 4.25 | 1.00 | 1.19 | 32.66 |
| other: fourteen octets before an x | 87 | 32497.31 ± 0.4% | 313.22 ± 0.9% | 9.41 ± 0.4% | 4126.97 ± 0.2% | 11.49 ± 2.0% | differs | 19.40 ± 0.1% | 32432.24 ± 0.6% | 103.75 | 1.00 | 7.87 | 2828.96 |
| other: a Greek word | 21815 | 629.72 ± 0.2% | 478.81 ± 2.4% | 50.76 ± 0.9% | 314.09 ± 0.2% | 60.76 ± 14.3% | differs | refused | 626.24 ± 1.2% | 1.32 | 1.01 | 2.00 | 10.36 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 31.82 ± 1.3% | 31.77 ± 1.4% | 1.22 ± 0.9% | 21.56 ± 0.2% | 3.22 ± 1.1% | differs | 4.81 ± 1.1% | 31.65 ± 4.2% | 1.00 | 1.01 | 1.48 | 9.89 |
| a UUID | 32895 | 29.83 ± 1.3% | 30.07 ± 0.6% | 0.94 ± 0.1% | 16.53 ± 0.1% | 3.23 ± 0.7% | 0.72 ± 0.2% | 3.84 ± 0.4% | 29.91 ± 1.2% | 0.99 | 1.00 | 1.80 | 9.23 |
| an IPv4 address | 33176 | 39.26 ± 0.3% | 39.28 ± 0.3% | 2.57 ± 0.2% | 31.77 ± 0.1% | 8.17 ± 0.5% | differs | 4.71 ± 0.6% | 39.25 ± 0.3% | 1.00 | 1.00 | 1.24 | 4.80 |
| a date and time | 32954 | 40.48 ± 1.1% | 40.47 ± 0.7% | 1.91 ± 0.4% | 23.98 ± 0.2% | 10.17 ± 0.5% | 1.34 ± 0.1% | 8.41 ± 3.3% | 40.47 ± 0.3% | 1.00 | 1.00 | 1.69 | 3.98 |
| a field path | 32606 | 33.93 ± 1.9% | 33.87 ± 1.6% | 1.35 ± 0.2% | 24.86 ± 0.1% | 3.75 ± 0.5% | differs | 3.13 ± 0.4% | 33.65 ± 2.0% | 1.00 | 1.01 | 1.36 | 9.04 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 12.73 ± 1.5% | 13.03 ± 0.8% | 12.81 ± 1.4% | 14.25 ± 0.4% | 6.74 ± 0.9% | 1.07 ± 0.4% | none | 13.00 ± 0.9% | 0.98 | 0.98 | 0.89 | 1.89 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 343.03 ± 0.3% | 343.00 ± 0.6% | 404.19 ± 4.6% | 115.05 ± 3.6% | 263.36 ± 18.1% | 735.00 ± 3.7% | 3631.77 ± 1.5% | 343.54 ± 0.8% | 1.00 | 1.00 | 2.98 | 1.30 |
| a UUID | 62 | 220.38 ± 0.5% | 220.63 ± 0.1% | 245.20 ± 0.2% | 60.55 ± 1.7% | 118.93 ± 8.1% | 265.77 ± 1.5% | 4549.57 ± 0.4% | 220.54 ± 9.7% | 1.00 | 1.00 | 3.64 | 1.85 |
| an IPv4 address | 29 | 576.13 ± 0.9% | 576.94 ± 0.4% | 754.28 ± 0.4% | 100.57 ± 0.2% | 156.93 ± 9.7% | 455.09 ± 0.9% | 8652.63 ± 1.1% | 575.72 ± 0.8% | 1.00 | 1.00 | 5.73 | 3.67 |
| a date and time | 56 | 425.65 ± 0.1% | 426.42 ± 0.3% | 517.02 ± 0.3% | 96.40 ± 0.2% | 166.23 ± 3.0% | 470.15 ± 3.9% | 4792.38 ± 2.4% | 425.88 ± 0.4% | 1.00 | 1.00 | 4.42 | 2.56 |
| a field path | 39 | 364.15 ± 0.3% | 364.01 ± 1.3% | 434.64 ± 0.3% | 105.52 ± 1.5% | 247.01 ± 1.8% | 751.01 ± 1.5% | 4744.86 ± 1.9% | 363.90 ± 0.3% | 1.00 | 1.00 | 3.45 | 1.47 |
| literal: a word | 7 | 876.61 ± 0.3% | 968.71 ± 0.3% | 1567.47 ± 0.3% | 725.45 ± 1.2% | 812.15 ± 2.5% | 1524.52 ± 3.4% | 33277.65 ± 2.2% | 876.98 ± 0.7% | 0.90 | 1.00 | 1.21 | 1.08 |
| literal: a word that is not there | 8 | 842.78 ± 0.4% | 936.19 ± 0.3% | 1472.02 ± 0.4% | 663.58 ± 0.7% | 772.05 ± 23.6% | 1415.23 ± 1.1% | 31489.97 ± 3.3% | 842.88 ± 0.4% | 0.90 | 1.00 | 1.27 | 1.09 |
| literal: one of four words | 26 | 331.99 ± 0.7% | 536.59 ± 0.5% | 677.91 ± 6.8% | 51.62 ± 0.5% | 305.07 ± 1.3% | 523.05 ± 0.5% | 15058.41 ± 2.3% | 332.30 ± 0.7% | 0.62 | 1.00 | 6.43 | 1.09 |
| literal: a word in any case | 11 | 603.87 ± 0.1% | 652.46 ± 0.2% | 882.91 ± 0.3% | 17.67 ± 1.1% | 860.53 ± 13.1% | refused | 25753.68 ± 2.4% | 604.26 ± 0.5% | 0.93 | 1.00 | 34.18 | 0.70 |
| literal: an href attribute | 12 | 454.55 ± 0.9% | 475.05 ± 0.6% | 598.21 ± 0.4% | 50.17 ± 0.3% | 621.36 ± 1.7% | 1223.37 ± 0.8% | 24034.24 ± 2.1% | 453.80 ± 0.4% | 0.96 | 1.00 | 9.06 | 0.73 |
| literal: a word, second text | 10 | 774.67 ± 0.3% | 875.82 ± 1.1% | 1328.50 ± 0.5% | 602.07 ± 0.6% | 679.60 ± 10.7% | 1230.22 ± 1.0% | 28030.38 ± 2.2% | 774.65 ± 0.2% | 0.88 | 1.00 | 1.29 | 1.14 |
| class: two capitalized words | 23 | 654.84 ± 0.3% | 703.03 ± 0.4% | 985.26 ± 0.6% | 133.70 ± 0.1% | 636.64 ± 7.7% | 1179.94 ± 1.3% | 7123.11 ± 1.6% | 654.76 ± 0.2% | 0.93 | 1.00 | 4.90 | 1.03 |
| class: a word that ends in ing | 9 | 803.80 ± 4.5% | 930.80 ± 5.2% | 1499.14 ± 0.5% | 173.11 ± 0.3% | 937.35 ± 1.0% | 1763.43 ± 0.4% | 18876.92 ± 1.8% | 805.23 ± 0.3% | 0.86 | 1.00 | 4.64 | 0.86 |
| class: a word in capitals | 16 | 764.27 ± 0.3% | 834.56 ± 0.9% | 1252.05 ± 1.2% | 180.62 ± 2.3% | 947.74 ± 1.3% | 1654.54 ± 0.6% | 9269.74 ± 0.7% | 763.84 ± 0.4% | 0.92 | 1.00 | 4.23 | 0.81 |
| class: a number | 6 | 950.61 ± 0.1% | 1058.13 ± 0.5% | 1843.29 ± 0.6% | 44.07 ± 1.2% | 1750.39 ± 1.0% | 3155.87 ± 2.2% | 28114.89 ± 1.2% | 951.14 ± 0.1% | 0.90 | 1.00 | 21.57 | 0.54 |
| class: two capitalized words, second text | 23 | 654.15 ± 0.6% | 703.49 ± 0.3% | 984.55 ± 0.4% | 135.44 ± 1.2% | 636.06 ± 13.6% | 1161.72 ± 0.6% | 7185.60 ± 1.0% | 653.62 ± 0.3% | 0.93 | 1.00 | 4.83 | 1.03 |
| other: a word between two words | 13 | 755.90 ± 0.4% | 798.94 ± 0.4% | 1181.06 ± 0.5% | 183.64 ± 1.9% | 629.58 ± 2.2% | 1267.96 ± 1.5% | 16413.85 ± 1.3% | 755.23 ± 0.5% | 0.95 | 1.00 | 4.12 | 1.20 |
| other: a number before a unit, second text | 15 | 613.04 ± 0.3% | 693.55 ± 0.3% | 980.90 ± 0.3% | 41.56 ± 0.2% | 796.90 ± 1.3% | 1453.13 ± 0.8% | 16381.84 ± 3.8% | 614.13 ± 0.6% | 0.88 | 1.00 | 14.75 | 0.77 |
| other: a heading's start tag | 13 | 474.46 ± 0.4% | 486.57 ± 0.5% | 619.36 ± 0.5% | 48.17 ± 0.1% | 779.77 ± 6.7% | 1397.86 ± 0.4% | 20334.70 ± 1.3% | 475.31 ± 0.4% | 0.98 | 1.00 | 9.85 | 0.61 |
| other: a whole word | 11 | 795.58 ± 0.3% | 868.06 ± 0.6% | 1320.18 ± 0.4% | 158.04 ± 0.4% | 728.95 ± 0.8% | 1290.65 ± 1.3% | 28185.62 ± 2.0% | 794.53 ± 0.4% | 0.92 | 1.00 | 5.03 | 1.09 |
| other: a line's first word, second text | 17 | 754.21 ± 0.2% | 817.20 ± 0.2% | 1227.52 ± 0.5% | 170.32 ± 0.4% | 885.87 ± 1.6% | refused | refused | 754.79 ± 0.5% | 0.92 | 1.00 | 4.43 | 0.85 |
| other: fourteen octets before an x | 16 | 115.56 ± 0.4% | 173.76 ± 0.2% | 193.41 ± 0.7% | 18.66 ± 0.4% | 553.21 ± 2.1% | 629.23 ± 1.2% | 15248.54 ± 1.8% | 115.61 ± 0.3% | 0.67 | 1.00 | 6.19 | 0.21 |
| other: a Greek word | 8 | 664.63 ± 0.4% | 903.78 ± 0.3% | 1462.67 ± 0.3% | 61.50 ± 0.3% | 1726.10 ± 10.6% | 3017.38 ± 0.4% | refused | 665.02 ± 0.4% | 0.74 | 1.00 | 10.81 | 0.39 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 38111.83 ± 0.5% | not timed | not timed | 28135.73 ± 0.6% | 2830.45 ± 6.3% | not timed | not timed | 38193.58 ± 0.1% | | 1.00 | 1.35 | 13.46 |
| 01-literal/sherlock-casei-en | 522 | 30039.50 ± 1.1% | not timed | not timed | 8481.49 ± 0.2% | 40.28 ± 0.7% | not timed | not timed | 30085.37 ± 1.1% | | 1.00 | 3.54 | 745.69 |
| 01-literal/sherlock-ru | 724 | 35183.49 ± 0.9% | not timed | not timed | 27566.30 ± 0.4% | 1590.11 ± 9.3% | not timed | not timed | 35457.46 ± 0.7% | | 0.99 | 1.28 | 22.13 |
| 01-literal/sherlock-casei-ru | 746 | 10931.66 ± 4.7% | not timed | not timed | 6533.34 ± 4.2% | 42.79 ± 1.1% | not timed | not timed | 10982.71 ± 0.3% | | 1.00 | 1.67 | 255.45 |
| 01-literal/sherlock-zh | 30 | 39837.03 ± 3.7% | not timed | not timed | 34391.87 ± 0.1% | 1610.96 ± 0.6% | not timed | not timed | 39845.40 ± 0.3% | | 1.00 | 1.16 | 24.73 |
| 02-literal-alternate/sherlock-en | 714 | 12546.89 ± 0.4% | not timed | not timed | 9461.44 ± 0.3% | 22.34 ± 11.5% | not timed | not timed | 12569.94 ± 0.5% | | 1.00 | 1.33 | 561.71 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2246.74 ± 1.0% | not timed | not timed | 2313.78 ± 0.2% | 13.67 ± 0.5% | not timed | not timed | 2253.54 ± 1.4% | | 1.00 | 0.97 | 164.40 |
| 02-literal-alternate/sherlock-ru | 899 | 9229.17 ± 2.3% | not timed | not timed | 5096.23 ± 0.3% | 29.05 ± 1.1% | not timed | not timed | 9369.56 ± 0.2% | | 0.99 | 1.81 | 317.72 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2334.20 ± 0.5% | not timed | not timed | 1250.54 ± 0.3% | 11.75 ± 0.4% | not timed | not timed | 2342.95 ± 1.2% | | 1.00 | 1.87 | 198.72 |
| 02-literal-alternate/sherlock-zh | 207 | 16960.93 ± 0.2% | not timed | not timed | 10797.97 ± 0.1% | 41.70 ± 0.6% | not timed | not timed | 16959.05 ± 0.3% | | 1.00 | 1.57 | 406.77 |
| 03-date/ascii | 111817 | 147.51 ± 5.6% | not timed | not timed | 110.71 ± 0.6% | 0.27 ± 6.5% | not timed | not timed | 148.19 ± 0.3% | | 1.00 | 1.33 | 545.47 |
| 04-ruff-noqa/real | 84 | 572.86 ± 0.3% | not timed | not timed | 577.59 ± 0.3% | 25.72 ± 1.6% | not timed | not timed | 572.78 ± 0.2% | | 1.00 | 0.99 | 22.28 |
| 04-ruff-noqa/tweaked | 44 | 952.30 ± 2.9% | not timed | not timed | 573.91 ± 0.2% | 391.79 ± 12.6% | not timed | not timed | 966.55 ± 2.6% | | 0.99 | 1.66 | 2.43 |
| 05-lexer-veryl/single | 124800 | 5.50 ± 2.5% | not timed | not timed | 5.91 ± 0.3% | 0.27 ± 8.0% | not timed | not timed | 5.53 ± 4.9% | | 0.99 | 0.93 | 20.50 |
| 06-cloud-flare-redos/original | 107 | 527.19 ± 0.2% | not timed | not timed | 262.53 ± 0.2% | 32.27 ± 1.0% | not timed | not timed | 527.05 ± 0.1% | | 1.00 | 2.01 | 16.34 |
| 06-cloud-flare-redos/simplified-short | 102 | 456.32 ± 1.4% | not timed | not timed | 267.93 ± 4.9% | 35.31 ± 0.3% | not timed | not timed | 456.33 ± 0.2% | | 1.00 | 1.70 | 12.92 |
| 06-cloud-flare-redos/simplified-long | 10000 | 614.53 ± 0.1% | not timed | not timed | 280.09 ± 3.3% | 38.24 ± 0.8% | not timed | not timed | 614.12 ± 0.2% | | 1.00 | 2.19 | 16.07 |
| 07-unicode-character-data/parse-line | 558784 | 247.15 ± 4.2% | not timed | not timed | 214.51 ± 0.3% | 53.90 ± 2.5% | not timed | not timed | 249.89 ± 4.2% | | 0.99 | 1.15 | 4.59 |
| 08-words/all-english | 56691 | 137.41 ± 0.9% | not timed | not timed | 93.70 ± 0.5% | 14.30 ± 12.6% | not timed | not timed | 137.77 ± 1.3% | | 1.00 | 1.47 | 9.61 |
| 08-words/long-english | 839 | 655.59 ± 0.3% | not timed | not timed | 626.07 ± 0.4% | 38.03 ± 0.4% | not timed | not timed | 655.82 ± 0.1% | | 1.00 | 1.05 | 17.24 |
| 09-aws-keys/full | 0 | 1086.31 ± 6.2% | not timed | not timed | 587.38 ± 0.3% | 83.73 ± 6.8% | not timed | not timed | 1066.30 ± 11.6% | | 1.02 | 1.85 | 12.97 |
| 09-aws-keys/quick | 0 | 1283.87 ± 12.6% | not timed | not timed | 913.06 ± 2.6% | 459.20 ± 19.8% | not timed | not timed | 1284.51 ± 4.0% | | 1.00 | 1.41 | 2.80 |
| 10-bounded-repeat/letters-en | 1833 | 601.92 ± 0.8% | not timed | not timed | 550.96 ± 0.5% | 23.95 ± 0.4% | not timed | not timed | 602.13 ± 2.5% | | 1.00 | 1.09 | 25.13 |
| 10-bounded-repeat/letters-ru | 3475 | 528.47 ± 1.4% | not timed | not timed | 495.79 ± 0.3% | 25.24 ± 6.7% | not timed | not timed | 529.35 ± 1.1% | | 1.00 | 1.07 | 20.94 |
| 10-bounded-repeat/context | 53 | 121.76 ± 2.8% | not timed | not timed | 74.31 ± 1.3% | 24.36 ± 0.4% | not timed | not timed | 121.11 ± 2.4% | | 1.01 | 1.64 | 5.00 |
| 10-bounded-repeat/capitals | 11 | 671.16 ± 8.2% | not timed | not timed | 642.51 ± 0.1% | 44.60 ± 0.8% | not timed | not timed | 671.16 ± 8.0% | | 1.00 | 1.04 | 15.05 |
| 11-unstructured-to-json/extract | 600 | 87.40 ± 0.4% | not timed | not timed | 81.43 ± 0.6% | 62.99 ± 0.9% | not timed | not timed | 87.33 ± 0.5% | | 1.00 | 1.07 | 1.39 |
| 12-dictionary/single | 1 | 570.53 ± 3.6% | not timed | not timed | 547.58 ± 0.2% | 0.52 ± 5.0% | not timed | not timed | 569.57 ± 1.3% | | 1.00 | 1.04 | 1103.53 |
| 14-quadratic/1x | 100 | 31.17 ± 1.0% | not timed | not timed | 13.52 ± 5.0% | 1.26 ± 2.2% | not timed | not timed | 31.15 ± 0.5% | | 1.00 | 2.31 | 24.71 |
| 14-quadratic/2x | 200 | 28.25 ± 10.1% | not timed | not timed | 6.63 ± 0.1% | 0.70 ± 0.7% | not timed | not timed | 28.42 ± 0.8% | | 0.99 | 4.26 | 40.54 |
| 14-quadratic/10x | 1000 | 14.49 ± 0.9% | not timed | not timed | 1.30 ± 0.1% | 0.15 ± 1.2% | not timed | not timed | 14.51 ± 0.2% | | 1.00 | 11.17 | 95.09 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.43 ± 0.3% | not timed | not timed | 0.45 ± 0.6% | 0.67 ± 2.5% | not timed | not timed | 1.42 ± 0.7% | | 1.00 | 3.16 | 2.13 |
| 04-ruff-noqa/compile-real | 1 | 168.68 ± 0.5% | not timed | not timed | 15.83 ± 0.5% | 176.47 ± 1.7% | not timed | not timed | 168.75 ± 0.2% | | 1.00 | 10.66 | 0.96 |
| 05-lexer-veryl/compile-single | 1 | 19.04 ± 1.1% | not timed | not timed | 3.06 ± 0.5% | 7.98 ± 2.8% | not timed | not timed | 19.01 ± 0.6% | | 1.00 | 6.22 | 2.39 |
| 07-unicode-character-data/compile | 1 | 165.33 ± 0.4% | not timed | not timed | 32.77 ± 0.3% | 44.67 ± 1.1% | not timed | not timed | 165.22 ± 0.3% | | 1.00 | 5.05 | 3.70 |
| 09-aws-keys/compile-full | 1 | 61.40 ± 0.5% | not timed | not timed | 9.10 ± 0.8% | 28.65 ± 1.5% | not timed | not timed | 61.14 ± 1.0% | | 1.00 | 6.75 | 2.14 |
| 09-aws-keys/compile-quick | 1 | 242.31 ± 0.4% | not timed | not timed | 60.75 ± 0.3% | 167.79 ± 3.0% | not timed | not timed | 242.77 ± 0.6% | | 1.00 | 3.99 | 1.44 |
| 10-bounded-repeat/compile-context | 1 | 66.31 ± 0.4% | not timed | not timed | 14.66 ± 0.3% | 21.14 ± 1.0% | not timed | not timed | 66.23 ± 0.2% | | 1.00 | 4.52 | 3.14 |
| 10-bounded-repeat/compile-capitals | 1 | 90.28 ± 0.7% | not timed | not timed | 11.02 ± 0.2% | 29.97 ± 1.2% | not timed | not timed | 89.60 ± 4.8% | | 1.01 | 8.19 | 3.01 |
| 11-unstructured-to-json/compile | 1 | 251.32 ± 1.0% | not timed | not timed | 50.93 ± 0.3% | 84.30 ± 1.2% | not timed | not timed | 252.94 ± 5.2% | | 0.99 | 4.93 | 2.98 |
| 12-dictionary/compile-single | 1 | 0.37 ± 7.3% | not timed | not timed | 0.09 ± 1.6% | 0.12 ± 32.7% | not timed | not timed | 0.37 ± 0.7% | | 1.00 | 4.24 | 3.02 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.30 ± 1.3% | not timed | not timed | 7.73 ± 0.3% | 0.74 ± 15.9% | not timed | not timed | 7.36 ± 4.2% | | 0.99 | 0.94 | 9.86 |
| dictionary/search/english-10 | 690 | 426.86 ± 6.9% | not timed | not timed | 130.78 ± 1.4% | 0.01 ± 0.6% | not timed | not timed | 425.98 ± 6.8% | | 1.00 | 3.26 | 65170.71 |
| dictionary/search/english-15 | 15 | 574.49 ± 1.5% | not timed | not timed | 549.09 ± 0.2% | 0.50 ± 0.6% | not timed | not timed | 574.28 ± 1.5% | | 1.00 | 1.05 | 1151.83 |
| folly/awyer-inn-busted | 1 | 23595.99 ± 0.1% | not timed | not timed | 136.01 ± 0.5% | 55.96 ± 0.4% | not timed | not timed | 23614.76 ± 0.2% | | 1.00 | 173.49 | 421.63 |
| folly/literal-never-match-rare | 0 | 29457.84 ± 0.3% | not timed | not timed | 28484.09 ± 0.3% | 28973.39 ± 0.2% | not timed | not timed | 29474.39 ± 0.1% | | 1.00 | 1.03 | 1.02 |
| folly/literal-never-match-frequent | 0 | 18908.03 ± 0.3% | not timed | not timed | 28359.97 ± 0.2% | 2576.43 ± 0.3% | not timed | not timed | 18937.49 ± 0.2% | | 1.00 | 0.67 | 7.34 |
| folly/literal-never-match-tricksy | 1 | 23747.35 ± 0.2% | not timed | not timed | 5652.31 ± 1.5% | 1631.73 ± 0.0% | not timed | not timed | 23729.99 ± 0.1% | | 1.00 | 4.20 | 14.55 |
| grep/every-line | 239963 | 1480.92 ± 2.6% | not timed | not timed | 943.33 ± 0.3% | 404.46 ± 20.8% | not timed | not timed | 1485.22 ± 0.8% | | 1.00 | 1.57 | 3.66 |
| grep/long-words-ascii | 5073 | 632.58 ± 0.4% | not timed | not timed | 518.76 ± 0.3% | 53.49 ± 7.0% | not timed | not timed | 632.68 ± 0.1% | | 1.00 | 1.22 | 11.83 |
| imported/leipzig/twain | 811 | 28829.71 ± 0.9% | not timed | not timed | 27710.05 ± 0.1% | 12682.42 ± 10.0% | not timed | not timed | 28866.78 ± 0.6% | | 1.00 | 1.04 | 2.27 |
| imported/leipzig/twain-insensitive | 965 | 13942.14 ± 3.9% | not timed | not timed | 7484.74 ± 0.6% | 53.75 ± 1.6% | not timed | not timed | 14133.75 ± 2.0% | | 0.99 | 1.86 | 259.39 |
| imported/leipzig/shing | 1540 | 20794.10 ± 4.4% | not timed | not timed | 17951.86 ± 0.2% | 41.77 ± 0.6% | not timed | not timed | 21035.36 ± 1.6% | | 0.99 | 1.16 | 497.78 |
| imported/leipzig/huck-saw | 262 | 18583.76 ± 3.9% | not timed | not timed | 15783.22 ± 0.4% | 42.54 ± 0.5% | not timed | not timed | 19226.98 ± 4.4% | | 0.97 | 1.18 | 436.82 |
| imported/leipzig/word-ending-nn | 262 | 639.09 ± 0.1% | not timed | not timed | 641.93 ± 0.9% | 30.43 ± 0.8% | not timed | not timed | 639.17 ± 0.2% | | 1.00 | 1.00 | 21.00 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10299.58 ± 1.5% | not timed | not timed | 4219.79 ± 0.3% | 12.53 ± 1.6% | not timed | not timed | 10370.87 ± 1.1% | | 0.99 | 2.44 | 822.23 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 16301.41 ± 3.9% | not timed | not timed | 14597.50 ± 0.4% | 22.78 ± 0.8% | not timed | not timed | 16867.39 ± 5.3% | | 0.97 | 1.12 | 715.75 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5735.86 ± 1.3% | not timed | not timed | 963.76 ± 0.7% | 13.69 ± 0.3% | not timed | not timed | 5772.79 ± 1.2% | | 0.99 | 5.95 | 418.91 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 14629.88 ± 3.5% | not timed | not timed | 640.03 ± 0.5% | 14.57 ± 0.6% | not timed | not timed | 15117.29 ± 3.7% | | 0.97 | 22.86 | 1003.88 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 14010.57 ± 5.3% | not timed | not timed | 640.11 ± 0.8% | 12.50 ± 2.2% | not timed | not timed | 14048.87 ± 7.7% | | 1.00 | 21.89 | 1120.69 |
| imported/leipzig/tom-river | 2 | 11117.64 ± 2.2% | not timed | not timed | 12004.59 ± 0.3% | 40.95 ± 1.2% | not timed | not timed | 11292.28 ± 2.4% | | 0.98 | 0.93 | 271.46 |
| imported/leipzig/ing | 78424 | 626.22 ± 0.8% | not timed | not timed | 590.64 ± 1.5% | 33.49 ± 5.3% | not timed | not timed | 626.01 ± 0.7% | | 1.00 | 1.06 | 18.70 |
| imported/leipzig/ing-whitespace | 55248 | 1883.66 ± 1.0% | not timed | not timed | 2321.13 ± 0.7% | 24.54 ± 2.4% | not timed | not timed | 1887.32 ± 0.8% | | 1.00 | 0.81 | 76.76 |
| imported/leipzig/awyer-inn | 209 | 9171.48 ± 2.2% | not timed | not timed | 7551.37 ± 2.7% | 27.72 ± 0.6% | not timed | not timed | 9289.40 ± 2.3% | | 0.99 | 1.21 | 330.90 |
| imported/leipzig/quotes-bounded | 8886 | 2219.21 ± 2.8% | not timed | not timed | 3424.37 ± 0.1% | 44.39 ± 1.2% | not timed | not timed | 2228.95 ± 2.6% | | 1.00 | 0.65 | 49.99 |
| imported/leipzig/non-ascii-alternate | 2 | 24574.09 ± 1.6% | not timed | not timed | 16426.71 ± 0.5% | 62.80 ± 0.8% | not timed | not timed | 24606.92 ± 2.0% | | 1.00 | 1.50 | 391.28 |
| imported/leipzig/math-symbols | 69 | 2189.12 ± 15.2% | not timed | not timed | 641.83 ± 0.9% | 44.63 ± 1.2% | not timed | not timed | 2341.39 ± 19.1% | | 0.93 | 3.41 | 49.05 |
| imported/leipzig/bounded-strings-ending-z | 0 | 643.26 ± 0.4% | not timed | not timed | 642.43 ± 0.9% | 30.30 ± 0.9% | not timed | not timed | 643.17 ± 0.2% | | 1.00 | 1.00 | 21.23 |
| imported/lh3lh3-reb/uri | 17549 | 1078.40 ± 0.9% | not timed | not timed | 1060.94 ± 0.7% | 34.43 ± 2.9% | not timed | not timed | 1080.15 ± 1.0% | | 1.00 | 1.02 | 31.32 |
| imported/lh3lh3-reb/email | 15057 | 1407.76 ± 16.3% | not timed | not timed | 1084.95 ± 0.3% | 37.82 ± 3.2% | not timed | not timed | 1491.99 ± 14.5% | | 0.94 | 1.30 | 37.22 |
| imported/lh3lh3-reb/date | 668 | 1173.09 ± 14.9% | not timed | not timed | 977.14 ± 2.2% | 61.17 ± 6.9% | not timed | not timed | 1233.29 ± 12.2% | | 0.95 | 1.20 | 19.18 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 822.46 ± 7.2% | not timed | not timed | 478.83 ± 1.7% | 19.19 ± 2.1% | not timed | not timed | 832.37 ± 3.1% | | 0.99 | 1.72 | 42.86 |
| imported/mariomka/email | 92 | 22623.51 ± 0.7% | not timed | not timed | 26422.47 ± 2.1% | 38.72 ± 2.7% | not timed | not timed | 22647.97 ± 0.6% | | 1.00 | 0.86 | 584.32 |
| imported/mariomka/uri | 5301 | 6411.65 ± 1.1% | not timed | not timed | 7230.60 ± 0.2% | 38.80 ± 0.4% | not timed | not timed | 6418.58 ± 0.2% | | 1.00 | 0.89 | 165.26 |
| imported/mariomka/ip | 5 | 2487.73 ± 2.6% | not timed | not timed | 2444.99 ± 2.2% | 26.37 ± 0.3% | not timed | not timed | 2483.35 ± 2.7% | | 1.00 | 1.02 | 94.36 |
| imported/rsc/no-exponential | 0 | 969.26 ± 7.6% | not timed | not timed | 648.95 ± 10.5% | 31.18 ± 5.0% | not timed | not timed | 969.07 ± 1.0% | | 1.00 | 1.49 | 31.09 |
| imported/rsc/literal | 1 | 2962.86 ± 1.8% | not timed | not timed | 2767.28 ± 0.2% | 263.32 ± 13.0% | not timed | not timed | 2968.51 ± 7.8% | | 1.00 | 1.07 | 11.25 |
| imported/rsc/not-literal | 2 | 1232.20 ± 6.6% | not timed | not timed | 1439.87 ± 7.1% | 64.30 ± 3.1% | not timed | not timed | 1228.68 ± 5.6% | | 1.00 | 0.86 | 19.16 |
| imported/rsc/match-class | 1 | 2451.04 ± 12.1% | not timed | not timed | 2862.59 ± 0.2% | 75.72 ± 7.6% | not timed | not timed | 2450.79 ± 1.0% | | 1.00 | 0.86 | 32.37 |
| imported/rsc/match-class-in-range | 1 | 2452.61 ± 0.4% | not timed | not timed | 4397.21 ± 0.8% | 78.87 ± 8.9% | not timed | not timed | 2447.23 ± 1.9% | | 1.00 | 0.56 | 31.10 |
| imported/rsc/match-class-unicode | 1 | 640.33 ± 0.2% | not timed | not timed | 598.48 ± 0.1% | 84.07 ± 1.1% | not timed | not timed | 640.71 ± 0.3% | | 1.00 | 1.07 | 7.62 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1598.44 ± 3.6% | not timed | not timed | 1477.47 ± 0.2% | 419.39 ± 2.0% | not timed | not timed | 1599.07 ± 2.9% | | 1.00 | 1.08 | 3.81 |
| imported/rsc/anchored-literal-long-non-match | 0 | 24154.52 ± 1.7% | not timed | not timed | 22173.65 ± 1.2% | 6262.30 ± 2.0% | not timed | not timed | 24133.28 ± 1.8% | | 1.00 | 1.09 | 3.86 |
| imported/rsc/anchored-literal-short-match | 4 | 887.00 ± 3.0% | not timed | not timed | 1018.04 ± 1.1% | 111.41 ± 11.6% | not timed | not timed | 890.74 ± 5.8% | | 1.00 | 0.87 | 7.96 |
| imported/rsc/anchored-literal-long-match | 4 | 13238.62 ± 3.0% | not timed | not timed | 15306.87 ± 0.6% | 1642.85 ± 3.3% | not timed | not timed | 13371.40 ± 1.9% | | 0.99 | 0.86 | 8.06 |
| imported/rsc/one-pass-short | 17 | 681.07 ± 11.6% | not timed | not timed | 487.46 ± 1.5% | 42.73 ± 7.4% | not timed | not timed | 693.13 ± 3.5% | | 0.98 | 1.40 | 15.94 |
| imported/rsc/one-pass-short-not | 17 | 470.13 ± 2.0% | not timed | not timed | 447.44 ± 0.8% | 37.48 ± 13.5% | not timed | not timed | 469.55 ± 9.9% | | 1.00 | 1.05 | 12.54 |
| imported/rsc/one-pass-long-prefix | 26 | 664.48 ± 2.1% | not timed | not timed | 554.07 ± 16.8% | 136.50 ± 14.7% | not timed | not timed | 674.20 ± 2.2% | | 0.99 | 1.20 | 4.87 |
| imported/rsc/one-pass-long-prefix-not | 26 | 672.51 ± 5.9% | not timed | not timed | 550.26 ± 0.6% | 91.46 ± 22.6% | not timed | not timed | 674.41 ± 2.3% | | 1.00 | 1.22 | 7.35 |
| imported/rsc/long-needle1 | 31 | 41460.77 ± 0.1% | not timed | not timed | 36707.65 ± 0.3% | 4.84 ± 1.7% | not timed | not timed | 41482.86 ± 0.1% | | 1.00 | 1.13 | 8568.47 |
| imported/rsc/long-needle2 | 31 | 41184.96 ± 0.1% | not timed | not timed | 260.09 ± 0.1% | 4.82 ± 2.4% | not timed | not timed | 41156.67 ± 0.3% | | 1.00 | 158.35 | 8548.61 |
| imported/rsc/easy0-32 | 26 | 2339.83 ± 2.3% | not timed | not timed | 2659.83 ± 0.8% | 194.78 ± 10.1% | not timed | not timed | 2343.84 ± 8.2% | | 1.00 | 0.88 | 12.01 |
| imported/rsc/easy0-1k | 26 | 23327.27 ± 1.5% | not timed | not timed | 19002.56 ± 0.3% | 3119.48 ± 5.1% | not timed | not timed | 23401.54 ± 2.3% | | 1.00 | 1.23 | 7.48 |
| imported/rsc/easy0-32k | 26 | 53322.42 ± 0.2% | not timed | not timed | 39691.26 ± 9.6% | 27610.59 ± 19.8% | not timed | not timed | 53321.65 ± 1.9% | | 1.00 | 1.34 | 1.93 |
| imported/rsc/easy0-1mb | 26 | 48294.72 ± 1.6% | not timed | not timed | 35438.55 ± 0.2% | 56216.08 ± 8.3% | not timed | not timed | 48308.61 ± 0.1% | | 1.00 | 1.36 | 0.86 |
| imported/rsc/easy1-32 | 19 | 1336.16 ± 3.5% | not timed | not timed | 1382.08 ± 0.2% | 154.16 ± 8.5% | not timed | not timed | 1336.22 ± 1.3% | | 1.00 | 0.97 | 8.67 |
| imported/rsc/easy1-1k | 19 | 27255.66 ± 1.6% | not timed | not timed | 28145.98 ± 0.8% | 3244.11 ± 8.7% | not timed | not timed | 27353.94 ± 3.7% | | 1.00 | 0.97 | 8.40 |
| imported/rsc/easy1-32k | 19 | 858802.32 ± 0.5% | not timed | not timed | 885167.84 ± 0.3% | 29648.83 ± 13.4% | not timed | not timed | 858156.75 ± 2.0% | | 1.00 | 0.97 | 28.97 |
| imported/rsc/easy1-1mb | 19 | 27481673.88 ± 0.6% | not timed | not timed | 28373285.61 ± 0.5% | 58791.35 ± 0.3% | not timed | not timed | 27481861.74 ± 0.3% | | 1.00 | 0.97 | 467.44 |
| imported/rsc/medium-32 | 27 | 1237.03 ± 0.3% | not timed | not timed | 1267.65 ± 0.4% | 84.86 ± 16.8% | not timed | not timed | 1217.99 ± 3.7% | | 1.02 | 0.98 | 14.58 |
| imported/rsc/medium-1k | 27 | 21807.10 ± 0.9% | not timed | not timed | 22492.69 ± 18.2% | 98.41 ± 0.8% | not timed | not timed | 21778.53 ± 1.3% | | 1.00 | 0.97 | 221.60 |
| imported/rsc/medium-32k | 27 | 686345.41 ± 0.6% | not timed | not timed | 702531.26 ± 1.5% | 64.85 ± 0.5% | not timed | not timed | 681362.90 ± 12.8% | | 1.01 | 0.98 | 10583.82 |
| imported/rsc/medium-1mb | 27 | 21923589.65 ± 0.6% | not timed | not timed | 22420796.08 ± 11.8% | 66.38 ± 0.3% | not timed | not timed | 21846847.29 ± 4.7% | | 1.00 | 0.98 | 330255.51 |
| imported/rsc/hard-32 | 58 | 573.04 ± 2.6% | not timed | not timed | 481.44 ± 0.5% | 58.60 ± 9.7% | not timed | not timed | 573.91 ± 0.1% | | 1.00 | 1.19 | 9.78 |
| imported/rsc/hard-1k | 27 | 20322.23 ± 2.5% | not timed | not timed | 19372.15 ± 0.4% | 53.25 ± 0.4% | not timed | not timed | 20688.75 ± 3.5% | | 0.98 | 1.05 | 381.65 |
| imported/rsc/hard-32k | 27 | 635419.03 ± 4.6% | not timed | not timed | 613080.98 ± 0.8% | 39.71 ± 0.5% | not timed | not timed | 642310.23 ± 1.9% | | 0.99 | 1.04 | 16001.86 |
| imported/rsc/hard-1mb | 51 | 10670519.55 ± 4.7% | not timed | not timed | 8677904.82 ± 2.3% | 39.77 ± 5.8% | not timed | not timed | 10583200.74 ± 2.5% | | 1.01 | 1.23 | 268338.01 |
| imported/rsc/reallyhard0-32 | 58 | 335.72 ± 2.5% | not timed | not timed | 292.47 ± 0.5% | 58.73 ± 9.8% | not timed | not timed | 334.57 ± 0.5% | | 1.00 | 1.15 | 5.72 |
| imported/rsc/reallyhard0-1k | 27 | 633.03 ± 0.1% | not timed | not timed | 628.12 ± 0.2% | 53.56 ± 0.3% | not timed | not timed | 632.80 ± 0.3% | | 1.00 | 1.01 | 11.82 |
| imported/rsc/reallyhard0-32k | 27 | 642.22 ± 0.1% | not timed | not timed | 643.48 ± 0.1% | 39.59 ± 1.1% | not timed | not timed | 642.86 ± 0.2% | | 1.00 | 1.00 | 16.22 |
| imported/rsc/reallyhard0-1mb | 51 | 642.71 ± 0.2% | not timed | not timed | 642.87 ± 0.3% | 39.92 ± 0.5% | not timed | not timed | 642.71 ± 0.4% | | 1.00 | 1.00 | 16.10 |
| imported/rsc/reallyreallyhard0-32 | 47 | 393.52 ± 2.0% | not timed | not timed | 264.80 ± 0.3% | 74.78 ± 8.7% | not timed | not timed | 393.39 ± 9.7% | | 1.00 | 1.49 | 5.26 |
| imported/rsc/reallyreallyhard0-1k | 16 | 9432.44 ± 1.2% | not timed | not timed | 9642.74 ± 0.3% | 41.49 ± 0.4% | not timed | not timed | 9442.84 ± 0.2% | | 1.00 | 0.98 | 227.34 |
| imported/rsc/reallyreallyhard0-32k | 16 | 48197.31 ± 0.1% | not timed | not timed | 37279.52 ± 0.2% | 30.75 ± 7.2% | not timed | not timed | 48222.50 ± 0.1% | | 1.00 | 1.29 | 1567.26 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 41360.37 ± 0.1% | not timed | not timed | 35285.12 ± 0.5% | 30.84 ± 0.7% | not timed | not timed | 41360.26 ± 0.2% | | 1.00 | 1.17 | 1340.92 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 376.18 ± 4.2% | not timed | not timed | 247.40 ± 0.1% | 73.88 ± 12.3% | not timed | not timed | 381.86 ± 1.3% | | 0.99 | 1.52 | 5.09 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 7406.45 ± 0.5% | not timed | not timed | 9080.06 ± 1.0% | 41.50 ± 0.3% | not timed | not timed | 7417.76 ± 0.1% | | 1.00 | 0.82 | 178.47 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 46245.83 ± 1.0% | not timed | not timed | 36897.90 ± 0.2% | 30.29 ± 1.2% | not timed | not timed | 46276.53 ± 0.3% | | 1.00 | 1.25 | 1526.76 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 41122.93 ± 0.1% | not timed | not timed | 35268.93 ± 0.2% | 30.41 ± 0.6% | not timed | not timed | 41133.18 ± 6.9% | | 1.00 | 1.17 | 1352.18 |
| imported/sherlock/name-sherlock | 776 | 34977.34 ± 4.8% | not timed | not timed | 32511.82 ± 0.3% | 11363.50 ± 8.9% | not timed | not timed | 35501.99 ± 1.9% | | 0.99 | 1.08 | 3.08 |
| imported/sherlock/name-holmes | 2766 | 22504.97 ± 7.6% | not timed | not timed | 24735.03 ± 6.3% | 4285.34 ± 4.1% | not timed | not timed | 23345.59 ± 8.1% | | 0.96 | 0.91 | 5.25 |
| imported/sherlock/name-sherlock-holmes | 1365 | 35238.15 ± 5.8% | not timed | not timed | 32029.91 ± 0.3% | 10492.55 ± 17.8% | not timed | not timed | 35630.56 ± 0.2% | | 0.99 | 1.10 | 3.36 |
| imported/sherlock/name-sherlock-casei | 816 | 31148.84 ± 0.6% | not timed | not timed | 10229.39 ± 0.4% | 39.94 ± 0.6% | not timed | not timed | 31148.10 ± 0.1% | | 1.00 | 3.05 | 779.89 |
| imported/sherlock/name-holmes-casei | 2802 | 18998.20 ± 1.9% | not timed | not timed | 7104.11 ± 0.8% | 53.96 ± 0.3% | not timed | not timed | 19196.82 ± 1.6% | | 0.99 | 2.67 | 352.08 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 27923.86 ± 0.3% | not timed | not timed | 10018.88 ± 0.3% | 39.96 ± 0.4% | not timed | not timed | 27971.31 ± 0.4% | | 1.00 | 2.79 | 698.72 |
| imported/sherlock/name-whitespace | 1461 | 24091.32 ± 11.4% | not timed | not timed | 25729.87 ± 0.4% | 9346.74 ± 13.6% | not timed | not timed | 24120.25 ± 8.7% | | 1.00 | 0.94 | 2.58 |
| imported/sherlock/name-alt1 | 1142 | 22616.68 ± 0.2% | not timed | not timed | 35150.95 ± 6.0% | 5110.05 ± 15.2% | not timed | not timed | 22634.19 ± 2.3% | | 1.00 | 0.64 | 4.43 |
| imported/sherlock/name-alt2 | 3542 | 14966.96 ± 1.0% | not timed | not timed | 8842.14 ± 0.1% | 41.52 ± 0.5% | not timed | not timed | 14966.93 ± 0.4% | | 1.00 | 1.69 | 360.45 |
| imported/sherlock/name-alt3 | 4507 | 10675.87 ± 1.1% | not timed | not timed | 7943.16 ± 4.2% | 12.98 ± 0.4% | not timed | not timed | 10649.06 ± 1.1% | | 1.00 | 1.34 | 822.80 |
| imported/sherlock/name-alt3-casei | 4593 | 1770.48 ± 1.6% | not timed | not timed | 1391.20 ± 0.3% | 8.17 ± 0.6% | not timed | not timed | 1770.60 ± 1.6% | | 1.00 | 1.27 | 216.82 |
| imported/sherlock/name-alt4 | 3686 | 10121.16 ± 0.3% | not timed | not timed | 8267.74 ± 0.3% | 41.37 ± 0.8% | not timed | not timed | 10114.49 ± 0.4% | | 1.00 | 1.22 | 244.66 |
| imported/sherlock/name-alt4-casei | 4254 | 4030.38 ± 4.2% | not timed | not timed | 4153.07 ± 1.8% | 23.75 ± 0.4% | not timed | not timed | 4009.15 ± 3.4% | | 1.01 | 0.97 | 169.70 |
| imported/sherlock/name-alt5 | 4028 | 12636.24 ± 0.5% | not timed | not timed | 8443.12 ± 0.2% | 28.75 ± 0.6% | not timed | not timed | 12619.95 ± 0.4% | | 1.00 | 1.50 | 439.46 |
| imported/sherlock/name-alt5-casei | 4104 | 5670.61 ± 15.0% | not timed | not timed | 3040.71 ± 4.2% | 17.37 ± 0.4% | not timed | not timed | 5620.07 ± 11.9% | | 1.01 | 1.86 | 326.46 |
| imported/sherlock/no-match-uncommon | 0 | 41569.32 ± 0.3% | not timed | not timed | 36276.04 ± 0.1% | 53022.04 ± 0.1% | not timed | not timed | 41583.62 ± 0.3% | | 1.00 | 1.15 | 0.78 |
| imported/sherlock/no-match-common | 0 | 41250.28 ± 0.2% | not timed | not timed | 36309.55 ± 0.4% | 2003.46 ± 0.3% | not timed | not timed | 41253.09 ± 0.2% | | 1.00 | 1.14 | 20.59 |
| imported/sherlock/no-match-really-common | 0 | 30656.79 ± 2.1% | not timed | not timed | 31264.76 ± 1.2% | 2003.16 ± 0.3% | not timed | not timed | 30632.95 ± 2.1% | | 1.00 | 0.98 | 15.30 |
| imported/sherlock/the-lower | 21654 | 2698.62 ± 2.6% | not timed | not timed | 2460.80 ± 0.5% | 282.84 ± 20.2% | not timed | not timed | 2715.88 ± 1.3% | | 0.99 | 1.10 | 9.54 |
| imported/sherlock/the-upper | 2223 | 18830.20 ± 1.9% | not timed | not timed | 20596.08 ± 0.9% | 3105.10 ± 17.1% | not timed | not timed | 19008.87 ± 2.3% | | 0.99 | 0.91 | 6.06 |
| imported/sherlock/the-casei | 23961 | 2496.16 ± 2.7% | not timed | not timed | 1472.62 ± 0.5% | 47.07 ± 40.0% | not timed | not timed | 2505.83 ± 4.5% | | 1.00 | 1.70 | 53.03 |
| imported/sherlock/everything-greedy | 581881 | 329.61 ± 1.0% | not timed | not timed | 200.19 ± 0.2% | 34.92 ± 37.8% | not timed | not timed | 330.94 ± 5.6% | | 1.00 | 1.65 | 9.44 |
| imported/sherlock/everything-greedy-nl | 594933 | 539.75 ± 0.1% | not timed | not timed | 257.22 ± 0.3% | 40.67 ± 5.0% | not timed | not timed | 540.02 ± 0.1% | | 1.00 | 2.10 | 13.27 |
| imported/sherlock/letters | 447175 | 71.72 ± 8.4% | not timed | not timed | 42.14 ± 4.2% | 5.49 ± 22.2% | not timed | not timed | 72.16 ± 7.0% | | 0.99 | 1.70 | 13.06 |
| imported/sherlock/letters-upper | 14180 | 476.60 ± 6.8% | not timed | not timed | 405.22 ± 2.1% | 33.91 ± 2.9% | not timed | not timed | 477.82 ± 0.7% | | 1.00 | 1.18 | 14.06 |
| imported/sherlock/letters-lower | 432995 | 72.36 ± 7.6% | not timed | not timed | 43.12 ± 4.5% | 5.99 ± 26.1% | not timed | not timed | 72.90 ± 0.6% | | 0.99 | 1.68 | 12.08 |
| imported/sherlock/words | 447639 | 131.49 ± 0.9% | not timed | not timed | 93.10 ± 3.5% | 15.37 ± 1.4% | not timed | not timed | 131.58 ± 1.0% | | 1.00 | 1.41 | 8.55 |
| imported/sherlock/before-holmes | 4073 | 13128.11 ± 1.0% | not timed | not timed | 14605.37 ± 0.3% | 27.89 ± 7.9% | not timed | not timed | 13222.00 ± 1.1% | | 0.99 | 0.90 | 470.77 |
| imported/sherlock/before-after-holmes | 2593 | 12821.31 ± 9.2% | not timed | not timed | 15779.18 ± 0.6% | 27.98 ± 0.4% | not timed | not timed | 12793.82 ± 1.5% | | 1.00 | 0.81 | 458.28 |
| imported/sherlock/holmes-cochar-watson | 150 | 8442.36 ± 0.3% | not timed | not timed | 7125.66 ± 2.1% | 41.68 ± 3.1% | not timed | not timed | 8459.03 ± 0.4% | | 1.00 | 1.18 | 202.57 |
| imported/sherlock/holmes-coword-watson | 14309 | 1327.37 ± 0.3% | not timed | not timed | 1300.45 ± 0.4% | 8.44 ± 0.2% | not timed | not timed | 1327.28 ± 0.2% | | 1.00 | 1.02 | 157.35 |
| imported/sherlock/quotes | 14437 | 1482.07 ± 0.5% | not timed | not timed | 2049.01 ± 1.7% | 40.28 ± 0.2% | not timed | not timed | 1484.89 ± 0.5% | | 1.00 | 0.72 | 36.79 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 28853.76 ± 0.6% | not timed | not timed | 27726.76 ± 0.2% | 48.03 ± 0.8% | not timed | not timed | 28680.19 ± 0.6% | | 1.01 | 1.04 | 600.68 |
| imported/sherlock/word-ending-n | 35297 | 495.33 ± 1.0% | not timed | not timed | 434.62 ± 1.7% | 28.29 ± 28.0% | not timed | not timed | 496.37 ± 1.2% | | 1.00 | 1.14 | 17.51 |
| imported/sherlock/repeated-class-negation | 2130 | 15692.47 ± 5.7% | not timed | not timed | 15406.78 ± 1.1% | 12.29 ± 2.2% | not timed | not timed | 15763.57 ± 1.4% | | 1.00 | 1.02 | 1276.70 |
| imported/sherlock/ing-suffix | 20547 | 594.02 ± 1.6% | not timed | not timed | 546.76 ± 0.1% | 33.25 ± 0.8% | not timed | not timed | 594.72 ± 0.5% | | 1.00 | 1.09 | 17.86 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1686.48 ± 3.8% | not timed | not timed | 2730.29 ± 0.9% | 21.79 ± 1.0% | not timed | not timed | 1687.43 ± 1.2% | | 1.00 | 0.62 | 77.38 |
| opt/accelerate/whole-line | 239963 | 562.05 ± 0.6% | not timed | not timed | 443.58 ± 0.1% | 110.60 ± 18.2% | not timed | not timed | 562.15 ± 0.7% | | 1.00 | 1.27 | 5.08 |
| opt/accelerate/non-dna | 16745 | 534.99 ± 0.6% | not timed | not timed | 508.05 ± 0.2% | 38.45 ± 24.9% | not timed | not timed | 537.16 ± 7.5% | | 1.00 | 1.05 | 13.91 |
| opt/backtrack/words-english | 40536 | 142.99 ± 0.6% | not timed | not timed | 126.70 ± 0.2% | 24.43 ± 10.0% | not timed | not timed | 142.82 ± 1.7% | | 1.00 | 1.13 | 5.85 |
| opt/fixed-length/too-small-ascii | 0 | 1419.82 ± 4.6% | not timed | not timed | 956.80 ± 1.7% | 141.74 ± 2.5% | not timed | not timed | 1428.10 ± 1.7% | | 0.99 | 1.48 | 10.02 |
| opt/fixed-length/too-big-ascii | 0 | 12923.10 ± 1.6% | not timed | not timed | 7984.48 ± 0.5% | 173.25 ± 1.3% | not timed | not timed | 12976.07 ± 2.5% | | 1.00 | 1.62 | 74.59 |
| opt/fixed-length/go33484-1 | 0 | 2485860.00 ± 1.5% | not timed | not timed | 1569497.34 ± 2.6% | 107888.73 ± 1.3% | not timed | not timed | 2486029.79 ± 1.5% | | 1.00 | 1.58 | 23.04 |
| opt/fixed-length/go33484-2 | 0 | 2491371.02 ± 1.3% | not timed | not timed | 1545501.15 ± 2.2% | 48673.16 ± 1.2% | not timed | not timed | 2481566.11 ± 1.0% | | 1.00 | 1.61 | 51.19 |
| opt/fixed-length/go33484-3 | 0 | 246029.60 ± 11.5% | not timed | not timed | 152851.48 ± 1.1% | 1110.95 ± 0.7% | not timed | not timed | 246376.17 ± 9.5% | | 1.00 | 1.61 | 221.46 |
| opt/literal-alt/one-pattern | 1 | 661.03 ± 3.5% | not timed | not timed | 653.64 ± 5.1% | 0.52 ± 0.3% | not timed | not timed | 660.88 ± 1.0% | | 1.00 | 1.01 | 1260.02 |
| opt/onepass/fn-predicate | 916 | 462.30 ± 0.4% | not timed | not timed | 433.68 ± 0.2% | 236.66 ± 16.0% | not timed | not timed | 462.70 ± 0.4% | | 1.00 | 1.07 | 1.95 |
| opt/onepass/first-three-words-english | 35128 | 192.27 ± 0.9% | not timed | not timed | 245.95 ± 0.6% | 86.32 ± 16.4% | not timed | not timed | 192.22 ± 1.0% | | 1.00 | 0.78 | 2.23 |
| opt/prefilter/literal-english | 1 | 40809.21 ± 0.2% | not timed | not timed | 35499.25 ± 0.1% | 24571.85 ± 0.3% | not timed | not timed | 40815.61 ± 0.3% | | 1.00 | 1.15 | 1.66 |
| opt/prefilter/literal-casei-english | 1 | 31480.95 ± 0.4% | not timed | not timed | 11912.42 ± 0.1% | 40.53 ± 4.6% | not timed | not timed | 31462.51 ± 0.3% | | 1.00 | 2.64 | 776.79 |
| opt/prefilter/literal-russian | 1 | 41992.95 ± 0.4% | not timed | not timed | 35688.30 ± 3.0% | 2184.76 ± 3.0% | not timed | not timed | 41992.48 ± 0.2% | | 1.00 | 1.18 | 19.22 |
| opt/prefilter/literal-casei-russian | 1 | 23794.10 ± 0.1% | not timed | not timed | 9052.08 ± 0.7% | 42.69 ± 0.5% | not timed | not timed | 23803.66 ± 0.9% | | 1.00 | 2.63 | 557.43 |
| opt/prefilter/rust-functions | 948 | 12868.02 ± 1.5% | not timed | not timed | 11394.80 ± 1.0% | 2116.46 ± 22.4% | not timed | not timed | 12859.29 ± 0.5% | | 1.00 | 1.13 | 6.08 |
| opt/reverse-anchored/word-end | 1 | 40325099.59 ± 0.7% | not timed | not timed | 37849439.88 ± 0.1% | 63.65 ± 0.6% | not timed | not timed | 40350508.09 ± 1.2% | | 1.00 | 1.07 | 633571.77 |
| opt/reverse-inner/holmes | 2593 | 12822.71 ± 1.3% | not timed | not timed | 15842.40 ± 0.7% | 28.25 ± 6.9% | not timed | not timed | 12821.75 ± 1.1% | | 1.00 | 0.81 | 453.93 |
| opt/reverse-inner/email | 47 | 29210.54 ± 0.4% | not timed | not timed | 29560.10 ± 0.2% | 38.73 ± 0.5% | not timed | not timed | 29252.57 ± 0.2% | | 1.00 | 0.99 | 754.21 |
| opt/reverse-inner/factored-prefix | 3542 | 632.76 ± 0.1% | not timed | not timed | 626.74 ± 0.2% | 15.00 ± 0.4% | not timed | not timed | 632.88 ± 0.3% | | 1.00 | 1.01 | 42.18 |
| opt/reverse-inner/no-quadratic-backward | 0 | 23135.11 ± 0.3% | not timed | not timed | 644.36 ± 0.2% | 102.54 ± 0.3% | not timed | not timed | 23081.11 ± 0.7% | | 1.00 | 35.90 | 225.61 |
| opt/reverse-inner/no-quadratic-forward | 0 | 749.55 ± 2.1% | not timed | not timed | 297.35 ± 0.1% | 35.07 ± 0.6% | not timed | not timed | 750.40 ± 2.1% | | 1.00 | 2.52 | 21.38 |
| opt/reverse-suffix/holmes | 4073 | 13199.40 ± 0.7% | not timed | not timed | 14632.73 ± 0.8% | 28.20 ± 0.4% | not timed | not timed | 13190.54 ± 1.2% | | 1.00 | 0.90 | 468.13 |
| opt/reverse-suffix/no-quadratic | 0 | 23095.38 ± 0.1% | not timed | not timed | 644.60 ± 0.3% | 103.88 ± 0.5% | not timed | not timed | 23106.98 ± 0.2% | | 1.00 | 35.83 | 222.32 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 209.15 ± 2.3% | not timed | not timed | 224.63 ± 0.8% | 19.16 ± 17.5% | not timed | not timed | 210.47 ± 8.3% | | 0.99 | 0.93 | 10.92 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 210.68 ± 1.9% | not timed | not timed | 225.33 ± 0.3% | 19.46 ± 21.1% | not timed | not timed | 210.82 ± 9.0% | | 1.00 | 0.93 | 10.82 |
| reported/i1095-word-repetition/unicode-search | 512 | 154.56 ± 33.7% | not timed | not timed | 0.62 ± 0.3% | 136.62 ± 1.1% | not timed | not timed | 155.01 ± 32.5% | | 1.00 | 248.59 | 1.13 |
| reported/i1095-word-repetition/ascii-search | 256 | 346.33 ± 5.4% | not timed | not timed | 321.42 ± 0.1% | 119.31 ± 6.9% | not timed | not timed | 346.37 ± 1.7% | | 1.00 | 1.08 | 2.90 |
| reported/i13-subset-regex/original-ascii | 4094 | 10375.10 ± 1.0% | not timed | not timed | 4192.55 ± 0.6% | 12.57 ± 0.5% | not timed | not timed | 10367.23 ± 0.9% | | 1.00 | 2.47 | 825.48 |
| reported/i13-subset-regex/original-unicode | 4094 | 10285.85 ± 0.4% | not timed | not timed | 254.20 ± 1.7% | 12.52 ± 0.9% | not timed | not timed | 10334.16 ± 1.1% | | 1.00 | 40.46 | 821.67 |
| reported/i13-subset-regex/big-ascii | 1955 | 9610.84 ± 0.7% | not timed | not timed | 67.77 ± 2.9% | 10.97 ± 0.7% | not timed | not timed | 9688.44 ± 1.1% | | 0.99 | 141.82 | 876.19 |
| reported/i13-subset-regex/big-unicode | 1955 | 9532.15 ± 1.7% | not timed | not timed | 12.08 ± 55.6% | 10.92 ± 0.4% | not timed | not timed | 9505.85 ± 3.7% | | 1.00 | 789.09 | 872.84 |
| reported/i13-subset-regex/huge-ascii | 55 | 8993.44 ± 1.8% | not timed | not timed | 11.31 ± 0.1% | 10.22 ± 0.4% | not timed | not timed | 8963.90 ± 1.3% | | 1.00 | 794.95 | 879.98 |
| reported/i13-subset-regex/huge-unicode | 55 | 8935.13 ± 1.1% | not timed | not timed | 11.18 ± 0.3% | 10.22 ± 0.7% | not timed | not timed | 8946.53 ± 1.5% | | 1.00 | 798.97 | 874.68 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.85 ± 0.4% | not timed | not timed | 11.30 ± 0.3% | 10.21 ± 0.8% | not timed | not timed | 7.90 ± 0.3% | | 0.99 | 0.70 | 0.77 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.90 ± 0.5% | not timed | not timed | 11.29 ± 0.6% | 10.21 ± 0.6% | not timed | not timed | 7.87 ± 0.6% | | 1.00 | 0.70 | 0.77 |
| reported/i787-keywords/ascii | 5674 | 557.65 ± 5.8% | not timed | not timed | 153.40 ± 0.6% | 8.15 ± 0.6% | not timed | not timed | 555.77 ± 1.3% | | 1.00 | 3.64 | 68.40 |
| reported/i787-keywords/opt-ascii | 5674 | 557.09 ± 1.9% | not timed | not timed | 295.27 ± 0.2% | 12.73 ± 75.4% | not timed | not timed | 556.43 ± 6.3% | | 1.00 | 1.89 | 43.78 |
| slow/quadratic-regex-1x | 100 | 8.71 ± 0.7% | not timed | not timed | 6.80 ± 0.3% | 0.06 ± 5.3% | not timed | not timed | 8.71 ± 1.3% | | 1.00 | 1.28 | 138.97 |
| slow/quadratic-regex-2x | 199 | 3.88 ± 0.3% | not timed | not timed | 3.33 ± 0.1% | 0.02 ± 0.7% | not timed | not timed | 3.88 ± 0.8% | | 1.00 | 1.16 | 231.21 |
| slow/quadratic-haystack-1x | 100 | 31.15 ± 1.9% | not timed | not timed | 13.53 ± 0.3% | 1.31 ± 7.4% | not timed | not timed | 31.06 ± 2.2% | | 1.00 | 2.30 | 23.77 |
| slow/quadratic-haystack-2x | 200 | 28.39 ± 0.8% | not timed | not timed | 6.62 ± 0.1% | 0.71 ± 7.8% | not timed | not timed | 28.32 ± 2.0% | | 1.00 | 4.29 | 39.87 |
| unicode/codepoints/any-one | 1112064 | 386.00 ± 3.1% | not timed | not timed | 316.01 ± 1.6% | 18.13 ± 12.0% | not timed | not timed | 385.05 ± 0.3% | | 1.00 | 1.22 | 21.29 |
| unicode/codepoints/any-all | 4382592 | 291.48 ± 0.1% | not timed | not timed | 291.49 ± 0.1% | 147.26 ± 1.0% | not timed | not timed | 291.66 ± 0.1% | | 1.00 | 1.00 | 1.98 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.07 ± 0.7% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 640.22 ± 0.5% | not timed | not timed | 642.67 ± 0.0% | 181.15 ± 1.0% | not timed | not timed | 640.48 ± 0.1% | | 1.00 | 1.00 | 3.53 |
| unicode/overlapping-words/ascii | 6156 | 39.64 ± 1.3% | not timed | not timed | 53.70 ± 0.3% | 4.94 ± 0.8% | not timed | not timed | 40.94 ± 1.0% | | 0.97 | 0.74 | 8.03 |
| unicode/overlapping-words/english | 6156 | 25.87 ± 3.6% | not timed | not timed | 4.35 ± 0.3% | 2.96 ± 9.0% | not timed | not timed | 22.78 ± 5.2% | | 1.14 | 5.94 | 8.73 |
| unicode/overlapping-words/russian | 5710 | 10.02 ± 1.7% | not timed | not timed | 4.06 ± 1.1% | 7.35 ± 10.2% | not timed | not timed | 9.20 ± 1.4% | | 1.09 | 2.47 | 1.36 |
| unicode/word/boundary-any-english | 450561 | 137.07 ± 1.2% | not timed | not timed | 93.64 ± 0.3% | 13.97 ± 18.2% | not timed | not timed | 137.13 ± 5.0% | | 1.00 | 1.46 | 9.81 |
| unicode/word/boundary-long-english | 3466 | 647.84 ± 0.2% | not timed | not timed | 634.36 ± 0.2% | 38.50 ± 0.5% | not timed | not timed | 648.47 ± 0.5% | | 1.00 | 1.02 | 16.83 |
| unicode/word/around-holmes-english | 27 | 36590.33 ± 0.4% | not timed | not timed | 35204.10 ± 0.1% | 26.39 ± 0.5% | not timed | not timed | 36571.59 ± 0.5% | | 1.00 | 1.04 | 1386.30 |
| wild/bibleref/long | 874 | 608.39 ± 0.3% | not timed | not timed | 615.56 ± 0.1% | 9.52 ± 1.4% | not timed | not timed | 609.26 ± 0.2% | | 1.00 | 0.99 | 63.93 |
| wild/bibleref/short | 30 | 30.33 ± 11.4% | not timed | not timed | 39.92 ± 0.9% | 18.06 ± 10.5% | not timed | not timed | 30.12 ± 8.1% | | 1.01 | 0.76 | 1.68 |
| wild/bibleref/line | 874 | 535.68 ± 0.5% | not timed | not timed | 298.13 ± 0.2% | 10.96 ± 8.9% | not timed | not timed | 535.15 ± 0.2% | | 1.00 | 1.80 | 48.87 |
| wild/caddy/caddy | 6 | 473.69 ± 2.3% | not timed | not timed | 282.42 ± 0.5% | 91.89 ± 10.2% | not timed | not timed | 461.70 ± 7.9% | | 1.03 | 1.68 | 5.15 |
| wild/dot-star-capture/rust-src-tools | 6 | 1532.52 ± 0.1% | not timed | not timed | 354.34 ± 0.4% | 17.53 ± 2.7% | not timed | not timed | 1532.65 ± 0.2% | | 1.00 | 4.33 | 87.41 |
| wild/ruff/noqa | 84 | 572.90 ± 0.2% | not timed | not timed | 571.77 ± 0.2% | 25.02 ± 1.9% | not timed | not timed | 572.95 ± 0.2% | | 1.00 | 1.00 | 22.90 |
| wild/ruff/unnecessary-coding-comment | 16 | 1154.01 ± 1.1% | not timed | not timed | 750.68 ± 2.8% | 159.04 ± 7.4% | not timed | not timed | 1154.53 ± 0.6% | | 1.00 | 1.54 | 7.26 |
| wild/ruff/string-quote-prefix | 2972 | 1627.20 ± 1.9% | not timed | not timed | 591.05 ± 0.2% | 430.55 ± 32.5% | not timed | not timed | 1632.28 ± 1.2% | | 1.00 | 2.75 | 3.78 |
| wild/ruff/space-around-operator | 1224378 | 263.54 ± 1.6% | not timed | not timed | 249.32 ± 0.5% | 22.46 ± 2.3% | not timed | not timed | 263.64 ± 2.3% | | 1.00 | 1.06 | 11.74 |
| wild/ruff/shebang | 282 | 1060.95 ± 11.6% | not timed | not timed | 441.16 ± 0.1% | 127.72 ± 13.3% | not timed | not timed | 1054.11 ± 9.8% | | 1.01 | 2.40 | 8.31 |
| wild/rustsec-cargo-audit/original-unix | 471 | 16166.78 ± 0.4% | not timed | not timed | 18017.83 ± 1.1% | 7882.80 ± 0.9% | not timed | not timed | 16187.31 ± 0.4% | | 1.00 | 0.90 | 2.05 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15515.60 ± 0.1% | not timed | not timed | 17472.31 ± 0.6% | 7299.90 ± 0.4% | not timed | not timed | 15519.07 ± 0.5% | | 1.00 | 0.89 | 2.13 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 16059.56 ± 0.6% | not timed | not timed | 18064.74 ± 0.2% | 7515.55 ± 0.2% | not timed | not timed | 16053.51 ± 0.5% | | 1.00 | 0.89 | 2.14 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 14476.50 ± 2.8% | not timed | not timed | 17928.53 ± 0.2% | 7692.06 ± 15.8% | not timed | not timed | 14515.52 ± 0.3% | | 1.00 | 0.81 | 1.88 |
| wild/url/search | 234965 | 486.09 ± 0.4% | not timed | not timed | 74.99 ± 0.4% | 2.69 ± 0.5% | not timed | not timed | 487.17 ± 1.2% | | 1.00 | 6.48 | 180.40 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 18.2% | not timed | not timed | 0.01 ± 15.3% | 0.01 ± 18.9% | not timed | not timed | 0.03 ± 3.3% | | 0.99 | 3.07 | 3.72 |
| dictionary/compile/english-15 | 1 | 0.37 ± 2.7% | not timed | not timed | 0.09 ± 1.7% | 0.13 ± 10.0% | not timed | not timed | 0.37 ± 3.9% | | 0.99 | 4.23 | 2.88 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.24 ± 14.2% | not timed | not timed | 0.03 ± 2.6% | 40.04 ± 22.2% | not timed | not timed | 0.24 ± 2.4% | | 0.98 | 9.47 | 0.0060 |
| reported/i1095-word-repetition/ascii-compile | 1 | 45.77 ± 1.5% | not timed | not timed | 16.42 ± 0.7% | 73.59 ± 17.9% | not timed | not timed | 45.76 ± 4.9% | | 1.00 | 2.79 | 0.62 |
| reported/i787-keywords/compile | 1 | 43.53 ± 1.5% | not timed | not timed | 2.34 ± 1.0% | 21.09 ± 30.1% | not timed | not timed | 43.64 ± 11.6% | | 1.00 | 18.58 | 2.06 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 533.52 ± 3.1% | not timed | not timed | 163.27 ± 0.6% | 743.71 ± 10.2% | not timed | not timed | 542.75 ± 7.6% | | 0.98 | 3.27 | 0.72 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 63.85 ± 7.0% | not timed | not timed | 5.03 ± 0.8% | 54.67 ± 11.9% | not timed | not timed | 65.19 ± 6.9% | | 0.98 | 12.69 | 1.17 |
| unicode/compile/one-letter | 53 | 7.80 ± 3.5% | not timed | not timed | 6.12 ± 0.2% | 80.75 ± 15.9% | not timed | not timed | 7.86 ± 4.6% | | 0.99 | 1.28 | 0.0966 |
| unicode/compile/fifty-letters | 1 | 1.09 ± 14.3% | not timed | not timed | 0.13 ± 1.6% | 83.06 ± 9.7% | not timed | not timed | 1.13 ± 3.2% | | 0.97 | 8.29 | 0.0131 |
| unicode/compile/fifty-letters-ascii | 1 | 242.66 ± 6.8% | not timed | not timed | 70.48 ± 0.4% | 242.99 ± 16.4% | not timed | not timed | 247.58 ± 1.1% | | 0.98 | 3.44 | 1.00 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 535.08 ± 4.2% | not timed | not timed | 51.20 ± 8.1% | 860.40 ± 4.0% | not timed | not timed | 540.55 ± 4.7% | | 0.99 | 10.45 | 0.62 |
| unicode/compile/match-every-line-ascii | 4 | 908.70 ± 3.0% | not timed | not timed | 198.14 ± 0.2% | 867.16 ± 16.7% | not timed | not timed | 937.15 ± 6.1% | | 0.97 | 4.59 | 1.05 |
| unicode/compile/negated-class-matches-codepoint | 1 | 457.47 ± 2.6% | not timed | not timed | 54.94 ± 0.5% | 1592.60 ± 4.3% | not timed | not timed | 465.42 ± 4.0% | | 0.98 | 8.33 | 0.29 |
| wild/bibleref/compile | 3 | 6.81 ± 3.8% | not timed | not timed | 2.41 ± 0.8% | 38.84 ± 7.4% | not timed | not timed | 6.90 ± 3.6% | | 0.99 | 2.82 | 0.18 |
| wild/url/compile | 1 | 0.73 ± 0.7% | not timed | not timed | 0.19 ± 0.7% | 0.53 ± 24.1% | not timed | not timed | 0.73 ± 20.1% | | 1.00 | 3.89 | 1.38 |

