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
| literal: a word | 217 | 19067.19 ± 1.8% | 10704.39 ± 0.7% | 29.34 ± 0.5% | 17893.01 ± 2.9% | 9074.14 ± 9.6% | 17.35 ± 0.5% | 86.68 ± 0.2% | 19004.06 ± 1.5% | 1.78 | 1.00 | 1.07 | 2.10 |
| literal: a word that is not there | 0 | 21301.91 ± 1.0% | 9824.64 ± 1.2% | 29.32 ± 0.5% | 19389.64 ± 1.3% | 28293.38 ± 2.1% | 17.14 ± 0.4% | 83.41 ± 0.4% | 21340.07 ± 2.2% | 2.17 | 1.00 | 1.10 | 0.75 |
| literal: one of four words | 661 | 6362.25 ± 0.5% | 1771.28 ± 0.1% | 15.64 ± 0.4% | 3938.36 ± 0.1% | 21.86 ± 0.2% | 5.21 ± 0.3% | 6.55 ± 0.1% | 6367.81 ± 0.2% | 3.59 | 1.00 | 1.62 | 291.08 |
| literal: a word in any case | 217 | 14116.06 ± 0.4% | 1905.35 ± 0.2% | 21.99 ± 0.2% | 3956.63 ± 0.1% | 37.91 ± 0.3% | refused | differs | 14132.83 ± 0.8% | 7.41 | 1.00 | 3.57 | 372.35 |
| literal: an href attribute | 33 | 15520.38 ± 1.0% | 616.45 ± 0.1% | 27.17 ± 0.4% | 16988.43 ± 1.2% | 2245.36 ± 0.7% | 13.26 ± 0.1% | 76.00 ± 0.3% | 15599.51 ± 1.3% | 25.18 | 0.99 | 0.91 | 6.91 |
| literal: a word, second text | 123 | 19544.62 ± 0.8% | 4554.61 ± 0.5% | 28.84 ± 0.3% | 18489.24 ± 2.6% | 7746.93 ± 4.6% | 19.53 ± 0.4% | 71.11 ± 0.4% | 19543.21 ± 1.6% | 4.29 | 1.00 | 1.06 | 2.52 |
| class: two capitalized words | 1331 | 1150.87 ± 3.2% | 607.50 ± 0.3% | 27.24 ± 0.4% | 585.23 ± 0.2% | 40.44 ± 6.7% | 14.72 ± 0.3% | 69.10 ± 0.1% | 1151.47 ± 0.5% | 1.89 | 1.00 | 1.97 | 28.46 |
| class: a word that ends in ing | 3399 | 580.16 ± 0.1% | 579.78 ± 0.3% | 18.81 ± 0.1% | 547.30 ± 0.2% | 29.54 ± 1.1% | 8.10 ± 0.2% | 18.38 ± 0.2% | 580.50 ± 0.6% | 1.00 | 1.00 | 1.06 | 19.64 |
| class: a word in capitals | 2332 | 1532.94 ± 0.5% | 610.28 ± 0.1% | 28.59 ± 0.6% | 571.91 ± 0.1% | 43.36 ± 6.4% | 17.11 ± 0.2% | 84.15 ± 0.2% | 1537.58 ± 0.3% | 2.51 | 1.00 | 2.68 | 35.35 |
| class: a number | 8288 | 2615.37 ± 0.4% | 839.01 ± 0.1% | 28.27 ± 0.3% | 1734.25 ± 0.2% | 42.03 ± 9.9% | 0.56 ± 0.1% | 57.40 ± 0.4% | 2627.48 ± 0.6% | 3.12 | 1.00 | 1.51 | 62.22 |
| class: two capitalized words, second text | 5359 | 525.31 ± 0.4% | 531.05 ± 0.2% | 24.63 ± 0.4% | 484.56 ± 0.2% | 34.91 ± 14.4% | 16.62 ± 0.5% | 64.25 ± 0.3% | 523.61 ± 0.2% | 0.99 | 1.00 | 1.08 | 15.05 |
| other: a word between two words | 6104 | 778.87 ± 0.3% | 601.53 ± 0.1% | 24.62 ± 0.3% | 735.12 ± 0.1% | 108.50 ± 12.3% | 11.18 ± 0.2% | 70.13 ± 0.2% | 780.36 ± 0.4% | 1.29 | 1.00 | 1.06 | 7.18 |
| other: a number before a unit, second text | 1481 | 6150.79 ± 0.3% | 1136.85 ± 0.2% | 27.55 ± 0.1% | 5679.03 ± 0.4% | 40.65 ± 14.9% | 17.77 ± 0.3% | 67.45 ± 0.4% | 6163.26 ± 0.9% | 5.41 | 1.00 | 1.08 | 151.33 |
| other: a heading's start tag | 110 | 13957.69 ± 1.1% | 748.18 ± 0.3% | 28.29 ± 0.3% | 1707.13 ± 0.2% | 1579.58 ± 6.0% | 16.23 ± 0.7% | 89.76 ± 0.3% | 13975.51 ± 1.4% | 18.66 | 1.00 | 8.18 | 8.84 |
| other: a whole word | 217 | 15963.20 ± 1.2% | 607.10 ± 0.1% | 29.51 ± 0.3% | 14564.22 ± 0.4% | 49.32 ± 0.2% | 13.36 ± 0.3% | 56.51 ± 0.7% | 16030.22 ± 1.9% | 26.29 | 1.00 | 1.10 | 323.67 |
| other: a line's first word, second text | 3716 | 2559.16 ± 0.5% | 596.54 ± 0.1% | 31.33 ± 0.4% | 1718.21 ± 0.5% | 62.10 ± 6.0% | refused | refused | 2571.17 ± 0.3% | 4.29 | 1.00 | 1.49 | 41.21 |
| other: fourteen octets before an x | 87 | 21837.01 ± 0.2% | 248.60 ± 0.6% | 7.56 ± 0.2% | 3957.95 ± 1.2% | 10.63 ± 0.2% | differs | 17.83 ± 0.1% | 21759.05 ± 7.5% | 87.84 | 1.00 | 5.52 | 2054.90 |
| other: a Greek word | 21815 | 528.57 ± 0.4% | 420.48 ± 0.1% | 38.91 ± 0.1% | 289.59 ± 0.6% | 44.32 ± 7.8% | differs | refused | 531.19 ± 1.0% | 1.26 | 1.00 | 1.83 | 11.93 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.52 ± 0.3% | 29.52 ± 0.2% | 1.01 ± 0.1% | 19.69 ± 0.1% | 2.76 ± 0.4% | differs | 4.02 ± 0.2% | 29.52 ± 0.2% | 1.00 | 1.00 | 1.50 | 10.69 |
| a UUID | 32895 | 24.20 ± 0.2% | 24.15 ± 0.2% | 0.83 ± 0.1% | 15.09 ± 0.3% | 3.09 ± 0.4% | 0.72 ± 0.3% | 3.62 ± 0.5% | 24.17 ± 0.1% | 1.00 | 1.00 | 1.60 | 7.82 |
| an IPv4 address | 33176 | 38.26 ± 0.1% | 39.13 ± 0.1% | 2.30 ± 0.1% | 29.27 ± 0.2% | 6.61 ± 0.2% | differs | 4.13 ± 0.3% | 38.55 ± 0.2% | 0.98 | 0.99 | 1.31 | 5.79 |
| a date and time | 32954 | 34.22 ± 0.5% | 34.09 ± 0.2% | 1.62 ± 0.3% | 21.42 ± 0.3% | 7.02 ± 0.1% | 1.19 ± 0.2% | 7.11 ± 0.2% | 34.08 ± 0.1% | 1.00 | 1.00 | 1.60 | 4.88 |
| a field path | 32606 | 32.95 ± 0.3% | 32.96 ± 0.2% | 1.14 ± 0.3% | 23.06 ± 0.1% | 3.48 ± 0.7% | differs | 2.94 ± 0.4% | 32.94 ± 0.2% | 1.00 | 1.00 | 1.43 | 9.46 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.07 ± 0.1% | 11.07 ± 0.3% | 11.06 ± 0.2% | 11.42 ± 0.1% | 4.93 ± 1.3% | 0.91 ± 0.4% | none | 11.07 ± 0.1% | 1.00 | 1.00 | 0.97 | 2.25 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 213.96 ± 0.3% | 213.83 ± 0.1% | 255.35 ± 0.3% | 86.03 ± 0.6% | 218.03 ± 2.0% | 479.44 ± 1.3% | 3808.64 ± 1.7% | 213.70 ± 0.2% | 1.00 | 1.00 | 2.49 | 0.98 |
| a UUID | 62 | 147.87 ± 0.3% | 148.14 ± 0.2% | 167.01 ± 0.3% | 45.96 ± 0.4% | 98.36 ± 1.3% | 181.07 ± 1.5% | 4324.51 ± 0.4% | 147.96 ± 0.3% | 1.00 | 1.00 | 3.22 | 1.50 |
| an IPv4 address | 29 | 395.03 ± 0.5% | 396.75 ± 0.3% | 566.60 ± 0.4% | 76.67 ± 0.8% | 129.98 ± 11.4% | 291.73 ± 1.7% | 7623.15 ± 0.3% | 395.14 ± 0.3% | 1.00 | 1.00 | 5.15 | 3.04 |
| a date and time | 56 | 274.48 ± 1.1% | 274.73 ± 1.1% | 345.95 ± 0.9% | 71.58 ± 1.3% | 135.65 ± 0.6% | 316.06 ± 1.4% | 4904.22 ± 0.5% | 274.32 ± 0.3% | 1.00 | 1.00 | 3.83 | 2.02 |
| a field path | 39 | 214.57 ± 0.5% | 214.67 ± 0.5% | 256.31 ± 0.3% | 80.25 ± 1.0% | 202.34 ± 3.4% | 488.30 ± 1.7% | 4881.36 ± 0.8% | 214.43 ± 0.7% | 1.00 | 1.00 | 2.67 | 1.06 |
| literal: a word | 7 | 537.41 ± 0.4% | 573.67 ± 0.4% | 1021.83 ± 0.6% | 502.42 ± 0.4% | 627.70 ± 2.3% | 921.45 ± 0.3% | 30548.69 ± 0.1% | 538.25 ± 0.5% | 0.94 | 1.00 | 1.07 | 0.86 |
| literal: a word that is not there | 8 | 512.99 ± 0.5% | 549.86 ± 0.7% | 952.69 ± 0.6% | 458.40 ± 0.2% | 597.18 ± 1.4% | 881.71 ± 0.5% | 29197.90 ± 0.2% | 513.96 ± 0.6% | 0.93 | 1.00 | 1.12 | 0.86 |
| literal: one of four words | 26 | 221.08 ± 0.4% | 340.91 ± 0.6% | 462.31 ± 0.7% | 49.61 ± 1.1% | 240.21 ± 2.3% | 363.31 ± 0.4% | 15837.76 ± 0.1% | 221.50 ± 0.4% | 0.65 | 1.00 | 4.46 | 0.92 |
| literal: a word in any case | 11 | 414.22 ± 0.3% | 440.93 ± 0.3% | 659.80 ± 0.2% | 15.68 ± 0.4% | 640.11 ± 2.9% | refused | 23573.89 ± 0.3% | 414.74 ± 0.4% | 0.94 | 1.00 | 26.42 | 0.65 |
| literal: an href attribute | 12 | 288.87 ± 0.6% | 297.33 ± 0.5% | 385.05 ± 0.6% | 45.33 ± 0.4% | 496.72 ± 1.6% | 777.72 ± 1.7% | 21623.51 ± 0.2% | 288.99 ± 0.2% | 0.97 | 1.00 | 6.37 | 0.58 |
| literal: a word, second text | 10 | 471.90 ± 0.5% | 512.43 ± 0.5% | 841.92 ± 0.7% | 417.64 ± 0.1% | 535.72 ± 2.3% | 818.58 ± 0.5% | 27204.28 ± 0.2% | 472.49 ± 0.4% | 0.92 | 1.00 | 1.13 | 0.88 |
| class: two capitalized words | 23 | 413.02 ± 0.7% | 439.90 ± 0.8% | 653.80 ± 0.8% | 100.63 ± 0.2% | 499.77 ± 1.7% | 752.30 ± 0.5% | 6484.77 ± 0.7% | 414.01 ± 0.3% | 0.94 | 1.00 | 4.10 | 0.83 |
| class: a word that ends in ing | 9 | 504.58 ± 0.2% | 561.10 ± 0.3% | 984.86 ± 0.4% | 133.04 ± 0.3% | 752.45 ± 0.7% | 1111.42 ± 2.0% | 16011.37 ± 0.3% | 503.84 ± 0.2% | 0.90 | 1.00 | 3.79 | 0.67 |
| class: a word in capitals | 16 | 475.99 ± 0.2% | 512.53 ± 0.3% | 850.78 ± 0.1% | 135.91 ± 0.7% | 747.31 ± 5.7% | 1023.45 ± 0.5% | 8513.47 ± 0.5% | 476.50 ± 0.1% | 0.93 | 1.00 | 3.50 | 0.64 |
| class: a number | 6 | 600.24 ± 0.2% | 654.63 ± 0.7% | 1290.85 ± 0.1% | 42.03 ± 0.6% | 1385.68 ± 2.3% | 1889.31 ± 1.1% | 22861.84 ± 0.5% | 599.98 ± 0.3% | 0.92 | 1.00 | 14.28 | 0.43 |
| class: two capitalized words, second text | 23 | 413.44 ± 0.3% | 439.97 ± 0.4% | 654.65 ± 0.3% | 101.81 ± 1.5% | 494.56 ± 2.2% | 759.55 ± 0.6% | 6494.83 ± 0.7% | 413.26 ± 0.3% | 0.94 | 1.00 | 4.06 | 0.84 |
| other: a word between two words | 13 | 468.60 ± 0.3% | 484.10 ± 0.4% | 761.70 ± 0.4% | 136.16 ± 0.8% | 498.39 ± 1.5% | 807.65 ± 0.8% | 14792.86 ± 0.1% | 468.65 ± 0.3% | 0.97 | 1.00 | 3.44 | 0.94 |
| other: a number before a unit, second text | 15 | 374.75 ± 0.2% | 409.58 ± 0.3% | 599.52 ± 0.1% | 39.41 ± 0.4% | 627.81 ± 1.3% | 886.02 ± 0.7% | 15234.44 ± 0.2% | 375.09 ± 0.4% | 0.91 | 1.00 | 9.51 | 0.60 |
| other: a heading's start tag | 13 | 304.28 ± 0.3% | 309.41 ± 0.3% | 405.32 ± 0.2% | 44.26 ± 0.6% | 624.31 ± 1.2% | 859.54 ± 0.2% | 18057.71 ± 2.8% | 303.73 ± 0.2% | 0.98 | 1.00 | 6.87 | 0.49 |
| other: a whole word | 11 | 488.50 ± 0.3% | 515.79 ± 0.3% | 851.32 ± 0.4% | 120.54 ± 0.5% | 558.04 ± 2.9% | 828.35 ± 0.7% | 27116.53 ± 0.8% | 489.11 ± 0.4% | 0.95 | 1.00 | 4.05 | 0.88 |
| other: a line's first word, second text | 17 | 478.85 ± 0.4% | 507.60 ± 0.2% | 833.50 ± 0.1% | 129.56 ± 0.2% | 698.15 ± 1.8% | refused | refused | 480.16 ± 0.7% | 0.94 | 1.00 | 3.70 | 0.69 |
| other: fourteen octets before an x | 16 | 100.71 ± 0.3% | 142.86 ± 0.3% | 163.68 ± 0.7% | 15.09 ± 1.4% | 445.49 ± 2.0% | 406.71 ± 1.0% | 12726.81 ± 0.1% | 100.56 ± 0.5% | 0.70 | 1.00 | 6.68 | 0.23 |
| other: a Greek word | 8 | 409.61 ± 0.2% | 555.93 ± 0.2% | 987.49 ± 0.1% | 58.73 ± 0.6% | 1359.98 ± 1.7% | 1840.95 ± 0.8% | refused | 409.92 ± 0.4% | 0.74 | 1.00 | 6.97 | 0.30 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17209.52 ± 0.6% | not timed | not timed | 16044.38 ± 1.6% | 2068.32 ± 8.7% | not timed | not timed | 17041.98 ± 1.1% | | 1.01 | 1.07 | 8.32 |
| 01-literal/sherlock-casei-en | 522 | 11522.44 ± 4.9% | not timed | not timed | 3579.33 ± 0.2% | 32.40 ± 4.8% | not timed | not timed | 11649.38 ± 1.7% | | 0.99 | 3.22 | 355.68 |
| 01-literal/sherlock-ru | 724 | 17914.06 ± 1.0% | not timed | not timed | 17106.34 ± 0.8% | 1396.29 ± 12.6% | not timed | not timed | 17949.11 ± 0.5% | | 1.00 | 1.05 | 12.83 |
| 01-literal/sherlock-casei-ru | 746 | 6126.51 ± 0.3% | not timed | not timed | 3326.53 ± 0.1% | 31.61 ± 0.7% | not timed | not timed | 6142.00 ± 0.2% | | 1.00 | 1.84 | 193.84 |
| 01-literal/sherlock-zh | 30 | 18240.81 ± 1.0% | not timed | not timed | 18434.95 ± 2.1% | 2565.88 ± 10.4% | not timed | not timed | 18197.15 ± 1.0% | | 1.00 | 0.99 | 7.11 |
| 02-literal-alternate/sherlock-en | 714 | 6059.88 ± 0.8% | not timed | not timed | 3939.45 ± 0.5% | 16.60 ± 0.6% | not timed | not timed | 6100.42 ± 0.7% | | 0.99 | 1.54 | 365.07 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1955.73 ± 1.0% | not timed | not timed | 694.75 ± 0.3% | 11.09 ± 0.2% | not timed | not timed | 1961.76 ± 1.1% | | 1.00 | 2.81 | 176.38 |
| 02-literal-alternate/sherlock-ru | 899 | 5518.55 ± 0.1% | not timed | not timed | 3244.41 ± 0.2% | 22.55 ± 0.1% | not timed | not timed | 5523.55 ± 0.3% | | 1.00 | 1.70 | 244.68 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2046.16 ± 0.2% | not timed | not timed | 1229.24 ± 0.3% | 9.14 ± 0.2% | not timed | not timed | 2045.59 ± 0.4% | | 1.00 | 1.66 | 223.94 |
| 02-literal-alternate/sherlock-zh | 207 | 7300.32 ± 0.1% | not timed | not timed | 4147.75 ± 0.2% | 31.36 ± 7.8% | not timed | not timed | 7322.37 ± 0.6% | | 1.00 | 1.76 | 232.78 |
| 03-date/ascii | 111817 | 131.29 ± 0.8% | not timed | not timed | 96.14 ± 0.1% | 0.20 ± 2.6% | not timed | not timed | 131.81 ± 0.7% | | 1.00 | 1.37 | 649.19 |
| 04-ruff-noqa/real | 84 | 440.83 ± 0.2% | not timed | not timed | 461.46 ± 0.2% | 19.46 ± 0.5% | not timed | not timed | 441.03 ± 0.5% | | 1.00 | 0.96 | 22.65 |
| 04-ruff-noqa/tweaked | 44 | 834.38 ± 0.3% | not timed | not timed | 458.38 ± 0.1% | 361.67 ± 0.4% | not timed | not timed | 832.75 ± 0.1% | | 1.00 | 1.82 | 2.31 |
| 05-lexer-veryl/single | 124800 | 5.52 ± 4.2% | not timed | not timed | 4.95 ± 0.1% | 0.20 ± 6.3% | not timed | not timed | 5.55 ± 0.4% | | 0.99 | 1.12 | 27.08 |
| 06-cloud-flare-redos/original | 107 | 444.02 ± 0.1% | not timed | not timed | 214.53 ± 0.3% | 24.87 ± 0.1% | not timed | not timed | 444.31 ± 0.1% | | 1.00 | 2.07 | 17.85 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.39 ± 0.2% | not timed | not timed | 228.29 ± 0.1% | 26.65 ± 0.2% | not timed | not timed | 446.19 ± 0.1% | | 1.00 | 1.96 | 16.75 |
| 06-cloud-flare-redos/simplified-long | 10000 | 626.09 ± 25.0% | not timed | not timed | 255.17 ± 0.1% | 28.68 ± 0.1% | not timed | not timed | 627.48 ± 0.2% | | 1.00 | 2.45 | 21.83 |
| 07-unicode-character-data/parse-line | 558784 | 238.73 ± 1.2% | not timed | not timed | 168.72 ± 0.2% | 42.28 ± 0.6% | not timed | not timed | 237.51 ± 1.5% | | 1.01 | 1.41 | 5.65 |
| 08-words/all-english | 56691 | 125.72 ± 1.1% | not timed | not timed | 83.19 ± 0.3% | 12.36 ± 9.4% | not timed | not timed | 125.92 ± 0.6% | | 1.00 | 1.51 | 10.17 |
| 08-words/long-english | 839 | 620.96 ± 0.4% | not timed | not timed | 596.63 ± 0.2% | 32.37 ± 7.3% | not timed | not timed | 623.46 ± 0.2% | | 1.00 | 1.04 | 19.18 |
| 09-aws-keys/full | 0 | 988.66 ± 0.0% | not timed | not timed | 460.77 ± 0.1% | 64.40 ± 0.2% | not timed | not timed | 988.15 ± 0.1% | | 1.00 | 2.15 | 15.35 |
| 09-aws-keys/quick | 0 | 958.54 ± 0.2% | not timed | not timed | 978.38 ± 0.2% | 416.37 ± 1.3% | not timed | not timed | 962.43 ± 0.3% | | 1.00 | 0.98 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 578.26 ± 2.1% | not timed | not timed | 515.32 ± 0.5% | 19.41 ± 0.1% | not timed | not timed | 577.88 ± 1.9% | | 1.00 | 1.12 | 29.79 |
| 10-bounded-repeat/letters-ru | 3475 | 504.21 ± 1.2% | not timed | not timed | 478.29 ± 0.6% | 21.47 ± 11.3% | not timed | not timed | 504.76 ± 1.4% | | 1.00 | 1.05 | 23.48 |
| 10-bounded-repeat/context | 53 | 106.18 ± 1.5% | not timed | not timed | 65.60 ± 0.4% | 19.78 ± 0.3% | not timed | not timed | 106.22 ± 1.9% | | 1.00 | 1.62 | 5.37 |
| 10-bounded-repeat/capitals | 11 | 634.09 ± 8.4% | not timed | not timed | 617.59 ± 0.2% | 35.29 ± 0.2% | not timed | not timed | 635.50 ± 8.3% | | 1.00 | 1.03 | 17.97 |
| 11-unstructured-to-json/extract | 600 | 89.47 ± 0.8% | not timed | not timed | 77.97 ± 0.5% | 48.85 ± 0.7% | not timed | not timed | 88.93 ± 0.3% | | 1.01 | 1.15 | 1.83 |
| 12-dictionary/single | 1 | 559.90 ± 1.9% | not timed | not timed | 561.42 ± 0.1% | 0.41 ± 0.1% | not timed | not timed | 561.15 ± 1.3% | | 1.00 | 1.00 | 1378.98 |
| 14-quadratic/1x | 100 | 22.66 ± 1.5% | not timed | not timed | 9.91 ± 0.1% | 0.97 ± 3.5% | not timed | not timed | 22.52 ± 2.8% | | 1.01 | 2.29 | 23.29 |
| 14-quadratic/2x | 200 | 20.02 ± 1.2% | not timed | not timed | 5.54 ± 0.2% | 0.53 ± 0.7% | not timed | not timed | 19.96 ± 0.7% | | 1.00 | 3.61 | 37.70 |
| 14-quadratic/10x | 1000 | 12.42 ± 0.5% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.5% | not timed | not timed | 12.42 ± 0.5% | | 1.00 | 10.26 | 107.87 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.11 ± 0.7% | not timed | not timed | 0.34 ± 0.4% | 0.54 ± 2.0% | not timed | not timed | 1.11 ± 2.5% | | 1.00 | 3.26 | 2.06 |
| 04-ruff-noqa/compile-real | 1 | 103.91 ± 1.2% | not timed | not timed | 13.92 ± 0.4% | 135.85 ± 2.3% | not timed | not timed | 104.17 ± 0.3% | | 1.00 | 7.46 | 0.76 |
| 05-lexer-veryl/compile-single | 1 | 14.46 ± 0.8% | not timed | not timed | 2.52 ± 1.0% | 6.31 ± 2.3% | not timed | not timed | 14.49 ± 0.6% | | 1.00 | 5.73 | 2.29 |
| 07-unicode-character-data/compile | 1 | 115.32 ± 1.6% | not timed | not timed | 26.06 ± 0.2% | 35.17 ± 2.9% | not timed | not timed | 115.42 ± 1.0% | | 1.00 | 4.42 | 3.28 |
| 09-aws-keys/compile-full | 1 | 53.68 ± 0.5% | not timed | not timed | 8.28 ± 0.6% | 22.80 ± 0.7% | not timed | not timed | 53.78 ± 0.3% | | 1.00 | 6.48 | 2.35 |
| 09-aws-keys/compile-quick | 1 | 181.51 ± 1.6% | not timed | not timed | 47.75 ± 0.3% | 130.73 ± 2.4% | not timed | not timed | 181.66 ± 0.7% | | 1.00 | 3.80 | 1.39 |
| 10-bounded-repeat/compile-context | 1 | 63.66 ± 2.0% | not timed | not timed | 11.16 ± 0.3% | 15.82 ± 2.5% | not timed | not timed | 63.67 ± 2.3% | | 1.00 | 5.70 | 4.02 |
| 10-bounded-repeat/compile-capitals | 1 | 78.02 ± 0.4% | not timed | not timed | 8.06 ± 0.4% | 23.27 ± 1.7% | not timed | not timed | 77.56 ± 1.1% | | 1.01 | 9.68 | 3.35 |
| 11-unstructured-to-json/compile | 1 | 178.82 ± 0.5% | not timed | not timed | 40.58 ± 0.5% | 66.11 ± 3.2% | not timed | not timed | 178.12 ± 0.9% | | 1.00 | 4.41 | 2.70 |
| 12-dictionary/compile-single | 1 | 0.34 ± 1.7% | not timed | not timed | 0.07 ± 20.5% | 0.09 ± 16.4% | not timed | not timed | 0.35 ± 0.9% | | 0.98 | 5.07 | 3.66 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.58 ± 5.6% | not timed | not timed | 6.51 ± 0.1% | 0.57 ± 26.7% | not timed | not timed | 7.78 ± 0.6% | | 0.97 | 1.17 | 13.27 |
| dictionary/search/english-10 | 690 | 394.93 ± 6.1% | not timed | not timed | 166.37 ± 0.4% | 0.00 ± 0.4% | not timed | not timed | 427.79 ± 7.4% | | 0.92 | 2.37 | 146174.86 |
| dictionary/search/english-15 | 15 | 564.20 ± 1.8% | not timed | not timed | 562.05 ± 0.1% | 0.37 ± 0.1% | not timed | not timed | 565.78 ± 1.6% | | 1.00 | 1.00 | 1543.89 |
| folly/awyer-inn-busted | 1 | 21500.42 ± 0.2% | not timed | not timed | 143.10 ± 0.1% | 43.78 ± 0.2% | not timed | not timed | 21527.77 ± 0.2% | | 1.00 | 150.25 | 491.11 |
| folly/literal-never-match-rare | 0 | 20986.66 ± 0.3% | not timed | not timed | 19815.36 ± 0.5% | 40624.07 ± 0.5% | not timed | not timed | 21004.38 ± 0.4% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12839.39 ± 3.8% | not timed | not timed | 19758.32 ± 0.3% | 2191.90 ± 0.4% | not timed | not timed | 12862.59 ± 3.2% | | 1.00 | 0.65 | 5.86 |
| folly/literal-never-match-tricksy | 1 | 8867.14 ± 0.5% | not timed | not timed | 4409.53 ± 0.2% | 3045.27 ± 0.4% | not timed | not timed | 8862.13 ± 0.2% | | 1.00 | 2.01 | 2.91 |
| grep/every-line | 239963 | 1296.98 ± 0.7% | not timed | not timed | 949.40 ± 1.2% | 363.77 ± 15.9% | not timed | not timed | 1303.37 ± 0.6% | | 1.00 | 1.37 | 3.57 |
| grep/long-words-ascii | 5073 | 524.88 ± 0.4% | not timed | not timed | 468.81 ± 0.1% | 46.03 ± 6.1% | not timed | not timed | 524.98 ± 0.0% | | 1.00 | 1.12 | 11.40 |
| imported/leipzig/twain | 811 | 18878.83 ± 1.2% | not timed | not timed | 19387.73 ± 1.3% | 11813.84 ± 9.4% | not timed | not timed | 18889.47 ± 0.9% | | 1.00 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9628.27 ± 1.9% | not timed | not timed | 4239.47 ± 0.2% | 37.59 ± 0.5% | not timed | not timed | 9738.50 ± 2.0% | | 0.99 | 2.27 | 256.16 |
| imported/leipzig/shing | 1540 | 14304.18 ± 3.5% | not timed | not timed | 13386.01 ± 0.6% | 33.96 ± 0.1% | not timed | not timed | 14688.00 ± 3.3% | | 0.97 | 1.07 | 421.18 |
| imported/leipzig/huck-saw | 262 | 8188.36 ± 5.7% | not timed | not timed | 5583.23 ± 0.6% | 31.89 ± 0.3% | not timed | not timed | 8339.35 ± 3.3% | | 0.98 | 1.47 | 256.80 |
| imported/leipzig/word-ending-nn | 262 | 602.78 ± 0.5% | not timed | not timed | 616.77 ± 0.2% | 24.80 ± 0.4% | not timed | not timed | 604.34 ± 0.3% | | 1.00 | 0.98 | 24.31 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10107.74 ± 28.5% | not timed | not timed | 4375.85 ± 1.1% | 11.47 ± 1.1% | not timed | not timed | 10107.88 ± 25.6% | | 1.00 | 2.31 | 881.20 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7747.78 ± 1.8% | not timed | not timed | 5462.93 ± 0.6% | 16.81 ± 0.1% | not timed | not timed | 7841.88 ± 1.6% | | 0.99 | 1.42 | 460.78 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4142.63 ± 0.9% | not timed | not timed | 419.02 ± 0.9% | 11.09 ± 0.1% | not timed | not timed | 4152.10 ± 1.2% | | 1.00 | 9.89 | 373.47 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7247.25 ± 2.5% | not timed | not timed | 613.74 ± 0.1% | 11.11 ± 0.1% | not timed | not timed | 7252.69 ± 3.5% | | 1.00 | 11.81 | 652.57 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7021.06 ± 4.8% | not timed | not timed | 614.79 ± 0.1% | 9.74 ± 0.1% | not timed | not timed | 7189.92 ± 3.7% | | 0.98 | 11.42 | 721.08 |
| imported/leipzig/tom-river | 2 | 6378.60 ± 16.7% | not timed | not timed | 5096.45 ± 0.2% | 30.71 ± 0.2% | not timed | not timed | 6463.74 ± 1.6% | | 0.99 | 1.25 | 207.69 |
| imported/leipzig/ing | 78424 | 602.64 ± 1.0% | not timed | not timed | 570.13 ± 0.1% | 28.23 ± 4.4% | not timed | not timed | 603.44 ± 0.9% | | 1.00 | 1.06 | 21.34 |
| imported/leipzig/ing-whitespace | 55248 | 1916.52 ± 0.9% | not timed | not timed | 2061.64 ± 0.3% | 20.40 ± 2.6% | not timed | not timed | 1931.08 ± 1.0% | | 0.99 | 0.93 | 93.93 |
| imported/leipzig/awyer-inn | 209 | 6300.14 ± 0.7% | not timed | not timed | 4256.17 ± 0.4% | 22.72 ± 0.1% | not timed | not timed | 6326.51 ± 0.8% | | 1.00 | 1.48 | 277.34 |
| imported/leipzig/quotes-bounded | 8886 | 2364.86 ± 0.2% | not timed | not timed | 2958.30 ± 0.9% | 38.15 ± 0.1% | not timed | not timed | 2366.83 ± 0.8% | | 1.00 | 0.80 | 61.99 |
| imported/leipzig/non-ascii-alternate | 2 | 12689.49 ± 1.5% | not timed | not timed | 5636.31 ± 0.4% | 50.82 ± 0.1% | not timed | not timed | 12760.83 ± 1.3% | | 0.99 | 2.25 | 249.69 |
| imported/leipzig/math-symbols | 69 | 1985.87 ± 1.0% | not timed | not timed | 617.56 ± 0.0% | 36.47 ± 0.2% | not timed | not timed | 1979.94 ± 0.3% | | 1.00 | 3.22 | 54.46 |
| imported/leipzig/bounded-strings-ending-z | 0 | 558.79 ± 0.6% | not timed | not timed | 617.29 ± 0.1% | 22.47 ± 0.1% | not timed | not timed | 560.20 ± 0.3% | | 1.00 | 0.91 | 24.87 |
| imported/lh3lh3-reb/uri | 17549 | 910.81 ± 0.1% | not timed | not timed | 1071.23 ± 0.1% | 28.12 ± 2.3% | not timed | not timed | 911.08 ± 0.2% | | 1.00 | 0.85 | 32.39 |
| imported/lh3lh3-reb/email | 15057 | 1305.66 ± 0.1% | not timed | not timed | 1156.77 ± 0.2% | 30.84 ± 2.3% | not timed | not timed | 1306.96 ± 0.3% | | 1.00 | 1.13 | 42.33 |
| imported/lh3lh3-reb/date | 668 | 1090.53 ± 0.2% | not timed | not timed | 1038.38 ± 0.2% | 50.07 ± 3.8% | not timed | not timed | 1090.82 ± 0.3% | | 1.00 | 1.05 | 21.78 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 653.75 ± 0.4% | not timed | not timed | 421.79 ± 0.3% | 15.83 ± 1.4% | not timed | not timed | 652.80 ± 0.1% | | 1.00 | 1.55 | 41.29 |
| imported/mariomka/email | 92 | 23140.11 ± 0.7% | not timed | not timed | 28766.04 ± 1.3% | 32.76 ± 0.2% | not timed | not timed | 23097.16 ± 1.6% | | 1.00 | 0.80 | 706.32 |
| imported/mariomka/uri | 5301 | 5522.09 ± 1.1% | not timed | not timed | 6012.02 ± 0.8% | 32.70 ± 0.4% | not timed | not timed | 5523.24 ± 0.9% | | 1.00 | 0.92 | 168.85 |
| imported/mariomka/ip | 5 | 2561.48 ± 2.6% | not timed | not timed | 2945.28 ± 0.4% | 21.12 ± 0.5% | not timed | not timed | 2556.79 ± 3.4% | | 1.00 | 0.87 | 121.28 |
| imported/rsc/no-exponential | 0 | 598.52 ± 0.1% | not timed | not timed | 322.75 ± 0.3% | 23.81 ± 0.1% | not timed | not timed | 599.20 ± 0.1% | | 1.00 | 1.85 | 25.13 |
| imported/rsc/literal | 1 | 2132.78 ± 12.2% | not timed | not timed | 1610.10 ± 2.1% | 211.07 ± 15.8% | not timed | not timed | 2400.06 ± 13.4% | | 0.89 | 1.32 | 10.10 |
| imported/rsc/not-literal | 2 | 886.64 ± 0.2% | not timed | not timed | 732.07 ± 0.2% | 46.28 ± 0.7% | not timed | not timed | 887.44 ± 9.6% | | 1.00 | 1.21 | 19.16 |
| imported/rsc/match-class | 1 | 1744.33 ± 3.8% | not timed | not timed | 1584.69 ± 0.4% | 58.52 ± 14.5% | not timed | not timed | 1736.61 ± 0.3% | | 1.00 | 1.10 | 29.81 |
| imported/rsc/match-class-in-range | 1 | 1739.99 ± 0.1% | not timed | not timed | 2326.73 ± 0.6% | 59.81 ± 0.5% | not timed | not timed | 1737.12 ± 0.2% | | 1.00 | 0.75 | 29.09 |
| imported/rsc/match-class-unicode | 1 | 556.01 ± 0.1% | not timed | not timed | 379.01 ± 1.5% | 72.28 ± 8.1% | not timed | not timed | 556.85 ± 2.3% | | 1.00 | 1.47 | 7.69 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1442.41 ± 0.2% | not timed | not timed | 956.20 ± 0.2% | 226.60 ± 0.7% | not timed | not timed | 1438.55 ± 0.1% | | 1.00 | 1.51 | 6.37 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21591.70 ± 0.1% | not timed | not timed | 14256.84 ± 0.1% | 3412.78 ± 0.9% | not timed | not timed | 21604.75 ± 0.3% | | 1.00 | 1.51 | 6.33 |
| imported/rsc/anchored-literal-short-match | 4 | 718.76 ± 2.2% | not timed | not timed | 490.37 ± 0.3% | 81.51 ± 14.6% | not timed | not timed | 719.74 ± 5.1% | | 1.00 | 1.47 | 8.82 |
| imported/rsc/anchored-literal-long-match | 4 | 10795.33 ± 1.5% | not timed | not timed | 7415.48 ± 0.4% | 1263.53 ± 9.3% | not timed | not timed | 10778.86 ± 1.9% | | 1.00 | 1.46 | 8.54 |
| imported/rsc/one-pass-short | 17 | 414.46 ± 1.7% | not timed | not timed | 216.96 ± 0.4% | 30.88 ± 13.1% | not timed | not timed | 415.82 ± 6.8% | | 1.00 | 1.91 | 13.42 |
| imported/rsc/one-pass-short-not | 17 | 277.69 ± 2.3% | not timed | not timed | 223.04 ± 0.1% | 30.75 ± 13.6% | not timed | not timed | 279.97 ± 8.1% | | 0.99 | 1.25 | 9.03 |
| imported/rsc/one-pass-long-prefix | 26 | 379.58 ± 8.5% | not timed | not timed | 281.39 ± 0.7% | 95.60 ± 18.8% | not timed | not timed | 384.69 ± 2.4% | | 0.99 | 1.35 | 3.97 |
| imported/rsc/one-pass-long-prefix-not | 26 | 378.38 ± 2.5% | not timed | not timed | 281.46 ± 1.7% | 63.98 ± 18.0% | not timed | not timed | 384.85 ± 0.5% | | 0.98 | 1.34 | 5.91 |
| imported/rsc/long-needle1 | 31 | 21840.24 ± 0.1% | not timed | not timed | 20102.16 ± 0.1% | 3.76 ± 0.1% | not timed | not timed | 21846.09 ± 0.1% | | 1.00 | 1.09 | 5813.23 |
| imported/rsc/long-needle2 | 31 | 22058.38 ± 0.1% | not timed | not timed | 216.22 ± 0.2% | 3.76 ± 0.1% | not timed | not timed | 22051.89 ± 0.0% | | 1.00 | 102.02 | 5861.31 |
| imported/rsc/easy0-32 | 26 | 1378.46 ± 1.8% | not timed | not timed | 1640.68 ± 0.8% | 148.68 ± 16.4% | not timed | not timed | 1380.06 ± 0.3% | | 1.00 | 0.84 | 9.27 |
| imported/rsc/easy0-1k | 26 | 12836.78 ± 7.2% | not timed | not timed | 12606.18 ± 1.0% | 2298.98 ± 12.5% | not timed | not timed | 12846.32 ± 0.1% | | 1.00 | 1.02 | 5.58 |
| imported/rsc/easy0-32k | 26 | 22714.83 ± 0.9% | not timed | not timed | 20275.10 ± 0.1% | 18777.54 ± 0.2% | not timed | not timed | 22748.39 ± 0.1% | | 1.00 | 1.12 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21645.21 ± 4.2% | not timed | not timed | 19584.52 ± 3.4% | 37450.75 ± 3.6% | not timed | not timed | 21660.86 ± 2.1% | | 1.00 | 1.11 | 0.58 |
| imported/rsc/easy1-32 | 19 | 795.71 ± 2.3% | not timed | not timed | 636.25 ± 0.3% | 129.56 ± 17.9% | not timed | not timed | 802.61 ± 2.6% | | 0.99 | 1.25 | 6.14 |
| imported/rsc/easy1-1k | 19 | 16376.59 ± 2.3% | not timed | not timed | 13035.54 ± 0.2% | 2478.28 ± 17.5% | not timed | not timed | 16393.38 ± 1.9% | | 1.00 | 1.26 | 6.61 |
| imported/rsc/easy1-32k | 19 | 511698.88 ± 2.4% | not timed | not timed | 405519.44 ± 0.4% | 20447.89 ± 21.5% | not timed | not timed | 514383.52 ± 0.1% | | 0.99 | 1.26 | 25.02 |
| imported/rsc/easy1-1mb | 19 | 16452991.49 ± 0.2% | not timed | not timed | 13050935.26 ± 0.2% | 36352.48 ± 3.6% | not timed | not timed | 16475452.12 ± 0.2% | | 1.00 | 1.26 | 452.60 |
| imported/rsc/medium-32 | 27 | 774.54 ± 2.2% | not timed | not timed | 642.97 ± 0.4% | 69.57 ± 13.5% | not timed | not timed | 769.80 ± 0.4% | | 1.01 | 1.20 | 11.13 |
| imported/rsc/medium-1k | 27 | 13844.07 ± 0.5% | not timed | not timed | 11375.00 ± 0.2% | 72.28 ± 0.1% | not timed | not timed | 13719.48 ± 0.7% | | 1.01 | 1.22 | 191.54 |
| imported/rsc/medium-32k | 27 | 431753.31 ± 0.2% | not timed | not timed | 356715.16 ± 0.2% | 48.60 ± 0.1% | not timed | not timed | 429299.92 ± 0.2% | | 1.01 | 1.21 | 8883.99 |
| imported/rsc/medium-1mb | 27 | 13849095.08 ± 0.3% | not timed | not timed | 11446794.27 ± 0.3% | 48.39 ± 0.2% | not timed | not timed | 13741917.70 ± 0.2% | | 1.01 | 1.21 | 286198.57 |
| imported/rsc/hard-32 | 58 | 423.65 ± 2.0% | not timed | not timed | 365.10 ± 0.1% | 49.62 ± 7.4% | not timed | not timed | 423.24 ± 0.2% | | 1.00 | 1.16 | 8.54 |
| imported/rsc/hard-1k | 27 | 13558.74 ± 0.3% | not timed | not timed | 11687.38 ± 0.4% | 40.63 ± 0.1% | not timed | not timed | 13533.92 ± 0.2% | | 1.00 | 1.16 | 333.70 |
| imported/rsc/hard-32k | 27 | 422989.05 ± 0.4% | not timed | not timed | 364949.95 ± 0.3% | 29.37 ± 0.1% | not timed | not timed | 422429.05 ± 0.2% | | 1.00 | 1.16 | 14400.56 |
| imported/rsc/hard-1mb | 51 | 8440240.57 ± 0.2% | not timed | not timed | 7299884.00 ± 0.2% | 29.42 ± 0.1% | not timed | not timed | 8425476.97 ± 0.1% | | 1.00 | 1.16 | 286875.09 |
| imported/rsc/reallyhard0-32 | 58 | 268.57 ± 2.6% | not timed | not timed | 222.55 ± 0.3% | 49.57 ± 8.8% | not timed | not timed | 269.64 ± 0.2% | | 1.00 | 1.21 | 5.42 |
| imported/rsc/reallyhard0-1k | 27 | 589.13 ± 0.1% | not timed | not timed | 582.42 ± 0.1% | 40.69 ± 0.2% | not timed | not timed | 587.54 ± 0.2% | | 1.00 | 1.01 | 14.48 |
| imported/rsc/reallyhard0-32k | 27 | 608.80 ± 0.2% | not timed | not timed | 617.34 ± 0.2% | 29.31 ± 0.1% | not timed | not timed | 605.98 ± 0.2% | | 1.00 | 0.99 | 20.77 |
| imported/rsc/reallyhard0-1mb | 51 | 564.07 ± 0.4% | not timed | not timed | 616.28 ± 0.3% | 29.33 ± 0.1% | not timed | not timed | 550.25 ± 0.5% | | 1.03 | 0.92 | 19.23 |
| imported/rsc/reallyreallyhard0-32 | 47 | 294.32 ± 2.2% | not timed | not timed | 195.99 ± 0.5% | 59.88 ± 19.5% | not timed | not timed | 294.37 ± 1.8% | | 1.00 | 1.50 | 4.92 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6931.25 ± 0.2% | not timed | not timed | 5988.55 ± 0.2% | 33.88 ± 1.5% | not timed | not timed | 6947.73 ± 0.1% | | 1.00 | 1.16 | 204.60 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21769.55 ± 0.2% | not timed | not timed | 19128.78 ± 0.1% | 25.11 ± 0.3% | not timed | not timed | 21775.09 ± 0.1% | | 1.00 | 1.14 | 867.08 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21710.69 ± 1.5% | not timed | not timed | 19882.16 ± 1.1% | 25.20 ± 0.6% | not timed | not timed | 21707.91 ± 1.0% | | 1.00 | 1.09 | 861.44 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 287.03 ± 2.0% | not timed | not timed | 211.57 ± 0.1% | 60.89 ± 11.6% | not timed | not timed | 286.54 ± 1.6% | | 1.00 | 1.36 | 4.71 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5899.72 ± 0.1% | not timed | not timed | 6173.70 ± 0.1% | 34.40 ± 0.6% | not timed | not timed | 5893.88 ± 0.2% | | 1.00 | 0.96 | 171.51 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21002.63 ± 0.7% | not timed | not timed | 19267.35 ± 0.1% | 25.10 ± 0.4% | not timed | not timed | 21085.10 ± 0.3% | | 1.00 | 1.09 | 836.86 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21135.46 ± 0.8% | not timed | not timed | 19482.76 ± 0.7% | 24.88 ± 0.6% | not timed | not timed | 21213.50 ± 0.5% | | 1.00 | 1.08 | 849.59 |
| imported/sherlock/name-sherlock | 776 | 19742.09 ± 2.2% | not timed | not timed | 18730.40 ± 0.2% | 9897.97 ± 29.4% | not timed | not timed | 19775.56 ± 2.3% | | 1.00 | 1.05 | 1.99 |
| imported/sherlock/name-holmes | 2766 | 14571.82 ± 1.9% | not timed | not timed | 15648.74 ± 0.1% | 3189.23 ± 10.0% | not timed | not timed | 14777.79 ± 2.1% | | 0.99 | 0.93 | 4.57 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19730.13 ± 2.1% | not timed | not timed | 18696.95 ± 0.2% | 7923.10 ± 24.1% | not timed | not timed | 19766.80 ± 2.5% | | 1.00 | 1.06 | 2.49 |
| imported/sherlock/name-sherlock-casei | 816 | 15413.51 ± 0.2% | not timed | not timed | 4011.92 ± 0.1% | 32.40 ± 0.5% | not timed | not timed | 15414.06 ± 0.2% | | 1.00 | 3.84 | 475.74 |
| imported/sherlock/name-holmes-casei | 2802 | 9168.32 ± 4.4% | not timed | not timed | 3318.72 ± 0.1% | 37.33 ± 2.5% | not timed | not timed | 9201.45 ± 1.6% | | 1.00 | 2.76 | 245.60 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12252.50 ± 1.0% | not timed | not timed | 3944.62 ± 0.1% | 32.44 ± 0.7% | not timed | not timed | 12258.96 ± 0.2% | | 1.00 | 3.11 | 377.65 |
| imported/sherlock/name-whitespace | 1461 | 15233.46 ± 2.3% | not timed | not timed | 14490.92 ± 0.2% | 7296.30 ± 23.2% | not timed | not timed | 15226.60 ± 1.7% | | 1.00 | 1.05 | 2.09 |
| imported/sherlock/name-alt1 | 1142 | 11577.64 ± 2.5% | not timed | not timed | 16448.66 ± 0.6% | 4120.02 ± 41.7% | not timed | not timed | 11597.13 ± 2.5% | | 1.00 | 0.70 | 2.81 |
| imported/sherlock/name-alt2 | 3542 | 8793.36 ± 0.3% | not timed | not timed | 3824.34 ± 0.1% | 31.21 ± 0.1% | not timed | not timed | 8819.50 ± 0.3% | | 1.00 | 2.30 | 281.74 |
| imported/sherlock/name-alt3 | 4507 | 5483.39 ± 2.8% | not timed | not timed | 3625.33 ± 0.2% | 9.94 ± 0.3% | not timed | not timed | 5516.92 ± 0.7% | | 0.99 | 1.51 | 551.43 |
| imported/sherlock/name-alt3-casei | 4593 | 1510.62 ± 1.6% | not timed | not timed | 284.66 ± 0.3% | 6.47 ± 0.2% | not timed | not timed | 1520.49 ± 1.3% | | 0.99 | 5.31 | 233.58 |
| imported/sherlock/name-alt4 | 3686 | 6371.15 ± 0.3% | not timed | not timed | 3783.23 ± 0.1% | 31.22 ± 0.3% | not timed | not timed | 6365.98 ± 0.4% | | 1.00 | 1.68 | 204.06 |
| imported/sherlock/name-alt4-casei | 4254 | 2770.38 ± 2.3% | not timed | not timed | 2582.92 ± 0.1% | 19.87 ± 0.3% | not timed | not timed | 2799.16 ± 1.4% | | 0.99 | 1.07 | 139.45 |
| imported/sherlock/name-alt5 | 4028 | 6341.90 ± 0.4% | not timed | not timed | 3741.12 ± 0.1% | 21.69 ± 0.1% | not timed | not timed | 6345.27 ± 0.2% | | 1.00 | 1.70 | 292.32 |
| imported/sherlock/name-alt5-casei | 4104 | 3432.71 ± 1.9% | not timed | not timed | 2227.20 ± 0.1% | 14.32 ± 0.1% | not timed | not timed | 3453.40 ± 1.5% | | 0.99 | 1.54 | 239.70 |
| imported/sherlock/no-match-uncommon | 0 | 21900.39 ± 0.2% | not timed | not timed | 19672.92 ± 0.2% | 37446.78 ± 1.2% | not timed | not timed | 21925.49 ± 0.3% | | 1.00 | 1.11 | 0.58 |
| imported/sherlock/no-match-common | 0 | 19678.47 ± 0.3% | not timed | not timed | 19619.91 ± 0.8% | 1279.09 ± 0.6% | not timed | not timed | 19701.37 ± 0.3% | | 1.00 | 1.00 | 15.38 |
| imported/sherlock/no-match-really-common | 0 | 15242.92 ± 0.1% | not timed | not timed | 18794.16 ± 0.2% | 1280.39 ± 1.0% | not timed | not timed | 15237.42 ± 0.2% | | 1.00 | 0.81 | 11.90 |
| imported/sherlock/the-lower | 21654 | 2206.13 ± 0.8% | not timed | not timed | 2313.27 ± 0.5% | 234.37 ± 15.9% | not timed | not timed | 2218.45 ± 7.7% | | 0.99 | 0.95 | 9.41 |
| imported/sherlock/the-upper | 2223 | 12056.63 ± 2.3% | not timed | not timed | 13586.83 ± 1.0% | 2617.21 ± 1.6% | not timed | not timed | 12234.41 ± 2.4% | | 0.99 | 0.89 | 4.61 |
| imported/sherlock/the-casei | 23961 | 1910.63 ± 1.1% | not timed | not timed | 1318.38 ± 0.5% | 34.44 ± 38.7% | not timed | not timed | 1916.03 ± 0.5% | | 1.00 | 1.45 | 55.48 |
| imported/sherlock/everything-greedy | 581881 | 278.57 ± 7.6% | not timed | not timed | 165.24 ± 0.1% | 28.55 ± 19.6% | not timed | not timed | 279.45 ± 0.3% | | 1.00 | 1.69 | 9.76 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.01 ± 0.1% | not timed | not timed | 211.93 ± 0.3% | 32.88 ± 0.1% | not timed | not timed | 490.57 ± 0.2% | | 1.00 | 2.32 | 14.96 |
| imported/sherlock/letters | 447175 | 60.94 ± 1.6% | not timed | not timed | 32.68 ± 0.1% | 6.50 ± 33.5% | not timed | not timed | 60.90 ± 1.5% | | 1.00 | 1.86 | 9.37 |
| imported/sherlock/letters-upper | 14180 | 445.90 ± 2.0% | not timed | not timed | 371.86 ± 0.1% | 29.41 ± 23.7% | not timed | not timed | 449.85 ± 0.3% | | 0.99 | 1.20 | 15.16 |
| imported/sherlock/letters-lower | 432995 | 61.71 ± 1.4% | not timed | not timed | 33.79 ± 0.1% | 5.30 ± 42.0% | not timed | not timed | 62.05 ± 0.7% | | 0.99 | 1.83 | 11.65 |
| imported/sherlock/words | 447639 | 110.14 ± 1.1% | not timed | not timed | 83.00 ± 0.2% | 13.60 ± 4.0% | not timed | not timed | 109.68 ± 0.9% | | 1.00 | 1.33 | 8.10 |
| imported/sherlock/before-holmes | 4073 | 10284.84 ± 0.5% | not timed | not timed | 8485.52 ± 0.2% | 23.84 ± 1.5% | not timed | not timed | 10270.29 ± 0.3% | | 1.00 | 1.21 | 431.35 |
| imported/sherlock/before-after-holmes | 2593 | 9701.85 ± 1.3% | not timed | not timed | 9572.20 ± 0.2% | 23.77 ± 0.8% | not timed | not timed | 9725.40 ± 0.9% | | 1.00 | 1.01 | 408.11 |
| imported/sherlock/holmes-cochar-watson | 150 | 5204.18 ± 0.4% | not timed | not timed | 3422.38 ± 0.0% | 30.97 ± 0.1% | not timed | not timed | 5217.83 ± 0.2% | | 1.00 | 1.52 | 168.04 |
| imported/sherlock/holmes-coword-watson | 14309 | 1256.33 ± 2.7% | not timed | not timed | 1120.60 ± 0.2% | 6.77 ± 0.1% | not timed | not timed | 1260.24 ± 0.8% | | 1.00 | 1.12 | 185.65 |
| imported/sherlock/quotes | 14437 | 1460.36 ± 0.5% | not timed | not timed | 1753.39 ± 0.5% | 34.96 ± 0.3% | not timed | not timed | 1464.65 ± 0.5% | | 1.00 | 0.83 | 41.77 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17375.99 ± 0.2% | not timed | not timed | 16155.54 ± 0.5% | 36.62 ± 0.1% | not timed | not timed | 17380.62 ± 0.2% | | 1.00 | 1.08 | 474.53 |
| imported/sherlock/word-ending-n | 35297 | 477.33 ± 1.1% | not timed | not timed | 409.82 ± 0.1% | 23.31 ± 23.0% | not timed | not timed | 476.37 ± 0.2% | | 1.00 | 1.16 | 20.48 |
| imported/sherlock/repeated-class-negation | 2130 | 12393.12 ± 1.0% | not timed | not timed | 11051.64 ± 1.0% | 11.56 ± 0.1% | not timed | not timed | 12395.05 ± 0.2% | | 1.00 | 1.12 | 1072.53 |
| imported/sherlock/ing-suffix | 20547 | 560.72 ± 0.4% | not timed | not timed | 515.62 ± 0.1% | 28.78 ± 0.3% | not timed | not timed | 560.97 ± 0.2% | | 1.00 | 1.09 | 19.48 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1655.88 ± 0.2% | not timed | not timed | 2091.38 ± 0.7% | 20.48 ± 0.1% | not timed | not timed | 1656.95 ± 0.4% | | 1.00 | 0.79 | 80.83 |
| opt/accelerate/whole-line | 239963 | 456.38 ± 0.4% | not timed | not timed | 373.28 ± 0.7% | 92.01 ± 16.8% | not timed | not timed | 457.08 ± 0.1% | | 1.00 | 1.22 | 4.96 |
| opt/accelerate/non-dna | 16745 | 419.35 ± 0.3% | not timed | not timed | 398.81 ± 0.2% | 29.17 ± 50.4% | not timed | not timed | 421.56 ± 2.8% | | 0.99 | 1.05 | 14.38 |
| opt/backtrack/words-english | 40536 | 129.50 ± 0.2% | not timed | not timed | 93.66 ± 0.1% | 19.66 ± 9.1% | not timed | not timed | 129.70 ± 2.0% | | 1.00 | 1.38 | 6.59 |
| opt/fixed-length/too-small-ascii | 0 | 1337.78 ± 0.4% | not timed | not timed | 700.11 ± 1.5% | 79.21 ± 0.8% | not timed | not timed | 1336.41 ± 0.3% | | 1.00 | 1.91 | 16.89 |
| opt/fixed-length/too-big-ascii | 0 | 10585.72 ± 0.6% | not timed | not timed | 5746.93 ± 0.3% | 124.99 ± 0.1% | not timed | not timed | 10604.05 ± 0.4% | | 1.00 | 1.84 | 84.69 |
| opt/fixed-length/go33484-1 | 0 | 2046449.38 ± 0.7% | not timed | not timed | 1103235.91 ± 0.2% | 60874.57 ± 0.3% | not timed | not timed | 2022640.51 ± 0.7% | | 1.01 | 1.85 | 33.62 |
| opt/fixed-length/go33484-2 | 0 | 2042416.31 ± 0.3% | not timed | not timed | 1101938.72 ± 0.4% | 32253.74 ± 1.3% | not timed | not timed | 2018795.83 ± 0.5% | | 1.01 | 1.85 | 63.32 |
| opt/fixed-length/go33484-3 | 0 | 204330.33 ± 1.0% | not timed | not timed | 110271.37 ± 0.4% | 755.64 ± 0.3% | not timed | not timed | 202055.93 ± 1.2% | | 1.01 | 1.85 | 270.41 |
| opt/literal-alt/one-pattern | 1 | 559.64 ± 3.7% | not timed | not timed | 540.45 ± 0.1% | 0.39 ± 0.2% | not timed | not timed | 561.00 ± 1.4% | | 1.00 | 1.04 | 1432.80 |
| opt/onepass/fn-predicate | 916 | 376.78 ± 0.8% | not timed | not timed | 334.71 ± 0.2% | 199.05 ± 14.7% | not timed | not timed | 375.09 ± 0.9% | | 1.00 | 1.13 | 1.89 |
| opt/onepass/first-three-words-english | 35128 | 180.16 ± 2.7% | not timed | not timed | 200.87 ± 0.1% | 79.23 ± 15.8% | not timed | not timed | 183.15 ± 7.6% | | 0.98 | 0.90 | 2.27 |
| opt/prefilter/literal-english | 1 | 19631.09 ± 0.3% | not timed | not timed | 19652.27 ± 0.4% | 17340.16 ± 0.7% | not timed | not timed | 19610.81 ± 0.3% | | 1.00 | 1.00 | 1.13 |
| opt/prefilter/literal-casei-english | 1 | 13500.63 ± 2.1% | not timed | not timed | 4307.11 ± 0.3% | 32.73 ± 0.7% | not timed | not timed | 13499.21 ± 0.2% | | 1.00 | 3.13 | 412.50 |
| opt/prefilter/literal-russian | 1 | 20721.92 ± 1.0% | not timed | not timed | 19348.10 ± 1.1% | 3310.78 ± 0.4% | not timed | not timed | 20574.62 ± 0.3% | | 1.01 | 1.07 | 6.26 |
| opt/prefilter/literal-casei-russian | 1 | 8563.62 ± 0.7% | not timed | not timed | 3883.96 ± 0.1% | 31.69 ± 0.4% | not timed | not timed | 8557.82 ± 0.2% | | 1.00 | 2.20 | 270.22 |
| opt/prefilter/rust-functions | 948 | 6765.26 ± 0.8% | not timed | not timed | 8821.11 ± 0.6% | 1867.93 ± 0.7% | not timed | not timed | 6751.30 ± 1.0% | | 1.00 | 0.77 | 3.62 |
| opt/reverse-anchored/word-end | 1 | 29257947.16 ± 0.1% | not timed | not timed | 21669697.87 ± 0.4% | 50.18 ± 0.1% | not timed | not timed | 29249489.56 ± 0.1% | | 1.00 | 1.35 | 583082.73 |
| opt/reverse-inner/holmes | 2593 | 9701.58 ± 1.1% | not timed | not timed | 9544.94 ± 0.1% | 23.90 ± 0.9% | not timed | not timed | 9710.05 ± 0.7% | | 1.00 | 1.02 | 405.96 |
| opt/reverse-inner/email | 47 | 35497.68 ± 1.6% | not timed | not timed | 44552.56 ± 0.8% | 32.33 ± 0.4% | not timed | not timed | 35819.74 ± 2.0% | | 0.99 | 0.80 | 1098.06 |
| opt/reverse-inner/factored-prefix | 3542 | 599.29 ± 0.6% | not timed | not timed | 594.11 ± 0.1% | 12.55 ± 0.1% | not timed | not timed | 600.22 ± 0.2% | | 1.00 | 1.01 | 47.76 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20864.82 ± 0.2% | not timed | not timed | 614.76 ± 0.2% | 74.73 ± 0.1% | not timed | not timed | 20524.84 ± 0.3% | | 1.02 | 33.94 | 279.21 |
| opt/reverse-inner/no-quadratic-forward | 0 | 662.38 ± 4.7% | not timed | not timed | 287.89 ± 0.0% | 24.81 ± 0.1% | not timed | not timed | 655.92 ± 4.6% | | 1.01 | 2.30 | 26.70 |
| opt/reverse-suffix/holmes | 4073 | 10264.75 ± 0.4% | not timed | not timed | 8454.54 ± 0.3% | 23.94 ± 0.7% | not timed | not timed | 10276.65 ± 0.5% | | 1.00 | 1.21 | 428.77 |
| opt/reverse-suffix/no-quadratic | 0 | 20534.73 ± 0.2% | not timed | not timed | 611.83 ± 0.1% | 75.04 ± 0.1% | not timed | not timed | 20784.65 ± 0.1% | | 0.99 | 33.56 | 273.64 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.25 ± 2.8% | not timed | not timed | 130.88 ± 0.1% | 13.01 ± 18.0% | not timed | not timed | 159.27 ± 3.8% | | 1.00 | 1.22 | 12.24 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 158.75 ± 4.4% | not timed | not timed | 129.99 ± 0.1% | 13.00 ± 14.2% | not timed | not timed | 158.76 ± 3.7% | | 1.00 | 1.22 | 12.21 |
| reported/i1095-word-repetition/unicode-search | 512 | 203.09 ± 22.0% | not timed | not timed | 0.55 ± 0.2% | 112.10 ± 2.0% | not timed | not timed | 200.05 ± 20.7% | | 1.02 | 369.79 | 1.81 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.87 ± 0.3% | not timed | not timed | 294.39 ± 0.2% | 104.30 ± 0.7% | not timed | not timed | 322.07 ± 0.2% | | 1.00 | 1.09 | 3.09 |
| reported/i13-subset-regex/original-ascii | 4094 | 9861.25 ± 2.3% | not timed | not timed | 4406.82 ± 1.4% | 11.49 ± 0.1% | not timed | not timed | 10045.56 ± 3.5% | | 0.98 | 2.24 | 858.50 |
| reported/i13-subset-regex/original-unicode | 4094 | 9887.84 ± 3.5% | not timed | not timed | 249.59 ± 3.5% | 11.47 ± 1.3% | not timed | not timed | 9772.25 ± 6.7% | | 1.01 | 39.62 | 862.13 |
| reported/i13-subset-regex/big-ascii | 1955 | 9507.09 ± 4.0% | not timed | not timed | 68.18 ± 3.6% | 9.80 ± 0.2% | not timed | not timed | 9553.84 ± 3.9% | | 1.00 | 139.45 | 969.86 |
| reported/i13-subset-regex/big-unicode | 1955 | 9545.77 ± 2.7% | not timed | not timed | 12.27 ± 54.9% | 9.85 ± 0.1% | not timed | not timed | 9618.84 ± 3.0% | | 0.99 | 777.71 | 969.28 |
| reported/i13-subset-regex/huge-ascii | 55 | 9106.49 ± 3.5% | not timed | not timed | 11.04 ± 0.1% | 8.76 ± 0.1% | not timed | not timed | 9191.49 ± 3.8% | | 0.99 | 824.65 | 1040.00 |
| reported/i13-subset-regex/huge-unicode | 55 | 9032.75 ± 3.7% | not timed | not timed | 11.01 ± 0.4% | 8.76 ± 0.3% | not timed | not timed | 9163.18 ± 2.7% | | 0.99 | 820.66 | 1031.04 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.87 ± 0.1% | not timed | not timed | 11.00 ± 0.1% | 8.75 ± 1.2% | not timed | not timed | 5.87 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.86 ± 0.1% | not timed | not timed | 10.99 ± 0.3% | 8.76 ± 0.2% | not timed | not timed | 5.86 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 487.46 ± 0.2% | not timed | not timed | 104.31 ± 0.3% | 6.63 ± 0.3% | not timed | not timed | 486.95 ± 0.2% | | 1.00 | 4.67 | 73.52 |
| reported/i787-keywords/opt-ascii | 5674 | 488.11 ± 0.4% | not timed | not timed | 275.22 ± 0.1% | 10.30 ± 0.3% | not timed | not timed | 487.45 ± 0.3% | | 1.00 | 1.77 | 47.38 |
| slow/quadratic-regex-1x | 100 | 7.19 ± 0.2% | not timed | not timed | 4.94 ± 0.1% | 0.05 ± 0.4% | not timed | not timed | 7.20 ± 0.2% | | 1.00 | 1.46 | 146.12 |
| slow/quadratic-regex-2x | 199 | 3.45 ± 0.2% | not timed | not timed | 2.76 ± 0.3% | 0.01 ± 0.1% | not timed | not timed | 3.44 ± 0.2% | | 1.00 | 1.25 | 270.00 |
| slow/quadratic-haystack-1x | 100 | 22.42 ± 7.4% | not timed | not timed | 10.01 ± 0.1% | 1.01 ± 14.0% | not timed | not timed | 22.61 ± 3.0% | | 0.99 | 2.24 | 22.13 |
| slow/quadratic-haystack-2x | 200 | 20.10 ± 0.7% | not timed | not timed | 5.53 ± 0.1% | 0.55 ± 0.8% | not timed | not timed | 20.07 ± 7.3% | | 1.00 | 3.63 | 36.79 |
| unicode/codepoints/any-one | 1112064 | 288.99 ± 0.5% | not timed | not timed | 174.47 ± 0.1% | 18.36 ± 15.7% | not timed | not timed | 287.99 ± 0.3% | | 1.00 | 1.66 | 15.74 |
| unicode/codepoints/any-all | 4382592 | 287.60 ± 0.3% | not timed | not timed | 245.83 ± 0.3% | 117.15 ± 0.0% | not timed | not timed | 287.49 ± 0.4% | | 1.00 | 1.17 | 2.46 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.74 ± 0.5% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.22 ± 0.6% | not timed | not timed | 615.87 ± 0.2% | 134.25 ± 2.4% | not timed | not timed | 603.95 ± 0.9% | | 1.00 | 0.98 | 4.49 |
| unicode/overlapping-words/ascii | 6156 | 44.87 ± 0.3% | not timed | not timed | 38.93 ± 0.2% | 3.93 ± 1.6% | not timed | not timed | 44.89 ± 0.4% | | 1.00 | 1.15 | 11.43 |
| unicode/overlapping-words/english | 6156 | 16.32 ± 0.3% | not timed | not timed | 4.44 ± 0.3% | 2.35 ± 0.2% | not timed | not timed | 14.82 ± 0.2% | | 1.10 | 3.67 | 6.93 |
| unicode/overlapping-words/russian | 5710 | 7.95 ± 9.9% | not timed | not timed | 3.84 ± 0.2% | 6.31 ± 8.8% | not timed | not timed | 6.63 ± 0.3% | | 1.20 | 2.07 | 1.26 |
| unicode/word/boundary-any-english | 450561 | 124.96 ± 3.7% | not timed | not timed | 82.90 ± 0.6% | 11.31 ± 14.8% | not timed | not timed | 125.82 ± 0.7% | | 0.99 | 1.51 | 11.05 |
| unicode/word/boundary-long-english | 3466 | 613.93 ± 0.2% | not timed | not timed | 604.38 ± 0.1% | 32.57 ± 0.6% | not timed | not timed | 614.05 ± 0.1% | | 1.00 | 1.02 | 18.85 |
| unicode/word/around-holmes-english | 27 | 18054.59 ± 0.7% | not timed | not timed | 19527.56 ± 0.2% | 22.06 ± 1.6% | not timed | not timed | 18129.45 ± 0.3% | | 1.00 | 0.92 | 818.42 |
| wild/bibleref/long | 874 | 565.55 ± 0.2% | not timed | not timed | 582.42 ± 0.3% | 6.61 ± 0.3% | not timed | not timed | 567.12 ± 0.1% | | 1.00 | 0.97 | 85.55 |
| wild/bibleref/short | 30 | 27.95 ± 3.7% | not timed | not timed | 30.19 ± 0.2% | 14.07 ± 9.3% | not timed | not timed | 28.75 ± 6.5% | | 0.97 | 0.93 | 1.99 |
| wild/bibleref/line | 874 | 393.19 ± 0.2% | not timed | not timed | 209.76 ± 0.2% | 9.24 ± 0.4% | not timed | not timed | 392.30 ± 0.2% | | 1.00 | 1.87 | 42.55 |
| wild/caddy/caddy | 6 | 413.71 ± 2.8% | not timed | not timed | 249.20 ± 0.1% | 67.00 ± 14.3% | not timed | not timed | 414.06 ± 0.1% | | 1.00 | 1.66 | 6.17 |
| wild/dot-star-capture/rust-src-tools | 6 | 1047.58 ± 0.4% | not timed | not timed | 348.09 ± 0.3% | 13.49 ± 0.2% | not timed | not timed | 1048.69 ± 0.4% | | 1.00 | 3.01 | 77.67 |
| wild/ruff/noqa | 84 | 439.93 ± 0.2% | not timed | not timed | 455.94 ± 0.1% | 19.77 ± 1.8% | not timed | not timed | 440.26 ± 0.2% | | 1.00 | 0.96 | 22.25 |
| wild/ruff/unnecessary-coding-comment | 16 | 970.85 ± 0.6% | not timed | not timed | 700.70 ± 0.2% | 136.58 ± 11.0% | not timed | not timed | 972.50 ± 0.5% | | 1.00 | 1.39 | 7.11 |
| wild/ruff/string-quote-prefix | 2972 | 1413.65 ± 0.7% | not timed | not timed | 402.29 ± 0.1% | 314.60 ± 25.3% | not timed | not timed | 1413.97 ± 0.6% | | 1.00 | 3.51 | 4.49 |
| wild/ruff/space-around-operator | 1224378 | 221.73 ± 1.8% | not timed | not timed | 185.91 ± 0.0% | 18.35 ± 1.6% | not timed | not timed | 221.89 ± 2.0% | | 1.00 | 1.19 | 12.08 |
| wild/ruff/shebang | 282 | 1020.14 ± 0.6% | not timed | not timed | 328.73 ± 0.5% | 118.25 ± 12.4% | not timed | not timed | 1019.93 ± 0.6% | | 1.00 | 3.10 | 8.63 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13529.85 ± 0.3% | not timed | not timed | 13650.16 ± 0.5% | 6882.43 ± 0.9% | not timed | not timed | 13509.40 ± 0.5% | | 1.00 | 0.99 | 1.97 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12834.81 ± 0.5% | not timed | not timed | 13335.87 ± 0.5% | 6251.32 ± 1.1% | not timed | not timed | 12819.63 ± 0.7% | | 1.00 | 0.96 | 2.05 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12649.88 ± 0.6% | not timed | not timed | 13574.76 ± 0.8% | 6575.99 ± 0.5% | not timed | not timed | 12668.95 ± 0.8% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9686.14 ± 0.6% | not timed | not timed | 13443.04 ± 0.9% | 6626.81 ± 1.1% | not timed | not timed | 9692.03 ± 0.6% | | 1.00 | 0.72 | 1.46 |
| wild/url/search | 234965 | 461.92 ± 0.8% | not timed | not timed | 64.39 ± 0.5% | 2.24 ± 0.7% | not timed | not timed | 462.88 ± 0.4% | | 1.00 | 7.17 | 206.24 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 41.7% | not timed | not timed | 0.01 ± 2.1% | 0.01 ± 18.3% | not timed | not timed | 0.03 ± 77.6% | | 0.99 | 3.07 | 3.91 |
| dictionary/compile/english-15 | 1 | 0.35 ± 24.4% | not timed | not timed | 0.07 ± 1.1% | 0.10 ± 8.9% | not timed | not timed | 0.35 ± 2.2% | | 1.00 | 5.15 | 3.34 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 1.6% | not timed | not timed | 0.02 ± 1.1% | 34.56 ± 10.8% | not timed | not timed | 0.22 ± 3.7% | | 1.02 | 12.17 | 0.0065 |
| reported/i1095-word-repetition/ascii-compile | 1 | 45.85 ± 2.5% | not timed | not timed | 11.59 ± 0.1% | 51.24 ± 21.6% | not timed | not timed | 46.13 ± 2.4% | | 0.99 | 3.96 | 0.89 |
| reported/i787-keywords/compile | 1 | 35.57 ± 5.1% | not timed | not timed | 2.11 ± 0.9% | 16.95 ± 38.4% | not timed | not timed | 35.67 ± 5.7% | | 1.00 | 16.87 | 2.10 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 340.38 ± 1.4% | not timed | not timed | 124.44 ± 0.1% | 558.45 ± 5.8% | not timed | not timed | 343.13 ± 1.3% | | 0.99 | 2.74 | 0.61 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.92 ± 1.9% | not timed | not timed | 4.11 ± 0.4% | 42.61 ± 12.4% | not timed | not timed | 46.04 ± 22.0% | | 1.00 | 11.19 | 1.08 |
| unicode/compile/one-letter | 53 | 6.58 ± 2.8% | not timed | not timed | 4.53 ± 0.4% | 62.85 ± 3.9% | not timed | not timed | 6.55 ± 14.3% | | 1.00 | 1.45 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.01 ± 11.2% | not timed | not timed | 0.10 ± 0.5% | 65.35 ± 9.4% | not timed | not timed | 1.03 ± 17.4% | | 0.98 | 10.33 | 0.0155 |
| unicode/compile/fifty-letters-ascii | 1 | 214.71 ± 7.6% | not timed | not timed | 52.89 ± 0.2% | 193.57 ± 14.6% | not timed | not timed | 215.51 ± 14.2% | | 1.00 | 4.06 | 1.11 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 337.04 ± 4.6% | not timed | not timed | 46.79 ± 0.4% | 664.13 ± 30.2% | not timed | not timed | 335.58 ± 17.3% | | 1.00 | 7.20 | 0.51 |
| unicode/compile/match-every-line-ascii | 4 | 556.92 ± 8.0% | not timed | not timed | 142.95 ± 0.2% | 665.61 ± 29.3% | not timed | not timed | 574.11 ± 0.4% | | 0.97 | 3.90 | 0.84 |
| unicode/compile/negated-class-matches-codepoint | 1 | 286.95 ± 6.2% | not timed | not timed | 50.60 ± 0.1% | 1238.42 ± 26.9% | not timed | not timed | 289.73 ± 2.0% | | 0.99 | 5.67 | 0.23 |
| wild/bibleref/compile | 3 | 5.79 ± 1.8% | not timed | not timed | 1.90 ± 0.7% | 30.53 ± 7.6% | not timed | not timed | 5.80 ± 1.9% | | 1.00 | 3.05 | 0.19 |
| wild/url/compile | 1 | 0.49 ± 16.2% | not timed | not timed | 0.14 ± 0.7% | 0.43 ± 34.9% | not timed | not timed | 0.55 ± 12.9% | | 0.89 | 3.43 | 1.15 |

