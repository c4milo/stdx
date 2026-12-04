# bench-regex

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261129.201.1 |
| CPU model | Neoverse-V3 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/47290499140 |
| Date | 2026-12-04 |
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
| literal: a word | 217 | 21884.56 ± 0.1% | 12571.20 ± 0.1% | 34.87 ± 0.3% | 19142.70 ± 0.3% | 12178.33 ± 3.2% | 20.09 ± 0.2% | 122.84 ± 0.1% | 21885.09 ± 0.0% | 1.74 | 1.00 | 1.14 | 1.80 |
| literal: a word that is not there | 0 | 24718.57 ± 0.1% | 11884.30 ± 0.4% | 34.91 ± 0.1% | 20399.58 ± 0.1% | 28768.21 ± 0.2% | 19.81 ± 0.1% | 117.92 ± 0.2% | 24718.12 ± 0.0% | 2.08 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7111.93 ± 0.5% | 2187.77 ± 1.4% | 18.04 ± 0.5% | 3838.43 ± 0.3% | 29.81 ± 0.2% | 6.07 ± 0.0% | 8.79 ± 0.3% | 7107.86 ± 1.1% | 3.25 | 1.00 | 1.85 | 238.54 |
| literal: a word in any case | 217 | 14287.44 ± 0.1% | 2339.76 ± 2.8% | 25.83 ± 0.2% | 3840.80 ± 0.1% | 56.29 ± 1.1% | refused | differs | 14291.00 ± 0.0% | 6.11 | 1.00 | 3.72 | 253.83 |
| literal: an href attribute | 33 | 19097.05 ± 0.4% | 625.73 ± 0.3% | 33.09 ± 0.3% | 18101.96 ± 0.8% | 2456.23 ± 6.6% | 15.16 ± 0.3% | 110.81 ± 0.1% | 19095.42 ± 0.3% | 30.52 | 1.00 | 1.05 | 7.77 |
| literal: a word, second text | 123 | 22813.90 ± 0.2% | 6153.40 ± 2.5% | 34.18 ± 0.1% | 18954.60 ± 0.2% | 9624.91 ± 8.1% | 23.61 ± 0.1% | 108.28 ± 0.9% | 22814.38 ± 0.1% | 3.71 | 1.00 | 1.20 | 2.37 |
| class: two capitalized words | 1331 | 1264.65 ± 1.4% | 623.59 ± 0.4% | 32.54 ± 0.1% | 566.42 ± 0.5% | 51.56 ± 0.3% | 16.98 ± 0.1% | 97.42 ± 0.2% | 1264.75 ± 0.6% | 2.03 | 1.00 | 2.23 | 24.53 |
| class: a word that ends in ing | 3399 | 595.90 ± 0.4% | 594.57 ± 0.5% | 23.21 ± 0.2% | 534.19 ± 0.3% | 37.64 ± 10.5% | 9.35 ± 0.1% | 27.93 ± 0.7% | 597.30 ± 0.3% | 1.00 | 1.00 | 1.12 | 15.83 |
| class: a word in capitals | 2332 | 1791.65 ± 1.4% | 623.26 ± 0.6% | 33.80 ± 0.1% | 557.91 ± 0.4% | 55.17 ± 15.9% | 19.56 ± 0.1% | 120.64 ± 1.5% | 1801.52 ± 2.3% | 2.87 | 0.99 | 3.21 | 32.48 |
| class: a number | 8288 | 3519.31 ± 0.4% | 845.97 ± 0.2% | 33.78 ± 0.1% | 1942.47 ± 0.3% | 53.59 ± 17.3% | 0.63 ± 0.6% | 84.61 ± 0.4% | 3537.33 ± 1.3% | 4.16 | 0.99 | 1.81 | 65.67 |
| class: two capitalized words, second text | 5359 | 542.58 ± 0.5% | 544.92 ± 0.3% | 30.25 ± 0.1% | 474.35 ± 0.6% | 41.81 ± 17.4% | 19.40 ± 0.2% | 89.78 ± 0.4% | 545.74 ± 1.2% | 1.00 | 0.99 | 1.14 | 12.98 |
| other: a word between two words | 6104 | 793.40 ± 0.5% | 627.27 ± 0.2% | 30.21 ± 0.2% | 777.35 ± 0.3% | 133.34 ± 13.1% | 13.00 ± 0.1% | 99.15 ± 0.2% | 798.49 ± 0.8% | 1.26 | 0.99 | 1.02 | 5.95 |
| other: a number before a unit, second text | 1481 | 7800.45 ± 0.6% | 1382.17 ± 0.4% | 33.05 ± 0.2% | 7495.69 ± 0.5% | 52.49 ± 15.7% | 20.58 ± 0.2% | 93.08 ± 0.2% | 7775.44 ± 1.1% | 5.64 | 1.00 | 1.04 | 148.61 |
| other: a heading's start tag | 110 | 16012.35 ± 0.1% | 752.44 ± 0.4% | 34.18 ± 0.1% | 1772.00 ± 0.7% | 1682.95 ± 6.3% | 18.67 ± 0.8% | 123.90 ± 0.4% | 16175.08 ± 0.2% | 21.28 | 0.99 | 9.04 | 9.51 |
| other: a whole word | 217 | 18883.99 ± 0.1% | 617.61 ± 0.2% | 34.56 ± 0.3% | 16114.42 ± 0.2% | 65.73 ± 0.1% | 17.45 ± 0.0% | 76.93 ± 0.2% | 18887.64 ± 0.1% | 30.58 | 1.00 | 1.17 | 287.31 |
| other: a line's first word, second text | 3716 | 3187.72 ± 1.7% | 615.41 ± 0.3% | 38.55 ± 0.1% | 2290.38 ± 1.3% | 84.35 ± 5.4% | refused | refused | 3199.00 ± 1.8% | 5.18 | 1.00 | 1.39 | 37.79 |
| other: fourteen octets before an x | 87 | 28786.64 ± 0.1% | 328.31 ± 0.1% | 10.22 ± 0.2% | 4395.31 ± 0.5% | 13.31 ± 0.2% | differs | 25.66 ± 0.9% | 28761.63 ± 0.1% | 87.68 | 1.00 | 6.55 | 2162.82 |
| other: a Greek word | 21815 | 543.00 ± 0.2% | 415.52 ± 0.3% | 47.48 ± 0.2% | 301.41 ± 0.1% | 54.17 ± 2.2% | differs | refused | 545.66 ± 0.2% | 1.31 | 1.00 | 1.80 | 10.02 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.66 ± 0.2% | 33.63 ± 0.2% | 1.30 ± 0.2% | 19.04 ± 0.1% | 3.44 ± 0.1% | differs | 5.72 ± 0.3% | 33.59 ± 0.4% | 1.00 | 1.00 | 1.77 | 9.78 |
| a UUID | 32895 | 28.33 ± 0.1% | 28.33 ± 0.1% | 1.07 ± 0.2% | 14.85 ± 0.2% | 3.50 ± 0.2% | 0.82 ± 0.1% | 4.62 ± 0.9% | 28.31 ± 0.4% | 1.00 | 1.00 | 1.91 | 8.08 |
| an IPv4 address | 33176 | 44.68 ± 0.4% | 44.71 ± 0.3% | 2.95 ± 0.2% | 28.53 ± 0.3% | 8.33 ± 0.2% | differs | 5.90 ± 0.4% | 44.68 ± 0.5% | 1.00 | 1.00 | 1.57 | 5.36 |
| a date and time | 32954 | 39.12 ± 0.3% | 39.27 ± 0.3% | 2.18 ± 0.3% | 21.26 ± 0.3% | 9.30 ± 2.7% | 1.45 ± 0.1% | 9.64 ± 0.2% | 39.15 ± 0.2% | 1.00 | 1.00 | 1.84 | 4.21 |
| a field path | 32606 | 37.45 ± 0.3% | 37.61 ± 0.1% | 1.50 ± 0.1% | 22.91 ± 0.1% | 4.32 ± 0.4% | differs | 3.87 ± 0.7% | 37.54 ± 0.5% | 1.00 | 1.00 | 1.63 | 8.66 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 14.31 ± 1.2% | 14.35 ± 0.4% | 14.28 ± 0.2% | 13.17 ± 0.0% | 6.59 ± 0.8% | 1.08 ± 0.4% | none | 14.33 ± 0.2% | 1.00 | 1.00 | 1.09 | 2.17 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 253.69 ± 0.6% | 254.12 ± 0.7% | 295.55 ± 0.7% | 109.11 ± 0.8% | 284.62 ± 0.9% | 585.12 ± 2.4% | 4533.15 ± 0.7% | 253.85 ± 0.5% | 1.00 | 1.00 | 2.33 | 0.89 |
| a UUID | 62 | 174.71 ± 0.1% | 174.81 ± 0.2% | 193.82 ± 0.1% | 55.82 ± 0.5% | 132.78 ± 0.8% | 213.99 ± 1.3% | 5879.99 ± 0.9% | 174.79 ± 0.2% | 1.00 | 1.00 | 3.13 | 1.32 |
| an IPv4 address | 29 | 500.68 ± 0.5% | 501.49 ± 0.5% | 696.66 ± 0.2% | 95.53 ± 0.1% | 176.96 ± 0.9% | 369.56 ± 0.3% | 10081.41 ± 3.7% | 500.81 ± 0.8% | 1.00 | 1.00 | 5.24 | 2.83 |
| a date and time | 56 | 327.89 ± 0.6% | 328.11 ± 0.6% | 401.47 ± 0.3% | 90.27 ± 2.2% | 185.21 ± 41.1% | 382.98 ± 2.1% | 7026.49 ± 1.3% | 327.51 ± 0.8% | 1.00 | 1.00 | 3.63 | 1.77 |
| a field path | 39 | 251.61 ± 0.7% | 251.87 ± 0.5% | 292.93 ± 0.1% | 101.10 ± 0.1% | 260.45 ± 1.9% | 597.61 ± 2.9% | 5901.84 ± 2.9% | 251.65 ± 0.5% | 1.00 | 1.00 | 2.49 | 0.97 |
| literal: a word | 7 | 665.98 ± 0.7% | 712.06 ± 0.8% | 1171.47 ± 0.2% | 635.16 ± 0.4% | 835.93 ± 2.2% | 1161.59 ± 0.3% | 33825.26 ± 0.4% | 666.19 ± 1.3% | 0.94 | 1.00 | 1.05 | 0.80 |
| literal: a word that is not there | 8 | 632.84 ± 0.2% | 682.38 ± 0.4% | 1090.70 ± 0.2% | 577.20 ± 0.1% | 791.71 ± 2.5% | 1081.81 ± 0.5% | 33403.77 ± 0.2% | 633.07 ± 0.8% | 0.93 | 1.00 | 1.10 | 0.80 |
| literal: one of four words | 26 | 271.59 ± 0.3% | 411.99 ± 0.8% | 539.48 ± 0.1% | 54.56 ± 0.9% | 315.09 ± 4.3% | 412.60 ± 0.2% | 21792.13 ± 2.7% | 272.18 ± 0.2% | 0.66 | 1.00 | 4.98 | 0.86 |
| literal: a word in any case | 11 | 507.83 ± 0.9% | 540.88 ± 0.7% | 775.34 ± 0.2% | 17.74 ± 0.1% | 877.01 ± 0.8% | refused | 29422.74 ± 0.4% | 508.30 ± 1.1% | 0.94 | 1.00 | 28.63 | 0.58 |
| literal: an href attribute | 12 | 357.61 ± 0.3% | 366.74 ± 0.2% | 466.09 ± 0.1% | 43.74 ± 0.8% | 636.61 ± 1.9% | 959.66 ± 1.3% | 26699.65 ± 0.3% | 357.56 ± 0.2% | 0.98 | 1.00 | 8.18 | 0.56 |
| literal: a word, second text | 10 | 576.35 ± 0.7% | 627.07 ± 1.3% | 958.47 ± 0.1% | 536.52 ± 0.7% | 699.16 ± 3.6% | 978.77 ± 0.5% | 32709.21 ± 0.1% | 575.97 ± 0.2% | 0.92 | 1.00 | 1.07 | 0.82 |
| class: two capitalized words | 23 | 521.74 ± 0.0% | 556.05 ± 0.6% | 796.53 ± 0.1% | 126.49 ± 1.0% | 667.46 ± 2.4% | 923.84 ± 0.5% | 7818.80 ± 0.7% | 521.82 ± 0.2% | 0.94 | 1.00 | 4.12 | 0.78 |
| class: a word that ends in ing | 9 | 629.44 ± 0.5% | 699.87 ± 0.7% | 1173.67 ± 0.2% | 168.02 ± 1.6% | 980.30 ± 1.3% | 1398.71 ± 0.5% | 20527.92 ± 0.4% | 630.39 ± 0.3% | 0.90 | 1.00 | 3.75 | 0.64 |
| class: a word in capitals | 16 | 595.20 ± 1.3% | 631.12 ± 1.8% | 1032.71 ± 2.1% | 172.55 ± 0.3% | 974.43 ± 15.8% | 1290.25 ± 1.0% | 10445.17 ± 0.4% | 596.70 ± 0.2% | 0.94 | 1.00 | 3.45 | 0.61 |
| class: a number | 6 | 744.70 ± 1.0% | 802.25 ± 0.4% | 1533.74 ± 0.3% | 47.36 ± 1.0% | 1794.21 ± 1.9% | 2317.62 ± 0.2% | 29792.69 ± 0.3% | 745.22 ± 0.8% | 0.93 | 1.00 | 15.72 | 0.42 |
| class: two capitalized words, second text | 23 | 521.91 ± 0.3% | 552.78 ± 0.8% | 796.58 ± 0.3% | 127.64 ± 0.8% | 668.13 ± 0.6% | 926.95 ± 1.8% | 7818.57 ± 0.9% | 521.03 ± 0.4% | 0.94 | 1.00 | 4.09 | 0.78 |
| other: a word between two words | 13 | 578.20 ± 0.2% | 595.45 ± 0.8% | 884.84 ± 0.2% | 169.35 ± 0.9% | 649.68 ± 3.3% | 1003.71 ± 0.7% | 18586.95 ± 0.3% | 578.30 ± 0.7% | 0.97 | 1.00 | 3.41 | 0.89 |
| other: a number before a unit, second text | 15 | 455.83 ± 0.2% | 491.34 ± 1.2% | 698.87 ± 0.2% | 45.23 ± 0.9% | 833.98 ± 0.6% | 1124.74 ± 0.6% | 20554.46 ± 2.8% | 456.03 ± 0.2% | 0.93 | 1.00 | 10.08 | 0.55 |
| other: a heading's start tag | 13 | 378.59 ± 0.3% | 384.21 ± 0.3% | 493.95 ± 0.1% | 42.73 ± 2.5% | 805.14 ± 0.9% | 1097.57 ± 0.4% | 23646.56 ± 0.2% | 379.26 ± 0.4% | 0.99 | 1.00 | 8.86 | 0.47 |
| other: a whole word | 11 | 599.60 ± 1.0% | 631.60 ± 1.4% | 969.20 ± 0.4% | 153.84 ± 0.5% | 736.36 ± 1.4% | 1030.75 ± 1.4% | 33194.21 ± 0.8% | 599.20 ± 0.2% | 0.95 | 1.00 | 3.90 | 0.81 |
| other: a line's first word, second text | 17 | 596.19 ± 1.0% | 631.98 ± 0.4% | 1002.16 ± 0.1% | 164.96 ± 0.2% | 909.43 ± 1.9% | refused | refused | 598.85 ± 1.1% | 0.94 | 1.00 | 3.61 | 0.66 |
| other: fourteen octets before an x | 16 | 128.46 ± 0.3% | 173.18 ± 0.2% | 198.04 ± 0.2% | 16.17 ± 0.9% | 582.61 ± 2.0% | 512.07 ± 0.3% | 16734.16 ± 1.8% | 128.62 ± 0.4% | 0.74 | 1.00 | 7.94 | 0.22 |
| other: a Greek word | 8 | 524.48 ± 0.2% | 694.47 ± 0.6% | 1199.06 ± 0.6% | 53.70 ± 1.2% | 1793.65 ± 2.8% | 2164.62 ± 0.6% | refused | 525.30 ± 0.5% | 0.76 | 1.00 | 9.77 | 0.29 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22305.23 ± 0.2% | not timed | not timed | 17730.50 ± 0.1% | 3071.11 ± 8.3% | not timed | not timed | 22322.65 ± 0.2% | | 1.00 | 1.26 | 7.26 |
| 01-literal/sherlock-casei-en | 522 | 14028.55 ± 0.3% | not timed | not timed | 3613.25 ± 0.1% | 41.98 ± 0.2% | not timed | not timed | 14037.36 ± 0.1% | | 1.00 | 3.88 | 334.20 |
| 01-literal/sherlock-ru | 724 | 22319.99 ± 0.2% | not timed | not timed | 17941.10 ± 0.2% | 1890.78 ± 13.8% | not timed | not timed | 22269.56 ± 0.4% | | 1.00 | 1.24 | 11.80 |
| 01-literal/sherlock-casei-ru | 746 | 6163.61 ± 0.5% | not timed | not timed | 3391.21 ± 0.4% | 42.28 ± 0.1% | not timed | not timed | 6171.95 ± 0.5% | | 1.00 | 1.82 | 145.78 |
| 01-literal/sherlock-zh | 30 | 22942.65 ± 0.2% | not timed | not timed | 19823.27 ± 0.1% | 3052.93 ± 1.6% | not timed | not timed | 22955.25 ± 0.2% | | 1.00 | 1.16 | 7.51 |
| 02-literal-alternate/sherlock-en | 714 | 6882.97 ± 1.3% | not timed | not timed | 3802.09 ± 0.1% | 22.76 ± 12.9% | not timed | not timed | 6899.72 ± 0.3% | | 1.00 | 1.81 | 302.47 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2553.09 ± 14.8% | not timed | not timed | 795.48 ± 0.2% | 14.29 ± 0.3% | not timed | not timed | 2495.94 ± 7.3% | | 1.02 | 3.21 | 178.66 |
| 02-literal-alternate/sherlock-ru | 899 | 5832.66 ± 0.6% | not timed | not timed | 3156.71 ± 0.1% | 29.86 ± 0.4% | not timed | not timed | 5841.72 ± 0.7% | | 1.00 | 1.85 | 195.32 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2200.26 ± 5.4% | not timed | not timed | 1266.64 ± 0.4% | 11.95 ± 0.3% | not timed | not timed | 2198.59 ± 3.2% | | 1.00 | 1.74 | 184.08 |
| 02-literal-alternate/sherlock-zh | 207 | 7623.70 ± 0.2% | not timed | not timed | 3966.58 ± 0.0% | 42.19 ± 0.2% | not timed | not timed | 7628.45 ± 0.1% | | 1.00 | 1.92 | 180.70 |
| 03-date/ascii | 111817 | 141.13 ± 1.2% | not timed | not timed | 106.66 ± 0.2% | 0.30 ± 7.5% | not timed | not timed | 140.98 ± 1.3% | | 1.00 | 1.32 | 471.46 |
| 04-ruff-noqa/real | 84 | 546.90 ± 0.2% | not timed | not timed | 508.39 ± 0.2% | 23.77 ± 0.6% | not timed | not timed | 547.12 ± 0.1% | | 1.00 | 1.08 | 23.01 |
| 04-ruff-noqa/tweaked | 44 | 1039.38 ± 0.4% | not timed | not timed | 408.22 ± 0.3% | 461.58 ± 2.4% | not timed | not timed | 1039.04 ± 0.3% | | 1.00 | 2.55 | 2.25 |
| 05-lexer-veryl/single | 124800 | 6.60 ± 0.3% | not timed | not timed | 6.41 ± 0.4% | 0.31 ± 8.5% | not timed | not timed | 6.79 ± 3.7% | | 0.97 | 1.03 | 21.61 |
| 06-cloud-flare-redos/original | 107 | 469.40 ± 1.1% | not timed | not timed | 234.07 ± 0.3% | 29.22 ± 0.2% | not timed | not timed | 469.28 ± 0.2% | | 1.00 | 2.01 | 16.07 |
| 06-cloud-flare-redos/simplified-short | 102 | 470.97 ± 0.1% | not timed | not timed | 239.41 ± 0.1% | 31.27 ± 0.6% | not timed | not timed | 467.62 ± 0.1% | | 1.01 | 1.97 | 15.06 |
| 06-cloud-flare-redos/simplified-long | 10000 | 572.50 ± 0.2% | not timed | not timed | 265.48 ± 0.1% | 32.83 ± 0.2% | not timed | not timed | 572.26 ± 0.3% | | 1.00 | 2.16 | 17.44 |
| 07-unicode-character-data/parse-line | 558784 | 298.71 ± 19.7% | not timed | not timed | 204.08 ± 0.4% | 56.63 ± 1.7% | not timed | not timed | 298.54 ± 3.8% | | 1.00 | 1.46 | 5.27 |
| 08-words/all-english | 56691 | 141.61 ± 1.7% | not timed | not timed | 86.16 ± 0.2% | 17.68 ± 13.3% | not timed | not timed | 141.01 ± 0.9% | | 1.00 | 1.64 | 8.01 |
| 08-words/long-english | 839 | 638.30 ± 0.4% | not timed | not timed | 579.37 ± 0.3% | 42.19 ± 0.3% | not timed | not timed | 639.91 ± 0.3% | | 1.00 | 1.10 | 15.13 |
| 09-aws-keys/full | 0 | 1088.58 ± 0.2% | not timed | not timed | 552.70 ± 0.3% | 77.14 ± 0.1% | not timed | not timed | 1088.48 ± 0.3% | | 1.00 | 1.97 | 14.11 |
| 09-aws-keys/quick | 0 | 1250.78 ± 0.7% | not timed | not timed | 1098.88 ± 0.1% | 525.01 ± 15.3% | not timed | not timed | 1252.13 ± 0.3% | | 1.00 | 1.14 | 2.38 |
| 10-bounded-repeat/letters-en | 1833 | 687.33 ± 3.7% | not timed | not timed | 580.80 ± 3.0% | 27.05 ± 0.7% | not timed | not timed | 695.92 ± 0.6% | | 0.99 | 1.18 | 25.41 |
| 10-bounded-repeat/letters-ru | 3475 | 562.44 ± 4.2% | not timed | not timed | 531.02 ± 9.2% | 28.37 ± 9.7% | not timed | not timed | 561.01 ± 2.2% | | 1.00 | 1.06 | 19.82 |
| 10-bounded-repeat/context | 53 | 136.63 ± 2.3% | not timed | not timed | 78.29 ± 0.7% | 26.52 ± 0.7% | not timed | not timed | 137.39 ± 2.6% | | 0.99 | 1.75 | 5.15 |
| 10-bounded-repeat/capitals | 11 | 652.62 ± 7.2% | not timed | not timed | 592.78 ± 0.8% | 46.09 ± 0.4% | not timed | not timed | 653.18 ± 6.3% | | 1.00 | 1.10 | 14.16 |
| 11-unstructured-to-json/extract | 600 | 114.25 ± 0.5% | not timed | not timed | 87.60 ± 0.3% | 58.86 ± 0.4% | not timed | not timed | 114.21 ± 0.2% | | 1.00 | 1.30 | 1.94 |
| 12-dictionary/single | 1 | 581.08 ± 1.2% | not timed | not timed | 546.05 ± 0.1% | 0.58 ± 0.1% | not timed | not timed | 582.32 ± 1.4% | | 1.00 | 1.06 | 994.35 |
| 14-quadratic/1x | 100 | 33.40 ± 0.2% | not timed | not timed | 12.39 ± 0.2% | 1.17 ± 1.3% | not timed | not timed | 33.12 ± 0.5% | | 1.01 | 2.70 | 28.44 |
| 14-quadratic/2x | 200 | 30.74 ± 0.2% | not timed | not timed | 6.13 ± 0.1% | 0.64 ± 0.9% | not timed | not timed | 30.49 ± 0.2% | | 1.01 | 5.01 | 48.30 |
| 14-quadratic/10x | 1000 | 17.79 ± 0.4% | not timed | not timed | 1.21 ± 0.0% | 0.14 ± 1.8% | not timed | not timed | 17.74 ± 0.5% | | 1.00 | 14.68 | 129.76 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.37 ± 0.4% | not timed | not timed | 0.39 ± 0.7% | 0.73 ± 2.4% | not timed | not timed | 1.37 ± 0.6% | | 1.00 | 3.49 | 1.87 |
| 04-ruff-noqa/compile-real | 1 | 115.64 ± 0.8% | not timed | not timed | 16.04 ± 0.8% | 186.60 ± 1.7% | not timed | not timed | 115.70 ± 0.4% | | 1.00 | 7.21 | 0.62 |
| 05-lexer-veryl/compile-single | 1 | 16.97 ± 1.6% | not timed | not timed | 3.11 ± 0.5% | 8.80 ± 2.7% | not timed | not timed | 17.05 ± 1.2% | | 1.00 | 5.46 | 1.93 |
| 07-unicode-character-data/compile | 1 | 135.61 ± 0.7% | not timed | not timed | 32.19 ± 0.3% | 49.04 ± 0.4% | not timed | not timed | 136.27 ± 0.6% | | 1.00 | 4.21 | 2.77 |
| 09-aws-keys/compile-full | 1 | 66.49 ± 0.2% | not timed | not timed | 9.61 ± 0.5% | 31.46 ± 1.1% | not timed | not timed | 66.50 ± 1.3% | | 1.00 | 6.92 | 2.11 |
| 09-aws-keys/compile-quick | 1 | 218.33 ± 1.3% | not timed | not timed | 57.10 ± 0.5% | 177.93 ± 88.1% | not timed | not timed | 219.23 ± 0.6% | | 1.00 | 3.82 | 1.23 |
| 10-bounded-repeat/compile-context | 1 | 82.08 ± 0.6% | not timed | not timed | 12.57 ± 0.3% | 21.03 ± 1.2% | not timed | not timed | 82.01 ± 2.1% | | 1.00 | 6.53 | 3.90 |
| 10-bounded-repeat/compile-capitals | 1 | 99.50 ± 0.9% | not timed | not timed | 9.14 ± 0.3% | 31.24 ± 2.4% | not timed | not timed | 99.59 ± 1.0% | | 1.00 | 10.88 | 3.19 |
| 11-unstructured-to-json/compile | 1 | 205.02 ± 1.0% | not timed | not timed | 51.15 ± 0.3% | 92.54 ± 4.1% | not timed | not timed | 205.43 ± 0.8% | | 1.00 | 4.01 | 2.22 |
| 12-dictionary/compile-single | 1 | 0.39 ± 1.2% | not timed | not timed | 0.08 ± 0.9% | 0.13 ± 17.5% | not timed | not timed | 0.39 ± 1.6% | | 1.00 | 5.05 | 3.07 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.84 ± 1.1% | not timed | not timed | 8.41 ± 0.2% | 0.83 ± 21.6% | not timed | not timed | 10.24 ± 1.2% | | 0.96 | 1.17 | 11.83 |
| dictionary/search/english-10 | 690 | 467.28 ± 6.4% | not timed | not timed | 250.60 ± 3.0% | 0.01 ± 0.3% | not timed | not timed | 479.64 ± 6.6% | | 0.97 | 1.86 | 40751.35 |
| dictionary/search/english-15 | 15 | 582.16 ± 1.3% | not timed | not timed | 540.78 ± 0.2% | 0.56 ± 0.1% | not timed | not timed | 581.94 ± 1.0% | | 1.00 | 1.08 | 1038.76 |
| folly/awyer-inn-busted | 1 | 32969.79 ± 0.1% | not timed | not timed | 149.02 ± 0.4% | 56.71 ± 3.2% | not timed | not timed | 32986.01 ± 0.7% | | 1.00 | 221.24 | 581.41 |
| folly/literal-never-match-rare | 0 | 24437.26 ± 1.3% | not timed | not timed | 20271.78 ± 0.1% | 38491.84 ± 1.2% | not timed | not timed | 24380.37 ± 0.9% | | 1.00 | 1.21 | 0.63 |
| folly/literal-never-match-frequent | 0 | 14724.14 ± 7.6% | not timed | not timed | 20225.81 ± 17.4% | 2018.37 ± 44.9% | not timed | not timed | 14820.03 ± 8.2% | | 0.99 | 0.73 | 7.30 |
| folly/literal-never-match-tricksy | 1 | 11221.40 ± 0.1% | not timed | not timed | 5593.12 ± 4.9% | 2521.61 ± 13.8% | not timed | not timed | 11226.63 ± 0.0% | | 1.00 | 2.01 | 4.45 |
| grep/every-line | 239963 | 1485.20 ± 2.7% | not timed | not timed | 1048.85 ± 0.2% | 414.10 ± 21.1% | not timed | not timed | 1492.81 ± 2.5% | | 0.99 | 1.42 | 3.59 |
| grep/long-words-ascii | 5073 | 584.41 ± 0.4% | not timed | not timed | 493.90 ± 0.2% | 59.82 ± 7.2% | not timed | not timed | 584.52 ± 0.2% | | 1.00 | 1.18 | 9.77 |
| imported/leipzig/twain | 811 | 22137.36 ± 1.2% | not timed | not timed | 19413.64 ± 1.5% | 12297.09 ± 12.0% | not timed | not timed | 22282.13 ± 2.8% | | 0.99 | 1.14 | 1.80 |
| imported/leipzig/twain-insensitive | 965 | 9474.01 ± 3.5% | not timed | not timed | 3956.14 ± 0.7% | 52.23 ± 0.1% | not timed | not timed | 9701.18 ± 2.5% | | 0.98 | 2.39 | 181.40 |
| imported/leipzig/shing | 1540 | 16544.37 ± 5.9% | not timed | not timed | 14208.96 ± 0.5% | 44.45 ± 0.1% | not timed | not timed | 16997.04 ± 6.4% | | 0.97 | 1.16 | 372.23 |
| imported/leipzig/huck-saw | 262 | 7379.46 ± 5.2% | not timed | not timed | 5195.46 ± 1.4% | 43.25 ± 0.1% | not timed | not timed | 7736.74 ± 4.5% | | 0.95 | 1.42 | 170.63 |
| imported/leipzig/word-ending-nn | 262 | 611.73 ± 2.0% | not timed | not timed | 587.33 ± 1.2% | 33.65 ± 0.1% | not timed | not timed | 613.32 ± 1.3% | | 1.00 | 1.04 | 18.18 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11466.80 ± 2.3% | not timed | not timed | 4603.18 ± 1.9% | 14.21 ± 0.2% | not timed | not timed | 11548.62 ± 2.1% | | 0.99 | 2.49 | 806.68 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7236.89 ± 6.0% | not timed | not timed | 5096.44 ± 2.0% | 22.85 ± 5.8% | not timed | not timed | 7303.85 ± 5.8% | | 0.99 | 1.42 | 316.68 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 3926.01 ± 1.1% | not timed | not timed | 505.61 ± 0.7% | 14.22 ± 0.1% | not timed | not timed | 3862.29 ± 1.1% | | 1.02 | 7.76 | 276.09 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 6835.03 ± 99.7% | not timed | not timed | 587.56 ± 4.9% | 14.74 ± 0.2% | not timed | not timed | 6926.47 ± 3.2% | | 0.99 | 11.63 | 463.79 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6665.60 ± 4.0% | not timed | not timed | 588.70 ± 0.7% | 12.30 ± 0.2% | not timed | not timed | 6696.39 ± 3.8% | | 1.00 | 11.32 | 542.13 |
| imported/leipzig/tom-river | 2 | 6020.48 ± 5.1% | not timed | not timed | 4686.21 ± 4.3% | 41.76 ± 0.1% | not timed | not timed | 6176.20 ± 7.1% | | 0.97 | 1.28 | 144.18 |
| imported/leipzig/ing | 78424 | 601.96 ± 1.1% | not timed | not timed | 546.27 ± 0.3% | 35.78 ± 4.4% | not timed | not timed | 601.15 ± 0.9% | | 1.00 | 1.10 | 16.83 |
| imported/leipzig/ing-whitespace | 55248 | 1938.96 ± 0.8% | not timed | not timed | 2225.00 ± 0.5% | 27.11 ± 3.6% | not timed | not timed | 1936.43 ± 0.8% | | 1.00 | 0.87 | 71.53 |
| imported/leipzig/awyer-inn | 209 | 5892.77 ± 4.3% | not timed | not timed | 3939.79 ± 47.0% | 29.95 ± 0.2% | not timed | not timed | 5908.17 ± 2.8% | | 1.00 | 1.50 | 196.73 |
| imported/leipzig/quotes-bounded | 8886 | 2424.75 ± 1.5% | not timed | not timed | 3005.47 ± 1.2% | 49.00 ± 0.1% | not timed | not timed | 2430.07 ± 1.1% | | 1.00 | 0.81 | 49.48 |
| imported/leipzig/non-ascii-alternate | 2 | 11597.96 ± 5.9% | not timed | not timed | 5153.17 ± 7.9% | 66.95 ± 0.1% | not timed | not timed | 11881.25 ± 4.1% | | 0.98 | 2.25 | 173.23 |
| imported/leipzig/math-symbols | 69 | 2616.88 ± 1.7% | not timed | not timed | 583.26 ± 1.0% | 44.72 ± 0.1% | not timed | not timed | 2624.45 ± 1.4% | | 1.00 | 4.49 | 58.51 |
| imported/leipzig/bounded-strings-ending-z | 0 | 586.78 ± 0.7% | not timed | not timed | 581.58 ± 5.9% | 30.84 ± 1.0% | not timed | not timed | 592.00 ± 0.8% | | 0.99 | 1.01 | 19.03 |
| imported/lh3lh3-reb/uri | 17549 | 1180.48 ± 0.4% | not timed | not timed | 1200.95 ± 0.4% | 35.44 ± 2.9% | not timed | not timed | 1178.91 ± 0.3% | | 1.00 | 0.98 | 33.30 |
| imported/lh3lh3-reb/email | 15057 | 1567.35 ± 40.9% | not timed | not timed | 1259.36 ± 59.8% | 38.66 ± 7.7% | not timed | not timed | 1564.01 ± 9.8% | | 1.00 | 1.24 | 40.54 |
| imported/lh3lh3-reb/date | 668 | 1295.95 ± 0.9% | not timed | not timed | 1118.80 ± 0.2% | 59.73 ± 3.8% | not timed | not timed | 1295.86 ± 0.7% | | 1.00 | 1.16 | 21.70 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 768.43 ± 29.9% | not timed | not timed | 440.71 ± 0.2% | 19.74 ± 1.3% | not timed | not timed | 766.74 ± 0.2% | | 1.00 | 1.74 | 38.92 |
| imported/mariomka/email | 92 | 31639.76 ± 1.5% | not timed | not timed | 33121.46 ± 12.4% | 42.33 ± 1.0% | not timed | not timed | 32209.92 ± 8.9% | | 0.98 | 0.96 | 747.38 |
| imported/mariomka/uri | 5301 | 6133.54 ± 2.4% | not timed | not timed | 6405.66 ± 1.3% | 42.57 ± 0.2% | not timed | not timed | 6191.84 ± 2.2% | | 0.99 | 0.96 | 144.08 |
| imported/mariomka/ip | 5 | 2896.94 ± 4.4% | not timed | not timed | 2964.82 ± 0.9% | 27.68 ± 0.4% | not timed | not timed | 2865.41 ± 5.9% | | 1.01 | 0.98 | 104.67 |
| imported/rsc/no-exponential | 0 | 818.71 ± 0.3% | not timed | not timed | 357.38 ± 0.1% | 29.48 ± 0.4% | not timed | not timed | 823.48 ± 0.2% | | 0.99 | 2.29 | 27.78 |
| imported/rsc/literal | 1 | 3012.93 ± 1.8% | not timed | not timed | 1724.05 ± 0.2% | 263.06 ± 15.8% | not timed | not timed | 3000.00 ± 4.0% | | 1.00 | 1.75 | 11.45 |
| imported/rsc/not-literal | 2 | 1190.26 ± 0.2% | not timed | not timed | 955.77 ± 0.1% | 59.31 ± 10.0% | not timed | not timed | 1185.26 ± 1.4% | | 1.00 | 1.25 | 20.07 |
| imported/rsc/match-class | 1 | 2324.57 ± 1.4% | not timed | not timed | 2109.33 ± 0.1% | 76.72 ± 7.4% | not timed | not timed | 2308.81 ± 1.2% | | 1.01 | 1.10 | 30.30 |
| imported/rsc/match-class-in-range | 1 | 2304.16 ± 0.2% | not timed | not timed | 2692.91 ± 0.2% | 78.86 ± 8.0% | not timed | not timed | 2299.85 ± 1.4% | | 1.00 | 0.86 | 29.22 |
| imported/rsc/match-class-unicode | 1 | 590.34 ± 0.2% | not timed | not timed | 511.52 ± 0.1% | 87.93 ± 0.1% | not timed | not timed | 591.07 ± 0.2% | | 1.00 | 1.15 | 6.71 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1839.93 ± 0.4% | not timed | not timed | 997.75 ± 0.1% | 311.23 ± 0.9% | not timed | not timed | 1833.14 ± 0.3% | | 1.00 | 1.84 | 5.91 |
| imported/rsc/anchored-literal-long-non-match | 0 | 27517.55 ± 7.1% | not timed | not timed | 14255.63 ± 0.2% | 4638.76 ± 0.8% | not timed | not timed | 27610.51 ± 7.4% | | 1.00 | 1.93 | 5.93 |
| imported/rsc/anchored-literal-short-match | 4 | 889.79 ± 6.3% | not timed | not timed | 501.85 ± 0.2% | 112.57 ± 14.6% | not timed | not timed | 936.11 ± 1.3% | | 0.95 | 1.77 | 7.90 |
| imported/rsc/anchored-literal-long-match | 4 | 13046.69 ± 8.5% | not timed | not timed | 7551.88 ± 0.2% | 1612.05 ± 4.0% | not timed | not timed | 13070.81 ± 8.4% | | 1.00 | 1.73 | 8.09 |
| imported/rsc/one-pass-short | 17 | 516.59 ± 1.3% | not timed | not timed | 232.82 ± 0.3% | 40.96 ± 14.1% | not timed | not timed | 511.30 ± 7.6% | | 1.01 | 2.22 | 12.61 |
| imported/rsc/one-pass-short-not | 17 | 309.81 ± 2.5% | not timed | not timed | 249.86 ± 0.2% | 36.67 ± 15.6% | not timed | not timed | 310.13 ± 2.3% | | 1.00 | 1.24 | 8.45 |
| imported/rsc/one-pass-long-prefix | 26 | 474.66 ± 5.4% | not timed | not timed | 288.63 ± 0.2% | 122.86 ± 7.1% | not timed | not timed | 426.62 ± 1.8% | | 1.11 | 1.64 | 3.86 |
| imported/rsc/one-pass-long-prefix-not | 26 | 483.13 ± 2.1% | not timed | not timed | 288.86 ± 0.0% | 87.36 ± 13.7% | not timed | not timed | 448.91 ± 1.6% | | 1.08 | 1.67 | 5.53 |
| imported/rsc/long-needle1 | 31 | 24568.08 ± 0.1% | not timed | not timed | 20300.47 ± 0.1% | 5.07 ± 0.5% | not timed | not timed | 24557.08 ± 0.2% | | 1.00 | 1.21 | 4850.16 |
| imported/rsc/long-needle2 | 31 | 24567.56 ± 0.1% | not timed | not timed | 297.85 ± 0.1% | 5.10 ± 0.4% | not timed | not timed | 24572.40 ± 0.0% | | 1.00 | 82.48 | 4821.19 |
| imported/rsc/easy0-32 | 26 | 1770.53 ± 1.8% | not timed | not timed | 1770.81 ± 0.1% | 179.66 ± 11.2% | not timed | not timed | 1779.80 ± 0.5% | | 0.99 | 1.00 | 9.85 |
| imported/rsc/easy0-1k | 26 | 15898.19 ± 7.7% | not timed | not timed | 13531.37 ± 0.1% | 2948.60 ± 19.0% | not timed | not timed | 15891.36 ± 1.8% | | 1.00 | 1.17 | 5.39 |
| imported/rsc/easy0-32k | 26 | 24331.03 ± 0.3% | not timed | not timed | 20098.41 ± 0.0% | 21850.52 ± 23.3% | not timed | not timed | 24328.72 ± 1.4% | | 1.00 | 1.21 | 1.11 |
| imported/rsc/easy0-1mb | 26 | 24737.76 ± 0.1% | not timed | not timed | 20413.48 ± 0.0% | 39516.16 ± 0.1% | not timed | not timed | 24741.70 ± 0.1% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 885.07 ± 7.7% | not timed | not timed | 681.44 ± 0.2% | 181.31 ± 11.7% | not timed | not timed | 890.52 ± 2.6% | | 0.99 | 1.30 | 4.88 |
| imported/rsc/easy1-1k | 19 | 18040.44 ± 7.1% | not timed | not timed | 14004.59 ± 0.0% | 3025.52 ± 6.4% | not timed | not timed | 18242.68 ± 2.1% | | 0.99 | 1.29 | 5.96 |
| imported/rsc/easy1-32k | 19 | 573712.65 ± 2.7% | not timed | not timed | 437441.60 ± 0.2% | 23408.33 ± 10.9% | not timed | not timed | 571386.38 ± 0.1% | | 1.00 | 1.31 | 24.51 |
| imported/rsc/easy1-1mb | 19 | 18364205.12 ± 0.1% | not timed | not timed | 14161966.47 ± 0.1% | 39619.29 ± 0.1% | not timed | not timed | 18346747.17 ± 0.2% | | 1.00 | 1.30 | 463.52 |
| imported/rsc/medium-32 | 27 | 814.00 ± 6.5% | not timed | not timed | 666.21 ± 0.1% | 94.00 ± 6.2% | not timed | not timed | 813.68 ± 1.8% | | 1.00 | 1.22 | 8.66 |
| imported/rsc/medium-1k | 27 | 14685.44 ± 1.3% | not timed | not timed | 12010.10 ± 0.2% | 95.98 ± 0.1% | not timed | not timed | 14588.71 ± 0.4% | | 1.01 | 1.22 | 153.00 |
| imported/rsc/medium-32k | 27 | 458234.01 ± 0.5% | not timed | not timed | 370958.68 ± 0.2% | 64.44 ± 0.1% | not timed | not timed | 454581.84 ± 0.2% | | 1.01 | 1.24 | 7111.43 |
| imported/rsc/medium-1mb | 27 | 14708777.45 ± 0.4% | not timed | not timed | 11915178.10 ± 0.1% | 64.44 ± 0.2% | not timed | not timed | 14624683.78 ± 0.6% | | 1.01 | 1.23 | 228245.39 |
| imported/rsc/hard-32 | 58 | 438.42 ± 2.5% | not timed | not timed | 409.17 ± 0.1% | 64.59 ± 10.5% | not timed | not timed | 438.02 ± 0.9% | | 1.00 | 1.07 | 6.79 |
| imported/rsc/hard-1k | 27 | 14116.38 ± 0.9% | not timed | not timed | 12060.15 ± 0.2% | 52.88 ± 0.2% | not timed | not timed | 14039.81 ± 0.2% | | 1.01 | 1.17 | 266.96 |
| imported/rsc/hard-32k | 27 | 440260.14 ± 0.8% | not timed | not timed | 376109.22 ± 0.0% | 39.20 ± 0.3% | not timed | not timed | 441307.16 ± 0.2% | | 1.00 | 1.17 | 11232.48 |
| imported/rsc/hard-1mb | 51 | 8653854.53 ± 0.2% | not timed | not timed | 8019198.59 ± 0.1% | 39.28 ± 0.2% | not timed | not timed | 8596059.39 ± 0.1% | | 1.01 | 1.08 | 220304.01 |
| imported/rsc/reallyhard0-32 | 58 | 296.37 ± 8.2% | not timed | not timed | 253.08 ± 0.2% | 64.23 ± 3.1% | not timed | not timed | 294.54 ± 0.4% | | 1.01 | 1.17 | 4.61 |
| imported/rsc/reallyhard0-1k | 27 | 614.02 ± 0.2% | not timed | not timed | 577.42 ± 0.0% | 52.56 ± 0.3% | not timed | not timed | 607.30 ± 0.1% | | 1.01 | 1.06 | 11.68 |
| imported/rsc/reallyhard0-32k | 27 | 622.59 ± 0.9% | not timed | not timed | 587.37 ± 0.2% | 39.23 ± 0.1% | not timed | not timed | 618.30 ± 0.9% | | 1.01 | 1.06 | 15.87 |
| imported/rsc/reallyhard0-1mb | 51 | 569.65 ± 0.2% | not timed | not timed | 594.52 ± 1.0% | 39.22 ± 0.1% | not timed | not timed | 599.93 ± 0.1% | | 0.95 | 0.96 | 14.52 |
| imported/rsc/reallyreallyhard0-32 | 47 | 342.42 ± 1.9% | not timed | not timed | 217.03 ± 0.1% | 81.79 ± 6.5% | not timed | not timed | 342.58 ± 2.2% | | 1.00 | 1.58 | 4.19 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8082.62 ± 2.0% | not timed | not timed | 6813.30 ± 0.6% | 45.19 ± 8.3% | not timed | not timed | 8080.72 ± 0.3% | | 1.00 | 1.19 | 178.88 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23238.47 ± 0.1% | not timed | not timed | 19194.05 ± 0.2% | 33.43 ± 0.1% | not timed | not timed | 23242.02 ± 0.1% | | 1.00 | 1.21 | 695.11 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24659.54 ± 0.0% | not timed | not timed | 20318.54 ± 0.2% | 33.47 ± 0.1% | not timed | not timed | 24663.97 ± 0.1% | | 1.00 | 1.21 | 736.76 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 335.68 ± 1.4% | not timed | not timed | 240.27 ± 0.1% | 80.79 ± 7.5% | not timed | not timed | 336.55 ± 1.5% | | 1.00 | 1.40 | 4.15 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6927.67 ± 6.5% | not timed | not timed | 7183.79 ± 0.0% | 45.41 ± 0.3% | not timed | not timed | 6898.05 ± 0.1% | | 1.00 | 0.96 | 152.56 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22845.77 ± 0.3% | not timed | not timed | 19232.61 ± 0.0% | 33.09 ± 0.1% | not timed | not timed | 22876.67 ± 0.0% | | 1.00 | 1.19 | 690.31 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24619.81 ± 0.1% | not timed | not timed | 20320.58 ± 0.0% | 32.87 ± 0.1% | not timed | not timed | 24611.06 ± 0.2% | | 1.00 | 1.21 | 748.97 |
| imported/sherlock/name-sherlock | 776 | 22296.30 ± 1.9% | not timed | not timed | 19071.81 ± 0.1% | 11302.83 ± 21.5% | not timed | not timed | 22300.81 ± 2.9% | | 1.00 | 1.17 | 1.97 |
| imported/sherlock/name-holmes | 2766 | 16048.17 ± 1.4% | not timed | not timed | 16480.78 ± 0.4% | 4055.83 ± 3.2% | not timed | not timed | 16242.67 ± 1.4% | | 0.99 | 0.97 | 3.96 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22418.19 ± 1.8% | not timed | not timed | 19169.19 ± 0.1% | 10120.74 ± 16.8% | not timed | not timed | 22418.42 ± 1.8% | | 1.00 | 1.17 | 2.22 |
| imported/sherlock/name-sherlock-casei | 816 | 15138.39 ± 0.1% | not timed | not timed | 3868.29 ± 0.1% | 42.02 ± 0.1% | not timed | not timed | 15139.07 ± 0.1% | | 1.00 | 3.91 | 360.24 |
| imported/sherlock/name-holmes-casei | 2802 | 10650.26 ± 0.1% | not timed | not timed | 3307.57 ± 0.1% | 51.79 ± 0.3% | not timed | not timed | 10654.14 ± 0.1% | | 1.00 | 3.22 | 205.65 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12907.33 ± 0.1% | not timed | not timed | 3831.93 ± 0.0% | 42.00 ± 0.2% | not timed | not timed | 12912.37 ± 0.1% | | 1.00 | 3.37 | 307.35 |
| imported/sherlock/name-whitespace | 1461 | 18032.26 ± 1.5% | not timed | not timed | 15992.19 ± 0.1% | 8140.76 ± 23.9% | not timed | not timed | 18035.83 ± 1.3% | | 1.00 | 1.13 | 2.22 |
| imported/sherlock/name-alt1 | 1142 | 11425.04 ± 2.5% | not timed | not timed | 19756.43 ± 0.1% | 5627.52 ± 26.9% | not timed | not timed | 11446.17 ± 0.1% | | 1.00 | 0.58 | 2.03 |
| imported/sherlock/name-alt2 | 3542 | 9671.07 ± 0.5% | not timed | not timed | 3697.02 ± 0.1% | 40.97 ± 4.9% | not timed | not timed | 9673.44 ± 0.2% | | 1.00 | 2.62 | 236.04 |
| imported/sherlock/name-alt3 | 4507 | 6494.36 ± 0.8% | not timed | not timed | 3586.43 ± 0.1% | 13.31 ± 2.2% | not timed | not timed | 6495.66 ± 0.1% | | 1.00 | 1.81 | 488.03 |
| imported/sherlock/name-alt3-casei | 4593 | 2113.18 ± 12.2% | not timed | not timed | 332.84 ± 0.5% | 8.59 ± 0.2% | not timed | not timed | 2113.01 ± 5.5% | | 1.00 | 6.35 | 246.14 |
| imported/sherlock/name-alt4 | 3686 | 7303.03 ± 0.2% | not timed | not timed | 3789.87 ± 0.1% | 42.23 ± 0.1% | not timed | not timed | 7291.45 ± 0.1% | | 1.00 | 1.93 | 172.94 |
| imported/sherlock/name-alt4-casei | 4254 | 4143.82 ± 4.0% | not timed | not timed | 2875.32 ± 0.8% | 25.14 ± 0.6% | not timed | not timed | 4148.77 ± 1.6% | | 1.00 | 1.44 | 164.82 |
| imported/sherlock/name-alt5 | 4028 | 6790.29 ± 0.1% | not timed | not timed | 3648.10 ± 0.1% | 28.07 ± 5.4% | not timed | not timed | 6788.53 ± 0.1% | | 1.00 | 1.86 | 241.89 |
| imported/sherlock/name-alt5-casei | 4104 | 5008.77 ± 1.9% | not timed | not timed | 2410.27 ± 0.2% | 18.30 ± 0.2% | not timed | not timed | 5017.98 ± 0.5% | | 1.00 | 2.08 | 273.71 |
| imported/sherlock/no-match-uncommon | 0 | 24728.25 ± 0.1% | not timed | not timed | 20398.26 ± 0.0% | 36124.91 ± 0.0% | not timed | not timed | 24726.84 ± 0.1% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23297.31 ± 0.1% | not timed | not timed | 20399.72 ± 0.0% | 1223.97 ± 1.7% | not timed | not timed | 23286.16 ± 0.1% | | 1.00 | 1.14 | 19.03 |
| imported/sherlock/no-match-really-common | 0 | 18779.03 ± 0.1% | not timed | not timed | 20180.17 ± 1.6% | 1218.82 ± 1.2% | not timed | not timed | 18797.65 ± 0.1% | | 1.00 | 0.93 | 15.41 |
| imported/sherlock/the-lower | 21654 | 2334.14 ± 4.8% | not timed | not timed | 2919.38 ± 1.1% | 294.17 ± 21.6% | not timed | not timed | 2335.09 ± 3.2% | | 1.00 | 0.80 | 7.93 |
| imported/sherlock/the-upper | 2223 | 13382.82 ± 1.0% | not timed | not timed | 15095.89 ± 1.2% | 3096.68 ± 18.9% | not timed | not timed | 13426.16 ± 0.8% | | 1.00 | 0.89 | 4.32 |
| imported/sherlock/the-casei | 23961 | 2012.17 ± 5.1% | not timed | not timed | 1390.42 ± 1.8% | 47.71 ± 35.6% | not timed | not timed | 2021.14 ± 2.9% | | 1.00 | 1.45 | 42.18 |
| imported/sherlock/everything-greedy | 581881 | 312.06 ± 0.6% | not timed | not timed | 190.91 ± 0.1% | 39.90 ± 33.8% | not timed | not timed | 312.46 ± 0.6% | | 1.00 | 1.63 | 7.82 |
| imported/sherlock/everything-greedy-nl | 594933 | 508.81 ± 0.1% | not timed | not timed | 243.73 ± 0.2% | 44.91 ± 0.3% | not timed | not timed | 507.31 ± 0.2% | | 1.00 | 2.09 | 11.33 |
| imported/sherlock/letters | 447175 | 65.13 ± 0.3% | not timed | not timed | 36.65 ± 0.1% | 6.56 ± 19.1% | not timed | not timed | 65.14 ± 4.9% | | 1.00 | 1.78 | 9.93 |
| imported/sherlock/letters-upper | 14180 | 469.78 ± 2.8% | not timed | not timed | 368.18 ± 0.2% | 35.41 ± 31.2% | not timed | not timed | 473.91 ± 1.9% | | 0.99 | 1.28 | 13.27 |
| imported/sherlock/letters-lower | 432995 | 66.03 ± 1.0% | not timed | not timed | 37.64 ± 0.1% | 7.10 ± 43.4% | not timed | not timed | 66.08 ± 0.6% | | 1.00 | 1.75 | 9.29 |
| imported/sherlock/words | 447639 | 109.51 ± 0.5% | not timed | not timed | 87.53 ± 0.1% | 16.83 ± 11.9% | not timed | not timed | 109.18 ± 2.3% | | 1.00 | 1.25 | 6.51 |
| imported/sherlock/before-holmes | 4073 | 11983.26 ± 0.1% | not timed | not timed | 10798.09 ± 0.4% | 30.88 ± 0.2% | not timed | not timed | 11997.78 ± 0.1% | | 1.00 | 1.11 | 388.05 |
| imported/sherlock/before-after-holmes | 2593 | 12027.52 ± 0.1% | not timed | not timed | 11887.21 ± 0.5% | 31.00 ± 0.1% | not timed | not timed | 12020.02 ± 0.1% | | 1.00 | 1.01 | 387.99 |
| imported/sherlock/holmes-cochar-watson | 150 | 5959.64 ± 0.6% | not timed | not timed | 3490.57 ± 0.1% | 40.86 ± 5.9% | not timed | not timed | 5960.26 ± 0.2% | | 1.00 | 1.71 | 145.86 |
| imported/sherlock/holmes-coword-watson | 14309 | 1157.11 ± 0.2% | not timed | not timed | 1116.81 ± 0.6% | 9.05 ± 1.4% | not timed | not timed | 1157.53 ± 0.1% | | 1.00 | 1.04 | 127.85 |
| imported/sherlock/quotes | 14437 | 1744.32 ± 3.7% | not timed | not timed | 1862.44 ± 0.8% | 44.58 ± 0.3% | not timed | not timed | 1742.33 ± 1.9% | | 1.00 | 0.94 | 39.13 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20165.85 ± 0.1% | not timed | not timed | 17317.88 ± 0.1% | 50.44 ± 1.4% | not timed | not timed | 20158.04 ± 0.1% | | 1.00 | 1.16 | 399.81 |
| imported/sherlock/word-ending-n | 35297 | 503.62 ± 3.1% | not timed | not timed | 406.86 ± 1.9% | 32.02 ± 24.1% | not timed | not timed | 504.88 ± 2.5% | | 1.00 | 1.24 | 15.73 |
| imported/sherlock/repeated-class-negation | 2130 | 15746.64 ± 0.3% | not timed | not timed | 14079.36 ± 1.0% | 14.22 ± 0.1% | not timed | not timed | 15748.49 ± 0.5% | | 1.00 | 1.12 | 1107.08 |
| imported/sherlock/ing-suffix | 20547 | 580.48 ± 0.9% | not timed | not timed | 507.86 ± 0.7% | 36.58 ± 0.4% | not timed | not timed | 581.77 ± 0.5% | | 1.00 | 1.14 | 15.87 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1906.44 ± 3.2% | not timed | not timed | 3156.21 ± 0.4% | 26.87 ± 0.9% | not timed | not timed | 1920.87 ± 2.5% | | 0.99 | 0.60 | 70.95 |
| opt/accelerate/whole-line | 239963 | 534.53 ± 0.5% | not timed | not timed | 406.81 ± 0.3% | 103.80 ± 12.4% | not timed | not timed | 534.39 ± 0.1% | | 1.00 | 1.31 | 5.15 |
| opt/accelerate/non-dna | 16745 | 426.83 ± 3.3% | not timed | not timed | 407.95 ± 0.2% | 39.45 ± 24.8% | not timed | not timed | 430.67 ± 0.7% | | 0.99 | 1.05 | 10.82 |
| opt/backtrack/words-english | 40536 | 189.24 ± 7.8% | not timed | not timed | 117.63 ± 0.1% | 25.05 ± 8.4% | not timed | not timed | 189.66 ± 1.1% | | 1.00 | 1.61 | 7.55 |
| opt/fixed-length/too-small-ascii | 0 | 1548.61 ± 11.8% | not timed | not timed | 690.73 ± 0.7% | 100.36 ± 0.7% | not timed | not timed | 1522.37 ± 11.6% | | 1.02 | 2.24 | 15.43 |
| opt/fixed-length/too-big-ascii | 0 | 12002.64 ± 4.2% | not timed | not timed | 5865.82 ± 0.1% | 167.99 ± 0.2% | not timed | not timed | 12027.66 ± 3.8% | | 1.00 | 2.05 | 71.45 |
| opt/fixed-length/go33484-1 | 0 | 2360422.06 ± 3.5% | not timed | not timed | 1133347.63 ± 0.1% | 84177.28 ± 1.1% | not timed | not timed | 2317029.13 ± 3.8% | | 1.02 | 2.08 | 28.04 |
| opt/fixed-length/go33484-2 | 0 | 2573673.90 ± 7.7% | not timed | not timed | 1135272.12 ± 0.2% | 39497.02 ± 0.7% | not timed | not timed | 2549844.01 ± 0.2% | | 1.01 | 2.27 | 65.16 |
| opt/fixed-length/go33484-3 | 0 | 259085.88 ± 0.6% | not timed | not timed | 112794.85 ± 0.2% | 974.12 ± 0.3% | not timed | not timed | 257187.95 ± 0.6% | | 1.01 | 2.30 | 265.97 |
| opt/literal-alt/one-pattern | 1 | 637.99 ± 1.9% | not timed | not timed | 540.19 ± 0.7% | 0.58 ± 0.4% | not timed | not timed | 636.37 ± 1.9% | | 1.00 | 1.18 | 1108.17 |
| opt/onepass/fn-predicate | 916 | 480.71 ± 0.5% | not timed | not timed | 387.15 ± 0.1% | 251.61 ± 14.8% | not timed | not timed | 479.80 ± 0.3% | | 1.00 | 1.24 | 1.91 |
| opt/onepass/first-three-words-english | 35128 | 255.15 ± 1.8% | not timed | not timed | 211.50 ± 0.2% | 99.17 ± 10.1% | not timed | not timed | 258.98 ± 1.6% | | 0.99 | 1.21 | 2.57 |
| opt/prefilter/literal-english | 1 | 23809.22 ± 0.1% | not timed | not timed | 20397.98 ± 0.1% | 17527.92 ± 0.6% | not timed | not timed | 23821.82 ± 0.2% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 13998.13 ± 0.1% | not timed | not timed | 4082.45 ± 0.1% | 42.42 ± 0.1% | not timed | not timed | 14002.44 ± 0.1% | | 1.00 | 3.43 | 330.00 |
| opt/prefilter/literal-russian | 1 | 24683.12 ± 0.1% | not timed | not timed | 20386.11 ± 0.1% | 3168.59 ± 0.0% | not timed | not timed | 24695.49 ± 0.1% | | 1.00 | 1.21 | 7.79 |
| opt/prefilter/literal-casei-russian | 1 | 8137.37 ± 0.1% | not timed | not timed | 3799.45 ± 0.2% | 42.56 ± 0.1% | not timed | not timed | 8138.14 ± 0.1% | | 1.00 | 2.14 | 191.19 |
| opt/prefilter/rust-functions | 948 | 6903.34 ± 1.1% | not timed | not timed | 10075.77 ± 0.6% | 2137.76 ± 0.4% | not timed | not timed | 6926.00 ± 1.2% | | 1.00 | 0.69 | 3.23 |
| opt/reverse-anchored/word-end | 1 | 39584568.99 ± 0.2% | not timed | not timed | 24085266.24 ± 0.3% | 66.78 ± 0.3% | not timed | not timed | 39585722.66 ± 0.4% | | 1.00 | 1.64 | 592789.86 |
| opt/reverse-inner/holmes | 2593 | 12025.07 ± 0.1% | not timed | not timed | 11900.52 ± 0.4% | 30.76 ± 0.5% | not timed | not timed | 12015.98 ± 0.1% | | 1.00 | 1.01 | 390.97 |
| opt/reverse-inner/email | 47 | 44689.27 ± 2.4% | not timed | not timed | 43443.86 ± 0.5% | 41.21 ± 0.1% | not timed | not timed | 45029.21 ± 1.6% | | 0.99 | 1.03 | 1084.34 |
| opt/reverse-inner/factored-prefix | 3542 | 610.51 ± 1.2% | not timed | not timed | 575.03 ± 0.3% | 16.80 ± 0.4% | not timed | not timed | 611.31 ± 0.3% | | 1.00 | 1.06 | 36.34 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31293.90 ± 0.3% | not timed | not timed | 593.85 ± 0.8% | 94.11 ± 0.1% | not timed | not timed | 31312.41 ± 0.2% | | 1.00 | 52.70 | 332.53 |
| opt/reverse-inner/no-quadratic-forward | 0 | 668.19 ± 4.4% | not timed | not timed | 275.01 ± 0.5% | 31.17 ± 0.2% | not timed | not timed | 696.91 ± 2.0% | | 0.96 | 2.43 | 21.44 |
| opt/reverse-suffix/holmes | 4073 | 11977.60 ± 0.1% | not timed | not timed | 10815.53 ± 0.3% | 30.92 ± 0.6% | not timed | not timed | 11999.87 ± 0.0% | | 1.00 | 1.11 | 387.33 |
| opt/reverse-suffix/no-quadratic | 0 | 31309.59 ± 0.1% | not timed | not timed | 590.33 ± 0.8% | 98.06 ± 0.1% | not timed | not timed | 31323.34 ± 0.2% | | 1.00 | 53.04 | 319.28 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 214.31 ± 2.1% | not timed | not timed | 202.70 ± 0.5% | 17.66 ± 14.0% | not timed | not timed | 212.34 ± 8.0% | | 1.01 | 1.06 | 12.13 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 213.94 ± 1.4% | not timed | not timed | 200.41 ± 0.4% | 19.12 ± 17.2% | not timed | not timed | 209.04 ± 8.2% | | 1.02 | 1.07 | 11.19 |
| reported/i1095-word-repetition/unicode-search | 512 | 256.65 ± 28.8% | not timed | not timed | 0.76 ± 0.7% | 142.01 ± 8.8% | not timed | not timed | 253.10 ± 23.6% | | 1.01 | 338.82 | 1.81 |
| reported/i1095-word-repetition/ascii-search | 256 | 316.62 ± 0.4% | not timed | not timed | 289.67 ± 0.1% | 133.70 ± 0.3% | not timed | not timed | 316.77 ± 0.2% | | 1.00 | 1.09 | 2.37 |
| reported/i13-subset-regex/original-ascii | 4094 | 11525.94 ± 1.2% | not timed | not timed | 4649.40 ± 1.0% | 14.24 ± 0.0% | not timed | not timed | 11582.11 ± 1.4% | | 1.00 | 2.48 | 809.13 |
| reported/i13-subset-regex/original-unicode | 4094 | 11498.24 ± 2.6% | not timed | not timed | 326.45 ± 2.4% | 14.25 ± 1.9% | not timed | not timed | 11510.59 ± 1.9% | | 1.00 | 35.22 | 807.01 |
| reported/i13-subset-regex/big-ascii | 1955 | 10863.15 ± 0.5% | not timed | not timed | 89.55 ± 3.8% | 12.27 ± 0.4% | not timed | not timed | 10789.90 ± 2.2% | | 1.01 | 121.31 | 885.43 |
| reported/i13-subset-regex/big-unicode | 1955 | 10796.23 ± 1.2% | not timed | not timed | 16.39 ± 54.9% | 12.29 ± 0.1% | not timed | not timed | 10919.26 ± 2.2% | | 0.99 | 658.88 | 878.76 |
| reported/i13-subset-regex/huge-ascii | 55 | 10108.26 ± 3.3% | not timed | not timed | 15.07 ± 0.1% | 11.32 ± 0.4% | not timed | not timed | 10220.51 ± 1.5% | | 0.99 | 670.58 | 892.67 |
| reported/i13-subset-regex/huge-unicode | 55 | 10137.52 ± 1.1% | not timed | not timed | 15.16 ± 0.4% | 11.33 ± 0.1% | not timed | not timed | 10171.95 ± 1.8% | | 1.00 | 668.60 | 895.00 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.97 ± 0.1% | not timed | not timed | 15.29 ± 0.2% | 11.32 ± 0.1% | not timed | not timed | 7.93 ± 0.1% | | 1.00 | 0.52 | 0.70 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.92 ± 0.1% | not timed | not timed | 15.15 ± 0.4% | 11.31 ± 0.2% | not timed | not timed | 7.92 ± 0.1% | | 1.00 | 0.52 | 0.70 |
| reported/i787-keywords/ascii | 5674 | 590.78 ± 1.8% | not timed | not timed | 125.17 ± 0.2% | 8.99 ± 0.6% | not timed | not timed | 589.26 ± 1.0% | | 1.00 | 4.72 | 65.71 |
| reported/i787-keywords/opt-ascii | 5674 | 590.43 ± 1.0% | not timed | not timed | 310.34 ± 0.9% | 14.68 ± 36.1% | not timed | not timed | 586.37 ± 2.2% | | 1.01 | 1.90 | 40.21 |
| slow/quadratic-regex-1x | 100 | 8.35 ± 0.5% | not timed | not timed | 6.12 ± 0.2% | 0.06 ± 0.6% | not timed | not timed | 8.36 ± 0.2% | | 1.00 | 1.36 | 140.76 |
| slow/quadratic-regex-2x | 199 | 3.78 ± 0.4% | not timed | not timed | 3.06 ± 0.1% | 0.02 ± 0.3% | not timed | not timed | 3.76 ± 0.2% | | 1.00 | 1.23 | 247.67 |
| slow/quadratic-haystack-1x | 100 | 33.12 ± 1.8% | not timed | not timed | 12.40 ± 0.0% | 1.22 ± 6.8% | not timed | not timed | 33.22 ± 2.0% | | 1.00 | 2.67 | 27.07 |
| slow/quadratic-haystack-2x | 200 | 30.69 ± 0.2% | not timed | not timed | 6.16 ± 0.0% | 0.66 ± 5.8% | not timed | not timed | 30.60 ± 2.0% | | 1.00 | 4.99 | 46.56 |
| unicode/codepoints/any-one | 1112064 | 398.42 ± 14.5% | not timed | not timed | 261.23 ± 0.3% | 22.69 ± 15.7% | not timed | not timed | 398.61 ± 0.7% | | 1.00 | 1.53 | 17.56 |
| unicode/codepoints/any-all | 4382592 | 279.67 ± 30.2% | not timed | not timed | 259.67 ± 0.8% | 152.71 ± 6.9% | not timed | not timed | 278.79 ± 21.3% | | 1.00 | 1.08 | 1.83 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.85 ± 0.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 618.77 ± 1.1% | not timed | not timed | 589.81 ± 0.8% | 179.50 ± 0.3% | not timed | not timed | 619.93 ± 0.7% | | 1.00 | 1.05 | 3.45 |
| unicode/overlapping-words/ascii | 6156 | 63.55 ± 0.3% | not timed | not timed | 47.80 ± 0.2% | 5.22 ± 5.4% | not timed | not timed | 63.56 ± 0.5% | | 1.00 | 1.33 | 12.17 |
| unicode/overlapping-words/english | 6156 | 23.92 ± 2.9% | not timed | not timed | 3.38 ± 0.5% | 3.13 ± 0.4% | not timed | not timed | 20.81 ± 2.5% | | 1.15 | 7.09 | 7.65 |
| unicode/overlapping-words/russian | 5710 | 10.43 ± 0.2% | not timed | not timed | 3.24 ± 0.9% | 8.32 ± 1.6% | not timed | not timed | 9.30 ± 0.8% | | 1.12 | 3.22 | 1.25 |
| unicode/word/boundary-any-english | 450561 | 140.62 ± 6.0% | not timed | not timed | 84.89 ± 0.2% | 14.55 ± 7.6% | not timed | not timed | 139.55 ± 1.9% | | 1.01 | 1.66 | 9.66 |
| unicode/word/boundary-long-english | 3466 | 625.46 ± 0.5% | not timed | not timed | 584.15 ± 0.8% | 42.54 ± 0.3% | not timed | not timed | 625.03 ± 0.3% | | 1.00 | 1.07 | 14.70 |
| unicode/word/around-holmes-english | 27 | 22458.96 ± 0.0% | not timed | not timed | 20181.75 ± 0.0% | 29.15 ± 0.2% | not timed | not timed | 22446.74 ± 0.2% | | 1.00 | 1.11 | 770.50 |
| wild/bibleref/long | 874 | 596.90 ± 0.6% | not timed | not timed | 570.90 ± 0.4% | 9.28 ± 0.3% | not timed | not timed | 593.22 ± 0.3% | | 1.01 | 1.05 | 64.35 |
| wild/bibleref/short | 30 | 36.75 ± 6.7% | not timed | not timed | 36.93 ± 0.4% | 19.28 ± 10.3% | not timed | not timed | 36.91 ± 2.5% | | 1.00 | 1.00 | 1.91 |
| wild/bibleref/line | 874 | 560.11 ± 2.7% | not timed | not timed | 261.20 ± 0.1% | 11.13 ± 0.2% | not timed | not timed | 558.18 ± 0.3% | | 1.00 | 2.14 | 50.32 |
| wild/caddy/caddy | 6 | 546.75 ± 2.1% | not timed | not timed | 294.38 ± 0.2% | 83.69 ± 8.5% | not timed | not timed | 557.34 ± 3.3% | | 0.98 | 1.86 | 6.53 |
| wild/dot-star-capture/rust-src-tools | 6 | 1543.68 ± 0.7% | not timed | not timed | 387.93 ± 0.2% | 17.63 ± 0.2% | not timed | not timed | 1540.45 ± 0.7% | | 1.00 | 3.98 | 87.57 |
| wild/ruff/noqa | 84 | 546.36 ± 0.3% | not timed | not timed | 506.91 ± 0.1% | 22.67 ± 2.0% | not timed | not timed | 545.89 ± 0.1% | | 1.00 | 1.08 | 24.10 |
| wild/ruff/unnecessary-coding-comment | 16 | 1103.54 ± 0.6% | not timed | not timed | 754.05 ± 0.1% | 171.33 ± 4.1% | not timed | not timed | 1101.34 ± 0.5% | | 1.00 | 1.46 | 6.44 |
| wild/ruff/string-quote-prefix | 2972 | 1684.08 ± 1.1% | not timed | not timed | 480.65 ± 0.2% | 439.81 ± 30.5% | not timed | not timed | 1690.44 ± 1.0% | | 1.00 | 3.50 | 3.83 |
| wild/ruff/space-around-operator | 1224378 | 288.53 ± 1.8% | not timed | not timed | 227.86 ± 0.1% | 22.66 ± 2.4% | not timed | not timed | 288.03 ± 2.1% | | 1.00 | 1.27 | 12.74 |
| wild/ruff/shebang | 282 | 1174.34 ± 0.6% | not timed | not timed | 387.65 ± 0.1% | 136.92 ± 11.6% | not timed | not timed | 1174.76 ± 0.6% | | 1.00 | 3.03 | 8.58 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15783.18 ± 0.5% | not timed | not timed | 14445.27 ± 0.4% | 8425.82 ± 1.2% | not timed | not timed | 15820.19 ± 0.5% | | 1.00 | 1.09 | 1.87 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15276.89 ± 0.9% | not timed | not timed | 14035.12 ± 0.3% | 8073.28 ± 1.6% | not timed | not timed | 15238.29 ± 0.8% | | 1.00 | 1.09 | 1.89 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15412.12 ± 2.7% | not timed | not timed | 14403.06 ± 3.0% | 8255.98 ± 1.6% | not timed | not timed | 15449.21 ± 0.8% | | 1.00 | 1.07 | 1.87 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9742.90 ± 6.0% | not timed | not timed | 14395.33 ± 4.3% | 8202.45 ± 18.2% | not timed | not timed | 9749.73 ± 19.8% | | 1.00 | 0.68 | 1.19 |
| wild/url/search | 234965 | 483.86 ± 0.4% | not timed | not timed | 76.70 ± 0.2% | 3.01 ± 1.0% | not timed | not timed | 484.74 ± 0.8% | | 1.00 | 6.31 | 160.51 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 11.1% | not timed | not timed | 0.01 ± 0.7% | 0.01 ± 17.8% | not timed | not timed | 0.03 ± 3.7% | | 1.00 | 3.18 | 4.14 |
| dictionary/compile/english-15 | 1 | 0.39 ± 9.3% | not timed | not timed | 0.08 ± 1.5% | 0.14 ± 14.6% | not timed | not timed | 0.39 ± 4.5% | | 1.00 | 5.05 | 2.90 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.29 ± 5.3% | not timed | not timed | 0.02 ± 0.9% | 40.36 ± 10.2% | not timed | not timed | 0.28 ± 17.1% | | 1.03 | 13.31 | 0.0071 |
| reported/i1095-word-repetition/ascii-compile | 1 | 61.47 ± 12.0% | not timed | not timed | 12.52 ± 0.3% | 68.35 ± 17.3% | not timed | not timed | 61.90 ± 2.8% | | 0.99 | 4.91 | 0.90 |
| reported/i787-keywords/compile | 1 | 40.56 ± 4.9% | not timed | not timed | 2.62 ± 0.9% | 21.27 ± 32.5% | not timed | not timed | 41.48 ± 0.5% | | 0.98 | 15.49 | 1.91 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 418.24 ± 2.2% | not timed | not timed | 142.19 ± 0.2% | 698.56 ± 13.8% | not timed | not timed | 423.72 ± 9.6% | | 0.99 | 2.94 | 0.60 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 52.36 ± 0.2% | not timed | not timed | 4.89 ± 0.8% | 53.63 ± 3.5% | not timed | not timed | 52.24 ± 0.1% | | 1.00 | 10.72 | 0.98 |
| unicode/compile/one-letter | 53 | 7.99 ± 3.4% | not timed | not timed | 5.52 ± 0.3% | 80.92 ± 21.4% | not timed | not timed | 8.02 ± 4.0% | | 1.00 | 1.45 | 0.0988 |
| unicode/compile/fifty-letters | 1 | 1.30 ± 6.5% | not timed | not timed | 0.11 ± 0.5% | 80.47 ± 18.3% | not timed | not timed | 1.31 ± 6.8% | | 1.00 | 11.51 | 0.0162 |
| unicode/compile/fifty-letters-ascii | 1 | 265.98 ± 8.4% | not timed | not timed | 60.11 ± 0.2% | 223.03 ± 13.9% | not timed | not timed | 270.10 ± 3.9% | | 0.98 | 4.42 | 1.19 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 408.18 ± 4.3% | not timed | not timed | 44.94 ± 0.2% | 794.53 ± 2.8% | not timed | not timed | 419.68 ± 4.6% | | 0.97 | 9.08 | 0.51 |
| unicode/compile/match-every-line-ascii | 4 | 720.20 ± 5.0% | not timed | not timed | 182.80 ± 0.2% | 786.12 ± 13.1% | not timed | not timed | 726.57 ± 3.8% | | 0.99 | 3.94 | 0.92 |
| unicode/compile/negated-class-matches-codepoint | 1 | 361.92 ± 3.8% | not timed | not timed | 47.99 ± 2.8% | 1472.75 ± 10.6% | not timed | not timed | 369.20 ± 3.2% | | 0.98 | 7.54 | 0.25 |
| wild/bibleref/compile | 3 | 7.07 ± 3.0% | not timed | not timed | 2.41 ± 3.0% | 39.84 ± 10.0% | not timed | not timed | 7.12 ± 6.0% | | 0.99 | 2.94 | 0.18 |
| wild/url/compile | 1 | 0.71 ± 1.2% | not timed | not timed | 0.16 ± 0.5% | 0.52 ± 23.1% | not timed | not timed | 0.71 ± 2.0% | | 1.00 | 4.51 | 1.36 |

