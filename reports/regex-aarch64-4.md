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
| literal: a word | 217 | 19174.66 ± 3.3% | 10756.92 ± 0.6% | 28.94 ± 0.6% | 18072.17 ± 2.3% | 8994.09 ± 8.3% | 17.27 ± 0.5% | 86.75 ± 0.4% | 19148.35 ± 1.3% | 1.78 | 1.00 | 1.06 | 2.13 |
| literal: a word that is not there | 0 | 21795.03 ± 3.1% | 9881.46 ± 1.0% | 28.93 ± 0.4% | 19535.27 ± 1.7% | 29001.78 ± 1.3% | 17.13 ± 0.3% | 83.22 ± 0.2% | 21517.40 ± 2.7% | 2.21 | 1.01 | 1.12 | 0.75 |
| literal: one of four words | 661 | 6380.27 ± 0.3% | 1777.17 ± 0.6% | 15.52 ± 0.5% | 3947.58 ± 0.3% | 21.84 ± 0.0% | 5.41 ± 0.4% | 6.74 ± 0.1% | 6388.16 ± 0.4% | 3.59 | 1.00 | 1.62 | 292.20 |
| literal: a word in any case | 217 | 14176.49 ± 0.2% | 1910.95 ± 0.8% | 21.78 ± 0.2% | 3961.03 ± 0.2% | 38.02 ± 0.3% | refused | differs | 14230.47 ± 0.7% | 7.42 | 1.00 | 3.58 | 372.92 |
| literal: an href attribute | 33 | 15605.46 ± 0.6% | 617.22 ± 0.1% | 26.90 ± 0.7% | 16885.26 ± 2.6% | 2257.06 ± 5.5% | 12.97 ± 5.2% | 76.06 ± 0.3% | 15681.18 ± 1.1% | 25.28 | 1.00 | 0.92 | 6.91 |
| literal: a word, second text | 123 | 19694.49 ± 2.5% | 4569.63 ± 0.2% | 28.44 ± 0.2% | 18131.74 ± 2.3% | 7707.76 ± 4.2% | 20.11 ± 0.4% | 71.21 ± 0.4% | 19592.01 ± 1.5% | 4.31 | 1.01 | 1.09 | 2.56 |
| class: two capitalized words | 1331 | 1152.77 ± 0.6% | 608.48 ± 0.2% | 26.93 ± 0.3% | 585.94 ± 0.1% | 40.57 ± 17.4% | 14.70 ± 0.4% | 69.17 ± 0.2% | 1154.59 ± 0.5% | 1.89 | 1.00 | 1.97 | 28.41 |
| class: a word that ends in ing | 3399 | 580.80 ± 0.1% | 580.64 ± 0.2% | 18.64 ± 0.1% | 548.07 ± 0.1% | 29.57 ± 8.5% | 8.18 ± 0.2% | 18.46 ± 0.4% | 581.40 ± 0.1% | 1.00 | 1.00 | 1.06 | 19.64 |
| class: a word in capitals | 2332 | 1533.28 ± 0.4% | 611.25 ± 0.3% | 28.40 ± 0.5% | 572.60 ± 0.0% | 43.53 ± 16.6% | 17.15 ± 0.2% | 84.15 ± 0.4% | 1537.18 ± 0.3% | 2.51 | 1.00 | 2.68 | 35.22 |
| class: a number | 8288 | 2613.26 ± 0.2% | 840.02 ± 0.1% | 28.16 ± 0.2% | 1723.71 ± 0.2% | 41.35 ± 14.6% | 0.53 ± 0.8% | 57.74 ± 0.1% | 2620.39 ± 0.3% | 3.11 | 1.00 | 1.52 | 63.19 |
| class: two capitalized words, second text | 5359 | 525.56 ± 0.1% | 531.53 ± 0.3% | 24.44 ± 0.2% | 485.24 ± 0.3% | 34.10 ± 14.3% | 17.05 ± 0.3% | 64.27 ± 0.3% | 524.08 ± 0.2% | 0.99 | 1.00 | 1.08 | 15.41 |
| other: a word between two words | 6104 | 776.96 ± 0.1% | 602.29 ± 0.2% | 24.44 ± 0.3% | 733.32 ± 0.1% | 109.27 ± 13.3% | 11.14 ± 0.3% | 70.24 ± 0.1% | 780.36 ± 0.1% | 1.29 | 1.00 | 1.06 | 7.11 |
| other: a number before a unit, second text | 1481 | 6162.88 ± 0.6% | 1141.88 ± 0.2% | 27.29 ± 0.4% | 5653.93 ± 0.8% | 40.77 ± 15.6% | 18.07 ± 0.1% | 67.52 ± 0.2% | 6162.17 ± 0.3% | 5.40 | 1.00 | 1.09 | 151.17 |
| other: a heading's start tag | 110 | 13963.83 ± 2.2% | 749.13 ± 0.1% | 27.99 ± 0.4% | 1712.95 ± 0.3% | 1584.94 ± 5.9% | 16.05 ± 13.2% | 90.06 ± 0.5% | 14032.85 ± 1.5% | 18.64 | 1.00 | 8.15 | 8.81 |
| other: a whole word | 217 | 15996.65 ± 0.7% | 608.66 ± 0.1% | 29.26 ± 0.5% | 14606.85 ± 0.6% | 49.46 ± 0.4% | 13.28 ± 0.2% | 56.61 ± 0.6% | 16079.16 ± 1.1% | 26.28 | 0.99 | 1.10 | 323.40 |
| other: a line's first word, second text | 3716 | 2568.50 ± 0.2% | 597.83 ± 0.3% | 30.84 ± 0.6% | 1725.77 ± 0.6% | 62.22 ± 6.9% | refused | refused | 2574.54 ± 1.0% | 4.30 | 1.00 | 1.49 | 41.28 |
| other: fourteen octets before an x | 87 | 21683.95 ± 3.4% | 235.29 ± 0.5% | 7.55 ± 0.1% | 4054.57 ± 1.4% | 10.64 ± 0.4% | differs | 17.85 ± 0.4% | 21629.33 ± 8.6% | 92.16 | 1.00 | 5.35 | 2037.40 |
| other: a Greek word | 21815 | 529.33 ± 0.2% | 420.70 ± 0.2% | 38.79 ± 0.2% | 289.77 ± 0.4% | 44.52 ± 8.5% | differs | refused | 531.63 ± 0.9% | 1.26 | 1.00 | 1.83 | 11.89 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.76 ± 0.2% | 29.73 ± 0.3% | 1.01 ± 0.2% | 19.83 ± 0.3% | 2.77 ± 0.5% | differs | 4.04 ± 0.2% | 29.54 ± 0.2% | 1.00 | 1.01 | 1.50 | 10.76 |
| a UUID | 32895 | 24.31 ± 0.2% | 24.22 ± 0.2% | 0.84 ± 0.3% | 15.32 ± 1.1% | 3.09 ± 0.6% | 0.73 ± 0.4% | 3.64 ± 0.3% | 24.23 ± 0.2% | 1.00 | 1.00 | 1.59 | 7.86 |
| an IPv4 address | 33176 | 38.35 ± 0.2% | 39.20 ± 0.1% | 2.30 ± 0.4% | 29.35 ± 0.2% | 6.66 ± 0.1% | differs | 4.15 ± 0.3% | 39.20 ± 0.2% | 0.98 | 0.98 | 1.31 | 5.76 |
| a date and time | 32954 | 34.30 ± 0.1% | 34.06 ± 0.3% | 1.60 ± 0.4% | 21.59 ± 0.2% | 7.05 ± 0.1% | 1.25 ± 0.3% | 7.17 ± 0.2% | 34.07 ± 0.3% | 1.01 | 1.01 | 1.59 | 4.87 |
| a field path | 32606 | 32.95 ± 0.3% | 32.98 ± 0.3% | 1.15 ± 0.2% | 23.35 ± 0.5% | 3.49 ± 1.0% | differs | 2.96 ± 0.2% | 32.89 ± 0.2% | 1.00 | 1.00 | 1.41 | 9.44 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.04 ± 0.2% | 11.00 ± 0.4% | 11.02 ± 0.5% | 11.58 ± 0.1% | 4.90 ± 2.6% | 0.93 ± 0.8% | none | 10.98 ± 0.4% | 1.00 | 1.01 | 0.95 | 2.25 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 227.76 ± 0.2% | 227.68 ± 0.1% | 270.26 ± 0.3% | 87.27 ± 0.2% | 219.32 ± 2.2% | 481.50 ± 3.5% | 3823.50 ± 1.8% | 227.70 ± 0.3% | 1.00 | 1.00 | 2.61 | 1.04 |
| a UUID | 62 | 157.60 ± 0.1% | 157.50 ± 0.2% | 176.64 ± 0.2% | 45.84 ± 0.3% | 98.88 ± 1.7% | 190.80 ± 2.6% | 4358.39 ± 0.3% | 157.77 ± 0.3% | 1.00 | 1.00 | 3.44 | 1.59 |
| an IPv4 address | 29 | 410.88 ± 0.5% | 411.46 ± 0.3% | 571.83 ± 0.3% | 78.09 ± 0.6% | 130.65 ± 1.2% | 303.41 ± 0.6% | 7660.54 ± 0.4% | 410.41 ± 0.2% | 1.00 | 1.00 | 5.26 | 3.14 |
| a date and time | 56 | 281.05 ± 0.2% | 280.91 ± 0.3% | 346.62 ± 0.3% | 73.44 ± 0.6% | 135.04 ± 2.4% | 325.76 ± 1.7% | 4912.70 ± 0.6% | 280.86 ± 0.4% | 1.00 | 1.00 | 3.83 | 2.08 |
| a field path | 39 | 232.06 ± 0.2% | 232.05 ± 0.2% | 276.13 ± 0.6% | 81.30 ± 0.4% | 203.88 ± 2.8% | 500.89 ± 0.2% | 4890.57 ± 0.7% | 232.17 ± 1.7% | 1.00 | 1.00 | 2.85 | 1.14 |
| literal: a word | 7 | 562.99 ± 0.7% | 603.86 ± 1.1% | 1032.95 ± 0.7% | 523.07 ± 1.2% | 623.76 ± 5.6% | 960.10 ± 0.7% | 30950.87 ± 0.1% | 564.63 ± 0.5% | 0.93 | 1.00 | 1.08 | 0.90 |
| literal: a word that is not there | 8 | 535.89 ± 0.5% | 576.09 ± 0.3% | 964.28 ± 0.6% | 469.93 ± 1.1% | 604.94 ± 3.3% | 907.07 ± 0.5% | 29410.78 ± 0.1% | 537.00 ± 0.7% | 0.93 | 1.00 | 1.14 | 0.89 |
| literal: one of four words | 26 | 232.21 ± 0.4% | 351.49 ± 0.5% | 463.82 ± 0.9% | 50.46 ± 0.2% | 236.48 ± 5.1% | 377.94 ± 3.6% | 15998.10 ± 0.1% | 232.40 ± 0.5% | 0.66 | 1.00 | 4.60 | 0.98 |
| literal: a word in any case | 11 | 428.11 ± 0.6% | 455.50 ± 0.6% | 660.91 ± 0.2% | 15.77 ± 0.3% | 646.60 ± 1.2% | refused | 23539.54 ± 0.5% | 428.27 ± 0.4% | 0.94 | 1.00 | 27.15 | 0.66 |
| literal: an href attribute | 12 | 299.82 ± 0.6% | 308.11 ± 0.5% | 391.52 ± 0.4% | 45.60 ± 0.6% | 497.04 ± 2.3% | 766.28 ± 0.5% | 21984.45 ± 0.3% | 300.04 ± 0.3% | 0.97 | 1.00 | 6.57 | 0.60 |
| literal: a word, second text | 10 | 491.36 ± 0.6% | 533.74 ± 0.5% | 849.40 ± 0.6% | 410.09 ± 3.0% | 540.84 ± 2.0% | 792.90 ± 0.6% | 27540.78 ± 0.3% | 491.12 ± 0.7% | 0.92 | 1.00 | 1.20 | 0.91 |
| class: two capitalized words | 23 | 431.57 ± 0.4% | 456.92 ± 0.3% | 661.77 ± 0.6% | 100.50 ± 1.0% | 497.62 ± 0.9% | 746.85 ± 1.7% | 6506.37 ± 0.6% | 431.82 ± 0.3% | 0.94 | 1.00 | 4.29 | 0.87 |
| class: a word that ends in ing | 9 | 532.87 ± 0.3% | 589.75 ± 0.1% | 1007.46 ± 0.3% | 133.65 ± 0.9% | 755.92 ± 2.6% | 1113.43 ± 0.8% | 16138.20 ± 0.3% | 533.18 ± 0.3% | 0.90 | 1.00 | 3.99 | 0.70 |
| class: a word in capitals | 16 | 505.43 ± 0.3% | 540.97 ± 0.1% | 868.44 ± 0.1% | 136.22 ± 1.1% | 746.19 ± 1.5% | 1012.52 ± 1.0% | 8573.93 ± 0.4% | 505.09 ± 0.2% | 0.93 | 1.00 | 3.71 | 0.68 |
| class: a number | 6 | 637.59 ± 0.2% | 694.25 ± 0.5% | 1318.96 ± 0.1% | 42.15 ± 1.2% | 1398.63 ± 1.7% | 1885.62 ± 0.9% | 23111.84 ± 0.0% | 637.12 ± 0.3% | 0.92 | 1.00 | 15.13 | 0.46 |
| class: two capitalized words, second text | 23 | 431.22 ± 0.4% | 456.51 ± 0.2% | 663.07 ± 0.5% | 101.22 ± 2.3% | 501.80 ± 1.6% | 734.35 ± 0.4% | 6509.58 ± 0.4% | 430.79 ± 0.4% | 0.94 | 1.00 | 4.26 | 0.86 |
| other: a word between two words | 13 | 486.75 ± 0.4% | 503.46 ± 0.2% | 768.95 ± 0.1% | 136.43 ± 0.6% | 505.19 ± 1.7% | 807.09 ± 0.5% | 14911.40 ± 0.3% | 487.45 ± 0.2% | 0.97 | 1.00 | 3.57 | 0.96 |
| other: a number before a unit, second text | 15 | 397.25 ± 0.3% | 433.68 ± 0.5% | 623.58 ± 0.2% | 39.52 ± 0.8% | 632.92 ± 3.1% | 875.37 ± 1.5% | 15395.08 ± 0.1% | 397.32 ± 0.2% | 0.92 | 1.00 | 10.05 | 0.63 |
| other: a heading's start tag | 13 | 317.22 ± 0.7% | 322.80 ± 0.5% | 414.38 ± 0.2% | 43.47 ± 0.2% | 628.64 ± 1.1% | 853.22 ± 0.4% | 18452.83 ± 0.2% | 317.96 ± 0.6% | 0.98 | 1.00 | 7.30 | 0.50 |
| other: a whole word | 11 | 511.50 ± 0.2% | 542.55 ± 0.3% | 864.61 ± 0.2% | 121.63 ± 0.2% | 569.20 ± 3.3% | 823.95 ± 0.5% | 27349.92 ± 0.3% | 512.33 ± 0.3% | 0.94 | 1.00 | 4.21 | 0.90 |
| other: a line's first word, second text | 17 | 500.14 ± 0.8% | 530.24 ± 0.4% | 841.83 ± 0.1% | 128.98 ± 0.3% | 703.43 ± 0.8% | refused | refused | 500.21 ± 0.5% | 0.94 | 1.00 | 3.88 | 0.71 |
| other: fourteen octets before an x | 16 | 102.00 ± 0.2% | 145.74 ± 0.2% | 164.81 ± 0.7% | 15.04 ± 0.1% | 450.03 ± 3.8% | 419.74 ± 0.5% | 12936.20 ± 0.2% | 102.04 ± 0.3% | 0.70 | 1.00 | 6.78 | 0.23 |
| other: a Greek word | 8 | 454.61 ± 0.3% | 591.64 ± 0.3% | 1032.64 ± 0.1% | 59.25 ± 0.3% | 1378.15 ± 2.1% | 1737.42 ± 0.4% | refused | 454.10 ± 0.2% | 0.77 | 1.00 | 7.67 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17015.00 ± 1.9% | not timed | not timed | 16117.86 ± 2.2% | 2109.41 ± 14.7% | not timed | not timed | 17099.01 ± 1.7% | | 1.00 | 1.06 | 8.07 |
| 01-literal/sherlock-casei-en | 522 | 11883.95 ± 1.8% | not timed | not timed | 3591.98 ± 0.1% | 32.58 ± 0.2% | not timed | not timed | 11889.25 ± 1.0% | | 1.00 | 3.31 | 364.77 |
| 01-literal/sherlock-ru | 724 | 17981.01 ± 0.3% | not timed | not timed | 17217.44 ± 2.0% | 1437.93 ± 13.1% | not timed | not timed | 17989.38 ± 0.2% | | 1.00 | 1.04 | 12.50 |
| 01-literal/sherlock-casei-ru | 746 | 6152.65 ± 0.9% | not timed | not timed | 3333.13 ± 0.1% | 31.65 ± 3.7% | not timed | not timed | 6159.94 ± 0.2% | | 1.00 | 1.85 | 194.38 |
| 01-literal/sherlock-zh | 30 | 18459.83 ± 0.4% | not timed | not timed | 18532.88 ± 2.3% | 2534.52 ± 17.1% | not timed | not timed | 18430.91 ± 1.0% | | 1.00 | 1.00 | 7.28 |
| 02-literal-alternate/sherlock-en | 714 | 6097.38 ± 0.5% | not timed | not timed | 3934.40 ± 2.1% | 16.57 ± 7.2% | not timed | not timed | 6110.95 ± 1.2% | | 1.00 | 1.55 | 367.92 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1966.51 ± 1.9% | not timed | not timed | 696.16 ± 0.2% | 11.13 ± 2.7% | not timed | not timed | 1971.57 ± 1.0% | | 1.00 | 2.82 | 176.72 |
| 02-literal-alternate/sherlock-ru | 899 | 5526.37 ± 0.7% | not timed | not timed | 3250.96 ± 0.1% | 22.59 ± 0.0% | not timed | not timed | 5538.18 ± 0.3% | | 1.00 | 1.70 | 244.64 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2047.80 ± 0.4% | not timed | not timed | 1228.75 ± 0.2% | 9.14 ± 0.2% | not timed | not timed | 2046.52 ± 0.5% | | 1.00 | 1.67 | 223.93 |
| 02-literal-alternate/sherlock-zh | 207 | 7323.07 ± 0.6% | not timed | not timed | 4170.50 ± 0.2% | 31.43 ± 0.0% | not timed | not timed | 7301.02 ± 0.4% | | 1.00 | 1.76 | 233.02 |
| 03-date/ascii | 111817 | 132.52 ± 0.5% | not timed | not timed | 96.62 ± 0.1% | 0.20 ± 4.0% | not timed | not timed | 132.36 ± 0.7% | | 1.00 | 1.37 | 654.90 |
| 04-ruff-noqa/real | 84 | 441.32 ± 0.2% | not timed | not timed | 462.88 ± 0.2% | 19.70 ± 1.4% | not timed | not timed | 441.66 ± 0.2% | | 1.00 | 0.95 | 22.40 |
| 04-ruff-noqa/tweaked | 44 | 833.16 ± 0.2% | not timed | not timed | 451.46 ± 0.1% | 362.20 ± 1.5% | not timed | not timed | 831.77 ± 0.2% | | 1.00 | 1.85 | 2.30 |
| 05-lexer-veryl/single | 124800 | 5.20 ± 3.9% | not timed | not timed | 5.18 ± 0.2% | 0.20 ± 2.6% | not timed | not timed | 5.31 ± 1.7% | | 0.98 | 1.00 | 25.69 |
| 06-cloud-flare-redos/original | 107 | 445.55 ± 0.1% | not timed | not timed | 214.09 ± 0.3% | 25.01 ± 0.4% | not timed | not timed | 445.91 ± 0.3% | | 1.00 | 2.08 | 17.82 |
| 06-cloud-flare-redos/simplified-short | 102 | 447.49 ± 0.2% | not timed | not timed | 226.41 ± 0.0% | 26.79 ± 0.5% | not timed | not timed | 446.15 ± 0.1% | | 1.00 | 1.98 | 16.71 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.33 ± 0.4% | not timed | not timed | 256.01 ± 0.1% | 28.80 ± 0.1% | not timed | not timed | 628.05 ± 0.3% | | 1.00 | 2.45 | 21.78 |
| 07-unicode-character-data/parse-line | 558784 | 235.29 ± 1.8% | not timed | not timed | 178.54 ± 0.4% | 42.43 ± 5.8% | not timed | not timed | 235.43 ± 2.6% | | 1.00 | 1.32 | 5.55 |
| 08-words/all-english | 56691 | 125.65 ± 0.8% | not timed | not timed | 82.81 ± 0.2% | 13.04 ± 7.4% | not timed | not timed | 125.69 ± 0.9% | | 1.00 | 1.52 | 9.63 |
| 08-words/long-english | 839 | 622.23 ± 0.3% | not timed | not timed | 597.13 ± 0.2% | 32.51 ± 4.5% | not timed | not timed | 624.38 ± 0.5% | | 1.00 | 1.04 | 19.14 |
| 09-aws-keys/full | 0 | 988.96 ± 0.2% | not timed | not timed | 492.23 ± 0.1% | 64.56 ± 3.5% | not timed | not timed | 988.95 ± 0.1% | | 1.00 | 2.01 | 15.32 |
| 09-aws-keys/quick | 0 | 962.62 ± 0.2% | not timed | not timed | 991.83 ± 0.5% | 417.89 ± 1.3% | not timed | not timed | 964.76 ± 0.2% | | 1.00 | 0.97 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 578.05 ± 1.0% | not timed | not timed | 518.27 ± 0.4% | 19.42 ± 0.8% | not timed | not timed | 577.96 ± 2.5% | | 1.00 | 1.12 | 29.77 |
| 10-bounded-repeat/letters-ru | 3475 | 502.30 ± 1.6% | not timed | not timed | 479.11 ± 1.7% | 21.95 ± 9.7% | not timed | not timed | 503.72 ± 1.0% | | 1.00 | 1.05 | 22.89 |
| 10-bounded-repeat/context | 53 | 106.86 ± 1.6% | not timed | not timed | 66.19 ± 0.5% | 19.79 ± 0.2% | not timed | not timed | 107.48 ± 1.9% | | 0.99 | 1.61 | 5.40 |
| 10-bounded-repeat/capitals | 11 | 634.31 ± 8.2% | not timed | not timed | 618.57 ± 0.1% | 36.51 ± 0.1% | not timed | not timed | 635.68 ± 8.1% | | 1.00 | 1.03 | 17.37 |
| 11-unstructured-to-json/extract | 600 | 89.72 ± 0.7% | not timed | not timed | 76.78 ± 0.2% | 48.97 ± 2.0% | not timed | not timed | 89.72 ± 0.4% | | 1.00 | 1.17 | 1.83 |
| 12-dictionary/single | 1 | 561.32 ± 1.9% | not timed | not timed | 561.52 ± 0.2% | 0.40 ± 0.1% | not timed | not timed | 561.88 ± 1.4% | | 1.00 | 1.00 | 1403.96 |
| 14-quadratic/1x | 100 | 22.34 ± 0.8% | not timed | not timed | 10.08 ± 0.4% | 0.98 ± 3.1% | not timed | not timed | 22.45 ± 2.1% | | 1.00 | 2.22 | 22.74 |
| 14-quadratic/2x | 200 | 20.04 ± 0.6% | not timed | not timed | 5.56 ± 0.1% | 0.53 ± 0.8% | not timed | not timed | 19.98 ± 1.1% | | 1.00 | 3.60 | 37.71 |
| 14-quadratic/10x | 1000 | 12.41 ± 0.7% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.5% | not timed | not timed | 12.41 ± 1.1% | | 1.00 | 10.23 | 107.22 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.09 ± 1.1% | not timed | not timed | 0.34 ± 1.0% | 0.53 ± 5.9% | not timed | not timed | 1.09 ± 0.8% | | 1.00 | 3.18 | 2.03 |
| 04-ruff-noqa/compile-real | 1 | 104.80 ± 1.2% | not timed | not timed | 13.82 ± 0.4% | 138.47 ± 4.6% | not timed | not timed | 105.07 ± 0.4% | | 1.00 | 7.59 | 0.76 |
| 05-lexer-veryl/compile-single | 1 | 14.22 ± 1.5% | not timed | not timed | 2.52 ± 0.8% | 6.43 ± 3.2% | not timed | not timed | 14.37 ± 1.9% | | 0.99 | 5.65 | 2.21 |
| 07-unicode-character-data/compile | 1 | 116.10 ± 1.7% | not timed | not timed | 25.74 ± 0.5% | 36.12 ± 4.4% | not timed | not timed | 116.37 ± 1.1% | | 1.00 | 4.51 | 3.21 |
| 09-aws-keys/compile-full | 1 | 53.66 ± 0.5% | not timed | not timed | 8.20 ± 0.3% | 23.17 ± 2.0% | not timed | not timed | 53.59 ± 0.5% | | 1.00 | 6.54 | 2.32 |
| 09-aws-keys/compile-quick | 1 | 185.59 ± 0.6% | not timed | not timed | 47.49 ± 1.0% | 132.91 ± 3.8% | not timed | not timed | 186.48 ± 1.2% | | 1.00 | 3.91 | 1.40 |
| 10-bounded-repeat/compile-context | 1 | 62.73 ± 1.0% | not timed | not timed | 11.18 ± 0.3% | 15.98 ± 6.0% | not timed | not timed | 63.02 ± 2.3% | | 1.00 | 5.61 | 3.93 |
| 10-bounded-repeat/compile-capitals | 1 | 77.55 ± 0.5% | not timed | not timed | 8.09 ± 0.2% | 23.77 ± 1.6% | not timed | not timed | 78.02 ± 0.9% | | 0.99 | 9.59 | 3.26 |
| 11-unstructured-to-json/compile | 1 | 179.00 ± 1.5% | not timed | not timed | 41.19 ± 0.5% | 68.34 ± 3.1% | not timed | not timed | 179.56 ± 0.6% | | 1.00 | 4.35 | 2.62 |
| 12-dictionary/compile-single | 1 | 0.34 ± 0.7% | not timed | not timed | 0.07 ± 0.7% | 0.09 ± 7.8% | not timed | not timed | 0.34 ± 1.4% | | 1.00 | 4.94 | 3.68 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.59 ± 0.6% | not timed | not timed | 6.58 ± 0.1% | 0.54 ± 1.1% | not timed | not timed | 7.70 ± 0.4% | | 0.99 | 1.15 | 13.97 |
| dictionary/search/english-10 | 690 | 430.48 ± 6.6% | not timed | not timed | 166.88 ± 0.8% | 0.00 ± 1.4% | not timed | not timed | 431.20 ± 6.5% | | 1.00 | 2.58 | 165237.59 |
| dictionary/search/english-15 | 15 | 565.25 ± 1.4% | not timed | not timed | 559.96 ± 0.2% | 0.37 ± 0.3% | not timed | not timed | 565.89 ± 1.5% | | 1.00 | 1.01 | 1541.18 |
| folly/awyer-inn-busted | 1 | 21541.25 ± 0.2% | not timed | not timed | 143.33 ± 0.1% | 44.01 ± 0.2% | not timed | not timed | 21542.06 ± 0.1% | | 1.00 | 150.29 | 489.42 |
| folly/literal-never-match-rare | 0 | 20745.53 ± 2.5% | not timed | not timed | 19517.34 ± 2.2% | 39708.85 ± 3.1% | not timed | not timed | 20840.83 ± 1.1% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12836.41 ± 3.9% | not timed | not timed | 19820.92 ± 1.1% | 2201.05 ± 0.3% | not timed | not timed | 12878.17 ± 3.3% | | 1.00 | 0.65 | 5.83 |
| folly/literal-never-match-tricksy | 1 | 8894.29 ± 0.1% | not timed | not timed | 4452.53 ± 0.2% | 3050.35 ± 0.5% | not timed | not timed | 8898.51 ± 0.0% | | 1.00 | 2.00 | 2.92 |
| grep/every-line | 239963 | 1300.23 ± 0.6% | not timed | not timed | 958.39 ± 1.0% | 385.81 ± 17.7% | not timed | not timed | 1306.55 ± 0.7% | | 1.00 | 1.36 | 3.37 |
| grep/long-words-ascii | 5073 | 526.02 ± 0.3% | not timed | not timed | 469.90 ± 0.3% | 44.69 ± 8.1% | not timed | not timed | 525.82 ± 0.4% | | 1.00 | 1.12 | 11.77 |
| imported/leipzig/twain | 811 | 18701.84 ± 2.8% | not timed | not timed | 19502.88 ± 1.4% | 11618.70 ± 9.3% | not timed | not timed | 18830.76 ± 1.5% | | 0.99 | 0.96 | 1.61 |
| imported/leipzig/twain-insensitive | 965 | 9587.48 ± 1.1% | not timed | not timed | 4219.48 ± 1.9% | 37.70 ± 0.2% | not timed | not timed | 9658.21 ± 2.7% | | 0.99 | 2.27 | 254.31 |
| imported/leipzig/shing | 1540 | 14322.65 ± 12.4% | not timed | not timed | 13453.33 ± 6.4% | 33.77 ± 0.1% | not timed | not timed | 14679.30 ± 2.3% | | 0.98 | 1.06 | 424.15 |
| imported/leipzig/huck-saw | 262 | 8206.76 ± 2.3% | not timed | not timed | 5559.30 ± 0.9% | 31.51 ± 0.2% | not timed | not timed | 8307.22 ± 2.6% | | 0.99 | 1.48 | 260.44 |
| imported/leipzig/word-ending-nn | 262 | 603.43 ± 0.3% | not timed | not timed | 616.50 ± 0.2% | 24.68 ± 0.3% | not timed | not timed | 604.92 ± 0.5% | | 1.00 | 0.98 | 24.45 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9936.45 ± 3.1% | not timed | not timed | 4373.01 ± 5.1% | 11.35 ± 0.1% | not timed | not timed | 10101.75 ± 2.4% | | 0.98 | 2.27 | 875.84 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7738.73 ± 3.3% | not timed | not timed | 5466.69 ± 0.9% | 16.44 ± 0.1% | not timed | not timed | 7827.76 ± 3.3% | | 0.99 | 1.42 | 470.59 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4110.47 ± 2.0% | not timed | not timed | 420.24 ± 1.0% | 10.71 ± 0.0% | not timed | not timed | 4059.94 ± 3.7% | | 1.01 | 9.78 | 383.75 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7083.87 ± 5.2% | not timed | not timed | 614.63 ± 0.1% | 10.90 ± 0.1% | not timed | not timed | 7093.70 ± 2.3% | | 1.00 | 11.53 | 649.72 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6957.96 ± 4.9% | not timed | not timed | 615.43 ± 0.1% | 9.61 ± 0.1% | not timed | not timed | 6997.76 ± 1.3% | | 0.99 | 11.31 | 724.39 |
| imported/leipzig/tom-river | 2 | 6407.31 ± 1.4% | not timed | not timed | 5107.58 ± 0.7% | 30.74 ± 0.1% | not timed | not timed | 6494.18 ± 1.6% | | 0.99 | 1.25 | 208.42 |
| imported/leipzig/ing | 78424 | 602.83 ± 0.7% | not timed | not timed | 571.11 ± 0.2% | 28.09 ± 3.5% | not timed | not timed | 603.16 ± 0.7% | | 1.00 | 1.06 | 21.46 |
| imported/leipzig/ing-whitespace | 55248 | 1924.04 ± 1.6% | not timed | not timed | 2075.32 ± 0.8% | 20.40 ± 2.7% | not timed | not timed | 1917.37 ± 1.0% | | 1.00 | 0.93 | 94.31 |
| imported/leipzig/awyer-inn | 209 | 6269.87 ± 1.3% | not timed | not timed | 4263.85 ± 0.8% | 22.51 ± 0.2% | not timed | not timed | 6321.22 ± 1.3% | | 0.99 | 1.47 | 278.50 |
| imported/leipzig/quotes-bounded | 8886 | 2376.26 ± 1.0% | not timed | not timed | 2923.17 ± 2.1% | 37.96 ± 0.2% | not timed | not timed | 2376.52 ± 1.3% | | 1.00 | 0.81 | 62.60 |
| imported/leipzig/non-ascii-alternate | 2 | 12857.37 ± 1.9% | not timed | not timed | 5656.00 ± 0.4% | 50.25 ± 0.1% | not timed | not timed | 13014.08 ± 3.0% | | 0.99 | 2.27 | 255.88 |
| imported/leipzig/math-symbols | 69 | 1983.40 ± 1.2% | not timed | not timed | 618.71 ± 0.2% | 36.42 ± 0.4% | not timed | not timed | 1982.03 ± 0.3% | | 1.00 | 3.21 | 54.46 |
| imported/leipzig/bounded-strings-ending-z | 0 | 564.70 ± 0.7% | not timed | not timed | 617.71 ± 0.2% | 22.22 ± 0.2% | not timed | not timed | 565.50 ± 0.9% | | 1.00 | 0.91 | 25.41 |
| imported/lh3lh3-reb/uri | 17549 | 910.50 ± 0.3% | not timed | not timed | 1064.81 ± 0.3% | 28.00 ± 2.1% | not timed | not timed | 909.79 ± 0.5% | | 1.00 | 0.86 | 32.52 |
| imported/lh3lh3-reb/email | 15057 | 1312.18 ± 2.1% | not timed | not timed | 1170.10 ± 0.6% | 31.12 ± 2.3% | not timed | not timed | 1315.59 ± 1.3% | | 1.00 | 1.12 | 42.17 |
| imported/lh3lh3-reb/date | 668 | 1096.17 ± 0.2% | not timed | not timed | 1045.28 ± 0.3% | 51.62 ± 3.9% | not timed | not timed | 1097.06 ± 0.2% | | 1.00 | 1.05 | 21.24 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 655.43 ± 0.3% | not timed | not timed | 421.81 ± 0.3% | 15.80 ± 1.4% | not timed | not timed | 654.04 ± 0.2% | | 1.00 | 1.55 | 41.48 |
| imported/mariomka/email | 92 | 23319.21 ± 2.6% | not timed | not timed | 29106.94 ± 1.6% | 32.83 ± 0.2% | not timed | not timed | 23238.40 ± 1.0% | | 1.00 | 0.80 | 710.23 |
| imported/mariomka/uri | 5301 | 5526.84 ± 0.5% | not timed | not timed | 6045.39 ± 1.1% | 32.76 ± 0.3% | not timed | not timed | 5579.82 ± 1.7% | | 0.99 | 0.91 | 168.69 |
| imported/mariomka/ip | 5 | 2562.70 ± 3.4% | not timed | not timed | 2942.62 ± 1.9% | 21.06 ± 0.4% | not timed | not timed | 2571.16 ± 3.4% | | 1.00 | 0.87 | 121.68 |
| imported/rsc/no-exponential | 0 | 600.50 ± 0.2% | not timed | not timed | 320.22 ± 0.2% | 23.85 ± 0.3% | not timed | not timed | 600.88 ± 0.1% | | 1.00 | 1.88 | 25.17 |
| imported/rsc/literal | 1 | 2111.60 ± 13.6% | not timed | not timed | 1613.53 ± 1.4% | 210.62 ± 13.7% | not timed | not timed | 2378.14 ± 12.8% | | 0.89 | 1.31 | 10.03 |
| imported/rsc/not-literal | 2 | 887.33 ± 0.1% | not timed | not timed | 711.44 ± 0.4% | 46.30 ± 0.9% | not timed | not timed | 886.74 ± 9.6% | | 1.00 | 1.25 | 19.16 |
| imported/rsc/match-class | 1 | 1738.81 ± 4.2% | not timed | not timed | 1673.56 ± 0.3% | 58.58 ± 14.8% | not timed | not timed | 1741.34 ± 0.4% | | 1.00 | 1.04 | 29.68 |
| imported/rsc/match-class-in-range | 1 | 1737.23 ± 0.4% | not timed | not timed | 2322.23 ± 5.1% | 60.19 ± 0.1% | not timed | not timed | 1738.53 ± 0.1% | | 1.00 | 0.75 | 28.86 |
| imported/rsc/match-class-unicode | 1 | 554.36 ± 0.3% | not timed | not timed | 511.36 ± 0.3% | 72.45 ± 8.1% | not timed | not timed | 555.44 ± 2.2% | | 1.00 | 1.08 | 7.65 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1435.37 ± 0.3% | not timed | not timed | 941.87 ± 0.1% | 228.75 ± 0.6% | not timed | not timed | 1437.64 ± 0.2% | | 1.00 | 1.52 | 6.27 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21472.48 ± 0.4% | not timed | not timed | 14145.56 ± 0.2% | 3430.11 ± 0.0% | not timed | not timed | 21530.20 ± 0.2% | | 1.00 | 1.52 | 6.26 |
| imported/rsc/anchored-literal-short-match | 4 | 720.38 ± 0.4% | not timed | not timed | 488.52 ± 0.3% | 81.98 ± 9.5% | not timed | not timed | 719.87 ± 1.7% | | 1.00 | 1.47 | 8.79 |
| imported/rsc/anchored-literal-long-match | 4 | 10631.27 ± 2.0% | not timed | not timed | 7317.77 ± 0.2% | 1237.48 ± 7.5% | not timed | not timed | 10805.60 ± 1.7% | | 0.98 | 1.45 | 8.59 |
| imported/rsc/one-pass-short | 17 | 411.78 ± 6.2% | not timed | not timed | 214.09 ± 0.1% | 31.41 ± 13.8% | not timed | not timed | 419.56 ± 0.3% | | 0.98 | 1.92 | 13.11 |
| imported/rsc/one-pass-short-not | 17 | 275.77 ± 9.3% | not timed | not timed | 224.44 ± 0.1% | 32.09 ± 10.5% | not timed | not timed | 279.68 ± 0.1% | | 0.99 | 1.23 | 8.59 |
| imported/rsc/one-pass-long-prefix | 26 | 383.51 ± 2.2% | not timed | not timed | 283.74 ± 0.5% | 97.86 ± 14.5% | not timed | not timed | 390.47 ± 2.2% | | 0.98 | 1.35 | 3.92 |
| imported/rsc/one-pass-long-prefix-not | 26 | 381.35 ± 2.2% | not timed | not timed | 282.54 ± 0.2% | 66.18 ± 20.4% | not timed | not timed | 391.63 ± 0.3% | | 0.97 | 1.35 | 5.76 |
| imported/rsc/long-needle1 | 31 | 21873.64 ± 0.1% | not timed | not timed | 20153.52 ± 0.0% | 3.77 ± 0.2% | not timed | not timed | 21873.62 ± 0.1% | | 1.00 | 1.09 | 5806.50 |
| imported/rsc/long-needle2 | 31 | 22130.95 ± 0.1% | not timed | not timed | 216.12 ± 0.3% | 3.78 ± 0.2% | not timed | not timed | 22126.46 ± 0.0% | | 1.00 | 102.40 | 5861.22 |
| imported/rsc/easy0-32 | 26 | 1385.24 ± 0.7% | not timed | not timed | 1567.48 ± 3.4% | 147.93 ± 24.8% | not timed | not timed | 1383.92 ± 0.5% | | 1.00 | 0.88 | 9.36 |
| imported/rsc/easy0-1k | 26 | 12812.10 ± 0.2% | not timed | not timed | 12595.50 ± 1.2% | 2233.61 ± 15.4% | not timed | not timed | 12820.91 ± 2.3% | | 1.00 | 1.02 | 5.74 |
| imported/rsc/easy0-32k | 26 | 22719.39 ± 1.4% | not timed | not timed | 20357.33 ± 0.1% | 18876.22 ± 29.0% | not timed | not timed | 22750.63 ± 0.2% | | 1.00 | 1.12 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21287.97 ± 2.8% | not timed | not timed | 19276.79 ± 1.4% | 34528.21 ± 4.9% | not timed | not timed | 20942.85 ± 3.2% | | 1.02 | 1.10 | 0.62 |
| imported/rsc/easy1-32 | 19 | 801.94 ± 2.6% | not timed | not timed | 632.86 ± 0.3% | 128.28 ± 21.1% | not timed | not timed | 800.84 ± 2.6% | | 1.00 | 1.27 | 6.25 |
| imported/rsc/easy1-1k | 19 | 16488.69 ± 0.2% | not timed | not timed | 12727.42 ± 0.2% | 2487.96 ± 22.5% | not timed | not timed | 16413.23 ± 0.5% | | 1.00 | 1.30 | 6.63 |
| imported/rsc/easy1-32k | 19 | 516167.14 ± 0.1% | not timed | not timed | 402512.86 ± 0.4% | 20510.60 ± 29.5% | not timed | not timed | 514938.96 ± 2.6% | | 1.00 | 1.28 | 25.17 |
| imported/rsc/easy1-1mb | 19 | 16565550.09 ± 0.1% | not timed | not timed | 12999167.66 ± 0.1% | 37265.27 ± 4.8% | not timed | not timed | 16467160.24 ± 2.2% | | 1.01 | 1.27 | 444.53 |
| imported/rsc/medium-32 | 27 | 783.20 ± 1.8% | not timed | not timed | 636.37 ± 0.3% | 69.78 ± 13.4% | not timed | not timed | 774.04 ± 0.5% | | 1.01 | 1.23 | 11.22 |
| imported/rsc/medium-1k | 27 | 13974.80 ± 0.2% | not timed | not timed | 11258.65 ± 0.1% | 72.43 ± 0.1% | not timed | not timed | 13826.55 ± 0.6% | | 1.01 | 1.24 | 192.95 |
| imported/rsc/medium-32k | 27 | 434140.72 ± 0.3% | not timed | not timed | 350097.37 ± 0.2% | 48.52 ± 0.2% | not timed | not timed | 431559.38 ± 0.9% | | 1.01 | 1.24 | 8948.10 |
| imported/rsc/medium-1mb | 27 | 13969409.93 ± 0.2% | not timed | not timed | 11279790.44 ± 0.3% | 48.48 ± 0.2% | not timed | not timed | 13795233.49 ± 0.9% | | 1.01 | 1.24 | 288154.19 |
| imported/rsc/hard-32 | 58 | 424.12 ± 2.1% | not timed | not timed | 368.34 ± 0.1% | 49.46 ± 9.2% | not timed | not timed | 422.67 ± 0.1% | | 1.00 | 1.15 | 8.57 |
| imported/rsc/hard-1k | 27 | 13600.23 ± 0.4% | not timed | not timed | 11616.04 ± 0.2% | 40.66 ± 0.2% | not timed | not timed | 13564.68 ± 0.3% | | 1.00 | 1.17 | 334.48 |
| imported/rsc/hard-32k | 27 | 425952.71 ± 0.7% | not timed | not timed | 362870.84 ± 0.2% | 29.36 ± 0.1% | not timed | not timed | 424130.74 ± 0.5% | | 1.00 | 1.17 | 14506.21 |
| imported/rsc/hard-1mb | 51 | 8461583.22 ± 0.5% | not timed | not timed | 7264870.37 ± 0.3% | 29.43 ± 0.1% | not timed | not timed | 8342657.22 ± 0.3% | | 1.01 | 1.16 | 287550.54 |
| imported/rsc/reallyhard0-32 | 58 | 269.52 ± 2.6% | not timed | not timed | 223.59 ± 0.1% | 49.67 ± 9.4% | not timed | not timed | 269.93 ± 0.1% | | 1.00 | 1.21 | 5.43 |
| imported/rsc/reallyhard0-1k | 27 | 590.29 ± 0.2% | not timed | not timed | 585.85 ± 0.3% | 40.78 ± 0.0% | not timed | not timed | 587.34 ± 0.1% | | 1.01 | 1.01 | 14.48 |
| imported/rsc/reallyhard0-32k | 27 | 609.20 ± 0.2% | not timed | not timed | 617.29 ± 0.1% | 29.36 ± 0.1% | not timed | not timed | 606.37 ± 0.2% | | 1.00 | 0.99 | 20.75 |
| imported/rsc/reallyhard0-1mb | 51 | 556.65 ± 0.6% | not timed | not timed | 615.97 ± 0.4% | 29.37 ± 0.1% | not timed | not timed | 559.80 ± 0.8% | | 0.99 | 0.90 | 18.95 |
| imported/rsc/reallyreallyhard0-32 | 47 | 294.92 ± 2.0% | not timed | not timed | 196.47 ± 0.3% | 60.91 ± 15.8% | not timed | not timed | 294.75 ± 2.0% | | 1.00 | 1.50 | 4.84 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6889.33 ± 0.1% | not timed | not timed | 5914.80 ± 0.2% | 34.12 ± 3.4% | not timed | not timed | 6913.84 ± 0.2% | | 1.00 | 1.16 | 201.90 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21794.03 ± 0.0% | not timed | not timed | 19264.54 ± 0.1% | 25.01 ± 1.2% | not timed | not timed | 21791.57 ± 0.1% | | 1.00 | 1.13 | 871.31 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21426.36 ± 1.5% | not timed | not timed | 19819.83 ± 1.7% | 25.21 ± 0.8% | not timed | not timed | 21549.75 ± 1.3% | | 0.99 | 1.08 | 849.76 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 287.32 ± 1.9% | not timed | not timed | 212.36 ± 0.1% | 60.73 ± 13.1% | not timed | not timed | 287.04 ± 1.7% | | 1.00 | 1.35 | 4.73 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5906.14 ± 0.1% | not timed | not timed | 6165.49 ± 0.2% | 34.17 ± 1.3% | not timed | not timed | 5905.21 ± 0.1% | | 1.00 | 0.96 | 172.86 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21044.57 ± 0.2% | not timed | not timed | 19313.79 ± 0.1% | 24.86 ± 1.2% | not timed | not timed | 21069.12 ± 0.7% | | 1.00 | 1.09 | 846.50 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21335.17 ± 1.8% | not timed | not timed | 19851.35 ± 1.2% | 25.11 ± 3.1% | not timed | not timed | 21450.56 ± 1.4% | | 0.99 | 1.07 | 849.67 |
| imported/sherlock/name-sherlock | 776 | 19123.78 ± 2.1% | not timed | not timed | 17925.44 ± 1.3% | 9931.33 ± 26.9% | not timed | not timed | 19112.52 ± 2.7% | | 1.00 | 1.07 | 1.93 |
| imported/sherlock/name-holmes | 2766 | 14318.84 ± 1.7% | not timed | not timed | 15205.89 ± 0.6% | 3127.77 ± 14.4% | not timed | not timed | 14479.63 ± 1.3% | | 0.99 | 0.94 | 4.58 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19125.72 ± 1.7% | not timed | not timed | 17941.96 ± 0.9% | 7979.47 ± 17.2% | not timed | not timed | 19130.17 ± 1.7% | | 1.00 | 1.07 | 2.40 |
| imported/sherlock/name-sherlock-casei | 816 | 15192.62 ± 0.6% | not timed | not timed | 4010.96 ± 0.1% | 32.60 ± 0.4% | not timed | not timed | 15185.14 ± 0.5% | | 1.00 | 3.79 | 466.00 |
| imported/sherlock/name-holmes-casei | 2802 | 9083.12 ± 5.7% | not timed | not timed | 3315.30 ± 0.1% | 37.52 ± 2.8% | not timed | not timed | 9120.00 ± 1.1% | | 1.00 | 2.74 | 242.12 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12144.02 ± 0.5% | not timed | not timed | 3946.62 ± 0.1% | 32.50 ± 0.1% | not timed | not timed | 12162.04 ± 0.3% | | 1.00 | 3.08 | 373.65 |
| imported/sherlock/name-whitespace | 1461 | 14852.44 ± 7.2% | not timed | not timed | 14344.76 ± 0.7% | 7120.32 ± 27.0% | not timed | not timed | 14867.83 ± 6.0% | | 1.00 | 1.04 | 2.09 |
| imported/sherlock/name-alt1 | 1142 | 11538.05 ± 0.9% | not timed | not timed | 16016.53 ± 0.9% | 4143.29 ± 19.3% | not timed | not timed | 11436.49 ± 2.6% | | 1.01 | 0.72 | 2.78 |
| imported/sherlock/name-alt2 | 3542 | 8795.17 ± 0.9% | not timed | not timed | 3822.33 ± 0.2% | 31.25 ± 0.2% | not timed | not timed | 8818.04 ± 0.5% | | 1.00 | 2.30 | 281.48 |
| imported/sherlock/name-alt3 | 4507 | 5482.71 ± 0.6% | not timed | not timed | 3625.45 ± 0.1% | 9.95 ± 1.0% | not timed | not timed | 5492.46 ± 0.5% | | 1.00 | 1.51 | 551.03 |
| imported/sherlock/name-alt3-casei | 4593 | 1517.05 ± 2.9% | not timed | not timed | 268.46 ± 0.2% | 6.47 ± 0.2% | not timed | not timed | 1522.02 ± 0.9% | | 1.00 | 5.65 | 234.36 |
| imported/sherlock/name-alt4 | 3686 | 6341.42 ± 0.2% | not timed | not timed | 3757.29 ± 0.2% | 31.27 ± 0.3% | not timed | not timed | 6351.37 ± 0.2% | | 1.00 | 1.69 | 202.83 |
| imported/sherlock/name-alt4-casei | 4254 | 2781.19 ± 1.9% | not timed | not timed | 2577.73 ± 0.2% | 19.89 ± 0.3% | not timed | not timed | 2782.88 ± 0.7% | | 1.00 | 1.08 | 139.82 |
| imported/sherlock/name-alt5 | 4028 | 6339.50 ± 0.4% | not timed | not timed | 3737.16 ± 0.2% | 21.69 ± 0.2% | not timed | not timed | 6348.62 ± 0.6% | | 1.00 | 1.70 | 292.28 |
| imported/sherlock/name-alt5-casei | 4104 | 3440.34 ± 1.6% | not timed | not timed | 2232.65 ± 0.1% | 14.39 ± 0.4% | not timed | not timed | 3452.17 ± 0.8% | | 1.00 | 1.54 | 239.11 |
| imported/sherlock/no-match-uncommon | 0 | 21081.58 ± 1.0% | not timed | not timed | 18948.05 ± 0.7% | 33696.59 ± 0.4% | not timed | not timed | 20983.27 ± 0.6% | | 1.00 | 1.11 | 0.63 |
| imported/sherlock/no-match-common | 0 | 19038.77 ± 1.1% | not timed | not timed | 18861.99 ± 1.3% | 1276.43 ± 0.9% | not timed | not timed | 19055.98 ± 1.0% | | 1.00 | 1.01 | 14.92 |
| imported/sherlock/no-match-really-common | 0 | 15040.47 ± 0.4% | not timed | not timed | 18199.80 ± 1.1% | 1278.16 ± 1.3% | not timed | not timed | 15030.55 ± 0.5% | | 1.00 | 0.83 | 11.77 |
| imported/sherlock/the-lower | 21654 | 2191.53 ± 0.8% | not timed | not timed | 2329.92 ± 0.3% | 237.74 ± 15.6% | not timed | not timed | 2190.35 ± 1.2% | | 1.00 | 0.94 | 9.22 |
| imported/sherlock/the-upper | 2223 | 11867.69 ± 2.2% | not timed | not timed | 13315.25 ± 0.6% | 2688.84 ± 3.6% | not timed | not timed | 12013.71 ± 1.6% | | 0.99 | 0.89 | 4.41 |
| imported/sherlock/the-casei | 23961 | 1891.05 ± 5.6% | not timed | not timed | 1302.17 ± 0.4% | 34.62 ± 32.3% | not timed | not timed | 1892.09 ± 0.3% | | 1.00 | 1.45 | 54.62 |
| imported/sherlock/everything-greedy | 581881 | 278.85 ± 0.2% | not timed | not timed | 165.41 ± 2.1% | 28.71 ± 27.6% | not timed | not timed | 279.92 ± 5.8% | | 1.00 | 1.69 | 9.71 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.51 ± 0.2% | not timed | not timed | 212.49 ± 0.4% | 32.97 ± 0.4% | not timed | not timed | 490.98 ± 0.1% | | 1.00 | 2.32 | 14.94 |
| imported/sherlock/letters | 447175 | 60.94 ± 0.9% | not timed | not timed | 33.23 ± 0.1% | 5.94 ± 24.6% | not timed | not timed | 61.13 ± 0.7% | | 1.00 | 1.83 | 10.25 |
| imported/sherlock/letters-upper | 14180 | 447.20 ± 1.2% | not timed | not timed | 370.39 ± 0.1% | 29.51 ± 22.3% | not timed | not timed | 450.20 ± 0.1% | | 0.99 | 1.21 | 15.15 |
| imported/sherlock/letters-lower | 432995 | 61.60 ± 1.5% | not timed | not timed | 33.68 ± 0.3% | 6.83 ± 41.4% | not timed | not timed | 62.39 ± 2.9% | | 0.99 | 1.83 | 9.02 |
| imported/sherlock/words | 447639 | 111.54 ± 3.0% | not timed | not timed | 83.07 ± 0.1% | 13.63 ± 5.2% | not timed | not timed | 111.24 ± 6.8% | | 1.00 | 1.34 | 8.18 |
| imported/sherlock/before-holmes | 4073 | 10197.31 ± 0.5% | not timed | not timed | 8391.04 ± 0.5% | 23.90 ± 0.9% | not timed | not timed | 10184.00 ± 0.2% | | 1.00 | 1.22 | 426.69 |
| imported/sherlock/before-after-holmes | 2593 | 9657.22 ± 1.1% | not timed | not timed | 9416.96 ± 0.3% | 24.16 ± 1.0% | not timed | not timed | 9644.30 ± 0.6% | | 1.00 | 1.03 | 399.77 |
| imported/sherlock/holmes-cochar-watson | 150 | 5184.57 ± 0.3% | not timed | not timed | 3426.17 ± 0.0% | 31.05 ± 0.3% | not timed | not timed | 5183.54 ± 0.4% | | 1.00 | 1.51 | 166.98 |
| imported/sherlock/holmes-coword-watson | 14309 | 1259.81 ± 2.6% | not timed | not timed | 1119.70 ± 0.1% | 6.78 ± 0.2% | not timed | not timed | 1260.07 ± 0.6% | | 1.00 | 1.13 | 185.77 |
| imported/sherlock/quotes | 14437 | 1469.48 ± 0.4% | not timed | not timed | 1745.43 ± 0.6% | 35.02 ± 0.3% | not timed | not timed | 1460.38 ± 0.1% | | 1.01 | 0.84 | 41.96 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 16844.05 ± 0.4% | not timed | not timed | 15652.79 ± 0.9% | 36.71 ± 0.2% | not timed | not timed | 16862.11 ± 0.6% | | 1.00 | 1.08 | 458.85 |
| imported/sherlock/word-ending-n | 35297 | 477.53 ± 0.3% | not timed | not timed | 409.87 ± 0.2% | 23.52 ± 0.6% | not timed | not timed | 477.24 ± 0.4% | | 1.00 | 1.17 | 20.31 |
| imported/sherlock/repeated-class-negation | 2130 | 12121.41 ± 0.7% | not timed | not timed | 10804.32 ± 1.4% | 11.57 ± 0.3% | not timed | not timed | 12096.67 ± 0.6% | | 1.00 | 1.12 | 1047.84 |
| imported/sherlock/ing-suffix | 20547 | 561.90 ± 1.5% | not timed | not timed | 517.33 ± 0.1% | 28.79 ± 33.2% | not timed | not timed | 562.64 ± 0.2% | | 1.00 | 1.09 | 19.52 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1651.33 ± 18.4% | not timed | not timed | 2092.22 ± 1.8% | 20.54 ± 0.3% | not timed | not timed | 1657.41 ± 0.3% | | 1.00 | 0.79 | 80.38 |
| opt/accelerate/whole-line | 239963 | 457.22 ± 0.4% | not timed | not timed | 375.94 ± 0.4% | 92.51 ± 16.6% | not timed | not timed | 457.69 ± 0.4% | | 1.00 | 1.22 | 4.94 |
| opt/accelerate/non-dna | 16745 | 421.33 ± 10.1% | not timed | not timed | 399.79 ± 0.1% | 28.26 ± 2.3% | not timed | not timed | 423.28 ± 0.2% | | 1.00 | 1.05 | 14.91 |
| opt/backtrack/words-english | 40536 | 128.65 ± 3.2% | not timed | not timed | 91.49 ± 0.2% | 19.68 ± 6.3% | not timed | not timed | 130.24 ± 0.2% | | 0.99 | 1.41 | 6.54 |
| opt/fixed-length/too-small-ascii | 0 | 1339.53 ± 0.9% | not timed | not timed | 686.02 ± 2.8% | 80.20 ± 0.4% | not timed | not timed | 1343.94 ± 0.4% | | 1.00 | 1.95 | 16.70 |
| opt/fixed-length/too-big-ascii | 0 | 10596.97 ± 0.7% | not timed | not timed | 5748.15 ± 0.6% | 126.92 ± 0.3% | not timed | not timed | 10607.73 ± 0.4% | | 1.00 | 1.84 | 83.49 |
| opt/fixed-length/go33484-1 | 0 | 2040308.12 ± 0.5% | not timed | not timed | 1087729.58 ± 0.2% | 61582.84 ± 0.7% | not timed | not timed | 2027867.67 ± 0.5% | | 1.01 | 1.88 | 33.13 |
| opt/fixed-length/go33484-2 | 0 | 2041319.59 ± 0.5% | not timed | not timed | 1087430.41 ± 0.4% | 32291.35 ± 1.5% | not timed | not timed | 2024357.56 ± 0.4% | | 1.01 | 1.88 | 63.22 |
| opt/fixed-length/go33484-3 | 0 | 204220.93 ± 1.2% | not timed | not timed | 109550.25 ± 0.1% | 768.72 ± 0.3% | not timed | not timed | 202503.07 ± 0.4% | | 1.01 | 1.86 | 265.66 |
| opt/literal-alt/one-pattern | 1 | 563.35 ± 1.7% | not timed | not timed | 543.68 ± 0.4% | 0.40 ± 0.2% | not timed | not timed | 564.54 ± 1.9% | | 1.00 | 1.04 | 1424.36 |
| opt/onepass/fn-predicate | 916 | 375.11 ± 1.0% | not timed | not timed | 332.45 ± 0.3% | 204.36 ± 10.4% | not timed | not timed | 374.18 ± 0.6% | | 1.00 | 1.13 | 1.84 |
| opt/onepass/first-three-words-english | 35128 | 180.43 ± 2.2% | not timed | not timed | 198.59 ± 0.1% | 82.96 ± 11.3% | not timed | not timed | 183.33 ± 4.2% | | 0.98 | 0.91 | 2.17 |
| opt/prefilter/literal-english | 1 | 19242.45 ± 0.6% | not timed | not timed | 19402.29 ± 0.5% | 17084.69 ± 0.7% | not timed | not timed | 19237.20 ± 1.1% | | 1.00 | 0.99 | 1.13 |
| opt/prefilter/literal-casei-english | 1 | 13474.52 ± 0.3% | not timed | not timed | 4309.44 ± 0.2% | 32.59 ± 0.3% | not timed | not timed | 13468.97 ± 0.1% | | 1.00 | 3.13 | 413.46 |
| opt/prefilter/literal-russian | 1 | 21212.89 ± 0.8% | not timed | not timed | 19907.71 ± 0.4% | 3324.13 ± 0.3% | not timed | not timed | 21178.96 ± 1.1% | | 1.00 | 1.07 | 6.38 |
| opt/prefilter/literal-casei-russian | 1 | 8537.16 ± 0.7% | not timed | not timed | 3878.85 ± 0.1% | 31.84 ± 0.6% | not timed | not timed | 8541.50 ± 0.6% | | 1.00 | 2.20 | 268.12 |
| opt/prefilter/rust-functions | 948 | 6790.28 ± 0.7% | not timed | not timed | 8891.44 ± 1.0% | 1876.95 ± 0.6% | not timed | not timed | 6800.68 ± 0.5% | | 1.00 | 0.76 | 3.62 |
| opt/reverse-anchored/word-end | 1 | 29485585.48 ± 0.1% | not timed | not timed | 20749254.54 ± 0.2% | 49.95 ± 0.3% | not timed | not timed | 29492777.81 ± 0.1% | | 1.00 | 1.42 | 590244.56 |
| opt/reverse-inner/holmes | 2593 | 9686.16 ± 0.6% | not timed | not timed | 9398.37 ± 0.2% | 23.97 ± 0.7% | not timed | not timed | 9642.25 ± 0.9% | | 1.00 | 1.03 | 404.02 |
| opt/reverse-inner/email | 47 | 35605.83 ± 2.7% | not timed | not timed | 43539.10 ± 2.7% | 32.35 ± 0.2% | not timed | not timed | 35656.77 ± 2.8% | | 1.00 | 0.82 | 1100.66 |
| opt/reverse-inner/factored-prefix | 3542 | 600.35 ± 0.1% | not timed | not timed | 596.87 ± 0.2% | 12.18 ± 0.2% | not timed | not timed | 601.02 ± 0.3% | | 1.00 | 1.01 | 49.28 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20899.59 ± 0.3% | not timed | not timed | 612.12 ± 0.2% | 75.17 ± 0.2% | not timed | not timed | 20539.46 ± 0.1% | | 1.02 | 34.14 | 278.03 |
| opt/reverse-inner/no-quadratic-forward | 0 | 637.41 ± 6.4% | not timed | not timed | 288.02 ± 0.1% | 24.84 ± 0.2% | not timed | not timed | 663.59 ± 4.3% | | 0.96 | 2.21 | 25.66 |
| opt/reverse-suffix/holmes | 4073 | 10183.97 ± 0.6% | not timed | not timed | 8382.56 ± 1.6% | 23.86 ± 1.6% | not timed | not timed | 10180.05 ± 0.3% | | 1.00 | 1.21 | 426.76 |
| opt/reverse-suffix/no-quadratic | 0 | 20518.88 ± 0.2% | not timed | not timed | 616.62 ± 0.2% | 75.10 ± 0.2% | not timed | not timed | 20793.07 ± 0.2% | | 0.99 | 33.28 | 273.24 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 157.14 ± 3.2% | not timed | not timed | 133.60 ± 0.2% | 13.15 ± 16.0% | not timed | not timed | 159.21 ± 1.0% | | 0.99 | 1.18 | 11.95 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 160.54 ± 0.7% | not timed | not timed | 132.18 ± 0.1% | 12.92 ± 14.9% | not timed | not timed | 159.84 ± 3.9% | | 1.00 | 1.21 | 12.42 |
| reported/i1095-word-repetition/unicode-search | 512 | 205.70 ± 22.7% | not timed | not timed | 0.54 ± 0.2% | 111.65 ± 8.4% | not timed | not timed | 206.93 ± 23.4% | | 0.99 | 378.84 | 1.84 |
| reported/i1095-word-repetition/ascii-search | 256 | 322.58 ± 0.2% | not timed | not timed | 294.44 ± 0.1% | 103.24 ± 0.3% | not timed | not timed | 323.03 ± 0.2% | | 1.00 | 1.10 | 3.12 |
| reported/i13-subset-regex/original-ascii | 4094 | 10135.32 ± 1.4% | not timed | not timed | 4480.29 ± 1.7% | 11.51 ± 0.1% | not timed | not timed | 10205.79 ± 2.2% | | 0.99 | 2.26 | 880.63 |
| reported/i13-subset-regex/original-unicode | 4094 | 10097.93 ± 7.6% | not timed | not timed | 249.45 ± 2.4% | 11.36 ± 0.2% | not timed | not timed | 10111.04 ± 3.1% | | 1.00 | 40.48 | 888.55 |
| reported/i13-subset-regex/big-ascii | 1955 | 9632.59 ± 3.3% | not timed | not timed | 67.91 ± 3.6% | 9.87 ± 0.1% | not timed | not timed | 9609.90 ± 1.9% | | 1.00 | 141.85 | 976.37 |
| reported/i13-subset-regex/big-unicode | 1955 | 9576.67 ± 4.9% | not timed | not timed | 12.23 ± 54.9% | 9.85 ± 1.4% | not timed | not timed | 9698.87 ± 4.0% | | 0.99 | 783.22 | 972.12 |
| reported/i13-subset-regex/huge-ascii | 55 | 9135.56 ± 2.6% | not timed | not timed | 11.02 ± 0.1% | 8.76 ± 0.3% | not timed | not timed | 9169.79 ± 5.8% | | 1.00 | 829.11 | 1042.51 |
| reported/i13-subset-regex/huge-unicode | 55 | 9130.72 ± 4.5% | not timed | not timed | 10.98 ± 0.4% | 8.77 ± 0.1% | not timed | not timed | 9130.17 ± 5.7% | | 1.00 | 831.71 | 1040.80 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.87 ± 0.1% | not timed | not timed | 11.04 ± 0.2% | 8.75 ± 0.1% | not timed | not timed | 5.87 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.87 ± 0.1% | not timed | not timed | 11.00 ± 0.4% | 8.75 ± 0.3% | not timed | not timed | 5.86 ± 0.0% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 488.18 ± 0.2% | not timed | not timed | 104.33 ± 0.2% | 6.66 ± 0.1% | not timed | not timed | 487.68 ± 0.3% | | 1.00 | 4.68 | 73.29 |
| reported/i787-keywords/opt-ascii | 5674 | 488.79 ± 0.3% | not timed | not timed | 275.87 ± 0.3% | 10.28 ± 0.5% | not timed | not timed | 488.12 ± 0.4% | | 1.00 | 1.77 | 47.57 |
| slow/quadratic-regex-1x | 100 | 7.20 ± 0.4% | not timed | not timed | 4.98 ± 0.5% | 0.05 ± 0.2% | not timed | not timed | 7.20 ± 0.4% | | 1.00 | 1.44 | 146.06 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.3% | not timed | not timed | 2.75 ± 0.3% | 0.01 ± 0.2% | not timed | not timed | 3.45 ± 0.5% | | 1.00 | 1.25 | 270.11 |
| slow/quadratic-haystack-1x | 100 | 22.54 ± 6.9% | not timed | not timed | 10.09 ± 0.4% | 1.01 ± 12.5% | not timed | not timed | 22.54 ± 1.8% | | 1.00 | 2.23 | 22.30 |
| slow/quadratic-haystack-2x | 200 | 20.00 ± 1.9% | not timed | not timed | 5.55 ± 0.1% | 0.55 ± 13.2% | not timed | not timed | 20.02 ± 0.7% | | 1.00 | 3.60 | 36.70 |
| unicode/codepoints/any-one | 1112064 | 286.77 ± 2.3% | not timed | not timed | 175.04 ± 0.3% | 18.23 ± 4.8% | not timed | not timed | 287.96 ± 0.2% | | 1.00 | 1.64 | 15.73 |
| unicode/codepoints/any-all | 4382592 | 287.54 ± 0.3% | not timed | not timed | 246.76 ± 0.1% | 117.32 ± 0.2% | not timed | not timed | 287.71 ± 0.4% | | 1.00 | 1.17 | 2.45 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.66 ± 1.3% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 602.90 ± 0.7% | not timed | not timed | 615.14 ± 0.3% | 135.28 ± 0.3% | not timed | not timed | 604.16 ± 1.1% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.15 ± 0.1% | not timed | not timed | 38.98 ± 0.1% | 3.96 ± 0.5% | not timed | not timed | 45.35 ± 0.2% | | 1.00 | 1.16 | 11.40 |
| unicode/overlapping-words/english | 6156 | 20.07 ± 2.6% | not timed | not timed | 3.00 ± 0.2% | 2.35 ± 0.8% | not timed | not timed | 18.18 ± 0.3% | | 1.10 | 6.68 | 8.55 |
| unicode/overlapping-words/russian | 5710 | 9.83 ± 4.9% | not timed | not timed | 2.85 ± 0.2% | 6.32 ± 9.3% | not timed | not timed | 9.04 ± 0.2% | | 1.09 | 3.44 | 1.56 |
| unicode/word/boundary-any-english | 450561 | 126.61 ± 2.2% | not timed | not timed | 83.42 ± 0.3% | 11.91 ± 15.2% | not timed | not timed | 126.20 ± 0.5% | | 1.00 | 1.52 | 10.63 |
| unicode/word/boundary-long-english | 3466 | 614.87 ± 0.2% | not timed | not timed | 602.77 ± 0.3% | 32.38 ± 1.0% | not timed | not timed | 614.45 ± 0.5% | | 1.00 | 1.02 | 18.99 |
| unicode/word/around-holmes-english | 27 | 17811.86 ± 0.5% | not timed | not timed | 19215.61 ± 1.1% | 21.59 ± 1.2% | not timed | not timed | 17807.13 ± 0.3% | | 1.00 | 0.93 | 824.92 |
| wild/bibleref/long | 874 | 566.93 ± 0.3% | not timed | not timed | 572.40 ± 2.8% | 6.58 ± 0.3% | not timed | not timed | 567.31 ± 0.1% | | 1.00 | 0.99 | 86.11 |
| wild/bibleref/short | 30 | 28.04 ± 2.4% | not timed | not timed | 31.51 ± 0.3% | 14.25 ± 9.9% | not timed | not timed | 28.06 ± 4.5% | | 1.00 | 0.89 | 1.97 |
| wild/bibleref/line | 874 | 394.96 ± 1.9% | not timed | not timed | 218.00 ± 0.1% | 9.19 ± 8.5% | not timed | not timed | 393.51 ± 0.1% | | 1.00 | 1.81 | 42.98 |
| wild/caddy/caddy | 6 | 413.50 ± 1.8% | not timed | not timed | 243.17 ± 0.1% | 68.46 ± 14.4% | not timed | not timed | 414.42 ± 0.3% | | 1.00 | 1.70 | 6.04 |
| wild/dot-star-capture/rust-src-tools | 6 | 1052.28 ± 0.3% | not timed | not timed | 350.33 ± 0.3% | 13.47 ± 0.1% | not timed | not timed | 1051.02 ± 0.3% | | 1.00 | 3.00 | 78.10 |
| wild/ruff/noqa | 84 | 441.23 ± 0.2% | not timed | not timed | 462.97 ± 0.2% | 19.80 ± 2.2% | not timed | not timed | 440.04 ± 1.0% | | 1.00 | 0.95 | 22.29 |
| wild/ruff/unnecessary-coding-comment | 16 | 972.20 ± 0.5% | not timed | not timed | 705.67 ± 0.1% | 136.16 ± 11.0% | not timed | not timed | 973.55 ± 0.5% | | 1.00 | 1.38 | 7.14 |
| wild/ruff/string-quote-prefix | 2972 | 1406.64 ± 0.7% | not timed | not timed | 436.11 ± 0.1% | 317.40 ± 25.7% | not timed | not timed | 1411.26 ± 0.7% | | 1.00 | 3.23 | 4.43 |
| wild/ruff/space-around-operator | 1224378 | 222.46 ± 3.3% | not timed | not timed | 186.95 ± 0.1% | 18.48 ± 1.7% | not timed | not timed | 222.72 ± 2.3% | | 1.00 | 1.19 | 12.04 |
| wild/ruff/shebang | 282 | 1020.48 ± 0.5% | not timed | not timed | 325.41 ± 0.1% | 110.80 ± 11.4% | not timed | not timed | 1020.79 ± 0.5% | | 1.00 | 3.14 | 9.21 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13569.46 ± 0.4% | not timed | not timed | 13809.75 ± 0.6% | 6922.12 ± 0.9% | not timed | not timed | 13554.87 ± 0.5% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12847.46 ± 0.7% | not timed | not timed | 13501.49 ± 0.5% | 6395.40 ± 1.0% | not timed | not timed | 12890.50 ± 0.4% | | 1.00 | 0.95 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12713.76 ± 0.7% | not timed | not timed | 13548.92 ± 0.9% | 6603.27 ± 1.2% | not timed | not timed | 12677.62 ± 0.7% | | 1.00 | 0.94 | 1.93 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9755.52 ± 0.3% | not timed | not timed | 13655.09 ± 1.0% | 6719.30 ± 3.9% | not timed | not timed | 9755.04 ± 0.1% | | 1.00 | 0.71 | 1.45 |
| wild/url/search | 234965 | 467.74 ± 0.6% | not timed | not timed | 65.90 ± 0.7% | 2.22 ± 1.0% | not timed | not timed | 468.04 ± 1.2% | | 1.00 | 7.10 | 210.33 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 45.0% | not timed | not timed | 0.01 ± 1.1% | 0.01 ± 34.3% | not timed | not timed | 0.03 ± 2.9% | | 1.00 | 3.07 | 3.92 |
| dictionary/compile/english-15 | 1 | 0.34 ± 5.6% | not timed | not timed | 0.07 ± 1.1% | 0.11 ± 12.7% | not timed | not timed | 0.34 ± 20.6% | | 1.00 | 4.98 | 3.26 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 1.2% | not timed | not timed | 0.02 ± 0.7% | 35.34 ± 3.8% | not timed | not timed | 0.22 ± 1.1% | | 1.02 | 12.05 | 0.0065 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.20 ± 2.1% | not timed | not timed | 11.52 ± 0.5% | 53.09 ± 19.3% | not timed | not timed | 46.14 ± 2.3% | | 1.00 | 4.01 | 0.87 |
| reported/i787-keywords/compile | 1 | 35.44 ± 17.9% | not timed | not timed | 2.12 ± 0.4% | 17.21 ± 20.4% | not timed | not timed | 35.63 ± 5.0% | | 0.99 | 16.75 | 2.06 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 362.49 ± 2.2% | not timed | not timed | 117.90 ± 0.3% | 563.53 ± 26.1% | not timed | not timed | 367.94 ± 3.5% | | 0.99 | 3.07 | 0.64 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.14 ± 1.4% | not timed | not timed | 4.11 ± 0.4% | 42.86 ± 7.3% | not timed | not timed | 45.37 ± 2.3% | | 1.00 | 10.98 | 1.05 |
| unicode/compile/one-letter | 53 | 6.45 ± 3.1% | not timed | not timed | 4.56 ± 0.4% | 64.22 ± 5.2% | not timed | not timed | 6.52 ± 13.2% | | 0.99 | 1.42 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.02 ± 14.8% | not timed | not timed | 0.10 ± 1.2% | 65.62 ± 4.7% | not timed | not timed | 1.03 ± 2.1% | | 0.99 | 10.24 | 0.0156 |
| unicode/compile/fifty-letters-ascii | 1 | 216.26 ± 9.3% | not timed | not timed | 52.78 ± 0.3% | 197.28 ± 13.3% | not timed | not timed | 223.66 ± 8.7% | | 0.97 | 4.10 | 1.10 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 341.00 ± 15.6% | not timed | not timed | 46.77 ± 0.4% | 661.34 ± 25.4% | not timed | not timed | 351.75 ± 1.7% | | 0.97 | 7.29 | 0.52 |
| unicode/compile/match-every-line-ascii | 4 | 593.79 ± 15.6% | not timed | not timed | 146.46 ± 0.3% | 658.48 ± 29.8% | not timed | not timed | 619.41 ± 3.1% | | 0.96 | 4.05 | 0.90 |
| unicode/compile/negated-class-matches-codepoint | 1 | 308.96 ± 4.2% | not timed | not timed | 50.77 ± 0.4% | 1232.09 ± 16.7% | not timed | not timed | 309.52 ± 3.4% | | 1.00 | 6.09 | 0.25 |
| wild/bibleref/compile | 3 | 5.76 ± 1.7% | not timed | not timed | 1.91 ± 0.7% | 30.40 ± 4.2% | not timed | not timed | 5.76 ± 2.2% | | 1.00 | 3.01 | 0.19 |
| wild/url/compile | 1 | 0.48 ± 13.5% | not timed | not timed | 0.14 ± 0.5% | 0.45 ± 5.1% | not timed | not timed | 0.55 ± 15.7% | | 0.88 | 3.36 | 1.06 |

