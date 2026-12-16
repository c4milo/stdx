# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 9V74 80-Core Processor |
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
| literal: a word | 217 | 49455.91 ± 0.6% | 11902.85 ± 0.7% | 34.49 ± 0.7% | 38868.59 ± 1.1% | 12224.35 ± 3.8% | 12.93 ± 0.3% | 107.51 ± 1.3% | 49466.13 ± 0.5% | 4.15 | 1.00 | 1.27 | 4.05 |
| literal: a word that is not there | 0 | 63692.26 ± 1.3% | 11099.05 ± 0.3% | 34.45 ± 10.6% | 46055.05 ± 6.3% | 43916.98 ± 1.5% | 12.81 ± 0.3% | 101.19 ± 11.4% | 63873.55 ± 0.5% | 5.74 | 1.00 | 1.38 | 1.45 |
| literal: one of four words | 661 | 15598.35 ± 0.3% | 1668.68 ± 4.0% | 18.21 ± 0.4% | 11188.21 ± 0.2% | 24.43 ± 4.6% | 4.44 ± 0.2% | 7.60 ± 2.4% | 15625.52 ± 0.7% | 9.35 | 1.00 | 1.39 | 638.42 |
| literal: a word in any case | 217 | 43222.87 ± 0.5% | 1787.22 ± 0.5% | 25.72 ± 1.3% | 11373.70 ± 0.5% | 47.16 ± 0.7% | refused | differs | 43267.66 ± 1.9% | 24.18 | 1.00 | 3.80 | 916.42 |
| literal: an href attribute | 33 | 41278.79 ± 2.0% | 616.75 ± 0.1% | 33.23 ± 0.5% | 34966.43 ± 11.0% | 2929.44 ± 6.2% | 9.70 ± 0.4% | 93.50 ± 0.8% | 41244.49 ± 0.8% | 66.93 | 1.00 | 1.18 | 14.09 |
| literal: a word, second text | 123 | 52930.24 ± 0.3% | 6351.07 ± 0.7% | 34.05 ± 0.6% | 39563.62 ± 1.7% | 11258.69 ± 6.8% | 14.51 ± 0.5% | 90.87 ± 0.3% | 53096.96 ± 0.4% | 8.33 | 1.00 | 1.34 | 4.70 |
| class: two capitalized words | 1331 | 1130.38 ± 0.4% | 612.21 ± 1.1% | 32.11 ± 0.9% | 574.45 ± 2.8% | 44.46 ± 6.8% | 11.12 ± 0.9% | 80.07 ± 1.2% | 1129.36 ± 0.4% | 1.85 | 1.00 | 1.97 | 25.42 |
| class: a word that ends in ing | 3399 | 583.02 ± 1.4% | 582.31 ± 0.9% | 21.94 ± 0.3% | 540.31 ± 0.6% | 29.88 ± 2.0% | 6.24 ± 0.1% | 20.37 ± 2.3% | 582.74 ± 0.3% | 1.00 | 1.00 | 1.08 | 19.51 |
| class: a word in capitals | 2332 | 1577.82 ± 0.2% | 616.92 ± 0.5% | 33.75 ± 0.3% | 565.51 ± 0.3% | 47.18 ± 2.5% | 12.54 ± 0.3% | 101.59 ± 0.5% | 1579.02 ± 0.7% | 2.56 | 1.00 | 2.79 | 33.44 |
| class: a number | 8288 | 3038.38 ± 1.7% | 846.28 ± 0.4% | 34.15 ± 1.0% | 1786.20 ± 0.4% | 49.33 ± 13.2% | 0.39 ± 0.9% | 75.22 ± 0.4% | 3049.71 ± 0.9% | 3.59 | 1.00 | 1.70 | 61.60 |
| class: two capitalized words, second text | 5359 | 521.72 ± 0.5% | 524.49 ± 0.3% | 28.99 ± 0.3% | 476.71 ± 0.4% | 38.78 ± 15.1% | 12.79 ± 0.7% | 74.28 ± 0.4% | 521.52 ± 0.7% | 0.99 | 1.00 | 1.09 | 13.45 |
| other: a word between two words | 6104 | 862.83 ± 0.5% | 603.70 ± 0.3% | 28.82 ± 0.9% | 814.80 ± 0.2% | 128.52 ± 7.2% | 8.58 ± 0.4% | 83.28 ± 0.4% | 859.65 ± 0.6% | 1.43 | 1.00 | 1.06 | 6.71 |
| other: a number before a unit, second text | 1481 | 10630.62 ± 0.5% | 1181.43 ± 0.6% | 32.45 ± 1.6% | 8265.70 ± 0.8% | 44.78 ± 1.7% | 13.36 ± 0.2% | 78.07 ± 0.4% | 10592.21 ± 0.7% | 9.00 | 1.00 | 1.29 | 237.37 |
| other: a heading's start tag | 110 | 24625.39 ± 0.5% | 747.95 ± 0.2% | 34.28 ± 2.4% | 2565.71 ± 3.5% | 1990.48 ± 8.4% | 11.88 ± 0.2% | 110.16 ± 16.9% | 24706.83 ± 5.3% | 32.92 | 1.00 | 9.60 | 12.37 |
| other: a whole word | 217 | 27696.08 ± 0.1% | 609.26 ± 0.1% | 33.32 ± 10.4% | 28155.70 ± 1.0% | 54.33 ± 1.3% | 11.22 ± 0.1% | 62.63 ± 0.3% | 31318.25 ± 9.0% | 45.46 | 0.88 | 0.98 | 509.81 |
| other: a line's first word, second text | 3716 | 2663.25 ± 1.5% | 598.12 ± 0.4% | 36.57 ± 0.4% | 2327.75 ± 1.3% | 69.56 ± 12.9% | refused | refused | 2997.13 ± 4.9% | 4.45 | 0.89 | 1.14 | 38.29 |
| other: fourteen octets before an x | 87 | 34963.39 ± 0.4% | 268.52 ± 0.6% | 9.29 ± 1.6% | 3548.65 ± 1.6% | 11.50 ± 4.9% | differs | 19.64 ± 9.8% | 34442.99 ± 0.5% | 130.21 | 1.02 | 9.85 | 3039.94 |
| other: a Greek word | 21815 | 568.08 ± 1.0% | 436.43 ± 0.5% | 44.55 ± 0.4% | 306.15 ± 0.3% | 56.23 ± 11.6% | differs | refused | 569.49 ± 0.4% | 1.30 | 1.00 | 1.86 | 10.10 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 32.73 ± 0.3% | 32.75 ± 0.4% | 1.13 ± 0.7% | 19.41 ± 0.1% | 2.71 ± 0.4% | differs | 4.01 ± 3.0% | 32.75 ± 0.3% | 1.00 | 1.00 | 1.69 | 12.08 |
| a UUID | 32895 | 27.57 ± 0.3% | 27.94 ± 4.1% | 0.91 ± 6.0% | 15.09 ± 1.8% | 3.03 ± 3.6% | 0.52 ± 0.4% | 3.59 ± 1.0% | 27.80 ± 0.3% | 0.99 | 0.99 | 1.83 | 9.11 |
| an IPv4 address | 33176 | 40.76 ± 0.6% | 40.95 ± 0.5% | 2.47 ± 10.6% | 28.41 ± 0.1% | 6.93 ± 1.7% | differs | 4.11 ± 0.9% | 35.17 ± 1.1% | 1.00 | 1.16 | 1.43 | 5.88 |
| a date and time | 32954 | 38.39 ± 0.1% | 38.08 ± 13.1% | 1.86 ± 0.6% | 21.63 ± 0.2% | 7.95 ± 2.8% | 0.91 ± 0.2% | 7.07 ± 2.0% | 37.14 ± 1.7% | 1.01 | 1.03 | 1.77 | 4.83 |
| a field path | 32606 | 35.38 ± 0.4% | 35.37 ± 12.6% | 1.23 ± 0.9% | 22.90 ± 0.1% | 3.46 ± 1.7% | differs | 3.01 ± 1.3% | 35.33 ± 2.4% | 1.00 | 1.00 | 1.54 | 10.23 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 10.83 ± 13.5% | 10.90 ± 1.0% | 10.88 ± 0.3% | 13.31 ± 1.3% | 5.78 ± 3.6% | 0.76 ± 0.2% | none | 10.85 ± 0.2% | 0.99 | 1.00 | 0.81 | 1.87 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 239.69 ± 0.1% | 240.05 ± 0.4% | 286.07 ± 0.3% | 103.51 ± 0.9% | 244.60 ± 1.7% | 712.50 ± 1.0% | 4851.91 ± 0.9% | 239.99 ± 0.3% | 1.00 | 1.00 | 2.32 | 0.98 |
| a UUID | 62 | 162.02 ± 0.3% | 162.27 ± 0.3% | 182.45 ± 0.2% | 58.19 ± 6.2% | 119.15 ± 1.2% | 252.01 ± 1.6% | 5226.89 ± 0.4% | 160.84 ± 4.4% | 1.00 | 1.01 | 2.78 | 1.36 |
| an IPv4 address | 29 | 449.59 ± 8.4% | 450.55 ± 0.7% | 641.06 ± 0.9% | 88.25 ± 0.4% | 149.92 ± 1.3% | 383.99 ± 2.0% | 8880.68 ± 1.3% | 451.30 ± 0.7% | 1.00 | 1.00 | 5.09 | 3.00 |
| a date and time | 56 | 335.84 ± 1.1% | 337.22 ± 0.8% | 431.12 ± 1.1% | 87.21 ± 12.4% | 160.43 ± 3.7% | 463.31 ± 7.9% | 5294.98 ± 0.7% | 335.67 ± 1.5% | 1.00 | 1.00 | 3.85 | 2.09 |
| a field path | 39 | 238.56 ± 0.2% | 238.49 ± 0.7% | 283.52 ± 0.3% | 95.65 ± 1.2% | 228.15 ± 3.1% | 719.53 ± 8.0% | 5857.10 ± 0.6% | 238.15 ± 0.3% | 1.00 | 1.00 | 2.49 | 1.05 |
| literal: a word | 7 | 671.99 ± 0.6% | 716.35 ± 1.7% | 1355.26 ± 0.6% | 629.73 ± 9.0% | 790.14 ± 3.0% | 1593.05 ± 1.9% | 34113.12 ± 0.4% | 672.47 ± 2.6% | 0.94 | 1.00 | 1.07 | 0.85 |
| literal: a word that is not there | 8 | 657.26 ± 0.5% | 703.86 ± 0.6% | 1286.22 ± 1.5% | 578.97 ± 0.7% | 763.54 ± 28.6% | 1525.43 ± 0.9% | 33118.25 ± 1.1% | 657.03 ± 0.5% | 0.93 | 1.00 | 1.14 | 0.86 |
| literal: one of four words | 26 | 262.56 ± 0.5% | 423.29 ± 0.3% | 587.28 ± 0.3% | 53.80 ± 0.9% | 286.53 ± 19.2% | 574.51 ± 2.2% | 15918.82 ± 15.3% | 262.92 ± 0.5% | 0.62 | 1.00 | 4.88 | 0.92 |
| literal: a word in any case | 11 | 474.84 ± 1.7% | 504.64 ± 0.2% | 763.24 ± 1.0% | 19.15 ± 0.3% | 818.77 ± 3.1% | refused | 21619.97 ± 14.0% | 478.91 ± 1.1% | 0.94 | 0.99 | 24.80 | 0.58 |
| literal: an href attribute | 12 | 372.18 ± 1.3% | 383.64 ± 1.6% | 518.70 ± 0.3% | 51.12 ± 0.5% | 569.03 ± 1.3% | 1160.71 ± 0.2% | 24347.14 ± 0.6% | 372.31 ± 0.1% | 0.97 | 1.00 | 7.28 | 0.65 |
| literal: a word, second text | 10 | 609.14 ± 0.1% | 664.46 ± 0.2% | 1151.75 ± 0.5% | 528.78 ± 0.8% | 654.01 ± 3.5% | 1290.48 ± 0.6% | 29914.22 ± 0.3% | 610.02 ± 0.4% | 0.92 | 1.00 | 1.15 | 0.93 |
| class: two capitalized words | 23 | 475.24 ± 0.6% | 522.25 ± 1.3% | 795.52 ± 2.2% | 120.17 ± 2.8% | 597.02 ± 14.2% | 1172.58 ± 0.7% | 7871.77 ± 0.4% | 476.07 ± 0.8% | 0.91 | 1.00 | 3.95 | 0.80 |
| class: a word that ends in ing | 9 | 567.44 ± 0.9% | 659.72 ± 1.0% | 1197.60 ± 0.4% | 150.70 ± 0.7% | 855.20 ± 1.5% | 1781.41 ± 0.9% | 19232.02 ± 0.2% | 565.55 ± 15.2% | 0.86 | 1.00 | 3.77 | 0.66 |
| class: a word in capitals | 16 | 520.65 ± 6.9% | 583.39 ± 1.4% | 1000.58 ± 0.1% | 158.87 ± 1.1% | 893.42 ± 1.9% | 1644.76 ± 0.9% | 10519.25 ± 0.9% | 521.88 ± 1.1% | 0.89 | 1.00 | 3.28 | 0.58 |
| class: a number | 6 | 636.63 ± 0.4% | 718.82 ± 0.9% | 1417.25 ± 0.8% | 47.72 ± 1.1% | 1630.79 ± 2.5% | 2893.36 ± 1.7% | 25948.40 ± 0.8% | 636.56 ± 0.5% | 0.89 | 1.00 | 13.34 | 0.39 |
| class: two capitalized words, second text | 23 | 474.90 ± 1.0% | 522.22 ± 1.6% | 791.82 ± 1.1% | 121.47 ± 4.2% | 601.98 ± 2.1% | 1242.39 ± 1.6% | 7885.64 ± 0.7% | 475.58 ± 6.0% | 0.91 | 1.00 | 3.91 | 0.79 |
| other: a word between two words | 13 | 570.94 ± 5.6% | 594.53 ± 0.2% | 968.66 ± 0.5% | 155.95 ± 0.6% | 582.54 ± 1.8% | 1250.21 ± 20.3% | 17181.06 ± 0.5% | 570.84 ± 0.6% | 0.96 | 1.00 | 3.66 | 0.98 |
| other: a number before a unit, second text | 15 | 409.91 ± 0.3% | 465.50 ± 0.2% | 688.98 ± 0.4% | 44.60 ± 0.3% | 725.27 ± 1.6% | 1371.32 ± 18.9% | 16938.09 ± 0.9% | 410.08 ± 0.1% | 0.88 | 1.00 | 9.19 | 0.57 |
| other: a heading's start tag | 13 | 381.53 ± 1.0% | 388.84 ± 0.4% | 525.24 ± 0.5% | 48.71 ± 0.6% | 705.46 ± 2.7% | 1338.58 ± 0.9% | 20722.57 ± 0.4% | 381.65 ± 1.3% | 0.98 | 1.00 | 7.83 | 0.54 |
| other: a whole word | 11 | 589.37 ± 0.3% | 623.31 ± 0.2% | 1045.82 ± 10.0% | 142.86 ± 0.3% | 680.33 ± 21.7% | 1355.30 ± 0.7% | 29408.61 ± 3.5% | 588.28 ± 7.9% | 0.95 | 1.00 | 4.13 | 0.87 |
| other: a line's first word, second text | 17 | 537.86 ± 0.7% | 579.17 ± 10.9% | 960.00 ± 5.0% | 148.92 ± 0.6% | 806.58 ± 1.5% | refused | refused | 540.14 ± 0.5% | 0.93 | 1.00 | 3.61 | 0.67 |
| other: fourteen octets before an x | 16 | 106.21 ± 1.6% | 153.16 ± 1.0% | 179.53 ± 0.4% | 18.26 ± 1.6% | 519.39 ± 2.0% | 553.63 ± 0.9% | 15693.51 ± 0.3% | 106.07 ± 1.0% | 0.69 | 1.00 | 5.82 | 0.20 |
| other: a Greek word | 8 | 429.14 ± 0.8% | 602.33 ± 0.5% | 1077.17 ± 1.8% | 63.54 ± 0.1% | 1604.05 ± 1.4% | 2764.92 ± 0.5% | refused | 430.32 ± 0.4% | 0.71 | 1.00 | 6.75 | 0.27 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 53464.47 ± 0.7% | not timed | not timed | 33594.51 ± 0.3% | 2843.81 ± 6.0% | not timed | not timed | 53423.31 ± 0.8% | | 1.00 | 1.59 | 18.80 |
| 01-literal/sherlock-casei-en | 522 | 45077.36 ± 2.2% | not timed | not timed | 8986.07 ± 0.4% | 34.02 ± 1.1% | not timed | not timed | 45110.53 ± 0.9% | | 1.00 | 5.02 | 1324.97 |
| 01-literal/sherlock-ru | 724 | 54880.68 ± 0.6% | not timed | not timed | 34474.77 ± 0.5% | 1308.31 ± 2.6% | not timed | not timed | 55025.84 ± 0.2% | | 1.00 | 1.59 | 41.95 |
| 01-literal/sherlock-casei-ru | 746 | 11938.34 ± 10.1% | not timed | not timed | 7721.33 ± 5.1% | 37.54 ± 45.2% | not timed | not timed | 11974.66 ± 0.7% | | 1.00 | 1.55 | 318.02 |
| 01-literal/sherlock-zh | 30 | 59050.12 ± 0.4% | not timed | not timed | 43004.07 ± 1.0% | 1640.78 ± 0.9% | not timed | not timed | 59326.86 ± 0.5% | | 1.00 | 1.37 | 35.99 |
| 02-literal-alternate/sherlock-en | 714 | 14160.52 ± 0.3% | not timed | not timed | 10889.67 ± 6.6% | 18.38 ± 7.4% | not timed | not timed | 14186.32 ± 2.1% | | 1.00 | 1.30 | 770.25 |
| 02-literal-alternate/sherlock-casei-en | 725 | 5065.56 ± 3.5% | not timed | not timed | 2317.34 ± 2.4% | 12.09 ± 0.2% | not timed | not timed | 5107.82 ± 3.9% | | 0.99 | 2.19 | 419.02 |
| 02-literal-alternate/sherlock-ru | 899 | 10500.84 ± 1.2% | not timed | not timed | 9792.54 ± 0.8% | 24.05 ± 0.5% | not timed | not timed | 10529.10 ± 14.6% | | 1.00 | 1.07 | 436.59 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2486.22 ± 2.9% | not timed | not timed | 1195.03 ± 0.1% | 10.46 ± 2.2% | not timed | not timed | 2495.24 ± 3.4% | | 1.00 | 2.08 | 237.60 |
| 02-literal-alternate/sherlock-zh | 207 | 19939.17 ± 0.4% | not timed | not timed | 12619.86 ± 0.9% | 33.70 ± 0.7% | not timed | not timed | 19938.53 ± 0.2% | | 1.00 | 1.58 | 591.65 |
| 03-date/ascii | 111817 | 143.27 ± 0.9% | not timed | not timed | 100.35 ± 10.0% | 0.22 ± 8.2% | not timed | not timed | 143.81 ± 1.1% | | 1.00 | 1.43 | 666.00 |
| 04-ruff-noqa/real | 84 | 506.19 ± 12.6% | not timed | not timed | 515.38 ± 6.8% | 20.88 ± 1.6% | not timed | not timed | 505.88 ± 0.2% | | 1.00 | 0.98 | 24.25 |
| 04-ruff-noqa/tweaked | 44 | 910.01 ± 0.4% | not timed | not timed | 515.57 ± 1.6% | 367.72 ± 0.7% | not timed | not timed | 919.94 ± 0.3% | | 0.99 | 1.77 | 2.47 |
| 05-lexer-veryl/single | 124800 | 4.63 ± 7.4% | not timed | not timed | 5.31 ± 0.7% | 0.26 ± 3.9% | not timed | not timed | 4.54 ± 17.6% | | 1.02 | 0.87 | 17.94 |
| 06-cloud-flare-redos/original | 107 | 455.67 ± 9.2% | not timed | not timed | 228.83 ± 1.3% | 25.18 ± 4.9% | not timed | not timed | 458.42 ± 4.9% | | 0.99 | 1.99 | 18.10 |
| 06-cloud-flare-redos/simplified-short | 102 | 443.64 ± 12.8% | not timed | not timed | 236.23 ± 0.7% | 27.33 ± 29.4% | not timed | not timed | 458.98 ± 8.2% | | 0.97 | 1.88 | 16.23 |
| 06-cloud-flare-redos/simplified-long | 10000 | 583.94 ± 0.1% | not timed | not timed | 259.68 ± 0.2% | 29.84 ± 18.6% | not timed | not timed | 583.79 ± 0.3% | | 1.00 | 2.25 | 19.57 |
| 07-unicode-character-data/parse-line | 558784 | 245.85 ± 1.4% | not timed | not timed | 201.05 ± 7.9% | 47.29 ± 2.0% | not timed | not timed | 248.52 ± 0.8% | | 0.99 | 1.22 | 5.20 |
| 08-words/all-english | 56691 | 129.05 ± 1.3% | not timed | not timed | 84.82 ± 0.5% | 13.01 ± 12.4% | not timed | not timed | 126.00 ± 11.9% | | 1.02 | 1.52 | 9.92 |
| 08-words/long-english | 839 | 619.98 ± 0.3% | not timed | not timed | 584.63 ± 0.3% | 35.25 ± 2.6% | not timed | not timed | 619.77 ± 0.2% | | 1.00 | 1.06 | 17.59 |
| 09-aws-keys/full | 0 | 1079.38 ± 0.9% | not timed | not timed | 553.76 ± 0.4% | 67.50 ± 0.3% | not timed | not timed | 1077.57 ± 0.4% | | 1.00 | 1.95 | 15.99 |
| 09-aws-keys/quick | 0 | 1218.10 ± 0.7% | not timed | not timed | 959.53 ± 1.3% | 409.51 ± 2.0% | not timed | not timed | 1219.57 ± 0.5% | | 1.00 | 1.27 | 2.97 |
| 10-bounded-repeat/letters-en | 1833 | 678.06 ± 0.8% | not timed | not timed | 534.41 ± 0.3% | 21.70 ± 1.0% | not timed | not timed | 677.72 ± 4.5% | | 1.00 | 1.27 | 31.24 |
| 10-bounded-repeat/letters-ru | 3475 | 524.21 ± 1.8% | not timed | not timed | 482.88 ± 0.2% | 23.95 ± 8.2% | not timed | not timed | 524.36 ± 1.2% | | 1.00 | 1.09 | 21.89 |
| 10-bounded-repeat/context | 53 | 109.44 ± 36.9% | not timed | not timed | 70.72 ± 1.7% | 22.34 ± 0.2% | not timed | not timed | 110.35 ± 3.9% | | 0.99 | 1.55 | 4.90 |
| 10-bounded-repeat/capitals | 11 | 641.03 ± 8.1% | not timed | not timed | 604.30 ± 0.1% | 40.06 ± 5.2% | not timed | not timed | 640.65 ± 11.4% | | 1.00 | 1.06 | 16.00 |
| 11-unstructured-to-json/extract | 600 | 72.94 ± 4.1% | not timed | not timed | 81.29 ± 13.7% | 49.68 ± 1.5% | not timed | not timed | 73.61 ± 3.9% | | 0.99 | 0.90 | 1.47 |
| 12-dictionary/single | 1 | 512.06 ± 1.6% | not timed | not timed | 481.64 ± 0.9% | 0.35 ± 1.6% | not timed | not timed | 507.64 ± 2.2% | | 1.01 | 1.06 | 1459.85 |
| 14-quadratic/1x | 100 | 27.96 ± 9.5% | not timed | not timed | 12.16 ± 0.3% | 1.04 ± 12.7% | not timed | not timed | 27.96 ± 1.0% | | 1.00 | 2.30 | 26.92 |
| 14-quadratic/2x | 200 | 25.08 ± 1.1% | not timed | not timed | 6.12 ± 0.4% | 0.56 ± 18.3% | not timed | not timed | 25.17 ± 0.5% | | 1.00 | 4.10 | 44.95 |
| 14-quadratic/10x | 1000 | 14.95 ± 0.8% | not timed | not timed | 1.22 ± 1.2% | 0.12 ± 1.6% | not timed | not timed | 14.91 ± 0.7% | | 1.00 | 12.28 | 124.44 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.26 ± 0.9% | not timed | not timed | 0.48 ± 0.4% | 0.64 ± 5.6% | not timed | not timed | 1.24 ± 1.4% | | 1.02 | 2.64 | 1.97 |
| 04-ruff-noqa/compile-real | 1 | 120.76 ± 9.1% | not timed | not timed | 17.30 ± 1.5% | 166.95 ± 5.5% | not timed | not timed | 120.77 ± 1.5% | | 1.00 | 6.98 | 0.72 |
| 05-lexer-veryl/compile-single | 1 | 15.95 ± 1.0% | not timed | not timed | 3.01 ± 0.8% | 7.75 ± 3.0% | not timed | not timed | 15.87 ± 1.8% | | 1.01 | 5.30 | 2.06 |
| 07-unicode-character-data/compile | 1 | 131.10 ± 0.3% | not timed | not timed | 30.64 ± 0.2% | 43.95 ± 1.6% | not timed | not timed | 128.84 ± 3.3% | | 1.02 | 4.28 | 2.98 |
| 09-aws-keys/compile-full | 1 | 54.92 ± 0.1% | not timed | not timed | 10.01 ± 1.2% | 25.84 ± 36.9% | not timed | not timed | 54.97 ± 1.3% | | 1.00 | 5.49 | 2.13 |
| 09-aws-keys/compile-quick | 1 | 189.88 ± 0.8% | not timed | not timed | 58.00 ± 0.3% | 154.19 ± 3.3% | not timed | not timed | 190.13 ± 0.4% | | 1.00 | 3.27 | 1.23 |
| 10-bounded-repeat/compile-context | 1 | 57.54 ± 0.3% | not timed | not timed | 14.14 ± 0.4% | 20.00 ± 3.6% | not timed | not timed | 57.74 ± 0.3% | | 1.00 | 4.07 | 2.88 |
| 10-bounded-repeat/compile-capitals | 1 | 86.41 ± 1.2% | not timed | not timed | 10.59 ± 0.3% | 29.14 ± 0.8% | not timed | not timed | 86.58 ± 0.7% | | 1.00 | 8.16 | 2.97 |
| 11-unstructured-to-json/compile | 1 | 197.18 ± 1.2% | not timed | not timed | 47.36 ± 0.7% | 78.08 ± 1.1% | not timed | not timed | 197.26 ± 0.8% | | 1.00 | 4.16 | 2.53 |
| 12-dictionary/compile-single | 1 | 0.34 ± 9.0% | not timed | not timed | 0.08 ± 11.9% | 0.11 ± 16.8% | not timed | not timed | 0.34 ± 2.2% | | 1.00 | 4.10 | 3.19 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.12 ± 4.6% | not timed | not timed | 7.09 ± 1.8% | 0.57 ± 4.1% | not timed | not timed | 7.32 ± 0.6% | | 0.97 | 1.00 | 12.58 |
| dictionary/search/english-10 | 690 | 370.04 ± 6.1% | not timed | not timed | 153.47 ± 2.1% | 0.01 ± 0.8% | not timed | not timed | 369.68 ± 6.1% | | 1.00 | 2.41 | 59945.36 |
| dictionary/search/english-15 | 15 | 511.52 ± 1.2% | not timed | not timed | 482.24 ± 0.2% | 0.32 ± 3.2% | not timed | not timed | 512.77 ± 1.3% | | 1.00 | 1.06 | 1581.50 |
| folly/awyer-inn-busted | 1 | 24112.78 ± 0.6% | not timed | not timed | 132.32 ± 0.1% | 47.59 ± 31.8% | not timed | not timed | 24155.94 ± 0.2% | | 1.00 | 182.23 | 506.67 |
| folly/literal-never-match-rare | 0 | 67487.55 ± 0.6% | not timed | not timed | 46383.28 ± 0.6% | 69087.09 ± 0.6% | not timed | not timed | 67541.29 ± 0.5% | | 1.00 | 1.45 | 0.98 |
| folly/literal-never-match-frequent | 0 | 52444.46 ± 1.2% | not timed | not timed | 46041.57 ± 0.5% | 2587.22 ± 0.7% | not timed | not timed | 52964.59 ± 15.8% | | 0.99 | 1.14 | 20.27 |
| folly/literal-never-match-tricksy | 1 | 26567.29 ± 0.5% | not timed | not timed | 6157.42 ± 1.3% | 1725.91 ± 2.3% | not timed | not timed | 26539.93 ± 21.7% | | 1.00 | 4.31 | 15.39 |
| grep/every-line | 239963 | 1451.88 ± 0.9% | not timed | not timed | 972.10 ± 0.6% | 388.04 ± 19.0% | not timed | not timed | 1452.46 ± 0.7% | | 1.00 | 1.49 | 3.74 |
| grep/long-words-ascii | 5073 | 562.55 ± 0.2% | not timed | not timed | 497.86 ± 0.1% | 52.35 ± 12.9% | not timed | not timed | 563.66 ± 0.4% | | 1.00 | 1.13 | 10.75 |
| imported/leipzig/twain | 811 | 56742.61 ± 3.6% | not timed | not timed | 43423.98 ± 1.2% | 12984.16 ± 10.8% | not timed | not timed | 56566.00 ± 2.7% | | 1.00 | 1.31 | 4.37 |
| imported/leipzig/twain-insensitive | 965 | 16638.32 ± 3.5% | not timed | not timed | 13411.46 ± 0.9% | 43.90 ± 5.3% | not timed | not timed | 16616.15 ± 4.9% | | 1.00 | 1.24 | 379.00 |
| imported/leipzig/shing | 1540 | 29919.75 ± 0.9% | not timed | not timed | 22153.04 ± 1.7% | 37.85 ± 0.8% | not timed | not timed | 29996.87 ± 6.5% | | 1.00 | 1.35 | 790.49 |
| imported/leipzig/huck-saw | 262 | 24861.14 ± 1.1% | not timed | not timed | 18759.70 ± 0.7% | 35.10 ± 0.5% | not timed | not timed | 24919.66 ± 0.3% | | 1.00 | 1.33 | 708.36 |
| imported/leipzig/word-ending-nn | 262 | 609.39 ± 0.1% | not timed | not timed | 603.09 ± 0.2% | 27.46 ± 3.1% | not timed | not timed | 609.70 ± 0.4% | | 1.00 | 1.01 | 22.19 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11337.49 ± 0.6% | not timed | not timed | 3886.69 ± 1.4% | 12.18 ± 1.7% | not timed | not timed | 11336.43 ± 1.2% | | 1.00 | 2.92 | 930.89 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 21458.07 ± 5.7% | not timed | not timed | 17619.48 ± 0.6% | 18.53 ± 1.9% | not timed | not timed | 21421.32 ± 2.9% | | 1.00 | 1.22 | 1158.28 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5463.26 ± 0.7% | not timed | not timed | 819.72 ± 0.4% | 12.24 ± 2.0% | not timed | not timed | 5476.63 ± 0.3% | | 1.00 | 6.66 | 446.43 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 17890.73 ± 2.6% | not timed | not timed | 602.29 ± 0.1% | 11.90 ± 3.4% | not timed | not timed | 17877.17 ± 2.1% | | 1.00 | 29.70 | 1504.04 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 16910.95 ± 2.2% | not timed | not timed | 603.03 ± 0.4% | 10.68 ± 0.9% | not timed | not timed | 16903.63 ± 0.9% | | 1.00 | 28.04 | 1583.91 |
| imported/leipzig/tom-river | 2 | 12916.13 ± 0.6% | not timed | not timed | 13397.78 ± 0.6% | 34.75 ± 0.4% | not timed | not timed | 12940.30 ± 0.7% | | 1.00 | 0.96 | 371.67 |
| imported/leipzig/ing | 78424 | 598.43 ± 0.5% | not timed | not timed | 561.48 ± 0.3% | 30.02 ± 4.3% | not timed | not timed | 589.47 ± 1.0% | | 1.02 | 1.07 | 19.93 |
| imported/leipzig/ing-whitespace | 55248 | 1907.73 ± 1.4% | not timed | not timed | 2150.43 ± 0.3% | 22.54 ± 3.9% | not timed | not timed | 1909.07 ± 1.2% | | 1.00 | 0.89 | 84.65 |
| imported/leipzig/awyer-inn | 209 | 10903.56 ± 0.2% | not timed | not timed | 13740.95 ± 0.6% | 24.63 ± 0.2% | not timed | not timed | 10912.95 ± 0.4% | | 1.00 | 0.79 | 442.71 |
| imported/leipzig/quotes-bounded | 8886 | 2312.63 ± 1.3% | not timed | not timed | 3285.56 ± 0.3% | 41.04 ± 2.0% | not timed | not timed | 2314.09 ± 0.1% | | 1.00 | 0.70 | 56.36 |
| imported/leipzig/non-ascii-alternate | 2 | 40557.43 ± 1.1% | not timed | not timed | 19532.36 ± 1.8% | 57.01 ± 2.0% | not timed | not timed | 40581.47 ± 1.2% | | 1.00 | 2.08 | 711.47 |
| imported/leipzig/math-symbols | 69 | 2430.57 ± 3.0% | not timed | not timed | 603.90 ± 0.4% | 39.33 ± 0.2% | not timed | not timed | 2432.44 ± 4.8% | | 1.00 | 4.02 | 61.80 |
| imported/leipzig/bounded-strings-ending-z | 0 | 609.57 ± 0.3% | not timed | not timed | 603.59 ± 0.6% | 25.91 ± 3.8% | not timed | not timed | 609.28 ± 0.3% | | 1.00 | 1.01 | 23.53 |
| imported/lh3lh3-reb/uri | 17549 | 979.05 ± 2.0% | not timed | not timed | 1133.41 ± 0.7% | 30.88 ± 2.8% | not timed | not timed | 982.49 ± 0.5% | | 1.00 | 0.86 | 31.70 |
| imported/lh3lh3-reb/email | 15057 | 1502.90 ± 0.9% | not timed | not timed | 1130.16 ± 1.8% | 33.77 ± 5.1% | not timed | not timed | 1504.69 ± 1.5% | | 1.00 | 1.33 | 44.50 |
| imported/lh3lh3-reb/date | 668 | 1200.68 ± 8.2% | not timed | not timed | 1017.74 ± 1.0% | 54.30 ± 6.7% | not timed | not timed | 1203.28 ± 0.1% | | 1.00 | 1.18 | 22.11 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 763.08 ± 1.4% | not timed | not timed | 443.78 ± 4.3% | 16.53 ± 2.8% | not timed | not timed | 764.64 ± 2.5% | | 1.00 | 1.72 | 46.16 |
| imported/mariomka/email | 92 | 39844.01 ± 0.8% | not timed | not timed | 60138.06 ± 0.5% | 35.64 ± 1.7% | not timed | not timed | 39890.32 ± 1.1% | | 1.00 | 0.66 | 1118.03 |
| imported/mariomka/uri | 5301 | 6552.55 ± 0.9% | not timed | not timed | 7939.61 ± 0.3% | 35.66 ± 0.6% | not timed | not timed | 6554.34 ± 0.8% | | 1.00 | 0.83 | 183.76 |
| imported/mariomka/ip | 5 | 2544.19 ± 2.7% | not timed | not timed | 2314.44 ± 2.6% | 23.02 ± 1.0% | not timed | not timed | 2544.02 ± 6.9% | | 1.00 | 1.10 | 110.50 |
| imported/rsc/no-exponential | 0 | 881.73 ± 4.4% | not timed | not timed | 408.66 ± 1.1% | 26.21 ± 1.0% | not timed | not timed | 843.95 ± 3.1% | | 1.04 | 2.16 | 33.64 |
| imported/rsc/literal | 1 | 2681.03 ± 3.3% | not timed | not timed | 2139.02 ± 1.2% | 231.69 ± 11.2% | not timed | not timed | 2691.93 ± 3.6% | | 1.00 | 1.25 | 11.57 |
| imported/rsc/not-literal | 2 | 1068.23 ± 3.2% | not timed | not timed | 851.52 ± 0.4% | 54.18 ± 9.2% | not timed | not timed | 1068.52 ± 0.6% | | 1.00 | 1.25 | 19.71 |
| imported/rsc/match-class | 1 | 2044.57 ± 1.5% | not timed | not timed | 1810.27 ± 0.7% | 68.13 ± 4.7% | not timed | not timed | 2042.54 ± 2.2% | | 1.00 | 1.13 | 30.01 |
| imported/rsc/match-class-in-range | 1 | 1932.90 ± 5.9% | not timed | not timed | 3268.13 ± 2.1% | 70.41 ± 1.8% | not timed | not timed | 2039.08 ± 0.5% | | 0.95 | 0.59 | 27.45 |
| imported/rsc/match-class-unicode | 1 | 572.59 ± 0.4% | not timed | not timed | 522.14 ± 0.3% | 82.99 ± 6.4% | not timed | not timed | 571.38 ± 1.4% | | 1.00 | 1.10 | 6.90 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1532.90 ± 2.9% | not timed | not timed | 1146.42 ± 1.5% | 343.59 ± 1.5% | not timed | not timed | 1535.38 ± 0.2% | | 1.00 | 1.34 | 4.46 |
| imported/rsc/anchored-literal-long-non-match | 0 | 22976.52 ± 1.7% | not timed | not timed | 17143.84 ± 0.3% | 5158.01 ± 1.5% | not timed | not timed | 23028.05 ± 0.4% | | 1.00 | 1.34 | 4.45 |
| imported/rsc/anchored-literal-short-match | 4 | 808.83 ± 2.3% | not timed | not timed | 572.34 ± 0.7% | 108.84 ± 6.4% | not timed | not timed | 811.91 ± 1.4% | | 1.00 | 1.41 | 7.43 |
| imported/rsc/anchored-literal-long-match | 4 | 12139.49 ± 25.4% | not timed | not timed | 8606.16 ± 2.8% | 1636.52 ± 5.3% | not timed | not timed | 12202.29 ± 3.9% | | 0.99 | 1.41 | 7.42 |
| imported/rsc/one-pass-short | 17 | 526.26 ± 1.9% | not timed | not timed | 261.14 ± 0.9% | 37.07 ± 11.4% | not timed | not timed | 512.86 ± 3.4% | | 1.03 | 2.02 | 14.20 |
| imported/rsc/one-pass-short-not | 17 | 328.04 ± 10.3% | not timed | not timed | 272.18 ± 0.3% | 36.59 ± 11.8% | not timed | not timed | 325.56 ± 3.1% | | 1.01 | 1.21 | 8.97 |
| imported/rsc/one-pass-long-prefix | 26 | 426.14 ± 5.6% | not timed | not timed | 323.32 ± 0.3% | 129.44 ± 11.4% | not timed | not timed | 444.79 ± 1.9% | | 0.96 | 1.32 | 3.29 |
| imported/rsc/one-pass-long-prefix-not | 26 | 442.29 ± 1.9% | not timed | not timed | 323.90 ± 0.3% | 84.12 ± 11.0% | not timed | not timed | 454.20 ± 2.4% | | 0.97 | 1.37 | 5.26 |
| imported/rsc/long-needle1 | 31 | 68898.94 ± 0.3% | not timed | not timed | 45831.04 ± 0.5% | 4.09 ± 1.3% | not timed | not timed | 68899.53 ± 15.6% | | 1.00 | 1.50 | 16853.82 |
| imported/rsc/long-needle2 | 31 | 68753.81 ± 0.5% | not timed | not timed | 227.52 ± 0.3% | 4.06 ± 1.5% | not timed | not timed | 68750.65 ± 0.3% | | 1.00 | 302.19 | 16937.14 |
| imported/rsc/easy0-32 | 26 | 1863.65 ± 1.7% | not timed | not timed | 1917.75 ± 26.7% | 164.31 ± 17.3% | not timed | not timed | 1864.01 ± 2.1% | | 1.00 | 0.97 | 11.34 |
| imported/rsc/easy0-1k | 26 | 21251.88 ± 3.5% | not timed | not timed | 20654.90 ± 0.5% | 2458.32 ± 17.3% | not timed | not timed | 21745.26 ± 3.8% | | 0.98 | 1.03 | 8.64 |
| imported/rsc/easy0-32k | 26 | 65832.42 ± 2.7% | not timed | not timed | 43927.81 ± 0.1% | 26551.91 ± 13.2% | not timed | not timed | 65525.35 ± 0.5% | | 1.00 | 1.50 | 2.48 |
| imported/rsc/easy0-1mb | 26 | 74410.68 ± 0.2% | not timed | not timed | 45741.37 ± 20.7% | 68018.24 ± 1.1% | not timed | not timed | 74637.61 ± 0.2% | | 1.00 | 1.63 | 1.09 |
| imported/rsc/easy1-32 | 19 | 910.80 ± 19.8% | not timed | not timed | 763.48 ± 7.4% | 151.37 ± 29.0% | not timed | not timed | 923.25 ± 2.6% | | 0.99 | 1.19 | 6.02 |
| imported/rsc/easy1-1k | 19 | 18711.97 ± 2.9% | not timed | not timed | 14999.25 ± 0.5% | 2608.64 ± 14.3% | not timed | not timed | 18588.78 ± 1.9% | | 1.01 | 1.25 | 7.17 |
| imported/rsc/easy1-32k | 19 | 586622.84 ± 1.4% | not timed | not timed | 479146.67 ± 5.5% | 29363.42 ± 79.0% | not timed | not timed | 593582.94 ± 0.7% | | 0.99 | 1.22 | 19.98 |
| imported/rsc/easy1-1mb | 19 | 18825829.58 ± 1.1% | not timed | not timed | 15700687.79 ± 1.2% | 69290.80 ± 11.9% | not timed | not timed | 18922129.42 ± 8.4% | | 0.99 | 1.20 | 271.69 |
| imported/rsc/medium-32 | 27 | 851.57 ± 13.5% | not timed | not timed | 737.95 ± 0.3% | 83.48 ± 12.3% | not timed | not timed | 859.68 ± 1.8% | | 0.99 | 1.15 | 10.20 |
| imported/rsc/medium-1k | 27 | 15232.49 ± 8.3% | not timed | not timed | 13268.33 ± 0.4% | 82.73 ± 14.3% | not timed | not timed | 15367.58 ± 7.6% | | 0.99 | 1.15 | 184.12 |
| imported/rsc/medium-32k | 27 | 476990.65 ± 1.3% | not timed | not timed | 413795.17 ± 0.5% | 53.89 ± 1.2% | not timed | not timed | 478453.53 ± 8.1% | | 1.00 | 1.15 | 8850.65 |
| imported/rsc/medium-1mb | 27 | 15279732.13 ± 0.4% | not timed | not timed | 13191680.18 ± 3.1% | 54.53 ± 0.9% | not timed | not timed | 15281412.10 ± 4.4% | | 1.00 | 1.16 | 280207.47 |
| imported/rsc/hard-32 | 58 | 451.59 ± 1.8% | not timed | not timed | 392.43 ± 5.0% | 52.15 ± 6.5% | not timed | not timed | 450.74 ± 0.4% | | 1.00 | 1.15 | 8.66 |
| imported/rsc/hard-1k | 27 | 14781.65 ± 0.8% | not timed | not timed | 12815.87 ± 0.2% | 44.77 ± 0.7% | not timed | not timed | 14725.32 ± 14.0% | | 1.00 | 1.15 | 330.19 |
| imported/rsc/hard-32k | 27 | 461209.08 ± 4.9% | not timed | not timed | 407205.38 ± 1.0% | 32.42 ± 0.6% | not timed | not timed | 458909.23 ± 18.6% | | 1.01 | 1.13 | 14226.05 |
| imported/rsc/hard-1mb | 51 | 8969336.82 ± 0.2% | not timed | not timed | 7193590.47 ± 2.4% | 32.87 ± 0.3% | not timed | not timed | 8939739.40 ± 0.3% | | 1.00 | 1.25 | 272880.79 |
| imported/rsc/reallyhard0-32 | 58 | 286.39 ± 2.0% | not timed | not timed | 246.23 ± 1.5% | 53.50 ± 7.8% | not timed | not timed | 286.33 ± 0.2% | | 1.00 | 1.16 | 5.35 |
| imported/rsc/reallyhard0-1k | 27 | 591.57 ± 0.4% | not timed | not timed | 580.96 ± 4.5% | 44.95 ± 0.4% | not timed | not timed | 592.70 ± 0.7% | | 1.00 | 1.02 | 13.16 |
| imported/rsc/reallyhard0-32k | 27 | 608.41 ± 0.2% | not timed | not timed | 603.64 ± 0.8% | 32.54 ± 1.5% | not timed | not timed | 608.50 ± 0.5% | | 1.00 | 1.01 | 18.69 |
| imported/rsc/reallyhard0-1mb | 51 | 609.62 ± 0.1% | not timed | not timed | 603.51 ± 0.9% | 32.81 ± 1.2% | not timed | not timed | 610.06 ± 0.3% | | 1.00 | 1.01 | 18.58 |
| imported/rsc/reallyreallyhard0-32 | 47 | 340.83 ± 2.7% | not timed | not timed | 210.13 ± 0.3% | 66.15 ± 11.9% | not timed | not timed | 340.49 ± 3.3% | | 1.00 | 1.62 | 5.15 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7889.73 ± 0.7% | not timed | not timed | 7743.32 ± 0.6% | 36.73 ± 0.4% | not timed | not timed | 7879.38 ± 0.8% | | 1.00 | 1.02 | 214.78 |
| imported/rsc/reallyreallyhard0-32k | 16 | 52197.44 ± 0.4% | not timed | not timed | 36830.73 ± 0.1% | 19.77 ± 0.7% | not timed | not timed | 51968.75 ± 0.2% | | 1.00 | 1.42 | 2640.33 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 64541.33 ± 2.2% | not timed | not timed | 45117.09 ± 0.9% | 19.97 ± 0.8% | not timed | not timed | 64457.61 ± 0.4% | | 1.00 | 1.43 | 3232.00 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 328.43 ± 1.9% | not timed | not timed | 215.78 ± 0.6% | 65.77 ± 15.1% | not timed | not timed | 329.11 ± 1.4% | | 1.00 | 1.52 | 4.99 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6288.46 ± 0.2% | not timed | not timed | 7512.61 ± 1.4% | 37.05 ± 0.6% | not timed | not timed | 6244.08 ± 0.2% | | 1.01 | 0.84 | 169.73 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 48049.69 ± 1.6% | not timed | not timed | 37182.50 ± 31.6% | 19.91 ± 2.2% | not timed | not timed | 47896.39 ± 2.2% | | 1.00 | 1.29 | 2413.19 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 64421.91 ± 0.6% | not timed | not timed | 45415.85 ± 1.8% | 19.95 ± 18.7% | not timed | not timed | 64578.75 ± 1.2% | | 1.00 | 1.42 | 3228.93 |
| imported/sherlock/name-sherlock | 776 | 51745.08 ± 14.1% | not timed | not timed | 40299.02 ± 8.7% | 11164.98 ± 25.2% | not timed | not timed | 52307.13 ± 1.5% | | 0.99 | 1.28 | 4.63 |
| imported/sherlock/name-holmes | 2766 | 29477.70 ± 1.2% | not timed | not timed | 30231.79 ± 1.0% | 3572.08 ± 2.4% | not timed | not timed | 29801.93 ± 1.9% | | 0.99 | 0.98 | 8.25 |
| imported/sherlock/name-sherlock-holmes | 1365 | 52444.39 ± 1.8% | not timed | not timed | 40424.44 ± 1.6% | 9137.15 ± 22.3% | not timed | not timed | 52633.93 ± 0.5% | | 1.00 | 1.30 | 5.74 |
| imported/sherlock/name-sherlock-casei | 816 | 46819.42 ± 0.3% | not timed | not timed | 11340.40 ± 1.4% | 32.77 ± 0.7% | not timed | not timed | 46825.67 ± 0.6% | | 1.00 | 4.13 | 1428.53 |
| imported/sherlock/name-holmes-casei | 2802 | 23495.55 ± 1.0% | not timed | not timed | 7322.71 ± 0.2% | 40.00 ± 0.5% | not timed | not timed | 23561.85 ± 0.5% | | 1.00 | 3.21 | 587.39 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 37541.28 ± 1.2% | not timed | not timed | 11236.68 ± 0.3% | 32.82 ± 0.8% | not timed | not timed | 37599.39 ± 0.4% | | 1.00 | 3.34 | 1143.91 |
| imported/sherlock/name-whitespace | 1461 | 27829.79 ± 4.8% | not timed | not timed | 28097.53 ± 1.4% | 7934.45 ± 12.1% | not timed | not timed | 28165.47 ± 1.6% | | 0.99 | 0.99 | 3.51 |
| imported/sherlock/name-alt1 | 1142 | 29018.25 ± 0.3% | not timed | not timed | 29300.52 ± 2.0% | 4231.20 ± 13.6% | not timed | not timed | 29025.30 ± 1.1% | | 1.00 | 0.99 | 6.86 |
| imported/sherlock/name-alt2 | 3542 | 17812.23 ± 0.5% | not timed | not timed | 10097.27 ± 1.1% | 22.89 ± 0.5% | not timed | not timed | 17804.83 ± 0.5% | | 1.00 | 1.76 | 778.04 |
| imported/sherlock/name-alt3 | 4507 | 11809.74 ± 0.6% | not timed | not timed | 9211.03 ± 0.7% | 7.49 ± 0.3% | not timed | not timed | 11806.49 ± 0.4% | | 1.00 | 1.28 | 1575.84 |
| imported/sherlock/name-alt3-casei | 4593 | 3536.19 ± 4.0% | not timed | not timed | 1312.15 ± 7.9% | 5.86 ± 21.1% | not timed | not timed | 3574.73 ± 3.0% | | 0.99 | 2.69 | 603.20 |
| imported/sherlock/name-alt4 | 3686 | 9911.85 ± 0.6% | not timed | not timed | 8182.35 ± 0.9% | 22.72 ± 9.3% | not timed | not timed | 9892.12 ± 1.2% | | 1.00 | 1.21 | 436.21 |
| imported/sherlock/name-alt4-casei | 4254 | 5447.31 ± 1.6% | not timed | not timed | 4449.10 ± 1.5% | 17.79 ± 0.7% | not timed | not timed | 5468.69 ± 1.0% | | 1.00 | 1.22 | 306.27 |
| imported/sherlock/name-alt5 | 4028 | 14882.85 ± 1.0% | not timed | not timed | 9713.59 ± 0.3% | 15.10 ± 0.8% | not timed | not timed | 14870.37 ± 0.8% | | 1.00 | 1.53 | 985.30 |
| imported/sherlock/name-alt5-casei | 4104 | 6951.15 ± 0.5% | not timed | not timed | 3005.94 ± 2.0% | 11.14 ± 0.3% | not timed | not timed | 6959.46 ± 1.5% | | 1.00 | 2.31 | 623.80 |
| imported/sherlock/no-match-uncommon | 0 | 67637.19 ± 6.9% | not timed | not timed | 57919.15 ± 0.3% | 57267.44 ± 0.2% | not timed | not timed | 67740.45 ± 0.2% | | 1.00 | 1.17 | 1.18 |
| imported/sherlock/no-match-common | 0 | 66213.50 ± 0.6% | not timed | not timed | 57884.94 ± 1.0% | 2132.56 ± 2.2% | not timed | not timed | 66221.13 ± 1.3% | | 1.00 | 1.14 | 31.05 |
| imported/sherlock/no-match-really-common | 0 | 51976.20 ± 0.4% | not timed | not timed | 49764.09 ± 0.7% | 2087.33 ± 2.4% | not timed | not timed | 51951.67 ± 0.3% | | 1.00 | 1.04 | 24.90 |
| imported/sherlock/the-lower | 21654 | 3312.11 ± 0.8% | not timed | not timed | 4550.34 ± 1.6% | 266.94 ± 16.5% | not timed | not timed | 3322.52 ± 4.8% | | 1.00 | 0.73 | 12.41 |
| imported/sherlock/the-upper | 2223 | 22301.46 ± 4.8% | not timed | not timed | 29149.25 ± 0.4% | 2901.26 ± 26.2% | not timed | not timed | 22342.39 ± 11.3% | | 1.00 | 0.77 | 7.69 |
| imported/sherlock/the-casei | 23961 | 2994.76 ± 11.8% | not timed | not timed | 1367.22 ± 4.2% | 36.75 ± 28.9% | not timed | not timed | 2999.41 ± 1.6% | | 1.00 | 2.19 | 81.49 |
| imported/sherlock/everything-greedy | 581881 | 291.24 ± 0.9% | not timed | not timed | 174.02 ± 0.3% | 20.63 ± 19.7% | not timed | not timed | 291.82 ± 0.6% | | 1.00 | 1.67 | 14.12 |
| imported/sherlock/everything-greedy-nl | 594933 | 511.01 ± 0.1% | not timed | not timed | 225.99 ± 1.2% | 22.38 ± 9.1% | not timed | not timed | 510.89 ± 0.8% | | 1.00 | 2.26 | 22.83 |
| imported/sherlock/letters | 447175 | 62.62 ± 18.6% | not timed | not timed | 33.92 ± 2.3% | 5.74 ± 22.8% | not timed | not timed | 59.12 ± 16.3% | | 1.06 | 1.85 | 10.91 |
| imported/sherlock/letters-upper | 14180 | 445.81 ± 5.2% | not timed | not timed | 364.83 ± 3.2% | 30.19 ± 10.3% | not timed | not timed | 446.66 ± 0.3% | | 1.00 | 1.22 | 14.77 |
| imported/sherlock/letters-lower | 432995 | 63.76 ± 0.7% | not timed | not timed | 34.83 ± 0.8% | 8.25 ± 50.1% | not timed | not timed | 63.94 ± 1.3% | | 1.00 | 1.83 | 7.73 |
| imported/sherlock/words | 447639 | 121.25 ± 5.7% | not timed | not timed | 83.60 ± 0.3% | 13.18 ± 20.8% | not timed | not timed | 121.84 ± 0.6% | | 1.00 | 1.45 | 9.20 |
| imported/sherlock/before-holmes | 4073 | 13682.84 ± 0.5% | not timed | not timed | 13358.05 ± 0.3% | 19.43 ± 0.3% | not timed | not timed | 13709.70 ± 0.4% | | 1.00 | 1.02 | 704.28 |
| imported/sherlock/before-after-holmes | 2593 | 13176.75 ± 0.5% | not timed | not timed | 15008.91 ± 33.4% | 19.52 ± 2.0% | not timed | not timed | 13217.91 ± 0.2% | | 1.00 | 0.88 | 675.05 |
| imported/sherlock/holmes-cochar-watson | 150 | 10037.30 ± 1.4% | not timed | not timed | 7710.41 ± 1.0% | 28.27 ± 0.3% | not timed | not timed | 10098.24 ± 0.7% | | 0.99 | 1.30 | 355.07 |
| imported/sherlock/holmes-coword-watson | 14309 | 1272.56 ± 0.3% | not timed | not timed | 1231.51 ± 0.1% | 7.18 ± 1.4% | not timed | not timed | 1271.74 ± 0.5% | | 1.00 | 1.03 | 177.25 |
| imported/sherlock/quotes | 14437 | 1537.21 ± 0.7% | not timed | not timed | 2282.47 ± 5.2% | 33.20 ± 1.6% | not timed | not timed | 1537.52 ± 0.5% | | 1.00 | 0.67 | 46.31 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 34670.49 ± 0.7% | not timed | not timed | 31675.40 ± 1.4% | 27.29 ± 1.6% | not timed | not timed | 34713.69 ± 0.4% | | 1.00 | 1.09 | 1270.40 |
| imported/sherlock/word-ending-n | 35297 | 471.17 ± 0.4% | not timed | not timed | 403.83 ± 0.4% | 20.31 ± 18.2% | not timed | not timed | 467.93 ± 5.8% | | 1.01 | 1.17 | 23.20 |
| imported/sherlock/repeated-class-negation | 2130 | 16598.65 ± 6.3% | not timed | not timed | 16554.59 ± 0.1% | 10.02 ± 1.2% | not timed | not timed | 16618.56 ± 0.7% | | 1.00 | 1.00 | 1657.27 |
| imported/sherlock/ing-suffix | 20547 | 571.11 ± 1.0% | not timed | not timed | 507.75 ± 0.5% | 23.36 ± 0.6% | not timed | not timed | 565.31 ± 0.3% | | 1.01 | 1.12 | 24.44 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1709.07 ± 7.4% | not timed | not timed | 2896.16 ± 2.3% | 17.33 ± 0.2% | not timed | not timed | 1718.54 ± 6.8% | | 0.99 | 0.59 | 98.64 |
| opt/accelerate/whole-line | 239963 | 501.92 ± 0.4% | not timed | not timed | 411.05 ± 13.3% | 92.55 ± 34.4% | not timed | not timed | 497.59 ± 0.9% | | 1.01 | 1.22 | 5.42 |
| opt/accelerate/non-dna | 16745 | 448.59 ± 2.2% | not timed | not timed | 437.61 ± 1.3% | 32.29 ± 71.2% | not timed | not timed | 448.76 ± 0.4% | | 1.00 | 1.03 | 13.89 |
| opt/backtrack/words-english | 40536 | 133.44 ± 6.1% | not timed | not timed | 111.02 ± 5.4% | 21.54 ± 9.3% | not timed | not timed | 133.39 ± 14.6% | | 1.00 | 1.20 | 6.19 |
| opt/fixed-length/too-small-ascii | 0 | 1291.85 ± 37.0% | not timed | not timed | 708.41 ± 0.8% | 122.90 ± 3.4% | not timed | not timed | 1293.83 ± 11.0% | | 1.00 | 1.82 | 10.51 |
| opt/fixed-length/too-big-ascii | 0 | 11191.98 ± 0.9% | not timed | not timed | 6330.58 ± 2.5% | 151.54 ± 23.5% | not timed | not timed | 11192.38 ± 0.5% | | 1.00 | 1.77 | 73.86 |
| opt/fixed-length/go33484-1 | 0 | 2151354.33 ± 0.1% | not timed | not timed | 1221120.46 ± 18.1% | 88364.76 ± 33.6% | not timed | not timed | 2156147.95 ± 7.6% | | 1.00 | 1.76 | 24.35 |
| opt/fixed-length/go33484-2 | 0 | 2154868.72 ± 0.2% | not timed | not timed | 1219568.91 ± 38.1% | 28938.96 ± 1.2% | not timed | not timed | 2154808.22 ± 0.2% | | 1.00 | 1.77 | 74.46 |
| opt/fixed-length/go33484-3 | 0 | 215407.27 ± 0.8% | not timed | not timed | 122129.92 ± 0.3% | 892.63 ± 0.2% | not timed | not timed | 214902.69 ± 3.8% | | 1.00 | 1.76 | 241.32 |
| opt/literal-alt/one-pattern | 1 | 606.34 ± 1.7% | not timed | not timed | 565.20 ± 0.3% | 0.36 ± 1.8% | not timed | not timed | 606.59 ± 1.9% | | 1.00 | 1.07 | 1700.91 |
| opt/onepass/fn-predicate | 916 | 422.86 ± 3.2% | not timed | not timed | 381.52 ± 1.7% | 211.34 ± 22.9% | not timed | not timed | 429.34 ± 0.8% | | 0.98 | 1.11 | 2.00 |
| opt/onepass/first-three-words-english | 35128 | 174.01 ± 2.4% | not timed | not timed | 233.89 ± 0.4% | 87.71 ± 10.4% | not timed | not timed | 172.13 ± 5.3% | | 1.01 | 0.74 | 1.98 |
| opt/prefilter/literal-english | 1 | 68317.28 ± 0.4% | not timed | not timed | 46418.48 ± 0.4% | 26962.31 ± 0.5% | not timed | not timed | 68325.42 ± 0.5% | | 1.00 | 1.47 | 2.53 |
| opt/prefilter/literal-casei-english | 1 | 49110.80 ± 0.3% | not timed | not timed | 14243.11 ± 0.1% | 33.76 ± 1.7% | not timed | not timed | 49134.90 ± 1.9% | | 1.00 | 3.45 | 1454.84 |
| opt/prefilter/literal-russian | 1 | 69619.71 ± 0.6% | not timed | not timed | 46487.79 ± 0.4% | 1805.79 ± 1.9% | not timed | not timed | 69639.43 ± 0.5% | | 1.00 | 1.50 | 38.55 |
| opt/prefilter/literal-casei-russian | 1 | 26196.87 ± 0.5% | not timed | not timed | 11015.68 ± 1.3% | 37.83 ± 1.6% | not timed | not timed | 26182.97 ± 0.1% | | 1.00 | 2.38 | 692.42 |
| opt/prefilter/rust-functions | 948 | 14294.11 ± 23.1% | not timed | not timed | 12858.23 ± 0.7% | 1962.75 ± 0.1% | not timed | not timed | 14436.85 ± 0.7% | | 0.99 | 1.11 | 7.28 |
| opt/reverse-anchored/word-end | 1 | 36033620.28 ± 1.3% | not timed | not timed | 26099568.76 ± 0.3% | 56.78 ± 0.4% | not timed | not timed | 36048948.55 ± 0.8% | | 1.00 | 1.38 | 634668.34 |
| opt/reverse-inner/holmes | 2593 | 13158.28 ± 0.4% | not timed | not timed | 14956.94 ± 0.2% | 25.60 ± 1.3% | not timed | not timed | 13191.99 ± 1.0% | | 1.00 | 0.88 | 514.09 |
| opt/reverse-inner/email | 47 | 82605.50 ± 6.2% | not timed | not timed | 92059.99 ± 2.7% | 35.08 ± 2.2% | not timed | not timed | 82697.74 ± 0.9% | | 1.00 | 0.90 | 2354.73 |
| opt/reverse-inner/factored-prefix | 3542 | 599.90 ± 2.9% | not timed | not timed | 586.07 ± 0.3% | 13.81 ± 15.7% | not timed | not timed | 599.60 ± 0.2% | | 1.00 | 1.02 | 43.45 |
| opt/reverse-inner/no-quadratic-backward | 0 | 23221.06 ± 0.7% | not timed | not timed | 604.96 ± 1.0% | 85.24 ± 21.3% | not timed | not timed | 23254.17 ± 0.3% | | 1.00 | 38.38 | 272.42 |
| opt/reverse-inner/no-quadratic-forward | 0 | 708.96 ± 1.9% | not timed | not timed | 277.46 ± 0.6% | 26.91 ± 1.5% | not timed | not timed | 707.29 ± 8.5% | | 1.00 | 2.56 | 26.34 |
| opt/reverse-suffix/holmes | 4073 | 13676.08 ± 23.1% | not timed | not timed | 13259.36 ± 0.2% | 25.39 ± 0.8% | not timed | not timed | 13714.95 ± 0.9% | | 1.00 | 1.03 | 538.69 |
| opt/reverse-suffix/no-quadratic | 0 | 23251.74 ± 3.1% | not timed | not timed | 603.83 ± 0.4% | 86.44 ± 43.3% | not timed | not timed | 23252.81 ± 0.3% | | 1.00 | 38.51 | 269.00 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 181.47 ± 1.8% | not timed | not timed | 182.71 ± 1.6% | 17.05 ± 16.0% | not timed | not timed | 182.00 ± 11.1% | | 1.00 | 0.99 | 10.64 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 180.84 ± 2.5% | not timed | not timed | 182.97 ± 0.2% | 17.06 ± 18.1% | not timed | not timed | 181.69 ± 0.1% | | 1.00 | 0.99 | 10.60 |
| reported/i1095-word-repetition/unicode-search | 512 | 147.40 ± 29.8% | not timed | not timed | 0.49 ± 0.7% | 119.79 ± 0.4% | not timed | not timed | 147.70 ± 30.5% | | 1.00 | 300.12 | 1.23 |
| reported/i1095-word-repetition/ascii-search | 256 | 302.41 ± 0.3% | not timed | not timed | 263.95 ± 0.1% | 107.05 ± 8.2% | not timed | not timed | 300.52 ± 9.3% | | 1.01 | 1.15 | 2.82 |
| reported/i13-subset-regex/original-ascii | 4094 | 11364.73 ± 0.3% | not timed | not timed | 3920.93 ± 4.4% | 12.22 ± 1.2% | not timed | not timed | 11378.52 ± 0.8% | | 1.00 | 2.90 | 930.25 |
| reported/i13-subset-regex/original-unicode | 4094 | 11329.32 ± 0.8% | not timed | not timed | 208.67 ± 3.5% | 12.17 ± 2.3% | not timed | not timed | 11314.60 ± 0.8% | | 1.00 | 54.29 | 930.86 |
| reported/i13-subset-regex/big-ascii | 1955 | 10708.23 ± 5.5% | not timed | not timed | 54.66 ± 1.8% | 10.56 ± 1.6% | not timed | not timed | 10674.81 ± 0.5% | | 1.00 | 195.89 | 1014.46 |
| reported/i13-subset-regex/big-unicode | 1955 | 10654.82 ± 0.2% | not timed | not timed | 9.64 ± 55.5% | 10.54 ± 2.3% | not timed | not timed | 10709.50 ± 0.9% | | 0.99 | 1104.87 | 1010.56 |
| reported/i13-subset-regex/huge-ascii | 55 | 9954.86 ± 1.1% | not timed | not timed | 8.98 ± 1.0% | 9.52 ± 0.9% | not timed | not timed | 9956.22 ± 0.7% | | 1.00 | 1108.77 | 1045.76 |
| reported/i13-subset-regex/huge-unicode | 55 | 9822.80 ± 3.1% | not timed | not timed | 8.93 ± 0.7% | 9.53 ± 1.0% | not timed | not timed | 9886.49 ± 7.1% | | 0.99 | 1100.56 | 1031.26 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.35 ± 0.3% | not timed | not timed | 8.85 ± 0.8% | 9.55 ± 1.5% | not timed | not timed | 7.15 ± 1.0% | | 1.03 | 0.83 | 0.77 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.05 ± 0.8% | not timed | not timed | 8.94 ± 0.4% | 9.51 ± 1.5% | not timed | not timed | 7.14 ± 0.2% | | 0.99 | 0.79 | 0.74 |
| reported/i787-keywords/ascii | 5674 | 553.61 ± 0.7% | not timed | not timed | 170.44 ± 0.6% | 6.58 ± 0.3% | not timed | not timed | 555.08 ± 0.4% | | 1.00 | 3.25 | 84.09 |
| reported/i787-keywords/opt-ascii | 5674 | 551.91 ± 0.6% | not timed | not timed | 272.40 ± 1.4% | 10.73 ± 0.9% | not timed | not timed | 555.26 ± 0.9% | | 0.99 | 2.03 | 51.44 |
| slow/quadratic-regex-1x | 100 | 7.91 ± 0.1% | not timed | not timed | 5.75 ± 0.6% | 0.05 ± 0.5% | not timed | not timed | 7.87 ± 0.2% | | 1.01 | 1.38 | 151.65 |
| slow/quadratic-regex-2x | 199 | 3.64 ± 0.2% | not timed | not timed | 3.05 ± 0.7% | 0.01 ± 1.1% | not timed | not timed | 3.53 ± 0.3% | | 1.03 | 1.19 | 273.71 |
| slow/quadratic-haystack-1x | 100 | 27.99 ± 9.6% | not timed | not timed | 12.17 ± 0.5% | 1.06 ± 12.7% | not timed | not timed | 27.97 ± 1.4% | | 1.00 | 2.30 | 26.32 |
| slow/quadratic-haystack-2x | 200 | 25.16 ± 1.8% | not timed | not timed | 6.12 ± 0.2% | 0.57 ± 5.7% | not timed | not timed | 25.17 ± 0.6% | | 1.00 | 4.11 | 44.04 |
| unicode/codepoints/any-one | 1112064 | 317.84 ± 0.5% | not timed | not timed | 241.79 ± 0.8% | 20.01 ± 26.3% | not timed | not timed | 315.09 ± 1.2% | | 1.01 | 1.31 | 15.88 |
| unicode/codepoints/any-all | 4382592 | 285.96 ± 3.2% | not timed | not timed | 262.17 ± 1.0% | 89.52 ± 10.1% | not timed | not timed | 286.01 ± 0.1% | | 1.00 | 1.09 | 3.19 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.84 ± 0.3% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 610.00 ± 0.7% | not timed | not timed | 602.99 ± 0.8% | 146.35 ± 0.2% | not timed | not timed | 610.35 ± 0.4% | | 1.00 | 1.01 | 4.17 |
| unicode/overlapping-words/ascii | 6156 | 40.70 ± 1.2% | not timed | not timed | 43.18 ± 4.4% | 4.50 ± 3.9% | not timed | not timed | 40.50 ± 0.6% | | 1.00 | 0.94 | 9.04 |
| unicode/overlapping-words/english | 6156 | 14.71 ± 1.1% | not timed | not timed | 3.13 ± 0.2% | 2.89 ± 1.0% | not timed | not timed | 12.83 ± 0.3% | | 1.15 | 4.70 | 5.08 |
| unicode/overlapping-words/russian | 5710 | 7.15 ± 0.6% | not timed | not timed | 3.42 ± 0.3% | 7.03 ± 1.4% | not timed | not timed | 6.23 ± 0.2% | | 1.15 | 2.09 | 1.02 |
| unicode/word/boundary-any-english | 450561 | 132.38 ± 8.8% | not timed | not timed | 85.72 ± 2.0% | 12.00 ± 22.8% | not timed | not timed | 132.11 ± 9.9% | | 1.00 | 1.54 | 11.03 |
| unicode/word/boundary-long-english | 3466 | 612.34 ± 0.4% | not timed | not timed | 592.69 ± 0.3% | 30.66 ± 1.1% | not timed | not timed | 612.54 ± 0.3% | | 1.00 | 1.03 | 19.97 |
| unicode/word/around-holmes-english | 27 | 63093.45 ± 1.0% | not timed | not timed | 45068.08 ± 0.4% | 18.53 ± 0.3% | not timed | not timed | 63383.97 ± 0.4% | | 1.00 | 1.40 | 3405.28 |
| wild/bibleref/long | 874 | 572.20 ± 0.2% | not timed | not timed | 573.48 ± 2.4% | 5.88 ± 0.4% | not timed | not timed | 572.14 ± 0.4% | | 1.00 | 1.00 | 97.26 |
| wild/bibleref/short | 30 | 24.91 ± 10.2% | not timed | not timed | 32.15 ± 0.9% | 16.94 ± 4.6% | not timed | not timed | 25.21 ± 11.5% | | 0.99 | 0.77 | 1.47 |
| wild/bibleref/line | 874 | 501.58 ± 0.3% | not timed | not timed | 281.25 ± 0.7% | 10.04 ± 0.3% | not timed | not timed | 500.66 ± 17.1% | | 1.00 | 1.78 | 49.94 |
| wild/caddy/caddy | 6 | 444.97 ± 2.4% | not timed | not timed | 290.90 ± 3.7% | 69.87 ± 12.4% | not timed | not timed | 449.73 ± 1.9% | | 0.99 | 1.53 | 6.37 |
| wild/dot-star-capture/rust-src-tools | 6 | 1454.06 ± 0.5% | not timed | not timed | 405.06 ± 1.2% | 15.21 ± 2.8% | not timed | not timed | 1456.78 ± 0.2% | | 1.00 | 3.59 | 95.57 |
| wild/ruff/noqa | 84 | 505.53 ± 0.3% | not timed | not timed | 515.84 ± 0.4% | 21.45 ± 2.5% | not timed | not timed | 505.79 ± 1.1% | | 1.00 | 0.98 | 23.56 |
| wild/ruff/unnecessary-coding-comment | 16 | 1091.69 ± 13.3% | not timed | not timed | 724.42 ± 0.4% | 142.59 ± 13.0% | not timed | not timed | 1088.36 ± 1.1% | | 1.00 | 1.51 | 7.66 |
| wild/ruff/string-quote-prefix | 2972 | 1554.08 ± 0.8% | not timed | not timed | 490.25 ± 0.4% | 323.64 ± 29.8% | not timed | not timed | 1555.84 ± 1.0% | | 1.00 | 3.17 | 4.80 |
| wild/ruff/space-around-operator | 1224378 | 234.43 ± 1.9% | not timed | not timed | 225.28 ± 0.1% | 19.09 ± 3.0% | not timed | not timed | 234.59 ± 1.6% | | 1.00 | 1.04 | 12.28 |
| wild/ruff/shebang | 282 | 1113.46 ± 0.8% | not timed | not timed | 356.46 ± 0.7% | 124.31 ± 21.9% | not timed | not timed | 1113.61 ± 0.9% | | 1.00 | 3.12 | 8.96 |
| wild/rustsec-cargo-audit/original-unix | 471 | 23382.55 ± 0.9% | not timed | not timed | 23826.59 ± 0.8% | 9027.63 ± 4.2% | not timed | not timed | 23382.64 ± 0.8% | | 1.00 | 0.98 | 2.59 |
| wild/rustsec-cargo-audit/original-windows | 462 | 21762.75 ± 14.0% | not timed | not timed | 21744.12 ± 16.4% | 8452.18 ± 0.6% | not timed | not timed | 21726.57 ± 1.4% | | 1.00 | 1.00 | 2.57 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 22730.39 ± 9.8% | not timed | not timed | 23475.37 ± 0.5% | 8719.92 ± 1.2% | not timed | not timed | 22569.21 ± 2.2% | | 1.01 | 0.97 | 2.61 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 18759.76 ± 2.9% | not timed | not timed | 23549.74 ± 0.2% | 8611.53 ± 22.9% | not timed | not timed | 18346.49 ± 1.2% | | 1.02 | 0.80 | 2.18 |
| wild/url/search | 234965 | 443.60 ± 2.8% | not timed | not timed | 61.69 ± 2.2% | 2.39 ± 1.9% | not timed | not timed | 434.86 ± 1.5% | | 1.02 | 7.19 | 185.87 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 67.9% | not timed | not timed | 0.01 ± 2.3% | 0.01 ± 11.4% | not timed | not timed | 0.03 ± 3.1% | | 0.99 | 2.49 | 4.04 |
| dictionary/compile/english-15 | 1 | 0.34 ± 2.0% | not timed | not timed | 0.10 ± 2.5% | 0.12 ± 8.9% | not timed | not timed | 0.34 ± 2.2% | | 1.00 | 3.57 | 2.91 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.26 ± 2.0% | not timed | not timed | 0.02 ± 1.7% | 36.55 ± 8.5% | not timed | not timed | 0.25 ± 3.1% | | 1.01 | 11.41 | 0.0070 |
| reported/i1095-word-repetition/ascii-compile | 1 | 40.38 ± 9.2% | not timed | not timed | 17.18 ± 0.5% | 57.93 ± 30.1% | not timed | not timed | 43.82 ± 3.0% | | 0.92 | 2.35 | 0.70 |
| reported/i787-keywords/compile | 1 | 38.94 ± 3.7% | not timed | not timed | 2.41 ± 0.4% | 17.96 ± 23.3% | not timed | not timed | 38.73 ± 0.5% | | 1.01 | 16.19 | 2.17 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 349.59 ± 2.2% | not timed | not timed | 150.35 ± 0.5% | 607.13 ± 10.1% | not timed | not timed | 356.66 ± 2.5% | | 0.98 | 2.33 | 0.58 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 50.45 ± 3.4% | not timed | not timed | 5.60 ± 10.6% | 47.67 ± 8.5% | not timed | not timed | 50.87 ± 12.9% | | 0.99 | 9.01 | 1.06 |
| unicode/compile/one-letter | 53 | 6.96 ± 12.3% | not timed | not timed | 5.78 ± 0.5% | 64.59 ± 7.5% | not timed | not timed | 6.94 ± 2.1% | | 1.00 | 1.20 | 0.11 |
| unicode/compile/fifty-letters | 1 | 1.13 ± 15.8% | not timed | not timed | 0.12 ± 2.3% | 63.41 ± 14.5% | not timed | not timed | 1.15 ± 6.5% | | 0.98 | 9.08 | 0.0178 |
| unicode/compile/fifty-letters-ascii | 1 | 192.09 ± 21.3% | not timed | not timed | 69.63 ± 1.6% | 200.41 ± 17.1% | not timed | not timed | 197.27 ± 6.7% | | 0.97 | 2.76 | 0.96 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 415.26 ± 5.2% | not timed | not timed | 51.76 ± 0.4% | 743.44 ± 15.3% | not timed | not timed | 426.31 ± 2.8% | | 0.97 | 8.02 | 0.56 |
| unicode/compile/match-every-line-ascii | 4 | 629.75 ± 7.1% | not timed | not timed | 170.46 ± 0.2% | 731.07 ± 15.5% | not timed | not timed | 670.24 ± 4.4% | | 0.94 | 3.69 | 0.86 |
| unicode/compile/negated-class-matches-codepoint | 1 | 341.97 ± 17.2% | not timed | not timed | 55.86 ± 0.5% | 1304.51 ± 17.0% | not timed | not timed | 345.99 ± 1.6% | | 0.99 | 6.12 | 0.26 |
| wild/bibleref/compile | 3 | 6.07 ± 3.5% | not timed | not timed | 2.44 ± 0.5% | 32.71 ± 5.7% | not timed | not timed | 6.12 ± 3.4% | | 0.99 | 2.49 | 0.19 |
| wild/url/compile | 1 | 0.65 ± 18.4% | not timed | not timed | 0.20 ± 1.8% | 0.44 ± 21.6% | not timed | not timed | 0.64 ± 0.5% | | 1.02 | 3.25 | 1.50 |

