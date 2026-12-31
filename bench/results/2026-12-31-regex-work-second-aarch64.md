# bench-regex

| Field | Value |
|---|---|
| Commit | 2d4888da |
| Version | v0.14.0+40 |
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
| literal: a word | 217 | 21865.49 ± 0.0% | 12526.65 ± 0.3% | 41.22 ± 0.2% | 19129.54 ± 0.1% | 12203.13 ± 1.6% | 20.43 ± 0.3% | 127.43 ± 0.1% | 21865.86 ± 0.2% | 1.75 | 1.00 | 1.14 | 1.79 |
| literal: a word that is not there | 0 | 24695.47 ± 0.0% | 11777.54 ± 0.2% | 41.07 ± 0.2% | 20382.18 ± 0.1% | 28759.48 ± 0.3% | 20.20 ± 0.0% | 122.11 ± 0.2% | 24697.65 ± 0.0% | 2.10 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7129.35 ± 0.9% | 2152.77 ± 1.4% | 19.68 ± 1.4% | 3836.42 ± 0.3% | 29.40 ± 2.1% | 6.28 ± 0.0% | 10.14 ± 3.8% | 7098.16 ± 0.5% | 3.31 | 1.00 | 1.86 | 242.51 |
| literal: a word in any case | 217 | 14270.37 ± 0.2% | 2336.90 ± 2.4% | 28.97 ± 0.2% | 3839.28 ± 0.1% | 55.74 ± 1.6% | refused | differs | 14273.70 ± 0.1% | 6.11 | 1.00 | 3.72 | 256.01 |
| literal: an href attribute | 33 | 19090.40 ± 0.6% | 625.82 ± 0.2% | 38.53 ± 0.5% | 18117.98 ± 0.7% | 2270.16 ± 7.2% | 15.47 ± 0.3% | 112.79 ± 0.3% | 19050.98 ± 0.1% | 30.50 | 1.00 | 1.05 | 8.41 |
| literal: a word, second text | 123 | 22786.58 ± 0.1% | 6557.13 ± 3.6% | 40.35 ± 0.4% | 18946.17 ± 0.0% | 9613.71 ± 8.4% | 23.86 ± 0.1% | 109.25 ± 0.5% | 22783.59 ± 0.1% | 3.48 | 1.00 | 1.20 | 2.37 |
| class: two capitalized words | 1331 | 1265.51 ± 0.7% | 626.83 ± 0.2% | 38.44 ± 0.9% | 569.19 ± 0.2% | 51.77 ± 0.7% | 17.24 ± 0.3% | 97.18 ± 0.2% | 1274.56 ± 1.1% | 2.02 | 0.99 | 2.22 | 24.44 |
| class: a word that ends in ing | 3399 | 591.52 ± 0.2% | 589.31 ± 0.3% | 26.11 ± 0.1% | 532.58 ± 0.2% | 37.66 ± 15.1% | 9.51 ± 0.1% | 28.35 ± 0.3% | 592.92 ± 0.4% | 1.00 | 1.00 | 1.11 | 15.71 |
| class: a word in capitals | 2332 | 1789.65 ± 0.4% | 622.82 ± 0.3% | 40.66 ± 0.1% | 556.51 ± 0.2% | 55.19 ± 0.1% | 19.79 ± 0.0% | 120.28 ± 0.4% | 1801.58 ± 1.3% | 2.87 | 0.99 | 3.22 | 32.43 |
| class: a number | 8288 | 3565.70 ± 0.2% | 836.43 ± 0.1% | 40.07 ± 0.1% | 1925.52 ± 0.3% | 52.58 ± 16.3% | 0.65 ± 0.0% | 83.15 ± 1.1% | 3574.55 ± 1.0% | 4.26 | 1.00 | 1.85 | 67.81 |
| class: two capitalized words, second text | 5359 | 538.18 ± 0.7% | 542.86 ± 0.4% | 34.66 ± 0.2% | 476.98 ± 0.2% | 43.35 ± 17.5% | 19.86 ± 0.2% | 90.25 ± 0.2% | 539.71 ± 1.0% | 0.99 | 1.00 | 1.13 | 12.42 |
| other: a word between two words | 6104 | 795.21 ± 0.5% | 628.22 ± 0.1% | 34.23 ± 0.2% | 778.46 ± 0.5% | 133.89 ± 11.4% | 13.23 ± 0.1% | 100.75 ± 0.2% | 797.84 ± 0.8% | 1.27 | 1.00 | 1.02 | 5.94 |
| other: a number before a unit, second text | 1481 | 7830.43 ± 0.6% | 1381.90 ± 0.4% | 38.93 ± 0.2% | 7510.41 ± 0.3% | 52.57 ± 14.6% | 21.21 ± 0.1% | 95.12 ± 0.1% | 7804.69 ± 0.7% | 5.67 | 1.00 | 1.04 | 148.94 |
| other: a heading's start tag | 110 | 16131.00 ± 0.1% | 747.31 ± 0.5% | 40.29 ± 0.4% | 1774.75 ± 0.3% | 1659.49 ± 6.3% | 18.94 ± 0.4% | 128.70 ± 0.1% | 16172.35 ± 0.2% | 21.59 | 1.00 | 9.09 | 9.72 |
| other: a whole word | 217 | 18846.16 ± 0.3% | 616.49 ± 0.2% | 39.45 ± 0.3% | 16187.60 ± 0.1% | 65.66 ± 0.1% | 17.70 ± 0.0% | 76.67 ± 0.2% | 18853.59 ± 0.3% | 30.57 | 1.00 | 1.16 | 287.04 |
| other: a line's first word, second text | 3716 | 3455.84 ± 3.4% | 620.93 ± 0.3% | 43.29 ± 0.2% | 2225.26 ± 0.4% | 83.34 ± 5.0% | refused | refused | 3511.95 ± 3.6% | 5.57 | 0.98 | 1.55 | 41.47 |
| other: fourteen octets before an x | 87 | 28707.34 ± 0.4% | 334.93 ± 0.2% | 10.74 ± 0.1% | 4427.66 ± 0.3% | 13.26 ± 0.2% | differs | 25.95 ± 0.3% | 28682.62 ± 1.2% | 85.71 | 1.00 | 6.48 | 2164.37 |
| other: a Greek word | 21815 | 544.85 ± 0.1% | 413.24 ± 0.2% | 50.53 ± 0.1% | 300.92 ± 0.4% | 54.32 ± 2.4% | differs | refused | 545.29 ± 0.3% | 1.32 | 1.00 | 1.81 | 10.03 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.23 ± 0.2% | 33.16 ± 0.1% | 1.30 ± 0.2% | 19.18 ± 0.2% | 3.45 ± 0.2% | differs | 5.77 ± 0.4% | 33.25 ± 0.4% | 1.00 | 1.00 | 1.73 | 9.65 |
| a UUID | 32895 | 28.12 ± 0.9% | 28.02 ± 0.1% | 1.07 ± 0.2% | 14.66 ± 0.1% | 3.46 ± 0.3% | 0.86 ± 0.1% | 4.70 ± 1.0% | 28.11 ± 0.3% | 1.00 | 1.00 | 1.92 | 8.12 |
| an IPv4 address | 33176 | 43.87 ± 0.2% | 43.98 ± 0.3% | 2.94 ± 0.2% | 28.60 ± 0.3% | 8.37 ± 0.1% | differs | 5.94 ± 0.6% | 43.95 ± 0.4% | 1.00 | 1.00 | 1.53 | 5.24 |
| a date and time | 32954 | 38.62 ± 0.2% | 38.70 ± 0.1% | 2.15 ± 0.3% | 21.18 ± 0.1% | 9.33 ± 0.1% | 1.53 ± 0.0% | 9.70 ± 0.2% | 38.80 ± 0.3% | 1.00 | 1.00 | 1.82 | 4.14 |
| a field path | 32606 | 36.99 ± 0.3% | 37.15 ± 0.2% | 1.49 ± 0.3% | 22.86 ± 0.1% | 4.32 ± 0.1% | differs | 3.97 ± 0.6% | 37.02 ± 0.6% | 1.00 | 1.00 | 1.62 | 8.56 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 13.85 ± 0.2% | 13.96 ± 0.1% | 13.89 ± 0.1% | 13.47 ± 0.1% | 6.63 ± 1.0% | 1.16 ± 0.5% | none | 13.93 ± 0.2% | 0.99 | 0.99 | 1.03 | 2.09 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 291.13 ± 0.7% | 291.55 ± 0.9% | 339.93 ± 0.1% | 111.21 ± 0.3% | 284.64 ± 1.3% | 590.94 ± 0.3% | 4520.64 ± 4.7% | 291.97 ± 0.5% | 1.00 | 1.00 | 2.62 | 1.02 |
| a UUID | 62 | 209.39 ± 0.3% | 209.51 ± 0.2% | 233.18 ± 0.1% | 56.28 ± 1.2% | 131.92 ± 1.1% | 237.42 ± 1.5% | 5738.59 ± 0.4% | 209.51 ± 0.4% | 1.00 | 1.00 | 3.72 | 1.59 |
| an IPv4 address | 29 | 518.16 ± 0.6% | 518.52 ± 0.8% | 691.83 ± 0.3% | 97.57 ± 0.2% | 176.73 ± 0.7% | 397.38 ± 0.1% | 10117.89 ± 3.8% | 518.46 ± 0.6% | 1.00 | 1.00 | 5.31 | 2.93 |
| a date and time | 56 | 323.88 ± 0.5% | 324.09 ± 0.3% | 384.24 ± 0.1% | 92.36 ± 0.8% | 185.72 ± 0.9% | 401.98 ± 0.4% | 6812.95 ± 1.6% | 323.58 ± 0.3% | 1.00 | 1.00 | 3.51 | 1.74 |
| a field path | 39 | 313.56 ± 0.5% | 313.40 ± 0.5% | 369.69 ± 0.2% | 102.67 ± 2.1% | 264.36 ± 1.6% | 660.40 ± 6.5% | 5875.62 ± 0.3% | 313.70 ± 0.5% | 1.00 | 1.00 | 3.05 | 1.19 |
| literal: a word | 7 | 719.10 ± 1.0% | 774.34 ± 0.3% | 1214.70 ± 1.1% | 619.54 ± 0.4% | 835.22 ± 1.0% | 1237.13 ± 0.6% | 33978.72 ± 0.3% | 715.84 ± 1.1% | 0.93 | 1.00 | 1.16 | 0.86 |
| literal: a word that is not there | 8 | 679.48 ± 0.6% | 731.69 ± 1.4% | 1126.12 ± 1.1% | 560.62 ± 0.3% | 790.19 ± 0.7% | 1163.89 ± 0.2% | 33461.95 ± 0.2% | 679.17 ± 0.3% | 0.93 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 26 | 285.50 ± 0.5% | 429.12 ± 0.5% | 539.22 ± 0.2% | 56.13 ± 0.5% | 314.87 ± 1.4% | 457.20 ± 0.3% | 21826.65 ± 1.0% | 285.67 ± 0.4% | 0.67 | 1.00 | 5.09 | 0.91 |
| literal: a word in any case | 11 | 542.73 ± 0.2% | 579.74 ± 0.4% | 802.32 ± 0.3% | 18.17 ± 1.5% | 870.91 ± 0.3% | refused | 29366.18 ± 0.3% | 543.59 ± 0.1% | 0.94 | 1.00 | 29.87 | 0.62 |
| literal: an href attribute | 12 | 378.76 ± 0.3% | 389.78 ± 0.1% | 480.51 ± 0.1% | 44.22 ± 0.4% | 635.11 ± 1.3% | 1030.82 ± 0.4% | 26620.30 ± 0.1% | 379.02 ± 0.1% | 0.97 | 1.00 | 8.57 | 0.60 |
| literal: a word, second text | 10 | 614.93 ± 0.7% | 668.98 ± 0.6% | 980.06 ± 0.6% | 523.62 ± 0.2% | 700.92 ± 1.8% | 1051.62 ± 0.6% | 32528.23 ± 0.2% | 614.25 ± 0.6% | 0.92 | 1.00 | 1.17 | 0.88 |
| class: two capitalized words | 23 | 532.36 ± 0.9% | 557.33 ± 0.5% | 764.53 ± 0.1% | 128.05 ± 0.1% | 667.26 ± 1.3% | 996.83 ± 0.6% | 7841.79 ± 3.5% | 532.26 ± 0.9% | 0.96 | 1.00 | 4.16 | 0.80 |
| class: a word that ends in ing | 9 | 689.88 ± 0.4% | 761.07 ± 0.4% | 1202.82 ± 0.8% | 170.70 ± 0.9% | 977.42 ± 0.7% | 1510.44 ± 0.6% | 20388.60 ± 1.9% | 689.53 ± 0.6% | 0.91 | 1.00 | 4.04 | 0.71 |
| class: a word in capitals | 16 | 646.81 ± 0.4% | 684.77 ± 0.8% | 1029.15 ± 0.4% | 175.52 ± 1.0% | 970.16 ± 0.8% | 1376.91 ± 0.4% | 10351.55 ± 0.3% | 647.71 ± 0.2% | 0.94 | 1.00 | 3.69 | 0.67 |
| class: a number | 6 | 844.27 ± 0.0% | 910.56 ± 0.7% | 1625.25 ± 0.2% | 47.45 ± 1.0% | 1788.14 ± 1.2% | 2518.31 ± 0.6% | 29523.86 ± 0.1% | 845.32 ± 0.1% | 0.93 | 1.00 | 17.79 | 0.47 |
| class: two capitalized words, second text | 23 | 532.53 ± 0.1% | 558.41 ± 0.3% | 764.75 ± 0.2% | 127.27 ± 1.3% | 665.04 ± 2.7% | 954.52 ± 0.2% | 7836.42 ± 0.2% | 532.67 ± 0.1% | 0.95 | 1.00 | 4.18 | 0.80 |
| other: a word between two words | 13 | 606.75 ± 0.5% | 630.53 ± 0.3% | 901.60 ± 0.1% | 168.48 ± 0.7% | 644.06 ± 1.2% | 1033.90 ± 2.2% | 18194.69 ± 2.0% | 606.13 ± 0.7% | 0.96 | 1.00 | 3.60 | 0.94 |
| other: a number before a unit, second text | 15 | 531.12 ± 0.3% | 579.78 ± 0.5% | 803.95 ± 0.4% | 45.42 ± 0.5% | 826.70 ± 0.9% | 1181.14 ± 0.3% | 20228.09 ± 3.3% | 531.19 ± 0.2% | 0.92 | 1.00 | 11.69 | 0.64 |
| other: a heading's start tag | 13 | 398.14 ± 0.4% | 405.42 ± 0.3% | 503.77 ± 0.2% | 42.59 ± 1.2% | 797.01 ± 47.3% | 1141.66 ± 0.8% | 23478.71 ± 1.3% | 397.20 ± 0.4% | 0.98 | 1.00 | 9.35 | 0.50 |
| other: a whole word | 11 | 640.62 ± 0.5% | 680.12 ± 0.2% | 1002.38 ± 0.2% | 150.52 ± 0.3% | 731.44 ± 0.8% | 1068.02 ± 0.4% | 33120.08 ± 0.2% | 640.54 ± 0.3% | 0.94 | 1.00 | 4.26 | 0.88 |
| other: a line's first word, second text | 17 | 640.33 ± 0.9% | 683.67 ± 0.4% | 1018.29 ± 0.2% | 164.98 ± 0.1% | 908.37 ± 1.5% | refused | refused | 641.19 ± 0.2% | 0.94 | 1.00 | 3.88 | 0.70 |
| other: fourteen octets before an x | 16 | 132.54 ± 0.3% | 181.96 ± 0.4% | 202.31 ± 0.3% | 16.04 ± 0.4% | 581.83 ± 2.2% | 528.08 ± 1.1% | 16781.20 ± 1.0% | 132.78 ± 0.2% | 0.73 | 1.00 | 8.26 | 0.23 |
| other: a Greek word | 8 | 620.75 ± 0.4% | 783.24 ± 0.8% | 1269.02 ± 1.4% | 53.71 ± 0.2% | 1786.36 ± 1.7% | 2219.80 ± 0.5% | refused | 622.45 ± 0.9% | 0.79 | 1.00 | 11.56 | 0.35 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22298.88 ± 0.2% | not timed | not timed | 17702.56 ± 0.2% | 2832.99 ± 18.4% | not timed | not timed | 22307.23 ± 0.1% | | 1.00 | 1.26 | 7.87 |
| 01-literal/sherlock-casei-en | 522 | 14019.16 ± 0.1% | not timed | not timed | 3606.08 ± 0.2% | 41.84 ± 0.1% | not timed | not timed | 14021.81 ± 0.0% | | 1.00 | 3.89 | 335.06 |
| 01-literal/sherlock-ru | 724 | 22313.75 ± 0.3% | not timed | not timed | 17955.09 ± 0.1% | 1860.05 ± 7.7% | not timed | not timed | 22350.39 ± 0.4% | | 1.00 | 1.24 | 12.00 |
| 01-literal/sherlock-casei-ru | 746 | 6172.91 ± 0.4% | not timed | not timed | 3386.51 ± 0.6% | 42.29 ± 6.1% | not timed | not timed | 6182.46 ± 0.3% | | 1.00 | 1.82 | 145.97 |
| 01-literal/sherlock-zh | 30 | 22882.25 ± 0.0% | not timed | not timed | 19785.90 ± 0.1% | 3035.03 ± 24.2% | not timed | not timed | 22884.81 ± 0.0% | | 1.00 | 1.16 | 7.54 |
| 02-literal-alternate/sherlock-en | 714 | 6876.41 ± 1.0% | not timed | not timed | 3797.50 ± 0.1% | 22.45 ± 4.0% | not timed | not timed | 6884.60 ± 0.8% | | 1.00 | 1.81 | 306.29 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2551.78 ± 15.5% | not timed | not timed | 795.16 ± 0.3% | 14.26 ± 0.5% | not timed | not timed | 2517.09 ± 6.1% | | 1.01 | 3.21 | 178.93 |
| 02-literal-alternate/sherlock-ru | 899 | 5790.02 ± 1.1% | not timed | not timed | 3198.00 ± 1.5% | 29.92 ± 0.3% | not timed | not timed | 5808.08 ± 0.5% | | 1.00 | 1.81 | 193.53 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2177.70 ± 5.2% | not timed | not timed | 1259.88 ± 0.4% | 11.92 ± 0.6% | not timed | not timed | 2209.68 ± 2.7% | | 0.99 | 1.73 | 182.75 |
| 02-literal-alternate/sherlock-zh | 207 | 7609.41 ± 0.2% | not timed | not timed | 3959.80 ± 0.0% | 42.09 ± 0.1% | not timed | not timed | 7609.93 ± 0.1% | | 1.00 | 1.92 | 180.77 |
| 03-date/ascii | 111817 | 139.53 ± 1.8% | not timed | not timed | 106.60 ± 0.1% | 0.30 ± 5.4% | not timed | not timed | 141.28 ± 1.5% | | 0.99 | 1.31 | 471.70 |
| 04-ruff-noqa/real | 84 | 546.83 ± 0.1% | not timed | not timed | 514.49 ± 0.2% | 23.81 ± 0.7% | not timed | not timed | 547.55 ± 0.1% | | 1.00 | 1.06 | 22.97 |
| 04-ruff-noqa/tweaked | 44 | 1027.82 ± 0.2% | not timed | not timed | 524.15 ± 0.2% | 460.48 ± 0.9% | not timed | not timed | 1027.97 ± 0.1% | | 1.00 | 1.96 | 2.23 |
| 05-lexer-veryl/single | 124800 | 7.25 ± 0.6% | not timed | not timed | 7.02 ± 0.5% | 0.30 ± 7.2% | not timed | not timed | 7.27 ± 0.8% | | 1.00 | 1.03 | 23.98 |
| 06-cloud-flare-redos/original | 107 | 467.03 ± 0.2% | not timed | not timed | 234.26 ± 0.1% | 29.10 ± 0.2% | not timed | not timed | 466.95 ± 0.3% | | 1.00 | 1.99 | 16.05 |
| 06-cloud-flare-redos/simplified-short | 102 | 467.07 ± 0.5% | not timed | not timed | 238.78 ± 0.1% | 31.25 ± 0.2% | not timed | not timed | 464.85 ± 1.6% | | 1.00 | 1.96 | 14.94 |
| 06-cloud-flare-redos/simplified-long | 10000 | 563.74 ± 1.2% | not timed | not timed | 266.63 ± 0.2% | 32.94 ± 0.1% | not timed | not timed | 567.67 ± 0.4% | | 0.99 | 2.11 | 17.12 |
| 07-unicode-character-data/parse-line | 558784 | 280.21 ± 1.2% | not timed | not timed | 206.43 ± 0.1% | 56.55 ± 7.1% | not timed | not timed | 280.30 ± 1.7% | | 1.00 | 1.36 | 4.96 |
| 08-words/all-english | 56691 | 141.01 ± 1.3% | not timed | not timed | 86.49 ± 0.3% | 16.27 ± 10.6% | not timed | not timed | 141.98 ± 0.7% | | 0.99 | 1.63 | 8.67 |
| 08-words/long-english | 839 | 636.48 ± 0.2% | not timed | not timed | 576.75 ± 0.2% | 42.41 ± 0.3% | not timed | not timed | 636.23 ± 0.3% | | 1.00 | 1.10 | 15.01 |
| 09-aws-keys/full | 0 | 1088.28 ± 0.2% | not timed | not timed | 561.22 ± 0.5% | 77.18 ± 1.7% | not timed | not timed | 1088.18 ± 0.2% | | 1.00 | 1.94 | 14.10 |
| 09-aws-keys/quick | 0 | 1237.90 ± 0.6% | not timed | not timed | 1082.13 ± 0.2% | 467.26 ± 12.5% | not timed | not timed | 1241.54 ± 0.3% | | 1.00 | 1.14 | 2.65 |
| 10-bounded-repeat/letters-en | 1833 | 683.06 ± 3.1% | not timed | not timed | 493.26 ± 3.0% | 27.07 ± 0.6% | not timed | not timed | 688.14 ± 0.8% | | 0.99 | 1.38 | 25.23 |
| 10-bounded-repeat/letters-ru | 3475 | 564.78 ± 3.3% | not timed | not timed | 533.54 ± 6.6% | 29.32 ± 10.3% | not timed | not timed | 566.30 ± 3.4% | | 1.00 | 1.06 | 19.27 |
| 10-bounded-repeat/context | 53 | 137.77 ± 2.5% | not timed | not timed | 80.15 ± 0.6% | 26.45 ± 0.4% | not timed | not timed | 137.28 ± 2.5% | | 1.00 | 1.72 | 5.21 |
| 10-bounded-repeat/capitals | 11 | 649.73 ± 7.1% | not timed | not timed | 594.97 ± 0.7% | 46.53 ± 0.2% | not timed | not timed | 650.67 ± 6.8% | | 1.00 | 1.09 | 13.96 |
| 11-unstructured-to-json/extract | 600 | 111.07 ± 0.8% | not timed | not timed | 88.95 ± 0.1% | 58.92 ± 1.5% | not timed | not timed | 111.49 ± 0.6% | | 1.00 | 1.25 | 1.88 |
| 12-dictionary/single | 1 | 577.18 ± 2.0% | not timed | not timed | 540.64 ± 0.4% | 0.59 ± 0.1% | not timed | not timed | 583.77 ± 1.0% | | 0.99 | 1.07 | 983.80 |
| 14-quadratic/1x | 100 | 32.84 ± 0.2% | not timed | not timed | 12.34 ± 0.1% | 1.18 ± 3.7% | not timed | not timed | 32.84 ± 0.4% | | 1.00 | 2.66 | 27.92 |
| 14-quadratic/2x | 200 | 30.29 ± 0.2% | not timed | not timed | 6.15 ± 0.1% | 0.63 ± 0.9% | not timed | not timed | 30.26 ± 0.2% | | 1.00 | 4.93 | 48.01 |
| 14-quadratic/10x | 1000 | 17.57 ± 1.1% | not timed | not timed | 1.21 ± 0.0% | 0.14 ± 0.7% | not timed | not timed | 17.60 ± 0.2% | | 1.00 | 14.53 | 128.67 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.38 ± 0.9% | not timed | not timed | 0.39 ± 0.6% | 0.73 ± 1.9% | not timed | not timed | 1.38 ± 0.9% | | 1.00 | 3.51 | 1.89 |
| 04-ruff-noqa/compile-real | 1 | 124.88 ± 0.4% | not timed | not timed | 16.31 ± 0.6% | 186.36 ± 1.2% | not timed | not timed | 124.87 ± 1.5% | | 1.00 | 7.66 | 0.67 |
| 05-lexer-veryl/compile-single | 1 | 17.00 ± 2.6% | not timed | not timed | 3.11 ± 0.5% | 8.91 ± 2.9% | not timed | not timed | 17.00 ± 0.6% | | 1.00 | 5.46 | 1.91 |
| 07-unicode-character-data/compile | 1 | 136.44 ± 1.6% | not timed | not timed | 32.42 ± 0.5% | 48.75 ± 0.9% | not timed | not timed | 136.69 ± 0.3% | | 1.00 | 4.21 | 2.80 |
| 09-aws-keys/compile-full | 1 | 67.82 ± 2.4% | not timed | not timed | 9.68 ± 0.7% | 31.45 ± 3.1% | not timed | not timed | 67.97 ± 0.3% | | 1.00 | 7.01 | 2.16 |
| 09-aws-keys/compile-quick | 1 | 229.01 ± 0.3% | not timed | not timed | 58.01 ± 0.3% | 175.28 ± 3.7% | not timed | not timed | 229.20 ± 0.8% | | 1.00 | 3.95 | 1.31 |
| 10-bounded-repeat/compile-context | 1 | 91.60 ± 1.0% | not timed | not timed | 12.63 ± 0.4% | 21.29 ± 2.2% | not timed | not timed | 91.75 ± 0.6% | | 1.00 | 7.25 | 4.30 |
| 10-bounded-repeat/compile-capitals | 1 | 106.03 ± 2.3% | not timed | not timed | 9.15 ± 0.4% | 31.22 ± 26.1% | not timed | not timed | 106.01 ± 1.7% | | 1.00 | 11.58 | 3.40 |
| 11-unstructured-to-json/compile | 1 | 213.20 ± 0.5% | not timed | not timed | 50.91 ± 0.6% | 93.04 ± 1.3% | not timed | not timed | 213.17 ± 0.7% | | 1.00 | 4.19 | 2.29 |
| 12-dictionary/compile-single | 1 | 0.40 ± 2.3% | not timed | not timed | 0.08 ± 0.6% | 0.12 ± 10.8% | not timed | not timed | 0.40 ± 1.8% | | 1.00 | 5.13 | 3.42 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 10.21 ± 0.8% | not timed | not timed | 7.87 ± 0.1% | 0.77 ± 11.3% | not timed | not timed | 10.22 ± 1.3% | | 1.00 | 1.30 | 13.32 |
| dictionary/search/english-10 | 690 | 475.85 ± 6.7% | not timed | not timed | 195.46 ± 2.0% | 0.01 ± 0.2% | not timed | not timed | 480.12 ± 6.8% | | 0.99 | 2.43 | 43844.22 |
| dictionary/search/english-15 | 15 | 575.31 ± 1.4% | not timed | not timed | 545.78 ± 0.3% | 0.56 ± 0.2% | not timed | not timed | 580.64 ± 1.5% | | 0.99 | 1.05 | 1029.48 |
| folly/awyer-inn-busted | 1 | 32961.87 ± 0.1% | not timed | not timed | 148.25 ± 0.1% | 58.63 ± 0.2% | not timed | not timed | 32964.13 ± 0.1% | | 1.00 | 222.33 | 562.18 |
| folly/literal-never-match-rare | 0 | 24456.84 ± 0.9% | not timed | not timed | 20332.38 ± 0.1% | 38766.42 ± 0.5% | not timed | not timed | 24504.59 ± 0.4% | | 1.00 | 1.20 | 0.63 |
| folly/literal-never-match-frequent | 0 | 15016.37 ± 9.4% | not timed | not timed | 20282.59 ± 0.1% | 2015.86 ± 0.3% | not timed | not timed | 15211.20 ± 7.5% | | 0.99 | 0.74 | 7.45 |
| folly/literal-never-match-tricksy | 1 | 11210.39 ± 0.1% | not timed | not timed | 5872.77 ± 0.4% | 2900.38 ± 0.1% | not timed | not timed | 11210.76 ± 0.0% | | 1.00 | 1.91 | 3.87 |
| grep/every-line | 239963 | 1468.40 ± 3.2% | not timed | not timed | 1068.72 ± 0.1% | 421.95 ± 19.2% | not timed | not timed | 1474.14 ± 1.0% | | 1.00 | 1.37 | 3.48 |
| grep/long-words-ascii | 5073 | 583.41 ± 0.4% | not timed | not timed | 494.97 ± 0.4% | 59.70 ± 6.7% | not timed | not timed | 582.72 ± 0.1% | | 1.00 | 1.18 | 9.77 |
| imported/leipzig/twain | 811 | 22440.41 ± 1.6% | not timed | not timed | 19738.79 ± 0.4% | 12323.83 ± 8.7% | not timed | not timed | 22530.18 ± 0.6% | | 1.00 | 1.14 | 1.82 |
| imported/leipzig/twain-insensitive | 965 | 10158.04 ± 4.9% | not timed | not timed | 3974.60 ± 1.1% | 52.28 ± 0.1% | not timed | not timed | 10265.87 ± 4.4% | | 0.99 | 2.56 | 194.29 |
| imported/leipzig/shing | 1540 | 17065.07 ± 8.4% | not timed | not timed | 14384.81 ± 0.4% | 44.32 ± 0.1% | not timed | not timed | 17681.66 ± 5.2% | | 0.97 | 1.19 | 385.04 |
| imported/leipzig/huck-saw | 262 | 7793.07 ± 3.6% | not timed | not timed | 5258.56 ± 1.2% | 43.20 ± 8.3% | not timed | not timed | 8005.52 ± 2.2% | | 0.97 | 1.48 | 180.40 |
| imported/leipzig/word-ending-nn | 262 | 616.92 ± 1.1% | not timed | not timed | 592.12 ± 0.3% | 33.51 ± 0.2% | not timed | not timed | 612.92 ± 1.3% | | 1.01 | 1.04 | 18.41 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11518.52 ± 1.2% | not timed | not timed | 4685.98 ± 0.7% | 14.27 ± 1.7% | not timed | not timed | 11536.21 ± 1.6% | | 1.00 | 2.46 | 806.94 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7400.40 ± 3.0% | not timed | not timed | 5174.86 ± 1.8% | 22.40 ± 5.8% | not timed | not timed | 7603.40 ± 3.2% | | 0.97 | 1.43 | 330.39 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4019.80 ± 2.7% | not timed | not timed | 504.71 ± 0.7% | 14.20 ± 0.1% | not timed | not timed | 4020.29 ± 4.2% | | 1.00 | 7.96 | 283.02 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7066.85 ± 3.2% | not timed | not timed | 589.74 ± 0.7% | 14.64 ± 0.5% | not timed | not timed | 7108.23 ± 3.3% | | 0.99 | 11.98 | 482.55 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6925.17 ± 3.0% | not timed | not timed | 586.93 ± 0.3% | 12.31 ± 0.3% | not timed | not timed | 6952.54 ± 2.9% | | 1.00 | 11.80 | 562.55 |
| imported/leipzig/tom-river | 2 | 6268.60 ± 3.5% | not timed | not timed | 4978.42 ± 0.3% | 41.29 ± 0.1% | not timed | not timed | 6414.30 ± 2.8% | | 0.98 | 1.26 | 151.82 |
| imported/leipzig/ing | 78424 | 607.17 ± 0.9% | not timed | not timed | 550.81 ± 0.4% | 35.40 ± 4.2% | not timed | not timed | 609.21 ± 1.3% | | 1.00 | 1.10 | 17.15 |
| imported/leipzig/ing-whitespace | 55248 | 1897.83 ± 1.8% | not timed | not timed | 2241.30 ± 0.5% | 27.25 ± 3.5% | not timed | not timed | 1901.94 ± 1.1% | | 1.00 | 0.85 | 69.65 |
| imported/leipzig/awyer-inn | 209 | 6073.98 ± 1.2% | not timed | not timed | 3972.41 ± 1.1% | 29.94 ± 0.1% | not timed | not timed | 6109.69 ± 0.6% | | 0.99 | 1.53 | 202.89 |
| imported/leipzig/quotes-bounded | 8886 | 2449.53 ± 0.6% | not timed | not timed | 3058.13 ± 0.2% | 48.85 ± 0.4% | not timed | not timed | 2458.92 ± 1.0% | | 1.00 | 0.80 | 50.14 |
| imported/leipzig/non-ascii-alternate | 2 | 12104.41 ± 2.0% | not timed | not timed | 5340.75 ± 0.4% | 67.00 ± 0.1% | not timed | not timed | 12287.14 ± 1.8% | | 0.99 | 2.27 | 180.67 |
| imported/leipzig/math-symbols | 69 | 2757.13 ± 2.0% | not timed | not timed | 592.55 ± 0.5% | 46.96 ± 0.2% | not timed | not timed | 2743.00 ± 2.0% | | 1.01 | 4.65 | 58.72 |
| imported/leipzig/bounded-strings-ending-z | 0 | 613.74 ± 0.5% | not timed | not timed | 590.60 ± 1.3% | 30.83 ± 0.0% | not timed | not timed | 601.93 ± 0.6% | | 1.02 | 1.04 | 19.91 |
| imported/lh3lh3-reb/uri | 17549 | 1190.21 ± 0.3% | not timed | not timed | 1195.62 ± 0.3% | 35.26 ± 2.4% | not timed | not timed | 1191.62 ± 0.1% | | 1.00 | 1.00 | 33.75 |
| imported/lh3lh3-reb/email | 15057 | 1586.15 ± 0.3% | not timed | not timed | 1250.96 ± 43.6% | 39.44 ± 4.9% | not timed | not timed | 1585.18 ± 0.6% | | 1.00 | 1.27 | 40.21 |
| imported/lh3lh3-reb/date | 668 | 1301.67 ± 0.4% | not timed | not timed | 1111.30 ± 0.1% | 59.65 ± 3.8% | not timed | not timed | 1300.72 ± 0.6% | | 1.00 | 1.17 | 21.82 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 762.27 ± 0.1% | not timed | not timed | 440.92 ± 0.3% | 20.00 ± 1.4% | not timed | not timed | 761.57 ± 0.2% | | 1.00 | 1.73 | 38.11 |
| imported/mariomka/email | 92 | 31948.72 ± 2.0% | not timed | not timed | 33197.68 ± 1.0% | 42.34 ± 0.2% | not timed | not timed | 32231.25 ± 1.2% | | 0.99 | 0.96 | 754.57 |
| imported/mariomka/uri | 5301 | 6172.18 ± 34.9% | not timed | not timed | 6413.06 ± 73.8% | 42.68 ± 1.8% | not timed | not timed | 6214.02 ± 1.0% | | 0.99 | 0.96 | 144.61 |
| imported/mariomka/ip | 5 | 2919.79 ± 3.4% | not timed | not timed | 2988.35 ± 0.4% | 27.60 ± 0.4% | not timed | not timed | 2908.05 ± 5.0% | | 1.00 | 0.98 | 105.78 |
| imported/rsc/no-exponential | 0 | 826.95 ± 0.2% | not timed | not timed | 361.71 ± 0.9% | 29.32 ± 0.4% | not timed | not timed | 826.15 ± 0.1% | | 1.00 | 2.29 | 28.20 |
| imported/rsc/literal | 1 | 3037.77 ± 6.8% | not timed | not timed | 1722.12 ± 0.2% | 252.47 ± 13.2% | not timed | not timed | 3041.47 ± 5.0% | | 1.00 | 1.76 | 12.03 |
| imported/rsc/not-literal | 2 | 1174.60 ± 1.5% | not timed | not timed | 952.41 ± 0.2% | 59.27 ± 11.1% | not timed | not timed | 1171.20 ± 0.0% | | 1.00 | 1.23 | 19.82 |
| imported/rsc/match-class | 1 | 2323.57 ± 1.3% | not timed | not timed | 2127.12 ± 0.1% | 76.24 ± 8.2% | not timed | not timed | 2339.73 ± 0.1% | | 0.99 | 1.09 | 30.48 |
| imported/rsc/match-class-in-range | 1 | 2310.91 ± 0.1% | not timed | not timed | 2696.36 ± 0.2% | 78.07 ± 8.9% | not timed | not timed | 2310.42 ± 1.5% | | 1.00 | 0.86 | 29.60 |
| imported/rsc/match-class-unicode | 1 | 592.06 ± 0.2% | not timed | not timed | 511.10 ± 0.2% | 86.47 ± 0.3% | not timed | not timed | 593.27 ± 0.1% | | 1.00 | 1.16 | 6.85 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1890.75 ± 0.2% | not timed | not timed | 1010.80 ± 0.2% | 312.42 ± 0.6% | not timed | not timed | 1882.36 ± 0.3% | | 1.00 | 1.87 | 6.05 |
| imported/rsc/anchored-literal-long-non-match | 0 | 28421.76 ± 0.1% | not timed | not timed | 15052.94 ± 0.3% | 4627.92 ± 0.3% | not timed | not timed | 28239.56 ± 0.0% | | 1.01 | 1.89 | 6.14 |
| imported/rsc/anchored-literal-short-match | 4 | 910.35 ± 7.8% | not timed | not timed | 510.05 ± 0.2% | 106.49 ± 8.4% | not timed | not timed | 912.97 ± 7.6% | | 1.00 | 1.78 | 8.55 |
| imported/rsc/anchored-literal-long-match | 4 | 13867.93 ± 7.1% | not timed | not timed | 7602.29 ± 0.4% | 1578.25 ± 1.6% | not timed | not timed | 14166.68 ± 7.3% | | 0.98 | 1.82 | 8.79 |
| imported/rsc/one-pass-short | 17 | 517.50 ± 1.6% | not timed | not timed | 232.23 ± 0.1% | 38.57 ± 18.1% | not timed | not timed | 526.49 ± 0.1% | | 0.98 | 2.23 | 13.42 |
| imported/rsc/one-pass-short-not | 17 | 324.63 ± 1.9% | not timed | not timed | 251.49 ± 0.2% | 39.65 ± 15.6% | not timed | not timed | 327.50 ± 9.6% | | 0.99 | 1.29 | 8.19 |
| imported/rsc/one-pass-long-prefix | 26 | 473.76 ± 2.4% | not timed | not timed | 288.44 ± 0.1% | 125.69 ± 12.1% | not timed | not timed | 477.86 ± 1.6% | | 0.99 | 1.64 | 3.77 |
| imported/rsc/one-pass-long-prefix-not | 26 | 483.13 ± 2.0% | not timed | not timed | 287.22 ± 0.1% | 85.55 ± 12.1% | not timed | not timed | 483.55 ± 2.0% | | 1.00 | 1.68 | 5.65 |
| imported/rsc/long-needle1 | 31 | 24541.82 ± 0.1% | not timed | not timed | 20274.28 ± 0.1% | 5.10 ± 0.7% | not timed | not timed | 24545.61 ± 0.1% | | 1.00 | 1.21 | 4812.42 |
| imported/rsc/long-needle2 | 31 | 24551.39 ± 0.1% | not timed | not timed | 297.09 ± 5.5% | 5.10 ± 0.4% | not timed | not timed | 24559.38 ± 0.0% | | 1.00 | 82.64 | 4811.27 |
| imported/rsc/easy0-32 | 26 | 1796.25 ± 1.0% | not timed | not timed | 1780.82 ± 0.1% | 189.99 ± 11.4% | not timed | not timed | 1796.59 ± 6.3% | | 1.00 | 1.01 | 9.45 |
| imported/rsc/easy0-1k | 26 | 15893.16 ± 1.7% | not timed | not timed | 13587.49 ± 0.1% | 2599.85 ± 18.6% | not timed | not timed | 15898.76 ± 1.8% | | 1.00 | 1.17 | 6.11 |
| imported/rsc/easy0-32k | 26 | 24293.09 ± 0.1% | not timed | not timed | 20079.09 ± 0.0% | 21741.80 ± 24.1% | not timed | not timed | 24305.04 ± 1.2% | | 1.00 | 1.21 | 1.12 |
| imported/rsc/easy0-1mb | 26 | 24502.95 ± 0.1% | not timed | not timed | 20317.52 ± 0.1% | 39101.07 ± 0.3% | not timed | not timed | 24514.20 ± 0.1% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 939.82 ± 3.6% | not timed | not timed | 687.96 ± 0.1% | 173.28 ± 12.5% | not timed | not timed | 936.91 ± 2.1% | | 1.00 | 1.37 | 5.42 |
| imported/rsc/easy1-1k | 19 | 19329.13 ± 2.3% | not timed | not timed | 14055.20 ± 0.1% | 3031.14 ± 20.9% | not timed | not timed | 19266.28 ± 0.8% | | 1.00 | 1.38 | 6.38 |
| imported/rsc/easy1-32k | 19 | 605362.54 ± 7.6% | not timed | not timed | 433892.96 ± 0.1% | 23421.36 ± 21.3% | not timed | not timed | 604823.00 ± 0.5% | | 1.00 | 1.40 | 25.85 |
| imported/rsc/easy1-1mb | 19 | 19359382.99 ± 0.6% | not timed | not timed | 14178065.87 ± 0.1% | 39586.84 ± 0.1% | not timed | not timed | 19332293.28 ± 1.0% | | 1.00 | 1.37 | 489.04 |
| imported/rsc/medium-32 | 27 | 857.79 ± 1.8% | not timed | not timed | 674.08 ± 0.0% | 91.29 ± 8.5% | not timed | not timed | 855.79 ± 1.8% | | 1.00 | 1.27 | 9.40 |
| imported/rsc/medium-1k | 27 | 15402.47 ± 0.3% | not timed | not timed | 11878.37 ± 0.1% | 92.23 ± 0.1% | not timed | not timed | 15358.36 ± 0.2% | | 1.00 | 1.30 | 167.01 |
| imported/rsc/medium-32k | 27 | 478999.16 ± 0.3% | not timed | not timed | 366285.94 ± 0.1% | 64.18 ± 0.5% | not timed | not timed | 476831.07 ± 0.3% | | 1.00 | 1.31 | 7463.92 |
| imported/rsc/medium-1mb | 27 | 15382689.24 ± 0.1% | not timed | not timed | 11877888.59 ± 0.1% | 64.32 ± 0.2% | not timed | not timed | 15347681.52 ± 0.7% | | 1.00 | 1.30 | 239167.40 |
| imported/rsc/hard-32 | 58 | 447.90 ± 1.8% | not timed | not timed | 404.90 ± 0.0% | 63.36 ± 9.9% | not timed | not timed | 446.69 ± 0.4% | | 1.00 | 1.11 | 7.07 |
| imported/rsc/hard-1k | 27 | 14853.82 ± 0.2% | not timed | not timed | 12079.27 ± 0.1% | 52.14 ± 0.1% | not timed | not timed | 14755.89 ± 0.5% | | 1.01 | 1.23 | 284.91 |
| imported/rsc/hard-32k | 27 | 465782.71 ± 0.3% | not timed | not timed | 377868.48 ± 0.1% | 39.08 ± 0.2% | not timed | not timed | 461538.56 ± 0.2% | | 1.01 | 1.23 | 11918.96 |
| imported/rsc/hard-1mb | 51 | 8931933.69 ± 0.3% | not timed | not timed | 8061262.62 ± 0.0% | 39.15 ± 0.1% | not timed | not timed | 8928845.13 ± 0.2% | | 1.00 | 1.11 | 228163.39 |
| imported/rsc/reallyhard0-32 | 58 | 298.68 ± 2.4% | not timed | not timed | 256.19 ± 0.3% | 62.92 ± 8.3% | not timed | not timed | 297.12 ± 0.5% | | 1.01 | 1.17 | 4.75 |
| imported/rsc/reallyhard0-1k | 27 | 612.32 ± 0.1% | not timed | not timed | 572.23 ± 0.2% | 52.27 ± 0.1% | not timed | not timed | 606.40 ± 0.2% | | 1.01 | 1.07 | 11.72 |
| imported/rsc/reallyhard0-32k | 27 | 622.39 ± 0.2% | not timed | not timed | 596.60 ± 0.2% | 39.13 ± 0.1% | not timed | not timed | 616.27 ± 0.1% | | 1.01 | 1.04 | 15.91 |
| imported/rsc/reallyhard0-1mb | 51 | 624.42 ± 0.1% | not timed | not timed | 598.01 ± 0.5% | 38.98 ± 0.0% | not timed | not timed | 609.50 ± 0.0% | | 1.02 | 1.04 | 16.02 |
| imported/rsc/reallyreallyhard0-32 | 47 | 335.93 ± 1.2% | not timed | not timed | 216.73 ± 0.1% | 79.69 ± 7.0% | not timed | not timed | 338.47 ± 1.5% | | 0.99 | 1.55 | 4.22 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8096.11 ± 0.1% | not timed | not timed | 6783.13 ± 0.1% | 44.30 ± 0.1% | not timed | not timed | 8090.59 ± 0.3% | | 1.00 | 1.19 | 182.75 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23223.01 ± 0.0% | not timed | not timed | 19193.64 ± 0.0% | 33.42 ± 0.1% | not timed | not timed | 23223.03 ± 0.0% | | 1.00 | 1.21 | 694.85 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24636.21 ± 0.0% | not timed | not timed | 20314.60 ± 0.0% | 33.46 ± 0.1% | not timed | not timed | 24640.60 ± 0.0% | | 1.00 | 1.21 | 736.39 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 326.79 ± 1.5% | not timed | not timed | 235.22 ± 2.2% | 79.53 ± 8.6% | not timed | not timed | 331.36 ± 1.4% | | 0.99 | 1.39 | 4.11 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6933.45 ± 0.1% | not timed | not timed | 7230.01 ± 1.8% | 44.43 ± 0.2% | not timed | not timed | 6949.54 ± 0.2% | | 1.00 | 0.96 | 156.06 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22837.02 ± 0.6% | not timed | not timed | 19206.57 ± 0.0% | 33.41 ± 0.3% | not timed | not timed | 22856.83 ± 0.0% | | 1.00 | 1.19 | 683.51 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24561.47 ± 0.0% | not timed | not timed | 20290.91 ± 0.0% | 33.48 ± 0.2% | not timed | not timed | 24564.90 ± 0.0% | | 1.00 | 1.21 | 733.71 |
| imported/sherlock/name-sherlock | 776 | 22277.55 ± 2.4% | not timed | not timed | 18992.30 ± 0.1% | 11569.88 ± 12.0% | not timed | not timed | 22275.34 ± 3.1% | | 1.00 | 1.17 | 1.93 |
| imported/sherlock/name-holmes | 2766 | 15526.84 ± 6.4% | not timed | not timed | 16471.86 ± 0.2% | 3954.95 ± 6.8% | not timed | not timed | 16267.85 ± 3.7% | | 0.95 | 0.94 | 3.93 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22389.87 ± 6.7% | not timed | not timed | 19133.29 ± 0.1% | 10208.99 ± 17.7% | not timed | not timed | 22393.84 ± 7.5% | | 1.00 | 1.17 | 2.19 |
| imported/sherlock/name-sherlock-casei | 816 | 15122.25 ± 0.0% | not timed | not timed | 3863.57 ± 0.0% | 41.87 ± 0.1% | not timed | not timed | 15125.24 ± 0.0% | | 1.00 | 3.91 | 361.20 |
| imported/sherlock/name-holmes-casei | 2802 | 10632.36 ± 0.0% | not timed | not timed | 3306.49 ± 0.1% | 52.45 ± 0.2% | not timed | not timed | 10634.12 ± 0.1% | | 1.00 | 3.22 | 202.70 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12895.01 ± 0.1% | not timed | not timed | 3812.54 ± 0.0% | 41.84 ± 0.1% | not timed | not timed | 12894.35 ± 0.0% | | 1.00 | 3.38 | 308.18 |
| imported/sherlock/name-whitespace | 1461 | 18034.01 ± 1.8% | not timed | not timed | 15850.08 ± 0.1% | 8404.77 ± 19.1% | not timed | not timed | 18000.59 ± 1.5% | | 1.00 | 1.14 | 2.15 |
| imported/sherlock/name-alt1 | 1142 | 11428.94 ± 0.4% | not timed | not timed | 19733.15 ± 0.1% | 5694.19 ± 24.2% | not timed | not timed | 11425.90 ± 2.4% | | 1.00 | 0.58 | 2.01 |
| imported/sherlock/name-alt2 | 3542 | 9643.59 ± 0.1% | not timed | not timed | 3689.75 ± 0.0% | 41.49 ± 5.4% | not timed | not timed | 9642.74 ± 0.1% | | 1.00 | 2.61 | 232.42 |
| imported/sherlock/name-alt3 | 4507 | 6478.20 ± 1.4% | not timed | not timed | 3595.69 ± 0.1% | 13.43 ± 0.1% | not timed | not timed | 6477.40 ± 0.2% | | 1.00 | 1.80 | 482.33 |
| imported/sherlock/name-alt3-casei | 4593 | 2034.74 ± 10.9% | not timed | not timed | 332.56 ± 0.7% | 8.54 ± 2.8% | not timed | not timed | 2040.97 ± 6.7% | | 1.00 | 6.12 | 238.20 |
| imported/sherlock/name-alt4 | 3686 | 7236.66 ± 0.2% | not timed | not timed | 3930.48 ± 0.1% | 42.85 ± 0.4% | not timed | not timed | 7243.45 ± 0.2% | | 1.00 | 1.84 | 168.88 |
| imported/sherlock/name-alt4-casei | 4254 | 4102.95 ± 2.6% | not timed | not timed | 2876.24 ± 0.6% | 25.13 ± 0.1% | not timed | not timed | 4100.65 ± 2.1% | | 1.00 | 1.43 | 163.27 |
| imported/sherlock/name-alt5 | 4028 | 6780.38 ± 0.1% | not timed | not timed | 3653.04 ± 0.1% | 29.76 ± 0.2% | not timed | not timed | 6781.08 ± 0.0% | | 1.00 | 1.86 | 227.84 |
| imported/sherlock/name-alt5-casei | 4104 | 5018.61 ± 2.2% | not timed | not timed | 2406.10 ± 0.4% | 18.27 ± 0.1% | not timed | not timed | 5005.22 ± 0.6% | | 1.00 | 2.09 | 274.72 |
| imported/sherlock/no-match-uncommon | 0 | 24708.47 ± 0.1% | not timed | not timed | 20377.69 ± 0.0% | 36092.56 ± 0.0% | not timed | not timed | 24712.47 ± 0.1% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23275.96 ± 0.0% | not timed | not timed | 20379.40 ± 0.1% | 1209.28 ± 1.8% | not timed | not timed | 23271.50 ± 0.1% | | 1.00 | 1.14 | 19.25 |
| imported/sherlock/no-match-really-common | 0 | 18777.09 ± 0.2% | not timed | not timed | 19861.91 ± 1.8% | 1198.93 ± 1.3% | not timed | not timed | 18776.60 ± 0.1% | | 1.00 | 0.95 | 15.66 |
| imported/sherlock/the-lower | 21654 | 2388.75 ± 5.0% | not timed | not timed | 2940.69 ± 0.8% | 275.69 ± 16.3% | not timed | not timed | 2441.81 ± 4.6% | | 0.98 | 0.81 | 8.66 |
| imported/sherlock/the-upper | 2223 | 13404.37 ± 0.9% | not timed | not timed | 15079.54 ± 1.5% | 3160.97 ± 13.9% | not timed | not timed | 13428.73 ± 1.5% | | 1.00 | 0.89 | 4.24 |
| imported/sherlock/the-casei | 23961 | 2016.48 ± 5.3% | not timed | not timed | 1368.97 ± 0.3% | 48.36 ± 56.0% | not timed | not timed | 1979.92 ± 4.0% | | 1.02 | 1.47 | 41.70 |
| imported/sherlock/everything-greedy | 581881 | 312.09 ± 0.7% | not timed | not timed | 192.37 ± 0.1% | 36.21 ± 35.3% | not timed | not timed | 311.71 ± 0.8% | | 1.00 | 1.62 | 8.62 |
| imported/sherlock/everything-greedy-nl | 594933 | 510.10 ± 0.1% | not timed | not timed | 243.50 ± 0.1% | 42.53 ± 0.8% | not timed | not timed | 510.64 ± 0.3% | | 1.00 | 2.09 | 12.00 |
| imported/sherlock/letters | 447175 | 65.52 ± 0.7% | not timed | not timed | 36.70 ± 0.1% | 8.56 ± 55.6% | not timed | not timed | 65.53 ± 7.3% | | 1.00 | 1.79 | 7.65 |
| imported/sherlock/letters-upper | 14180 | 472.38 ± 3.2% | not timed | not timed | 366.20 ± 0.3% | 36.30 ± 26.5% | not timed | not timed | 473.52 ± 2.3% | | 1.00 | 1.29 | 13.01 |
| imported/sherlock/letters-lower | 432995 | 66.53 ± 0.5% | not timed | not timed | 37.65 ± 0.2% | 7.30 ± 44.5% | not timed | not timed | 66.63 ± 0.6% | | 1.00 | 1.77 | 9.11 |
| imported/sherlock/words | 447639 | 108.77 ± 3.0% | not timed | not timed | 87.68 ± 0.2% | 17.62 ± 18.8% | not timed | not timed | 109.90 ± 0.8% | | 0.99 | 1.24 | 6.17 |
| imported/sherlock/before-holmes | 4073 | 12008.52 ± 1.3% | not timed | not timed | 10770.87 ± 1.0% | 31.19 ± 0.2% | not timed | not timed | 12012.21 ± 0.1% | | 1.00 | 1.11 | 385.02 |
| imported/sherlock/before-after-holmes | 2593 | 11954.23 ± 0.2% | not timed | not timed | 11858.04 ± 0.2% | 31.23 ± 0.5% | not timed | not timed | 11997.61 ± 0.2% | | 1.00 | 1.01 | 382.74 |
| imported/sherlock/holmes-cochar-watson | 150 | 5866.14 ± 0.3% | not timed | not timed | 3462.37 ± 0.2% | 42.29 ± 4.9% | not timed | not timed | 5893.74 ± 0.3% | | 1.00 | 1.69 | 138.73 |
| imported/sherlock/holmes-coword-watson | 14309 | 1146.97 ± 0.1% | not timed | not timed | 1110.36 ± 0.5% | 9.00 ± 0.2% | not timed | not timed | 1156.36 ± 0.1% | | 0.99 | 1.03 | 127.40 |
| imported/sherlock/quotes | 14437 | 1749.10 ± 3.6% | not timed | not timed | 1891.90 ± 0.3% | 45.03 ± 0.1% | not timed | not timed | 1757.45 ± 2.0% | | 1.00 | 0.92 | 38.84 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20180.55 ± 0.1% | not timed | not timed | 17322.21 ± 0.1% | 49.91 ± 0.1% | not timed | not timed | 20137.65 ± 0.1% | | 1.00 | 1.17 | 404.31 |
| imported/sherlock/word-ending-n | 35297 | 502.33 ± 2.0% | not timed | not timed | 404.29 ± 0.7% | 31.92 ± 30.7% | not timed | not timed | 506.04 ± 2.7% | | 0.99 | 1.24 | 15.74 |
| imported/sherlock/repeated-class-negation | 2130 | 15746.05 ± 1.0% | not timed | not timed | 14153.38 ± 0.2% | 14.37 ± 0.6% | not timed | not timed | 15724.59 ± 0.1% | | 1.00 | 1.11 | 1095.70 |
| imported/sherlock/ing-suffix | 20547 | 576.69 ± 0.7% | not timed | not timed | 508.45 ± 0.4% | 36.73 ± 27.6% | not timed | not timed | 578.19 ± 0.9% | | 1.00 | 1.13 | 15.70 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1860.62 ± 2.7% | not timed | not timed | 3169.68 ± 0.6% | 27.01 ± 0.6% | not timed | not timed | 1864.46 ± 2.1% | | 1.00 | 0.59 | 68.90 |
| opt/accelerate/whole-line | 239963 | 531.17 ± 0.6% | not timed | not timed | 408.93 ± 0.2% | 103.79 ± 13.3% | not timed | not timed | 532.91 ± 0.1% | | 1.00 | 1.30 | 5.12 |
| opt/accelerate/non-dna | 16745 | 433.95 ± 0.2% | not timed | not timed | 411.53 ± 0.0% | 39.96 ± 25.2% | not timed | not timed | 433.71 ± 0.9% | | 1.00 | 1.05 | 10.86 |
| opt/backtrack/words-english | 40536 | 196.55 ± 12.3% | not timed | not timed | 122.17 ± 0.1% | 26.48 ± 9.6% | not timed | not timed | 196.58 ± 0.7% | | 1.00 | 1.61 | 7.42 |
| opt/fixed-length/too-small-ascii | 0 | 1558.55 ± 0.4% | not timed | not timed | 688.12 ± 0.2% | 100.09 ± 0.5% | not timed | not timed | 1577.47 ± 0.2% | | 0.99 | 2.26 | 15.57 |
| opt/fixed-length/too-big-ascii | 0 | 13296.15 ± 0.9% | not timed | not timed | 5823.61 ± 0.3% | 167.44 ± 0.4% | not timed | not timed | 13324.49 ± 0.3% | | 1.00 | 2.28 | 79.41 |
| opt/fixed-length/go33484-1 | 0 | 2571892.84 ± 0.5% | not timed | not timed | 1140310.82 ± 0.3% | 83635.39 ± 0.7% | not timed | not timed | 2592381.36 ± 0.1% | | 0.99 | 2.26 | 30.75 |
| opt/fixed-length/go33484-2 | 0 | 2580282.27 ± 0.1% | not timed | not timed | 1126489.90 ± 0.3% | 39503.29 ± 1.2% | not timed | not timed | 2594009.55 ± 0.1% | | 0.99 | 2.29 | 65.32 |
| opt/fixed-length/go33484-3 | 0 | 259736.36 ± 0.6% | not timed | not timed | 113659.19 ± 0.2% | 977.83 ± 0.4% | not timed | not timed | 258042.90 ± 0.5% | | 1.01 | 2.29 | 265.63 |
| opt/literal-alt/one-pattern | 1 | 642.59 ± 1.9% | not timed | not timed | 564.87 ± 0.0% | 0.58 ± 0.8% | not timed | not timed | 645.81 ± 1.8% | | 1.00 | 1.14 | 1111.69 |
| opt/onepass/fn-predicate | 916 | 492.33 ± 0.5% | not timed | not timed | 395.77 ± 0.0% | 250.37 ± 15.7% | not timed | not timed | 494.53 ± 0.4% | | 1.00 | 1.24 | 1.97 |
| opt/onepass/first-three-words-english | 35128 | 255.11 ± 2.2% | not timed | not timed | 250.82 ± 0.2% | 99.00 ± 10.8% | not timed | not timed | 257.64 ± 1.9% | | 0.99 | 1.02 | 2.58 |
| opt/prefilter/literal-english | 1 | 23796.79 ± 0.1% | not timed | not timed | 20368.23 ± 0.1% | 17512.25 ± 0.2% | not timed | not timed | 23799.34 ± 0.0% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 13985.63 ± 0.1% | not timed | not timed | 4078.48 ± 0.1% | 42.27 ± 0.1% | not timed | not timed | 13987.38 ± 0.1% | | 1.00 | 3.43 | 330.88 |
| opt/prefilter/literal-russian | 1 | 24671.00 ± 0.1% | not timed | not timed | 20374.67 ± 0.0% | 3166.40 ± 0.1% | not timed | not timed | 24675.34 ± 0.1% | | 1.00 | 1.21 | 7.79 |
| opt/prefilter/literal-casei-russian | 1 | 8127.65 ± 0.1% | not timed | not timed | 3800.23 ± 0.1% | 42.33 ± 0.0% | not timed | not timed | 8130.49 ± 0.0% | | 1.00 | 2.14 | 192.00 |
| opt/prefilter/rust-functions | 948 | 6917.55 ± 0.9% | not timed | not timed | 10127.95 ± 0.4% | 2127.70 ± 0.6% | not timed | not timed | 6924.38 ± 0.8% | | 1.00 | 0.68 | 3.25 |
| opt/reverse-anchored/word-end | 1 | 39831692.28 ± 0.1% | not timed | not timed | 24154839.27 ± 0.4% | 66.92 ± 0.3% | not timed | not timed | 39844323.56 ± 0.2% | | 1.00 | 1.65 | 595253.32 |
| opt/reverse-inner/holmes | 2593 | 11970.83 ± 0.2% | not timed | not timed | 11877.65 ± 0.2% | 31.17 ± 0.1% | not timed | not timed | 12013.32 ± 0.1% | | 1.00 | 1.01 | 384.05 |
| opt/reverse-inner/email | 47 | 45114.16 ± 0.8% | not timed | not timed | 43637.67 ± 0.8% | 41.36 ± 0.1% | not timed | not timed | 45151.78 ± 2.1% | | 1.00 | 1.03 | 1090.90 |
| opt/reverse-inner/factored-prefix | 3542 | 609.46 ± 0.2% | not timed | not timed | 573.65 ± 0.1% | 16.32 ± 0.3% | not timed | not timed | 609.16 ± 0.1% | | 1.00 | 1.06 | 37.35 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31377.13 ± 0.1% | not timed | not timed | 592.04 ± 1.2% | 97.60 ± 0.2% | not timed | not timed | 31380.85 ± 0.0% | | 1.00 | 53.00 | 321.50 |
| opt/reverse-inner/no-quadratic-forward | 0 | 627.26 ± 6.0% | not timed | not timed | 276.05 ± 0.4% | 31.07 ± 0.2% | not timed | not timed | 711.07 ± 1.4% | | 0.88 | 2.27 | 20.19 |
| opt/reverse-suffix/holmes | 4073 | 12008.48 ± 0.2% | not timed | not timed | 10776.54 ± 1.1% | 31.00 ± 0.3% | not timed | not timed | 12010.15 ± 0.1% | | 1.00 | 1.11 | 387.36 |
| opt/reverse-suffix/no-quadratic | 0 | 31363.34 ± 0.0% | not timed | not timed | 591.76 ± 1.1% | 97.45 ± 0.1% | not timed | not timed | 31361.11 ± 0.1% | | 1.00 | 53.00 | 321.83 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 213.96 ± 2.2% | not timed | not timed | 201.17 ± 0.4% | 17.83 ± 16.3% | not timed | not timed | 212.86 ± 8.9% | | 1.01 | 1.06 | 12.00 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 213.19 ± 1.6% | not timed | not timed | 202.89 ± 0.1% | 17.66 ± 15.5% | not timed | not timed | 209.20 ± 2.3% | | 1.02 | 1.05 | 12.07 |
| reported/i1095-word-repetition/unicode-search | 512 | 255.76 ± 24.7% | not timed | not timed | 0.76 ± 0.9% | 140.59 ± 1.1% | not timed | not timed | 246.78 ± 23.0% | | 1.04 | 337.42 | 1.82 |
| reported/i1095-word-repetition/ascii-search | 256 | 312.54 ± 0.3% | not timed | not timed | 287.98 ± 0.4% | 132.63 ± 0.3% | not timed | not timed | 310.94 ± 0.2% | | 1.01 | 1.09 | 2.36 |
| reported/i13-subset-regex/original-ascii | 4094 | 11563.62 ± 0.8% | not timed | not timed | 4676.29 ± 0.2% | 14.23 ± 0.2% | not timed | not timed | 11607.63 ± 1.2% | | 1.00 | 2.47 | 812.64 |
| reported/i13-subset-regex/original-unicode | 4094 | 11514.35 ± 1.3% | not timed | not timed | 324.73 ± 2.1% | 14.27 ± 0.3% | not timed | not timed | 11527.37 ± 1.2% | | 1.00 | 35.46 | 806.63 |
| reported/i13-subset-regex/big-ascii | 1955 | 10949.39 ± 0.5% | not timed | not timed | 88.45 ± 3.7% | 12.25 ± 0.2% | not timed | not timed | 10890.39 ± 2.5% | | 1.01 | 123.79 | 894.09 |
| reported/i13-subset-regex/big-unicode | 1955 | 10899.76 ± 1.4% | not timed | not timed | 15.98 ± 54.9% | 12.20 ± 1.4% | not timed | not timed | 10936.45 ± 1.1% | | 1.00 | 682.16 | 893.29 |
| reported/i13-subset-regex/huge-ascii | 55 | 10274.90 ± 0.7% | not timed | not timed | 11.39 ± 0.1% | 11.21 ± 0.1% | not timed | not timed | 10288.41 ± 1.5% | | 1.00 | 902.08 | 916.23 |
| reported/i13-subset-regex/huge-unicode | 55 | 10225.73 ± 0.9% | not timed | not timed | 15.03 ± 0.4% | 11.25 ± 0.1% | not timed | not timed | 10281.06 ± 1.2% | | 0.99 | 680.55 | 908.85 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 8.29 ± 0.0% | not timed | not timed | 15.18 ± 0.1% | 11.26 ± 0.1% | not timed | not timed | 8.25 ± 0.2% | | 1.00 | 0.55 | 0.74 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 8.25 ± 0.1% | not timed | not timed | 14.96 ± 0.4% | 11.27 ± 1.3% | not timed | not timed | 8.26 ± 0.1% | | 1.00 | 0.55 | 0.73 |
| reported/i787-keywords/ascii | 5674 | 580.62 ± 2.1% | not timed | not timed | 125.01 ± 0.2% | 8.96 ± 0.5% | not timed | not timed | 578.22 ± 2.4% | | 1.00 | 4.64 | 64.84 |
| reported/i787-keywords/opt-ascii | 5674 | 582.08 ± 6.5% | not timed | not timed | 299.37 ± 0.6% | 14.67 ± 29.4% | not timed | not timed | 580.26 ± 1.9% | | 1.00 | 1.94 | 39.67 |
| slow/quadratic-regex-1x | 100 | 8.33 ± 0.3% | not timed | not timed | 6.11 ± 0.0% | 0.06 ± 0.3% | not timed | not timed | 8.33 ± 0.2% | | 1.00 | 1.36 | 141.33 |
| slow/quadratic-regex-2x | 199 | 3.76 ± 0.2% | not timed | not timed | 3.05 ± 0.3% | 0.02 ± 0.2% | not timed | not timed | 3.76 ± 0.1% | | 1.00 | 1.23 | 246.97 |
| slow/quadratic-haystack-1x | 100 | 32.58 ± 2.3% | not timed | not timed | 12.40 ± 0.1% | 1.21 ± 7.4% | not timed | not timed | 32.72 ± 10.4% | | 1.00 | 2.63 | 27.02 |
| slow/quadratic-haystack-2x | 200 | 30.19 ± 3.4% | not timed | not timed | 6.16 ± 0.0% | 0.65 ± 5.2% | not timed | not timed | 30.36 ± 0.3% | | 0.99 | 4.91 | 46.49 |
| unicode/codepoints/any-one | 1112064 | 399.17 ± 0.5% | not timed | not timed | 259.54 ± 0.3% | 23.85 ± 1.3% | not timed | not timed | 400.35 ± 0.6% | | 1.00 | 1.54 | 16.74 |
| unicode/codepoints/any-all | 4382592 | 282.55 ± 0.8% | not timed | not timed | 262.75 ± 0.3% | 153.38 ± 0.5% | not timed | not timed | 282.65 ± 0.2% | | 1.00 | 1.08 | 1.84 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.73 ± 2.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 623.41 ± 0.8% | not timed | not timed | 594.05 ± 0.4% | 179.60 ± 1.4% | not timed | not timed | 623.01 ± 0.8% | | 1.00 | 1.05 | 3.47 |
| unicode/overlapping-words/ascii | 6156 | 65.46 ± 0.2% | not timed | not timed | 47.47 ± 1.3% | 5.24 ± 1.1% | not timed | not timed | 65.42 ± 0.4% | | 1.00 | 1.38 | 12.49 |
| unicode/overlapping-words/english | 6156 | 33.37 ± 3.9% | not timed | not timed | 7.13 ± 0.1% | 3.17 ± 0.3% | not timed | not timed | 33.14 ± 3.9% | | 1.01 | 4.68 | 10.52 |
| unicode/overlapping-words/russian | 5710 | 13.83 ± 6.2% | not timed | not timed | 6.01 ± 0.2% | 8.32 ± 11.2% | not timed | not timed | 13.73 ± 0.2% | | 1.01 | 2.30 | 1.66 |
| unicode/word/boundary-any-english | 450561 | 141.46 ± 2.4% | not timed | not timed | 86.29 ± 0.2% | 16.50 ± 10.1% | not timed | not timed | 141.98 ± 1.3% | | 1.00 | 1.64 | 8.57 |
| unicode/word/boundary-long-english | 3466 | 626.98 ± 4.3% | not timed | not timed | 584.47 ± 0.4% | 42.57 ± 1.1% | not timed | not timed | 625.67 ± 1.0% | | 1.00 | 1.07 | 14.73 |
| unicode/word/around-holmes-english | 27 | 22412.30 ± 0.1% | not timed | not timed | 20164.15 ± 0.2% | 29.18 ± 0.2% | not timed | not timed | 22424.57 ± 0.1% | | 1.00 | 1.11 | 768.14 |
| wild/bibleref/long | 874 | 596.72 ± 0.6% | not timed | not timed | 568.55 ± 0.2% | 9.27 ± 1.1% | not timed | not timed | 595.83 ± 0.9% | | 1.00 | 1.05 | 64.39 |
| wild/bibleref/short | 30 | 35.69 ± 7.3% | not timed | not timed | 37.46 ± 1.0% | 19.51 ± 11.5% | not timed | not timed | 36.11 ± 8.6% | | 0.99 | 0.95 | 1.83 |
| wild/bibleref/line | 874 | 556.14 ± 0.3% | not timed | not timed | 261.08 ± 0.0% | 11.09 ± 1.1% | not timed | not timed | 554.74 ± 0.2% | | 1.00 | 2.13 | 50.15 |
| wild/caddy/caddy | 6 | 552.09 ± 1.6% | not timed | not timed | 295.79 ± 0.0% | 83.78 ± 10.3% | not timed | not timed | 553.52 ± 7.9% | | 1.00 | 1.87 | 6.59 |
| wild/dot-star-capture/rust-src-tools | 6 | 1464.24 ± 2.0% | not timed | not timed | 387.27 ± 0.1% | 17.78 ± 0.2% | not timed | not timed | 1488.00 ± 2.7% | | 0.98 | 3.78 | 82.35 |
| wild/ruff/noqa | 84 | 546.26 ± 0.2% | not timed | not timed | 505.80 ± 0.1% | 22.35 ± 1.9% | not timed | not timed | 547.01 ± 0.2% | | 1.00 | 1.08 | 24.45 |
| wild/ruff/unnecessary-coding-comment | 16 | 1103.96 ± 0.6% | not timed | not timed | 756.99 ± 0.1% | 171.68 ± 11.8% | not timed | not timed | 1100.06 ± 0.6% | | 1.00 | 1.46 | 6.43 |
| wild/ruff/string-quote-prefix | 2972 | 1674.83 ± 1.0% | not timed | not timed | 555.01 ± 0.1% | 439.70 ± 30.3% | not timed | not timed | 1680.69 ± 1.1% | | 1.00 | 3.02 | 3.81 |
| wild/ruff/space-around-operator | 1224378 | 293.32 ± 2.0% | not timed | not timed | 232.05 ± 0.0% | 22.93 ± 3.2% | not timed | not timed | 293.80 ± 2.0% | | 1.00 | 1.26 | 12.79 |
| wild/ruff/shebang | 282 | 1176.63 ± 0.4% | not timed | not timed | 399.49 ± 0.1% | 145.77 ± 12.1% | not timed | not timed | 1178.02 ± 0.6% | | 1.00 | 2.95 | 8.07 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15779.74 ± 0.2% | not timed | not timed | 14529.80 ± 0.1% | 8348.16 ± 1.1% | not timed | not timed | 15775.05 ± 0.2% | | 1.00 | 1.09 | 1.89 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15133.28 ± 0.4% | not timed | not timed | 14014.47 ± 0.1% | 8036.79 ± 1.1% | not timed | not timed | 15096.74 ± 0.3% | | 1.00 | 1.08 | 1.88 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15324.67 ± 0.4% | not timed | not timed | 14397.83 ± 0.1% | 8186.65 ± 1.6% | not timed | not timed | 15327.18 ± 0.1% | | 1.00 | 1.06 | 1.87 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9739.34 ± 3.1% | not timed | not timed | 14435.64 ± 0.1% | 8223.05 ± 19.3% | not timed | not timed | 9747.62 ± 0.1% | | 1.00 | 0.67 | 1.18 |
| wild/url/search | 234965 | 488.78 ± 0.7% | not timed | not timed | 77.19 ± 0.2% | 3.00 ± 0.8% | not timed | not timed | 489.89 ± 0.7% | | 1.00 | 6.33 | 163.01 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 3.3% | not timed | not timed | 0.01 ± 0.7% | 0.01 ± 18.6% | not timed | not timed | 0.03 ± 1.2% | | 0.98 | 3.09 | 3.51 |
| dictionary/compile/english-15 | 1 | 0.40 ± 2.8% | not timed | not timed | 0.08 ± 0.4% | 0.13 ± 20.7% | not timed | not timed | 0.40 ± 2.7% | | 1.00 | 5.06 | 3.02 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.29 ± 14.3% | not timed | not timed | 0.02 ± 0.3% | 42.29 ± 15.2% | not timed | not timed | 0.30 ± 1.3% | | 0.97 | 13.23 | 0.0068 |
| reported/i1095-word-repetition/ascii-compile | 1 | 64.00 ± 6.8% | not timed | not timed | 12.59 ± 0.3% | 70.60 ± 8.8% | not timed | not timed | 64.56 ± 7.8% | | 0.99 | 5.08 | 0.91 |
| reported/i787-keywords/compile | 1 | 40.33 ± 4.3% | not timed | not timed | 2.64 ± 1.0% | 21.26 ± 30.9% | not timed | not timed | 40.82 ± 9.4% | | 0.99 | 15.26 | 1.90 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 494.91 ± 11.0% | not timed | not timed | 142.40 ± 0.3% | 691.73 ± 14.6% | not timed | not timed | 499.57 ± 1.7% | | 0.99 | 3.48 | 0.72 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 56.00 ± 3.3% | not timed | not timed | 4.90 ± 0.7% | 54.05 ± 6.2% | not timed | not timed | 55.94 ± 8.1% | | 1.00 | 11.43 | 1.04 |
| unicode/compile/one-letter | 53 | 8.12 ± 6.4% | not timed | not timed | 5.52 ± 0.3% | 79.43 ± 17.8% | not timed | not timed | 8.36 ± 4.3% | | 0.97 | 1.47 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.33 ± 17.9% | not timed | not timed | 0.11 ± 0.3% | 80.49 ± 18.4% | not timed | not timed | 1.35 ± 3.1% | | 0.98 | 11.74 | 0.0165 |
| unicode/compile/fifty-letters-ascii | 1 | 297.19 ± 3.5% | not timed | not timed | 60.63 ± 0.1% | 241.22 ± 19.3% | not timed | not timed | 299.98 ± 3.9% | | 0.99 | 4.90 | 1.23 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 441.39 ± 4.2% | not timed | not timed | 44.89 ± 0.3% | 788.53 ± 12.0% | not timed | not timed | 452.25 ± 3.9% | | 0.98 | 9.83 | 0.56 |
| unicode/compile/match-every-line-ascii | 4 | 818.17 ± 3.4% | not timed | not timed | 183.91 ± 0.2% | 791.40 ± 12.4% | not timed | not timed | 839.21 ± 4.8% | | 0.97 | 4.45 | 1.03 |
| unicode/compile/negated-class-matches-codepoint | 1 | 399.42 ± 5.6% | not timed | not timed | 47.39 ± 3.9% | 1480.50 ± 14.5% | not timed | not timed | 403.22 ± 2.7% | | 0.99 | 8.43 | 0.27 |
| wild/bibleref/compile | 3 | 7.39 ± 3.6% | not timed | not timed | 2.39 ± 0.7% | 40.67 ± 10.8% | not timed | not timed | 7.49 ± 2.8% | | 0.99 | 3.09 | 0.18 |
| wild/url/compile | 1 | 0.71 ± 1.1% | not timed | not timed | 0.16 ± 0.6% | 0.47 ± 21.6% | not timed | not timed | 0.71 ± 0.8% | | 1.00 | 4.47 | 1.51 |

