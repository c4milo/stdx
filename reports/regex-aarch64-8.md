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
| literal: a word | 217 | 18905.60 ± 1.1% | 10436.13 ± 0.8% | 34.05 ± 0.5% | 17841.15 ± 5.5% | 9013.17 ± 6.6% | 17.62 ± 0.2% | 85.92 ± 0.1% | 18844.20 ± 1.9% | 1.81 | 1.00 | 1.06 | 2.10 |
| literal: a word that is not there | 0 | 21398.50 ± 2.7% | 9663.72 ± 0.5% | 34.08 ± 0.2% | 19278.81 ± 2.1% | 28038.72 ± 3.5% | 17.35 ± 0.5% | 82.07 ± 0.5% | 21049.76 ± 3.4% | 2.21 | 1.02 | 1.11 | 0.76 |
| literal: one of four words | 661 | 6429.39 ± 0.2% | 1770.90 ± 0.4% | 16.83 ± 0.2% | 3940.58 ± 0.1% | 21.91 ± 0.0% | 5.50 ± 0.1% | 6.69 ± 0.4% | 6433.43 ± 0.5% | 3.63 | 1.00 | 1.63 | 293.51 |
| literal: a word in any case | 217 | 14132.30 ± 1.5% | 1902.80 ± 0.5% | 24.29 ± 0.3% | 3968.15 ± 0.1% | 38.06 ± 0.1% | refused | differs | 14142.57 ± 0.6% | 7.43 | 1.00 | 3.56 | 371.31 |
| literal: an href attribute | 33 | 15855.09 ± 2.5% | 611.40 ± 0.2% | 31.12 ± 0.3% | 17170.60 ± 1.9% | 2254.48 ± 0.6% | 13.40 ± 0.1% | 75.41 ± 0.4% | 15707.05 ± 1.3% | 25.93 | 1.01 | 0.92 | 7.03 |
| literal: a word, second text | 123 | 19820.48 ± 1.8% | 4520.37 ± 0.3% | 33.41 ± 0.2% | 18288.77 ± 1.0% | 7557.44 ± 10.8% | 20.35 ± 0.4% | 69.50 ± 0.5% | 19685.31 ± 0.8% | 4.38 | 1.01 | 1.08 | 2.62 |
| class: two capitalized words | 1331 | 1150.98 ± 0.5% | 593.86 ± 0.4% | 31.29 ± 0.2% | 585.31 ± 0.1% | 40.67 ± 7.5% | 14.92 ± 0.2% | 67.97 ± 0.3% | 1148.83 ± 0.3% | 1.94 | 1.00 | 1.97 | 28.30 |
| class: a word that ends in ing | 3399 | 576.07 ± 0.2% | 575.65 ± 0.5% | 20.90 ± 0.1% | 547.89 ± 0.1% | 29.64 ± 3.3% | 8.28 ± 0.2% | 17.15 ± 0.4% | 576.85 ± 0.4% | 1.00 | 1.00 | 1.05 | 19.44 |
| class: a word in capitals | 2332 | 1529.22 ± 0.4% | 607.35 ± 0.3% | 33.39 ± 0.2% | 572.41 ± 0.3% | 43.51 ± 5.8% | 17.34 ± 0.3% | 83.12 ± 0.4% | 1527.36 ± 0.4% | 2.52 | 1.00 | 2.67 | 35.15 |
| class: a number | 8288 | 2576.68 ± 1.2% | 846.18 ± 0.2% | 32.96 ± 0.3% | 1725.81 ± 0.1% | 42.35 ± 8.8% | 0.56 ± 0.2% | 56.89 ± 0.2% | 2593.29 ± 0.2% | 3.05 | 0.99 | 1.49 | 60.85 |
| class: two capitalized words, second text | 5359 | 522.46 ± 0.2% | 528.70 ± 0.3% | 27.88 ± 0.1% | 484.63 ± 0.1% | 33.76 ± 7.7% | 17.31 ± 0.3% | 62.66 ± 0.3% | 521.65 ± 0.1% | 0.99 | 1.00 | 1.08 | 15.47 |
| other: a word between two words | 6104 | 786.23 ± 0.1% | 600.66 ± 0.3% | 28.17 ± 0.1% | 737.09 ± 0.2% | 110.14 ± 11.6% | 11.33 ± 0.3% | 68.89 ± 0.1% | 785.67 ± 0.2% | 1.31 | 1.00 | 1.07 | 7.14 |
| other: a number before a unit, second text | 1481 | 6118.93 ± 0.7% | 1131.96 ± 0.2% | 31.66 ± 0.3% | 5669.23 ± 0.2% | 40.82 ± 8.2% | 18.39 ± 0.1% | 66.30 ± 0.3% | 6125.04 ± 0.4% | 5.41 | 1.00 | 1.08 | 149.91 |
| other: a heading's start tag | 110 | 14008.40 ± 1.4% | 743.91 ± 0.1% | 32.79 ± 0.3% | 1715.01 ± 0.8% | 1582.17 ± 5.6% | 16.42 ± 0.3% | 88.43 ± 0.2% | 14063.48 ± 1.4% | 18.83 | 1.00 | 8.17 | 8.85 |
| other: a whole word | 217 | 15728.25 ± 0.9% | 600.28 ± 0.3% | 34.50 ± 0.6% | 14429.10 ± 0.7% | 49.33 ± 0.2% | 13.35 ± 0.3% | 55.85 ± 0.1% | 15720.06 ± 2.0% | 26.20 | 1.00 | 1.09 | 318.84 |
| other: a line's first word, second text | 3716 | 2552.69 ± 0.3% | 591.90 ± 0.2% | 36.53 ± 0.8% | 1714.35 ± 0.4% | 61.93 ± 7.0% | refused | refused | 2610.09 ± 0.9% | 4.31 | 0.98 | 1.49 | 41.22 |
| other: fourteen octets before an x | 87 | 21174.38 ± 2.1% | 238.32 ± 0.3% | 7.86 ± 0.1% | 3983.65 ± 1.6% | 10.65 ± 0.2% | differs | 17.70 ± 0.1% | 21032.60 ± 9.1% | 88.85 | 1.01 | 5.32 | 1988.86 |
| other: a Greek word | 21815 | 528.56 ± 0.4% | 423.80 ± 0.3% | 42.14 ± 0.2% | 289.94 ± 0.2% | 47.28 ± 8.2% | differs | refused | 528.85 ± 0.2% | 1.25 | 1.00 | 1.82 | 11.18 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.63 ± 0.2% | 29.66 ± 0.3% | 1.03 ± 0.3% | 19.80 ± 0.4% | 2.78 ± 0.5% | differs | 4.01 ± 0.1% | 29.61 ± 0.2% | 1.00 | 1.00 | 1.50 | 10.66 |
| a UUID | 32895 | 24.84 ± 0.2% | 24.67 ± 0.2% | 0.85 ± 0.3% | 15.14 ± 0.4% | 3.12 ± 0.4% | 0.75 ± 0.5% | 3.60 ± 0.5% | 24.68 ± 0.1% | 1.01 | 1.01 | 1.64 | 7.97 |
| an IPv4 address | 33176 | 39.18 ± 0.4% | 39.09 ± 0.1% | 2.36 ± 0.2% | 29.43 ± 0.2% | 6.63 ± 0.1% | differs | 4.16 ± 0.3% | 39.13 ± 0.1% | 1.00 | 1.00 | 1.33 | 5.91 |
| a date and time | 32954 | 34.14 ± 0.2% | 34.37 ± 0.1% | 1.67 ± 0.0% | 21.47 ± 0.2% | 7.05 ± 0.2% | 1.31 ± 0.3% | 7.14 ± 0.1% | 34.19 ± 0.2% | 0.99 | 1.00 | 1.59 | 4.84 |
| a field path | 32606 | 33.06 ± 0.2% | 33.04 ± 0.3% | 1.16 ± 0.1% | 23.27 ± 0.3% | 3.49 ± 1.1% | differs | 2.91 ± 0.2% | 33.03 ± 0.3% | 1.00 | 1.00 | 1.42 | 9.47 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.22 ± 1.1% | 11.29 ± 1.0% | 11.34 ± 0.7% | 12.06 ± 0.2% | 4.98 ± 3.9% | 0.98 ± 0.9% | none | 11.29 ± 0.7% | 0.99 | 0.99 | 0.93 | 2.25 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 274.77 ± 0.2% | 274.80 ± 0.3% | 329.59 ± 0.1% | 86.12 ± 0.3% | 219.06 ± 5.5% | 507.21 ± 0.8% | 3767.84 ± 0.4% | 275.45 ± 0.2% | 1.00 | 1.00 | 3.19 | 1.25 |
| a UUID | 62 | 191.64 ± 0.2% | 191.64 ± 0.5% | 217.36 ± 0.3% | 46.02 ± 1.1% | 98.37 ± 0.5% | 203.95 ± 3.0% | 4526.05 ± 0.4% | 191.58 ± 0.1% | 1.00 | 1.00 | 4.16 | 1.95 |
| an IPv4 address | 29 | 433.44 ± 0.3% | 433.70 ± 0.3% | 584.44 ± 0.4% | 77.47 ± 0.8% | 129.91 ± 2.4% | 312.10 ± 0.6% | 7684.69 ± 0.3% | 434.31 ± 0.8% | 1.00 | 1.00 | 5.59 | 3.34 |
| a date and time | 56 | 290.91 ± 0.5% | 291.35 ± 0.5% | 353.43 ± 0.6% | 72.26 ± 0.2% | 134.93 ± 1.2% | 350.39 ± 1.9% | 4974.61 ± 0.3% | 291.58 ± 0.3% | 1.00 | 1.00 | 4.03 | 2.16 |
| a field path | 39 | 298.79 ± 0.7% | 298.23 ± 0.7% | 364.28 ± 0.3% | 78.83 ± 0.8% | 202.15 ± 1.0% | 535.36 ± 3.2% | 4841.67 ± 3.6% | 298.84 ± 0.5% | 1.00 | 1.00 | 3.79 | 1.48 |
| literal: a word | 7 | 601.22 ± 0.5% | 646.58 ± 0.4% | 1054.08 ± 0.6% | 506.68 ± 0.4% | 623.20 ± 1.8% | 991.02 ± 0.5% | 31022.92 ± 0.2% | 601.80 ± 0.4% | 0.93 | 1.00 | 1.19 | 0.96 |
| literal: a word that is not there | 8 | 570.21 ± 0.3% | 616.66 ± 0.3% | 981.98 ± 0.6% | 464.95 ± 0.7% | 600.49 ± 1.5% | 935.74 ± 0.6% | 29318.52 ± 0.1% | 570.57 ± 0.3% | 0.92 | 1.00 | 1.23 | 0.95 |
| literal: one of four words | 26 | 243.15 ± 0.2% | 364.36 ± 0.4% | 468.69 ± 0.5% | 49.82 ± 0.7% | 240.67 ± 1.6% | 378.36 ± 0.5% | 15716.46 ± 0.1% | 243.26 ± 0.2% | 0.67 | 1.00 | 4.88 | 1.01 |
| literal: a word in any case | 11 | 453.67 ± 0.2% | 485.72 ± 0.4% | 682.12 ± 0.1% | 15.62 ± 0.3% | 639.11 ± 11.3% | refused | 23683.57 ± 0.6% | 453.13 ± 0.4% | 0.93 | 1.00 | 29.04 | 0.71 |
| literal: an href attribute | 12 | 315.39 ± 0.5% | 326.07 ± 0.6% | 404.20 ± 0.7% | 43.78 ± 0.9% | 495.50 ± 0.9% | 779.82 ± 0.5% | 22090.12 ± 0.2% | 315.30 ± 0.5% | 0.97 | 1.00 | 7.20 | 0.64 |
| literal: a word, second text | 10 | 518.37 ± 0.4% | 567.46 ± 0.4% | 863.49 ± 0.4% | 394.58 ± 0.9% | 533.81 ± 1.9% | 800.16 ± 0.7% | 27471.83 ± 0.1% | 519.55 ± 0.4% | 0.91 | 1.00 | 1.31 | 0.97 |
| class: two capitalized words | 23 | 456.57 ± 0.3% | 480.53 ± 0.4% | 673.20 ± 0.6% | 100.26 ± 0.4% | 500.37 ± 3.3% | 772.89 ± 1.7% | 6377.31 ± 0.2% | 456.86 ± 0.6% | 0.95 | 1.00 | 4.55 | 0.91 |
| class: a word that ends in ing | 9 | 577.51 ± 0.4% | 638.72 ± 0.3% | 1030.32 ± 0.3% | 133.59 ± 1.8% | 755.32 ± 1.5% | 1167.23 ± 0.3% | 15965.08 ± 0.1% | 576.64 ± 0.3% | 0.90 | 1.00 | 4.32 | 0.76 |
| class: a word in capitals | 16 | 553.68 ± 0.3% | 585.92 ± 0.2% | 898.76 ± 0.2% | 136.41 ± 0.5% | 750.27 ± 0.6% | 1084.60 ± 0.8% | 8388.44 ± 0.2% | 552.57 ± 0.2% | 0.94 | 1.00 | 4.06 | 0.74 |
| class: a number | 6 | 706.24 ± 0.3% | 761.86 ± 0.2% | 1368.51 ± 0.1% | 42.19 ± 0.5% | 1389.30 ± 2.0% | 1991.97 ± 1.2% | 22888.75 ± 0.2% | 705.96 ± 0.3% | 0.93 | 1.00 | 16.74 | 0.51 |
| class: two capitalized words, second text | 23 | 457.62 ± 1.0% | 481.69 ± 0.2% | 674.29 ± 0.6% | 103.24 ± 0.6% | 501.47 ± 2.7% | 790.76 ± 1.2% | 6375.13 ± 0.1% | 457.37 ± 0.5% | 0.95 | 1.00 | 4.43 | 0.91 |
| other: a word between two words | 13 | 512.70 ± 0.2% | 532.49 ± 0.7% | 780.59 ± 0.4% | 131.59 ± 0.8% | 500.69 ± 1.6% | 845.19 ± 0.4% | 14808.63 ± 0.0% | 512.45 ± 0.2% | 0.96 | 1.00 | 3.90 | 1.02 |
| other: a number before a unit, second text | 15 | 467.04 ± 0.4% | 512.22 ± 0.4% | 736.49 ± 0.4% | 39.57 ± 0.4% | 633.44 ± 0.6% | 941.13 ± 0.7% | 15458.36 ± 0.2% | 465.38 ± 0.4% | 0.91 | 1.00 | 11.80 | 0.74 |
| other: a heading's start tag | 13 | 336.66 ± 0.2% | 342.28 ± 0.5% | 430.62 ± 0.3% | 11.99 ± 25.1% | 626.62 ± 0.9% | 894.00 ± 1.7% | 18479.74 ± 0.1% | 336.64 ± 0.3% | 0.98 | 1.00 | 28.09 | 0.54 |
| other: a whole word | 11 | 538.80 ± 0.3% | 575.82 ± 0.2% | 877.06 ± 0.3% | 118.79 ± 0.7% | 563.51 ± 2.7% | 845.34 ± 2.6% | 26607.86 ± 1.7% | 538.56 ± 0.3% | 0.94 | 1.00 | 4.54 | 0.96 |
| other: a line's first word, second text | 17 | 537.91 ± 0.7% | 574.11 ± 0.4% | 876.27 ± 0.6% | 129.04 ± 0.5% | 710.75 ± 0.9% | refused | refused | 538.53 ± 0.5% | 0.94 | 1.00 | 4.17 | 0.76 |
| other: fourteen octets before an x | 16 | 105.82 ± 0.5% | 152.05 ± 0.7% | 168.55 ± 0.3% | 6.92 ± 12.6% | 453.54 ± 0.4% | 445.52 ± 1.0% | 12976.51 ± 0.6% | 105.79 ± 0.5% | 0.70 | 1.00 | 15.30 | 0.23 |
| other: a Greek word | 8 | 531.30 ± 0.2% | 671.26 ± 0.7% | 1118.16 ± 0.6% | 11.93 ± 46.1% | 1382.96 ± 1.6% | 1918.32 ± 0.5% | refused | 531.09 ± 0.4% | 0.79 | 1.00 | 44.54 | 0.38 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 16916.78 ± 1.5% | not timed | not timed | 15754.67 ± 2.4% | 2099.68 ± 14.9% | not timed | not timed | 16833.92 ± 0.7% | | 1.00 | 1.07 | 8.06 |
| 01-literal/sherlock-casei-en | 522 | 11742.21 ± 0.7% | not timed | not timed | 3594.41 ± 0.3% | 32.45 ± 0.1% | not timed | not timed | 11782.77 ± 0.6% | | 1.00 | 3.27 | 361.86 |
| 01-literal/sherlock-ru | 724 | 17987.98 ± 0.5% | not timed | not timed | 17233.70 ± 0.7% | 1429.98 ± 12.9% | not timed | not timed | 17990.51 ± 0.6% | | 1.00 | 1.04 | 12.58 |
| 01-literal/sherlock-casei-ru | 746 | 6171.23 ± 0.4% | not timed | not timed | 3332.08 ± 0.1% | 31.80 ± 0.2% | not timed | not timed | 6166.47 ± 0.4% | | 1.00 | 1.85 | 194.05 |
| 01-literal/sherlock-zh | 30 | 17568.28 ± 1.4% | not timed | not timed | 17838.90 ± 1.2% | 2663.81 ± 13.3% | not timed | not timed | 17622.56 ± 1.3% | | 1.00 | 0.98 | 6.60 |
| 02-literal-alternate/sherlock-en | 714 | 6122.32 ± 0.3% | not timed | not timed | 3936.94 ± 0.3% | 16.63 ± 0.2% | not timed | not timed | 6129.93 ± 0.6% | | 1.00 | 1.56 | 368.18 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1973.18 ± 1.5% | not timed | not timed | 697.54 ± 0.4% | 11.03 ± 0.2% | not timed | not timed | 1984.73 ± 0.9% | | 0.99 | 2.83 | 178.84 |
| 02-literal-alternate/sherlock-ru | 899 | 5566.90 ± 0.4% | not timed | not timed | 3249.14 ± 0.1% | 22.62 ± 22.1% | not timed | not timed | 5571.04 ± 0.0% | | 1.00 | 1.71 | 246.07 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2053.99 ± 0.5% | not timed | not timed | 1231.47 ± 0.2% | 9.15 ± 0.2% | not timed | not timed | 2056.14 ± 0.5% | | 1.00 | 1.67 | 224.49 |
| 02-literal-alternate/sherlock-zh | 207 | 7297.92 ± 1.2% | not timed | not timed | 4163.37 ± 0.1% | 31.50 ± 0.1% | not timed | not timed | 7322.96 ± 1.2% | | 1.00 | 1.75 | 231.66 |
| 03-date/ascii | 111817 | 132.75 ± 0.6% | not timed | not timed | 96.28 ± 0.1% | 0.20 ± 1.6% | not timed | not timed | 133.27 ± 0.6% | | 1.00 | 1.38 | 655.07 |
| 04-ruff-noqa/real | 84 | 444.49 ± 0.2% | not timed | not timed | 479.27 ± 0.1% | 19.66 ± 1.4% | not timed | not timed | 445.54 ± 0.2% | | 1.00 | 0.93 | 22.61 |
| 04-ruff-noqa/tweaked | 44 | 841.85 ± 0.3% | not timed | not timed | 468.80 ± 0.1% | 367.24 ± 0.7% | not timed | not timed | 840.53 ± 0.1% | | 1.00 | 1.80 | 2.29 |
| 05-lexer-veryl/single | 124800 | 5.88 ± 3.1% | not timed | not timed | 5.39 ± 0.2% | 0.21 ± 3.2% | not timed | not timed | 5.90 ± 0.6% | | 1.00 | 1.09 | 28.43 |
| 06-cloud-flare-redos/original | 107 | 441.85 ± 5.3% | not timed | not timed | 215.24 ± 0.1% | 24.81 ± 2.3% | not timed | not timed | 446.08 ± 0.2% | | 0.99 | 2.05 | 17.81 |
| 06-cloud-flare-redos/simplified-short | 102 | 444.66 ± 0.4% | not timed | not timed | 229.60 ± 0.2% | 26.79 ± 3.0% | not timed | not timed | 445.59 ± 0.3% | | 1.00 | 1.94 | 16.60 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.84 ± 8.5% | not timed | not timed | 256.25 ± 1.4% | 28.92 ± 0.2% | not timed | not timed | 627.61 ± 1.4% | | 1.00 | 2.45 | 21.71 |
| 07-unicode-character-data/parse-line | 558784 | 236.12 ± 0.9% | not timed | not timed | 182.31 ± 0.0% | 43.20 ± 0.3% | not timed | not timed | 243.42 ± 0.7% | | 0.97 | 1.30 | 5.47 |
| 08-words/all-english | 56691 | 124.78 ± 0.6% | not timed | not timed | 82.45 ± 0.1% | 12.94 ± 15.0% | not timed | not timed | 124.65 ± 0.6% | | 1.00 | 1.51 | 9.64 |
| 08-words/long-english | 839 | 615.97 ± 0.5% | not timed | not timed | 597.81 ± 0.0% | 32.50 ± 0.2% | not timed | not timed | 616.12 ± 2.0% | | 1.00 | 1.03 | 18.95 |
| 09-aws-keys/full | 0 | 999.89 ± 0.1% | not timed | not timed | 494.32 ± 0.1% | 64.36 ± 3.5% | not timed | not timed | 1001.35 ± 0.1% | | 1.00 | 2.02 | 15.54 |
| 09-aws-keys/quick | 0 | 963.65 ± 0.1% | not timed | not timed | 998.24 ± 0.2% | 422.70 ± 1.3% | not timed | not timed | 964.45 ± 0.2% | | 1.00 | 0.97 | 2.28 |
| 10-bounded-repeat/letters-en | 1833 | 583.58 ± 2.1% | not timed | not timed | 518.02 ± 0.5% | 19.54 ± 0.3% | not timed | not timed | 579.27 ± 3.3% | | 1.01 | 1.13 | 29.87 |
| 10-bounded-repeat/letters-ru | 3475 | 508.42 ± 1.5% | not timed | not timed | 478.96 ± 0.1% | 21.88 ± 9.4% | not timed | not timed | 510.25 ± 1.3% | | 1.00 | 1.06 | 23.24 |
| 10-bounded-repeat/context | 53 | 107.19 ± 2.0% | not timed | not timed | 65.79 ± 0.5% | 19.81 ± 0.3% | not timed | not timed | 107.08 ± 1.3% | | 1.00 | 1.63 | 5.41 |
| 10-bounded-repeat/capitals | 11 | 636.85 ± 8.3% | not timed | not timed | 616.88 ± 0.0% | 35.55 ± 0.1% | not timed | not timed | 639.19 ± 8.3% | | 1.00 | 1.03 | 17.91 |
| 11-unstructured-to-json/extract | 600 | 90.66 ± 1.0% | not timed | not timed | 78.40 ± 0.2% | 48.92 ± 0.2% | not timed | not timed | 90.67 ± 0.2% | | 1.00 | 1.16 | 1.85 |
| 12-dictionary/single | 1 | 560.29 ± 1.2% | not timed | not timed | 559.99 ± 0.1% | 0.40 ± 0.2% | not timed | not timed | 561.42 ± 1.6% | | 1.00 | 1.00 | 1385.89 |
| 14-quadratic/1x | 100 | 22.54 ± 0.7% | not timed | not timed | 10.12 ± 0.8% | 0.96 ± 2.5% | not timed | not timed | 22.53 ± 2.2% | | 1.00 | 2.23 | 23.37 |
| 14-quadratic/2x | 200 | 20.13 ± 1.1% | not timed | not timed | 5.55 ± 0.1% | 0.53 ± 0.5% | not timed | not timed | 20.11 ± 0.6% | | 1.00 | 3.62 | 37.97 |
| 14-quadratic/10x | 1000 | 12.41 ± 0.7% | not timed | not timed | 1.21 ± 0.2% | 0.12 ± 2.0% | not timed | not timed | 12.41 ± 1.1% | | 1.00 | 10.24 | 107.24 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.12 ± 1.4% | not timed | not timed | 0.34 ± 0.7% | 0.55 ± 3.5% | not timed | not timed | 1.11 ± 2.4% | | 1.01 | 3.29 | 2.05 |
| 04-ruff-noqa/compile-real | 1 | 119.54 ± 1.8% | not timed | not timed | 13.79 ± 0.4% | 138.75 ± 4.9% | not timed | not timed | 121.18 ± 0.5% | | 0.99 | 8.67 | 0.86 |
| 05-lexer-veryl/compile-single | 1 | 14.84 ± 1.8% | not timed | not timed | 2.55 ± 0.7% | 6.38 ± 1.6% | not timed | not timed | 14.97 ± 1.2% | | 0.99 | 5.82 | 2.33 |
| 07-unicode-character-data/compile | 1 | 125.58 ± 0.5% | not timed | not timed | 25.85 ± 0.3% | 36.01 ± 4.3% | not timed | not timed | 125.26 ± 1.6% | | 1.00 | 4.86 | 3.49 |
| 09-aws-keys/compile-full | 1 | 56.65 ± 0.3% | not timed | not timed | 8.26 ± 0.2% | 23.30 ± 1.4% | not timed | not timed | 56.61 ± 0.4% | | 1.00 | 6.86 | 2.43 |
| 09-aws-keys/compile-quick | 1 | 201.02 ± 0.7% | not timed | not timed | 47.25 ± 0.2% | 133.27 ± 2.0% | not timed | not timed | 200.50 ± 1.3% | | 1.00 | 4.25 | 1.51 |
| 10-bounded-repeat/compile-context | 1 | 68.01 ± 1.8% | not timed | not timed | 11.08 ± 0.4% | 15.80 ± 2.7% | not timed | not timed | 68.67 ± 1.5% | | 0.99 | 6.14 | 4.30 |
| 10-bounded-repeat/compile-capitals | 1 | 82.51 ± 1.1% | not timed | not timed | 8.05 ± 0.2% | 23.42 ± 2.0% | not timed | not timed | 81.54 ± 0.6% | | 1.01 | 10.25 | 3.52 |
| 11-unstructured-to-json/compile | 1 | 195.09 ± 1.2% | not timed | not timed | 41.24 ± 0.4% | 68.03 ± 3.2% | not timed | not timed | 194.95 ± 1.5% | | 1.00 | 4.73 | 2.87 |
| 12-dictionary/compile-single | 1 | 0.34 ± 1.5% | not timed | not timed | 0.07 ± 2.0% | 0.10 ± 7.8% | not timed | not timed | 0.34 ± 0.7% | | 1.00 | 5.01 | 3.54 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.71 ± 5.2% | not timed | not timed | 6.71 ± 0.2% | 0.58 ± 19.2% | not timed | not timed | 7.84 ± 2.7% | | 0.98 | 1.15 | 13.23 |
| dictionary/search/english-10 | 690 | 357.94 ± 5.8% | not timed | not timed | 165.26 ± 0.9% | 0.00 ± 0.4% | not timed | not timed | 423.94 ± 9.7% | | 0.84 | 2.17 | 146873.52 |
| dictionary/search/english-15 | 15 | 558.95 ± 1.3% | not timed | not timed | 559.87 ± 0.1% | 0.37 ± 0.2% | not timed | not timed | 558.51 ± 1.6% | | 1.00 | 1.00 | 1511.37 |
| folly/awyer-inn-busted | 1 | 21106.32 ± 0.1% | not timed | not timed | 143.48 ± 0.1% | 43.90 ± 0.3% | not timed | not timed | 21174.84 ± 0.2% | | 1.00 | 147.10 | 480.84 |
| folly/literal-never-match-rare | 0 | 21090.75 ± 5.8% | not timed | not timed | 19890.80 ± 4.1% | 40550.37 ± 28.5% | not timed | not timed | 21097.41 ± 0.4% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12714.76 ± 3.4% | not timed | not timed | 19838.09 ± 0.3% | 2184.43 ± 0.4% | not timed | not timed | 12734.49 ± 2.9% | | 1.00 | 0.64 | 5.82 |
| folly/literal-never-match-tricksy | 1 | 8979.17 ± 0.2% | not timed | not timed | 4412.78 ± 0.2% | 3055.39 ± 1.0% | not timed | not timed | 8997.57 ± 0.1% | | 1.00 | 2.03 | 2.94 |
| grep/every-line | 239963 | 1307.66 ± 0.5% | not timed | not timed | 963.93 ± 0.3% | 371.42 ± 25.7% | not timed | not timed | 1312.27 ± 1.0% | | 1.00 | 1.36 | 3.52 |
| grep/long-words-ascii | 5073 | 527.80 ± 0.1% | not timed | not timed | 470.86 ± 0.1% | 46.45 ± 6.2% | not timed | not timed | 526.38 ± 0.8% | | 1.00 | 1.12 | 11.36 |
| imported/leipzig/twain | 811 | 19012.81 ± 2.0% | not timed | not timed | 19628.30 ± 0.2% | 11962.87 ± 8.4% | not timed | not timed | 19037.17 ± 1.2% | | 1.00 | 0.97 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9648.20 ± 2.3% | not timed | not timed | 4254.24 ± 0.1% | 38.73 ± 1.0% | not timed | not timed | 9787.64 ± 1.8% | | 0.99 | 2.27 | 249.09 |
| imported/leipzig/shing | 1540 | 14305.32 ± 3.4% | not timed | not timed | 13408.43 ± 0.6% | 34.06 ± 0.1% | not timed | not timed | 14688.10 ± 4.5% | | 0.97 | 1.07 | 419.99 |
| imported/leipzig/huck-saw | 262 | 8355.64 ± 2.6% | not timed | not timed | 5604.51 ± 0.0% | 31.63 ± 0.1% | not timed | not timed | 8470.00 ± 2.6% | | 0.99 | 1.49 | 264.17 |
| imported/leipzig/word-ending-nn | 262 | 605.02 ± 0.5% | not timed | not timed | 615.48 ± 0.2% | 24.65 ± 0.7% | not timed | not timed | 605.68 ± 0.4% | | 1.00 | 0.98 | 24.55 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10219.30 ± 0.3% | not timed | not timed | 4489.12 ± 0.6% | 11.52 ± 0.1% | not timed | not timed | 10238.00 ± 1.0% | | 1.00 | 2.28 | 886.87 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7850.35 ± 2.1% | not timed | not timed | 5489.76 ± 0.1% | 16.92 ± 0.0% | not timed | not timed | 7948.00 ± 2.0% | | 0.99 | 1.43 | 464.06 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4196.33 ± 0.8% | not timed | not timed | 410.26 ± 0.3% | 11.07 ± 0.0% | not timed | not timed | 4217.98 ± 1.1% | | 0.99 | 10.23 | 378.98 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7362.79 ± 2.4% | not timed | not timed | 614.64 ± 0.1% | 11.12 ± 0.1% | not timed | not timed | 7520.10 ± 3.4% | | 0.98 | 11.98 | 661.90 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7215.08 ± 3.2% | not timed | not timed | 615.36 ± 0.1% | 9.74 ± 0.0% | not timed | not timed | 7369.72 ± 2.2% | | 0.98 | 11.72 | 740.75 |
| imported/leipzig/tom-river | 2 | 6513.31 ± 1.9% | not timed | not timed | 5152.28 ± 0.1% | 30.97 ± 0.1% | not timed | not timed | 6615.93 ± 1.8% | | 0.98 | 1.26 | 210.28 |
| imported/leipzig/ing | 78424 | 604.44 ± 1.0% | not timed | not timed | 570.59 ± 0.0% | 28.98 ± 2.7% | not timed | not timed | 603.39 ± 1.1% | | 1.00 | 1.06 | 20.86 |
| imported/leipzig/ing-whitespace | 55248 | 1929.65 ± 1.2% | not timed | not timed | 2078.91 ± 0.3% | 20.58 ± 1.6% | not timed | not timed | 1939.24 ± 0.4% | | 1.00 | 0.93 | 93.75 |
| imported/leipzig/awyer-inn | 209 | 6357.12 ± 1.6% | not timed | not timed | 4284.61 ± 0.0% | 22.62 ± 0.1% | not timed | not timed | 6427.93 ± 1.2% | | 0.99 | 1.48 | 281.07 |
| imported/leipzig/quotes-bounded | 8886 | 2402.96 ± 0.9% | not timed | not timed | 3013.10 ± 0.3% | 38.23 ± 0.2% | not timed | not timed | 2411.37 ± 1.1% | | 1.00 | 0.80 | 62.86 |
| imported/leipzig/non-ascii-alternate | 2 | 12947.41 ± 1.7% | not timed | not timed | 5668.08 ± 0.1% | 50.72 ± 0.2% | not timed | not timed | 13104.33 ± 2.0% | | 0.99 | 2.28 | 255.29 |
| imported/leipzig/math-symbols | 69 | 1982.32 ± 0.7% | not timed | not timed | 614.83 ± 0.0% | 36.42 ± 0.3% | not timed | not timed | 1972.46 ± 0.7% | | 1.00 | 3.22 | 54.42 |
| imported/leipzig/bounded-strings-ending-z | 0 | 573.52 ± 0.2% | not timed | not timed | 617.91 ± 0.2% | 22.45 ± 0.1% | not timed | not timed | 575.84 ± 0.5% | | 1.00 | 0.93 | 25.54 |
| imported/lh3lh3-reb/uri | 17549 | 914.81 ± 0.2% | not timed | not timed | 1073.10 ± 0.2% | 28.33 ± 2.0% | not timed | not timed | 916.77 ± 0.2% | | 1.00 | 0.85 | 32.29 |
| imported/lh3lh3-reb/email | 15057 | 1325.10 ± 0.2% | not timed | not timed | 1172.04 ± 0.2% | 29.67 ± 4.5% | not timed | not timed | 1329.09 ± 0.1% | | 1.00 | 1.13 | 44.66 |
| imported/lh3lh3-reb/date | 668 | 1104.91 ± 0.2% | not timed | not timed | 1047.49 ± 0.4% | 48.80 ± 3.6% | not timed | not timed | 1107.14 ± 0.3% | | 1.00 | 1.05 | 22.64 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 658.31 ± 0.1% | not timed | not timed | 424.59 ± 0.1% | 15.59 ± 1.2% | not timed | not timed | 657.72 ± 0.1% | | 1.00 | 1.55 | 42.22 |
| imported/mariomka/email | 92 | 23476.16 ± 0.8% | not timed | not timed | 29224.39 ± 1.1% | 32.79 ± 0.2% | not timed | not timed | 23482.29 ± 1.4% | | 1.00 | 0.80 | 716.05 |
| imported/mariomka/uri | 5301 | 5537.31 ± 1.6% | not timed | not timed | 6092.26 ± 0.2% | 32.74 ± 0.3% | not timed | not timed | 5566.81 ± 0.9% | | 0.99 | 0.91 | 169.14 |
| imported/mariomka/ip | 5 | 2570.74 ± 2.8% | not timed | not timed | 2955.31 ± 0.1% | 21.00 ± 0.2% | not timed | not timed | 2564.06 ± 3.3% | | 1.00 | 0.87 | 122.40 |
| imported/rsc/no-exponential | 0 | 606.29 ± 0.2% | not timed | not timed | 322.22 ± 0.1% | 23.72 ± 0.1% | not timed | not timed | 610.00 ± 0.1% | | 0.99 | 1.88 | 25.56 |
| imported/rsc/literal | 1 | 2364.20 ± 2.2% | not timed | not timed | 1499.28 ± 4.3% | 188.73 ± 17.8% | not timed | not timed | 2373.55 ± 5.3% | | 1.00 | 1.58 | 12.53 |
| imported/rsc/not-literal | 2 | 876.08 ± 0.3% | not timed | not timed | 725.15 ± 0.9% | 45.22 ± 2.9% | not timed | not timed | 876.12 ± 9.5% | | 1.00 | 1.21 | 19.38 |
| imported/rsc/match-class | 1 | 1717.58 ± 0.1% | not timed | not timed | 1636.09 ± 0.2% | 56.38 ± 13.0% | not timed | not timed | 1722.00 ± 3.1% | | 1.00 | 1.05 | 30.46 |
| imported/rsc/match-class-in-range | 1 | 1727.43 ± 0.5% | not timed | not timed | 2243.52 ± 1.3% | 57.89 ± 11.6% | not timed | not timed | 1718.42 ± 3.2% | | 1.01 | 0.77 | 29.84 |
| imported/rsc/match-class-unicode | 1 | 551.14 ± 0.2% | not timed | not timed | 515.47 ± 0.0% | 69.19 ± 0.2% | not timed | not timed | 550.20 ± 0.3% | | 1.00 | 1.07 | 7.97 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1441.35 ± 0.2% | not timed | not timed | 951.57 ± 0.0% | 229.14 ± 0.8% | not timed | not timed | 1446.26 ± 0.1% | | 1.00 | 1.51 | 6.29 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21575.19 ± 0.1% | not timed | not timed | 14203.20 ± 0.0% | 3431.42 ± 0.7% | not timed | not timed | 21657.86 ± 0.1% | | 1.00 | 1.52 | 6.29 |
| imported/rsc/anchored-literal-short-match | 4 | 717.75 ± 1.5% | not timed | not timed | 487.17 ± 0.6% | 83.66 ± 7.1% | not timed | not timed | 718.60 ± 4.1% | | 1.00 | 1.47 | 8.58 |
| imported/rsc/anchored-literal-long-match | 4 | 10644.48 ± 1.9% | not timed | not timed | 7282.99 ± 0.1% | 1234.63 ± 7.0% | not timed | not timed | 10779.24 ± 1.7% | | 0.99 | 1.46 | 8.62 |
| imported/rsc/one-pass-short | 17 | 429.48 ± 2.2% | not timed | not timed | 214.18 ± 0.2% | 30.71 ± 12.2% | not timed | not timed | 428.45 ± 5.6% | | 1.00 | 2.01 | 13.99 |
| imported/rsc/one-pass-short-not | 17 | 280.26 ± 6.8% | not timed | not timed | 225.42 ± 0.1% | 29.50 ± 8.6% | not timed | not timed | 278.82 ± 2.6% | | 1.01 | 1.24 | 9.50 |
| imported/rsc/one-pass-long-prefix | 26 | 379.08 ± 8.1% | not timed | not timed | 277.27 ± 0.1% | 96.25 ± 14.8% | not timed | not timed | 388.86 ± 1.5% | | 0.97 | 1.37 | 3.94 |
| imported/rsc/one-pass-long-prefix-not | 26 | 385.38 ± 5.2% | not timed | not timed | 282.44 ± 0.3% | 66.65 ± 18.3% | not timed | not timed | 384.33 ± 2.1% | | 1.00 | 1.36 | 5.78 |
| imported/rsc/long-needle1 | 31 | 21879.83 ± 0.1% | not timed | not timed | 20147.89 ± 0.1% | 3.75 ± 0.2% | not timed | not timed | 21870.23 ± 0.1% | | 1.00 | 1.09 | 5837.28 |
| imported/rsc/long-needle2 | 31 | 22062.27 ± 0.1% | not timed | not timed | 216.14 ± 0.1% | 3.74 ± 0.2% | not timed | not timed | 22060.29 ± 0.2% | | 1.00 | 102.07 | 5897.94 |
| imported/rsc/easy0-32 | 26 | 1209.62 ± 2.4% | not timed | not timed | 1522.83 ± 1.1% | 148.74 ± 20.7% | not timed | not timed | 1205.45 ± 5.3% | | 1.00 | 0.79 | 8.13 |
| imported/rsc/easy0-1k | 26 | 11868.39 ± 0.4% | not timed | not timed | 12464.98 ± 0.5% | 2298.60 ± 12.9% | not timed | not timed | 11868.34 ± 1.9% | | 1.00 | 0.95 | 5.16 |
| imported/rsc/easy0-32k | 26 | 22593.06 ± 1.6% | not timed | not timed | 20369.63 ± 0.1% | 18821.04 ± 22.1% | not timed | not timed | 22608.24 ± 0.1% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21332.56 ± 1.5% | not timed | not timed | 19586.64 ± 1.9% | 36482.78 ± 3.9% | not timed | not timed | 21401.85 ± 1.6% | | 1.00 | 1.09 | 0.58 |
| imported/rsc/easy1-32 | 19 | 803.74 ± 2.6% | not timed | not timed | 632.86 ± 0.2% | 132.12 ± 19.3% | not timed | not timed | 811.48 ± 0.1% | | 0.99 | 1.27 | 6.08 |
| imported/rsc/easy1-1k | 19 | 16507.57 ± 2.4% | not timed | not timed | 12908.65 ± 0.1% | 2484.86 ± 13.0% | not timed | not timed | 16625.56 ± 0.1% | | 0.99 | 1.28 | 6.64 |
| imported/rsc/easy1-32k | 19 | 517061.87 ± 0.1% | not timed | not timed | 401354.25 ± 0.1% | 20530.53 ± 0.1% | not timed | not timed | 521312.13 ± 0.1% | | 0.99 | 1.29 | 25.19 |
| imported/rsc/easy1-1mb | 19 | 16595405.53 ± 0.1% | not timed | not timed | 13132854.68 ± 0.2% | 36466.17 ± 2.6% | not timed | not timed | 16710253.49 ± 0.1% | | 0.99 | 1.26 | 455.09 |
| imported/rsc/medium-32 | 27 | 772.94 ± 7.6% | not timed | not timed | 629.63 ± 0.3% | 70.06 ± 0.7% | not timed | not timed | 779.47 ± 0.2% | | 0.99 | 1.23 | 11.03 |
| imported/rsc/medium-1k | 27 | 13819.20 ± 0.7% | not timed | not timed | 11065.82 ± 0.1% | 72.02 ± 0.1% | not timed | not timed | 13911.26 ± 0.3% | | 0.99 | 1.25 | 191.89 |
| imported/rsc/medium-32k | 27 | 431334.63 ± 0.6% | not timed | not timed | 351770.30 ± 0.2% | 48.77 ± 0.2% | not timed | not timed | 433145.80 ± 0.3% | | 1.00 | 1.23 | 8843.78 |
| imported/rsc/medium-1mb | 27 | 13785752.62 ± 0.8% | not timed | not timed | 11375260.03 ± 0.1% | 48.64 ± 0.2% | not timed | not timed | 13844643.20 ± 0.2% | | 1.00 | 1.21 | 283398.35 |
| imported/rsc/hard-32 | 58 | 421.61 ± 1.9% | not timed | not timed | 366.06 ± 0.0% | 43.51 ± 12.5% | not timed | not timed | 419.72 ± 0.4% | | 1.00 | 1.15 | 9.69 |
| imported/rsc/hard-1k | 27 | 13618.55 ± 0.1% | not timed | not timed | 11510.63 ± 0.3% | 36.77 ± 10.1% | not timed | not timed | 13552.39 ± 0.2% | | 1.00 | 1.18 | 370.35 |
| imported/rsc/hard-32k | 27 | 425691.39 ± 0.2% | not timed | not timed | 362353.64 ± 0.1% | 29.22 ± 0.1% | not timed | not timed | 423012.93 ± 0.2% | | 1.01 | 1.17 | 14570.62 |
| imported/rsc/hard-1mb | 51 | 8431179.49 ± 0.6% | not timed | not timed | 7235476.09 ± 0.0% | 29.19 ± 0.1% | not timed | not timed | 8276792.78 ± 0.3% | | 1.02 | 1.17 | 288825.93 |
| imported/rsc/reallyhard0-32 | 58 | 268.67 ± 2.3% | not timed | not timed | 222.02 ± 0.2% | 49.61 ± 7.0% | not timed | not timed | 268.24 ± 0.2% | | 1.00 | 1.21 | 5.42 |
| imported/rsc/reallyhard0-1k | 27 | 583.81 ± 0.2% | not timed | not timed | 582.98 ± 0.1% | 40.86 ± 0.1% | not timed | not timed | 580.07 ± 0.3% | | 1.01 | 1.00 | 14.29 |
| imported/rsc/reallyhard0-32k | 27 | 601.49 ± 0.2% | not timed | not timed | 616.49 ± 0.1% | 29.26 ± 0.1% | not timed | not timed | 596.87 ± 0.9% | | 1.01 | 0.98 | 20.56 |
| imported/rsc/reallyhard0-1mb | 51 | 572.96 ± 0.6% | not timed | not timed | 613.21 ± 0.1% | 29.18 ± 0.1% | not timed | not timed | 570.69 ± 0.5% | | 1.00 | 0.93 | 19.63 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.71 ± 2.0% | not timed | not timed | 196.84 ± 0.2% | 60.92 ± 12.4% | not timed | not timed | 291.57 ± 2.0% | | 1.00 | 1.48 | 4.79 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6887.14 ± 0.1% | not timed | not timed | 5929.92 ± 0.2% | 34.32 ± 0.6% | not timed | not timed | 6912.19 ± 0.0% | | 1.00 | 1.16 | 200.66 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21737.22 ± 0.1% | not timed | not timed | 19269.02 ± 0.2% | 24.41 ± 3.0% | not timed | not timed | 21752.92 ± 0.0% | | 1.00 | 1.13 | 890.39 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21260.16 ± 2.4% | not timed | not timed | 19504.04 ± 6.1% | 24.90 ± 1.1% | not timed | not timed | 21348.82 ± 2.0% | | 1.00 | 1.09 | 853.75 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.71 ± 1.9% | not timed | not timed | 210.34 ± 0.2% | 60.77 ± 13.0% | not timed | not timed | 285.58 ± 1.8% | | 1.00 | 1.35 | 4.69 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5872.12 ± 0.1% | not timed | not timed | 6192.53 ± 0.1% | 34.48 ± 0.5% | not timed | not timed | 5875.81 ± 0.1% | | 1.00 | 0.95 | 170.28 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21210.42 ± 0.1% | not timed | not timed | 19343.26 ± 0.1% | 24.90 ± 4.0% | not timed | not timed | 21159.70 ± 0.0% | | 1.00 | 1.10 | 851.99 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20839.59 ± 1.3% | not timed | not timed | 19218.50 ± 1.7% | 25.01 ± 1.6% | not timed | not timed | 20850.72 ± 1.3% | | 1.00 | 1.08 | 833.26 |
| imported/sherlock/name-sherlock | 776 | 19262.37 ± 4.4% | not timed | not timed | 18135.72 ± 0.4% | 9841.34 ± 22.5% | not timed | not timed | 19279.36 ± 3.1% | | 1.00 | 1.06 | 1.96 |
| imported/sherlock/name-holmes | 2766 | 13854.68 ± 1.5% | not timed | not timed | 15256.03 ± 0.3% | 3196.10 ± 8.7% | not timed | not timed | 13960.54 ± 1.4% | | 0.99 | 0.91 | 4.33 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19301.34 ± 2.3% | not timed | not timed | 18156.76 ± 0.6% | 7930.77 ± 46.9% | not timed | not timed | 19300.90 ± 2.0% | | 1.00 | 1.06 | 2.43 |
| imported/sherlock/name-sherlock-casei | 816 | 15175.57 ± 0.3% | not timed | not timed | 4010.02 ± 0.1% | 32.35 ± 0.2% | not timed | not timed | 15175.90 ± 0.3% | | 1.00 | 3.78 | 469.16 |
| imported/sherlock/name-holmes-casei | 2802 | 9008.62 ± 4.9% | not timed | not timed | 3318.60 ± 0.1% | 38.28 ± 3.3% | not timed | not timed | 9035.56 ± 2.3% | | 1.00 | 2.71 | 235.35 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12134.88 ± 0.7% | not timed | not timed | 3946.07 ± 0.2% | 32.28 ± 0.2% | not timed | not timed | 12127.36 ± 0.3% | | 1.00 | 3.08 | 375.96 |
| imported/sherlock/name-whitespace | 1461 | 15234.40 ± 1.7% | not timed | not timed | 14296.37 ± 0.5% | 6558.89 ± 19.9% | not timed | not timed | 15312.99 ± 1.8% | | 0.99 | 1.07 | 2.32 |
| imported/sherlock/name-alt1 | 1142 | 11567.98 ± 0.6% | not timed | not timed | 16069.91 ± 0.2% | 4100.60 ± 22.0% | not timed | not timed | 11601.98 ± 2.6% | | 1.00 | 0.72 | 2.82 |
| imported/sherlock/name-alt2 | 3542 | 8856.22 ± 0.9% | not timed | not timed | 3824.77 ± 0.1% | 31.03 ± 0.1% | not timed | not timed | 8885.94 ± 0.5% | | 1.00 | 2.32 | 285.41 |
| imported/sherlock/name-alt3 | 4507 | 5541.93 ± 0.4% | not timed | not timed | 3632.17 ± 0.2% | 9.49 ± 4.4% | not timed | not timed | 5551.77 ± 0.4% | | 1.00 | 1.53 | 583.82 |
| imported/sherlock/name-alt3-casei | 4593 | 1524.16 ± 1.7% | not timed | not timed | 285.95 ± 0.2% | 6.34 ± 0.1% | not timed | not timed | 1529.11 ± 0.4% | | 1.00 | 5.33 | 240.54 |
| imported/sherlock/name-alt4 | 3686 | 6396.00 ± 0.2% | not timed | not timed | 3780.48 ± 0.2% | 31.11 ± 0.1% | not timed | not timed | 6385.85 ± 0.2% | | 1.00 | 1.69 | 205.61 |
| imported/sherlock/name-alt4-casei | 4254 | 2793.50 ± 2.2% | not timed | not timed | 2591.48 ± 0.1% | 19.72 ± 0.2% | not timed | not timed | 2794.45 ± 1.2% | | 1.00 | 1.08 | 141.65 |
| imported/sherlock/name-alt5 | 4028 | 6360.27 ± 0.4% | not timed | not timed | 3746.76 ± 0.0% | 21.51 ± 0.0% | not timed | not timed | 6357.83 ± 0.5% | | 1.00 | 1.70 | 295.74 |
| imported/sherlock/name-alt5-casei | 4104 | 3497.10 ± 2.3% | not timed | not timed | 2224.18 ± 0.1% | 14.18 ± 0.1% | not timed | not timed | 3499.35 ± 1.1% | | 1.00 | 1.57 | 246.67 |
| imported/sherlock/no-match-uncommon | 0 | 21573.79 ± 0.7% | not timed | not timed | 19237.23 ± 0.2% | 34966.39 ± 0.6% | not timed | not timed | 21462.89 ± 0.4% | | 1.01 | 1.12 | 0.62 |
| imported/sherlock/no-match-common | 0 | 19344.15 ± 0.2% | not timed | not timed | 19217.22 ± 0.1% | 1279.13 ± 0.3% | not timed | not timed | 19326.62 ± 0.4% | | 1.00 | 1.01 | 15.12 |
| imported/sherlock/no-match-really-common | 0 | 15239.86 ± 0.4% | not timed | not timed | 18479.68 ± 0.5% | 1275.91 ± 0.3% | not timed | not timed | 15207.03 ± 0.3% | | 1.00 | 0.82 | 11.94 |
| imported/sherlock/the-lower | 21654 | 2059.75 ± 0.6% | not timed | not timed | 2323.06 ± 0.4% | 238.42 ± 15.3% | not timed | not timed | 2060.15 ± 0.8% | | 1.00 | 0.89 | 8.64 |
| imported/sherlock/the-upper | 2223 | 11317.74 ± 1.6% | not timed | not timed | 13294.61 ± 0.5% | 2674.03 ± 1.7% | not timed | not timed | 11447.16 ± 1.3% | | 0.99 | 0.85 | 4.23 |
| imported/sherlock/the-casei | 23961 | 1799.39 ± 1.1% | not timed | not timed | 1315.80 ± 0.6% | 34.98 ± 25.4% | not timed | not timed | 1800.78 ± 0.3% | | 1.00 | 1.37 | 51.44 |
| imported/sherlock/everything-greedy | 581881 | 279.81 ± 0.1% | not timed | not timed | 165.16 ± 0.1% | 28.85 ± 23.3% | not timed | not timed | 279.36 ± 1.2% | | 1.00 | 1.69 | 9.70 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.19 ± 0.2% | not timed | not timed | 212.72 ± 0.2% | 32.84 ± 0.1% | not timed | not timed | 490.51 ± 0.1% | | 1.00 | 2.31 | 14.99 |
| imported/sherlock/letters | 447175 | 60.14 ± 0.4% | not timed | not timed | 31.43 ± 0.2% | 6.62 ± 15.9% | not timed | not timed | 59.88 ± 0.3% | | 1.00 | 1.91 | 9.08 |
| imported/sherlock/letters-upper | 14180 | 442.58 ± 1.3% | not timed | not timed | 365.16 ± 0.3% | 29.71 ± 22.4% | not timed | not timed | 445.44 ± 0.2% | | 0.99 | 1.21 | 14.89 |
| imported/sherlock/letters-lower | 432995 | 61.05 ± 0.9% | not timed | not timed | 33.43 ± 0.1% | 5.29 ± 31.2% | not timed | not timed | 61.17 ± 1.3% | | 1.00 | 1.83 | 11.55 |
| imported/sherlock/words | 447639 | 113.26 ± 2.6% | not timed | not timed | 82.97 ± 0.5% | 14.01 ± 7.9% | not timed | not timed | 113.59 ± 0.6% | | 1.00 | 1.37 | 8.08 |
| imported/sherlock/before-holmes | 4073 | 10299.25 ± 0.4% | not timed | not timed | 8438.22 ± 0.3% | 23.63 ± 1.4% | not timed | not timed | 10279.04 ± 0.5% | | 1.00 | 1.22 | 435.87 |
| imported/sherlock/before-after-holmes | 2593 | 9530.62 ± 0.6% | not timed | not timed | 9473.68 ± 0.1% | 23.77 ± 1.7% | not timed | not timed | 9621.78 ± 0.7% | | 0.99 | 1.01 | 401.00 |
| imported/sherlock/holmes-cochar-watson | 150 | 5233.18 ± 0.2% | not timed | not timed | 3428.89 ± 0.1% | 30.86 ± 0.1% | not timed | not timed | 5218.42 ± 0.3% | | 1.00 | 1.53 | 169.58 |
| imported/sherlock/holmes-coword-watson | 14309 | 1265.81 ± 2.1% | not timed | not timed | 1123.03 ± 0.2% | 6.79 ± 0.1% | not timed | not timed | 1267.64 ± 3.7% | | 1.00 | 1.13 | 186.44 |
| imported/sherlock/quotes | 14437 | 1453.27 ± 0.1% | not timed | not timed | 1761.66 ± 0.6% | 34.90 ± 0.2% | not timed | not timed | 1456.30 ± 0.2% | | 1.00 | 0.82 | 41.64 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17157.05 ± 0.9% | not timed | not timed | 15789.03 ± 0.4% | 36.42 ± 0.2% | not timed | not timed | 16930.24 ± 0.4% | | 1.01 | 1.09 | 471.10 |
| imported/sherlock/word-ending-n | 35297 | 471.93 ± 0.9% | not timed | not timed | 409.98 ± 0.1% | 23.22 ± 24.4% | not timed | not timed | 473.87 ± 0.1% | | 1.00 | 1.15 | 20.32 |
| imported/sherlock/repeated-class-negation | 2130 | 12546.72 ± 0.3% | not timed | not timed | 10651.72 ± 0.5% | 11.44 ± 0.3% | not timed | not timed | 12511.94 ± 0.7% | | 1.00 | 1.18 | 1097.01 |
| imported/sherlock/ing-suffix | 20547 | 559.99 ± 0.3% | not timed | not timed | 517.33 ± 0.1% | 28.70 ± 0.1% | not timed | not timed | 559.82 ± 0.5% | | 1.00 | 1.08 | 19.51 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1662.75 ± 1.0% | not timed | not timed | 2096.61 ± 0.8% | 20.40 ± 17.0% | not timed | not timed | 1663.70 ± 0.3% | | 1.00 | 0.79 | 81.52 |
| opt/accelerate/whole-line | 239963 | 458.53 ± 0.3% | not timed | not timed | 373.43 ± 0.1% | 92.77 ± 14.0% | not timed | not timed | 457.28 ± 0.3% | | 1.00 | 1.23 | 4.94 |
| opt/accelerate/non-dna | 16745 | 429.51 ± 1.4% | not timed | not timed | 399.95 ± 0.0% | 29.63 ± 22.5% | not timed | not timed | 431.61 ± 0.3% | | 1.00 | 1.07 | 14.49 |
| opt/backtrack/words-english | 40536 | 132.85 ± 8.1% | not timed | not timed | 98.13 ± 0.4% | 19.92 ± 6.4% | not timed | not timed | 134.56 ± 0.2% | | 0.99 | 1.35 | 6.67 |
| opt/fixed-length/too-small-ascii | 0 | 1319.47 ± 0.6% | not timed | not timed | 678.43 ± 0.4% | 79.92 ± 0.8% | not timed | not timed | 1312.99 ± 0.7% | | 1.00 | 1.94 | 16.51 |
| opt/fixed-length/too-big-ascii | 0 | 10296.64 ± 0.4% | not timed | not timed | 5795.31 ± 0.3% | 126.76 ± 0.3% | not timed | not timed | 10395.55 ± 0.3% | | 0.99 | 1.78 | 81.23 |
| opt/fixed-length/go33484-1 | 0 | 1991262.40 ± 0.9% | not timed | not timed | 1094113.02 ± 0.2% | 61668.05 ± 0.5% | not timed | not timed | 1986560.61 ± 0.2% | | 1.00 | 1.82 | 32.29 |
| opt/fixed-length/go33484-2 | 0 | 1990096.66 ± 0.4% | not timed | not timed | 1094236.92 ± 0.3% | 32093.37 ± 0.7% | not timed | not timed | 1984416.92 ± 0.4% | | 1.00 | 1.82 | 62.01 |
| opt/fixed-length/go33484-3 | 0 | 198830.77 ± 0.5% | not timed | not timed | 110572.55 ± 0.1% | 763.42 ± 0.2% | not timed | not timed | 198447.76 ± 0.5% | | 1.00 | 1.80 | 260.45 |
| opt/literal-alt/one-pattern | 1 | 561.77 ± 1.6% | not timed | not timed | 543.02 ± 0.1% | 0.40 ± 0.3% | not timed | not timed | 558.59 ± 1.6% | | 1.01 | 1.03 | 1411.38 |
| opt/onepass/fn-predicate | 916 | 381.32 ± 0.6% | not timed | not timed | 341.14 ± 0.1% | 202.63 ± 13.0% | not timed | not timed | 385.71 ± 0.2% | | 0.99 | 1.12 | 1.88 |
| opt/onepass/first-three-words-english | 35128 | 183.39 ± 10.4% | not timed | not timed | 204.75 ± 0.1% | 81.59 ± 14.4% | not timed | not timed | 185.69 ± 1.3% | | 0.99 | 0.90 | 2.25 |
| opt/prefilter/literal-english | 1 | 18878.29 ± 0.7% | not timed | not timed | 19090.83 ± 0.3% | 16954.67 ± 0.6% | not timed | not timed | 18925.87 ± 0.9% | | 1.00 | 0.99 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13318.26 ± 0.5% | not timed | not timed | 4315.89 ± 0.1% | 32.66 ± 0.6% | not timed | not timed | 13350.09 ± 0.4% | | 1.00 | 3.09 | 407.82 |
| opt/prefilter/literal-russian | 1 | 20985.02 ± 0.6% | not timed | not timed | 19572.44 ± 0.6% | 3332.14 ± 0.4% | not timed | not timed | 20981.00 ± 0.6% | | 1.00 | 1.07 | 6.30 |
| opt/prefilter/literal-casei-russian | 1 | 8567.47 ± 0.6% | not timed | not timed | 3892.61 ± 0.1% | 31.75 ± 0.5% | not timed | not timed | 8555.29 ± 0.7% | | 1.00 | 2.20 | 269.87 |
| opt/prefilter/rust-functions | 948 | 6817.32 ± 0.1% | not timed | not timed | 8907.77 ± 0.7% | 1875.36 ± 0.4% | not timed | not timed | 6814.02 ± 0.3% | | 1.00 | 0.77 | 3.64 |
| opt/reverse-anchored/word-end | 1 | 29583772.84 ± 0.1% | not timed | not timed | 21030497.54 ± 0.1% | 50.09 ± 0.2% | not timed | not timed | 29551355.35 ± 0.1% | | 1.00 | 1.41 | 590611.34 |
| opt/reverse-inner/holmes | 2593 | 9508.99 ± 0.8% | not timed | not timed | 9476.21 ± 0.4% | 23.84 ± 1.0% | not timed | not timed | 9631.09 ± 0.7% | | 0.99 | 1.00 | 398.80 |
| opt/reverse-inner/email | 47 | 35831.27 ± 1.2% | not timed | not timed | 44901.93 ± 0.3% | 32.18 ± 0.2% | not timed | not timed | 36190.57 ± 2.1% | | 0.99 | 0.80 | 1113.43 |
| opt/reverse-inner/factored-prefix | 3542 | 592.03 ± 0.3% | not timed | not timed | 596.42 ± 0.1% | 12.52 ± 0.3% | not timed | not timed | 592.40 ± 1.1% | | 1.00 | 0.99 | 47.29 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20372.67 ± 0.0% | not timed | not timed | 616.43 ± 0.1% | 74.94 ± 0.1% | not timed | not timed | 20613.67 ± 0.1% | | 0.99 | 33.05 | 271.84 |
| opt/reverse-inner/no-quadratic-forward | 0 | 596.25 ± 6.2% | not timed | not timed | 289.24 ± 0.4% | 24.88 ± 0.1% | not timed | not timed | 670.60 ± 4.2% | | 0.89 | 2.06 | 23.96 |
| opt/reverse-suffix/holmes | 4073 | 10254.15 ± 0.4% | not timed | not timed | 8390.88 ± 0.4% | 23.98 ± 2.0% | not timed | not timed | 10265.87 ± 0.7% | | 1.00 | 1.22 | 427.67 |
| opt/reverse-suffix/no-quadratic | 0 | 20489.66 ± 0.2% | not timed | not timed | 614.51 ± 0.5% | 74.87 ± 0.4% | not timed | not timed | 20611.48 ± 0.2% | | 0.99 | 33.34 | 273.65 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.07 ± 5.5% | not timed | not timed | 133.22 ± 0.1% | 13.58 ± 15.6% | not timed | not timed | 158.40 ± 3.0% | | 1.01 | 1.20 | 11.79 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 157.50 ± 3.3% | not timed | not timed | 130.52 ± 0.1% | 13.16 ± 13.5% | not timed | not timed | 160.21 ± 0.2% | | 0.98 | 1.21 | 11.96 |
| reported/i1095-word-repetition/unicode-search | 512 | 204.90 ± 21.2% | not timed | not timed | 0.55 ± 0.3% | 112.63 ± 0.6% | not timed | not timed | 205.15 ± 22.4% | | 1.00 | 371.53 | 1.82 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.96 ± 0.3% | not timed | not timed | 291.42 ± 0.1% | 101.98 ± 7.6% | not timed | not timed | 316.11 ± 3.0% | | 1.02 | 1.10 | 3.16 |
| reported/i13-subset-regex/original-ascii | 4094 | 10237.83 ± 0.3% | not timed | not timed | 4476.04 ± 0.7% | 11.47 ± 0.1% | not timed | not timed | 10240.56 ± 0.9% | | 1.00 | 2.29 | 892.90 |
| reported/i13-subset-regex/original-unicode | 4094 | 10205.60 ± 0.8% | not timed | not timed | 252.39 ± 3.3% | 11.51 ± 0.2% | not timed | not timed | 10247.89 ± 1.2% | | 1.00 | 40.44 | 886.55 |
| reported/i13-subset-regex/big-ascii | 1955 | 9727.69 ± 1.8% | not timed | not timed | 68.04 ± 3.7% | 9.84 ± 0.1% | not timed | not timed | 9734.41 ± 2.0% | | 1.00 | 142.96 | 988.34 |
| reported/i13-subset-regex/big-unicode | 1955 | 9698.25 ± 2.4% | not timed | not timed | 12.28 ± 54.9% | 9.85 ± 0.2% | not timed | not timed | 9759.54 ± 1.8% | | 0.99 | 789.76 | 984.30 |
| reported/i13-subset-regex/huge-ascii | 55 | 9224.82 ± 2.4% | not timed | not timed | 11.01 ± 0.1% | 8.76 ± 0.0% | not timed | not timed | 9265.99 ± 1.8% | | 1.00 | 837.60 | 1053.16 |
| reported/i13-subset-regex/huge-unicode | 55 | 9229.05 ± 2.7% | not timed | not timed | 10.96 ± 0.3% | 8.76 ± 0.1% | not timed | not timed | 9316.23 ± 1.6% | | 0.99 | 842.17 | 1053.34 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.09 ± 0.1% | not timed | not timed | 11.03 ± 0.0% | 8.76 ± 1.0% | not timed | not timed | 6.03 ± 0.1% | | 1.01 | 0.55 | 0.70 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.08 ± 0.0% | not timed | not timed | 11.01 ± 0.3% | 8.77 ± 0.2% | not timed | not timed | 6.04 ± 0.1% | | 1.01 | 0.55 | 0.69 |
| reported/i787-keywords/ascii | 5674 | 480.55 ± 0.3% | not timed | not timed | 104.46 ± 0.2% | 6.54 ± 0.1% | not timed | not timed | 479.71 ± 0.4% | | 1.00 | 4.60 | 73.47 |
| reported/i787-keywords/opt-ascii | 5674 | 480.66 ± 0.4% | not timed | not timed | 277.46 ± 0.2% | 10.37 ± 0.1% | not timed | not timed | 481.00 ± 0.3% | | 1.00 | 1.73 | 46.34 |
| slow/quadratic-regex-1x | 100 | 7.17 ± 0.4% | not timed | not timed | 4.97 ± 0.2% | 0.05 ± 0.3% | not timed | not timed | 7.10 ± 0.2% | | 1.01 | 1.44 | 145.48 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.1% | not timed | not timed | 2.76 ± 0.0% | 0.01 ± 0.3% | not timed | not timed | 3.42 ± 0.2% | | 1.01 | 1.24 | 270.22 |
| slow/quadratic-haystack-1x | 100 | 22.44 ± 5.1% | not timed | not timed | 10.08 ± 0.1% | 1.02 ± 13.1% | not timed | not timed | 22.53 ± 2.7% | | 1.00 | 2.23 | 22.06 |
| slow/quadratic-haystack-2x | 200 | 20.28 ± 1.4% | not timed | not timed | 5.54 ± 0.1% | 0.55 ± 0.9% | not timed | not timed | 20.25 ± 7.2% | | 1.00 | 3.66 | 37.17 |
| unicode/codepoints/any-one | 1112064 | 292.08 ± 0.4% | not timed | not timed | 178.79 ± 0.1% | 17.71 ± 21.5% | not timed | not timed | 292.80 ± 0.4% | | 1.00 | 1.63 | 16.49 |
| unicode/codepoints/any-all | 4382592 | 291.46 ± 0.2% | not timed | not timed | 246.45 ± 0.5% | 117.32 ± 0.2% | not timed | not timed | 291.31 ± 1.0% | | 1.00 | 1.18 | 2.48 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.73 ± 1.4% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 605.24 ± 0.7% | not timed | not timed | 614.18 ± 0.3% | 134.67 ± 0.6% | not timed | not timed | 604.12 ± 0.5% | | 1.00 | 0.99 | 4.49 |
| unicode/overlapping-words/ascii | 6156 | 45.29 ± 0.5% | not timed | not timed | 39.20 ± 0.2% | 3.92 ± 1.6% | not timed | not timed | 45.37 ± 0.5% | | 1.00 | 1.16 | 11.55 |
| unicode/overlapping-words/english | 6156 | 26.48 ± 3.4% | not timed | not timed | 6.17 ± 0.3% | 2.35 ± 0.5% | not timed | not timed | 26.24 ± 3.6% | | 1.01 | 4.30 | 11.25 |
| unicode/overlapping-words/russian | 5710 | 13.05 ± 7.0% | not timed | not timed | 5.37 ± 0.4% | 6.29 ± 9.5% | not timed | not timed | 12.80 ± 0.4% | | 1.02 | 2.43 | 2.08 |
| unicode/word/boundary-any-english | 450561 | 125.02 ± 7.5% | not timed | not timed | 82.75 ± 0.2% | 11.53 ± 24.7% | not timed | not timed | 125.90 ± 0.6% | | 0.99 | 1.51 | 10.84 |
| unicode/word/boundary-long-english | 3466 | 609.15 ± 1.0% | not timed | not timed | 603.48 ± 0.4% | 32.50 ± 0.4% | not timed | not timed | 606.04 ± 0.9% | | 1.01 | 1.01 | 18.74 |
| unicode/word/around-holmes-english | 27 | 17646.22 ± 0.7% | not timed | not timed | 18601.60 ± 0.3% | 22.12 ± 1.1% | not timed | not timed | 17629.57 ± 0.4% | | 1.00 | 0.95 | 797.82 |
| wild/bibleref/long | 874 | 568.39 ± 0.6% | not timed | not timed | 584.47 ± 0.3% | 6.80 ± 0.5% | not timed | not timed | 566.79 ± 0.1% | | 1.00 | 0.97 | 83.56 |
| wild/bibleref/short | 30 | 29.51 ± 1.8% | not timed | not timed | 32.52 ± 0.3% | 14.14 ± 13.2% | not timed | not timed | 29.66 ± 2.7% | | 0.99 | 0.91 | 2.09 |
| wild/bibleref/line | 874 | 397.07 ± 1.7% | not timed | not timed | 225.37 ± 0.1% | 9.14 ± 8.1% | not timed | not timed | 395.65 ± 0.2% | | 1.00 | 1.76 | 43.43 |
| wild/caddy/caddy | 6 | 417.85 ± 4.7% | not timed | not timed | 249.24 ± 0.1% | 67.81 ± 14.0% | not timed | not timed | 418.92 ± 0.6% | | 1.00 | 1.68 | 6.16 |
| wild/dot-star-capture/rust-src-tools | 6 | 1054.66 ± 0.8% | not timed | not timed | 349.68 ± 0.1% | 13.50 ± 0.5% | not timed | not timed | 1054.05 ± 0.8% | | 1.00 | 3.02 | 78.10 |
| wild/ruff/noqa | 84 | 443.87 ± 0.3% | not timed | not timed | 478.95 ± 0.1% | 19.59 ± 1.9% | not timed | not timed | 443.91 ± 0.2% | | 1.00 | 0.93 | 22.66 |
| wild/ruff/unnecessary-coding-comment | 16 | 978.58 ± 0.5% | not timed | not timed | 702.87 ± 0.1% | 135.91 ± 11.0% | not timed | not timed | 980.13 ± 0.5% | | 1.00 | 1.39 | 7.20 |
| wild/ruff/string-quote-prefix | 2972 | 1413.92 ± 0.6% | not timed | not timed | 501.17 ± 0.1% | 316.71 ± 25.5% | not timed | not timed | 1412.71 ± 0.8% | | 1.00 | 2.82 | 4.46 |
| wild/ruff/space-around-operator | 1224378 | 218.18 ± 2.0% | not timed | not timed | 189.77 ± 0.1% | 18.19 ± 4.3% | not timed | not timed | 226.54 ± 2.0% | | 0.96 | 1.15 | 12.00 |
| wild/ruff/shebang | 282 | 1020.40 ± 0.4% | not timed | not timed | 329.14 ± 0.1% | 111.84 ± 11.5% | not timed | not timed | 1020.10 ± 0.5% | | 1.00 | 3.10 | 9.12 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13563.09 ± 0.5% | not timed | not timed | 13801.98 ± 0.5% | 6922.11 ± 1.1% | not timed | not timed | 13552.32 ± 0.5% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12862.89 ± 0.3% | not timed | not timed | 13485.27 ± 0.5% | 6400.94 ± 0.4% | not timed | not timed | 12885.44 ± 0.5% | | 1.00 | 0.95 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12695.11 ± 0.5% | not timed | not timed | 13697.96 ± 0.8% | 6590.82 ± 1.0% | not timed | not timed | 12715.01 ± 0.2% | | 1.00 | 0.93 | 1.93 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9735.15 ± 0.4% | not timed | not timed | 13657.03 ± 0.3% | 6728.80 ± 0.5% | not timed | not timed | 9739.78 ± 0.2% | | 1.00 | 0.71 | 1.45 |
| wild/url/search | 234965 | 460.15 ± 0.4% | not timed | not timed | 65.06 ± 0.5% | 2.21 ± 0.7% | not timed | not timed | 454.25 ± 0.8% | | 1.01 | 7.07 | 208.22 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 2.3% | not timed | not timed | 0.01 ± 1.0% | 0.01 ± 22.1% | not timed | not timed | 0.03 ± 41.8% | | 1.00 | 3.02 | 3.98 |
| dictionary/compile/english-15 | 1 | 0.34 ± 37.4% | not timed | not timed | 0.07 ± 0.8% | 0.10 ± 9.6% | not timed | not timed | 0.34 ± 2.0% | | 1.00 | 4.95 | 3.33 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 1.1% | not timed | not timed | 0.02 ± 0.4% | 35.34 ± 8.5% | not timed | not timed | 0.23 ± 1.5% | | 1.00 | 12.16 | 0.0066 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.99 ± 5.3% | not timed | not timed | 11.55 ± 0.5% | 54.39 ± 19.8% | not timed | not timed | 48.21 ± 2.1% | | 1.00 | 4.16 | 0.88 |
| reported/i787-keywords/compile | 1 | 36.37 ± 3.8% | not timed | not timed | 2.11 ± 1.3% | 17.28 ± 40.7% | not timed | not timed | 36.31 ± 5.2% | | 1.00 | 17.27 | 2.10 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 427.43 ± 5.5% | not timed | not timed | 126.40 ± 0.8% | 569.92 ± 22.3% | not timed | not timed | 432.43 ± 1.4% | | 0.99 | 3.38 | 0.75 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 49.41 ± 2.0% | not timed | not timed | 4.15 ± 0.3% | 44.33 ± 5.8% | not timed | not timed | 49.79 ± 2.2% | | 0.99 | 11.91 | 1.11 |
| unicode/compile/one-letter | 53 | 6.59 ± 2.3% | not timed | not timed | 4.54 ± 0.5% | 65.36 ± 3.2% | not timed | not timed | 6.58 ± 14.1% | | 1.00 | 1.45 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.02 ± 13.7% | not timed | not timed | 0.10 ± 0.5% | 66.11 ± 4.4% | not timed | not timed | 1.05 ± 2.2% | | 0.97 | 10.28 | 0.0154 |
| unicode/compile/fifty-letters-ascii | 1 | 246.24 ± 12.0% | not timed | not timed | 52.72 ± 0.2% | 193.59 ± 13.1% | not timed | not timed | 248.25 ± 8.0% | | 0.99 | 4.67 | 1.27 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 376.17 ± 3.8% | not timed | not timed | 47.54 ± 0.2% | 676.72 ± 30.9% | not timed | not timed | 377.27 ± 2.3% | | 1.00 | 7.91 | 0.56 |
| unicode/compile/match-every-line-ascii | 4 | 677.12 ± 22.7% | not timed | not timed | 146.24 ± 0.1% | 676.10 ± 22.9% | not timed | not timed | 690.45 ± 13.6% | | 0.98 | 4.63 | 1.00 |
| unicode/compile/negated-class-matches-codepoint | 1 | 334.43 ± 5.2% | not timed | not timed | 51.13 ± 0.2% | 1261.28 ± 3.4% | not timed | not timed | 340.71 ± 4.4% | | 0.98 | 6.54 | 0.27 |
| wild/bibleref/compile | 3 | 5.76 ± 19.8% | not timed | not timed | 1.92 ± 0.2% | 32.16 ± 17.8% | not timed | not timed | 5.91 ± 18.9% | | 0.97 | 3.00 | 0.18 |
| wild/url/compile | 1 | 0.55 ± 15.3% | not timed | not timed | 0.14 ± 0.9% | 0.43 ± 24.3% | not timed | not timed | 0.55 ± 1.2% | | 1.01 | 3.86 | 1.29 |

