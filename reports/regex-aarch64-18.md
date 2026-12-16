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
| literal: a word | 217 | 19157.42 ± 4.4% | 10616.62 ± 0.5% | 28.85 ± 0.3% | 17983.75 ± 1.9% | 8982.49 ± 7.6% | 17.33 ± 0.3% | 85.76 ± 0.6% | 19119.42 ± 3.5% | 1.80 | 1.00 | 1.07 | 2.13 |
| literal: a word that is not there | 0 | 20986.31 ± 2.8% | 9681.21 ± 0.5% | 28.86 ± 0.2% | 19417.28 ± 3.4% | 27930.49 ± 2.4% | 17.09 ± 0.2% | 81.91 ± 0.3% | 20851.78 ± 2.1% | 2.17 | 1.01 | 1.08 | 0.75 |
| literal: one of four words | 661 | 6406.82 ± 0.3% | 1775.04 ± 0.4% | 15.53 ± 0.6% | 3943.57 ± 0.5% | 21.88 ± 0.3% | 5.42 ± 0.2% | 6.78 ± 0.3% | 6424.63 ± 0.3% | 3.61 | 1.00 | 1.62 | 292.75 |
| literal: a word in any case | 217 | 14144.78 ± 0.5% | 1903.55 ± 0.3% | 21.69 ± 0.3% | 3965.50 ± 0.3% | 37.88 ± 0.6% | refused | differs | 14167.60 ± 0.8% | 7.43 | 1.00 | 3.57 | 373.42 |
| literal: an href attribute | 33 | 15286.26 ± 1.0% | 610.16 ± 0.3% | 26.89 ± 0.2% | 16593.57 ± 2.0% | 2244.52 ± 6.7% | 13.03 ± 0.6% | 75.40 ± 0.2% | 15416.05 ± 1.0% | 25.05 | 0.99 | 0.92 | 6.81 |
| literal: a word, second text | 123 | 19076.54 ± 4.4% | 4496.15 ± 0.5% | 28.52 ± 0.3% | 17587.71 ± 3.9% | 7544.04 ± 3.6% | 20.00 ± 0.3% | 69.52 ± 0.3% | 19126.69 ± 2.4% | 4.24 | 1.00 | 1.08 | 2.53 |
| class: two capitalized words | 1331 | 1151.30 ± 0.5% | 601.56 ± 0.3% | 26.93 ± 0.5% | 585.60 ± 0.1% | 40.67 ± 8.4% | 14.72 ± 0.2% | 68.47 ± 0.4% | 1147.70 ± 0.2% | 1.91 | 1.00 | 1.97 | 28.31 |
| class: a word that ends in ing | 3399 | 575.66 ± 0.3% | 575.19 ± 0.3% | 18.51 ± 0.0% | 547.95 ± 0.3% | 29.62 ± 6.1% | 8.20 ± 0.2% | 18.22 ± 0.3% | 575.81 ± 0.4% | 1.00 | 1.00 | 1.05 | 19.44 |
| class: a word in capitals | 2332 | 1531.21 ± 0.4% | 606.87 ± 0.2% | 28.38 ± 0.2% | 572.80 ± 0.1% | 43.57 ± 0.2% | 17.20 ± 0.2% | 83.07 ± 0.1% | 1528.54 ± 0.1% | 2.52 | 1.00 | 2.67 | 35.15 |
| class: a number | 8288 | 2572.26 ± 0.4% | 846.48 ± 0.4% | 27.96 ± 0.4% | 1689.70 ± 0.1% | 41.52 ± 16.8% | 0.55 ± 0.1% | 56.90 ± 0.2% | 2576.58 ± 1.5% | 3.04 | 1.00 | 1.52 | 61.95 |
| class: two capitalized words, second text | 5359 | 522.16 ± 0.2% | 527.26 ± 0.2% | 24.31 ± 0.1% | 485.05 ± 0.1% | 34.08 ± 14.7% | 17.00 ± 0.2% | 63.66 ± 0.3% | 520.89 ± 0.2% | 0.99 | 1.00 | 1.08 | 15.32 |
| other: a word between two words | 6104 | 786.20 ± 0.1% | 599.77 ± 0.1% | 24.41 ± 0.2% | 737.98 ± 0.2% | 104.57 ± 13.4% | 11.17 ± 0.1% | 69.43 ± 0.2% | 786.12 ± 0.1% | 1.31 | 1.00 | 1.07 | 7.52 |
| other: a number before a unit, second text | 1481 | 6119.71 ± 0.8% | 1131.28 ± 0.2% | 27.15 ± 0.2% | 5605.46 ± 0.9% | 40.75 ± 16.4% | 18.05 ± 0.2% | 66.97 ± 0.1% | 6075.68 ± 0.7% | 5.41 | 1.01 | 1.09 | 150.19 |
| other: a heading's start tag | 110 | 13705.13 ± 1.9% | 742.94 ± 0.1% | 28.08 ± 0.1% | 1712.09 ± 0.5% | 1566.43 ± 6.5% | 16.12 ± 0.6% | 88.46 ± 0.3% | 13842.23 ± 1.1% | 18.45 | 0.99 | 8.00 | 8.75 |
| other: a whole word | 217 | 15784.58 ± 3.1% | 601.96 ± 0.3% | 28.94 ± 0.4% | 14332.88 ± 2.9% | 49.33 ± 0.3% | 13.17 ± 0.4% | 55.82 ± 0.2% | 15740.50 ± 2.3% | 26.22 | 1.00 | 1.10 | 320.00 |
| other: a line's first word, second text | 3716 | 2594.50 ± 0.3% | 592.62 ± 0.3% | 30.78 ± 0.3% | 1712.88 ± 0.4% | 62.14 ± 6.2% | refused | refused | 2606.37 ± 0.5% | 4.38 | 1.00 | 1.51 | 41.76 |
| other: fourteen octets before an x | 87 | 21088.19 ± 2.5% | 247.65 ± 0.8% | 7.54 ± 0.2% | 3952.50 ± 1.8% | 10.65 ± 0.2% | differs | 17.71 ± 0.2% | 20995.87 ± 6.9% | 85.15 | 1.00 | 5.34 | 1980.46 |
| other: a Greek word | 21815 | 529.36 ± 0.3% | 424.14 ± 0.2% | 38.70 ± 0.3% | 289.93 ± 0.4% | 48.73 ± 11.4% | differs | refused | 530.00 ± 0.4% | 1.25 | 1.00 | 1.83 | 10.86 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.57 ± 0.1% | 29.55 ± 0.3% | 1.01 ± 0.2% | 19.86 ± 0.3% | 2.74 ± 10.0% | differs | 4.00 ± 0.4% | 29.59 ± 0.2% | 1.00 | 1.00 | 1.49 | 10.79 |
| a UUID | 32895 | 24.86 ± 0.2% | 24.69 ± 0.2% | 0.83 ± 0.1% | 15.16 ± 0.1% | 3.08 ± 0.7% | 0.73 ± 0.2% | 3.61 ± 0.7% | 24.71 ± 0.1% | 1.01 | 1.01 | 1.64 | 8.07 |
| an IPv4 address | 33176 | 39.09 ± 0.3% | 39.05 ± 0.3% | 2.31 ± 0.1% | 29.52 ± 0.2% | 6.66 ± 0.2% | differs | 4.16 ± 0.2% | 39.12 ± 0.3% | 1.00 | 1.00 | 1.32 | 5.87 |
| a date and time | 32954 | 34.07 ± 0.2% | 34.33 ± 0.2% | 1.62 ± 0.2% | 21.53 ± 0.2% | 7.05 ± 0.1% | 1.25 ± 0.3% | 7.12 ± 0.1% | 34.16 ± 0.3% | 0.99 | 1.00 | 1.58 | 4.84 |
| a field path | 32606 | 33.03 ± 0.1% | 33.03 ± 0.2% | 1.14 ± 0.2% | 23.36 ± 0.3% | 3.51 ± 0.8% | differs | 2.90 ± 0.3% | 33.05 ± 0.2% | 1.00 | 1.00 | 1.41 | 9.41 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.04 ± 0.4% | 11.08 ± 0.2% | 11.16 ± 0.1% | 11.78 ± 0.1% | 4.95 ± 0.5% | 0.94 ± 0.2% | none | 11.09 ± 0.3% | 1.00 | 1.00 | 0.94 | 2.23 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 229.98 ± 0.2% | 229.99 ± 0.1% | 273.51 ± 0.1% | 86.76 ± 0.2% | 218.16 ± 1.7% | 485.87 ± 0.1% | 3762.18 ± 3.0% | 230.10 ± 0.1% | 1.00 | 1.00 | 2.65 | 1.05 |
| a UUID | 62 | 158.11 ± 0.4% | 158.15 ± 0.2% | 177.53 ± 0.2% | 45.94 ± 0.8% | 97.65 ± 1.3% | 183.11 ± 1.5% | 4530.73 ± 0.5% | 158.18 ± 0.1% | 1.00 | 1.00 | 3.44 | 1.62 |
| an IPv4 address | 29 | 417.88 ± 0.4% | 417.74 ± 0.4% | 582.81 ± 0.5% | 76.35 ± 0.9% | 130.34 ± 1.9% | 295.49 ± 0.2% | 7678.96 ± 0.4% | 417.67 ± 0.3% | 1.00 | 1.00 | 5.47 | 3.21 |
| a date and time | 56 | 283.72 ± 0.5% | 284.05 ± 0.3% | 351.76 ± 0.4% | 72.76 ± 1.1% | 134.80 ± 1.8% | 321.54 ± 1.8% | 4980.20 ± 0.5% | 284.10 ± 0.2% | 1.00 | 1.00 | 3.90 | 2.10 |
| a field path | 39 | 235.09 ± 0.5% | 235.45 ± 0.4% | 280.35 ± 0.4% | 79.64 ± 0.3% | 202.20 ± 1.1% | 481.63 ± 1.0% | 4854.94 ± 0.4% | 235.45 ± 0.4% | 1.00 | 1.00 | 2.95 | 1.16 |
| literal: a word | 7 | 569.58 ± 0.5% | 612.55 ± 0.2% | 1045.62 ± 0.1% | 503.47 ± 1.5% | 617.97 ± 1.4% | 919.38 ± 0.3% | 30979.66 ± 0.1% | 569.60 ± 0.3% | 0.93 | 1.00 | 1.13 | 0.92 |
| literal: a word that is not there | 8 | 539.39 ± 0.3% | 582.35 ± 0.1% | 976.88 ± 0.1% | 464.06 ± 0.3% | 594.33 ± 2.6% | 868.92 ± 0.3% | 29323.00 ± 0.1% | 539.73 ± 0.1% | 0.93 | 1.00 | 1.16 | 0.91 |
| literal: one of four words | 26 | 232.99 ± 0.6% | 352.13 ± 0.2% | 466.46 ± 1.7% | 49.41 ± 0.3% | 240.08 ± 1.4% | 353.84 ± 0.5% | 15693.71 ± 0.1% | 233.01 ± 0.5% | 0.66 | 1.00 | 4.72 | 0.97 |
| literal: a word in any case | 11 | 430.22 ± 0.3% | 459.07 ± 0.3% | 670.94 ± 0.4% | 15.43 ± 0.6% | 637.38 ± 2.2% | refused | 23614.03 ± 0.4% | 430.04 ± 0.4% | 0.94 | 1.00 | 27.89 | 0.67 |
| literal: an href attribute | 12 | 301.52 ± 0.5% | 311.25 ± 0.4% | 395.92 ± 0.5% | 45.03 ± 0.4% | 491.24 ± 1.2% | 747.46 ± 0.8% | 22092.30 ± 0.3% | 302.42 ± 0.6% | 0.97 | 1.00 | 6.70 | 0.61 |
| literal: a word, second text | 10 | 493.78 ± 0.3% | 539.15 ± 0.6% | 862.70 ± 0.4% | 422.71 ± 1.7% | 533.02 ± 1.1% | 776.12 ± 0.3% | 27418.81 ± 0.2% | 494.32 ± 0.3% | 0.92 | 1.00 | 1.17 | 0.93 |
| class: two capitalized words | 23 | 434.71 ± 0.8% | 460.04 ± 0.4% | 670.96 ± 0.5% | 100.22 ± 1.4% | 498.61 ± 1.8% | 760.78 ± 0.5% | 6374.37 ± 0.1% | 433.87 ± 0.6% | 0.94 | 1.00 | 4.34 | 0.87 |
| class: a word that ends in ing | 9 | 534.78 ± 0.1% | 594.32 ± 0.3% | 1025.44 ± 0.3% | 132.80 ± 0.4% | 755.97 ± 0.6% | 1089.24 ± 0.6% | 15950.45 ± 0.1% | 535.17 ± 0.2% | 0.90 | 1.00 | 4.03 | 0.71 |
| class: a word in capitals | 16 | 505.64 ± 0.4% | 541.23 ± 0.6% | 883.09 ± 0.1% | 134.10 ± 0.5% | 746.52 ± 7.7% | 1002.22 ± 0.7% | 8386.10 ± 0.0% | 505.30 ± 0.2% | 0.93 | 1.00 | 3.77 | 0.68 |
| class: a number | 6 | 637.83 ± 0.3% | 696.71 ± 0.5% | 1344.00 ± 0.2% | 42.15 ± 1.0% | 1381.47 ± 2.0% | 1883.52 ± 0.4% | 22881.23 ± 0.1% | 637.77 ± 0.3% | 0.92 | 1.00 | 15.13 | 0.46 |
| class: two capitalized words, second text | 23 | 433.44 ± 0.3% | 459.48 ± 0.6% | 671.74 ± 0.6% | 101.09 ± 3.5% | 496.69 ± 2.2% | 751.87 ± 0.4% | 6377.46 ± 0.2% | 433.14 ± 0.4% | 0.94 | 1.00 | 4.29 | 0.87 |
| other: a word between two words | 13 | 490.04 ± 0.2% | 507.16 ± 0.2% | 776.97 ± 0.1% | 134.21 ± 1.1% | 496.80 ± 1.2% | 813.81 ± 0.5% | 14797.03 ± 0.1% | 489.68 ± 0.3% | 0.97 | 1.00 | 3.65 | 0.99 |
| other: a number before a unit, second text | 15 | 400.57 ± 0.2% | 438.15 ± 0.2% | 634.15 ± 0.4% | 39.45 ± 0.2% | 627.51 ± 0.9% | 895.49 ± 0.4% | 15442.97 ± 0.1% | 400.71 ± 0.3% | 0.91 | 1.00 | 10.15 | 0.64 |
| other: a heading's start tag | 13 | 321.51 ± 0.4% | 326.81 ± 0.1% | 422.07 ± 0.2% | 43.21 ± 0.4% | 619.19 ± 0.6% | 868.01 ± 0.5% | 18464.93 ± 0.1% | 321.54 ± 0.2% | 0.98 | 1.00 | 7.44 | 0.52 |
| other: a whole word | 11 | 514.76 ± 0.4% | 547.05 ± 0.1% | 868.78 ± 0.3% | 120.15 ± 0.4% | 559.45 ± 1.4% | 827.14 ± 1.3% | 26911.05 ± 0.1% | 514.36 ± 0.3% | 0.94 | 1.00 | 4.28 | 0.92 |
| other: a line's first word, second text | 17 | 504.40 ± 0.8% | 537.89 ± 0.6% | 855.42 ± 0.6% | 129.17 ± 0.2% | 700.39 ± 1.2% | refused | refused | 504.59 ± 0.6% | 0.94 | 1.00 | 3.90 | 0.72 |
| other: fourteen octets before an x | 16 | 102.31 ± 0.3% | 145.87 ± 0.8% | 164.95 ± 0.6% | 15.14 ± 0.2% | 446.57 ± 1.6% | 419.52 ± 1.1% | 12979.79 ± 0.2% | 102.49 ± 0.7% | 0.70 | 1.00 | 6.76 | 0.23 |
| other: a Greek word | 8 | 457.64 ± 0.6% | 599.05 ± 0.7% | 1061.90 ± 0.1% | 59.19 ± 0.7% | 1365.03 ± 0.5% | 1797.80 ± 0.8% | refused | 457.04 ± 0.4% | 0.76 | 1.00 | 7.73 | 0.34 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 16942.56 ± 1.1% | not timed | not timed | 15781.09 ± 1.5% | 1934.80 ± 21.3% | not timed | not timed | 16876.18 ± 0.9% | | 1.00 | 1.07 | 8.76 |
| 01-literal/sherlock-casei-en | 522 | 11750.29 ± 1.9% | not timed | not timed | 3560.12 ± 0.5% | 32.47 ± 0.2% | not timed | not timed | 11714.56 ± 1.5% | | 1.00 | 3.30 | 361.92 |
| 01-literal/sherlock-ru | 724 | 17948.46 ± 0.5% | not timed | not timed | 17197.13 ± 0.8% | 1533.66 ± 17.3% | not timed | not timed | 17972.69 ± 0.5% | | 1.00 | 1.04 | 11.70 |
| 01-literal/sherlock-casei-ru | 746 | 6164.60 ± 0.3% | not timed | not timed | 3281.03 ± 0.2% | 31.75 ± 1.1% | not timed | not timed | 6166.58 ± 0.2% | | 1.00 | 1.88 | 194.15 |
| 01-literal/sherlock-zh | 30 | 18144.08 ± 0.7% | not timed | not timed | 18492.15 ± 0.9% | 2482.72 ± 14.6% | not timed | not timed | 18161.80 ± 0.7% | | 1.00 | 0.98 | 7.31 |
| 02-literal-alternate/sherlock-en | 714 | 6130.18 ± 0.2% | not timed | not timed | 3928.30 ± 0.2% | 16.65 ± 0.3% | not timed | not timed | 6140.47 ± 0.4% | | 1.00 | 1.56 | 368.09 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1978.04 ± 1.4% | not timed | not timed | 692.19 ± 0.4% | 11.03 ± 0.1% | not timed | not timed | 1979.93 ± 1.1% | | 1.00 | 2.86 | 179.29 |
| 02-literal-alternate/sherlock-ru | 899 | 5563.06 ± 0.1% | not timed | not timed | 3245.55 ± 0.1% | 22.65 ± 0.2% | not timed | not timed | 5569.77 ± 0.1% | | 1.00 | 1.71 | 245.60 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2055.46 ± 0.5% | not timed | not timed | 1191.83 ± 0.1% | 9.15 ± 0.1% | not timed | not timed | 2059.50 ± 0.4% | | 1.00 | 1.72 | 224.67 |
| 02-literal-alternate/sherlock-zh | 207 | 7312.24 ± 0.5% | not timed | not timed | 4155.55 ± 0.1% | 31.54 ± 0.2% | not timed | not timed | 7321.43 ± 0.3% | | 1.00 | 1.76 | 231.81 |
| 03-date/ascii | 111817 | 133.02 ± 0.4% | not timed | not timed | 96.45 ± 0.1% | 0.20 ± 1.8% | not timed | not timed | 128.52 ± 0.7% | | 1.04 | 1.38 | 657.30 |
| 04-ruff-noqa/real | 84 | 444.54 ± 0.2% | not timed | not timed | 473.22 ± 0.1% | 19.49 ± 1.4% | not timed | not timed | 445.10 ± 0.1% | | 1.00 | 0.94 | 22.81 |
| 04-ruff-noqa/tweaked | 44 | 842.21 ± 0.1% | not timed | not timed | 461.29 ± 0.0% | 364.12 ± 0.3% | not timed | not timed | 840.70 ± 0.1% | | 1.00 | 1.83 | 2.31 |
| 05-lexer-veryl/single | 124800 | 5.35 ± 3.6% | not timed | not timed | 5.15 ± 0.1% | 0.21 ± 3.1% | not timed | not timed | 5.24 ± 0.4% | | 1.02 | 1.04 | 25.83 |
| 06-cloud-flare-redos/original | 107 | 444.91 ± 0.3% | not timed | not timed | 214.52 ± 0.0% | 24.92 ± 0.1% | not timed | not timed | 446.07 ± 0.1% | | 1.00 | 2.07 | 17.85 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.65 ± 0.1% | not timed | not timed | 227.97 ± 0.0% | 26.74 ± 0.1% | not timed | not timed | 445.96 ± 0.1% | | 1.00 | 1.95 | 16.67 |
| 06-cloud-flare-redos/simplified-long | 10000 | 622.70 ± 0.7% | not timed | not timed | 256.39 ± 0.3% | 28.99 ± 0.2% | not timed | not timed | 622.69 ± 0.5% | | 1.00 | 2.43 | 21.48 |
| 07-unicode-character-data/parse-line | 558784 | 230.92 ± 1.6% | not timed | not timed | 182.15 ± 0.1% | 42.81 ± 6.0% | not timed | not timed | 238.44 ± 1.7% | | 0.97 | 1.27 | 5.39 |
| 08-words/all-english | 56691 | 124.83 ± 0.6% | not timed | not timed | 82.93 ± 0.2% | 11.94 ± 8.8% | not timed | not timed | 124.84 ± 0.5% | | 1.00 | 1.51 | 10.46 |
| 08-words/long-english | 839 | 616.19 ± 1.1% | not timed | not timed | 596.46 ± 0.1% | 32.58 ± 0.9% | not timed | not timed | 618.04 ± 1.5% | | 1.00 | 1.03 | 18.91 |
| 09-aws-keys/full | 0 | 1000.41 ± 0.2% | not timed | not timed | 481.89 ± 0.1% | 64.83 ± 3.4% | not timed | not timed | 1001.81 ± 0.1% | | 1.00 | 2.08 | 15.43 |
| 09-aws-keys/quick | 0 | 963.28 ± 0.2% | not timed | not timed | 996.78 ± 0.1% | 422.24 ± 1.5% | not timed | not timed | 963.80 ± 0.2% | | 1.00 | 0.97 | 2.28 |
| 10-bounded-repeat/letters-en | 1833 | 586.18 ± 0.7% | not timed | not timed | 515.95 ± 0.4% | 19.50 ± 0.7% | not timed | not timed | 583.39 ± 2.4% | | 1.00 | 1.14 | 30.07 |
| 10-bounded-repeat/letters-ru | 3475 | 507.87 ± 1.0% | not timed | not timed | 481.37 ± 0.2% | 22.13 ± 8.9% | not timed | not timed | 509.15 ± 3.1% | | 1.00 | 1.06 | 22.95 |
| 10-bounded-repeat/context | 53 | 107.17 ± 2.1% | not timed | not timed | 66.06 ± 0.7% | 19.54 ± 0.1% | not timed | not timed | 106.39 ± 1.3% | | 1.01 | 1.62 | 5.48 |
| 10-bounded-repeat/capitals | 11 | 636.80 ± 8.1% | not timed | not timed | 617.04 ± 0.0% | 36.36 ± 0.2% | not timed | not timed | 638.82 ± 8.2% | | 1.00 | 1.03 | 17.51 |
| 11-unstructured-to-json/extract | 600 | 90.19 ± 0.9% | not timed | not timed | 76.23 ± 0.5% | 48.86 ± 0.6% | not timed | not timed | 90.15 ± 0.3% | | 1.00 | 1.18 | 1.85 |
| 12-dictionary/single | 1 | 559.74 ± 1.5% | not timed | not timed | 562.29 ± 0.2% | 0.40 ± 0.1% | not timed | not timed | 561.33 ± 1.3% | | 1.00 | 1.00 | 1407.43 |
| 14-quadratic/1x | 100 | 22.60 ± 1.5% | not timed | not timed | 10.07 ± 0.3% | 0.96 ± 2.5% | not timed | not timed | 22.52 ± 1.3% | | 1.00 | 2.24 | 23.48 |
| 14-quadratic/2x | 200 | 20.15 ± 1.0% | not timed | not timed | 5.56 ± 0.1% | 0.53 ± 1.8% | not timed | not timed | 20.10 ± 0.5% | | 1.00 | 3.63 | 38.04 |
| 14-quadratic/10x | 1000 | 12.45 ± 0.6% | not timed | not timed | 1.21 ± 0.4% | 0.12 ± 1.5% | not timed | not timed | 12.43 ± 0.5% | | 1.00 | 10.26 | 107.98 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.10 ± 1.5% | not timed | not timed | 0.34 ± 1.0% | 0.55 ± 3.0% | not timed | not timed | 1.09 ± 0.6% | | 1.01 | 3.23 | 2.01 |
| 04-ruff-noqa/compile-real | 1 | 105.04 ± 0.7% | not timed | not timed | 13.83 ± 0.4% | 139.02 ± 3.2% | not timed | not timed | 105.17 ± 0.4% | | 1.00 | 7.59 | 0.76 |
| 05-lexer-veryl/compile-single | 1 | 14.53 ± 0.7% | not timed | not timed | 2.52 ± 0.7% | 6.40 ± 2.8% | not timed | not timed | 14.45 ± 0.3% | | 1.01 | 5.78 | 2.27 |
| 07-unicode-character-data/compile | 1 | 116.56 ± 1.7% | not timed | not timed | 26.11 ± 0.4% | 36.17 ± 1.9% | not timed | not timed | 116.64 ± 1.4% | | 1.00 | 4.46 | 3.22 |
| 09-aws-keys/compile-full | 1 | 53.35 ± 2.3% | not timed | not timed | 8.31 ± 0.9% | 23.16 ± 2.4% | not timed | not timed | 53.82 ± 1.0% | | 0.99 | 6.42 | 2.30 |
| 09-aws-keys/compile-quick | 1 | 187.05 ± 0.5% | not timed | not timed | 47.91 ± 0.3% | 132.81 ± 2.8% | not timed | not timed | 187.28 ± 0.4% | | 1.00 | 3.90 | 1.41 |
| 10-bounded-repeat/compile-context | 1 | 63.22 ± 1.1% | not timed | not timed | 11.18 ± 0.4% | 15.89 ± 2.7% | not timed | not timed | 62.81 ± 1.8% | | 1.01 | 5.65 | 3.98 |
| 10-bounded-repeat/compile-capitals | 1 | 77.41 ± 2.4% | not timed | not timed | 8.09 ± 0.8% | 23.56 ± 2.1% | not timed | not timed | 76.88 ± 2.5% | | 1.01 | 9.57 | 3.29 |
| 11-unstructured-to-json/compile | 1 | 181.10 ± 1.7% | not timed | not timed | 40.63 ± 0.5% | 68.20 ± 3.1% | not timed | not timed | 181.03 ± 0.9% | | 1.00 | 4.46 | 2.66 |
| 12-dictionary/compile-single | 1 | 0.34 ± 1.3% | not timed | not timed | 0.07 ± 14.7% | 0.10 ± 16.7% | not timed | not timed | 0.34 ± 0.4% | | 1.00 | 4.96 | 3.61 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.56 ± 2.8% | not timed | not timed | 6.57 ± 0.3% | 0.57 ± 17.2% | not timed | not timed | 7.47 ± 0.4% | | 1.01 | 1.15 | 13.26 |
| dictionary/search/english-10 | 690 | 399.15 ± 11.0% | not timed | not timed | 164.20 ± 0.4% | 0.00 ± 0.6% | not timed | not timed | 390.88 ± 6.1% | | 1.02 | 2.43 | 158896.96 |
| dictionary/search/english-15 | 15 | 558.88 ± 1.3% | not timed | not timed | 552.47 ± 0.5% | 0.37 ± 0.5% | not timed | not timed | 562.07 ± 1.6% | | 0.99 | 1.01 | 1530.48 |
| folly/awyer-inn-busted | 1 | 21102.54 ± 0.2% | not timed | not timed | 143.49 ± 0.1% | 43.98 ± 0.2% | not timed | not timed | 21168.58 ± 0.1% | | 1.00 | 147.07 | 479.84 |
| folly/literal-never-match-rare | 0 | 21090.66 ± 0.6% | not timed | not timed | 19890.36 ± 0.7% | 40716.29 ± 1.1% | not timed | not timed | 21104.20 ± 0.5% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12728.94 ± 1.3% | not timed | not timed | 19769.70 ± 0.4% | 2193.98 ± 0.6% | not timed | not timed | 12765.59 ± 1.0% | | 1.00 | 0.64 | 5.80 |
| folly/literal-never-match-tricksy | 1 | 8966.16 ± 0.1% | not timed | not timed | 4413.64 ± 0.1% | 3037.79 ± 0.8% | not timed | not timed | 8983.75 ± 0.0% | | 1.00 | 2.03 | 2.95 |
| grep/every-line | 239963 | 1307.91 ± 0.5% | not timed | not timed | 958.94 ± 0.4% | 366.74 ± 16.7% | not timed | not timed | 1311.77 ± 0.4% | | 1.00 | 1.36 | 3.57 |
| grep/long-words-ascii | 5073 | 527.55 ± 0.4% | not timed | not timed | 469.07 ± 0.1% | 46.44 ± 6.2% | not timed | not timed | 526.38 ± 0.1% | | 1.00 | 1.12 | 11.36 |
| imported/leipzig/twain | 811 | 18977.00 ± 1.6% | not timed | not timed | 19621.52 ± 0.4% | 11862.27 ± 11.2% | not timed | not timed | 19008.75 ± 0.5% | | 1.00 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9677.11 ± 1.7% | not timed | not timed | 4246.81 ± 0.1% | 37.61 ± 0.4% | not timed | not timed | 9789.04 ± 1.7% | | 0.99 | 2.28 | 257.28 |
| imported/leipzig/shing | 1540 | 14322.28 ± 2.8% | not timed | not timed | 13447.02 ± 15.8% | 34.02 ± 0.0% | not timed | not timed | 14666.55 ± 20.4% | | 0.98 | 1.07 | 420.98 |
| imported/leipzig/huck-saw | 262 | 8256.83 ± 3.0% | not timed | not timed | 5595.62 ± 0.1% | 31.72 ± 0.2% | not timed | not timed | 8446.98 ± 3.3% | | 0.98 | 1.48 | 260.29 |
| imported/leipzig/word-ending-nn | 262 | 602.48 ± 0.2% | not timed | not timed | 616.37 ± 0.1% | 24.64 ± 0.5% | not timed | not timed | 604.28 ± 0.3% | | 1.00 | 0.98 | 24.45 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10236.73 ± 0.6% | not timed | not timed | 4477.51 ± 0.8% | 11.51 ± 0.0% | not timed | not timed | 10245.62 ± 0.9% | | 1.00 | 2.29 | 889.63 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7805.09 ± 1.5% | not timed | not timed | 5481.35 ± 0.1% | 16.87 ± 1.5% | not timed | not timed | 7933.62 ± 4.0% | | 0.98 | 1.42 | 462.61 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4168.03 ± 1.5% | not timed | not timed | 412.48 ± 1.1% | 11.08 ± 0.0% | not timed | not timed | 4174.69 ± 1.2% | | 1.00 | 10.10 | 376.04 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7300.59 ± 2.8% | not timed | not timed | 615.26 ± 0.1% | 11.14 ± 0.1% | not timed | not timed | 7390.78 ± 2.5% | | 0.99 | 11.87 | 655.32 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7159.56 ± 17.7% | not timed | not timed | 615.50 ± 0.0% | 9.71 ± 0.1% | not timed | not timed | 7223.33 ± 4.1% | | 0.99 | 11.63 | 737.35 |
| imported/leipzig/tom-river | 2 | 6511.32 ± 1.9% | not timed | not timed | 5107.10 ± 0.2% | 30.84 ± 0.1% | not timed | not timed | 6601.24 ± 2.4% | | 0.99 | 1.27 | 211.16 |
| imported/leipzig/ing | 78424 | 602.96 ± 0.8% | not timed | not timed | 572.70 ± 0.1% | 28.27 ± 3.0% | not timed | not timed | 602.40 ± 0.6% | | 1.00 | 1.05 | 21.33 |
| imported/leipzig/ing-whitespace | 55248 | 1921.63 ± 1.3% | not timed | not timed | 2069.06 ± 0.4% | 20.54 ± 2.8% | not timed | not timed | 1927.54 ± 1.2% | | 1.00 | 0.93 | 93.56 |
| imported/leipzig/awyer-inn | 209 | 6333.93 ± 1.8% | not timed | not timed | 4281.32 ± 0.3% | 22.54 ± 0.1% | not timed | not timed | 6370.37 ± 1.8% | | 0.99 | 1.48 | 280.98 |
| imported/leipzig/quotes-bounded | 8886 | 2392.97 ± 0.7% | not timed | not timed | 3018.87 ± 0.4% | 38.21 ± 0.2% | not timed | not timed | 2396.74 ± 0.5% | | 1.00 | 0.79 | 62.62 |
| imported/leipzig/non-ascii-alternate | 2 | 12780.81 ± 1.7% | not timed | not timed | 5666.22 ± 0.1% | 50.76 ± 0.2% | not timed | not timed | 12935.71 ± 2.4% | | 0.99 | 2.26 | 251.79 |
| imported/leipzig/math-symbols | 69 | 1981.47 ± 1.4% | not timed | not timed | 614.74 ± 0.1% | 36.62 ± 0.2% | not timed | not timed | 1981.52 ± 0.8% | | 1.00 | 3.22 | 54.11 |
| imported/leipzig/bounded-strings-ending-z | 0 | 573.03 ± 0.2% | not timed | not timed | 617.50 ± 0.1% | 22.48 ± 0.1% | not timed | not timed | 575.34 ± 0.1% | | 1.00 | 0.93 | 25.49 |
| imported/lh3lh3-reb/uri | 17549 | 914.72 ± 0.1% | not timed | not timed | 1076.99 ± 0.2% | 28.37 ± 2.3% | not timed | not timed | 915.53 ± 0.2% | | 1.00 | 0.85 | 32.25 |
| imported/lh3lh3-reb/email | 15057 | 1322.50 ± 0.1% | not timed | not timed | 1172.41 ± 0.2% | 30.39 ± 6.9% | not timed | not timed | 1326.20 ± 0.1% | | 1.00 | 1.13 | 43.51 |
| imported/lh3lh3-reb/date | 668 | 1101.67 ± 0.2% | not timed | not timed | 1045.17 ± 0.3% | 50.19 ± 3.7% | not timed | not timed | 1103.52 ± 0.2% | | 1.00 | 1.05 | 21.95 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 657.92 ± 0.1% | not timed | not timed | 424.60 ± 0.1% | 15.80 ± 1.1% | not timed | not timed | 657.73 ± 0.1% | | 1.00 | 1.55 | 41.64 |
| imported/mariomka/email | 92 | 23476.03 ± 0.7% | not timed | not timed | 29435.74 ± 0.5% | 32.86 ± 0.1% | not timed | not timed | 23441.82 ± 1.2% | | 1.00 | 0.80 | 714.33 |
| imported/mariomka/uri | 5301 | 5570.45 ± 0.7% | not timed | not timed | 6069.68 ± 0.3% | 32.67 ± 0.4% | not timed | not timed | 5598.99 ± 0.9% | | 0.99 | 0.92 | 170.50 |
| imported/mariomka/ip | 5 | 2572.00 ± 2.8% | not timed | not timed | 2060.69 ± 0.2% | 21.08 ± 0.2% | not timed | not timed | 2568.59 ± 3.5% | | 1.00 | 1.25 | 122.02 |
| imported/rsc/no-exponential | 0 | 606.13 ± 0.1% | not timed | not timed | 317.13 ± 0.0% | 23.90 ± 0.1% | not timed | not timed | 609.92 ± 0.0% | | 0.99 | 1.91 | 25.36 |
| imported/rsc/literal | 1 | 2367.71 ± 12.8% | not timed | not timed | 1635.76 ± 3.0% | 191.12 ± 16.6% | not timed | not timed | 2368.64 ± 12.8% | | 1.00 | 1.45 | 12.39 |
| imported/rsc/not-literal | 2 | 876.23 ± 2.2% | not timed | not timed | 727.01 ± 0.1% | 46.32 ± 8.7% | not timed | not timed | 876.10 ± 0.3% | | 1.00 | 1.21 | 18.92 |
| imported/rsc/match-class | 1 | 1723.90 ± 0.3% | not timed | not timed | 1635.83 ± 0.2% | 58.39 ± 12.8% | not timed | not timed | 1729.60 ± 2.9% | | 1.00 | 1.05 | 29.52 |
| imported/rsc/match-class-in-range | 1 | 1729.03 ± 10.8% | not timed | not timed | 2366.21 ± 2.3% | 59.86 ± 1.7% | not timed | not timed | 1725.69 ± 0.4% | | 1.00 | 0.73 | 28.88 |
| imported/rsc/match-class-unicode | 1 | 552.72 ± 7.8% | not timed | not timed | 514.86 ± 0.1% | 72.58 ± 0.7% | not timed | not timed | 464.09 ± 0.5% | | 1.19 | 1.07 | 7.62 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1440.20 ± 0.2% | not timed | not timed | 924.39 ± 0.0% | 229.68 ± 1.0% | not timed | not timed | 1445.83 ± 0.1% | | 1.00 | 1.56 | 6.27 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21553.91 ± 0.2% | not timed | not timed | 14203.00 ± 0.2% | 3444.52 ± 1.0% | not timed | not timed | 21663.89 ± 0.1% | | 0.99 | 1.52 | 6.26 |
| imported/rsc/anchored-literal-short-match | 4 | 718.71 ± 1.8% | not timed | not timed | 490.01 ± 0.1% | 84.84 ± 12.9% | not timed | not timed | 718.77 ± 1.8% | | 1.00 | 1.47 | 8.47 |
| imported/rsc/anchored-literal-long-match | 4 | 10608.88 ± 2.0% | not timed | not timed | 7323.88 ± 0.1% | 1237.83 ± 3.5% | not timed | not timed | 10782.75 ± 2.1% | | 0.98 | 1.45 | 8.57 |
| imported/rsc/one-pass-short | 17 | 431.89 ± 1.6% | not timed | not timed | 214.65 ± 0.2% | 30.14 ± 12.2% | not timed | not timed | 430.82 ± 1.9% | | 1.00 | 2.01 | 14.33 |
| imported/rsc/one-pass-short-not | 17 | 280.18 ± 8.8% | not timed | not timed | 224.88 ± 0.1% | 31.11 ± 13.1% | not timed | not timed | 278.40 ± 2.5% | | 1.01 | 1.25 | 9.01 |
| imported/rsc/one-pass-long-prefix | 26 | 381.36 ± 2.9% | not timed | not timed | 283.22 ± 0.5% | 92.85 ± 17.3% | not timed | not timed | 388.65 ± 2.3% | | 0.98 | 1.35 | 4.11 |
| imported/rsc/one-pass-long-prefix-not | 26 | 385.37 ± 1.7% | not timed | not timed | 285.60 ± 1.2% | 68.51 ± 13.6% | not timed | not timed | 383.93 ± 6.9% | | 1.00 | 1.35 | 5.62 |
| imported/rsc/long-needle1 | 31 | 21884.85 ± 0.2% | not timed | not timed | 20124.00 ± 0.1% | 3.75 ± 0.2% | not timed | not timed | 21882.50 ± 0.4% | | 1.00 | 1.09 | 5830.01 |
| imported/rsc/long-needle2 | 31 | 22068.60 ± 0.1% | not timed | not timed | 216.72 ± 0.1% | 3.75 ± 0.1% | not timed | not timed | 22058.70 ± 0.3% | | 1.00 | 101.83 | 5885.06 |
| imported/rsc/easy0-32 | 26 | 1407.66 ± 0.4% | not timed | not timed | 1547.08 ± 0.2% | 146.04 ± 17.3% | not timed | not timed | 1408.10 ± 1.9% | | 1.00 | 0.91 | 9.64 |
| imported/rsc/easy0-1k | 26 | 12828.29 ± 0.1% | not timed | not timed | 12601.16 ± 0.2% | 2263.21 ± 12.0% | not timed | not timed | 12821.56 ± 2.0% | | 1.00 | 1.02 | 5.67 |
| imported/rsc/easy0-32k | 26 | 22672.99 ± 0.3% | not timed | not timed | 20411.32 ± 0.1% | 18778.38 ± 17.9% | not timed | not timed | 22699.43 ± 1.6% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21309.06 ± 3.0% | not timed | not timed | 19125.09 ± 1.7% | 34683.76 ± 0.8% | not timed | not timed | 20841.32 ± 2.6% | | 1.02 | 1.11 | 0.61 |
| imported/rsc/easy1-32 | 19 | 803.23 ± 2.3% | not timed | not timed | 642.54 ± 0.1% | 132.60 ± 18.1% | not timed | not timed | 810.53 ± 7.3% | | 0.99 | 1.25 | 6.06 |
| imported/rsc/easy1-1k | 19 | 16494.02 ± 2.7% | not timed | not timed | 12922.73 ± 0.5% | 2432.16 ± 13.8% | not timed | not timed | 16608.46 ± 0.1% | | 0.99 | 1.28 | 6.78 |
| imported/rsc/easy1-32k | 19 | 517258.18 ± 0.3% | not timed | not timed | 399582.95 ± 0.1% | 20543.26 ± 0.5% | not timed | not timed | 521115.67 ± 0.1% | | 0.99 | 1.29 | 25.18 |
| imported/rsc/easy1-1mb | 19 | 16584736.05 ± 0.2% | not timed | not timed | 12905885.47 ± 0.2% | 35809.56 ± 4.5% | not timed | not timed | 16710275.84 ± 0.2% | | 0.99 | 1.29 | 463.14 |
| imported/rsc/medium-32 | 27 | 775.27 ± 7.3% | not timed | not timed | 632.09 ± 0.3% | 69.18 ± 0.6% | not timed | not timed | 781.33 ± 0.3% | | 0.99 | 1.23 | 11.21 |
| imported/rsc/medium-1k | 27 | 13809.78 ± 0.4% | not timed | not timed | 11135.57 ± 0.1% | 72.05 ± 0.1% | not timed | not timed | 13923.79 ± 0.2% | | 0.99 | 1.24 | 191.67 |
| imported/rsc/medium-32k | 27 | 432962.25 ± 0.8% | not timed | not timed | 352162.79 ± 0.2% | 48.74 ± 0.3% | not timed | not timed | 434043.00 ± 0.1% | | 1.00 | 1.23 | 8882.99 |
| imported/rsc/medium-1mb | 27 | 13760598.86 ± 0.3% | not timed | not timed | 11258383.16 ± 0.1% | 48.74 ± 0.3% | not timed | not timed | 13918836.81 ± 0.2% | | 0.99 | 1.22 | 282310.13 |
| imported/rsc/hard-32 | 58 | 421.84 ± 1.8% | not timed | not timed | 367.54 ± 0.1% | 49.07 ± 8.7% | not timed | not timed | 420.25 ± 0.1% | | 1.00 | 1.15 | 8.60 |
| imported/rsc/hard-1k | 27 | 13620.71 ± 0.2% | not timed | not timed | 11591.89 ± 0.1% | 40.63 ± 0.1% | not timed | not timed | 13552.39 ± 0.1% | | 1.01 | 1.18 | 335.21 |
| imported/rsc/hard-32k | 27 | 425319.88 ± 0.1% | not timed | not timed | 363570.28 ± 0.2% | 29.41 ± 0.0% | not timed | not timed | 424345.79 ± 0.3% | | 1.00 | 1.17 | 14462.30 |
| imported/rsc/hard-1mb | 51 | 8428645.85 ± 0.1% | not timed | not timed | 7277500.20 ± 0.1% | 29.46 ± 0.1% | not timed | not timed | 8461730.26 ± 0.2% | | 1.00 | 1.16 | 286089.01 |
| imported/rsc/reallyhard0-32 | 58 | 268.44 ± 0.3% | not timed | not timed | 224.72 ± 0.1% | 48.98 ± 0.6% | not timed | not timed | 268.09 ± 10.4% | | 1.00 | 1.19 | 5.48 |
| imported/rsc/reallyhard0-1k | 27 | 584.81 ± 0.4% | not timed | not timed | 583.85 ± 0.3% | 40.74 ± 0.1% | not timed | not timed | 580.88 ± 0.3% | | 1.01 | 1.00 | 14.36 |
| imported/rsc/reallyhard0-32k | 27 | 603.88 ± 0.5% | not timed | not timed | 617.38 ± 0.5% | 29.40 ± 0.1% | not timed | not timed | 599.09 ± 0.3% | | 1.01 | 0.98 | 20.54 |
| imported/rsc/reallyhard0-1mb | 51 | 576.42 ± 0.2% | not timed | not timed | 618.26 ± 0.1% | 29.43 ± 0.1% | not timed | not timed | 570.50 ± 0.3% | | 1.01 | 0.93 | 19.59 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.99 ± 1.9% | not timed | not timed | 196.64 ± 0.5% | 60.14 ± 14.5% | not timed | not timed | 291.54 ± 3.8% | | 1.00 | 1.48 | 4.86 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6880.07 ± 0.2% | not timed | not timed | 5904.31 ± 0.1% | 33.94 ± 1.1% | not timed | not timed | 6911.47 ± 0.1% | | 1.00 | 1.17 | 202.72 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21733.02 ± 0.1% | not timed | not timed | 19272.95 ± 0.1% | 25.08 ± 2.2% | not timed | not timed | 21749.27 ± 0.1% | | 1.00 | 1.13 | 866.59 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21185.71 ± 3.1% | not timed | not timed | 19500.58 ± 2.2% | 25.11 ± 0.5% | not timed | not timed | 21205.36 ± 1.0% | | 1.00 | 1.09 | 843.85 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.18 ± 2.1% | not timed | not timed | 213.43 ± 0.3% | 60.50 ± 7.4% | not timed | not timed | 285.85 ± 11.7% | | 1.00 | 1.34 | 4.71 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5870.88 ± 0.2% | not timed | not timed | 6169.26 ± 0.1% | 34.60 ± 0.2% | not timed | not timed | 5872.65 ± 0.2% | | 1.00 | 0.95 | 169.70 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21161.34 ± 0.1% | not timed | not timed | 19349.85 ± 0.1% | 25.06 ± 2.9% | not timed | not timed | 21161.55 ± 0.1% | | 1.00 | 1.09 | 844.49 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20321.26 ± 1.5% | not timed | not timed | 18526.33 ± 1.1% | 25.19 ± 0.1% | not timed | not timed | 20299.68 ± 0.9% | | 1.00 | 1.10 | 806.67 |
| imported/sherlock/name-sherlock | 776 | 19631.41 ± 2.4% | not timed | not timed | 18512.30 ± 1.0% | 8322.36 ± 24.8% | not timed | not timed | 19621.03 ± 1.9% | | 1.00 | 1.06 | 2.36 |
| imported/sherlock/name-holmes | 2766 | 14144.52 ± 4.9% | not timed | not timed | 15513.67 ± 0.6% | 3316.55 ± 4.6% | not timed | not timed | 14680.74 ± 6.1% | | 0.96 | 0.91 | 4.26 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19648.69 ± 1.9% | not timed | not timed | 18532.36 ± 0.3% | 8013.23 ± 51.2% | not timed | not timed | 19658.25 ± 0.3% | | 1.00 | 1.06 | 2.45 |
| imported/sherlock/name-sherlock-casei | 816 | 15340.73 ± 0.1% | not timed | not timed | 4024.37 ± 0.1% | 32.49 ± 0.6% | not timed | not timed | 15352.42 ± 0.4% | | 1.00 | 3.81 | 472.10 |
| imported/sherlock/name-holmes-casei | 2802 | 9199.03 ± 4.8% | not timed | not timed | 3320.98 ± 0.1% | 37.42 ± 0.1% | not timed | not timed | 9246.51 ± 1.4% | | 0.99 | 2.77 | 245.80 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12221.81 ± 0.6% | not timed | not timed | 3958.78 ± 0.1% | 32.49 ± 0.2% | not timed | not timed | 12236.69 ± 0.2% | | 1.00 | 3.09 | 376.18 |
| imported/sherlock/name-whitespace | 1461 | 15409.28 ± 1.6% | not timed | not timed | 14555.46 ± 0.2% | 7336.74 ± 23.1% | not timed | not timed | 15390.15 ± 1.7% | | 1.00 | 1.06 | 2.10 |
| imported/sherlock/name-alt1 | 1142 | 11588.68 ± 2.6% | not timed | not timed | 16573.27 ± 0.8% | 4105.14 ± 14.5% | not timed | not timed | 11605.40 ± 0.5% | | 1.00 | 0.70 | 2.82 |
| imported/sherlock/name-alt2 | 3542 | 8867.42 ± 0.4% | not timed | not timed | 3829.12 ± 0.1% | 31.33 ± 0.1% | not timed | not timed | 8881.18 ± 0.2% | | 1.00 | 2.32 | 283.03 |
| imported/sherlock/name-alt3 | 4507 | 5561.98 ± 0.6% | not timed | not timed | 3630.98 ± 0.2% | 9.96 ± 5.2% | not timed | not timed | 5568.97 ± 0.3% | | 1.00 | 1.53 | 558.54 |
| imported/sherlock/name-alt3-casei | 4593 | 1506.63 ± 4.2% | not timed | not timed | 285.95 ± 0.3% | 6.43 ± 20.9% | not timed | not timed | 1510.39 ± 1.6% | | 1.00 | 5.27 | 234.17 |
| imported/sherlock/name-alt4 | 3686 | 6392.67 ± 0.2% | not timed | not timed | 3796.75 ± 0.3% | 31.27 ± 0.1% | not timed | not timed | 6399.28 ± 0.2% | | 1.00 | 1.68 | 204.43 |
| imported/sherlock/name-alt4-casei | 4254 | 2798.04 ± 2.9% | not timed | not timed | 2590.57 ± 0.2% | 19.83 ± 0.2% | not timed | not timed | 2807.69 ± 1.1% | | 1.00 | 1.08 | 141.12 |
| imported/sherlock/name-alt5 | 4028 | 6349.17 ± 0.2% | not timed | not timed | 3746.79 ± 0.2% | 21.81 ± 0.1% | not timed | not timed | 6355.57 ± 0.1% | | 1.00 | 1.69 | 291.09 |
| imported/sherlock/name-alt5-casei | 4104 | 3496.51 ± 1.9% | not timed | not timed | 2230.05 ± 0.1% | 14.26 ± 0.2% | not timed | not timed | 3497.89 ± 1.1% | | 1.00 | 1.57 | 245.21 |
| imported/sherlock/no-match-uncommon | 0 | 21726.99 ± 0.5% | not timed | not timed | 19628.71 ± 0.8% | 36039.75 ± 1.5% | not timed | not timed | 21740.22 ± 0.3% | | 1.00 | 1.11 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19471.59 ± 0.5% | not timed | not timed | 19568.14 ± 0.3% | 1243.32 ± 0.8% | not timed | not timed | 19487.46 ± 0.6% | | 1.00 | 1.00 | 15.66 |
| imported/sherlock/no-match-really-common | 0 | 15274.26 ± 0.4% | not timed | not timed | 18802.57 ± 0.8% | 1237.30 ± 0.7% | not timed | not timed | 15280.93 ± 0.4% | | 1.00 | 0.81 | 12.34 |
| imported/sherlock/the-lower | 21654 | 2203.03 ± 1.0% | not timed | not timed | 2337.39 ± 0.5% | 241.26 ± 15.2% | not timed | not timed | 2198.31 ± 0.9% | | 1.00 | 0.94 | 9.13 |
| imported/sherlock/the-upper | 2223 | 12069.23 ± 2.3% | not timed | not timed | 13528.20 ± 0.7% | 2564.58 ± 14.3% | not timed | not timed | 12117.17 ± 1.6% | | 1.00 | 0.89 | 4.71 |
| imported/sherlock/the-casei | 23961 | 1909.22 ± 0.5% | not timed | not timed | 1317.84 ± 0.5% | 35.09 ± 33.4% | not timed | not timed | 1907.81 ± 1.1% | | 1.00 | 1.45 | 54.41 |
| imported/sherlock/everything-greedy | 581881 | 279.57 ± 1.1% | not timed | not timed | 164.15 ± 0.4% | 28.92 ± 24.8% | not timed | not timed | 278.94 ± 0.2% | | 1.00 | 1.70 | 9.67 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.80 ± 0.4% | not timed | not timed | 213.57 ± 0.3% | 32.94 ± 0.0% | not timed | not timed | 490.52 ± 0.3% | | 1.00 | 2.30 | 14.93 |
| imported/sherlock/letters | 447175 | 60.16 ± 8.5% | not timed | not timed | 32.94 ± 0.1% | 5.24 ± 19.2% | not timed | not timed | 59.85 ± 7.0% | | 1.01 | 1.83 | 11.49 |
| imported/sherlock/letters-upper | 14180 | 441.92 ± 1.3% | not timed | not timed | 372.68 ± 0.1% | 29.71 ± 16.9% | not timed | not timed | 445.21 ± 0.2% | | 0.99 | 1.19 | 14.87 |
| imported/sherlock/letters-lower | 432995 | 61.03 ± 0.9% | not timed | not timed | 33.76 ± 0.1% | 6.85 ± 42.8% | not timed | not timed | 61.11 ± 0.4% | | 1.00 | 1.81 | 8.92 |
| imported/sherlock/words | 447639 | 113.30 ± 0.9% | not timed | not timed | 82.83 ± 0.2% | 13.77 ± 30.6% | not timed | not timed | 113.48 ± 0.2% | | 1.00 | 1.37 | 8.22 |
| imported/sherlock/before-holmes | 4073 | 10349.46 ± 0.6% | not timed | not timed | 8451.49 ± 0.2% | 24.13 ± 1.5% | not timed | not timed | 10349.84 ± 0.6% | | 1.00 | 1.22 | 428.90 |
| imported/sherlock/before-after-holmes | 2593 | 9668.29 ± 0.2% | not timed | not timed | 9561.60 ± 0.3% | 23.81 ± 0.8% | not timed | not timed | 9717.29 ± 0.6% | | 0.99 | 1.01 | 406.08 |
| imported/sherlock/holmes-cochar-watson | 150 | 5240.80 ± 0.3% | not timed | not timed | 3434.02 ± 0.3% | 31.06 ± 0.3% | not timed | not timed | 5241.34 ± 0.3% | | 1.00 | 1.53 | 168.73 |
| imported/sherlock/holmes-coword-watson | 14309 | 1263.76 ± 2.8% | not timed | not timed | 1122.63 ± 0.2% | 6.79 ± 0.2% | not timed | not timed | 1274.53 ± 2.7% | | 0.99 | 1.13 | 186.12 |
| imported/sherlock/quotes | 14437 | 1449.87 ± 0.2% | not timed | not timed | 1751.40 ± 0.9% | 35.18 ± 0.2% | not timed | not timed | 1455.22 ± 0.1% | | 1.00 | 0.83 | 41.22 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17375.29 ± 0.3% | not timed | not timed | 16098.12 ± 0.2% | 36.67 ± 0.1% | not timed | not timed | 17336.82 ± 0.3% | | 1.00 | 1.08 | 473.85 |
| imported/sherlock/word-ending-n | 35297 | 472.11 ± 0.3% | not timed | not timed | 409.86 ± 0.1% | 23.45 ± 27.0% | not timed | not timed | 473.46 ± 1.1% | | 1.00 | 1.15 | 20.13 |
| imported/sherlock/repeated-class-negation | 2130 | 12573.17 ± 0.8% | not timed | not timed | 10846.24 ± 0.7% | 11.60 ± 0.3% | not timed | not timed | 12556.02 ± 0.7% | | 1.00 | 1.16 | 1083.98 |
| imported/sherlock/ing-suffix | 20547 | 561.04 ± 0.4% | not timed | not timed | 516.56 ± 0.2% | 28.86 ± 0.2% | not timed | not timed | 559.25 ± 0.4% | | 1.00 | 1.09 | 19.44 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1658.24 ± 0.5% | not timed | not timed | 2098.86 ± 0.2% | 20.52 ± 0.2% | not timed | not timed | 1662.42 ± 0.2% | | 1.00 | 0.79 | 80.80 |
| opt/accelerate/whole-line | 239963 | 458.28 ± 0.3% | not timed | not timed | 375.31 ± 0.4% | 92.85 ± 13.9% | not timed | not timed | 457.27 ± 0.1% | | 1.00 | 1.22 | 4.94 |
| opt/accelerate/non-dna | 16745 | 429.23 ± 0.5% | not timed | not timed | 399.35 ± 2.2% | 29.56 ± 46.8% | not timed | not timed | 431.17 ± 1.0% | | 1.00 | 1.07 | 14.52 |
| opt/backtrack/words-english | 40536 | 131.07 ± 0.3% | not timed | not timed | 94.33 ± 0.2% | 20.01 ± 8.7% | not timed | not timed | 131.18 ± 1.8% | | 1.00 | 1.39 | 6.55 |
| opt/fixed-length/too-small-ascii | 0 | 1331.34 ± 1.1% | not timed | not timed | 694.96 ± 0.9% | 80.20 ± 0.4% | not timed | not timed | 1344.67 ± 3.0% | | 0.99 | 1.92 | 16.60 |
| opt/fixed-length/too-big-ascii | 0 | 10364.41 ± 0.6% | not timed | not timed | 5812.49 ± 0.1% | 125.03 ± 3.0% | not timed | not timed | 10483.56 ± 0.6% | | 0.99 | 1.78 | 82.89 |
| opt/fixed-length/go33484-1 | 0 | 2005265.94 ± 0.7% | not timed | not timed | 1096649.89 ± 0.2% | 61676.77 ± 0.5% | not timed | not timed | 2001843.32 ± 0.9% | | 1.00 | 1.83 | 32.51 |
| opt/fixed-length/go33484-2 | 0 | 2008606.10 ± 0.7% | not timed | not timed | 1099394.54 ± 0.2% | 32041.78 ± 1.1% | not timed | not timed | 2002092.26 ± 0.3% | | 1.00 | 1.83 | 62.69 |
| opt/fixed-length/go33484-3 | 0 | 200891.00 ± 0.8% | not timed | not timed | 109718.02 ± 0.1% | 763.53 ± 0.2% | not timed | not timed | 199339.72 ± 0.7% | | 1.01 | 1.83 | 263.11 |
| opt/literal-alt/one-pattern | 1 | 561.38 ± 1.6% | not timed | not timed | 545.62 ± 0.1% | 0.40 ± 0.3% | not timed | not timed | 561.38 ± 1.8% | | 1.00 | 1.03 | 1405.30 |
| opt/onepass/fn-predicate | 916 | 372.69 ± 0.6% | not timed | not timed | 334.94 ± 0.5% | 199.41 ± 15.3% | not timed | not timed | 374.73 ± 0.8% | | 0.99 | 1.11 | 1.87 |
| opt/onepass/first-three-words-english | 35128 | 183.92 ± 2.8% | not timed | not timed | 198.35 ± 0.1% | 75.02 ± 14.1% | not timed | not timed | 184.20 ± 2.7% | | 1.00 | 0.93 | 2.45 |
| opt/prefilter/literal-english | 1 | 18992.21 ± 0.2% | not timed | not timed | 19361.23 ± 0.8% | 17248.75 ± 0.7% | not timed | not timed | 19025.34 ± 0.3% | | 1.00 | 0.98 | 1.10 |
| opt/prefilter/literal-casei-english | 1 | 13304.07 ± 0.4% | not timed | not timed | 4301.04 ± 0.2% | 32.68 ± 0.2% | not timed | not timed | 13310.66 ± 0.3% | | 1.00 | 3.09 | 407.07 |
| opt/prefilter/literal-russian | 1 | 20786.59 ± 0.7% | not timed | not timed | 19492.39 ± 0.4% | 3327.06 ± 0.2% | not timed | not timed | 20815.67 ± 0.5% | | 1.00 | 1.07 | 6.25 |
| opt/prefilter/literal-casei-russian | 1 | 8557.58 ± 0.5% | not timed | not timed | 3854.61 ± 0.2% | 31.76 ± 0.4% | not timed | not timed | 8563.97 ± 0.2% | | 1.00 | 2.22 | 269.46 |
| opt/prefilter/rust-functions | 948 | 6807.01 ± 0.2% | not timed | not timed | 8890.71 ± 0.6% | 1864.13 ± 0.6% | not timed | not timed | 6810.86 ± 0.3% | | 1.00 | 0.77 | 3.65 |
| opt/reverse-anchored/word-end | 1 | 29586244.04 ± 0.2% | not timed | not timed | 20771914.92 ± 0.4% | 50.26 ± 0.3% | not timed | not timed | 29514366.73 ± 0.1% | | 1.00 | 1.42 | 588681.05 |
| opt/reverse-inner/holmes | 2593 | 9682.98 ± 0.8% | not timed | not timed | 9542.33 ± 0.5% | 24.15 ± 2.1% | not timed | not timed | 9736.60 ± 0.8% | | 0.99 | 1.01 | 401.02 |
| opt/reverse-inner/email | 47 | 35617.47 ± 1.3% | not timed | not timed | 44664.89 ± 1.4% | 32.44 ± 0.2% | not timed | not timed | 35989.33 ± 1.9% | | 0.99 | 0.80 | 1098.06 |
| opt/reverse-inner/factored-prefix | 3542 | 592.95 ± 1.0% | not timed | not timed | 597.56 ± 0.0% | 12.55 ± 0.1% | not timed | not timed | 591.83 ± 0.5% | | 1.00 | 0.99 | 47.24 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20365.73 ± 0.1% | not timed | not timed | 615.58 ± 0.5% | 75.02 ± 0.1% | not timed | not timed | 20609.03 ± 0.1% | | 0.99 | 33.08 | 271.47 |
| opt/reverse-inner/no-quadratic-forward | 0 | 674.42 ± 4.1% | not timed | not timed | 288.03 ± 0.3% | 24.88 ± 0.1% | not timed | not timed | 670.22 ± 4.6% | | 1.01 | 2.34 | 27.10 |
| opt/reverse-suffix/holmes | 4073 | 10324.03 ± 0.4% | not timed | not timed | 8401.39 ± 0.1% | 23.87 ± 2.4% | not timed | not timed | 10331.11 ± 0.5% | | 1.00 | 1.23 | 432.49 |
| opt/reverse-suffix/no-quadratic | 0 | 20461.58 ± 0.3% | not timed | not timed | 612.83 ± 0.2% | 74.99 ± 0.1% | not timed | not timed | 20602.83 ± 0.3% | | 0.99 | 33.39 | 272.87 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.06 ± 4.4% | not timed | not timed | 134.87 ± 0.2% | 13.30 ± 14.3% | not timed | not timed | 158.68 ± 2.5% | | 1.01 | 1.19 | 12.04 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 160.79 ± 2.7% | not timed | not timed | 131.88 ± 0.2% | 13.75 ± 14.2% | not timed | not timed | 160.34 ± 11.0% | | 1.00 | 1.22 | 11.69 |
| reported/i1095-word-repetition/unicode-search | 512 | 202.35 ± 22.4% | not timed | not timed | 0.55 ± 0.4% | 112.13 ± 6.8% | not timed | not timed | 205.47 ± 25.3% | | 0.98 | 370.19 | 1.80 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.61 ± 0.2% | not timed | not timed | 293.07 ± 0.1% | 103.40 ± 0.3% | not timed | not timed | 312.64 ± 0.2% | | 1.03 | 1.10 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10224.83 ± 0.6% | not timed | not timed | 4466.47 ± 11.0% | 11.49 ± 0.3% | not timed | not timed | 10232.59 ± 18.4% | | 1.00 | 2.29 | 889.58 |
| reported/i13-subset-regex/original-unicode | 4094 | 10197.31 ± 0.9% | not timed | not timed | 250.23 ± 3.2% | 11.51 ± 0.2% | not timed | not timed | 10224.43 ± 1.1% | | 1.00 | 40.75 | 885.64 |
| reported/i13-subset-regex/big-ascii | 1955 | 9684.57 ± 2.6% | not timed | not timed | 67.95 ± 3.6% | 9.86 ± 0.2% | not timed | not timed | 9645.57 ± 2.1% | | 1.00 | 142.52 | 982.24 |
| reported/i13-subset-regex/big-unicode | 1955 | 9639.50 ± 6.1% | not timed | not timed | 12.29 ± 54.9% | 9.84 ± 1.0% | not timed | not timed | 9732.47 ± 2.0% | | 0.99 | 784.39 | 979.29 |
| reported/i13-subset-regex/huge-ascii | 55 | 9158.27 ± 3.5% | not timed | not timed | 11.01 ± 0.0% | 8.77 ± 0.2% | not timed | not timed | 9202.41 ± 2.7% | | 1.00 | 832.12 | 1044.15 |
| reported/i13-subset-regex/huge-unicode | 55 | 9152.17 ± 2.6% | not timed | not timed | 10.99 ± 0.3% | 8.79 ± 0.1% | not timed | not timed | 9236.57 ± 2.3% | | 0.99 | 832.81 | 1041.42 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.87 ± 0.0% | not timed | not timed | 11.04 ± 0.0% | 8.78 ± 0.2% | not timed | not timed | 5.83 ± 0.1% | | 1.01 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.87 ± 0.1% | not timed | not timed | 10.95 ± 0.4% | 8.76 ± 0.3% | not timed | not timed | 5.84 ± 0.1% | | 1.01 | 0.54 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 482.02 ± 0.3% | not timed | not timed | 104.58 ± 0.2% | 6.64 ± 0.2% | not timed | not timed | 480.77 ± 0.3% | | 1.00 | 4.61 | 72.59 |
| reported/i787-keywords/opt-ascii | 5674 | 481.79 ± 0.2% | not timed | not timed | 272.54 ± 0.1% | 10.31 ± 0.2% | not timed | not timed | 481.47 ± 0.3% | | 1.00 | 1.77 | 46.73 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.1% | not timed | not timed | 4.99 ± 0.4% | 0.05 ± 0.4% | not timed | not timed | 7.11 ± 0.3% | | 1.01 | 1.44 | 146.48 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.1% | not timed | not timed | 2.77 ± 0.1% | 0.01 ± 0.2% | not timed | not timed | 3.42 ± 0.1% | | 1.01 | 1.24 | 269.96 |
| slow/quadratic-haystack-1x | 100 | 22.57 ± 7.2% | not timed | not timed | 10.09 ± 0.2% | 1.01 ± 13.8% | not timed | not timed | 22.65 ± 1.4% | | 1.00 | 2.24 | 22.25 |
| slow/quadratic-haystack-2x | 200 | 20.07 ± 0.6% | not timed | not timed | 5.54 ± 0.0% | 0.54 ± 1.0% | not timed | not timed | 20.03 ± 7.1% | | 1.00 | 3.62 | 36.87 |
| unicode/codepoints/any-one | 1112064 | 291.50 ± 0.2% | not timed | not timed | 177.49 ± 0.0% | 18.27 ± 15.3% | not timed | not timed | 291.94 ± 0.4% | | 1.00 | 1.64 | 15.95 |
| unicode/codepoints/any-all | 4382592 | 292.19 ± 0.2% | not timed | not timed | 246.38 ± 0.2% | 117.63 ± 0.1% | not timed | not timed | 291.88 ± 0.2% | | 1.00 | 1.19 | 2.48 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.72 ± 2.6% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 604.38 ± 0.4% | not timed | not timed | 616.15 ± 0.2% | 135.44 ± 0.4% | not timed | not timed | 604.07 ± 0.4% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.07 ± 0.4% | not timed | not timed | 39.02 ± 0.2% | 3.94 ± 0.5% | not timed | not timed | 45.12 ± 0.3% | | 1.00 | 1.15 | 11.44 |
| unicode/overlapping-words/english | 6156 | 20.03 ± 2.6% | not timed | not timed | 3.00 ± 0.1% | 2.34 ± 0.2% | not timed | not timed | 18.12 ± 0.2% | | 1.11 | 6.68 | 8.55 |
| unicode/overlapping-words/russian | 5710 | 9.90 ± 5.9% | not timed | not timed | 2.86 ± 0.3% | 6.27 ± 11.0% | not timed | not timed | 8.99 ± 0.5% | | 1.10 | 3.46 | 1.58 |
| unicode/word/boundary-any-english | 450561 | 125.62 ± 1.7% | not timed | not timed | 82.94 ± 0.2% | 11.33 ± 16.0% | not timed | not timed | 125.77 ± 0.7% | | 1.00 | 1.51 | 11.09 |
| unicode/word/boundary-long-english | 3466 | 607.89 ± 0.5% | not timed | not timed | 604.32 ± 0.3% | 32.70 ± 0.6% | not timed | not timed | 607.47 ± 0.4% | | 1.00 | 1.01 | 18.59 |
| unicode/word/around-holmes-english | 27 | 17715.86 ± 0.6% | not timed | not timed | 18917.64 ± 0.5% | 22.01 ± 1.1% | not timed | not timed | 17648.10 ± 0.8% | | 1.00 | 0.94 | 804.80 |
| wild/bibleref/long | 874 | 567.23 ± 0.2% | not timed | not timed | 583.34 ± 0.2% | 6.83 ± 0.2% | not timed | not timed | 565.66 ± 0.1% | | 1.00 | 0.97 | 83.10 |
| wild/bibleref/short | 30 | 28.00 ± 5.3% | not timed | not timed | 31.40 ± 0.1% | 14.02 ± 11.8% | not timed | not timed | 27.99 ± 5.0% | | 1.00 | 0.89 | 2.00 |
| wild/bibleref/line | 874 | 397.01 ± 1.7% | not timed | not timed | 217.14 ± 0.1% | 9.25 ± 8.8% | not timed | not timed | 395.62 ± 0.1% | | 1.00 | 1.83 | 42.93 |
| wild/caddy/caddy | 6 | 414.45 ± 3.2% | not timed | not timed | 244.28 ± 0.2% | 68.53 ± 14.5% | not timed | not timed | 413.66 ± 0.3% | | 1.00 | 1.70 | 6.05 |
| wild/dot-star-capture/rust-src-tools | 6 | 1061.76 ± 1.1% | not timed | not timed | 344.70 ± 0.3% | 13.53 ± 0.3% | not timed | not timed | 1061.71 ± 0.4% | | 1.00 | 3.08 | 78.48 |
| wild/ruff/noqa | 84 | 444.24 ± 0.3% | not timed | not timed | 464.99 ± 0.2% | 19.64 ± 2.0% | not timed | not timed | 443.89 ± 0.7% | | 1.00 | 0.96 | 22.61 |
| wild/ruff/unnecessary-coding-comment | 16 | 977.84 ± 0.7% | not timed | not timed | 703.92 ± 0.1% | 135.93 ± 10.8% | not timed | not timed | 979.64 ± 0.4% | | 1.00 | 1.39 | 7.19 |
| wild/ruff/string-quote-prefix | 2972 | 1411.54 ± 0.6% | not timed | not timed | 443.51 ± 0.2% | 373.86 ± 30.0% | not timed | not timed | 1412.20 ± 0.7% | | 1.00 | 3.18 | 3.78 |
| wild/ruff/space-around-operator | 1224378 | 222.74 ± 2.0% | not timed | not timed | 188.11 ± 0.0% | 17.70 ± 5.5% | not timed | not timed | 223.09 ± 5.3% | | 1.00 | 1.18 | 12.59 |
| wild/ruff/shebang | 282 | 1020.59 ± 0.5% | not timed | not timed | 327.97 ± 0.1% | 111.24 ± 15.2% | not timed | not timed | 1020.50 ± 0.4% | | 1.00 | 3.11 | 9.17 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13546.26 ± 0.3% | not timed | not timed | 13784.57 ± 0.6% | 6898.66 ± 0.4% | not timed | not timed | 13523.47 ± 0.3% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12860.35 ± 0.3% | not timed | not timed | 13432.30 ± 0.6% | 6398.37 ± 0.5% | not timed | not timed | 12850.63 ± 0.3% | | 1.00 | 0.96 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12625.53 ± 0.5% | not timed | not timed | 13592.24 ± 0.9% | 6596.96 ± 0.7% | not timed | not timed | 12642.87 ± 0.5% | | 1.00 | 0.93 | 1.91 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9734.93 ± 0.2% | not timed | not timed | 13512.63 ± 0.6% | 6724.86 ± 1.5% | not timed | not timed | 9728.86 ± 0.2% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 461.25 ± 0.3% | not timed | not timed | 65.15 ± 0.3% | 2.21 ± 0.7% | not timed | not timed | 460.52 ± 1.0% | | 1.00 | 7.08 | 208.73 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 9.0% | not timed | not timed | 0.01 ± 1.0% | 0.01 ± 20.5% | not timed | not timed | 0.03 ± 7.1% | | 0.99 | 3.06 | 4.10 |
| dictionary/compile/english-15 | 1 | 0.34 ± 0.5% | not timed | not timed | 0.07 ± 0.9% | 0.10 ± 10.8% | not timed | not timed | 0.34 ± 32.4% | | 1.00 | 4.94 | 3.41 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 0.6% | not timed | not timed | 0.02 ± 1.1% | 35.24 ± 4.3% | not timed | not timed | 0.22 ± 2.3% | | 1.02 | 11.95 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.52 ± 2.5% | not timed | not timed | 11.55 ± 0.2% | 54.52 ± 19.4% | not timed | not timed | 46.32 ± 6.1% | | 1.00 | 4.03 | 0.85 |
| reported/i787-keywords/compile | 1 | 34.98 ± 4.4% | not timed | not timed | 2.11 ± 0.8% | 16.44 ± 37.1% | not timed | not timed | 35.77 ± 0.8% | | 0.98 | 16.55 | 2.13 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 368.10 ± 1.6% | not timed | not timed | 119.94 ± 0.3% | 568.55 ± 9.8% | not timed | not timed | 371.41 ± 1.7% | | 0.99 | 3.07 | 0.65 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.19 ± 2.4% | not timed | not timed | 4.07 ± 0.9% | 43.26 ± 16.6% | not timed | not timed | 45.42 ± 21.3% | | 0.99 | 11.11 | 1.04 |
| unicode/compile/one-letter | 53 | 6.48 ± 5.1% | not timed | not timed | 4.53 ± 0.4% | 64.74 ± 10.1% | not timed | not timed | 6.54 ± 13.6% | | 0.99 | 1.43 | 0.10 |
| unicode/compile/fifty-letters | 1 | 0.99 ± 16.0% | not timed | not timed | 0.10 ± 7.7% | 65.09 ± 6.4% | not timed | not timed | 1.01 ± 17.3% | | 0.98 | 10.07 | 0.0153 |
| unicode/compile/fifty-letters-ascii | 1 | 221.52 ± 3.9% | not timed | not timed | 52.76 ± 0.3% | 194.82 ± 31.4% | not timed | not timed | 225.31 ± 6.9% | | 0.98 | 4.20 | 1.14 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 349.49 ± 15.5% | not timed | not timed | 47.70 ± 0.3% | 670.06 ± 23.3% | not timed | not timed | 356.39 ± 4.6% | | 0.98 | 7.33 | 0.52 |
| unicode/compile/match-every-line-ascii | 4 | 607.90 ± 7.8% | not timed | not timed | 145.68 ± 0.2% | 665.21 ± 31.3% | not timed | not timed | 630.08 ± 0.6% | | 0.96 | 4.17 | 0.91 |
| unicode/compile/negated-class-matches-codepoint | 1 | 313.04 ± 1.8% | not timed | not timed | 51.41 ± 0.2% | 1199.44 ± 33.3% | not timed | not timed | 314.19 ± 10.9% | | 1.00 | 6.09 | 0.26 |
| wild/bibleref/compile | 3 | 5.78 ± 1.5% | not timed | not timed | 1.89 ± 0.4% | 30.86 ± 4.2% | not timed | not timed | 5.78 ± 1.6% | | 1.00 | 3.05 | 0.19 |
| wild/url/compile | 1 | 0.55 ± 13.1% | not timed | not timed | 0.14 ± 0.4% | 0.41 ± 21.6% | not timed | not timed | 0.55 ± 5.0% | | 1.00 | 3.83 | 1.35 |

