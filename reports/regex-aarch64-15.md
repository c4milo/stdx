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
| literal: a word | 217 | 18467.54 ± 3.3% | 10684.52 ± 0.4% | 29.00 ± 0.8% | 17577.18 ± 3.6% | 8831.41 ± 8.5% | 17.30 ± 0.3% | 86.67 ± 0.3% | 18583.95 ± 2.9% | 1.73 | 0.99 | 1.05 | 2.09 |
| literal: a word that is not there | 0 | 20509.01 ± 3.1% | 9798.58 ± 1.0% | 29.05 ± 0.2% | 18766.76 ± 2.4% | 26120.91 ± 4.1% | 17.12 ± 0.1% | 83.15 ± 0.1% | 20454.55 ± 1.7% | 2.09 | 1.00 | 1.09 | 0.79 |
| literal: one of four words | 661 | 6371.74 ± 1.0% | 1777.75 ± 0.4% | 15.54 ± 0.2% | 3942.09 ± 0.3% | 21.90 ± 0.3% | 5.41 ± 0.1% | 6.74 ± 0.3% | 6383.77 ± 0.9% | 3.58 | 1.00 | 1.62 | 290.95 |
| literal: a word in any case | 217 | 14120.15 ± 0.6% | 1911.47 ± 0.3% | 21.86 ± 0.3% | 3963.66 ± 0.2% | 37.98 ± 0.8% | refused | differs | 14137.39 ± 0.8% | 7.39 | 1.00 | 3.56 | 371.82 |
| literal: an href attribute | 33 | 15427.48 ± 0.7% | 617.73 ± 0.2% | 26.94 ± 0.3% | 16647.48 ± 3.7% | 2251.53 ± 8.8% | 13.03 ± 0.2% | 76.05 ± 0.2% | 15501.37 ± 1.0% | 24.97 | 1.00 | 0.93 | 6.85 |
| literal: a word, second text | 123 | 19677.85 ± 5.6% | 4575.29 ± 0.4% | 28.54 ± 0.6% | 17762.28 ± 3.2% | 7528.58 ± 3.1% | 20.14 ± 0.2% | 71.21 ± 0.3% | 19414.78 ± 3.2% | 4.30 | 1.01 | 1.11 | 2.61 |
| class: two capitalized words | 1331 | 1155.09 ± 0.3% | 608.88 ± 0.1% | 27.02 ± 0.3% | 586.23 ± 0.0% | 40.60 ± 8.1% | 14.71 ± 0.4% | 69.19 ± 0.3% | 1157.95 ± 0.1% | 1.90 | 1.00 | 1.97 | 28.45 |
| class: a word that ends in ing | 3399 | 580.67 ± 0.1% | 580.31 ± 0.7% | 18.65 ± 0.2% | 548.03 ± 0.1% | 29.66 ± 9.3% | 8.16 ± 0.2% | 18.43 ± 0.5% | 581.55 ± 0.2% | 1.00 | 1.00 | 1.06 | 19.58 |
| class: a word in capitals | 2332 | 1533.13 ± 0.5% | 611.36 ± 0.1% | 28.50 ± 0.4% | 572.53 ± 0.2% | 43.57 ± 0.1% | 17.16 ± 0.1% | 84.15 ± 0.3% | 1536.40 ± 0.3% | 2.51 | 1.00 | 2.68 | 35.19 |
| class: a number | 8288 | 2610.76 ± 0.3% | 839.62 ± 0.3% | 28.21 ± 0.6% | 1723.19 ± 0.4% | 40.21 ± 16.0% | 0.55 ± 0.7% | 57.67 ± 0.4% | 2620.44 ± 0.8% | 3.11 | 1.00 | 1.52 | 64.92 |
| class: two capitalized words, second text | 5359 | 525.79 ± 0.4% | 531.59 ± 0.1% | 24.45 ± 0.2% | 485.68 ± 0.1% | 32.84 ± 7.8% | 17.07 ± 0.2% | 64.36 ± 0.1% | 524.27 ± 0.3% | 0.99 | 1.00 | 1.08 | 16.01 |
| other: a word between two words | 6104 | 746.35 ± 0.4% | 602.05 ± 0.2% | 24.33 ± 0.7% | 735.30 ± 0.4% | 109.09 ± 19.4% | 11.15 ± 0.5% | 70.30 ± 0.2% | 780.08 ± 0.3% | 1.24 | 0.96 | 1.02 | 6.84 |
| other: a number before a unit, second text | 1481 | 6164.57 ± 1.1% | 1142.12 ± 0.1% | 27.30 ± 0.5% | 5504.39 ± 1.2% | 40.75 ± 10.9% | 18.07 ± 0.2% | 67.56 ± 0.3% | 6176.21 ± 1.2% | 5.40 | 1.00 | 1.12 | 151.29 |
| other: a heading's start tag | 110 | 13774.18 ± 1.8% | 748.62 ± 0.2% | 28.06 ± 0.2% | 1709.13 ± 0.4% | 1583.21 ± 6.0% | 16.20 ± 0.3% | 89.95 ± 0.3% | 13863.94 ± 3.4% | 18.40 | 0.99 | 8.06 | 8.70 |
| other: a whole word | 217 | 15927.21 ± 1.1% | 608.40 ± 0.2% | 29.09 ± 0.5% | 14474.25 ± 2.1% | 49.40 ± 0.3% | 13.29 ± 0.1% | 56.62 ± 0.4% | 15965.53 ± 0.9% | 26.18 | 1.00 | 1.10 | 322.39 |
| other: a line's first word, second text | 3716 | 2566.39 ± 0.2% | 598.03 ± 0.1% | 30.87 ± 0.5% | 1724.91 ± 0.6% | 62.28 ± 6.9% | refused | refused | 2573.02 ± 1.2% | 4.29 | 1.00 | 1.49 | 41.21 |
| other: fourteen octets before an x | 87 | 21549.75 ± 2.0% | 215.64 ± 0.7% | 7.54 ± 0.2% | 4013.07 ± 1.1% | 10.65 ± 0.1% | differs | 17.90 ± 0.3% | 21152.25 ± 7.6% | 99.94 | 1.02 | 5.37 | 2023.25 |
| other: a Greek word | 21815 | 530.30 ± 0.4% | 420.58 ± 0.1% | 38.82 ± 0.2% | 289.63 ± 0.2% | 47.64 ± 12.8% | differs | refused | 531.94 ± 0.4% | 1.26 | 1.00 | 1.83 | 11.13 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.70 ± 0.3% | 29.65 ± 0.1% | 1.01 ± 0.4% | 19.60 ± 0.4% | 2.75 ± 0.6% | differs | 4.03 ± 0.2% | 29.62 ± 0.3% | 1.00 | 1.00 | 1.52 | 10.81 |
| a UUID | 32895 | 24.25 ± 0.3% | 24.18 ± 0.5% | 0.83 ± 0.2% | 15.25 ± 0.6% | 3.12 ± 0.0% | 0.73 ± 0.4% | 3.65 ± 0.5% | 24.19 ± 0.1% | 1.00 | 1.00 | 1.59 | 7.78 |
| an IPv4 address | 33176 | 39.05 ± 0.2% | 39.16 ± 0.2% | 2.31 ± 0.1% | 29.40 ± 0.2% | 6.65 ± 0.2% | differs | 4.15 ± 0.2% | 39.11 ± 0.6% | 1.00 | 1.00 | 1.33 | 5.88 |
| a date and time | 32954 | 34.28 ± 0.3% | 34.05 ± 0.1% | 1.61 ± 0.3% | 21.38 ± 0.9% | 7.05 ± 0.3% | 1.25 ± 0.2% | 7.15 ± 0.6% | 34.08 ± 0.1% | 1.01 | 1.01 | 1.60 | 4.86 |
| a field path | 32606 | 32.95 ± 0.1% | 32.95 ± 0.2% | 1.15 ± 0.3% | 23.16 ± 0.4% | 3.48 ± 1.1% | differs | 2.96 ± 0.3% | 32.95 ± 0.2% | 1.00 | 1.00 | 1.42 | 9.46 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.05 ± 0.1% | 10.94 ± 0.2% | 11.04 ± 0.3% | 11.88 ± 0.1% | 4.99 ± 2.5% | 0.94 ± 0.4% | none | 11.00 ± 0.2% | 1.01 | 1.00 | 0.93 | 2.22 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 227.95 ± 0.4% | 228.02 ± 0.2% | 270.79 ± 0.2% | 88.56 ± 4.3% | 219.77 ± 0.5% | 474.46 ± 1.5% | 3829.85 ± 1.0% | 228.10 ± 0.2% | 1.00 | 1.00 | 2.57 | 1.04 |
| a UUID | 62 | 157.97 ± 0.3% | 157.77 ± 0.3% | 177.04 ± 0.2% | 46.75 ± 0.4% | 98.05 ± 1.9% | 184.91 ± 1.8% | 4362.38 ± 0.6% | 157.98 ± 0.1% | 1.00 | 1.00 | 3.38 | 1.61 |
| an IPv4 address | 29 | 410.73 ± 0.3% | 410.84 ± 0.4% | 571.98 ± 0.4% | 77.90 ± 0.3% | 130.51 ± 0.4% | 301.97 ± 0.5% | 7671.41 ± 0.4% | 410.31 ± 0.3% | 1.00 | 1.00 | 5.27 | 3.15 |
| a date and time | 56 | 281.57 ± 0.3% | 281.46 ± 0.3% | 346.68 ± 0.4% | 73.11 ± 0.3% | 136.26 ± 1.3% | 329.63 ± 1.1% | 4916.40 ± 0.6% | 281.85 ± 0.2% | 1.00 | 1.00 | 3.85 | 2.07 |
| a field path | 39 | 232.40 ± 0.2% | 232.83 ± 0.4% | 276.53 ± 0.5% | 81.27 ± 0.7% | 204.64 ± 0.6% | 494.92 ± 1.9% | 4910.16 ± 1.1% | 232.99 ± 0.3% | 1.00 | 1.00 | 2.86 | 1.14 |
| literal: a word | 7 | 564.36 ± 0.4% | 606.07 ± 0.4% | 1032.85 ± 0.6% | 512.20 ± 0.4% | 631.86 ± 1.4% | 941.38 ± 0.2% | 31044.70 ± 0.1% | 563.87 ± 0.4% | 0.93 | 1.00 | 1.10 | 0.89 |
| literal: a word that is not there | 8 | 537.45 ± 0.4% | 577.80 ± 0.1% | 963.88 ± 0.0% | 464.42 ± 0.6% | 605.49 ± 0.6% | 890.74 ± 0.6% | 29388.94 ± 0.1% | 537.17 ± 0.7% | 0.93 | 1.00 | 1.16 | 0.89 |
| literal: one of four words | 26 | 231.89 ± 0.4% | 351.95 ± 0.5% | 464.11 ± 1.4% | 49.99 ± 0.5% | 243.41 ± 0.9% | 368.94 ± 2.9% | 15993.05 ± 0.2% | 232.48 ± 0.1% | 0.66 | 1.00 | 4.64 | 0.95 |
| literal: a word in any case | 11 | 427.91 ± 0.5% | 455.91 ± 0.2% | 658.43 ± 0.4% | 15.64 ± 0.4% | 651.20 ± 1.0% | refused | 23582.37 ± 0.4% | 427.92 ± 0.2% | 0.94 | 1.00 | 27.36 | 0.66 |
| literal: an href attribute | 12 | 299.32 ± 0.3% | 308.27 ± 0.4% | 391.63 ± 0.6% | 45.55 ± 0.9% | 498.17 ± 1.1% | 774.14 ± 0.4% | 22023.85 ± 0.3% | 299.96 ± 0.4% | 0.97 | 1.00 | 6.57 | 0.60 |
| literal: a word, second text | 10 | 492.09 ± 0.4% | 534.85 ± 0.5% | 850.65 ± 0.5% | 420.95 ± 0.8% | 537.16 ± 1.5% | 802.59 ± 0.4% | 27568.70 ± 0.2% | 492.28 ± 0.5% | 0.92 | 1.00 | 1.17 | 0.92 |
| class: two capitalized words | 23 | 431.47 ± 0.2% | 456.71 ± 0.2% | 663.12 ± 0.4% | 101.22 ± 0.1% | 504.73 ± 1.1% | 753.48 ± 0.8% | 6509.74 ± 0.8% | 431.08 ± 0.3% | 0.94 | 1.00 | 4.26 | 0.85 |
| class: a word that ends in ing | 9 | 533.20 ± 0.3% | 589.88 ± 0.3% | 1006.61 ± 0.1% | 132.40 ± 0.4% | 762.60 ± 1.4% | 1112.95 ± 0.8% | 16173.00 ± 0.2% | 532.92 ± 0.1% | 0.90 | 1.00 | 4.03 | 0.70 |
| class: a word in capitals | 16 | 505.53 ± 0.1% | 541.35 ± 0.4% | 868.95 ± 0.1% | 136.42 ± 1.1% | 757.26 ± 0.7% | 1015.94 ± 0.8% | 8571.88 ± 1.3% | 505.30 ± 0.3% | 0.93 | 1.00 | 3.71 | 0.67 |
| class: a number | 6 | 638.13 ± 0.2% | 696.13 ± 0.4% | 1319.48 ± 0.1% | 41.57 ± 1.0% | 1403.50 ± 1.4% | 1861.49 ± 1.1% | 23101.77 ± 0.1% | 637.94 ± 0.5% | 0.92 | 1.00 | 15.35 | 0.45 |
| class: two capitalized words, second text | 23 | 431.63 ± 0.7% | 456.70 ± 0.5% | 662.30 ± 0.3% | 103.32 ± 0.6% | 508.67 ± 2.0% | 760.47 ± 0.5% | 6498.35 ± 0.7% | 431.64 ± 0.2% | 0.95 | 1.00 | 4.18 | 0.85 |
| other: a word between two words | 13 | 487.78 ± 0.2% | 504.60 ± 0.1% | 768.46 ± 0.4% | 133.99 ± 0.3% | 501.74 ± 1.5% | 815.53 ± 0.4% | 14911.37 ± 0.2% | 487.83 ± 0.5% | 0.97 | 1.00 | 3.64 | 0.97 |
| other: a number before a unit, second text | 15 | 396.99 ± 0.6% | 433.58 ± 0.5% | 624.14 ± 0.7% | 39.69 ± 0.7% | 634.13 ± 0.5% | 891.35 ± 0.8% | 15419.94 ± 0.4% | 397.04 ± 0.2% | 0.92 | 1.00 | 10.00 | 0.63 |
| other: a heading's start tag | 13 | 318.12 ± 0.8% | 322.69 ± 0.7% | 414.63 ± 0.8% | 44.04 ± 0.7% | 633.42 ± 9.2% | 861.22 ± 0.4% | 18458.76 ± 0.3% | 318.78 ± 0.5% | 0.99 | 1.00 | 7.22 | 0.50 |
| other: a whole word | 11 | 512.63 ± 0.4% | 543.00 ± 0.3% | 864.54 ± 0.1% | 118.50 ± 0.6% | 570.50 ± 1.3% | 832.25 ± 0.9% | 27348.18 ± 0.4% | 512.59 ± 0.4% | 0.94 | 1.00 | 4.33 | 0.90 |
| other: a line's first word, second text | 17 | 500.69 ± 0.5% | 530.62 ± 0.4% | 842.60 ± 0.7% | 131.23 ± 0.1% | 706.49 ± 4.4% | refused | refused | 501.80 ± 0.6% | 0.94 | 1.00 | 3.82 | 0.71 |
| other: fourteen octets before an x | 16 | 102.10 ± 0.6% | 145.45 ± 0.5% | 165.06 ± 1.0% | 15.09 ± 0.1% | 454.48 ± 0.9% | 417.91 ± 0.4% | 12932.28 ± 0.2% | 102.11 ± 0.5% | 0.70 | 1.00 | 6.77 | 0.22 |
| other: a Greek word | 8 | 455.47 ± 0.3% | 592.98 ± 0.2% | 1035.02 ± 0.3% | 58.99 ± 2.2% | 1387.02 ± 1.0% | 1818.27 ± 0.8% | refused | 455.02 ± 0.3% | 0.77 | 1.00 | 7.72 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17065.09 ± 1.9% | not timed | not timed | 15999.76 ± 1.6% | 1928.79 ± 20.0% | not timed | not timed | 17063.09 ± 0.6% | | 1.00 | 1.07 | 8.85 |
| 01-literal/sherlock-casei-en | 522 | 11824.88 ± 2.9% | not timed | not timed | 3596.72 ± 0.2% | 32.52 ± 9.6% | not timed | not timed | 11800.62 ± 2.5% | | 1.00 | 3.29 | 363.65 |
| 01-literal/sherlock-ru | 724 | 17979.07 ± 0.6% | not timed | not timed | 17121.61 ± 1.3% | 1409.32 ± 24.2% | not timed | not timed | 18017.91 ± 1.6% | | 1.00 | 1.05 | 12.76 |
| 01-literal/sherlock-casei-ru | 746 | 6157.16 ± 0.4% | not timed | not timed | 3334.59 ± 0.1% | 31.63 ± 0.5% | not timed | not timed | 6162.87 ± 0.3% | | 1.00 | 1.85 | 194.64 |
| 01-literal/sherlock-zh | 30 | 18434.17 ± 0.1% | not timed | not timed | 18657.20 ± 1.1% | 2610.84 ± 8.3% | not timed | not timed | 18412.03 ± 0.5% | | 1.00 | 0.99 | 7.06 |
| 02-literal-alternate/sherlock-en | 714 | 6095.77 ± 0.3% | not timed | not timed | 3939.00 ± 0.2% | 16.61 ± 0.2% | not timed | not timed | 6117.57 ± 0.6% | | 1.00 | 1.55 | 366.89 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1971.03 ± 1.6% | not timed | not timed | 697.50 ± 0.4% | 11.12 ± 0.4% | not timed | not timed | 1970.79 ± 1.0% | | 1.00 | 2.83 | 177.18 |
| 02-literal-alternate/sherlock-ru | 899 | 5549.93 ± 0.1% | not timed | not timed | 3249.09 ± 0.2% | 22.61 ± 0.2% | not timed | not timed | 5541.25 ± 0.1% | | 1.00 | 1.71 | 245.51 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2050.42 ± 0.6% | not timed | not timed | 1222.53 ± 0.2% | 9.14 ± 4.7% | not timed | not timed | 2048.40 ± 0.5% | | 1.00 | 1.68 | 224.34 |
| 02-literal-alternate/sherlock-zh | 207 | 7313.80 ± 0.8% | not timed | not timed | 4156.65 ± 0.3% | 31.45 ± 0.1% | not timed | not timed | 7316.17 ± 0.2% | | 1.00 | 1.76 | 232.52 |
| 03-date/ascii | 111817 | 132.55 ± 0.7% | not timed | not timed | 95.58 ± 0.1% | 0.20 ± 1.6% | not timed | not timed | 132.66 ± 0.6% | | 1.00 | 1.39 | 655.00 |
| 04-ruff-noqa/real | 84 | 441.20 ± 0.3% | not timed | not timed | 468.89 ± 0.3% | 19.56 ± 1.4% | not timed | not timed | 441.86 ± 0.3% | | 1.00 | 0.94 | 22.56 |
| 04-ruff-noqa/tweaked | 44 | 833.63 ± 0.2% | not timed | not timed | 466.54 ± 0.1% | 366.34 ± 0.4% | not timed | not timed | 832.16 ± 0.1% | | 1.00 | 1.79 | 2.28 |
| 05-lexer-veryl/single | 124800 | 5.20 ± 2.8% | not timed | not timed | 5.32 ± 0.6% | 0.21 ± 3.6% | not timed | not timed | 5.32 ± 0.7% | | 0.98 | 0.98 | 25.14 |
| 06-cloud-flare-redos/original | 107 | 445.20 ± 0.1% | not timed | not timed | 217.56 ± 0.1% | 24.94 ± 0.2% | not timed | not timed | 444.98 ± 0.3% | | 1.00 | 2.05 | 17.85 |
| 06-cloud-flare-redos/simplified-short | 102 | 447.04 ± 0.3% | not timed | not timed | 226.43 ± 0.4% | 26.78 ± 0.1% | not timed | not timed | 445.99 ± 0.1% | | 1.00 | 1.97 | 16.69 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.87 ± 0.2% | not timed | not timed | 255.18 ± 0.3% | 28.85 ± 0.1% | not timed | not timed | 627.94 ± 0.2% | | 1.00 | 2.46 | 21.76 |
| 07-unicode-character-data/parse-line | 558784 | 235.58 ± 0.7% | not timed | not timed | 178.10 ± 0.1% | 41.56 ± 5.9% | not timed | not timed | 235.74 ± 2.0% | | 1.00 | 1.32 | 5.67 |
| 08-words/all-english | 56691 | 125.47 ± 0.5% | not timed | not timed | 82.82 ± 0.1% | 12.78 ± 12.6% | not timed | not timed | 125.89 ± 0.8% | | 1.00 | 1.51 | 9.82 |
| 08-words/long-english | 839 | 622.08 ± 0.5% | not timed | not timed | 596.27 ± 0.1% | 32.72 ± 0.2% | not timed | not timed | 623.70 ± 0.2% | | 1.00 | 1.04 | 19.01 |
| 09-aws-keys/full | 0 | 989.37 ± 0.9% | not timed | not timed | 478.67 ± 0.2% | 64.50 ± 0.7% | not timed | not timed | 989.54 ± 0.1% | | 1.00 | 2.07 | 15.34 |
| 09-aws-keys/quick | 0 | 963.74 ± 0.1% | not timed | not timed | 994.81 ± 0.3% | 417.91 ± 0.6% | not timed | not timed | 964.54 ± 0.2% | | 1.00 | 0.97 | 2.31 |
| 10-bounded-repeat/letters-en | 1833 | 587.43 ± 2.6% | not timed | not timed | 516.41 ± 0.4% | 19.54 ± 0.3% | not timed | not timed | 591.98 ± 3.4% | | 0.99 | 1.14 | 30.06 |
| 10-bounded-repeat/letters-ru | 3475 | 504.36 ± 2.0% | not timed | not timed | 479.23 ± 0.5% | 22.03 ± 10.1% | not timed | not timed | 506.99 ± 1.0% | | 0.99 | 1.05 | 22.89 |
| 10-bounded-repeat/context | 53 | 107.06 ± 2.2% | not timed | not timed | 66.24 ± 0.7% | 19.83 ± 0.2% | not timed | not timed | 106.89 ± 1.6% | | 1.00 | 1.62 | 5.40 |
| 10-bounded-repeat/capitals | 11 | 635.07 ± 8.3% | not timed | not timed | 618.28 ± 0.2% | 36.51 ± 0.1% | not timed | not timed | 636.40 ± 8.4% | | 1.00 | 1.03 | 17.40 |
| 11-unstructured-to-json/extract | 600 | 89.74 ± 0.8% | not timed | not timed | 76.74 ± 0.2% | 48.90 ± 0.4% | not timed | not timed | 90.02 ± 0.3% | | 1.00 | 1.17 | 1.84 |
| 12-dictionary/single | 1 | 561.01 ± 1.6% | not timed | not timed | 562.17 ± 0.1% | 0.41 ± 0.1% | not timed | not timed | 560.53 ± 1.7% | | 1.00 | 1.00 | 1379.36 |
| 14-quadratic/1x | 100 | 22.57 ± 1.0% | not timed | not timed | 8.65 ± 0.8% | 0.98 ± 3.2% | not timed | not timed | 22.56 ± 1.5% | | 1.00 | 2.61 | 23.03 |
| 14-quadratic/2x | 200 | 20.00 ± 0.9% | not timed | not timed | 5.57 ± 0.2% | 0.53 ± 1.7% | not timed | not timed | 19.98 ± 0.6% | | 1.00 | 3.59 | 37.44 |
| 14-quadratic/10x | 1000 | 12.43 ± 0.4% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.5% | not timed | not timed | 12.41 ± 0.4% | | 1.00 | 10.24 | 107.44 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.09 ± 1.0% | not timed | not timed | 0.34 ± 0.6% | 0.54 ± 5.4% | not timed | not timed | 1.09 ± 2.5% | | 1.00 | 3.17 | 2.03 |
| 04-ruff-noqa/compile-real | 1 | 105.10 ± 0.6% | not timed | not timed | 13.85 ± 0.4% | 141.07 ± 2.0% | not timed | not timed | 105.19 ± 1.4% | | 1.00 | 7.59 | 0.74 |
| 05-lexer-veryl/compile-single | 1 | 14.39 ± 1.6% | not timed | not timed | 2.53 ± 0.7% | 6.47 ± 1.2% | not timed | not timed | 14.43 ± 1.3% | | 1.00 | 5.68 | 2.22 |
| 07-unicode-character-data/compile | 1 | 116.08 ± 0.4% | not timed | not timed | 26.21 ± 0.1% | 35.92 ± 3.4% | not timed | not timed | 116.47 ± 0.4% | | 1.00 | 4.43 | 3.23 |
| 09-aws-keys/compile-full | 1 | 53.68 ± 1.5% | not timed | not timed | 8.27 ± 0.3% | 23.24 ± 1.4% | not timed | not timed | 53.60 ± 0.2% | | 1.00 | 6.49 | 2.31 |
| 09-aws-keys/compile-quick | 1 | 186.08 ± 1.0% | not timed | not timed | 47.31 ± 0.2% | 134.01 ± 2.0% | not timed | not timed | 186.62 ± 1.4% | | 1.00 | 3.93 | 1.39 |
| 10-bounded-repeat/compile-context | 1 | 63.03 ± 0.9% | not timed | not timed | 11.13 ± 0.2% | 15.77 ± 2.6% | not timed | not timed | 62.97 ± 1.3% | | 1.00 | 5.66 | 4.00 |
| 10-bounded-repeat/compile-capitals | 1 | 77.61 ± 1.7% | not timed | not timed | 8.05 ± 0.5% | 23.53 ± 0.9% | not timed | not timed | 77.59 ± 0.8% | | 1.00 | 9.64 | 3.30 |
| 11-unstructured-to-json/compile | 1 | 179.19 ± 1.2% | not timed | not timed | 41.10 ± 1.1% | 68.10 ± 2.6% | not timed | not timed | 180.00 ± 1.3% | | 1.00 | 4.36 | 2.63 |
| 12-dictionary/compile-single | 1 | 0.34 ± 2.0% | not timed | not timed | 0.07 ± 45.0% | 0.10 ± 7.3% | not timed | not timed | 0.34 ± 1.5% | | 1.00 | 4.96 | 3.57 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.58 ± 0.4% | not timed | not timed | 6.59 ± 0.2% | 0.59 ± 24.4% | not timed | not timed | 7.70 ± 0.4% | | 0.99 | 1.15 | 12.87 |
| dictionary/search/english-10 | 690 | 427.11 ± 6.3% | not timed | not timed | 166.34 ± 0.9% | 0.00 ± 0.4% | not timed | not timed | 431.98 ± 6.9% | | 0.99 | 2.57 | 164534.71 |
| dictionary/search/english-15 | 15 | 564.68 ± 1.4% | not timed | not timed | 559.79 ± 0.1% | 0.37 ± 0.2% | not timed | not timed | 566.44 ± 1.4% | | 1.00 | 1.01 | 1536.32 |
| folly/awyer-inn-busted | 1 | 21573.57 ± 0.2% | not timed | not timed | 142.96 ± 0.1% | 43.83 ± 0.3% | not timed | not timed | 21568.39 ± 0.1% | | 1.00 | 150.90 | 492.25 |
| folly/literal-never-match-rare | 0 | 21067.61 ± 0.3% | not timed | not timed | 19886.67 ± 0.4% | 40860.28 ± 0.6% | not timed | not timed | 21105.07 ± 0.4% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12933.18 ± 3.4% | not timed | not timed | 19828.52 ± 0.6% | 2194.34 ± 0.9% | not timed | not timed | 12968.56 ± 3.3% | | 1.00 | 0.65 | 5.89 |
| folly/literal-never-match-tricksy | 1 | 8893.31 ± 0.5% | not timed | not timed | 4405.92 ± 0.3% | 3053.35 ± 0.2% | not timed | not timed | 8889.99 ± 0.2% | | 1.00 | 2.02 | 2.91 |
| grep/every-line | 239963 | 1299.75 ± 0.7% | not timed | not timed | 959.81 ± 1.7% | 374.01 ± 21.7% | not timed | not timed | 1306.00 ± 0.7% | | 1.00 | 1.35 | 3.48 |
| grep/long-words-ascii | 5073 | 525.92 ± 0.1% | not timed | not timed | 469.94 ± 0.2% | 46.20 ± 7.8% | not timed | not timed | 526.23 ± 0.3% | | 1.00 | 1.12 | 11.38 |
| imported/leipzig/twain | 811 | 18831.45 ± 2.0% | not timed | not timed | 19501.27 ± 1.1% | 11874.17 ± 10.2% | not timed | not timed | 18993.56 ± 0.9% | | 0.99 | 0.97 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9665.20 ± 1.5% | not timed | not timed | 4249.94 ± 0.4% | 37.76 ± 0.3% | not timed | not timed | 9785.31 ± 1.4% | | 0.99 | 2.27 | 255.95 |
| imported/leipzig/shing | 1540 | 14409.52 ± 2.9% | not timed | not timed | 13501.89 ± 0.3% | 34.07 ± 0.2% | not timed | not timed | 14739.24 ± 3.0% | | 0.98 | 1.07 | 422.89 |
| imported/leipzig/huck-saw | 262 | 8300.91 ± 2.5% | not timed | not timed | 5608.43 ± 0.1% | 31.74 ± 0.2% | not timed | not timed | 8462.76 ± 2.6% | | 0.98 | 1.48 | 261.55 |
| imported/leipzig/word-ending-nn | 262 | 604.39 ± 0.3% | not timed | not timed | 617.56 ± 0.2% | 24.78 ± 0.4% | not timed | not timed | 605.65 ± 0.4% | | 1.00 | 0.98 | 24.39 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10139.59 ± 0.6% | not timed | not timed | 4503.10 ± 0.7% | 11.52 ± 0.5% | not timed | not timed | 10166.96 ± 1.0% | | 1.00 | 2.25 | 880.34 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7844.05 ± 2.5% | not timed | not timed | 5490.64 ± 0.1% | 16.90 ± 0.2% | not timed | not timed | 7955.43 ± 1.8% | | 0.99 | 1.43 | 464.22 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4181.75 ± 0.8% | not timed | not timed | 421.02 ± 0.7% | 11.10 ± 0.0% | not timed | not timed | 4189.55 ± 0.7% | | 1.00 | 9.93 | 376.83 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7376.60 ± 2.8% | not timed | not timed | 613.27 ± 0.6% | 11.13 ± 0.2% | not timed | not timed | 7398.44 ± 3.3% | | 1.00 | 12.03 | 663.03 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7145.48 ± 2.9% | not timed | not timed | 615.13 ± 0.2% | 9.73 ± 0.0% | not timed | not timed | 7229.63 ± 2.3% | | 0.99 | 11.62 | 734.64 |
| imported/leipzig/tom-river | 2 | 6506.50 ± 2.1% | not timed | not timed | 5154.66 ± 0.1% | 31.08 ± 0.0% | not timed | not timed | 6574.95 ± 1.8% | | 0.99 | 1.26 | 209.36 |
| imported/leipzig/ing | 78424 | 602.37 ± 0.5% | not timed | not timed | 571.12 ± 0.1% | 28.11 ± 3.3% | not timed | not timed | 603.89 ± 0.8% | | 1.00 | 1.05 | 21.43 |
| imported/leipzig/ing-whitespace | 55248 | 1924.89 ± 1.0% | not timed | not timed | 2088.48 ± 0.2% | 20.57 ± 2.9% | not timed | not timed | 1935.87 ± 0.5% | | 0.99 | 0.92 | 93.57 |
| imported/leipzig/awyer-inn | 209 | 6360.49 ± 1.0% | not timed | not timed | 4282.56 ± 0.1% | 22.70 ± 0.1% | not timed | not timed | 6397.60 ± 1.3% | | 0.99 | 1.49 | 280.21 |
| imported/leipzig/quotes-bounded | 8886 | 2402.40 ± 4.1% | not timed | not timed | 3033.25 ± 0.2% | 38.19 ± 0.1% | not timed | not timed | 2420.60 ± 0.9% | | 0.99 | 0.79 | 62.91 |
| imported/leipzig/non-ascii-alternate | 2 | 12895.26 ± 1.8% | not timed | not timed | 5669.30 ± 0.1% | 50.85 ± 0.1% | not timed | not timed | 13067.12 ± 2.0% | | 0.99 | 2.27 | 253.61 |
| imported/leipzig/math-symbols | 69 | 1979.90 ± 1.3% | not timed | not timed | 614.58 ± 0.1% | 36.55 ± 0.3% | not timed | not timed | 1979.97 ± 1.1% | | 1.00 | 3.22 | 54.16 |
| imported/leipzig/bounded-strings-ending-z | 0 | 564.75 ± 0.9% | not timed | not timed | 616.34 ± 0.0% | 22.52 ± 0.1% | not timed | not timed | 563.72 ± 0.7% | | 1.00 | 0.92 | 25.08 |
| imported/lh3lh3-reb/uri | 17549 | 911.47 ± 0.3% | not timed | not timed | 1082.84 ± 0.1% | 27.86 ± 2.3% | not timed | not timed | 912.94 ± 0.2% | | 1.00 | 0.84 | 32.71 |
| imported/lh3lh3-reb/email | 15057 | 1315.26 ± 0.2% | not timed | not timed | 1172.16 ± 0.2% | 30.79 ± 2.4% | not timed | not timed | 1317.14 ± 0.1% | | 1.00 | 1.12 | 42.72 |
| imported/lh3lh3-reb/date | 668 | 1096.57 ± 0.2% | not timed | not timed | 1044.70 ± 0.2% | 51.13 ± 3.9% | not timed | not timed | 1098.07 ± 0.3% | | 1.00 | 1.05 | 21.45 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 655.83 ± 0.1% | not timed | not timed | 423.74 ± 0.2% | 15.79 ± 1.1% | not timed | not timed | 654.25 ± 0.0% | | 1.00 | 1.55 | 41.55 |
| imported/mariomka/email | 92 | 23504.87 ± 1.0% | not timed | not timed | 29404.28 ± 0.6% | 32.84 ± 0.1% | not timed | not timed | 23496.75 ± 1.2% | | 1.00 | 0.80 | 715.66 |
| imported/mariomka/uri | 5301 | 5575.74 ± 0.7% | not timed | not timed | 6000.25 ± 0.2% | 32.81 ± 0.1% | not timed | not timed | 5624.41 ± 1.0% | | 0.99 | 0.93 | 169.96 |
| imported/mariomka/ip | 5 | 2584.05 ± 2.8% | not timed | not timed | 2954.50 ± 0.1% | 21.10 ± 0.1% | not timed | not timed | 2579.59 ± 3.0% | | 1.00 | 0.87 | 122.49 |
| imported/rsc/no-exponential | 0 | 598.16 ± 0.1% | not timed | not timed | 321.85 ± 0.2% | 23.72 ± 0.1% | not timed | not timed | 598.27 ± 0.1% | | 1.00 | 1.86 | 25.22 |
| imported/rsc/literal | 1 | 2369.22 ± 1.8% | not timed | not timed | 1502.01 ± 4.8% | 185.73 ± 16.4% | not timed | not timed | 2377.75 ± 5.2% | | 1.00 | 1.58 | 12.76 |
| imported/rsc/not-literal | 2 | 885.76 ± 0.3% | not timed | not timed | 726.14 ± 0.7% | 45.89 ± 9.1% | not timed | not timed | 886.67 ± 2.3% | | 1.00 | 1.22 | 19.30 |
| imported/rsc/match-class | 1 | 1739.33 ± 2.7% | not timed | not timed | 1538.96 ± 0.4% | 58.21 ± 6.5% | not timed | not timed | 1745.14 ± 0.3% | | 1.00 | 1.13 | 29.88 |
| imported/rsc/match-class-in-range | 1 | 1738.92 ± 0.2% | not timed | not timed | 2336.92 ± 5.8% | 59.89 ± 8.0% | not timed | not timed | 1740.64 ± 0.2% | | 1.00 | 0.74 | 29.03 |
| imported/rsc/match-class-unicode | 1 | 558.03 ± 1.9% | not timed | not timed | 513.26 ± 0.0% | 72.40 ± 7.6% | not timed | not timed | 558.10 ± 0.2% | | 1.00 | 1.09 | 7.71 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1434.93 ± 0.2% | not timed | not timed | 955.00 ± 0.1% | 228.56 ± 0.3% | not timed | not timed | 1436.61 ± 0.2% | | 1.00 | 1.50 | 6.28 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21474.31 ± 0.2% | not timed | not timed | 14180.10 ± 0.3% | 3418.67 ± 0.7% | not timed | not timed | 21532.42 ± 0.1% | | 1.00 | 1.51 | 6.28 |
| imported/rsc/anchored-literal-short-match | 4 | 716.18 ± 1.2% | not timed | not timed | 489.76 ± 0.2% | 86.37 ± 7.9% | not timed | not timed | 719.07 ± 1.8% | | 1.00 | 1.46 | 8.29 |
| imported/rsc/anchored-literal-long-match | 4 | 10743.91 ± 1.5% | not timed | not timed | 7201.84 ± 0.5% | 1226.90 ± 2.8% | not timed | not timed | 10795.30 ± 1.1% | | 1.00 | 1.49 | 8.76 |
| imported/rsc/one-pass-short | 17 | 412.99 ± 6.3% | not timed | not timed | 214.12 ± 0.5% | 31.50 ± 13.7% | not timed | not timed | 418.61 ± 0.7% | | 0.99 | 1.93 | 13.11 |
| imported/rsc/one-pass-short-not | 17 | 279.64 ± 2.1% | not timed | not timed | 225.25 ± 0.0% | 31.54 ± 11.8% | not timed | not timed | 279.90 ± 8.3% | | 1.00 | 1.24 | 8.87 |
| imported/rsc/one-pass-long-prefix | 26 | 384.55 ± 2.1% | not timed | not timed | 281.34 ± 0.3% | 98.34 ± 13.0% | not timed | not timed | 390.41 ± 2.1% | | 0.98 | 1.37 | 3.91 |
| imported/rsc/one-pass-long-prefix-not | 26 | 386.54 ± 2.5% | not timed | not timed | 278.64 ± 0.3% | 69.18 ± 19.2% | not timed | not timed | 389.46 ± 7.8% | | 0.99 | 1.39 | 5.59 |
| imported/rsc/long-needle1 | 31 | 21867.36 ± 0.1% | not timed | not timed | 20079.19 ± 0.0% | 3.71 ± 0.1% | not timed | not timed | 21874.92 ± 0.1% | | 1.00 | 1.09 | 5891.28 |
| imported/rsc/long-needle2 | 31 | 22099.17 ± 0.1% | not timed | not timed | 216.06 ± 0.2% | 3.71 ± 0.1% | not timed | not timed | 22093.21 ± 0.1% | | 1.00 | 102.28 | 5952.67 |
| imported/rsc/easy0-32 | 26 | 1382.54 ± 5.5% | not timed | not timed | 1539.63 ± 4.5% | 148.62 ± 16.5% | not timed | not timed | 1384.94 ± 0.6% | | 1.00 | 0.90 | 9.30 |
| imported/rsc/easy0-1k | 26 | 12820.56 ± 1.7% | not timed | not timed | 12298.22 ± 0.5% | 2308.69 ± 13.5% | not timed | not timed | 12823.80 ± 0.2% | | 1.00 | 1.04 | 5.55 |
| imported/rsc/easy0-32k | 26 | 22672.80 ± 0.1% | not timed | not timed | 20248.40 ± 0.1% | 18829.78 ± 0.2% | not timed | not timed | 22696.57 ± 0.3% | | 1.00 | 1.12 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21518.56 ± 2.2% | not timed | not timed | 19714.55 ± 1.3% | 36973.13 ± 5.2% | not timed | not timed | 21377.22 ± 2.9% | | 1.01 | 1.09 | 0.58 |
| imported/rsc/easy1-32 | 19 | 802.52 ± 2.4% | not timed | not timed | 635.15 ± 0.3% | 131.52 ± 19.5% | not timed | not timed | 802.01 ± 2.3% | | 1.00 | 1.26 | 6.10 |
| imported/rsc/easy1-1k | 19 | 16444.14 ± 2.7% | not timed | not timed | 12917.30 ± 0.3% | 2493.08 ± 17.7% | not timed | not timed | 16473.49 ± 0.4% | | 1.00 | 1.27 | 6.60 |
| imported/rsc/easy1-32k | 19 | 516053.82 ± 2.5% | not timed | not timed | 403965.72 ± 0.3% | 20511.61 ± 30.6% | not timed | not timed | 517371.70 ± 0.2% | | 1.00 | 1.28 | 25.16 |
| imported/rsc/easy1-1mb | 19 | 16562660.00 ± 0.3% | not timed | not timed | 13007513.66 ± 0.1% | 36655.89 ± 3.1% | not timed | not timed | 16563614.10 ± 0.5% | | 1.00 | 1.27 | 451.84 |
| imported/rsc/medium-32 | 27 | 770.45 ± 7.6% | not timed | not timed | 640.09 ± 0.6% | 69.73 ± 1.4% | not timed | not timed | 767.43 ± 0.3% | | 1.00 | 1.20 | 11.05 |
| imported/rsc/medium-1k | 27 | 13784.01 ± 0.8% | not timed | not timed | 11111.16 ± 0.2% | 72.34 ± 0.1% | not timed | not timed | 13728.09 ± 0.3% | | 1.00 | 1.24 | 190.54 |
| imported/rsc/medium-32k | 27 | 429234.10 ± 1.1% | not timed | not timed | 352456.16 ± 0.2% | 48.88 ± 0.1% | not timed | not timed | 427179.03 ± 0.7% | | 1.00 | 1.22 | 8781.40 |
| imported/rsc/medium-1mb | 27 | 13749131.68 ± 0.8% | not timed | not timed | 11254489.89 ± 0.4% | 48.68 ± 0.1% | not timed | not timed | 13676021.00 ± 0.3% | | 1.01 | 1.22 | 282456.75 |
| imported/rsc/hard-32 | 58 | 415.04 ± 1.9% | not timed | not timed | 365.65 ± 0.1% | 49.78 ± 7.2% | not timed | not timed | 421.66 ± 0.2% | | 0.98 | 1.14 | 8.34 |
| imported/rsc/hard-1k | 27 | 13105.10 ± 0.3% | not timed | not timed | 11529.72 ± 0.3% | 40.82 ± 0.1% | not timed | not timed | 13582.98 ± 0.1% | | 0.96 | 1.14 | 321.03 |
| imported/rsc/hard-32k | 27 | 411383.19 ± 0.3% | not timed | not timed | 360445.08 ± 0.2% | 29.38 ± 0.0% | not timed | not timed | 423622.22 ± 0.4% | | 0.97 | 1.14 | 14004.44 |
| imported/rsc/hard-1mb | 51 | 8287751.92 ± 0.1% | not timed | not timed | 7240049.72 ± 0.1% | 29.41 ± 0.0% | not timed | not timed | 8434757.30 ± 0.1% | | 0.98 | 1.14 | 281777.08 |
| imported/rsc/reallyhard0-32 | 58 | 268.37 ± 2.4% | not timed | not timed | 223.69 ± 0.1% | 49.58 ± 8.5% | not timed | not timed | 270.12 ± 0.5% | | 0.99 | 1.20 | 5.41 |
| imported/rsc/reallyhard0-1k | 27 | 592.43 ± 0.1% | not timed | not timed | 584.32 ± 0.3% | 40.69 ± 0.1% | not timed | not timed | 589.62 ± 0.1% | | 1.00 | 1.01 | 14.56 |
| imported/rsc/reallyhard0-32k | 27 | 609.38 ± 0.1% | not timed | not timed | 616.46 ± 0.0% | 29.40 ± 0.2% | not timed | not timed | 606.90 ± 0.3% | | 1.00 | 0.99 | 20.72 |
| imported/rsc/reallyhard0-1mb | 51 | 557.59 ± 0.4% | not timed | not timed | 617.69 ± 0.2% | 29.40 ± 0.1% | not timed | not timed | 556.15 ± 1.1% | | 1.00 | 0.90 | 18.96 |
| imported/rsc/reallyreallyhard0-32 | 47 | 294.25 ± 1.8% | not timed | not timed | 196.70 ± 0.2% | 59.18 ± 15.1% | not timed | not timed | 294.29 ± 2.0% | | 1.00 | 1.50 | 4.97 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6896.58 ± 0.2% | not timed | not timed | 5924.88 ± 0.1% | 34.33 ± 0.7% | not timed | not timed | 6921.94 ± 0.1% | | 1.00 | 1.16 | 200.88 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21771.54 ± 0.1% | not timed | not timed | 19157.46 ± 0.0% | 25.14 ± 3.3% | not timed | not timed | 21775.57 ± 0.1% | | 1.00 | 1.14 | 865.97 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21393.13 ± 0.9% | not timed | not timed | 19525.53 ± 1.5% | 25.25 ± 0.8% | not timed | not timed | 21444.03 ± 1.2% | | 1.00 | 1.10 | 847.23 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 287.19 ± 1.9% | not timed | not timed | 190.64 ± 0.2% | 60.22 ± 11.4% | not timed | not timed | 287.37 ± 1.9% | | 1.00 | 1.51 | 4.77 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5847.32 ± 0.3% | not timed | not timed | 6206.42 ± 0.6% | 34.12 ± 1.2% | not timed | not timed | 5913.46 ± 0.1% | | 0.99 | 0.94 | 171.37 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21052.40 ± 0.4% | not timed | not timed | 19206.85 ± 0.1% | 24.56 ± 2.8% | not timed | not timed | 21076.32 ± 0.2% | | 1.00 | 1.10 | 857.31 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20798.55 ± 0.7% | not timed | not timed | 19076.36 ± 1.3% | 24.27 ± 0.1% | not timed | not timed | 20932.39 ± 0.7% | | 0.99 | 1.09 | 857.13 |
| imported/sherlock/name-sherlock | 776 | 18966.66 ± 2.1% | not timed | not timed | 18117.23 ± 0.9% | 9845.05 ± 27.9% | not timed | not timed | 19033.96 ± 2.3% | | 1.00 | 1.05 | 1.93 |
| imported/sherlock/name-holmes | 2766 | 14244.17 ± 1.2% | not timed | not timed | 15254.40 ± 1.5% | 3146.33 ± 13.9% | not timed | not timed | 14373.16 ± 1.8% | | 0.99 | 0.93 | 4.53 |
| imported/sherlock/name-sherlock-holmes | 1365 | 18946.41 ± 1.8% | not timed | not timed | 17950.65 ± 0.8% | 7881.23 ± 24.1% | not timed | not timed | 18938.89 ± 1.9% | | 1.00 | 1.06 | 2.40 |
| imported/sherlock/name-sherlock-casei | 816 | 15047.00 ± 0.4% | not timed | not timed | 4008.78 ± 0.2% | 32.64 ± 0.5% | not timed | not timed | 15075.59 ± 0.7% | | 1.00 | 3.75 | 461.06 |
| imported/sherlock/name-holmes-casei | 2802 | 9079.29 ± 3.9% | not timed | not timed | 3304.81 ± 0.1% | 37.56 ± 0.6% | not timed | not timed | 9134.49 ± 1.8% | | 0.99 | 2.75 | 241.71 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12097.61 ± 1.5% | not timed | not timed | 3945.52 ± 0.2% | 32.55 ± 0.4% | not timed | not timed | 12101.61 ± 0.2% | | 1.00 | 3.07 | 371.64 |
| imported/sherlock/name-whitespace | 1461 | 14743.28 ± 1.8% | not timed | not timed | 14232.27 ± 0.8% | 6407.75 ± 20.1% | not timed | not timed | 14770.88 ± 1.2% | | 1.00 | 1.04 | 2.30 |
| imported/sherlock/name-alt1 | 1142 | 11521.55 ± 0.8% | not timed | not timed | 15881.65 ± 1.5% | 4130.59 ± 26.0% | not timed | not timed | 11534.16 ± 3.3% | | 1.00 | 0.73 | 2.79 |
| imported/sherlock/name-alt2 | 3542 | 8786.40 ± 0.5% | not timed | not timed | 3826.14 ± 0.1% | 31.44 ± 0.1% | not timed | not timed | 8781.71 ± 0.8% | | 1.00 | 2.30 | 279.44 |
| imported/sherlock/name-alt3 | 4507 | 5489.90 ± 0.4% | not timed | not timed | 3627.11 ± 0.3% | 9.95 ± 0.1% | not timed | not timed | 5506.58 ± 0.4% | | 1.00 | 1.51 | 551.97 |
| imported/sherlock/name-alt3-casei | 4593 | 1524.90 ± 2.2% | not timed | not timed | 282.61 ± 0.2% | 6.48 ± 0.2% | not timed | not timed | 1528.67 ± 0.5% | | 1.00 | 5.40 | 235.18 |
| imported/sherlock/name-alt4 | 3686 | 6320.80 ± 0.5% | not timed | not timed | 3784.05 ± 0.1% | 31.43 ± 0.2% | not timed | not timed | 6341.39 ± 0.1% | | 1.00 | 1.67 | 201.10 |
| imported/sherlock/name-alt4-casei | 4254 | 2786.65 ± 2.5% | not timed | not timed | 2578.97 ± 0.1% | 19.92 ± 0.4% | not timed | not timed | 2798.99 ± 1.4% | | 1.00 | 1.08 | 139.91 |
| imported/sherlock/name-alt5 | 4028 | 6349.61 ± 0.6% | not timed | not timed | 3745.79 ± 0.1% | 21.74 ± 0.0% | not timed | not timed | 6358.71 ± 0.1% | | 1.00 | 1.70 | 292.12 |
| imported/sherlock/name-alt5-casei | 4104 | 3448.78 ± 1.6% | not timed | not timed | 2216.75 ± 0.2% | 14.38 ± 0.1% | not timed | not timed | 3460.12 ± 1.0% | | 1.00 | 1.56 | 239.85 |
| imported/sherlock/no-match-uncommon | 0 | 20952.97 ± 1.1% | not timed | not timed | 19024.29 ± 0.8% | 33234.19 ± 0.6% | not timed | not timed | 20912.35 ± 0.9% | | 1.00 | 1.10 | 0.63 |
| imported/sherlock/no-match-common | 0 | 18967.10 ± 1.0% | not timed | not timed | 19026.92 ± 1.2% | 1276.78 ± 0.5% | not timed | not timed | 18972.42 ± 0.6% | | 1.00 | 1.00 | 14.86 |
| imported/sherlock/no-match-really-common | 0 | 14994.62 ± 0.7% | not timed | not timed | 18229.13 ± 1.3% | 1275.54 ± 0.9% | not timed | not timed | 14987.27 ± 0.4% | | 1.00 | 0.82 | 11.76 |
| imported/sherlock/the-lower | 21654 | 2188.33 ± 1.0% | not timed | not timed | 2329.55 ± 0.7% | 227.92 ± 12.0% | not timed | not timed | 2194.41 ± 3.2% | | 1.00 | 0.94 | 9.60 |
| imported/sherlock/the-upper | 2223 | 11964.02 ± 0.9% | not timed | not timed | 13352.98 ± 0.7% | 2684.44 ± 13.9% | not timed | not timed | 11976.01 ± 1.9% | | 1.00 | 0.90 | 4.46 |
| imported/sherlock/the-casei | 23961 | 1891.87 ± 0.3% | not timed | not timed | 1310.94 ± 0.4% | 34.85 ± 20.2% | not timed | not timed | 1892.10 ± 1.8% | | 1.00 | 1.44 | 54.29 |
| imported/sherlock/everything-greedy | 581881 | 278.76 ± 0.7% | not timed | not timed | 165.17 ± 0.3% | 28.59 ± 35.9% | not timed | not timed | 279.93 ± 0.2% | | 1.00 | 1.69 | 9.75 |
| imported/sherlock/everything-greedy-nl | 594933 | 493.06 ± 0.1% | not timed | not timed | 213.27 ± 0.4% | 32.89 ± 0.1% | not timed | not timed | 491.39 ± 0.1% | | 1.00 | 2.31 | 14.99 |
| imported/sherlock/letters | 447175 | 60.98 ± 0.3% | not timed | not timed | 32.90 ± 0.3% | 6.66 ± 29.5% | not timed | not timed | 61.14 ± 1.1% | | 1.00 | 1.85 | 9.16 |
| imported/sherlock/letters-upper | 14180 | 447.14 ± 1.2% | not timed | not timed | 371.64 ± 0.0% | 29.71 ± 20.5% | not timed | not timed | 450.29 ± 0.1% | | 0.99 | 1.20 | 15.05 |
| imported/sherlock/letters-lower | 432995 | 61.94 ± 1.0% | not timed | not timed | 33.82 ± 0.1% | 6.24 ± 39.1% | not timed | not timed | 62.38 ± 0.6% | | 0.99 | 1.83 | 9.92 |
| imported/sherlock/words | 447639 | 111.54 ± 1.6% | not timed | not timed | 83.02 ± 0.2% | 13.59 ± 2.9% | not timed | not timed | 111.34 ± 0.3% | | 1.00 | 1.34 | 8.21 |
| imported/sherlock/before-holmes | 4073 | 10150.90 ± 0.4% | not timed | not timed | 8430.56 ± 0.4% | 23.67 ± 0.7% | not timed | not timed | 10138.34 ± 0.3% | | 1.00 | 1.20 | 428.79 |
| imported/sherlock/before-after-holmes | 2593 | 9642.11 ± 0.7% | not timed | not timed | 9417.42 ± 0.3% | 24.13 ± 0.7% | not timed | not timed | 9636.35 ± 0.3% | | 1.00 | 1.02 | 399.54 |
| imported/sherlock/holmes-cochar-watson | 150 | 5210.47 ± 0.3% | not timed | not timed | 3418.60 ± 0.2% | 31.08 ± 0.2% | not timed | not timed | 5214.31 ± 0.4% | | 1.00 | 1.52 | 167.65 |
| imported/sherlock/holmes-coword-watson | 14309 | 1259.12 ± 0.4% | not timed | not timed | 1120.33 ± 0.3% | 6.78 ± 0.4% | not timed | not timed | 1257.62 ± 0.1% | | 1.00 | 1.12 | 185.66 |
| imported/sherlock/quotes | 14437 | 1468.04 ± 0.4% | not timed | not timed | 1749.81 ± 1.4% | 35.14 ± 0.2% | not timed | not timed | 1460.02 ± 0.2% | | 1.01 | 0.84 | 41.78 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 16649.99 ± 1.3% | not timed | not timed | 15461.65 ± 0.6% | 36.68 ± 0.2% | not timed | not timed | 16670.70 ± 0.5% | | 1.00 | 1.08 | 453.91 |
| imported/sherlock/word-ending-n | 35297 | 478.19 ± 1.0% | not timed | not timed | 410.17 ± 0.1% | 23.35 ± 23.4% | not timed | not timed | 477.84 ± 0.1% | | 1.00 | 1.17 | 20.48 |
| imported/sherlock/repeated-class-negation | 2130 | 12012.19 ± 1.1% | not timed | not timed | 10851.94 ± 0.3% | 11.58 ± 0.3% | not timed | not timed | 12042.30 ± 0.7% | | 1.00 | 1.11 | 1036.94 |
| imported/sherlock/ing-suffix | 20547 | 562.04 ± 0.3% | not timed | not timed | 517.23 ± 0.0% | 28.86 ± 0.1% | not timed | not timed | 562.78 ± 0.1% | | 1.00 | 1.09 | 19.48 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1657.13 ± 0.6% | not timed | not timed | 2094.66 ± 0.2% | 20.54 ± 0.2% | not timed | not timed | 1657.08 ± 0.2% | | 1.00 | 0.79 | 80.68 |
| opt/accelerate/whole-line | 239963 | 457.22 ± 0.0% | not timed | not timed | 373.95 ± 1.1% | 92.90 ± 19.2% | not timed | not timed | 458.02 ± 0.4% | | 1.00 | 1.22 | 4.92 |
| opt/accelerate/non-dna | 16745 | 421.30 ± 0.7% | not timed | not timed | 400.07 ± 0.3% | 29.62 ± 20.8% | not timed | not timed | 423.32 ± 0.2% | | 1.00 | 1.05 | 14.23 |
| opt/backtrack/words-english | 40536 | 130.43 ± 0.1% | not timed | not timed | 94.08 ± 0.2% | 19.79 ± 7.6% | not timed | not timed | 130.63 ± 1.9% | | 1.00 | 1.39 | 6.59 |
| opt/fixed-length/too-small-ascii | 0 | 1339.63 ± 0.5% | not timed | not timed | 694.13 ± 2.4% | 79.85 ± 0.5% | not timed | not timed | 1342.44 ± 0.8% | | 1.00 | 1.93 | 16.78 |
| opt/fixed-length/too-big-ascii | 0 | 10588.19 ± 0.4% | not timed | not timed | 5688.09 ± 0.2% | 122.68 ± 2.8% | not timed | not timed | 10596.13 ± 0.3% | | 1.00 | 1.86 | 86.31 |
| opt/fixed-length/go33484-1 | 0 | 2040067.01 ± 0.4% | not timed | not timed | 1093564.47 ± 0.1% | 61753.01 ± 0.3% | not timed | not timed | 2022636.61 ± 0.3% | | 1.01 | 1.87 | 33.04 |
| opt/fixed-length/go33484-2 | 0 | 2039941.60 ± 0.3% | not timed | not timed | 1091396.79 ± 0.2% | 32603.88 ± 1.2% | not timed | not timed | 2021062.55 ± 0.3% | | 1.01 | 1.87 | 62.57 |
| opt/fixed-length/go33484-3 | 0 | 203733.45 ± 0.8% | not timed | not timed | 109088.89 ± 0.3% | 770.97 ± 0.2% | not timed | not timed | 202370.47 ± 0.8% | | 1.01 | 1.87 | 264.26 |
| opt/literal-alt/one-pattern | 1 | 562.76 ± 2.1% | not timed | not timed | 540.92 ± 0.3% | 0.40 ± 0.3% | not timed | not timed | 563.94 ± 1.6% | | 1.00 | 1.04 | 1419.92 |
| opt/onepass/fn-predicate | 916 | 374.82 ± 0.8% | not timed | not timed | 335.28 ± 0.1% | 195.87 ± 17.3% | not timed | not timed | 374.99 ± 0.7% | | 1.00 | 1.12 | 1.91 |
| opt/onepass/first-three-words-english | 35128 | 183.49 ± 2.5% | not timed | not timed | 201.94 ± 0.1% | 73.45 ± 13.2% | not timed | not timed | 183.48 ± 2.8% | | 1.00 | 0.91 | 2.50 |
| opt/prefilter/literal-english | 1 | 19119.76 ± 0.7% | not timed | not timed | 19199.34 ± 0.3% | 17168.84 ± 0.6% | not timed | not timed | 19097.25 ± 0.3% | | 1.00 | 1.00 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13406.77 ± 0.4% | not timed | not timed | 4315.12 ± 0.2% | 32.84 ± 0.2% | not timed | not timed | 13402.70 ± 0.3% | | 1.00 | 3.11 | 408.26 |
| opt/prefilter/literal-russian | 1 | 21038.07 ± 1.1% | not timed | not timed | 19476.48 ± 0.9% | 3324.45 ± 0.1% | not timed | not timed | 21001.81 ± 1.1% | | 1.00 | 1.08 | 6.33 |
| opt/prefilter/literal-casei-russian | 1 | 8577.38 ± 0.6% | not timed | not timed | 3886.22 ± 0.2% | 31.88 ± 0.1% | not timed | not timed | 8568.54 ± 0.5% | | 1.00 | 2.21 | 269.05 |
| opt/prefilter/rust-functions | 948 | 6795.97 ± 0.3% | not timed | not timed | 8885.26 ± 0.4% | 1880.50 ± 0.5% | not timed | not timed | 6802.88 ± 0.4% | | 1.00 | 0.76 | 3.61 |
| opt/reverse-anchored/word-end | 1 | 29450183.82 ± 0.1% | not timed | not timed | 20629764.17 ± 0.6% | 50.42 ± 0.6% | not timed | not timed | 29541479.24 ± 0.2% | | 1.00 | 1.43 | 584097.73 |
| opt/reverse-inner/holmes | 2593 | 9631.81 ± 0.7% | not timed | not timed | 9392.18 ± 0.3% | 24.21 ± 0.8% | not timed | not timed | 9621.68 ± 0.3% | | 1.00 | 1.03 | 397.90 |
| opt/reverse-inner/email | 47 | 35717.08 ± 1.6% | not timed | not timed | 44783.24 ± 0.4% | 32.42 ± 0.1% | not timed | not timed | 36194.03 ± 2.0% | | 0.99 | 0.80 | 1101.68 |
| opt/reverse-inner/factored-prefix | 3542 | 600.27 ± 0.1% | not timed | not timed | 597.11 ± 0.1% | 12.57 ± 0.9% | not timed | not timed | 600.79 ± 0.1% | | 1.00 | 1.01 | 47.75 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20897.77 ± 0.1% | not timed | not timed | 619.48 ± 0.0% | 74.42 ± 0.0% | not timed | not timed | 20524.02 ± 0.1% | | 1.02 | 33.73 | 280.80 |
| opt/reverse-inner/no-quadratic-forward | 0 | 636.35 ± 5.9% | not timed | not timed | 288.34 ± 0.3% | 24.84 ± 0.1% | not timed | not timed | 660.62 ± 5.0% | | 0.96 | 2.21 | 25.62 |
| opt/reverse-suffix/holmes | 4073 | 10146.28 ± 0.3% | not timed | not timed | 8338.26 ± 0.2% | 23.91 ± 1.0% | not timed | not timed | 10143.27 ± 0.2% | | 1.00 | 1.22 | 424.27 |
| opt/reverse-suffix/no-quadratic | 0 | 20514.28 ± 0.1% | not timed | not timed | 618.59 ± 0.2% | 75.20 ± 0.1% | not timed | not timed | 20803.62 ± 0.1% | | 0.99 | 33.16 | 272.79 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.48 ± 6.1% | not timed | not timed | 132.91 ± 0.3% | 13.50 ± 15.4% | not timed | not timed | 159.80 ± 3.2% | | 1.00 | 1.21 | 11.89 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 158.14 ± 3.3% | not timed | not timed | 132.79 ± 0.1% | 13.19 ± 15.1% | not timed | not timed | 160.81 ± 0.7% | | 0.98 | 1.19 | 11.99 |
| reported/i1095-word-repetition/unicode-search | 512 | 206.57 ± 23.6% | not timed | not timed | 0.56 ± 0.2% | 111.11 ± 2.0% | not timed | not timed | 206.47 ± 27.9% | | 1.00 | 372.10 | 1.86 |
| reported/i1095-word-repetition/ascii-search | 256 | 322.49 ± 0.4% | not timed | not timed | 294.59 ± 0.4% | 103.54 ± 7.6% | not timed | not timed | 322.19 ± 3.4% | | 1.00 | 1.09 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10150.02 ± 0.6% | not timed | not timed | 4495.84 ± 0.4% | 11.15 ± 0.2% | not timed | not timed | 10162.28 ± 1.1% | | 1.00 | 2.26 | 910.61 |
| reported/i13-subset-regex/original-unicode | 4094 | 10128.95 ± 1.1% | not timed | not timed | 250.49 ± 3.1% | 11.50 ± 0.1% | not timed | not timed | 10107.32 ± 1.5% | | 1.00 | 40.44 | 880.79 |
| reported/i13-subset-regex/big-ascii | 1955 | 9626.11 ± 2.7% | not timed | not timed | 67.28 ± 3.5% | 9.85 ± 0.1% | not timed | not timed | 9550.65 ± 3.3% | | 1.01 | 143.07 | 977.46 |
| reported/i13-subset-regex/big-unicode | 1955 | 9557.34 ± 2.3% | not timed | not timed | 12.22 ± 54.9% | 9.85 ± 0.2% | not timed | not timed | 9676.98 ± 2.6% | | 0.99 | 781.80 | 970.33 |
| reported/i13-subset-regex/huge-ascii | 55 | 9166.70 ± 2.5% | not timed | not timed | 11.02 ± 0.1% | 8.76 ± 0.0% | not timed | not timed | 9123.59 ± 2.9% | | 1.00 | 832.04 | 1046.46 |
| reported/i13-subset-regex/huge-unicode | 55 | 9165.43 ± 5.6% | not timed | not timed | 11.00 ± 0.3% | 8.76 ± 0.2% | not timed | not timed | 9199.94 ± 2.0% | | 1.00 | 832.90 | 1045.97 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.87 ± 0.1% | not timed | not timed | 11.06 ± 0.1% | 8.75 ± 1.0% | not timed | not timed | 5.87 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.85 ± 0.1% | not timed | not timed | 10.98 ± 0.3% | 8.76 ± 0.2% | not timed | not timed | 5.85 ± 0.2% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 488.04 ± 0.3% | not timed | not timed | 104.30 ± 0.1% | 6.53 ± 0.1% | not timed | not timed | 488.01 ± 0.3% | | 1.00 | 4.68 | 74.75 |
| reported/i787-keywords/opt-ascii | 5674 | 488.15 ± 0.2% | not timed | not timed | 270.05 ± 0.4% | 10.34 ± 0.2% | not timed | not timed | 488.48 ± 0.2% | | 1.00 | 1.81 | 47.21 |
| slow/quadratic-regex-1x | 100 | 7.21 ± 0.2% | not timed | not timed | 4.97 ± 0.3% | 0.05 ± 0.2% | not timed | not timed | 7.21 ± 0.5% | | 1.00 | 1.45 | 146.13 |
| slow/quadratic-regex-2x | 199 | 3.45 ± 0.4% | not timed | not timed | 2.76 ± 0.3% | 0.01 ± 0.1% | not timed | not timed | 3.45 ± 0.2% | | 1.00 | 1.25 | 270.79 |
| slow/quadratic-haystack-1x | 100 | 22.62 ± 7.1% | not timed | not timed | 10.13 ± 0.7% | 1.02 ± 13.6% | not timed | not timed | 22.69 ± 1.3% | | 1.00 | 2.23 | 22.23 |
| slow/quadratic-haystack-2x | 200 | 20.03 ± 0.9% | not timed | not timed | 5.55 ± 0.1% | 0.55 ± 1.1% | not timed | not timed | 20.03 ± 7.2% | | 1.00 | 3.61 | 36.65 |
| unicode/codepoints/any-one | 1112064 | 286.84 ± 0.3% | not timed | not timed | 177.42 ± 0.1% | 18.16 ± 13.8% | not timed | not timed | 287.72 ± 0.4% | | 1.00 | 1.62 | 15.79 |
| unicode/codepoints/any-all | 4382592 | 287.01 ± 0.6% | not timed | not timed | 247.28 ± 0.6% | 106.49 ± 0.1% | not timed | not timed | 287.95 ± 0.3% | | 1.00 | 1.16 | 2.70 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.67 ± 2.1% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 604.37 ± 0.4% | not timed | not timed | 616.75 ± 0.2% | 135.51 ± 0.4% | not timed | not timed | 604.10 ± 0.5% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.35 ± 0.4% | not timed | not timed | 38.26 ± 0.1% | 3.95 ± 0.7% | not timed | not timed | 45.35 ± 0.2% | | 1.00 | 1.19 | 11.47 |
| unicode/overlapping-words/english | 6156 | 20.08 ± 2.5% | not timed | not timed | 3.41 ± 0.3% | 2.34 ± 0.8% | not timed | not timed | 18.19 ± 0.5% | | 1.10 | 5.89 | 8.57 |
| unicode/overlapping-words/russian | 5710 | 9.84 ± 6.3% | not timed | not timed | 3.20 ± 0.2% | 6.33 ± 9.5% | not timed | not timed | 9.04 ± 0.1% | | 1.09 | 3.08 | 1.55 |
| unicode/word/boundary-any-english | 450561 | 125.41 ± 9.2% | not timed | not timed | 83.02 ± 0.2% | 12.14 ± 17.6% | not timed | not timed | 126.45 ± 0.9% | | 0.99 | 1.51 | 10.33 |
| unicode/word/boundary-long-english | 3466 | 614.89 ± 0.2% | not timed | not timed | 606.86 ± 0.2% | 32.58 ± 1.0% | not timed | not timed | 615.54 ± 0.1% | | 1.00 | 1.01 | 18.87 |
| unicode/word/around-holmes-english | 27 | 17715.65 ± 0.8% | not timed | not timed | 18929.32 ± 1.2% | 22.25 ± 0.3% | not timed | not timed | 17733.48 ± 1.1% | | 1.00 | 0.94 | 796.32 |
| wild/bibleref/long | 874 | 567.29 ± 0.1% | not timed | not timed | 585.29 ± 0.1% | 6.73 ± 0.6% | not timed | not timed | 567.14 ± 0.1% | | 1.00 | 0.97 | 84.34 |
| wild/bibleref/short | 30 | 28.05 ± 7.7% | not timed | not timed | 31.38 ± 0.5% | 14.01 ± 9.1% | not timed | not timed | 28.09 ± 2.2% | | 1.00 | 0.89 | 2.00 |
| wild/bibleref/line | 874 | 394.84 ± 0.1% | not timed | not timed | 214.63 ± 0.1% | 9.23 ± 0.1% | not timed | not timed | 393.26 ± 0.2% | | 1.00 | 1.84 | 42.79 |
| wild/caddy/caddy | 6 | 390.67 ± 10.0% | not timed | not timed | 243.47 ± 0.1% | 68.34 ± 16.1% | not timed | not timed | 414.32 ± 0.2% | | 0.94 | 1.60 | 5.72 |
| wild/dot-star-capture/rust-src-tools | 6 | 1041.63 ± 0.2% | not timed | not timed | 348.94 ± 0.2% | 13.50 ± 0.2% | not timed | not timed | 1042.39 ± 0.1% | | 1.00 | 2.99 | 77.14 |
| wild/ruff/noqa | 84 | 440.67 ± 0.1% | not timed | not timed | 479.03 ± 0.1% | 19.55 ± 2.8% | not timed | not timed | 440.10 ± 0.2% | | 1.00 | 0.92 | 22.54 |
| wild/ruff/unnecessary-coding-comment | 16 | 973.43 ± 0.4% | not timed | not timed | 704.00 ± 0.1% | 136.26 ± 14.4% | not timed | not timed | 972.96 ± 0.6% | | 1.00 | 1.38 | 7.14 |
| wild/ruff/string-quote-prefix | 2972 | 1412.49 ± 0.6% | not timed | not timed | 435.89 ± 0.1% | 295.16 ± 30.8% | not timed | not timed | 1412.09 ± 0.7% | | 1.00 | 3.24 | 4.79 |
| wild/ruff/space-around-operator | 1224378 | 222.46 ± 1.9% | not timed | not timed | 186.88 ± 0.1% | 18.50 ± 2.1% | not timed | not timed | 222.74 ± 2.0% | | 1.00 | 1.19 | 12.02 |
| wild/ruff/shebang | 282 | 1020.11 ± 0.4% | not timed | not timed | 324.36 ± 0.1% | 109.18 ± 13.8% | not timed | not timed | 1020.78 ± 0.5% | | 1.00 | 3.14 | 9.34 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13583.16 ± 0.3% | not timed | not timed | 13765.39 ± 0.5% | 6933.19 ± 0.3% | not timed | not timed | 13598.09 ± 0.1% | | 1.00 | 0.99 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12931.21 ± 0.1% | not timed | not timed | 13462.99 ± 0.6% | 6403.82 ± 0.7% | not timed | not timed | 12934.02 ± 0.5% | | 1.00 | 0.96 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12768.35 ± 0.5% | not timed | not timed | 13610.23 ± 0.4% | 6619.49 ± 1.3% | not timed | not timed | 12754.24 ± 0.5% | | 1.00 | 0.94 | 1.93 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9748.56 ± 0.2% | not timed | not timed | 13545.97 ± 0.5% | 6700.79 ± 0.5% | not timed | not timed | 9757.26 ± 0.2% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 468.50 ± 0.1% | not timed | not timed | 65.93 ± 0.2% | 2.22 ± 0.6% | not timed | not timed | 468.89 ± 1.0% | | 1.00 | 7.11 | 211.44 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 64.5% | not timed | not timed | 0.01 ± 0.9% | 0.01 ± 13.9% | not timed | not timed | 0.03 ± 45.0% | | 0.99 | 3.03 | 3.71 |
| dictionary/compile/english-15 | 1 | 0.34 ± 0.5% | not timed | not timed | 0.07 ± 1.3% | 0.10 ± 12.6% | not timed | not timed | 0.34 ± 33.4% | | 1.00 | 4.93 | 3.40 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 16.5% | not timed | not timed | 0.02 ± 0.8% | 35.73 ± 8.0% | not timed | not timed | 0.22 ± 2.9% | | 1.02 | 12.16 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.17 ± 2.0% | not timed | not timed | 11.52 ± 0.3% | 52.33 ± 17.5% | not timed | not timed | 46.28 ± 2.5% | | 1.00 | 4.01 | 0.88 |
| reported/i787-keywords/compile | 1 | 35.52 ± 6.4% | not timed | not timed | 2.11 ± 0.9% | 17.32 ± 36.6% | not timed | not timed | 35.56 ± 3.7% | | 1.00 | 16.81 | 2.05 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 362.86 ± 4.3% | not timed | not timed | 119.13 ± 0.3% | 565.56 ± 30.3% | not timed | not timed | 368.20 ± 3.3% | | 0.99 | 3.05 | 0.64 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 44.85 ± 1.6% | not timed | not timed | 4.09 ± 1.2% | 43.68 ± 5.7% | not timed | not timed | 45.46 ± 2.2% | | 0.99 | 10.95 | 1.03 |
| unicode/compile/one-letter | 53 | 6.50 ± 2.8% | not timed | not timed | 4.58 ± 0.2% | 65.03 ± 4.2% | not timed | not timed | 6.50 ± 14.1% | | 1.00 | 1.42 | 0.0999 |
| unicode/compile/fifty-letters | 1 | 1.02 ± 12.6% | not timed | not timed | 0.10 ± 0.5% | 65.76 ± 8.2% | not timed | not timed | 1.03 ± 14.9% | | 1.00 | 10.38 | 0.0156 |
| unicode/compile/fifty-letters-ascii | 1 | 220.30 ± 4.6% | not timed | not timed | 52.55 ± 0.2% | 177.18 ± 15.5% | not timed | not timed | 223.89 ± 3.4% | | 0.98 | 4.19 | 1.24 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 349.07 ± 23.5% | not timed | not timed | 46.66 ± 0.5% | 675.14 ± 11.2% | not timed | not timed | 351.94 ± 2.4% | | 0.99 | 7.48 | 0.52 |
| unicode/compile/match-every-line-ascii | 4 | 602.60 ± 13.8% | not timed | not timed | 145.01 ± 0.2% | 664.23 ± 30.2% | not timed | not timed | 621.48 ± 3.4% | | 0.97 | 4.16 | 0.91 |
| unicode/compile/negated-class-matches-codepoint | 1 | 304.04 ± 13.0% | not timed | not timed | 51.36 ± 0.5% | 1253.24 ± 27.3% | not timed | not timed | 310.26 ± 2.2% | | 0.98 | 5.92 | 0.24 |
| wild/bibleref/compile | 3 | 5.53 ± 18.6% | not timed | not timed | 1.91 ± 1.0% | 31.42 ± 17.9% | not timed | not timed | 5.69 ± 21.4% | | 0.97 | 2.90 | 0.18 |
| wild/url/compile | 1 | 0.54 ± 16.3% | not timed | not timed | 0.14 ± 0.5% | 0.44 ± 29.1% | not timed | not timed | 0.55 ± 13.7% | | 0.98 | 3.75 | 1.21 |

