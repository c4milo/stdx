# bench-regex

| Field | Value |
|---|---|
| Commit | e80c806c |
| Version | v0.14.0+39 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-V3 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/52969248127 |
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
| literal: a word | 217 | 21762.40 ± 0.1% | 12524.47 ± 0.2% | 41.55 ± 0.1% | 19110.58 ± 0.1% | 12235.85 ± 1.7% | 21.14 ± 0.2% | 127.45 ± 0.1% | 21765.42 ± 0.0% | 1.74 | 1.00 | 1.14 | 1.78 |
| literal: a word that is not there | 0 | 24699.76 ± 0.0% | 11774.46 ± 0.2% | 41.66 ± 0.1% | 20379.85 ± 0.1% | 28735.26 ± 0.3% | 20.99 ± 0.1% | 121.95 ± 1.1% | 24698.73 ± 0.1% | 2.10 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7099.04 ± 0.8% | 2169.87 ± 1.0% | 19.89 ± 0.3% | 3841.39 ± 0.2% | 29.74 ± 0.6% | 6.25 ± 0.0% | 10.11 ± 3.7% | 7093.65 ± 0.9% | 3.27 | 1.00 | 1.85 | 238.70 |
| literal: a word in any case | 217 | 14233.32 ± 0.0% | 2307.32 ± 1.5% | 29.39 ± 0.2% | 3841.96 ± 0.1% | 56.34 ± 0.3% | refused | differs | 14235.61 ± 0.1% | 6.17 | 1.00 | 3.70 | 252.63 |
| literal: an href attribute | 33 | 19063.97 ± 0.4% | 626.38 ± 1.0% | 39.04 ± 0.3% | 18051.97 ± 0.4% | 2255.27 ± 7.1% | 16.22 ± 0.2% | 112.91 ± 0.7% | 18998.47 ± 0.3% | 30.44 | 1.00 | 1.06 | 8.45 |
| literal: a word, second text | 123 | 22693.47 ± 0.2% | 6547.95 ± 3.1% | 40.91 ± 0.3% | 18943.18 ± 0.1% | 9535.23 ± 3.2% | 24.12 ± 0.1% | 109.22 ± 0.7% | 22704.03 ± 0.3% | 3.47 | 1.00 | 1.20 | 2.38 |
| class: two capitalized words | 1331 | 1272.06 ± 1.4% | 626.00 ± 0.4% | 38.66 ± 0.3% | 570.23 ± 0.6% | 51.48 ± 0.1% | 17.70 ± 0.1% | 97.32 ± 0.2% | 1275.56 ± 1.1% | 2.03 | 1.00 | 2.23 | 24.71 |
| class: a word that ends in ing | 3399 | 593.18 ± 0.3% | 591.33 ± 0.3% | 26.68 ± 0.5% | 533.58 ± 0.2% | 37.64 ± 10.9% | 9.64 ± 0.1% | 28.02 ± 0.2% | 594.97 ± 0.5% | 1.00 | 1.00 | 1.11 | 15.76 |
| class: a word in capitals | 2332 | 1792.15 ± 0.4% | 623.60 ± 0.3% | 40.36 ± 0.1% | 559.26 ± 0.4% | 55.12 ± 0.1% | 20.16 ± 0.0% | 120.78 ± 0.7% | 1795.26 ± 0.8% | 2.87 | 1.00 | 3.20 | 32.51 |
| class: a number | 8288 | 3544.01 ± 0.5% | 837.04 ± 0.2% | 40.83 ± 0.8% | 1970.64 ± 0.3% | 52.66 ± 10.3% | 0.67 ± 0.0% | 83.30 ± 0.4% | 3546.67 ± 1.2% | 4.23 | 1.00 | 1.80 | 67.30 |
| class: two capitalized words, second text | 5359 | 536.91 ± 0.9% | 540.55 ± 0.4% | 34.86 ± 0.1% | 478.48 ± 0.2% | 43.65 ± 18.0% | 20.13 ± 0.2% | 90.07 ± 0.3% | 537.07 ± 1.2% | 0.99 | 1.00 | 1.12 | 12.30 |
| other: a word between two words | 6104 | 798.49 ± 0.3% | 625.05 ± 0.5% | 34.73 ± 0.1% | 749.70 ± 0.3% | 133.26 ± 11.5% | 13.67 ± 0.1% | 100.62 ± 0.4% | 799.84 ± 1.0% | 1.28 | 1.00 | 1.07 | 5.99 |
| other: a number before a unit, second text | 1481 | 7776.99 ± 0.5% | 1381.93 ± 0.3% | 39.19 ± 0.0% | 7547.59 ± 0.4% | 52.52 ± 14.9% | 21.64 ± 0.1% | 94.61 ± 0.2% | 7776.79 ± 0.5% | 5.63 | 1.00 | 1.03 | 148.08 |
| other: a heading's start tag | 110 | 16160.03 ± 0.1% | 747.19 ± 0.3% | 41.00 ± 0.1% | 1782.61 ± 0.5% | 1632.06 ± 7.1% | 19.66 ± 0.3% | 128.66 ± 0.1% | 16157.21 ± 0.1% | 21.63 | 1.00 | 9.07 | 9.90 |
| other: a whole word | 217 | 18841.85 ± 0.3% | 619.03 ± 0.4% | 40.26 ± 1.1% | 16234.80 ± 0.3% | 65.33 ± 0.1% | 18.04 ± 0.4% | 77.00 ± 0.2% | 18873.09 ± 0.2% | 30.44 | 1.00 | 1.16 | 288.43 |
| other: a line's first word, second text | 3716 | 3437.54 ± 6.5% | 620.17 ± 0.2% | 44.75 ± 0.7% | 2238.53 ± 0.6% | 85.56 ± 5.5% | refused | refused | 3523.50 ± 6.9% | 5.54 | 0.98 | 1.54 | 40.18 |
| other: fourteen octets before an x | 87 | 28672.21 ± 0.3% | 336.51 ± 0.2% | 10.79 ± 0.2% | 4418.44 ± 0.4% | 13.18 ± 0.2% | differs | 26.08 ± 0.3% | 28724.11 ± 0.4% | 85.20 | 1.00 | 6.49 | 2175.51 |
| other: a Greek word | 21815 | 543.42 ± 0.1% | 412.49 ± 0.1% | 53.31 ± 0.1% | 302.11 ± 0.2% | 54.40 ± 4.9% | differs | refused | 545.66 ± 0.2% | 1.32 | 1.00 | 1.80 | 9.99 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.16 ± 0.1% | 33.13 ± 0.2% | 1.33 ± 0.2% | 19.12 ± 0.2% | 3.44 ± 0.3% | differs | 5.74 ± 0.5% | 33.27 ± 0.3% | 1.00 | 1.00 | 1.73 | 9.63 |
| a UUID | 32895 | 28.08 ± 0.1% | 28.18 ± 0.1% | 1.09 ± 0.5% | 14.54 ± 0.4% | 3.50 ± 0.3% | 0.87 ± 0.1% | 4.70 ± 0.9% | 28.08 ± 0.2% | 1.00 | 1.00 | 1.93 | 8.03 |
| an IPv4 address | 33176 | 43.95 ± 0.3% | 44.14 ± 0.3% | 2.96 ± 0.2% | 28.07 ± 0.2% | 8.35 ± 0.8% | differs | 5.95 ± 0.4% | 43.98 ± 0.6% | 1.00 | 1.00 | 1.57 | 5.26 |
| a date and time | 32954 | 38.73 ± 0.3% | 38.69 ± 0.2% | 2.18 ± 0.2% | 20.98 ± 0.2% | 9.35 ± 0.1% | 1.57 ± 0.0% | 9.75 ± 0.2% | 38.71 ± 0.5% | 1.00 | 1.00 | 1.85 | 4.14 |
| a field path | 32606 | 37.01 ± 0.2% | 37.08 ± 0.3% | 1.51 ± 0.2% | 22.45 ± 0.1% | 4.31 ± 0.2% | differs | 3.95 ± 0.2% | 37.04 ± 0.5% | 1.00 | 1.00 | 1.65 | 8.60 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 13.89 ± 0.2% | 14.03 ± 0.2% | 14.06 ± 0.2% | 13.79 ± 0.0% | 6.65 ± 1.2% | 1.18 ± 0.4% | none | 14.03 ± 0.2% | 0.99 | 0.99 | 1.01 | 2.09 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 296.30 ± 1.1% | 296.25 ± 0.9% | 345.33 ± 0.1% | 110.73 ± 1.2% | 290.53 ± 1.7% | 609.48 ± 4.5% | 4524.30 ± 0.6% | 296.10 ± 0.2% | 1.00 | 1.00 | 2.68 | 1.02 |
| a UUID | 62 | 210.29 ± 0.5% | 210.68 ± 0.4% | 234.89 ± 0.4% | 56.14 ± 0.8% | 134.68 ± 0.4% | 239.78 ± 1.1% | 5781.25 ± 0.8% | 210.21 ± 0.4% | 1.00 | 1.00 | 3.75 | 1.56 |
| an IPv4 address | 29 | 521.03 ± 1.1% | 520.22 ± 1.0% | 694.59 ± 0.1% | 97.43 ± 0.1% | 179.61 ± 1.7% | 402.79 ± 0.1% | 9987.53 ± 3.0% | 520.43 ± 0.6% | 1.00 | 1.00 | 5.35 | 2.90 |
| a date and time | 56 | 326.18 ± 0.4% | 326.14 ± 0.6% | 387.47 ± 0.1% | 92.74 ± 1.2% | 188.18 ± 1.1% | 403.86 ± 1.9% | 6857.33 ± 1.9% | 325.67 ± 1.3% | 1.00 | 1.00 | 3.52 | 1.73 |
| a field path | 39 | 315.45 ± 0.2% | 316.06 ± 0.3% | 372.09 ± 0.2% | 101.99 ± 1.4% | 265.80 ± 1.5% | 630.46 ± 1.6% | 5816.12 ± 4.4% | 316.02 ± 0.5% | 1.00 | 1.00 | 3.09 | 1.19 |
| literal: a word | 7 | 710.85 ± 1.1% | 759.64 ± 1.3% | 1195.75 ± 0.1% | 623.28 ± 0.2% | 842.65 ± 0.7% | 1259.05 ± 0.4% | 34286.63 ± 1.5% | 711.58 ± 1.3% | 0.94 | 1.00 | 1.14 | 0.84 |
| literal: a word that is not there | 8 | 675.39 ± 0.1% | 725.41 ± 0.6% | 1110.77 ± 0.2% | 577.66 ± 0.1% | 808.27 ± 0.9% | 1185.73 ± 0.5% | 33437.85 ± 0.7% | 674.66 ± 0.2% | 0.93 | 1.00 | 1.17 | 0.84 |
| literal: one of four words | 26 | 282.08 ± 0.4% | 426.07 ± 0.6% | 534.99 ± 0.8% | 55.35 ± 0.3% | 322.29 ± 1.2% | 459.89 ± 1.2% | 21901.32 ± 0.7% | 282.48 ± 0.3% | 0.66 | 1.00 | 5.10 | 0.88 |
| literal: a word in any case | 11 | 540.07 ± 0.8% | 573.40 ± 0.6% | 791.95 ± 0.3% | 17.69 ± 0.1% | 875.05 ± 1.0% | refused | 29351.06 ± 1.3% | 540.77 ± 0.4% | 0.94 | 1.00 | 30.52 | 0.62 |
| literal: an href attribute | 12 | 373.64 ± 0.1% | 386.23 ± 0.2% | 474.67 ± 0.1% | 44.60 ± 1.2% | 645.57 ± 1.1% | 1025.90 ± 0.3% | 26840.13 ± 0.2% | 374.45 ± 0.2% | 0.97 | 1.00 | 8.38 | 0.58 |
| literal: a word, second text | 10 | 608.71 ± 0.6% | 660.94 ± 0.8% | 967.09 ± 0.0% | 538.36 ± 0.1% | 708.26 ± 0.7% | 1041.98 ± 0.2% | 32290.13 ± 0.1% | 608.19 ± 1.0% | 0.92 | 1.00 | 1.13 | 0.86 |
| class: two capitalized words | 23 | 539.57 ± 0.1% | 567.21 ± 0.7% | 777.65 ± 0.1% | 130.18 ± 0.1% | 672.52 ± 2.1% | 965.39 ± 0.4% | 7840.33 ± 3.8% | 539.78 ± 0.1% | 0.95 | 1.00 | 4.14 | 0.80 |
| class: a word that ends in ing | 9 | 693.32 ± 0.2% | 768.25 ± 0.7% | 1212.16 ± 0.3% | 170.32 ± 1.3% | 982.13 ± 88.4% | 1499.35 ± 0.3% | 19943.61 ± 2.3% | 693.92 ± 0.1% | 0.90 | 1.00 | 4.07 | 0.71 |
| class: a word in capitals | 16 | 653.53 ± 0.2% | 692.40 ± 0.8% | 1041.68 ± 0.2% | 174.38 ± 2.0% | 982.06 ± 0.6% | 1361.34 ± 0.4% | 10359.46 ± 0.7% | 653.87 ± 1.1% | 0.94 | 1.00 | 3.75 | 0.67 |
| class: a number | 6 | 853.35 ± 0.1% | 923.55 ± 0.3% | 1650.41 ± 0.1% | 47.56 ± 1.0% | 1807.22 ± 0.5% | 2509.77 ± 1.5% | 29465.24 ± 0.5% | 853.00 ± 0.1% | 0.92 | 1.00 | 17.94 | 0.47 |
| class: two capitalized words, second text | 23 | 538.58 ± 0.8% | 565.72 ± 0.4% | 776.07 ± 0.4% | 128.93 ± 2.8% | 670.35 ± 1.1% | 960.75 ± 0.8% | 7813.74 ± 3.6% | 538.73 ± 0.1% | 0.95 | 1.00 | 4.18 | 0.80 |
| other: a word between two words | 13 | 607.41 ± 0.6% | 630.35 ± 0.9% | 900.65 ± 0.1% | 169.50 ± 0.6% | 652.38 ± 0.9% | 1053.67 ± 0.4% | 18242.78 ± 2.0% | 607.37 ± 0.7% | 0.96 | 1.00 | 3.58 | 0.93 |
| other: a number before a unit, second text | 15 | 530.82 ± 1.0% | 578.01 ± 0.9% | 802.29 ± 0.4% | 45.24 ± 0.3% | 828.62 ± 1.7% | 1192.24 ± 0.4% | 20053.51 ± 2.5% | 531.87 ± 0.4% | 0.92 | 1.00 | 11.73 | 0.64 |
| other: a heading's start tag | 13 | 392.91 ± 0.2% | 401.48 ± 0.5% | 497.93 ± 0.3% | 42.26 ± 1.8% | 807.87 ± 1.5% | 1129.58 ± 1.6% | 23488.18 ± 0.5% | 393.22 ± 0.2% | 0.98 | 1.00 | 9.30 | 0.49 |
| other: a whole word | 11 | 640.38 ± 0.5% | 678.35 ± 0.5% | 998.14 ± 0.3% | 149.77 ± 0.5% | 741.51 ± 0.8% | 1063.47 ± 0.8% | 34125.80 ± 0.3% | 641.07 ± 0.2% | 0.94 | 1.00 | 4.28 | 0.86 |
| other: a line's first word, second text | 17 | 646.56 ± 1.2% | 686.05 ± 0.6% | 1031.20 ± 0.1% | 165.24 ± 0.6% | 911.34 ± 2.3% | refused | refused | 648.10 ± 1.5% | 0.94 | 1.00 | 3.91 | 0.71 |
| other: fourteen octets before an x | 16 | 132.90 ± 0.1% | 181.10 ± 0.5% | 200.94 ± 0.5% | 16.12 ± 0.6% | 588.64 ± 1.2% | 548.03 ± 0.6% | 16163.12 ± 3.4% | 133.07 ± 0.4% | 0.73 | 1.00 | 8.25 | 0.23 |
| other: a Greek word | 8 | 621.16 ± 0.3% | 788.35 ± 0.5% | 1270.12 ± 0.6% | 53.95 ± 0.2% | 1791.17 ± 1.6% | 2236.26 ± 0.4% | refused | 622.10 ± 0.1% | 0.79 | 1.00 | 11.51 | 0.35 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22307.80 ± 0.1% | not timed | not timed | 17707.75 ± 0.3% | 3075.95 ± 14.5% | not timed | not timed | 22308.58 ± 0.1% | | 1.00 | 1.26 | 7.25 |
| 01-literal/sherlock-casei-en | 522 | 14019.40 ± 0.1% | not timed | not timed | 3614.19 ± 0.1% | 41.90 ± 8.0% | not timed | not timed | 14023.49 ± 0.3% | | 1.00 | 3.88 | 334.62 |
| 01-literal/sherlock-ru | 724 | 22296.50 ± 0.1% | not timed | not timed | 17932.27 ± 0.1% | 1936.93 ± 6.2% | not timed | not timed | 22310.61 ± 0.3% | | 1.00 | 1.24 | 11.51 |
| 01-literal/sherlock-casei-ru | 746 | 6182.65 ± 0.3% | not timed | not timed | 3392.43 ± 0.4% | 42.54 ± 0.2% | not timed | not timed | 6176.10 ± 0.1% | | 1.00 | 1.82 | 145.34 |
| 01-literal/sherlock-zh | 30 | 22940.44 ± 0.2% | not timed | not timed | 19827.22 ± 0.0% | 3052.02 ± 38.4% | not timed | not timed | 22950.92 ± 0.1% | | 1.00 | 1.16 | 7.52 |
| 02-literal-alternate/sherlock-en | 714 | 6897.40 ± 0.6% | not timed | not timed | 3805.88 ± 0.0% | 22.72 ± 1.4% | not timed | not timed | 6894.62 ± 0.4% | | 1.00 | 1.81 | 303.54 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2533.02 ± 16.8% | not timed | not timed | 798.03 ± 0.1% | 14.30 ± 0.4% | not timed | not timed | 2522.33 ± 6.5% | | 1.00 | 3.17 | 177.08 |
| 02-literal-alternate/sherlock-ru | 899 | 5814.16 ± 0.9% | not timed | not timed | 3206.17 ± 1.4% | 29.79 ± 0.3% | not timed | not timed | 5825.57 ± 0.5% | | 1.00 | 1.81 | 195.18 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2159.46 ± 5.9% | not timed | not timed | 1273.58 ± 0.9% | 11.88 ± 0.8% | not timed | not timed | 2215.26 ± 2.9% | | 0.97 | 1.70 | 181.77 |
| 02-literal-alternate/sherlock-zh | 207 | 7621.64 ± 0.2% | not timed | not timed | 3966.38 ± 0.1% | 42.13 ± 0.3% | not timed | not timed | 7622.63 ± 0.1% | | 1.00 | 1.92 | 180.90 |
| 03-date/ascii | 111817 | 142.92 ± 0.7% | not timed | not timed | 106.75 ± 0.2% | 0.30 ± 3.7% | not timed | not timed | 143.23 ± 0.6% | | 1.00 | 1.34 | 478.78 |
| 04-ruff-noqa/real | 84 | 546.12 ± 0.1% | not timed | not timed | 506.40 ± 0.1% | 23.87 ± 0.8% | not timed | not timed | 547.12 ± 0.3% | | 1.00 | 1.08 | 22.88 |
| 04-ruff-noqa/tweaked | 44 | 1042.67 ± 0.4% | not timed | not timed | 526.03 ± 0.1% | 457.35 ± 0.5% | not timed | not timed | 1041.19 ± 0.2% | | 1.00 | 1.98 | 2.28 |
| 05-lexer-veryl/single | 124800 | 7.30 ± 2.7% | not timed | not timed | 6.90 ± 0.2% | 0.30 ± 7.0% | not timed | not timed | 7.32 ± 0.4% | | 1.00 | 1.06 | 24.65 |
| 06-cloud-flare-redos/original | 107 | 467.02 ± 0.2% | not timed | not timed | 233.07 ± 0.0% | 29.20 ± 0.3% | not timed | not timed | 466.43 ± 0.2% | | 1.00 | 2.00 | 15.99 |
| 06-cloud-flare-redos/simplified-short | 102 | 464.28 ± 0.4% | not timed | not timed | 236.45 ± 0.2% | 31.14 ± 0.2% | not timed | not timed | 464.89 ± 0.4% | | 1.00 | 1.96 | 14.91 |
| 06-cloud-flare-redos/simplified-long | 10000 | 586.72 ± 1.1% | not timed | not timed | 264.30 ± 0.2% | 32.74 ± 0.2% | not timed | not timed | 584.79 ± 1.2% | | 1.00 | 2.22 | 17.92 |
| 07-unicode-character-data/parse-line | 558784 | 288.13 ± 1.3% | not timed | not timed | 206.68 ± 0.5% | 57.04 ± 6.3% | not timed | not timed | 288.72 ± 1.5% | | 1.00 | 1.39 | 5.05 |
| 08-words/all-english | 56691 | 144.03 ± 1.0% | not timed | not timed | 86.24 ± 0.2% | 16.08 ± 8.2% | not timed | not timed | 144.68 ± 1.1% | | 1.00 | 1.67 | 8.96 |
| 08-words/long-english | 839 | 636.06 ± 0.3% | not timed | not timed | 575.91 ± 0.4% | 42.23 ± 0.7% | not timed | not timed | 637.03 ± 0.4% | | 1.00 | 1.10 | 15.06 |
| 09-aws-keys/full | 0 | 1085.68 ± 0.3% | not timed | not timed | 562.96 ± 0.2% | 77.14 ± 3.4% | not timed | not timed | 1087.49 ± 0.3% | | 1.00 | 1.93 | 14.07 |
| 09-aws-keys/quick | 0 | 1251.69 ± 0.2% | not timed | not timed | 1085.53 ± 0.0% | 536.65 ± 1.7% | not timed | not timed | 1253.72 ± 0.4% | | 1.00 | 1.15 | 2.33 |
| 10-bounded-repeat/letters-en | 1833 | 685.90 ± 2.2% | not timed | not timed | 577.56 ± 1.3% | 27.05 ± 0.5% | not timed | not timed | 687.20 ± 1.6% | | 1.00 | 1.19 | 25.36 |
| 10-bounded-repeat/letters-ru | 3475 | 568.32 ± 4.0% | not timed | not timed | 526.45 ± 4.2% | 29.07 ± 13.8% | not timed | not timed | 568.39 ± 2.5% | | 1.00 | 1.08 | 19.55 |
| 10-bounded-repeat/context | 53 | 137.87 ± 2.4% | not timed | not timed | 80.42 ± 0.3% | 26.52 ± 0.4% | not timed | not timed | 138.65 ± 2.0% | | 0.99 | 1.71 | 5.20 |
| 10-bounded-repeat/capitals | 11 | 652.13 ± 7.2% | not timed | not timed | 596.03 ± 0.4% | 46.32 ± 4.6% | not timed | not timed | 654.37 ± 6.3% | | 1.00 | 1.09 | 14.08 |
| 11-unstructured-to-json/extract | 600 | 110.81 ± 0.8% | not timed | not timed | 86.71 ± 0.1% | 58.98 ± 1.4% | not timed | not timed | 111.15 ± 0.7% | | 1.00 | 1.28 | 1.88 |
| 12-dictionary/single | 1 | 584.93 ± 1.5% | not timed | not timed | 541.22 ± 0.2% | 0.59 ± 0.1% | not timed | not timed | 583.10 ± 1.6% | | 1.00 | 1.08 | 999.10 |
| 14-quadratic/1x | 100 | 32.79 ± 0.4% | not timed | not timed | 12.39 ± 0.1% | 1.17 ± 0.6% | not timed | not timed | 32.90 ± 0.6% | | 1.00 | 2.65 | 27.95 |
| 14-quadratic/2x | 200 | 30.24 ± 0.6% | not timed | not timed | 6.16 ± 1.1% | 0.64 ± 0.5% | not timed | not timed | 30.29 ± 0.3% | | 1.00 | 4.91 | 47.42 |
| 14-quadratic/10x | 1000 | 17.58 ± 0.2% | not timed | not timed | 1.20 ± 0.2% | 0.14 ± 1.8% | not timed | not timed | 17.59 ± 1.1% | | 1.00 | 14.66 | 127.51 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.38 ± 0.7% | not timed | not timed | 0.39 ± 0.7% | 0.74 ± 1.2% | not timed | not timed | 1.38 ± 0.4% | | 1.00 | 3.54 | 1.88 |
| 04-ruff-noqa/compile-real | 1 | 132.64 ± 2.1% | not timed | not timed | 15.96 ± 0.6% | 189.75 ± 0.9% | not timed | not timed | 133.05 ± 0.4% | | 1.00 | 8.31 | 0.70 |
| 05-lexer-veryl/compile-single | 1 | 16.94 ± 1.0% | not timed | not timed | 3.12 ± 0.6% | 8.89 ± 2.5% | not timed | not timed | 16.94 ± 0.4% | | 1.00 | 5.44 | 1.91 |
| 07-unicode-character-data/compile | 1 | 136.70 ± 0.3% | not timed | not timed | 32.21 ± 0.5% | 49.22 ± 1.6% | not timed | not timed | 136.25 ± 0.9% | | 1.00 | 4.24 | 2.78 |
| 09-aws-keys/compile-full | 1 | 68.98 ± 1.6% | not timed | not timed | 9.61 ± 0.7% | 31.80 ± 2.2% | not timed | not timed | 68.79 ± 0.4% | | 1.00 | 7.18 | 2.17 |
| 09-aws-keys/compile-quick | 1 | 235.13 ± 1.3% | not timed | not timed | 56.64 ± 0.2% | 180.03 ± 1.6% | not timed | not timed | 234.63 ± 0.6% | | 1.00 | 4.15 | 1.31 |
| 10-bounded-repeat/compile-context | 1 | 90.20 ± 1.0% | not timed | not timed | 12.42 ± 0.1% | 21.44 ± 0.9% | not timed | not timed | 90.12 ± 0.4% | | 1.00 | 7.26 | 4.21 |
| 10-bounded-repeat/compile-capitals | 1 | 106.00 ± 0.9% | not timed | not timed | 9.15 ± 0.3% | 31.56 ± 0.7% | not timed | not timed | 105.91 ± 1.5% | | 1.00 | 11.59 | 3.36 |
| 11-unstructured-to-json/compile | 1 | 211.76 ± 0.4% | not timed | not timed | 51.60 ± 0.4% | 93.84 ± 1.2% | not timed | not timed | 211.35 ± 1.2% | | 1.00 | 4.10 | 2.26 |
| 12-dictionary/compile-single | 1 | 0.41 ± 2.5% | not timed | not timed | 0.08 ± 0.5% | 0.13 ± 13.7% | not timed | not timed | 0.41 ± 2.0% | | 0.99 | 5.17 | 3.25 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 10.30 ± 2.7% | not timed | not timed | 7.79 ± 0.7% | 0.82 ± 8.9% | not timed | not timed | 10.29 ± 1.7% | | 1.00 | 1.32 | 12.58 |
| dictionary/search/english-10 | 690 | 463.98 ± 6.4% | not timed | not timed | 194.19 ± 2.6% | 0.01 ± 0.2% | not timed | not timed | 465.64 ± 6.7% | | 1.00 | 2.39 | 42683.96 |
| dictionary/search/english-15 | 15 | 581.77 ± 1.8% | not timed | not timed | 541.02 ± 0.2% | 0.56 ± 0.2% | not timed | not timed | 581.28 ± 1.7% | | 1.00 | 1.08 | 1040.83 |
| folly/awyer-inn-busted | 1 | 32945.92 ± 0.1% | not timed | not timed | 149.04 ± 0.1% | 54.82 ± 0.1% | not timed | not timed | 33024.64 ± 0.2% | | 1.00 | 221.05 | 600.99 |
| folly/literal-never-match-rare | 0 | 24545.68 ± 0.9% | not timed | not timed | 20293.55 ± 0.4% | 38756.01 ± 0.8% | not timed | not timed | 24424.96 ± 0.7% | | 1.00 | 1.21 | 0.63 |
| folly/literal-never-match-frequent | 0 | 14890.69 ± 9.7% | not timed | not timed | 20262.10 ± 0.4% | 2021.67 ± 0.3% | not timed | not timed | 15085.18 ± 10.2% | | 0.99 | 0.73 | 7.37 |
| folly/literal-never-match-tricksy | 1 | 11210.12 ± 0.0% | not timed | not timed | 5620.69 ± 1.7% | 2181.59 ± 8.8% | not timed | not timed | 11213.01 ± 0.1% | | 1.00 | 1.99 | 5.14 |
| grep/every-line | 239963 | 1464.94 ± 4.2% | not timed | not timed | 1058.28 ± 0.1% | 432.92 ± 16.5% | not timed | not timed | 1464.61 ± 2.0% | | 1.00 | 1.38 | 3.38 |
| grep/long-words-ascii | 5073 | 583.15 ± 0.1% | not timed | not timed | 497.20 ± 0.1% | 59.88 ± 6.9% | not timed | not timed | 582.98 ± 0.4% | | 1.00 | 1.17 | 9.74 |
| imported/leipzig/twain | 811 | 22659.73 ± 1.1% | not timed | not timed | 19753.38 ± 0.6% | 12274.54 ± 9.1% | not timed | not timed | 22628.03 ± 0.7% | | 1.00 | 1.15 | 1.85 |
| imported/leipzig/twain-insensitive | 965 | 10152.39 ± 3.6% | not timed | not timed | 4010.69 ± 0.8% | 52.21 ± 0.2% | not timed | not timed | 10230.49 ± 2.1% | | 0.99 | 2.53 | 194.47 |
| imported/leipzig/shing | 1540 | 17175.43 ± 7.8% | not timed | not timed | 14412.74 ± 0.4% | 44.38 ± 0.1% | not timed | not timed | 17732.31 ± 6.9% | | 0.97 | 1.19 | 387.02 |
| imported/leipzig/huck-saw | 262 | 7798.82 ± 3.0% | not timed | not timed | 5281.05 ± 0.5% | 43.26 ± 0.1% | not timed | not timed | 7969.68 ± 3.9% | | 0.98 | 1.48 | 180.26 |
| imported/leipzig/word-ending-nn | 262 | 612.45 ± 1.2% | not timed | not timed | 590.65 ± 1.0% | 33.39 ± 0.1% | not timed | not timed | 616.28 ± 0.6% | | 0.99 | 1.04 | 18.34 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11594.23 ± 1.4% | not timed | not timed | 4686.93 ± 0.2% | 14.17 ± 0.2% | not timed | not timed | 11647.77 ± 1.4% | | 1.00 | 2.47 | 818.46 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7409.82 ± 3.7% | not timed | not timed | 5204.48 ± 0.8% | 22.76 ± 1.3% | not timed | not timed | 7621.91 ± 3.4% | | 0.97 | 1.42 | 325.51 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4036.66 ± 2.3% | not timed | not timed | 503.63 ± 0.9% | 14.12 ± 0.0% | not timed | not timed | 4112.23 ± 2.5% | | 0.98 | 8.02 | 285.84 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7000.72 ± 3.9% | not timed | not timed | 591.53 ± 0.9% | 14.68 ± 0.4% | not timed | not timed | 7235.68 ± 3.7% | | 0.97 | 11.83 | 476.75 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6864.09 ± 3.4% | not timed | not timed | 590.62 ± 0.3% | 12.22 ± 0.0% | not timed | not timed | 7073.81 ± 3.5% | | 0.97 | 11.62 | 561.48 |
| imported/leipzig/tom-river | 2 | 6300.87 ± 3.3% | not timed | not timed | 4977.28 ± 0.2% | 41.83 ± 0.0% | not timed | not timed | 6426.69 ± 2.6% | | 0.98 | 1.27 | 150.62 |
| imported/leipzig/ing | 78424 | 610.57 ± 1.6% | not timed | not timed | 550.60 ± 0.6% | 35.62 ± 4.1% | not timed | not timed | 610.86 ± 1.5% | | 1.00 | 1.11 | 17.14 |
| imported/leipzig/ing-whitespace | 55248 | 1904.17 ± 1.3% | not timed | not timed | 2250.47 ± 0.6% | 27.05 ± 3.6% | not timed | not timed | 1915.16 ± 0.8% | | 0.99 | 0.85 | 70.40 |
| imported/leipzig/awyer-inn | 209 | 6072.48 ± 1.1% | not timed | not timed | 4030.95 ± 0.3% | 29.91 ± 0.0% | not timed | not timed | 6136.45 ± 1.3% | | 0.99 | 1.51 | 203.00 |
| imported/leipzig/quotes-bounded | 8886 | 2462.91 ± 0.7% | not timed | not timed | 3075.34 ± 0.2% | 48.71 ± 0.1% | not timed | not timed | 2466.55 ± 0.6% | | 1.00 | 0.80 | 50.56 |
| imported/leipzig/non-ascii-alternate | 2 | 12170.59 ± 2.0% | not timed | not timed | 5349.39 ± 1.1% | 67.13 ± 0.1% | not timed | not timed | 12306.23 ± 1.8% | | 0.99 | 2.28 | 181.30 |
| imported/leipzig/math-symbols | 69 | 2770.88 ± 1.2% | not timed | not timed | 592.90 ± 0.8% | 46.82 ± 0.1% | not timed | not timed | 2786.16 ± 1.1% | | 0.99 | 4.67 | 59.19 |
| imported/leipzig/bounded-strings-ending-z | 0 | 601.10 ± 0.5% | not timed | not timed | 591.45 ± 0.6% | 30.78 ± 0.0% | not timed | not timed | 612.47 ± 0.6% | | 0.98 | 1.02 | 19.53 |
| imported/lh3lh3-reb/uri | 17549 | 1191.79 ± 0.2% | not timed | not timed | 1200.85 ± 0.2% | 34.44 ± 2.7% | not timed | not timed | 1191.68 ± 0.2% | | 1.00 | 0.99 | 34.61 |
| imported/lh3lh3-reb/email | 15057 | 1580.22 ± 0.5% | not timed | not timed | 1245.41 ± 0.2% | 38.24 ± 2.4% | not timed | not timed | 1578.19 ± 0.8% | | 1.00 | 1.27 | 41.33 |
| imported/lh3lh3-reb/date | 668 | 1300.72 ± 0.6% | not timed | not timed | 1107.66 ± 0.2% | 58.57 ± 3.9% | not timed | not timed | 1303.85 ± 0.6% | | 1.00 | 1.17 | 22.21 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 762.35 ± 0.2% | not timed | not timed | 439.11 ± 0.2% | 19.71 ± 1.3% | not timed | not timed | 761.00 ± 0.1% | | 1.00 | 1.74 | 38.69 |
| imported/mariomka/email | 92 | 31925.43 ± 1.6% | not timed | not timed | 33348.11 ± 0.7% | 42.37 ± 0.1% | not timed | not timed | 32244.99 ± 1.7% | | 0.99 | 0.96 | 753.54 |
| imported/mariomka/uri | 5301 | 6218.66 ± 1.0% | not timed | not timed | 6343.77 ± 1.1% | 42.59 ± 0.1% | not timed | not timed | 6266.26 ± 0.9% | | 0.99 | 0.98 | 146.02 |
| imported/mariomka/ip | 5 | 2919.35 ± 3.2% | not timed | not timed | 3059.76 ± 0.2% | 27.67 ± 1.2% | not timed | not timed | 2922.27 ± 4.8% | | 1.00 | 0.95 | 105.50 |
| imported/rsc/no-exponential | 0 | 825.95 ± 0.1% | not timed | not timed | 374.49 ± 0.1% | 28.68 ± 0.3% | not timed | not timed | 828.08 ± 0.1% | | 1.00 | 2.21 | 28.80 |
| imported/rsc/literal | 1 | 3183.69 ± 6.9% | not timed | not timed | 1810.40 ± 0.2% | 258.40 ± 13.6% | not timed | not timed | 3186.77 ± 5.0% | | 1.00 | 1.76 | 12.32 |
| imported/rsc/not-literal | 2 | 1150.12 ± 1.3% | not timed | not timed | 930.66 ± 0.2% | 57.56 ± 8.5% | not timed | not timed | 1134.87 ± 0.1% | | 1.01 | 1.24 | 19.98 |
| imported/rsc/match-class | 1 | 2321.18 ± 0.4% | not timed | not timed | 2102.50 ± 0.2% | 75.65 ± 8.2% | not timed | not timed | 2306.56 ± 1.8% | | 1.01 | 1.10 | 30.68 |
| imported/rsc/match-class-in-range | 1 | 2316.05 ± 0.1% | not timed | not timed | 2796.37 ± 0.0% | 76.90 ± 8.3% | not timed | not timed | 2323.25 ± 1.3% | | 1.00 | 0.83 | 30.12 |
| imported/rsc/match-class-unicode | 1 | 594.51 ± 0.3% | not timed | not timed | 510.83 ± 0.3% | 83.06 ± 0.4% | not timed | not timed | 592.54 ± 0.6% | | 1.00 | 1.16 | 7.16 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1775.28 ± 4.2% | not timed | not timed | 1032.94 ± 0.1% | 308.46 ± 0.5% | not timed | not timed | 1775.92 ± 3.8% | | 1.00 | 1.72 | 5.76 |
| imported/rsc/anchored-literal-long-non-match | 0 | 26617.28 ± 4.1% | not timed | not timed | 15532.12 ± 0.1% | 4607.88 ± 0.7% | not timed | not timed | 26641.85 ± 6.2% | | 1.00 | 1.71 | 5.78 |
| imported/rsc/anchored-literal-short-match | 4 | 933.27 ± 2.1% | not timed | not timed | 507.30 ± 1.8% | 107.61 ± 4.4% | not timed | not timed | 958.35 ± 9.1% | | 0.97 | 1.84 | 8.67 |
| imported/rsc/anchored-literal-long-match | 4 | 13906.97 ± 6.7% | not timed | not timed | 7676.45 ± 0.2% | 1599.06 ± 4.0% | not timed | not timed | 14146.53 ± 8.1% | | 0.98 | 1.81 | 8.70 |
| imported/rsc/one-pass-short | 17 | 521.75 ± 5.5% | not timed | not timed | 234.68 ± 0.2% | 39.53 ± 13.4% | not timed | not timed | 532.70 ± 0.2% | | 0.98 | 2.22 | 13.20 |
| imported/rsc/one-pass-short-not | 17 | 328.48 ± 2.8% | not timed | not timed | 253.76 ± 0.2% | 38.88 ± 14.0% | not timed | not timed | 328.18 ± 7.6% | | 1.00 | 1.29 | 8.45 |
| imported/rsc/one-pass-long-prefix | 26 | 486.98 ± 1.9% | not timed | not timed | 290.86 ± 0.2% | 130.13 ± 8.9% | not timed | not timed | 488.60 ± 8.1% | | 1.00 | 1.67 | 3.74 |
| imported/rsc/one-pass-long-prefix-not | 26 | 482.70 ± 1.7% | not timed | not timed | 292.39 ± 0.0% | 86.87 ± 10.4% | not timed | not timed | 477.65 ± 2.3% | | 1.01 | 1.65 | 5.56 |
| imported/rsc/long-needle1 | 31 | 24548.04 ± 0.1% | not timed | not timed | 20285.57 ± 0.0% | 5.11 ± 0.4% | not timed | not timed | 24539.76 ± 0.1% | | 1.00 | 1.21 | 4806.69 |
| imported/rsc/long-needle2 | 31 | 24555.38 ± 0.0% | not timed | not timed | 275.16 ± 0.6% | 5.11 ± 0.3% | not timed | not timed | 24564.05 ± 0.1% | | 1.00 | 89.24 | 4808.57 |
| imported/rsc/easy0-32 | 26 | 1861.20 ± 1.8% | not timed | not timed | 1832.66 ± 0.1% | 183.19 ± 10.4% | not timed | not timed | 1859.93 ± 2.3% | | 1.00 | 1.02 | 10.16 |
| imported/rsc/easy0-1k | 26 | 15893.68 ± 1.9% | not timed | not timed | 13614.39 ± 0.1% | 2724.41 ± 16.2% | not timed | not timed | 16063.86 ± 0.2% | | 0.99 | 1.17 | 5.83 |
| imported/rsc/easy0-32k | 26 | 24321.84 ± 1.5% | not timed | not timed | 20082.03 ± 0.2% | 21885.61 ± 25.3% | not timed | not timed | 24316.47 ± 0.1% | | 1.00 | 1.21 | 1.11 |
| imported/rsc/easy0-1mb | 26 | 24713.19 ± 0.2% | not timed | not timed | 20397.28 ± 0.1% | 39480.60 ± 0.1% | not timed | not timed | 24713.79 ± 0.0% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 940.69 ± 8.1% | not timed | not timed | 696.60 ± 0.1% | 177.26 ± 7.8% | not timed | not timed | 950.16 ± 1.8% | | 0.99 | 1.35 | 5.31 |
| imported/rsc/easy1-1k | 19 | 19276.65 ± 1.8% | not timed | not timed | 14214.58 ± 0.1% | 3018.55 ± 7.3% | not timed | not timed | 19270.77 ± 2.3% | | 1.00 | 1.36 | 6.39 |
| imported/rsc/easy1-32k | 19 | 605302.07 ± 8.8% | not timed | not timed | 443794.61 ± 0.2% | 23362.94 ± 31.0% | not timed | not timed | 603191.00 ± 0.6% | | 1.00 | 1.36 | 25.91 |
| imported/rsc/easy1-1mb | 19 | 19450103.29 ± 1.2% | not timed | not timed | 14355184.84 ± 0.2% | 39583.48 ± 0.1% | not timed | not timed | 19415820.60 ± 1.0% | | 1.00 | 1.35 | 491.37 |
| imported/rsc/medium-32 | 27 | 858.19 ± 6.2% | not timed | not timed | 678.26 ± 0.2% | 91.78 ± 6.5% | not timed | not timed | 856.08 ± 0.6% | | 1.00 | 1.27 | 9.35 |
| imported/rsc/medium-1k | 27 | 15356.50 ± 0.4% | not timed | not timed | 12056.00 ± 0.1% | 91.93 ± 0.1% | not timed | not timed | 15348.25 ± 0.4% | | 1.00 | 1.27 | 167.05 |
| imported/rsc/medium-32k | 27 | 478739.49 ± 0.4% | not timed | not timed | 377017.70 ± 0.1% | 64.30 ± 0.2% | not timed | not timed | 479133.40 ± 0.6% | | 1.00 | 1.27 | 7444.92 |
| imported/rsc/medium-1mb | 27 | 15302935.57 ± 0.3% | not timed | not timed | 12021231.12 ± 0.2% | 64.49 ± 0.4% | not timed | not timed | 15400503.50 ± 0.6% | | 0.99 | 1.27 | 237296.21 |
| imported/rsc/hard-32 | 58 | 450.18 ± 0.3% | not timed | not timed | 407.07 ± 0.0% | 62.94 ± 8.7% | not timed | not timed | 445.84 ± 2.1% | | 1.01 | 1.11 | 7.15 |
| imported/rsc/hard-1k | 27 | 14912.48 ± 0.2% | not timed | not timed | 12061.52 ± 0.3% | 52.17 ± 0.1% | not timed | not timed | 14719.53 ± 0.2% | | 1.01 | 1.24 | 285.87 |
| imported/rsc/hard-32k | 27 | 463947.96 ± 0.2% | not timed | not timed | 380741.43 ± 0.1% | 39.21 ± 0.2% | not timed | not timed | 458955.24 ± 0.4% | | 1.01 | 1.22 | 11833.83 |
| imported/rsc/hard-1mb | 51 | 8985246.46 ± 0.3% | not timed | not timed | 8062993.00 ± 0.0% | 39.22 ± 0.1% | not timed | not timed | 8765247.56 ± 0.4% | | 1.03 | 1.11 | 229111.95 |
| imported/rsc/reallyhard0-32 | 58 | 298.55 ± 0.3% | not timed | not timed | 256.65 ± 0.1% | 63.07 ± 7.8% | not timed | not timed | 297.57 ± 2.3% | | 1.00 | 1.16 | 4.73 |
| imported/rsc/reallyhard0-1k | 27 | 612.26 ± 0.3% | not timed | not timed | 573.85 ± 0.4% | 52.31 ± 0.1% | not timed | not timed | 606.23 ± 0.3% | | 1.01 | 1.07 | 11.70 |
| imported/rsc/reallyhard0-32k | 27 | 618.96 ± 0.2% | not timed | not timed | 593.77 ± 0.1% | 39.19 ± 0.1% | not timed | not timed | 615.65 ± 0.1% | | 1.01 | 1.04 | 15.79 |
| imported/rsc/reallyhard0-1mb | 51 | 572.62 ± 0.1% | not timed | not timed | 598.66 ± 0.3% | 39.24 ± 0.1% | not timed | not timed | 613.57 ± 0.3% | | 0.93 | 0.96 | 14.59 |
| imported/rsc/reallyreallyhard0-32 | 47 | 337.43 ± 1.6% | not timed | not timed | 217.94 ± 0.1% | 79.99 ± 8.5% | not timed | not timed | 341.35 ± 1.7% | | 0.99 | 1.55 | 4.22 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8099.76 ± 0.0% | not timed | not timed | 6828.61 ± 0.1% | 44.25 ± 0.1% | not timed | not timed | 8112.34 ± 0.1% | | 1.00 | 1.19 | 183.05 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23156.00 ± 0.0% | not timed | not timed | 19155.40 ± 0.0% | 33.40 ± 0.1% | not timed | not timed | 23226.37 ± 0.1% | | 1.00 | 1.21 | 693.34 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24633.05 ± 0.0% | not timed | not timed | 20309.93 ± 0.1% | 33.42 ± 0.2% | not timed | not timed | 24636.68 ± 0.1% | | 1.00 | 1.21 | 737.01 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 329.13 ± 1.9% | not timed | not timed | 238.88 ± 0.0% | 79.24 ± 7.0% | not timed | not timed | 332.99 ± 1.4% | | 0.99 | 1.38 | 4.15 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6931.48 ± 0.1% | not timed | not timed | 7246.88 ± 2.3% | 44.17 ± 0.1% | not timed | not timed | 6942.32 ± 0.1% | | 1.00 | 0.96 | 156.92 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22752.76 ± 0.0% | not timed | not timed | 19225.96 ± 0.0% | 33.43 ± 0.1% | not timed | not timed | 22861.74 ± 0.0% | | 1.00 | 1.18 | 680.70 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24581.79 ± 0.0% | not timed | not timed | 20300.74 ± 0.3% | 33.39 ± 0.1% | not timed | not timed | 24584.28 ± 0.0% | | 1.00 | 1.21 | 736.14 |
| imported/sherlock/name-sherlock | 776 | 22362.56 ± 5.0% | not timed | not timed | 19056.87 ± 0.1% | 11647.33 ± 21.1% | not timed | not timed | 22378.83 ± 2.3% | | 1.00 | 1.17 | 1.92 |
| imported/sherlock/name-holmes | 2766 | 16323.68 ± 1.5% | not timed | not timed | 16601.73 ± 0.9% | 4054.24 ± 1.3% | not timed | not timed | 16541.41 ± 1.5% | | 0.99 | 0.98 | 4.03 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22483.86 ± 1.9% | not timed | not timed | 19138.72 ± 0.2% | 10132.08 ± 16.9% | not timed | not timed | 22485.75 ± 1.8% | | 1.00 | 1.17 | 2.22 |
| imported/sherlock/name-sherlock-casei | 816 | 15176.34 ± 0.0% | not timed | not timed | 3862.82 ± 0.0% | 42.00 ± 0.2% | not timed | not timed | 15176.59 ± 0.1% | | 1.00 | 3.93 | 361.32 |
| imported/sherlock/name-holmes-casei | 2802 | 10740.36 ± 0.1% | not timed | not timed | 3303.39 ± 0.0% | 52.46 ± 0.5% | not timed | not timed | 10740.18 ± 0.1% | | 1.00 | 3.25 | 204.75 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12925.67 ± 0.0% | not timed | not timed | 3828.63 ± 0.1% | 41.97 ± 0.2% | not timed | not timed | 12928.75 ± 0.0% | | 1.00 | 3.38 | 308.00 |
| imported/sherlock/name-whitespace | 1461 | 17993.87 ± 1.8% | not timed | not timed | 15980.83 ± 0.1% | 8131.44 ± 23.0% | not timed | not timed | 18028.36 ± 1.4% | | 1.00 | 1.13 | 2.21 |
| imported/sherlock/name-alt1 | 1142 | 11448.79 ± 2.5% | not timed | not timed | 19760.13 ± 0.1% | 5660.55 ± 24.9% | not timed | not timed | 11445.12 ± 0.4% | | 1.00 | 0.58 | 2.02 |
| imported/sherlock/name-alt2 | 3542 | 9699.14 ± 0.1% | not timed | not timed | 3702.14 ± 0.0% | 42.76 ± 5.0% | not timed | not timed | 9697.56 ± 0.0% | | 1.00 | 2.62 | 226.83 |
| imported/sherlock/name-alt3 | 4507 | 6486.18 ± 1.7% | not timed | not timed | 3606.57 ± 0.1% | 13.41 ± 4.2% | not timed | not timed | 6482.32 ± 0.3% | | 1.00 | 1.80 | 483.54 |
| imported/sherlock/name-alt3-casei | 4593 | 2065.21 ± 10.4% | not timed | not timed | 332.58 ± 0.8% | 8.36 ± 3.0% | not timed | not timed | 2022.79 ± 7.4% | | 1.02 | 6.21 | 247.00 |
| imported/sherlock/name-alt4 | 3686 | 7269.95 ± 0.2% | not timed | not timed | 3936.13 ± 0.1% | 42.55 ± 4.8% | not timed | not timed | 7268.74 ± 0.2% | | 1.00 | 1.85 | 170.85 |
| imported/sherlock/name-alt4-casei | 4254 | 4086.40 ± 2.8% | not timed | not timed | 2872.93 ± 0.3% | 25.29 ± 0.2% | not timed | not timed | 4090.82 ± 1.9% | | 1.00 | 1.42 | 161.60 |
| imported/sherlock/name-alt5 | 4028 | 6811.18 ± 0.1% | not timed | not timed | 3663.33 ± 0.1% | 29.73 ± 0.1% | not timed | not timed | 6811.84 ± 0.0% | | 1.00 | 1.86 | 229.11 |
| imported/sherlock/name-alt5-casei | 4104 | 5029.54 ± 1.7% | not timed | not timed | 2406.82 ± 0.3% | 18.32 ± 0.1% | not timed | not timed | 5033.72 ± 0.5% | | 1.00 | 2.09 | 274.47 |
| imported/sherlock/no-match-uncommon | 0 | 24693.06 ± 0.0% | not timed | not timed | 20373.42 ± 0.1% | 36040.97 ± 0.0% | not timed | not timed | 24692.28 ± 0.8% | | 1.00 | 1.21 | 0.69 |
| imported/sherlock/no-match-common | 0 | 23256.87 ± 0.1% | not timed | not timed | 20378.94 ± 0.0% | 1214.33 ± 1.6% | not timed | not timed | 23246.95 ± 0.1% | | 1.00 | 1.14 | 19.15 |
| imported/sherlock/no-match-really-common | 0 | 18773.10 ± 0.1% | not timed | not timed | 19905.69 ± 1.5% | 1209.18 ± 1.2% | not timed | not timed | 18772.98 ± 0.1% | | 1.00 | 0.94 | 15.53 |
| imported/sherlock/the-lower | 21654 | 2444.10 ± 9.0% | not timed | not timed | 2961.93 ± 3.6% | 287.42 ± 23.2% | not timed | not timed | 2498.30 ± 7.0% | | 0.98 | 0.83 | 8.50 |
| imported/sherlock/the-upper | 2223 | 13735.54 ± 0.6% | not timed | not timed | 15200.67 ± 1.8% | 3104.60 ± 15.4% | not timed | not timed | 13754.20 ± 1.1% | | 1.00 | 0.90 | 4.42 |
| imported/sherlock/the-casei | 23961 | 1993.17 ± 6.1% | not timed | not timed | 1377.57 ± 1.6% | 48.14 ± 20.3% | not timed | not timed | 2016.50 ± 2.9% | | 0.99 | 1.45 | 41.40 |
| imported/sherlock/everything-greedy | 581881 | 312.76 ± 7.9% | not timed | not timed | 192.36 ± 0.1% | 40.12 ± 38.2% | not timed | not timed | 313.65 ± 0.7% | | 1.00 | 1.63 | 7.80 |
| imported/sherlock/everything-greedy-nl | 594933 | 508.43 ± 0.1% | not timed | not timed | 244.54 ± 0.0% | 45.16 ± 0.1% | not timed | not timed | 507.90 ± 0.1% | | 1.00 | 2.08 | 11.26 |
| imported/sherlock/letters | 447175 | 66.78 ± 0.7% | not timed | not timed | 36.77 ± 0.3% | 8.14 ± 47.9% | not timed | not timed | 66.90 ± 7.1% | | 1.00 | 1.82 | 8.21 |
| imported/sherlock/letters-upper | 14180 | 473.28 ± 1.8% | not timed | not timed | 366.01 ± 0.5% | 35.34 ± 23.6% | not timed | not timed | 476.02 ± 1.2% | | 0.99 | 1.29 | 13.39 |
| imported/sherlock/letters-lower | 432995 | 67.84 ± 0.4% | not timed | not timed | 37.57 ± 0.2% | 8.42 ± 4.6% | not timed | not timed | 67.84 ± 0.5% | | 1.00 | 1.81 | 8.06 |
| imported/sherlock/words | 447639 | 110.32 ± 0.7% | not timed | not timed | 88.59 ± 0.1% | 19.91 ± 15.1% | not timed | not timed | 110.54 ± 0.8% | | 1.00 | 1.25 | 5.54 |
| imported/sherlock/before-holmes | 4073 | 12034.02 ± 0.3% | not timed | not timed | 10757.76 ± 0.2% | 31.24 ± 0.3% | not timed | not timed | 12022.33 ± 0.1% | | 1.00 | 1.12 | 385.20 |
| imported/sherlock/before-after-holmes | 2593 | 11964.38 ± 0.1% | not timed | not timed | 11819.99 ± 0.9% | 31.24 ± 0.3% | not timed | not timed | 12018.20 ± 0.1% | | 1.00 | 1.01 | 383.01 |
| imported/sherlock/holmes-cochar-watson | 150 | 5873.19 ± 0.5% | not timed | not timed | 3491.99 ± 0.1% | 42.37 ± 4.1% | not timed | not timed | 5894.08 ± 0.4% | | 1.00 | 1.68 | 138.63 |
| imported/sherlock/holmes-coword-watson | 14309 | 1148.35 ± 0.1% | not timed | not timed | 1116.10 ± 0.5% | 8.99 ± 0.3% | not timed | not timed | 1157.82 ± 0.2% | | 0.99 | 1.03 | 127.74 |
| imported/sherlock/quotes | 14437 | 1771.65 ± 4.1% | not timed | not timed | 1861.34 ± 4.5% | 45.11 ± 0.1% | not timed | not timed | 1774.91 ± 1.6% | | 1.00 | 0.95 | 39.27 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20178.07 ± 0.1% | not timed | not timed | 17306.02 ± 0.0% | 50.46 ± 0.3% | not timed | not timed | 20146.58 ± 0.2% | | 1.00 | 1.17 | 399.86 |
| imported/sherlock/word-ending-n | 35297 | 507.97 ± 2.6% | not timed | not timed | 406.07 ± 0.7% | 31.91 ± 0.3% | not timed | not timed | 509.44 ± 2.9% | | 1.00 | 1.25 | 15.92 |
| imported/sherlock/repeated-class-negation | 2130 | 15757.70 ± 0.1% | not timed | not timed | 14010.33 ± 0.2% | 14.40 ± 0.4% | not timed | not timed | 15741.49 ± 0.2% | | 1.00 | 1.12 | 1093.93 |
| imported/sherlock/ing-suffix | 20547 | 580.72 ± 1.2% | not timed | not timed | 506.61 ± 1.0% | 36.74 ± 40.8% | not timed | not timed | 580.37 ± 1.6% | | 1.00 | 1.15 | 15.81 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1872.09 ± 3.7% | not timed | not timed | 3152.79 ± 0.8% | 26.75 ± 0.6% | not timed | not timed | 1881.35 ± 3.0% | | 1.00 | 0.59 | 69.98 |
| opt/accelerate/whole-line | 239963 | 532.54 ± 0.4% | not timed | not timed | 402.87 ± 0.3% | 102.57 ± 14.1% | not timed | not timed | 532.04 ± 0.1% | | 1.00 | 1.32 | 5.19 |
| opt/accelerate/non-dna | 16745 | 432.67 ± 0.6% | not timed | not timed | 412.71 ± 0.0% | 39.76 ± 26.9% | not timed | not timed | 433.96 ± 0.9% | | 1.00 | 1.05 | 10.88 |
| opt/backtrack/words-english | 40536 | 197.92 ± 0.9% | not timed | not timed | 124.51 ± 0.2% | 26.59 ± 9.6% | not timed | not timed | 197.83 ± 1.6% | | 1.00 | 1.59 | 7.44 |
| opt/fixed-length/too-small-ascii | 0 | 1689.88 ± 0.3% | not timed | not timed | 677.10 ± 0.8% | 98.97 ± 0.9% | not timed | not timed | 1686.37 ± 0.5% | | 1.00 | 2.50 | 17.07 |
| opt/fixed-length/too-big-ascii | 0 | 14451.91 ± 0.1% | not timed | not timed | 5831.81 ± 0.3% | 167.84 ± 0.3% | not timed | not timed | 14027.45 ± 0.2% | | 1.03 | 2.48 | 86.11 |
| opt/fixed-length/go33484-1 | 0 | 2793355.70 ± 0.2% | not timed | not timed | 1128994.97 ± 0.1% | 83556.52 ± 0.6% | not timed | not timed | 2744817.81 ± 0.5% | | 1.02 | 2.47 | 33.43 |
| opt/fixed-length/go33484-2 | 0 | 2793585.07 ± 0.2% | not timed | not timed | 1129156.08 ± 0.6% | 39613.37 ± 0.6% | not timed | not timed | 2744280.94 ± 0.2% | | 1.02 | 2.47 | 70.52 |
| opt/fixed-length/go33484-3 | 0 | 278273.62 ± 1.0% | not timed | not timed | 112632.74 ± 0.5% | 975.99 ± 0.2% | not timed | not timed | 276203.03 ± 0.7% | | 1.01 | 2.47 | 285.12 |
| opt/literal-alt/one-pattern | 1 | 641.95 ± 10.8% | not timed | not timed | 564.64 ± 0.0% | 0.57 ± 0.2% | not timed | not timed | 643.92 ± 1.8% | | 1.00 | 1.14 | 1126.22 |
| opt/onepass/fn-predicate | 916 | 498.17 ± 0.6% | not timed | not timed | 397.16 ± 0.1% | 243.73 ± 14.6% | not timed | not timed | 497.45 ± 0.4% | | 1.00 | 1.25 | 2.04 |
| opt/onepass/first-three-words-english | 35128 | 258.43 ± 1.8% | not timed | not timed | 251.70 ± 0.2% | 100.68 ± 10.2% | not timed | not timed | 258.62 ± 2.1% | | 1.00 | 1.03 | 2.57 |
| opt/prefilter/literal-english | 1 | 23794.06 ± 0.1% | not timed | not timed | 20361.36 ± 0.1% | 17513.00 ± 0.1% | not timed | not timed | 23799.35 ± 0.2% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 13988.15 ± 0.0% | not timed | not timed | 4078.07 ± 0.0% | 42.07 ± 0.1% | not timed | not timed | 13989.76 ± 0.0% | | 1.00 | 3.43 | 332.52 |
| opt/prefilter/literal-russian | 1 | 24667.29 ± 0.1% | not timed | not timed | 20361.44 ± 0.0% | 3163.05 ± 0.1% | not timed | not timed | 24665.98 ± 0.1% | | 1.00 | 1.21 | 7.80 |
| opt/prefilter/literal-casei-russian | 1 | 8126.62 ± 0.1% | not timed | not timed | 3801.45 ± 0.1% | 42.38 ± 0.2% | not timed | not timed | 8127.75 ± 0.1% | | 1.00 | 2.14 | 191.76 |
| opt/prefilter/rust-functions | 948 | 6895.23 ± 1.8% | not timed | not timed | 10101.00 ± 0.4% | 2100.25 ± 0.8% | not timed | not timed | 6895.11 ± 1.5% | | 1.00 | 0.68 | 3.28 |
| opt/reverse-anchored/word-end | 1 | 40044713.47 ± 0.3% | not timed | not timed | 24315449.73 ± 0.1% | 65.89 ± 0.6% | not timed | not timed | 39893738.93 ± 0.3% | | 1.00 | 1.65 | 607753.72 |
| opt/reverse-inner/holmes | 2593 | 11957.13 ± 0.1% | not timed | not timed | 11849.43 ± 0.2% | 30.73 ± 0.2% | not timed | not timed | 12017.81 ± 0.1% | | 0.99 | 1.01 | 389.09 |
| opt/reverse-inner/email | 47 | 44208.79 ± 3.5% | not timed | not timed | 42876.90 ± 4.7% | 40.68 ± 0.2% | not timed | not timed | 44362.76 ± 3.0% | | 1.00 | 1.03 | 1086.86 |
| opt/reverse-inner/factored-prefix | 3542 | 610.71 ± 0.6% | not timed | not timed | 575.81 ± 0.7% | 16.28 ± 0.2% | not timed | not timed | 610.16 ± 0.7% | | 1.00 | 1.06 | 37.51 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31400.41 ± 0.1% | not timed | not timed | 594.28 ± 0.6% | 97.53 ± 0.3% | not timed | not timed | 31394.66 ± 0.1% | | 1.00 | 52.84 | 321.96 |
| opt/reverse-inner/no-quadratic-forward | 0 | 630.00 ± 6.0% | not timed | not timed | 275.89 ± 0.1% | 31.11 ± 0.2% | not timed | not timed | 708.00 ± 1.9% | | 0.89 | 2.28 | 20.25 |
| opt/reverse-suffix/holmes | 4073 | 12032.58 ± 0.1% | not timed | not timed | 10712.88 ± 0.5% | 30.84 ± 0.4% | not timed | not timed | 12025.35 ± 0.2% | | 1.00 | 1.12 | 390.22 |
| opt/reverse-suffix/no-quadratic | 0 | 31392.50 ± 0.0% | not timed | not timed | 590.66 ± 0.8% | 97.83 ± 0.3% | not timed | not timed | 31383.98 ± 0.0% | | 1.00 | 53.15 | 320.89 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 213.30 ± 8.1% | not timed | not timed | 201.59 ± 0.1% | 17.96 ± 12.9% | not timed | not timed | 214.44 ± 2.0% | | 0.99 | 1.06 | 11.88 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 215.33 ± 8.4% | not timed | not timed | 202.21 ± 0.4% | 17.46 ± 19.0% | not timed | not timed | 211.76 ± 1.6% | | 1.02 | 1.06 | 12.34 |
| reported/i1095-word-repetition/unicode-search | 512 | 254.80 ± 25.3% | not timed | not timed | 0.75 ± 0.3% | 140.86 ± 0.4% | not timed | not timed | 251.42 ± 23.2% | | 1.01 | 338.61 | 1.81 |
| reported/i1095-word-repetition/ascii-search | 256 | 311.37 ± 0.2% | not timed | not timed | 291.61 ± 0.1% | 133.09 ± 0.2% | not timed | not timed | 303.11 ± 0.3% | | 1.03 | 1.07 | 2.34 |
| reported/i13-subset-regex/original-ascii | 4094 | 11572.72 ± 1.2% | not timed | not timed | 4667.08 ± 1.0% | 14.30 ± 0.2% | not timed | not timed | 11614.50 ± 1.8% | | 1.00 | 2.48 | 809.13 |
| reported/i13-subset-regex/original-unicode | 4094 | 11529.88 ± 0.7% | not timed | not timed | 323.34 ± 2.6% | 14.26 ± 1.8% | not timed | not timed | 11605.02 ± 2.1% | | 0.99 | 35.66 | 808.77 |
| reported/i13-subset-regex/big-ascii | 1955 | 10941.55 ± 0.7% | not timed | not timed | 88.58 ± 3.7% | 12.28 ± 0.3% | not timed | not timed | 10944.08 ± 1.5% | | 1.00 | 123.52 | 891.15 |
| reported/i13-subset-regex/big-unicode | 1955 | 10848.72 ± 169.8% | not timed | not timed | 15.78 ± 54.2% | 12.28 ± 1.2% | not timed | not timed | 10908.27 ± 123.1% | | 0.99 | 687.65 | 883.10 |
| reported/i13-subset-regex/huge-ascii | 55 | 10287.31 ± 0.8% | not timed | not timed | 14.77 ± 0.1% | 11.27 ± 0.0% | not timed | not timed | 10292.79 ± 1.4% | | 1.00 | 696.27 | 912.47 |
| reported/i13-subset-regex/huge-unicode | 55 | 10231.25 ± 0.9% | not timed | not timed | 15.04 ± 0.4% | 11.27 ± 0.2% | not timed | not timed | 10314.15 ± 1.5% | | 0.99 | 680.28 | 907.59 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 8.30 ± 0.1% | not timed | not timed | 15.32 ± 0.0% | 11.28 ± 0.1% | not timed | not timed | 8.28 ± 0.1% | | 1.00 | 0.54 | 0.74 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 8.30 ± 0.1% | not timed | not timed | 15.28 ± 0.3% | 11.23 ± 0.2% | not timed | not timed | 8.28 ± 0.1% | | 1.00 | 0.54 | 0.74 |
| reported/i787-keywords/ascii | 5674 | 582.54 ± 1.1% | not timed | not timed | 124.98 ± 0.3% | 8.97 ± 0.2% | not timed | not timed | 537.27 ± 0.9% | | 1.08 | 4.66 | 64.91 |
| reported/i787-keywords/opt-ascii | 5674 | 581.15 ± 2.2% | not timed | not timed | 303.60 ± 0.8% | 14.64 ± 37.9% | not timed | not timed | 581.14 ± 2.4% | | 1.00 | 1.91 | 39.71 |
| slow/quadratic-regex-1x | 100 | 8.33 ± 0.7% | not timed | not timed | 6.10 ± 0.1% | 0.06 ± 1.1% | not timed | not timed | 8.28 ± 0.1% | | 1.01 | 1.37 | 140.49 |
| slow/quadratic-regex-2x | 199 | 3.76 ± 0.2% | not timed | not timed | 3.06 ± 0.1% | 0.02 ± 0.2% | not timed | not timed | 3.76 ± 0.1% | | 1.00 | 1.23 | 246.78 |
| slow/quadratic-haystack-1x | 100 | 32.76 ± 1.9% | not timed | not timed | 12.36 ± 0.1% | 1.23 ± 6.4% | not timed | not timed | 32.87 ± 2.1% | | 1.00 | 2.65 | 26.68 |
| slow/quadratic-haystack-2x | 200 | 30.28 ± 2.3% | not timed | not timed | 6.15 ± 0.1% | 0.65 ± 6.2% | not timed | not timed | 30.06 ± 1.9% | | 1.01 | 4.92 | 46.67 |
| unicode/codepoints/any-one | 1112064 | 399.35 ± 1.1% | not timed | not timed | 260.50 ± 0.2% | 23.94 ± 0.5% | not timed | not timed | 397.22 ± 1.1% | | 1.01 | 1.53 | 16.68 |
| unicode/codepoints/any-all | 4382592 | 281.57 ± 0.4% | not timed | not timed | 260.41 ± 0.4% | 163.94 ± 0.1% | not timed | not timed | 281.33 ± 0.7% | | 1.00 | 1.08 | 1.72 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.86 ± 0.1% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 622.58 ± 0.6% | not timed | not timed | 594.13 ± 0.5% | 180.13 ± 1.4% | not timed | not timed | 623.41 ± 0.1% | | 1.00 | 1.05 | 3.46 |
| unicode/overlapping-words/ascii | 6156 | 65.44 ± 0.3% | not timed | not timed | 49.73 ± 0.2% | 5.22 ± 0.9% | not timed | not timed | 65.50 ± 0.4% | | 1.00 | 1.32 | 12.54 |
| unicode/overlapping-words/english | 6156 | 33.17 ± 3.8% | not timed | not timed | 7.00 ± 0.1% | 3.16 ± 0.5% | not timed | not timed | 33.02 ± 3.9% | | 1.00 | 4.74 | 10.51 |
| unicode/overlapping-words/russian | 5710 | 13.83 ± 6.5% | not timed | not timed | 6.07 ± 0.2% | 8.29 ± 10.5% | not timed | not timed | 13.71 ± 0.6% | | 1.01 | 2.28 | 1.67 |
| unicode/word/boundary-any-english | 450561 | 143.05 ± 0.9% | not timed | not timed | 86.14 ± 1.2% | 16.68 ± 13.3% | not timed | not timed | 143.44 ± 1.3% | | 1.00 | 1.66 | 8.58 |
| unicode/word/boundary-long-english | 3466 | 626.38 ± 0.3% | not timed | not timed | 584.17 ± 0.4% | 42.56 ± 0.2% | not timed | not timed | 626.13 ± 0.4% | | 1.00 | 1.07 | 14.72 |
| unicode/word/around-holmes-english | 27 | 22421.02 ± 0.1% | not timed | not timed | 20154.87 ± 0.0% | 28.93 ± 0.2% | not timed | not timed | 22423.81 ± 0.1% | | 1.00 | 1.11 | 775.14 |
| wild/bibleref/long | 874 | 593.63 ± 0.4% | not timed | not timed | 569.02 ± 0.3% | 9.28 ± 0.3% | not timed | not timed | 594.30 ± 0.3% | | 1.00 | 1.04 | 63.99 |
| wild/bibleref/short | 30 | 35.81 ± 2.1% | not timed | not timed | 37.93 ± 0.6% | 19.21 ± 11.8% | not timed | not timed | 36.21 ± 3.4% | | 0.99 | 0.94 | 1.86 |
| wild/bibleref/line | 874 | 554.89 ± 0.3% | not timed | not timed | 268.35 ± 0.1% | 11.01 ± 1.5% | not timed | not timed | 556.44 ± 0.3% | | 1.00 | 2.07 | 50.40 |
| wild/caddy/caddy | 6 | 553.21 ± 4.2% | not timed | not timed | 295.36 ± 0.2% | 82.68 ± 9.7% | not timed | not timed | 552.38 ± 2.7% | | 1.00 | 1.87 | 6.69 |
| wild/dot-star-capture/rust-src-tools | 6 | 1476.98 ± 0.8% | not timed | not timed | 387.37 ± 0.1% | 17.81 ± 0.6% | not timed | not timed | 1488.79 ± 0.4% | | 0.99 | 3.81 | 82.95 |
| wild/ruff/noqa | 84 | 547.02 ± 0.3% | not timed | not timed | 511.12 ± 0.2% | 22.17 ± 1.2% | not timed | not timed | 547.00 ± 0.3% | | 1.00 | 1.07 | 24.68 |
| wild/ruff/unnecessary-coding-comment | 16 | 1098.78 ± 0.6% | not timed | not timed | 746.34 ± 0.1% | 171.26 ± 12.3% | not timed | not timed | 1101.92 ± 0.7% | | 1.00 | 1.47 | 6.42 |
| wild/ruff/string-quote-prefix | 2972 | 1689.63 ± 0.9% | not timed | not timed | 556.84 ± 0.2% | 440.26 ± 29.9% | not timed | not timed | 1693.57 ± 1.0% | | 1.00 | 3.03 | 3.84 |
| wild/ruff/space-around-operator | 1224378 | 293.45 ± 1.9% | not timed | not timed | 233.18 ± 0.1% | 22.96 ± 1.5% | not timed | not timed | 293.84 ± 2.0% | | 1.00 | 1.26 | 12.78 |
| wild/ruff/shebang | 282 | 1175.85 ± 0.7% | not timed | not timed | 402.38 ± 0.0% | 136.89 ± 11.2% | not timed | not timed | 1176.36 ± 0.6% | | 1.00 | 2.92 | 8.59 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15739.68 ± 0.7% | not timed | not timed | 14504.24 ± 0.3% | 8412.19 ± 1.6% | not timed | not timed | 15764.66 ± 0.3% | | 1.00 | 1.09 | 1.87 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15143.35 ± 0.4% | not timed | not timed | 14080.51 ± 0.1% | 8061.23 ± 1.5% | not timed | not timed | 15164.78 ± 0.1% | | 1.00 | 1.08 | 1.88 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15319.03 ± 0.4% | not timed | not timed | 14355.02 ± 0.2% | 8194.13 ± 1.6% | not timed | not timed | 15318.68 ± 0.5% | | 1.00 | 1.07 | 1.87 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9730.67 ± 4.5% | not timed | not timed | 14455.45 ± 0.1% | 8187.36 ± 18.6% | not timed | not timed | 9736.36 ± 0.1% | | 1.00 | 0.67 | 1.19 |
| wild/url/search | 234965 | 486.07 ± 0.6% | not timed | not timed | 76.44 ± 0.2% | 3.01 ± 1.1% | not timed | not timed | 490.09 ± 0.4% | | 0.99 | 6.36 | 161.30 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 14.9% | not timed | not timed | 0.01 ± 0.6% | 0.01 ± 22.2% | not timed | not timed | 0.03 ± 2.7% | | 0.99 | 3.17 | 3.49 |
| dictionary/compile/english-15 | 1 | 0.41 ± 8.3% | not timed | not timed | 0.08 ± 0.3% | 0.13 ± 9.9% | not timed | not timed | 0.41 ± 4.1% | | 1.00 | 5.19 | 3.14 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.29 ± 6.1% | not timed | not timed | 0.02 ± 0.5% | 43.27 ± 8.0% | not timed | not timed | 0.30 ± 11.9% | | 0.96 | 13.31 | 0.0066 |
| reported/i1095-word-repetition/ascii-compile | 1 | 63.55 ± 13.3% | not timed | not timed | 12.40 ± 0.3% | 69.84 ± 9.1% | not timed | not timed | 64.23 ± 2.6% | | 0.99 | 5.13 | 0.91 |
| reported/i787-keywords/compile | 1 | 41.03 ± 4.6% | not timed | not timed | 2.61 ± 0.7% | 21.66 ± 30.6% | not timed | not timed | 40.96 ± 2.5% | | 1.00 | 15.73 | 1.89 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 494.14 ± 9.9% | not timed | not timed | 145.38 ± 0.2% | 700.88 ± 19.6% | not timed | not timed | 504.80 ± 9.3% | | 0.98 | 3.40 | 0.71 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 55.62 ± 6.4% | not timed | not timed | 4.89 ± 0.9% | 56.23 ± 8.4% | not timed | not timed | 57.13 ± 4.9% | | 0.97 | 11.37 | 0.99 |
| unicode/compile/one-letter | 53 | 8.00 ± 9.4% | not timed | not timed | 5.51 ± 0.3% | 80.15 ± 9.4% | not timed | not timed | 8.14 ± 3.7% | | 0.98 | 1.45 | 0.0998 |
| unicode/compile/fifty-letters | 1 | 1.32 ± 16.3% | not timed | not timed | 0.11 ± 0.5% | 79.86 ± 13.8% | not timed | not timed | 1.35 ± 2.2% | | 0.98 | 11.83 | 0.0166 |
| unicode/compile/fifty-letters-ascii | 1 | 296.04 ± 4.2% | not timed | not timed | 60.43 ± 0.1% | 235.22 ± 21.3% | not timed | not timed | 298.81 ± 4.5% | | 0.99 | 4.90 | 1.26 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 453.12 ± 10.1% | not timed | not timed | 44.43 ± 3.0% | 787.82 ± 9.4% | not timed | not timed | 457.62 ± 3.6% | | 0.99 | 10.20 | 0.58 |
| unicode/compile/match-every-line-ascii | 4 | 821.75 ± 3.8% | not timed | not timed | 180.75 ± 0.2% | 789.10 ± 11.5% | not timed | not timed | 841.79 ± 7.7% | | 0.98 | 4.55 | 1.04 |
| unicode/compile/negated-class-matches-codepoint | 1 | 404.14 ± 2.8% | not timed | not timed | 46.79 ± 3.2% | 1478.21 ± 0.7% | not timed | not timed | 410.89 ± 2.9% | | 0.98 | 8.64 | 0.27 |
| wild/bibleref/compile | 3 | 7.26 ± 11.2% | not timed | not timed | 2.39 ± 1.6% | 39.21 ± 13.7% | not timed | not timed | 7.32 ± 5.0% | | 0.99 | 3.04 | 0.19 |
| wild/url/compile | 1 | 0.71 ± 0.7% | not timed | not timed | 0.16 ± 0.8% | 0.56 ± 21.6% | not timed | not timed | 0.71 ± 0.9% | | 1.00 | 4.50 | 1.26 |

