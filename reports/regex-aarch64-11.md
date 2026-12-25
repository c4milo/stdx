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
| literal: a word | 217 | 21872.38 ± 0.1% | 12573.69 ± 0.2% | 43.22 ± 0.1% | 19129.28 ± 0.1% | 12091.77 ± 3.0% | 20.45 ± 0.3% | 122.60 ± 0.1% | 21877.39 ± 0.1% | 1.74 | 1.00 | 1.14 | 1.81 |
| literal: a word that is not there | 0 | 24712.79 ± 0.1% | 11899.18 ± 0.2% | 42.79 ± 0.3% | 20401.58 ± 0.1% | 28808.79 ± 0.3% | 20.18 ± 0.1% | 117.52 ± 0.1% | 24713.04 ± 0.1% | 2.08 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7111.09 ± 1.0% | 2188.07 ± 1.7% | 20.42 ± 0.2% | 3840.09 ± 0.1% | 29.73 ± 3.7% | 6.22 ± 0.0% | 8.18 ± 4.3% | 7103.64 ± 0.5% | 3.25 | 1.00 | 1.85 | 239.18 |
| literal: a word in any case | 217 | 14287.76 ± 0.1% | 2326.49 ± 2.6% | 30.39 ± 0.2% | 3838.42 ± 0.2% | 56.36 ± 0.5% | refused | differs | 14290.74 ± 0.1% | 6.14 | 1.00 | 3.72 | 253.53 |
| literal: an href attribute | 33 | 19059.82 ± 0.2% | 633.32 ± 0.4% | 40.40 ± 0.4% | 17961.16 ± 1.3% | 2511.89 ± 4.4% | 15.55 ± 0.4% | 109.64 ± 0.2% | 19064.74 ± 0.0% | 30.10 | 1.00 | 1.06 | 7.59 |
| literal: a word, second text | 123 | 22812.00 ± 0.3% | 6810.75 ± 1.0% | 42.37 ± 0.2% | 18944.47 ± 0.1% | 9652.65 ± 7.4% | 23.81 ± 0.2% | 106.21 ± 0.9% | 22809.61 ± 0.3% | 3.35 | 1.00 | 1.20 | 2.36 |
| class: two capitalized words | 1331 | 1270.36 ± 0.7% | 626.38 ± 0.3% | 39.59 ± 0.3% | 569.30 ± 0.1% | 51.44 ± 0.2% | 17.33 ± 0.1% | 96.49 ± 0.8% | 1274.69 ± 1.4% | 2.03 | 1.00 | 2.23 | 24.70 |
| class: a word that ends in ing | 3399 | 594.89 ± 0.1% | 594.60 ± 0.6% | 27.32 ± 0.2% | 533.82 ± 0.2% | 37.64 ± 9.9% | 9.50 ± 0.1% | 27.90 ± 0.5% | 596.19 ± 0.6% | 1.00 | 1.00 | 1.11 | 15.80 |
| class: a word in capitals | 2332 | 1785.51 ± 1.2% | 624.64 ± 0.2% | 42.49 ± 0.1% | 559.23 ± 0.3% | 55.13 ± 3.6% | 19.78 ± 0.2% | 118.36 ± 1.0% | 1795.90 ± 1.9% | 2.86 | 0.99 | 3.19 | 32.39 |
| class: a number | 8288 | 3503.00 ± 0.5% | 845.09 ± 0.4% | 42.07 ± 0.3% | 1945.81 ± 0.2% | 52.42 ± 17.1% | 0.65 ± 0.1% | 82.86 ± 1.0% | 3525.22 ± 1.0% | 4.15 | 0.99 | 1.80 | 66.83 |
| class: two capitalized words, second text | 5359 | 544.34 ± 1.2% | 547.02 ± 0.4% | 36.03 ± 0.2% | 477.37 ± 0.5% | 42.93 ± 17.6% | 19.93 ± 0.2% | 89.51 ± 0.9% | 546.11 ± 1.7% | 1.00 | 1.00 | 1.14 | 12.68 |
| other: a word between two words | 6104 | 794.74 ± 1.5% | 628.96 ± 0.3% | 35.91 ± 0.3% | 782.71 ± 0.3% | 134.12 ± 11.6% | 13.26 ± 0.0% | 98.22 ± 0.2% | 796.20 ± 0.8% | 1.26 | 1.00 | 1.02 | 5.93 |
| other: a number before a unit, second text | 1481 | 7707.98 ± 1.4% | 1401.86 ± 0.3% | 40.15 ± 0.2% | 7471.73 ± 0.3% | 52.76 ± 15.0% | 21.33 ± 0.1% | 92.88 ± 0.2% | 7669.67 ± 0.4% | 5.50 | 1.00 | 1.03 | 146.10 |
| other: a heading's start tag | 110 | 16180.06 ± 0.2% | 754.18 ± 0.5% | 42.07 ± 0.2% | 1765.53 ± 0.7% | 1740.48 ± 6.8% | 19.04 ± 0.4% | 123.58 ± 0.1% | 16171.14 ± 0.2% | 21.45 | 1.00 | 9.16 | 9.30 |
| other: a whole word | 217 | 18909.73 ± 0.3% | 622.93 ± 0.8% | 41.50 ± 0.7% | 16208.45 ± 0.3% | 65.71 ± 0.2% | 17.73 ± 0.1% | 76.36 ± 0.3% | 18943.95 ± 0.3% | 30.36 | 1.00 | 1.17 | 287.76 |
| other: a line's first word, second text | 3716 | 3446.76 ± 5.1% | 622.23 ± 0.2% | 46.26 ± 0.4% | 2215.94 ± 0.5% | 86.84 ± 3.9% | refused | refused | 3479.69 ± 3.1% | 5.54 | 0.99 | 1.56 | 39.69 |
| other: fourteen octets before an x | 87 | 28756.36 ± 0.5% | 337.66 ± 0.1% | 10.68 ± 0.1% | 4437.85 ± 0.3% | 13.29 ± 0.4% | differs | 25.55 ± 1.0% | 28780.84 ± 0.4% | 85.16 | 1.00 | 6.48 | 2163.67 |
| other: a Greek word | 21815 | 545.19 ± 0.1% | 413.28 ± 0.2% | 53.47 ± 0.1% | 300.34 ± 0.2% | 54.80 ± 14.2% | differs | refused | 545.80 ± 0.4% | 1.32 | 1.00 | 1.82 | 9.95 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.78 ± 0.2% | 33.77 ± 0.2% | 1.33 ± 0.2% | 19.03 ± 0.2% | 3.44 ± 0.2% | differs | 5.77 ± 0.8% | 33.84 ± 0.2% | 1.00 | 1.00 | 1.78 | 9.82 |
| a UUID | 32895 | 28.38 ± 0.1% | 28.44 ± 0.2% | 1.09 ± 0.3% | 14.51 ± 0.2% | 3.52 ± 0.9% | 0.86 ± 0.3% | 4.71 ± 0.6% | 28.41 ± 0.1% | 1.00 | 1.00 | 1.96 | 8.06 |
| an IPv4 address | 33176 | 44.85 ± 0.2% | 44.92 ± 0.2% | 3.05 ± 0.1% | 28.04 ± 0.2% | 8.35 ± 0.4% | differs | 5.76 ± 0.5% | 44.97 ± 0.6% | 1.00 | 1.00 | 1.60 | 5.37 |
| a date and time | 32954 | 39.19 ± 0.2% | 39.51 ± 0.2% | 2.22 ± 0.3% | 20.85 ± 0.0% | 9.37 ± 0.2% | 1.56 ± 0.1% | 9.82 ± 0.8% | 39.43 ± 0.3% | 0.99 | 0.99 | 1.88 | 4.18 |
| a field path | 32606 | 37.72 ± 0.3% | 37.89 ± 0.3% | 1.53 ± 0.1% | 22.41 ± 0.1% | 4.32 ± 0.4% | differs | 3.82 ± 0.3% | 37.75 ± 0.5% | 1.00 | 1.00 | 1.68 | 8.74 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 13.88 ± 0.1% | 13.91 ± 0.2% | 13.90 ± 0.1% | 13.63 ± 0.1% | 6.60 ± 0.6% | 1.17 ± 0.2% | none | 13.86 ± 0.2% | 1.00 | 1.00 | 1.02 | 2.10 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 316.80 ± 0.2% | 317.24 ± 0.5% | 374.35 ± 0.2% | 110.91 ± 0.4% | 289.63 ± 1.8% | 602.22 ± 0.6% | 5215.46 ± 0.7% | 317.01 ± 0.2% | 1.00 | 1.00 | 2.86 | 1.09 |
| a UUID | 62 | 221.90 ± 0.4% | 222.12 ± 0.5% | 250.00 ± 0.1% | 55.98 ± 1.0% | 133.17 ± 1.1% | 232.22 ± 2.4% | 6312.55 ± 0.5% | 221.95 ± 0.3% | 1.00 | 1.00 | 3.96 | 1.67 |
| an IPv4 address | 29 | 540.65 ± 0.8% | 543.11 ± 0.3% | 736.65 ± 0.3% | 97.56 ± 0.8% | 181.09 ± 1.2% | 385.50 ± 0.5% | 10002.85 ± 0.9% | 541.63 ± 0.7% | 1.00 | 1.00 | 5.54 | 2.99 |
| a date and time | 56 | 343.81 ± 0.3% | 344.19 ± 0.4% | 413.86 ± 0.3% | 91.34 ± 0.9% | 189.77 ± 1.2% | 397.28 ± 0.4% | 7044.83 ± 1.6% | 344.56 ± 0.5% | 1.00 | 1.00 | 3.76 | 1.81 |
| a field path | 39 | 335.35 ± 0.6% | 335.66 ± 0.3% | 399.82 ± 0.2% | 100.66 ± 1.4% | 267.70 ± 1.5% | 631.88 ± 0.9% | 6700.30 ± 8.3% | 334.55 ± 1.4% | 1.00 | 1.00 | 3.33 | 1.25 |
| literal: a word | 7 | 740.65 ± 0.9% | 800.61 ± 0.7% | 1288.26 ± 0.3% | 644.35 ± 1.8% | 850.26 ± 1.9% | 1234.03 ± 0.8% | 35136.24 ± 0.2% | 742.01 ± 0.9% | 0.93 | 1.00 | 1.15 | 0.87 |
| literal: a word that is not there | 8 | 704.00 ± 1.0% | 758.30 ± 0.7% | 1190.81 ± 0.8% | 581.04 ± 0.1% | 800.88 ± 1.4% | 1154.27 ± 0.4% | 33902.23 ± 0.2% | 706.21 ± 0.3% | 0.93 | 1.00 | 1.21 | 0.88 |
| literal: one of four words | 26 | 291.29 ± 0.2% | 445.94 ± 0.2% | 566.52 ± 0.2% | 54.88 ± 1.3% | 320.25 ± 2.2% | 443.17 ± 1.7% | 22017.48 ± 2.2% | 291.52 ± 0.2% | 0.65 | 1.00 | 5.31 | 0.91 |
| literal: a word in any case | 11 | 564.11 ± 1.9% | 603.91 ± 0.9% | 848.93 ± 0.5% | 18.16 ± 1.6% | 883.48 ± 1.8% | refused | 30316.22 ± 4.9% | 564.21 ± 0.3% | 0.93 | 1.00 | 31.07 | 0.64 |
| literal: an href attribute | 12 | 387.65 ± 0.6% | 399.62 ± 0.5% | 496.64 ± 0.2% | 43.93 ± 1.7% | 644.65 ± 1.4% | 1007.68 ± 1.0% | 26853.38 ± 0.4% | 388.05 ± 0.2% | 0.97 | 1.00 | 8.82 | 0.60 |
| literal: a word, second text | 10 | 637.41 ± 0.8% | 694.99 ± 0.3% | 1039.27 ± 0.3% | 528.75 ± 1.0% | 711.04 ± 0.9% | 1016.65 ± 0.6% | 33110.46 ± 0.1% | 636.13 ± 0.6% | 0.92 | 1.00 | 1.21 | 0.90 |
| class: two capitalized words | 23 | 571.31 ± 0.5% | 603.29 ± 0.6% | 846.45 ± 0.5% | 126.42 ± 0.3% | 673.47 ± 1.2% | 955.11 ± 0.4% | 8759.09 ± 0.7% | 571.53 ± 0.3% | 0.95 | 1.00 | 4.52 | 0.85 |
| class: a word that ends in ing | 9 | 716.07 ± 0.2% | 797.45 ± 0.1% | 1288.49 ± 0.2% | 168.61 ± 0.5% | 986.47 ± 2.4% | 1493.69 ± 0.4% | 21447.59 ± 0.7% | 715.17 ± 0.6% | 0.90 | 1.00 | 4.25 | 0.73 |
| class: a word in capitals | 16 | 690.34 ± 0.1% | 735.13 ± 0.4% | 1140.68 ± 0.1% | 173.57 ± 1.2% | 979.90 ± 1.2% | 1356.85 ± 0.2% | 11433.54 ± 0.1% | 690.93 ± 0.1% | 0.94 | 1.00 | 3.98 | 0.70 |
| class: a number | 6 | 880.63 ± 0.2% | 955.70 ± 0.1% | 1763.22 ± 0.1% | 47.18 ± 1.2% | 1820.58 ± 1.1% | 2494.93 ± 2.0% | 29729.72 ± 0.4% | 880.19 ± 0.2% | 0.92 | 1.00 | 18.67 | 0.48 |
| class: two capitalized words, second text | 23 | 571.61 ± 0.1% | 604.27 ± 0.3% | 846.63 ± 0.2% | 128.14 ± 1.3% | 671.68 ± 1.0% | 979.63 ± 0.3% | 8760.50 ± 0.8% | 571.37 ± 0.2% | 0.95 | 1.00 | 4.46 | 0.85 |
| other: a word between two words | 13 | 633.46 ± 0.5% | 657.75 ± 0.2% | 955.74 ± 0.1% | 169.23 ± 0.8% | 652.48 ± 3.9% | 1029.71 ± 0.9% | 19614.36 ± 0.3% | 632.70 ± 0.3% | 0.96 | 1.00 | 3.74 | 0.97 |
| other: a number before a unit, second text | 15 | 558.18 ± 0.4% | 614.27 ± 0.7% | 868.99 ± 0.5% | 44.80 ± 0.3% | 839.37 ± 1.4% | 1180.62 ± 0.5% | 20797.49 ± 1.6% | 557.38 ± 0.1% | 0.91 | 1.00 | 12.46 | 0.67 |
| other: a heading's start tag | 13 | 412.43 ± 0.3% | 419.17 ± 0.3% | 527.53 ± 0.2% | 42.23 ± 0.3% | 815.15 ± 0.8% | 1139.95 ± 0.3% | 23873.45 ± 0.9% | 412.54 ± 0.3% | 0.98 | 1.00 | 9.77 | 0.51 |
| other: a whole word | 11 | 652.80 ± 1.5% | 699.52 ± 1.0% | 1046.77 ± 0.5% | 149.18 ± 1.0% | 747.14 ± 1.4% | 1061.79 ± 0.8% | 34065.52 ± 1.7% | 658.57 ± 1.7% | 0.93 | 0.99 | 4.38 | 0.87 |
| other: a line's first word, second text | 17 | 675.91 ± 0.4% | 721.00 ± 0.6% | 1110.25 ± 0.1% | 164.32 ± 0.5% | 919.64 ± 1.5% | refused | refused | 675.60 ± 0.6% | 0.94 | 1.00 | 4.11 | 0.73 |
| other: fourteen octets before an x | 16 | 135.40 ± 0.2% | 185.70 ± 0.0% | 206.63 ± 0.1% | 16.02 ± 1.9% | 588.40 ± 0.7% | 527.38 ± 1.0% | 17328.79 ± 2.4% | 135.43 ± 0.1% | 0.73 | 1.00 | 8.45 | 0.23 |
| other: a Greek word | 8 | 645.74 ± 0.3% | 828.45 ± 0.7% | 1386.46 ± 0.3% | 53.64 ± 0.3% | 1806.62 ± 1.3% | 2235.11 ± 0.5% | refused | 646.65 ± 0.1% | 0.78 | 1.00 | 12.04 | 0.36 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22315.67 ± 0.3% | not timed | not timed | 17740.45 ± 0.3% | 2964.56 ± 17.7% | not timed | not timed | 22329.84 ± 0.2% | | 1.00 | 1.26 | 7.53 |
| 01-literal/sherlock-casei-en | 522 | 14035.61 ± 0.3% | not timed | not timed | 3619.70 ± 0.2% | 41.89 ± 0.1% | not timed | not timed | 14040.54 ± 0.1% | | 1.00 | 3.88 | 335.03 |
| 01-literal/sherlock-ru | 724 | 22332.13 ± 0.3% | not timed | not timed | 17958.94 ± 0.0% | 1927.62 ± 10.8% | not timed | not timed | 22350.45 ± 0.5% | | 1.00 | 1.24 | 11.59 |
| 01-literal/sherlock-casei-ru | 746 | 6185.81 ± 0.3% | not timed | not timed | 3409.52 ± 0.7% | 42.56 ± 0.1% | not timed | not timed | 6185.28 ± 0.3% | | 1.00 | 1.81 | 145.35 |
| 01-literal/sherlock-zh | 30 | 22937.02 ± 0.4% | not timed | not timed | 19833.87 ± 0.1% | 3051.43 ± 1.6% | not timed | not timed | 22955.20 ± 0.2% | | 1.00 | 1.16 | 7.52 |
| 02-literal-alternate/sherlock-en | 714 | 6910.71 ± 1.0% | not timed | not timed | 3808.15 ± 0.1% | 22.70 ± 0.0% | not timed | not timed | 6916.87 ± 0.3% | | 1.00 | 1.81 | 304.44 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2519.29 ± 8.5% | not timed | not timed | 797.45 ± 1.7% | 14.26 ± 0.5% | not timed | not timed | 2547.82 ± 6.2% | | 0.99 | 3.16 | 176.71 |
| 02-literal-alternate/sherlock-ru | 899 | 5825.41 ± 0.9% | not timed | not timed | 3194.68 ± 1.3% | 29.71 ± 5.9% | not timed | not timed | 5830.11 ± 0.5% | | 1.00 | 1.82 | 196.06 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2167.99 ± 5.3% | not timed | not timed | 1273.96 ± 1.3% | 11.93 ± 0.6% | not timed | not timed | 2208.57 ± 4.1% | | 0.98 | 1.70 | 181.67 |
| 02-literal-alternate/sherlock-zh | 207 | 7626.11 ± 0.2% | not timed | not timed | 3969.06 ± 0.2% | 42.09 ± 0.1% | not timed | not timed | 7630.89 ± 0.2% | | 1.00 | 1.92 | 181.21 |
| 03-date/ascii | 111817 | 142.74 ± 1.5% | not timed | not timed | 106.98 ± 0.3% | 0.29 ± 8.0% | not timed | not timed | 143.12 ± 1.6% | | 1.00 | 1.33 | 489.47 |
| 04-ruff-noqa/real | 84 | 545.45 ± 0.1% | not timed | not timed | 513.03 ± 0.3% | 23.98 ± 0.3% | not timed | not timed | 545.76 ± 0.3% | | 1.00 | 1.06 | 22.75 |
| 04-ruff-noqa/tweaked | 44 | 1042.11 ± 0.4% | not timed | not timed | 506.10 ± 0.1% | 459.13 ± 1.7% | not timed | not timed | 1043.43 ± 0.4% | | 1.00 | 2.06 | 2.27 |
| 05-lexer-veryl/single | 124800 | 6.97 ± 3.5% | not timed | not timed | 6.97 ± 0.5% | 0.29 ± 6.2% | not timed | not timed | 6.98 ± 0.8% | | 1.00 | 1.00 | 23.64 |
| 06-cloud-flare-redos/original | 107 | 472.26 ± 0.2% | not timed | not timed | 227.62 ± 0.0% | 29.34 ± 0.2% | not timed | not timed | 471.15 ± 0.1% | | 1.00 | 2.07 | 16.09 |
| 06-cloud-flare-redos/simplified-short | 102 | 472.46 ± 0.3% | not timed | not timed | 238.48 ± 0.1% | 31.27 ± 0.4% | not timed | not timed | 471.54 ± 0.2% | | 1.00 | 1.98 | 15.11 |
| 06-cloud-flare-redos/simplified-long | 10000 | 592.69 ± 0.2% | not timed | not timed | 263.75 ± 0.6% | 32.68 ± 0.1% | not timed | not timed | 593.99 ± 0.3% | | 1.00 | 2.25 | 18.14 |
| 07-unicode-character-data/parse-line | 558784 | 281.97 ± 0.8% | not timed | not timed | 206.46 ± 0.2% | 56.13 ± 5.8% | not timed | not timed | 283.27 ± 1.1% | | 1.00 | 1.37 | 5.02 |
| 08-words/all-english | 56691 | 143.72 ± 1.5% | not timed | not timed | 87.57 ± 0.6% | 17.07 ± 14.0% | not timed | not timed | 144.90 ± 1.6% | | 0.99 | 1.64 | 8.42 |
| 08-words/long-english | 839 | 637.89 ± 0.3% | not timed | not timed | 576.29 ± 0.2% | 40.43 ± 0.1% | not timed | not timed | 638.66 ± 0.1% | | 1.00 | 1.11 | 15.78 |
| 09-aws-keys/full | 0 | 1086.02 ± 0.2% | not timed | not timed | 568.08 ± 0.5% | 75.87 ± 1.3% | not timed | not timed | 1087.68 ± 0.2% | | 1.00 | 1.91 | 14.31 |
| 09-aws-keys/quick | 0 | 1252.44 ± 0.6% | not timed | not timed | 1076.82 ± 0.1% | 525.91 ± 2.4% | not timed | not timed | 1253.04 ± 0.5% | | 1.00 | 1.16 | 2.38 |
| 10-bounded-repeat/letters-en | 1833 | 685.83 ± 1.8% | not timed | not timed | 578.21 ± 1.4% | 26.99 ± 0.5% | not timed | not timed | 688.00 ± 0.7% | | 1.00 | 1.19 | 25.41 |
| 10-bounded-repeat/letters-ru | 3475 | 565.29 ± 3.4% | not timed | not timed | 528.20 ± 2.3% | 29.39 ± 16.6% | not timed | not timed | 566.60 ± 1.5% | | 1.00 | 1.07 | 19.23 |
| 10-bounded-repeat/context | 53 | 136.57 ± 2.7% | not timed | not timed | 80.45 ± 0.4% | 26.56 ± 0.3% | not timed | not timed | 136.94 ± 2.3% | | 1.00 | 1.70 | 5.14 |
| 10-bounded-repeat/capitals | 11 | 654.02 ± 7.1% | not timed | not timed | 595.90 ± 0.5% | 46.14 ± 0.2% | not timed | not timed | 655.31 ± 6.4% | | 1.00 | 1.10 | 14.18 |
| 11-unstructured-to-json/extract | 600 | 114.30 ± 1.0% | not timed | not timed | 86.65 ± 0.1% | 59.01 ± 0.8% | not timed | not timed | 114.67 ± 0.5% | | 1.00 | 1.32 | 1.94 |
| 12-dictionary/single | 1 | 586.80 ± 2.4% | not timed | not timed | 543.20 ± 0.2% | 0.59 ± 0.3% | not timed | not timed | 583.81 ± 2.4% | | 1.01 | 1.08 | 990.80 |
| 14-quadratic/1x | 100 | 33.24 ± 0.1% | not timed | not timed | 12.41 ± 0.1% | 1.17 ± 1.1% | not timed | not timed | 33.20 ± 0.5% | | 1.00 | 2.68 | 28.36 |
| 14-quadratic/2x | 200 | 30.55 ± 0.5% | not timed | not timed | 6.16 ± 0.1% | 0.64 ± 1.8% | not timed | not timed | 30.53 ± 1.1% | | 1.00 | 4.96 | 47.72 |
| 14-quadratic/10x | 1000 | 17.65 ± 0.6% | not timed | not timed | 1.21 ± 0.0% | 0.14 ± 1.4% | not timed | not timed | 17.65 ± 0.6% | | 1.00 | 14.57 | 129.88 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.41 ± 0.9% | not timed | not timed | 0.39 ± 0.6% | 0.74 ± 3.6% | not timed | not timed | 1.40 ± 1.2% | | 1.01 | 3.58 | 1.91 |
| 04-ruff-noqa/compile-real | 1 | 138.52 ± 0.4% | not timed | not timed | 16.16 ± 0.6% | 190.54 ± 2.0% | not timed | not timed | 138.46 ± 1.8% | | 1.00 | 8.57 | 0.73 |
| 05-lexer-veryl/compile-single | 1 | 17.81 ± 0.8% | not timed | not timed | 3.11 ± 0.6% | 8.98 ± 3.5% | not timed | not timed | 17.73 ± 0.5% | | 1.00 | 5.73 | 1.98 |
| 07-unicode-character-data/compile | 1 | 147.15 ± 1.6% | not timed | not timed | 32.53 ± 0.2% | 49.58 ± 0.7% | not timed | not timed | 148.39 ± 1.0% | | 0.99 | 4.52 | 2.97 |
| 09-aws-keys/compile-full | 1 | 71.10 ± 1.9% | not timed | not timed | 9.62 ± 0.7% | 31.53 ± 1.6% | not timed | not timed | 71.47 ± 1.2% | | 0.99 | 7.39 | 2.25 |
| 09-aws-keys/compile-quick | 1 | 243.38 ± 1.3% | not timed | not timed | 57.90 ± 0.3% | 180.12 ± 1.2% | not timed | not timed | 242.85 ± 1.0% | | 1.00 | 4.20 | 1.35 |
| 10-bounded-repeat/compile-context | 1 | 90.71 ± 0.4% | not timed | not timed | 12.50 ± 0.4% | 21.48 ± 1.0% | not timed | not timed | 92.67 ± 0.1% | | 0.98 | 7.26 | 4.22 |
| 10-bounded-repeat/compile-capitals | 1 | 106.79 ± 2.2% | not timed | not timed | 9.19 ± 0.4% | 31.47 ± 1.2% | not timed | not timed | 106.94 ± 1.3% | | 1.00 | 11.62 | 3.39 |
| 11-unstructured-to-json/compile | 1 | 227.18 ± 0.3% | not timed | not timed | 53.15 ± 0.7% | 94.38 ± 1.3% | not timed | not timed | 227.14 ± 0.9% | | 1.00 | 4.27 | 2.41 |
| 12-dictionary/compile-single | 1 | 0.40 ± 2.2% | not timed | not timed | 0.08 ± 14.1% | 0.11 ± 20.1% | not timed | not timed | 0.40 ± 3.9% | | 1.00 | 5.22 | 3.67 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.87 ± 0.8% | not timed | not timed | 7.74 ± 0.7% | 0.74 ± 38.5% | not timed | not timed | 9.91 ± 1.4% | | 1.00 | 1.27 | 13.33 |
| dictionary/search/english-10 | 690 | 468.12 ± 6.6% | not timed | not timed | 194.16 ± 1.4% | 0.01 ± 0.8% | not timed | not timed | 468.21 ± 6.6% | | 1.00 | 2.41 | 42086.42 |
| dictionary/search/english-15 | 15 | 584.03 ± 1.7% | not timed | not timed | 545.48 ± 0.8% | 0.55 ± 0.1% | not timed | not timed | 585.47 ± 1.6% | | 1.00 | 1.07 | 1066.60 |
| folly/awyer-inn-busted | 1 | 32980.96 ± 0.2% | not timed | not timed | 149.06 ± 1.7% | 58.45 ± 4.6% | not timed | not timed | 32987.08 ± 0.3% | | 1.00 | 221.26 | 564.23 |
| folly/literal-never-match-rare | 0 | 24527.14 ± 0.5% | not timed | not timed | 20346.17 ± 0.3% | 38680.22 ± 0.5% | not timed | not timed | 24578.17 ± 0.8% | | 1.00 | 1.21 | 0.63 |
| folly/literal-never-match-frequent | 0 | 15154.25 ± 9.8% | not timed | not timed | 20291.10 ± 0.3% | 2031.41 ± 0.2% | not timed | not timed | 15253.70 ± 7.3% | | 0.99 | 0.75 | 7.46 |
| folly/literal-never-match-tricksy | 1 | 11223.25 ± 0.2% | not timed | not timed | 5816.49 ± 0.3% | 2902.02 ± 0.1% | not timed | not timed | 11226.37 ± 0.1% | | 1.00 | 1.93 | 3.87 |
| grep/every-line | 239963 | 1492.28 ± 0.5% | not timed | not timed | 1047.58 ± 0.1% | 422.34 ± 17.3% | not timed | not timed | 1498.18 ± 7.3% | | 1.00 | 1.42 | 3.53 |
| grep/long-words-ascii | 5073 | 584.94 ± 0.4% | not timed | not timed | 490.98 ± 0.2% | 59.78 ± 7.0% | not timed | not timed | 584.95 ± 0.1% | | 1.00 | 1.19 | 9.78 |
| imported/leipzig/twain | 811 | 22496.43 ± 1.3% | not timed | not timed | 19717.83 ± 0.4% | 12568.01 ± 8.7% | not timed | not timed | 22500.96 ± 0.4% | | 1.00 | 1.14 | 1.79 |
| imported/leipzig/twain-insensitive | 965 | 9755.53 ± 6.5% | not timed | not timed | 3945.26 ± 1.7% | 51.91 ± 0.1% | not timed | not timed | 9748.84 ± 5.7% | | 1.00 | 2.47 | 187.95 |
| imported/leipzig/shing | 1540 | 17001.08 ± 6.4% | not timed | not timed | 14228.90 ± 2.6% | 44.46 ± 0.5% | not timed | not timed | 17413.99 ± 4.9% | | 0.98 | 1.19 | 382.40 |
| imported/leipzig/huck-saw | 262 | 7632.41 ± 6.7% | not timed | not timed | 5180.09 ± 1.0% | 43.21 ± 0.2% | not timed | not timed | 7798.42 ± 4.7% | | 0.98 | 1.47 | 176.62 |
| imported/leipzig/word-ending-nn | 262 | 613.94 ± 1.1% | not timed | not timed | 589.92 ± 0.8% | 33.44 ± 0.4% | not timed | not timed | 618.27 ± 1.2% | | 0.99 | 1.04 | 18.36 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11411.94 ± 1.5% | not timed | not timed | 4616.39 ± 1.4% | 14.38 ± 0.2% | not timed | not timed | 11457.38 ± 1.3% | | 1.00 | 2.47 | 793.74 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7251.86 ± 5.2% | not timed | not timed | 5083.83 ± 1.0% | 22.48 ± 6.4% | not timed | not timed | 7233.11 ± 3.1% | | 1.00 | 1.43 | 322.63 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 3917.04 ± 4.7% | not timed | not timed | 506.39 ± 1.4% | 14.23 ± 0.0% | not timed | not timed | 3922.21 ± 6.2% | | 1.00 | 7.74 | 275.31 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 6840.54 ± 6.7% | not timed | not timed | 583.90 ± 1.5% | 14.69 ± 0.3% | not timed | not timed | 6886.46 ± 5.9% | | 0.99 | 11.72 | 465.71 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6545.02 ± 7.9% | not timed | not timed | 587.66 ± 2.1% | 12.22 ± 0.9% | not timed | not timed | 6714.73 ± 6.6% | | 0.97 | 11.14 | 535.60 |
| imported/leipzig/tom-river | 2 | 6020.99 ± 8.8% | not timed | not timed | 4761.97 ± 3.4% | 41.73 ± 0.0% | not timed | not timed | 6128.66 ± 4.1% | | 0.98 | 1.26 | 144.30 |
| imported/leipzig/ing | 78424 | 604.62 ± 1.3% | not timed | not timed | 549.04 ± 0.9% | 35.54 ± 4.1% | not timed | not timed | 605.30 ± 0.7% | | 1.00 | 1.10 | 17.01 |
| imported/leipzig/ing-whitespace | 55248 | 1971.74 ± 0.9% | not timed | not timed | 2203.32 ± 0.3% | 27.25 ± 3.5% | not timed | not timed | 1975.60 ± 0.2% | | 1.00 | 0.89 | 72.37 |
| imported/leipzig/awyer-inn | 209 | 5976.04 ± 2.8% | not timed | not timed | 4007.06 ± 1.9% | 29.81 ± 0.5% | not timed | not timed | 6017.27 ± 4.8% | | 0.99 | 1.49 | 200.48 |
| imported/leipzig/quotes-bounded | 8886 | 2497.51 ± 1.0% | not timed | not timed | 3005.79 ± 1.5% | 48.86 ± 0.0% | not timed | not timed | 2483.27 ± 0.8% | | 1.01 | 0.83 | 51.12 |
| imported/leipzig/non-ascii-alternate | 2 | 11603.05 ± 7.1% | not timed | not timed | 5171.26 ± 4.3% | 67.17 ± 3.9% | not timed | not timed | 11935.90 ± 5.9% | | 0.97 | 2.24 | 172.73 |
| imported/leipzig/math-symbols | 69 | 2688.64 ± 0.9% | not timed | not timed | 592.36 ± 0.3% | 46.94 ± 0.2% | not timed | not timed | 2691.22 ± 1.0% | | 1.00 | 4.54 | 57.28 |
| imported/leipzig/bounded-strings-ending-z | 0 | 614.88 ± 0.6% | not timed | not timed | 592.12 ± 0.4% | 30.85 ± 0.2% | not timed | not timed | 605.03 ± 0.9% | | 1.02 | 1.04 | 19.93 |
| imported/lh3lh3-reb/uri | 17549 | 1201.48 ± 0.4% | not timed | not timed | 1192.82 ± 0.2% | 35.91 ± 2.2% | not timed | not timed | 1201.53 ± 0.4% | | 1.00 | 1.01 | 33.45 |
| imported/lh3lh3-reb/email | 15057 | 1603.61 ± 0.5% | not timed | not timed | 1244.58 ± 0.3% | 39.57 ± 2.8% | not timed | not timed | 1601.10 ± 0.5% | | 1.00 | 1.29 | 40.53 |
| imported/lh3lh3-reb/date | 668 | 1313.64 ± 21.2% | not timed | not timed | 1107.39 ± 0.1% | 59.64 ± 3.8% | not timed | not timed | 1315.01 ± 70.9% | | 1.00 | 1.19 | 22.03 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 763.08 ± 0.1% | not timed | not timed | 437.49 ± 0.2% | 19.99 ± 1.4% | not timed | not timed | 762.57 ± 0.1% | | 1.00 | 1.74 | 38.18 |
| imported/mariomka/email | 92 | 31574.10 ± 1.3% | not timed | not timed | 33088.71 ± 1.0% | 42.23 ± 0.2% | not timed | not timed | 31657.55 ± 1.7% | | 1.00 | 0.95 | 747.75 |
| imported/mariomka/uri | 5301 | 6201.56 ± 1.8% | not timed | not timed | 6401.91 ± 0.9% | 42.45 ± 0.4% | not timed | not timed | 6230.92 ± 1.3% | | 1.00 | 0.97 | 146.11 |
| imported/mariomka/ip | 5 | 2888.90 ± 3.2% | not timed | not timed | 3056.32 ± 0.5% | 27.56 ± 0.2% | not timed | not timed | 2883.84 ± 5.1% | | 1.00 | 0.95 | 104.83 |
| imported/rsc/no-exponential | 0 | 827.90 ± 0.2% | not timed | not timed | 371.05 ± 0.1% | 29.57 ± 0.4% | not timed | not timed | 828.68 ± 0.2% | | 1.00 | 2.23 | 28.00 |
| imported/rsc/literal | 1 | 3053.66 ± 7.6% | not timed | not timed | 1761.00 ± 0.2% | 260.37 ± 10.8% | not timed | not timed | 3056.14 ± 5.4% | | 1.00 | 1.73 | 11.73 |
| imported/rsc/not-literal | 2 | 1183.65 ± 1.7% | not timed | not timed | 983.94 ± 0.1% | 59.46 ± 9.3% | not timed | not timed | 1183.91 ± 0.3% | | 1.00 | 1.20 | 19.91 |
| imported/rsc/match-class | 1 | 2295.73 ± 0.1% | not timed | not timed | 2196.00 ± 0.1% | 76.44 ± 8.2% | not timed | not timed | 2315.01 ± 2.1% | | 0.99 | 1.05 | 30.03 |
| imported/rsc/match-class-in-range | 1 | 2312.59 ± 0.1% | not timed | not timed | 2717.51 ± 0.2% | 78.46 ± 9.1% | not timed | not timed | 2321.03 ± 1.4% | | 1.00 | 0.85 | 29.47 |
| imported/rsc/match-class-unicode | 1 | 597.60 ± 0.2% | not timed | not timed | 509.80 ± 0.1% | 86.61 ± 0.3% | not timed | not timed | 596.28 ± 0.3% | | 1.00 | 1.17 | 6.90 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1899.50 ± 0.1% | not timed | not timed | 1017.63 ± 0.1% | 310.17 ± 0.9% | not timed | not timed | 1891.56 ± 0.2% | | 1.00 | 1.87 | 6.12 |
| imported/rsc/anchored-literal-long-non-match | 0 | 28392.34 ± 0.1% | not timed | not timed | 15256.10 ± 0.0% | 4685.22 ± 0.4% | not timed | not timed | 28338.74 ± 0.2% | | 1.00 | 1.86 | 6.06 |
| imported/rsc/anchored-literal-short-match | 4 | 943.00 ± 2.5% | not timed | not timed | 513.22 ± 0.1% | 107.67 ± 6.2% | not timed | not timed | 957.36 ± 8.4% | | 0.98 | 1.84 | 8.76 |
| imported/rsc/anchored-literal-long-match | 4 | 13920.75 ± 2.7% | not timed | not timed | 7728.14 ± 0.1% | 1609.60 ± 1.2% | not timed | not timed | 14412.68 ± 4.3% | | 0.97 | 1.80 | 8.65 |
| imported/rsc/one-pass-short | 17 | 517.75 ± 6.7% | not timed | not timed | 235.44 ± 0.1% | 40.44 ± 14.1% | not timed | not timed | 527.69 ± 0.4% | | 0.98 | 2.20 | 12.80 |
| imported/rsc/one-pass-short-not | 17 | 313.03 ± 2.0% | not timed | not timed | 254.30 ± 0.1% | 40.68 ± 18.4% | not timed | not timed | 313.13 ± 8.5% | | 1.00 | 1.23 | 7.70 |
| imported/rsc/one-pass-long-prefix | 26 | 479.64 ± 2.7% | not timed | not timed | 292.82 ± 0.1% | 134.14 ± 10.4% | not timed | not timed | 487.29 ± 3.9% | | 0.98 | 1.64 | 3.58 |
| imported/rsc/one-pass-long-prefix-not | 26 | 482.98 ± 8.5% | not timed | not timed | 293.20 ± 0.1% | 90.62 ± 12.8% | not timed | not timed | 481.60 ± 6.1% | | 1.00 | 1.65 | 5.33 |
| imported/rsc/long-needle1 | 31 | 24572.18 ± 0.1% | not timed | not timed | 20303.27 ± 0.1% | 5.11 ± 0.4% | not timed | not timed | 24575.64 ± 0.1% | | 1.00 | 1.21 | 4808.51 |
| imported/rsc/long-needle2 | 31 | 24579.22 ± 0.1% | not timed | not timed | 297.29 ± 0.2% | 5.11 ± 0.4% | not timed | not timed | 24587.37 ± 0.0% | | 1.00 | 82.68 | 4808.92 |
| imported/rsc/easy0-32 | 26 | 1846.18 ± 1.8% | not timed | not timed | 1846.59 ± 0.1% | 188.13 ± 12.5% | not timed | not timed | 1857.38 ± 0.6% | | 0.99 | 1.00 | 9.81 |
| imported/rsc/easy0-1k | 26 | 16024.12 ± 0.9% | not timed | not timed | 13699.92 ± 0.2% | 2803.63 ± 14.9% | not timed | not timed | 16016.29 ± 1.7% | | 1.00 | 1.17 | 5.72 |
| imported/rsc/easy0-32k | 26 | 24344.15 ± 0.0% | not timed | not timed | 20111.15 ± 0.1% | 21856.30 ± 15.0% | not timed | not timed | 24341.62 ± 1.2% | | 1.00 | 1.21 | 1.11 |
| imported/rsc/easy0-1mb | 26 | 24739.59 ± 0.0% | not timed | not timed | 20411.60 ± 0.0% | 39517.79 ± 0.2% | not timed | not timed | 24738.74 ± 0.0% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 901.42 ± 8.3% | not timed | not timed | 693.67 ± 0.2% | 178.30 ± 12.8% | not timed | not timed | 917.66 ± 2.9% | | 0.98 | 1.30 | 5.06 |
| imported/rsc/easy1-1k | 19 | 18397.94 ± 4.1% | not timed | not timed | 14163.21 ± 0.3% | 3017.75 ± 17.2% | not timed | not timed | 18436.06 ± 4.6% | | 1.00 | 1.30 | 6.10 |
| imported/rsc/easy1-32k | 19 | 575574.30 ± 0.5% | not timed | not timed | 445613.43 ± 0.0% | 23306.68 ± 20.9% | not timed | not timed | 572516.09 ± 2.4% | | 1.01 | 1.29 | 24.70 |
| imported/rsc/easy1-1mb | 19 | 18843961.98 ± 0.1% | not timed | not timed | 14245257.90 ± 0.2% | 39621.76 ± 0.1% | not timed | not timed | 18799517.52 ± 0.0% | | 1.00 | 1.32 | 475.60 |
| imported/rsc/medium-32 | 27 | 816.97 ± 5.2% | not timed | not timed | 678.41 ± 0.1% | 91.81 ± 8.1% | not timed | not timed | 817.72 ± 2.5% | | 1.00 | 1.20 | 8.90 |
| imported/rsc/medium-1k | 27 | 14608.60 ± 0.4% | not timed | not timed | 12066.07 ± 0.1% | 92.19 ± 0.2% | not timed | not timed | 14589.15 ± 0.3% | | 1.00 | 1.21 | 158.45 |
| imported/rsc/medium-32k | 27 | 454694.05 ± 0.3% | not timed | not timed | 379530.81 ± 0.1% | 64.29 ± 0.1% | not timed | not timed | 454638.70 ± 0.4% | | 1.00 | 1.20 | 7073.05 |
| imported/rsc/medium-1mb | 27 | 14574234.99 ± 0.5% | not timed | not timed | 12093401.30 ± 0.1% | 64.22 ± 0.3% | not timed | not timed | 14533892.30 ± 0.2% | | 1.00 | 1.21 | 226935.89 |
| imported/rsc/hard-32 | 58 | 438.32 ± 1.9% | not timed | not timed | 407.90 ± 0.1% | 63.20 ± 10.2% | not timed | not timed | 435.20 ± 0.2% | | 1.01 | 1.07 | 6.94 |
| imported/rsc/hard-1k | 27 | 14220.09 ± 0.2% | not timed | not timed | 12170.59 ± 0.2% | 52.45 ± 0.0% | not timed | not timed | 14145.33 ± 0.5% | | 1.01 | 1.17 | 271.13 |
| imported/rsc/hard-32k | 27 | 443244.09 ± 0.2% | not timed | not timed | 382243.54 ± 0.1% | 38.99 ± 0.5% | not timed | not timed | 438504.79 ± 0.1% | | 1.01 | 1.16 | 11369.29 |
| imported/rsc/hard-1mb | 51 | 8736099.13 ± 0.1% | not timed | not timed | 8065424.43 ± 0.0% | 39.18 ± 0.1% | not timed | not timed | 8678704.16 ± 0.3% | | 1.01 | 1.08 | 222946.60 |
| imported/rsc/reallyhard0-32 | 58 | 297.35 ± 2.6% | not timed | not timed | 255.34 ± 0.1% | 63.33 ± 8.1% | not timed | not timed | 295.99 ± 0.0% | | 1.00 | 1.16 | 4.70 |
| imported/rsc/reallyhard0-1k | 27 | 614.18 ± 0.5% | not timed | not timed | 577.26 ± 0.0% | 52.29 ± 0.2% | not timed | not timed | 606.83 ± 0.7% | | 1.01 | 1.06 | 11.75 |
| imported/rsc/reallyhard0-32k | 27 | 624.75 ± 0.7% | not timed | not timed | 594.97 ± 0.0% | 39.21 ± 0.1% | not timed | not timed | 617.68 ± 0.3% | | 1.01 | 1.05 | 15.93 |
| imported/rsc/reallyhard0-1mb | 51 | 624.70 ± 0.1% | not timed | not timed | 596.25 ± 0.3% | 39.18 ± 0.3% | not timed | not timed | 566.76 ± 0.1% | | 1.10 | 1.05 | 15.94 |
| imported/rsc/reallyreallyhard0-32 | 47 | 336.24 ± 6.7% | not timed | not timed | 218.85 ± 0.2% | 80.61 ± 8.6% | not timed | not timed | 338.06 ± 1.6% | | 0.99 | 1.54 | 4.17 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8068.63 ± 0.1% | not timed | not timed | 6740.25 ± 0.1% | 44.48 ± 0.2% | not timed | not timed | 8071.76 ± 0.2% | | 1.00 | 1.20 | 181.39 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23223.11 ± 0.1% | not timed | not timed | 19231.58 ± 0.0% | 33.46 ± 0.1% | not timed | not timed | 23234.98 ± 0.0% | | 1.00 | 1.21 | 694.10 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24657.66 ± 0.0% | not timed | not timed | 20329.93 ± 0.0% | 33.44 ± 0.2% | not timed | not timed | 24661.62 ± 0.0% | | 1.00 | 1.21 | 737.38 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 331.39 ± 1.4% | not timed | not timed | 241.90 ± 0.1% | 79.95 ± 5.6% | not timed | not timed | 332.32 ± 1.4% | | 1.00 | 1.37 | 4.15 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6933.13 ± 6.3% | not timed | not timed | 7298.53 ± 0.1% | 44.64 ± 0.1% | not timed | not timed | 6933.74 ± 0.1% | | 1.00 | 0.95 | 155.31 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22886.45 ± 0.0% | not timed | not timed | 19266.78 ± 0.1% | 33.50 ± 0.0% | not timed | not timed | 22882.15 ± 0.0% | | 1.00 | 1.19 | 683.20 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24620.14 ± 0.1% | not timed | not timed | 20322.97 ± 0.1% | 33.51 ± 0.1% | not timed | not timed | 24618.09 ± 0.0% | | 1.00 | 1.21 | 734.72 |
| imported/sherlock/name-sherlock | 776 | 22395.39 ± 9.4% | not timed | not timed | 19099.39 ± 0.1% | 11858.97 ± 18.1% | not timed | not timed | 22368.70 ± 2.4% | | 1.00 | 1.17 | 1.89 |
| imported/sherlock/name-holmes | 2766 | 16282.86 ± 1.4% | not timed | not timed | 16530.38 ± 0.2% | 4081.90 ± 2.9% | not timed | not timed | 16500.64 ± 1.5% | | 0.99 | 0.99 | 3.99 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22507.01 ± 1.9% | not timed | not timed | 19176.56 ± 0.1% | 10218.07 ± 16.3% | not timed | not timed | 22508.56 ± 1.8% | | 1.00 | 1.17 | 2.20 |
| imported/sherlock/name-sherlock-casei | 816 | 15189.30 ± 0.1% | not timed | not timed | 3847.11 ± 0.1% | 42.04 ± 0.1% | not timed | not timed | 15192.94 ± 0.0% | | 1.00 | 3.95 | 361.31 |
| imported/sherlock/name-holmes-casei | 2802 | 10744.41 ± 0.1% | not timed | not timed | 3250.39 ± 0.1% | 51.75 ± 0.4% | not timed | not timed | 10742.08 ± 0.1% | | 1.00 | 3.31 | 207.61 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12939.33 ± 0.0% | not timed | not timed | 3811.10 ± 0.0% | 42.01 ± 0.1% | not timed | not timed | 12940.63 ± 0.0% | | 1.00 | 3.40 | 308.01 |
| imported/sherlock/name-whitespace | 1461 | 17977.04 ± 1.6% | not timed | not timed | 15988.32 ± 0.1% | 8345.69 ± 23.8% | not timed | not timed | 18010.75 ± 1.5% | | 1.00 | 1.12 | 2.15 |
| imported/sherlock/name-alt1 | 1142 | 11464.21 ± 2.7% | not timed | not timed | 19750.54 ± 0.2% | 5661.56 ± 26.7% | not timed | not timed | 11433.82 ± 0.4% | | 1.00 | 0.58 | 2.02 |
| imported/sherlock/name-alt2 | 3542 | 9730.98 ± 0.1% | not timed | not timed | 3704.64 ± 0.2% | 41.51 ± 5.3% | not timed | not timed | 9733.34 ± 0.1% | | 1.00 | 2.63 | 234.41 |
| imported/sherlock/name-alt3 | 4507 | 6510.47 ± 0.2% | not timed | not timed | 3607.59 ± 0.4% | 13.44 ± 0.2% | not timed | not timed | 6516.47 ± 0.1% | | 1.00 | 1.80 | 484.23 |
| imported/sherlock/name-alt3-casei | 4593 | 2010.29 ± 9.7% | not timed | not timed | 330.33 ± 0.7% | 8.58 ± 1.1% | not timed | not timed | 2026.69 ± 7.1% | | 0.99 | 6.09 | 234.22 |
| imported/sherlock/name-alt4 | 3686 | 7276.78 ± 0.3% | not timed | not timed | 3782.57 ± 0.1% | 42.74 ± 0.5% | not timed | not timed | 7302.54 ± 0.2% | | 1.00 | 1.92 | 170.25 |
| imported/sherlock/name-alt4-casei | 4254 | 4079.38 ± 3.3% | not timed | not timed | 2794.26 ± 0.4% | 25.25 ± 0.3% | not timed | not timed | 4085.85 ± 2.5% | | 1.00 | 1.46 | 161.54 |
| imported/sherlock/name-alt5 | 4028 | 6827.61 ± 0.1% | not timed | not timed | 3667.51 ± 0.2% | 29.44 ± 0.8% | not timed | not timed | 6830.02 ± 0.1% | | 1.00 | 1.86 | 231.90 |
| imported/sherlock/name-alt5-casei | 4104 | 5019.17 ± 1.6% | not timed | not timed | 2364.19 ± 0.3% | 18.29 ± 0.1% | not timed | not timed | 5027.00 ± 0.6% | | 1.00 | 2.12 | 274.40 |
| imported/sherlock/no-match-uncommon | 0 | 24733.69 ± 0.1% | not timed | not timed | 20388.74 ± 0.2% | 36125.34 ± 0.1% | not timed | not timed | 24731.45 ± 0.1% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23293.17 ± 0.1% | not timed | not timed | 20397.61 ± 0.1% | 1218.73 ± 1.6% | not timed | not timed | 23299.16 ± 0.0% | | 1.00 | 1.14 | 19.11 |
| imported/sherlock/no-match-really-common | 0 | 18793.95 ± 0.2% | not timed | not timed | 20076.19 ± 5.7% | 1227.17 ± 1.2% | not timed | not timed | 18797.70 ± 1.6% | | 1.00 | 0.94 | 15.31 |
| imported/sherlock/the-lower | 21654 | 2396.07 ± 4.4% | not timed | not timed | 2927.46 ± 10.1% | 289.11 ± 25.9% | not timed | not timed | 2394.77 ± 5.9% | | 1.00 | 0.82 | 8.29 |
| imported/sherlock/the-upper | 2223 | 13749.62 ± 17.7% | not timed | not timed | 15299.39 ± 2.1% | 3124.03 ± 18.6% | not timed | not timed | 13754.99 ± 1.6% | | 1.00 | 0.90 | 4.40 |
| imported/sherlock/the-casei | 23961 | 2015.73 ± 6.2% | not timed | not timed | 1376.40 ± 2.0% | 48.48 ± 18.6% | not timed | not timed | 2047.50 ± 5.5% | | 0.98 | 1.46 | 41.58 |
| imported/sherlock/everything-greedy | 581881 | 313.90 ± 0.9% | not timed | not timed | 192.25 ± 0.1% | 39.74 ± 31.5% | not timed | not timed | 313.33 ± 0.6% | | 1.00 | 1.63 | 7.90 |
| imported/sherlock/everything-greedy-nl | 594933 | 509.06 ± 0.1% | not timed | not timed | 243.21 ± 0.1% | 45.00 ± 0.3% | not timed | not timed | 508.98 ± 0.1% | | 1.00 | 2.09 | 11.31 |
| imported/sherlock/letters | 447175 | 67.08 ± 7.5% | not timed | not timed | 37.11 ± 0.3% | 6.44 ± 8.2% | not timed | not timed | 67.31 ± 7.2% | | 1.00 | 1.81 | 10.42 |
| imported/sherlock/letters-upper | 14180 | 473.82 ± 1.4% | not timed | not timed | 367.76 ± 0.2% | 32.38 ± 19.3% | not timed | not timed | 478.48 ± 1.5% | | 0.99 | 1.29 | 14.63 |
| imported/sherlock/letters-lower | 432995 | 67.90 ± 1.3% | not timed | not timed | 38.13 ± 0.4% | 7.03 ± 45.4% | not timed | not timed | 68.05 ± 1.0% | | 1.00 | 1.78 | 9.65 |
| imported/sherlock/words | 447639 | 110.66 ± 1.0% | not timed | not timed | 88.42 ± 0.2% | 18.91 ± 17.5% | not timed | not timed | 111.03 ± 0.6% | | 1.00 | 1.25 | 5.85 |
| imported/sherlock/before-holmes | 4073 | 12002.06 ± 0.3% | not timed | not timed | 10856.39 ± 0.1% | 31.05 ± 0.2% | not timed | not timed | 12008.53 ± 0.1% | | 1.00 | 1.11 | 386.52 |
| imported/sherlock/before-after-holmes | 2593 | 12038.31 ± 0.2% | not timed | not timed | 11890.04 ± 0.6% | 31.19 ± 0.2% | not timed | not timed | 12049.95 ± 0.1% | | 1.00 | 1.01 | 386.00 |
| imported/sherlock/holmes-cochar-watson | 150 | 5921.02 ± 0.7% | not timed | not timed | 3413.54 ± 0.1% | 42.02 ± 1.2% | not timed | not timed | 5820.48 ± 0.2% | | 1.02 | 1.73 | 140.92 |
| imported/sherlock/holmes-coword-watson | 14309 | 1145.49 ± 0.4% | not timed | not timed | 1107.86 ± 0.1% | 9.00 ± 0.4% | not timed | not timed | 1143.28 ± 0.2% | | 1.00 | 1.03 | 127.22 |
| imported/sherlock/quotes | 14437 | 1772.98 ± 4.1% | not timed | not timed | 1894.08 ± 0.4% | 45.35 ± 0.1% | not timed | not timed | 1789.10 ± 2.1% | | 0.99 | 0.94 | 39.10 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20237.78 ± 0.1% | not timed | not timed | 17334.76 ± 0.2% | 49.93 ± 0.2% | not timed | not timed | 20227.89 ± 0.1% | | 1.00 | 1.17 | 405.30 |
| imported/sherlock/word-ending-n | 35297 | 507.36 ± 2.4% | not timed | not timed | 408.48 ± 0.8% | 31.94 ± 24.3% | not timed | not timed | 509.13 ± 3.4% | | 1.00 | 1.24 | 15.88 |
| imported/sherlock/repeated-class-negation | 2130 | 15605.55 ± 0.5% | not timed | not timed | 14124.19 ± 0.3% | 14.45 ± 0.3% | not timed | not timed | 15600.22 ± 0.1% | | 1.00 | 1.10 | 1080.34 |
| imported/sherlock/ing-suffix | 20547 | 582.51 ± 8.1% | not timed | not timed | 508.84 ± 1.0% | 36.73 ± 10.3% | not timed | not timed | 584.79 ± 1.1% | | 1.00 | 1.14 | 15.86 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1891.93 ± 3.4% | not timed | not timed | 3187.66 ± 0.6% | 27.23 ± 1.9% | not timed | not timed | 1909.84 ± 2.8% | | 0.99 | 0.59 | 69.47 |
| opt/accelerate/whole-line | 239963 | 535.00 ± 0.4% | not timed | not timed | 403.64 ± 0.2% | 103.01 ± 16.3% | not timed | not timed | 535.11 ± 0.3% | | 1.00 | 1.33 | 5.19 |
| opt/accelerate/non-dna | 16745 | 424.53 ± 0.6% | not timed | not timed | 411.83 ± 0.2% | 39.58 ± 24.3% | not timed | not timed | 426.22 ± 0.1% | | 1.00 | 1.03 | 10.73 |
| opt/backtrack/words-english | 40536 | 193.90 ± 1.4% | not timed | not timed | 120.40 ± 0.1% | 26.77 ± 8.7% | not timed | not timed | 193.84 ± 1.1% | | 1.00 | 1.61 | 7.24 |
| opt/fixed-length/too-small-ascii | 0 | 1497.56 ± 0.2% | not timed | not timed | 683.86 ± 0.5% | 100.34 ± 0.5% | not timed | not timed | 1498.31 ± 0.3% | | 1.00 | 2.19 | 14.93 |
| opt/fixed-length/too-big-ascii | 0 | 13371.68 ± 0.8% | not timed | not timed | 5740.83 ± 0.1% | 168.02 ± 0.4% | not timed | not timed | 13038.91 ± 0.3% | | 1.03 | 2.33 | 79.58 |
| opt/fixed-length/go33484-1 | 0 | 2547950.73 ± 3.3% | not timed | not timed | 1129477.04 ± 0.4% | 83897.05 ± 0.6% | not timed | not timed | 2512284.28 ± 0.7% | | 1.01 | 2.26 | 30.37 |
| opt/fixed-length/go33484-2 | 0 | 2544272.89 ± 0.3% | not timed | not timed | 1134289.70 ± 0.4% | 39638.23 ± 0.6% | not timed | not timed | 2515840.58 ± 0.2% | | 1.01 | 2.24 | 64.19 |
| opt/fixed-length/go33484-3 | 0 | 254678.13 ± 13.0% | not timed | not timed | 112082.55 ± 0.2% | 961.99 ± 0.3% | not timed | not timed | 255631.40 ± 0.5% | | 1.00 | 2.27 | 264.74 |
| opt/literal-alt/one-pattern | 1 | 641.29 ± 2.1% | not timed | not timed | 565.32 ± 0.1% | 0.58 ± 0.3% | not timed | not timed | 644.45 ± 1.8% | | 1.00 | 1.13 | 1102.43 |
| opt/onepass/fn-predicate | 916 | 497.37 ± 0.5% | not timed | not timed | 390.52 ± 0.2% | 249.65 ± 14.7% | not timed | not timed | 498.50 ± 0.4% | | 1.00 | 1.27 | 1.99 |
| opt/onepass/first-three-words-english | 35128 | 254.63 ± 1.5% | not timed | not timed | 249.24 ± 0.4% | 99.92 ± 8.9% | not timed | not timed | 257.02 ± 2.8% | | 0.99 | 1.02 | 2.55 |
| opt/prefilter/literal-english | 1 | 23814.44 ± 0.1% | not timed | not timed | 20382.12 ± 0.0% | 17537.76 ± 0.1% | not timed | not timed | 23816.29 ± 0.1% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 14003.33 ± 0.1% | not timed | not timed | 4082.52 ± 0.1% | 42.31 ± 0.0% | not timed | not timed | 13998.91 ± 0.1% | | 1.00 | 3.43 | 330.94 |
| opt/prefilter/literal-russian | 1 | 24688.44 ± 0.1% | not timed | not timed | 20384.90 ± 0.0% | 3088.89 ± 0.1% | not timed | not timed | 24693.76 ± 0.1% | | 1.00 | 1.21 | 7.99 |
| opt/prefilter/literal-casei-russian | 1 | 8132.06 ± 0.2% | not timed | not timed | 3805.08 ± 0.0% | 42.45 ± 0.1% | not timed | not timed | 8131.76 ± 0.2% | | 1.00 | 2.14 | 191.57 |
| opt/prefilter/rust-functions | 948 | 6923.68 ± 1.6% | not timed | not timed | 10144.76 ± 0.3% | 2136.64 ± 0.4% | not timed | not timed | 6928.53 ± 0.8% | | 1.00 | 0.68 | 3.24 |
| opt/reverse-anchored/word-end | 1 | 40278781.36 ± 0.2% | not timed | not timed | 24529419.80 ± 0.4% | 67.27 ± 0.5% | not timed | not timed | 40185701.82 ± 0.3% | | 1.00 | 1.64 | 598787.19 |
| opt/reverse-inner/holmes | 2593 | 12039.63 ± 0.1% | not timed | not timed | 11880.17 ± 0.4% | 31.15 ± 0.2% | not timed | not timed | 12051.11 ± 0.1% | | 1.00 | 1.01 | 386.49 |
| opt/reverse-inner/email | 47 | 44880.30 ± 1.9% | not timed | not timed | 43541.52 ± 1.0% | 41.41 ± 0.1% | not timed | not timed | 44903.20 ± 2.7% | | 1.00 | 1.03 | 1083.86 |
| opt/reverse-inner/factored-prefix | 3542 | 613.68 ± 2.0% | not timed | not timed | 576.23 ± 0.5% | 16.44 ± 0.8% | not timed | not timed | 613.92 ± 0.3% | | 1.00 | 1.07 | 37.34 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31353.50 ± 0.3% | not timed | not timed | 588.82 ± 0.1% | 97.61 ± 0.3% | not timed | not timed | 31365.08 ± 0.2% | | 1.00 | 53.25 | 321.22 |
| opt/reverse-inner/no-quadratic-forward | 0 | 707.90 ± 2.1% | not timed | not timed | 276.81 ± 0.1% | 31.07 ± 0.1% | not timed | not timed | 707.46 ± 2.0% | | 1.00 | 2.56 | 22.79 |
| opt/reverse-suffix/holmes | 4073 | 11995.42 ± 0.3% | not timed | not timed | 10868.69 ± 0.3% | 31.14 ± 0.1% | not timed | not timed | 12004.17 ± 0.1% | | 1.00 | 1.10 | 385.17 |
| opt/reverse-suffix/no-quadratic | 0 | 31359.21 ± 0.6% | not timed | not timed | 593.84 ± 0.9% | 97.99 ± 0.1% | not timed | not timed | 31344.83 ± 0.3% | | 1.00 | 52.81 | 320.02 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 215.77 ± 8.1% | not timed | not timed | 200.61 ± 0.2% | 17.41 ± 19.9% | not timed | not timed | 216.51 ± 1.7% | | 1.00 | 1.08 | 12.39 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 214.72 ± 7.9% | not timed | not timed | 199.47 ± 0.1% | 18.56 ± 20.7% | not timed | not timed | 213.48 ± 0.6% | | 1.01 | 1.08 | 11.57 |
| reported/i1095-word-repetition/unicode-search | 512 | 257.90 ± 32.8% | not timed | not timed | 0.76 ± 0.2% | 142.44 ± 1.1% | not timed | not timed | 256.70 ± 31.7% | | 1.00 | 341.46 | 1.81 |
| reported/i1095-word-repetition/ascii-search | 256 | 319.23 ± 3.0% | not timed | not timed | 291.65 ± 0.2% | 134.17 ± 8.7% | not timed | not timed | 319.48 ± 0.1% | | 1.00 | 1.09 | 2.38 |
| reported/i13-subset-regex/original-ascii | 4094 | 11463.12 ± 1.0% | not timed | not timed | 4640.08 ± 2.6% | 14.33 ± 0.1% | not timed | not timed | 11545.40 ± 1.6% | | 0.99 | 2.47 | 799.96 |
| reported/i13-subset-regex/original-unicode | 4094 | 11393.85 ± 1.4% | not timed | not timed | 324.54 ± 3.2% | 14.34 ± 0.2% | not timed | not timed | 11468.08 ± 1.6% | | 0.99 | 35.11 | 794.44 |
| reported/i13-subset-regex/big-ascii | 1955 | 10849.88 ± 0.5% | not timed | not timed | 88.38 ± 3.8% | 12.33 ± 0.1% | not timed | not timed | 10821.54 ± 2.1% | | 1.00 | 122.77 | 879.90 |
| reported/i13-subset-regex/big-unicode | 1955 | 10838.44 ± 0.6% | not timed | not timed | 16.08 ± 54.8% | 12.33 ± 0.0% | not timed | not timed | 10856.47 ± 1.8% | | 1.00 | 673.94 | 879.20 |
| reported/i13-subset-regex/huge-ascii | 55 | 10207.23 ± 0.7% | not timed | not timed | 15.09 ± 0.1% | 11.30 ± 0.1% | not timed | not timed | 10198.05 ± 1.8% | | 1.00 | 676.36 | 902.90 |
| reported/i13-subset-regex/huge-unicode | 55 | 10118.70 ± 0.6% | not timed | not timed | 15.11 ± 0.3% | 11.30 ± 0.1% | not timed | not timed | 10241.36 ± 1.1% | | 0.99 | 669.71 | 895.46 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 8.25 ± 0.1% | not timed | not timed | 15.03 ± 0.3% | 11.30 ± 1.1% | not timed | not timed | 8.21 ± 0.0% | | 1.00 | 0.55 | 0.73 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 8.26 ± 0.1% | not timed | not timed | 14.76 ± 0.3% | 11.31 ± 0.1% | not timed | not timed | 8.19 ± 0.1% | | 1.01 | 0.56 | 0.73 |
| reported/i787-keywords/ascii | 5674 | 578.74 ± 2.3% | not timed | not timed | 120.83 ± 0.2% | 8.94 ± 0.4% | not timed | not timed | 580.75 ± 1.3% | | 1.00 | 4.79 | 64.76 |
| reported/i787-keywords/opt-ascii | 5674 | 586.92 ± 3.4% | not timed | not timed | 261.87 ± 0.3% | 14.62 ± 33.3% | not timed | not timed | 581.04 ± 2.1% | | 1.01 | 2.24 | 40.15 |
| slow/quadratic-regex-1x | 100 | 8.28 ± 0.3% | not timed | not timed | 6.10 ± 0.1% | 0.06 ± 0.3% | not timed | not timed | 8.26 ± 0.4% | | 1.00 | 1.36 | 139.84 |
| slow/quadratic-regex-2x | 199 | 3.76 ± 0.1% | not timed | not timed | 3.06 ± 0.1% | 0.02 ± 0.3% | not timed | not timed | 3.75 ± 0.1% | | 1.00 | 1.23 | 246.53 |
| slow/quadratic-haystack-1x | 100 | 33.32 ± 1.8% | not timed | not timed | 12.42 ± 0.1% | 1.22 ± 7.8% | not timed | not timed | 33.32 ± 2.8% | | 1.00 | 2.68 | 27.32 |
| slow/quadratic-haystack-2x | 200 | 30.47 ± 2.9% | not timed | not timed | 6.15 ± 0.2% | 0.65 ± 6.5% | not timed | not timed | 30.33 ± 1.2% | | 1.00 | 4.95 | 46.62 |
| unicode/codepoints/any-one | 1112064 | 406.14 ± 0.3% | not timed | not timed | 260.84 ± 0.2% | 23.46 ± 6.8% | not timed | not timed | 405.55 ± 0.5% | | 1.00 | 1.56 | 17.31 |
| unicode/codepoints/any-all | 4382592 | 279.99 ± 0.5% | not timed | not timed | 260.93 ± 0.4% | 163.66 ± 0.4% | not timed | not timed | 279.80 ± 0.5% | | 1.00 | 1.07 | 1.71 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.62 ± 0.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 626.09 ± 0.7% | not timed | not timed | 595.61 ± 0.4% | 181.41 ± 0.1% | not timed | not timed | 624.76 ± 0.7% | | 1.00 | 1.05 | 3.45 |
| unicode/overlapping-words/ascii | 6156 | 64.98 ± 0.3% | not timed | not timed | 47.61 ± 0.1% | 5.23 ± 0.8% | not timed | not timed | 65.08 ± 0.5% | | 1.00 | 1.36 | 12.43 |
| unicode/overlapping-words/english | 6156 | 33.07 ± 3.9% | not timed | not timed | 7.04 ± 0.1% | 3.17 ± 1.2% | not timed | not timed | 32.86 ± 3.6% | | 1.01 | 4.70 | 10.44 |
| unicode/overlapping-words/russian | 5710 | 13.92 ± 6.6% | not timed | not timed | 6.05 ± 0.2% | 8.26 ± 10.6% | not timed | not timed | 13.77 ± 0.1% | | 1.01 | 2.30 | 1.68 |
| unicode/word/boundary-any-english | 450561 | 143.23 ± 1.2% | not timed | not timed | 87.28 ± 0.4% | 16.25 ± 18.5% | not timed | not timed | 143.87 ± 1.3% | | 1.00 | 1.64 | 8.81 |
| unicode/word/boundary-long-english | 3466 | 627.03 ± 0.4% | not timed | not timed | 580.69 ± 0.3% | 42.83 ± 0.1% | not timed | not timed | 626.05 ± 0.1% | | 1.00 | 1.08 | 14.64 |
| unicode/word/around-holmes-english | 27 | 22436.36 ± 0.3% | not timed | not timed | 20170.24 ± 0.6% | 29.16 ± 0.3% | not timed | not timed | 22437.36 ± 0.2% | | 1.00 | 1.11 | 769.35 |
| wild/bibleref/long | 874 | 592.84 ± 0.3% | not timed | not timed | 570.21 ± 0.2% | 9.29 ± 0.2% | not timed | not timed | 592.19 ± 0.5% | | 1.00 | 1.04 | 63.80 |
| wild/bibleref/short | 30 | 36.63 ± 7.2% | not timed | not timed | 37.13 ± 0.5% | 19.44 ± 6.3% | not timed | not timed | 37.18 ± 9.2% | | 0.99 | 0.99 | 1.88 |
| wild/bibleref/line | 874 | 555.35 ± 2.6% | not timed | not timed | 264.77 ± 0.1% | 11.06 ± 2.0% | not timed | not timed | 555.28 ± 0.5% | | 1.00 | 2.10 | 50.21 |
| wild/caddy/caddy | 6 | 516.83 ± 1.5% | not timed | not timed | 294.87 ± 0.1% | 83.76 ± 7.4% | not timed | not timed | 530.44 ± 2.6% | | 0.97 | 1.75 | 6.17 |
| wild/dot-star-capture/rust-src-tools | 6 | 1568.76 ± 0.6% | not timed | not timed | 387.56 ± 0.1% | 17.77 ± 0.1% | not timed | not timed | 1569.30 ± 1.0% | | 1.00 | 4.05 | 88.26 |
| wild/ruff/noqa | 84 | 545.73 ± 0.2% | not timed | not timed | 511.07 ± 0.4% | 22.43 ± 1.7% | not timed | not timed | 545.83 ± 0.2% | | 1.00 | 1.07 | 24.33 |
| wild/ruff/unnecessary-coding-comment | 16 | 1107.09 ± 0.5% | not timed | not timed | 742.98 ± 0.2% | 172.75 ± 12.0% | not timed | not timed | 1110.64 ± 0.5% | | 1.00 | 1.49 | 6.41 |
| wild/ruff/string-quote-prefix | 2972 | 1672.86 ± 1.3% | not timed | not timed | 556.55 ± 0.2% | 437.95 ± 31.6% | not timed | not timed | 1680.19 ± 1.1% | | 1.00 | 3.01 | 3.82 |
| wild/ruff/space-around-operator | 1224378 | 291.80 ± 2.0% | not timed | not timed | 228.71 ± 0.1% | 22.57 ± 1.7% | not timed | not timed | 290.92 ± 2.1% | | 1.00 | 1.28 | 12.93 |
| wild/ruff/shebang | 282 | 1178.95 ± 0.6% | not timed | not timed | 401.13 ± 0.1% | 136.04 ± 23.6% | not timed | not timed | 1179.98 ± 17.5% | | 1.00 | 2.94 | 8.67 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15901.25 ± 0.6% | not timed | not timed | 14552.52 ± 0.2% | 8611.41 ± 0.9% | not timed | not timed | 15905.78 ± 0.1% | | 1.00 | 1.09 | 1.85 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15272.97 ± 0.3% | not timed | not timed | 14101.96 ± 0.2% | 8211.02 ± 0.9% | not timed | not timed | 15280.12 ± 0.4% | | 1.00 | 1.08 | 1.86 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15529.16 ± 0.3% | not timed | not timed | 14446.85 ± 0.1% | 8392.66 ± 1.3% | not timed | not timed | 15511.24 ± 0.7% | | 1.00 | 1.07 | 1.85 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9784.09 ± 5.8% | not timed | not timed | 14494.72 ± 0.1% | 8427.45 ± 20.5% | not timed | not timed | 9795.88 ± 0.1% | | 1.00 | 0.68 | 1.16 |
| wild/url/search | 234965 | 488.22 ± 0.4% | not timed | not timed | 77.10 ± 0.2% | 3.02 ± 0.9% | not timed | not timed | 488.25 ± 0.6% | | 1.00 | 6.33 | 161.65 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 14.9% | not timed | not timed | 0.01 ± 1.7% | 0.01 ± 29.4% | not timed | not timed | 0.03 ± 2.8% | | 0.98 | 3.14 | 3.60 |
| dictionary/compile/english-15 | 1 | 0.41 ± 4.2% | not timed | not timed | 0.08 ± 0.9% | 0.13 ± 8.8% | not timed | not timed | 0.40 ± 4.8% | | 1.00 | 5.21 | 3.10 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.29 ± 11.9% | not timed | not timed | 0.02 ± 1.1% | 40.76 ± 17.8% | not timed | not timed | 0.30 ± 19.6% | | 0.98 | 13.59 | 0.0072 |
| reported/i1095-word-repetition/ascii-compile | 1 | 64.13 ± 2.3% | not timed | not timed | 12.55 ± 0.1% | 68.28 ± 26.3% | not timed | not timed | 64.92 ± 1.1% | | 0.99 | 5.11 | 0.94 |
| reported/i787-keywords/compile | 1 | 42.23 ± 7.8% | not timed | not timed | 2.63 ± 0.9% | 21.32 ± 31.2% | not timed | not timed | 42.57 ± 0.6% | | 0.99 | 16.05 | 1.98 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 517.39 ± 12.8% | not timed | not timed | 145.62 ± 0.2% | 699.78 ± 15.7% | not timed | not timed | 524.49 ± 3.3% | | 0.99 | 3.55 | 0.74 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 56.66 ± 7.3% | not timed | not timed | 4.91 ± 1.1% | 54.24 ± 9.0% | not timed | not timed | 58.22 ± 10.8% | | 0.97 | 11.53 | 1.04 |
| unicode/compile/one-letter | 53 | 8.00 ± 13.3% | not timed | not timed | 5.55 ± 0.5% | 80.37 ± 5.9% | not timed | not timed | 8.08 ± 3.5% | | 0.99 | 1.44 | 0.0995 |
| unicode/compile/fifty-letters | 1 | 1.34 ± 17.2% | not timed | not timed | 0.11 ± 0.4% | 75.22 ± 9.8% | not timed | not timed | 1.36 ± 2.5% | | 0.98 | 11.79 | 0.0178 |
| unicode/compile/fifty-letters-ascii | 1 | 306.32 ± 4.5% | not timed | not timed | 59.97 ± 0.2% | 235.47 ± 18.7% | not timed | not timed | 309.51 ± 4.4% | | 0.99 | 5.11 | 1.30 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 456.53 ± 4.8% | not timed | not timed | 45.03 ± 0.7% | 786.89 ± 11.1% | not timed | not timed | 465.80 ± 8.8% | | 0.98 | 10.14 | 0.58 |
| unicode/compile/match-every-line-ascii | 4 | 855.41 ± 4.5% | not timed | not timed | 184.00 ± 0.3% | 796.89 ± 9.6% | not timed | not timed | 868.56 ± 8.3% | | 0.98 | 4.65 | 1.07 |
| unicode/compile/negated-class-matches-codepoint | 1 | 410.82 ± 2.9% | not timed | not timed | 47.99 ± 0.3% | 1472.42 ± 1.8% | not timed | not timed | 418.12 ± 3.1% | | 0.98 | 8.56 | 0.28 |
| wild/bibleref/compile | 3 | 7.23 ± 3.7% | not timed | not timed | 2.39 ± 0.8% | 39.36 ± 13.4% | not timed | not timed | 7.28 ± 4.4% | | 0.99 | 3.02 | 0.18 |
| wild/url/compile | 1 | 0.72 ± 1.2% | not timed | not timed | 0.16 ± 0.6% | 0.47 ± 23.8% | not timed | not timed | 0.72 ± 1.5% | | 1.00 | 4.54 | 1.54 |

