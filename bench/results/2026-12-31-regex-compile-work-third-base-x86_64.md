# bench-regex

| Field | Value |
|---|---|
| Commit | 2d4888da |
| Version | v0.14.0+40 |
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
| literal: a word | 217 | 60506.61 ± 4.1% | 13987.02 ± 3.4% | 48.98 ± 3.9% | 47435.28 ± 4.1% | 14116.48 ± 5.8% | 14.68 ± 3.0% | 140.03 ± 2.8% | 60779.34 ± 3.8% | 4.33 | 1.00 | 1.28 | 4.29 |
| literal: a word that is not there | 0 | 78504.13 ± 2.1% | 13755.26 ± 2.3% | 49.82 ± 1.0% | 59865.45 ± 6.1% | 52084.85 ± 1.0% | 14.42 ± 1.4% | 131.22 ± 3.0% | 78167.70 ± 2.0% | 5.71 | 1.00 | 1.31 | 1.51 |
| literal: one of four words | 661 | 18337.60 ± 5.5% | 2005.19 ± 2.9% | 27.20 ± 4.0% | 13387.79 ± 1.4% | 35.29 ± 4.6% | 4.73 ± 3.7% | 10.61 ± 16.9% | 18433.97 ± 3.3% | 9.15 | 0.99 | 1.37 | 519.67 |
| literal: a word in any case | 217 | 55842.61 ± 4.5% | 2224.98 ± 1.9% | 36.36 ± 0.8% | 13313.89 ± 1.6% | 67.09 ± 1.0% | refused | differs | 55726.27 ± 2.3% | 25.10 | 1.00 | 4.19 | 832.29 |
| literal: an href attribute | 33 | 49079.38 ± 1.9% | 675.30 ± 1.8% | 43.03 ± 2.4% | 41980.71 ± 3.0% | 3225.35 ± 5.3% | 10.31 ± 1.6% | 117.44 ± 2.3% | 48259.69 ± 4.2% | 72.68 | 1.02 | 1.17 | 15.22 |
| literal: a word, second text | 123 | 62971.03 ± 4.2% | 7376.36 ± 2.5% | 48.23 ± 4.2% | 45228.95 ± 5.6% | 13374.86 ± 3.7% | 20.08 ± 1.9% | 115.03 ± 2.4% | 63277.45 ± 1.7% | 8.54 | 1.00 | 1.39 | 4.71 |
| class: two capitalized words | 1331 | 1209.12 ± 0.8% | 663.27 ± 1.9% | 46.36 ± 3.5% | 631.51 ± 2.3% | 56.45 ± 2.7% | 12.77 ± 1.9% | 94.64 ± 0.6% | 1203.95 ± 3.7% | 1.82 | 1.00 | 1.91 | 21.42 |
| class: a word that ends in ing | 3399 | 638.58 ± 3.0% | 646.06 ± 3.3% | 31.67 ± 4.2% | 593.58 ± 1.5% | 41.22 ± 13.0% | 7.30 ± 2.3% | 25.85 ± 5.6% | 646.77 ± 1.1% | 0.99 | 0.99 | 1.08 | 15.49 |
| class: a word in capitals | 2332 | 1765.00 ± 4.5% | 672.12 ± 2.9% | 45.41 ± 4.9% | 616.57 ± 3.2% | 60.93 ± 9.8% | 15.23 ± 2.1% | 123.19 ± 4.1% | 1768.28 ± 3.6% | 2.63 | 1.00 | 2.86 | 28.97 |
| class: a number | 8288 | 3776.73 ± 4.6% | 916.56 ± 4.0% | 46.49 ± 1.6% | 2086.20 ± 2.7% | 54.08 ± 19.6% | 0.41 ± 1.3% | 85.02 ± 4.6% | 3784.86 ± 2.8% | 4.12 | 1.00 | 1.81 | 69.84 |
| class: two capitalized words, second text | 5359 | 568.21 ± 1.6% | 572.35 ± 2.0% | 40.83 ± 3.0% | 525.63 ± 1.3% | 46.09 ± 12.0% | 16.37 ± 1.4% | 86.11 ± 1.7% | 566.38 ± 2.3% | 0.99 | 1.00 | 1.08 | 12.33 |
| other: a word between two words | 6104 | 1036.35 ± 3.3% | 668.32 ± 3.8% | 40.32 ± 4.5% | 890.34 ± 3.5% | 159.50 ± 30.5% | 9.46 ± 1.1% | 99.68 ± 5.1% | 1047.02 ± 11.7% | 1.55 | 0.99 | 1.16 | 6.50 |
| other: a number before a unit, second text | 1481 | 11670.54 ± 4.1% | 1431.25 ± 2.8% | 45.40 ± 9.4% | 10045.26 ± 2.6% | 55.75 ± 2.5% | 17.14 ± 2.2% | 95.58 ± 4.3% | 11774.04 ± 1.8% | 8.15 | 0.99 | 1.16 | 209.35 |
| other: a heading's start tag | 110 | 27197.29 ± 1.8% | 815.80 ± 2.7% | 46.50 ± 3.9% | 3020.92 ± 5.0% | 2315.85 ± 11.8% | 12.59 ± 3.9% | 139.20 ± 1.8% | 27052.86 ± 2.9% | 33.34 | 1.01 | 9.00 | 11.74 |
| other: a whole word | 217 | 36343.59 ± 0.9% | 659.26 ± 1.4% | 46.18 ± 3.9% | 33686.37 ± 4.0% | 68.18 ± 3.9% | 12.51 ± 3.3% | 75.08 ± 3.9% | 36278.47 ± 2.1% | 55.13 | 1.00 | 1.08 | 533.04 |
| other: a line's first word, second text | 3716 | 3781.48 ± 3.0% | 662.79 ± 1.8% | 50.46 ± 4.0% | 3014.70 ± 1.3% | 91.33 ± 4.6% | refused | refused | 3780.67 ± 1.7% | 5.71 | 1.00 | 1.25 | 41.40 |
| other: fourteen octets before an x | 87 | 43200.45 ± 2.9% | 320.37 ± 6.2% | 12.11 ± 2.1% | 4432.58 ± 3.6% | 13.27 ± 3.6% | differs | 22.85 ± 4.7% | 43346.25 ± 3.5% | 134.85 | 1.00 | 9.75 | 3256.30 |
| other: a Greek word | 21815 | 668.44 ± 3.9% | 505.25 ± 3.2% | 60.22 ± 7.5% | 343.06 ± 2.9% | 73.91 ± 3.7% | differs | refused | 652.06 ± 3.1% | 1.32 | 1.03 | 1.95 | 9.04 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 35.45 ± 1.3% | 35.13 ± 10.3% | 1.54 ± 5.3% | 22.51 ± 2.4% | 3.39 ± 2.5% | differs | 5.12 ± 17.4% | 35.35 ± 5.4% | 1.01 | 1.00 | 1.57 | 10.46 |
| a UUID | 32895 | 31.53 ± 1.3% | 32.26 ± 1.8% | 1.15 ± 10.0% | 16.79 ± 1.6% | 3.34 ± 3.4% | 0.68 ± 3.8% | 4.15 ± 8.0% | 31.71 ± 1.5% | 0.98 | 0.99 | 1.88 | 9.43 |
| an IPv4 address | 33176 | 44.23 ± 1.4% | 44.42 ± 2.3% | 3.27 ± 4.7% | 32.63 ± 4.2% | 8.36 ± 2.6% | differs | 5.45 ± 2.5% | 43.99 ± 3.1% | 1.00 | 1.01 | 1.36 | 5.29 |
| a date and time | 32954 | 44.12 ± 4.6% | 44.01 ± 2.2% | 2.45 ± 8.9% | 24.36 ± 1.4% | 9.95 ± 7.1% | 1.21 ± 5.0% | 9.98 ± 5.2% | 43.72 ± 3.7% | 1.00 | 1.01 | 1.81 | 4.43 |
| a field path | 32606 | 37.51 ± 2.5% | 37.82 ± 4.7% | 1.72 ± 4.1% | 25.39 ± 3.3% | 4.31 ± 3.5% | differs | 3.73 ± 2.6% | 38.21 ± 5.4% | 0.99 | 0.98 | 1.48 | 8.70 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 14.64 ± 1.1% | 14.76 ± 3.3% | 13.61 ± 10.2% | 16.28 ± 6.8% | 6.84 ± 7.6% | 1.03 ± 1.9% | none | 14.41 ± 1.1% | 0.99 | 1.02 | 0.90 | 2.14 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 369.99 ± 3.7% | 371.59 ± 3.9% | 431.15 ± 1.8% | 127.90 ± 1.7% | 279.75 ± 8.4% | 847.55 ± 2.0% | 5326.41 ± 14.1% | 368.80 ± 3.6% | 1.00 | 1.00 | 2.89 | 1.32 |
| a UUID | 62 | 254.43 ± 3.4% | 255.37 ± 2.3% | 282.01 ± 2.6% | 68.42 ± 1.6% | 142.40 ± 14.6% | 293.89 ± 2.2% | 6491.49 ± 5.7% | 256.39 ± 2.9% | 1.00 | 0.99 | 3.72 | 1.79 |
| an IPv4 address | 29 | 644.15 ± 1.8% | 644.80 ± 3.1% | 848.53 ± 2.2% | 112.03 ± 1.5% | 185.05 ± 5.1% | 541.78 ± 1.7% | 11943.08 ± 1.4% | 647.69 ± 1.3% | 1.00 | 0.99 | 5.75 | 3.48 |
| a date and time | 56 | 462.48 ± 4.2% | 457.27 ± 2.8% | 545.67 ± 3.3% | 106.43 ± 1.8% | 194.62 ± 7.6% | 549.15 ± 4.7% | 7624.88 ± 3.6% | 463.75 ± 3.1% | 1.01 | 1.00 | 4.35 | 2.38 |
| a field path | 39 | 402.62 ± 0.9% | 400.53 ± 2.1% | 467.43 ± 1.7% | 117.80 ± 4.1% | 274.02 ± 9.9% | 887.19 ± 3.5% | 6991.90 ± 3.3% | 398.35 ± 2.1% | 1.01 | 1.01 | 3.42 | 1.47 |
| literal: a word | 7 | 1023.19 ± 4.1% | 1097.76 ± 2.8% | 1781.49 ± 1.5% | 778.96 ± 4.2% | 905.13 ± 5.0% | 1742.59 ± 6.8% | 43975.40 ± 4.4% | 1017.57 ± 4.4% | 0.93 | 1.01 | 1.31 | 1.13 |
| literal: a word that is not there | 8 | 969.18 ± 1.6% | 1051.54 ± 2.2% | 1630.18 ± 3.3% | 739.62 ± 4.4% | 863.54 ± 4.3% | 1622.18 ± 5.7% | 42910.52 ± 1.6% | 983.03 ± 4.4% | 0.92 | 0.99 | 1.31 | 1.12 |
| literal: one of four words | 26 | 375.41 ± 5.2% | 586.00 ± 1.4% | 743.72 ± 1.9% | 61.79 ± 2.6% | 341.47 ± 11.8% | 637.20 ± 1.9% | 22214.76 ± 5.1% | 379.13 ± 1.6% | 0.64 | 0.99 | 6.08 | 1.10 |
| literal: a word in any case | 11 | 707.71 ± 3.4% | 742.55 ± 2.0% | 1004.06 ± 3.7% | 21.42 ± 2.2% | 947.20 ± 4.2% | refused | 33956.85 ± 0.7% | 710.00 ± 2.0% | 0.95 | 1.00 | 33.03 | 0.75 |
| literal: an href attribute | 12 | 523.98 ± 8.3% | 546.78 ± 4.4% | 691.72 ± 4.0% | 57.12 ± 6.0% | 632.21 ± 26.6% | 1421.36 ± 5.2% | 31585.24 ± 5.8% | 531.72 ± 2.3% | 0.96 | 0.99 | 9.17 | 0.83 |
| literal: a word, second text | 10 | 901.90 ± 5.1% | 985.22 ± 8.1% | 1489.89 ± 6.7% | 658.94 ± 2.3% | 753.35 ± 14.1% | 1421.14 ± 3.6% | 41601.13 ± 2.1% | 900.06 ± 3.6% | 0.92 | 1.00 | 1.37 | 1.20 |
| class: two capitalized words | 23 | 722.05 ± 1.0% | 763.58 ± 1.2% | 1030.51 ± 1.9% | 145.24 ± 2.0% | 686.91 ± 7.1% | 1363.33 ± 2.3% | 8974.05 ± 15.7% | 718.88 ± 4.2% | 0.95 | 1.00 | 4.97 | 1.05 |
| class: a word that ends in ing | 9 | 906.35 ± 3.0% | 1011.78 ± 4.9% | 1580.53 ± 3.2% | 185.34 ± 3.0% | 948.25 ± 7.7% | 1968.33 ± 4.8% | 22691.02 ± 4.5% | 892.60 ± 2.7% | 0.90 | 1.02 | 4.89 | 0.96 |
| class: a word in capitals | 16 | 823.51 ± 2.1% | 878.29 ± 1.7% | 1301.67 ± 3.7% | 188.73 ± 1.3% | 1018.16 ± 3.6% | 1906.30 ± 2.8% | 11516.58 ± 3.7% | 825.92 ± 1.9% | 0.94 | 1.00 | 4.36 | 0.81 |
| class: a number | 6 | 1056.64 ± 1.3% | 1148.25 ± 4.7% | 1913.54 ± 3.8% | 53.58 ± 1.2% | 1772.67 ± 15.7% | 3541.30 ± 2.9% | 33747.27 ± 1.9% | 1051.96 ± 1.7% | 0.92 | 1.00 | 19.72 | 0.60 |
| class: two capitalized words, second text | 23 | 718.14 ± 3.0% | 751.65 ± 2.8% | 1016.29 ± 0.8% | 143.72 ± 1.5% | 681.79 ± 5.3% | 1364.36 ± 1.4% | 8950.76 ± 0.4% | 715.23 ± 1.8% | 0.96 | 1.00 | 5.00 | 1.05 |
| other: a word between two words | 13 | 862.18 ± 4.2% | 900.17 ± 4.5% | 1324.90 ± 5.0% | 192.98 ± 2.6% | 639.45 ± 11.6% | 1447.78 ± 2.4% | 21398.03 ± 1.7% | 871.74 ± 4.1% | 0.96 | 0.99 | 4.47 | 1.35 |
| other: a number before a unit, second text | 15 | 661.01 ± 4.4% | 766.31 ± 3.1% | 1059.41 ± 3.6% | 51.73 ± 3.7% | 819.36 ± 3.0% | 1689.64 ± 5.1% | 23227.87 ± 4.2% | 672.45 ± 2.0% | 0.86 | 0.98 | 12.78 | 0.81 |
| other: a heading's start tag | 13 | 545.78 ± 2.0% | 554.20 ± 3.0% | 703.05 ± 0.9% | 54.46 ± 2.2% | 825.78 ± 4.8% | 1593.91 ± 6.1% | 27150.21 ± 2.7% | 544.59 ± 3.5% | 0.98 | 1.00 | 10.02 | 0.66 |
| other: a whole word | 11 | 914.92 ± 1.8% | 977.24 ± 3.0% | 1460.96 ± 2.3% | 172.65 ± 12.9% | 766.27 ± 16.4% | 1501.21 ± 4.1% | 39752.38 ± 2.3% | 916.38 ± 3.0% | 0.94 | 1.00 | 5.30 | 1.19 |
| other: a line's first word, second text | 17 | 823.01 ± 1.9% | 919.16 ± 1.7% | 1360.92 ± 4.7% | 186.93 ± 2.5% | 909.69 ± 6.1% | refused | refused | 830.53 ± 33.8% | 0.90 | 0.99 | 4.40 | 0.90 |
| other: fourteen octets before an x | 16 | 156.55 ± 3.1% | 224.44 ± 7.3% | 254.07 ± 2.7% | 20.61 ± 3.8% | 588.76 ± 1.2% | 704.99 ± 1.6% | 19090.52 ± 2.0% | 156.25 ± 2.7% | 0.70 | 1.00 | 7.60 | 0.27 |
| other: a Greek word | 8 | 762.17 ± 3.4% | 979.01 ± 2.1% | 1561.14 ± 4.3% | 68.61 ± 1.8% | 1773.94 ± 4.2% | 3419.84 ± 2.2% | refused | 740.58 ± 3.5% | 0.78 | 1.03 | 11.11 | 0.43 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 61525.44 ± 14.6% | not timed | not timed | 39415.51 ± 29.0% | 3230.30 ± 20.0% | not timed | not timed | 62996.36 ± 6.3% | | 0.98 | 1.56 | 19.05 |
| 01-literal/sherlock-casei-en | 522 | 59526.39 ± 16.9% | not timed | not timed | 10584.88 ± 1.1% | 47.81 ± 1.1% | not timed | not timed | 59615.52 ± 1.7% | | 1.00 | 5.62 | 1245.18 |
| 01-literal/sherlock-ru | 724 | 60894.07 ± 9.2% | not timed | not timed | 39417.42 ± 19.4% | 2209.88 ± 35.9% | not timed | not timed | 60985.44 ± 1.9% | | 1.00 | 1.54 | 27.56 |
| 01-literal/sherlock-casei-ru | 746 | 13625.28 ± 2.1% | not timed | not timed | 8452.45 ± 8.6% | 52.73 ± 2.3% | not timed | not timed | 13779.54 ± 1.5% | | 0.99 | 1.61 | 258.39 |
| 01-literal/sherlock-zh | 30 | 73714.37 ± 2.6% | not timed | not timed | 55308.34 ± 3.2% | 1963.27 ± 2.6% | not timed | not timed | 73231.53 ± 12.4% | | 1.01 | 1.33 | 37.55 |
| 02-literal-alternate/sherlock-en | 714 | 15819.76 ± 3.5% | not timed | not timed | 12495.76 ± 1.9% | 26.94 ± 10.7% | not timed | not timed | 16042.56 ± 5.0% | | 0.99 | 1.27 | 587.32 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2824.78 ± 8.7% | not timed | not timed | 2725.54 ± 3.8% | 16.35 ± 4.9% | not timed | not timed | 2879.38 ± 6.0% | | 0.98 | 1.04 | 172.74 |
| 02-literal-alternate/sherlock-ru | 899 | 11614.15 ± 2.7% | not timed | not timed | 6752.85 ± 3.3% | 34.53 ± 2.1% | not timed | not timed | 11569.99 ± 2.8% | | 1.00 | 1.72 | 336.33 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2520.35 ± 3.4% | not timed | not timed | 1320.09 ± 2.8% | 14.73 ± 4.4% | not timed | not timed | 2532.11 ± 2.4% | | 1.00 | 1.91 | 171.07 |
| 02-literal-alternate/sherlock-zh | 207 | 21855.05 ± 3.3% | not timed | not timed | 14591.08 ± 1.1% | 47.90 ± 1.9% | not timed | not timed | 22108.58 ± 3.3% | | 0.99 | 1.50 | 456.24 |
| 03-date/ascii | 111817 | 165.83 ± 3.0% | not timed | not timed | 113.88 ± 3.4% | 0.29 ± 5.9% | not timed | not timed | 166.45 ± 0.6% | | 1.00 | 1.46 | 573.51 |
| 04-ruff-noqa/real | 84 | 638.30 ± 13.5% | not timed | not timed | 653.30 ± 7.0% | 28.42 ± 2.3% | not timed | not timed | 644.20 ± 2.4% | | 0.99 | 0.98 | 22.46 |
| 04-ruff-noqa/tweaked | 44 | 1133.90 ± 2.0% | not timed | not timed | 648.31 ± 1.4% | 447.09 ± 10.3% | not timed | not timed | 1134.41 ± 5.0% | | 1.00 | 1.75 | 2.54 |
| 05-lexer-veryl/single | 124800 | 6.35 ± 22.4% | not timed | not timed | 7.46 ± 2.0% | 0.32 ± 7.6% | not timed | not timed | 6.23 ± 9.5% | | 1.02 | 0.85 | 19.58 |
| 06-cloud-flare-redos/original | 107 | 545.94 ± 16.9% | not timed | not timed | 264.14 ± 1.6% | 36.00 ± 3.1% | not timed | not timed | 548.60 ± 2.3% | | 1.00 | 2.07 | 15.17 |
| 06-cloud-flare-redos/simplified-short | 102 | 536.66 ± 21.8% | not timed | not timed | 278.65 ± 2.1% | 37.39 ± 5.8% | not timed | not timed | 542.76 ± 4.0% | | 0.99 | 1.93 | 14.35 |
| 06-cloud-flare-redos/simplified-long | 10000 | 647.81 ± 1.7% | not timed | not timed | 302.44 ± 1.7% | 42.65 ± 1.5% | not timed | not timed | 648.02 ± 1.2% | | 1.00 | 2.14 | 15.19 |
| 07-unicode-character-data/parse-line | 558784 | 312.57 ± 3.9% | not timed | not timed | 250.46 ± 1.6% | 58.84 ± 12.1% | not timed | not timed | 315.41 ± 4.3% | | 0.99 | 1.25 | 5.31 |
| 08-words/all-english | 56691 | 155.34 ± 2.6% | not timed | not timed | 101.80 ± 2.1% | 18.77 ± 17.1% | not timed | not timed | 151.57 ± 4.2% | | 1.02 | 1.53 | 8.28 |
| 08-words/long-english | 839 | 678.95 ± 2.9% | not timed | not timed | 650.77 ± 1.3% | 45.12 ± 20.6% | not timed | not timed | 676.17 ± 7.8% | | 1.00 | 1.04 | 15.05 |
| 09-aws-keys/full | 0 | 1236.05 ± 1.7% | not timed | not timed | 674.70 ± 3.6% | 89.75 ± 4.4% | not timed | not timed | 1244.92 ± 2.8% | | 0.99 | 1.83 | 13.77 |
| 09-aws-keys/quick | 0 | 801.80 ± 1.0% | not timed | not timed | 1164.86 ± 2.9% | 512.50 ± 11.6% | not timed | not timed | 800.81 ± 3.3% | | 1.00 | 0.69 | 1.56 |
| 10-bounded-repeat/letters-en | 1833 | 784.13 ± 2.8% | not timed | not timed | 694.12 ± 1.3% | 28.03 ± 2.7% | not timed | not timed | 778.96 ± 2.9% | | 1.01 | 1.13 | 27.98 |
| 10-bounded-repeat/letters-ru | 3475 | 662.19 ± 2.5% | not timed | not timed | 599.62 ± 1.7% | 32.27 ± 18.3% | not timed | not timed | 667.91 ± 2.0% | | 0.99 | 1.10 | 20.52 |
| 10-bounded-repeat/context | 53 | 129.22 ± 3.5% | not timed | not timed | 84.38 ± 1.1% | 27.26 ± 3.1% | not timed | not timed | 127.45 ± 4.4% | | 1.01 | 1.53 | 4.74 |
| 10-bounded-repeat/capitals | 11 | 698.34 ± 10.0% | not timed | not timed | 661.95 ± 1.7% | 48.25 ± 1.6% | not timed | not timed | 699.77 ± 9.1% | | 1.00 | 1.05 | 14.47 |
| 11-unstructured-to-json/extract | 600 | 104.16 ± 3.1% | not timed | not timed | 99.09 ± 3.0% | 70.41 ± 1.4% | not timed | not timed | 102.31 ± 4.3% | | 1.02 | 1.05 | 1.48 |
| 12-dictionary/single | 1 | 600.57 ± 3.0% | not timed | not timed | 577.51 ± 0.9% | 0.60 ± 2.4% | not timed | not timed | 602.64 ± 2.2% | | 1.00 | 1.04 | 1004.19 |
| 14-quadratic/1x | 100 | 37.87 ± 3.6% | not timed | not timed | 15.52 ± 1.5% | 1.30 ± 3.6% | not timed | not timed | 37.83 ± 4.3% | | 1.00 | 2.44 | 29.14 |
| 14-quadratic/2x | 200 | 33.89 ± 3.8% | not timed | not timed | 7.18 ± 3.2% | 0.71 ± 1.7% | not timed | not timed | 33.96 ± 2.8% | | 1.00 | 4.72 | 47.72 |
| 14-quadratic/10x | 1000 | 20.08 ± 2.0% | not timed | not timed | 1.37 ± 1.5% | 0.16 ± 1.3% | not timed | not timed | 20.32 ± 2.1% | | 0.99 | 14.61 | 124.49 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.62 ± 5.3% | not timed | not timed | 0.50 ± 9.9% | 0.76 ± 5.3% | not timed | not timed | 1.60 ± 3.1% | | 1.01 | 3.26 | 2.14 |
| 04-ruff-noqa/compile-real | 1 | 182.03 ± 1.6% | not timed | not timed | 19.76 ± 2.1% | 193.60 ± 5.5% | not timed | not timed | 181.23 ± 1.3% | | 1.00 | 9.21 | 0.94 |
| 05-lexer-veryl/compile-single | 1 | 20.31 ± 2.7% | not timed | not timed | 3.65 ± 1.9% | 9.58 ± 5.7% | not timed | not timed | 20.37 ± 2.0% | | 1.00 | 5.56 | 2.12 |
| 07-unicode-character-data/compile | 1 | 172.25 ± 0.6% | not timed | not timed | 37.72 ± 1.1% | 49.46 ± 8.1% | not timed | not timed | 170.75 ± 1.8% | | 1.01 | 4.57 | 3.48 |
| 09-aws-keys/compile-full | 1 | 69.82 ± 2.7% | not timed | not timed | 11.52 ± 2.7% | 30.55 ± 10.7% | not timed | not timed | 69.83 ± 1.3% | | 1.00 | 6.06 | 2.29 |
| 09-aws-keys/compile-quick | 1 | 272.73 ± 2.4% | not timed | not timed | 71.59 ± 2.2% | 178.35 ± 11.2% | not timed | not timed | 271.52 ± 4.5% | | 1.00 | 3.81 | 1.53 |
| 10-bounded-repeat/compile-context | 1 | 79.18 ± 3.7% | not timed | not timed | 16.10 ± 2.0% | 22.08 ± 4.8% | not timed | not timed | 80.11 ± 2.2% | | 0.99 | 4.92 | 3.59 |
| 10-bounded-repeat/compile-capitals | 1 | 117.63 ± 8.1% | not timed | not timed | 11.88 ± 1.5% | 31.04 ± 8.1% | not timed | not timed | 119.00 ± 3.3% | | 0.99 | 9.90 | 3.79 |
| 11-unstructured-to-json/compile | 1 | 274.52 ± 3.9% | not timed | not timed | 59.86 ± 3.3% | 94.42 ± 9.4% | not timed | not timed | 271.68 ± 9.2% | | 1.01 | 4.59 | 2.91 |
| 12-dictionary/compile-single | 1 | 0.41 ± 2.6% | not timed | not timed | 0.08 ± 5.5% | 0.12 ± 5.0% | not timed | not timed | 0.42 ± 1.8% | | 0.98 | 5.12 | 3.54 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.76 ± 30.2% | not timed | not timed | 9.36 ± 2.6% | 0.85 ± 23.1% | not timed | not timed | 10.09 ± 6.9% | | 0.97 | 1.04 | 11.43 |
| dictionary/search/english-10 | 690 | 445.16 ± 9.8% | not timed | not timed | 209.21 ± 3.2% | 0.01 ± 1.0% | not timed | not timed | 450.97 ± 7.7% | | 0.99 | 2.13 | 47230.89 |
| dictionary/search/english-15 | 15 | 590.33 ± 3.1% | not timed | not timed | 574.17 ± 1.9% | 0.54 ± 6.3% | not timed | not timed | 594.32 ± 2.7% | | 0.99 | 1.03 | 1083.25 |
| folly/awyer-inn-busted | 1 | 33780.95 ± 1.3% | not timed | not timed | 152.89 ± 1.2% | 66.11 ± 3.6% | not timed | not timed | 33478.12 ± 1.9% | | 1.01 | 220.95 | 511.00 |
| folly/literal-never-match-rare | 0 | 78422.10 ± 0.8% | not timed | not timed | 61666.75 ± 2.8% | 82412.37 ± 1.9% | not timed | not timed | 77826.96 ± 2.4% | | 1.01 | 1.27 | 0.95 |
| folly/literal-never-match-frequent | 0 | 65661.20 ± 4.3% | not timed | not timed | 60346.04 ± 3.3% | 2787.80 ± 2.3% | not timed | not timed | 66375.56 ± 2.2% | | 0.99 | 1.09 | 23.55 |
| folly/literal-never-match-tricksy | 1 | 37707.93 ± 2.9% | not timed | not timed | 7961.46 ± 2.5% | 3492.60 ± 2.7% | not timed | not timed | 37792.79 ± 3.5% | | 1.00 | 4.74 | 10.80 |
| grep/every-line | 239963 | 1634.38 ± 3.8% | not timed | not timed | 1177.72 ± 4.8% | 437.62 ± 18.1% | not timed | not timed | 1644.27 ± 2.2% | | 0.99 | 1.39 | 3.73 |
| grep/long-words-ascii | 5073 | 666.02 ± 2.2% | not timed | not timed | 561.76 ± 1.4% | 60.26 ± 16.5% | not timed | not timed | 663.00 ± 1.3% | | 1.00 | 1.19 | 11.05 |
| imported/leipzig/twain | 811 | 62078.73 ± 3.6% | not timed | not timed | 51209.37 ± 7.8% | 13545.11 ± 13.9% | not timed | not timed | 62608.26 ± 10.8% | | 0.99 | 1.21 | 4.58 |
| imported/leipzig/twain-insensitive | 965 | 19888.67 ± 2.3% | not timed | not timed | 15537.59 ± 2.7% | 58.35 ± 6.9% | not timed | not timed | 19815.63 ± 1.5% | | 1.00 | 1.28 | 340.83 |
| imported/leipzig/shing | 1540 | 34920.19 ± 2.9% | not timed | not timed | 24723.93 ± 2.3% | 47.47 ± 5.8% | not timed | not timed | 36131.09 ± 9.4% | | 0.97 | 1.41 | 735.65 |
| imported/leipzig/huck-saw | 262 | 30521.64 ± 3.0% | not timed | not timed | 21536.05 ± 2.2% | 48.05 ± 4.9% | not timed | not timed | 30208.11 ± 2.4% | | 1.01 | 1.42 | 635.22 |
| imported/leipzig/word-ending-nn | 262 | 662.12 ± 1.9% | not timed | not timed | 665.04 ± 2.1% | 36.94 ± 2.9% | not timed | not timed | 663.48 ± 1.9% | | 1.00 | 1.00 | 17.93 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 12937.76 ± 3.5% | not timed | not timed | 4785.43 ± 2.8% | 13.99 ± 3.8% | not timed | not timed | 13004.09 ± 3.8% | | 0.99 | 2.70 | 924.97 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 24117.56 ± 16.5% | not timed | not timed | 19716.50 ± 8.9% | 27.29 ± 2.3% | not timed | not timed | 24544.66 ± 5.6% | | 0.98 | 1.22 | 883.74 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 6042.23 ± 2.3% | not timed | not timed | 1044.13 ± 2.3% | 16.59 ± 3.7% | not timed | not timed | 6127.82 ± 3.1% | | 0.99 | 5.79 | 364.25 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 20985.97 ± 7.4% | not timed | not timed | 661.82 ± 4.8% | 17.35 ± 4.2% | not timed | not timed | 21138.80 ± 2.9% | | 0.99 | 31.71 | 1209.83 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 20123.84 ± 6.6% | not timed | not timed | 671.54 ± 3.4% | 15.14 ± 2.4% | not timed | not timed | 19770.92 ± 4.8% | | 1.02 | 29.97 | 1329.54 |
| imported/leipzig/tom-river | 2 | 15228.80 ± 2.4% | not timed | not timed | 15857.72 ± 3.3% | 48.65 ± 0.5% | not timed | not timed | 15227.13 ± 1.0% | | 1.00 | 0.96 | 313.01 |
| imported/leipzig/ing | 78424 | 654.38 ± 2.5% | not timed | not timed | 622.79 ± 2.8% | 39.37 ± 8.4% | not timed | not timed | 643.69 ± 2.5% | | 1.02 | 1.05 | 16.62 |
| imported/leipzig/ing-whitespace | 55248 | 2172.31 ± 4.3% | not timed | not timed | 2578.25 ± 3.8% | 29.70 ± 3.7% | not timed | not timed | 2198.16 ± 2.8% | | 0.99 | 0.84 | 73.15 |
| imported/leipzig/awyer-inn | 209 | 11790.26 ± 1.2% | not timed | not timed | 15789.61 ± 3.8% | 31.84 ± 3.4% | not timed | not timed | 11796.16 ± 2.6% | | 1.00 | 0.75 | 370.30 |
| imported/leipzig/quotes-bounded | 8886 | 2599.42 ± 2.7% | not timed | not timed | 3587.22 ± 6.9% | 53.94 ± 4.3% | not timed | not timed | 2595.43 ± 28.3% | | 1.00 | 0.72 | 48.19 |
| imported/leipzig/non-ascii-alternate | 2 | 52782.21 ± 11.9% | not timed | not timed | 22264.33 ± 6.6% | 77.20 ± 6.1% | not timed | not timed | 53413.25 ± 6.1% | | 0.99 | 2.37 | 683.69 |
| imported/leipzig/math-symbols | 69 | 3904.78 ± 10.7% | not timed | not timed | 671.42 ± 3.0% | 51.35 ± 7.3% | not timed | not timed | 3941.21 ± 1.9% | | 0.99 | 5.82 | 76.04 |
| imported/leipzig/bounded-strings-ending-z | 0 | 669.41 ± 2.4% | not timed | not timed | 673.14 ± 1.8% | 34.75 ± 4.3% | not timed | not timed | 670.83 ± 2.4% | | 1.00 | 0.99 | 19.26 |
| imported/lh3lh3-reb/uri | 17549 | 1209.88 ± 2.1% | not timed | not timed | 1413.52 ± 3.4% | 38.21 ± 4.3% | not timed | not timed | 1202.57 ± 8.5% | | 1.01 | 0.86 | 31.66 |
| imported/lh3lh3-reb/email | 15057 | 1847.58 ± 3.8% | not timed | not timed | 1378.54 ± 0.9% | 39.83 ± 4.9% | not timed | not timed | 1813.18 ± 2.8% | | 1.02 | 1.34 | 46.39 |
| imported/lh3lh3-reb/date | 668 | 1424.42 ± 2.0% | not timed | not timed | 1204.55 ± 2.6% | 65.71 ± 7.1% | not timed | not timed | 1415.61 ± 2.4% | | 1.01 | 1.18 | 21.68 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 848.51 ± 11.5% | not timed | not timed | 496.88 ± 1.3% | 20.35 ± 5.2% | not timed | not timed | 825.00 ± 6.8% | | 1.03 | 1.71 | 41.69 |
| imported/mariomka/email | 92 | 45127.22 ± 7.9% | not timed | not timed | 66731.84 ± 2.6% | 46.11 ± 2.3% | not timed | not timed | 45241.04 ± 3.3% | | 1.00 | 0.68 | 978.75 |
| imported/mariomka/uri | 5301 | 7567.10 ± 2.5% | not timed | not timed | 8455.99 ± 2.4% | 45.74 ± 2.9% | not timed | not timed | 7714.52 ± 2.7% | | 0.98 | 0.89 | 165.42 |
| imported/mariomka/ip | 5 | 2710.90 ± 2.5% | not timed | not timed | 2600.65 ± 1.7% | 29.58 ± 12.4% | not timed | not timed | 2701.04 ± 3.3% | | 1.00 | 1.04 | 91.63 |
| imported/rsc/no-exponential | 0 | 970.59 ± 15.3% | not timed | not timed | 564.90 ± 6.9% | 31.31 ± 19.1% | not timed | not timed | 981.11 ± 2.7% | | 0.99 | 1.72 | 31.00 |
| imported/rsc/literal | 1 | 3628.49 ± 4.6% | not timed | not timed | 2645.60 ± 4.3% | 290.26 ± 22.3% | not timed | not timed | 3659.57 ± 56.9% | | 0.99 | 1.37 | 12.50 |
| imported/rsc/not-literal | 2 | 1470.48 ± 5.1% | not timed | not timed | 1252.00 ± 3.8% | 69.34 ± 11.8% | not timed | not timed | 1464.86 ± 3.9% | | 1.00 | 1.17 | 21.21 |
| imported/rsc/match-class | 1 | 2870.14 ± 4.2% | not timed | not timed | 2785.09 ± 2.8% | 91.15 ± 7.8% | not timed | not timed | 2896.40 ± 2.5% | | 0.99 | 1.03 | 31.49 |
| imported/rsc/match-class-in-range | 1 | 2879.06 ± 9.3% | not timed | not timed | 4258.65 ± 3.5% | 91.63 ± 5.2% | not timed | not timed | 2867.46 ± 2.4% | | 1.00 | 0.68 | 31.42 |
| imported/rsc/match-class-unicode | 1 | 648.60 ± 1.5% | not timed | not timed | 601.80 ± 1.8% | 108.76 ± 24.4% | not timed | not timed | 648.38 ± 2.0% | | 1.00 | 1.08 | 5.96 |
| imported/rsc/anchored-literal-short-non-match | 0 | 2093.05 ± 0.8% | not timed | not timed | 1612.92 ± 6.4% | 414.12 ± 3.5% | not timed | not timed | 2099.55 ± 1.0% | | 1.00 | 1.30 | 5.05 |
| imported/rsc/anchored-literal-long-non-match | 0 | 31363.89 ± 29.4% | not timed | not timed | 24246.20 ± 1.8% | 6197.67 ± 1.8% | not timed | not timed | 31374.90 ± 14.5% | | 1.00 | 1.29 | 5.06 |
| imported/rsc/anchored-literal-short-match | 4 | 1137.68 ± 27.6% | not timed | not timed | 874.79 ± 2.2% | 132.34 ± 30.5% | not timed | not timed | 1130.03 ± 7.9% | | 1.01 | 1.30 | 8.60 |
| imported/rsc/anchored-literal-long-match | 4 | 16996.38 ± 6.6% | not timed | not timed | 13104.17 ± 2.7% | 1952.00 ± 21.2% | not timed | not timed | 16841.86 ± 6.6% | | 1.01 | 1.30 | 8.71 |
| imported/rsc/one-pass-short | 17 | 754.59 ± 3.4% | not timed | not timed | 417.68 ± 1.4% | 45.45 ± 8.2% | not timed | not timed | 746.77 ± 4.6% | | 1.01 | 1.81 | 16.60 |
| imported/rsc/one-pass-short-not | 17 | 375.49 ± 8.7% | not timed | not timed | 443.95 ± 5.0% | 42.40 ± 9.0% | not timed | not timed | 406.11 ± 7.3% | | 0.92 | 0.85 | 8.86 |
| imported/rsc/one-pass-long-prefix | 26 | 729.27 ± 3.1% | not timed | not timed | 465.24 ± 0.9% | 169.67 ± 12.9% | not timed | not timed | 720.95 ± 7.6% | | 1.01 | 1.57 | 4.30 |
| imported/rsc/one-pass-long-prefix-not | 26 | 717.69 ± 7.2% | not timed | not timed | 464.10 ± 2.7% | 105.25 ± 13.6% | not timed | not timed | 712.60 ± 6.6% | | 1.01 | 1.55 | 6.82 |
| imported/rsc/long-needle1 | 31 | 79997.41 ± 2.8% | not timed | not timed | 61018.59 ± 2.1% | 5.33 ± 2.3% | not timed | not timed | 79450.98 ± 12.2% | | 1.01 | 1.31 | 15004.56 |
| imported/rsc/long-needle2 | 31 | 79039.78 ± 2.7% | not timed | not timed | 332.80 ± 1.5% | 5.48 ± 5.7% | not timed | not timed | 79678.23 ± 0.7% | | 0.99 | 237.50 | 14423.60 |
| imported/rsc/easy0-32 | 26 | 2671.34 ± 7.9% | not timed | not timed | 2611.21 ± 1.2% | 204.83 ± 10.5% | not timed | not timed | 2580.39 ± 1.4% | | 1.04 | 1.02 | 13.04 |
| imported/rsc/easy0-1k | 26 | 30257.68 ± 2.7% | not timed | not timed | 28400.52 ± 2.4% | 3201.46 ± 11.7% | not timed | not timed | 30144.54 ± 6.0% | | 1.00 | 1.07 | 9.45 |
| imported/rsc/easy0-32k | 26 | 74487.44 ± 4.0% | not timed | not timed | 58872.73 ± 2.0% | 35128.20 ± 28.8% | not timed | not timed | 75767.60 ± 5.5% | | 0.98 | 1.27 | 2.12 |
| imported/rsc/easy0-1mb | 26 | 86005.75 ± 3.5% | not timed | not timed | 59205.38 ± 4.6% | 88580.05 ± 5.7% | not timed | not timed | 86317.15 ± 15.7% | | 1.00 | 1.45 | 0.97 |
| imported/rsc/easy1-32 | 19 | 1048.38 ± 5.6% | not timed | not timed | 1119.93 ± 3.9% | 187.37 ± 9.7% | not timed | not timed | 1146.36 ± 14.1% | | 0.91 | 0.94 | 5.60 |
| imported/rsc/easy1-1k | 19 | 21698.32 ± 5.2% | not timed | not timed | 24396.23 ± 1.7% | 3288.02 ± 9.5% | not timed | not timed | 23802.34 ± 2.0% | | 0.91 | 0.89 | 6.60 |
| imported/rsc/easy1-32k | 19 | 669455.68 ± 4.2% | not timed | not timed | 717734.48 ± 2.1% | 36817.16 ± 27.0% | not timed | not timed | 730888.09 ± 3.1% | | 0.92 | 0.93 | 18.18 |
| imported/rsc/easy1-1mb | 19 | 22281455.01 ± 4.8% | not timed | not timed | 22957628.92 ± 7.3% | 90999.78 ± 2.5% | not timed | not timed | 24349004.20 ± 3.9% | | 0.92 | 0.97 | 244.85 |
| imported/rsc/medium-32 | 27 | 975.45 ± 7.4% | not timed | not timed | 1081.20 ± 3.1% | 102.78 ± 8.1% | not timed | not timed | 1012.49 ± 3.6% | | 0.96 | 0.90 | 9.49 |
| imported/rsc/medium-1k | 27 | 17021.29 ± 4.1% | not timed | not timed | 19235.02 ± 3.7% | 104.29 ± 8.7% | not timed | not timed | 18261.25 ± 3.0% | | 0.93 | 0.88 | 163.21 |
| imported/rsc/medium-32k | 27 | 554856.32 ± 2.0% | not timed | not timed | 575323.05 ± 5.1% | 70.82 ± 2.5% | not timed | not timed | 559049.62 ± 5.5% | | 0.99 | 0.96 | 7834.96 |
| imported/rsc/medium-1mb | 27 | 17640027.07 ± 7.0% | not timed | not timed | 18479742.75 ± 1.4% | 72.08 ± 2.2% | not timed | not timed | 18275315.52 ± 1.3% | | 0.97 | 0.95 | 244720.47 |
| imported/rsc/hard-32 | 58 | 504.62 ± 4.7% | not timed | not timed | 481.87 ± 0.8% | 68.21 ± 10.8% | not timed | not timed | 512.68 ± 1.7% | | 0.98 | 1.05 | 7.40 |
| imported/rsc/hard-1k | 27 | 17040.27 ± 3.3% | not timed | not timed | 18540.98 ± 3.5% | 53.30 ± 3.0% | not timed | not timed | 17479.26 ± 7.5% | | 0.97 | 0.92 | 319.68 |
| imported/rsc/hard-32k | 27 | 536762.82 ± 3.7% | not timed | not timed | 582956.21 ± 2.6% | 44.71 ± 2.5% | not timed | not timed | 532806.19 ± 2.3% | | 1.01 | 0.92 | 12006.70 |
| imported/rsc/hard-1mb | 51 | 9883837.68 ± 4.3% | not timed | not timed | 9605934.29 ± 7.0% | 44.39 ± 36.6% | not timed | not timed | 10236647.67 ± 5.4% | | 0.97 | 1.03 | 222678.72 |
| imported/rsc/reallyhard0-32 | 58 | 350.40 ± 1.6% | not timed | not timed | 309.48 ± 21.9% | 66.79 ± 45.0% | not timed | not timed | 346.60 ± 2.2% | | 1.01 | 1.13 | 5.25 |
| imported/rsc/reallyhard0-1k | 27 | 638.96 ± 5.2% | not timed | not timed | 641.06 ± 0.9% | 54.17 ± 4.0% | not timed | not timed | 645.20 ± 1.5% | | 0.99 | 1.00 | 11.79 |
| imported/rsc/reallyhard0-32k | 27 | 656.15 ± 1.7% | not timed | not timed | 660.60 ± 2.2% | 44.18 ± 10.2% | not timed | not timed | 653.87 ± 14.3% | | 1.00 | 0.99 | 14.85 |
| imported/rsc/reallyhard0-1mb | 51 | 662.12 ± 1.1% | not timed | not timed | 664.67 ± 2.5% | 45.07 ± 1.8% | not timed | not timed | 656.93 ± 2.6% | | 1.01 | 1.00 | 14.69 |
| imported/rsc/reallyreallyhard0-32 | 47 | 400.63 ± 16.8% | not timed | not timed | 246.43 ± 4.0% | 82.23 ± 24.3% | not timed | not timed | 394.49 ± 2.3% | | 1.02 | 1.63 | 4.87 |
| imported/rsc/reallyreallyhard0-1k | 16 | 10477.99 ± 7.7% | not timed | not timed | 9837.25 ± 3.4% | 46.16 ± 11.8% | not timed | not timed | 10464.28 ± 3.7% | | 1.00 | 1.07 | 226.97 |
| imported/rsc/reallyreallyhard0-32k | 16 | 68743.64 ± 3.8% | not timed | not timed | 53464.84 ± 1.3% | 36.52 ± 3.0% | not timed | not timed | 67687.97 ± 3.8% | | 1.02 | 1.29 | 1882.42 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 75429.20 ± 2.2% | not timed | not timed | 60948.20 ± 2.5% | 36.90 ± 1.2% | not timed | not timed | 75981.42 ± 0.8% | | 0.99 | 1.24 | 2043.90 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 391.62 ± 5.4% | not timed | not timed | 261.20 ± 1.6% | 86.33 ± 7.6% | not timed | not timed | 396.95 ± 1.2% | | 0.99 | 1.50 | 4.54 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 8354.36 ± 7.3% | not timed | not timed | 10093.62 ± 1.3% | 46.45 ± 9.8% | not timed | not timed | 8309.11 ± 2.0% | | 1.01 | 0.83 | 179.84 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 64147.17 ± 4.7% | not timed | not timed | 53200.50 ± 2.4% | 37.02 ± 3.1% | not timed | not timed | 63112.91 ± 4.4% | | 1.02 | 1.21 | 1732.68 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 77351.24 ± 1.9% | not timed | not timed | 61395.53 ± 2.5% | 37.34 ± 0.4% | not timed | not timed | 76188.96 ± 2.4% | | 1.02 | 1.26 | 2071.44 |
| imported/sherlock/name-sherlock | 776 | 62043.89 ± 5.9% | not timed | not timed | 47996.36 ± 2.7% | 15023.08 ± 13.1% | not timed | not timed | 61323.01 ± 3.4% | | 1.01 | 1.29 | 4.13 |
| imported/sherlock/name-holmes | 2766 | 38618.80 ± 3.7% | not timed | not timed | 33194.89 ± 1.7% | 4773.18 ± 7.1% | not timed | not timed | 38420.24 ± 3.0% | | 1.01 | 1.16 | 8.09 |
| imported/sherlock/name-sherlock-holmes | 1365 | 62756.35 ± 3.5% | not timed | not timed | 48185.44 ± 4.3% | 11782.18 ± 11.4% | not timed | not timed | 62542.02 ± 3.7% | | 1.00 | 1.30 | 5.33 |
| imported/sherlock/name-sherlock-casei | 816 | 61098.36 ± 4.1% | not timed | not timed | 13483.40 ± 2.9% | 47.98 ± 2.7% | not timed | not timed | 60948.83 ± 3.0% | | 1.00 | 4.53 | 1273.38 |
| imported/sherlock/name-holmes-casei | 2802 | 30093.08 ± 8.0% | not timed | not timed | 8257.67 ± 13.8% | 57.98 ± 3.2% | not timed | not timed | 30429.34 ± 2.7% | | 0.99 | 3.64 | 518.99 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 50286.74 ± 5.9% | not timed | not timed | 13089.13 ± 2.4% | 47.78 ± 3.4% | not timed | not timed | 50438.67 ± 4.1% | | 1.00 | 3.84 | 1052.42 |
| imported/sherlock/name-whitespace | 1461 | 32949.86 ± 3.8% | not timed | not timed | 33040.76 ± 2.4% | 11162.97 ± 30.5% | not timed | not timed | 33232.62 ± 4.6% | | 0.99 | 1.00 | 2.95 |
| imported/sherlock/name-alt1 | 1142 | 37690.07 ± 9.6% | not timed | not timed | 41015.85 ± 3.8% | 5650.88 ± 18.6% | not timed | not timed | 37798.70 ± 7.6% | | 1.00 | 0.92 | 6.67 |
| imported/sherlock/name-alt2 | 3542 | 21821.17 ± 3.2% | not timed | not timed | 11277.92 ± 2.3% | 50.18 ± 1.0% | not timed | not timed | 21842.84 ± 1.3% | | 1.00 | 1.93 | 434.83 |
| imported/sherlock/name-alt3 | 4507 | 13883.79 ± 2.0% | not timed | not timed | 10375.67 ± 2.9% | 15.62 ± 1.4% | not timed | not timed | 13938.65 ± 1.3% | | 1.00 | 1.34 | 888.84 |
| imported/sherlock/name-alt3-casei | 4593 | 2261.31 ± 12.8% | not timed | not timed | 1535.42 ± 1.6% | 9.68 ± 17.7% | not timed | not timed | 2286.32 ± 18.3% | | 0.99 | 1.47 | 233.66 |
| imported/sherlock/name-alt4 | 3686 | 11728.68 ± 0.6% | not timed | not timed | 8825.37 ± 5.4% | 49.49 ± 1.5% | not timed | not timed | 11691.26 ± 2.0% | | 1.00 | 1.33 | 237.01 |
| imported/sherlock/name-alt4-casei | 4254 | 6631.15 ± 18.2% | not timed | not timed | 4786.51 ± 23.6% | 29.56 ± 3.5% | not timed | not timed | 6586.53 ± 2.2% | | 1.01 | 1.39 | 224.33 |
| imported/sherlock/name-alt5 | 4028 | 17926.72 ± 1.7% | not timed | not timed | 10994.33 ± 1.7% | 35.60 ± 6.2% | not timed | not timed | 17945.09 ± 2.0% | | 1.00 | 1.63 | 503.56 |
| imported/sherlock/name-alt5-casei | 4104 | 8609.68 ± 2.8% | not timed | not timed | 3492.91 ± 4.2% | 21.45 ± 3.4% | not timed | not timed | 8527.89 ± 3.1% | | 1.01 | 2.46 | 401.40 |
| imported/sherlock/no-match-uncommon | 0 | 84076.25 ± 3.6% | not timed | not timed | 83640.60 ± 22.5% | 73715.41 ± 1.2% | not timed | not timed | 83458.18 ± 2.1% | | 1.01 | 1.01 | 1.14 |
| imported/sherlock/no-match-common | 0 | 81668.23 ± 1.9% | not timed | not timed | 83024.23 ± 1.9% | 2176.62 ± 2.8% | not timed | not timed | 82432.54 ± 2.9% | | 0.99 | 0.98 | 37.52 |
| imported/sherlock/no-match-really-common | 0 | 66817.91 ± 5.3% | not timed | not timed | 59970.98 ± 3.4% | 2173.65 ± 5.9% | not timed | not timed | 66590.41 ± 3.3% | | 1.00 | 1.11 | 30.74 |
| imported/sherlock/the-lower | 21654 | 3651.30 ± 2.9% | not timed | not timed | 3659.57 ± 3.1% | 326.43 ± 19.8% | not timed | not timed | 3673.97 ± 1.6% | | 0.99 | 1.00 | 11.19 |
| imported/sherlock/the-upper | 2223 | 29304.62 ± 3.4% | not timed | not timed | 31337.67 ± 34.6% | 3887.10 ± 12.4% | not timed | not timed | 29466.98 ± 1.7% | | 0.99 | 0.94 | 7.54 |
| imported/sherlock/the-casei | 23961 | 3273.06 ± 1.3% | not timed | not timed | 1505.55 ± 6.4% | 54.76 ± 54.4% | not timed | not timed | 3301.31 ± 0.4% | | 0.99 | 2.17 | 59.77 |
| imported/sherlock/everything-greedy | 581881 | 343.88 ± 7.0% | not timed | not timed | 200.78 ± 5.5% | 43.08 ± 47.1% | not timed | not timed | 343.97 ± 1.1% | | 1.00 | 1.71 | 7.98 |
| imported/sherlock/everything-greedy-nl | 594933 | 566.96 ± 3.0% | not timed | not timed | 275.42 ± 3.1% | 49.75 ± 2.9% | not timed | not timed | 563.01 ± 2.3% | | 1.01 | 2.06 | 11.40 |
| imported/sherlock/letters | 447175 | 86.50 ± 3.4% | not timed | not timed | 41.82 ± 1.3% | 9.58 ± 11.7% | not timed | not timed | 86.81 ± 35.0% | | 1.00 | 2.07 | 9.03 |
| imported/sherlock/letters-upper | 14180 | 502.33 ± 3.8% | not timed | not timed | 413.34 ± 1.7% | 39.43 ± 33.5% | not timed | not timed | 501.38 ± 2.6% | | 1.00 | 1.22 | 12.74 |
| imported/sherlock/letters-lower | 432995 | 87.58 ± 4.2% | not timed | not timed | 42.95 ± 2.2% | 8.08 ± 38.0% | not timed | not timed | 88.64 ± 3.4% | | 0.99 | 2.04 | 10.84 |
| imported/sherlock/words | 447639 | 144.23 ± 1.7% | not timed | not timed | 96.85 ± 7.1% | 18.49 ± 15.6% | not timed | not timed | 143.83 ± 3.2% | | 1.00 | 1.49 | 7.80 |
| imported/sherlock/before-holmes | 4073 | 16193.06 ± 2.6% | not timed | not timed | 15301.56 ± 2.2% | 34.33 ± 2.9% | not timed | not timed | 16020.31 ± 2.2% | | 1.01 | 1.06 | 471.71 |
| imported/sherlock/before-after-holmes | 2593 | 15948.47 ± 2.0% | not timed | not timed | 17962.13 ± 22.7% | 34.53 ± 2.5% | not timed | not timed | 15927.88 ± 3.2% | | 1.00 | 0.89 | 461.86 |
| imported/sherlock/holmes-cochar-watson | 150 | 11222.94 ± 3.1% | not timed | not timed | 9008.65 ± 3.1% | 48.62 ± 2.1% | not timed | not timed | 11148.24 ± 2.6% | | 1.01 | 1.25 | 230.81 |
| imported/sherlock/holmes-coword-watson | 14309 | 1399.93 ± 11.7% | not timed | not timed | 1374.19 ± 1.7% | 10.19 ± 0.9% | not timed | not timed | 1390.62 ± 2.1% | | 1.01 | 1.02 | 137.42 |
| imported/sherlock/quotes | 14437 | 1664.82 ± 3.6% | not timed | not timed | 2604.91 ± 3.5% | 47.63 ± 10.7% | not timed | not timed | 1661.44 ± 6.5% | | 1.00 | 0.64 | 34.95 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 41561.37 ± 3.0% | not timed | not timed | 37447.12 ± 2.9% | 55.16 ± 3.8% | not timed | not timed | 41454.49 ± 3.0% | | 1.00 | 1.11 | 753.51 |
| imported/sherlock/word-ending-n | 35297 | 523.07 ± 1.1% | not timed | not timed | 451.61 ± 1.4% | 34.56 ± 1.2% | not timed | not timed | 527.16 ± 1.4% | | 0.99 | 1.16 | 15.13 |
| imported/sherlock/repeated-class-negation | 2130 | 20468.66 ± 3.2% | not timed | not timed | 21654.12 ± 17.0% | 14.50 ± 3.4% | not timed | not timed | 20616.12 ± 4.1% | | 0.99 | 0.95 | 1411.58 |
| imported/sherlock/ing-suffix | 20547 | 632.16 ± 5.2% | not timed | not timed | 564.62 ± 2.9% | 39.98 ± 3.1% | not timed | not timed | 630.54 ± 5.0% | | 1.00 | 1.12 | 15.81 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1979.15 ± 2.0% | not timed | not timed | 3421.87 ± 1.3% | 29.78 ± 5.5% | not timed | not timed | 1996.96 ± 2.9% | | 0.99 | 0.58 | 66.46 |
| opt/accelerate/whole-line | 239963 | 590.25 ± 15.3% | not timed | not timed | 466.75 ± 3.4% | 118.31 ± 21.3% | not timed | not timed | 579.01 ± 2.7% | | 1.02 | 1.26 | 4.99 |
| opt/accelerate/non-dna | 16745 | 541.25 ± 1.7% | not timed | not timed | 521.51 ± 12.2% | 43.22 ± 38.5% | not timed | not timed | 515.49 ± 3.0% | | 1.05 | 1.04 | 12.52 |
| opt/backtrack/words-english | 40536 | 168.04 ± 21.6% | not timed | not timed | 130.39 ± 2.5% | 27.00 ± 8.1% | not timed | not timed | 169.89 ± 2.9% | | 0.99 | 1.29 | 6.22 |
| opt/fixed-length/too-small-ascii | 0 | 1872.62 ± 23.4% | not timed | not timed | 1040.30 ± 1.4% | 154.20 ± 4.3% | not timed | not timed | 1895.76 ± 20.3% | | 0.99 | 1.80 | 12.14 |
| opt/fixed-length/too-big-ascii | 0 | 16592.25 ± 8.4% | not timed | not timed | 8169.97 ± 2.5% | 190.71 ± 5.0% | not timed | not timed | 16267.62 ± 8.4% | | 1.02 | 2.03 | 87.00 |
| opt/fixed-length/go33484-1 | 0 | 3216642.31 ± 2.7% | not timed | not timed | 1582171.89 ± 2.7% | 113544.95 ± 0.9% | not timed | not timed | 3141592.21 ± 6.6% | | 1.02 | 2.03 | 28.33 |
| opt/fixed-length/go33484-2 | 0 | 3209757.38 ± 3.6% | not timed | not timed | 1584118.38 ± 5.6% | 39120.92 ± 2.8% | not timed | not timed | 3178829.52 ± 2.2% | | 1.01 | 2.03 | 82.05 |
| opt/fixed-length/go33484-3 | 0 | 327818.95 ± 4.2% | not timed | not timed | 160573.18 ± 1.7% | 1205.02 ± 3.0% | not timed | not timed | 313925.81 ± 2.8% | | 1.04 | 2.04 | 272.04 |
| opt/literal-alt/one-pattern | 1 | 693.97 ± 2.6% | not timed | not timed | 638.17 ± 1.9% | 0.59 ± 6.3% | not timed | not timed | 687.63 ± 2.3% | | 1.01 | 1.09 | 1175.44 |
| opt/onepass/fn-predicate | 916 | 558.42 ± 14.8% | not timed | not timed | 490.29 ± 15.8% | 258.45 ± 13.7% | not timed | not timed | 550.39 ± 5.3% | | 1.01 | 1.14 | 2.16 |
| opt/onepass/first-three-words-english | 35128 | 219.18 ± 25.8% | not timed | not timed | 286.90 ± 12.7% | 102.69 ± 31.0% | not timed | not timed | 223.38 ± 6.5% | | 0.98 | 0.76 | 2.13 |
| opt/prefilter/literal-english | 1 | 83880.12 ± 2.2% | not timed | not timed | 62872.96 ± 17.5% | 33073.70 ± 4.3% | not timed | not timed | 82599.63 ± 6.4% | | 1.02 | 1.33 | 2.54 |
| opt/prefilter/literal-casei-english | 1 | 64306.28 ± 2.9% | not timed | not timed | 16935.89 ± 6.2% | 49.03 ± 3.1% | not timed | not timed | 63902.03 ± 9.1% | | 1.01 | 3.80 | 1311.57 |
| opt/prefilter/literal-russian | 1 | 83501.46 ± 3.1% | not timed | not timed | 62263.92 ± 1.4% | 3832.59 ± 28.8% | not timed | not timed | 82450.93 ± 2.1% | | 1.01 | 1.34 | 21.79 |
| opt/prefilter/literal-casei-russian | 1 | 33385.38 ± 3.6% | not timed | not timed | 12203.06 ± 3.0% | 52.05 ± 32.6% | not timed | not timed | 33587.75 ± 21.3% | | 0.99 | 2.74 | 641.45 |
| opt/prefilter/rust-functions | 948 | 18739.78 ± 3.7% | not timed | not timed | 14927.75 ± 2.3% | 2232.88 ± 3.9% | not timed | not timed | 18405.35 ± 2.6% | | 1.02 | 1.26 | 8.39 |
| opt/reverse-anchored/word-end | 1 | 46400695.58 ± 6.8% | not timed | not timed | 34058231.28 ± 3.8% | 72.92 ± 16.9% | not timed | not timed | 46894029.58 ± 31.2% | | 0.99 | 1.36 | 636356.49 |
| opt/reverse-inner/holmes | 2593 | 15750.94 ± 1.5% | not timed | not timed | 17581.07 ± 2.2% | 33.63 ± 2.7% | not timed | not timed | 15689.03 ± 1.5% | | 1.00 | 0.90 | 468.39 |
| opt/reverse-inner/email | 47 | 88766.41 ± 4.4% | not timed | not timed | 99562.47 ± 3.0% | 43.85 ± 4.0% | not timed | not timed | 89546.35 ± 3.0% | | 0.99 | 0.89 | 2024.31 |
| opt/reverse-inner/factored-prefix | 3542 | 653.74 ± 2.7% | not timed | not timed | 650.91 ± 2.9% | 18.13 ± 2.7% | not timed | not timed | 658.19 ± 1.9% | | 0.99 | 1.00 | 36.05 |
| opt/reverse-inner/no-quadratic-backward | 0 | 30698.36 ± 1.9% | not timed | not timed | 668.77 ± 2.0% | 110.93 ± 2.2% | not timed | not timed | 30890.61 ± 2.9% | | 0.99 | 45.90 | 276.74 |
| opt/reverse-inner/no-quadratic-forward | 0 | 768.90 ± 3.4% | not timed | not timed | 305.19 ± 3.3% | 35.66 ± 3.2% | not timed | not timed | 766.58 ± 1.8% | | 1.00 | 2.52 | 21.56 |
| opt/reverse-suffix/holmes | 4073 | 15915.94 ± 2.7% | not timed | not timed | 15019.13 ± 2.6% | 32.92 ± 1.3% | not timed | not timed | 15858.86 ± 1.9% | | 1.00 | 1.06 | 483.52 |
| opt/reverse-suffix/no-quadratic | 0 | 31145.35 ± 6.5% | not timed | not timed | 678.98 ± 0.4% | 114.32 ± 12.3% | not timed | not timed | 30889.16 ± 1.1% | | 1.01 | 45.87 | 272.44 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 248.37 ± 5.9% | not timed | not timed | 225.60 ± 3.7% | 22.40 ± 14.2% | not timed | not timed | 243.16 ± 11.1% | | 1.02 | 1.10 | 11.09 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 245.61 ± 4.2% | not timed | not timed | 249.18 ± 3.4% | 20.71 ± 12.5% | not timed | not timed | 225.55 ± 2.9% | | 1.09 | 0.99 | 11.86 |
| reported/i1095-word-repetition/unicode-search | 512 | 320.60 ± 24.5% | not timed | not timed | 0.76 ± 3.0% | 158.04 ± 2.8% | not timed | not timed | 328.38 ± 25.0% | | 0.98 | 419.98 | 2.03 |
| reported/i1095-word-repetition/ascii-search | 256 | 359.96 ± 2.0% | not timed | not timed | 342.99 ± 1.0% | 149.01 ± 11.3% | not timed | not timed | 365.06 ± 2.5% | | 0.99 | 1.05 | 2.42 |
| reported/i13-subset-regex/original-ascii | 4094 | 13101.60 ± 3.3% | not timed | not timed | 4898.06 ± 14.9% | 14.00 ± 2.3% | not timed | not timed | 13207.70 ± 4.8% | | 0.99 | 2.67 | 935.77 |
| reported/i13-subset-regex/original-unicode | 4094 | 13234.13 ± 4.5% | not timed | not timed | 270.94 ± 3.3% | 14.20 ± 1.8% | not timed | not timed | 13272.93 ± 4.0% | | 1.00 | 48.85 | 931.75 |
| reported/i13-subset-regex/big-ascii | 1955 | 12433.61 ± 4.6% | not timed | not timed | 72.56 ± 4.9% | 12.38 ± 3.2% | not timed | not timed | 12377.97 ± 2.5% | | 1.00 | 171.36 | 1004.39 |
| reported/i13-subset-regex/big-unicode | 1955 | 12119.31 ± 4.1% | not timed | not timed | 12.86 ± 56.1% | 12.52 ± 3.1% | not timed | not timed | 12210.35 ± 6.1% | | 0.99 | 942.58 | 968.02 |
| reported/i13-subset-regex/huge-ascii | 55 | 11377.86 ± 3.1% | not timed | not timed | 12.50 ± 1.9% | 11.43 ± 3.4% | not timed | not timed | 11463.19 ± 2.4% | | 0.99 | 909.87 | 995.28 |
| reported/i13-subset-regex/huge-unicode | 55 | 11065.26 ± 24.1% | not timed | not timed | 12.62 ± 1.8% | 11.35 ± 5.0% | not timed | not timed | 10981.61 ± 5.5% | | 1.01 | 876.80 | 974.61 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 9.42 ± 2.7% | not timed | not timed | 12.24 ± 1.8% | 11.29 ± 4.9% | not timed | not timed | 9.46 ± 0.8% | | 1.00 | 0.77 | 0.83 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 9.49 ± 2.2% | not timed | not timed | 12.38 ± 3.1% | 11.51 ± 2.9% | not timed | not timed | 9.49 ± 1.6% | | 1.00 | 0.77 | 0.82 |
| reported/i787-keywords/ascii | 5674 | 621.70 ± 3.3% | not timed | not timed | 195.14 ± 1.4% | 9.48 ± 19.7% | not timed | not timed | 622.67 ± 2.9% | | 1.00 | 3.19 | 65.55 |
| reported/i787-keywords/opt-ascii | 5674 | 612.63 ± 5.9% | not timed | not timed | 305.11 ± 7.8% | 15.70 ± 39.8% | not timed | not timed | 608.90 ± 4.3% | | 1.01 | 2.01 | 39.03 |
| slow/quadratic-regex-1x | 100 | 8.67 ± 4.0% | not timed | not timed | 7.44 ± 9.8% | 0.07 ± 4.3% | not timed | not timed | 9.69 ± 3.4% | | 0.89 | 1.16 | 120.74 |
| slow/quadratic-regex-2x | 199 | 4.23 ± 3.8% | not timed | not timed | 3.45 ± 3.7% | 0.02 ± 14.5% | not timed | not timed | 4.19 ± 6.3% | | 1.01 | 1.23 | 248.71 |
| slow/quadratic-haystack-1x | 100 | 37.94 ± 5.2% | not timed | not timed | 15.85 ± 2.2% | 1.35 ± 12.0% | not timed | not timed | 38.07 ± 6.8% | | 1.00 | 2.39 | 28.15 |
| slow/quadratic-haystack-2x | 200 | 34.13 ± 1.5% | not timed | not timed | 7.31 ± 3.1% | 0.73 ± 5.5% | not timed | not timed | 34.25 ± 1.3% | | 1.00 | 4.67 | 46.46 |
| unicode/codepoints/any-one | 1112064 | 456.74 ± 3.8% | not timed | not timed | 325.31 ± 2.6% | 28.11 ± 16.3% | not timed | not timed | 454.10 ± 1.8% | | 1.01 | 1.40 | 16.25 |
| unicode/codepoints/any-all | 4382592 | 312.39 ± 3.3% | not timed | not timed | 310.82 ± 2.0% | 169.33 ± 1.8% | not timed | not timed | 312.46 ± 1.2% | | 1.00 | 1.01 | 1.84 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 10.82 ± 4.1% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 668.06 ± 2.4% | not timed | not timed | 664.48 ± 1.4% | 209.21 ± 1.9% | not timed | not timed | 666.33 ± 2.0% | | 1.00 | 1.01 | 3.19 |
| unicode/overlapping-words/ascii | 6156 | 54.08 ± 3.0% | not timed | not timed | 53.15 ± 1.6% | 5.45 ± 2.7% | not timed | not timed | 54.23 ± 20.2% | | 1.00 | 1.02 | 9.92 |
| unicode/overlapping-words/english | 6156 | 30.06 ± 4.1% | not timed | not timed | 6.05 ± 4.4% | 3.32 ± 3.8% | not timed | not timed | 29.77 ± 3.9% | | 1.01 | 4.97 | 9.05 |
| unicode/overlapping-words/russian | 5710 | 12.83 ± 7.2% | not timed | not timed | 5.59 ± 3.1% | 8.39 ± 15.1% | not timed | not timed | 12.62 ± 11.6% | | 1.02 | 2.30 | 1.53 |
| unicode/word/boundary-any-english | 450561 | 151.86 ± 25.7% | not timed | not timed | 98.96 ± 0.8% | 16.04 ± 27.2% | not timed | not timed | 152.73 ± 2.0% | | 0.99 | 1.53 | 9.47 |
| unicode/word/boundary-long-english | 3466 | 655.49 ± 4.9% | not timed | not timed | 645.60 ± 3.1% | 45.47 ± 4.9% | not timed | not timed | 665.29 ± 5.5% | | 0.99 | 1.02 | 14.42 |
| unicode/word/around-holmes-english | 27 | 76546.20 ± 1.7% | not timed | not timed | 59825.20 ± 1.7% | 32.14 ± 3.2% | not timed | not timed | 75991.60 ± 2.1% | | 1.01 | 1.28 | 2381.96 |
| wild/bibleref/long | 874 | 615.25 ± 1.4% | not timed | not timed | 626.65 ± 2.5% | 10.17 ± 1.3% | not timed | not timed | 620.17 ± 12.9% | | 0.99 | 0.98 | 60.50 |
| wild/bibleref/short | 30 | 33.94 ± 3.0% | not timed | not timed | 41.58 ± 3.3% | 20.50 ± 17.5% | not timed | not timed | 34.23 ± 8.2% | | 0.99 | 0.82 | 1.66 |
| wild/bibleref/line | 874 | 636.30 ± 2.7% | not timed | not timed | 316.10 ± 5.3% | 12.03 ± 4.2% | not timed | not timed | 618.23 ± 3.1% | | 1.03 | 2.01 | 52.89 |
| wild/caddy/caddy | 6 | 558.88 ± 11.8% | not timed | not timed | 325.85 ± 3.6% | 96.49 ± 9.4% | not timed | not timed | 573.97 ± 4.3% | | 0.97 | 1.72 | 5.79 |
| wild/dot-star-capture/rust-src-tools | 6 | 1941.21 ± 1.9% | not timed | not timed | 433.20 ± 1.9% | 21.07 ± 1.1% | not timed | not timed | 1936.73 ± 2.9% | | 1.00 | 4.48 | 92.15 |
| wild/ruff/noqa | 84 | 626.62 ± 3.2% | not timed | not timed | 637.45 ± 2.2% | 28.35 ± 2.1% | not timed | not timed | 621.00 ± 4.9% | | 1.01 | 0.98 | 22.10 |
| wild/ruff/unnecessary-coding-comment | 16 | 1177.80 ± 4.1% | not timed | not timed | 799.93 ± 3.2% | 180.56 ± 12.8% | not timed | not timed | 1206.11 ± 2.1% | | 0.98 | 1.47 | 6.52 |
| wild/ruff/string-quote-prefix | 2972 | 1888.99 ± 4.0% | not timed | not timed | 703.20 ± 2.7% | 392.65 ± 50.5% | not timed | not timed | 1889.53 ± 4.4% | | 1.00 | 2.69 | 4.81 |
| wild/ruff/space-around-operator | 1224378 | 286.87 ± 2.7% | not timed | not timed | 257.55 ± 3.3% | 24.02 ± 5.4% | not timed | not timed | 282.88 ± 5.3% | | 1.01 | 1.11 | 11.94 |
| wild/ruff/shebang | 282 | 1299.44 ± 3.2% | not timed | not timed | 496.70 ± 3.4% | 146.04 ± 12.8% | not timed | not timed | 1301.43 ± 2.4% | | 1.00 | 2.62 | 8.90 |
| wild/rustsec-cargo-audit/original-unix | 471 | 27488.71 ± 2.5% | not timed | not timed | 29193.76 ± 3.9% | 10822.77 ± 4.6% | not timed | not timed | 27566.46 ± 2.3% | | 1.00 | 0.94 | 2.54 |
| wild/rustsec-cargo-audit/original-windows | 462 | 26298.96 ± 2.2% | not timed | not timed | 27525.34 ± 8.5% | 10104.56 ± 25.7% | not timed | not timed | 26200.09 ± 2.8% | | 1.00 | 0.96 | 2.60 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 26872.62 ± 2.0% | not timed | not timed | 28836.53 ± 2.1% | 10391.50 ± 2.5% | not timed | not timed | 26930.10 ± 1.2% | | 1.00 | 0.93 | 2.59 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 24623.34 ± 14.9% | not timed | not timed | 28706.22 ± 2.1% | 10587.03 ± 20.9% | not timed | not timed | 24632.83 ± 2.6% | | 1.00 | 0.86 | 2.33 |
| wild/url/search | 234965 | 488.21 ± 5.8% | not timed | not timed | 72.90 ± 1.5% | 3.27 ± 1.0% | not timed | not timed | 486.88 ± 1.3% | | 1.00 | 6.70 | 149.26 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 9.3% | not timed | not timed | 0.01 ± 2.7% | 0.01 ± 16.6% | not timed | not timed | 0.03 ± 77.7% | | 1.00 | 2.86 | 4.90 |
| dictionary/compile/english-15 | 1 | 0.41 ± 6.0% | not timed | not timed | 0.09 ± 4.6% | 0.12 ± 19.8% | not timed | not timed | 0.41 ± 9.4% | | 1.01 | 4.56 | 3.32 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.31 ± 9.7% | not timed | not timed | 0.02 ± 23.4% | 39.59 ± 11.1% | not timed | not timed | 0.31 ± 17.9% | | 1.00 | 12.78 | 0.0079 |
| reported/i1095-word-repetition/ascii-compile | 1 | 53.33 ± 4.2% | not timed | not timed | 17.63 ± 2.2% | 72.18 ± 23.8% | not timed | not timed | 54.16 ± 3.4% | | 0.98 | 3.03 | 0.74 |
| reported/i787-keywords/compile | 1 | 46.41 ± 7.7% | not timed | not timed | 2.89 ± 2.7% | 22.34 ± 13.1% | not timed | not timed | 47.20 ± 4.7% | | 0.98 | 16.04 | 2.08 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 615.26 ± 18.7% | not timed | not timed | 173.15 ± 2.9% | 682.02 ± 10.5% | not timed | not timed | 618.54 ± 7.0% | | 0.99 | 3.55 | 0.90 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 65.57 ± 8.8% | not timed | not timed | 6.36 ± 14.3% | 55.74 ± 9.8% | not timed | not timed | 68.39 ± 13.0% | | 0.96 | 10.31 | 1.18 |
| unicode/compile/one-letter | 53 | 9.05 ± 10.3% | not timed | not timed | 6.89 ± 9.8% | 72.16 ± 25.8% | not timed | not timed | 8.82 ± 6.4% | | 1.03 | 1.31 | 0.13 |
| unicode/compile/fifty-letters | 1 | 1.54 ± 4.0% | not timed | not timed | 0.15 ± 4.2% | 72.86 ± 15.6% | not timed | not timed | 1.57 ± 5.6% | | 0.98 | 10.26 | 0.0212 |
| unicode/compile/fifty-letters-ascii | 1 | 275.53 ± 11.9% | not timed | not timed | 75.66 ± 1.5% | 225.43 ± 16.4% | not timed | not timed | 291.53 ± 3.1% | | 0.95 | 3.64 | 1.22 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 594.06 ± 23.7% | not timed | not timed | 55.17 ± 5.2% | 808.02 ± 5.3% | not timed | not timed | 623.34 ± 6.4% | | 0.95 | 10.77 | 0.74 |
| unicode/compile/match-every-line-ascii | 4 | 1033.07 ± 7.1% | not timed | not timed | 196.28 ± 2.9% | 795.46 ± 5.3% | not timed | not timed | 1084.15 ± 12.9% | | 0.95 | 5.26 | 1.30 |
| unicode/compile/negated-class-matches-codepoint | 1 | 523.52 ± 9.6% | not timed | not timed | 60.03 ± 4.0% | 1530.86 ± 4.9% | not timed | not timed | 520.64 ± 18.5% | | 1.01 | 8.72 | 0.34 |
| wild/bibleref/compile | 3 | 8.10 ± 4.9% | not timed | not timed | 2.90 ± 3.4% | 37.80 ± 5.9% | not timed | not timed | 8.28 ± 5.5% | | 0.98 | 2.80 | 0.21 |
| wild/url/compile | 1 | 0.80 ± 2.3% | not timed | not timed | 0.19 ± 3.3% | 0.48 ± 22.0% | not timed | not timed | 0.81 ± 14.1% | | 0.99 | 4.11 | 1.68 |

