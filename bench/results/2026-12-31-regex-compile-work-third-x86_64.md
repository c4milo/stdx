# bench-regex

| Field | Value |
|---|---|
| Commit | f0a0337e |
| Version | v0.14.0+41 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | AMD EPYC 9V45 96-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/52969311337 |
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
| literal: a word | 217 | 59416.87 ± 1.9% | 13902.36 ± 1.0% | 48.32 ± 8.0% | 47010.08 ± 7.4% | 13794.86 ± 4.3% | 14.60 ± 2.1% | 147.02 ± 4.1% | 59595.74 ± 2.6% | 4.27 | 1.00 | 1.26 | 4.31 |
| literal: a word that is not there | 0 | 76294.62 ± 3.4% | 13374.87 ± 3.6% | 48.57 ± 1.8% | 58300.11 ± 4.3% | 51301.41 ± 1.3% | 14.16 ± 1.7% | 132.99 ± 2.2% | 76226.13 ± 2.4% | 5.70 | 1.00 | 1.31 | 1.49 |
| literal: one of four words | 661 | 18193.12 ± 4.8% | 2039.39 ± 2.0% | 26.85 ± 2.9% | 13185.56 ± 2.9% | 34.86 ± 3.0% | 4.68 ± 2.3% | 12.02 ± 2.6% | 18322.98 ± 2.1% | 8.92 | 0.99 | 1.38 | 521.92 |
| literal: a word in any case | 217 | 54194.15 ± 2.0% | 2183.69 ± 1.0% | 34.93 ± 1.8% | 13000.21 ± 2.0% | 66.08 ± 3.8% | refused | differs | 54136.37 ± 3.3% | 24.82 | 1.00 | 4.17 | 820.18 |
| literal: an href attribute | 33 | 45721.23 ± 5.0% | 659.14 ± 5.1% | 41.71 ± 3.6% | 40918.13 ± 13.0% | 3161.45 ± 7.6% | 10.20 ± 2.1% | 116.71 ± 3.6% | 47254.38 ± 4.7% | 69.36 | 0.97 | 1.12 | 14.46 |
| literal: a word, second text | 123 | 61400.25 ± 2.3% | 7177.02 ± 25.7% | 34.57 ± 3.7% | 43371.94 ± 6.8% | 13071.74 ± 11.5% | 19.24 ± 2.1% | 107.39 ± 2.3% | 61687.03 ± 10.7% | 8.56 | 1.00 | 1.42 | 4.70 |
| class: two capitalized words | 1331 | 1184.50 ± 16.7% | 658.31 ± 3.6% | 46.09 ± 1.8% | 633.78 ± 4.0% | 54.44 ± 16.2% | 12.71 ± 2.5% | 94.59 ± 10.2% | 1201.46 ± 4.2% | 1.80 | 0.99 | 1.87 | 21.76 |
| class: a word that ends in ing | 3399 | 639.97 ± 1.4% | 633.24 ± 3.3% | 31.13 ± 11.2% | 586.89 ± 22.4% | 41.26 ± 15.9% | 7.30 ± 3.4% | 28.06 ± 5.2% | 629.80 ± 3.2% | 1.01 | 1.02 | 1.09 | 15.51 |
| class: a word in capitals | 2332 | 1769.79 ± 4.5% | 658.07 ± 2.3% | 46.53 ± 9.0% | 614.99 ± 2.0% | 59.49 ± 6.4% | 15.18 ± 2.6% | 121.60 ± 3.1% | 1788.54 ± 2.7% | 2.69 | 0.99 | 2.88 | 29.75 |
| class: a number | 8288 | 3765.21 ± 2.6% | 941.81 ± 3.4% | 47.22 ± 5.3% | 2130.25 ± 5.0% | 55.28 ± 21.9% | 0.42 ± 0.9% | 87.87 ± 6.4% | 3820.94 ± 1.2% | 4.00 | 0.99 | 1.77 | 68.11 |
| class: two capitalized words, second text | 5359 | 571.68 ± 2.7% | 575.11 ± 2.0% | 41.08 ± 3.1% | 522.59 ± 2.1% | 46.12 ± 14.0% | 16.40 ± 3.0% | 88.06 ± 2.9% | 572.31 ± 4.3% | 0.99 | 1.00 | 1.09 | 12.39 |
| other: a word between two words | 6104 | 1028.82 ± 4.5% | 658.19 ± 5.1% | 40.36 ± 2.7% | 895.12 ± 4.8% | 156.71 ± 16.2% | 9.68 ± 4.2% | 101.07 ± 6.7% | 1054.58 ± 5.4% | 1.56 | 0.98 | 1.15 | 6.57 |
| other: a number before a unit, second text | 1481 | 11730.54 ± 2.3% | 1344.47 ± 7.2% | 46.43 ± 2.7% | 10138.52 ± 2.8% | 56.29 ± 3.0% | 17.64 ± 1.6% | 98.50 ± 14.3% | 11788.68 ± 1.6% | 8.73 | 1.00 | 1.16 | 208.40 |
| other: a heading's start tag | 110 | 27313.35 ± 1.6% | 810.63 ± 1.5% | 46.51 ± 4.5% | 3028.42 ± 11.3% | 2305.58 ± 8.0% | 13.06 ± 3.2% | 149.17 ± 2.3% | 27511.81 ± 2.2% | 33.69 | 0.99 | 9.02 | 11.85 |
| other: a whole word | 217 | 37223.18 ± 2.9% | 666.55 ± 1.8% | 46.64 ± 3.3% | 34004.55 ± 2.4% | 68.16 ± 3.1% | 13.13 ± 3.3% | 79.26 ± 2.8% | 37006.58 ± 2.3% | 55.84 | 1.01 | 1.09 | 546.15 |
| other: a line's first word, second text | 3716 | 3808.84 ± 4.0% | 668.46 ± 0.7% | 50.54 ± 4.7% | 3223.90 ± 2.3% | 92.00 ± 8.3% | refused | refused | 3802.76 ± 2.1% | 5.70 | 1.00 | 1.18 | 41.40 |
| other: fourteen octets before an x | 87 | 44017.34 ± 2.9% | 326.61 ± 4.9% | 12.25 ± 1.9% | 4460.49 ± 2.7% | 13.31 ± 22.8% | differs | 24.62 ± 5.4% | 43679.36 ± 2.1% | 134.77 | 1.01 | 9.87 | 3307.20 |
| other: a Greek word | 21815 | 649.38 ± 7.5% | 498.08 ± 2.5% | 60.08 ± 4.3% | 342.24 ± 2.7% | 55.20 ± 5.4% | differs | refused | 654.44 ± 2.7% | 1.30 | 0.99 | 1.90 | 11.76 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 34.61 ± 7.8% | 34.86 ± 2.1% | 1.52 ± 1.3% | 22.36 ± 3.3% | 3.33 ± 3.2% | differs | 5.56 ± 10.2% | 34.43 ± 3.5% | 0.99 | 1.01 | 1.55 | 10.40 |
| a UUID | 32895 | 31.81 ± 2.8% | 32.32 ± 4.3% | 1.16 ± 4.9% | 17.04 ± 2.0% | 3.33 ± 1.1% | 0.70 ± 2.6% | 4.26 ± 3.4% | 31.92 ± 1.6% | 0.98 | 1.00 | 1.87 | 9.56 |
| an IPv4 address | 33176 | 44.48 ± 4.9% | 44.49 ± 3.6% | 3.28 ± 5.7% | 32.55 ± 2.1% | 8.51 ± 5.7% | differs | 5.54 ± 2.0% | 44.44 ± 5.3% | 1.00 | 1.00 | 1.37 | 5.23 |
| a date and time | 32954 | 43.27 ± 2.3% | 44.13 ± 3.2% | 2.13 ± 5.2% | 23.86 ± 2.8% | 10.11 ± 14.5% | 1.23 ± 3.1% | 10.92 ± 29.5% | 43.92 ± 4.8% | 0.98 | 0.99 | 1.81 | 4.28 |
| a field path | 32606 | 38.00 ± 2.1% | 38.29 ± 7.8% | 1.74 ± 5.4% | 26.18 ± 2.9% | 4.44 ± 1.8% | differs | 3.95 ± 3.1% | 37.78 ± 1.9% | 0.99 | 1.01 | 1.45 | 8.57 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 13.87 ± 0.8% | 14.78 ± 1.3% | 14.75 ± 0.8% | 16.32 ± 3.3% | 6.86 ± 4.8% | 1.01 ± 4.7% | none | 14.72 ± 1.2% | 0.94 | 0.94 | 0.85 | 2.02 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 352.64 ± 2.5% | 356.23 ± 3.6% | 418.14 ± 3.5% | 126.75 ± 6.3% | 245.08 ± 4.6% | 835.65 ± 11.9% | 5310.06 ± 8.8% | 354.57 ± 3.8% | 0.99 | 0.99 | 2.78 | 1.44 |
| a UUID | 62 | 241.77 ± 3.2% | 245.25 ± 2.8% | 272.75 ± 4.5% | 68.59 ± 4.1% | 136.08 ± 43.7% | 298.55 ± 5.2% | 6658.07 ± 4.6% | 243.81 ± 3.9% | 0.99 | 0.99 | 3.53 | 1.78 |
| an IPv4 address | 29 | 612.88 ± 2.6% | 614.57 ± 4.5% | 813.23 ± 5.5% | 111.13 ± 1.6% | 177.79 ± 7.3% | 551.71 ± 0.7% | 11680.08 ± 1.4% | 614.21 ± 2.6% | 1.00 | 1.00 | 5.52 | 3.45 |
| a date and time | 56 | 437.70 ± 2.2% | 439.78 ± 2.6% | 526.94 ± 1.8% | 106.46 ± 1.0% | 191.72 ± 21.1% | 534.65 ± 2.8% | 7313.38 ± 6.2% | 432.20 ± 12.1% | 1.00 | 1.01 | 4.11 | 2.28 |
| a field path | 39 | 372.93 ± 10.2% | 376.56 ± 14.2% | 439.58 ± 10.2% | 117.29 ± 3.5% | 259.97 ± 9.0% | 858.97 ± 2.6% | 7011.81 ± 1.2% | 375.05 ± 4.0% | 0.99 | 0.99 | 3.18 | 1.43 |
| literal: a word | 7 | 1013.97 ± 1.2% | 1091.42 ± 2.2% | 1763.11 ± 1.5% | 758.07 ± 12.4% | 895.91 ± 2.2% | 1772.96 ± 2.0% | 43928.07 ± 2.4% | 1000.68 ± 1.4% | 0.93 | 1.01 | 1.34 | 1.13 |
| literal: a word that is not there | 8 | 931.65 ± 4.5% | 1037.00 ± 2.8% | 1605.21 ± 3.8% | 705.61 ± 3.0% | 765.45 ± 38.1% | 1654.36 ± 3.2% | 43285.13 ± 3.5% | 934.51 ± 2.9% | 0.90 | 1.00 | 1.32 | 1.22 |
| literal: one of four words | 26 | 355.91 ± 3.6% | 552.51 ± 1.8% | 693.06 ± 3.9% | 59.14 ± 5.8% | 288.14 ± 21.5% | 619.76 ± 6.7% | 22141.80 ± 16.3% | 357.99 ± 2.2% | 0.64 | 0.99 | 6.02 | 1.24 |
| literal: a word in any case | 11 | 681.84 ± 21.2% | 726.10 ± 1.6% | 989.65 ± 10.0% | 20.99 ± 3.1% | 894.45 ± 6.6% | refused | 35437.51 ± 1.9% | 678.14 ± 20.1% | 0.94 | 1.01 | 32.48 | 0.76 |
| literal: an href attribute | 12 | 495.35 ± 1.6% | 520.08 ± 1.3% | 663.21 ± 1.4% | 56.04 ± 4.4% | 600.72 ± 11.8% | 1378.27 ± 0.9% | 30981.27 ± 2.5% | 498.67 ± 2.9% | 0.95 | 0.99 | 8.84 | 0.82 |
| literal: a word, second text | 10 | 842.61 ± 4.2% | 937.19 ± 3.0% | 1439.14 ± 5.2% | 631.50 ± 4.3% | 729.62 ± 18.3% | 1419.40 ± 4.0% | 41735.21 ± 2.4% | 865.38 ± 4.6% | 0.90 | 0.97 | 1.33 | 1.15 |
| class: two capitalized words | 23 | 683.36 ± 3.8% | 719.54 ± 2.1% | 969.64 ± 1.2% | 142.00 ± 1.6% | 649.78 ± 11.3% | 1367.73 ± 2.6% | 8791.46 ± 2.5% | 680.54 ± 1.7% | 0.95 | 1.00 | 4.81 | 1.05 |
| class: a word that ends in ing | 9 | 859.82 ± 0.6% | 973.83 ± 3.0% | 1540.58 ± 1.8% | 184.73 ± 1.6% | 941.53 ± 3.5% | 2053.28 ± 1.5% | 22502.28 ± 5.4% | 860.94 ± 2.8% | 0.88 | 1.00 | 4.65 | 0.91 |
| class: a word in capitals | 16 | 778.77 ± 2.2% | 839.63 ± 3.0% | 1224.41 ± 3.3% | 183.89 ± 8.1% | 984.72 ± 15.7% | 1878.25 ± 2.8% | 11478.85 ± 2.3% | 780.06 ± 1.9% | 0.93 | 1.00 | 4.24 | 0.79 |
| class: a number | 6 | 1003.77 ± 16.6% | 1094.87 ± 5.9% | 1831.88 ± 8.2% | 53.82 ± 2.4% | 1825.91 ± 22.7% | 3520.31 ± 7.8% | 32640.29 ± 3.1% | 996.24 ± 10.6% | 0.92 | 1.01 | 18.65 | 0.55 |
| class: two capitalized words, second text | 23 | 671.48 ± 9.1% | 714.84 ± 6.4% | 979.77 ± 9.8% | 141.09 ± 6.2% | 676.63 ± 29.8% | 1338.37 ± 4.3% | 8757.58 ± 15.5% | 675.01 ± 9.4% | 0.94 | 0.99 | 4.76 | 0.99 |
| other: a word between two words | 13 | 804.71 ± 11.7% | 847.64 ± 8.9% | 1251.69 ± 2.6% | 191.81 ± 4.4% | 652.39 ± 6.0% | 1427.36 ± 1.0% | 20851.79 ± 1.2% | 816.91 ± 4.4% | 0.95 | 0.99 | 4.20 | 1.23 |
| other: a number before a unit, second text | 15 | 634.19 ± 3.6% | 719.11 ± 2.6% | 1001.46 ± 2.8% | 51.60 ± 4.6% | 804.88 ± 5.9% | 1627.31 ± 2.0% | 22663.10 ± 2.7% | 634.80 ± 2.0% | 0.88 | 1.00 | 12.29 | 0.79 |
| other: a heading's start tag | 13 | 519.67 ± 2.2% | 536.83 ± 2.0% | 683.22 ± 1.3% | 54.41 ± 1.6% | 808.62 ± 3.3% | 1579.15 ± 2.6% | 27096.10 ± 1.0% | 515.77 ± 2.3% | 0.97 | 1.01 | 9.55 | 0.64 |
| other: a whole word | 11 | 865.67 ± 4.3% | 941.77 ± 2.5% | 1405.47 ± 21.7% | 167.73 ± 2.4% | 781.83 ± 3.6% | 1485.52 ± 2.8% | 40981.17 ± 1.6% | 869.59 ± 3.5% | 0.92 | 1.00 | 5.16 | 1.11 |
| other: a line's first word, second text | 17 | 778.87 ± 2.8% | 865.40 ± 3.4% | 1272.79 ± 4.8% | 178.21 ± 2.9% | 886.04 ± 3.1% | refused | refused | 771.24 ± 6.0% | 0.90 | 1.01 | 4.37 | 0.88 |
| other: fourteen octets before an x | 16 | 149.62 ± 6.5% | 211.90 ± 5.9% | 235.98 ± 4.5% | 20.28 ± 2.6% | 577.06 ± 17.6% | 712.13 ± 1.2% | 19334.85 ± 1.0% | 150.55 ± 1.8% | 0.71 | 0.99 | 7.38 | 0.26 |
| other: a Greek word | 8 | 729.84 ± 3.2% | 945.10 ± 2.8% | 1495.26 ± 2.4% | 68.14 ± 5.0% | 1838.37 ± 12.4% | 3224.29 ± 1.8% | refused | 714.75 ± 19.7% | 0.77 | 1.02 | 10.71 | 0.40 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 63244.39 ± 2.7% | not timed | not timed | 40494.43 ± 1.7% | 3262.55 ± 29.4% | not timed | not timed | 63502.38 ± 1.7% | | 1.00 | 1.56 | 19.38 |
| 01-literal/sherlock-casei-en | 522 | 60693.59 ± 1.8% | not timed | not timed | 10568.19 ± 1.5% | 47.94 ± 4.8% | not timed | not timed | 60580.83 ± 1.0% | | 1.00 | 5.74 | 1266.01 |
| 01-literal/sherlock-ru | 724 | 60774.21 ± 1.7% | not timed | not timed | 39602.08 ± 8.3% | 2058.27 ± 10.3% | not timed | not timed | 60313.09 ± 1.3% | | 1.01 | 1.53 | 29.53 |
| 01-literal/sherlock-casei-ru | 746 | 13803.62 ± 2.0% | not timed | not timed | 8578.93 ± 1.3% | 50.91 ± 12.6% | not timed | not timed | 13707.33 ± 2.3% | | 1.01 | 1.61 | 271.12 |
| 01-literal/sherlock-zh | 30 | 72649.24 ± 2.5% | not timed | not timed | 54264.20 ± 1.9% | 1965.40 ± 0.9% | not timed | not timed | 72564.35 ± 1.4% | | 1.00 | 1.34 | 36.96 |
| 02-literal-alternate/sherlock-en | 714 | 15852.50 ± 2.0% | not timed | not timed | 12342.88 ± 1.6% | 26.96 ± 1.1% | not timed | not timed | 15828.25 ± 1.3% | | 1.00 | 1.28 | 588.10 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2843.25 ± 8.2% | not timed | not timed | 2731.62 ± 4.9% | 16.51 ± 3.2% | not timed | not timed | 2834.46 ± 8.3% | | 1.00 | 1.04 | 172.23 |
| 02-literal-alternate/sherlock-ru | 899 | 11707.43 ± 3.6% | not timed | not timed | 6931.18 ± 3.9% | 35.50 ± 9.7% | not timed | not timed | 11892.18 ± 1.9% | | 0.98 | 1.69 | 329.83 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2566.14 ± 2.4% | not timed | not timed | 1329.36 ± 2.1% | 14.82 ± 2.2% | not timed | not timed | 2538.33 ± 3.9% | | 1.01 | 1.93 | 173.11 |
| 02-literal-alternate/sherlock-zh | 207 | 22471.09 ± 3.7% | not timed | not timed | 14840.76 ± 3.9% | 48.07 ± 3.0% | not timed | not timed | 22643.30 ± 2.9% | | 0.99 | 1.51 | 467.44 |
| 03-date/ascii | 111817 | 168.26 ± 2.9% | not timed | not timed | 114.58 ± 1.8% | 0.28 ± 8.6% | not timed | not timed | 168.65 ± 3.0% | | 1.00 | 1.47 | 603.19 |
| 04-ruff-noqa/real | 84 | 602.98 ± 15.1% | not timed | not timed | 625.92 ± 2.2% | 28.07 ± 2.3% | not timed | not timed | 631.18 ± 4.8% | | 0.96 | 0.96 | 21.48 |
| 04-ruff-noqa/tweaked | 44 | 1127.65 ± 1.5% | not timed | not timed | 640.10 ± 3.2% | 490.63 ± 12.8% | not timed | not timed | 1119.39 ± 1.9% | | 1.01 | 1.76 | 2.30 |
| 05-lexer-veryl/single | 124800 | 6.77 ± 6.5% | not timed | not timed | 7.34 ± 2.6% | 0.31 ± 8.3% | not timed | not timed | 6.78 ± 3.6% | | 1.00 | 0.92 | 21.68 |
| 06-cloud-flare-redos/original | 107 | 538.99 ± 2.0% | not timed | not timed | 263.48 ± 2.3% | 35.67 ± 1.0% | not timed | not timed | 540.79 ± 2.3% | | 1.00 | 2.05 | 15.11 |
| 06-cloud-flare-redos/simplified-short | 102 | 539.44 ± 10.3% | not timed | not timed | 280.61 ± 19.7% | 38.49 ± 2.7% | not timed | not timed | 536.69 ± 25.9% | | 1.01 | 1.92 | 14.02 |
| 06-cloud-flare-redos/simplified-long | 10000 | 642.31 ± 1.5% | not timed | not timed | 298.39 ± 3.3% | 41.51 ± 3.4% | not timed | not timed | 642.27 ± 3.5% | | 1.00 | 2.15 | 15.47 |
| 07-unicode-character-data/parse-line | 558784 | 317.56 ± 3.2% | not timed | not timed | 244.62 ± 2.9% | 57.91 ± 5.3% | not timed | not timed | 321.33 ± 5.1% | | 0.99 | 1.30 | 5.48 |
| 08-words/all-english | 56691 | 156.97 ± 3.9% | not timed | not timed | 97.51 ± 2.4% | 16.39 ± 4.3% | not timed | not timed | 156.93 ± 3.2% | | 1.00 | 1.61 | 9.58 |
| 08-words/long-english | 839 | 674.59 ± 0.7% | not timed | not timed | 638.43 ± 0.5% | 45.17 ± 1.2% | not timed | not timed | 678.66 ± 2.0% | | 0.99 | 1.06 | 14.93 |
| 09-aws-keys/full | 0 | 1239.26 ± 3.1% | not timed | not timed | 674.04 ± 2.1% | 88.01 ± 1.8% | not timed | not timed | 1232.86 ± 4.6% | | 1.01 | 1.84 | 14.08 |
| 09-aws-keys/quick | 0 | 1406.87 ± 4.1% | not timed | not timed | 1137.56 ± 14.9% | 556.13 ± 14.5% | not timed | not timed | 1393.60 ± 2.2% | | 1.01 | 1.24 | 2.53 |
| 10-bounded-repeat/letters-en | 1833 | 764.13 ± 2.0% | not timed | not timed | 672.09 ± 6.3% | 27.31 ± 1.7% | not timed | not timed | 764.43 ± 3.1% | | 1.00 | 1.14 | 27.98 |
| 10-bounded-repeat/letters-ru | 3475 | 661.02 ± 3.6% | not timed | not timed | 603.03 ± 2.2% | 27.32 ± 17.8% | not timed | not timed | 662.64 ± 5.4% | | 1.00 | 1.10 | 24.19 |
| 10-bounded-repeat/context | 53 | 127.37 ± 2.8% | not timed | not timed | 82.25 ± 3.0% | 26.91 ± 2.9% | not timed | not timed | 124.52 ± 4.7% | | 1.02 | 1.55 | 4.73 |
| 10-bounded-repeat/capitals | 11 | 707.69 ± 7.8% | not timed | not timed | 673.95 ± 0.6% | 49.17 ± 2.0% | not timed | not timed | 706.98 ± 9.3% | | 1.00 | 1.05 | 14.39 |
| 11-unstructured-to-json/extract | 600 | 101.98 ± 15.6% | not timed | not timed | 97.86 ± 5.1% | 69.66 ± 3.8% | not timed | not timed | 103.08 ± 2.3% | | 0.99 | 1.04 | 1.46 |
| 12-dictionary/single | 1 | 599.39 ± 2.3% | not timed | not timed | 578.36 ± 2.0% | 0.60 ± 15.2% | not timed | not timed | 600.89 ± 1.2% | | 1.00 | 1.04 | 1004.07 |
| 14-quadratic/1x | 100 | 38.69 ± 1.3% | not timed | not timed | 15.81 ± 2.5% | 1.33 ± 5.8% | not timed | not timed | 38.14 ± 2.0% | | 1.01 | 2.45 | 29.06 |
| 14-quadratic/2x | 200 | 34.96 ± 19.5% | not timed | not timed | 7.47 ± 1.2% | 0.73 ± 3.3% | not timed | not timed | 34.42 ± 1.3% | | 1.02 | 4.68 | 48.21 |
| 14-quadratic/10x | 1000 | 20.40 ± 2.0% | not timed | not timed | 1.37 ± 1.0% | 0.16 ± 2.4% | not timed | not timed | 20.31 ± 1.3% | | 1.00 | 14.85 | 126.49 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.61 ± 4.5% | not timed | not timed | 0.50 ± 2.2% | 0.75 ± 3.6% | not timed | not timed | 1.61 ± 3.1% | | 1.00 | 3.25 | 2.16 |
| 04-ruff-noqa/compile-real | 1 | 181.25 ± 1.7% | not timed | not timed | 19.81 ± 0.6% | 194.86 ± 5.2% | not timed | not timed | 182.44 ± 1.2% | | 0.99 | 9.15 | 0.93 |
| 05-lexer-veryl/compile-single | 1 | 19.63 ± 11.5% | not timed | not timed | 3.57 ± 3.5% | 9.00 ± 7.9% | not timed | not timed | 19.77 ± 2.8% | | 0.99 | 5.49 | 2.18 |
| 07-unicode-character-data/compile | 1 | 162.71 ± 4.1% | not timed | not timed | 37.25 ± 3.5% | 48.15 ± 5.0% | not timed | not timed | 165.74 ± 2.0% | | 0.98 | 4.37 | 3.38 |
| 09-aws-keys/compile-full | 1 | 68.52 ± 3.7% | not timed | not timed | 11.50 ± 1.3% | 30.46 ± 8.8% | not timed | not timed | 68.41 ± 2.3% | | 1.00 | 5.96 | 2.25 |
| 09-aws-keys/compile-quick | 1 | 266.77 ± 4.7% | not timed | not timed | 71.05 ± 5.4% | 182.43 ± 2.0% | not timed | not timed | 269.13 ± 6.7% | | 0.99 | 3.75 | 1.46 |
| 10-bounded-repeat/compile-context | 1 | 78.06 ± 2.2% | not timed | not timed | 15.96 ± 2.3% | 23.42 ± 17.6% | not timed | not timed | 78.32 ± 6.1% | | 1.00 | 4.89 | 3.33 |
| 10-bounded-repeat/compile-capitals | 1 | 111.21 ± 3.5% | not timed | not timed | 11.65 ± 10.1% | 34.52 ± 6.4% | not timed | not timed | 112.52 ± 1.7% | | 0.99 | 9.55 | 3.22 |
| 11-unstructured-to-json/compile | 1 | 268.05 ± 1.8% | not timed | not timed | 58.98 ± 6.1% | 100.65 ± 3.9% | not timed | not timed | 264.76 ± 4.3% | | 1.01 | 4.54 | 2.66 |
| 12-dictionary/compile-single | 1 | 0.42 ± 1.6% | not timed | not timed | 0.08 ± 69.6% | 0.13 ± 15.9% | not timed | not timed | 0.42 ± 3.6% | | 1.01 | 5.02 | 3.27 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.50 ± 1.5% | not timed | not timed | 9.21 ± 2.3% | 0.87 ± 20.0% | not timed | not timed | 9.41 ± 2.8% | | 1.01 | 1.03 | 10.98 |
| dictionary/search/english-10 | 690 | 468.52 ± 8.5% | not timed | not timed | 215.92 ± 3.5% | 0.01 ± 1.1% | not timed | not timed | 446.29 ± 11.1% | | 1.05 | 2.17 | 54583.34 |
| dictionary/search/english-15 | 15 | 594.78 ± 2.4% | not timed | not timed | 568.23 ± 1.0% | 0.54 ± 3.7% | not timed | not timed | 589.91 ± 2.1% | | 1.01 | 1.05 | 1100.44 |
| folly/awyer-inn-busted | 1 | 33308.38 ± 1.8% | not timed | not timed | 151.42 ± 0.7% | 66.54 ± 52.6% | not timed | not timed | 33329.25 ± 12.1% | | 1.00 | 219.97 | 500.61 |
| folly/literal-never-match-rare | 0 | 76363.18 ± 4.1% | not timed | not timed | 61172.46 ± 3.1% | 81383.60 ± 4.6% | not timed | not timed | 76770.32 ± 3.6% | | 0.99 | 1.25 | 0.94 |
| folly/literal-never-match-frequent | 0 | 64526.76 ± 1.7% | not timed | not timed | 59436.93 ± 3.3% | 2772.29 ± 3.1% | not timed | not timed | 65226.33 ± 2.6% | | 0.99 | 1.09 | 23.28 |
| folly/literal-never-match-tricksy | 1 | 36935.65 ± 15.6% | not timed | not timed | 7871.43 ± 3.2% | 3406.73 ± 51.0% | not timed | not timed | 37200.07 ± 1.8% | | 0.99 | 4.69 | 10.84 |
| grep/every-line | 239963 | 1642.78 ± 2.2% | not timed | not timed | 1166.52 ± 2.1% | 430.26 ± 19.9% | not timed | not timed | 1650.83 ± 1.3% | | 1.00 | 1.41 | 3.82 |
| grep/long-words-ascii | 5073 | 657.66 ± 3.2% | not timed | not timed | 553.57 ± 3.5% | 57.79 ± 11.1% | not timed | not timed | 649.69 ± 2.1% | | 1.01 | 1.19 | 11.38 |
| imported/leipzig/twain | 811 | 60332.78 ± 18.4% | not timed | not timed | 48467.34 ± 16.7% | 13178.01 ± 12.6% | not timed | not timed | 57332.47 ± 8.5% | | 1.05 | 1.24 | 4.58 |
| imported/leipzig/twain-insensitive | 965 | 20089.86 ± 4.5% | not timed | not timed | 15346.82 ± 2.3% | 58.29 ± 7.3% | not timed | not timed | 19948.32 ± 3.7% | | 1.01 | 1.31 | 344.65 |
| imported/leipzig/shing | 1540 | 35816.99 ± 10.7% | not timed | not timed | 23941.19 ± 6.2% | 48.60 ± 6.9% | not timed | not timed | 37042.32 ± 22.2% | | 0.97 | 1.50 | 737.01 |
| imported/leipzig/huck-saw | 262 | 30090.53 ± 3.6% | not timed | not timed | 21603.25 ± 4.9% | 48.07 ± 3.7% | not timed | not timed | 29136.20 ± 6.4% | | 1.03 | 1.39 | 625.97 |
| imported/leipzig/word-ending-nn | 262 | 647.22 ± 4.2% | not timed | not timed | 656.22 ± 4.1% | 36.01 ± 2.6% | not timed | not timed | 652.27 ± 31.1% | | 0.99 | 0.99 | 17.97 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 13151.11 ± 7.0% | not timed | not timed | 4758.34 ± 6.7% | 13.88 ± 2.6% | not timed | not timed | 13041.82 ± 5.0% | | 1.01 | 2.76 | 947.47 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 24600.46 ± 9.7% | not timed | not timed | 19813.30 ± 6.2% | 27.23 ± 4.8% | not timed | not timed | 25354.22 ± 10.4% | | 0.97 | 1.24 | 903.41 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 6144.65 ± 5.7% | not timed | not timed | 1080.83 ± 13.1% | 16.41 ± 8.8% | not timed | not timed | 6005.77 ± 3.2% | | 1.02 | 5.69 | 374.33 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 21114.61 ± 3.5% | not timed | not timed | 666.99 ± 5.2% | 17.05 ± 1.9% | not timed | not timed | 20628.57 ± 3.3% | | 1.02 | 31.66 | 1238.31 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 19390.93 ± 2.7% | not timed | not timed | 658.55 ± 1.1% | 14.93 ± 3.9% | not timed | not timed | 19570.10 ± 5.1% | | 0.99 | 29.44 | 1298.54 |
| imported/leipzig/tom-river | 2 | 15182.63 ± 3.8% | not timed | not timed | 15917.69 ± 4.9% | 48.36 ± 3.8% | not timed | not timed | 15285.63 ± 5.2% | | 0.99 | 0.95 | 313.95 |
| imported/leipzig/ing | 78424 | 661.56 ± 5.6% | not timed | not timed | 627.61 ± 0.9% | 40.00 ± 7.3% | not timed | not timed | 666.59 ± 4.8% | | 0.99 | 1.05 | 16.54 |
| imported/leipzig/ing-whitespace | 55248 | 2179.74 ± 3.3% | not timed | not timed | 2629.19 ± 6.1% | 28.70 ± 9.6% | not timed | not timed | 2168.35 ± 5.9% | | 1.01 | 0.83 | 75.95 |
| imported/leipzig/awyer-inn | 209 | 11821.09 ± 7.4% | not timed | not timed | 15991.57 ± 6.8% | 32.27 ± 1.7% | not timed | not timed | 11864.78 ± 2.4% | | 1.00 | 0.74 | 366.26 |
| imported/leipzig/quotes-bounded | 8886 | 2682.95 ± 2.3% | not timed | not timed | 3646.36 ± 3.1% | 55.18 ± 12.9% | not timed | not timed | 2692.68 ± 2.5% | | 1.00 | 0.74 | 48.63 |
| imported/leipzig/non-ascii-alternate | 2 | 53101.04 ± 42.8% | not timed | not timed | 22149.39 ± 5.7% | 77.09 ± 4.8% | not timed | not timed | 53873.13 ± 97.5% | | 0.99 | 2.40 | 688.82 |
| imported/leipzig/math-symbols | 69 | 3004.75 ± 3.0% | not timed | not timed | 671.50 ± 3.0% | 52.01 ± 1.8% | not timed | not timed | 2984.42 ± 37.3% | | 1.01 | 4.47 | 57.77 |
| imported/leipzig/bounded-strings-ending-z | 0 | 672.73 ± 6.3% | not timed | not timed | 678.18 ± 3.8% | 35.37 ± 3.4% | not timed | not timed | 671.09 ± 6.2% | | 1.00 | 0.99 | 19.02 |
| imported/lh3lh3-reb/uri | 17549 | 1249.01 ± 1.3% | not timed | not timed | 1394.34 ± 3.1% | 38.64 ± 7.1% | not timed | not timed | 1225.49 ± 3.7% | | 1.02 | 0.90 | 32.33 |
| imported/lh3lh3-reb/email | 15057 | 1807.11 ± 2.0% | not timed | not timed | 1356.38 ± 2.0% | 39.44 ± 6.1% | not timed | not timed | 1791.58 ± 1.5% | | 1.01 | 1.33 | 45.81 |
| imported/lh3lh3-reb/date | 668 | 1405.61 ± 2.3% | not timed | not timed | 1192.45 ± 3.7% | 66.44 ± 7.1% | not timed | not timed | 1397.38 ± 2.9% | | 1.01 | 1.18 | 21.15 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 877.84 ± 2.8% | not timed | not timed | 500.70 ± 4.7% | 20.26 ± 3.0% | not timed | not timed | 862.09 ± 5.0% | | 1.02 | 1.75 | 43.33 |
| imported/mariomka/email | 92 | 44987.54 ± 17.0% | not timed | not timed | 65656.72 ± 2.8% | 45.55 ± 1.9% | not timed | not timed | 44907.74 ± 4.2% | | 1.00 | 0.69 | 987.63 |
| imported/mariomka/uri | 5301 | 7750.33 ± 2.3% | not timed | not timed | 8454.23 ± 9.3% | 46.47 ± 7.0% | not timed | not timed | 7806.60 ± 8.8% | | 0.99 | 0.92 | 166.80 |
| imported/mariomka/ip | 5 | 2713.32 ± 2.9% | not timed | not timed | 2698.95 ± 3.4% | 30.59 ± 2.6% | not timed | not timed | 2732.49 ± 4.7% | | 0.99 | 1.01 | 88.70 |
| imported/rsc/no-exponential | 0 | 1079.08 ± 14.8% | not timed | not timed | 695.81 ± 9.7% | 29.66 ± 19.3% | not timed | not timed | 976.61 ± 5.5% | | 1.10 | 1.55 | 36.38 |
| imported/rsc/literal | 1 | 3763.59 ± 7.2% | not timed | not timed | 2841.48 ± 3.2% | 289.18 ± 53.5% | not timed | not timed | 3820.25 ± 25.9% | | 0.99 | 1.32 | 13.01 |
| imported/rsc/not-literal | 2 | 1491.04 ± 12.0% | not timed | not timed | 1259.45 ± 2.5% | 65.97 ± 28.7% | not timed | not timed | 1505.23 ± 1.9% | | 0.99 | 1.18 | 22.60 |
| imported/rsc/match-class | 1 | 2882.79 ± 2.3% | not timed | not timed | 2867.17 ± 0.7% | 90.11 ± 10.1% | not timed | not timed | 2888.69 ± 2.2% | | 1.00 | 1.01 | 31.99 |
| imported/rsc/match-class-in-range | 1 | 2910.04 ± 7.0% | not timed | not timed | 4423.29 ± 0.6% | 91.75 ± 5.3% | not timed | not timed | 2897.69 ± 3.4% | | 1.00 | 0.66 | 31.72 |
| imported/rsc/match-class-unicode | 1 | 657.61 ± 7.1% | not timed | not timed | 614.47 ± 1.3% | 111.89 ± 3.4% | not timed | not timed | 657.26 ± 1.6% | | 1.00 | 1.07 | 5.88 |
| imported/rsc/anchored-literal-short-non-match | 0 | 2215.25 ± 7.1% | not timed | not timed | 1574.02 ± 1.5% | 415.19 ± 1.1% | not timed | not timed | 2223.01 ± 3.9% | | 1.00 | 1.41 | 5.34 |
| imported/rsc/anchored-literal-long-non-match | 0 | 33155.98 ± 5.4% | not timed | not timed | 24402.98 ± 3.8% | 6219.89 ± 5.1% | not timed | not timed | 33210.64 ± 2.8% | | 1.00 | 1.36 | 5.33 |
| imported/rsc/anchored-literal-short-match | 4 | 1121.14 ± 37.9% | not timed | not timed | 885.90 ± 3.9% | 134.54 ± 20.6% | not timed | not timed | 1150.52 ± 11.7% | | 0.97 | 1.27 | 8.33 |
| imported/rsc/anchored-literal-long-match | 4 | 16718.63 ± 2.9% | not timed | not timed | 13177.13 ± 5.5% | 2040.71 ± 8.8% | not timed | not timed | 17025.30 ± 1.9% | | 0.98 | 1.27 | 8.19 |
| imported/rsc/one-pass-short | 17 | 733.22 ± 5.9% | not timed | not timed | 396.42 ± 3.2% | 43.47 ± 6.3% | not timed | not timed | 764.81 ± 5.8% | | 0.96 | 1.85 | 16.87 |
| imported/rsc/one-pass-short-not | 17 | 429.98 ± 10.1% | not timed | not timed | 370.44 ± 1.9% | 42.90 ± 8.8% | not timed | not timed | 433.16 ± 4.2% | | 0.99 | 1.16 | 10.02 |
| imported/rsc/one-pass-long-prefix | 26 | 745.31 ± 11.4% | not timed | not timed | 491.55 ± 2.1% | 169.04 ± 31.8% | not timed | not timed | 736.45 ± 2.4% | | 1.01 | 1.52 | 4.41 |
| imported/rsc/one-pass-long-prefix-not | 26 | 707.43 ± 10.8% | not timed | not timed | 482.85 ± 4.3% | 110.71 ± 7.2% | not timed | not timed | 705.10 ± 21.7% | | 1.00 | 1.47 | 6.39 |
| imported/rsc/long-needle1 | 31 | 81615.51 ± 1.9% | not timed | not timed | 62040.25 ± 2.6% | 5.62 ± 6.3% | not timed | not timed | 81455.77 ± 3.0% | | 1.00 | 1.32 | 14515.19 |
| imported/rsc/long-needle2 | 31 | 81051.55 ± 7.2% | not timed | not timed | 335.55 ± 2.2% | 5.60 ± 2.9% | not timed | not timed | 81101.19 ± 1.8% | | 1.00 | 241.55 | 14479.98 |
| imported/rsc/easy0-32 | 26 | 2718.36 ± 5.7% | not timed | not timed | 2611.33 ± 15.3% | 211.13 ± 27.1% | not timed | not timed | 2640.57 ± 2.7% | | 1.03 | 1.04 | 12.88 |
| imported/rsc/easy0-1k | 26 | 30560.37 ± 5.2% | not timed | not timed | 28618.07 ± 2.7% | 3224.24 ± 28.4% | not timed | not timed | 30140.01 ± 6.8% | | 1.01 | 1.07 | 9.48 |
| imported/rsc/easy0-32k | 26 | 75975.88 ± 3.9% | not timed | not timed | 58836.01 ± 2.7% | 35442.43 ± 32.0% | not timed | not timed | 75759.00 ± 2.5% | | 1.00 | 1.29 | 2.14 |
| imported/rsc/easy0-1mb | 26 | 89457.77 ± 3.1% | not timed | not timed | 60899.12 ± 3.6% | 90711.19 ± 0.7% | not timed | not timed | 87934.52 ± 8.6% | | 1.02 | 1.47 | 0.99 |
| imported/rsc/easy1-32 | 19 | 1059.22 ± 6.8% | not timed | not timed | 1130.36 ± 16.0% | 192.37 ± 13.4% | not timed | not timed | 1116.18 ± 2.0% | | 0.95 | 0.94 | 5.51 |
| imported/rsc/easy1-1k | 19 | 21676.39 ± 2.9% | not timed | not timed | 23087.49 ± 11.8% | 3246.36 ± 10.8% | not timed | not timed | 22948.04 ± 11.7% | | 0.94 | 0.94 | 6.68 |
| imported/rsc/easy1-32k | 19 | 685873.87 ± 7.4% | not timed | not timed | 782602.96 ± 32.8% | 38570.81 ± 23.7% | not timed | not timed | 721311.67 ± 22.1% | | 0.95 | 0.88 | 17.78 |
| imported/rsc/easy1-1mb | 19 | 21398163.37 ± 4.6% | not timed | not timed | 24372968.25 ± 1.8% | 83834.12 ± 16.7% | not timed | not timed | 22725340.80 ± 11.2% | | 0.94 | 0.88 | 255.24 |
| imported/rsc/medium-32 | 27 | 1050.29 ± 2.5% | not timed | not timed | 1084.25 ± 2.5% | 105.55 ± 13.1% | not timed | not timed | 1048.01 ± 6.3% | | 1.00 | 0.97 | 9.95 |
| imported/rsc/medium-1k | 27 | 18533.42 ± 4.3% | not timed | not timed | 19288.17 ± 4.9% | 91.50 ± 4.6% | not timed | not timed | 18838.72 ± 2.5% | | 0.98 | 0.96 | 202.55 |
| imported/rsc/medium-32k | 27 | 583565.80 ± 2.0% | not timed | not timed | 583822.59 ± 2.6% | 72.35 ± 2.0% | not timed | not timed | 588176.36 ± 2.6% | | 0.99 | 1.00 | 8066.40 |
| imported/rsc/medium-1mb | 27 | 18667117.99 ± 3.0% | not timed | not timed | 18765717.07 ± 0.7% | 73.41 ± 1.9% | not timed | not timed | 18909628.89 ± 2.9% | | 0.99 | 0.99 | 254281.49 |
| imported/rsc/hard-32 | 58 | 518.79 ± 3.6% | not timed | not timed | 482.33 ± 2.2% | 68.96 ± 36.7% | not timed | not timed | 512.09 ± 9.7% | | 1.01 | 1.08 | 7.52 |
| imported/rsc/hard-1k | 27 | 17817.53 ± 16.0% | not timed | not timed | 19035.03 ± 1.0% | 56.38 ± 2.1% | not timed | not timed | 17805.71 ± 1.7% | | 1.00 | 0.94 | 316.04 |
| imported/rsc/hard-32k | 27 | 553196.42 ± 2.0% | not timed | not timed | 597721.79 ± 2.7% | 44.54 ± 2.6% | not timed | not timed | 541085.15 ± 3.7% | | 1.02 | 0.93 | 12421.49 |
| imported/rsc/hard-1mb | 51 | 10038702.66 ± 2.4% | not timed | not timed | 9869860.74 ± 1.5% | 44.42 ± 3.5% | not timed | not timed | 10122769.05 ± 1.8% | | 0.99 | 1.02 | 226009.36 |
| imported/rsc/reallyhard0-32 | 58 | 357.38 ± 1.8% | not timed | not timed | 316.91 ± 3.3% | 68.80 ± 7.9% | not timed | not timed | 353.83 ± 2.2% | | 1.01 | 1.13 | 5.19 |
| imported/rsc/reallyhard0-1k | 27 | 648.14 ± 1.9% | not timed | not timed | 642.82 ± 2.9% | 56.40 ± 3.3% | not timed | not timed | 651.27 ± 3.4% | | 1.00 | 1.01 | 11.49 |
| imported/rsc/reallyhard0-32k | 27 | 664.48 ± 3.6% | not timed | not timed | 662.50 ± 4.1% | 44.70 ± 25.1% | not timed | not timed | 663.07 ± 2.7% | | 1.00 | 1.00 | 14.87 |
| imported/rsc/reallyhard0-1mb | 51 | 660.71 ± 2.1% | not timed | not timed | 666.43 ± 1.1% | 44.51 ± 19.9% | not timed | not timed | 663.93 ± 1.0% | | 1.00 | 0.99 | 14.84 |
| imported/rsc/reallyreallyhard0-32 | 47 | 406.13 ± 7.3% | not timed | not timed | 246.62 ± 2.2% | 84.83 ± 7.6% | not timed | not timed | 408.79 ± 4.5% | | 0.99 | 1.65 | 4.79 |
| imported/rsc/reallyreallyhard0-1k | 16 | 10313.43 ± 5.4% | not timed | not timed | 9976.08 ± 2.5% | 45.85 ± 20.6% | not timed | not timed | 10216.03 ± 4.4% | | 1.01 | 1.03 | 224.93 |
| imported/rsc/reallyreallyhard0-32k | 16 | 67121.01 ± 2.7% | not timed | not timed | 52407.66 ± 2.3% | 35.63 ± 2.8% | not timed | not timed | 66528.99 ± 3.2% | | 1.01 | 1.28 | 1883.70 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 76997.96 ± 1.4% | not timed | not timed | 61072.93 ± 2.0% | 36.78 ± 3.3% | not timed | not timed | 76859.08 ± 1.5% | | 1.00 | 1.26 | 2093.53 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 399.81 ± 1.8% | not timed | not timed | 261.54 ± 2.3% | 86.22 ± 8.7% | not timed | not timed | 399.27 ± 3.9% | | 1.00 | 1.53 | 4.64 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 8040.40 ± 11.9% | not timed | not timed | 9999.86 ± 3.9% | 46.22 ± 3.9% | not timed | not timed | 8241.34 ± 5.3% | | 0.98 | 0.80 | 173.97 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 64749.62 ± 8.9% | not timed | not timed | 53057.75 ± 31.2% | 36.40 ± 3.4% | not timed | not timed | 65071.81 ± 3.0% | | 1.00 | 1.22 | 1778.66 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 77123.80 ± 1.2% | not timed | not timed | 60934.17 ± 2.1% | 37.29 ± 1.7% | not timed | not timed | 77247.17 ± 1.9% | | 1.00 | 1.27 | 2068.49 |
| imported/sherlock/name-sherlock | 776 | 62782.92 ± 5.2% | not timed | not timed | 48168.15 ± 2.9% | 15153.03 ± 46.0% | not timed | not timed | 62807.93 ± 4.2% | | 1.00 | 1.30 | 4.14 |
| imported/sherlock/name-holmes | 2766 | 37952.86 ± 2.1% | not timed | not timed | 33378.01 ± 19.2% | 4632.44 ± 34.3% | not timed | not timed | 38451.66 ± 6.5% | | 0.99 | 1.14 | 8.19 |
| imported/sherlock/name-sherlock-holmes | 1365 | 62065.42 ± 15.0% | not timed | not timed | 48712.66 ± 4.1% | 11764.98 ± 5.1% | not timed | not timed | 61966.32 ± 4.1% | | 1.00 | 1.27 | 5.28 |
| imported/sherlock/name-sherlock-casei | 816 | 60386.33 ± 4.1% | not timed | not timed | 13339.68 ± 1.6% | 48.19 ± 7.2% | not timed | not timed | 60450.35 ± 3.0% | | 1.00 | 4.53 | 1253.20 |
| imported/sherlock/name-holmes-casei | 2802 | 30483.99 ± 3.0% | not timed | not timed | 8423.10 ± 3.2% | 59.26 ± 2.9% | not timed | not timed | 30294.90 ± 5.2% | | 1.01 | 3.62 | 514.45 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 50391.70 ± 2.8% | not timed | not timed | 13189.65 ± 4.3% | 48.20 ± 4.5% | not timed | not timed | 49618.76 ± 2.1% | | 1.02 | 3.82 | 1045.42 |
| imported/sherlock/name-whitespace | 1461 | 34173.23 ± 5.7% | not timed | not timed | 34358.64 ± 5.7% | 12017.50 ± 35.0% | not timed | not timed | 34337.95 ± 1.8% | | 1.00 | 0.99 | 2.84 |
| imported/sherlock/name-alt1 | 1142 | 36937.60 ± 5.3% | not timed | not timed | 39641.02 ± 23.6% | 5967.57 ± 28.5% | not timed | not timed | 37885.63 ± 2.3% | | 0.97 | 0.93 | 6.19 |
| imported/sherlock/name-alt2 | 3542 | 21781.36 ± 2.8% | not timed | not timed | 11071.76 ± 2.5% | 49.63 ± 31.7% | not timed | not timed | 21767.04 ± 1.4% | | 1.00 | 1.97 | 438.84 |
| imported/sherlock/name-alt3 | 4507 | 13833.46 ± 5.3% | not timed | not timed | 10438.24 ± 5.3% | 15.62 ± 3.6% | not timed | not timed | 13908.94 ± 14.9% | | 0.99 | 1.33 | 885.72 |
| imported/sherlock/name-alt3-casei | 4593 | 2263.66 ± 8.6% | not timed | not timed | 1548.12 ± 1.0% | 9.91 ± 1.6% | not timed | not timed | 2281.40 ± 8.3% | | 0.99 | 1.46 | 228.33 |
| imported/sherlock/name-alt4 | 3686 | 11669.02 ± 1.8% | not timed | not timed | 8602.43 ± 13.4% | 48.98 ± 5.5% | not timed | not timed | 11633.37 ± 1.9% | | 1.00 | 1.36 | 238.25 |
| imported/sherlock/name-alt4-casei | 4254 | 6561.20 ± 2.5% | not timed | not timed | 4750.84 ± 3.9% | 29.98 ± 36.8% | not timed | not timed | 6603.14 ± 2.5% | | 0.99 | 1.38 | 218.85 |
| imported/sherlock/name-alt5 | 4028 | 17778.32 ± 1.6% | not timed | not timed | 11065.85 ± 4.6% | 35.08 ± 48.0% | not timed | not timed | 17909.54 ± 2.4% | | 0.99 | 1.61 | 506.77 |
| imported/sherlock/name-alt5-casei | 4104 | 8583.43 ± 2.3% | not timed | not timed | 3516.19 ± 2.1% | 21.93 ± 20.7% | not timed | not timed | 8690.70 ± 3.3% | | 0.99 | 2.44 | 391.48 |
| imported/sherlock/no-match-uncommon | 0 | 84476.20 ± 1.3% | not timed | not timed | 82408.89 ± 14.5% | 73812.07 ± 11.9% | not timed | not timed | 84348.24 ± 1.8% | | 1.00 | 1.03 | 1.14 |
| imported/sherlock/no-match-common | 0 | 83207.93 ± 2.3% | not timed | not timed | 84631.96 ± 2.6% | 2225.38 ± 2.0% | not timed | not timed | 83360.69 ± 1.1% | | 1.00 | 0.98 | 37.39 |
| imported/sherlock/no-match-really-common | 0 | 68828.94 ± 2.0% | not timed | not timed | 63073.02 ± 1.6% | 2245.84 ± 2.1% | not timed | not timed | 68483.56 ± 2.0% | | 1.01 | 1.09 | 30.65 |
| imported/sherlock/the-lower | 21654 | 3706.01 ± 4.5% | not timed | not timed | 3617.90 ± 2.4% | 374.33 ± 6.0% | not timed | not timed | 3719.42 ± 6.2% | | 1.00 | 1.02 | 9.90 |
| imported/sherlock/the-upper | 2223 | 28931.42 ± 5.7% | not timed | not timed | 31286.42 ± 1.6% | 4079.28 ± 19.9% | not timed | not timed | 29267.39 ± 6.6% | | 0.99 | 0.92 | 7.09 |
| imported/sherlock/the-casei | 23961 | 3390.60 ± 2.3% | not timed | not timed | 1616.80 ± 2.0% | 55.27 ± 14.4% | not timed | not timed | 3386.90 ± 3.6% | | 1.00 | 2.10 | 61.35 |
| imported/sherlock/everything-greedy | 581881 | 343.94 ± 4.8% | not timed | not timed | 207.73 ± 3.7% | 40.67 ± 30.8% | not timed | not timed | 350.07 ± 4.2% | | 0.98 | 1.66 | 8.46 |
| imported/sherlock/everything-greedy-nl | 594933 | 563.49 ± 1.4% | not timed | not timed | 274.04 ± 1.8% | 50.11 ± 1.7% | not timed | not timed | 567.61 ± 1.7% | | 0.99 | 2.06 | 11.25 |
| imported/sherlock/letters | 447175 | 90.77 ± 2.4% | not timed | not timed | 41.54 ± 2.1% | 9.04 ± 38.3% | not timed | not timed | 90.45 ± 3.9% | | 1.00 | 2.19 | 10.04 |
| imported/sherlock/letters-upper | 14180 | 509.11 ± 5.5% | not timed | not timed | 420.01 ± 3.3% | 39.68 ± 29.1% | not timed | not timed | 514.57 ± 5.6% | | 0.99 | 1.21 | 12.83 |
| imported/sherlock/letters-lower | 432995 | 90.55 ± 1.8% | not timed | not timed | 43.15 ± 1.7% | 7.44 ± 54.4% | not timed | not timed | 90.22 ± 3.9% | | 1.00 | 2.10 | 12.17 |
| imported/sherlock/words | 447639 | 144.69 ± 6.2% | not timed | not timed | 95.58 ± 3.1% | 19.58 ± 12.1% | not timed | not timed | 143.05 ± 25.8% | | 1.01 | 1.51 | 7.39 |
| imported/sherlock/before-holmes | 4073 | 16266.89 ± 3.5% | not timed | not timed | 15481.18 ± 6.5% | 34.69 ± 4.8% | not timed | not timed | 16341.61 ± 2.3% | | 1.00 | 1.05 | 468.99 |
| imported/sherlock/before-after-holmes | 2593 | 16384.34 ± 3.3% | not timed | not timed | 18182.75 ± 2.6% | 35.10 ± 26.8% | not timed | not timed | 16462.40 ± 4.9% | | 1.00 | 0.90 | 466.82 |
| imported/sherlock/holmes-cochar-watson | 150 | 11054.42 ± 13.5% | not timed | not timed | 9161.04 ± 9.2% | 50.00 ± 5.0% | not timed | not timed | 11386.66 ± 4.4% | | 0.97 | 1.21 | 221.07 |
| imported/sherlock/holmes-coword-watson | 14309 | 1434.28 ± 1.1% | not timed | not timed | 1402.76 ± 3.1% | 10.68 ± 3.8% | not timed | not timed | 1441.54 ± 3.4% | | 0.99 | 1.02 | 134.33 |
| imported/sherlock/quotes | 14437 | 1721.44 ± 3.0% | not timed | not timed | 2718.13 ± 4.6% | 50.59 ± 5.8% | not timed | not timed | 1725.40 ± 1.7% | | 1.00 | 0.63 | 34.02 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 43484.03 ± 1.0% | not timed | not timed | 38302.37 ± 3.4% | 56.86 ± 4.4% | not timed | not timed | 43461.41 ± 0.9% | | 1.00 | 1.14 | 764.73 |
| imported/sherlock/word-ending-n | 35297 | 528.96 ± 2.9% | not timed | not timed | 458.90 ± 2.0% | 34.73 ± 28.0% | not timed | not timed | 530.86 ± 3.7% | | 1.00 | 1.15 | 15.23 |
| imported/sherlock/repeated-class-negation | 2130 | 20551.82 ± 3.4% | not timed | not timed | 21811.62 ± 3.8% | 14.28 ± 18.4% | not timed | not timed | 20567.97 ± 10.1% | | 1.00 | 0.94 | 1438.70 |
| imported/sherlock/ing-suffix | 20547 | 661.27 ± 3.4% | not timed | not timed | 580.01 ± 3.2% | 40.65 ± 32.8% | not timed | not timed | 665.24 ± 3.7% | | 0.99 | 1.14 | 16.27 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 2019.90 ± 2.3% | not timed | not timed | 3431.20 ± 2.8% | 30.42 ± 3.6% | not timed | not timed | 2001.84 ± 3.1% | | 1.01 | 0.59 | 66.39 |
| opt/accelerate/whole-line | 239963 | 626.28 ± 2.8% | not timed | not timed | 482.49 ± 2.2% | 118.91 ± 20.3% | not timed | not timed | 625.22 ± 1.3% | | 1.00 | 1.30 | 5.27 |
| opt/accelerate/non-dna | 16745 | 561.08 ± 2.4% | not timed | not timed | 539.58 ± 2.0% | 45.76 ± 29.8% | not timed | not timed | 562.49 ± 3.4% | | 1.00 | 1.04 | 12.26 |
| opt/backtrack/words-english | 40536 | 172.54 ± 3.5% | not timed | not timed | 139.45 ± 1.5% | 29.73 ± 9.8% | not timed | not timed | 175.91 ± 2.9% | | 0.98 | 1.24 | 5.80 |
| opt/fixed-length/too-small-ascii | 0 | 1921.75 ± 22.1% | not timed | not timed | 1068.14 ± 2.1% | 157.93 ± 1.5% | not timed | not timed | 1933.59 ± 23.2% | | 0.99 | 1.80 | 12.17 |
| opt/fixed-length/too-big-ascii | 0 | 17259.59 ± 3.8% | not timed | not timed | 8324.69 ± 2.5% | 198.02 ± 8.7% | not timed | not timed | 17229.20 ± 26.0% | | 1.00 | 2.07 | 87.16 |
| opt/fixed-length/go33484-1 | 0 | 3318220.66 ± 1.8% | not timed | not timed | 1631098.22 ± 3.8% | 114046.74 ± 3.1% | not timed | not timed | 3331452.81 ± 3.1% | | 1.00 | 2.03 | 29.10 |
| opt/fixed-length/go33484-2 | 0 | 3306499.01 ± 1.5% | not timed | not timed | 1617315.10 ± 2.1% | 42454.09 ± 4.5% | not timed | not timed | 3282833.36 ± 3.3% | | 1.01 | 2.04 | 77.88 |
| opt/fixed-length/go33484-3 | 0 | 331288.04 ± 3.4% | not timed | not timed | 156075.27 ± 1.4% | 1235.27 ± 2.6% | not timed | not timed | 324349.49 ± 3.0% | | 1.02 | 2.12 | 268.19 |
| opt/literal-alt/one-pattern | 1 | 728.26 ± 4.3% | not timed | not timed | 676.39 ± 9.1% | 0.60 ± 31.3% | not timed | not timed | 737.78 ± 6.0% | | 0.99 | 1.08 | 1210.74 |
| opt/onepass/fn-predicate | 916 | 570.01 ± 4.5% | not timed | not timed | 496.56 ± 4.5% | 278.83 ± 21.1% | not timed | not timed | 571.45 ± 2.6% | | 1.00 | 1.15 | 2.04 |
| opt/onepass/first-three-words-english | 35128 | 223.96 ± 3.3% | not timed | not timed | 289.55 ± 2.2% | 112.36 ± 12.7% | not timed | not timed | 227.88 ± 4.4% | | 0.98 | 0.77 | 1.99 |
| opt/prefilter/literal-english | 1 | 83704.17 ± 3.0% | not timed | not timed | 63043.58 ± 12.5% | 32926.52 ± 4.3% | not timed | not timed | 84000.48 ± 1.8% | | 1.00 | 1.33 | 2.54 |
| opt/prefilter/literal-casei-english | 1 | 66397.16 ± 1.6% | not timed | not timed | 17328.55 ± 3.9% | 49.93 ± 1.8% | not timed | not timed | 66772.91 ± 1.3% | | 0.99 | 3.83 | 1329.78 |
| opt/prefilter/literal-russian | 1 | 86437.37 ± 1.3% | not timed | not timed | 65527.16 ± 1.7% | 4003.38 ± 0.5% | not timed | not timed | 86671.45 ± 1.8% | | 1.00 | 1.32 | 21.59 |
| opt/prefilter/literal-casei-russian | 1 | 34696.44 ± 1.0% | not timed | not timed | 12571.92 ± 0.8% | 52.77 ± 3.5% | not timed | not timed | 34719.24 ± 1.5% | | 1.00 | 2.76 | 657.47 |
| opt/prefilter/rust-functions | 948 | 19129.28 ± 1.6% | not timed | not timed | 15650.42 ± 4.3% | 2307.20 ± 2.6% | not timed | not timed | 18972.06 ± 2.8% | | 1.01 | 1.22 | 8.29 |
| opt/reverse-anchored/word-end | 1 | 45209747.11 ± 0.7% | not timed | not timed | 35187061.07 ± 0.7% | 80.40 ± 1.0% | not timed | not timed | 48411262.54 ± 0.8% | | 0.93 | 1.28 | 562325.55 |
| opt/reverse-inner/holmes | 2593 | 16654.26 ± 1.2% | not timed | not timed | 18572.35 ± 1.9% | 35.04 ± 2.4% | not timed | not timed | 16617.61 ± 0.9% | | 1.00 | 0.90 | 475.30 |
| opt/reverse-inner/email | 47 | 89331.11 ± 2.5% | not timed | not timed | 95615.75 ± 50.2% | 46.02 ± 3.1% | not timed | not timed | 88610.78 ± 12.3% | | 1.01 | 0.93 | 1941.35 |
| opt/reverse-inner/factored-prefix | 3542 | 677.59 ± 3.9% | not timed | not timed | 671.25 ± 2.7% | 18.64 ± 3.6% | not timed | not timed | 673.31 ± 5.1% | | 1.01 | 1.01 | 36.34 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31733.85 ± 12.0% | not timed | not timed | 689.69 ± 2.4% | 114.02 ± 6.0% | not timed | not timed | 31992.30 ± 1.9% | | 0.99 | 46.01 | 278.33 |
| opt/reverse-inner/no-quadratic-forward | 0 | 797.30 ± 2.9% | not timed | not timed | 316.92 ± 1.7% | 37.49 ± 1.6% | not timed | not timed | 801.37 ± 2.9% | | 0.99 | 2.52 | 21.27 |
| opt/reverse-suffix/holmes | 4073 | 16683.19 ± 2.4% | not timed | not timed | 15944.18 ± 1.6% | 34.90 ± 1.4% | not timed | not timed | 16659.48 ± 1.3% | | 1.00 | 1.05 | 478.07 |
| opt/reverse-suffix/no-quadratic | 0 | 31555.28 ± 3.5% | not timed | not timed | 692.78 ± 1.4% | 117.21 ± 1.9% | not timed | not timed | 31621.00 ± 2.3% | | 1.00 | 45.55 | 269.22 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 250.96 ± 9.8% | not timed | not timed | 225.81 ± 3.2% | 21.72 ± 8.4% | not timed | not timed | 247.74 ± 9.6% | | 1.01 | 1.11 | 11.55 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 245.25 ± 6.5% | not timed | not timed | 254.20 ± 39.3% | 22.20 ± 9.2% | not timed | not timed | 241.92 ± 5.4% | | 1.01 | 0.96 | 11.05 |
| reported/i1095-word-repetition/unicode-search | 512 | 327.42 ± 40.7% | not timed | not timed | 0.76 ± 2.7% | 157.68 ± 1.5% | not timed | not timed | 329.11 ± 26.3% | | 0.99 | 428.18 | 2.08 |
| reported/i1095-word-repetition/ascii-search | 256 | 363.13 ± 1.8% | not timed | not timed | 346.12 ± 1.9% | 146.87 ± 20.5% | not timed | not timed | 362.63 ± 2.7% | | 1.00 | 1.05 | 2.47 |
| reported/i13-subset-regex/original-ascii | 4094 | 13068.98 ± 8.0% | not timed | not timed | 4865.57 ± 4.5% | 14.51 ± 3.9% | not timed | not timed | 13126.26 ± 28.0% | | 1.00 | 2.69 | 900.67 |
| reported/i13-subset-regex/original-unicode | 4094 | 13009.90 ± 2.7% | not timed | not timed | 255.11 ± 3.3% | 14.43 ± 4.2% | not timed | not timed | 13286.60 ± 3.8% | | 0.98 | 51.00 | 901.74 |
| reported/i13-subset-regex/big-ascii | 1955 | 12241.34 ± 4.7% | not timed | not timed | 71.07 ± 7.1% | 12.58 ± 2.1% | not timed | not timed | 12127.86 ± 5.5% | | 1.01 | 172.25 | 972.78 |
| reported/i13-subset-regex/big-unicode | 1955 | 12677.44 ± 2.6% | not timed | not timed | 13.13 ± 56.8% | 12.61 ± 3.5% | not timed | not timed | 12464.86 ± 5.7% | | 1.02 | 965.36 | 1005.41 |
| reported/i13-subset-regex/huge-ascii | 55 | 11568.07 ± 4.5% | not timed | not timed | 12.63 ± 2.8% | 11.76 ± 3.9% | not timed | not timed | 11751.36 ± 5.2% | | 0.98 | 915.95 | 983.50 |
| reported/i13-subset-regex/huge-unicode | 55 | 11444.09 ± 10.4% | not timed | not timed | 12.56 ± 3.1% | 11.80 ± 4.5% | not timed | not timed | 11445.71 ± 26.8% | | 1.00 | 910.84 | 969.55 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 9.39 ± 2.3% | not timed | not timed | 12.41 ± 2.8% | 11.50 ± 2.4% | not timed | not timed | 9.36 ± 4.2% | | 1.00 | 0.76 | 0.82 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 9.33 ± 4.0% | not timed | not timed | 11.37 ± 2.9% | 11.33 ± 3.4% | not timed | not timed | 9.41 ± 2.9% | | 0.99 | 0.82 | 0.82 |
| reported/i787-keywords/ascii | 5674 | 633.32 ± 2.6% | not timed | not timed | 196.31 ± 3.3% | 9.56 ± 2.3% | not timed | not timed | 621.04 ± 2.4% | | 1.02 | 3.23 | 66.22 |
| reported/i787-keywords/opt-ascii | 5674 | 630.17 ± 2.8% | not timed | not timed | 316.82 ± 1.9% | 16.05 ± 21.3% | not timed | not timed | 633.47 ± 2.7% | | 0.99 | 1.99 | 39.25 |
| slow/quadratic-regex-1x | 100 | 9.46 ± 1.7% | not timed | not timed | 7.71 ± 2.7% | 0.07 ± 1.8% | not timed | not timed | 9.68 ± 1.9% | | 0.98 | 1.23 | 132.09 |
| slow/quadratic-regex-2x | 199 | 4.16 ± 2.1% | not timed | not timed | 3.63 ± 2.2% | 0.02 ± 1.4% | not timed | not timed | 4.19 ± 2.0% | | 0.99 | 1.15 | 220.77 |
| slow/quadratic-haystack-1x | 100 | 38.01 ± 5.8% | not timed | not timed | 14.99 ± 2.8% | 1.35 ± 9.0% | not timed | not timed | 38.36 ± 10.8% | | 0.99 | 2.54 | 28.16 |
| slow/quadratic-haystack-2x | 200 | 34.94 ± 44.2% | not timed | not timed | 7.34 ± 6.7% | 0.74 ± 6.4% | not timed | not timed | 34.76 ± 1.9% | | 1.01 | 4.76 | 47.35 |
| unicode/codepoints/any-one | 1112064 | 457.25 ± 4.5% | not timed | not timed | 346.29 ± 1.6% | 24.17 ± 46.5% | not timed | not timed | 449.48 ± 1.7% | | 1.02 | 1.32 | 18.92 |
| unicode/codepoints/any-all | 4382592 | 321.78 ± 2.2% | not timed | not timed | 321.00 ± 2.1% | 181.59 ± 4.2% | not timed | not timed | 319.98 ± 3.1% | | 1.01 | 1.00 | 1.77 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 10.77 ± 2.9% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 661.73 ± 1.2% | not timed | not timed | 668.45 ± 1.8% | 206.36 ± 2.1% | not timed | not timed | 662.02 ± 3.3% | | 1.00 | 0.99 | 3.21 |
| unicode/overlapping-words/ascii | 6156 | 54.85 ± 5.2% | not timed | not timed | 53.11 ± 3.7% | 5.70 ± 3.3% | not timed | not timed | 54.30 ± 7.4% | | 1.01 | 1.03 | 9.62 |
| unicode/overlapping-words/english | 6156 | 29.63 ± 12.9% | not timed | not timed | 6.16 ± 2.4% | 3.43 ± 7.1% | not timed | not timed | 29.74 ± 7.5% | | 1.00 | 4.81 | 8.65 |
| unicode/overlapping-words/russian | 5710 | 12.88 ± 2.2% | not timed | not timed | 5.64 ± 3.8% | 8.78 ± 13.6% | not timed | not timed | 12.73 ± 8.4% | | 1.01 | 2.28 | 1.47 |
| unicode/word/boundary-any-english | 450561 | 155.40 ± 25.8% | not timed | not timed | 96.90 ± 2.6% | 17.10 ± 14.9% | not timed | not timed | 156.77 ± 5.8% | | 0.99 | 1.60 | 9.09 |
| unicode/word/boundary-long-english | 3466 | 650.72 ± 3.7% | not timed | not timed | 646.41 ± 2.8% | 44.92 ± 27.2% | not timed | not timed | 661.78 ± 4.9% | | 0.98 | 1.01 | 14.49 |
| unicode/word/around-holmes-english | 27 | 76335.47 ± 1.8% | not timed | not timed | 60115.29 ± 1.3% | 30.43 ± 0.7% | not timed | not timed | 76306.61 ± 6.1% | | 1.00 | 1.27 | 2508.79 |
| wild/bibleref/long | 874 | 618.93 ± 5.5% | not timed | not timed | 621.58 ± 1.9% | 9.59 ± 6.3% | not timed | not timed | 618.99 ± 3.7% | | 1.00 | 1.00 | 64.51 |
| wild/bibleref/short | 30 | 34.67 ± 10.9% | not timed | not timed | 42.41 ± 3.2% | 20.29 ± 57.3% | not timed | not timed | 34.75 ± 11.7% | | 1.00 | 0.82 | 1.71 |
| wild/bibleref/line | 874 | 588.41 ± 2.8% | not timed | not timed | 309.74 ± 3.0% | 11.96 ± 11.4% | not timed | not timed | 628.86 ± 5.1% | | 0.94 | 1.90 | 49.19 |
| wild/caddy/caddy | 6 | 555.01 ± 11.4% | not timed | not timed | 321.63 ± 3.3% | 98.12 ± 9.5% | not timed | not timed | 554.66 ± 21.8% | | 1.00 | 1.73 | 5.66 |
| wild/dot-star-capture/rust-src-tools | 6 | 1910.96 ± 2.3% | not timed | not timed | 426.62 ± 2.6% | 21.03 ± 1.1% | not timed | not timed | 1905.08 ± 2.7% | | 1.00 | 4.48 | 90.87 |
| wild/ruff/noqa | 84 | 606.93 ± 31.9% | not timed | not timed | 614.57 ± 13.5% | 28.45 ± 4.8% | not timed | not timed | 615.69 ± 2.4% | | 0.99 | 0.99 | 21.34 |
| wild/ruff/unnecessary-coding-comment | 16 | 1213.76 ± 2.1% | not timed | not timed | 813.61 ± 2.1% | 176.16 ± 11.6% | not timed | not timed | 1214.78 ± 2.8% | | 1.00 | 1.49 | 6.89 |
| wild/ruff/string-quote-prefix | 2972 | 1879.39 ± 4.0% | not timed | not timed | 695.96 ± 1.3% | 396.12 ± 28.9% | not timed | not timed | 1878.40 ± 6.5% | | 1.00 | 2.70 | 4.74 |
| wild/ruff/space-around-operator | 1224378 | 288.03 ± 2.8% | not timed | not timed | 259.70 ± 1.7% | 24.51 ± 3.3% | not timed | not timed | 287.80 ± 4.1% | | 1.00 | 1.11 | 11.75 |
| wild/ruff/shebang | 282 | 1248.06 ± 3.4% | not timed | not timed | 483.25 ± 2.1% | 149.06 ± 18.8% | not timed | not timed | 1275.76 ± 2.9% | | 0.98 | 2.58 | 8.37 |
| wild/rustsec-cargo-audit/original-unix | 471 | 27506.52 ± 9.8% | not timed | not timed | 29391.14 ± 5.3% | 10982.13 ± 3.4% | not timed | not timed | 27073.77 ± 3.6% | | 1.02 | 0.94 | 2.50 |
| wild/rustsec-cargo-audit/original-windows | 462 | 26038.93 ± 4.5% | not timed | not timed | 27703.36 ± 2.2% | 9968.94 ± 3.4% | not timed | not timed | 25854.11 ± 5.0% | | 1.01 | 0.94 | 2.61 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 26811.16 ± 4.2% | not timed | not timed | 29090.29 ± 2.2% | 10515.94 ± 1.0% | not timed | not timed | 27160.63 ± 6.1% | | 0.99 | 0.92 | 2.55 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 24471.59 ± 3.8% | not timed | not timed | 29594.20 ± 1.5% | 10700.21 ± 20.2% | not timed | not timed | 24394.16 ± 4.0% | | 1.00 | 0.83 | 2.29 |
| wild/url/search | 234965 | 461.69 ± 4.4% | not timed | not timed | 71.70 ± 5.3% | 3.22 ± 1.3% | not timed | not timed | 472.73 ± 6.9% | | 0.98 | 6.44 | 143.52 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 63.1% | not timed | not timed | 0.01 ± 1.5% | 0.01 ± 16.3% | not timed | not timed | 0.03 ± 76.5% | | 0.96 | 2.82 | 4.88 |
| dictionary/compile/english-15 | 1 | 0.41 ± 5.0% | not timed | not timed | 0.09 ± 9.0% | 0.13 ± 24.9% | not timed | not timed | 0.41 ± 3.4% | | 1.00 | 4.69 | 3.29 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.30 ± 12.3% | not timed | not timed | 0.03 ± 5.8% | 38.40 ± 16.9% | not timed | not timed | 0.30 ± 8.8% | | 1.00 | 11.30 | 0.0078 |
| reported/i1095-word-repetition/ascii-compile | 1 | 52.57 ± 9.1% | not timed | not timed | 17.88 ± 2.8% | 73.25 ± 19.3% | not timed | not timed | 53.53 ± 9.0% | | 0.98 | 2.94 | 0.72 |
| reported/i787-keywords/compile | 1 | 46.78 ± 3.2% | not timed | not timed | 2.94 ± 2.7% | 22.57 ± 17.0% | not timed | not timed | 47.62 ± 1.4% | | 0.98 | 15.94 | 2.07 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 589.03 ± 4.5% | not timed | not timed | 173.23 ± 2.4% | 720.89 ± 10.7% | not timed | not timed | 595.17 ± 11.0% | | 0.99 | 3.40 | 0.82 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 71.30 ± 2.0% | not timed | not timed | 6.61 ± 9.4% | 54.69 ± 38.6% | not timed | not timed | 71.73 ± 2.3% | | 0.99 | 10.79 | 1.30 |
| unicode/compile/one-letter | 53 | 8.99 ± 8.9% | not timed | not timed | 7.04 ± 3.8% | 73.95 ± 13.7% | not timed | not timed | 8.93 ± 14.2% | | 1.01 | 1.28 | 0.12 |
| unicode/compile/fifty-letters | 1 | 1.44 ± 19.2% | not timed | not timed | 0.14 ± 6.9% | 70.78 ± 12.3% | not timed | not timed | 1.47 ± 8.2% | | 0.98 | 10.07 | 0.0203 |
| unicode/compile/fifty-letters-ascii | 1 | 264.46 ± 11.0% | not timed | not timed | 74.81 ± 18.1% | 212.84 ± 21.0% | not timed | not timed | 272.00 ± 6.5% | | 0.97 | 3.54 | 1.24 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 570.07 ± 8.8% | not timed | not timed | 56.13 ± 2.2% | 830.33 ± 7.4% | not timed | not timed | 592.24 ± 9.1% | | 0.96 | 10.16 | 0.69 |
| unicode/compile/match-every-line-ascii | 4 | 999.72 ± 11.9% | not timed | not timed | 185.56 ± 1.6% | 797.29 ± 9.0% | not timed | not timed | 1045.83 ± 3.0% | | 0.96 | 5.39 | 1.25 |
| unicode/compile/negated-class-matches-codepoint | 1 | 489.06 ± 7.9% | not timed | not timed | 59.34 ± 1.4% | 1570.69 ± 5.3% | not timed | not timed | 508.54 ± 7.3% | | 0.96 | 8.24 | 0.31 |
| wild/bibleref/compile | 3 | 8.06 ± 3.4% | not timed | not timed | 2.91 ± 2.4% | 37.48 ± 5.3% | not timed | not timed | 8.14 ± 4.9% | | 0.99 | 2.77 | 0.22 |
| wild/url/compile | 1 | 0.82 ± 15.4% | not timed | not timed | 0.19 ± 4.4% | 0.49 ± 80.3% | not timed | not timed | 0.81 ± 11.0% | | 1.00 | 4.19 | 1.68 |

