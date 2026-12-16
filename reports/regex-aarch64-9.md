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
| literal: a word | 217 | 19348.76 ± 2.0% | 10652.21 ± 0.4% | 28.48 ± 0.4% | 18010.41 ± 4.1% | 9103.52 ± 7.3% | 17.31 ± 0.3% | 85.68 ± 0.2% | 19281.89 ± 1.4% | 1.82 | 1.00 | 1.07 | 2.13 |
| literal: a word that is not there | 0 | 21622.25 ± 2.5% | 9755.70 ± 1.0% | 28.39 ± 0.4% | 19550.38 ± 3.8% | 28960.61 ± 1.9% | 17.16 ± 0.2% | 81.58 ± 0.3% | 21447.20 ± 3.5% | 2.22 | 1.01 | 1.11 | 0.75 |
| literal: one of four words | 661 | 6436.51 ± 0.3% | 1771.76 ± 0.3% | 15.47 ± 0.4% | 3926.21 ± 0.4% | 21.85 ± 0.2% | 5.38 ± 0.2% | 6.73 ± 0.3% | 6453.49 ± 0.4% | 3.63 | 1.00 | 1.64 | 294.62 |
| literal: a word in any case | 217 | 14204.07 ± 1.0% | 1906.25 ± 0.2% | 21.65 ± 0.2% | 3972.52 ± 0.3% | 38.07 ± 0.5% | refused | differs | 14245.39 ± 0.6% | 7.45 | 1.00 | 3.58 | 373.12 |
| literal: an href attribute | 33 | 15522.52 ± 3.5% | 610.65 ± 0.5% | 26.49 ± 0.2% | 16805.18 ± 0.7% | 2246.11 ± 0.8% | 13.18 ± 0.2% | 74.90 ± 0.1% | 15512.61 ± 3.6% | 25.42 | 1.00 | 0.92 | 6.91 |
| literal: a word, second text | 123 | 19428.02 ± 2.8% | 4518.11 ± 0.3% | 28.21 ± 0.4% | 17924.80 ± 1.8% | 7722.66 ± 4.0% | 20.10 ± 0.6% | 68.34 ± 0.3% | 19275.90 ± 4.6% | 4.30 | 1.01 | 1.08 | 2.52 |
| class: two capitalized words | 1331 | 1151.38 ± 0.5% | 601.44 ± 0.4% | 26.69 ± 0.3% | 585.34 ± 0.1% | 40.66 ± 8.3% | 14.76 ± 0.3% | 68.22 ± 0.3% | 1153.62 ± 0.3% | 1.91 | 1.00 | 1.97 | 28.31 |
| class: a word that ends in ing | 3399 | 575.15 ± 0.2% | 574.58 ± 0.3% | 18.46 ± 0.1% | 547.98 ± 0.0% | 29.59 ± 6.1% | 8.17 ± 0.2% | 18.21 ± 0.2% | 576.08 ± 0.2% | 1.00 | 1.00 | 1.05 | 19.43 |
| class: a word in capitals | 2332 | 1533.45 ± 0.3% | 605.67 ± 0.4% | 27.97 ± 0.3% | 572.55 ± 0.1% | 43.47 ± 5.3% | 17.17 ± 0.2% | 82.80 ± 0.3% | 1533.15 ± 0.3% | 2.53 | 1.00 | 2.68 | 35.28 |
| class: a number | 8288 | 2592.22 ± 0.9% | 846.53 ± 0.2% | 27.67 ± 0.5% | 1725.68 ± 0.2% | 43.01 ± 13.8% | 0.55 ± 0.1% | 56.65 ± 0.4% | 2598.38 ± 0.4% | 3.06 | 1.00 | 1.50 | 60.28 |
| class: two capitalized words, second text | 5359 | 523.11 ± 0.4% | 528.06 ± 0.1% | 24.20 ± 0.1% | 485.83 ± 0.0% | 35.17 ± 12.6% | 17.10 ± 0.1% | 63.56 ± 0.3% | 520.87 ± 0.3% | 0.99 | 1.00 | 1.08 | 14.88 |
| other: a word between two words | 6104 | 783.66 ± 0.1% | 601.22 ± 0.5% | 24.22 ± 0.1% | 739.16 ± 0.2% | 109.03 ± 13.5% | 11.19 ± 0.1% | 68.99 ± 0.3% | 785.23 ± 0.1% | 1.30 | 1.00 | 1.06 | 7.19 |
| other: a number before a unit, second text | 1481 | 6055.87 ± 0.7% | 1133.50 ± 0.3% | 26.95 ± 0.5% | 5665.83 ± 0.5% | 40.81 ± 1.3% | 18.19 ± 0.2% | 66.70 ± 0.2% | 6057.91 ± 0.7% | 5.34 | 1.00 | 1.07 | 148.39 |
| other: a heading's start tag | 110 | 13933.78 ± 0.4% | 743.52 ± 0.1% | 27.75 ± 0.4% | 1709.56 ± 0.7% | 1573.99 ± 6.3% | 16.04 ± 0.5% | 88.14 ± 0.3% | 14010.81 ± 1.7% | 18.74 | 0.99 | 8.15 | 8.85 |
| other: a whole word | 217 | 15934.78 ± 3.2% | 598.74 ± 0.5% | 28.81 ± 0.4% | 14605.55 ± 2.4% | 49.28 ± 0.2% | 13.16 ± 0.1% | 55.75 ± 0.1% | 16243.48 ± 1.4% | 26.61 | 0.98 | 1.09 | 323.36 |
| other: a line's first word, second text | 3716 | 2561.56 ± 0.4% | 592.50 ± 0.3% | 30.62 ± 0.4% | 1716.06 ± 0.3% | 62.19 ± 5.9% | refused | refused | 2603.98 ± 0.5% | 4.32 | 0.98 | 1.49 | 41.19 |
| other: fourteen octets before an x | 87 | 21855.06 ± 1.4% | 231.13 ± 0.4% | 7.53 ± 0.1% | 3910.76 ± 1.1% | 10.65 ± 0.4% | differs | 17.67 ± 0.1% | 21217.71 ± 6.7% | 94.56 | 1.03 | 5.59 | 2052.05 |
| other: a Greek word | 21815 | 529.31 ± 0.6% | 423.99 ± 0.3% | 38.28 ± 0.2% | 289.92 ± 0.5% | 44.55 ± 9.3% | differs | refused | 529.69 ± 1.0% | 1.25 | 1.00 | 1.83 | 11.88 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.62 ± 0.3% | 29.65 ± 0.2% | 1.00 ± 0.3% | 19.83 ± 0.3% | 2.77 ± 0.5% | differs | 4.00 ± 0.3% | 29.63 ± 0.2% | 1.00 | 1.00 | 1.49 | 10.68 |
| a UUID | 32895 | 24.85 ± 0.2% | 24.64 ± 0.2% | 0.84 ± 0.1% | 15.07 ± 0.4% | 3.08 ± 0.4% | 0.73 ± 0.3% | 3.60 ± 0.4% | 24.71 ± 0.4% | 1.01 | 1.01 | 1.65 | 8.07 |
| an IPv4 address | 33176 | 39.22 ± 0.4% | 39.17 ± 0.3% | 2.30 ± 0.4% | 29.35 ± 0.6% | 6.66 ± 0.1% | differs | 4.15 ± 0.4% | 39.15 ± 0.4% | 1.00 | 1.00 | 1.34 | 5.89 |
| a date and time | 32954 | 34.09 ± 0.5% | 34.30 ± 0.3% | 1.61 ± 0.2% | 21.52 ± 0.1% | 7.04 ± 0.3% | 1.26 ± 0.2% | 7.13 ± 1.5% | 34.13 ± 0.3% | 0.99 | 1.00 | 1.58 | 4.84 |
| a field path | 32606 | 32.99 ± 0.3% | 33.04 ± 0.1% | 1.14 ± 0.2% | 23.15 ± 0.5% | 3.50 ± 0.9% | differs | 2.91 ± 0.2% | 32.99 ± 0.1% | 1.00 | 1.00 | 1.43 | 9.43 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.08 ± 0.2% | 11.09 ± 0.3% | 11.11 ± 0.7% | 11.47 ± 0.3% | 4.94 ± 0.9% | 0.94 ± 0.7% | none | 11.12 ± 0.5% | 1.00 | 1.00 | 0.97 | 2.24 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 223.66 ± 0.1% | 223.56 ± 0.1% | 264.57 ± 0.2% | 86.82 ± 0.4% | 218.58 ± 2.6% | 485.65 ± 0.6% | 3760.60 ± 0.9% | 223.84 ± 0.1% | 1.00 | 1.00 | 2.58 | 1.02 |
| a UUID | 62 | 152.95 ± 0.3% | 153.25 ± 0.4% | 171.51 ± 0.5% | 45.84 ± 0.6% | 98.46 ± 1.1% | 182.31 ± 1.4% | 4515.52 ± 0.8% | 153.25 ± 0.6% | 1.00 | 1.00 | 3.34 | 1.55 |
| an IPv4 address | 29 | 416.15 ± 0.1% | 415.95 ± 0.2% | 579.85 ± 0.4% | 75.89 ± 0.8% | 129.94 ± 2.1% | 296.05 ± 0.9% | 7668.54 ± 0.3% | 416.92 ± 0.3% | 1.00 | 1.00 | 5.48 | 3.20 |
| a date and time | 56 | 282.92 ± 0.4% | 282.95 ± 0.2% | 348.99 ± 0.3% | 72.29 ± 1.3% | 136.17 ± 2.2% | 322.48 ± 0.8% | 4982.32 ± 0.6% | 283.11 ± 0.3% | 1.00 | 1.00 | 3.91 | 2.08 |
| a field path | 39 | 226.47 ± 0.1% | 226.36 ± 0.2% | 267.68 ± 0.2% | 79.23 ± 0.4% | 203.72 ± 1.5% | 483.54 ± 1.2% | 4864.72 ± 0.3% | 226.69 ± 0.3% | 1.00 | 1.00 | 2.86 | 1.11 |
| literal: a word | 7 | 573.50 ± 0.4% | 615.86 ± 0.5% | 1052.93 ± 0.2% | 497.44 ± 1.4% | 623.05 ± 1.2% | 918.12 ± 0.8% | 30677.27 ± 0.1% | 573.64 ± 0.6% | 0.93 | 1.00 | 1.15 | 0.92 |
| literal: a word that is not there | 8 | 543.14 ± 0.2% | 583.11 ± 0.5% | 981.93 ± 0.2% | 456.80 ± 0.4% | 592.51 ± 3.6% | 868.18 ± 0.6% | 29458.47 ± 0.2% | 543.24 ± 0.5% | 0.93 | 1.00 | 1.19 | 0.92 |
| literal: one of four words | 26 | 233.94 ± 0.7% | 355.61 ± 0.5% | 471.45 ± 0.4% | 49.38 ± 0.0% | 239.71 ± 10.1% | 354.79 ± 0.3% | 15635.78 ± 0.1% | 233.81 ± 0.5% | 0.66 | 1.00 | 4.74 | 0.98 |
| literal: a word in any case | 11 | 431.78 ± 0.2% | 459.20 ± 0.3% | 668.45 ± 0.2% | 15.38 ± 0.7% | 645.73 ± 1.8% | refused | 23788.14 ± 0.5% | 431.69 ± 0.6% | 0.94 | 1.00 | 28.07 | 0.67 |
| literal: an href attribute | 12 | 302.80 ± 0.8% | 311.98 ± 0.3% | 398.79 ± 0.4% | 44.89 ± 0.5% | 499.44 ± 0.7% | 756.66 ± 0.6% | 22435.56 ± 0.4% | 303.13 ± 0.4% | 0.97 | 1.00 | 6.75 | 0.61 |
| literal: a word, second text | 10 | 498.81 ± 0.3% | 542.15 ± 0.3% | 867.70 ± 0.3% | 418.26 ± 2.1% | 531.32 ± 2.2% | 784.51 ± 0.2% | 27569.59 ± 0.1% | 498.36 ± 0.4% | 0.92 | 1.00 | 1.19 | 0.94 |
| class: two capitalized words | 23 | 432.87 ± 0.6% | 458.38 ± 0.6% | 668.81 ± 0.4% | 98.12 ± 1.0% | 503.45 ± 1.7% | 724.11 ± 4.0% | 6380.88 ± 0.2% | 432.83 ± 0.4% | 0.94 | 1.00 | 4.41 | 0.86 |
| class: a word that ends in ing | 9 | 533.29 ± 0.3% | 592.56 ± 0.2% | 1019.64 ± 0.5% | 131.97 ± 0.4% | 758.50 ± 1.1% | 1086.24 ± 0.7% | 15969.71 ± 0.1% | 534.13 ± 0.2% | 0.90 | 1.00 | 4.04 | 0.70 |
| class: a word in capitals | 16 | 504.38 ± 0.2% | 537.04 ± 0.2% | 869.89 ± 0.1% | 134.12 ± 1.5% | 748.76 ± 1.3% | 999.25 ± 0.9% | 8407.34 ± 0.1% | 503.79 ± 0.1% | 0.94 | 1.00 | 3.76 | 0.67 |
| class: a number | 6 | 635.68 ± 0.2% | 692.62 ± 0.5% | 1323.93 ± 0.1% | 41.83 ± 0.6% | 1386.99 ± 10.3% | 1857.38 ± 1.6% | 23189.83 ± 0.1% | 634.85 ± 0.4% | 0.92 | 1.00 | 15.20 | 0.46 |
| class: two capitalized words, second text | 23 | 432.66 ± 0.2% | 458.16 ± 0.3% | 668.21 ± 0.5% | 100.54 ± 1.8% | 501.62 ± 1.5% | 730.42 ± 1.0% | 6383.66 ± 0.2% | 433.00 ± 0.4% | 0.94 | 1.00 | 4.30 | 0.86 |
| other: a word between two words | 13 | 490.24 ± 0.3% | 507.79 ± 0.3% | 778.92 ± 0.4% | 134.04 ± 0.4% | 497.70 ± 0.3% | 810.10 ± 0.5% | 14779.25 ± 0.3% | 490.65 ± 0.4% | 0.97 | 1.00 | 3.66 | 0.99 |
| other: a number before a unit, second text | 15 | 394.17 ± 0.2% | 430.53 ± 0.2% | 619.47 ± 0.3% | 39.58 ± 0.8% | 630.37 ± 1.2% | 883.00 ± 0.3% | 15434.33 ± 0.1% | 394.67 ± 0.5% | 0.92 | 1.00 | 9.96 | 0.63 |
| other: a heading's start tag | 13 | 320.90 ± 0.3% | 326.32 ± 0.5% | 420.88 ± 0.5% | 43.50 ± 0.7% | 624.50 ± 0.6% | 866.54 ± 0.3% | 18605.60 ± 0.1% | 320.95 ± 0.3% | 0.98 | 1.00 | 7.38 | 0.51 |
| other: a whole word | 11 | 515.42 ± 0.3% | 547.11 ± 0.4% | 871.24 ± 0.4% | 119.62 ± 0.5% | 558.53 ± 1.7% | 828.96 ± 0.8% | 26909.87 ± 0.2% | 515.20 ± 0.2% | 0.94 | 1.00 | 4.31 | 0.92 |
| other: a line's first word, second text | 17 | 501.55 ± 0.4% | 533.82 ± 0.5% | 846.62 ± 0.6% | 128.25 ± 0.3% | 706.52 ± 1.3% | refused | refused | 502.21 ± 0.6% | 0.94 | 1.00 | 3.91 | 0.71 |
| other: fourteen octets before an x | 16 | 102.20 ± 0.6% | 145.35 ± 0.3% | 164.80 ± 0.6% | 15.04 ± 0.3% | 452.14 ± 1.0% | 417.23 ± 0.7% | 12988.11 ± 0.2% | 102.16 ± 0.4% | 0.70 | 1.00 | 6.79 | 0.23 |
| other: a Greek word | 8 | 456.70 ± 0.1% | 597.59 ± 0.5% | 1057.54 ± 0.1% | 58.44 ± 1.3% | 1376.37 ± 0.9% | 1786.37 ± 0.6% | refused | 456.96 ± 0.2% | 0.76 | 1.00 | 7.82 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17192.41 ± 1.4% | not timed | not timed | 16142.12 ± 1.7% | 2072.66 ± 15.9% | not timed | not timed | 17227.42 ± 1.4% | | 1.00 | 1.07 | 8.29 |
| 01-literal/sherlock-casei-en | 522 | 11810.92 ± 2.4% | not timed | not timed | 3589.22 ± 0.2% | 32.49 ± 0.1% | not timed | not timed | 11840.19 ± 0.9% | | 1.00 | 3.29 | 363.51 |
| 01-literal/sherlock-ru | 724 | 17977.03 ± 0.5% | not timed | not timed | 17234.44 ± 0.5% | 1393.92 ± 10.4% | not timed | not timed | 17906.71 ± 0.5% | | 1.00 | 1.04 | 12.90 |
| 01-literal/sherlock-casei-ru | 746 | 6169.54 ± 0.2% | not timed | not timed | 3327.29 ± 0.1% | 31.71 ± 0.3% | not timed | not timed | 6170.27 ± 0.1% | | 1.00 | 1.85 | 194.54 |
| 01-literal/sherlock-zh | 30 | 18461.23 ± 0.8% | not timed | not timed | 18870.82 ± 1.4% | 2944.74 ± 4.0% | not timed | not timed | 18413.20 ± 0.7% | | 1.00 | 0.98 | 6.27 |
| 02-literal-alternate/sherlock-en | 714 | 6142.17 ± 0.2% | not timed | not timed | 3926.80 ± 0.1% | 16.61 ± 0.3% | not timed | not timed | 6144.41 ± 0.3% | | 1.00 | 1.56 | 369.87 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1973.41 ± 0.8% | not timed | not timed | 697.90 ± 0.8% | 10.99 ± 0.1% | not timed | not timed | 1980.52 ± 0.7% | | 1.00 | 2.83 | 179.49 |
| 02-literal-alternate/sherlock-ru | 899 | 5562.19 ± 0.3% | not timed | not timed | 3246.81 ± 0.2% | 22.63 ± 0.2% | not timed | not timed | 5565.38 ± 0.1% | | 1.00 | 1.71 | 245.79 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2055.16 ± 0.6% | not timed | not timed | 1231.96 ± 0.1% | 9.14 ± 0.1% | not timed | not timed | 2056.53 ± 0.6% | | 1.00 | 1.67 | 224.83 |
| 02-literal-alternate/sherlock-zh | 207 | 7327.59 ± 0.1% | not timed | not timed | 4162.17 ± 0.1% | 31.43 ± 0.1% | not timed | not timed | 7343.75 ± 0.2% | | 1.00 | 1.76 | 233.12 |
| 03-date/ascii | 111817 | 132.40 ± 0.6% | not timed | not timed | 95.82 ± 0.2% | 0.20 ± 3.8% | not timed | not timed | 133.19 ± 1.0% | | 0.99 | 1.38 | 652.82 |
| 04-ruff-noqa/real | 84 | 444.54 ± 0.2% | not timed | not timed | 479.48 ± 0.1% | 19.51 ± 1.2% | not timed | not timed | 445.50 ± 0.1% | | 1.00 | 0.93 | 22.78 |
| 04-ruff-noqa/tweaked | 44 | 842.11 ± 0.2% | not timed | not timed | 466.82 ± 0.1% | 365.25 ± 0.4% | not timed | not timed | 841.01 ± 0.1% | | 1.00 | 1.80 | 2.31 |
| 05-lexer-veryl/single | 124800 | 5.43 ± 3.2% | not timed | not timed | 5.15 ± 0.2% | 0.20 ± 4.1% | not timed | not timed | 5.25 ± 0.3% | | 1.03 | 1.06 | 26.94 |
| 06-cloud-flare-redos/original | 107 | 445.18 ± 1.7% | not timed | not timed | 216.82 ± 0.2% | 24.96 ± 0.2% | not timed | not timed | 444.99 ± 0.2% | | 1.00 | 2.05 | 17.83 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.31 ± 0.2% | not timed | not timed | 229.47 ± 0.1% | 26.75 ± 0.2% | not timed | not timed | 444.73 ± 0.2% | | 1.00 | 1.94 | 16.65 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.72 ± 0.3% | not timed | not timed | 256.60 ± 0.1% | 28.92 ± 0.1% | not timed | not timed | 627.93 ± 0.1% | | 1.00 | 2.45 | 21.70 |
| 07-unicode-character-data/parse-line | 558784 | 229.67 ± 0.3% | not timed | not timed | 181.35 ± 1.6% | 43.08 ± 1.6% | not timed | not timed | 235.94 ± 0.3% | | 0.97 | 1.27 | 5.33 |
| 08-words/all-english | 56691 | 124.57 ± 0.5% | not timed | not timed | 82.80 ± 0.3% | 12.10 ± 10.9% | not timed | not timed | 125.16 ± 0.9% | | 1.00 | 1.50 | 10.29 |
| 08-words/long-english | 839 | 617.05 ± 0.4% | not timed | not timed | 594.19 ± 0.1% | 32.53 ± 0.2% | not timed | not timed | 618.08 ± 0.6% | | 1.00 | 1.04 | 18.97 |
| 09-aws-keys/full | 0 | 1001.75 ± 0.1% | not timed | not timed | 490.65 ± 0.2% | 64.45 ± 0.2% | not timed | not timed | 1002.11 ± 0.2% | | 1.00 | 2.04 | 15.54 |
| 09-aws-keys/quick | 0 | 958.07 ± 0.1% | not timed | not timed | 997.76 ± 0.2% | 419.41 ± 0.6% | not timed | not timed | 958.70 ± 0.1% | | 1.00 | 0.96 | 2.28 |
| 10-bounded-repeat/letters-en | 1833 | 587.79 ± 2.1% | not timed | not timed | 516.31 ± 0.3% | 19.49 ± 0.3% | not timed | not timed | 580.12 ± 2.2% | | 1.01 | 1.14 | 30.16 |
| 10-bounded-repeat/letters-ru | 3475 | 506.14 ± 0.7% | not timed | not timed | 480.30 ± 0.3% | 21.99 ± 9.1% | not timed | not timed | 507.64 ± 0.9% | | 1.00 | 1.05 | 23.02 |
| 10-bounded-repeat/context | 53 | 107.01 ± 2.1% | not timed | not timed | 66.04 ± 0.8% | 19.80 ± 0.3% | not timed | not timed | 107.68 ± 1.8% | | 0.99 | 1.62 | 5.41 |
| 10-bounded-repeat/capitals | 11 | 635.39 ± 8.3% | not timed | not timed | 618.52 ± 0.0% | 35.46 ± 0.0% | not timed | not timed | 636.91 ± 8.3% | | 1.00 | 1.03 | 17.92 |
| 11-unstructured-to-json/extract | 600 | 90.08 ± 0.7% | not timed | not timed | 77.11 ± 0.5% | 48.96 ± 0.4% | not timed | not timed | 90.09 ± 0.5% | | 1.00 | 1.17 | 1.84 |
| 12-dictionary/single | 1 | 561.06 ± 1.8% | not timed | not timed | 560.69 ± 0.2% | 0.40 ± 0.1% | not timed | not timed | 560.34 ± 1.1% | | 1.00 | 1.00 | 1388.02 |
| 14-quadratic/1x | 100 | 22.53 ± 1.4% | not timed | not timed | 10.00 ± 0.1% | 0.98 ± 3.1% | not timed | not timed | 22.44 ± 2.3% | | 1.00 | 2.25 | 23.01 |
| 14-quadratic/2x | 200 | 20.22 ± 0.8% | not timed | not timed | 5.55 ± 0.1% | 0.53 ± 1.4% | not timed | not timed | 20.15 ± 0.5% | | 1.00 | 3.64 | 37.87 |
| 14-quadratic/10x | 1000 | 12.44 ± 0.6% | not timed | not timed | 1.21 ± 0.0% | 0.12 ± 1.5% | not timed | not timed | 12.43 ± 0.2% | | 1.00 | 10.25 | 107.69 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.10 ± 0.5% | not timed | not timed | 0.34 ± 0.9% | 0.55 ± 4.0% | not timed | not timed | 1.09 ± 1.4% | | 1.01 | 3.20 | 2.00 |
| 04-ruff-noqa/compile-real | 1 | 108.25 ± 1.4% | not timed | not timed | 13.76 ± 0.2% | 140.91 ± 1.7% | not timed | not timed | 108.23 ± 1.1% | | 1.00 | 7.86 | 0.77 |
| 05-lexer-veryl/compile-single | 1 | 14.58 ± 1.3% | not timed | not timed | 2.53 ± 0.5% | 6.48 ± 2.4% | not timed | not timed | 14.56 ± 0.4% | | 1.00 | 5.77 | 2.25 |
| 07-unicode-character-data/compile | 1 | 119.27 ± 0.9% | not timed | not timed | 26.18 ± 0.3% | 36.39 ± 19.2% | not timed | not timed | 118.81 ± 1.4% | | 1.00 | 4.56 | 3.28 |
| 09-aws-keys/compile-full | 1 | 54.41 ± 0.3% | not timed | not timed | 8.34 ± 0.8% | 23.33 ± 1.2% | not timed | not timed | 54.25 ± 1.7% | | 1.00 | 6.52 | 2.33 |
| 09-aws-keys/compile-quick | 1 | 188.33 ± 0.3% | not timed | not timed | 48.73 ± 0.4% | 132.97 ± 2.7% | not timed | not timed | 188.49 ± 0.4% | | 1.00 | 3.86 | 1.42 |
| 10-bounded-repeat/compile-context | 1 | 63.74 ± 1.3% | not timed | not timed | 11.18 ± 0.3% | 16.26 ± 3.2% | not timed | not timed | 64.10 ± 0.6% | | 0.99 | 5.70 | 3.92 |
| 10-bounded-repeat/compile-capitals | 1 | 78.99 ± 2.3% | not timed | not timed | 8.07 ± 0.5% | 23.90 ± 1.9% | not timed | not timed | 78.23 ± 1.4% | | 1.01 | 9.79 | 3.30 |
| 11-unstructured-to-json/compile | 1 | 184.30 ± 1.5% | not timed | not timed | 41.15 ± 0.2% | 68.95 ± 1.9% | not timed | not timed | 183.98 ± 1.0% | | 1.00 | 4.48 | 2.67 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.1% | not timed | not timed | 0.07 ± 0.5% | 0.09 ± 7.9% | not timed | not timed | 0.35 ± 0.5% | | 1.00 | 5.08 | 3.67 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.56 ± 4.7% | not timed | not timed | 6.55 ± 0.2% | 0.55 ± 17.0% | not timed | not timed | 7.47 ± 1.8% | | 1.01 | 1.15 | 13.83 |
| dictionary/search/english-10 | 690 | 426.92 ± 7.2% | not timed | not timed | 163.15 ± 1.6% | 0.00 ± 0.8% | not timed | not timed | 422.34 ± 8.1% | | 1.01 | 2.62 | 157433.61 |
| dictionary/search/english-15 | 15 | 559.83 ± 1.4% | not timed | not timed | 560.55 ± 0.1% | 0.37 ± 0.2% | not timed | not timed | 560.75 ± 1.2% | | 1.00 | 1.00 | 1523.00 |
| folly/awyer-inn-busted | 1 | 21097.07 ± 0.1% | not timed | not timed | 143.54 ± 0.2% | 43.67 ± 0.4% | not timed | not timed | 21174.14 ± 0.1% | | 1.00 | 146.98 | 483.12 |
| folly/literal-never-match-rare | 0 | 21084.67 ± 0.5% | not timed | not timed | 19915.04 ± 1.0% | 40929.62 ± 0.6% | not timed | not timed | 21131.73 ± 1.4% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12794.94 ± 3.4% | not timed | not timed | 19846.75 ± 0.4% | 2194.20 ± 1.0% | not timed | not timed | 12817.15 ± 2.3% | | 1.00 | 0.64 | 5.83 |
| folly/literal-never-match-tricksy | 1 | 8944.57 ± 0.2% | not timed | not timed | 4336.03 ± 1.0% | 3048.23 ± 0.3% | not timed | not timed | 8962.47 ± 0.3% | | 1.00 | 2.06 | 2.93 |
| grep/every-line | 239963 | 1306.24 ± 0.5% | not timed | not timed | 956.25 ± 1.0% | 385.28 ± 18.8% | not timed | not timed | 1309.27 ± 0.5% | | 1.00 | 1.37 | 3.39 |
| grep/long-words-ascii | 5073 | 527.38 ± 0.1% | not timed | not timed | 461.75 ± 0.2% | 45.91 ± 7.7% | not timed | not timed | 525.29 ± 0.4% | | 1.00 | 1.14 | 11.49 |
| imported/leipzig/twain | 811 | 18922.12 ± 2.5% | not timed | not timed | 19550.62 ± 1.2% | 11787.42 ± 11.8% | not timed | not timed | 18948.43 ± 1.3% | | 1.00 | 0.97 | 1.61 |
| imported/leipzig/twain-insensitive | 965 | 9598.24 ± 1.7% | not timed | not timed | 4238.69 ± 0.4% | 37.68 ± 0.3% | not timed | not timed | 9694.30 ± 2.3% | | 0.99 | 2.26 | 254.75 |
| imported/leipzig/shing | 1540 | 14312.46 ± 2.8% | not timed | not timed | 13323.13 ± 1.0% | 34.03 ± 0.1% | not timed | not timed | 14633.88 ± 4.1% | | 0.98 | 1.07 | 420.61 |
| imported/leipzig/huck-saw | 262 | 8092.17 ± 3.4% | not timed | not timed | 5581.95 ± 0.4% | 31.57 ± 0.1% | not timed | not timed | 8301.51 ± 4.4% | | 0.97 | 1.45 | 256.36 |
| imported/leipzig/word-ending-nn | 262 | 602.60 ± 0.2% | not timed | not timed | 616.32 ± 0.2% | 24.77 ± 0.5% | not timed | not timed | 603.54 ± 0.3% | | 1.00 | 0.98 | 24.32 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10112.38 ± 1.2% | not timed | not timed | 4469.05 ± 0.6% | 11.52 ± 0.1% | not timed | not timed | 10189.25 ± 3.3% | | 0.99 | 2.26 | 877.82 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7690.92 ± 21.4% | not timed | not timed | 5470.32 ± 15.5% | 16.91 ± 0.2% | not timed | not timed | 7832.55 ± 2.0% | | 0.98 | 1.41 | 454.74 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4137.87 ± 2.2% | not timed | not timed | 418.32 ± 0.7% | 11.08 ± 0.1% | not timed | not timed | 4185.18 ± 2.3% | | 0.99 | 9.89 | 373.53 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7318.63 ± 3.2% | not timed | not timed | 614.92 ± 0.1% | 11.14 ± 0.0% | not timed | not timed | 7420.39 ± 2.8% | | 0.99 | 11.90 | 657.19 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7140.97 ± 4.5% | not timed | not timed | 615.97 ± 0.0% | 9.72 ± 0.0% | not timed | not timed | 7156.01 ± 4.5% | | 1.00 | 11.59 | 735.01 |
| imported/leipzig/tom-river | 2 | 6489.81 ± 2.0% | not timed | not timed | 5142.00 ± 0.3% | 30.95 ± 0.1% | not timed | not timed | 6553.79 ± 1.9% | | 0.99 | 1.26 | 209.68 |
| imported/leipzig/ing | 78424 | 602.72 ± 0.3% | not timed | not timed | 570.82 ± 0.1% | 28.10 ± 3.3% | not timed | not timed | 599.49 ± 1.0% | | 1.01 | 1.06 | 21.45 |
| imported/leipzig/ing-whitespace | 55248 | 1929.55 ± 1.3% | not timed | not timed | 2057.33 ± 0.4% | 20.52 ± 2.9% | not timed | not timed | 1931.07 ± 0.4% | | 1.00 | 0.94 | 94.02 |
| imported/leipzig/awyer-inn | 209 | 6297.99 ± 2.4% | not timed | not timed | 4273.72 ± 0.2% | 22.62 ± 0.0% | not timed | not timed | 6381.87 ± 1.7% | | 0.99 | 1.47 | 278.46 |
| imported/leipzig/quotes-bounded | 8886 | 2381.83 ± 1.0% | not timed | not timed | 2993.93 ± 0.6% | 38.28 ± 0.1% | not timed | not timed | 2382.85 ± 1.6% | | 1.00 | 0.80 | 62.23 |
| imported/leipzig/non-ascii-alternate | 2 | 12749.72 ± 3.0% | not timed | not timed | 5658.33 ± 0.2% | 50.78 ± 0.1% | not timed | not timed | 12960.78 ± 2.5% | | 0.98 | 2.25 | 251.06 |
| imported/leipzig/math-symbols | 69 | 1981.95 ± 3.5% | not timed | not timed | 614.08 ± 0.3% | 36.49 ± 0.6% | not timed | not timed | 1991.91 ± 0.8% | | 0.99 | 3.23 | 54.31 |
| imported/leipzig/bounded-strings-ending-z | 0 | 566.92 ± 0.2% | not timed | not timed | 617.97 ± 0.1% | 22.47 ± 0.1% | not timed | not timed | 573.70 ± 0.2% | | 0.99 | 0.92 | 25.23 |
| imported/lh3lh3-reb/uri | 17549 | 913.41 ± 0.1% | not timed | not timed | 1073.17 ± 1.0% | 28.24 ± 2.1% | not timed | not timed | 915.28 ± 0.1% | | 1.00 | 0.85 | 32.34 |
| imported/lh3lh3-reb/email | 15057 | 1319.15 ± 0.2% | not timed | not timed | 1167.41 ± 0.1% | 30.38 ± 3.1% | not timed | not timed | 1324.40 ± 0.2% | | 1.00 | 1.13 | 43.43 |
| imported/lh3lh3-reb/date | 668 | 1098.82 ± 0.3% | not timed | not timed | 1040.08 ± 0.2% | 51.42 ± 3.7% | not timed | not timed | 1102.94 ± 0.1% | | 1.00 | 1.06 | 21.37 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 657.71 ± 0.2% | not timed | not timed | 424.44 ± 0.0% | 15.80 ± 1.4% | not timed | not timed | 658.13 ± 0.1% | | 1.00 | 1.55 | 41.62 |
| imported/mariomka/email | 92 | 23551.68 ± 1.8% | not timed | not timed | 29631.54 ± 1.0% | 32.80 ± 0.1% | not timed | not timed | 23554.69 ± 1.7% | | 1.00 | 0.79 | 718.12 |
| imported/mariomka/uri | 5301 | 5578.66 ± 0.9% | not timed | not timed | 6100.44 ± 0.4% | 32.57 ± 1.0% | not timed | not timed | 5607.65 ± 1.1% | | 0.99 | 0.91 | 171.27 |
| imported/mariomka/ip | 5 | 2569.39 ± 2.6% | not timed | not timed | 2958.07 ± 0.4% | 21.00 ± 0.4% | not timed | not timed | 2571.54 ± 3.4% | | 1.00 | 0.87 | 122.35 |
| imported/rsc/no-exponential | 0 | 601.22 ± 0.2% | not timed | not timed | 319.52 ± 0.1% | 23.74 ± 0.3% | not timed | not timed | 607.85 ± 0.1% | | 0.99 | 1.88 | 25.33 |
| imported/rsc/literal | 1 | 2122.94 ± 11.4% | not timed | not timed | 1644.67 ± 5.8% | 214.11 ± 14.4% | not timed | not timed | 2379.89 ± 12.9% | | 0.89 | 1.29 | 9.92 |
| imported/rsc/not-literal | 2 | 876.19 ± 0.3% | not timed | not timed | 733.02 ± 0.4% | 44.54 ± 0.5% | not timed | not timed | 876.55 ± 9.0% | | 1.00 | 1.20 | 19.67 |
| imported/rsc/match-class | 1 | 1720.32 ± 3.2% | not timed | not timed | 1665.40 ± 0.3% | 58.47 ± 14.0% | not timed | not timed | 1720.25 ± 0.3% | | 1.00 | 1.03 | 29.42 |
| imported/rsc/match-class-in-range | 1 | 1726.08 ± 0.2% | not timed | not timed | 2322.84 ± 8.0% | 59.63 ± 0.3% | not timed | not timed | 1719.78 ± 0.4% | | 1.00 | 0.74 | 28.95 |
| imported/rsc/match-class-unicode | 1 | 552.73 ± 0.6% | not timed | not timed | 516.03 ± 0.0% | 72.18 ± 9.6% | not timed | not timed | 549.37 ± 0.8% | | 1.01 | 1.07 | 7.66 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1443.86 ± 0.1% | not timed | not timed | 938.76 ± 0.1% | 230.06 ± 0.3% | not timed | not timed | 1447.58 ± 0.1% | | 1.00 | 1.54 | 6.28 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21618.02 ± 0.1% | not timed | not timed | 14218.20 ± 0.1% | 3450.94 ± 0.7% | not timed | not timed | 21738.89 ± 0.1% | | 0.99 | 1.52 | 6.26 |
| imported/rsc/anchored-literal-short-match | 4 | 714.10 ± 1.7% | not timed | not timed | 482.51 ± 0.5% | 82.89 ± 10.8% | not timed | not timed | 719.26 ± 1.5% | | 0.99 | 1.48 | 8.61 |
| imported/rsc/anchored-literal-long-match | 4 | 10662.37 ± 0.6% | not timed | not timed | 7267.44 ± 0.1% | 1225.87 ± 5.5% | not timed | not timed | 10800.56 ± 0.5% | | 0.99 | 1.47 | 8.70 |
| imported/rsc/one-pass-short | 17 | 429.91 ± 1.9% | not timed | not timed | 215.79 ± 0.2% | 29.93 ± 13.3% | not timed | not timed | 424.91 ± 2.9% | | 1.01 | 1.99 | 14.37 |
| imported/rsc/one-pass-short-not | 17 | 280.91 ± 8.8% | not timed | not timed | 223.59 ± 0.1% | 31.36 ± 12.8% | not timed | not timed | 281.05 ± 2.2% | | 1.00 | 1.26 | 8.96 |
| imported/rsc/one-pass-long-prefix | 26 | 377.27 ± 2.6% | not timed | not timed | 285.50 ± 0.4% | 95.17 ± 13.4% | not timed | not timed | 387.14 ± 1.5% | | 0.97 | 1.32 | 3.96 |
| imported/rsc/one-pass-long-prefix-not | 26 | 382.61 ± 2.1% | not timed | not timed | 288.69 ± 0.2% | 65.92 ± 19.5% | not timed | not timed | 383.13 ± 2.1% | | 1.00 | 1.33 | 5.80 |
| imported/rsc/long-needle1 | 31 | 21861.43 ± 0.1% | not timed | not timed | 20119.78 ± 0.1% | 3.75 ± 0.3% | not timed | not timed | 21913.65 ± 0.2% | | 1.00 | 1.09 | 5824.58 |
| imported/rsc/long-needle2 | 31 | 22081.22 ± 0.2% | not timed | not timed | 216.22 ± 0.2% | 3.75 ± 0.1% | not timed | not timed | 22089.62 ± 0.3% | | 1.00 | 102.13 | 5883.70 |
| imported/rsc/easy0-32 | 26 | 1407.03 ± 0.9% | not timed | not timed | 1515.16 ± 1.3% | 146.35 ± 19.4% | not timed | not timed | 1403.72 ± 2.5% | | 1.00 | 0.93 | 9.61 |
| imported/rsc/easy0-1k | 26 | 12920.82 ± 1.6% | not timed | not timed | 12428.72 ± 0.6% | 2287.32 ± 19.0% | not timed | not timed | 12923.21 ± 0.6% | | 1.00 | 1.04 | 5.65 |
| imported/rsc/easy0-32k | 26 | 22700.72 ± 0.2% | not timed | not timed | 20359.96 ± 0.1% | 18731.59 ± 0.2% | not timed | not timed | 22702.36 ± 0.1% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 20687.58 ± 6.8% | not timed | not timed | 19331.62 ± 3.8% | 31925.70 ± 19.8% | not timed | not timed | 20899.12 ± 5.8% | | 0.99 | 1.07 | 0.65 |
| imported/rsc/easy1-32 | 19 | 812.77 ± 2.7% | not timed | not timed | 623.56 ± 0.2% | 127.04 ± 16.9% | not timed | not timed | 814.20 ± 2.3% | | 1.00 | 1.30 | 6.40 |
| imported/rsc/easy1-1k | 19 | 16627.68 ± 3.0% | not timed | not timed | 12817.62 ± 0.1% | 2435.53 ± 15.7% | not timed | not timed | 16676.36 ± 0.3% | | 1.00 | 1.30 | 6.83 |
| imported/rsc/easy1-32k | 19 | 522791.97 ± 2.6% | not timed | not timed | 406190.67 ± 0.1% | 20359.85 ± 28.7% | not timed | not timed | 523213.31 ± 0.1% | | 1.00 | 1.29 | 25.68 |
| imported/rsc/easy1-1mb | 19 | 16784550.15 ± 0.1% | not timed | not timed | 12671665.06 ± 0.2% | 37700.75 ± 4.1% | not timed | not timed | 16770984.57 ± 0.1% | | 1.00 | 1.32 | 445.20 |
| imported/rsc/medium-32 | 27 | 776.51 ± 2.6% | not timed | not timed | 624.72 ± 0.3% | 69.84 ± 9.9% | not timed | not timed | 789.21 ± 0.2% | | 0.98 | 1.24 | 11.12 |
| imported/rsc/medium-1k | 27 | 13858.36 ± 0.6% | not timed | not timed | 11093.54 ± 0.2% | 72.13 ± 0.1% | not timed | not timed | 14052.28 ± 0.1% | | 0.99 | 1.25 | 192.13 |
| imported/rsc/medium-32k | 27 | 432813.42 ± 0.5% | not timed | not timed | 344156.65 ± 0.2% | 48.78 ± 0.2% | not timed | not timed | 438688.53 ± 0.1% | | 0.99 | 1.26 | 8872.53 |
| imported/rsc/medium-1mb | 27 | 13858156.42 ± 0.6% | not timed | not timed | 11229462.56 ± 0.3% | 48.89 ± 0.1% | not timed | not timed | 14032434.45 ± 0.1% | | 0.99 | 1.23 | 283455.32 |
| imported/rsc/hard-32 | 58 | 422.94 ± 2.0% | not timed | not timed | 361.88 ± 0.1% | 49.38 ± 7.2% | not timed | not timed | 424.63 ± 0.3% | | 1.00 | 1.17 | 8.56 |
| imported/rsc/hard-1k | 27 | 13517.39 ± 0.9% | not timed | not timed | 11650.95 ± 0.3% | 40.65 ± 0.1% | not timed | not timed | 13703.11 ± 0.2% | | 0.99 | 1.16 | 332.52 |
| imported/rsc/hard-32k | 27 | 421659.02 ± 0.3% | not timed | not timed | 359254.58 ± 0.3% | 29.28 ± 0.1% | not timed | not timed | 427729.95 ± 0.2% | | 0.99 | 1.17 | 14402.94 |
| imported/rsc/hard-1mb | 51 | 8430646.94 ± 0.3% | not timed | not timed | 7171361.20 ± 0.2% | 29.38 ± 0.1% | not timed | not timed | 8292352.43 ± 0.1% | | 1.02 | 1.18 | 286912.61 |
| imported/rsc/reallyhard0-32 | 58 | 268.16 ± 0.2% | not timed | not timed | 223.78 ± 0.1% | 49.04 ± 11.9% | not timed | not timed | 268.22 ± 0.1% | | 1.00 | 1.20 | 5.47 |
| imported/rsc/reallyhard0-1k | 27 | 586.19 ± 0.8% | not timed | not timed | 584.79 ± 0.1% | 40.84 ± 0.1% | not timed | not timed | 582.37 ± 1.0% | | 1.01 | 1.00 | 14.35 |
| imported/rsc/reallyhard0-32k | 27 | 603.95 ± 0.6% | not timed | not timed | 613.56 ± 0.1% | 29.36 ± 0.1% | not timed | not timed | 598.93 ± 0.2% | | 1.01 | 0.98 | 20.57 |
| imported/rsc/reallyhard0-1mb | 51 | 573.69 ± 0.7% | not timed | not timed | 612.30 ± 0.2% | 29.42 ± 0.1% | not timed | not timed | 560.83 ± 0.4% | | 1.02 | 0.94 | 19.50 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.65 ± 1.9% | not timed | not timed | 196.53 ± 0.1% | 59.86 ± 12.2% | not timed | not timed | 291.49 ± 1.9% | | 1.00 | 1.48 | 4.87 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6901.85 ± 0.1% | not timed | not timed | 5910.91 ± 0.2% | 34.11 ± 4.5% | not timed | not timed | 6923.22 ± 0.0% | | 1.00 | 1.17 | 202.32 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21791.17 ± 0.1% | not timed | not timed | 19204.57 ± 0.1% | 25.00 ± 1.0% | not timed | not timed | 21856.94 ± 0.0% | | 1.00 | 1.13 | 871.80 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21427.10 ± 1.3% | not timed | not timed | 19645.83 ± 0.6% | 24.94 ± 0.6% | not timed | not timed | 21396.25 ± 0.3% | | 1.00 | 1.09 | 859.08 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.02 ± 1.9% | not timed | not timed | 212.55 ± 0.4% | 60.82 ± 13.9% | not timed | not timed | 285.14 ± 2.0% | | 1.00 | 1.34 | 4.69 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5874.77 ± 0.1% | not timed | not timed | 6123.28 ± 0.3% | 33.52 ± 3.1% | not timed | not timed | 5881.79 ± 0.1% | | 1.00 | 0.96 | 175.28 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21158.11 ± 0.1% | not timed | not timed | 19290.86 ± 0.1% | 25.03 ± 1.8% | not timed | not timed | 21167.02 ± 0.1% | | 1.00 | 1.10 | 845.47 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21216.47 ± 0.7% | not timed | not timed | 19541.21 ± 0.8% | 25.20 ± 0.2% | not timed | not timed | 21275.00 ± 0.9% | | 1.00 | 1.09 | 841.90 |
| imported/sherlock/name-sherlock | 776 | 19291.28 ± 2.1% | not timed | not timed | 18273.02 ± 0.3% | 10032.36 ± 25.0% | not timed | not timed | 19255.30 ± 1.6% | | 1.00 | 1.06 | 1.92 |
| imported/sherlock/name-holmes | 2766 | 14439.64 ± 2.0% | not timed | not timed | 15402.77 ± 0.7% | 3089.36 ± 18.8% | not timed | not timed | 14589.30 ± 1.6% | | 0.99 | 0.94 | 4.67 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19194.23 ± 1.6% | not timed | not timed | 18208.00 ± 0.7% | 8040.35 ± 20.5% | not timed | not timed | 19253.00 ± 2.0% | | 1.00 | 1.05 | 2.39 |
| imported/sherlock/name-sherlock-casei | 816 | 15183.49 ± 0.6% | not timed | not timed | 4005.82 ± 0.1% | 32.50 ± 0.5% | not timed | not timed | 15196.30 ± 0.3% | | 1.00 | 3.79 | 467.12 |
| imported/sherlock/name-holmes-casei | 2802 | 9210.89 ± 5.0% | not timed | not timed | 3306.64 ± 0.3% | 37.41 ± 0.1% | not timed | not timed | 9260.90 ± 5.2% | | 0.99 | 2.79 | 246.21 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12151.35 ± 0.6% | not timed | not timed | 3938.70 ± 0.2% | 32.51 ± 0.2% | not timed | not timed | 12171.50 ± 0.3% | | 1.00 | 3.09 | 373.82 |
| imported/sherlock/name-whitespace | 1461 | 14993.94 ± 7.3% | not timed | not timed | 14295.61 ± 0.3% | 7113.75 ± 36.0% | not timed | not timed | 15015.04 ± 5.0% | | 1.00 | 1.05 | 2.11 |
| imported/sherlock/name-alt1 | 1142 | 11523.37 ± 0.3% | not timed | not timed | 16072.19 ± 0.9% | 4089.08 ± 19.3% | not timed | not timed | 11532.93 ± 3.3% | | 1.00 | 0.72 | 2.82 |
| imported/sherlock/name-alt2 | 3542 | 8818.45 ± 0.3% | not timed | not timed | 3818.36 ± 0.2% | 31.23 ± 0.2% | not timed | not timed | 8825.26 ± 0.3% | | 1.00 | 2.31 | 282.33 |
| imported/sherlock/name-alt3 | 4507 | 5538.79 ± 0.5% | not timed | not timed | 3619.51 ± 0.1% | 9.97 ± 0.8% | not timed | not timed | 5543.05 ± 0.4% | | 1.00 | 1.53 | 555.74 |
| imported/sherlock/name-alt3-casei | 4593 | 1518.54 ± 2.8% | not timed | not timed | 286.20 ± 0.3% | 6.44 ± 0.2% | not timed | not timed | 1523.41 ± 0.6% | | 1.00 | 5.31 | 235.97 |
| imported/sherlock/name-alt4 | 3686 | 6359.12 ± 0.4% | not timed | not timed | 3784.79 ± 0.2% | 31.30 ± 0.2% | not timed | not timed | 6370.10 ± 0.2% | | 1.00 | 1.68 | 203.15 |
| imported/sherlock/name-alt4-casei | 4254 | 2793.31 ± 2.9% | not timed | not timed | 2582.78 ± 0.1% | 19.82 ± 0.2% | not timed | not timed | 2801.65 ± 1.6% | | 1.00 | 1.08 | 140.95 |
| imported/sherlock/name-alt5 | 4028 | 6338.83 ± 0.3% | not timed | not timed | 3736.10 ± 0.1% | 21.85 ± 0.1% | not timed | not timed | 6339.80 ± 0.3% | | 1.00 | 1.70 | 290.13 |
| imported/sherlock/name-alt5-casei | 4104 | 3485.01 ± 2.1% | not timed | not timed | 2218.83 ± 0.1% | 14.32 ± 0.2% | not timed | not timed | 3499.47 ± 1.2% | | 1.00 | 1.57 | 243.41 |
| imported/sherlock/no-match-uncommon | 0 | 21152.39 ± 3.6% | not timed | not timed | 19179.25 ± 2.3% | 34623.77 ± 2.6% | not timed | not timed | 21218.36 ± 3.4% | | 1.00 | 1.10 | 0.61 |
| imported/sherlock/no-match-common | 0 | 19047.56 ± 1.1% | not timed | not timed | 19227.27 ± 0.9% | 1236.34 ± 1.3% | not timed | not timed | 19074.05 ± 0.3% | | 1.00 | 0.99 | 15.41 |
| imported/sherlock/no-match-really-common | 0 | 15071.95 ± 0.6% | not timed | not timed | 18495.45 ± 0.9% | 1236.43 ± 1.0% | not timed | not timed | 15126.89 ± 0.5% | | 1.00 | 0.81 | 12.19 |
| imported/sherlock/the-lower | 21654 | 2228.09 ± 0.9% | not timed | not timed | 2345.18 ± 0.5% | 236.33 ± 15.2% | not timed | not timed | 2235.82 ± 1.3% | | 1.00 | 0.95 | 9.43 |
| imported/sherlock/the-upper | 2223 | 11930.07 ± 1.9% | not timed | not timed | 13463.89 ± 0.3% | 2651.53 ± 3.5% | not timed | not timed | 12087.69 ± 2.0% | | 0.99 | 0.89 | 4.50 |
| imported/sherlock/the-casei | 23961 | 1921.38 ± 1.0% | not timed | not timed | 1307.07 ± 0.6% | 34.23 ± 22.8% | not timed | not timed | 1926.86 ± 0.5% | | 1.00 | 1.47 | 56.12 |
| imported/sherlock/everything-greedy | 581881 | 279.27 ± 0.9% | not timed | not timed | 165.89 ± 0.2% | 29.00 ± 33.6% | not timed | not timed | 279.10 ± 0.3% | | 1.00 | 1.68 | 9.63 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.88 ± 0.2% | not timed | not timed | 213.63 ± 0.2% | 33.04 ± 0.2% | not timed | not timed | 490.69 ± 0.2% | | 1.00 | 2.30 | 14.89 |
| imported/sherlock/letters | 447175 | 60.06 ± 0.6% | not timed | not timed | 32.97 ± 0.2% | 6.70 ± 22.3% | not timed | not timed | 59.93 ± 0.5% | | 1.00 | 1.82 | 8.97 |
| imported/sherlock/letters-upper | 14180 | 442.68 ± 1.1% | not timed | not timed | 371.62 ± 0.2% | 29.67 ± 24.5% | not timed | not timed | 444.46 ± 0.3% | | 1.00 | 1.19 | 14.92 |
| imported/sherlock/letters-lower | 432995 | 60.93 ± 0.4% | not timed | not timed | 33.80 ± 0.1% | 5.79 ± 17.7% | not timed | not timed | 61.17 ± 0.3% | | 1.00 | 1.80 | 10.53 |
| imported/sherlock/words | 447639 | 112.73 ± 3.4% | not timed | not timed | 82.91 ± 0.2% | 13.54 ± 3.5% | not timed | not timed | 112.94 ± 0.8% | | 1.00 | 1.36 | 8.33 |
| imported/sherlock/before-holmes | 4073 | 10243.25 ± 0.5% | not timed | not timed | 8459.06 ± 0.2% | 24.06 ± 1.3% | not timed | not timed | 10240.73 ± 0.6% | | 1.00 | 1.21 | 425.69 |
| imported/sherlock/before-after-holmes | 2593 | 9641.83 ± 0.7% | not timed | not timed | 9490.52 ± 0.5% | 23.57 ± 2.1% | not timed | not timed | 9666.63 ± 0.6% | | 1.00 | 1.02 | 409.15 |
| imported/sherlock/holmes-cochar-watson | 150 | 5218.42 ± 0.1% | not timed | not timed | 3419.40 ± 0.2% | 30.95 ± 0.2% | not timed | not timed | 5228.22 ± 0.4% | | 1.00 | 1.53 | 168.62 |
| imported/sherlock/holmes-coword-watson | 14309 | 1270.09 ± 4.0% | not timed | not timed | 1122.15 ± 0.1% | 6.75 ± 0.3% | not timed | not timed | 1272.92 ± 2.1% | | 1.00 | 1.13 | 188.29 |
| imported/sherlock/quotes | 14437 | 1452.12 ± 0.3% | not timed | not timed | 1759.32 ± 0.6% | 35.10 ± 0.2% | not timed | not timed | 1456.06 ± 0.5% | | 1.00 | 0.83 | 41.37 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 16897.56 ± 0.3% | not timed | not timed | 15866.00 ± 0.5% | 36.75 ± 0.5% | not timed | not timed | 16908.92 ± 0.3% | | 1.00 | 1.07 | 459.75 |
| imported/sherlock/word-ending-n | 35297 | 471.36 ± 0.3% | not timed | not timed | 410.00 ± 0.1% | 23.60 ± 21.0% | not timed | not timed | 472.67 ± 2.1% | | 1.00 | 1.15 | 19.97 |
| imported/sherlock/repeated-class-negation | 2130 | 12161.27 ± 1.0% | not timed | not timed | 10735.54 ± 0.2% | 11.57 ± 0.1% | not timed | not timed | 12199.67 ± 0.8% | | 1.00 | 1.13 | 1051.01 |
| imported/sherlock/ing-suffix | 20547 | 560.87 ± 0.6% | not timed | not timed | 514.57 ± 0.1% | 28.89 ± 0.1% | not timed | not timed | 559.25 ± 0.4% | | 1.00 | 1.09 | 19.41 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1656.82 ± 0.4% | not timed | not timed | 2090.35 ± 0.4% | 20.55 ± 0.3% | not timed | not timed | 1656.82 ± 0.1% | | 1.00 | 0.79 | 80.61 |
| opt/accelerate/whole-line | 239963 | 458.44 ± 0.4% | not timed | not timed | 372.66 ± 0.3% | 92.48 ± 13.6% | not timed | not timed | 457.16 ± 0.1% | | 1.00 | 1.23 | 4.96 |
| opt/accelerate/non-dna | 16745 | 427.48 ± 0.6% | not timed | not timed | 397.95 ± 0.0% | 29.47 ± 59.1% | not timed | not timed | 429.74 ± 2.6% | | 0.99 | 1.07 | 14.50 |
| opt/backtrack/words-english | 40536 | 130.90 ± 1.7% | not timed | not timed | 94.73 ± 0.2% | 19.92 ± 7.4% | not timed | not timed | 131.20 ± 2.3% | | 1.00 | 1.38 | 6.57 |
| opt/fixed-length/too-small-ascii | 0 | 1327.74 ± 0.7% | not timed | not timed | 679.02 ± 1.8% | 80.28 ± 0.4% | not timed | not timed | 1341.85 ± 0.8% | | 0.99 | 1.96 | 16.54 |
| opt/fixed-length/too-big-ascii | 0 | 10513.64 ± 1.0% | not timed | not timed | 5740.00 ± 0.1% | 127.02 ± 0.8% | not timed | not timed | 10409.05 ± 0.2% | | 1.01 | 1.83 | 82.77 |
| opt/fixed-length/go33484-1 | 0 | 2012476.72 ± 0.3% | not timed | not timed | 1101006.32 ± 0.2% | 61360.97 ± 0.4% | not timed | not timed | 2004098.62 ± 0.3% | | 1.00 | 1.83 | 32.80 |
| opt/fixed-length/go33484-2 | 0 | 2011348.05 ± 0.2% | not timed | not timed | 1107765.71 ± 0.3% | 33485.06 ± 0.5% | not timed | not timed | 2005763.82 ± 0.3% | | 1.00 | 1.82 | 60.07 |
| opt/fixed-length/go33484-3 | 0 | 201249.55 ± 1.0% | not timed | not timed | 109184.94 ± 0.2% | 765.44 ± 0.4% | not timed | not timed | 200272.26 ± 1.2% | | 1.00 | 1.84 | 262.92 |
| opt/literal-alt/one-pattern | 1 | 561.11 ± 1.6% | not timed | not timed | 544.49 ± 0.2% | 0.40 ± 0.2% | not timed | not timed | 558.80 ± 1.8% | | 1.00 | 1.03 | 1403.95 |
| opt/onepass/fn-predicate | 916 | 371.87 ± 0.8% | not timed | not timed | 337.47 ± 1.1% | 201.48 ± 12.2% | not timed | not timed | 374.74 ± 0.8% | | 0.99 | 1.10 | 1.85 |
| opt/onepass/first-three-words-english | 35128 | 181.65 ± 10.8% | not timed | not timed | 203.17 ± 0.2% | 82.06 ± 12.6% | not timed | not timed | 184.21 ± 1.4% | | 0.99 | 0.89 | 2.21 |
| opt/prefilter/literal-english | 1 | 19547.84 ± 0.4% | not timed | not timed | 19946.18 ± 0.7% | 17652.91 ± 0.6% | not timed | not timed | 19536.19 ± 0.5% | | 1.00 | 0.98 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13550.51 ± 0.2% | not timed | not timed | 4319.12 ± 0.1% | 32.54 ± 0.1% | not timed | not timed | 13555.82 ± 0.3% | | 1.00 | 3.14 | 416.40 |
| opt/prefilter/literal-russian | 1 | 21018.90 ± 0.2% | not timed | not timed | 19610.06 ± 0.8% | 3324.38 ± 0.4% | not timed | not timed | 21006.86 ± 0.7% | | 1.00 | 1.07 | 6.32 |
| opt/prefilter/literal-casei-russian | 1 | 8566.68 ± 0.5% | not timed | not timed | 3898.17 ± 0.1% | 31.64 ± 0.3% | not timed | not timed | 8551.89 ± 0.8% | | 1.00 | 2.20 | 270.74 |
| opt/prefilter/rust-functions | 948 | 6817.30 ± 0.1% | not timed | not timed | 8953.10 ± 0.5% | 1859.38 ± 0.8% | not timed | not timed | 6815.21 ± 0.4% | | 1.00 | 0.76 | 3.67 |
| opt/reverse-anchored/word-end | 1 | 29584152.19 ± 0.1% | not timed | not timed | 20723445.17 ± 0.5% | 50.05 ± 0.2% | not timed | not timed | 29554609.14 ± 0.0% | | 1.00 | 1.43 | 591137.28 |
| opt/reverse-inner/holmes | 2593 | 9637.29 ± 1.1% | not timed | not timed | 9201.26 ± 0.4% | 23.93 ± 1.7% | not timed | not timed | 9647.30 ± 1.0% | | 1.00 | 1.05 | 402.73 |
| opt/reverse-inner/email | 47 | 35706.51 ± 2.3% | not timed | not timed | 44963.56 ± 0.6% | 32.43 ± 0.1% | not timed | not timed | 35760.51 ± 2.7% | | 1.00 | 0.79 | 1101.15 |
| opt/reverse-inner/factored-prefix | 3542 | 593.71 ± 0.8% | not timed | not timed | 595.90 ± 0.1% | 12.51 ± 0.2% | not timed | not timed | 592.79 ± 0.4% | | 1.00 | 1.00 | 47.44 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20376.14 ± 0.2% | not timed | not timed | 612.83 ± 0.2% | 74.63 ± 0.1% | not timed | not timed | 20617.50 ± 0.1% | | 0.99 | 33.25 | 273.04 |
| opt/reverse-inner/no-quadratic-forward | 0 | 675.03 ± 5.0% | not timed | not timed | 288.22 ± 0.3% | 24.88 ± 3.2% | not timed | not timed | 664.24 ± 4.8% | | 1.02 | 2.34 | 27.13 |
| opt/reverse-suffix/holmes | 4073 | 10251.12 ± 0.4% | not timed | not timed | 8457.19 ± 0.3% | 23.86 ± 1.7% | not timed | not timed | 10237.87 ± 0.4% | | 1.00 | 1.21 | 429.55 |
| opt/reverse-suffix/no-quadratic | 0 | 20463.40 ± 0.1% | not timed | not timed | 616.55 ± 0.8% | 75.06 ± 0.2% | not timed | not timed | 20615.08 ± 0.1% | | 0.99 | 33.19 | 272.63 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 161.07 ± 8.0% | not timed | not timed | 132.66 ± 0.1% | 13.57 ± 15.3% | not timed | not timed | 160.75 ± 3.0% | | 1.00 | 1.21 | 11.87 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 160.46 ± 3.3% | not timed | not timed | 130.14 ± 0.3% | 13.13 ± 14.2% | not timed | not timed | 161.83 ± 0.1% | | 0.99 | 1.23 | 12.22 |
| reported/i1095-word-repetition/unicode-search | 512 | 200.69 ± 22.4% | not timed | not timed | 0.55 ± 0.4% | 110.76 ± 0.8% | not timed | not timed | 204.23 ± 20.7% | | 0.98 | 364.98 | 1.81 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.14 ± 0.2% | not timed | not timed | 291.86 ± 0.2% | 100.25 ± 6.5% | not timed | not timed | 322.04 ± 2.9% | | 1.00 | 1.10 | 3.20 |
| reported/i13-subset-regex/original-ascii | 4094 | 10176.69 ± 1.0% | not timed | not timed | 4485.61 ± 0.4% | 11.52 ± 0.1% | not timed | not timed | 10248.56 ± 1.5% | | 0.99 | 2.27 | 883.59 |
| reported/i13-subset-regex/original-unicode | 4094 | 10174.77 ± 0.8% | not timed | not timed | 251.76 ± 3.1% | 11.51 ± 0.1% | not timed | not timed | 10181.60 ± 1.3% | | 1.00 | 40.41 | 883.80 |
| reported/i13-subset-regex/big-ascii | 1955 | 9656.82 ± 2.7% | not timed | not timed | 67.66 ± 3.5% | 9.77 ± 0.1% | not timed | not timed | 9654.03 ± 2.4% | | 1.00 | 142.74 | 988.75 |
| reported/i13-subset-regex/big-unicode | 1955 | 9666.59 ± 2.3% | not timed | not timed | 12.21 ± 54.9% | 9.86 ± 0.2% | not timed | not timed | 9694.76 ± 2.4% | | 1.00 | 791.85 | 980.71 |
| reported/i13-subset-regex/huge-ascii | 55 | 9230.43 ± 2.2% | not timed | not timed | 11.03 ± 0.1% | 8.76 ± 0.1% | not timed | not timed | 9243.04 ± 2.5% | | 1.00 | 836.55 | 1054.23 |
| reported/i13-subset-regex/huge-unicode | 55 | 9192.84 ± 2.9% | not timed | not timed | 10.98 ± 0.4% | 8.75 ± 0.2% | not timed | not timed | 9254.22 ± 2.7% | | 0.99 | 836.99 | 1050.81 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.1% | not timed | not timed | 11.08 ± 0.1% | 8.70 ± 1.0% | not timed | not timed | 5.84 ± 0.1% | | 1.01 | 0.53 | 0.68 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.87 ± 0.0% | not timed | not timed | 10.99 ± 0.3% | 8.74 ± 0.2% | not timed | not timed | 5.83 ± 0.1% | | 1.01 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 481.19 ± 0.3% | not timed | not timed | 104.38 ± 0.3% | 6.41 ± 0.1% | not timed | not timed | 480.52 ± 0.4% | | 1.00 | 4.61 | 75.05 |
| reported/i787-keywords/opt-ascii | 5674 | 481.37 ± 0.2% | not timed | not timed | 274.74 ± 0.2% | 10.35 ± 0.2% | not timed | not timed | 482.03 ± 0.5% | | 1.00 | 1.75 | 46.50 |
| slow/quadratic-regex-1x | 100 | 7.17 ± 0.2% | not timed | not timed | 4.96 ± 0.2% | 0.05 ± 0.1% | not timed | not timed | 7.10 ± 0.1% | | 1.01 | 1.45 | 145.35 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.3% | not timed | not timed | 2.75 ± 0.2% | 0.01 ± 0.4% | not timed | not timed | 3.42 ± 0.1% | | 1.01 | 1.25 | 269.66 |
| slow/quadratic-haystack-1x | 100 | 22.58 ± 6.5% | not timed | not timed | 10.06 ± 0.1% | 1.01 ± 13.3% | not timed | not timed | 22.55 ± 2.3% | | 1.00 | 2.24 | 22.24 |
| slow/quadratic-haystack-2x | 200 | 20.16 ± 0.5% | not timed | not timed | 5.54 ± 0.2% | 0.55 ± 0.8% | not timed | not timed | 20.09 ± 7.3% | | 1.00 | 3.64 | 36.94 |
| unicode/codepoints/any-one | 1112064 | 292.21 ± 1.4% | not timed | not timed | 176.84 ± 0.2% | 18.42 ± 5.0% | not timed | not timed | 291.01 ± 0.6% | | 1.00 | 1.65 | 15.86 |
| unicode/codepoints/any-all | 4382592 | 291.43 ± 0.6% | not timed | not timed | 247.20 ± 0.3% | 117.31 ± 0.3% | not timed | not timed | 291.48 ± 0.2% | | 1.00 | 1.18 | 2.48 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.77 ± 1.4% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.52 ± 0.4% | not timed | not timed | 615.47 ± 0.3% | 135.58 ± 0.1% | not timed | not timed | 603.90 ± 0.5% | | 1.00 | 0.98 | 4.45 |
| unicode/overlapping-words/ascii | 6156 | 45.09 ± 0.2% | not timed | not timed | 39.06 ± 0.2% | 3.94 ± 1.1% | not timed | not timed | 45.11 ± 0.2% | | 1.00 | 1.15 | 11.44 |
| unicode/overlapping-words/english | 6156 | 20.06 ± 2.5% | not timed | not timed | 3.26 ± 1.0% | 2.34 ± 0.7% | not timed | not timed | 18.14 ± 0.2% | | 1.11 | 6.16 | 8.56 |
| unicode/overlapping-words/russian | 5710 | 9.92 ± 6.4% | not timed | not timed | 3.60 ± 0.2% | 6.30 ± 7.6% | not timed | not timed | 9.01 ± 0.2% | | 1.10 | 2.75 | 1.57 |
| unicode/word/boundary-any-english | 450561 | 124.02 ± 2.9% | not timed | not timed | 82.75 ± 0.2% | 12.04 ± 17.1% | not timed | not timed | 125.79 ± 0.2% | | 0.99 | 1.50 | 10.30 |
| unicode/word/boundary-long-english | 3466 | 607.52 ± 1.3% | not timed | not timed | 605.69 ± 0.2% | 32.52 ± 0.8% | not timed | not timed | 608.73 ± 1.4% | | 1.00 | 1.00 | 18.68 |
| unicode/word/around-holmes-english | 27 | 18296.82 ± 0.1% | not timed | not timed | 19752.49 ± 0.2% | 22.24 ± 1.2% | not timed | not timed | 18310.30 ± 0.4% | | 1.00 | 0.93 | 822.53 |
| wild/bibleref/long | 874 | 566.94 ± 0.1% | not timed | not timed | 583.81 ± 0.4% | 6.82 ± 0.3% | not timed | not timed | 565.71 ± 0.2% | | 1.00 | 0.97 | 83.17 |
| wild/bibleref/short | 30 | 27.56 ± 4.2% | not timed | not timed | 31.48 ± 0.3% | 14.20 ± 11.4% | not timed | not timed | 28.54 ± 3.9% | | 0.97 | 0.88 | 1.94 |
| wild/bibleref/line | 874 | 396.56 ± 0.3% | not timed | not timed | 218.77 ± 0.2% | 9.27 ± 0.2% | not timed | not timed | 396.79 ± 0.2% | | 1.00 | 1.81 | 42.79 |
| wild/caddy/caddy | 6 | 414.69 ± 0.1% | not timed | not timed | 242.17 ± 0.2% | 68.26 ± 12.5% | not timed | not timed | 414.03 ± 9.0% | | 1.00 | 1.71 | 6.08 |
| wild/dot-star-capture/rust-src-tools | 6 | 1056.32 ± 0.9% | not timed | not timed | 343.69 ± 0.4% | 13.40 ± 0.2% | not timed | not timed | 1055.70 ± 0.5% | | 1.00 | 3.07 | 78.85 |
| wild/ruff/noqa | 84 | 444.16 ± 0.2% | not timed | not timed | 480.13 ± 0.0% | 19.62 ± 2.2% | not timed | not timed | 445.09 ± 0.2% | | 1.00 | 0.93 | 22.64 |
| wild/ruff/unnecessary-coding-comment | 16 | 980.29 ± 0.4% | not timed | not timed | 706.73 ± 0.1% | 137.24 ± 10.8% | not timed | not timed | 979.55 ± 0.4% | | 1.00 | 1.39 | 7.14 |
| wild/ruff/string-quote-prefix | 2972 | 1411.69 ± 0.6% | not timed | not timed | 445.77 ± 0.1% | 315.07 ± 25.2% | not timed | not timed | 1412.62 ± 0.6% | | 1.00 | 3.17 | 4.48 |
| wild/ruff/space-around-operator | 1224378 | 222.73 ± 1.8% | not timed | not timed | 187.93 ± 0.1% | 18.38 ± 1.6% | not timed | not timed | 223.00 ± 1.9% | | 1.00 | 1.19 | 12.12 |
| wild/ruff/shebang | 282 | 1018.17 ± 0.4% | not timed | not timed | 332.42 ± 0.1% | 118.07 ± 15.4% | not timed | not timed | 1007.17 ± 0.5% | | 1.01 | 3.06 | 8.62 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13538.08 ± 0.2% | not timed | not timed | 13843.59 ± 0.6% | 6910.37 ± 0.4% | not timed | not timed | 13517.70 ± 0.3% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12885.39 ± 0.3% | not timed | not timed | 13547.81 ± 0.6% | 6345.64 ± 0.4% | not timed | not timed | 12884.99 ± 0.1% | | 1.00 | 0.95 | 2.03 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12685.67 ± 0.1% | not timed | not timed | 13686.62 ± 0.4% | 6579.55 ± 1.0% | not timed | not timed | 12705.05 ± 0.8% | | 1.00 | 0.93 | 1.93 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9742.02 ± 0.1% | not timed | not timed | 13626.17 ± 0.5% | 6732.51 ± 1.0% | not timed | not timed | 9742.92 ± 0.3% | | 1.00 | 0.71 | 1.45 |
| wild/url/search | 234965 | 463.66 ± 0.3% | not timed | not timed | 66.17 ± 0.8% | 2.22 ± 1.2% | not timed | not timed | 461.62 ± 0.6% | | 1.00 | 7.01 | 208.94 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 35.6% | not timed | not timed | 0.01 ± 0.9% | 0.01 ± 14.9% | not timed | not timed | 0.03 ± 63.3% | | 1.00 | 3.02 | 3.55 |
| dictionary/compile/english-15 | 1 | 0.35 ± 27.0% | not timed | not timed | 0.07 ± 0.7% | 0.11 ± 9.7% | not timed | not timed | 0.35 ± 2.0% | | 1.00 | 4.96 | 3.29 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 15.2% | not timed | not timed | 0.02 ± 0.4% | 35.65 ± 1.6% | not timed | not timed | 0.22 ± 1.5% | | 1.04 | 12.05 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 45.73 ± 21.1% | not timed | not timed | 11.53 ± 0.1% | 59.58 ± 18.7% | not timed | not timed | 46.66 ± 21.0% | | 0.98 | 3.97 | 0.77 |
| reported/i787-keywords/compile | 1 | 36.19 ± 4.8% | not timed | not timed | 2.13 ± 0.8% | 17.15 ± 36.9% | not timed | not timed | 35.92 ± 6.2% | | 1.01 | 16.96 | 2.11 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 368.69 ± 1.2% | not timed | not timed | 128.49 ± 0.3% | 568.76 ± 5.0% | not timed | not timed | 373.29 ± 1.1% | | 0.99 | 2.87 | 0.65 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.99 ± 1.7% | not timed | not timed | 4.08 ± 0.9% | 44.23 ± 14.3% | not timed | not timed | 46.14 ± 19.3% | | 1.00 | 11.27 | 1.04 |
| unicode/compile/one-letter | 53 | 6.46 ± 14.1% | not timed | not timed | 4.54 ± 0.7% | 65.78 ± 5.7% | not timed | not timed | 6.57 ± 12.1% | | 0.98 | 1.42 | 0.0982 |
| unicode/compile/fifty-letters | 1 | 1.01 ± 13.8% | not timed | not timed | 0.10 ± 0.6% | 66.71 ± 8.3% | not timed | not timed | 1.01 ± 16.1% | | 1.00 | 10.27 | 0.0151 |
| unicode/compile/fifty-letters-ascii | 1 | 224.83 ± 5.7% | not timed | not timed | 52.00 ± 0.7% | 180.49 ± 15.2% | not timed | not timed | 226.19 ± 3.2% | | 0.99 | 4.32 | 1.25 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 355.48 ± 4.1% | not timed | not timed | 47.05 ± 0.2% | 684.05 ± 31.2% | not timed | not timed | 356.77 ± 2.6% | | 1.00 | 7.55 | 0.52 |
| unicode/compile/match-every-line-ascii | 4 | 621.85 ± 4.4% | not timed | not timed | 143.94 ± 0.2% | 682.70 ± 31.6% | not timed | not timed | 629.97 ± 12.5% | | 0.99 | 4.32 | 0.91 |
| unicode/compile/negated-class-matches-codepoint | 1 | 304.20 ± 3.8% | not timed | not timed | 49.65 ± 0.7% | 1235.98 ± 2.4% | not timed | not timed | 314.04 ± 4.3% | | 0.97 | 6.13 | 0.25 |
| wild/bibleref/compile | 3 | 5.74 ± 15.6% | not timed | not timed | 1.91 ± 0.8% | 31.72 ± 11.0% | not timed | not timed | 5.80 ± 16.2% | | 0.99 | 3.01 | 0.18 |
| wild/url/compile | 1 | 0.54 ± 15.0% | not timed | not timed | 0.14 ± 0.6% | 0.46 ± 34.5% | not timed | not timed | 0.55 ± 14.6% | | 0.99 | 3.77 | 1.18 |

