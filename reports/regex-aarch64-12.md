# bench-regex

| Field | Value |
|---|---|
| Commit | 793beb4 |
| Version | v0.10.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261207.209.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/48990963291 |
| Date | 2026-12-12 |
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
| literal: a word | 217 | 19154.44 ± 2.8% | 10634.07 ± 1.0% | 28.39 ± 0.6% | 18111.90 ± 2.8% | 9268.08 ± 6.7% | 17.34 ± 0.2% | 85.95 ± 0.3% | 19172.76 ± 1.2% | 1.80 | 1.00 | 1.06 | 2.07 |
| literal: a word that is not there | 0 | 21383.62 ± 2.5% | 9741.31 ± 0.5% | 28.03 ± 0.3% | 19534.28 ± 2.5% | 29021.32 ± 2.3% | 17.18 ± 0.1% | 81.84 ± 0.2% | 21442.67 ± 2.0% | 2.20 | 1.00 | 1.09 | 0.74 |
| literal: one of four words | 661 | 6444.50 ± 0.2% | 1780.84 ± 0.2% | 15.43 ± 0.2% | 3947.84 ± 0.3% | 21.89 ± 0.0% | 5.38 ± 0.0% | 6.72 ± 0.3% | 6450.85 ± 0.3% | 3.62 | 1.00 | 1.63 | 294.46 |
| literal: a word in any case | 217 | 14211.82 ± 0.5% | 1908.59 ± 0.3% | 21.53 ± 0.5% | 3971.03 ± 0.3% | 37.99 ± 1.1% | refused | differs | 14254.91 ± 0.5% | 7.45 | 1.00 | 3.58 | 374.10 |
| literal: an href attribute | 33 | 15603.37 ± 0.4% | 611.45 ± 0.4% | 26.46 ± 0.4% | 16939.00 ± 2.1% | 2256.37 ± 0.3% | 13.20 ± 0.2% | 75.19 ± 0.1% | 15639.85 ± 1.0% | 25.52 | 1.00 | 0.92 | 6.92 |
| literal: a word, second text | 123 | 19839.05 ± 2.1% | 4537.47 ± 0.4% | 27.98 ± 0.5% | 18343.12 ± 2.0% | 7732.66 ± 6.0% | 20.07 ± 0.6% | 68.41 ± 0.4% | 19724.15 ± 1.5% | 4.37 | 1.01 | 1.08 | 2.57 |
| class: two capitalized words | 1331 | 1156.70 ± 0.3% | 601.47 ± 0.4% | 26.70 ± 0.2% | 582.10 ± 0.1% | 40.58 ± 0.5% | 14.89 ± 0.1% | 68.48 ± 0.4% | 1155.66 ± 0.2% | 1.92 | 1.00 | 1.99 | 28.50 |
| class: a word that ends in ing | 3399 | 575.75 ± 0.4% | 575.21 ± 0.3% | 18.43 ± 0.5% | 545.54 ± 0.2% | 29.60 ± 2.7% | 8.15 ± 0.1% | 18.26 ± 0.3% | 576.68 ± 0.3% | 1.00 | 1.00 | 1.06 | 19.45 |
| class: a word in capitals | 2332 | 1533.23 ± 0.2% | 605.56 ± 0.3% | 27.95 ± 0.3% | 572.44 ± 0.4% | 43.48 ± 17.0% | 17.24 ± 0.3% | 83.15 ± 0.4% | 1534.28 ± 0.2% | 2.53 | 1.00 | 2.68 | 35.26 |
| class: a number | 8288 | 2591.37 ± 0.5% | 849.85 ± 0.1% | 27.63 ± 0.4% | 1726.90 ± 0.1% | 42.91 ± 13.3% | 0.56 ± 0.1% | 56.67 ± 0.2% | 2595.72 ± 0.1% | 3.05 | 1.00 | 1.50 | 60.39 |
| class: two capitalized words, second text | 5359 | 522.87 ± 0.4% | 528.44 ± 0.2% | 24.05 ± 0.2% | 484.79 ± 0.0% | 35.32 ± 6.3% | 17.35 ± 0.2% | 63.60 ± 0.2% | 520.91 ± 0.3% | 0.99 | 1.00 | 1.08 | 14.80 |
| other: a word between two words | 6104 | 785.76 ± 0.1% | 600.15 ± 0.3% | 24.16 ± 0.2% | 733.97 ± 0.2% | 108.26 ± 16.6% | 11.27 ± 0.1% | 69.33 ± 0.1% | 784.33 ± 0.1% | 1.31 | 1.00 | 1.07 | 7.26 |
| other: a number before a unit, second text | 1481 | 6131.41 ± 0.9% | 1132.77 ± 0.2% | 26.84 ± 0.2% | 5653.48 ± 1.1% | 40.74 ± 0.2% | 18.25 ± 0.5% | 66.71 ± 0.1% | 6112.80 ± 0.5% | 5.41 | 1.00 | 1.08 | 150.48 |
| other: a heading's start tag | 110 | 14044.85 ± 1.1% | 744.98 ± 0.2% | 27.51 ± 0.5% | 1710.04 ± 0.3% | 1577.91 ± 6.0% | 16.03 ± 0.3% | 88.42 ± 0.2% | 14117.87 ± 1.1% | 18.85 | 0.99 | 8.21 | 8.90 |
| other: a whole word | 217 | 16041.14 ± 0.4% | 602.50 ± 0.5% | 28.57 ± 0.3% | 14686.60 ± 1.6% | 49.42 ± 0.2% | 13.11 ± 0.2% | 55.65 ± 0.2% | 16154.68 ± 1.8% | 26.62 | 0.99 | 1.09 | 324.57 |
| other: a line's first word, second text | 3716 | 2580.38 ± 0.8% | 592.66 ± 0.1% | 30.09 ± 0.1% | 1731.10 ± 0.9% | 62.45 ± 8.2% | refused | refused | 2587.92 ± 0.9% | 4.35 | 1.00 | 1.49 | 41.32 |
| other: fourteen octets before an x | 87 | 21820.82 ± 1.5% | 228.95 ± 0.3% | 7.53 ± 0.2% | 3832.08 ± 0.8% | 10.66 ± 0.3% | differs | 17.54 ± 0.2% | 21759.33 ± 6.6% | 95.31 | 1.00 | 5.69 | 2047.40 |
| other: a Greek word | 21815 | 530.91 ± 0.3% | 422.93 ± 0.3% | 37.93 ± 0.2% | 289.46 ± 0.1% | 48.68 ± 9.7% | differs | refused | 532.22 ± 0.3% | 1.26 | 1.00 | 1.83 | 10.91 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.70 ± 0.3% | 29.74 ± 0.3% | 1.00 ± 0.3% | 19.79 ± 0.3% | 2.75 ± 0.4% | differs | 4.01 ± 0.2% | 29.72 ± 0.2% | 1.00 | 1.00 | 1.50 | 10.78 |
| a UUID | 32895 | 24.49 ± 0.3% | 24.33 ± 0.2% | 0.82 ± 0.1% | 15.14 ± 0.2% | 3.09 ± 0.3% | 0.73 ± 0.1% | 3.61 ± 0.7% | 24.09 ± 0.1% | 1.01 | 1.02 | 1.62 | 7.91 |
| an IPv4 address | 33176 | 39.18 ± 0.2% | 38.79 ± 0.1% | 2.27 ± 0.2% | 29.28 ± 0.5% | 6.66 ± 0.2% | differs | 4.13 ± 0.1% | 39.22 ± 0.3% | 1.01 | 1.00 | 1.34 | 5.88 |
| a date and time | 32954 | 34.35 ± 0.2% | 34.33 ± 0.3% | 1.60 ± 0.2% | 21.64 ± 0.1% | 7.05 ± 0.8% | 1.26 ± 0.1% | 7.13 ± 0.2% | 34.29 ± 0.2% | 1.00 | 1.00 | 1.59 | 4.87 |
| a field path | 32606 | 33.09 ± 0.3% | 33.12 ± 0.2% | 1.13 ± 0.4% | 23.02 ± 1.5% | 3.52 ± 1.3% | differs | 2.90 ± 0.2% | 33.12 ± 0.6% | 1.00 | 1.00 | 1.44 | 9.41 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.04 ± 0.4% | 11.06 ± 0.2% | 11.04 ± 0.1% | 11.43 ± 0.1% | 4.98 ± 1.0% | 0.94 ± 0.4% | none | 11.06 ± 0.3% | 1.00 | 1.00 | 0.97 | 2.22 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 223.95 ± 0.4% | 224.13 ± 0.4% | 264.52 ± 0.1% | 86.65 ± 0.2% | 220.94 ± 1.5% | 480.84 ± 0.6% | 3786.62 ± 2.7% | 224.07 ± 0.2% | 1.00 | 1.00 | 2.58 | 1.01 |
| a UUID | 62 | 154.06 ± 0.2% | 154.29 ± 0.3% | 171.97 ± 0.2% | 45.97 ± 0.5% | 99.60 ± 0.9% | 183.47 ± 0.8% | 4509.35 ± 0.4% | 154.22 ± 0.2% | 1.00 | 1.00 | 3.35 | 1.55 |
| an IPv4 address | 29 | 415.29 ± 0.6% | 415.15 ± 0.5% | 574.92 ± 0.5% | 76.71 ± 0.8% | 130.66 ± 1.8% | 293.16 ± 0.4% | 7655.00 ± 0.4% | 415.18 ± 0.6% | 1.00 | 1.00 | 5.41 | 3.18 |
| a date and time | 56 | 283.90 ± 0.3% | 283.88 ± 0.3% | 349.05 ± 0.2% | 71.95 ± 0.8% | 135.69 ± 1.7% | 317.27 ± 2.7% | 4970.42 ± 0.4% | 284.29 ± 0.2% | 1.00 | 1.00 | 3.95 | 2.09 |
| a field path | 39 | 227.55 ± 0.2% | 227.75 ± 0.3% | 268.13 ± 0.3% | 78.93 ± 0.1% | 203.26 ± 0.8% | 488.41 ± 1.6% | 4864.43 ± 0.3% | 227.75 ± 0.3% | 1.00 | 1.00 | 2.88 | 1.12 |
| literal: a word | 7 | 574.25 ± 0.3% | 617.27 ± 0.4% | 1047.30 ± 0.2% | 524.36 ± 0.3% | 625.54 ± 2.5% | 930.02 ± 0.4% | 30661.22 ± 0.1% | 576.38 ± 0.6% | 0.93 | 1.00 | 1.10 | 0.92 |
| literal: a word that is not there | 8 | 545.65 ± 0.4% | 586.81 ± 0.6% | 974.40 ± 0.5% | 473.30 ± 0.4% | 601.46 ± 3.0% | 878.28 ± 0.6% | 29551.07 ± 0.1% | 546.19 ± 0.3% | 0.93 | 1.00 | 1.15 | 0.91 |
| literal: one of four words | 26 | 233.27 ± 0.2% | 352.98 ± 0.3% | 463.97 ± 0.8% | 49.32 ± 1.0% | 240.06 ± 2.6% | 353.25 ± 2.8% | 15714.92 ± 0.2% | 233.08 ± 0.5% | 0.66 | 1.00 | 4.73 | 0.97 |
| literal: a word in any case | 11 | 432.96 ± 0.1% | 460.14 ± 0.1% | 662.20 ± 0.1% | 15.67 ± 0.4% | 645.74 ± 1.0% | refused | 23774.07 ± 0.5% | 433.08 ± 0.4% | 0.94 | 1.00 | 27.63 | 0.67 |
| literal: an href attribute | 12 | 302.79 ± 0.2% | 311.96 ± 0.5% | 395.45 ± 0.3% | 45.23 ± 1.1% | 496.50 ± 1.1% | 769.07 ± 0.6% | 22407.30 ± 0.2% | 302.99 ± 0.3% | 0.97 | 1.00 | 6.69 | 0.61 |
| literal: a word, second text | 10 | 500.63 ± 0.3% | 544.72 ± 0.3% | 861.24 ± 0.4% | 417.83 ± 4.4% | 536.60 ± 1.5% | 792.91 ± 0.8% | 27636.86 ± 0.2% | 501.44 ± 0.2% | 0.92 | 1.00 | 1.20 | 0.93 |
| class: two capitalized words | 23 | 437.00 ± 0.5% | 462.26 ± 0.6% | 669.19 ± 0.3% | 101.09 ± 0.2% | 502.68 ± 1.1% | 734.00 ± 0.8% | 6384.08 ± 0.1% | 437.06 ± 0.4% | 0.95 | 1.00 | 4.32 | 0.87 |
| class: a word that ends in ing | 9 | 538.82 ± 0.5% | 596.15 ± 0.5% | 1016.35 ± 0.4% | 133.45 ± 0.6% | 757.75 ± 1.5% | 1103.33 ± 0.9% | 15954.94 ± 0.1% | 538.91 ± 0.3% | 0.90 | 1.00 | 4.04 | 0.71 |
| class: a word in capitals | 16 | 506.86 ± 0.2% | 541.61 ± 0.3% | 870.08 ± 0.1% | 136.87 ± 1.2% | 752.61 ± 1.6% | 1009.64 ± 0.9% | 8402.31 ± 0.0% | 506.05 ± 0.4% | 0.94 | 1.00 | 3.70 | 0.67 |
| class: a number | 6 | 640.88 ± 1.5% | 699.14 ± 0.4% | 1327.75 ± 0.1% | 41.97 ± 0.7% | 1400.43 ± 0.8% | 1843.44 ± 0.3% | 23180.17 ± 0.4% | 640.23 ± 0.1% | 0.92 | 1.00 | 15.27 | 0.46 |
| class: two capitalized words, second text | 23 | 435.95 ± 0.5% | 461.73 ± 0.4% | 669.80 ± 0.3% | 100.92 ± 1.8% | 500.91 ± 1.7% | 759.73 ± 0.7% | 6382.93 ± 0.1% | 436.25 ± 0.4% | 0.94 | 1.00 | 4.32 | 0.87 |
| other: a word between two words | 13 | 493.75 ± 0.3% | 511.00 ± 0.3% | 775.98 ± 0.2% | 135.47 ± 0.4% | 506.11 ± 1.9% | 811.77 ± 1.0% | 14767.45 ± 0.1% | 493.80 ± 0.3% | 0.97 | 1.00 | 3.64 | 0.98 |
| other: a number before a unit, second text | 15 | 396.23 ± 0.4% | 431.68 ± 0.1% | 616.00 ± 0.4% | 39.50 ± 1.1% | 634.72 ± 0.8% | 887.68 ± 0.3% | 15415.09 ± 0.4% | 396.65 ± 0.3% | 0.92 | 1.00 | 10.03 | 0.62 |
| other: a heading's start tag | 13 | 321.60 ± 0.5% | 327.48 ± 0.3% | 420.06 ± 0.6% | 43.22 ± 0.8% | 630.10 ± 0.2% | 862.49 ± 0.2% | 18608.47 ± 0.1% | 321.97 ± 0.6% | 0.98 | 1.00 | 7.44 | 0.51 |
| other: a whole word | 11 | 515.22 ± 0.2% | 546.83 ± 0.3% | 861.90 ± 0.3% | 120.36 ± 1.0% | 565.71 ± 1.4% | 833.17 ± 0.4% | 26860.49 ± 0.1% | 515.28 ± 0.4% | 0.94 | 1.00 | 4.28 | 0.91 |
| other: a line's first word, second text | 17 | 503.85 ± 0.6% | 535.03 ± 0.3% | 841.91 ± 0.6% | 129.27 ± 0.8% | 710.61 ± 1.9% | refused | refused | 504.66 ± 0.5% | 0.94 | 1.00 | 3.90 | 0.71 |
| other: fourteen octets before an x | 16 | 102.29 ± 0.4% | 145.21 ± 1.0% | 164.10 ± 0.9% | 15.16 ± 0.2% | 451.89 ± 0.9% | 415.94 ± 0.1% | 12881.94 ± 0.6% | 102.20 ± 0.5% | 0.70 | 1.00 | 6.75 | 0.23 |
| other: a Greek word | 8 | 458.80 ± 0.3% | 599.89 ± 0.2% | 1048.91 ± 0.1% | 59.31 ± 0.6% | 1380.00 ± 1.1% | 1789.17 ± 0.8% | refused | 458.61 ± 0.1% | 0.76 | 1.00 | 7.74 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17202.19 ± 1.5% | not timed | not timed | 16119.89 ± 1.7% | 2007.42 ± 15.2% | not timed | not timed | 17042.83 ± 1.6% | | 1.01 | 1.07 | 8.57 |
| 01-literal/sherlock-casei-en | 522 | 11862.36 ± 1.7% | not timed | not timed | 3593.11 ± 0.2% | 32.55 ± 0.7% | not timed | not timed | 11910.67 ± 1.2% | | 1.00 | 3.30 | 364.42 |
| 01-literal/sherlock-ru | 724 | 17952.97 ± 0.3% | not timed | not timed | 17290.75 ± 0.3% | 1390.27 ± 17.5% | not timed | not timed | 17998.59 ± 0.3% | | 1.00 | 1.04 | 12.91 |
| 01-literal/sherlock-casei-ru | 746 | 6161.84 ± 0.3% | not timed | not timed | 3329.15 ± 0.2% | 31.75 ± 0.8% | not timed | not timed | 6160.82 ± 0.3% | | 1.00 | 1.85 | 194.09 |
| 01-literal/sherlock-zh | 30 | 18403.04 ± 0.9% | not timed | not timed | 18687.32 ± 1.8% | 2508.92 ± 8.1% | not timed | not timed | 18411.51 ± 0.7% | | 1.00 | 0.98 | 7.34 |
| 02-literal-alternate/sherlock-en | 714 | 6126.25 ± 0.1% | not timed | not timed | 3940.69 ± 0.1% | 16.62 ± 0.3% | not timed | not timed | 6121.27 ± 0.3% | | 1.00 | 1.55 | 368.54 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1972.47 ± 1.3% | not timed | not timed | 697.95 ± 0.3% | 11.09 ± 0.3% | not timed | not timed | 1980.27 ± 0.7% | | 1.00 | 2.83 | 177.83 |
| 02-literal-alternate/sherlock-ru | 899 | 5555.22 ± 0.1% | not timed | not timed | 3250.54 ± 0.1% | 22.17 ± 0.1% | not timed | not timed | 5558.33 ± 0.2% | | 1.00 | 1.71 | 250.53 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2056.88 ± 0.5% | not timed | not timed | 1228.29 ± 0.3% | 9.15 ± 0.1% | not timed | not timed | 2057.51 ± 0.7% | | 1.00 | 1.67 | 224.87 |
| 02-literal-alternate/sherlock-zh | 207 | 7333.43 ± 0.4% | not timed | not timed | 4165.46 ± 0.2% | 31.52 ± 0.1% | not timed | not timed | 7345.20 ± 0.3% | | 1.00 | 1.76 | 232.69 |
| 03-date/ascii | 111817 | 132.23 ± 0.8% | not timed | not timed | 95.85 ± 0.1% | 0.20 ± 4.1% | not timed | not timed | 131.79 ± 0.7% | | 1.00 | 1.38 | 652.53 |
| 04-ruff-noqa/real | 84 | 441.85 ± 0.1% | not timed | not timed | 479.19 ± 0.0% | 19.54 ± 1.2% | not timed | not timed | 441.10 ± 0.0% | | 1.00 | 0.92 | 22.61 |
| 04-ruff-noqa/tweaked | 44 | 834.72 ± 0.1% | not timed | not timed | 461.99 ± 0.1% | 362.30 ± 0.4% | not timed | not timed | 824.98 ± 0.1% | | 1.01 | 1.81 | 2.30 |
| 05-lexer-veryl/single | 124800 | 5.22 ± 1.1% | not timed | not timed | 5.17 ± 0.2% | 0.21 ± 3.3% | not timed | not timed | 5.38 ± 3.1% | | 0.97 | 1.01 | 25.38 |
| 06-cloud-flare-redos/original | 107 | 443.83 ± 11.2% | not timed | not timed | 214.18 ± 2.8% | 24.92 ± 2.2% | not timed | not timed | 435.17 ± 0.1% | | 1.02 | 2.07 | 17.81 |
| 06-cloud-flare-redos/simplified-short | 102 | 447.70 ± 0.5% | not timed | not timed | 226.05 ± 0.0% | 26.72 ± 3.3% | not timed | not timed | 437.08 ± 0.5% | | 1.02 | 1.98 | 16.76 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.80 ± 1.1% | not timed | not timed | 253.57 ± 1.2% | 28.79 ± 0.1% | not timed | not timed | 627.84 ± 0.1% | | 1.00 | 2.48 | 21.81 |
| 07-unicode-character-data/parse-line | 558784 | 232.16 ± 0.4% | not timed | not timed | 178.18 ± 0.1% | 42.58 ± 1.9% | not timed | not timed | 230.95 ± 0.6% | | 1.01 | 1.30 | 5.45 |
| 08-words/all-english | 56691 | 124.31 ± 0.7% | not timed | not timed | 82.43 ± 0.1% | 13.00 ± 9.4% | not timed | not timed | 123.32 ± 0.4% | | 1.01 | 1.51 | 9.57 |
| 08-words/long-english | 839 | 615.39 ± 0.2% | not timed | not timed | 595.73 ± 0.1% | 32.64 ± 0.3% | not timed | not timed | 616.88 ± 0.2% | | 1.00 | 1.03 | 18.86 |
| 09-aws-keys/full | 0 | 997.21 ± 0.2% | not timed | not timed | 476.05 ± 0.1% | 64.53 ± 0.1% | not timed | not timed | 994.86 ± 0.1% | | 1.00 | 2.09 | 15.45 |
| 09-aws-keys/quick | 0 | 966.12 ± 0.2% | not timed | not timed | 991.87 ± 0.4% | 419.61 ± 0.3% | not timed | not timed | 965.39 ± 0.1% | | 1.00 | 0.97 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 578.59 ± 2.5% | not timed | not timed | 518.20 ± 0.5% | 19.51 ± 0.3% | not timed | not timed | 575.42 ± 2.8% | | 1.01 | 1.12 | 29.65 |
| 10-bounded-repeat/letters-ru | 3475 | 506.26 ± 1.5% | not timed | not timed | 478.00 ± 0.1% | 21.90 ± 9.5% | not timed | not timed | 506.12 ± 1.3% | | 1.00 | 1.06 | 23.12 |
| 10-bounded-repeat/context | 53 | 107.10 ± 1.9% | not timed | not timed | 66.02 ± 0.5% | 19.81 ± 0.2% | not timed | not timed | 105.58 ± 1.9% | | 1.01 | 1.62 | 5.41 |
| 10-bounded-repeat/capitals | 11 | 634.47 ± 8.4% | not timed | not timed | 616.85 ± 0.1% | 36.70 ± 0.1% | not timed | not timed | 636.82 ± 8.1% | | 1.00 | 1.03 | 17.29 |
| 11-unstructured-to-json/extract | 600 | 90.18 ± 0.3% | not timed | not timed | 77.24 ± 0.2% | 48.65 ± 0.3% | not timed | not timed | 90.34 ± 1.1% | | 1.00 | 1.17 | 1.85 |
| 12-dictionary/single | 1 | 558.72 ± 1.4% | not timed | not timed | 555.53 ± 0.3% | 0.40 ± 0.1% | not timed | not timed | 560.90 ± 1.4% | | 1.00 | 1.01 | 1382.62 |
| 14-quadratic/1x | 100 | 22.25 ± 1.7% | not timed | not timed | 9.99 ± 0.2% | 0.96 ± 2.8% | not timed | not timed | 21.54 ± 1.6% | | 1.03 | 2.23 | 23.23 |
| 14-quadratic/2x | 200 | 19.84 ± 1.2% | not timed | not timed | 5.55 ± 0.1% | 0.53 ± 1.1% | not timed | not timed | 19.36 ± 1.2% | | 1.02 | 3.58 | 37.22 |
| 14-quadratic/10x | 1000 | 12.41 ± 0.3% | not timed | not timed | 1.21 ± 0.0% | 0.12 ± 1.7% | not timed | not timed | 12.16 ± 0.5% | | 1.02 | 10.22 | 107.32 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.09 ± 1.1% | not timed | not timed | 0.34 ± 0.4% | 0.54 ± 4.4% | not timed | not timed | 1.09 ± 1.3% | | 1.00 | 3.17 | 2.00 |
| 04-ruff-noqa/compile-real | 1 | 107.12 ± 0.3% | not timed | not timed | 13.75 ± 0.3% | 139.33 ± 2.4% | not timed | not timed | 107.18 ± 1.0% | | 1.00 | 7.79 | 0.77 |
| 05-lexer-veryl/compile-single | 1 | 14.52 ± 1.6% | not timed | not timed | 2.54 ± 0.9% | 6.41 ± 1.5% | not timed | not timed | 14.50 ± 1.6% | | 1.00 | 5.73 | 2.26 |
| 07-unicode-character-data/compile | 1 | 119.26 ± 0.7% | not timed | not timed | 25.79 ± 0.6% | 35.68 ± 3.2% | not timed | not timed | 119.61 ± 1.8% | | 1.00 | 4.62 | 3.34 |
| 09-aws-keys/compile-full | 1 | 54.23 ± 0.9% | not timed | not timed | 8.31 ± 0.4% | 23.05 ± 1.4% | not timed | not timed | 54.13 ± 1.1% | | 1.00 | 6.53 | 2.35 |
| 09-aws-keys/compile-quick | 1 | 187.77 ± 1.3% | not timed | not timed | 47.06 ± 0.2% | 132.92 ± 3.3% | not timed | not timed | 188.45 ± 0.3% | | 1.00 | 3.99 | 1.41 |
| 10-bounded-repeat/compile-context | 1 | 63.34 ± 2.6% | not timed | not timed | 11.19 ± 0.3% | 16.01 ± 1.9% | not timed | not timed | 63.48 ± 1.0% | | 1.00 | 5.66 | 3.96 |
| 10-bounded-repeat/compile-capitals | 1 | 78.27 ± 1.2% | not timed | not timed | 8.11 ± 0.4% | 23.83 ± 2.8% | not timed | not timed | 78.44 ± 0.1% | | 1.00 | 9.65 | 3.28 |
| 11-unstructured-to-json/compile | 1 | 183.13 ± 0.7% | not timed | not timed | 40.77 ± 0.1% | 67.52 ± 1.4% | not timed | not timed | 183.63 ± 0.7% | | 1.00 | 4.49 | 2.71 |
| 12-dictionary/compile-single | 1 | 0.34 ± 1.4% | not timed | not timed | 0.07 ± 18.7% | 0.09 ± 15.7% | not timed | not timed | 0.35 ± 0.6% | | 0.99 | 5.04 | 3.67 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.43 ± 1.5% | not timed | not timed | 6.44 ± 0.3% | 0.57 ± 14.2% | not timed | not timed | 7.55 ± 2.5% | | 0.98 | 1.15 | 13.01 |
| dictionary/search/english-10 | 690 | 414.26 ± 6.4% | not timed | not timed | 166.55 ± 0.4% | 0.00 ± 0.5% | not timed | not timed | 365.87 ± 6.0% | | 1.13 | 2.49 | 151652.98 |
| dictionary/search/english-15 | 15 | 559.53 ± 1.5% | not timed | not timed | 558.27 ± 0.1% | 0.37 ± 0.2% | not timed | not timed | 561.65 ± 1.5% | | 1.00 | 1.00 | 1532.42 |
| folly/awyer-inn-busted | 1 | 21180.13 ± 0.1% | not timed | not timed | 143.75 ± 0.0% | 43.85 ± 0.1% | not timed | not timed | 21153.82 ± 0.1% | | 1.00 | 147.34 | 482.99 |
| folly/literal-never-match-rare | 0 | 21091.68 ± 2.1% | not timed | not timed | 19901.69 ± 0.3% | 40866.16 ± 1.7% | not timed | not timed | 21089.49 ± 3.9% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12915.13 ± 7.0% | not timed | not timed | 19882.54 ± 9.8% | 2193.32 ± 3.4% | not timed | not timed | 12946.22 ± 3.5% | | 1.00 | 0.65 | 5.89 |
| folly/literal-never-match-tricksy | 1 | 8906.11 ± 0.3% | not timed | not timed | 4409.78 ± 0.6% | 3052.54 ± 0.1% | not timed | not timed | 8900.16 ± 0.2% | | 1.00 | 2.02 | 2.92 |
| grep/every-line | 239963 | 1308.67 ± 0.4% | not timed | not timed | 953.51 ± 0.9% | 365.51 ± 18.0% | not timed | not timed | 1309.68 ± 0.5% | | 1.00 | 1.37 | 3.58 |
| grep/long-words-ascii | 5073 | 528.55 ± 0.3% | not timed | not timed | 469.41 ± 0.3% | 46.22 ± 6.1% | not timed | not timed | 526.01 ± 0.1% | | 1.00 | 1.13 | 11.44 |
| imported/leipzig/twain | 811 | 18886.30 ± 1.2% | not timed | not timed | 19551.75 ± 1.6% | 11884.84 ± 12.2% | not timed | not timed | 18931.24 ± 0.9% | | 1.00 | 0.97 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9688.99 ± 1.5% | not timed | not timed | 4252.63 ± 0.8% | 37.74 ± 0.5% | not timed | not timed | 9790.89 ± 1.6% | | 0.99 | 2.28 | 256.70 |
| imported/leipzig/shing | 1540 | 14471.72 ± 2.9% | not timed | not timed | 13517.39 ± 0.2% | 33.99 ± 0.3% | not timed | not timed | 14765.35 ± 2.9% | | 0.98 | 1.07 | 425.73 |
| imported/leipzig/huck-saw | 262 | 8286.88 ± 3.3% | not timed | not timed | 5593.49 ± 0.3% | 31.74 ± 0.2% | not timed | not timed | 8392.94 ± 3.2% | | 0.99 | 1.48 | 261.09 |
| imported/leipzig/word-ending-nn | 262 | 603.72 ± 0.8% | not timed | not timed | 615.30 ± 0.2% | 24.87 ± 0.8% | not timed | not timed | 604.01 ± 0.2% | | 1.00 | 0.98 | 24.27 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10207.85 ± 0.6% | not timed | not timed | 4529.50 ± 1.1% | 11.52 ± 0.1% | not timed | not timed | 10226.32 ± 1.3% | | 1.00 | 2.25 | 885.89 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7788.54 ± 2.2% | not timed | not timed | 5487.48 ± 0.3% | 16.89 ± 1.6% | not timed | not timed | 7925.89 ± 3.1% | | 0.98 | 1.42 | 461.18 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4180.28 ± 1.0% | not timed | not timed | 424.73 ± 2.3% | 11.11 ± 0.1% | not timed | not timed | 4189.46 ± 1.3% | | 1.00 | 9.84 | 376.26 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7285.45 ± 1.3% | not timed | not timed | 615.39 ± 0.0% | 11.11 ± 0.1% | not timed | not timed | 7356.33 ± 2.9% | | 0.99 | 11.84 | 655.58 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7148.12 ± 3.0% | not timed | not timed | 615.44 ± 0.1% | 9.72 ± 0.3% | not timed | not timed | 7205.65 ± 2.6% | | 0.99 | 11.61 | 735.19 |
| imported/leipzig/tom-river | 2 | 6467.29 ± 1.3% | not timed | not timed | 5139.29 ± 0.2% | 30.93 ± 0.2% | not timed | not timed | 6560.80 ± 1.8% | | 0.99 | 1.26 | 209.09 |
| imported/leipzig/ing | 78424 | 603.11 ± 0.9% | not timed | not timed | 570.80 ± 0.0% | 28.30 ± 3.0% | not timed | not timed | 599.64 ± 0.6% | | 1.01 | 1.06 | 21.31 |
| imported/leipzig/ing-whitespace | 55248 | 1935.15 ± 0.8% | not timed | not timed | 2069.77 ± 0.7% | 20.57 ± 2.7% | not timed | not timed | 1914.16 ± 1.6% | | 1.01 | 0.93 | 94.08 |
| imported/leipzig/awyer-inn | 209 | 6326.30 ± 1.3% | not timed | not timed | 4276.55 ± 0.4% | 22.75 ± 0.1% | not timed | not timed | 6345.98 ± 1.0% | | 1.00 | 1.48 | 278.10 |
| imported/leipzig/quotes-bounded | 8886 | 2385.43 ± 0.8% | not timed | not timed | 3002.54 ± 0.6% | 38.24 ± 0.2% | not timed | not timed | 2366.34 ± 0.8% | | 1.01 | 0.79 | 62.38 |
| imported/leipzig/non-ascii-alternate | 2 | 12853.65 ± 2.3% | not timed | not timed | 5665.92 ± 0.1% | 50.50 ± 0.1% | not timed | not timed | 13042.31 ± 1.7% | | 0.99 | 2.27 | 254.55 |
| imported/leipzig/math-symbols | 69 | 1982.51 ± 0.3% | not timed | not timed | 618.34 ± 0.1% | 36.50 ± 0.3% | not timed | not timed | 1985.47 ± 0.5% | | 1.00 | 3.21 | 54.32 |
| imported/leipzig/bounded-strings-ending-z | 0 | 575.92 ± 0.1% | not timed | not timed | 618.03 ± 0.1% | 22.59 ± 0.1% | not timed | not timed | 568.92 ± 0.2% | | 1.01 | 0.93 | 25.50 |
| imported/lh3lh3-reb/uri | 17549 | 914.89 ± 0.1% | not timed | not timed | 1076.37 ± 0.2% | 28.09 ± 2.7% | not timed | not timed | 915.35 ± 0.1% | | 1.00 | 0.85 | 32.57 |
| imported/lh3lh3-reb/email | 15057 | 1325.74 ± 0.1% | not timed | not timed | 1168.70 ± 0.2% | 30.89 ± 0.8% | not timed | not timed | 1327.58 ± 0.1% | | 1.00 | 1.13 | 42.92 |
| imported/lh3lh3-reb/date | 668 | 1103.66 ± 0.2% | not timed | not timed | 1040.13 ± 0.2% | 51.29 ± 3.9% | not timed | not timed | 1101.43 ± 0.3% | | 1.00 | 1.06 | 21.52 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 660.73 ± 0.1% | not timed | not timed | 422.63 ± 0.1% | 15.79 ± 1.3% | not timed | not timed | 656.61 ± 0.1% | | 1.01 | 1.56 | 41.86 |
| imported/mariomka/email | 92 | 23486.53 ± 0.7% | not timed | not timed | 29380.04 ± 0.4% | 32.85 ± 0.1% | not timed | not timed | 23560.14 ± 1.2% | | 1.00 | 0.80 | 714.90 |
| imported/mariomka/uri | 5301 | 5569.35 ± 1.1% | not timed | not timed | 6103.97 ± 0.4% | 32.76 ± 0.3% | not timed | not timed | 5596.76 ± 0.9% | | 1.00 | 0.91 | 170.01 |
| imported/mariomka/ip | 5 | 2560.21 ± 2.8% | not timed | not timed | 2964.11 ± 0.2% | 21.05 ± 0.1% | not timed | not timed | 2564.38 ± 3.1% | | 1.00 | 0.86 | 121.63 |
| imported/rsc/no-exponential | 0 | 607.17 ± 0.1% | not timed | not timed | 319.39 ± 0.0% | 23.87 ± 0.1% | not timed | not timed | 595.26 ± 0.1% | | 1.02 | 1.90 | 25.44 |
| imported/rsc/literal | 1 | 2378.77 ± 4.4% | not timed | not timed | 1586.43 ± 6.2% | 188.00 ± 15.9% | not timed | not timed | 2382.94 ± 4.8% | | 1.00 | 1.50 | 12.65 |
| imported/rsc/not-literal | 2 | 882.18 ± 0.2% | not timed | not timed | 726.23 ± 0.5% | 46.27 ± 9.4% | not timed | not timed | 844.00 ± 2.7% | | 1.05 | 1.21 | 19.07 |
| imported/rsc/match-class | 1 | 1728.69 ± 11.8% | not timed | not timed | 1624.88 ± 0.2% | 58.98 ± 1.5% | not timed | not timed | 1672.56 ± 0.2% | | 1.03 | 1.06 | 29.31 |
| imported/rsc/match-class-in-range | 1 | 1733.81 ± 2.6% | not timed | not timed | 2375.93 ± 2.9% | 59.99 ± 6.9% | not timed | not timed | 1676.23 ± 0.1% | | 1.03 | 0.73 | 28.90 |
| imported/rsc/match-class-unicode | 1 | 553.32 ± 2.1% | not timed | not timed | 510.77 ± 0.1% | 72.66 ± 7.8% | not timed | not timed | 549.97 ± 0.4% | | 1.01 | 1.08 | 7.62 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1444.20 ± 0.1% | not timed | not timed | 934.18 ± 0.1% | 228.87 ± 0.7% | not timed | not timed | 1361.92 ± 0.1% | | 1.06 | 1.55 | 6.31 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21623.42 ± 0.1% | not timed | not timed | 14094.43 ± 0.1% | 3426.50 ± 0.7% | not timed | not timed | 20452.31 ± 0.1% | | 1.06 | 1.53 | 6.31 |
| imported/rsc/anchored-literal-short-match | 4 | 711.52 ± 1.9% | not timed | not timed | 484.62 ± 0.5% | 84.56 ± 11.0% | not timed | not timed | 690.24 ± 1.2% | | 1.03 | 1.47 | 8.41 |
| imported/rsc/anchored-literal-long-match | 4 | 10672.98 ± 1.5% | not timed | not timed | 7203.38 ± 0.4% | 1263.39 ± 4.1% | not timed | not timed | 10386.46 ± 1.6% | | 1.03 | 1.48 | 8.45 |
| imported/rsc/one-pass-short | 17 | 424.62 ± 6.3% | not timed | not timed | 216.04 ± 0.1% | 31.22 ± 13.7% | not timed | not timed | 419.48 ± 1.3% | | 1.01 | 1.97 | 13.60 |
| imported/rsc/one-pass-short-not | 17 | 281.18 ± 1.8% | not timed | not timed | 226.87 ± 0.3% | 29.97 ± 12.6% | not timed | not timed | 280.84 ± 1.7% | | 1.00 | 1.24 | 9.38 |
| imported/rsc/one-pass-long-prefix | 26 | 376.95 ± 8.3% | not timed | not timed | 281.57 ± 0.9% | 98.40 ± 16.3% | not timed | not timed | 381.27 ± 2.1% | | 0.99 | 1.34 | 3.83 |
| imported/rsc/one-pass-long-prefix-not | 26 | 379.13 ± 2.4% | not timed | not timed | 281.07 ± 0.2% | 65.22 ± 19.6% | not timed | not timed | 382.62 ± 0.6% | | 0.99 | 1.35 | 5.81 |
| imported/rsc/long-needle1 | 31 | 21929.93 ± 0.3% | not timed | not timed | 20092.16 ± 0.0% | 3.77 ± 0.1% | not timed | not timed | 21916.69 ± 0.3% | | 1.00 | 1.09 | 5820.92 |
| imported/rsc/long-needle2 | 31 | 22070.30 ± 0.2% | not timed | not timed | 216.08 ± 0.1% | 3.77 ± 0.2% | not timed | not timed | 22074.01 ± 0.3% | | 1.00 | 102.14 | 5848.57 |
| imported/rsc/easy0-32 | 26 | 1415.93 ± 2.4% | not timed | not timed | 1498.31 ± 0.8% | 132.87 ± 14.4% | not timed | not timed | 1409.91 ± 1.1% | | 1.00 | 0.95 | 10.66 |
| imported/rsc/easy0-1k | 26 | 12925.93 ± 1.4% | not timed | not timed | 12505.34 ± 0.4% | 2296.45 ± 12.4% | not timed | not timed | 12925.69 ± 0.6% | | 1.00 | 1.03 | 5.63 |
| imported/rsc/easy0-32k | 26 | 22690.40 ± 0.2% | not timed | not timed | 20378.66 ± 0.1% | 18865.29 ± 29.7% | not timed | not timed | 22701.84 ± 1.5% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21480.57 ± 1.8% | not timed | not timed | 19707.83 ± 2.7% | 36227.84 ± 4.0% | not timed | not timed | 21315.71 ± 1.7% | | 1.01 | 1.09 | 0.59 |
| imported/rsc/easy1-32 | 19 | 812.24 ± 2.3% | not timed | not timed | 629.66 ± 0.3% | 130.35 ± 14.8% | not timed | not timed | 815.95 ± 3.0% | | 1.00 | 1.29 | 6.23 |
| imported/rsc/easy1-1k | 19 | 16704.81 ± 0.4% | not timed | not timed | 12734.63 ± 0.3% | 2476.36 ± 14.2% | not timed | not timed | 16709.20 ± 2.3% | | 1.00 | 1.31 | 6.75 |
| imported/rsc/easy1-32k | 19 | 521613.89 ± 2.6% | not timed | not timed | 401991.48 ± 0.1% | 20572.35 ± 29.9% | not timed | not timed | 524487.10 ± 0.0% | | 0.99 | 1.30 | 25.36 |
| imported/rsc/easy1-1mb | 19 | 16764864.10 ± 0.2% | not timed | not timed | 12825412.51 ± 0.3% | 38809.34 ± 1.8% | not timed | not timed | 16799620.15 ± 0.4% | | 1.00 | 1.31 | 431.98 |
| imported/rsc/medium-32 | 27 | 757.87 ± 0.6% | not timed | not timed | 619.34 ± 0.4% | 70.08 ± 12.9% | not timed | not timed | 777.76 ± 1.8% | | 0.97 | 1.22 | 10.81 |
| imported/rsc/medium-1k | 27 | 13506.42 ± 0.6% | not timed | not timed | 11157.65 ± 0.9% | 72.37 ± 0.2% | not timed | not timed | 13873.73 ± 0.5% | | 0.97 | 1.21 | 186.63 |
| imported/rsc/medium-32k | 27 | 421014.50 ± 0.5% | not timed | not timed | 348362.90 ± 0.3% | 48.68 ± 0.1% | not timed | not timed | 432584.59 ± 0.3% | | 0.97 | 1.21 | 8648.55 |
| imported/rsc/medium-1mb | 27 | 13465518.09 ± 0.1% | not timed | not timed | 11201168.83 ± 0.2% | 48.57 ± 0.2% | not timed | not timed | 13986275.27 ± 0.3% | | 0.96 | 1.20 | 277255.44 |
| imported/rsc/hard-32 | 58 | 421.81 ± 0.1% | not timed | not timed | 364.80 ± 0.2% | 49.70 ± 8.6% | not timed | not timed | 426.90 ± 2.2% | | 0.99 | 1.16 | 8.49 |
| imported/rsc/hard-1k | 27 | 13485.10 ± 0.3% | not timed | not timed | 11446.85 ± 0.2% | 40.79 ± 0.1% | not timed | not timed | 13659.12 ± 0.1% | | 0.99 | 1.18 | 330.62 |
| imported/rsc/hard-32k | 27 | 421101.86 ± 0.3% | not timed | not timed | 354815.36 ± 0.2% | 29.40 ± 0.1% | not timed | not timed | 426544.50 ± 0.2% | | 0.99 | 1.19 | 14325.49 |
| imported/rsc/hard-1mb | 51 | 8421612.88 ± 0.3% | not timed | not timed | 7218413.30 ± 0.1% | 29.46 ± 0.0% | not timed | not timed | 8479822.88 ± 0.2% | | 0.99 | 1.17 | 285902.21 |
| imported/rsc/reallyhard0-32 | 58 | 268.28 ± 0.2% | not timed | not timed | 221.66 ± 0.1% | 49.68 ± 9.8% | not timed | not timed | 266.00 ± 0.2% | | 1.01 | 1.21 | 5.40 |
| imported/rsc/reallyhard0-1k | 27 | 584.41 ± 0.2% | not timed | not timed | 582.38 ± 0.1% | 40.85 ± 0.1% | not timed | not timed | 582.92 ± 0.7% | | 1.00 | 1.00 | 14.30 |
| imported/rsc/reallyhard0-32k | 27 | 603.90 ± 0.5% | not timed | not timed | 616.65 ± 0.1% | 29.40 ± 0.1% | not timed | not timed | 602.10 ± 0.4% | | 1.00 | 0.98 | 20.54 |
| imported/rsc/reallyhard0-1mb | 51 | 575.26 ± 0.2% | not timed | not timed | 613.01 ± 0.3% | 29.41 ± 0.1% | not timed | not timed | 570.46 ± 0.7% | | 1.01 | 0.94 | 19.56 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.90 ± 1.9% | not timed | not timed | 196.21 ± 0.6% | 58.93 ± 9.2% | not timed | not timed | 287.38 ± 6.3% | | 1.02 | 1.49 | 4.95 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6932.48 ± 0.1% | not timed | not timed | 5958.18 ± 0.1% | 33.62 ± 0.1% | not timed | not timed | 6951.65 ± 0.1% | | 1.00 | 1.16 | 206.22 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21684.94 ± 0.1% | not timed | not timed | 19239.82 ± 0.0% | 24.13 ± 5.6% | not timed | not timed | 21755.43 ± 0.0% | | 1.00 | 1.13 | 898.52 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21952.37 ± 1.0% | not timed | not timed | 20007.38 ± 1.6% | 25.12 ± 4.6% | not timed | not timed | 21907.88 ± 1.3% | | 1.00 | 1.10 | 873.94 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.29 ± 1.9% | not timed | not timed | 213.06 ± 0.5% | 61.45 ± 7.8% | not timed | not timed | 280.51 ± 7.5% | | 1.02 | 1.34 | 4.64 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5882.46 ± 0.2% | not timed | not timed | 6194.55 ± 0.3% | 34.12 ± 2.2% | not timed | not timed | 5869.79 ± 0.1% | | 1.00 | 0.95 | 172.38 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21073.20 ± 0.1% | not timed | not timed | 19304.92 ± 0.0% | 25.13 ± 0.4% | not timed | not timed | 21093.09 ± 0.1% | | 1.00 | 1.09 | 838.61 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21414.95 ± 1.4% | not timed | not timed | 19912.54 ± 1.1% | 25.16 ± 0.3% | not timed | not timed | 21486.06 ± 0.8% | | 1.00 | 1.08 | 850.99 |
| imported/sherlock/name-sherlock | 776 | 19663.09 ± 2.1% | not timed | not timed | 18634.35 ± 0.4% | 10040.53 ± 24.7% | not timed | not timed | 19645.04 ± 2.5% | | 1.00 | 1.06 | 1.96 |
| imported/sherlock/name-holmes | 2766 | 14624.16 ± 5.7% | not timed | not timed | 15592.22 ± 0.5% | 3118.95 ± 29.5% | not timed | not timed | 14862.61 ± 1.9% | | 0.98 | 0.94 | 4.69 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19659.82 ± 1.9% | not timed | not timed | 18627.19 ± 0.4% | 8034.66 ± 47.8% | not timed | not timed | 19666.47 ± 0.7% | | 1.00 | 1.06 | 2.45 |
| imported/sherlock/name-sherlock-casei | 816 | 15410.68 ± 0.2% | not timed | not timed | 4012.91 ± 0.2% | 32.61 ± 0.7% | not timed | not timed | 15428.36 ± 0.3% | | 1.00 | 3.84 | 472.53 |
| imported/sherlock/name-holmes-casei | 2802 | 9370.96 ± 4.9% | not timed | not timed | 3311.67 ± 0.1% | 37.58 ± 0.4% | not timed | not timed | 9404.05 ± 1.9% | | 1.00 | 2.83 | 249.33 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12258.29 ± 0.3% | not timed | not timed | 3946.61 ± 0.1% | 32.60 ± 0.1% | not timed | not timed | 12262.63 ± 0.3% | | 1.00 | 3.11 | 376.00 |
| imported/sherlock/name-whitespace | 1461 | 15294.48 ± 1.5% | not timed | not timed | 14611.08 ± 0.3% | 7351.68 ± 15.4% | not timed | not timed | 15266.22 ± 1.8% | | 1.00 | 1.05 | 2.08 |
| imported/sherlock/name-alt1 | 1142 | 11593.44 ± 2.5% | not timed | not timed | 16337.86 ± 1.6% | 4156.19 ± 52.5% | not timed | not timed | 11571.34 ± 0.3% | | 1.00 | 0.71 | 2.79 |
| imported/sherlock/name-alt2 | 3542 | 8871.12 ± 0.2% | not timed | not timed | 3831.41 ± 0.1% | 31.46 ± 0.2% | not timed | not timed | 8795.04 ± 0.3% | | 1.01 | 2.32 | 282.00 |
| imported/sherlock/name-alt3 | 4507 | 5549.70 ± 0.5% | not timed | not timed | 3633.74 ± 0.1% | 9.97 ± 0.2% | not timed | not timed | 5540.41 ± 0.5% | | 1.00 | 1.53 | 556.88 |
| imported/sherlock/name-alt3-casei | 4593 | 1526.23 ± 2.2% | not timed | not timed | 285.11 ± 0.1% | 6.47 ± 0.2% | not timed | not timed | 1527.42 ± 0.3% | | 1.00 | 5.35 | 236.06 |
| imported/sherlock/name-alt4 | 3686 | 6387.40 ± 1.4% | not timed | not timed | 3781.63 ± 0.1% | 31.35 ± 38.6% | not timed | not timed | 6331.01 ± 0.1% | | 1.01 | 1.69 | 203.77 |
| imported/sherlock/name-alt4-casei | 4254 | 2800.05 ± 2.6% | not timed | not timed | 2582.47 ± 0.2% | 19.86 ± 0.2% | not timed | not timed | 2801.85 ± 1.3% | | 1.00 | 1.08 | 140.98 |
| imported/sherlock/name-alt5 | 4028 | 6373.17 ± 0.4% | not timed | not timed | 3743.87 ± 0.0% | 21.79 ± 0.1% | not timed | not timed | 6347.43 ± 0.2% | | 1.00 | 1.70 | 292.43 |
| imported/sherlock/name-alt5-casei | 4104 | 3514.20 ± 2.5% | not timed | not timed | 2218.17 ± 0.2% | 14.37 ± 0.1% | not timed | not timed | 3513.59 ± 0.5% | | 1.00 | 1.58 | 244.62 |
| imported/sherlock/no-match-uncommon | 0 | 21669.04 ± 0.5% | not timed | not timed | 19671.11 ± 0.6% | 36102.33 ± 1.0% | not timed | not timed | 21622.92 ± 0.4% | | 1.00 | 1.10 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19481.27 ± 0.6% | not timed | not timed | 19607.70 ± 0.6% | 1283.98 ± 0.9% | not timed | not timed | 19478.45 ± 0.5% | | 1.00 | 0.99 | 15.17 |
| imported/sherlock/no-match-really-common | 0 | 15211.38 ± 0.3% | not timed | not timed | 18767.04 ± 0.6% | 1276.80 ± 1.4% | not timed | not timed | 15229.36 ± 0.3% | | 1.00 | 0.81 | 11.91 |
| imported/sherlock/the-lower | 21654 | 2236.34 ± 1.0% | not timed | not timed | 2337.29 ± 0.4% | 239.67 ± 19.2% | not timed | not timed | 2237.85 ± 1.4% | | 1.00 | 0.96 | 9.33 |
| imported/sherlock/the-upper | 2223 | 12090.96 ± 2.7% | not timed | not timed | 13662.28 ± 0.6% | 2682.36 ± 2.3% | not timed | not timed | 12312.41 ± 1.5% | | 0.98 | 0.88 | 4.51 |
| imported/sherlock/the-casei | 23961 | 1935.82 ± 1.0% | not timed | not timed | 1314.57 ± 0.4% | 34.55 ± 27.1% | not timed | not timed | 1933.52 ± 0.7% | | 1.00 | 1.47 | 56.02 |
| imported/sherlock/everything-greedy | 581881 | 279.07 ± 0.1% | not timed | not timed | 165.88 ± 0.1% | 28.55 ± 32.2% | not timed | not timed | 277.33 ± 0.7% | | 1.01 | 1.68 | 9.77 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.11 ± 0.2% | not timed | not timed | 212.86 ± 0.5% | 32.91 ± 0.4% | not timed | not timed | 490.01 ± 0.1% | | 1.00 | 2.31 | 14.95 |
| imported/sherlock/letters | 447175 | 59.67 ± 1.2% | not timed | not timed | 32.03 ± 0.1% | 6.59 ± 19.0% | not timed | not timed | 59.82 ± 0.7% | | 1.00 | 1.86 | 9.05 |
| imported/sherlock/letters-upper | 14180 | 443.19 ± 1.3% | not timed | not timed | 371.10 ± 0.1% | 29.78 ± 22.5% | not timed | not timed | 442.78 ± 0.1% | | 1.00 | 1.19 | 14.88 |
| imported/sherlock/letters-lower | 432995 | 60.84 ± 0.8% | not timed | not timed | 33.68 ± 0.2% | 5.56 ± 35.0% | not timed | not timed | 60.75 ± 0.6% | | 1.00 | 1.81 | 10.94 |
| imported/sherlock/words | 447639 | 113.02 ± 0.9% | not timed | not timed | 82.90 ± 0.2% | 13.93 ± 21.5% | not timed | not timed | 111.83 ± 0.9% | | 1.01 | 1.36 | 8.11 |
| imported/sherlock/before-holmes | 4073 | 10334.06 ± 0.8% | not timed | not timed | 8483.32 ± 0.4% | 23.86 ± 1.4% | not timed | not timed | 10315.60 ± 0.5% | | 1.00 | 1.22 | 433.18 |
| imported/sherlock/before-after-holmes | 2593 | 9718.33 ± 0.6% | not timed | not timed | 9504.10 ± 0.2% | 23.87 ± 2.2% | not timed | not timed | 9718.33 ± 0.8% | | 1.00 | 1.02 | 407.19 |
| imported/sherlock/holmes-cochar-watson | 150 | 5228.72 ± 0.5% | not timed | not timed | 3423.58 ± 0.1% | 30.86 ± 0.1% | not timed | not timed | 5235.09 ± 0.5% | | 1.00 | 1.53 | 169.44 |
| imported/sherlock/holmes-coword-watson | 14309 | 1269.82 ± 3.0% | not timed | not timed | 1123.25 ± 0.1% | 6.78 ± 0.4% | not timed | not timed | 1265.58 ± 1.7% | | 1.00 | 1.13 | 187.18 |
| imported/sherlock/quotes | 14437 | 1469.11 ± 0.3% | not timed | not timed | 1752.09 ± 0.6% | 35.04 ± 0.2% | not timed | not timed | 1463.10 ± 0.4% | | 1.00 | 0.84 | 41.93 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17315.60 ± 0.1% | not timed | not timed | 16175.26 ± 0.3% | 36.77 ± 0.1% | not timed | not timed | 17349.82 ± 0.3% | | 1.00 | 1.07 | 470.94 |
| imported/sherlock/word-ending-n | 35297 | 475.56 ± 0.1% | not timed | not timed | 409.27 ± 0.1% | 23.54 ± 23.1% | not timed | not timed | 471.07 ± 2.0% | | 1.01 | 1.16 | 20.20 |
| imported/sherlock/repeated-class-negation | 2130 | 12343.96 ± 1.2% | not timed | not timed | 10987.84 ± 2.5% | 11.57 ± 0.4% | not timed | not timed | 12352.56 ± 0.5% | | 1.00 | 1.12 | 1066.85 |
| imported/sherlock/ing-suffix | 20547 | 558.91 ± 0.4% | not timed | not timed | 516.81 ± 0.0% | 28.89 ± 0.6% | not timed | not timed | 557.38 ± 0.3% | | 1.00 | 1.08 | 19.35 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1658.04 ± 0.2% | not timed | not timed | 2102.58 ± 0.4% | 20.53 ± 0.2% | not timed | not timed | 1631.39 ± 0.5% | | 1.02 | 0.79 | 80.74 |
| opt/accelerate/whole-line | 239963 | 458.53 ± 0.4% | not timed | not timed | 374.27 ± 0.2% | 92.73 ± 18.3% | not timed | not timed | 456.86 ± 0.1% | | 1.00 | 1.23 | 4.94 |
| opt/accelerate/non-dna | 16745 | 426.13 ± 0.2% | not timed | not timed | 399.50 ± 0.1% | 29.73 ± 17.2% | not timed | not timed | 426.23 ± 0.9% | | 1.00 | 1.07 | 14.33 |
| opt/backtrack/words-english | 40536 | 130.41 ± 8.6% | not timed | not timed | 94.12 ± 0.2% | 19.86 ± 7.6% | not timed | not timed | 130.13 ± 1.5% | | 1.00 | 1.39 | 6.57 |
| opt/fixed-length/too-small-ascii | 0 | 1337.67 ± 0.9% | not timed | not timed | 666.99 ± 2.6% | 79.68 ± 0.8% | not timed | not timed | 1351.89 ± 1.3% | | 0.99 | 2.01 | 16.79 |
| opt/fixed-length/too-big-ascii | 0 | 10565.65 ± 1.0% | not timed | not timed | 5761.96 ± 0.1% | 125.86 ± 0.4% | not timed | not timed | 10517.42 ± 0.7% | | 1.00 | 1.83 | 83.95 |
| opt/fixed-length/go33484-1 | 0 | 2029655.80 ± 0.8% | not timed | not timed | 1103841.61 ± 0.1% | 61720.59 ± 0.6% | not timed | not timed | 2022823.05 ± 0.7% | | 1.00 | 1.84 | 32.88 |
| opt/fixed-length/go33484-2 | 0 | 2029482.76 ± 0.9% | not timed | not timed | 1113345.74 ± 0.2% | 32424.05 ± 1.9% | not timed | not timed | 2021039.49 ± 0.7% | | 1.00 | 1.82 | 62.59 |
| opt/fixed-length/go33484-3 | 0 | 202091.98 ± 1.1% | not timed | not timed | 109721.99 ± 0.3% | 766.81 ± 0.4% | not timed | not timed | 201807.92 ± 1.1% | | 1.00 | 1.84 | 263.55 |
| opt/literal-alt/one-pattern | 1 | 557.98 ± 3.2% | not timed | not timed | 543.20 ± 0.3% | 0.40 ± 0.3% | not timed | not timed | 558.48 ± 1.8% | | 1.00 | 1.03 | 1406.52 |
| opt/onepass/fn-predicate | 916 | 374.56 ± 1.1% | not timed | not timed | 330.42 ± 0.3% | 201.01 ± 17.1% | not timed | not timed | 374.00 ± 0.8% | | 1.00 | 1.13 | 1.86 |
| opt/onepass/first-three-words-english | 35128 | 178.54 ± 7.0% | not timed | not timed | 201.69 ± 0.1% | 79.50 ± 11.4% | not timed | not timed | 183.11 ± 1.6% | | 0.98 | 0.89 | 2.25 |
| opt/prefilter/literal-english | 1 | 19023.54 ± 0.5% | not timed | not timed | 19348.65 ± 0.8% | 17118.87 ± 0.4% | not timed | not timed | 19027.18 ± 0.5% | | 1.00 | 0.98 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13389.47 ± 0.4% | not timed | not timed | 4314.10 ± 0.1% | 32.84 ± 0.1% | not timed | not timed | 13392.07 ± 0.1% | | 1.00 | 3.10 | 407.71 |
| opt/prefilter/literal-russian | 1 | 20978.98 ± 0.2% | not timed | not timed | 19753.38 ± 0.3% | 3322.61 ± 0.3% | not timed | not timed | 21083.67 ± 0.2% | | 1.00 | 1.06 | 6.31 |
| opt/prefilter/literal-casei-russian | 1 | 8549.13 ± 0.7% | not timed | not timed | 3894.22 ± 0.2% | 31.83 ± 0.3% | not timed | not timed | 8533.02 ± 0.4% | | 1.00 | 2.20 | 268.62 |
| opt/prefilter/rust-functions | 948 | 6799.52 ± 0.2% | not timed | not timed | 8995.61 ± 0.2% | 1878.49 ± 0.4% | not timed | not timed | 6803.51 ± 0.3% | | 1.00 | 0.76 | 3.62 |
| opt/reverse-anchored/word-end | 1 | 29645881.09 ± 0.1% | not timed | not timed | 20461384.29 ± 0.0% | 50.45 ± 0.1% | not timed | not timed | 29614310.97 ± 0.1% | | 1.00 | 1.45 | 587580.93 |
| opt/reverse-inner/holmes | 2593 | 9738.14 ± 1.1% | not timed | not timed | 9521.86 ± 0.8% | 24.13 ± 1.8% | not timed | not timed | 9728.80 ± 0.8% | | 1.00 | 1.02 | 403.49 |
| opt/reverse-inner/email | 47 | 35752.38 ± 1.2% | not timed | not timed | 44858.58 ± 0.6% | 32.42 ± 0.5% | not timed | not timed | 36222.03 ± 2.2% | | 0.99 | 0.80 | 1102.67 |
| opt/reverse-inner/factored-prefix | 3542 | 594.39 ± 0.6% | not timed | not timed | 597.24 ± 0.1% | 12.58 ± 0.4% | not timed | not timed | 593.55 ± 0.7% | | 1.00 | 1.00 | 47.24 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20367.36 ± 0.2% | not timed | not timed | 613.34 ± 0.4% | 75.08 ± 0.2% | not timed | not timed | 20499.75 ± 0.2% | | 0.99 | 33.21 | 271.26 |
| opt/reverse-inner/no-quadratic-forward | 0 | 674.17 ± 4.8% | not timed | not timed | 288.11 ± 0.2% | 24.87 ± 0.0% | not timed | not timed | 679.70 ± 4.4% | | 0.99 | 2.34 | 27.10 |
| opt/reverse-suffix/holmes | 4073 | 10330.74 ± 0.5% | not timed | not timed | 8484.18 ± 0.4% | 24.22 ± 0.6% | not timed | not timed | 10326.65 ± 0.4% | | 1.00 | 1.22 | 426.56 |
| opt/reverse-suffix/no-quadratic | 0 | 20466.75 ± 0.2% | not timed | not timed | 616.91 ± 0.0% | 75.17 ± 0.1% | not timed | not timed | 20616.93 ± 0.1% | | 0.99 | 33.18 | 272.28 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 161.68 ± 11.6% | not timed | not timed | 132.67 ± 0.1% | 13.63 ± 15.8% | not timed | not timed | 157.95 ± 3.7% | | 1.02 | 1.22 | 11.87 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 158.55 ± 3.6% | not timed | not timed | 131.27 ± 0.0% | 13.18 ± 15.2% | not timed | not timed | 159.44 ± 0.5% | | 0.99 | 1.21 | 12.03 |
| reported/i1095-word-repetition/unicode-search | 512 | 203.72 ± 21.2% | not timed | not timed | 0.55 ± 0.2% | 113.19 ± 0.9% | not timed | not timed | 205.07 ± 25.2% | | 0.99 | 373.13 | 1.80 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.80 ± 0.3% | not timed | not timed | 295.09 ± 0.2% | 103.25 ± 7.6% | not timed | not timed | 321.50 ± 3.1% | | 1.00 | 1.09 | 3.12 |
| reported/i13-subset-regex/original-ascii | 4094 | 10215.82 ± 0.4% | not timed | not timed | 4507.46 ± 1.9% | 11.51 ± 0.1% | not timed | not timed | 10252.11 ± 1.6% | | 1.00 | 2.27 | 887.87 |
| reported/i13-subset-regex/original-unicode | 4094 | 10204.46 ± 1.1% | not timed | not timed | 250.09 ± 3.3% | 11.53 ± 0.1% | not timed | not timed | 10178.20 ± 1.8% | | 1.00 | 40.80 | 884.86 |
| reported/i13-subset-regex/big-ascii | 1955 | 9657.14 ± 2.5% | not timed | not timed | 67.80 ± 3.7% | 9.86 ± 0.1% | not timed | not timed | 9639.31 ± 2.9% | | 1.00 | 142.43 | 979.23 |
| reported/i13-subset-regex/big-unicode | 1955 | 9659.91 ± 2.7% | not timed | not timed | 12.25 ± 54.9% | 9.68 ± 0.1% | not timed | not timed | 9748.87 ± 2.0% | | 0.99 | 788.47 | 998.42 |
| reported/i13-subset-regex/huge-ascii | 55 | 9156.25 ± 3.4% | not timed | not timed | 11.03 ± 0.1% | 8.77 ± 0.0% | not timed | not timed | 9201.42 ± 3.9% | | 1.00 | 829.98 | 1043.56 |
| reported/i13-subset-regex/huge-unicode | 55 | 9141.72 ± 3.1% | not timed | not timed | 10.98 ± 0.3% | 8.77 ± 0.1% | not timed | not timed | 9208.55 ± 2.5% | | 0.99 | 832.44 | 1041.99 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.0% | not timed | not timed | 11.03 ± 0.0% | 8.75 ± 1.2% | not timed | not timed | 5.88 ± 0.0% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.88 ± 0.0% | not timed | not timed | 11.00 ± 0.4% | 8.76 ± 0.2% | not timed | not timed | 5.87 ± 0.0% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 481.76 ± 0.2% | not timed | not timed | 104.06 ± 0.2% | 6.53 ± 0.3% | not timed | not timed | 479.36 ± 0.3% | | 1.01 | 4.63 | 73.73 |
| reported/i787-keywords/opt-ascii | 5674 | 482.41 ± 0.3% | not timed | not timed | 271.56 ± 0.2% | 10.34 ± 0.4% | not timed | not timed | 480.19 ± 0.3% | | 1.00 | 1.78 | 46.64 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.1% | not timed | not timed | 4.94 ± 0.3% | 0.05 ± 0.1% | not timed | not timed | 7.17 ± 0.1% | | 1.00 | 1.45 | 145.34 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.77 ± 0.2% | 0.01 ± 0.3% | not timed | not timed | 3.44 ± 0.1% | | 1.00 | 1.24 | 268.86 |
| slow/quadratic-haystack-1x | 100 | 22.17 ± 6.3% | not timed | not timed | 10.02 ± 0.3% | 1.02 ± 13.4% | not timed | not timed | 21.58 ± 1.7% | | 1.03 | 2.21 | 21.81 |
| slow/quadratic-haystack-2x | 200 | 19.96 ± 1.0% | not timed | not timed | 5.55 ± 0.2% | 0.55 ± 1.1% | not timed | not timed | 19.36 ± 6.7% | | 1.03 | 3.59 | 36.45 |
| unicode/codepoints/any-one | 1112064 | 293.36 ± 0.3% | not timed | not timed | 175.45 ± 0.1% | 18.53 ± 21.0% | not timed | not timed | 289.84 ± 0.2% | | 1.01 | 1.67 | 15.83 |
| unicode/codepoints/any-all | 4382592 | 292.50 ± 0.3% | not timed | not timed | 246.64 ± 0.2% | 117.57 ± 0.2% | not timed | not timed | 292.48 ± 0.4% | | 1.00 | 1.19 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.69 ± 1.1% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 604.40 ± 0.4% | not timed | not timed | 616.35 ± 0.1% | 134.16 ± 0.4% | not timed | not timed | 604.01 ± 0.1% | | 1.00 | 0.98 | 4.51 |
| unicode/overlapping-words/ascii | 6156 | 45.14 ± 0.1% | not timed | not timed | 38.96 ± 0.2% | 3.94 ± 1.2% | not timed | not timed | 45.01 ± 0.5% | | 1.00 | 1.16 | 11.46 |
| unicode/overlapping-words/english | 6156 | 20.07 ± 2.5% | not timed | not timed | 3.26 ± 0.8% | 2.33 ± 0.5% | not timed | not timed | 18.18 ± 0.2% | | 1.10 | 6.16 | 8.60 |
| unicode/overlapping-words/russian | 5710 | 9.85 ± 5.3% | not timed | not timed | 3.57 ± 0.3% | 6.30 ± 8.3% | not timed | not timed | 9.01 ± 0.1% | | 1.09 | 2.76 | 1.56 |
| unicode/word/boundary-any-english | 450561 | 124.23 ± 7.6% | not timed | not timed | 82.71 ± 0.3% | 12.04 ± 25.1% | not timed | not timed | 123.89 ± 0.7% | | 1.00 | 1.50 | 10.32 |
| unicode/word/boundary-long-english | 3466 | 608.13 ± 0.3% | not timed | not timed | 604.48 ± 0.6% | 32.70 ± 0.5% | not timed | not timed | 607.37 ± 0.4% | | 1.00 | 1.01 | 18.60 |
| unicode/word/around-holmes-english | 27 | 17800.79 ± 0.5% | not timed | not timed | 19073.39 ± 0.8% | 22.20 ± 1.0% | not timed | not timed | 17783.62 ± 0.8% | | 1.00 | 0.93 | 801.73 |
| wild/bibleref/long | 874 | 566.96 ± 0.1% | not timed | not timed | 583.94 ± 0.1% | 6.84 ± 0.2% | not timed | not timed | 567.42 ± 0.2% | | 1.00 | 0.97 | 82.93 |
| wild/bibleref/short | 30 | 27.87 ± 2.8% | not timed | not timed | 31.53 ± 0.3% | 13.99 ± 8.9% | not timed | not timed | 28.48 ± 5.4% | | 0.98 | 0.88 | 1.99 |
| wild/bibleref/line | 874 | 393.19 ± 3.6% | not timed | not timed | 217.33 ± 0.1% | 9.27 ± 8.2% | not timed | not timed | 392.58 ± 0.5% | | 1.00 | 1.81 | 42.43 |
| wild/caddy/caddy | 6 | 413.88 ± 5.4% | not timed | not timed | 243.37 ± 0.0% | 67.54 ± 12.8% | not timed | not timed | 412.99 ± 0.1% | | 1.00 | 1.70 | 6.13 |
| wild/dot-star-capture/rust-src-tools | 6 | 1058.18 ± 0.8% | not timed | not timed | 349.71 ± 0.4% | 13.49 ± 0.1% | not timed | not timed | 1059.93 ± 0.9% | | 1.00 | 3.03 | 78.43 |
| wild/ruff/noqa | 84 | 441.41 ± 0.2% | not timed | not timed | 479.38 ± 0.1% | 19.65 ± 2.1% | not timed | not timed | 440.23 ± 0.9% | | 1.00 | 0.92 | 22.46 |
| wild/ruff/unnecessary-coding-comment | 16 | 983.91 ± 0.4% | not timed | not timed | 705.30 ± 0.1% | 135.49 ± 10.8% | not timed | not timed | 981.42 ± 0.6% | | 1.00 | 1.40 | 7.26 |
| wild/ruff/string-quote-prefix | 2972 | 1420.84 ± 0.6% | not timed | not timed | 439.39 ± 0.2% | 376.81 ± 30.3% | not timed | not timed | 1411.20 ± 1.4% | | 1.01 | 3.23 | 3.77 |
| wild/ruff/space-around-operator | 1224378 | 222.84 ± 1.8% | not timed | not timed | 185.52 ± 0.0% | 18.44 ± 1.7% | not timed | not timed | 222.85 ± 1.9% | | 1.00 | 1.20 | 12.08 |
| wild/ruff/shebang | 282 | 1018.90 ± 0.5% | not timed | not timed | 321.70 ± 0.2% | 111.76 ± 11.5% | not timed | not timed | 1016.32 ± 0.4% | | 1.00 | 3.17 | 9.12 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13527.30 ± 0.5% | not timed | not timed | 13844.38 ± 0.2% | 6902.73 ± 0.4% | not timed | not timed | 13528.35 ± 0.2% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12861.89 ± 1.8% | not timed | not timed | 13439.75 ± 1.8% | 6394.63 ± 0.8% | not timed | not timed | 12862.30 ± 0.5% | | 1.00 | 0.96 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12693.11 ± 0.6% | not timed | not timed | 13677.19 ± 0.3% | 6615.82 ± 2.2% | not timed | not timed | 12684.48 ± 0.8% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9756.32 ± 0.2% | not timed | not timed | 13634.63 ± 0.3% | 6711.95 ± 0.5% | not timed | not timed | 9758.06 ± 0.2% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 462.49 ± 0.8% | not timed | not timed | 65.94 ± 1.1% | 2.21 ± 0.7% | not timed | not timed | 463.53 ± 0.6% | | 1.00 | 7.01 | 209.22 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 2.7% | not timed | not timed | 0.01 ± 1.1% | 0.01 ± 16.5% | not timed | not timed | 0.03 ± 73.6% | | 0.99 | 3.07 | 4.10 |
| dictionary/compile/english-15 | 1 | 0.34 ± 22.5% | not timed | not timed | 0.07 ± 0.7% | 0.10 ± 10.0% | not timed | not timed | 0.35 ± 1.7% | | 0.99 | 4.89 | 3.35 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 3.8% | not timed | not timed | 0.02 ± 0.6% | 35.28 ± 10.2% | not timed | not timed | 0.22 ± 16.1% | | 1.04 | 12.13 | 0.0065 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.56 ± 6.1% | not timed | not timed | 11.50 ± 0.4% | 54.35 ± 19.7% | not timed | not timed | 46.52 ± 2.6% | | 1.00 | 4.05 | 0.86 |
| reported/i787-keywords/compile | 1 | 35.75 ± 16.3% | not timed | not timed | 2.11 ± 0.7% | 17.27 ± 28.6% | not timed | not timed | 35.82 ± 4.3% | | 1.00 | 16.98 | 2.07 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 367.13 ± 1.6% | not timed | not timed | 122.92 ± 0.3% | 566.83 ± 13.7% | not timed | not timed | 371.59 ± 2.5% | | 0.99 | 2.99 | 0.65 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.54 ± 2.0% | not timed | not timed | 4.04 ± 0.5% | 43.83 ± 13.6% | not timed | not timed | 46.13 ± 23.6% | | 0.99 | 11.26 | 1.04 |
| unicode/compile/one-letter | 53 | 6.39 ± 9.9% | not timed | not timed | 4.52 ± 0.4% | 64.84 ± 7.7% | not timed | not timed | 6.58 ± 3.7% | | 0.97 | 1.41 | 0.0986 |
| unicode/compile/fifty-letters | 1 | 1.02 ± 9.5% | not timed | not timed | 0.10 ± 0.6% | 67.07 ± 13.3% | not timed | not timed | 1.01 ± 18.1% | | 1.01 | 10.34 | 0.0152 |
| unicode/compile/fifty-letters-ascii | 1 | 223.94 ± 6.0% | not timed | not timed | 52.46 ± 0.1% | 179.41 ± 15.1% | not timed | not timed | 227.76 ± 3.8% | | 0.98 | 4.27 | 1.25 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 352.88 ± 17.2% | not timed | not timed | 47.19 ± 0.4% | 675.20 ± 27.3% | not timed | not timed | 354.48 ± 2.6% | | 1.00 | 7.48 | 0.52 |
| unicode/compile/match-every-line-ascii | 4 | 622.29 ± 21.3% | not timed | not timed | 144.20 ± 0.3% | 669.28 ± 32.0% | not timed | not timed | 623.83 ± 3.5% | | 1.00 | 4.32 | 0.93 |
| unicode/compile/negated-class-matches-codepoint | 1 | 311.05 ± 13.4% | not timed | not timed | 51.21 ± 0.3% | 1245.72 ± 15.9% | not timed | not timed | 311.42 ± 1.9% | | 1.00 | 6.07 | 0.25 |
| wild/bibleref/compile | 3 | 5.77 ± 21.5% | not timed | not timed | 1.93 ± 0.5% | 31.51 ± 15.6% | not timed | not timed | 5.81 ± 15.9% | | 0.99 | 2.99 | 0.18 |
| wild/url/compile | 1 | 0.54 ± 13.8% | not timed | not timed | 0.14 ± 0.9% | 0.42 ± 19.3% | not timed | not timed | 0.55 ± 15.8% | | 0.99 | 3.76 | 1.28 |

