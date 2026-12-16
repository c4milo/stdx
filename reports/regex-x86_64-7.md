# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 9V45 96-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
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
| literal: a word | 217 | 65368.77 ± 2.1% | 14984.68 ± 4.5% | 47.48 ± 3.7% | 51053.87 ± 8.1% | 15226.00 ± 2.1% | 15.24 ± 3.0% | 155.35 ± 4.0% | 64614.24 ± 2.9% | 4.36 | 1.01 | 1.28 | 4.29 |
| literal: a word that is not there | 0 | 82803.47 ± 2.4% | 14123.19 ± 4.3% | 45.67 ± 3.4% | 63146.17 ± 5.8% | 54431.17 ± 2.4% | 14.70 ± 2.2% | 138.76 ± 2.0% | 82542.77 ± 4.1% | 5.86 | 1.00 | 1.31 | 1.52 |
| literal: one of four words | 661 | 18864.76 ± 81.3% | 2118.07 ± 2.3% | 26.40 ± 2.9% | 13646.79 ± 2.3% | 36.05 ± 6.2% | 4.76 ± 3.0% | 11.39 ± 36.0% | 18845.27 ± 2.8% | 8.91 | 1.00 | 1.38 | 523.26 |
| literal: a word in any case | 217 | 58486.58 ± 3.0% | 2304.54 ± 18.3% | 33.88 ± 8.4% | 13647.06 ± 3.1% | 69.57 ± 15.5% | refused | differs | 58438.25 ± 2.9% | 25.38 | 1.00 | 4.29 | 840.68 |
| literal: an href attribute | 33 | 49092.80 ± 4.5% | 684.72 ± 4.0% | 40.38 ± 5.2% | 43335.94 ± 7.0% | 3330.73 ± 6.3% | 10.51 ± 7.1% | 126.30 ± 4.1% | 50439.87 ± 4.6% | 71.70 | 0.97 | 1.13 | 14.74 |
| literal: a word, second text | 123 | 66048.40 ± 2.6% | 7843.15 ± 1.9% | 46.21 ± 2.4% | 47161.18 ± 33.0% | 14383.78 ± 2.1% | 21.07 ± 3.4% | 127.60 ± 4.1% | 65228.62 ± 7.1% | 8.42 | 1.01 | 1.40 | 4.59 |
| class: two capitalized words | 1331 | 1281.92 ± 13.8% | 712.04 ± 2.3% | 44.04 ± 2.5% | 675.91 ± 8.6% | 59.23 ± 9.9% | 13.64 ± 30.1% | 101.49 ± 2.0% | 1261.93 ± 3.3% | 1.80 | 1.02 | 1.90 | 21.64 |
| class: a word that ends in ing | 3399 | 693.92 ± 12.5% | 693.64 ± 138.9% | 30.71 ± 3.2% | 632.80 ± 1.6% | 44.93 ± 13.8% | 7.72 ± 27.7% | 30.11 ± 69.7% | 684.40 ± 52.1% | 1.00 | 1.01 | 1.10 | 15.45 |
| class: a word in capitals | 2332 | 1902.57 ± 7.1% | 717.78 ± 3.3% | 46.10 ± 4.4% | 660.42 ± 3.3% | 55.52 ± 27.3% | 15.83 ± 51.2% | 133.94 ± 11.4% | 1898.67 ± 3.5% | 2.65 | 1.00 | 2.88 | 34.27 |
| class: a number | 8288 | 4087.62 ± 3.7% | 1013.32 ± 1.5% | 45.89 ± 3.4% | 2302.48 ± 6.4% | 59.47 ± 17.0% | 0.44 ± 4.7% | 96.72 ± 12.8% | 4105.95 ± 21.2% | 4.03 | 1.00 | 1.78 | 68.74 |
| class: two capitalized words, second text | 5359 | 614.46 ± 2.7% | 617.83 ± 1.4% | 40.71 ± 4.1% | 560.38 ± 4.9% | 49.53 ± 10.7% | 17.66 ± 2.3% | 95.57 ± 3.6% | 610.79 ± 2.8% | 0.99 | 1.01 | 1.10 | 12.41 |
| other: a word between two words | 6104 | 1120.84 ± 2.1% | 712.43 ± 14.5% | 40.23 ± 0.6% | 955.23 ± 1.8% | 167.54 ± 10.7% | 10.10 ± 5.0% | 111.26 ± 3.0% | 1118.42 ± 3.1% | 1.57 | 1.00 | 1.17 | 6.69 |
| other: a number before a unit, second text | 1481 | 12502.20 ± 2.2% | 1529.25 ± 2.2% | 44.81 ± 4.6% | 10801.31 ± 1.9% | 59.92 ± 16.2% | 18.28 ± 2.5% | 105.73 ± 7.7% | 12723.41 ± 5.0% | 8.18 | 0.98 | 1.16 | 208.64 |
| other: a heading's start tag | 110 | 29826.93 ± 2.4% | 872.65 ± 1.8% | 45.56 ± 2.5% | 3256.51 ± 2.5% | 2492.32 ± 10.6% | 13.54 ± 3.8% | 163.31 ± 5.8% | 29693.07 ± 2.4% | 34.18 | 1.00 | 9.16 | 11.97 |
| other: a whole word | 217 | 39936.44 ± 5.3% | 706.38 ± 1.6% | 44.83 ± 2.7% | 36325.48 ± 11.8% | 74.42 ± 0.9% | 13.14 ± 1.2% | 81.96 ± 3.0% | 38932.76 ± 2.0% | 56.54 | 1.03 | 1.10 | 536.65 |
| other: a line's first word, second text | 3716 | 4009.55 ± 7.2% | 706.41 ± 18.5% | 49.88 ± 1.4% | 3355.81 ± 5.5% | 97.17 ± 72.7% | refused | refused | 3972.51 ± 73.6% | 5.68 | 1.01 | 1.19 | 41.26 |
| other: fourteen octets before an x | 87 | 47429.78 ± 4.0% | 352.15 ± 3.7% | 12.83 ± 2.0% | 4798.42 ± 2.6% | 14.01 ± 15.3% | differs | 25.21 ± 12.5% | 46990.65 ± 7.6% | 134.69 | 1.01 | 9.88 | 3384.94 |
| other: a Greek word | 21815 | 705.75 ± 3.2% | 533.61 ± 6.4% | 62.91 ± 2.7% | 366.90 ± 56.7% | 60.35 ± 7.4% | differs | refused | 705.13 ± 37.5% | 1.32 | 1.00 | 1.92 | 11.69 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 36.61 ± 31.7% | 37.88 ± 19.2% | 1.62 ± 5.7% | 23.70 ± 2.6% | 3.59 ± 9.4% | differs | 5.80 ± 9.8% | 37.17 ± 9.1% | 0.97 | 0.99 | 1.54 | 10.21 |
| a UUID | 32895 | 33.43 ± 2.9% | 33.72 ± 3.9% | 1.21 ± 18.5% | 17.72 ± 37.8% | 3.50 ± 1.3% | 0.74 ± 1.3% | 4.70 ± 8.4% | 33.91 ± 4.3% | 0.99 | 0.99 | 1.89 | 9.55 |
| an IPv4 address | 33176 | 47.44 ± 2.0% | 47.74 ± 8.2% | 3.21 ± 7.4% | 34.16 ± 2.5% | 8.99 ± 52.9% | differs | 5.92 ± 0.8% | 47.54 ± 4.4% | 0.99 | 1.00 | 1.39 | 5.27 |
| a date and time | 32954 | 45.57 ± 7.3% | 46.11 ± 2.4% | 2.43 ± 4.6% | 25.72 ± 2.2% | 10.48 ± 8.2% | 1.26 ± 2.4% | 11.66 ± 11.0% | 46.17 ± 1.9% | 0.99 | 0.99 | 1.77 | 4.35 |
| a field path | 32606 | 40.38 ± 1.7% | 40.50 ± 4.3% | 1.82 ± 9.5% | 27.17 ± 3.5% | 4.61 ± 3.2% | differs | 4.10 ± 1.8% | 39.90 ± 1.4% | 1.00 | 1.01 | 1.49 | 8.75 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 15.32 ± 1.5% | 15.27 ± 1.3% | 15.81 ± 3.1% | 17.24 ± 1.2% | 7.60 ± 3.4% | 1.06 ± 1.6% | none | 15.44 ± 1.4% | 1.00 | 0.99 | 0.89 | 2.02 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 358.54 ± 11.0% | 360.19 ± 2.2% | 419.13 ± 2.1% | 136.79 ± 2.9% | 318.79 ± 23.4% | 860.49 ± 2.1% | 5773.91 ± 1.9% | 355.44 ± 8.9% | 1.00 | 1.01 | 2.62 | 1.12 |
| a UUID | 62 | 237.21 ± 7.9% | 237.43 ± 2.1% | 264.62 ± 2.4% | 72.60 ± 4.2% | 155.93 ± 4.6% | 307.29 ± 3.1% | 6875.79 ± 40.5% | 236.14 ± 4.1% | 1.00 | 1.00 | 3.27 | 1.52 |
| an IPv4 address | 29 | 680.33 ± 4.1% | 687.39 ± 4.5% | 931.88 ± 10.6% | 119.62 ± 5.3% | 199.85 ± 5.5% | 542.47 ± 1.7% | 13087.52 ± 3.2% | 678.95 ± 3.6% | 0.99 | 1.00 | 5.69 | 3.40 |
| a date and time | 56 | 486.95 ± 33.8% | 494.90 ± 73.7% | 616.97 ± 4.1% | 115.93 ± 1.9% | 222.27 ± 11.9% | 572.61 ± 19.3% | 7186.05 ± 18.2% | 501.37 ± 41.9% | 0.98 | 0.97 | 4.20 | 2.19 |
| a field path | 39 | 367.24 ± 16.5% | 364.72 ± 8.3% | 434.29 ± 1.1% | 125.73 ± 52.5% | 304.41 ± 4.8% | 886.46 ± 5.2% | 7341.20 ± 3.1% | 366.07 ± 6.2% | 1.01 | 1.00 | 2.92 | 1.21 |
| literal: a word | 7 | 1045.18 ± 2.2% | 1134.06 ± 2.3% | 1910.28 ± 3.5% | 842.26 ± 11.0% | 1022.61 ± 7.6% | 1817.54 ± 1.3% | 48359.43 ± 4.0% | 1051.76 ± 3.1% | 0.92 | 0.99 | 1.24 | 1.02 |
| literal: a word that is not there | 8 | 1008.51 ± 12.2% | 1094.32 ± 0.8% | 1778.11 ± 2.4% | 786.80 ± 1.4% | 982.20 ± 12.3% | 1708.83 ± 1.8% | 47057.38 ± 1.5% | 1005.81 ± 12.8% | 0.92 | 1.00 | 1.28 | 1.03 |
| literal: one of four words | 26 | 389.06 ± 1.5% | 609.01 ± 1.8% | 775.79 ± 8.2% | 65.35 ± 3.6% | 371.63 ± 10.2% | 653.79 ± 50.6% | 23349.47 ± 5.3% | 392.29 ± 1.7% | 0.64 | 0.99 | 5.95 | 1.05 |
| literal: a word in any case | 11 | 700.06 ± 2.8% | 744.31 ± 1.8% | 1052.22 ± 3.0% | 22.77 ± 7.2% | 1073.98 ± 6.7% | refused | 36628.75 ± 13.1% | 705.27 ± 1.1% | 0.94 | 0.99 | 30.74 | 0.65 |
| literal: an href attribute | 12 | 554.72 ± 3.6% | 567.90 ± 17.8% | 726.65 ± 2.5% | 60.31 ± 3.8% | 733.07 ± 3.1% | 1480.46 ± 1.9% | 33515.56 ± 2.6% | 541.90 ± 8.0% | 0.98 | 1.02 | 9.20 | 0.76 |
| literal: a word, second text | 10 | 929.50 ± 3.2% | 1009.69 ± 1.5% | 1601.99 ± 5.6% | 714.05 ± 7.5% | 852.39 ± 4.5% | 1552.82 ± 6.5% | 44393.00 ± 64.6% | 929.80 ± 6.7% | 0.92 | 1.00 | 1.30 | 1.09 |
| class: two capitalized words | 23 | 747.61 ± 0.9% | 810.82 ± 5.5% | 1162.02 ± 2.0% | 155.88 ± 0.8% | 754.35 ± 33.9% | 1365.53 ± 43.8% | 9594.55 ± 0.7% | 747.74 ± 17.3% | 0.92 | 1.00 | 4.80 | 0.99 |
| class: a word that ends in ing | 9 | 897.31 ± 5.2% | 1038.73 ± 7.9% | 1739.57 ± 5.0% | 203.35 ± 7.6% | 1063.83 ± 7.4% | 2119.77 ± 3.4% | 24705.78 ± 2.1% | 924.95 ± 16.1% | 0.86 | 0.97 | 4.41 | 0.84 |
| class: a word in capitals | 16 | 851.93 ± 6.5% | 900.03 ± 11.0% | 1416.93 ± 20.3% | 208.41 ± 37.5% | 1185.72 ± 11.8% | 1978.72 ± 2.7% | 12539.60 ± 2.7% | 839.60 ± 3.7% | 0.95 | 1.01 | 4.09 | 0.72 |
| class: a number | 6 | 1039.08 ± 2.5% | 1181.61 ± 2.3% | 2084.12 ± 2.7% | 57.50 ± 7.8% | 2142.14 ± 46.0% | 3476.86 ± 69.1% | 35965.61 ± 3.5% | 1046.50 ± 2.7% | 0.88 | 0.99 | 18.07 | 0.49 |
| class: two capitalized words, second text | 23 | 738.84 ± 5.6% | 794.15 ± 8.7% | 1151.95 ± 5.4% | 153.75 ± 15.2% | 776.92 ± 4.4% | 1332.94 ± 10.8% | 9338.25 ± 10.8% | 736.22 ± 6.1% | 0.93 | 1.00 | 4.81 | 0.95 |
| other: a word between two words | 13 | 853.05 ± 13.6% | 900.74 ± 4.2% | 1366.34 ± 11.3% | 203.37 ± 8.9% | 733.56 ± 22.4% | 1382.64 ± 6.3% | 22820.47 ± 60.3% | 853.42 ± 4.4% | 0.95 | 1.00 | 4.19 | 1.16 |
| other: a number before a unit, second text | 15 | 627.29 ± 8.8% | 727.38 ± 3.5% | 1030.52 ± 2.7% | 55.06 ± 5.0% | 932.81 ± 2.7% | 1628.14 ± 6.1% | 23490.42 ± 8.2% | 628.10 ± 3.4% | 0.86 | 1.00 | 11.39 | 0.67 |
| other: a heading's start tag | 13 | 555.65 ± 2.2% | 571.92 ± 3.5% | 736.89 ± 2.2% | 57.49 ± 28.5% | 854.84 ± 74.7% | 1567.01 ± 38.8% | 28423.59 ± 4.9% | 554.23 ± 4.9% | 0.97 | 1.00 | 9.67 | 0.65 |
| other: a whole word | 11 | 909.36 ± 6.9% | 970.90 ± 49.4% | 1518.24 ± 37.0% | 183.74 ± 1.6% | 882.31 ± 7.1% | 1521.65 ± 1.1% | 42027.29 ± 10.1% | 888.58 ± 66.6% | 0.94 | 1.02 | 4.95 | 1.03 |
| other: a line's first word, second text | 17 | 826.73 ± 9.0% | 920.77 ± 1.2% | 1459.29 ± 11.5% | 194.16 ± 50.9% | 1052.57 ± 1.7% | refused | refused | 830.15 ± 3.1% | 0.90 | 1.00 | 4.26 | 0.79 |
| other: fourteen octets before an x | 16 | 157.28 ± 3.4% | 222.25 ± 7.5% | 242.37 ± 40.4% | 22.02 ± 26.7% | 674.37 ± 19.5% | 715.80 ± 4.6% | 20425.66 ± 1.8% | 157.61 ± 12.2% | 0.71 | 1.00 | 7.14 | 0.23 |
| other: a Greek word | 8 | 716.86 ± 3.2% | 954.95 ± 3.2% | 1598.48 ± 1.6% | 73.38 ± 1.2% | 2119.99 ± 14.7% | 3413.76 ± 1.4% | refused | 713.02 ± 2.9% | 0.75 | 1.01 | 9.77 | 0.34 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 69145.95 ± 3.5% | not timed | not timed | 43774.98 ± 7.3% | 3463.68 ± 6.2% | not timed | not timed | 69803.92 ± 5.4% | | 0.99 | 1.58 | 19.96 |
| 01-literal/sherlock-casei-en | 522 | 65737.73 ± 53.8% | not timed | not timed | 11346.46 ± 7.1% | 49.95 ± 6.7% | not timed | not timed | 66462.43 ± 6.7% | | 0.99 | 5.79 | 1316.11 |
| 01-literal/sherlock-ru | 724 | 64978.63 ± 3.9% | not timed | not timed | 42717.40 ± 9.2% | 2320.82 ± 4.5% | not timed | not timed | 64401.58 ± 3.6% | | 1.01 | 1.52 | 28.00 |
| 01-literal/sherlock-casei-ru | 746 | 14315.39 ± 3.2% | not timed | not timed | 9164.84 ± 2.1% | 55.32 ± 4.1% | not timed | not timed | 14389.31 ± 1.0% | | 0.99 | 1.56 | 258.76 |
| 01-literal/sherlock-zh | 30 | 77305.93 ± 3.9% | not timed | not timed | 58462.83 ± 2.4% | 2063.72 ± 3.0% | not timed | not timed | 77433.85 ± 2.3% | | 1.00 | 1.32 | 37.46 |
| 02-literal-alternate/sherlock-en | 714 | 16587.13 ± 2.3% | not timed | not timed | 13015.53 ± 9.9% | 28.72 ± 4.2% | not timed | not timed | 16597.10 ± 2.1% | | 1.00 | 1.27 | 577.54 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2964.55 ± 9.7% | not timed | not timed | 2741.37 ± 34.7% | 17.67 ± 5.6% | not timed | not timed | 2990.94 ± 7.0% | | 0.99 | 1.08 | 167.75 |
| 02-literal-alternate/sherlock-ru | 899 | 12158.42 ± 11.5% | not timed | not timed | 7164.93 ± 22.7% | 36.74 ± 6.8% | not timed | not timed | 12128.40 ± 23.0% | | 1.00 | 1.70 | 330.95 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2702.88 ± 12.0% | not timed | not timed | 1407.07 ± 7.1% | 15.14 ± 32.3% | not timed | not timed | 2670.13 ± 50.8% | | 1.01 | 1.92 | 178.55 |
| 02-literal-alternate/sherlock-zh | 207 | 23669.01 ± 9.4% | not timed | not timed | 15522.39 ± 1.7% | 52.84 ± 2.4% | not timed | not timed | 23685.35 ± 2.6% | | 1.00 | 1.52 | 447.92 |
| 03-date/ascii | 111817 | 174.66 ± 1.5% | not timed | not timed | 121.01 ± 5.3% | 0.30 ± 6.3% | not timed | not timed | 175.98 ± 2.1% | | 0.99 | 1.44 | 585.96 |
| 04-ruff-noqa/real | 84 | 653.78 ± 56.6% | not timed | not timed | 654.00 ± 5.1% | 29.97 ± 3.6% | not timed | not timed | 657.17 ± 7.8% | | 0.99 | 1.00 | 21.81 |
| 04-ruff-noqa/tweaked | 44 | 1194.24 ± 4.3% | not timed | not timed | 668.04 ± 2.6% | 468.74 ± 1.3% | not timed | not timed | 1187.92 ± 2.3% | | 1.01 | 1.79 | 2.55 |
| 05-lexer-veryl/single | 124800 | 7.14 ± 3.1% | not timed | not timed | 7.46 ± 17.6% | 0.33 ± 6.9% | not timed | not timed | 6.83 ± 13.5% | | 1.05 | 0.96 | 21.38 |
| 06-cloud-flare-redos/original | 107 | 567.86 ± 3.3% | not timed | not timed | 276.00 ± 5.9% | 37.52 ± 4.7% | not timed | not timed | 574.56 ± 5.2% | | 0.99 | 2.06 | 15.14 |
| 06-cloud-flare-redos/simplified-short | 102 | 567.79 ± 2.6% | not timed | not timed | 292.89 ± 2.2% | 41.35 ± 1.9% | not timed | not timed | 569.88 ± 2.8% | | 1.00 | 1.94 | 13.73 |
| 06-cloud-flare-redos/simplified-long | 10000 | 670.30 ± 2.5% | not timed | not timed | 317.40 ± 1.5% | 44.49 ± 2.2% | not timed | not timed | 673.00 ± 8.9% | | 1.00 | 2.11 | 15.07 |
| 07-unicode-character-data/parse-line | 558784 | 326.60 ± 6.9% | not timed | not timed | 251.48 ± 7.3% | 64.69 ± 15.7% | not timed | not timed | 326.42 ± 9.1% | | 1.00 | 1.30 | 5.05 |
| 08-words/all-english | 56691 | 162.72 ± 7.6% | not timed | not timed | 99.53 ± 29.7% | 17.40 ± 27.9% | not timed | not timed | 166.51 ± 35.7% | | 0.98 | 1.63 | 9.35 |
| 08-words/long-english | 839 | 709.21 ± 1.0% | not timed | not timed | 673.99 ± 2.6% | 48.09 ± 23.0% | not timed | not timed | 708.07 ± 3.5% | | 1.00 | 1.05 | 14.75 |
| 09-aws-keys/full | 0 | 1299.48 ± 6.2% | not timed | not timed | 680.23 ± 14.6% | 91.14 ± 3.5% | not timed | not timed | 1285.29 ± 6.6% | | 1.01 | 1.91 | 14.26 |
| 09-aws-keys/quick | 0 | 1484.38 ± 16.8% | not timed | not timed | 1225.87 ± 2.7% | 540.97 ± 15.2% | not timed | not timed | 1505.29 ± 1.1% | | 0.99 | 1.21 | 2.74 |
| 10-bounded-repeat/letters-en | 1833 | 808.50 ± 1.3% | not timed | not timed | 712.26 ± 7.8% | 28.88 ± 2.5% | not timed | not timed | 803.26 ± 4.1% | | 1.01 | 1.14 | 27.99 |
| 10-bounded-repeat/letters-ru | 3475 | 671.51 ± 7.1% | not timed | not timed | 601.93 ± 3.9% | 29.60 ± 15.7% | not timed | not timed | 667.43 ± 3.9% | | 1.01 | 1.12 | 22.69 |
| 10-bounded-repeat/context | 53 | 137.28 ± 3.8% | not timed | not timed | 86.38 ± 29.1% | 28.05 ± 8.4% | not timed | not timed | 137.23 ± 5.2% | | 1.00 | 1.59 | 4.89 |
| 10-bounded-repeat/capitals | 11 | 743.54 ± 3.2% | not timed | not timed | 699.36 ± 27.3% | 51.18 ± 9.5% | not timed | not timed | 742.13 ± 10.8% | | 1.00 | 1.06 | 14.53 |
| 11-unstructured-to-json/extract | 600 | 107.97 ± 16.0% | not timed | not timed | 103.34 ± 2.5% | 74.35 ± 6.8% | not timed | not timed | 109.86 ± 21.3% | | 0.98 | 1.04 | 1.45 |
| 12-dictionary/single | 1 | 615.63 ± 2.1% | not timed | not timed | 595.38 ± 4.4% | 0.62 ± 7.1% | not timed | not timed | 618.59 ± 9.7% | | 1.00 | 1.03 | 998.50 |
| 14-quadratic/1x | 100 | 40.04 ± 2.9% | not timed | not timed | 16.36 ± 2.9% | 1.37 ± 3.5% | not timed | not timed | 39.97 ± 1.3% | | 1.00 | 2.45 | 29.32 |
| 14-quadratic/2x | 200 | 36.10 ± 17.4% | not timed | not timed | 7.62 ± 8.7% | 0.74 ± 3.2% | not timed | not timed | 36.10 ± 2.8% | | 1.00 | 4.74 | 48.95 |
| 14-quadratic/10x | 1000 | 21.00 ± 15.6% | not timed | not timed | 1.43 ± 28.7% | 0.17 ± 1.6% | not timed | not timed | 21.20 ± 25.7% | | 0.99 | 14.72 | 124.48 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.70 ± 1.7% | not timed | not timed | 0.52 ± 2.3% | 0.81 ± 12.0% | not timed | not timed | 1.71 ± 7.7% | | 1.00 | 3.28 | 2.11 |
| 04-ruff-noqa/compile-real | 1 | 173.25 ± 4.4% | not timed | not timed | 20.16 ± 3.0% | 214.32 ± 10.2% | not timed | not timed | 172.56 ± 6.7% | | 1.00 | 8.59 | 0.81 |
| 05-lexer-veryl/compile-single | 1 | 20.10 ± 45.7% | not timed | not timed | 3.66 ± 44.3% | 10.40 ± 115.9% | not timed | not timed | 18.31 ± 48.8% | | 1.10 | 5.48 | 1.93 |
| 07-unicode-character-data/compile | 1 | 179.90 ± 38.9% | not timed | not timed | 38.19 ± 6.1% | 57.76 ± 8.9% | not timed | not timed | 177.98 ± 22.5% | | 1.01 | 4.71 | 3.11 |
| 09-aws-keys/compile-full | 1 | 72.13 ± 1.2% | not timed | not timed | 11.88 ± 6.0% | 35.80 ± 1.6% | not timed | not timed | 71.35 ± 2.8% | | 1.01 | 6.07 | 2.01 |
| 09-aws-keys/compile-quick | 1 | 270.93 ± 3.4% | not timed | not timed | 72.79 ± 8.4% | 205.31 ± 5.1% | not timed | not timed | 268.81 ± 59.6% | | 1.01 | 3.72 | 1.32 |
| 10-bounded-repeat/compile-context | 1 | 80.94 ± 2.8% | not timed | not timed | 16.74 ± 2.0% | 25.90 ± 7.2% | not timed | not timed | 80.11 ± 3.4% | | 1.01 | 4.83 | 3.12 |
| 10-bounded-repeat/compile-capitals | 1 | 114.63 ± 4.7% | not timed | not timed | 11.82 ± 6.1% | 35.95 ± 4.1% | not timed | not timed | 113.02 ± 7.8% | | 1.01 | 9.70 | 3.19 |
| 11-unstructured-to-json/compile | 1 | 273.50 ± 54.0% | not timed | not timed | 61.10 ± 61.6% | 105.39 ± 19.5% | not timed | not timed | 276.40 ± 10.5% | | 0.99 | 4.48 | 2.60 |
| 12-dictionary/compile-single | 1 | 0.43 ± 3.2% | not timed | not timed | 0.09 ± 35.3% | 0.13 ± 21.5% | not timed | not timed | 0.42 ± 4.5% | | 1.01 | 4.66 | 3.38 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.57 ± 1.9% | not timed | not timed | 9.47 ± 23.0% | 0.77 ± 27.2% | not timed | not timed | 9.88 ± 1.8% | | 0.97 | 1.01 | 12.39 |
| dictionary/search/english-10 | 690 | 481.56 ± 5.8% | not timed | not timed | 216.22 ± 3.6% | 0.01 ± 3.3% | not timed | not timed | 477.67 ± 7.7% | | 1.01 | 2.23 | 48940.90 |
| dictionary/search/english-15 | 15 | 620.68 ± 2.9% | not timed | not timed | 593.44 ± 1.6% | 0.56 ± 27.0% | not timed | not timed | 618.21 ± 2.7% | | 1.00 | 1.05 | 1115.04 |
| folly/awyer-inn-busted | 1 | 34373.27 ± 35.9% | not timed | not timed | 156.71 ± 12.8% | 67.19 ± 73.8% | not timed | not timed | 34595.32 ± 11.7% | | 0.99 | 219.35 | 511.59 |
| folly/literal-never-match-rare | 0 | 82106.82 ± 37.6% | not timed | not timed | 64842.52 ± 0.6% | 87139.39 ± 1.3% | not timed | not timed | 82210.33 ± 1.1% | | 1.00 | 1.27 | 0.94 |
| folly/literal-never-match-frequent | 0 | 68700.81 ± 12.1% | not timed | not timed | 63173.63 ± 1.2% | 2873.66 ± 2.3% | not timed | not timed | 68475.47 ± 2.9% | | 1.00 | 1.09 | 23.91 |
| folly/literal-never-match-tricksy | 1 | 38357.28 ± 2.4% | not timed | not timed | 8364.23 ± 12.0% | 3572.32 ± 10.8% | not timed | not timed | 38743.08 ± 0.3% | | 0.99 | 4.59 | 10.74 |
| grep/every-line | 239963 | 1734.03 ± 4.6% | not timed | not timed | 1214.38 ± 6.4% | 532.51 ± 20.7% | not timed | not timed | 1733.66 ± 3.0% | | 1.00 | 1.43 | 3.26 |
| grep/long-words-ascii | 5073 | 705.79 ± 24.4% | not timed | not timed | 593.68 ± 5.6% | 63.67 ± 6.4% | not timed | not timed | 699.53 ± 6.7% | | 1.01 | 1.19 | 11.09 |
| imported/leipzig/twain | 811 | 74612.45 ± 4.3% | not timed | not timed | 59177.42 ± 3.6% | 14688.23 ± 7.5% | not timed | not timed | 74436.24 ± 9.6% | | 1.00 | 1.26 | 5.08 |
| imported/leipzig/twain-insensitive | 965 | 21697.16 ± 1.4% | not timed | not timed | 16932.74 ± 1.8% | 64.32 ± 2.6% | not timed | not timed | 21844.94 ± 6.5% | | 0.99 | 1.28 | 337.32 |
| imported/leipzig/shing | 1540 | 40044.27 ± 5.0% | not timed | not timed | 26995.32 ± 3.4% | 50.31 ± 11.0% | not timed | not timed | 40478.14 ± 35.2% | | 0.99 | 1.48 | 795.95 |
| imported/leipzig/huck-saw | 262 | 33279.16 ± 3.1% | not timed | not timed | 23161.70 ± 9.0% | 51.19 ± 3.7% | not timed | not timed | 33270.76 ± 3.3% | | 1.00 | 1.44 | 650.05 |
| imported/leipzig/word-ending-nn | 262 | 687.70 ± 2.6% | not timed | not timed | 687.15 ± 9.0% | 38.35 ± 1.8% | not timed | not timed | 687.69 ± 4.4% | | 1.00 | 1.00 | 17.93 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 13943.79 ± 3.6% | not timed | not timed | 5252.48 ± 2.7% | 14.79 ± 4.4% | not timed | not timed | 13974.75 ± 3.3% | | 1.00 | 2.65 | 942.61 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 27050.06 ± 6.6% | not timed | not timed | 20944.59 ± 5.4% | 28.45 ± 7.5% | not timed | not timed | 26675.32 ± 12.1% | | 1.01 | 1.29 | 950.89 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 6344.12 ± 2.2% | not timed | not timed | 1103.65 ± 2.9% | 17.60 ± 2.5% | not timed | not timed | 6447.10 ± 3.7% | | 0.98 | 5.75 | 360.55 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 23164.56 ± 57.8% | not timed | not timed | 691.05 ± 3.7% | 18.06 ± 19.5% | not timed | not timed | 23127.87 ± 1.8% | | 1.00 | 33.52 | 1282.75 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 21618.66 ± 19.8% | not timed | not timed | 687.26 ± 25.1% | 15.81 ± 3.3% | not timed | not timed | 21430.76 ± 4.3% | | 1.01 | 31.46 | 1367.65 |
| imported/leipzig/tom-river | 2 | 15975.32 ± 14.3% | not timed | not timed | 16851.11 ± 33.6% | 50.07 ± 19.4% | not timed | not timed | 15910.05 ± 7.3% | | 1.00 | 0.95 | 319.08 |
| imported/leipzig/ing | 78424 | 681.88 ± 0.9% | not timed | not timed | 645.08 ± 0.9% | 41.15 ± 5.2% | not timed | not timed | 684.30 ± 0.8% | | 1.00 | 1.06 | 16.57 |
| imported/leipzig/ing-whitespace | 55248 | 2263.09 ± 10.0% | not timed | not timed | 2647.38 ± 4.1% | 31.24 ± 5.9% | not timed | not timed | 2259.78 ± 3.3% | | 1.00 | 0.85 | 72.45 |
| imported/leipzig/awyer-inn | 209 | 12383.23 ± 43.5% | not timed | not timed | 16987.01 ± 9.3% | 33.27 ± 1.2% | not timed | not timed | 12473.12 ± 2.3% | | 0.99 | 0.73 | 372.15 |
| imported/leipzig/quotes-bounded | 8886 | 2716.45 ± 4.5% | not timed | not timed | 3705.70 ± 7.8% | 54.99 ± 3.2% | not timed | not timed | 2700.22 ± 27.1% | | 1.01 | 0.73 | 49.40 |
| imported/leipzig/non-ascii-alternate | 2 | 61738.92 ± 5.5% | not timed | not timed | 23279.87 ± 5.5% | 79.57 ± 16.6% | not timed | not timed | 60655.81 ± 21.4% | | 1.02 | 2.65 | 775.88 |
| imported/leipzig/math-symbols | 69 | 4165.79 ± 1.8% | not timed | not timed | 695.82 ± 2.3% | 54.02 ± 2.6% | not timed | not timed | 4150.35 ± 4.9% | | 1.00 | 5.99 | 77.12 |
| imported/leipzig/bounded-strings-ending-z | 0 | 696.82 ± 4.6% | not timed | not timed | 683.84 ± 4.4% | 36.19 ± 11.2% | not timed | not timed | 690.34 ± 5.5% | | 1.01 | 1.02 | 19.26 |
| imported/lh3lh3-reb/uri | 17549 | 1256.61 ± 28.0% | not timed | not timed | 1441.12 ± 6.9% | 39.00 ± 6.5% | not timed | not timed | 1263.54 ± 3.2% | | 0.99 | 0.87 | 32.22 |
| imported/lh3lh3-reb/email | 15057 | 1961.96 ± 13.4% | not timed | not timed | 1327.30 ± 34.3% | 41.37 ± 9.7% | not timed | not timed | 1948.25 ± 2.6% | | 1.01 | 1.48 | 47.43 |
| imported/lh3lh3-reb/date | 668 | 1487.39 ± 10.5% | not timed | not timed | 1251.14 ± 8.3% | 67.59 ± 10.0% | not timed | not timed | 1501.56 ± 4.1% | | 0.99 | 1.19 | 22.01 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 911.83 ± 3.5% | not timed | not timed | 515.15 ± 27.0% | 21.60 ± 5.8% | not timed | not timed | 886.47 ± 23.9% | | 1.03 | 1.77 | 42.21 |
| imported/mariomka/email | 92 | 47804.64 ± 11.9% | not timed | not timed | 72019.66 ± 1.2% | 49.48 ± 5.1% | not timed | not timed | 48523.74 ± 2.2% | | 0.99 | 0.66 | 966.21 |
| imported/mariomka/uri | 5301 | 8259.21 ± 3.5% | not timed | not timed | 8988.06 ± 5.0% | 50.21 ± 5.4% | not timed | not timed | 8310.40 ± 4.4% | | 0.99 | 0.92 | 164.48 |
| imported/mariomka/ip | 5 | 2921.77 ± 3.4% | not timed | not timed | 2859.17 ± 5.8% | 32.53 ± 6.6% | not timed | not timed | 2940.39 ± 4.5% | | 0.99 | 1.02 | 89.83 |
| imported/rsc/no-exponential | 0 | 1124.31 ± 9.8% | not timed | not timed | 713.20 ± 5.1% | 35.37 ± 4.4% | not timed | not timed | 1132.54 ± 19.0% | | 0.99 | 1.58 | 31.79 |
| imported/rsc/literal | 1 | 4118.90 ± 14.4% | not timed | not timed | 3067.05 ± 5.6% | 344.18 ± 7.1% | not timed | not timed | 4065.04 ± 28.6% | | 1.01 | 1.34 | 11.97 |
| imported/rsc/not-literal | 2 | 1592.27 ± 5.8% | not timed | not timed | 1387.54 ± 6.3% | 76.53 ± 3.3% | not timed | not timed | 1613.98 ± 8.1% | | 0.99 | 1.15 | 20.81 |
| imported/rsc/match-class | 1 | 3014.53 ± 10.5% | not timed | not timed | 2991.26 ± 1.5% | 94.85 ± 4.2% | not timed | not timed | 3058.32 ± 2.7% | | 0.99 | 1.01 | 31.78 |
| imported/rsc/match-class-in-range | 1 | 3071.20 ± 3.2% | not timed | not timed | 4692.46 ± 4.0% | 98.90 ± 10.2% | not timed | not timed | 3032.09 ± 10.8% | | 1.01 | 0.65 | 31.06 |
| imported/rsc/match-class-unicode | 1 | 665.73 ± 54.0% | not timed | not timed | 624.24 ± 22.6% | 109.92 ± 113.6% | not timed | not timed | 653.40 ± 21.0% | | 1.02 | 1.07 | 6.06 |
| imported/rsc/anchored-literal-short-non-match | 0 | 2142.38 ± 9.6% | not timed | not timed | 1702.03 ± 3.6% | 436.08 ± 2.0% | not timed | not timed | 2120.36 ± 3.7% | | 1.01 | 1.26 | 4.91 |
| imported/rsc/anchored-literal-long-non-match | 0 | 32295.14 ± 72.7% | not timed | not timed | 25387.31 ± 3.2% | 6470.49 ± 78.7% | not timed | not timed | 32166.48 ± 5.6% | | 1.00 | 1.27 | 4.99 |
| imported/rsc/anchored-literal-short-match | 4 | 1099.21 ± 112.0% | not timed | not timed | 929.56 ± 11.2% | 147.77 ± 23.8% | not timed | not timed | 1059.42 ± 20.9% | | 1.04 | 1.18 | 7.44 |
| imported/rsc/anchored-literal-long-match | 4 | 17319.51 ± 2.9% | not timed | not timed | 14272.19 ± 2.6% | 2161.81 ± 17.2% | not timed | not timed | 17238.11 ± 3.7% | | 1.00 | 1.21 | 8.01 |
| imported/rsc/one-pass-short | 17 | 775.19 ± 3.5% | not timed | not timed | 427.95 ± 2.8% | 49.14 ± 35.8% | not timed | not timed | 850.81 ± 6.1% | | 0.91 | 1.81 | 15.78 |
| imported/rsc/one-pass-short-not | 17 | 440.90 ± 10.4% | not timed | not timed | 471.83 ± 6.9% | 44.15 ± 30.2% | not timed | not timed | 451.50 ± 8.8% | | 0.98 | 0.93 | 9.99 |
| imported/rsc/one-pass-long-prefix | 26 | 762.56 ± 57.2% | not timed | not timed | 490.41 ± 20.9% | 171.83 ± 15.6% | not timed | not timed | 733.93 ± 35.6% | | 1.04 | 1.55 | 4.44 |
| imported/rsc/one-pass-long-prefix-not | 26 | 766.05 ± 5.6% | not timed | not timed | 482.65 ± 18.6% | 107.39 ± 12.7% | not timed | not timed | 751.10 ± 25.7% | | 1.02 | 1.59 | 7.13 |
| imported/rsc/long-needle1 | 31 | 85097.86 ± 3.1% | not timed | not timed | 66257.18 ± 14.5% | 5.79 ± 7.8% | not timed | not timed | 85746.95 ± 2.4% | | 0.99 | 1.28 | 14708.40 |
| imported/rsc/long-needle2 | 31 | 87565.40 ± 8.9% | not timed | not timed | 349.43 ± 6.3% | 5.95 ± 4.7% | not timed | not timed | 87716.80 ± 8.3% | | 1.00 | 250.59 | 14713.45 |
| imported/rsc/easy0-32 | 26 | 2815.94 ± 6.9% | not timed | not timed | 2783.38 ± 2.2% | 219.76 ± 17.8% | not timed | not timed | 2791.51 ± 6.0% | | 1.01 | 1.01 | 12.81 |
| imported/rsc/easy0-1k | 26 | 32248.29 ± 25.3% | not timed | not timed | 30722.55 ± 5.6% | 3493.43 ± 27.9% | not timed | not timed | 32970.51 ± 5.5% | | 0.98 | 1.05 | 9.23 |
| imported/rsc/easy0-32k | 26 | 80979.91 ± 3.8% | not timed | not timed | 63191.50 ± 1.5% | 38307.56 ± 24.6% | not timed | not timed | 80284.09 ± 0.8% | | 1.01 | 1.28 | 2.11 |
| imported/rsc/easy0-1mb | 26 | 95544.09 ± 5.2% | not timed | not timed | 65077.66 ± 6.9% | 99041.03 ± 7.0% | not timed | not timed | 94897.20 ± 5.6% | | 1.01 | 1.47 | 0.96 |
| imported/rsc/easy1-32 | 19 | 1193.56 ± 2.0% | not timed | not timed | 1307.44 ± 4.0% | 212.92 ± 9.8% | not timed | not timed | 1220.70 ± 5.3% | | 0.98 | 0.91 | 5.61 |
| imported/rsc/easy1-1k | 19 | 24068.73 ± 7.8% | not timed | not timed | 26427.41 ± 7.0% | 3630.59 ± 9.3% | not timed | not timed | 24384.13 ± 3.3% | | 0.99 | 0.91 | 6.63 |
| imported/rsc/easy1-32k | 19 | 777465.41 ± 6.0% | not timed | not timed | 798026.63 ± 2.0% | 42177.23 ± 23.7% | not timed | not timed | 793630.07 ± 1.9% | | 0.98 | 0.97 | 18.43 |
| imported/rsc/easy1-1mb | 19 | 24837241.91 ± 41.5% | not timed | not timed | 25332817.38 ± 10.7% | 95077.16 ± 50.5% | not timed | not timed | 25173532.53 ± 10.9% | | 0.99 | 0.98 | 261.23 |
| imported/rsc/medium-32 | 27 | 1125.60 ± 7.3% | not timed | not timed | 1163.76 ± 3.0% | 114.14 ± 9.2% | not timed | not timed | 1114.12 ± 2.5% | | 1.01 | 0.97 | 9.86 |
| imported/rsc/medium-1k | 27 | 20185.07 ± 29.7% | not timed | not timed | 20926.85 ± 8.6% | 113.92 ± 38.5% | not timed | not timed | 20118.87 ± 0.7% | | 1.00 | 0.96 | 177.19 |
| imported/rsc/medium-32k | 27 | 637191.67 ± 8.2% | not timed | not timed | 656269.94 ± 8.0% | 78.91 ± 38.2% | not timed | not timed | 625155.69 ± 5.3% | | 1.02 | 0.97 | 8075.30 |
| imported/rsc/medium-1mb | 27 | 20062919.45 ± 3.0% | not timed | not timed | 19797575.48 ± 3.0% | 77.13 ± 8.9% | not timed | not timed | 20021396.38 ± 15.7% | | 1.00 | 1.01 | 260128.95 |
| imported/rsc/hard-32 | 58 | 556.45 ± 10.4% | not timed | not timed | 522.48 ± 9.1% | 73.74 ± 9.9% | not timed | not timed | 536.02 ± 7.6% | | 1.04 | 1.07 | 7.55 |
| imported/rsc/hard-1k | 27 | 19256.81 ± 7.3% | not timed | not timed | 18539.41 ± 6.1% | 59.68 ± 6.3% | not timed | not timed | 19070.35 ± 4.9% | | 1.01 | 1.04 | 322.67 |
| imported/rsc/hard-32k | 27 | 611253.63 ± 7.8% | not timed | not timed | 646722.34 ± 50.7% | 48.66 ± 1.9% | not timed | not timed | 597983.75 ± 4.8% | | 1.02 | 0.95 | 12562.24 |
| imported/rsc/hard-1mb | 51 | 11147661.72 ± 2.7% | not timed | not timed | 10796552.23 ± 0.5% | 48.59 ± 2.3% | not timed | not timed | 11172977.59 ± 2.7% | | 1.00 | 1.03 | 229413.51 |
| imported/rsc/reallyhard0-32 | 58 | 358.79 ± 44.2% | not timed | not timed | 327.89 ± 6.0% | 73.58 ± 4.4% | not timed | not timed | 378.65 ± 8.0% | | 0.95 | 1.09 | 4.88 |
| imported/rsc/reallyhard0-1k | 27 | 691.69 ± 5.9% | not timed | not timed | 694.88 ± 46.0% | 61.21 ± 59.9% | not timed | not timed | 696.60 ± 14.6% | | 0.99 | 1.00 | 11.30 |
| imported/rsc/reallyhard0-32k | 27 | 708.23 ± 2.1% | not timed | not timed | 711.09 ± 2.6% | 48.69 ± 1.1% | not timed | not timed | 713.75 ± 1.2% | | 0.99 | 1.00 | 14.55 |
| imported/rsc/reallyhard0-1mb | 51 | 706.72 ± 6.3% | not timed | not timed | 710.43 ± 1.0% | 48.36 ± 1.4% | not timed | not timed | 714.31 ± 0.7% | | 0.99 | 0.99 | 14.61 |
| imported/rsc/reallyreallyhard0-32 | 47 | 426.61 ± 3.6% | not timed | not timed | 251.55 ± 17.7% | 93.80 ± 31.8% | not timed | not timed | 443.33 ± 10.8% | | 0.96 | 1.70 | 4.55 |
| imported/rsc/reallyreallyhard0-1k | 16 | 10797.21 ± 4.3% | not timed | not timed | 10787.13 ± 2.5% | 49.99 ± 2.3% | not timed | not timed | 10809.46 ± 21.4% | | 1.00 | 1.00 | 215.97 |
| imported/rsc/reallyreallyhard0-32k | 16 | 73129.30 ± 2.5% | not timed | not timed | 57372.47 ± 2.3% | 38.74 ± 1.6% | not timed | not timed | 72346.95 ± 2.2% | | 1.01 | 1.27 | 1887.65 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 83849.93 ± 6.3% | not timed | not timed | 65377.80 ± 28.3% | 39.64 ± 6.0% | not timed | not timed | 84370.67 ± 2.2% | | 0.99 | 1.28 | 2115.51 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 394.29 ± 13.0% | not timed | not timed | 269.69 ± 2.5% | 90.97 ± 5.9% | not timed | not timed | 420.07 ± 4.2% | | 0.94 | 1.46 | 4.33 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 8616.03 ± 12.2% | not timed | not timed | 10640.47 ± 0.9% | 49.52 ± 7.5% | not timed | not timed | 8602.77 ± 1.8% | | 1.00 | 0.81 | 173.98 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 66676.09 ± 3.2% | not timed | not timed | 55752.56 ± 4.3% | 39.07 ± 1.0% | not timed | not timed | 68005.17 ± 3.7% | | 0.98 | 1.20 | 1706.52 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 81270.63 ± 7.2% | not timed | not timed | 64187.29 ± 2.1% | 39.22 ± 5.1% | not timed | not timed | 81950.81 ± 1.3% | | 0.99 | 1.27 | 2072.04 |
| imported/sherlock/name-sherlock | 776 | 67367.13 ± 7.5% | not timed | not timed | 51647.30 ± 4.1% | 17004.91 ± 14.7% | not timed | not timed | 66439.36 ± 9.1% | | 1.01 | 1.30 | 3.96 |
| imported/sherlock/name-holmes | 2766 | 42213.46 ± 6.0% | not timed | not timed | 37488.14 ± 4.4% | 5368.39 ± 4.8% | not timed | not timed | 42909.03 ± 10.0% | | 0.98 | 1.13 | 7.86 |
| imported/sherlock/name-sherlock-holmes | 1365 | 66627.95 ± 69.8% | not timed | not timed | 49796.27 ± 15.9% | 11063.37 ± 339.1% | not timed | not timed | 63512.92 ± 39.6% | | 1.05 | 1.34 | 6.02 |
| imported/sherlock/name-sherlock-casei | 816 | 66286.16 ± 1.4% | not timed | not timed | 14360.93 ± 4.3% | 51.94 ± 2.1% | not timed | not timed | 66367.65 ± 2.8% | | 1.00 | 4.62 | 1276.17 |
| imported/sherlock/name-holmes-casei | 2802 | 32846.87 ± 4.8% | not timed | not timed | 8553.10 ± 2.8% | 63.38 ± 5.0% | not timed | not timed | 33026.33 ± 3.7% | | 0.99 | 3.84 | 518.28 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 53891.71 ± 2.2% | not timed | not timed | 13715.14 ± 2.9% | 47.57 ± 7.5% | not timed | not timed | 53856.89 ± 51.6% | | 1.00 | 3.93 | 1132.78 |
| imported/sherlock/name-whitespace | 1461 | 36099.44 ± 6.5% | not timed | not timed | 37544.31 ± 2.2% | 11474.18 ± 24.5% | not timed | not timed | 37277.49 ± 6.8% | | 0.97 | 0.96 | 3.15 |
| imported/sherlock/name-alt1 | 1142 | 40963.67 ± 80.9% | not timed | not timed | 44135.45 ± 2.2% | 6431.24 ± 21.6% | not timed | not timed | 40853.20 ± 39.9% | | 1.00 | 0.93 | 6.37 |
| imported/sherlock/name-alt2 | 3542 | 23227.38 ± 2.7% | not timed | not timed | 12066.79 ± 2.4% | 53.80 ± 12.4% | not timed | not timed | 23517.20 ± 1.9% | | 0.99 | 1.92 | 431.71 |
| imported/sherlock/name-alt3 | 4507 | 14991.78 ± 1.1% | not timed | not timed | 11226.44 ± 2.3% | 16.74 ± 5.5% | not timed | not timed | 14886.77 ± 3.5% | | 1.01 | 1.34 | 895.50 |
| imported/sherlock/name-alt3-casei | 4593 | 2455.02 ± 71.9% | not timed | not timed | 1648.22 ± 2.7% | 10.39 ± 6.3% | not timed | not timed | 2508.87 ± 15.8% | | 0.98 | 1.49 | 236.28 |
| imported/sherlock/name-alt4 | 3686 | 12108.06 ± 5.4% | not timed | not timed | 9343.75 ± 60.3% | 53.25 ± 9.3% | not timed | not timed | 11867.03 ± 17.9% | | 1.02 | 1.30 | 227.39 |
| imported/sherlock/name-alt4-casei | 4254 | 6852.06 ± 7.5% | not timed | not timed | 4971.11 ± 1.7% | 31.11 ± 56.1% | not timed | not timed | 6818.72 ± 1.7% | | 1.00 | 1.38 | 220.29 |
| imported/sherlock/name-alt5 | 4028 | 18650.85 ± 2.2% | not timed | not timed | 11499.61 ± 3.3% | 37.26 ± 1.3% | not timed | not timed | 18666.65 ± 2.5% | | 1.00 | 1.62 | 500.58 |
| imported/sherlock/name-alt5-casei | 4104 | 9124.41 ± 9.4% | not timed | not timed | 3663.22 ± 2.4% | 22.82 ± 9.5% | not timed | not timed | 9067.37 ± 3.9% | | 1.01 | 2.49 | 399.89 |
| imported/sherlock/no-match-uncommon | 0 | 88644.07 ± 1.8% | not timed | not timed | 85434.56 ± 2.1% | 77422.94 ± 12.5% | not timed | not timed | 88859.21 ± 3.3% | | 1.00 | 1.04 | 1.14 |
| imported/sherlock/no-match-common | 0 | 88584.07 ± 2.3% | not timed | not timed | 85834.09 ± 4.5% | 2343.45 ± 1.8% | not timed | not timed | 88553.72 ± 1.3% | | 1.00 | 1.03 | 37.80 |
| imported/sherlock/no-match-really-common | 0 | 72602.41 ± 0.3% | not timed | not timed | 65973.26 ± 4.6% | 2341.95 ± 2.7% | not timed | not timed | 72758.20 ± 1.9% | | 1.00 | 1.10 | 31.00 |
| imported/sherlock/the-lower | 21654 | 3901.09 ± 4.6% | not timed | not timed | 3873.95 ± 2.0% | 355.76 ± 14.0% | not timed | not timed | 3900.96 ± 2.3% | | 1.00 | 1.01 | 10.97 |
| imported/sherlock/the-upper | 2223 | 29841.34 ± 25.2% | not timed | not timed | 32359.94 ± 13.6% | 4385.75 ± 28.1% | not timed | not timed | 31016.79 ± 5.8% | | 0.96 | 0.92 | 6.80 |
| imported/sherlock/the-casei | 23961 | 3566.03 ± 1.8% | not timed | not timed | 1700.83 ± 4.9% | 59.37 ± 69.1% | not timed | not timed | 3516.02 ± 29.3% | | 1.01 | 2.10 | 60.07 |
| imported/sherlock/everything-greedy | 581881 | 368.72 ± 8.9% | not timed | not timed | 221.09 ± 2.6% | 46.98 ± 56.3% | not timed | not timed | 366.34 ± 6.5% | | 1.01 | 1.67 | 7.85 |
| imported/sherlock/everything-greedy-nl | 594933 | 598.68 ± 9.6% | not timed | not timed | 292.21 ± 2.0% | 53.95 ± 22.6% | not timed | not timed | 598.92 ± 1.4% | | 1.00 | 2.05 | 11.10 |
| imported/sherlock/letters | 447175 | 86.93 ± 47.5% | not timed | not timed | 42.30 ± 49.2% | 7.40 ± 14.5% | not timed | not timed | 87.91 ± 17.0% | | 0.99 | 2.06 | 11.75 |
| imported/sherlock/letters-upper | 14180 | 531.54 ± 1.4% | not timed | not timed | 436.92 ± 8.8% | 39.07 ± 15.0% | not timed | not timed | 531.55 ± 1.4% | | 1.00 | 1.22 | 13.60 |
| imported/sherlock/letters-lower | 432995 | 89.91 ± 7.8% | not timed | not timed | 43.13 ± 56.5% | 10.42 ± 51.6% | not timed | not timed | 91.51 ± 19.0% | | 0.98 | 2.08 | 8.63 |
| imported/sherlock/words | 447639 | 152.38 ± 7.7% | not timed | not timed | 103.17 ± 2.0% | 21.05 ± 25.5% | not timed | not timed | 152.73 ± 17.9% | | 1.00 | 1.48 | 7.24 |
| imported/sherlock/before-holmes | 4073 | 17134.17 ± 15.1% | not timed | not timed | 16177.55 ± 7.3% | 36.92 ± 4.3% | not timed | not timed | 17383.94 ± 1.1% | | 0.99 | 1.06 | 464.09 |
| imported/sherlock/before-after-holmes | 2593 | 16700.98 ± 2.2% | not timed | not timed | 19052.10 ± 2.1% | 36.86 ± 11.6% | not timed | not timed | 16776.99 ± 2.4% | | 1.00 | 0.88 | 453.08 |
| imported/sherlock/holmes-cochar-watson | 150 | 11777.98 ± 2.3% | not timed | not timed | 8674.12 ± 8.3% | 52.56 ± 2.8% | not timed | not timed | 11827.80 ± 42.5% | | 1.00 | 1.36 | 224.10 |
| imported/sherlock/holmes-coword-watson | 14309 | 1498.87 ± 2.7% | not timed | not timed | 1480.84 ± 2.9% | 11.09 ± 2.6% | not timed | not timed | 1495.44 ± 2.4% | | 1.00 | 1.01 | 135.10 |
| imported/sherlock/quotes | 14437 | 1792.69 ± 56.0% | not timed | not timed | 2839.96 ± 22.8% | 53.39 ± 9.9% | not timed | not timed | 1798.01 ± 61.1% | | 1.00 | 0.63 | 33.58 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 45923.35 ± 14.8% | not timed | not timed | 40912.73 ± 2.2% | 59.76 ± 0.9% | not timed | not timed | 45231.31 ± 2.3% | | 1.02 | 1.12 | 768.50 |
| imported/sherlock/word-ending-n | 35297 | 553.27 ± 2.8% | not timed | not timed | 475.33 ± 2.1% | 37.60 ± 69.3% | not timed | not timed | 557.22 ± 6.8% | | 0.99 | 1.16 | 14.71 |
| imported/sherlock/repeated-class-negation | 2130 | 21275.71 ± 9.9% | not timed | not timed | 22390.96 ± 32.9% | 15.39 ± 24.1% | not timed | not timed | 21564.79 ± 15.6% | | 0.99 | 0.95 | 1382.41 |
| imported/sherlock/ing-suffix | 20547 | 684.08 ± 13.1% | not timed | not timed | 607.17 ± 5.3% | 43.43 ± 1.2% | not timed | not timed | 683.88 ± 5.0% | | 1.00 | 1.13 | 15.75 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 2100.25 ± 2.4% | not timed | not timed | 3552.52 ± 1.8% | 31.83 ± 34.0% | not timed | not timed | 2101.81 ± 4.8% | | 1.00 | 0.59 | 65.98 |
| opt/accelerate/whole-line | 239963 | 653.36 ± 2.8% | not timed | not timed | 495.45 ± 2.2% | 124.49 ± 23.9% | not timed | not timed | 650.24 ± 7.4% | | 1.00 | 1.32 | 5.25 |
| opt/accelerate/non-dna | 16745 | 584.78 ± 3.7% | not timed | not timed | 561.20 ± 2.2% | 45.78 ± 34.0% | not timed | not timed | 587.49 ± 0.6% | | 1.00 | 1.04 | 12.77 |
| opt/backtrack/words-english | 40536 | 183.84 ± 3.7% | not timed | not timed | 140.60 ± 46.5% | 29.92 ± 12.1% | not timed | not timed | 179.79 ± 15.2% | | 1.02 | 1.31 | 6.14 |
| opt/fixed-length/too-small-ascii | 0 | 1695.27 ± 3.4% | not timed | not timed | 1122.09 ± 4.3% | 164.91 ± 8.2% | not timed | not timed | 1713.73 ± 4.4% | | 0.99 | 1.51 | 10.28 |
| opt/fixed-length/too-big-ascii | 0 | 14497.08 ± 41.0% | not timed | not timed | 7720.37 ± 67.2% | 204.04 ± 61.5% | not timed | not timed | 14639.08 ± 22.5% | | 0.99 | 1.88 | 71.05 |
| opt/fixed-length/go33484-1 | 0 | 3226440.05 ± 4.3% | not timed | not timed | 1621939.24 ± 2.9% | 121479.87 ± 6.5% | not timed | not timed | 3259456.50 ± 1.4% | | 0.99 | 1.99 | 26.56 |
| opt/fixed-length/go33484-2 | 0 | 3257402.92 ± 3.3% | not timed | not timed | 1665429.80 ± 2.2% | 44332.90 ± 1.9% | not timed | not timed | 3300947.79 ± 5.9% | | 0.99 | 1.96 | 73.48 |
| opt/fixed-length/go33484-3 | 0 | 300896.08 ± 5.8% | not timed | not timed | 169266.15 ± 70.6% | 1194.21 ± 13.4% | not timed | not timed | 294298.90 ± 11.8% | | 1.02 | 1.78 | 251.96 |
| opt/literal-alt/one-pattern | 1 | 726.49 ± 6.6% | not timed | not timed | 695.07 ± 1.7% | 0.62 ± 1.1% | not timed | not timed | 752.59 ± 0.7% | | 0.97 | 1.05 | 1176.59 |
| opt/onepass/fn-predicate | 916 | 583.43 ± 12.8% | not timed | not timed | 513.02 ± 2.7% | 288.34 ± 13.3% | not timed | not timed | 584.25 ± 4.2% | | 1.00 | 1.14 | 2.02 |
| opt/onepass/first-three-words-english | 35128 | 236.43 ± 3.8% | not timed | not timed | 299.63 ± 11.6% | 113.92 ± 9.6% | not timed | not timed | 228.86 ± 9.3% | | 1.03 | 0.79 | 2.08 |
| opt/prefilter/literal-english | 1 | 88019.35 ± 2.7% | not timed | not timed | 67555.73 ± 1.7% | 34937.74 ± 1.9% | not timed | not timed | 87991.00 ± 6.0% | | 1.00 | 1.30 | 2.52 |
| opt/prefilter/literal-casei-english | 1 | 68551.21 ± 1.2% | not timed | not timed | 17910.95 ± 2.8% | 51.72 ± 4.1% | not timed | not timed | 67922.11 ± 2.3% | | 1.01 | 3.83 | 1325.32 |
| opt/prefilter/literal-russian | 1 | 88360.55 ± 1.3% | not timed | not timed | 67070.09 ± 1.0% | 4100.66 ± 2.0% | not timed | not timed | 89253.06 ± 1.6% | | 0.99 | 1.32 | 21.55 |
| opt/prefilter/literal-casei-russian | 1 | 36146.66 ± 5.4% | not timed | not timed | 13114.03 ± 4.4% | 57.52 ± 5.5% | not timed | not timed | 36437.02 ± 3.3% | | 0.99 | 2.76 | 628.38 |
| opt/prefilter/rust-functions | 948 | 20541.12 ± 3.6% | not timed | not timed | 16430.13 ± 5.7% | 2395.25 ± 33.0% | not timed | not timed | 20642.10 ± 22.6% | | 1.00 | 1.25 | 8.58 |
| opt/reverse-anchored/word-end | 1 | 52894025.49 ± 12.3% | not timed | not timed | 37952598.24 ± 11.5% | 82.67 ± 42.6% | not timed | not timed | 50957605.61 ± 4.6% | | 1.04 | 1.39 | 639782.68 |
| opt/reverse-inner/holmes | 2593 | 17134.65 ± 4.2% | not timed | not timed | 20075.66 ± 4.6% | 37.08 ± 3.2% | not timed | not timed | 17324.41 ± 1.4% | | 0.99 | 0.85 | 462.08 |
| opt/reverse-inner/email | 47 | 93859.65 ± 5.6% | not timed | not timed | 103897.13 ± 7.2% | 48.32 ± 26.6% | not timed | not timed | 93865.67 ± 11.3% | | 1.00 | 0.90 | 1942.54 |
| opt/reverse-inner/factored-prefix | 3542 | 695.45 ± 2.3% | not timed | not timed | 678.11 ± 3.4% | 18.03 ± 0.9% | not timed | not timed | 691.60 ± 3.3% | | 1.01 | 1.03 | 38.58 |
| opt/reverse-inner/no-quadratic-backward | 0 | 32630.23 ± 11.7% | not timed | not timed | 707.99 ± 12.6% | 120.29 ± 1.7% | not timed | not timed | 32773.21 ± 45.3% | | 1.00 | 46.09 | 271.27 |
| opt/reverse-inner/no-quadratic-forward | 0 | 838.38 ± 4.0% | not timed | not timed | 332.16 ± 2.9% | 32.38 ± 2.1% | not timed | not timed | 830.27 ± 1.5% | | 1.01 | 2.52 | 25.89 |
| opt/reverse-suffix/holmes | 4073 | 17180.21 ± 4.1% | not timed | not timed | 16349.70 ± 3.3% | 35.14 ± 2.7% | not timed | not timed | 17292.34 ± 4.2% | | 0.99 | 1.05 | 488.95 |
| opt/reverse-suffix/no-quadratic | 0 | 32638.56 ± 3.6% | not timed | not timed | 711.17 ± 47.6% | 120.73 ± 3.1% | not timed | not timed | 32461.70 ± 19.4% | | 1.01 | 45.89 | 270.34 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 263.12 ± 2.0% | not timed | not timed | 270.63 ± 1.4% | 23.17 ± 15.2% | not timed | not timed | 266.56 ± 3.0% | | 0.99 | 0.97 | 11.36 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 259.88 ± 3.4% | not timed | not timed | 259.48 ± 3.1% | 23.24 ± 7.6% | not timed | not timed | 266.12 ± 16.9% | | 0.98 | 1.00 | 11.18 |
| reported/i1095-word-repetition/unicode-search | 512 | 342.00 ± 12.7% | not timed | not timed | 0.80 ± 1.3% | 167.20 ± 9.8% | not timed | not timed | 341.80 ± 12.8% | | 1.00 | 429.52 | 2.05 |
| reported/i1095-word-repetition/ascii-search | 256 | 374.34 ± 7.6% | not timed | not timed | 362.43 ± 34.3% | 155.91 ± 26.4% | not timed | not timed | 375.44 ± 1.3% | | 1.00 | 1.03 | 2.40 |
| reported/i13-subset-regex/original-ascii | 4094 | 14368.37 ± 13.9% | not timed | not timed | 5461.33 ± 1.5% | 15.28 ± 7.3% | not timed | not timed | 14203.58 ± 50.5% | | 1.01 | 2.63 | 940.17 |
| reported/i13-subset-regex/original-unicode | 4094 | 14299.53 ± 9.1% | not timed | not timed | 288.75 ± 32.3% | 14.84 ± 6.1% | not timed | not timed | 14222.08 ± 2.0% | | 1.01 | 49.52 | 963.84 |
| reported/i13-subset-regex/big-ascii | 1955 | 13202.08 ± 5.0% | not timed | not timed | 75.39 ± 9.1% | 13.10 ± 4.7% | not timed | not timed | 13299.56 ± 7.6% | | 0.99 | 175.11 | 1007.53 |
| reported/i13-subset-regex/big-unicode | 1955 | 13027.24 ± 4.4% | not timed | not timed | 13.56 ± 57.2% | 12.92 ± 2.4% | not timed | not timed | 13229.55 ± 2.1% | | 0.98 | 961.04 | 1008.25 |
| reported/i13-subset-regex/huge-ascii | 55 | 12519.77 ± 9.4% | not timed | not timed | 13.46 ± 7.1% | 12.13 ± 5.6% | not timed | not timed | 12243.64 ± 13.7% | | 1.02 | 929.84 | 1031.71 |
| reported/i13-subset-regex/huge-unicode | 55 | 12011.73 ± 4.0% | not timed | not timed | 12.63 ± 5.1% | 11.99 ± 6.1% | not timed | not timed | 11891.05 ± 9.3% | | 1.01 | 950.69 | 1002.12 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 9.71 ± 2.1% | not timed | not timed | 12.87 ± 3.7% | 11.57 ± 8.5% | not timed | not timed | 9.70 ± 4.6% | | 1.00 | 0.75 | 0.84 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 9.84 ± 1.9% | not timed | not timed | 12.56 ± 2.8% | 12.14 ± 4.6% | not timed | not timed | 9.80 ± 5.0% | | 1.00 | 0.78 | 0.81 |
| reported/i787-keywords/ascii | 5674 | 632.30 ± 5.0% | not timed | not timed | 199.75 ± 23.4% | 9.81 ± 2.0% | not timed | not timed | 627.43 ± 11.1% | | 1.01 | 3.17 | 64.48 |
| reported/i787-keywords/opt-ascii | 5674 | 634.31 ± 1.8% | not timed | not timed | 328.12 ± 1.2% | 16.44 ± 18.0% | not timed | not timed | 642.51 ± 0.6% | | 0.99 | 1.93 | 38.58 |
| slow/quadratic-regex-1x | 100 | 9.85 ± 1.4% | not timed | not timed | 7.89 ± 11.5% | 0.07 ± 0.9% | not timed | not timed | 9.77 ± 0.9% | | 1.01 | 1.25 | 134.55 |
| slow/quadratic-regex-2x | 199 | 4.30 ± 1.2% | not timed | not timed | 3.77 ± 1.0% | 0.02 ± 1.4% | not timed | not timed | 4.29 ± 1.0% | | 1.00 | 1.14 | 224.96 |
| slow/quadratic-haystack-1x | 100 | 39.26 ± 28.2% | not timed | not timed | 16.13 ± 9.2% | 1.37 ± 30.7% | not timed | not timed | 39.93 ± 1.7% | | 0.98 | 2.43 | 28.72 |
| slow/quadratic-haystack-2x | 200 | 35.94 ± 11.8% | not timed | not timed | 6.97 ± 1.3% | 0.75 ± 2.8% | not timed | not timed | 36.14 ± 0.8% | | 0.99 | 5.16 | 47.85 |
| unicode/codepoints/any-one | 1112064 | 469.54 ± 9.2% | not timed | not timed | 338.10 ± 21.3% | 27.42 ± 15.4% | not timed | not timed | 476.34 ± 11.5% | | 0.99 | 1.39 | 17.12 |
| unicode/codepoints/any-all | 4382592 | 326.06 ± 2.1% | not timed | not timed | 322.68 ± 1.1% | 183.90 ± 1.8% | not timed | not timed | 324.95 ± 1.0% | | 1.00 | 1.01 | 1.77 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.36 ± 3.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 689.53 ± 1.3% | not timed | not timed | 689.67 ± 6.4% | 217.63 ± 2.8% | not timed | not timed | 691.69 ± 4.2% | | 1.00 | 1.00 | 3.17 |
| unicode/overlapping-words/ascii | 6156 | 56.99 ± 1.4% | not timed | not timed | 54.91 ± 2.0% | 5.90 ± 2.0% | not timed | not timed | 55.07 ± 2.7% | | 1.03 | 1.04 | 9.66 |
| unicode/overlapping-words/english | 6156 | 24.89 ± 2.0% | not timed | not timed | 5.01 ± 2.4% | 3.63 ± 1.5% | not timed | not timed | 24.18 ± 1.6% | | 1.03 | 4.97 | 6.85 |
| unicode/overlapping-words/russian | 5710 | 11.00 ± 6.0% | not timed | not timed | 4.77 ± 0.4% | 8.87 ± 9.6% | not timed | not timed | 10.95 ± 5.3% | | 1.00 | 2.31 | 1.24 |
| unicode/word/boundary-any-english | 450561 | 166.36 ± 0.7% | not timed | not timed | 104.58 ± 1.5% | 18.00 ± 12.2% | not timed | not timed | 167.10 ± 2.8% | | 1.00 | 1.59 | 9.24 |
| unicode/word/boundary-long-english | 3466 | 701.48 ± 2.4% | not timed | not timed | 685.09 ± 3.5% | 48.07 ± 3.6% | not timed | not timed | 704.55 ± 2.1% | | 1.00 | 1.02 | 14.59 |
| unicode/word/around-holmes-english | 27 | 80380.55 ± 1.9% | not timed | not timed | 63811.60 ± 2.1% | 33.92 ± 1.8% | not timed | not timed | 80886.47 ± 1.7% | | 0.99 | 1.26 | 2369.65 |
| wild/bibleref/long | 874 | 664.41 ± 29.8% | not timed | not timed | 672.30 ± 41.0% | 10.98 ± 17.1% | not timed | not timed | 672.27 ± 2.6% | | 0.99 | 0.99 | 60.54 |
| wild/bibleref/short | 30 | 36.00 ± 11.7% | not timed | not timed | 43.49 ± 57.8% | 22.16 ± 17.2% | not timed | not timed | 34.46 ± 19.2% | | 1.04 | 0.83 | 1.62 |
| wild/bibleref/line | 874 | 659.87 ± 2.3% | not timed | not timed | 314.80 ± 8.7% | 12.53 ± 3.9% | not timed | not timed | 655.10 ± 1.7% | | 1.01 | 2.10 | 52.68 |
| wild/caddy/caddy | 6 | 564.52 ± 13.4% | not timed | not timed | 335.50 ± 8.4% | 97.20 ± 55.2% | not timed | not timed | 607.02 ± 32.2% | | 0.93 | 1.68 | 5.81 |
| wild/dot-star-capture/rust-src-tools | 6 | 1982.06 ± 4.1% | not timed | not timed | 441.78 ± 2.7% | 21.66 ± 10.0% | not timed | not timed | 1964.54 ± 1.9% | | 1.01 | 4.49 | 91.49 |
| wild/ruff/noqa | 84 | 644.65 ± 3.0% | not timed | not timed | 639.03 ± 3.8% | 29.38 ± 3.6% | not timed | not timed | 635.85 ± 2.4% | | 1.01 | 1.01 | 21.94 |
| wild/ruff/unnecessary-coding-comment | 16 | 1284.00 ± 3.6% | not timed | not timed | 849.35 ± 4.9% | 174.58 ± 16.5% | not timed | not timed | 1284.91 ± 1.4% | | 1.00 | 1.51 | 7.35 |
| wild/ruff/string-quote-prefix | 2972 | 1940.30 ± 5.4% | not timed | not timed | 646.84 ± 0.8% | 423.18 ± 28.4% | not timed | not timed | 1933.71 ± 2.6% | | 1.00 | 3.00 | 4.59 |
| wild/ruff/space-around-operator | 1224378 | 305.81 ± 2.9% | not timed | not timed | 277.48 ± 2.5% | 25.73 ± 6.3% | not timed | not timed | 310.13 ± 4.5% | | 0.99 | 1.10 | 11.88 |
| wild/ruff/shebang | 282 | 1387.69 ± 3.1% | not timed | not timed | 521.19 ± 2.5% | 158.77 ± 12.4% | not timed | not timed | 1379.15 ± 1.2% | | 1.01 | 2.66 | 8.74 |
| wild/rustsec-cargo-audit/original-unix | 471 | 29128.25 ± 12.0% | not timed | not timed | 31297.58 ± 21.9% | 11729.91 ± 36.8% | not timed | not timed | 29545.64 ± 2.9% | | 0.99 | 0.93 | 2.48 |
| wild/rustsec-cargo-audit/original-windows | 462 | 27564.76 ± 15.4% | not timed | not timed | 29067.22 ± 54.6% | 10829.27 ± 7.9% | not timed | not timed | 27602.59 ± 6.1% | | 1.00 | 0.95 | 2.55 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 29221.79 ± 5.1% | not timed | not timed | 32336.05 ± 11.2% | 11781.55 ± 3.6% | not timed | not timed | 29384.84 ± 5.3% | | 0.99 | 0.90 | 2.48 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 26365.61 ± 7.9% | not timed | not timed | 32468.62 ± 2.8% | 11875.22 ± 27.0% | not timed | not timed | 26743.60 ± 6.1% | | 0.99 | 0.81 | 2.22 |
| wild/url/search | 234965 | 529.10 ± 5.7% | not timed | not timed | 83.12 ± 5.0% | 3.45 ± 3.0% | not timed | not timed | 535.68 ± 30.7% | | 0.99 | 6.37 | 153.55 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 94.4% | not timed | not timed | 0.01 ± 4.7% | 0.01 ± 13.2% | not timed | not timed | 0.03 ± 72.5% | | 1.07 | 2.85 | 5.29 |
| dictionary/compile/english-15 | 1 | 0.42 ± 14.1% | not timed | not timed | 0.10 ± 9.6% | 0.14 ± 66.1% | not timed | not timed | 0.44 ± 6.3% | | 0.97 | 4.38 | 3.05 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.33 ± 20.9% | not timed | not timed | 0.03 ± 5.5% | 43.29 ± 10.0% | not timed | not timed | 0.33 ± 28.0% | | 1.00 | 11.34 | 0.0076 |
| reported/i1095-word-repetition/ascii-compile | 1 | 55.73 ± 3.9% | not timed | not timed | 18.56 ± 13.1% | 70.63 ± 26.4% | not timed | not timed | 56.29 ± 5.4% | | 0.99 | 3.00 | 0.79 |
| reported/i787-keywords/compile | 1 | 50.79 ± 3.1% | not timed | not timed | 3.12 ± 4.1% | 24.99 ± 6.3% | not timed | not timed | 51.37 ± 3.7% | | 0.99 | 16.30 | 2.03 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 539.71 ± 7.2% | not timed | not timed | 185.04 ± 3.1% | 759.58 ± 3.3% | not timed | not timed | 551.19 ± 13.9% | | 0.98 | 2.92 | 0.71 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 72.67 ± 53.7% | not timed | not timed | 6.94 ± 4.2% | 59.46 ± 12.3% | not timed | not timed | 73.30 ± 3.9% | | 0.99 | 10.46 | 1.22 |
| unicode/compile/one-letter | 53 | 9.69 ± 11.6% | not timed | not timed | 7.56 ± 2.3% | 80.51 ± 19.8% | not timed | not timed | 9.83 ± 3.6% | | 0.99 | 1.28 | 0.12 |
| unicode/compile/fifty-letters | 1 | 1.58 ± 16.0% | not timed | not timed | 0.16 ± 3.7% | 77.94 ± 13.9% | not timed | not timed | 1.60 ± 6.6% | | 0.99 | 9.71 | 0.0203 |
| unicode/compile/fifty-letters-ascii | 1 | 276.24 ± 14.9% | not timed | not timed | 77.42 ± 9.9% | 237.19 ± 78.2% | not timed | not timed | 275.08 ± 15.9% | | 1.00 | 3.57 | 1.16 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 576.34 ± 8.4% | not timed | not timed | 58.36 ± 1.7% | 869.99 ± 5.5% | not timed | not timed | 586.59 ± 8.5% | | 0.98 | 9.88 | 0.66 |
| unicode/compile/match-every-line-ascii | 4 | 961.84 ± 12.5% | not timed | not timed | 208.64 ± 8.9% | 796.70 ± 34.4% | not timed | not timed | 993.39 ± 12.1% | | 0.97 | 4.61 | 1.21 |
| unicode/compile/negated-class-matches-codepoint | 1 | 480.02 ± 16.8% | not timed | not timed | 61.09 ± 3.7% | 1648.03 ± 4.0% | not timed | not timed | 490.43 ± 9.0% | | 0.98 | 7.86 | 0.29 |
| wild/bibleref/compile | 3 | 8.18 ± 14.1% | not timed | not timed | 3.05 ± 2.6% | 40.54 ± 10.5% | not timed | not timed | 8.49 ± 9.6% | | 0.96 | 2.68 | 0.20 |
| wild/url/compile | 1 | 0.84 ± 8.8% | not timed | not timed | 0.20 ± 29.6% | 0.53 ± 21.2% | not timed | not timed | 0.85 ± 7.7% | | 0.99 | 4.18 | 1.60 |

