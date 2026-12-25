# bench-regex

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-V3 |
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
| literal: a word | 217 | 21858.12 ± 0.3% | 12585.19 ± 0.1% | 43.13 ± 0.3% | 19150.84 ± 0.1% | 12157.37 ± 2.8% | 20.47 ± 0.2% | 122.76 ± 0.0% | 21861.07 ± 0.1% | 1.74 | 1.00 | 1.14 | 1.80 |
| literal: a word that is not there | 0 | 24699.34 ± 0.0% | 11899.15 ± 0.2% | 42.90 ± 0.3% | 20396.31 ± 0.0% | 28792.18 ± 0.1% | 20.23 ± 0.1% | 117.91 ± 0.1% | 24698.37 ± 0.1% | 2.08 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7120.40 ± 0.7% | 2190.79 ± 1.1% | 20.51 ± 0.7% | 3840.83 ± 0.1% | 29.40 ± 0.2% | 6.26 ± 0.1% | 8.31 ± 0.0% | 7104.67 ± 0.3% | 3.25 | 1.00 | 1.85 | 242.18 |
| literal: a word in any case | 217 | 14278.43 ± 0.0% | 2331.70 ± 3.3% | 30.16 ± 0.1% | 3841.38 ± 0.1% | 56.11 ± 1.7% | refused | differs | 14281.33 ± 0.1% | 6.12 | 1.00 | 3.72 | 254.49 |
| literal: an href attribute | 33 | 19067.40 ± 0.1% | 631.92 ± 0.3% | 40.42 ± 0.5% | 18058.78 ± 1.2% | 2469.52 ± 7.1% | 15.52 ± 0.5% | 110.26 ± 0.1% | 19040.42 ± 0.2% | 30.17 | 1.00 | 1.06 | 7.72 |
| literal: a word, second text | 123 | 22802.72 ± 0.3% | 6812.15 ± 1.2% | 42.57 ± 0.2% | 18956.36 ± 0.1% | 9656.82 ± 7.7% | 23.81 ± 0.1% | 108.03 ± 0.1% | 22798.05 ± 0.3% | 3.35 | 1.00 | 1.20 | 2.36 |
| class: two capitalized words | 1331 | 1262.46 ± 1.0% | 626.60 ± 0.3% | 39.85 ± 0.2% | 570.41 ± 0.3% | 51.66 ± 15.3% | 17.23 ± 0.3% | 96.81 ± 0.5% | 1269.68 ± 1.7% | 2.01 | 0.99 | 2.21 | 24.44 |
| class: a word that ends in ing | 3399 | 593.64 ± 0.5% | 592.21 ± 0.5% | 27.14 ± 0.1% | 531.44 ± 0.5% | 37.69 ± 14.5% | 9.51 ± 0.1% | 27.22 ± 0.4% | 594.19 ± 0.4% | 1.00 | 1.00 | 1.12 | 15.75 |
| class: a word in capitals | 2332 | 1786.93 ± 1.5% | 623.62 ± 0.6% | 42.51 ± 0.4% | 557.09 ± 0.6% | 55.19 ± 0.2% | 19.85 ± 0.1% | 118.31 ± 1.6% | 1797.01 ± 1.2% | 2.87 | 0.99 | 3.21 | 32.38 |
| class: a number | 8288 | 3505.83 ± 1.0% | 844.65 ± 0.3% | 42.35 ± 0.2% | 1950.38 ± 0.5% | 52.39 ± 15.9% | 0.65 ± 0.0% | 83.18 ± 1.0% | 3507.57 ± 1.4% | 4.15 | 1.00 | 1.80 | 66.92 |
| class: two capitalized words, second text | 5359 | 544.35 ± 0.5% | 546.35 ± 0.4% | 35.67 ± 0.2% | 476.78 ± 0.4% | 43.05 ± 17.2% | 19.89 ± 0.2% | 89.56 ± 0.7% | 546.21 ± 1.8% | 1.00 | 1.00 | 1.14 | 12.64 |
| other: a word between two words | 6104 | 774.67 ± 0.3% | 627.51 ± 0.5% | 35.83 ± 0.6% | 781.89 ± 0.2% | 133.85 ± 10.6% | 13.23 ± 0.2% | 98.85 ± 0.1% | 795.40 ± 0.9% | 1.23 | 0.97 | 0.99 | 5.79 |
| other: a number before a unit, second text | 1481 | 7848.34 ± 0.4% | 1402.14 ± 0.6% | 40.28 ± 0.5% | 7490.02 ± 0.8% | 52.62 ± 2.0% | 21.19 ± 0.1% | 92.91 ± 0.3% | 7801.01 ± 1.4% | 5.60 | 1.01 | 1.05 | 149.15 |
| other: a heading's start tag | 110 | 16184.04 ± 0.2% | 752.45 ± 0.3% | 42.38 ± 0.4% | 1762.70 ± 1.4% | 1738.41 ± 1.3% | 18.98 ± 0.3% | 123.80 ± 0.1% | 16177.87 ± 0.4% | 21.51 | 1.00 | 9.18 | 9.31 |
| other: a whole word | 217 | 18563.18 ± 0.2% | 618.35 ± 0.1% | 41.35 ± 0.2% | 16196.86 ± 0.5% | 65.67 ± 8.7% | 17.77 ± 0.3% | 77.16 ± 0.1% | 18567.28 ± 0.2% | 30.02 | 1.00 | 1.15 | 282.67 |
| other: a line's first word, second text | 3716 | 3399.33 ± 5.0% | 620.33 ± 0.3% | 46.22 ± 0.4% | 2232.70 ± 0.6% | 86.14 ± 4.1% | refused | refused | 3521.60 ± 4.6% | 5.48 | 0.97 | 1.52 | 39.46 |
| other: fourteen octets before an x | 87 | 28734.83 ± 0.5% | 337.94 ± 0.1% | 10.77 ± 0.1% | 4449.81 ± 0.1% | 13.32 ± 0.5% | differs | 25.61 ± 0.3% | 28766.96 ± 0.2% | 85.03 | 1.00 | 6.46 | 2157.54 |
| other: a Greek word | 21815 | 544.14 ± 0.1% | 412.84 ± 0.1% | 53.82 ± 0.2% | 301.95 ± 0.1% | 62.37 ± 16.1% | differs | refused | 543.60 ± 0.4% | 1.32 | 1.00 | 1.80 | 8.72 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.80 ± 0.3% | 33.82 ± 0.4% | 1.35 ± 0.1% | 19.26 ± 0.2% | 3.44 ± 0.2% | differs | 5.76 ± 1.1% | 33.84 ± 0.5% | 1.00 | 1.00 | 1.75 | 9.82 |
| a UUID | 32895 | 28.39 ± 0.2% | 28.37 ± 0.3% | 1.13 ± 0.3% | 13.75 ± 0.1% | 3.51 ± 0.4% | 0.86 ± 0.1% | 4.69 ± 0.6% | 28.39 ± 0.2% | 1.00 | 1.00 | 2.07 | 8.08 |
| an IPv4 address | 33176 | 44.89 ± 0.3% | 44.96 ± 0.2% | 3.06 ± 0.1% | 28.59 ± 0.1% | 8.37 ± 0.6% | differs | 5.78 ± 0.4% | 45.01 ± 0.5% | 1.00 | 1.00 | 1.57 | 5.36 |
| a date and time | 32954 | 39.44 ± 0.4% | 39.58 ± 0.1% | 2.23 ± 0.2% | 21.09 ± 0.3% | 9.34 ± 0.2% | 1.56 ± 0.1% | 9.81 ± 0.5% | 39.54 ± 0.3% | 1.00 | 1.00 | 1.87 | 4.22 |
| a field path | 32606 | 37.75 ± 0.4% | 37.87 ± 0.1% | 1.52 ± 0.2% | 22.87 ± 0.2% | 4.32 ± 0.1% | differs | 3.83 ± 0.3% | 37.81 ± 0.4% | 1.00 | 1.00 | 1.65 | 8.74 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 13.70 ± 0.3% | 13.76 ± 0.1% | 13.76 ± 0.1% | 13.48 ± 0.0% | 6.60 ± 0.7% | 1.16 ± 0.2% | none | 13.73 ± 0.1% | 1.00 | 1.00 | 1.02 | 2.08 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 315.30 ± 0.3% | 315.32 ± 0.2% | 371.79 ± 0.1% | 111.37 ± 0.3% | 283.67 ± 2.1% | 597.10 ± 0.5% | 5197.27 ± 0.5% | 315.40 ± 0.2% | 1.00 | 1.00 | 2.83 | 1.11 |
| a UUID | 62 | 220.73 ± 0.5% | 220.88 ± 0.5% | 248.38 ± 0.2% | 56.24 ± 1.2% | 133.82 ± 1.2% | 238.06 ± 1.5% | 6327.15 ± 1.0% | 220.96 ± 0.2% | 1.00 | 1.00 | 3.92 | 1.65 |
| an IPv4 address | 29 | 542.23 ± 0.9% | 542.99 ± 0.7% | 735.62 ± 0.1% | 97.88 ± 0.4% | 179.46 ± 1.5% | 397.48 ± 0.2% | 10121.90 ± 0.4% | 541.53 ± 1.1% | 1.00 | 1.00 | 5.54 | 3.02 |
| a date and time | 56 | 344.20 ± 0.9% | 342.97 ± 0.8% | 414.26 ± 0.2% | 92.21 ± 0.8% | 185.90 ± 1.3% | 403.92 ± 0.3% | 7063.22 ± 0.3% | 344.78 ± 0.6% | 1.00 | 1.00 | 3.73 | 1.85 |
| a field path | 39 | 334.19 ± 0.4% | 333.99 ± 0.2% | 398.42 ± 0.1% | 102.62 ± 2.1% | 263.19 ± 2.2% | 665.56 ± 5.7% | 6696.00 ± 9.4% | 333.90 ± 0.3% | 1.00 | 1.00 | 3.26 | 1.27 |
| literal: a word | 7 | 740.67 ± 3.2% | 797.28 ± 1.1% | 1279.85 ± 0.9% | 624.81 ± 0.1% | 824.80 ± 6.1% | 1243.23 ± 0.9% | 33866.08 ± 0.2% | 741.26 ± 1.9% | 0.93 | 1.00 | 1.19 | 0.90 |
| literal: a word that is not there | 8 | 691.65 ± 2.6% | 751.09 ± 1.3% | 1173.82 ± 0.8% | 567.92 ± 0.1% | 788.67 ± 3.0% | 1165.71 ± 0.6% | 33492.37 ± 0.1% | 696.72 ± 1.3% | 0.92 | 0.99 | 1.22 | 0.88 |
| literal: one of four words | 26 | 290.64 ± 0.4% | 443.97 ± 0.6% | 562.93 ± 0.5% | 56.21 ± 0.4% | 316.49 ± 1.5% | 459.58 ± 0.5% | 21997.93 ± 1.5% | 291.69 ± 0.3% | 0.65 | 1.00 | 5.17 | 0.92 |
| literal: a word in any case | 11 | 559.85 ± 2.0% | 601.55 ± 0.7% | 848.03 ± 0.6% | 18.30 ± 1.3% | 869.25 ± 1.0% | refused | 29507.24 ± 0.4% | 558.89 ± 1.8% | 0.93 | 1.00 | 30.59 | 0.64 |
| literal: an href attribute | 12 | 387.64 ± 0.4% | 399.63 ± 0.1% | 495.84 ± 0.4% | 44.10 ± 0.6% | 634.49 ± 8.7% | 1037.51 ± 0.6% | 26284.26 ± 0.2% | 387.43 ± 0.5% | 0.97 | 1.00 | 8.79 | 0.61 |
| literal: a word, second text | 10 | 633.95 ± 1.1% | 688.26 ± 1.2% | 1028.66 ± 0.3% | 527.38 ± 0.3% | 688.64 ± 1.8% | 1055.14 ± 0.4% | 32711.61 ± 0.2% | 633.47 ± 1.2% | 0.92 | 1.00 | 1.20 | 0.92 |
| class: two capitalized words | 23 | 571.06 ± 0.8% | 604.21 ± 0.8% | 845.45 ± 0.3% | 127.99 ± 0.2% | 652.51 ± 5.5% | 1001.75 ± 0.5% | 8772.52 ± 0.6% | 570.89 ± 0.9% | 0.95 | 1.00 | 4.46 | 0.88 |
| class: a word that ends in ing | 9 | 704.55 ± 2.0% | 790.92 ± 0.8% | 1286.47 ± 0.1% | 169.81 ± 1.1% | 965.67 ± 1.8% | 1520.51 ± 0.2% | 21472.92 ± 0.6% | 707.89 ± 2.0% | 0.89 | 1.00 | 4.15 | 0.73 |
| class: a word in capitals | 16 | 688.06 ± 0.9% | 733.45 ± 0.8% | 1143.67 ± 0.1% | 174.98 ± 0.5% | 959.16 ± 1.4% | 1383.83 ± 0.7% | 11433.96 ± 0.1% | 688.09 ± 0.9% | 0.94 | 1.00 | 3.93 | 0.72 |
| class: a number | 6 | 877.78 ± 0.2% | 956.36 ± 0.4% | 1772.41 ± 0.1% | 47.56 ± 1.0% | 1772.28 ± 1.1% | 2516.12 ± 1.0% | 29839.12 ± 0.5% | 878.25 ± 0.2% | 0.92 | 1.00 | 18.46 | 0.50 |
| class: two capitalized words, second text | 23 | 571.27 ± 0.9% | 603.31 ± 0.7% | 845.50 ± 0.1% | 126.88 ± 1.3% | 652.39 ± 1.0% | 961.28 ± 0.4% | 8770.45 ± 0.2% | 571.26 ± 0.1% | 0.95 | 1.00 | 4.50 | 0.88 |
| other: a word between two words | 13 | 630.18 ± 1.2% | 653.77 ± 0.9% | 949.19 ± 0.1% | 168.73 ± 0.7% | 635.61 ± 1.4% | 1041.18 ± 0.9% | 19526.42 ± 0.4% | 630.05 ± 0.2% | 0.96 | 1.00 | 3.73 | 0.99 |
| other: a number before a unit, second text | 15 | 554.06 ± 0.9% | 611.17 ± 0.9% | 865.55 ± 0.5% | 45.37 ± 0.6% | 813.28 ± 1.2% | 1189.04 ± 0.2% | 20810.95 ± 2.7% | 553.97 ± 1.6% | 0.91 | 1.00 | 12.21 | 0.68 |
| other: a heading's start tag | 13 | 412.73 ± 0.2% | 419.77 ± 0.7% | 528.06 ± 0.2% | 42.50 ± 2.1% | 794.18 ± 1.6% | 1148.40 ± 1.1% | 23652.99 ± 1.1% | 412.86 ± 0.2% | 0.98 | 1.00 | 9.71 | 0.52 |
| other: a whole word | 11 | 649.84 ± 1.1% | 694.30 ± 1.0% | 1044.09 ± 0.0% | 150.52 ± 0.2% | 730.30 ± 2.3% | 1074.42 ± 0.7% | 32961.62 ± 0.3% | 653.67 ± 0.9% | 0.94 | 0.99 | 4.32 | 0.89 |
| other: a line's first word, second text | 17 | 667.75 ± 1.5% | 718.08 ± 1.0% | 1107.71 ± 0.9% | 165.10 ± 0.2% | 899.94 ± 4.8% | refused | refused | 670.55 ± 2.3% | 0.93 | 1.00 | 4.04 | 0.74 |
| other: fourteen octets before an x | 16 | 134.81 ± 0.4% | 184.80 ± 0.2% | 206.06 ± 0.2% | 16.15 ± 0.9% | 572.80 ± 2.1% | 532.06 ± 1.1% | 17399.47 ± 2.1% | 135.05 ± 0.5% | 0.73 | 1.00 | 8.34 | 0.24 |
| other: a Greek word | 8 | 646.07 ± 0.4% | 830.90 ± 0.4% | 1389.72 ± 0.2% | 53.58 ± 0.3% | 1775.54 ± 1.8% | 2221.34 ± 0.3% | refused | 645.74 ± 0.3% | 0.78 | 1.00 | 12.06 | 0.36 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22333.14 ± 0.1% | not timed | not timed | 17733.41 ± 0.2% | 3058.77 ± 32.6% | not timed | not timed | 22338.20 ± 0.2% | | 1.00 | 1.26 | 7.30 |
| 01-literal/sherlock-casei-en | 522 | 14028.13 ± 0.3% | not timed | not timed | 3611.24 ± 0.1% | 41.93 ± 0.1% | not timed | not timed | 14032.73 ± 0.1% | | 1.00 | 3.88 | 334.54 |
| 01-literal/sherlock-ru | 724 | 22352.96 ± 0.3% | not timed | not timed | 17962.53 ± 0.1% | 1932.60 ± 4.6% | not timed | not timed | 22354.22 ± 0.6% | | 1.00 | 1.24 | 11.57 |
| 01-literal/sherlock-casei-ru | 746 | 6185.46 ± 0.3% | not timed | not timed | 3387.87 ± 0.5% | 42.50 ± 0.1% | not timed | not timed | 6180.63 ± 0.3% | | 1.00 | 1.83 | 145.54 |
| 01-literal/sherlock-zh | 30 | 22946.99 ± 0.3% | not timed | not timed | 19842.40 ± 0.0% | 3052.14 ± 0.9% | not timed | not timed | 22954.74 ± 0.4% | | 1.00 | 1.16 | 7.52 |
| 02-literal-alternate/sherlock-en | 714 | 6893.27 ± 0.9% | not timed | not timed | 3801.09 ± 0.1% | 22.65 ± 0.9% | not timed | not timed | 6899.18 ± 0.1% | | 1.00 | 1.81 | 304.31 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2497.39 ± 13.4% | not timed | not timed | 795.88 ± 0.1% | 14.28 ± 0.2% | not timed | not timed | 2497.22 ± 4.8% | | 1.00 | 3.14 | 174.91 |
| 02-literal-alternate/sherlock-ru | 899 | 5811.17 ± 1.0% | not timed | not timed | 3188.25 ± 1.0% | 29.74 ± 16.0% | not timed | not timed | 5833.29 ± 0.3% | | 1.00 | 1.82 | 195.38 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2158.17 ± 6.1% | not timed | not timed | 1257.75 ± 0.9% | 11.94 ± 0.5% | not timed | not timed | 2205.70 ± 3.3% | | 0.98 | 1.72 | 180.71 |
| 02-literal-alternate/sherlock-zh | 207 | 7621.16 ± 0.1% | not timed | not timed | 3967.62 ± 0.0% | 42.02 ± 0.1% | not timed | not timed | 7625.14 ± 0.0% | | 1.00 | 1.92 | 181.39 |
| 03-date/ascii | 111817 | 140.76 ± 1.6% | not timed | not timed | 106.45 ± 0.2% | 0.30 ± 7.2% | not timed | not timed | 141.05 ± 1.5% | | 1.00 | 1.32 | 475.75 |
| 04-ruff-noqa/real | 84 | 544.98 ± 0.2% | not timed | not timed | 511.06 ± 0.3% | 23.97 ± 0.8% | not timed | not timed | 546.17 ± 0.1% | | 1.00 | 1.07 | 22.74 |
| 04-ruff-noqa/tweaked | 44 | 1038.55 ± 0.4% | not timed | not timed | 522.59 ± 0.1% | 454.58 ± 13.5% | not timed | not timed | 1040.68 ± 0.3% | | 1.00 | 1.99 | 2.28 |
| 05-lexer-veryl/single | 124800 | 6.72 ± 12.2% | not timed | not timed | 7.08 ± 2.0% | 0.30 ± 7.2% | not timed | not timed | 6.94 ± 1.1% | | 0.97 | 0.95 | 22.08 |
| 06-cloud-flare-redos/original | 107 | 471.29 ± 0.2% | not timed | not timed | 234.95 ± 0.0% | 29.27 ± 0.1% | not timed | not timed | 470.92 ± 0.1% | | 1.00 | 2.01 | 16.10 |
| 06-cloud-flare-redos/simplified-short | 102 | 472.15 ± 0.4% | not timed | not timed | 239.13 ± 0.0% | 31.27 ± 0.4% | not timed | not timed | 470.10 ± 0.5% | | 1.00 | 1.97 | 15.10 |
| 06-cloud-flare-redos/simplified-long | 10000 | 578.77 ± 0.3% | not timed | not timed | 267.08 ± 0.1% | 32.90 ± 0.1% | not timed | not timed | 578.81 ± 0.2% | | 1.00 | 2.17 | 17.59 |
| 07-unicode-character-data/parse-line | 558784 | 283.65 ± 1.2% | not timed | not timed | 206.77 ± 0.0% | 55.81 ± 4.6% | not timed | not timed | 284.71 ± 1.8% | | 1.00 | 1.37 | 5.08 |
| 08-words/all-english | 56691 | 142.08 ± 1.2% | not timed | not timed | 86.60 ± 0.7% | 17.83 ± 4.0% | not timed | not timed | 142.56 ± 0.9% | | 1.00 | 1.64 | 7.97 |
| 08-words/long-english | 839 | 638.28 ± 0.2% | not timed | not timed | 577.52 ± 0.2% | 42.29 ± 0.4% | not timed | not timed | 639.47 ± 0.1% | | 1.00 | 1.11 | 15.09 |
| 09-aws-keys/full | 0 | 1084.92 ± 0.3% | not timed | not timed | 555.80 ± 0.3% | 76.42 ± 3.4% | not timed | not timed | 1085.75 ± 0.2% | | 1.00 | 1.95 | 14.20 |
| 09-aws-keys/quick | 0 | 1255.20 ± 0.5% | not timed | not timed | 1086.38 ± 0.1% | 522.02 ± 3.1% | not timed | not timed | 1256.45 ± 0.4% | | 1.00 | 1.16 | 2.40 |
| 10-bounded-repeat/letters-en | 1833 | 688.45 ± 4.1% | not timed | not timed | 500.87 ± 5.0% | 27.01 ± 0.9% | not timed | not timed | 688.31 ± 1.7% | | 1.00 | 1.37 | 25.49 |
| 10-bounded-repeat/letters-ru | 3475 | 567.06 ± 2.9% | not timed | not timed | 528.99 ± 8.8% | 28.64 ± 16.2% | not timed | not timed | 570.39 ± 2.0% | | 0.99 | 1.07 | 19.80 |
| 10-bounded-repeat/context | 53 | 135.95 ± 2.6% | not timed | not timed | 80.38 ± 0.3% | 26.56 ± 0.5% | not timed | not timed | 135.98 ± 3.1% | | 1.00 | 1.69 | 5.12 |
| 10-bounded-repeat/capitals | 11 | 653.62 ± 7.7% | not timed | not timed | 596.66 ± 0.2% | 46.50 ± 0.2% | not timed | not timed | 656.78 ± 7.5% | | 1.00 | 1.10 | 14.06 |
| 11-unstructured-to-json/extract | 600 | 114.43 ± 0.6% | not timed | not timed | 87.03 ± 0.1% | 58.90 ± 1.1% | not timed | not timed | 114.68 ± 0.6% | | 1.00 | 1.31 | 1.94 |
| 12-dictionary/single | 1 | 582.74 ± 1.8% | not timed | not timed | 544.15 ± 0.1% | 0.59 ± 0.4% | not timed | not timed | 583.94 ± 1.3% | | 1.00 | 1.07 | 990.92 |
| 14-quadratic/1x | 100 | 33.16 ± 0.6% | not timed | not timed | 12.37 ± 0.0% | 1.17 ± 1.2% | not timed | not timed | 33.06 ± 0.8% | | 1.00 | 2.68 | 28.30 |
| 14-quadratic/2x | 200 | 30.45 ± 1.2% | not timed | not timed | 6.14 ± 0.2% | 0.64 ± 0.5% | not timed | not timed | 30.36 ± 0.6% | | 1.00 | 4.96 | 47.77 |
| 14-quadratic/10x | 1000 | 17.65 ± 0.3% | not timed | not timed | 1.21 ± 0.1% | 0.14 ± 1.5% | not timed | not timed | 17.62 ± 0.3% | | 1.00 | 14.58 | 130.22 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.41 ± 1.0% | not timed | not timed | 0.39 ± 0.6% | 0.71 ± 3.7% | not timed | not timed | 1.41 ± 1.3% | | 1.00 | 3.60 | 1.99 |
| 04-ruff-noqa/compile-real | 1 | 137.30 ± 0.9% | not timed | not timed | 16.00 ± 0.5% | 181.81 ± 0.6% | not timed | not timed | 137.05 ± 1.6% | | 1.00 | 8.58 | 0.76 |
| 05-lexer-veryl/compile-single | 1 | 17.74 ± 0.4% | not timed | not timed | 3.10 ± 0.7% | 8.43 ± 4.5% | not timed | not timed | 17.70 ± 0.3% | | 1.00 | 5.71 | 2.10 |
| 07-unicode-character-data/compile | 1 | 148.75 ± 0.3% | not timed | not timed | 32.31 ± 0.5% | 48.83 ± 0.9% | not timed | not timed | 148.48 ± 0.3% | | 1.00 | 4.60 | 3.05 |
| 09-aws-keys/compile-full | 1 | 71.51 ± 0.5% | not timed | not timed | 9.60 ± 0.6% | 31.14 ± 0.9% | not timed | not timed | 71.37 ± 0.5% | | 1.00 | 7.45 | 2.30 |
| 09-aws-keys/compile-quick | 1 | 242.54 ± 0.3% | not timed | not timed | 57.07 ± 0.3% | 175.42 ± 1.5% | not timed | not timed | 241.98 ± 0.1% | | 1.00 | 4.25 | 1.38 |
| 10-bounded-repeat/compile-context | 1 | 92.35 ± 0.5% | not timed | not timed | 12.58 ± 0.2% | 21.00 ± 1.9% | not timed | not timed | 92.64 ± 0.4% | | 1.00 | 7.34 | 4.40 |
| 10-bounded-repeat/compile-capitals | 1 | 108.09 ± 0.6% | not timed | not timed | 9.17 ± 0.4% | 30.70 ± 1.3% | not timed | not timed | 107.83 ± 1.8% | | 1.00 | 11.79 | 3.52 |
| 11-unstructured-to-json/compile | 1 | 227.60 ± 0.9% | not timed | not timed | 51.75 ± 0.1% | 91.29 ± 24.4% | not timed | not timed | 227.29 ± 0.9% | | 1.00 | 4.40 | 2.49 |
| 12-dictionary/compile-single | 1 | 0.39 ± 3.8% | not timed | not timed | 0.08 ± 8.2% | 0.12 ± 26.9% | not timed | not timed | 0.40 ± 2.3% | | 1.00 | 5.12 | 3.39 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.85 ± 1.2% | not timed | not timed | 7.86 ± 1.1% | 0.80 ± 17.0% | not timed | not timed | 9.84 ± 1.2% | | 1.00 | 1.25 | 12.39 |
| dictionary/search/english-10 | 690 | 468.21 ± 6.5% | not timed | not timed | 195.43 ± 1.6% | 0.01 ± 0.2% | not timed | not timed | 467.99 ± 6.7% | | 1.00 | 2.40 | 42708.85 |
| dictionary/search/english-15 | 15 | 586.47 ± 1.8% | not timed | not timed | 545.53 ± 0.5% | 0.55 ± 0.2% | not timed | not timed | 586.78 ± 1.3% | | 1.00 | 1.08 | 1070.15 |
| folly/awyer-inn-busted | 1 | 32962.29 ± 0.2% | not timed | not timed | 149.02 ± 0.1% | 58.53 ± 0.3% | not timed | not timed | 32952.16 ± 0.3% | | 1.00 | 221.19 | 563.15 |
| folly/literal-never-match-rare | 0 | 24323.71 ± 1.6% | not timed | not timed | 20324.65 ± 0.6% | 38636.21 ± 0.5% | not timed | not timed | 24411.68 ± 0.8% | | 1.00 | 1.20 | 0.63 |
| folly/literal-never-match-frequent | 0 | 15288.34 ± 8.4% | not timed | not timed | 20318.36 ± 0.2% | 2039.38 ± 0.3% | not timed | not timed | 15282.88 ± 7.0% | | 1.00 | 0.75 | 7.50 |
| folly/literal-never-match-tricksy | 1 | 11217.87 ± 0.2% | not timed | not timed | 5873.09 ± 0.3% | 2903.17 ± 0.4% | not timed | not timed | 11225.67 ± 0.1% | | 1.00 | 1.91 | 3.86 |
| grep/every-line | 239963 | 1496.36 ± 0.6% | not timed | not timed | 1058.73 ± 0.1% | 426.97 ± 15.1% | not timed | not timed | 1501.00 ± 2.7% | | 1.00 | 1.41 | 3.50 |
| grep/long-words-ascii | 5073 | 584.85 ± 0.2% | not timed | not timed | 497.22 ± 0.4% | 59.71 ± 7.0% | not timed | not timed | 584.81 ± 0.3% | | 1.00 | 1.18 | 9.79 |
| imported/leipzig/twain | 811 | 22561.64 ± 1.4% | not timed | not timed | 19786.73 ± 0.3% | 12462.29 ± 9.8% | not timed | not timed | 22575.62 ± 0.8% | | 1.00 | 1.14 | 1.81 |
| imported/leipzig/twain-insensitive | 965 | 9761.93 ± 6.9% | not timed | not timed | 3947.12 ± 1.0% | 52.27 ± 0.3% | not timed | not timed | 10193.73 ± 5.2% | | 0.96 | 2.47 | 186.74 |
| imported/leipzig/shing | 1540 | 17126.31 ± 4.5% | not timed | not timed | 14411.38 ± 0.8% | 44.51 ± 0.1% | not timed | not timed | 17524.59 ± 6.7% | | 0.98 | 1.19 | 384.79 |
| imported/leipzig/huck-saw | 262 | 7655.86 ± 4.7% | not timed | not timed | 5228.44 ± 0.9% | 43.20 ± 0.2% | not timed | not timed | 7939.04 ± 4.6% | | 0.96 | 1.46 | 177.23 |
| imported/leipzig/word-ending-nn | 262 | 618.36 ± 0.8% | not timed | not timed | 591.65 ± 1.2% | 33.63 ± 0.1% | not timed | not timed | 618.70 ± 1.2% | | 1.00 | 1.05 | 18.39 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11427.92 ± 1.6% | not timed | not timed | 4669.16 ± 0.4% | 14.36 ± 0.1% | not timed | not timed | 11546.56 ± 1.6% | | 0.99 | 2.45 | 795.98 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7265.52 ± 5.7% | not timed | not timed | 5079.54 ± 1.4% | 22.83 ± 5.9% | not timed | not timed | 7502.78 ± 5.9% | | 0.97 | 1.43 | 318.20 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 3957.18 ± 2.8% | not timed | not timed | 505.71 ± 1.5% | 14.22 ± 0.1% | not timed | not timed | 3962.59 ± 3.6% | | 1.00 | 7.83 | 278.33 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 6890.50 ± 5.1% | not timed | not timed | 591.66 ± 0.4% | 14.71 ± 0.1% | not timed | not timed | 6898.86 ± 5.0% | | 1.00 | 11.65 | 468.41 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6673.96 ± 7.2% | not timed | not timed | 592.11 ± 1.1% | 12.32 ± 0.8% | not timed | not timed | 6678.98 ± 5.5% | | 1.00 | 11.27 | 541.61 |
| imported/leipzig/tom-river | 2 | 6212.56 ± 2.0% | not timed | not timed | 4801.75 ± 2.4% | 41.80 ± 0.0% | not timed | not timed | 6321.23 ± 4.8% | | 0.98 | 1.29 | 148.62 |
| imported/leipzig/ing | 78424 | 604.73 ± 0.5% | not timed | not timed | 547.92 ± 0.5% | 35.65 ± 4.1% | not timed | not timed | 602.88 ± 1.2% | | 1.00 | 1.10 | 16.96 |
| imported/leipzig/ing-whitespace | 55248 | 1949.21 ± 0.6% | not timed | not timed | 2212.05 ± 0.7% | 27.02 ± 3.4% | not timed | not timed | 1966.25 ± 0.5% | | 0.99 | 0.88 | 72.14 |
| imported/leipzig/awyer-inn | 209 | 5919.03 ± 3.5% | not timed | not timed | 3919.68 ± 1.1% | 29.81 ± 0.1% | not timed | not timed | 6009.44 ± 4.1% | | 0.98 | 1.51 | 198.54 |
| imported/leipzig/quotes-bounded | 8886 | 2468.43 ± 2.0% | not timed | not timed | 3011.06 ± 1.7% | 48.96 ± 0.2% | not timed | not timed | 2482.09 ± 0.9% | | 0.99 | 0.82 | 50.42 |
| imported/leipzig/non-ascii-alternate | 2 | 11693.09 ± 5.5% | not timed | not timed | 5206.45 ± 1.0% | 65.52 ± 0.5% | not timed | not timed | 12012.42 ± 4.7% | | 0.97 | 2.25 | 178.48 |
| imported/leipzig/math-symbols | 69 | 2623.29 ± 0.8% | not timed | not timed | 593.78 ± 1.9% | 46.74 ± 0.3% | not timed | not timed | 2633.47 ± 1.9% | | 1.00 | 4.42 | 56.12 |
| imported/leipzig/bounded-strings-ending-z | 0 | 616.28 ± 0.4% | not timed | not timed | 593.66 ± 0.6% | 30.86 ± 0.1% | not timed | not timed | 616.32 ± 0.6% | | 1.00 | 1.04 | 19.97 |
| imported/lh3lh3-reb/uri | 17549 | 1198.29 ± 0.7% | not timed | not timed | 1203.14 ± 0.3% | 35.48 ± 2.3% | not timed | not timed | 1199.67 ± 0.4% | | 1.00 | 1.00 | 33.78 |
| imported/lh3lh3-reb/email | 15057 | 1593.69 ± 0.9% | not timed | not timed | 1253.90 ± 0.3% | 39.61 ± 2.5% | not timed | not timed | 1597.65 ± 0.9% | | 1.00 | 1.27 | 40.23 |
| imported/lh3lh3-reb/date | 668 | 1312.63 ± 0.7% | not timed | not timed | 1117.20 ± 0.1% | 61.33 ± 4.0% | not timed | not timed | 1315.15 ± 0.5% | | 1.00 | 1.17 | 21.40 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 763.77 ± 0.2% | not timed | not timed | 441.98 ± 0.1% | 19.86 ± 1.3% | not timed | not timed | 762.43 ± 0.2% | | 1.00 | 1.73 | 38.47 |
| imported/mariomka/email | 92 | 31483.67 ± 4.1% | not timed | not timed | 33046.23 ± 1.3% | 42.27 ± 0.1% | not timed | not timed | 31896.35 ± 2.7% | | 0.99 | 0.95 | 744.87 |
| imported/mariomka/uri | 5301 | 6144.89 ± 14.0% | not timed | not timed | 6414.86 ± 1.6% | 42.65 ± 0.3% | not timed | not timed | 6151.50 ± 8.4% | | 1.00 | 0.96 | 144.09 |
| imported/mariomka/ip | 5 | 2884.88 ± 3.2% | not timed | not timed | 2991.77 ± 0.3% | 27.66 ± 0.9% | not timed | not timed | 2895.15 ± 5.9% | | 1.00 | 0.96 | 104.31 |
| imported/rsc/no-exponential | 0 | 825.06 ± 0.3% | not timed | not timed | 354.68 ± 0.2% | 29.55 ± 1.1% | not timed | not timed | 828.71 ± 0.1% | | 1.00 | 2.33 | 27.92 |
| imported/rsc/literal | 1 | 3018.23 ± 2.1% | not timed | not timed | 1712.94 ± 0.2% | 258.88 ± 15.6% | not timed | not timed | 3013.39 ± 4.4% | | 1.00 | 1.76 | 11.66 |
| imported/rsc/not-literal | 2 | 1171.06 ± 1.8% | not timed | not timed | 955.94 ± 0.3% | 59.10 ± 10.7% | not timed | not timed | 1165.46 ± 1.0% | | 1.00 | 1.23 | 19.82 |
| imported/rsc/match-class | 1 | 2286.08 ± 1.6% | not timed | not timed | 2136.09 ± 0.2% | 77.41 ± 7.8% | not timed | not timed | 2300.45 ± 1.4% | | 0.99 | 1.07 | 29.53 |
| imported/rsc/match-class-in-range | 1 | 2293.45 ± 1.3% | not timed | not timed | 2692.26 ± 0.1% | 78.97 ± 7.9% | not timed | not timed | 2301.45 ± 0.2% | | 1.00 | 0.85 | 29.04 |
| imported/rsc/match-class-unicode | 1 | 596.15 ± 0.3% | not timed | not timed | 513.30 ± 0.1% | 87.92 ± 0.1% | not timed | not timed | 596.95 ± 0.3% | | 1.00 | 1.16 | 6.78 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1866.01 ± 0.2% | not timed | not timed | 1008.91 ± 0.1% | 310.69 ± 0.5% | not timed | not timed | 1870.08 ± 0.3% | | 1.00 | 1.85 | 6.01 |
| imported/rsc/anchored-literal-long-non-match | 0 | 28079.69 ± 0.2% | not timed | not timed | 15091.85 ± 0.2% | 4660.49 ± 1.2% | not timed | not timed | 28140.66 ± 0.1% | | 1.00 | 1.86 | 6.03 |
| imported/rsc/anchored-literal-short-match | 4 | 931.54 ± 13.6% | not timed | not timed | 507.37 ± 0.1% | 105.94 ± 6.4% | not timed | not timed | 946.61 ± 6.8% | | 0.98 | 1.84 | 8.79 |
| imported/rsc/anchored-literal-long-match | 4 | 13784.20 ± 2.7% | not timed | not timed | 7606.72 ± 0.1% | 1589.61 ± 3.5% | not timed | not timed | 14252.49 ± 2.6% | | 0.97 | 1.81 | 8.67 |
| imported/rsc/one-pass-short | 17 | 518.84 ± 7.2% | not timed | not timed | 229.86 ± 0.1% | 41.43 ± 17.5% | not timed | not timed | 525.63 ± 0.1% | | 0.99 | 2.26 | 12.52 |
| imported/rsc/one-pass-short-not | 17 | 311.67 ± 2.1% | not timed | not timed | 250.62 ± 0.2% | 40.23 ± 15.8% | not timed | not timed | 312.24 ± 8.7% | | 1.00 | 1.24 | 7.75 |
| imported/rsc/one-pass-long-prefix | 26 | 479.67 ± 2.0% | not timed | not timed | 289.21 ± 0.2% | 130.05 ± 12.9% | not timed | not timed | 484.96 ± 7.1% | | 0.99 | 1.66 | 3.69 |
| imported/rsc/one-pass-long-prefix-not | 26 | 480.44 ± 1.9% | not timed | not timed | 289.53 ± 0.2% | 88.13 ± 12.3% | not timed | not timed | 465.23 ± 1.8% | | 1.03 | 1.66 | 5.45 |
| imported/rsc/long-needle1 | 31 | 24560.94 ± 0.1% | not timed | not timed | 20303.70 ± 0.1% | 5.12 ± 0.6% | not timed | not timed | 24558.46 ± 0.2% | | 1.00 | 1.21 | 4797.99 |
| imported/rsc/long-needle2 | 31 | 24580.90 ± 0.1% | not timed | not timed | 297.52 ± 0.2% | 5.13 ± 0.4% | not timed | not timed | 24587.21 ± 0.0% | | 1.00 | 82.62 | 4795.55 |
| imported/rsc/easy0-32 | 26 | 1792.74 ± 2.4% | not timed | not timed | 1795.00 ± 0.3% | 180.14 ± 12.3% | not timed | not timed | 1798.88 ± 1.4% | | 1.00 | 1.00 | 9.95 |
| imported/rsc/easy0-1k | 26 | 15841.57 ± 1.8% | not timed | not timed | 13481.55 ± 0.1% | 2739.47 ± 15.5% | not timed | not timed | 15910.50 ± 1.3% | | 1.00 | 1.18 | 5.78 |
| imported/rsc/easy0-32k | 26 | 24328.75 ± 1.2% | not timed | not timed | 20104.47 ± 0.1% | 21917.07 ± 15.1% | not timed | not timed | 24327.73 ± 0.1% | | 1.00 | 1.21 | 1.11 |
| imported/rsc/easy0-1mb | 26 | 24740.33 ± 0.4% | not timed | not timed | 20411.77 ± 0.0% | 39489.57 ± 0.0% | not timed | not timed | 24739.67 ± 0.0% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 895.86 ± 0.8% | not timed | not timed | 687.56 ± 0.1% | 174.89 ± 11.8% | not timed | not timed | 893.82 ± 1.8% | | 1.00 | 1.30 | 5.12 |
| imported/rsc/easy1-1k | 19 | 18332.33 ± 6.8% | not timed | not timed | 14071.82 ± 0.1% | 2969.92 ± 7.3% | not timed | not timed | 18307.19 ± 3.4% | | 1.00 | 1.30 | 6.17 |
| imported/rsc/easy1-32k | 19 | 579579.86 ± 3.1% | not timed | not timed | 439005.53 ± 0.0% | 23280.07 ± 16.3% | not timed | not timed | 574093.36 ± 1.3% | | 1.01 | 1.32 | 24.90 |
| imported/rsc/easy1-1mb | 19 | 18452932.63 ± 0.1% | not timed | not timed | 14096118.76 ± 0.0% | 39627.71 ± 0.1% | not timed | not timed | 18362497.78 ± 0.2% | | 1.00 | 1.31 | 465.66 |
| imported/rsc/medium-32 | 27 | 813.21 ± 5.4% | not timed | not timed | 670.39 ± 0.2% | 88.87 ± 6.7% | not timed | not timed | 813.01 ± 0.4% | | 1.00 | 1.21 | 9.15 |
| imported/rsc/medium-1k | 27 | 14517.53 ± 0.2% | not timed | not timed | 12034.50 ± 0.1% | 87.24 ± 0.4% | not timed | not timed | 14511.79 ± 0.3% | | 1.00 | 1.21 | 166.41 |
| imported/rsc/medium-32k | 27 | 453778.01 ± 0.3% | not timed | not timed | 375012.45 ± 0.0% | 64.28 ± 0.1% | not timed | not timed | 452254.80 ± 0.4% | | 1.00 | 1.21 | 7059.37 |
| imported/rsc/medium-1mb | 27 | 14509049.87 ± 0.3% | not timed | not timed | 11841352.16 ± 0.2% | 64.41 ± 0.2% | not timed | not timed | 14509794.28 ± 0.8% | | 1.00 | 1.23 | 225266.46 |
| imported/rsc/hard-32 | 58 | 436.67 ± 0.5% | not timed | not timed | 407.01 ± 0.1% | 62.95 ± 8.7% | not timed | not timed | 435.25 ± 1.9% | | 1.00 | 1.07 | 6.94 |
| imported/rsc/hard-1k | 27 | 14174.75 ± 2.2% | not timed | not timed | 12101.65 ± 0.0% | 50.24 ± 0.2% | not timed | not timed | 14059.64 ± 0.4% | | 1.01 | 1.17 | 282.16 |
| imported/rsc/hard-32k | 27 | 441115.15 ± 0.2% | not timed | not timed | 376571.31 ± 0.1% | 39.19 ± 1.9% | not timed | not timed | 437203.67 ± 0.4% | | 1.01 | 1.17 | 11254.63 |
| imported/rsc/hard-1mb | 51 | 8704218.75 ± 0.1% | not timed | not timed | 8035567.20 ± 0.1% | 39.26 ± 0.3% | not timed | not timed | 8561948.21 ± 0.2% | | 1.02 | 1.08 | 221715.50 |
| imported/rsc/reallyhard0-32 | 58 | 296.07 ± 2.2% | not timed | not timed | 255.46 ± 0.1% | 62.86 ± 8.0% | not timed | not timed | 295.31 ± 0.1% | | 1.00 | 1.16 | 4.71 |
| imported/rsc/reallyhard0-1k | 27 | 614.37 ± 0.3% | not timed | not timed | 571.71 ± 0.2% | 51.55 ± 0.2% | not timed | not timed | 607.18 ± 0.3% | | 1.01 | 1.07 | 11.92 |
| imported/rsc/reallyhard0-32k | 27 | 625.54 ± 0.2% | not timed | not timed | 586.76 ± 0.1% | 39.23 ± 0.2% | not timed | not timed | 610.47 ± 0.5% | | 1.02 | 1.07 | 15.95 |
| imported/rsc/reallyhard0-1mb | 51 | 624.28 ± 0.2% | not timed | not timed | 597.17 ± 1.1% | 39.23 ± 0.1% | not timed | not timed | 614.24 ± 0.1% | | 1.02 | 1.05 | 15.91 |
| imported/rsc/reallyreallyhard0-32 | 47 | 334.44 ± 1.7% | not timed | not timed | 214.45 ± 1.6% | 79.30 ± 11.2% | not timed | not timed | 336.75 ± 2.0% | | 0.99 | 1.56 | 4.22 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8028.73 ± 0.2% | not timed | not timed | 6729.56 ± 0.0% | 43.68 ± 0.1% | not timed | not timed | 8043.10 ± 0.4% | | 1.00 | 1.19 | 183.79 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23224.06 ± 0.1% | not timed | not timed | 19216.48 ± 0.1% | 33.42 ± 0.1% | not timed | not timed | 23229.83 ± 0.0% | | 1.00 | 1.21 | 695.02 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24659.82 ± 0.0% | not timed | not timed | 20332.81 ± 0.0% | 33.45 ± 0.1% | not timed | not timed | 24663.96 ± 0.0% | | 1.00 | 1.21 | 737.21 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 327.19 ± 3.4% | not timed | not timed | 239.44 ± 0.2% | 78.96 ± 7.2% | not timed | not timed | 330.91 ± 1.5% | | 0.99 | 1.37 | 4.14 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6925.70 ± 0.1% | not timed | not timed | 7218.65 ± 0.1% | 43.92 ± 0.1% | not timed | not timed | 6920.38 ± 0.1% | | 1.00 | 0.96 | 157.68 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22883.91 ± 0.1% | not timed | not timed | 19247.50 ± 0.0% | 33.48 ± 0.1% | not timed | not timed | 22879.30 ± 0.0% | | 1.00 | 1.19 | 683.51 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24620.76 ± 0.0% | not timed | not timed | 20325.97 ± 0.0% | 33.51 ± 0.1% | not timed | not timed | 24618.32 ± 0.1% | | 1.00 | 1.21 | 734.79 |
| imported/sherlock/name-sherlock | 776 | 21946.27 ± 4.4% | not timed | not timed | 19086.54 ± 0.1% | 11558.17 ± 22.1% | not timed | not timed | 22287.89 ± 2.1% | | 0.98 | 1.15 | 1.90 |
| imported/sherlock/name-holmes | 2766 | 16025.46 ± 1.3% | not timed | not timed | 16430.51 ± 0.8% | 3872.42 ± 3.8% | not timed | not timed | 16198.14 ± 1.3% | | 0.99 | 0.98 | 4.14 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22425.19 ± 1.7% | not timed | not timed | 19142.73 ± 0.1% | 10238.02 ± 29.1% | not timed | not timed | 22428.25 ± 1.9% | | 1.00 | 1.17 | 2.19 |
| imported/sherlock/name-sherlock-casei | 816 | 15137.29 ± 0.0% | not timed | not timed | 3866.70 ± 0.2% | 42.03 ± 0.1% | not timed | not timed | 15137.26 ± 0.1% | | 1.00 | 3.91 | 360.13 |
| imported/sherlock/name-holmes-casei | 2802 | 10639.31 ± 0.2% | not timed | not timed | 3310.27 ± 0.1% | 52.41 ± 0.6% | not timed | not timed | 10637.44 ± 0.3% | | 1.00 | 3.21 | 202.99 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12905.93 ± 0.0% | not timed | not timed | 3832.37 ± 0.0% | 42.02 ± 0.0% | not timed | not timed | 12906.59 ± 0.0% | | 1.00 | 3.37 | 307.13 |
| imported/sherlock/name-whitespace | 1461 | 18073.89 ± 7.3% | not timed | not timed | 15981.09 ± 0.1% | 9542.90 ± 28.3% | not timed | not timed | 18068.82 ± 1.7% | | 1.00 | 1.13 | 1.89 |
| imported/sherlock/name-alt1 | 1142 | 11424.36 ± 2.7% | not timed | not timed | 19785.12 ± 0.1% | 5701.26 ± 17.0% | not timed | not timed | 11425.59 ± 0.4% | | 1.00 | 0.58 | 2.00 |
| imported/sherlock/name-alt2 | 3542 | 9674.87 ± 0.6% | not timed | not timed | 3695.87 ± 0.1% | 42.57 ± 0.1% | not timed | not timed | 9676.98 ± 0.2% | | 1.00 | 2.62 | 227.28 |
| imported/sherlock/name-alt3 | 4507 | 6483.89 ± 0.8% | not timed | not timed | 3595.33 ± 0.1% | 13.41 ± 0.1% | not timed | not timed | 6487.47 ± 0.3% | | 1.00 | 1.80 | 483.54 |
| imported/sherlock/name-alt3-casei | 4593 | 2039.90 ± 10.5% | not timed | not timed | 333.56 ± 0.5% | 8.55 ± 17.4% | not timed | not timed | 1991.31 ± 7.5% | | 1.02 | 6.12 | 238.58 |
| imported/sherlock/name-alt4 | 3686 | 7304.36 ± 0.2% | not timed | not timed | 3923.18 ± 0.1% | 40.94 ± 5.2% | not timed | not timed | 7300.89 ± 0.2% | | 1.00 | 1.86 | 178.41 |
| imported/sherlock/name-alt4-casei | 4254 | 4082.24 ± 3.2% | not timed | not timed | 2873.85 ± 0.5% | 25.23 ± 0.1% | not timed | not timed | 4089.71 ± 2.0% | | 1.00 | 1.42 | 161.82 |
| imported/sherlock/name-alt5 | 4028 | 6792.70 ± 0.1% | not timed | not timed | 3656.89 ± 0.1% | 29.80 ± 0.1% | not timed | not timed | 6793.95 ± 0.1% | | 1.00 | 1.86 | 227.97 |
| imported/sherlock/name-alt5-casei | 4104 | 5023.92 ± 1.6% | not timed | not timed | 2412.82 ± 0.3% | 18.31 ± 0.1% | not timed | not timed | 5029.41 ± 0.6% | | 1.00 | 2.08 | 274.44 |
| imported/sherlock/no-match-uncommon | 0 | 24727.38 ± 0.1% | not timed | not timed | 20398.09 ± 0.0% | 36130.65 ± 0.0% | not timed | not timed | 24728.01 ± 0.0% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23299.80 ± 0.1% | not timed | not timed | 20398.48 ± 0.0% | 1218.46 ± 1.4% | not timed | not timed | 23302.68 ± 0.1% | | 1.00 | 1.14 | 19.12 |
| imported/sherlock/no-match-really-common | 0 | 18803.76 ± 0.1% | not timed | not timed | 20210.82 ± 4.6% | 1223.24 ± 0.4% | not timed | not timed | 18803.91 ± 0.1% | | 1.00 | 0.93 | 15.37 |
| imported/sherlock/the-lower | 21654 | 2321.68 ± 3.9% | not timed | not timed | 2922.41 ± 3.2% | 282.15 ± 21.8% | not timed | not timed | 2358.51 ± 1.4% | | 0.98 | 0.79 | 8.23 |
| imported/sherlock/the-upper | 2223 | 13429.43 ± 1.1% | not timed | not timed | 15224.68 ± 0.5% | 3078.01 ± 15.5% | not timed | not timed | 13463.36 ± 0.8% | | 1.00 | 0.88 | 4.36 |
| imported/sherlock/the-casei | 23961 | 2008.43 ± 4.4% | not timed | not timed | 1370.57 ± 1.5% | 48.07 ± 40.5% | not timed | not timed | 2035.09 ± 4.8% | | 0.99 | 1.47 | 41.78 |
| imported/sherlock/everything-greedy | 581881 | 312.55 ± 0.7% | not timed | not timed | 188.83 ± 0.1% | 39.65 ± 41.1% | not timed | not timed | 312.76 ± 8.1% | | 1.00 | 1.66 | 7.88 |
| imported/sherlock/everything-greedy-nl | 594933 | 508.75 ± 0.1% | not timed | not timed | 241.43 ± 0.2% | 42.78 ± 1.1% | not timed | not timed | 508.51 ± 0.1% | | 1.00 | 2.11 | 11.89 |
| imported/sherlock/letters | 447175 | 65.48 ± 6.9% | not timed | not timed | 36.64 ± 0.1% | 6.39 ± 2.3% | not timed | not timed | 65.62 ± 8.9% | | 1.00 | 1.79 | 10.25 |
| imported/sherlock/letters-upper | 14180 | 470.14 ± 1.6% | not timed | not timed | 366.78 ± 0.4% | 32.52 ± 21.8% | not timed | not timed | 475.39 ± 1.5% | | 0.99 | 1.28 | 14.46 |
| imported/sherlock/letters-lower | 432995 | 66.26 ± 0.9% | not timed | not timed | 34.34 ± 0.2% | 7.19 ± 51.7% | not timed | not timed | 66.25 ± 0.5% | | 1.00 | 1.93 | 9.21 |
| imported/sherlock/words | 447639 | 109.15 ± 1.2% | not timed | not timed | 87.88 ± 0.1% | 17.61 ± 15.1% | not timed | not timed | 109.79 ± 0.5% | | 0.99 | 1.24 | 6.20 |
| imported/sherlock/before-holmes | 4073 | 11939.98 ± 0.1% | not timed | not timed | 10813.54 ± 1.0% | 31.07 ± 0.4% | not timed | not timed | 11951.27 ± 0.2% | | 1.00 | 1.10 | 384.29 |
| imported/sherlock/before-after-holmes | 2593 | 12044.41 ± 0.2% | not timed | not timed | 11893.68 ± 0.2% | 31.10 ± 0.2% | not timed | not timed | 12048.30 ± 0.3% | | 1.00 | 1.01 | 387.26 |
| imported/sherlock/holmes-cochar-watson | 150 | 5962.71 ± 0.5% | not timed | not timed | 3484.31 ± 0.1% | 42.52 ± 3.1% | not timed | not timed | 5961.84 ± 0.3% | | 1.00 | 1.71 | 140.24 |
| imported/sherlock/holmes-coword-watson | 14309 | 1155.04 ± 0.3% | not timed | not timed | 1111.98 ± 0.8% | 9.04 ± 0.7% | not timed | not timed | 1157.03 ± 0.1% | | 1.00 | 1.04 | 127.73 |
| imported/sherlock/quotes | 14437 | 1770.54 ± 5.0% | not timed | not timed | 1889.70 ± 1.2% | 45.37 ± 0.0% | not timed | not timed | 1793.54 ± 2.6% | | 0.99 | 0.94 | 39.02 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20214.26 ± 0.1% | not timed | not timed | 17296.24 ± 0.0% | 50.73 ± 0.2% | not timed | not timed | 20205.85 ± 0.2% | | 1.00 | 1.17 | 398.45 |
| imported/sherlock/word-ending-n | 35297 | 503.15 ± 2.4% | not timed | not timed | 405.80 ± 1.0% | 31.97 ± 34.3% | not timed | not timed | 507.00 ± 2.8% | | 0.99 | 1.24 | 15.74 |
| imported/sherlock/repeated-class-negation | 2130 | 15792.97 ± 0.8% | not timed | not timed | 14102.43 ± 0.3% | 14.51 ± 0.2% | not timed | not timed | 15809.89 ± 0.2% | | 1.00 | 1.12 | 1088.51 |
| imported/sherlock/ing-suffix | 20547 | 579.95 ± 1.3% | not timed | not timed | 504.92 ± 0.8% | 36.77 ± 40.6% | not timed | not timed | 582.35 ± 0.5% | | 1.00 | 1.15 | 15.77 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1886.47 ± 3.4% | not timed | not timed | 3165.07 ± 0.4% | 26.82 ± 1.0% | not timed | not timed | 1908.69 ± 2.1% | | 0.99 | 0.60 | 70.34 |
| opt/accelerate/whole-line | 239963 | 535.00 ± 0.4% | not timed | not timed | 408.16 ± 0.3% | 103.91 ± 15.5% | not timed | not timed | 535.01 ± 0.4% | | 1.00 | 1.31 | 5.15 |
| opt/accelerate/non-dna | 16745 | 423.01 ± 5.4% | not timed | not timed | 409.00 ± 0.0% | 40.13 ± 16.9% | not timed | not timed | 424.82 ± 0.1% | | 1.00 | 1.03 | 10.54 |
| opt/backtrack/words-english | 40536 | 193.21 ± 2.4% | not timed | not timed | 123.00 ± 0.2% | 26.81 ± 9.8% | not timed | not timed | 193.51 ± 0.8% | | 1.00 | 1.57 | 7.21 |
| opt/fixed-length/too-small-ascii | 0 | 1555.67 ± 0.2% | not timed | not timed | 704.97 ± 0.5% | 99.71 ± 0.5% | not timed | not timed | 1532.09 ± 0.1% | | 1.02 | 2.21 | 15.60 |
| opt/fixed-length/too-big-ascii | 0 | 13538.79 ± 0.1% | not timed | not timed | 5894.48 ± 0.1% | 168.19 ± 0.2% | not timed | not timed | 13377.70 ± 0.2% | | 1.01 | 2.30 | 80.49 |
| opt/fixed-length/go33484-1 | 0 | 2589713.58 ± 0.5% | not timed | not timed | 1134363.18 ± 0.1% | 84189.56 ± 0.9% | not timed | not timed | 2547699.77 ± 1.1% | | 1.02 | 2.28 | 30.76 |
| opt/fixed-length/go33484-2 | 0 | 2589574.25 ± 0.1% | not timed | not timed | 1148008.27 ± 0.4% | 39678.35 ± 0.3% | not timed | not timed | 2559267.19 ± 0.8% | | 1.01 | 2.26 | 65.26 |
| opt/fixed-length/go33484-3 | 0 | 258786.94 ± 0.6% | not timed | not timed | 113244.01 ± 0.5% | 975.08 ± 0.1% | not timed | not timed | 254546.07 ± 2.0% | | 1.02 | 2.29 | 265.40 |
| opt/literal-alt/one-pattern | 1 | 644.68 ± 2.1% | not timed | not timed | 565.16 ± 0.2% | 0.57 ± 0.1% | not timed | not timed | 642.92 ± 1.9% | | 1.00 | 1.14 | 1122.51 |
| opt/onepass/fn-predicate | 916 | 496.49 ± 0.3% | not timed | not timed | 394.56 ± 0.2% | 248.44 ± 12.0% | not timed | not timed | 497.54 ± 0.4% | | 1.00 | 1.26 | 2.00 |
| opt/onepass/first-three-words-english | 35128 | 256.38 ± 1.4% | not timed | not timed | 250.77 ± 0.3% | 100.42 ± 9.8% | not timed | not timed | 256.45 ± 2.5% | | 1.00 | 1.02 | 2.55 |
| opt/prefilter/literal-english | 1 | 23810.66 ± 0.1% | not timed | not timed | 20390.83 ± 0.1% | 17528.69 ± 0.1% | not timed | not timed | 23818.04 ± 0.3% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 13996.29 ± 0.0% | not timed | not timed | 4082.20 ± 0.0% | 42.31 ± 0.3% | not timed | not timed | 13999.70 ± 0.0% | | 1.00 | 3.43 | 330.80 |
| opt/prefilter/literal-russian | 1 | 24691.40 ± 0.1% | not timed | not timed | 20371.98 ± 0.2% | 3168.17 ± 0.1% | not timed | not timed | 24692.09 ± 0.1% | | 1.00 | 1.21 | 7.79 |
| opt/prefilter/literal-casei-russian | 1 | 8136.20 ± 0.1% | not timed | not timed | 3798.95 ± 0.1% | 42.66 ± 0.1% | not timed | not timed | 8134.19 ± 0.0% | | 1.00 | 2.14 | 190.74 |
| opt/prefilter/rust-functions | 948 | 6924.56 ± 4.8% | not timed | not timed | 10144.84 ± 0.3% | 2132.51 ± 2.4% | not timed | not timed | 6920.62 ± 1.1% | | 1.00 | 0.68 | 3.25 |
| opt/reverse-anchored/word-end | 1 | 39863296.50 ± 0.4% | not timed | not timed | 24058683.50 ± 0.1% | 66.44 ± 2.2% | not timed | not timed | 39750915.80 ± 0.3% | | 1.00 | 1.66 | 600023.19 |
| opt/reverse-inner/holmes | 2593 | 12050.81 ± 0.1% | not timed | not timed | 11899.52 ± 0.2% | 31.24 ± 0.3% | not timed | not timed | 12059.75 ± 0.1% | | 1.00 | 1.01 | 385.78 |
| opt/reverse-inner/email | 47 | 44602.89 ± 1.7% | not timed | not timed | 43382.28 ± 1.4% | 41.34 ± 0.1% | not timed | not timed | 44645.87 ± 5.3% | | 1.00 | 1.03 | 1078.89 |
| opt/reverse-inner/factored-prefix | 3542 | 613.63 ± 0.6% | not timed | not timed | 574.63 ± 0.7% | 16.70 ± 0.4% | not timed | not timed | 613.25 ± 0.7% | | 1.00 | 1.07 | 36.74 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31308.58 ± 0.5% | not timed | not timed | 591.08 ± 0.7% | 97.82 ± 0.2% | not timed | not timed | 31370.19 ± 0.4% | | 1.00 | 52.97 | 320.07 |
| opt/reverse-inner/no-quadratic-forward | 0 | 709.04 ± 2.1% | not timed | not timed | 275.16 ± 0.1% | 31.17 ± 0.2% | not timed | not timed | 705.94 ± 2.0% | | 1.00 | 2.58 | 22.75 |
| opt/reverse-suffix/holmes | 4073 | 11941.51 ± 0.1% | not timed | not timed | 10777.13 ± 0.3% | 31.08 ± 0.2% | not timed | not timed | 11951.96 ± 0.0% | | 1.00 | 1.11 | 384.26 |
| opt/reverse-suffix/no-quadratic | 0 | 30683.07 ± 0.7% | not timed | not timed | 590.20 ± 0.3% | 97.46 ± 0.1% | not timed | not timed | 30692.38 ± 0.4% | | 1.00 | 51.99 | 314.82 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 214.82 ± 8.1% | not timed | not timed | 201.46 ± 0.2% | 17.67 ± 14.6% | not timed | not timed | 215.03 ± 1.5% | | 1.00 | 1.07 | 12.15 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 216.74 ± 0.8% | not timed | not timed | 204.19 ± 0.0% | 17.28 ± 17.7% | not timed | not timed | 213.89 ± 2.4% | | 1.01 | 1.06 | 12.54 |
| reported/i1095-word-repetition/unicode-search | 512 | 259.75 ± 26.0% | not timed | not timed | 0.76 ± 0.7% | 141.62 ± 8.5% | not timed | not timed | 254.69 ± 24.6% | | 1.02 | 341.29 | 1.83 |
| reported/i1095-word-repetition/ascii-search | 256 | 319.26 ± 0.3% | not timed | not timed | 291.90 ± 0.1% | 133.92 ± 0.1% | not timed | not timed | 316.09 ± 0.2% | | 1.01 | 1.09 | 2.38 |
| reported/i13-subset-regex/original-ascii | 4094 | 11444.61 ± 2.1% | not timed | not timed | 4643.42 ± 1.0% | 13.65 ± 1.5% | not timed | not timed | 11423.79 ± 1.3% | | 1.00 | 2.46 | 838.63 |
| reported/i13-subset-regex/original-unicode | 4094 | 11402.33 ± 1.9% | not timed | not timed | 325.52 ± 2.6% | 13.65 ± 0.2% | not timed | not timed | 11412.42 ± 26.9% | | 1.00 | 35.03 | 835.17 |
| reported/i13-subset-regex/big-ascii | 1955 | 10832.09 ± 19.8% | not timed | not timed | 89.52 ± 3.8% | 11.66 ± 0.1% | not timed | not timed | 10774.60 ± 18.3% | | 1.01 | 121.00 | 929.31 |
| reported/i13-subset-regex/big-unicode | 1955 | 10849.17 ± 11.3% | not timed | not timed | 16.31 ± 54.8% | 11.68 ± 0.1% | not timed | not timed | 10835.23 ± 15.2% | | 1.00 | 665.22 | 929.02 |
| reported/i13-subset-regex/huge-ascii | 55 | 10199.63 ± 0.9% | not timed | not timed | 15.10 ± 0.1% | 10.70 ± 0.1% | not timed | not timed | 10167.52 ± 1.7% | | 1.00 | 675.55 | 953.25 |
| reported/i13-subset-regex/huge-unicode | 55 | 10139.56 ± 1.5% | not timed | not timed | 15.37 ± 0.4% | 10.71 ± 0.0% | not timed | not timed | 10199.01 ± 1.7% | | 0.99 | 659.70 | 947.06 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 8.31 ± 0.0% | not timed | not timed | 15.35 ± 0.1% | 10.63 ± 0.1% | not timed | not timed | 8.28 ± 0.0% | | 1.00 | 0.54 | 0.78 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 8.29 ± 0.0% | not timed | not timed | 15.34 ± 0.3% | 10.70 ± 0.1% | not timed | not timed | 8.29 ± 0.0% | | 1.00 | 0.54 | 0.78 |
| reported/i787-keywords/ascii | 5674 | 581.88 ± 2.0% | not timed | not timed | 124.94 ± 0.2% | 8.95 ± 0.3% | not timed | not timed | 581.66 ± 1.3% | | 1.00 | 4.66 | 65.02 |
| reported/i787-keywords/opt-ascii | 5674 | 584.61 ± 1.8% | not timed | not timed | 303.16 ± 0.7% | 14.67 ± 36.7% | not timed | not timed | 579.92 ± 2.1% | | 1.01 | 1.93 | 39.85 |
| slow/quadratic-regex-1x | 100 | 8.27 ± 0.4% | not timed | not timed | 6.11 ± 0.1% | 0.06 ± 0.9% | not timed | not timed | 8.25 ± 0.3% | | 1.00 | 1.35 | 139.41 |
| slow/quadratic-regex-2x | 199 | 3.76 ± 0.2% | not timed | not timed | 3.06 ± 0.1% | 0.02 ± 0.3% | not timed | not timed | 3.75 ± 0.2% | | 1.00 | 1.23 | 245.26 |
| slow/quadratic-haystack-1x | 100 | 33.14 ± 9.4% | not timed | not timed | 12.41 ± 0.2% | 1.22 ± 6.6% | not timed | not timed | 33.28 ± 0.5% | | 1.00 | 2.67 | 27.11 |
| slow/quadratic-haystack-2x | 200 | 30.47 ± 4.5% | not timed | not timed | 6.15 ± 0.2% | 0.65 ± 7.4% | not timed | not timed | 30.22 ± 1.9% | | 1.01 | 4.95 | 46.96 |
| unicode/codepoints/any-one | 1112064 | 404.05 ± 0.7% | not timed | not timed | 260.08 ± 0.2% | 22.61 ± 16.0% | not timed | not timed | 405.11 ± 7.3% | | 1.00 | 1.55 | 17.87 |
| unicode/codepoints/any-all | 4382592 | 280.13 ± 0.3% | not timed | not timed | 260.94 ± 0.3% | 163.36 ± 0.2% | not timed | not timed | 279.83 ± 0.5% | | 1.00 | 1.07 | 1.71 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.63 ± 3.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 622.82 ± 0.5% | not timed | not timed | 595.10 ± 1.0% | 181.66 ± 0.3% | not timed | not timed | 624.15 ± 1.0% | | 1.00 | 1.05 | 3.43 |
| unicode/overlapping-words/ascii | 6156 | 64.88 ± 0.3% | not timed | not timed | 49.79 ± 0.2% | 5.26 ± 0.8% | not timed | not timed | 64.98 ± 0.4% | | 1.00 | 1.30 | 12.33 |
| unicode/overlapping-words/english | 6156 | 33.00 ± 4.1% | not timed | not timed | 7.11 ± 0.2% | 3.14 ± 0.7% | not timed | not timed | 32.68 ± 3.9% | | 1.01 | 4.64 | 10.50 |
| unicode/overlapping-words/russian | 5710 | 13.91 ± 6.4% | not timed | not timed | 6.07 ± 0.1% | 8.30 ± 11.6% | not timed | not timed | 13.81 ± 0.2% | | 1.01 | 2.29 | 1.68 |
| unicode/word/boundary-any-english | 450561 | 141.42 ± 1.1% | not timed | not timed | 86.56 ± 0.3% | 15.79 ± 8.8% | not timed | not timed | 141.72 ± 6.1% | | 1.00 | 1.63 | 8.96 |
| unicode/word/boundary-long-english | 3466 | 626.24 ± 0.3% | not timed | not timed | 581.08 ± 0.9% | 42.75 ± 0.6% | not timed | not timed | 624.60 ± 0.2% | | 1.00 | 1.08 | 14.65 |
| unicode/word/around-holmes-english | 27 | 22421.14 ± 0.2% | not timed | not timed | 20166.30 ± 0.1% | 29.15 ± 0.3% | not timed | not timed | 22418.41 ± 0.1% | | 1.00 | 1.11 | 769.04 |
| wild/bibleref/long | 874 | 592.81 ± 0.2% | not timed | not timed | 569.04 ± 0.1% | 8.77 ± 0.3% | not timed | not timed | 591.69 ± 0.3% | | 1.00 | 1.04 | 67.60 |
| wild/bibleref/short | 30 | 36.89 ± 7.0% | not timed | not timed | 38.11 ± 0.3% | 18.67 ± 12.5% | not timed | not timed | 37.18 ± 8.3% | | 0.99 | 0.97 | 1.98 |
| wild/bibleref/line | 874 | 556.11 ± 0.4% | not timed | not timed | 264.52 ± 0.1% | 11.15 ± 0.2% | not timed | not timed | 554.80 ± 0.3% | | 1.00 | 2.10 | 49.87 |
| wild/caddy/caddy | 6 | 549.92 ± 2.6% | not timed | not timed | 295.71 ± 0.1% | 78.88 ± 7.7% | not timed | not timed | 551.49 ± 2.2% | | 1.00 | 1.86 | 6.97 |
| wild/dot-star-capture/rust-src-tools | 6 | 1560.78 ± 0.8% | not timed | not timed | 387.60 ± 0.1% | 17.74 ± 0.1% | not timed | not timed | 1563.35 ± 1.2% | | 1.00 | 4.03 | 87.97 |
| wild/ruff/noqa | 84 | 545.51 ± 0.4% | not timed | not timed | 511.15 ± 0.1% | 22.63 ± 2.0% | not timed | not timed | 545.19 ± 0.2% | | 1.00 | 1.07 | 24.11 |
| wild/ruff/unnecessary-coding-comment | 16 | 1101.79 ± 0.7% | not timed | not timed | 747.91 ± 0.1% | 172.38 ± 12.2% | not timed | not timed | 1106.37 ± 0.7% | | 1.00 | 1.47 | 6.39 |
| wild/ruff/string-quote-prefix | 2972 | 1679.13 ± 1.6% | not timed | not timed | 555.41 ± 0.2% | 363.33 ± 24.9% | not timed | not timed | 1680.15 ± 1.5% | | 1.00 | 3.02 | 4.62 |
| wild/ruff/space-around-operator | 1224378 | 291.70 ± 2.0% | not timed | not timed | 210.32 ± 0.1% | 22.98 ± 1.7% | not timed | not timed | 291.57 ± 1.9% | | 1.00 | 1.39 | 12.70 |
| wild/ruff/shebang | 282 | 1180.60 ± 0.8% | not timed | not timed | 399.89 ± 0.8% | 135.06 ± 11.6% | not timed | not timed | 1177.75 ± 0.7% | | 1.00 | 2.95 | 8.74 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15855.62 ± 0.3% | not timed | not timed | 14446.44 ± 0.4% | 8657.21 ± 0.6% | not timed | not timed | 15896.18 ± 0.9% | | 1.00 | 1.10 | 1.83 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15213.63 ± 0.7% | not timed | not timed | 14050.06 ± 0.1% | 8229.17 ± 0.7% | not timed | not timed | 15231.22 ± 0.5% | | 1.00 | 1.08 | 1.85 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15509.46 ± 1.0% | not timed | not timed | 14436.45 ± 0.4% | 8406.95 ± 1.1% | not timed | not timed | 15512.26 ± 0.5% | | 1.00 | 1.07 | 1.84 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9784.50 ± 5.8% | not timed | not timed | 14489.68 ± 0.1% | 8431.27 ± 20.8% | not timed | not timed | 9790.86 ± 0.2% | | 1.00 | 0.68 | 1.16 |
| wild/url/search | 234965 | 485.99 ± 0.8% | not timed | not timed | 77.21 ± 0.4% | 3.02 ± 0.9% | not timed | not timed | 470.67 ± 0.2% | | 1.03 | 6.29 | 161.04 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 63.4% | not timed | not timed | 0.01 ± 1.0% | 0.01 ± 15.8% | not timed | not timed | 0.03 ± 19.6% | | 1.02 | 3.16 | 3.69 |
| dictionary/compile/english-15 | 1 | 0.39 ± 3.1% | not timed | not timed | 0.08 ± 1.2% | 0.13 ± 7.5% | not timed | not timed | 0.40 ± 1.3% | | 0.99 | 5.11 | 3.03 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.29 ± 19.1% | not timed | not timed | 0.02 ± 1.5% | 41.23 ± 13.1% | not timed | not timed | 0.29 ± 5.1% | | 1.00 | 13.61 | 0.0071 |
| reported/i1095-word-repetition/ascii-compile | 1 | 64.68 ± 8.6% | not timed | not timed | 12.60 ± 0.2% | 69.61 ± 18.8% | not timed | not timed | 64.98 ± 2.4% | | 1.00 | 5.13 | 0.93 |
| reported/i787-keywords/compile | 1 | 42.22 ± 16.2% | not timed | not timed | 2.61 ± 0.9% | 20.03 ± 47.2% | not timed | not timed | 41.97 ± 6.5% | | 1.01 | 16.18 | 2.11 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 520.04 ± 11.2% | not timed | not timed | 142.79 ± 0.2% | 697.03 ± 16.4% | not timed | not timed | 525.74 ± 5.4% | | 0.99 | 3.64 | 0.75 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 57.03 ± 12.9% | not timed | not timed | 4.88 ± 1.0% | 52.59 ± 6.6% | not timed | not timed | 58.38 ± 3.9% | | 0.98 | 11.69 | 1.08 |
| unicode/compile/one-letter | 53 | 7.80 ± 11.2% | not timed | not timed | 5.55 ± 0.6% | 78.97 ± 4.1% | not timed | not timed | 7.99 ± 4.1% | | 0.98 | 1.41 | 0.0988 |
| unicode/compile/fifty-letters | 1 | 1.33 ± 20.0% | not timed | not timed | 0.11 ± 0.8% | 76.65 ± 18.6% | not timed | not timed | 1.35 ± 4.1% | | 0.98 | 11.87 | 0.0174 |
| unicode/compile/fifty-letters-ascii | 1 | 308.83 ± 4.9% | not timed | not timed | 60.53 ± 0.1% | 226.90 ± 19.0% | not timed | not timed | 309.05 ± 4.9% | | 1.00 | 5.10 | 1.36 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 456.70 ± 4.4% | not timed | not timed | 45.05 ± 1.1% | 777.87 ± 12.8% | not timed | not timed | 465.29 ± 4.8% | | 0.98 | 10.14 | 0.59 |
| unicode/compile/match-every-line-ascii | 4 | 845.25 ± 4.3% | not timed | not timed | 183.85 ± 0.2% | 787.93 ± 10.8% | not timed | not timed | 870.25 ± 8.0% | | 0.97 | 4.60 | 1.07 |
| unicode/compile/negated-class-matches-codepoint | 1 | 410.98 ± 4.4% | not timed | not timed | 47.85 ± 4.9% | 1454.03 ± 9.3% | not timed | not timed | 418.17 ± 2.9% | | 0.98 | 8.59 | 0.28 |
| wild/bibleref/compile | 3 | 7.08 ± 4.3% | not timed | not timed | 2.40 ± 0.9% | 39.39 ± 11.6% | not timed | not timed | 7.23 ± 3.3% | | 0.98 | 2.95 | 0.18 |
| wild/url/compile | 1 | 0.72 ± 1.4% | not timed | not timed | 0.16 ± 0.7% | 0.54 ± 23.1% | not timed | not timed | 0.72 ± 1.4% | | 1.01 | 4.58 | 1.33 |

