# bench-regex

| Field | Value |
|---|---|
| Commit | 793beb4 |
| Version | v0.10.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 9V45 96-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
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
| literal: a word | 217 | 69068.61 ± 0.2% | 16058.71 ± 0.5% | 50.33 ± 1.0% | 55040.76 ± 2.4% | 17152.03 ± 3.4% | 16.52 ± 1.3% | 169.07 ± 9.7% | 69041.27 ± 0.3% | 4.30 | 1.00 | 1.25 | 4.03 |
| literal: a word that is not there | 0 | 88161.83 ± 0.2% | 15390.02 ± 1.3% | 50.38 ± 1.6% | 67856.38 ± 4.9% | 58436.62 ± 2.0% | 16.06 ± 0.4% | 151.59 ± 0.2% | 88116.79 ± 0.5% | 5.73 | 1.00 | 1.30 | 1.51 |
| literal: one of four words | 661 | 20853.69 ± 0.6% | 2321.16 ± 0.9% | 28.72 ± 0.6% | 15069.85 ± 0.8% | 40.35 ± 1.4% | 5.29 ± 0.7% | 13.29 ± 2.4% | 20870.63 ± 0.4% | 8.98 | 1.00 | 1.38 | 516.87 |
| literal: a word in any case | 217 | 62713.54 ± 3.1% | 2516.69 ± 0.4% | 37.12 ± 1.1% | 14954.07 ± 0.2% | 76.60 ± 0.8% | refused | differs | 63006.81 ± 0.8% | 24.92 | 1.00 | 4.19 | 818.67 |
| literal: an href attribute | 33 | 54720.86 ± 0.6% | 760.67 ± 0.1% | 43.04 ± 2.1% | 47377.61 ± 0.9% | 3678.35 ± 6.6% | 11.65 ± 0.6% | 140.58 ± 1.1% | 54673.65 ± 0.5% | 71.94 | 1.00 | 1.15 | 14.88 |
| literal: a word, second text | 123 | 71114.89 ± 1.3% | 8315.93 ± 0.7% | 48.56 ± 5.2% | 52384.13 ± 5.2% | 15958.75 ± 2.3% | 22.27 ± 0.4% | 138.94 ± 0.4% | 71267.21 ± 0.3% | 8.55 | 1.00 | 1.36 | 4.46 |
| class: two capitalized words | 1331 | 1365.90 ± 0.9% | 757.77 ± 0.4% | 47.25 ± 5.2% | 717.23 ± 0.4% | 64.12 ± 11.6% | 14.41 ± 0.3% | 111.34 ± 8.4% | 1366.41 ± 0.5% | 1.80 | 1.00 | 1.90 | 21.30 |
| class: a word that ends in ing | 3399 | 730.07 ± 0.5% | 731.24 ± 0.5% | 32.74 ± 1.2% | 672.77 ± 0.3% | 47.90 ± 11.0% | 8.28 ± 0.2% | 31.92 ± 1.6% | 730.49 ± 0.4% | 1.00 | 1.00 | 1.09 | 15.24 |
| class: a word in capitals | 2332 | 2020.81 ± 3.3% | 760.80 ± 0.6% | 48.34 ± 5.8% | 700.83 ± 0.2% | 69.49 ± 6.2% | 17.25 ± 0.5% | 143.33 ± 1.2% | 2038.99 ± 1.6% | 2.66 | 0.99 | 2.88 | 29.08 |
| class: a number | 8288 | 4344.74 ± 0.3% | 1066.94 ± 1.3% | 46.18 ± 5.8% | 2385.90 ± 0.2% | 69.43 ± 19.7% | 0.47 ± 0.6% | 102.07 ± 1.2% | 4250.87 ± 0.5% | 4.07 | 1.02 | 1.82 | 62.58 |
| class: two capitalized words, second text | 5359 | 650.00 ± 0.7% | 657.10 ± 0.7% | 42.81 ± 1.0% | 599.01 ± 0.2% | 54.48 ± 7.7% | 18.69 ± 0.1% | 101.13 ± 0.9% | 652.39 ± 2.8% | 0.99 | 1.00 | 1.09 | 11.93 |
| other: a word between two words | 6104 | 1200.95 ± 0.6% | 754.44 ± 0.4% | 42.09 ± 1.1% | 1020.15 ± 0.8% | 178.00 ± 8.5% | 10.84 ± 0.2% | 119.87 ± 1.3% | 1188.42 ± 0.5% | 1.59 | 1.01 | 1.18 | 6.75 |
| other: a number before a unit, second text | 1481 | 13538.55 ± 0.9% | 1589.93 ± 2.5% | 47.06 ± 1.6% | 11223.11 ± 0.4% | 63.86 ± 16.4% | 19.61 ± 0.4% | 112.22 ± 0.7% | 13576.74 ± 1.1% | 8.52 | 1.00 | 1.21 | 211.99 |
| other: a heading's start tag | 110 | 31334.13 ± 0.8% | 923.03 ± 0.1% | 47.01 ± 1.2% | 3483.37 ± 1.0% | 2699.03 ± 5.0% | 14.41 ± 2.2% | 174.14 ± 6.8% | 31170.76 ± 1.2% | 33.95 | 1.01 | 9.00 | 11.61 |
| other: a whole word | 217 | 41959.38 ± 0.3% | 751.35 ± 0.1% | 48.73 ± 0.5% | 38451.99 ± 11.1% | 78.32 ± 4.1% | 13.83 ± 0.4% | 88.10 ± 1.1% | 42002.77 ± 0.3% | 55.84 | 1.00 | 1.09 | 535.75 |
| other: a line's first word, second text | 3716 | 4328.84 ± 0.5% | 746.82 ± 0.8% | 52.57 ± 1.5% | 3676.96 ± 0.6% | 104.89 ± 4.4% | refused | refused | 4339.48 ± 1.3% | 5.80 | 1.00 | 1.18 | 41.27 |
| other: fourteen octets before an x | 87 | 49871.19 ± 0.9% | 356.51 ± 0.5% | 13.02 ± 1.1% | 5180.72 ± 0.5% | 14.89 ± 1.3% | differs | 26.52 ± 1.8% | 50107.27 ± 3.7% | 139.89 | 1.00 | 9.63 | 3349.82 |
| other: a Greek word | 21815 | 743.30 ± 0.9% | 570.16 ± 0.2% | 59.84 ± 2.4% | 385.55 ± 2.4% | 85.20 ± 3.4% | differs | refused | 745.27 ± 0.4% | 1.30 | 1.00 | 1.93 | 8.72 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 38.37 ± 0.5% | 39.73 ± 1.2% | 1.75 ± 0.5% | 24.35 ± 0.1% | 3.83 ± 3.6% | differs | 6.08 ± 6.8% | 39.46 ± 1.2% | 0.97 | 0.97 | 1.58 | 10.02 |
| a UUID | 32895 | 36.03 ± 0.8% | 36.09 ± 0.3% | 1.30 ± 0.6% | 19.10 ± 0.1% | 3.76 ± 1.1% | 0.78 ± 0.2% | 4.92 ± 1.0% | 36.06 ± 0.4% | 1.00 | 1.00 | 1.89 | 9.58 |
| an IPv4 address | 33176 | 49.68 ± 0.5% | 49.34 ± 0.4% | 3.73 ± 2.1% | 36.33 ± 0.2% | 9.53 ± 2.5% | differs | 6.19 ± 1.2% | 50.46 ± 1.3% | 1.01 | 0.98 | 1.37 | 5.21 |
| a date and time | 32954 | 48.80 ± 0.4% | 49.52 ± 0.2% | 2.80 ± 11.6% | 27.38 ± 0.4% | 11.45 ± 6.3% | 1.35 ± 0.8% | 12.24 ± 5.5% | 48.57 ± 3.8% | 0.99 | 1.00 | 1.78 | 4.26 |
| a field path | 32606 | 42.61 ± 5.1% | 42.66 ± 0.2% | 1.98 ± 1.2% | 29.00 ± 0.2% | 4.97 ± 1.2% | differs | 4.31 ± 14.3% | 42.72 ± 0.6% | 1.00 | 1.00 | 1.47 | 8.58 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 15.87 ± 0.6% | 15.45 ± 0.2% | 15.68 ± 0.6% | 18.19 ± 0.6% | 8.07 ± 13.6% | 1.11 ± 3.7% | none | 15.76 ± 0.9% | 1.03 | 1.01 | 0.87 | 1.97 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 382.15 ± 1.2% | 382.04 ± 5.4% | 451.64 ± 6.8% | 144.36 ± 1.4% | 354.06 ± 1.1% | 932.80 ± 2.0% | 6102.96 ± 0.5% | 383.14 ± 0.6% | 1.00 | 1.00 | 2.65 | 1.08 |
| a UUID | 62 | 254.51 ± 2.4% | 254.72 ± 2.5% | 282.76 ± 7.9% | 77.71 ± 1.4% | 170.96 ± 1.2% | 326.41 ± 1.4% | 7308.71 ± 1.8% | 251.83 ± 2.0% | 1.00 | 1.01 | 3.28 | 1.49 |
| an IPv4 address | 29 | 708.88 ± 1.6% | 710.82 ± 1.5% | 987.33 ± 1.9% | 126.47 ± 1.7% | 219.74 ± 2.0% | 577.63 ± 0.7% | 13266.02 ± 0.3% | 707.08 ± 1.4% | 1.00 | 1.00 | 5.61 | 3.23 |
| a date and time | 56 | 524.93 ± 0.9% | 524.85 ± 8.7% | 656.06 ± 0.2% | 119.98 ± 0.5% | 239.26 ± 4.8% | 604.07 ± 1.4% | 7705.92 ± 8.3% | 525.49 ± 0.5% | 1.00 | 1.00 | 4.38 | 2.19 |
| a field path | 39 | 385.42 ± 1.5% | 383.75 ± 0.8% | 455.53 ± 0.5% | 132.10 ± 1.7% | 333.77 ± 0.8% | 957.79 ± 0.7% | 7714.74 ± 0.6% | 385.01 ± 0.6% | 1.00 | 1.00 | 2.92 | 1.15 |
| literal: a word | 7 | 1127.20 ± 0.9% | 1206.91 ± 1.4% | 2127.28 ± 1.3% | 897.07 ± 1.5% | 1095.50 ± 0.6% | 1936.89 ± 0.7% | 40439.62 ± 11.7% | 1125.28 ± 1.5% | 0.93 | 1.00 | 1.26 | 1.03 |
| literal: a word that is not there | 8 | 1054.71 ± 5.2% | 1139.93 ± 6.0% | 1928.98 ± 0.9% | 817.60 ± 0.6% | 1061.50 ± 3.2% | 1844.34 ± 0.7% | 39810.81 ± 1.2% | 1056.60 ± 1.0% | 0.93 | 1.00 | 1.29 | 0.99 |
| literal: one of four words | 26 | 421.22 ± 0.6% | 649.84 ± 0.7% | 845.60 ± 1.7% | 69.84 ± 9.5% | 416.63 ± 1.0% | 693.62 ± 0.5% | 25002.17 ± 2.0% | 422.49 ± 1.1% | 0.65 | 1.00 | 6.03 | 1.01 |
| literal: a word in any case | 11 | 746.83 ± 1.7% | 789.79 ± 2.9% | 1155.49 ± 1.2% | 24.57 ± 1.0% | 1152.29 ± 12.2% | refused | 36718.15 ± 0.6% | 745.08 ± 1.2% | 0.95 | 1.00 | 30.40 | 0.65 |
| literal: an href attribute | 12 | 575.36 ± 2.0% | 602.25 ± 1.8% | 793.01 ± 1.1% | 63.84 ± 0.5% | 798.99 ± 2.1% | 1556.24 ± 0.4% | 30813.84 ± 2.7% | 577.31 ± 1.2% | 0.96 | 1.00 | 9.01 | 0.72 |
| literal: a word, second text | 10 | 985.20 ± 1.1% | 1076.28 ± 5.0% | 1740.56 ± 6.5% | 711.57 ± 2.0% | 901.40 ± 9.0% | 1587.46 ± 1.1% | 39043.24 ± 0.2% | 981.84 ± 1.5% | 0.92 | 1.00 | 1.38 | 1.09 |
| class: two capitalized words | 23 | 793.71 ± 0.6% | 849.12 ± 1.1% | 1242.05 ± 1.5% | 163.43 ± 1.5% | 852.57 ± 1.0% | 1491.60 ± 0.8% | 10114.86 ± 0.1% | 788.59 ± 0.7% | 0.93 | 1.01 | 4.86 | 0.93 |
| class: a word that ends in ing | 9 | 940.57 ± 7.3% | 1076.63 ± 1.8% | 1871.52 ± 0.4% | 212.82 ± 0.9% | 1182.41 ± 1.4% | 2272.76 ± 0.7% | 26051.16 ± 1.2% | 942.56 ± 1.1% | 0.87 | 1.00 | 4.42 | 0.80 |
| class: a word in capitals | 16 | 901.73 ± 0.8% | 978.57 ± 1.0% | 1563.73 ± 1.3% | 215.29 ± 1.2% | 1259.95 ± 11.2% | 2094.88 ± 0.9% | 13071.58 ± 0.1% | 902.67 ± 1.7% | 0.92 | 1.00 | 4.19 | 0.72 |
| class: a number | 6 | 1116.68 ± 0.8% | 1227.30 ± 1.0% | 2210.48 ± 2.2% | 61.20 ± 1.3% | 2288.41 ± 1.5% | 3821.67 ± 0.5% | 32979.98 ± 1.0% | 1118.02 ± 0.5% | 0.91 | 1.00 | 18.25 | 0.49 |
| class: two capitalized words, second text | 23 | 791.67 ± 4.1% | 853.85 ± 1.2% | 1249.64 ± 1.1% | 165.17 ± 2.4% | 855.92 ± 0.8% | 1457.93 ± 0.3% | 10098.39 ± 3.7% | 794.20 ± 2.5% | 0.93 | 1.00 | 4.79 | 0.92 |
| other: a word between two words | 13 | 909.20 ± 2.5% | 951.96 ± 5.1% | 1488.03 ± 3.1% | 222.78 ± 0.5% | 810.16 ± 1.2% | 1621.79 ± 0.7% | 24756.76 ± 0.9% | 910.86 ± 0.6% | 0.96 | 1.00 | 4.08 | 1.12 |
| other: a number before a unit, second text | 15 | 662.12 ± 1.3% | 757.99 ± 2.2% | 1113.02 ± 1.4% | 58.95 ± 1.0% | 988.43 ± 10.0% | 1788.66 ± 8.2% | 24020.93 ± 0.6% | 665.28 ± 1.0% | 0.87 | 1.00 | 11.23 | 0.67 |
| other: a heading's start tag | 13 | 595.72 ± 6.7% | 611.93 ± 3.2% | 816.06 ± 1.1% | 61.48 ± 0.3% | 989.69 ± 1.1% | 1745.99 ± 0.2% | 26821.17 ± 1.2% | 598.03 ± 2.0% | 0.97 | 1.00 | 9.69 | 0.60 |
| other: a whole word | 11 | 987.01 ± 2.7% | 1048.60 ± 2.7% | 1684.74 ± 0.8% | 195.26 ± 2.7% | 956.13 ± 9.1% | 1689.09 ± 4.7% | 41068.54 ± 0.6% | 988.00 ± 2.8% | 0.94 | 1.00 | 5.05 | 1.03 |
| other: a line's first word, second text | 17 | 896.43 ± 1.4% | 988.10 ± 1.4% | 1626.48 ± 7.9% | 207.24 ± 0.5% | 1120.78 ± 1.1% | refused | refused | 895.91 ± 1.8% | 0.91 | 1.00 | 4.33 | 0.80 |
| other: fourteen octets before an x | 16 | 173.34 ± 0.8% | 247.12 ± 1.2% | 282.44 ± 0.9% | 23.38 ± 4.3% | 728.99 ± 9.1% | 790.07 ± 0.9% | 21115.46 ± 0.1% | 173.25 ± 0.7% | 0.70 | 1.00 | 7.41 | 0.24 |
| other: a Greek word | 8 | 759.06 ± 1.0% | 1017.68 ± 2.4% | 1766.02 ± 1.6% | 77.77 ± 1.0% | 2251.67 ± 1.2% | 3587.39 ± 0.8% | refused | 762.15 ± 0.8% | 0.75 | 1.00 | 9.76 | 0.34 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 71874.51 ± 0.8% | not timed | not timed | 46709.02 ± 1.7% | 3693.67 ± 18.0% | not timed | not timed | 71986.29 ± 1.4% | | 1.00 | 1.54 | 19.46 |
| 01-literal/sherlock-casei-en | 522 | 69831.27 ± 1.2% | not timed | not timed | 12025.37 ± 0.6% | 54.46 ± 8.6% | not timed | not timed | 70226.32 ± 2.2% | | 0.99 | 5.81 | 1282.33 |
| 01-literal/sherlock-ru | 724 | 68750.16 ± 1.5% | not timed | not timed | 45023.64 ± 3.8% | 2477.55 ± 3.1% | not timed | not timed | 68587.18 ± 1.6% | | 1.00 | 1.53 | 27.75 |
| 01-literal/sherlock-casei-ru | 746 | 15551.14 ± 1.8% | not timed | not timed | 9758.54 ± 3.3% | 59.42 ± 2.4% | not timed | not timed | 15564.10 ± 1.6% | | 1.00 | 1.59 | 261.71 |
| 01-literal/sherlock-zh | 30 | 83608.13 ± 0.4% | not timed | not timed | 61324.08 ± 1.2% | 2209.57 ± 0.5% | not timed | not timed | 83834.12 ± 0.3% | | 1.00 | 1.36 | 37.84 |
| 02-literal-alternate/sherlock-en | 714 | 17663.86 ± 0.2% | not timed | not timed | 14028.89 ± 0.2% | 30.38 ± 0.9% | not timed | not timed | 17681.17 ± 0.3% | | 1.00 | 1.26 | 581.49 |
| 02-literal-alternate/sherlock-casei-en | 725 | 3183.86 ± 7.8% | not timed | not timed | 3053.52 ± 1.3% | 18.77 ± 2.8% | not timed | not timed | 3177.77 ± 6.5% | | 1.00 | 1.04 | 169.58 |
| 02-literal-alternate/sherlock-ru | 899 | 13168.10 ± 1.1% | not timed | not timed | 7715.45 ± 4.6% | 39.68 ± 0.5% | not timed | not timed | 13178.99 ± 0.2% | | 1.00 | 1.71 | 331.86 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2854.79 ± 0.7% | not timed | not timed | 1498.35 ± 2.4% | 16.63 ± 2.6% | not timed | not timed | 2860.92 ± 2.9% | | 1.00 | 1.91 | 171.68 |
| 02-literal-alternate/sherlock-zh | 207 | 24937.75 ± 0.8% | not timed | not timed | 16493.26 ± 0.3% | 56.02 ± 1.4% | not timed | not timed | 25086.18 ± 1.5% | | 0.99 | 1.51 | 445.18 |
| 03-date/ascii | 111817 | 191.85 ± 0.6% | not timed | not timed | 127.10 ± 0.5% | 0.33 ± 8.2% | not timed | not timed | 191.87 ± 0.4% | | 1.00 | 1.51 | 584.73 |
| 04-ruff-noqa/real | 84 | 706.02 ± 0.1% | not timed | not timed | 699.77 ± 0.4% | 31.98 ± 1.6% | not timed | not timed | 693.11 ± 0.3% | | 1.02 | 1.01 | 22.08 |
| 04-ruff-noqa/tweaked | 44 | 1252.84 ± 0.3% | not timed | not timed | 724.57 ± 0.8% | 506.84 ± 0.7% | not timed | not timed | 1216.94 ± 10.8% | | 1.03 | 1.73 | 2.47 |
| 05-lexer-veryl/single | 124800 | 7.32 ± 2.8% | not timed | not timed | 8.06 ± 1.4% | 0.36 ± 6.5% | not timed | not timed | 7.33 ± 2.5% | | 1.00 | 0.91 | 20.10 |
| 06-cloud-flare-redos/original | 107 | 616.67 ± 0.4% | not timed | not timed | 298.29 ± 0.9% | 40.86 ± 7.2% | not timed | not timed | 615.27 ± 1.6% | | 1.00 | 2.07 | 15.09 |
| 06-cloud-flare-redos/simplified-short | 102 | 605.88 ± 6.3% | not timed | not timed | 312.50 ± 0.6% | 44.03 ± 1.5% | not timed | not timed | 601.96 ± 4.8% | | 1.01 | 1.94 | 13.76 |
| 06-cloud-flare-redos/simplified-long | 10000 | 723.00 ± 0.1% | not timed | not timed | 337.04 ± 0.2% | 47.44 ± 0.2% | not timed | not timed | 722.86 ± 0.3% | | 1.00 | 2.15 | 15.24 |
| 07-unicode-character-data/parse-line | 558784 | 339.55 ± 2.6% | not timed | not timed | 268.39 ± 0.5% | 70.10 ± 1.8% | not timed | not timed | 340.02 ± 2.2% | | 1.00 | 1.27 | 4.84 |
| 08-words/all-english | 56691 | 178.75 ± 0.8% | not timed | not timed | 111.09 ± 1.7% | 19.91 ± 13.1% | not timed | not timed | 178.51 ± 11.2% | | 1.00 | 1.61 | 8.98 |
| 08-words/long-english | 839 | 764.62 ± 0.7% | not timed | not timed | 727.38 ± 0.1% | 52.19 ± 0.9% | not timed | not timed | 765.14 ± 0.2% | | 1.00 | 1.05 | 14.65 |
| 09-aws-keys/full | 0 | 1357.79 ± 0.1% | not timed | not timed | 732.76 ± 5.5% | 102.06 ± 3.8% | not timed | not timed | 1345.56 ± 0.3% | | 1.01 | 1.85 | 13.30 |
| 09-aws-keys/quick | 0 | 1619.79 ± 1.1% | not timed | not timed | 1286.96 ± 1.1% | 580.30 ± 0.7% | not timed | not timed | 1620.20 ± 0.2% | | 1.00 | 1.26 | 2.79 |
| 10-bounded-repeat/letters-en | 1833 | 860.89 ± 0.3% | not timed | not timed | 770.91 ± 0.7% | 31.18 ± 19.4% | not timed | not timed | 866.85 ± 0.5% | | 0.99 | 1.12 | 27.61 |
| 10-bounded-repeat/letters-ru | 3475 | 739.54 ± 0.3% | not timed | not timed | 671.49 ± 0.1% | 32.70 ± 13.0% | not timed | not timed | 735.62 ± 1.9% | | 1.01 | 1.10 | 22.61 |
| 10-bounded-repeat/context | 53 | 152.78 ± 0.9% | not timed | not timed | 97.20 ± 1.4% | 31.04 ± 5.0% | not timed | not timed | 155.14 ± 1.4% | | 0.98 | 1.57 | 4.92 |
| 10-bounded-repeat/capitals | 11 | 793.46 ± 7.4% | not timed | not timed | 751.57 ± 0.2% | 55.56 ± 1.3% | not timed | not timed | 793.09 ± 8.1% | | 1.00 | 1.06 | 14.28 |
| 11-unstructured-to-json/extract | 600 | 114.34 ± 21.8% | not timed | not timed | 110.10 ± 0.6% | 76.64 ± 0.8% | not timed | not timed | 114.24 ± 3.5% | | 1.00 | 1.04 | 1.49 |
| 12-dictionary/single | 1 | 674.12 ± 1.3% | not timed | not timed | 652.31 ± 0.2% | 0.65 ± 2.1% | not timed | not timed | 677.77 ± 0.7% | | 0.99 | 1.03 | 1040.29 |
| 14-quadratic/1x | 100 | 43.55 ± 0.2% | not timed | not timed | 17.85 ± 8.7% | 1.52 ± 5.4% | not timed | not timed | 42.70 ± 11.2% | | 1.02 | 2.44 | 28.66 |
| 14-quadratic/2x | 200 | 38.97 ± 1.0% | not timed | not timed | 8.31 ± 0.4% | 0.83 ± 2.4% | not timed | not timed | 38.01 ± 12.0% | | 1.03 | 4.69 | 46.98 |
| 14-quadratic/10x | 1000 | 23.09 ± 0.6% | not timed | not timed | 1.54 ± 0.0% | 0.18 ± 1.3% | not timed | not timed | 22.62 ± 0.4% | | 1.02 | 15.04 | 126.73 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.82 ± 1.3% | not timed | not timed | 0.56 ± 0.9% | 0.90 ± 4.1% | not timed | not timed | 1.82 ± 3.2% | | 1.00 | 3.22 | 2.03 |
| 04-ruff-noqa/compile-real | 1 | 188.13 ± 3.0% | not timed | not timed | 22.41 ± 0.5% | 237.97 ± 1.8% | not timed | not timed | 188.83 ± 1.4% | | 1.00 | 8.40 | 0.79 |
| 05-lexer-veryl/compile-single | 1 | 22.91 ± 2.0% | not timed | not timed | 4.09 ± 0.9% | 11.37 ± 1.5% | not timed | not timed | 22.82 ± 3.1% | | 1.00 | 5.60 | 2.02 |
| 07-unicode-character-data/compile | 1 | 193.28 ± 1.1% | not timed | not timed | 41.49 ± 3.9% | 64.57 ± 1.5% | not timed | not timed | 193.44 ± 1.2% | | 1.00 | 4.66 | 2.99 |
| 09-aws-keys/compile-full | 1 | 78.54 ± 2.1% | not timed | not timed | 13.21 ± 1.2% | 39.41 ± 6.8% | not timed | not timed | 78.18 ± 1.1% | | 1.00 | 5.95 | 1.99 |
| 09-aws-keys/compile-quick | 1 | 291.89 ± 2.5% | not timed | not timed | 81.77 ± 0.4% | 227.21 ± 1.8% | not timed | not timed | 293.51 ± 1.2% | | 0.99 | 3.57 | 1.28 |
| 10-bounded-repeat/compile-context | 1 | 86.98 ± 1.7% | not timed | not timed | 18.35 ± 1.7% | 27.93 ± 6.8% | not timed | not timed | 87.14 ± 0.8% | | 1.00 | 4.74 | 3.11 |
| 10-bounded-repeat/compile-capitals | 1 | 128.85 ± 1.2% | not timed | not timed | 13.31 ± 0.2% | 40.04 ± 2.7% | not timed | not timed | 129.05 ± 11.9% | | 1.00 | 9.68 | 3.22 |
| 11-unstructured-to-json/compile | 1 | 302.89 ± 0.9% | not timed | not timed | 68.09 ± 11.3% | 118.39 ± 2.5% | not timed | not timed | 303.54 ± 0.9% | | 1.00 | 4.45 | 2.56 |
| 12-dictionary/compile-single | 1 | 0.47 ± 2.8% | not timed | not timed | 0.10 ± 21.3% | 0.15 ± 16.4% | not timed | not timed | 0.47 ± 0.8% | | 0.99 | 4.59 | 3.18 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 10.56 ± 8.4% | not timed | not timed | 10.50 ± 15.7% | 0.91 ± 8.3% | not timed | not timed | 10.52 ± 7.9% | | 1.00 | 1.01 | 11.60 |
| dictionary/search/english-10 | 690 | 509.23 ± 6.8% | not timed | not timed | 238.28 ± 2.2% | 0.01 ± 1.3% | not timed | not timed | 510.73 ± 6.7% | | 1.00 | 2.14 | 47002.94 |
| dictionary/search/english-15 | 15 | 673.46 ± 0.8% | not timed | not timed | 649.53 ± 0.2% | 0.62 ± 1.3% | not timed | not timed | 677.90 ± 1.1% | | 0.99 | 1.04 | 1093.35 |
| folly/awyer-inn-busted | 1 | 38015.23 ± 0.5% | not timed | not timed | 172.27 ± 0.1% | 74.41 ± 2.1% | not timed | not timed | 38053.08 ± 0.6% | | 1.00 | 220.67 | 510.87 |
| folly/literal-never-match-rare | 0 | 88919.77 ± 0.4% | not timed | not timed | 70735.05 ± 0.1% | 94385.32 ± 1.0% | not timed | not timed | 89029.02 ± 0.1% | | 1.00 | 1.26 | 0.94 |
| folly/literal-never-match-frequent | 0 | 73844.16 ± 0.6% | not timed | not timed | 68554.20 ± 0.1% | 3145.84 ± 0.7% | not timed | not timed | 74194.96 ± 3.6% | | 1.00 | 1.08 | 23.47 |
| folly/literal-never-match-tricksy | 1 | 42471.72 ± 2.0% | not timed | not timed | 8934.96 ± 2.1% | 3905.80 ± 5.3% | not timed | not timed | 42377.21 ± 11.4% | | 1.00 | 4.75 | 10.87 |
| grep/every-line | 239963 | 1877.97 ± 18.8% | not timed | not timed | 1340.15 ± 0.1% | 565.91 ± 17.0% | not timed | not timed | 1872.50 ± 3.0% | | 1.00 | 1.40 | 3.32 |
| grep/long-words-ascii | 5073 | 762.06 ± 1.4% | not timed | not timed | 636.00 ± 0.3% | 68.95 ± 6.1% | not timed | not timed | 751.92 ± 0.5% | | 1.01 | 1.20 | 11.05 |
| imported/leipzig/twain | 811 | 79897.93 ± 1.6% | not timed | not timed | 63096.75 ± 1.7% | 15741.93 ± 9.5% | not timed | not timed | 80035.53 ± 0.2% | | 1.00 | 1.27 | 5.08 |
| imported/leipzig/twain-insensitive | 965 | 23656.07 ± 0.7% | not timed | not timed | 17980.93 ± 0.8% | 68.12 ± 3.5% | not timed | not timed | 23717.02 ± 2.1% | | 1.00 | 1.32 | 347.27 |
| imported/leipzig/shing | 1540 | 44985.58 ± 3.0% | not timed | not timed | 29557.21 ± 1.1% | 54.77 ± 0.3% | not timed | not timed | 45123.81 ± 3.0% | | 1.00 | 1.52 | 821.33 |
| imported/leipzig/huck-saw | 262 | 36120.84 ± 0.2% | not timed | not timed | 24958.87 ± 0.2% | 54.95 ± 5.2% | not timed | not timed | 36104.33 ± 0.1% | | 1.00 | 1.45 | 657.30 |
| imported/leipzig/word-ending-nn | 262 | 750.94 ± 0.2% | not timed | not timed | 751.56 ± 0.1% | 39.44 ± 0.6% | not timed | not timed | 751.79 ± 0.1% | | 1.00 | 1.00 | 19.04 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 15153.65 ± 3.5% | not timed | not timed | 5827.42 ± 0.2% | 15.88 ± 1.6% | not timed | not timed | 15061.60 ± 2.8% | | 1.01 | 2.60 | 954.06 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 29480.31 ± 0.6% | not timed | not timed | 22968.16 ± 0.1% | 30.81 ± 1.0% | not timed | not timed | 29507.26 ± 1.0% | | 1.00 | 1.28 | 956.81 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 6934.14 ± 0.8% | not timed | not timed | 1204.70 ± 0.8% | 18.82 ± 1.1% | not timed | not timed | 6949.42 ± 0.5% | | 1.00 | 5.76 | 368.53 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 24992.48 ± 0.2% | not timed | not timed | 749.13 ± 0.5% | 18.56 ± 1.5% | not timed | not timed | 25046.30 ± 0.3% | | 1.00 | 33.36 | 1346.38 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 23344.68 ± 0.2% | not timed | not timed | 749.81 ± 0.2% | 16.31 ± 1.0% | not timed | not timed | 23409.49 ± 0.3% | | 1.00 | 31.13 | 1431.33 |
| imported/leipzig/tom-river | 2 | 17274.00 ± 1.7% | not timed | not timed | 18161.79 ± 0.2% | 54.53 ± 0.8% | not timed | not timed | 17430.78 ± 1.2% | | 0.99 | 0.95 | 316.76 |
| imported/leipzig/ing | 78424 | 733.84 ± 0.6% | not timed | not timed | 698.10 ± 0.7% | 46.67 ± 6.1% | not timed | not timed | 736.48 ± 0.7% | | 1.00 | 1.05 | 15.73 |
| imported/leipzig/ing-whitespace | 55248 | 2491.68 ± 1.0% | not timed | not timed | 2964.00 ± 0.3% | 33.96 ± 3.6% | not timed | not timed | 2497.65 ± 0.4% | | 1.00 | 0.84 | 73.38 |
| imported/leipzig/awyer-inn | 209 | 13446.39 ± 0.2% | not timed | not timed | 18427.75 ± 0.8% | 35.72 ± 2.9% | not timed | not timed | 13474.35 ± 0.4% | | 1.00 | 0.73 | 376.43 |
| imported/leipzig/quotes-bounded | 8886 | 2990.48 ± 0.6% | not timed | not timed | 4104.69 ± 0.1% | 59.77 ± 7.8% | not timed | not timed | 2990.73 ± 0.5% | | 1.00 | 0.73 | 50.04 |
| imported/leipzig/non-ascii-alternate | 2 | 67074.34 ± 1.2% | not timed | not timed | 25946.32 ± 0.4% | 85.94 ± 9.0% | not timed | not timed | 67208.41 ± 0.4% | | 1.00 | 2.59 | 780.45 |
| imported/leipzig/math-symbols | 69 | 4457.24 ± 1.2% | not timed | not timed | 752.26 ± 0.4% | 59.11 ± 0.7% | not timed | not timed | 4439.27 ± 4.2% | | 1.00 | 5.93 | 75.41 |
| imported/leipzig/bounded-strings-ending-z | 0 | 751.65 ± 0.1% | not timed | not timed | 752.41 ± 0.1% | 36.52 ± 0.7% | not timed | not timed | 751.61 ± 0.1% | | 1.00 | 1.00 | 20.58 |
| imported/lh3lh3-reb/uri | 17549 | 1375.70 ± 0.6% | not timed | not timed | 1584.77 ± 0.9% | 42.13 ± 2.6% | not timed | not timed | 1370.94 ± 0.9% | | 1.00 | 0.87 | 32.66 |
| imported/lh3lh3-reb/email | 15057 | 2020.21 ± 1.1% | not timed | not timed | 1538.65 ± 0.4% | 45.53 ± 3.2% | not timed | not timed | 2010.20 ± 1.7% | | 1.00 | 1.31 | 44.37 |
| imported/lh3lh3-reb/date | 668 | 1587.70 ± 0.7% | not timed | not timed | 1357.14 ± 0.5% | 73.46 ± 4.2% | not timed | not timed | 1585.49 ± 0.7% | | 1.00 | 1.17 | 21.61 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 986.28 ± 0.4% | not timed | not timed | 565.87 ± 0.3% | 23.44 ± 2.8% | not timed | not timed | 976.43 ± 0.4% | | 1.01 | 1.74 | 42.08 |
| imported/mariomka/email | 92 | 52424.70 ± 1.6% | not timed | not timed | 76580.09 ± 1.5% | 52.38 ± 1.4% | not timed | not timed | 52331.28 ± 1.3% | | 1.00 | 0.68 | 1000.93 |
| imported/mariomka/uri | 5301 | 8828.14 ± 1.4% | not timed | not timed | 9784.14 ± 2.2% | 52.89 ± 0.6% | not timed | not timed | 8948.25 ± 1.9% | | 0.99 | 0.90 | 166.92 |
| imported/mariomka/ip | 5 | 3049.14 ± 2.6% | not timed | not timed | 3009.66 ± 0.5% | 33.27 ± 1.1% | not timed | not timed | 3046.63 ± 2.7% | | 1.00 | 1.01 | 91.65 |
| imported/rsc/no-exponential | 0 | 1169.96 ± 0.4% | not timed | not timed | 673.75 ± 1.1% | 36.91 ± 1.2% | not timed | not timed | 1188.75 ± 0.4% | | 0.98 | 1.74 | 31.70 |
| imported/rsc/literal | 1 | 4285.45 ± 2.1% | not timed | not timed | 3190.48 ± 0.5% | 355.34 ± 14.7% | not timed | not timed | 4292.12 ± 2.1% | | 1.00 | 1.34 | 12.06 |
| imported/rsc/not-literal | 2 | 1706.96 ± 1.8% | not timed | not timed | 1432.30 ± 0.6% | 79.40 ± 5.9% | not timed | not timed | 1708.52 ± 1.1% | | 1.00 | 1.19 | 21.50 |
| imported/rsc/match-class | 1 | 3245.15 ± 2.1% | not timed | not timed | 3218.87 ± 0.9% | 102.87 ± 10.7% | not timed | not timed | 3235.92 ± 3.2% | | 1.00 | 1.01 | 31.55 |
| imported/rsc/match-class-in-range | 1 | 3204.45 ± 0.9% | not timed | not timed | 4998.26 ± 2.0% | 104.91 ± 6.5% | not timed | not timed | 3206.23 ± 5.0% | | 1.00 | 0.64 | 30.55 |
| imported/rsc/match-class-unicode | 1 | 730.57 ± 6.4% | not timed | not timed | 690.26 ± 5.0% | 125.09 ± 1.5% | not timed | not timed | 732.52 ± 0.1% | | 1.00 | 1.06 | 5.84 |
| imported/rsc/anchored-literal-short-non-match | 0 | 2279.26 ± 2.4% | not timed | not timed | 1827.44 ± 8.3% | 472.85 ± 4.0% | not timed | not timed | 2288.69 ± 0.2% | | 1.00 | 1.25 | 4.82 |
| imported/rsc/anchored-literal-long-non-match | 0 | 34129.54 ± 1.1% | not timed | not timed | 27418.84 ± 0.9% | 6992.22 ± 2.7% | not timed | not timed | 34287.51 ± 0.2% | | 1.00 | 1.24 | 4.88 |
| imported/rsc/anchored-literal-short-match | 4 | 1248.75 ± 2.3% | not timed | not timed | 1001.79 ± 0.2% | 159.57 ± 4.2% | not timed | not timed | 1258.25 ± 1.6% | | 0.99 | 1.25 | 7.83 |
| imported/rsc/anchored-literal-long-match | 4 | 18832.02 ± 9.4% | not timed | not timed | 15031.48 ± 0.9% | 2358.84 ± 23.4% | not timed | not timed | 18953.13 ± 17.0% | | 0.99 | 1.25 | 7.98 |
| imported/rsc/one-pass-short | 17 | 862.93 ± 1.2% | not timed | not timed | 407.81 ± 1.7% | 52.67 ± 4.5% | not timed | not timed | 842.18 ± 1.0% | | 1.02 | 2.12 | 16.38 |
| imported/rsc/one-pass-short-not | 17 | 464.45 ± 1.4% | not timed | not timed | 486.68 ± 1.5% | 48.82 ± 2.5% | not timed | not timed | 466.88 ± 2.3% | | 0.99 | 0.95 | 9.51 |
| imported/rsc/one-pass-long-prefix | 26 | 784.51 ± 9.7% | not timed | not timed | 549.59 ± 0.3% | 177.12 ± 15.5% | not timed | not timed | 720.41 ± 1.2% | | 1.09 | 1.43 | 4.43 |
| imported/rsc/one-pass-long-prefix-not | 26 | 747.55 ± 18.3% | not timed | not timed | 496.57 ± 1.4% | 115.26 ± 14.0% | not timed | not timed | 754.29 ± 1.5% | | 0.99 | 1.51 | 6.49 |
| imported/rsc/long-needle1 | 31 | 91628.26 ± 0.2% | not timed | not timed | 70424.82 ± 0.3% | 6.19 ± 4.2% | not timed | not timed | 91610.41 ± 2.9% | | 1.00 | 1.30 | 14794.16 |
| imported/rsc/long-needle2 | 31 | 91425.08 ± 0.5% | not timed | not timed | 356.35 ± 5.3% | 6.35 ± 14.5% | not timed | not timed | 91359.01 ± 2.7% | | 1.00 | 256.56 | 14406.80 |
| imported/rsc/easy0-32 | 26 | 3124.83 ± 49.1% | not timed | not timed | 2965.51 ± 0.3% | 238.25 ± 36.4% | not timed | not timed | 3087.67 ± 8.7% | | 1.01 | 1.05 | 13.12 |
| imported/rsc/easy0-1k | 26 | 33329.37 ± 18.4% | not timed | not timed | 32411.78 ± 0.2% | 3722.47 ± 9.1% | not timed | not timed | 33545.61 ± 1.4% | | 0.99 | 1.03 | 8.95 |
| imported/rsc/easy0-32k | 26 | 85498.62 ± 2.8% | not timed | not timed | 67177.33 ± 1.8% | 40336.36 ± 21.8% | not timed | not timed | 86457.75 ± 4.1% | | 0.99 | 1.27 | 2.12 |
| imported/rsc/easy0-1mb | 26 | 97642.05 ± 1.7% | not timed | not timed | 68813.81 ± 16.9% | 100942.84 ± 0.8% | not timed | not timed | 98004.52 ± 0.9% | | 1.00 | 1.42 | 0.97 |
| imported/rsc/easy1-32 | 19 | 1347.52 ± 1.2% | not timed | not timed | 1330.53 ± 0.9% | 223.98 ± 11.5% | not timed | not timed | 1351.67 ± 27.6% | | 1.00 | 1.01 | 6.02 |
| imported/rsc/easy1-1k | 19 | 27464.75 ± 4.0% | not timed | not timed | 27093.07 ± 1.0% | 3930.20 ± 9.6% | not timed | not timed | 27437.27 ± 2.7% | | 1.00 | 1.01 | 6.99 |
| imported/rsc/easy1-32k | 19 | 864024.33 ± 1.0% | not timed | not timed | 822597.35 ± 0.7% | 44690.69 ± 14.4% | not timed | not timed | 869823.13 ± 0.7% | | 0.99 | 1.05 | 19.33 |
| imported/rsc/easy1-1mb | 19 | 27807737.20 ± 0.2% | not timed | not timed | 26264116.05 ± 0.7% | 104304.35 ± 0.6% | not timed | not timed | 27796475.69 ± 0.2% | | 1.00 | 1.06 | 266.60 |
| imported/rsc/medium-32 | 27 | 1218.68 ± 2.1% | not timed | not timed | 1164.02 ± 0.8% | 120.72 ± 6.5% | not timed | not timed | 1218.06 ± 6.8% | | 1.00 | 1.05 | 10.10 |
| imported/rsc/medium-1k | 27 | 21669.02 ± 2.2% | not timed | not timed | 21479.38 ± 0.6% | 120.87 ± 1.9% | not timed | not timed | 21694.44 ± 1.9% | | 1.00 | 1.01 | 179.27 |
| imported/rsc/medium-32k | 27 | 675431.78 ± 0.7% | not timed | not timed | 629286.79 ± 0.4% | 84.41 ± 1.7% | not timed | not timed | 677444.54 ± 1.4% | | 1.00 | 1.07 | 8002.06 |
| imported/rsc/medium-1mb | 27 | 21001754.78 ± 0.8% | not timed | not timed | 19982084.38 ± 0.5% | 82.84 ± 0.4% | not timed | not timed | 20980524.04 ± 0.9% | | 1.00 | 1.05 | 253536.97 |
| imported/rsc/hard-32 | 58 | 599.22 ± 1.8% | not timed | not timed | 552.07 ± 0.9% | 79.91 ± 8.9% | not timed | not timed | 590.30 ± 0.1% | | 1.02 | 1.09 | 7.50 |
| imported/rsc/hard-1k | 27 | 20316.51 ± 0.2% | not timed | not timed | 21272.24 ± 0.9% | 62.25 ± 2.3% | not timed | not timed | 19678.07 ± 0.2% | | 1.03 | 0.96 | 326.39 |
| imported/rsc/hard-32k | 27 | 653911.32 ± 0.2% | not timed | not timed | 666852.15 ± 0.4% | 50.96 ± 3.3% | not timed | not timed | 633401.97 ± 0.5% | | 1.03 | 0.98 | 12831.17 |
| imported/rsc/hard-1mb | 51 | 11853947.64 ± 1.2% | not timed | not timed | 10954474.23 ± 0.2% | 51.50 ± 3.0% | not timed | not timed | 11659651.50 ± 0.4% | | 1.02 | 1.08 | 230168.39 |
| imported/rsc/reallyhard0-32 | 58 | 399.05 ± 0.9% | not timed | not timed | 363.49 ± 0.4% | 76.94 ± 9.4% | not timed | not timed | 393.54 ± 1.0% | | 1.01 | 1.10 | 5.19 |
| imported/rsc/reallyhard0-1k | 27 | 740.08 ± 1.5% | not timed | not timed | 736.11 ± 0.1% | 62.79 ± 3.9% | not timed | not timed | 739.54 ± 0.3% | | 1.00 | 1.01 | 11.79 |
| imported/rsc/reallyhard0-32k | 27 | 751.18 ± 0.1% | not timed | not timed | 751.91 ± 0.2% | 51.09 ± 2.5% | not timed | not timed | 750.99 ± 0.2% | | 1.00 | 1.00 | 14.70 |
| imported/rsc/reallyhard0-1mb | 51 | 750.59 ± 0.3% | not timed | not timed | 752.25 ± 0.1% | 51.29 ± 1.6% | not timed | not timed | 750.84 ± 0.1% | | 1.00 | 1.00 | 14.64 |
| imported/rsc/reallyreallyhard0-32 | 47 | 471.36 ± 3.0% | not timed | not timed | 277.86 ± 0.5% | 99.64 ± 7.2% | not timed | not timed | 470.67 ± 3.3% | | 1.00 | 1.70 | 4.73 |
| imported/rsc/reallyreallyhard0-1k | 16 | 11862.19 ± 0.4% | not timed | not timed | 10514.53 ± 0.5% | 52.46 ± 1.5% | not timed | not timed | 11836.96 ± 0.4% | | 1.00 | 1.13 | 226.14 |
| imported/rsc/reallyreallyhard0-32k | 16 | 75704.92 ± 3.2% | not timed | not timed | 60689.48 ± 0.7% | 41.07 ± 0.4% | not timed | not timed | 76448.29 ± 2.2% | | 0.99 | 1.25 | 1843.29 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 87858.87 ± 0.3% | not timed | not timed | 69928.83 ± 0.6% | 42.02 ± 0.8% | not timed | not timed | 88060.02 ± 3.9% | | 1.00 | 1.26 | 2090.70 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 448.69 ± 1.5% | not timed | not timed | 295.49 ± 0.6% | 99.50 ± 6.0% | not timed | not timed | 438.93 ± 2.8% | | 1.02 | 1.52 | 4.51 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 8887.05 ± 1.0% | not timed | not timed | 11434.09 ± 1.0% | 51.75 ± 0.7% | not timed | not timed | 8889.55 ± 0.5% | | 1.00 | 0.78 | 171.72 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 73529.98 ± 3.0% | not timed | not timed | 60924.82 ± 38.4% | 42.13 ± 17.3% | not timed | not timed | 73529.36 ± 6.4% | | 1.00 | 1.21 | 1745.40 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 86086.48 ± 21.9% | not timed | not timed | 69684.55 ± 0.3% | 42.20 ± 1.4% | not timed | not timed | 87597.76 ± 3.3% | | 0.98 | 1.24 | 2040.18 |
| imported/sherlock/name-sherlock | 776 | 71147.88 ± 0.8% | not timed | not timed | 55362.77 ± 1.9% | 16410.83 ± 10.8% | not timed | not timed | 71214.02 ± 0.9% | | 1.00 | 1.29 | 4.34 |
| imported/sherlock/name-holmes | 2766 | 43229.35 ± 1.4% | not timed | not timed | 37654.44 ± 1.8% | 5520.44 ± 5.3% | not timed | not timed | 43188.15 ± 2.0% | | 1.00 | 1.15 | 7.83 |
| imported/sherlock/name-sherlock-holmes | 1365 | 71670.70 ± 0.7% | not timed | not timed | 55725.71 ± 3.2% | 13643.25 ± 1.4% | not timed | not timed | 71725.17 ± 1.2% | | 1.00 | 1.29 | 5.25 |
| imported/sherlock/name-sherlock-casei | 816 | 70140.44 ± 0.5% | not timed | not timed | 15174.17 ± 0.4% | 54.74 ± 2.0% | not timed | not timed | 70039.74 ± 0.9% | | 1.00 | 4.62 | 1281.43 |
| imported/sherlock/name-holmes-casei | 2802 | 34330.01 ± 4.3% | not timed | not timed | 9476.88 ± 0.2% | 66.76 ± 7.6% | not timed | not timed | 34354.63 ± 1.0% | | 1.00 | 3.62 | 514.20 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 56293.17 ± 0.8% | not timed | not timed | 14843.59 ± 0.5% | 53.50 ± 1.4% | not timed | not timed | 56293.87 ± 1.2% | | 1.00 | 3.79 | 1052.20 |
| imported/sherlock/name-whitespace | 1461 | 38542.92 ± 1.8% | not timed | not timed | 38832.04 ± 1.0% | 12421.80 ± 10.8% | not timed | not timed | 38690.11 ± 1.8% | | 1.00 | 0.99 | 3.10 |
| imported/sherlock/name-alt1 | 1142 | 43363.62 ± 1.7% | not timed | not timed | 45168.17 ± 0.3% | 7000.00 ± 21.1% | not timed | not timed | 43477.73 ± 3.3% | | 1.00 | 0.96 | 6.19 |
| imported/sherlock/name-alt2 | 3542 | 24832.72 ± 0.4% | not timed | not timed | 12758.27 ± 0.5% | 55.77 ± 1.3% | not timed | not timed | 24909.25 ± 0.6% | | 1.00 | 1.95 | 445.29 |
| imported/sherlock/name-alt3 | 4507 | 15726.28 ± 0.5% | not timed | not timed | 11758.05 ± 0.8% | 17.91 ± 0.4% | not timed | not timed | 15778.17 ± 1.3% | | 1.00 | 1.34 | 878.28 |
| imported/sherlock/name-alt3-casei | 4593 | 2593.77 ± 11.0% | not timed | not timed | 1751.64 ± 1.0% | 11.17 ± 0.7% | not timed | not timed | 2595.01 ± 9.1% | | 1.00 | 1.48 | 232.19 |
| imported/sherlock/name-alt4 | 3686 | 13124.01 ± 0.4% | not timed | not timed | 9874.68 ± 0.7% | 56.81 ± 0.5% | not timed | not timed | 13105.97 ± 0.7% | | 1.00 | 1.33 | 231.03 |
| imported/sherlock/name-alt4-casei | 4254 | 7368.11 ± 1.1% | not timed | not timed | 5390.17 ± 0.5% | 33.49 ± 23.7% | not timed | not timed | 7370.01 ± 5.4% | | 1.00 | 1.37 | 220.03 |
| imported/sherlock/name-alt5 | 4028 | 20076.20 ± 0.3% | not timed | not timed | 12347.34 ± 0.6% | 39.97 ± 1.7% | not timed | not timed | 20119.10 ± 0.5% | | 1.00 | 1.63 | 502.25 |
| imported/sherlock/name-alt5-casei | 4104 | 9648.15 ± 1.5% | not timed | not timed | 3986.25 ± 1.0% | 24.58 ± 1.2% | not timed | not timed | 9734.76 ± 1.5% | | 0.99 | 2.42 | 392.50 |
| imported/sherlock/no-match-uncommon | 0 | 95571.49 ± 0.1% | not timed | not timed | 92949.65 ± 5.6% | 82977.79 ± 0.6% | not timed | not timed | 95518.24 ± 0.5% | | 1.00 | 1.03 | 1.15 |
| imported/sherlock/no-match-common | 0 | 93592.56 ± 0.3% | not timed | not timed | 94707.37 ± 5.8% | 2489.30 ± 0.1% | not timed | not timed | 93707.76 ± 0.3% | | 1.00 | 0.99 | 37.60 |
| imported/sherlock/no-match-really-common | 0 | 77032.99 ± 0.6% | not timed | not timed | 67161.99 ± 0.5% | 2491.65 ± 0.1% | not timed | not timed | 76976.65 ± 0.2% | | 1.00 | 1.15 | 30.92 |
| imported/sherlock/the-lower | 21654 | 4177.84 ± 0.7% | not timed | not timed | 4217.28 ± 3.3% | 389.00 ± 9.0% | not timed | not timed | 4190.57 ± 1.0% | | 1.00 | 0.99 | 10.74 |
| imported/sherlock/the-upper | 2223 | 32925.48 ± 3.2% | not timed | not timed | 35466.94 ± 0.5% | 4269.77 ± 18.7% | not timed | not timed | 33006.16 ± 0.8% | | 1.00 | 0.93 | 7.71 |
| imported/sherlock/the-casei | 23961 | 3758.82 ± 0.4% | not timed | not timed | 1793.20 ± 0.8% | 61.40 ± 26.0% | not timed | not timed | 3755.15 ± 0.8% | | 1.00 | 2.10 | 61.22 |
| imported/sherlock/everything-greedy | 581881 | 397.31 ± 0.2% | not timed | not timed | 234.09 ± 3.1% | 42.68 ± 36.5% | not timed | not timed | 397.12 ± 0.5% | | 1.00 | 1.70 | 9.31 |
| imported/sherlock/everything-greedy-nl | 594933 | 633.43 ± 1.5% | not timed | not timed | 309.49 ± 0.7% | 54.78 ± 2.9% | not timed | not timed | 633.53 ± 0.3% | | 1.00 | 2.05 | 11.56 |
| imported/sherlock/letters | 447175 | 101.96 ± 4.0% | not timed | not timed | 44.80 ± 0.1% | 9.13 ± 33.5% | not timed | not timed | 101.51 ± 1.5% | | 1.00 | 2.28 | 11.16 |
| imported/sherlock/letters-upper | 14180 | 573.47 ± 1.2% | not timed | not timed | 467.76 ± 0.2% | 42.61 ± 32.2% | not timed | not timed | 572.85 ± 0.5% | | 1.00 | 1.23 | 13.46 |
| imported/sherlock/letters-lower | 432995 | 102.68 ± 0.8% | not timed | not timed | 46.90 ± 0.9% | 9.54 ± 45.7% | not timed | not timed | 102.70 ± 3.1% | | 1.00 | 2.19 | 10.76 |
| imported/sherlock/words | 447639 | 162.04 ± 0.3% | not timed | not timed | 106.51 ± 0.5% | 23.78 ± 12.0% | not timed | not timed | 162.30 ± 1.8% | | 1.00 | 1.52 | 6.82 |
| imported/sherlock/before-holmes | 4073 | 18416.89 ± 0.4% | not timed | not timed | 17247.20 ± 0.4% | 39.31 ± 1.2% | not timed | not timed | 18408.27 ± 0.3% | | 1.00 | 1.07 | 468.52 |
| imported/sherlock/before-after-holmes | 2593 | 17900.65 ± 24.6% | not timed | not timed | 20345.09 ± 0.8% | 39.20 ± 27.1% | not timed | not timed | 18038.87 ± 5.0% | | 0.99 | 0.88 | 456.69 |
| imported/sherlock/holmes-cochar-watson | 150 | 12700.96 ± 24.7% | not timed | not timed | 10182.88 ± 0.4% | 55.70 ± 2.2% | not timed | not timed | 12725.78 ± 0.9% | | 1.00 | 1.25 | 228.04 |
| imported/sherlock/holmes-coword-watson | 14309 | 1595.63 ± 0.5% | not timed | not timed | 1557.47 ± 0.3% | 11.86 ± 1.2% | not timed | not timed | 1591.69 ± 0.5% | | 1.00 | 1.02 | 134.53 |
| imported/sherlock/quotes | 14437 | 1911.32 ± 0.7% | not timed | not timed | 3004.97 ± 0.9% | 55.47 ± 15.4% | not timed | not timed | 1912.45 ± 0.7% | | 1.00 | 0.64 | 34.46 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 47767.11 ± 2.5% | not timed | not timed | 43097.84 ± 4.4% | 63.30 ± 0.9% | not timed | not timed | 47792.26 ± 2.0% | | 1.00 | 1.11 | 754.62 |
| imported/sherlock/word-ending-n | 35297 | 587.78 ± 5.7% | not timed | not timed | 505.13 ± 0.5% | 39.31 ± 17.6% | not timed | not timed | 588.74 ± 0.9% | | 1.00 | 1.16 | 14.95 |
| imported/sherlock/repeated-class-negation | 2130 | 23358.22 ± 0.9% | not timed | not timed | 24025.21 ± 0.3% | 16.38 ± 0.8% | not timed | not timed | 23266.79 ± 1.7% | | 1.00 | 0.97 | 1426.13 |
| imported/sherlock/ing-suffix | 20547 | 728.37 ± 0.9% | not timed | not timed | 640.03 ± 0.8% | 46.24 ± 39.8% | not timed | not timed | 726.45 ± 3.0% | | 1.00 | 1.14 | 15.75 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 2221.88 ± 0.3% | not timed | not timed | 3702.20 ± 6.9% | 33.90 ± 3.8% | not timed | not timed | 2223.23 ± 0.6% | | 1.00 | 0.60 | 65.55 |
| opt/accelerate/whole-line | 239963 | 693.66 ± 0.4% | not timed | not timed | 530.96 ± 1.3% | 134.59 ± 17.4% | not timed | not timed | 683.52 ± 1.4% | | 1.01 | 1.31 | 5.15 |
| opt/accelerate/non-dna | 16745 | 612.03 ± 0.7% | not timed | not timed | 588.80 ± 0.3% | 51.13 ± 32.5% | not timed | not timed | 612.63 ± 0.4% | | 1.00 | 1.04 | 11.97 |
| opt/backtrack/words-english | 40536 | 188.76 ± 3.0% | not timed | not timed | 149.05 ± 11.2% | 31.85 ± 10.6% | not timed | not timed | 189.06 ± 24.1% | | 1.00 | 1.27 | 5.93 |
| opt/fixed-length/too-small-ascii | 0 | 1774.65 ± 32.7% | not timed | not timed | 1177.83 ± 0.6% | 173.60 ± 3.4% | not timed | not timed | 1793.26 ± 34.1% | | 0.99 | 1.51 | 10.22 |
| opt/fixed-length/too-big-ascii | 0 | 18778.47 ± 30.3% | not timed | not timed | 9233.32 ± 43.1% | 211.06 ± 36.2% | not timed | not timed | 19029.95 ± 8.8% | | 0.99 | 2.03 | 88.97 |
| opt/fixed-length/go33484-1 | 0 | 3551289.49 ± 2.8% | not timed | not timed | 1788194.66 ± 1.2% | 129286.85 ± 9.5% | not timed | not timed | 3640286.55 ± 16.2% | | 0.98 | 1.99 | 27.47 |
| opt/fixed-length/go33484-2 | 0 | 3619721.63 ± 2.8% | not timed | not timed | 1788260.16 ± 1.0% | 47661.56 ± 1.9% | not timed | not timed | 3658937.05 ± 1.8% | | 0.99 | 2.02 | 75.95 |
| opt/fixed-length/go33484-3 | 0 | 357980.59 ± 1.2% | not timed | not timed | 178948.07 ± 32.1% | 1345.56 ± 0.7% | not timed | not timed | 365074.35 ± 2.9% | | 0.98 | 2.00 | 266.05 |
| opt/literal-alt/one-pattern | 1 | 801.37 ± 6.8% | not timed | not timed | 739.05 ± 1.2% | 0.67 ± 0.4% | not timed | not timed | 796.23 ± 3.9% | | 1.01 | 1.08 | 1202.74 |
| opt/onepass/fn-predicate | 916 | 609.65 ± 1.8% | not timed | not timed | 539.27 ± 0.0% | 291.86 ± 32.9% | not timed | not timed | 612.72 ± 1.6% | | 1.00 | 1.13 | 2.09 |
| opt/onepass/first-three-words-english | 35128 | 248.90 ± 4.8% | not timed | not timed | 313.00 ± 0.2% | 124.46 ± 15.1% | not timed | not timed | 245.06 ± 14.1% | | 1.02 | 0.80 | 2.00 |
| opt/prefilter/literal-english | 1 | 93945.24 ± 0.7% | not timed | not timed | 71555.71 ± 0.7% | 36952.41 ± 0.1% | not timed | not timed | 93817.79 ± 0.1% | | 1.00 | 1.31 | 2.54 |
| opt/prefilter/literal-casei-english | 1 | 73017.92 ± 0.3% | not timed | not timed | 19174.13 ± 0.5% | 54.84 ± 2.2% | not timed | not timed | 72815.02 ± 0.2% | | 1.00 | 3.81 | 1331.56 |
| opt/prefilter/literal-russian | 1 | 95103.45 ± 0.1% | not timed | not timed | 71510.17 ± 0.2% | 4369.69 ± 1.3% | not timed | not timed | 95047.11 ± 0.2% | | 1.00 | 1.33 | 21.76 |
| opt/prefilter/literal-casei-russian | 1 | 38227.56 ± 2.6% | not timed | not timed | 13712.92 ± 1.6% | 59.08 ± 2.5% | not timed | not timed | 38223.91 ± 0.2% | | 1.00 | 2.79 | 647.02 |
| opt/prefilter/rust-functions | 948 | 20779.69 ± 1.8% | not timed | not timed | 17205.65 ± 6.3% | 2479.33 ± 0.7% | not timed | not timed | 20771.20 ± 2.4% | | 1.00 | 1.21 | 8.38 |
| opt/reverse-anchored/word-end | 1 | 53558404.84 ± 0.4% | not timed | not timed | 39546819.69 ± 0.1% | 86.53 ± 0.9% | not timed | not timed | 53499310.60 ± 0.8% | | 1.00 | 1.35 | 618931.56 |
| opt/reverse-inner/holmes | 2593 | 17973.75 ± 0.3% | not timed | not timed | 20479.79 ± 0.7% | 36.47 ± 0.7% | not timed | not timed | 18084.46 ± 0.2% | | 0.99 | 0.88 | 492.80 |
| opt/reverse-inner/email | 47 | 100214.33 ± 0.4% | not timed | not timed | 110554.16 ± 4.5% | 48.67 ± 9.3% | not timed | not timed | 100401.57 ± 0.6% | | 1.00 | 0.91 | 2059.08 |
| opt/reverse-inner/factored-prefix | 3542 | 739.08 ± 0.1% | not timed | not timed | 729.85 ± 0.2% | 19.95 ± 2.3% | not timed | not timed | 738.88 ± 0.1% | | 1.00 | 1.01 | 37.05 |
| opt/reverse-inner/no-quadratic-backward | 0 | 33849.49 ± 2.5% | not timed | not timed | 752.61 ± 0.2% | 126.12 ± 2.4% | not timed | not timed | 34158.72 ± 2.0% | | 0.99 | 44.98 | 268.38 |
| opt/reverse-inner/no-quadratic-forward | 0 | 873.58 ± 2.0% | not timed | not timed | 346.41 ± 0.2% | 41.05 ± 1.4% | not timed | not timed | 873.76 ± 2.3% | | 1.00 | 2.52 | 21.28 |
| opt/reverse-suffix/holmes | 4073 | 18430.83 ± 0.5% | not timed | not timed | 17240.60 ± 0.8% | 36.89 ± 21.0% | not timed | not timed | 18393.60 ± 1.7% | | 1.00 | 1.07 | 499.68 |
| opt/reverse-suffix/no-quadratic | 0 | 34957.58 ± 1.0% | not timed | not timed | 752.87 ± 0.0% | 126.64 ± 0.8% | not timed | not timed | 34786.14 ± 1.3% | | 1.00 | 46.43 | 276.04 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 277.81 ± 1.6% | not timed | not timed | 278.10 ± 0.6% | 24.89 ± 7.3% | not timed | not timed | 278.66 ± 1.1% | | 1.00 | 1.00 | 11.16 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 280.64 ± 1.2% | not timed | not timed | 285.32 ± 0.7% | 25.01 ± 19.0% | not timed | not timed | 278.66 ± 1.1% | | 1.01 | 0.98 | 11.22 |
| reported/i1095-word-repetition/unicode-search | 512 | 367.53 ± 14.3% | not timed | not timed | 0.86 ± 0.6% | 176.60 ± 15.9% | not timed | not timed | 367.76 ± 14.1% | | 1.00 | 427.16 | 2.08 |
| reported/i1095-word-repetition/ascii-search | 256 | 402.02 ± 4.3% | not timed | not timed | 386.10 ± 0.1% | 169.14 ± 1.8% | not timed | not timed | 401.19 ± 0.4% | | 1.00 | 1.04 | 2.38 |
| reported/i13-subset-regex/original-ascii | 4094 | 15123.99 ± 1.9% | not timed | not timed | 5763.82 ± 0.4% | 15.99 ± 2.9% | not timed | not timed | 15020.82 ± 1.9% | | 1.01 | 2.62 | 946.06 |
| reported/i13-subset-regex/original-unicode | 4094 | 15159.35 ± 0.2% | not timed | not timed | 308.10 ± 1.8% | 16.00 ± 1.8% | not timed | not timed | 15040.39 ± 4.3% | | 1.01 | 49.20 | 947.64 |
| reported/i13-subset-regex/big-ascii | 1955 | 13863.60 ± 2.7% | not timed | not timed | 79.04 ± 3.9% | 14.04 ± 1.0% | not timed | not timed | 14103.26 ± 2.5% | | 0.98 | 175.40 | 987.46 |
| reported/i13-subset-regex/big-unicode | 1955 | 14128.25 ± 1.2% | not timed | not timed | 14.44 ± 55.2% | 13.92 ± 5.6% | not timed | not timed | 14137.74 ± 0.9% | | 1.00 | 978.30 | 1014.60 |
| reported/i13-subset-regex/huge-ascii | 55 | 13013.55 ± 0.4% | not timed | not timed | 14.06 ± 1.0% | 13.04 ± 1.6% | not timed | not timed | 13012.51 ± 1.9% | | 1.00 | 925.38 | 997.87 |
| reported/i13-subset-regex/huge-unicode | 55 | 12985.99 ± 2.1% | not timed | not timed | 13.98 ± 0.7% | 13.12 ± 3.1% | not timed | not timed | 13032.32 ± 3.6% | | 1.00 | 929.08 | 989.71 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 10.49 ± 1.0% | not timed | not timed | 13.50 ± 2.6% | 13.14 ± 1.5% | not timed | not timed | 10.44 ± 0.9% | | 1.00 | 0.78 | 0.80 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 10.45 ± 0.6% | not timed | not timed | 13.87 ± 1.2% | 13.06 ± 2.7% | not timed | not timed | 10.48 ± 1.5% | | 1.00 | 0.75 | 0.80 |
| reported/i787-keywords/ascii | 5674 | 720.00 ± 0.7% | not timed | not timed | 223.09 ± 1.3% | 10.85 ± 0.6% | not timed | not timed | 718.63 ± 0.7% | | 1.00 | 3.23 | 66.36 |
| reported/i787-keywords/opt-ascii | 5674 | 714.51 ± 1.5% | not timed | not timed | 361.21 ± 2.0% | 18.05 ± 31.1% | not timed | not timed | 718.01 ± 1.7% | | 1.00 | 1.98 | 39.58 |
| slow/quadratic-regex-1x | 100 | 10.95 ± 9.6% | not timed | not timed | 8.80 ± 0.1% | 0.08 ± 60.5% | not timed | not timed | 10.87 ± 11.5% | | 1.01 | 1.24 | 133.81 |
| slow/quadratic-regex-2x | 199 | 4.74 ± 2.8% | not timed | not timed | 4.17 ± 11.8% | 0.02 ± 0.3% | not timed | not timed | 4.72 ± 4.1% | | 1.01 | 1.14 | 223.72 |
| slow/quadratic-haystack-1x | 100 | 43.48 ± 1.3% | not timed | not timed | 17.86 ± 0.8% | 1.47 ± 8.0% | not timed | not timed | 42.85 ± 0.9% | | 1.01 | 2.43 | 29.52 |
| slow/quadratic-haystack-2x | 200 | 39.35 ± 0.5% | not timed | not timed | 8.32 ± 12.6% | 0.84 ± 1.0% | not timed | not timed | 38.99 ± 4.7% | | 1.01 | 4.73 | 46.74 |
| unicode/codepoints/any-one | 1112064 | 514.06 ± 4.9% | not timed | not timed | 389.51 ± 20.3% | 31.31 ± 12.6% | not timed | not timed | 498.63 ± 1.5% | | 1.03 | 1.32 | 16.42 |
| unicode/codepoints/any-all | 4382592 | 357.37 ± 0.1% | not timed | not timed | 354.54 ± 0.5% | 200.14 ± 24.4% | not timed | not timed | 357.45 ± 0.1% | | 1.00 | 1.01 | 1.79 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 12.37 ± 0.1% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 753.71 ± 0.2% | not timed | not timed | 751.91 ± 0.1% | 237.02 ± 20.1% | not timed | not timed | 753.61 ± 0.3% | | 1.00 | 1.00 | 3.18 |
| unicode/overlapping-words/ascii | 6156 | 59.71 ± 9.6% | not timed | not timed | 59.33 ± 1.3% | 6.45 ± 6.2% | not timed | not timed | 59.76 ± 4.7% | | 1.00 | 1.01 | 9.25 |
| unicode/overlapping-words/english | 6156 | 26.64 ± 2.3% | not timed | not timed | 5.47 ± 0.2% | 3.95 ± 7.0% | not timed | not timed | 26.73 ± 4.1% | | 1.00 | 4.87 | 6.75 |
| unicode/overlapping-words/russian | 5710 | 11.71 ± 8.8% | not timed | not timed | 5.22 ± 0.6% | 10.11 ± 7.9% | not timed | not timed | 11.88 ± 4.3% | | 0.99 | 2.24 | 1.16 |
| unicode/word/boundary-any-english | 450561 | 174.72 ± 21.8% | not timed | not timed | 112.52 ± 0.1% | 19.71 ± 5.9% | not timed | not timed | 180.85 ± 1.4% | | 0.97 | 1.55 | 8.86 |
| unicode/word/boundary-long-english | 3466 | 755.95 ± 0.2% | not timed | not timed | 739.70 ± 0.1% | 52.65 ± 1.0% | not timed | not timed | 755.81 ± 0.3% | | 1.00 | 1.02 | 14.36 |
| unicode/word/around-holmes-english | 27 | 86738.16 ± 0.2% | not timed | not timed | 68522.69 ± 38.2% | 36.54 ± 0.7% | not timed | not timed | 86791.13 ± 0.6% | | 1.00 | 1.27 | 2373.61 |
| wild/bibleref/long | 874 | 711.29 ± 2.0% | not timed | not timed | 720.46 ± 0.2% | 11.57 ± 0.7% | not timed | not timed | 711.68 ± 0.2% | | 1.00 | 0.99 | 61.47 |
| wild/bibleref/short | 30 | 37.53 ± 2.1% | not timed | not timed | 47.50 ± 0.8% | 24.27 ± 13.3% | not timed | not timed | 38.61 ± 40.8% | | 0.97 | 0.79 | 1.55 |
| wild/bibleref/line | 874 | 720.01 ± 0.6% | not timed | not timed | 353.34 ± 0.2% | 13.91 ± 11.5% | not timed | not timed | 715.81 ± 1.0% | | 1.01 | 2.04 | 51.75 |
| wild/caddy/caddy | 6 | 678.82 ± 1.6% | not timed | not timed | 372.90 ± 2.9% | 110.95 ± 29.1% | not timed | not timed | 683.85 ± 1.9% | | 0.99 | 1.82 | 6.12 |
| wild/dot-star-capture/rust-src-tools | 6 | 2204.48 ± 0.9% | not timed | not timed | 498.74 ± 0.6% | 24.11 ± 1.1% | not timed | not timed | 2204.74 ± 0.2% | | 1.00 | 4.42 | 91.44 |
| wild/ruff/noqa | 84 | 703.96 ± 0.2% | not timed | not timed | 708.31 ± 0.6% | 32.64 ± 4.1% | not timed | not timed | 691.21 ± 1.0% | | 1.02 | 0.99 | 21.57 |
| wild/ruff/unnecessary-coding-comment | 16 | 1392.54 ± 0.5% | not timed | not timed | 937.35 ± 0.3% | 211.26 ± 13.3% | not timed | not timed | 1358.70 ± 0.4% | | 1.02 | 1.49 | 6.59 |
| wild/ruff/string-quote-prefix | 2972 | 2090.18 ± 18.6% | not timed | not timed | 712.50 ± 0.5% | 465.44 ± 37.5% | not timed | not timed | 2081.46 ± 28.8% | | 1.00 | 2.93 | 4.49 |
| wild/ruff/space-around-operator | 1224378 | 319.17 ± 1.4% | not timed | not timed | 293.03 ± 4.1% | 28.85 ± 2.5% | not timed | not timed | 319.23 ± 6.0% | | 1.00 | 1.09 | 11.06 |
| wild/ruff/shebang | 282 | 1441.21 ± 4.1% | not timed | not timed | 526.63 ± 0.3% | 175.46 ± 8.8% | not timed | not timed | 1387.86 ± 4.8% | | 1.04 | 2.74 | 8.21 |
| wild/rustsec-cargo-audit/original-unix | 471 | 31971.72 ± 2.2% | not timed | not timed | 34364.70 ± 0.8% | 12669.77 ± 1.4% | not timed | not timed | 31859.63 ± 1.5% | | 1.00 | 0.93 | 2.52 |
| wild/rustsec-cargo-audit/original-windows | 462 | 30329.03 ± 9.8% | not timed | not timed | 32256.05 ± 1.1% | 11783.23 ± 11.2% | not timed | not timed | 30290.48 ± 2.0% | | 1.00 | 0.94 | 2.57 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 31025.37 ± 1.5% | not timed | not timed | 32528.71 ± 0.5% | 12377.05 ± 1.0% | not timed | not timed | 30699.00 ± 1.4% | | 1.01 | 0.95 | 2.51 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 28343.59 ± 1.4% | not timed | not timed | 32776.43 ± 1.1% | 12529.01 ± 18.9% | not timed | not timed | 28335.02 ± 1.3% | | 1.00 | 0.86 | 2.26 |
| wild/url/search | 234965 | 581.76 ± 1.1% | not timed | not timed | 90.98 ± 0.9% | 3.71 ± 4.0% | not timed | not timed | 582.62 ± 1.6% | | 1.00 | 6.39 | 156.80 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.04 ± 14.9% | not timed | not timed | 0.01 ± 3.4% | 0.01 ± 23.4% | not timed | not timed | 0.04 ± 1.6% | | 0.99 | 2.87 | 3.91 |
| dictionary/compile/english-15 | 1 | 0.47 ± 0.8% | not timed | not timed | 0.12 ± 1.1% | 0.17 ± 26.7% | not timed | not timed | 0.47 ± 10.0% | | 1.00 | 4.11 | 2.83 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.39 ± 3.5% | not timed | not timed | 0.03 ± 10.1% | 52.05 ± 29.0% | not timed | not timed | 0.40 ± 3.6% | | 0.97 | 11.30 | 0.0075 |
| reported/i1095-word-repetition/ascii-compile | 1 | 56.34 ± 8.4% | not timed | not timed | 19.94 ± 0.4% | 91.34 ± 10.7% | not timed | not timed | 60.32 ± 5.8% | | 0.93 | 2.83 | 0.62 |
| reported/i787-keywords/compile | 1 | 53.59 ± 3.7% | not timed | not timed | 3.32 ± 1.5% | 27.92 ± 25.3% | not timed | not timed | 54.34 ± 5.2% | | 0.99 | 16.15 | 1.92 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 592.91 ± 32.0% | not timed | not timed | 196.45 ± 27.0% | 873.08 ± 10.8% | not timed | not timed | 623.57 ± 4.6% | | 0.95 | 3.02 | 0.68 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 75.74 ± 6.0% | not timed | not timed | 7.55 ± 3.0% | 69.25 ± 6.9% | not timed | not timed | 75.34 ± 24.7% | | 1.01 | 10.04 | 1.09 |
| unicode/compile/one-letter | 53 | 10.78 ± 12.2% | not timed | not timed | 8.12 ± 1.1% | 98.80 ± 6.8% | not timed | not timed | 10.79 ± 1.5% | | 1.00 | 1.33 | 0.11 |
| unicode/compile/fifty-letters | 1 | 1.66 ± 10.5% | not timed | not timed | 0.18 ± 0.6% | 93.95 ± 9.9% | not timed | not timed | 1.81 ± 7.8% | | 0.92 | 9.46 | 0.0176 |
| unicode/compile/fifty-letters-ascii | 1 | 303.38 ± 13.4% | not timed | not timed | 88.65 ± 0.5% | 288.26 ± 16.7% | not timed | not timed | 310.94 ± 4.5% | | 0.98 | 3.42 | 1.05 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 668.29 ± 13.9% | not timed | not timed | 65.02 ± 0.5% | 1054.13 ± 5.5% | not timed | not timed | 671.98 ± 4.7% | | 0.99 | 10.28 | 0.63 |
| unicode/compile/match-every-line-ascii | 4 | 1112.27 ± 4.6% | not timed | not timed | 230.35 ± 0.7% | 1077.49 ± 33.2% | not timed | not timed | 1116.09 ± 8.3% | | 1.00 | 4.83 | 1.03 |
| unicode/compile/negated-class-matches-codepoint | 1 | 560.29 ± 1.2% | not timed | not timed | 69.70 ± 1.0% | 1921.82 ± 6.2% | not timed | not timed | 559.77 ± 2.9% | | 1.00 | 8.04 | 0.29 |
| wild/bibleref/compile | 3 | 9.54 ± 2.4% | not timed | not timed | 3.37 ± 1.9% | 48.89 ± 9.8% | not timed | not timed | 9.61 ± 3.0% | | 0.99 | 2.84 | 0.20 |
| wild/url/compile | 1 | 0.93 ± 9.3% | not timed | not timed | 0.24 ± 2.0% | 0.66 ± 34.0% | not timed | not timed | 0.94 ± 2.2% | | 0.99 | 3.96 | 1.42 |

