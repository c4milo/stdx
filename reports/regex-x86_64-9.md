# bench-regex

| Field | Value |
|---|---|
| Commit | 793beb4 |
| Version | v0.10.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 9V74 80-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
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
| literal: a word | 217 | 48997.76 ± 2.7% | 11701.78 ± 4.0% | 34.56 ± 1.4% | 38924.11 ± 1.0% | 11965.19 ± 4.4% | 12.82 ± 0.4% | 106.88 ± 24.7% | 49163.02 ± 0.4% | 4.19 | 1.00 | 1.26 | 4.10 |
| literal: a word that is not there | 0 | 63505.58 ± 0.6% | 10975.02 ± 0.7% | 34.60 ± 6.0% | 45668.78 ± 0.4% | 43482.70 ± 3.0% | 12.80 ± 0.3% | 101.04 ± 0.5% | 63469.84 ± 0.2% | 5.79 | 1.00 | 1.39 | 1.46 |
| literal: one of four words | 661 | 15549.47 ± 1.5% | 1642.63 ± 3.7% | 18.32 ± 1.2% | 11177.80 ± 4.1% | 24.96 ± 0.6% | 4.48 ± 0.5% | 7.61 ± 2.3% | 15571.83 ± 1.2% | 9.47 | 1.00 | 1.39 | 622.93 |
| literal: a word in any case | 217 | 43176.40 ± 3.0% | 1768.03 ± 1.7% | 24.45 ± 6.2% | 11349.23 ± 1.6% | 46.89 ± 3.4% | refused | differs | 43197.76 ± 1.1% | 24.42 | 1.00 | 3.80 | 920.77 |
| literal: an href attribute | 33 | 41123.96 ± 1.0% | 616.04 ± 0.2% | 33.28 ± 1.3% | 34815.96 ± 1.1% | 2958.82 ± 3.7% | 9.66 ± 0.3% | 93.59 ± 0.4% | 41132.47 ± 1.0% | 66.76 | 1.00 | 1.18 | 13.90 |
| literal: a word, second text | 123 | 53531.46 ± 0.2% | 6326.30 ± 1.3% | 34.09 ± 1.9% | 39567.48 ± 25.3% | 11028.51 ± 4.7% | 14.50 ± 1.8% | 90.90 ± 0.7% | 53398.57 ± 1.1% | 8.46 | 1.00 | 1.35 | 4.85 |
| class: two capitalized words | 1331 | 1120.66 ± 2.9% | 612.05 ± 0.4% | 32.19 ± 0.3% | 575.73 ± 0.2% | 44.30 ± 1.9% | 11.09 ± 0.3% | 79.90 ± 0.8% | 1124.52 ± 0.5% | 1.83 | 1.00 | 1.95 | 25.29 |
| class: a word that ends in ing | 3399 | 584.65 ± 1.8% | 584.88 ± 0.6% | 22.62 ± 0.4% | 539.23 ± 0.7% | 32.78 ± 9.8% | 6.22 ± 2.9% | 20.47 ± 0.8% | 584.64 ± 0.6% | 1.00 | 1.00 | 1.08 | 17.84 |
| class: a word in capitals | 2332 | 1560.11 ± 0.5% | 616.88 ± 0.9% | 33.49 ± 1.0% | 565.18 ± 1.2% | 42.60 ± 17.3% | 12.52 ± 0.5% | 101.45 ± 1.4% | 1534.67 ± 3.4% | 2.53 | 1.02 | 2.76 | 36.62 |
| class: a number | 8288 | 3053.31 ± 1.4% | 850.04 ± 0.3% | 34.17 ± 2.1% | 1815.13 ± 0.8% | 48.13 ± 13.2% | 0.39 ± 0.7% | 75.21 ± 1.4% | 3055.50 ± 0.6% | 3.59 | 1.00 | 1.68 | 63.44 |
| class: two capitalized words, second text | 5359 | 521.77 ± 0.4% | 524.32 ± 1.0% | 29.24 ± 0.7% | 478.64 ± 0.4% | 38.91 ± 10.1% | 12.76 ± 0.1% | 74.31 ± 1.0% | 521.96 ± 0.3% | 1.00 | 1.00 | 1.09 | 13.41 |
| other: a word between two words | 6104 | 862.94 ± 1.3% | 604.54 ± 0.3% | 28.94 ± 0.3% | 817.37 ± 0.8% | 123.18 ± 18.0% | 8.55 ± 0.5% | 83.33 ± 1.0% | 862.21 ± 0.2% | 1.43 | 1.00 | 1.06 | 7.01 |
| other: a number before a unit, second text | 1481 | 10582.83 ± 1.8% | 1169.55 ± 0.8% | 32.64 ± 0.7% | 8273.62 ± 1.2% | 44.63 ± 18.0% | 13.34 ± 0.5% | 77.90 ± 0.9% | 10614.03 ± 7.7% | 9.05 | 1.00 | 1.28 | 237.13 |
| other: a heading's start tag | 110 | 24284.06 ± 4.3% | 748.29 ± 0.4% | 34.43 ± 0.5% | 2619.16 ± 0.7% | 2017.46 ± 8.1% | 11.75 ± 1.3% | 110.28 ± 6.8% | 24622.27 ± 2.8% | 32.45 | 0.99 | 9.27 | 12.04 |
| other: a whole word | 217 | 31291.38 ± 0.6% | 608.81 ± 0.1% | 33.17 ± 0.7% | 27683.71 ± 1.0% | 53.85 ± 2.7% | 10.13 ± 0.5% | 62.46 ± 1.0% | 31310.66 ± 0.5% | 51.40 | 1.00 | 1.13 | 581.06 |
| other: a line's first word, second text | 3716 | 2988.68 ± 8.0% | 599.25 ± 10.6% | 36.35 ± 0.6% | 2307.17 ± 10.7% | 70.53 ± 3.5% | refused | refused | 2998.34 ± 5.4% | 4.99 | 1.00 | 1.30 | 42.37 |
| other: fourteen octets before an x | 87 | 34891.19 ± 0.6% | 250.54 ± 1.7% | 9.36 ± 0.9% | 3390.15 ± 0.3% | 11.41 ± 2.8% | differs | 19.72 ± 15.9% | 34971.18 ± 0.5% | 139.26 | 1.00 | 10.29 | 3057.09 |
| other: a Greek word | 21815 | 567.06 ± 0.5% | 441.20 ± 0.8% | 44.30 ± 0.2% | 303.78 ± 0.3% | 56.37 ± 9.7% | differs | refused | 568.03 ± 0.7% | 1.29 | 1.00 | 1.87 | 10.06 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 30.82 ± 0.8% | 31.17 ± 0.9% | 1.13 ± 1.1% | 19.91 ± 0.3% | 2.70 ± 0.5% | differs | 4.06 ± 4.3% | 31.43 ± 3.6% | 0.99 | 0.98 | 1.55 | 11.41 |
| a UUID | 32895 | 27.72 ± 0.3% | 27.70 ± 1.0% | 0.90 ± 1.3% | 15.13 ± 0.4% | 2.97 ± 1.2% | 0.53 ± 0.1% | 3.55 ± 1.4% | 27.77 ± 0.2% | 1.00 | 1.00 | 1.83 | 9.32 |
| an IPv4 address | 33176 | 40.23 ± 0.8% | 40.23 ± 0.9% | 2.10 ± 0.5% | 28.50 ± 0.5% | 6.95 ± 1.9% | differs | 4.17 ± 0.7% | 40.06 ± 0.6% | 1.00 | 1.00 | 1.41 | 5.79 |
| a date and time | 32954 | 37.99 ± 0.5% | 37.95 ± 0.6% | 1.81 ± 1.9% | 19.91 ± 1.0% | 8.17 ± 4.7% | 0.92 ± 0.2% | 7.11 ± 1.3% | 37.93 ± 1.2% | 1.00 | 1.00 | 1.91 | 4.65 |
| a field path | 32606 | 34.07 ± 0.8% | 33.94 ± 4.8% | 1.24 ± 17.7% | 23.00 ± 0.2% | 3.48 ± 3.1% | differs | 2.98 ± 1.2% | 34.12 ± 0.3% | 1.00 | 1.00 | 1.48 | 9.78 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 10.84 ± 2.4% | 10.89 ± 0.5% | 10.85 ± 1.2% | 13.15 ± 1.0% | 5.71 ± 4.3% | 0.76 ± 0.5% | none | 10.82 ± 0.9% | 1.00 | 1.00 | 0.82 | 1.90 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 236.43 ± 0.1% | 236.85 ± 0.2% | 283.77 ± 1.3% | 103.41 ± 0.9% | 245.12 ± 15.7% | 680.90 ± 1.0% | 4850.96 ± 0.3% | 236.56 ± 0.5% | 1.00 | 1.00 | 2.29 | 0.96 |
| a UUID | 62 | 157.69 ± 0.4% | 157.77 ± 14.0% | 179.03 ± 0.1% | 57.55 ± 8.6% | 118.58 ± 2.5% | 237.51 ± 9.4% | 5234.93 ± 5.0% | 157.68 ± 1.2% | 1.00 | 1.00 | 2.74 | 1.33 |
| an IPv4 address | 29 | 442.25 ± 1.2% | 442.72 ± 3.2% | 654.77 ± 0.6% | 87.72 ± 1.3% | 146.36 ± 12.4% | 414.97 ± 1.5% | 8916.67 ± 24.4% | 442.36 ± 0.4% | 1.00 | 1.00 | 5.04 | 3.02 |
| a date and time | 56 | 333.67 ± 0.3% | 333.51 ± 0.4% | 437.32 ± 1.3% | 86.63 ± 0.5% | 160.38 ± 11.4% | 441.31 ± 5.0% | 5284.15 ± 0.2% | 333.99 ± 0.5% | 1.00 | 1.00 | 3.85 | 2.08 |
| a field path | 39 | 234.85 ± 13.2% | 235.20 ± 0.1% | 281.79 ± 1.7% | 95.13 ± 1.4% | 229.94 ± 1.5% | 740.47 ± 2.2% | 5857.95 ± 1.8% | 234.57 ± 0.5% | 1.00 | 1.00 | 2.47 | 1.02 |
| literal: a word | 7 | 649.16 ± 0.6% | 690.23 ± 0.3% | 1324.14 ± 0.6% | 636.69 ± 6.5% | 795.59 ± 9.9% | 1616.03 ± 2.8% | 34041.83 ± 0.8% | 649.27 ± 0.4% | 0.94 | 1.00 | 1.02 | 0.82 |
| literal: a word that is not there | 8 | 622.70 ± 1.0% | 664.13 ± 2.2% | 1236.55 ± 1.1% | 593.31 ± 1.1% | 763.31 ± 20.9% | 1505.56 ± 0.6% | 32675.64 ± 9.1% | 622.36 ± 8.2% | 0.94 | 1.00 | 1.05 | 0.82 |
| literal: one of four words | 26 | 252.35 ± 0.7% | 414.35 ± 0.5% | 585.82 ± 1.4% | 53.58 ± 0.9% | 287.98 ± 32.1% | 587.13 ± 1.8% | 15948.31 ± 1.0% | 252.37 ± 0.4% | 0.61 | 1.00 | 4.71 | 0.88 |
| literal: a word in any case | 11 | 454.16 ± 0.2% | 480.78 ± 0.5% | 740.32 ± 0.4% | 18.91 ± 16.2% | 826.35 ± 1.6% | refused | 21611.61 ± 0.8% | 454.00 ± 1.0% | 0.94 | 1.00 | 24.02 | 0.55 |
| literal: an href attribute | 12 | 366.42 ± 0.2% | 378.02 ± 21.1% | 524.20 ± 0.2% | 50.70 ± 1.1% | 566.70 ± 6.6% | 1240.67 ± 6.5% | 24142.02 ± 1.5% | 365.62 ± 3.3% | 0.97 | 1.00 | 7.23 | 0.65 |
| literal: a word, second text | 10 | 578.96 ± 0.3% | 626.26 ± 0.5% | 1113.80 ± 1.1% | 533.42 ± 1.9% | 653.19 ± 2.7% | 1336.71 ± 0.7% | 29550.25 ± 0.5% | 579.07 ± 0.7% | 0.92 | 1.00 | 1.09 | 0.89 |
| class: two capitalized words | 23 | 465.16 ± 1.1% | 508.10 ± 0.7% | 792.61 ± 1.2% | 121.02 ± 1.1% | 597.60 ± 2.8% | 1196.59 ± 0.4% | 7832.45 ± 0.7% | 466.00 ± 0.3% | 0.92 | 1.00 | 3.84 | 0.78 |
| class: a word that ends in ing | 9 | 554.01 ± 0.5% | 638.90 ± 19.6% | 1213.75 ± 0.6% | 149.96 ± 1.2% | 860.71 ± 1.3% | 1784.87 ± 0.6% | 18674.16 ± 0.9% | 554.56 ± 2.8% | 0.87 | 1.00 | 3.69 | 0.64 |
| class: a word in capitals | 16 | 516.22 ± 0.5% | 567.26 ± 0.8% | 1008.36 ± 1.0% | 154.14 ± 2.8% | 894.64 ± 3.4% | 1703.56 ± 0.7% | 10509.22 ± 0.4% | 516.15 ± 0.2% | 0.91 | 1.00 | 3.35 | 0.58 |
| class: a number | 6 | 621.87 ± 0.1% | 698.83 ± 0.2% | 1447.71 ± 0.4% | 46.88 ± 0.5% | 1643.89 ± 2.8% | 3020.14 ± 4.3% | 25871.22 ± 0.9% | 621.50 ± 0.7% | 0.89 | 1.00 | 13.26 | 0.38 |
| class: two capitalized words, second text | 23 | 464.87 ± 6.0% | 507.96 ± 0.7% | 792.10 ± 1.2% | 120.73 ± 1.0% | 606.56 ± 0.4% | 1216.27 ± 0.6% | 7835.52 ± 0.7% | 466.03 ± 1.3% | 0.92 | 1.00 | 3.85 | 0.77 |
| other: a word between two words | 13 | 555.08 ± 1.2% | 576.93 ± 0.3% | 966.74 ± 0.5% | 159.05 ± 1.1% | 578.38 ± 3.8% | 1321.97 ± 0.6% | 17109.96 ± 0.4% | 555.26 ± 0.2% | 0.96 | 1.00 | 3.49 | 0.96 |
| other: a number before a unit, second text | 15 | 398.06 ± 0.3% | 447.75 ± 0.3% | 687.18 ± 0.2% | 44.05 ± 2.4% | 728.87 ± 0.4% | 1443.02 ± 2.6% | 16784.12 ± 2.3% | 398.28 ± 0.5% | 0.89 | 1.00 | 9.04 | 0.55 |
| other: a heading's start tag | 13 | 374.27 ± 0.7% | 381.36 ± 0.6% | 529.29 ± 0.8% | 48.35 ± 0.7% | 710.57 ± 13.6% | 1381.34 ± 20.1% | 20639.62 ± 0.5% | 374.53 ± 9.3% | 0.98 | 1.00 | 7.74 | 0.53 |
| other: a whole word | 11 | 568.71 ± 6.6% | 603.92 ± 2.9% | 1041.36 ± 1.3% | 142.52 ± 15.5% | 685.74 ± 0.7% | 1406.13 ± 0.4% | 29311.59 ± 1.1% | 573.09 ± 1.5% | 0.94 | 0.99 | 3.99 | 0.83 |
| other: a line's first word, second text | 17 | 523.49 ± 0.9% | 568.04 ± 0.6% | 979.69 ± 2.9% | 147.90 ± 0.5% | 805.25 ± 2.1% | refused | refused | 525.22 ± 0.4% | 0.92 | 1.00 | 3.54 | 0.65 |
| other: fourteen octets before an x | 16 | 104.06 ± 3.0% | 151.04 ± 16.5% | 178.55 ± 0.7% | 18.08 ± 0.7% | 525.44 ± 1.7% | 551.59 ± 0.8% | 15646.53 ± 1.3% | 104.20 ± 0.6% | 0.69 | 1.00 | 5.75 | 0.20 |
| other: a Greek word | 8 | 410.95 ± 0.5% | 590.11 ± 0.8% | 1096.94 ± 0.5% | 63.00 ± 15.0% | 1594.92 ± 30.6% | 2833.50 ± 1.6% | refused | 411.92 ± 0.2% | 0.70 | 1.00 | 6.52 | 0.26 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 53019.23 ± 3.2% | not timed | not timed | 33418.65 ± 24.4% | 2837.56 ± 4.6% | not timed | not timed | 53223.48 ± 1.4% | | 1.00 | 1.59 | 18.68 |
| 01-literal/sherlock-casei-en | 522 | 44247.42 ± 0.6% | not timed | not timed | 9032.65 ± 0.3% | 32.94 ± 0.6% | not timed | not timed | 44179.57 ± 0.9% | | 1.00 | 4.90 | 1343.09 |
| 01-literal/sherlock-ru | 724 | 53186.07 ± 3.8% | not timed | not timed | 34450.78 ± 0.4% | 1277.84 ± 5.2% | not timed | not timed | 53183.98 ± 2.7% | | 1.00 | 1.54 | 41.62 |
| 01-literal/sherlock-casei-ru | 746 | 11976.19 ± 0.6% | not timed | not timed | 7770.14 ± 0.7% | 37.61 ± 1.5% | not timed | not timed | 11996.88 ± 0.7% | | 1.00 | 1.54 | 318.45 |
| 01-literal/sherlock-zh | 30 | 57931.98 ± 0.3% | not timed | not timed | 42858.20 ± 8.7% | 1628.91 ± 1.7% | not timed | not timed | 57618.68 ± 21.6% | | 1.01 | 1.35 | 35.56 |
| 02-literal-alternate/sherlock-en | 714 | 14092.48 ± 0.9% | not timed | not timed | 10933.21 ± 1.6% | 18.90 ± 20.1% | not timed | not timed | 13995.00 ± 9.9% | | 1.01 | 1.29 | 745.70 |
| 02-literal-alternate/sherlock-casei-en | 725 | 4999.18 ± 14.5% | not timed | not timed | 2291.76 ± 1.1% | 12.10 ± 0.4% | not timed | not timed | 5043.68 ± 3.9% | | 0.99 | 2.18 | 413.25 |
| 02-literal-alternate/sherlock-ru | 899 | 10450.57 ± 1.3% | not timed | not timed | 9704.56 ± 0.5% | 24.73 ± 1.0% | not timed | not timed | 10504.26 ± 3.3% | | 0.99 | 1.08 | 422.64 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2490.34 ± 1.1% | not timed | not timed | 1191.79 ± 0.4% | 10.62 ± 0.7% | not timed | not timed | 2507.74 ± 7.9% | | 0.99 | 2.09 | 234.54 |
| 02-literal-alternate/sherlock-zh | 207 | 19755.25 ± 1.0% | not timed | not timed | 12577.11 ± 1.1% | 35.39 ± 1.3% | not timed | not timed | 19864.02 ± 1.8% | | 0.99 | 1.57 | 558.15 |
| 03-date/ascii | 111817 | 144.90 ± 1.7% | not timed | not timed | 99.84 ± 24.2% | 0.22 ± 3.0% | not timed | not timed | 145.71 ± 2.4% | | 0.99 | 1.45 | 654.22 |
| 04-ruff-noqa/real | 84 | 502.59 ± 0.6% | not timed | not timed | 510.36 ± 6.1% | 20.86 ± 2.4% | not timed | not timed | 501.08 ± 5.6% | | 1.00 | 0.98 | 24.09 |
| 04-ruff-noqa/tweaked | 44 | 913.24 ± 0.5% | not timed | not timed | 515.13 ± 0.3% | 369.38 ± 2.6% | not timed | not timed | 914.52 ± 0.4% | | 1.00 | 1.77 | 2.47 |
| 05-lexer-veryl/single | 124800 | 4.44 ± 1.5% | not timed | not timed | 5.21 ± 8.1% | 0.26 ± 3.3% | not timed | not timed | 4.48 ± 7.5% | | 0.99 | 0.85 | 17.42 |
| 06-cloud-flare-redos/original | 107 | 457.51 ± 10.4% | not timed | not timed | 227.35 ± 0.6% | 25.50 ± 1.2% | not timed | not timed | 457.34 ± 0.5% | | 1.00 | 2.01 | 17.94 |
| 06-cloud-flare-redos/simplified-short | 102 | 447.34 ± 12.5% | not timed | not timed | 236.24 ± 0.3% | 27.48 ± 9.2% | not timed | not timed | 458.67 ± 0.2% | | 0.98 | 1.89 | 16.28 |
| 06-cloud-flare-redos/simplified-long | 10000 | 583.47 ± 0.2% | not timed | not timed | 257.29 ± 2.1% | 29.71 ± 0.6% | not timed | not timed | 583.43 ± 1.7% | | 1.00 | 2.27 | 19.64 |
| 07-unicode-character-data/parse-line | 558784 | 246.65 ± 1.9% | not timed | not timed | 202.20 ± 0.4% | 47.26 ± 2.2% | not timed | not timed | 247.87 ± 1.7% | | 1.00 | 1.22 | 5.22 |
| 08-words/all-english | 56691 | 131.30 ± 2.0% | not timed | not timed | 83.35 ± 10.4% | 12.16 ± 17.0% | not timed | not timed | 119.89 ± 7.0% | | 1.10 | 1.58 | 10.80 |
| 08-words/long-english | 839 | 619.56 ± 0.8% | not timed | not timed | 584.34 ± 0.2% | 33.19 ± 0.7% | not timed | not timed | 619.92 ± 0.2% | | 1.00 | 1.06 | 18.67 |
| 09-aws-keys/full | 0 | 1080.83 ± 0.6% | not timed | not timed | 507.09 ± 0.9% | 66.70 ± 3.6% | not timed | not timed | 1081.19 ± 0.2% | | 1.00 | 2.13 | 16.20 |
| 09-aws-keys/quick | 0 | 1214.23 ± 0.5% | not timed | not timed | 955.65 ± 10.2% | 403.22 ± 2.1% | not timed | not timed | 1215.72 ± 0.4% | | 1.00 | 1.27 | 3.01 |
| 10-bounded-repeat/letters-en | 1833 | 679.53 ± 0.9% | not timed | not timed | 556.42 ± 0.5% | 22.95 ± 38.1% | not timed | not timed | 680.25 ± 0.6% | | 1.00 | 1.22 | 29.61 |
| 10-bounded-repeat/letters-ru | 3475 | 522.14 ± 1.0% | not timed | not timed | 482.24 ± 2.1% | 25.59 ± 6.9% | not timed | not timed | 522.81 ± 1.6% | | 1.00 | 1.08 | 20.41 |
| 10-bounded-repeat/context | 53 | 107.28 ± 36.6% | not timed | not timed | 70.00 ± 0.9% | 22.52 ± 1.7% | not timed | not timed | 104.71 ± 1.4% | | 1.02 | 1.53 | 4.76 |
| 10-bounded-repeat/capitals | 11 | 640.18 ± 7.8% | not timed | not timed | 603.91 ± 0.2% | 40.20 ± 0.4% | not timed | not timed | 641.86 ± 8.2% | | 1.00 | 1.06 | 15.92 |
| 11-unstructured-to-json/extract | 600 | 74.31 ± 1.1% | not timed | not timed | 81.50 ± 0.9% | 51.69 ± 5.5% | not timed | not timed | 74.46 ± 2.1% | | 1.00 | 0.91 | 1.44 |
| 12-dictionary/single | 1 | 508.52 ± 5.2% | not timed | not timed | 479.97 ± 0.2% | 0.39 ± 3.7% | not timed | not timed | 512.55 ± 4.0% | | 0.99 | 1.06 | 1293.05 |
| 14-quadratic/1x | 100 | 28.04 ± 30.6% | not timed | not timed | 11.99 ± 1.0% | 1.02 ± 2.8% | not timed | not timed | 28.04 ± 1.3% | | 1.00 | 2.34 | 27.40 |
| 14-quadratic/2x | 200 | 25.21 ± 25.8% | not timed | not timed | 6.11 ± 6.6% | 0.56 ± 2.7% | not timed | not timed | 25.23 ± 0.9% | | 1.00 | 4.13 | 45.41 |
| 14-quadratic/10x | 1000 | 14.90 ± 1.3% | not timed | not timed | 1.22 ± 0.2% | 0.12 ± 1.1% | not timed | not timed | 14.87 ± 4.1% | | 1.00 | 12.26 | 123.64 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.25 ± 1.3% | not timed | not timed | 0.46 ± 17.5% | 0.63 ± 9.8% | not timed | not timed | 1.25 ± 5.7% | | 1.00 | 2.73 | 1.99 |
| 04-ruff-noqa/compile-real | 1 | 122.44 ± 1.5% | not timed | not timed | 16.96 ± 0.5% | 164.72 ± 4.8% | not timed | not timed | 121.37 ± 14.1% | | 1.01 | 7.22 | 0.74 |
| 05-lexer-veryl/compile-single | 1 | 15.56 ± 1.5% | not timed | not timed | 2.98 ± 13.9% | 7.76 ± 4.2% | not timed | not timed | 15.86 ± 0.8% | | 0.98 | 5.22 | 2.00 |
| 07-unicode-character-data/compile | 1 | 129.80 ± 1.1% | not timed | not timed | 30.41 ± 0.5% | 42.94 ± 17.0% | not timed | not timed | 130.32 ± 1.0% | | 1.00 | 4.27 | 3.02 |
| 09-aws-keys/compile-full | 1 | 53.38 ± 4.2% | not timed | not timed | 9.79 ± 6.3% | 27.47 ± 4.2% | not timed | not timed | 54.84 ± 13.9% | | 0.97 | 5.45 | 1.94 |
| 09-aws-keys/compile-quick | 1 | 193.33 ± 1.1% | not timed | not timed | 57.48 ± 9.5% | 155.47 ± 38.4% | not timed | not timed | 194.80 ± 0.9% | | 0.99 | 3.36 | 1.24 |
| 10-bounded-repeat/compile-context | 1 | 57.03 ± 1.0% | not timed | not timed | 13.40 ± 0.3% | 19.94 ± 2.7% | not timed | not timed | 58.11 ± 1.0% | | 0.98 | 4.26 | 2.86 |
| 10-bounded-repeat/compile-capitals | 1 | 84.60 ± 0.9% | not timed | not timed | 9.78 ± 0.5% | 29.05 ± 7.4% | not timed | not timed | 86.24 ± 9.6% | | 0.98 | 8.65 | 2.91 |
| 11-unstructured-to-json/compile | 1 | 197.14 ± 1.3% | not timed | not timed | 47.07 ± 0.7% | 77.50 ± 4.9% | not timed | not timed | 198.65 ± 1.5% | | 0.99 | 4.19 | 2.54 |
| 12-dictionary/compile-single | 1 | 0.34 ± 0.2% | not timed | not timed | 0.08 ± 3.3% | 0.10 ± 31.2% | not timed | not timed | 0.34 ± 0.9% | | 0.99 | 4.19 | 3.27 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.08 ± 4.3% | not timed | not timed | 6.71 ± 0.5% | 0.63 ± 11.1% | not timed | not timed | 7.02 ± 1.1% | | 1.01 | 1.05 | 11.30 |
| dictionary/search/english-10 | 690 | 371.97 ± 9.7% | not timed | not timed | 151.83 ± 3.7% | 0.01 ± 1.1% | not timed | not timed | 370.45 ± 6.2% | | 1.00 | 2.45 | 54219.13 |
| dictionary/search/english-15 | 15 | 507.59 ± 5.6% | not timed | not timed | 479.59 ± 1.1% | 0.36 ± 4.9% | not timed | not timed | 509.42 ± 1.6% | | 1.00 | 1.06 | 1415.32 |
| folly/awyer-inn-busted | 1 | 24098.67 ± 0.2% | not timed | not timed | 132.00 ± 0.6% | 47.46 ± 0.3% | not timed | not timed | 24095.49 ± 1.1% | | 1.00 | 182.56 | 507.81 |
| folly/literal-never-match-rare | 0 | 67378.53 ± 1.5% | not timed | not timed | 46181.26 ± 0.9% | 68825.98 ± 0.4% | not timed | not timed | 67379.17 ± 1.3% | | 1.00 | 1.46 | 0.98 |
| folly/literal-never-match-frequent | 0 | 52503.37 ± 1.3% | not timed | not timed | 45959.82 ± 0.6% | 2586.27 ± 0.4% | not timed | not timed | 52583.45 ± 2.2% | | 1.00 | 1.14 | 20.30 |
| folly/literal-never-match-tricksy | 1 | 27281.24 ± 1.5% | not timed | not timed | 6151.34 ± 0.3% | 1716.50 ± 1.2% | not timed | not timed | 27294.79 ± 1.0% | | 1.00 | 4.44 | 15.89 |
| grep/every-line | 239963 | 1408.89 ± 0.5% | not timed | not timed | 966.10 ± 0.9% | 373.95 ± 10.1% | not timed | not timed | 1413.72 ± 0.6% | | 1.00 | 1.46 | 3.77 |
| grep/long-words-ascii | 5073 | 558.12 ± 0.4% | not timed | not timed | 497.32 ± 6.9% | 51.74 ± 7.9% | not timed | not timed | 555.79 ± 0.9% | | 1.00 | 1.12 | 10.79 |
| imported/leipzig/twain | 811 | 57420.94 ± 2.8% | not timed | not timed | 43157.57 ± 1.2% | 12881.07 ± 11.7% | not timed | not timed | 56580.27 ± 2.3% | | 1.01 | 1.33 | 4.46 |
| imported/leipzig/twain-insensitive | 965 | 16531.98 ± 8.1% | not timed | not timed | 13421.40 ± 2.7% | 44.43 ± 4.3% | not timed | not timed | 16658.37 ± 24.9% | | 0.99 | 1.23 | 372.10 |
| imported/leipzig/shing | 1540 | 29325.48 ± 6.3% | not timed | not timed | 21708.64 ± 3.6% | 37.95 ± 0.7% | not timed | not timed | 28782.86 ± 4.9% | | 1.02 | 1.35 | 772.67 |
| imported/leipzig/huck-saw | 262 | 24658.75 ± 11.5% | not timed | not timed | 18649.41 ± 1.1% | 35.95 ± 2.3% | not timed | not timed | 24648.35 ± 1.3% | | 1.00 | 1.32 | 685.94 |
| imported/leipzig/word-ending-nn | 262 | 609.09 ± 0.2% | not timed | not timed | 603.54 ± 0.2% | 27.52 ± 0.2% | not timed | not timed | 609.08 ± 0.4% | | 1.00 | 1.01 | 22.13 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11386.82 ± 0.2% | not timed | not timed | 3840.38 ± 2.2% | 12.08 ± 1.3% | not timed | not timed | 11347.20 ± 1.3% | | 1.00 | 2.97 | 942.82 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 21374.02 ± 2.2% | not timed | not timed | 17577.49 ± 0.5% | 19.27 ± 1.7% | not timed | not timed | 21529.54 ± 1.4% | | 0.99 | 1.22 | 1109.05 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5484.84 ± 0.3% | not timed | not timed | 793.04 ± 1.0% | 12.04 ± 3.1% | not timed | not timed | 5487.58 ± 0.5% | | 1.00 | 6.92 | 455.55 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 17701.57 ± 2.4% | not timed | not timed | 602.30 ± 0.1% | 12.45 ± 1.5% | not timed | not timed | 17712.82 ± 2.4% | | 1.00 | 29.39 | 1421.97 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 16429.05 ± 3.4% | not timed | not timed | 602.73 ± 0.2% | 10.78 ± 1.1% | not timed | not timed | 16711.76 ± 1.8% | | 0.98 | 27.26 | 1524.69 |
| imported/leipzig/tom-river | 2 | 12693.46 ± 3.0% | not timed | not timed | 13289.70 ± 2.2% | 34.81 ± 0.7% | not timed | not timed | 12741.86 ± 5.6% | | 1.00 | 0.96 | 364.64 |
| imported/leipzig/ing | 78424 | 597.96 ± 0.5% | not timed | not timed | 561.39 ± 0.3% | 30.66 ± 5.5% | not timed | not timed | 573.09 ± 0.7% | | 1.04 | 1.07 | 19.50 |
| imported/leipzig/ing-whitespace | 55248 | 1903.99 ± 1.0% | not timed | not timed | 2145.01 ± 0.6% | 22.32 ± 5.2% | not timed | not timed | 1910.83 ± 0.8% | | 1.00 | 0.89 | 85.31 |
| imported/leipzig/awyer-inn | 209 | 10910.15 ± 0.5% | not timed | not timed | 13685.58 ± 2.0% | 24.67 ± 2.8% | not timed | not timed | 10924.68 ± 0.8% | | 1.00 | 0.80 | 442.20 |
| imported/leipzig/quotes-bounded | 8886 | 2299.01 ± 40.1% | not timed | not timed | 3258.13 ± 6.6% | 40.51 ± 4.6% | not timed | not timed | 2298.79 ± 3.6% | | 1.00 | 0.71 | 56.75 |
| imported/leipzig/non-ascii-alternate | 2 | 39779.83 ± 5.8% | not timed | not timed | 19542.35 ± 1.7% | 56.79 ± 7.1% | not timed | not timed | 40018.38 ± 2.3% | | 0.99 | 2.04 | 700.44 |
| imported/leipzig/math-symbols | 69 | 1820.97 ± 1.4% | not timed | not timed | 602.86 ± 0.6% | 39.30 ± 4.4% | not timed | not timed | 1824.36 ± 0.3% | | 1.00 | 3.02 | 46.34 |
| imported/leipzig/bounded-strings-ending-z | 0 | 609.63 ± 0.2% | not timed | not timed | 604.40 ± 0.4% | 25.68 ± 2.9% | not timed | not timed | 610.05 ± 0.2% | | 1.00 | 1.01 | 23.74 |
| imported/lh3lh3-reb/uri | 17549 | 963.17 ± 1.0% | not timed | not timed | 1126.49 ± 8.7% | 30.77 ± 4.7% | not timed | not timed | 962.44 ± 0.4% | | 1.00 | 0.86 | 31.30 |
| imported/lh3lh3-reb/email | 15057 | 1456.57 ± 1.1% | not timed | not timed | 1123.32 ± 9.9% | 22.54 ± 3.0% | not timed | not timed | 1451.49 ± 0.3% | | 1.00 | 1.30 | 64.63 |
| imported/lh3lh3-reb/date | 668 | 1173.46 ± 0.8% | not timed | not timed | 1010.11 ± 1.0% | 41.39 ± 9.7% | not timed | not timed | 1167.65 ± 0.9% | | 1.00 | 1.16 | 28.35 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 759.62 ± 15.2% | not timed | not timed | 443.12 ± 0.3% | 14.47 ± 1.4% | not timed | not timed | 759.68 ± 16.0% | | 1.00 | 1.71 | 52.48 |
| imported/mariomka/email | 92 | 39373.38 ± 0.8% | not timed | not timed | 59699.86 ± 1.0% | 35.85 ± 0.6% | not timed | not timed | 39463.69 ± 1.7% | | 1.00 | 0.66 | 1098.19 |
| imported/mariomka/uri | 5301 | 6683.00 ± 0.5% | not timed | not timed | 7853.52 ± 1.1% | 35.83 ± 0.7% | not timed | not timed | 6706.57 ± 1.0% | | 1.00 | 0.85 | 186.52 |
| imported/mariomka/ip | 5 | 2514.16 ± 2.3% | not timed | not timed | 2321.97 ± 7.5% | 22.96 ± 5.5% | not timed | not timed | 2522.93 ± 3.0% | | 1.00 | 1.08 | 109.52 |
| imported/rsc/no-exponential | 0 | 874.54 ± 0.6% | not timed | not timed | 415.19 ± 0.8% | 24.11 ± 1.1% | not timed | not timed | 864.33 ± 4.6% | | 1.01 | 2.11 | 36.27 |
| imported/rsc/literal | 1 | 2690.28 ± 3.3% | not timed | not timed | 2195.66 ± 14.8% | 224.30 ± 14.8% | not timed | not timed | 2699.25 ± 21.9% | | 1.00 | 1.23 | 11.99 |
| imported/rsc/not-literal | 2 | 1073.29 ± 16.2% | not timed | not timed | 818.54 ± 7.1% | 30.97 ± 21.4% | not timed | not timed | 1070.80 ± 0.3% | | 1.00 | 1.31 | 34.65 |
| imported/rsc/match-class | 1 | 1995.35 ± 23.5% | not timed | not timed | 1820.11 ± 0.7% | 41.95 ± 8.7% | not timed | not timed | 1994.69 ± 46.0% | | 1.00 | 1.10 | 47.57 |
| imported/rsc/match-class-in-range | 1 | 1992.87 ± 1.7% | not timed | not timed | 3352.54 ± 1.2% | 41.83 ± 7.3% | not timed | not timed | 1994.35 ± 1.0% | | 1.00 | 0.59 | 47.64 |
| imported/rsc/match-class-unicode | 1 | 574.50 ± 0.4% | not timed | not timed | 521.22 ± 0.1% | 81.24 ± 24.7% | not timed | not timed | 563.95 ± 2.0% | | 1.02 | 1.10 | 7.07 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1509.97 ± 0.5% | not timed | not timed | 1138.90 ± 23.3% | 345.81 ± 22.7% | not timed | not timed | 1493.41 ± 13.7% | | 1.01 | 1.33 | 4.37 |
| imported/rsc/anchored-literal-long-non-match | 0 | 22618.06 ± 0.3% | not timed | not timed | 17223.24 ± 14.2% | 5102.59 ± 9.4% | not timed | not timed | 22663.29 ± 0.1% | | 1.00 | 1.31 | 4.43 |
| imported/rsc/anchored-literal-short-match | 4 | 778.56 ± 1.2% | not timed | not timed | 569.55 ± 0.7% | 106.28 ± 7.2% | not timed | not timed | 785.22 ± 1.5% | | 0.99 | 1.37 | 7.33 |
| imported/rsc/anchored-literal-long-match | 4 | 11647.24 ± 4.7% | not timed | not timed | 8589.33 ± 3.5% | 1632.18 ± 15.3% | not timed | not timed | 11769.59 ± 3.0% | | 0.99 | 1.36 | 7.14 |
| imported/rsc/one-pass-short | 17 | 524.73 ± 2.1% | not timed | not timed | 250.36 ± 0.2% | 39.09 ± 15.7% | not timed | not timed | 521.00 ± 7.1% | | 1.01 | 2.10 | 13.42 |
| imported/rsc/one-pass-short-not | 17 | 326.77 ± 22.9% | not timed | not timed | 268.06 ± 0.9% | 36.63 ± 13.3% | not timed | not timed | 323.29 ± 10.3% | | 1.01 | 1.22 | 8.92 |
| imported/rsc/one-pass-long-prefix | 26 | 453.38 ± 4.3% | not timed | not timed | 322.92 ± 0.3% | 122.68 ± 10.4% | not timed | not timed | 464.46 ± 15.3% | | 0.98 | 1.40 | 3.70 |
| imported/rsc/one-pass-long-prefix-not | 26 | 458.46 ± 9.1% | not timed | not timed | 322.63 ± 3.4% | 85.11 ± 20.7% | not timed | not timed | 467.18 ± 2.8% | | 0.98 | 1.42 | 5.39 |
| imported/rsc/long-needle1 | 31 | 68944.00 ± 0.9% | not timed | not timed | 45792.34 ± 0.3% | 4.24 ± 3.6% | not timed | not timed | 68483.30 ± 1.4% | | 1.01 | 1.51 | 16250.52 |
| imported/rsc/long-needle2 | 31 | 68240.85 ± 2.5% | not timed | not timed | 227.75 ± 0.2% | 4.24 ± 1.3% | not timed | not timed | 68629.67 ± 1.0% | | 0.99 | 299.63 | 16105.25 |
| imported/rsc/easy0-32 | 26 | 1860.46 ± 2.1% | not timed | not timed | 1923.55 ± 2.1% | 164.78 ± 22.5% | not timed | not timed | 1863.26 ± 0.3% | | 1.00 | 0.97 | 11.29 |
| imported/rsc/easy0-1k | 26 | 21243.22 ± 3.0% | not timed | not timed | 20590.10 ± 0.3% | 2665.17 ± 12.4% | not timed | not timed | 21421.91 ± 2.2% | | 0.99 | 1.03 | 7.97 |
| imported/rsc/easy0-32k | 26 | 65954.54 ± 0.5% | not timed | not timed | 43744.80 ± 1.0% | 26333.55 ± 24.6% | not timed | not timed | 65506.36 ± 2.4% | | 1.01 | 1.51 | 2.50 |
| imported/rsc/easy0-1mb | 26 | 72822.74 ± 1.0% | not timed | not timed | 45770.85 ± 0.3% | 67181.59 ± 0.9% | not timed | not timed | 72745.10 ± 1.5% | | 1.00 | 1.59 | 1.08 |
| imported/rsc/easy1-32 | 19 | 903.86 ± 2.9% | not timed | not timed | 762.42 ± 1.4% | 148.04 ± 57.0% | not timed | not timed | 900.55 ± 0.8% | | 1.00 | 1.19 | 6.11 |
| imported/rsc/easy1-1k | 19 | 18327.13 ± 3.7% | not timed | not timed | 15589.00 ± 9.7% | 2637.89 ± 16.6% | not timed | not timed | 18475.09 ± 2.5% | | 0.99 | 1.18 | 6.95 |
| imported/rsc/easy1-32k | 19 | 582075.93 ± 0.5% | not timed | not timed | 488689.19 ± 0.9% | 29080.63 ± 48.2% | not timed | not timed | 581676.88 ± 2.9% | | 1.00 | 1.19 | 20.02 |
| imported/rsc/easy1-1mb | 19 | 18549968.87 ± 1.0% | not timed | not timed | 15622370.40 ± 0.4% | 67909.44 ± 0.7% | not timed | not timed | 18642091.79 ± 0.6% | | 1.00 | 1.19 | 273.16 |
| imported/rsc/medium-32 | 27 | 843.79 ± 6.6% | not timed | not timed | 742.62 ± 8.0% | 82.55 ± 11.2% | not timed | not timed | 857.76 ± 0.5% | | 0.98 | 1.14 | 10.22 |
| imported/rsc/medium-1k | 27 | 15254.89 ± 0.7% | not timed | not timed | 13269.64 ± 0.9% | 83.18 ± 37.2% | not timed | not timed | 15274.93 ± 1.5% | | 1.00 | 1.15 | 183.39 |
| imported/rsc/medium-32k | 27 | 476157.76 ± 0.7% | not timed | not timed | 412516.30 ± 2.5% | 53.26 ± 15.2% | not timed | not timed | 474654.36 ± 12.5% | | 1.00 | 1.15 | 8940.24 |
| imported/rsc/medium-1mb | 27 | 15215046.96 ± 9.4% | not timed | not timed | 13236035.41 ± 0.4% | 54.07 ± 5.1% | not timed | not timed | 15243476.44 ± 0.8% | | 1.00 | 1.15 | 281379.56 |
| imported/rsc/hard-32 | 58 | 449.68 ± 1.0% | not timed | not timed | 387.32 ± 2.6% | 53.43 ± 10.5% | not timed | not timed | 450.63 ± 0.3% | | 1.00 | 1.16 | 8.42 |
| imported/rsc/hard-1k | 27 | 14786.51 ± 1.5% | not timed | not timed | 12434.24 ± 1.1% | 44.99 ± 0.5% | not timed | not timed | 14864.46 ± 0.7% | | 0.99 | 1.19 | 328.64 |
| imported/rsc/hard-32k | 27 | 459172.91 ± 2.8% | not timed | not timed | 407978.40 ± 3.8% | 32.88 ± 7.0% | not timed | not timed | 464123.39 ± 1.3% | | 0.99 | 1.13 | 13965.37 |
| imported/rsc/hard-1mb | 51 | 8930801.94 ± 0.2% | not timed | not timed | 7838543.26 ± 15.3% | 33.07 ± 0.4% | not timed | not timed | 8934190.07 ± 0.5% | | 1.00 | 1.14 | 270095.82 |
| imported/rsc/reallyhard0-32 | 58 | 285.24 ± 3.1% | not timed | not timed | 246.43 ± 10.7% | 53.36 ± 18.8% | not timed | not timed | 284.91 ± 0.3% | | 1.00 | 1.16 | 5.35 |
| imported/rsc/reallyhard0-1k | 27 | 592.54 ± 0.4% | not timed | not timed | 579.86 ± 0.2% | 44.85 ± 6.3% | not timed | not timed | 592.44 ± 1.1% | | 1.00 | 1.02 | 13.21 |
| imported/rsc/reallyhard0-32k | 27 | 607.90 ± 3.0% | not timed | not timed | 602.98 ± 0.7% | 32.71 ± 2.2% | not timed | not timed | 608.67 ± 0.5% | | 1.00 | 1.01 | 18.59 |
| imported/rsc/reallyhard0-1mb | 51 | 608.96 ± 0.1% | not timed | not timed | 604.04 ± 0.4% | 33.04 ± 0.1% | not timed | not timed | 604.47 ± 18.1% | | 1.01 | 1.01 | 18.43 |
| imported/rsc/reallyreallyhard0-32 | 47 | 338.62 ± 2.0% | not timed | not timed | 210.38 ± 0.4% | 65.84 ± 15.6% | not timed | not timed | 339.39 ± 1.7% | | 1.00 | 1.61 | 5.14 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7859.49 ± 3.8% | not timed | not timed | 7723.38 ± 12.8% | 36.94 ± 0.5% | not timed | not timed | 7863.10 ± 0.4% | | 1.00 | 1.02 | 212.74 |
| imported/rsc/reallyreallyhard0-32k | 16 | 52641.27 ± 4.0% | not timed | not timed | 36802.73 ± 12.9% | 26.79 ± 0.9% | not timed | not timed | 52311.87 ± 0.6% | | 1.01 | 1.43 | 1965.00 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 62958.06 ± 1.4% | not timed | not timed | 45368.28 ± 0.3% | 27.12 ± 17.4% | not timed | not timed | 63088.68 ± 0.3% | | 1.00 | 1.39 | 2321.24 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 326.47 ± 2.6% | not timed | not timed | 214.57 ± 10.5% | 65.93 ± 33.9% | not timed | not timed | 326.81 ± 9.4% | | 1.00 | 1.52 | 4.95 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6277.55 ± 0.4% | not timed | not timed | 7480.37 ± 0.6% | 36.90 ± 33.5% | not timed | not timed | 6283.18 ± 1.5% | | 1.00 | 0.84 | 170.11 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 48172.97 ± 0.2% | not timed | not timed | 36691.72 ± 4.1% | 27.05 ± 0.7% | not timed | not timed | 48124.17 ± 3.2% | | 1.00 | 1.31 | 1780.90 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 64163.62 ± 1.0% | not timed | not timed | 45246.74 ± 41.5% | 27.17 ± 1.2% | not timed | not timed | 64178.85 ± 0.6% | | 1.00 | 1.42 | 2361.98 |
| imported/sherlock/name-sherlock | 776 | 51969.67 ± 1.3% | not timed | not timed | 39878.28 ± 1.1% | 12645.35 ± 23.1% | not timed | not timed | 52491.44 ± 1.3% | | 0.99 | 1.30 | 4.11 |
| imported/sherlock/name-holmes | 2766 | 29436.05 ± 1.2% | not timed | not timed | 29777.47 ± 1.3% | 4189.34 ± 2.6% | not timed | not timed | 29687.62 ± 1.1% | | 0.99 | 0.99 | 7.03 |
| imported/sherlock/name-sherlock-holmes | 1365 | 52697.72 ± 1.7% | not timed | not timed | 39682.23 ± 2.2% | 10488.22 ± 32.1% | not timed | not timed | 52451.44 ± 1.5% | | 1.00 | 1.33 | 5.02 |
| imported/sherlock/name-sherlock-casei | 816 | 46714.02 ± 0.1% | not timed | not timed | 11520.41 ± 0.3% | 33.68 ± 1.2% | not timed | not timed | 46774.45 ± 1.3% | | 1.00 | 4.05 | 1386.80 |
| imported/sherlock/name-holmes-casei | 2802 | 23414.68 ± 0.8% | not timed | not timed | 7661.84 ± 5.4% | 44.40 ± 32.0% | not timed | not timed | 23459.79 ± 4.5% | | 1.00 | 3.06 | 527.32 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 37536.44 ± 0.5% | not timed | not timed | 11246.53 ± 0.4% | 33.63 ± 2.3% | not timed | not timed | 37623.28 ± 1.1% | | 1.00 | 3.34 | 1116.23 |
| imported/sherlock/name-whitespace | 1461 | 27984.66 ± 1.3% | not timed | not timed | 27558.89 ± 13.9% | 8298.25 ± 24.4% | not timed | not timed | 28213.13 ± 3.9% | | 0.99 | 1.02 | 3.37 |
| imported/sherlock/name-alt1 | 1142 | 29056.34 ± 0.2% | not timed | not timed | 28955.93 ± 0.5% | 5640.18 ± 27.0% | not timed | not timed | 28996.05 ± 1.4% | | 1.00 | 1.00 | 5.15 |
| imported/sherlock/name-alt2 | 3542 | 17794.13 ± 0.9% | not timed | not timed | 10058.17 ± 0.7% | 36.03 ± 0.7% | not timed | not timed | 17773.49 ± 0.4% | | 1.00 | 1.77 | 493.88 |
| imported/sherlock/name-alt3 | 4507 | 11811.68 ± 0.2% | not timed | not timed | 9205.59 ± 0.1% | 11.29 ± 1.2% | not timed | not timed | 11799.83 ± 1.0% | | 1.00 | 1.28 | 1046.66 |
| imported/sherlock/name-alt3-casei | 4593 | 3525.79 ± 3.4% | not timed | not timed | 1295.92 ± 8.3% | 7.43 ± 13.2% | not timed | not timed | 3571.37 ± 3.6% | | 0.99 | 2.72 | 474.55 |
| imported/sherlock/name-alt4 | 3686 | 9901.26 ± 0.3% | not timed | not timed | 8110.18 ± 0.5% | 35.91 ± 6.4% | not timed | not timed | 9891.40 ± 16.0% | | 1.00 | 1.22 | 275.71 |
| imported/sherlock/name-alt4-casei | 4254 | 5427.83 ± 1.6% | not timed | not timed | 4454.15 ± 1.4% | 20.90 ± 26.7% | not timed | not timed | 5450.96 ± 1.4% | | 1.00 | 1.22 | 259.69 |
| imported/sherlock/name-alt5 | 4028 | 14771.60 ± 0.4% | not timed | not timed | 9650.18 ± 0.9% | 24.86 ± 0.8% | not timed | not timed | 14746.84 ± 0.4% | | 1.00 | 1.53 | 594.23 |
| imported/sherlock/name-alt5-casei | 4104 | 6932.90 ± 0.6% | not timed | not timed | 3003.93 ± 4.5% | 15.51 ± 0.4% | not timed | not timed | 6912.28 ± 1.3% | | 1.00 | 2.31 | 446.97 |
| imported/sherlock/no-match-uncommon | 0 | 67633.10 ± 0.2% | not timed | not timed | 57631.09 ± 0.4% | 57394.72 ± 1.0% | not timed | not timed | 67606.46 ± 1.8% | | 1.00 | 1.17 | 1.18 |
| imported/sherlock/no-match-common | 0 | 66121.76 ± 1.4% | not timed | not timed | 57643.34 ± 0.7% | 2141.11 ± 0.2% | not timed | not timed | 66157.80 ± 0.5% | | 1.00 | 1.15 | 30.88 |
| imported/sherlock/no-match-really-common | 0 | 51687.17 ± 1.1% | not timed | not timed | 49465.25 ± 5.1% | 2139.43 ± 9.3% | not timed | not timed | 51718.45 ± 6.3% | | 1.00 | 1.04 | 24.16 |
| imported/sherlock/the-lower | 21654 | 3309.93 ± 10.2% | not timed | not timed | 4533.67 ± 1.4% | 286.22 ± 17.1% | not timed | not timed | 3321.75 ± 10.4% | | 1.00 | 0.73 | 11.56 |
| imported/sherlock/the-upper | 2223 | 22161.24 ± 1.3% | not timed | not timed | 29041.48 ± 3.1% | 3036.30 ± 11.6% | not timed | not timed | 22301.12 ± 2.2% | | 0.99 | 0.76 | 7.30 |
| imported/sherlock/the-casei | 23961 | 2990.91 ± 1.6% | not timed | not timed | 1363.88 ± 16.6% | 41.27 ± 14.4% | not timed | not timed | 2995.87 ± 0.6% | | 1.00 | 2.19 | 72.47 |
| imported/sherlock/everything-greedy | 581881 | 289.06 ± 10.4% | not timed | not timed | 174.01 ± 0.4% | 30.66 ± 15.1% | not timed | not timed | 291.01 ± 3.3% | | 0.99 | 1.66 | 9.43 |
| imported/sherlock/everything-greedy-nl | 594933 | 510.45 ± 0.2% | not timed | not timed | 224.06 ± 1.0% | 34.73 ± 0.7% | not timed | not timed | 510.34 ± 0.8% | | 1.00 | 2.28 | 14.70 |
| imported/sherlock/letters | 447175 | 60.06 ± 24.3% | not timed | not timed | 34.08 ± 2.2% | 5.69 ± 24.6% | not timed | not timed | 65.96 ± 9.5% | | 0.91 | 1.76 | 10.55 |
| imported/sherlock/letters-upper | 14180 | 447.49 ± 9.2% | not timed | not timed | 371.47 ± 0.2% | 31.13 ± 30.7% | not timed | not timed | 447.80 ± 0.4% | | 1.00 | 1.20 | 14.38 |
| imported/sherlock/letters-lower | 432995 | 67.36 ± 4.0% | not timed | not timed | 34.95 ± 0.3% | 6.62 ± 53.9% | not timed | not timed | 67.24 ± 2.0% | | 1.00 | 1.93 | 10.18 |
| imported/sherlock/words | 447639 | 120.43 ± 17.3% | not timed | not timed | 83.66 ± 4.4% | 14.24 ± 27.8% | not timed | not timed | 122.60 ± 8.9% | | 0.98 | 1.44 | 8.46 |
| imported/sherlock/before-holmes | 4073 | 13597.05 ± 0.2% | not timed | not timed | 13331.10 ± 0.3% | 25.74 ± 1.3% | not timed | not timed | 13608.17 ± 0.2% | | 1.00 | 1.02 | 528.28 |
| imported/sherlock/before-after-holmes | 2593 | 13080.71 ± 0.3% | not timed | not timed | 14912.86 ± 5.9% | 25.86 ± 0.7% | not timed | not timed | 13116.27 ± 0.3% | | 1.00 | 0.88 | 505.91 |
| imported/sherlock/holmes-cochar-watson | 150 | 9990.09 ± 3.7% | not timed | not timed | 7658.58 ± 9.1% | 35.06 ± 32.8% | not timed | not timed | 10011.96 ± 0.4% | | 1.00 | 1.30 | 284.90 |
| imported/sherlock/holmes-coword-watson | 14309 | 1272.93 ± 0.2% | not timed | not timed | 1231.33 ± 0.3% | 7.60 ± 1.2% | not timed | not timed | 1272.33 ± 0.2% | | 1.00 | 1.03 | 167.45 |
| imported/sherlock/quotes | 14437 | 1519.19 ± 1.0% | not timed | not timed | 2281.64 ± 2.1% | 37.60 ± 0.7% | not timed | not timed | 1521.65 ± 14.0% | | 1.00 | 0.67 | 40.41 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 35108.02 ± 1.3% | not timed | not timed | 31194.67 ± 0.8% | 40.26 ± 14.6% | not timed | not timed | 33485.41 ± 15.0% | | 1.05 | 1.13 | 872.02 |
| imported/sherlock/word-ending-n | 35297 | 471.67 ± 0.2% | not timed | not timed | 404.95 ± 0.2% | 25.86 ± 0.5% | not timed | not timed | 472.16 ± 0.2% | | 1.00 | 1.16 | 18.24 |
| imported/sherlock/repeated-class-negation | 2130 | 16607.41 ± 0.4% | not timed | not timed | 16511.59 ± 2.6% | 12.31 ± 5.6% | not timed | not timed | 16661.56 ± 14.0% | | 1.00 | 1.01 | 1348.65 |
| imported/sherlock/ing-suffix | 20547 | 571.09 ± 0.6% | not timed | not timed | 510.27 ± 0.2% | 30.71 ± 33.8% | not timed | not timed | 550.10 ± 1.7% | | 1.04 | 1.12 | 18.59 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1715.82 ± 3.0% | not timed | not timed | 2895.36 ± 1.7% | 22.74 ± 16.6% | not timed | not timed | 1721.18 ± 1.1% | | 1.00 | 0.59 | 75.45 |
| opt/accelerate/whole-line | 239963 | 501.75 ± 0.3% | not timed | not timed | 414.50 ± 0.1% | 91.84 ± 16.2% | not timed | not timed | 432.82 ± 1.1% | | 1.16 | 1.21 | 5.46 |
| opt/accelerate/non-dna | 16745 | 447.27 ± 1.6% | not timed | not timed | 439.42 ± 0.2% | 29.94 ± 16.8% | not timed | not timed | 416.10 ± 12.1% | | 1.07 | 1.02 | 14.94 |
| opt/backtrack/words-english | 40536 | 135.22 ± 3.7% | not timed | not timed | 111.25 ± 1.5% | 20.95 ± 17.6% | not timed | not timed | 131.34 ± 3.2% | | 1.03 | 1.22 | 6.45 |
| opt/fixed-length/too-small-ascii | 0 | 1368.12 ± 0.5% | not timed | not timed | 707.47 ± 24.1% | 123.37 ± 2.4% | not timed | not timed | 1367.73 ± 13.5% | | 1.00 | 1.93 | 11.09 |
| opt/fixed-length/too-big-ascii | 0 | 11184.82 ± 5.2% | not timed | not timed | 6276.46 ± 23.8% | 150.82 ± 17.5% | not timed | not timed | 10696.91 ± 0.6% | | 1.05 | 1.78 | 74.16 |
| opt/fixed-length/go33484-1 | 0 | 2151528.69 ± 2.0% | not timed | not timed | 1205534.22 ± 0.4% | 90066.38 ± 1.8% | not timed | not timed | 2152448.69 ± 3.2% | | 1.00 | 1.78 | 23.89 |
| opt/fixed-length/go33484-2 | 0 | 2140305.99 ± 12.4% | not timed | not timed | 1206893.02 ± 0.2% | 30158.65 ± 1.5% | not timed | not timed | 2153224.57 ± 0.5% | | 0.99 | 1.77 | 70.97 |
| opt/fixed-length/go33484-3 | 0 | 215540.10 ± 4.8% | not timed | not timed | 120848.62 ± 0.5% | 938.54 ± 0.3% | not timed | not timed | 214439.83 ± 51.2% | | 1.01 | 1.78 | 229.66 |
| opt/literal-alt/one-pattern | 1 | 606.12 ± 1.7% | not timed | not timed | 568.64 ± 7.7% | 0.39 ± 2.6% | not timed | not timed | 597.78 ± 2.1% | | 1.01 | 1.07 | 1562.90 |
| opt/onepass/fn-predicate | 916 | 431.39 ± 0.9% | not timed | not timed | 399.55 ± 0.4% | 206.84 ± 4.5% | not timed | not timed | 431.99 ± 1.0% | | 1.00 | 1.08 | 2.09 |
| opt/onepass/first-three-words-english | 35128 | 174.89 ± 2.4% | not timed | not timed | 235.70 ± 0.6% | 81.78 ± 15.6% | not timed | not timed | 175.79 ± 2.5% | | 0.99 | 0.74 | 2.14 |
| opt/prefilter/literal-english | 1 | 69230.25 ± 0.5% | not timed | not timed | 46455.88 ± 21.3% | 26878.08 ± 0.6% | not timed | not timed | 69186.85 ± 9.0% | | 1.00 | 1.49 | 2.58 |
| opt/prefilter/literal-casei-english | 1 | 49627.80 ± 0.2% | not timed | not timed | 14315.07 ± 1.2% | 33.29 ± 1.5% | not timed | not timed | 49761.79 ± 1.1% | | 1.00 | 3.47 | 1490.80 |
| opt/prefilter/literal-russian | 1 | 69135.47 ± 1.0% | not timed | not timed | 45868.96 ± 0.3% | 1806.20 ± 1.0% | not timed | not timed | 69088.20 ± 0.3% | | 1.00 | 1.51 | 38.28 |
| opt/prefilter/literal-casei-russian | 1 | 26131.62 ± 0.3% | not timed | not timed | 10919.24 ± 1.3% | 36.11 ± 2.3% | not timed | not timed | 26042.53 ± 0.2% | | 1.00 | 2.39 | 723.74 |
| opt/prefilter/rust-functions | 948 | 14401.68 ± 2.5% | not timed | not timed | 12865.80 ± 0.5% | 1958.86 ± 27.6% | not timed | not timed | 14508.60 ± 2.6% | | 0.99 | 1.12 | 7.35 |
| opt/reverse-anchored/word-end | 1 | 34875075.48 ± 1.7% | not timed | not timed | 27210112.69 ± 0.7% | 56.54 ± 0.6% | not timed | not timed | 35316729.49 ± 0.5% | | 0.99 | 1.28 | 616863.65 |
| opt/reverse-inner/holmes | 2593 | 13115.20 ± 0.3% | not timed | not timed | 14970.04 ± 1.2% | 25.74 ± 1.1% | not timed | not timed | 13118.59 ± 0.1% | | 1.00 | 0.88 | 509.57 |
| opt/reverse-inner/email | 47 | 81868.20 ± 0.5% | not timed | not timed | 91275.90 ± 0.9% | 35.17 ± 9.5% | not timed | not timed | 81908.99 ± 1.1% | | 1.00 | 0.90 | 2327.58 |
| opt/reverse-inner/factored-prefix | 3542 | 599.44 ± 0.3% | not timed | not timed | 585.71 ± 0.2% | 14.00 ± 1.9% | not timed | not timed | 597.68 ± 0.3% | | 1.00 | 1.02 | 42.81 |
| opt/reverse-inner/no-quadratic-backward | 0 | 23239.27 ± 0.3% | not timed | not timed | 604.08 ± 0.2% | 86.22 ± 22.6% | not timed | not timed | 23260.49 ± 0.5% | | 1.00 | 38.47 | 269.55 |
| opt/reverse-inner/no-quadratic-forward | 0 | 707.75 ± 1.9% | not timed | not timed | 278.09 ± 0.7% | 26.11 ± 1.8% | not timed | not timed | 709.23 ± 18.7% | | 1.00 | 2.55 | 27.11 |
| opt/reverse-suffix/holmes | 4073 | 13597.36 ± 4.7% | not timed | not timed | 13271.86 ± 15.7% | 25.69 ± 1.7% | not timed | not timed | 13609.10 ± 5.1% | | 1.00 | 1.02 | 529.38 |
| opt/reverse-suffix/no-quadratic | 0 | 23218.63 ± 0.1% | not timed | not timed | 603.18 ± 0.4% | 86.06 ± 29.2% | not timed | not timed | 23207.60 ± 0.3% | | 1.00 | 38.49 | 269.80 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 179.86 ± 2.5% | not timed | not timed | 182.54 ± 0.2% | 17.07 ± 12.9% | not timed | not timed | 181.03 ± 1.8% | | 0.99 | 0.99 | 10.54 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 180.18 ± 1.9% | not timed | not timed | 180.45 ± 3.7% | 17.60 ± 25.6% | not timed | not timed | 181.29 ± 27.9% | | 0.99 | 1.00 | 10.24 |
| reported/i1095-word-repetition/unicode-search | 512 | 145.91 ± 28.8% | not timed | not timed | 0.49 ± 0.7% | 120.28 ± 6.9% | not timed | not timed | 148.40 ± 31.9% | | 0.98 | 300.19 | 1.21 |
| reported/i1095-word-repetition/ascii-search | 256 | 300.74 ± 0.1% | not timed | not timed | 282.03 ± 0.1% | 109.53 ± 1.1% | not timed | not timed | 301.08 ± 0.3% | | 1.00 | 1.07 | 2.75 |
| reported/i13-subset-regex/original-ascii | 4094 | 11300.20 ± 3.5% | not timed | not timed | 3848.26 ± 1.6% | 11.85 ± 2.6% | not timed | not timed | 11329.56 ± 0.4% | | 1.00 | 2.94 | 953.48 |
| reported/i13-subset-regex/original-unicode | 4094 | 11284.39 ± 4.8% | not timed | not timed | 203.90 ± 4.5% | 11.86 ± 2.5% | not timed | not timed | 11270.29 ± 1.4% | | 1.00 | 55.34 | 951.35 |
| reported/i13-subset-regex/big-ascii | 1955 | 10456.19 ± 0.4% | not timed | not timed | 54.24 ± 2.8% | 10.33 ± 1.4% | not timed | not timed | 10673.96 ± 0.3% | | 0.98 | 192.79 | 1012.00 |
| reported/i13-subset-regex/big-unicode | 1955 | 10565.04 ± 0.7% | not timed | not timed | 9.15 ± 55.2% | 10.35 ± 1.1% | not timed | not timed | 10624.91 ± 1.3% | | 0.99 | 1154.26 | 1021.18 |
| reported/i13-subset-regex/huge-ascii | 55 | 9823.15 ± 0.9% | not timed | not timed | 8.93 ± 0.5% | 9.34 ± 2.1% | not timed | not timed | 9825.13 ± 1.1% | | 1.00 | 1100.61 | 1052.02 |
| reported/i13-subset-regex/huge-unicode | 55 | 9722.76 ± 1.5% | not timed | not timed | 8.87 ± 0.6% | 9.29 ± 3.1% | not timed | not timed | 9769.67 ± 2.0% | | 1.00 | 1096.15 | 1046.42 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.32 ± 1.8% | not timed | not timed | 9.02 ± 1.1% | 9.37 ± 1.4% | not timed | not timed | 7.31 ± 0.7% | | 1.00 | 0.81 | 0.78 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.29 ± 0.4% | not timed | not timed | 8.87 ± 1.1% | 9.32 ± 1.7% | not timed | not timed | 7.29 ± 1.4% | | 1.00 | 0.82 | 0.78 |
| reported/i787-keywords/ascii | 5674 | 554.34 ± 1.2% | not timed | not timed | 170.12 ± 2.2% | 7.47 ± 0.5% | not timed | not timed | 556.61 ± 0.6% | | 1.00 | 3.26 | 74.23 |
| reported/i787-keywords/opt-ascii | 5674 | 555.64 ± 0.5% | not timed | not timed | 271.75 ± 0.9% | 12.19 ± 72.7% | not timed | not timed | 555.19 ± 2.8% | | 1.00 | 2.04 | 45.60 |
| slow/quadratic-regex-1x | 100 | 7.90 ± 2.4% | not timed | not timed | 5.97 ± 8.6% | 0.05 ± 16.8% | not timed | not timed | 7.91 ± 0.5% | | 1.00 | 1.32 | 151.84 |
| slow/quadratic-regex-2x | 199 | 3.63 ± 10.7% | not timed | not timed | 3.05 ± 0.5% | 0.01 ± 0.9% | not timed | not timed | 3.63 ± 0.6% | | 1.00 | 1.19 | 269.37 |
| slow/quadratic-haystack-1x | 100 | 28.15 ± 1.7% | not timed | not timed | 12.13 ± 1.1% | 1.01 ± 13.0% | not timed | not timed | 28.11 ± 18.0% | | 1.00 | 2.32 | 27.84 |
| slow/quadratic-haystack-2x | 200 | 25.19 ± 0.8% | not timed | not timed | 6.11 ± 4.5% | 0.57 ± 12.9% | not timed | not timed | 25.20 ± 2.6% | | 1.00 | 4.12 | 44.32 |
| unicode/codepoints/any-one | 1112064 | 323.00 ± 0.6% | not timed | not timed | 241.83 ± 4.0% | 19.90 ± 20.9% | not timed | not timed | 322.14 ± 0.8% | | 1.00 | 1.34 | 16.23 |
| unicode/codepoints/any-all | 4382592 | 286.13 ± 0.4% | not timed | not timed | 262.59 ± 2.0% | 125.36 ± 1.9% | not timed | not timed | 286.01 ± 0.3% | | 1.00 | 1.09 | 2.28 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.72 ± 3.1% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 610.00 ± 0.5% | not timed | not timed | 603.98 ± 0.4% | 153.46 ± 5.5% | not timed | not timed | 610.10 ± 0.4% | | 1.00 | 1.01 | 3.98 |
| unicode/overlapping-words/ascii | 6156 | 40.61 ± 23.4% | not timed | not timed | 43.36 ± 0.9% | 4.43 ± 5.6% | not timed | not timed | 40.15 ± 5.3% | | 1.01 | 0.94 | 9.16 |
| unicode/overlapping-words/english | 6156 | 14.85 ± 1.4% | not timed | not timed | 3.05 ± 0.3% | 2.87 ± 2.1% | not timed | not timed | 12.97 ± 0.7% | | 1.15 | 4.87 | 5.18 |
| unicode/overlapping-words/russian | 5710 | 7.12 ± 30.9% | not timed | not timed | 3.07 ± 0.8% | 7.06 ± 41.8% | not timed | not timed | 6.25 ± 9.6% | | 1.14 | 2.32 | 1.01 |
| unicode/word/boundary-any-english | 450561 | 134.27 ± 9.7% | not timed | not timed | 85.90 ± 0.9% | 11.48 ± 21.5% | not timed | not timed | 135.33 ± 1.4% | | 0.99 | 1.56 | 11.70 |
| unicode/word/boundary-long-english | 3466 | 612.54 ± 0.3% | not timed | not timed | 592.84 ± 0.4% | 35.38 ± 0.6% | not timed | not timed | 611.63 ± 0.5% | | 1.00 | 1.03 | 17.31 |
| unicode/word/around-holmes-english | 27 | 64138.54 ± 2.0% | not timed | not timed | 45109.23 ± 0.8% | 23.91 ± 0.8% | not timed | not timed | 63888.27 ± 0.4% | | 1.00 | 1.42 | 2682.21 |
| wild/bibleref/long | 874 | 565.86 ± 0.4% | not timed | not timed | 574.27 ± 0.5% | 6.93 ± 17.8% | not timed | not timed | 571.58 ± 1.9% | | 0.99 | 0.99 | 81.65 |
| wild/bibleref/short | 30 | 22.31 ± 10.0% | not timed | not timed | 27.96 ± 0.8% | 16.89 ± 16.6% | not timed | not timed | 24.84 ± 33.3% | | 0.90 | 0.80 | 1.32 |
| wild/bibleref/line | 874 | 497.59 ± 0.1% | not timed | not timed | 282.05 ± 0.2% | 9.24 ± 2.3% | not timed | not timed | 498.64 ± 0.3% | | 1.00 | 1.76 | 53.83 |
| wild/caddy/caddy | 6 | 443.58 ± 8.5% | not timed | not timed | 291.83 ± 26.4% | 74.84 ± 29.3% | not timed | not timed | 450.37 ± 10.0% | | 0.98 | 1.52 | 5.93 |
| wild/dot-star-capture/rust-src-tools | 6 | 1455.87 ± 0.3% | not timed | not timed | 403.79 ± 12.9% | 15.91 ± 0.3% | not timed | not timed | 1454.22 ± 0.6% | | 1.00 | 3.61 | 91.50 |
| wild/ruff/noqa | 84 | 502.73 ± 0.5% | not timed | not timed | 509.26 ± 0.1% | 21.37 ± 4.0% | not timed | not timed | 502.97 ± 0.3% | | 1.00 | 0.99 | 23.52 |
| wild/ruff/unnecessary-coding-comment | 16 | 1080.60 ± 1.5% | not timed | not timed | 724.04 ± 0.7% | 142.84 ± 13.7% | not timed | not timed | 1060.52 ± 3.6% | | 1.02 | 1.49 | 7.57 |
| wild/ruff/string-quote-prefix | 2972 | 1568.51 ± 2.0% | not timed | not timed | 484.10 ± 1.9% | 323.64 ± 31.0% | not timed | not timed | 1568.19 ± 1.1% | | 1.00 | 3.24 | 4.85 |
| wild/ruff/space-around-operator | 1224378 | 232.00 ± 11.0% | not timed | not timed | 222.35 ± 0.3% | 19.12 ± 3.3% | not timed | not timed | 232.43 ± 1.9% | | 1.00 | 1.04 | 12.13 |
| wild/ruff/shebang | 282 | 1114.79 ± 0.6% | not timed | not timed | 393.21 ± 0.4% | 118.32 ± 10.7% | not timed | not timed | 1115.65 ± 0.5% | | 1.00 | 2.84 | 9.42 |
| wild/rustsec-cargo-audit/original-unix | 471 | 23014.68 ± 2.0% | not timed | not timed | 23665.40 ± 0.4% | 8773.70 ± 1.5% | not timed | not timed | 22067.99 ± 2.6% | | 1.04 | 0.97 | 2.62 |
| wild/rustsec-cargo-audit/original-windows | 462 | 21310.54 ± 13.0% | not timed | not timed | 22341.30 ± 1.9% | 8261.95 ± 18.2% | not timed | not timed | 21535.04 ± 1.8% | | 0.99 | 0.95 | 2.58 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 21618.59 ± 3.8% | not timed | not timed | 23292.48 ± 22.5% | 8486.23 ± 4.3% | not timed | not timed | 21917.36 ± 2.4% | | 0.99 | 0.93 | 2.55 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 18633.32 ± 3.4% | not timed | not timed | 23235.99 ± 0.5% | 8487.46 ± 22.5% | not timed | not timed | 18404.01 ± 0.5% | | 1.01 | 0.80 | 2.20 |
| wild/url/search | 234965 | 419.34 ± 2.1% | not timed | not timed | 58.42 ± 1.7% | 2.41 ± 1.6% | not timed | not timed | 424.90 ± 1.7% | | 0.99 | 7.18 | 174.20 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 10.3% | not timed | not timed | 0.01 ± 2.3% | 0.01 ± 19.2% | not timed | not timed | 0.03 ± 62.0% | | 1.00 | 2.54 | 5.13 |
| dictionary/compile/english-15 | 1 | 0.34 ± 1.9% | not timed | not timed | 0.09 ± 24.2% | 0.11 ± 11.4% | not timed | not timed | 0.34 ± 3.1% | | 0.99 | 3.89 | 2.98 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.25 ± 2.6% | not timed | not timed | 0.02 ± 1.4% | 35.25 ± 11.8% | not timed | not timed | 0.25 ± 2.2% | | 1.00 | 10.86 | 0.0070 |
| reported/i1095-word-repetition/ascii-compile | 1 | 42.78 ± 15.9% | not timed | not timed | 16.96 ± 0.3% | 54.15 ± 21.3% | not timed | not timed | 43.85 ± 3.8% | | 0.98 | 2.52 | 0.79 |
| reported/i787-keywords/compile | 1 | 36.26 ± 4.0% | not timed | not timed | 2.38 ± 1.1% | 17.79 ± 22.6% | not timed | not timed | 38.70 ± 0.9% | | 0.94 | 15.23 | 2.04 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 377.55 ± 3.6% | not timed | not timed | 149.14 ± 1.7% | 618.00 ± 25.7% | not timed | not timed | 378.44 ± 1.3% | | 1.00 | 2.53 | 0.61 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 50.75 ± 4.2% | not timed | not timed | 5.57 ± 0.6% | 47.36 ± 16.4% | not timed | not timed | 52.55 ± 3.6% | | 0.97 | 9.11 | 1.07 |
| unicode/compile/one-letter | 53 | 6.86 ± 12.9% | not timed | not timed | 5.75 ± 12.3% | 61.07 ± 5.0% | not timed | not timed | 6.92 ± 14.3% | | 0.99 | 1.19 | 0.11 |
| unicode/compile/fifty-letters | 1 | 1.12 ± 13.7% | not timed | not timed | 0.12 ± 21.5% | 61.24 ± 30.7% | not timed | not timed | 1.16 ± 2.7% | | 0.97 | 9.30 | 0.0184 |
| unicode/compile/fifty-letters-ascii | 1 | 190.14 ± 32.3% | not timed | not timed | 67.98 ± 1.2% | 213.25 ± 22.7% | not timed | not timed | 202.78 ± 12.8% | | 0.94 | 2.80 | 0.89 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 424.92 ± 5.6% | not timed | not timed | 50.31 ± 0.8% | 732.44 ± 13.4% | not timed | not timed | 441.65 ± 11.6% | | 0.96 | 8.45 | 0.58 |
| unicode/compile/match-every-line-ascii | 4 | 677.48 ± 6.6% | not timed | not timed | 167.05 ± 0.9% | 713.47 ± 13.6% | not timed | not timed | 713.10 ± 21.0% | | 0.95 | 4.06 | 0.95 |
| unicode/compile/negated-class-matches-codepoint | 1 | 356.37 ± 32.5% | not timed | not timed | 55.06 ± 1.2% | 1338.14 ± 10.6% | not timed | not timed | 360.78 ± 2.1% | | 0.99 | 6.47 | 0.27 |
| wild/bibleref/compile | 3 | 5.99 ± 8.4% | not timed | not timed | 2.43 ± 1.2% | 32.69 ± 5.3% | not timed | not timed | 6.24 ± 4.0% | | 0.96 | 2.47 | 0.18 |
| wild/url/compile | 1 | 0.65 ± 17.8% | not timed | not timed | 0.19 ± 5.0% | 0.45 ± 20.5% | not timed | not timed | 0.65 ± 20.3% | | 1.00 | 3.45 | 1.43 |

