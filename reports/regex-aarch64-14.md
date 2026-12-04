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
| literal: a word | 217 | 19230.95 ± 1.0% | 10764.89 ± 0.2% | 28.45 ± 0.3% | 18209.88 ± 1.6% | 8984.53 ± 8.4% | 17.29 ± 0.6% | 86.15 ± 0.2% | 19427.44 ± 1.4% | 1.79 | 0.99 | 1.06 | 2.14 |
| literal: a word that is not there | 0 | 21578.64 ± 0.6% | 9875.90 ± 1.2% | 28.59 ± 0.6% | 19713.33 ± 1.2% | 29017.92 ± 0.3% | 17.10 ± 0.1% | 82.52 ± 0.2% | 21491.69 ± 1.3% | 2.18 | 1.00 | 1.09 | 0.74 |
| literal: one of four words | 661 | 6376.35 ± 0.2% | 1775.98 ± 0.7% | 15.43 ± 0.4% | 3939.52 ± 0.2% | 21.83 ± 0.1% | 5.36 ± 0.2% | 6.74 ± 0.3% | 6380.55 ± 0.3% | 3.59 | 1.00 | 1.62 | 292.11 |
| literal: a word in any case | 217 | 14235.03 ± 0.7% | 1909.91 ± 0.1% | 21.61 ± 0.3% | 3961.99 ± 0.1% | 37.91 ± 0.3% | refused | differs | 14257.06 ± 0.2% | 7.45 | 1.00 | 3.59 | 375.52 |
| literal: an href attribute | 33 | 15708.23 ± 1.1% | 616.68 ± 0.1% | 26.54 ± 0.3% | 16910.90 ± 1.2% | 2249.57 ± 0.5% | 13.05 ± 0.2% | 75.32 ± 0.9% | 15682.33 ± 1.0% | 25.47 | 1.00 | 0.93 | 6.98 |
| literal: a word, second text | 123 | 19522.54 ± 2.3% | 4558.10 ± 0.4% | 28.06 ± 0.1% | 18168.21 ± 1.2% | 7563.92 ± 4.4% | 20.11 ± 0.3% | 70.08 ± 0.2% | 19502.63 ± 1.1% | 4.28 | 1.00 | 1.07 | 2.58 |
| class: two capitalized words | 1331 | 1152.63 ± 0.5% | 607.76 ± 0.1% | 26.68 ± 0.1% | 585.20 ± 0.3% | 40.34 ± 2.0% | 14.68 ± 0.2% | 69.05 ± 0.3% | 1150.71 ± 0.6% | 1.90 | 1.00 | 1.97 | 28.57 |
| class: a word that ends in ing | 3399 | 579.78 ± 0.3% | 579.61 ± 0.2% | 18.59 ± 0.5% | 547.10 ± 0.2% | 29.52 ± 2.9% | 8.11 ± 0.2% | 18.42 ± 0.4% | 580.69 ± 0.1% | 1.00 | 1.00 | 1.06 | 19.64 |
| class: a word in capitals | 2332 | 1534.25 ± 0.3% | 610.07 ± 0.0% | 27.92 ± 0.1% | 571.83 ± 0.1% | 43.44 ± 12.9% | 17.14 ± 0.4% | 83.82 ± 0.6% | 1534.88 ± 0.2% | 2.51 | 1.00 | 2.68 | 35.32 |
| class: a number | 8288 | 2623.91 ± 0.5% | 839.23 ± 0.1% | 27.72 ± 0.1% | 1726.87 ± 0.3% | 41.44 ± 16.2% | 0.55 ± 0.1% | 57.30 ± 0.2% | 2621.71 ± 0.3% | 3.13 | 1.00 | 1.52 | 63.31 |
| class: two capitalized words, second text | 5359 | 524.38 ± 0.1% | 530.67 ± 0.2% | 24.10 ± 0.1% | 483.74 ± 0.2% | 35.21 ± 15.2% | 17.06 ± 0.3% | 64.03 ± 0.1% | 523.20 ± 0.1% | 0.99 | 1.00 | 1.08 | 14.90 |
| other: a word between two words | 6104 | 780.15 ± 0.2% | 601.14 ± 0.1% | 24.22 ± 0.5% | 734.54 ± 0.4% | 108.76 ± 13.7% | 11.12 ± 0.1% | 69.66 ± 0.3% | 779.56 ± 0.2% | 1.30 | 1.00 | 1.06 | 7.17 |
| other: a number before a unit, second text | 1481 | 6102.45 ± 0.8% | 1142.47 ± 0.6% | 26.90 ± 0.1% | 5644.40 ± 0.3% | 40.65 ± 0.1% | 18.07 ± 0.2% | 67.33 ± 0.1% | 6088.10 ± 0.4% | 5.34 | 1.00 | 1.08 | 150.11 |
| other: a heading's start tag | 110 | 14061.79 ± 0.4% | 748.13 ± 0.1% | 27.45 ± 0.3% | 1706.34 ± 0.3% | 1579.22 ± 2.6% | 16.11 ± 0.3% | 89.74 ± 0.5% | 14084.46 ± 2.6% | 18.80 | 1.00 | 8.24 | 8.90 |
| other: a whole word | 217 | 16076.84 ± 0.8% | 607.72 ± 0.2% | 28.88 ± 0.4% | 14573.57 ± 0.9% | 49.34 ± 0.3% | 13.06 ± 0.3% | 56.24 ± 0.4% | 16147.69 ± 0.8% | 26.45 | 1.00 | 1.10 | 325.87 |
| other: a line's first word, second text | 3716 | 2556.51 ± 0.6% | 597.15 ± 0.0% | 30.54 ± 0.3% | 1721.52 ± 0.7% | 62.20 ± 7.7% | refused | refused | 2562.70 ± 0.7% | 4.28 | 1.00 | 1.49 | 41.10 |
| other: fourteen octets before an x | 87 | 21759.29 ± 1.2% | 249.39 ± 0.2% | 7.49 ± 0.1% | 3991.36 ± 0.8% | 10.62 ± 0.2% | differs | 17.85 ± 0.2% | 21830.12 ± 7.6% | 87.25 | 1.00 | 5.45 | 2048.81 |
| other: a Greek word | 21815 | 529.32 ± 0.4% | 420.01 ± 0.2% | 38.15 ± 0.2% | 286.84 ± 0.3% | 49.68 ± 12.4% | differs | refused | 531.09 ± 0.7% | 1.26 | 1.00 | 1.85 | 10.66 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.64 ± 0.2% | 29.69 ± 0.1% | 1.01 ± 0.4% | 19.62 ± 0.4% | 2.77 ± 0.7% | differs | 4.04 ± 0.3% | 29.69 ± 0.1% | 1.00 | 1.00 | 1.51 | 10.70 |
| a UUID | 32895 | 24.24 ± 0.1% | 24.14 ± 0.1% | 0.83 ± 0.3% | 15.23 ± 0.4% | 3.10 ± 0.8% | 0.73 ± 0.3% | 3.63 ± 0.5% | 24.15 ± 0.1% | 1.00 | 1.00 | 1.59 | 7.83 |
| an IPv4 address | 33176 | 39.09 ± 0.2% | 39.14 ± 0.2% | 2.31 ± 0.2% | 29.18 ± 0.2% | 6.62 ± 0.2% | differs | 4.12 ± 0.2% | 38.69 ± 0.1% | 1.00 | 1.01 | 1.34 | 5.91 |
| a date and time | 32954 | 34.13 ± 0.2% | 34.09 ± 0.3% | 1.61 ± 0.4% | 21.46 ± 0.2% | 7.03 ± 0.4% | 1.26 ± 0.3% | 7.15 ± 0.1% | 34.07 ± 0.2% | 1.00 | 1.00 | 1.59 | 4.86 |
| a field path | 32606 | 32.78 ± 0.2% | 32.85 ± 0.1% | 1.14 ± 0.2% | 23.23 ± 0.3% | 3.48 ± 1.2% | differs | 2.95 ± 0.2% | 32.86 ± 0.2% | 1.00 | 1.00 | 1.41 | 9.43 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.03 ± 0.5% | 11.01 ± 0.3% | 11.02 ± 0.2% | 11.40 ± 0.2% | 4.92 ± 4.4% | 0.93 ± 0.6% | none | 11.00 ± 0.2% | 1.00 | 1.00 | 0.97 | 2.24 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 222.36 ± 0.4% | 222.18 ± 0.1% | 262.44 ± 0.3% | 86.48 ± 0.3% | 218.35 ± 1.8% | 479.14 ± 3.9% | 3803.72 ± 1.2% | 222.45 ± 0.3% | 1.00 | 1.00 | 2.57 | 1.02 |
| a UUID | 62 | 153.08 ± 0.5% | 153.19 ± 0.4% | 171.16 ± 0.2% | 45.44 ± 0.5% | 98.41 ± 0.9% | 189.61 ± 2.4% | 4343.27 ± 1.4% | 153.34 ± 0.2% | 1.00 | 1.00 | 3.37 | 1.56 |
| an IPv4 address | 29 | 409.02 ± 0.6% | 409.71 ± 0.4% | 565.75 ± 0.6% | 77.00 ± 0.8% | 130.15 ± 2.1% | 304.28 ± 0.9% | 7653.94 ± 0.3% | 407.88 ± 0.4% | 1.00 | 1.00 | 5.31 | 3.14 |
| a date and time | 56 | 280.09 ± 0.5% | 280.10 ± 0.5% | 345.09 ± 0.8% | 72.54 ± 0.4% | 135.25 ± 16.3% | 324.42 ± 2.1% | 4917.06 ± 0.3% | 280.26 ± 0.4% | 1.00 | 1.00 | 3.86 | 2.07 |
| a field path | 39 | 224.89 ± 0.3% | 225.02 ± 0.3% | 265.84 ± 0.1% | 80.33 ± 0.5% | 202.21 ± 1.5% | 498.11 ± 1.1% | 4902.55 ± 2.9% | 225.13 ± 0.3% | 1.00 | 1.00 | 2.80 | 1.11 |
| literal: a word | 7 | 567.05 ± 0.8% | 606.30 ± 0.8% | 1032.50 ± 0.7% | 513.50 ± 1.0% | 624.16 ± 1.9% | 960.62 ± 1.1% | 30782.47 ± 0.2% | 566.50 ± 0.7% | 0.94 | 1.00 | 1.10 | 0.91 |
| literal: a word that is not there | 8 | 537.53 ± 0.6% | 577.00 ± 0.4% | 959.72 ± 0.7% | 461.61 ± 0.8% | 600.99 ± 1.5% | 904.33 ± 0.9% | 29602.58 ± 0.1% | 538.15 ± 0.6% | 0.93 | 1.00 | 1.16 | 0.89 |
| literal: one of four words | 26 | 231.93 ± 0.8% | 351.86 ± 0.8% | 463.80 ± 0.9% | 50.12 ± 0.3% | 239.20 ± 2.4% | 375.09 ± 2.8% | 16008.06 ± 0.2% | 232.57 ± 0.4% | 0.66 | 1.00 | 4.63 | 0.97 |
| literal: a word in any case | 11 | 427.02 ± 0.1% | 453.71 ± 0.1% | 654.63 ± 0.2% | 15.69 ± 0.3% | 642.64 ± 4.5% | refused | 23650.71 ± 0.3% | 427.07 ± 0.3% | 0.94 | 1.00 | 27.22 | 0.66 |
| literal: an href attribute | 12 | 299.24 ± 0.4% | 307.98 ± 0.7% | 390.29 ± 0.5% | 42.10 ± 0.9% | 492.71 ± 4.7% | 763.65 ± 0.5% | 22377.33 ± 0.2% | 299.16 ± 0.7% | 0.97 | 1.00 | 7.11 | 0.61 |
| literal: a word, second text | 10 | 495.94 ± 0.5% | 538.58 ± 0.8% | 855.99 ± 0.7% | 403.31 ± 2.5% | 531.62 ± 1.1% | 790.59 ± 0.9% | 27723.25 ± 1.0% | 495.59 ± 0.4% | 0.92 | 1.00 | 1.23 | 0.93 |
| class: two capitalized words | 23 | 431.14 ± 0.4% | 455.22 ± 0.2% | 659.46 ± 0.6% | 99.32 ± 0.9% | 498.89 ± 2.4% | 743.42 ± 1.4% | 6502.86 ± 0.5% | 432.00 ± 0.3% | 0.95 | 1.00 | 4.34 | 0.86 |
| class: a word that ends in ing | 9 | 531.85 ± 0.4% | 587.86 ± 0.3% | 999.96 ± 0.1% | 132.26 ± 0.9% | 752.11 ± 1.6% | 1114.95 ± 0.3% | 16141.07 ± 0.2% | 532.77 ± 0.3% | 0.90 | 1.00 | 4.02 | 0.71 |
| class: a word in capitals | 16 | 502.99 ± 0.3% | 535.71 ± 0.7% | 859.01 ± 0.1% | 134.88 ± 1.1% | 746.98 ± 1.1% | 1015.78 ± 0.7% | 8593.63 ± 1.1% | 503.36 ± 0.1% | 0.94 | 1.00 | 3.73 | 0.67 |
| class: a number | 6 | 635.96 ± 0.3% | 689.02 ± 0.8% | 1303.13 ± 0.1% | 41.81 ± 1.2% | 1393.84 ± 1.4% | 1885.17 ± 0.7% | 23341.58 ± 0.1% | 636.08 ± 0.6% | 0.92 | 1.00 | 15.21 | 0.46 |
| class: two capitalized words, second text | 23 | 430.65 ± 0.5% | 455.05 ± 0.4% | 659.65 ± 0.3% | 99.72 ± 2.3% | 494.74 ± 1.4% | 735.11 ± 0.7% | 6502.50 ± 0.6% | 431.28 ± 0.4% | 0.95 | 1.00 | 4.32 | 0.87 |
| other: a word between two words | 13 | 487.72 ± 0.2% | 504.08 ± 0.1% | 766.71 ± 0.2% | 135.10 ± 1.0% | 496.36 ± 1.6% | 805.34 ± 0.6% | 14890.56 ± 0.2% | 487.90 ± 0.3% | 0.97 | 1.00 | 3.61 | 0.98 |
| other: a number before a unit, second text | 15 | 392.48 ± 0.2% | 426.58 ± 0.2% | 609.77 ± 0.8% | 39.21 ± 1.0% | 624.73 ± 2.0% | 875.85 ± 2.0% | 15421.56 ± 0.2% | 392.54 ± 0.3% | 0.92 | 1.00 | 10.01 | 0.63 |
| other: a heading's start tag | 13 | 316.85 ± 0.7% | 321.98 ± 0.5% | 412.41 ± 0.4% | 43.36 ± 0.5% | 629.68 ± 2.0% | 850.74 ± 0.4% | 18533.62 ± 0.3% | 317.56 ± 0.4% | 0.98 | 1.00 | 7.31 | 0.50 |
| other: a whole word | 11 | 510.33 ± 0.3% | 541.30 ± 0.3% | 860.95 ± 0.3% | 120.43 ± 0.1% | 564.32 ± 3.0% | 818.87 ± 0.8% | 27414.72 ± 0.9% | 510.46 ± 0.6% | 0.94 | 1.00 | 4.24 | 0.90 |
| other: a line's first word, second text | 17 | 496.27 ± 0.7% | 524.29 ± 0.4% | 827.50 ± 0.6% | 127.29 ± 0.1% | 702.84 ± 1.2% | refused | refused | 496.50 ± 1.0% | 0.95 | 1.00 | 3.90 | 0.71 |
| other: fourteen octets before an x | 16 | 102.18 ± 0.5% | 145.52 ± 0.7% | 164.34 ± 0.5% | 14.77 ± 0.6% | 450.59 ± 1.3% | 419.15 ± 1.1% | 12951.12 ± 0.1% | 102.28 ± 0.1% | 0.70 | 1.00 | 6.92 | 0.23 |
| other: a Greek word | 8 | 454.42 ± 0.5% | 591.94 ± 0.2% | 1031.39 ± 0.1% | 59.33 ± 0.3% | 1373.49 ± 1.3% | 1731.71 ± 0.6% | refused | 454.83 ± 0.2% | 0.77 | 1.00 | 7.66 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17222.23 ± 1.1% | not timed | not timed | 16214.24 ± 0.8% | 1995.98 ± 12.2% | not timed | not timed | 17241.94 ± 1.1% | | 1.00 | 1.06 | 8.63 |
| 01-literal/sherlock-casei-en | 522 | 11793.10 ± 2.8% | not timed | not timed | 3586.85 ± 0.1% | 32.46 ± 0.1% | not timed | not timed | 11831.44 ± 1.5% | | 1.00 | 3.29 | 363.35 |
| 01-literal/sherlock-ru | 724 | 17971.63 ± 0.8% | not timed | not timed | 17258.59 ± 0.4% | 1355.43 ± 9.5% | not timed | not timed | 17977.72 ± 0.6% | | 1.00 | 1.04 | 13.26 |
| 01-literal/sherlock-casei-ru | 746 | 6139.79 ± 0.3% | not timed | not timed | 3313.73 ± 0.2% | 31.66 ± 0.5% | not timed | not timed | 6129.98 ± 0.3% | | 1.00 | 1.85 | 193.92 |
| 01-literal/sherlock-zh | 30 | 18454.64 ± 0.7% | not timed | not timed | 18678.21 ± 1.4% | 2795.10 ± 19.7% | not timed | not timed | 18316.37 ± 1.1% | | 1.01 | 0.99 | 6.60 |
| 02-literal-alternate/sherlock-en | 714 | 6102.92 ± 0.3% | not timed | not timed | 3927.23 ± 0.2% | 16.57 ± 0.6% | not timed | not timed | 6108.33 ± 0.4% | | 1.00 | 1.55 | 368.31 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1961.71 ± 1.9% | not timed | not timed | 695.08 ± 0.3% | 11.06 ± 14.0% | not timed | not timed | 1969.36 ± 0.8% | | 1.00 | 2.82 | 177.42 |
| 02-literal-alternate/sherlock-ru | 899 | 5532.90 ± 0.2% | not timed | not timed | 3250.87 ± 0.2% | 22.03 ± 0.1% | not timed | not timed | 5532.88 ± 0.3% | | 1.00 | 1.70 | 251.20 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2041.84 ± 0.8% | not timed | not timed | 1227.23 ± 0.4% | 9.10 ± 0.1% | not timed | not timed | 2048.19 ± 0.4% | | 1.00 | 1.66 | 224.39 |
| 02-literal-alternate/sherlock-zh | 207 | 7310.14 ± 0.7% | not timed | not timed | 4153.05 ± 0.5% | 30.73 ± 0.1% | not timed | not timed | 7290.53 ± 0.7% | | 1.00 | 1.76 | 237.85 |
| 03-date/ascii | 111817 | 131.48 ± 0.9% | not timed | not timed | 96.22 ± 0.1% | 0.21 ± 5.0% | not timed | not timed | 132.16 ± 0.7% | | 0.99 | 1.37 | 634.60 |
| 04-ruff-noqa/real | 84 | 440.96 ± 0.1% | not timed | not timed | 468.87 ± 0.1% | 19.65 ± 1.6% | not timed | not timed | 440.71 ± 0.2% | | 1.00 | 0.94 | 22.44 |
| 04-ruff-noqa/tweaked | 44 | 834.31 ± 0.2% | not timed | not timed | 461.71 ± 0.1% | 362.94 ± 1.3% | not timed | not timed | 831.49 ± 0.2% | | 1.00 | 1.81 | 2.30 |
| 05-lexer-veryl/single | 124800 | 5.22 ± 0.3% | not timed | not timed | 5.19 ± 1.2% | 0.20 ± 2.0% | not timed | not timed | 5.44 ± 0.6% | | 0.96 | 1.01 | 25.48 |
| 06-cloud-flare-redos/original | 107 | 444.87 ± 0.2% | not timed | not timed | 215.05 ± 0.1% | 24.94 ± 0.1% | not timed | not timed | 445.57 ± 0.4% | | 1.00 | 2.07 | 17.84 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.39 ± 0.3% | not timed | not timed | 226.72 ± 0.0% | 26.65 ± 0.2% | not timed | not timed | 445.82 ± 0.1% | | 1.00 | 1.97 | 16.75 |
| 06-cloud-flare-redos/simplified-long | 10000 | 625.54 ± 0.3% | not timed | not timed | 255.05 ± 0.3% | 28.69 ± 0.2% | not timed | not timed | 626.83 ± 0.2% | | 1.00 | 2.45 | 21.80 |
| 07-unicode-character-data/parse-line | 558784 | 233.41 ± 0.9% | not timed | not timed | 178.57 ± 0.2% | 42.96 ± 1.2% | not timed | not timed | 233.07 ± 0.5% | | 1.00 | 1.31 | 5.43 |
| 08-words/all-english | 56691 | 124.75 ± 1.1% | not timed | not timed | 82.88 ± 0.1% | 12.93 ± 4.8% | not timed | not timed | 125.40 ± 0.7% | | 0.99 | 1.51 | 9.65 |
| 08-words/long-english | 839 | 621.29 ± 0.0% | not timed | not timed | 594.79 ± 0.1% | 32.41 ± 0.6% | not timed | not timed | 623.67 ± 0.1% | | 1.00 | 1.04 | 19.17 |
| 09-aws-keys/full | 0 | 990.11 ± 0.2% | not timed | not timed | 478.56 ± 0.1% | 63.89 ± 0.2% | not timed | not timed | 988.80 ± 0.1% | | 1.00 | 2.07 | 15.50 |
| 09-aws-keys/quick | 0 | 964.96 ± 0.2% | not timed | not timed | 985.88 ± 0.3% | 419.52 ± 1.7% | not timed | not timed | 965.88 ± 0.3% | | 1.00 | 0.98 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 577.18 ± 2.0% | not timed | not timed | 515.37 ± 0.6% | 19.46 ± 0.3% | not timed | not timed | 580.34 ± 2.3% | | 0.99 | 1.12 | 29.67 |
| 10-bounded-repeat/letters-ru | 3475 | 502.75 ± 1.3% | not timed | not timed | 477.01 ± 0.3% | 22.02 ± 9.6% | not timed | not timed | 504.25 ± 1.2% | | 1.00 | 1.05 | 22.83 |
| 10-bounded-repeat/context | 53 | 107.14 ± 2.4% | not timed | not timed | 65.98 ± 0.2% | 19.80 ± 0.3% | not timed | not timed | 106.99 ± 2.1% | | 1.00 | 1.62 | 5.41 |
| 10-bounded-repeat/capitals | 11 | 634.37 ± 8.3% | not timed | not timed | 618.28 ± 0.1% | 36.44 ± 0.1% | not timed | not timed | 637.11 ± 8.1% | | 1.00 | 1.03 | 17.41 |
| 11-unstructured-to-json/extract | 600 | 89.46 ± 0.9% | not timed | not timed | 77.23 ± 0.2% | 48.80 ± 1.0% | not timed | not timed | 89.59 ± 1.4% | | 1.00 | 1.16 | 1.83 |
| 12-dictionary/single | 1 | 559.08 ± 1.7% | not timed | not timed | 560.84 ± 0.2% | 0.40 ± 0.1% | not timed | not timed | 561.39 ± 1.1% | | 1.00 | 1.00 | 1381.91 |
| 14-quadratic/1x | 100 | 22.57 ± 1.8% | not timed | not timed | 10.03 ± 0.1% | 0.98 ± 2.9% | not timed | not timed | 22.64 ± 2.0% | | 1.00 | 2.25 | 23.10 |
| 14-quadratic/2x | 200 | 19.95 ± 1.3% | not timed | not timed | 5.54 ± 0.1% | 0.53 ± 1.0% | not timed | not timed | 19.99 ± 0.9% | | 1.00 | 3.60 | 37.37 |
| 14-quadratic/10x | 1000 | 12.42 ± 0.4% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 2.0% | not timed | not timed | 12.41 ± 0.4% | | 1.00 | 10.25 | 107.57 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.08 ± 1.5% | not timed | not timed | 0.34 ± 0.2% | 0.54 ± 6.3% | not timed | not timed | 1.08 ± 0.9% | | 1.00 | 3.15 | 1.98 |
| 04-ruff-noqa/compile-real | 1 | 107.56 ± 0.3% | not timed | not timed | 13.84 ± 0.5% | 138.96 ± 2.0% | not timed | not timed | 107.89 ± 0.4% | | 1.00 | 7.77 | 0.77 |
| 05-lexer-veryl/compile-single | 1 | 14.17 ± 2.0% | not timed | not timed | 2.53 ± 0.3% | 6.46 ± 1.7% | not timed | not timed | 14.37 ± 1.6% | | 0.99 | 5.60 | 2.19 |
| 07-unicode-character-data/compile | 1 | 118.10 ± 0.6% | not timed | not timed | 26.12 ± 0.2% | 36.43 ± 2.2% | not timed | not timed | 118.38 ± 0.6% | | 1.00 | 4.52 | 3.24 |
| 09-aws-keys/compile-full | 1 | 53.83 ± 0.2% | not timed | not timed | 8.33 ± 0.7% | 23.27 ± 1.0% | not timed | not timed | 53.96 ± 0.4% | | 1.00 | 6.46 | 2.31 |
| 09-aws-keys/compile-quick | 1 | 186.79 ± 1.5% | not timed | not timed | 47.92 ± 0.2% | 133.54 ± 1.9% | not timed | not timed | 187.68 ± 0.2% | | 1.00 | 3.90 | 1.40 |
| 10-bounded-repeat/compile-context | 1 | 63.47 ± 0.6% | not timed | not timed | 11.08 ± 0.2% | 16.01 ± 1.5% | not timed | not timed | 63.08 ± 2.0% | | 1.01 | 5.73 | 3.96 |
| 10-bounded-repeat/compile-capitals | 1 | 78.21 ± 0.7% | not timed | not timed | 8.08 ± 0.2% | 23.90 ± 1.0% | not timed | not timed | 78.13 ± 1.2% | | 1.00 | 9.68 | 3.27 |
| 11-unstructured-to-json/compile | 1 | 179.06 ± 1.2% | not timed | not timed | 40.64 ± 1.2% | 68.39 ± 3.2% | not timed | not timed | 180.70 ± 0.6% | | 0.99 | 4.41 | 2.62 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.9% | not timed | not timed | 0.07 ± 29.0% | 0.09 ± 11.5% | not timed | not timed | 0.35 ± 0.8% | | 1.00 | 5.11 | 3.67 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.45 ± 3.1% | not timed | not timed | 6.56 ± 0.1% | 0.59 ± 25.2% | not timed | not timed | 7.71 ± 1.4% | | 0.97 | 1.14 | 12.61 |
| dictionary/search/english-10 | 690 | 380.32 ± 5.8% | not timed | not timed | 166.09 ± 0.7% | 0.00 ± 0.3% | not timed | not timed | 405.78 ± 6.8% | | 0.94 | 2.29 | 135659.93 |
| dictionary/search/english-15 | 15 | 562.51 ± 1.4% | not timed | not timed | 560.08 ± 0.1% | 0.37 ± 0.1% | not timed | not timed | 565.79 ± 1.6% | | 0.99 | 1.00 | 1529.11 |
| folly/awyer-inn-busted | 1 | 21500.86 ± 0.1% | not timed | not timed | 129.14 ± 0.1% | 43.98 ± 0.3% | not timed | not timed | 21487.22 ± 0.2% | | 1.00 | 166.49 | 488.84 |
| folly/literal-never-match-rare | 0 | 21075.04 ± 0.4% | not timed | not timed | 19894.29 ± 0.3% | 40734.55 ± 0.5% | not timed | not timed | 21078.81 ± 0.4% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12778.70 ± 3.2% | not timed | not timed | 19839.61 ± 0.3% | 2192.87 ± 1.0% | not timed | not timed | 12804.90 ± 2.9% | | 1.00 | 0.64 | 5.83 |
| folly/literal-never-match-tricksy | 1 | 8866.35 ± 0.2% | not timed | not timed | 4409.79 ± 0.1% | 3042.20 ± 0.1% | not timed | not timed | 8860.99 ± 0.2% | | 1.00 | 2.01 | 2.91 |
| grep/every-line | 239963 | 1299.54 ± 0.4% | not timed | not timed | 951.30 ± 1.5% | 377.10 ± 18.5% | not timed | not timed | 1305.79 ± 2.9% | | 1.00 | 1.37 | 3.45 |
| grep/long-words-ascii | 5073 | 525.61 ± 0.4% | not timed | not timed | 468.38 ± 0.1% | 46.04 ± 6.2% | not timed | not timed | 525.86 ± 0.3% | | 1.00 | 1.12 | 11.42 |
| imported/leipzig/twain | 811 | 18932.04 ± 1.1% | not timed | not timed | 19527.65 ± 0.1% | 11958.50 ± 1.3% | not timed | not timed | 18982.23 ± 0.8% | | 1.00 | 0.97 | 1.58 |
| imported/leipzig/twain-insensitive | 965 | 9650.75 ± 2.4% | not timed | not timed | 4245.89 ± 0.1% | 37.70 ± 0.7% | not timed | not timed | 9777.27 ± 1.9% | | 0.99 | 2.27 | 255.99 |
| imported/leipzig/shing | 1540 | 14408.34 ± 3.2% | not timed | not timed | 13286.67 ± 0.3% | 34.03 ± 0.2% | not timed | not timed | 14784.25 ± 3.5% | | 0.97 | 1.08 | 423.46 |
| imported/leipzig/huck-saw | 262 | 8244.82 ± 2.5% | not timed | not timed | 5592.98 ± 0.1% | 31.72 ± 0.2% | not timed | not timed | 8431.10 ± 2.8% | | 0.98 | 1.47 | 259.90 |
| imported/leipzig/word-ending-nn | 262 | 602.94 ± 0.6% | not timed | not timed | 615.14 ± 0.2% | 24.89 ± 3.0% | not timed | not timed | 602.02 ± 1.1% | | 1.00 | 0.98 | 24.23 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10150.69 ± 1.1% | not timed | not timed | 4408.44 ± 0.4% | 11.50 ± 0.1% | not timed | not timed | 10205.45 ± 1.0% | | 0.99 | 2.30 | 882.59 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7793.66 ± 2.3% | not timed | not timed | 5478.50 ± 0.3% | 16.81 ± 0.0% | not timed | not timed | 7909.74 ± 2.5% | | 0.99 | 1.42 | 463.56 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4163.71 ± 0.9% | not timed | not timed | 416.81 ± 0.3% | 11.07 ± 0.1% | not timed | not timed | 4165.48 ± 1.5% | | 1.00 | 9.99 | 375.99 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7344.39 ± 2.1% | not timed | not timed | 614.41 ± 0.1% | 11.12 ± 0.2% | not timed | not timed | 7359.84 ± 2.3% | | 1.00 | 11.95 | 660.46 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7189.19 ± 43.2% | not timed | not timed | 614.62 ± 0.1% | 9.72 ± 0.0% | not timed | not timed | 7279.98 ± 3.0% | | 0.99 | 11.70 | 739.71 |
| imported/leipzig/tom-river | 2 | 6482.05 ± 2.3% | not timed | not timed | 5137.60 ± 0.2% | 31.07 ± 0.0% | not timed | not timed | 6589.26 ± 2.8% | | 0.98 | 1.26 | 208.61 |
| imported/leipzig/ing | 78424 | 602.25 ± 0.5% | not timed | not timed | 570.46 ± 0.1% | 28.13 ± 3.9% | not timed | not timed | 603.07 ± 1.0% | | 1.00 | 1.06 | 21.41 |
| imported/leipzig/ing-whitespace | 55248 | 1942.42 ± 1.2% | not timed | not timed | 1968.30 ± 0.6% | 20.03 ± 2.2% | not timed | not timed | 1952.23 ± 0.7% | | 0.99 | 0.99 | 96.97 |
| imported/leipzig/awyer-inn | 209 | 6335.20 ± 1.7% | not timed | not timed | 4272.57 ± 0.2% | 22.70 ± 0.1% | not timed | not timed | 6373.91 ± 1.5% | | 0.99 | 1.48 | 279.13 |
| imported/leipzig/quotes-bounded | 8886 | 2398.73 ± 1.0% | not timed | not timed | 3017.43 ± 0.5% | 38.23 ± 0.2% | not timed | not timed | 2409.65 ± 0.8% | | 1.00 | 0.79 | 62.74 |
| imported/leipzig/non-ascii-alternate | 2 | 12888.74 ± 1.9% | not timed | not timed | 5658.55 ± 0.2% | 50.97 ± 0.1% | not timed | not timed | 13063.66 ± 1.5% | | 0.99 | 2.28 | 252.88 |
| imported/leipzig/math-symbols | 69 | 1968.14 ± 0.7% | not timed | not timed | 613.69 ± 0.1% | 36.46 ± 0.1% | not timed | not timed | 1977.29 ± 1.1% | | 1.00 | 3.21 | 53.98 |
| imported/leipzig/bounded-strings-ending-z | 0 | 564.17 ± 0.3% | not timed | not timed | 617.45 ± 0.3% | 22.49 ± 0.2% | not timed | not timed | 557.96 ± 0.8% | | 1.01 | 0.91 | 25.08 |
| imported/lh3lh3-reb/uri | 17549 | 909.02 ± 0.5% | not timed | not timed | 1076.73 ± 0.1% | 28.22 ± 2.2% | not timed | not timed | 909.60 ± 0.4% | | 1.00 | 0.84 | 32.21 |
| imported/lh3lh3-reb/email | 15057 | 1309.98 ± 0.2% | not timed | not timed | 1165.16 ± 0.1% | 31.05 ± 2.4% | not timed | not timed | 1313.38 ± 0.2% | | 1.00 | 1.12 | 42.19 |
| imported/lh3lh3-reb/date | 668 | 1092.96 ± 0.3% | not timed | not timed | 1040.07 ± 0.2% | 51.47 ± 3.8% | not timed | not timed | 1095.07 ± 0.2% | | 1.00 | 1.05 | 21.23 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 655.30 ± 0.3% | not timed | not timed | 422.23 ± 0.2% | 15.80 ± 1.3% | not timed | not timed | 653.76 ± 0.1% | | 1.00 | 1.55 | 41.48 |
| imported/mariomka/email | 92 | 23395.60 ± 0.8% | not timed | not timed | 29013.50 ± 1.4% | 32.78 ± 0.2% | not timed | not timed | 23406.39 ± 1.6% | | 1.00 | 0.81 | 713.65 |
| imported/mariomka/uri | 5301 | 5566.45 ± 0.6% | not timed | not timed | 5864.03 ± 0.7% | 32.56 ± 0.7% | not timed | not timed | 5590.58 ± 1.3% | | 1.00 | 0.95 | 170.98 |
| imported/mariomka/ip | 5 | 2580.82 ± 3.0% | not timed | not timed | 2962.67 ± 0.2% | 20.63 ± 0.1% | not timed | not timed | 2576.66 ± 3.4% | | 1.00 | 0.87 | 125.10 |
| imported/rsc/no-exponential | 0 | 595.97 ± 0.1% | not timed | not timed | 320.77 ± 0.1% | 23.85 ± 0.1% | not timed | not timed | 595.22 ± 0.1% | | 1.00 | 1.86 | 24.99 |
| imported/rsc/literal | 1 | 2387.65 ± 2.3% | not timed | not timed | 1610.42 ± 4.4% | 186.91 ± 17.5% | not timed | not timed | 2392.32 ± 5.5% | | 1.00 | 1.48 | 12.77 |
| imported/rsc/not-literal | 2 | 887.08 ± 0.6% | not timed | not timed | 725.93 ± 1.7% | 46.15 ± 8.6% | not timed | not timed | 886.18 ± 2.7% | | 1.00 | 1.22 | 19.22 |
| imported/rsc/match-class | 1 | 1739.87 ± 8.4% | not timed | not timed | 1629.72 ± 0.4% | 58.47 ± 3.9% | not timed | not timed | 1742.70 ± 0.2% | | 1.00 | 1.07 | 29.76 |
| imported/rsc/match-class-in-range | 1 | 1746.26 ± 3.0% | not timed | not timed | 2303.93 ± 4.3% | 59.60 ± 7.4% | not timed | not timed | 1735.57 ± 0.1% | | 1.01 | 0.76 | 29.30 |
| imported/rsc/match-class-unicode | 1 | 558.05 ± 7.2% | not timed | not timed | 509.97 ± 0.1% | 72.57 ± 1.6% | not timed | not timed | 556.67 ± 0.2% | | 1.00 | 1.09 | 7.69 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1438.89 ± 0.2% | not timed | not timed | 937.22 ± 0.1% | 227.46 ± 0.4% | not timed | not timed | 1437.40 ± 0.1% | | 1.00 | 1.54 | 6.33 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21534.93 ± 0.2% | not timed | not timed | 14143.13 ± 0.1% | 3400.50 ± 0.8% | not timed | not timed | 21603.94 ± 0.1% | | 1.00 | 1.52 | 6.33 |
| imported/rsc/anchored-literal-short-match | 4 | 703.07 ± 1.8% | not timed | not timed | 477.41 ± 0.2% | 83.17 ± 7.9% | not timed | not timed | 717.85 ± 1.9% | | 0.98 | 1.47 | 8.45 |
| imported/rsc/anchored-literal-long-match | 4 | 10586.44 ± 1.9% | not timed | not timed | 7234.29 ± 0.1% | 1245.72 ± 7.2% | not timed | not timed | 10793.77 ± 0.5% | | 0.98 | 1.46 | 8.50 |
| imported/rsc/one-pass-short | 17 | 411.13 ± 6.7% | not timed | not timed | 216.86 ± 0.1% | 32.50 ± 13.4% | not timed | not timed | 417.25 ± 0.3% | | 0.99 | 1.90 | 12.65 |
| imported/rsc/one-pass-short-not | 17 | 275.34 ± 8.5% | not timed | not timed | 222.21 ± 0.2% | 31.90 ± 11.8% | not timed | not timed | 280.24 ± 0.1% | | 0.98 | 1.24 | 8.63 |
| imported/rsc/one-pass-long-prefix | 26 | 379.85 ± 1.9% | not timed | not timed | 282.16 ± 0.2% | 99.22 ± 16.6% | not timed | not timed | 383.61 ± 7.1% | | 0.99 | 1.35 | 3.83 |
| imported/rsc/one-pass-long-prefix-not | 26 | 384.92 ± 2.5% | not timed | not timed | 284.09 ± 0.7% | 63.29 ± 18.3% | not timed | not timed | 388.70 ± 2.5% | | 0.99 | 1.35 | 6.08 |
| imported/rsc/long-needle1 | 31 | 21838.15 ± 0.2% | not timed | not timed | 20126.75 ± 0.1% | 3.76 ± 0.1% | not timed | not timed | 21840.75 ± 0.2% | | 1.00 | 1.09 | 5804.55 |
| imported/rsc/long-needle2 | 31 | 22058.65 ± 0.2% | not timed | not timed | 216.00 ± 0.2% | 3.76 ± 0.1% | not timed | not timed | 22059.69 ± 0.1% | | 1.00 | 102.12 | 5860.85 |
| imported/rsc/easy0-32 | 26 | 1396.09 ± 6.7% | not timed | not timed | 1522.20 ± 0.1% | 148.22 ± 19.4% | not timed | not timed | 1393.03 ± 0.3% | | 1.00 | 0.92 | 9.42 |
| imported/rsc/easy0-1k | 26 | 12797.13 ± 6.8% | not timed | not timed | 12453.88 ± 0.4% | 2307.62 ± 13.0% | not timed | not timed | 12902.57 ± 0.1% | | 0.99 | 1.03 | 5.55 |
| imported/rsc/easy0-32k | 26 | 22625.95 ± 0.3% | not timed | not timed | 20335.52 ± 0.2% | 18782.01 ± 0.1% | not timed | not timed | 22703.37 ± 0.3% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21410.10 ± 3.6% | not timed | not timed | 19512.42 ± 3.7% | 35597.87 ± 7.8% | not timed | not timed | 21309.36 ± 2.3% | | 1.00 | 1.10 | 0.60 |
| imported/rsc/easy1-32 | 19 | 807.41 ± 2.7% | not timed | not timed | 632.44 ± 0.2% | 129.91 ± 17.7% | not timed | not timed | 814.05 ± 2.4% | | 0.99 | 1.28 | 6.22 |
| imported/rsc/easy1-1k | 19 | 16575.77 ± 2.6% | not timed | not timed | 12775.00 ± 0.2% | 2482.40 ± 16.8% | not timed | not timed | 16683.44 ± 2.1% | | 0.99 | 1.30 | 6.68 |
| imported/rsc/easy1-32k | 19 | 518313.64 ± 2.8% | not timed | not timed | 394595.32 ± 0.1% | 20517.28 ± 28.1% | not timed | not timed | 522481.21 ± 0.1% | | 0.99 | 1.31 | 25.26 |
| imported/rsc/easy1-1mb | 19 | 16676390.41 ± 0.2% | not timed | not timed | 12928248.58 ± 0.2% | 38476.11 ± 4.2% | not timed | not timed | 16762503.28 ± 0.2% | | 0.99 | 1.29 | 433.42 |
| imported/rsc/medium-32 | 27 | 782.30 ± 1.7% | not timed | not timed | 632.67 ± 0.4% | 69.44 ± 10.7% | not timed | not timed | 780.12 ± 0.5% | | 1.00 | 1.24 | 11.27 |
| imported/rsc/medium-1k | 27 | 13918.69 ± 0.4% | not timed | not timed | 11162.88 ± 0.2% | 72.19 ± 0.1% | not timed | not timed | 13849.79 ± 1.0% | | 1.00 | 1.25 | 192.82 |
| imported/rsc/medium-32k | 27 | 431831.26 ± 0.6% | not timed | not timed | 349912.18 ± 0.2% | 48.27 ± 0.1% | not timed | not timed | 431019.39 ± 0.6% | | 1.00 | 1.23 | 8946.70 |
| imported/rsc/medium-1mb | 27 | 13992937.15 ± 0.3% | not timed | not timed | 11122714.85 ± 0.4% | 46.86 ± 0.1% | not timed | not timed | 13895414.95 ± 0.3% | | 1.01 | 1.26 | 298579.75 |
| imported/rsc/hard-32 | 58 | 423.07 ± 2.0% | not timed | not timed | 364.41 ± 0.2% | 49.65 ± 6.8% | not timed | not timed | 424.66 ± 0.1% | | 1.00 | 1.16 | 8.52 |
| imported/rsc/hard-1k | 27 | 13660.32 ± 0.2% | not timed | not timed | 11325.44 ± 0.1% | 40.69 ± 0.2% | not timed | not timed | 13645.62 ± 0.1% | | 1.00 | 1.21 | 335.72 |
| imported/rsc/hard-32k | 27 | 426690.02 ± 0.1% | not timed | not timed | 360256.82 ± 0.1% | 29.37 ± 0.1% | not timed | not timed | 425941.29 ± 0.4% | | 1.00 | 1.18 | 14526.32 |
| imported/rsc/hard-1mb | 51 | 8471031.28 ± 0.3% | not timed | not timed | 7251754.04 ± 0.1% | 29.43 ± 0.1% | not timed | not timed | 8487808.02 ± 0.2% | | 1.00 | 1.17 | 287844.67 |
| imported/rsc/reallyhard0-32 | 58 | 268.56 ± 2.4% | not timed | not timed | 220.95 ± 0.1% | 49.73 ± 6.8% | not timed | not timed | 269.36 ± 0.2% | | 1.00 | 1.22 | 5.40 |
| imported/rsc/reallyhard0-1k | 27 | 591.37 ± 0.2% | not timed | not timed | 582.43 ± 0.1% | 40.81 ± 0.1% | not timed | not timed | 588.53 ± 0.3% | | 1.00 | 1.02 | 14.49 |
| imported/rsc/reallyhard0-32k | 27 | 608.99 ± 0.1% | not timed | not timed | 614.13 ± 0.2% | 29.36 ± 0.0% | not timed | not timed | 605.78 ± 0.1% | | 1.01 | 0.99 | 20.75 |
| imported/rsc/reallyhard0-1mb | 51 | 563.20 ± 0.3% | not timed | not timed | 615.61 ± 0.1% | 29.42 ± 0.0% | not timed | not timed | 558.03 ± 0.8% | | 1.01 | 0.91 | 19.14 |
| imported/rsc/reallyreallyhard0-32 | 47 | 294.34 ± 5.7% | not timed | not timed | 196.30 ± 0.4% | 60.34 ± 6.4% | not timed | not timed | 294.62 ± 1.9% | | 1.00 | 1.50 | 4.88 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6911.84 ± 0.2% | not timed | not timed | 5929.96 ± 0.1% | 33.38 ± 3.1% | not timed | not timed | 6934.75 ± 0.1% | | 1.00 | 1.17 | 207.04 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21768.91 ± 0.1% | not timed | not timed | 19130.06 ± 0.2% | 24.81 ± 0.6% | not timed | not timed | 21769.87 ± 0.1% | | 1.00 | 1.14 | 877.26 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21253.17 ± 1.2% | not timed | not timed | 19711.25 ± 1.3% | 24.96 ± 1.2% | not timed | not timed | 21426.55 ± 0.9% | | 0.99 | 1.08 | 851.64 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 287.40 ± 1.9% | not timed | not timed | 211.08 ± 0.1% | 61.26 ± 10.0% | not timed | not timed | 287.03 ± 1.6% | | 1.00 | 1.36 | 4.69 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5900.04 ± 0.1% | not timed | not timed | 6138.15 ± 0.1% | 33.62 ± 2.6% | not timed | not timed | 5898.20 ± 0.2% | | 1.00 | 0.96 | 175.50 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21012.14 ± 0.3% | not timed | not timed | 19291.42 ± 0.2% | 25.00 ± 1.8% | not timed | not timed | 21040.60 ± 0.3% | | 1.00 | 1.09 | 840.65 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21336.92 ± 1.9% | not timed | not timed | 19727.90 ± 2.5% | 24.83 ± 0.7% | not timed | not timed | 21687.02 ± 2.0% | | 0.98 | 1.08 | 859.47 |
| imported/sherlock/name-sherlock | 776 | 19703.70 ± 0.6% | not timed | not timed | 18541.41 ± 0.2% | 10124.14 ± 14.3% | not timed | not timed | 19735.76 ± 6.1% | | 1.00 | 1.06 | 1.95 |
| imported/sherlock/name-holmes | 2766 | 14674.10 ± 1.7% | not timed | not timed | 15553.91 ± 0.2% | 3057.98 ± 4.7% | not timed | not timed | 14870.64 ± 1.5% | | 0.99 | 0.94 | 4.80 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19708.43 ± 2.1% | not timed | not timed | 18488.81 ± 0.4% | 8054.04 ± 18.7% | not timed | not timed | 19727.10 ± 1.9% | | 1.00 | 1.07 | 2.45 |
| imported/sherlock/name-sherlock-casei | 816 | 15382.60 ± 0.2% | not timed | not timed | 4009.95 ± 0.2% | 32.44 ± 0.3% | not timed | not timed | 15416.41 ± 0.2% | | 1.00 | 3.84 | 474.18 |
| imported/sherlock/name-holmes-casei | 2802 | 9195.36 ± 3.6% | not timed | not timed | 3318.42 ± 0.1% | 37.58 ± 0.2% | not timed | not timed | 9223.98 ± 3.0% | | 1.00 | 2.77 | 244.69 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12253.94 ± 0.2% | not timed | not timed | 3938.81 ± 0.2% | 32.50 ± 0.2% | not timed | not timed | 12260.51 ± 0.3% | | 1.00 | 3.11 | 377.02 |
| imported/sherlock/name-whitespace | 1461 | 15178.89 ± 6.6% | not timed | not timed | 14567.98 ± 0.5% | 6762.91 ± 43.4% | not timed | not timed | 15237.98 ± 1.7% | | 1.00 | 1.04 | 2.24 |
| imported/sherlock/name-alt1 | 1142 | 11577.24 ± 0.2% | not timed | not timed | 16383.91 ± 1.2% | 4150.38 ± 23.7% | not timed | not timed | 11589.78 ± 2.7% | | 1.00 | 0.71 | 2.79 |
| imported/sherlock/name-alt2 | 3542 | 8838.70 ± 0.2% | not timed | not timed | 3824.03 ± 0.0% | 31.30 ± 0.2% | not timed | not timed | 8843.28 ± 0.2% | | 1.00 | 2.31 | 282.38 |
| imported/sherlock/name-alt3 | 4507 | 5508.58 ± 0.4% | not timed | not timed | 3625.42 ± 0.2% | 9.94 ± 0.1% | not timed | not timed | 5513.56 ± 0.4% | | 1.00 | 1.52 | 554.03 |
| imported/sherlock/name-alt3-casei | 4593 | 1503.56 ± 1.9% | not timed | not timed | 284.73 ± 0.3% | 6.46 ± 0.2% | not timed | not timed | 1510.26 ± 1.5% | | 1.00 | 5.28 | 232.69 |
| imported/sherlock/name-alt4 | 3686 | 6348.41 ± 0.1% | not timed | not timed | 3772.19 ± 0.1% | 31.16 ± 0.1% | not timed | not timed | 6344.31 ± 0.1% | | 1.00 | 1.68 | 203.75 |
| imported/sherlock/name-alt4-casei | 4254 | 2774.40 ± 2.5% | not timed | not timed | 2576.78 ± 0.1% | 19.85 ± 0.2% | not timed | not timed | 2786.73 ± 1.1% | | 1.00 | 1.08 | 139.73 |
| imported/sherlock/name-alt5 | 4028 | 6350.31 ± 0.2% | not timed | not timed | 3743.43 ± 0.2% | 21.67 ± 0.1% | not timed | not timed | 6348.41 ± 0.3% | | 1.00 | 1.70 | 293.10 |
| imported/sherlock/name-alt5-casei | 4104 | 3429.92 ± 1.6% | not timed | not timed | 2218.05 ± 0.1% | 14.36 ± 0.0% | not timed | not timed | 3439.48 ± 0.6% | | 1.00 | 1.55 | 238.80 |
| imported/sherlock/no-match-uncommon | 0 | 21686.23 ± 0.3% | not timed | not timed | 19656.84 ± 0.7% | 36419.94 ± 0.5% | not timed | not timed | 21700.40 ± 0.4% | | 1.00 | 1.10 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19512.85 ± 0.3% | not timed | not timed | 19650.91 ± 0.4% | 1279.01 ± 1.0% | not timed | not timed | 19527.69 ± 0.1% | | 1.00 | 0.99 | 15.26 |
| imported/sherlock/no-match-really-common | 0 | 15208.24 ± 0.2% | not timed | not timed | 18800.50 ± 0.5% | 1271.53 ± 0.1% | not timed | not timed | 15214.75 ± 0.3% | | 1.00 | 0.81 | 11.96 |
| imported/sherlock/the-lower | 21654 | 2229.21 ± 0.7% | not timed | not timed | 2328.73 ± 0.7% | 244.64 ± 18.9% | not timed | not timed | 2227.75 ± 5.3% | | 1.00 | 0.96 | 9.11 |
| imported/sherlock/the-upper | 2223 | 11379.21 ± 9.5% | not timed | not timed | 13558.15 ± 0.7% | 2893.58 ± 25.3% | not timed | not timed | 12330.56 ± 9.4% | | 0.92 | 0.84 | 3.93 |
| imported/sherlock/the-casei | 23961 | 1917.42 ± 0.4% | not timed | not timed | 1321.14 ± 0.4% | 34.75 ± 0.1% | not timed | not timed | 1924.14 ± 0.3% | | 1.00 | 1.45 | 55.18 |
| imported/sherlock/everything-greedy | 581881 | 277.92 ± 1.1% | not timed | not timed | 164.31 ± 0.2% | 28.66 ± 34.4% | not timed | not timed | 279.38 ± 0.3% | | 0.99 | 1.69 | 9.70 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.72 ± 0.1% | not timed | not timed | 212.70 ± 0.2% | 32.89 ± 0.3% | not timed | not timed | 490.94 ± 0.1% | | 1.00 | 2.32 | 14.98 |
| imported/sherlock/letters | 447175 | 60.56 ± 0.5% | not timed | not timed | 32.82 ± 0.1% | 6.60 ± 1.3% | not timed | not timed | 60.90 ± 0.4% | | 0.99 | 1.85 | 9.17 |
| imported/sherlock/letters-upper | 14180 | 447.08 ± 1.4% | not timed | not timed | 370.09 ± 0.1% | 29.36 ± 21.9% | not timed | not timed | 451.00 ± 0.2% | | 0.99 | 1.21 | 15.23 |
| imported/sherlock/letters-lower | 432995 | 61.71 ± 1.3% | not timed | not timed | 33.72 ± 0.1% | 7.16 ± 21.6% | not timed | not timed | 61.89 ± 0.7% | | 1.00 | 1.83 | 8.61 |
| imported/sherlock/words | 447639 | 110.67 ± 6.0% | not timed | not timed | 82.81 ± 0.3% | 13.98 ± 20.4% | not timed | not timed | 110.44 ± 0.5% | | 1.00 | 1.34 | 7.92 |
| imported/sherlock/before-holmes | 4073 | 10220.80 ± 0.3% | not timed | not timed | 8469.34 ± 0.5% | 23.77 ± 2.4% | not timed | not timed | 10202.33 ± 0.5% | | 1.00 | 1.21 | 430.08 |
| imported/sherlock/before-after-holmes | 2593 | 9602.56 ± 0.9% | not timed | not timed | 9506.81 ± 0.3% | 24.05 ± 1.1% | not timed | not timed | 9601.20 ± 0.3% | | 1.00 | 1.01 | 399.35 |
| imported/sherlock/holmes-cochar-watson | 150 | 5218.56 ± 0.2% | not timed | not timed | 3422.93 ± 0.2% | 31.00 ± 0.1% | not timed | not timed | 5224.32 ± 0.4% | | 1.00 | 1.52 | 168.32 |
| imported/sherlock/holmes-coword-watson | 14309 | 1260.35 ± 2.6% | not timed | not timed | 1121.38 ± 0.2% | 6.78 ± 0.7% | not timed | not timed | 1258.04 ± 5.2% | | 1.00 | 1.12 | 185.99 |
| imported/sherlock/quotes | 14437 | 1463.40 ± 0.3% | not timed | not timed | 1753.90 ± 0.8% | 35.00 ± 0.2% | not timed | not timed | 1466.24 ± 0.2% | | 1.00 | 0.83 | 41.82 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17337.64 ± 0.3% | not timed | not timed | 16115.47 ± 0.3% | 36.55 ± 0.2% | not timed | not timed | 17371.04 ± 0.3% | | 1.00 | 1.08 | 474.30 |
| imported/sherlock/word-ending-n | 35297 | 477.23 ± 0.1% | not timed | not timed | 409.39 ± 0.1% | 23.45 ± 26.1% | not timed | not timed | 476.20 ± 1.1% | | 1.00 | 1.17 | 20.35 |
| imported/sherlock/repeated-class-negation | 2130 | 12123.83 ± 0.7% | not timed | not timed | 11012.31 ± 0.7% | 11.57 ± 0.5% | not timed | not timed | 12139.20 ± 0.3% | | 1.00 | 1.10 | 1047.71 |
| imported/sherlock/ing-suffix | 20547 | 561.41 ± 0.4% | not timed | not timed | 516.65 ± 0.1% | 28.78 ± 0.1% | not timed | not timed | 562.25 ± 0.2% | | 1.00 | 1.09 | 19.51 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1651.54 ± 0.3% | not timed | not timed | 2088.37 ± 0.3% | 20.49 ± 0.2% | not timed | not timed | 1654.93 ± 0.4% | | 1.00 | 0.79 | 80.61 |
| opt/accelerate/whole-line | 239963 | 456.61 ± 0.3% | not timed | not timed | 372.35 ± 1.0% | 91.76 ± 15.5% | not timed | not timed | 457.70 ± 0.1% | | 1.00 | 1.23 | 4.98 |
| opt/accelerate/non-dna | 16745 | 419.43 ± 0.4% | not timed | not timed | 397.50 ± 0.1% | 29.52 ± 21.3% | not timed | not timed | 421.80 ± 0.9% | | 0.99 | 1.06 | 14.21 |
| opt/backtrack/words-english | 40536 | 130.02 ± 0.3% | not timed | not timed | 93.62 ± 0.1% | 19.81 ± 5.6% | not timed | not timed | 130.16 ± 5.6% | | 1.00 | 1.39 | 6.56 |
| opt/fixed-length/too-small-ascii | 0 | 1328.03 ± 0.7% | not timed | not timed | 683.85 ± 3.2% | 79.72 ± 0.8% | not timed | not timed | 1338.81 ± 1.0% | | 0.99 | 1.94 | 16.66 |
| opt/fixed-length/too-big-ascii | 0 | 10535.71 ± 0.7% | not timed | not timed | 5690.85 ± 0.2% | 121.24 ± 0.8% | not timed | not timed | 10494.58 ± 0.8% | | 1.00 | 1.85 | 86.90 |
| opt/fixed-length/go33484-1 | 0 | 2031775.60 ± 0.7% | not timed | not timed | 1102683.62 ± 0.3% | 61047.85 ± 0.7% | not timed | not timed | 2017981.81 ± 1.1% | | 1.01 | 1.84 | 33.28 |
| opt/fixed-length/go33484-2 | 0 | 2033403.54 ± 0.7% | not timed | not timed | 1103202.21 ± 0.5% | 32031.95 ± 1.8% | not timed | not timed | 2015441.88 ± 0.9% | | 1.01 | 1.84 | 63.48 |
| opt/fixed-length/go33484-3 | 0 | 203310.01 ± 1.2% | not timed | not timed | 108916.59 ± 0.1% | 766.15 ± 0.4% | not timed | not timed | 201450.40 ± 1.4% | | 1.01 | 1.87 | 265.37 |
| opt/literal-alt/one-pattern | 1 | 562.26 ± 2.1% | not timed | not timed | 542.77 ± 0.3% | 0.40 ± 0.2% | not timed | not timed | 563.16 ± 1.9% | | 1.00 | 1.04 | 1421.28 |
| opt/onepass/fn-predicate | 916 | 358.92 ± 0.6% | not timed | not timed | 335.07 ± 0.2% | 200.67 ± 15.4% | not timed | not timed | 373.88 ± 0.9% | | 0.96 | 1.07 | 1.79 |
| opt/onepass/first-three-words-english | 35128 | 181.62 ± 12.0% | not timed | not timed | 199.47 ± 0.3% | 81.81 ± 11.9% | not timed | not timed | 183.06 ± 7.0% | | 0.99 | 0.91 | 2.22 |
| opt/prefilter/literal-english | 1 | 19660.80 ± 0.3% | not timed | not timed | 19802.20 ± 0.2% | 17400.40 ± 0.9% | not timed | not timed | 19670.56 ± 0.2% | | 1.00 | 0.99 | 1.13 |
| opt/prefilter/literal-casei-english | 1 | 13563.01 ± 0.3% | not timed | not timed | 4307.71 ± 0.1% | 32.67 ± 0.3% | not timed | not timed | 13594.13 ± 0.4% | | 1.00 | 3.15 | 415.16 |
| opt/prefilter/literal-russian | 1 | 21574.77 ± 0.5% | not timed | not timed | 20025.08 ± 0.4% | 3313.86 ± 0.6% | not timed | not timed | 21558.26 ± 0.4% | | 1.00 | 1.08 | 6.51 |
| opt/prefilter/literal-casei-russian | 1 | 8557.00 ± 0.5% | not timed | not timed | 3886.91 ± 0.1% | 31.65 ± 0.3% | not timed | not timed | 8573.95 ± 0.2% | | 1.00 | 2.20 | 270.38 |
| opt/prefilter/rust-functions | 948 | 6755.11 ± 0.9% | not timed | not timed | 8924.34 ± 1.4% | 1864.43 ± 0.4% | not timed | not timed | 6770.02 ± 0.7% | | 1.00 | 0.76 | 3.62 |
| opt/reverse-anchored/word-end | 1 | 29545358.13 ± 0.3% | not timed | not timed | 20606505.57 ± 0.2% | 50.30 ± 0.1% | not timed | not timed | 29537854.73 ± 0.1% | | 1.00 | 1.43 | 587363.70 |
| opt/reverse-inner/holmes | 2593 | 9610.77 ± 0.8% | not timed | not timed | 9503.20 ± 0.2% | 23.85 ± 1.8% | not timed | not timed | 9615.38 ± 0.6% | | 1.00 | 1.01 | 402.92 |
| opt/reverse-inner/email | 47 | 35576.97 ± 2.2% | not timed | not timed | 44709.56 ± 0.5% | 32.37 ± 0.2% | not timed | not timed | 35864.25 ± 1.9% | | 0.99 | 0.80 | 1099.20 |
| opt/reverse-inner/factored-prefix | 3542 | 599.75 ± 0.1% | not timed | not timed | 596.70 ± 0.1% | 12.56 ± 0.2% | not timed | not timed | 600.08 ± 0.3% | | 1.00 | 1.01 | 47.76 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20867.57 ± 0.2% | not timed | not timed | 618.52 ± 0.0% | 75.24 ± 0.1% | not timed | not timed | 20531.69 ± 0.0% | | 1.02 | 33.74 | 277.36 |
| opt/reverse-inner/no-quadratic-forward | 0 | 638.78 ± 5.1% | not timed | not timed | 287.11 ± 0.1% | 24.79 ± 0.1% | not timed | not timed | 662.01 ± 4.5% | | 0.96 | 2.22 | 25.77 |
| opt/reverse-suffix/holmes | 4073 | 10198.07 ± 0.4% | not timed | not timed | 8472.82 ± 0.4% | 24.22 ± 1.0% | not timed | not timed | 10185.44 ± 0.3% | | 1.00 | 1.20 | 421.10 |
| opt/reverse-suffix/no-quadratic | 0 | 20490.53 ± 0.1% | not timed | not timed | 613.62 ± 0.7% | 75.26 ± 0.1% | not timed | not timed | 20790.48 ± 0.1% | | 0.99 | 33.39 | 272.25 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.70 ± 3.2% | not timed | not timed | 131.15 ± 0.1% | 13.38 ± 16.6% | not timed | not timed | 160.55 ± 2.8% | | 1.00 | 1.23 | 12.01 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 160.66 ± 2.3% | not timed | not timed | 131.18 ± 0.2% | 13.33 ± 13.7% | not timed | not timed | 160.37 ± 4.6% | | 1.00 | 1.22 | 12.05 |
| reported/i1095-word-repetition/unicode-search | 512 | 205.31 ± 28.0% | not timed | not timed | 0.55 ± 0.2% | 112.30 ± 8.2% | not timed | not timed | 206.72 ± 22.9% | | 0.99 | 375.84 | 1.83 |
| reported/i1095-word-repetition/ascii-search | 256 | 322.53 ± 1.1% | not timed | not timed | 289.27 ± 0.7% | 103.81 ± 0.8% | not timed | not timed | 322.91 ± 0.4% | | 1.00 | 1.11 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10138.32 ± 1.0% | not timed | not timed | 4390.09 ± 0.8% | 11.48 ± 0.2% | not timed | not timed | 10210.14 ± 0.9% | | 0.99 | 2.31 | 882.77 |
| reported/i13-subset-regex/original-unicode | 4094 | 10124.83 ± 1.3% | not timed | not timed | 249.17 ± 2.8% | 11.50 ± 0.5% | not timed | not timed | 10091.38 ± 1.0% | | 1.00 | 40.63 | 880.50 |
| reported/i13-subset-regex/big-ascii | 1955 | 9634.49 ± 2.3% | not timed | not timed | 67.85 ± 3.6% | 9.85 ± 0.1% | not timed | not timed | 9602.74 ± 2.5% | | 1.00 | 142.01 | 978.40 |
| reported/i13-subset-regex/big-unicode | 1955 | 9480.02 ± 4.1% | not timed | not timed | 12.26 ± 55.0% | 9.84 ± 1.3% | not timed | not timed | 9570.12 ± 3.8% | | 0.99 | 773.15 | 963.28 |
| reported/i13-subset-regex/huge-ascii | 55 | 9117.70 ± 4.0% | not timed | not timed | 11.05 ± 0.1% | 8.69 ± 0.2% | not timed | not timed | 9142.56 ± 5.4% | | 1.00 | 825.38 | 1049.12 |
| reported/i13-subset-regex/huge-unicode | 55 | 9076.02 ± 3.1% | not timed | not timed | 11.01 ± 0.3% | 8.74 ± 0.1% | not timed | not timed | 9119.61 ± 2.5% | | 1.00 | 824.01 | 1038.46 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.86 ± 0.1% | not timed | not timed | 11.04 ± 0.1% | 8.75 ± 0.2% | not timed | not timed | 5.83 ± 0.1% | | 1.01 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.86 ± 0.1% | not timed | not timed | 10.99 ± 0.3% | 8.75 ± 0.3% | not timed | not timed | 5.84 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 487.67 ± 0.3% | not timed | not timed | 101.86 ± 0.2% | 6.65 ± 0.7% | not timed | not timed | 487.76 ± 0.3% | | 1.00 | 4.79 | 73.35 |
| reported/i787-keywords/opt-ascii | 5674 | 487.43 ± 0.4% | not timed | not timed | 273.88 ± 0.2% | 10.20 ± 0.2% | not timed | not timed | 488.14 ± 0.4% | | 1.00 | 1.78 | 47.81 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.3% | not timed | not timed | 4.98 ± 0.1% | 0.05 ± 0.2% | not timed | not timed | 7.20 ± 0.3% | | 1.00 | 1.44 | 146.15 |
| slow/quadratic-regex-2x | 199 | 3.45 ± 0.2% | not timed | not timed | 2.75 ± 0.2% | 0.01 ± 0.2% | not timed | not timed | 3.45 ± 0.4% | | 1.00 | 1.25 | 271.51 |
| slow/quadratic-haystack-1x | 100 | 22.58 ± 7.0% | not timed | not timed | 10.06 ± 0.0% | 1.01 ± 12.8% | not timed | not timed | 22.52 ± 1.8% | | 1.00 | 2.24 | 22.32 |
| slow/quadratic-haystack-2x | 200 | 20.04 ± 0.9% | not timed | not timed | 5.53 ± 0.2% | 0.54 ± 0.5% | not timed | not timed | 19.94 ± 8.1% | | 1.00 | 3.62 | 36.85 |
| unicode/codepoints/any-one | 1112064 | 288.94 ± 0.8% | not timed | not timed | 177.51 ± 0.1% | 17.43 ± 20.9% | not timed | not timed | 289.01 ± 0.6% | | 1.00 | 1.63 | 16.58 |
| unicode/codepoints/any-all | 4382592 | 287.45 ± 0.1% | not timed | not timed | 245.56 ± 0.1% | 115.91 ± 0.3% | not timed | not timed | 287.46 ± 0.1% | | 1.00 | 1.17 | 2.48 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.76 ± 0.9% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 602.65 ± 0.8% | not timed | not timed | 615.71 ± 0.3% | 134.89 ± 0.1% | not timed | not timed | 603.59 ± 0.6% | | 1.00 | 0.98 | 4.47 |
| unicode/overlapping-words/ascii | 6156 | 45.34 ± 0.4% | not timed | not timed | 38.93 ± 0.0% | 3.90 ± 1.5% | not timed | not timed | 45.32 ± 0.2% | | 1.00 | 1.16 | 11.62 |
| unicode/overlapping-words/english | 6156 | 20.05 ± 2.4% | not timed | not timed | 3.24 ± 1.0% | 2.32 ± 0.6% | not timed | not timed | 18.19 ± 0.3% | | 1.10 | 6.19 | 8.64 |
| unicode/overlapping-words/russian | 5710 | 9.81 ± 4.9% | not timed | not timed | 3.12 ± 0.2% | 6.18 ± 9.8% | not timed | not timed | 9.02 ± 0.2% | | 1.09 | 3.15 | 1.59 |
| unicode/word/boundary-any-english | 450561 | 125.39 ± 9.7% | not timed | not timed | 82.45 ± 0.2% | 11.54 ± 28.7% | not timed | not timed | 125.89 ± 2.4% | | 1.00 | 1.52 | 10.87 |
| unicode/word/boundary-long-english | 3466 | 612.85 ± 0.3% | not timed | not timed | 603.12 ± 0.2% | 32.51 ± 0.8% | not timed | not timed | 614.53 ± 0.1% | | 1.00 | 1.02 | 18.85 |
| unicode/word/around-holmes-english | 27 | 18139.22 ± 0.1% | not timed | not timed | 19530.56 ± 0.3% | 22.24 ± 0.7% | not timed | not timed | 18191.84 ± 0.3% | | 1.00 | 0.93 | 815.51 |
| wild/bibleref/long | 874 | 566.06 ± 0.2% | not timed | not timed | 584.49 ± 0.1% | 6.81 ± 0.2% | not timed | not timed | 566.19 ± 0.3% | | 1.00 | 0.97 | 83.11 |
| wild/bibleref/short | 30 | 28.14 ± 1.2% | not timed | not timed | 31.21 ± 0.2% | 13.97 ± 9.4% | not timed | not timed | 28.54 ± 3.8% | | 0.99 | 0.90 | 2.01 |
| wild/bibleref/line | 874 | 392.61 ± 3.7% | not timed | not timed | 218.17 ± 0.1% | 9.23 ± 4.2% | not timed | not timed | 392.59 ± 0.2% | | 1.00 | 1.80 | 42.53 |
| wild/caddy/caddy | 6 | 413.18 ± 8.1% | not timed | not timed | 242.73 ± 0.1% | 69.09 ± 14.6% | not timed | not timed | 413.83 ± 0.3% | | 1.00 | 1.70 | 5.98 |
| wild/dot-star-capture/rust-src-tools | 6 | 1047.59 ± 0.1% | not timed | not timed | 347.38 ± 0.2% | 13.49 ± 0.2% | not timed | not timed | 1049.31 ± 0.2% | | 1.00 | 3.02 | 77.65 |
| wild/ruff/noqa | 84 | 440.07 ± 0.2% | not timed | not timed | 475.72 ± 0.1% | 19.49 ± 2.1% | not timed | not timed | 439.63 ± 1.1% | | 1.00 | 0.93 | 22.58 |
| wild/ruff/unnecessary-coding-comment | 16 | 972.85 ± 0.4% | not timed | not timed | 704.21 ± 0.2% | 135.85 ± 11.2% | not timed | not timed | 974.21 ± 0.5% | | 1.00 | 1.38 | 7.16 |
| wild/ruff/string-quote-prefix | 2972 | 1410.53 ± 0.7% | not timed | not timed | 423.09 ± 0.1% | 313.05 ± 25.5% | not timed | not timed | 1411.12 ± 0.8% | | 1.00 | 3.33 | 4.51 |
| wild/ruff/space-around-operator | 1224378 | 221.45 ± 1.9% | not timed | not timed | 187.10 ± 0.1% | 18.22 ± 1.6% | not timed | not timed | 222.13 ± 1.4% | | 1.00 | 1.18 | 12.15 |
| wild/ruff/shebang | 282 | 1017.52 ± 0.7% | not timed | not timed | 330.43 ± 0.0% | 120.39 ± 9.7% | not timed | not timed | 1017.37 ± 0.6% | | 1.00 | 3.08 | 8.45 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13523.66 ± 0.2% | not timed | not timed | 13730.66 ± 0.3% | 6865.25 ± 1.2% | not timed | not timed | 13530.73 ± 0.2% | | 1.00 | 0.98 | 1.97 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12871.23 ± 0.3% | not timed | not timed | 13411.89 ± 0.2% | 6355.97 ± 0.4% | not timed | not timed | 12864.14 ± 0.3% | | 1.00 | 0.96 | 2.03 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12681.07 ± 0.4% | not timed | not timed | 13568.86 ± 0.6% | 6613.27 ± 35.5% | not timed | not timed | 12695.84 ± 5.9% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9709.55 ± 0.5% | not timed | not timed | 13532.31 ± 0.4% | 6721.63 ± 0.6% | not timed | not timed | 9721.07 ± 0.5% | | 1.00 | 0.72 | 1.44 |
| wild/url/search | 234965 | 464.17 ± 0.6% | not timed | not timed | 65.50 ± 0.6% | 2.23 ± 0.7% | not timed | not timed | 462.80 ± 0.6% | | 1.00 | 7.09 | 207.71 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 11.0% | not timed | not timed | 0.01 ± 0.6% | 0.01 ± 23.2% | not timed | not timed | 0.03 ± 4.0% | | 0.99 | 3.05 | 4.16 |
| dictionary/compile/english-15 | 1 | 0.35 ± 24.5% | not timed | not timed | 0.07 ± 0.4% | 0.10 ± 4.8% | not timed | not timed | 0.35 ± 2.1% | | 0.99 | 5.03 | 3.35 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.22 ± 4.4% | not timed | not timed | 0.02 ± 0.9% | 34.89 ± 10.8% | not timed | not timed | 0.22 ± 4.9% | | 1.01 | 11.75 | 0.0063 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.36 ± 2.1% | not timed | not timed | 11.48 ± 0.4% | 58.48 ± 20.5% | not timed | not timed | 46.40 ± 2.8% | | 1.00 | 4.04 | 0.79 |
| reported/i787-keywords/compile | 1 | 35.51 ± 5.4% | not timed | not timed | 2.11 ± 0.9% | 16.69 ± 36.1% | not timed | not timed | 35.59 ± 2.7% | | 1.00 | 16.80 | 2.13 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 348.98 ± 5.5% | not timed | not timed | 121.12 ± 0.2% | 568.86 ± 24.0% | not timed | not timed | 370.64 ± 5.6% | | 0.94 | 2.88 | 0.61 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.52 ± 1.8% | not timed | not timed | 4.06 ± 0.5% | 43.28 ± 8.2% | not timed | not timed | 45.79 ± 2.3% | | 0.99 | 11.21 | 1.05 |
| unicode/compile/one-letter | 53 | 6.51 ± 3.0% | not timed | not timed | 4.50 ± 0.6% | 65.75 ± 8.4% | not timed | not timed | 6.51 ± 12.5% | | 1.00 | 1.44 | 0.0989 |
| unicode/compile/fifty-letters | 1 | 1.03 ± 18.4% | not timed | not timed | 0.10 ± 0.6% | 64.18 ± 14.3% | not timed | not timed | 1.01 ± 1.7% | | 1.02 | 10.58 | 0.0160 |
| unicode/compile/fifty-letters-ascii | 1 | 220.95 ± 6.1% | not timed | not timed | 52.85 ± 0.2% | 198.38 ± 17.7% | not timed | not timed | 225.18 ± 11.6% | | 0.98 | 4.18 | 1.11 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 344.85 ± 8.5% | not timed | not timed | 47.29 ± 0.5% | 668.78 ± 29.0% | not timed | not timed | 352.70 ± 0.9% | | 0.98 | 7.29 | 0.52 |
| unicode/compile/match-every-line-ascii | 4 | 611.94 ± 8.3% | not timed | not timed | 144.64 ± 0.5% | 676.90 ± 29.7% | not timed | not timed | 624.12 ± 4.1% | | 0.98 | 4.23 | 0.90 |
| unicode/compile/negated-class-matches-codepoint | 1 | 303.32 ± 3.5% | not timed | not timed | 51.18 ± 0.5% | 1191.42 ± 25.6% | not timed | not timed | 310.62 ± 7.0% | | 0.98 | 5.93 | 0.25 |
| wild/bibleref/compile | 3 | 5.60 ± 6.6% | not timed | not timed | 1.90 ± 0.5% | 31.13 ± 17.0% | not timed | not timed | 5.78 ± 22.2% | | 0.97 | 2.94 | 0.18 |
| wild/url/compile | 1 | 0.53 ± 16.3% | not timed | not timed | 0.14 ± 0.1% | 0.45 ± 30.7% | not timed | not timed | 0.54 ± 13.9% | | 0.98 | 3.70 | 1.19 |

