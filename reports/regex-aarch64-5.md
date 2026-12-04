# bench-regex

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261129.201.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/47290499140 |
| Date | 2026-12-04 |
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
| literal: a word | 217 | 18876.58 ± 1.3% | 10695.10 ± 0.3% | 28.96 ± 0.6% | 17835.21 ± 2.7% | 8961.74 ± 9.4% | 17.28 ± 0.2% | 86.70 ± 0.3% | 18966.17 ± 1.2% | 1.76 | 1.00 | 1.06 | 2.11 |
| literal: a word that is not there | 0 | 21187.01 ± 4.4% | 9836.35 ± 0.7% | 28.97 ± 0.8% | 19481.75 ± 3.5% | 28851.41 ± 1.6% | 17.10 ± 0.1% | 83.17 ± 0.4% | 20891.23 ± 3.1% | 2.15 | 1.01 | 1.09 | 0.73 |
| literal: one of four words | 661 | 6363.70 ± 0.3% | 1777.93 ± 0.8% | 15.51 ± 0.6% | 3948.46 ± 0.2% | 21.87 ± 0.1% | 5.41 ± 0.2% | 6.74 ± 0.2% | 6364.24 ± 0.5% | 3.58 | 1.00 | 1.61 | 290.95 |
| literal: a word in any case | 217 | 14134.82 ± 0.5% | 1909.54 ± 0.3% | 21.86 ± 0.2% | 3961.29 ± 0.1% | 37.98 ± 0.2% | refused | differs | 14154.58 ± 0.2% | 7.40 | 1.00 | 3.57 | 372.14 |
| literal: an href attribute | 33 | 15449.51 ± 2.3% | 617.28 ± 0.1% | 26.86 ± 0.3% | 16672.68 ± 2.1% | 2243.79 ± 6.2% | 13.08 ± 0.3% | 75.73 ± 0.8% | 15528.63 ± 2.4% | 25.03 | 0.99 | 0.93 | 6.89 |
| literal: a word, second text | 123 | 19124.74 ± 3.0% | 4564.11 ± 0.4% | 28.46 ± 0.2% | 18079.81 ± 3.9% | 7583.84 ± 2.8% | 20.10 ± 0.7% | 71.08 ± 0.3% | 19263.31 ± 0.9% | 4.19 | 0.99 | 1.06 | 2.52 |
| class: two capitalized words | 1331 | 1152.69 ± 0.3% | 608.69 ± 0.2% | 26.92 ± 0.4% | 585.62 ± 0.1% | 40.49 ± 6.2% | 14.72 ± 0.4% | 69.14 ± 0.4% | 1152.61 ± 0.3% | 1.89 | 1.00 | 1.97 | 28.47 |
| class: a word that ends in ing | 3399 | 580.37 ± 0.2% | 580.41 ± 0.3% | 18.65 ± 0.3% | 547.53 ± 0.3% | 29.61 ± 12.6% | 8.18 ± 0.1% | 18.40 ± 0.3% | 581.11 ± 0.2% | 1.00 | 1.00 | 1.06 | 19.60 |
| class: a word in capitals | 2332 | 1528.48 ± 0.4% | 610.63 ± 0.2% | 28.40 ± 0.3% | 572.11 ± 0.1% | 43.48 ± 0.2% | 17.12 ± 0.3% | 83.97 ± 0.3% | 1534.65 ± 0.4% | 2.50 | 1.00 | 2.67 | 35.15 |
| class: a number | 8288 | 2611.11 ± 0.6% | 839.86 ± 0.1% | 28.17 ± 0.6% | 1720.21 ± 0.2% | 40.15 ± 15.6% | 0.54 ± 0.7% | 57.75 ± 0.2% | 2621.65 ± 0.5% | 3.11 | 1.00 | 1.52 | 65.03 |
| class: two capitalized words, second text | 5359 | 525.53 ± 0.2% | 531.24 ± 0.2% | 24.43 ± 0.2% | 485.39 ± 0.1% | 33.93 ± 10.7% | 17.08 ± 0.3% | 64.25 ± 0.1% | 524.03 ± 0.3% | 0.99 | 1.00 | 1.08 | 15.49 |
| other: a word between two words | 6104 | 777.17 ± 0.3% | 601.82 ± 0.2% | 24.47 ± 0.2% | 729.13 ± 0.3% | 109.72 ± 13.6% | 11.16 ± 0.2% | 70.26 ± 0.2% | 780.01 ± 0.4% | 1.29 | 1.00 | 1.07 | 7.08 |
| other: a number before a unit, second text | 1481 | 6133.82 ± 0.5% | 1141.30 ± 0.5% | 27.28 ± 0.3% | 5607.79 ± 0.4% | 40.67 ± 8.8% | 18.08 ± 0.1% | 67.55 ± 0.2% | 6129.80 ± 0.6% | 5.37 | 1.00 | 1.09 | 150.82 |
| other: a heading's start tag | 110 | 13787.86 ± 2.9% | 748.95 ± 0.1% | 28.03 ± 0.4% | 1709.33 ± 0.5% | 1582.02 ± 6.4% | 16.18 ± 0.3% | 90.02 ± 0.3% | 13907.71 ± 2.1% | 18.41 | 0.99 | 8.07 | 8.72 |
| other: a whole word | 217 | 15820.66 ± 0.8% | 608.11 ± 0.2% | 29.25 ± 0.4% | 14374.74 ± 1.6% | 49.36 ± 0.5% | 13.32 ± 1.6% | 56.71 ± 0.4% | 15875.86 ± 2.2% | 26.02 | 1.00 | 1.10 | 320.51 |
| other: a line's first word, second text | 3716 | 2571.27 ± 0.7% | 597.91 ± 0.3% | 30.86 ± 0.3% | 1725.39 ± 0.6% | 62.64 ± 4.6% | refused | refused | 2574.19 ± 1.0% | 4.30 | 1.00 | 1.49 | 41.05 |
| other: fourteen octets before an x | 87 | 21390.34 ± 4.6% | 209.12 ± 0.4% | 7.54 ± 0.1% | 3986.53 ± 1.2% | 10.64 ± 0.3% | differs | 17.90 ± 0.1% | 21281.34 ± 1.8% | 102.29 | 1.01 | 5.37 | 2010.37 |
| other: a Greek word | 21815 | 529.11 ± 0.5% | 420.38 ± 0.3% | 38.78 ± 0.5% | 289.50 ± 0.3% | 47.12 ± 15.0% | differs | refused | 531.45 ± 0.4% | 1.26 | 1.00 | 1.83 | 11.23 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.74 ± 0.2% | 29.71 ± 0.1% | 1.01 ± 0.2% | 19.58 ± 0.6% | 2.76 ± 0.6% | differs | 4.04 ± 0.2% | 29.69 ± 0.2% | 1.00 | 1.00 | 1.52 | 10.78 |
| a UUID | 32895 | 24.28 ± 0.1% | 24.20 ± 1.9% | 0.84 ± 0.2% | 15.26 ± 0.3% | 3.10 ± 0.1% | 0.74 ± 0.2% | 3.65 ± 0.7% | 24.22 ± 2.1% | 1.00 | 1.00 | 1.59 | 7.82 |
| an IPv4 address | 33176 | 39.15 ± 0.2% | 39.07 ± 0.2% | 2.31 ± 0.4% | 29.47 ± 0.2% | 6.64 ± 0.4% | differs | 4.14 ± 0.3% | 39.15 ± 0.3% | 1.00 | 1.00 | 1.33 | 5.90 |
| a date and time | 32954 | 34.29 ± 0.2% | 34.07 ± 0.1% | 1.61 ± 0.4% | 21.50 ± 0.3% | 7.05 ± 0.2% | 1.25 ± 0.2% | 7.15 ± 0.3% | 34.08 ± 0.3% | 1.01 | 1.01 | 1.60 | 4.87 |
| a field path | 32606 | 32.94 ± 0.1% | 32.97 ± 0.2% | 1.15 ± 0.1% | 23.22 ± 0.2% | 3.48 ± 1.3% | differs | 2.96 ± 0.3% | 32.99 ± 0.3% | 1.00 | 1.00 | 1.42 | 9.46 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.06 ± 0.2% | 11.00 ± 0.3% | 11.04 ± 0.2% | 11.86 ± 0.2% | 4.95 ± 1.2% | 0.94 ± 0.6% | none | 11.00 ± 0.4% | 1.01 | 1.00 | 0.93 | 2.23 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 227.95 ± 0.2% | 228.01 ± 0.2% | 270.58 ± 0.3% | 88.68 ± 4.4% | 216.23 ± 13.1% | 473.00 ± 1.9% | 3830.79 ± 0.7% | 228.10 ± 0.1% | 1.00 | 1.00 | 2.57 | 1.05 |
| a UUID | 62 | 157.56 ± 0.3% | 157.86 ± 0.4% | 177.06 ± 0.4% | 46.50 ± 0.6% | 97.07 ± 1.9% | 181.34 ± 1.8% | 4357.96 ± 0.7% | 157.81 ± 0.3% | 1.00 | 1.00 | 3.39 | 1.62 |
| an IPv4 address | 29 | 410.78 ± 0.4% | 411.24 ± 0.3% | 571.38 ± 0.5% | 77.31 ± 0.3% | 127.69 ± 1.4% | 298.62 ± 0.8% | 7660.75 ± 0.4% | 409.50 ± 0.6% | 1.00 | 1.00 | 5.31 | 3.22 |
| a date and time | 56 | 281.53 ± 0.1% | 281.22 ± 0.2% | 346.82 ± 0.2% | 73.19 ± 0.5% | 132.10 ± 2.2% | 325.39 ± 1.9% | 4912.28 ± 0.7% | 281.41 ± 0.2% | 1.00 | 1.00 | 3.85 | 2.13 |
| a field path | 39 | 232.54 ± 0.1% | 232.83 ± 0.2% | 276.33 ± 0.4% | 80.86 ± 0.1% | 200.23 ± 1.7% | 498.15 ± 2.2% | 4911.66 ± 0.7% | 232.12 ± 0.3% | 1.00 | 1.00 | 2.88 | 1.16 |
| literal: a word | 7 | 562.78 ± 0.4% | 604.51 ± 0.8% | 1027.71 ± 1.1% | 513.24 ± 0.7% | 619.16 ± 2.8% | 958.24 ± 0.2% | 30952.77 ± 0.1% | 564.35 ± 0.7% | 0.93 | 1.00 | 1.10 | 0.91 |
| literal: a word that is not there | 8 | 535.16 ± 0.4% | 577.09 ± 0.4% | 961.80 ± 0.5% | 468.15 ± 0.2% | 589.55 ± 2.1% | 907.00 ± 0.6% | 29256.51 ± 0.3% | 535.65 ± 0.4% | 0.93 | 1.00 | 1.14 | 0.91 |
| literal: one of four words | 26 | 232.25 ± 0.6% | 351.12 ± 0.3% | 464.18 ± 1.4% | 49.61 ± 1.7% | 236.72 ± 2.2% | 376.18 ± 2.7% | 15980.52 ± 0.1% | 232.32 ± 0.3% | 0.66 | 1.00 | 4.68 | 0.98 |
| literal: a word in any case | 11 | 428.18 ± 0.5% | 455.92 ± 0.4% | 660.43 ± 0.6% | 15.64 ± 0.4% | 640.21 ± 2.1% | refused | 23419.98 ± 0.5% | 428.40 ± 0.5% | 0.94 | 1.00 | 27.38 | 0.67 |
| literal: an href attribute | 12 | 299.30 ± 0.8% | 307.95 ± 0.4% | 390.44 ± 0.3% | 45.16 ± 1.1% | 492.59 ± 1.4% | 758.11 ± 0.6% | 21970.13 ± 0.2% | 299.98 ± 0.2% | 0.97 | 1.00 | 6.63 | 0.61 |
| literal: a word, second text | 10 | 491.75 ± 0.5% | 533.29 ± 0.4% | 850.83 ± 0.6% | 416.50 ± 0.9% | 531.53 ± 1.4% | 783.73 ± 0.6% | 27453.71 ± 0.3% | 491.00 ± 0.4% | 0.92 | 1.00 | 1.18 | 0.93 |
| class: two capitalized words | 23 | 431.25 ± 0.9% | 455.69 ± 0.7% | 662.81 ± 0.7% | 101.95 ± 1.2% | 495.04 ± 2.4% | 738.58 ± 1.6% | 6503.17 ± 0.6% | 431.69 ± 1.4% | 0.95 | 1.00 | 4.23 | 0.87 |
| class: a word that ends in ing | 9 | 532.36 ± 0.3% | 589.39 ± 0.3% | 1008.32 ± 0.6% | 132.67 ± 0.5% | 751.34 ± 0.6% | 1107.36 ± 0.9% | 16098.96 ± 0.2% | 533.10 ± 0.1% | 0.90 | 1.00 | 4.01 | 0.71 |
| class: a word in capitals | 16 | 505.09 ± 0.2% | 541.10 ± 0.4% | 869.12 ± 0.3% | 136.53 ± 1.3% | 740.05 ± 1.7% | 1009.60 ± 0.7% | 8580.44 ± 0.4% | 504.96 ± 0.2% | 0.93 | 1.00 | 3.70 | 0.68 |
| class: a number | 6 | 637.21 ± 0.4% | 694.46 ± 0.4% | 1321.28 ± 0.1% | 42.07 ± 0.7% | 1385.37 ± 1.5% | 1843.69 ± 1.0% | 23028.89 ± 0.1% | 638.09 ± 0.3% | 0.92 | 1.00 | 15.15 | 0.46 |
| class: two capitalized words, second text | 23 | 431.78 ± 0.4% | 456.41 ± 0.2% | 662.90 ± 0.3% | 103.07 ± 2.9% | 494.79 ± 2.1% | 733.14 ± 1.1% | 6491.15 ± 1.3% | 431.20 ± 0.3% | 0.95 | 1.00 | 4.19 | 0.87 |
| other: a word between two words | 13 | 487.94 ± 0.3% | 503.47 ± 0.5% | 768.44 ± 0.2% | 135.22 ± 0.4% | 498.00 ± 9.8% | 806.28 ± 0.6% | 14890.85 ± 0.2% | 486.95 ± 0.6% | 0.97 | 1.00 | 3.61 | 0.98 |
| other: a number before a unit, second text | 15 | 397.03 ± 0.2% | 434.12 ± 0.1% | 624.78 ± 0.3% | 39.70 ± 0.3% | 625.89 ± 1.7% | 887.94 ± 0.1% | 15377.96 ± 0.2% | 397.61 ± 0.2% | 0.91 | 1.00 | 10.00 | 0.63 |
| other: a heading's start tag | 13 | 317.81 ± 0.2% | 322.83 ± 0.6% | 414.06 ± 0.5% | 43.60 ± 0.4% | 620.58 ± 2.1% | 876.27 ± 0.7% | 18454.67 ± 0.1% | 317.63 ± 0.7% | 0.98 | 1.00 | 7.29 | 0.51 |
| other: a whole word | 11 | 512.28 ± 0.3% | 542.44 ± 0.2% | 864.91 ± 0.5% | 120.95 ± 0.3% | 557.62 ± 1.5% | 839.56 ± 0.2% | 27265.88 ± 0.2% | 512.19 ± 0.5% | 0.94 | 1.00 | 4.24 | 0.92 |
| other: a line's first word, second text | 17 | 499.80 ± 0.5% | 530.57 ± 0.4% | 842.11 ± 0.3% | 130.12 ± 0.2% | 700.17 ± 1.3% | refused | refused | 501.92 ± 0.4% | 0.94 | 1.00 | 3.84 | 0.71 |
| other: fourteen octets before an x | 16 | 102.41 ± 0.4% | 145.52 ± 0.6% | 164.88 ± 0.4% | 15.04 ± 0.5% | 449.49 ± 0.8% | 414.78 ± 0.8% | 12901.15 ± 0.3% | 102.51 ± 0.3% | 0.70 | 1.00 | 6.81 | 0.23 |
| other: a Greek word | 8 | 455.41 ± 0.2% | 593.14 ± 0.6% | 1034.13 ± 0.3% | 58.77 ± 0.7% | 1367.65 ± 0.3% | 1819.40 ± 0.7% | refused | 455.36 ± 0.6% | 0.77 | 1.00 | 7.75 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 16872.90 ± 0.5% | not timed | not timed | 15820.52 ± 0.9% | 2047.31 ± 19.8% | not timed | not timed | 16808.78 ± 0.8% | | 1.00 | 1.07 | 8.24 |
| 01-literal/sherlock-casei-en | 522 | 11768.66 ± 1.4% | not timed | not timed | 3594.55 ± 0.3% | 32.54 ± 1.8% | not timed | not timed | 11752.89 ± 1.9% | | 1.00 | 3.27 | 361.64 |
| 01-literal/sherlock-ru | 724 | 17964.12 ± 1.0% | not timed | not timed | 17250.91 ± 1.0% | 1483.15 ± 10.9% | not timed | not timed | 17949.71 ± 0.6% | | 1.00 | 1.04 | 12.11 |
| 01-literal/sherlock-casei-ru | 746 | 6134.85 ± 0.3% | not timed | not timed | 3331.35 ± 0.2% | 31.74 ± 0.2% | not timed | not timed | 6143.26 ± 0.4% | | 1.00 | 1.84 | 193.26 |
| 01-literal/sherlock-zh | 30 | 17986.67 ± 1.5% | not timed | not timed | 18222.99 ± 0.4% | 2574.89 ± 12.1% | not timed | not timed | 17957.88 ± 0.6% | | 1.00 | 0.99 | 6.99 |
| 02-literal-alternate/sherlock-en | 714 | 6120.20 ± 0.2% | not timed | not timed | 3940.48 ± 0.1% | 15.97 ± 0.1% | not timed | not timed | 6122.41 ± 0.3% | | 1.00 | 1.55 | 383.16 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1964.70 ± 1.2% | not timed | not timed | 696.90 ± 0.3% | 11.11 ± 0.1% | not timed | not timed | 1972.23 ± 1.0% | | 1.00 | 2.82 | 176.78 |
| 02-literal-alternate/sherlock-ru | 899 | 5536.66 ± 0.2% | not timed | not timed | 3253.94 ± 0.2% | 22.63 ± 0.1% | not timed | not timed | 5536.33 ± 0.3% | | 1.00 | 1.70 | 244.64 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2048.57 ± 0.5% | not timed | not timed | 1230.27 ± 0.2% | 9.15 ± 0.1% | not timed | not timed | 2051.13 ± 0.4% | | 1.00 | 1.67 | 223.93 |
| 02-literal-alternate/sherlock-zh | 207 | 7313.89 ± 0.3% | not timed | not timed | 4162.33 ± 0.1% | 31.51 ± 0.2% | not timed | not timed | 7322.82 ± 0.2% | | 1.00 | 1.76 | 232.09 |
| 03-date/ascii | 111817 | 131.87 ± 0.9% | not timed | not timed | 94.81 ± 0.1% | 0.20 ± 5.8% | not timed | not timed | 132.36 ± 0.5% | | 1.00 | 1.39 | 651.93 |
| 04-ruff-noqa/real | 84 | 441.57 ± 0.2% | not timed | not timed | 473.20 ± 0.2% | 19.56 ± 1.3% | not timed | not timed | 441.56 ± 0.1% | | 1.00 | 0.93 | 22.58 |
| 04-ruff-noqa/tweaked | 44 | 832.87 ± 3.0% | not timed | not timed | 465.14 ± 2.1% | 359.81 ± 6.2% | not timed | not timed | 831.71 ± 0.3% | | 1.00 | 1.79 | 2.31 |
| 05-lexer-veryl/single | 124800 | 5.19 ± 1.7% | not timed | not timed | 5.18 ± 0.1% | 0.20 ± 2.5% | not timed | not timed | 5.29 ± 4.2% | | 0.98 | 1.00 | 25.35 |
| 06-cloud-flare-redos/original | 107 | 444.57 ± 9.1% | not timed | not timed | 212.99 ± 0.1% | 24.92 ± 0.2% | not timed | not timed | 444.91 ± 0.1% | | 1.00 | 2.09 | 17.84 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.47 ± 7.0% | not timed | not timed | 224.18 ± 0.1% | 26.74 ± 11.7% | not timed | not timed | 445.76 ± 0.2% | | 1.00 | 1.99 | 16.70 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.32 ± 1.7% | not timed | not timed | 255.34 ± 0.6% | 28.78 ± 0.2% | not timed | not timed | 627.81 ± 0.1% | | 1.00 | 2.46 | 21.80 |
| 07-unicode-character-data/parse-line | 558784 | 235.50 ± 0.7% | not timed | not timed | 178.60 ± 0.2% | 41.51 ± 1.1% | not timed | not timed | 235.27 ± 0.9% | | 1.00 | 1.32 | 5.67 |
| 08-words/all-english | 56691 | 125.83 ± 0.8% | not timed | not timed | 81.64 ± 0.1% | 11.56 ± 2.2% | not timed | not timed | 125.97 ± 1.1% | | 1.00 | 1.54 | 10.88 |
| 08-words/long-english | 839 | 622.21 ± 0.2% | not timed | not timed | 595.98 ± 0.2% | 32.55 ± 0.5% | not timed | not timed | 624.27 ± 0.3% | | 1.00 | 1.04 | 19.11 |
| 09-aws-keys/full | 0 | 988.45 ± 0.4% | not timed | not timed | 478.83 ± 0.1% | 64.47 ± 0.2% | not timed | not timed | 988.73 ± 0.1% | | 1.00 | 2.06 | 15.33 |
| 09-aws-keys/quick | 0 | 962.72 ± 0.2% | not timed | not timed | 992.22 ± 0.5% | 416.51 ± 0.5% | not timed | not timed | 964.13 ± 0.3% | | 1.00 | 0.97 | 2.31 |
| 10-bounded-repeat/letters-en | 1833 | 578.54 ± 1.5% | not timed | not timed | 517.37 ± 0.5% | 19.56 ± 0.6% | not timed | not timed | 578.71 ± 2.4% | | 1.00 | 1.12 | 29.58 |
| 10-bounded-repeat/letters-ru | 3475 | 502.48 ± 1.1% | not timed | not timed | 478.57 ± 0.1% | 22.20 ± 16.6% | not timed | not timed | 505.04 ± 0.5% | | 0.99 | 1.05 | 22.63 |
| 10-bounded-repeat/context | 53 | 105.01 ± 2.5% | not timed | not timed | 65.72 ± 0.5% | 19.85 ± 0.1% | not timed | not timed | 104.64 ± 2.3% | | 1.00 | 1.60 | 5.29 |
| 10-bounded-repeat/capitals | 11 | 634.73 ± 8.2% | not timed | not timed | 616.34 ± 0.1% | 36.56 ± 0.1% | not timed | not timed | 636.61 ± 8.3% | | 1.00 | 1.03 | 17.36 |
| 11-unstructured-to-json/extract | 600 | 89.70 ± 0.5% | not timed | not timed | 76.66 ± 0.3% | 48.74 ± 1.3% | not timed | not timed | 89.83 ± 0.6% | | 1.00 | 1.17 | 1.84 |
| 12-dictionary/single | 1 | 560.34 ± 1.4% | not timed | not timed | 559.27 ± 0.6% | 0.41 ± 0.1% | not timed | not timed | 561.68 ± 1.5% | | 1.00 | 1.00 | 1380.81 |
| 14-quadratic/1x | 100 | 22.49 ± 1.8% | not timed | not timed | 10.08 ± 0.2% | 0.98 ± 3.1% | not timed | not timed | 22.61 ± 2.3% | | 0.99 | 2.23 | 22.98 |
| 14-quadratic/2x | 200 | 19.90 ± 1.8% | not timed | not timed | 5.56 ± 0.1% | 0.53 ± 0.8% | not timed | not timed | 19.93 ± 0.8% | | 1.00 | 3.58 | 37.25 |
| 14-quadratic/10x | 1000 | 12.41 ± 0.3% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.9% | not timed | not timed | 12.41 ± 0.3% | | 1.00 | 10.23 | 107.26 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.09 ± 0.5% | not timed | not timed | 0.34 ± 0.5% | 0.53 ± 5.2% | not timed | not timed | 1.09 ± 2.6% | | 1.00 | 3.20 | 2.04 |
| 04-ruff-noqa/compile-real | 1 | 104.86 ± 0.6% | not timed | not timed | 13.88 ± 0.5% | 136.34 ± 11.6% | not timed | not timed | 104.94 ± 0.4% | | 1.00 | 7.56 | 0.77 |
| 05-lexer-veryl/compile-single | 1 | 14.35 ± 1.4% | not timed | not timed | 2.50 ± 0.6% | 6.28 ± 14.2% | not timed | not timed | 14.36 ± 2.0% | | 1.00 | 5.73 | 2.29 |
| 07-unicode-character-data/compile | 1 | 115.71 ± 1.0% | not timed | not timed | 26.13 ± 0.4% | 35.87 ± 2.1% | not timed | not timed | 116.38 ± 1.7% | | 0.99 | 4.43 | 3.23 |
| 09-aws-keys/compile-full | 1 | 53.37 ± 0.9% | not timed | not timed | 8.28 ± 0.6% | 22.96 ± 1.4% | not timed | not timed | 53.64 ± 0.5% | | 1.00 | 6.45 | 2.32 |
| 09-aws-keys/compile-quick | 1 | 185.73 ± 0.3% | not timed | not timed | 47.52 ± 0.2% | 131.39 ± 3.5% | not timed | not timed | 186.02 ± 0.3% | | 1.00 | 3.91 | 1.41 |
| 10-bounded-repeat/compile-context | 1 | 63.03 ± 0.5% | not timed | not timed | 11.09 ± 0.2% | 15.48 ± 5.3% | not timed | not timed | 63.01 ± 0.9% | | 1.00 | 5.68 | 4.07 |
| 10-bounded-repeat/compile-capitals | 1 | 77.82 ± 1.8% | not timed | not timed | 8.08 ± 0.3% | 23.32 ± 0.6% | not timed | not timed | 77.88 ± 1.6% | | 1.00 | 9.63 | 3.34 |
| 11-unstructured-to-json/compile | 1 | 179.27 ± 0.5% | not timed | not timed | 40.91 ± 0.8% | 66.51 ± 3.1% | not timed | not timed | 179.82 ± 0.2% | | 1.00 | 4.38 | 2.70 |
| 12-dictionary/compile-single | 1 | 0.34 ± 1.4% | not timed | not timed | 0.07 ± 1.3% | 0.09 ± 15.9% | not timed | not timed | 0.34 ± 3.4% | | 1.00 | 5.03 | 3.78 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.58 ± 2.2% | not timed | not timed | 6.58 ± 0.2% | 0.53 ± 21.0% | not timed | not timed | 7.70 ± 2.1% | | 0.98 | 1.15 | 14.38 |
| dictionary/search/english-10 | 690 | 431.21 ± 6.5% | not timed | not timed | 166.62 ± 0.6% | 0.00 ± 2.1% | not timed | not timed | 431.55 ± 6.7% | | 1.00 | 2.59 | 158313.06 |
| dictionary/search/english-15 | 15 | 564.42 ± 1.4% | not timed | not timed | 558.37 ± 0.1% | 0.37 ± 0.5% | not timed | not timed | 566.06 ± 1.4% | | 1.00 | 1.01 | 1527.17 |
| folly/awyer-inn-busted | 1 | 21517.29 ± 0.1% | not timed | not timed | 142.79 ± 0.1% | 43.30 ± 0.5% | not timed | not timed | 21527.38 ± 0.2% | | 1.00 | 150.69 | 496.89 |
| folly/literal-never-match-rare | 0 | 20463.55 ± 0.8% | not timed | not timed | 19225.92 ± 1.3% | 39585.69 ± 2.8% | not timed | not timed | 20407.51 ± 1.0% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12567.07 ± 4.0% | not timed | not timed | 19153.10 ± 1.4% | 2193.26 ± 0.5% | not timed | not timed | 12622.57 ± 3.7% | | 1.00 | 0.66 | 5.73 |
| folly/literal-never-match-tricksy | 1 | 8876.99 ± 0.2% | not timed | not timed | 4420.29 ± 0.3% | 3051.51 ± 0.4% | not timed | not timed | 8873.12 ± 0.5% | | 1.00 | 2.01 | 2.91 |
| grep/every-line | 239963 | 1296.76 ± 0.1% | not timed | not timed | 950.39 ± 0.7% | 361.22 ± 15.8% | not timed | not timed | 1302.69 ± 1.0% | | 1.00 | 1.36 | 3.59 |
| grep/long-words-ascii | 5073 | 525.58 ± 0.3% | not timed | not timed | 469.08 ± 0.1% | 45.86 ± 6.4% | not timed | not timed | 525.78 ± 0.0% | | 1.00 | 1.12 | 11.46 |
| imported/leipzig/twain | 811 | 17399.35 ± 2.5% | not timed | not timed | 17558.54 ± 4.1% | 11330.52 ± 11.6% | not timed | not timed | 17141.27 ± 3.9% | | 1.02 | 0.99 | 1.54 |
| imported/leipzig/twain-insensitive | 965 | 9320.39 ± 4.0% | not timed | not timed | 4180.31 ± 2.0% | 37.77 ± 0.4% | not timed | not timed | 9191.46 ± 6.6% | | 1.01 | 2.23 | 246.78 |
| imported/leipzig/shing | 1540 | 13684.26 ± 12.7% | not timed | not timed | 12983.96 ± 9.3% | 34.00 ± 0.1% | not timed | not timed | 14010.40 ± 8.4% | | 0.98 | 1.05 | 402.43 |
| imported/leipzig/huck-saw | 262 | 8020.60 ± 3.0% | not timed | not timed | 5484.23 ± 1.3% | 31.91 ± 0.3% | not timed | not timed | 8073.95 ± 16.2% | | 0.99 | 1.46 | 251.31 |
| imported/leipzig/word-ending-nn | 262 | 603.36 ± 0.6% | not timed | not timed | 615.81 ± 0.3% | 24.74 ± 0.4% | not timed | not timed | 604.67 ± 0.2% | | 1.00 | 0.98 | 24.39 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9890.86 ± 2.9% | not timed | not timed | 4388.99 ± 1.5% | 11.51 ± 0.1% | not timed | not timed | 10026.17 ± 4.1% | | 0.99 | 2.25 | 859.40 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7664.07 ± 5.0% | not timed | not timed | 5333.05 ± 3.9% | 16.84 ± 0.0% | not timed | not timed | 7679.62 ± 3.2% | | 1.00 | 1.44 | 455.19 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4077.06 ± 1.0% | not timed | not timed | 420.31 ± 0.9% | 11.11 ± 0.1% | not timed | not timed | 4021.01 ± 2.5% | | 1.01 | 9.70 | 366.97 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 6745.41 ± 5.4% | not timed | not timed | 615.16 ± 0.1% | 11.10 ± 0.1% | not timed | not timed | 6661.80 ± 4.2% | | 1.01 | 10.97 | 607.92 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6627.38 ± 5.9% | not timed | not timed | 615.57 ± 0.2% | 9.68 ± 0.0% | not timed | not timed | 6692.44 ± 11.0% | | 0.99 | 10.77 | 684.44 |
| imported/leipzig/tom-river | 2 | 6041.68 ± 3.2% | not timed | not timed | 4892.47 ± 2.3% | 30.86 ± 0.2% | not timed | not timed | 6072.78 ± 5.6% | | 0.99 | 1.23 | 195.77 |
| imported/leipzig/ing | 78424 | 602.22 ± 0.8% | not timed | not timed | 570.27 ± 0.1% | 28.23 ± 4.4% | not timed | not timed | 603.23 ± 0.8% | | 1.00 | 1.06 | 21.33 |
| imported/leipzig/ing-whitespace | 55248 | 1918.68 ± 1.1% | not timed | not timed | 2055.52 ± 0.9% | 20.53 ± 3.1% | not timed | not timed | 1917.10 ± 1.1% | | 1.00 | 0.93 | 93.46 |
| imported/leipzig/awyer-inn | 209 | 6083.88 ± 2.1% | not timed | not timed | 4173.60 ± 2.9% | 22.71 ± 0.1% | not timed | not timed | 6188.71 ± 1.4% | | 0.98 | 1.46 | 267.90 |
| imported/leipzig/quotes-bounded | 8886 | 2348.41 ± 0.3% | not timed | not timed | 2914.61 ± 0.7% | 38.20 ± 0.1% | not timed | not timed | 2347.87 ± 0.5% | | 1.00 | 0.81 | 61.47 |
| imported/leipzig/non-ascii-alternate | 2 | 12438.99 ± 3.5% | not timed | not timed | 5459.46 ± 3.1% | 50.74 ± 0.1% | not timed | not timed | 12580.99 ± 2.0% | | 0.99 | 2.28 | 245.15 |
| imported/leipzig/math-symbols | 69 | 1984.92 ± 0.3% | not timed | not timed | 614.31 ± 0.2% | 36.46 ± 0.2% | not timed | not timed | 1980.36 ± 2.3% | | 1.00 | 3.23 | 54.44 |
| imported/leipzig/bounded-strings-ending-z | 0 | 564.11 ± 0.6% | not timed | not timed | 616.09 ± 0.1% | 22.56 ± 0.2% | not timed | not timed | 562.91 ± 1.1% | | 1.00 | 0.92 | 25.01 |
| imported/lh3lh3-reb/uri | 17549 | 910.92 ± 0.2% | not timed | not timed | 1079.03 ± 0.4% | 27.97 ± 2.5% | not timed | not timed | 911.84 ± 0.3% | | 1.00 | 0.84 | 32.57 |
| imported/lh3lh3-reb/email | 15057 | 1312.74 ± 0.3% | not timed | not timed | 1168.12 ± 0.3% | 30.78 ± 3.4% | not timed | not timed | 1315.61 ± 9.1% | | 1.00 | 1.12 | 42.65 |
| imported/lh3lh3-reb/date | 668 | 1094.56 ± 1.0% | not timed | not timed | 1045.02 ± 4.4% | 50.02 ± 4.9% | not timed | not timed | 1096.12 ± 5.7% | | 1.00 | 1.05 | 21.88 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 655.88 ± 0.1% | not timed | not timed | 422.15 ± 0.2% | 15.79 ± 1.3% | not timed | not timed | 649.27 ± 0.2% | | 1.01 | 1.55 | 41.53 |
| imported/mariomka/email | 92 | 23150.51 ± 2.8% | not timed | not timed | 28887.97 ± 1.4% | 32.80 ± 0.1% | not timed | not timed | 23044.49 ± 2.2% | | 1.00 | 0.80 | 705.73 |
| imported/mariomka/uri | 5301 | 5393.52 ± 0.3% | not timed | not timed | 5838.32 ± 1.4% | 32.75 ± 0.5% | not timed | not timed | 5395.01 ± 1.0% | | 1.00 | 0.92 | 164.67 |
| imported/mariomka/ip | 5 | 2514.93 ± 2.6% | not timed | not timed | 2863.14 ± 0.9% | 21.12 ± 0.4% | not timed | not timed | 2516.35 ± 2.7% | | 1.00 | 0.88 | 119.06 |
| imported/rsc/no-exponential | 0 | 600.67 ± 0.3% | not timed | not timed | 313.64 ± 0.1% | 23.84 ± 0.1% | not timed | not timed | 601.20 ± 0.1% | | 1.00 | 1.92 | 25.20 |
| imported/rsc/literal | 1 | 2119.14 ± 10.9% | not timed | not timed | 1254.80 ± 1.5% | 210.91 ± 15.3% | not timed | not timed | 2376.23 ± 13.2% | | 0.89 | 1.69 | 10.05 |
| imported/rsc/not-literal | 2 | 888.11 ± 0.6% | not timed | not timed | 695.71 ± 0.1% | 46.40 ± 0.9% | not timed | not timed | 886.97 ± 9.4% | | 1.00 | 1.28 | 19.14 |
| imported/rsc/match-class | 1 | 1738.37 ± 3.5% | not timed | not timed | 1479.53 ± 0.1% | 58.57 ± 14.2% | not timed | not timed | 1743.42 ± 0.1% | | 1.00 | 1.17 | 29.68 |
| imported/rsc/match-class-in-range | 1 | 1742.69 ± 0.2% | not timed | not timed | 1863.24 ± 1.0% | 60.31 ± 0.3% | not timed | not timed | 1742.21 ± 0.2% | | 1.00 | 0.94 | 28.90 |
| imported/rsc/match-class-unicode | 1 | 557.69 ± 0.2% | not timed | not timed | 504.04 ± 0.1% | 72.61 ± 7.9% | not timed | not timed | 558.07 ± 2.3% | | 1.00 | 1.11 | 7.68 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1435.03 ± 0.2% | not timed | not timed | 888.70 ± 0.2% | 228.59 ± 0.5% | not timed | not timed | 1438.04 ± 0.2% | | 1.00 | 1.61 | 6.28 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21498.71 ± 0.2% | not timed | not timed | 13101.27 ± 0.1% | 3428.98 ± 0.7% | not timed | not timed | 21530.65 ± 0.1% | | 1.00 | 1.64 | 6.27 |
| imported/rsc/anchored-literal-short-match | 4 | 720.08 ± 1.9% | not timed | not timed | 471.56 ± 0.5% | 82.43 ± 10.9% | not timed | not timed | 719.80 ± 1.3% | | 1.00 | 1.53 | 8.74 |
| imported/rsc/anchored-literal-long-match | 4 | 10793.73 ± 0.8% | not timed | not timed | 7069.73 ± 0.3% | 1217.49 ± 24.4% | not timed | not timed | 10798.39 ± 0.7% | | 1.00 | 1.53 | 8.87 |
| imported/rsc/one-pass-short | 17 | 412.32 ± 2.0% | not timed | not timed | 211.37 ± 0.1% | 29.79 ± 12.8% | not timed | not timed | 419.87 ± 0.2% | | 0.98 | 1.95 | 13.84 |
| imported/rsc/one-pass-short-not | 17 | 279.63 ± 2.5% | not timed | not timed | 215.31 ± 0.2% | 30.25 ± 12.2% | not timed | not timed | 279.49 ± 7.4% | | 1.00 | 1.30 | 9.24 |
| imported/rsc/one-pass-long-prefix | 26 | 383.98 ± 2.6% | not timed | not timed | 269.04 ± 0.2% | 97.32 ± 17.3% | not timed | not timed | 390.50 ± 2.6% | | 0.98 | 1.43 | 3.95 |
| imported/rsc/one-pass-long-prefix-not | 26 | 386.31 ± 2.4% | not timed | not timed | 272.53 ± 0.3% | 65.07 ± 16.1% | not timed | not timed | 390.96 ± 2.4% | | 0.99 | 1.42 | 5.94 |
| imported/rsc/long-needle1 | 31 | 21863.02 ± 0.1% | not timed | not timed | 20119.42 ± 0.2% | 3.76 ± 0.3% | not timed | not timed | 21862.71 ± 0.2% | | 1.00 | 1.09 | 5807.08 |
| imported/rsc/long-needle2 | 31 | 22109.89 ± 0.3% | not timed | not timed | 216.43 ± 0.3% | 3.76 ± 0.2% | not timed | not timed | 22104.71 ± 0.3% | | 1.00 | 102.16 | 5883.86 |
| imported/rsc/easy0-32 | 26 | 1385.81 ± 1.5% | not timed | not timed | 1394.68 ± 0.8% | 148.35 ± 15.2% | not timed | not timed | 1387.38 ± 0.5% | | 1.00 | 0.99 | 9.34 |
| imported/rsc/easy0-1k | 26 | 12824.19 ± 1.6% | not timed | not timed | 11863.66 ± 0.2% | 2292.31 ± 16.5% | not timed | not timed | 12840.49 ± 0.1% | | 1.00 | 1.08 | 5.59 |
| imported/rsc/easy0-32k | 26 | 22743.57 ± 0.2% | not timed | not timed | 20286.41 ± 0.1% | 18822.76 ± 25.4% | not timed | not timed | 22737.05 ± 1.9% | | 1.00 | 1.12 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21244.22 ± 5.9% | not timed | not timed | 19120.37 ± 4.8% | 35627.90 ± 10.6% | not timed | not timed | 20710.26 ± 6.2% | | 1.03 | 1.11 | 0.60 |
| imported/rsc/easy1-32 | 19 | 801.07 ± 8.6% | not timed | not timed | 623.05 ± 0.1% | 137.57 ± 18.4% | not timed | not timed | 803.34 ± 2.3% | | 1.00 | 1.29 | 5.82 |
| imported/rsc/easy1-1k | 19 | 16457.44 ± 2.5% | not timed | not timed | 12556.51 ± 0.3% | 2481.64 ± 15.5% | not timed | not timed | 16460.26 ± 2.0% | | 1.00 | 1.31 | 6.63 |
| imported/rsc/easy1-32k | 19 | 515311.98 ± 2.3% | not timed | not timed | 394654.46 ± 0.2% | 20489.90 ± 20.0% | not timed | not timed | 516361.01 ± 0.1% | | 1.00 | 1.31 | 25.15 |
| imported/rsc/easy1-1mb | 19 | 16552367.21 ± 0.3% | not timed | not timed | 12547795.01 ± 0.1% | 38676.28 ± 6.3% | not timed | not timed | 16553573.32 ± 0.3% | | 1.00 | 1.32 | 427.97 |
| imported/rsc/medium-32 | 27 | 780.15 ± 1.8% | not timed | not timed | 619.56 ± 0.4% | 69.88 ± 13.4% | not timed | not timed | 770.52 ± 0.4% | | 1.01 | 1.26 | 11.16 |
| imported/rsc/medium-1k | 27 | 13921.07 ± 0.4% | not timed | not timed | 11060.74 ± 0.2% | 72.32 ± 0.1% | not timed | not timed | 13736.35 ± 0.8% | | 1.01 | 1.26 | 192.50 |
| imported/rsc/medium-32k | 27 | 433111.79 ± 0.7% | not timed | not timed | 344168.15 ± 0.4% | 48.49 ± 0.2% | not timed | not timed | 429126.59 ± 1.2% | | 1.01 | 1.26 | 8931.81 |
| imported/rsc/medium-1mb | 27 | 13951367.02 ± 0.4% | not timed | not timed | 10899047.84 ± 0.2% | 48.60 ± 0.2% | not timed | not timed | 13738344.27 ± 0.7% | | 1.02 | 1.28 | 287036.24 |
| imported/rsc/hard-32 | 58 | 424.69 ± 3.9% | not timed | not timed | 363.06 ± 0.2% | 49.50 ± 5.2% | not timed | not timed | 421.53 ± 0.1% | | 1.01 | 1.17 | 8.58 |
| imported/rsc/hard-1k | 27 | 13673.91 ± 0.1% | not timed | not timed | 11112.46 ± 0.2% | 40.66 ± 0.1% | not timed | not timed | 13526.10 ± 0.1% | | 1.01 | 1.23 | 336.34 |
| imported/rsc/hard-32k | 27 | 421863.95 ± 0.7% | not timed | not timed | 347030.43 ± 0.1% | 29.39 ± 0.1% | not timed | not timed | 419589.67 ± 0.5% | | 1.01 | 1.22 | 14355.26 |
| imported/rsc/hard-1mb | 51 | 8479820.27 ± 0.2% | not timed | not timed | 7084305.23 ± 0.1% | 29.42 ± 0.1% | not timed | not timed | 8399088.81 ± 0.2% | | 1.01 | 1.20 | 288253.58 |
| imported/rsc/reallyhard0-32 | 58 | 269.25 ± 2.7% | not timed | not timed | 217.88 ± 0.4% | 49.71 ± 8.7% | not timed | not timed | 269.48 ± 0.3% | | 1.00 | 1.24 | 5.42 |
| imported/rsc/reallyhard0-1k | 27 | 591.87 ± 0.4% | not timed | not timed | 582.20 ± 0.3% | 40.83 ± 0.1% | not timed | not timed | 588.64 ± 0.3% | | 1.01 | 1.02 | 14.49 |
| imported/rsc/reallyhard0-32k | 27 | 609.69 ± 0.1% | not timed | not timed | 618.41 ± 0.0% | 29.37 ± 0.1% | not timed | not timed | 605.66 ± 0.2% | | 1.01 | 0.99 | 20.76 |
| imported/rsc/reallyhard0-1mb | 51 | 556.25 ± 0.2% | not timed | not timed | 612.53 ± 0.1% | 29.40 ± 0.1% | not timed | not timed | 560.63 ± 0.4% | | 0.99 | 0.91 | 18.92 |
| imported/rsc/reallyreallyhard0-32 | 47 | 294.78 ± 6.3% | not timed | not timed | 196.29 ± 0.2% | 59.88 ± 7.8% | not timed | not timed | 294.63 ± 2.1% | | 1.00 | 1.50 | 4.92 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6907.74 ± 0.2% | not timed | not timed | 5857.07 ± 0.2% | 34.00 ± 2.6% | not timed | not timed | 6934.30 ± 0.1% | | 1.00 | 1.18 | 203.19 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21777.05 ± 0.1% | not timed | not timed | 19248.94 ± 0.1% | 24.68 ± 1.1% | not timed | not timed | 21797.05 ± 0.1% | | 1.00 | 1.13 | 882.27 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21231.24 ± 2.6% | not timed | not timed | 19542.03 ± 1.9% | 24.87 ± 0.4% | not timed | not timed | 21179.02 ± 2.9% | | 1.00 | 1.09 | 853.68 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 287.22 ± 1.8% | not timed | not timed | 209.10 ± 0.2% | 61.10 ± 17.5% | not timed | not timed | 287.12 ± 1.8% | | 1.00 | 1.37 | 4.70 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5913.84 ± 0.2% | not timed | not timed | 6012.30 ± 0.2% | 34.11 ± 1.0% | not timed | not timed | 5916.94 ± 0.1% | | 1.00 | 0.98 | 173.36 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21052.90 ± 0.2% | not timed | not timed | 19259.21 ± 0.3% | 24.90 ± 0.2% | not timed | not timed | 21073.66 ± 0.2% | | 1.00 | 1.09 | 845.61 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20960.70 ± 4.4% | not timed | not timed | 19257.44 ± 2.7% | 25.07 ± 0.7% | not timed | not timed | 21204.85 ± 3.0% | | 0.99 | 1.09 | 835.98 |
| imported/sherlock/name-sherlock | 776 | 19475.24 ± 0.5% | not timed | not timed | 18249.50 ± 0.5% | 9899.10 ± 22.7% | not timed | not timed | 19456.99 ± 5.3% | | 1.00 | 1.07 | 1.97 |
| imported/sherlock/name-holmes | 2766 | 14366.55 ± 1.7% | not timed | not timed | 15207.72 ± 0.1% | 3081.25 ± 15.5% | not timed | not timed | 14574.00 ± 1.9% | | 0.99 | 0.94 | 4.66 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19423.75 ± 1.9% | not timed | not timed | 18308.22 ± 0.3% | 7933.12 ± 18.6% | not timed | not timed | 19490.11 ± 1.9% | | 1.00 | 1.06 | 2.45 |
| imported/sherlock/name-sherlock-casei | 816 | 15253.77 ± 0.3% | not timed | not timed | 4008.31 ± 0.2% | 32.40 ± 0.8% | not timed | not timed | 15275.68 ± 0.6% | | 1.00 | 3.81 | 470.81 |
| imported/sherlock/name-holmes-casei | 2802 | 9043.25 ± 5.2% | not timed | not timed | 3301.40 ± 2.9% | 37.61 ± 0.8% | not timed | not timed | 9137.41 ± 1.8% | | 0.99 | 2.74 | 240.46 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12167.60 ± 0.6% | not timed | not timed | 3943.10 ± 0.1% | 32.50 ± 0.4% | not timed | not timed | 12194.64 ± 0.2% | | 1.00 | 3.09 | 374.40 |
| imported/sherlock/name-whitespace | 1461 | 15094.05 ± 8.2% | not timed | not timed | 14253.90 ± 0.4% | 7273.82 ± 43.2% | not timed | not timed | 15106.17 ± 1.9% | | 1.00 | 1.06 | 2.08 |
| imported/sherlock/name-alt1 | 1142 | 11551.18 ± 0.9% | not timed | not timed | 16160.84 ± 0.8% | 4116.46 ± 18.1% | not timed | not timed | 11532.86 ± 2.9% | | 1.00 | 0.71 | 2.81 |
| imported/sherlock/name-alt2 | 3542 | 8796.42 ± 0.3% | not timed | not timed | 3805.04 ± 0.2% | 31.29 ± 0.4% | not timed | not timed | 8814.59 ± 0.6% | | 1.00 | 2.31 | 281.12 |
| imported/sherlock/name-alt3 | 4507 | 5485.50 ± 0.5% | not timed | not timed | 3603.84 ± 0.2% | 9.95 ± 0.1% | not timed | not timed | 5485.32 ± 0.5% | | 1.00 | 1.52 | 551.19 |
| imported/sherlock/name-alt3-casei | 4593 | 1520.27 ± 2.0% | not timed | not timed | 285.41 ± 0.1% | 6.47 ± 0.1% | not timed | not timed | 1528.51 ± 1.6% | | 0.99 | 5.33 | 234.83 |
| imported/sherlock/name-alt4 | 3686 | 6365.56 ± 0.2% | not timed | not timed | 3748.23 ± 0.2% | 31.18 ± 0.1% | not timed | not timed | 6368.98 ± 0.3% | | 1.00 | 1.70 | 204.13 |
| imported/sherlock/name-alt4-casei | 4254 | 2785.76 ± 1.9% | not timed | not timed | 2560.99 ± 0.3% | 19.92 ± 0.4% | not timed | not timed | 2793.66 ± 0.9% | | 1.00 | 1.09 | 139.88 |
| imported/sherlock/name-alt5 | 4028 | 6349.33 ± 0.3% | not timed | not timed | 3721.45 ± 0.2% | 21.79 ± 0.0% | not timed | not timed | 6359.65 ± 0.4% | | 1.00 | 1.71 | 291.42 |
| imported/sherlock/name-alt5-casei | 4104 | 3448.87 ± 1.9% | not timed | not timed | 2219.72 ± 0.1% | 14.38 ± 0.1% | not timed | not timed | 3468.04 ± 0.8% | | 0.99 | 1.55 | 239.77 |
| imported/sherlock/no-match-uncommon | 0 | 21492.32 ± 0.2% | not timed | not timed | 19357.34 ± 0.3% | 35016.18 ± 1.1% | not timed | not timed | 21470.10 ± 0.6% | | 1.00 | 1.11 | 0.61 |
| imported/sherlock/no-match-common | 0 | 19429.63 ± 1.3% | not timed | not timed | 19348.71 ± 0.8% | 1287.37 ± 0.8% | not timed | not timed | 19459.64 ± 0.7% | | 1.00 | 1.00 | 15.09 |
| imported/sherlock/no-match-really-common | 0 | 15177.35 ± 0.3% | not timed | not timed | 18517.73 ± 0.7% | 1274.06 ± 0.3% | not timed | not timed | 15168.46 ± 0.2% | | 1.00 | 0.82 | 11.91 |
| imported/sherlock/the-lower | 21654 | 2192.62 ± 0.8% | not timed | not timed | 2291.28 ± 0.7% | 235.59 ± 13.7% | not timed | not timed | 2195.56 ± 7.8% | | 1.00 | 0.96 | 9.31 |
| imported/sherlock/the-upper | 2223 | 11928.95 ± 8.7% | not timed | not timed | 13280.97 ± 0.5% | 2654.89 ± 15.1% | not timed | not timed | 12114.26 ± 2.5% | | 0.98 | 0.90 | 4.49 |
| imported/sherlock/the-casei | 23961 | 1893.69 ± 0.4% | not timed | not timed | 1275.60 ± 0.3% | 34.66 ± 0.2% | not timed | not timed | 1895.28 ± 0.3% | | 1.00 | 1.48 | 54.63 |
| imported/sherlock/everything-greedy | 581881 | 278.92 ± 0.2% | not timed | not timed | 164.65 ± 0.2% | 28.16 ± 34.6% | not timed | not timed | 280.07 ± 1.0% | | 1.00 | 1.69 | 9.91 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.54 ± 0.1% | not timed | not timed | 212.73 ± 1.1% | 32.87 ± 0.2% | not timed | not timed | 491.11 ± 0.1% | | 1.00 | 2.32 | 14.99 |
| imported/sherlock/letters | 447175 | 60.74 ± 11.0% | not timed | not timed | 32.48 ± 0.1% | 5.27 ± 23.8% | not timed | not timed | 61.16 ± 10.7% | | 0.99 | 1.87 | 11.52 |
| imported/sherlock/letters-upper | 14180 | 446.92 ± 4.6% | not timed | not timed | 366.23 ± 0.2% | 29.44 ± 19.9% | not timed | not timed | 450.58 ± 0.3% | | 0.99 | 1.22 | 15.18 |
| imported/sherlock/letters-lower | 432995 | 62.09 ± 0.4% | not timed | not timed | 33.22 ± 0.3% | 5.82 ± 10.0% | not timed | not timed | 62.32 ± 0.6% | | 1.00 | 1.87 | 10.67 |
| imported/sherlock/words | 447639 | 111.30 ± 3.6% | not timed | not timed | 81.83 ± 0.2% | 14.01 ± 1.3% | not timed | not timed | 111.30 ± 0.7% | | 1.00 | 1.36 | 7.95 |
| imported/sherlock/before-holmes | 4073 | 10189.02 ± 0.6% | not timed | not timed | 8335.95 ± 0.4% | 23.95 ± 1.9% | not timed | not timed | 10172.84 ± 0.5% | | 1.00 | 1.22 | 425.35 |
| imported/sherlock/before-after-holmes | 2593 | 9655.51 ± 1.1% | not timed | not timed | 9469.50 ± 0.3% | 23.92 ± 0.6% | not timed | not timed | 9677.33 ± 0.3% | | 1.00 | 1.02 | 403.60 |
| imported/sherlock/holmes-cochar-watson | 150 | 5212.20 ± 0.2% | not timed | not timed | 3429.01 ± 0.2% | 31.01 ± 0.2% | not timed | not timed | 5202.53 ± 0.2% | | 1.00 | 1.52 | 168.06 |
| imported/sherlock/holmes-coword-watson | 14309 | 1256.54 ± 2.8% | not timed | not timed | 1123.58 ± 0.3% | 6.80 ± 0.2% | not timed | not timed | 1261.50 ± 2.8% | | 1.00 | 1.12 | 184.87 |
| imported/sherlock/quotes | 14437 | 1468.57 ± 0.3% | not timed | not timed | 1755.72 ± 1.3% | 34.96 ± 0.3% | not timed | not timed | 1460.73 ± 0.4% | | 1.01 | 0.84 | 42.01 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 16930.66 ± 0.5% | not timed | not timed | 15923.46 ± 0.6% | 36.75 ± 0.2% | not timed | not timed | 16867.01 ± 0.4% | | 1.00 | 1.06 | 460.72 |
| imported/sherlock/word-ending-n | 35297 | 477.78 ± 1.1% | not timed | not timed | 407.70 ± 0.1% | 23.40 ± 24.8% | not timed | not timed | 477.55 ± 0.1% | | 1.00 | 1.17 | 20.42 |
| imported/sherlock/repeated-class-negation | 2130 | 12283.53 ± 0.5% | not timed | not timed | 10864.52 ± 0.7% | 11.57 ± 0.2% | not timed | not timed | 12297.17 ± 0.5% | | 1.00 | 1.13 | 1061.91 |
| imported/sherlock/ing-suffix | 20547 | 562.63 ± 0.4% | not timed | not timed | 515.78 ± 0.1% | 28.80 ± 0.5% | not timed | not timed | 563.08 ± 0.5% | | 1.00 | 1.09 | 19.54 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1657.00 ± 0.6% | not timed | not timed | 2097.33 ± 0.7% | 20.48 ± 0.4% | not timed | not timed | 1659.08 ± 0.1% | | 1.00 | 0.79 | 80.90 |
| opt/accelerate/whole-line | 239963 | 457.08 ± 0.2% | not timed | not timed | 374.15 ± 0.8% | 92.09 ± 17.1% | not timed | not timed | 457.89 ± 0.4% | | 1.00 | 1.22 | 4.96 |
| opt/accelerate/non-dna | 16745 | 420.64 ± 1.1% | not timed | not timed | 396.94 ± 0.2% | 29.51 ± 17.4% | not timed | not timed | 422.70 ± 0.3% | | 1.00 | 1.06 | 14.25 |
| opt/backtrack/words-english | 40536 | 130.28 ± 0.4% | not timed | not timed | 94.14 ± 0.1% | 19.85 ± 10.0% | not timed | not timed | 130.43 ± 2.4% | | 1.00 | 1.38 | 6.56 |
| opt/fixed-length/too-small-ascii | 0 | 1336.81 ± 0.7% | not timed | not timed | 692.85 ± 3.0% | 80.06 ± 0.8% | not timed | not timed | 1344.10 ± 0.4% | | 0.99 | 1.93 | 16.70 |
| opt/fixed-length/too-big-ascii | 0 | 10584.35 ± 0.3% | not timed | not timed | 5740.96 ± 0.2% | 126.28 ± 1.3% | not timed | not timed | 10599.36 ± 0.7% | | 1.00 | 1.84 | 83.82 |
| opt/fixed-length/go33484-1 | 0 | 2041877.12 ± 1.1% | not timed | not timed | 1094055.25 ± 0.2% | 61747.43 ± 0.4% | not timed | not timed | 2023997.41 ± 0.5% | | 1.01 | 1.87 | 33.07 |
| opt/fixed-length/go33484-2 | 0 | 2039156.20 ± 0.2% | not timed | not timed | 1103623.22 ± 0.3% | 32384.20 ± 0.9% | not timed | not timed | 2025271.75 ± 0.5% | | 1.01 | 1.85 | 62.97 |
| opt/fixed-length/go33484-3 | 0 | 203956.23 ± 1.3% | not timed | not timed | 110021.95 ± 0.3% | 766.54 ± 0.2% | not timed | not timed | 202374.03 ± 0.9% | | 1.01 | 1.85 | 266.07 |
| opt/literal-alt/one-pattern | 1 | 559.67 ± 4.1% | not timed | not timed | 541.95 ± 0.3% | 0.40 ± 0.3% | not timed | not timed | 556.90 ± 1.7% | | 1.00 | 1.03 | 1413.51 |
| opt/onepass/fn-predicate | 916 | 375.65 ± 0.9% | not timed | not timed | 329.85 ± 0.4% | 194.09 ± 15.0% | not timed | not timed | 373.95 ± 1.4% | | 1.00 | 1.14 | 1.94 |
| opt/onepass/first-three-words-english | 35128 | 178.38 ± 10.0% | not timed | not timed | 200.61 ± 0.2% | 78.02 ± 19.8% | not timed | not timed | 183.27 ± 2.1% | | 0.97 | 0.89 | 2.29 |
| opt/prefilter/literal-english | 1 | 19901.93 ± 1.6% | not timed | not timed | 19790.09 ± 0.9% | 17417.06 ± 0.4% | not timed | not timed | 19897.97 ± 0.2% | | 1.00 | 1.01 | 1.14 |
| opt/prefilter/literal-casei-english | 1 | 13643.95 ± 0.3% | not timed | not timed | 4313.81 ± 0.1% | 32.69 ± 0.5% | not timed | not timed | 13662.13 ± 0.1% | | 1.00 | 3.16 | 417.43 |
| opt/prefilter/literal-russian | 1 | 20738.23 ± 0.6% | not timed | not timed | 19399.90 ± 1.4% | 3324.34 ± 0.2% | not timed | not timed | 20699.11 ± 1.1% | | 1.00 | 1.07 | 6.24 |
| opt/prefilter/literal-casei-russian | 1 | 8514.07 ± 0.8% | not timed | not timed | 3883.34 ± 0.1% | 31.73 ± 0.8% | not timed | not timed | 8507.68 ± 0.7% | | 1.00 | 2.19 | 268.35 |
| opt/prefilter/rust-functions | 948 | 6602.01 ± 1.3% | not timed | not timed | 8632.80 ± 2.4% | 1858.69 ± 0.5% | not timed | not timed | 6577.32 ± 3.4% | | 1.00 | 0.76 | 3.55 |
| opt/reverse-anchored/word-end | 1 | 29486950.28 ± 0.2% | not timed | not timed | 20181491.07 ± 0.3% | 50.39 ± 0.4% | not timed | not timed | 29514211.38 ± 0.1% | | 1.00 | 1.46 | 585127.67 |
| opt/reverse-inner/holmes | 2593 | 9653.38 ± 0.5% | not timed | not timed | 9444.81 ± 0.4% | 24.16 ± 0.9% | not timed | not timed | 9669.39 ± 0.5% | | 1.00 | 1.02 | 399.49 |
| opt/reverse-inner/email | 47 | 35283.81 ± 2.6% | not timed | not timed | 43861.70 ± 1.8% | 32.30 ± 0.6% | not timed | not timed | 35373.95 ± 2.7% | | 1.00 | 0.80 | 1092.23 |
| opt/reverse-inner/factored-prefix | 3542 | 599.77 ± 0.3% | not timed | not timed | 593.83 ± 0.2% | 12.55 ± 0.2% | not timed | not timed | 600.66 ± 0.1% | | 1.00 | 1.01 | 47.78 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20884.77 ± 0.2% | not timed | not timed | 610.19 ± 0.2% | 75.16 ± 0.1% | not timed | not timed | 20533.59 ± 0.1% | | 1.02 | 34.23 | 277.87 |
| opt/reverse-inner/no-quadratic-forward | 0 | 634.92 ± 5.6% | not timed | not timed | 287.25 ± 0.0% | 24.82 ± 0.1% | not timed | not timed | 661.96 ± 4.8% | | 0.96 | 2.21 | 25.58 |
| opt/reverse-suffix/holmes | 4073 | 10154.27 ± 0.3% | not timed | not timed | 8421.99 ± 0.3% | 24.00 ± 0.9% | not timed | not timed | 10152.00 ± 0.5% | | 1.00 | 1.21 | 423.08 |
| opt/reverse-suffix/no-quadratic | 0 | 20518.43 ± 0.3% | not timed | not timed | 618.40 ± 0.6% | 75.16 ± 0.2% | not timed | not timed | 20779.84 ± 0.2% | | 0.99 | 33.18 | 273.01 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 158.77 ± 10.6% | not timed | not timed | 132.25 ± 0.1% | 13.56 ± 15.3% | not timed | not timed | 158.67 ± 2.9% | | 1.00 | 1.20 | 11.71 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 159.75 ± 3.1% | not timed | not timed | 131.47 ± 0.1% | 13.20 ± 13.5% | not timed | not timed | 160.72 ± 0.7% | | 0.99 | 1.22 | 12.10 |
| reported/i1095-word-repetition/unicode-search | 512 | 205.72 ± 24.6% | not timed | not timed | 0.54 ± 0.4% | 112.64 ± 0.7% | not timed | not timed | 204.99 ± 23.1% | | 1.00 | 378.91 | 1.83 |
| reported/i1095-word-repetition/ascii-search | 256 | 322.49 ± 3.5% | not timed | not timed | 293.28 ± 0.0% | 103.15 ± 7.7% | not timed | not timed | 322.71 ± 0.3% | | 1.00 | 1.10 | 3.13 |
| reported/i13-subset-regex/original-ascii | 4094 | 9709.47 ± 2.1% | not timed | not timed | 4264.72 ± 4.7% | 11.51 ± 0.1% | not timed | not timed | 9759.31 ± 27.8% | | 0.99 | 2.28 | 843.69 |
| reported/i13-subset-regex/original-unicode | 4094 | 9681.92 ± 48.9% | not timed | not timed | 243.41 ± 7.9% | 11.50 ± 0.3% | not timed | not timed | 9578.75 ± 65.5% | | 1.01 | 39.78 | 841.61 |
| reported/i13-subset-regex/big-ascii | 1955 | 9320.77 ± 2.8% | not timed | not timed | 67.51 ± 3.8% | 9.80 ± 0.1% | not timed | not timed | 9318.54 ± 3.3% | | 1.00 | 138.06 | 950.63 |
| reported/i13-subset-regex/big-unicode | 1955 | 9380.52 ± 2.1% | not timed | not timed | 12.24 ± 54.9% | 9.86 ± 0.3% | not timed | not timed | 9506.19 ± 3.0% | | 0.99 | 766.34 | 951.61 |
| reported/i13-subset-regex/huge-ascii | 55 | 8902.87 ± 3.1% | not timed | not timed | 11.00 ± 0.0% | 8.73 ± 0.2% | not timed | not timed | 8969.51 ± 3.7% | | 0.99 | 809.29 | 1019.84 |
| reported/i13-subset-regex/huge-unicode | 55 | 9001.46 ± 3.9% | not timed | not timed | 10.98 ± 0.4% | 8.76 ± 0.1% | not timed | not timed | 9064.98 ± 11.2% | | 0.99 | 819.87 | 1027.77 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.87 ± 0.1% | not timed | not timed | 11.07 ± 0.1% | 8.76 ± 1.1% | not timed | not timed | 5.86 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.84 ± 0.2% | not timed | not timed | 10.98 ± 0.4% | 8.76 ± 0.4% | not timed | not timed | 5.85 ± 0.0% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 487.52 ± 0.5% | not timed | not timed | 103.99 ± 0.1% | 6.65 ± 0.1% | not timed | not timed | 487.49 ± 0.4% | | 1.00 | 4.69 | 73.32 |
| reported/i787-keywords/opt-ascii | 5674 | 488.12 ± 0.2% | not timed | not timed | 272.71 ± 0.2% | 10.34 ± 0.3% | not timed | not timed | 488.41 ± 0.2% | | 1.00 | 1.79 | 47.20 |
| slow/quadratic-regex-1x | 100 | 7.20 ± 0.3% | not timed | not timed | 4.99 ± 0.3% | 0.05 ± 0.1% | not timed | not timed | 7.21 ± 0.3% | | 1.00 | 1.44 | 146.60 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.3% | not timed | not timed | 2.76 ± 0.1% | 0.01 ± 0.2% | not timed | not timed | 3.45 ± 0.3% | | 1.00 | 1.25 | 269.35 |
| slow/quadratic-haystack-1x | 100 | 22.47 ± 7.3% | not timed | not timed | 10.12 ± 0.1% | 1.02 ± 11.1% | not timed | not timed | 22.55 ± 2.5% | | 1.00 | 2.22 | 22.11 |
| slow/quadratic-haystack-2x | 200 | 19.96 ± 1.3% | not timed | not timed | 5.56 ± 0.2% | 0.55 ± 12.4% | not timed | not timed | 19.97 ± 0.8% | | 1.00 | 3.59 | 36.58 |
| unicode/codepoints/any-one | 1112064 | 286.88 ± 0.2% | not timed | not timed | 179.15 ± 0.0% | 17.58 ± 25.4% | not timed | not timed | 287.70 ± 0.3% | | 1.00 | 1.60 | 16.32 |
| unicode/codepoints/any-all | 4382592 | 287.92 ± 0.2% | not timed | not timed | 246.74 ± 0.2% | 117.20 ± 0.1% | not timed | not timed | 288.01 ± 0.2% | | 1.00 | 1.17 | 2.46 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.73 ± 1.1% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.61 ± 0.6% | not timed | not timed | 616.21 ± 0.1% | 135.29 ± 0.1% | not timed | not timed | 603.98 ± 0.5% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.35 ± 0.3% | not timed | not timed | 38.99 ± 0.2% | 3.67 ± 1.3% | not timed | not timed | 45.36 ± 0.2% | | 1.00 | 1.16 | 12.37 |
| unicode/overlapping-words/english | 6156 | 20.08 ± 2.7% | not timed | not timed | 3.40 ± 0.3% | 2.27 ± 0.7% | not timed | not timed | 18.17 ± 0.2% | | 1.10 | 5.91 | 8.86 |
| unicode/overlapping-words/russian | 5710 | 9.83 ± 0.5% | not timed | not timed | 2.85 ± 0.3% | 6.12 ± 1.6% | not timed | not timed | 9.03 ± 19.5% | | 1.09 | 3.45 | 1.61 |
| unicode/word/boundary-any-english | 450561 | 125.99 ± 2.3% | not timed | not timed | 76.72 ± 2.0% | 11.73 ± 9.8% | not timed | not timed | 126.47 ± 1.2% | | 1.00 | 1.64 | 10.74 |
| unicode/word/boundary-long-english | 3466 | 615.14 ± 0.6% | not timed | not timed | 605.35 ± 0.1% | 32.54 ± 0.4% | not timed | not timed | 615.22 ± 0.2% | | 1.00 | 1.02 | 18.90 |
| unicode/word/around-holmes-english | 27 | 18301.11 ± 0.4% | not timed | not timed | 19426.53 ± 0.3% | 22.33 ± 1.0% | not timed | not timed | 18170.52 ± 0.3% | | 1.01 | 0.94 | 819.49 |
| wild/bibleref/long | 874 | 566.90 ± 0.2% | not timed | not timed | 585.19 ± 0.2% | 6.84 ± 0.4% | not timed | not timed | 566.76 ± 0.4% | | 1.00 | 0.97 | 82.94 |
| wild/bibleref/short | 30 | 27.35 ± 5.3% | not timed | not timed | 31.27 ± 0.4% | 13.99 ± 9.4% | not timed | not timed | 28.08 ± 3.8% | | 0.97 | 0.87 | 1.96 |
| wild/bibleref/line | 874 | 394.70 ± 0.3% | not timed | not timed | 217.34 ± 0.2% | 9.23 ± 0.5% | not timed | not timed | 393.30 ± 0.1% | | 1.00 | 1.82 | 42.78 |
| wild/caddy/caddy | 6 | 413.10 ± 2.0% | not timed | not timed | 242.78 ± 0.1% | 68.22 ± 16.5% | not timed | not timed | 414.25 ± 0.3% | | 1.00 | 1.70 | 6.06 |
| wild/dot-star-capture/rust-src-tools | 6 | 1047.36 ± 0.5% | not timed | not timed | 344.50 ± 0.2% | 13.51 ± 0.3% | not timed | not timed | 1050.39 ± 0.6% | | 1.00 | 3.04 | 77.53 |
| wild/ruff/noqa | 84 | 441.18 ± 0.2% | not timed | not timed | 467.44 ± 0.1% | 19.68 ± 2.1% | not timed | not timed | 440.10 ± 0.2% | | 1.00 | 0.94 | 22.42 |
| wild/ruff/unnecessary-coding-comment | 16 | 972.79 ± 0.4% | not timed | not timed | 705.48 ± 0.1% | 135.85 ± 11.3% | not timed | not timed | 972.80 ± 0.4% | | 1.00 | 1.38 | 7.16 |
| wild/ruff/string-quote-prefix | 2972 | 1407.80 ± 0.6% | not timed | not timed | 422.74 ± 0.2% | 314.90 ± 25.1% | not timed | not timed | 1409.33 ± 0.7% | | 1.00 | 3.33 | 4.47 |
| wild/ruff/space-around-operator | 1224378 | 222.37 ± 1.8% | not timed | not timed | 186.56 ± 0.1% | 18.41 ± 2.0% | not timed | not timed | 222.61 ± 1.9% | | 1.00 | 1.19 | 12.08 |
| wild/ruff/shebang | 282 | 1020.31 ± 0.6% | not timed | not timed | 329.39 ± 0.2% | 111.35 ± 11.5% | not timed | not timed | 1020.78 ± 0.5% | | 1.00 | 3.10 | 9.16 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13500.70 ± 0.3% | not timed | not timed | 13777.62 ± 0.7% | 6912.06 ± 1.0% | not timed | not timed | 13493.91 ± 0.3% | | 1.00 | 0.98 | 1.95 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12848.22 ± 0.5% | not timed | not timed | 13400.44 ± 1.2% | 6376.57 ± 0.6% | not timed | not timed | 12835.39 ± 0.6% | | 1.00 | 0.96 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12678.67 ± 0.3% | not timed | not timed | 13618.97 ± 0.8% | 6567.80 ± 1.1% | not timed | not timed | 12673.45 ± 0.4% | | 1.00 | 0.93 | 1.93 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9701.55 ± 0.4% | not timed | not timed | 13552.17 ± 0.7% | 6679.98 ± 1.1% | not timed | not timed | 9713.49 ± 0.7% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 463.93 ± 5.9% | not timed | not timed | 64.64 ± 0.7% | 2.24 ± 0.7% | not timed | not timed | 464.24 ± 0.6% | | 1.00 | 7.18 | 207.29 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 2.8% | not timed | not timed | 0.01 ± 1.1% | 0.01 ± 20.9% | not timed | not timed | 0.03 ± 7.6% | | 0.99 | 3.05 | 3.94 |
| dictionary/compile/english-15 | 1 | 0.34 ± 3.2% | not timed | not timed | 0.07 ± 1.7% | 0.10 ± 7.4% | not timed | not timed | 0.34 ± 31.9% | | 1.00 | 5.11 | 3.50 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.22 ± 5.1% | not timed | not timed | 0.02 ± 1.6% | 35.08 ± 5.6% | not timed | not timed | 0.21 ± 4.7% | | 1.02 | 11.96 | 0.0062 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.25 ± 6.0% | not timed | not timed | 11.55 ± 0.6% | 59.96 ± 19.5% | not timed | not timed | 46.20 ± 2.5% | | 1.00 | 4.01 | 0.77 |
| reported/i787-keywords/compile | 1 | 35.05 ± 16.9% | not timed | not timed | 2.11 ± 0.8% | 16.57 ± 39.8% | not timed | not timed | 35.58 ± 1.4% | | 0.99 | 16.63 | 2.12 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 362.37 ± 5.2% | not timed | not timed | 116.85 ± 0.2% | 581.19 ± 17.8% | not timed | not timed | 368.55 ± 5.6% | | 0.98 | 3.10 | 0.62 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 44.79 ± 1.9% | not timed | not timed | 4.11 ± 0.6% | 43.14 ± 15.9% | not timed | not timed | 45.36 ± 2.9% | | 0.99 | 10.89 | 1.04 |
| unicode/compile/one-letter | 53 | 6.47 ± 14.2% | not timed | not timed | 4.53 ± 0.5% | 64.24 ± 3.4% | not timed | not timed | 6.51 ± 14.6% | | 0.99 | 1.43 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.01 ± 15.5% | not timed | not timed | 0.10 ± 1.4% | 63.94 ± 10.7% | not timed | not timed | 1.02 ± 15.9% | | 0.99 | 10.49 | 0.0159 |
| unicode/compile/fifty-letters-ascii | 1 | 222.75 ± 6.7% | not timed | not timed | 53.00 ± 0.5% | 189.99 ± 26.1% | not timed | not timed | 223.50 ± 1.6% | | 1.00 | 4.20 | 1.17 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 349.44 ± 8.3% | not timed | not timed | 46.47 ± 0.9% | 668.59 ± 26.3% | not timed | not timed | 352.81 ± 2.5% | | 0.99 | 7.52 | 0.52 |
| unicode/compile/match-every-line-ascii | 4 | 613.75 ± 14.3% | not timed | not timed | 145.84 ± 0.7% | 664.61 ± 30.0% | not timed | not timed | 620.18 ± 4.1% | | 0.99 | 4.21 | 0.92 |
| unicode/compile/negated-class-matches-codepoint | 1 | 304.58 ± 2.9% | not timed | not timed | 50.82 ± 0.4% | 1252.02 ± 27.5% | not timed | not timed | 309.47 ± 6.6% | | 0.98 | 5.99 | 0.24 |
| wild/bibleref/compile | 3 | 5.52 ± 22.7% | not timed | not timed | 1.92 ± 0.3% | 30.71 ± 24.8% | not timed | not timed | 5.74 ± 4.6% | | 0.96 | 2.88 | 0.18 |
| wild/url/compile | 1 | 0.47 ± 14.3% | not timed | not timed | 0.14 ± 7.0% | 0.45 ± 12.0% | not timed | not timed | 0.55 ± 16.7% | | 0.86 | 3.32 | 1.04 |

