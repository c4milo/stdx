# bench-regex

| Field | Value |
|---|---|
| Commit | 2d4888da |
| Version | v0.14.0+40 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/52969251503 |
| Date | 2026-12-31 |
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
| literal: a word | 217 | 19228.06 ± 1.2% | 10659.35 ± 0.6% | 32.81 ± 0.2% | 18091.83 ± 1.6% | 9257.96 ± 7.2% | 17.62 ± 0.3% | 87.08 ± 0.1% | 19240.40 ± 0.8% | 1.80 | 1.00 | 1.06 | 2.08 |
| literal: a word that is not there | 0 | 21509.39 ± 2.2% | 9761.43 ± 0.4% | 32.59 ± 0.2% | 19468.39 ± 1.4% | 28785.14 ± 1.2% | 17.31 ± 0.2% | 82.71 ± 0.2% | 21436.72 ± 1.5% | 2.20 | 1.00 | 1.10 | 0.75 |
| literal: one of four words | 661 | 6318.29 ± 0.2% | 1775.78 ± 0.3% | 16.42 ± 0.2% | 3945.44 ± 0.2% | 21.91 ± 0.1% | 5.48 ± 0.1% | 6.93 ± 0.3% | 6328.33 ± 0.9% | 3.56 | 1.00 | 1.60 | 288.33 |
| literal: a word in any case | 217 | 14203.83 ± 0.2% | 1902.00 ± 0.1% | 23.66 ± 0.1% | 3967.60 ± 0.2% | 38.06 ± 0.5% | refused | differs | 14246.33 ± 0.8% | 7.47 | 1.00 | 3.58 | 373.24 |
| literal: an href attribute | 33 | 15432.80 ± 1.3% | 608.83 ± 0.4% | 30.06 ± 0.2% | 16797.50 ± 6.5% | 2265.63 ± 0.6% | 13.30 ± 0.5% | 75.65 ± 0.5% | 15559.42 ± 5.0% | 25.35 | 0.99 | 0.92 | 6.81 |
| literal: a word, second text | 123 | 19457.44 ± 2.3% | 4520.43 ± 0.6% | 32.23 ± 0.3% | 17946.54 ± 1.7% | 7579.53 ± 4.5% | 20.36 ± 0.4% | 70.69 ± 0.3% | 19432.83 ± 1.9% | 4.30 | 1.00 | 1.08 | 2.57 |
| class: two capitalized words | 1331 | 1153.02 ± 0.5% | 603.66 ± 1.4% | 30.27 ± 0.1% | 585.05 ± 0.1% | 40.73 ± 3.3% | 14.81 ± 0.3% | 68.92 ± 0.3% | 1158.00 ± 0.3% | 1.91 | 1.00 | 1.97 | 28.31 |
| class: a word that ends in ing | 3399 | 576.56 ± 0.3% | 573.00 ± 0.2% | 19.86 ± 0.1% | 547.73 ± 0.1% | 29.60 ± 5.5% | 8.27 ± 0.2% | 18.44 ± 0.5% | 575.91 ± 0.3% | 1.01 | 1.00 | 1.05 | 19.48 |
| class: a word in capitals | 2332 | 1536.69 ± 0.2% | 607.76 ± 0.3% | 32.03 ± 0.2% | 570.55 ± 0.1% | 43.52 ± 3.2% | 17.27 ± 0.4% | 83.28 ± 1.2% | 1537.14 ± 0.2% | 2.53 | 1.00 | 2.69 | 35.31 |
| class: a number | 8288 | 2646.29 ± 1.0% | 847.37 ± 0.1% | 31.67 ± 0.2% | 1727.32 ± 0.3% | 40.31 ± 12.8% | 0.56 ± 0.1% | 56.73 ± 0.8% | 2655.72 ± 0.4% | 3.12 | 1.00 | 1.53 | 65.64 |
| class: two capitalized words, second text | 5359 | 523.71 ± 0.2% | 531.41 ± 0.1% | 26.98 ± 0.1% | 483.50 ± 0.1% | 35.48 ± 10.9% | 17.39 ± 0.2% | 64.02 ± 0.3% | 523.31 ± 0.1% | 0.99 | 1.00 | 1.08 | 14.76 |
| other: a word between two words | 6104 | 778.17 ± 0.2% | 604.33 ± 0.2% | 26.94 ± 0.3% | 738.58 ± 0.3% | 105.75 ± 18.3% | 11.33 ± 0.0% | 69.97 ± 0.2% | 780.26 ± 0.3% | 1.29 | 1.00 | 1.05 | 7.36 |
| other: a number before a unit, second text | 1481 | 6122.41 ± 0.9% | 1137.03 ± 0.2% | 30.44 ± 0.1% | 5627.86 ± 0.6% | 40.87 ± 0.1% | 18.45 ± 0.1% | 66.95 ± 0.1% | 6102.52 ± 1.0% | 5.38 | 1.00 | 1.09 | 149.79 |
| other: a heading's start tag | 110 | 13787.12 ± 1.1% | 742.91 ± 0.1% | 31.45 ± 0.3% | 1704.20 ± 0.3% | 1579.29 ± 4.6% | 16.31 ± 0.3% | 89.07 ± 0.3% | 13857.89 ± 1.8% | 18.56 | 0.99 | 8.09 | 8.73 |
| other: a whole word | 217 | 15978.24 ± 1.8% | 601.13 ± 0.2% | 33.26 ± 0.5% | 14435.87 ± 0.7% | 49.40 ± 0.2% | 13.24 ± 0.4% | 56.28 ± 0.1% | 16010.18 ± 1.0% | 26.58 | 1.00 | 1.11 | 323.48 |
| other: a line's first word, second text | 3716 | 2597.73 ± 0.7% | 596.71 ± 0.3% | 35.04 ± 0.3% | 1714.37 ± 0.4% | 62.49 ± 2.2% | refused | refused | 2606.16 ± 0.7% | 4.35 | 1.00 | 1.52 | 41.57 |
| other: fourteen octets before an x | 87 | 21884.16 ± 0.9% | 235.35 ± 0.4% | 7.69 ± 0.2% | 3955.76 ± 1.0% | 10.64 ± 0.3% | differs | 17.73 ± 0.5% | 21689.88 ± 6.2% | 92.99 | 1.01 | 5.53 | 2057.15 |
| other: a Greek word | 21815 | 527.47 ± 0.3% | 425.93 ± 0.1% | 39.22 ± 0.1% | 289.76 ± 0.3% | 43.41 ± 10.6% | differs | refused | 532.26 ± 0.8% | 1.24 | 0.99 | 1.82 | 12.15 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.47 ± 0.2% | 29.46 ± 0.1% | 0.99 ± 0.2% | 19.86 ± 0.2% | 2.77 ± 0.7% | differs | 3.97 ± 0.1% | 29.44 ± 0.1% | 1.00 | 1.00 | 1.48 | 10.64 |
| a UUID | 32895 | 23.95 ± 0.1% | 24.11 ± 0.2% | 0.82 ± 0.3% | 15.15 ± 0.3% | 3.10 ± 0.6% | 0.75 ± 0.3% | 3.59 ± 0.8% | 23.89 ± 0.3% | 0.99 | 1.00 | 1.58 | 7.73 |
| an IPv4 address | 33176 | 38.72 ± 0.1% | 38.65 ± 0.3% | 2.27 ± 0.2% | 29.34 ± 0.4% | 6.68 ± 0.1% | differs | 4.18 ± 0.4% | 38.75 ± 0.2% | 1.00 | 1.00 | 1.32 | 5.79 |
| a date and time | 32954 | 34.15 ± 0.2% | 34.33 ± 0.2% | 1.58 ± 0.2% | 20.93 ± 0.9% | 7.04 ± 0.2% | 1.31 ± 0.2% | 7.14 ± 0.3% | 34.45 ± 0.1% | 0.99 | 0.99 | 1.63 | 4.85 |
| a field path | 32606 | 32.25 ± 0.5% | 32.65 ± 0.3% | 1.12 ± 0.2% | 23.33 ± 0.2% | 3.52 ± 0.6% | differs | 2.96 ± 0.3% | 32.66 ± 0.3% | 0.99 | 0.99 | 1.38 | 9.17 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.48 ± 1.5% | 11.45 ± 1.0% | 11.28 ± 2.1% | 12.10 ± 0.1% | 4.95 ± 1.4% | 0.98 ± 1.2% | none | 11.48 ± 1.6% | 1.00 | 1.00 | 0.95 | 2.32 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 255.53 ± 0.2% | 255.52 ± 0.1% | 301.09 ± 0.2% | 86.49 ± 0.5% | 220.94 ± 2.2% | 504.68 ± 0.9% | 3853.33 ± 3.0% | 255.47 ± 0.1% | 1.00 | 1.00 | 2.95 | 1.16 |
| a UUID | 62 | 181.43 ± 0.5% | 181.47 ± 0.2% | 204.13 ± 0.3% | 45.92 ± 0.9% | 99.71 ± 0.9% | 204.97 ± 2.6% | 4272.37 ± 0.4% | 181.60 ± 0.2% | 1.00 | 1.00 | 3.95 | 1.82 |
| an IPv4 address | 29 | 415.21 ± 0.5% | 416.01 ± 0.9% | 550.43 ± 0.6% | 77.39 ± 0.9% | 130.91 ± 1.8% | 310.97 ± 0.7% | 7611.90 ± 0.3% | 415.47 ± 0.4% | 1.00 | 1.00 | 5.37 | 3.17 |
| a date and time | 56 | 265.29 ± 0.3% | 265.20 ± 0.3% | 314.80 ± 0.2% | 72.37 ± 0.2% | 137.23 ± 1.7% | 350.81 ± 3.0% | 4876.52 ± 0.7% | 265.33 ± 0.2% | 1.00 | 1.00 | 3.67 | 1.93 |
| a field path | 39 | 279.60 ± 0.5% | 279.58 ± 0.4% | 335.95 ± 0.9% | 79.01 ± 1.1% | 205.25 ± 0.5% | 534.82 ± 5.3% | 4928.99 ± 3.0% | 279.78 ± 0.7% | 1.00 | 1.00 | 3.54 | 1.36 |
| literal: a word | 7 | 574.14 ± 0.4% | 616.74 ± 0.3% | 978.91 ± 0.6% | 508.43 ± 0.3% | 631.16 ± 2.1% | 985.58 ± 0.9% | 30426.48 ± 0.1% | 575.00 ± 0.5% | 0.93 | 1.00 | 1.13 | 0.91 |
| literal: a word that is not there | 8 | 544.34 ± 0.2% | 586.99 ± 0.2% | 907.84 ± 0.1% | 465.74 ± 0.2% | 602.10 ± 2.5% | 936.52 ± 0.9% | 29087.54 ± 0.1% | 544.94 ± 0.3% | 0.93 | 1.00 | 1.17 | 0.90 |
| literal: one of four words | 26 | 234.07 ± 0.4% | 345.24 ± 0.5% | 439.42 ± 0.4% | 49.83 ± 0.9% | 241.42 ± 1.3% | 379.34 ± 0.3% | 15453.65 ± 0.2% | 234.34 ± 0.5% | 0.68 | 1.00 | 4.70 | 0.97 |
| literal: a word in any case | 11 | 436.16 ± 0.2% | 466.16 ± 0.2% | 644.27 ± 0.2% | 15.58 ± 0.3% | 643.16 ± 3.9% | refused | 23203.63 ± 0.3% | 436.33 ± 0.2% | 0.94 | 1.00 | 28.00 | 0.68 |
| literal: an href attribute | 12 | 304.08 ± 0.5% | 313.12 ± 0.5% | 383.80 ± 0.3% | 44.36 ± 1.2% | 499.40 ± 0.9% | 783.11 ± 0.6% | 22107.60 ± 0.5% | 303.81 ± 0.2% | 0.97 | 1.00 | 6.85 | 0.61 |
| literal: a word, second text | 10 | 493.39 ± 0.9% | 536.94 ± 0.3% | 798.26 ± 0.1% | 392.72 ± 0.8% | 537.93 ± 1.8% | 806.11 ± 0.5% | 27119.35 ± 0.2% | 494.10 ± 0.4% | 0.92 | 1.00 | 1.26 | 0.92 |
| class: two capitalized words | 23 | 426.99 ± 0.2% | 445.56 ± 0.2% | 605.23 ± 0.4% | 100.10 ± 0.2% | 496.23 ± 0.8% | 769.47 ± 2.2% | 6591.25 ± 0.2% | 426.56 ± 0.3% | 0.96 | 1.00 | 4.27 | 0.86 |
| class: a word that ends in ing | 9 | 551.46 ± 0.5% | 605.30 ± 0.3% | 949.46 ± 0.3% | 133.92 ± 1.6% | 761.93 ± 0.8% | 1163.21 ± 0.6% | 16193.66 ± 0.2% | 551.10 ± 0.3% | 0.91 | 1.00 | 4.12 | 0.72 |
| class: a word in capitals | 16 | 516.62 ± 0.3% | 546.62 ± 0.3% | 804.25 ± 0.1% | 136.47 ± 0.5% | 747.93 ± 1.7% | 1083.26 ± 0.8% | 8708.11 ± 0.3% | 517.24 ± 0.3% | 0.95 | 1.00 | 3.79 | 0.69 |
| class: a number | 6 | 671.22 ± 0.7% | 720.86 ± 0.3% | 1243.80 ± 0.1% | 42.13 ± 0.4% | 1385.31 ± 12.5% | 1997.31 ± 0.9% | 22907.76 ± 0.2% | 672.03 ± 0.2% | 0.93 | 1.00 | 15.93 | 0.48 |
| class: two capitalized words, second text | 23 | 425.96 ± 0.3% | 445.36 ± 0.7% | 604.56 ± 0.4% | 103.03 ± 0.4% | 500.29 ± 1.5% | 789.94 ± 1.8% | 6596.26 ± 0.2% | 426.72 ± 0.4% | 0.96 | 1.00 | 4.13 | 0.85 |
| other: a word between two words | 13 | 482.17 ± 0.3% | 499.07 ± 0.2% | 708.55 ± 0.7% | 131.51 ± 0.8% | 494.55 ± 11.1% | 844.24 ± 0.5% | 14924.14 ± 0.6% | 481.84 ± 0.2% | 0.97 | 1.00 | 3.67 | 0.97 |
| other: a number before a unit, second text | 15 | 441.11 ± 0.6% | 482.69 ± 0.1% | 678.33 ± 0.5% | 39.56 ± 0.2% | 636.18 ± 0.6% | 942.92 ± 1.2% | 15262.23 ± 0.9% | 441.47 ± 0.4% | 0.91 | 1.00 | 11.15 | 0.69 |
| other: a heading's start tag | 13 | 320.58 ± 0.9% | 326.45 ± 0.5% | 404.58 ± 1.0% | 10.56 ± 17.5% | 622.63 ± 2.3% | 894.16 ± 0.7% | 18262.57 ± 0.3% | 321.18 ± 0.5% | 0.98 | 1.00 | 30.34 | 0.51 |
| other: a whole word | 11 | 507.36 ± 0.2% | 538.44 ± 0.4% | 795.11 ± 0.2% | 118.93 ± 0.7% | 569.26 ± 2.2% | 845.20 ± 0.7% | 26639.93 ± 0.2% | 507.17 ± 0.5% | 0.94 | 1.00 | 4.27 | 0.89 |
| other: a line's first word, second text | 17 | 510.20 ± 0.8% | 543.14 ± 0.3% | 805.28 ± 0.2% | 128.27 ± 0.3% | 706.15 ± 0.7% | refused | refused | 511.32 ± 0.8% | 0.94 | 1.00 | 3.98 | 0.72 |
| other: fourteen octets before an x | 16 | 104.81 ± 0.1% | 149.89 ± 0.1% | 165.30 ± 0.3% | 6.82 ± 38.2% | 449.27 ± 11.0% | 447.19 ± 0.7% | 12791.48 ± 0.4% | 104.96 ± 0.2% | 0.70 | 1.00 | 15.37 | 0.23 |
| other: a Greek word | 8 | 503.47 ± 0.2% | 633.22 ± 0.4% | 1013.50 ± 0.4% | 11.65 ± 8.3% | 1377.15 ± 1.9% | 1941.89 ± 0.5% | refused | 503.92 ± 0.4% | 0.80 | 1.00 | 43.22 | 0.37 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17062.28 ± 1.3% | not timed | not timed | 15994.33 ± 1.0% | 2001.43 ± 18.8% | not timed | not timed | 17057.95 ± 0.5% | | 1.00 | 1.07 | 8.53 |
| 01-literal/sherlock-casei-en | 522 | 11737.90 ± 1.2% | not timed | not timed | 3592.52 ± 0.1% | 32.44 ± 0.7% | not timed | not timed | 11760.50 ± 0.6% | | 1.00 | 3.27 | 361.80 |
| 01-literal/sherlock-ru | 724 | 17929.68 ± 0.9% | not timed | not timed | 17297.20 ± 1.4% | 1541.94 ± 21.3% | not timed | not timed | 17983.98 ± 0.5% | | 1.00 | 1.04 | 11.63 |
| 01-literal/sherlock-casei-ru | 746 | 6160.34 ± 0.5% | not timed | not timed | 3331.99 ± 0.1% | 30.73 ± 0.5% | not timed | not timed | 6164.52 ± 0.1% | | 1.00 | 1.85 | 200.47 |
| 01-literal/sherlock-zh | 30 | 17984.86 ± 2.3% | not timed | not timed | 18284.08 ± 1.3% | 2759.86 ± 14.5% | not timed | not timed | 17947.03 ± 1.2% | | 1.00 | 0.98 | 6.52 |
| 02-literal-alternate/sherlock-en | 714 | 6080.22 ± 0.4% | not timed | not timed | 3930.61 ± 0.2% | 16.65 ± 0.3% | not timed | not timed | 6087.84 ± 0.2% | | 1.00 | 1.55 | 365.19 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1962.28 ± 1.1% | not timed | not timed | 697.46 ± 0.1% | 11.04 ± 0.1% | not timed | not timed | 1965.61 ± 0.9% | | 1.00 | 2.81 | 177.70 |
| 02-literal-alternate/sherlock-ru | 899 | 5537.09 ± 0.5% | not timed | not timed | 3250.38 ± 0.1% | 22.68 ± 0.0% | not timed | not timed | 5546.68 ± 0.2% | | 1.00 | 1.70 | 244.13 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2037.18 ± 0.4% | not timed | not timed | 1231.26 ± 0.2% | 9.10 ± 0.2% | not timed | not timed | 2036.17 ± 0.4% | | 1.00 | 1.65 | 223.91 |
| 02-literal-alternate/sherlock-zh | 207 | 7277.35 ± 0.4% | not timed | not timed | 4163.14 ± 0.1% | 31.48 ± 0.1% | not timed | not timed | 7266.28 ± 0.5% | | 1.00 | 1.75 | 231.14 |
| 03-date/ascii | 111817 | 132.43 ± 1.0% | not timed | not timed | 94.34 ± 0.4% | 0.20 ± 1.7% | not timed | not timed | 133.33 ± 1.7% | | 0.99 | 1.40 | 647.62 |
| 04-ruff-noqa/real | 84 | 445.21 ± 0.1% | not timed | not timed | 479.21 ± 0.1% | 19.53 ± 1.0% | not timed | not timed | 445.63 ± 0.1% | | 1.00 | 0.93 | 22.80 |
| 04-ruff-noqa/tweaked | 44 | 829.96 ± 0.3% | not timed | not timed | 469.39 ± 0.0% | 364.68 ± 0.3% | not timed | not timed | 831.21 ± 0.2% | | 1.00 | 1.77 | 2.28 |
| 05-lexer-veryl/single | 124800 | 5.87 ± 0.4% | not timed | not timed | 5.42 ± 0.2% | 0.20 ± 3.9% | not timed | not timed | 5.89 ± 0.4% | | 1.00 | 1.08 | 28.77 |
| 06-cloud-flare-redos/original | 107 | 445.21 ± 0.2% | not timed | not timed | 212.20 ± 0.1% | 24.91 ± 0.2% | not timed | not timed | 445.39 ± 0.3% | | 1.00 | 2.10 | 17.87 |
| 06-cloud-flare-redos/simplified-short | 102 | 444.64 ± 8.5% | not timed | not timed | 226.65 ± 0.1% | 26.70 ± 6.0% | not timed | not timed | 445.03 ± 0.3% | | 1.00 | 1.96 | 16.65 |
| 06-cloud-flare-redos/simplified-long | 10000 | 623.03 ± 1.8% | not timed | not timed | 257.15 ± 0.3% | 28.85 ± 0.3% | not timed | not timed | 623.17 ± 1.9% | | 1.00 | 2.42 | 21.60 |
| 07-unicode-character-data/parse-line | 558784 | 240.37 ± 0.2% | not timed | not timed | 178.89 ± 0.2% | 42.56 ± 0.4% | not timed | not timed | 240.86 ± 0.3% | | 1.00 | 1.34 | 5.65 |
| 08-words/all-english | 56691 | 125.45 ± 0.3% | not timed | not timed | 81.58 ± 0.1% | 13.12 ± 10.8% | not timed | not timed | 125.92 ± 0.4% | | 1.00 | 1.54 | 9.56 |
| 08-words/long-english | 839 | 616.69 ± 0.5% | not timed | not timed | 595.53 ± 0.1% | 32.57 ± 0.6% | not timed | not timed | 615.47 ± 0.3% | | 1.00 | 1.04 | 18.94 |
| 09-aws-keys/full | 0 | 1001.36 ± 0.1% | not timed | not timed | 492.68 ± 0.2% | 64.54 ± 0.1% | not timed | not timed | 1001.10 ± 0.1% | | 1.00 | 2.03 | 15.52 |
| 09-aws-keys/quick | 0 | 960.21 ± 0.2% | not timed | not timed | 997.50 ± 0.1% | 418.63 ± 0.5% | not timed | not timed | 964.75 ± 0.2% | | 1.00 | 0.96 | 2.29 |
| 10-bounded-repeat/letters-en | 1833 | 577.43 ± 2.4% | not timed | not timed | 517.99 ± 0.5% | 19.54 ± 0.5% | not timed | not timed | 573.81 ± 2.8% | | 1.01 | 1.11 | 29.55 |
| 10-bounded-repeat/letters-ru | 3475 | 506.95 ± 1.5% | not timed | not timed | 478.31 ± 0.0% | 21.91 ± 9.5% | not timed | not timed | 507.43 ± 1.2% | | 1.00 | 1.06 | 23.14 |
| 10-bounded-repeat/context | 53 | 107.55 ± 2.0% | not timed | not timed | 65.92 ± 0.4% | 19.84 ± 0.3% | not timed | not timed | 107.63 ± 1.9% | | 1.00 | 1.63 | 5.42 |
| 10-bounded-repeat/capitals | 11 | 638.23 ± 8.2% | not timed | not timed | 618.45 ± 0.2% | 36.64 ± 0.1% | not timed | not timed | 638.43 ± 7.9% | | 1.00 | 1.03 | 17.42 |
| 11-unstructured-to-json/extract | 600 | 91.14 ± 0.2% | not timed | not timed | 77.06 ± 0.2% | 48.99 ± 0.5% | not timed | not timed | 91.40 ± 0.3% | | 1.00 | 1.18 | 1.86 |
| 12-dictionary/single | 1 | 560.53 ± 1.4% | not timed | not timed | 559.18 ± 0.2% | 0.41 ± 0.4% | not timed | not timed | 561.02 ± 1.3% | | 1.00 | 1.00 | 1380.56 |
| 14-quadratic/1x | 100 | 22.52 ± 1.4% | not timed | not timed | 10.12 ± 0.1% | 0.96 ± 2.9% | not timed | not timed | 22.63 ± 2.3% | | 1.00 | 2.22 | 23.41 |
| 14-quadratic/2x | 200 | 19.92 ± 0.5% | not timed | not timed | 5.55 ± 0.1% | 0.53 ± 2.0% | not timed | not timed | 20.06 ± 0.7% | | 0.99 | 3.59 | 37.51 |
| 14-quadratic/10x | 1000 | 12.38 ± 1.1% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.7% | not timed | not timed | 12.48 ± 1.3% | | 0.99 | 10.19 | 107.33 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.09 ± 2.7% | not timed | not timed | 0.34 ± 0.7% | 0.53 ± 3.3% | not timed | not timed | 1.10 ± 0.4% | | 0.99 | 3.19 | 2.07 |
| 04-ruff-noqa/compile-real | 1 | 117.09 ± 1.5% | not timed | not timed | 13.69 ± 0.4% | 137.19 ± 1.8% | not timed | not timed | 117.25 ± 0.8% | | 1.00 | 8.56 | 0.85 |
| 05-lexer-veryl/compile-single | 1 | 14.56 ± 0.6% | not timed | not timed | 2.55 ± 1.1% | 6.35 ± 2.0% | not timed | not timed | 14.59 ± 2.0% | | 1.00 | 5.70 | 2.29 |
| 07-unicode-character-data/compile | 1 | 116.95 ± 1.1% | not timed | not timed | 25.53 ± 0.1% | 35.69 ± 2.3% | not timed | not timed | 116.99 ± 0.6% | | 1.00 | 4.58 | 3.28 |
| 09-aws-keys/compile-full | 1 | 55.54 ± 0.5% | not timed | not timed | 8.28 ± 0.7% | 23.09 ± 1.4% | not timed | not timed | 55.66 ± 1.3% | | 1.00 | 6.71 | 2.41 |
| 09-aws-keys/compile-quick | 1 | 197.28 ± 0.8% | not timed | not timed | 46.68 ± 0.2% | 132.84 ± 1.5% | not timed | not timed | 197.14 ± 1.4% | | 1.00 | 4.23 | 1.49 |
| 10-bounded-repeat/compile-context | 1 | 68.72 ± 1.9% | not timed | not timed | 11.03 ± 0.1% | 15.70 ± 8.2% | not timed | not timed | 69.40 ± 1.3% | | 0.99 | 6.23 | 4.38 |
| 10-bounded-repeat/compile-capitals | 1 | 81.80 ± 2.2% | not timed | not timed | 8.03 ± 0.2% | 23.55 ± 2.2% | not timed | not timed | 82.25 ± 1.5% | | 0.99 | 10.19 | 3.47 |
| 11-unstructured-to-json/compile | 1 | 182.85 ± 1.0% | not timed | not timed | 40.94 ± 0.6% | 66.40 ± 18.3% | not timed | not timed | 183.38 ± 0.4% | | 1.00 | 4.47 | 2.75 |
| 12-dictionary/compile-single | 1 | 0.34 ± 3.3% | not timed | not timed | 0.07 ± 61.4% | 0.09 ± 6.7% | not timed | not timed | 0.35 ± 0.7% | | 0.99 | 5.08 | 3.83 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.83 ± 2.2% | not timed | not timed | 6.74 ± 0.4% | 0.54 ± 17.1% | not timed | not timed | 7.88 ± 4.9% | | 0.99 | 1.16 | 14.57 |
| dictionary/search/english-10 | 690 | 400.60 ± 6.5% | not timed | not timed | 164.12 ± 0.8% | 0.00 ± 1.6% | not timed | not timed | 366.49 ± 5.7% | | 1.09 | 2.44 | 150216.33 |
| dictionary/search/english-15 | 15 | 558.48 ± 1.3% | not timed | not timed | 560.93 ± 0.1% | 0.37 ± 0.4% | not timed | not timed | 558.93 ± 1.6% | | 1.00 | 1.00 | 1514.61 |
| folly/awyer-inn-busted | 1 | 21347.31 ± 0.1% | not timed | not timed | 143.64 ± 0.2% | 43.79 ± 0.1% | not timed | not timed | 21349.80 ± 0.1% | | 1.00 | 148.62 | 487.49 |
| folly/literal-never-match-rare | 0 | 20866.34 ± 0.5% | not timed | not timed | 19651.08 ± 0.5% | 39989.12 ± 1.3% | not timed | not timed | 20850.97 ± 0.4% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12421.26 ± 1.2% | not timed | not timed | 19560.06 ± 0.3% | 2194.06 ± 0.9% | not timed | not timed | 12422.59 ± 1.1% | | 1.00 | 0.64 | 5.66 |
| folly/literal-never-match-tricksy | 1 | 8905.33 ± 0.2% | not timed | not timed | 4411.26 ± 0.3% | 3055.66 ± 0.8% | not timed | not timed | 8901.84 ± 0.2% | | 1.00 | 2.02 | 2.91 |
| grep/every-line | 239963 | 1299.31 ± 0.5% | not timed | not timed | 962.08 ± 0.2% | 381.89 ± 20.1% | not timed | not timed | 1305.44 ± 0.5% | | 1.00 | 1.35 | 3.40 |
| grep/long-words-ascii | 5073 | 526.93 ± 0.1% | not timed | not timed | 471.55 ± 0.1% | 46.25 ± 8.1% | not timed | not timed | 526.14 ± 0.3% | | 1.00 | 1.12 | 11.39 |
| imported/leipzig/twain | 811 | 18574.03 ± 2.8% | not timed | not timed | 19166.76 ± 0.5% | 11696.43 ± 11.6% | not timed | not timed | 18567.54 ± 1.7% | | 1.00 | 0.97 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9465.33 ± 1.3% | not timed | not timed | 4192.73 ± 2.1% | 37.75 ± 0.6% | not timed | not timed | 9509.28 ± 1.7% | | 1.00 | 2.26 | 250.76 |
| imported/leipzig/shing | 1540 | 13779.70 ± 6.1% | not timed | not timed | 12660.47 ± 44.2% | 34.16 ± 0.1% | not timed | not timed | 13737.82 ± 70.3% | | 1.00 | 1.09 | 403.36 |
| imported/leipzig/huck-saw | 262 | 8132.98 ± 3.0% | not timed | not timed | 5508.02 ± 1.1% | 31.58 ± 0.1% | not timed | not timed | 8290.25 ± 2.6% | | 0.98 | 1.48 | 257.51 |
| imported/leipzig/word-ending-nn | 262 | 604.72 ± 0.1% | not timed | not timed | 616.17 ± 0.2% | 24.82 ± 0.4% | not timed | not timed | 604.34 ± 0.5% | | 1.00 | 0.98 | 24.36 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10058.33 ± 2.2% | not timed | not timed | 4429.98 ± 1.6% | 11.52 ± 0.2% | not timed | not timed | 10050.32 ± 4.5% | | 1.00 | 2.27 | 873.21 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7742.00 ± 1.7% | not timed | not timed | 5467.20 ± 1.0% | 16.89 ± 0.0% | not timed | not timed | 7823.98 ± 1.6% | | 0.99 | 1.42 | 458.30 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4135.86 ± 0.4% | not timed | not timed | 416.80 ± 0.6% | 11.06 ± 0.1% | not timed | not timed | 4132.04 ± 2.0% | | 1.00 | 9.92 | 373.99 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7163.41 ± 2.2% | not timed | not timed | 614.85 ± 0.1% | 11.14 ± 0.1% | not timed | not timed | 7228.50 ± 3.7% | | 0.99 | 11.65 | 642.88 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7039.41 ± 2.0% | not timed | not timed | 615.01 ± 0.1% | 9.75 ± 0.0% | not timed | not timed | 7063.85 ± 0.4% | | 1.00 | 11.45 | 722.30 |
| imported/leipzig/tom-river | 2 | 6371.49 ± 1.8% | not timed | not timed | 5080.25 ± 0.6% | 31.08 ± 0.1% | not timed | not timed | 6419.45 ± 2.2% | | 0.99 | 1.25 | 204.99 |
| imported/leipzig/ing | 78424 | 600.71 ± 0.4% | not timed | not timed | 571.10 ± 0.1% | 28.04 ± 3.3% | not timed | not timed | 601.26 ± 0.9% | | 1.00 | 1.05 | 21.43 |
| imported/leipzig/ing-whitespace | 55248 | 1827.81 ± 1.0% | not timed | not timed | 2056.76 ± 0.4% | 20.53 ± 2.9% | not timed | not timed | 1901.86 ± 0.2% | | 0.96 | 0.89 | 89.02 |
| imported/leipzig/awyer-inn | 209 | 6245.65 ± 0.9% | not timed | not timed | 4241.58 ± 1.2% | 22.66 ± 0.1% | not timed | not timed | 6334.98 ± 0.5% | | 0.99 | 1.47 | 275.58 |
| imported/leipzig/quotes-bounded | 8886 | 2457.03 ± 3.6% | not timed | not timed | 2927.87 ± 0.8% | 38.19 ± 0.2% | not timed | not timed | 2453.31 ± 0.5% | | 1.00 | 0.84 | 64.34 |
| imported/leipzig/non-ascii-alternate | 2 | 12648.37 ± 1.1% | not timed | not timed | 5553.44 ± 1.8% | 50.89 ± 0.0% | not timed | not timed | 12695.80 ± 1.8% | | 1.00 | 2.28 | 248.53 |
| imported/leipzig/math-symbols | 69 | 1988.07 ± 0.6% | not timed | not timed | 613.38 ± 0.1% | 36.58 ± 0.1% | not timed | not timed | 1988.39 ± 0.2% | | 1.00 | 3.24 | 54.35 |
| imported/leipzig/bounded-strings-ending-z | 0 | 574.79 ± 0.1% | not timed | not timed | 618.00 ± 0.1% | 22.42 ± 0.1% | not timed | not timed | 570.78 ± 0.1% | | 1.01 | 0.93 | 25.64 |
| imported/lh3lh3-reb/uri | 17549 | 916.66 ± 0.1% | not timed | not timed | 1074.77 ± 0.1% | 28.30 ± 3.7% | not timed | not timed | 917.26 ± 0.2% | | 1.00 | 0.85 | 32.40 |
| imported/lh3lh3-reb/email | 15057 | 1320.80 ± 0.1% | not timed | not timed | 1174.85 ± 0.3% | 30.82 ± 2.4% | not timed | not timed | 1321.64 ± 0.2% | | 1.00 | 1.12 | 42.86 |
| imported/lh3lh3-reb/date | 668 | 1104.48 ± 0.2% | not timed | not timed | 1042.88 ± 0.5% | 51.26 ± 4.0% | not timed | not timed | 1105.56 ± 0.3% | | 1.00 | 1.06 | 21.55 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 661.24 ± 0.1% | not timed | not timed | 425.55 ± 0.1% | 15.83 ± 1.2% | not timed | not timed | 660.77 ± 0.1% | | 1.00 | 1.55 | 41.76 |
| imported/mariomka/email | 92 | 23127.51 ± 0.9% | not timed | not timed | 28975.46 ± 1.6% | 32.82 ± 0.2% | not timed | not timed | 23207.09 ± 1.5% | | 1.00 | 0.80 | 704.69 |
| imported/mariomka/uri | 5301 | 5297.01 ± 0.5% | not timed | not timed | 5952.67 ± 2.4% | 32.51 ± 0.3% | not timed | not timed | 5317.43 ± 1.5% | | 1.00 | 0.89 | 162.94 |
| imported/mariomka/ip | 5 | 2552.61 ± 3.2% | not timed | not timed | 2907.03 ± 0.4% | 21.01 ± 0.2% | not timed | not timed | 2553.28 ± 4.1% | | 1.00 | 0.88 | 121.50 |
| imported/rsc/no-exponential | 0 | 603.88 ± 0.1% | not timed | not timed | 314.87 ± 0.1% | 23.86 ± 0.3% | not timed | not timed | 603.37 ± 0.0% | | 1.00 | 1.92 | 25.31 |
| imported/rsc/literal | 1 | 2110.38 ± 18.1% | not timed | not timed | 1269.33 ± 0.4% | 212.62 ± 13.3% | not timed | not timed | 2373.06 ± 12.5% | | 0.89 | 1.66 | 9.93 |
| imported/rsc/not-literal | 2 | 873.37 ± 0.1% | not timed | not timed | 699.84 ± 0.3% | 46.24 ± 2.0% | not timed | not timed | 875.12 ± 8.9% | | 1.00 | 1.25 | 18.89 |
| imported/rsc/match-class | 1 | 1728.95 ± 3.4% | not timed | not timed | 1475.32 ± 0.1% | 58.45 ± 13.4% | not timed | not timed | 1728.06 ± 0.3% | | 1.00 | 1.17 | 29.58 |
| imported/rsc/match-class-in-range | 1 | 1718.28 ± 0.3% | not timed | not timed | 1857.16 ± 0.4% | 59.78 ± 0.3% | not timed | not timed | 1719.03 ± 0.2% | | 1.00 | 0.93 | 28.74 |
| imported/rsc/match-class-unicode | 1 | 552.18 ± 0.2% | not timed | not timed | 502.76 ± 0.1% | 72.42 ± 7.8% | not timed | not timed | 551.40 ± 2.0% | | 1.00 | 1.10 | 7.63 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1454.01 ± 0.2% | not timed | not timed | 888.47 ± 0.0% | 230.30 ± 0.8% | not timed | not timed | 1454.39 ± 0.1% | | 1.00 | 1.64 | 6.31 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21806.16 ± 0.1% | not timed | not timed | 11975.56 ± 0.1% | 3463.58 ± 0.4% | not timed | not timed | 21750.20 ± 0.1% | | 1.00 | 1.82 | 6.30 |
| imported/rsc/anchored-literal-short-match | 4 | 722.12 ± 1.8% | not timed | not timed | 467.64 ± 0.1% | 83.88 ± 11.4% | not timed | not timed | 720.47 ± 1.1% | | 1.00 | 1.54 | 8.61 |
| imported/rsc/anchored-literal-long-match | 4 | 10835.55 ± 0.3% | not timed | not timed | 7111.33 ± 0.1% | 1221.07 ± 2.6% | not timed | not timed | 10812.65 ± 0.1% | | 1.00 | 1.52 | 8.87 |
| imported/rsc/one-pass-short | 17 | 411.28 ± 7.5% | not timed | not timed | 208.73 ± 0.2% | 31.01 ± 13.3% | not timed | not timed | 427.01 ± 1.9% | | 0.96 | 1.97 | 13.26 |
| imported/rsc/one-pass-short-not | 17 | 279.60 ± 9.5% | not timed | not timed | 215.75 ± 0.2% | 31.97 ± 14.0% | not timed | not timed | 280.24 ± 2.2% | | 1.00 | 1.30 | 8.75 |
| imported/rsc/one-pass-long-prefix | 26 | 382.73 ± 1.6% | not timed | not timed | 277.21 ± 0.8% | 99.25 ± 11.8% | not timed | not timed | 386.15 ± 2.4% | | 0.99 | 1.38 | 3.86 |
| imported/rsc/one-pass-long-prefix-not | 26 | 388.11 ± 2.1% | not timed | not timed | 271.47 ± 0.1% | 65.64 ± 17.1% | not timed | not timed | 388.44 ± 2.0% | | 1.00 | 1.43 | 5.91 |
| imported/rsc/long-needle1 | 31 | 21903.57 ± 0.0% | not timed | not timed | 20087.04 ± 0.2% | 3.75 ± 0.1% | not timed | not timed | 21902.41 ± 0.1% | | 1.00 | 1.09 | 5846.83 |
| imported/rsc/long-needle2 | 31 | 22091.49 ± 0.2% | not timed | not timed | 216.17 ± 0.1% | 3.75 ± 0.1% | not timed | not timed | 22112.95 ± 0.2% | | 1.00 | 102.19 | 5895.88 |
| imported/rsc/easy0-32 | 26 | 1371.75 ± 1.9% | not timed | not timed | 1386.65 ± 0.2% | 146.41 ± 17.1% | not timed | not timed | 1371.09 ± 1.5% | | 1.00 | 0.99 | 9.37 |
| imported/rsc/easy0-1k | 26 | 12803.06 ± 2.9% | not timed | not timed | 11878.80 ± 0.1% | 2315.56 ± 11.4% | not timed | not timed | 12793.88 ± 1.5% | | 1.00 | 1.08 | 5.53 |
| imported/rsc/easy0-32k | 26 | 22684.39 ± 1.5% | not timed | not timed | 20352.26 ± 0.1% | 18754.97 ± 29.4% | not timed | not timed | 22705.47 ± 0.1% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21602.84 ± 1.7% | not timed | not timed | 19758.16 ± 1.1% | 36701.13 ± 2.2% | not timed | not timed | 21505.95 ± 1.7% | | 1.00 | 1.09 | 0.59 |
| imported/rsc/easy1-32 | 19 | 807.96 ± 2.3% | not timed | not timed | 618.74 ± 0.1% | 127.64 ± 20.9% | not timed | not timed | 804.79 ± 2.6% | | 1.00 | 1.31 | 6.33 |
| imported/rsc/easy1-1k | 19 | 16562.46 ± 2.5% | not timed | not timed | 12557.55 ± 0.3% | 2487.31 ± 17.1% | not timed | not timed | 16493.64 ± 0.3% | | 1.00 | 1.32 | 6.66 |
| imported/rsc/easy1-32k | 19 | 519979.97 ± 0.1% | not timed | not timed | 396293.48 ± 0.2% | 20445.55 ± 0.0% | not timed | not timed | 517162.15 ± 0.3% | | 1.01 | 1.31 | 25.43 |
| imported/rsc/easy1-1mb | 19 | 16645901.66 ± 0.1% | not timed | not timed | 12591873.78 ± 0.1% | 38601.67 ± 1.5% | not timed | not timed | 16543539.74 ± 0.5% | | 1.01 | 1.32 | 431.22 |
| imported/rsc/medium-32 | 27 | 776.79 ± 0.5% | not timed | not timed | 618.60 ± 0.2% | 70.35 ± 13.6% | not timed | not timed | 779.07 ± 1.9% | | 1.00 | 1.26 | 11.04 |
| imported/rsc/medium-1k | 27 | 13831.73 ± 0.3% | not timed | not timed | 11047.77 ± 0.4% | 72.19 ± 0.0% | not timed | not timed | 13876.87 ± 0.3% | | 1.00 | 1.25 | 191.61 |
| imported/rsc/medium-32k | 27 | 428636.12 ± 0.1% | not timed | not timed | 341884.99 ± 0.1% | 48.87 ± 0.1% | not timed | not timed | 431914.25 ± 0.2% | | 0.99 | 1.25 | 8770.93 |
| imported/rsc/medium-1mb | 27 | 13559956.16 ± 0.1% | not timed | not timed | 11052311.41 ± 0.1% | 48.93 ± 0.1% | not timed | not timed | 13858656.49 ± 0.3% | | 0.98 | 1.23 | 277142.85 |
| imported/rsc/hard-32 | 58 | 419.37 ± 0.1% | not timed | not timed | 362.52 ± 0.1% | 49.55 ± 8.1% | not timed | not timed | 422.44 ± 2.1% | | 0.99 | 1.16 | 8.46 |
| imported/rsc/hard-1k | 27 | 13504.11 ± 0.4% | not timed | not timed | 11144.38 ± 0.2% | 40.75 ± 0.1% | not timed | not timed | 13597.30 ± 0.4% | | 0.99 | 1.21 | 331.43 |
| imported/rsc/hard-32k | 27 | 421414.29 ± 0.9% | not timed | not timed | 347075.85 ± 0.4% | 29.36 ± 0.1% | not timed | not timed | 424798.18 ± 0.1% | | 0.99 | 1.21 | 14354.55 |
| imported/rsc/hard-1mb | 51 | 8402093.27 ± 0.4% | not timed | not timed | 7094455.48 ± 0.1% | 29.44 ± 0.1% | not timed | not timed | 8446101.03 ± 0.1% | | 0.99 | 1.18 | 285379.41 |
| imported/rsc/reallyhard0-32 | 58 | 268.20 ± 0.2% | not timed | not timed | 216.20 ± 0.4% | 49.53 ± 8.6% | not timed | not timed | 267.43 ± 2.7% | | 1.00 | 1.24 | 5.42 |
| imported/rsc/reallyhard0-1k | 27 | 581.15 ± 0.2% | not timed | not timed | 582.31 ± 0.1% | 40.76 ± 0.4% | not timed | not timed | 579.61 ± 0.1% | | 1.00 | 1.00 | 14.26 |
| imported/rsc/reallyhard0-32k | 27 | 598.75 ± 0.2% | not timed | not timed | 617.00 ± 0.1% | 29.35 ± 0.1% | not timed | not timed | 598.60 ± 0.5% | | 1.00 | 0.97 | 20.40 |
| imported/rsc/reallyhard0-1mb | 51 | 572.34 ± 0.2% | not timed | not timed | 616.92 ± 0.3% | 29.39 ± 0.1% | not timed | not timed | 569.55 ± 0.6% | | 1.00 | 0.93 | 19.48 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.01 ± 2.0% | not timed | not timed | 196.22 ± 0.3% | 61.48 ± 14.3% | not timed | not timed | 291.88 ± 3.7% | | 1.00 | 1.49 | 4.75 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6905.34 ± 0.1% | not timed | not timed | 5846.99 ± 0.3% | 34.37 ± 0.9% | not timed | not timed | 6918.59 ± 0.1% | | 1.00 | 1.18 | 200.91 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21801.92 ± 0.1% | not timed | not timed | 19193.86 ± 0.1% | 24.69 ± 1.7% | not timed | not timed | 21796.93 ± 0.3% | | 1.00 | 1.14 | 883.04 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21530.15 ± 1.3% | not timed | not timed | 19763.32 ± 1.1% | 24.60 ± 1.7% | not timed | not timed | 21426.67 ± 0.6% | | 1.00 | 1.09 | 875.31 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 286.37 ± 1.9% | not timed | not timed | 210.15 ± 0.2% | 60.78 ± 12.5% | not timed | not timed | 286.19 ± 3.5% | | 1.00 | 1.36 | 4.71 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5875.99 ± 0.2% | not timed | not timed | 6075.33 ± 0.1% | 34.40 ± 1.8% | not timed | not timed | 5884.49 ± 0.1% | | 1.00 | 0.97 | 170.79 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21163.21 ± 0.5% | not timed | not timed | 19278.79 ± 0.1% | 24.47 ± 3.4% | not timed | not timed | 21161.95 ± 0.6% | | 1.00 | 1.10 | 864.91 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21661.46 ± 1.1% | not timed | not timed | 19891.90 ± 0.5% | 24.13 ± 1.6% | not timed | not timed | 21696.97 ± 0.7% | | 1.00 | 1.09 | 897.82 |
| imported/sherlock/name-sherlock | 776 | 19615.13 ± 2.5% | not timed | not timed | 18527.86 ± 0.3% | 8859.66 ± 25.2% | not timed | not timed | 19678.20 ± 2.0% | | 1.00 | 1.06 | 2.21 |
| imported/sherlock/name-holmes | 2766 | 14374.01 ± 5.5% | not timed | not timed | 15395.97 ± 0.2% | 3125.47 ± 8.5% | not timed | not timed | 14679.98 ± 4.5% | | 0.98 | 0.93 | 4.60 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19704.15 ± 9.6% | not timed | not timed | 18522.57 ± 0.3% | 8091.24 ± 18.7% | not timed | not timed | 19703.51 ± 2.7% | | 1.00 | 1.06 | 2.44 |
| imported/sherlock/name-sherlock-casei | 816 | 15383.49 ± 0.3% | not timed | not timed | 4016.94 ± 0.0% | 32.48 ± 0.2% | not timed | not timed | 15417.79 ± 0.1% | | 1.00 | 3.83 | 473.66 |
| imported/sherlock/name-holmes-casei | 2802 | 9249.56 ± 4.8% | not timed | not timed | 3320.37 ± 0.1% | 37.38 ± 0.1% | not timed | not timed | 9243.66 ± 2.6% | | 1.00 | 2.79 | 247.43 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12216.32 ± 1.0% | not timed | not timed | 3951.27 ± 0.3% | 32.28 ± 0.5% | not timed | not timed | 12214.02 ± 1.0% | | 1.00 | 3.09 | 378.51 |
| imported/sherlock/name-whitespace | 1461 | 15263.99 ± 2.2% | not timed | not timed | 14519.81 ± 0.1% | 6489.80 ± 19.8% | not timed | not timed | 15246.03 ± 1.6% | | 1.00 | 1.05 | 2.35 |
| imported/sherlock/name-alt1 | 1142 | 11612.01 ± 0.2% | not timed | not timed | 16341.94 ± 1.4% | 4128.17 ± 19.3% | not timed | not timed | 11586.29 ± 3.2% | | 1.00 | 0.71 | 2.81 |
| imported/sherlock/name-alt2 | 3542 | 8878.96 ± 0.4% | not timed | not timed | 3789.15 ± 0.1% | 31.21 ± 0.1% | not timed | not timed | 8879.88 ± 0.5% | | 1.00 | 2.34 | 284.48 |
| imported/sherlock/name-alt3 | 4507 | 5465.60 ± 0.5% | not timed | not timed | 3606.54 ± 0.4% | 9.95 ± 4.2% | not timed | not timed | 5471.36 ± 0.3% | | 1.00 | 1.52 | 549.40 |
| imported/sherlock/name-alt3-casei | 4593 | 1521.21 ± 2.0% | not timed | not timed | 285.46 ± 0.3% | 6.43 ± 0.2% | not timed | not timed | 1520.14 ± 1.2% | | 1.00 | 5.33 | 236.47 |
| imported/sherlock/name-alt4 | 3686 | 6362.06 ± 0.1% | not timed | not timed | 3765.54 ± 0.1% | 31.36 ± 0.2% | not timed | not timed | 6374.57 ± 0.2% | | 1.00 | 1.69 | 202.87 |
| imported/sherlock/name-alt4-casei | 4254 | 2755.52 ± 1.8% | not timed | not timed | 2578.85 ± 0.1% | 19.81 ± 0.3% | not timed | not timed | 2762.87 ± 0.8% | | 1.00 | 1.07 | 139.13 |
| imported/sherlock/name-alt5 | 4028 | 6354.52 ± 0.2% | not timed | not timed | 3731.60 ± 0.1% | 21.81 ± 0.1% | not timed | not timed | 6363.02 ± 0.3% | | 1.00 | 1.70 | 291.35 |
| imported/sherlock/name-alt5-casei | 4104 | 3422.70 ± 1.6% | not timed | not timed | 2227.55 ± 0.2% | 14.29 ± 0.2% | not timed | not timed | 3423.62 ± 0.9% | | 1.00 | 1.54 | 239.51 |
| imported/sherlock/no-match-uncommon | 0 | 21676.10 ± 0.5% | not timed | not timed | 19658.73 ± 0.2% | 36178.11 ± 0.4% | not timed | not timed | 21669.40 ± 0.5% | | 1.00 | 1.10 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19647.33 ± 0.4% | not timed | not timed | 19641.93 ± 0.7% | 1280.96 ± 0.6% | not timed | not timed | 19639.95 ± 0.1% | | 1.00 | 1.00 | 15.34 |
| imported/sherlock/no-match-really-common | 0 | 15291.72 ± 0.4% | not timed | not timed | 18756.20 ± 0.7% | 1278.13 ± 0.8% | not timed | not timed | 15290.46 ± 0.5% | | 1.00 | 0.82 | 11.96 |
| imported/sherlock/the-lower | 21654 | 2190.05 ± 1.5% | not timed | not timed | 2294.91 ± 0.9% | 239.41 ± 16.1% | not timed | not timed | 2208.58 ± 1.5% | | 0.99 | 0.95 | 9.15 |
| imported/sherlock/the-upper | 2223 | 12038.67 ± 1.8% | not timed | not timed | 13010.87 ± 0.3% | 2769.09 ± 3.0% | not timed | not timed | 12207.95 ± 1.9% | | 0.99 | 0.93 | 4.35 |
| imported/sherlock/the-casei | 23961 | 1915.85 ± 0.9% | not timed | not timed | 1281.62 ± 0.0% | 34.70 ± 36.8% | not timed | not timed | 1917.87 ± 0.1% | | 1.00 | 1.49 | 55.22 |
| imported/sherlock/everything-greedy | 581881 | 278.10 ± 0.1% | not timed | not timed | 165.39 ± 0.3% | 28.09 ± 29.1% | not timed | not timed | 278.77 ± 0.8% | | 1.00 | 1.68 | 9.90 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.25 ± 0.1% | not timed | not timed | 211.95 ± 0.2% | 32.87 ± 0.1% | not timed | not timed | 492.95 ± 0.1% | | 1.00 | 2.32 | 14.98 |
| imported/sherlock/letters | 447175 | 60.31 ± 1.0% | not timed | not timed | 32.50 ± 0.2% | 6.14 ± 28.1% | not timed | not timed | 60.72 ± 4.6% | | 0.99 | 1.86 | 9.83 |
| imported/sherlock/letters-upper | 14180 | 447.70 ± 6.8% | not timed | not timed | 368.79 ± 0.0% | 29.47 ± 27.7% | not timed | not timed | 447.56 ± 0.4% | | 1.00 | 1.21 | 15.19 |
| imported/sherlock/letters-lower | 432995 | 61.67 ± 1.7% | not timed | not timed | 32.95 ± 0.3% | 5.67 ± 4.7% | not timed | not timed | 61.79 ± 0.5% | | 1.00 | 1.87 | 10.88 |
| imported/sherlock/words | 447639 | 112.54 ± 0.7% | not timed | not timed | 81.85 ± 0.3% | 13.71 ± 5.3% | not timed | not timed | 112.91 ± 0.6% | | 1.00 | 1.37 | 8.21 |
| imported/sherlock/before-holmes | 4073 | 10306.89 ± 0.3% | not timed | not timed | 8423.69 ± 0.7% | 23.56 ± 1.3% | not timed | not timed | 10285.69 ± 0.4% | | 1.00 | 1.22 | 437.44 |
| imported/sherlock/before-after-holmes | 2593 | 9707.53 ± 1.2% | not timed | not timed | 9500.14 ± 0.5% | 23.71 ± 0.8% | not timed | not timed | 9709.85 ± 1.0% | | 1.00 | 1.02 | 409.48 |
| imported/sherlock/holmes-cochar-watson | 150 | 5234.15 ± 0.2% | not timed | not timed | 3433.20 ± 0.4% | 30.76 ± 0.6% | not timed | not timed | 5232.86 ± 0.1% | | 1.00 | 1.52 | 170.17 |
| imported/sherlock/holmes-coword-watson | 14309 | 1187.82 ± 0.3% | not timed | not timed | 1123.06 ± 0.3% | 6.78 ± 0.3% | not timed | not timed | 1190.10 ± 0.3% | | 1.00 | 1.06 | 175.13 |
| imported/sherlock/quotes | 14437 | 1479.90 ± 0.3% | not timed | not timed | 1731.31 ± 0.8% | 35.17 ± 0.2% | not timed | not timed | 1473.83 ± 0.3% | | 1.00 | 0.85 | 42.08 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17280.41 ± 0.3% | not timed | not timed | 16128.79 ± 0.1% | 36.77 ± 0.5% | not timed | not timed | 17337.40 ± 0.3% | | 1.00 | 1.07 | 469.90 |
| imported/sherlock/word-ending-n | 35297 | 479.87 ± 1.1% | not timed | not timed | 407.44 ± 0.1% | 23.64 ± 17.9% | not timed | not timed | 480.23 ± 0.3% | | 1.00 | 1.18 | 20.30 |
| imported/sherlock/repeated-class-negation | 2130 | 12432.30 ± 0.6% | not timed | not timed | 10767.48 ± 0.6% | 11.58 ± 0.2% | not timed | not timed | 12394.90 ± 0.3% | | 1.00 | 1.15 | 1073.66 |
| imported/sherlock/ing-suffix | 20547 | 560.95 ± 0.3% | not timed | not timed | 516.38 ± 0.1% | 28.79 ± 0.2% | not timed | not timed | 561.23 ± 0.4% | | 1.00 | 1.09 | 19.48 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1589.97 ± 0.9% | not timed | not timed | 2080.55 ± 0.7% | 20.47 ± 16.5% | not timed | not timed | 1639.26 ± 0.3% | | 0.97 | 0.76 | 77.68 |
| opt/accelerate/whole-line | 239963 | 457.21 ± 0.3% | not timed | not timed | 371.88 ± 0.2% | 93.57 ± 16.8% | not timed | not timed | 456.90 ± 0.3% | | 1.00 | 1.23 | 4.89 |
| opt/accelerate/non-dna | 16745 | 420.43 ± 0.8% | not timed | not timed | 399.63 ± 0.2% | 29.51 ± 24.0% | not timed | not timed | 420.68 ± 0.3% | | 1.00 | 1.05 | 14.25 |
| opt/backtrack/words-english | 40536 | 133.59 ± 2.3% | not timed | not timed | 97.74 ± 0.1% | 19.81 ± 7.5% | not timed | not timed | 134.15 ± 0.2% | | 1.00 | 1.37 | 6.74 |
| opt/fixed-length/too-small-ascii | 0 | 1315.17 ± 0.4% | not timed | not timed | 691.66 ± 1.4% | 80.19 ± 0.5% | not timed | not timed | 1320.84 ± 0.6% | | 1.00 | 1.90 | 16.40 |
| opt/fixed-length/too-big-ascii | 0 | 10599.46 ± 0.4% | not timed | not timed | 5761.75 ± 0.2% | 123.21 ± 2.7% | not timed | not timed | 10644.81 ± 0.2% | | 1.00 | 1.84 | 86.03 |
| opt/fixed-length/go33484-1 | 0 | 2038655.24 ± 0.4% | not timed | not timed | 1107462.90 ± 0.1% | 61900.17 ± 0.3% | not timed | not timed | 2031808.59 ± 0.7% | | 1.00 | 1.84 | 32.93 |
| opt/fixed-length/go33484-2 | 0 | 2039270.37 ± 0.3% | not timed | not timed | 1117215.84 ± 0.1% | 32614.95 ± 1.1% | not timed | not timed | 2028403.56 ± 0.4% | | 1.01 | 1.83 | 62.53 |
| opt/fixed-length/go33484-3 | 0 | 204171.67 ± 1.1% | not timed | not timed | 112130.75 ± 0.1% | 763.08 ± 0.3% | not timed | not timed | 203087.17 ± 0.6% | | 1.01 | 1.82 | 267.56 |
| opt/literal-alt/one-pattern | 1 | 560.72 ± 1.8% | not timed | not timed | 540.12 ± 0.3% | 0.40 ± 0.1% | not timed | not timed | 560.42 ± 1.9% | | 1.00 | 1.04 | 1416.25 |
| opt/onepass/fn-predicate | 916 | 372.60 ± 1.2% | not timed | not timed | 341.76 ± 0.2% | 201.90 ± 13.7% | not timed | not timed | 380.78 ± 0.2% | | 0.98 | 1.09 | 1.85 |
| opt/onepass/first-three-words-english | 35128 | 180.78 ± 2.7% | not timed | not timed | 203.36 ± 0.2% | 81.46 ± 17.2% | not timed | not timed | 184.25 ± 2.5% | | 0.98 | 0.89 | 2.22 |
| opt/prefilter/literal-english | 1 | 19029.05 ± 0.3% | not timed | not timed | 19248.17 ± 0.2% | 17166.75 ± 0.7% | not timed | not timed | 19032.23 ± 0.4% | | 1.00 | 0.99 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13286.76 ± 1.9% | not timed | not timed | 4315.19 ± 0.1% | 32.67 ± 0.2% | not timed | not timed | 13270.06 ± 0.1% | | 1.00 | 3.08 | 406.72 |
| opt/prefilter/literal-russian | 1 | 21150.28 ± 0.5% | not timed | not timed | 19692.29 ± 0.4% | 3326.28 ± 0.1% | not timed | not timed | 21026.33 ± 0.7% | | 1.01 | 1.07 | 6.36 |
| opt/prefilter/literal-casei-russian | 1 | 8565.23 ± 0.5% | not timed | not timed | 3881.86 ± 0.2% | 30.86 ± 0.3% | not timed | not timed | 8554.54 ± 0.9% | | 1.00 | 2.21 | 277.54 |
| opt/prefilter/rust-functions | 948 | 6798.93 ± 0.4% | not timed | not timed | 8930.96 ± 0.2% | 1866.75 ± 0.6% | not timed | not timed | 6804.37 ± 0.4% | | 1.00 | 0.76 | 3.64 |
| opt/reverse-anchored/word-end | 1 | 29710137.45 ± 0.1% | not timed | not timed | 20222190.92 ± 0.2% | 50.20 ± 0.2% | not timed | not timed | 29647767.92 ± 0.1% | | 1.00 | 1.47 | 591802.61 |
| opt/reverse-inner/holmes | 2593 | 9670.43 ± 0.7% | not timed | not timed | 9491.62 ± 0.3% | 23.78 ± 2.0% | not timed | not timed | 9638.55 ± 0.7% | | 1.00 | 1.02 | 406.63 |
| opt/reverse-inner/email | 47 | 35550.86 ± 4.2% | not timed | not timed | 44352.58 ± 1.2% | 32.45 ± 0.2% | not timed | not timed | 35433.44 ± 2.6% | | 1.00 | 0.80 | 1095.51 |
| opt/reverse-inner/factored-prefix | 3542 | 594.77 ± 0.2% | not timed | not timed | 597.51 ± 0.1% | 12.50 ± 1.0% | not timed | not timed | 593.50 ± 0.3% | | 1.00 | 1.00 | 47.58 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20605.25 ± 0.2% | not timed | not timed | 613.04 ± 0.1% | 74.82 ± 0.1% | not timed | not timed | 20623.78 ± 0.0% | | 1.00 | 33.61 | 275.40 |
| opt/reverse-inner/no-quadratic-forward | 0 | 676.52 ± 4.7% | not timed | not timed | 287.11 ± 0.1% | 24.87 ± 0.1% | not timed | not timed | 673.23 ± 4.5% | | 1.00 | 2.36 | 27.20 |
| opt/reverse-suffix/holmes | 4073 | 10292.14 ± 0.4% | not timed | not timed | 8436.97 ± 0.2% | 23.99 ± 1.4% | not timed | not timed | 10299.23 ± 0.2% | | 1.00 | 1.22 | 428.99 |
| opt/reverse-suffix/no-quadratic | 0 | 20999.19 ± 0.1% | not timed | not timed | 616.96 ± 0.7% | 74.97 ± 0.1% | not timed | not timed | 20996.68 ± 0.1% | | 1.00 | 34.04 | 280.08 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 161.03 ± 9.7% | not timed | not timed | 133.66 ± 0.7% | 13.26 ± 17.3% | not timed | not timed | 161.13 ± 1.7% | | 1.00 | 1.20 | 12.15 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 161.85 ± 3.5% | not timed | not timed | 132.52 ± 0.3% | 13.34 ± 11.2% | not timed | not timed | 162.25 ± 3.1% | | 1.00 | 1.22 | 12.13 |
| reported/i1095-word-repetition/unicode-search | 512 | 200.96 ± 20.3% | not timed | not timed | 0.55 ± 0.3% | 113.65 ± 0.4% | not timed | not timed | 203.46 ± 22.6% | | 0.99 | 364.27 | 1.77 |
| reported/i1095-word-repetition/ascii-search | 256 | 311.87 ± 0.2% | not timed | not timed | 292.81 ± 0.3% | 103.48 ± 0.1% | not timed | not timed | 315.22 ± 0.3% | | 0.99 | 1.07 | 3.01 |
| reported/i13-subset-regex/original-ascii | 4094 | 10152.49 ± 1.0% | not timed | not timed | 4445.62 ± 0.5% | 11.47 ± 0.1% | not timed | not timed | 10175.94 ± 1.4% | | 1.00 | 2.28 | 885.36 |
| reported/i13-subset-regex/original-unicode | 4094 | 10039.08 ± 4.5% | not timed | not timed | 251.10 ± 3.3% | 11.48 ± 1.2% | not timed | not timed | 10086.04 ± 2.2% | | 1.00 | 39.98 | 874.86 |
| reported/i13-subset-regex/big-ascii | 1955 | 9607.75 ± 3.0% | not timed | not timed | 67.90 ± 3.6% | 9.79 ± 0.1% | not timed | not timed | 9586.96 ± 3.2% | | 1.00 | 141.50 | 981.59 |
| reported/i13-subset-regex/big-unicode | 1955 | 9487.82 ± 3.0% | not timed | not timed | 12.14 ± 54.9% | 9.80 ± 0.1% | not timed | not timed | 9610.92 ± 2.3% | | 0.99 | 781.26 | 968.09 |
| reported/i13-subset-regex/huge-ascii | 55 | 9096.67 ± 4.1% | not timed | not timed | 11.05 ± 0.1% | 8.75 ± 0.1% | not timed | not timed | 9047.31 ± 20.3% | | 1.01 | 823.36 | 1039.21 |
| reported/i13-subset-regex/huge-unicode | 55 | 9064.25 ± 3.5% | not timed | not timed | 10.99 ± 0.3% | 8.75 ± 0.1% | not timed | not timed | 9166.60 ± 3.6% | | 0.99 | 824.66 | 1035.39 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.97 ± 0.1% | not timed | not timed | 11.05 ± 0.1% | 8.75 ± 1.1% | not timed | not timed | 5.94 ± 0.1% | | 1.00 | 0.54 | 0.68 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.96 ± 0.1% | not timed | not timed | 10.94 ± 0.3% | 8.76 ± 0.1% | not timed | not timed | 5.94 ± 0.2% | | 1.00 | 0.54 | 0.68 |
| reported/i787-keywords/ascii | 5674 | 483.00 ± 0.3% | not timed | not timed | 104.11 ± 0.2% | 6.58 ± 0.2% | not timed | not timed | 483.13 ± 0.2% | | 1.00 | 4.64 | 73.41 |
| reported/i787-keywords/opt-ascii | 5674 | 482.58 ± 0.2% | not timed | not timed | 271.56 ± 0.3% | 10.21 ± 0.4% | not timed | not timed | 483.18 ± 0.2% | | 1.00 | 1.78 | 47.29 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.2% | not timed | not timed | 4.94 ± 0.5% | 0.05 ± 0.5% | not timed | not timed | 6.98 ± 0.2% | | 1.03 | 1.46 | 145.76 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.76 ± 0.1% | 0.01 ± 0.0% | not timed | not timed | 3.45 ± 0.3% | | 1.00 | 1.25 | 270.44 |
| slow/quadratic-haystack-1x | 100 | 22.60 ± 8.1% | not timed | not timed | 10.10 ± 0.1% | 1.01 ± 13.6% | not timed | not timed | 22.76 ± 2.8% | | 0.99 | 2.24 | 22.29 |
| slow/quadratic-haystack-2x | 200 | 19.95 ± 0.8% | not timed | not timed | 5.55 ± 0.1% | 0.54 ± 0.6% | not timed | not timed | 20.08 ± 7.5% | | 0.99 | 3.59 | 36.66 |
| unicode/codepoints/any-one | 1112064 | 288.06 ± 0.2% | not timed | not timed | 176.98 ± 0.2% | 18.44 ± 24.8% | not timed | not timed | 289.24 ± 0.2% | | 1.00 | 1.63 | 15.62 |
| unicode/codepoints/any-all | 4382592 | 289.23 ± 0.3% | not timed | not timed | 247.13 ± 0.2% | 117.27 ± 0.1% | not timed | not timed | 288.83 ± 0.1% | | 1.00 | 1.17 | 2.47 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.81 ± 0.9% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 604.10 ± 0.5% | not timed | not timed | 615.52 ± 0.5% | 134.06 ± 0.7% | not timed | not timed | 603.70 ± 0.2% | | 1.00 | 0.98 | 4.51 |
| unicode/overlapping-words/ascii | 6156 | 45.43 ± 0.0% | not timed | not timed | 39.44 ± 0.2% | 3.91 ± 1.5% | not timed | not timed | 45.44 ± 0.3% | | 1.00 | 1.15 | 11.62 |
| unicode/overlapping-words/english | 6156 | 26.62 ± 3.4% | not timed | not timed | 6.16 ± 0.2% | 2.35 ± 0.7% | not timed | not timed | 26.17 ± 3.8% | | 1.02 | 4.32 | 11.33 |
| unicode/overlapping-words/russian | 5710 | 12.96 ± 6.7% | not timed | not timed | 5.33 ± 0.2% | 6.23 ± 9.2% | not timed | not timed | 12.88 ± 0.3% | | 1.01 | 2.43 | 2.08 |
| unicode/word/boundary-any-english | 450561 | 126.27 ± 7.1% | not timed | not timed | 81.77 ± 0.2% | 11.62 ± 14.5% | not timed | not timed | 126.18 ± 1.1% | | 1.00 | 1.54 | 10.87 |
| unicode/word/boundary-long-english | 3466 | 609.09 ± 0.2% | not timed | not timed | 604.75 ± 0.1% | 32.68 ± 0.7% | not timed | not timed | 607.76 ± 0.2% | | 1.00 | 1.01 | 18.64 |
| unicode/word/around-holmes-english | 27 | 17700.37 ± 0.2% | not timed | not timed | 19014.19 ± 0.2% | 21.69 ± 0.3% | not timed | not timed | 17685.23 ± 0.8% | | 1.00 | 0.93 | 816.00 |
| wild/bibleref/long | 874 | 570.58 ± 0.1% | not timed | not timed | 585.10 ± 0.2% | 6.79 ± 0.2% | not timed | not timed | 569.17 ± 0.5% | | 1.00 | 0.98 | 84.05 |
| wild/bibleref/short | 30 | 29.46 ± 5.9% | not timed | not timed | 32.45 ± 0.4% | 14.04 ± 11.0% | not timed | not timed | 29.69 ± 2.1% | | 0.99 | 0.91 | 2.10 |
| wild/bibleref/line | 874 | 397.98 ± 0.2% | not timed | not timed | 222.01 ± 0.1% | 9.26 ± 0.3% | not timed | not timed | 397.39 ± 0.2% | | 1.00 | 1.79 | 42.98 |
| wild/caddy/caddy | 6 | 421.58 ± 8.5% | not timed | not timed | 248.03 ± 0.2% | 68.16 ± 13.1% | not timed | not timed | 422.57 ± 0.8% | | 1.00 | 1.70 | 6.19 |
| wild/dot-star-capture/rust-src-tools | 6 | 1046.01 ± 1.1% | not timed | not timed | 344.45 ± 0.2% | 13.56 ± 0.5% | not timed | not timed | 1050.78 ± 0.9% | | 1.00 | 3.04 | 77.12 |
| wild/ruff/noqa | 84 | 444.77 ± 0.4% | not timed | not timed | 476.91 ± 0.1% | 19.46 ± 2.3% | not timed | not timed | 444.26 ± 0.6% | | 1.00 | 0.93 | 22.85 |
| wild/ruff/unnecessary-coding-comment | 16 | 975.40 ± 0.4% | not timed | not timed | 706.38 ± 0.1% | 136.24 ± 4.0% | not timed | not timed | 970.17 ± 0.4% | | 1.01 | 1.38 | 7.16 |
| wild/ruff/string-quote-prefix | 2972 | 1404.75 ± 0.6% | not timed | not timed | 499.29 ± 0.0% | 314.30 ± 25.3% | not timed | not timed | 1409.98 ± 0.7% | | 1.00 | 2.81 | 4.47 |
| wild/ruff/space-around-operator | 1224378 | 226.85 ± 1.9% | not timed | not timed | 190.21 ± 0.1% | 18.48 ± 1.9% | not timed | not timed | 227.13 ± 1.9% | | 1.00 | 1.19 | 12.27 |
| wild/ruff/shebang | 282 | 1016.70 ± 0.5% | not timed | not timed | 329.58 ± 0.1% | 111.89 ± 12.4% | not timed | not timed | 993.31 ± 0.4% | | 1.02 | 3.08 | 9.09 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13482.16 ± 0.9% | not timed | not timed | 13738.09 ± 1.1% | 6867.78 ± 1.8% | not timed | not timed | 13526.52 ± 1.7% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12833.16 ± 0.9% | not timed | not timed | 13458.03 ± 0.5% | 6358.61 ± 0.6% | not timed | not timed | 12865.67 ± 0.6% | | 1.00 | 0.95 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12723.01 ± 0.6% | not timed | not timed | 13663.81 ± 0.3% | 6586.41 ± 0.6% | not timed | not timed | 12724.60 ± 0.6% | | 1.00 | 0.93 | 1.93 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9702.99 ± 0.8% | not timed | not timed | 13534.70 ± 0.7% | 6630.07 ± 1.0% | not timed | not timed | 9704.36 ± 0.7% | | 1.00 | 0.72 | 1.46 |
| wild/url/search | 234965 | 458.39 ± 0.7% | not timed | not timed | 64.98 ± 0.9% | 2.23 ± 0.5% | not timed | not timed | 456.48 ± 0.6% | | 1.00 | 7.05 | 205.95 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 64.6% | not timed | not timed | 0.01 ± 1.8% | 0.01 ± 16.8% | not timed | not timed | 0.03 ± 49.7% | | 1.00 | 3.06 | 4.09 |
| dictionary/compile/english-15 | 1 | 0.33 ± 20.2% | not timed | not timed | 0.07 ± 1.0% | 0.10 ± 10.7% | not timed | not timed | 0.35 ± 0.9% | | 0.97 | 4.99 | 3.30 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 3.5% | not timed | not timed | 0.02 ± 1.5% | 33.97 ± 11.1% | not timed | not timed | 0.23 ± 16.8% | | 1.00 | 12.48 | 0.0067 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.36 ± 5.3% | not timed | not timed | 11.56 ± 0.3% | 54.24 ± 18.8% | not timed | not timed | 47.63 ± 6.9% | | 0.99 | 4.10 | 0.87 |
| reported/i787-keywords/compile | 1 | 35.93 ± 15.5% | not timed | not timed | 2.14 ± 0.7% | 17.19 ± 25.1% | not timed | not timed | 36.01 ± 3.8% | | 1.00 | 16.80 | 2.09 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 413.08 ± 6.8% | not timed | not timed | 124.87 ± 0.6% | 564.00 ± 22.4% | not timed | not timed | 414.33 ± 5.7% | | 1.00 | 3.31 | 0.73 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 48.64 ± 1.9% | not timed | not timed | 4.07 ± 0.3% | 42.92 ± 5.9% | not timed | not timed | 49.24 ± 2.6% | | 0.99 | 11.95 | 1.13 |
| unicode/compile/one-letter | 53 | 6.59 ± 13.8% | not timed | not timed | 4.64 ± 0.3% | 62.68 ± 21.2% | not timed | not timed | 6.69 ± 32.6% | | 0.99 | 1.42 | 0.11 |
| unicode/compile/fifty-letters | 1 | 0.98 ± 11.3% | not timed | not timed | 0.10 ± 8.4% | 62.48 ± 15.6% | not timed | not timed | 1.06 ± 5.5% | | 0.92 | 9.97 | 0.0157 |
| unicode/compile/fifty-letters-ascii | 1 | 236.52 ± 13.7% | not timed | not timed | 53.74 ± 0.5% | 193.22 ± 14.3% | not timed | not timed | 242.07 ± 2.1% | | 0.98 | 4.40 | 1.22 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 364.87 ± 4.0% | not timed | not timed | 46.34 ± 0.4% | 646.83 ± 30.3% | not timed | not timed | 365.66 ± 0.9% | | 1.00 | 7.87 | 0.56 |
| unicode/compile/match-every-line-ascii | 4 | 647.41 ± 14.1% | not timed | not timed | 145.48 ± 0.3% | 605.35 ± 29.5% | not timed | not timed | 662.83 ± 8.7% | | 0.98 | 4.45 | 1.07 |
| unicode/compile/negated-class-matches-codepoint | 1 | 325.84 ± 7.0% | not timed | not timed | 50.01 ± 0.1% | 1234.75 ± 25.9% | not timed | not timed | 328.78 ± 2.2% | | 0.99 | 6.51 | 0.26 |
| wild/bibleref/compile | 3 | 5.76 ± 21.4% | not timed | not timed | 1.93 ± 0.7% | 31.68 ± 15.1% | not timed | not timed | 5.98 ± 23.8% | | 0.96 | 2.99 | 0.18 |
| wild/url/compile | 1 | 0.54 ± 15.6% | not timed | not timed | 0.14 ± 0.7% | 0.44 ± 28.1% | not timed | not timed | 0.55 ± 15.0% | | 0.98 | 3.75 | 1.22 |

