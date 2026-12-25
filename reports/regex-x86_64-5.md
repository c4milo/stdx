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
| literal: a word | 217 | 68953.65 ± 4.0% | 15901.83 ± 3.7% | 57.57 ± 9.5% | 54190.84 ± 13.0% | 16586.91 ± 6.4% | 16.35 ± 3.4% | 165.28 ± 3.4% | 67664.74 ± 68.8% | 4.34 | 1.02 | 1.27 | 4.16 |
| literal: a word that is not there | 0 | 84001.58 ± 8.6% | 15179.39 ± 4.7% | 55.40 ± 7.3% | 65807.10 ± 5.1% | 57956.61 ± 5.4% | 15.74 ± 5.8% | 144.17 ± 29.3% | 87197.42 ± 4.7% | 5.53 | 0.96 | 1.28 | 1.45 |
| literal: one of four words | 661 | 20296.85 ± 46.2% | 2254.36 ± 85.0% | 30.96 ± 3.8% | 15012.73 ± 0.4% | 39.97 ± 6.1% | 5.34 ± 3.3% | 13.39 ± 6.4% | 20652.78 ± 14.4% | 9.00 | 0.98 | 1.35 | 507.79 |
| literal: a word in any case | 217 | 61647.46 ± 4.4% | 2515.70 ± 4.7% | 41.08 ± 4.4% | 14869.48 ± 2.3% | 75.07 ± 40.1% | refused | differs | 62067.50 ± 4.7% | 24.51 | 0.99 | 4.15 | 821.16 |
| literal: an href attribute | 33 | 53317.90 ± 31.6% | 726.93 ± 49.8% | 47.45 ± 5.2% | 45906.14 ± 10.1% | 3601.65 ± 2.3% | 11.37 ± 4.1% | 138.81 ± 4.1% | 53861.20 ± 7.6% | 73.35 | 0.99 | 1.16 | 14.80 |
| literal: a word, second text | 123 | 69481.34 ± 7.4% | 8240.32 ± 6.5% | 55.01 ± 5.1% | 51145.79 ± 4.4% | 14398.13 ± 11.0% | 21.57 ± 2.2% | 136.88 ± 5.0% | 71647.85 ± 5.3% | 8.43 | 0.97 | 1.36 | 4.83 |
| class: two capitalized words | 1331 | 1348.08 ± 2.4% | 739.18 ± 2.8% | 53.45 ± 3.1% | 701.01 ± 4.1% | 61.92 ± 24.8% | 14.26 ± 3.0% | 106.92 ± 10.1% | 1300.75 ± 5.2% | 1.82 | 1.04 | 1.92 | 21.77 |
| class: a word that ends in ing | 3399 | 720.19 ± 28.0% | 697.70 ± 42.0% | 35.49 ± 11.3% | 649.04 ± 4.2% | 46.10 ± 6.6% | 8.36 ± 3.7% | 30.85 ± 6.9% | 724.24 ± 5.7% | 1.03 | 0.99 | 1.11 | 15.62 |
| class: a word in capitals | 2332 | 2015.60 ± 3.3% | 747.90 ± 2.4% | 54.46 ± 4.4% | 696.56 ± 3.0% | 67.32 ± 12.2% | 17.04 ± 2.2% | 140.27 ± 4.5% | 1964.87 ± 3.6% | 2.70 | 1.03 | 2.89 | 29.94 |
| class: a number | 8288 | 4243.27 ± 4.9% | 1053.51 ± 2.0% | 54.80 ± 15.3% | 2415.70 ± 1.2% | 61.42 ± 33.4% | 0.46 ± 2.1% | 100.69 ± 2.7% | 4244.59 ± 3.8% | 4.03 | 1.00 | 1.76 | 69.09 |
| class: two capitalized words, second text | 5359 | 644.76 ± 3.9% | 652.22 ± 1.1% | 47.61 ± 4.7% | 596.38 ± 3.7% | 53.18 ± 16.7% | 18.50 ± 3.9% | 98.68 ± 3.4% | 644.85 ± 4.2% | 0.99 | 1.00 | 1.08 | 12.12 |
| other: a word between two words | 6104 | 1189.98 ± 0.7% | 744.02 ± 8.9% | 46.15 ± 5.2% | 1001.33 ± 4.8% | 181.13 ± 13.8% | 10.63 ± 2.6% | 118.49 ± 1.9% | 1144.26 ± 4.9% | 1.60 | 1.04 | 1.19 | 6.57 |
| other: a number before a unit, second text | 1481 | 12667.10 ± 4.2% | 1535.92 ± 4.2% | 50.33 ± 7.6% | 10007.79 ± 34.9% | 60.00 ± 62.0% | 18.72 ± 3.6% | 106.72 ± 7.6% | 12924.96 ± 6.1% | 8.25 | 0.98 | 1.27 | 211.10 |
| other: a heading's start tag | 110 | 31374.04 ± 3.3% | 915.89 ± 4.2% | 53.17 ± 2.5% | 3321.90 ± 10.3% | 2548.72 ± 9.3% | 14.41 ± 4.4% | 166.83 ± 11.2% | 31114.10 ± 4.2% | 34.26 | 1.01 | 9.44 | 12.31 |
| other: a whole word | 217 | 41249.63 ± 8.8% | 743.71 ± 2.9% | 53.31 ± 8.0% | 37839.55 ± 16.1% | 77.23 ± 3.6% | 14.17 ± 5.3% | 86.39 ± 4.0% | 41462.73 ± 7.7% | 55.46 | 0.99 | 1.09 | 534.13 |
| other: a line's first word, second text | 3716 | 3967.76 ± 8.4% | 744.99 ± 65.1% | 58.33 ± 9.4% | 3300.83 ± 8.7% | 103.16 ± 5.2% | refused | refused | 4011.83 ± 13.1% | 5.33 | 0.99 | 1.20 | 38.46 |
| other: fourteen octets before an x | 87 | 47734.60 ± 6.1% | 359.30 ± 5.8% | 13.40 ± 3.4% | 4917.45 ± 21.0% | 14.66 ± 6.8% | differs | 24.79 ± 8.2% | 47997.80 ± 5.5% | 132.85 | 0.99 | 9.71 | 3256.85 |
| other: a Greek word | 21815 | 727.94 ± 2.6% | 557.26 ± 2.0% | 68.85 ± 4.7% | 384.98 ± 6.2% | 61.95 ± 23.0% | differs | refused | 745.39 ± 0.7% | 1.31 | 0.98 | 1.89 | 11.75 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 37.96 ± 2.8% | 39.03 ± 11.3% | 1.73 ± 3.4% | 24.92 ± 3.1% | 3.79 ± 3.9% | differs | 5.95 ± 6.0% | 39.44 ± 4.5% | 0.97 | 0.96 | 1.52 | 10.02 |
| a UUID | 32895 | 34.15 ± 4.7% | 35.55 ± 2.1% | 1.32 ± 5.3% | 18.86 ± 1.5% | 3.64 ± 8.5% | 0.76 ± 33.1% | 4.55 ± 23.5% | 35.57 ± 42.9% | 0.96 | 0.96 | 1.81 | 9.37 |
| an IPv4 address | 33176 | 49.60 ± 3.2% | 50.33 ± 6.1% | 3.62 ± 1.8% | 36.62 ± 0.7% | 9.48 ± 2.1% | differs | 6.21 ± 10.4% | 50.10 ± 2.3% | 0.99 | 0.99 | 1.35 | 5.23 |
| a date and time | 32954 | 46.64 ± 2.4% | 48.95 ± 4.0% | 2.73 ± 5.6% | 27.50 ± 0.9% | 11.06 ± 6.4% | 1.36 ± 2.0% | 12.09 ± 6.5% | 47.62 ± 8.9% | 0.95 | 0.98 | 1.70 | 4.22 |
| a field path | 32606 | 42.75 ± 11.2% | 42.48 ± 5.9% | 1.93 ± 11.2% | 28.97 ± 2.8% | 4.88 ± 7.3% | differs | 4.31 ± 3.0% | 42.13 ± 4.1% | 1.01 | 1.01 | 1.48 | 8.77 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 16.61 ± 10.0% | 16.09 ± 11.0% | 16.51 ± 4.3% | 18.37 ± 3.4% | 8.01 ± 34.5% | 1.12 ± 4.5% | none | 16.44 ± 40.5% | 1.03 | 1.01 | 0.90 | 2.07 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 428.56 ± 8.3% | 437.12 ± 6.6% | 511.08 ± 2.0% | 140.75 ± 4.2% | 346.75 ± 5.5% | 959.66 ± 8.8% | 6054.62 ± 1.8% | 438.85 ± 1.3% | 0.98 | 0.98 | 3.04 | 1.24 |
| a UUID | 62 | 290.73 ± 5.3% | 295.77 ± 1.0% | 313.97 ± 29.9% | 73.09 ± 70.0% | 168.48 ± 7.2% | 332.89 ± 8.0% | 7158.11 ± 7.0% | 287.90 ± 15.7% | 0.98 | 1.01 | 3.98 | 1.73 |
| an IPv4 address | 29 | 735.30 ± 4.3% | 734.59 ± 6.7% | 957.91 ± 5.9% | 123.26 ± 6.9% | 213.39 ± 7.0% | 613.43 ± 3.1% | 13386.83 ± 0.9% | 735.18 ± 10.5% | 1.00 | 1.00 | 5.97 | 3.45 |
| a date and time | 56 | 519.00 ± 8.0% | 525.15 ± 5.2% | 643.29 ± 6.5% | 113.35 ± 8.6% | 226.58 ± 2.4% | 590.89 ± 26.5% | 7227.23 ± 53.2% | 521.08 ± 5.1% | 0.99 | 1.00 | 4.58 | 2.29 |
| a field path | 39 | 466.95 ± 4.1% | 467.80 ± 5.3% | 559.34 ± 6.9% | 128.67 ± 4.4% | 322.94 ± 8.3% | 953.85 ± 3.2% | 7663.83 ± 4.3% | 457.67 ± 10.5% | 1.00 | 1.02 | 3.63 | 1.45 |
| literal: a word | 7 | 1163.42 ± 0.8% | 1268.90 ± 3.9% | 2014.80 ± 4.2% | 810.63 ± 7.2% | 1063.95 ± 11.0% | 1951.80 ± 14.9% | 48853.52 ± 3.2% | 1163.64 ± 1.8% | 0.92 | 1.00 | 1.44 | 1.09 |
| literal: a word that is not there | 8 | 1086.22 ± 3.7% | 1195.27 ± 4.4% | 1826.36 ± 5.2% | 777.81 ± 9.7% | 1051.24 ± 4.2% | 1782.64 ± 24.4% | 47366.19 ± 72.3% | 1082.00 ± 2.9% | 0.91 | 1.00 | 1.40 | 1.03 |
| literal: one of four words | 26 | 406.61 ± 56.2% | 663.34 ± 3.2% | 827.95 ± 2.4% | 68.18 ± 1.2% | 407.02 ± 4.2% | 697.81 ± 4.2% | 24467.30 ± 29.7% | 425.10 ± 9.9% | 0.61 | 0.96 | 5.96 | 1.00 |
| literal: a word in any case | 11 | 765.47 ± 3.5% | 826.48 ± 1.9% | 1125.89 ± 4.4% | 23.14 ± 12.8% | 1108.36 ± 5.9% | refused | 37584.17 ± 5.5% | 773.66 ± 4.0% | 0.93 | 0.99 | 33.07 | 0.69 |
| literal: an href attribute | 12 | 588.99 ± 8.3% | 614.01 ± 14.6% | 781.59 ± 2.7% | 62.48 ± 2.5% | 787.88 ± 3.1% | 1569.74 ± 3.3% | 36326.31 ± 13.2% | 584.79 ± 6.9% | 0.96 | 1.01 | 9.43 | 0.75 |
| literal: a word, second text | 10 | 1010.60 ± 3.6% | 1128.10 ± 4.3% | 1636.20 ± 9.8% | 706.57 ± 8.4% | 881.27 ± 3.1% | 1606.04 ± 4.6% | 44862.60 ± 7.9% | 1000.88 ± 4.0% | 0.90 | 1.01 | 1.43 | 1.15 |
| class: two capitalized words | 23 | 847.03 ± 7.8% | 899.63 ± 4.4% | 1234.49 ± 2.8% | 159.00 ± 2.4% | 837.99 ± 4.8% | 1542.21 ± 7.7% | 9956.69 ± 4.3% | 848.21 ± 1.8% | 0.94 | 1.00 | 5.33 | 1.01 |
| class: a word that ends in ing | 9 | 1024.93 ± 0.9% | 1195.41 ± 1.0% | 1854.34 ± 1.7% | 207.89 ± 3.6% | 1138.43 ± 4.6% | 2308.54 ± 1.0% | 25641.14 ± 1.0% | 1036.41 ± 2.3% | 0.86 | 0.99 | 4.93 | 0.90 |
| class: a word in capitals | 16 | 961.49 ± 5.7% | 1031.28 ± 4.6% | 1570.28 ± 3.3% | 212.35 ± 17.7% | 1245.75 ± 9.7% | 2148.60 ± 1.0% | 12796.72 ± 3.3% | 986.54 ± 5.7% | 0.93 | 0.97 | 4.53 | 0.77 |
| class: a number | 6 | 1242.29 ± 4.1% | 1326.63 ± 15.2% | 2282.11 ± 1.7% | 60.87 ± 6.6% | 2246.10 ± 15.5% | 3852.58 ± 3.2% | 37468.33 ± 1.8% | 1231.71 ± 2.3% | 0.94 | 1.01 | 20.41 | 0.55 |
| class: two capitalized words, second text | 23 | 842.38 ± 3.8% | 908.60 ± 2.0% | 1230.06 ± 17.7% | 157.65 ± 37.5% | 825.58 ± 15.1% | 1517.19 ± 8.5% | 9923.91 ± 3.0% | 844.43 ± 4.9% | 0.93 | 1.00 | 5.34 | 1.02 |
| other: a word between two words | 13 | 964.60 ± 5.7% | 1036.78 ± 2.3% | 1500.09 ± 3.2% | 211.84 ± 2.4% | 808.41 ± 1.4% | 1618.39 ± 5.5% | 23741.53 ± 3.6% | 972.97 ± 0.8% | 0.93 | 0.99 | 4.55 | 1.19 |
| other: a number before a unit, second text | 15 | 764.28 ± 1.2% | 887.99 ± 4.5% | 1242.89 ± 4.9% | 57.32 ± 1.4% | 989.49 ± 2.2% | 1836.31 ± 4.3% | 24415.09 ± 5.6% | 746.66 ± 6.3% | 0.86 | 1.02 | 13.33 | 0.77 |
| other: a heading's start tag | 13 | 609.33 ± 3.5% | 638.19 ± 4.6% | 803.28 ± 2.0% | 60.51 ± 5.3% | 968.47 ± 4.4% | 1809.57 ± 1.6% | 30891.37 ± 1.7% | 610.86 ± 2.2% | 0.95 | 1.00 | 10.07 | 0.63 |
| other: a whole word | 11 | 1037.49 ± 3.0% | 1115.85 ± 1.6% | 1645.19 ± 1.2% | 186.99 ± 6.2% | 944.30 ± 15.3% | 1700.19 ± 4.0% | 44370.01 ± 8.2% | 1032.23 ± 8.5% | 0.93 | 1.01 | 5.55 | 1.10 |
| other: a line's first word, second text | 17 | 946.56 ± 0.8% | 1046.45 ± 5.2% | 1609.68 ± 4.0% | 202.63 ± 27.7% | 1102.51 ± 90.4% | refused | refused | 946.37 ± 1.4% | 0.90 | 1.00 | 4.67 | 0.86 |
| other: fourteen octets before an x | 16 | 164.30 ± 7.1% | 244.47 ± 4.2% | 271.22 ± 4.9% | 23.21 ± 0.6% | 714.28 ± 3.7% | 804.66 ± 4.6% | 22093.84 ± 5.6% | 168.93 ± 4.8% | 0.67 | 0.97 | 7.08 | 0.23 |
| other: a Greek word | 8 | 868.43 ± 1.6% | 1099.15 ± 4.4% | 1777.63 ± 4.5% | 76.82 ± 2.6% | 2181.49 ± 12.2% | 3747.71 ± 0.9% | refused | 865.67 ± 1.3% | 0.79 | 1.00 | 11.30 | 0.40 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 72579.35 ± 8.0% | not timed | not timed | 46157.61 ± 4.1% | 3760.86 ± 16.6% | not timed | not timed | 72740.30 ± 5.1% | | 1.00 | 1.57 | 19.30 |
| 01-literal/sherlock-casei-en | 522 | 69800.67 ± 5.3% | not timed | not timed | 11793.48 ± 3.5% | 54.25 ± 7.7% | not timed | not timed | 69941.22 ± 2.1% | | 1.00 | 5.92 | 1286.68 |
| 01-literal/sherlock-ru | 724 | 69109.66 ± 2.2% | not timed | not timed | 45828.01 ± 7.1% | 2473.82 ± 22.8% | not timed | not timed | 69003.38 ± 0.8% | | 1.00 | 1.51 | 27.94 |
| 01-literal/sherlock-casei-ru | 746 | 15388.06 ± 9.6% | not timed | not timed | 9607.85 ± 2.9% | 57.61 ± 8.0% | not timed | not timed | 15135.53 ± 9.8% | | 1.02 | 1.60 | 267.09 |
| 01-literal/sherlock-zh | 30 | 81821.52 ± 5.8% | not timed | not timed | 60927.50 ± 6.3% | 2194.51 ± 4.1% | not timed | not timed | 80190.12 ± 4.6% | | 1.02 | 1.34 | 37.28 |
| 02-literal-alternate/sherlock-en | 714 | 17639.27 ± 1.0% | not timed | not timed | 13972.80 ± 0.3% | 29.28 ± 6.0% | not timed | not timed | 17633.78 ± 3.3% | | 1.00 | 1.26 | 602.52 |
| 02-literal-alternate/sherlock-casei-en | 725 | 3188.48 ± 6.6% | not timed | not timed | 2956.94 ± 5.6% | 18.48 ± 4.9% | not timed | not timed | 3088.16 ± 8.6% | | 1.03 | 1.08 | 172.51 |
| 02-literal-alternate/sherlock-ru | 899 | 13165.43 ± 4.2% | not timed | not timed | 7630.25 ± 9.3% | 38.86 ± 1.6% | not timed | not timed | 13211.49 ± 0.3% | | 1.00 | 1.73 | 338.78 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2847.22 ± 14.4% | not timed | not timed | 1465.75 ± 5.2% | 15.83 ± 9.1% | not timed | not timed | 2828.73 ± 3.8% | | 1.01 | 1.94 | 179.88 |
| 02-literal-alternate/sherlock-zh | 207 | 24339.08 ± 75.4% | not timed | not timed | 16129.60 ± 4.8% | 52.56 ± 16.7% | not timed | not timed | 24441.70 ± 20.5% | | 1.00 | 1.51 | 463.06 |
| 03-date/ascii | 111817 | 185.89 ± 2.8% | not timed | not timed | 129.45 ± 7.3% | 0.31 ± 3.2% | not timed | not timed | 187.69 ± 4.3% | | 0.99 | 1.44 | 592.46 |
| 04-ruff-noqa/real | 84 | 684.96 ± 4.5% | not timed | not timed | 701.17 ± 5.1% | 24.15 ± 4.5% | not timed | not timed | 693.26 ± 4.1% | | 0.99 | 0.98 | 28.37 |
| 04-ruff-noqa/tweaked | 44 | 1224.84 ± 7.1% | not timed | not timed | 715.77 ± 6.0% | 442.56 ± 2.7% | not timed | not timed | 1268.89 ± 5.3% | | 0.97 | 1.71 | 2.77 |
| 05-lexer-veryl/single | 124800 | 7.45 ± 15.4% | not timed | not timed | 8.00 ± 1.9% | 0.34 ± 8.7% | not timed | not timed | 7.43 ± 7.5% | | 1.00 | 0.93 | 21.68 |
| 06-cloud-flare-redos/original | 107 | 577.90 ± 6.5% | not timed | not timed | 285.03 ± 7.8% | 38.95 ± 4.2% | not timed | not timed | 586.29 ± 2.3% | | 0.99 | 2.03 | 14.84 |
| 06-cloud-flare-redos/simplified-short | 102 | 576.62 ± 13.2% | not timed | not timed | 301.94 ± 4.6% | 42.04 ± 3.2% | not timed | not timed | 579.77 ± 4.6% | | 0.99 | 1.91 | 13.71 |
| 06-cloud-flare-redos/simplified-long | 10000 | 690.90 ± 2.7% | not timed | not timed | 321.42 ± 3.5% | 45.65 ± 4.1% | not timed | not timed | 690.95 ± 10.1% | | 1.00 | 2.15 | 15.13 |
| 07-unicode-character-data/parse-line | 558784 | 334.69 ± 7.3% | not timed | not timed | 262.41 ± 5.3% | 66.03 ± 22.4% | not timed | not timed | 350.57 ± 8.0% | | 0.95 | 1.28 | 5.07 |
| 08-words/all-english | 56691 | 173.00 ± 3.4% | not timed | not timed | 101.65 ± 29.0% | 19.39 ± 11.7% | not timed | not timed | 165.38 ± 4.4% | | 1.05 | 1.70 | 8.92 |
| 08-words/long-english | 839 | 759.81 ± 0.3% | not timed | not timed | 720.99 ± 7.0% | 50.76 ± 3.8% | not timed | not timed | 752.16 ± 7.5% | | 1.01 | 1.05 | 14.97 |
| 09-aws-keys/full | 0 | 1397.93 ± 2.2% | not timed | not timed | 729.85 ± 9.4% | 100.57 ± 1.8% | not timed | not timed | 1380.91 ± 46.0% | | 1.01 | 1.92 | 13.90 |
| 09-aws-keys/quick | 0 | 1566.14 ± 18.6% | not timed | not timed | 1248.81 ± 13.8% | 592.84 ± 10.1% | not timed | not timed | 1543.13 ± 46.8% | | 1.01 | 1.25 | 2.64 |
| 10-bounded-repeat/letters-en | 1833 | 863.76 ± 3.3% | not timed | not timed | 733.45 ± 1.9% | 31.34 ± 7.0% | not timed | not timed | 851.65 ± 33.8% | | 1.01 | 1.18 | 27.56 |
| 10-bounded-repeat/letters-ru | 3475 | 718.56 ± 5.5% | not timed | not timed | 654.70 ± 5.6% | 30.96 ± 14.4% | not timed | not timed | 713.64 ± 5.3% | | 1.01 | 1.10 | 23.21 |
| 10-bounded-repeat/context | 53 | 145.16 ± 8.2% | not timed | not timed | 94.57 ± 3.0% | 30.14 ± 22.7% | not timed | not timed | 144.00 ± 13.7% | | 1.01 | 1.53 | 4.82 |
| 10-bounded-repeat/capitals | 11 | 776.12 ± 11.5% | not timed | not timed | 743.11 ± 4.8% | 55.19 ± 6.1% | not timed | not timed | 766.66 ± 12.7% | | 1.01 | 1.04 | 14.06 |
| 11-unstructured-to-json/extract | 600 | 116.01 ± 4.8% | not timed | not timed | 109.55 ± 2.3% | 79.06 ± 4.2% | not timed | not timed | 114.47 ± 11.6% | | 1.01 | 1.06 | 1.47 |
| 12-dictionary/single | 1 | 665.56 ± 0.8% | not timed | not timed | 646.47 ± 31.0% | 0.66 ± 38.6% | not timed | not timed | 665.63 ± 3.5% | | 1.00 | 1.03 | 1008.61 |
| 14-quadratic/1x | 100 | 42.97 ± 18.3% | not timed | not timed | 17.68 ± 4.6% | 1.49 ± 4.9% | not timed | not timed | 42.78 ± 4.1% | | 1.00 | 2.43 | 28.89 |
| 14-quadratic/2x | 200 | 39.03 ± 5.1% | not timed | not timed | 8.26 ± 4.8% | 0.80 ± 6.6% | not timed | not timed | 38.26 ± 6.3% | | 1.02 | 4.72 | 48.69 |
| 14-quadratic/10x | 1000 | 22.02 ± 4.1% | not timed | not timed | 1.48 ± 3.4% | 0.18 ± 7.0% | not timed | not timed | 22.10 ± 2.5% | | 1.00 | 14.90 | 125.15 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.76 ± 5.9% | not timed | not timed | 0.54 ± 6.4% | 0.87 ± 4.6% | not timed | not timed | 1.71 ± 12.5% | | 1.03 | 3.25 | 2.03 |
| 04-ruff-noqa/compile-real | 1 | 209.13 ± 5.8% | not timed | not timed | 21.32 ± 2.9% | 233.11 ± 4.7% | not timed | not timed | 206.48 ± 5.4% | | 1.01 | 9.81 | 0.90 |
| 05-lexer-veryl/compile-single | 1 | 22.78 ± 5.8% | not timed | not timed | 3.96 ± 4.9% | 11.10 ± 4.6% | not timed | not timed | 23.02 ± 4.2% | | 0.99 | 5.75 | 2.05 |
| 07-unicode-character-data/compile | 1 | 199.10 ± 13.2% | not timed | not timed | 41.92 ± 4.3% | 63.36 ± 1.7% | not timed | not timed | 200.55 ± 3.8% | | 0.99 | 4.75 | 3.14 |
| 09-aws-keys/compile-full | 1 | 78.24 ± 5.2% | not timed | not timed | 12.78 ± 12.7% | 37.12 ± 22.3% | not timed | not timed | 76.59 ± 7.0% | | 1.02 | 6.12 | 2.11 |
| 09-aws-keys/compile-quick | 1 | 309.48 ± 4.2% | not timed | not timed | 78.16 ± 3.5% | 223.94 ± 2.9% | not timed | not timed | 306.75 ± 2.7% | | 1.01 | 3.96 | 1.38 |
| 10-bounded-repeat/compile-context | 1 | 86.13 ± 4.9% | not timed | not timed | 17.52 ± 2.5% | 26.86 ± 4.2% | not timed | not timed | 85.33 ± 6.6% | | 1.01 | 4.92 | 3.21 |
| 10-bounded-repeat/compile-capitals | 1 | 122.63 ± 13.6% | not timed | not timed | 12.58 ± 2.9% | 38.07 ± 4.0% | not timed | not timed | 122.65 ± 2.1% | | 1.00 | 9.75 | 3.22 |
| 11-unstructured-to-json/compile | 1 | 302.97 ± 4.3% | not timed | not timed | 63.85 ± 11.8% | 115.11 ± 3.8% | not timed | not timed | 311.08 ± 5.0% | | 0.97 | 4.75 | 2.63 |
| 12-dictionary/compile-single | 1 | 0.45 ± 7.0% | not timed | not timed | 0.10 ± 83.4% | 0.14 ± 11.6% | not timed | not timed | 0.45 ± 3.2% | | 1.01 | 4.61 | 3.29 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 10.74 ± 3.5% | not timed | not timed | 10.61 ± 68.1% | 0.79 ± 28.4% | not timed | not timed | 11.07 ± 13.8% | | 0.97 | 1.01 | 13.58 |
| dictionary/search/english-10 | 690 | 504.18 ± 8.9% | not timed | not timed | 224.61 ± 2.9% | 0.01 ± 2.4% | not timed | not timed | 497.28 ± 7.6% | | 1.01 | 2.24 | 50445.31 |
| dictionary/search/english-15 | 15 | 633.65 ± 1.6% | not timed | not timed | 607.33 ± 1.0% | 0.59 ± 1.4% | not timed | not timed | 629.77 ± 2.0% | | 1.01 | 1.04 | 1078.30 |
| folly/awyer-inn-busted | 1 | 35988.09 ± 3.2% | not timed | not timed | 163.26 ± 3.6% | 70.91 ± 4.1% | not timed | not timed | 36026.77 ± 0.3% | | 1.00 | 220.43 | 507.51 |
| folly/literal-never-match-rare | 0 | 84164.67 ± 1.1% | not timed | not timed | 66543.92 ± 2.9% | 88664.32 ± 0.6% | not timed | not timed | 84455.64 ± 2.3% | | 1.00 | 1.26 | 0.95 |
| folly/literal-never-match-frequent | 0 | 70407.33 ± 1.2% | not timed | not timed | 64498.42 ± 1.6% | 2975.97 ± 3.9% | not timed | not timed | 70539.23 ± 5.0% | | 1.00 | 1.09 | 23.66 |
| folly/literal-never-match-tricksy | 1 | 39746.97 ± 1.4% | not timed | not timed | 8369.76 ± 3.9% | 3613.28 ± 6.0% | not timed | not timed | 39791.88 ± 1.1% | | 1.00 | 4.75 | 11.00 |
| grep/every-line | 239963 | 1780.53 ± 2.1% | not timed | not timed | 1261.35 ± 0.7% | 498.35 ± 11.3% | not timed | not timed | 1789.77 ± 2.5% | | 0.99 | 1.41 | 3.57 |
| grep/long-words-ascii | 5073 | 718.81 ± 2.1% | not timed | not timed | 602.99 ± 2.8% | 65.15 ± 8.9% | not timed | not timed | 721.56 ± 1.6% | | 1.00 | 1.19 | 11.03 |
| imported/leipzig/twain | 811 | 74190.98 ± 5.1% | not timed | not timed | 58959.16 ± 1.4% | 14711.05 ± 8.5% | not timed | not timed | 74415.39 ± 1.6% | | 1.00 | 1.26 | 5.04 |
| imported/leipzig/twain-insensitive | 965 | 22433.86 ± 1.9% | not timed | not timed | 16997.21 ± 1.2% | 62.72 ± 9.6% | not timed | not timed | 22394.64 ± 2.6% | | 1.00 | 1.32 | 357.71 |
| imported/leipzig/shing | 1540 | 41376.85 ± 6.6% | not timed | not timed | 26639.66 ± 15.3% | 52.12 ± 3.4% | not timed | not timed | 41543.32 ± 6.3% | | 1.00 | 1.55 | 793.84 |
| imported/leipzig/huck-saw | 262 | 34252.50 ± 0.6% | not timed | not timed | 23747.94 ± 1.5% | 52.10 ± 4.9% | not timed | not timed | 34192.33 ± 0.6% | | 1.00 | 1.44 | 657.38 |
| imported/leipzig/word-ending-nn | 262 | 714.63 ± 0.9% | not timed | not timed | 714.40 ± 0.8% | 39.77 ± 1.6% | not timed | not timed | 712.92 ± 3.1% | | 1.00 | 1.00 | 17.97 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 14187.03 ± 3.7% | not timed | not timed | 5449.33 ± 1.3% | 15.24 ± 4.7% | not timed | not timed | 14217.58 ± 2.4% | | 1.00 | 2.60 | 931.00 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 27792.29 ± 29.7% | not timed | not timed | 21762.24 ± 15.6% | 29.23 ± 1.2% | not timed | not timed | 27885.58 ± 0.2% | | 1.00 | 1.28 | 950.97 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 6603.19 ± 4.2% | not timed | not timed | 1139.31 ± 2.1% | 17.96 ± 1.6% | not timed | not timed | 6604.27 ± 0.4% | | 1.00 | 5.80 | 367.74 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 23533.08 ± 9.0% | not timed | not timed | 710.37 ± 0.5% | 18.49 ± 4.0% | not timed | not timed | 23961.28 ± 1.5% | | 0.98 | 33.13 | 1272.95 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 22278.38 ± 3.3% | not timed | not timed | 710.89 ± 2.3% | 16.21 ± 2.6% | not timed | not timed | 22202.96 ± 1.8% | | 1.00 | 31.34 | 1374.30 |
| imported/leipzig/tom-river | 2 | 16476.49 ± 0.5% | not timed | not timed | 17215.19 ± 2.1% | 51.68 ± 1.1% | not timed | not timed | 16542.55 ± 1.4% | | 1.00 | 0.96 | 318.85 |
| imported/leipzig/ing | 78424 | 699.33 ± 3.7% | not timed | not timed | 667.40 ± 3.4% | 43.17 ± 5.7% | not timed | not timed | 687.11 ± 0.7% | | 1.02 | 1.05 | 16.20 |
| imported/leipzig/ing-whitespace | 55248 | 2354.67 ± 0.6% | not timed | not timed | 2789.05 ± 0.7% | 31.99 ± 6.7% | not timed | not timed | 2338.39 ± 1.1% | | 1.01 | 0.84 | 73.60 |
| imported/leipzig/awyer-inn | 209 | 12823.13 ± 0.9% | not timed | not timed | 17560.08 ± 0.9% | 33.76 ± 5.1% | not timed | not timed | 12760.11 ± 4.3% | | 1.00 | 0.73 | 379.86 |
| imported/leipzig/quotes-bounded | 8886 | 2862.29 ± 5.8% | not timed | not timed | 3909.01 ± 3.8% | 57.42 ± 1.0% | not timed | not timed | 2792.99 ± 3.4% | | 1.02 | 0.73 | 49.85 |
| imported/leipzig/non-ascii-alternate | 2 | 62663.57 ± 3.3% | not timed | not timed | 24296.58 ± 4.7% | 81.19 ± 7.0% | not timed | not timed | 63352.31 ± 2.4% | | 0.99 | 2.58 | 771.82 |
| imported/leipzig/math-symbols | 69 | 4218.79 ± 1.4% | not timed | not timed | 699.33 ± 7.3% | 55.75 ± 3.6% | not timed | not timed | 4035.34 ± 39.6% | | 1.05 | 6.03 | 75.68 |
| imported/leipzig/bounded-strings-ending-z | 0 | 726.27 ± 4.7% | not timed | not timed | 714.14 ± 4.1% | 37.81 ± 12.2% | not timed | not timed | 736.12 ± 5.8% | | 0.99 | 1.02 | 19.21 |
| imported/lh3lh3-reb/uri | 17549 | 1296.69 ± 5.7% | not timed | not timed | 1500.51 ± 0.8% | 40.84 ± 3.6% | not timed | not timed | 1294.86 ± 5.4% | | 1.00 | 0.86 | 31.75 |
| imported/lh3lh3-reb/email | 15057 | 1970.04 ± 6.3% | not timed | not timed | 1461.27 ± 3.2% | 43.06 ± 6.7% | not timed | not timed | 1995.89 ± 3.9% | | 0.99 | 1.35 | 45.75 |
| imported/lh3lh3-reb/date | 668 | 1599.02 ± 3.1% | not timed | not timed | 1344.47 ± 3.0% | 73.11 ± 6.5% | not timed | not timed | 1588.24 ± 47.0% | | 1.01 | 1.19 | 21.87 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 946.82 ± 9.2% | not timed | not timed | 535.41 ± 5.1% | 22.89 ± 3.3% | not timed | not timed | 950.74 ± 7.8% | | 1.00 | 1.77 | 41.36 |
| imported/mariomka/email | 92 | 49290.49 ± 7.0% | not timed | not timed | 71918.41 ± 1.7% | 49.54 ± 0.5% | not timed | not timed | 49137.42 ± 3.1% | | 1.00 | 0.69 | 994.95 |
| imported/mariomka/uri | 5301 | 8257.40 ± 44.4% | not timed | not timed | 9282.75 ± 7.2% | 46.92 ± 24.4% | not timed | not timed | 8364.72 ± 4.6% | | 0.99 | 0.89 | 176.01 |
| imported/mariomka/ip | 5 | 2898.91 ± 8.7% | not timed | not timed | 2856.27 ± 0.6% | 32.69 ± 10.2% | not timed | not timed | 2899.34 ± 12.1% | | 1.00 | 1.01 | 88.68 |
| imported/rsc/no-exponential | 0 | 1153.67 ± 1.3% | not timed | not timed | 743.39 ± 1.2% | 35.26 ± 0.7% | not timed | not timed | 1149.35 ± 32.3% | | 1.00 | 1.55 | 32.72 |
| imported/rsc/literal | 1 | 3944.32 ± 10.6% | not timed | not timed | 3001.33 ± 26.0% | 325.16 ± 4.4% | not timed | not timed | 4026.62 ± 7.6% | | 0.98 | 1.31 | 12.13 |
| imported/rsc/not-literal | 2 | 1608.70 ± 6.2% | not timed | not timed | 1363.01 ± 16.7% | 76.25 ± 1.9% | not timed | not timed | 1627.48 ± 6.6% | | 0.99 | 1.18 | 21.10 |
| imported/rsc/match-class | 1 | 3110.97 ± 7.7% | not timed | not timed | 3071.22 ± 1.9% | 96.15 ± 2.8% | not timed | not timed | 3119.59 ± 0.8% | | 1.00 | 1.01 | 32.36 |
| imported/rsc/match-class-in-range | 1 | 3121.34 ± 12.5% | not timed | not timed | 4729.08 ± 7.1% | 99.53 ± 29.6% | not timed | not timed | 3119.69 ± 7.4% | | 1.00 | 0.66 | 31.36 |
| imported/rsc/match-class-unicode | 1 | 688.43 ± 5.2% | not timed | not timed | 652.26 ± 1.2% | 110.96 ± 16.1% | not timed | not timed | 684.55 ± 3.1% | | 1.01 | 1.06 | 6.20 |
| imported/rsc/anchored-literal-short-non-match | 0 | 2104.64 ± 1.8% | not timed | not timed | 1684.60 ± 5.5% | 435.90 ± 3.8% | not timed | not timed | 2113.28 ± 3.7% | | 1.00 | 1.25 | 4.83 |
| imported/rsc/anchored-literal-long-non-match | 0 | 33850.02 ± 7.0% | not timed | not timed | 25568.34 ± 2.2% | 6565.25 ± 3.3% | not timed | not timed | 33783.11 ± 0.6% | | 1.00 | 1.32 | 5.16 |
| imported/rsc/anchored-literal-short-match | 4 | 1140.79 ± 35.1% | not timed | not timed | 925.47 ± 1.2% | 144.32 ± 17.7% | not timed | not timed | 1150.51 ± 7.0% | | 0.99 | 1.23 | 7.90 |
| imported/rsc/anchored-literal-long-match | 4 | 17329.65 ± 2.9% | not timed | not timed | 14122.15 ± 3.4% | 2164.17 ± 12.9% | not timed | not timed | 17442.78 ± 3.7% | | 0.99 | 1.23 | 8.01 |
| imported/rsc/one-pass-short | 17 | 826.04 ± 5.1% | not timed | not timed | 453.24 ± 10.9% | 49.69 ± 4.7% | not timed | not timed | 831.78 ± 25.6% | | 0.99 | 1.82 | 16.62 |
| imported/rsc/one-pass-short-not | 17 | 403.94 ± 20.2% | not timed | not timed | 436.75 ± 28.6% | 43.35 ± 13.0% | not timed | not timed | 433.79 ± 2.3% | | 0.93 | 0.92 | 9.32 |
| imported/rsc/one-pass-long-prefix | 26 | 750.77 ± 4.2% | not timed | not timed | 507.29 ± 3.0% | 177.07 ± 14.2% | not timed | not timed | 723.03 ± 2.0% | | 1.04 | 1.48 | 4.24 |
| imported/rsc/one-pass-long-prefix-not | 26 | 752.91 ± 7.2% | not timed | not timed | 509.64 ± 0.7% | 113.62 ± 11.4% | not timed | not timed | 762.97 ± 7.3% | | 0.99 | 1.48 | 6.63 |
| imported/rsc/long-needle1 | 31 | 86251.30 ± 1.9% | not timed | not timed | 66354.77 ± 24.6% | 5.72 ± 2.8% | not timed | not timed | 86324.30 ± 3.6% | | 1.00 | 1.30 | 15069.15 |
| imported/rsc/long-needle2 | 31 | 86382.64 ± 3.1% | not timed | not timed | 352.39 ± 2.0% | 5.91 ± 23.6% | not timed | not timed | 85558.73 ± 1.9% | | 1.01 | 245.13 | 14622.82 |
| imported/rsc/easy0-32 | 26 | 2907.98 ± 0.8% | not timed | not timed | 2754.47 ± 1.2% | 225.05 ± 13.3% | not timed | not timed | 2761.10 ± 2.3% | | 1.05 | 1.06 | 12.92 |
| imported/rsc/easy0-1k | 26 | 32095.81 ± 3.6% | not timed | not timed | 30411.94 ± 7.7% | 3329.23 ± 12.3% | not timed | not timed | 32779.09 ± 6.4% | | 0.98 | 1.06 | 9.64 |
| imported/rsc/easy0-32k | 26 | 82002.54 ± 8.7% | not timed | not timed | 63684.43 ± 10.7% | 38483.42 ± 26.4% | not timed | not timed | 82476.89 ± 2.5% | | 0.99 | 1.29 | 2.13 |
| imported/rsc/easy0-1mb | 26 | 95749.63 ± 4.5% | not timed | not timed | 66534.62 ± 0.5% | 99226.72 ± 1.2% | not timed | not timed | 94790.48 ± 1.7% | | 1.01 | 1.44 | 0.96 |
| imported/rsc/easy1-32 | 19 | 1166.32 ± 43.2% | not timed | not timed | 1315.47 ± 2.9% | 211.73 ± 19.9% | not timed | not timed | 1209.92 ± 3.5% | | 0.96 | 0.89 | 5.51 |
| imported/rsc/easy1-1k | 19 | 23800.47 ± 4.9% | not timed | not timed | 24716.15 ± 4.0% | 3720.18 ± 10.2% | not timed | not timed | 24958.77 ± 18.8% | | 0.95 | 0.96 | 6.40 |
| imported/rsc/easy1-32k | 19 | 755076.68 ± 3.8% | not timed | not timed | 784449.55 ± 4.7% | 41937.20 ± 16.6% | not timed | not timed | 787824.32 ± 5.9% | | 0.96 | 0.96 | 18.00 |
| imported/rsc/easy1-1mb | 19 | 24608169.63 ± 3.6% | not timed | not timed | 26966579.54 ± 4.5% | 102869.46 ± 3.7% | not timed | not timed | 24103749.22 ± 60.7% | | 1.02 | 0.91 | 239.22 |
| imported/rsc/medium-32 | 27 | 1075.97 ± 16.7% | not timed | not timed | 1132.42 ± 4.1% | 112.04 ± 8.5% | not timed | not timed | 1131.78 ± 4.8% | | 0.95 | 0.95 | 9.60 |
| imported/rsc/medium-1k | 27 | 20072.71 ± 4.5% | not timed | not timed | 21056.69 ± 11.7% | 117.31 ± 4.5% | not timed | not timed | 20057.60 ± 18.0% | | 1.00 | 0.95 | 171.10 |
| imported/rsc/medium-32k | 27 | 636595.35 ± 4.9% | not timed | not timed | 637176.68 ± 23.4% | 83.16 ± 7.2% | not timed | not timed | 639737.75 ± 15.7% | | 1.00 | 1.00 | 7655.04 |
| imported/rsc/medium-1mb | 27 | 19460351.78 ± 5.0% | not timed | not timed | 20873497.95 ± 2.3% | 79.66 ± 3.2% | not timed | not timed | 19679928.35 ± 16.4% | | 0.99 | 0.93 | 244277.75 |
| imported/rsc/hard-32 | 58 | 550.78 ± 7.8% | not timed | not timed | 508.87 ± 5.6% | 76.00 ± 9.3% | not timed | not timed | 563.19 ± 9.3% | | 0.98 | 1.08 | 7.25 |
| imported/rsc/hard-1k | 27 | 18672.23 ± 5.3% | not timed | not timed | 20315.01 ± 4.1% | 59.86 ± 9.6% | not timed | not timed | 18997.43 ± 2.1% | | 0.98 | 0.92 | 311.91 |
| imported/rsc/hard-32k | 27 | 581074.96 ± 3.1% | not timed | not timed | 613606.01 ± 2.0% | 46.57 ± 2.0% | not timed | not timed | 572253.18 ± 2.9% | | 1.02 | 0.95 | 12476.98 |
| imported/rsc/hard-1mb | 51 | 10752309.19 ± 5.5% | not timed | not timed | 10451770.12 ± 1.7% | 47.13 ± 3.8% | not timed | not timed | 10886309.76 ± 15.3% | | 0.99 | 1.03 | 228164.61 |
| imported/rsc/reallyhard0-32 | 58 | 390.17 ± 3.1% | not timed | not timed | 341.70 ± 7.0% | 74.31 ± 8.4% | not timed | not timed | 381.64 ± 9.1% | | 1.02 | 1.14 | 5.25 |
| imported/rsc/reallyhard0-1k | 27 | 703.41 ± 3.2% | not timed | not timed | 694.64 ± 2.7% | 60.00 ± 7.1% | not timed | not timed | 694.68 ± 3.2% | | 1.01 | 1.01 | 11.72 |
| imported/rsc/reallyhard0-32k | 27 | 716.22 ± 0.9% | not timed | not timed | 715.09 ± 2.0% | 48.18 ± 7.7% | not timed | not timed | 717.23 ± 4.1% | | 1.00 | 1.00 | 14.87 |
| imported/rsc/reallyhard0-1mb | 51 | 744.50 ± 4.6% | not timed | not timed | 747.84 ± 3.7% | 48.00 ± 4.9% | not timed | not timed | 736.10 ± 7.1% | | 1.01 | 1.00 | 15.51 |
| imported/rsc/reallyreallyhard0-32 | 47 | 450.14 ± 6.8% | not timed | not timed | 272.22 ± 50.4% | 97.53 ± 31.7% | not timed | not timed | 459.34 ± 10.9% | | 0.98 | 1.65 | 4.62 |
| imported/rsc/reallyreallyhard0-1k | 16 | 11202.62 ± 10.2% | not timed | not timed | 11278.78 ± 9.5% | 51.12 ± 6.3% | not timed | not timed | 11332.51 ± 14.5% | | 0.99 | 0.99 | 219.14 |
| imported/rsc/reallyreallyhard0-32k | 16 | 73948.72 ± 7.1% | not timed | not timed | 58571.52 ± 2.8% | 40.13 ± 5.5% | not timed | not timed | 75568.13 ± 4.6% | | 0.98 | 1.26 | 1842.56 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 88486.92 ± 14.8% | not timed | not timed | 68045.91 ± 4.9% | 41.33 ± 2.4% | not timed | not timed | 87655.68 ± 4.2% | | 1.01 | 1.30 | 2140.96 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 427.64 ± 3.1% | not timed | not timed | 280.15 ± 5.4% | 93.69 ± 11.9% | not timed | not timed | 428.33 ± 4.6% | | 1.00 | 1.53 | 4.56 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 8754.42 ± 8.8% | not timed | not timed | 10600.14 ± 2.0% | 49.33 ± 37.6% | not timed | not timed | 8776.85 ± 1.0% | | 1.00 | 0.83 | 177.45 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 69234.05 ± 6.3% | not timed | not timed | 56909.41 ± 22.6% | 39.54 ± 2.4% | not timed | not timed | 69073.43 ± 7.8% | | 1.00 | 1.22 | 1751.10 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 83436.06 ± 5.0% | not timed | not timed | 66501.21 ± 5.1% | 40.43 ± 5.5% | not timed | not timed | 83294.04 ± 4.7% | | 1.00 | 1.25 | 2063.84 |
| imported/sherlock/name-sherlock | 776 | 67507.78 ± 10.0% | not timed | not timed | 52617.66 ± 6.1% | 16904.59 ± 57.6% | not timed | not timed | 67272.28 ± 18.8% | | 1.00 | 1.28 | 3.99 |
| imported/sherlock/name-holmes | 2766 | 40730.71 ± 2.5% | not timed | not timed | 35705.20 ± 4.3% | 4938.19 ± 3.3% | not timed | not timed | 40605.06 ± 45.2% | | 1.00 | 1.14 | 8.25 |
| imported/sherlock/name-sherlock-holmes | 1365 | 66522.68 ± 5.0% | not timed | not timed | 52804.50 ± 73.6% | 12429.44 ± 4.8% | not timed | not timed | 67075.67 ± 5.8% | | 0.99 | 1.26 | 5.35 |
| imported/sherlock/name-sherlock-casei | 816 | 65944.00 ± 4.9% | not timed | not timed | 14631.09 ± 2.5% | 51.38 ± 3.7% | not timed | not timed | 65920.58 ± 10.6% | | 1.00 | 4.51 | 1283.40 |
| imported/sherlock/name-holmes-casei | 2802 | 32322.67 ± 8.9% | not timed | not timed | 8965.41 ± 7.7% | 65.84 ± 5.2% | not timed | not timed | 33571.71 ± 7.0% | | 0.96 | 3.61 | 490.94 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 50460.99 ± 61.4% | not timed | not timed | 14113.65 ± 70.5% | 48.57 ± 20.9% | not timed | not timed | 53131.98 ± 25.3% | | 0.95 | 3.58 | 1038.83 |
| imported/sherlock/name-whitespace | 1461 | 35967.54 ± 6.4% | not timed | not timed | 36480.59 ± 6.1% | 11507.20 ± 18.9% | not timed | not timed | 35037.61 ± 10.7% | | 1.03 | 0.99 | 3.13 |
| imported/sherlock/name-alt1 | 1142 | 41088.51 ± 76.1% | not timed | not timed | 44581.82 ± 3.7% | 6504.79 ± 31.2% | not timed | not timed | 41880.83 ± 7.2% | | 0.98 | 0.92 | 6.32 |
| imported/sherlock/name-alt2 | 3542 | 23817.46 ± 4.7% | not timed | not timed | 12145.66 ± 10.8% | 53.43 ± 7.8% | not timed | not timed | 23535.79 ± 10.0% | | 1.01 | 1.96 | 445.75 |
| imported/sherlock/name-alt3 | 4507 | 15618.24 ± 1.6% | not timed | not timed | 11714.28 ± 4.4% | 17.51 ± 7.9% | not timed | not timed | 15591.56 ± 2.7% | | 1.00 | 1.33 | 891.94 |
| imported/sherlock/name-alt3-casei | 4593 | 2509.45 ± 20.5% | not timed | not timed | 1716.92 ± 6.5% | 10.98 ± 7.5% | not timed | not timed | 2540.58 ± 11.6% | | 0.99 | 1.46 | 228.59 |
| imported/sherlock/name-alt4 | 3686 | 13152.34 ± 4.3% | not timed | not timed | 9590.13 ± 11.6% | 54.95 ± 24.0% | not timed | not timed | 13052.53 ± 24.4% | | 1.01 | 1.37 | 239.34 |
| imported/sherlock/name-alt4-casei | 4254 | 7102.15 ± 5.8% | not timed | not timed | 5078.11 ± 20.8% | 32.12 ± 6.1% | not timed | not timed | 7118.93 ± 6.3% | | 1.00 | 1.40 | 221.09 |
| imported/sherlock/name-alt5 | 4028 | 19592.87 ± 5.5% | not timed | not timed | 12126.06 ± 7.5% | 39.66 ± 3.6% | not timed | not timed | 19746.44 ± 7.1% | | 0.99 | 1.62 | 493.99 |
| imported/sherlock/name-alt5-casei | 4104 | 9706.30 ± 1.4% | not timed | not timed | 3944.37 ± 1.4% | 24.20 ± 2.4% | not timed | not timed | 9670.56 ± 2.3% | | 1.00 | 2.46 | 401.11 |
| imported/sherlock/no-match-uncommon | 0 | 91570.93 ± 17.2% | not timed | not timed | 89113.37 ± 37.1% | 80961.61 ± 9.7% | not timed | not timed | 92435.47 ± 6.9% | | 0.99 | 1.03 | 1.13 |
| imported/sherlock/no-match-common | 0 | 92551.83 ± 1.3% | not timed | not timed | 94538.12 ± 0.9% | 2481.39 ± 0.4% | not timed | not timed | 93191.45 ± 0.2% | | 0.99 | 0.98 | 37.30 |
| imported/sherlock/no-match-really-common | 0 | 75721.33 ± 2.8% | not timed | not timed | 66778.29 ± 21.6% | 2468.55 ± 3.7% | not timed | not timed | 75480.50 ± 2.8% | | 1.00 | 1.13 | 30.67 |
| imported/sherlock/the-lower | 21654 | 4162.12 ± 3.3% | not timed | not timed | 4159.13 ± 2.1% | 376.84 ± 8.5% | not timed | not timed | 4170.71 ± 2.4% | | 1.00 | 1.00 | 11.04 |
| imported/sherlock/the-upper | 2223 | 31842.95 ± 5.7% | not timed | not timed | 33468.66 ± 8.9% | 4335.91 ± 23.1% | not timed | not timed | 32257.78 ± 6.9% | | 0.99 | 0.95 | 7.34 |
| imported/sherlock/the-casei | 23961 | 3643.71 ± 29.4% | not timed | not timed | 1775.53 ± 5.5% | 49.04 ± 44.1% | not timed | not timed | 3728.35 ± 5.5% | | 0.98 | 2.05 | 74.31 |
| imported/sherlock/everything-greedy | 581881 | 394.55 ± 9.3% | not timed | not timed | 231.33 ± 8.5% | 42.88 ± 20.8% | not timed | not timed | 392.57 ± 7.2% | | 1.01 | 1.71 | 9.20 |
| imported/sherlock/everything-greedy-nl | 594933 | 602.29 ± 3.1% | not timed | not timed | 290.13 ± 10.8% | 53.57 ± 16.6% | not timed | not timed | 605.26 ± 2.2% | | 1.00 | 2.08 | 11.24 |
| imported/sherlock/letters | 447175 | 89.97 ± 2.2% | not timed | not timed | 43.02 ± 10.1% | 10.23 ± 6.9% | not timed | not timed | 90.41 ± 1.1% | | 1.00 | 2.09 | 8.79 |
| imported/sherlock/letters-upper | 14180 | 531.46 ± 2.1% | not timed | not timed | 444.78 ± 3.1% | 43.56 ± 32.4% | not timed | not timed | 535.99 ± 2.3% | | 0.99 | 1.19 | 12.20 |
| imported/sherlock/letters-lower | 432995 | 89.17 ± 7.6% | not timed | not timed | 45.80 ± 4.6% | 8.25 ± 14.6% | not timed | not timed | 90.19 ± 1.9% | | 0.99 | 1.95 | 10.80 |
| imported/sherlock/words | 447639 | 152.46 ± 8.2% | not timed | not timed | 107.14 ± 2.2% | 20.06 ± 22.0% | not timed | not timed | 153.99 ± 2.3% | | 0.99 | 1.42 | 7.60 |
| imported/sherlock/before-holmes | 4073 | 15719.69 ± 20.6% | not timed | not timed | 15727.61 ± 70.2% | 37.16 ± 5.1% | not timed | not timed | 17374.87 ± 4.9% | | 0.90 | 1.00 | 423.06 |
| imported/sherlock/before-after-holmes | 2593 | 16823.11 ± 5.7% | not timed | not timed | 19244.90 ± 6.5% | 37.52 ± 4.9% | not timed | not timed | 17296.35 ± 16.0% | | 0.97 | 0.87 | 448.38 |
| imported/sherlock/holmes-cochar-watson | 150 | 12070.57 ± 5.0% | not timed | not timed | 9806.39 ± 2.1% | 52.88 ± 26.6% | not timed | not timed | 12079.79 ± 6.7% | | 1.00 | 1.23 | 228.27 |
| imported/sherlock/holmes-coword-watson | 14309 | 1563.32 ± 3.2% | not timed | not timed | 1545.21 ± 8.6% | 11.58 ± 6.6% | not timed | not timed | 1575.16 ± 3.9% | | 0.99 | 1.01 | 135.05 |
| imported/sherlock/quotes | 14437 | 1849.97 ± 12.8% | not timed | not timed | 2976.36 ± 17.7% | 53.04 ± 5.6% | not timed | not timed | 1848.71 ± 6.6% | | 1.00 | 0.62 | 34.88 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 45805.28 ± 0.3% | not timed | not timed | 40748.74 ± 2.1% | 60.21 ± 24.6% | not timed | not timed | 45774.39 ± 3.3% | | 1.00 | 1.12 | 760.78 |
| imported/sherlock/word-ending-n | 35297 | 562.07 ± 2.8% | not timed | not timed | 476.24 ± 2.9% | 37.28 ± 18.7% | not timed | not timed | 559.20 ± 5.2% | | 1.01 | 1.18 | 15.08 |
| imported/sherlock/repeated-class-negation | 2130 | 22030.15 ± 2.2% | not timed | not timed | 23344.33 ± 5.3% | 15.45 ± 2.9% | not timed | not timed | 22003.31 ± 3.3% | | 1.00 | 0.94 | 1425.96 |
| imported/sherlock/ing-suffix | 20547 | 691.53 ± 6.3% | not timed | not timed | 613.30 ± 4.6% | 44.02 ± 30.1% | not timed | not timed | 683.77 ± 11.3% | | 1.01 | 1.13 | 15.71 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 2131.43 ± 7.8% | not timed | not timed | 3486.67 ± 4.2% | 32.13 ± 3.1% | not timed | not timed | 2171.73 ± 3.6% | | 0.98 | 0.61 | 66.34 |
| opt/accelerate/whole-line | 239963 | 669.37 ± 4.7% | not timed | not timed | 511.47 ± 4.2% | 116.23 ± 16.9% | not timed | not timed | 630.96 ± 3.0% | | 1.06 | 1.31 | 5.76 |
| opt/accelerate/non-dna | 16745 | 581.29 ± 1.4% | not timed | not timed | 543.95 ± 3.0% | 47.45 ± 19.4% | not timed | not timed | 551.87 ± 6.5% | | 1.05 | 1.07 | 12.25 |
| opt/backtrack/words-english | 40536 | 186.66 ± 4.3% | not timed | not timed | 143.96 ± 4.0% | 29.85 ± 17.2% | not timed | not timed | 188.04 ± 3.9% | | 0.99 | 1.30 | 6.25 |
| opt/fixed-length/too-small-ascii | 0 | 1947.16 ± 10.9% | not timed | not timed | 1158.50 ± 1.3% | 172.73 ± 2.5% | not timed | not timed | 1957.52 ± 5.4% | | 0.99 | 1.68 | 11.27 |
| opt/fixed-length/too-big-ascii | 0 | 17502.75 ± 10.7% | not timed | not timed | 8975.04 ± 17.3% | 209.90 ± 50.0% | not timed | not timed | 17407.55 ± 8.1% | | 1.01 | 1.95 | 83.38 |
| opt/fixed-length/go33484-1 | 0 | 3426091.96 ± 6.1% | not timed | not timed | 1691318.69 ± 4.8% | 122354.73 ± 11.1% | not timed | not timed | 3397100.51 ± 3.2% | | 1.01 | 2.03 | 28.00 |
| opt/fixed-length/go33484-2 | 0 | 3417771.06 ± 7.5% | not timed | not timed | 1692634.78 ± 20.5% | 45416.76 ± 2.1% | not timed | not timed | 3407716.97 ± 6.1% | | 1.00 | 2.02 | 75.25 |
| opt/fixed-length/go33484-3 | 0 | 346419.57 ± 25.2% | not timed | not timed | 170714.04 ± 6.3% | 1289.83 ± 6.7% | not timed | not timed | 339927.14 ± 82.3% | | 1.02 | 2.03 | 268.58 |
| opt/literal-alt/one-pattern | 1 | 758.45 ± 2.0% | not timed | not timed | 698.44 ± 3.3% | 0.63 ± 4.2% | not timed | not timed | 726.77 ± 4.0% | | 1.04 | 1.09 | 1209.12 |
| opt/onepass/fn-predicate | 916 | 595.70 ± 8.6% | not timed | not timed | 510.50 ± 2.7% | 290.53 ± 15.2% | not timed | not timed | 590.07 ± 3.8% | | 1.01 | 1.17 | 2.05 |
| opt/onepass/first-three-words-english | 35128 | 238.39 ± 2.4% | not timed | not timed | 312.56 ± 1.8% | 115.25 ± 7.5% | not timed | not timed | 236.38 ± 3.6% | | 1.01 | 0.76 | 2.07 |
| opt/prefilter/literal-english | 1 | 88850.55 ± 5.3% | not timed | not timed | 68119.53 ± 1.0% | 35046.06 ± 38.0% | not timed | not timed | 88434.82 ± 3.8% | | 1.00 | 1.30 | 2.54 |
| opt/prefilter/literal-casei-english | 1 | 69374.75 ± 3.2% | not timed | not timed | 18170.93 ± 3.4% | 51.35 ± 1.5% | not timed | not timed | 69004.13 ± 4.8% | | 1.01 | 3.82 | 1351.00 |
| opt/prefilter/literal-russian | 1 | 89224.00 ± 4.4% | not timed | not timed | 68006.48 ± 51.1% | 4164.26 ± 3.8% | not timed | not timed | 89331.74 ± 5.4% | | 1.00 | 1.31 | 21.43 |
| opt/prefilter/literal-casei-russian | 1 | 37774.21 ± 3.7% | not timed | not timed | 12975.14 ± 4.6% | 57.37 ± 4.9% | not timed | not timed | 36858.27 ± 5.0% | | 1.02 | 2.91 | 658.39 |
| opt/prefilter/rust-functions | 948 | 19925.58 ± 1.3% | not timed | not timed | 16414.07 ± 2.1% | 2407.75 ± 1.7% | not timed | not timed | 19824.88 ± 11.5% | | 1.01 | 1.21 | 8.28 |
| opt/reverse-anchored/word-end | 1 | 49610822.79 ± 31.2% | not timed | not timed | 36309135.98 ± 1.7% | 83.03 ± 7.6% | not timed | not timed | 49178565.36 ± 5.2% | | 1.01 | 1.37 | 597531.82 |
| opt/reverse-inner/holmes | 2593 | 16887.12 ± 1.7% | not timed | not timed | 18917.93 ± 2.0% | 35.50 ± 35.3% | not timed | not timed | 17252.60 ± 4.5% | | 0.98 | 0.89 | 475.65 |
| opt/reverse-inner/email | 47 | 94067.87 ± 7.1% | not timed | not timed | 105260.28 ± 9.1% | 49.23 ± 8.8% | not timed | not timed | 93302.74 ± 8.9% | | 1.01 | 0.89 | 1910.87 |
| opt/reverse-inner/factored-prefix | 3542 | 697.33 ± 20.2% | not timed | not timed | 688.09 ± 4.6% | 19.50 ± 37.7% | not timed | not timed | 697.65 ± 2.2% | | 1.00 | 1.01 | 35.76 |
| opt/reverse-inner/no-quadratic-backward | 0 | 33086.95 ± 47.8% | not timed | not timed | 713.72 ± 4.7% | 121.34 ± 4.1% | not timed | not timed | 33029.12 ± 8.7% | | 1.00 | 46.36 | 272.68 |
| opt/reverse-inner/no-quadratic-forward | 0 | 819.21 ± 17.9% | not timed | not timed | 324.04 ± 22.1% | 38.58 ± 2.2% | not timed | not timed | 818.01 ± 9.3% | | 1.00 | 2.53 | 21.23 |
| opt/reverse-suffix/holmes | 4073 | 16848.01 ± 35.5% | not timed | not timed | 15028.81 ± 4.4% | 35.42 ± 0.7% | not timed | not timed | 17080.92 ± 4.4% | | 0.99 | 1.12 | 475.65 |
| opt/reverse-suffix/no-quadratic | 0 | 32841.15 ± 3.8% | not timed | not timed | 707.88 ± 8.5% | 119.79 ± 6.2% | not timed | not timed | 32656.47 ± 2.3% | | 1.01 | 46.39 | 274.16 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 262.29 ± 2.5% | not timed | not timed | 256.17 ± 3.7% | 22.93 ± 15.7% | not timed | not timed | 258.17 ± 2.3% | | 1.02 | 1.02 | 11.44 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 263.88 ± 11.4% | not timed | not timed | 266.70 ± 1.7% | 23.24 ± 3.7% | not timed | not timed | 250.46 ± 1.3% | | 1.05 | 0.99 | 11.36 |
| reported/i1095-word-repetition/unicode-search | 512 | 345.23 ± 30.1% | not timed | not timed | 0.81 ± 2.4% | 167.14 ± 8.5% | not timed | not timed | 345.66 ± 15.4% | | 1.00 | 425.04 | 2.07 |
| reported/i1095-word-repetition/ascii-search | 256 | 381.03 ± 6.2% | not timed | not timed | 364.27 ± 1.6% | 159.01 ± 2.6% | not timed | not timed | 379.79 ± 1.8% | | 1.00 | 1.05 | 2.40 |
| reported/i13-subset-regex/original-ascii | 4094 | 14283.83 ± 3.2% | not timed | not timed | 5296.25 ± 6.4% | 15.24 ± 4.1% | not timed | not timed | 14222.27 ± 2.0% | | 1.00 | 2.70 | 937.06 |
| reported/i13-subset-regex/original-unicode | 4094 | 14050.22 ± 3.3% | not timed | not timed | 288.03 ± 3.7% | 15.16 ± 1.7% | not timed | not timed | 14127.19 ± 2.5% | | 0.99 | 48.78 | 926.83 |
| reported/i13-subset-regex/big-ascii | 1955 | 13002.83 ± 4.0% | not timed | not timed | 76.16 ± 4.1% | 13.03 ± 2.5% | not timed | not timed | 13109.05 ± 2.0% | | 0.99 | 170.73 | 997.54 |
| reported/i13-subset-regex/big-unicode | 1955 | 13151.03 ± 4.6% | not timed | not timed | 14.17 ± 57.3% | 13.19 ± 2.3% | not timed | not timed | 13188.48 ± 6.8% | | 1.00 | 928.19 | 997.30 |
| reported/i13-subset-regex/huge-ascii | 55 | 12093.61 ± 3.5% | not timed | not timed | 13.41 ± 3.3% | 12.25 ± 3.4% | not timed | not timed | 12162.10 ± 1.7% | | 0.99 | 901.85 | 986.88 |
| reported/i13-subset-regex/huge-unicode | 55 | 12123.04 ± 8.9% | not timed | not timed | 13.38 ± 4.7% | 12.19 ± 2.9% | not timed | not timed | 12010.36 ± 3.8% | | 1.01 | 906.17 | 994.33 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 10.13 ± 1.6% | not timed | not timed | 13.27 ± 1.5% | 12.18 ± 4.4% | not timed | not timed | 10.19 ± 5.6% | | 0.99 | 0.76 | 0.83 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 9.79 ± 4.5% | not timed | not timed | 13.32 ± 2.3% | 12.23 ± 5.1% | not timed | not timed | 10.17 ± 5.4% | | 0.96 | 0.73 | 0.80 |
| reported/i787-keywords/ascii | 5674 | 665.62 ± 26.6% | not timed | not timed | 209.90 ± 4.8% | 10.33 ± 4.0% | not timed | not timed | 671.30 ± 6.3% | | 0.99 | 3.17 | 64.44 |
| reported/i787-keywords/opt-ascii | 5674 | 661.79 ± 3.9% | not timed | not timed | 342.84 ± 5.7% | 17.14 ± 11.7% | not timed | not timed | 657.34 ± 48.0% | | 1.01 | 1.93 | 38.61 |
| slow/quadratic-regex-1x | 100 | 9.86 ± 2.8% | not timed | not timed | 8.40 ± 4.7% | 0.08 ± 5.2% | not timed | not timed | 10.63 ± 3.2% | | 0.93 | 1.17 | 124.85 |
| slow/quadratic-regex-2x | 199 | 4.58 ± 4.1% | not timed | not timed | 3.95 ± 4.3% | 0.02 ± 5.4% | not timed | not timed | 4.67 ± 6.4% | | 0.98 | 1.16 | 225.80 |
| slow/quadratic-haystack-1x | 100 | 41.31 ± 6.6% | not timed | not timed | 17.00 ± 5.6% | 1.47 ± 7.8% | not timed | not timed | 41.80 ± 6.2% | | 0.99 | 2.43 | 28.01 |
| slow/quadratic-haystack-2x | 200 | 37.35 ± 5.4% | not timed | not timed | 8.00 ± 3.2% | 0.78 ± 15.1% | not timed | not timed | 37.67 ± 10.5% | | 0.99 | 4.67 | 47.89 |
| unicode/codepoints/any-one | 1112064 | 474.94 ± 2.7% | not timed | not timed | 365.58 ± 7.0% | 25.94 ± 24.4% | not timed | not timed | 489.03 ± 6.0% | | 0.97 | 1.30 | 18.31 |
| unicode/codepoints/any-all | 4382592 | 342.32 ± 4.9% | not timed | not timed | 344.57 ± 5.6% | 191.84 ± 3.6% | not timed | not timed | 339.88 ± 8.4% | | 1.01 | 0.99 | 1.78 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.90 ± 3.6% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 738.59 ± 34.3% | not timed | not timed | 743.98 ± 4.7% | 229.97 ± 59.6% | not timed | not timed | 742.38 ± 4.7% | | 0.99 | 0.99 | 3.21 |
| unicode/overlapping-words/ascii | 6156 | 59.40 ± 4.2% | not timed | not timed | 59.09 ± 3.0% | 6.19 ± 4.4% | not timed | not timed | 59.44 ± 3.5% | | 1.00 | 1.01 | 9.59 |
| unicode/overlapping-words/english | 6156 | 32.87 ± 8.7% | not timed | not timed | 6.75 ± 8.5% | 3.70 ± 18.3% | not timed | not timed | 32.98 ± 12.1% | | 1.00 | 4.87 | 8.89 |
| unicode/overlapping-words/russian | 5710 | 14.60 ± 8.8% | not timed | not timed | 6.18 ± 4.2% | 9.60 ± 6.8% | not timed | not timed | 14.65 ± 5.3% | | 1.00 | 2.36 | 1.52 |
| unicode/word/boundary-any-english | 450561 | 175.55 ± 37.0% | not timed | not timed | 110.46 ± 13.4% | 18.43 ± 5.7% | not timed | not timed | 173.39 ± 6.4% | | 1.01 | 1.59 | 9.53 |
| unicode/word/boundary-long-english | 3466 | 734.61 ± 4.0% | not timed | not timed | 726.95 ± 3.7% | 50.67 ± 5.4% | not timed | not timed | 745.06 ± 6.8% | | 0.99 | 1.01 | 14.50 |
| unicode/word/around-holmes-english | 27 | 85064.59 ± 6.1% | not timed | not timed | 67101.86 ± 6.9% | 35.54 ± 48.9% | not timed | not timed | 82148.06 ± 13.9% | | 1.04 | 1.27 | 2393.36 |
| wild/bibleref/long | 874 | 669.91 ± 3.1% | not timed | not timed | 673.85 ± 2.9% | 10.96 ± 2.1% | not timed | not timed | 671.34 ± 1.6% | | 1.00 | 0.99 | 61.11 |
| wild/bibleref/short | 30 | 37.48 ± 14.6% | not timed | not timed | 46.85 ± 10.4% | 22.83 ± 21.2% | not timed | not timed | 36.88 ± 8.6% | | 1.02 | 0.80 | 1.64 |
| wild/bibleref/line | 874 | 626.62 ± 4.7% | not timed | not timed | 339.31 ± 11.4% | 13.26 ± 3.9% | not timed | not timed | 688.85 ± 20.0% | | 0.91 | 1.85 | 47.26 |
| wild/caddy/caddy | 6 | 615.73 ± 5.8% | not timed | not timed | 354.93 ± 3.9% | 103.91 ± 8.5% | not timed | not timed | 632.37 ± 7.3% | | 0.97 | 1.73 | 5.93 |
| wild/dot-star-capture/rust-src-tools | 6 | 2077.75 ± 0.6% | not timed | not timed | 469.49 ± 2.1% | 22.74 ± 1.8% | not timed | not timed | 2076.56 ± 1.3% | | 1.00 | 4.43 | 91.39 |
| wild/ruff/noqa | 84 | 701.23 ± 2.9% | not timed | not timed | 699.14 ± 3.7% | 31.92 ± 7.7% | not timed | not timed | 707.85 ± 2.0% | | 0.99 | 1.00 | 21.97 |
| wild/ruff/unnecessary-coding-comment | 16 | 1387.75 ± 3.5% | not timed | not timed | 926.06 ± 1.9% | 186.54 ± 17.2% | not timed | not timed | 1373.45 ± 5.6% | | 1.01 | 1.50 | 7.44 |
| wild/ruff/string-quote-prefix | 2972 | 2080.19 ± 2.0% | not timed | not timed | 789.71 ± 0.9% | 454.41 ± 28.3% | not timed | not timed | 2047.16 ± 15.0% | | 1.02 | 2.63 | 4.58 |
| wild/ruff/space-around-operator | 1224378 | 312.98 ± 6.7% | not timed | not timed | 275.83 ± 7.5% | 26.74 ± 6.2% | not timed | not timed | 311.23 ± 7.1% | | 1.01 | 1.13 | 11.71 |
| wild/ruff/shebang | 282 | 1425.52 ± 6.5% | not timed | not timed | 523.75 ± 7.0% | 161.55 ± 13.9% | not timed | not timed | 1406.46 ± 5.8% | | 1.01 | 2.72 | 8.82 |
| wild/rustsec-cargo-audit/original-unix | 471 | 29841.64 ± 3.0% | not timed | not timed | 32272.40 ± 2.0% | 11842.59 ± 2.5% | not timed | not timed | 29944.33 ± 4.6% | | 1.00 | 0.92 | 2.52 |
| wild/rustsec-cargo-audit/original-windows | 462 | 28707.56 ± 3.5% | not timed | not timed | 30453.51 ± 8.8% | 11103.46 ± 7.3% | not timed | not timed | 28407.53 ± 3.9% | | 1.01 | 0.94 | 2.59 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 28989.47 ± 3.2% | not timed | not timed | 31396.70 ± 2.1% | 11343.20 ± 23.5% | not timed | not timed | 28976.58 ± 3.8% | | 1.00 | 0.92 | 2.56 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 25349.37 ± 11.7% | not timed | not timed | 31057.01 ± 27.7% | 11544.95 ± 45.0% | not timed | not timed | 26444.19 ± 6.8% | | 0.96 | 0.82 | 2.20 |
| wild/url/search | 234965 | 534.23 ± 2.0% | not timed | not timed | 84.56 ± 6.8% | 3.47 ± 3.8% | not timed | not timed | 544.00 ± 3.5% | | 0.98 | 6.32 | 153.74 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.04 ± 2.4% | not timed | not timed | 0.01 ± 28.1% | 0.01 ± 21.4% | not timed | not timed | 0.04 ± 13.9% | | 1.01 | 3.01 | 4.86 |
| dictionary/compile/english-15 | 1 | 0.44 ± 10.1% | not timed | not timed | 0.10 ± 2.3% | 0.14 ± 18.6% | not timed | not timed | 0.44 ± 6.7% | | 0.99 | 4.24 | 3.21 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.35 ± 10.1% | not timed | not timed | 0.03 ± 7.1% | 46.90 ± 18.5% | not timed | not timed | 0.36 ± 4.6% | | 0.99 | 11.29 | 0.0075 |
| reported/i1095-word-repetition/ascii-compile | 1 | 56.12 ± 2.8% | not timed | not timed | 18.90 ± 4.2% | 80.74 ± 8.7% | not timed | not timed | 57.14 ± 6.1% | | 0.98 | 2.97 | 0.70 |
| reported/i787-keywords/compile | 1 | 50.46 ± 11.4% | not timed | not timed | 3.12 ± 0.9% | 24.40 ± 5.3% | not timed | not timed | 51.04 ± 6.1% | | 0.99 | 16.18 | 2.07 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 622.11 ± 10.5% | not timed | not timed | 187.75 ± 44.0% | 788.85 ± 5.5% | not timed | not timed | 671.33 ± 12.3% | | 0.93 | 3.31 | 0.79 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 73.35 ± 8.0% | not timed | not timed | 7.03 ± 51.4% | 63.17 ± 38.1% | not timed | not timed | 71.69 ± 13.5% | | 1.02 | 10.43 | 1.16 |
| unicode/compile/one-letter | 53 | 10.02 ± 15.6% | not timed | not timed | 7.71 ± 2.9% | 84.51 ± 5.7% | not timed | not timed | 10.18 ± 11.9% | | 0.98 | 1.30 | 0.12 |
| unicode/compile/fifty-letters | 1 | 1.60 ± 9.6% | not timed | not timed | 0.16 ± 2.5% | 76.06 ± 15.2% | not timed | not timed | 1.65 ± 2.4% | | 0.97 | 9.75 | 0.0211 |
| unicode/compile/fifty-letters-ascii | 1 | 312.90 ± 15.9% | not timed | not timed | 82.45 ± 4.4% | 261.80 ± 15.5% | not timed | not timed | 313.20 ± 7.4% | | 1.00 | 3.79 | 1.20 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 650.81 ± 14.1% | not timed | not timed | 60.83 ± 2.0% | 898.16 ± 21.5% | not timed | not timed | 667.14 ± 9.0% | | 0.98 | 10.70 | 0.72 |
| unicode/compile/match-every-line-ascii | 4 | 1125.02 ± 16.4% | not timed | not timed | 214.38 ± 3.4% | 907.69 ± 10.1% | not timed | not timed | 1139.39 ± 17.0% | | 0.99 | 5.25 | 1.24 |
| unicode/compile/negated-class-matches-codepoint | 1 | 551.45 ± 8.4% | not timed | not timed | 65.60 ± 10.4% | 1743.90 ± 3.2% | not timed | not timed | 575.96 ± 15.0% | | 0.96 | 8.41 | 0.32 |
| wild/bibleref/compile | 3 | 9.04 ± 5.4% | not timed | not timed | 3.13 ± 4.2% | 41.28 ± 13.5% | not timed | not timed | 9.14 ± 5.1% | | 0.99 | 2.89 | 0.22 |
| wild/url/compile | 1 | 0.85 ± 40.6% | not timed | not timed | 0.22 ± 4.7% | 0.58 ± 25.4% | not timed | not timed | 0.90 ± 4.1% | | 0.95 | 3.79 | 1.47 |

