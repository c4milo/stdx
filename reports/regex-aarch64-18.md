# bench-regex

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51794278127 |
| Date | 2026-12-25 |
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
| literal: a word | 217 | 19354.86 ± 1.0% | 10667.52 ± 0.5% | 34.01 ± 0.2% | 18113.56 ± 1.9% | 9198.68 ± 8.0% | 17.59 ± 0.4% | 85.91 ± 0.3% | 19325.26 ± 1.2% | 1.81 | 1.00 | 1.07 | 2.10 |
| literal: a word that is not there | 0 | 21589.01 ± 2.9% | 9776.34 ± 0.7% | 34.07 ± 0.2% | 19981.05 ± 1.0% | 28953.69 ± 1.6% | 17.38 ± 0.4% | 81.99 ± 0.2% | 21782.19 ± 3.7% | 2.21 | 0.99 | 1.08 | 0.75 |
| literal: one of four words | 661 | 6436.21 ± 0.5% | 1774.09 ± 0.2% | 16.82 ± 0.3% | 3945.02 ± 0.4% | 21.88 ± 0.1% | 5.49 ± 0.1% | 6.78 ± 0.3% | 6452.57 ± 0.4% | 3.63 | 1.00 | 1.63 | 294.09 |
| literal: a word in any case | 217 | 14264.48 ± 0.9% | 1905.25 ± 0.3% | 24.31 ± 0.3% | 3972.91 ± 0.1% | 38.01 ± 1.3% | refused | differs | 14276.24 ± 1.2% | 7.49 | 1.00 | 3.59 | 375.32 |
| literal: an href attribute | 33 | 15653.79 ± 1.0% | 610.46 ± 0.1% | 31.22 ± 0.5% | 17072.96 ± 1.6% | 2265.57 ± 1.2% | 13.40 ± 0.2% | 75.43 ± 0.1% | 15653.71 ± 2.0% | 25.64 | 1.00 | 0.92 | 6.91 |
| literal: a word, second text | 123 | 19641.84 ± 2.5% | 4521.50 ± 0.1% | 33.37 ± 0.6% | 18275.42 ± 1.2% | 7536.03 ± 5.3% | 20.31 ± 0.4% | 69.52 ± 0.2% | 19732.40 ± 2.6% | 4.34 | 1.00 | 1.07 | 2.61 |
| class: two capitalized words | 1331 | 1153.63 ± 0.1% | 602.75 ± 0.3% | 31.29 ± 0.3% | 585.72 ± 0.3% | 40.64 ± 0.3% | 14.93 ± 0.2% | 68.63 ± 0.1% | 1151.63 ± 0.1% | 1.91 | 1.00 | 1.97 | 28.39 |
| class: a word that ends in ing | 3399 | 575.65 ± 0.4% | 575.08 ± 0.4% | 20.76 ± 0.1% | 548.13 ± 0.1% | 29.63 ± 2.6% | 8.24 ± 0.1% | 18.24 ± 0.3% | 575.58 ± 0.3% | 1.00 | 1.00 | 1.05 | 19.43 |
| class: a word in capitals | 2332 | 1531.07 ± 0.4% | 607.21 ± 0.4% | 33.38 ± 0.3% | 572.55 ± 0.1% | 43.46 ± 16.3% | 17.35 ± 0.4% | 83.06 ± 0.3% | 1530.23 ± 0.3% | 2.52 | 1.00 | 2.67 | 35.23 |
| class: a number | 8288 | 2582.22 ± 0.7% | 846.97 ± 0.2% | 32.97 ± 0.2% | 1723.92 ± 0.2% | 43.17 ± 17.4% | 0.56 ± 0.2% | 56.93 ± 0.1% | 2563.39 ± 0.5% | 3.05 | 1.01 | 1.50 | 59.81 |
| class: two capitalized words, second text | 5359 | 522.65 ± 0.2% | 527.92 ± 0.3% | 27.86 ± 0.1% | 484.60 ± 0.1% | 35.37 ± 10.9% | 17.34 ± 0.3% | 63.64 ± 0.4% | 521.47 ± 0.2% | 0.99 | 1.00 | 1.08 | 14.78 |
| other: a word between two words | 6104 | 786.27 ± 0.2% | 600.73 ± 0.2% | 28.15 ± 0.3% | 737.90 ± 0.4% | 106.79 ± 10.1% | 11.33 ± 0.3% | 69.46 ± 0.3% | 786.12 ± 0.3% | 1.31 | 1.00 | 1.07 | 7.36 |
| other: a number before a unit, second text | 1481 | 6144.87 ± 0.7% | 1131.55 ± 0.2% | 31.66 ± 0.2% | 5652.37 ± 0.5% | 40.74 ± 9.3% | 18.40 ± 0.2% | 66.93 ± 0.1% | 6131.90 ± 0.5% | 5.43 | 1.00 | 1.09 | 150.83 |
| other: a heading's start tag | 110 | 14144.23 ± 1.3% | 743.17 ± 0.1% | 32.82 ± 0.1% | 1708.32 ± 0.3% | 1584.83 ± 2.5% | 16.41 ± 0.3% | 88.30 ± 0.3% | 14151.22 ± 1.1% | 19.03 | 1.00 | 8.28 | 8.92 |
| other: a whole word | 217 | 16067.09 ± 0.6% | 601.05 ± 1.1% | 34.50 ± 0.3% | 14558.62 ± 0.9% | 49.35 ± 0.2% | 13.31 ± 0.2% | 55.81 ± 0.1% | 16085.82 ± 0.9% | 26.73 | 1.00 | 1.10 | 325.61 |
| other: a line's first word, second text | 3716 | 2601.17 ± 0.6% | 591.78 ± 0.1% | 36.52 ± 0.2% | 1710.20 ± 0.5% | 61.56 ± 8.0% | refused | refused | 2590.21 ± 1.1% | 4.40 | 1.00 | 1.52 | 42.26 |
| other: fourteen octets before an x | 87 | 21830.58 ± 3.0% | 259.77 ± 0.4% | 7.86 ± 0.1% | 4013.18 ± 1.3% | 10.64 ± 0.3% | differs | 17.72 ± 0.1% | 21850.94 ± 6.7% | 84.04 | 1.00 | 5.44 | 2052.10 |
| other: a Greek word | 21815 | 529.24 ± 0.5% | 424.24 ± 0.2% | 42.12 ± 0.1% | 289.66 ± 0.1% | 49.37 ± 11.8% | differs | refused | 529.91 ± 0.5% | 1.25 | 1.00 | 1.83 | 10.72 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.57 ± 0.3% | 29.60 ± 0.4% | 1.03 ± 0.6% | 19.52 ± 0.4% | 2.75 ± 1.1% | differs | 4.00 ± 0.1% | 29.60 ± 0.1% | 1.00 | 1.00 | 1.51 | 10.75 |
| a UUID | 32895 | 24.87 ± 0.1% | 24.69 ± 0.0% | 0.85 ± 0.1% | 15.31 ± 0.2% | 3.11 ± 0.2% | 0.75 ± 0.5% | 3.61 ± 0.4% | 24.72 ± 0.3% | 1.01 | 1.01 | 1.62 | 7.99 |
| an IPv4 address | 33176 | 39.14 ± 0.3% | 39.07 ± 0.2% | 2.36 ± 0.2% | 29.34 ± 0.2% | 6.65 ± 0.2% | differs | 4.16 ± 0.6% | 39.11 ± 0.1% | 1.00 | 1.00 | 1.33 | 5.88 |
| a date and time | 32954 | 34.08 ± 0.7% | 34.31 ± 0.1% | 1.67 ± 0.3% | 21.56 ± 0.1% | 7.03 ± 0.2% | 1.30 ± 0.3% | 7.13 ± 0.5% | 34.13 ± 0.2% | 0.99 | 1.00 | 1.58 | 4.85 |
| a field path | 32606 | 32.98 ± 0.3% | 32.99 ± 0.2% | 1.16 ± 0.1% | 23.33 ± 0.4% | 3.52 ± 0.8% | differs | 2.91 ± 0.1% | 33.03 ± 0.1% | 1.00 | 1.00 | 1.41 | 9.38 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.22 ± 0.7% | 11.30 ± 1.1% | 11.29 ± 1.3% | 12.07 ± 0.4% | 4.97 ± 0.8% | 0.98 ± 0.5% | none | 11.29 ± 1.0% | 0.99 | 0.99 | 0.93 | 2.26 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 272.26 ± 0.4% | 272.34 ± 0.2% | 324.72 ± 0.3% | 87.23 ± 0.2% | 220.16 ± 15.0% | 500.29 ± 0.4% | 3757.67 ± 2.2% | 272.67 ± 0.2% | 1.00 | 1.00 | 3.12 | 1.24 |
| a UUID | 62 | 189.39 ± 0.2% | 189.28 ± 0.2% | 214.28 ± 0.2% | 46.28 ± 1.1% | 99.09 ± 1.5% | 208.11 ± 2.4% | 4513.45 ± 0.8% | 189.48 ± 0.3% | 1.00 | 1.00 | 4.09 | 1.91 |
| an IPv4 address | 29 | 429.43 ± 0.9% | 429.87 ± 0.5% | 575.09 ± 0.5% | 78.40 ± 0.5% | 131.03 ± 0.6% | 319.45 ± 0.6% | 7683.92 ± 0.3% | 429.87 ± 0.2% | 1.00 | 1.00 | 5.48 | 3.28 |
| a date and time | 56 | 289.70 ± 0.3% | 290.30 ± 0.1% | 350.20 ± 0.3% | 72.28 ± 0.6% | 136.47 ± 1.3% | 341.56 ± 1.2% | 4984.37 ± 0.2% | 290.17 ± 0.3% | 1.00 | 1.00 | 4.01 | 2.12 |
| a field path | 39 | 297.07 ± 0.5% | 296.85 ± 0.5% | 359.73 ± 0.5% | 79.91 ± 1.1% | 206.10 ± 1.2% | 524.21 ± 6.0% | 4852.61 ± 0.1% | 296.28 ± 0.6% | 1.00 | 1.00 | 3.72 | 1.44 |
| literal: a word | 7 | 595.81 ± 0.8% | 642.48 ± 1.1% | 1041.85 ± 0.1% | 506.92 ± 0.1% | 626.58 ± 1.3% | 1011.93 ± 0.5% | 30982.39 ± 1.1% | 598.38 ± 0.2% | 0.93 | 1.00 | 1.18 | 0.95 |
| literal: a word that is not there | 8 | 568.10 ± 0.4% | 613.99 ± 0.5% | 970.69 ± 0.6% | 455.75 ± 0.1% | 596.78 ± 7.4% | 954.28 ± 0.5% | 29324.03 ± 0.2% | 567.87 ± 0.6% | 0.93 | 1.00 | 1.25 | 0.95 |
| literal: one of four words | 26 | 240.97 ± 0.6% | 363.01 ± 0.5% | 463.45 ± 0.9% | 50.76 ± 0.9% | 241.67 ± 1.6% | 395.18 ± 2.8% | 15713.63 ± 0.3% | 240.69 ± 0.4% | 0.66 | 1.00 | 4.75 | 1.00 |
| literal: a word in any case | 11 | 450.81 ± 0.2% | 483.73 ± 0.2% | 675.20 ± 0.1% | 16.03 ± 1.6% | 660.72 ± 2.1% | refused | 23639.20 ± 0.2% | 450.83 ± 0.1% | 0.93 | 1.00 | 28.13 | 0.68 |
| literal: an href attribute | 12 | 313.77 ± 0.4% | 323.96 ± 0.4% | 399.62 ± 0.4% | 45.62 ± 0.6% | 499.28 ± 1.8% | 823.49 ± 0.7% | 22063.68 ± 0.2% | 313.16 ± 0.2% | 0.97 | 1.00 | 6.88 | 0.63 |
| literal: a word, second text | 10 | 516.89 ± 0.4% | 564.74 ± 0.4% | 854.78 ± 0.5% | 412.66 ± 1.7% | 534.79 ± 1.8% | 848.61 ± 0.7% | 27416.58 ± 0.1% | 515.83 ± 0.5% | 0.92 | 1.00 | 1.25 | 0.97 |
| class: two capitalized words | 23 | 454.05 ± 1.2% | 478.46 ± 0.2% | 666.66 ± 0.3% | 102.34 ± 2.0% | 505.07 ± 0.9% | 810.58 ± 0.7% | 6376.22 ± 0.3% | 454.34 ± 0.4% | 0.95 | 1.00 | 4.44 | 0.90 |
| class: a word that ends in ing | 9 | 572.16 ± 0.1% | 632.87 ± 0.4% | 1016.10 ± 0.6% | 135.45 ± 0.7% | 764.10 ± 1.1% | 1195.09 ± 1.1% | 15947.35 ± 0.1% | 571.77 ± 0.1% | 0.90 | 1.00 | 4.22 | 0.75 |
| class: a word in capitals | 16 | 551.43 ± 0.5% | 584.35 ± 0.4% | 892.58 ± 0.1% | 138.57 ± 1.1% | 755.52 ± 0.7% | 1096.91 ± 1.0% | 8380.89 ± 0.2% | 551.63 ± 0.1% | 0.94 | 1.00 | 3.98 | 0.73 |
| class: a number | 6 | 702.72 ± 0.2% | 758.02 ± 0.2% | 1355.52 ± 0.1% | 42.28 ± 1.2% | 1408.21 ± 0.6% | 2081.58 ± 5.5% | 22891.20 ± 0.1% | 702.12 ± 0.3% | 0.93 | 1.00 | 16.62 | 0.50 |
| class: two capitalized words, second text | 23 | 454.40 ± 0.3% | 478.69 ± 0.6% | 666.76 ± 0.1% | 100.51 ± 1.7% | 506.90 ± 2.2% | 776.06 ± 0.4% | 6378.29 ± 0.1% | 453.59 ± 0.4% | 0.95 | 1.00 | 4.52 | 0.90 |
| other: a word between two words | 13 | 510.32 ± 0.4% | 529.10 ± 0.2% | 771.03 ± 0.5% | 132.52 ± 1.5% | 504.84 ± 1.1% | 841.71 ± 2.5% | 14796.34 ± 0.1% | 510.31 ± 0.3% | 0.96 | 1.00 | 3.85 | 1.01 |
| other: a number before a unit, second text | 15 | 460.93 ± 0.4% | 506.05 ± 0.3% | 723.27 ± 0.3% | 39.84 ± 0.5% | 635.28 ± 1.6% | 945.93 ± 0.7% | 15437.83 ± 0.2% | 460.38 ± 0.1% | 0.91 | 1.00 | 11.57 | 0.73 |
| other: a heading's start tag | 13 | 333.95 ± 0.3% | 340.21 ± 0.3% | 424.78 ± 0.5% | 43.68 ± 0.4% | 627.22 ± 0.4% | 915.23 ± 0.6% | 18460.74 ± 0.2% | 334.23 ± 0.3% | 0.98 | 1.00 | 7.65 | 0.53 |
| other: a whole word | 11 | 535.88 ± 0.2% | 572.73 ± 0.3% | 864.16 ± 0.4% | 119.28 ± 1.3% | 562.77 ± 1.0% | 874.26 ± 2.3% | 26904.27 ± 0.1% | 535.93 ± 0.2% | 0.94 | 1.00 | 4.49 | 0.95 |
| other: a line's first word, second text | 17 | 532.44 ± 0.8% | 569.11 ± 0.7% | 862.00 ± 1.3% | 127.95 ± 0.3% | 709.89 ± 1.0% | refused | refused | 534.20 ± 0.8% | 0.94 | 1.00 | 4.16 | 0.75 |
| other: fourteen octets before an x | 16 | 105.45 ± 0.3% | 151.57 ± 1.0% | 167.89 ± 0.7% | 15.00 ± 0.6% | 452.60 ± 7.0% | 450.33 ± 1.1% | 12942.84 ± 0.2% | 105.54 ± 0.6% | 0.70 | 1.00 | 7.03 | 0.23 |
| other: a Greek word | 8 | 524.72 ± 0.3% | 662.26 ± 0.4% | 1098.35 ± 0.2% | 59.13 ± 0.3% | 1388.20 ± 2.1% | 1891.95 ± 0.5% | refused | 524.07 ± 0.2% | 0.79 | 1.00 | 8.87 | 0.38 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17432.01 ± 0.4% | not timed | not timed | 16349.72 ± 2.1% | 1926.66 ± 21.5% | not timed | not timed | 17484.13 ± 1.0% | | 1.00 | 1.07 | 9.05 |
| 01-literal/sherlock-casei-en | 522 | 11831.38 ± 2.9% | not timed | not timed | 3583.38 ± 0.4% | 32.23 ± 1.2% | not timed | not timed | 11840.49 ± 1.6% | | 1.00 | 3.30 | 367.08 |
| 01-literal/sherlock-ru | 724 | 17930.38 ± 0.8% | not timed | not timed | 17348.79 ± 0.4% | 1413.32 ± 19.3% | not timed | not timed | 17962.61 ± 0.4% | | 1.00 | 1.03 | 12.69 |
| 01-literal/sherlock-casei-ru | 746 | 6158.47 ± 0.4% | not timed | not timed | 3331.35 ± 0.1% | 31.71 ± 3.7% | not timed | not timed | 6170.21 ± 0.2% | | 1.00 | 1.85 | 194.18 |
| 01-literal/sherlock-zh | 30 | 18299.95 ± 0.4% | not timed | not timed | 18760.47 ± 0.6% | 2674.27 ± 11.5% | not timed | not timed | 18293.65 ± 1.0% | | 1.00 | 0.98 | 6.84 |
| 02-literal-alternate/sherlock-en | 714 | 6130.79 ± 0.3% | not timed | not timed | 3938.72 ± 0.1% | 16.61 ± 0.6% | not timed | not timed | 6139.95 ± 0.3% | | 1.00 | 1.56 | 369.08 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1973.86 ± 1.4% | not timed | not timed | 697.42 ± 0.3% | 11.05 ± 0.3% | not timed | not timed | 1984.13 ± 0.6% | | 0.99 | 2.83 | 178.61 |
| 02-literal-alternate/sherlock-ru | 899 | 5567.20 ± 0.1% | not timed | not timed | 3252.49 ± 0.5% | 22.70 ± 0.1% | not timed | not timed | 5570.04 ± 0.2% | | 1.00 | 1.71 | 245.26 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2054.61 ± 0.5% | not timed | not timed | 1230.51 ± 0.4% | 9.14 ± 0.1% | not timed | not timed | 2055.60 ± 0.5% | | 1.00 | 1.67 | 224.87 |
| 02-literal-alternate/sherlock-zh | 207 | 7308.12 ± 0.3% | not timed | not timed | 4162.61 ± 0.2% | 31.49 ± 0.1% | not timed | not timed | 7317.31 ± 0.3% | | 1.00 | 1.76 | 232.10 |
| 03-date/ascii | 111817 | 132.66 ± 0.9% | not timed | not timed | 95.77 ± 0.1% | 0.20 ± 1.7% | not timed | not timed | 133.17 ± 1.3% | | 1.00 | 1.39 | 654.76 |
| 04-ruff-noqa/real | 84 | 444.50 ± 0.3% | not timed | not timed | 477.48 ± 0.1% | 19.55 ± 1.8% | not timed | not timed | 445.42 ± 0.1% | | 1.00 | 0.93 | 22.74 |
| 04-ruff-noqa/tweaked | 44 | 841.94 ± 0.1% | not timed | not timed | 469.97 ± 0.1% | 363.30 ± 0.6% | not timed | not timed | 840.63 ± 0.2% | | 1.00 | 1.79 | 2.32 |
| 05-lexer-veryl/single | 124800 | 5.89 ± 3.4% | not timed | not timed | 5.41 ± 0.2% | 0.20 ± 2.6% | not timed | not timed | 5.90 ± 0.5% | | 1.00 | 1.09 | 28.86 |
| 06-cloud-flare-redos/original | 107 | 444.46 ± 0.2% | not timed | not timed | 217.05 ± 0.4% | 24.94 ± 0.3% | not timed | not timed | 445.94 ± 0.1% | | 1.00 | 2.05 | 17.82 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.57 ± 0.1% | not timed | not timed | 229.46 ± 0.2% | 26.75 ± 0.2% | not timed | not timed | 445.39 ± 0.2% | | 1.00 | 1.94 | 16.66 |
| 06-cloud-flare-redos/simplified-long | 10000 | 628.01 ± 0.2% | not timed | not timed | 256.38 ± 0.1% | 28.91 ± 0.1% | not timed | not timed | 627.80 ± 0.2% | | 1.00 | 2.45 | 21.72 |
| 07-unicode-character-data/parse-line | 558784 | 236.95 ± 0.2% | not timed | not timed | 182.82 ± 0.1% | 42.64 ± 16.5% | not timed | not timed | 243.36 ± 7.6% | | 0.97 | 1.30 | 5.56 |
| 08-words/all-english | 56691 | 125.04 ± 0.8% | not timed | not timed | 82.64 ± 0.1% | 12.45 ± 13.7% | not timed | not timed | 125.09 ± 0.8% | | 1.00 | 1.51 | 10.04 |
| 08-words/long-english | 839 | 617.37 ± 0.4% | not timed | not timed | 594.35 ± 0.1% | 32.56 ± 9.7% | not timed | not timed | 616.80 ± 0.5% | | 1.00 | 1.04 | 18.96 |
| 09-aws-keys/full | 0 | 1000.52 ± 0.1% | not timed | not timed | 493.76 ± 0.1% | 64.48 ± 3.8% | not timed | not timed | 1002.17 ± 0.2% | | 1.00 | 2.03 | 15.52 |
| 09-aws-keys/quick | 0 | 963.15 ± 0.2% | not timed | not timed | 1001.40 ± 0.2% | 418.69 ± 1.7% | not timed | not timed | 963.26 ± 0.3% | | 1.00 | 0.96 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 580.37 ± 3.2% | not timed | not timed | 517.06 ± 0.7% | 19.51 ± 0.8% | not timed | not timed | 580.92 ± 1.9% | | 1.00 | 1.12 | 29.74 |
| 10-bounded-repeat/letters-ru | 3475 | 506.39 ± 1.1% | not timed | not timed | 478.82 ± 0.1% | 22.33 ± 16.9% | not timed | not timed | 506.82 ± 0.7% | | 1.00 | 1.06 | 22.68 |
| 10-bounded-repeat/context | 53 | 108.11 ± 2.2% | not timed | not timed | 65.74 ± 0.4% | 19.83 ± 0.1% | not timed | not timed | 108.07 ± 1.8% | | 1.00 | 1.64 | 5.45 |
| 10-bounded-repeat/capitals | 11 | 635.05 ± 8.1% | not timed | not timed | 615.38 ± 0.1% | 36.67 ± 0.1% | not timed | not timed | 636.72 ± 8.2% | | 1.00 | 1.03 | 17.32 |
| 11-unstructured-to-json/extract | 600 | 90.64 ± 0.2% | not timed | not timed | 78.36 ± 0.1% | 48.99 ± 0.6% | not timed | not timed | 90.66 ± 0.2% | | 1.00 | 1.16 | 1.85 |
| 12-dictionary/single | 1 | 559.22 ± 1.6% | not timed | not timed | 560.68 ± 0.1% | 0.40 ± 0.3% | not timed | not timed | 559.60 ± 1.2% | | 1.00 | 1.00 | 1383.78 |
| 14-quadratic/1x | 100 | 22.62 ± 1.8% | not timed | not timed | 10.08 ± 0.1% | 0.98 ± 3.3% | not timed | not timed | 22.49 ± 1.4% | | 1.01 | 2.24 | 23.14 |
| 14-quadratic/2x | 200 | 20.03 ± 0.7% | not timed | not timed | 5.56 ± 0.2% | 0.53 ± 2.1% | not timed | not timed | 20.07 ± 0.5% | | 1.00 | 3.60 | 37.94 |
| 14-quadratic/10x | 1000 | 12.45 ± 0.2% | not timed | not timed | 1.21 ± 0.2% | 0.12 ± 1.4% | not timed | not timed | 12.40 ± 0.8% | | 1.00 | 10.25 | 108.22 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.12 ± 1.8% | not timed | not timed | 0.34 ± 0.5% | 0.55 ± 3.0% | not timed | not timed | 1.11 ± 0.7% | | 1.01 | 3.27 | 2.05 |
| 04-ruff-noqa/compile-real | 1 | 120.48 ± 0.7% | not timed | not timed | 13.88 ± 0.4% | 138.06 ± 2.6% | not timed | not timed | 121.03 ± 0.3% | | 1.00 | 8.68 | 0.87 |
| 05-lexer-veryl/compile-single | 1 | 15.02 ± 0.6% | not timed | not timed | 2.52 ± 0.7% | 6.39 ± 2.9% | not timed | not timed | 14.90 ± 0.6% | | 1.01 | 5.97 | 2.35 |
| 07-unicode-character-data/compile | 1 | 125.31 ± 0.8% | not timed | not timed | 25.98 ± 0.4% | 36.48 ± 21.0% | not timed | not timed | 124.78 ± 1.1% | | 1.00 | 4.82 | 3.43 |
| 09-aws-keys/compile-full | 1 | 56.44 ± 1.5% | not timed | not timed | 8.26 ± 0.6% | 23.25 ± 1.0% | not timed | not timed | 56.58 ± 0.3% | | 1.00 | 6.83 | 2.43 |
| 09-aws-keys/compile-quick | 1 | 200.49 ± 1.4% | not timed | not timed | 47.50 ± 0.2% | 132.49 ± 2.3% | not timed | not timed | 200.21 ± 0.4% | | 1.00 | 4.22 | 1.51 |
| 10-bounded-repeat/compile-context | 1 | 68.47 ± 2.0% | not timed | not timed | 11.09 ± 0.1% | 16.01 ± 3.1% | not timed | not timed | 68.53 ± 1.4% | | 1.00 | 6.17 | 4.28 |
| 10-bounded-repeat/compile-capitals | 1 | 81.79 ± 1.8% | not timed | not timed | 8.03 ± 0.3% | 23.48 ± 2.7% | not timed | not timed | 81.44 ± 1.0% | | 1.00 | 10.19 | 3.48 |
| 11-unstructured-to-json/compile | 1 | 194.37 ± 0.8% | not timed | not timed | 41.14 ± 0.2% | 67.08 ± 3.0% | not timed | not timed | 194.63 ± 0.8% | | 1.00 | 4.72 | 2.90 |
| 12-dictionary/compile-single | 1 | 0.34 ± 3.3% | not timed | not timed | 0.07 ± 20.9% | 0.09 ± 24.5% | not timed | not timed | 0.34 ± 0.5% | | 0.99 | 5.08 | 3.63 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.84 ± 2.1% | not timed | not timed | 6.69 ± 0.1% | 0.53 ± 24.8% | not timed | not timed | 7.82 ± 0.9% | | 1.00 | 1.17 | 14.78 |
| dictionary/search/english-10 | 690 | 406.74 ± 6.4% | not timed | not timed | 165.16 ± 0.9% | 0.00 ± 0.4% | not timed | not timed | 427.89 ± 6.6% | | 0.95 | 2.46 | 144122.66 |
| dictionary/search/english-15 | 15 | 559.70 ± 1.2% | not timed | not timed | 560.70 ± 0.1% | 0.37 ± 0.3% | not timed | not timed | 561.51 ± 1.3% | | 1.00 | 1.00 | 1523.81 |
| folly/awyer-inn-busted | 1 | 21099.19 ± 0.1% | not timed | not timed | 143.49 ± 0.2% | 43.79 ± 0.1% | not timed | not timed | 21166.28 ± 0.1% | | 1.00 | 147.05 | 481.85 |
| folly/literal-never-match-rare | 0 | 21071.17 ± 0.7% | not timed | not timed | 19915.48 ± 0.4% | 40890.96 ± 1.3% | not timed | not timed | 21120.63 ± 0.4% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12713.68 ± 1.0% | not timed | not timed | 19859.59 ± 0.3% | 2189.88 ± 0.8% | not timed | not timed | 12699.36 ± 1.3% | | 1.00 | 0.64 | 5.81 |
| folly/literal-never-match-tricksy | 1 | 8968.90 ± 0.1% | not timed | not timed | 4412.32 ± 0.1% | 2977.03 ± 2.9% | not timed | not timed | 8979.36 ± 0.1% | | 1.00 | 2.03 | 3.01 |
| grep/every-line | 239963 | 1308.10 ± 0.5% | not timed | not timed | 960.15 ± 0.5% | 381.39 ± 17.8% | not timed | not timed | 1311.88 ± 0.4% | | 1.00 | 1.36 | 3.43 |
| grep/long-words-ascii | 5073 | 527.40 ± 0.1% | not timed | not timed | 470.85 ± 0.1% | 45.05 ± 9.9% | not timed | not timed | 525.65 ± 0.4% | | 1.00 | 1.12 | 11.71 |
| imported/leipzig/twain | 811 | 18975.16 ± 4.9% | not timed | not timed | 19520.68 ± 1.9% | 11876.92 ± 11.5% | not timed | not timed | 18931.62 ± 0.7% | | 1.00 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9653.97 ± 2.2% | not timed | not timed | 4247.56 ± 0.2% | 37.79 ± 0.4% | not timed | not timed | 9720.92 ± 1.9% | | 0.99 | 2.27 | 255.44 |
| imported/leipzig/shing | 1540 | 14322.55 ± 3.0% | not timed | not timed | 13499.48 ± 0.5% | 34.07 ± 0.1% | not timed | not timed | 14709.25 ± 3.4% | | 0.97 | 1.06 | 420.43 |
| imported/leipzig/huck-saw | 262 | 8279.28 ± 3.3% | not timed | not timed | 5596.52 ± 0.2% | 31.77 ± 0.1% | not timed | not timed | 8425.59 ± 3.4% | | 0.98 | 1.48 | 260.57 |
| imported/leipzig/word-ending-nn | 262 | 603.12 ± 0.3% | not timed | not timed | 616.44 ± 0.1% | 24.72 ± 0.3% | not timed | not timed | 603.90 ± 0.5% | | 1.00 | 0.98 | 24.39 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10221.03 ± 0.6% | not timed | not timed | 4503.11 ± 0.5% | 11.51 ± 0.1% | not timed | not timed | 10278.48 ± 1.7% | | 0.99 | 2.27 | 887.83 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7812.93 ± 0.8% | not timed | not timed | 5483.31 ± 0.2% | 16.89 ± 0.1% | not timed | not timed | 7904.74 ± 2.1% | | 0.99 | 1.42 | 462.61 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4172.94 ± 0.7% | not timed | not timed | 413.76 ± 1.3% | 11.09 ± 0.1% | not timed | not timed | 4176.04 ± 2.3% | | 1.00 | 10.09 | 376.19 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7279.31 ± 12.8% | not timed | not timed | 615.13 ± 0.3% | 11.16 ± 0.0% | not timed | not timed | 7321.76 ± 4.7% | | 0.99 | 11.83 | 652.32 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7102.27 ± 4.7% | not timed | not timed | 615.90 ± 0.0% | 9.39 ± 0.0% | not timed | not timed | 7212.87 ± 2.3% | | 0.98 | 11.53 | 756.43 |
| imported/leipzig/tom-river | 2 | 6485.86 ± 2.4% | not timed | not timed | 5141.04 ± 0.3% | 31.02 ± 0.1% | not timed | not timed | 6565.29 ± 2.2% | | 0.99 | 1.26 | 209.09 |
| imported/leipzig/ing | 78424 | 602.66 ± 0.4% | not timed | not timed | 570.90 ± 0.1% | 28.09 ± 3.4% | not timed | not timed | 602.50 ± 0.8% | | 1.00 | 1.06 | 21.46 |
| imported/leipzig/ing-whitespace | 55248 | 1918.52 ± 1.3% | not timed | not timed | 2065.95 ± 0.3% | 20.55 ± 3.0% | not timed | not timed | 1924.25 ± 0.4% | | 1.00 | 0.93 | 93.37 |
| imported/leipzig/awyer-inn | 209 | 6285.47 ± 1.5% | not timed | not timed | 4276.65 ± 0.2% | 22.71 ± 0.0% | not timed | not timed | 6348.09 ± 1.3% | | 0.99 | 1.47 | 276.78 |
| imported/leipzig/quotes-bounded | 8886 | 2387.66 ± 2.6% | not timed | not timed | 2981.72 ± 5.5% | 38.18 ± 0.2% | not timed | not timed | 2386.83 ± 1.3% | | 1.00 | 0.80 | 62.53 |
| imported/leipzig/non-ascii-alternate | 2 | 12794.31 ± 2.6% | not timed | not timed | 5660.94 ± 0.1% | 50.54 ± 0.1% | not timed | not timed | 12988.26 ± 2.0% | | 0.99 | 2.26 | 253.17 |
| imported/leipzig/math-symbols | 69 | 1984.79 ± 0.5% | not timed | not timed | 618.21 ± 0.1% | 36.48 ± 0.1% | not timed | not timed | 1983.90 ± 0.7% | | 1.00 | 3.21 | 54.41 |
| imported/leipzig/bounded-strings-ending-z | 0 | 572.93 ± 0.1% | not timed | not timed | 617.64 ± 0.1% | 22.47 ± 0.1% | not timed | not timed | 575.15 ± 0.4% | | 1.00 | 0.93 | 25.50 |
| imported/lh3lh3-reb/uri | 17549 | 915.21 ± 0.1% | not timed | not timed | 1074.17 ± 0.1% | 28.12 ± 2.6% | not timed | not timed | 917.02 ± 0.1% | | 1.00 | 0.85 | 32.55 |
| imported/lh3lh3-reb/email | 15057 | 1324.77 ± 0.1% | not timed | not timed | 1173.07 ± 0.3% | 30.83 ± 2.4% | not timed | not timed | 1328.02 ± 0.1% | | 1.00 | 1.13 | 42.97 |
| imported/lh3lh3-reb/date | 668 | 1104.74 ± 0.2% | not timed | not timed | 1044.45 ± 0.4% | 51.14 ± 3.8% | not timed | not timed | 1107.08 ± 0.3% | | 1.00 | 1.06 | 21.60 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 658.51 ± 0.1% | not timed | not timed | 423.65 ± 0.1% | 15.80 ± 1.2% | not timed | not timed | 657.78 ± 0.1% | | 1.00 | 1.55 | 41.68 |
| imported/mariomka/email | 92 | 23633.16 ± 1.0% | not timed | not timed | 29730.72 ± 1.0% | 32.76 ± 0.1% | not timed | not timed | 23668.35 ± 1.9% | | 1.00 | 0.79 | 721.47 |
| imported/mariomka/uri | 5301 | 5551.47 ± 1.0% | not timed | not timed | 6115.71 ± 0.3% | 32.72 ± 0.3% | not timed | not timed | 5612.20 ± 0.7% | | 0.99 | 0.91 | 169.64 |
| imported/mariomka/ip | 5 | 2569.43 ± 2.7% | not timed | not timed | 2947.41 ± 0.4% | 21.00 ± 0.2% | not timed | not timed | 2569.30 ± 3.7% | | 1.00 | 0.87 | 122.35 |
| imported/rsc/no-exponential | 0 | 605.90 ± 0.1% | not timed | not timed | 323.88 ± 0.2% | 23.76 ± 0.5% | not timed | not timed | 609.95 ± 0.0% | | 0.99 | 1.87 | 25.51 |
| imported/rsc/literal | 1 | 2368.64 ± 2.2% | not timed | not timed | 1603.79 ± 5.9% | 189.81 ± 20.5% | not timed | not timed | 2374.90 ± 5.2% | | 1.00 | 1.48 | 12.48 |
| imported/rsc/not-literal | 2 | 876.71 ± 0.2% | not timed | not timed | 723.03 ± 0.4% | 46.36 ± 3.7% | not timed | not timed | 877.95 ± 8.9% | | 1.00 | 1.21 | 18.91 |
| imported/rsc/match-class | 1 | 1719.20 ± 0.2% | not timed | not timed | 1645.05 ± 0.4% | 58.81 ± 14.1% | not timed | not timed | 1724.62 ± 3.3% | | 1.00 | 1.05 | 29.23 |
| imported/rsc/match-class-in-range | 1 | 1724.62 ± 0.1% | not timed | not timed | 2365.64 ± 1.7% | 59.95 ± 7.2% | not timed | not timed | 1719.21 ± 2.6% | | 1.00 | 0.73 | 28.77 |
| imported/rsc/match-class-unicode | 1 | 552.86 ± 0.2% | not timed | not timed | 510.86 ± 0.0% | 72.37 ± 0.2% | not timed | not timed | 552.26 ± 0.1% | | 1.00 | 1.08 | 7.64 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1441.92 ± 0.1% | not timed | not timed | 899.19 ± 0.1% | 228.73 ± 0.8% | not timed | not timed | 1445.44 ± 0.1% | | 1.00 | 1.60 | 6.30 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21563.67 ± 0.1% | not timed | not timed | 14312.96 ± 0.1% | 3438.31 ± 0.6% | not timed | not timed | 21650.92 ± 0.0% | | 1.00 | 1.51 | 6.27 |
| imported/rsc/anchored-literal-short-match | 4 | 717.73 ± 2.2% | not timed | not timed | 482.51 ± 0.4% | 84.68 ± 6.5% | not timed | not timed | 718.38 ± 5.4% | | 1.00 | 1.49 | 8.48 |
| imported/rsc/anchored-literal-long-match | 4 | 10767.04 ± 1.9% | not timed | not timed | 7332.34 ± 0.5% | 1235.58 ± 7.9% | not timed | not timed | 10780.70 ± 2.2% | | 1.00 | 1.47 | 8.71 |
| imported/rsc/one-pass-short | 17 | 429.10 ± 2.2% | not timed | not timed | 215.50 ± 0.1% | 30.82 ± 12.8% | not timed | not timed | 427.66 ± 6.0% | | 1.00 | 1.99 | 13.92 |
| imported/rsc/one-pass-short-not | 17 | 279.94 ± 2.0% | not timed | not timed | 223.46 ± 0.2% | 29.88 ± 12.9% | not timed | not timed | 278.35 ± 1.9% | | 1.01 | 1.25 | 9.37 |
| imported/rsc/one-pass-long-prefix | 26 | 382.30 ± 8.7% | not timed | not timed | 279.37 ± 0.3% | 97.25 ± 15.0% | not timed | not timed | 388.76 ± 2.2% | | 0.98 | 1.37 | 3.93 |
| imported/rsc/one-pass-long-prefix-not | 26 | 386.74 ± 6.9% | not timed | not timed | 275.84 ± 0.3% | 66.83 ± 16.0% | not timed | not timed | 384.23 ± 2.6% | | 1.01 | 1.40 | 5.79 |
| imported/rsc/long-needle1 | 31 | 21901.02 ± 0.1% | not timed | not timed | 20161.16 ± 0.0% | 3.75 ± 0.2% | not timed | not timed | 21898.68 ± 0.2% | | 1.00 | 1.09 | 5835.13 |
| imported/rsc/long-needle2 | 31 | 22075.67 ± 0.1% | not timed | not timed | 216.65 ± 0.1% | 3.76 ± 0.1% | not timed | not timed | 22075.51 ± 0.1% | | 1.00 | 101.90 | 5874.31 |
| imported/rsc/easy0-32 | 26 | 1408.45 ± 2.5% | not timed | not timed | 1591.57 ± 3.4% | 148.10 ± 15.5% | not timed | not timed | 1404.07 ± 2.4% | | 1.00 | 0.88 | 9.51 |
| imported/rsc/easy0-1k | 26 | 12837.16 ± 0.3% | not timed | not timed | 12371.02 ± 0.7% | 2315.17 ± 14.7% | not timed | not timed | 12809.81 ± 2.3% | | 1.00 | 1.04 | 5.54 |
| imported/rsc/easy0-32k | 26 | 22671.76 ± 1.6% | not timed | not timed | 20475.69 ± 0.0% | 18824.85 ± 26.4% | not timed | not timed | 22697.59 ± 0.1% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21584.16 ± 1.7% | not timed | not timed | 19690.04 ± 2.2% | 37302.93 ± 2.7% | not timed | not timed | 21574.93 ± 1.2% | | 1.00 | 1.10 | 0.58 |
| imported/rsc/easy1-32 | 19 | 803.20 ± 2.4% | not timed | not timed | 627.28 ± 0.1% | 129.36 ± 15.9% | not timed | not timed | 810.87 ± 2.6% | | 0.99 | 1.28 | 6.21 |
| imported/rsc/easy1-1k | 19 | 16463.13 ± 2.3% | not timed | not timed | 12778.21 ± 0.2% | 2494.91 ± 14.7% | not timed | not timed | 16620.33 ± 0.6% | | 0.99 | 1.29 | 6.60 |
| imported/rsc/easy1-32k | 19 | 517046.75 ± 0.1% | not timed | not timed | 403863.00 ± 0.1% | 20558.49 ± 0.2% | not timed | not timed | 521188.39 ± 0.5% | | 0.99 | 1.28 | 25.15 |
| imported/rsc/easy1-1mb | 19 | 16592721.60 ± 0.2% | not timed | not timed | 13206448.71 ± 0.1% | 38560.76 ± 1.8% | not timed | not timed | 16662003.13 ± 0.3% | | 1.00 | 1.26 | 430.30 |
| imported/rsc/medium-32 | 27 | 777.56 ± 1.7% | not timed | not timed | 634.60 ± 0.2% | 69.92 ± 11.2% | not timed | not timed | 760.98 ± 1.1% | | 1.02 | 1.23 | 11.12 |
| imported/rsc/medium-1k | 27 | 13852.15 ± 0.4% | not timed | not timed | 11244.11 ± 0.4% | 72.26 ± 0.2% | not timed | not timed | 13771.58 ± 0.2% | | 1.01 | 1.23 | 191.69 |
| imported/rsc/medium-32k | 27 | 431519.53 ± 0.4% | not timed | not timed | 351197.47 ± 0.1% | 48.81 ± 0.1% | not timed | not timed | 430227.11 ± 0.5% | | 1.00 | 1.23 | 8841.51 |
| imported/rsc/medium-1mb | 27 | 13804113.72 ± 1.1% | not timed | not timed | 11287266.10 ± 0.2% | 48.78 ± 0.1% | not timed | not timed | 13723325.22 ± 0.4% | | 1.01 | 1.22 | 282962.09 |
| imported/rsc/hard-32 | 58 | 420.40 ± 1.9% | not timed | not timed | 364.37 ± 0.1% | 49.58 ± 8.9% | not timed | not timed | 421.35 ± 0.2% | | 1.00 | 1.15 | 8.48 |
| imported/rsc/hard-1k | 27 | 13528.58 ± 0.6% | not timed | not timed | 11546.37 ± 0.1% | 40.81 ± 0.1% | not timed | not timed | 13638.30 ± 0.2% | | 0.99 | 1.17 | 331.53 |
| imported/rsc/hard-32k | 27 | 423222.30 ± 0.4% | not timed | not timed | 357650.59 ± 0.1% | 29.36 ± 0.1% | not timed | not timed | 425748.97 ± 0.1% | | 0.99 | 1.18 | 14415.85 |
| imported/rsc/hard-1mb | 51 | 8405137.79 ± 0.2% | not timed | not timed | 7268576.27 ± 0.2% | 29.35 ± 0.4% | not timed | not timed | 8293185.15 ± 0.3% | | 1.01 | 1.16 | 286339.17 |
| imported/rsc/reallyhard0-32 | 58 | 268.33 ± 1.5% | not timed | not timed | 220.01 ± 0.1% | 49.56 ± 9.7% | not timed | not timed | 268.00 ± 0.2% | | 1.00 | 1.22 | 5.41 |
| imported/rsc/reallyhard0-1k | 27 | 585.95 ± 0.2% | not timed | not timed | 586.04 ± 0.1% | 40.77 ± 11.3% | not timed | not timed | 581.72 ± 0.3% | | 1.01 | 1.00 | 14.37 |
| imported/rsc/reallyhard0-32k | 27 | 604.16 ± 0.4% | not timed | not timed | 616.84 ± 0.3% | 29.38 ± 0.2% | not timed | not timed | 600.40 ± 0.3% | | 1.01 | 0.98 | 20.57 |
| imported/rsc/reallyhard0-1mb | 51 | 575.49 ± 0.3% | not timed | not timed | 613.61 ± 0.0% | 29.32 ± 0.2% | not timed | not timed | 570.66 ± 0.6% | | 1.01 | 0.94 | 19.63 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.93 ± 2.0% | not timed | not timed | 195.98 ± 0.1% | 61.46 ± 13.4% | not timed | not timed | 291.61 ± 2.0% | | 1.00 | 1.49 | 4.75 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6883.47 ± 0.1% | not timed | not timed | 5908.08 ± 0.1% | 34.26 ± 1.6% | not timed | not timed | 6911.39 ± 0.1% | | 1.00 | 1.17 | 200.93 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21734.21 ± 0.0% | not timed | not timed | 19364.52 ± 0.1% | 25.08 ± 0.7% | not timed | not timed | 21752.38 ± 0.0% | | 1.00 | 1.12 | 866.59 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21491.84 ± 0.8% | not timed | not timed | 19832.59 ± 0.5% | 25.08 ± 0.1% | not timed | not timed | 21573.19 ± 0.9% | | 1.00 | 1.08 | 856.99 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.97 ± 1.8% | not timed | not timed | 212.35 ± 0.2% | 61.44 ± 13.7% | not timed | not timed | 285.67 ± 1.8% | | 1.00 | 1.34 | 4.64 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5869.86 ± 0.2% | not timed | not timed | 6184.73 ± 0.1% | 34.12 ± 6.0% | not timed | not timed | 5872.97 ± 0.2% | | 1.00 | 0.95 | 172.02 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21207.11 ± 0.1% | not timed | not timed | 19431.37 ± 0.1% | 25.17 ± 1.0% | not timed | not timed | 21158.92 ± 0.1% | | 1.00 | 1.09 | 842.54 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21487.62 ± 1.8% | not timed | not timed | 19693.77 ± 0.4% | 24.85 ± 2.6% | not timed | not timed | 21425.25 ± 1.4% | | 1.00 | 1.09 | 864.84 |
| imported/sherlock/name-sherlock | 776 | 19340.87 ± 3.5% | not timed | not timed | 18400.60 ± 0.3% | 10034.30 ± 26.1% | not timed | not timed | 19336.83 ± 2.9% | | 1.00 | 1.05 | 1.93 |
| imported/sherlock/name-holmes | 2766 | 14398.84 ± 1.4% | not timed | not timed | 15346.48 ± 0.9% | 3235.95 ± 15.2% | not timed | not timed | 14533.30 ± 1.8% | | 0.99 | 0.94 | 4.45 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19302.56 ± 2.1% | not timed | not timed | 18320.27 ± 0.4% | 8005.26 ± 48.1% | not timed | not timed | 19340.81 ± 2.4% | | 1.00 | 1.05 | 2.41 |
| imported/sherlock/name-sherlock-casei | 816 | 15213.91 ± 0.6% | not timed | not timed | 4005.80 ± 0.1% | 32.47 ± 0.3% | not timed | not timed | 15253.74 ± 0.7% | | 1.00 | 3.80 | 468.60 |
| imported/sherlock/name-holmes-casei | 2802 | 9166.73 ± 5.1% | not timed | not timed | 3308.97 ± 0.2% | 37.35 ± 0.3% | not timed | not timed | 9187.75 ± 1.9% | | 1.00 | 2.77 | 245.42 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12166.68 ± 0.7% | not timed | not timed | 3948.71 ± 0.2% | 32.48 ± 0.4% | not timed | not timed | 12187.69 ± 0.4% | | 1.00 | 3.08 | 374.55 |
| imported/sherlock/name-whitespace | 1461 | 15166.00 ± 1.7% | not timed | not timed | 14434.57 ± 0.7% | 6603.48 ± 20.7% | not timed | not timed | 15146.26 ± 1.8% | | 1.00 | 1.05 | 2.30 |
| imported/sherlock/name-alt1 | 1142 | 11579.71 ± 0.9% | not timed | not timed | 16204.35 ± 0.9% | 4135.95 ± 22.5% | not timed | not timed | 11595.69 ± 2.9% | | 1.00 | 0.71 | 2.80 |
| imported/sherlock/name-alt2 | 3542 | 8844.47 ± 0.2% | not timed | not timed | 3802.91 ± 0.1% | 31.28 ± 0.3% | not timed | not timed | 8864.45 ± 0.3% | | 1.00 | 2.33 | 282.73 |
| imported/sherlock/name-alt3 | 4507 | 5533.91 ± 0.7% | not timed | not timed | 3624.59 ± 0.2% | 9.96 ± 3.0% | not timed | not timed | 5550.55 ± 0.4% | | 1.00 | 1.53 | 555.34 |
| imported/sherlock/name-alt3-casei | 4593 | 1520.46 ± 2.5% | not timed | not timed | 285.25 ± 0.1% | 6.44 ± 0.1% | not timed | not timed | 1524.08 ± 1.6% | | 1.00 | 5.33 | 236.09 |
| imported/sherlock/name-alt4 | 3686 | 6381.32 ± 0.3% | not timed | not timed | 3783.33 ± 0.1% | 31.24 ± 0.3% | not timed | not timed | 6382.77 ± 0.1% | | 1.00 | 1.69 | 204.26 |
| imported/sherlock/name-alt4-casei | 4254 | 2789.60 ± 2.4% | not timed | not timed | 2586.27 ± 0.2% | 19.86 ± 0.2% | not timed | not timed | 2793.07 ± 1.4% | | 1.00 | 1.08 | 140.49 |
| imported/sherlock/name-alt5 | 4028 | 6339.39 ± 0.5% | not timed | not timed | 3737.70 ± 0.1% | 21.83 ± 0.2% | not timed | not timed | 6347.76 ± 0.3% | | 1.00 | 1.70 | 290.46 |
| imported/sherlock/name-alt5-casei | 4104 | 3495.03 ± 2.1% | not timed | not timed | 2212.00 ± 0.1% | 14.34 ± 0.1% | not timed | not timed | 3497.62 ± 0.9% | | 1.00 | 1.58 | 243.67 |
| imported/sherlock/no-match-uncommon | 0 | 21319.21 ± 0.9% | not timed | not timed | 19390.67 ± 1.3% | 34413.86 ± 0.3% | not timed | not timed | 21268.07 ± 0.6% | | 1.00 | 1.10 | 0.62 |
| imported/sherlock/no-match-common | 0 | 19176.47 ± 0.8% | not timed | not timed | 19276.01 ± 1.8% | 1292.95 ± 1.6% | not timed | not timed | 19146.68 ± 0.8% | | 1.00 | 0.99 | 14.83 |
| imported/sherlock/no-match-really-common | 0 | 15162.70 ± 0.9% | not timed | not timed | 18489.42 ± 1.2% | 1279.08 ± 1.5% | not timed | not timed | 15139.87 ± 1.8% | | 1.00 | 0.82 | 11.85 |
| imported/sherlock/the-lower | 21654 | 2198.84 ± 0.7% | not timed | not timed | 2317.95 ± 1.1% | 233.88 ± 15.6% | not timed | not timed | 2197.89 ± 2.6% | | 1.00 | 0.95 | 9.40 |
| imported/sherlock/the-upper | 2223 | 11863.25 ± 1.8% | not timed | not timed | 13404.30 ± 0.6% | 2714.69 ± 1.9% | not timed | not timed | 12058.84 ± 1.7% | | 0.98 | 0.89 | 4.37 |
| imported/sherlock/the-casei | 23961 | 1901.21 ± 1.1% | not timed | not timed | 1320.55 ± 0.5% | 34.62 ± 26.9% | not timed | not timed | 1900.90 ± 0.6% | | 1.00 | 1.44 | 54.92 |
| imported/sherlock/everything-greedy | 581881 | 280.10 ± 0.5% | not timed | not timed | 165.70 ± 0.3% | 28.91 ± 21.4% | not timed | not timed | 279.08 ± 0.8% | | 1.00 | 1.69 | 9.69 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.63 ± 0.2% | not timed | not timed | 212.04 ± 0.2% | 32.94 ± 0.2% | not timed | not timed | 490.59 ± 0.3% | | 1.00 | 2.32 | 14.92 |
| imported/sherlock/letters | 447175 | 58.50 ± 1.0% | not timed | not timed | 32.64 ± 0.1% | 6.50 ± 18.4% | not timed | not timed | 59.77 ± 0.5% | | 0.98 | 1.79 | 9.01 |
| imported/sherlock/letters-upper | 14180 | 442.65 ± 1.3% | not timed | not timed | 366.26 ± 0.2% | 29.58 ± 21.9% | not timed | not timed | 445.15 ± 0.1% | | 0.99 | 1.21 | 14.96 |
| imported/sherlock/letters-lower | 432995 | 61.15 ± 1.1% | not timed | not timed | 33.59 ± 0.1% | 5.93 ± 38.3% | not timed | not timed | 61.15 ± 0.7% | | 1.00 | 1.82 | 10.32 |
| imported/sherlock/words | 447639 | 113.14 ± 2.6% | not timed | not timed | 81.82 ± 0.3% | 14.00 ± 4.5% | not timed | not timed | 113.77 ± 0.9% | | 0.99 | 1.38 | 8.08 |
| imported/sherlock/before-holmes | 4073 | 10291.73 ± 0.4% | not timed | not timed | 8449.50 ± 0.4% | 24.02 ± 0.9% | not timed | not timed | 10274.98 ± 0.7% | | 1.00 | 1.22 | 428.42 |
| imported/sherlock/before-after-holmes | 2593 | 9659.34 ± 0.7% | not timed | not timed | 9514.91 ± 0.5% | 23.65 ± 1.8% | not timed | not timed | 9731.60 ± 0.6% | | 0.99 | 1.02 | 408.34 |
| imported/sherlock/holmes-cochar-watson | 150 | 5229.47 ± 0.2% | not timed | not timed | 3424.03 ± 0.2% | 30.99 ± 0.1% | not timed | not timed | 5212.59 ± 0.1% | | 1.00 | 1.53 | 168.74 |
| imported/sherlock/holmes-coword-watson | 14309 | 1262.91 ± 2.5% | not timed | not timed | 1119.91 ± 0.1% | 6.77 ± 0.2% | not timed | not timed | 1268.26 ± 3.5% | | 1.00 | 1.13 | 186.45 |
| imported/sherlock/quotes | 14437 | 1451.17 ± 0.2% | not timed | not timed | 1769.55 ± 0.8% | 35.08 ± 0.3% | not timed | not timed | 1455.57 ± 0.2% | | 1.00 | 0.82 | 41.36 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17005.51 ± 0.4% | not timed | not timed | 15851.46 ± 0.5% | 36.72 ± 0.3% | not timed | not timed | 16854.58 ± 1.1% | | 1.01 | 1.07 | 463.09 |
| imported/sherlock/word-ending-n | 35297 | 471.88 ± 5.2% | not timed | not timed | 409.57 ± 0.1% | 23.54 ± 17.5% | not timed | not timed | 473.93 ± 0.2% | | 1.00 | 1.15 | 20.05 |
| imported/sherlock/repeated-class-negation | 2130 | 12415.06 ± 0.7% | not timed | not timed | 10706.68 ± 0.7% | 11.58 ± 0.1% | not timed | not timed | 12444.18 ± 0.7% | | 1.00 | 1.16 | 1071.78 |
| imported/sherlock/ing-suffix | 20547 | 561.12 ± 0.4% | not timed | not timed | 517.84 ± 0.1% | 28.87 ± 0.3% | not timed | not timed | 560.20 ± 0.3% | | 1.00 | 1.08 | 19.43 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1659.36 ± 0.6% | not timed | not timed | 2095.02 ± 0.3% | 20.54 ± 0.3% | not timed | not timed | 1659.50 ± 0.5% | | 1.00 | 0.79 | 80.78 |
| opt/accelerate/whole-line | 239963 | 458.24 ± 0.1% | not timed | not timed | 373.77 ± 0.1% | 92.24 ± 16.0% | not timed | not timed | 457.07 ± 0.3% | | 1.00 | 1.23 | 4.97 |
| opt/accelerate/non-dna | 16745 | 428.47 ± 1.8% | not timed | not timed | 401.82 ± 0.0% | 29.49 ± 21.1% | not timed | not timed | 431.19 ± 0.3% | | 0.99 | 1.07 | 14.53 |
| opt/backtrack/words-english | 40536 | 134.31 ± 1.5% | not timed | not timed | 97.83 ± 0.1% | 19.65 ± 9.3% | not timed | not timed | 134.42 ± 6.9% | | 1.00 | 1.37 | 6.84 |
| opt/fixed-length/too-small-ascii | 0 | 1339.32 ± 0.5% | not timed | not timed | 696.98 ± 1.8% | 80.14 ± 0.9% | not timed | not timed | 1344.00 ± 1.4% | | 1.00 | 1.92 | 16.71 |
| opt/fixed-length/too-big-ascii | 0 | 10397.52 ± 0.5% | not timed | not timed | 5762.46 ± 0.2% | 126.37 ± 0.2% | not timed | not timed | 10470.14 ± 0.3% | | 0.99 | 1.80 | 82.28 |
| opt/fixed-length/go33484-1 | 0 | 2009519.35 ± 0.5% | not timed | not timed | 1104749.41 ± 0.2% | 61730.33 ± 0.1% | not timed | not timed | 2000144.13 ± 0.3% | | 1.00 | 1.82 | 32.55 |
| opt/fixed-length/go33484-2 | 0 | 2010766.69 ± 0.4% | not timed | not timed | 1102729.98 ± 0.4% | 32309.59 ± 0.6% | not timed | not timed | 1999997.94 ± 0.4% | | 1.01 | 1.82 | 62.23 |
| opt/fixed-length/go33484-3 | 0 | 200661.50 ± 0.8% | not timed | not timed | 110090.02 ± 0.1% | 761.95 ± 0.1% | not timed | not timed | 199992.78 ± 0.6% | | 1.00 | 1.82 | 263.35 |
| opt/literal-alt/one-pattern | 1 | 560.67 ± 1.7% | not timed | not timed | 542.62 ± 0.1% | 0.40 ± 0.2% | not timed | not timed | 561.10 ± 1.8% | | 1.00 | 1.03 | 1411.51 |
| opt/onepass/fn-predicate | 916 | 379.99 ± 1.0% | not timed | not timed | 340.72 ± 0.2% | 205.82 ± 15.0% | not timed | not timed | 385.27 ± 0.7% | | 0.99 | 1.12 | 1.85 |
| opt/onepass/first-three-words-english | 35128 | 182.98 ± 4.5% | not timed | not timed | 204.94 ± 0.1% | 75.93 ± 12.0% | not timed | not timed | 185.61 ± 1.5% | | 0.99 | 0.89 | 2.41 |
| opt/prefilter/literal-english | 1 | 19297.70 ± 0.3% | not timed | not timed | 19620.12 ± 0.2% | 17361.80 ± 0.4% | not timed | not timed | 19283.80 ± 0.4% | | 1.00 | 0.98 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13456.38 ± 0.4% | not timed | not timed | 4304.72 ± 0.1% | 32.55 ± 0.3% | not timed | not timed | 13465.60 ± 0.3% | | 1.00 | 3.13 | 413.45 |
| opt/prefilter/literal-russian | 1 | 21813.63 ± 0.2% | not timed | not timed | 20254.36 ± 0.2% | 3326.62 ± 0.3% | not timed | not timed | 21820.19 ± 0.1% | | 1.00 | 1.08 | 6.56 |
| opt/prefilter/literal-casei-russian | 1 | 8601.08 ± 0.1% | not timed | not timed | 3891.07 ± 0.1% | 31.72 ± 0.5% | not timed | not timed | 8614.37 ± 0.1% | | 1.00 | 2.21 | 271.13 |
| opt/prefilter/rust-functions | 948 | 6805.86 ± 0.2% | not timed | not timed | 8959.24 ± 0.9% | 1874.97 ± 0.6% | not timed | not timed | 6812.08 ± 0.4% | | 1.00 | 0.76 | 3.63 |
| opt/reverse-anchored/word-end | 1 | 29574228.72 ± 0.3% | not timed | not timed | 20774441.33 ± 0.5% | 50.23 ± 0.1% | not timed | not timed | 29155305.76 ± 0.1% | | 1.01 | 1.42 | 588776.41 |
| opt/reverse-inner/holmes | 2593 | 9624.34 ± 0.9% | not timed | not timed | 9508.71 ± 0.7% | 23.93 ± 1.7% | not timed | not timed | 9693.21 ± 0.7% | | 0.99 | 1.01 | 402.12 |
| opt/reverse-inner/email | 47 | 35780.60 ± 2.1% | not timed | not timed | 44665.25 ± 0.5% | 32.43 ± 0.0% | not timed | not timed | 36105.09 ± 2.2% | | 0.99 | 0.80 | 1103.29 |
| opt/reverse-inner/factored-prefix | 3542 | 594.84 ± 1.2% | not timed | not timed | 597.30 ± 0.6% | 12.50 ± 0.3% | not timed | not timed | 593.47 ± 0.3% | | 1.00 | 1.00 | 47.60 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20325.33 ± 0.1% | not timed | not timed | 614.64 ± 0.2% | 74.85 ± 0.1% | not timed | not timed | 20559.19 ± 0.2% | | 0.99 | 33.07 | 271.55 |
| opt/reverse-inner/no-quadratic-forward | 0 | 594.70 ± 6.4% | not timed | not timed | 288.25 ± 0.0% | 24.85 ± 0.0% | not timed | not timed | 668.75 ± 4.1% | | 0.89 | 2.06 | 23.93 |
| opt/reverse-suffix/holmes | 4073 | 10295.47 ± 0.6% | not timed | not timed | 8423.06 ± 0.4% | 24.07 ± 1.9% | not timed | not timed | 10293.66 ± 0.1% | | 1.00 | 1.22 | 427.80 |
| opt/reverse-suffix/no-quadratic | 0 | 20457.91 ± 0.1% | not timed | not timed | 618.99 ± 0.4% | 74.92 ± 0.1% | not timed | not timed | 20568.61 ± 0.2% | | 0.99 | 33.05 | 273.07 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.61 ± 11.8% | not timed | not timed | 132.61 ± 0.1% | 13.19 ± 14.7% | not timed | not timed | 159.05 ± 3.2% | | 1.01 | 1.21 | 12.18 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 158.04 ± 4.2% | not timed | not timed | 133.70 ± 0.4% | 13.22 ± 14.9% | not timed | not timed | 160.37 ± 0.1% | | 0.99 | 1.18 | 11.96 |
| reported/i1095-word-repetition/unicode-search | 512 | 204.42 ± 25.6% | not timed | not timed | 0.55 ± 0.3% | 113.00 ± 0.3% | not timed | not timed | 201.33 ± 21.9% | | 1.02 | 372.49 | 1.81 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.86 ± 0.1% | not timed | not timed | 294.89 ± 0.1% | 103.48 ± 7.4% | not timed | not timed | 321.80 ± 3.1% | | 1.00 | 1.09 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10177.16 ± 1.3% | not timed | not timed | 4448.05 ± 1.3% | 11.51 ± 0.1% | not timed | not timed | 10236.69 ± 2.1% | | 0.99 | 2.29 | 883.94 |
| reported/i13-subset-regex/original-unicode | 4094 | 10172.33 ± 0.7% | not timed | not timed | 250.49 ± 3.5% | 11.51 ± 0.1% | not timed | not timed | 10166.57 ± 5.2% | | 1.00 | 40.61 | 883.49 |
| reported/i13-subset-regex/big-ascii | 1955 | 9623.86 ± 3.0% | not timed | not timed | 67.78 ± 3.6% | 9.85 ± 0.1% | not timed | not timed | 9639.84 ± 2.3% | | 1.00 | 141.99 | 977.48 |
| reported/i13-subset-regex/big-unicode | 1955 | 9658.20 ± 2.1% | not timed | not timed | 12.27 ± 54.9% | 9.84 ± 0.1% | not timed | not timed | 9685.86 ± 2.8% | | 1.00 | 787.24 | 981.19 |
| reported/i13-subset-regex/huge-ascii | 55 | 9245.07 ± 3.7% | not timed | not timed | 10.76 ± 0.1% | 8.77 ± 0.1% | not timed | not timed | 9259.82 ± 2.6% | | 1.00 | 859.13 | 1054.71 |
| reported/i13-subset-regex/huge-unicode | 55 | 9190.72 ± 3.8% | not timed | not timed | 11.00 ± 0.4% | 8.76 ± 0.1% | not timed | not timed | 9258.25 ± 3.8% | | 0.99 | 835.66 | 1049.25 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.09 ± 0.0% | not timed | not timed | 11.08 ± 0.0% | 8.75 ± 1.0% | not timed | not timed | 6.05 ± 0.1% | | 1.01 | 0.55 | 0.70 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.08 ± 0.1% | not timed | not timed | 11.01 ± 0.2% | 8.76 ± 0.1% | not timed | not timed | 6.06 ± 0.0% | | 1.00 | 0.55 | 0.69 |
| reported/i787-keywords/ascii | 5674 | 481.10 ± 0.3% | not timed | not timed | 104.23 ± 0.2% | 6.49 ± 0.2% | not timed | not timed | 480.02 ± 0.3% | | 1.00 | 4.62 | 74.12 |
| reported/i787-keywords/opt-ascii | 5674 | 481.73 ± 0.2% | not timed | not timed | 274.73 ± 0.3% | 10.32 ± 0.6% | not timed | not timed | 480.96 ± 0.5% | | 1.00 | 1.75 | 46.69 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.2% | not timed | not timed | 4.98 ± 0.4% | 0.05 ± 0.5% | not timed | not timed | 7.11 ± 0.1% | | 1.01 | 1.44 | 145.93 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.77 ± 0.2% | 0.01 ± 0.2% | not timed | not timed | 3.41 ± 0.3% | | 1.01 | 1.24 | 270.90 |
| slow/quadratic-haystack-1x | 100 | 22.49 ± 5.8% | not timed | not timed | 10.11 ± 0.3% | 1.01 ± 12.8% | not timed | not timed | 22.60 ± 2.5% | | 1.00 | 2.22 | 22.21 |
| slow/quadratic-haystack-2x | 200 | 20.12 ± 1.3% | not timed | not timed | 5.56 ± 0.1% | 0.54 ± 0.9% | not timed | not timed | 20.08 ± 7.3% | | 1.00 | 3.62 | 36.94 |
| unicode/codepoints/any-one | 1112064 | 291.50 ± 0.2% | not timed | not timed | 175.98 ± 0.2% | 17.98 ± 22.1% | not timed | not timed | 291.86 ± 0.4% | | 1.00 | 1.66 | 16.21 |
| unicode/codepoints/any-all | 4382592 | 292.78 ± 0.1% | not timed | not timed | 246.67 ± 0.1% | 117.49 ± 0.1% | not timed | not timed | 292.46 ± 0.1% | | 1.00 | 1.19 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.71 ± 0.7% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.41 ± 0.4% | not timed | not timed | 616.26 ± 0.2% | 135.27 ± 0.3% | not timed | not timed | 603.49 ± 0.4% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.41 ± 0.3% | not timed | not timed | 39.22 ± 0.3% | 3.94 ± 1.3% | not timed | not timed | 45.46 ± 0.2% | | 1.00 | 1.16 | 11.54 |
| unicode/overlapping-words/english | 6156 | 26.48 ± 3.4% | not timed | not timed | 6.17 ± 0.3% | 2.35 ± 0.4% | not timed | not timed | 26.25 ± 3.6% | | 1.01 | 4.29 | 11.25 |
| unicode/overlapping-words/russian | 5710 | 13.01 ± 7.1% | not timed | not timed | 5.37 ± 0.2% | 6.32 ± 9.0% | not timed | not timed | 12.80 ± 0.2% | | 1.02 | 2.42 | 2.06 |
| unicode/word/boundary-any-english | 450561 | 126.05 ± 8.0% | not timed | not timed | 82.46 ± 0.3% | 11.58 ± 22.5% | not timed | not timed | 125.97 ± 0.7% | | 1.00 | 1.53 | 10.88 |
| unicode/word/boundary-long-english | 3466 | 607.86 ± 0.3% | not timed | not timed | 603.24 ± 0.1% | 32.47 ± 0.4% | not timed | not timed | 607.41 ± 0.7% | | 1.00 | 1.01 | 18.72 |
| unicode/word/around-holmes-english | 27 | 17913.93 ± 1.3% | not timed | not timed | 19255.08 ± 0.1% | 22.33 ± 0.6% | not timed | not timed | 17962.58 ± 0.5% | | 1.00 | 0.93 | 802.13 |
| wild/bibleref/long | 874 | 568.87 ± 0.3% | not timed | not timed | 584.37 ± 0.1% | 6.81 ± 0.2% | not timed | not timed | 567.34 ± 0.1% | | 1.00 | 0.97 | 83.50 |
| wild/bibleref/short | 30 | 29.46 ± 1.2% | not timed | not timed | 32.42 ± 0.2% | 14.00 ± 11.2% | not timed | not timed | 29.63 ± 1.9% | | 0.99 | 0.91 | 2.10 |
| wild/bibleref/line | 874 | 397.21 ± 1.9% | not timed | not timed | 224.79 ± 0.1% | 9.10 ± 8.0% | not timed | not timed | 395.70 ± 0.1% | | 1.00 | 1.77 | 43.64 |
| wild/caddy/caddy | 6 | 404.04 ± 4.2% | not timed | not timed | 249.97 ± 0.0% | 67.76 ± 12.8% | not timed | not timed | 417.93 ± 0.6% | | 0.97 | 1.62 | 5.96 |
| wild/dot-star-capture/rust-src-tools | 6 | 1058.71 ± 0.6% | not timed | not timed | 344.86 ± 0.1% | 13.51 ± 0.2% | not timed | not timed | 1058.63 ± 0.5% | | 1.00 | 3.07 | 78.39 |
| wild/ruff/noqa | 84 | 444.00 ± 0.1% | not timed | not timed | 477.07 ± 0.1% | 19.51 ± 2.2% | not timed | not timed | 443.95 ± 0.9% | | 1.00 | 0.93 | 22.75 |
| wild/ruff/unnecessary-coding-comment | 16 | 978.61 ± 0.4% | not timed | not timed | 702.76 ± 0.1% | 132.35 ± 10.7% | not timed | not timed | 979.59 ± 0.4% | | 1.00 | 1.39 | 7.39 |
| wild/ruff/string-quote-prefix | 2972 | 1414.99 ± 0.7% | not timed | not timed | 503.17 ± 0.1% | 314.54 ± 25.7% | not timed | not timed | 1412.79 ± 0.7% | | 1.00 | 2.81 | 4.50 |
| wild/ruff/space-around-operator | 1224378 | 226.21 ± 2.0% | not timed | not timed | 188.75 ± 0.1% | 18.40 ± 1.7% | not timed | not timed | 226.49 ± 2.0% | | 1.00 | 1.20 | 12.29 |
| wild/ruff/shebang | 282 | 1020.37 ± 0.4% | not timed | not timed | 326.99 ± 0.3% | 107.30 ± 11.2% | not timed | not timed | 1020.04 ± 0.4% | | 1.00 | 3.12 | 9.51 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13565.49 ± 1.5% | not timed | not timed | 13880.76 ± 0.5% | 6917.85 ± 1.8% | not timed | not timed | 13545.14 ± 2.0% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12914.27 ± 0.5% | not timed | not timed | 13569.83 ± 0.4% | 6409.49 ± 1.6% | not timed | not timed | 12900.77 ± 0.2% | | 1.00 | 0.95 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12696.73 ± 0.6% | not timed | not timed | 13684.55 ± 0.2% | 6620.80 ± 1.3% | not timed | not timed | 12686.20 ± 0.6% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9755.48 ± 0.5% | not timed | not timed | 13666.79 ± 0.2% | 6719.47 ± 0.8% | not timed | not timed | 9747.87 ± 0.2% | | 1.00 | 0.71 | 1.45 |
| wild/url/search | 234965 | 462.46 ± 0.4% | not timed | not timed | 65.72 ± 0.9% | 2.24 ± 0.6% | not timed | not timed | 462.63 ± 0.6% | | 1.00 | 7.04 | 206.22 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 38.6% | not timed | not timed | 0.01 ± 1.9% | 0.01 ± 16.5% | not timed | not timed | 0.03 ± 3.3% | | 1.01 | 3.08 | 3.89 |
| dictionary/compile/english-15 | 1 | 0.34 ± 22.2% | not timed | not timed | 0.07 ± 0.5% | 0.10 ± 12.8% | not timed | not timed | 0.34 ± 0.6% | | 0.98 | 4.85 | 3.26 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 1.0% | not timed | not timed | 0.02 ± 0.9% | 35.43 ± 9.3% | not timed | not timed | 0.23 ± 2.2% | | 1.00 | 12.30 | 0.0066 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.87 ± 5.9% | not timed | not timed | 11.52 ± 0.7% | 55.21 ± 22.2% | not timed | not timed | 47.96 ± 2.3% | | 1.00 | 4.16 | 0.87 |
| reported/i787-keywords/compile | 1 | 36.26 ± 2.9% | not timed | not timed | 2.14 ± 0.9% | 16.92 ± 22.0% | not timed | not timed | 36.07 ± 17.3% | | 1.01 | 16.97 | 2.14 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 431.50 ± 6.7% | not timed | not timed | 127.78 ± 0.2% | 565.61 ± 25.5% | not timed | not timed | 431.46 ± 6.2% | | 1.00 | 3.38 | 0.76 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 49.32 ± 2.2% | not timed | not timed | 4.13 ± 0.7% | 43.82 ± 8.7% | not timed | not timed | 49.82 ± 3.4% | | 0.99 | 11.94 | 1.13 |
| unicode/compile/one-letter | 53 | 6.61 ± 12.0% | not timed | not timed | 4.58 ± 0.3% | 65.32 ± 3.9% | not timed | not timed | 6.59 ± 14.0% | | 1.00 | 1.44 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.05 ± 3.8% | not timed | not timed | 0.10 ± 0.3% | 66.37 ± 13.4% | not timed | not timed | 1.06 ± 15.2% | | 1.00 | 10.53 | 0.0158 |
| unicode/compile/fifty-letters-ascii | 1 | 242.08 ± 3.9% | not timed | not timed | 52.58 ± 0.1% | 177.62 ± 16.1% | not timed | not timed | 247.86 ± 4.4% | | 0.98 | 4.60 | 1.36 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 371.08 ± 16.1% | not timed | not timed | 47.46 ± 0.5% | 713.40 ± 18.2% | not timed | not timed | 377.00 ± 18.0% | | 0.98 | 7.82 | 0.52 |
| unicode/compile/match-every-line-ascii | 4 | 679.99 ± 24.7% | not timed | not timed | 147.79 ± 0.1% | 671.86 ± 12.1% | not timed | not timed | 683.34 ± 23.2% | | 1.00 | 4.60 | 1.01 |
| unicode/compile/negated-class-matches-codepoint | 1 | 338.05 ± 14.8% | not timed | not timed | 50.85 ± 0.2% | 1251.34 ± 28.5% | not timed | not timed | 340.28 ± 1.1% | | 0.99 | 6.65 | 0.27 |
| wild/bibleref/compile | 3 | 5.77 ± 3.9% | not timed | not timed | 1.92 ± 1.2% | 32.02 ± 1.7% | not timed | not timed | 5.92 ± 3.8% | | 0.98 | 3.00 | 0.18 |
| wild/url/compile | 1 | 0.49 ± 13.8% | not timed | not timed | 0.14 ± 0.6% | 0.45 ± 16.0% | not timed | not timed | 0.55 ± 15.5% | | 0.89 | 3.41 | 1.09 |

