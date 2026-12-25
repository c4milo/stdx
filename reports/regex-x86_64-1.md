# bench-regex

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | AMD EPYC 9V45 96-Core Processor |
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
| literal: a word | 217 | 67927.81 ± 5.7% | 15240.37 ± 2.2% | 54.42 ± 8.0% | 52992.44 ± 3.9% | 16271.13 ± 10.2% | 15.80 ± 4.8% | 160.24 ± 5.4% | 66813.85 ± 5.4% | 4.46 | 1.02 | 1.28 | 4.17 |
| literal: a word that is not there | 0 | 88866.42 ± 2.6% | 15393.45 ± 4.2% | 55.68 ± 3.4% | 68297.63 ± 5.5% | 58809.65 ± 6.1% | 15.90 ± 5.6% | 150.19 ± 4.3% | 86160.90 ± 5.8% | 5.77 | 1.03 | 1.30 | 1.51 |
| literal: one of four words | 661 | 20724.15 ± 4.0% | 2311.14 ± 3.5% | 30.59 ± 11.9% | 14904.61 ± 3.4% | 38.27 ± 22.9% | 5.15 ± 6.0% | 13.24 ± 3.1% | 20630.36 ± 2.7% | 8.97 | 1.00 | 1.39 | 541.59 |
| literal: a word in any case | 217 | 60385.91 ± 5.1% | 2458.35 ± 9.7% | 41.34 ± 6.6% | 14803.66 ± 6.2% | 71.49 ± 3.3% | refused | differs | 61347.15 ± 61.3% | 24.56 | 0.98 | 4.08 | 844.70 |
| literal: an href attribute | 33 | 54797.43 ± 7.1% | 756.79 ± 3.9% | 46.75 ± 8.4% | 46329.74 ± 6.9% | 3644.30 ± 2.6% | 11.48 ± 1.3% | 133.95 ± 3.9% | 55363.52 ± 2.4% | 72.41 | 0.99 | 1.18 | 15.04 |
| literal: a word, second text | 123 | 70505.01 ± 4.5% | 8042.08 ± 5.2% | 55.50 ± 9.8% | 51250.64 ± 4.3% | 14973.65 ± 8.8% | 21.74 ± 4.6% | 134.41 ± 7.2% | 68641.81 ± 4.2% | 8.77 | 1.03 | 1.38 | 4.71 |
| class: two capitalized words | 1331 | 1314.82 ± 3.4% | 720.75 ± 22.8% | 50.70 ± 47.6% | 681.85 ± 4.0% | 60.59 ± 5.9% | 13.74 ± 4.6% | 106.50 ± 6.5% | 1317.57 ± 4.4% | 1.82 | 1.00 | 1.93 | 21.70 |
| class: a word that ends in ing | 3399 | 718.42 ± 4.6% | 720.25 ± 4.3% | 34.76 ± 7.0% | 645.21 ± 5.2% | 46.45 ± 10.0% | 8.29 ± 6.0% | 30.56 ± 8.3% | 724.45 ± 3.6% | 1.00 | 0.99 | 1.11 | 15.47 |
| class: a word in capitals | 2332 | 2027.09 ± 4.3% | 751.85 ± 5.9% | 52.06 ± 3.0% | 692.18 ± 4.2% | 66.69 ± 17.7% | 17.34 ± 5.6% | 139.55 ± 3.8% | 2006.45 ± 4.6% | 2.70 | 1.01 | 2.93 | 30.40 |
| class: a number | 8288 | 4207.19 ± 3.9% | 1043.91 ± 4.5% | 53.72 ± 3.4% | 2425.06 ± 4.6% | 67.95 ± 24.8% | 0.48 ± 2.1% | 99.24 ± 6.6% | 4216.81 ± 4.9% | 4.03 | 1.00 | 1.73 | 61.92 |
| class: two capitalized words, second text | 5359 | 641.96 ± 2.5% | 644.39 ± 7.1% | 46.35 ± 9.6% | 596.74 ± 5.8% | 53.14 ± 20.8% | 18.76 ± 6.4% | 96.59 ± 7.4% | 644.70 ± 7.0% | 1.00 | 1.00 | 1.08 | 12.08 |
| other: a word between two words | 6104 | 1155.94 ± 2.8% | 736.31 ± 3.2% | 46.16 ± 6.9% | 1011.34 ± 3.8% | 169.22 ± 11.1% | 10.66 ± 14.8% | 118.21 ± 47.3% | 1175.03 ± 3.8% | 1.57 | 0.98 | 1.14 | 6.83 |
| other: a number before a unit, second text | 1481 | 13319.53 ± 1.1% | 1602.56 ± 7.9% | 52.67 ± 3.7% | 11138.96 ± 1.4% | 62.38 ± 9.3% | 19.68 ± 1.0% | 108.37 ± 3.2% | 13296.58 ± 3.3% | 8.31 | 1.00 | 1.20 | 213.53 |
| other: a heading's start tag | 110 | 31538.67 ± 1.0% | 916.72 ± 0.9% | 53.07 ± 3.8% | 3450.37 ± 1.6% | 2650.26 ± 3.8% | 14.39 ± 0.5% | 163.82 ± 0.9% | 31381.51 ± 4.6% | 34.40 | 1.01 | 9.14 | 11.90 |
| other: a whole word | 217 | 40016.64 ± 7.5% | 714.61 ± 5.3% | 51.59 ± 8.9% | 37194.13 ± 3.6% | 75.52 ± 3.4% | 14.17 ± 2.7% | 84.95 ± 3.4% | 40519.38 ± 4.5% | 56.00 | 0.99 | 1.08 | 529.91 |
| other: a line's first word, second text | 3716 | 4111.76 ± 5.3% | 714.80 ± 3.2% | 55.60 ± 6.9% | 3528.37 ± 4.0% | 100.46 ± 5.3% | refused | refused | 4137.33 ± 2.1% | 5.75 | 0.99 | 1.17 | 40.93 |
| other: fourteen octets before an x | 87 | 50267.45 ± 4.4% | 369.16 ± 1.4% | 14.07 ± 1.4% | 5032.36 ± 1.4% | 14.55 ± 4.9% | differs | 25.52 ± 4.3% | 49809.16 ± 4.3% | 136.17 | 1.01 | 9.99 | 3454.55 |
| other: a Greek word | 21815 | 733.26 ± 3.4% | 560.23 ± 3.1% | 68.36 ± 15.9% | 383.50 ± 27.2% | 61.62 ± 58.6% | differs | refused | 732.37 ± 1.2% | 1.31 | 1.00 | 1.91 | 11.90 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 39.42 ± 3.2% | 39.11 ± 2.7% | 1.71 ± 1.7% | 25.02 ± 1.8% | 3.74 ± 6.3% | differs | 5.69 ± 7.7% | 39.66 ± 3.6% | 1.01 | 0.99 | 1.58 | 10.54 |
| a UUID | 32895 | 35.23 ± 3.2% | 35.43 ± 3.2% | 1.33 ± 6.9% | 18.78 ± 5.7% | 3.62 ± 4.7% | 0.76 ± 7.3% | 4.79 ± 2.7% | 34.97 ± 5.3% | 0.99 | 1.01 | 1.88 | 9.73 |
| an IPv4 address | 33176 | 48.61 ± 1.8% | 48.43 ± 26.6% | 3.61 ± 9.9% | 36.53 ± 5.1% | 9.31 ± 4.5% | differs | 6.10 ± 6.8% | 49.62 ± 4.2% | 1.00 | 0.98 | 1.33 | 5.22 |
| a date and time | 32954 | 48.90 ± 2.3% | 48.25 ± 3.5% | 2.77 ± 3.1% | 27.06 ± 3.2% | 11.01 ± 30.0% | 1.34 ± 2.8% | 12.17 ± 7.5% | 49.15 ± 1.8% | 1.01 | 1.00 | 1.81 | 4.44 |
| a field path | 32606 | 41.35 ± 4.7% | 42.76 ± 4.2% | 1.95 ± 3.8% | 28.25 ± 4.0% | 4.71 ± 7.0% | differs | 4.29 ± 5.0% | 41.89 ± 5.5% | 0.97 | 0.99 | 1.46 | 8.78 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 15.39 ± 15.6% | 16.37 ± 3.4% | 15.86 ± 4.4% | 18.25 ± 4.5% | 7.80 ± 4.2% | 1.12 ± 4.7% | none | 16.70 ± 4.7% | 0.94 | 0.92 | 0.84 | 1.97 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 437.76 ± 4.0% | 439.30 ± 1.1% | 515.87 ± 1.8% | 139.77 ± 4.6% | 340.03 ± 17.3% | 930.45 ± 14.7% | 6063.79 ± 2.7% | 439.63 ± 3.4% | 1.00 | 1.00 | 3.13 | 1.29 |
| a UUID | 62 | 288.90 ± 13.2% | 289.00 ± 3.8% | 322.38 ± 5.0% | 76.20 ± 6.4% | 166.75 ± 7.0% | 337.03 ± 3.9% | 7353.25 ± 4.6% | 295.16 ± 2.2% | 1.00 | 0.98 | 3.79 | 1.73 |
| an IPv4 address | 29 | 733.94 ± 2.0% | 729.32 ± 2.5% | 968.34 ± 3.3% | 126.44 ± 4.2% | 213.36 ± 4.6% | 620.11 ± 5.9% | 13091.20 ± 4.9% | 705.48 ± 4.7% | 1.01 | 1.04 | 5.80 | 3.44 |
| a date and time | 56 | 539.30 ± 6.0% | 541.64 ± 1.8% | 657.06 ± 1.5% | 118.89 ± 0.8% | 234.09 ± 9.3% | 610.66 ± 2.7% | 7676.78 ± 3.8% | 543.94 ± 2.8% | 1.00 | 0.99 | 4.54 | 2.30 |
| a field path | 39 | 459.08 ± 5.2% | 467.18 ± 5.9% | 553.96 ± 42.6% | 122.41 ± 14.1% | 313.09 ± 32.2% | 953.36 ± 5.1% | 7661.78 ± 18.3% | 466.39 ± 5.4% | 0.98 | 0.98 | 3.75 | 1.47 |
| literal: a word | 7 | 1154.08 ± 5.7% | 1258.24 ± 5.3% | 1989.55 ± 4.9% | 843.32 ± 4.1% | 1032.04 ± 7.0% | 1885.53 ± 4.8% | 48877.69 ± 6.9% | 1154.66 ± 5.1% | 0.92 | 1.00 | 1.37 | 1.12 |
| literal: a word that is not there | 8 | 1092.75 ± 3.6% | 1214.64 ± 1.3% | 1870.18 ± 1.8% | 800.13 ± 2.3% | 1018.95 ± 31.0% | 1804.79 ± 5.6% | 48888.59 ± 4.9% | 1099.65 ± 4.3% | 0.90 | 0.99 | 1.37 | 1.07 |
| literal: one of four words | 26 | 429.65 ± 3.8% | 654.18 ± 1.8% | 825.71 ± 2.5% | 69.29 ± 1.9% | 405.66 ± 3.7% | 708.93 ± 4.6% | 25233.63 ± 7.1% | 436.60 ± 4.3% | 0.66 | 0.98 | 6.20 | 1.06 |
| literal: a word in any case | 11 | 779.29 ± 1.2% | 837.93 ± 1.7% | 1137.38 ± 2.0% | 23.85 ± 5.1% | 1125.99 ± 3.5% | refused | 38721.07 ± 0.8% | 784.33 ± 1.4% | 0.93 | 0.99 | 32.68 | 0.69 |
| literal: an href attribute | 12 | 590.50 ± 3.9% | 624.47 ± 1.9% | 780.20 ± 4.5% | 63.87 ± 4.8% | 779.46 ± 32.1% | 1599.64 ± 8.0% | 36566.61 ± 5.8% | 593.99 ± 5.3% | 0.95 | 0.99 | 9.25 | 0.76 |
| literal: a word, second text | 10 | 1012.86 ± 6.1% | 1132.25 ± 0.8% | 1682.47 ± 2.3% | 727.24 ± 1.6% | 893.49 ± 17.0% | 1642.39 ± 5.6% | 47508.75 ± 4.5% | 1008.04 ± 3.1% | 0.89 | 1.00 | 1.39 | 1.13 |
| class: two capitalized words | 23 | 847.95 ± 7.8% | 909.08 ± 9.2% | 1235.50 ± 1.7% | 162.82 ± 0.8% | 827.08 ± 15.2% | 1553.73 ± 0.7% | 10018.86 ± 2.0% | 845.08 ± 2.6% | 0.93 | 1.00 | 5.21 | 1.03 |
| class: a word that ends in ing | 9 | 1032.47 ± 4.3% | 1195.01 ± 4.9% | 1870.05 ± 1.1% | 209.41 ± 0.6% | 1154.24 ± 17.7% | 2332.06 ± 6.2% | 25769.77 ± 4.2% | 1043.59 ± 2.1% | 0.86 | 0.99 | 4.93 | 0.89 |
| class: a word in capitals | 16 | 978.97 ± 2.0% | 1068.91 ± 1.9% | 1579.39 ± 0.7% | 212.45 ± 10.0% | 1123.04 ± 22.2% | 2164.56 ± 2.1% | 12975.02 ± 0.8% | 984.88 ± 7.5% | 0.92 | 0.99 | 4.61 | 0.87 |
| class: a number | 6 | 1235.70 ± 1.9% | 1354.56 ± 5.8% | 2255.74 ± 1.8% | 61.39 ± 5.9% | 2228.97 ± 6.7% | 3957.25 ± 4.8% | 37312.05 ± 2.2% | 1239.49 ± 7.5% | 0.91 | 1.00 | 20.13 | 0.55 |
| class: two capitalized words, second text | 23 | 839.01 ± 4.0% | 903.45 ± 2.3% | 1214.82 ± 39.8% | 162.41 ± 9.2% | 835.68 ± 3.6% | 1521.12 ± 4.9% | 9941.68 ± 4.4% | 844.77 ± 6.4% | 0.93 | 0.99 | 5.17 | 1.00 |
| other: a word between two words | 13 | 973.75 ± 5.1% | 1035.41 ± 2.7% | 1490.13 ± 1.2% | 218.86 ± 7.7% | 774.74 ± 22.6% | 1640.17 ± 2.1% | 24507.38 ± 2.5% | 977.60 ± 1.2% | 0.94 | 1.00 | 4.45 | 1.26 |
| other: a number before a unit, second text | 15 | 760.65 ± 2.0% | 884.32 ± 4.8% | 1226.76 ± 7.0% | 57.72 ± 7.2% | 1002.68 ± 4.1% | 1863.71 ± 4.5% | 24971.67 ± 1.6% | 754.83 ± 4.3% | 0.86 | 1.01 | 13.18 | 0.76 |
| other: a heading's start tag | 13 | 616.42 ± 4.7% | 643.44 ± 5.3% | 803.82 ± 3.6% | 60.29 ± 4.4% | 962.59 ± 1.5% | 1820.43 ± 2.0% | 30954.12 ± 1.6% | 619.32 ± 2.5% | 0.96 | 1.00 | 10.22 | 0.64 |
| other: a whole word | 11 | 1023.13 ± 2.6% | 1114.69 ± 2.2% | 1649.52 ± 2.4% | 194.38 ± 5.0% | 924.90 ± 6.5% | 1693.78 ± 3.2% | 44324.04 ± 27.3% | 1036.90 ± 1.5% | 0.92 | 0.99 | 5.26 | 1.11 |
| other: a line's first word, second text | 17 | 922.25 ± 12.2% | 1052.98 ± 4.0% | 1575.43 ± 14.0% | 198.39 ± 4.9% | 1082.45 ± 5.1% | refused | refused | 942.77 ± 11.3% | 0.88 | 0.98 | 4.65 | 0.85 |
| other: fourteen octets before an x | 16 | 172.11 ± 1.3% | 243.38 ± 5.5% | 272.08 ± 4.2% | 23.21 ± 0.7% | 625.43 ± 22.0% | 813.50 ± 2.6% | 22154.73 ± 0.5% | 173.46 ± 2.3% | 0.71 | 0.99 | 7.41 | 0.28 |
| other: a Greek word | 8 | 866.87 ± 5.2% | 1139.60 ± 3.6% | 1779.66 ± 4.9% | 77.74 ± 0.3% | 2204.03 ± 19.4% | 3752.13 ± 4.2% | refused | 836.07 ± 12.0% | 0.76 | 1.04 | 11.15 | 0.39 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 72966.76 ± 4.8% | not timed | not timed | 46549.85 ± 49.7% | 3559.02 ± 22.5% | not timed | not timed | 73122.24 ± 10.9% | | 1.00 | 1.57 | 20.50 |
| 01-literal/sherlock-casei-en | 522 | 67838.03 ± 3.6% | not timed | not timed | 11585.82 ± 4.5% | 50.32 ± 52.5% | not timed | not timed | 67680.29 ± 8.6% | | 1.00 | 5.86 | 1348.02 |
| 01-literal/sherlock-ru | 724 | 65302.40 ± 31.8% | not timed | not timed | 45866.26 ± 14.3% | 2367.82 ± 7.0% | not timed | not timed | 68551.52 ± 7.0% | | 0.95 | 1.42 | 27.58 |
| 01-literal/sherlock-casei-ru | 746 | 15587.32 ± 1.8% | not timed | not timed | 9706.32 ± 1.1% | 58.95 ± 2.4% | not timed | not timed | 15425.26 ± 0.9% | | 1.01 | 1.61 | 264.43 |
| 01-literal/sherlock-zh | 30 | 81356.62 ± 6.4% | not timed | not timed | 61332.49 ± 5.3% | 2130.77 ± 6.6% | not timed | not timed | 82652.55 ± 4.5% | | 0.98 | 1.33 | 38.18 |
| 02-literal-alternate/sherlock-en | 714 | 17545.14 ± 2.4% | not timed | not timed | 14048.12 ± 0.1% | 29.90 ± 3.6% | not timed | not timed | 17258.88 ± 2.2% | | 1.02 | 1.25 | 586.71 |
| 02-literal-alternate/sherlock-casei-en | 725 | 3139.13 ± 7.8% | not timed | not timed | 3063.71 ± 1.2% | 18.79 ± 5.0% | not timed | not timed | 3077.74 ± 5.2% | | 1.02 | 1.02 | 167.05 |
| 02-literal-alternate/sherlock-ru | 899 | 13119.83 ± 0.8% | not timed | not timed | 7541.38 ± 7.2% | 39.00 ± 8.0% | not timed | not timed | 13076.53 ± 1.8% | | 1.00 | 1.74 | 336.40 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2836.60 ± 6.9% | not timed | not timed | 1481.81 ± 1.3% | 16.38 ± 6.3% | not timed | not timed | 2811.91 ± 2.4% | | 1.01 | 1.91 | 173.16 |
| 02-literal-alternate/sherlock-zh | 207 | 24757.91 ± 4.7% | not timed | not timed | 16419.08 ± 2.2% | 55.72 ± 19.4% | not timed | not timed | 24620.71 ± 1.3% | | 1.01 | 1.51 | 444.35 |
| 03-date/ascii | 111817 | 187.53 ± 0.5% | not timed | not timed | 129.94 ± 3.8% | 0.31 ± 7.8% | not timed | not timed | 185.88 ± 4.6% | | 1.01 | 1.44 | 605.53 |
| 04-ruff-noqa/real | 84 | 715.70 ± 1.6% | not timed | not timed | 712.83 ± 3.0% | 31.65 ± 4.9% | not timed | not timed | 710.12 ± 7.4% | | 1.01 | 1.00 | 22.62 |
| 04-ruff-noqa/tweaked | 44 | 1279.22 ± 4.6% | not timed | not timed | 719.06 ± 0.9% | 496.66 ± 5.5% | not timed | not timed | 1244.30 ± 6.3% | | 1.03 | 1.78 | 2.58 |
| 05-lexer-veryl/single | 124800 | 7.90 ± 8.0% | not timed | not timed | 8.35 ± 4.2% | 0.36 ± 16.8% | not timed | not timed | 7.95 ± 2.4% | | 0.99 | 0.95 | 22.21 |
| 06-cloud-flare-redos/original | 107 | 577.76 ± 12.6% | not timed | not timed | 294.07 ± 80.9% | 39.26 ± 9.0% | not timed | not timed | 608.68 ± 4.0% | | 0.95 | 1.96 | 14.72 |
| 06-cloud-flare-redos/simplified-short | 102 | 601.36 ± 1.3% | not timed | not timed | 312.54 ± 1.8% | 43.36 ± 5.3% | not timed | not timed | 600.49 ± 4.5% | | 1.00 | 1.92 | 13.87 |
| 06-cloud-flare-redos/simplified-long | 10000 | 719.89 ± 1.4% | not timed | not timed | 335.73 ± 7.2% | 46.17 ± 4.2% | not timed | not timed | 719.98 ± 7.1% | | 1.00 | 2.14 | 15.59 |
| 07-unicode-character-data/parse-line | 558784 | 353.46 ± 6.0% | not timed | not timed | 278.75 ± 1.3% | 69.02 ± 2.0% | not timed | not timed | 359.63 ± 5.7% | | 0.98 | 1.27 | 5.12 |
| 08-words/all-english | 56691 | 171.39 ± 4.2% | not timed | not timed | 112.38 ± 5.6% | 19.99 ± 10.9% | not timed | not timed | 168.93 ± 3.1% | | 1.01 | 1.53 | 8.57 |
| 08-words/long-english | 839 | 753.77 ± 5.6% | not timed | not timed | 724.46 ± 6.4% | 51.05 ± 35.5% | not timed | not timed | 759.78 ± 5.4% | | 0.99 | 1.04 | 14.76 |
| 09-aws-keys/full | 0 | 1395.58 ± 6.7% | not timed | not timed | 732.81 ± 1.4% | 100.68 ± 3.1% | not timed | not timed | 1397.98 ± 1.7% | | 1.00 | 1.90 | 13.86 |
| 09-aws-keys/quick | 0 | 1583.33 ± 7.1% | not timed | not timed | 1289.98 ± 1.2% | 572.58 ± 5.9% | not timed | not timed | 1583.36 ± 1.1% | | 1.00 | 1.23 | 2.77 |
| 10-bounded-repeat/letters-en | 1833 | 863.99 ± 3.8% | not timed | not timed | 734.99 ± 1.7% | 30.86 ± 1.0% | not timed | not timed | 864.14 ± 0.5% | | 1.00 | 1.18 | 28.00 |
| 10-bounded-repeat/letters-ru | 3475 | 723.91 ± 4.1% | not timed | not timed | 668.44 ± 1.7% | 31.56 ± 13.9% | not timed | not timed | 726.41 ± 4.5% | | 1.00 | 1.08 | 22.94 |
| 10-bounded-repeat/context | 53 | 147.33 ± 6.9% | not timed | not timed | 95.17 ± 1.2% | 30.82 ± 5.0% | not timed | not timed | 147.21 ± 7.8% | | 1.00 | 1.55 | 4.78 |
| 10-bounded-repeat/capitals | 11 | 791.35 ± 7.4% | not timed | not timed | 747.86 ± 1.9% | 53.74 ± 5.8% | not timed | not timed | 789.91 ± 9.6% | | 1.00 | 1.06 | 14.72 |
| 11-unstructured-to-json/extract | 600 | 115.08 ± 6.2% | not timed | not timed | 109.26 ± 2.0% | 77.90 ± 35.5% | not timed | not timed | 115.84 ± 6.2% | | 0.99 | 1.05 | 1.48 |
| 12-dictionary/single | 1 | 674.27 ± 0.9% | not timed | not timed | 646.88 ± 1.8% | 0.67 ± 2.0% | not timed | not timed | 673.73 ± 0.9% | | 1.00 | 1.04 | 1008.74 |
| 14-quadratic/1x | 100 | 43.15 ± 2.3% | not timed | not timed | 17.70 ± 0.3% | 1.49 ± 1.4% | not timed | not timed | 43.61 ± 0.4% | | 0.99 | 2.44 | 29.05 |
| 14-quadratic/2x | 200 | 38.51 ± 26.3% | not timed | not timed | 7.56 ± 8.9% | 0.81 ± 34.1% | not timed | not timed | 38.61 ± 5.3% | | 1.00 | 5.09 | 47.50 |
| 14-quadratic/10x | 1000 | 22.86 ± 30.3% | not timed | not timed | 1.52 ± 2.4% | 0.18 ± 0.8% | not timed | not timed | 22.84 ± 33.9% | | 1.00 | 15.07 | 126.59 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.84 ± 1.9% | not timed | not timed | 0.56 ± 1.8% | 0.88 ± 3.8% | not timed | not timed | 1.83 ± 6.3% | | 1.00 | 3.29 | 2.09 |
| 04-ruff-noqa/compile-real | 1 | 211.00 ± 6.2% | not timed | not timed | 21.99 ± 1.0% | 233.52 ± 2.5% | not timed | not timed | 209.25 ± 2.3% | | 1.01 | 9.59 | 0.90 |
| 05-lexer-veryl/compile-single | 1 | 23.08 ± 5.3% | not timed | not timed | 4.06 ± 4.4% | 11.17 ± 5.0% | not timed | not timed | 23.07 ± 4.9% | | 1.00 | 5.68 | 2.07 |
| 07-unicode-character-data/compile | 1 | 201.47 ± 1.1% | not timed | not timed | 41.20 ± 3.4% | 62.03 ± 3.0% | not timed | not timed | 201.85 ± 1.5% | | 1.00 | 4.89 | 3.25 |
| 09-aws-keys/compile-full | 1 | 78.84 ± 2.0% | not timed | not timed | 13.09 ± 1.8% | 38.72 ± 2.6% | not timed | not timed | 79.15 ± 2.5% | | 1.00 | 6.02 | 2.04 |
| 09-aws-keys/compile-quick | 1 | 306.84 ± 6.8% | not timed | not timed | 78.96 ± 9.4% | 225.41 ± 15.7% | not timed | not timed | 306.17 ± 4.7% | | 1.00 | 3.89 | 1.36 |
| 10-bounded-repeat/compile-context | 1 | 89.98 ± 13.0% | not timed | not timed | 18.02 ± 9.8% | 27.19 ± 2.5% | not timed | not timed | 89.26 ± 5.2% | | 1.01 | 4.99 | 3.31 |
| 10-bounded-repeat/compile-capitals | 1 | 129.94 ± 1.1% | not timed | not timed | 12.97 ± 0.4% | 39.36 ± 2.5% | not timed | not timed | 129.07 ± 2.3% | | 1.01 | 10.02 | 3.30 |
| 11-unstructured-to-json/compile | 1 | 312.83 ± 13.2% | not timed | not timed | 65.88 ± 2.5% | 116.97 ± 2.3% | not timed | not timed | 314.96 ± 0.9% | | 0.99 | 4.75 | 2.67 |
| 12-dictionary/compile-single | 1 | 0.46 ± 9.0% | not timed | not timed | 0.10 ± 3.7% | 0.14 ± 16.6% | not timed | not timed | 0.46 ± 3.6% | | 0.98 | 4.62 | 3.16 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 10.74 ± 5.9% | not timed | not timed | 10.58 ± 2.1% | 0.79 ± 43.3% | not timed | not timed | 11.00 ± 8.0% | | 0.98 | 1.02 | 13.62 |
| dictionary/search/english-10 | 690 | 505.67 ± 13.3% | not timed | not timed | 237.20 ± 3.9% | 0.01 ± 3.2% | not timed | not timed | 504.60 ± 7.9% | | 1.00 | 2.13 | 49112.93 |
| dictionary/search/english-15 | 15 | 672.66 ± 1.3% | not timed | not timed | 642.29 ± 3.0% | 0.63 ± 12.9% | not timed | not timed | 671.38 ± 3.8% | | 1.00 | 1.05 | 1072.91 |
| folly/awyer-inn-busted | 1 | 37752.59 ± 6.2% | not timed | not timed | 171.15 ± 0.9% | 74.25 ± 1.7% | not timed | not timed | 38053.36 ± 1.0% | | 0.99 | 220.58 | 508.47 |
| folly/literal-never-match-rare | 0 | 88310.15 ± 5.2% | not timed | not timed | 70054.35 ± 0.8% | 93596.70 ± 2.6% | not timed | not timed | 88169.35 ± 8.5% | | 1.00 | 1.26 | 0.94 |
| folly/literal-never-match-frequent | 0 | 72848.61 ± 8.1% | not timed | not timed | 67869.52 ± 5.0% | 3111.57 ± 3.7% | not timed | not timed | 73022.15 ± 5.4% | | 1.00 | 1.07 | 23.41 |
| folly/literal-never-match-tricksy | 1 | 41965.44 ± 0.5% | not timed | not timed | 8866.51 ± 3.6% | 3878.57 ± 4.6% | not timed | not timed | 42338.16 ± 10.7% | | 0.99 | 4.73 | 10.82 |
| grep/every-line | 239963 | 1794.28 ± 8.6% | not timed | not timed | 1329.95 ± 1.2% | 549.71 ± 5.8% | not timed | not timed | 1869.24 ± 7.2% | | 0.96 | 1.35 | 3.26 |
| grep/long-words-ascii | 5073 | 754.66 ± 1.3% | not timed | not timed | 622.29 ± 4.6% | 67.32 ± 6.8% | not timed | not timed | 748.93 ± 6.8% | | 1.01 | 1.21 | 11.21 |
| imported/leipzig/twain | 811 | 79144.21 ± 2.8% | not timed | not timed | 61323.18 ± 3.2% | 15439.86 ± 1.7% | not timed | not timed | 78828.61 ± 7.0% | | 1.00 | 1.29 | 5.13 |
| imported/leipzig/twain-insensitive | 965 | 23026.03 ± 4.7% | not timed | not timed | 17884.66 ± 0.2% | 66.26 ± 4.7% | not timed | not timed | 23357.38 ± 2.7% | | 0.99 | 1.29 | 347.49 |
| imported/leipzig/shing | 1540 | 44102.88 ± 1.2% | not timed | not timed | 29176.24 ± 8.8% | 54.62 ± 5.6% | not timed | not timed | 44403.82 ± 2.3% | | 0.99 | 1.51 | 807.46 |
| imported/leipzig/huck-saw | 262 | 35589.72 ± 2.7% | not timed | not timed | 24749.65 ± 1.6% | 54.60 ± 5.0% | not timed | not timed | 35496.36 ± 4.5% | | 1.00 | 1.44 | 651.80 |
| imported/leipzig/word-ending-nn | 262 | 747.67 ± 1.2% | not timed | not timed | 747.36 ± 0.2% | 41.63 ± 1.6% | not timed | not timed | 748.49 ± 0.8% | | 1.00 | 1.00 | 17.96 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 14910.59 ± 2.2% | not timed | not timed | 5720.49 ± 6.6% | 15.83 ± 1.4% | not timed | not timed | 14960.61 ± 2.7% | | 1.00 | 2.61 | 941.83 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 29050.79 ± 4.7% | not timed | not timed | 22801.67 ± 2.6% | 30.14 ± 10.3% | not timed | not timed | 28908.94 ± 10.1% | | 1.00 | 1.27 | 963.90 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 6845.17 ± 4.5% | not timed | not timed | 1186.43 ± 1.4% | 18.41 ± 2.9% | not timed | not timed | 6845.76 ± 0.8% | | 1.00 | 5.77 | 371.90 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 24813.97 ± 1.1% | not timed | not timed | 746.94 ± 2.0% | 18.97 ± 3.8% | not timed | not timed | 24939.84 ± 0.6% | | 0.99 | 33.22 | 1307.95 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 23190.80 ± 1.1% | not timed | not timed | 747.94 ± 0.6% | 16.78 ± 4.3% | not timed | not timed | 23195.26 ± 0.9% | | 1.00 | 31.01 | 1381.95 |
| imported/leipzig/tom-river | 2 | 17334.35 ± 1.2% | not timed | not timed | 18002.59 ± 2.2% | 54.49 ± 6.4% | not timed | not timed | 17302.44 ± 1.2% | | 1.00 | 0.96 | 318.10 |
| imported/leipzig/ing | 78424 | 731.17 ± 2.9% | not timed | not timed | 692.66 ± 0.6% | 45.00 ± 14.4% | not timed | not timed | 733.05 ± 0.9% | | 1.00 | 1.06 | 16.25 |
| imported/leipzig/ing-whitespace | 55248 | 2457.43 ± 0.8% | not timed | not timed | 2919.44 ± 2.7% | 33.23 ± 3.1% | not timed | not timed | 2453.94 ± 4.7% | | 1.00 | 0.84 | 73.94 |
| imported/leipzig/awyer-inn | 209 | 13407.43 ± 3.3% | not timed | not timed | 18308.64 ± 0.9% | 35.59 ± 2.2% | not timed | not timed | 13425.00 ± 6.1% | | 1.00 | 0.73 | 376.68 |
| imported/leipzig/quotes-bounded | 8886 | 2974.96 ± 2.5% | not timed | not timed | 4090.53 ± 0.6% | 59.45 ± 11.8% | not timed | not timed | 2979.05 ± 3.8% | | 1.00 | 0.73 | 50.04 |
| imported/leipzig/non-ascii-alternate | 2 | 66014.08 ± 7.3% | not timed | not timed | 25618.36 ± 2.6% | 84.92 ± 15.7% | not timed | not timed | 65045.22 ± 3.6% | | 1.01 | 2.58 | 777.41 |
| imported/leipzig/math-symbols | 69 | 4471.97 ± 0.3% | not timed | not timed | 748.89 ± 1.6% | 57.74 ± 2.3% | not timed | not timed | 4475.51 ± 2.7% | | 1.00 | 5.97 | 77.45 |
| imported/leipzig/bounded-strings-ending-z | 0 | 742.27 ± 2.1% | not timed | not timed | 749.01 ± 0.5% | 39.17 ± 2.5% | not timed | not timed | 747.10 ± 0.9% | | 0.99 | 0.99 | 18.95 |
| imported/lh3lh3-reb/uri | 17549 | 1362.37 ± 0.2% | not timed | not timed | 1567.95 ± 5.6% | 41.67 ± 3.4% | not timed | not timed | 1352.83 ± 20.3% | | 1.01 | 0.87 | 32.69 |
| imported/lh3lh3-reb/email | 15057 | 2073.30 ± 0.8% | not timed | not timed | 1530.86 ± 1.0% | 44.33 ± 3.1% | not timed | not timed | 2052.66 ± 65.1% | | 1.01 | 1.35 | 46.77 |
| imported/lh3lh3-reb/date | 668 | 1603.31 ± 3.8% | not timed | not timed | 1336.60 ± 2.6% | 74.16 ± 6.7% | not timed | not timed | 1605.99 ± 4.3% | | 1.00 | 1.20 | 21.62 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 976.00 ± 2.5% | not timed | not timed | 558.59 ± 4.1% | 22.99 ± 4.3% | not timed | not timed | 978.30 ± 1.7% | | 1.00 | 1.75 | 42.46 |
| imported/mariomka/email | 92 | 51929.01 ± 2.1% | not timed | not timed | 76085.58 ± 11.8% | 51.85 ± 7.1% | not timed | not timed | 52052.32 ± 2.8% | | 1.00 | 0.68 | 1001.46 |
| imported/mariomka/uri | 5301 | 8847.33 ± 5.2% | not timed | not timed | 9741.51 ± 2.7% | 52.40 ± 2.0% | not timed | not timed | 8790.29 ± 6.8% | | 1.01 | 0.91 | 168.84 |
| imported/mariomka/ip | 5 | 3067.89 ± 5.1% | not timed | not timed | 2984.04 ± 2.8% | 34.15 ± 2.4% | not timed | not timed | 3052.29 ± 4.3% | | 1.01 | 1.03 | 89.83 |
| imported/rsc/no-exponential | 0 | 1154.88 ± 5.7% | not timed | not timed | 794.57 ± 5.2% | 36.89 ± 0.8% | not timed | not timed | 1174.46 ± 3.7% | | 0.98 | 1.45 | 31.31 |
| imported/rsc/literal | 1 | 4167.10 ± 2.4% | not timed | not timed | 3165.54 ± 1.9% | 348.50 ± 13.3% | not timed | not timed | 4224.00 ± 8.8% | | 0.99 | 1.32 | 11.96 |
| imported/rsc/not-literal | 2 | 1653.19 ± 5.1% | not timed | not timed | 1407.94 ± 1.9% | 79.29 ± 5.5% | not timed | not timed | 1675.75 ± 6.2% | | 0.99 | 1.17 | 20.85 |
| imported/rsc/match-class | 1 | 3261.95 ± 7.9% | not timed | not timed | 3222.06 ± 1.7% | 102.41 ± 1.7% | not timed | not timed | 3267.50 ± 0.5% | | 1.00 | 1.01 | 31.85 |
| imported/rsc/match-class-in-range | 1 | 3268.30 ± 8.4% | not timed | not timed | 4961.27 ± 22.2% | 103.11 ± 2.8% | not timed | not timed | 3276.29 ± 7.5% | | 1.00 | 0.66 | 31.70 |
| imported/rsc/match-class-unicode | 1 | 726.57 ± 2.6% | not timed | not timed | 687.23 ± 0.0% | 121.37 ± 29.5% | not timed | not timed | 722.41 ± 2.3% | | 1.01 | 1.06 | 5.99 |
| imported/rsc/anchored-literal-short-non-match | 0 | 2377.67 ± 2.0% | not timed | not timed | 1822.55 ± 2.1% | 474.16 ± 2.3% | not timed | not timed | 2373.16 ± 3.3% | | 1.00 | 1.30 | 5.01 |
| imported/rsc/anchored-literal-long-non-match | 0 | 35618.44 ± 2.5% | not timed | not timed | 27141.17 ± 1.6% | 7054.24 ± 2.5% | not timed | not timed | 35610.39 ± 2.6% | | 1.00 | 1.31 | 5.05 |
| imported/rsc/anchored-literal-short-match | 4 | 1222.07 ± 4.3% | not timed | not timed | 987.12 ± 6.8% | 152.28 ± 13.4% | not timed | not timed | 1222.03 ± 4.1% | | 1.00 | 1.24 | 8.03 |
| imported/rsc/anchored-literal-long-match | 4 | 18029.05 ± 2.9% | not timed | not timed | 14729.44 ± 1.2% | 2298.52 ± 6.9% | not timed | not timed | 18312.71 ± 7.2% | | 0.98 | 1.22 | 7.84 |
| imported/rsc/one-pass-short | 17 | 838.85 ± 2.4% | not timed | not timed | 466.93 ± 3.0% | 51.23 ± 6.4% | not timed | not timed | 821.57 ± 3.1% | | 1.02 | 1.80 | 16.37 |
| imported/rsc/one-pass-short-not | 17 | 449.69 ± 7.0% | not timed | not timed | 499.36 ± 6.7% | 48.87 ± 14.7% | not timed | not timed | 480.30 ± 2.9% | | 0.94 | 0.90 | 9.20 |
| imported/rsc/one-pass-long-prefix | 26 | 786.56 ± 4.4% | not timed | not timed | 526.84 ± 2.6% | 180.46 ± 14.1% | not timed | not timed | 717.71 ± 17.6% | | 1.10 | 1.49 | 4.36 |
| imported/rsc/one-pass-long-prefix-not | 26 | 741.98 ± 3.3% | not timed | not timed | 509.17 ± 1.0% | 111.34 ± 13.7% | not timed | not timed | 717.75 ± 0.9% | | 1.03 | 1.46 | 6.66 |
| imported/rsc/long-needle1 | 31 | 91713.07 ± 2.1% | not timed | not timed | 69623.02 ± 3.2% | 6.16 ± 6.4% | not timed | not timed | 91289.37 ± 0.8% | | 1.00 | 1.32 | 14881.44 |
| imported/rsc/long-needle2 | 31 | 91196.89 ± 0.7% | not timed | not timed | 369.20 ± 0.9% | 5.94 ± 2.3% | not timed | not timed | 91126.33 ± 5.8% | | 1.00 | 247.01 | 15350.76 |
| imported/rsc/easy0-32 | 26 | 3093.76 ± 4.3% | not timed | not timed | 2917.23 ± 1.8% | 230.86 ± 8.0% | not timed | not timed | 3045.99 ± 4.1% | | 1.02 | 1.06 | 13.40 |
| imported/rsc/easy0-1k | 26 | 32529.31 ± 6.5% | not timed | not timed | 32149.45 ± 0.9% | 3594.97 ± 5.8% | not timed | not timed | 32529.40 ± 2.4% | | 1.00 | 1.01 | 9.05 |
| imported/rsc/easy0-32k | 26 | 85712.08 ± 2.2% | not timed | not timed | 67234.33 ± 1.2% | 40930.00 ± 30.6% | not timed | not timed | 85763.48 ± 1.5% | | 1.00 | 1.27 | 2.09 |
| imported/rsc/easy0-1mb | 26 | 99242.77 ± 0.5% | not timed | not timed | 69822.60 ± 4.5% | 103611.72 ± 1.2% | not timed | not timed | 99078.20 ± 2.7% | | 1.00 | 1.42 | 0.96 |
| imported/rsc/easy1-32 | 19 | 1323.86 ± 2.4% | not timed | not timed | 1382.60 ± 2.2% | 216.82 ± 33.8% | not timed | not timed | 1313.23 ± 7.3% | | 1.01 | 0.96 | 6.11 |
| imported/rsc/easy1-1k | 19 | 26785.23 ± 5.5% | not timed | not timed | 28176.81 ± 0.4% | 3873.08 ± 5.4% | not timed | not timed | 26835.35 ± 2.5% | | 1.00 | 0.95 | 6.92 |
| imported/rsc/easy1-32k | 19 | 816557.66 ± 5.1% | not timed | not timed | 815196.30 ± 5.4% | 43437.78 ± 48.7% | not timed | not timed | 823935.81 ± 18.9% | | 0.99 | 1.00 | 18.80 |
| imported/rsc/easy1-1mb | 19 | 27384303.96 ± 2.9% | not timed | not timed | 28393897.60 ± 0.2% | 104845.96 ± 1.4% | not timed | not timed | 27339796.98 ± 1.1% | | 1.00 | 0.96 | 261.19 |
| imported/rsc/medium-32 | 27 | 1200.98 ± 8.6% | not timed | not timed | 1181.87 ± 17.5% | 119.28 ± 10.5% | not timed | not timed | 1199.65 ± 2.2% | | 1.00 | 1.02 | 10.07 |
| imported/rsc/medium-1k | 27 | 21452.24 ± 1.6% | not timed | not timed | 21700.86 ± 1.3% | 118.33 ± 1.1% | not timed | not timed | 21325.79 ± 0.8% | | 1.01 | 0.99 | 181.29 |
| imported/rsc/medium-32k | 27 | 664994.96 ± 6.6% | not timed | not timed | 683832.31 ± 0.6% | 82.42 ± 8.7% | not timed | not timed | 665516.08 ± 2.9% | | 1.00 | 0.97 | 8068.49 |
| imported/rsc/medium-1mb | 27 | 21255267.34 ± 1.6% | not timed | not timed | 21937659.28 ± 1.4% | 82.90 ± 1.5% | not timed | not timed | 21366305.65 ± 1.9% | | 0.99 | 0.97 | 256411.68 |
| imported/rsc/hard-32 | 58 | 595.76 ± 6.2% | not timed | not timed | 549.30 ± 0.5% | 78.35 ± 5.0% | not timed | not timed | 595.43 ± 2.6% | | 1.00 | 1.08 | 7.60 |
| imported/rsc/hard-1k | 27 | 20646.85 ± 0.9% | not timed | not timed | 21470.47 ± 1.1% | 63.57 ± 4.1% | not timed | not timed | 20705.53 ± 1.9% | | 1.00 | 0.96 | 324.79 |
| imported/rsc/hard-32k | 27 | 643312.22 ± 4.9% | not timed | not timed | 673721.48 ± 3.5% | 50.97 ± 7.5% | not timed | not timed | 635481.86 ± 4.2% | | 1.01 | 0.95 | 12621.66 |
| imported/rsc/hard-1mb | 51 | 11274884.73 ± 13.1% | not timed | not timed | 10578705.11 ± 2.3% | 48.80 ± 1.7% | not timed | not timed | 11320736.73 ± 1.9% | | 1.00 | 1.07 | 231020.89 |
| imported/rsc/reallyhard0-32 | 58 | 383.85 ± 0.8% | not timed | not timed | 345.34 ± 1.2% | 75.36 ± 6.0% | not timed | not timed | 381.38 ± 4.2% | | 1.01 | 1.11 | 5.09 |
| imported/rsc/reallyhard0-1k | 27 | 733.97 ± 5.0% | not timed | not timed | 732.89 ± 4.5% | 62.34 ± 4.8% | not timed | not timed | 733.64 ± 4.5% | | 1.00 | 1.00 | 11.77 |
| imported/rsc/reallyhard0-32k | 27 | 744.38 ± 3.3% | not timed | not timed | 748.48 ± 4.2% | 51.01 ± 0.5% | not timed | not timed | 746.68 ± 0.4% | | 1.00 | 0.99 | 14.59 |
| imported/rsc/reallyhard0-1mb | 51 | 747.46 ± 0.3% | not timed | not timed | 749.43 ± 8.5% | 50.89 ± 33.6% | not timed | not timed | 747.93 ± 0.7% | | 1.00 | 1.00 | 14.69 |
| imported/rsc/reallyreallyhard0-32 | 47 | 469.89 ± 1.9% | not timed | not timed | 282.41 ± 0.2% | 96.74 ± 8.1% | not timed | not timed | 469.97 ± 3.6% | | 1.00 | 1.66 | 4.86 |
| imported/rsc/reallyreallyhard0-1k | 16 | 11624.62 ± 3.2% | not timed | not timed | 10849.87 ± 3.0% | 52.41 ± 6.8% | not timed | not timed | 11536.83 ± 2.3% | | 1.01 | 1.07 | 221.80 |
| imported/rsc/reallyreallyhard0-32k | 16 | 76648.49 ± 1.3% | not timed | not timed | 59798.70 ± 1.5% | 40.72 ± 4.4% | not timed | not timed | 76492.50 ± 0.7% | | 1.00 | 1.28 | 1882.33 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 90502.01 ± 1.0% | not timed | not timed | 70116.15 ± 2.0% | 41.68 ± 0.7% | not timed | not timed | 90723.37 ± 1.1% | | 1.00 | 1.29 | 2171.51 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 446.14 ± 3.2% | not timed | not timed | 290.86 ± 5.4% | 97.20 ± 5.7% | not timed | not timed | 446.63 ± 3.4% | | 1.00 | 1.53 | 4.59 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 9172.61 ± 7.2% | not timed | not timed | 11289.63 ± 13.8% | 52.69 ± 1.8% | not timed | not timed | 9152.00 ± 3.5% | | 1.00 | 0.81 | 174.08 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 73100.79 ± 3.3% | not timed | not timed | 60581.51 ± 2.1% | 42.03 ± 0.9% | not timed | not timed | 72014.28 ± 3.9% | | 1.02 | 1.21 | 1739.16 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 90723.21 ± 1.1% | not timed | not timed | 69803.02 ± 1.9% | 41.90 ± 1.1% | not timed | not timed | 90563.38 ± 3.7% | | 1.00 | 1.30 | 2165.24 |
| imported/sherlock/name-sherlock | 776 | 69138.17 ± 9.2% | not timed | not timed | 54361.33 ± 1.4% | 16597.30 ± 14.7% | not timed | not timed | 70134.01 ± 1.2% | | 0.99 | 1.27 | 4.17 |
| imported/sherlock/name-holmes | 2766 | 42375.02 ± 2.9% | not timed | not timed | 37436.90 ± 1.7% | 5359.41 ± 21.2% | not timed | not timed | 42928.76 ± 2.0% | | 0.99 | 1.13 | 7.91 |
| imported/sherlock/name-sherlock-holmes | 1365 | 69932.50 ± 5.3% | not timed | not timed | 54802.36 ± 3.2% | 13523.10 ± 2.9% | not timed | not timed | 68574.45 ± 3.4% | | 1.02 | 1.28 | 5.17 |
| imported/sherlock/name-sherlock-casei | 816 | 68638.82 ± 20.7% | not timed | not timed | 15216.97 ± 2.1% | 54.02 ± 5.5% | not timed | not timed | 68395.82 ± 2.0% | | 1.00 | 4.51 | 1270.72 |
| imported/sherlock/name-holmes-casei | 2802 | 34052.29 ± 3.1% | not timed | not timed | 9432.67 ± 1.3% | 66.78 ± 3.6% | not timed | not timed | 33999.66 ± 4.6% | | 1.00 | 3.61 | 509.94 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 55761.29 ± 1.4% | not timed | not timed | 14839.26 ± 0.4% | 54.36 ± 4.3% | not timed | not timed | 55960.72 ± 1.2% | | 1.00 | 3.76 | 1025.69 |
| imported/sherlock/name-whitespace | 1461 | 37471.39 ± 5.5% | not timed | not timed | 38298.12 ± 5.3% | 11871.36 ± 11.2% | not timed | not timed | 37898.36 ± 7.4% | | 0.99 | 0.98 | 3.16 |
| imported/sherlock/name-alt1 | 1142 | 42813.10 ± 3.5% | not timed | not timed | 45599.70 ± 3.3% | 6846.05 ± 18.0% | not timed | not timed | 42807.28 ± 3.6% | | 1.00 | 0.94 | 6.25 |
| imported/sherlock/name-alt2 | 3542 | 24344.86 ± 2.6% | not timed | not timed | 12698.33 ± 1.2% | 56.82 ± 1.2% | not timed | not timed | 24300.60 ± 0.6% | | 1.00 | 1.92 | 428.43 |
| imported/sherlock/name-alt3 | 4507 | 15615.99 ± 1.5% | not timed | not timed | 11757.05 ± 0.4% | 17.67 ± 6.4% | not timed | not timed | 15572.80 ± 1.9% | | 1.00 | 1.33 | 883.83 |
| imported/sherlock/name-alt3-casei | 4593 | 2568.16 ± 5.6% | not timed | not timed | 1692.16 ± 4.0% | 11.23 ± 7.7% | not timed | not timed | 2585.06 ± 10.1% | | 0.99 | 1.52 | 228.71 |
| imported/sherlock/name-alt4 | 3686 | 12776.29 ± 3.5% | not timed | not timed | 9529.48 ± 4.5% | 55.96 ± 4.4% | not timed | not timed | 13040.17 ± 5.3% | | 0.98 | 1.34 | 228.31 |
| imported/sherlock/name-alt4-casei | 4254 | 7312.17 ± 14.9% | not timed | not timed | 5384.30 ± 2.5% | 33.51 ± 32.7% | not timed | not timed | 7259.45 ± 6.5% | | 1.01 | 1.36 | 218.22 |
| imported/sherlock/name-alt5 | 4028 | 20003.00 ± 6.5% | not timed | not timed | 12309.56 ± 2.2% | 40.28 ± 1.5% | not timed | not timed | 20039.69 ± 1.1% | | 1.00 | 1.62 | 496.65 |
| imported/sherlock/name-alt5-casei | 4104 | 9692.65 ± 0.8% | not timed | not timed | 3954.33 ± 1.4% | 24.00 ± 1.0% | not timed | not timed | 9696.98 ± 7.3% | | 1.00 | 2.45 | 403.85 |
| imported/sherlock/no-match-uncommon | 0 | 93059.61 ± 0.4% | not timed | not timed | 90282.55 ± 2.8% | 80849.61 ± 1.2% | not timed | not timed | 92956.82 ± 0.4% | | 1.00 | 1.03 | 1.15 |
| imported/sherlock/no-match-common | 0 | 91255.13 ± 3.9% | not timed | not timed | 90921.32 ± 7.5% | 2478.12 ± 1.2% | not timed | not timed | 91406.73 ± 11.2% | | 1.00 | 1.00 | 36.82 |
| imported/sherlock/no-match-really-common | 0 | 74916.15 ± 7.3% | not timed | not timed | 67490.55 ± 5.1% | 2463.32 ± 1.2% | not timed | not timed | 74641.47 ± 1.5% | | 1.00 | 1.11 | 30.41 |
| imported/sherlock/the-lower | 21654 | 4155.27 ± 4.5% | not timed | not timed | 3970.10 ± 4.0% | 387.03 ± 7.9% | not timed | not timed | 4148.47 ± 6.8% | | 1.00 | 1.05 | 10.74 |
| imported/sherlock/the-upper | 2223 | 31332.46 ± 5.4% | not timed | not timed | 35243.37 ± 2.8% | 4554.39 ± 9.6% | not timed | not timed | 32668.54 ± 10.3% | | 0.96 | 0.89 | 6.88 |
| imported/sherlock/the-casei | 23961 | 3720.22 ± 3.4% | not timed | not timed | 1747.70 ± 35.4% | 61.73 ± 15.8% | not timed | not timed | 3681.52 ± 8.5% | | 1.01 | 2.13 | 60.26 |
| imported/sherlock/everything-greedy | 581881 | 393.39 ± 4.4% | not timed | not timed | 232.58 ± 0.9% | 44.45 ± 20.8% | not timed | not timed | 391.08 ± 0.8% | | 1.01 | 1.69 | 8.85 |
| imported/sherlock/everything-greedy-nl | 594933 | 630.11 ± 0.4% | not timed | not timed | 308.10 ± 1.3% | 55.70 ± 0.7% | not timed | not timed | 631.01 ± 0.3% | | 1.00 | 2.05 | 11.31 |
| imported/sherlock/letters | 447175 | 89.28 ± 50.8% | not timed | not timed | 47.05 ± 2.1% | 9.84 ± 37.0% | not timed | not timed | 92.61 ± 3.0% | | 0.96 | 1.90 | 9.07 |
| imported/sherlock/letters-upper | 14180 | 563.67 ± 3.3% | not timed | not timed | 460.08 ± 4.4% | 42.31 ± 38.3% | not timed | not timed | 567.14 ± 0.4% | | 0.99 | 1.23 | 13.32 |
| imported/sherlock/letters-lower | 432995 | 95.36 ± 5.0% | not timed | not timed | 44.64 ± 3.6% | 10.53 ± 47.4% | not timed | not timed | 95.76 ± 1.6% | | 1.00 | 2.14 | 9.06 |
| imported/sherlock/words | 447639 | 161.29 ± 1.2% | not timed | not timed | 110.57 ± 0.8% | 20.67 ± 14.9% | not timed | not timed | 160.79 ± 6.5% | | 1.00 | 1.46 | 7.80 |
| imported/sherlock/before-holmes | 4073 | 18194.59 ± 0.9% | not timed | not timed | 15722.38 ± 0.4% | 39.10 ± 0.7% | not timed | not timed | 18105.31 ± 0.9% | | 1.00 | 1.16 | 465.36 |
| imported/sherlock/before-after-holmes | 2593 | 17391.03 ± 0.5% | not timed | not timed | 20304.76 ± 0.4% | 39.06 ± 3.2% | not timed | not timed | 17949.85 ± 1.6% | | 0.97 | 0.86 | 445.27 |
| imported/sherlock/holmes-cochar-watson | 150 | 12630.99 ± 0.2% | not timed | not timed | 9968.47 ± 0.6% | 56.30 ± 0.8% | not timed | not timed | 12583.17 ± 3.8% | | 1.00 | 1.27 | 224.35 |
| imported/sherlock/holmes-coword-watson | 14309 | 1582.30 ± 1.0% | not timed | not timed | 1557.96 ± 7.5% | 11.66 ± 4.5% | not timed | not timed | 1584.98 ± 0.8% | | 1.00 | 1.02 | 135.73 |
| imported/sherlock/quotes | 14437 | 1904.49 ± 0.5% | not timed | not timed | 2982.45 ± 0.3% | 55.66 ± 1.7% | not timed | not timed | 1901.21 ± 1.1% | | 1.00 | 0.64 | 34.21 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 47977.64 ± 0.4% | not timed | not timed | 42035.28 ± 2.6% | 63.33 ± 0.8% | not timed | not timed | 47712.54 ± 0.6% | | 1.01 | 1.14 | 757.64 |
| imported/sherlock/word-ending-n | 35297 | 580.64 ± 6.8% | not timed | not timed | 507.44 ± 3.9% | 38.71 ± 35.8% | not timed | not timed | 580.24 ± 2.7% | | 1.00 | 1.14 | 15.00 |
| imported/sherlock/repeated-class-negation | 2130 | 22834.63 ± 4.0% | not timed | not timed | 24281.24 ± 1.0% | 15.98 ± 2.2% | not timed | not timed | 22766.50 ± 4.0% | | 1.00 | 0.94 | 1429.15 |
| imported/sherlock/ing-suffix | 20547 | 719.81 ± 0.8% | not timed | not timed | 638.76 ± 2.1% | 45.82 ± 0.5% | not timed | not timed | 723.27 ± 1.0% | | 1.00 | 1.13 | 15.71 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 2214.34 ± 0.4% | not timed | not timed | 3790.21 ± 1.9% | 33.43 ± 33.3% | not timed | not timed | 2214.96 ± 4.9% | | 1.00 | 0.58 | 66.24 |
| opt/accelerate/whole-line | 239963 | 687.90 ± 5.5% | not timed | not timed | 528.60 ± 2.1% | 133.53 ± 23.1% | not timed | not timed | 689.94 ± 0.7% | | 1.00 | 1.30 | 5.15 |
| opt/accelerate/non-dna | 16745 | 591.83 ± 3.8% | not timed | not timed | 580.42 ± 5.0% | 51.27 ± 26.7% | not timed | not timed | 591.28 ± 0.7% | | 1.00 | 1.02 | 11.54 |
| opt/backtrack/words-english | 40536 | 192.79 ± 6.5% | not timed | not timed | 151.76 ± 0.8% | 32.24 ± 11.6% | not timed | not timed | 195.14 ± 3.2% | | 0.99 | 1.27 | 5.98 |
| opt/fixed-length/too-small-ascii | 0 | 1946.74 ± 11.6% | not timed | not timed | 1178.28 ± 1.0% | 174.00 ± 22.8% | not timed | not timed | 1979.97 ± 10.8% | | 0.98 | 1.65 | 11.19 |
| opt/fixed-length/too-big-ascii | 0 | 17534.60 ± 24.5% | not timed | not timed | 9213.76 ± 4.0% | 222.22 ± 3.2% | not timed | not timed | 18514.81 ± 28.3% | | 0.95 | 1.90 | 78.91 |
| opt/fixed-length/go33484-1 | 0 | 3594195.49 ± 2.0% | not timed | not timed | 1783012.21 ± 1.4% | 127309.85 ± 7.8% | not timed | not timed | 3542267.85 ± 1.4% | | 1.01 | 2.02 | 28.23 |
| opt/fixed-length/go33484-2 | 0 | 3593005.93 ± 1.6% | not timed | not timed | 1779905.97 ± 4.0% | 47187.60 ± 0.7% | not timed | not timed | 3604881.40 ± 2.1% | | 1.00 | 2.02 | 76.14 |
| opt/fixed-length/go33484-3 | 0 | 359290.32 ± 8.6% | not timed | not timed | 178776.88 ± 0.7% | 1357.77 ± 12.8% | not timed | not timed | 351550.51 ± 2.3% | | 1.02 | 2.01 | 264.62 |
| opt/literal-alt/one-pattern | 1 | 792.04 ± 8.0% | not timed | not timed | 747.09 ± 53.5% | 0.66 ± 0.5% | not timed | not timed | 799.38 ± 11.9% | | 0.99 | 1.06 | 1195.92 |
| opt/onepass/fn-predicate | 916 | 614.49 ± 5.2% | not timed | not timed | 526.37 ± 4.7% | 293.25 ± 12.9% | not timed | not timed | 616.97 ± 4.0% | | 1.00 | 1.17 | 2.10 |
| opt/onepass/first-three-words-english | 35128 | 242.64 ± 12.0% | not timed | not timed | 319.54 ± 2.4% | 119.27 ± 7.6% | not timed | not timed | 246.30 ± 6.3% | | 0.99 | 0.76 | 2.03 |
| opt/prefilter/literal-english | 1 | 93702.57 ± 0.8% | not timed | not timed | 71290.13 ± 4.1% | 36908.25 ± 3.4% | not timed | not timed | 93871.97 ± 0.1% | | 1.00 | 1.31 | 2.54 |
| opt/prefilter/literal-casei-english | 1 | 71891.36 ± 18.0% | not timed | not timed | 19067.36 ± 3.0% | 54.55 ± 4.4% | not timed | not timed | 72057.01 ± 6.0% | | 1.00 | 3.77 | 1317.95 |
| opt/prefilter/literal-russian | 1 | 93691.95 ± 1.6% | not timed | not timed | 69968.75 ± 4.3% | 4318.65 ± 2.6% | not timed | not timed | 94218.56 ± 3.5% | | 0.99 | 1.34 | 21.69 |
| opt/prefilter/literal-casei-russian | 1 | 36429.84 ± 5.2% | not timed | not timed | 13244.66 ± 6.5% | 57.62 ± 6.7% | not timed | not timed | 36469.69 ± 8.1% | | 1.00 | 2.75 | 632.27 |
| opt/prefilter/rust-functions | 948 | 20163.37 ± 10.3% | not timed | not timed | 17042.94 ± 38.0% | 2506.60 ± 3.3% | not timed | not timed | 20714.00 ± 23.9% | | 0.97 | 1.18 | 8.04 |
| opt/reverse-anchored/word-end | 1 | 52420880.89 ± 4.8% | not timed | not timed | 37962073.45 ± 3.3% | 85.76 ± 4.2% | not timed | not timed | 52310748.61 ± 4.3% | | 1.00 | 1.38 | 611218.55 |
| opt/reverse-inner/holmes | 2593 | 17294.59 ± 3.2% | not timed | not timed | 20264.44 ± 0.7% | 36.91 ± 1.5% | not timed | not timed | 17967.34 ± 1.7% | | 0.96 | 0.85 | 468.58 |
| opt/reverse-inner/email | 47 | 103206.21 ± 5.7% | not timed | not timed | 109964.99 ± 2.5% | 47.95 ± 3.9% | not timed | not timed | 97901.00 ± 6.2% | | 1.05 | 0.94 | 2152.29 |
| opt/reverse-inner/factored-prefix | 3542 | 701.72 ± 0.5% | not timed | not timed | 692.21 ± 0.5% | 18.84 ± 10.6% | not timed | not timed | 700.75 ± 0.4% | | 1.00 | 1.01 | 37.26 |
| opt/reverse-inner/no-quadratic-backward | 0 | 32704.69 ± 7.9% | not timed | not timed | 713.87 ± 15.7% | 119.08 ± 74.4% | not timed | not timed | 32718.56 ± 15.0% | | 1.00 | 45.81 | 274.64 |
| opt/reverse-inner/no-quadratic-forward | 0 | 869.29 ± 9.7% | not timed | not timed | 344.85 ± 0.3% | 40.71 ± 2.4% | not timed | not timed | 862.92 ± 4.2% | | 1.01 | 2.52 | 21.35 |
| opt/reverse-suffix/holmes | 4073 | 17395.01 ± 4.6% | not timed | not timed | 16514.87 ± 4.4% | 36.43 ± 6.0% | not timed | not timed | 17299.93 ± 4.6% | | 1.01 | 1.05 | 477.49 |
| opt/reverse-suffix/no-quadratic | 0 | 32301.14 ± 3.2% | not timed | not timed | 709.68 ± 1.3% | 119.93 ± 18.0% | not timed | not timed | 32311.36 ± 12.2% | | 1.00 | 45.52 | 269.32 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 263.92 ± 8.7% | not timed | not timed | 259.63 ± 5.1% | 24.24 ± 9.9% | not timed | not timed | 266.55 ± 0.8% | | 0.99 | 1.02 | 10.89 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 265.41 ± 1.9% | not timed | not timed | 268.91 ± 0.6% | 23.51 ± 5.2% | not timed | not timed | 265.55 ± 1.1% | | 1.00 | 0.99 | 11.29 |
| reported/i1095-word-repetition/unicode-search | 512 | 348.99 ± 27.3% | not timed | not timed | 0.80 ± 5.4% | 163.42 ± 1.6% | not timed | not timed | 349.51 ± 14.2% | | 1.00 | 435.77 | 2.14 |
| reported/i1095-word-repetition/ascii-search | 256 | 391.43 ± 4.0% | not timed | not timed | 370.52 ± 1.6% | 159.99 ± 3.2% | not timed | not timed | 386.25 ± 4.3% | | 1.01 | 1.06 | 2.45 |
| reported/i13-subset-regex/original-ascii | 4094 | 14310.67 ± 2.9% | not timed | not timed | 5634.23 ± 4.8% | 15.34 ± 5.1% | not timed | not timed | 14509.88 ± 3.4% | | 0.99 | 2.54 | 932.82 |
| reported/i13-subset-regex/original-unicode | 4094 | 14727.76 ± 3.8% | not timed | not timed | 299.27 ± 2.9% | 15.77 ± 2.6% | not timed | not timed | 14841.47 ± 1.9% | | 0.99 | 49.21 | 933.83 |
| reported/i13-subset-regex/big-ascii | 1955 | 13738.02 ± 6.4% | not timed | not timed | 79.76 ± 3.0% | 13.52 ± 3.2% | not timed | not timed | 13737.63 ± 19.2% | | 1.00 | 172.25 | 1016.24 |
| reported/i13-subset-regex/big-unicode | 1955 | 13437.79 ± 4.7% | not timed | not timed | 14.12 ± 57.4% | 13.48 ± 1.2% | not timed | not timed | 13250.73 ± 3.1% | | 1.01 | 952.00 | 996.72 |
| reported/i13-subset-regex/huge-ascii | 55 | 12228.94 ± 3.0% | not timed | not timed | 13.40 ± 3.7% | 12.59 ± 6.9% | not timed | not timed | 12274.73 ± 6.8% | | 1.00 | 912.41 | 970.99 |
| reported/i13-subset-regex/huge-unicode | 55 | 12784.37 ± 5.1% | not timed | not timed | 13.64 ± 4.0% | 12.80 ± 9.4% | not timed | not timed | 12824.74 ± 6.9% | | 1.00 | 937.07 | 998.40 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 10.62 ± 1.3% | not timed | not timed | 13.78 ± 3.4% | 12.64 ± 3.7% | not timed | not timed | 10.64 ± 2.9% | | 1.00 | 0.77 | 0.84 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 10.64 ± 2.4% | not timed | not timed | 13.78 ± 1.5% | 12.78 ± 6.5% | not timed | not timed | 10.54 ± 1.8% | | 1.01 | 0.77 | 0.83 |
| reported/i787-keywords/ascii | 5674 | 707.55 ± 4.4% | not timed | not timed | 218.60 ± 1.8% | 10.83 ± 0.6% | not timed | not timed | 705.34 ± 2.1% | | 1.00 | 3.24 | 65.32 |
| reported/i787-keywords/opt-ascii | 5674 | 708.66 ± 1.2% | not timed | not timed | 364.50 ± 1.7% | 18.16 ± 8.9% | not timed | not timed | 710.58 ± 1.3% | | 1.00 | 1.94 | 39.03 |
| slow/quadratic-regex-1x | 100 | 10.77 ± 17.9% | not timed | not timed | 8.59 ± 3.5% | 0.08 ± 2.9% | not timed | not timed | 10.79 ± 3.5% | | 1.00 | 1.25 | 132.21 |
| slow/quadratic-regex-2x | 199 | 4.71 ± 3.9% | not timed | not timed | 3.95 ± 0.2% | 0.02 ± 3.6% | not timed | not timed | 4.70 ± 1.7% | | 1.00 | 1.19 | 223.52 |
| slow/quadratic-haystack-1x | 100 | 42.97 ± 6.7% | not timed | not timed | 17.81 ± 0.5% | 1.55 ± 9.8% | not timed | not timed | 43.07 ± 6.4% | | 1.00 | 2.41 | 27.71 |
| slow/quadratic-haystack-2x | 200 | 38.73 ± 7.2% | not timed | not timed | 8.22 ± 0.4% | 0.84 ± 8.4% | not timed | not timed | 38.95 ± 1.0% | | 0.99 | 4.71 | 46.16 |
| unicode/codepoints/any-one | 1112064 | 500.73 ± 4.1% | not timed | not timed | 374.93 ± 8.5% | 28.25 ± 33.3% | not timed | not timed | 506.96 ± 1.4% | | 0.99 | 1.34 | 17.73 |
| unicode/codepoints/any-all | 4382592 | 355.15 ± 2.6% | not timed | not timed | 350.40 ± 10.9% | 179.22 ± 9.2% | not timed | not timed | 354.46 ± 8.0% | | 1.00 | 1.01 | 1.98 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.73 ± 1.7% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 747.55 ± 1.1% | not timed | not timed | 747.54 ± 3.0% | 232.32 ± 2.2% | not timed | not timed | 749.53 ± 5.0% | | 1.00 | 1.00 | 3.22 |
| unicode/overlapping-words/ascii | 6156 | 61.59 ± 5.5% | not timed | not timed | 60.47 ± 1.0% | 6.43 ± 3.4% | not timed | not timed | 61.76 ± 5.1% | | 1.00 | 1.02 | 9.58 |
| unicode/overlapping-words/english | 6156 | 34.68 ± 2.7% | not timed | not timed | 7.15 ± 1.5% | 3.86 ± 4.8% | not timed | not timed | 33.36 ± 9.6% | | 1.04 | 4.85 | 8.99 |
| unicode/overlapping-words/russian | 5710 | 14.91 ± 1.8% | not timed | not timed | 6.39 ± 15.8% | 9.55 ± 2.9% | not timed | not timed | 14.73 ± 6.2% | | 1.01 | 2.33 | 1.56 |
| unicode/word/boundary-any-english | 450561 | 167.81 ± 11.0% | not timed | not timed | 111.75 ± 2.4% | 19.46 ± 14.4% | not timed | not timed | 177.12 ± 4.7% | | 0.95 | 1.50 | 8.62 |
| unicode/word/boundary-long-english | 3466 | 747.70 ± 1.9% | not timed | not timed | 734.38 ± 0.5% | 50.83 ± 3.3% | not timed | not timed | 751.06 ± 4.8% | | 1.00 | 1.02 | 14.71 |
| unicode/word/around-holmes-english | 27 | 86003.17 ± 1.2% | not timed | not timed | 67875.77 ± 1.7% | 36.11 ± 5.8% | not timed | not timed | 84898.61 ± 2.7% | | 1.01 | 1.27 | 2381.96 |
| wild/bibleref/long | 874 | 707.49 ± 1.6% | not timed | not timed | 716.29 ± 0.5% | 11.56 ± 0.6% | not timed | not timed | 708.63 ± 0.5% | | 1.00 | 0.99 | 61.21 |
| wild/bibleref/short | 30 | 39.21 ± 4.5% | not timed | not timed | 47.53 ± 1.3% | 22.69 ± 13.7% | not timed | not timed | 38.56 ± 5.0% | | 1.02 | 0.82 | 1.73 |
| wild/bibleref/line | 874 | 725.76 ± 3.4% | not timed | not timed | 357.32 ± 21.0% | 13.89 ± 71.1% | not timed | not timed | 730.92 ± 4.5% | | 0.99 | 2.03 | 52.26 |
| wild/caddy/caddy | 6 | 661.04 ± 6.4% | not timed | not timed | 371.21 ± 5.6% | 109.85 ± 6.5% | not timed | not timed | 657.64 ± 3.2% | | 1.01 | 1.78 | 6.02 |
| wild/dot-star-capture/rust-src-tools | 6 | 2185.99 ± 0.4% | not timed | not timed | 493.74 ± 5.1% | 20.88 ± 22.2% | not timed | not timed | 2189.31 ± 1.0% | | 1.00 | 4.43 | 104.71 |
| wild/ruff/noqa | 84 | 703.31 ± 4.5% | not timed | not timed | 706.32 ± 3.2% | 31.99 ± 2.9% | not timed | not timed | 704.02 ± 6.1% | | 1.00 | 1.00 | 21.99 |
| wild/ruff/unnecessary-coding-comment | 16 | 1378.79 ± 1.7% | not timed | not timed | 930.16 ± 2.3% | 195.13 ± 13.4% | not timed | not timed | 1384.73 ± 5.8% | | 1.00 | 1.48 | 7.07 |
| wild/ruff/string-quote-prefix | 2972 | 2086.54 ± 2.9% | not timed | not timed | 761.49 ± 3.9% | 457.53 ± 28.4% | not timed | not timed | 2095.64 ± 2.4% | | 1.00 | 2.74 | 4.56 |
| wild/ruff/space-around-operator | 1224378 | 308.14 ± 9.2% | not timed | not timed | 273.41 ± 1.8% | 26.61 ± 5.8% | not timed | not timed | 307.06 ± 9.0% | | 1.00 | 1.13 | 11.58 |
| wild/ruff/shebang | 282 | 1349.14 ± 4.7% | not timed | not timed | 518.31 ± 1.0% | 165.25 ± 12.6% | not timed | not timed | 1372.43 ± 3.0% | | 0.98 | 2.60 | 8.16 |
| wild/rustsec-cargo-audit/original-unix | 471 | 29366.35 ± 7.4% | not timed | not timed | 31708.11 ± 2.0% | 11822.83 ± 1.6% | not timed | not timed | 29406.16 ± 1.7% | | 1.00 | 0.93 | 2.48 |
| wild/rustsec-cargo-audit/original-windows | 462 | 27740.70 ± 1.8% | not timed | not timed | 30072.78 ± 0.8% | 10926.82 ± 2.2% | not timed | not timed | 27764.43 ± 5.1% | | 1.00 | 0.92 | 2.54 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 28582.72 ± 2.3% | not timed | not timed | 31289.01 ± 1.9% | 11372.52 ± 28.0% | not timed | not timed | 28702.10 ± 3.4% | | 1.00 | 0.91 | 2.51 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 26462.75 ± 4.5% | not timed | not timed | 31634.13 ± 4.2% | 11697.45 ± 22.2% | not timed | not timed | 26587.59 ± 2.9% | | 1.00 | 0.84 | 2.26 |
| wild/url/search | 234965 | 542.72 ± 8.3% | not timed | not timed | 84.14 ± 9.2% | 3.45 ± 6.1% | not timed | not timed | 557.03 ± 8.3% | | 0.97 | 6.45 | 157.09 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.04 ± 1.7% | not timed | not timed | 0.01 ± 4.9% | 0.01 ± 23.3% | not timed | not timed | 0.04 ± 5.3% | | 1.01 | 2.89 | 4.66 |
| dictionary/compile/english-15 | 1 | 0.43 ± 9.6% | not timed | not timed | 0.10 ± 3.5% | 0.14 ± 33.6% | not timed | not timed | 0.43 ± 10.6% | | 0.99 | 4.08 | 2.97 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.35 ± 115.0% | not timed | not timed | 0.03 ± 56.0% | 46.07 ± 27.5% | not timed | not timed | 0.35 ± 28.7% | | 0.99 | 11.11 | 0.0076 |
| reported/i1095-word-repetition/ascii-compile | 1 | 55.79 ± 10.6% | not timed | not timed | 18.60 ± 5.4% | 79.28 ± 20.4% | not timed | not timed | 55.96 ± 8.0% | | 1.00 | 3.00 | 0.70 |
| reported/i787-keywords/compile | 1 | 50.59 ± 34.1% | not timed | not timed | 3.05 ± 6.4% | 24.77 ± 18.2% | not timed | not timed | 49.72 ± 14.4% | | 1.02 | 16.61 | 2.04 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 621.85 ± 5.4% | not timed | not timed | 182.93 ± 6.1% | 791.62 ± 8.7% | not timed | not timed | 639.59 ± 8.9% | | 0.97 | 3.40 | 0.79 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 79.30 ± 6.3% | not timed | not timed | 7.44 ± 2.2% | 64.44 ± 6.0% | not timed | not timed | 81.74 ± 5.9% | | 0.97 | 10.65 | 1.23 |
| unicode/compile/one-letter | 53 | 10.50 ± 6.2% | not timed | not timed | 7.88 ± 15.5% | 82.61 ± 5.8% | not timed | not timed | 10.56 ± 6.7% | | 0.99 | 1.33 | 0.13 |
| unicode/compile/fifty-letters | 1 | 1.71 ± 10.5% | not timed | not timed | 0.17 ± 4.5% | 80.68 ± 11.9% | not timed | not timed | 1.74 ± 14.4% | | 0.99 | 9.88 | 0.0212 |
| unicode/compile/fifty-letters-ascii | 1 | 318.34 ± 6.9% | not timed | not timed | 88.43 ± 0.4% | 261.87 ± 17.1% | not timed | not timed | 321.28 ± 4.5% | | 0.99 | 3.60 | 1.22 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 684.14 ± 18.0% | not timed | not timed | 64.09 ± 3.9% | 966.34 ± 12.3% | not timed | not timed | 689.18 ± 7.3% | | 0.99 | 10.68 | 0.71 |
| unicode/compile/match-every-line-ascii | 4 | 1142.25 ± 15.5% | not timed | not timed | 222.48 ± 7.4% | 957.59 ± 4.1% | not timed | not timed | 1198.89 ± 16.3% | | 0.95 | 5.13 | 1.19 |
| unicode/compile/negated-class-matches-codepoint | 1 | 584.94 ± 6.8% | not timed | not timed | 68.74 ± 20.4% | 1785.89 ± 4.5% | not timed | not timed | 605.00 ± 16.0% | | 0.97 | 8.51 | 0.33 |
| wild/bibleref/compile | 3 | 9.23 ± 9.7% | not timed | not timed | 3.21 ± 8.2% | 44.71 ± 16.3% | not timed | not timed | 9.27 ± 10.7% | | 1.00 | 2.88 | 0.21 |
| wild/url/compile | 1 | 0.87 ± 9.0% | not timed | not timed | 0.22 ± 2.0% | 0.59 ± 23.3% | not timed | not timed | 0.86 ± 9.2% | | 1.01 | 4.03 | 1.49 |

