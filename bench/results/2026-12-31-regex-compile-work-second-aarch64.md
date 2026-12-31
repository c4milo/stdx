# bench-regex

| Field | Value |
|---|---|
| Commit | f0a0337e |
| Version | v0.14.0+41 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/52969307917 |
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
| literal: a word | 217 | 19036.37 ± 1.1% | 10627.40 ± 0.3% | 32.15 ± 0.5% | 18095.49 ± 2.2% | 9124.40 ± 9.1% | 17.73 ± 0.4% | 86.88 ± 0.6% | 19101.71 ± 1.4% | 1.79 | 1.00 | 1.05 | 2.09 |
| literal: a word that is not there | 0 | 21767.60 ± 2.4% | 9757.29 ± 0.7% | 32.17 ± 0.4% | 19683.66 ± 1.6% | 28515.26 ± 1.2% | 17.58 ± 0.2% | 81.10 ± 0.2% | 21521.23 ± 2.6% | 2.23 | 1.01 | 1.11 | 0.76 |
| literal: one of four words | 661 | 6374.51 ± 0.2% | 1779.05 ± 0.3% | 16.20 ± 0.5% | 3951.12 ± 0.2% | 21.85 ± 0.1% | 5.44 ± 0.1% | 6.95 ± 0.2% | 6381.76 ± 0.2% | 3.58 | 1.00 | 1.61 | 291.69 |
| literal: a word in any case | 217 | 14186.28 ± 0.8% | 1900.49 ± 0.5% | 23.23 ± 0.4% | 3974.46 ± 0.2% | 37.80 ± 1.0% | refused | differs | 14207.97 ± 0.9% | 7.46 | 1.00 | 3.57 | 375.33 |
| literal: an href attribute | 33 | 15703.53 ± 0.8% | 620.76 ± 0.2% | 29.78 ± 0.2% | 17107.55 ± 0.8% | 2254.96 ± 0.5% | 13.53 ± 0.3% | 75.82 ± 0.3% | 15685.50 ± 1.2% | 25.30 | 1.00 | 0.92 | 6.96 |
| literal: a word, second text | 123 | 19486.40 ± 3.0% | 4491.95 ± 0.4% | 31.53 ± 0.3% | 18205.48 ± 2.6% | 7741.97 ± 5.3% | 20.55 ± 0.5% | 71.20 ± 0.4% | 19356.85 ± 2.9% | 4.34 | 1.01 | 1.07 | 2.52 |
| class: two capitalized words | 1331 | 1149.78 ± 0.3% | 614.95 ± 0.1% | 29.88 ± 0.1% | 585.54 ± 0.1% | 40.49 ± 1.9% | 15.03 ± 0.5% | 67.65 ± 0.6% | 1150.50 ± 0.3% | 1.87 | 1.00 | 1.96 | 28.40 |
| class: a word that ends in ing | 3399 | 585.24 ± 0.4% | 585.55 ± 0.4% | 20.01 ± 0.1% | 547.53 ± 0.1% | 29.49 ± 4.3% | 8.32 ± 0.3% | 18.13 ± 0.1% | 586.20 ± 0.1% | 1.00 | 1.00 | 1.07 | 19.84 |
| class: a word in capitals | 2332 | 1527.30 ± 0.2% | 619.80 ± 0.1% | 31.25 ± 0.5% | 572.57 ± 0.0% | 43.43 ± 7.4% | 17.38 ± 0.3% | 83.31 ± 0.4% | 1530.50 ± 0.1% | 2.46 | 1.00 | 2.67 | 35.17 |
| class: a number | 8288 | 2610.76 ± 0.6% | 840.80 ± 0.1% | 30.85 ± 0.4% | 1740.05 ± 0.1% | 41.49 ± 16.1% | 0.56 ± 1.4% | 57.07 ± 0.5% | 2621.00 ± 0.7% | 3.11 | 1.00 | 1.50 | 62.92 |
| class: two capitalized words, second text | 5359 | 529.70 ± 0.1% | 537.56 ± 0.2% | 26.63 ± 0.2% | 485.48 ± 0.2% | 34.19 ± 14.6% | 17.37 ± 0.4% | 63.09 ± 0.2% | 529.37 ± 0.1% | 0.99 | 1.00 | 1.09 | 15.50 |
| other: a word between two words | 6104 | 772.49 ± 0.1% | 607.67 ± 0.1% | 26.53 ± 0.3% | 736.64 ± 0.2% | 108.95 ± 12.5% | 11.50 ± 0.2% | 69.52 ± 0.4% | 769.57 ± 0.3% | 1.27 | 1.00 | 1.05 | 7.09 |
| other: a number before a unit, second text | 1481 | 6108.61 ± 0.4% | 1128.10 ± 0.1% | 29.94 ± 0.2% | 5666.39 ± 0.5% | 40.74 ± 16.1% | 18.50 ± 0.3% | 65.71 ± 0.1% | 6104.96 ± 0.9% | 5.41 | 1.00 | 1.08 | 149.95 |
| other: a heading's start tag | 110 | 13854.77 ± 1.3% | 751.67 ± 0.1% | 30.99 ± 0.1% | 1706.89 ± 0.1% | 1582.61 ± 1.0% | 16.39 ± 0.5% | 87.86 ± 0.7% | 13913.05 ± 0.9% | 18.43 | 1.00 | 8.12 | 8.75 |
| other: a whole word | 217 | 15892.85 ± 3.7% | 613.30 ± 0.3% | 32.13 ± 0.1% | 14687.79 ± 0.4% | 49.38 ± 0.5% | 13.62 ± 0.3% | 55.37 ± 0.3% | 15994.61 ± 0.8% | 25.91 | 0.99 | 1.08 | 321.85 |
| other: a line's first word, second text | 3716 | 2528.06 ± 1.3% | 603.59 ± 0.1% | 34.06 ± 0.2% | 1720.45 ± 0.4% | 62.01 ± 6.8% | refused | refused | 2587.83 ± 0.8% | 4.19 | 0.98 | 1.47 | 40.77 |
| other: fourteen octets before an x | 87 | 21785.62 ± 2.8% | 245.19 ± 0.4% | 7.74 ± 0.2% | 3982.53 ± 1.1% | 10.63 ± 0.2% | differs | 17.82 ± 0.3% | 21575.38 ± 6.5% | 88.85 | 1.01 | 5.47 | 2049.07 |
| other: a Greek word | 21815 | 529.24 ± 0.5% | 419.34 ± 0.1% | 40.07 ± 0.3% | 290.03 ± 0.5% | 44.49 ± 8.9% | differs | refused | 531.32 ± 0.7% | 1.26 | 1.00 | 1.82 | 11.90 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.58 ± 0.1% | 29.57 ± 0.1% | 1.01 ± 0.4% | 19.70 ± 0.3% | 2.77 ± 0.3% | differs | 3.96 ± 0.2% | 29.57 ± 0.1% | 1.00 | 1.00 | 1.50 | 10.69 |
| a UUID | 32895 | 24.41 ± 0.0% | 24.49 ± 0.0% | 0.83 ± 0.2% | 15.14 ± 0.3% | 3.10 ± 0.2% | 0.76 ± 0.3% | 3.62 ± 0.5% | 24.37 ± 0.2% | 1.00 | 1.00 | 1.61 | 7.89 |
| an IPv4 address | 33176 | 39.04 ± 0.2% | 39.09 ± 0.2% | 2.32 ± 0.3% | 28.93 ± 0.2% | 6.67 ± 0.2% | differs | 4.08 ± 0.2% | 39.16 ± 0.2% | 1.00 | 1.00 | 1.35 | 5.85 |
| a date and time | 32954 | 33.83 ± 0.1% | 34.01 ± 0.2% | 1.61 ± 0.3% | 21.11 ± 0.3% | 7.03 ± 0.4% | 1.33 ± 0.1% | 7.11 ± 0.2% | 34.16 ± 0.3% | 0.99 | 0.99 | 1.60 | 4.81 |
| a field path | 32606 | 32.99 ± 0.3% | 32.98 ± 0.1% | 1.11 ± 0.6% | 22.99 ± 0.3% | 3.47 ± 0.3% | differs | 2.87 ± 0.1% | 32.96 ± 0.2% | 1.00 | 1.00 | 1.43 | 9.52 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.46 ± 0.8% | 11.43 ± 0.6% | 11.45 ± 0.7% | 12.12 ± 0.2% | 4.93 ± 1.6% | 1.00 ± 0.6% | none | 11.48 ± 0.2% | 1.00 | 1.00 | 0.95 | 2.33 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 251.09 ± 0.4% | 251.20 ± 0.3% | 294.86 ± 0.3% | 86.17 ± 0.4% | 219.22 ± 1.4% | 503.55 ± 0.9% | 3752.18 ± 2.2% | 251.22 ± 0.2% | 1.00 | 1.00 | 2.91 | 1.15 |
| a UUID | 62 | 179.71 ± 0.1% | 179.72 ± 0.2% | 200.58 ± 0.2% | 46.02 ± 0.9% | 97.68 ± 5.7% | 206.59 ± 2.6% | 4430.02 ± 0.5% | 179.73 ± 0.2% | 1.00 | 1.00 | 3.90 | 1.84 |
| an IPv4 address | 29 | 417.15 ± 0.6% | 417.95 ± 0.5% | 552.97 ± 0.9% | 78.09 ± 1.0% | 129.51 ± 1.7% | 315.61 ± 0.6% | 7559.99 ± 0.6% | 417.89 ± 0.4% | 1.00 | 1.00 | 5.34 | 3.22 |
| a date and time | 56 | 266.48 ± 0.4% | 266.46 ± 0.2% | 315.39 ± 0.2% | 72.71 ± 0.1% | 136.10 ± 2.8% | 353.70 ± 2.3% | 4977.36 ± 0.4% | 266.54 ± 0.3% | 1.00 | 1.00 | 3.66 | 1.96 |
| a field path | 39 | 275.37 ± 0.3% | 275.57 ± 0.3% | 328.62 ± 0.6% | 79.51 ± 1.1% | 201.72 ± 3.4% | 536.63 ± 4.4% | 4760.07 ± 0.1% | 275.22 ± 0.4% | 1.00 | 1.00 | 3.46 | 1.37 |
| literal: a word | 7 | 587.66 ± 0.4% | 633.22 ± 0.2% | 1013.90 ± 0.1% | 516.16 ± 0.2% | 631.58 ± 5.1% | 1008.31 ± 0.2% | 30132.33 ± 0.1% | 587.13 ± 0.4% | 0.93 | 1.00 | 1.14 | 0.93 |
| literal: a word that is not there | 8 | 558.37 ± 0.6% | 605.08 ± 0.5% | 945.89 ± 0.5% | 471.05 ± 0.3% | 597.98 ± 2.8% | 948.02 ± 1.0% | 29105.34 ± 0.2% | 558.36 ± 0.6% | 0.92 | 1.00 | 1.19 | 0.93 |
| literal: one of four words | 26 | 238.37 ± 0.2% | 354.33 ± 0.9% | 453.79 ± 0.6% | 49.78 ± 0.7% | 240.00 ± 2.9% | 387.78 ± 1.3% | 15631.23 ± 0.2% | 238.77 ± 0.3% | 0.67 | 1.00 | 4.79 | 0.99 |
| literal: a word in any case | 11 | 434.57 ± 0.1% | 464.61 ± 0.4% | 639.52 ± 0.4% | 15.55 ± 0.2% | 639.13 ± 1.8% | refused | 23751.04 ± 0.5% | 434.92 ± 0.2% | 0.94 | 1.00 | 27.94 | 0.68 |
| literal: an href attribute | 12 | 302.79 ± 0.4% | 312.33 ± 0.2% | 382.43 ± 0.4% | 45.59 ± 1.3% | 488.57 ± 3.6% | 787.18 ± 0.5% | 21583.05 ± 0.4% | 302.50 ± 0.3% | 0.97 | 1.00 | 6.64 | 0.62 |
| literal: a word, second text | 10 | 506.21 ± 0.5% | 553.17 ± 0.3% | 832.55 ± 0.6% | 398.01 ± 1.1% | 530.79 ± 1.3% | 822.31 ± 0.7% | 27011.65 ± 1.0% | 506.97 ± 0.3% | 0.92 | 1.00 | 1.27 | 0.95 |
| class: two capitalized words | 23 | 422.46 ± 0.7% | 440.93 ± 0.7% | 595.02 ± 0.8% | 101.10 ± 0.3% | 499.60 ± 2.2% | 776.96 ± 1.3% | 6298.68 ± 0.2% | 421.94 ± 0.3% | 0.96 | 1.00 | 4.18 | 0.85 |
| class: a word that ends in ing | 9 | 552.56 ± 0.2% | 609.67 ± 0.3% | 949.62 ± 0.3% | 134.67 ± 1.7% | 749.89 ± 2.4% | 1186.16 ± 0.5% | 15706.12 ± 0.2% | 553.22 ± 0.2% | 0.91 | 1.00 | 4.10 | 0.74 |
| class: a word in capitals | 16 | 517.64 ± 0.3% | 547.95 ± 0.2% | 803.46 ± 0.1% | 137.72 ± 0.7% | 749.03 ± 1.0% | 1101.93 ± 0.7% | 8286.74 ± 0.0% | 517.28 ± 0.3% | 0.94 | 1.00 | 3.76 | 0.69 |
| class: a number | 6 | 674.78 ± 0.5% | 725.05 ± 0.5% | 1239.82 ± 0.1% | 42.36 ± 0.6% | 1399.52 ± 0.8% | 2018.59 ± 1.5% | 22645.13 ± 0.0% | 675.85 ± 0.3% | 0.93 | 1.00 | 15.93 | 0.48 |
| class: two capitalized words, second text | 23 | 421.74 ± 0.3% | 441.07 ± 0.3% | 596.31 ± 0.5% | 104.00 ± 0.7% | 502.22 ± 14.7% | 798.81 ± 1.2% | 6300.23 ± 0.2% | 422.38 ± 0.5% | 0.96 | 1.00 | 4.06 | 0.84 |
| other: a word between two words | 13 | 483.90 ± 0.5% | 501.52 ± 0.3% | 710.94 ± 0.1% | 133.39 ± 1.0% | 502.84 ± 1.3% | 854.42 ± 0.4% | 14577.11 ± 0.2% | 483.96 ± 0.3% | 0.96 | 1.00 | 3.63 | 0.96 |
| other: a number before a unit, second text | 15 | 438.08 ± 0.9% | 477.96 ± 0.4% | 665.99 ± 0.2% | 39.72 ± 0.3% | 631.91 ± 2.4% | 957.36 ± 0.7% | 15059.87 ± 0.5% | 437.55 ± 0.2% | 0.92 | 1.00 | 11.03 | 0.69 |
| other: a heading's start tag | 13 | 320.41 ± 0.9% | 326.20 ± 0.5% | 403.93 ± 0.2% | 44.07 ± 0.1% | 621.83 ± 0.5% | 903.60 ± 0.3% | 17947.63 ± 0.3% | 321.23 ± 0.2% | 0.98 | 1.00 | 7.27 | 0.52 |
| other: a whole word | 11 | 515.79 ± 0.2% | 549.82 ± 0.4% | 814.89 ± 0.4% | 120.58 ± 0.6% | 566.29 ± 0.5% | 857.32 ± 0.3% | 26918.06 ± 0.8% | 515.94 ± 0.3% | 0.94 | 1.00 | 4.28 | 0.91 |
| other: a line's first word, second text | 17 | 516.53 ± 0.7% | 550.03 ± 0.6% | 815.15 ± 0.6% | 129.67 ± 0.2% | 705.76 ± 2.4% | refused | refused | 516.89 ± 0.2% | 0.94 | 1.00 | 3.98 | 0.73 |
| other: fourteen octets before an x | 16 | 104.97 ± 0.5% | 150.93 ± 0.3% | 166.70 ± 0.5% | 15.08 ± 0.4% | 452.20 ± 3.3% | 448.70 ± 1.5% | 12658.24 ± 0.4% | 104.97 ± 0.6% | 0.70 | 1.00 | 6.96 | 0.23 |
| other: a Greek word | 8 | 503.22 ± 0.2% | 633.99 ± 0.3% | 1012.50 ± 0.7% | 59.12 ± 0.2% | 1380.74 ± 1.2% | 1891.67 ± 0.4% | refused | 504.16 ± 0.4% | 0.79 | 1.00 | 8.51 | 0.36 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17333.82 ± 0.3% | not timed | not timed | 16310.89 ± 1.6% | 2153.22 ± 10.2% | not timed | not timed | 17238.33 ± 1.6% | | 1.01 | 1.06 | 8.05 |
| 01-literal/sherlock-casei-en | 522 | 11756.44 ± 2.4% | not timed | not timed | 3590.74 ± 0.2% | 32.45 ± 0.3% | not timed | not timed | 11766.12 ± 1.4% | | 1.00 | 3.27 | 362.31 |
| 01-literal/sherlock-ru | 724 | 17906.63 ± 1.2% | not timed | not timed | 17258.23 ± 1.6% | 1489.71 ± 7.5% | not timed | not timed | 17960.25 ± 0.4% | | 1.00 | 1.04 | 12.02 |
| 01-literal/sherlock-casei-ru | 746 | 6127.64 ± 0.3% | not timed | not timed | 3333.45 ± 0.2% | 31.35 ± 0.3% | not timed | not timed | 6124.00 ± 0.1% | | 1.00 | 1.84 | 195.47 |
| 01-literal/sherlock-zh | 30 | 18506.95 ± 0.6% | not timed | not timed | 18926.24 ± 1.3% | 3003.27 ± 3.9% | not timed | not timed | 18495.72 ± 0.5% | | 1.00 | 0.98 | 6.16 |
| 02-literal-alternate/sherlock-en | 714 | 6107.18 ± 0.8% | not timed | not timed | 3935.97 ± 0.3% | 16.59 ± 0.1% | not timed | not timed | 6097.78 ± 0.3% | | 1.00 | 1.55 | 368.06 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1962.27 ± 0.9% | not timed | not timed | 696.10 ± 0.4% | 11.10 ± 0.2% | not timed | not timed | 1971.44 ± 0.8% | | 1.00 | 2.82 | 176.82 |
| 02-literal-alternate/sherlock-ru | 899 | 5510.49 ± 0.2% | not timed | not timed | 3260.98 ± 0.1% | 22.60 ± 0.1% | not timed | not timed | 5524.21 ± 0.2% | | 1.00 | 1.69 | 243.82 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2046.46 ± 0.8% | not timed | not timed | 1228.23 ± 0.4% | 9.13 ± 0.1% | not timed | not timed | 2046.27 ± 0.5% | | 1.00 | 1.67 | 224.11 |
| 02-literal-alternate/sherlock-zh | 207 | 7332.65 ± 0.2% | not timed | not timed | 4164.49 ± 0.1% | 31.46 ± 0.2% | not timed | not timed | 7330.68 ± 0.4% | | 1.00 | 1.76 | 233.06 |
| 03-date/ascii | 111817 | 131.53 ± 0.8% | not timed | not timed | 96.36 ± 0.1% | 0.20 ± 0.4% | not timed | not timed | 132.89 ± 1.2% | | 0.99 | 1.36 | 649.54 |
| 04-ruff-noqa/real | 84 | 448.18 ± 0.1% | not timed | not timed | 481.97 ± 0.1% | 19.58 ± 1.4% | not timed | not timed | 448.70 ± 0.1% | | 1.00 | 0.93 | 22.89 |
| 04-ruff-noqa/tweaked | 44 | 842.30 ± 0.1% | not timed | not timed | 468.80 ± 0.1% | 364.79 ± 0.6% | not timed | not timed | 842.57 ± 0.2% | | 1.00 | 1.80 | 2.31 |
| 05-lexer-veryl/single | 124800 | 5.91 ± 0.9% | not timed | not timed | 5.35 ± 0.2% | 0.21 ± 3.1% | not timed | not timed | 5.89 ± 3.2% | | 1.00 | 1.11 | 28.79 |
| 06-cloud-flare-redos/original | 107 | 443.93 ± 0.1% | not timed | not timed | 213.43 ± 0.1% | 24.85 ± 0.2% | not timed | not timed | 445.44 ± 0.1% | | 1.00 | 2.08 | 17.87 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.26 ± 0.1% | not timed | not timed | 227.17 ± 0.0% | 26.76 ± 0.3% | not timed | not timed | 446.65 ± 0.2% | | 1.00 | 1.96 | 16.64 |
| 06-cloud-flare-redos/simplified-long | 10000 | 626.72 ± 0.1% | not timed | not timed | 255.88 ± 0.4% | 28.84 ± 0.4% | not timed | not timed | 626.90 ± 0.1% | | 1.00 | 2.45 | 21.73 |
| 07-unicode-character-data/parse-line | 558784 | 239.51 ± 1.2% | not timed | not timed | 183.79 ± 1.5% | 42.30 ± 5.3% | not timed | not timed | 239.72 ± 1.7% | | 1.00 | 1.30 | 5.66 |
| 08-words/all-english | 56691 | 124.57 ± 1.0% | not timed | not timed | 83.17 ± 0.1% | 12.25 ± 7.4% | not timed | not timed | 124.88 ± 0.8% | | 1.00 | 1.50 | 10.17 |
| 08-words/long-english | 839 | 629.09 ± 0.5% | not timed | not timed | 594.83 ± 0.4% | 32.36 ± 0.2% | not timed | not timed | 628.16 ± 0.3% | | 1.00 | 1.06 | 19.44 |
| 09-aws-keys/full | 0 | 1001.59 ± 0.1% | not timed | not timed | 507.27 ± 0.2% | 64.53 ± 0.1% | not timed | not timed | 1001.89 ± 0.1% | | 1.00 | 1.97 | 15.52 |
| 09-aws-keys/quick | 0 | 964.93 ± 0.1% | not timed | not timed | 990.51 ± 0.9% | 418.14 ± 1.1% | not timed | not timed | 966.17 ± 0.1% | | 1.00 | 0.97 | 2.31 |
| 10-bounded-repeat/letters-en | 1833 | 583.67 ± 3.3% | not timed | not timed | 519.04 ± 0.6% | 19.43 ± 0.5% | not timed | not timed | 581.66 ± 2.1% | | 1.00 | 1.12 | 30.04 |
| 10-bounded-repeat/letters-ru | 3475 | 505.92 ± 1.3% | not timed | not timed | 477.71 ± 0.0% | 21.50 ± 12.1% | not timed | not timed | 507.69 ± 1.3% | | 1.00 | 1.06 | 23.53 |
| 10-bounded-repeat/context | 53 | 107.17 ± 2.1% | not timed | not timed | 66.14 ± 0.6% | 19.72 ± 0.2% | not timed | not timed | 106.67 ± 1.8% | | 1.00 | 1.62 | 5.43 |
| 10-bounded-repeat/capitals | 11 | 633.93 ± 8.6% | not timed | not timed | 615.69 ± 0.1% | 36.48 ± 0.1% | not timed | not timed | 634.82 ± 8.5% | | 1.00 | 1.03 | 17.38 |
| 11-unstructured-to-json/extract | 600 | 91.98 ± 0.7% | not timed | not timed | 78.22 ± 0.1% | 48.58 ± 1.0% | not timed | not timed | 92.04 ± 0.6% | | 1.00 | 1.18 | 1.89 |
| 12-dictionary/single | 1 | 558.67 ± 1.7% | not timed | not timed | 562.04 ± 0.1% | 0.41 ± 0.1% | not timed | not timed | 559.33 ± 1.5% | | 1.00 | 0.99 | 1368.69 |
| 14-quadratic/1x | 100 | 22.20 ± 1.7% | not timed | not timed | 10.06 ± 0.2% | 0.98 ± 5.1% | not timed | not timed | 22.11 ± 1.7% | | 1.00 | 2.21 | 22.72 |
| 14-quadratic/2x | 200 | 19.86 ± 0.6% | not timed | not timed | 5.54 ± 0.0% | 0.53 ± 2.2% | not timed | not timed | 19.92 ± 0.5% | | 1.00 | 3.59 | 37.70 |
| 14-quadratic/10x | 1000 | 12.42 ± 0.6% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.9% | not timed | not timed | 12.43 ± 0.7% | | 1.00 | 10.23 | 107.47 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.07 ± 1.1% | not timed | not timed | 0.35 ± 0.7% | 0.54 ± 5.9% | not timed | not timed | 1.07 ± 1.3% | | 0.99 | 3.07 | 1.96 |
| 04-ruff-noqa/compile-real | 1 | 117.36 ± 1.3% | not timed | not timed | 13.80 ± 0.4% | 137.86 ± 3.7% | not timed | not timed | 117.81 ± 0.4% | | 1.00 | 8.51 | 0.85 |
| 05-lexer-veryl/compile-single | 1 | 14.63 ± 1.3% | not timed | not timed | 2.54 ± 3.0% | 6.38 ± 12.2% | not timed | not timed | 14.70 ± 1.8% | | 1.00 | 5.77 | 2.29 |
| 07-unicode-character-data/compile | 1 | 117.00 ± 1.0% | not timed | not timed | 25.98 ± 0.7% | 34.94 ± 3.3% | not timed | not timed | 117.25 ± 1.2% | | 1.00 | 4.50 | 3.35 |
| 09-aws-keys/compile-full | 1 | 55.72 ± 1.4% | not timed | not timed | 8.26 ± 1.2% | 22.96 ± 2.1% | not timed | not timed | 55.58 ± 0.7% | | 1.00 | 6.75 | 2.43 |
| 09-aws-keys/compile-quick | 1 | 195.66 ± 1.2% | not timed | not timed | 46.83 ± 0.4% | 131.96 ± 3.3% | not timed | not timed | 195.84 ± 0.6% | | 1.00 | 4.18 | 1.48 |
| 10-bounded-repeat/compile-context | 1 | 65.13 ± 1.9% | not timed | not timed | 11.08 ± 0.3% | 15.78 ± 2.2% | not timed | not timed | 65.50 ± 1.8% | | 0.99 | 5.88 | 4.13 |
| 10-bounded-repeat/compile-capitals | 1 | 81.28 ± 0.7% | not timed | not timed | 8.16 ± 0.7% | 23.25 ± 2.5% | not timed | not timed | 81.82 ± 1.4% | | 0.99 | 9.97 | 3.50 |
| 11-unstructured-to-json/compile | 1 | 179.80 ± 0.4% | not timed | not timed | 41.22 ± 0.6% | 66.19 ± 4.0% | not timed | not timed | 180.04 ± 0.4% | | 1.00 | 4.36 | 2.72 |
| 12-dictionary/compile-single | 1 | 0.35 ± 3.2% | not timed | not timed | 0.07 ± 2.3% | 0.09 ± 12.5% | not timed | not timed | 0.35 ± 1.7% | | 0.99 | 5.01 | 3.81 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.74 ± 0.7% | not timed | not timed | 6.57 ± 0.4% | 0.53 ± 0.8% | not timed | not timed | 7.75 ± 0.4% | | 1.00 | 1.18 | 14.62 |
| dictionary/search/english-10 | 690 | 433.88 ± 7.1% | not timed | not timed | 166.41 ± 1.2% | 0.00 ± 0.4% | not timed | not timed | 390.92 ± 16.3% | | 1.11 | 2.61 | 157484.22 |
| dictionary/search/english-15 | 15 | 569.56 ± 1.4% | not timed | not timed | 558.74 ± 0.1% | 0.37 ± 0.2% | not timed | not timed | 571.02 ± 1.5% | | 1.00 | 1.02 | 1559.17 |
| folly/awyer-inn-busted | 1 | 21523.39 ± 0.2% | not timed | not timed | 142.85 ± 0.0% | 41.24 ± 5.7% | not timed | not timed | 21507.49 ± 0.1% | | 1.00 | 150.68 | 521.87 |
| folly/literal-never-match-rare | 0 | 21101.63 ± 0.4% | not timed | not timed | 19887.83 ± 0.4% | 40820.37 ± 0.8% | not timed | not timed | 21091.87 ± 0.6% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12840.38 ± 3.8% | not timed | not timed | 19848.16 ± 0.5% | 2185.68 ± 1.0% | not timed | not timed | 12866.13 ± 3.1% | | 1.00 | 0.65 | 5.87 |
| folly/literal-never-match-tricksy | 1 | 8938.93 ± 0.6% | not timed | not timed | 4411.24 ± 0.8% | 3056.19 ± 0.1% | not timed | not timed | 8983.09 ± 0.5% | | 1.00 | 2.03 | 2.92 |
| grep/every-line | 239963 | 1303.85 ± 0.7% | not timed | not timed | 957.34 ± 0.6% | 373.88 ± 18.1% | not timed | not timed | 1309.07 ± 0.6% | | 1.00 | 1.36 | 3.49 |
| grep/long-words-ascii | 5073 | 526.60 ± 0.1% | not timed | not timed | 467.30 ± 0.2% | 46.06 ± 8.0% | not timed | not timed | 526.05 ± 0.4% | | 1.00 | 1.13 | 11.43 |
| imported/leipzig/twain | 811 | 18986.84 ± 5.3% | not timed | not timed | 19562.78 ± 2.2% | 11886.90 ± 10.7% | not timed | not timed | 18933.58 ± 1.0% | | 1.00 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9646.42 ± 1.9% | not timed | not timed | 4249.76 ± 0.2% | 38.02 ± 1.6% | not timed | not timed | 9708.43 ± 1.3% | | 0.99 | 2.27 | 253.69 |
| imported/leipzig/shing | 1540 | 14352.64 ± 3.8% | not timed | not timed | 13495.37 ± 0.9% | 33.48 ± 0.2% | not timed | not timed | 14441.28 ± 4.6% | | 0.99 | 1.06 | 428.68 |
| imported/leipzig/huck-saw | 262 | 8286.54 ± 3.0% | not timed | not timed | 5597.79 ± 0.3% | 31.73 ± 0.2% | not timed | not timed | 8456.43 ± 4.1% | | 0.98 | 1.48 | 261.14 |
| imported/leipzig/word-ending-nn | 262 | 602.63 ± 0.3% | not timed | not timed | 615.43 ± 0.2% | 24.72 ± 0.3% | not timed | not timed | 601.82 ± 0.3% | | 1.00 | 0.98 | 24.37 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10131.39 ± 0.9% | not timed | not timed | 4511.48 ± 0.9% | 11.48 ± 0.1% | not timed | not timed | 10199.50 ± 3.9% | | 0.99 | 2.25 | 882.46 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7837.66 ± 1.9% | not timed | not timed | 5482.75 ± 0.8% | 16.88 ± 0.0% | not timed | not timed | 7850.88 ± 1.6% | | 1.00 | 1.43 | 464.28 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4128.80 ± 1.1% | not timed | not timed | 414.90 ± 0.5% | 11.08 ± 0.1% | not timed | not timed | 4147.84 ± 3.7% | | 1.00 | 9.95 | 372.48 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7152.49 ± 4.0% | not timed | not timed | 615.04 ± 0.1% | 11.09 ± 0.0% | not timed | not timed | 7215.97 ± 2.4% | | 0.99 | 11.63 | 645.00 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7042.35 ± 4.6% | not timed | not timed | 615.38 ± 0.1% | 9.47 ± 0.1% | not timed | not timed | 7105.99 ± 4.0% | | 0.99 | 11.44 | 743.46 |
| imported/leipzig/tom-river | 2 | 6489.23 ± 2.2% | not timed | not timed | 5137.67 ± 0.6% | 30.92 ± 0.1% | not timed | not timed | 6558.71 ± 2.6% | | 0.99 | 1.26 | 209.87 |
| imported/leipzig/ing | 78424 | 601.56 ± 0.6% | not timed | not timed | 571.43 ± 0.0% | 28.05 ± 3.1% | not timed | not timed | 601.51 ± 0.7% | | 1.00 | 1.05 | 21.45 |
| imported/leipzig/ing-whitespace | 55248 | 1890.31 ± 1.0% | not timed | not timed | 2064.67 ± 1.4% | 20.56 ± 3.0% | not timed | not timed | 1893.38 ± 0.4% | | 1.00 | 0.92 | 91.92 |
| imported/leipzig/awyer-inn | 209 | 6327.28 ± 3.0% | not timed | not timed | 4279.78 ± 0.4% | 22.51 ± 0.0% | not timed | not timed | 6369.88 ± 0.4% | | 0.99 | 1.48 | 281.05 |
| imported/leipzig/quotes-bounded | 8886 | 2386.99 ± 1.0% | not timed | not timed | 2989.99 ± 2.0% | 38.18 ± 0.3% | not timed | not timed | 2375.09 ± 1.5% | | 1.01 | 0.80 | 62.53 |
| imported/leipzig/non-ascii-alternate | 2 | 12924.99 ± 1.3% | not timed | not timed | 5651.21 ± 0.4% | 50.39 ± 0.2% | not timed | not timed | 13001.20 ± 1.5% | | 0.99 | 2.29 | 256.49 |
| imported/leipzig/math-symbols | 69 | 2113.85 ± 0.6% | not timed | not timed | 614.41 ± 0.1% | 36.36 ± 0.3% | not timed | not timed | 2113.66 ± 0.2% | | 1.00 | 3.44 | 58.13 |
| imported/leipzig/bounded-strings-ending-z | 0 | 594.52 ± 0.1% | not timed | not timed | 614.60 ± 0.1% | 22.51 ± 0.1% | not timed | not timed | 594.22 ± 0.1% | | 1.00 | 0.97 | 26.41 |
| imported/lh3lh3-reb/uri | 17549 | 895.12 ± 0.3% | not timed | not timed | 1071.80 ± 0.2% | 28.22 ± 2.1% | not timed | not timed | 894.98 ± 0.1% | | 1.00 | 0.84 | 31.72 |
| imported/lh3lh3-reb/email | 15057 | 1318.46 ± 0.1% | not timed | not timed | 1159.17 ± 0.3% | 30.86 ± 2.4% | not timed | not timed | 1317.54 ± 0.1% | | 1.00 | 1.14 | 42.72 |
| imported/lh3lh3-reb/date | 668 | 1093.80 ± 0.2% | not timed | not timed | 1040.17 ± 0.2% | 51.46 ± 4.0% | not timed | not timed | 1093.50 ± 0.3% | | 1.00 | 1.05 | 21.26 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 655.55 ± 0.1% | not timed | not timed | 422.88 ± 0.3% | 15.81 ± 1.3% | not timed | not timed | 655.04 ± 0.1% | | 1.00 | 1.55 | 41.47 |
| imported/mariomka/email | 92 | 23445.53 ± 1.6% | not timed | not timed | 29484.73 ± 0.4% | 32.67 ± 0.2% | not timed | not timed | 23430.33 ± 1.0% | | 1.00 | 0.80 | 717.62 |
| imported/mariomka/uri | 5301 | 5540.25 ± 1.0% | not timed | not timed | 6093.61 ± 0.4% | 32.69 ± 0.2% | not timed | not timed | 5597.29 ± 0.8% | | 0.99 | 0.91 | 169.48 |
| imported/mariomka/ip | 5 | 2564.18 ± 2.9% | not timed | not timed | 2953.62 ± 0.4% | 20.98 ± 0.3% | not timed | not timed | 2569.14 ± 3.4% | | 1.00 | 0.87 | 122.20 |
| imported/rsc/no-exponential | 0 | 605.02 ± 0.1% | not timed | not timed | 319.43 ± 0.1% | 23.85 ± 0.1% | not timed | not timed | 602.12 ± 0.0% | | 1.00 | 1.89 | 25.36 |
| imported/rsc/literal | 1 | 2415.22 ± 2.6% | not timed | not timed | 1517.26 ± 1.8% | 184.45 ± 21.2% | not timed | not timed | 2413.89 ± 3.3% | | 1.00 | 1.59 | 13.09 |
| imported/rsc/not-literal | 2 | 882.52 ± 0.2% | not timed | not timed | 727.24 ± 0.9% | 46.38 ± 2.5% | not timed | not timed | 877.23 ± 10.4% | | 1.01 | 1.21 | 19.03 |
| imported/rsc/match-class | 1 | 1727.34 ± 0.6% | not timed | not timed | 1601.01 ± 0.3% | 58.53 ± 33.6% | not timed | not timed | 1725.12 ± 2.8% | | 1.00 | 1.08 | 29.51 |
| imported/rsc/match-class-in-range | 1 | 1722.10 ± 0.4% | not timed | not timed | 2203.78 ± 1.6% | 59.91 ± 7.4% | not timed | not timed | 1722.04 ± 2.9% | | 1.00 | 0.78 | 28.74 |
| imported/rsc/match-class-unicode | 1 | 563.23 ± 0.3% | not timed | not timed | 513.59 ± 0.1% | 72.74 ± 0.4% | not timed | not timed | 563.00 ± 0.1% | | 1.00 | 1.10 | 7.74 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1447.76 ± 0.1% | not timed | not timed | 948.74 ± 0.1% | 228.96 ± 0.6% | not timed | not timed | 1449.13 ± 0.1% | | 1.00 | 1.53 | 6.32 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21713.88 ± 0.3% | not timed | not timed | 14405.37 ± 0.0% | 3431.38 ± 0.6% | not timed | not timed | 21717.02 ± 0.5% | | 1.00 | 1.51 | 6.33 |
| imported/rsc/anchored-literal-short-match | 4 | 718.78 ± 2.2% | not timed | not timed | 478.61 ± 0.2% | 83.66 ± 6.9% | not timed | not timed | 718.01 ± 4.8% | | 1.00 | 1.50 | 8.59 |
| imported/rsc/anchored-literal-long-match | 4 | 10652.49 ± 8.5% | not timed | not timed | 7277.89 ± 0.2% | 1259.72 ± 4.9% | not timed | not timed | 10779.77 ± 2.0% | | 0.99 | 1.46 | 8.46 |
| imported/rsc/one-pass-short | 17 | 417.45 ± 1.4% | not timed | not timed | 214.51 ± 0.1% | 32.08 ± 11.8% | not timed | not timed | 421.06 ± 6.9% | | 0.99 | 1.95 | 13.01 |
| imported/rsc/one-pass-short-not | 17 | 279.27 ± 7.2% | not timed | not timed | 225.17 ± 0.1% | 30.52 ± 9.8% | not timed | not timed | 279.98 ± 2.4% | | 1.00 | 1.24 | 9.15 |
| imported/rsc/one-pass-long-prefix | 26 | 381.88 ± 7.5% | not timed | not timed | 274.98 ± 0.0% | 95.75 ± 14.6% | not timed | not timed | 384.51 ± 2.0% | | 0.99 | 1.39 | 3.99 |
| imported/rsc/one-pass-long-prefix-not | 26 | 384.21 ± 2.0% | not timed | not timed | 282.33 ± 0.2% | 65.97 ± 20.0% | not timed | not timed | 386.82 ± 2.4% | | 0.99 | 1.36 | 5.82 |
| imported/rsc/long-needle1 | 31 | 21929.89 ± 0.2% | not timed | not timed | 20172.12 ± 0.0% | 3.71 ± 0.1% | not timed | not timed | 21972.81 ± 0.2% | | 1.00 | 1.09 | 5909.36 |
| imported/rsc/long-needle2 | 31 | 22075.32 ± 0.1% | not timed | not timed | 216.06 ± 0.2% | 3.72 ± 0.2% | not timed | not timed | 22090.46 ± 0.1% | | 1.00 | 102.17 | 5941.49 |
| imported/rsc/easy0-32 | 26 | 1390.01 ± 0.2% | not timed | not timed | 1578.65 ± 1.4% | 147.67 ± 19.9% | not timed | not timed | 1388.34 ± 2.1% | | 1.00 | 0.88 | 9.41 |
| imported/rsc/easy0-1k | 26 | 12894.74 ± 1.9% | not timed | not timed | 12504.02 ± 0.4% | 2284.64 ± 15.8% | not timed | not timed | 12873.72 ± 0.1% | | 1.00 | 1.03 | 5.64 |
| imported/rsc/easy0-32k | 26 | 22696.93 ± 0.1% | not timed | not timed | 20380.76 ± 0.1% | 18766.32 ± 0.1% | not timed | not timed | 22707.26 ± 0.1% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21278.11 ± 1.4% | not timed | not timed | 19581.51 ± 1.7% | 36787.37 ± 5.4% | not timed | not timed | 21279.27 ± 1.9% | | 1.00 | 1.09 | 0.58 |
| imported/rsc/easy1-32 | 19 | 800.17 ± 2.5% | not timed | not timed | 633.39 ± 0.4% | 115.65 ± 18.5% | not timed | not timed | 796.82 ± 2.1% | | 1.00 | 1.26 | 6.92 |
| imported/rsc/easy1-1k | 19 | 16427.71 ± 2.4% | not timed | not timed | 13018.43 ± 0.3% | 2472.67 ± 17.3% | not timed | not timed | 16381.21 ± 0.6% | | 1.00 | 1.26 | 6.64 |
| imported/rsc/easy1-32k | 19 | 514892.56 ± 0.1% | not timed | not timed | 410184.77 ± 0.1% | 20481.38 ± 24.0% | not timed | not timed | 512375.65 ± 2.3% | | 1.00 | 1.26 | 25.14 |
| imported/rsc/easy1-1mb | 19 | 16540555.79 ± 0.1% | not timed | not timed | 12982912.14 ± 0.1% | 39385.26 ± 3.0% | not timed | not timed | 16541224.41 ± 0.2% | | 1.00 | 1.27 | 419.97 |
| imported/rsc/medium-32 | 27 | 776.58 ± 1.5% | not timed | not timed | 643.12 ± 0.2% | 70.12 ± 13.4% | not timed | not timed | 775.13 ± 0.6% | | 1.00 | 1.21 | 11.07 |
| imported/rsc/medium-1k | 27 | 13870.99 ± 0.5% | not timed | not timed | 11374.70 ± 1.0% | 72.14 ± 0.1% | not timed | not timed | 13843.68 ± 0.3% | | 1.00 | 1.22 | 192.29 |
| imported/rsc/medium-32k | 27 | 430095.22 ± 0.4% | not timed | not timed | 354709.43 ± 0.3% | 48.63 ± 0.3% | not timed | not timed | 429687.07 ± 1.1% | | 1.00 | 1.21 | 8844.09 |
| imported/rsc/medium-1mb | 27 | 13833287.93 ± 0.3% | not timed | not timed | 11373243.19 ± 0.4% | 48.52 ± 0.3% | not timed | not timed | 13899644.59 ± 0.1% | | 1.00 | 1.22 | 285132.86 |
| imported/rsc/hard-32 | 58 | 418.81 ± 2.1% | not timed | not timed | 368.61 ± 0.0% | 49.62 ± 9.3% | not timed | not timed | 422.44 ± 0.3% | | 0.99 | 1.14 | 8.44 |
| imported/rsc/hard-1k | 27 | 13550.05 ± 0.2% | not timed | not timed | 11605.10 ± 0.2% | 40.64 ± 0.1% | not timed | not timed | 13518.87 ± 0.1% | | 1.00 | 1.17 | 333.39 |
| imported/rsc/hard-32k | 27 | 419563.34 ± 0.5% | not timed | not timed | 366389.84 ± 0.2% | 29.35 ± 0.1% | not timed | not timed | 421960.21 ± 0.1% | | 0.99 | 1.15 | 14294.26 |
| imported/rsc/hard-1mb | 51 | 8349552.67 ± 0.2% | not timed | not timed | 7249208.80 ± 0.2% | 29.40 ± 0.1% | not timed | not timed | 8344424.41 ± 0.3% | | 1.00 | 1.15 | 284046.58 |
| imported/rsc/reallyhard0-32 | 58 | 270.48 ± 2.5% | not timed | not timed | 224.97 ± 0.3% | 49.55 ± 9.2% | not timed | not timed | 269.33 ± 0.1% | | 1.00 | 1.20 | 5.46 |
| imported/rsc/reallyhard0-1k | 27 | 593.94 ± 0.1% | not timed | not timed | 584.89 ± 0.1% | 40.86 ± 0.1% | not timed | not timed | 591.32 ± 0.3% | | 1.00 | 1.02 | 14.54 |
| imported/rsc/reallyhard0-32k | 27 | 612.66 ± 0.1% | not timed | not timed | 617.48 ± 0.1% | 29.40 ± 0.3% | not timed | not timed | 611.59 ± 0.2% | | 1.00 | 0.99 | 20.84 |
| imported/rsc/reallyhard0-1mb | 51 | 589.92 ± 0.5% | not timed | not timed | 617.83 ± 0.2% | 29.40 ± 0.2% | not timed | not timed | 591.14 ± 0.3% | | 1.00 | 0.95 | 20.07 |
| imported/rsc/reallyreallyhard0-32 | 47 | 293.92 ± 2.3% | not timed | not timed | 195.10 ± 0.6% | 60.54 ± 15.7% | not timed | not timed | 294.17 ± 2.3% | | 1.00 | 1.51 | 4.85 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6869.10 ± 0.1% | not timed | not timed | 5995.22 ± 0.2% | 33.99 ± 2.2% | not timed | not timed | 6877.22 ± 0.2% | | 1.00 | 1.15 | 202.11 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21745.71 ± 0.1% | not timed | not timed | 19267.75 ± 0.1% | 24.84 ± 0.5% | not timed | not timed | 21782.18 ± 0.1% | | 1.00 | 1.13 | 875.30 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21345.82 ± 1.0% | not timed | not timed | 19662.76 ± 1.3% | 24.69 ± 1.0% | not timed | not timed | 21331.63 ± 1.7% | | 1.00 | 1.09 | 864.68 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 289.30 ± 2.0% | not timed | not timed | 212.74 ± 0.3% | 60.83 ± 12.0% | not timed | not timed | 288.79 ± 1.9% | | 1.00 | 1.36 | 4.76 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5875.00 ± 0.0% | not timed | not timed | 6205.26 ± 0.1% | 34.54 ± 1.0% | not timed | not timed | 5878.46 ± 0.2% | | 1.00 | 0.95 | 170.10 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21083.53 ± 0.0% | not timed | not timed | 19262.83 ± 0.1% | 25.13 ± 0.3% | not timed | not timed | 21047.83 ± 0.0% | | 1.00 | 1.09 | 839.13 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21402.08 ± 2.4% | not timed | not timed | 19323.76 ± 2.6% | 25.22 ± 0.4% | not timed | not timed | 21266.35 ± 2.5% | | 1.01 | 1.11 | 848.45 |
| imported/sherlock/name-sherlock | 776 | 19931.37 ± 2.3% | not timed | not timed | 18849.16 ± 0.1% | 10118.64 ± 28.9% | not timed | not timed | 19972.17 ± 1.9% | | 1.00 | 1.06 | 1.97 |
| imported/sherlock/name-holmes | 2766 | 14676.77 ± 1.5% | not timed | not timed | 15763.25 ± 0.4% | 3175.97 ± 13.0% | not timed | not timed | 14858.28 ± 1.5% | | 0.99 | 0.93 | 4.62 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19939.15 ± 2.0% | not timed | not timed | 18784.62 ± 0.2% | 8105.33 ± 24.9% | not timed | not timed | 19961.65 ± 2.7% | | 1.00 | 1.06 | 2.46 |
| imported/sherlock/name-sherlock-casei | 816 | 15540.89 ± 0.1% | not timed | not timed | 4021.60 ± 0.1% | 32.44 ± 6.1% | not timed | not timed | 15544.28 ± 0.1% | | 1.00 | 3.86 | 479.13 |
| imported/sherlock/name-holmes-casei | 2802 | 9266.75 ± 7.1% | not timed | not timed | 3321.92 ± 0.2% | 37.45 ± 0.5% | not timed | not timed | 9260.92 ± 2.6% | | 1.00 | 2.79 | 247.44 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12313.41 ± 0.6% | not timed | not timed | 3959.47 ± 0.1% | 32.48 ± 0.2% | not timed | not timed | 12330.51 ± 0.1% | | 1.00 | 3.11 | 379.15 |
| imported/sherlock/name-whitespace | 1461 | 15332.49 ± 6.8% | not timed | not timed | 14742.22 ± 0.2% | 6915.75 ± 21.9% | not timed | not timed | 15373.96 ± 1.6% | | 1.00 | 1.04 | 2.22 |
| imported/sherlock/name-alt1 | 1142 | 11645.57 ± 0.3% | not timed | not timed | 16736.45 ± 1.2% | 4126.09 ± 25.6% | not timed | not timed | 11658.07 ± 2.9% | | 1.00 | 0.70 | 2.82 |
| imported/sherlock/name-alt2 | 3542 | 8855.13 ± 0.8% | not timed | not timed | 3834.62 ± 0.1% | 31.21 ± 0.2% | not timed | not timed | 8859.85 ± 0.3% | | 1.00 | 2.31 | 283.73 |
| imported/sherlock/name-alt3 | 4507 | 5514.91 ± 0.5% | not timed | not timed | 3632.33 ± 0.1% | 9.92 ± 4.9% | not timed | not timed | 5519.92 ± 0.6% | | 1.00 | 1.52 | 556.09 |
| imported/sherlock/name-alt3-casei | 4593 | 1521.47 ± 1.6% | not timed | not timed | 285.25 ± 0.4% | 6.42 ± 0.1% | not timed | not timed | 1523.59 ± 1.4% | | 1.00 | 5.33 | 237.11 |
| imported/sherlock/name-alt4 | 3686 | 6335.24 ± 0.2% | not timed | not timed | 3789.27 ± 0.1% | 31.17 ± 0.2% | not timed | not timed | 6335.42 ± 0.1% | | 1.00 | 1.67 | 203.24 |
| imported/sherlock/name-alt4-casei | 4254 | 2757.87 ± 2.5% | not timed | not timed | 2584.11 ± 0.1% | 19.79 ± 0.4% | not timed | not timed | 2766.56 ± 0.8% | | 1.00 | 1.07 | 139.37 |
| imported/sherlock/name-alt5 | 4028 | 6345.52 ± 0.2% | not timed | not timed | 3748.80 ± 0.3% | 21.67 ± 0.1% | not timed | not timed | 6348.16 ± 0.2% | | 1.00 | 1.69 | 292.83 |
| imported/sherlock/name-alt5-casei | 4104 | 3364.40 ± 1.7% | not timed | not timed | 2236.74 ± 0.1% | 14.33 ± 0.1% | not timed | not timed | 3362.49 ± 1.0% | | 1.00 | 1.50 | 234.71 |
| imported/sherlock/no-match-uncommon | 0 | 22034.29 ± 0.3% | not timed | not timed | 19936.78 ± 0.8% | 38197.42 ± 0.2% | not timed | not timed | 22039.21 ± 0.1% | | 1.00 | 1.11 | 0.58 |
| imported/sherlock/no-match-common | 0 | 19852.40 ± 0.2% | not timed | not timed | 19953.94 ± 0.2% | 1281.12 ± 0.2% | not timed | not timed | 19853.41 ± 0.1% | | 1.00 | 0.99 | 15.50 |
| imported/sherlock/no-match-really-common | 0 | 15391.25 ± 0.1% | not timed | not timed | 19020.69 ± 1.0% | 1296.65 ± 0.1% | not timed | not timed | 15407.62 ± 0.2% | | 1.00 | 0.81 | 11.87 |
| imported/sherlock/the-lower | 21654 | 2212.81 ± 1.0% | not timed | not timed | 2325.94 ± 0.2% | 235.38 ± 14.3% | not timed | not timed | 2219.18 ± 3.5% | | 1.00 | 0.95 | 9.40 |
| imported/sherlock/the-upper | 2223 | 12300.52 ± 9.2% | not timed | not timed | 13715.36 ± 1.5% | 2769.89 ± 21.8% | not timed | not timed | 12312.36 ± 2.1% | | 1.00 | 0.90 | 4.44 |
| imported/sherlock/the-casei | 23961 | 1932.45 ± 0.3% | not timed | not timed | 1320.75 ± 0.4% | 34.28 ± 37.5% | not timed | not timed | 1933.58 ± 1.3% | | 1.00 | 1.46 | 56.38 |
| imported/sherlock/everything-greedy | 581881 | 280.20 ± 0.8% | not timed | not timed | 165.18 ± 0.1% | 28.78 ± 21.9% | not timed | not timed | 279.17 ± 0.7% | | 1.00 | 1.70 | 9.74 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.25 ± 0.2% | not timed | not timed | 211.58 ± 0.3% | 33.03 ± 0.1% | not timed | not timed | 493.19 ± 0.1% | | 1.00 | 2.33 | 14.90 |
| imported/sherlock/letters | 447175 | 60.95 ± 0.9% | not timed | not timed | 33.10 ± 0.1% | 6.43 ± 31.3% | not timed | not timed | 60.94 ± 0.5% | | 1.00 | 1.84 | 9.48 |
| imported/sherlock/letters-upper | 14180 | 452.48 ± 2.6% | not timed | not timed | 372.22 ± 0.1% | 29.58 ± 22.8% | not timed | not timed | 452.88 ± 0.2% | | 1.00 | 1.22 | 15.30 |
| imported/sherlock/letters-lower | 432995 | 62.09 ± 1.0% | not timed | not timed | 34.02 ± 0.1% | 5.30 ± 36.0% | not timed | not timed | 62.16 ± 1.0% | | 1.00 | 1.83 | 11.72 |
| imported/sherlock/words | 447639 | 110.80 ± 0.7% | not timed | not timed | 83.33 ± 0.6% | 15.35 ± 34.3% | not timed | not timed | 111.28 ± 0.7% | | 1.00 | 1.33 | 7.22 |
| imported/sherlock/before-holmes | 4073 | 10178.84 ± 0.5% | not timed | not timed | 8521.70 ± 0.4% | 23.75 ± 1.2% | not timed | not timed | 10182.60 ± 0.6% | | 1.00 | 1.19 | 428.58 |
| imported/sherlock/before-after-holmes | 2593 | 9686.34 ± 0.9% | not timed | not timed | 9625.77 ± 0.3% | 23.80 ± 1.6% | not timed | not timed | 9756.22 ± 0.4% | | 0.99 | 1.01 | 407.04 |
| imported/sherlock/holmes-cochar-watson | 150 | 5247.70 ± 0.2% | not timed | not timed | 3433.17 ± 0.1% | 31.06 ± 0.1% | not timed | not timed | 5240.28 ± 0.1% | | 1.00 | 1.53 | 168.97 |
| imported/sherlock/holmes-coword-watson | 14309 | 1239.15 ± 0.3% | not timed | not timed | 1124.16 ± 0.1% | 6.79 ± 0.2% | not timed | not timed | 1241.12 ± 0.7% | | 1.00 | 1.10 | 182.55 |
| imported/sherlock/quotes | 14437 | 1485.44 ± 1.2% | not timed | not timed | 1756.21 ± 0.6% | 35.13 ± 0.2% | not timed | not timed | 1493.18 ± 1.2% | | 0.99 | 0.85 | 42.28 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17479.93 ± 0.1% | not timed | not timed | 16237.75 ± 0.1% | 36.71 ± 0.1% | not timed | not timed | 17480.98 ± 0.1% | | 1.00 | 1.08 | 476.16 |
| imported/sherlock/word-ending-n | 35297 | 480.11 ± 3.6% | not timed | not timed | 409.87 ± 0.1% | 23.33 ± 20.4% | not timed | not timed | 480.64 ± 0.1% | | 1.00 | 1.17 | 20.58 |
| imported/sherlock/repeated-class-negation | 2130 | 12581.95 ± 1.0% | not timed | not timed | 11057.75 ± 0.6% | 11.55 ± 0.2% | not timed | not timed | 12561.37 ± 0.4% | | 1.00 | 1.14 | 1089.33 |
| imported/sherlock/ing-suffix | 20547 | 569.18 ± 0.3% | not timed | not timed | 518.04 ± 0.1% | 28.75 ± 0.2% | not timed | not timed | 569.72 ± 0.6% | | 1.00 | 1.10 | 19.80 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1641.57 ± 0.3% | not timed | not timed | 2101.02 ± 0.3% | 20.52 ± 0.3% | not timed | not timed | 1633.47 ± 0.3% | | 1.00 | 0.78 | 80.00 |
| opt/accelerate/whole-line | 239963 | 459.17 ± 0.1% | not timed | not timed | 373.19 ± 0.5% | 91.67 ± 16.4% | not timed | not timed | 457.52 ± 0.4% | | 1.00 | 1.23 | 5.01 |
| opt/accelerate/non-dna | 16745 | 420.57 ± 0.8% | not timed | not timed | 400.37 ± 0.1% | 29.57 ± 20.3% | not timed | not timed | 420.37 ± 0.7% | | 1.00 | 1.05 | 14.22 |
| opt/backtrack/words-english | 40536 | 133.50 ± 0.2% | not timed | not timed | 96.60 ± 0.1% | 19.92 ± 6.9% | not timed | not timed | 133.52 ± 7.8% | | 1.00 | 1.38 | 6.70 |
| opt/fixed-length/too-small-ascii | 0 | 1343.92 ± 0.8% | not timed | not timed | 709.13 ± 0.5% | 79.70 ± 0.5% | not timed | not timed | 1344.40 ± 0.5% | | 1.00 | 1.90 | 16.86 |
| opt/fixed-length/too-big-ascii | 0 | 10488.67 ± 3.8% | not timed | not timed | 5684.05 ± 2.5% | 126.51 ± 0.4% | not timed | not timed | 10663.31 ± 2.4% | | 0.98 | 1.85 | 82.91 |
| opt/fixed-length/go33484-1 | 0 | 2035821.89 ± 1.2% | not timed | not timed | 1092258.43 ± 1.1% | 61734.36 ± 0.2% | not timed | not timed | 2032162.91 ± 1.2% | | 1.00 | 1.86 | 32.98 |
| opt/fixed-length/go33484-2 | 0 | 2021344.86 ± 1.6% | not timed | not timed | 1084997.67 ± 1.9% | 32008.81 ± 1.7% | not timed | not timed | 2027446.72 ± 0.6% | | 1.00 | 1.86 | 63.15 |
| opt/fixed-length/go33484-3 | 0 | 202031.08 ± 1.8% | not timed | not timed | 108798.23 ± 0.7% | 770.56 ± 0.5% | not timed | not timed | 201441.20 ± 0.4% | | 1.00 | 1.86 | 262.19 |
| opt/literal-alt/one-pattern | 1 | 561.08 ± 3.4% | not timed | not timed | 542.21 ± 0.1% | 0.40 ± 0.3% | not timed | not timed | 561.32 ± 1.6% | | 1.00 | 1.03 | 1405.21 |
| opt/onepass/fn-predicate | 916 | 375.14 ± 0.7% | not timed | not timed | 342.38 ± 0.1% | 199.16 ± 15.7% | not timed | not timed | 376.29 ± 0.4% | | 1.00 | 1.10 | 1.88 |
| opt/onepass/first-three-words-english | 35128 | 184.89 ± 1.2% | not timed | not timed | 199.10 ± 0.3% | 76.75 ± 15.1% | not timed | not timed | 184.85 ± 1.8% | | 1.00 | 0.93 | 2.41 |
| opt/prefilter/literal-english | 1 | 19480.83 ± 0.4% | not timed | not timed | 19728.81 ± 0.4% | 17521.62 ± 0.7% | not timed | not timed | 19480.12 ± 0.7% | | 1.00 | 0.99 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13504.22 ± 0.1% | not timed | not timed | 4319.10 ± 0.1% | 32.69 ± 0.3% | not timed | not timed | 13512.82 ± 0.3% | | 1.00 | 3.13 | 413.10 |
| opt/prefilter/literal-russian | 1 | 21522.08 ± 0.2% | not timed | not timed | 20039.03 ± 0.3% | 3330.94 ± 0.1% | not timed | not timed | 21515.16 ± 0.3% | | 1.00 | 1.07 | 6.46 |
| opt/prefilter/literal-casei-russian | 1 | 8581.11 ± 0.5% | not timed | not timed | 3885.10 ± 0.2% | 31.71 ± 0.2% | not timed | not timed | 8581.57 ± 0.3% | | 1.00 | 2.21 | 270.58 |
| opt/prefilter/rust-functions | 948 | 6680.41 ± 3.2% | not timed | not timed | 8842.62 ± 4.5% | 1855.95 ± 1.5% | not timed | not timed | 6785.63 ± 3.1% | | 0.98 | 0.76 | 3.60 |
| opt/reverse-anchored/word-end | 1 | 29251198.97 ± 0.1% | not timed | not timed | 21532293.70 ± 0.2% | 50.06 ± 0.2% | not timed | not timed | 29286418.02 ± 0.0% | | 1.00 | 1.36 | 584380.27 |
| opt/reverse-inner/holmes | 2593 | 9696.64 ± 1.1% | not timed | not timed | 9555.65 ± 0.3% | 24.08 ± 0.8% | not timed | not timed | 9754.79 ± 0.6% | | 0.99 | 1.01 | 402.67 |
| opt/reverse-inner/email | 47 | 35666.57 ± 2.4% | not timed | not timed | 44702.95 ± 1.8% | 32.30 ± 0.0% | not timed | not timed | 36001.51 ± 3.4% | | 0.99 | 0.80 | 1104.16 |
| opt/reverse-inner/factored-prefix | 3542 | 607.27 ± 0.1% | not timed | not timed | 595.25 ± 0.1% | 12.37 ± 0.2% | not timed | not timed | 606.42 ± 0.2% | | 1.00 | 1.02 | 49.10 |
| opt/reverse-inner/no-quadratic-backward | 0 | 21167.39 ± 0.2% | not timed | not timed | 613.22 ± 0.0% | 74.97 ± 0.1% | not timed | not timed | 21207.06 ± 0.2% | | 1.00 | 34.52 | 282.35 |
| opt/reverse-inner/no-quadratic-forward | 0 | 609.47 ± 6.1% | not timed | not timed | 287.86 ± 0.2% | 24.88 ± 0.0% | not timed | not timed | 688.34 ± 1.4% | | 0.89 | 2.12 | 24.49 |
| opt/reverse-suffix/holmes | 4073 | 10187.52 ± 0.5% | not timed | not timed | 8518.03 ± 0.4% | 23.84 ± 0.7% | not timed | not timed | 10196.51 ± 0.4% | | 1.00 | 1.20 | 427.28 |
| opt/reverse-suffix/no-quadratic | 0 | 20798.23 ± 0.5% | not timed | not timed | 618.78 ± 0.3% | 75.03 ± 0.1% | not timed | not timed | 20784.92 ± 0.2% | | 1.00 | 33.61 | 277.19 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 156.86 ± 8.4% | not timed | not timed | 131.03 ± 0.1% | 13.39 ± 14.8% | not timed | not timed | 159.33 ± 2.4% | | 0.98 | 1.20 | 11.72 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 159.35 ± 11.6% | not timed | not timed | 130.32 ± 0.2% | 13.38 ± 13.1% | not timed | not timed | 159.07 ± 3.4% | | 1.00 | 1.22 | 11.91 |
| reported/i1095-word-repetition/unicode-search | 512 | 206.18 ± 22.5% | not timed | not timed | 0.56 ± 0.1% | 112.66 ± 1.3% | not timed | not timed | 208.77 ± 25.2% | | 0.99 | 371.38 | 1.83 |
| reported/i1095-word-repetition/ascii-search | 256 | 323.28 ± 0.2% | not timed | not timed | 293.14 ± 0.2% | 103.54 ± 0.1% | not timed | not timed | 323.68 ± 0.3% | | 1.00 | 1.10 | 3.12 |
| reported/i13-subset-regex/original-ascii | 4094 | 10121.03 ± 2.5% | not timed | not timed | 4497.63 ± 1.7% | 11.49 ± 0.1% | not timed | not timed | 10160.88 ± 2.2% | | 1.00 | 2.25 | 881.09 |
| reported/i13-subset-regex/original-unicode | 4094 | 9918.45 ± 5.7% | not timed | not timed | 248.87 ± 3.2% | 11.50 ± 0.1% | not timed | not timed | 9926.45 ± 8.3% | | 1.00 | 39.85 | 862.16 |
| reported/i13-subset-regex/big-ascii | 1955 | 9488.21 ± 3.7% | not timed | not timed | 67.71 ± 3.7% | 9.84 ± 0.2% | not timed | not timed | 9609.60 ± 5.8% | | 0.99 | 140.13 | 964.43 |
| reported/i13-subset-regex/big-unicode | 1955 | 9561.47 ± 5.1% | not timed | not timed | 12.20 ± 54.9% | 9.70 ± 0.2% | not timed | not timed | 9684.99 ± 3.7% | | 0.99 | 783.58 | 985.39 |
| reported/i13-subset-regex/huge-ascii | 55 | 9086.29 ± 5.9% | not timed | not timed | 11.03 ± 0.1% | 8.75 ± 0.1% | not timed | not timed | 9202.05 ± 2.2% | | 0.99 | 823.68 | 1038.00 |
| reported/i13-subset-regex/huge-unicode | 55 | 8999.90 ± 7.1% | not timed | not timed | 10.94 ± 0.3% | 8.77 ± 0.1% | not timed | not timed | 9208.12 ± 3.7% | | 0.98 | 822.74 | 1026.36 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.99 ± 0.1% | not timed | not timed | 10.98 ± 0.1% | 8.76 ± 0.8% | not timed | not timed | 5.98 ± 0.1% | | 1.00 | 0.55 | 0.68 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.97 ± 0.1% | not timed | not timed | 11.02 ± 0.3% | 8.75 ± 0.3% | not timed | not timed | 5.97 ± 0.0% | | 1.00 | 0.54 | 0.68 |
| reported/i787-keywords/ascii | 5674 | 490.14 ± 0.2% | not timed | not timed | 104.85 ± 0.3% | 6.63 ± 0.1% | not timed | not timed | 490.39 ± 0.4% | | 1.00 | 4.67 | 73.95 |
| reported/i787-keywords/opt-ascii | 5674 | 490.81 ± 0.2% | not timed | not timed | 271.33 ± 0.2% | 10.32 ± 0.2% | not timed | not timed | 490.07 ± 0.4% | | 1.00 | 1.81 | 47.56 |
| slow/quadratic-regex-1x | 100 | 7.16 ± 0.3% | not timed | not timed | 4.95 ± 0.2% | 0.05 ± 0.1% | not timed | not timed | 7.12 ± 0.5% | | 1.01 | 1.45 | 145.17 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.76 ± 0.3% | 0.01 ± 0.1% | not timed | not timed | 3.44 ± 0.3% | | 1.00 | 1.25 | 269.50 |
| slow/quadratic-haystack-1x | 100 | 22.17 ± 6.7% | not timed | not timed | 10.02 ± 0.2% | 1.01 ± 14.3% | not timed | not timed | 22.27 ± 2.4% | | 1.00 | 2.21 | 21.86 |
| slow/quadratic-haystack-2x | 200 | 19.85 ± 0.6% | not timed | not timed | 5.55 ± 0.0% | 0.55 ± 1.6% | not timed | not timed | 19.29 ± 6.3% | | 1.03 | 3.58 | 36.40 |
| unicode/codepoints/any-one | 1112064 | 288.59 ± 0.3% | not timed | not timed | 174.73 ± 0.1% | 18.38 ± 2.3% | not timed | not timed | 289.10 ± 0.3% | | 1.00 | 1.65 | 15.70 |
| unicode/codepoints/any-all | 4382592 | 289.71 ± 0.5% | not timed | not timed | 246.88 ± 0.2% | 117.43 ± 0.1% | not timed | not timed | 288.99 ± 0.5% | | 1.00 | 1.17 | 2.47 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.71 ± 1.5% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 600.77 ± 0.3% | not timed | not timed | 615.66 ± 0.1% | 135.33 ± 0.6% | not timed | not timed | 599.65 ± 0.4% | | 1.00 | 0.98 | 4.44 |
| unicode/overlapping-words/ascii | 6156 | 46.12 ± 0.4% | not timed | not timed | 39.42 ± 0.2% | 3.93 ± 0.7% | not timed | not timed | 46.14 ± 0.2% | | 1.00 | 1.17 | 11.73 |
| unicode/overlapping-words/english | 6156 | 26.70 ± 3.3% | not timed | not timed | 6.17 ± 0.3% | 2.36 ± 0.2% | not timed | not timed | 26.44 ± 3.6% | | 1.01 | 4.33 | 11.34 |
| unicode/overlapping-words/russian | 5710 | 12.96 ± 7.1% | not timed | not timed | 5.34 ± 0.2% | 6.29 ± 9.7% | not timed | not timed | 12.92 ± 0.2% | | 1.00 | 2.43 | 2.06 |
| unicode/word/boundary-any-english | 450561 | 124.99 ± 7.2% | not timed | not timed | 82.71 ± 0.1% | 12.11 ± 23.0% | not timed | not timed | 125.84 ± 0.7% | | 0.99 | 1.51 | 10.32 |
| unicode/word/boundary-long-english | 3466 | 620.92 ± 0.1% | not timed | not timed | 605.81 ± 0.1% | 32.45 ± 0.5% | not timed | not timed | 620.10 ± 0.2% | | 1.00 | 1.02 | 19.14 |
| unicode/word/around-holmes-english | 27 | 18108.55 ± 0.4% | not timed | not timed | 19383.69 ± 0.5% | 22.18 ± 0.6% | not timed | not timed | 18159.82 ± 0.2% | | 1.00 | 0.93 | 816.37 |
| wild/bibleref/long | 874 | 577.37 ± 0.4% | not timed | not timed | 582.20 ± 0.2% | 6.78 ± 0.1% | not timed | not timed | 577.79 ± 0.1% | | 1.00 | 0.99 | 85.14 |
| wild/bibleref/short | 30 | 29.99 ± 1.8% | not timed | not timed | 31.89 ± 0.2% | 14.17 ± 14.4% | not timed | not timed | 29.83 ± 2.7% | | 1.01 | 0.94 | 2.12 |
| wild/bibleref/line | 874 | 400.10 ± 1.8% | not timed | not timed | 221.25 ± 0.1% | 9.26 ± 8.4% | not timed | not timed | 399.42 ± 0.1% | | 1.00 | 1.81 | 43.19 |
| wild/caddy/caddy | 6 | 422.01 ± 2.7% | not timed | not timed | 250.05 ± 0.2% | 68.25 ± 13.6% | not timed | not timed | 421.48 ± 0.2% | | 1.00 | 1.69 | 6.18 |
| wild/dot-star-capture/rust-src-tools | 6 | 1041.48 ± 0.5% | not timed | not timed | 344.33 ± 0.3% | 13.49 ± 1.2% | not timed | not timed | 1047.34 ± 0.9% | | 0.99 | 3.02 | 77.20 |
| wild/ruff/noqa | 84 | 445.65 ± 0.1% | not timed | not timed | 481.13 ± 0.1% | 19.66 ± 2.1% | not timed | not timed | 447.58 ± 0.1% | | 1.00 | 0.93 | 22.67 |
| wild/ruff/unnecessary-coding-comment | 16 | 974.72 ± 0.5% | not timed | not timed | 703.22 ± 0.1% | 135.96 ± 10.8% | not timed | not timed | 968.59 ± 0.4% | | 1.01 | 1.39 | 7.17 |
| wild/ruff/string-quote-prefix | 2972 | 1428.76 ± 0.8% | not timed | not timed | 490.62 ± 0.1% | 314.06 ± 25.2% | not timed | not timed | 1427.71 ± 0.6% | | 1.00 | 2.91 | 4.55 |
| wild/ruff/space-around-operator | 1224378 | 227.17 ± 1.8% | not timed | not timed | 189.14 ± 0.1% | 18.46 ± 1.8% | not timed | not timed | 227.06 ± 2.0% | | 1.00 | 1.20 | 12.31 |
| wild/ruff/shebang | 282 | 1016.85 ± 0.5% | not timed | not timed | 330.39 ± 0.2% | 118.65 ± 10.2% | not timed | not timed | 1018.42 ± 0.8% | | 1.00 | 3.08 | 8.57 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13654.47 ± 0.4% | not timed | not timed | 13858.31 ± 0.7% | 6922.04 ± 0.8% | not timed | not timed | 13611.18 ± 0.3% | | 1.00 | 0.99 | 1.97 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12961.21 ± 0.9% | not timed | not timed | 13539.23 ± 0.6% | 6373.88 ± 0.4% | not timed | not timed | 12966.07 ± 0.2% | | 1.00 | 0.96 | 2.03 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12839.79 ± 0.3% | not timed | not timed | 13637.40 ± 0.7% | 6608.13 ± 1.5% | not timed | not timed | 12844.96 ± 0.5% | | 1.00 | 0.94 | 1.94 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9785.50 ± 0.3% | not timed | not timed | 13610.02 ± 0.4% | 6699.26 ± 1.9% | not timed | not timed | 9775.86 ± 0.4% | | 1.00 | 0.72 | 1.46 |
| wild/url/search | 234965 | 468.14 ± 0.9% | not timed | not timed | 65.38 ± 0.7% | 2.21 ± 0.8% | not timed | not timed | 470.51 ± 0.7% | | 0.99 | 7.16 | 211.68 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 3.2% | not timed | not timed | 0.01 ± 0.3% | 0.01 ± 14.0% | not timed | not timed | 0.03 ± 2.4% | | 0.98 | 3.03 | 4.42 |
| dictionary/compile/english-15 | 1 | 0.35 ± 24.9% | not timed | not timed | 0.07 ± 1.5% | 0.10 ± 13.0% | not timed | not timed | 0.35 ± 1.0% | | 0.99 | 5.02 | 3.38 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.24 ± 1.4% | not timed | not timed | 0.02 ± 1.1% | 35.44 ± 12.7% | not timed | not timed | 0.24 ± 3.2% | | 1.00 | 12.47 | 0.0067 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.29 ± 4.7% | not timed | not timed | 11.57 ± 0.4% | 54.82 ± 20.3% | not timed | not timed | 47.38 ± 2.3% | | 1.00 | 4.09 | 0.86 |
| reported/i787-keywords/compile | 1 | 36.25 ± 5.9% | not timed | not timed | 2.13 ± 0.7% | 16.61 ± 35.1% | not timed | not timed | 36.24 ± 5.6% | | 1.00 | 17.02 | 2.18 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 411.20 ± 6.1% | not timed | not timed | 117.20 ± 0.1% | 570.27 ± 27.9% | not timed | not timed | 415.08 ± 3.8% | | 0.99 | 3.51 | 0.72 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 48.11 ± 1.9% | not timed | not timed | 4.10 ± 0.9% | 43.55 ± 4.0% | not timed | not timed | 48.85 ± 2.3% | | 0.98 | 11.74 | 1.10 |
| unicode/compile/one-letter | 53 | 6.67 ± 3.8% | not timed | not timed | 4.54 ± 0.6% | 65.17 ± 9.5% | not timed | not timed | 6.68 ± 13.3% | | 1.00 | 1.47 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.07 ± 17.3% | not timed | not timed | 0.10 ± 1.1% | 66.25 ± 10.3% | not timed | not timed | 1.08 ± 17.4% | | 0.99 | 10.79 | 0.0161 |
| unicode/compile/fifty-letters-ascii | 1 | 238.73 ± 11.6% | not timed | not timed | 53.21 ± 0.3% | 196.11 ± 9.4% | not timed | not timed | 238.50 ± 9.3% | | 1.00 | 4.49 | 1.22 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 373.06 ± 2.5% | not timed | not timed | 47.17 ± 0.2% | 671.74 ± 32.4% | not timed | not timed | 373.54 ± 4.9% | | 1.00 | 7.91 | 0.56 |
| unicode/compile/match-every-line-ascii | 4 | 649.43 ± 22.3% | not timed | not timed | 144.40 ± 0.2% | 649.01 ± 12.6% | not timed | not timed | 669.26 ± 17.9% | | 0.97 | 4.50 | 1.00 |
| unicode/compile/negated-class-matches-codepoint | 1 | 321.33 ± 4.8% | not timed | not timed | 49.97 ± 0.3% | 1270.23 ± 5.3% | not timed | not timed | 332.22 ± 5.0% | | 0.97 | 6.43 | 0.25 |
| wild/bibleref/compile | 3 | 5.94 ± 24.1% | not timed | not timed | 1.93 ± 0.4% | 30.94 ± 17.7% | not timed | not timed | 5.99 ± 5.1% | | 0.99 | 3.07 | 0.19 |
| wild/url/compile | 1 | 0.47 ± 13.8% | not timed | not timed | 0.15 ± 0.9% | 0.46 ± 8.1% | not timed | not timed | 0.54 ± 15.2% | | 0.88 | 3.25 | 1.02 |

