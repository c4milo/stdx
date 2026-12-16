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
| literal: a word | 217 | 18802.18 ± 2.9% | 10630.77 ± 0.6% | 28.56 ± 0.4% | 18050.99 ± 3.3% | 8989.85 ± 9.0% | 16.56 ± 0.3% | 85.72 ± 0.5% | 19151.07 ± 1.8% | 1.77 | 0.98 | 1.04 | 2.09 |
| literal: a word that is not there | 0 | 21128.77 ± 2.3% | 9735.03 ± 0.9% | 28.30 ± 0.5% | 19608.63 ± 1.4% | 28581.98 ± 1.8% | 16.31 ± 0.2% | 81.56 ± 0.1% | 21134.10 ± 2.4% | 2.17 | 1.00 | 1.08 | 0.74 |
| literal: one of four words | 661 | 6429.43 ± 0.5% | 1772.51 ± 0.3% | 15.43 ± 0.6% | 3926.25 ± 0.4% | 21.89 ± 0.1% | 4.91 ± 0.2% | 6.73 ± 0.3% | 6444.76 ± 0.4% | 3.63 | 1.00 | 1.64 | 293.77 |
| literal: a word in any case | 217 | 14163.53 ± 0.6% | 1903.99 ± 0.5% | 21.59 ± 0.6% | 3975.06 ± 0.1% | 38.04 ± 0.9% | refused | differs | 14230.11 ± 1.4% | 7.44 | 1.00 | 3.56 | 372.37 |
| literal: an href attribute | 33 | 15455.15 ± 1.5% | 609.46 ± 0.5% | 26.43 ± 0.2% | 16901.71 ± 0.7% | 2245.31 ± 0.3% | 12.35 ± 0.3% | 74.94 ± 0.9% | 15441.02 ± 4.7% | 25.36 | 1.00 | 0.91 | 6.88 |
| literal: a word, second text | 123 | 19590.12 ± 3.5% | 4526.39 ± 0.2% | 28.16 ± 0.3% | 18047.29 ± 2.1% | 7679.85 ± 3.5% | 20.12 ± 0.4% | 68.39 ± 0.3% | 19339.50 ± 2.3% | 4.33 | 1.01 | 1.09 | 2.55 |
| class: two capitalized words | 1331 | 1152.80 ± 0.6% | 600.96 ± 0.4% | 26.66 ± 0.4% | 583.93 ± 0.0% | 40.62 ± 4.9% | 14.12 ± 0.4% | 68.17 ± 0.2% | 1151.61 ± 0.2% | 1.92 | 1.00 | 1.97 | 28.38 |
| class: a word that ends in ing | 3399 | 575.42 ± 0.2% | 575.19 ± 0.4% | 18.45 ± 0.1% | 546.73 ± 0.3% | 29.57 ± 2.3% | 7.79 ± 0.1% | 18.18 ± 0.3% | 575.99 ± 0.5% | 1.00 | 1.00 | 1.05 | 19.46 |
| class: a word in capitals | 2332 | 1531.59 ± 0.5% | 606.08 ± 0.4% | 28.04 ± 0.1% | 571.59 ± 0.4% | 43.45 ± 14.1% | 16.72 ± 0.3% | 82.69 ± 0.6% | 1529.55 ± 0.4% | 2.53 | 1.00 | 2.68 | 35.25 |
| class: a number | 8288 | 2586.34 ± 0.3% | 846.03 ± 0.1% | 27.63 ± 0.5% | 1699.07 ± 0.2% | 38.54 ± 15.1% | 0.51 ± 0.1% | 56.74 ± 0.1% | 2588.77 ± 0.5% | 3.06 | 1.00 | 1.52 | 67.11 |
| class: two capitalized words, second text | 5359 | 522.85 ± 0.3% | 528.38 ± 0.3% | 24.21 ± 0.1% | 484.37 ± 0.1% | 35.35 ± 15.4% | 17.07 ± 0.4% | 63.50 ± 0.3% | 522.16 ± 0.5% | 0.99 | 1.00 | 1.08 | 14.79 |
| other: a word between two words | 6104 | 770.94 ± 0.2% | 601.58 ± 0.3% | 24.15 ± 0.3% | 735.80 ± 0.2% | 109.11 ± 22.3% | 10.60 ± 0.2% | 69.01 ± 0.3% | 784.73 ± 0.3% | 1.28 | 0.98 | 1.05 | 7.07 |
| other: a number before a unit, second text | 1481 | 6094.73 ± 0.7% | 1133.02 ± 0.3% | 26.98 ± 0.3% | 5626.22 ± 1.0% | 40.73 ± 0.1% | 18.17 ± 0.1% | 66.74 ± 0.4% | 6086.69 ± 0.7% | 5.38 | 1.00 | 1.08 | 149.65 |
| other: a heading's start tag | 110 | 13822.64 ± 1.7% | 743.09 ± 0.2% | 27.64 ± 0.2% | 1708.13 ± 0.2% | 1563.36 ± 2.8% | 15.16 ± 0.4% | 88.27 ± 0.2% | 13899.72 ± 2.1% | 18.60 | 0.99 | 8.09 | 8.84 |
| other: a whole word | 217 | 15790.52 ± 0.9% | 601.73 ± 0.6% | 28.80 ± 0.3% | 14255.99 ± 0.6% | 49.31 ± 0.3% | 12.16 ± 0.1% | 55.81 ± 0.5% | 15935.62 ± 2.1% | 26.24 | 0.99 | 1.11 | 320.25 |
| other: a line's first word, second text | 3716 | 2590.68 ± 0.3% | 592.10 ± 0.3% | 30.57 ± 0.6% | 1709.68 ± 0.4% | 62.09 ± 6.6% | refused | refused | 2607.90 ± 1.0% | 4.38 | 0.99 | 1.52 | 41.73 |
| other: fourteen octets before an x | 87 | 21303.97 ± 2.3% | 234.01 ± 0.4% | 7.53 ± 0.2% | 3965.66 ± 1.6% | 10.63 ± 0.3% | differs | 17.68 ± 0.1% | 21145.56 ± 4.4% | 91.04 | 1.01 | 5.37 | 2004.95 |
| other: a Greek word | 21815 | 529.46 ± 0.3% | 424.22 ± 0.1% | 38.30 ± 0.2% | 288.28 ± 0.4% | 49.50 ± 12.4% | differs | refused | 528.89 ± 0.3% | 1.25 | 1.00 | 1.84 | 10.70 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.67 ± 0.3% | 29.69 ± 0.3% | 1.00 ± 0.3% | 19.81 ± 0.4% | 2.77 ± 9.5% | differs | 4.00 ± 0.2% | 29.66 ± 0.4% | 1.00 | 1.00 | 1.50 | 10.71 |
| a UUID | 32895 | 24.88 ± 0.1% | 24.64 ± 0.1% | 0.84 ± 0.1% | 15.08 ± 0.4% | 3.08 ± 0.8% | 0.73 ± 0.2% | 3.61 ± 0.3% | 24.69 ± 0.3% | 1.01 | 1.01 | 1.65 | 8.07 |
| an IPv4 address | 33176 | 39.12 ± 0.3% | 39.15 ± 0.3% | 2.30 ± 0.2% | 29.40 ± 0.4% | 6.65 ± 0.1% | differs | 4.16 ± 0.1% | 39.13 ± 0.2% | 1.00 | 1.00 | 1.33 | 5.88 |
| a date and time | 32954 | 34.13 ± 0.1% | 34.34 ± 0.4% | 1.61 ± 0.2% | 21.45 ± 0.6% | 7.04 ± 0.2% | 1.25 ± 0.1% | 7.13 ± 0.1% | 34.18 ± 0.3% | 0.99 | 1.00 | 1.59 | 4.85 |
| a field path | 32606 | 33.01 ± 0.2% | 33.02 ± 0.2% | 1.14 ± 0.2% | 23.21 ± 0.4% | 3.49 ± 0.7% | differs | 2.91 ± 0.3% | 32.96 ± 0.1% | 1.00 | 1.00 | 1.42 | 9.46 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.06 ± 0.3% | 11.08 ± 0.2% | 11.09 ± 0.3% | 11.44 ± 0.2% | 4.93 ± 1.0% | 0.94 ± 1.0% | none | 11.09 ± 0.5% | 1.00 | 1.00 | 0.97 | 2.25 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 224.43 ± 0.1% | 224.47 ± 0.1% | 265.64 ± 0.1% | 85.35 ± 0.4% | 218.93 ± 5.6% | 477.44 ± 1.7% | 3773.50 ± 0.8% | 224.50 ± 0.2% | 1.00 | 1.00 | 2.63 | 1.03 |
| a UUID | 62 | 153.82 ± 0.5% | 153.67 ± 0.3% | 171.86 ± 0.3% | 45.84 ± 1.1% | 97.76 ± 2.7% | 190.45 ± 1.6% | 4519.39 ± 0.3% | 153.72 ± 0.5% | 1.00 | 1.00 | 3.36 | 1.57 |
| an IPv4 address | 29 | 415.63 ± 0.2% | 415.34 ± 0.3% | 578.95 ± 0.2% | 78.16 ± 0.9% | 128.78 ± 1.6% | 293.62 ± 0.8% | 7658.93 ± 0.3% | 415.66 ± 0.4% | 1.00 | 1.00 | 5.32 | 3.23 |
| a date and time | 56 | 282.83 ± 0.5% | 282.65 ± 0.2% | 349.53 ± 0.2% | 72.60 ± 0.1% | 134.11 ± 3.0% | 326.90 ± 2.6% | 4974.56 ± 0.3% | 282.88 ± 0.1% | 1.00 | 1.00 | 3.90 | 2.11 |
| a field path | 39 | 227.63 ± 0.2% | 227.47 ± 0.2% | 269.49 ± 0.3% | 79.68 ± 2.4% | 202.47 ± 1.3% | 509.57 ± 3.5% | 4849.51 ± 3.6% | 227.82 ± 0.2% | 1.00 | 1.00 | 2.86 | 1.12 |
| literal: a word | 7 | 572.62 ± 0.3% | 615.31 ± 0.5% | 1052.95 ± 0.7% | 518.79 ± 0.1% | 622.09 ± 1.1% | 964.42 ± 0.5% | 30646.60 ± 0.3% | 571.86 ± 0.4% | 0.93 | 1.00 | 1.10 | 0.92 |
| literal: a word that is not there | 8 | 543.88 ± 0.2% | 584.20 ± 0.3% | 982.74 ± 0.2% | 473.74 ± 0.3% | 590.49 ± 1.8% | 909.69 ± 0.5% | 29454.40 ± 0.2% | 543.58 ± 0.3% | 0.93 | 1.00 | 1.15 | 0.92 |
| literal: one of four words | 26 | 233.37 ± 0.6% | 355.83 ± 0.3% | 472.98 ± 0.2% | 49.95 ± 0.5% | 236.32 ± 1.9% | 364.03 ± 0.4% | 15627.22 ± 0.2% | 233.91 ± 0.2% | 0.66 | 1.00 | 4.67 | 0.99 |
| literal: a word in any case | 11 | 432.41 ± 0.4% | 458.78 ± 0.3% | 668.49 ± 0.1% | 15.31 ± 0.3% | 643.84 ± 2.0% | refused | 23783.15 ± 0.2% | 432.24 ± 0.2% | 0.94 | 1.00 | 28.24 | 0.67 |
| literal: an href attribute | 12 | 303.06 ± 0.5% | 312.85 ± 0.2% | 399.60 ± 0.3% | 44.94 ± 0.6% | 492.91 ± 1.7% | 773.01 ± 0.7% | 22456.57 ± 0.2% | 303.48 ± 0.4% | 0.97 | 1.00 | 6.74 | 0.61 |
| literal: a word, second text | 10 | 498.22 ± 0.2% | 541.54 ± 0.4% | 867.69 ± 0.6% | 428.18 ± 1.6% | 531.89 ± 1.4% | 787.50 ± 0.6% | 27573.91 ± 0.2% | 498.88 ± 0.4% | 0.92 | 1.00 | 1.16 | 0.94 |
| class: two capitalized words | 23 | 432.02 ± 0.5% | 457.18 ± 0.4% | 668.28 ± 0.6% | 100.60 ± 0.1% | 496.67 ± 0.5% | 735.27 ± 0.5% | 6385.21 ± 0.1% | 431.75 ± 0.5% | 0.94 | 1.00 | 4.29 | 0.87 |
| class: a word that ends in ing | 9 | 533.63 ± 0.2% | 592.76 ± 0.5% | 1020.25 ± 0.4% | 134.35 ± 1.7% | 744.51 ± 0.9% | 1140.73 ± 0.6% | 15961.32 ± 0.1% | 533.53 ± 0.3% | 0.90 | 1.00 | 3.97 | 0.72 |
| class: a word in capitals | 16 | 503.87 ± 0.3% | 537.12 ± 0.4% | 869.63 ± 0.0% | 137.36 ± 1.3% | 740.08 ± 1.0% | 1048.45 ± 0.8% | 8401.95 ± 0.1% | 503.74 ± 0.2% | 0.94 | 1.00 | 3.67 | 0.68 |
| class: a number | 6 | 635.31 ± 0.2% | 692.38 ± 0.2% | 1323.70 ± 0.0% | 42.07 ± 1.1% | 1366.48 ± 1.4% | 1858.04 ± 0.8% | 23194.46 ± 0.2% | 635.82 ± 0.3% | 0.92 | 1.00 | 15.10 | 0.46 |
| class: two capitalized words, second text | 23 | 432.27 ± 0.5% | 457.72 ± 0.5% | 668.29 ± 0.1% | 100.22 ± 0.6% | 493.63 ± 2.5% | 732.60 ± 1.3% | 6383.40 ± 0.1% | 432.38 ± 0.4% | 0.94 | 1.00 | 4.31 | 0.88 |
| other: a word between two words | 13 | 490.20 ± 0.2% | 508.41 ± 0.3% | 779.18 ± 0.3% | 132.88 ± 0.3% | 491.17 ± 2.4% | 804.23 ± 0.6% | 14770.59 ± 0.1% | 490.10 ± 0.3% | 0.96 | 1.00 | 3.69 | 1.00 |
| other: a number before a unit, second text | 15 | 394.84 ± 0.2% | 430.41 ± 0.1% | 619.95 ± 0.4% | 39.57 ± 1.3% | 623.06 ± 4.2% | 898.93 ± 1.2% | 15428.31 ± 0.1% | 394.74 ± 0.4% | 0.92 | 1.00 | 9.98 | 0.63 |
| other: a heading's start tag | 13 | 321.10 ± 0.2% | 326.38 ± 0.7% | 421.26 ± 0.6% | 44.78 ± 0.3% | 608.36 ± 2.0% | 864.62 ± 0.3% | 18604.12 ± 0.1% | 321.27 ± 0.4% | 0.98 | 1.00 | 7.17 | 0.53 |
| other: a whole word | 11 | 515.71 ± 0.4% | 548.00 ± 0.4% | 870.39 ± 0.3% | 121.10 ± 1.2% | 544.50 ± 2.1% | 838.33 ± 0.7% | 26567.74 ± 1.8% | 515.07 ± 0.2% | 0.94 | 1.00 | 4.26 | 0.95 |
| other: a line's first word, second text | 17 | 501.36 ± 1.1% | 533.50 ± 0.4% | 845.61 ± 0.2% | 129.11 ± 0.3% | 690.45 ± 0.9% | refused | refused | 502.08 ± 0.7% | 0.94 | 1.00 | 3.88 | 0.73 |
| other: fourteen octets before an x | 16 | 102.31 ± 0.3% | 145.91 ± 0.6% | 164.90 ± 0.9% | 15.03 ± 0.4% | 439.28 ± 3.2% | 417.11 ± 1.4% | 13006.84 ± 0.1% | 102.35 ± 0.8% | 0.70 | 1.00 | 6.81 | 0.23 |
| other: a Greek word | 8 | 457.30 ± 0.3% | 598.98 ± 0.4% | 1061.83 ± 0.5% | 59.22 ± 0.6% | 1342.02 ± 3.3% | 1758.55 ± 0.7% | refused | 457.48 ± 0.3% | 0.76 | 1.00 | 7.72 | 0.34 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17123.86 ± 2.8% | not timed | not timed | 15978.79 ± 1.8% | 2124.47 ± 16.2% | not timed | not timed | 16921.11 ± 1.1% | | 1.01 | 1.07 | 8.06 |
| 01-literal/sherlock-casei-en | 522 | 11787.64 ± 2.7% | not timed | not timed | 3592.07 ± 0.2% | 31.70 ± 0.3% | not timed | not timed | 11827.74 ± 2.5% | | 1.00 | 3.28 | 371.80 |
| 01-literal/sherlock-ru | 724 | 17941.43 ± 0.9% | not timed | not timed | 17176.83 ± 1.1% | 1452.37 ± 10.5% | not timed | not timed | 17943.11 ± 0.7% | | 1.00 | 1.04 | 12.35 |
| 01-literal/sherlock-casei-ru | 746 | 6162.58 ± 0.3% | not timed | not timed | 3325.10 ± 0.1% | 31.66 ± 1.2% | not timed | not timed | 6159.68 ± 0.4% | | 1.00 | 1.85 | 194.63 |
| 01-literal/sherlock-zh | 30 | 18187.92 ± 1.1% | not timed | not timed | 18586.51 ± 1.6% | 2872.49 ± 5.1% | not timed | not timed | 18253.11 ± 0.9% | | 1.00 | 0.98 | 6.33 |
| 02-literal-alternate/sherlock-en | 714 | 6142.11 ± 0.2% | not timed | not timed | 3934.75 ± 0.1% | 16.62 ± 0.2% | not timed | not timed | 6143.06 ± 0.3% | | 1.00 | 1.56 | 369.63 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1976.20 ± 1.5% | not timed | not timed | 698.62 ± 0.3% | 11.05 ± 0.2% | not timed | not timed | 1980.74 ± 1.0% | | 1.00 | 2.83 | 178.78 |
| 02-literal-alternate/sherlock-ru | 899 | 5538.29 ± 0.7% | not timed | not timed | 3246.67 ± 0.2% | 22.68 ± 0.1% | not timed | not timed | 5558.74 ± 0.2% | | 1.00 | 1.71 | 244.16 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2055.47 ± 0.5% | not timed | not timed | 1231.11 ± 0.6% | 9.15 ± 0.1% | not timed | not timed | 2057.95 ± 0.5% | | 1.00 | 1.67 | 224.65 |
| 02-literal-alternate/sherlock-zh | 207 | 7331.58 ± 0.2% | not timed | not timed | 4155.18 ± 0.2% | 31.53 ± 0.1% | not timed | not timed | 7334.90 ± 0.3% | | 1.00 | 1.76 | 232.52 |
| 03-date/ascii | 111817 | 132.34 ± 0.8% | not timed | not timed | 95.86 ± 0.1% | 0.20 ± 3.1% | not timed | not timed | 133.17 ± 0.8% | | 0.99 | 1.38 | 656.03 |
| 04-ruff-noqa/real | 84 | 444.83 ± 0.1% | not timed | not timed | 467.37 ± 0.0% | 19.49 ± 1.5% | not timed | not timed | 445.76 ± 0.1% | | 1.00 | 0.95 | 22.82 |
| 04-ruff-noqa/tweaked | 44 | 842.30 ± 0.2% | not timed | not timed | 467.93 ± 0.1% | 363.25 ± 1.4% | not timed | not timed | 840.60 ± 0.1% | | 1.00 | 1.80 | 2.32 |
| 05-lexer-veryl/single | 124800 | 5.44 ± 0.5% | not timed | not timed | 5.20 ± 0.2% | 0.21 ± 3.8% | not timed | not timed | 5.25 ± 0.3% | | 1.04 | 1.05 | 26.46 |
| 06-cloud-flare-redos/original | 107 | 445.09 ± 0.2% | not timed | not timed | 214.74 ± 0.2% | 24.83 ± 0.2% | not timed | not timed | 445.12 ± 0.2% | | 1.00 | 2.07 | 17.92 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.84 ± 0.2% | not timed | not timed | 228.89 ± 0.1% | 26.75 ± 0.2% | not timed | not timed | 445.51 ± 0.1% | | 1.00 | 1.95 | 16.66 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.60 ± 0.4% | not timed | not timed | 255.17 ± 0.1% | 28.86 ± 0.1% | not timed | not timed | 627.35 ± 0.4% | | 1.00 | 2.46 | 21.75 |
| 07-unicode-character-data/parse-line | 558784 | 229.43 ± 2.8% | not timed | not timed | 181.99 ± 1.5% | 41.83 ± 11.0% | not timed | not timed | 236.06 ± 3.0% | | 0.97 | 1.26 | 5.49 |
| 08-words/all-english | 56691 | 124.51 ± 0.8% | not timed | not timed | 83.19 ± 0.1% | 11.64 ± 9.5% | not timed | not timed | 125.41 ± 0.4% | | 0.99 | 1.50 | 10.70 |
| 08-words/long-english | 839 | 616.98 ± 0.2% | not timed | not timed | 597.22 ± 0.2% | 32.42 ± 0.2% | not timed | not timed | 617.70 ± 1.4% | | 1.00 | 1.03 | 19.03 |
| 09-aws-keys/full | 0 | 1000.86 ± 0.1% | not timed | not timed | 474.41 ± 0.1% | 64.16 ± 0.1% | not timed | not timed | 1001.50 ± 0.1% | | 1.00 | 2.11 | 15.60 |
| 09-aws-keys/quick | 0 | 958.46 ± 0.3% | not timed | not timed | 997.46 ± 0.4% | 418.86 ± 2.0% | not timed | not timed | 958.58 ± 0.4% | | 1.00 | 0.96 | 2.29 |
| 10-bounded-repeat/letters-en | 1833 | 580.01 ± 3.2% | not timed | not timed | 516.23 ± 0.4% | 19.60 ± 0.2% | not timed | not timed | 577.60 ± 0.7% | | 1.00 | 1.12 | 29.59 |
| 10-bounded-repeat/letters-ru | 3475 | 506.11 ± 1.5% | not timed | not timed | 479.58 ± 0.2% | 21.58 ± 10.6% | not timed | not timed | 508.06 ± 1.0% | | 1.00 | 1.06 | 23.45 |
| 10-bounded-repeat/context | 53 | 107.68 ± 2.1% | not timed | not timed | 65.74 ± 0.5% | 19.79 ± 0.4% | not timed | not timed | 107.11 ± 2.0% | | 1.01 | 1.64 | 5.44 |
| 10-bounded-repeat/capitals | 11 | 634.28 ± 8.2% | not timed | not timed | 616.66 ± 0.1% | 36.59 ± 0.1% | not timed | not timed | 636.81 ± 8.4% | | 1.00 | 1.03 | 17.33 |
| 11-unstructured-to-json/extract | 600 | 90.01 ± 1.2% | not timed | not timed | 76.61 ± 0.1% | 48.95 ± 1.1% | not timed | not timed | 90.03 ± 0.5% | | 1.00 | 1.17 | 1.84 |
| 12-dictionary/single | 1 | 559.44 ± 1.6% | not timed | not timed | 563.03 ± 0.1% | 0.41 ± 0.1% | not timed | not timed | 561.08 ± 1.7% | | 1.00 | 0.99 | 1367.38 |
| 14-quadratic/1x | 100 | 22.71 ± 1.0% | not timed | not timed | 10.01 ± 0.2% | 0.95 ± 4.7% | not timed | not timed | 22.76 ± 2.8% | | 1.00 | 2.27 | 23.90 |
| 14-quadratic/2x | 200 | 20.10 ± 0.8% | not timed | not timed | 5.55 ± 0.1% | 0.49 ± 0.5% | not timed | not timed | 20.19 ± 1.3% | | 1.00 | 3.62 | 41.10 |
| 14-quadratic/10x | 1000 | 12.47 ± 0.4% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.7% | not timed | not timed | 12.43 ± 0.3% | | 1.00 | 10.28 | 108.11 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.09 ± 2.7% | not timed | not timed | 0.34 ± 0.9% | 0.54 ± 4.0% | not timed | not timed | 1.09 ± 0.6% | | 0.99 | 3.19 | 2.02 |
| 04-ruff-noqa/compile-real | 1 | 108.35 ± 0.4% | not timed | not timed | 13.64 ± 0.4% | 137.05 ± 3.3% | not timed | not timed | 108.22 ± 1.6% | | 1.00 | 7.94 | 0.79 |
| 05-lexer-veryl/compile-single | 1 | 14.68 ± 1.4% | not timed | not timed | 2.53 ± 0.6% | 6.35 ± 1.5% | not timed | not timed | 14.59 ± 2.0% | | 1.01 | 5.81 | 2.31 |
| 07-unicode-character-data/compile | 1 | 118.31 ± 1.6% | not timed | not timed | 25.88 ± 0.4% | 35.82 ± 1.5% | not timed | not timed | 118.65 ± 1.2% | | 1.00 | 4.57 | 3.30 |
| 09-aws-keys/compile-full | 1 | 54.28 ± 0.3% | not timed | not timed | 8.24 ± 0.5% | 22.98 ± 1.1% | not timed | not timed | 54.20 ± 0.3% | | 1.00 | 6.58 | 2.36 |
| 09-aws-keys/compile-quick | 1 | 188.43 ± 1.1% | not timed | not timed | 47.70 ± 0.5% | 130.26 ± 4.1% | not timed | not timed | 188.65 ± 1.4% | | 1.00 | 3.95 | 1.45 |
| 10-bounded-repeat/compile-context | 1 | 63.30 ± 1.8% | not timed | not timed | 11.11 ± 0.2% | 15.79 ± 1.2% | not timed | not timed | 64.02 ± 1.5% | | 0.99 | 5.70 | 4.01 |
| 10-bounded-repeat/compile-capitals | 1 | 78.81 ± 0.6% | not timed | not timed | 8.03 ± 0.4% | 23.53 ± 3.6% | not timed | not timed | 78.26 ± 2.7% | | 1.01 | 9.81 | 3.35 |
| 11-unstructured-to-json/compile | 1 | 184.43 ± 1.4% | not timed | not timed | 40.46 ± 0.4% | 67.25 ± 2.4% | not timed | not timed | 184.23 ± 1.4% | | 1.00 | 4.56 | 2.74 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.2% | not timed | not timed | 0.07 ± 2.9% | 0.09 ± 24.1% | not timed | not timed | 0.35 ± 0.3% | | 0.99 | 5.11 | 3.85 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.45 ± 5.4% | not timed | not timed | 6.57 ± 0.1% | 0.55 ± 25.2% | not timed | not timed | 7.47 ± 0.5% | | 1.00 | 1.13 | 13.51 |
| dictionary/search/english-10 | 690 | 426.55 ± 6.3% | not timed | not timed | 165.07 ± 0.7% | 0.00 ± 0.7% | not timed | not timed | 425.14 ± 6.7% | | 1.00 | 2.58 | 165144.93 |
| dictionary/search/english-15 | 15 | 559.95 ± 1.5% | not timed | not timed | 560.36 ± 0.1% | 0.37 ± 0.1% | not timed | not timed | 560.54 ± 1.3% | | 1.00 | 1.00 | 1522.48 |
| folly/awyer-inn-busted | 1 | 21088.08 ± 0.1% | not timed | not timed | 142.47 ± 0.1% | 43.92 ± 6.5% | not timed | not timed | 21167.85 ± 0.5% | | 1.00 | 148.02 | 480.16 |
| folly/literal-never-match-rare | 0 | 21111.83 ± 0.3% | not timed | not timed | 19901.18 ± 0.5% | 40643.64 ± 0.8% | not timed | not timed | 21073.80 ± 0.4% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12790.82 ± 2.0% | not timed | not timed | 19820.74 ± 0.1% | 2197.82 ± 0.7% | not timed | not timed | 12809.24 ± 1.6% | | 1.00 | 0.65 | 5.82 |
| folly/literal-never-match-tricksy | 1 | 8943.73 ± 0.2% | not timed | not timed | 4401.29 ± 0.2% | 3055.65 ± 0.1% | not timed | not timed | 8960.81 ± 0.1% | | 1.00 | 2.03 | 2.93 |
| grep/every-line | 239963 | 1306.11 ± 0.5% | not timed | not timed | 956.09 ± 0.2% | 383.79 ± 18.9% | not timed | not timed | 1309.55 ± 1.1% | | 1.00 | 1.37 | 3.40 |
| grep/long-words-ascii | 5073 | 527.14 ± 0.1% | not timed | not timed | 469.75 ± 0.1% | 46.33 ± 7.8% | not timed | not timed | 524.88 ± 0.3% | | 1.00 | 1.12 | 11.38 |
| imported/leipzig/twain | 811 | 18958.89 ± 0.7% | not timed | not timed | 19567.00 ± 0.7% | 11874.22 ± 21.2% | not timed | not timed | 18976.30 ± 1.4% | | 1.00 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9650.80 ± 1.7% | not timed | not timed | 4244.34 ± 0.1% | 37.67 ± 0.7% | not timed | not timed | 9703.49 ± 1.3% | | 0.99 | 2.27 | 256.17 |
| imported/leipzig/shing | 1540 | 14400.37 ± 5.2% | not timed | not timed | 13362.33 ± 1.7% | 33.98 ± 4.0% | not timed | not timed | 14682.85 ± 3.7% | | 0.98 | 1.08 | 423.73 |
| imported/leipzig/huck-saw | 262 | 8266.97 ± 3.2% | not timed | not timed | 5599.33 ± 0.2% | 31.74 ± 0.1% | not timed | not timed | 8443.23 ± 2.9% | | 0.98 | 1.48 | 260.48 |
| imported/leipzig/word-ending-nn | 262 | 602.71 ± 0.4% | not timed | not timed | 615.76 ± 0.2% | 24.82 ± 0.2% | not timed | not timed | 603.81 ± 0.2% | | 1.00 | 0.98 | 24.29 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10186.05 ± 0.5% | not timed | not timed | 4467.38 ± 0.6% | 11.50 ± 0.1% | not timed | not timed | 10228.03 ± 1.0% | | 1.00 | 2.28 | 885.95 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7829.29 ± 1.7% | not timed | not timed | 5486.29 ± 0.2% | 16.83 ± 0.0% | not timed | not timed | 7945.32 ± 1.9% | | 0.99 | 1.43 | 465.23 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4191.14 ± 0.9% | not timed | not timed | 416.66 ± 0.6% | 11.09 ± 0.0% | not timed | not timed | 4182.27 ± 1.6% | | 1.00 | 10.06 | 378.02 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7386.06 ± 1.9% | not timed | not timed | 615.21 ± 0.1% | 11.14 ± 0.0% | not timed | not timed | 7427.43 ± 3.4% | | 0.99 | 12.01 | 663.23 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7167.39 ± 3.4% | not timed | not timed | 615.27 ± 0.1% | 9.74 ± 0.1% | not timed | not timed | 7311.26 ± 2.9% | | 0.98 | 11.65 | 735.57 |
| imported/leipzig/tom-river | 2 | 6528.02 ± 1.8% | not timed | not timed | 5146.13 ± 0.1% | 30.94 ± 0.0% | not timed | not timed | 6612.94 ± 1.9% | | 0.99 | 1.27 | 211.01 |
| imported/leipzig/ing | 78424 | 602.75 ± 0.5% | not timed | not timed | 572.39 ± 0.1% | 28.07 ± 3.6% | not timed | not timed | 602.33 ± 0.6% | | 1.00 | 1.05 | 21.47 |
| imported/leipzig/ing-whitespace | 55248 | 1925.49 ± 1.7% | not timed | not timed | 2059.38 ± 2.9% | 20.51 ± 2.8% | not timed | not timed | 1944.49 ± 0.7% | | 0.99 | 0.93 | 93.88 |
| imported/leipzig/awyer-inn | 209 | 6350.04 ± 1.5% | not timed | not timed | 4279.44 ± 0.1% | 22.53 ± 0.1% | not timed | not timed | 6401.04 ± 1.4% | | 0.99 | 1.48 | 281.79 |
| imported/leipzig/quotes-bounded | 8886 | 2392.33 ± 1.6% | not timed | not timed | 3010.30 ± 3.8% | 38.28 ± 0.1% | not timed | not timed | 2397.59 ± 0.6% | | 1.00 | 0.79 | 62.49 |
| imported/leipzig/non-ascii-alternate | 2 | 12814.48 ± 3.1% | not timed | not timed | 5660.65 ± 0.2% | 50.94 ± 0.1% | not timed | not timed | 12926.83 ± 2.7% | | 0.99 | 2.26 | 251.54 |
| imported/leipzig/math-symbols | 69 | 1989.28 ± 0.5% | not timed | not timed | 614.55 ± 0.1% | 36.52 ± 0.1% | not timed | not timed | 1987.37 ± 1.1% | | 1.00 | 3.24 | 54.46 |
| imported/leipzig/bounded-strings-ending-z | 0 | 567.33 ± 0.1% | not timed | not timed | 617.62 ± 0.1% | 22.43 ± 0.2% | not timed | not timed | 573.70 ± 0.1% | | 0.99 | 0.92 | 25.30 |
| imported/lh3lh3-reb/uri | 17549 | 913.13 ± 0.2% | not timed | not timed | 1074.55 ± 1.9% | 27.94 ± 2.2% | not timed | not timed | 914.42 ± 0.9% | | 1.00 | 0.85 | 32.68 |
| imported/lh3lh3-reb/email | 15057 | 1319.33 ± 0.1% | not timed | not timed | 1166.87 ± 0.1% | 30.93 ± 2.8% | not timed | not timed | 1324.31 ± 0.2% | | 1.00 | 1.13 | 42.66 |
| imported/lh3lh3-reb/date | 668 | 1099.66 ± 0.3% | not timed | not timed | 1041.07 ± 0.3% | 51.63 ± 3.8% | not timed | not timed | 1102.93 ± 0.3% | | 1.00 | 1.06 | 21.30 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 658.12 ± 0.1% | not timed | not timed | 424.93 ± 0.1% | 15.80 ± 1.3% | not timed | not timed | 658.09 ± 0.2% | | 1.00 | 1.55 | 41.65 |
| imported/mariomka/email | 92 | 23554.78 ± 1.0% | not timed | not timed | 29582.45 ± 0.9% | 32.85 ± 0.0% | not timed | not timed | 23643.10 ± 1.0% | | 1.00 | 0.80 | 716.95 |
| imported/mariomka/uri | 5301 | 5547.67 ± 0.9% | not timed | not timed | 6064.23 ± 0.7% | 32.82 ± 0.6% | not timed | not timed | 5576.81 ± 1.5% | | 0.99 | 0.91 | 169.01 |
| imported/mariomka/ip | 5 | 2564.61 ± 2.8% | not timed | not timed | 2950.87 ± 0.4% | 21.01 ± 0.2% | not timed | not timed | 2560.08 ± 3.4% | | 1.00 | 0.87 | 122.05 |
| imported/rsc/no-exponential | 0 | 601.17 ± 0.1% | not timed | not timed | 319.69 ± 0.1% | 23.84 ± 0.1% | not timed | not timed | 608.01 ± 0.1% | | 0.99 | 1.88 | 25.22 |
| imported/rsc/literal | 1 | 2376.02 ± 2.2% | not timed | not timed | 1619.58 ± 1.8% | 185.76 ± 18.6% | not timed | not timed | 2383.75 ± 5.6% | | 1.00 | 1.47 | 12.79 |
| imported/rsc/not-literal | 2 | 876.38 ± 0.1% | not timed | not timed | 729.26 ± 0.3% | 46.25 ± 7.6% | not timed | not timed | 877.13 ± 2.8% | | 1.00 | 1.20 | 18.95 |
| imported/rsc/match-class | 1 | 1722.81 ± 3.0% | not timed | not timed | 1633.23 ± 0.2% | 58.34 ± 7.0% | not timed | not timed | 1725.56 ± 0.1% | | 1.00 | 1.05 | 29.53 |
| imported/rsc/match-class-in-range | 1 | 1726.58 ± 0.2% | not timed | not timed | 2400.79 ± 4.6% | 59.93 ± 8.6% | not timed | not timed | 1717.49 ± 0.3% | | 1.01 | 0.72 | 28.81 |
| imported/rsc/match-class-unicode | 1 | 552.55 ± 0.4% | not timed | not timed | 514.01 ± 0.1% | 72.48 ± 5.2% | not timed | not timed | 551.55 ± 3.4% | | 1.00 | 1.07 | 7.62 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1444.34 ± 0.2% | not timed | not timed | 942.20 ± 0.1% | 229.04 ± 0.7% | not timed | not timed | 1447.10 ± 0.2% | | 1.00 | 1.53 | 6.31 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21616.90 ± 0.5% | not timed | not timed | 14234.59 ± 0.1% | 3440.78 ± 0.5% | not timed | not timed | 21619.25 ± 0.9% | | 1.00 | 1.52 | 6.28 |
| imported/rsc/anchored-literal-short-match | 4 | 710.84 ± 1.5% | not timed | not timed | 488.98 ± 0.2% | 83.90 ± 5.6% | not timed | not timed | 718.21 ± 1.4% | | 0.99 | 1.45 | 8.47 |
| imported/rsc/anchored-literal-long-match | 4 | 10679.73 ± 0.7% | not timed | not timed | 7276.67 ± 0.3% | 1227.25 ± 2.9% | not timed | not timed | 10782.38 ± 0.3% | | 0.99 | 1.47 | 8.70 |
| imported/rsc/one-pass-short | 17 | 427.46 ± 6.1% | not timed | not timed | 219.67 ± 0.2% | 29.90 ± 11.4% | not timed | not timed | 424.82 ± 2.1% | | 1.01 | 1.95 | 14.30 |
| imported/rsc/one-pass-short-not | 17 | 280.82 ± 2.6% | not timed | not timed | 224.28 ± 0.2% | 29.83 ± 11.3% | not timed | not timed | 281.20 ± 1.6% | | 1.00 | 1.25 | 9.41 |
| imported/rsc/one-pass-long-prefix | 26 | 378.03 ± 2.2% | not timed | not timed | 286.18 ± 0.1% | 108.19 ± 18.0% | not timed | not timed | 386.35 ± 8.8% | | 0.98 | 1.32 | 3.49 |
| imported/rsc/one-pass-long-prefix-not | 26 | 383.20 ± 2.3% | not timed | not timed | 283.42 ± 0.2% | 64.27 ± 18.8% | not timed | not timed | 376.43 ± 1.9% | | 1.02 | 1.35 | 5.96 |
| imported/rsc/long-needle1 | 31 | 21898.64 ± 0.1% | not timed | not timed | 20172.33 ± 0.1% | 3.75 ± 0.2% | not timed | not timed | 21897.90 ± 0.5% | | 1.00 | 1.09 | 5840.49 |
| imported/rsc/long-needle2 | 31 | 22062.49 ± 0.2% | not timed | not timed | 216.18 ± 0.2% | 3.74 ± 0.1% | not timed | not timed | 22055.78 ± 0.1% | | 1.00 | 102.06 | 5900.68 |
| imported/rsc/easy0-32 | 26 | 1415.25 ± 0.5% | not timed | not timed | 1463.78 ± 0.3% | 148.08 ± 21.0% | not timed | not timed | 1416.13 ± 2.3% | | 1.00 | 0.97 | 9.56 |
| imported/rsc/easy0-1k | 26 | 12942.02 ± 1.7% | not timed | not timed | 12377.97 ± 0.4% | 2300.15 ± 13.1% | not timed | not timed | 12945.09 ± 2.1% | | 1.00 | 1.05 | 5.63 |
| imported/rsc/easy0-32k | 26 | 22641.83 ± 0.1% | not timed | not timed | 20486.79 ± 0.1% | 18766.13 ± 0.2% | not timed | not timed | 22685.92 ± 0.1% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21187.50 ± 2.7% | not timed | not timed | 19256.29 ± 3.1% | 35587.09 ± 3.9% | not timed | not timed | 20900.00 ± 0.4% | | 1.01 | 1.10 | 0.60 |
| imported/rsc/easy1-32 | 19 | 811.99 ± 2.5% | not timed | not timed | 631.55 ± 0.1% | 129.87 ± 16.6% | not timed | not timed | 813.70 ± 2.0% | | 1.00 | 1.29 | 6.25 |
| imported/rsc/easy1-1k | 19 | 16688.55 ± 5.1% | not timed | not timed | 12784.18 ± 0.3% | 2481.00 ± 15.2% | not timed | not timed | 16682.18 ± 2.2% | | 1.00 | 1.31 | 6.73 |
| imported/rsc/easy1-32k | 19 | 522406.65 ± 2.2% | not timed | not timed | 404506.78 ± 0.3% | 20451.62 ± 33.6% | not timed | not timed | 522987.95 ± 0.1% | | 1.00 | 1.29 | 25.54 |
| imported/rsc/easy1-1mb | 19 | 16771250.10 ± 0.1% | not timed | not timed | 12989112.95 ± 0.2% | 35098.32 ± 3.4% | not timed | not timed | 16768721.25 ± 0.2% | | 1.00 | 1.29 | 477.84 |
| imported/rsc/medium-32 | 27 | 782.97 ± 7.7% | not timed | not timed | 626.39 ± 0.2% | 69.93 ± 1.3% | not timed | not timed | 786.14 ± 0.2% | | 1.00 | 1.25 | 11.20 |
| imported/rsc/medium-1k | 27 | 13957.28 ± 0.5% | not timed | not timed | 11086.88 ± 0.1% | 71.97 ± 0.1% | not timed | not timed | 14006.00 ± 0.4% | | 1.00 | 1.26 | 193.93 |
| imported/rsc/medium-32k | 27 | 434420.18 ± 0.3% | not timed | not timed | 350357.37 ± 0.3% | 48.75 ± 0.2% | not timed | not timed | 435963.15 ± 0.1% | | 1.00 | 1.24 | 8911.01 |
| imported/rsc/medium-1mb | 27 | 13967248.22 ± 0.2% | not timed | not timed | 11232824.42 ± 0.6% | 48.68 ± 0.2% | not timed | not timed | 13963366.21 ± 0.2% | | 1.00 | 1.24 | 286922.93 |
| imported/rsc/hard-32 | 58 | 424.60 ± 2.0% | not timed | not timed | 365.63 ± 0.2% | 49.65 ± 8.9% | not timed | not timed | 422.73 ± 0.3% | | 1.00 | 1.16 | 8.55 |
| imported/rsc/hard-1k | 27 | 13630.11 ± 0.1% | not timed | not timed | 11436.79 ± 0.2% | 40.75 ± 0.2% | not timed | not timed | 13678.80 ± 0.1% | | 1.00 | 1.19 | 334.49 |
| imported/rsc/hard-32k | 27 | 425779.87 ± 0.1% | not timed | not timed | 363461.59 ± 0.8% | 29.36 ± 0.1% | not timed | not timed | 427056.35 ± 0.2% | | 1.00 | 1.17 | 14502.02 |
| imported/rsc/hard-1mb | 51 | 8483920.73 ± 0.1% | not timed | not timed | 7236365.41 ± 0.1% | 29.36 ± 0.1% | not timed | not timed | 8474270.05 ± 0.0% | | 1.00 | 1.17 | 288992.54 |
| imported/rsc/reallyhard0-32 | 58 | 268.52 ± 2.8% | not timed | not timed | 220.68 ± 0.1% | 49.67 ± 7.2% | not timed | not timed | 268.48 ± 0.3% | | 1.00 | 1.22 | 5.41 |
| imported/rsc/reallyhard0-1k | 27 | 585.42 ± 0.4% | not timed | not timed | 584.49 ± 0.1% | 40.79 ± 0.1% | not timed | not timed | 582.05 ± 0.1% | | 1.01 | 1.00 | 14.35 |
| imported/rsc/reallyhard0-32k | 27 | 604.01 ± 0.4% | not timed | not timed | 618.43 ± 0.1% | 29.34 ± 0.1% | not timed | not timed | 599.85 ± 0.4% | | 1.01 | 0.98 | 20.59 |
| imported/rsc/reallyhard0-1mb | 51 | 573.35 ± 0.9% | not timed | not timed | 613.31 ± 0.1% | 29.37 ± 0.1% | not timed | not timed | 561.63 ± 0.8% | | 1.02 | 0.93 | 19.52 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.14 ± 4.1% | not timed | not timed | 195.72 ± 0.4% | 60.75 ± 8.8% | not timed | not timed | 292.02 ± 1.9% | | 1.00 | 1.49 | 4.81 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6895.99 ± 0.3% | not timed | not timed | 5920.80 ± 0.2% | 34.48 ± 1.6% | not timed | not timed | 6922.41 ± 0.1% | | 1.00 | 1.16 | 199.98 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21746.65 ± 0.3% | not timed | not timed | 19357.86 ± 0.1% | 25.02 ± 0.2% | not timed | not timed | 21795.68 ± 0.2% | | 1.00 | 1.12 | 869.28 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21222.80 ± 0.8% | not timed | not timed | 19664.79 ± 1.7% | 25.04 ± 0.5% | not timed | not timed | 21374.50 ± 1.0% | | 0.99 | 1.08 | 847.65 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.09 ± 1.9% | not timed | not timed | 211.99 ± 0.4% | 61.33 ± 16.5% | not timed | not timed | 285.40 ± 2.3% | | 1.00 | 1.34 | 4.65 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5867.98 ± 0.1% | not timed | not timed | 6163.84 ± 0.2% | 34.47 ± 0.2% | not timed | not timed | 5877.09 ± 0.1% | | 1.00 | 0.95 | 170.26 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21155.70 ± 0.1% | not timed | not timed | 19296.21 ± 0.3% | 24.41 ± 5.8% | not timed | not timed | 21161.81 ± 0.1% | | 1.00 | 1.10 | 866.52 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20305.98 ± 0.6% | not timed | not timed | 18854.00 ± 1.5% | 24.83 ± 1.3% | not timed | not timed | 20437.94 ± 0.4% | | 0.99 | 1.08 | 817.66 |
| imported/sherlock/name-sherlock | 776 | 19693.32 ± 2.1% | not timed | not timed | 18591.86 ± 0.7% | 9962.33 ± 20.8% | not timed | not timed | 19710.49 ± 1.8% | | 1.00 | 1.06 | 1.98 |
| imported/sherlock/name-holmes | 2766 | 14651.66 ± 1.9% | not timed | not timed | 15609.69 ± 0.2% | 3140.65 ± 15.5% | not timed | not timed | 14808.65 ± 2.0% | | 0.99 | 0.94 | 4.67 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19656.84 ± 2.0% | not timed | not timed | 18571.62 ± 0.2% | 7998.71 ± 16.7% | not timed | not timed | 19682.79 ± 2.1% | | 1.00 | 1.06 | 2.46 |
| imported/sherlock/name-sherlock-casei | 816 | 15386.80 ± 0.2% | not timed | not timed | 4017.75 ± 0.1% | 32.13 ± 0.2% | not timed | not timed | 15405.53 ± 0.4% | | 1.00 | 3.83 | 478.86 |
| imported/sherlock/name-holmes-casei | 2802 | 9296.19 ± 5.6% | not timed | not timed | 3308.99 ± 0.1% | 37.28 ± 0.0% | not timed | not timed | 9288.95 ± 2.0% | | 1.00 | 2.81 | 249.36 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12232.07 ± 0.3% | not timed | not timed | 3949.46 ± 0.1% | 32.42 ± 0.3% | not timed | not timed | 12253.73 ± 0.3% | | 1.00 | 3.10 | 377.34 |
| imported/sherlock/name-whitespace | 1461 | 15262.87 ± 7.4% | not timed | not timed | 14594.96 ± 0.3% | 7038.25 ± 27.0% | not timed | not timed | 15218.28 ± 6.3% | | 1.00 | 1.05 | 2.17 |
| imported/sherlock/name-alt1 | 1142 | 11590.16 ± 0.2% | not timed | not timed | 16507.81 ± 0.8% | 4069.93 ± 18.4% | not timed | not timed | 11583.75 ± 2.6% | | 1.00 | 0.70 | 2.85 |
| imported/sherlock/name-alt2 | 3542 | 8869.77 ± 0.1% | not timed | not timed | 3825.70 ± 0.2% | 31.17 ± 0.1% | not timed | not timed | 8872.57 ± 0.3% | | 1.00 | 2.32 | 284.57 |
| imported/sherlock/name-alt3 | 4507 | 5548.98 ± 0.3% | not timed | not timed | 3630.47 ± 0.1% | 9.95 ± 0.1% | not timed | not timed | 5558.51 ± 0.3% | | 1.00 | 1.53 | 557.41 |
| imported/sherlock/name-alt3-casei | 4593 | 1511.11 ± 1.8% | not timed | not timed | 285.67 ± 0.1% | 6.40 ± 0.1% | not timed | not timed | 1521.67 ± 1.3% | | 0.99 | 5.29 | 236.20 |
| imported/sherlock/name-alt4 | 3686 | 6392.29 ± 0.2% | not timed | not timed | 3785.56 ± 0.1% | 30.83 ± 0.1% | not timed | not timed | 6396.90 ± 0.1% | | 1.00 | 1.69 | 207.35 |
| imported/sherlock/name-alt4-casei | 4254 | 2794.91 ± 2.6% | not timed | not timed | 2586.84 ± 0.1% | 19.80 ± 0.4% | not timed | not timed | 2802.12 ± 1.8% | | 1.00 | 1.08 | 141.15 |
| imported/sherlock/name-alt5 | 4028 | 6364.31 ± 0.2% | not timed | not timed | 3750.82 ± 0.2% | 21.83 ± 0.1% | not timed | not timed | 6363.72 ± 0.3% | | 1.00 | 1.70 | 291.50 |
| imported/sherlock/name-alt5-casei | 4104 | 3487.32 ± 1.7% | not timed | not timed | 2224.01 ± 0.4% | 14.33 ± 0.2% | not timed | not timed | 3496.78 ± 0.5% | | 1.00 | 1.57 | 243.43 |
| imported/sherlock/no-match-uncommon | 0 | 21588.95 ± 0.4% | not timed | not timed | 19591.11 ± 0.4% | 36228.80 ± 0.5% | not timed | not timed | 21598.59 ± 0.2% | | 1.00 | 1.10 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19457.84 ± 0.3% | not timed | not timed | 19600.74 ± 0.5% | 1242.63 ± 1.1% | not timed | not timed | 19429.03 ± 0.2% | | 1.00 | 0.99 | 15.66 |
| imported/sherlock/no-match-really-common | 0 | 15235.30 ± 0.3% | not timed | not timed | 18738.80 ± 1.0% | 1244.32 ± 0.5% | not timed | not timed | 15235.11 ± 0.6% | | 1.00 | 0.81 | 12.24 |
| imported/sherlock/the-lower | 21654 | 2228.04 ± 2.0% | not timed | not timed | 2338.12 ± 0.3% | 238.31 ± 14.7% | not timed | not timed | 2238.90 ± 1.4% | | 1.00 | 0.95 | 9.35 |
| imported/sherlock/the-upper | 2223 | 12230.81 ± 3.1% | not timed | not timed | 13605.87 ± 0.4% | 2548.10 ± 23.2% | not timed | not timed | 12245.49 ± 1.8% | | 1.00 | 0.90 | 4.80 |
| imported/sherlock/the-casei | 23961 | 1937.59 ± 0.3% | not timed | not timed | 1313.39 ± 0.1% | 34.70 ± 35.9% | not timed | not timed | 1938.01 ± 1.3% | | 1.00 | 1.48 | 55.83 |
| imported/sherlock/everything-greedy | 581881 | 279.34 ± 0.7% | not timed | not timed | 165.04 ± 0.0% | 28.95 ± 34.3% | not timed | not timed | 279.27 ± 1.5% | | 1.00 | 1.69 | 9.65 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.07 ± 0.1% | not timed | not timed | 212.67 ± 0.5% | 32.97 ± 0.2% | not timed | not timed | 490.56 ± 0.4% | | 1.00 | 2.31 | 14.92 |
| imported/sherlock/letters | 447175 | 59.94 ± 0.6% | not timed | not timed | 33.18 ± 0.2% | 6.36 ± 7.1% | not timed | not timed | 60.19 ± 0.5% | | 1.00 | 1.81 | 9.42 |
| imported/sherlock/letters-upper | 14180 | 443.35 ± 1.3% | not timed | not timed | 368.50 ± 3.5% | 29.62 ± 22.2% | not timed | not timed | 445.88 ± 0.2% | | 0.99 | 1.20 | 14.97 |
| imported/sherlock/letters-lower | 432995 | 60.93 ± 1.1% | not timed | not timed | 33.68 ± 0.1% | 5.71 ± 20.4% | not timed | not timed | 61.39 ± 0.4% | | 0.99 | 1.81 | 10.67 |
| imported/sherlock/words | 447639 | 112.54 ± 2.6% | not timed | not timed | 83.05 ± 0.3% | 14.10 ± 2.9% | not timed | not timed | 112.63 ± 0.7% | | 1.00 | 1.36 | 7.98 |
| imported/sherlock/before-holmes | 4073 | 10339.75 ± 0.6% | not timed | not timed | 8495.38 ± 0.2% | 23.87 ± 2.0% | not timed | not timed | 10325.71 ± 0.1% | | 1.00 | 1.22 | 433.25 |
| imported/sherlock/before-after-holmes | 2593 | 9742.75 ± 0.5% | not timed | not timed | 9558.35 ± 0.4% | 24.18 ± 0.8% | not timed | not timed | 9766.71 ± 0.8% | | 1.00 | 1.02 | 403.00 |
| imported/sherlock/holmes-cochar-watson | 150 | 5223.31 ± 0.3% | not timed | not timed | 3428.94 ± 0.2% | 31.08 ± 0.2% | not timed | not timed | 5230.93 ± 0.4% | | 1.00 | 1.52 | 168.06 |
| imported/sherlock/holmes-coword-watson | 14309 | 1268.54 ± 1.3% | not timed | not timed | 1121.65 ± 0.2% | 6.78 ± 0.4% | not timed | not timed | 1272.49 ± 2.4% | | 1.00 | 1.13 | 187.14 |
| imported/sherlock/quotes | 14437 | 1456.25 ± 0.3% | not timed | not timed | 1753.33 ± 0.4% | 35.18 ± 0.2% | not timed | not timed | 1458.06 ± 0.2% | | 1.00 | 0.83 | 41.39 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17285.39 ± 0.3% | not timed | not timed | 16104.12 ± 0.5% | 36.73 ± 0.1% | not timed | not timed | 17295.92 ± 0.3% | | 1.00 | 1.07 | 470.65 |
| imported/sherlock/word-ending-n | 35297 | 471.15 ± 1.2% | not timed | not timed | 409.17 ± 0.2% | 23.54 ± 20.8% | not timed | not timed | 473.04 ± 0.3% | | 1.00 | 1.15 | 20.01 |
| imported/sherlock/repeated-class-negation | 2130 | 12405.65 ± 1.0% | not timed | not timed | 10772.36 ± 0.6% | 11.56 ± 0.2% | not timed | not timed | 12440.08 ± 0.7% | | 1.00 | 1.15 | 1072.74 |
| imported/sherlock/ing-suffix | 20547 | 560.44 ± 0.5% | not timed | not timed | 517.74 ± 0.1% | 28.87 ± 0.1% | not timed | not timed | 560.66 ± 0.4% | | 1.00 | 1.08 | 19.41 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1659.50 ± 0.3% | not timed | not timed | 2094.98 ± 0.3% | 20.53 ± 0.2% | not timed | not timed | 1659.72 ± 0.2% | | 1.00 | 0.79 | 80.85 |
| opt/accelerate/whole-line | 239963 | 458.38 ± 0.1% | not timed | not timed | 374.21 ± 0.1% | 92.56 ± 16.2% | not timed | not timed | 456.97 ± 0.4% | | 1.00 | 1.22 | 4.95 |
| opt/accelerate/non-dna | 16745 | 426.94 ± 1.8% | not timed | not timed | 397.76 ± 0.2% | 29.04 ± 23.1% | not timed | not timed | 429.70 ± 0.4% | | 0.99 | 1.07 | 14.70 |
| opt/backtrack/words-english | 40536 | 130.93 ± 1.7% | not timed | not timed | 94.11 ± 0.2% | 19.74 ± 6.7% | not timed | not timed | 131.05 ± 2.0% | | 1.00 | 1.39 | 6.63 |
| opt/fixed-length/too-small-ascii | 0 | 1332.85 ± 0.4% | not timed | not timed | 667.98 ± 1.6% | 80.06 ± 0.8% | not timed | not timed | 1348.45 ± 1.5% | | 0.99 | 2.00 | 16.65 |
| opt/fixed-length/too-big-ascii | 0 | 10451.62 ± 1.0% | not timed | not timed | 5773.64 ± 0.3% | 125.25 ± 0.5% | not timed | not timed | 10407.04 ± 0.3% | | 1.00 | 1.81 | 83.45 |
| opt/fixed-length/go33484-1 | 0 | 2010466.67 ± 0.1% | not timed | not timed | 1101645.22 ± 0.2% | 61279.41 ± 0.5% | not timed | not timed | 2006333.24 ± 0.5% | | 1.00 | 1.82 | 32.81 |
| opt/fixed-length/go33484-2 | 0 | 2010638.45 ± 0.2% | not timed | not timed | 1105201.57 ± 0.1% | 32353.09 ± 0.8% | not timed | not timed | 2005083.81 ± 0.3% | | 1.00 | 1.82 | 62.15 |
| opt/fixed-length/go33484-3 | 0 | 200987.17 ± 0.8% | not timed | not timed | 110693.02 ± 0.2% | 764.93 ± 0.3% | not timed | not timed | 200659.25 ± 1.2% | | 1.00 | 1.82 | 262.75 |
| opt/literal-alt/one-pattern | 1 | 561.13 ± 10.0% | not timed | not timed | 543.55 ± 0.2% | 0.40 ± 0.5% | not timed | not timed | 561.62 ± 2.4% | | 1.00 | 1.03 | 1410.76 |
| opt/onepass/fn-predicate | 916 | 373.56 ± 0.6% | not timed | not timed | 335.04 ± 0.1% | 202.83 ± 15.7% | not timed | not timed | 372.55 ± 1.0% | | 1.00 | 1.11 | 1.84 |
| opt/onepass/first-three-words-english | 35128 | 179.61 ± 8.2% | not timed | not timed | 200.91 ± 0.3% | 79.65 ± 14.3% | not timed | not timed | 184.21 ± 2.3% | | 0.98 | 0.89 | 2.26 |
| opt/prefilter/literal-english | 1 | 19325.46 ± 0.3% | not timed | not timed | 19663.06 ± 0.4% | 17500.92 ± 0.4% | not timed | not timed | 19334.99 ± 0.2% | | 1.00 | 0.98 | 1.10 |
| opt/prefilter/literal-casei-english | 1 | 13478.65 ± 0.2% | not timed | not timed | 4312.83 ± 0.2% | 32.64 ± 0.4% | not timed | not timed | 13485.89 ± 0.2% | | 1.00 | 3.13 | 413.00 |
| opt/prefilter/literal-russian | 1 | 21591.10 ± 0.2% | not timed | not timed | 20037.20 ± 0.5% | 3320.76 ± 0.3% | not timed | not timed | 21537.40 ± 0.3% | | 1.00 | 1.08 | 6.50 |
| opt/prefilter/literal-casei-russian | 1 | 8569.81 ± 0.5% | not timed | not timed | 3893.64 ± 0.2% | 31.69 ± 0.2% | not timed | not timed | 8581.58 ± 0.3% | | 1.00 | 2.20 | 270.46 |
| opt/prefilter/rust-functions | 948 | 6798.35 ± 0.1% | not timed | not timed | 8865.09 ± 0.4% | 1860.58 ± 0.3% | not timed | not timed | 6804.22 ± 0.5% | | 1.00 | 0.77 | 3.65 |
| opt/reverse-anchored/word-end | 1 | 29625267.40 ± 0.1% | not timed | not timed | 20840652.51 ± 0.1% | 50.03 ± 0.3% | not timed | not timed | 29531912.48 ± 0.1% | | 1.00 | 1.42 | 592092.44 |
| opt/reverse-inner/holmes | 2593 | 9720.39 ± 0.5% | not timed | not timed | 9533.53 ± 0.3% | 24.01 ± 1.0% | not timed | not timed | 9753.15 ± 0.6% | | 1.00 | 1.02 | 404.82 |
| opt/reverse-inner/email | 47 | 35703.83 ± 0.5% | not timed | not timed | 44680.42 ± 0.7% | 32.27 ± 0.6% | not timed | not timed | 35837.14 ± 1.3% | | 1.00 | 0.80 | 1106.44 |
| opt/reverse-inner/factored-prefix | 3542 | 594.21 ± 0.4% | not timed | not timed | 596.37 ± 0.1% | 12.52 ± 0.2% | not timed | not timed | 593.80 ± 0.4% | | 1.00 | 1.00 | 47.44 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20387.12 ± 0.2% | not timed | not timed | 613.39 ± 0.1% | 75.01 ± 0.2% | not timed | not timed | 20564.95 ± 0.1% | | 0.99 | 33.24 | 271.78 |
| opt/reverse-inner/no-quadratic-forward | 0 | 674.27 ± 4.7% | not timed | not timed | 288.38 ± 0.3% | 24.87 ± 0.1% | not timed | not timed | 665.68 ± 4.3% | | 1.01 | 2.34 | 27.12 |
| opt/reverse-suffix/holmes | 4073 | 10327.17 ± 0.5% | not timed | not timed | 8478.95 ± 0.2% | 23.52 ± 2.5% | not timed | not timed | 10323.71 ± 0.4% | | 1.00 | 1.22 | 439.13 |
| opt/reverse-suffix/no-quadratic | 0 | 20448.17 ± 0.1% | not timed | not timed | 613.96 ± 0.4% | 74.92 ± 0.1% | not timed | not timed | 20561.85 ± 0.2% | | 0.99 | 33.31 | 272.93 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 161.18 ± 1.8% | not timed | not timed | 131.09 ± 0.2% | 13.22 ± 16.1% | not timed | not timed | 160.60 ± 4.0% | | 1.00 | 1.23 | 12.19 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 160.70 ± 3.9% | not timed | not timed | 132.66 ± 0.1% | 13.18 ± 14.5% | not timed | not timed | 161.16 ± 2.8% | | 1.00 | 1.21 | 12.19 |
| reported/i1095-word-repetition/unicode-search | 512 | 197.62 ± 21.8% | not timed | not timed | 0.55 ± 0.3% | 113.14 ± 0.5% | not timed | not timed | 210.40 ± 24.2% | | 0.94 | 357.24 | 1.75 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.43 ± 0.3% | not timed | not timed | 288.73 ± 0.0% | 104.26 ± 0.6% | not timed | not timed | 320.87 ± 0.3% | | 1.00 | 1.11 | 3.08 |
| reported/i13-subset-regex/original-ascii | 4094 | 10180.07 ± 0.5% | not timed | not timed | 4488.50 ± 0.9% | 11.52 ± 0.0% | not timed | not timed | 10196.46 ± 0.9% | | 1.00 | 2.27 | 883.94 |
| reported/i13-subset-regex/original-unicode | 4094 | 10150.15 ± 1.4% | not timed | not timed | 248.29 ± 3.1% | 11.54 ± 1.3% | not timed | not timed | 10122.82 ± 5.2% | | 1.00 | 40.88 | 879.81 |
| reported/i13-subset-regex/big-ascii | 1955 | 9645.61 ± 1.5% | not timed | not timed | 68.05 ± 3.7% | 9.87 ± 0.1% | not timed | not timed | 9597.57 ± 3.1% | | 1.01 | 141.75 | 976.85 |
| reported/i13-subset-regex/big-unicode | 1955 | 9635.55 ± 1.9% | not timed | not timed | 12.29 ± 54.9% | 9.87 ± 0.3% | not timed | not timed | 9690.82 ± 1.9% | | 0.99 | 783.99 | 976.19 |
| reported/i13-subset-regex/huge-ascii | 55 | 9230.58 ± 2.6% | not timed | not timed | 11.00 ± 0.0% | 8.78 ± 0.3% | not timed | not timed | 9237.73 ± 2.1% | | 1.00 | 838.89 | 1051.40 |
| reported/i13-subset-regex/huge-unicode | 55 | 9185.35 ± 1.4% | not timed | not timed | 10.94 ± 0.3% | 8.78 ± 0.1% | not timed | not timed | 9249.12 ± 3.5% | | 0.99 | 839.30 | 1045.64 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.0% | not timed | not timed | 11.04 ± 0.1% | 8.77 ± 1.0% | not timed | not timed | 5.81 ± 0.0% | | 1.01 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.88 ± 0.0% | not timed | not timed | 10.98 ± 0.3% | 8.77 ± 0.2% | not timed | not timed | 5.83 ± 0.1% | | 1.01 | 0.54 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 480.87 ± 0.3% | not timed | not timed | 100.51 ± 0.3% | 6.65 ± 0.1% | not timed | not timed | 480.73 ± 0.4% | | 1.00 | 4.78 | 72.31 |
| reported/i787-keywords/opt-ascii | 5674 | 481.01 ± 0.1% | not timed | not timed | 272.69 ± 0.1% | 10.26 ± 0.5% | not timed | not timed | 481.75 ± 0.3% | | 1.00 | 1.76 | 46.90 |
| slow/quadratic-regex-1x | 100 | 7.17 ± 0.1% | not timed | not timed | 4.99 ± 0.1% | 0.05 ± 0.3% | not timed | not timed | 7.11 ± 0.1% | | 1.01 | 1.44 | 145.53 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.1% | not timed | not timed | 2.76 ± 0.1% | 0.01 ± 0.1% | not timed | not timed | 3.35 ± 0.3% | | 1.03 | 1.25 | 269.96 |
| slow/quadratic-haystack-1x | 100 | 22.41 ± 5.8% | not timed | not timed | 10.05 ± 0.1% | 1.01 ± 14.3% | not timed | not timed | 22.51 ± 2.9% | | 1.00 | 2.23 | 22.10 |
| slow/quadratic-haystack-2x | 200 | 20.21 ± 0.9% | not timed | not timed | 5.55 ± 0.1% | 0.55 ± 1.4% | not timed | not timed | 20.17 ± 7.4% | | 1.00 | 3.64 | 37.01 |
| unicode/codepoints/any-one | 1112064 | 292.36 ± 3.5% | not timed | not timed | 177.60 ± 0.1% | 17.44 ± 16.8% | not timed | not timed | 292.96 ± 0.5% | | 1.00 | 1.65 | 16.76 |
| unicode/codepoints/any-all | 4382592 | 292.30 ± 0.3% | not timed | not timed | 246.70 ± 0.2% | 117.42 ± 0.2% | not timed | not timed | 291.99 ± 0.3% | | 1.00 | 1.18 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.62 ± 1.5% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 604.01 ± 0.4% | not timed | not timed | 616.52 ± 0.2% | 135.04 ± 0.2% | not timed | not timed | 605.01 ± 0.3% | | 1.00 | 0.98 | 4.47 |
| unicode/overlapping-words/ascii | 6156 | 45.05 ± 0.2% | not timed | not timed | 39.01 ± 0.1% | 3.95 ± 1.5% | not timed | not timed | 45.00 ± 0.3% | | 1.00 | 1.15 | 11.40 |
| unicode/overlapping-words/english | 6156 | 20.04 ± 2.5% | not timed | not timed | 3.80 ± 0.2% | 2.35 ± 0.7% | not timed | not timed | 18.13 ± 0.2% | | 1.11 | 5.27 | 8.51 |
| unicode/overlapping-words/russian | 5710 | 9.90 ± 5.5% | not timed | not timed | 3.59 ± 0.3% | 6.33 ± 8.7% | not timed | not timed | 8.98 ± 0.2% | | 1.10 | 2.76 | 1.56 |
| unicode/word/boundary-any-english | 450561 | 124.73 ± 1.4% | not timed | not timed | 82.22 ± 0.4% | 11.26 ± 20.5% | not timed | not timed | 126.02 ± 0.5% | | 0.99 | 1.52 | 11.08 |
| unicode/word/boundary-long-english | 3466 | 605.35 ± 0.3% | not timed | not timed | 604.60 ± 0.1% | 32.38 ± 1.4% | not timed | not timed | 606.83 ± 0.5% | | 1.00 | 1.00 | 18.70 |
| unicode/word/around-holmes-english | 27 | 18048.74 ± 0.5% | not timed | not timed | 19214.20 ± 0.4% | 22.26 ± 0.5% | not timed | not timed | 18056.47 ± 0.2% | | 1.00 | 0.94 | 810.71 |
| wild/bibleref/long | 874 | 567.23 ± 0.2% | not timed | not timed | 581.64 ± 0.5% | 6.82 ± 0.1% | not timed | not timed | 566.02 ± 0.1% | | 1.00 | 0.98 | 83.22 |
| wild/bibleref/short | 30 | 27.49 ± 4.3% | not timed | not timed | 31.04 ± 0.8% | 14.10 ± 11.6% | not timed | not timed | 28.52 ± 5.1% | | 0.96 | 0.89 | 1.95 |
| wild/bibleref/line | 874 | 396.45 ± 0.2% | not timed | not timed | 216.22 ± 0.2% | 9.22 ± 0.4% | not timed | not timed | 396.95 ± 0.1% | | 1.00 | 1.83 | 43.02 |
| wild/caddy/caddy | 6 | 413.64 ± 2.4% | not timed | not timed | 239.84 ± 0.2% | 68.58 ± 14.7% | not timed | not timed | 414.20 ± 2.5% | | 1.00 | 1.72 | 6.03 |
| wild/dot-star-capture/rust-src-tools | 6 | 1058.17 ± 0.9% | not timed | not timed | 344.50 ± 0.4% | 13.52 ± 0.2% | not timed | not timed | 1061.30 ± 1.0% | | 1.00 | 3.07 | 78.28 |
| wild/ruff/noqa | 84 | 444.13 ± 0.1% | not timed | not timed | 467.60 ± 0.1% | 19.59 ± 2.1% | not timed | not timed | 445.06 ± 0.1% | | 1.00 | 0.95 | 22.67 |
| wild/ruff/unnecessary-coding-comment | 16 | 979.15 ± 0.4% | not timed | not timed | 701.37 ± 0.1% | 134.73 ± 11.9% | not timed | not timed | 978.79 ± 0.5% | | 1.00 | 1.40 | 7.27 |
| wild/ruff/string-quote-prefix | 2972 | 1410.65 ± 0.6% | not timed | not timed | 444.16 ± 0.1% | 365.85 ± 29.0% | not timed | not timed | 1410.93 ± 0.7% | | 1.00 | 3.18 | 3.86 |
| wild/ruff/space-around-operator | 1224378 | 222.65 ± 1.8% | not timed | not timed | 187.13 ± 0.1% | 18.49 ± 1.8% | not timed | not timed | 223.03 ± 1.9% | | 1.00 | 1.19 | 12.04 |
| wild/ruff/shebang | 282 | 1018.56 ± 0.7% | not timed | not timed | 330.58 ± 0.2% | 118.41 ± 12.1% | not timed | not timed | 1018.61 ± 0.5% | | 1.00 | 3.08 | 8.60 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13480.75 ± 9.2% | not timed | not timed | 13737.88 ± 7.7% | 6871.57 ± 4.5% | not timed | not timed | 13466.37 ± 1.5% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12834.75 ± 0.3% | not timed | not timed | 13340.03 ± 0.4% | 6364.10 ± 0.4% | not timed | not timed | 12841.41 ± 0.3% | | 1.00 | 0.96 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12626.70 ± 1.2% | not timed | not timed | 13612.67 ± 0.5% | 6569.07 ± 0.4% | not timed | not timed | 12633.45 ± 0.4% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9480.86 ± 4.1% | not timed | not timed | 13180.48 ± 3.6% | 6519.84 ± 3.1% | not timed | not timed | 9465.72 ± 3.1% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 459.19 ± 0.6% | not timed | not timed | 65.29 ± 1.0% | 2.22 ± 0.2% | not timed | not timed | 446.14 ± 1.0% | | 1.03 | 7.03 | 206.84 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 3.4% | not timed | not timed | 0.01 ± 1.2% | 0.01 ± 27.6% | not timed | not timed | 0.03 ± 1.9% | | 0.98 | 3.04 | 3.89 |
| dictionary/compile/english-15 | 1 | 0.35 ± 0.7% | not timed | not timed | 0.07 ± 1.2% | 0.10 ± 28.2% | not timed | not timed | 0.35 ± 20.5% | | 1.00 | 5.05 | 3.51 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 0.9% | not timed | not timed | 0.02 ± 1.6% | 34.72 ± 5.9% | not timed | not timed | 0.22 ± 1.7% | | 1.04 | 12.16 | 0.0065 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.75 ± 2.9% | not timed | not timed | 11.52 ± 0.3% | 51.67 ± 18.8% | not timed | not timed | 46.79 ± 2.5% | | 1.00 | 4.06 | 0.90 |
| reported/i787-keywords/compile | 1 | 36.23 ± 15.4% | not timed | not timed | 2.14 ± 0.9% | 16.90 ± 26.0% | not timed | not timed | 35.85 ± 3.4% | | 1.01 | 16.96 | 2.14 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 369.83 ± 2.1% | not timed | not timed | 119.55 ± 0.2% | 574.90 ± 27.7% | not timed | not timed | 373.99 ± 3.6% | | 0.99 | 3.09 | 0.64 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 46.48 ± 1.9% | not timed | not timed | 4.08 ± 0.7% | 42.32 ± 19.4% | not timed | not timed | 46.14 ± 14.5% | | 1.01 | 11.40 | 1.10 |
| unicode/compile/one-letter | 53 | 6.51 ± 12.7% | not timed | not timed | 4.55 ± 0.4% | 63.76 ± 6.6% | not timed | not timed | 6.55 ± 13.6% | | 0.99 | 1.43 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.00 ± 14.9% | not timed | not timed | 0.10 ± 0.4% | 64.36 ± 5.1% | not timed | not timed | 1.00 ± 2.2% | | 0.99 | 10.23 | 0.0155 |
| unicode/compile/fifty-letters-ascii | 1 | 222.36 ± 4.0% | not timed | not timed | 52.15 ± 0.2% | 197.47 ± 34.1% | not timed | not timed | 227.52 ± 0.8% | | 0.98 | 4.26 | 1.13 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 356.35 ± 22.2% | not timed | not timed | 47.74 ± 0.4% | 676.15 ± 28.5% | not timed | not timed | 357.62 ± 3.2% | | 1.00 | 7.46 | 0.53 |
| unicode/compile/match-every-line-ascii | 4 | 613.97 ± 2.9% | not timed | not timed | 145.26 ± 0.2% | 637.18 ± 12.7% | not timed | not timed | 632.13 ± 4.3% | | 0.97 | 4.23 | 0.96 |
| unicode/compile/negated-class-matches-codepoint | 1 | 308.39 ± 6.6% | not timed | not timed | 50.67 ± 0.6% | 1195.19 ± 25.8% | not timed | not timed | 313.64 ± 2.1% | | 0.98 | 6.09 | 0.26 |
| wild/bibleref/compile | 3 | 5.77 ± 1.5% | not timed | not timed | 1.91 ± 1.3% | 30.34 ± 5.4% | not timed | not timed | 5.80 ± 1.4% | | 0.99 | 3.02 | 0.19 |
| wild/url/compile | 1 | 0.54 ± 13.8% | not timed | not timed | 0.14 ± 0.8% | 0.41 ± 28.8% | not timed | not timed | 0.55 ± 3.0% | | 1.00 | 3.78 | 1.31 |

