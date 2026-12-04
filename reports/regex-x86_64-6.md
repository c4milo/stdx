# bench-regex

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | Intel(R) Xeon(R) 6975P-C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1018-aws |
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
| literal: a word | 217 | 36553.26 ± 0.5% | 11888.54 ± 0.4% | 35.74 ± 2.8% | 32762.92 ± 0.3% | 12639.48 ± 3.7% | 14.81 ± 0.2% | 115.23 ± 0.7% | 36571.71 ± 0.2% | 3.07 | 1.00 | 1.12 | 2.89 |
| literal: a word that is not there | 0 | 42523.15 ± 0.1% | 10555.41 ± 11.0% | 35.69 ± 1.1% | 36292.40 ± 0.4% | 40420.45 ± 3.1% | 14.40 ± 0.2% | 107.91 ± 1.5% | 42567.41 ± 0.1% | 4.03 | 1.00 | 1.17 | 1.05 |
| literal: one of four words | 661 | 13751.26 ± 0.7% | 1811.32 ± 0.4% | 20.53 ± 1.2% | 9719.20 ± 0.3% | 29.16 ± 0.7% | 4.32 ± 0.5% | 9.15 ± 0.3% | 13806.46 ± 2.2% | 7.59 | 1.00 | 1.41 | 471.53 |
| literal: a word in any case | 217 | 30907.98 ± 0.2% | 1939.97 ± 1.3% | 26.03 ± 1.3% | 10049.96 ± 0.5% | 58.34 ± 0.5% | refused | differs | 30905.33 ± 0.4% | 15.93 | 1.00 | 3.08 | 529.81 |
| literal: an href attribute | 33 | 28708.48 ± 0.7% | 646.53 ± 0.3% | 32.00 ± 1.3% | 29270.53 ± 0.5% | 2597.59 ± 4.8% | 10.57 ± 0.2% | 99.13 ± 0.3% | 28725.04 ± 0.4% | 44.40 | 1.00 | 0.98 | 11.05 |
| literal: a word, second text | 123 | 37369.33 ± 0.7% | 4879.88 ± 0.4% | 34.86 ± 0.9% | 32723.06 ± 0.5% | 9069.71 ± 2.1% | 19.17 ± 0.4% | 96.79 ± 0.5% | 37322.79 ± 0.3% | 7.66 | 1.00 | 1.14 | 4.12 |
| class: two capitalized words | 1331 | 1100.61 ± 0.6% | 638.78 ± 0.2% | 33.70 ± 1.9% | 610.98 ± 0.3% | 48.74 ± 0.6% | 12.60 ± 0.3% | 82.18 ± 0.4% | 1101.07 ± 0.2% | 1.72 | 1.00 | 1.80 | 22.58 |
| class: a word that ends in ing | 3399 | 608.55 ± 0.3% | 608.68 ± 0.6% | 23.45 ± 0.6% | 575.49 ± 0.3% | 35.23 ± 10.0% | 7.14 ± 0.4% | 22.90 ± 0.6% | 609.30 ± 0.7% | 1.00 | 1.00 | 1.06 | 17.27 |
| class: a word in capitals | 2332 | 1582.87 ± 0.4% | 645.52 ± 0.3% | 35.60 ± 1.6% | 600.48 ± 0.4% | 52.76 ± 1.4% | 15.08 ± 0.1% | 100.75 ± 0.3% | 1584.93 ± 0.6% | 2.45 | 1.00 | 2.64 | 30.00 |
| class: a number | 8288 | 3046.09 ± 0.8% | 892.32 ± 0.4% | 34.85 ± 1.6% | 2130.04 ± 0.5% | 51.25 ± 15.2% | 0.42 ± 0.5% | 70.09 ± 0.6% | 3049.48 ± 0.8% | 3.41 | 1.00 | 1.43 | 59.44 |
| class: two capitalized words, second text | 5359 | 543.09 ± 0.3% | 550.65 ± 0.3% | 31.02 ± 1.4% | 505.95 ± 0.2% | 40.20 ± 14.9% | 16.45 ± 0.3% | 75.10 ± 0.3% | 543.03 ± 0.3% | 0.99 | 1.00 | 1.07 | 13.51 |
| other: a word between two words | 6104 | 880.27 ± 0.5% | 631.14 ± 0.3% | 30.47 ± 0.6% | 875.77 ± 0.6% | 129.38 ± 11.2% | 9.62 ± 0.1% | 86.98 ± 0.8% | 881.04 ± 0.6% | 1.39 | 1.00 | 1.01 | 6.80 |
| other: a number before a unit, second text | 1481 | 9492.18 ± 1.0% | 1211.27 ± 0.5% | 34.12 ± 1.0% | 9500.06 ± 1.1% | 49.04 ± 6.6% | 17.22 ± 1.9% | 79.42 ± 1.6% | 9522.74 ± 1.4% | 7.84 | 1.00 | 1.00 | 193.58 |
| other: a heading's start tag | 110 | 20814.11 ± 0.5% | 787.54 ± 0.3% | 34.75 ± 1.5% | 2699.09 ± 0.8% | 1899.52 ± 7.8% | 12.10 ± 4.7% | 117.17 ± 1.1% | 20820.55 ± 0.3% | 26.43 | 1.00 | 7.71 | 10.96 |
| other: a whole word | 217 | 27219.52 ± 0.8% | 639.32 ± 0.5% | 34.28 ± 3.1% | 26258.55 ± 0.3% | 59.68 ± 0.7% | 11.47 ± 0.4% | 67.45 ± 0.6% | 27299.40 ± 0.7% | 42.58 | 1.00 | 1.04 | 456.06 |
| other: a line's first word, second text | 3716 | 2648.14 ± 0.4% | 625.13 ± 0.3% | 36.28 ± 3.1% | 2261.21 ± 3.9% | 80.64 ± 3.6% | refused | refused | 2641.74 ± 1.4% | 4.24 | 1.00 | 1.17 | 32.84 |
| other: fourteen octets before an x | 87 | 32530.47 ± 0.5% | 296.17 ± 4.6% | 9.49 ± 0.6% | 4120.75 ± 2.7% | 11.43 ± 0.6% | differs | 20.06 ± 3.6% | 32464.24 ± 1.3% | 109.84 | 1.00 | 7.89 | 2846.41 |
| other: a Greek word | 21815 | 619.17 ± 0.3% | 467.83 ± 0.6% | 47.59 ± 0.5% | 313.77 ± 1.1% | 60.14 ± 12.1% | differs | refused | 620.17 ± 0.8% | 1.32 | 1.00 | 1.97 | 10.30 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 30.84 ± 0.7% | 30.75 ± 2.6% | 1.20 ± 0.7% | 21.48 ± 0.2% | 3.21 ± 1.3% | differs | 4.98 ± 2.6% | 30.75 ± 1.6% | 1.00 | 1.00 | 1.44 | 9.59 |
| a UUID | 32895 | 29.35 ± 0.5% | 29.33 ± 3.8% | 0.91 ± 2.6% | 16.42 ± 0.3% | 3.21 ± 3.8% | 0.70 ± 0.1% | 4.09 ± 0.9% | 29.27 ± 1.0% | 1.00 | 1.00 | 1.79 | 9.15 |
| an IPv4 address | 33176 | 38.42 ± 1.0% | 38.44 ± 1.1% | 2.54 ± 3.0% | 31.43 ± 0.5% | 8.09 ± 0.5% | differs | 4.66 ± 0.4% | 38.37 ± 1.0% | 1.00 | 1.00 | 1.22 | 4.75 |
| a date and time | 32954 | 38.77 ± 1.7% | 38.01 ± 4.1% | 1.87 ± 0.4% | 23.86 ± 0.1% | 10.31 ± 0.8% | 1.28 ± 0.3% | 9.16 ± 0.7% | 38.53 ± 2.0% | 1.02 | 1.01 | 1.62 | 3.76 |
| a field path | 32606 | 33.10 ± 2.7% | 33.12 ± 1.1% | 1.34 ± 1.9% | 24.76 ± 0.4% | 3.70 ± 0.3% | differs | 3.10 ± 3.6% | 33.16 ± 1.3% | 1.00 | 1.00 | 1.34 | 8.94 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 12.89 ± 0.5% | 12.88 ± 0.9% | 12.86 ± 5.2% | 14.67 ± 1.2% | 6.76 ± 6.7% | 1.00 ± 0.7% | none | 12.90 ± 0.6% | 1.00 | 1.00 | 0.88 | 1.91 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 291.37 ± 0.4% | 292.01 ± 0.2% | 341.60 ± 9.6% | 112.99 ± 1.9% | 259.77 ± 14.0% | 700.07 ± 2.2% | 4308.55 ± 0.9% | 291.51 ± 0.4% | 1.00 | 1.00 | 2.58 | 1.12 |
| a UUID | 62 | 187.26 ± 0.8% | 187.11 ± 0.7% | 208.23 ± 0.6% | 62.32 ± 1.6% | 117.94 ± 2.1% | 255.96 ± 2.9% | 5705.38 ± 0.7% | 187.34 ± 0.6% | 1.00 | 1.00 | 3.00 | 1.59 |
| an IPv4 address | 29 | 543.64 ± 0.6% | 546.05 ± 0.5% | 742.34 ± 0.4% | 101.00 ± 1.3% | 156.73 ± 8.7% | 441.71 ± 1.2% | 10038.90 ± 0.6% | 543.57 ± 2.4% | 1.00 | 1.00 | 5.38 | 3.47 |
| a date and time | 56 | 409.87 ± 0.5% | 409.98 ± 0.4% | 512.40 ± 0.5% | 96.78 ± 0.5% | 163.79 ± 2.7% | 457.09 ± 0.5% | 5780.81 ± 4.0% | 410.12 ± 0.5% | 1.00 | 1.00 | 4.24 | 2.50 |
| a field path | 39 | 290.89 ± 0.7% | 291.81 ± 0.3% | 341.12 ± 0.2% | 105.98 ± 1.9% | 245.15 ± 11.6% | 735.79 ± 1.2% | 5527.63 ± 0.7% | 291.26 ± 0.5% | 1.00 | 1.00 | 2.74 | 1.19 |
| literal: a word | 7 | 835.23 ± 0.5% | 902.83 ± 0.2% | 1562.11 ± 0.5% | 722.62 ± 0.9% | 814.65 ± 11.6% | 1478.44 ± 3.3% | 31722.92 ± 4.1% | 836.60 ± 0.4% | 0.93 | 1.00 | 1.16 | 1.03 |
| literal: a word that is not there | 8 | 800.95 ± 0.1% | 871.10 ± 0.2% | 1468.07 ± 0.8% | 652.35 ± 0.8% | 774.97 ± 2.3% | 1385.81 ± 3.2% | 31150.97 ± 4.6% | 802.01 ± 0.4% | 0.92 | 1.00 | 1.23 | 1.03 |
| literal: one of four words | 26 | 323.68 ± 0.4% | 512.87 ± 0.7% | 677.66 ± 0.2% | 51.16 ± 0.6% | 301.39 ± 2.5% | 520.88 ± 0.7% | 21294.16 ± 0.8% | 323.89 ± 0.7% | 0.63 | 1.00 | 6.33 | 1.07 |
| literal: a word in any case | 11 | 572.29 ± 0.2% | 613.99 ± 0.6% | 875.10 ± 0.3% | 17.49 ± 0.8% | 851.57 ± 0.7% | refused | 28184.70 ± 0.3% | 574.21 ± 0.4% | 0.93 | 1.00 | 32.72 | 0.67 |
| literal: an href attribute | 12 | 434.05 ± 0.7% | 447.80 ± 0.3% | 580.16 ± 0.7% | 50.14 ± 0.4% | 616.43 ± 2.5% | 1176.75 ± 0.6% | 23349.03 ± 0.8% | 434.88 ± 0.5% | 0.97 | 1.00 | 8.66 | 0.70 |
| literal: a word, second text | 10 | 737.35 ± 0.6% | 817.03 ± 0.7% | 1318.71 ± 0.6% | 592.19 ± 1.7% | 677.23 ± 1.5% | 1190.52 ± 1.2% | 30240.05 ± 0.2% | 738.40 ± 0.6% | 0.90 | 1.00 | 1.25 | 1.09 |
| class: two capitalized words | 23 | 611.41 ± 0.2% | 660.93 ± 6.9% | 970.01 ± 1.0% | 139.08 ± 2.1% | 632.75 ± 1.7% | 1135.07 ± 0.4% | 7752.46 ± 1.2% | 611.53 ± 0.7% | 0.93 | 1.00 | 4.40 | 0.97 |
| class: a word that ends in ing | 9 | 743.74 ± 0.1% | 848.42 ± 0.4% | 1479.22 ± 0.4% | 174.14 ± 0.3% | 942.07 ± 1.2% | 1786.67 ± 0.7% | 20283.94 ± 0.5% | 743.67 ± 0.4% | 0.88 | 1.00 | 4.27 | 0.79 |
| class: a word in capitals | 16 | 687.20 ± 0.3% | 747.38 ± 0.2% | 1224.18 ± 0.6% | 183.84 ± 0.4% | 944.37 ± 0.4% | 1636.47 ± 1.4% | 10256.49 ± 0.6% | 687.09 ± 0.1% | 0.92 | 1.00 | 3.74 | 0.73 |
| class: a number | 6 | 838.14 ± 0.5% | 933.55 ± 0.6% | 1748.30 ± 0.3% | 44.59 ± 1.3% | 1731.90 ± 9.0% | 3104.73 ± 2.0% | 26031.13 ± 0.5% | 839.93 ± 0.2% | 0.90 | 1.00 | 18.80 | 0.48 |
| class: two capitalized words, second text | 23 | 610.99 ± 1.0% | 661.18 ± 0.3% | 970.27 ± 0.3% | 134.07 ± 0.8% | 632.23 ± 1.3% | 1148.14 ± 0.8% | 7766.25 ± 7.1% | 611.72 ± 0.4% | 0.92 | 1.00 | 4.56 | 0.97 |
| other: a word between two words | 13 | 718.64 ± 0.2% | 750.68 ± 0.3% | 1166.45 ± 6.3% | 179.97 ± 1.3% | 628.46 ± 0.3% | 1244.38 ± 0.5% | 18541.50 ± 0.8% | 718.21 ± 0.9% | 0.96 | 1.00 | 3.99 | 1.14 |
| other: a number before a unit, second text | 15 | 524.81 ± 0.4% | 583.88 ± 0.5% | 839.80 ± 0.1% | 41.97 ± 1.7% | 790.93 ± 1.7% | 1382.31 ± 3.5% | 18932.97 ± 0.8% | 525.23 ± 0.5% | 0.90 | 1.00 | 12.51 | 0.66 |
| other: a heading's start tag | 13 | 447.95 ± 0.4% | 456.73 ± 0.9% | 596.11 ± 0.1% | 48.57 ± 0.2% | 773.62 ± 5.5% | 1347.57 ± 5.2% | 20261.36 ± 0.3% | 448.39 ± 0.5% | 0.98 | 1.00 | 9.22 | 0.58 |
| other: a whole word | 11 | 748.15 ± 0.3% | 800.53 ± 0.1% | 1282.01 ± 0.6% | 159.21 ± 0.4% | 722.44 ± 7.5% | 1261.34 ± 0.6% | 31025.94 ± 0.2% | 749.03 ± 0.8% | 0.93 | 1.00 | 4.70 | 1.04 |
| other: a line's first word, second text | 17 | 698.39 ± 0.7% | 745.04 ± 0.5% | 1202.66 ± 0.3% | 172.68 ± 0.5% | 882.31 ± 11.8% | refused | refused | 700.27 ± 0.3% | 0.94 | 1.00 | 4.04 | 0.79 |
| other: fourteen octets before an x | 16 | 120.69 ± 0.1% | 168.72 ± 0.2% | 190.97 ± 0.2% | 18.53 ± 0.6% | 554.03 ± 1.8% | 607.68 ± 0.8% | 16385.69 ± 1.5% | 120.73 ± 0.3% | 0.72 | 1.00 | 6.51 | 0.22 |
| other: a Greek word | 8 | 578.45 ± 0.4% | 790.27 ± 0.7% | 1369.12 ± 0.2% | 61.51 ± 0.3% | 1729.84 ± 1.1% | 2917.72 ± 0.4% | refused | 577.93 ± 6.9% | 0.73 | 1.00 | 9.40 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 39019.56 ± 0.3% | not timed | not timed | 28884.65 ± 0.2% | 2906.92 ± 14.7% | not timed | not timed | 39051.69 ± 0.4% | | 1.00 | 1.35 | 13.42 |
| 01-literal/sherlock-casei-en | 522 | 30740.25 ± 2.8% | not timed | not timed | 8479.70 ± 0.2% | 40.35 ± 1.9% | not timed | not timed | 30922.17 ± 1.4% | | 0.99 | 3.63 | 761.86 |
| 01-literal/sherlock-ru | 724 | 36038.40 ± 0.9% | not timed | not timed | 28513.88 ± 1.0% | 1602.19 ± 6.0% | not timed | not timed | 36124.87 ± 0.4% | | 1.00 | 1.26 | 22.49 |
| 01-literal/sherlock-casei-ru | 746 | 11106.50 ± 5.8% | not timed | not timed | 6361.11 ± 1.5% | 42.72 ± 3.3% | not timed | not timed | 11150.80 ± 1.4% | | 1.00 | 1.75 | 260.01 |
| 01-literal/sherlock-zh | 30 | 40599.94 ± 0.7% | not timed | not timed | 35130.03 ± 0.6% | 1599.12 ± 1.6% | not timed | not timed | 40566.54 ± 0.4% | | 1.00 | 1.16 | 25.39 |
| 02-literal-alternate/sherlock-en | 714 | 12538.08 ± 0.4% | not timed | not timed | 9423.57 ± 0.3% | 22.36 ± 0.5% | not timed | not timed | 12559.39 ± 0.9% | | 1.00 | 1.33 | 560.69 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2273.04 ± 1.1% | not timed | not timed | 2312.96 ± 0.1% | 13.68 ± 0.7% | not timed | not timed | 2267.51 ± 1.8% | | 1.00 | 0.98 | 166.16 |
| 02-literal-alternate/sherlock-ru | 899 | 9500.83 ± 0.8% | not timed | not timed | 5160.18 ± 0.2% | 29.00 ± 1.1% | not timed | not timed | 9474.03 ± 0.4% | | 1.00 | 1.84 | 327.61 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2337.24 ± 3.2% | not timed | not timed | 1248.47 ± 0.1% | 11.77 ± 0.4% | not timed | not timed | 2337.88 ± 0.6% | | 1.00 | 1.87 | 198.56 |
| 02-literal-alternate/sherlock-zh | 207 | 17060.43 ± 7.2% | not timed | not timed | 10780.42 ± 0.2% | 41.71 ± 21.2% | not timed | not timed | 17086.62 ± 0.3% | | 1.00 | 1.58 | 409.04 |
| 03-date/ascii | 111817 | 145.67 ± 0.8% | not timed | not timed | 109.94 ± 0.5% | 0.27 ± 4.1% | not timed | not timed | 146.45 ± 1.1% | | 0.99 | 1.33 | 548.74 |
| 04-ruff-noqa/real | 84 | 573.92 ± 0.4% | not timed | not timed | 560.36 ± 0.5% | 22.39 ± 1.6% | not timed | not timed | 573.38 ± 0.4% | | 1.00 | 1.02 | 25.64 |
| 04-ruff-noqa/tweaked | 44 | 992.22 ± 1.0% | not timed | not timed | 566.96 ± 1.2% | 404.96 ± 14.1% | not timed | not timed | 982.69 ± 1.8% | | 1.01 | 1.75 | 2.45 |
| 05-lexer-veryl/single | 124800 | 5.31 ± 0.4% | not timed | not timed | 5.95 ± 0.4% | 0.27 ± 5.0% | not timed | not timed | 5.37 ± 5.0% | | 0.99 | 0.89 | 19.89 |
| 06-cloud-flare-redos/original | 107 | 520.15 ± 0.3% | not timed | not timed | 261.79 ± 0.9% | 32.11 ± 10.1% | not timed | not timed | 520.21 ± 0.7% | | 1.00 | 1.99 | 16.20 |
| 06-cloud-flare-redos/simplified-short | 102 | 453.86 ± 0.4% | not timed | not timed | 267.07 ± 6.7% | 26.51 ± 1.1% | not timed | not timed | 454.55 ± 0.1% | | 1.00 | 1.70 | 17.12 |
| 06-cloud-flare-redos/simplified-long | 10000 | 606.93 ± 0.2% | not timed | not timed | 279.72 ± 0.1% | 38.04 ± 0.7% | not timed | not timed | 607.09 ± 0.3% | | 1.00 | 2.17 | 15.96 |
| 07-unicode-character-data/parse-line | 558784 | 271.72 ± 2.5% | not timed | not timed | 205.59 ± 0.4% | 53.59 ± 2.6% | not timed | not timed | 271.14 ± 1.9% | | 1.00 | 1.32 | 5.07 |
| 08-words/all-english | 56691 | 136.48 ± 0.6% | not timed | not timed | 92.79 ± 0.5% | 15.68 ± 10.2% | not timed | not timed | 136.59 ± 0.5% | | 1.00 | 1.47 | 8.71 |
| 08-words/long-english | 839 | 652.58 ± 0.2% | not timed | not timed | 624.35 ± 0.2% | 37.94 ± 1.0% | not timed | not timed | 653.26 ± 0.3% | | 1.00 | 1.05 | 17.20 |
| 09-aws-keys/full | 0 | 1165.80 ± 2.7% | not timed | not timed | 568.41 ± 0.3% | 78.61 ± 1.6% | not timed | not timed | 1189.54 ± 4.0% | | 0.98 | 2.05 | 14.83 |
| 09-aws-keys/quick | 0 | 1290.43 ± 0.4% | not timed | not timed | 907.03 ± 0.4% | 459.92 ± 13.9% | not timed | not timed | 1293.21 ± 0.5% | | 1.00 | 1.42 | 2.81 |
| 10-bounded-repeat/letters-en | 1833 | 609.92 ± 1.0% | not timed | not timed | 551.24 ± 0.4% | 24.04 ± 0.5% | not timed | not timed | 609.42 ± 1.2% | | 1.00 | 1.11 | 25.37 |
| 10-bounded-repeat/letters-ru | 3475 | 525.03 ± 0.8% | not timed | not timed | 495.74 ± 0.3% | 25.72 ± 9.6% | not timed | not timed | 524.51 ± 1.1% | | 1.00 | 1.06 | 20.41 |
| 10-bounded-repeat/context | 53 | 121.71 ± 2.9% | not timed | not timed | 74.57 ± 1.8% | 24.28 ± 0.3% | not timed | not timed | 120.61 ± 5.3% | | 1.01 | 1.63 | 5.01 |
| 10-bounded-repeat/capitals | 11 | 672.13 ± 8.0% | not timed | not timed | 640.83 ± 0.1% | 44.58 ± 0.5% | not timed | not timed | 672.37 ± 7.9% | | 1.00 | 1.05 | 15.08 |
| 11-unstructured-to-json/extract | 600 | 88.92 ± 0.5% | not timed | not timed | 81.06 ± 0.3% | 64.35 ± 0.7% | not timed | not timed | 89.23 ± 0.6% | | 1.00 | 1.10 | 1.38 |
| 12-dictionary/single | 1 | 570.03 ± 1.5% | not timed | not timed | 548.95 ± 0.2% | 0.52 ± 0.5% | not timed | not timed | 573.92 ± 1.4% | | 0.99 | 1.04 | 1103.91 |
| 14-quadratic/1x | 100 | 30.73 ± 1.5% | not timed | not timed | 13.50 ± 0.4% | 1.26 ± 2.8% | not timed | not timed | 30.69 ± 0.9% | | 1.00 | 2.28 | 24.48 |
| 14-quadratic/2x | 200 | 27.91 ± 0.5% | not timed | not timed | 6.60 ± 0.7% | 0.69 ± 1.6% | not timed | not timed | 27.86 ± 0.8% | | 1.00 | 4.23 | 40.48 |
| 14-quadratic/10x | 1000 | 14.41 ± 1.6% | not timed | not timed | 1.29 ± 0.2% | 0.15 ± 1.0% | not timed | not timed | 14.45 ± 0.5% | | 1.00 | 11.14 | 95.52 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.40 ± 0.8% | not timed | not timed | 0.45 ± 0.3% | 0.67 ± 3.4% | not timed | not timed | 1.40 ± 0.2% | | 1.00 | 3.14 | 2.09 |
| 04-ruff-noqa/compile-real | 1 | 145.75 ± 1.8% | not timed | not timed | 15.82 ± 0.8% | 174.82 ± 3.5% | not timed | not timed | 147.28 ± 0.9% | | 0.99 | 9.21 | 0.83 |
| 05-lexer-veryl/compile-single | 1 | 18.53 ± 0.4% | not timed | not timed | 3.05 ± 0.4% | 7.86 ± 11.6% | not timed | not timed | 18.62 ± 1.2% | | 1.00 | 6.07 | 2.36 |
| 07-unicode-character-data/compile | 1 | 155.49 ± 1.1% | not timed | not timed | 32.59 ± 0.3% | 44.06 ± 1.4% | not timed | not timed | 155.81 ± 1.0% | | 1.00 | 4.77 | 3.53 |
| 09-aws-keys/compile-full | 1 | 60.21 ± 0.5% | not timed | not timed | 8.96 ± 0.9% | 27.96 ± 1.9% | not timed | not timed | 60.47 ± 0.5% | | 1.00 | 6.72 | 2.15 |
| 09-aws-keys/compile-quick | 1 | 221.74 ± 1.2% | not timed | not timed | 60.22 ± 0.1% | 160.67 ± 6.9% | not timed | not timed | 223.20 ± 0.5% | | 0.99 | 3.68 | 1.38 |
| 10-bounded-repeat/compile-context | 1 | 63.87 ± 0.9% | not timed | not timed | 14.56 ± 0.5% | 20.78 ± 3.3% | not timed | not timed | 64.40 ± 0.6% | | 0.99 | 4.39 | 3.07 |
| 10-bounded-repeat/compile-capitals | 1 | 89.03 ± 0.6% | not timed | not timed | 10.82 ± 0.4% | 29.27 ± 1.5% | not timed | not timed | 90.29 ± 1.3% | | 0.99 | 8.23 | 3.04 |
| 11-unstructured-to-json/compile | 1 | 233.33 ± 0.2% | not timed | not timed | 50.17 ± 0.8% | 81.82 ± 2.8% | not timed | not timed | 234.47 ± 0.5% | | 1.00 | 4.65 | 2.85 |
| 12-dictionary/compile-single | 1 | 0.37 ± 0.9% | not timed | not timed | 0.08 ± 40.2% | 0.10 ± 18.3% | not timed | not timed | 0.37 ± 0.5% | | 0.99 | 4.54 | 3.54 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.62 ± 1.2% | not timed | not timed | 7.87 ± 0.5% | 0.78 ± 19.8% | not timed | not timed | 7.54 ± 2.0% | | 1.01 | 0.97 | 9.81 |
| dictionary/search/english-10 | 690 | 426.40 ± 7.5% | not timed | not timed | 131.07 ± 1.4% | 0.01 ± 0.5% | not timed | not timed | 425.80 ± 6.9% | | 1.00 | 3.25 | 65955.65 |
| dictionary/search/english-15 | 15 | 568.68 ± 1.5% | not timed | not timed | 546.12 ± 0.3% | 0.49 ± 0.1% | not timed | not timed | 573.37 ± 1.4% | | 0.99 | 1.04 | 1156.24 |
| folly/awyer-inn-busted | 1 | 23202.99 ± 0.5% | not timed | not timed | 135.25 ± 0.4% | 55.74 ± 0.5% | not timed | not timed | 23226.33 ± 0.5% | | 1.00 | 171.56 | 416.31 |
| folly/literal-never-match-rare | 0 | 29362.68 ± 0.3% | not timed | not timed | 27812.96 ± 0.2% | 28876.89 ± 0.1% | not timed | not timed | 29332.53 ± 0.6% | | 1.00 | 1.06 | 1.02 |
| folly/literal-never-match-frequent | 0 | 18816.13 ± 0.4% | not timed | not timed | 27720.20 ± 0.4% | 2567.83 ± 0.6% | not timed | not timed | 18804.99 ± 0.2% | | 1.00 | 0.68 | 7.33 |
| folly/literal-never-match-tricksy | 1 | 24658.02 ± 0.5% | not timed | not timed | 5581.85 ± 7.6% | 1624.37 ± 0.7% | not timed | not timed | 24610.38 ± 0.7% | | 1.00 | 4.42 | 15.18 |
| grep/every-line | 239963 | 1405.29 ± 2.9% | not timed | not timed | 938.78 ± 5.0% | 399.38 ± 19.1% | not timed | not timed | 1411.83 ± 1.5% | | 1.00 | 1.50 | 3.52 |
| grep/long-words-ascii | 5073 | 621.65 ± 3.3% | not timed | not timed | 517.20 ± 1.1% | 53.33 ± 7.8% | not timed | not timed | 621.90 ± 0.4% | | 1.00 | 1.20 | 11.66 |
| imported/leipzig/twain | 811 | 28231.68 ± 0.8% | not timed | not timed | 26985.04 ± 0.7% | 12362.05 ± 9.6% | not timed | not timed | 28308.08 ± 0.3% | | 1.00 | 1.05 | 2.28 |
| imported/leipzig/twain-insensitive | 965 | 13823.35 ± 2.2% | not timed | not timed | 7212.33 ± 0.3% | 53.34 ± 0.2% | not timed | not timed | 14014.72 ± 2.3% | | 0.99 | 1.92 | 259.16 |
| imported/leipzig/shing | 1540 | 20646.28 ± 1.5% | not timed | not timed | 17707.04 ± 3.8% | 41.26 ± 1.8% | not timed | not timed | 20744.67 ± 5.7% | | 1.00 | 1.17 | 500.40 |
| imported/leipzig/huck-saw | 262 | 18133.40 ± 13.9% | not timed | not timed | 15556.36 ± 0.3% | 41.02 ± 1.8% | not timed | not timed | 18772.72 ± 6.1% | | 0.97 | 1.17 | 442.04 |
| imported/leipzig/word-ending-nn | 262 | 639.45 ± 0.3% | not timed | not timed | 632.99 ± 1.0% | 29.29 ± 0.5% | not timed | not timed | 639.38 ± 1.2% | | 1.00 | 1.01 | 21.83 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9881.69 ± 1.9% | not timed | not timed | 4117.22 ± 0.6% | 12.22 ± 1.8% | not timed | not timed | 10028.32 ± 3.5% | | 0.99 | 2.40 | 808.41 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 16288.75 ± 10.2% | not timed | not timed | 14459.24 ± 0.3% | 22.23 ± 0.8% | not timed | not timed | 16682.72 ± 3.8% | | 0.98 | 1.13 | 732.89 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5709.43 ± 1.5% | not timed | not timed | 960.69 ± 1.2% | 13.41 ± 0.4% | not timed | not timed | 5745.16 ± 1.1% | | 0.99 | 5.94 | 425.90 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 14547.12 ± 4.5% | not timed | not timed | 634.00 ± 1.0% | 14.37 ± 0.9% | not timed | not timed | 14707.33 ± 4.0% | | 0.99 | 22.95 | 1012.36 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 13871.17 ± 4.0% | not timed | not timed | 636.67 ± 1.1% | 12.17 ± 2.0% | not timed | not timed | 14099.23 ± 3.5% | | 0.98 | 21.79 | 1140.03 |
| imported/leipzig/tom-river | 2 | 10986.35 ± 2.9% | not timed | not timed | 11909.87 ± 0.1% | 40.94 ± 0.6% | not timed | not timed | 11195.08 ± 3.2% | | 0.98 | 0.92 | 268.38 |
| imported/leipzig/ing | 78424 | 628.98 ± 0.7% | not timed | not timed | 588.85 ± 1.2% | 32.81 ± 4.4% | not timed | not timed | 630.17 ± 0.8% | | 1.00 | 1.07 | 19.17 |
| imported/leipzig/ing-whitespace | 55248 | 1949.83 ± 1.3% | not timed | not timed | 2320.61 ± 0.2% | 24.37 ± 3.4% | not timed | not timed | 1959.36 ± 2.3% | | 1.00 | 0.84 | 80.02 |
| imported/leipzig/awyer-inn | 209 | 9028.53 ± 2.4% | not timed | not timed | 7711.50 ± 0.9% | 27.48 ± 0.4% | not timed | not timed | 9142.57 ± 2.7% | | 0.99 | 1.17 | 328.58 |
| imported/leipzig/quotes-bounded | 8886 | 2160.40 ± 4.4% | not timed | not timed | 3392.95 ± 0.7% | 43.76 ± 1.1% | not timed | not timed | 2212.58 ± 2.9% | | 0.98 | 0.64 | 49.37 |
| imported/leipzig/non-ascii-alternate | 2 | 24140.15 ± 2.8% | not timed | not timed | 16179.38 ± 0.6% | 62.72 ± 0.6% | not timed | not timed | 24517.94 ± 2.4% | | 0.98 | 1.49 | 384.91 |
| imported/leipzig/math-symbols | 69 | 2129.18 ± 13.5% | not timed | not timed | 637.04 ± 1.0% | 44.51 ± 0.4% | not timed | not timed | 2318.95 ± 14.3% | | 0.92 | 3.34 | 47.84 |
| imported/leipzig/bounded-strings-ending-z | 0 | 641.76 ± 0.3% | not timed | not timed | 635.77 ± 1.7% | 30.32 ± 0.5% | not timed | not timed | 641.75 ± 0.5% | | 1.00 | 1.01 | 21.17 |
| imported/lh3lh3-reb/uri | 17549 | 974.61 ± 6.1% | not timed | not timed | 1024.67 ± 3.8% | 33.53 ± 2.3% | not timed | not timed | 983.98 ± 5.0% | | 0.99 | 0.95 | 29.06 |
| imported/lh3lh3-reb/email | 15057 | 1320.98 ± 5.6% | not timed | not timed | 1070.18 ± 1.3% | 37.41 ± 3.0% | not timed | not timed | 1329.28 ± 2.2% | | 0.99 | 1.23 | 35.31 |
| imported/lh3lh3-reb/date | 668 | 1067.12 ± 4.5% | not timed | not timed | 956.61 ± 1.1% | 60.29 ± 1.8% | not timed | not timed | 1085.00 ± 2.9% | | 0.98 | 1.12 | 17.70 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 810.80 ± 2.5% | not timed | not timed | 476.89 ± 0.2% | 18.80 ± 1.2% | not timed | not timed | 807.67 ± 2.9% | | 1.00 | 1.70 | 43.13 |
| imported/mariomka/email | 92 | 22144.76 ± 0.9% | not timed | not timed | 26157.67 ± 3.0% | 38.90 ± 2.4% | not timed | not timed | 22228.56 ± 0.5% | | 1.00 | 0.85 | 569.28 |
| imported/mariomka/uri | 5301 | 6313.71 ± 1.0% | not timed | not timed | 7211.71 ± 0.5% | 38.75 ± 0.3% | not timed | not timed | 6336.01 ± 1.0% | | 1.00 | 0.88 | 162.94 |
| imported/mariomka/ip | 5 | 2437.74 ± 2.3% | not timed | not timed | 2423.13 ± 0.6% | 26.21 ± 0.7% | not timed | not timed | 2452.45 ± 3.0% | | 0.99 | 1.01 | 93.01 |
| imported/rsc/no-exponential | 0 | 1060.72 ± 12.1% | not timed | not timed | 642.03 ± 1.2% | 30.91 ± 1.2% | not timed | not timed | 1065.74 ± 1.4% | | 1.00 | 1.65 | 34.32 |
| imported/rsc/literal | 1 | 3075.22 ± 1.4% | not timed | not timed | 2736.67 ± 0.5% | 258.18 ± 18.9% | not timed | not timed | 3124.96 ± 9.3% | | 0.98 | 1.12 | 11.91 |
| imported/rsc/not-literal | 2 | 1138.99 ± 13.0% | not timed | not timed | 1435.31 ± 0.6% | 64.44 ± 2.8% | not timed | not timed | 1147.43 ± 0.4% | | 0.99 | 0.79 | 17.67 |
| imported/rsc/match-class | 1 | 2334.76 ± 4.6% | not timed | not timed | 2815.67 ± 0.2% | 75.19 ± 7.4% | not timed | not timed | 2316.41 ± 0.6% | | 1.01 | 0.83 | 31.05 |
| imported/rsc/match-class-in-range | 1 | 2320.17 ± 7.7% | not timed | not timed | 4371.12 ± 1.7% | 78.66 ± 4.0% | not timed | not timed | 2314.17 ± 8.3% | | 1.00 | 0.53 | 29.50 |
| imported/rsc/match-class-unicode | 1 | 639.94 ± 0.6% | not timed | not timed | 594.21 ± 0.6% | 83.66 ± 2.0% | not timed | not timed | 638.31 ± 1.0% | | 1.00 | 1.08 | 7.65 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1579.89 ± 4.3% | not timed | not timed | 1509.57 ± 1.0% | 414.92 ± 3.1% | not timed | not timed | 1537.54 ± 4.2% | | 1.03 | 1.05 | 3.81 |
| imported/rsc/anchored-literal-long-non-match | 0 | 23851.89 ± 0.7% | not timed | not timed | 22502.57 ± 1.0% | 6176.96 ± 1.8% | not timed | not timed | 23843.22 ± 4.1% | | 1.00 | 1.06 | 3.86 |
| imported/rsc/anchored-literal-short-match | 4 | 838.05 ± 2.2% | not timed | not timed | 994.18 ± 0.6% | 107.15 ± 4.1% | not timed | not timed | 841.70 ± 2.4% | | 1.00 | 0.84 | 7.82 |
| imported/rsc/anchored-literal-long-match | 4 | 12637.53 ± 2.9% | not timed | not timed | 14918.62 ± 0.7% | 1649.83 ± 1.3% | not timed | not timed | 12520.89 ± 1.4% | | 1.01 | 0.85 | 7.66 |
| imported/rsc/one-pass-short | 17 | 707.16 ± 11.8% | not timed | not timed | 479.67 ± 0.6% | 41.79 ± 11.1% | not timed | not timed | 719.88 ± 2.5% | | 0.98 | 1.47 | 16.92 |
| imported/rsc/one-pass-short-not | 17 | 457.47 ± 2.6% | not timed | not timed | 441.45 ± 1.3% | 36.65 ± 14.9% | not timed | not timed | 457.78 ± 0.9% | | 1.00 | 1.04 | 12.48 |
| imported/rsc/one-pass-long-prefix | 26 | 658.71 ± 2.7% | not timed | not timed | 546.58 ± 0.7% | 131.90 ± 14.8% | not timed | not timed | 671.07 ± 5.1% | | 0.98 | 1.21 | 4.99 |
| imported/rsc/one-pass-long-prefix-not | 26 | 669.51 ± 6.5% | not timed | not timed | 548.79 ± 0.5% | 96.49 ± 14.6% | not timed | not timed | 672.48 ± 1.7% | | 1.00 | 1.22 | 6.94 |
| imported/rsc/long-needle1 | 31 | 42161.90 ± 0.4% | not timed | not timed | 37318.14 ± 6.3% | 4.63 ± 1.6% | not timed | not timed | 42227.45 ± 0.3% | | 1.00 | 1.13 | 9106.38 |
| imported/rsc/long-needle2 | 31 | 42041.22 ± 4.7% | not timed | not timed | 259.21 ± 0.3% | 4.65 ± 1.6% | not timed | not timed | 42062.75 ± 0.5% | | 1.00 | 162.19 | 9044.07 |
| imported/rsc/easy0-32 | 26 | 2315.83 ± 14.7% | not timed | not timed | 2639.45 ± 0.4% | 192.63 ± 9.1% | not timed | not timed | 2344.37 ± 2.7% | | 0.99 | 0.88 | 12.02 |
| imported/rsc/easy0-1k | 26 | 23870.60 ± 1.6% | not timed | not timed | 19002.13 ± 0.7% | 3061.37 ± 10.3% | not timed | not timed | 23860.02 ± 15.0% | | 1.00 | 1.26 | 7.80 |
| imported/rsc/easy0-32k | 26 | 54274.23 ± 2.3% | not timed | not timed | 39467.99 ± 0.9% | 27589.87 ± 35.8% | not timed | not timed | 54384.23 ± 1.0% | | 1.00 | 1.38 | 1.97 |
| imported/rsc/easy0-1mb | 26 | 49469.12 ± 0.2% | not timed | not timed | 36275.85 ± 0.4% | 58015.73 ± 0.5% | not timed | not timed | 49514.91 ± 0.2% | | 1.00 | 1.36 | 0.85 |
| imported/rsc/easy1-32 | 19 | 1310.86 ± 10.4% | not timed | not timed | 1369.28 ± 0.8% | 176.83 ± 22.0% | not timed | not timed | 1313.82 ± 1.6% | | 1.00 | 0.96 | 7.41 |
| imported/rsc/easy1-1k | 19 | 26861.05 ± 2.9% | not timed | not timed | 27943.16 ± 1.3% | 3184.60 ± 31.0% | not timed | not timed | 26763.17 ± 2.3% | | 1.00 | 0.96 | 8.43 |
| imported/rsc/easy1-32k | 19 | 847216.20 ± 3.4% | not timed | not timed | 871870.23 ± 1.0% | 30254.24 ± 15.4% | not timed | not timed | 846652.03 ± 1.4% | | 1.00 | 0.97 | 28.00 |
| imported/rsc/easy1-1mb | 19 | 27014820.67 ± 1.0% | not timed | not timed | 28194483.33 ± 0.6% | 60176.99 ± 0.7% | not timed | not timed | 26900756.09 ± 0.8% | | 1.00 | 0.96 | 448.92 |
| imported/rsc/medium-32 | 27 | 790.90 ± 2.5% | not timed | not timed | 1258.58 ± 0.4% | 93.71 ± 7.7% | not timed | not timed | 790.08 ± 1.1% | | 1.00 | 0.63 | 8.44 |
| imported/rsc/medium-1k | 27 | 14092.25 ± 1.4% | not timed | not timed | 22235.55 ± 0.9% | 97.93 ± 7.2% | not timed | not timed | 14031.73 ± 3.4% | | 1.00 | 0.63 | 143.90 |
| imported/rsc/medium-32k | 27 | 440528.20 ± 0.5% | not timed | not timed | 698843.97 ± 9.0% | 64.67 ± 0.9% | not timed | not timed | 440907.51 ± 0.6% | | 1.00 | 0.63 | 6811.66 |
| imported/rsc/medium-1mb | 27 | 14096718.77 ± 0.8% | not timed | not timed | 22163618.65 ± 0.6% | 65.76 ± 6.0% | not timed | not timed | 14052964.84 ± 2.3% | | 1.00 | 0.64 | 214361.52 |
| imported/rsc/hard-32 | 58 | 569.34 ± 2.7% | not timed | not timed | 479.70 ± 0.4% | 64.42 ± 10.5% | not timed | not timed | 568.90 ± 0.6% | | 1.00 | 1.19 | 8.84 |
| imported/rsc/hard-1k | 27 | 14062.87 ± 2.4% | not timed | not timed | 19512.38 ± 0.5% | 52.18 ± 4.5% | not timed | not timed | 14075.75 ± 9.1% | | 1.00 | 0.72 | 269.53 |
| imported/rsc/hard-32k | 27 | 439230.94 ± 0.5% | not timed | not timed | 607042.80 ± 11.4% | 39.18 ± 1.6% | not timed | not timed | 438811.52 ± 0.8% | | 1.00 | 0.72 | 11209.97 |
| imported/rsc/hard-1mb | 51 | 10325544.88 ± 1.1% | not timed | not timed | 8626988.80 ± 0.6% | 39.69 ± 1.1% | not timed | not timed | 10320022.76 ± 0.7% | | 1.00 | 1.20 | 260140.39 |
| imported/rsc/reallyhard0-32 | 58 | 346.92 ± 1.9% | not timed | not timed | 289.81 ± 0.6% | 64.95 ± 10.3% | not timed | not timed | 347.16 ± 0.6% | | 1.00 | 1.20 | 5.34 |
| imported/rsc/reallyhard0-1k | 27 | 627.74 ± 0.3% | not timed | not timed | 623.27 ± 0.3% | 53.00 ± 6.0% | not timed | not timed | 628.28 ± 0.5% | | 1.00 | 1.01 | 11.84 |
| imported/rsc/reallyhard0-32k | 27 | 636.79 ± 0.3% | not timed | not timed | 637.85 ± 0.4% | 39.48 ± 0.6% | not timed | not timed | 637.72 ± 0.4% | | 1.00 | 1.00 | 16.13 |
| imported/rsc/reallyhard0-1mb | 51 | 637.40 ± 0.3% | not timed | not timed | 639.16 ± 0.3% | 39.62 ± 0.4% | not timed | not timed | 637.91 ± 0.3% | | 1.00 | 1.00 | 16.09 |
| imported/rsc/reallyreallyhard0-32 | 47 | 372.00 ± 3.4% | not timed | not timed | 263.51 ± 0.5% | 74.98 ± 8.9% | not timed | not timed | 372.60 ± 2.3% | | 1.00 | 1.41 | 4.96 |
| imported/rsc/reallyreallyhard0-1k | 16 | 9356.38 ± 0.7% | not timed | not timed | 8048.54 ± 1.2% | 40.96 ± 1.0% | not timed | not timed | 9390.84 ± 0.8% | | 1.00 | 1.16 | 228.41 |
| imported/rsc/reallyreallyhard0-32k | 16 | 49257.23 ± 0.7% | not timed | not timed | 36379.79 ± 9.1% | 30.56 ± 1.1% | not timed | not timed | 49282.90 ± 0.4% | | 1.00 | 1.35 | 1611.61 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 40070.36 ± 1.0% | not timed | not timed | 33807.86 ± 0.4% | 30.65 ± 4.7% | not timed | not timed | 39902.14 ± 0.9% | | 1.00 | 1.19 | 1307.27 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 361.86 ± 1.9% | not timed | not timed | 247.32 ± 0.8% | 76.08 ± 7.3% | not timed | not timed | 363.71 ± 3.5% | | 0.99 | 1.46 | 4.76 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 7423.71 ± 0.6% | not timed | not timed | 8185.45 ± 1.1% | 41.35 ± 0.6% | not timed | not timed | 7459.90 ± 0.2% | | 1.00 | 0.91 | 179.51 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 47430.80 ± 0.1% | not timed | not timed | 36306.69 ± 1.6% | 30.57 ± 1.9% | not timed | not timed | 47453.41 ± 5.0% | | 1.00 | 1.31 | 1551.37 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 42139.92 ± 0.2% | not timed | not timed | 36102.12 ± 0.3% | 30.73 ± 4.6% | not timed | not timed | 42167.62 ± 0.3% | | 1.00 | 1.17 | 1371.17 |
| imported/sherlock/name-sherlock | 776 | 35720.07 ± 2.9% | not timed | not timed | 33327.59 ± 0.4% | 12015.50 ± 30.7% | not timed | not timed | 36450.98 ± 8.0% | | 0.98 | 1.07 | 2.97 |
| imported/sherlock/name-holmes | 2766 | 24238.01 ± 7.0% | not timed | not timed | 25318.29 ± 12.2% | 4061.67 ± 3.2% | not timed | not timed | 24979.57 ± 8.9% | | 0.97 | 0.96 | 5.97 |
| imported/sherlock/name-sherlock-holmes | 1365 | 36509.19 ± 6.5% | not timed | not timed | 32753.82 ± 0.8% | 10677.69 ± 28.1% | not timed | not timed | 36478.29 ± 2.2% | | 1.00 | 1.11 | 3.42 |
| imported/sherlock/name-sherlock-casei | 816 | 31939.45 ± 0.4% | not timed | not timed | 10197.88 ± 0.2% | 40.50 ± 0.6% | not timed | not timed | 31934.11 ± 0.3% | | 1.00 | 3.13 | 788.58 |
| imported/sherlock/name-holmes-casei | 2802 | 19714.09 ± 2.2% | not timed | not timed | 7089.30 ± 0.2% | 54.41 ± 0.6% | not timed | not timed | 19756.71 ± 0.9% | | 1.00 | 2.78 | 362.32 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 28587.74 ± 0.5% | not timed | not timed | 9956.93 ± 0.3% | 40.32 ± 1.0% | not timed | not timed | 28632.86 ± 0.2% | | 1.00 | 2.87 | 709.07 |
| imported/sherlock/name-whitespace | 1461 | 24787.28 ± 1.2% | not timed | not timed | 26278.93 ± 0.2% | 8055.30 ± 18.1% | not timed | not timed | 24959.88 ± 3.1% | | 0.99 | 0.94 | 3.08 |
| imported/sherlock/name-alt1 | 1142 | 22865.88 ± 0.5% | not timed | not timed | 34599.78 ± 3.6% | 5176.33 ± 29.2% | not timed | not timed | 22896.87 ± 2.1% | | 1.00 | 0.66 | 4.42 |
| imported/sherlock/name-alt2 | 3542 | 14752.23 ± 0.4% | not timed | not timed | 8810.41 ± 0.4% | 41.75 ± 0.6% | not timed | not timed | 14764.92 ± 0.4% | | 1.00 | 1.67 | 353.32 |
| imported/sherlock/name-alt3 | 4507 | 10688.56 ± 1.2% | not timed | not timed | 7631.34 ± 0.4% | 13.19 ± 0.3% | not timed | not timed | 10636.43 ± 1.7% | | 1.00 | 1.40 | 810.37 |
| imported/sherlock/name-alt3-casei | 4593 | 1768.69 ± 1.6% | not timed | not timed | 1387.51 ± 0.2% | 8.27 ± 0.6% | not timed | not timed | 1768.68 ± 1.0% | | 1.00 | 1.27 | 213.77 |
| imported/sherlock/name-alt4 | 3686 | 10058.95 ± 0.3% | not timed | not timed | 8176.78 ± 6.4% | 41.57 ± 5.2% | not timed | not timed | 10042.59 ± 0.6% | | 1.00 | 1.23 | 242.00 |
| imported/sherlock/name-alt4-casei | 4254 | 3969.26 ± 3.8% | not timed | not timed | 4089.74 ± 1.1% | 23.88 ± 1.1% | not timed | not timed | 4005.06 ± 4.5% | | 0.99 | 0.97 | 166.24 |
| imported/sherlock/name-alt5 | 4028 | 12947.00 ± 0.6% | not timed | not timed | 8441.17 ± 0.4% | 28.89 ± 0.8% | not timed | not timed | 12918.28 ± 1.6% | | 1.00 | 1.53 | 448.18 |
| imported/sherlock/name-alt5-casei | 4104 | 5793.97 ± 9.0% | not timed | not timed | 3007.54 ± 0.1% | 17.38 ± 0.3% | not timed | not timed | 5849.05 ± 7.4% | | 0.99 | 1.93 | 333.45 |
| imported/sherlock/no-match-uncommon | 0 | 42535.33 ± 0.7% | not timed | not timed | 37184.45 ± 0.3% | 54383.67 ± 0.3% | not timed | not timed | 42568.45 ± 0.3% | | 1.00 | 1.14 | 0.78 |
| imported/sherlock/no-match-common | 0 | 42227.71 ± 0.3% | not timed | not timed | 37028.09 ± 0.7% | 1996.80 ± 0.5% | not timed | not timed | 42189.12 ± 0.4% | | 1.00 | 1.14 | 21.15 |
| imported/sherlock/no-match-really-common | 0 | 31284.15 ± 0.9% | not timed | not timed | 31990.87 ± 0.5% | 1994.50 ± 0.1% | not timed | not timed | 31255.72 ± 1.0% | | 1.00 | 0.98 | 15.69 |
| imported/sherlock/the-lower | 21654 | 2786.45 ± 2.0% | not timed | not timed | 2448.07 ± 0.4% | 277.87 ± 17.1% | not timed | not timed | 2827.16 ± 2.7% | | 0.99 | 1.14 | 10.03 |
| imported/sherlock/the-upper | 2223 | 19254.49 ± 1.9% | not timed | not timed | 21582.08 ± 1.3% | 3101.41 ± 15.1% | not timed | not timed | 19425.68 ± 2.4% | | 0.99 | 0.89 | 6.21 |
| imported/sherlock/the-casei | 23961 | 2622.92 ± 0.8% | not timed | not timed | 1461.58 ± 1.1% | 47.60 ± 39.9% | not timed | not timed | 2619.55 ± 4.0% | | 1.00 | 1.79 | 55.11 |
| imported/sherlock/everything-greedy | 581881 | 324.76 ± 1.5% | not timed | not timed | 199.50 ± 0.5% | 35.13 ± 37.3% | not timed | not timed | 327.17 ± 5.2% | | 0.99 | 1.63 | 9.24 |
| imported/sherlock/everything-greedy-nl | 594933 | 536.70 ± 0.4% | not timed | not timed | 254.83 ± 0.5% | 40.15 ± 1.1% | not timed | not timed | 537.41 ± 0.6% | | 1.00 | 2.11 | 13.37 |
| imported/sherlock/letters | 447175 | 67.68 ± 10.9% | not timed | not timed | 41.37 ± 0.6% | 5.41 ± 19.3% | not timed | not timed | 67.93 ± 9.7% | | 1.00 | 1.64 | 12.51 |
| imported/sherlock/letters-upper | 14180 | 471.73 ± 2.4% | not timed | not timed | 401.67 ± 0.4% | 33.54 ± 30.2% | not timed | not timed | 472.43 ± 0.3% | | 1.00 | 1.17 | 14.06 |
| imported/sherlock/letters-lower | 432995 | 68.37 ± 1.4% | not timed | not timed | 42.43 ± 0.6% | 6.31 ± 1.1% | not timed | not timed | 68.59 ± 0.6% | | 1.00 | 1.61 | 10.83 |
| imported/sherlock/words | 447639 | 130.17 ± 7.3% | not timed | not timed | 92.75 ± 0.2% | 15.26 ± 12.3% | not timed | not timed | 130.80 ± 0.9% | | 1.00 | 1.40 | 8.53 |
| imported/sherlock/before-holmes | 4073 | 13337.33 ± 1.0% | not timed | not timed | 14625.09 ± 2.6% | 28.11 ± 0.5% | not timed | not timed | 13327.23 ± 1.5% | | 1.00 | 0.91 | 474.41 |
| imported/sherlock/before-after-holmes | 2593 | 12792.76 ± 1.0% | not timed | not timed | 15333.90 ± 1.0% | 28.15 ± 0.4% | not timed | not timed | 12770.01 ± 9.8% | | 1.00 | 0.83 | 454.42 |
| imported/sherlock/holmes-cochar-watson | 150 | 8141.55 ± 1.2% | not timed | not timed | 7130.10 ± 0.4% | 41.56 ± 0.7% | not timed | not timed | 8166.69 ± 1.7% | | 1.00 | 1.14 | 195.88 |
| imported/sherlock/holmes-coword-watson | 14309 | 1322.20 ± 0.1% | not timed | not timed | 1298.15 ± 0.5% | 8.49 ± 0.7% | not timed | not timed | 1321.33 ± 0.2% | | 1.00 | 1.02 | 155.65 |
| imported/sherlock/quotes | 14437 | 1465.74 ± 0.3% | not timed | not timed | 2044.71 ± 4.2% | 40.69 ± 0.7% | not timed | not timed | 1467.95 ± 0.3% | | 1.00 | 0.72 | 36.03 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 29193.59 ± 5.7% | not timed | not timed | 28377.61 ± 0.2% | 48.22 ± 0.4% | not timed | not timed | 29209.76 ± 0.3% | | 1.00 | 1.03 | 605.41 |
| imported/sherlock/word-ending-n | 35297 | 488.55 ± 1.3% | not timed | not timed | 433.42 ± 0.3% | 28.25 ± 15.8% | not timed | not timed | 489.23 ± 0.5% | | 1.00 | 1.13 | 17.29 |
| imported/sherlock/repeated-class-negation | 2130 | 14897.01 ± 1.8% | not timed | not timed | 15413.56 ± 5.7% | 12.47 ± 0.4% | not timed | not timed | 15024.31 ± 1.3% | | 0.99 | 0.97 | 1194.55 |
| imported/sherlock/ing-suffix | 20547 | 594.34 ± 0.7% | not timed | not timed | 544.68 ± 1.7% | 33.76 ± 0.3% | not timed | not timed | 593.63 ± 1.8% | | 1.00 | 1.09 | 17.61 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1739.98 ± 5.7% | not timed | not timed | 2710.09 ± 4.4% | 24.53 ± 1.8% | not timed | not timed | 1749.48 ± 0.8% | | 0.99 | 0.64 | 70.94 |
| opt/accelerate/whole-line | 239963 | 550.95 ± 2.1% | not timed | not timed | 441.53 ± 5.8% | 111.23 ± 16.1% | not timed | not timed | 550.77 ± 0.2% | | 1.00 | 1.25 | 4.95 |
| opt/accelerate/non-dna | 16745 | 532.90 ± 0.3% | not timed | not timed | 504.63 ± 0.3% | 38.32 ± 23.5% | not timed | not timed | 530.20 ± 6.5% | | 1.01 | 1.06 | 13.91 |
| opt/backtrack/words-english | 40536 | 144.25 ± 9.0% | not timed | not timed | 124.58 ± 0.7% | 24.12 ± 8.4% | not timed | not timed | 143.97 ± 7.3% | | 1.00 | 1.16 | 5.98 |
| opt/fixed-length/too-small-ascii | 0 | 1393.85 ± 1.9% | not timed | not timed | 990.12 ± 9.8% | 141.12 ± 1.6% | not timed | not timed | 1384.48 ± 3.7% | | 1.01 | 1.41 | 9.88 |
| opt/fixed-length/too-big-ascii | 0 | 12128.68 ± 1.6% | not timed | not timed | 8173.70 ± 1.7% | 171.60 ± 1.3% | not timed | not timed | 11989.72 ± 2.2% | | 1.01 | 1.48 | 70.68 |
| opt/fixed-length/go33484-1 | 0 | 2354142.99 ± 1.6% | not timed | not timed | 1566616.55 ± 0.5% | 106472.94 ± 3.2% | not timed | not timed | 2339156.57 ± 5.4% | | 1.01 | 1.50 | 22.11 |
| opt/fixed-length/go33484-2 | 0 | 2363288.04 ± 1.4% | not timed | not timed | 1566815.35 ± 3.7% | 48354.38 ± 1.4% | not timed | not timed | 2350248.27 ± 2.8% | | 1.01 | 1.51 | 48.87 |
| opt/fixed-length/go33484-3 | 0 | 234191.91 ± 1.9% | not timed | not timed | 158664.09 ± 1.0% | 1107.33 ± 0.5% | not timed | not timed | 233353.80 ± 1.3% | | 1.00 | 1.48 | 211.49 |
| opt/literal-alt/one-pattern | 1 | 665.48 ± 0.9% | not timed | not timed | 654.82 ± 0.1% | 0.51 ± 0.6% | not timed | not timed | 665.34 ± 1.2% | | 1.00 | 1.02 | 1305.87 |
| opt/onepass/fn-predicate | 916 | 463.25 ± 0.3% | not timed | not timed | 444.45 ± 1.0% | 231.67 ± 15.5% | not timed | not timed | 465.53 ± 0.4% | | 1.00 | 1.04 | 2.00 |
| opt/onepass/first-three-words-english | 35128 | 192.27 ± 12.9% | not timed | not timed | 243.36 ± 0.4% | 96.77 ± 11.8% | not timed | not timed | 193.44 ± 0.8% | | 0.99 | 0.79 | 1.99 |
| opt/prefilter/literal-english | 1 | 41742.62 ± 0.2% | not timed | not timed | 36280.67 ± 0.3% | 24563.62 ± 0.7% | not timed | not timed | 41775.61 ± 0.1% | | 1.00 | 1.15 | 1.70 |
| opt/prefilter/literal-casei-english | 1 | 32227.47 ± 0.3% | not timed | not timed | 11817.95 ± 4.5% | 40.73 ± 1.0% | not timed | not timed | 32228.50 ± 0.3% | | 1.00 | 2.73 | 791.17 |
| opt/prefilter/literal-russian | 1 | 42897.76 ± 5.6% | not timed | not timed | 36499.84 ± 0.1% | 2279.30 ± 4.1% | not timed | not timed | 42955.08 ± 0.2% | | 1.00 | 1.18 | 18.82 |
| opt/prefilter/literal-casei-russian | 1 | 23678.58 ± 0.3% | not timed | not timed | 9003.69 ± 0.6% | 42.64 ± 0.6% | not timed | not timed | 23700.24 ± 10.9% | | 1.00 | 2.63 | 555.32 |
| opt/prefilter/rust-functions | 948 | 12809.33 ± 0.6% | not timed | not timed | 11402.87 ± 0.3% | 2096.25 ± 0.4% | not timed | not timed | 12864.62 ± 0.5% | | 1.00 | 1.12 | 6.11 |
| opt/reverse-anchored/word-end | 1 | 42222085.66 ± 1.3% | not timed | not timed | 37498694.88 ± 0.9% | 64.05 ± 1.2% | not timed | not timed | 42369549.76 ± 0.6% | | 1.00 | 1.13 | 659166.39 |
| opt/reverse-inner/holmes | 2593 | 12732.34 ± 1.2% | not timed | not timed | 15310.43 ± 3.0% | 28.04 ± 0.4% | not timed | not timed | 12718.32 ± 1.1% | | 1.00 | 0.83 | 454.09 |
| opt/reverse-inner/email | 47 | 28934.66 ± 1.5% | not timed | not timed | 29423.15 ± 0.2% | 38.68 ± 2.3% | not timed | not timed | 29029.37 ± 0.7% | | 1.00 | 0.98 | 748.13 |
| opt/reverse-inner/factored-prefix | 3542 | 630.41 ± 0.2% | not timed | not timed | 624.57 ± 0.2% | 15.06 ± 3.4% | not timed | not timed | 630.37 ± 0.4% | | 1.00 | 1.01 | 41.85 |
| opt/reverse-inner/no-quadratic-backward | 0 | 22528.91 ± 0.5% | not timed | not timed | 642.56 ± 0.4% | 102.90 ± 0.7% | not timed | not timed | 22502.84 ± 0.7% | | 1.00 | 35.06 | 218.93 |
| opt/reverse-inner/no-quadratic-forward | 0 | 747.84 ± 2.0% | not timed | not timed | 296.13 ± 0.3% | 34.87 ± 0.6% | not timed | not timed | 747.23 ± 1.9% | | 1.00 | 2.53 | 21.45 |
| opt/reverse-suffix/holmes | 4073 | 13302.28 ± 1.2% | not timed | not timed | 14623.30 ± 1.7% | 28.07 ± 0.5% | not timed | not timed | 13325.53 ± 1.1% | | 1.00 | 0.91 | 473.86 |
| opt/reverse-suffix/no-quadratic | 0 | 22524.81 ± 5.2% | not timed | not timed | 642.27 ± 0.3% | 102.42 ± 0.7% | not timed | not timed | 22553.44 ± 0.4% | | 1.00 | 35.07 | 219.92 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 207.67 ± 2.4% | not timed | not timed | 226.47 ± 2.9% | 18.39 ± 13.3% | not timed | not timed | 211.66 ± 7.3% | | 0.98 | 0.92 | 11.29 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 211.53 ± 1.9% | not timed | not timed | 226.31 ± 1.0% | 19.85 ± 22.8% | not timed | not timed | 211.22 ± 10.9% | | 1.00 | 0.93 | 10.65 |
| reported/i1095-word-repetition/unicode-search | 512 | 152.87 ± 31.7% | not timed | not timed | 0.61 ± 0.6% | 125.29 ± 7.8% | not timed | not timed | 155.02 ± 35.0% | | 0.99 | 250.56 | 1.22 |
| reported/i1095-word-repetition/ascii-search | 256 | 338.10 ± 1.7% | not timed | not timed | 319.96 ± 0.3% | 119.85 ± 0.6% | not timed | not timed | 338.71 ± 1.5% | | 1.00 | 1.06 | 2.82 |
| reported/i13-subset-regex/original-ascii | 4094 | 9904.46 ± 1.8% | not timed | not timed | 4096.94 ± 0.2% | 12.33 ± 0.3% | not timed | not timed | 10037.74 ± 1.7% | | 0.99 | 2.42 | 803.57 |
| reported/i13-subset-regex/original-unicode | 4094 | 9853.98 ± 3.7% | not timed | not timed | 251.86 ± 2.0% | 12.36 ± 1.5% | not timed | not timed | 10010.24 ± 1.8% | | 0.98 | 39.13 | 796.96 |
| reported/i13-subset-regex/big-ascii | 1955 | 9206.53 ± 2.3% | not timed | not timed | 66.19 ± 2.2% | 10.72 ± 0.5% | not timed | not timed | 9239.88 ± 2.2% | | 1.00 | 139.09 | 858.63 |
| reported/i13-subset-regex/big-unicode | 1955 | 9206.40 ± 2.1% | not timed | not timed | 11.82 ± 55.6% | 10.74 ± 0.5% | not timed | not timed | 9239.96 ± 1.9% | | 1.00 | 778.74 | 857.53 |
| reported/i13-subset-regex/huge-ascii | 55 | 8712.10 ± 2.2% | not timed | not timed | 11.31 ± 0.7% | 10.08 ± 0.9% | not timed | not timed | 8741.09 ± 2.2% | | 1.00 | 770.30 | 864.46 |
| reported/i13-subset-regex/huge-unicode | 55 | 8660.52 ± 2.5% | not timed | not timed | 11.18 ± 1.6% | 9.95 ± 0.5% | not timed | not timed | 8684.70 ± 2.0% | | 1.00 | 774.98 | 870.37 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.73 ± 0.7% | not timed | not timed | 11.24 ± 0.8% | 10.03 ± 1.2% | not timed | not timed | 7.72 ± 1.3% | | 1.00 | 0.69 | 0.77 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.81 ± 0.8% | not timed | not timed | 11.22 ± 0.6% | 10.06 ± 0.7% | not timed | not timed | 7.17 ± 1.0% | | 0.95 | 0.61 | 0.68 |
| reported/i787-keywords/ascii | 5674 | 573.38 ± 1.2% | not timed | not timed | 152.25 ± 0.3% | 8.09 ± 0.3% | not timed | not timed | 574.53 ± 1.3% | | 1.00 | 3.77 | 70.85 |
| reported/i787-keywords/opt-ascii | 5674 | 572.67 ± 1.5% | not timed | not timed | 292.70 ± 0.8% | 12.58 ± 17.8% | not timed | not timed | 573.70 ± 2.9% | | 1.00 | 1.96 | 45.51 |
| slow/quadratic-regex-1x | 100 | 8.52 ± 10.4% | not timed | not timed | 6.76 ± 0.6% | 0.06 ± 0.2% | not timed | not timed | 8.53 ± 0.7% | | 1.00 | 1.26 | 131.98 |
| slow/quadratic-regex-2x | 199 | 3.82 ± 1.0% | not timed | not timed | 3.32 ± 0.4% | 0.02 ± 6.6% | not timed | not timed | 3.83 ± 0.7% | | 1.00 | 1.15 | 231.70 |
| slow/quadratic-haystack-1x | 100 | 30.59 ± 9.2% | not timed | not timed | 13.48 ± 0.4% | 1.30 ± 10.2% | not timed | not timed | 30.42 ± 1.9% | | 1.01 | 2.27 | 23.58 |
| slow/quadratic-haystack-2x | 200 | 27.81 ± 5.0% | not timed | not timed | 6.58 ± 0.5% | 0.71 ± 7.5% | not timed | not timed | 27.74 ± 0.5% | | 1.00 | 4.23 | 39.36 |
| unicode/codepoints/any-one | 1112064 | 382.35 ± 7.2% | not timed | not timed | 314.52 ± 1.2% | 19.02 ± 25.7% | not timed | not timed | 383.39 ± 0.4% | | 1.00 | 1.22 | 20.10 |
| unicode/codepoints/any-all | 4382592 | 289.95 ± 0.4% | not timed | not timed | 288.85 ± 0.8% | 146.83 ± 0.8% | not timed | not timed | 289.58 ± 0.4% | | 1.00 | 1.00 | 1.97 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.05 ± 0.7% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 636.46 ± 0.6% | not timed | not timed | 637.17 ± 0.3% | 186.34 ± 0.5% | not timed | not timed | 638.23 ± 0.4% | | 1.00 | 1.00 | 3.42 |
| unicode/overlapping-words/ascii | 6156 | 41.71 ± 4.0% | not timed | not timed | 52.44 ± 0.3% | 4.90 ± 1.5% | not timed | not timed | 41.69 ± 0.7% | | 1.00 | 0.80 | 8.51 |
| unicode/overlapping-words/english | 6156 | 20.17 ± 2.4% | not timed | not timed | 3.56 ± 0.5% | 2.89 ± 1.6% | not timed | not timed | 18.39 ± 0.7% | | 1.10 | 5.67 | 6.99 |
| unicode/overlapping-words/russian | 5710 | 8.30 ± 10.6% | not timed | not timed | 3.50 ± 1.0% | 7.11 ± 12.8% | not timed | not timed | 7.69 ± 0.7% | | 1.08 | 2.37 | 1.17 |
| unicode/word/boundary-any-english | 450561 | 136.36 ± 2.0% | not timed | not timed | 92.74 ± 3.2% | 13.74 ± 14.5% | not timed | not timed | 136.12 ± 1.1% | | 1.00 | 1.47 | 9.93 |
| unicode/word/boundary-long-english | 3466 | 642.29 ± 0.9% | not timed | not timed | 629.52 ± 0.5% | 38.17 ± 0.5% | not timed | not timed | 641.63 ± 0.8% | | 1.00 | 1.02 | 16.83 |
| unicode/word/around-holmes-english | 27 | 37193.98 ± 0.7% | not timed | not timed | 35916.82 ± 0.5% | 26.25 ± 0.4% | not timed | not timed | 37276.90 ± 1.0% | | 1.00 | 1.04 | 1416.69 |
| wild/bibleref/long | 874 | 604.55 ± 2.0% | not timed | not timed | 610.89 ± 0.6% | 9.52 ± 8.6% | not timed | not timed | 604.61 ± 0.3% | | 1.00 | 0.99 | 63.49 |
| wild/bibleref/short | 30 | 30.67 ± 10.2% | not timed | not timed | 38.21 ± 0.5% | 17.82 ± 7.1% | not timed | not timed | 30.51 ± 12.3% | | 1.01 | 0.80 | 1.72 |
| wild/bibleref/line | 874 | 538.64 ± 0.6% | not timed | not timed | 283.80 ± 0.4% | 10.85 ± 0.4% | not timed | not timed | 538.95 ± 0.5% | | 1.00 | 1.90 | 49.63 |
| wild/caddy/caddy | 6 | 451.82 ± 3.3% | not timed | not timed | 281.55 ± 0.6% | 89.82 ± 9.4% | not timed | not timed | 452.36 ± 10.2% | | 1.00 | 1.60 | 5.03 |
| wild/dot-star-capture/rust-src-tools | 6 | 1521.48 ± 0.5% | not timed | not timed | 348.66 ± 0.6% | 17.76 ± 1.5% | not timed | not timed | 1522.47 ± 1.5% | | 1.00 | 4.36 | 85.65 |
| wild/ruff/noqa | 84 | 570.72 ± 0.9% | not timed | not timed | 560.45 ± 0.7% | 25.51 ± 2.5% | not timed | not timed | 570.19 ± 0.6% | | 1.00 | 1.02 | 22.38 |
| wild/ruff/unnecessary-coding-comment | 16 | 1095.25 ± 1.1% | not timed | not timed | 741.02 ± 0.3% | 159.99 ± 7.2% | not timed | not timed | 1089.28 ± 0.8% | | 1.01 | 1.48 | 6.85 |
| wild/ruff/string-quote-prefix | 2972 | 1372.34 ± 2.4% | not timed | not timed | 492.37 ± 0.5% | 398.88 ± 10.2% | not timed | not timed | 1374.44 ± 1.7% | | 1.00 | 2.79 | 3.44 |
| wild/ruff/space-around-operator | 1224378 | 260.20 ± 4.1% | not timed | not timed | 246.72 ± 0.5% | 22.00 ± 2.2% | not timed | not timed | 259.95 ± 2.9% | | 1.00 | 1.05 | 11.83 |
| wild/ruff/shebang | 282 | 1007.94 ± 3.5% | not timed | not timed | 432.95 ± 0.7% | 140.88 ± 6.1% | not timed | not timed | 1014.33 ± 3.4% | | 0.99 | 2.33 | 7.15 |
| wild/rustsec-cargo-audit/original-unix | 471 | 16477.67 ± 0.5% | not timed | not timed | 17959.73 ± 0.8% | 7733.63 ± 1.0% | not timed | not timed | 16421.22 ± 0.9% | | 1.00 | 0.92 | 2.13 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15881.13 ± 0.6% | not timed | not timed | 17257.23 ± 0.7% | 7198.90 ± 0.7% | not timed | not timed | 15905.36 ± 0.9% | | 1.00 | 0.92 | 2.21 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 16421.21 ± 5.0% | not timed | not timed | 17926.73 ± 0.5% | 7360.92 ± 0.8% | not timed | not timed | 16407.18 ± 4.8% | | 1.00 | 0.92 | 2.23 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 14842.38 ± 2.9% | not timed | not timed | 17688.74 ± 2.2% | 7674.49 ± 16.6% | not timed | not timed | 14854.64 ± 3.0% | | 1.00 | 0.84 | 1.93 |
| wild/url/search | 234965 | 482.27 ± 1.2% | not timed | not timed | 75.31 ± 1.1% | 2.72 ± 1.1% | not timed | not timed | 482.41 ± 0.9% | | 1.00 | 6.40 | 177.51 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 2.6% | not timed | not timed | 0.01 ± 12.2% | 0.01 ± 28.1% | not timed | not timed | 0.03 ± 3.7% | | 0.98 | 3.47 | 3.89 |
| dictionary/compile/english-15 | 1 | 0.37 ± 11.1% | not timed | not timed | 0.09 ± 1.2% | 0.12 ± 8.6% | not timed | not timed | 0.37 ± 2.2% | | 1.00 | 4.32 | 3.09 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.24 ± 5.3% | not timed | not timed | 0.02 ± 4.8% | 38.14 ± 18.5% | not timed | not timed | 0.24 ± 2.5% | | 1.00 | 9.80 | 0.0062 |
| reported/i1095-word-repetition/ascii-compile | 1 | 45.19 ± 15.8% | not timed | not timed | 15.98 ± 7.3% | 63.29 ± 12.6% | not timed | not timed | 46.11 ± 1.1% | | 0.98 | 2.83 | 0.71 |
| reported/i787-keywords/compile | 1 | 43.43 ± 19.3% | not timed | not timed | 2.34 ± 6.6% | 20.80 ± 29.0% | not timed | not timed | 43.58 ± 4.3% | | 1.00 | 18.58 | 2.09 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 428.55 ± 3.1% | not timed | not timed | 156.79 ± 0.8% | 733.21 ± 16.7% | not timed | not timed | 438.98 ± 4.5% | | 0.98 | 2.73 | 0.58 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 58.98 ± 3.1% | not timed | not timed | 5.03 ± 6.8% | 51.65 ± 6.7% | not timed | not timed | 59.08 ± 5.9% | | 1.00 | 11.73 | 1.14 |
| unicode/compile/one-letter | 53 | 7.47 ± 3.5% | not timed | not timed | 6.03 ± 2.8% | 73.38 ± 11.0% | not timed | not timed | 7.53 ± 14.3% | | 0.99 | 1.24 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.09 ± 15.2% | not timed | not timed | 0.13 ± 1.4% | 74.91 ± 10.5% | not timed | not timed | 1.09 ± 12.2% | | 1.00 | 8.41 | 0.0145 |
| unicode/compile/fifty-letters-ascii | 1 | 220.61 ± 4.4% | not timed | not timed | 69.93 ± 0.2% | 228.79 ± 20.8% | not timed | not timed | 226.28 ± 2.8% | | 0.97 | 3.15 | 0.96 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 490.26 ± 4.3% | not timed | not timed | 50.86 ± 7.8% | 861.67 ± 1.5% | not timed | not timed | 492.52 ± 4.4% | | 1.00 | 9.64 | 0.57 |
| unicode/compile/match-every-line-ascii | 4 | 774.80 ± 3.0% | not timed | not timed | 195.08 ± 0.2% | 816.98 ± 18.5% | not timed | not timed | 784.47 ± 9.0% | | 0.99 | 3.97 | 0.95 |
| unicode/compile/negated-class-matches-codepoint | 1 | 396.25 ± 2.9% | not timed | not timed | 54.36 ± 0.5% | 1578.77 ± 2.9% | not timed | not timed | 408.31 ± 4.0% | | 0.97 | 7.29 | 0.25 |
| wild/bibleref/compile | 3 | 6.39 ± 9.7% | not timed | not timed | 2.37 ± 0.6% | 37.65 ± 11.4% | not timed | not timed | 6.46 ± 9.2% | | 0.99 | 2.70 | 0.17 |
| wild/url/compile | 1 | 0.72 ± 19.4% | not timed | not timed | 0.19 ± 0.9% | 0.50 ± 20.2% | not timed | not timed | 0.73 ± 0.6% | | 0.99 | 3.91 | 1.45 |

