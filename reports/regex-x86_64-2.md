# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | Intel(R) Xeon(R) 6975P-C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1018-aws |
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
| literal: a word | 217 | 35544.93 ± 0.7% | 11967.25 ± 0.2% | 38.32 ± 1.5% | 31994.37 ± 0.2% | 12538.78 ± 3.1% | 14.86 ± 0.1% | 113.94 ± 0.6% | 35595.47 ± 0.2% | 2.97 | 1.00 | 1.11 | 2.83 |
| literal: a word that is not there | 0 | 41511.24 ± 0.2% | 10600.34 ± 0.5% | 38.75 ± 0.7% | 35410.52 ± 0.3% | 39426.40 ± 0.5% | 14.40 ± 0.2% | 109.78 ± 0.9% | 41507.65 ± 24.1% | 3.92 | 1.00 | 1.17 | 1.05 |
| literal: one of four words | 661 | 13623.62 ± 0.5% | 1815.28 ± 0.3% | 20.24 ± 0.9% | 9713.39 ± 0.4% | 29.21 ± 0.5% | 4.31 ± 0.1% | 8.52 ± 1.1% | 13654.10 ± 0.8% | 7.50 | 1.00 | 1.40 | 466.39 |
| literal: a word in any case | 217 | 30155.15 ± 0.3% | 1949.32 ± 0.5% | 27.00 ± 0.4% | 10085.34 ± 0.3% | 58.62 ± 0.5% | refused | differs | 30166.64 ± 0.4% | 15.47 | 1.00 | 2.99 | 514.43 |
| literal: an href attribute | 33 | 27541.41 ± 0.7% | 649.63 ± 0.1% | 34.52 ± 0.8% | 27701.95 ± 2.3% | 2604.41 ± 5.0% | 10.57 ± 0.4% | 95.50 ± 0.2% | 27554.32 ± 3.9% | 42.40 | 1.00 | 0.99 | 10.57 |
| literal: a word, second text | 123 | 36394.99 ± 0.2% | 4976.05 ± 0.5% | 37.58 ± 1.8% | 31881.85 ± 0.3% | 9223.28 ± 4.7% | 19.44 ± 1.7% | 91.96 ± 0.4% | 36381.70 ± 0.1% | 7.31 | 1.00 | 1.14 | 3.95 |
| class: two capitalized words | 1331 | 1103.33 ± 0.5% | 641.59 ± 0.1% | 35.47 ± 0.9% | 612.56 ± 0.2% | 49.10 ± 2.6% | 12.65 ± 0.2% | 82.93 ± 0.3% | 1104.93 ± 0.3% | 1.72 | 1.00 | 1.80 | 22.47 |
| class: a word that ends in ing | 3399 | 612.04 ± 0.1% | 611.39 ± 0.1% | 23.88 ± 0.5% | 576.73 ± 0.1% | 35.19 ± 11.5% | 7.16 ± 0.2% | 22.93 ± 0.2% | 612.45 ± 0.2% | 1.00 | 1.00 | 1.06 | 17.39 |
| class: a word in capitals | 2332 | 1591.48 ± 1.6% | 651.62 ± 0.1% | 37.52 ± 1.0% | 604.42 ± 0.1% | 52.37 ± 6.3% | 15.24 ± 0.2% | 101.12 ± 2.1% | 1595.75 ± 1.7% | 2.44 | 1.00 | 2.63 | 30.39 |
| class: a number | 8288 | 3085.15 ± 1.3% | 896.78 ± 0.2% | 37.00 ± 2.2% | 2125.94 ± 0.2% | 52.52 ± 15.9% | 0.42 ± 0.3% | 75.04 ± 0.7% | 3104.09 ± 1.1% | 3.44 | 0.99 | 1.45 | 58.74 |
| class: two capitalized words, second text | 5359 | 547.81 ± 0.1% | 556.93 ± 0.3% | 32.09 ± 0.3% | 506.29 ± 0.2% | 39.05 ± 16.3% | 16.55 ± 0.2% | 75.64 ± 0.6% | 548.51 ± 0.3% | 0.98 | 1.00 | 1.08 | 14.03 |
| other: a word between two words | 6104 | 880.34 ± 0.6% | 636.61 ± 0.5% | 31.71 ± 0.7% | 877.13 ± 0.3% | 137.00 ± 14.3% | 9.63 ± 0.3% | 85.98 ± 0.5% | 893.28 ± 0.3% | 1.38 | 0.99 | 1.00 | 6.43 |
| other: a number before a unit, second text | 1481 | 9377.03 ± 1.9% | 1226.67 ± 3.2% | 35.49 ± 2.2% | 9344.98 ± 0.6% | 48.96 ± 9.6% | 17.23 ± 0.2% | 80.25 ± 1.8% | 9373.15 ± 1.5% | 7.64 | 1.00 | 1.00 | 191.52 |
| other: a heading's start tag | 110 | 20012.32 ± 3.4% | 789.10 ± 0.1% | 37.35 ± 1.4% | 2697.97 ± 1.2% | 1909.98 ± 7.5% | 13.14 ± 0.4% | 118.57 ± 3.7% | 20015.56 ± 3.5% | 25.36 | 1.00 | 7.42 | 10.48 |
| other: a whole word | 217 | 26949.12 ± 0.6% | 639.70 ± 0.1% | 36.65 ± 2.2% | 25624.05 ± 0.2% | 60.16 ± 5.2% | 12.54 ± 0.5% | 65.13 ± 0.4% | 26942.82 ± 0.5% | 42.13 | 1.00 | 1.05 | 447.93 |
| other: a line's first word, second text | 3716 | 2700.13 ± 1.0% | 631.23 ± 0.4% | 37.96 ± 0.8% | 2451.37 ± 0.8% | 82.55 ± 4.9% | refused | refused | 2686.58 ± 2.2% | 4.28 | 1.01 | 1.10 | 32.71 |
| other: fourteen octets before an x | 87 | 32427.81 ± 0.2% | 313.67 ± 0.5% | 9.56 ± 0.3% | 4125.51 ± 0.5% | 11.62 ± 0.7% | differs | 19.39 ± 0.2% | 32364.53 ± 0.3% | 103.38 | 1.00 | 7.86 | 2790.30 |
| other: a Greek word | 21815 | 626.17 ± 1.0% | 479.75 ± 2.6% | 49.73 ± 0.4% | 312.07 ± 0.2% | 62.02 ± 8.7% | differs | refused | 628.27 ± 1.4% | 1.31 | 1.00 | 2.01 | 10.10 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 31.87 ± 4.1% | 31.83 ± 1.8% | 1.21 ± 1.1% | 21.53 ± 0.1% | 3.21 ± 4.3% | differs | 4.81 ± 0.5% | 31.59 ± 1.1% | 1.00 | 1.01 | 1.48 | 9.94 |
| a UUID | 32895 | 29.71 ± 0.9% | 29.70 ± 1.2% | 0.94 ± 0.2% | 16.50 ± 0.3% | 3.25 ± 3.8% | 0.71 ± 1.8% | 3.84 ± 0.2% | 29.68 ± 1.1% | 1.00 | 1.00 | 1.80 | 9.14 |
| an IPv4 address | 33176 | 39.20 ± 0.2% | 39.11 ± 0.5% | 2.56 ± 0.6% | 31.73 ± 2.2% | 8.11 ± 0.7% | differs | 4.72 ± 2.1% | 39.15 ± 0.5% | 1.00 | 1.00 | 1.24 | 4.83 |
| a date and time | 32954 | 40.41 ± 2.9% | 40.44 ± 2.6% | 1.91 ± 0.5% | 24.00 ± 0.2% | 10.31 ± 0.9% | 1.30 ± 5.1% | 8.46 ± 4.7% | 40.36 ± 0.7% | 1.00 | 1.00 | 1.68 | 3.92 |
| a field path | 32606 | 33.56 ± 1.6% | 33.63 ± 1.2% | 1.34 ± 2.0% | 24.87 ± 0.2% | 3.71 ± 0.5% | differs | 3.14 ± 0.2% | 33.70 ± 1.0% | 1.00 | 1.00 | 1.35 | 9.06 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 12.78 ± 1.1% | 13.02 ± 0.3% | 12.82 ± 5.9% | 14.59 ± 1.6% | 6.85 ± 0.7% | 1.04 ± 0.3% | none | 12.99 ± 0.6% | 0.98 | 0.98 | 0.88 | 1.87 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 296.83 ± 0.2% | 297.35 ± 0.2% | 357.73 ± 0.2% | 115.11 ± 0.6% | 265.33 ± 1.1% | 703.57 ± 0.8% | 3630.93 ± 1.4% | 297.21 ± 0.9% | 1.00 | 1.00 | 2.58 | 1.12 |
| a UUID | 62 | 191.87 ± 0.1% | 191.79 ± 0.3% | 215.95 ± 0.5% | 60.45 ± 1.3% | 117.69 ± 7.0% | 253.08 ± 2.5% | 4557.02 ± 0.5% | 191.80 ± 0.3% | 1.00 | 1.00 | 3.17 | 1.63 |
| an IPv4 address | 29 | 529.97 ± 3.4% | 530.13 ± 0.4% | 749.44 ± 4.1% | 100.90 ± 0.4% | 156.09 ± 0.9% | 441.04 ± 0.4% | 8616.52 ± 1.0% | 529.72 ± 2.6% | 1.00 | 1.00 | 5.25 | 3.40 |
| a date and time | 56 | 401.19 ± 0.2% | 401.84 ± 0.2% | 513.66 ± 0.4% | 95.89 ± 0.5% | 165.99 ± 7.7% | 456.74 ± 1.7% | 4814.65 ± 1.2% | 401.10 ± 4.6% | 1.00 | 1.00 | 4.18 | 2.42 |
| a field path | 39 | 302.07 ± 0.2% | 301.98 ± 0.4% | 364.56 ± 0.0% | 105.57 ± 1.4% | 250.02 ± 1.9% | 728.79 ± 1.4% | 4743.16 ± 0.9% | 302.49 ± 0.3% | 1.00 | 1.00 | 2.86 | 1.21 |
| literal: a word | 7 | 783.91 ± 0.6% | 856.67 ± 0.5% | 1571.03 ± 0.3% | 727.31 ± 1.2% | 817.53 ± 2.1% | 1482.99 ± 0.6% | 33238.82 ± 1.7% | 785.41 ± 0.3% | 0.92 | 1.00 | 1.08 | 0.96 |
| literal: a word that is not there | 8 | 754.73 ± 0.3% | 831.30 ± 4.9% | 1475.55 ± 0.4% | 670.07 ± 4.1% | 784.10 ± 2.2% | 1377.40 ± 0.6% | 31167.59 ± 4.3% | 755.68 ± 0.1% | 0.91 | 1.00 | 1.13 | 0.96 |
| literal: one of four words | 26 | 308.44 ± 0.3% | 497.45 ± 0.3% | 676.10 ± 0.3% | 51.66 ± 0.1% | 304.73 ± 1.3% | 510.77 ± 0.5% | 15257.80 ± 1.0% | 308.50 ± 0.2% | 0.62 | 1.00 | 5.97 | 1.01 |
| literal: a word in any case | 11 | 550.37 ± 0.2% | 585.79 ± 0.3% | 875.25 ± 0.3% | 17.63 ± 0.8% | 849.35 ± 1.4% | refused | 25704.64 ± 0.9% | 550.98 ± 0.4% | 0.94 | 1.00 | 31.21 | 0.65 |
| literal: an href attribute | 12 | 422.31 ± 0.4% | 438.53 ± 0.7% | 584.17 ± 0.6% | 50.37 ± 1.0% | 624.71 ± 2.8% | 1188.97 ± 0.7% | 23951.04 ± 2.3% | 422.53 ± 0.3% | 0.96 | 1.00 | 8.38 | 0.68 |
| literal: a word, second text | 10 | 700.14 ± 0.3% | 783.52 ± 0.7% | 1333.02 ± 0.2% | 607.77 ± 1.2% | 680.80 ± 1.8% | 1200.66 ± 0.9% | 27755.90 ± 2.5% | 699.97 ± 0.2% | 0.89 | 1.00 | 1.15 | 1.03 |
| class: two capitalized words | 23 | 578.82 ± 1.3% | 635.29 ± 0.3% | 972.44 ± 5.5% | 133.90 ± 0.4% | 631.51 ± 1.1% | 1135.51 ± 0.9% | 7135.16 ± 0.9% | 579.75 ± 0.3% | 0.91 | 1.00 | 4.32 | 0.92 |
| class: a word that ends in ing | 9 | 684.33 ± 3.7% | 799.20 ± 0.3% | 1476.16 ± 0.2% | 174.04 ± 3.8% | 939.68 ± 0.8% | 1712.88 ± 0.6% | 19176.35 ± 1.2% | 683.73 ± 0.4% | 0.86 | 1.00 | 3.93 | 0.73 |
| class: a word in capitals | 16 | 633.11 ± 0.2% | 704.73 ± 4.0% | 1216.52 ± 0.2% | 180.23 ± 2.5% | 935.85 ± 0.9% | 1588.79 ± 0.6% | 9226.79 ± 1.2% | 633.60 ± 7.2% | 0.90 | 1.00 | 3.51 | 0.68 |
| class: a number | 6 | 763.11 ± 0.5% | 866.98 ± 0.2% | 1703.72 ± 0.4% | 44.40 ± 0.7% | 1736.47 ± 2.1% | 3022.37 ± 2.4% | 28426.04 ± 1.7% | 762.68 ± 4.6% | 0.88 | 1.00 | 17.19 | 0.44 |
| class: two capitalized words, second text | 23 | 578.59 ± 0.2% | 634.98 ± 0.1% | 971.46 ± 0.3% | 134.99 ± 1.4% | 628.41 ± 9.0% | 1111.76 ± 0.7% | 7158.48 ± 0.4% | 579.40 ± 0.2% | 0.91 | 1.00 | 4.29 | 0.92 |
| other: a word between two words | 13 | 679.65 ± 0.3% | 713.09 ± 0.3% | 1168.18 ± 0.4% | 183.00 ± 4.5% | 622.61 ± 3.2% | 1235.86 ± 2.0% | 16397.41 ± 2.1% | 679.83 ± 0.3% | 0.95 | 1.00 | 3.71 | 1.09 |
| other: a number before a unit, second text | 15 | 509.21 ± 0.2% | 578.33 ± 0.4% | 881.75 ± 0.1% | 41.76 ± 0.9% | 789.50 ± 1.5% | 1399.39 ± 0.6% | 16634.31 ± 2.6% | 508.65 ± 0.2% | 0.88 | 1.00 | 12.19 | 0.64 |
| other: a heading's start tag | 13 | 439.70 ± 1.5% | 449.51 ± 0.5% | 605.68 ± 1.5% | 48.52 ± 0.1% | 770.07 ± 1.2% | 1348.56 ± 0.7% | 20325.34 ± 2.8% | 439.21 ± 0.6% | 0.98 | 1.00 | 9.06 | 0.57 |
| other: a whole word | 11 | 713.57 ± 0.3% | 767.85 ± 0.2% | 1293.18 ± 0.4% | 159.17 ± 0.4% | 731.03 ± 2.3% | 1253.17 ± 0.5% | 27778.87 ± 1.3% | 713.41 ± 0.3% | 0.93 | 1.00 | 4.48 | 0.98 |
| other: a line's first word, second text | 17 | 663.28 ± 0.4% | 712.30 ± 0.3% | 1196.96 ± 0.3% | 170.09 ± 0.3% | 875.10 ± 7.4% | refused | refused | 664.58 ± 0.2% | 0.93 | 1.00 | 3.90 | 0.76 |
| other: fourteen octets before an x | 16 | 116.64 ± 1.4% | 166.06 ± 0.2% | 192.17 ± 0.1% | 18.71 ± 2.0% | 558.82 ± 2.2% | 605.13 ± 1.4% | 15302.52 ± 1.0% | 116.93 ± 0.3% | 0.70 | 1.00 | 6.24 | 0.21 |
| other: a Greek word | 8 | 529.02 ± 0.4% | 737.01 ± 0.3% | 1383.63 ± 3.8% | 61.50 ± 0.6% | 1706.47 ± 5.0% | 2850.70 ± 4.2% | refused | 529.45 ± 0.3% | 0.72 | 1.00 | 8.60 | 0.31 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 38102.06 ± 7.6% | not timed | not timed | 28335.65 ± 0.7% | 2745.76 ± 23.0% | not timed | not timed | 38218.59 ± 1.0% | | 1.00 | 1.34 | 13.88 |
| 01-literal/sherlock-casei-en | 522 | 29930.95 ± 1.9% | not timed | not timed | 8506.41 ± 0.2% | 40.41 ± 1.4% | not timed | not timed | 30190.77 ± 1.3% | | 0.99 | 3.52 | 740.72 |
| 01-literal/sherlock-ru | 724 | 34898.80 ± 0.6% | not timed | not timed | 27560.58 ± 0.5% | 1568.10 ± 7.2% | not timed | not timed | 35131.08 ± 1.3% | | 0.99 | 1.27 | 22.26 |
| 01-literal/sherlock-casei-ru | 746 | 10893.46 ± 5.4% | not timed | not timed | 6512.20 ± 0.6% | 42.80 ± 0.3% | not timed | not timed | 10904.36 ± 0.3% | | 1.00 | 1.67 | 254.54 |
| 01-literal/sherlock-zh | 30 | 39800.79 ± 3.6% | not timed | not timed | 34378.45 ± 0.3% | 1599.16 ± 1.2% | not timed | not timed | 39836.68 ± 0.5% | | 1.00 | 1.16 | 24.89 |
| 02-literal-alternate/sherlock-en | 714 | 12551.66 ± 0.4% | not timed | not timed | 9461.33 ± 0.2% | 22.44 ± 3.6% | not timed | not timed | 12566.18 ± 0.3% | | 1.00 | 1.33 | 559.29 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2247.70 ± 1.0% | not timed | not timed | 2316.87 ± 0.2% | 13.72 ± 0.4% | not timed | not timed | 2256.36 ± 1.0% | | 1.00 | 0.97 | 163.88 |
| 02-literal-alternate/sherlock-ru | 899 | 8867.79 ± 1.3% | not timed | not timed | 5080.88 ± 0.4% | 28.94 ± 7.8% | not timed | not timed | 8851.90 ± 1.0% | | 1.00 | 1.75 | 306.37 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2334.13 ± 1.4% | not timed | not timed | 1249.08 ± 0.2% | 11.72 ± 5.1% | not timed | not timed | 2333.91 ± 1.5% | | 1.00 | 1.87 | 199.12 |
| 02-literal-alternate/sherlock-zh | 207 | 16948.32 ± 0.3% | not timed | not timed | 10785.89 ± 0.5% | 41.69 ± 0.4% | not timed | not timed | 16961.04 ± 0.3% | | 1.00 | 1.57 | 406.52 |
| 03-date/ascii | 111817 | 147.00 ± 1.3% | not timed | not timed | 110.39 ± 0.3% | 0.27 ± 4.7% | not timed | not timed | 148.42 ± 1.0% | | 0.99 | 1.33 | 542.88 |
| 04-ruff-noqa/real | 84 | 568.65 ± 1.5% | not timed | not timed | 565.69 ± 7.1% | 25.47 ± 2.4% | not timed | not timed | 567.37 ± 2.0% | | 1.00 | 1.01 | 22.32 |
| 04-ruff-noqa/tweaked | 44 | 889.14 ± 1.3% | not timed | not timed | 568.17 ± 1.4% | 366.85 ± 3.1% | not timed | not timed | 892.76 ± 1.1% | | 1.00 | 1.56 | 2.42 |
| 05-lexer-veryl/single | 124800 | 5.36 ± 3.2% | not timed | not timed | 5.73 ± 0.2% | 0.27 ± 7.5% | not timed | not timed | 5.33 ± 4.4% | | 1.00 | 0.94 | 19.69 |
| 06-cloud-flare-redos/original | 107 | 527.11 ± 0.5% | not timed | not timed | 262.35 ± 0.4% | 32.18 ± 9.2% | not timed | not timed | 527.20 ± 0.2% | | 1.00 | 2.01 | 16.38 |
| 06-cloud-flare-redos/simplified-short | 102 | 456.68 ± 3.1% | not timed | not timed | 267.85 ± 3.4% | 35.20 ± 0.3% | not timed | not timed | 456.51 ± 0.2% | | 1.00 | 1.70 | 12.98 |
| 06-cloud-flare-redos/simplified-long | 10000 | 613.91 ± 0.1% | not timed | not timed | 280.13 ± 3.3% | 37.39 ± 1.6% | not timed | not timed | 613.64 ± 0.1% | | 1.00 | 2.19 | 16.42 |
| 07-unicode-character-data/parse-line | 558784 | 255.17 ± 2.0% | not timed | not timed | 207.61 ± 0.3% | 53.43 ± 7.2% | not timed | not timed | 255.15 ± 1.3% | | 1.00 | 1.23 | 4.78 |
| 08-words/all-english | 56691 | 137.02 ± 1.1% | not timed | not timed | 93.28 ± 0.3% | 14.19 ± 9.1% | not timed | not timed | 137.68 ± 0.8% | | 1.00 | 1.47 | 9.66 |
| 08-words/long-english | 839 | 655.10 ± 0.3% | not timed | not timed | 625.60 ± 0.2% | 38.23 ± 12.7% | not timed | not timed | 654.50 ± 0.4% | | 1.00 | 1.05 | 17.13 |
| 09-aws-keys/full | 0 | 1089.31 ± 1.9% | not timed | not timed | 575.78 ± 0.2% | 82.41 ± 4.4% | not timed | not timed | 1088.46 ± 3.0% | | 1.00 | 1.89 | 13.22 |
| 09-aws-keys/quick | 0 | 1121.98 ± 0.8% | not timed | not timed | 894.95 ± 0.5% | 410.05 ± 3.4% | not timed | not timed | 1117.32 ± 1.8% | | 1.00 | 1.25 | 2.74 |
| 10-bounded-repeat/letters-en | 1833 | 601.55 ± 0.6% | not timed | not timed | 550.86 ± 2.5% | 24.27 ± 0.3% | not timed | not timed | 600.55 ± 1.0% | | 1.00 | 1.09 | 24.79 |
| 10-bounded-repeat/letters-ru | 3475 | 529.95 ± 1.0% | not timed | not timed | 494.78 ± 0.5% | 26.20 ± 17.6% | not timed | not timed | 528.40 ± 2.9% | | 1.00 | 1.07 | 20.23 |
| 10-bounded-repeat/context | 53 | 120.02 ± 3.1% | not timed | not timed | 72.18 ± 1.0% | 24.35 ± 0.2% | not timed | not timed | 122.06 ± 2.6% | | 0.98 | 1.66 | 4.93 |
| 10-bounded-repeat/capitals | 11 | 669.40 ± 7.9% | not timed | not timed | 639.83 ± 0.4% | 44.58 ± 0.6% | not timed | not timed | 669.60 ± 7.9% | | 1.00 | 1.05 | 15.02 |
| 11-unstructured-to-json/extract | 600 | 86.37 ± 0.6% | not timed | not timed | 80.72 ± 0.2% | 63.68 ± 0.2% | not timed | not timed | 86.50 ± 0.8% | | 1.00 | 1.07 | 1.36 |
| 12-dictionary/single | 1 | 570.32 ± 1.7% | not timed | not timed | 550.20 ± 0.1% | 0.52 ± 0.2% | not timed | not timed | 570.26 ± 1.6% | | 1.00 | 1.04 | 1094.55 |
| 14-quadratic/1x | 100 | 31.11 ± 0.6% | not timed | not timed | 13.54 ± 3.5% | 1.23 ± 1.9% | not timed | not timed | 30.98 ± 1.7% | | 1.00 | 2.30 | 25.20 |
| 14-quadratic/2x | 200 | 28.19 ± 1.1% | not timed | not timed | 6.62 ± 3.2% | 0.69 ± 0.9% | not timed | not timed | 28.16 ± 1.5% | | 1.00 | 4.26 | 40.69 |
| 14-quadratic/10x | 1000 | 14.45 ± 1.2% | not timed | not timed | 1.30 ± 0.1% | 0.15 ± 1.0% | not timed | not timed | 14.48 ± 0.3% | | 1.00 | 11.16 | 94.53 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.40 ± 0.2% | not timed | not timed | 0.45 ± 6.5% | 0.66 ± 1.6% | not timed | not timed | 1.40 ± 0.2% | | 1.00 | 3.12 | 2.13 |
| 04-ruff-noqa/compile-real | 1 | 142.63 ± 0.5% | not timed | not timed | 15.75 ± 1.1% | 175.50 ± 6.7% | not timed | not timed | 142.54 ± 0.7% | | 1.00 | 9.06 | 0.81 |
| 05-lexer-veryl/compile-single | 1 | 18.50 ± 0.7% | not timed | not timed | 3.04 ± 4.6% | 7.79 ± 2.3% | not timed | not timed | 18.46 ± 0.4% | | 1.00 | 6.09 | 2.38 |
| 07-unicode-character-data/compile | 1 | 152.21 ± 0.4% | not timed | not timed | 32.77 ± 0.5% | 43.79 ± 4.1% | not timed | not timed | 151.86 ± 1.8% | | 1.00 | 4.64 | 3.48 |
| 09-aws-keys/compile-full | 1 | 58.93 ± 0.4% | not timed | not timed | 9.06 ± 6.1% | 28.05 ± 0.5% | not timed | not timed | 58.63 ± 4.9% | | 1.01 | 6.50 | 2.10 |
| 09-aws-keys/compile-quick | 1 | 223.99 ± 0.8% | not timed | not timed | 60.13 ± 0.7% | 163.36 ± 2.6% | not timed | not timed | 224.07 ± 1.0% | | 1.00 | 3.72 | 1.37 |
| 10-bounded-repeat/compile-context | 1 | 62.09 ± 5.2% | not timed | not timed | 14.62 ± 0.2% | 20.21 ± 4.7% | not timed | not timed | 61.63 ± 0.3% | | 1.01 | 4.25 | 3.07 |
| 10-bounded-repeat/compile-capitals | 1 | 87.00 ± 0.2% | not timed | not timed | 10.85 ± 0.4% | 29.44 ± 1.2% | not timed | not timed | 86.19 ± 1.0% | | 1.01 | 8.02 | 2.95 |
| 11-unstructured-to-json/compile | 1 | 230.12 ± 1.1% | not timed | not timed | 48.74 ± 0.3% | 82.59 ± 3.9% | not timed | not timed | 231.29 ± 0.2% | | 0.99 | 4.72 | 2.79 |
| 12-dictionary/compile-single | 1 | 0.37 ± 4.2% | not timed | not timed | 0.08 ± 9.8% | 0.11 ± 17.4% | not timed | not timed | 0.37 ± 1.5% | | 0.99 | 4.63 | 3.23 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.20 ± 3.5% | not timed | not timed | 7.80 ± 0.5% | 0.77 ± 12.7% | not timed | not timed | 7.20 ± 2.9% | | 1.00 | 0.92 | 9.35 |
| dictionary/search/english-10 | 690 | 426.56 ± 6.6% | not timed | not timed | 130.85 ± 1.4% | 0.01 ± 0.4% | not timed | not timed | 424.29 ± 6.9% | | 1.01 | 3.26 | 67821.13 |
| dictionary/search/english-15 | 15 | 573.73 ± 1.6% | not timed | not timed | 550.29 ± 0.3% | 0.48 ± 4.9% | not timed | not timed | 573.91 ± 1.5% | | 1.00 | 1.04 | 1193.27 |
| folly/awyer-inn-busted | 1 | 23573.97 ± 0.2% | not timed | not timed | 135.64 ± 1.7% | 56.22 ± 0.6% | not timed | not timed | 23599.40 ± 0.5% | | 1.00 | 173.80 | 419.33 |
| folly/literal-never-match-rare | 0 | 28689.33 ± 0.7% | not timed | not timed | 26639.61 ± 0.1% | 28731.08 ± 2.2% | not timed | not timed | 28678.01 ± 0.6% | | 1.00 | 1.08 | 1.00 |
| folly/literal-never-match-frequent | 0 | 18379.08 ± 1.5% | not timed | not timed | 26529.54 ± 0.5% | 2579.01 ± 0.5% | not timed | not timed | 18351.37 ± 3.6% | | 1.00 | 0.69 | 7.13 |
| folly/literal-never-match-tricksy | 1 | 24008.15 ± 4.1% | not timed | not timed | 5573.73 ± 22.9% | 1628.95 ± 0.1% | not timed | not timed | 23997.18 ± 2.1% | | 1.00 | 4.31 | 14.74 |
| grep/every-line | 239963 | 1482.29 ± 0.7% | not timed | not timed | 939.72 ± 2.6% | 411.47 ± 17.1% | not timed | not timed | 1489.05 ± 5.0% | | 1.00 | 1.58 | 3.60 |
| grep/long-words-ascii | 5073 | 631.40 ± 0.1% | not timed | not timed | 518.64 ± 1.7% | 53.14 ± 7.6% | not timed | not timed | 632.66 ± 3.3% | | 1.00 | 1.22 | 11.88 |
| imported/leipzig/twain | 811 | 27408.47 ± 2.1% | not timed | not timed | 25882.51 ± 0.3% | 12382.78 ± 9.7% | not timed | not timed | 27365.90 ± 4.1% | | 1.00 | 1.06 | 2.21 |
| imported/leipzig/twain-insensitive | 965 | 13620.74 ± 2.5% | not timed | not timed | 7292.69 ± 0.2% | 53.77 ± 0.2% | not timed | not timed | 13625.77 ± 4.9% | | 1.00 | 1.87 | 253.30 |
| imported/leipzig/shing | 1540 | 19779.37 ± 2.9% | not timed | not timed | 17542.33 ± 0.3% | 41.80 ± 0.2% | not timed | not timed | 20168.40 ± 3.5% | | 0.98 | 1.13 | 473.19 |
| imported/leipzig/huck-saw | 262 | 17638.23 ± 5.4% | not timed | not timed | 15377.48 ± 0.3% | 42.57 ± 1.2% | not timed | not timed | 18687.39 ± 6.6% | | 0.94 | 1.15 | 414.36 |
| imported/leipzig/word-ending-nn | 262 | 639.04 ± 0.1% | not timed | not timed | 633.49 ± 0.6% | 30.12 ± 1.0% | not timed | not timed | 639.41 ± 0.2% | | 1.00 | 1.01 | 21.21 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9925.62 ± 2.4% | not timed | not timed | 4253.39 ± 5.9% | 12.59 ± 0.2% | not timed | not timed | 10116.63 ± 2.4% | | 0.98 | 2.33 | 788.56 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 15931.44 ± 4.6% | not timed | not timed | 14288.31 ± 0.5% | 22.84 ± 1.1% | not timed | not timed | 16479.40 ± 4.9% | | 0.97 | 1.11 | 697.62 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5707.56 ± 2.0% | not timed | not timed | 953.77 ± 0.3% | 13.74 ± 0.8% | not timed | not timed | 5718.01 ± 3.8% | | 1.00 | 5.98 | 415.38 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 14206.87 ± 4.7% | not timed | not timed | 636.06 ± 0.7% | 14.42 ± 1.0% | not timed | not timed | 14411.22 ± 4.0% | | 0.99 | 22.34 | 985.18 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 13608.90 ± 5.1% | not timed | not timed | 635.23 ± 0.4% | 12.21 ± 0.4% | not timed | not timed | 13842.23 ± 4.6% | | 0.98 | 21.42 | 1114.58 |
| imported/leipzig/tom-river | 2 | 10836.99 ± 3.8% | not timed | not timed | 11834.20 ± 0.3% | 40.99 ± 1.3% | not timed | not timed | 11168.84 ± 3.9% | | 0.97 | 0.92 | 264.41 |
| imported/leipzig/ing | 78424 | 625.20 ± 0.6% | not timed | not timed | 586.00 ± 0.4% | 33.40 ± 4.6% | not timed | not timed | 625.98 ± 0.9% | | 1.00 | 1.07 | 18.72 |
| imported/leipzig/ing-whitespace | 55248 | 1859.63 ± 2.1% | not timed | not timed | 2315.64 ± 1.2% | 24.63 ± 2.1% | not timed | not timed | 1861.66 ± 2.1% | | 1.00 | 0.80 | 75.50 |
| imported/leipzig/awyer-inn | 209 | 8967.46 ± 3.9% | not timed | not timed | 7137.21 ± 0.4% | 27.77 ± 3.8% | not timed | not timed | 9228.18 ± 2.8% | | 0.97 | 1.26 | 322.97 |
| imported/leipzig/quotes-bounded | 8886 | 2150.47 ± 4.4% | not timed | not timed | 3417.74 ± 0.4% | 44.40 ± 0.4% | not timed | not timed | 2231.20 ± 5.7% | | 0.96 | 0.63 | 48.43 |
| imported/leipzig/non-ascii-alternate | 2 | 22412.52 ± 2.5% | not timed | not timed | 15970.96 ± 0.2% | 64.86 ± 0.5% | not timed | not timed | 22866.48 ± 2.4% | | 0.98 | 1.40 | 345.56 |
| imported/leipzig/math-symbols | 69 | 2000.03 ± 26.5% | not timed | not timed | 636.51 ± 1.1% | 44.84 ± 1.4% | not timed | not timed | 2196.34 ± 22.6% | | 0.91 | 3.14 | 44.60 |
| imported/leipzig/bounded-strings-ending-z | 0 | 642.58 ± 1.2% | not timed | not timed | 631.29 ± 0.4% | 30.46 ± 1.1% | not timed | not timed | 642.98 ± 0.2% | | 1.00 | 1.02 | 21.09 |
| imported/lh3lh3-reb/uri | 17549 | 1073.14 ± 0.6% | not timed | not timed | 1007.08 ± 2.0% | 34.35 ± 2.0% | not timed | not timed | 1073.57 ± 1.3% | | 1.00 | 1.07 | 31.24 |
| imported/lh3lh3-reb/email | 15057 | 1324.00 ± 0.9% | not timed | not timed | 1075.38 ± 2.5% | 37.67 ± 2.7% | not timed | not timed | 1317.89 ± 1.1% | | 1.00 | 1.23 | 35.15 |
| imported/lh3lh3-reb/date | 668 | 1070.62 ± 1.0% | not timed | not timed | 968.98 ± 1.2% | 60.12 ± 5.0% | not timed | not timed | 1075.37 ± 1.0% | | 1.00 | 1.10 | 17.81 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 814.90 ± 2.6% | not timed | not timed | 478.62 ± 0.1% | 19.02 ± 1.4% | not timed | not timed | 819.47 ± 1.9% | | 0.99 | 1.70 | 42.85 |
| imported/mariomka/email | 92 | 21952.52 ± 1.0% | not timed | not timed | 26187.15 ± 0.9% | 39.15 ± 2.9% | not timed | not timed | 22058.32 ± 1.3% | | 1.00 | 0.84 | 560.77 |
| imported/mariomka/uri | 5301 | 6313.34 ± 6.7% | not timed | not timed | 7169.01 ± 0.1% | 39.44 ± 0.7% | not timed | not timed | 6326.38 ± 1.0% | | 1.00 | 0.88 | 160.07 |
| imported/mariomka/ip | 5 | 2472.94 ± 2.6% | not timed | not timed | 2447.83 ± 0.5% | 26.47 ± 2.1% | not timed | not timed | 2482.99 ± 3.0% | | 1.00 | 1.01 | 93.43 |
| imported/rsc/no-exponential | 0 | 979.67 ± 1.4% | not timed | not timed | 646.50 ± 0.7% | 31.33 ± 0.6% | not timed | not timed | 976.71 ± 1.1% | | 1.00 | 1.52 | 31.27 |
| imported/rsc/literal | 1 | 2988.69 ± 13.6% | not timed | not timed | 2764.27 ± 0.8% | 250.35 ± 11.3% | not timed | not timed | 2999.27 ± 4.9% | | 1.00 | 1.08 | 11.94 |
| imported/rsc/not-literal | 2 | 1228.75 ± 7.0% | not timed | not timed | 1441.22 ± 0.5% | 64.36 ± 12.8% | not timed | not timed | 1231.69 ± 0.6% | | 1.00 | 0.85 | 19.09 |
| imported/rsc/match-class | 1 | 2444.36 ± 12.7% | not timed | not timed | 2860.18 ± 0.3% | 75.85 ± 8.3% | not timed | not timed | 2448.81 ± 0.6% | | 1.00 | 0.85 | 32.23 |
| imported/rsc/match-class-in-range | 1 | 2441.90 ± 6.1% | not timed | not timed | 4393.32 ± 14.8% | 78.56 ± 14.2% | not timed | not timed | 2443.86 ± 2.1% | | 1.00 | 0.56 | 31.08 |
| imported/rsc/match-class-unicode | 1 | 640.28 ± 3.2% | not timed | not timed | 597.90 ± 0.1% | 84.29 ± 1.1% | not timed | not timed | 640.82 ± 0.2% | | 1.00 | 1.07 | 7.60 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1624.37 ± 2.5% | not timed | not timed | 1479.53 ± 1.2% | 427.81 ± 2.6% | not timed | not timed | 1627.87 ± 2.2% | | 1.00 | 1.10 | 3.80 |
| imported/rsc/anchored-literal-long-non-match | 0 | 24691.85 ± 4.3% | not timed | not timed | 22284.54 ± 0.4% | 6307.79 ± 2.2% | not timed | not timed | 24209.17 ± 4.8% | | 1.02 | 1.11 | 3.91 |
| imported/rsc/anchored-literal-short-match | 4 | 887.56 ± 6.8% | not timed | not timed | 1016.79 ± 14.9% | 110.26 ± 4.5% | not timed | not timed | 892.85 ± 1.9% | | 0.99 | 0.87 | 8.05 |
| imported/rsc/anchored-literal-long-match | 4 | 13100.92 ± 8.7% | not timed | not timed | 15268.11 ± 14.2% | 1663.00 ± 3.7% | not timed | not timed | 13384.53 ± 2.7% | | 0.98 | 0.86 | 7.88 |
| imported/rsc/one-pass-short | 17 | 686.62 ± 3.9% | not timed | not timed | 485.05 ± 13.5% | 43.58 ± 8.5% | not timed | not timed | 692.94 ± 5.5% | | 0.99 | 1.42 | 15.75 |
| imported/rsc/one-pass-short-not | 17 | 469.38 ± 2.3% | not timed | not timed | 449.01 ± 0.4% | 37.18 ± 18.8% | not timed | not timed | 468.71 ± 6.7% | | 1.00 | 1.05 | 12.62 |
| imported/rsc/one-pass-long-prefix | 26 | 666.26 ± 1.5% | not timed | not timed | 553.56 ± 8.9% | 133.98 ± 5.6% | not timed | not timed | 673.72 ± 5.1% | | 0.99 | 1.20 | 4.97 |
| imported/rsc/one-pass-long-prefix-not | 26 | 673.15 ± 6.3% | not timed | not timed | 553.99 ± 0.4% | 97.98 ± 13.4% | not timed | not timed | 674.13 ± 2.1% | | 1.00 | 1.22 | 6.87 |
| imported/rsc/long-needle1 | 31 | 41418.74 ± 0.2% | not timed | not timed | 36723.85 ± 4.0% | 4.83 ± 0.9% | not timed | not timed | 41423.97 ± 1.5% | | 1.00 | 1.13 | 8574.08 |
| imported/rsc/long-needle2 | 31 | 41174.92 ± 0.3% | not timed | not timed | 258.64 ± 15.1% | 4.78 ± 0.7% | not timed | not timed | 41166.30 ± 4.7% | | 1.00 | 159.20 | 8618.12 |
| imported/rsc/easy0-32 | 26 | 2340.71 ± 2.7% | not timed | not timed | 2654.43 ± 0.4% | 191.24 ± 12.5% | not timed | not timed | 2342.25 ± 3.2% | | 1.00 | 0.88 | 12.24 |
| imported/rsc/easy0-1k | 26 | 23227.91 ± 2.0% | not timed | not timed | 19119.72 ± 0.4% | 3133.88 ± 10.0% | not timed | not timed | 23308.53 ± 7.4% | | 1.00 | 1.21 | 7.41 |
| imported/rsc/easy0-32k | 26 | 53260.44 ± 1.7% | not timed | not timed | 39669.58 ± 0.2% | 26603.60 ± 41.1% | not timed | not timed | 53296.96 ± 0.2% | | 1.00 | 1.34 | 2.00 |
| imported/rsc/easy0-1mb | 26 | 48381.24 ± 5.2% | not timed | not timed | 35535.12 ± 0.2% | 56573.44 ± 0.2% | not timed | not timed | 48421.60 ± 5.3% | | 1.00 | 1.36 | 0.86 |
| imported/rsc/easy1-32 | 19 | 1323.57 ± 2.5% | not timed | not timed | 1380.57 ± 0.1% | 186.08 ± 15.9% | not timed | not timed | 1320.83 ± 6.0% | | 1.00 | 0.96 | 7.11 |
| imported/rsc/easy1-1k | 19 | 27340.11 ± 10.0% | not timed | not timed | 28180.37 ± 0.3% | 3181.38 ± 33.2% | not timed | not timed | 27304.33 ± 0.7% | | 1.00 | 0.97 | 8.59 |
| imported/rsc/easy1-32k | 19 | 858632.99 ± 1.9% | not timed | not timed | 886950.40 ± 0.8% | 29380.01 ± 38.3% | not timed | not timed | 859165.16 ± 9.8% | | 1.00 | 0.97 | 29.23 |
| imported/rsc/easy1-1mb | 19 | 27449314.10 ± 0.9% | not timed | not timed | 28342597.00 ± 0.3% | 58698.86 ± 0.2% | not timed | not timed | 27461578.20 ± 0.4% | | 1.00 | 0.97 | 467.63 |
| imported/rsc/medium-32 | 27 | 1230.62 ± 1.0% | not timed | not timed | 1266.15 ± 0.6% | 95.13 ± 9.5% | not timed | not timed | 1215.55 ± 8.1% | | 1.01 | 0.97 | 12.94 |
| imported/rsc/medium-1k | 27 | 21841.41 ± 1.6% | not timed | not timed | 22423.43 ± 0.1% | 97.81 ± 3.2% | not timed | not timed | 21693.74 ± 3.1% | | 1.01 | 0.97 | 223.30 |
| imported/rsc/medium-32k | 27 | 683572.42 ± 1.5% | not timed | not timed | 704438.59 ± 0.3% | 64.99 ± 0.9% | not timed | not timed | 681101.23 ± 2.7% | | 1.00 | 0.97 | 10518.01 |
| imported/rsc/medium-1mb | 27 | 21782888.03 ± 1.1% | not timed | not timed | 22479309.33 ± 2.4% | 66.16 ± 0.4% | not timed | not timed | 21768277.72 ± 1.4% | | 1.00 | 0.97 | 329236.69 |
| imported/rsc/hard-32 | 58 | 493.84 ± 2.7% | not timed | not timed | 482.83 ± 0.4% | 65.02 ± 11.1% | not timed | not timed | 572.24 ± 0.5% | | 0.86 | 1.02 | 7.60 |
| imported/rsc/hard-1k | 27 | 16724.52 ± 0.4% | not timed | not timed | 19338.05 ± 0.2% | 53.23 ± 0.4% | not timed | not timed | 20312.68 ± 2.0% | | 0.82 | 0.86 | 314.17 |
| imported/rsc/hard-32k | 27 | 522990.10 ± 0.4% | not timed | not timed | 613852.71 ± 0.1% | 39.30 ± 0.6% | not timed | not timed | 633114.50 ± 14.0% | | 0.83 | 0.85 | 13306.03 |
| imported/rsc/hard-1mb | 51 | 9425672.44 ± 2.4% | not timed | not timed | 8714715.69 ± 0.4% | 39.87 ± 0.5% | not timed | not timed | 10233064.21 ± 5.0% | | 0.92 | 1.08 | 236421.58 |
| imported/rsc/reallyhard0-32 | 58 | 334.83 ± 3.1% | not timed | not timed | 293.11 ± 0.9% | 65.83 ± 12.5% | not timed | not timed | 334.65 ± 1.7% | | 1.00 | 1.14 | 5.09 |
| imported/rsc/reallyhard0-1k | 27 | 631.84 ± 0.3% | not timed | not timed | 626.26 ± 1.6% | 53.20 ± 0.3% | not timed | not timed | 632.20 ± 0.2% | | 1.00 | 1.01 | 11.88 |
| imported/rsc/reallyhard0-32k | 27 | 641.65 ± 0.2% | not timed | not timed | 642.93 ± 0.2% | 39.55 ± 0.2% | not timed | not timed | 641.57 ± 1.1% | | 1.00 | 1.00 | 16.22 |
| imported/rsc/reallyhard0-1mb | 51 | 641.66 ± 0.2% | not timed | not timed | 644.08 ± 0.2% | 39.76 ± 8.1% | not timed | not timed | 642.11 ± 0.2% | | 1.00 | 1.00 | 16.14 |
| imported/rsc/reallyreallyhard0-32 | 47 | 392.70 ± 1.6% | not timed | not timed | 264.99 ± 5.4% | 75.77 ± 8.5% | not timed | not timed | 393.29 ± 3.9% | | 1.00 | 1.48 | 5.18 |
| imported/rsc/reallyreallyhard0-1k | 16 | 9432.56 ± 0.2% | not timed | not timed | 9339.14 ± 2.7% | 41.25 ± 1.1% | not timed | not timed | 9444.73 ± 0.2% | | 1.00 | 1.01 | 228.64 |
| imported/rsc/reallyreallyhard0-32k | 16 | 48187.47 ± 0.1% | not timed | not timed | 37184.11 ± 0.9% | 30.75 ± 0.5% | not timed | not timed | 48183.51 ± 0.2% | | 1.00 | 1.30 | 1566.94 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 41320.60 ± 0.3% | not timed | not timed | 35260.27 ± 0.1% | 30.88 ± 0.4% | not timed | not timed | 41345.76 ± 0.4% | | 1.00 | 1.17 | 1338.11 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 375.82 ± 2.6% | not timed | not timed | 248.40 ± 2.5% | 76.44 ± 16.5% | not timed | not timed | 381.64 ± 1.5% | | 0.98 | 1.51 | 4.92 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 7400.52 ± 0.2% | not timed | not timed | 9065.38 ± 1.6% | 41.40 ± 0.9% | not timed | not timed | 7413.51 ± 0.4% | | 1.00 | 0.82 | 178.74 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 46238.24 ± 0.1% | not timed | not timed | 36918.30 ± 0.6% | 30.66 ± 1.7% | not timed | not timed | 46249.86 ± 0.5% | | 1.00 | 1.25 | 1508.12 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 41090.09 ± 0.5% | not timed | not timed | 35262.13 ± 0.1% | 30.85 ± 0.8% | not timed | not timed | 41112.99 ± 0.2% | | 1.00 | 1.17 | 1332.06 |
| imported/sherlock/name-sherlock | 776 | 34807.01 ± 2.2% | not timed | not timed | 32537.50 ± 0.4% | 11909.17 ± 5.6% | not timed | not timed | 35522.82 ± 2.1% | | 0.98 | 1.07 | 2.92 |
| imported/sherlock/name-holmes | 2766 | 23523.74 ± 8.7% | not timed | not timed | 23324.70 ± 0.7% | 4047.75 ± 5.3% | not timed | not timed | 24066.55 ± 7.4% | | 0.98 | 1.01 | 5.81 |
| imported/sherlock/name-sherlock-holmes | 1365 | 35540.38 ± 6.6% | not timed | not timed | 31990.39 ± 0.2% | 10656.97 ± 15.3% | not timed | not timed | 35611.99 ± 2.0% | | 1.00 | 1.11 | 3.33 |
| imported/sherlock/name-sherlock-casei | 816 | 31121.55 ± 0.2% | not timed | not timed | 10224.93 ± 4.9% | 40.45 ± 0.7% | not timed | not timed | 31156.25 ± 0.6% | | 1.00 | 3.04 | 769.33 |
| imported/sherlock/name-holmes-casei | 2802 | 19127.46 ± 6.6% | not timed | not timed | 7113.43 ± 0.1% | 54.70 ± 0.5% | not timed | not timed | 19168.96 ± 1.5% | | 1.00 | 2.69 | 349.66 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 27923.01 ± 0.3% | not timed | not timed | 9993.06 ± 0.2% | 40.43 ± 2.3% | not timed | not timed | 27960.52 ± 3.0% | | 1.00 | 2.79 | 690.59 |
| imported/sherlock/name-whitespace | 1461 | 24147.10 ± 2.8% | not timed | not timed | 25733.80 ± 0.3% | 7679.27 ± 25.7% | not timed | not timed | 24123.13 ± 2.0% | | 1.00 | 0.94 | 3.14 |
| imported/sherlock/name-alt1 | 1142 | 22584.09 ± 0.3% | not timed | not timed | 34697.94 ± 2.8% | 5236.09 ± 28.7% | not timed | not timed | 22574.94 ± 2.5% | | 1.00 | 0.65 | 4.31 |
| imported/sherlock/name-alt2 | 3542 | 14933.83 ± 0.5% | not timed | not timed | 8835.42 ± 0.2% | 41.79 ± 1.1% | not timed | not timed | 14927.68 ± 0.8% | | 1.00 | 1.69 | 357.34 |
| imported/sherlock/name-alt3 | 4507 | 10666.57 ± 1.3% | not timed | not timed | 7947.41 ± 0.5% | 13.08 ± 0.4% | not timed | not timed | 10676.08 ± 1.7% | | 1.00 | 1.34 | 815.63 |
| imported/sherlock/name-alt3-casei | 4593 | 1768.15 ± 1.6% | not timed | not timed | 1390.77 ± 0.3% | 8.16 ± 0.2% | not timed | not timed | 1741.34 ± 0.8% | | 1.02 | 1.27 | 216.60 |
| imported/sherlock/name-alt4 | 3686 | 10090.22 ± 0.2% | not timed | not timed | 8266.96 ± 0.4% | 41.41 ± 1.3% | not timed | not timed | 10096.22 ± 0.2% | | 1.00 | 1.22 | 243.65 |
| imported/sherlock/name-alt4-casei | 4254 | 4026.61 ± 4.1% | not timed | not timed | 4030.93 ± 1.1% | 23.86 ± 0.8% | not timed | not timed | 4012.68 ± 4.2% | | 1.00 | 1.00 | 168.73 |
| imported/sherlock/name-alt5 | 4028 | 12584.18 ± 0.8% | not timed | not timed | 8453.74 ± 0.1% | 28.84 ± 0.4% | not timed | not timed | 12596.78 ± 0.6% | | 1.00 | 1.49 | 436.34 |
| imported/sherlock/name-alt5-casei | 4104 | 5753.69 ± 15.7% | not timed | not timed | 3011.48 ± 0.2% | 17.45 ± 0.3% | not timed | not timed | 5835.26 ± 11.9% | | 0.99 | 1.91 | 329.77 |
| imported/sherlock/no-match-uncommon | 0 | 41518.45 ± 0.5% | not timed | not timed | 36281.38 ± 0.1% | 52928.32 ± 0.4% | not timed | not timed | 41521.30 ± 1.0% | | 1.00 | 1.14 | 0.78 |
| imported/sherlock/no-match-common | 0 | 41225.75 ± 0.3% | not timed | not timed | 36245.52 ± 1.5% | 1994.04 ± 0.5% | not timed | not timed | 41204.42 ± 0.2% | | 1.00 | 1.14 | 20.67 |
| imported/sherlock/no-match-really-common | 0 | 30644.10 ± 3.3% | not timed | not timed | 31164.81 ± 0.6% | 1994.21 ± 1.3% | not timed | not timed | 30587.94 ± 0.8% | | 1.00 | 0.98 | 15.37 |
| imported/sherlock/the-lower | 21654 | 2696.94 ± 3.6% | not timed | not timed | 2463.95 ± 0.6% | 270.17 ± 16.3% | not timed | not timed | 2717.62 ± 1.4% | | 0.99 | 1.09 | 9.98 |
| imported/sherlock/the-upper | 2223 | 18739.56 ± 2.4% | not timed | not timed | 20851.92 ± 0.6% | 3039.97 ± 19.1% | not timed | not timed | 19046.30 ± 2.3% | | 0.98 | 0.90 | 6.16 |
| imported/sherlock/the-casei | 23961 | 2502.14 ± 1.5% | not timed | not timed | 1471.33 ± 6.7% | 48.22 ± 19.3% | not timed | not timed | 2506.61 ± 0.4% | | 1.00 | 1.70 | 51.89 |
| imported/sherlock/everything-greedy | 581881 | 330.41 ± 9.8% | not timed | not timed | 200.96 ± 0.3% | 34.84 ± 12.4% | not timed | not timed | 330.38 ± 0.2% | | 1.00 | 1.64 | 9.48 |
| imported/sherlock/everything-greedy-nl | 594933 | 539.35 ± 0.1% | not timed | not timed | 257.03 ± 0.4% | 40.41 ± 4.1% | not timed | not timed | 539.37 ± 0.2% | | 1.00 | 2.10 | 13.35 |
| imported/sherlock/letters | 447175 | 70.90 ± 16.5% | not timed | not timed | 42.19 ± 0.9% | 6.05 ± 37.0% | not timed | not timed | 71.21 ± 1.4% | | 1.00 | 1.68 | 11.72 |
| imported/sherlock/letters-upper | 14180 | 474.71 ± 1.5% | not timed | not timed | 404.16 ± 0.6% | 34.06 ± 25.4% | not timed | not timed | 477.24 ± 0.4% | | 0.99 | 1.17 | 13.94 |
| imported/sherlock/letters-lower | 432995 | 72.19 ± 1.7% | not timed | not timed | 43.17 ± 1.5% | 5.43 ± 37.4% | not timed | not timed | 72.43 ± 1.1% | | 1.00 | 1.67 | 13.31 |
| imported/sherlock/words | 447639 | 130.26 ± 7.6% | not timed | not timed | 93.21 ± 0.2% | 15.01 ± 10.2% | not timed | not timed | 131.68 ± 6.4% | | 0.99 | 1.40 | 8.68 |
| imported/sherlock/before-holmes | 4073 | 13160.08 ± 0.8% | not timed | not timed | 14633.41 ± 0.9% | 28.17 ± 1.1% | not timed | not timed | 13167.23 ± 1.1% | | 1.00 | 0.90 | 467.11 |
| imported/sherlock/before-after-holmes | 2593 | 12813.87 ± 1.1% | not timed | not timed | 15849.80 ± 0.5% | 28.19 ± 0.6% | not timed | not timed | 12841.36 ± 1.5% | | 1.00 | 0.81 | 454.62 |
| imported/sherlock/holmes-cochar-watson | 150 | 8434.83 ± 0.5% | not timed | not timed | 7100.13 ± 0.2% | 41.88 ± 0.6% | not timed | not timed | 8455.54 ± 0.4% | | 1.00 | 1.19 | 201.42 |
| imported/sherlock/holmes-coword-watson | 14309 | 1325.64 ± 0.7% | not timed | not timed | 1298.76 ± 2.3% | 8.52 ± 0.1% | not timed | not timed | 1325.26 ± 0.4% | | 1.00 | 1.02 | 155.50 |
| imported/sherlock/quotes | 14437 | 1479.55 ± 0.7% | not timed | not timed | 2052.98 ± 1.4% | 40.91 ± 0.3% | not timed | not timed | 1479.63 ± 2.7% | | 1.00 | 0.72 | 36.17 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 28649.38 ± 0.2% | not timed | not timed | 27750.03 ± 5.9% | 48.32 ± 0.7% | not timed | not timed | 28623.77 ± 1.1% | | 1.00 | 1.03 | 592.95 |
| imported/sherlock/word-ending-n | 35297 | 495.18 ± 0.9% | not timed | not timed | 435.47 ± 0.5% | 28.05 ± 6.0% | not timed | not timed | 495.68 ± 0.5% | | 1.00 | 1.14 | 17.65 |
| imported/sherlock/repeated-class-negation | 2130 | 15761.50 ± 1.0% | not timed | not timed | 17870.74 ± 2.1% | 12.67 ± 0.9% | not timed | not timed | 15729.70 ± 1.6% | | 1.00 | 0.88 | 1244.07 |
| imported/sherlock/ing-suffix | 20547 | 592.37 ± 1.4% | not timed | not timed | 546.23 ± 0.3% | 33.70 ± 36.7% | not timed | not timed | 593.18 ± 0.3% | | 1.00 | 1.08 | 17.58 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1696.31 ± 1.1% | not timed | not timed | 2730.43 ± 1.6% | 24.52 ± 0.3% | not timed | not timed | 1692.56 ± 0.9% | | 1.00 | 0.62 | 69.17 |
| opt/accelerate/whole-line | 239963 | 561.54 ± 0.3% | not timed | not timed | 443.05 ± 0.6% | 111.13 ± 20.9% | not timed | not timed | 562.16 ± 3.4% | | 1.00 | 1.27 | 5.05 |
| opt/accelerate/non-dna | 16745 | 535.04 ± 0.8% | not timed | not timed | 506.79 ± 0.1% | 36.40 ± 23.1% | not timed | not timed | 535.11 ± 0.2% | | 1.00 | 1.06 | 14.70 |
| opt/backtrack/words-english | 40536 | 140.36 ± 0.7% | not timed | not timed | 124.30 ± 0.3% | 24.31 ± 17.6% | not timed | not timed | 140.28 ± 1.8% | | 1.00 | 1.13 | 5.77 |
| opt/fixed-length/too-small-ascii | 0 | 1454.55 ± 16.6% | not timed | not timed | 998.56 ± 3.1% | 139.96 ± 1.6% | not timed | not timed | 1452.06 ± 8.7% | | 1.00 | 1.46 | 10.39 |
| opt/fixed-length/too-big-ascii | 0 | 13079.20 ± 2.4% | not timed | not timed | 8079.34 ± 2.5% | 172.70 ± 1.0% | not timed | not timed | 13182.75 ± 1.2% | | 0.99 | 1.62 | 75.73 |
| opt/fixed-length/go33484-1 | 0 | 2546593.75 ± 2.1% | not timed | not timed | 1557077.62 ± 1.0% | 107684.93 ± 1.6% | not timed | not timed | 2566004.97 ± 0.9% | | 0.99 | 1.64 | 23.65 |
| opt/fixed-length/go33484-2 | 0 | 2540750.08 ± 0.7% | not timed | not timed | 1561935.53 ± 1.4% | 48710.87 ± 2.1% | not timed | not timed | 2544794.42 ± 2.3% | | 1.00 | 1.63 | 52.16 |
| opt/fixed-length/go33484-3 | 0 | 254673.71 ± 1.7% | not timed | not timed | 160068.09 ± 1.1% | 1108.25 ± 1.6% | not timed | not timed | 253706.42 ± 1.6% | | 1.00 | 1.59 | 229.80 |
| opt/literal-alt/one-pattern | 1 | 660.68 ± 1.1% | not timed | not timed | 656.15 ± 0.1% | 0.51 ± 0.3% | not timed | not timed | 660.61 ± 0.9% | | 1.00 | 1.01 | 1304.05 |
| opt/onepass/fn-predicate | 916 | 467.77 ± 1.3% | not timed | not timed | 443.55 ± 0.7% | 229.82 ± 15.8% | not timed | not timed | 470.41 ± 0.6% | | 0.99 | 1.05 | 2.04 |
| opt/onepass/first-three-words-english | 35128 | 192.52 ± 1.4% | not timed | not timed | 245.49 ± 0.2% | 94.35 ± 16.2% | not timed | not timed | 193.25 ± 1.3% | | 1.00 | 0.78 | 2.04 |
| opt/prefilter/literal-english | 1 | 40747.35 ± 0.2% | not timed | not timed | 35408.44 ± 1.0% | 24514.91 ± 0.6% | not timed | not timed | 40813.86 ± 0.1% | | 1.00 | 1.15 | 1.66 |
| opt/prefilter/literal-casei-english | 1 | 31450.00 ± 0.5% | not timed | not timed | 11889.11 ± 0.1% | 40.95 ± 0.2% | not timed | not timed | 31432.50 ± 0.5% | | 1.00 | 2.65 | 767.95 |
| opt/prefilter/literal-russian | 1 | 41914.56 ± 0.2% | not timed | not timed | 35650.83 ± 0.6% | 2304.56 ± 3.2% | not timed | not timed | 41932.89 ± 0.2% | | 1.00 | 1.18 | 18.19 |
| opt/prefilter/literal-casei-russian | 1 | 23762.52 ± 0.6% | not timed | not timed | 9011.90 ± 0.4% | 42.66 ± 4.9% | not timed | not timed | 23788.52 ± 0.2% | | 1.00 | 2.64 | 556.99 |
| opt/prefilter/rust-functions | 948 | 12744.40 ± 1.1% | not timed | not timed | 11296.51 ± 0.5% | 2111.78 ± 1.3% | not timed | not timed | 12734.83 ± 5.2% | | 1.00 | 1.13 | 6.03 |
| opt/reverse-anchored/word-end | 1 | 40211978.11 ± 0.3% | not timed | not timed | 37789536.86 ± 0.2% | 64.47 ± 0.7% | not timed | not timed | 40346479.14 ± 0.8% | | 1.00 | 1.06 | 623761.77 |
| opt/reverse-inner/holmes | 2593 | 12830.75 ± 5.7% | not timed | not timed | 15810.94 ± 0.3% | 28.13 ± 1.0% | not timed | not timed | 12830.34 ± 1.0% | | 1.00 | 0.81 | 456.05 |
| opt/reverse-inner/email | 47 | 28781.35 ± 0.9% | not timed | not timed | 29270.84 ± 0.5% | 38.67 ± 0.4% | not timed | not timed | 28891.29 ± 1.1% | | 1.00 | 0.98 | 744.27 |
| opt/reverse-inner/factored-prefix | 3542 | 632.07 ± 0.4% | not timed | not timed | 626.17 ± 1.3% | 15.10 ± 0.3% | not timed | not timed | 632.21 ± 0.1% | | 1.00 | 1.01 | 41.85 |
| opt/reverse-inner/no-quadratic-backward | 0 | 23107.45 ± 0.1% | not timed | not timed | 644.01 ± 0.1% | 103.46 ± 0.5% | not timed | not timed | 23118.07 ± 0.8% | | 1.00 | 35.88 | 223.34 |
| opt/reverse-inner/no-quadratic-forward | 0 | 749.20 ± 1.9% | not timed | not timed | 296.94 ± 0.2% | 35.03 ± 0.7% | not timed | not timed | 749.71 ± 2.1% | | 1.00 | 2.52 | 21.39 |
| opt/reverse-suffix/holmes | 4073 | 13143.92 ± 1.0% | not timed | not timed | 14624.37 ± 1.4% | 28.12 ± 0.2% | not timed | not timed | 13131.31 ± 5.5% | | 1.00 | 0.90 | 467.39 |
| opt/reverse-suffix/no-quadratic | 0 | 23051.59 ± 4.8% | not timed | not timed | 643.95 ± 1.0% | 102.23 ± 0.8% | not timed | not timed | 23075.11 ± 0.2% | | 1.00 | 35.80 | 225.49 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 211.20 ± 3.4% | not timed | not timed | 225.86 ± 1.4% | 17.36 ± 10.8% | not timed | not timed | 211.22 ± 2.8% | | 1.00 | 0.94 | 12.16 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 205.36 ± 9.3% | not timed | not timed | 225.56 ± 0.4% | 19.09 ± 27.2% | not timed | not timed | 210.60 ± 0.3% | | 0.98 | 0.91 | 10.76 |
| reported/i1095-word-repetition/unicode-search | 512 | 154.32 ± 33.8% | not timed | not timed | 0.61 ± 0.4% | 132.40 ± 6.4% | not timed | not timed | 153.64 ± 34.1% | | 1.00 | 252.78 | 1.17 |
| reported/i1095-word-repetition/ascii-search | 256 | 345.36 ± 3.6% | not timed | not timed | 320.56 ± 0.2% | 119.93 ± 8.0% | not timed | not timed | 344.88 ± 0.4% | | 1.00 | 1.08 | 2.88 |
| reported/i13-subset-regex/original-ascii | 4094 | 9806.87 ± 3.2% | not timed | not timed | 4194.71 ± 2.4% | 12.43 ± 1.1% | not timed | not timed | 9963.70 ± 4.1% | | 0.98 | 2.34 | 789.28 |
| reported/i13-subset-regex/original-unicode | 4094 | 9887.49 ± 2.9% | not timed | not timed | 245.72 ± 2.4% | 12.58 ± 0.6% | not timed | not timed | 9921.82 ± 2.0% | | 1.00 | 40.24 | 785.82 |
| reported/i13-subset-regex/big-ascii | 1955 | 9315.91 ± 2.4% | not timed | not timed | 67.12 ± 2.8% | 10.91 ± 0.6% | not timed | not timed | 9362.21 ± 1.8% | | 1.00 | 138.79 | 853.73 |
| reported/i13-subset-regex/big-unicode | 1955 | 9314.55 ± 2.3% | not timed | not timed | 11.97 ± 55.2% | 10.92 ± 0.2% | not timed | not timed | 9314.65 ± 2.3% | | 1.00 | 778.29 | 853.27 |
| reported/i13-subset-regex/huge-ascii | 55 | 8751.50 ± 1.9% | not timed | not timed | 11.17 ± 0.1% | 10.18 ± 0.7% | not timed | not timed | 8762.00 ± 1.8% | | 1.00 | 783.29 | 859.65 |
| reported/i13-subset-regex/huge-unicode | 55 | 8684.08 ± 2.0% | not timed | not timed | 10.82 ± 0.3% | 10.16 ± 1.2% | not timed | not timed | 8718.31 ± 1.7% | | 1.00 | 802.74 | 854.71 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.68 ± 0.6% | not timed | not timed | 11.23 ± 0.4% | 10.15 ± 0.4% | not timed | not timed | 7.65 ± 0.7% | | 1.00 | 0.68 | 0.76 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.84 ± 1.4% | not timed | not timed | 11.23 ± 0.7% | 10.12 ± 0.5% | not timed | not timed | 7.85 ± 0.7% | | 1.00 | 0.70 | 0.77 |
| reported/i787-keywords/ascii | 5674 | 554.73 ± 2.0% | not timed | not timed | 154.58 ± 0.6% | 8.01 ± 0.7% | not timed | not timed | 555.11 ± 2.0% | | 1.00 | 3.59 | 69.29 |
| reported/i787-keywords/opt-ascii | 5674 | 554.10 ± 1.8% | not timed | not timed | 296.08 ± 0.4% | 12.78 ± 27.3% | not timed | not timed | 556.29 ± 2.8% | | 1.00 | 1.87 | 43.37 |
| slow/quadratic-regex-1x | 100 | 8.71 ± 0.3% | not timed | not timed | 6.79 ± 0.4% | 0.06 ± 0.9% | not timed | not timed | 8.71 ± 0.6% | | 1.00 | 1.28 | 134.19 |
| slow/quadratic-regex-2x | 199 | 3.87 ± 0.1% | not timed | not timed | 3.34 ± 0.2% | 0.02 ± 0.5% | not timed | not timed | 3.87 ± 0.4% | | 1.00 | 1.16 | 231.20 |
| slow/quadratic-haystack-1x | 100 | 31.22 ± 2.1% | not timed | not timed | 13.56 ± 0.2% | 1.31 ± 9.6% | not timed | not timed | 31.30 ± 2.6% | | 1.00 | 2.30 | 23.86 |
| slow/quadratic-haystack-2x | 200 | 28.41 ± 2.5% | not timed | not timed | 6.62 ± 0.2% | 0.71 ± 7.3% | not timed | not timed | 28.34 ± 0.7% | | 1.00 | 4.29 | 39.96 |
| unicode/codepoints/any-one | 1112064 | 383.50 ± 0.6% | not timed | not timed | 315.49 ± 0.5% | 17.65 ± 29.7% | not timed | not timed | 383.72 ± 0.6% | | 1.00 | 1.22 | 21.73 |
| unicode/codepoints/any-all | 4382592 | 291.10 ± 0.1% | not timed | not timed | 289.15 ± 0.8% | 146.34 ± 0.9% | not timed | not timed | 291.17 ± 0.1% | | 1.00 | 1.01 | 1.99 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.14 ± 0.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 639.68 ± 0.3% | not timed | not timed | 642.02 ± 0.2% | 182.73 ± 1.3% | not timed | not timed | 639.89 ± 0.5% | | 1.00 | 1.00 | 3.50 |
| unicode/overlapping-words/ascii | 6156 | 41.06 ± 0.4% | not timed | not timed | 52.83 ± 7.0% | 5.05 ± 2.8% | not timed | not timed | 41.14 ± 0.3% | | 1.00 | 0.78 | 8.14 |
| unicode/overlapping-words/english | 6156 | 17.03 ± 9.6% | not timed | not timed | 3.88 ± 0.1% | 2.94 ± 9.1% | not timed | not timed | 15.64 ± 0.4% | | 1.09 | 4.39 | 5.78 |
| unicode/overlapping-words/russian | 5710 | 7.22 ± 8.0% | not timed | not timed | 3.37 ± 0.2% | 7.49 ± 10.3% | not timed | not timed | 6.72 ± 0.2% | | 1.07 | 2.14 | 0.96 |
| unicode/word/boundary-any-english | 450561 | 136.35 ± 0.8% | not timed | not timed | 93.77 ± 0.6% | 13.66 ± 22.2% | not timed | not timed | 136.74 ± 0.9% | | 1.00 | 1.45 | 9.98 |
| unicode/word/boundary-long-english | 3466 | 646.21 ± 0.3% | not timed | not timed | 632.54 ± 0.7% | 38.07 ± 5.0% | not timed | not timed | 646.28 ± 0.5% | | 1.00 | 1.02 | 16.97 |
| unicode/word/around-holmes-english | 27 | 36506.44 ± 0.2% | not timed | not timed | 35206.85 ± 0.3% | 26.22 ± 0.7% | not timed | not timed | 36492.82 ± 0.5% | | 1.00 | 1.04 | 1392.27 |
| wild/bibleref/long | 874 | 606.40 ± 0.3% | not timed | not timed | 612.91 ± 0.4% | 9.49 ± 0.5% | not timed | not timed | 606.80 ± 0.2% | | 1.00 | 0.99 | 63.88 |
| wild/bibleref/short | 30 | 29.33 ± 12.8% | not timed | not timed | 38.24 ± 0.3% | 17.79 ± 10.5% | not timed | not timed | 29.26 ± 14.5% | | 1.00 | 0.77 | 1.65 |
| wild/bibleref/line | 874 | 534.31 ± 0.4% | not timed | not timed | 288.90 ± 0.3% | 10.91 ± 0.4% | not timed | not timed | 534.76 ± 0.5% | | 1.00 | 1.85 | 48.97 |
| wild/caddy/caddy | 6 | 473.11 ± 2.1% | not timed | not timed | 278.80 ± 1.1% | 93.59 ± 9.9% | not timed | not timed | 472.82 ± 17.0% | | 1.00 | 1.70 | 5.06 |
| wild/dot-star-capture/rust-src-tools | 6 | 1526.66 ± 0.7% | not timed | not timed | 354.52 ± 0.6% | 17.81 ± 1.5% | not timed | not timed | 1525.52 ± 6.0% | | 1.00 | 4.31 | 85.73 |
| wild/ruff/noqa | 84 | 571.49 ± 8.8% | not timed | not timed | 570.01 ± 0.3% | 25.67 ± 2.1% | not timed | not timed | 571.70 ± 1.0% | | 1.00 | 1.00 | 22.27 |
| wild/ruff/unnecessary-coding-comment | 16 | 1115.84 ± 1.0% | not timed | not timed | 748.28 ± 0.1% | 161.04 ± 13.7% | not timed | not timed | 1120.23 ± 0.8% | | 1.00 | 1.49 | 6.93 |
| wild/ruff/string-quote-prefix | 2972 | 1329.54 ± 7.3% | not timed | not timed | 533.95 ± 1.0% | 413.92 ± 33.0% | not timed | not timed | 1325.21 ± 3.3% | | 1.00 | 2.49 | 3.21 |
| wild/ruff/space-around-operator | 1224378 | 261.29 ± 2.0% | not timed | not timed | 248.63 ± 3.5% | 22.27 ± 1.8% | not timed | not timed | 261.58 ± 2.2% | | 1.00 | 1.05 | 11.73 |
| wild/ruff/shebang | 282 | 993.18 ± 3.2% | not timed | not timed | 439.75 ± 0.7% | 142.82 ± 13.3% | not timed | not timed | 990.31 ± 6.3% | | 1.00 | 2.26 | 6.95 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15955.80 ± 0.6% | not timed | not timed | 17369.75 ± 0.8% | 7823.48 ± 1.1% | not timed | not timed | 15985.65 ± 0.3% | | 1.00 | 0.92 | 2.04 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15305.64 ± 0.6% | not timed | not timed | 16711.87 ± 0.2% | 7184.25 ± 0.7% | not timed | not timed | 15269.49 ± 0.7% | | 1.00 | 0.92 | 2.13 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15784.39 ± 0.3% | not timed | not timed | 17311.03 ± 0.4% | 7442.31 ± 1.0% | not timed | not timed | 15817.37 ± 0.3% | | 1.00 | 0.91 | 2.12 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 14146.92 ± 2.9% | not timed | not timed | 17132.01 ± 0.3% | 7558.69 ± 15.5% | not timed | not timed | 14163.65 ± 1.8% | | 1.00 | 0.83 | 1.87 |
| wild/url/search | 234965 | 482.92 ± 1.0% | not timed | not timed | 75.53 ± 0.6% | 2.75 ± 1.3% | not timed | not timed | 482.34 ± 0.6% | | 1.00 | 6.39 | 175.88 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 72.6% | not timed | not timed | 0.01 ± 2.7% | 0.01 ± 11.3% | not timed | not timed | 0.03 ± 69.2% | | 0.99 | 3.54 | 4.34 |
| dictionary/compile/english-15 | 1 | 0.37 ± 0.9% | not timed | not timed | 0.08 ± 1.0% | 0.12 ± 5.8% | not timed | not timed | 0.37 ± 2.7% | | 1.00 | 4.39 | 3.17 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 5.2% | not timed | not timed | 0.02 ± 9.0% | 38.33 ± 20.9% | not timed | not timed | 0.24 ± 7.1% | | 0.97 | 10.57 | 0.0060 |
| reported/i1095-word-repetition/ascii-compile | 1 | 44.90 ± 18.1% | not timed | not timed | 16.41 ± 0.9% | 67.81 ± 16.3% | not timed | not timed | 44.45 ± 4.2% | | 1.01 | 2.74 | 0.66 |
| reported/i787-keywords/compile | 1 | 42.93 ± 4.3% | not timed | not timed | 2.32 ± 0.9% | 19.49 ± 21.1% | not timed | not timed | 43.21 ± 1.2% | | 0.99 | 18.52 | 2.20 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 449.84 ± 4.2% | not timed | not timed | 159.73 ± 0.5% | 713.04 ± 18.0% | not timed | not timed | 455.80 ± 4.7% | | 0.99 | 2.82 | 0.63 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 57.48 ± 9.9% | not timed | not timed | 5.04 ± 0.7% | 50.90 ± 4.4% | not timed | not timed | 59.28 ± 9.2% | | 0.97 | 11.40 | 1.13 |
| unicode/compile/one-letter | 53 | 7.59 ± 7.6% | not timed | not timed | 6.06 ± 4.9% | 71.14 ± 17.0% | not timed | not timed | 7.81 ± 5.3% | | 0.97 | 1.25 | 0.11 |
| unicode/compile/fifty-letters | 1 | 1.10 ± 22.5% | not timed | not timed | 0.13 ± 0.6% | 73.64 ± 14.5% | not timed | not timed | 1.10 ± 4.0% | | 1.00 | 8.50 | 0.0149 |
| unicode/compile/fifty-letters-ascii | 1 | 226.35 ± 12.7% | not timed | not timed | 71.90 ± 0.3% | 247.38 ± 22.2% | not timed | not timed | 228.21 ± 9.2% | | 0.99 | 3.15 | 0.91 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 472.43 ± 11.9% | not timed | not timed | 51.28 ± 0.4% | 821.02 ± 3.0% | not timed | not timed | 484.59 ± 4.0% | | 0.97 | 9.21 | 0.58 |
| unicode/compile/match-every-line-ascii | 4 | 812.17 ± 3.8% | not timed | not timed | 199.42 ± 0.2% | 809.74 ± 5.2% | not timed | not timed | 832.70 ± 10.2% | | 0.98 | 4.07 | 1.00 |
| unicode/compile/negated-class-matches-codepoint | 1 | 402.69 ± 2.9% | not timed | not timed | 53.60 ± 0.2% | 1538.28 ± 3.1% | not timed | not timed | 411.05 ± 3.8% | | 0.98 | 7.51 | 0.26 |
| wild/bibleref/compile | 3 | 6.65 ± 12.2% | not timed | not timed | 2.39 ± 0.2% | 35.60 ± 16.3% | not timed | not timed | 6.80 ± 5.2% | | 0.98 | 2.78 | 0.19 |
| wild/url/compile | 1 | 0.72 ± 8.4% | not timed | not timed | 0.18 ± 0.4% | 0.45 ± 22.5% | not timed | not timed | 0.73 ± 0.4% | | 0.99 | 3.91 | 1.59 |

