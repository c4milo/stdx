# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261207.209.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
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
| literal: a word | 217 | 18949.06 ± 1.4% | 10599.58 ± 0.6% | 29.21 ± 0.3% | 17901.33 ± 2.4% | 9141.25 ± 7.3% | 17.37 ± 0.4% | 86.02 ± 0.4% | 19005.11 ± 2.0% | 1.79 | 1.00 | 1.06 | 2.07 |
| literal: a word that is not there | 0 | 21556.80 ± 1.7% | 9708.24 ± 0.4% | 29.27 ± 0.5% | 19325.41 ± 2.0% | 28135.28 ± 2.3% | 17.20 ± 0.3% | 81.95 ± 0.2% | 21380.66 ± 1.5% | 2.22 | 1.01 | 1.12 | 0.77 |
| literal: one of four words | 661 | 6437.72 ± 0.4% | 1773.07 ± 0.2% | 15.64 ± 0.3% | 3944.26 ± 0.2% | 21.83 ± 0.1% | 5.24 ± 0.2% | 6.77 ± 0.4% | 6446.51 ± 0.8% | 3.63 | 1.00 | 1.63 | 294.90 |
| literal: a word in any case | 217 | 14136.61 ± 1.5% | 1904.70 ± 0.3% | 21.91 ± 0.2% | 3966.70 ± 0.3% | 38.02 ± 0.6% | refused | differs | 14106.34 ± 1.4% | 7.42 | 1.00 | 3.56 | 371.83 |
| literal: an href attribute | 33 | 15535.01 ± 1.0% | 611.49 ± 0.5% | 27.23 ± 0.2% | 16800.54 ± 2.3% | 2246.42 ± 0.6% | 13.27 ± 0.2% | 75.39 ± 0.2% | 15541.45 ± 0.8% | 25.41 | 1.00 | 0.92 | 6.92 |
| literal: a word, second text | 123 | 19786.82 ± 2.9% | 4513.25 ± 0.5% | 28.95 ± 0.2% | 18227.96 ± 2.3% | 7568.88 ± 5.9% | 19.58 ± 0.6% | 69.16 ± 0.3% | 19514.21 ± 1.2% | 4.38 | 1.01 | 1.09 | 2.61 |
| class: two capitalized words | 1331 | 1152.93 ± 0.5% | 600.77 ± 0.7% | 27.22 ± 0.2% | 585.91 ± 0.0% | 40.70 ± 0.1% | 14.81 ± 0.3% | 68.37 ± 1.1% | 1151.32 ± 0.3% | 1.92 | 1.00 | 1.97 | 28.33 |
| class: a word that ends in ing | 3399 | 577.05 ± 0.4% | 575.50 ± 0.5% | 18.69 ± 0.1% | 548.26 ± 0.2% | 29.64 ± 1.2% | 8.18 ± 0.2% | 18.20 ± 0.4% | 577.80 ± 0.5% | 1.00 | 1.00 | 1.05 | 19.47 |
| class: a word in capitals | 2332 | 1529.22 ± 0.2% | 608.01 ± 0.5% | 28.71 ± 0.2% | 572.59 ± 0.1% | 43.58 ± 15.9% | 17.18 ± 0.3% | 82.84 ± 0.2% | 1534.86 ± 0.6% | 2.52 | 1.00 | 2.67 | 35.09 |
| class: a number | 8288 | 2587.06 ± 0.6% | 847.75 ± 0.1% | 28.40 ± 0.3% | 1730.46 ± 0.1% | 43.41 ± 17.5% | 0.56 ± 0.2% | 56.61 ± 0.2% | 2590.03 ± 0.7% | 3.05 | 1.00 | 1.50 | 59.59 |
| class: two capitalized words, second text | 5359 | 522.22 ± 0.8% | 528.20 ± 0.2% | 24.63 ± 0.1% | 486.04 ± 0.1% | 35.42 ± 7.0% | 16.64 ± 0.3% | 63.67 ± 0.3% | 521.21 ± 0.3% | 0.99 | 1.00 | 1.07 | 14.75 |
| other: a word between two words | 6104 | 788.28 ± 0.4% | 601.12 ± 0.3% | 24.60 ± 0.2% | 739.35 ± 0.1% | 107.00 ± 10.3% | 11.27 ± 0.2% | 69.36 ± 0.2% | 790.13 ± 0.3% | 1.31 | 1.00 | 1.07 | 7.37 |
| other: a number before a unit, second text | 1481 | 6145.80 ± 1.2% | 1132.61 ± 0.2% | 27.51 ± 0.0% | 5662.05 ± 0.3% | 40.80 ± 9.3% | 17.78 ± 0.2% | 66.82 ± 0.4% | 6161.20 ± 0.5% | 5.43 | 1.00 | 1.09 | 150.62 |
| other: a heading's start tag | 110 | 13915.74 ± 1.5% | 743.54 ± 0.2% | 28.38 ± 0.2% | 1710.33 ± 0.4% | 1565.08 ± 6.6% | 16.10 ± 0.4% | 88.28 ± 0.2% | 14007.13 ± 0.5% | 18.72 | 0.99 | 8.14 | 8.89 |
| other: a whole word | 217 | 15921.98 ± 1.3% | 601.75 ± 1.0% | 29.43 ± 0.5% | 14507.63 ± 1.2% | 49.29 ± 0.2% | 13.43 ± 0.1% | 55.86 ± 0.5% | 15991.26 ± 1.1% | 26.46 | 1.00 | 1.10 | 323.01 |
| other: a line's first word, second text | 3716 | 2597.76 ± 0.5% | 592.33 ± 0.4% | 31.40 ± 0.3% | 1708.87 ± 0.5% | 62.91 ± 7.3% | refused | refused | 2599.35 ± 0.8% | 4.39 | 1.00 | 1.52 | 41.29 |
| other: fourteen octets before an x | 87 | 21858.30 ± 1.4% | 250.11 ± 0.3% | 7.58 ± 0.0% | 3926.40 ± 0.8% | 10.64 ± 0.1% | differs | 17.66 ± 0.1% | 21589.21 ± 8.6% | 87.39 | 1.01 | 5.57 | 2053.80 |
| other: a Greek word | 21815 | 529.70 ± 0.5% | 425.20 ± 0.1% | 38.95 ± 0.1% | 290.08 ± 0.3% | 49.36 ± 11.8% | differs | refused | 528.61 ± 0.3% | 1.25 | 1.00 | 1.83 | 10.73 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.63 ± 0.4% | 29.65 ± 0.3% | 1.01 ± 0.1% | 19.77 ± 0.6% | 2.77 ± 0.7% | differs | 3.98 ± 0.1% | 29.62 ± 0.3% | 1.00 | 1.00 | 1.50 | 10.70 |
| a UUID | 32895 | 24.85 ± 0.2% | 24.66 ± 0.2% | 0.83 ± 0.2% | 15.14 ± 0.5% | 3.10 ± 0.1% | 0.72 ± 0.3% | 3.60 ± 0.5% | 24.68 ± 0.1% | 1.01 | 1.01 | 1.64 | 8.02 |
| an IPv4 address | 33176 | 39.19 ± 0.1% | 39.19 ± 0.1% | 2.30 ± 0.2% | 29.28 ± 0.8% | 6.66 ± 0.1% | differs | 4.15 ± 0.0% | 39.18 ± 0.1% | 1.00 | 1.00 | 1.34 | 5.88 |
| a date and time | 32954 | 34.12 ± 0.2% | 34.34 ± 0.3% | 1.62 ± 0.2% | 21.42 ± 0.7% | 7.05 ± 0.2% | 1.19 ± 0.2% | 7.08 ± 0.1% | 34.19 ± 0.0% | 0.99 | 1.00 | 1.59 | 4.84 |
| a field path | 32606 | 33.04 ± 0.1% | 33.01 ± 0.1% | 1.14 ± 0.2% | 23.20 ± 0.5% | 3.52 ± 0.5% | differs | 2.90 ± 0.2% | 33.01 ± 0.2% | 1.00 | 1.00 | 1.42 | 9.39 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.15 ± 0.3% | 11.21 ± 0.3% | 11.14 ± 0.4% | 10.53 ± 0.4% | 4.96 ± 2.2% | 0.90 ± 0.8% | none | 11.20 ± 0.9% | 0.99 | 1.00 | 1.06 | 2.25 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 216.27 ± 0.0% | 216.36 ± 0.1% | 258.64 ± 0.2% | 86.78 ± 0.7% | 220.36 ± 0.9% | 485.67 ± 0.6% | 3749.08 ± 0.7% | 216.29 ± 0.2% | 1.00 | 1.00 | 2.49 | 0.98 |
| a UUID | 62 | 148.64 ± 0.2% | 148.64 ± 0.0% | 167.70 ± 0.2% | 45.86 ± 0.6% | 98.73 ± 0.9% | 185.44 ± 2.4% | 4472.47 ± 1.0% | 148.73 ± 0.2% | 1.00 | 1.00 | 3.24 | 1.51 |
| an IPv4 address | 29 | 402.49 ± 0.2% | 403.36 ± 0.6% | 580.31 ± 0.3% | 78.90 ± 1.6% | 130.20 ± 1.4% | 306.14 ± 2.0% | 7651.81 ± 0.2% | 401.86 ± 0.7% | 1.00 | 1.00 | 5.10 | 3.09 |
| a date and time | 56 | 276.56 ± 0.3% | 276.49 ± 0.3% | 349.43 ± 0.2% | 73.85 ± 0.2% | 135.80 ± 1.3% | 330.98 ± 0.4% | 4937.43 ± 0.6% | 276.23 ± 0.1% | 1.00 | 1.00 | 3.74 | 2.04 |
| a field path | 39 | 217.70 ± 0.3% | 217.68 ± 0.4% | 260.28 ± 0.2% | 79.66 ± 0.7% | 204.65 ± 0.4% | 522.89 ± 0.5% | 4842.14 ± 0.7% | 217.58 ± 0.2% | 1.00 | 1.00 | 2.73 | 1.06 |
| literal: a word | 7 | 541.76 ± 0.7% | 578.61 ± 0.3% | 1028.18 ± 0.5% | 489.82 ± 0.5% | 629.03 ± 1.0% | 961.86 ± 0.5% | 30394.51 ± 0.1% | 541.40 ± 0.4% | 0.94 | 1.00 | 1.11 | 0.86 |
| literal: a word that is not there | 8 | 517.32 ± 0.2% | 553.19 ± 0.2% | 956.65 ± 0.1% | 450.54 ± 0.2% | 599.76 ± 1.8% | 907.37 ± 0.6% | 29017.13 ± 0.3% | 516.93 ± 0.5% | 0.94 | 1.00 | 1.15 | 0.86 |
| literal: one of four words | 26 | 217.85 ± 0.3% | 333.31 ± 0.3% | 448.87 ± 0.3% | 50.92 ± 0.5% | 242.67 ± 1.6% | 379.79 ± 0.6% | 15571.34 ± 0.4% | 218.03 ± 0.1% | 0.65 | 1.00 | 4.28 | 0.90 |
| literal: a word in any case | 11 | 415.58 ± 0.3% | 440.61 ± 0.2% | 660.24 ± 0.3% | 15.29 ± 0.4% | 650.40 ± 1.5% | refused | 23582.85 ± 0.4% | 415.80 ± 0.2% | 0.94 | 1.00 | 27.19 | 0.64 |
| literal: an href attribute | 12 | 290.41 ± 0.5% | 298.82 ± 0.4% | 388.33 ± 0.5% | 45.40 ± 0.2% | 499.76 ± 1.4% | 780.95 ± 0.6% | 21627.60 ± 0.2% | 290.06 ± 0.5% | 0.97 | 1.00 | 6.40 | 0.58 |
| literal: a word, second text | 10 | 473.48 ± 0.6% | 513.30 ± 0.3% | 844.90 ± 0.6% | 397.80 ± 0.1% | 534.46 ± 1.1% | 807.48 ± 0.4% | 26982.86 ± 0.1% | 474.26 ± 0.4% | 0.92 | 1.00 | 1.19 | 0.89 |
| class: two capitalized words | 23 | 418.01 ± 0.5% | 444.28 ± 0.6% | 664.61 ± 0.4% | 101.06 ± 2.6% | 503.69 ± 1.7% | 753.55 ± 0.3% | 6354.76 ± 0.1% | 417.79 ± 0.3% | 0.94 | 1.00 | 4.14 | 0.83 |
| class: a word that ends in ing | 9 | 504.77 ± 0.3% | 563.60 ± 0.3% | 996.46 ± 0.1% | 132.79 ± 0.5% | 757.12 ± 0.5% | 1084.36 ± 0.7% | 15786.79 ± 0.1% | 505.76 ± 0.4% | 0.90 | 1.00 | 3.80 | 0.67 |
| class: a word in capitals | 16 | 479.24 ± 0.0% | 516.32 ± 0.2% | 864.45 ± 0.2% | 135.41 ± 1.2% | 754.22 ± 0.6% | 1001.22 ± 1.5% | 8341.93 ± 0.1% | 479.59 ± 0.1% | 0.93 | 1.00 | 3.54 | 0.64 |
| class: a number | 6 | 603.57 ± 0.1% | 661.99 ± 0.2% | 1317.89 ± 0.1% | 41.89 ± 0.9% | 1398.52 ± 2.4% | 1872.92 ± 0.9% | 22715.49 ± 0.1% | 603.42 ± 0.3% | 0.91 | 1.00 | 14.41 | 0.43 |
| class: two capitalized words, second text | 23 | 417.84 ± 0.5% | 444.05 ± 0.4% | 665.68 ± 0.3% | 102.46 ± 2.9% | 501.92 ± 1.7% | 764.24 ± 0.6% | 6354.60 ± 0.1% | 417.57 ± 0.4% | 0.94 | 1.00 | 4.08 | 0.83 |
| other: a word between two words | 13 | 469.66 ± 0.4% | 485.56 ± 0.2% | 763.39 ± 0.1% | 132.68 ± 0.9% | 503.14 ± 1.3% | 808.56 ± 0.8% | 14665.29 ± 0.1% | 469.39 ± 0.4% | 0.97 | 1.00 | 3.54 | 0.93 |
| other: a number before a unit, second text | 15 | 377.05 ± 0.2% | 414.09 ± 0.4% | 607.69 ± 0.4% | 39.57 ± 0.7% | 636.56 ± 1.0% | 883.62 ± 0.2% | 15228.52 ± 0.2% | 377.54 ± 0.1% | 0.91 | 1.00 | 9.53 | 0.59 |
| other: a heading's start tag | 13 | 305.71 ± 0.4% | 310.29 ± 0.8% | 408.61 ± 0.4% | 43.75 ± 0.7% | 628.60 ± 2.4% | 877.54 ± 0.4% | 18086.99 ± 0.1% | 306.14 ± 0.4% | 0.99 | 1.00 | 6.99 | 0.49 |
| other: a whole word | 11 | 491.12 ± 0.2% | 519.56 ± 0.3% | 850.62 ± 0.2% | 119.34 ± 0.4% | 562.71 ± 1.6% | 837.77 ± 0.6% | 26682.24 ± 0.2% | 490.82 ± 0.5% | 0.95 | 1.00 | 4.12 | 0.87 |
| other: a line's first word, second text | 17 | 483.99 ± 0.6% | 513.37 ± 0.3% | 847.65 ± 0.3% | 129.32 ± 0.1% | 711.28 ± 1.2% | refused | refused | 484.42 ± 0.8% | 0.94 | 1.00 | 3.74 | 0.68 |
| other: fourteen octets before an x | 16 | 101.07 ± 0.5% | 143.02 ± 0.7% | 163.51 ± 0.9% | 14.76 ± 0.2% | 452.00 ± 0.9% | 415.25 ± 0.2% | 12749.63 ± 0.2% | 100.93 ± 0.3% | 0.71 | 1.00 | 6.85 | 0.22 |
| other: a Greek word | 8 | 411.05 ± 0.3% | 561.84 ± 0.3% | 1011.99 ± 0.8% | 59.05 ± 0.4% | 1378.11 ± 0.5% | 1877.20 ± 0.4% | refused | 411.49 ± 0.2% | 0.73 | 1.00 | 6.96 | 0.30 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 16967.63 ± 1.1% | not timed | not timed | 15738.34 ± 1.9% | 1910.03 ± 24.5% | not timed | not timed | 16968.93 ± 1.4% | | 1.00 | 1.08 | 8.88 |
| 01-literal/sherlock-casei-en | 522 | 11836.79 ± 2.8% | not timed | not timed | 3594.27 ± 0.2% | 32.42 ± 14.7% | not timed | not timed | 11736.70 ± 2.1% | | 1.01 | 3.29 | 365.12 |
| 01-literal/sherlock-ru | 724 | 17968.09 ± 0.3% | not timed | not timed | 17207.06 ± 0.7% | 1389.99 ± 21.2% | not timed | not timed | 17984.11 ± 0.5% | | 1.00 | 1.04 | 12.93 |
| 01-literal/sherlock-casei-ru | 746 | 6164.78 ± 0.2% | not timed | not timed | 3329.94 ± 0.1% | 31.75 ± 0.5% | not timed | not timed | 6173.94 ± 0.3% | | 1.00 | 1.85 | 194.17 |
| 01-literal/sherlock-zh | 30 | 18044.85 ± 1.5% | not timed | not timed | 18323.54 ± 2.2% | 2654.78 ± 13.2% | not timed | not timed | 18076.62 ± 1.0% | | 1.00 | 0.98 | 6.80 |
| 02-literal-alternate/sherlock-en | 714 | 6141.82 ± 0.8% | not timed | not timed | 3933.22 ± 0.2% | 16.66 ± 0.1% | not timed | not timed | 6138.02 ± 0.7% | | 1.00 | 1.56 | 368.57 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1976.33 ± 1.6% | not timed | not timed | 697.45 ± 0.2% | 11.03 ± 0.4% | not timed | not timed | 1983.94 ± 1.0% | | 1.00 | 2.83 | 179.25 |
| 02-literal-alternate/sherlock-ru | 899 | 5552.06 ± 0.2% | not timed | not timed | 3250.47 ± 0.1% | 22.66 ± 0.3% | not timed | not timed | 5562.44 ± 0.2% | | 1.00 | 1.71 | 245.06 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2057.03 ± 0.6% | not timed | not timed | 1233.02 ± 0.2% | 9.14 ± 0.1% | not timed | not timed | 2055.88 ± 0.6% | | 1.00 | 1.67 | 225.03 |
| 02-literal-alternate/sherlock-zh | 207 | 7335.13 ± 0.7% | not timed | not timed | 4161.98 ± 0.3% | 31.54 ± 0.2% | not timed | not timed | 7345.90 ± 0.4% | | 1.00 | 1.76 | 232.56 |
| 03-date/ascii | 111817 | 132.61 ± 0.7% | not timed | not timed | 96.28 ± 0.1% | 0.20 ± 2.0% | not timed | not timed | 132.85 ± 1.3% | | 1.00 | 1.38 | 654.34 |
| 04-ruff-noqa/real | 84 | 444.61 ± 0.4% | not timed | not timed | 459.41 ± 0.1% | 19.51 ± 1.6% | not timed | not timed | 445.51 ± 0.1% | | 1.00 | 0.97 | 22.79 |
| 04-ruff-noqa/tweaked | 44 | 842.41 ± 0.2% | not timed | not timed | 460.50 ± 0.1% | 365.00 ± 0.8% | not timed | not timed | 842.64 ± 0.2% | | 1.00 | 1.83 | 2.31 |
| 05-lexer-veryl/single | 124800 | 5.54 ± 3.4% | not timed | not timed | 5.06 ± 0.2% | 0.21 ± 2.1% | not timed | not timed | 5.55 ± 0.3% | | 1.00 | 1.09 | 26.81 |
| 06-cloud-flare-redos/original | 107 | 445.00 ± 0.2% | not timed | not timed | 217.14 ± 0.1% | 24.82 ± 0.3% | not timed | not timed | 444.88 ± 0.2% | | 1.00 | 2.05 | 17.93 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.81 ± 0.2% | not timed | not timed | 228.80 ± 0.1% | 26.78 ± 0.3% | not timed | not timed | 444.58 ± 0.2% | | 1.00 | 1.95 | 16.65 |
| 06-cloud-flare-redos/simplified-long | 10000 | 628.15 ± 0.2% | not timed | not timed | 253.53 ± 0.6% | 28.93 ± 0.1% | not timed | not timed | 627.99 ± 0.1% | | 1.00 | 2.48 | 21.71 |
| 07-unicode-character-data/parse-line | 558784 | 236.30 ± 2.2% | not timed | not timed | 172.83 ± 0.1% | 42.34 ± 3.5% | not timed | not timed | 236.40 ± 0.4% | | 1.00 | 1.37 | 5.58 |
| 08-words/all-english | 56691 | 125.26 ± 0.9% | not timed | not timed | 83.10 ± 0.1% | 11.86 ± 5.9% | not timed | not timed | 124.86 ± 0.5% | | 1.00 | 1.51 | 10.56 |
| 08-words/long-english | 839 | 616.60 ± 0.5% | not timed | not timed | 597.70 ± 0.1% | 32.66 ± 12.0% | not timed | not timed | 617.00 ± 0.4% | | 1.00 | 1.03 | 18.88 |
| 09-aws-keys/full | 0 | 1000.70 ± 0.2% | not timed | not timed | 461.35 ± 0.1% | 64.42 ± 0.2% | not timed | not timed | 1001.37 ± 0.1% | | 1.00 | 2.17 | 15.53 |
| 09-aws-keys/quick | 0 | 962.81 ± 0.1% | not timed | not timed | 989.46 ± 0.2% | 419.11 ± 2.0% | not timed | not timed | 963.84 ± 0.2% | | 1.00 | 0.97 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 584.31 ± 2.1% | not timed | not timed | 517.24 ± 0.3% | 19.32 ± 0.5% | not timed | not timed | 584.14 ± 1.4% | | 1.00 | 1.13 | 30.24 |
| 10-bounded-repeat/letters-ru | 3475 | 505.44 ± 1.7% | not timed | not timed | 480.29 ± 0.3% | 21.71 ± 9.8% | not timed | not timed | 506.48 ± 0.9% | | 1.00 | 1.05 | 23.28 |
| 10-bounded-repeat/context | 53 | 106.15 ± 1.8% | not timed | not timed | 65.67 ± 0.5% | 19.43 ± 0.2% | not timed | not timed | 107.14 ± 2.6% | | 0.99 | 1.62 | 5.46 |
| 10-bounded-repeat/capitals | 11 | 634.88 ± 8.3% | not timed | not timed | 615.69 ± 0.1% | 36.59 ± 0.1% | not timed | not timed | 636.10 ± 8.1% | | 1.00 | 1.03 | 17.35 |
| 11-unstructured-to-json/extract | 600 | 89.41 ± 1.1% | not timed | not timed | 77.23 ± 0.4% | 49.03 ± 0.8% | not timed | not timed | 89.93 ± 0.4% | | 0.99 | 1.16 | 1.82 |
| 12-dictionary/single | 1 | 561.06 ± 1.6% | not timed | not timed | 560.40 ± 0.1% | 0.41 ± 0.2% | not timed | not timed | 561.76 ± 1.5% | | 1.00 | 1.00 | 1382.82 |
| 14-quadratic/1x | 100 | 22.72 ± 1.3% | not timed | not timed | 10.04 ± 0.1% | 0.98 ± 4.1% | not timed | not timed | 22.73 ± 2.6% | | 1.00 | 2.26 | 23.20 |
| 14-quadratic/2x | 200 | 20.22 ± 1.0% | not timed | not timed | 5.54 ± 0.2% | 0.53 ± 0.7% | not timed | not timed | 20.20 ± 0.8% | | 1.00 | 3.65 | 38.29 |
| 14-quadratic/10x | 1000 | 12.47 ± 0.5% | not timed | not timed | 1.21 ± 0.2% | 0.12 ± 1.8% | not timed | not timed | 12.41 ± 0.3% | | 1.00 | 10.28 | 108.08 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.12 ± 0.7% | not timed | not timed | 0.34 ± 0.6% | 0.54 ± 4.7% | not timed | not timed | 1.12 ± 1.4% | | 1.00 | 3.27 | 2.08 |
| 04-ruff-noqa/compile-real | 1 | 103.71 ± 1.1% | not timed | not timed | 13.75 ± 0.5% | 135.37 ± 1.1% | not timed | not timed | 104.84 ± 0.5% | | 0.99 | 7.54 | 0.77 |
| 05-lexer-veryl/compile-single | 1 | 14.61 ± 1.1% | not timed | not timed | 2.52 ± 0.6% | 6.32 ± 1.2% | not timed | not timed | 14.56 ± 1.7% | | 1.00 | 5.79 | 2.31 |
| 07-unicode-character-data/compile | 1 | 115.88 ± 1.2% | not timed | not timed | 26.13 ± 0.3% | 35.32 ± 1.6% | not timed | not timed | 116.10 ± 1.6% | | 1.00 | 4.43 | 3.28 |
| 09-aws-keys/compile-full | 1 | 54.11 ± 0.3% | not timed | not timed | 8.35 ± 0.6% | 23.00 ± 1.0% | not timed | not timed | 54.01 ± 0.5% | | 1.00 | 6.48 | 2.35 |
| 09-aws-keys/compile-quick | 1 | 183.11 ± 1.4% | not timed | not timed | 47.93 ± 0.4% | 132.02 ± 2.5% | not timed | not timed | 183.65 ± 1.4% | | 1.00 | 3.82 | 1.39 |
| 10-bounded-repeat/compile-context | 1 | 63.86 ± 1.4% | not timed | not timed | 11.17 ± 0.2% | 15.70 ± 1.3% | not timed | not timed | 63.96 ± 1.1% | | 1.00 | 5.72 | 4.07 |
| 10-bounded-repeat/compile-capitals | 1 | 77.69 ± 0.9% | not timed | not timed | 8.14 ± 0.3% | 23.27 ± 3.3% | not timed | not timed | 77.96 ± 1.8% | | 1.00 | 9.54 | 3.34 |
| 11-unstructured-to-json/compile | 1 | 179.48 ± 1.0% | not timed | not timed | 40.83 ± 1.1% | 66.16 ± 2.0% | not timed | not timed | 180.88 ± 0.5% | | 0.99 | 4.40 | 2.71 |
| 12-dictionary/compile-single | 1 | 0.35 ± 0.6% | not timed | not timed | 0.07 ± 1.1% | 0.09 ± 18.3% | not timed | not timed | 0.35 ± 0.5% | | 1.00 | 5.15 | 3.76 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.66 ± 0.5% | not timed | not timed | 6.36 ± 0.2% | 0.59 ± 22.1% | not timed | not timed | 7.64 ± 0.2% | | 1.00 | 1.20 | 13.00 |
| dictionary/search/english-10 | 690 | 427.65 ± 6.6% | not timed | not timed | 164.70 ± 0.8% | 0.00 ± 0.6% | not timed | not timed | 426.67 ± 6.5% | | 1.00 | 2.60 | 162512.30 |
| dictionary/search/english-15 | 15 | 557.97 ± 1.6% | not timed | not timed | 560.65 ± 0.2% | 0.37 ± 0.3% | not timed | not timed | 559.68 ± 1.4% | | 1.00 | 1.00 | 1516.21 |
| folly/awyer-inn-busted | 1 | 21102.62 ± 0.1% | not timed | not timed | 143.42 ± 0.1% | 43.95 ± 0.2% | not timed | not timed | 21172.11 ± 0.1% | | 1.00 | 147.14 | 480.20 |
| folly/literal-never-match-rare | 0 | 21023.14 ± 1.3% | not timed | not timed | 19735.41 ± 1.0% | 40618.50 ± 1.7% | not timed | not timed | 21072.31 ± 0.2% | | 1.00 | 1.07 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12828.20 ± 1.9% | not timed | not timed | 19653.40 ± 1.0% | 2197.96 ± 0.7% | not timed | not timed | 12812.71 ± 0.7% | | 1.00 | 0.65 | 5.84 |
| folly/literal-never-match-tricksy | 1 | 8973.92 ± 0.2% | not timed | not timed | 4411.23 ± 0.2% | 3039.31 ± 1.0% | not timed | not timed | 8983.79 ± 0.1% | | 1.00 | 2.03 | 2.95 |
| grep/every-line | 239963 | 1309.05 ± 0.4% | not timed | not timed | 957.84 ± 0.3% | 367.30 ± 16.5% | not timed | not timed | 1311.70 ± 0.4% | | 1.00 | 1.37 | 3.56 |
| grep/long-words-ascii | 5073 | 526.73 ± 0.3% | not timed | not timed | 468.99 ± 0.2% | 46.33 ± 6.2% | not timed | not timed | 525.70 ± 0.1% | | 1.00 | 1.12 | 11.37 |
| imported/leipzig/twain | 811 | 18842.29 ± 0.7% | not timed | not timed | 19493.15 ± 0.6% | 11800.00 ± 11.3% | not timed | not timed | 18946.04 ± 0.9% | | 0.99 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9638.79 ± 2.2% | not timed | not timed | 4245.75 ± 0.3% | 37.74 ± 1.0% | not timed | not timed | 9724.63 ± 1.9% | | 0.99 | 2.27 | 255.43 |
| imported/leipzig/shing | 1540 | 14334.49 ± 3.2% | not timed | not timed | 13415.46 ± 0.7% | 34.04 ± 0.1% | not timed | not timed | 14681.94 ± 4.1% | | 0.98 | 1.07 | 421.07 |
| imported/leipzig/huck-saw | 262 | 8249.18 ± 2.6% | not timed | not timed | 5599.53 ± 0.2% | 31.59 ± 0.1% | not timed | not timed | 8389.25 ± 2.7% | | 0.98 | 1.47 | 261.17 |
| imported/leipzig/word-ending-nn | 262 | 603.19 ± 0.1% | not timed | not timed | 617.91 ± 0.3% | 24.74 ± 0.4% | not timed | not timed | 604.13 ± 0.2% | | 1.00 | 0.98 | 24.38 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10177.35 ± 0.7% | not timed | not timed | 4422.75 ± 1.5% | 11.52 ± 0.1% | not timed | not timed | 10177.90 ± 1.4% | | 1.00 | 2.30 | 883.34 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7746.44 ± 1.0% | not timed | not timed | 5421.72 ± 2.0% | 16.94 ± 2.5% | not timed | not timed | 7740.03 ± 3.9% | | 1.00 | 1.43 | 457.24 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4144.06 ± 1.0% | not timed | not timed | 412.91 ± 3.7% | 11.08 ± 0.1% | not timed | not timed | 4114.22 ± 2.3% | | 1.01 | 10.04 | 374.04 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7338.69 ± 3.0% | not timed | not timed | 614.84 ± 0.2% | 11.14 ± 0.0% | not timed | not timed | 7356.88 ± 2.4% | | 1.00 | 11.94 | 658.68 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7145.52 ± 2.5% | not timed | not timed | 615.40 ± 0.1% | 9.72 ± 0.0% | not timed | not timed | 7151.87 ± 4.7% | | 1.00 | 11.61 | 735.23 |
| imported/leipzig/tom-river | 2 | 6409.67 ± 1.8% | not timed | not timed | 5108.58 ± 0.6% | 31.02 ± 0.1% | not timed | not timed | 6457.03 ± 2.8% | | 0.99 | 1.25 | 206.60 |
| imported/leipzig/ing | 78424 | 602.58 ± 1.0% | not timed | not timed | 571.80 ± 0.3% | 28.29 ± 2.8% | not timed | not timed | 602.28 ± 0.6% | | 1.00 | 1.05 | 21.30 |
| imported/leipzig/ing-whitespace | 55248 | 1927.92 ± 0.7% | not timed | not timed | 2043.42 ± 0.2% | 20.46 ± 2.6% | not timed | not timed | 1926.83 ± 0.7% | | 1.00 | 0.94 | 94.24 |
| imported/leipzig/awyer-inn | 209 | 6209.52 ± 1.5% | not timed | not timed | 4209.40 ± 2.6% | 22.57 ± 0.1% | not timed | not timed | 6283.17 ± 1.7% | | 0.99 | 1.48 | 275.13 |
| imported/leipzig/quotes-bounded | 8886 | 2353.46 ± 0.5% | not timed | not timed | 2927.71 ± 1.0% | 38.25 ± 0.1% | not timed | not timed | 2353.41 ± 0.2% | | 1.00 | 0.80 | 61.53 |
| imported/leipzig/non-ascii-alternate | 2 | 12786.36 ± 3.2% | not timed | not timed | 5646.49 ± 0.4% | 50.54 ± 0.1% | not timed | not timed | 12717.21 ± 2.2% | | 1.01 | 2.26 | 253.01 |
| imported/leipzig/math-symbols | 69 | 1982.60 ± 0.5% | not timed | not timed | 613.60 ± 0.3% | 36.60 ± 0.1% | not timed | not timed | 1988.82 ± 0.9% | | 1.00 | 3.23 | 54.16 |
| imported/leipzig/bounded-strings-ending-z | 0 | 571.24 ± 0.1% | not timed | not timed | 614.78 ± 0.1% | 22.48 ± 0.3% | not timed | not timed | 575.20 ± 0.3% | | 0.99 | 0.93 | 25.41 |
| imported/lh3lh3-reb/uri | 17549 | 916.63 ± 0.1% | not timed | not timed | 1067.04 ± 0.2% | 28.07 ± 2.3% | not timed | not timed | 917.52 ± 0.2% | | 1.00 | 0.86 | 32.65 |
| imported/lh3lh3-reb/email | 15057 | 1320.72 ± 0.1% | not timed | not timed | 1155.31 ± 0.3% | 30.87 ± 2.1% | not timed | not timed | 1322.96 ± 0.1% | | 1.00 | 1.14 | 42.78 |
| imported/lh3lh3-reb/date | 668 | 1101.66 ± 0.2% | not timed | not timed | 1034.60 ± 0.2% | 49.93 ± 3.8% | not timed | not timed | 1101.89 ± 0.2% | | 1.00 | 1.06 | 22.06 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 657.64 ± 0.1% | not timed | not timed | 423.78 ± 0.0% | 15.74 ± 1.3% | not timed | not timed | 656.80 ± 0.1% | | 1.00 | 1.55 | 41.77 |
| imported/mariomka/email | 92 | 23279.03 ± 1.9% | not timed | not timed | 28934.92 ± 3.1% | 32.79 ± 0.2% | not timed | not timed | 23321.07 ± 2.9% | | 1.00 | 0.80 | 709.94 |
| imported/mariomka/uri | 5301 | 5501.99 ± 1.5% | not timed | not timed | 6005.15 ± 0.4% | 32.68 ± 0.3% | not timed | not timed | 5551.01 ± 2.2% | | 0.99 | 0.92 | 168.35 |
| imported/mariomka/ip | 5 | 2552.57 ± 3.1% | not timed | not timed | 2948.66 ± 1.0% | 21.02 ± 0.3% | not timed | not timed | 2547.33 ± 3.8% | | 1.00 | 0.87 | 121.46 |
| imported/rsc/no-exponential | 0 | 603.83 ± 0.1% | not timed | not timed | 318.11 ± 0.2% | 23.87 ± 0.1% | not timed | not timed | 608.70 ± 0.1% | | 0.99 | 1.90 | 25.30 |
| imported/rsc/literal | 1 | 2229.15 ± 17.5% | not timed | not timed | 1649.60 ± 0.3% | 213.37 ± 14.1% | not timed | not timed | 2406.32 ± 13.0% | | 0.93 | 1.35 | 10.45 |
| imported/rsc/not-literal | 2 | 876.00 ± 0.3% | not timed | not timed | 733.26 ± 0.6% | 46.32 ± 0.9% | not timed | not timed | 876.85 ± 9.4% | | 1.00 | 1.19 | 18.91 |
| imported/rsc/match-class | 1 | 1719.31 ± 3.6% | not timed | not timed | 1610.94 ± 0.3% | 58.50 ± 13.7% | not timed | not timed | 1720.51 ± 0.4% | | 1.00 | 1.07 | 29.39 |
| imported/rsc/match-class-in-range | 1 | 1722.99 ± 0.6% | not timed | not timed | 2433.76 ± 0.8% | 59.66 ± 0.3% | not timed | not timed | 1723.48 ± 0.4% | | 1.00 | 0.71 | 28.88 |
| imported/rsc/match-class-unicode | 1 | 553.12 ± 0.2% | not timed | not timed | 514.89 ± 0.1% | 72.47 ± 7.9% | not timed | not timed | 551.97 ± 2.3% | | 1.00 | 1.07 | 7.63 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1443.19 ± 0.2% | not timed | not timed | 953.20 ± 0.1% | 228.99 ± 0.3% | not timed | not timed | 1442.67 ± 0.1% | | 1.00 | 1.51 | 6.30 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21636.20 ± 0.1% | not timed | not timed | 14354.53 ± 0.1% | 3431.25 ± 0.5% | not timed | not timed | 21662.06 ± 0.1% | | 1.00 | 1.51 | 6.31 |
| imported/rsc/anchored-literal-short-match | 4 | 718.02 ± 2.3% | not timed | not timed | 491.33 ± 0.3% | 85.84 ± 13.4% | not timed | not timed | 718.53 ± 2.1% | | 1.00 | 1.46 | 8.37 |
| imported/rsc/anchored-literal-long-match | 4 | 10760.35 ± 1.6% | not timed | not timed | 7447.57 ± 0.3% | 1273.33 ± 8.7% | not timed | not timed | 10797.46 ± 0.1% | | 1.00 | 1.44 | 8.45 |
| imported/rsc/one-pass-short | 17 | 426.18 ± 6.3% | not timed | not timed | 216.58 ± 0.2% | 29.79 ± 11.7% | not timed | not timed | 427.56 ± 1.5% | | 1.00 | 1.97 | 14.31 |
| imported/rsc/one-pass-short-not | 17 | 280.08 ± 2.6% | not timed | not timed | 227.29 ± 0.1% | 32.61 ± 10.8% | not timed | not timed | 278.49 ± 2.0% | | 1.01 | 1.23 | 8.59 |
| imported/rsc/one-pass-long-prefix | 26 | 372.63 ± 5.6% | not timed | not timed | 284.25 ± 0.2% | 95.81 ± 16.3% | not timed | not timed | 385.33 ± 1.4% | | 0.97 | 1.31 | 3.89 |
| imported/rsc/one-pass-long-prefix-not | 26 | 382.13 ± 6.7% | not timed | not timed | 285.64 ± 0.2% | 66.62 ± 19.9% | not timed | not timed | 380.20 ± 2.6% | | 1.01 | 1.34 | 5.74 |
| imported/rsc/long-needle1 | 31 | 21894.44 ± 0.2% | not timed | not timed | 20100.26 ± 0.2% | 3.74 ± 0.3% | not timed | not timed | 21889.55 ± 0.2% | | 1.00 | 1.09 | 5847.34 |
| imported/rsc/long-needle2 | 31 | 22045.46 ± 0.1% | not timed | not timed | 216.70 ± 0.1% | 3.75 ± 0.1% | not timed | not timed | 22047.74 ± 0.2% | | 1.00 | 101.73 | 5883.58 |
| imported/rsc/easy0-32 | 26 | 1392.91 ± 1.6% | not timed | not timed | 1647.59 ± 0.2% | 148.11 ± 14.7% | not timed | not timed | 1405.06 ± 1.0% | | 0.99 | 0.85 | 9.40 |
| imported/rsc/easy0-1k | 26 | 12876.01 ± 1.9% | not timed | not timed | 12744.50 ± 0.2% | 2308.15 ± 12.3% | not timed | not timed | 12855.34 ± 1.4% | | 1.00 | 1.01 | 5.58 |
| imported/rsc/easy0-32k | 26 | 22679.77 ± 1.7% | not timed | not timed | 20367.04 ± 0.1% | 18822.28 ± 30.4% | not timed | not timed | 22688.98 ± 0.1% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21276.26 ± 2.2% | not timed | not timed | 19496.54 ± 1.9% | 35977.82 ± 3.7% | not timed | not timed | 21349.50 ± 2.0% | | 1.00 | 1.09 | 0.59 |
| imported/rsc/easy1-32 | 19 | 797.21 ± 2.0% | not timed | not timed | 641.13 ± 0.4% | 129.18 ± 21.9% | not timed | not timed | 797.17 ± 2.2% | | 1.00 | 1.24 | 6.17 |
| imported/rsc/easy1-1k | 19 | 16405.77 ± 2.2% | not timed | not timed | 13041.48 ± 0.2% | 2493.19 ± 15.5% | not timed | not timed | 16360.04 ± 0.1% | | 1.00 | 1.26 | 6.58 |
| imported/rsc/easy1-32k | 19 | 513218.31 ± 0.2% | not timed | not timed | 408863.89 ± 0.2% | 20528.61 ± 0.2% | not timed | not timed | 512611.38 ± 0.1% | | 1.00 | 1.26 | 25.00 |
| imported/rsc/easy1-1mb | 19 | 16493438.15 ± 0.1% | not timed | not timed | 13117054.11 ± 0.2% | 33206.94 ± 2.1% | not timed | not timed | 16444316.15 ± 0.1% | | 1.00 | 1.26 | 496.69 |
| imported/rsc/medium-32 | 27 | 774.33 ± 1.7% | not timed | not timed | 641.98 ± 0.1% | 70.01 ± 11.6% | not timed | not timed | 764.01 ± 1.1% | | 1.01 | 1.21 | 11.06 |
| imported/rsc/medium-1k | 27 | 13856.89 ± 0.5% | not timed | not timed | 11324.86 ± 0.3% | 72.11 ± 0.1% | not timed | not timed | 13847.11 ± 0.5% | | 1.00 | 1.22 | 192.18 |
| imported/rsc/medium-32k | 27 | 428579.01 ± 0.8% | not timed | not timed | 352812.16 ± 0.4% | 46.63 ± 0.3% | not timed | not timed | 430688.07 ± 0.6% | | 1.00 | 1.21 | 9190.76 |
| imported/rsc/medium-1mb | 27 | 13865685.67 ± 0.2% | not timed | not timed | 11404059.66 ± 0.2% | 48.77 ± 0.2% | not timed | not timed | 13837604.33 ± 0.3% | | 1.00 | 1.22 | 284309.76 |
| imported/rsc/hard-32 | 58 | 424.11 ± 0.5% | not timed | not timed | 366.90 ± 0.1% | 49.74 ± 1.3% | not timed | not timed | 419.66 ± 7.3% | | 1.01 | 1.16 | 8.53 |
| imported/rsc/hard-1k | 27 | 13552.35 ± 0.1% | not timed | not timed | 11653.47 ± 0.2% | 40.64 ± 0.1% | not timed | not timed | 13535.19 ± 0.1% | | 1.00 | 1.16 | 333.44 |
| imported/rsc/hard-32k | 27 | 423271.59 ± 0.1% | not timed | not timed | 363971.67 ± 0.3% | 29.36 ± 0.2% | not timed | not timed | 423021.96 ± 0.3% | | 1.00 | 1.16 | 14414.29 |
| imported/rsc/hard-1mb | 51 | 8443287.00 ± 0.1% | not timed | not timed | 7296443.20 ± 0.3% | 29.35 ± 0.1% | not timed | not timed | 8232049.65 ± 0.3% | | 1.03 | 1.16 | 287709.26 |
| imported/rsc/reallyhard0-32 | 58 | 268.00 ± 0.3% | not timed | not timed | 224.12 ± 0.2% | 49.36 ± 7.2% | not timed | not timed | 268.34 ± 2.5% | | 1.00 | 1.20 | 5.43 |
| imported/rsc/reallyhard0-1k | 27 | 585.01 ± 0.8% | not timed | not timed | 583.59 ± 0.1% | 40.83 ± 0.2% | not timed | not timed | 580.70 ± 0.4% | | 1.01 | 1.00 | 14.33 |
| imported/rsc/reallyhard0-32k | 27 | 603.18 ± 0.5% | not timed | not timed | 616.04 ± 0.0% | 29.30 ± 0.1% | not timed | not timed | 599.76 ± 0.2% | | 1.01 | 0.98 | 20.59 |
| imported/rsc/reallyhard0-1mb | 51 | 566.31 ± 0.9% | not timed | not timed | 612.54 ± 0.3% | 29.39 ± 0.2% | not timed | not timed | 570.47 ± 0.6% | | 0.99 | 0.92 | 19.27 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.88 ± 1.9% | not timed | not timed | 196.28 ± 0.5% | 60.25 ± 13.7% | not timed | not timed | 291.82 ± 3.7% | | 1.00 | 1.49 | 4.84 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6905.41 ± 0.1% | not timed | not timed | 5979.30 ± 2.1% | 34.47 ± 1.1% | not timed | not timed | 6928.89 ± 0.2% | | 1.00 | 1.15 | 200.36 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21747.65 ± 0.1% | not timed | not timed | 19244.49 ± 0.1% | 25.00 ± 1.7% | not timed | not timed | 21763.21 ± 0.0% | | 1.00 | 1.13 | 869.82 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21310.83 ± 1.1% | not timed | not timed | 19580.62 ± 1.1% | 25.02 ± 2.2% | not timed | not timed | 21595.05 ± 1.7% | | 0.99 | 1.09 | 851.77 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.13 ± 1.9% | not timed | not timed | 214.16 ± 0.3% | 61.18 ± 11.3% | not timed | not timed | 285.54 ± 3.4% | | 1.00 | 1.33 | 4.66 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5857.41 ± 0.1% | not timed | not timed | 6196.47 ± 0.1% | 33.86 ± 1.3% | not timed | not timed | 5873.95 ± 0.1% | | 1.00 | 0.95 | 173.00 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21190.32 ± 0.1% | not timed | not timed | 19217.78 ± 0.2% | 25.02 ± 0.4% | not timed | not timed | 21107.89 ± 0.1% | | 1.00 | 1.10 | 846.83 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20537.35 ± 0.4% | not timed | not timed | 19210.09 ± 1.0% | 24.88 ± 0.9% | not timed | not timed | 20736.73 ± 1.3% | | 0.99 | 1.07 | 825.62 |
| imported/sherlock/name-sherlock | 776 | 19880.80 ± 2.1% | not timed | not timed | 18799.87 ± 0.1% | 8662.38 ± 25.2% | not timed | not timed | 19912.93 ± 2.0% | | 1.00 | 1.06 | 2.30 |
| imported/sherlock/name-holmes | 2766 | 14659.31 ± 1.9% | not timed | not timed | 15757.87 ± 0.4% | 3216.65 ± 2.8% | not timed | not timed | 14873.92 ± 1.9% | | 0.99 | 0.93 | 4.56 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19918.32 ± 2.3% | not timed | not timed | 18777.70 ± 0.2% | 8102.93 ± 24.9% | not timed | not timed | 19942.19 ± 2.1% | | 1.00 | 1.06 | 2.46 |
| imported/sherlock/name-sherlock-casei | 816 | 15518.15 ± 0.2% | not timed | not timed | 4023.38 ± 0.1% | 32.39 ± 0.4% | not timed | not timed | 15521.68 ± 0.2% | | 1.00 | 3.86 | 479.09 |
| imported/sherlock/name-holmes-casei | 2802 | 9291.53 ± 5.4% | not timed | not timed | 3318.66 ± 0.2% | 37.34 ± 0.4% | not timed | not timed | 9349.67 ± 1.7% | | 0.99 | 2.80 | 248.85 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12308.13 ± 0.3% | not timed | not timed | 3955.32 ± 0.1% | 32.38 ± 0.5% | not timed | not timed | 12320.99 ± 0.2% | | 1.00 | 3.11 | 380.14 |
| imported/sherlock/name-whitespace | 1461 | 15504.74 ± 1.8% | not timed | not timed | 14732.32 ± 0.2% | 6638.91 ± 20.1% | not timed | not timed | 15592.56 ± 1.8% | | 0.99 | 1.05 | 2.34 |
| imported/sherlock/name-alt1 | 1142 | 11615.36 ± 0.3% | not timed | not timed | 16835.66 ± 1.0% | 4113.09 ± 21.6% | not timed | not timed | 11628.06 ± 2.8% | | 1.00 | 0.69 | 2.82 |
| imported/sherlock/name-alt2 | 3542 | 8879.80 ± 0.4% | not timed | not timed | 3832.65 ± 0.1% | 31.34 ± 0.2% | not timed | not timed | 8890.08 ± 0.3% | | 1.00 | 2.32 | 283.33 |
| imported/sherlock/name-alt3 | 4507 | 5554.24 ± 0.4% | not timed | not timed | 3633.12 ± 0.1% | 9.96 ± 0.3% | not timed | not timed | 5568.96 ± 0.5% | | 1.00 | 1.53 | 557.44 |
| imported/sherlock/name-alt3-casei | 4593 | 1520.38 ± 2.3% | not timed | not timed | 286.11 ± 0.1% | 6.44 ± 0.1% | not timed | not timed | 1529.70 ± 1.6% | | 0.99 | 5.31 | 236.15 |
| imported/sherlock/name-alt4 | 3686 | 6403.89 ± 0.2% | not timed | not timed | 3800.81 ± 0.2% | 31.21 ± 0.1% | not timed | not timed | 6423.25 ± 0.2% | | 1.00 | 1.68 | 205.16 |
| imported/sherlock/name-alt4-casei | 4254 | 2787.92 ± 2.6% | not timed | not timed | 2585.55 ± 0.5% | 19.79 ± 0.2% | not timed | not timed | 2806.52 ± 1.3% | | 0.99 | 1.08 | 140.86 |
| imported/sherlock/name-alt5 | 4028 | 6361.51 ± 0.3% | not timed | not timed | 3750.44 ± 0.1% | 21.81 ± 0.1% | not timed | not timed | 6361.09 ± 0.3% | | 1.00 | 1.70 | 291.67 |
| imported/sherlock/name-alt5-casei | 4104 | 3489.68 ± 2.3% | not timed | not timed | 2231.18 ± 0.2% | 14.33 ± 0.1% | not timed | not timed | 3502.50 ± 1.0% | | 1.00 | 1.56 | 243.58 |
| imported/sherlock/no-match-uncommon | 0 | 22009.38 ± 0.2% | not timed | not timed | 19897.79 ± 0.3% | 38104.34 ± 0.2% | not timed | not timed | 22017.14 ± 0.1% | | 1.00 | 1.11 | 0.58 |
| imported/sherlock/no-match-common | 0 | 19707.09 ± 0.2% | not timed | not timed | 19912.49 ± 0.2% | 1246.91 ± 1.2% | not timed | not timed | 19718.91 ± 0.1% | | 1.00 | 0.99 | 15.80 |
| imported/sherlock/no-match-really-common | 0 | 15344.46 ± 0.2% | not timed | not timed | 19005.92 ± 0.3% | 1239.44 ± 1.0% | not timed | not timed | 15360.20 ± 0.1% | | 1.00 | 0.81 | 12.38 |
| imported/sherlock/the-lower | 21654 | 2209.56 ± 0.9% | not timed | not timed | 2337.79 ± 0.5% | 235.79 ± 16.3% | not timed | not timed | 2228.77 ± 1.7% | | 0.99 | 0.95 | 9.37 |
| imported/sherlock/the-upper | 2223 | 12057.42 ± 2.1% | not timed | not timed | 13672.32 ± 0.9% | 2654.51 ± 3.3% | not timed | not timed | 12271.50 ± 1.8% | | 0.98 | 0.88 | 4.54 |
| imported/sherlock/the-casei | 23961 | 1937.72 ± 1.4% | not timed | not timed | 1317.74 ± 0.5% | 34.40 ± 22.1% | not timed | not timed | 1938.56 ± 0.4% | | 1.00 | 1.47 | 56.33 |
| imported/sherlock/everything-greedy | 581881 | 279.70 ± 0.9% | not timed | not timed | 165.66 ± 0.2% | 28.87 ± 35.1% | not timed | not timed | 280.19 ± 0.2% | | 1.00 | 1.69 | 9.69 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.37 ± 0.0% | not timed | not timed | 213.20 ± 0.3% | 32.93 ± 0.1% | not timed | not timed | 491.20 ± 0.2% | | 1.00 | 2.31 | 14.95 |
| imported/sherlock/letters | 447175 | 60.10 ± 1.1% | not timed | not timed | 33.05 ± 0.2% | 6.41 ± 34.1% | not timed | not timed | 60.12 ± 0.6% | | 1.00 | 1.82 | 9.37 |
| imported/sherlock/letters-upper | 14180 | 441.87 ± 1.1% | not timed | not timed | 371.39 ± 0.2% | 29.57 ± 21.5% | not timed | not timed | 444.75 ± 0.1% | | 0.99 | 1.19 | 14.94 |
| imported/sherlock/letters-lower | 432995 | 61.19 ± 1.4% | not timed | not timed | 33.75 ± 0.1% | 5.59 ± 23.3% | not timed | not timed | 61.42 ± 0.6% | | 1.00 | 1.81 | 10.94 |
| imported/sherlock/words | 447639 | 112.30 ± 0.8% | not timed | not timed | 83.09 ± 0.1% | 13.78 ± 9.2% | not timed | not timed | 112.56 ± 7.3% | | 1.00 | 1.35 | 8.15 |
| imported/sherlock/before-holmes | 4073 | 10389.75 ± 0.5% | not timed | not timed | 8519.57 ± 0.2% | 23.85 ± 1.6% | not timed | not timed | 10390.89 ± 0.3% | | 1.00 | 1.22 | 435.64 |
| imported/sherlock/before-after-holmes | 2593 | 9709.49 ± 0.7% | not timed | not timed | 9615.26 ± 0.5% | 24.00 ± 1.0% | not timed | not timed | 9775.50 ± 0.5% | | 0.99 | 1.01 | 404.59 |
| imported/sherlock/holmes-cochar-watson | 150 | 5280.94 ± 0.2% | not timed | not timed | 3429.80 ± 0.2% | 30.71 ± 0.4% | not timed | not timed | 5281.72 ± 0.3% | | 1.00 | 1.54 | 171.96 |
| imported/sherlock/holmes-coword-watson | 14309 | 1272.41 ± 1.3% | not timed | not timed | 1125.82 ± 0.2% | 6.79 ± 0.3% | not timed | not timed | 1277.64 ± 3.4% | | 1.00 | 1.13 | 187.49 |
| imported/sherlock/quotes | 14437 | 1459.27 ± 0.2% | not timed | not timed | 1761.35 ± 1.0% | 35.09 ± 0.4% | not timed | not timed | 1446.53 ± 0.4% | | 1.01 | 0.83 | 41.59 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17617.79 ± 0.3% | not timed | not timed | 16301.85 ± 0.3% | 36.75 ± 0.2% | not timed | not timed | 17640.86 ± 0.2% | | 1.00 | 1.08 | 479.38 |
| imported/sherlock/word-ending-n | 35297 | 472.82 ± 0.2% | not timed | not timed | 410.85 ± 0.1% | 23.59 ± 0.6% | not timed | not timed | 473.66 ± 0.4% | | 1.00 | 1.15 | 20.04 |
| imported/sherlock/repeated-class-negation | 2130 | 12696.97 ± 0.4% | not timed | not timed | 10993.14 ± 0.4% | 11.59 ± 0.1% | not timed | not timed | 12697.34 ± 0.4% | | 1.00 | 1.15 | 1095.82 |
| imported/sherlock/ing-suffix | 20547 | 560.62 ± 1.4% | not timed | not timed | 516.75 ± 0.1% | 28.92 ± 2.2% | not timed | not timed | 559.56 ± 0.3% | | 1.00 | 1.08 | 19.39 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1665.95 ± 0.3% | not timed | not timed | 2089.20 ± 0.3% | 20.51 ± 0.1% | not timed | not timed | 1667.10 ± 0.5% | | 1.00 | 0.80 | 81.22 |
| opt/accelerate/whole-line | 239963 | 458.02 ± 0.1% | not timed | not timed | 372.68 ± 0.4% | 92.03 ± 16.0% | not timed | not timed | 457.64 ± 0.4% | | 1.00 | 1.23 | 4.98 |
| opt/accelerate/non-dna | 16745 | 428.16 ± 0.9% | not timed | not timed | 401.67 ± 0.2% | 28.97 ± 16.1% | not timed | not timed | 430.06 ± 0.2% | | 1.00 | 1.07 | 14.78 |
| opt/backtrack/words-english | 40536 | 130.73 ± 0.3% | not timed | not timed | 94.69 ± 0.2% | 19.96 ± 6.4% | not timed | not timed | 130.27 ± 7.9% | | 1.00 | 1.38 | 6.55 |
| opt/fixed-length/too-small-ascii | 0 | 1341.65 ± 0.5% | not timed | not timed | 697.13 ± 0.4% | 80.19 ± 0.6% | not timed | not timed | 1347.23 ± 0.4% | | 1.00 | 1.92 | 16.73 |
| opt/fixed-length/too-big-ascii | 0 | 10395.59 ± 0.7% | not timed | not timed | 5763.77 ± 0.7% | 126.22 ± 0.4% | not timed | not timed | 10459.97 ± 1.0% | | 0.99 | 1.80 | 82.36 |
| opt/fixed-length/go33484-1 | 0 | 2002264.75 ± 0.8% | not timed | not timed | 1095417.32 ± 1.0% | 61301.46 ± 0.3% | not timed | not timed | 1993213.30 ± 0.7% | | 1.00 | 1.83 | 32.66 |
| opt/fixed-length/go33484-2 | 0 | 1995038.92 ± 1.1% | not timed | not timed | 1103426.04 ± 0.9% | 32061.60 ± 1.2% | not timed | not timed | 2001890.14 ± 0.9% | | 1.00 | 1.81 | 62.23 |
| opt/fixed-length/go33484-3 | 0 | 200715.98 ± 0.7% | not timed | not timed | 110599.22 ± 1.1% | 762.55 ± 0.2% | not timed | not timed | 198356.14 ± 1.2% | | 1.01 | 1.81 | 263.22 |
| opt/literal-alt/one-pattern | 1 | 561.26 ± 3.5% | not timed | not timed | 544.54 ± 0.2% | 0.40 ± 0.4% | not timed | not timed | 559.05 ± 1.9% | | 1.00 | 1.03 | 1414.99 |
| opt/onepass/fn-predicate | 916 | 377.17 ± 0.6% | not timed | not timed | 334.36 ± 0.1% | 198.78 ± 13.2% | not timed | not timed | 374.34 ± 0.8% | | 1.01 | 1.13 | 1.90 |
| opt/onepass/first-three-words-english | 35128 | 183.78 ± 12.6% | not timed | not timed | 203.26 ± 0.1% | 81.04 ± 14.7% | not timed | not timed | 183.97 ± 1.7% | | 1.00 | 0.90 | 2.27 |
| opt/prefilter/literal-english | 1 | 19776.97 ± 0.2% | not timed | not timed | 20082.43 ± 0.5% | 17401.40 ± 0.5% | not timed | not timed | 19768.88 ± 0.2% | | 1.00 | 0.98 | 1.14 |
| opt/prefilter/literal-casei-english | 1 | 13600.96 ± 0.1% | not timed | not timed | 4317.34 ± 0.2% | 32.72 ± 0.3% | not timed | not timed | 13623.81 ± 0.3% | | 1.00 | 3.15 | 415.65 |
| opt/prefilter/literal-russian | 1 | 21229.93 ± 0.2% | not timed | not timed | 19677.95 ± 0.5% | 3328.51 ± 0.4% | not timed | not timed | 21139.78 ± 0.9% | | 1.00 | 1.08 | 6.38 |
| opt/prefilter/literal-casei-russian | 1 | 8584.35 ± 0.1% | not timed | not timed | 3896.78 ± 0.1% | 31.91 ± 0.3% | not timed | not timed | 8570.79 ± 0.2% | | 1.00 | 2.20 | 269.05 |
| opt/prefilter/rust-functions | 948 | 6793.13 ± 0.3% | not timed | not timed | 8854.04 ± 0.3% | 1859.25 ± 0.2% | not timed | not timed | 6790.66 ± 0.3% | | 1.00 | 0.77 | 3.65 |
| opt/reverse-anchored/word-end | 1 | 29397202.12 ± 0.1% | not timed | not timed | 21577687.48 ± 0.4% | 50.27 ± 0.2% | not timed | not timed | 28849443.25 ± 0.1% | | 1.02 | 1.36 | 584794.14 |
| opt/reverse-inner/holmes | 2593 | 9710.90 ± 0.7% | not timed | not timed | 9620.62 ± 0.3% | 23.98 ± 1.6% | not timed | not timed | 9803.34 ± 0.5% | | 0.99 | 1.01 | 404.92 |
| opt/reverse-inner/email | 47 | 35665.51 ± 1.9% | not timed | not timed | 44701.60 ± 1.3% | 32.44 ± 0.2% | not timed | not timed | 35968.58 ± 2.4% | | 0.99 | 0.80 | 1099.54 |
| opt/reverse-inner/factored-prefix | 3542 | 593.41 ± 0.7% | not timed | not timed | 597.74 ± 0.1% | 12.54 ± 0.2% | not timed | not timed | 594.32 ± 1.0% | | 1.00 | 0.99 | 47.34 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20347.68 ± 0.1% | not timed | not timed | 616.76 ± 0.1% | 75.03 ± 0.1% | not timed | not timed | 20595.25 ± 0.1% | | 0.99 | 32.99 | 271.18 |
| opt/reverse-inner/no-quadratic-forward | 0 | 597.57 ± 5.5% | not timed | not timed | 286.37 ± 0.2% | 24.84 ± 0.1% | not timed | not timed | 669.06 ± 4.8% | | 0.89 | 2.09 | 24.06 |
| opt/reverse-suffix/holmes | 4073 | 10387.47 ± 0.3% | not timed | not timed | 8549.25 ± 0.2% | 23.74 ± 1.6% | not timed | not timed | 10390.29 ± 0.4% | | 1.00 | 1.22 | 437.53 |
| opt/reverse-suffix/no-quadratic | 0 | 20503.51 ± 0.1% | not timed | not timed | 613.48 ± 0.4% | 74.95 ± 0.5% | not timed | not timed | 20611.79 ± 0.2% | | 0.99 | 33.42 | 273.57 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 156.67 ± 3.2% | not timed | not timed | 132.20 ± 0.3% | 13.12 ± 14.7% | not timed | not timed | 158.96 ± 2.1% | | 0.99 | 1.19 | 11.94 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 159.60 ± 2.9% | not timed | not timed | 131.33 ± 0.2% | 13.32 ± 15.2% | not timed | not timed | 160.27 ± 3.6% | | 1.00 | 1.22 | 11.98 |
| reported/i1095-word-repetition/unicode-search | 512 | 204.00 ± 21.7% | not timed | not timed | 0.56 ± 0.5% | 113.20 ± 2.5% | not timed | not timed | 206.12 ± 23.0% | | 0.99 | 366.40 | 1.80 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.45 ± 0.2% | not timed | not timed | 288.35 ± 0.1% | 103.89 ± 7.9% | not timed | not timed | 320.87 ± 3.7% | | 1.00 | 1.11 | 3.09 |
| reported/i13-subset-regex/original-ascii | 4094 | 10127.25 ± 3.1% | not timed | not timed | 4337.57 ± 3.1% | 11.52 ± 0.2% | not timed | not timed | 10032.54 ± 4.7% | | 1.01 | 2.33 | 879.44 |
| reported/i13-subset-regex/original-unicode | 4094 | 10137.23 ± 1.2% | not timed | not timed | 245.68 ± 3.2% | 11.51 ± 0.1% | not timed | not timed | 10144.50 ± 1.4% | | 1.00 | 41.26 | 880.42 |
| reported/i13-subset-regex/big-ascii | 1955 | 9718.71 ± 2.4% | not timed | not timed | 68.12 ± 3.5% | 9.87 ± 0.2% | not timed | not timed | 9673.58 ± 2.7% | | 1.00 | 142.68 | 985.17 |
| reported/i13-subset-regex/big-unicode | 1955 | 9706.14 ± 2.4% | not timed | not timed | 12.21 ± 54.9% | 9.87 ± 0.2% | not timed | not timed | 9781.21 ± 1.6% | | 0.99 | 794.70 | 983.60 |
| reported/i13-subset-regex/huge-ascii | 55 | 9087.75 ± 2.4% | not timed | not timed | 11.03 ± 0.1% | 8.78 ± 0.1% | not timed | not timed | 9180.12 ± 3.7% | | 0.99 | 823.62 | 1034.88 |
| reported/i13-subset-regex/huge-unicode | 55 | 9005.50 ± 5.0% | not timed | not timed | 11.02 ± 0.4% | 8.78 ± 0.1% | not timed | not timed | 9163.23 ± 2.5% | | 0.98 | 817.40 | 1025.45 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.89 ± 0.0% | not timed | not timed | 11.03 ± 0.2% | 8.76 ± 1.3% | not timed | not timed | 5.86 ± 0.0% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.89 ± 0.0% | not timed | not timed | 11.04 ± 0.3% | 8.76 ± 0.3% | not timed | not timed | 5.86 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 481.38 ± 0.6% | not timed | not timed | 104.76 ± 0.3% | 6.64 ± 0.1% | not timed | not timed | 480.07 ± 0.4% | | 1.00 | 4.60 | 72.55 |
| reported/i787-keywords/opt-ascii | 5674 | 481.84 ± 0.4% | not timed | not timed | 269.84 ± 0.3% | 10.29 ± 0.2% | not timed | not timed | 481.29 ± 0.4% | | 1.00 | 1.79 | 46.82 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.1% | not timed | not timed | 4.96 ± 0.4% | 0.05 ± 0.1% | not timed | not timed | 7.11 ± 0.1% | | 1.01 | 1.45 | 145.36 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.76 ± 0.3% | 0.01 ± 0.1% | not timed | not timed | 3.41 ± 0.1% | | 1.01 | 1.25 | 271.12 |
| slow/quadratic-haystack-1x | 100 | 22.49 ± 6.9% | not timed | not timed | 10.04 ± 0.2% | 1.02 ± 11.7% | not timed | not timed | 22.47 ± 1.7% | | 1.00 | 2.24 | 22.16 |
| slow/quadratic-haystack-2x | 200 | 20.08 ± 1.3% | not timed | not timed | 5.54 ± 0.1% | 0.55 ± 1.0% | not timed | not timed | 20.08 ± 7.1% | | 1.00 | 3.63 | 36.83 |
| unicode/codepoints/any-one | 1112064 | 293.51 ± 1.4% | not timed | not timed | 175.60 ± 0.1% | 18.51 ± 3.2% | not timed | not timed | 292.63 ± 0.4% | | 1.00 | 1.67 | 15.85 |
| unicode/codepoints/any-all | 4382592 | 291.61 ± 0.5% | not timed | not timed | 246.70 ± 0.4% | 117.48 ± 0.2% | not timed | not timed | 291.73 ± 0.2% | | 1.00 | 1.18 | 2.48 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.71 ± 0.9% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.56 ± 0.3% | not timed | not timed | 616.28 ± 0.2% | 135.57 ± 0.2% | not timed | not timed | 603.59 ± 0.6% | | 1.00 | 0.98 | 4.45 |
| unicode/overlapping-words/ascii | 6156 | 44.74 ± 0.3% | not timed | not timed | 38.94 ± 0.2% | 3.92 ± 1.5% | not timed | not timed | 44.80 ± 0.4% | | 1.00 | 1.15 | 11.40 |
| unicode/overlapping-words/english | 6156 | 16.33 ± 0.2% | not timed | not timed | 4.12 ± 0.9% | 2.35 ± 0.6% | not timed | not timed | 14.79 ± 0.2% | | 1.10 | 3.97 | 6.95 |
| unicode/overlapping-words/russian | 5710 | 8.03 ± 9.3% | not timed | not timed | 4.11 ± 0.3% | 6.32 ± 9.7% | not timed | not timed | 6.64 ± 0.3% | | 1.21 | 1.95 | 1.27 |
| unicode/word/boundary-any-english | 450561 | 124.96 ± 2.6% | not timed | not timed | 83.02 ± 0.2% | 12.17 ± 10.3% | not timed | not timed | 125.58 ± 0.5% | | 1.00 | 1.51 | 10.27 |
| unicode/word/boundary-long-english | 3466 | 607.89 ± 0.8% | not timed | not timed | 603.48 ± 0.2% | 32.78 ± 0.1% | not timed | not timed | 608.18 ± 0.4% | | 1.00 | 1.01 | 18.54 |
| unicode/word/around-holmes-english | 27 | 18272.57 ± 0.7% | not timed | not timed | 19739.34 ± 0.1% | 22.25 ± 1.2% | not timed | not timed | 18274.48 ± 0.3% | | 1.00 | 0.93 | 821.42 |
| wild/bibleref/long | 874 | 568.27 ± 0.1% | not timed | not timed | 580.42 ± 0.0% | 6.60 ± 0.1% | not timed | not timed | 566.66 ± 0.2% | | 1.00 | 0.98 | 86.05 |
| wild/bibleref/short | 30 | 29.07 ± 0.7% | not timed | not timed | 30.39 ± 0.9% | 14.03 ± 7.6% | not timed | not timed | 28.84 ± 7.9% | | 1.01 | 0.96 | 2.07 |
| wild/bibleref/line | 874 | 396.45 ± 1.9% | not timed | not timed | 212.02 ± 0.2% | 9.20 ± 8.3% | not timed | not timed | 395.24 ± 0.1% | | 1.00 | 1.87 | 43.11 |
| wild/caddy/caddy | 6 | 400.18 ± 4.6% | not timed | not timed | 247.26 ± 0.5% | 68.05 ± 14.8% | not timed | not timed | 414.70 ± 0.2% | | 0.96 | 1.62 | 5.88 |
| wild/dot-star-capture/rust-src-tools | 6 | 1060.33 ± 0.8% | not timed | not timed | 349.66 ± 0.4% | 13.50 ± 0.3% | not timed | not timed | 1057.25 ± 0.8% | | 1.00 | 3.03 | 78.52 |
| wild/ruff/noqa | 84 | 444.01 ± 0.1% | not timed | not timed | 459.16 ± 0.1% | 19.07 ± 1.9% | not timed | not timed | 444.46 ± 0.1% | | 1.00 | 0.97 | 23.28 |
| wild/ruff/unnecessary-coding-comment | 16 | 978.16 ± 0.5% | not timed | not timed | 589.90 ± 0.5% | 135.03 ± 10.9% | not timed | not timed | 978.31 ± 0.5% | | 1.00 | 1.66 | 7.24 |
| wild/ruff/string-quote-prefix | 2972 | 1411.42 ± 0.7% | not timed | not timed | 406.01 ± 0.2% | 310.90 ± 24.8% | not timed | not timed | 1409.98 ± 0.8% | | 1.00 | 3.48 | 4.54 |
| wild/ruff/space-around-operator | 1224378 | 222.37 ± 1.8% | not timed | not timed | 186.68 ± 0.1% | 17.74 ± 1.7% | not timed | not timed | 222.26 ± 1.8% | | 1.00 | 1.19 | 12.53 |
| wild/ruff/shebang | 282 | 1018.94 ± 0.4% | not timed | not timed | 328.11 ± 0.2% | 116.20 ± 9.5% | not timed | not timed | 1021.58 ± 0.6% | | 1.00 | 3.11 | 8.77 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13500.41 ± 0.4% | not timed | not timed | 13717.90 ± 0.9% | 6896.06 ± 0.9% | not timed | not timed | 13469.93 ± 0.3% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12829.82 ± 0.4% | not timed | not timed | 13339.82 ± 0.8% | 6375.53 ± 0.7% | not timed | not timed | 12866.63 ± 0.6% | | 1.00 | 0.96 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12568.27 ± 0.6% | not timed | not timed | 13482.75 ± 0.6% | 6578.40 ± 0.4% | not timed | not timed | 12558.26 ± 0.6% | | 1.00 | 0.93 | 1.91 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9710.07 ± 0.3% | not timed | not timed | 13391.53 ± 0.6% | 6681.60 ± 2.4% | not timed | not timed | 9713.93 ± 0.1% | | 1.00 | 0.73 | 1.45 |
| wild/url/search | 234965 | 461.02 ± 1.6% | not timed | not timed | 65.32 ± 0.5% | 2.20 ± 0.6% | not timed | not timed | 459.61 ± 1.0% | | 1.00 | 7.06 | 209.50 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 69.3% | not timed | not timed | 0.01 ± 1.0% | 0.01 ± 26.6% | not timed | not timed | 0.03 ± 2.6% | | 1.00 | 3.05 | 3.96 |
| dictionary/compile/english-15 | 1 | 0.35 ± 1.6% | not timed | not timed | 0.07 ± 1.4% | 0.10 ± 10.3% | not timed | not timed | 0.35 ± 21.5% | | 1.00 | 5.18 | 3.45 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.22 ± 3.8% | not timed | not timed | 0.02 ± 1.0% | 34.45 ± 4.9% | not timed | not timed | 0.22 ± 4.5% | | 1.01 | 11.97 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 45.59 ± 5.8% | not timed | not timed | 11.73 ± 0.3% | 53.04 ± 19.1% | not timed | not timed | 46.43 ± 1.1% | | 0.98 | 3.89 | 0.86 |
| reported/i787-keywords/compile | 1 | 35.59 ± 5.5% | not timed | not timed | 2.11 ± 0.8% | 16.47 ± 34.3% | not timed | not timed | 36.12 ± 5.9% | | 0.99 | 16.85 | 2.16 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 314.22 ± 10.0% | not timed | not timed | 126.24 ± 0.1% | 568.84 ± 4.6% | not timed | not timed | 348.74 ± 10.2% | | 0.90 | 2.49 | 0.55 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.87 ± 2.1% | not timed | not timed | 4.09 ± 0.6% | 42.36 ± 14.5% | not timed | not timed | 46.20 ± 3.6% | | 0.99 | 11.22 | 1.08 |
| unicode/compile/one-letter | 53 | 6.59 ± 15.0% | not timed | not timed | 4.52 ± 0.4% | 64.00 ± 4.7% | not timed | not timed | 6.61 ± 13.8% | | 1.00 | 1.46 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.00 ± 15.7% | not timed | not timed | 0.10 ± 1.3% | 63.74 ± 9.2% | not timed | not timed | 1.03 ± 16.9% | | 0.96 | 10.20 | 0.0156 |
| unicode/compile/fifty-letters-ascii | 1 | 215.68 ± 3.7% | not timed | not timed | 52.79 ± 0.1% | 193.10 ± 17.0% | not timed | not timed | 218.97 ± 3.9% | | 0.98 | 4.09 | 1.12 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 339.12 ± 17.7% | not timed | not timed | 47.16 ± 0.2% | 668.03 ± 20.9% | not timed | not timed | 343.38 ± 15.4% | | 0.99 | 7.19 | 0.51 |
| unicode/compile/match-every-line-ascii | 4 | 582.05 ± 17.1% | not timed | not timed | 144.76 ± 0.3% | 655.21 ± 14.2% | not timed | not timed | 591.24 ± 14.0% | | 0.98 | 4.02 | 0.89 |
| unicode/compile/negated-class-matches-codepoint | 1 | 292.21 ± 1.7% | not timed | not timed | 51.33 ± 0.2% | 1225.71 ± 27.6% | not timed | not timed | 295.74 ± 7.1% | | 0.99 | 5.69 | 0.24 |
| wild/bibleref/compile | 3 | 5.83 ± 1.9% | not timed | not timed | 1.93 ± 0.4% | 30.30 ± 7.1% | not timed | not timed | 5.83 ± 1.8% | | 1.00 | 3.02 | 0.19 |
| wild/url/compile | 1 | 0.55 ± 17.4% | not timed | not timed | 0.14 ± 1.8% | 0.41 ± 32.1% | not timed | not timed | 0.56 ± 3.4% | | 0.99 | 3.88 | 1.35 |

