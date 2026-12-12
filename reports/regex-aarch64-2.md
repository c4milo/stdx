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
| literal: a word | 217 | 18168.04 ± 2.9% | 10574.54 ± 1.3% | 29.17 ± 0.6% | 17401.78 ± 2.2% | 9187.97 ± 6.9% | 17.45 ± 0.3% | 86.16 ± 0.4% | 18204.40 ± 2.5% | 1.72 | 1.00 | 1.04 | 1.98 |
| literal: a word that is not there | 0 | 21432.22 ± 10.2% | 9703.96 ± 1.3% | 29.07 ± 0.4% | 19283.82 ± 3.8% | 28663.01 ± 3.1% | 17.28 ± 0.1% | 82.17 ± 0.3% | 21303.21 ± 5.0% | 2.21 | 1.01 | 1.11 | 0.75 |
| literal: one of four words | 661 | 6446.53 ± 0.3% | 1777.45 ± 0.3% | 15.62 ± 0.3% | 3946.58 ± 0.1% | 21.88 ± 0.1% | 5.23 ± 0.1% | 6.75 ± 0.2% | 6453.22 ± 0.3% | 3.63 | 1.00 | 1.63 | 294.59 |
| literal: a word in any case | 217 | 14101.81 ± 1.9% | 1908.34 ± 0.3% | 21.87 ± 0.1% | 3973.05 ± 0.2% | 37.96 ± 0.7% | refused | differs | 14104.55 ± 0.5% | 7.39 | 1.00 | 3.55 | 371.44 |
| literal: an href attribute | 33 | 15771.39 ± 2.7% | 608.29 ± 0.8% | 27.10 ± 0.2% | 16824.65 ± 1.9% | 2258.18 ± 0.4% | 13.31 ± 0.1% | 75.55 ± 0.2% | 15500.58 ± 3.2% | 25.93 | 1.02 | 0.94 | 6.98 |
| literal: a word, second text | 123 | 19372.32 ± 5.3% | 4536.21 ± 0.4% | 28.73 ± 0.3% | 17972.81 ± 2.0% | 7483.10 ± 5.9% | 19.56 ± 0.4% | 69.49 ± 0.2% | 19336.07 ± 3.9% | 4.27 | 1.00 | 1.08 | 2.59 |
| class: two capitalized words | 1331 | 1153.29 ± 0.2% | 601.70 ± 0.9% | 27.21 ± 0.7% | 585.75 ± 0.2% | 40.59 ± 0.2% | 14.83 ± 0.2% | 68.56 ± 0.4% | 1153.53 ± 0.3% | 1.92 | 1.00 | 1.97 | 28.41 |
| class: a word that ends in ing | 3399 | 575.10 ± 0.5% | 575.39 ± 0.4% | 18.69 ± 0.0% | 548.22 ± 0.1% | 29.62 ± 2.6% | 8.17 ± 0.2% | 18.20 ± 0.3% | 576.09 ± 0.4% | 1.00 | 1.00 | 1.05 | 19.41 |
| class: a word in capitals | 2332 | 1533.39 ± 0.4% | 605.69 ± 0.5% | 28.63 ± 0.1% | 572.46 ± 0.1% | 43.50 ± 17.4% | 17.14 ± 0.2% | 83.45 ± 0.1% | 1536.25 ± 0.3% | 2.53 | 1.00 | 2.68 | 35.25 |
| class: a number | 8288 | 2592.93 ± 0.3% | 850.35 ± 0.1% | 28.02 ± 0.3% | 1730.87 ± 0.2% | 39.24 ± 15.7% | 0.56 ± 0.2% | 56.60 ± 0.5% | 2598.66 ± 0.4% | 3.05 | 1.00 | 1.50 | 66.07 |
| class: two capitalized words, second text | 5359 | 521.28 ± 0.6% | 528.46 ± 0.4% | 24.62 ± 0.1% | 486.03 ± 0.1% | 35.33 ± 7.9% | 16.66 ± 0.3% | 63.87 ± 0.2% | 520.06 ± 0.2% | 0.99 | 1.00 | 1.07 | 14.75 |
| other: a word between two words | 6104 | 785.38 ± 0.2% | 599.38 ± 0.2% | 24.62 ± 0.1% | 734.55 ± 0.2% | 108.88 ± 15.4% | 11.30 ± 0.2% | 69.81 ± 0.3% | 787.09 ± 0.4% | 1.31 | 1.00 | 1.07 | 7.21 |
| other: a number before a unit, second text | 1481 | 6159.00 ± 1.5% | 1131.91 ± 0.3% | 27.49 ± 0.1% | 5620.91 ± 0.6% | 40.76 ± 0.2% | 17.81 ± 0.2% | 66.87 ± 0.3% | 6097.55 ± 0.5% | 5.44 | 1.01 | 1.10 | 151.10 |
| other: a heading's start tag | 110 | 14057.53 ± 3.6% | 743.67 ± 0.4% | 28.31 ± 0.3% | 1710.86 ± 0.4% | 1576.81 ± 9.5% | 16.23 ± 0.3% | 88.46 ± 0.5% | 13898.69 ± 2.7% | 18.90 | 1.01 | 8.22 | 8.92 |
| other: a whole word | 217 | 15391.90 ± 1.5% | 599.89 ± 0.8% | 29.06 ± 0.5% | 14293.17 ± 1.2% | 49.53 ± 0.2% | 13.50 ± 0.2% | 55.63 ± 0.5% | 15409.16 ± 3.6% | 25.66 | 1.00 | 1.08 | 310.76 |
| other: a line's first word, second text | 3716 | 2586.84 ± 0.3% | 592.86 ± 0.4% | 30.70 ± 0.3% | 1714.90 ± 0.5% | 62.51 ± 5.3% | refused | refused | 2594.75 ± 0.5% | 4.36 | 1.00 | 1.51 | 41.38 |
| other: fourteen octets before an x | 87 | 20262.97 ± 4.4% | 232.70 ± 0.2% | 7.58 ± 0.1% | 3896.26 ± 0.9% | 10.66 ± 0.2% | differs | 17.56 ± 0.1% | 20246.33 ± 5.2% | 87.08 | 1.00 | 5.20 | 1901.40 |
| other: a Greek word | 21815 | 531.81 ± 0.3% | 422.54 ± 0.3% | 38.81 ± 0.0% | 289.55 ± 0.7% | 48.06 ± 7.0% | differs | refused | 533.11 ± 0.5% | 1.26 | 1.00 | 1.84 | 11.07 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.63 ± 0.3% | 29.65 ± 0.3% | 1.00 ± 0.5% | 19.66 ± 0.5% | 2.77 ± 0.6% | differs | 3.99 ± 0.1% | 29.64 ± 0.1% | 1.00 | 1.00 | 1.51 | 10.71 |
| a UUID | 32895 | 24.46 ± 0.3% | 24.34 ± 0.2% | 0.83 ± 0.2% | 15.09 ± 0.6% | 3.12 ± 0.3% | 0.72 ± 0.3% | 3.60 ± 0.5% | 24.29 ± 0.4% | 1.00 | 1.01 | 1.62 | 7.83 |
| an IPv4 address | 33176 | 39.00 ± 0.5% | 38.99 ± 0.5% | 2.27 ± 0.3% | 28.74 ± 0.6% | 6.63 ± 0.1% | differs | 4.12 ± 0.2% | 38.96 ± 0.3% | 1.00 | 1.00 | 1.36 | 5.88 |
| a date and time | 32954 | 34.47 ± 0.1% | 34.36 ± 0.1% | 1.60 ± 0.1% | 21.05 ± 0.6% | 7.06 ± 0.3% | 1.20 ± 0.4% | 7.09 ± 0.3% | 34.37 ± 0.1% | 1.00 | 1.00 | 1.64 | 4.89 |
| a field path | 32606 | 33.08 ± 0.0% | 32.92 ± 0.1% | 1.13 ± 0.2% | 23.03 ± 0.1% | 3.48 ± 0.9% | differs | 2.89 ± 0.2% | 33.10 ± 0.2% | 1.00 | 1.00 | 1.44 | 9.49 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.13 ± 0.5% | 11.11 ± 0.2% | 11.13 ± 0.2% | 11.40 ± 0.2% | 5.01 ± 3.2% | 0.91 ± 0.2% | none | 11.13 ± 0.1% | 1.00 | 1.00 | 0.98 | 2.22 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 210.95 ± 0.3% | 211.07 ± 0.2% | 250.49 ± 0.2% | 86.08 ± 0.7% | 221.80 ± 0.7% | 472.27 ± 1.1% | 3775.54 ± 0.4% | 211.04 ± 0.2% | 1.00 | 1.00 | 2.45 | 0.95 |
| a UUID | 62 | 147.45 ± 0.2% | 147.53 ± 0.5% | 165.74 ± 0.1% | 46.33 ± 1.1% | 99.50 ± 0.3% | 186.67 ± 2.0% | 4478.75 ± 1.2% | 147.42 ± 0.2% | 1.00 | 1.00 | 3.18 | 1.48 |
| an IPv4 address | 29 | 400.64 ± 0.4% | 401.85 ± 0.5% | 575.37 ± 0.4% | 78.25 ± 0.7% | 132.07 ± 1.6% | 290.16 ± 0.3% | 7669.48 ± 0.1% | 401.09 ± 0.4% | 1.00 | 1.00 | 5.12 | 3.03 |
| a date and time | 56 | 277.30 ± 0.5% | 277.47 ± 0.3% | 349.58 ± 0.2% | 72.73 ± 0.6% | 138.45 ± 1.4% | 313.70 ± 3.6% | 4945.84 ± 0.3% | 277.61 ± 0.5% | 1.00 | 1.00 | 3.81 | 2.00 |
| a field path | 39 | 213.48 ± 0.3% | 213.62 ± 0.2% | 254.20 ± 0.3% | 79.44 ± 0.8% | 206.60 ± 5.8% | 494.15 ± 4.4% | 4832.89 ± 2.9% | 213.62 ± 0.3% | 1.00 | 1.00 | 2.69 | 1.03 |
| literal: a word | 7 | 547.21 ± 0.4% | 583.17 ± 0.7% | 1038.15 ± 0.1% | 528.69 ± 1.2% | 629.55 ± 1.0% | 937.31 ± 0.8% | 30450.40 ± 0.1% | 546.41 ± 0.4% | 0.94 | 1.00 | 1.04 | 0.87 |
| literal: a word that is not there | 8 | 520.04 ± 0.3% | 558.00 ± 0.4% | 966.06 ± 0.6% | 475.06 ± 0.5% | 604.09 ± 1.2% | 880.59 ± 0.4% | 29085.32 ± 0.2% | 520.22 ± 0.4% | 0.93 | 1.00 | 1.09 | 0.86 |
| literal: one of four words | 26 | 222.09 ± 0.5% | 341.48 ± 0.3% | 462.33 ± 0.3% | 50.17 ± 0.7% | 242.21 ± 1.7% | 371.74 ± 0.9% | 15536.06 ± 0.2% | 222.28 ± 0.3% | 0.65 | 1.00 | 4.43 | 0.92 |
| literal: a word in any case | 11 | 418.37 ± 0.3% | 443.19 ± 0.4% | 663.77 ± 0.3% | 15.70 ± 0.3% | 649.24 ± 0.4% | refused | 23487.32 ± 0.4% | 418.19 ± 0.2% | 0.94 | 1.00 | 26.65 | 0.64 |
| literal: an href attribute | 12 | 289.86 ± 0.4% | 298.31 ± 0.3% | 385.58 ± 0.6% | 44.93 ± 0.7% | 498.81 ± 2.0% | 756.82 ± 0.3% | 21687.92 ± 0.2% | 290.00 ± 0.5% | 0.97 | 1.00 | 6.45 | 0.58 |
| literal: a word, second text | 10 | 477.62 ± 0.2% | 517.59 ± 0.4% | 851.97 ± 0.5% | 408.06 ± 0.7% | 537.28 ± 1.7% | 784.37 ± 0.3% | 27082.77 ± 0.2% | 476.61 ± 0.6% | 0.92 | 1.00 | 1.17 | 0.89 |
| class: two capitalized words | 23 | 419.13 ± 0.3% | 446.11 ± 0.3% | 665.95 ± 0.2% | 101.83 ± 1.9% | 500.23 ± 1.0% | 737.88 ± 0.6% | 6359.46 ± 0.1% | 419.07 ± 0.3% | 0.94 | 1.00 | 4.12 | 0.84 |
| class: a word that ends in ing | 9 | 511.87 ± 0.4% | 568.38 ± 0.1% | 1001.56 ± 0.3% | 133.23 ± 1.1% | 758.88 ± 0.6% | 1078.53 ± 0.7% | 15791.06 ± 0.1% | 510.44 ± 0.1% | 0.90 | 1.00 | 3.84 | 0.67 |
| class: a word in capitals | 16 | 480.44 ± 0.1% | 517.21 ± 0.3% | 864.76 ± 0.2% | 136.18 ± 1.0% | 755.94 ± 0.9% | 1000.41 ± 0.6% | 8343.49 ± 0.2% | 480.32 ± 0.2% | 0.93 | 1.00 | 3.53 | 0.64 |
| class: a number | 6 | 604.40 ± 0.5% | 663.03 ± 0.3% | 1313.30 ± 0.2% | 41.73 ± 0.5% | 1399.15 ± 1.0% | 1891.55 ± 0.5% | 22714.42 ± 0.1% | 605.02 ± 0.6% | 0.91 | 1.00 | 14.48 | 0.43 |
| class: two capitalized words, second text | 23 | 419.19 ± 0.2% | 446.13 ± 0.2% | 664.58 ± 0.4% | 100.78 ± 0.6% | 503.49 ± 2.7% | 755.95 ± 0.4% | 6356.26 ± 0.1% | 419.86 ± 0.5% | 0.94 | 1.00 | 4.16 | 0.83 |
| other: a word between two words | 13 | 473.92 ± 0.3% | 489.75 ± 0.3% | 771.51 ± 0.2% | 134.12 ± 1.2% | 504.03 ± 1.3% | 801.51 ± 0.4% | 14663.39 ± 0.1% | 473.09 ± 0.4% | 0.97 | 1.00 | 3.53 | 0.94 |
| other: a number before a unit, second text | 15 | 375.37 ± 0.2% | 410.13 ± 0.3% | 598.28 ± 0.4% | 39.29 ± 0.7% | 635.31 ± 1.2% | 882.37 ± 3.6% | 15228.01 ± 0.2% | 375.13 ± 0.3% | 0.92 | 1.00 | 9.55 | 0.59 |
| other: a heading's start tag | 13 | 305.69 ± 0.1% | 311.23 ± 0.4% | 407.33 ± 0.5% | 43.76 ± 0.5% | 629.82 ± 0.9% | 835.92 ± 1.3% | 18076.85 ± 0.1% | 305.97 ± 0.3% | 0.98 | 1.00 | 6.99 | 0.49 |
| other: a whole word | 11 | 493.72 ± 0.2% | 521.11 ± 0.4% | 855.49 ± 0.5% | 118.85 ± 0.7% | 566.28 ± 2.7% | 801.43 ± 0.7% | 26653.90 ± 0.2% | 493.63 ± 0.3% | 0.95 | 1.00 | 4.15 | 0.87 |
| other: a line's first word, second text | 17 | 485.12 ± 0.5% | 515.38 ± 0.6% | 849.30 ± 0.5% | 128.66 ± 0.7% | 709.37 ± 1.6% | refused | refused | 486.33 ± 0.7% | 0.94 | 1.00 | 3.77 | 0.68 |
| other: fourteen octets before an x | 16 | 101.13 ± 0.5% | 143.00 ± 0.3% | 163.68 ± 0.7% | 15.09 ± 0.4% | 452.74 ± 1.4% | 408.82 ± 0.6% | 12677.49 ± 0.2% | 101.12 ± 0.6% | 0.71 | 1.00 | 6.70 | 0.22 |
| other: a Greek word | 8 | 411.87 ± 0.1% | 561.36 ± 0.2% | 1004.62 ± 0.1% | 59.17 ± 0.7% | 1378.17 ± 0.2% | 1836.76 ± 0.5% | refused | 412.23 ± 0.2% | 0.73 | 1.00 | 6.96 | 0.30 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17046.43 ± 1.7% | not timed | not timed | 15892.18 ± 1.1% | 2094.87 ± 7.9% | not timed | not timed | 16904.40 ± 1.4% | | 1.01 | 1.07 | 8.14 |
| 01-literal/sherlock-casei-en | 522 | 11815.94 ± 1.9% | not timed | not timed | 3589.45 ± 0.1% | 32.54 ± 0.2% | not timed | not timed | 11844.26 ± 1.0% | | 1.00 | 3.29 | 363.11 |
| 01-literal/sherlock-ru | 724 | 17979.85 ± 1.0% | not timed | not timed | 17288.77 ± 0.4% | 1516.61 ± 10.4% | not timed | not timed | 17990.15 ± 0.2% | | 1.00 | 1.04 | 11.86 |
| 01-literal/sherlock-casei-ru | 746 | 6160.11 ± 0.1% | not timed | not timed | 3330.87 ± 0.1% | 31.36 ± 1.9% | not timed | not timed | 6166.14 ± 0.4% | | 1.00 | 1.85 | 196.40 |
| 01-literal/sherlock-zh | 30 | 17974.35 ± 1.0% | not timed | not timed | 18042.04 ± 1.3% | 2702.62 ± 14.7% | not timed | not timed | 17937.57 ± 1.5% | | 1.00 | 1.00 | 6.65 |
| 02-literal-alternate/sherlock-en | 714 | 6137.16 ± 0.2% | not timed | not timed | 3943.48 ± 0.2% | 16.64 ± 0.1% | not timed | not timed | 6148.56 ± 0.3% | | 1.00 | 1.56 | 368.80 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1975.72 ± 1.7% | not timed | not timed | 697.96 ± 0.4% | 11.12 ± 0.3% | not timed | not timed | 1982.98 ± 1.2% | | 1.00 | 2.83 | 177.63 |
| 02-literal-alternate/sherlock-ru | 899 | 5564.13 ± 0.2% | not timed | not timed | 3251.73 ± 0.1% | 22.60 ± 0.1% | not timed | not timed | 5554.90 ± 0.1% | | 1.00 | 1.71 | 246.23 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2054.16 ± 0.6% | not timed | not timed | 1232.04 ± 0.4% | 9.15 ± 0.2% | not timed | not timed | 2058.40 ± 0.5% | | 1.00 | 1.67 | 224.55 |
| 02-literal-alternate/sherlock-zh | 207 | 7341.48 ± 0.3% | not timed | not timed | 4164.86 ± 0.2% | 31.48 ± 0.3% | not timed | not timed | 7341.81 ± 0.6% | | 1.00 | 1.76 | 233.19 |
| 03-date/ascii | 111817 | 132.60 ± 0.8% | not timed | not timed | 96.28 ± 0.2% | 0.21 ± 3.3% | not timed | not timed | 132.43 ± 1.0% | | 1.00 | 1.38 | 620.43 |
| 04-ruff-noqa/real | 84 | 441.68 ± 0.2% | not timed | not timed | 446.38 ± 0.3% | 19.46 ± 1.7% | not timed | not timed | 441.95 ± 0.2% | | 1.00 | 0.99 | 22.70 |
| 04-ruff-noqa/tweaked | 44 | 835.78 ± 0.2% | not timed | not timed | 459.31 ± 0.1% | 337.66 ± 0.6% | not timed | not timed | 833.61 ± 0.1% | | 1.00 | 1.82 | 2.48 |
| 05-lexer-veryl/single | 124800 | 5.49 ± 4.5% | not timed | not timed | 5.05 ± 0.1% | 0.20 ± 3.5% | not timed | not timed | 5.52 ± 1.3% | | 0.99 | 1.09 | 26.78 |
| 06-cloud-flare-redos/original | 107 | 444.92 ± 0.1% | not timed | not timed | 217.32 ± 0.0% | 24.93 ± 0.3% | not timed | not timed | 444.85 ± 0.2% | | 1.00 | 2.05 | 17.85 |
| 06-cloud-flare-redos/simplified-short | 102 | 447.42 ± 0.1% | not timed | not timed | 227.27 ± 0.1% | 26.77 ± 0.1% | not timed | not timed | 447.44 ± 0.0% | | 1.00 | 1.97 | 16.72 |
| 06-cloud-flare-redos/simplified-long | 10000 | 628.00 ± 0.1% | not timed | not timed | 253.30 ± 0.2% | 28.84 ± 0.1% | not timed | not timed | 628.06 ± 0.1% | | 1.00 | 2.48 | 21.77 |
| 07-unicode-character-data/parse-line | 558784 | 237.91 ± 0.5% | not timed | not timed | 169.77 ± 0.3% | 43.42 ± 4.9% | not timed | not timed | 235.76 ± 2.8% | | 1.01 | 1.40 | 5.48 |
| 08-words/all-english | 56691 | 125.14 ± 0.5% | not timed | not timed | 81.58 ± 0.1% | 13.14 ± 10.9% | not timed | not timed | 125.42 ± 0.6% | | 1.00 | 1.53 | 9.52 |
| 08-words/long-english | 839 | 613.39 ± 0.4% | not timed | not timed | 597.61 ± 0.1% | 32.49 ± 0.6% | not timed | not timed | 615.74 ± 0.4% | | 1.00 | 1.03 | 18.88 |
| 09-aws-keys/full | 0 | 996.87 ± 0.2% | not timed | not timed | 461.58 ± 0.1% | 63.72 ± 0.2% | not timed | not timed | 995.91 ± 0.4% | | 1.00 | 2.16 | 15.64 |
| 09-aws-keys/quick | 0 | 961.20 ± 0.2% | not timed | not timed | 988.27 ± 0.8% | 385.60 ± 1.6% | not timed | not timed | 962.60 ± 0.2% | | 1.00 | 0.97 | 2.49 |
| 10-bounded-repeat/letters-en | 1833 | 578.81 ± 0.6% | not timed | not timed | 514.34 ± 0.6% | 19.56 ± 0.5% | not timed | not timed | 573.38 ± 1.5% | | 1.01 | 1.13 | 29.59 |
| 10-bounded-repeat/letters-ru | 3475 | 505.48 ± 0.7% | not timed | not timed | 478.18 ± 0.2% | 22.04 ± 10.0% | not timed | not timed | 505.39 ± 0.9% | | 1.00 | 1.06 | 22.93 |
| 10-bounded-repeat/context | 53 | 107.25 ± 2.2% | not timed | not timed | 65.92 ± 0.4% | 19.82 ± 0.3% | not timed | not timed | 106.64 ± 2.2% | | 1.01 | 1.63 | 5.41 |
| 10-bounded-repeat/capitals | 11 | 633.63 ± 8.4% | not timed | not timed | 618.44 ± 0.1% | 36.52 ± 0.2% | not timed | not timed | 635.81 ± 8.1% | | 1.00 | 1.02 | 17.35 |
| 11-unstructured-to-json/extract | 600 | 86.71 ± 0.3% | not timed | not timed | 77.53 ± 0.4% | 49.14 ± 0.3% | not timed | not timed | 86.60 ± 0.2% | | 1.00 | 1.12 | 1.76 |
| 12-dictionary/single | 1 | 559.57 ± 2.0% | not timed | not timed | 561.98 ± 0.0% | 0.41 ± 0.1% | not timed | not timed | 560.83 ± 1.7% | | 1.00 | 1.00 | 1379.52 |
| 14-quadratic/1x | 100 | 22.40 ± 1.2% | not timed | not timed | 10.01 ± 0.1% | 0.98 ± 4.1% | not timed | not timed | 22.34 ± 1.6% | | 1.00 | 2.24 | 22.86 |
| 14-quadratic/2x | 200 | 20.05 ± 1.3% | not timed | not timed | 5.54 ± 0.1% | 0.53 ± 1.7% | not timed | not timed | 19.99 ± 0.8% | | 1.00 | 3.62 | 37.81 |
| 14-quadratic/10x | 1000 | 12.44 ± 0.3% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.9% | not timed | not timed | 12.43 ± 0.6% | | 1.00 | 10.25 | 107.35 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.11 ± 1.6% | not timed | not timed | 0.34 ± 0.9% | 0.53 ± 11.1% | not timed | not timed | 1.12 ± 0.4% | | 1.00 | 3.24 | 2.08 |
| 04-ruff-noqa/compile-real | 1 | 104.47 ± 1.0% | not timed | not timed | 13.73 ± 0.6% | 141.11 ± 3.2% | not timed | not timed | 104.50 ± 1.0% | | 1.00 | 7.61 | 0.74 |
| 05-lexer-veryl/compile-single | 1 | 14.37 ± 1.5% | not timed | not timed | 2.54 ± 1.0% | 6.43 ± 1.4% | not timed | not timed | 14.43 ± 0.7% | | 1.00 | 5.66 | 2.24 |
| 07-unicode-character-data/compile | 1 | 116.54 ± 1.1% | not timed | not timed | 25.80 ± 0.3% | 36.45 ± 1.7% | not timed | not timed | 116.77 ± 1.5% | | 1.00 | 4.52 | 3.20 |
| 09-aws-keys/compile-full | 1 | 54.05 ± 0.5% | not timed | not timed | 8.28 ± 0.6% | 23.36 ± 0.7% | not timed | not timed | 54.16 ± 0.7% | | 1.00 | 6.53 | 2.31 |
| 09-aws-keys/compile-quick | 1 | 182.17 ± 0.5% | not timed | not timed | 46.98 ± 0.4% | 133.37 ± 2.7% | not timed | not timed | 182.12 ± 0.3% | | 1.00 | 3.88 | 1.37 |
| 10-bounded-repeat/compile-context | 1 | 64.03 ± 1.3% | not timed | not timed | 11.19 ± 0.2% | 16.03 ± 2.8% | not timed | not timed | 63.91 ± 0.5% | | 1.00 | 5.72 | 3.99 |
| 10-bounded-repeat/compile-capitals | 1 | 78.03 ± 1.2% | not timed | not timed | 8.12 ± 0.3% | 23.72 ± 1.3% | not timed | not timed | 77.81 ± 0.5% | | 1.00 | 9.60 | 3.29 |
| 11-unstructured-to-json/compile | 1 | 180.05 ± 0.5% | not timed | not timed | 41.05 ± 1.0% | 68.97 ± 2.0% | not timed | not timed | 179.54 ± 1.3% | | 1.00 | 4.39 | 2.61 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.6% | not timed | not timed | 0.07 ± 0.5% | 0.10 ± 9.2% | not timed | not timed | 0.35 ± 0.7% | | 1.00 | 4.97 | 3.55 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.61 ± 2.2% | not timed | not timed | 6.49 ± 0.1% | 0.58 ± 19.7% | not timed | not timed | 7.63 ± 2.7% | | 1.00 | 1.17 | 13.21 |
| dictionary/search/english-10 | 690 | 418.70 ± 7.9% | not timed | not timed | 166.68 ± 0.3% | 0.00 ± 0.5% | not timed | not timed | 424.99 ± 6.8% | | 0.99 | 2.51 | 162828.34 |
| dictionary/search/english-15 | 15 | 560.09 ± 1.3% | not timed | not timed | 560.59 ± 0.1% | 0.37 ± 0.3% | not timed | not timed | 562.60 ± 1.9% | | 1.00 | 1.00 | 1529.09 |
| folly/awyer-inn-busted | 1 | 21160.28 ± 0.3% | not timed | not timed | 143.55 ± 0.0% | 43.81 ± 0.2% | not timed | not timed | 21149.60 ± 0.1% | | 1.00 | 147.40 | 482.97 |
| folly/literal-never-match-rare | 0 | 21108.65 ± 0.5% | not timed | not timed | 19923.52 ± 0.3% | 40939.63 ± 0.6% | not timed | not timed | 21124.23 ± 0.2% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12912.98 ± 3.4% | not timed | not timed | 19861.59 ± 0.4% | 2192.97 ± 1.1% | not timed | not timed | 12905.42 ± 2.7% | | 1.00 | 0.65 | 5.89 |
| folly/literal-never-match-tricksy | 1 | 8914.92 ± 0.1% | not timed | not timed | 4415.49 ± 0.2% | 3056.75 ± 0.0% | not timed | not timed | 8914.23 ± 0.1% | | 1.00 | 2.02 | 2.92 |
| grep/every-line | 239963 | 1309.42 ± 0.4% | not timed | not timed | 954.92 ± 0.7% | 380.84 ± 20.5% | not timed | not timed | 1310.25 ± 0.5% | | 1.00 | 1.37 | 3.44 |
| grep/long-words-ascii | 5073 | 528.08 ± 0.1% | not timed | not timed | 467.19 ± 0.2% | 46.12 ± 7.8% | not timed | not timed | 528.17 ± 0.3% | | 1.00 | 1.13 | 11.45 |
| imported/leipzig/twain | 811 | 18975.41 ± 2.0% | not timed | not timed | 19612.59 ± 0.6% | 11992.04 ± 10.3% | not timed | not timed | 19029.62 ± 0.9% | | 1.00 | 0.97 | 1.58 |
| imported/leipzig/twain-insensitive | 965 | 9675.27 ± 2.1% | not timed | not timed | 4252.44 ± 0.1% | 37.62 ± 0.2% | not timed | not timed | 9782.10 ± 1.7% | | 0.99 | 2.28 | 257.20 |
| imported/leipzig/shing | 1540 | 14357.18 ± 3.9% | not timed | not timed | 13528.95 ± 0.1% | 34.11 ± 0.0% | not timed | not timed | 14757.58 ± 4.0% | | 0.97 | 1.06 | 420.91 |
| imported/leipzig/huck-saw | 262 | 8279.36 ± 2.5% | not timed | not timed | 5602.11 ± 0.1% | 31.92 ± 0.2% | not timed | not timed | 8464.46 ± 2.8% | | 0.98 | 1.48 | 259.40 |
| imported/leipzig/word-ending-nn | 262 | 602.09 ± 0.2% | not timed | not timed | 615.97 ± 0.1% | 24.95 ± 0.5% | not timed | not timed | 604.07 ± 0.2% | | 1.00 | 0.98 | 24.13 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10209.51 ± 8.8% | not timed | not timed | 4513.83 ± 0.5% | 11.51 ± 0.2% | not timed | not timed | 10200.90 ± 7.8% | | 1.00 | 2.26 | 887.28 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7812.78 ± 2.3% | not timed | not timed | 5490.22 ± 0.0% | 16.87 ± 0.2% | not timed | not timed | 7952.90 ± 1.6% | | 0.98 | 1.42 | 463.11 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4185.11 ± 1.0% | not timed | not timed | 420.63 ± 1.5% | 11.12 ± 0.2% | not timed | not timed | 4210.87 ± 0.8% | | 0.99 | 9.95 | 376.34 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7365.72 ± 2.2% | not timed | not timed | 614.94 ± 0.0% | 11.14 ± 0.1% | not timed | not timed | 7491.17 ± 2.4% | | 0.98 | 11.98 | 661.01 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7213.04 ± 2.1% | not timed | not timed | 615.29 ± 0.1% | 9.75 ± 0.0% | not timed | not timed | 7359.37 ± 3.9% | | 0.98 | 11.72 | 740.16 |
| imported/leipzig/tom-river | 2 | 6523.15 ± 1.8% | not timed | not timed | 5153.05 ± 0.1% | 30.96 ± 0.1% | not timed | not timed | 6618.65 ± 1.7% | | 0.99 | 1.27 | 210.66 |
| imported/leipzig/ing | 78424 | 602.50 ± 0.4% | not timed | not timed | 571.35 ± 0.1% | 28.20 ± 3.2% | not timed | not timed | 602.25 ± 0.7% | | 1.00 | 1.05 | 21.36 |
| imported/leipzig/ing-whitespace | 55248 | 1931.99 ± 1.3% | not timed | not timed | 2089.71 ± 0.9% | 19.82 ± 2.9% | not timed | not timed | 1945.41 ± 0.7% | | 0.99 | 0.92 | 97.48 |
| imported/leipzig/awyer-inn | 209 | 6384.21 ± 1.0% | not timed | not timed | 4282.05 ± 0.3% | 22.72 ± 0.1% | not timed | not timed | 6432.30 ± 1.2% | | 0.99 | 1.49 | 280.94 |
| imported/leipzig/quotes-bounded | 8886 | 2397.87 ± 1.2% | not timed | not timed | 3015.01 ± 0.3% | 38.25 ± 0.2% | not timed | not timed | 2402.10 ± 1.1% | | 1.00 | 0.80 | 62.69 |
| imported/leipzig/non-ascii-alternate | 2 | 12791.01 ± 2.4% | not timed | not timed | 5661.64 ± 0.2% | 50.54 ± 0.1% | not timed | not timed | 13084.41 ± 2.5% | | 0.98 | 2.26 | 253.06 |
| imported/leipzig/math-symbols | 69 | 1985.16 ± 1.1% | not timed | not timed | 613.25 ± 0.2% | 36.43 ± 0.1% | not timed | not timed | 1991.18 ± 0.7% | | 1.00 | 3.24 | 54.49 |
| imported/leipzig/bounded-strings-ending-z | 0 | 570.91 ± 0.2% | not timed | not timed | 618.17 ± 0.2% | 22.60 ± 0.2% | not timed | not timed | 572.06 ± 0.2% | | 1.00 | 0.92 | 25.26 |
| imported/lh3lh3-reb/uri | 17549 | 917.01 ± 0.2% | not timed | not timed | 1074.21 ± 0.2% | 27.90 ± 3.6% | not timed | not timed | 916.80 ± 0.2% | | 1.00 | 0.85 | 32.87 |
| imported/lh3lh3-reb/email | 15057 | 1322.42 ± 0.1% | not timed | not timed | 1164.89 ± 0.4% | 30.88 ± 3.2% | not timed | not timed | 1323.61 ± 0.1% | | 1.00 | 1.14 | 42.82 |
| imported/lh3lh3-reb/date | 668 | 1101.52 ± 0.5% | not timed | not timed | 1028.92 ± 0.3% | 51.06 ± 3.8% | not timed | not timed | 1103.25 ± 0.2% | | 1.00 | 1.07 | 21.57 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 660.21 ± 0.1% | not timed | not timed | 423.35 ± 0.1% | 15.78 ± 1.3% | not timed | not timed | 659.23 ± 0.1% | | 1.00 | 1.56 | 41.85 |
| imported/mariomka/email | 92 | 23549.44 ± 0.8% | not timed | not timed | 29301.84 ± 0.6% | 32.87 ± 0.1% | not timed | not timed | 23528.98 ± 0.8% | | 1.00 | 0.80 | 716.40 |
| imported/mariomka/uri | 5301 | 5566.41 ± 0.4% | not timed | not timed | 6106.10 ± 0.2% | 32.72 ± 0.4% | not timed | not timed | 5578.60 ± 1.0% | | 1.00 | 0.91 | 170.11 |
| imported/mariomka/ip | 5 | 2567.17 ± 2.8% | not timed | not timed | 2964.65 ± 0.2% | 21.05 ± 0.2% | not timed | not timed | 2565.98 ± 3.0% | | 1.00 | 0.87 | 121.97 |
| imported/rsc/no-exponential | 0 | 608.91 ± 0.1% | not timed | not timed | 321.21 ± 0.2% | 23.88 ± 0.1% | not timed | not timed | 607.83 ± 0.1% | | 1.00 | 1.90 | 25.50 |
| imported/rsc/literal | 1 | 2136.21 ± 12.6% | not timed | not timed | 1651.80 ± 0.3% | 211.24 ± 14.5% | not timed | not timed | 2353.10 ± 13.4% | | 0.91 | 1.29 | 10.11 |
| imported/rsc/not-literal | 2 | 882.53 ± 0.2% | not timed | not timed | 735.50 ± 0.5% | 46.46 ± 1.0% | not timed | not timed | 882.66 ± 9.2% | | 1.00 | 1.20 | 19.00 |
| imported/rsc/match-class | 1 | 1720.62 ± 3.1% | not timed | not timed | 1659.42 ± 0.2% | 58.73 ± 13.6% | not timed | not timed | 1721.81 ± 0.5% | | 1.00 | 1.04 | 29.30 |
| imported/rsc/match-class-in-range | 1 | 1729.61 ± 0.1% | not timed | not timed | 2337.93 ± 0.4% | 60.23 ± 0.2% | not timed | not timed | 1729.32 ± 0.1% | | 1.00 | 0.74 | 28.72 |
| imported/rsc/match-class-unicode | 1 | 553.82 ± 0.3% | not timed | not timed | 514.07 ± 0.1% | 72.30 ± 7.7% | not timed | not timed | 553.60 ± 2.2% | | 1.00 | 1.08 | 7.66 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1447.62 ± 0.1% | not timed | not timed | 953.71 ± 0.1% | 227.21 ± 1.0% | not timed | not timed | 1443.65 ± 0.2% | | 1.00 | 1.52 | 6.37 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21671.05 ± 0.2% | not timed | not timed | 14161.70 ± 0.1% | 3408.66 ± 0.7% | not timed | not timed | 21683.75 ± 0.1% | | 1.00 | 1.53 | 6.36 |
| imported/rsc/anchored-literal-short-match | 4 | 716.38 ± 4.8% | not timed | not timed | 482.03 ± 0.3% | 86.01 ± 7.6% | not timed | not timed | 717.78 ± 2.0% | | 1.00 | 1.49 | 8.33 |
| imported/rsc/anchored-literal-long-match | 4 | 10782.83 ± 1.7% | not timed | not timed | 7427.08 ± 0.2% | 1245.96 ± 11.2% | not timed | not timed | 10785.91 ± 1.5% | | 1.00 | 1.45 | 8.65 |
| imported/rsc/one-pass-short | 17 | 424.69 ± 0.6% | not timed | not timed | 218.98 ± 0.3% | 31.06 ± 12.3% | not timed | not timed | 421.83 ± 5.9% | | 1.01 | 1.94 | 13.67 |
| imported/rsc/one-pass-short-not | 17 | 278.57 ± 7.3% | not timed | not timed | 227.13 ± 0.1% | 30.53 ± 16.4% | not timed | not timed | 280.65 ± 1.9% | | 0.99 | 1.23 | 9.13 |
| imported/rsc/one-pass-long-prefix | 26 | 373.11 ± 1.8% | not timed | not timed | 276.53 ± 0.2% | 94.93 ± 16.7% | not timed | not timed | 374.69 ± 2.3% | | 1.00 | 1.35 | 3.93 |
| imported/rsc/one-pass-long-prefix-not | 26 | 369.96 ± 2.9% | not timed | not timed | 281.08 ± 0.1% | 67.70 ± 21.3% | not timed | not timed | 372.16 ± 4.7% | | 0.99 | 1.32 | 5.46 |
| imported/rsc/long-needle1 | 31 | 21913.93 ± 0.0% | not timed | not timed | 20102.02 ± 0.1% | 3.76 ± 0.5% | not timed | not timed | 21907.86 ± 0.4% | | 1.00 | 1.09 | 5828.70 |
| imported/rsc/long-needle2 | 31 | 22046.15 ± 0.2% | not timed | not timed | 216.55 ± 0.1% | 3.76 ± 0.1% | not timed | not timed | 22061.34 ± 0.2% | | 1.00 | 101.81 | 5860.59 |
| imported/rsc/easy0-32 | 26 | 1396.50 ± 2.1% | not timed | not timed | 1619.83 ± 0.2% | 148.34 ± 18.7% | not timed | not timed | 1396.20 ± 0.1% | | 1.00 | 0.86 | 9.41 |
| imported/rsc/easy0-1k | 26 | 12838.99 ± 2.0% | not timed | not timed | 12597.74 ± 0.1% | 2290.07 ± 15.2% | not timed | not timed | 12821.70 ± 0.1% | | 1.00 | 1.02 | 5.61 |
| imported/rsc/easy0-32k | 26 | 22680.44 ± 1.9% | not timed | not timed | 20532.55 ± 0.1% | 18823.85 ± 18.4% | not timed | not timed | 22707.28 ± 0.1% | | 1.00 | 1.10 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21078.72 ± 5.8% | not timed | not timed | 19199.19 ± 5.5% | 34235.40 ± 11.8% | not timed | not timed | 20646.30 ± 4.2% | | 1.02 | 1.10 | 0.62 |
| imported/rsc/easy1-32 | 19 | 797.40 ± 9.1% | not timed | not timed | 636.87 ± 0.3% | 139.48 ± 19.6% | not timed | not timed | 803.03 ± 2.0% | | 0.99 | 1.25 | 5.72 |
| imported/rsc/easy1-1k | 19 | 16358.08 ± 2.5% | not timed | not timed | 13086.22 ± 0.3% | 2459.43 ± 17.1% | not timed | not timed | 16464.10 ± 0.4% | | 0.99 | 1.25 | 6.65 |
| imported/rsc/easy1-32k | 19 | 511537.34 ± 2.4% | not timed | not timed | 405077.37 ± 0.3% | 20492.01 ± 31.0% | not timed | not timed | 516860.03 ± 0.2% | | 0.99 | 1.26 | 24.96 |
| imported/rsc/easy1-1mb | 19 | 16530967.43 ± 0.1% | not timed | not timed | 13071672.02 ± 0.1% | 37822.81 ± 4.0% | not timed | not timed | 16570363.08 ± 0.1% | | 1.00 | 1.26 | 437.06 |
| imported/rsc/medium-32 | 27 | 775.57 ± 3.8% | not timed | not timed | 639.83 ± 0.2% | 69.94 ± 9.0% | not timed | not timed | 769.63 ± 0.6% | | 1.01 | 1.21 | 11.09 |
| imported/rsc/medium-1k | 27 | 13825.86 ± 0.4% | not timed | not timed | 11367.89 ± 0.2% | 72.12 ± 0.1% | not timed | not timed | 13706.16 ± 0.3% | | 1.01 | 1.22 | 191.69 |
| imported/rsc/medium-32k | 27 | 431284.74 ± 0.5% | not timed | not timed | 356580.40 ± 0.1% | 48.73 ± 0.1% | not timed | not timed | 427885.61 ± 0.4% | | 1.01 | 1.21 | 8851.38 |
| imported/rsc/medium-1mb | 27 | 13582989.91 ± 0.1% | not timed | not timed | 11362357.14 ± 0.1% | 48.63 ± 0.2% | not timed | not timed | 13813123.91 ± 0.1% | | 0.98 | 1.20 | 279297.51 |
| imported/rsc/hard-32 | 58 | 422.44 ± 2.1% | not timed | not timed | 370.32 ± 0.1% | 49.49 ± 7.3% | not timed | not timed | 424.06 ± 0.3% | | 1.00 | 1.14 | 8.54 |
| imported/rsc/hard-1k | 27 | 13530.70 ± 0.3% | not timed | not timed | 11697.05 ± 0.2% | 40.67 ± 0.1% | not timed | not timed | 13513.29 ± 0.2% | | 1.00 | 1.16 | 332.72 |
| imported/rsc/hard-32k | 27 | 422550.86 ± 0.6% | not timed | not timed | 361968.36 ± 0.2% | 29.39 ± 0.1% | not timed | not timed | 421957.91 ± 0.4% | | 1.00 | 1.17 | 14379.36 |
| imported/rsc/hard-1mb | 51 | 8415845.10 ± 0.2% | not timed | not timed | 7314620.19 ± 0.2% | 29.46 ± 0.1% | not timed | not timed | 8434876.10 ± 0.1% | | 1.00 | 1.15 | 285686.03 |
| imported/rsc/reallyhard0-32 | 58 | 267.80 ± 2.5% | not timed | not timed | 189.70 ± 0.1% | 49.60 ± 8.9% | not timed | not timed | 268.02 ± 0.2% | | 1.00 | 1.41 | 5.40 |
| imported/rsc/reallyhard0-1k | 27 | 587.09 ± 0.4% | not timed | not timed | 585.33 ± 0.0% | 40.87 ± 0.1% | not timed | not timed | 584.11 ± 0.4% | | 1.01 | 1.00 | 14.36 |
| imported/rsc/reallyhard0-32k | 27 | 604.57 ± 0.6% | not timed | not timed | 618.58 ± 0.0% | 29.41 ± 0.3% | not timed | not timed | 601.44 ± 0.6% | | 1.01 | 0.98 | 20.56 |
| imported/rsc/reallyhard0-1mb | 51 | 575.79 ± 0.1% | not timed | not timed | 618.36 ± 0.1% | 29.37 ± 0.1% | not timed | not timed | 570.88 ± 0.5% | | 1.01 | 0.93 | 19.60 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.12 ± 1.9% | not timed | not timed | 197.40 ± 0.1% | 60.05 ± 15.9% | not timed | not timed | 291.93 ± 1.9% | | 1.00 | 1.48 | 4.86 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6947.49 ± 0.1% | not timed | not timed | 5971.57 ± 0.2% | 34.48 ± 1.3% | not timed | not timed | 6959.08 ± 0.1% | | 1.00 | 1.16 | 201.49 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21741.48 ± 0.1% | not timed | not timed | 19310.69 ± 0.1% | 25.00 ± 0.9% | not timed | not timed | 21750.35 ± 0.1% | | 1.00 | 1.13 | 869.60 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21638.85 ± 0.5% | not timed | not timed | 19894.56 ± 0.6% | 25.10 ± 0.1% | not timed | not timed | 21635.38 ± 0.8% | | 1.00 | 1.09 | 862.02 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.01 ± 2.1% | not timed | not timed | 212.71 ± 0.2% | 61.12 ± 13.0% | not timed | not timed | 284.29 ± 1.7% | | 1.00 | 1.34 | 4.66 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5869.36 ± 0.3% | not timed | not timed | 6169.63 ± 0.2% | 34.54 ± 0.8% | not timed | not timed | 5861.17 ± 0.2% | | 1.00 | 0.95 | 169.92 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 20997.27 ± 0.2% | not timed | not timed | 19421.96 ± 0.1% | 24.77 ± 2.8% | not timed | not timed | 21070.72 ± 0.1% | | 1.00 | 1.08 | 847.79 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21260.29 ± 2.2% | not timed | not timed | 19523.09 ± 2.1% | 24.20 ± 2.8% | not timed | not timed | 21283.39 ± 1.5% | | 1.00 | 1.09 | 878.69 |
| imported/sherlock/name-sherlock | 776 | 19609.62 ± 2.5% | not timed | not timed | 18387.15 ± 0.8% | 9994.13 ± 28.4% | not timed | not timed | 19573.33 ± 2.0% | | 1.00 | 1.07 | 1.96 |
| imported/sherlock/name-holmes | 2766 | 14553.62 ± 1.8% | not timed | not timed | 15451.18 ± 0.7% | 3139.68 ± 13.5% | not timed | not timed | 14750.01 ± 1.9% | | 0.99 | 0.94 | 4.64 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19564.45 ± 2.3% | not timed | not timed | 18391.01 ± 0.8% | 8028.80 ± 15.3% | not timed | not timed | 19594.78 ± 2.1% | | 1.00 | 1.06 | 2.44 |
| imported/sherlock/name-sherlock-casei | 816 | 15370.73 ± 0.3% | not timed | not timed | 4006.22 ± 0.2% | 32.60 ± 0.7% | not timed | not timed | 15382.31 ± 0.3% | | 1.00 | 3.84 | 471.45 |
| imported/sherlock/name-holmes-casei | 2802 | 9342.66 ± 4.3% | not timed | not timed | 3311.44 ± 0.2% | 37.66 ± 0.3% | not timed | not timed | 9379.89 ± 1.0% | | 1.00 | 2.82 | 248.08 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12224.31 ± 1.0% | not timed | not timed | 3943.40 ± 0.1% | 32.58 ± 0.1% | not timed | not timed | 12240.24 ± 0.3% | | 1.00 | 3.10 | 375.21 |
| imported/sherlock/name-whitespace | 1461 | 15165.94 ± 1.6% | not timed | not timed | 14396.71 ± 0.3% | 6593.67 ± 17.4% | not timed | not timed | 15303.43 ± 1.4% | | 0.99 | 1.05 | 2.30 |
| imported/sherlock/name-alt1 | 1142 | 11589.97 ± 0.5% | not timed | not timed | 16211.95 ± 0.6% | 4153.83 ± 13.1% | not timed | not timed | 11588.59 ± 2.1% | | 1.00 | 0.71 | 2.79 |
| imported/sherlock/name-alt2 | 3542 | 8869.40 ± 0.5% | not timed | not timed | 3825.74 ± 0.2% | 31.20 ± 0.2% | not timed | not timed | 8866.56 ± 0.4% | | 1.00 | 2.32 | 284.28 |
| imported/sherlock/name-alt3 | 4507 | 5532.83 ± 0.5% | not timed | not timed | 3626.28 ± 0.1% | 9.94 ± 0.1% | not timed | not timed | 5552.35 ± 0.3% | | 1.00 | 1.53 | 556.76 |
| imported/sherlock/name-alt3-casei | 4593 | 1522.67 ± 2.4% | not timed | not timed | 285.37 ± 0.3% | 6.46 ± 0.1% | not timed | not timed | 1524.76 ± 1.9% | | 1.00 | 5.34 | 235.55 |
| imported/sherlock/name-alt4 | 3686 | 6367.85 ± 0.3% | not timed | not timed | 3776.04 ± 0.2% | 31.21 ± 0.3% | not timed | not timed | 6373.46 ± 0.3% | | 1.00 | 1.69 | 204.04 |
| imported/sherlock/name-alt4-casei | 4254 | 2800.68 ± 2.6% | not timed | not timed | 2581.50 ± 0.2% | 19.90 ± 0.3% | not timed | not timed | 2799.73 ± 1.0% | | 1.00 | 1.08 | 140.74 |
| imported/sherlock/name-alt5 | 4028 | 6349.28 ± 0.3% | not timed | not timed | 3750.24 ± 0.2% | 21.68 ± 0.2% | not timed | not timed | 6357.45 ± 0.3% | | 1.00 | 1.69 | 292.81 |
| imported/sherlock/name-alt5-casei | 4104 | 3512.22 ± 2.1% | not timed | not timed | 2228.49 ± 0.1% | 14.35 ± 0.1% | not timed | not timed | 3509.63 ± 1.1% | | 1.00 | 1.58 | 244.68 |
| imported/sherlock/no-match-uncommon | 0 | 21644.41 ± 0.7% | not timed | not timed | 19399.06 ± 0.9% | 35801.39 ± 0.7% | not timed | not timed | 21630.11 ± 0.5% | | 1.00 | 1.12 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19402.25 ± 0.6% | not timed | not timed | 19415.12 ± 0.4% | 1280.09 ± 0.9% | not timed | not timed | 19379.16 ± 0.2% | | 1.00 | 1.00 | 15.16 |
| imported/sherlock/no-match-really-common | 0 | 15172.85 ± 0.3% | not timed | not timed | 18584.35 ± 0.5% | 1273.14 ± 0.2% | not timed | not timed | 15177.91 ± 0.4% | | 1.00 | 0.82 | 11.92 |
| imported/sherlock/the-lower | 21654 | 2210.77 ± 0.7% | not timed | not timed | 2325.75 ± 0.4% | 240.67 ± 12.2% | not timed | not timed | 2222.45 ± 1.7% | | 0.99 | 0.95 | 9.19 |
| imported/sherlock/the-upper | 2223 | 12056.02 ± 10.0% | not timed | not timed | 13557.24 ± 0.5% | 2675.11 ± 24.4% | not timed | not timed | 12226.77 ± 2.0% | | 0.99 | 0.89 | 4.51 |
| imported/sherlock/the-casei | 23961 | 1929.93 ± 0.5% | not timed | not timed | 1316.83 ± 0.6% | 34.96 ± 0.6% | not timed | not timed | 1935.98 ± 0.3% | | 1.00 | 1.47 | 55.21 |
| imported/sherlock/everything-greedy | 581881 | 279.70 ± 1.0% | not timed | not timed | 164.64 ± 0.3% | 28.75 ± 28.8% | not timed | not timed | 279.95 ± 0.6% | | 1.00 | 1.70 | 9.73 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.46 ± 0.4% | not timed | not timed | 212.53 ± 0.5% | 33.04 ± 0.5% | not timed | not timed | 489.80 ± 0.2% | | 1.00 | 2.31 | 14.87 |
| imported/sherlock/letters | 447175 | 60.13 ± 1.3% | not timed | not timed | 32.94 ± 0.1% | 6.45 ± 25.7% | not timed | not timed | 60.09 ± 0.6% | | 1.00 | 1.83 | 9.32 |
| imported/sherlock/letters-upper | 14180 | 442.27 ± 2.2% | not timed | not timed | 371.85 ± 0.1% | 29.56 ± 21.9% | not timed | not timed | 446.21 ± 0.4% | | 0.99 | 1.19 | 14.96 |
| imported/sherlock/letters-lower | 432995 | 61.12 ± 1.2% | not timed | not timed | 33.72 ± 0.2% | 5.33 ± 33.5% | not timed | not timed | 61.28 ± 1.1% | | 1.00 | 1.81 | 11.47 |
| imported/sherlock/words | 447639 | 112.71 ± 0.6% | not timed | not timed | 82.71 ± 0.2% | 15.77 ± 35.2% | not timed | not timed | 112.12 ± 0.9% | | 1.01 | 1.36 | 7.15 |
| imported/sherlock/before-holmes | 4073 | 10298.23 ± 0.7% | not timed | not timed | 8438.75 ± 0.4% | 24.00 ± 0.8% | not timed | not timed | 10305.12 ± 0.3% | | 1.00 | 1.22 | 429.01 |
| imported/sherlock/before-after-holmes | 2593 | 9660.75 ± 0.7% | not timed | not timed | 9480.77 ± 0.2% | 24.05 ± 2.3% | not timed | not timed | 9687.38 ± 0.7% | | 1.00 | 1.02 | 401.71 |
| imported/sherlock/holmes-cochar-watson | 150 | 5243.19 ± 1.0% | not timed | not timed | 3422.50 ± 0.2% | 31.05 ± 0.2% | not timed | not timed | 5227.62 ± 1.3% | | 1.00 | 1.53 | 168.88 |
| imported/sherlock/holmes-coword-watson | 14309 | 1271.69 ± 0.8% | not timed | not timed | 1121.54 ± 0.2% | 6.78 ± 0.2% | not timed | not timed | 1262.06 ± 0.6% | | 1.01 | 1.13 | 187.64 |
| imported/sherlock/quotes | 14437 | 1467.86 ± 0.3% | not timed | not timed | 1750.17 ± 1.2% | 35.06 ± 0.3% | not timed | not timed | 1469.69 ± 0.2% | | 1.00 | 0.84 | 41.86 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17259.09 ± 0.2% | not timed | not timed | 15938.69 ± 0.6% | 36.71 ± 0.1% | not timed | not timed | 17267.69 ± 0.2% | | 1.00 | 1.08 | 470.13 |
| imported/sherlock/word-ending-n | 35297 | 476.36 ± 1.2% | not timed | not timed | 316.65 ± 0.2% | 23.55 ± 22.3% | not timed | not timed | 475.27 ± 0.4% | | 1.00 | 1.50 | 20.23 |
| imported/sherlock/repeated-class-negation | 2130 | 12421.38 ± 0.9% | not timed | not timed | 10921.46 ± 1.1% | 11.58 ± 0.3% | not timed | not timed | 12470.51 ± 0.4% | | 1.00 | 1.14 | 1072.45 |
| imported/sherlock/ing-suffix | 20547 | 560.03 ± 0.4% | not timed | not timed | 517.02 ± 0.1% | 28.86 ± 0.1% | not timed | not timed | 559.72 ± 0.2% | | 1.00 | 1.08 | 19.40 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1664.60 ± 0.3% | not timed | not timed | 2094.14 ± 0.8% | 20.55 ± 0.1% | not timed | not timed | 1668.13 ± 0.1% | | 1.00 | 0.79 | 81.01 |
| opt/accelerate/whole-line | 239963 | 458.69 ± 0.4% | not timed | not timed | 371.85 ± 0.4% | 92.40 ± 16.0% | not timed | not timed | 459.31 ± 0.1% | | 1.00 | 1.23 | 4.96 |
| opt/accelerate/non-dna | 16745 | 426.77 ± 0.2% | not timed | not timed | 400.23 ± 2.4% | 29.41 ± 21.7% | not timed | not timed | 429.21 ± 0.8% | | 0.99 | 1.07 | 14.51 |
| opt/backtrack/words-english | 40536 | 130.16 ± 2.1% | not timed | not timed | 94.63 ± 0.1% | 19.86 ± 8.4% | not timed | not timed | 130.25 ± 0.7% | | 1.00 | 1.38 | 6.55 |
| opt/fixed-length/too-small-ascii | 0 | 1351.52 ± 0.2% | not timed | not timed | 705.36 ± 0.8% | 79.70 ± 0.4% | not timed | not timed | 1348.25 ± 0.3% | | 1.00 | 1.92 | 16.96 |
| opt/fixed-length/too-big-ascii | 0 | 10531.58 ± 0.2% | not timed | not timed | 5780.04 ± 0.5% | 126.60 ± 0.6% | not timed | not timed | 10584.45 ± 0.3% | | 1.00 | 1.82 | 83.19 |
| opt/fixed-length/go33484-1 | 0 | 2035080.11 ± 0.3% | not timed | not timed | 1118838.34 ± 0.1% | 61538.61 ± 0.2% | not timed | not timed | 2014668.76 ± 0.2% | | 1.01 | 1.82 | 33.07 |
| opt/fixed-length/go33484-2 | 0 | 2034977.10 ± 0.4% | not timed | not timed | 1114694.51 ± 0.2% | 32344.76 ± 0.9% | not timed | not timed | 2014173.38 ± 0.4% | | 1.01 | 1.83 | 62.92 |
| opt/fixed-length/go33484-3 | 0 | 203706.26 ± 1.0% | not timed | not timed | 110530.97 ± 0.2% | 765.13 ± 0.1% | not timed | not timed | 201490.67 ± 1.0% | | 1.01 | 1.84 | 266.24 |
| opt/literal-alt/one-pattern | 1 | 558.01 ± 3.5% | not timed | not timed | 543.71 ± 0.1% | 0.40 ± 0.2% | not timed | not timed | 561.19 ± 1.6% | | 0.99 | 1.03 | 1386.77 |
| opt/onepass/fn-predicate | 916 | 376.25 ± 0.9% | not timed | not timed | 334.16 ± 0.2% | 202.37 ± 14.1% | not timed | not timed | 377.51 ± 0.5% | | 1.00 | 1.13 | 1.86 |
| opt/onepass/first-three-words-english | 35128 | 178.19 ± 7.5% | not timed | not timed | 201.44 ± 0.1% | 80.09 ± 11.0% | not timed | not timed | 182.71 ± 1.6% | | 0.98 | 0.88 | 2.22 |
| opt/prefilter/literal-english | 1 | 19246.47 ± 0.3% | not timed | not timed | 19598.27 ± 0.3% | 17455.18 ± 0.6% | not timed | not timed | 19266.56 ± 0.3% | | 1.00 | 0.98 | 1.10 |
| opt/prefilter/literal-casei-english | 1 | 13437.14 ± 0.3% | not timed | not timed | 4309.88 ± 0.2% | 32.87 ± 0.3% | not timed | not timed | 13459.71 ± 0.3% | | 1.00 | 3.12 | 408.74 |
| opt/prefilter/literal-russian | 1 | 20475.88 ± 0.7% | not timed | not timed | 19225.92 ± 1.3% | 3328.47 ± 0.3% | not timed | not timed | 20496.55 ± 0.7% | | 1.00 | 1.07 | 6.15 |
| opt/prefilter/literal-casei-russian | 1 | 8592.16 ± 0.2% | not timed | not timed | 3890.27 ± 0.2% | 31.69 ± 0.3% | not timed | not timed | 8580.33 ± 0.1% | | 1.00 | 2.21 | 271.10 |
| opt/prefilter/rust-functions | 948 | 6802.23 ± 0.2% | not timed | not timed | 8914.12 ± 0.4% | 1838.45 ± 0.2% | not timed | not timed | 6813.99 ± 0.5% | | 1.00 | 0.76 | 3.70 |
| opt/reverse-anchored/word-end | 1 | 29395669.26 ± 0.1% | not timed | not timed | 21513741.14 ± 0.5% | 50.40 ± 0.3% | not timed | not timed | 29390640.38 ± 0.1% | | 1.00 | 1.37 | 583199.22 |
| opt/reverse-inner/holmes | 2593 | 9638.54 ± 0.3% | not timed | not timed | 9475.30 ± 0.4% | 23.94 ± 1.5% | not timed | not timed | 9683.25 ± 0.3% | | 1.00 | 1.02 | 402.59 |
| opt/reverse-inner/email | 47 | 35715.05 ± 2.3% | not timed | not timed | 44894.37 ± 0.3% | 32.25 ± 0.2% | not timed | not timed | 36262.05 ± 1.9% | | 0.98 | 0.80 | 1107.44 |
| opt/reverse-inner/factored-prefix | 3542 | 595.03 ± 0.4% | not timed | not timed | 597.21 ± 0.1% | 12.51 ± 0.6% | not timed | not timed | 596.17 ± 0.5% | | 1.00 | 1.00 | 47.55 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20344.98 ± 0.1% | not timed | not timed | 613.72 ± 0.1% | 75.14 ± 0.1% | not timed | not timed | 20435.62 ± 0.1% | | 1.00 | 33.15 | 270.78 |
| opt/reverse-inner/no-quadratic-forward | 0 | 675.57 ± 4.7% | not timed | not timed | 288.02 ± 0.1% | 24.83 ± 0.1% | not timed | not timed | 670.56 ± 4.7% | | 1.01 | 2.35 | 27.20 |
| opt/reverse-suffix/holmes | 4073 | 10276.94 ± 0.3% | not timed | not timed | 8442.37 ± 0.3% | 23.94 ± 2.4% | not timed | not timed | 10297.03 ± 0.4% | | 1.00 | 1.22 | 429.20 |
| opt/reverse-suffix/no-quadratic | 0 | 20442.93 ± 0.3% | not timed | not timed | 619.42 ± 0.1% | 75.10 ± 0.1% | not timed | not timed | 20569.97 ± 0.1% | | 0.99 | 33.00 | 272.20 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.61 ± 7.2% | not timed | not timed | 130.81 ± 0.1% | 13.41 ± 14.7% | not timed | not timed | 161.00 ± 3.0% | | 1.00 | 1.23 | 11.97 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 157.89 ± 3.9% | not timed | not timed | 129.74 ± 0.0% | 13.12 ± 14.4% | not timed | not timed | 161.74 ± 0.2% | | 0.98 | 1.22 | 12.03 |
| reported/i1095-word-repetition/unicode-search | 512 | 203.99 ± 20.4% | not timed | not timed | 0.55 ± 0.1% | 112.06 ± 3.7% | not timed | not timed | 207.16 ± 22.3% | | 0.98 | 370.80 | 1.82 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.28 ± 0.3% | not timed | not timed | 292.35 ± 0.8% | 103.96 ± 8.0% | not timed | not timed | 321.19 ± 3.3% | | 1.00 | 1.10 | 3.09 |
| reported/i13-subset-regex/original-ascii | 4094 | 10233.04 ± 0.5% | not timed | not timed | 4459.08 ± 0.4% | 11.51 ± 0.1% | not timed | not timed | 10272.62 ± 1.0% | | 1.00 | 2.29 | 888.82 |
| reported/i13-subset-regex/original-unicode | 4094 | 10213.16 ± 1.1% | not timed | not timed | 252.59 ± 3.0% | 11.52 ± 0.1% | not timed | not timed | 10238.33 ± 1.1% | | 1.00 | 40.43 | 886.71 |
| reported/i13-subset-regex/big-ascii | 1955 | 9729.63 ± 2.1% | not timed | not timed | 68.00 ± 3.6% | 9.86 ± 0.2% | not timed | not timed | 9690.85 ± 2.1% | | 1.00 | 143.09 | 986.74 |
| reported/i13-subset-regex/big-unicode | 1955 | 9721.43 ± 2.4% | not timed | not timed | 12.27 ± 54.9% | 9.86 ± 0.1% | not timed | not timed | 9774.32 ± 1.9% | | 0.99 | 792.16 | 986.43 |
| reported/i13-subset-regex/huge-ascii | 55 | 9234.87 ± 2.1% | not timed | not timed | 11.02 ± 0.1% | 8.75 ± 0.2% | not timed | not timed | 9265.42 ± 2.5% | | 1.00 | 838.12 | 1055.19 |
| reported/i13-subset-regex/huge-unicode | 55 | 9206.75 ± 2.2% | not timed | not timed | 11.03 ± 0.3% | 8.69 ± 0.2% | not timed | not timed | 9259.95 ± 2.0% | | 0.99 | 834.65 | 1059.15 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.90 ± 0.0% | not timed | not timed | 11.01 ± 0.1% | 8.73 ± 0.9% | not timed | not timed | 5.89 ± 0.1% | | 1.00 | 0.54 | 0.68 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.88 ± 0.0% | not timed | not timed | 10.98 ± 0.3% | 8.75 ± 0.1% | not timed | not timed | 5.88 ± 0.1% | | 1.00 | 0.54 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 482.63 ± 0.2% | not timed | not timed | 104.21 ± 0.1% | 6.66 ± 0.1% | not timed | not timed | 481.98 ± 0.4% | | 1.00 | 4.63 | 72.42 |
| reported/i787-keywords/opt-ascii | 5674 | 483.14 ± 0.3% | not timed | not timed | 275.62 ± 0.3% | 10.36 ± 0.1% | not timed | not timed | 482.28 ± 0.3% | | 1.00 | 1.75 | 46.65 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.4% | not timed | not timed | 4.99 ± 0.1% | 0.05 ± 0.2% | not timed | not timed | 7.15 ± 0.4% | | 1.00 | 1.44 | 145.34 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.75 ± 0.3% | 0.01 ± 0.1% | not timed | not timed | 3.44 ± 0.2% | | 1.00 | 1.25 | 270.20 |
| slow/quadratic-haystack-1x | 100 | 22.25 ± 6.8% | not timed | not timed | 10.02 ± 0.1% | 1.02 ± 13.3% | not timed | not timed | 22.39 ± 2.0% | | 0.99 | 2.22 | 21.86 |
| slow/quadratic-haystack-2x | 200 | 19.93 ± 0.8% | not timed | not timed | 5.55 ± 0.1% | 0.55 ± 1.4% | not timed | not timed | 19.89 ± 7.0% | | 1.00 | 3.59 | 36.43 |
| unicode/codepoints/any-one | 1112064 | 294.13 ± 0.4% | not timed | not timed | 175.52 ± 0.1% | 18.12 ± 19.1% | not timed | not timed | 293.96 ± 0.3% | | 1.00 | 1.68 | 16.23 |
| unicode/codepoints/any-all | 4382592 | 292.74 ± 0.3% | not timed | not timed | 247.13 ± 0.2% | 117.45 ± 0.3% | not timed | not timed | 292.37 ± 0.2% | | 1.00 | 1.18 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.70 ± 1.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 602.28 ± 0.3% | not timed | not timed | 616.54 ± 0.3% | 135.48 ± 0.4% | not timed | not timed | 603.18 ± 0.3% | | 1.00 | 0.98 | 4.45 |
| unicode/overlapping-words/ascii | 6156 | 41.64 ± 0.5% | not timed | not timed | 38.89 ± 0.1% | 3.94 ± 1.5% | not timed | not timed | 41.64 ± 0.4% | | 1.00 | 1.07 | 10.56 |
| unicode/overlapping-words/english | 6156 | 6.26 ± 1.4% | not timed | not timed | 4.46 ± 0.2% | 2.34 ± 0.1% | not timed | not timed | 6.30 ± 1.3% | | 0.99 | 1.40 | 2.67 |
| unicode/overlapping-words/russian | 5710 | 2.96 ± 7.9% | not timed | not timed | 4.09 ± 0.1% | 6.28 ± 9.6% | not timed | not timed | 2.95 ± 0.2% | | 1.00 | 0.72 | 0.47 |
| unicode/word/boundary-any-english | 450561 | 124.86 ± 6.2% | not timed | not timed | 82.47 ± 0.2% | 11.47 ± 13.9% | not timed | not timed | 125.66 ± 0.6% | | 0.99 | 1.51 | 10.89 |
| unicode/word/boundary-long-english | 3466 | 609.05 ± 0.4% | not timed | not timed | 606.26 ± 0.2% | 32.41 ± 1.0% | not timed | not timed | 608.76 ± 0.6% | | 1.00 | 1.00 | 18.79 |
| unicode/word/around-holmes-english | 27 | 18023.82 ± 0.3% | not timed | not timed | 19324.68 ± 0.5% | 22.17 ± 0.7% | not timed | not timed | 18022.61 ± 0.3% | | 1.00 | 0.93 | 813.04 |
| wild/bibleref/long | 874 | 568.34 ± 0.2% | not timed | not timed | 582.78 ± 0.1% | 6.79 ± 0.2% | not timed | not timed | 568.14 ± 0.3% | | 1.00 | 0.98 | 83.74 |
| wild/bibleref/short | 30 | 28.87 ± 6.7% | not timed | not timed | 30.90 ± 0.3% | 13.98 ± 10.8% | not timed | not timed | 28.77 ± 2.7% | | 1.00 | 0.93 | 2.07 |
| wild/bibleref/line | 874 | 391.16 ± 0.1% | not timed | not timed | 209.51 ± 0.1% | 9.23 ± 0.3% | not timed | not timed | 390.08 ± 0.1% | | 1.00 | 1.87 | 42.38 |
| wild/caddy/caddy | 6 | 414.14 ± 5.2% | not timed | not timed | 247.66 ± 0.1% | 68.51 ± 14.0% | not timed | not timed | 414.83 ± 0.2% | | 1.00 | 1.67 | 6.05 |
| wild/dot-star-capture/rust-src-tools | 6 | 1060.81 ± 0.6% | not timed | not timed | 344.44 ± 0.2% | 13.29 ± 0.3% | not timed | not timed | 1062.85 ± 1.0% | | 1.00 | 3.08 | 79.81 |
| wild/ruff/noqa | 84 | 441.40 ± 0.1% | not timed | not timed | 457.33 ± 0.1% | 19.55 ± 2.0% | not timed | not timed | 441.23 ± 0.1% | | 1.00 | 0.97 | 22.58 |
| wild/ruff/unnecessary-coding-comment | 16 | 980.18 ± 0.6% | not timed | not timed | 702.13 ± 0.1% | 136.40 ± 10.9% | not timed | not timed | 980.75 ± 0.6% | | 1.00 | 1.40 | 7.19 |
| wild/ruff/string-quote-prefix | 2972 | 1420.37 ± 0.8% | not timed | not timed | 404.20 ± 0.1% | 378.63 ± 30.1% | not timed | not timed | 1420.27 ± 0.7% | | 1.00 | 3.51 | 3.75 |
| wild/ruff/space-around-operator | 1224378 | 221.92 ± 1.9% | not timed | not timed | 186.50 ± 0.1% | 18.43 ± 2.2% | not timed | not timed | 222.47 ± 1.9% | | 1.00 | 1.19 | 12.04 |
| wild/ruff/shebang | 282 | 1020.91 ± 0.5% | not timed | not timed | 329.74 ± 0.1% | 112.14 ± 17.6% | not timed | not timed | 1019.89 ± 0.4% | | 1.00 | 3.10 | 9.10 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13530.69 ± 0.2% | not timed | not timed | 13876.19 ± 0.2% | 6916.58 ± 1.2% | not timed | not timed | 13505.38 ± 0.2% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12846.30 ± 0.4% | not timed | not timed | 13501.66 ± 0.4% | 6384.64 ± 0.4% | not timed | not timed | 12866.95 ± 0.3% | | 1.00 | 0.95 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12595.11 ± 0.6% | not timed | not timed | 13674.63 ± 0.3% | 6606.51 ± 0.4% | not timed | not timed | 12606.62 ± 0.4% | | 1.00 | 0.92 | 1.91 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9771.29 ± 0.3% | not timed | not timed | 13568.51 ± 0.3% | 6716.06 ± 0.6% | not timed | not timed | 9780.32 ± 0.3% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 463.66 ± 0.5% | not timed | not timed | 65.15 ± 0.3% | 2.24 ± 0.8% | not timed | not timed | 463.37 ± 0.8% | | 1.00 | 7.12 | 207.14 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 54.7% | not timed | not timed | 0.01 ± 0.7% | 0.01 ± 22.4% | not timed | not timed | 0.03 ± 65.4% | | 0.99 | 3.05 | 3.92 |
| dictionary/compile/english-15 | 1 | 0.34 ± 21.0% | not timed | not timed | 0.07 ± 0.5% | 0.10 ± 10.8% | not timed | not timed | 0.35 ± 0.5% | | 0.98 | 4.90 | 3.31 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 12.0% | not timed | not timed | 0.02 ± 0.8% | 34.62 ± 5.7% | not timed | not timed | 0.22 ± 4.5% | | 1.02 | 11.98 | 0.0066 |
| reported/i1095-word-repetition/ascii-compile | 1 | 45.55 ± 21.4% | not timed | not timed | 11.55 ± 0.3% | 59.65 ± 18.4% | not timed | not timed | 46.38 ± 1.1% | | 0.98 | 3.94 | 0.76 |
| reported/i787-keywords/compile | 1 | 35.72 ± 2.2% | not timed | not timed | 2.10 ± 0.9% | 16.79 ± 25.4% | not timed | not timed | 35.72 ± 14.7% | | 1.00 | 17.02 | 2.13 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 342.43 ± 6.2% | not timed | not timed | 125.10 ± 0.1% | 579.90 ± 24.7% | not timed | not timed | 345.46 ± 1.2% | | 0.99 | 2.74 | 0.59 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.74 ± 1.5% | not timed | not timed | 4.13 ± 0.2% | 40.71 ± 9.6% | not timed | not timed | 45.55 ± 3.0% | | 1.00 | 11.09 | 1.12 |
| unicode/compile/one-letter | 53 | 6.52 ± 11.2% | not timed | not timed | 4.54 ± 0.8% | 65.49 ± 11.5% | not timed | not timed | 6.62 ± 8.2% | | 0.98 | 1.44 | 0.0996 |
| unicode/compile/fifty-letters | 1 | 1.01 ± 16.4% | not timed | not timed | 0.10 ± 0.8% | 65.27 ± 9.2% | not timed | not timed | 1.03 ± 2.6% | | 0.98 | 10.22 | 0.0155 |
| unicode/compile/fifty-letters-ascii | 1 | 215.26 ± 3.5% | not timed | not timed | 52.85 ± 0.2% | 201.92 ± 16.6% | not timed | not timed | 218.10 ± 3.6% | | 0.99 | 4.07 | 1.07 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 336.31 ± 15.3% | not timed | not timed | 47.36 ± 0.3% | 671.81 ± 30.3% | not timed | not timed | 340.69 ± 1.6% | | 0.99 | 7.10 | 0.50 |
| unicode/compile/match-every-line-ascii | 4 | 562.75 ± 11.2% | not timed | not timed | 144.97 ± 0.2% | 672.19 ± 30.2% | not timed | not timed | 578.75 ± 1.3% | | 0.97 | 3.88 | 0.84 |
| unicode/compile/negated-class-matches-codepoint | 1 | 290.65 ± 13.1% | not timed | not timed | 51.53 ± 0.5% | 1265.89 ± 27.2% | not timed | not timed | 292.16 ± 2.0% | | 0.99 | 5.64 | 0.23 |
| wild/bibleref/compile | 3 | 5.68 ± 20.4% | not timed | not timed | 1.94 ± 0.5% | 31.96 ± 11.9% | not timed | not timed | 5.86 ± 19.6% | | 0.97 | 2.93 | 0.18 |
| wild/url/compile | 1 | 0.54 ± 12.1% | not timed | not timed | 0.14 ± 0.1% | 0.43 ± 26.4% | not timed | not timed | 0.56 ± 25.4% | | 0.97 | 3.77 | 1.27 |

