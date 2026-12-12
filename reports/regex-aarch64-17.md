# bench-regex

| Field | Value |
|---|---|
| Commit | 793beb4 |
| Version | v0.10.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261207.209.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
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
| literal: a word | 217 | 18994.52 ± 3.0% | 10643.31 ± 1.1% | 28.77 ± 1.2% | 17727.69 ± 3.5% | 9142.24 ± 8.0% | 17.33 ± 0.4% | 86.20 ± 0.2% | 19206.74 ± 2.3% | 1.78 | 0.99 | 1.07 | 2.08 |
| literal: a word that is not there | 0 | 21363.66 ± 1.5% | 9791.50 ± 0.7% | 28.80 ± 0.3% | 19608.28 ± 2.7% | 29014.22 ± 0.7% | 17.09 ± 0.2% | 82.05 ± 0.2% | 21359.60 ± 3.0% | 2.18 | 1.00 | 1.09 | 0.74 |
| literal: one of four words | 661 | 6446.14 ± 0.3% | 1780.21 ± 0.6% | 15.49 ± 0.8% | 3947.85 ± 0.2% | 21.85 ± 0.4% | 5.45 ± 0.1% | 6.75 ± 0.4% | 6448.80 ± 0.3% | 3.62 | 1.00 | 1.63 | 294.98 |
| literal: a word in any case | 217 | 14197.27 ± 0.4% | 1907.96 ± 0.3% | 21.66 ± 0.3% | 3972.03 ± 0.3% | 38.00 ± 1.1% | refused | differs | 14259.20 ± 0.9% | 7.44 | 1.00 | 3.57 | 373.60 |
| literal: an href attribute | 33 | 15528.35 ± 0.5% | 612.29 ± 0.4% | 26.73 ± 0.6% | 16875.84 ± 1.6% | 2255.64 ± 0.4% | 13.14 ± 0.2% | 75.40 ± 0.3% | 15622.89 ± 0.7% | 25.36 | 0.99 | 0.92 | 6.88 |
| literal: a word, second text | 123 | 19295.37 ± 3.2% | 4528.58 ± 0.4% | 28.19 ± 0.3% | 17983.74 ± 2.8% | 7786.48 ± 4.9% | 20.06 ± 0.4% | 69.62 ± 0.2% | 19396.96 ± 1.6% | 4.26 | 0.99 | 1.07 | 2.48 |
| class: two capitalized words | 1331 | 1151.58 ± 0.3% | 603.33 ± 0.3% | 26.82 ± 0.2% | 585.14 ± 0.0% | 40.58 ± 0.6% | 14.74 ± 0.3% | 68.48 ± 0.5% | 1153.87 ± 0.2% | 1.91 | 1.00 | 1.97 | 28.38 |
| class: a word that ends in ing | 3399 | 576.37 ± 0.4% | 575.33 ± 0.4% | 18.49 ± 0.1% | 547.77 ± 0.0% | 29.61 ± 1.3% | 8.20 ± 0.2% | 18.23 ± 0.2% | 577.12 ± 0.4% | 1.00 | 1.00 | 1.05 | 19.46 |
| class: a word in capitals | 2332 | 1531.01 ± 0.2% | 606.38 ± 0.4% | 28.21 ± 0.3% | 572.48 ± 0.0% | 43.48 ± 7.5% | 17.13 ± 0.3% | 83.38 ± 0.2% | 1531.92 ± 0.2% | 2.52 | 1.00 | 2.67 | 35.21 |
| class: a number | 8288 | 2589.72 ± 0.6% | 849.64 ± 0.1% | 27.92 ± 0.5% | 1725.39 ± 0.2% | 40.27 ± 16.2% | 0.55 ± 0.2% | 56.93 ± 0.3% | 2589.03 ± 0.6% | 3.05 | 1.00 | 1.50 | 64.30 |
| class: two capitalized words, second text | 5359 | 521.83 ± 0.3% | 528.20 ± 0.2% | 24.30 ± 0.4% | 485.27 ± 0.1% | 32.80 ± 7.7% | 17.05 ± 0.4% | 63.76 ± 0.2% | 520.77 ± 0.3% | 0.99 | 1.00 | 1.08 | 15.91 |
| other: a word between two words | 6104 | 780.95 ± 0.4% | 599.73 ± 0.1% | 24.36 ± 0.6% | 733.76 ± 0.1% | 101.67 ± 16.8% | 11.14 ± 0.1% | 69.64 ± 0.3% | 784.55 ± 0.1% | 1.30 | 1.00 | 1.06 | 7.68 |
| other: a number before a unit, second text | 1481 | 6152.91 ± 0.7% | 1131.12 ± 0.3% | 27.12 ± 0.1% | 5630.03 ± 0.7% | 40.69 ± 11.5% | 18.13 ± 0.3% | 66.97 ± 0.3% | 6137.79 ± 1.1% | 5.44 | 1.00 | 1.09 | 151.21 |
| other: a heading's start tag | 110 | 13918.79 ± 0.7% | 744.55 ± 0.2% | 27.88 ± 0.4% | 1707.71 ± 0.4% | 1586.03 ± 1.5% | 16.12 ± 0.5% | 88.53 ± 0.2% | 13967.45 ± 0.6% | 18.69 | 1.00 | 8.15 | 8.78 |
| other: a whole word | 217 | 15795.66 ± 0.9% | 601.91 ± 0.2% | 28.84 ± 0.3% | 14449.78 ± 1.3% | 49.44 ± 6.9% | 13.19 ± 0.2% | 55.73 ± 0.3% | 15989.41 ± 1.1% | 26.24 | 0.99 | 1.09 | 319.50 |
| other: a line's first word, second text | 3716 | 2576.77 ± 0.8% | 592.08 ± 0.5% | 30.34 ± 0.1% | 1722.76 ± 0.3% | 62.97 ± 4.6% | refused | refused | 2583.86 ± 1.5% | 4.35 | 1.00 | 1.50 | 40.92 |
| other: fourteen octets before an x | 87 | 21713.55 ± 1.9% | 234.57 ± 0.7% | 7.55 ± 0.1% | 3989.33 ± 1.0% | 10.65 ± 0.3% | differs | 17.64 ± 0.1% | 21492.57 ± 3.3% | 92.57 | 1.01 | 5.44 | 2039.75 |
| other: a Greek word | 21815 | 530.82 ± 0.4% | 423.14 ± 0.4% | 38.59 ± 0.3% | 289.59 ± 0.2% | 49.06 ± 12.5% | differs | refused | 531.52 ± 0.4% | 1.25 | 1.00 | 1.83 | 10.82 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.69 ± 0.2% | 29.65 ± 0.2% | 1.00 ± 0.5% | 19.86 ± 0.1% | 2.76 ± 0.3% | differs | 4.01 ± 0.2% | 29.65 ± 0.0% | 1.00 | 1.00 | 1.49 | 10.75 |
| a UUID | 32895 | 24.11 ± 0.2% | 24.34 ± 0.3% | 0.83 ± 0.2% | 15.13 ± 0.3% | 3.10 ± 0.4% | 0.73 ± 0.1% | 3.61 ± 0.4% | 24.33 ± 0.2% | 0.99 | 0.99 | 1.59 | 7.77 |
| an IPv4 address | 33176 | 38.00 ± 0.3% | 38.87 ± 0.3% | 2.27 ± 0.1% | 29.47 ± 0.3% | 6.65 ± 0.1% | differs | 4.14 ± 0.2% | 38.89 ± 0.3% | 0.98 | 0.98 | 1.29 | 5.71 |
| a date and time | 32954 | 34.43 ± 0.1% | 34.25 ± 0.1% | 1.59 ± 0.1% | 21.54 ± 0.1% | 7.05 ± 0.2% | 1.25 ± 0.5% | 7.13 ± 0.1% | 34.24 ± 0.2% | 1.01 | 1.01 | 1.60 | 4.88 |
| a field path | 32606 | 33.06 ± 0.1% | 33.12 ± 0.2% | 1.10 ± 0.3% | 23.33 ± 0.2% | 3.50 ± 1.2% | differs | 2.90 ± 0.1% | 33.10 ± 0.5% | 1.00 | 1.00 | 1.42 | 9.44 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.07 ± 0.7% | 11.03 ± 0.4% | 11.06 ± 0.4% | 11.78 ± 0.1% | 4.94 ± 1.7% | 0.94 ± 0.4% | none | 11.03 ± 0.3% | 1.00 | 1.00 | 0.94 | 2.24 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 229.86 ± 0.2% | 229.93 ± 0.1% | 272.19 ± 0.2% | 86.19 ± 0.5% | 216.95 ± 1.8% | 474.53 ± 1.4% | 3775.62 ± 0.4% | 230.10 ± 0.2% | 1.00 | 1.00 | 2.67 | 1.06 |
| a UUID | 62 | 158.55 ± 0.2% | 158.68 ± 0.4% | 177.38 ± 0.3% | 46.01 ± 0.7% | 97.82 ± 1.5% | 191.83 ± 2.4% | 4521.89 ± 0.9% | 158.70 ± 0.7% | 1.00 | 1.00 | 3.45 | 1.62 |
| an IPv4 address | 29 | 415.74 ± 0.4% | 415.82 ± 0.5% | 579.09 ± 0.4% | 77.28 ± 0.8% | 129.75 ± 1.6% | 296.19 ± 0.3% | 7680.81 ± 0.3% | 415.57 ± 0.7% | 1.00 | 1.00 | 5.38 | 3.20 |
| a date and time | 56 | 285.04 ± 0.1% | 285.03 ± 0.2% | 350.79 ± 0.2% | 72.17 ± 0.3% | 134.64 ± 1.1% | 325.10 ± 2.5% | 4957.03 ± 0.5% | 285.29 ± 0.1% | 1.00 | 1.00 | 3.95 | 2.12 |
| a field path | 39 | 234.45 ± 0.3% | 234.77 ± 0.4% | 278.57 ± 0.4% | 79.43 ± 2.5% | 201.75 ± 0.5% | 507.01 ± 4.7% | 4863.80 ± 0.4% | 234.50 ± 0.4% | 1.00 | 1.00 | 2.95 | 1.16 |
| literal: a word | 7 | 572.55 ± 0.5% | 614.48 ± 0.3% | 1047.37 ± 0.6% | 502.45 ± 0.3% | 623.27 ± 2.6% | 962.29 ± 0.7% | 31004.41 ± 0.1% | 571.95 ± 0.6% | 0.93 | 1.00 | 1.14 | 0.92 |
| literal: a word that is not there | 8 | 541.35 ± 0.3% | 584.39 ± 0.4% | 974.20 ± 0.5% | 460.26 ± 0.5% | 594.02 ± 1.4% | 909.20 ± 0.5% | 29276.20 ± 0.3% | 541.72 ± 0.1% | 0.93 | 1.00 | 1.18 | 0.91 |
| literal: one of four words | 26 | 232.93 ± 0.4% | 354.99 ± 0.5% | 467.86 ± 0.6% | 49.68 ± 0.7% | 237.64 ± 1.4% | 365.79 ± 0.2% | 15707.31 ± 0.2% | 233.13 ± 0.5% | 0.66 | 1.00 | 4.69 | 0.98 |
| literal: a word in any case | 11 | 431.71 ± 0.3% | 460.77 ± 0.2% | 665.96 ± 0.1% | 15.51 ± 0.2% | 637.65 ± 1.6% | refused | 23620.63 ± 0.5% | 431.40 ± 0.2% | 0.94 | 1.00 | 27.84 | 0.68 |
| literal: an href attribute | 12 | 302.38 ± 0.5% | 310.72 ± 0.3% | 393.39 ± 0.6% | 42.98 ± 0.8% | 491.66 ± 2.3% | 771.04 ± 0.6% | 22014.70 ± 0.2% | 302.37 ± 0.3% | 0.97 | 1.00 | 7.04 | 0.62 |
| literal: a word, second text | 10 | 496.32 ± 0.4% | 542.32 ± 0.4% | 862.11 ± 0.5% | 418.25 ± 2.3% | 532.37 ± 1.3% | 788.47 ± 0.4% | 27431.55 ± 0.2% | 496.85 ± 0.2% | 0.92 | 1.00 | 1.19 | 0.93 |
| class: two capitalized words | 23 | 436.18 ± 0.4% | 462.01 ± 0.4% | 672.82 ± 0.5% | 100.09 ± 0.1% | 502.19 ± 0.7% | 729.63 ± 0.4% | 6374.51 ± 0.1% | 436.19 ± 0.4% | 0.94 | 1.00 | 4.36 | 0.87 |
| class: a word that ends in ing | 9 | 539.84 ± 0.3% | 597.51 ± 0.5% | 1023.17 ± 0.3% | 133.44 ± 1.8% | 754.60 ± 1.7% | 1137.41 ± 0.4% | 15938.64 ± 0.1% | 539.31 ± 0.6% | 0.90 | 1.00 | 4.05 | 0.72 |
| class: a word in capitals | 16 | 508.39 ± 0.5% | 545.67 ± 0.3% | 878.58 ± 0.1% | 137.19 ± 1.5% | 748.67 ± 1.3% | 1045.68 ± 0.7% | 8386.61 ± 0.2% | 508.36 ± 0.1% | 0.93 | 1.00 | 3.71 | 0.68 |
| class: a number | 6 | 642.46 ± 0.2% | 703.74 ± 0.1% | 1345.21 ± 0.2% | 41.90 ± 0.8% | 1389.19 ± 1.0% | 1836.67 ± 1.4% | 22872.02 ± 0.1% | 642.26 ± 0.2% | 0.91 | 1.00 | 15.33 | 0.46 |
| class: two capitalized words, second text | 23 | 436.48 ± 0.4% | 462.27 ± 0.7% | 671.82 ± 0.5% | 99.56 ± 0.4% | 492.59 ± 2.7% | 728.43 ± 0.6% | 6379.21 ± 0.1% | 435.93 ± 0.2% | 0.94 | 1.00 | 4.38 | 0.89 |
| other: a word between two words | 13 | 492.95 ± 0.2% | 511.25 ± 0.2% | 777.72 ± 0.1% | 131.36 ± 0.2% | 493.74 ± 1.9% | 805.81 ± 0.4% | 14785.16 ± 0.0% | 492.79 ± 0.4% | 0.96 | 1.00 | 3.75 | 1.00 |
| other: a number before a unit, second text | 15 | 401.13 ± 0.2% | 439.03 ± 0.5% | 632.93 ± 0.4% | 39.30 ± 1.2% | 629.55 ± 1.4% | 890.57 ± 1.5% | 15417.18 ± 0.1% | 400.76 ± 0.2% | 0.91 | 1.00 | 10.21 | 0.64 |
| other: a heading's start tag | 13 | 321.47 ± 0.4% | 327.23 ± 0.6% | 419.33 ± 0.5% | 42.14 ± 0.4% | 625.24 ± 0.7% | 861.84 ± 0.3% | 18442.40 ± 0.1% | 321.84 ± 0.5% | 0.98 | 1.00 | 7.63 | 0.51 |
| other: a whole word | 11 | 517.12 ± 0.2% | 549.61 ± 0.3% | 869.75 ± 0.2% | 119.71 ± 1.2% | 559.80 ± 1.8% | 832.93 ± 1.0% | 26847.87 ± 0.1% | 517.22 ± 0.3% | 0.94 | 1.00 | 4.32 | 0.92 |
| other: a line's first word, second text | 17 | 505.22 ± 0.5% | 537.08 ± 0.3% | 853.07 ± 0.8% | 127.98 ± 0.2% | 704.44 ± 1.1% | refused | refused | 507.16 ± 0.7% | 0.94 | 1.00 | 3.95 | 0.72 |
| other: fourteen octets before an x | 16 | 102.63 ± 0.9% | 146.03 ± 0.3% | 164.53 ± 0.9% | 14.45 ± 0.6% | 447.89 ± 2.7% | 417.68 ± 1.4% | 12859.68 ± 0.1% | 102.44 ± 0.6% | 0.70 | 1.00 | 7.10 | 0.23 |
| other: a Greek word | 8 | 458.85 ± 0.2% | 600.78 ± 0.3% | 1052.57 ± 0.1% | 56.51 ± 0.9% | 1369.58 ± 1.2% | 1749.03 ± 0.2% | refused | 458.92 ± 0.3% | 0.76 | 1.00 | 8.12 | 0.34 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17058.18 ± 1.3% | not timed | not timed | 16054.62 ± 1.9% | 2011.10 ± 20.5% | not timed | not timed | 17070.73 ± 1.0% | | 1.00 | 1.06 | 8.48 |
| 01-literal/sherlock-casei-en | 522 | 11890.54 ± 3.8% | not timed | not timed | 3594.01 ± 0.3% | 32.53 ± 0.3% | not timed | not timed | 11916.53 ± 0.9% | | 1.00 | 3.31 | 365.57 |
| 01-literal/sherlock-ru | 724 | 17981.61 ± 0.9% | not timed | not timed | 17246.23 ± 0.5% | 1334.93 ± 14.5% | not timed | not timed | 17980.49 ± 0.5% | | 1.00 | 1.04 | 13.47 |
| 01-literal/sherlock-casei-ru | 746 | 6162.97 ± 0.4% | not timed | not timed | 3333.93 ± 0.0% | 31.67 ± 9.2% | not timed | not timed | 6167.27 ± 0.3% | | 1.00 | 1.85 | 194.60 |
| 01-literal/sherlock-zh | 30 | 18355.90 ± 0.3% | not timed | not timed | 18626.64 ± 1.6% | 2665.67 ± 8.5% | not timed | not timed | 18385.35 ± 2.7% | | 1.00 | 0.99 | 6.89 |
| 02-literal-alternate/sherlock-en | 714 | 6122.19 ± 0.9% | not timed | not timed | 3938.56 ± 0.2% | 16.44 ± 3.1% | not timed | not timed | 6138.28 ± 0.2% | | 1.00 | 1.55 | 372.47 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1974.15 ± 1.6% | not timed | not timed | 697.80 ± 0.2% | 11.11 ± 0.2% | not timed | not timed | 1981.25 ± 1.1% | | 1.00 | 2.83 | 177.63 |
| 02-literal-alternate/sherlock-ru | 899 | 5566.09 ± 0.2% | not timed | not timed | 3253.52 ± 0.2% | 22.57 ± 0.2% | not timed | not timed | 5562.93 ± 0.2% | | 1.00 | 1.71 | 246.58 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2059.36 ± 0.8% | not timed | not timed | 1229.69 ± 0.1% | 9.14 ± 0.2% | not timed | not timed | 2059.65 ± 0.8% | | 1.00 | 1.67 | 225.37 |
| 02-literal-alternate/sherlock-zh | 207 | 7314.91 ± 0.2% | not timed | not timed | 4154.14 ± 0.3% | 31.46 ± 0.1% | not timed | not timed | 7311.27 ± 0.3% | | 1.00 | 1.76 | 232.49 |
| 03-date/ascii | 111817 | 132.58 ± 0.7% | not timed | not timed | 96.03 ± 0.1% | 0.20 ± 5.9% | not timed | not timed | 132.70 ± 0.7% | | 1.00 | 1.38 | 665.66 |
| 04-ruff-noqa/real | 84 | 441.86 ± 0.1% | not timed | not timed | 467.38 ± 0.1% | 19.70 ± 1.6% | not timed | not timed | 441.91 ± 0.2% | | 1.00 | 0.95 | 22.43 |
| 04-ruff-noqa/tweaked | 44 | 832.64 ± 0.2% | not timed | not timed | 459.83 ± 0.1% | 361.63 ± 0.9% | not timed | not timed | 831.20 ± 0.1% | | 1.00 | 1.81 | 2.30 |
| 05-lexer-veryl/single | 124800 | 5.18 ± 2.5% | not timed | not timed | 5.16 ± 0.1% | 0.20 ± 4.5% | not timed | not timed | 5.31 ± 0.3% | | 0.98 | 1.00 | 25.61 |
| 06-cloud-flare-redos/original | 107 | 444.75 ± 9.3% | not timed | not timed | 217.07 ± 0.4% | 24.92 ± 0.5% | not timed | not timed | 444.70 ± 0.4% | | 1.00 | 2.05 | 17.84 |
| 06-cloud-flare-redos/simplified-short | 102 | 447.74 ± 2.1% | not timed | not timed | 227.87 ± 0.3% | 26.66 ± 5.0% | not timed | not timed | 446.56 ± 7.3% | | 1.00 | 1.96 | 16.79 |
| 06-cloud-flare-redos/simplified-long | 10000 | 628.07 ± 0.2% | not timed | not timed | 255.46 ± 0.0% | 28.81 ± 0.2% | not timed | not timed | 627.95 ± 1.4% | | 1.00 | 2.46 | 21.80 |
| 07-unicode-character-data/parse-line | 558784 | 231.73 ± 0.8% | not timed | not timed | 178.46 ± 0.1% | 42.76 ± 0.8% | not timed | not timed | 233.44 ± 0.5% | | 0.99 | 1.30 | 5.42 |
| 08-words/all-english | 56691 | 125.09 ± 1.0% | not timed | not timed | 83.26 ± 0.4% | 12.59 ± 12.1% | not timed | not timed | 125.40 ± 1.0% | | 1.00 | 1.50 | 9.94 |
| 08-words/long-english | 839 | 614.48 ± 0.5% | not timed | not timed | 596.54 ± 0.0% | 32.72 ± 0.2% | not timed | not timed | 616.58 ± 0.4% | | 1.00 | 1.03 | 18.78 |
| 09-aws-keys/full | 0 | 995.65 ± 0.1% | not timed | not timed | 477.69 ± 0.1% | 64.53 ± 0.1% | not timed | not timed | 995.45 ± 0.2% | | 1.00 | 2.08 | 15.43 |
| 09-aws-keys/quick | 0 | 959.81 ± 0.3% | not timed | not timed | 993.89 ± 0.2% | 417.45 ± 0.3% | not timed | not timed | 960.61 ± 0.1% | | 1.00 | 0.97 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 582.60 ± 2.0% | not timed | not timed | 514.90 ± 0.5% | 19.52 ± 0.7% | not timed | not timed | 580.35 ± 2.8% | | 1.00 | 1.13 | 29.85 |
| 10-bounded-repeat/letters-ru | 3475 | 504.56 ± 1.0% | not timed | not timed | 478.44 ± 0.1% | 22.57 ± 17.1% | not timed | not timed | 506.33 ± 1.1% | | 1.00 | 1.05 | 22.36 |
| 10-bounded-repeat/context | 53 | 107.08 ± 1.7% | not timed | not timed | 66.32 ± 0.5% | 19.80 ± 0.2% | not timed | not timed | 107.81 ± 1.4% | | 0.99 | 1.61 | 5.41 |
| 10-bounded-repeat/capitals | 11 | 634.35 ± 8.2% | not timed | not timed | 618.48 ± 0.3% | 36.47 ± 0.1% | not timed | not timed | 635.95 ± 8.3% | | 1.00 | 1.03 | 17.39 |
| 11-unstructured-to-json/extract | 600 | 90.03 ± 0.5% | not timed | not timed | 76.25 ± 0.6% | 49.12 ± 0.9% | not timed | not timed | 90.18 ± 0.5% | | 1.00 | 1.18 | 1.83 |
| 12-dictionary/single | 1 | 560.58 ± 1.8% | not timed | not timed | 560.64 ± 0.1% | 0.40 ± 0.1% | not timed | not timed | 560.95 ± 1.4% | | 1.00 | 1.00 | 1415.58 |
| 14-quadratic/1x | 100 | 22.13 ± 1.9% | not timed | not timed | 10.04 ± 0.2% | 0.98 ± 1.7% | not timed | not timed | 22.28 ± 1.1% | | 0.99 | 2.20 | 22.55 |
| 14-quadratic/2x | 200 | 19.86 ± 1.2% | not timed | not timed | 5.55 ± 0.1% | 0.53 ± 0.9% | not timed | not timed | 19.86 ± 0.8% | | 1.00 | 3.58 | 37.16 |
| 14-quadratic/10x | 1000 | 12.42 ± 0.4% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.7% | not timed | not timed | 12.41 ± 0.4% | | 1.00 | 10.25 | 107.21 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.09 ± 1.0% | not timed | not timed | 0.34 ± 0.6% | 0.55 ± 5.5% | not timed | not timed | 1.09 ± 1.8% | | 0.99 | 3.16 | 1.99 |
| 04-ruff-noqa/compile-real | 1 | 105.01 ± 1.1% | not timed | not timed | 13.84 ± 0.5% | 138.05 ± 2.7% | not timed | not timed | 105.18 ± 0.4% | | 1.00 | 7.58 | 0.76 |
| 05-lexer-veryl/compile-single | 1 | 14.47 ± 1.7% | not timed | not timed | 2.54 ± 2.0% | 6.44 ± 1.5% | not timed | not timed | 14.43 ± 1.1% | | 1.00 | 5.70 | 2.25 |
| 07-unicode-character-data/compile | 1 | 117.10 ± 2.1% | not timed | not timed | 26.04 ± 0.3% | 35.97 ± 2.5% | not timed | not timed | 117.37 ± 1.0% | | 1.00 | 4.50 | 3.26 |
| 09-aws-keys/compile-full | 1 | 53.91 ± 1.6% | not timed | not timed | 8.24 ± 1.4% | 23.10 ± 2.2% | not timed | not timed | 53.72 ± 0.7% | | 1.00 | 6.54 | 2.33 |
| 09-aws-keys/compile-quick | 1 | 187.08 ± 1.4% | not timed | not timed | 47.51 ± 0.1% | 132.28 ± 2.2% | not timed | not timed | 187.55 ± 0.3% | | 1.00 | 3.94 | 1.41 |
| 10-bounded-repeat/compile-context | 1 | 62.89 ± 1.4% | not timed | not timed | 11.13 ± 0.4% | 15.86 ± 3.2% | not timed | not timed | 62.81 ± 0.9% | | 1.00 | 5.65 | 3.96 |
| 10-bounded-repeat/compile-capitals | 1 | 77.35 ± 3.0% | not timed | not timed | 8.10 ± 0.4% | 23.84 ± 1.2% | not timed | not timed | 77.88 ± 2.3% | | 0.99 | 9.54 | 3.24 |
| 11-unstructured-to-json/compile | 1 | 180.23 ± 1.4% | not timed | not timed | 41.40 ± 0.5% | 66.77 ± 3.6% | not timed | not timed | 180.81 ± 0.8% | | 1.00 | 4.35 | 2.70 |
| 12-dictionary/compile-single | 1 | 0.34 ± 0.9% | not timed | not timed | 0.07 ± 17.7% | 0.10 ± 29.0% | not timed | not timed | 0.34 ± 1.6% | | 1.00 | 5.10 | 3.46 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.44 ± 0.4% | not timed | not timed | 6.54 ± 0.2% | 0.53 ± 13.3% | not timed | not timed | 7.54 ± 0.3% | | 0.99 | 1.14 | 14.05 |
| dictionary/search/english-10 | 690 | 369.06 ± 5.4% | not timed | not timed | 166.48 ± 0.3% | 0.00 ± 0.2% | not timed | not timed | 426.40 ± 6.5% | | 0.87 | 2.22 | 137545.68 |
| dictionary/search/english-15 | 15 | 559.56 ± 1.3% | not timed | not timed | 561.76 ± 0.1% | 0.36 ± 0.2% | not timed | not timed | 561.59 ± 1.3% | | 1.00 | 1.00 | 1533.96 |
| folly/awyer-inn-busted | 1 | 21170.72 ± 0.1% | not timed | not timed | 143.14 ± 0.1% | 44.00 ± 0.1% | not timed | not timed | 21141.34 ± 0.1% | | 1.00 | 147.90 | 481.15 |
| folly/literal-never-match-rare | 0 | 20971.39 ± 0.3% | not timed | not timed | 19706.91 ± 0.4% | 40388.18 ± 0.3% | not timed | not timed | 20981.05 ± 0.7% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12713.84 ± 2.2% | not timed | not timed | 19683.11 ± 5.0% | 2187.20 ± 1.1% | not timed | not timed | 12709.15 ± 2.8% | | 1.00 | 0.65 | 5.81 |
| folly/literal-never-match-tricksy | 1 | 8940.94 ± 0.2% | not timed | not timed | 4411.38 ± 1.0% | 3055.99 ± 0.2% | not timed | not timed | 8938.66 ± 0.2% | | 1.00 | 2.03 | 2.93 |
| grep/every-line | 239963 | 1306.50 ± 0.6% | not timed | not timed | 958.93 ± 0.6% | 380.20 ± 17.2% | not timed | not timed | 1314.22 ± 0.6% | | 0.99 | 1.36 | 3.44 |
| grep/long-words-ascii | 5073 | 527.91 ± 0.3% | not timed | not timed | 470.88 ± 0.2% | 45.90 ± 8.6% | not timed | not timed | 528.21 ± 0.4% | | 1.00 | 1.12 | 11.50 |
| imported/leipzig/twain | 811 | 18439.85 ± 4.7% | not timed | not timed | 18933.39 ± 2.5% | 11675.68 ± 12.0% | not timed | not timed | 18531.05 ± 1.9% | | 1.00 | 0.97 | 1.58 |
| imported/leipzig/twain-insensitive | 965 | 9566.30 ± 0.7% | not timed | not timed | 4221.64 ± 0.6% | 38.23 ± 0.7% | not timed | not timed | 9614.19 ± 1.7% | | 1.00 | 2.27 | 250.25 |
| imported/leipzig/shing | 1540 | 13794.28 ± 5.2% | not timed | not timed | 13062.49 ± 2.5% | 34.05 ± 0.1% | not timed | not timed | 13979.48 ± 2.7% | | 0.99 | 1.06 | 405.16 |
| imported/leipzig/huck-saw | 262 | 8079.59 ± 4.7% | not timed | not timed | 5499.45 ± 1.5% | 31.83 ± 0.2% | not timed | not timed | 8169.89 ± 3.9% | | 0.99 | 1.47 | 253.86 |
| imported/leipzig/word-ending-nn | 262 | 602.76 ± 0.3% | not timed | not timed | 616.35 ± 0.1% | 24.66 ± 0.3% | not timed | not timed | 603.75 ± 0.2% | | 1.00 | 0.98 | 24.44 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10123.44 ± 1.3% | not timed | not timed | 4423.33 ± 2.0% | 11.52 ± 0.1% | not timed | not timed | 10147.70 ± 4.4% | | 1.00 | 2.29 | 878.73 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7740.13 ± 2.0% | not timed | not timed | 5446.15 ± 1.1% | 16.84 ± 0.2% | not timed | not timed | 7814.29 ± 2.4% | | 0.99 | 1.42 | 459.64 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4170.00 ± 0.7% | not timed | not timed | 417.53 ± 1.2% | 11.11 ± 0.1% | not timed | not timed | 4167.15 ± 1.9% | | 1.00 | 9.99 | 375.26 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7236.37 ± 1.6% | not timed | not timed | 615.22 ± 0.1% | 11.11 ± 0.1% | not timed | not timed | 7260.12 ± 3.9% | | 1.00 | 11.76 | 651.43 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7051.10 ± 2.8% | not timed | not timed | 615.28 ± 0.0% | 9.71 ± 0.1% | not timed | not timed | 7033.80 ± 2.4% | | 1.00 | 11.46 | 726.25 |
| imported/leipzig/tom-river | 2 | 6390.25 ± 2.5% | not timed | not timed | 5090.26 ± 0.5% | 30.90 ± 0.0% | not timed | not timed | 6453.83 ± 1.9% | | 0.99 | 1.26 | 206.79 |
| imported/leipzig/ing | 78424 | 601.97 ± 0.5% | not timed | not timed | 571.10 ± 0.1% | 28.08 ± 3.8% | not timed | not timed | 601.53 ± 0.7% | | 1.00 | 1.05 | 21.44 |
| imported/leipzig/ing-whitespace | 55248 | 1918.80 ± 0.9% | not timed | not timed | 2039.39 ± 0.7% | 20.56 ± 2.9% | not timed | not timed | 1915.41 ± 0.2% | | 1.00 | 0.94 | 93.32 |
| imported/leipzig/awyer-inn | 209 | 6295.37 ± 0.8% | not timed | not timed | 4225.66 ± 1.2% | 22.72 ± 0.1% | not timed | not timed | 6345.22 ± 0.8% | | 0.99 | 1.49 | 277.08 |
| imported/leipzig/quotes-bounded | 8886 | 2361.01 ± 0.2% | not timed | not timed | 2951.59 ± 0.8% | 38.21 ± 0.1% | not timed | not timed | 2357.14 ± 0.6% | | 1.00 | 0.80 | 61.78 |
| imported/leipzig/non-ascii-alternate | 2 | 12579.34 ± 2.3% | not timed | not timed | 5616.27 ± 0.6% | 50.72 ± 0.1% | not timed | not timed | 12766.03 ± 1.6% | | 0.99 | 2.24 | 248.02 |
| imported/leipzig/math-symbols | 69 | 1987.41 ± 0.4% | not timed | not timed | 614.57 ± 0.1% | 36.40 ± 0.1% | not timed | not timed | 1987.78 ± 0.4% | | 1.00 | 3.23 | 54.60 |
| imported/leipzig/bounded-strings-ending-z | 0 | 574.72 ± 0.1% | not timed | not timed | 617.66 ± 0.1% | 22.59 ± 0.1% | not timed | not timed | 574.21 ± 0.2% | | 1.00 | 0.93 | 25.44 |
| imported/lh3lh3-reb/uri | 17549 | 916.03 ± 0.1% | not timed | not timed | 1080.55 ± 0.2% | 27.93 ± 2.3% | not timed | not timed | 916.60 ± 0.1% | | 1.00 | 0.85 | 32.80 |
| imported/lh3lh3-reb/email | 15057 | 1327.81 ± 0.1% | not timed | not timed | 1170.40 ± 0.2% | 30.91 ± 2.4% | not timed | not timed | 1329.85 ± 0.4% | | 1.00 | 1.13 | 42.96 |
| imported/lh3lh3-reb/date | 668 | 1106.55 ± 0.2% | not timed | not timed | 1047.51 ± 0.2% | 51.55 ± 4.0% | not timed | not timed | 1107.64 ± 0.2% | | 1.00 | 1.06 | 21.46 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 661.04 ± 0.1% | not timed | not timed | 422.39 ± 0.0% | 15.83 ± 1.3% | not timed | not timed | 659.75 ± 0.1% | | 1.00 | 1.56 | 41.75 |
| imported/mariomka/email | 92 | 23570.36 ± 1.2% | not timed | not timed | 29310.24 ± 0.6% | 32.86 ± 0.3% | not timed | not timed | 23470.23 ± 1.5% | | 1.00 | 0.80 | 717.31 |
| imported/mariomka/uri | 5301 | 5478.28 ± 1.0% | not timed | not timed | 6068.33 ± 0.3% | 32.70 ± 0.7% | not timed | not timed | 5496.59 ± 2.4% | | 1.00 | 0.90 | 167.55 |
| imported/mariomka/ip | 5 | 2557.61 ± 2.7% | not timed | not timed | 2927.27 ± 0.3% | 21.10 ± 0.2% | not timed | not timed | 2553.64 ± 3.0% | | 1.00 | 0.87 | 121.19 |
| imported/rsc/no-exponential | 0 | 610.41 ± 0.2% | not timed | not timed | 320.64 ± 0.1% | 23.90 ± 0.3% | not timed | not timed | 609.68 ± 0.1% | | 1.00 | 1.90 | 25.54 |
| imported/rsc/literal | 1 | 2368.43 ± 4.8% | not timed | not timed | 1618.11 ± 4.1% | 189.72 ± 16.5% | not timed | not timed | 2374.60 ± 5.2% | | 1.00 | 1.46 | 12.48 |
| imported/rsc/not-literal | 2 | 881.52 ± 0.1% | not timed | not timed | 718.61 ± 0.3% | 46.54 ± 9.6% | not timed | not timed | 881.42 ± 2.9% | | 1.00 | 1.23 | 18.94 |
| imported/rsc/match-class | 1 | 1726.43 ± 11.0% | not timed | not timed | 1665.10 ± 0.5% | 58.79 ± 1.0% | not timed | not timed | 1728.30 ± 0.2% | | 1.00 | 1.04 | 29.37 |
| imported/rsc/match-class-in-range | 1 | 1727.01 ± 2.8% | not timed | not timed | 2356.49 ± 4.1% | 59.09 ± 6.7% | not timed | not timed | 1729.02 ± 0.2% | | 1.00 | 0.73 | 29.23 |
| imported/rsc/match-class-unicode | 1 | 552.64 ± 2.0% | not timed | not timed | 516.19 ± 0.0% | 72.80 ± 7.7% | not timed | not timed | 552.67 ± 0.4% | | 1.00 | 1.07 | 7.59 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1442.70 ± 0.2% | not timed | not timed | 945.11 ± 0.1% | 228.99 ± 0.4% | not timed | not timed | 1443.23 ± 0.1% | | 1.00 | 1.53 | 6.30 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21573.32 ± 0.0% | not timed | not timed | 14160.37 ± 0.0% | 3429.47 ± 0.7% | not timed | not timed | 21644.28 ± 0.1% | | 1.00 | 1.52 | 6.29 |
| imported/rsc/anchored-literal-short-match | 4 | 717.41 ± 1.8% | not timed | not timed | 483.76 ± 0.5% | 83.80 ± 11.5% | not timed | not timed | 717.40 ± 1.5% | | 1.00 | 1.48 | 8.56 |
| imported/rsc/anchored-literal-long-match | 4 | 10726.33 ± 1.6% | not timed | not timed | 7263.17 ± 0.2% | 1273.20 ± 8.7% | not timed | not timed | 10775.14 ± 1.9% | | 1.00 | 1.48 | 8.42 |
| imported/rsc/one-pass-short | 17 | 423.90 ± 1.7% | not timed | not timed | 213.60 ± 0.1% | 31.15 ± 13.7% | not timed | not timed | 428.68 ± 6.2% | | 0.99 | 1.98 | 13.61 |
| imported/rsc/one-pass-short-not | 17 | 280.26 ± 1.7% | not timed | not timed | 219.14 ± 0.1% | 32.24 ± 10.7% | not timed | not timed | 279.83 ± 9.1% | | 1.00 | 1.28 | 8.69 |
| imported/rsc/one-pass-long-prefix | 26 | 361.07 ± 8.3% | not timed | not timed | 276.51 ± 0.1% | 98.48 ± 18.2% | not timed | not timed | 387.68 ± 2.0% | | 0.93 | 1.31 | 3.67 |
| imported/rsc/one-pass-long-prefix-not | 26 | 360.09 ± 3.6% | not timed | not timed | 279.47 ± 0.2% | 65.70 ± 16.4% | not timed | not timed | 388.38 ± 2.5% | | 0.93 | 1.29 | 5.48 |
| imported/rsc/long-needle1 | 31 | 21893.12 ± 0.2% | not timed | not timed | 20052.89 ± 0.1% | 3.77 ± 0.1% | not timed | not timed | 21881.36 ± 0.2% | | 1.00 | 1.09 | 5808.92 |
| imported/rsc/long-needle2 | 31 | 22072.96 ± 0.1% | not timed | not timed | 216.76 ± 0.2% | 3.77 ± 0.1% | not timed | not timed | 22065.06 ± 0.2% | | 1.00 | 101.83 | 5857.89 |
| imported/rsc/easy0-32 | 26 | 1414.68 ± 0.6% | not timed | not timed | 1577.82 ± 1.6% | 148.10 ± 23.4% | not timed | not timed | 1406.02 ± 1.7% | | 1.01 | 0.90 | 9.55 |
| imported/rsc/easy0-1k | 26 | 12833.90 ± 0.1% | not timed | not timed | 12613.25 ± 0.2% | 2306.80 ± 15.9% | not timed | not timed | 12831.09 ± 2.2% | | 1.00 | 1.02 | 5.56 |
| imported/rsc/easy0-32k | 26 | 22674.04 ± 0.1% | not timed | not timed | 20356.44 ± 0.2% | 18859.17 ± 6.5% | not timed | not timed | 22690.14 ± 11.3% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21253.72 ± 5.4% | not timed | not timed | 19280.66 ± 2.9% | 36002.53 ± 8.2% | not timed | not timed | 20873.04 ± 4.3% | | 1.02 | 1.10 | 0.59 |
| imported/rsc/easy1-32 | 19 | 803.87 ± 0.5% | not timed | not timed | 623.90 ± 0.8% | 139.24 ± 19.1% | not timed | not timed | 807.29 ± 8.9% | | 1.00 | 1.29 | 5.77 |
| imported/rsc/easy1-1k | 19 | 16519.98 ± 2.6% | not timed | not timed | 12816.99 ± 0.2% | 2486.21 ± 15.6% | not timed | not timed | 16534.94 ± 0.1% | | 1.00 | 1.29 | 6.64 |
| imported/rsc/easy1-32k | 19 | 517524.09 ± 0.3% | not timed | not timed | 403045.99 ± 0.1% | 20628.33 ± 0.1% | not timed | not timed | 518536.95 ± 0.1% | | 1.00 | 1.28 | 25.09 |
| imported/rsc/easy1-1mb | 19 | 16655512.59 ± 0.4% | not timed | not timed | 13025285.63 ± 0.1% | 38090.68 ± 2.6% | not timed | not timed | 16633725.93 ± 0.1% | | 1.00 | 1.28 | 437.26 |
| imported/rsc/medium-32 | 27 | 779.01 ± 2.6% | not timed | not timed | 636.35 ± 0.1% | 70.15 ± 11.8% | not timed | not timed | 775.20 ± 0.7% | | 1.00 | 1.22 | 11.11 |
| imported/rsc/medium-1k | 27 | 13891.93 ± 0.2% | not timed | not timed | 11326.89 ± 0.3% | 72.33 ± 0.1% | not timed | not timed | 13810.65 ± 0.3% | | 1.01 | 1.23 | 192.06 |
| imported/rsc/medium-32k | 27 | 433120.66 ± 1.3% | not timed | not timed | 347800.72 ± 0.2% | 48.74 ± 0.2% | not timed | not timed | 431316.01 ± 0.6% | | 1.00 | 1.25 | 8886.88 |
| imported/rsc/medium-1mb | 27 | 13866254.14 ± 0.7% | not timed | not timed | 11183926.76 ± 0.1% | 48.64 ± 0.2% | not timed | not timed | 13915624.27 ± 0.1% | | 1.00 | 1.24 | 285064.73 |
| imported/rsc/hard-32 | 58 | 422.62 ± 2.0% | not timed | not timed | 365.31 ± 0.1% | 49.82 ± 7.4% | not timed | not timed | 422.13 ± 0.1% | | 1.00 | 1.16 | 8.48 |
| imported/rsc/hard-1k | 27 | 13564.71 ± 0.2% | not timed | not timed | 11618.94 ± 0.2% | 40.89 ± 0.0% | not timed | not timed | 13593.14 ± 0.6% | | 1.00 | 1.17 | 331.76 |
| imported/rsc/hard-32k | 27 | 424322.21 ± 0.2% | not timed | not timed | 366120.59 ± 0.2% | 29.33 ± 0.2% | not timed | not timed | 423833.34 ± 0.4% | | 1.00 | 1.16 | 14469.09 |
| imported/rsc/hard-1mb | 51 | 8454743.80 ± 0.1% | not timed | not timed | 7243215.16 ± 0.2% | 29.36 ± 0.1% | not timed | not timed | 8367126.62 ± 0.2% | | 1.01 | 1.17 | 287961.54 |
| imported/rsc/reallyhard0-32 | 58 | 267.62 ± 0.1% | not timed | not timed | 223.50 ± 0.0% | 49.60 ± 8.5% | not timed | not timed | 268.15 ± 2.7% | | 1.00 | 1.20 | 5.40 |
| imported/rsc/reallyhard0-1k | 27 | 585.02 ± 0.3% | not timed | not timed | 584.68 ± 0.1% | 40.66 ± 0.1% | not timed | not timed | 582.50 ± 0.5% | | 1.00 | 1.00 | 14.39 |
| imported/rsc/reallyhard0-32k | 27 | 602.30 ± 0.6% | not timed | not timed | 617.40 ± 0.0% | 29.37 ± 0.1% | not timed | not timed | 600.24 ± 0.4% | | 1.00 | 0.98 | 20.51 |
| imported/rsc/reallyhard0-1mb | 51 | 567.17 ± 0.3% | not timed | not timed | 616.46 ± 0.2% | 29.41 ± 0.1% | not timed | not timed | 570.51 ± 0.5% | | 0.99 | 0.92 | 19.29 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.13 ± 2.2% | not timed | not timed | 196.48 ± 0.0% | 60.94 ± 17.9% | not timed | not timed | 292.15 ± 1.8% | | 1.00 | 1.49 | 4.79 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6615.24 ± 0.2% | not timed | not timed | 5919.63 ± 0.2% | 34.28 ± 1.1% | not timed | not timed | 6929.56 ± 0.0% | | 0.95 | 1.12 | 192.96 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21597.19 ± 0.1% | not timed | not timed | 19160.19 ± 0.0% | 25.10 ± 0.3% | not timed | not timed | 21744.72 ± 0.0% | | 0.99 | 1.13 | 860.44 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21074.98 ± 1.0% | not timed | not timed | 19488.37 ± 1.3% | 25.19 ± 0.2% | not timed | not timed | 21192.54 ± 0.6% | | 0.99 | 1.08 | 836.63 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.22 ± 1.9% | not timed | not timed | 211.99 ± 0.8% | 61.20 ± 14.1% | not timed | not timed | 284.96 ± 1.8% | | 1.00 | 1.35 | 4.66 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5878.51 ± 0.1% | not timed | not timed | 6187.41 ± 0.3% | 34.28 ± 1.5% | not timed | not timed | 5880.96 ± 0.1% | | 1.00 | 0.95 | 171.51 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21000.80 ± 0.5% | not timed | not timed | 19271.14 ± 0.3% | 24.53 ± 1.8% | not timed | not timed | 21075.55 ± 0.0% | | 1.00 | 1.09 | 856.09 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21045.05 ± 0.5% | not timed | not timed | 19590.55 ± 1.4% | 25.09 ± 0.3% | not timed | not timed | 21043.93 ± 0.6% | | 1.00 | 1.07 | 838.77 |
| imported/sherlock/name-sherlock | 776 | 19575.23 ± 3.7% | not timed | not timed | 18526.50 ± 0.5% | 8791.36 ± 23.0% | not timed | not timed | 19502.73 ± 3.2% | | 1.00 | 1.06 | 2.23 |
| imported/sherlock/name-holmes | 2766 | 14155.99 ± 4.6% | not timed | not timed | 15529.39 ± 0.5% | 3261.07 ± 5.8% | not timed | not timed | 14659.75 ± 5.5% | | 0.97 | 0.91 | 4.34 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19530.94 ± 2.2% | not timed | not timed | 18536.12 ± 0.2% | 8028.16 ± 33.6% | not timed | not timed | 19603.73 ± 0.5% | | 1.00 | 1.05 | 2.43 |
| imported/sherlock/name-sherlock-casei | 816 | 15315.95 ± 0.3% | not timed | not timed | 4005.31 ± 0.2% | 32.62 ± 0.2% | not timed | not timed | 15319.96 ± 0.4% | | 1.00 | 3.82 | 469.47 |
| imported/sherlock/name-holmes-casei | 2802 | 9213.29 ± 4.8% | not timed | not timed | 3318.89 ± 0.2% | 37.61 ± 0.2% | not timed | not timed | 9249.35 ± 1.8% | | 1.00 | 2.78 | 244.96 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12185.02 ± 0.7% | not timed | not timed | 3942.93 ± 0.1% | 32.55 ± 0.3% | not timed | not timed | 12195.72 ± 0.3% | | 1.00 | 3.09 | 374.33 |
| imported/sherlock/name-whitespace | 1461 | 15163.76 ± 5.6% | not timed | not timed | 14375.03 ± 0.2% | 7323.54 ± 22.7% | not timed | not timed | 15284.65 ± 7.0% | | 0.99 | 1.05 | 2.07 |
| imported/sherlock/name-alt1 | 1142 | 11573.20 ± 2.4% | not timed | not timed | 16157.79 ± 0.8% | 4148.77 ± 24.8% | not timed | not timed | 11585.09 ± 0.2% | | 1.00 | 0.72 | 2.79 |
| imported/sherlock/name-alt2 | 3542 | 8844.16 ± 0.3% | not timed | not timed | 3816.90 ± 0.3% | 31.27 ± 0.1% | not timed | not timed | 8850.28 ± 0.9% | | 1.00 | 2.32 | 282.85 |
| imported/sherlock/name-alt3 | 4507 | 5531.37 ± 0.4% | not timed | not timed | 3623.40 ± 0.2% | 9.96 ± 0.2% | not timed | not timed | 5540.37 ± 0.4% | | 1.00 | 1.53 | 555.43 |
| imported/sherlock/name-alt3-casei | 4593 | 1517.48 ± 1.8% | not timed | not timed | 284.88 ± 0.2% | 6.48 ± 0.2% | not timed | not timed | 1524.83 ± 1.4% | | 1.00 | 5.33 | 234.16 |
| imported/sherlock/name-alt4 | 3686 | 6358.93 ± 0.3% | not timed | not timed | 3784.97 ± 0.2% | 31.16 ± 0.2% | not timed | not timed | 6360.06 ± 0.3% | | 1.00 | 1.68 | 204.06 |
| imported/sherlock/name-alt4-casei | 4254 | 2783.11 ± 2.5% | not timed | not timed | 2579.27 ± 0.5% | 19.87 ± 2.7% | not timed | not timed | 2802.75 ± 11.3% | | 0.99 | 1.08 | 140.03 |
| imported/sherlock/name-alt5 | 4028 | 6353.29 ± 0.3% | not timed | not timed | 3737.98 ± 0.3% | 21.76 ± 0.2% | not timed | not timed | 6355.63 ± 0.4% | | 1.00 | 1.70 | 291.99 |
| imported/sherlock/name-alt5-casei | 4104 | 3500.22 ± 2.1% | not timed | not timed | 2226.67 ± 0.3% | 14.28 ± 0.1% | not timed | not timed | 3512.71 ± 1.3% | | 1.00 | 1.57 | 245.12 |
| imported/sherlock/no-match-uncommon | 0 | 21642.51 ± 0.4% | not timed | not timed | 19587.42 ± 0.7% | 36125.41 ± 0.7% | not timed | not timed | 21648.97 ± 0.5% | | 1.00 | 1.10 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19450.37 ± 0.3% | not timed | not timed | 19522.02 ± 0.6% | 1275.56 ± 1.1% | not timed | not timed | 19473.06 ± 0.4% | | 1.00 | 1.00 | 15.25 |
| imported/sherlock/no-match-really-common | 0 | 15218.16 ± 0.4% | not timed | not timed | 18723.79 ± 0.6% | 1279.11 ± 0.8% | not timed | not timed | 15198.01 ± 0.6% | | 1.00 | 0.81 | 11.90 |
| imported/sherlock/the-lower | 21654 | 2192.47 ± 1.1% | not timed | not timed | 2331.24 ± 0.4% | 237.71 ± 19.0% | not timed | not timed | 2192.95 ± 0.9% | | 1.00 | 0.94 | 9.22 |
| imported/sherlock/the-upper | 2223 | 12093.43 ± 1.5% | not timed | not timed | 13571.82 ± 1.0% | 2651.23 ± 8.2% | not timed | not timed | 12132.94 ± 1.8% | | 1.00 | 0.89 | 4.56 |
| imported/sherlock/the-casei | 23961 | 1899.50 ± 1.4% | not timed | not timed | 1308.89 ± 0.1% | 34.55 ± 34.3% | not timed | not timed | 1901.03 ± 0.3% | | 1.00 | 1.45 | 54.98 |
| imported/sherlock/everything-greedy | 581881 | 278.65 ± 0.8% | not timed | not timed | 165.62 ± 0.1% | 28.91 ± 34.8% | not timed | not timed | 280.02 ± 0.2% | | 1.00 | 1.68 | 9.64 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.44 ± 0.1% | not timed | not timed | 211.94 ± 0.2% | 32.96 ± 0.0% | not timed | not timed | 489.62 ± 0.2% | | 1.00 | 2.32 | 14.91 |
| imported/sherlock/letters | 447175 | 59.89 ± 7.7% | not timed | not timed | 32.82 ± 0.1% | 5.16 ± 19.8% | not timed | not timed | 60.27 ± 0.2% | | 0.99 | 1.82 | 11.62 |
| imported/sherlock/letters-upper | 14180 | 441.65 ± 1.1% | not timed | not timed | 370.62 ± 0.2% | 29.39 ± 30.6% | not timed | not timed | 444.70 ± 0.1% | | 0.99 | 1.19 | 15.02 |
| imported/sherlock/letters-lower | 432995 | 61.17 ± 0.4% | not timed | not timed | 34.01 ± 0.1% | 5.67 ± 22.8% | not timed | not timed | 61.39 ± 1.8% | | 1.00 | 1.80 | 10.79 |
| imported/sherlock/words | 447639 | 113.43 ± 2.9% | not timed | not timed | 83.22 ± 0.2% | 13.69 ± 6.1% | not timed | not timed | 113.17 ± 0.4% | | 1.00 | 1.36 | 8.29 |
| imported/sherlock/before-holmes | 4073 | 9685.10 ± 0.3% | not timed | not timed | 8510.88 ± 0.4% | 24.10 ± 1.1% | not timed | not timed | 10222.98 ± 0.9% | | 0.95 | 1.14 | 401.80 |
| imported/sherlock/before-after-holmes | 2593 | 9268.29 ± 0.7% | not timed | not timed | 9483.54 ± 0.3% | 24.26 ± 0.5% | not timed | not timed | 9650.60 ± 0.5% | | 0.96 | 0.98 | 382.12 |
| imported/sherlock/holmes-cochar-watson | 150 | 5212.96 ± 0.5% | not timed | not timed | 3417.71 ± 0.3% | 31.05 ± 0.1% | not timed | not timed | 5214.93 ± 0.3% | | 1.00 | 1.53 | 167.91 |
| imported/sherlock/holmes-coword-watson | 14309 | 1260.79 ± 6.2% | not timed | not timed | 1123.37 ± 0.3% | 6.80 ± 0.1% | not timed | not timed | 1241.54 ± 6.4% | | 1.02 | 1.12 | 185.50 |
| imported/sherlock/quotes | 14437 | 1469.99 ± 0.3% | not timed | not timed | 1746.32 ± 0.7% | 35.08 ± 0.2% | not timed | not timed | 1463.15 ± 0.3% | | 1.00 | 0.84 | 41.91 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17264.00 ± 0.6% | not timed | not timed | 15865.46 ± 1.0% | 36.90 ± 0.1% | not timed | not timed | 17235.64 ± 0.3% | | 1.00 | 1.09 | 467.91 |
| imported/sherlock/word-ending-n | 35297 | 475.14 ± 0.9% | not timed | not timed | 411.02 ± 0.0% | 23.51 ± 23.3% | not timed | not timed | 474.61 ± 0.2% | | 1.00 | 1.16 | 20.21 |
| imported/sherlock/repeated-class-negation | 2130 | 12448.73 ± 0.6% | not timed | not timed | 10865.09 ± 0.3% | 11.57 ± 0.1% | not timed | not timed | 12431.99 ± 0.5% | | 1.00 | 1.15 | 1076.38 |
| imported/sherlock/ing-suffix | 20547 | 557.82 ± 0.4% | not timed | not timed | 515.78 ± 0.3% | 28.84 ± 0.1% | not timed | not timed | 558.68 ± 0.2% | | 1.00 | 1.08 | 19.34 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1656.49 ± 0.4% | not timed | not timed | 2104.12 ± 0.1% | 20.52 ± 0.2% | not timed | not timed | 1659.15 ± 0.5% | | 1.00 | 0.79 | 80.74 |
| opt/accelerate/whole-line | 239963 | 458.56 ± 0.1% | not timed | not timed | 370.58 ± 0.4% | 92.00 ± 13.8% | not timed | not timed | 459.18 ± 0.4% | | 1.00 | 1.24 | 4.98 |
| opt/accelerate/non-dna | 16745 | 427.12 ± 0.8% | not timed | not timed | 400.18 ± 0.1% | 29.54 ± 20.4% | not timed | not timed | 430.64 ± 0.3% | | 0.99 | 1.07 | 14.46 |
| opt/backtrack/words-english | 40536 | 130.42 ± 0.2% | not timed | not timed | 94.13 ± 0.1% | 19.72 ± 9.0% | not timed | not timed | 130.53 ± 1.6% | | 1.00 | 1.39 | 6.61 |
| opt/fixed-length/too-small-ascii | 0 | 1345.94 ± 0.8% | not timed | not timed | 679.84 ± 2.5% | 79.78 ± 1.2% | not timed | not timed | 1352.02 ± 1.0% | | 1.00 | 1.98 | 16.87 |
| opt/fixed-length/too-big-ascii | 0 | 10549.91 ± 0.9% | not timed | not timed | 5822.24 ± 0.3% | 126.52 ± 0.1% | not timed | not timed | 10583.01 ± 0.2% | | 1.00 | 1.81 | 83.39 |
| opt/fixed-length/go33484-1 | 0 | 2022326.02 ± 1.0% | not timed | not timed | 1116763.10 ± 0.2% | 61855.04 ± 0.2% | not timed | not timed | 2002323.18 ± 0.9% | | 1.01 | 1.81 | 32.69 |
| opt/fixed-length/go33484-2 | 0 | 2035774.82 ± 0.5% | not timed | not timed | 1104807.09 ± 0.2% | 32481.13 ± 1.5% | not timed | not timed | 2016806.04 ± 1.4% | | 1.01 | 1.84 | 62.68 |
| opt/fixed-length/go33484-3 | 0 | 201501.78 ± 1.4% | not timed | not timed | 111812.77 ± 0.2% | 770.86 ± 0.3% | not timed | not timed | 199915.57 ± 1.2% | | 1.01 | 1.80 | 261.40 |
| opt/literal-alt/one-pattern | 1 | 558.96 ± 3.6% | not timed | not timed | 544.93 ± 0.5% | 0.39 ± 0.4% | not timed | not timed | 560.87 ± 1.6% | | 1.00 | 1.03 | 1419.53 |
| opt/onepass/fn-predicate | 916 | 375.99 ± 0.7% | not timed | not timed | 328.69 ± 0.2% | 201.71 ± 15.6% | not timed | not timed | 356.01 ± 0.9% | | 1.06 | 1.14 | 1.86 |
| opt/onepass/first-three-words-english | 35128 | 180.85 ± 10.0% | not timed | not timed | 198.94 ± 0.1% | 81.78 ± 9.4% | not timed | not timed | 183.45 ± 7.7% | | 0.99 | 0.91 | 2.21 |
| opt/prefilter/literal-english | 1 | 19835.02 ± 0.4% | not timed | not timed | 20002.80 ± 0.3% | 17542.69 ± 0.8% | not timed | not timed | 19864.96 ± 0.2% | | 1.00 | 0.99 | 1.13 |
| opt/prefilter/literal-casei-english | 1 | 13627.93 ± 0.2% | not timed | not timed | 4308.79 ± 0.1% | 32.80 ± 0.4% | not timed | not timed | 13623.99 ± 0.4% | | 1.00 | 3.16 | 415.44 |
| opt/prefilter/literal-russian | 1 | 20734.69 ± 1.5% | not timed | not timed | 19639.75 ± 0.8% | 3329.92 ± 0.4% | not timed | not timed | 20579.20 ± 1.5% | | 1.01 | 1.06 | 6.23 |
| opt/prefilter/literal-casei-russian | 1 | 8557.04 ± 0.8% | not timed | not timed | 3889.30 ± 0.2% | 31.79 ± 0.6% | not timed | not timed | 8566.08 ± 0.6% | | 1.00 | 2.20 | 269.17 |
| opt/prefilter/rust-functions | 948 | 6803.63 ± 0.1% | not timed | not timed | 8914.62 ± 0.3% | 1874.21 ± 0.6% | not timed | not timed | 6799.38 ± 0.3% | | 1.00 | 0.76 | 3.63 |
| opt/reverse-anchored/word-end | 1 | 29605194.73 ± 0.1% | not timed | not timed | 21432266.84 ± 0.4% | 49.09 ± 0.1% | not timed | not timed | 29633753.64 ± 0.1% | | 1.00 | 1.38 | 603137.43 |
| opt/reverse-inner/holmes | 2593 | 9248.00 ± 0.7% | not timed | not timed | 9497.56 ± 0.4% | 24.08 ± 1.0% | not timed | not timed | 9624.70 ± 0.5% | | 0.96 | 0.97 | 384.01 |
| opt/reverse-inner/email | 47 | 35894.44 ± 1.3% | not timed | not timed | 44816.18 ± 0.6% | 32.03 ± 1.1% | not timed | not timed | 36252.51 ± 2.7% | | 0.99 | 0.80 | 1120.63 |
| opt/reverse-inner/factored-prefix | 3542 | 592.75 ± 0.4% | not timed | not timed | 594.26 ± 0.1% | 12.50 ± 0.2% | not timed | not timed | 592.44 ± 0.2% | | 1.00 | 1.00 | 47.41 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20407.07 ± 0.2% | not timed | not timed | 616.41 ± 0.1% | 75.17 ± 0.2% | not timed | not timed | 20449.97 ± 0.1% | | 1.00 | 33.11 | 271.46 |
| opt/reverse-inner/no-quadratic-forward | 0 | 644.21 ± 6.0% | not timed | not timed | 286.84 ± 0.1% | 24.86 ± 0.2% | not timed | not timed | 672.28 ± 4.6% | | 0.96 | 2.25 | 25.92 |
| opt/reverse-suffix/holmes | 4073 | 9694.48 ± 0.5% | not timed | not timed | 8466.53 ± 0.3% | 24.10 ± 1.6% | not timed | not timed | 10240.83 ± 0.4% | | 0.95 | 1.15 | 402.19 |
| opt/reverse-suffix/no-quadratic | 0 | 20470.45 ± 0.3% | not timed | not timed | 616.07 ± 0.5% | 75.16 ± 0.1% | not timed | not timed | 20617.08 ± 0.1% | | 0.99 | 33.23 | 272.37 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.51 ± 10.8% | not timed | not timed | 131.01 ± 0.2% | 13.31 ± 14.9% | not timed | not timed | 160.35 ± 2.6% | | 0.99 | 1.22 | 11.98 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 161.58 ± 4.1% | not timed | not timed | 131.58 ± 0.1% | 12.98 ± 16.4% | not timed | not timed | 161.61 ± 0.2% | | 1.00 | 1.23 | 12.45 |
| reported/i1095-word-repetition/unicode-search | 512 | 204.09 ± 26.0% | not timed | not timed | 0.54 ± 0.2% | 112.20 ± 2.0% | not timed | not timed | 201.43 ± 23.3% | | 1.01 | 375.29 | 1.82 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.80 ± 0.2% | not timed | not timed | 294.54 ± 0.1% | 104.31 ± 8.2% | not timed | not timed | 321.78 ± 3.1% | | 1.00 | 1.09 | 3.08 |
| reported/i13-subset-regex/original-ascii | 4094 | 10226.08 ± 0.7% | not timed | not timed | 4509.47 ± 0.6% | 11.15 ± 0.1% | not timed | not timed | 10269.64 ± 0.9% | | 1.00 | 2.27 | 917.20 |
| reported/i13-subset-regex/original-unicode | 4094 | 10205.72 ± 0.7% | not timed | not timed | 245.83 ± 4.2% | 11.51 ± 0.2% | not timed | not timed | 10187.67 ± 3.1% | | 1.00 | 41.52 | 886.83 |
| reported/i13-subset-regex/big-ascii | 1955 | 9746.25 ± 2.1% | not timed | not timed | 67.89 ± 3.6% | 9.87 ± 0.1% | not timed | not timed | 9660.80 ± 2.6% | | 1.01 | 143.55 | 987.50 |
| reported/i13-subset-regex/big-unicode | 1955 | 9682.72 ± 2.6% | not timed | not timed | 12.24 ± 55.0% | 9.87 ± 0.2% | not timed | not timed | 9766.36 ± 2.7% | | 0.99 | 791.25 | 981.41 |
| reported/i13-subset-regex/huge-ascii | 55 | 9214.94 ± 2.3% | not timed | not timed | 11.02 ± 0.1% | 8.73 ± 0.2% | not timed | not timed | 9246.30 ± 2.7% | | 1.00 | 836.12 | 1056.08 |
| reported/i13-subset-regex/huge-unicode | 55 | 9176.85 ± 2.3% | not timed | not timed | 11.01 ± 0.4% | 8.72 ± 0.1% | not timed | not timed | 9193.19 ± 3.1% | | 1.00 | 833.74 | 1052.43 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.0% | not timed | not timed | 11.10 ± 0.1% | 8.71 ± 1.0% | not timed | not timed | 5.88 ± 0.1% | | 1.00 | 0.53 | 0.68 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.89 ± 0.1% | not timed | not timed | 11.02 ± 0.3% | 8.71 ± 0.2% | not timed | not timed | 5.87 ± 0.1% | | 1.00 | 0.53 | 0.68 |
| reported/i787-keywords/ascii | 5674 | 482.58 ± 0.4% | not timed | not timed | 104.43 ± 0.1% | 6.57 ± 0.2% | not timed | not timed | 482.25 ± 0.2% | | 1.00 | 4.62 | 73.51 |
| reported/i787-keywords/opt-ascii | 5674 | 482.58 ± 0.3% | not timed | not timed | 274.36 ± 0.3% | 10.34 ± 0.2% | not timed | not timed | 482.79 ± 0.4% | | 1.00 | 1.76 | 46.69 |
| slow/quadratic-regex-1x | 100 | 7.19 ± 0.2% | not timed | not timed | 4.99 ± 0.1% | 0.05 ± 0.3% | not timed | not timed | 7.18 ± 0.3% | | 1.00 | 1.44 | 145.84 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.3% | not timed | not timed | 2.76 ± 0.2% | 0.01 ± 0.2% | not timed | not timed | 3.44 ± 0.4% | | 1.00 | 1.24 | 269.90 |
| slow/quadratic-haystack-1x | 100 | 22.18 ± 6.8% | not timed | not timed | 10.08 ± 0.2% | 1.02 ± 13.5% | not timed | not timed | 22.23 ± 2.4% | | 1.00 | 2.20 | 21.84 |
| slow/quadratic-haystack-2x | 200 | 19.91 ± 0.8% | not timed | not timed | 5.55 ± 0.2% | 0.55 ± 0.9% | not timed | not timed | 19.87 ± 6.6% | | 1.00 | 3.59 | 36.51 |
| unicode/codepoints/any-one | 1112064 | 292.02 ± 0.3% | not timed | not timed | 177.22 ± 0.1% | 18.47 ± 9.3% | not timed | not timed | 292.96 ± 0.3% | | 1.00 | 1.65 | 15.81 |
| unicode/codepoints/any-all | 4382592 | 291.83 ± 0.4% | not timed | not timed | 246.68 ± 0.1% | 117.21 ± 0.1% | not timed | not timed | 291.52 ± 0.4% | | 1.00 | 1.18 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.74 ± 1.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.54 ± 0.4% | not timed | not timed | 616.37 ± 0.3% | 135.05 ± 0.4% | not timed | not timed | 604.00 ± 0.2% | | 1.00 | 0.98 | 4.47 |
| unicode/overlapping-words/ascii | 6156 | 45.07 ± 0.5% | not timed | not timed | 39.01 ± 0.1% | 3.96 ± 0.8% | not timed | not timed | 45.14 ± 0.4% | | 1.00 | 1.16 | 11.38 |
| unicode/overlapping-words/english | 6156 | 20.06 ± 2.6% | not timed | not timed | 3.40 ± 0.2% | 2.34 ± 0.9% | not timed | not timed | 18.17 ± 0.2% | | 1.10 | 5.91 | 8.55 |
| unicode/overlapping-words/russian | 5710 | 9.83 ± 5.0% | not timed | not timed | 3.18 ± 0.6% | 6.31 ± 9.6% | not timed | not timed | 9.03 ± 0.4% | | 1.09 | 3.09 | 1.56 |
| unicode/word/boundary-any-english | 450561 | 125.88 ± 7.6% | not timed | not timed | 83.34 ± 0.2% | 11.81 ± 25.5% | not timed | not timed | 125.84 ± 0.8% | | 1.00 | 1.51 | 10.66 |
| unicode/word/boundary-long-english | 3466 | 607.41 ± 0.1% | not timed | not timed | 603.31 ± 0.1% | 32.55 ± 0.8% | not timed | not timed | 606.48 ± 0.2% | | 1.00 | 1.01 | 18.66 |
| unicode/word/around-holmes-english | 27 | 18230.08 ± 0.2% | not timed | not timed | 19874.80 ± 0.1% | 22.27 ± 1.4% | not timed | not timed | 18316.25 ± 0.3% | | 1.00 | 0.92 | 818.43 |
| wild/bibleref/long | 874 | 567.27 ± 0.2% | not timed | not timed | 584.52 ± 0.1% | 6.62 ± 0.3% | not timed | not timed | 566.87 ± 0.2% | | 1.00 | 0.97 | 85.65 |
| wild/bibleref/short | 30 | 27.88 ± 5.8% | not timed | not timed | 31.38 ± 0.2% | 14.14 ± 11.2% | not timed | not timed | 27.93 ± 3.6% | | 1.00 | 0.89 | 1.97 |
| wild/bibleref/line | 874 | 394.46 ± 0.2% | not timed | not timed | 218.28 ± 0.1% | 9.25 ± 0.2% | not timed | not timed | 392.99 ± 0.1% | | 1.00 | 1.81 | 42.63 |
| wild/caddy/caddy | 6 | 413.43 ± 9.0% | not timed | not timed | 243.83 ± 0.2% | 68.05 ± 13.3% | not timed | not timed | 413.83 ± 0.1% | | 1.00 | 1.70 | 6.07 |
| wild/dot-star-capture/rust-src-tools | 6 | 1060.35 ± 0.7% | not timed | not timed | 350.48 ± 0.4% | 13.58 ± 0.4% | not timed | not timed | 1058.21 ± 0.7% | | 1.00 | 3.03 | 78.09 |
| wild/ruff/noqa | 84 | 441.62 ± 0.3% | not timed | not timed | 463.56 ± 0.1% | 19.60 ± 2.2% | not timed | not timed | 441.29 ± 0.2% | | 1.00 | 0.95 | 22.53 |
| wild/ruff/unnecessary-coding-comment | 16 | 982.04 ± 0.4% | not timed | not timed | 704.10 ± 0.2% | 136.04 ± 10.9% | not timed | not timed | 982.18 ± 0.4% | | 1.00 | 1.39 | 7.22 |
| wild/ruff/string-quote-prefix | 2972 | 1417.80 ± 0.7% | not timed | not timed | 439.02 ± 0.2% | 376.56 ± 30.2% | not timed | not timed | 1416.88 ± 0.7% | | 1.00 | 3.23 | 3.77 |
| wild/ruff/space-around-operator | 1224378 | 223.13 ± 1.9% | not timed | not timed | 187.83 ± 0.1% | 18.44 ± 2.3% | not timed | not timed | 223.49 ± 1.8% | | 1.00 | 1.19 | 12.10 |
| wild/ruff/shebang | 282 | 1019.18 ± 0.4% | not timed | not timed | 328.36 ± 0.1% | 111.50 ± 9.2% | not timed | not timed | 1019.01 ± 0.5% | | 1.00 | 3.10 | 9.14 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13427.83 ± 0.1% | not timed | not timed | 13744.03 ± 0.5% | 6881.38 ± 0.4% | not timed | not timed | 13442.85 ± 0.5% | | 1.00 | 0.98 | 1.95 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12817.62 ± 0.2% | not timed | not timed | 13341.40 ± 0.4% | 6366.31 ± 0.5% | not timed | not timed | 12812.15 ± 0.2% | | 1.00 | 0.96 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12563.88 ± 0.5% | not timed | not timed | 13572.64 ± 0.8% | 6594.05 ± 1.2% | not timed | not timed | 12587.66 ± 0.9% | | 1.00 | 0.93 | 1.91 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9686.03 ± 0.3% | not timed | not timed | 13466.93 ± 0.4% | 6709.09 ± 0.4% | not timed | not timed | 9686.49 ± 0.4% | | 1.00 | 0.72 | 1.44 |
| wild/url/search | 234965 | 458.30 ± 0.3% | not timed | not timed | 64.64 ± 0.5% | 2.23 ± 0.5% | not timed | not timed | 458.84 ± 1.0% | | 1.00 | 7.09 | 205.80 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 2.7% | not timed | not timed | 0.01 ± 1.2% | 0.01 ± 18.9% | not timed | not timed | 0.03 ± 7.8% | | 0.98 | 3.00 | 4.11 |
| dictionary/compile/english-15 | 1 | 0.34 ± 4.7% | not timed | not timed | 0.07 ± 0.9% | 0.10 ± 6.9% | not timed | not timed | 0.34 ± 20.4% | | 1.00 | 5.09 | 3.36 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.22 ± 14.8% | not timed | not timed | 0.02 ± 0.9% | 36.11 ± 6.6% | not timed | not timed | 0.21 ± 2.6% | | 1.03 | 11.97 | 0.0061 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.46 ± 1.8% | not timed | not timed | 11.55 ± 0.3% | 50.80 ± 18.3% | not timed | not timed | 46.34 ± 2.6% | | 1.00 | 4.02 | 0.91 |
| reported/i787-keywords/compile | 1 | 35.70 ± 5.3% | not timed | not timed | 2.11 ± 0.8% | 16.46 ± 35.3% | not timed | not timed | 35.83 ± 5.1% | | 1.00 | 16.91 | 2.17 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 365.19 ± 1.8% | not timed | not timed | 124.04 ± 0.3% | 567.17 ± 7.1% | not timed | not timed | 371.06 ± 1.7% | | 0.98 | 2.94 | 0.64 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 44.81 ± 1.9% | not timed | not timed | 4.11 ± 0.5% | 43.23 ± 11.9% | not timed | not timed | 45.48 ± 22.5% | | 0.99 | 10.89 | 1.04 |
| unicode/compile/one-letter | 53 | 6.47 ± 13.4% | not timed | not timed | 4.56 ± 0.8% | 64.49 ± 2.9% | not timed | not timed | 6.55 ± 14.1% | | 0.99 | 1.42 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.01 ± 18.1% | not timed | not timed | 0.10 ± 0.8% | 66.04 ± 11.0% | not timed | not timed | 1.02 ± 12.5% | | 0.99 | 10.16 | 0.0153 |
| unicode/compile/fifty-letters-ascii | 1 | 221.70 ± 3.6% | not timed | not timed | 52.06 ± 0.1% | 203.45 ± 40.5% | not timed | not timed | 225.90 ± 3.6% | | 0.98 | 4.26 | 1.09 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 347.68 ± 8.8% | not timed | not timed | 47.40 ± 0.2% | 655.98 ± 30.0% | not timed | not timed | 356.09 ± 0.8% | | 0.98 | 7.34 | 0.53 |
| unicode/compile/match-every-line-ascii | 4 | 620.70 ± 7.7% | not timed | not timed | 145.22 ± 0.2% | 672.94 ± 28.1% | not timed | not timed | 627.21 ± 4.1% | | 0.99 | 4.27 | 0.92 |
| unicode/compile/negated-class-matches-codepoint | 1 | 309.67 ± 6.3% | not timed | not timed | 48.73 ± 0.4% | 1088.41 ± 25.9% | not timed | not timed | 312.36 ± 6.8% | | 0.99 | 6.35 | 0.28 |
| wild/bibleref/compile | 3 | 5.63 ± 19.5% | not timed | not timed | 1.91 ± 1.0% | 31.59 ± 15.7% | not timed | not timed | 5.80 ± 22.4% | | 0.97 | 2.94 | 0.18 |
| wild/url/compile | 1 | 0.48 ± 14.9% | not timed | not timed | 0.14 ± 0.3% | 0.45 ± 8.0% | not timed | not timed | 0.55 ± 15.7% | | 0.87 | 3.36 | 1.08 |

