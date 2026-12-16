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
| literal: a word | 217 | 18828.38 ± 2.9% | 10598.24 ± 0.4% | 29.24 ± 0.4% | 17698.73 ± 1.4% | 8997.79 ± 8.9% | 17.38 ± 0.1% | 85.89 ± 0.1% | 18754.21 ± 1.7% | 1.78 | 1.00 | 1.06 | 2.09 |
| literal: a word that is not there | 0 | 21053.18 ± 1.2% | 9719.40 ± 0.4% | 29.23 ± 0.3% | 18997.20 ± 0.3% | 27977.54 ± 1.2% | 17.24 ± 0.1% | 82.04 ± 0.2% | 20763.20 ± 3.3% | 2.17 | 1.01 | 1.11 | 0.75 |
| literal: one of four words | 661 | 6438.98 ± 0.3% | 1773.43 ± 0.2% | 15.66 ± 0.5% | 3939.11 ± 0.2% | 21.90 ± 0.1% | 5.22 ± 0.2% | 6.76 ± 0.2% | 6437.19 ± 0.4% | 3.63 | 1.00 | 1.63 | 294.07 |
| literal: a word in any case | 217 | 14091.98 ± 0.6% | 1903.22 ± 0.3% | 21.89 ± 0.4% | 3969.47 ± 0.2% | 38.01 ± 0.7% | refused | differs | 14091.59 ± 0.8% | 7.40 | 1.00 | 3.55 | 370.77 |
| literal: an href attribute | 33 | 15472.34 ± 0.9% | 610.47 ± 0.5% | 27.21 ± 0.4% | 16628.37 ± 0.9% | 2251.38 ± 0.6% | 13.27 ± 0.3% | 75.40 ± 0.1% | 15515.49 ± 0.8% | 25.35 | 1.00 | 0.93 | 6.87 |
| literal: a word, second text | 123 | 19108.77 ± 2.9% | 4508.79 ± 0.3% | 28.92 ± 0.2% | 18050.07 ± 2.0% | 7608.99 ± 5.8% | 19.60 ± 0.3% | 69.23 ± 0.2% | 19210.30 ± 1.3% | 4.24 | 0.99 | 1.06 | 2.51 |
| class: two capitalized words | 1331 | 1151.02 ± 0.2% | 602.37 ± 0.4% | 27.25 ± 0.3% | 582.34 ± 0.0% | 40.67 ± 8.6% | 14.91 ± 0.4% | 68.42 ± 0.8% | 1151.59 ± 0.4% | 1.91 | 1.00 | 1.98 | 28.30 |
| class: a word that ends in ing | 3399 | 575.60 ± 0.3% | 574.92 ± 0.3% | 18.68 ± 0.2% | 545.76 ± 0.1% | 29.61 ± 9.4% | 8.15 ± 0.1% | 18.18 ± 0.4% | 575.13 ± 0.3% | 1.00 | 1.00 | 1.05 | 19.44 |
| class: a word in capitals | 2332 | 1533.94 ± 1.0% | 606.98 ± 0.3% | 28.74 ± 0.3% | 572.45 ± 0.3% | 43.53 ± 2.4% | 17.15 ± 0.4% | 83.04 ± 0.3% | 1534.20 ± 0.1% | 2.53 | 1.00 | 2.68 | 35.24 |
| class: a number | 8288 | 2586.97 ± 0.3% | 847.31 ± 0.0% | 28.38 ± 0.4% | 1732.75 ± 0.1% | 42.22 ± 7.5% | 0.57 ± 0.3% | 56.63 ± 0.1% | 2591.56 ± 0.2% | 3.05 | 1.00 | 1.49 | 61.27 |
| class: two capitalized words, second text | 5359 | 523.04 ± 0.5% | 528.15 ± 0.1% | 24.62 ± 0.1% | 487.31 ± 0.1% | 33.26 ± 14.1% | 16.90 ± 0.4% | 63.51 ± 0.6% | 521.46 ± 0.3% | 0.99 | 1.00 | 1.07 | 15.73 |
| other: a word between two words | 6104 | 788.08 ± 0.0% | 601.27 ± 0.1% | 24.58 ± 0.4% | 737.96 ± 0.2% | 107.60 ± 9.3% | 11.27 ± 0.2% | 69.31 ± 0.3% | 788.61 ± 0.1% | 1.31 | 1.00 | 1.07 | 7.32 |
| other: a number before a unit, second text | 1481 | 6117.62 ± 0.6% | 1133.71 ± 0.2% | 27.47 ± 0.4% | 5619.93 ± 0.3% | 40.80 ± 0.2% | 17.83 ± 0.2% | 66.96 ± 0.3% | 6139.36 ± 0.9% | 5.40 | 1.00 | 1.09 | 149.92 |
| other: a heading's start tag | 110 | 13985.30 ± 0.5% | 743.56 ± 0.0% | 28.40 ± 0.1% | 1710.91 ± 0.6% | 1570.12 ± 4.9% | 16.19 ± 0.3% | 88.22 ± 0.2% | 13949.87 ± 1.3% | 18.81 | 1.00 | 8.17 | 8.91 |
| other: a whole word | 217 | 15957.65 ± 0.5% | 601.45 ± 0.5% | 29.46 ± 0.5% | 14291.93 ± 0.3% | 49.32 ± 0.3% | 13.48 ± 0.2% | 55.98 ± 0.3% | 15975.50 ± 0.6% | 26.53 | 1.00 | 1.12 | 323.52 |
| other: a line's first word, second text | 3716 | 2590.99 ± 0.7% | 592.57 ± 0.3% | 31.40 ± 0.2% | 1724.48 ± 0.3% | 62.13 ± 7.2% | refused | refused | 2600.86 ± 1.3% | 4.37 | 1.00 | 1.50 | 41.70 |
| other: fourteen octets before an x | 87 | 21169.04 ± 2.1% | 238.32 ± 0.5% | 7.56 ± 0.1% | 4010.53 ± 1.1% | 10.61 ± 0.4% | differs | 17.69 ± 0.2% | 20971.60 ± 2.9% | 88.83 | 1.01 | 5.28 | 1994.70 |
| other: a Greek word | 21815 | 529.72 ± 0.7% | 425.48 ± 0.2% | 38.92 ± 0.2% | 290.02 ± 0.3% | 47.24 ± 13.1% | differs | refused | 530.65 ± 0.9% | 1.24 | 1.00 | 1.83 | 11.21 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.59 ± 0.3% | 29.61 ± 0.1% | 1.01 ± 0.2% | 19.53 ± 0.3% | 2.78 ± 0.5% | differs | 4.00 ± 0.2% | 29.57 ± 0.2% | 1.00 | 1.00 | 1.52 | 10.66 |
| a UUID | 32895 | 24.82 ± 0.1% | 24.65 ± 0.3% | 0.83 ± 0.1% | 15.12 ± 0.2% | 3.09 ± 0.4% | 0.71 ± 0.1% | 3.61 ± 0.6% | 24.63 ± 0.5% | 1.01 | 1.01 | 1.64 | 8.02 |
| an IPv4 address | 33176 | 39.16 ± 0.4% | 39.18 ± 0.2% | 2.30 ± 0.1% | 28.94 ± 0.2% | 6.66 ± 0.3% | differs | 4.01 ± 0.1% | 39.10 ± 0.5% | 1.00 | 1.00 | 1.35 | 5.88 |
| a date and time | 32954 | 34.11 ± 0.2% | 34.25 ± 0.3% | 1.61 ± 0.2% | 21.35 ± 0.1% | 7.05 ± 0.1% | 1.20 ± 0.3% | 7.07 ± 1.3% | 34.12 ± 0.2% | 1.00 | 1.00 | 1.60 | 4.84 |
| a field path | 32606 | 33.01 ± 0.4% | 33.03 ± 0.3% | 1.14 ± 0.3% | 23.14 ± 0.2% | 3.50 ± 1.2% | differs | 2.90 ± 0.1% | 33.02 ± 0.2% | 1.00 | 1.00 | 1.43 | 9.44 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.14 ± 0.5% | 11.20 ± 0.3% | 11.13 ± 0.3% | 11.32 ± 0.2% | 4.87 ± 2.6% | 0.90 ± 1.0% | none | 11.20 ± 0.4% | 0.99 | 0.99 | 0.98 | 2.29 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 215.85 ± 0.2% | 215.86 ± 0.1% | 257.92 ± 0.3% | 87.30 ± 0.1% | 214.02 ± 13.9% | 482.97 ± 1.2% | 3759.70 ± 3.6% | 215.96 ± 0.2% | 1.00 | 1.00 | 2.47 | 1.01 |
| a UUID | 62 | 148.67 ± 0.2% | 148.59 ± 0.2% | 167.65 ± 0.3% | 46.14 ± 0.4% | 97.57 ± 0.7% | 181.85 ± 1.0% | 4493.88 ± 1.2% | 148.72 ± 0.1% | 1.00 | 1.00 | 3.22 | 1.52 |
| an IPv4 address | 29 | 402.62 ± 0.2% | 403.17 ± 0.5% | 579.19 ± 0.2% | 77.15 ± 1.0% | 127.80 ± 2.5% | 292.26 ± 0.7% | 7660.59 ± 0.2% | 402.79 ± 0.3% | 1.00 | 1.00 | 5.22 | 3.15 |
| a date and time | 56 | 276.18 ± 0.2% | 276.32 ± 0.2% | 349.16 ± 0.3% | 72.65 ± 0.6% | 134.00 ± 2.5% | 318.60 ± 3.1% | 4964.12 ± 0.6% | 276.27 ± 0.2% | 1.00 | 1.00 | 3.80 | 2.06 |
| a field path | 39 | 217.31 ± 0.2% | 217.35 ± 0.3% | 260.04 ± 0.3% | 79.47 ± 0.1% | 199.65 ± 0.8% | 493.96 ± 1.3% | 4840.34 ± 0.7% | 217.19 ± 0.2% | 1.00 | 1.00 | 2.73 | 1.09 |
| literal: a word | 7 | 545.19 ± 0.2% | 582.91 ± 0.3% | 1043.87 ± 0.6% | 521.71 ± 0.1% | 607.50 ± 2.5% | 920.13 ± 0.8% | 30659.10 ± 0.2% | 547.21 ± 0.1% | 0.94 | 1.00 | 1.05 | 0.90 |
| literal: a word that is not there | 8 | 521.06 ± 0.2% | 557.17 ± 0.3% | 971.33 ± 0.1% | 468.78 ± 0.8% | 575.62 ± 8.9% | 872.57 ± 1.0% | 29266.28 ± 0.1% | 520.90 ± 0.5% | 0.94 | 1.00 | 1.11 | 0.91 |
| literal: one of four words | 26 | 221.81 ± 0.2% | 341.54 ± 0.2% | 465.08 ± 0.3% | 49.30 ± 1.5% | 231.21 ± 3.4% | 358.76 ± 2.5% | 15659.41 ± 0.1% | 221.36 ± 0.2% | 0.65 | 1.00 | 4.50 | 0.96 |
| literal: a word in any case | 11 | 419.43 ± 0.2% | 445.32 ± 0.1% | 669.45 ± 0.1% | 15.38 ± 0.3% | 620.06 ± 3.5% | refused | 23636.60 ± 1.0% | 419.36 ± 0.2% | 0.94 | 1.00 | 27.27 | 0.68 |
| literal: an href attribute | 12 | 291.50 ± 0.3% | 300.09 ± 0.4% | 389.50 ± 0.5% | 45.38 ± 0.9% | 479.46 ± 2.6% | 774.47 ± 0.3% | 21821.29 ± 0.1% | 291.60 ± 0.4% | 0.97 | 1.00 | 6.42 | 0.61 |
| literal: a word, second text | 10 | 476.90 ± 0.4% | 516.52 ± 0.3% | 851.91 ± 0.7% | 414.06 ± 4.1% | 522.02 ± 2.1% | 799.03 ± 0.7% | 27214.73 ± 0.1% | 476.44 ± 0.4% | 0.92 | 1.00 | 1.15 | 0.91 |
| class: two capitalized words | 23 | 417.53 ± 0.4% | 444.49 ± 0.2% | 665.00 ± 0.4% | 101.71 ± 0.1% | 487.79 ± 2.9% | 735.44 ± 0.6% | 6367.99 ± 0.1% | 418.00 ± 0.1% | 0.94 | 1.00 | 4.11 | 0.86 |
| class: a word that ends in ing | 9 | 507.40 ± 0.4% | 566.91 ± 0.2% | 1005.96 ± 0.3% | 133.69 ± 0.5% | 737.37 ± 2.5% | 1099.19 ± 0.9% | 15866.05 ± 0.1% | 507.16 ± 0.4% | 0.90 | 1.00 | 3.80 | 0.69 |
| class: a word in capitals | 16 | 480.13 ± 0.1% | 516.76 ± 0.3% | 864.74 ± 0.1% | 137.56 ± 1.3% | 733.09 ± 1.1% | 1018.56 ± 0.9% | 8362.76 ± 0.1% | 479.92 ± 0.2% | 0.93 | 1.00 | 3.49 | 0.65 |
| class: a number | 6 | 603.33 ± 0.5% | 660.80 ± 0.4% | 1319.46 ± 0.2% | 42.01 ± 0.5% | 1365.88 ± 1.8% | 1874.75 ± 0.6% | 22868.95 ± 0.1% | 603.68 ± 0.4% | 0.91 | 1.00 | 14.36 | 0.44 |
| class: two capitalized words, second text | 23 | 418.07 ± 0.5% | 443.52 ± 0.7% | 663.90 ± 0.4% | 101.64 ± 2.3% | 489.76 ± 2.3% | 764.58 ± 0.6% | 6367.93 ± 0.1% | 418.13 ± 0.4% | 0.94 | 1.00 | 4.11 | 0.85 |
| other: a word between two words | 13 | 473.83 ± 0.3% | 489.89 ± 0.2% | 773.49 ± 0.2% | 136.19 ± 0.4% | 485.46 ± 3.8% | 815.20 ± 0.3% | 14717.85 ± 0.1% | 473.69 ± 0.2% | 0.97 | 1.00 | 3.48 | 0.98 |
| other: a number before a unit, second text | 15 | 377.26 ± 0.1% | 413.47 ± 0.3% | 608.16 ± 0.2% | 39.61 ± 0.9% | 627.10 ± 2.5% | 889.10 ± 0.4% | 15294.16 ± 0.1% | 377.27 ± 0.2% | 0.91 | 1.00 | 9.52 | 0.60 |
| other: a heading's start tag | 13 | 307.54 ± 0.2% | 312.33 ± 0.2% | 410.63 ± 0.4% | 43.10 ± 0.7% | 619.95 ± 0.5% | 860.62 ± 0.1% | 18178.28 ± 0.1% | 307.00 ± 0.6% | 0.98 | 1.00 | 7.13 | 0.50 |
| other: a whole word | 11 | 493.48 ± 0.2% | 522.09 ± 0.2% | 861.53 ± 0.1% | 120.41 ± 1.0% | 547.50 ± 2.9% | 830.76 ± 0.6% | 26851.19 ± 0.1% | 493.62 ± 0.1% | 0.95 | 1.00 | 4.10 | 0.90 |
| other: a line's first word, second text | 17 | 482.83 ± 0.4% | 512.38 ± 0.2% | 846.25 ± 0.7% | 129.76 ± 0.6% | 695.73 ± 1.2% | refused | refused | 483.89 ± 1.0% | 0.94 | 1.00 | 3.72 | 0.69 |
| other: fourteen octets before an x | 16 | 100.88 ± 0.3% | 143.18 ± 0.3% | 164.77 ± 1.1% | 15.20 ± 0.4% | 440.85 ± 2.7% | 412.09 ± 0.9% | 12792.81 ± 0.1% | 100.70 ± 0.9% | 0.70 | 1.00 | 6.63 | 0.23 |
| other: a Greek word | 8 | 411.84 ± 0.1% | 561.63 ± 0.7% | 1007.16 ± 0.1% | 59.17 ± 0.6% | 1353.92 ± 0.8% | 1837.59 ± 0.7% | refused | 411.89 ± 0.1% | 0.73 | 1.00 | 6.96 | 0.30 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17205.38 ± 1.0% | not timed | not timed | 16078.82 ± 1.6% | 2069.13 ± 13.1% | not timed | not timed | 17218.83 ± 1.7% | | 1.00 | 1.07 | 8.32 |
| 01-literal/sherlock-casei-en | 522 | 11824.99 ± 2.1% | not timed | not timed | 3580.51 ± 0.1% | 32.49 ± 0.6% | not timed | not timed | 11838.05 ± 1.7% | | 1.00 | 3.30 | 363.94 |
| 01-literal/sherlock-ru | 724 | 17948.99 ± 0.5% | not timed | not timed | 17278.62 ± 0.3% | 1490.79 ± 11.2% | not timed | not timed | 17954.34 ± 0.9% | | 1.00 | 1.04 | 12.04 |
| 01-literal/sherlock-casei-ru | 746 | 6150.72 ± 0.8% | not timed | not timed | 3327.53 ± 0.2% | 31.77 ± 0.3% | not timed | not timed | 6154.65 ± 0.4% | | 1.00 | 1.85 | 193.60 |
| 01-literal/sherlock-zh | 30 | 18241.12 ± 1.3% | not timed | not timed | 18425.47 ± 1.5% | 2505.56 ± 22.3% | not timed | not timed | 18238.80 ± 0.8% | | 1.00 | 0.99 | 7.28 |
| 02-literal-alternate/sherlock-en | 714 | 6128.07 ± 0.5% | not timed | not timed | 3929.71 ± 0.4% | 16.59 ± 0.2% | not timed | not timed | 6142.56 ± 0.4% | | 1.00 | 1.56 | 369.48 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1975.78 ± 1.3% | not timed | not timed | 693.60 ± 0.8% | 11.06 ± 0.1% | not timed | not timed | 1984.48 ± 0.9% | | 1.00 | 2.85 | 178.70 |
| 02-literal-alternate/sherlock-ru | 899 | 5553.27 ± 0.3% | not timed | not timed | 3247.49 ± 0.1% | 22.67 ± 0.1% | not timed | not timed | 5563.23 ± 0.1% | | 1.00 | 1.71 | 244.95 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2053.89 ± 0.5% | not timed | not timed | 1232.00 ± 0.1% | 9.15 ± 0.1% | not timed | not timed | 2054.24 ± 0.5% | | 1.00 | 1.67 | 224.50 |
| 02-literal-alternate/sherlock-zh | 207 | 7336.86 ± 0.3% | not timed | not timed | 4162.64 ± 0.1% | 31.48 ± 0.1% | not timed | not timed | 7340.34 ± 0.3% | | 1.00 | 1.76 | 233.10 |
| 03-date/ascii | 111817 | 132.06 ± 1.5% | not timed | not timed | 96.10 ± 0.2% | 0.20 ± 0.3% | not timed | not timed | 132.89 ± 0.9% | | 0.99 | 1.37 | 652.00 |
| 04-ruff-noqa/real | 84 | 444.10 ± 0.2% | not timed | not timed | 460.62 ± 0.1% | 19.50 ± 1.4% | not timed | not timed | 445.25 ± 0.2% | | 1.00 | 0.96 | 22.78 |
| 04-ruff-noqa/tweaked | 44 | 841.59 ± 0.3% | not timed | not timed | 459.53 ± 0.1% | 363.21 ± 0.3% | not timed | not timed | 842.63 ± 0.1% | | 1.00 | 1.83 | 2.32 |
| 05-lexer-veryl/single | 124800 | 5.54 ± 0.4% | not timed | not timed | 5.09 ± 0.2% | 0.21 ± 2.0% | not timed | not timed | 5.55 ± 3.9% | | 1.00 | 1.09 | 26.95 |
| 06-cloud-flare-redos/original | 107 | 445.16 ± 0.3% | not timed | not timed | 214.14 ± 0.0% | 24.90 ± 0.2% | not timed | not timed | 444.92 ± 0.1% | | 1.00 | 2.08 | 17.88 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.55 ± 0.1% | not timed | not timed | 227.69 ± 0.0% | 26.73 ± 0.1% | not timed | not timed | 445.25 ± 0.1% | | 1.00 | 1.96 | 16.70 |
| 06-cloud-flare-redos/simplified-long | 10000 | 628.20 ± 0.2% | not timed | not timed | 255.31 ± 0.3% | 29.00 ± 0.1% | not timed | not timed | 628.27 ± 0.1% | | 1.00 | 2.46 | 21.66 |
| 07-unicode-character-data/parse-line | 558784 | 236.52 ± 2.6% | not timed | not timed | 173.41 ± 0.1% | 41.63 ± 18.7% | not timed | not timed | 236.55 ± 2.3% | | 1.00 | 1.36 | 5.68 |
| 08-words/all-english | 56691 | 125.38 ± 0.7% | not timed | not timed | 83.12 ± 0.2% | 11.86 ± 6.5% | not timed | not timed | 125.01 ± 0.7% | | 1.00 | 1.51 | 10.57 |
| 08-words/long-english | 839 | 618.62 ± 0.8% | not timed | not timed | 595.22 ± 0.2% | 32.55 ± 1.1% | not timed | not timed | 617.88 ± 1.4% | | 1.00 | 1.04 | 19.00 |
| 09-aws-keys/full | 0 | 999.00 ± 0.3% | not timed | not timed | 459.88 ± 0.1% | 64.61 ± 0.1% | not timed | not timed | 1000.96 ± 0.5% | | 1.00 | 2.17 | 15.46 |
| 09-aws-keys/quick | 0 | 962.83 ± 0.2% | not timed | not timed | 988.31 ± 0.1% | 417.62 ± 0.5% | not timed | not timed | 963.72 ± 0.2% | | 1.00 | 0.97 | 2.31 |
| 10-bounded-repeat/letters-en | 1833 | 580.34 ± 3.1% | not timed | not timed | 517.97 ± 0.6% | 19.55 ± 0.7% | not timed | not timed | 583.17 ± 1.7% | | 1.00 | 1.12 | 29.69 |
| 10-bounded-repeat/letters-ru | 3475 | 504.41 ± 0.5% | not timed | not timed | 480.39 ± 0.2% | 21.99 ± 18.5% | not timed | not timed | 505.30 ± 2.8% | | 1.00 | 1.05 | 22.94 |
| 10-bounded-repeat/context | 53 | 106.06 ± 2.2% | not timed | not timed | 65.62 ± 0.7% | 19.54 ± 0.3% | not timed | not timed | 106.51 ± 2.1% | | 1.00 | 1.62 | 5.43 |
| 10-bounded-repeat/capitals | 11 | 634.19 ± 8.2% | not timed | not timed | 618.01 ± 0.3% | 35.82 ± 0.1% | not timed | not timed | 636.37 ± 8.6% | | 1.00 | 1.03 | 17.70 |
| 11-unstructured-to-json/extract | 600 | 88.72 ± 1.2% | not timed | not timed | 77.42 ± 0.4% | 48.93 ± 0.4% | not timed | not timed | 89.98 ± 0.4% | | 0.99 | 1.15 | 1.81 |
| 12-dictionary/single | 1 | 560.91 ± 1.4% | not timed | not timed | 558.72 ± 0.1% | 0.41 ± 0.1% | not timed | not timed | 560.42 ± 1.2% | | 1.00 | 1.00 | 1374.62 |
| 14-quadratic/1x | 100 | 22.33 ± 1.8% | not timed | not timed | 10.03 ± 0.2% | 0.98 ± 2.9% | not timed | not timed | 22.45 ± 1.1% | | 0.99 | 2.23 | 22.83 |
| 14-quadratic/2x | 200 | 20.22 ± 0.9% | not timed | not timed | 5.55 ± 0.1% | 0.53 ± 0.7% | not timed | not timed | 20.15 ± 0.5% | | 1.00 | 3.64 | 38.12 |
| 14-quadratic/10x | 1000 | 12.47 ± 0.6% | not timed | not timed | 1.21 ± 0.3% | 0.12 ± 2.1% | not timed | not timed | 12.41 ± 0.3% | | 1.01 | 10.28 | 108.04 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.12 ± 3.3% | not timed | not timed | 0.34 ± 2.5% | 0.54 ± 5.2% | not timed | not timed | 1.12 ± 2.7% | | 1.00 | 3.27 | 2.07 |
| 04-ruff-noqa/compile-real | 1 | 104.34 ± 1.3% | not timed | not timed | 13.64 ± 0.3% | 135.64 ± 2.4% | not timed | not timed | 104.89 ± 0.3% | | 0.99 | 7.65 | 0.77 |
| 05-lexer-veryl/compile-single | 1 | 14.64 ± 1.8% | not timed | not timed | 2.51 ± 0.6% | 6.31 ± 3.1% | not timed | not timed | 14.58 ± 0.6% | | 1.00 | 5.83 | 2.32 |
| 07-unicode-character-data/compile | 1 | 116.10 ± 0.6% | not timed | not timed | 25.66 ± 0.3% | 35.36 ± 3.6% | not timed | not timed | 116.16 ± 0.7% | | 1.00 | 4.52 | 3.28 |
| 09-aws-keys/compile-full | 1 | 53.95 ± 0.6% | not timed | not timed | 8.28 ± 0.4% | 22.91 ± 1.3% | not timed | not timed | 54.12 ± 0.6% | | 1.00 | 6.51 | 2.35 |
| 09-aws-keys/compile-quick | 1 | 182.64 ± 1.4% | not timed | not timed | 46.84 ± 0.1% | 129.12 ± 1.3% | not timed | not timed | 183.63 ± 1.2% | | 0.99 | 3.90 | 1.41 |
| 10-bounded-repeat/compile-context | 1 | 63.86 ± 1.8% | not timed | not timed | 11.19 ± 0.5% | 15.75 ± 3.9% | not timed | not timed | 64.07 ± 1.2% | | 1.00 | 5.71 | 4.05 |
| 10-bounded-repeat/compile-capitals | 1 | 77.61 ± 2.2% | not timed | not timed | 8.07 ± 0.2% | 23.43 ± 3.2% | not timed | not timed | 77.97 ± 0.5% | | 1.00 | 9.61 | 3.31 |
| 11-unstructured-to-json/compile | 1 | 179.44 ± 1.2% | not timed | not timed | 41.38 ± 0.6% | 66.29 ± 4.1% | not timed | not timed | 180.83 ± 0.4% | | 0.99 | 4.34 | 2.71 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.7% | not timed | not timed | 0.07 ± 1.4% | 0.10 ± 19.1% | not timed | not timed | 0.35 ± 0.5% | | 1.00 | 5.08 | 3.60 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.65 ± 0.5% | not timed | not timed | 6.50 ± 0.1% | 0.56 ± 16.6% | not timed | not timed | 7.64 ± 2.2% | | 1.00 | 1.18 | 13.71 |
| dictionary/search/english-10 | 690 | 427.24 ± 6.6% | not timed | not timed | 164.64 ± 0.4% | 0.00 ± 0.3% | not timed | not timed | 378.40 ± 16.8% | | 1.13 | 2.60 | 156674.89 |
| dictionary/search/english-15 | 15 | 560.42 ± 1.3% | not timed | not timed | 561.27 ± 0.1% | 0.37 ± 0.2% | not timed | not timed | 561.32 ± 1.3% | | 1.00 | 1.00 | 1531.62 |
| folly/awyer-inn-busted | 1 | 21100.68 ± 0.0% | not timed | not timed | 143.75 ± 0.2% | 43.09 ± 0.3% | not timed | not timed | 21173.17 ± 0.1% | | 1.00 | 146.79 | 489.75 |
| folly/literal-never-match-rare | 0 | 21083.66 ± 0.4% | not timed | not timed | 19889.02 ± 0.4% | 40767.46 ± 0.6% | not timed | not timed | 21109.54 ± 0.2% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12839.06 ± 2.8% | not timed | not timed | 19825.75 ± 0.2% | 2197.77 ± 0.9% | not timed | not timed | 12874.12 ± 2.6% | | 1.00 | 0.65 | 5.84 |
| folly/literal-never-match-tricksy | 1 | 8946.02 ± 0.1% | not timed | not timed | 4408.32 ± 0.7% | 3047.44 ± 0.5% | not timed | not timed | 8963.34 ± 0.2% | | 1.00 | 2.03 | 2.94 |
| grep/every-line | 239963 | 1308.13 ± 0.6% | not timed | not timed | 956.08 ± 0.7% | 369.56 ± 15.9% | not timed | not timed | 1310.93 ± 0.4% | | 1.00 | 1.37 | 3.54 |
| grep/long-words-ascii | 5073 | 526.84 ± 0.4% | not timed | not timed | 470.50 ± 0.2% | 46.37 ± 6.2% | not timed | not timed | 525.92 ± 0.1% | | 1.00 | 1.12 | 11.36 |
| imported/leipzig/twain | 811 | 18840.68 ± 1.6% | not timed | not timed | 19470.81 ± 0.4% | 11823.43 ± 12.0% | not timed | not timed | 18921.39 ± 0.4% | | 1.00 | 0.97 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9584.05 ± 2.2% | not timed | not timed | 4241.70 ± 0.2% | 37.51 ± 0.3% | not timed | not timed | 9681.81 ± 2.2% | | 0.99 | 2.26 | 255.50 |
| imported/leipzig/shing | 1540 | 14282.95 ± 2.9% | not timed | not timed | 13415.36 ± 0.9% | 34.01 ± 0.1% | not timed | not timed | 14708.69 ± 3.7% | | 0.97 | 1.06 | 419.91 |
| imported/leipzig/huck-saw | 262 | 8169.96 ± 20.1% | not timed | not timed | 5594.52 ± 0.1% | 31.67 ± 0.1% | not timed | not timed | 8171.07 ± 20.7% | | 1.00 | 1.46 | 257.96 |
| imported/leipzig/word-ending-nn | 262 | 602.60 ± 0.5% | not timed | not timed | 615.44 ± 0.4% | 24.74 ± 0.5% | not timed | not timed | 603.67 ± 0.3% | | 1.00 | 0.98 | 24.36 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10177.00 ± 0.5% | not timed | not timed | 4471.94 ± 0.4% | 11.52 ± 0.1% | not timed | not timed | 10223.48 ± 1.3% | | 1.00 | 2.28 | 883.37 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7812.58 ± 1.7% | not timed | not timed | 5479.07 ± 0.2% | 16.73 ± 2.5% | not timed | not timed | 7910.54 ± 2.7% | | 0.99 | 1.43 | 467.10 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4174.37 ± 0.8% | not timed | not timed | 417.50 ± 0.8% | 10.99 ± 0.1% | not timed | not timed | 4184.41 ± 0.8% | | 1.00 | 10.00 | 379.78 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7303.76 ± 3.0% | not timed | not timed | 615.28 ± 0.1% | 11.14 ± 0.1% | not timed | not timed | 7378.62 ± 2.5% | | 0.99 | 11.87 | 655.36 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7099.70 ± 5.8% | not timed | not timed | 615.65 ± 0.1% | 9.73 ± 0.0% | not timed | not timed | 7144.61 ± 42.9% | | 0.99 | 11.53 | 729.87 |
| imported/leipzig/tom-river | 2 | 6480.76 ± 2.5% | not timed | not timed | 5138.83 ± 0.3% | 30.99 ± 0.2% | not timed | not timed | 6589.60 ± 1.9% | | 0.98 | 1.26 | 209.12 |
| imported/leipzig/ing | 78424 | 601.49 ± 0.8% | not timed | not timed | 571.36 ± 0.2% | 28.25 ± 2.8% | not timed | not timed | 602.33 ± 1.2% | | 1.00 | 1.05 | 21.29 |
| imported/leipzig/ing-whitespace | 55248 | 1931.58 ± 1.0% | not timed | not timed | 2064.48 ± 0.5% | 20.56 ± 3.4% | not timed | not timed | 1932.13 ± 1.0% | | 1.00 | 0.94 | 93.96 |
| imported/leipzig/awyer-inn | 209 | 6360.04 ± 1.6% | not timed | not timed | 4275.80 ± 0.1% | 22.61 ± 0.0% | not timed | not timed | 6409.04 ± 1.8% | | 0.99 | 1.49 | 281.32 |
| imported/leipzig/quotes-bounded | 8886 | 2391.38 ± 0.4% | not timed | not timed | 3016.91 ± 0.6% | 38.23 ± 0.2% | not timed | not timed | 2389.47 ± 0.9% | | 1.00 | 0.79 | 62.55 |
| imported/leipzig/non-ascii-alternate | 2 | 12820.36 ± 2.0% | not timed | not timed | 5665.41 ± 0.2% | 50.56 ± 0.2% | not timed | not timed | 13027.42 ± 2.3% | | 0.98 | 2.26 | 253.57 |
| imported/leipzig/math-symbols | 69 | 1978.07 ± 0.6% | not timed | not timed | 619.38 ± 0.2% | 36.60 ± 0.2% | not timed | not timed | 1980.14 ± 0.4% | | 1.00 | 3.19 | 54.05 |
| imported/leipzig/bounded-strings-ending-z | 0 | 571.76 ± 0.2% | not timed | not timed | 616.29 ± 0.0% | 22.46 ± 0.2% | not timed | not timed | 575.42 ± 0.1% | | 0.99 | 0.93 | 25.46 |
| imported/lh3lh3-reb/uri | 17549 | 916.68 ± 0.1% | not timed | not timed | 1063.43 ± 0.3% | 28.51 ± 2.2% | not timed | not timed | 917.44 ± 0.2% | | 1.00 | 0.86 | 32.15 |
| imported/lh3lh3-reb/email | 15057 | 1321.24 ± 0.1% | not timed | not timed | 1160.06 ± 0.1% | 30.83 ± 2.4% | not timed | not timed | 1323.67 ± 0.1% | | 1.00 | 1.14 | 42.85 |
| imported/lh3lh3-reb/date | 668 | 1101.95 ± 0.3% | not timed | not timed | 1038.58 ± 0.2% | 49.84 ± 3.8% | not timed | not timed | 1102.89 ± 0.2% | | 1.00 | 1.06 | 22.11 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 657.63 ± 0.2% | not timed | not timed | 422.66 ± 0.2% | 15.70 ± 0.5% | not timed | not timed | 657.06 ± 0.1% | | 1.00 | 1.56 | 41.88 |
| imported/mariomka/email | 92 | 23424.65 ± 1.1% | not timed | not timed | 29266.39 ± 1.0% | 32.65 ± 0.2% | not timed | not timed | 23587.64 ± 1.8% | | 0.99 | 0.80 | 717.50 |
| imported/mariomka/uri | 5301 | 5563.73 ± 1.7% | not timed | not timed | 6100.88 ± 0.2% | 32.50 ± 0.2% | not timed | not timed | 5603.84 ± 1.0% | | 0.99 | 0.91 | 171.17 |
| imported/mariomka/ip | 5 | 2571.38 ± 2.7% | not timed | not timed | 2963.68 ± 0.1% | 20.81 ± 0.4% | not timed | not timed | 2569.60 ± 3.3% | | 1.00 | 0.87 | 123.54 |
| imported/rsc/no-exponential | 0 | 603.72 ± 0.1% | not timed | not timed | 317.04 ± 0.0% | 23.78 ± 0.3% | not timed | not timed | 609.04 ± 0.1% | | 0.99 | 1.90 | 25.38 |
| imported/rsc/literal | 1 | 2404.39 ± 8.3% | not timed | not timed | 1658.00 ± 3.6% | 191.26 ± 17.2% | not timed | not timed | 2406.44 ± 13.6% | | 1.00 | 1.45 | 12.57 |
| imported/rsc/not-literal | 2 | 875.37 ± 1.1% | not timed | not timed | 722.52 ± 0.2% | 46.40 ± 11.1% | not timed | not timed | 877.00 ± 0.1% | | 1.00 | 1.21 | 18.87 |
| imported/rsc/match-class | 1 | 1717.56 ± 0.2% | not timed | not timed | 1643.89 ± 0.2% | 58.87 ± 14.1% | not timed | not timed | 1720.25 ± 3.1% | | 1.00 | 1.04 | 29.17 |
| imported/rsc/match-class-in-range | 1 | 1725.17 ± 6.2% | not timed | not timed | 2287.64 ± 1.6% | 60.11 ± 4.9% | not timed | not timed | 1722.71 ± 0.3% | | 1.00 | 0.75 | 28.70 |
| imported/rsc/match-class-unicode | 1 | 553.51 ± 0.5% | not timed | not timed | 510.87 ± 0.2% | 72.50 ± 0.1% | not timed | not timed | 551.70 ± 0.3% | | 1.00 | 1.08 | 7.63 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1443.25 ± 0.1% | not timed | not timed | 965.04 ± 0.1% | 228.64 ± 1.0% | not timed | not timed | 1443.07 ± 0.1% | | 1.00 | 1.50 | 6.31 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21626.58 ± 0.1% | not timed | not timed | 14346.67 ± 0.1% | 3431.40 ± 0.6% | not timed | not timed | 21679.31 ± 0.1% | | 1.00 | 1.51 | 6.30 |
| imported/rsc/anchored-literal-short-match | 4 | 715.95 ± 2.2% | not timed | not timed | 496.56 ± 0.2% | 83.21 ± 11.2% | not timed | not timed | 718.09 ± 5.3% | | 1.00 | 1.44 | 8.60 |
| imported/rsc/anchored-literal-long-match | 4 | 10625.98 ± 2.7% | not timed | not timed | 7365.74 ± 0.3% | 1232.27 ± 12.6% | not timed | not timed | 10761.90 ± 2.2% | | 0.99 | 1.44 | 8.62 |
| imported/rsc/one-pass-short | 17 | 426.70 ± 1.5% | not timed | not timed | 215.64 ± 0.1% | 31.82 ± 10.6% | not timed | not timed | 426.56 ± 7.2% | | 1.00 | 1.98 | 13.41 |
| imported/rsc/one-pass-short-not | 17 | 280.46 ± 7.0% | not timed | not timed | 225.35 ± 0.1% | 30.63 ± 9.9% | not timed | not timed | 278.52 ± 2.7% | | 1.01 | 1.24 | 9.16 |
| imported/rsc/one-pass-long-prefix | 26 | 374.58 ± 7.5% | not timed | not timed | 286.06 ± 0.6% | 95.43 ± 15.0% | not timed | not timed | 382.95 ± 1.4% | | 0.98 | 1.31 | 3.93 |
| imported/rsc/one-pass-long-prefix-not | 26 | 381.47 ± 2.0% | not timed | not timed | 283.99 ± 0.1% | 66.17 ± 19.4% | not timed | not timed | 383.34 ± 2.3% | | 1.00 | 1.34 | 5.76 |
| imported/rsc/long-needle1 | 31 | 21895.83 ± 0.2% | not timed | not timed | 20138.32 ± 0.0% | 3.72 ± 0.2% | not timed | not timed | 21905.58 ± 0.1% | | 1.00 | 1.09 | 5878.37 |
| imported/rsc/long-needle2 | 31 | 22069.03 ± 0.2% | not timed | not timed | 216.29 ± 0.2% | 3.60 ± 0.2% | not timed | not timed | 22073.46 ± 0.1% | | 1.00 | 102.04 | 6132.16 |
| imported/rsc/easy0-32 | 26 | 1393.66 ± 1.8% | not timed | not timed | 1642.13 ± 1.2% | 147.89 ± 18.4% | not timed | not timed | 1406.40 ± 1.5% | | 0.99 | 0.85 | 9.42 |
| imported/rsc/easy0-1k | 26 | 12872.24 ± 0.1% | not timed | not timed | 12704.82 ± 0.8% | 2309.54 ± 15.4% | not timed | not timed | 12849.57 ± 2.1% | | 1.00 | 1.01 | 5.57 |
| imported/rsc/easy0-32k | 26 | 22687.91 ± 0.2% | not timed | not timed | 20366.91 ± 0.1% | 18843.31 ± 27.9% | not timed | not timed | 22694.58 ± 1.8% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21287.70 ± 4.7% | not timed | not timed | 19417.49 ± 2.9% | 34948.77 ± 8.3% | not timed | not timed | 21012.30 ± 4.8% | | 1.01 | 1.10 | 0.61 |
| imported/rsc/easy1-32 | 19 | 797.06 ± 4.5% | not timed | not timed | 645.31 ± 0.1% | 129.40 ± 23.1% | not timed | not timed | 797.47 ± 0.1% | | 1.00 | 1.24 | 6.16 |
| imported/rsc/easy1-1k | 19 | 16406.37 ± 8.5% | not timed | not timed | 13180.33 ± 0.4% | 2462.48 ± 11.3% | not timed | not timed | 16353.85 ± 0.1% | | 1.00 | 1.24 | 6.66 |
| imported/rsc/easy1-32k | 19 | 512868.16 ± 0.6% | not timed | not timed | 410185.43 ± 0.4% | 20385.50 ± 0.5% | not timed | not timed | 512467.40 ± 0.1% | | 1.00 | 1.25 | 25.16 |
| imported/rsc/easy1-1mb | 19 | 16492004.79 ± 0.3% | not timed | not timed | 13149909.55 ± 0.4% | 35886.57 ± 4.6% | not timed | not timed | 16447349.12 ± 0.2% | | 1.00 | 1.25 | 459.56 |
| imported/rsc/medium-32 | 27 | 769.96 ± 3.5% | not timed | not timed | 646.18 ± 0.3% | 70.17 ± 9.1% | not timed | not timed | 779.07 ± 0.2% | | 0.99 | 1.19 | 10.97 |
| imported/rsc/medium-1k | 27 | 13745.94 ± 0.7% | not timed | not timed | 11171.73 ± 0.3% | 72.25 ± 0.1% | not timed | not timed | 13887.53 ± 0.3% | | 0.99 | 1.23 | 190.25 |
| imported/rsc/medium-32k | 27 | 431878.80 ± 0.8% | not timed | not timed | 352584.17 ± 0.1% | 48.54 ± 0.2% | not timed | not timed | 433848.63 ± 0.3% | | 1.00 | 1.22 | 8897.86 |
| imported/rsc/medium-1mb | 27 | 13717325.31 ± 0.6% | not timed | not timed | 11380791.21 ± 0.2% | 48.39 ± 0.2% | not timed | not timed | 13859855.22 ± 0.3% | | 0.99 | 1.21 | 283492.17 |
| imported/rsc/hard-32 | 58 | 422.18 ± 1.8% | not timed | not timed | 369.97 ± 0.1% | 49.66 ± 8.1% | not timed | not timed | 419.00 ± 0.2% | | 1.01 | 1.14 | 8.50 |
| imported/rsc/hard-1k | 27 | 13551.11 ± 0.3% | not timed | not timed | 11522.72 ± 0.6% | 40.23 ± 0.1% | not timed | not timed | 13463.65 ± 0.2% | | 1.01 | 1.18 | 336.85 |
| imported/rsc/hard-32k | 27 | 422948.45 ± 0.2% | not timed | not timed | 361973.11 ± 0.3% | 29.34 ± 0.3% | not timed | not timed | 421268.55 ± 0.6% | | 1.00 | 1.17 | 14413.56 |
| imported/rsc/hard-1mb | 51 | 8439406.56 ± 0.1% | not timed | not timed | 7311241.04 ± 0.2% | 29.39 ± 0.1% | not timed | not timed | 8217463.70 ± 0.3% | | 1.03 | 1.15 | 287200.85 |
| imported/rsc/reallyhard0-32 | 58 | 268.27 ± 0.1% | not timed | not timed | 224.85 ± 0.1% | 49.73 ± 1.0% | not timed | not timed | 267.47 ± 10.2% | | 1.00 | 1.19 | 5.39 |
| imported/rsc/reallyhard0-1k | 27 | 585.85 ± 0.3% | not timed | not timed | 581.46 ± 0.1% | 40.86 ± 0.1% | not timed | not timed | 581.96 ± 0.4% | | 1.01 | 1.01 | 14.34 |
| imported/rsc/reallyhard0-32k | 27 | 603.85 ± 0.4% | not timed | not timed | 617.84 ± 0.1% | 29.38 ± 0.3% | not timed | not timed | 600.90 ± 0.1% | | 1.00 | 0.98 | 20.55 |
| imported/rsc/reallyhard0-1mb | 51 | 567.06 ± 0.6% | not timed | not timed | 618.03 ± 0.1% | 29.43 ± 0.1% | not timed | not timed | 570.97 ± 0.4% | | 0.99 | 0.92 | 19.26 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.85 ± 2.0% | not timed | not timed | 197.22 ± 0.2% | 60.44 ± 4.4% | not timed | not timed | 291.87 ± 8.2% | | 1.00 | 1.48 | 4.83 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6909.62 ± 0.1% | not timed | not timed | 5917.72 ± 0.2% | 33.99 ± 2.7% | not timed | not timed | 6928.75 ± 0.1% | | 1.00 | 1.17 | 203.26 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21747.22 ± 0.1% | not timed | not timed | 19218.09 ± 0.1% | 25.07 ± 0.6% | not timed | not timed | 21754.22 ± 0.1% | | 1.00 | 1.13 | 867.54 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21189.77 ± 1.5% | not timed | not timed | 19591.35 ± 1.2% | 24.98 ± 0.9% | not timed | not timed | 21256.99 ± 0.9% | | 1.00 | 1.08 | 848.33 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.93 ± 1.9% | not timed | not timed | 213.82 ± 1.0% | 60.51 ± 12.4% | not timed | not timed | 285.86 ± 1.6% | | 1.00 | 1.33 | 4.71 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5859.96 ± 0.2% | not timed | not timed | 6207.86 ± 0.3% | 34.26 ± 3.2% | not timed | not timed | 5875.06 ± 0.1% | | 1.00 | 0.94 | 171.03 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21139.30 ± 0.1% | not timed | not timed | 19302.57 ± 0.1% | 25.00 ± 1.1% | not timed | not timed | 21149.28 ± 0.1% | | 1.00 | 1.10 | 845.51 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20994.92 ± 0.6% | not timed | not timed | 19230.29 ± 1.1% | 24.69 ± 2.8% | not timed | not timed | 21080.25 ± 1.5% | | 1.00 | 1.09 | 850.41 |
| imported/sherlock/name-sherlock | 776 | 19361.85 ± 4.5% | not timed | not timed | 18257.70 ± 1.5% | 8723.55 ± 24.3% | not timed | not timed | 19356.99 ± 2.1% | | 1.00 | 1.06 | 2.22 |
| imported/sherlock/name-holmes | 2766 | 14169.49 ± 4.8% | not timed | not timed | 15440.59 ± 0.4% | 3310.09 ± 4.4% | not timed | not timed | 14693.95 ± 5.8% | | 0.96 | 0.92 | 4.28 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19488.15 ± 2.2% | not timed | not timed | 18327.57 ± 0.8% | 8039.81 ± 50.8% | not timed | not timed | 19485.44 ± 0.8% | | 1.00 | 1.06 | 2.42 |
| imported/sherlock/name-sherlock-casei | 816 | 15340.73 ± 0.3% | not timed | not timed | 4007.22 ± 0.1% | 32.50 ± 0.2% | not timed | not timed | 15326.13 ± 0.3% | | 1.00 | 3.83 | 471.99 |
| imported/sherlock/name-holmes-casei | 2802 | 9279.88 ± 7.1% | not timed | not timed | 3318.55 ± 0.1% | 36.90 ± 1.7% | not timed | not timed | 9281.18 ± 1.5% | | 1.00 | 2.80 | 251.46 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12264.15 ± 0.4% | not timed | not timed | 3943.87 ± 0.1% | 32.46 ± 0.3% | not timed | not timed | 12271.65 ± 0.3% | | 1.00 | 3.11 | 377.79 |
| imported/sherlock/name-whitespace | 1461 | 15241.75 ± 1.6% | not timed | not timed | 14186.38 ± 0.7% | 7350.60 ± 23.2% | not timed | not timed | 15218.84 ± 1.9% | | 1.00 | 1.07 | 2.07 |
| imported/sherlock/name-alt1 | 1142 | 11521.56 ± 2.5% | not timed | not timed | 16101.37 ± 0.6% | 4094.73 ± 18.8% | not timed | not timed | 11538.25 ± 0.8% | | 1.00 | 0.72 | 2.81 |
| imported/sherlock/name-alt2 | 3542 | 8849.90 ± 0.6% | not timed | not timed | 3812.49 ± 0.2% | 31.24 ± 0.2% | not timed | not timed | 8817.53 ± 0.8% | | 1.00 | 2.32 | 283.32 |
| imported/sherlock/name-alt3 | 4507 | 5545.43 ± 0.7% | not timed | not timed | 3633.20 ± 0.1% | 9.97 ± 0.3% | not timed | not timed | 5563.97 ± 0.4% | | 1.00 | 1.53 | 556.35 |
| imported/sherlock/name-alt3-casei | 4593 | 1522.97 ± 2.4% | not timed | not timed | 286.13 ± 0.3% | 6.44 ± 0.1% | not timed | not timed | 1527.91 ± 0.7% | | 1.00 | 5.32 | 236.62 |
| imported/sherlock/name-alt4 | 3686 | 6390.94 ± 1.3% | not timed | not timed | 3785.14 ± 0.3% | 31.34 ± 0.2% | not timed | not timed | 6402.32 ± 0.1% | | 1.00 | 1.69 | 203.93 |
| imported/sherlock/name-alt4-casei | 4254 | 2791.07 ± 2.3% | not timed | not timed | 2583.92 ± 0.1% | 19.85 ± 0.3% | not timed | not timed | 2800.35 ± 1.1% | | 1.00 | 1.08 | 140.63 |
| imported/sherlock/name-alt5 | 4028 | 6336.81 ± 0.3% | not timed | not timed | 3748.21 ± 0.1% | 21.86 ± 0.1% | not timed | not timed | 6349.24 ± 0.4% | | 1.00 | 1.69 | 289.93 |
| imported/sherlock/name-alt5-casei | 4104 | 3486.48 ± 2.1% | not timed | not timed | 2224.78 ± 0.3% | 14.33 ± 0.1% | not timed | not timed | 3498.11 ± 1.3% | | 1.00 | 1.57 | 243.36 |
| imported/sherlock/no-match-uncommon | 0 | 21304.40 ± 0.5% | not timed | not timed | 19260.13 ± 1.2% | 34956.39 ± 0.7% | not timed | not timed | 21281.50 ± 0.7% | | 1.00 | 1.11 | 0.61 |
| imported/sherlock/no-match-common | 0 | 19183.34 ± 0.7% | not timed | not timed | 19244.42 ± 1.0% | 1238.22 ± 0.5% | not timed | not timed | 19220.98 ± 0.7% | | 1.00 | 1.00 | 15.49 |
| imported/sherlock/no-match-really-common | 0 | 15125.39 ± 0.3% | not timed | not timed | 18466.71 ± 1.8% | 1236.53 ± 0.9% | not timed | not timed | 15133.18 ± 0.3% | | 1.00 | 0.82 | 12.23 |
| imported/sherlock/the-lower | 21654 | 2214.81 ± 1.3% | not timed | not timed | 2327.53 ± 0.3% | 239.76 ± 19.1% | not timed | not timed | 2230.37 ± 0.7% | | 0.99 | 0.95 | 9.24 |
| imported/sherlock/the-upper | 2223 | 12105.08 ± 1.6% | not timed | not timed | 13478.51 ± 1.0% | 2684.24 ± 12.3% | not timed | not timed | 12106.62 ± 1.1% | | 1.00 | 0.90 | 4.51 |
| imported/sherlock/the-casei | 23961 | 1928.39 ± 1.5% | not timed | not timed | 1316.35 ± 0.3% | 34.81 ± 20.9% | not timed | not timed | 1932.84 ± 0.6% | | 1.00 | 1.46 | 55.40 |
| imported/sherlock/everything-greedy | 581881 | 279.51 ± 0.6% | not timed | not timed | 166.16 ± 0.1% | 28.77 ± 32.1% | not timed | not timed | 280.20 ± 0.3% | | 1.00 | 1.68 | 9.71 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.92 ± 0.0% | not timed | not timed | 213.94 ± 0.1% | 32.91 ± 0.1% | not timed | not timed | 490.39 ± 0.6% | | 1.00 | 2.30 | 14.95 |
| imported/sherlock/letters | 447175 | 59.91 ± 9.6% | not timed | not timed | 33.25 ± 0.2% | 5.18 ± 2.7% | not timed | not timed | 60.12 ± 9.2% | | 1.00 | 1.80 | 11.56 |
| imported/sherlock/letters-upper | 14180 | 442.22 ± 0.1% | not timed | not timed | 370.77 ± 0.1% | 29.44 ± 17.6% | not timed | not timed | 444.62 ± 1.3% | | 0.99 | 1.19 | 15.02 |
| imported/sherlock/letters-lower | 432995 | 61.17 ± 1.2% | not timed | not timed | 33.87 ± 0.2% | 7.53 ± 49.6% | not timed | not timed | 61.45 ± 1.3% | | 1.00 | 1.81 | 8.13 |
| imported/sherlock/words | 447639 | 112.56 ± 0.7% | not timed | not timed | 83.09 ± 0.3% | 13.81 ± 32.4% | not timed | not timed | 112.38 ± 1.0% | | 1.00 | 1.35 | 8.15 |
| imported/sherlock/before-holmes | 4073 | 10319.33 ± 0.5% | not timed | not timed | 8419.28 ± 0.3% | 23.70 ± 1.1% | not timed | not timed | 10311.45 ± 0.3% | | 1.00 | 1.23 | 435.38 |
| imported/sherlock/before-after-holmes | 2593 | 9687.09 ± 0.8% | not timed | not timed | 9522.84 ± 0.4% | 23.75 ± 1.4% | not timed | not timed | 9716.98 ± 0.7% | | 1.00 | 1.02 | 407.82 |
| imported/sherlock/holmes-cochar-watson | 150 | 5221.60 ± 0.2% | not timed | not timed | 3426.09 ± 0.2% | 31.05 ± 0.2% | not timed | not timed | 5141.43 ± 0.4% | | 1.02 | 1.52 | 168.18 |
| imported/sherlock/holmes-coword-watson | 14309 | 1264.68 ± 2.8% | not timed | not timed | 1122.53 ± 0.2% | 6.79 ± 0.3% | not timed | not timed | 1267.39 ± 2.8% | | 1.00 | 1.13 | 186.37 |
| imported/sherlock/quotes | 14437 | 1460.25 ± 0.2% | not timed | not timed | 1761.97 ± 0.8% | 35.08 ± 0.2% | not timed | not timed | 1445.33 ± 0.2% | | 1.01 | 0.83 | 41.63 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17193.68 ± 0.2% | not timed | not timed | 15688.38 ± 0.9% | 36.68 ± 0.2% | not timed | not timed | 17097.86 ± 0.7% | | 1.01 | 1.10 | 468.77 |
| imported/sherlock/word-ending-n | 35297 | 472.10 ± 0.3% | not timed | not timed | 410.21 ± 0.1% | 23.53 ± 16.5% | not timed | not timed | 473.49 ± 3.5% | | 1.00 | 1.15 | 20.06 |
| imported/sherlock/repeated-class-negation | 2130 | 12450.99 ± 0.4% | not timed | not timed | 10607.37 ± 0.7% | 11.57 ± 0.2% | not timed | not timed | 12470.15 ± 0.4% | | 1.00 | 1.17 | 1075.92 |
| imported/sherlock/ing-suffix | 20547 | 560.74 ± 0.4% | not timed | not timed | 517.38 ± 0.1% | 28.85 ± 0.2% | not timed | not timed | 562.06 ± 0.4% | | 1.00 | 1.08 | 19.44 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1663.90 ± 0.3% | not timed | not timed | 2092.76 ± 0.2% | 20.55 ± 0.2% | not timed | not timed | 1666.43 ± 0.3% | | 1.00 | 0.80 | 80.99 |
| opt/accelerate/whole-line | 239963 | 457.78 ± 0.4% | not timed | not timed | 374.34 ± 0.3% | 91.97 ± 17.5% | not timed | not timed | 457.58 ± 0.1% | | 1.00 | 1.22 | 4.98 |
| opt/accelerate/non-dna | 16745 | 427.86 ± 0.4% | not timed | not timed | 398.42 ± 0.4% | 29.56 ± 21.3% | not timed | not timed | 429.55 ± 2.0% | | 1.00 | 1.07 | 14.48 |
| opt/backtrack/words-english | 40536 | 130.47 ± 0.1% | not timed | not timed | 94.86 ± 0.2% | 19.96 ± 6.1% | not timed | not timed | 130.76 ± 6.0% | | 1.00 | 1.38 | 6.54 |
| opt/fixed-length/too-small-ascii | 0 | 1342.29 ± 0.1% | not timed | not timed | 697.34 ± 0.5% | 80.26 ± 0.7% | not timed | not timed | 1349.90 ± 0.3% | | 0.99 | 1.92 | 16.72 |
| opt/fixed-length/too-big-ascii | 0 | 10403.73 ± 0.2% | not timed | not timed | 5763.76 ± 0.3% | 124.61 ± 0.7% | not timed | not timed | 10461.35 ± 0.5% | | 0.99 | 1.81 | 83.49 |
| opt/fixed-length/go33484-1 | 0 | 2006379.27 ± 0.6% | not timed | not timed | 1103953.33 ± 0.4% | 61524.26 ± 0.5% | not timed | not timed | 1995794.69 ± 0.4% | | 1.01 | 1.82 | 32.61 |
| opt/fixed-length/go33484-2 | 0 | 2012840.05 ± 0.4% | not timed | not timed | 1107260.16 ± 0.6% | 32550.80 ± 1.0% | not timed | not timed | 2003349.33 ± 0.6% | | 1.00 | 1.82 | 61.84 |
| opt/fixed-length/go33484-3 | 0 | 199935.19 ± 1.0% | not timed | not timed | 109719.91 ± 0.5% | 765.10 ± 0.2% | not timed | not timed | 200016.73 ± 1.0% | | 1.00 | 1.82 | 261.32 |
| opt/literal-alt/one-pattern | 1 | 560.77 ± 1.8% | not timed | not timed | 543.77 ± 0.1% | 0.40 ± 0.2% | not timed | not timed | 558.32 ± 1.7% | | 1.00 | 1.03 | 1409.75 |
| opt/onepass/fn-predicate | 916 | 377.52 ± 0.6% | not timed | not timed | 334.24 ± 0.1% | 202.11 ± 14.8% | not timed | not timed | 375.92 ± 0.9% | | 1.00 | 1.13 | 1.87 |
| opt/onepass/first-three-words-english | 35128 | 182.40 ± 12.2% | not timed | not timed | 203.51 ± 0.1% | 81.82 ± 11.2% | not timed | not timed | 183.99 ± 8.0% | | 0.99 | 0.90 | 2.23 |
| opt/prefilter/literal-english | 1 | 19216.71 ± 0.3% | not timed | not timed | 19601.34 ± 0.3% | 17290.60 ± 0.4% | not timed | not timed | 19238.03 ± 0.6% | | 1.00 | 0.98 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13453.63 ± 0.3% | not timed | not timed | 4314.55 ± 0.1% | 32.78 ± 0.5% | not timed | not timed | 13438.81 ± 0.4% | | 1.00 | 3.12 | 410.41 |
| opt/prefilter/literal-russian | 1 | 21463.56 ± 0.3% | not timed | not timed | 19966.68 ± 0.2% | 3326.48 ± 0.2% | not timed | not timed | 21447.34 ± 0.3% | | 1.00 | 1.07 | 6.45 |
| opt/prefilter/literal-casei-russian | 1 | 8600.10 ± 0.1% | not timed | not timed | 3893.65 ± 0.1% | 31.71 ± 1.0% | not timed | not timed | 8583.14 ± 0.2% | | 1.00 | 2.21 | 271.17 |
| opt/prefilter/rust-functions | 948 | 6797.58 ± 0.3% | not timed | not timed | 8880.23 ± 0.8% | 1865.99 ± 0.5% | not timed | not timed | 6798.84 ± 0.3% | | 1.00 | 0.77 | 3.64 |
| opt/reverse-anchored/word-end | 1 | 29388918.34 ± 0.0% | not timed | not timed | 21500935.83 ± 0.7% | 50.46 ± 0.1% | not timed | not timed | 29318411.47 ± 0.1% | | 1.00 | 1.37 | 582426.43 |
| opt/reverse-inner/holmes | 2593 | 9693.04 ± 0.9% | not timed | not timed | 9481.48 ± 0.4% | 24.05 ± 1.6% | not timed | not timed | 9708.35 ± 0.7% | | 1.00 | 1.02 | 403.07 |
| opt/reverse-inner/email | 47 | 35696.15 ± 1.8% | not timed | not timed | 44774.35 ± 19.0% | 32.33 ± 0.1% | not timed | not timed | 36077.63 ± 5.1% | | 0.99 | 0.80 | 1104.25 |
| opt/reverse-inner/factored-prefix | 3542 | 593.07 ± 0.4% | not timed | not timed | 596.20 ± 0.1% | 12.58 ± 0.2% | not timed | not timed | 592.11 ± 1.3% | | 1.00 | 0.99 | 47.15 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20376.64 ± 0.3% | not timed | not timed | 616.54 ± 0.1% | 74.90 ± 0.1% | not timed | not timed | 20605.33 ± 0.0% | | 0.99 | 33.05 | 272.05 |
| opt/reverse-inner/no-quadratic-forward | 0 | 671.71 ± 4.6% | not timed | not timed | 287.32 ± 0.1% | 24.89 ± 0.1% | not timed | not timed | 668.76 ± 4.2% | | 1.00 | 2.34 | 26.99 |
| opt/reverse-suffix/holmes | 4073 | 10312.11 ± 0.5% | not timed | not timed | 8425.44 ± 0.4% | 23.64 ± 0.9% | not timed | not timed | 10304.04 ± 0.2% | | 1.00 | 1.22 | 436.26 |
| opt/reverse-suffix/no-quadratic | 0 | 20453.04 ± 0.1% | not timed | not timed | 611.48 ± 0.5% | 74.95 ± 0.3% | not timed | not timed | 20602.13 ± 0.1% | | 0.99 | 33.45 | 272.88 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.69 ± 9.5% | not timed | not timed | 132.41 ± 0.2% | 13.12 ± 13.6% | not timed | not timed | 159.41 ± 2.8% | | 1.00 | 1.21 | 12.17 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 159.93 ± 2.6% | not timed | not timed | 131.35 ± 0.2% | 14.18 ± 16.9% | not timed | not timed | 160.77 ± 10.8% | | 0.99 | 1.22 | 11.28 |
| reported/i1095-word-repetition/unicode-search | 512 | 196.43 ± 24.1% | not timed | not timed | 0.55 ± 0.3% | 112.30 ± 8.0% | not timed | not timed | 205.93 ± 24.7% | | 0.95 | 358.04 | 1.75 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.05 ± 0.2% | not timed | not timed | 294.23 ± 0.1% | 103.19 ± 1.1% | not timed | not timed | 320.98 ± 0.2% | | 1.00 | 1.09 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10190.85 ± 0.9% | not timed | not timed | 4467.45 ± 0.5% | 11.52 ± 0.1% | not timed | not timed | 10246.97 ± 1.2% | | 0.99 | 2.28 | 884.32 |
| reported/i13-subset-regex/original-unicode | 4094 | 10172.17 ± 1.7% | not timed | not timed | 252.05 ± 3.1% | 11.51 ± 0.2% | not timed | not timed | 10158.31 ± 1.1% | | 1.00 | 40.36 | 883.85 |
| reported/i13-subset-regex/big-ascii | 1955 | 9658.79 ± 3.1% | not timed | not timed | 68.40 ± 3.5% | 9.86 ± 0.1% | not timed | not timed | 9656.51 ± 2.6% | | 1.00 | 141.21 | 979.72 |
| reported/i13-subset-regex/big-unicode | 1955 | 9604.55 ± 2.7% | not timed | not timed | 12.21 ± 54.9% | 9.85 ± 0.1% | not timed | not timed | 9676.89 ± 2.3% | | 0.99 | 786.73 | 975.10 |
| reported/i13-subset-regex/huge-ascii | 55 | 9221.45 ± 2.7% | not timed | not timed | 11.02 ± 0.1% | 8.77 ± 0.1% | not timed | not timed | 9227.69 ± 2.5% | | 1.00 | 836.57 | 1051.68 |
| reported/i13-subset-regex/huge-unicode | 55 | 9131.81 ± 2.6% | not timed | not timed | 11.00 ± 0.3% | 8.76 ± 0.3% | not timed | not timed | 9173.66 ± 2.7% | | 1.00 | 830.51 | 1041.96 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.89 ± 0.1% | not timed | not timed | 11.03 ± 0.0% | 8.75 ± 0.2% | not timed | not timed | 5.86 ± 0.1% | | 1.01 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.89 ± 0.1% | not timed | not timed | 11.00 ± 0.4% | 8.75 ± 0.3% | not timed | not timed | 5.86 ± 0.0% | | 1.00 | 0.54 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 481.82 ± 0.2% | not timed | not timed | 104.65 ± 0.1% | 6.65 ± 0.2% | not timed | not timed | 480.26 ± 0.2% | | 1.00 | 4.60 | 72.44 |
| reported/i787-keywords/opt-ascii | 5674 | 480.84 ± 0.3% | not timed | not timed | 271.38 ± 0.2% | 10.24 ± 0.2% | not timed | not timed | 481.07 ± 0.4% | | 1.00 | 1.77 | 46.96 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.3% | not timed | not timed | 4.96 ± 0.3% | 0.05 ± 0.2% | not timed | not timed | 7.11 ± 0.6% | | 1.01 | 1.45 | 145.18 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.76 ± 0.1% | 0.01 ± 0.1% | not timed | not timed | 3.41 ± 0.1% | | 1.01 | 1.25 | 270.37 |
| slow/quadratic-haystack-1x | 100 | 22.72 ± 7.6% | not timed | not timed | 10.04 ± 0.1% | 1.00 ± 13.7% | not timed | not timed | 22.75 ± 1.9% | | 1.00 | 2.26 | 22.68 |
| slow/quadratic-haystack-2x | 200 | 20.16 ± 0.7% | not timed | not timed | 5.55 ± 0.1% | 0.55 ± 0.9% | not timed | not timed | 20.12 ± 7.7% | | 1.00 | 3.63 | 36.89 |
| unicode/codepoints/any-one | 1112064 | 293.88 ± 0.5% | not timed | not timed | 170.09 ± 0.3% | 18.46 ± 2.4% | not timed | not timed | 293.70 ± 0.5% | | 1.00 | 1.73 | 15.92 |
| unicode/codepoints/any-all | 4382592 | 292.49 ± 0.7% | not timed | not timed | 246.72 ± 0.1% | 117.24 ± 0.1% | not timed | not timed | 291.85 ± 0.2% | | 1.00 | 1.19 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.78 ± 0.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 602.99 ± 0.4% | not timed | not timed | 616.32 ± 0.2% | 135.50 ± 0.1% | not timed | not timed | 602.98 ± 0.5% | | 1.00 | 0.98 | 4.45 |
| unicode/overlapping-words/ascii | 6156 | 44.66 ± 0.3% | not timed | not timed | 38.38 ± 0.1% | 3.93 ± 1.4% | not timed | not timed | 44.72 ± 0.5% | | 1.00 | 1.16 | 11.35 |
| unicode/overlapping-words/english | 6156 | 16.36 ± 0.2% | not timed | not timed | 4.12 ± 0.2% | 2.34 ± 0.5% | not timed | not timed | 14.79 ± 0.2% | | 1.11 | 3.97 | 7.00 |
| unicode/overlapping-words/russian | 5710 | 8.03 ± 9.4% | not timed | not timed | 3.87 ± 0.2% | 6.33 ± 11.2% | not timed | not timed | 6.63 ± 0.1% | | 1.21 | 2.08 | 1.27 |
| unicode/word/boundary-any-english | 450561 | 122.08 ± 9.0% | not timed | not timed | 82.96 ± 0.4% | 11.64 ± 19.9% | not timed | not timed | 125.72 ± 0.7% | | 0.97 | 1.47 | 10.49 |
| unicode/word/boundary-long-english | 3466 | 608.99 ± 0.4% | not timed | not timed | 603.43 ± 0.3% | 32.60 ± 0.4% | not timed | not timed | 607.98 ± 0.4% | | 1.00 | 1.01 | 18.68 |
| unicode/word/around-holmes-english | 27 | 18139.00 ± 0.3% | not timed | not timed | 19332.31 ± 0.2% | 22.04 ± 1.1% | not timed | not timed | 18103.79 ± 0.5% | | 1.00 | 0.94 | 823.05 |
| wild/bibleref/long | 874 | 567.88 ± 0.4% | not timed | not timed | 580.86 ± 0.1% | 6.47 ± 0.1% | not timed | not timed | 566.37 ± 0.1% | | 1.00 | 0.98 | 87.71 |
| wild/bibleref/short | 30 | 28.96 ± 0.8% | not timed | not timed | 30.88 ± 0.3% | 13.99 ± 10.9% | not timed | not timed | 28.72 ± 3.0% | | 1.01 | 0.94 | 2.07 |
| wild/bibleref/line | 874 | 396.41 ± 1.9% | not timed | not timed | 213.22 ± 0.2% | 9.25 ± 8.4% | not timed | not timed | 394.87 ± 0.2% | | 1.00 | 1.86 | 42.83 |
| wild/caddy/caddy | 6 | 415.13 ± 7.5% | not timed | not timed | 249.04 ± 0.0% | 67.90 ± 11.8% | not timed | not timed | 415.56 ± 0.2% | | 1.00 | 1.67 | 6.11 |
| wild/dot-star-capture/rust-src-tools | 6 | 1060.85 ± 0.3% | not timed | not timed | 350.40 ± 0.3% | 13.30 ± 0.2% | not timed | not timed | 1061.30 ± 0.8% | | 1.00 | 3.03 | 79.75 |
| wild/ruff/noqa | 84 | 443.90 ± 0.2% | not timed | not timed | 461.06 ± 0.1% | 19.60 ± 2.1% | not timed | not timed | 444.65 ± 0.2% | | 1.00 | 0.96 | 22.64 |
| wild/ruff/unnecessary-coding-comment | 16 | 978.06 ± 0.4% | not timed | not timed | 702.81 ± 0.1% | 136.63 ± 11.2% | not timed | not timed | 978.16 ± 0.4% | | 1.00 | 1.39 | 7.16 |
| wild/ruff/string-quote-prefix | 2972 | 1410.89 ± 0.7% | not timed | not timed | 407.67 ± 0.1% | 313.56 ± 25.0% | not timed | not timed | 1410.61 ± 0.7% | | 1.00 | 3.46 | 4.50 |
| wild/ruff/space-around-operator | 1224378 | 222.32 ± 1.9% | not timed | not timed | 186.82 ± 0.0% | 18.19 ± 2.0% | not timed | not timed | 222.46 ± 1.6% | | 1.00 | 1.19 | 12.22 |
| wild/ruff/shebang | 282 | 1020.66 ± 0.4% | not timed | not timed | 327.41 ± 0.1% | 120.70 ± 9.5% | not timed | not timed | 1021.23 ± 1.5% | | 1.00 | 3.12 | 8.46 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13481.09 ± 0.4% | not timed | not timed | 13745.33 ± 0.2% | 6888.82 ± 0.5% | not timed | not timed | 13468.42 ± 0.3% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12838.17 ± 0.3% | not timed | not timed | 13362.18 ± 0.9% | 6359.08 ± 0.4% | not timed | not timed | 12835.91 ± 0.3% | | 1.00 | 0.96 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12593.98 ± 0.4% | not timed | not timed | 13621.77 ± 1.0% | 6612.40 ± 36.7% | not timed | not timed | 12526.46 ± 3.4% | | 1.01 | 0.92 | 1.90 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9707.76 ± 0.2% | not timed | not timed | 13468.99 ± 0.4% | 6731.69 ± 0.6% | not timed | not timed | 9709.03 ± 0.5% | | 1.00 | 0.72 | 1.44 |
| wild/url/search | 234965 | 453.90 ± 0.5% | not timed | not timed | 65.02 ± 0.7% | 2.24 ± 0.6% | not timed | not timed | 459.70 ± 0.6% | | 0.99 | 6.98 | 202.35 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 2.1% | not timed | not timed | 0.01 ± 1.0% | 0.01 ± 13.3% | not timed | not timed | 0.03 ± 5.7% | | 1.00 | 3.06 | 4.56 |
| dictionary/compile/english-15 | 1 | 0.35 ± 22.3% | not timed | not timed | 0.07 ± 1.4% | 0.10 ± 11.0% | not timed | not timed | 0.35 ± 1.3% | | 1.00 | 5.13 | 3.37 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.22 ± 16.8% | not timed | not timed | 0.02 ± 1.2% | 34.20 ± 8.6% | not timed | not timed | 0.22 ± 3.0% | | 1.02 | 12.04 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.11 ± 5.9% | not timed | not timed | 11.57 ± 0.4% | 54.14 ± 19.7% | not timed | not timed | 46.50 ± 2.8% | | 0.99 | 3.98 | 0.85 |
| reported/i787-keywords/compile | 1 | 35.62 ± 16.1% | not timed | not timed | 2.13 ± 0.9% | 16.81 ± 26.9% | not timed | not timed | 36.13 ± 2.9% | | 0.99 | 16.73 | 2.12 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 341.53 ± 1.3% | not timed | not timed | 118.87 ± 0.3% | 557.41 ± 8.8% | not timed | not timed | 348.04 ± 1.3% | | 0.98 | 2.87 | 0.61 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.73 ± 1.6% | not timed | not timed | 4.11 ± 0.8% | 42.46 ± 13.6% | not timed | not timed | 46.22 ± 1.1% | | 0.99 | 11.12 | 1.08 |
| unicode/compile/one-letter | 53 | 6.62 ± 3.5% | not timed | not timed | 4.54 ± 0.5% | 64.83 ± 8.1% | not timed | not timed | 6.60 ± 13.0% | | 1.00 | 1.46 | 0.10 |
| unicode/compile/fifty-letters | 1 | 0.98 ± 15.8% | not timed | not timed | 0.10 ± 0.8% | 64.22 ± 9.1% | not timed | not timed | 1.03 ± 11.2% | | 0.95 | 9.91 | 0.0153 |
| unicode/compile/fifty-letters-ascii | 1 | 216.24 ± 3.6% | not timed | not timed | 52.43 ± 0.1% | 194.80 ± 24.3% | not timed | not timed | 218.48 ± 4.5% | | 0.99 | 4.12 | 1.11 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 340.39 ± 1.3% | not timed | not timed | 48.14 ± 0.9% | 656.21 ± 17.6% | not timed | not timed | 343.94 ± 26.5% | | 0.99 | 7.07 | 0.52 |
| unicode/compile/match-every-line-ascii | 4 | 574.14 ± 13.8% | not timed | not timed | 147.13 ± 0.3% | 642.17 ± 15.8% | not timed | not timed | 589.01 ± 19.6% | | 0.97 | 3.90 | 0.89 |
| unicode/compile/negated-class-matches-codepoint | 1 | 287.36 ± 6.2% | not timed | not timed | 52.05 ± 0.3% | 1242.79 ± 25.8% | not timed | not timed | 295.72 ± 2.8% | | 0.97 | 5.52 | 0.23 |
| wild/bibleref/compile | 3 | 5.68 ± 23.6% | not timed | not timed | 1.93 ± 0.4% | 31.92 ± 17.0% | not timed | not timed | 5.84 ± 5.5% | | 0.97 | 2.94 | 0.18 |
| wild/url/compile | 1 | 0.56 ± 17.2% | not timed | not timed | 0.14 ± 0.8% | 0.45 ± 11.2% | not timed | not timed | 0.56 ± 16.1% | | 1.00 | 3.90 | 1.25 |

