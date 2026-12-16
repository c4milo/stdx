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
| literal: a word | 217 | 18734.99 ± 8.3% | 10638.43 ± 0.8% | 29.17 ± 0.5% | 17482.19 ± 2.8% | 8936.48 ± 8.1% | 17.36 ± 0.3% | 85.96 ± 0.2% | 18401.12 ± 4.1% | 1.76 | 1.02 | 1.07 | 2.10 |
| literal: a word that is not there | 0 | 20824.86 ± 7.1% | 9706.68 ± 0.9% | 29.27 ± 0.6% | 18645.23 ± 3.6% | 26193.16 ± 3.0% | 16.95 ± 0.2% | 82.04 ± 1.1% | 20207.83 ± 4.2% | 2.15 | 1.03 | 1.12 | 0.80 |
| literal: one of four words | 661 | 6415.59 ± 0.6% | 1775.79 ± 0.2% | 15.66 ± 1.5% | 3942.08 ± 0.5% | 21.83 ± 0.1% | 5.23 ± 0.2% | 6.76 ± 0.1% | 6433.80 ± 0.2% | 3.61 | 1.00 | 1.63 | 293.89 |
| literal: a word in any case | 217 | 14042.92 ± 1.4% | 1905.06 ± 0.2% | 21.91 ± 0.2% | 3966.45 ± 0.3% | 38.21 ± 3.4% | refused | differs | 14027.38 ± 0.7% | 7.37 | 1.00 | 3.54 | 367.52 |
| literal: an href attribute | 33 | 15316.38 ± 2.3% | 610.57 ± 0.6% | 27.22 ± 0.3% | 16203.32 ± 3.4% | 2252.09 ± 0.3% | 13.25 ± 0.1% | 75.34 ± 0.2% | 15422.23 ± 2.2% | 25.09 | 0.99 | 0.95 | 6.80 |
| literal: a word, second text | 123 | 18726.29 ± 5.2% | 4507.56 ± 0.3% | 28.89 ± 0.4% | 17174.66 ± 2.1% | 7663.33 ± 5.1% | 19.61 ± 0.5% | 69.22 ± 0.1% | 18300.44 ± 1.5% | 4.15 | 1.02 | 1.09 | 2.44 |
| class: two capitalized words | 1331 | 1151.56 ± 0.4% | 602.12 ± 0.5% | 27.23 ± 0.3% | 585.37 ± 0.0% | 40.69 ± 7.0% | 14.74 ± 0.2% | 68.35 ± 0.4% | 1153.04 ± 0.3% | 1.91 | 1.00 | 1.97 | 28.30 |
| class: a word that ends in ing | 3399 | 575.42 ± 0.2% | 572.82 ± 0.5% | 18.70 ± 0.2% | 548.12 ± 0.1% | 29.67 ± 1.3% | 8.18 ± 0.3% | 18.20 ± 0.4% | 575.01 ± 0.3% | 1.00 | 1.00 | 1.05 | 19.40 |
| class: a word in capitals | 2332 | 1534.50 ± 0.3% | 605.38 ± 0.5% | 28.76 ± 0.3% | 572.63 ± 0.1% | 43.57 ± 7.1% | 17.18 ± 0.2% | 82.88 ± 0.3% | 1533.47 ± 0.1% | 2.53 | 1.00 | 2.68 | 35.22 |
| class: a number | 8288 | 2588.15 ± 0.4% | 844.96 ± 0.2% | 28.38 ± 1.4% | 1728.74 ± 0.6% | 43.14 ± 6.4% | 0.54 ± 1.1% | 56.57 ± 0.2% | 2592.37 ± 0.2% | 3.06 | 1.00 | 1.50 | 59.99 |
| class: two capitalized words, second text | 5359 | 522.43 ± 0.4% | 527.27 ± 0.3% | 24.62 ± 0.2% | 486.01 ± 0.2% | 33.42 ± 13.7% | 16.68 ± 0.4% | 63.74 ± 0.3% | 520.80 ± 0.5% | 0.99 | 1.00 | 1.07 | 15.63 |
| other: a word between two words | 6104 | 787.70 ± 0.3% | 599.91 ± 0.2% | 24.61 ± 0.4% | 739.72 ± 0.3% | 102.68 ± 13.2% | 11.28 ± 0.2% | 69.35 ± 0.2% | 788.71 ± 0.3% | 1.31 | 1.00 | 1.06 | 7.67 |
| other: a number before a unit, second text | 1481 | 6092.18 ± 0.8% | 1130.54 ± 0.3% | 27.50 ± 0.4% | 5597.20 ± 0.9% | 40.86 ± 15.4% | 17.80 ± 0.1% | 66.99 ± 0.4% | 6109.23 ± 0.4% | 5.39 | 1.00 | 1.09 | 149.08 |
| other: a heading's start tag | 110 | 13708.15 ± 0.6% | 743.23 ± 0.3% | 28.37 ± 0.2% | 1709.65 ± 0.1% | 1567.47 ± 5.5% | 16.10 ± 0.3% | 88.25 ± 0.3% | 13694.33 ± 1.9% | 18.44 | 1.00 | 8.02 | 8.75 |
| other: a whole word | 217 | 15633.41 ± 1.3% | 598.05 ± 1.3% | 29.48 ± 2.5% | 14062.31 ± 2.0% | 49.35 ± 0.2% | 13.45 ± 0.2% | 55.84 ± 0.3% | 15613.09 ± 2.0% | 26.14 | 1.00 | 1.11 | 316.76 |
| other: a line's first word, second text | 3716 | 2595.46 ± 0.5% | 591.52 ± 0.6% | 31.40 ± 0.3% | 1707.59 ± 0.7% | 62.36 ± 5.9% | refused | refused | 2599.56 ± 0.6% | 4.39 | 1.00 | 1.52 | 41.62 |
| other: fourteen octets before an x | 87 | 19845.29 ± 5.9% | 240.80 ± 0.3% | 7.56 ± 0.1% | 3712.31 ± 1.1% | 10.64 ± 0.3% | differs | 17.68 ± 0.3% | 19756.09 ± 8.0% | 82.41 | 1.00 | 5.35 | 1865.16 |
| other: a Greek word | 21815 | 529.11 ± 0.4% | 421.51 ± 0.3% | 38.91 ± 0.2% | 289.81 ± 0.2% | 45.60 ± 8.7% | differs | refused | 529.48 ± 0.5% | 1.26 | 1.00 | 1.83 | 11.60 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.63 ± 0.4% | 29.65 ± 0.2% | 1.01 ± 0.3% | 19.77 ± 0.5% | 2.78 ± 1.1% | differs | 3.99 ± 0.4% | 29.61 ± 0.3% | 1.00 | 1.00 | 1.50 | 10.66 |
| a UUID | 32895 | 24.86 ± 0.0% | 24.67 ± 0.1% | 0.83 ± 0.2% | 15.16 ± 0.5% | 3.08 ± 0.5% | 0.71 ± 0.3% | 3.61 ± 0.3% | 24.68 ± 0.2% | 1.01 | 1.01 | 1.64 | 8.08 |
| an IPv4 address | 33176 | 39.24 ± 0.3% | 39.20 ± 0.3% | 2.30 ± 0.3% | 29.10 ± 0.5% | 6.68 ± 0.3% | differs | 4.14 ± 0.1% | 39.22 ± 0.4% | 1.00 | 1.00 | 1.35 | 5.88 |
| a date and time | 32954 | 34.14 ± 0.2% | 34.35 ± 0.2% | 1.61 ± 0.2% | 21.11 ± 0.6% | 7.05 ± 0.4% | 1.20 ± 0.3% | 7.09 ± 0.2% | 34.22 ± 0.2% | 0.99 | 1.00 | 1.62 | 4.84 |
| a field path | 32606 | 33.08 ± 0.1% | 33.06 ± 0.1% | 1.14 ± 0.1% | 23.03 ± 0.4% | 3.51 ± 1.2% | differs | 2.90 ± 0.4% | 33.06 ± 0.2% | 1.00 | 1.00 | 1.44 | 9.42 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.14 ± 0.2% | 11.21 ± 0.4% | 11.12 ± 0.7% | 11.41 ± 0.1% | 4.96 ± 2.2% | 0.90 ± 0.5% | none | 11.21 ± 0.5% | 0.99 | 0.99 | 0.98 | 2.25 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 215.98 ± 0.1% | 215.95 ± 0.3% | 258.08 ± 0.4% | 86.51 ± 0.5% | 221.97 ± 0.6% | 478.95 ± 1.0% | 3759.38 ± 0.3% | 216.00 ± 0.2% | 1.00 | 1.00 | 2.50 | 0.97 |
| a UUID | 62 | 148.49 ± 0.3% | 148.48 ± 0.3% | 167.63 ± 0.3% | 46.22 ± 0.9% | 98.68 ± 0.3% | 188.09 ± 1.4% | 4486.37 ± 0.6% | 148.57 ± 0.2% | 1.00 | 1.00 | 3.21 | 1.50 |
| an IPv4 address | 29 | 401.77 ± 0.7% | 402.75 ± 0.4% | 577.91 ± 0.5% | 77.90 ± 1.0% | 130.60 ± 1.4% | 294.92 ± 0.8% | 7657.70 ± 0.4% | 401.88 ± 0.3% | 1.00 | 1.00 | 5.16 | 3.08 |
| a date and time | 56 | 275.98 ± 0.2% | 276.28 ± 0.1% | 349.31 ± 0.2% | 72.97 ± 0.2% | 136.52 ± 1.6% | 332.05 ± 1.7% | 4951.50 ± 0.6% | 276.60 ± 0.3% | 1.00 | 1.00 | 3.78 | 2.02 |
| a field path | 39 | 217.21 ± 0.2% | 217.24 ± 0.4% | 259.92 ± 0.5% | 79.43 ± 1.3% | 205.61 ± 0.7% | 510.95 ± 4.1% | 4847.59 ± 0.4% | 217.18 ± 0.4% | 1.00 | 1.00 | 2.73 | 1.06 |
| literal: a word | 7 | 546.83 ± 1.0% | 583.54 ± 0.3% | 1043.30 ± 0.1% | 512.17 ± 0.1% | 621.72 ± 2.9% | 938.95 ± 0.4% | 30377.33 ± 0.2% | 546.59 ± 0.6% | 0.94 | 1.00 | 1.07 | 0.88 |
| literal: a word that is not there | 8 | 521.45 ± 0.6% | 557.87 ± 0.3% | 969.53 ± 0.1% | 469.13 ± 0.3% | 602.02 ± 2.2% | 885.17 ± 0.9% | 29028.32 ± 0.1% | 520.24 ± 0.3% | 0.93 | 1.00 | 1.11 | 0.87 |
| literal: one of four words | 26 | 221.89 ± 0.2% | 342.15 ± 0.2% | 465.04 ± 0.4% | 49.88 ± 1.0% | 244.71 ± 2.4% | 369.38 ± 0.5% | 15566.79 ± 0.1% | 221.68 ± 0.2% | 0.65 | 1.00 | 4.45 | 0.91 |
| literal: a word in any case | 11 | 420.02 ± 0.3% | 445.63 ± 0.1% | 670.20 ± 0.1% | 15.32 ± 0.2% | 650.96 ± 1.8% | refused | 23618.46 ± 0.4% | 419.85 ± 0.2% | 0.94 | 1.00 | 27.42 | 0.65 |
| literal: an href attribute | 12 | 291.75 ± 0.4% | 299.98 ± 0.2% | 389.80 ± 0.3% | 45.34 ± 0.5% | 498.53 ± 3.1% | 758.01 ± 0.6% | 21629.40 ± 0.1% | 291.48 ± 0.4% | 0.97 | 1.00 | 6.43 | 0.59 |
| literal: a word, second text | 10 | 477.19 ± 0.4% | 517.46 ± 0.3% | 855.13 ± 0.5% | 399.73 ± 0.6% | 538.20 ± 1.4% | 785.00 ± 0.6% | 27033.04 ± 0.1% | 477.45 ± 0.3% | 0.92 | 1.00 | 1.19 | 0.89 |
| class: two capitalized words | 23 | 418.01 ± 1.0% | 444.48 ± 0.2% | 662.90 ± 0.4% | 100.89 ± 0.5% | 500.51 ± 1.1% | 730.90 ± 1.2% | 6356.51 ± 0.1% | 418.04 ± 0.7% | 0.94 | 1.00 | 4.14 | 0.84 |
| class: a word that ends in ing | 9 | 507.77 ± 0.3% | 566.81 ± 0.3% | 1004.93 ± 0.2% | 134.97 ± 2.1% | 762.65 ± 1.3% | 1097.30 ± 0.7% | 15788.43 ± 0.0% | 507.43 ± 0.2% | 0.90 | 1.00 | 3.76 | 0.67 |
| class: a word in capitals | 16 | 479.84 ± 0.4% | 516.83 ± 0.4% | 864.71 ± 0.1% | 137.53 ± 0.5% | 744.81 ± 1.7% | 1018.59 ± 0.5% | 8341.95 ± 0.2% | 479.78 ± 0.3% | 0.93 | 1.00 | 3.49 | 0.64 |
| class: a number | 6 | 602.59 ± 0.6% | 661.14 ± 0.5% | 1318.74 ± 0.3% | 42.29 ± 0.6% | 1392.28 ± 1.2% | 1894.37 ± 1.6% | 22724.45 ± 0.2% | 603.64 ± 0.4% | 0.91 | 1.00 | 14.25 | 0.43 |
| class: two capitalized words, second text | 23 | 417.77 ± 0.1% | 444.14 ± 0.2% | 663.17 ± 0.9% | 103.56 ± 0.2% | 498.15 ± 1.1% | 753.57 ± 0.4% | 6354.40 ± 0.1% | 417.65 ± 0.2% | 0.94 | 1.00 | 4.03 | 0.84 |
| other: a word between two words | 13 | 473.34 ± 0.6% | 488.26 ± 0.6% | 773.17 ± 0.9% | 133.46 ± 0.7% | 501.97 ± 1.4% | 812.80 ± 0.3% | 14668.19 ± 0.1% | 473.44 ± 0.4% | 0.97 | 1.00 | 3.55 | 0.94 |
| other: a number before a unit, second text | 15 | 377.75 ± 0.4% | 414.24 ± 0.3% | 608.37 ± 0.3% | 39.79 ± 0.7% | 638.58 ± 3.2% | 892.16 ± 0.6% | 15234.35 ± 0.1% | 377.29 ± 0.1% | 0.91 | 1.00 | 9.49 | 0.59 |
| other: a heading's start tag | 13 | 307.62 ± 0.4% | 312.72 ± 0.2% | 410.91 ± 0.4% | 44.01 ± 0.3% | 635.90 ± 0.9% | 848.80 ± 0.7% | 18086.17 ± 0.1% | 307.39 ± 0.3% | 0.98 | 1.00 | 6.99 | 0.48 |
| other: a whole word | 11 | 494.83 ± 0.3% | 523.68 ± 0.4% | 860.24 ± 0.2% | 120.42 ± 0.6% | 566.76 ± 2.1% | 811.00 ± 0.5% | 26736.02 ± 0.6% | 494.92 ± 0.3% | 0.94 | 1.00 | 4.11 | 0.87 |
| other: a line's first word, second text | 17 | 483.11 ± 0.4% | 512.46 ± 0.4% | 846.46 ± 0.7% | 129.41 ± 0.3% | 706.89 ± 0.7% | refused | refused | 484.50 ± 0.6% | 0.94 | 1.00 | 3.73 | 0.68 |
| other: fourteen octets before an x | 16 | 100.91 ± 0.4% | 143.10 ± 0.9% | 163.81 ± 0.6% | 14.96 ± 0.3% | 451.15 ± 2.0% | 408.38 ± 1.2% | 12751.07 ± 0.2% | 100.92 ± 0.2% | 0.71 | 1.00 | 6.75 | 0.22 |
| other: a Greek word | 8 | 412.51 ± 2.0% | 562.06 ± 0.6% | 1012.39 ± 0.7% | 59.07 ± 0.7% | 1374.87 ± 0.9% | 1773.14 ± 0.5% | refused | 411.40 ± 0.3% | 0.73 | 1.00 | 6.98 | 0.30 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 16793.42 ± 0.9% | not timed | not timed | 15774.21 ± 1.6% | 2094.99 ± 13.1% | not timed | not timed | 16775.77 ± 1.8% | | 1.00 | 1.06 | 8.02 |
| 01-literal/sherlock-casei-en | 522 | 11768.13 ± 1.9% | not timed | not timed | 3592.51 ± 0.1% | 32.50 ± 0.3% | not timed | not timed | 11815.75 ± 0.8% | | 1.00 | 3.28 | 362.14 |
| 01-literal/sherlock-ru | 724 | 17957.70 ± 0.7% | not timed | not timed | 17030.65 ± 1.9% | 1453.11 ± 8.5% | not timed | not timed | 17948.68 ± 0.8% | | 1.00 | 1.05 | 12.36 |
| 01-literal/sherlock-casei-ru | 746 | 6158.40 ± 0.2% | not timed | not timed | 3329.99 ± 0.1% | 31.70 ± 1.4% | not timed | not timed | 6177.81 ± 0.0% | | 1.00 | 1.85 | 194.28 |
| 01-literal/sherlock-zh | 30 | 17788.34 ± 1.3% | not timed | not timed | 18211.26 ± 1.3% | 2930.26 ± 20.3% | not timed | not timed | 17826.07 ± 1.7% | | 1.00 | 0.98 | 6.07 |
| 02-literal-alternate/sherlock-en | 714 | 6118.31 ± 0.9% | not timed | not timed | 3913.75 ± 0.8% | 16.66 ± 0.3% | not timed | not timed | 6130.29 ± 0.9% | | 1.00 | 1.56 | 367.29 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1974.10 ± 1.8% | not timed | not timed | 697.43 ± 0.2% | 11.02 ± 0.1% | not timed | not timed | 1981.09 ± 1.3% | | 1.00 | 2.83 | 179.16 |
| 02-literal-alternate/sherlock-ru | 899 | 5561.99 ± 0.3% | not timed | not timed | 3252.56 ± 0.2% | 22.66 ± 0.2% | not timed | not timed | 5567.91 ± 0.2% | | 1.00 | 1.71 | 245.51 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2054.51 ± 0.6% | not timed | not timed | 1232.73 ± 0.2% | 9.13 ± 5.1% | not timed | not timed | 2056.01 ± 0.5% | | 1.00 | 1.67 | 224.98 |
| 02-literal-alternate/sherlock-zh | 207 | 7322.85 ± 0.9% | not timed | not timed | 4163.92 ± 0.3% | 30.98 ± 0.1% | not timed | not timed | 7330.97 ± 0.6% | | 1.00 | 1.76 | 236.38 |
| 03-date/ascii | 111817 | 132.21 ± 1.0% | not timed | not timed | 96.32 ± 0.1% | 0.21 ± 6.1% | not timed | not timed | 132.73 ± 1.0% | | 1.00 | 1.37 | 641.07 |
| 04-ruff-noqa/real | 84 | 444.52 ± 0.1% | not timed | not timed | 462.32 ± 0.1% | 19.50 ± 0.7% | not timed | not timed | 445.31 ± 0.3% | | 1.00 | 0.96 | 22.80 |
| 04-ruff-noqa/tweaked | 44 | 843.00 ± 0.2% | not timed | not timed | 461.35 ± 0.1% | 369.12 ± 0.3% | not timed | not timed | 842.93 ± 0.1% | | 1.00 | 1.83 | 2.28 |
| 05-lexer-veryl/single | 124800 | 5.54 ± 0.4% | not timed | not timed | 5.04 ± 0.2% | 0.20 ± 2.4% | not timed | not timed | 5.55 ± 0.2% | | 1.00 | 1.10 | 27.09 |
| 06-cloud-flare-redos/original | 107 | 444.88 ± 0.1% | not timed | not timed | 213.41 ± 0.0% | 24.90 ± 0.2% | not timed | not timed | 444.16 ± 0.1% | | 1.00 | 2.08 | 17.87 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.31 ± 0.1% | not timed | not timed | 228.91 ± 0.1% | 26.66 ± 0.6% | not timed | not timed | 445.03 ± 0.1% | | 1.00 | 1.95 | 16.74 |
| 06-cloud-flare-redos/simplified-long | 10000 | 628.02 ± 0.2% | not timed | not timed | 257.26 ± 0.2% | 28.97 ± 0.2% | not timed | not timed | 627.58 ± 0.2% | | 1.00 | 2.44 | 21.68 |
| 07-unicode-character-data/parse-line | 558784 | 236.27 ± 2.3% | not timed | not timed | 173.53 ± 0.2% | 43.34 ± 2.6% | not timed | not timed | 236.66 ± 0.4% | | 1.00 | 1.36 | 5.45 |
| 08-words/all-english | 56691 | 125.09 ± 0.2% | not timed | not timed | 83.17 ± 0.2% | 12.05 ± 3.5% | not timed | not timed | 124.82 ± 0.3% | | 1.00 | 1.50 | 10.38 |
| 08-words/long-english | 839 | 614.96 ± 1.1% | not timed | not timed | 594.98 ± 0.1% | 32.53 ± 0.4% | not timed | not timed | 616.69 ± 0.7% | | 1.00 | 1.03 | 18.90 |
| 09-aws-keys/full | 0 | 999.81 ± 0.3% | not timed | not timed | 458.96 ± 0.1% | 64.97 ± 3.4% | not timed | not timed | 1001.79 ± 0.2% | | 1.00 | 2.18 | 15.39 |
| 09-aws-keys/quick | 0 | 962.89 ± 0.2% | not timed | not timed | 991.94 ± 0.3% | 426.86 ± 0.5% | not timed | not timed | 963.77 ± 0.1% | | 1.00 | 0.97 | 2.26 |
| 10-bounded-repeat/letters-en | 1833 | 582.75 ± 2.1% | not timed | not timed | 517.80 ± 0.5% | 19.51 ± 0.6% | not timed | not timed | 580.64 ± 2.0% | | 1.00 | 1.13 | 29.87 |
| 10-bounded-repeat/letters-ru | 3475 | 505.89 ± 0.5% | not timed | not timed | 479.85 ± 0.2% | 23.06 ± 10.2% | not timed | not timed | 505.62 ± 0.9% | | 1.00 | 1.05 | 21.94 |
| 10-bounded-repeat/context | 53 | 107.88 ± 2.3% | not timed | not timed | 66.06 ± 0.6% | 19.82 ± 0.3% | not timed | not timed | 107.95 ± 1.6% | | 1.00 | 1.63 | 5.44 |
| 10-bounded-repeat/capitals | 11 | 636.76 ± 8.1% | not timed | not timed | 617.08 ± 0.1% | 36.68 ± 0.2% | not timed | not timed | 636.05 ± 8.3% | | 1.00 | 1.03 | 17.36 |
| 11-unstructured-to-json/extract | 600 | 89.48 ± 0.3% | not timed | not timed | 77.01 ± 0.2% | 48.90 ± 0.3% | not timed | not timed | 89.96 ± 0.2% | | 0.99 | 1.16 | 1.83 |
| 12-dictionary/single | 1 | 563.35 ± 2.1% | not timed | not timed | 556.47 ± 0.1% | 0.41 ± 0.2% | not timed | not timed | 560.14 ± 1.3% | | 1.01 | 1.01 | 1366.31 |
| 14-quadratic/1x | 100 | 22.74 ± 1.2% | not timed | not timed | 10.02 ± 0.2% | 0.97 ± 3.3% | not timed | not timed | 22.65 ± 0.8% | | 1.00 | 2.27 | 23.54 |
| 14-quadratic/2x | 200 | 20.20 ± 1.1% | not timed | not timed | 5.54 ± 0.3% | 0.53 ± 0.6% | not timed | not timed | 20.15 ± 0.8% | | 1.00 | 3.65 | 37.82 |
| 14-quadratic/10x | 1000 | 12.46 ± 0.5% | not timed | not timed | 1.21 ± 0.2% | 0.11 ± 1.6% | not timed | not timed | 12.41 ± 0.4% | | 1.00 | 10.30 | 108.69 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.12 ± 2.0% | not timed | not timed | 0.34 ± 0.6% | 0.55 ± 5.8% | not timed | not timed | 1.12 ± 0.7% | | 1.00 | 3.26 | 2.03 |
| 04-ruff-noqa/compile-real | 1 | 104.79 ± 0.2% | not timed | not timed | 13.67 ± 0.5% | 140.89 ± 3.0% | not timed | not timed | 104.95 ± 0.4% | | 1.00 | 7.66 | 0.74 |
| 05-lexer-veryl/compile-single | 1 | 14.66 ± 1.4% | not timed | not timed | 2.51 ± 0.6% | 6.46 ± 2.1% | not timed | not timed | 14.61 ± 0.4% | | 1.00 | 5.83 | 2.27 |
| 07-unicode-character-data/compile | 1 | 116.32 ± 1.1% | not timed | not timed | 25.80 ± 0.3% | 36.23 ± 1.6% | not timed | not timed | 116.42 ± 1.1% | | 1.00 | 4.51 | 3.21 |
| 09-aws-keys/compile-full | 1 | 54.18 ± 0.2% | not timed | not timed | 8.18 ± 0.5% | 23.24 ± 1.0% | not timed | not timed | 54.04 ± 1.1% | | 1.00 | 6.62 | 2.33 |
| 09-aws-keys/compile-quick | 1 | 183.29 ± 0.9% | not timed | not timed | 46.81 ± 0.3% | 134.99 ± 3.1% | not timed | not timed | 183.38 ± 1.3% | | 1.00 | 3.92 | 1.36 |
| 10-bounded-repeat/compile-context | 1 | 64.16 ± 1.3% | not timed | not timed | 11.19 ± 0.2% | 15.98 ± 1.4% | not timed | not timed | 63.95 ± 1.6% | | 1.00 | 5.73 | 4.02 |
| 10-bounded-repeat/compile-capitals | 1 | 77.84 ± 0.4% | not timed | not timed | 8.11 ± 0.5% | 23.52 ± 2.8% | not timed | not timed | 78.35 ± 1.3% | | 0.99 | 9.60 | 3.31 |
| 11-unstructured-to-json/compile | 1 | 179.49 ± 1.1% | not timed | not timed | 41.06 ± 0.5% | 67.54 ± 4.4% | not timed | not timed | 180.94 ± 0.6% | | 0.99 | 4.37 | 2.66 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.3% | not timed | not timed | 0.07 ± 0.5% | 0.09 ± 18.9% | not timed | not timed | 0.35 ± 0.3% | | 1.00 | 5.00 | 3.74 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.65 ± 4.7% | not timed | not timed | 6.49 ± 0.3% | 0.56 ± 19.9% | not timed | not timed | 7.66 ± 0.5% | | 1.00 | 1.18 | 13.59 |
| dictionary/search/english-10 | 690 | 427.25 ± 6.4% | not timed | not timed | 164.82 ± 0.6% | 0.00 ± 0.2% | not timed | not timed | 426.99 ± 6.6% | | 1.00 | 2.59 | 160357.42 |
| dictionary/search/english-15 | 15 | 559.07 ± 1.5% | not timed | not timed | 562.46 ± 0.2% | 0.37 ± 0.4% | not timed | not timed | 561.07 ± 1.5% | | 1.00 | 0.99 | 1497.30 |
| folly/awyer-inn-busted | 1 | 21101.13 ± 0.1% | not timed | not timed | 143.35 ± 0.2% | 43.86 ± 0.1% | not timed | not timed | 21162.76 ± 0.1% | | 1.00 | 147.20 | 481.15 |
| folly/literal-never-match-rare | 0 | 21135.64 ± 0.9% | not timed | not timed | 19958.58 ± 0.4% | 41007.34 ± 0.3% | not timed | not timed | 21134.32 ± 0.4% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12824.75 ± 2.9% | not timed | not timed | 19910.22 ± 0.3% | 2198.34 ± 0.6% | not timed | not timed | 12841.53 ± 2.6% | | 1.00 | 0.64 | 5.83 |
| folly/literal-never-match-tricksy | 1 | 8963.11 ± 0.2% | not timed | not timed | 4409.20 ± 0.1% | 3048.66 ± 0.9% | not timed | not timed | 8976.96 ± 0.2% | | 1.00 | 2.03 | 2.94 |
| grep/every-line | 239963 | 1309.93 ± 0.5% | not timed | not timed | 953.57 ± 0.7% | 385.94 ± 17.1% | not timed | not timed | 1311.30 ± 0.5% | | 1.00 | 1.37 | 3.39 |
| grep/long-words-ascii | 5073 | 526.98 ± 0.2% | not timed | not timed | 468.74 ± 0.1% | 46.30 ± 8.1% | not timed | not timed | 525.97 ± 0.3% | | 1.00 | 1.12 | 11.38 |
| imported/leipzig/twain | 811 | 19008.92 ± 4.5% | not timed | not timed | 19623.08 ± 0.5% | 11844.56 ± 10.0% | not timed | not timed | 19067.11 ± 0.8% | | 1.00 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9644.95 ± 2.2% | not timed | not timed | 4252.18 ± 0.2% | 37.74 ± 0.5% | not timed | not timed | 9759.82 ± 1.7% | | 0.99 | 2.27 | 255.55 |
| imported/leipzig/shing | 1540 | 14245.46 ± 4.3% | not timed | not timed | 13497.12 ± 0.6% | 34.03 ± 0.2% | not timed | not timed | 14771.02 ± 4.2% | | 0.96 | 1.06 | 418.56 |
| imported/leipzig/huck-saw | 262 | 8224.66 ± 3.7% | not timed | not timed | 5604.48 ± 0.2% | 31.85 ± 0.1% | not timed | not timed | 8403.87 ± 2.3% | | 0.98 | 1.47 | 258.23 |
| imported/leipzig/word-ending-nn | 262 | 605.42 ± 0.6% | not timed | not timed | 616.24 ± 0.4% | 24.72 ± 0.4% | not timed | not timed | 607.26 ± 0.3% | | 1.00 | 0.98 | 24.49 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10151.71 ± 0.9% | not timed | not timed | 4498.90 ± 0.4% | 11.51 ± 0.1% | not timed | not timed | 10248.08 ± 1.5% | | 0.99 | 2.26 | 882.34 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7774.47 ± 2.6% | not timed | not timed | 5490.74 ± 0.1% | 16.90 ± 0.3% | not timed | not timed | 7923.15 ± 2.3% | | 0.98 | 1.42 | 460.01 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4189.24 ± 1.3% | not timed | not timed | 410.72 ± 1.2% | 11.09 ± 0.1% | not timed | not timed | 4213.21 ± 1.6% | | 0.99 | 10.20 | 377.91 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7331.45 ± 3.0% | not timed | not timed | 614.09 ± 0.3% | 11.12 ± 0.0% | not timed | not timed | 7500.84 ± 2.9% | | 0.98 | 11.94 | 659.10 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7157.58 ± 3.6% | not timed | not timed | 615.30 ± 0.1% | 9.75 ± 0.1% | not timed | not timed | 7354.75 ± 3.3% | | 0.97 | 11.63 | 734.32 |
| imported/leipzig/tom-river | 2 | 6545.13 ± 1.4% | not timed | not timed | 5152.64 ± 0.1% | 30.90 ± 0.2% | not timed | not timed | 6621.95 ± 1.4% | | 0.99 | 1.27 | 211.82 |
| imported/leipzig/ing | 78424 | 603.03 ± 0.4% | not timed | not timed | 571.30 ± 0.2% | 28.17 ± 3.3% | not timed | not timed | 602.22 ± 0.9% | | 1.00 | 1.06 | 21.41 |
| imported/leipzig/ing-whitespace | 55248 | 1932.71 ± 1.2% | not timed | not timed | 2083.98 ± 0.2% | 20.30 ± 2.5% | not timed | not timed | 1949.47 ± 0.4% | | 0.99 | 0.93 | 95.23 |
| imported/leipzig/awyer-inn | 209 | 6336.30 ± 1.5% | not timed | not timed | 4284.45 ± 0.1% | 22.12 ± 0.1% | not timed | not timed | 6394.69 ± 1.6% | | 0.99 | 1.48 | 286.42 |
| imported/leipzig/quotes-bounded | 8886 | 2415.01 ± 0.6% | not timed | not timed | 3029.01 ± 0.1% | 38.25 ± 0.3% | not timed | not timed | 2415.32 ± 1.0% | | 1.00 | 0.80 | 63.13 |
| imported/leipzig/non-ascii-alternate | 2 | 12941.41 ± 2.7% | not timed | not timed | 5669.87 ± 0.1% | 50.62 ± 0.1% | not timed | not timed | 13103.57 ± 3.8% | | 0.99 | 2.28 | 255.65 |
| imported/leipzig/math-symbols | 69 | 1978.07 ± 0.6% | not timed | not timed | 616.84 ± 0.0% | 36.63 ± 0.3% | not timed | not timed | 1980.07 ± 1.0% | | 1.00 | 3.21 | 53.99 |
| imported/leipzig/bounded-strings-ending-z | 0 | 571.93 ± 0.2% | not timed | not timed | 617.87 ± 0.1% | 22.47 ± 0.0% | not timed | not timed | 576.13 ± 0.2% | | 0.99 | 0.93 | 25.46 |
| imported/lh3lh3-reb/uri | 17549 | 917.09 ± 0.2% | not timed | not timed | 1065.17 ± 0.4% | 28.06 ± 2.2% | not timed | not timed | 917.76 ± 0.2% | | 1.00 | 0.86 | 32.69 |
| imported/lh3lh3-reb/email | 15057 | 1321.21 ± 0.1% | not timed | not timed | 1164.04 ± 0.2% | 30.90 ± 0.7% | not timed | not timed | 1323.69 ± 0.3% | | 1.00 | 1.14 | 42.76 |
| imported/lh3lh3-reb/date | 668 | 1100.97 ± 0.2% | not timed | not timed | 1039.12 ± 0.2% | 49.80 ± 3.7% | not timed | not timed | 1103.38 ± 0.3% | | 1.00 | 1.06 | 22.11 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 657.38 ± 0.1% | not timed | not timed | 423.28 ± 0.1% | 15.78 ± 1.2% | not timed | not timed | 656.88 ± 0.2% | | 1.00 | 1.55 | 41.66 |
| imported/mariomka/email | 92 | 23254.32 ± 0.7% | not timed | not timed | 28894.91 ± 1.7% | 32.10 ± 0.8% | not timed | not timed | 23145.91 ± 0.5% | | 1.00 | 0.80 | 724.33 |
| imported/mariomka/uri | 5301 | 5613.71 ± 0.3% | not timed | not timed | 6055.22 ± 0.4% | 32.13 ± 0.5% | not timed | not timed | 5623.94 ± 0.2% | | 1.00 | 0.93 | 174.70 |
| imported/mariomka/ip | 5 | 2571.02 ± 2.5% | not timed | not timed | 2963.61 ± 0.1% | 21.05 ± 0.2% | not timed | not timed | 2568.72 ± 2.8% | | 1.00 | 0.87 | 122.14 |
| imported/rsc/no-exponential | 0 | 603.76 ± 0.1% | not timed | not timed | 323.71 ± 0.3% | 23.83 ± 0.1% | not timed | not timed | 608.73 ± 0.1% | | 0.99 | 1.87 | 25.34 |
| imported/rsc/literal | 1 | 2405.26 ± 4.4% | not timed | not timed | 1511.81 ± 6.6% | 187.51 ± 14.7% | not timed | not timed | 2402.53 ± 5.7% | | 1.00 | 1.59 | 12.83 |
| imported/rsc/not-literal | 2 | 876.08 ± 0.2% | not timed | not timed | 735.17 ± 0.4% | 46.55 ± 9.3% | not timed | not timed | 877.53 ± 2.8% | | 1.00 | 1.19 | 18.82 |
| imported/rsc/match-class | 1 | 1721.66 ± 0.3% | not timed | not timed | 1617.16 ± 0.4% | 59.01 ± 13.7% | not timed | not timed | 1718.43 ± 2.9% | | 1.00 | 1.06 | 29.18 |
| imported/rsc/match-class-in-range | 1 | 1724.35 ± 0.2% | not timed | not timed | 2351.04 ± 6.6% | 60.22 ± 6.6% | not timed | not timed | 1720.65 ± 2.9% | | 1.00 | 0.73 | 28.63 |
| imported/rsc/match-class-unicode | 1 | 552.86 ± 0.5% | not timed | not timed | 513.60 ± 0.2% | 72.64 ± 0.5% | not timed | not timed | 549.55 ± 0.7% | | 1.01 | 1.08 | 7.61 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1444.77 ± 0.2% | not timed | not timed | 956.45 ± 0.3% | 229.29 ± 0.4% | not timed | not timed | 1443.39 ± 0.1% | | 1.00 | 1.51 | 6.30 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21640.26 ± 0.1% | not timed | not timed | 13924.67 ± 0.1% | 3447.25 ± 0.5% | not timed | not timed | 21676.10 ± 0.0% | | 1.00 | 1.55 | 6.28 |
| imported/rsc/anchored-literal-short-match | 4 | 712.52 ± 1.5% | not timed | not timed | 482.34 ± 0.2% | 84.02 ± 5.5% | not timed | not timed | 718.99 ± 5.9% | | 0.99 | 1.48 | 8.48 |
| imported/rsc/anchored-literal-long-match | 4 | 10665.35 ± 4.5% | not timed | not timed | 7453.38 ± 0.2% | 1271.21 ± 9.8% | not timed | not timed | 10798.06 ± 1.8% | | 0.99 | 1.43 | 8.39 |
| imported/rsc/one-pass-short | 17 | 427.02 ± 0.1% | not timed | not timed | 216.98 ± 0.2% | 31.02 ± 14.0% | not timed | not timed | 427.21 ± 5.9% | | 1.00 | 1.97 | 13.76 |
| imported/rsc/one-pass-short-not | 17 | 280.43 ± 7.6% | not timed | not timed | 223.96 ± 0.1% | 30.89 ± 10.3% | not timed | not timed | 278.73 ± 2.1% | | 1.01 | 1.25 | 9.08 |
| imported/rsc/one-pass-long-prefix | 26 | 379.89 ± 8.3% | not timed | not timed | 283.76 ± 0.2% | 96.03 ± 14.9% | not timed | not timed | 386.40 ± 1.9% | | 0.98 | 1.34 | 3.96 |
| imported/rsc/one-pass-long-prefix-not | 26 | 385.17 ± 2.0% | not timed | not timed | 285.76 ± 0.2% | 62.41 ± 19.1% | not timed | not timed | 382.74 ± 1.9% | | 1.01 | 1.35 | 6.17 |
| imported/rsc/long-needle1 | 31 | 21912.93 ± 0.1% | not timed | not timed | 20179.61 ± 0.0% | 3.75 ± 0.1% | not timed | not timed | 21904.44 ± 0.2% | | 1.00 | 1.09 | 5838.15 |
| imported/rsc/long-needle2 | 31 | 22066.54 ± 0.2% | not timed | not timed | 215.80 ± 0.2% | 3.76 ± 0.1% | not timed | not timed | 22076.86 ± 0.2% | | 1.00 | 102.25 | 5864.79 |
| imported/rsc/easy0-32 | 26 | 1395.94 ± 1.7% | not timed | not timed | 1633.81 ± 3.5% | 148.26 ± 20.1% | not timed | not timed | 1407.68 ± 0.1% | | 0.99 | 0.85 | 9.42 |
| imported/rsc/easy0-1k | 26 | 12864.76 ± 1.9% | not timed | not timed | 12402.95 ± 1.6% | 2294.60 ± 12.3% | not timed | not timed | 12867.93 ± 0.1% | | 1.00 | 1.04 | 5.61 |
| imported/rsc/easy0-32k | 26 | 22674.95 ± 0.1% | not timed | not timed | 20482.68 ± 0.2% | 18861.14 ± 0.1% | not timed | not timed | 22683.61 ± 0.1% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 20572.30 ± 6.0% | not timed | not timed | 18674.18 ± 2.3% | 32281.84 ± 5.6% | not timed | not timed | 20179.60 ± 3.7% | | 1.02 | 1.10 | 0.64 |
| imported/rsc/easy1-32 | 19 | 796.51 ± 2.2% | not timed | not timed | 639.85 ± 0.2% | 128.95 ± 16.3% | not timed | not timed | 786.51 ± 2.3% | | 1.01 | 1.24 | 6.18 |
| imported/rsc/easy1-1k | 19 | 16422.13 ± 0.0% | not timed | not timed | 12958.81 ± 0.3% | 2490.48 ± 14.9% | not timed | not timed | 16360.21 ± 2.1% | | 1.00 | 1.27 | 6.59 |
| imported/rsc/easy1-32k | 19 | 512623.84 ± 2.3% | not timed | not timed | 405503.77 ± 0.3% | 20427.17 ± 33.2% | not timed | not timed | 512535.74 ± 0.2% | | 1.00 | 1.26 | 25.10 |
| imported/rsc/easy1-1mb | 19 | 16499837.88 ± 0.2% | not timed | not timed | 13070747.29 ± 0.1% | 35010.30 ± 1.4% | not timed | not timed | 16439994.20 ± 0.2% | | 1.00 | 1.26 | 471.29 |
| imported/rsc/medium-32 | 27 | 780.23 ± 0.3% | not timed | not timed | 643.51 ± 0.5% | 69.93 ± 13.4% | not timed | not timed | 779.34 ± 2.2% | | 1.00 | 1.21 | 11.16 |
| imported/rsc/medium-1k | 27 | 13894.88 ± 0.5% | not timed | not timed | 11306.87 ± 0.2% | 72.30 ± 0.2% | not timed | not timed | 13889.47 ± 0.5% | | 1.00 | 1.23 | 192.19 |
| imported/rsc/medium-32k | 27 | 433829.90 ± 0.2% | not timed | not timed | 353701.98 ± 0.1% | 48.73 ± 0.1% | not timed | not timed | 434389.89 ± 0.1% | | 1.00 | 1.23 | 8903.18 |
| imported/rsc/medium-1mb | 27 | 13853498.33 ± 0.2% | not timed | not timed | 11380704.98 ± 0.8% | 48.70 ± 0.2% | not timed | not timed | 13856946.46 ± 0.4% | | 1.00 | 1.22 | 284449.99 |
| imported/rsc/hard-32 | 58 | 424.17 ± 0.1% | not timed | not timed | 370.25 ± 0.2% | 49.55 ± 8.8% | not timed | not timed | 419.32 ± 2.2% | | 1.01 | 1.15 | 8.56 |
| imported/rsc/hard-1k | 27 | 13537.06 ± 0.1% | not timed | not timed | 11612.27 ± 0.2% | 40.79 ± 0.1% | not timed | not timed | 13434.85 ± 0.4% | | 1.01 | 1.17 | 331.87 |
| imported/rsc/hard-32k | 27 | 423052.97 ± 0.1% | not timed | not timed | 358819.37 ± 0.2% | 29.39 ± 0.0% | not timed | not timed | 419378.89 ± 0.5% | | 1.01 | 1.18 | 14393.45 |
| imported/rsc/hard-1mb | 51 | 8439935.17 ± 0.3% | not timed | not timed | 7292562.29 ± 0.2% | 29.37 ± 0.0% | not timed | not timed | 8358465.49 ± 0.3% | | 1.01 | 1.16 | 287395.08 |
| imported/rsc/reallyhard0-32 | 58 | 267.91 ± 0.3% | not timed | not timed | 224.56 ± 0.1% | 49.40 ± 7.8% | not timed | not timed | 267.46 ± 2.7% | | 1.00 | 1.19 | 5.42 |
| imported/rsc/reallyhard0-1k | 27 | 583.34 ± 0.5% | not timed | not timed | 582.59 ± 0.1% | 40.79 ± 0.0% | not timed | not timed | 580.21 ± 0.7% | | 1.01 | 1.00 | 14.30 |
| imported/rsc/reallyhard0-32k | 27 | 600.12 ± 1.1% | not timed | not timed | 612.71 ± 0.1% | 29.39 ± 0.2% | not timed | not timed | 597.71 ± 0.9% | | 1.00 | 0.98 | 20.42 |
| imported/rsc/reallyhard0-1mb | 51 | 565.68 ± 1.3% | not timed | not timed | 612.96 ± 0.3% | 29.44 ± 0.1% | not timed | not timed | 565.16 ± 1.6% | | 1.00 | 0.92 | 19.21 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.82 ± 2.0% | not timed | not timed | 196.21 ± 0.4% | 61.11 ± 4.3% | not timed | not timed | 291.80 ± 5.9% | | 1.00 | 1.49 | 4.78 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6918.20 ± 0.1% | not timed | not timed | 5876.46 ± 0.1% | 34.14 ± 1.5% | not timed | not timed | 6933.03 ± 0.1% | | 1.00 | 1.18 | 202.64 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21742.74 ± 0.0% | not timed | not timed | 19363.69 ± 0.1% | 24.91 ± 0.1% | not timed | not timed | 21752.13 ± 0.1% | | 1.00 | 1.12 | 873.01 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 20167.19 ± 3.2% | not timed | not timed | 18794.76 ± 2.4% | 24.55 ± 5.2% | not timed | not timed | 20011.34 ± 1.6% | | 1.01 | 1.07 | 821.32 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.71 ± 1.7% | not timed | not timed | 213.53 ± 0.4% | 60.87 ± 2.0% | not timed | not timed | 285.21 ± 11.9% | | 1.00 | 1.33 | 4.68 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5860.26 ± 0.1% | not timed | not timed | 6226.90 ± 0.1% | 34.37 ± 1.1% | not timed | not timed | 5872.77 ± 0.1% | | 1.00 | 0.94 | 170.50 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21188.97 ± 0.2% | not timed | not timed | 19422.41 ± 0.2% | 24.98 ± 2.2% | not timed | not timed | 21159.66 ± 0.1% | | 1.00 | 1.09 | 848.30 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 19755.53 ± 1.9% | not timed | not timed | 18431.30 ± 0.9% | 25.02 ± 1.7% | not timed | not timed | 19594.90 ± 0.7% | | 1.01 | 1.07 | 789.47 |
| imported/sherlock/name-sherlock | 776 | 19803.22 ± 2.1% | not timed | not timed | 18730.61 ± 0.6% | 9916.33 ± 25.1% | not timed | not timed | 19814.83 ± 2.4% | | 1.00 | 1.06 | 2.00 |
| imported/sherlock/name-holmes | 2766 | 14548.20 ± 4.6% | not timed | not timed | 15697.61 ± 0.2% | 3173.25 ± 25.1% | not timed | not timed | 14802.49 ± 4.6% | | 0.98 | 0.93 | 4.58 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19775.63 ± 1.9% | not timed | not timed | 18743.21 ± 0.2% | 7953.06 ± 37.0% | not timed | not timed | 19839.05 ± 0.5% | | 1.00 | 1.06 | 2.49 |
| imported/sherlock/name-sherlock-casei | 816 | 15426.78 ± 0.3% | not timed | not timed | 4017.20 ± 0.1% | 32.49 ± 0.1% | not timed | not timed | 15436.32 ± 0.2% | | 1.00 | 3.84 | 474.86 |
| imported/sherlock/name-holmes-casei | 2802 | 9295.73 ± 4.0% | not timed | not timed | 3318.67 ± 0.4% | 37.32 ± 0.3% | not timed | not timed | 9270.88 ± 1.6% | | 1.00 | 2.80 | 249.09 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12265.81 ± 0.5% | not timed | not timed | 3948.41 ± 0.1% | 32.44 ± 0.2% | not timed | not timed | 12280.87 ± 0.1% | | 1.00 | 3.11 | 378.05 |
| imported/sherlock/name-whitespace | 1461 | 15471.89 ± 5.8% | not timed | not timed | 14727.84 ± 0.2% | 7293.84 ± 29.6% | not timed | not timed | 15502.15 ± 7.9% | | 1.00 | 1.05 | 2.12 |
| imported/sherlock/name-alt1 | 1142 | 11621.43 ± 2.6% | not timed | not timed | 16735.91 ± 0.4% | 4071.72 ± 25.6% | not timed | not timed | 11623.77 ± 0.2% | | 1.00 | 0.69 | 2.85 |
| imported/sherlock/name-alt2 | 3542 | 8864.91 ± 0.5% | not timed | not timed | 3833.17 ± 0.3% | 31.18 ± 0.1% | not timed | not timed | 8877.22 ± 0.3% | | 1.00 | 2.31 | 284.29 |
| imported/sherlock/name-alt3 | 4507 | 5553.27 ± 0.5% | not timed | not timed | 3636.90 ± 0.1% | 9.95 ± 0.3% | not timed | not timed | 5565.72 ± 0.5% | | 1.00 | 1.53 | 558.10 |
| imported/sherlock/name-alt3-casei | 4593 | 1516.92 ± 2.3% | not timed | not timed | 285.49 ± 0.3% | 6.43 ± 0.1% | not timed | not timed | 1522.97 ± 0.6% | | 1.00 | 5.31 | 235.82 |
| imported/sherlock/name-alt4 | 3686 | 6401.14 ± 0.1% | not timed | not timed | 3787.88 ± 0.2% | 31.18 ± 0.2% | not timed | not timed | 6419.13 ± 0.3% | | 1.00 | 1.69 | 205.28 |
| imported/sherlock/name-alt4-casei | 4254 | 2784.98 ± 4.1% | not timed | not timed | 2591.02 ± 0.3% | 19.81 ± 12.8% | not timed | not timed | 2802.65 ± 1.5% | | 0.99 | 1.07 | 140.56 |
| imported/sherlock/name-alt5 | 4028 | 6349.26 ± 0.4% | not timed | not timed | 3747.38 ± 0.2% | 21.86 ± 0.2% | not timed | not timed | 6348.59 ± 0.3% | | 1.00 | 1.69 | 290.51 |
| imported/sherlock/name-alt5-casei | 4104 | 3489.97 ± 1.9% | not timed | not timed | 2236.51 ± 0.1% | 14.33 ± 0.2% | not timed | not timed | 3495.10 ± 1.0% | | 1.00 | 1.56 | 243.53 |
| imported/sherlock/no-match-uncommon | 0 | 21869.33 ± 0.3% | not timed | not timed | 19918.74 ± 0.2% | 37246.14 ± 0.5% | not timed | not timed | 21844.22 ± 0.5% | | 1.00 | 1.10 | 0.59 |
| imported/sherlock/no-match-common | 0 | 19583.19 ± 0.6% | not timed | not timed | 19890.98 ± 0.3% | 1233.06 ± 0.6% | not timed | not timed | 19600.58 ± 2.5% | | 1.00 | 0.98 | 15.88 |
| imported/sherlock/no-match-really-common | 0 | 15300.49 ± 0.2% | not timed | not timed | 19031.29 ± 0.2% | 1233.02 ± 1.0% | not timed | not timed | 15310.35 ± 0.2% | | 1.00 | 0.80 | 12.41 |
| imported/sherlock/the-lower | 21654 | 2213.83 ± 0.8% | not timed | not timed | 2334.73 ± 1.0% | 240.51 ± 18.3% | not timed | not timed | 2224.03 ± 0.7% | | 1.00 | 0.95 | 9.20 |
| imported/sherlock/the-upper | 2223 | 12224.65 ± 1.8% | not timed | not timed | 13671.49 ± 0.8% | 2673.98 ± 14.1% | not timed | not timed | 12244.50 ± 0.8% | | 1.00 | 0.89 | 4.57 |
| imported/sherlock/the-casei | 23961 | 1935.40 ± 1.3% | not timed | not timed | 1320.28 ± 0.4% | 34.47 ± 36.4% | not timed | not timed | 1935.28 ± 0.4% | | 1.00 | 1.47 | 56.15 |
| imported/sherlock/everything-greedy | 581881 | 279.51 ± 1.0% | not timed | not timed | 165.60 ± 0.4% | 29.00 ± 26.3% | not timed | not timed | 280.38 ± 0.5% | | 1.00 | 1.69 | 9.64 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.73 ± 0.2% | not timed | not timed | 212.97 ± 1.7% | 32.98 ± 0.1% | not timed | not timed | 491.27 ± 0.3% | | 1.00 | 2.31 | 14.94 |
| imported/sherlock/letters | 447175 | 60.21 ± 0.6% | not timed | not timed | 32.85 ± 0.1% | 6.51 ± 22.1% | not timed | not timed | 60.13 ± 7.5% | | 1.00 | 1.83 | 9.24 |
| imported/sherlock/letters-upper | 14180 | 442.42 ± 1.5% | not timed | not timed | 372.27 ± 0.1% | 29.76 ± 21.5% | not timed | not timed | 445.01 ± 0.2% | | 0.99 | 1.19 | 14.86 |
| imported/sherlock/letters-lower | 432995 | 61.31 ± 1.1% | not timed | not timed | 33.88 ± 0.2% | 5.40 ± 36.5% | not timed | not timed | 61.43 ± 0.4% | | 1.00 | 1.81 | 11.35 |
| imported/sherlock/words | 447639 | 112.81 ± 0.5% | not timed | not timed | 82.96 ± 0.3% | 15.92 ± 14.8% | not timed | not timed | 112.57 ± 0.5% | | 1.00 | 1.36 | 7.09 |
| imported/sherlock/before-holmes | 4073 | 10363.89 ± 0.6% | not timed | not timed | 8496.26 ± 0.3% | 23.98 ± 0.9% | not timed | not timed | 10381.02 ± 0.3% | | 1.00 | 1.22 | 432.27 |
| imported/sherlock/before-after-holmes | 2593 | 9684.14 ± 0.8% | not timed | not timed | 9584.20 ± 0.1% | 24.10 ± 1.5% | not timed | not timed | 9760.55 ± 1.0% | | 0.99 | 1.01 | 401.88 |
| imported/sherlock/holmes-cochar-watson | 150 | 5236.04 ± 0.2% | not timed | not timed | 3436.23 ± 0.1% | 31.08 ± 0.1% | not timed | not timed | 5239.29 ± 0.2% | | 1.00 | 1.52 | 168.48 |
| imported/sherlock/holmes-coword-watson | 14309 | 1265.06 ± 2.6% | not timed | not timed | 1120.63 ± 0.2% | 6.78 ± 0.3% | not timed | not timed | 1264.19 ± 4.8% | | 1.00 | 1.13 | 186.62 |
| imported/sherlock/quotes | 14437 | 1459.64 ± 0.4% | not timed | not timed | 1754.87 ± 1.0% | 35.13 ± 0.1% | not timed | not timed | 1445.62 ± 0.2% | | 1.01 | 0.83 | 41.55 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17499.79 ± 0.3% | not timed | not timed | 16281.93 ± 0.1% | 36.82 ± 0.4% | not timed | not timed | 17497.61 ± 0.4% | | 1.00 | 1.07 | 475.28 |
| imported/sherlock/word-ending-n | 35297 | 472.73 ± 0.5% | not timed | not timed | 409.69 ± 0.1% | 23.30 ± 17.4% | not timed | not timed | 472.63 ± 1.0% | | 1.00 | 1.15 | 20.29 |
| imported/sherlock/repeated-class-negation | 2130 | 12600.42 ± 0.6% | not timed | not timed | 10821.00 ± 0.5% | 11.59 ± 0.1% | not timed | not timed | 12631.92 ± 0.6% | | 1.00 | 1.16 | 1087.62 |
| imported/sherlock/ing-suffix | 20547 | 559.07 ± 0.4% | not timed | not timed | 517.25 ± 0.2% | 28.75 ± 33.0% | not timed | not timed | 559.56 ± 0.7% | | 1.00 | 1.08 | 19.45 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1663.08 ± 0.4% | not timed | not timed | 2090.76 ± 0.7% | 20.52 ± 0.1% | not timed | not timed | 1663.10 ± 0.8% | | 1.00 | 0.80 | 81.06 |
| opt/accelerate/whole-line | 239963 | 457.98 ± 0.1% | not timed | not timed | 374.95 ± 0.5% | 92.17 ± 16.6% | not timed | not timed | 457.46 ± 0.3% | | 1.00 | 1.22 | 4.97 |
| opt/accelerate/non-dna | 16745 | 427.73 ± 0.9% | not timed | not timed | 399.02 ± 0.2% | 29.62 ± 21.4% | not timed | not timed | 430.04 ± 0.5% | | 0.99 | 1.07 | 14.44 |
| opt/backtrack/words-english | 40536 | 130.59 ± 1.4% | not timed | not timed | 94.87 ± 0.2% | 19.76 ± 8.1% | not timed | not timed | 130.48 ± 6.4% | | 1.00 | 1.38 | 6.61 |
| opt/fixed-length/too-small-ascii | 0 | 1336.68 ± 0.8% | not timed | not timed | 706.38 ± 0.6% | 80.19 ± 0.6% | not timed | not timed | 1347.35 ± 0.6% | | 0.99 | 1.89 | 16.67 |
| opt/fixed-length/too-big-ascii | 0 | 10357.46 ± 0.8% | not timed | not timed | 5680.52 ± 0.9% | 125.02 ± 0.9% | not timed | not timed | 10374.58 ± 1.1% | | 1.00 | 1.82 | 82.84 |
| opt/fixed-length/go33484-1 | 0 | 2009225.44 ± 1.0% | not timed | not timed | 1100709.07 ± 0.8% | 61437.11 ± 0.4% | not timed | not timed | 1995507.93 ± 1.1% | | 1.01 | 1.83 | 32.70 |
| opt/fixed-length/go33484-2 | 0 | 2006692.16 ± 1.1% | not timed | not timed | 1099950.43 ± 0.9% | 31968.69 ± 2.5% | not timed | not timed | 1994121.52 ± 1.0% | | 1.01 | 1.82 | 62.77 |
| opt/fixed-length/go33484-3 | 0 | 199787.75 ± 1.0% | not timed | not timed | 110297.22 ± 0.7% | 765.36 ± 0.4% | not timed | not timed | 198879.39 ± 1.2% | | 1.00 | 1.81 | 261.04 |
| opt/literal-alt/one-pattern | 1 | 561.93 ± 1.9% | not timed | not timed | 538.75 ± 0.2% | 0.40 ± 0.1% | not timed | not timed | 561.25 ± 1.7% | | 1.00 | 1.04 | 1410.18 |
| opt/onepass/fn-predicate | 916 | 376.03 ± 1.2% | not timed | not timed | 335.32 ± 0.1% | 201.17 ± 12.7% | not timed | not timed | 376.58 ± 0.2% | | 1.00 | 1.12 | 1.87 |
| opt/onepass/first-three-words-english | 35128 | 181.72 ± 4.7% | not timed | not timed | 203.22 ± 0.2% | 77.07 ± 13.3% | not timed | not timed | 184.19 ± 1.5% | | 0.99 | 0.89 | 2.36 |
| opt/prefilter/literal-english | 1 | 18890.83 ± 1.0% | not timed | not timed | 19122.31 ± 0.7% | 17047.06 ± 0.8% | not timed | not timed | 18968.23 ± 0.6% | | 1.00 | 0.99 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13372.59 ± 0.3% | not timed | not timed | 4317.82 ± 0.3% | 32.65 ± 0.4% | not timed | not timed | 13402.16 ± 0.2% | | 1.00 | 3.10 | 409.58 |
| opt/prefilter/literal-russian | 1 | 21205.90 ± 0.4% | not timed | not timed | 19818.55 ± 0.7% | 3335.20 ± 0.3% | not timed | not timed | 21101.95 ± 0.4% | | 1.00 | 1.07 | 6.36 |
| opt/prefilter/literal-casei-russian | 1 | 8559.71 ± 0.7% | not timed | not timed | 3896.14 ± 0.2% | 31.73 ± 0.2% | not timed | not timed | 8557.02 ± 0.5% | | 1.00 | 2.20 | 269.74 |
| opt/prefilter/rust-functions | 948 | 6805.57 ± 0.4% | not timed | not timed | 8824.18 ± 0.3% | 1865.83 ± 0.3% | not timed | not timed | 6818.46 ± 0.4% | | 1.00 | 0.77 | 3.65 |
| opt/reverse-anchored/word-end | 1 | 29386066.57 ± 0.0% | not timed | not timed | 21607764.69 ± 0.6% | 50.40 ± 0.2% | not timed | not timed | 29312772.28 ± 0.1% | | 1.00 | 1.36 | 583003.77 |
| opt/reverse-inner/holmes | 2593 | 9678.41 ± 1.0% | not timed | not timed | 9579.84 ± 0.2% | 24.09 ± 0.7% | not timed | not timed | 9772.24 ± 0.5% | | 0.99 | 1.01 | 401.74 |
| opt/reverse-inner/email | 47 | 35850.19 ± 4.4% | not timed | not timed | 44829.98 ± 0.6% | 32.32 ± 0.8% | not timed | not timed | 36146.54 ± 1.0% | | 0.99 | 0.80 | 1109.21 |
| opt/reverse-inner/factored-prefix | 3542 | 594.62 ± 0.8% | not timed | not timed | 597.49 ± 0.2% | 12.53 ± 0.4% | not timed | not timed | 591.22 ± 1.0% | | 1.01 | 1.00 | 47.46 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20327.26 ± 0.1% | not timed | not timed | 614.59 ± 0.1% | 74.79 ± 0.1% | not timed | not timed | 20562.43 ± 0.1% | | 0.99 | 33.07 | 271.78 |
| opt/reverse-inner/no-quadratic-forward | 0 | 596.62 ± 6.4% | not timed | not timed | 288.32 ± 0.1% | 24.90 ± 0.2% | not timed | not timed | 669.76 ± 4.5% | | 0.89 | 2.07 | 23.96 |
| opt/reverse-suffix/holmes | 4073 | 10366.84 ± 0.6% | not timed | not timed | 8484.86 ± 0.3% | 23.99 ± 1.1% | not timed | not timed | 10360.09 ± 0.3% | | 1.00 | 1.22 | 432.22 |
| opt/reverse-suffix/no-quadratic | 0 | 20471.77 ± 0.3% | not timed | not timed | 616.30 ± 0.7% | 74.83 ± 0.2% | not timed | not timed | 20555.42 ± 0.2% | | 1.00 | 33.22 | 273.57 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.16 ± 1.9% | not timed | not timed | 132.27 ± 0.2% | 13.26 ± 16.0% | not timed | not timed | 159.54 ± 2.9% | | 1.00 | 1.21 | 12.07 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 156.60 ± 11.5% | not timed | not timed | 132.39 ± 0.2% | 13.23 ± 14.4% | not timed | not timed | 160.89 ± 0.4% | | 0.97 | 1.18 | 11.84 |
| reported/i1095-word-repetition/unicode-search | 512 | 203.21 ± 23.3% | not timed | not timed | 0.55 ± 0.1% | 112.90 ± 0.5% | not timed | not timed | 206.90 ± 25.3% | | 0.98 | 367.94 | 1.80 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.39 ± 0.2% | not timed | not timed | 295.39 ± 0.1% | 103.48 ± 9.8% | not timed | not timed | 321.55 ± 0.3% | | 1.00 | 1.09 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10220.21 ± 0.9% | not timed | not timed | 4489.07 ± 0.4% | 11.52 ± 0.1% | not timed | not timed | 10255.54 ± 1.4% | | 1.00 | 2.28 | 887.54 |
| reported/i13-subset-regex/original-unicode | 4094 | 10158.51 ± 0.9% | not timed | not timed | 252.89 ± 3.1% | 11.51 ± 0.1% | not timed | not timed | 10212.81 ± 1.2% | | 0.99 | 40.17 | 882.69 |
| reported/i13-subset-regex/big-ascii | 1955 | 9658.05 ± 1.8% | not timed | not timed | 67.91 ± 3.6% | 9.84 ± 0.2% | not timed | not timed | 9766.30 ± 2.4% | | 0.99 | 142.21 | 981.19 |
| reported/i13-subset-regex/big-unicode | 1955 | 9629.68 ± 1.8% | not timed | not timed | 12.18 ± 55.0% | 9.86 ± 0.1% | not timed | not timed | 9674.94 ± 4.2% | | 1.00 | 790.47 | 976.95 |
| reported/i13-subset-regex/huge-ascii | 55 | 9222.46 ± 2.4% | not timed | not timed | 11.01 ± 0.0% | 8.77 ± 0.1% | not timed | not timed | 9235.88 ± 2.2% | | 1.00 | 837.29 | 1051.83 |
| reported/i13-subset-regex/huge-unicode | 55 | 9192.03 ± 2.1% | not timed | not timed | 10.99 ± 0.4% | 8.76 ± 0.1% | not timed | not timed | 9237.03 ± 2.5% | | 1.00 | 836.55 | 1049.08 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.89 ± 0.0% | not timed | not timed | 11.03 ± 0.1% | 8.76 ± 1.2% | not timed | not timed | 5.86 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.89 ± 0.1% | not timed | not timed | 10.99 ± 0.4% | 8.77 ± 0.2% | not timed | not timed | 5.86 ± 0.0% | | 1.00 | 0.54 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 480.88 ± 0.5% | not timed | not timed | 104.69 ± 0.1% | 6.50 ± 0.2% | not timed | not timed | 480.56 ± 0.4% | | 1.00 | 4.59 | 73.96 |
| reported/i787-keywords/opt-ascii | 5674 | 482.09 ± 0.4% | not timed | not timed | 274.55 ± 0.3% | 10.36 ± 0.1% | not timed | not timed | 481.16 ± 0.3% | | 1.00 | 1.76 | 46.52 |
| slow/quadratic-regex-1x | 100 | 7.14 ± 0.1% | not timed | not timed | 4.95 ± 0.3% | 0.05 ± 0.2% | not timed | not timed | 7.09 ± 0.1% | | 1.01 | 1.44 | 144.93 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.74 ± 0.2% | 0.01 ± 0.1% | not timed | not timed | 3.41 ± 0.3% | | 1.01 | 1.25 | 270.85 |
| slow/quadratic-haystack-1x | 100 | 22.47 ± 6.0% | not timed | not timed | 10.04 ± 0.2% | 1.01 ± 12.8% | not timed | not timed | 22.51 ± 1.9% | | 1.00 | 2.24 | 22.22 |
| slow/quadratic-haystack-2x | 200 | 20.16 ± 1.0% | not timed | not timed | 5.53 ± 0.2% | 0.55 ± 0.8% | not timed | not timed | 20.09 ± 7.4% | | 1.00 | 3.65 | 36.92 |
| unicode/codepoints/any-one | 1112064 | 292.54 ± 0.8% | not timed | not timed | 174.99 ± 0.2% | 18.31 ± 10.7% | not timed | not timed | 292.61 ± 0.4% | | 1.00 | 1.67 | 15.97 |
| unicode/codepoints/any-all | 4382592 | 292.16 ± 0.7% | not timed | not timed | 246.33 ± 0.3% | 109.35 ± 0.1% | not timed | not timed | 291.01 ± 0.6% | | 1.00 | 1.19 | 2.67 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.74 ± 0.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 605.17 ± 0.4% | not timed | not timed | 615.88 ± 0.5% | 135.56 ± 0.1% | not timed | not timed | 604.46 ± 0.5% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 44.76 ± 0.2% | not timed | not timed | 38.36 ± 0.1% | 3.94 ± 1.0% | not timed | not timed | 44.80 ± 0.3% | | 1.00 | 1.17 | 11.37 |
| unicode/overlapping-words/english | 6156 | 16.36 ± 0.1% | not timed | not timed | 4.12 ± 0.5% | 2.35 ± 0.1% | not timed | not timed | 14.74 ± 0.2% | | 1.11 | 3.97 | 6.96 |
| unicode/overlapping-words/russian | 5710 | 8.03 ± 8.6% | not timed | not timed | 3.88 ± 0.4% | 6.27 ± 10.5% | not timed | not timed | 6.65 ± 0.1% | | 1.21 | 2.07 | 1.28 |
| unicode/word/boundary-any-english | 450561 | 125.56 ± 2.6% | not timed | not timed | 83.05 ± 0.2% | 11.43 ± 18.6% | not timed | not timed | 125.46 ± 1.1% | | 1.00 | 1.51 | 10.98 |
| unicode/word/boundary-long-english | 3466 | 607.05 ± 0.9% | not timed | not timed | 604.93 ± 0.1% | 31.44 ± 0.6% | not timed | not timed | 607.79 ± 2.4% | | 1.00 | 1.00 | 19.31 |
| unicode/word/around-holmes-english | 27 | 17706.99 ± 0.6% | not timed | not timed | 18934.74 ± 0.9% | 21.93 ± 0.9% | not timed | not timed | 17691.15 ± 0.7% | | 1.00 | 0.94 | 807.25 |
| wild/bibleref/long | 874 | 568.48 ± 0.2% | not timed | not timed | 584.57 ± 0.1% | 6.81 ± 0.1% | not timed | not timed | 566.87 ± 0.2% | | 1.00 | 0.97 | 83.45 |
| wild/bibleref/short | 30 | 29.14 ± 1.6% | not timed | not timed | 30.70 ± 0.3% | 14.34 ± 13.5% | not timed | not timed | 28.80 ± 3.5% | | 1.01 | 0.95 | 2.03 |
| wild/bibleref/line | 874 | 396.62 ± 1.7% | not timed | not timed | 212.99 ± 0.3% | 9.26 ± 8.3% | not timed | not timed | 395.13 ± 0.2% | | 1.00 | 1.86 | 42.83 |
| wild/caddy/caddy | 6 | 414.04 ± 6.3% | not timed | not timed | 247.70 ± 0.1% | 68.45 ± 11.6% | not timed | not timed | 415.33 ± 0.1% | | 1.00 | 1.67 | 6.05 |
| wild/dot-star-capture/rust-src-tools | 6 | 1058.04 ± 0.4% | not timed | not timed | 347.39 ± 0.2% | 13.54 ± 0.1% | not timed | not timed | 1061.66 ± 0.7% | | 1.00 | 3.05 | 78.13 |
| wild/ruff/noqa | 84 | 443.92 ± 0.2% | not timed | not timed | 460.78 ± 0.1% | 19.60 ± 2.0% | not timed | not timed | 445.00 ± 0.4% | | 1.00 | 0.96 | 22.65 |
| wild/ruff/unnecessary-coding-comment | 16 | 978.52 ± 0.4% | not timed | not timed | 703.83 ± 0.1% | 136.93 ± 10.9% | not timed | not timed | 979.19 ± 0.5% | | 1.00 | 1.39 | 7.15 |
| wild/ruff/string-quote-prefix | 2972 | 1413.76 ± 0.7% | not timed | not timed | 405.43 ± 0.1% | 317.57 ± 26.1% | not timed | not timed | 1414.09 ± 0.7% | | 1.00 | 3.49 | 4.45 |
| wild/ruff/space-around-operator | 1224378 | 222.39 ± 1.8% | not timed | not timed | 186.66 ± 0.1% | 18.54 ± 1.6% | not timed | not timed | 222.58 ± 1.9% | | 1.00 | 1.19 | 12.00 |
| wild/ruff/shebang | 282 | 1019.04 ± 0.4% | not timed | not timed | 331.72 ± 0.1% | 111.91 ± 11.7% | not timed | not timed | 1021.93 ± 0.6% | | 1.00 | 3.07 | 9.11 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13512.32 ± 0.6% | not timed | not timed | 13807.88 ± 0.6% | 6921.55 ± 0.3% | not timed | not timed | 13518.57 ± 0.4% | | 1.00 | 0.98 | 1.95 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12797.98 ± 0.6% | not timed | not timed | 13332.24 ± 1.5% | 6349.24 ± 0.6% | not timed | not timed | 12782.35 ± 0.6% | | 1.00 | 0.96 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12535.75 ± 0.9% | not timed | not timed | 13583.97 ± 1.3% | 6585.16 ± 0.4% | not timed | not timed | 12534.05 ± 0.4% | | 1.00 | 0.92 | 1.90 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9732.50 ± 0.3% | not timed | not timed | 13457.91 ± 0.3% | 6689.38 ± 0.3% | not timed | not timed | 9729.50 ± 0.2% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 461.09 ± 0.5% | not timed | not timed | 65.17 ± 0.5% | 2.19 ± 0.7% | not timed | not timed | 449.01 ± 2.3% | | 1.03 | 7.07 | 210.74 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 1.3% | not timed | not timed | 0.01 ± 1.6% | 0.01 ± 17.0% | not timed | not timed | 0.03 ± 0.9% | | 0.98 | 2.96 | 3.99 |
| dictionary/compile/english-15 | 1 | 0.35 ± 1.1% | not timed | not timed | 0.07 ± 0.3% | 0.10 ± 22.9% | not timed | not timed | 0.35 ± 0.9% | | 1.00 | 4.97 | 3.34 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 0.3% | not timed | not timed | 0.02 ± 0.3% | 35.86 ± 5.3% | not timed | not timed | 0.22 ± 1.9% | | 1.01 | 11.99 | 0.0063 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.10 ± 3.2% | not timed | not timed | 11.63 ± 0.6% | 53.70 ± 19.4% | not timed | not timed | 46.35 ± 1.7% | | 0.99 | 3.96 | 0.86 |
| reported/i787-keywords/compile | 1 | 36.33 ± 3.2% | not timed | not timed | 2.13 ± 0.7% | 17.44 ± 22.3% | not timed | not timed | 36.03 ± 16.3% | | 1.01 | 17.09 | 2.08 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 344.17 ± 7.3% | not timed | not timed | 124.12 ± 0.3% | 578.80 ± 32.6% | not timed | not timed | 348.21 ± 7.9% | | 0.99 | 2.77 | 0.59 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.72 ± 2.1% | not timed | not timed | 4.09 ± 0.6% | 44.52 ± 14.6% | not timed | not timed | 46.20 ± 1.7% | | 0.99 | 11.18 | 1.03 |
| unicode/compile/one-letter | 53 | 6.52 ± 12.6% | not timed | not timed | 4.49 ± 0.5% | 65.71 ± 5.1% | not timed | not timed | 6.62 ± 2.0% | | 0.99 | 1.45 | 0.0993 |
| unicode/compile/fifty-letters | 1 | 1.00 ± 14.4% | not timed | not timed | 0.10 ± 0.5% | 65.93 ± 2.1% | not timed | not timed | 1.03 ± 14.3% | | 0.97 | 10.09 | 0.0152 |
| unicode/compile/fifty-letters-ascii | 1 | 213.50 ± 7.9% | not timed | not timed | 52.98 ± 0.3% | 199.99 ± 10.4% | not timed | not timed | 218.82 ± 13.5% | | 0.98 | 4.03 | 1.07 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 343.18 ± 6.7% | not timed | not timed | 46.66 ± 0.4% | 681.96 ± 29.9% | not timed | not timed | 344.01 ± 2.1% | | 1.00 | 7.36 | 0.50 |
| unicode/compile/match-every-line-ascii | 4 | 578.52 ± 3.5% | not timed | not timed | 145.10 ± 0.4% | 681.20 ± 24.3% | not timed | not timed | 589.12 ± 11.4% | | 0.98 | 3.99 | 0.85 |
| unicode/compile/negated-class-matches-codepoint | 1 | 289.59 ± 3.7% | not timed | not timed | 51.23 ± 0.1% | 1224.25 ± 4.5% | not timed | not timed | 295.53 ± 3.3% | | 0.98 | 5.65 | 0.24 |
| wild/bibleref/compile | 3 | 5.81 ± 1.9% | not timed | not timed | 1.93 ± 0.6% | 32.12 ± 4.1% | not timed | not timed | 5.85 ± 2.5% | | 0.99 | 3.01 | 0.18 |
| wild/url/compile | 1 | 0.56 ± 15.6% | not timed | not timed | 0.14 ± 0.6% | 0.43 ± 33.0% | not timed | not timed | 0.56 ± 15.0% | | 0.99 | 3.84 | 1.28 |

