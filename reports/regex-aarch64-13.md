# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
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
| literal: a word | 217 | 19348.80 ± 4.4% | 10675.41 ± 1.0% | 29.17 ± 0.4% | 18297.69 ± 3.2% | 9081.03 ± 8.8% | 17.35 ± 0.4% | 85.95 ± 0.1% | 19326.05 ± 2.9% | 1.81 | 1.00 | 1.06 | 2.13 |
| literal: a word that is not there | 0 | 21492.86 ± 1.7% | 9784.38 ± 0.8% | 29.21 ± 1.1% | 19345.71 ± 3.4% | 28811.39 ± 0.6% | 17.20 ± 0.1% | 81.98 ± 0.2% | 21433.79 ± 1.8% | 2.20 | 1.00 | 1.11 | 0.75 |
| literal: one of four words | 661 | 6433.38 ± 0.3% | 1769.85 ± 0.3% | 15.65 ± 0.1% | 3943.82 ± 0.2% | 21.83 ± 0.2% | 5.17 ± 0.1% | 6.76 ± 0.2% | 6442.99 ± 0.6% | 3.63 | 1.00 | 1.63 | 294.71 |
| literal: a word in any case | 217 | 14109.49 ± 0.4% | 1897.87 ± 0.4% | 21.98 ± 0.6% | 3972.20 ± 0.3% | 38.07 ± 0.8% | refused | differs | 14186.97 ± 0.8% | 7.43 | 0.99 | 3.55 | 370.58 |
| literal: an href attribute | 33 | 15507.98 ± 1.8% | 610.40 ± 0.7% | 27.26 ± 0.3% | 16954.77 ± 1.3% | 2247.66 ± 2.3% | 13.16 ± 0.2% | 75.02 ± 0.3% | 15551.71 ± 1.8% | 25.41 | 1.00 | 0.91 | 6.90 |
| literal: a word, second text | 123 | 19661.44 ± 3.6% | 4522.17 ± 0.4% | 28.92 ± 0.1% | 18132.62 ± 1.0% | 7426.27 ± 7.6% | 19.64 ± 0.5% | 69.22 ± 1.3% | 19501.59 ± 2.5% | 4.35 | 1.01 | 1.08 | 2.65 |
| class: two capitalized words | 1331 | 1150.88 ± 0.4% | 601.87 ± 0.3% | 27.28 ± 0.3% | 585.53 ± 0.1% | 40.65 ± 0.0% | 14.81 ± 0.1% | 68.49 ± 0.7% | 1151.74 ± 0.2% | 1.91 | 1.00 | 1.97 | 28.31 |
| class: a word that ends in ing | 3399 | 577.28 ± 0.7% | 572.69 ± 0.4% | 18.70 ± 0.2% | 548.24 ± 0.1% | 29.59 ± 6.3% | 8.14 ± 0.1% | 18.17 ± 0.2% | 576.49 ± 0.3% | 1.01 | 1.00 | 1.05 | 19.51 |
| class: a word in capitals | 2332 | 1533.34 ± 0.4% | 607.27 ± 0.2% | 28.76 ± 0.3% | 572.42 ± 0.2% | 43.49 ± 13.3% | 17.12 ± 0.2% | 82.49 ± 1.1% | 1532.32 ± 0.2% | 2.52 | 1.00 | 2.68 | 35.26 |
| class: a number | 8288 | 2588.97 ± 0.7% | 847.69 ± 0.2% | 28.40 ± 0.2% | 1730.04 ± 0.3% | 42.76 ± 14.3% | 0.56 ± 0.1% | 56.63 ± 0.1% | 2598.09 ± 0.9% | 3.05 | 1.00 | 1.50 | 60.55 |
| class: two capitalized words, second text | 5359 | 522.98 ± 0.3% | 528.32 ± 0.3% | 24.62 ± 0.0% | 486.12 ± 0.1% | 33.98 ± 13.8% | 16.65 ± 0.2% | 63.75 ± 1.0% | 521.28 ± 0.2% | 0.99 | 1.00 | 1.08 | 15.39 |
| other: a word between two words | 6104 | 788.53 ± 0.3% | 601.73 ± 0.3% | 24.58 ± 0.3% | 739.25 ± 0.3% | 109.14 ± 11.3% | 11.24 ± 0.2% | 69.50 ± 0.3% | 787.95 ± 0.3% | 1.31 | 1.00 | 1.07 | 7.23 |
| other: a number before a unit, second text | 1481 | 6157.34 ± 0.8% | 1133.93 ± 0.4% | 27.52 ± 0.1% | 5656.41 ± 0.5% | 40.75 ± 10.7% | 17.79 ± 0.2% | 66.99 ± 0.3% | 6150.25 ± 0.8% | 5.43 | 1.00 | 1.09 | 151.12 |
| other: a heading's start tag | 110 | 14021.66 ± 0.9% | 743.00 ± 0.2% | 28.39 ± 0.1% | 1709.35 ± 0.1% | 1566.08 ± 5.9% | 16.13 ± 0.4% | 88.24 ± 0.4% | 14010.93 ± 0.5% | 18.87 | 1.00 | 8.20 | 8.95 |
| other: a whole word | 217 | 16355.29 ± 2.6% | 599.06 ± 0.9% | 29.50 ± 0.4% | 14567.39 ± 0.7% | 49.28 ± 0.3% | 13.58 ± 0.4% | 55.93 ± 0.3% | 16090.77 ± 2.6% | 27.30 | 1.02 | 1.12 | 331.87 |
| other: a line's first word, second text | 3716 | 2506.37 ± 0.6% | 591.65 ± 0.4% | 31.37 ± 0.2% | 1710.72 ± 0.2% | 62.28 ± 7.3% | refused | refused | 2601.53 ± 0.5% | 4.24 | 0.96 | 1.47 | 40.25 |
| other: fourteen octets before an x | 87 | 21287.16 ± 2.6% | 233.16 ± 0.3% | 7.56 ± 0.2% | 3996.01 ± 1.3% | 10.65 ± 0.3% | differs | 17.68 ± 0.1% | 21052.07 ± 3.3% | 91.30 | 1.01 | 5.33 | 1999.23 |
| other: a Greek word | 21815 | 529.21 ± 0.6% | 425.30 ± 0.3% | 38.95 ± 0.1% | 289.49 ± 0.3% | 44.53 ± 9.1% | differs | refused | 529.67 ± 0.7% | 1.24 | 1.00 | 1.83 | 11.89 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.64 ± 0.4% | 29.66 ± 0.2% | 1.01 ± 0.5% | 19.82 ± 0.4% | 2.77 ± 1.6% | differs | 3.99 ± 0.1% | 29.60 ± 0.3% | 1.00 | 1.00 | 1.50 | 10.70 |
| a UUID | 32895 | 24.86 ± 0.1% | 24.67 ± 0.0% | 0.83 ± 0.1% | 15.15 ± 0.4% | 3.08 ± 0.6% | 0.71 ± 0.3% | 3.61 ± 0.4% | 24.69 ± 0.1% | 1.01 | 1.01 | 1.64 | 8.07 |
| an IPv4 address | 33176 | 39.15 ± 0.2% | 39.13 ± 0.2% | 2.30 ± 0.2% | 29.08 ± 0.2% | 6.66 ± 0.2% | differs | 4.12 ± 0.2% | 39.08 ± 0.1% | 1.00 | 1.00 | 1.35 | 5.88 |
| a date and time | 32954 | 34.08 ± 0.4% | 34.34 ± 0.1% | 1.61 ± 0.1% | 21.21 ± 0.8% | 7.05 ± 0.2% | 1.20 ± 0.4% | 7.08 ± 0.1% | 34.15 ± 0.2% | 0.99 | 1.00 | 1.61 | 4.83 |
| a field path | 32606 | 33.07 ± 0.3% | 33.06 ± 0.2% | 1.14 ± 0.1% | 23.08 ± 0.3% | 3.51 ± 0.3% | differs | 2.90 ± 0.3% | 33.04 ± 0.3% | 1.00 | 1.00 | 1.43 | 9.42 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.09 ± 0.4% | 11.17 ± 0.2% | 11.08 ± 0.1% | 11.32 ± 0.1% | 4.96 ± 1.0% | 0.90 ± 0.3% | none | 11.17 ± 0.3% | 0.99 | 0.99 | 0.98 | 2.24 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 215.83 ± 0.2% | 215.84 ± 0.2% | 258.11 ± 0.1% | 86.85 ± 0.2% | 220.59 ± 2.3% | 487.66 ± 0.6% | 3761.46 ± 1.0% | 215.91 ± 0.2% | 1.00 | 1.00 | 2.49 | 0.98 |
| a UUID | 62 | 148.76 ± 0.2% | 148.66 ± 0.1% | 167.76 ± 0.2% | 45.82 ± 0.5% | 98.73 ± 1.5% | 181.23 ± 1.2% | 4495.46 ± 0.3% | 148.80 ± 0.3% | 1.00 | 1.00 | 3.25 | 1.51 |
| an IPv4 address | 29 | 402.71 ± 0.2% | 402.99 ± 0.4% | 579.61 ± 1.0% | 75.78 ± 0.7% | 127.28 ± 1.7% | 293.45 ± 0.9% | 7670.03 ± 0.1% | 403.33 ± 0.5% | 1.00 | 1.00 | 5.31 | 3.16 |
| a date and time | 56 | 276.70 ± 0.2% | 276.74 ± 0.4% | 349.99 ± 0.2% | 72.19 ± 1.0% | 133.36 ± 1.8% | 322.83 ± 2.1% | 4956.12 ± 0.6% | 276.74 ± 0.3% | 1.00 | 1.00 | 3.83 | 2.07 |
| a field path | 39 | 217.41 ± 0.2% | 217.45 ± 0.1% | 260.04 ± 0.7% | 78.93 ± 0.2% | 201.13 ± 2.1% | 484.57 ± 1.0% | 4845.00 ± 0.3% | 217.62 ± 0.3% | 1.00 | 1.00 | 2.75 | 1.08 |
| literal: a word | 7 | 545.26 ± 0.3% | 582.57 ± 0.4% | 1043.89 ± 0.1% | 492.22 ± 1.5% | 606.14 ± 10.6% | 921.53 ± 0.6% | 30403.48 ± 0.3% | 545.95 ± 0.6% | 0.94 | 1.00 | 1.11 | 0.90 |
| literal: a word that is not there | 8 | 519.84 ± 0.7% | 556.74 ± 0.3% | 966.49 ± 0.5% | 451.29 ± 0.1% | 585.35 ± 2.0% | 874.07 ± 0.6% | 29027.89 ± 0.1% | 520.66 ± 0.3% | 0.93 | 1.00 | 1.15 | 0.89 |
| literal: one of four words | 26 | 221.37 ± 0.5% | 341.67 ± 0.3% | 465.48 ± 0.2% | 49.26 ± 0.2% | 236.61 ± 1.7% | 360.17 ± 0.3% | 15590.51 ± 0.1% | 221.52 ± 0.2% | 0.65 | 1.00 | 4.49 | 0.94 |
| literal: a word in any case | 11 | 419.25 ± 0.4% | 444.77 ± 0.3% | 669.95 ± 0.4% | 15.37 ± 0.7% | 636.97 ± 1.7% | refused | 23551.55 ± 0.6% | 419.55 ± 0.2% | 0.94 | 1.00 | 27.28 | 0.66 |
| literal: an href attribute | 12 | 291.27 ± 0.3% | 299.46 ± 0.5% | 389.64 ± 0.9% | 12.76 ± 34.1% | 485.65 ± 2.6% | 752.36 ± 0.8% | 21658.56 ± 0.2% | 291.09 ± 0.5% | 0.97 | 1.00 | 22.82 | 0.60 |
| literal: a word, second text | 10 | 477.12 ± 0.5% | 516.76 ± 0.6% | 856.09 ± 0.1% | 405.85 ± 1.7% | 530.49 ± 2.2% | 782.02 ± 0.6% | 27006.47 ± 0.1% | 476.73 ± 0.3% | 0.92 | 1.00 | 1.18 | 0.90 |
| class: two capitalized words | 23 | 417.92 ± 0.8% | 444.13 ± 0.6% | 665.08 ± 0.8% | 97.99 ± 0.7% | 498.84 ± 1.8% | 742.90 ± 1.9% | 6359.23 ± 0.1% | 417.53 ± 0.4% | 0.94 | 1.00 | 4.26 | 0.84 |
| class: a word that ends in ing | 9 | 507.05 ± 0.5% | 567.35 ± 0.4% | 1007.08 ± 0.2% | 131.96 ± 0.7% | 752.16 ± 0.9% | 1069.94 ± 0.5% | 15767.90 ± 0.1% | 506.86 ± 0.4% | 0.89 | 1.00 | 3.84 | 0.67 |
| class: a word in capitals | 16 | 479.74 ± 0.5% | 516.71 ± 0.4% | 865.80 ± 0.1% | 134.61 ± 1.6% | 752.24 ± 0.8% | 1003.13 ± 1.9% | 8340.33 ± 0.1% | 480.03 ± 0.1% | 0.93 | 1.00 | 3.56 | 0.64 |
| class: a number | 6 | 603.41 ± 0.5% | 661.56 ± 0.3% | 1320.13 ± 0.1% | 41.69 ± 1.1% | 1384.66 ± 1.2% | 1929.51 ± 2.8% | 22714.70 ± 0.1% | 603.71 ± 0.4% | 0.91 | 1.00 | 14.47 | 0.44 |
| class: two capitalized words, second text | 23 | 418.23 ± 0.3% | 444.99 ± 0.4% | 666.58 ± 0.2% | 99.17 ± 1.5% | 500.44 ± 1.5% | 764.43 ± 0.7% | 6358.21 ± 0.1% | 418.32 ± 0.4% | 0.94 | 1.00 | 4.22 | 0.84 |
| other: a word between two words | 13 | 473.43 ± 0.8% | 489.65 ± 0.3% | 774.22 ± 0.5% | 133.82 ± 0.8% | 502.62 ± 2.1% | 797.67 ± 0.4% | 14669.55 ± 0.1% | 474.01 ± 0.4% | 0.97 | 1.00 | 3.54 | 0.94 |
| other: a number before a unit, second text | 15 | 377.55 ± 0.3% | 413.29 ± 0.2% | 608.07 ± 0.4% | 39.59 ± 0.3% | 634.97 ± 1.0% | 897.58 ± 2.0% | 15209.39 ± 1.4% | 377.27 ± 0.1% | 0.91 | 1.00 | 9.54 | 0.59 |
| other: a heading's start tag | 13 | 307.29 ± 0.5% | 312.36 ± 0.3% | 411.04 ± 0.7% | 10.71 ± 24.6% | 626.07 ± 0.9% | 842.93 ± 1.1% | 18078.75 ± 0.0% | 307.47 ± 0.3% | 0.98 | 1.00 | 28.69 | 0.49 |
| other: a whole word | 11 | 494.40 ± 0.3% | 522.19 ± 0.6% | 860.54 ± 0.3% | 119.85 ± 0.4% | 565.17 ± 2.2% | 817.35 ± 0.5% | 26705.46 ± 0.1% | 494.25 ± 0.3% | 0.95 | 1.00 | 4.13 | 0.87 |
| other: a line's first word, second text | 17 | 483.45 ± 0.8% | 512.84 ± 0.4% | 847.28 ± 0.6% | 127.66 ± 0.4% | 707.75 ± 1.0% | refused | refused | 484.69 ± 0.7% | 0.94 | 1.00 | 3.79 | 0.68 |
| other: fourteen octets before an x | 16 | 100.90 ± 0.7% | 143.04 ± 0.9% | 164.31 ± 0.8% | 6.82 ± 19.5% | 452.70 ± 0.8% | 415.95 ± 0.6% | 12744.11 ± 0.3% | 100.67 ± 0.3% | 0.71 | 1.00 | 14.79 | 0.22 |
| other: a Greek word | 8 | 410.93 ± 0.5% | 561.56 ± 0.8% | 1011.89 ± 0.1% | 10.99 ± 10.6% | 1374.25 ± 1.3% | 1796.94 ± 0.4% | refused | 411.15 ± 0.2% | 0.73 | 1.00 | 37.38 | 0.30 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17247.82 ± 1.2% | not timed | not timed | 16062.38 ± 0.6% | 2178.95 ± 4.4% | not timed | not timed | 17156.85 ± 0.9% | | 1.01 | 1.07 | 7.92 |
| 01-literal/sherlock-casei-en | 522 | 11756.06 ± 2.0% | not timed | not timed | 3597.11 ± 0.2% | 32.46 ± 0.4% | not timed | not timed | 11801.37 ± 1.7% | | 1.00 | 3.27 | 362.15 |
| 01-literal/sherlock-ru | 724 | 17897.65 ± 0.9% | not timed | not timed | 17163.47 ± 1.2% | 1550.94 ± 9.9% | not timed | not timed | 17990.92 ± 0.6% | | 0.99 | 1.04 | 11.54 |
| 01-literal/sherlock-casei-ru | 746 | 6174.76 ± 0.2% | not timed | not timed | 3332.62 ± 0.1% | 31.58 ± 0.2% | not timed | not timed | 6181.59 ± 0.2% | | 1.00 | 1.85 | 195.53 |
| 01-literal/sherlock-zh | 30 | 18170.21 ± 0.8% | not timed | not timed | 18378.83 ± 1.2% | 2696.30 ± 17.9% | not timed | not timed | 18173.20 ± 1.6% | | 1.00 | 0.99 | 6.74 |
| 02-literal-alternate/sherlock-en | 714 | 6127.32 ± 0.5% | not timed | not timed | 3935.53 ± 0.3% | 16.65 ± 6.9% | not timed | not timed | 6141.89 ± 0.2% | | 1.00 | 1.56 | 367.90 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1983.07 ± 1.5% | not timed | not timed | 696.42 ± 0.9% | 11.04 ± 0.3% | not timed | not timed | 1979.95 ± 1.4% | | 1.00 | 2.85 | 179.58 |
| 02-literal-alternate/sherlock-ru | 899 | 5566.29 ± 0.1% | not timed | not timed | 3243.43 ± 0.1% | 22.67 ± 0.3% | not timed | not timed | 5567.71 ± 0.2% | | 1.00 | 1.72 | 245.53 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2053.86 ± 0.7% | not timed | not timed | 1226.60 ± 0.2% | 9.14 ± 0.2% | not timed | not timed | 2057.73 ± 0.5% | | 1.00 | 1.67 | 224.83 |
| 02-literal-alternate/sherlock-zh | 207 | 7335.84 ± 0.4% | not timed | not timed | 4163.12 ± 0.3% | 31.54 ± 0.1% | not timed | not timed | 7349.52 ± 0.3% | | 1.00 | 1.76 | 232.56 |
| 03-date/ascii | 111817 | 132.45 ± 0.9% | not timed | not timed | 96.68 ± 0.1% | 0.20 ± 6.7% | not timed | not timed | 132.86 ± 0.5% | | 1.00 | 1.37 | 652.98 |
| 04-ruff-noqa/real | 84 | 444.69 ± 0.1% | not timed | not timed | 459.05 ± 0.1% | 19.52 ± 1.3% | not timed | not timed | 445.47 ± 0.1% | | 1.00 | 0.97 | 22.78 |
| 04-ruff-noqa/tweaked | 44 | 842.82 ± 0.2% | not timed | not timed | 461.84 ± 0.1% | 368.56 ± 0.5% | not timed | not timed | 842.51 ± 0.1% | | 1.00 | 1.82 | 2.29 |
| 05-lexer-veryl/single | 124800 | 5.53 ± 2.8% | not timed | not timed | 5.10 ± 0.2% | 0.20 ± 3.4% | not timed | not timed | 5.54 ± 0.4% | | 1.00 | 1.09 | 27.08 |
| 06-cloud-flare-redos/original | 107 | 444.91 ± 0.1% | not timed | not timed | 216.82 ± 0.0% | 24.92 ± 0.1% | not timed | not timed | 444.76 ± 0.1% | | 1.00 | 2.05 | 17.85 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.50 ± 0.1% | not timed | not timed | 229.15 ± 0.0% | 26.78 ± 0.1% | not timed | not timed | 445.17 ± 0.2% | | 1.00 | 1.95 | 16.67 |
| 06-cloud-flare-redos/simplified-long | 10000 | 628.08 ± 0.1% | not timed | not timed | 257.29 ± 0.0% | 28.89 ± 0.1% | not timed | not timed | 628.11 ± 0.1% | | 1.00 | 2.44 | 21.74 |
| 07-unicode-character-data/parse-line | 558784 | 234.92 ± 1.9% | not timed | not timed | 170.65 ± 0.1% | 42.48 ± 3.9% | not timed | not timed | 235.72 ± 0.5% | | 1.00 | 1.38 | 5.53 |
| 08-words/all-english | 56691 | 125.21 ± 0.6% | not timed | not timed | 83.09 ± 0.1% | 12.82 ± 10.8% | not timed | not timed | 124.99 ± 0.6% | | 1.00 | 1.51 | 9.76 |
| 08-words/long-english | 839 | 616.17 ± 1.2% | not timed | not timed | 597.69 ± 0.1% | 32.58 ± 0.3% | not timed | not timed | 617.20 ± 2.0% | | 1.00 | 1.03 | 18.91 |
| 09-aws-keys/full | 0 | 1000.23 ± 0.3% | not timed | not timed | 461.73 ± 0.1% | 64.45 ± 2.0% | not timed | not timed | 1000.79 ± 0.4% | | 1.00 | 2.17 | 15.52 |
| 09-aws-keys/quick | 0 | 963.06 ± 0.2% | not timed | not timed | 988.65 ± 0.2% | 425.14 ± 0.9% | not timed | not timed | 963.67 ± 0.1% | | 1.00 | 0.97 | 2.27 |
| 10-bounded-repeat/letters-en | 1833 | 581.10 ± 2.3% | not timed | not timed | 516.15 ± 0.7% | 19.58 ± 0.3% | not timed | not timed | 585.26 ± 3.2% | | 0.99 | 1.13 | 29.67 |
| 10-bounded-repeat/letters-ru | 3475 | 507.02 ± 1.4% | not timed | not timed | 480.42 ± 0.2% | 22.11 ± 13.7% | not timed | not timed | 508.40 ± 1.2% | | 1.00 | 1.06 | 22.93 |
| 10-bounded-repeat/context | 53 | 107.35 ± 1.8% | not timed | not timed | 65.66 ± 0.5% | 19.81 ± 0.1% | not timed | not timed | 107.31 ± 2.2% | | 1.00 | 1.63 | 5.42 |
| 10-bounded-repeat/capitals | 11 | 636.71 ± 8.6% | not timed | not timed | 616.64 ± 0.1% | 36.77 ± 0.1% | not timed | not timed | 638.77 ± 8.3% | | 1.00 | 1.03 | 17.32 |
| 11-unstructured-to-json/extract | 600 | 89.18 ± 0.4% | not timed | not timed | 77.07 ± 0.1% | 49.24 ± 0.1% | not timed | not timed | 89.79 ± 0.5% | | 0.99 | 1.16 | 1.81 |
| 12-dictionary/single | 1 | 558.55 ± 1.8% | not timed | not timed | 562.39 ± 0.1% | 0.40 ± 0.1% | not timed | not timed | 563.08 ± 1.4% | | 0.99 | 0.99 | 1385.32 |
| 14-quadratic/1x | 100 | 22.63 ± 1.6% | not timed | not timed | 10.02 ± 0.5% | 0.98 ± 3.1% | not timed | not timed | 22.57 ± 1.6% | | 1.00 | 2.26 | 23.18 |
| 14-quadratic/2x | 200 | 20.18 ± 1.4% | not timed | not timed | 5.55 ± 0.2% | 0.53 ± 0.5% | not timed | not timed | 20.12 ± 0.9% | | 1.00 | 3.64 | 37.85 |
| 14-quadratic/10x | 1000 | 12.46 ± 0.4% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.5% | not timed | not timed | 12.42 ± 0.2% | | 1.00 | 10.27 | 108.05 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.12 ± 0.5% | not timed | not timed | 0.34 ± 0.5% | 0.54 ± 1.7% | not timed | not timed | 1.12 ± 1.0% | | 1.00 | 3.28 | 2.07 |
| 04-ruff-noqa/compile-real | 1 | 104.62 ± 1.8% | not timed | not timed | 13.83 ± 0.5% | 139.88 ± 1.9% | not timed | not timed | 104.86 ± 1.1% | | 1.00 | 7.56 | 0.75 |
| 05-lexer-veryl/compile-single | 1 | 14.57 ± 0.7% | not timed | not timed | 2.50 ± 1.0% | 6.41 ± 1.5% | not timed | not timed | 14.61 ± 1.4% | | 1.00 | 5.82 | 2.27 |
| 07-unicode-character-data/compile | 1 | 116.32 ± 0.6% | not timed | not timed | 26.23 ± 0.3% | 36.07 ± 2.2% | not timed | not timed | 116.30 ± 0.5% | | 1.00 | 4.43 | 3.22 |
| 09-aws-keys/compile-full | 1 | 54.15 ± 0.1% | not timed | not timed | 8.23 ± 0.6% | 23.30 ± 1.3% | not timed | not timed | 54.01 ± 0.6% | | 1.00 | 6.58 | 2.32 |
| 09-aws-keys/compile-quick | 1 | 183.34 ± 1.1% | not timed | not timed | 47.36 ± 0.4% | 132.99 ± 3.6% | not timed | not timed | 183.29 ± 0.4% | | 1.00 | 3.87 | 1.38 |
| 10-bounded-repeat/compile-context | 1 | 64.17 ± 1.0% | not timed | not timed | 11.17 ± 0.2% | 15.96 ± 2.6% | not timed | not timed | 64.02 ± 1.4% | | 1.00 | 5.75 | 4.02 |
| 10-bounded-repeat/compile-capitals | 1 | 77.95 ± 1.8% | not timed | not timed | 8.04 ± 0.4% | 23.63 ± 1.6% | not timed | not timed | 77.99 ± 1.5% | | 1.00 | 9.69 | 3.30 |
| 11-unstructured-to-json/compile | 1 | 179.62 ± 1.4% | not timed | not timed | 40.97 ± 0.4% | 67.99 ± 2.8% | not timed | not timed | 180.55 ± 0.6% | | 0.99 | 4.38 | 2.64 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.4% | not timed | not timed | 0.07 ± 14.9% | 0.10 ± 7.4% | not timed | not timed | 0.35 ± 0.5% | | 1.00 | 5.06 | 3.57 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.66 ± 2.1% | not timed | not timed | 6.48 ± 0.1% | 0.59 ± 27.2% | not timed | not timed | 7.65 ± 0.4% | | 1.00 | 1.18 | 12.90 |
| dictionary/search/english-10 | 690 | 427.47 ± 6.5% | not timed | not timed | 164.52 ± 0.5% | 0.00 ± 0.4% | not timed | not timed | 423.38 ± 6.7% | | 1.01 | 2.60 | 161984.86 |
| dictionary/search/english-15 | 15 | 559.48 ± 1.4% | not timed | not timed | 555.14 ± 0.1% | 0.37 ± 0.3% | not timed | not timed | 558.78 ± 2.0% | | 1.00 | 1.01 | 1529.94 |
| folly/awyer-inn-busted | 1 | 21093.55 ± 0.0% | not timed | not timed | 143.80 ± 0.1% | 43.91 ± 0.1% | not timed | not timed | 21176.46 ± 0.1% | | 1.00 | 146.69 | 480.36 |
| folly/literal-never-match-rare | 0 | 21146.72 ± 0.8% | not timed | not timed | 19930.65 ± 0.1% | 40989.28 ± 0.4% | not timed | not timed | 21142.86 ± 0.2% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12836.77 ± 1.6% | not timed | not timed | 19889.61 ± 0.3% | 2197.36 ± 0.7% | not timed | not timed | 12855.83 ± 1.5% | | 1.00 | 0.65 | 5.84 |
| folly/literal-never-match-tricksy | 1 | 8955.89 ± 0.3% | not timed | not timed | 4411.49 ± 0.2% | 3049.33 ± 2.9% | not timed | not timed | 8969.61 ± 0.1% | | 1.00 | 2.03 | 2.94 |
| grep/every-line | 239963 | 1308.83 ± 0.6% | not timed | not timed | 956.99 ± 0.4% | 386.89 ± 20.2% | not timed | not timed | 1311.37 ± 0.4% | | 1.00 | 1.37 | 3.38 |
| grep/long-words-ascii | 5073 | 527.19 ± 0.1% | not timed | not timed | 470.27 ± 0.1% | 46.43 ± 6.7% | not timed | not timed | 526.16 ± 0.3% | | 1.00 | 1.12 | 11.36 |
| imported/leipzig/twain | 811 | 18952.62 ± 2.0% | not timed | not timed | 19580.01 ± 1.8% | 11837.87 ± 9.6% | not timed | not timed | 19011.81 ± 0.7% | | 1.00 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9657.92 ± 1.8% | not timed | not timed | 4252.29 ± 0.1% | 37.08 ± 0.2% | not timed | not timed | 9776.46 ± 1.7% | | 0.99 | 2.27 | 260.46 |
| imported/leipzig/shing | 1540 | 14229.81 ± 4.3% | not timed | not timed | 13378.34 ± 0.6% | 34.03 ± 0.1% | not timed | not timed | 14784.84 ± 4.6% | | 0.96 | 1.06 | 418.12 |
| imported/leipzig/huck-saw | 262 | 8235.49 ± 2.9% | not timed | not timed | 5610.06 ± 0.2% | 31.60 ± 0.1% | not timed | not timed | 8461.06 ± 3.1% | | 0.97 | 1.47 | 260.62 |
| imported/leipzig/word-ending-nn | 262 | 603.82 ± 0.8% | not timed | not timed | 615.41 ± 0.4% | 24.73 ± 0.1% | not timed | not timed | 604.00 ± 0.5% | | 1.00 | 0.98 | 24.42 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10228.07 ± 0.6% | not timed | not timed | 4496.37 ± 0.9% | 11.52 ± 0.1% | not timed | not timed | 10247.03 ± 1.2% | | 1.00 | 2.27 | 887.74 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7854.97 ± 2.1% | not timed | not timed | 5490.18 ± 0.1% | 16.90 ± 0.0% | not timed | not timed | 7949.93 ± 1.7% | | 0.99 | 1.43 | 464.83 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4193.82 ± 0.8% | not timed | not timed | 417.83 ± 0.4% | 11.08 ± 0.1% | not timed | not timed | 4196.68 ± 1.6% | | 1.00 | 10.04 | 378.54 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7369.39 ± 3.7% | not timed | not timed | 614.81 ± 0.1% | 11.13 ± 0.1% | not timed | not timed | 7423.48 ± 1.9% | | 0.99 | 11.99 | 661.99 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7210.84 ± 3.2% | not timed | not timed | 615.97 ± 0.1% | 9.73 ± 0.1% | not timed | not timed | 7371.38 ± 3.3% | | 0.98 | 11.71 | 740.83 |
| imported/leipzig/tom-river | 2 | 6522.02 ± 1.9% | not timed | not timed | 5152.78 ± 0.1% | 31.00 ± 0.2% | not timed | not timed | 6615.49 ± 1.9% | | 0.99 | 1.27 | 210.39 |
| imported/leipzig/ing | 78424 | 602.57 ± 0.3% | not timed | not timed | 570.90 ± 0.3% | 28.12 ± 3.3% | not timed | not timed | 602.25 ± 0.8% | | 1.00 | 1.06 | 21.43 |
| imported/leipzig/ing-whitespace | 55248 | 1940.64 ± 1.1% | not timed | not timed | 2082.83 ± 0.3% | 20.55 ± 2.8% | not timed | not timed | 1950.19 ± 0.6% | | 1.00 | 0.93 | 94.42 |
| imported/leipzig/awyer-inn | 209 | 6375.04 ± 1.2% | not timed | not timed | 4283.28 ± 0.1% | 22.58 ± 0.1% | not timed | not timed | 6434.52 ± 1.0% | | 0.99 | 1.49 | 282.36 |
| imported/leipzig/quotes-bounded | 8886 | 2404.62 ± 1.1% | not timed | not timed | 3018.73 ± 0.3% | 38.31 ± 0.1% | not timed | not timed | 2415.87 ± 0.9% | | 1.00 | 0.80 | 62.77 |
| imported/leipzig/non-ascii-alternate | 2 | 12843.14 ± 2.9% | not timed | not timed | 5672.05 ± 0.0% | 50.70 ± 0.1% | not timed | not timed | 13105.55 ± 2.4% | | 0.98 | 2.26 | 253.32 |
| imported/leipzig/math-symbols | 69 | 1977.28 ± 1.2% | not timed | not timed | 613.70 ± 0.1% | 36.51 ± 0.5% | not timed | not timed | 1980.59 ± 0.9% | | 1.00 | 3.22 | 54.16 |
| imported/leipzig/bounded-strings-ending-z | 0 | 571.83 ± 0.3% | not timed | not timed | 618.09 ± 0.1% | 22.45 ± 0.2% | not timed | not timed | 575.51 ± 0.2% | | 0.99 | 0.93 | 25.47 |
| imported/lh3lh3-reb/uri | 17549 | 917.04 ± 0.1% | not timed | not timed | 1070.89 ± 0.2% | 28.41 ± 2.2% | not timed | not timed | 917.76 ± 0.4% | | 1.00 | 0.86 | 32.28 |
| imported/lh3lh3-reb/email | 15057 | 1321.82 ± 0.1% | not timed | not timed | 1156.75 ± 0.1% | 31.13 ± 2.3% | not timed | not timed | 1323.50 ± 0.1% | | 1.00 | 1.14 | 42.46 |
| imported/lh3lh3-reb/date | 668 | 1096.47 ± 0.4% | not timed | not timed | 1033.40 ± 0.1% | 51.69 ± 3.9% | not timed | not timed | 1102.29 ± 0.3% | | 0.99 | 1.06 | 21.21 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 657.14 ± 0.4% | not timed | not timed | 423.80 ± 0.1% | 15.78 ± 0.4% | not timed | not timed | 656.77 ± 0.1% | | 1.00 | 1.55 | 41.64 |
| imported/mariomka/email | 92 | 23436.14 ± 0.6% | not timed | not timed | 29408.00 ± 0.9% | 32.85 ± 0.1% | not timed | not timed | 23640.47 ± 0.9% | | 0.99 | 0.80 | 713.39 |
| imported/mariomka/uri | 5301 | 5586.85 ± 0.6% | not timed | not timed | 6067.20 ± 0.4% | 32.73 ± 0.4% | not timed | not timed | 5618.45 ± 0.7% | | 0.99 | 0.92 | 170.70 |
| imported/mariomka/ip | 5 | 2568.93 ± 2.6% | not timed | not timed | 2964.42 ± 0.1% | 21.02 ± 0.2% | not timed | not timed | 2573.62 ± 3.0% | | 1.00 | 0.87 | 122.23 |
| imported/rsc/no-exponential | 0 | 603.80 ± 0.1% | not timed | not timed | 321.26 ± 0.1% | 23.88 ± 0.6% | not timed | not timed | 608.62 ± 0.4% | | 0.99 | 1.88 | 25.29 |
| imported/rsc/literal | 1 | 2407.42 ± 1.8% | not timed | not timed | 1591.67 ± 8.3% | 192.48 ± 17.9% | not timed | not timed | 2405.68 ± 6.3% | | 1.00 | 1.51 | 12.51 |
| imported/rsc/not-literal | 2 | 875.59 ± 0.2% | not timed | not timed | 731.31 ± 0.3% | 46.41 ± 9.3% | not timed | not timed | 876.60 ± 2.4% | | 1.00 | 1.20 | 18.87 |
| imported/rsc/match-class | 1 | 1718.33 ± 2.7% | not timed | not timed | 1609.70 ± 0.5% | 58.41 ± 6.7% | not timed | not timed | 1717.62 ± 0.8% | | 1.00 | 1.07 | 29.42 |
| imported/rsc/match-class-in-range | 1 | 1718.82 ± 2.7% | not timed | not timed | 2422.29 ± 6.9% | 59.88 ± 6.0% | not timed | not timed | 1721.33 ± 0.4% | | 1.00 | 0.71 | 28.70 |
| imported/rsc/match-class-unicode | 1 | 551.97 ± 2.2% | not timed | not timed | 511.93 ± 0.4% | 72.38 ± 7.2% | not timed | not timed | 551.01 ± 0.4% | | 1.00 | 1.08 | 7.63 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1443.56 ± 0.1% | not timed | not timed | 937.70 ± 0.1% | 229.03 ± 0.6% | not timed | not timed | 1442.63 ± 0.1% | | 1.00 | 1.54 | 6.30 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21621.25 ± 0.1% | not timed | not timed | 14365.81 ± 0.1% | 3428.59 ± 0.8% | not timed | not timed | 21671.79 ± 0.1% | | 1.00 | 1.51 | 6.31 |
| imported/rsc/anchored-literal-short-match | 4 | 716.80 ± 1.3% | not timed | not timed | 492.69 ± 0.3% | 83.49 ± 9.6% | not timed | not timed | 717.93 ± 1.4% | | 1.00 | 1.45 | 8.59 |
| imported/rsc/anchored-literal-long-match | 4 | 10782.77 ± 2.4% | not timed | not timed | 7418.06 ± 0.1% | 1236.60 ± 13.4% | not timed | not timed | 10764.87 ± 2.1% | | 1.00 | 1.45 | 8.72 |
| imported/rsc/one-pass-short | 17 | 421.67 ± 3.2% | not timed | not timed | 214.33 ± 0.1% | 30.73 ± 11.6% | not timed | not timed | 426.40 ± 0.6% | | 0.99 | 1.97 | 13.72 |
| imported/rsc/one-pass-short-not | 17 | 280.16 ± 2.3% | not timed | not timed | 227.68 ± 0.3% | 29.90 ± 12.3% | not timed | not timed | 278.66 ± 2.2% | | 1.01 | 1.23 | 9.37 |
| imported/rsc/one-pass-long-prefix | 26 | 377.70 ± 8.1% | not timed | not timed | 284.46 ± 0.5% | 96.53 ± 15.0% | not timed | not timed | 383.94 ± 2.7% | | 0.98 | 1.33 | 3.91 |
| imported/rsc/one-pass-long-prefix-not | 26 | 378.96 ± 1.9% | not timed | not timed | 283.97 ± 0.8% | 66.51 ± 13.7% | not timed | not timed | 381.44 ± 2.5% | | 0.99 | 1.33 | 5.70 |
| imported/rsc/long-needle1 | 31 | 21914.02 ± 0.2% | not timed | not timed | 20114.19 ± 0.1% | 3.78 ± 0.1% | not timed | not timed | 21913.85 ± 0.1% | | 1.00 | 1.09 | 5799.29 |
| imported/rsc/long-needle2 | 31 | 22081.22 ± 0.1% | not timed | not timed | 216.15 ± 0.2% | 3.77 ± 0.1% | not timed | not timed | 22069.01 ± 0.1% | | 1.00 | 102.16 | 5851.58 |
| imported/rsc/easy0-32 | 26 | 1397.24 ± 0.1% | not timed | not timed | 1545.16 ± 1.8% | 148.98 ± 20.2% | not timed | not timed | 1407.20 ± 1.8% | | 0.99 | 0.90 | 9.38 |
| imported/rsc/easy0-1k | 26 | 12871.82 ± 1.5% | not timed | not timed | 12398.85 ± 1.7% | 2308.60 ± 13.3% | not timed | not timed | 12851.86 ± 2.0% | | 1.00 | 1.04 | 5.58 |
| imported/rsc/easy0-32k | 26 | 22750.28 ± 0.1% | not timed | not timed | 20356.10 ± 0.2% | 18852.44 ± 0.1% | not timed | not timed | 22698.10 ± 0.1% | | 1.00 | 1.12 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21398.54 ± 2.7% | not timed | not timed | 19616.09 ± 2.6% | 36492.25 ± 1.9% | not timed | not timed | 21352.10 ± 1.9% | | 1.00 | 1.09 | 0.59 |
| imported/rsc/easy1-32 | 19 | 796.77 ± 2.7% | not timed | not timed | 635.81 ± 0.3% | 129.34 ± 14.8% | not timed | not timed | 795.97 ± 2.7% | | 1.00 | 1.25 | 6.16 |
| imported/rsc/easy1-1k | 19 | 16403.03 ± 0.2% | not timed | not timed | 13108.44 ± 0.4% | 2491.71 ± 17.6% | not timed | not timed | 16367.24 ± 2.2% | | 1.00 | 1.25 | 6.58 |
| imported/rsc/easy1-32k | 19 | 512713.94 ± 2.1% | not timed | not timed | 408056.45 ± 0.2% | 20404.49 ± 31.4% | not timed | not timed | 512839.05 ± 0.1% | | 1.00 | 1.26 | 25.13 |
| imported/rsc/easy1-1mb | 19 | 16489403.16 ± 0.1% | not timed | not timed | 13178176.53 ± 0.3% | 37899.87 ± 1.8% | not timed | not timed | 16425405.91 ± 0.1% | | 1.00 | 1.25 | 435.08 |
| imported/rsc/medium-32 | 27 | 737.19 ± 0.8% | not timed | not timed | 635.16 ± 0.2% | 69.86 ± 13.1% | not timed | not timed | 780.66 ± 0.4% | | 0.94 | 1.16 | 10.55 |
| imported/rsc/medium-1k | 27 | 13237.03 ± 0.7% | not timed | not timed | 11343.44 ± 0.2% | 72.22 ± 0.5% | not timed | not timed | 13937.59 ± 0.5% | | 0.95 | 1.17 | 183.30 |
| imported/rsc/medium-32k | 27 | 409677.44 ± 0.8% | not timed | not timed | 355656.17 ± 0.2% | 48.56 ± 0.1% | not timed | not timed | 434035.50 ± 0.4% | | 0.94 | 1.15 | 8436.00 |
| imported/rsc/medium-1mb | 27 | 13232059.02 ± 0.7% | not timed | not timed | 11451679.47 ± 0.3% | 48.53 ± 0.3% | not timed | not timed | 13939085.03 ± 0.4% | | 0.95 | 1.16 | 272633.24 |
| imported/rsc/hard-32 | 58 | 424.55 ± 0.1% | not timed | not timed | 368.95 ± 0.1% | 49.65 ± 7.2% | not timed | not timed | 419.05 ± 1.6% | | 1.01 | 1.15 | 8.55 |
| imported/rsc/hard-1k | 27 | 13546.37 ± 0.1% | not timed | not timed | 11585.55 ± 0.3% | 40.66 ± 0.1% | not timed | not timed | 13416.65 ± 0.5% | | 1.01 | 1.17 | 333.19 |
| imported/rsc/hard-32k | 27 | 423170.58 ± 0.1% | not timed | not timed | 361159.68 ± 0.3% | 29.41 ± 0.0% | not timed | not timed | 418852.89 ± 0.5% | | 1.01 | 1.17 | 14390.53 |
| imported/rsc/hard-1mb | 51 | 8440691.53 ± 0.1% | not timed | not timed | 7221159.94 ± 0.1% | 29.44 ± 0.1% | not timed | not timed | 8220787.04 ± 0.4% | | 1.03 | 1.17 | 286756.08 |
| imported/rsc/reallyhard0-32 | 58 | 268.35 ± 2.5% | not timed | not timed | 223.53 ± 0.1% | 49.67 ± 7.9% | not timed | not timed | 267.56 ± 0.2% | | 1.00 | 1.20 | 5.40 |
| imported/rsc/reallyhard0-1k | 27 | 582.07 ± 1.0% | not timed | not timed | 580.21 ± 0.2% | 40.84 ± 0.1% | not timed | not timed | 580.60 ± 0.8% | | 1.00 | 1.00 | 14.25 |
| imported/rsc/reallyhard0-32k | 27 | 603.34 ± 0.5% | not timed | not timed | 612.59 ± 0.1% | 29.44 ± 0.4% | not timed | not timed | 597.98 ± 0.5% | | 1.01 | 0.98 | 20.49 |
| imported/rsc/reallyhard0-1mb | 51 | 564.20 ± 0.7% | not timed | not timed | 618.03 ± 0.2% | 29.48 ± 0.1% | not timed | not timed | 570.37 ± 0.2% | | 0.99 | 0.91 | 19.14 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.91 ± 2.1% | not timed | not timed | 196.35 ± 0.0% | 57.94 ± 10.5% | not timed | not timed | 291.47 ± 2.0% | | 1.00 | 1.49 | 5.04 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6914.42 ± 0.1% | not timed | not timed | 5961.51 ± 0.3% | 33.99 ± 1.4% | not timed | not timed | 6923.75 ± 0.1% | | 1.00 | 1.16 | 203.43 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21670.81 ± 0.0% | not timed | not timed | 19246.68 ± 0.0% | 24.91 ± 0.9% | not timed | not timed | 21760.62 ± 0.0% | | 1.00 | 1.13 | 870.13 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 20486.16 ± 3.0% | not timed | not timed | 19027.33 ± 1.8% | 25.04 ± 1.1% | not timed | not timed | 20582.29 ± 1.0% | | 1.00 | 1.08 | 818.17 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.76 ± 1.8% | not timed | not timed | 212.68 ± 0.9% | 60.94 ± 13.2% | not timed | not timed | 285.58 ± 2.0% | | 1.00 | 1.34 | 4.67 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5852.49 ± 0.2% | not timed | not timed | 6204.28 ± 0.3% | 34.15 ± 2.5% | not timed | not timed | 5873.57 ± 0.1% | | 1.00 | 0.94 | 171.38 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21200.05 ± 0.1% | not timed | not timed | 19302.13 ± 0.1% | 25.03 ± 2.0% | not timed | not timed | 21156.66 ± 0.1% | | 1.00 | 1.10 | 847.12 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21554.50 ± 2.7% | not timed | not timed | 19719.92 ± 1.8% | 24.79 ± 4.1% | not timed | not timed | 21513.73 ± 1.2% | | 1.00 | 1.09 | 869.32 |
| imported/sherlock/name-sherlock | 776 | 19066.97 ± 2.0% | not timed | not timed | 18289.96 ± 0.6% | 9988.80 ± 25.7% | not timed | not timed | 19043.54 ± 2.0% | | 1.00 | 1.04 | 1.91 |
| imported/sherlock/name-holmes | 2766 | 14190.70 ± 5.1% | not timed | not timed | 15481.81 ± 0.3% | 3211.56 ± 29.8% | not timed | not timed | 14455.78 ± 5.1% | | 0.98 | 0.92 | 4.42 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19127.12 ± 1.4% | not timed | not timed | 18430.75 ± 0.1% | 7993.39 ± 14.5% | not timed | not timed | 19141.61 ± 0.2% | | 1.00 | 1.04 | 2.39 |
| imported/sherlock/name-sherlock-casei | 816 | 15066.29 ± 0.4% | not timed | not timed | 4015.61 ± 0.1% | 32.42 ± 0.4% | not timed | not timed | 15084.34 ± 0.5% | | 1.00 | 3.75 | 464.68 |
| imported/sherlock/name-holmes-casei | 2802 | 9237.19 ± 5.3% | not timed | not timed | 3317.94 ± 0.1% | 37.40 ± 1.6% | not timed | not timed | 9262.91 ± 1.4% | | 1.00 | 2.78 | 246.96 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12109.49 ± 0.7% | not timed | not timed | 3950.93 ± 0.2% | 32.46 ± 0.2% | not timed | not timed | 12103.15 ± 0.8% | | 1.00 | 3.06 | 373.08 |
| imported/sherlock/name-whitespace | 1461 | 15009.85 ± 0.5% | not timed | not timed | 14371.86 ± 0.7% | 7336.02 ± 25.5% | not timed | not timed | 15060.08 ± 1.7% | | 1.00 | 1.04 | 2.05 |
| imported/sherlock/name-alt1 | 1142 | 11584.48 ± 2.6% | not timed | not timed | 16407.51 ± 0.6% | 4091.47 ± 40.0% | not timed | not timed | 11573.94 ± 0.5% | | 1.00 | 0.71 | 2.83 |
| imported/sherlock/name-alt2 | 3542 | 8848.70 ± 0.4% | not timed | not timed | 3826.87 ± 0.1% | 31.32 ± 0.2% | not timed | not timed | 8856.40 ± 0.4% | | 1.00 | 2.31 | 282.54 |
| imported/sherlock/name-alt3 | 4507 | 5543.94 ± 0.5% | not timed | not timed | 3634.48 ± 0.0% | 9.95 ± 1.5% | not timed | not timed | 5564.75 ± 0.3% | | 1.00 | 1.53 | 557.33 |
| imported/sherlock/name-alt3-casei | 4593 | 1522.11 ± 2.0% | not timed | not timed | 285.11 ± 0.2% | 6.45 ± 0.2% | not timed | not timed | 1524.32 ± 0.5% | | 1.00 | 5.34 | 236.03 |
| imported/sherlock/name-alt4 | 3686 | 6396.93 ± 0.3% | not timed | not timed | 3796.90 ± 0.3% | 31.38 ± 37.3% | not timed | not timed | 6406.03 ± 1.4% | | 1.00 | 1.68 | 203.86 |
| imported/sherlock/name-alt4-casei | 4254 | 2797.13 ± 2.4% | not timed | not timed | 2583.34 ± 0.1% | 19.79 ± 0.1% | not timed | not timed | 2799.62 ± 1.1% | | 1.00 | 1.08 | 141.35 |
| imported/sherlock/name-alt5 | 4028 | 6345.73 ± 0.3% | not timed | not timed | 3747.39 ± 0.1% | 21.88 ± 0.1% | not timed | not timed | 6356.30 ± 0.3% | | 1.00 | 1.69 | 289.98 |
| imported/sherlock/name-alt5-casei | 4104 | 3493.76 ± 2.3% | not timed | not timed | 2234.41 ± 0.2% | 14.31 ± 0.4% | not timed | not timed | 3493.33 ± 0.6% | | 1.00 | 1.56 | 244.19 |
| imported/sherlock/no-match-uncommon | 0 | 21116.96 ± 0.8% | not timed | not timed | 19356.13 ± 0.7% | 34345.94 ± 0.3% | not timed | not timed | 21020.18 ± 1.1% | | 1.00 | 1.09 | 0.61 |
| imported/sherlock/no-match-common | 0 | 18942.17 ± 0.8% | not timed | not timed | 19230.83 ± 1.3% | 1239.50 ± 0.6% | not timed | not timed | 19014.76 ± 0.7% | | 1.00 | 0.98 | 15.28 |
| imported/sherlock/no-match-really-common | 0 | 15012.85 ± 0.8% | not timed | not timed | 18532.10 ± 0.5% | 1233.32 ± 0.1% | not timed | not timed | 15029.37 ± 0.6% | | 1.00 | 0.81 | 12.17 |
| imported/sherlock/the-lower | 21654 | 2206.41 ± 1.0% | not timed | not timed | 2331.74 ± 0.5% | 241.02 ± 18.6% | not timed | not timed | 2225.03 ± 0.8% | | 0.99 | 0.95 | 9.15 |
| imported/sherlock/the-upper | 2223 | 11899.37 ± 2.1% | not timed | not timed | 13484.20 ± 1.4% | 2641.05 ± 17.4% | not timed | not timed | 12051.10 ± 1.9% | | 0.99 | 0.88 | 4.51 |
| imported/sherlock/the-casei | 23961 | 1927.79 ± 0.4% | not timed | not timed | 1324.69 ± 0.6% | 34.72 ± 29.9% | not timed | not timed | 1934.46 ± 0.9% | | 1.00 | 1.46 | 55.52 |
| imported/sherlock/everything-greedy | 581881 | 278.88 ± 1.0% | not timed | not timed | 165.00 ± 0.2% | 29.06 ± 17.6% | not timed | not timed | 280.25 ± 0.2% | | 1.00 | 1.69 | 9.60 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.05 ± 0.2% | not timed | not timed | 214.94 ± 0.5% | 33.07 ± 0.1% | not timed | not timed | 490.95 ± 0.1% | | 1.00 | 2.29 | 14.88 |
| imported/sherlock/letters | 447175 | 60.18 ± 0.5% | not timed | not timed | 33.09 ± 0.1% | 6.68 ± 25.4% | not timed | not timed | 60.08 ± 7.9% | | 1.00 | 1.82 | 9.01 |
| imported/sherlock/letters-upper | 14180 | 441.85 ± 1.1% | not timed | not timed | 371.18 ± 0.1% | 29.75 ± 21.7% | not timed | not timed | 445.03 ± 0.3% | | 0.99 | 1.19 | 14.85 |
| imported/sherlock/letters-lower | 432995 | 61.36 ± 1.0% | not timed | not timed | 34.04 ± 0.1% | 5.37 ± 34.8% | not timed | not timed | 61.39 ± 1.1% | | 1.00 | 1.80 | 11.43 |
| imported/sherlock/words | 447639 | 112.70 ± 0.6% | not timed | not timed | 82.94 ± 0.3% | 15.93 ± 16.8% | not timed | not timed | 112.42 ± 0.4% | | 1.00 | 1.36 | 7.07 |
| imported/sherlock/before-holmes | 4073 | 10303.30 ± 0.5% | not timed | not timed | 8466.70 ± 0.3% | 23.86 ± 0.6% | not timed | not timed | 10305.01 ± 0.5% | | 1.00 | 1.22 | 431.77 |
| imported/sherlock/before-after-holmes | 2593 | 9558.65 ± 0.8% | not timed | not timed | 9531.86 ± 0.9% | 23.89 ± 1.7% | not timed | not timed | 9627.26 ± 0.5% | | 0.99 | 1.00 | 400.16 |
| imported/sherlock/holmes-cochar-watson | 150 | 5224.52 ± 0.2% | not timed | not timed | 3432.83 ± 0.0% | 31.02 ± 0.2% | not timed | not timed | 5242.88 ± 0.4% | | 1.00 | 1.52 | 168.41 |
| imported/sherlock/holmes-coword-watson | 14309 | 1270.15 ± 1.8% | not timed | not timed | 1125.03 ± 0.2% | 6.79 ± 0.2% | not timed | not timed | 1271.48 ± 2.5% | | 1.00 | 1.13 | 187.18 |
| imported/sherlock/quotes | 14437 | 1460.03 ± 0.2% | not timed | not timed | 1761.42 ± 1.4% | 35.14 ± 0.4% | not timed | not timed | 1447.25 ± 0.3% | | 1.01 | 0.83 | 41.54 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 16874.26 ± 0.4% | not timed | not timed | 15924.55 ± 0.3% | 36.78 ± 0.2% | not timed | not timed | 16943.23 ± 0.2% | | 1.00 | 1.06 | 458.84 |
| imported/sherlock/word-ending-n | 35297 | 472.58 ± 0.2% | not timed | not timed | 407.14 ± 0.1% | 23.60 ± 15.0% | not timed | not timed | 473.65 ± 0.9% | | 1.00 | 1.16 | 20.03 |
| imported/sherlock/repeated-class-negation | 2130 | 12303.01 ± 0.4% | not timed | not timed | 10707.11 ± 0.6% | 11.59 ± 0.2% | not timed | not timed | 12355.81 ± 0.2% | | 1.00 | 1.15 | 1061.21 |
| imported/sherlock/ing-suffix | 20547 | 559.35 ± 0.9% | not timed | not timed | 516.59 ± 0.4% | 28.81 ± 29.1% | not timed | not timed | 559.89 ± 0.4% | | 1.00 | 1.08 | 19.41 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1659.49 ± 0.4% | not timed | not timed | 2094.94 ± 0.2% | 19.99 ± 0.2% | not timed | not timed | 1665.12 ± 0.4% | | 1.00 | 0.79 | 83.02 |
| opt/accelerate/whole-line | 239963 | 457.99 ± 0.1% | not timed | not timed | 374.99 ± 1.1% | 92.22 ± 16.2% | not timed | not timed | 457.57 ± 0.3% | | 1.00 | 1.22 | 4.97 |
| opt/accelerate/non-dna | 16745 | 427.41 ± 0.7% | not timed | not timed | 395.63 ± 0.1% | 29.49 ± 21.5% | not timed | not timed | 429.86 ± 0.5% | | 0.99 | 1.08 | 14.49 |
| opt/backtrack/words-english | 40536 | 130.71 ± 1.4% | not timed | not timed | 94.78 ± 0.1% | 19.89 ± 7.3% | not timed | not timed | 130.79 ± 2.1% | | 1.00 | 1.38 | 6.57 |
| opt/fixed-length/too-small-ascii | 0 | 1340.30 ± 0.9% | not timed | not timed | 702.87 ± 0.4% | 79.82 ± 0.6% | not timed | not timed | 1348.29 ± 0.7% | | 0.99 | 1.91 | 16.79 |
| opt/fixed-length/too-big-ascii | 0 | 10326.17 ± 0.9% | not timed | not timed | 5738.09 ± 1.0% | 126.00 ± 0.4% | not timed | not timed | 10412.80 ± 1.2% | | 0.99 | 1.80 | 81.95 |
| opt/fixed-length/go33484-1 | 0 | 2006211.67 ± 0.9% | not timed | not timed | 1106803.94 ± 1.1% | 61475.25 ± 0.2% | not timed | not timed | 2003111.22 ± 0.9% | | 1.00 | 1.81 | 32.63 |
| opt/fixed-length/go33484-2 | 0 | 2001791.27 ± 0.9% | not timed | not timed | 1098893.89 ± 0.9% | 32508.05 ± 1.9% | not timed | not timed | 1982036.02 ± 1.3% | | 1.01 | 1.82 | 61.58 |
| opt/fixed-length/go33484-3 | 0 | 199777.66 ± 1.0% | not timed | not timed | 110779.50 ± 0.9% | 764.82 ± 0.1% | not timed | not timed | 198142.48 ± 1.2% | | 1.01 | 1.80 | 261.21 |
| opt/literal-alt/one-pattern | 1 | 562.16 ± 1.4% | not timed | not timed | 540.10 ± 0.4% | 0.40 ± 0.2% | not timed | not timed | 558.62 ± 2.2% | | 1.01 | 1.04 | 1405.97 |
| opt/onepass/fn-predicate | 916 | 374.60 ± 1.0% | not timed | not timed | 333.07 ± 0.1% | 202.81 ± 14.5% | not timed | not timed | 375.13 ± 0.4% | | 1.00 | 1.12 | 1.85 |
| opt/onepass/first-three-words-english | 35128 | 181.39 ± 8.0% | not timed | not timed | 203.67 ± 0.1% | 80.22 ± 12.3% | not timed | not timed | 184.12 ± 1.1% | | 0.99 | 0.89 | 2.26 |
| opt/prefilter/literal-english | 1 | 19616.93 ± 0.2% | not timed | not timed | 19933.94 ± 0.1% | 17475.77 ± 0.6% | not timed | not timed | 19621.41 ± 0.1% | | 1.00 | 0.98 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13535.32 ± 0.4% | not timed | not timed | 4320.09 ± 0.1% | 32.48 ± 0.8% | not timed | not timed | 13563.94 ± 0.2% | | 1.00 | 3.13 | 416.73 |
| opt/prefilter/literal-russian | 1 | 21104.39 ± 0.5% | not timed | not timed | 19875.93 ± 0.3% | 3321.52 ± 0.2% | not timed | not timed | 21144.48 ± 0.3% | | 1.00 | 1.06 | 6.35 |
| opt/prefilter/literal-casei-russian | 1 | 8573.78 ± 0.3% | not timed | not timed | 3883.16 ± 0.1% | 31.70 ± 0.2% | not timed | not timed | 8590.74 ± 0.2% | | 1.00 | 2.21 | 270.44 |
| opt/prefilter/rust-functions | 948 | 6812.03 ± 0.6% | not timed | not timed | 8887.78 ± 0.4% | 1868.38 ± 0.7% | not timed | not timed | 6812.11 ± 0.4% | | 1.00 | 0.77 | 3.65 |
| opt/reverse-anchored/word-end | 1 | 29379020.03 ± 0.1% | not timed | not timed | 21428520.53 ± 0.4% | 50.24 ± 0.4% | not timed | not timed | 29320949.64 ± 0.1% | | 1.00 | 1.37 | 584737.03 |
| opt/reverse-inner/holmes | 2593 | 9526.96 ± 0.6% | not timed | not timed | 9461.96 ± 0.5% | 23.66 ± 2.0% | not timed | not timed | 9607.41 ± 0.5% | | 0.99 | 1.01 | 402.68 |
| opt/reverse-inner/email | 47 | 36106.35 ± 1.8% | not timed | not timed | 45019.19 ± 0.5% | 32.34 ± 0.7% | not timed | not timed | 36105.47 ± 1.9% | | 1.00 | 0.80 | 1116.38 |
| opt/reverse-inner/factored-prefix | 3542 | 595.43 ± 0.4% | not timed | not timed | 596.46 ± 0.1% | 12.54 ± 0.1% | not timed | not timed | 591.44 ± 1.2% | | 1.01 | 1.00 | 47.47 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20373.47 ± 0.1% | not timed | not timed | 612.80 ± 0.2% | 74.98 ± 0.4% | not timed | not timed | 20604.95 ± 0.2% | | 0.99 | 33.25 | 271.72 |
| opt/reverse-inner/no-quadratic-forward | 0 | 596.44 ± 5.8% | not timed | not timed | 287.77 ± 0.1% | 24.82 ± 0.1% | not timed | not timed | 669.53 ± 4.5% | | 0.89 | 2.07 | 24.03 |
| opt/reverse-suffix/holmes | 4073 | 10278.19 ± 0.2% | not timed | not timed | 8435.54 ± 0.2% | 23.92 ± 1.4% | not timed | not timed | 10283.58 ± 0.3% | | 1.00 | 1.22 | 429.73 |
| opt/reverse-suffix/no-quadratic | 0 | 20506.20 ± 0.1% | not timed | not timed | 616.46 ± 0.5% | 74.83 ± 0.1% | not timed | not timed | 20600.93 ± 0.1% | | 1.00 | 33.26 | 274.05 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.25 ± 11.0% | not timed | not timed | 131.00 ± 0.1% | 13.23 ± 16.1% | not timed | not timed | 158.62 ± 3.5% | | 1.00 | 1.22 | 12.03 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 156.84 ± 3.2% | not timed | not timed | 132.49 ± 0.2% | 13.45 ± 14.6% | not timed | not timed | 161.12 ± 0.2% | | 0.97 | 1.18 | 11.66 |
| reported/i1095-word-repetition/unicode-search | 512 | 204.67 ± 23.1% | not timed | not timed | 0.55 ± 0.3% | 112.62 ± 0.5% | not timed | not timed | 203.86 ± 23.3% | | 1.00 | 372.01 | 1.82 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.35 ± 11.9% | not timed | not timed | 294.96 ± 0.2% | 103.32 ± 1.0% | not timed | not timed | 321.34 ± 0.4% | | 1.00 | 1.09 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10223.47 ± 0.3% | not timed | not timed | 4472.10 ± 0.4% | 11.48 ± 0.1% | not timed | not timed | 10222.30 ± 1.1% | | 1.00 | 2.29 | 890.76 |
| reported/i13-subset-regex/original-unicode | 4094 | 10179.84 ± 1.1% | not timed | not timed | 252.72 ± 3.0% | 11.49 ± 0.2% | not timed | not timed | 10239.99 ± 1.2% | | 0.99 | 40.28 | 885.59 |
| reported/i13-subset-regex/big-ascii | 1955 | 9674.05 ± 2.1% | not timed | not timed | 68.41 ± 3.6% | 9.83 ± 0.2% | not timed | not timed | 9724.38 ± 2.7% | | 0.99 | 141.41 | 984.32 |
| reported/i13-subset-regex/big-unicode | 1955 | 9660.15 ± 11.6% | not timed | not timed | 12.23 ± 54.9% | 9.84 ± 0.1% | not timed | not timed | 9722.45 ± 18.7% | | 0.99 | 789.74 | 981.68 |
| reported/i13-subset-regex/huge-ascii | 55 | 9259.63 ± 2.2% | not timed | not timed | 11.08 ± 0.1% | 8.70 ± 0.1% | not timed | not timed | 9254.58 ± 2.8% | | 1.00 | 835.40 | 1064.07 |
| reported/i13-subset-regex/huge-unicode | 55 | 9189.99 ± 2.4% | not timed | not timed | 10.98 ± 0.4% | 8.74 ± 0.4% | not timed | not timed | 9272.49 ± 2.4% | | 0.99 | 836.88 | 1051.01 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.89 ± 0.1% | not timed | not timed | 11.03 ± 0.0% | 8.74 ± 1.2% | not timed | not timed | 5.86 ± 0.1% | | 1.01 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.89 ± 0.1% | not timed | not timed | 10.98 ± 0.3% | 8.74 ± 0.2% | not timed | not timed | 5.85 ± 0.0% | | 1.01 | 0.54 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 480.39 ± 0.7% | not timed | not timed | 104.62 ± 0.1% | 6.55 ± 0.1% | not timed | not timed | 480.71 ± 0.3% | | 1.00 | 4.59 | 73.33 |
| reported/i787-keywords/opt-ascii | 5674 | 481.49 ± 0.1% | not timed | not timed | 273.02 ± 0.3% | 10.35 ± 0.1% | not timed | not timed | 481.53 ± 0.2% | | 1.00 | 1.76 | 46.51 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.1% | not timed | not timed | 4.99 ± 0.3% | 0.05 ± 0.5% | not timed | not timed | 7.11 ± 0.1% | | 1.01 | 1.44 | 145.57 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.76 ± 0.1% | 0.01 ± 0.3% | not timed | not timed | 3.42 ± 0.2% | | 1.01 | 1.25 | 270.38 |
| slow/quadratic-haystack-1x | 100 | 22.59 ± 6.6% | not timed | not timed | 10.06 ± 0.2% | 1.02 ± 13.4% | not timed | not timed | 22.56 ± 1.6% | | 1.00 | 2.25 | 22.18 |
| slow/quadratic-haystack-2x | 200 | 20.14 ± 1.1% | not timed | not timed | 5.55 ± 0.1% | 0.55 ± 11.7% | not timed | not timed | 20.13 ± 0.7% | | 1.00 | 3.63 | 36.94 |
| unicode/codepoints/any-one | 1112064 | 292.87 ± 0.3% | not timed | not timed | 173.02 ± 0.1% | 18.54 ± 2.7% | not timed | not timed | 292.87 ± 0.6% | | 1.00 | 1.69 | 15.80 |
| unicode/codepoints/any-all | 4382592 | 291.71 ± 0.4% | not timed | not timed | 245.98 ± 0.3% | 117.47 ± 0.1% | not timed | not timed | 291.43 ± 0.7% | | 1.00 | 1.19 | 2.48 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.63 ± 2.3% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.67 ± 0.3% | not timed | not timed | 615.50 ± 0.2% | 135.35 ± 0.3% | not timed | not timed | 602.89 ± 0.4% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 44.72 ± 0.2% | not timed | not timed | 38.92 ± 0.2% | 3.95 ± 1.2% | not timed | not timed | 44.82 ± 0.1% | | 1.00 | 1.15 | 11.31 |
| unicode/overlapping-words/english | 6156 | 16.35 ± 0.2% | not timed | not timed | 4.45 ± 0.2% | 2.34 ± 0.2% | not timed | not timed | 14.78 ± 0.2% | | 1.11 | 3.67 | 6.99 |
| unicode/overlapping-words/russian | 5710 | 8.05 ± 8.9% | not timed | not timed | 4.12 ± 0.2% | 6.37 ± 9.1% | not timed | not timed | 6.64 ± 0.2% | | 1.21 | 1.95 | 1.26 |
| unicode/word/boundary-any-english | 450561 | 125.14 ± 3.2% | not timed | not timed | 82.78 ± 0.6% | 11.61 ± 17.3% | not timed | not timed | 125.45 ± 0.3% | | 1.00 | 1.51 | 10.78 |
| unicode/word/boundary-long-english | 3466 | 608.52 ± 0.7% | not timed | not timed | 607.51 ± 0.1% | 32.60 ± 0.4% | not timed | not timed | 607.76 ± 0.5% | | 1.00 | 1.00 | 18.67 |
| unicode/word/around-holmes-english | 27 | 17985.82 ± 0.4% | not timed | not timed | 19528.38 ± 0.8% | 22.22 ± 0.4% | not timed | not timed | 18055.14 ± 0.4% | | 1.00 | 0.92 | 809.35 |
| wild/bibleref/long | 874 | 568.89 ± 0.3% | not timed | not timed | 582.99 ± 0.2% | 6.58 ± 0.4% | not timed | not timed | 567.34 ± 0.1% | | 1.00 | 0.98 | 86.52 |
| wild/bibleref/short | 30 | 28.93 ± 5.9% | not timed | not timed | 30.91 ± 0.2% | 14.08 ± 9.7% | not timed | not timed | 28.86 ± 0.9% | | 1.00 | 0.94 | 2.06 |
| wild/bibleref/line | 874 | 396.64 ± 0.1% | not timed | not timed | 212.52 ± 0.2% | 9.25 ± 0.3% | not timed | not timed | 395.54 ± 0.1% | | 1.00 | 1.87 | 42.87 |
| wild/caddy/caddy | 6 | 413.05 ± 2.0% | not timed | not timed | 249.96 ± 0.0% | 68.19 ± 13.6% | not timed | not timed | 414.05 ± 0.1% | | 1.00 | 1.65 | 6.06 |
| wild/dot-star-capture/rust-src-tools | 6 | 1058.88 ± 0.4% | not timed | not timed | 344.63 ± 0.5% | 13.49 ± 0.4% | not timed | not timed | 1057.50 ± 0.8% | | 1.00 | 3.07 | 78.48 |
| wild/ruff/noqa | 84 | 444.10 ± 0.1% | not timed | not timed | 460.02 ± 0.1% | 19.65 ± 2.0% | not timed | not timed | 444.33 ± 2.4% | | 1.00 | 0.97 | 22.60 |
| wild/ruff/unnecessary-coding-comment | 16 | 978.17 ± 0.4% | not timed | not timed | 656.53 ± 0.4% | 136.51 ± 11.2% | not timed | not timed | 979.05 ± 0.4% | | 1.00 | 1.49 | 7.17 |
| wild/ruff/string-quote-prefix | 2972 | 1399.80 ± 0.8% | not timed | not timed | 408.41 ± 0.1% | 314.96 ± 25.3% | not timed | not timed | 1412.16 ± 0.6% | | 0.99 | 3.43 | 4.44 |
| wild/ruff/space-around-operator | 1224378 | 222.37 ± 1.8% | not timed | not timed | 186.49 ± 0.0% | 18.42 ± 1.8% | not timed | not timed | 222.50 ± 1.9% | | 1.00 | 1.19 | 12.07 |
| wild/ruff/shebang | 282 | 1019.89 ± 0.5% | not timed | not timed | 330.28 ± 0.2% | 112.06 ± 11.7% | not timed | not timed | 1021.23 ± 0.4% | | 1.00 | 3.09 | 9.10 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13531.49 ± 0.3% | not timed | not timed | 13828.26 ± 0.8% | 6924.51 ± 0.6% | not timed | not timed | 13516.01 ± 0.1% | | 1.00 | 0.98 | 1.95 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12874.36 ± 0.2% | not timed | not timed | 13452.93 ± 0.7% | 6415.31 ± 0.3% | not timed | not timed | 12875.19 ± 0.3% | | 1.00 | 0.96 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12571.63 ± 0.5% | not timed | not timed | 13662.83 ± 0.8% | 6619.08 ± 1.2% | not timed | not timed | 12601.55 ± 0.3% | | 1.00 | 0.92 | 1.90 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9754.71 ± 0.2% | not timed | not timed | 13411.00 ± 0.5% | 6717.98 ± 0.5% | not timed | not timed | 9758.83 ± 0.3% | | 1.00 | 0.73 | 1.45 |
| wild/url/search | 234965 | 461.45 ± 1.1% | not timed | not timed | 65.04 ± 1.5% | 2.20 ± 0.7% | not timed | not timed | 460.25 ± 1.4% | | 1.00 | 7.10 | 209.71 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 5.4% | not timed | not timed | 0.01 ± 1.9% | 0.01 ± 10.0% | not timed | not timed | 0.03 ± 3.0% | | 1.00 | 3.08 | 4.15 |
| dictionary/compile/english-15 | 1 | 0.35 ± 2.0% | not timed | not timed | 0.07 ± 1.9% | 0.10 ± 8.3% | not timed | not timed | 0.35 ± 21.4% | | 1.00 | 5.07 | 3.39 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 1.2% | not timed | not timed | 0.02 ± 1.3% | 34.63 ± 4.9% | not timed | not timed | 0.22 ± 2.9% | | 1.03 | 12.30 | 0.0066 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.22 ± 2.6% | not timed | not timed | 11.61 ± 0.3% | 50.90 ± 22.5% | not timed | not timed | 46.33 ± 2.4% | | 1.00 | 3.98 | 0.91 |
| reported/i787-keywords/compile | 1 | 36.03 ± 5.1% | not timed | not timed | 2.13 ± 0.8% | 16.93 ± 37.3% | not timed | not timed | 36.02 ± 5.8% | | 1.00 | 16.88 | 2.13 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 344.47 ± 0.9% | not timed | not timed | 112.82 ± 0.2% | 549.98 ± 5.7% | not timed | not timed | 347.30 ± 1.4% | | 0.99 | 3.05 | 0.63 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.86 ± 1.9% | not timed | not timed | 4.11 ± 2.5% | 43.38 ± 15.7% | not timed | not timed | 46.23 ± 22.1% | | 0.99 | 11.17 | 1.06 |
| unicode/compile/one-letter | 53 | 6.56 ± 10.7% | not timed | not timed | 4.56 ± 0.3% | 65.45 ± 4.9% | not timed | not timed | 6.62 ± 13.7% | | 0.99 | 1.44 | 0.10 |
| unicode/compile/fifty-letters | 1 | 0.99 ± 16.3% | not timed | not timed | 0.10 ± 0.3% | 65.58 ± 5.6% | not timed | not timed | 1.03 ± 11.7% | | 0.96 | 9.95 | 0.0151 |
| unicode/compile/fifty-letters-ascii | 1 | 216.22 ± 3.3% | not timed | not timed | 52.74 ± 0.1% | 188.71 ± 13.8% | not timed | not timed | 218.87 ± 6.8% | | 0.99 | 4.10 | 1.15 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 340.74 ± 20.9% | not timed | not timed | 46.90 ± 0.4% | 672.69 ± 9.5% | not timed | not timed | 343.36 ± 2.6% | | 0.99 | 7.27 | 0.51 |
| unicode/compile/match-every-line-ascii | 4 | 585.16 ± 6.6% | not timed | not timed | 147.16 ± 0.4% | 674.54 ± 31.2% | not timed | not timed | 583.46 ± 3.1% | | 1.00 | 3.98 | 0.87 |
| unicode/compile/negated-class-matches-codepoint | 1 | 292.28 ± 6.4% | not timed | not timed | 50.62 ± 0.6% | 1084.03 ± 24.8% | not timed | not timed | 294.53 ± 5.1% | | 0.99 | 5.77 | 0.27 |
| wild/bibleref/compile | 3 | 5.66 ± 20.4% | not timed | not timed | 1.91 ± 0.5% | 32.27 ± 10.7% | not timed | not timed | 5.85 ± 21.4% | | 0.97 | 2.96 | 0.18 |
| wild/url/compile | 1 | 0.55 ± 15.7% | not timed | not timed | 0.14 ± 0.5% | 0.45 ± 32.5% | not timed | not timed | 0.56 ± 13.3% | | 0.99 | 3.82 | 1.22 |

