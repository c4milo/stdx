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
| literal: a word | 217 | 19072.98 ± 1.5% | 10620.61 ± 1.2% | 33.85 ± 0.2% | 17975.25 ± 0.7% | 9127.63 ± 8.8% | 17.69 ± 0.4% | 85.91 ± 0.1% | 18984.54 ± 0.8% | 1.80 | 1.00 | 1.06 | 2.09 |
| literal: a word that is not there | 0 | 21374.41 ± 2.5% | 9725.50 ± 1.1% | 33.92 ± 0.3% | 19492.47 ± 1.2% | 27959.53 ± 3.7% | 17.27 ± 0.4% | 81.93 ± 0.2% | 21287.81 ± 1.8% | 2.20 | 1.00 | 1.10 | 0.76 |
| literal: one of four words | 661 | 6383.95 ± 0.5% | 1768.89 ± 0.5% | 16.81 ± 0.3% | 3923.95 ± 0.7% | 21.85 ± 0.1% | 5.44 ± 0.1% | 6.76 ± 0.1% | 6406.16 ± 0.5% | 3.61 | 1.00 | 1.63 | 292.19 |
| literal: a word in any case | 217 | 14129.97 ± 0.6% | 1898.19 ± 0.3% | 24.27 ± 0.4% | 3952.55 ± 0.3% | 37.92 ± 0.6% | refused | differs | 14156.94 ± 0.5% | 7.44 | 1.00 | 3.57 | 372.64 |
| literal: an href attribute | 33 | 15603.56 ± 0.5% | 610.08 ± 0.3% | 31.08 ± 0.2% | 17004.82 ± 0.9% | 2247.89 ± 0.7% | 13.24 ± 8.3% | 75.16 ± 0.4% | 15566.19 ± 1.4% | 25.58 | 1.00 | 0.92 | 6.94 |
| literal: a word, second text | 123 | 19681.16 ± 0.6% | 4506.03 ± 0.2% | 33.27 ± 0.2% | 18331.91 ± 0.7% | 7506.53 ± 6.4% | 20.42 ± 0.5% | 69.06 ± 1.3% | 19649.16 ± 1.2% | 4.37 | 1.00 | 1.07 | 2.62 |
| class: two capitalized words | 1331 | 1148.07 ± 0.6% | 601.39 ± 0.5% | 31.21 ± 0.3% | 580.63 ± 0.1% | 40.53 ± 1.5% | 15.18 ± 0.4% | 68.27 ± 0.6% | 1147.84 ± 0.3% | 1.91 | 1.00 | 1.98 | 28.32 |
| class: a word that ends in ing | 3399 | 573.76 ± 0.2% | 571.92 ± 0.2% | 20.83 ± 0.1% | 544.55 ± 0.3% | 29.52 ± 13.0% | 8.33 ± 0.2% | 18.16 ± 0.3% | 574.44 ± 0.6% | 1.00 | 1.00 | 1.05 | 19.44 |
| class: a word in capitals | 2332 | 1527.25 ± 0.2% | 605.04 ± 0.3% | 33.29 ± 0.6% | 571.62 ± 0.1% | 43.40 ± 13.1% | 17.42 ± 0.3% | 82.72 ± 0.3% | 1531.55 ± 0.2% | 2.52 | 1.00 | 2.67 | 35.19 |
| class: a number | 8288 | 2584.52 ± 0.3% | 846.07 ± 0.1% | 32.77 ± 0.3% | 1728.07 ± 0.1% | 39.04 ± 15.4% | 0.54 ± 1.2% | 56.56 ± 0.6% | 2590.23 ± 0.4% | 3.05 | 1.00 | 1.50 | 66.20 |
| class: two capitalized words, second text | 5359 | 521.70 ± 0.3% | 527.33 ± 0.3% | 27.81 ± 0.2% | 485.91 ± 0.2% | 34.97 ± 14.8% | 17.73 ± 0.3% | 63.55 ± 0.7% | 520.79 ± 0.2% | 0.99 | 1.00 | 1.07 | 14.92 |
| other: a word between two words | 6104 | 785.55 ± 0.2% | 599.30 ± 0.3% | 27.99 ± 0.1% | 736.06 ± 0.2% | 104.34 ± 15.1% | 11.52 ± 0.2% | 69.32 ± 0.4% | 786.04 ± 0.5% | 1.31 | 1.00 | 1.07 | 7.53 |
| other: a number before a unit, second text | 1481 | 6124.03 ± 0.6% | 1129.90 ± 0.2% | 31.56 ± 0.2% | 5631.70 ± 0.1% | 40.72 ± 15.8% | 18.57 ± 0.2% | 66.82 ± 0.2% | 6128.11 ± 0.5% | 5.42 | 1.00 | 1.09 | 150.41 |
| other: a heading's start tag | 110 | 14099.09 ± 0.4% | 741.70 ± 0.2% | 32.70 ± 0.1% | 1705.60 ± 0.2% | 1582.03 ± 5.8% | 16.50 ± 0.5% | 88.22 ± 0.2% | 14100.34 ± 0.8% | 19.01 | 1.00 | 8.27 | 8.91 |
| other: a whole word | 217 | 16053.94 ± 0.5% | 597.88 ± 0.2% | 34.43 ± 0.3% | 14455.92 ± 0.7% | 49.28 ± 0.6% | 13.58 ± 0.1% | 55.86 ± 0.2% | 15994.13 ± 1.6% | 26.85 | 1.00 | 1.11 | 325.80 |
| other: a line's first word, second text | 3716 | 2587.98 ± 0.3% | 590.83 ± 0.2% | 36.43 ± 0.3% | 1721.81 ± 0.8% | 62.00 ± 5.8% | refused | refused | 2590.65 ± 0.7% | 4.38 | 1.00 | 1.50 | 41.74 |
| other: fourteen octets before an x | 87 | 22147.17 ± 0.8% | 243.19 ± 0.4% | 7.85 ± 0.1% | 3945.26 ± 0.6% | 10.61 ± 0.2% | differs | 17.63 ± 0.1% | 22116.91 ± 5.8% | 91.07 | 1.00 | 5.61 | 2087.56 |
| other: a Greek word | 21815 | 528.81 ± 0.7% | 425.40 ± 0.3% | 41.86 ± 0.1% | 289.41 ± 0.2% | 44.37 ± 10.5% | differs | refused | 529.03 ± 0.8% | 1.24 | 1.00 | 1.83 | 11.92 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.51 ± 0.5% | 29.53 ± 0.5% | 1.03 ± 0.1% | 19.44 ± 0.2% | 2.77 ± 0.4% | differs | 3.98 ± 0.4% | 29.48 ± 0.4% | 1.00 | 1.00 | 1.52 | 10.64 |
| a UUID | 32895 | 24.82 ± 0.2% | 24.63 ± 0.2% | 0.86 ± 0.3% | 15.04 ± 0.5% | 3.08 ± 0.5% | 0.76 ± 0.5% | 3.59 ± 0.3% | 24.62 ± 1.0% | 1.01 | 1.01 | 1.65 | 8.06 |
| an IPv4 address | 33176 | 39.02 ± 0.6% | 38.97 ± 0.5% | 2.35 ± 0.2% | 28.69 ± 0.6% | 6.63 ± 0.2% | differs | 4.13 ± 0.2% | 38.87 ± 2.7% | 1.00 | 1.00 | 1.36 | 5.89 |
| a date and time | 32954 | 34.08 ± 0.3% | 34.29 ± 0.2% | 1.66 ± 0.3% | 21.23 ± 0.4% | 7.01 ± 0.1% | 1.32 ± 0.2% | 7.07 ± 0.4% | 34.12 ± 0.2% | 0.99 | 1.00 | 1.61 | 4.86 |
| a field path | 32606 | 32.95 ± 0.2% | 32.96 ± 0.3% | 1.16 ± 0.3% | 23.00 ± 0.3% | 3.46 ± 0.2% | differs | 2.90 ± 0.3% | 32.94 ± 0.4% | 1.00 | 1.00 | 1.43 | 9.52 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.30 ± 0.6% | 11.40 ± 0.5% | 11.25 ± 0.3% | 12.09 ± 0.1% | 4.94 ± 1.0% | 0.98 ± 0.5% | none | 11.36 ± 0.4% | 0.99 | 0.99 | 0.93 | 2.29 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 271.50 ± 0.4% | 271.43 ± 0.2% | 324.62 ± 0.3% | 86.97 ± 0.4% | 219.13 ± 1.3% | 507.44 ± 1.0% | 3736.84 ± 2.2% | 271.63 ± 0.2% | 1.00 | 1.00 | 3.12 | 1.24 |
| a UUID | 62 | 189.44 ± 0.1% | 189.39 ± 0.2% | 214.37 ± 0.3% | 45.86 ± 0.5% | 97.49 ± 1.2% | 198.05 ± 1.0% | 4474.11 ± 1.1% | 189.54 ± 0.1% | 1.00 | 1.00 | 4.13 | 1.94 |
| an IPv4 address | 29 | 430.37 ± 0.4% | 429.89 ± 0.5% | 578.14 ± 0.6% | 77.46 ± 1.1% | 128.90 ± 1.8% | 310.44 ± 0.2% | 7648.40 ± 0.3% | 429.78 ± 1.0% | 1.00 | 1.00 | 5.56 | 3.34 |
| a date and time | 56 | 288.88 ± 0.0% | 289.00 ± 0.2% | 349.01 ± 0.3% | 72.44 ± 0.6% | 135.40 ± 10.3% | 336.97 ± 2.9% | 4940.42 ± 0.3% | 288.82 ± 0.4% | 1.00 | 1.00 | 3.99 | 2.13 |
| a field path | 39 | 294.28 ± 0.5% | 293.57 ± 0.6% | 356.71 ± 0.3% | 79.48 ± 0.2% | 202.60 ± 0.6% | 521.37 ± 1.3% | 4835.69 ± 0.8% | 294.43 ± 0.5% | 1.00 | 1.00 | 3.70 | 1.45 |
| literal: a word | 7 | 595.76 ± 0.3% | 639.16 ± 0.7% | 1041.71 ± 0.7% | 516.87 ± 0.4% | 622.35 ± 1.3% | 992.73 ± 0.4% | 30379.49 ± 0.1% | 596.27 ± 0.8% | 0.93 | 1.00 | 1.15 | 0.96 |
| literal: a word that is not there | 8 | 568.04 ± 0.4% | 610.32 ± 0.3% | 969.54 ± 0.6% | 464.46 ± 0.1% | 594.86 ± 1.7% | 933.57 ± 0.5% | 28979.15 ± 0.0% | 567.78 ± 0.3% | 0.93 | 1.00 | 1.22 | 0.95 |
| literal: one of four words | 26 | 241.51 ± 0.2% | 361.17 ± 0.3% | 462.49 ± 0.6% | 49.19 ± 0.3% | 238.39 ± 2.5% | 378.87 ± 1.5% | 15546.12 ± 0.1% | 241.02 ± 0.3% | 0.67 | 1.00 | 4.91 | 1.01 |
| literal: a word in any case | 11 | 452.08 ± 0.4% | 483.63 ± 0.2% | 678.42 ± 0.4% | 15.76 ± 0.1% | 640.21 ± 1.2% | refused | 23543.91 ± 0.3% | 451.93 ± 0.3% | 0.93 | 1.00 | 28.68 | 0.71 |
| literal: an href attribute | 12 | 313.33 ± 0.4% | 323.29 ± 0.7% | 400.59 ± 0.5% | 45.02 ± 1.1% | 490.15 ± 1.0% | 807.12 ± 0.4% | 21607.50 ± 0.2% | 313.53 ± 0.2% | 0.97 | 1.00 | 6.96 | 0.64 |
| literal: a word, second text | 10 | 515.92 ± 0.5% | 562.62 ± 0.2% | 854.79 ± 0.5% | 418.87 ± 0.7% | 530.59 ± 1.8% | 841.37 ± 0.5% | 26995.82 ± 0.1% | 516.17 ± 0.4% | 0.92 | 1.00 | 1.23 | 0.97 |
| class: two capitalized words | 23 | 453.45 ± 0.3% | 476.13 ± 0.5% | 661.99 ± 0.4% | 100.59 ± 0.1% | 500.81 ± 1.7% | 781.60 ± 0.3% | 6343.39 ± 0.2% | 453.22 ± 0.4% | 0.95 | 1.00 | 4.51 | 0.91 |
| class: a word that ends in ing | 9 | 571.68 ± 0.6% | 628.74 ± 0.4% | 1005.58 ± 0.7% | 132.25 ± 0.6% | 754.59 ± 1.5% | 1162.07 ± 0.6% | 15762.03 ± 0.1% | 571.75 ± 0.6% | 0.91 | 1.00 | 4.32 | 0.76 |
| class: a word in capitals | 16 | 546.94 ± 0.9% | 578.34 ± 0.4% | 869.95 ± 0.9% | 136.53 ± 1.7% | 748.95 ± 1.5% | 1065.56 ± 1.1% | 8330.56 ± 0.2% | 545.39 ± 0.4% | 0.95 | 1.00 | 4.01 | 0.73 |
| class: a number | 6 | 700.38 ± 1.0% | 752.52 ± 1.4% | 1332.30 ± 1.8% | 42.08 ± 0.6% | 1389.21 ± 1.2% | 2011.65 ± 0.5% | 22688.06 ± 0.0% | 698.77 ± 1.1% | 0.93 | 1.00 | 16.64 | 0.50 |
| class: two capitalized words, second text | 23 | 453.78 ± 0.9% | 477.27 ± 0.7% | 662.66 ± 0.7% | 101.51 ± 1.6% | 500.58 ± 1.4% | 775.33 ± 0.7% | 6345.25 ± 0.0% | 454.24 ± 0.3% | 0.95 | 1.00 | 4.47 | 0.91 |
| other: a word between two words | 13 | 509.77 ± 0.8% | 529.88 ± 0.4% | 773.96 ± 0.2% | 135.10 ± 0.5% | 497.76 ± 1.3% | 846.85 ± 0.5% | 14639.17 ± 0.1% | 509.23 ± 0.8% | 0.96 | 1.00 | 3.77 | 1.02 |
| other: a number before a unit, second text | 15 | 460.65 ± 0.4% | 504.40 ± 1.4% | 721.28 ± 0.8% | 39.43 ± 0.5% | 629.30 ± 1.0% | 942.90 ± 0.1% | 15214.91 ± 0.1% | 461.42 ± 0.6% | 0.91 | 1.00 | 11.68 | 0.73 |
| other: a heading's start tag | 13 | 332.14 ± 0.2% | 337.72 ± 0.2% | 422.27 ± 0.3% | 43.96 ± 0.5% | 622.69 ± 0.9% | 922.17 ± 0.3% | 18063.15 ± 0.0% | 332.09 ± 0.3% | 0.98 | 1.00 | 7.56 | 0.53 |
| other: a whole word | 11 | 534.21 ± 0.7% | 569.67 ± 0.4% | 859.78 ± 0.9% | 120.42 ± 1.1% | 558.56 ± 6.7% | 864.95 ± 0.8% | 26665.79 ± 0.1% | 534.11 ± 0.8% | 0.94 | 1.00 | 4.44 | 0.96 |
| other: a line's first word, second text | 17 | 530.19 ± 0.7% | 566.79 ± 0.5% | 856.33 ± 0.5% | 128.04 ± 0.3% | 704.55 ± 1.0% | refused | refused | 532.95 ± 1.0% | 0.94 | 0.99 | 4.14 | 0.75 |
| other: fourteen octets before an x | 16 | 104.93 ± 0.6% | 151.29 ± 1.0% | 166.79 ± 1.2% | 15.02 ± 0.6% | 448.03 ± 2.6% | 442.91 ± 0.3% | 12723.60 ± 0.2% | 105.08 ± 0.7% | 0.69 | 1.00 | 6.99 | 0.23 |
| other: a Greek word | 8 | 523.02 ± 0.2% | 661.32 ± 0.4% | 1089.99 ± 0.1% | 58.97 ± 0.9% | 1375.76 ± 1.1% | 1925.09 ± 0.5% | refused | 522.35 ± 0.3% | 0.79 | 1.00 | 8.87 | 0.38 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17252.81 ± 1.2% | not timed | not timed | 16246.50 ± 0.6% | 1951.90 ± 11.4% | not timed | not timed | 17229.15 ± 0.5% | | 1.00 | 1.06 | 8.84 |
| 01-literal/sherlock-casei-en | 522 | 11568.34 ± 3.5% | not timed | not timed | 3555.64 ± 0.2% | 32.40 ± 10.4% | not timed | not timed | 11632.36 ± 1.7% | | 0.99 | 3.25 | 357.07 |
| 01-literal/sherlock-ru | 724 | 17909.50 ± 1.2% | not timed | not timed | 17158.54 ± 0.7% | 1346.12 ± 15.3% | not timed | not timed | 17956.41 ± 0.6% | | 1.00 | 1.04 | 13.30 |
| 01-literal/sherlock-casei-ru | 746 | 6138.36 ± 0.6% | not timed | not timed | 3322.44 ± 0.2% | 31.73 ± 0.4% | not timed | not timed | 6157.98 ± 0.2% | | 1.00 | 1.85 | 193.46 |
| 01-literal/sherlock-zh | 30 | 18281.69 ± 1.0% | not timed | not timed | 18551.96 ± 0.6% | 2538.06 ± 12.3% | not timed | not timed | 18203.51 ± 0.7% | | 1.00 | 0.99 | 7.20 |
| 02-literal-alternate/sherlock-en | 714 | 6108.25 ± 0.4% | not timed | not timed | 3912.42 ± 0.3% | 16.58 ± 0.1% | not timed | not timed | 6108.94 ± 0.4% | | 1.00 | 1.56 | 368.39 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1964.18 ± 1.3% | not timed | not timed | 696.27 ± 0.2% | 11.00 ± 0.1% | not timed | not timed | 1966.08 ± 0.9% | | 1.00 | 2.82 | 178.55 |
| 02-literal-alternate/sherlock-ru | 899 | 5551.01 ± 0.1% | not timed | not timed | 3246.40 ± 0.2% | 22.60 ± 0.1% | not timed | not timed | 5557.84 ± 0.1% | | 1.00 | 1.71 | 245.67 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2047.94 ± 0.4% | not timed | not timed | 1229.86 ± 0.1% | 9.12 ± 0.2% | not timed | not timed | 2048.34 ± 0.6% | | 1.00 | 1.67 | 224.46 |
| 02-literal-alternate/sherlock-zh | 207 | 7306.40 ± 1.0% | not timed | not timed | 4151.04 ± 0.1% | 31.49 ± 0.1% | not timed | not timed | 7328.24 ± 0.3% | | 1.00 | 1.76 | 232.02 |
| 03-date/ascii | 111817 | 131.67 ± 0.8% | not timed | not timed | 95.69 ± 0.1% | 0.20 ± 1.7% | not timed | not timed | 132.49 ± 0.8% | | 0.99 | 1.38 | 653.04 |
| 04-ruff-noqa/real | 84 | 443.87 ± 0.2% | not timed | not timed | 479.90 ± 0.1% | 19.43 ± 1.8% | not timed | not timed | 444.59 ± 0.2% | | 1.00 | 0.92 | 22.85 |
| 04-ruff-noqa/tweaked | 44 | 840.74 ± 0.2% | not timed | not timed | 459.20 ± 0.1% | 363.91 ± 0.7% | not timed | not timed | 840.67 ± 0.1% | | 1.00 | 1.83 | 2.31 |
| 05-lexer-veryl/single | 124800 | 5.87 ± 1.5% | not timed | not timed | 5.40 ± 0.3% | 0.20 ± 3.0% | not timed | not timed | 5.89 ± 0.7% | | 1.00 | 1.09 | 29.13 |
| 06-cloud-flare-redos/original | 107 | 444.10 ± 0.2% | not timed | not timed | 216.88 ± 0.2% | 24.85 ± 0.2% | not timed | not timed | 444.07 ± 0.2% | | 1.00 | 2.05 | 17.87 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.64 ± 0.1% | not timed | not timed | 228.88 ± 0.1% | 26.68 ± 0.3% | not timed | not timed | 444.57 ± 0.1% | | 1.00 | 1.95 | 16.70 |
| 06-cloud-flare-redos/simplified-long | 10000 | 626.76 ± 0.5% | not timed | not timed | 256.77 ± 0.1% | 28.91 ± 0.3% | not timed | not timed | 627.26 ± 0.1% | | 1.00 | 2.44 | 21.68 |
| 07-unicode-character-data/parse-line | 558784 | 234.78 ± 0.8% | not timed | not timed | 182.71 ± 0.3% | 42.55 ± 4.5% | not timed | not timed | 236.82 ± 0.6% | | 0.99 | 1.28 | 5.52 |
| 08-words/all-english | 56691 | 125.07 ± 0.8% | not timed | not timed | 82.92 ± 0.2% | 11.61 ± 11.8% | not timed | not timed | 124.65 ± 0.7% | | 1.00 | 1.51 | 10.78 |
| 08-words/long-english | 839 | 615.93 ± 1.0% | not timed | not timed | 593.14 ± 0.1% | 32.56 ± 0.2% | not timed | not timed | 615.94 ± 0.8% | | 1.00 | 1.04 | 18.92 |
| 09-aws-keys/full | 0 | 998.16 ± 0.1% | not timed | not timed | 492.02 ± 0.1% | 64.51 ± 0.2% | not timed | not timed | 999.64 ± 0.4% | | 1.00 | 2.03 | 15.47 |
| 09-aws-keys/quick | 0 | 960.67 ± 0.3% | not timed | not timed | 988.07 ± 0.2% | 418.11 ± 0.9% | not timed | not timed | 962.09 ± 0.2% | | 1.00 | 0.97 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 580.27 ± 2.6% | not timed | not timed | 516.68 ± 0.3% | 19.41 ± 0.2% | not timed | not timed | 575.82 ± 2.1% | | 1.01 | 1.12 | 29.90 |
| 10-bounded-repeat/letters-ru | 3475 | 505.88 ± 1.5% | not timed | not timed | 476.70 ± 0.1% | 21.87 ± 8.4% | not timed | not timed | 508.68 ± 1.3% | | 0.99 | 1.06 | 23.13 |
| 10-bounded-repeat/context | 53 | 106.52 ± 1.9% | not timed | not timed | 65.35 ± 0.5% | 19.80 ± 0.3% | not timed | not timed | 107.18 ± 2.1% | | 0.99 | 1.63 | 5.38 |
| 10-bounded-repeat/capitals | 11 | 634.12 ± 8.2% | not timed | not timed | 614.50 ± 0.3% | 36.55 ± 0.2% | not timed | not timed | 632.99 ± 7.7% | | 1.00 | 1.03 | 17.35 |
| 11-unstructured-to-json/extract | 600 | 90.51 ± 0.1% | not timed | not timed | 78.64 ± 0.4% | 48.84 ± 0.2% | not timed | not timed | 90.57 ± 0.2% | | 1.00 | 1.15 | 1.85 |
| 12-dictionary/single | 1 | 559.12 ± 1.6% | not timed | not timed | 559.84 ± 0.2% | 0.40 ± 0.1% | not timed | not timed | 560.16 ± 1.6% | | 1.00 | 1.00 | 1400.75 |
| 14-quadratic/1x | 100 | 22.63 ± 2.4% | not timed | not timed | 9.98 ± 0.1% | 0.97 ± 3.9% | not timed | not timed | 22.59 ± 2.2% | | 1.00 | 2.27 | 23.25 |
| 14-quadratic/2x | 200 | 20.06 ± 1.1% | not timed | not timed | 5.54 ± 0.1% | 0.53 ± 0.8% | not timed | not timed | 20.13 ± 1.1% | | 1.00 | 3.62 | 37.72 |
| 14-quadratic/10x | 1000 | 12.43 ± 0.5% | not timed | not timed | 1.21 ± 0.2% | 0.12 ± 1.7% | not timed | not timed | 12.35 ± 0.7% | | 1.01 | 10.26 | 107.89 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.13 ± 2.6% | not timed | not timed | 0.34 ± 1.0% | 0.55 ± 3.7% | not timed | not timed | 1.13 ± 0.5% | | 1.00 | 3.30 | 2.05 |
| 04-ruff-noqa/compile-real | 1 | 118.73 ± 1.7% | not timed | not timed | 13.83 ± 0.6% | 139.19 ± 3.9% | not timed | not timed | 119.14 ± 0.5% | | 1.00 | 8.58 | 0.85 |
| 05-lexer-veryl/compile-single | 1 | 14.98 ± 1.6% | not timed | not timed | 2.52 ± 0.9% | 6.38 ± 2.5% | not timed | not timed | 14.93 ± 0.7% | | 1.00 | 5.93 | 2.35 |
| 07-unicode-character-data/compile | 1 | 123.52 ± 1.4% | not timed | not timed | 26.05 ± 0.4% | 35.89 ± 2.5% | not timed | not timed | 123.37 ± 1.6% | | 1.00 | 4.74 | 3.44 |
| 09-aws-keys/compile-full | 1 | 56.18 ± 0.4% | not timed | not timed | 8.21 ± 0.5% | 23.22 ± 1.4% | not timed | not timed | 56.35 ± 0.7% | | 1.00 | 6.84 | 2.42 |
| 09-aws-keys/compile-quick | 1 | 200.46 ± 0.3% | not timed | not timed | 47.82 ± 0.2% | 133.60 ± 2.5% | not timed | not timed | 200.60 ± 1.6% | | 1.00 | 4.19 | 1.50 |
| 10-bounded-repeat/compile-context | 1 | 69.40 ± 0.9% | not timed | not timed | 11.24 ± 0.2% | 16.06 ± 2.2% | not timed | not timed | 69.07 ± 1.5% | | 1.00 | 6.18 | 4.32 |
| 10-bounded-repeat/compile-capitals | 1 | 81.48 ± 1.4% | not timed | not timed | 8.12 ± 0.2% | 24.06 ± 1.7% | not timed | not timed | 82.02 ± 1.9% | | 0.99 | 10.03 | 3.39 |
| 11-unstructured-to-json/compile | 1 | 192.37 ± 1.0% | not timed | not timed | 40.58 ± 0.7% | 68.52 ± 2.2% | not timed | not timed | 193.21 ± 1.7% | | 1.00 | 4.74 | 2.81 |
| 12-dictionary/compile-single | 1 | 0.35 ± 2.6% | not timed | not timed | 0.07 ± 1.4% | 0.10 ± 20.9% | not timed | not timed | 0.35 ± 2.2% | | 0.99 | 5.08 | 3.48 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.82 ± 5.5% | not timed | not timed | 6.69 ± 0.2% | 0.56 ± 12.0% | not timed | not timed | 7.82 ± 0.4% | | 1.00 | 1.17 | 13.88 |
| dictionary/search/english-10 | 690 | 424.98 ± 6.6% | not timed | not timed | 163.86 ± 0.9% | 0.00 ± 0.5% | not timed | not timed | 425.39 ± 6.6% | | 1.00 | 2.59 | 150431.18 |
| dictionary/search/english-15 | 15 | 557.45 ± 1.1% | not timed | not timed | 559.34 ± 0.1% | 0.36 ± 0.2% | not timed | not timed | 559.84 ± 1.5% | | 1.00 | 1.00 | 1528.45 |
| folly/awyer-inn-busted | 1 | 21100.78 ± 0.1% | not timed | not timed | 135.33 ± 0.1% | 43.91 ± 0.2% | not timed | not timed | 21142.15 ± 0.1% | | 1.00 | 155.92 | 480.58 |
| folly/literal-never-match-rare | 0 | 21061.68 ± 0.3% | not timed | not timed | 19867.28 ± 0.2% | 40617.13 ± 0.5% | not timed | not timed | 21071.33 ± 0.2% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12774.70 ± 1.2% | not timed | not timed | 19808.67 ± 0.3% | 2172.48 ± 1.0% | not timed | not timed | 12784.36 ± 0.8% | | 1.00 | 0.64 | 5.88 |
| folly/literal-never-match-tricksy | 1 | 8938.94 ± 0.2% | not timed | not timed | 4404.33 ± 0.2% | 2869.56 ± 4.5% | not timed | not timed | 8951.35 ± 0.2% | | 1.00 | 2.03 | 3.12 |
| grep/every-line | 239963 | 1304.51 ± 0.5% | not timed | not timed | 958.45 ± 0.4% | 381.82 ± 16.7% | not timed | not timed | 1293.04 ± 0.9% | | 1.01 | 1.36 | 3.42 |
| grep/long-words-ascii | 5073 | 525.53 ± 0.1% | not timed | not timed | 470.16 ± 0.3% | 46.32 ± 9.9% | not timed | not timed | 524.09 ± 0.4% | | 1.00 | 1.12 | 11.35 |
| imported/leipzig/twain | 811 | 18821.07 ± 1.9% | not timed | not timed | 19517.88 ± 0.6% | 11886.99 ± 10.4% | not timed | not timed | 18900.19 ± 0.7% | | 1.00 | 0.96 | 1.58 |
| imported/leipzig/twain-insensitive | 965 | 9640.17 ± 2.3% | not timed | not timed | 4229.66 ± 8.8% | 37.69 ± 0.3% | not timed | not timed | 9714.99 ± 1.4% | | 0.99 | 2.28 | 255.81 |
| imported/leipzig/shing | 1540 | 14351.46 ± 2.5% | not timed | not timed | 13453.70 ± 1.1% | 34.03 ± 0.1% | not timed | not timed | 14700.82 ± 2.8% | | 0.98 | 1.07 | 421.72 |
| imported/leipzig/huck-saw | 262 | 8257.59 ± 2.0% | not timed | not timed | 5588.87 ± 0.1% | 31.59 ± 0.1% | not timed | not timed | 8414.55 ± 2.9% | | 0.98 | 1.48 | 261.42 |
| imported/leipzig/word-ending-nn | 262 | 602.68 ± 0.5% | not timed | not timed | 614.86 ± 0.2% | 24.68 ± 0.1% | not timed | not timed | 603.87 ± 0.6% | | 1.00 | 0.98 | 24.42 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10184.75 ± 0.8% | not timed | not timed | 4490.52 ± 0.6% | 11.49 ± 0.1% | not timed | not timed | 10240.56 ± 1.0% | | 0.99 | 2.27 | 886.08 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7819.77 ± 1.2% | not timed | not timed | 5479.63 ± 0.2% | 16.89 ± 0.1% | not timed | not timed | 7906.68 ± 2.0% | | 0.99 | 1.43 | 462.94 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4178.55 ± 1.0% | not timed | not timed | 409.39 ± 2.3% | 11.06 ± 0.1% | not timed | not timed | 4172.07 ± 1.7% | | 1.00 | 10.21 | 377.72 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7350.68 ± 3.1% | not timed | not timed | 613.87 ± 0.1% | 11.10 ± 0.0% | not timed | not timed | 7461.69 ± 2.2% | | 0.99 | 11.97 | 661.94 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7151.09 ± 2.4% | not timed | not timed | 614.12 ± 0.2% | 9.72 ± 0.0% | not timed | not timed | 7237.74 ± 3.4% | | 0.99 | 11.64 | 735.54 |
| imported/leipzig/tom-river | 2 | 6469.62 ± 2.1% | not timed | not timed | 5128.35 ± 0.3% | 30.97 ± 0.1% | not timed | not timed | 6571.55 ± 2.2% | | 0.98 | 1.26 | 208.88 |
| imported/leipzig/ing | 78424 | 603.08 ± 0.5% | not timed | not timed | 570.29 ± 0.1% | 28.07 ± 3.3% | not timed | not timed | 601.62 ± 0.7% | | 1.00 | 1.06 | 21.48 |
| imported/leipzig/ing-whitespace | 55248 | 1930.69 ± 1.5% | not timed | not timed | 2010.19 ± 0.4% | 20.47 ± 2.8% | not timed | not timed | 1942.64 ± 0.6% | | 0.99 | 0.96 | 94.31 |
| imported/leipzig/awyer-inn | 209 | 6345.80 ± 1.2% | not timed | not timed | 4273.52 ± 0.2% | 22.64 ± 0.1% | not timed | not timed | 6410.71 ± 1.4% | | 0.99 | 1.48 | 280.30 |
| imported/leipzig/quotes-bounded | 8886 | 2392.63 ± 0.8% | not timed | not timed | 2988.70 ± 0.5% | 38.17 ± 0.3% | not timed | not timed | 2393.68 ± 1.5% | | 1.00 | 0.80 | 62.68 |
| imported/leipzig/non-ascii-alternate | 2 | 12870.52 ± 1.8% | not timed | not timed | 5656.81 ± 0.1% | 50.78 ± 0.2% | not timed | not timed | 13047.02 ± 1.9% | | 0.99 | 2.28 | 253.48 |
| imported/leipzig/math-symbols | 69 | 1970.94 ± 0.7% | not timed | not timed | 617.43 ± 0.1% | 36.51 ± 0.1% | not timed | not timed | 1977.57 ± 1.2% | | 1.00 | 3.19 | 53.98 |
| imported/leipzig/bounded-strings-ending-z | 0 | 571.21 ± 0.1% | not timed | not timed | 616.45 ± 0.1% | 22.37 ± 0.1% | not timed | not timed | 574.98 ± 0.1% | | 0.99 | 0.93 | 25.54 |
| imported/lh3lh3-reb/uri | 17549 | 914.73 ± 0.2% | not timed | not timed | 1064.03 ± 0.2% | 28.41 ± 2.2% | not timed | not timed | 915.99 ± 0.1% | | 1.00 | 0.86 | 32.20 |
| imported/lh3lh3-reb/email | 15057 | 1319.26 ± 0.1% | not timed | not timed | 1125.86 ± 0.3% | 30.64 ± 2.5% | not timed | not timed | 1321.02 ± 0.1% | | 1.00 | 1.17 | 43.05 |
| imported/lh3lh3-reb/date | 668 | 1099.94 ± 0.3% | not timed | not timed | 1034.80 ± 0.2% | 51.21 ± 4.0% | not timed | not timed | 1100.61 ± 0.2% | | 1.00 | 1.06 | 21.48 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 656.98 ± 0.2% | not timed | not timed | 424.20 ± 0.2% | 15.73 ± 1.2% | not timed | not timed | 656.08 ± 0.3% | | 1.00 | 1.55 | 41.78 |
| imported/mariomka/email | 92 | 23369.23 ± 0.7% | not timed | not timed | 28483.34 ± 0.6% | 32.76 ± 0.2% | not timed | not timed | 23469.82 ± 1.3% | | 1.00 | 0.82 | 713.44 |
| imported/mariomka/uri | 5301 | 5550.71 ± 1.8% | not timed | not timed | 6013.73 ± 1.2% | 32.65 ± 0.4% | not timed | not timed | 5580.92 ± 0.9% | | 0.99 | 0.92 | 170.02 |
| imported/mariomka/ip | 5 | 2570.14 ± 3.0% | not timed | not timed | 2965.14 ± 0.2% | 20.98 ± 0.2% | not timed | not timed | 2569.11 ± 3.7% | | 1.00 | 0.87 | 122.50 |
| imported/rsc/no-exponential | 0 | 602.94 ± 0.1% | not timed | not timed | 322.74 ± 0.1% | 23.69 ± 0.3% | not timed | not timed | 607.85 ± 0.1% | | 0.99 | 1.87 | 25.45 |
| imported/rsc/literal | 1 | 2399.12 ± 7.7% | not timed | not timed | 1620.10 ± 4.4% | 190.59 ± 18.6% | not timed | not timed | 2395.74 ± 12.8% | | 1.00 | 1.48 | 12.59 |
| imported/rsc/not-literal | 2 | 874.76 ± 2.7% | not timed | not timed | 736.46 ± 0.2% | 46.18 ± 9.8% | not timed | not timed | 875.25 ± 0.3% | | 1.00 | 1.19 | 18.94 |
| imported/rsc/match-class | 1 | 1720.23 ± 3.3% | not timed | not timed | 1585.93 ± 0.2% | 58.45 ± 6.8% | not timed | not timed | 1719.20 ± 0.2% | | 1.00 | 1.08 | 29.43 |
| imported/rsc/match-class-in-range | 1 | 1718.99 ± 2.7% | not timed | not timed | 2323.53 ± 2.2% | 59.54 ± 7.1% | not timed | not timed | 1721.43 ± 0.3% | | 1.00 | 0.74 | 28.87 |
| imported/rsc/match-class-unicode | 1 | 550.97 ± 0.3% | not timed | not timed | 513.58 ± 0.0% | 72.41 ± 0.4% | not timed | not timed | 549.51 ± 0.4% | | 1.00 | 1.07 | 7.61 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1442.95 ± 0.4% | not timed | not timed | 953.26 ± 0.1% | 228.53 ± 0.7% | not timed | not timed | 1440.91 ± 0.2% | | 1.00 | 1.51 | 6.31 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21623.33 ± 0.2% | not timed | not timed | 14362.09 ± 0.1% | 3441.93 ± 0.2% | not timed | not timed | 21646.13 ± 0.1% | | 1.00 | 1.51 | 6.28 |
| imported/rsc/anchored-literal-short-match | 4 | 707.70 ± 2.5% | not timed | not timed | 489.76 ± 0.3% | 82.23 ± 13.9% | not timed | not timed | 717.97 ± 2.7% | | 0.99 | 1.44 | 8.61 |
| imported/rsc/anchored-literal-long-match | 4 | 10751.40 ± 0.8% | not timed | not timed | 7411.66 ± 0.2% | 1216.47 ± 5.5% | not timed | not timed | 10783.35 ± 0.7% | | 1.00 | 1.45 | 8.84 |
| imported/rsc/one-pass-short | 17 | 425.80 ± 6.7% | not timed | not timed | 218.24 ± 0.2% | 30.79 ± 14.8% | not timed | not timed | 426.50 ± 2.0% | | 1.00 | 1.95 | 13.83 |
| imported/rsc/one-pass-short-not | 17 | 279.85 ± 0.3% | not timed | not timed | 226.36 ± 0.2% | 32.34 ± 16.0% | not timed | not timed | 278.55 ± 2.2% | | 1.00 | 1.24 | 8.65 |
| imported/rsc/one-pass-long-prefix | 26 | 377.30 ± 2.5% | not timed | not timed | 282.77 ± 0.1% | 96.48 ± 13.7% | not timed | not timed | 385.97 ± 1.2% | | 0.98 | 1.33 | 3.91 |
| imported/rsc/one-pass-long-prefix-not | 26 | 381.43 ± 2.1% | not timed | not timed | 281.79 ± 0.7% | 62.84 ± 14.4% | not timed | not timed | 382.36 ± 5.9% | | 1.00 | 1.35 | 6.07 |
| imported/rsc/long-needle1 | 31 | 21902.31 ± 0.2% | not timed | not timed | 20113.84 ± 0.0% | 3.76 ± 0.1% | not timed | not timed | 21903.13 ± 0.3% | | 1.00 | 1.09 | 5831.60 |
| imported/rsc/long-needle2 | 31 | 22049.11 ± 0.2% | not timed | not timed | 216.04 ± 0.2% | 3.75 ± 0.2% | not timed | not timed | 22052.79 ± 0.4% | | 1.00 | 102.06 | 5882.80 |
| imported/rsc/easy0-32 | 26 | 1392.09 ± 2.1% | not timed | not timed | 1596.04 ± 2.0% | 145.80 ± 20.0% | not timed | not timed | 1404.98 ± 0.1% | | 0.99 | 0.87 | 9.55 |
| imported/rsc/easy0-1k | 26 | 12845.85 ± 2.1% | not timed | not timed | 12411.01 ± 0.7% | 2256.67 ± 15.2% | not timed | not timed | 12831.69 ± 0.1% | | 1.00 | 1.04 | 5.69 |
| imported/rsc/easy0-32k | 26 | 22655.38 ± 2.0% | not timed | not timed | 20331.31 ± 0.2% | 18623.87 ± 28.7% | not timed | not timed | 22676.31 ± 0.1% | | 1.00 | 1.11 | 1.22 |
| imported/rsc/easy0-1mb | 26 | 21360.11 ± 1.1% | not timed | not timed | 19738.62 ± 2.2% | 37155.33 ± 4.5% | not timed | not timed | 21498.78 ± 2.0% | | 0.99 | 1.08 | 0.57 |
| imported/rsc/easy1-32 | 19 | 794.83 ± 2.5% | not timed | not timed | 635.14 ± 0.4% | 123.86 ± 15.1% | not timed | not timed | 796.30 ± 2.2% | | 1.00 | 1.25 | 6.42 |
| imported/rsc/easy1-1k | 19 | 16394.60 ± 2.3% | not timed | not timed | 12972.30 ± 0.3% | 2421.54 ± 15.0% | not timed | not timed | 16343.17 ± 0.1% | | 1.00 | 1.26 | 6.77 |
| imported/rsc/easy1-32k | 19 | 512063.37 ± 0.3% | not timed | not timed | 411615.62 ± 0.1% | 20373.01 ± 0.1% | not timed | not timed | 511703.17 ± 0.1% | | 1.00 | 1.24 | 25.13 |
| imported/rsc/easy1-1mb | 19 | 16463982.65 ± 0.4% | not timed | not timed | 13101840.88 ± 0.2% | 37040.79 ± 2.1% | not timed | not timed | 16427744.64 ± 0.2% | | 1.00 | 1.26 | 444.48 |
| imported/rsc/medium-32 | 27 | 775.50 ± 2.2% | not timed | not timed | 639.13 ± 0.4% | 69.14 ± 10.4% | not timed | not timed | 760.73 ± 1.2% | | 1.02 | 1.21 | 11.22 |
| imported/rsc/medium-1k | 27 | 13815.40 ± 0.3% | not timed | not timed | 11340.69 ± 0.2% | 71.97 ± 0.2% | not timed | not timed | 13918.64 ± 0.3% | | 0.99 | 1.22 | 191.96 |
| imported/rsc/medium-32k | 27 | 431180.18 ± 0.7% | not timed | not timed | 353382.83 ± 0.1% | 48.73 ± 0.3% | not timed | not timed | 434095.47 ± 0.2% | | 0.99 | 1.22 | 8849.14 |
| imported/rsc/medium-1mb | 27 | 13844707.35 ± 0.4% | not timed | not timed | 11389309.36 ± 0.7% | 48.70 ± 0.4% | not timed | not timed | 13889227.34 ± 0.1% | | 1.00 | 1.22 | 284274.16 |
| imported/rsc/hard-32 | 58 | 420.66 ± 1.8% | not timed | not timed | 368.62 ± 0.1% | 49.19 ± 7.6% | not timed | not timed | 419.05 ± 0.4% | | 1.00 | 1.14 | 8.55 |
| imported/rsc/hard-1k | 27 | 13106.22 ± 0.7% | not timed | not timed | 11418.75 ± 0.2% | 40.53 ± 0.1% | not timed | not timed | 13413.62 ± 0.4% | | 0.98 | 1.15 | 323.35 |
| imported/rsc/hard-32k | 27 | 409250.76 ± 0.1% | not timed | not timed | 362733.20 ± 0.2% | 29.30 ± 0.2% | not timed | not timed | 418665.43 ± 0.6% | | 0.98 | 1.13 | 13968.94 |
| imported/rsc/hard-1mb | 51 | 8355473.98 ± 0.1% | not timed | not timed | 7259072.60 ± 0.2% | 29.37 ± 0.1% | not timed | not timed | 8218558.48 ± 0.1% | | 1.02 | 1.15 | 284530.96 |
| imported/rsc/reallyhard0-32 | 58 | 267.74 ± 0.1% | not timed | not timed | 223.44 ± 0.2% | 49.03 ± 7.6% | not timed | not timed | 266.63 ± 3.1% | | 1.00 | 1.20 | 5.46 |
| imported/rsc/reallyhard0-1k | 27 | 583.82 ± 0.4% | not timed | not timed | 582.80 ± 0.2% | 40.70 ± 0.1% | not timed | not timed | 579.36 ± 0.3% | | 1.01 | 1.00 | 14.34 |
| imported/rsc/reallyhard0-32k | 27 | 601.65 ± 0.3% | not timed | not timed | 615.39 ± 0.1% | 29.34 ± 0.2% | not timed | not timed | 596.81 ± 0.1% | | 1.01 | 0.98 | 20.51 |
| imported/rsc/reallyhard0-1mb | 51 | 564.54 ± 1.0% | not timed | not timed | 614.71 ± 0.2% | 29.40 ± 0.1% | not timed | not timed | 565.50 ± 0.3% | | 1.00 | 0.92 | 19.20 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.38 ± 1.9% | not timed | not timed | 198.35 ± 0.2% | 59.42 ± 13.9% | not timed | not timed | 291.30 ± 3.9% | | 1.00 | 1.47 | 4.90 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6907.29 ± 0.1% | not timed | not timed | 5985.00 ± 0.2% | 33.94 ± 2.2% | not timed | not timed | 6925.87 ± 0.1% | | 1.00 | 1.15 | 203.54 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21707.08 ± 0.4% | not timed | not timed | 19220.96 ± 0.0% | 25.08 ± 0.2% | not timed | not timed | 21730.82 ± 0.1% | | 1.00 | 1.13 | 865.41 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21678.49 ± 1.7% | not timed | not timed | 19755.32 ± 1.2% | 25.10 ± 0.3% | not timed | not timed | 21623.70 ± 1.0% | | 1.00 | 1.10 | 863.82 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.51 ± 1.8% | not timed | not timed | 211.90 ± 0.3% | 59.82 ± 12.2% | not timed | not timed | 285.25 ± 9.4% | | 1.00 | 1.34 | 4.76 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5850.05 ± 0.1% | not timed | not timed | 6191.36 ± 0.1% | 34.26 ± 2.2% | not timed | not timed | 5866.23 ± 0.2% | | 1.00 | 0.94 | 170.75 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21177.52 ± 0.1% | not timed | not timed | 19287.85 ± 0.1% | 23.81 ± 1.7% | not timed | not timed | 21141.19 ± 0.1% | | 1.00 | 1.10 | 889.26 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20847.72 ± 2.6% | not timed | not timed | 19159.58 ± 1.9% | 24.02 ± 4.4% | not timed | not timed | 20937.59 ± 1.5% | | 1.00 | 1.09 | 867.86 |
| imported/sherlock/name-sherlock | 776 | 19457.80 ± 2.1% | not timed | not timed | 18561.43 ± 0.3% | 8831.98 ± 23.8% | not timed | not timed | 19474.04 ± 1.9% | | 1.00 | 1.05 | 2.20 |
| imported/sherlock/name-holmes | 2766 | 14391.61 ± 4.8% | not timed | not timed | 15520.03 ± 0.3% | 3168.85 ± 5.9% | not timed | not timed | 14620.84 ± 5.0% | | 0.98 | 0.93 | 4.54 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19478.89 ± 1.9% | not timed | not timed | 18525.99 ± 0.4% | 8080.85 ± 37.7% | not timed | not timed | 19516.09 ± 0.4% | | 1.00 | 1.05 | 2.41 |
| imported/sherlock/name-sherlock-casei | 816 | 15267.91 ± 0.2% | not timed | not timed | 4004.39 ± 0.7% | 32.42 ± 0.4% | not timed | not timed | 15293.80 ± 0.4% | | 1.00 | 3.81 | 470.99 |
| imported/sherlock/name-holmes-casei | 2802 | 9197.96 ± 5.5% | not timed | not timed | 3314.43 ± 0.1% | 37.30 ± 0.4% | not timed | not timed | 9183.50 ± 2.1% | | 1.00 | 2.78 | 246.60 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12153.32 ± 0.7% | not timed | not timed | 3944.72 ± 0.1% | 32.38 ± 0.2% | not timed | not timed | 12178.64 ± 0.4% | | 1.00 | 3.08 | 375.38 |
| imported/sherlock/name-whitespace | 1461 | 15216.90 ± 5.8% | not timed | not timed | 14574.65 ± 0.1% | 7396.09 ± 31.9% | not timed | not timed | 15242.65 ± 7.5% | | 1.00 | 1.04 | 2.06 |
| imported/sherlock/name-alt1 | 1142 | 11496.37 ± 2.0% | not timed | not timed | 16589.46 ± 1.1% | 4124.30 ± 28.1% | not timed | not timed | 11543.55 ± 0.5% | | 1.00 | 0.69 | 2.79 |
| imported/sherlock/name-alt2 | 3542 | 8815.40 ± 0.4% | not timed | not timed | 3821.74 ± 0.2% | 31.10 ± 0.1% | not timed | not timed | 8811.74 ± 0.4% | | 1.00 | 2.31 | 283.49 |
| imported/sherlock/name-alt3 | 4507 | 5505.90 ± 0.6% | not timed | not timed | 3628.19 ± 0.1% | 9.93 ± 0.1% | not timed | not timed | 5522.67 ± 0.3% | | 1.00 | 1.52 | 554.32 |
| imported/sherlock/name-alt3-casei | 4593 | 1505.58 ± 2.0% | not timed | not timed | 285.39 ± 0.3% | 6.42 ± 0.1% | not timed | not timed | 1518.37 ± 1.7% | | 0.99 | 5.28 | 234.34 |
| imported/sherlock/name-alt4 | 3686 | 6358.67 ± 0.4% | not timed | not timed | 3783.76 ± 0.2% | 31.05 ± 0.3% | not timed | not timed | 6382.04 ± 0.2% | | 1.00 | 1.68 | 204.79 |
| imported/sherlock/name-alt4-casei | 4254 | 2742.32 ± 12.0% | not timed | not timed | 2582.67 ± 0.2% | 19.73 ± 2.6% | not timed | not timed | 2791.02 ± 1.8% | | 0.98 | 1.06 | 139.02 |
| imported/sherlock/name-alt5 | 4028 | 6323.20 ± 0.2% | not timed | not timed | 3741.53 ± 0.2% | 21.74 ± 0.1% | not timed | not timed | 6327.43 ± 0.4% | | 1.00 | 1.69 | 290.90 |
| imported/sherlock/name-alt5-casei | 4104 | 3472.15 ± 1.8% | not timed | not timed | 2221.55 ± 0.1% | 14.28 ± 0.1% | not timed | not timed | 3479.57 ± 0.9% | | 1.00 | 1.56 | 243.09 |
| imported/sherlock/no-match-uncommon | 0 | 21576.92 ± 0.4% | not timed | not timed | 19637.37 ± 0.4% | 36593.53 ± 0.5% | not timed | not timed | 21594.92 ± 0.2% | | 1.00 | 1.10 | 0.59 |
| imported/sherlock/no-match-common | 0 | 19390.88 ± 0.6% | not timed | not timed | 19524.82 ± 0.6% | 1282.26 ± 1.4% | not timed | not timed | 19409.42 ± 0.3% | | 1.00 | 0.99 | 15.12 |
| imported/sherlock/no-match-really-common | 0 | 15212.09 ± 0.2% | not timed | not timed | 18710.97 ± 1.3% | 1274.05 ± 1.4% | not timed | not timed | 15205.43 ± 0.4% | | 1.00 | 0.81 | 11.94 |
| imported/sherlock/the-lower | 21654 | 2206.23 ± 0.9% | not timed | not timed | 2308.10 ± 0.2% | 234.86 ± 20.8% | not timed | not timed | 2220.41 ± 0.8% | | 0.99 | 0.96 | 9.39 |
| imported/sherlock/the-upper | 2223 | 11949.68 ± 2.4% | not timed | not timed | 13572.73 ± 0.2% | 2552.43 ± 17.4% | not timed | not timed | 12084.65 ± 1.8% | | 0.99 | 0.88 | 4.68 |
| imported/sherlock/the-casei | 23961 | 1927.83 ± 0.4% | not timed | not timed | 1313.33 ± 0.2% | 34.71 ± 0.6% | not timed | not timed | 1930.37 ± 0.4% | | 1.00 | 1.47 | 55.54 |
| imported/sherlock/everything-greedy | 581881 | 278.62 ± 1.0% | not timed | not timed | 164.99 ± 0.2% | 28.91 ± 33.0% | not timed | not timed | 278.80 ± 1.0% | | 1.00 | 1.69 | 9.64 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.97 ± 0.1% | not timed | not timed | 211.15 ± 0.7% | 32.99 ± 0.1% | not timed | not timed | 490.80 ± 0.2% | | 1.00 | 2.33 | 14.91 |
| imported/sherlock/letters | 447175 | 59.97 ± 1.2% | not timed | not timed | 33.05 ± 0.4% | 6.45 ± 31.1% | not timed | not timed | 60.07 ± 0.9% | | 1.00 | 1.81 | 9.29 |
| imported/sherlock/letters-upper | 14180 | 440.94 ± 1.6% | not timed | not timed | 367.42 ± 0.1% | 29.80 ± 21.9% | not timed | not timed | 443.76 ± 0.2% | | 0.99 | 1.20 | 14.80 |
| imported/sherlock/letters-lower | 432995 | 61.18 ± 0.4% | not timed | not timed | 33.82 ± 0.1% | 5.84 ± 17.4% | not timed | not timed | 61.35 ± 0.8% | | 1.00 | 1.81 | 10.48 |
| imported/sherlock/words | 447639 | 112.24 ± 1.6% | not timed | not timed | 83.03 ± 0.2% | 13.28 ± 11.3% | not timed | not timed | 112.30 ± 0.8% | | 1.00 | 1.35 | 8.45 |
| imported/sherlock/before-holmes | 4073 | 10318.40 ± 0.9% | not timed | not timed | 8451.27 ± 0.3% | 23.97 ± 0.7% | not timed | not timed | 10317.12 ± 0.4% | | 1.00 | 1.22 | 430.45 |
| imported/sherlock/before-after-holmes | 2593 | 9670.15 ± 1.1% | not timed | not timed | 9556.17 ± 0.3% | 23.90 ± 0.4% | not timed | not timed | 9753.78 ± 0.8% | | 0.99 | 1.01 | 404.69 |
| imported/sherlock/holmes-cochar-watson | 150 | 5204.23 ± 0.3% | not timed | not timed | 3420.39 ± 0.1% | 30.87 ± 0.2% | not timed | not timed | 5210.80 ± 0.2% | | 1.00 | 1.52 | 168.60 |
| imported/sherlock/holmes-coword-watson | 14309 | 1263.96 ± 2.4% | not timed | not timed | 1123.05 ± 0.3% | 6.77 ± 0.2% | not timed | not timed | 1266.08 ± 0.6% | | 1.00 | 1.13 | 186.72 |
| imported/sherlock/quotes | 14437 | 1456.73 ± 0.3% | not timed | not timed | 1757.00 ± 0.5% | 35.06 ± 0.2% | not timed | not timed | 1442.95 ± 0.3% | | 1.01 | 0.83 | 41.55 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17235.62 ± 0.1% | not timed | not timed | 15987.62 ± 0.1% | 36.74 ± 0.1% | not timed | not timed | 17268.33 ± 0.3% | | 1.00 | 1.08 | 469.14 |
| imported/sherlock/word-ending-n | 35297 | 470.92 ± 0.2% | not timed | not timed | 409.53 ± 0.1% | 23.33 ± 16.2% | not timed | not timed | 472.03 ± 1.0% | | 1.00 | 1.15 | 20.19 |
| imported/sherlock/repeated-class-negation | 2130 | 12481.73 ± 0.7% | not timed | not timed | 10776.14 ± 0.5% | 11.58 ± 0.2% | not timed | not timed | 12491.83 ± 0.3% | | 1.00 | 1.16 | 1077.85 |
| imported/sherlock/ing-suffix | 20547 | 558.10 ± 0.5% | not timed | not timed | 516.06 ± 0.1% | 28.78 ± 0.2% | not timed | not timed | 558.99 ± 0.7% | | 1.00 | 1.08 | 19.39 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1660.57 ± 0.5% | not timed | not timed | 2086.65 ± 0.2% | 20.46 ± 0.3% | not timed | not timed | 1662.39 ± 0.3% | | 1.00 | 0.80 | 81.14 |
| opt/accelerate/whole-line | 239963 | 456.84 ± 0.4% | not timed | not timed | 372.54 ± 0.0% | 92.40 ± 12.6% | not timed | not timed | 456.52 ± 0.1% | | 1.00 | 1.23 | 4.94 |
| opt/accelerate/non-dna | 16745 | 426.47 ± 3.4% | not timed | not timed | 398.78 ± 0.5% | 29.53 ± 52.6% | not timed | not timed | 428.32 ± 0.3% | | 1.00 | 1.07 | 14.44 |
| opt/backtrack/words-english | 40536 | 134.13 ± 2.6% | not timed | not timed | 97.06 ± 0.1% | 19.76 ± 7.5% | not timed | not timed | 133.82 ± 0.1% | | 1.00 | 1.38 | 6.79 |
| opt/fixed-length/too-small-ascii | 0 | 1334.93 ± 0.5% | not timed | not timed | 706.89 ± 0.4% | 79.74 ± 0.7% | not timed | not timed | 1344.37 ± 0.4% | | 0.99 | 1.89 | 16.74 |
| opt/fixed-length/too-big-ascii | 0 | 10327.13 ± 0.7% | not timed | not timed | 5740.63 ± 0.3% | 124.82 ± 0.6% | not timed | not timed | 10414.83 ± 0.5% | | 0.99 | 1.80 | 82.74 |
| opt/fixed-length/go33484-1 | 0 | 2003498.96 ± 0.5% | not timed | not timed | 1085640.79 ± 0.2% | 61276.01 ± 0.5% | not timed | not timed | 1991681.40 ± 0.5% | | 1.01 | 1.85 | 32.70 |
| opt/fixed-length/go33484-2 | 0 | 2000712.23 ± 0.5% | not timed | not timed | 1092679.36 ± 0.7% | 32137.01 ± 1.8% | not timed | not timed | 1993478.75 ± 0.5% | | 1.00 | 1.83 | 62.26 |
| opt/fixed-length/go33484-3 | 0 | 199822.82 ± 0.7% | not timed | not timed | 109794.18 ± 0.5% | 758.60 ± 0.0% | not timed | not timed | 199031.21 ± 0.8% | | 1.00 | 1.82 | 263.41 |
| opt/literal-alt/one-pattern | 1 | 560.01 ± 2.1% | not timed | not timed | 542.49 ± 0.7% | 0.40 ± 0.2% | not timed | not timed | 560.41 ± 1.9% | | 1.00 | 1.03 | 1407.40 |
| opt/onepass/fn-predicate | 916 | 380.50 ± 1.0% | not timed | not timed | 333.29 ± 0.1% | 202.89 ± 12.9% | not timed | not timed | 381.10 ± 0.7% | | 1.00 | 1.14 | 1.88 |
| opt/onepass/first-three-words-english | 35128 | 182.66 ± 2.8% | not timed | not timed | 201.60 ± 0.3% | 81.08 ± 15.2% | not timed | not timed | 184.82 ± 2.1% | | 0.99 | 0.91 | 2.25 |
| opt/prefilter/literal-english | 1 | 19242.31 ± 1.0% | not timed | not timed | 19610.22 ± 0.4% | 17362.84 ± 0.7% | not timed | not timed | 19285.01 ± 0.2% | | 1.00 | 0.98 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13412.05 ± 0.3% | not timed | not timed | 4303.09 ± 0.2% | 31.57 ± 0.2% | not timed | not timed | 13402.22 ± 0.2% | | 1.00 | 3.12 | 424.90 |
| opt/prefilter/literal-russian | 1 | 21073.35 ± 0.3% | not timed | not timed | 19667.03 ± 1.0% | 3311.35 ± 0.3% | not timed | not timed | 21085.97 ± 0.4% | | 1.00 | 1.07 | 6.36 |
| opt/prefilter/literal-casei-russian | 1 | 8547.87 ± 0.7% | not timed | not timed | 3880.01 ± 0.1% | 31.68 ± 0.4% | not timed | not timed | 8541.83 ± 0.6% | | 1.00 | 2.20 | 269.80 |
| opt/prefilter/rust-functions | 948 | 6794.70 ± 0.3% | not timed | not timed | 8958.51 ± 0.2% | 1869.36 ± 0.6% | not timed | not timed | 6796.30 ± 0.4% | | 1.00 | 0.76 | 3.63 |
| opt/reverse-anchored/word-end | 1 | 29333453.38 ± 0.1% | not timed | not timed | 21624418.66 ± 0.5% | 49.92 ± 1.6% | not timed | not timed | 29256146.36 ± 0.5% | | 1.00 | 1.36 | 587606.85 |
| opt/reverse-inner/holmes | 2593 | 9652.03 ± 0.7% | not timed | not timed | 9520.45 ± 0.5% | 23.63 ± 1.5% | not timed | not timed | 9733.40 ± 0.6% | | 0.99 | 1.01 | 408.43 |
| opt/reverse-inner/email | 47 | 35608.02 ± 1.3% | not timed | not timed | 44392.06 ± 1.4% | 32.34 ± 0.1% | not timed | not timed | 35934.55 ± 1.9% | | 0.99 | 0.80 | 1101.00 |
| opt/reverse-inner/factored-prefix | 3542 | 592.46 ± 0.7% | not timed | not timed | 595.94 ± 0.1% | 11.61 ± 0.1% | not timed | not timed | 594.26 ± 0.5% | | 1.00 | 0.99 | 51.05 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20351.55 ± 0.2% | not timed | not timed | 615.97 ± 0.4% | 74.90 ± 0.1% | not timed | not timed | 20593.24 ± 0.1% | | 0.99 | 33.04 | 271.70 |
| opt/reverse-inner/no-quadratic-forward | 0 | 602.53 ± 7.7% | not timed | not timed | 287.88 ± 0.1% | 24.80 ± 0.1% | not timed | not timed | 681.75 ± 6.5% | | 0.88 | 2.09 | 24.30 |
| opt/reverse-suffix/holmes | 4073 | 10331.17 ± 0.2% | not timed | not timed | 8431.25 ± 0.5% | 23.71 ± 1.4% | not timed | not timed | 10328.80 ± 0.4% | | 1.00 | 1.23 | 435.65 |
| opt/reverse-suffix/no-quadratic | 0 | 20489.63 ± 0.1% | not timed | not timed | 612.75 ± 0.5% | 74.90 ± 0.2% | not timed | not timed | 20576.31 ± 0.1% | | 1.00 | 33.44 | 273.55 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.59 ± 10.5% | not timed | not timed | 130.37 ± 0.0% | 13.35 ± 16.5% | not timed | not timed | 159.09 ± 2.1% | | 1.00 | 1.22 | 11.95 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 159.46 ± 0.3% | not timed | not timed | 128.42 ± 0.1% | 13.17 ± 15.9% | not timed | not timed | 160.75 ± 3.1% | | 0.99 | 1.24 | 12.11 |
| reported/i1095-word-repetition/unicode-search | 512 | 205.88 ± 24.9% | not timed | not timed | 0.55 ± 0.2% | 112.14 ± 1.5% | not timed | not timed | 208.56 ± 25.3% | | 0.99 | 375.35 | 1.84 |
| reported/i1095-word-repetition/ascii-search | 256 | 320.48 ± 0.3% | not timed | not timed | 293.83 ± 0.5% | 103.86 ± 0.2% | not timed | not timed | 320.27 ± 0.3% | | 1.00 | 1.09 | 3.09 |
| reported/i13-subset-regex/original-ascii | 4094 | 10178.75 ± 1.2% | not timed | not timed | 4433.98 ± 0.7% | 11.50 ± 0.0% | not timed | not timed | 10222.89 ± 1.5% | | 1.00 | 2.30 | 885.00 |
| reported/i13-subset-regex/original-unicode | 4094 | 10171.38 ± 1.0% | not timed | not timed | 248.58 ± 2.7% | 11.51 ± 0.2% | not timed | not timed | 10140.62 ± 1.2% | | 1.00 | 40.92 | 883.43 |
| reported/i13-subset-regex/big-ascii | 1955 | 9639.91 ± 2.5% | not timed | not timed | 67.57 ± 3.6% | 9.85 ± 0.1% | not timed | not timed | 9664.23 ± 2.4% | | 1.00 | 142.67 | 978.97 |
| reported/i13-subset-regex/big-unicode | 1955 | 9655.11 ± 2.5% | not timed | not timed | 12.25 ± 54.9% | 9.84 ± 0.2% | not timed | not timed | 9701.90 ± 1.7% | | 1.00 | 788.06 | 980.98 |
| reported/i13-subset-regex/huge-ascii | 55 | 9233.63 ± 2.3% | not timed | not timed | 11.05 ± 0.1% | 8.74 ± 0.1% | not timed | not timed | 9211.41 ± 2.6% | | 1.00 | 835.32 | 1056.59 |
| reported/i13-subset-regex/huge-unicode | 55 | 9173.89 ± 3.0% | not timed | not timed | 10.98 ± 0.3% | 8.74 ± 0.1% | not timed | not timed | 9250.70 ± 2.3% | | 0.99 | 835.27 | 1049.11 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.07 ± 0.1% | not timed | not timed | 11.00 ± 0.0% | 8.75 ± 1.2% | not timed | not timed | 6.03 ± 0.1% | | 1.01 | 0.55 | 0.69 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.07 ± 0.1% | not timed | not timed | 10.95 ± 0.3% | 8.76 ± 0.0% | not timed | not timed | 6.03 ± 0.1% | | 1.01 | 0.55 | 0.69 |
| reported/i787-keywords/ascii | 5674 | 479.99 ± 0.3% | not timed | not timed | 104.16 ± 0.3% | 6.63 ± 0.1% | not timed | not timed | 479.42 ± 0.2% | | 1.00 | 4.61 | 72.45 |
| reported/i787-keywords/opt-ascii | 5674 | 480.21 ± 2.1% | not timed | not timed | 278.34 ± 0.1% | 10.28 ± 0.4% | not timed | not timed | 480.19 ± 0.7% | | 1.00 | 1.73 | 46.73 |
| slow/quadratic-regex-1x | 100 | 7.16 ± 0.2% | not timed | not timed | 4.97 ± 0.2% | 0.05 ± 0.2% | not timed | not timed | 7.04 ± 0.1% | | 1.02 | 1.44 | 145.10 |
| slow/quadratic-regex-2x | 199 | 3.43 ± 0.3% | not timed | not timed | 2.75 ± 0.1% | 0.01 ± 0.3% | not timed | not timed | 3.41 ± 0.1% | | 1.01 | 1.25 | 271.03 |
| slow/quadratic-haystack-1x | 100 | 22.41 ± 7.8% | not timed | not timed | 10.03 ± 0.2% | 1.01 ± 14.5% | not timed | not timed | 22.44 ± 2.6% | | 1.00 | 2.23 | 22.14 |
| slow/quadratic-haystack-2x | 200 | 20.02 ± 1.1% | not timed | not timed | 5.53 ± 0.1% | 0.54 ± 1.3% | not timed | not timed | 19.97 ± 6.9% | | 1.00 | 3.62 | 36.80 |
| unicode/codepoints/any-one | 1112064 | 292.44 ± 0.5% | not timed | not timed | 175.41 ± 0.2% | 18.08 ± 2.3% | not timed | not timed | 292.44 ± 0.2% | | 1.00 | 1.67 | 16.18 |
| unicode/codepoints/any-all | 4382592 | 290.69 ± 0.5% | not timed | not timed | 246.24 ± 0.2% | 106.60 ± 0.1% | not timed | not timed | 290.44 ± 0.2% | | 1.00 | 1.18 | 2.73 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.72 ± 1.4% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 602.25 ± 0.2% | not timed | not timed | 614.39 ± 0.3% | 135.01 ± 0.2% | not timed | not timed | 602.84 ± 0.3% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.34 ± 0.4% | not timed | not timed | 38.75 ± 0.3% | 3.94 ± 0.1% | not timed | not timed | 45.32 ± 0.5% | | 1.00 | 1.17 | 11.49 |
| unicode/overlapping-words/english | 6156 | 26.42 ± 3.3% | not timed | not timed | 6.14 ± 0.3% | 2.35 ± 0.1% | not timed | not timed | 26.17 ± 3.5% | | 1.01 | 4.30 | 11.24 |
| unicode/overlapping-words/russian | 5710 | 13.01 ± 7.5% | not timed | not timed | 5.35 ± 0.3% | 6.31 ± 8.7% | not timed | not timed | 12.78 ± 0.5% | | 1.02 | 2.43 | 2.06 |
| unicode/word/boundary-any-english | 450561 | 125.04 ± 3.8% | not timed | not timed | 82.65 ± 0.1% | 12.16 ± 11.5% | not timed | not timed | 125.34 ± 0.8% | | 1.00 | 1.51 | 10.28 |
| unicode/word/boundary-long-english | 3466 | 606.95 ± 0.8% | not timed | not timed | 604.12 ± 0.2% | 32.28 ± 1.1% | not timed | not timed | 606.07 ± 1.0% | | 1.00 | 1.00 | 18.80 |
| unicode/word/around-holmes-english | 27 | 18094.17 ± 0.3% | not timed | not timed | 19352.43 ± 0.4% | 22.19 ± 0.9% | not timed | not timed | 18019.13 ± 0.3% | | 1.00 | 0.93 | 815.49 |
| wild/bibleref/long | 874 | 565.68 ± 0.2% | not timed | not timed | 583.13 ± 0.1% | 6.79 ± 0.2% | not timed | not timed | 565.93 ± 0.1% | | 1.00 | 0.97 | 83.28 |
| wild/bibleref/short | 30 | 29.48 ± 0.9% | not timed | not timed | 32.24 ± 0.1% | 13.92 ± 7.9% | not timed | not timed | 29.46 ± 7.9% | | 1.00 | 0.91 | 2.12 |
| wild/bibleref/line | 874 | 396.04 ± 2.0% | not timed | not timed | 221.16 ± 0.1% | 9.10 ± 8.6% | not timed | not timed | 394.78 ± 0.3% | | 1.00 | 1.79 | 43.50 |
| wild/caddy/caddy | 6 | 420.07 ± 5.1% | not timed | not timed | 249.32 ± 0.3% | 67.52 ± 13.8% | not timed | not timed | 419.24 ± 0.4% | | 1.00 | 1.68 | 6.22 |
| wild/dot-star-capture/rust-src-tools | 6 | 1053.02 ± 0.6% | not timed | not timed | 347.64 ± 0.2% | 13.49 ± 0.4% | not timed | not timed | 1053.93 ± 0.5% | | 1.00 | 3.03 | 78.05 |
| wild/ruff/noqa | 84 | 443.23 ± 0.2% | not timed | not timed | 475.07 ± 0.1% | 19.79 ± 2.2% | not timed | not timed | 443.76 ± 3.0% | | 1.00 | 0.93 | 22.40 |
| wild/ruff/unnecessary-coding-comment | 16 | 976.75 ± 0.5% | not timed | not timed | 700.13 ± 0.1% | 136.72 ± 13.9% | not timed | not timed | 976.67 ± 0.4% | | 1.00 | 1.40 | 7.14 |
| wild/ruff/string-quote-prefix | 2972 | 1407.97 ± 0.8% | not timed | not timed | 493.72 ± 0.1% | 314.73 ± 25.4% | not timed | not timed | 1410.07 ± 0.7% | | 1.00 | 2.85 | 4.47 |
| wild/ruff/space-around-operator | 1224378 | 225.82 ± 2.7% | not timed | not timed | 188.18 ± 0.1% | 18.21 ± 1.8% | not timed | not timed | 226.13 ± 2.4% | | 1.00 | 1.20 | 12.40 |
| wild/ruff/shebang | 282 | 1018.12 ± 0.4% | not timed | not timed | 327.00 ± 0.1% | 120.77 ± 9.9% | not timed | not timed | 1019.72 ± 0.5% | | 1.00 | 3.11 | 8.43 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13514.88 ± 0.7% | not timed | not timed | 13784.54 ± 1.1% | 6846.50 ± 1.3% | not timed | not timed | 13506.38 ± 0.3% | | 1.00 | 0.98 | 1.97 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12840.79 ± 0.5% | not timed | not timed | 13492.25 ± 0.6% | 6359.90 ± 0.7% | not timed | not timed | 12856.54 ± 0.2% | | 1.00 | 0.95 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12574.63 ± 0.8% | not timed | not timed | 13593.77 ± 0.6% | 6589.39 ± 34.8% | not timed | not timed | 12573.37 ± 6.0% | | 1.00 | 0.93 | 1.91 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9726.21 ± 0.1% | not timed | not timed | 13565.60 ± 0.2% | 6732.58 ± 2.2% | not timed | not timed | 9732.27 ± 0.3% | | 1.00 | 0.72 | 1.44 |
| wild/url/search | 234965 | 459.10 ± 0.6% | not timed | not timed | 65.71 ± 0.2% | 2.23 ± 0.8% | not timed | not timed | 460.73 ± 0.7% | | 1.00 | 6.99 | 206.01 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 1.7% | not timed | not timed | 0.01 ± 2.6% | 0.01 ± 21.9% | not timed | not timed | 0.03 ± 1.4% | | 0.99 | 3.06 | 4.05 |
| dictionary/compile/english-15 | 1 | 0.35 ± 21.8% | not timed | not timed | 0.07 ± 4.5% | 0.10 ± 28.6% | not timed | not timed | 0.35 ± 0.9% | | 1.00 | 4.99 | 3.32 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 0.7% | not timed | not timed | 0.02 ± 2.6% | 35.77 ± 13.4% | not timed | not timed | 0.23 ± 3.4% | | 0.99 | 11.97 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.59 ± 3.0% | not timed | not timed | 11.59 ± 0.3% | 51.84 ± 18.6% | not timed | not timed | 48.14 ± 2.6% | | 0.99 | 4.11 | 0.92 |
| reported/i787-keywords/compile | 1 | 36.45 ± 5.3% | not timed | not timed | 2.13 ± 0.9% | 16.65 ± 37.0% | not timed | not timed | 36.55 ± 4.8% | | 1.00 | 17.13 | 2.19 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 419.78 ± 1.8% | not timed | not timed | 119.52 ± 0.3% | 569.63 ± 10.4% | not timed | not timed | 419.97 ± 3.3% | | 1.00 | 3.51 | 0.74 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 49.15 ± 2.2% | not timed | not timed | 4.09 ± 0.6% | 43.87 ± 15.9% | not timed | not timed | 49.76 ± 2.5% | | 0.99 | 12.02 | 1.12 |
| unicode/compile/one-letter | 53 | 6.69 ± 3.0% | not timed | not timed | 4.55 ± 0.6% | 65.75 ± 7.1% | not timed | not timed | 6.69 ± 13.5% | | 1.00 | 1.47 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.02 ± 14.8% | not timed | not timed | 0.10 ± 0.6% | 66.41 ± 7.0% | not timed | not timed | 1.06 ± 12.1% | | 0.97 | 10.27 | 0.0154 |
| unicode/compile/fifty-letters-ascii | 1 | 244.89 ± 3.3% | not timed | not timed | 52.01 ± 0.3% | 197.87 ± 12.9% | not timed | not timed | 246.63 ± 9.6% | | 0.99 | 4.71 | 1.24 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 368.67 ± 21.2% | not timed | not timed | 46.70 ± 0.3% | 653.55 ± 16.2% | not timed | not timed | 373.75 ± 16.9% | | 0.99 | 7.89 | 0.56 |
| unicode/compile/match-every-line-ascii | 4 | 681.53 ± 7.8% | not timed | not timed | 145.11 ± 0.2% | 679.67 ± 30.4% | not timed | not timed | 680.73 ± 4.6% | | 1.00 | 4.70 | 1.00 |
| unicode/compile/negated-class-matches-codepoint | 1 | 334.32 ± 5.9% | not timed | not timed | 51.14 ± 0.5% | 1249.03 ± 28.6% | not timed | not timed | 336.44 ± 10.2% | | 0.99 | 6.54 | 0.27 |
| wild/bibleref/compile | 3 | 5.96 ± 4.3% | not timed | not timed | 1.91 ± 0.5% | 31.47 ± 11.8% | not timed | not timed | 6.00 ± 1.7% | | 0.99 | 3.11 | 0.19 |
| wild/url/compile | 1 | 0.56 ± 15.2% | not timed | not timed | 0.14 ± 1.3% | 0.43 ± 26.0% | not timed | not timed | 0.56 ± 16.4% | | 1.00 | 3.87 | 1.30 |

