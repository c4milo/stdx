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
| literal: a word | 217 | 21876.18 ± 0.0% | 12577.38 ± 0.1% | 34.69 ± 0.2% | 19109.19 ± 0.2% | 12225.04 ± 2.8% | 20.17 ± 0.3% | 122.73 ± 0.0% | 21872.82 ± 0.2% | 1.74 | 1.00 | 1.14 | 1.79 |
| literal: a word that is not there | 0 | 24710.05 ± 0.0% | 11884.28 ± 0.3% | 34.73 ± 0.3% | 20402.37 ± 0.0% | 28763.79 ± 0.2% | 19.96 ± 0.1% | 117.64 ± 0.1% | 24710.89 ± 0.1% | 2.08 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7119.99 ± 0.9% | 2183.98 ± 2.0% | 17.96 ± 0.3% | 3835.95 ± 0.2% | 29.81 ± 5.4% | 6.04 ± 0.0% | 8.82 ± 4.0% | 7115.67 ± 0.6% | 3.26 | 1.00 | 1.86 | 238.81 |
| literal: a word in any case | 217 | 14290.23 ± 0.1% | 2349.50 ± 4.1% | 25.79 ± 0.4% | 3838.99 ± 0.1% | 56.16 ± 1.2% | refused | differs | 14289.05 ± 0.1% | 6.08 | 1.00 | 3.72 | 254.47 |
| literal: an href attribute | 33 | 19044.44 ± 0.2% | 630.49 ± 0.9% | 33.23 ± 0.1% | 18102.03 ± 0.7% | 2429.12 ± 2.6% | 15.19 ± 0.4% | 110.14 ± 0.5% | 19034.23 ± 0.3% | 30.21 | 1.00 | 1.05 | 7.84 |
| literal: a word, second text | 123 | 22766.70 ± 0.2% | 6170.62 ± 0.7% | 34.68 ± 0.1% | 18914.81 ± 0.1% | 9657.24 ± 7.0% | 23.38 ± 0.1% | 107.27 ± 0.7% | 22760.86 ± 0.3% | 3.69 | 1.00 | 1.20 | 2.36 |
| class: two capitalized words | 1331 | 1270.33 ± 1.2% | 624.77 ± 0.4% | 32.78 ± 0.1% | 566.56 ± 0.2% | 51.79 ± 12.5% | 16.95 ± 0.2% | 97.20 ± 0.3% | 1274.53 ± 0.5% | 2.03 | 1.00 | 2.24 | 24.53 |
| class: a word that ends in ing | 3399 | 594.93 ± 0.4% | 593.50 ± 0.2% | 23.25 ± 0.2% | 532.51 ± 0.5% | 37.39 ± 8.9% | 9.31 ± 0.1% | 27.93 ± 0.4% | 596.63 ± 0.4% | 1.00 | 1.00 | 1.12 | 15.91 |
| class: a word in capitals | 2332 | 1799.66 ± 1.0% | 622.03 ± 0.5% | 34.04 ± 0.3% | 557.42 ± 0.1% | 55.17 ± 0.2% | 19.58 ± 0.2% | 119.56 ± 0.8% | 1808.87 ± 1.2% | 2.89 | 0.99 | 3.23 | 32.62 |
| class: a number | 8288 | 3530.32 ± 0.6% | 849.05 ± 0.1% | 34.12 ± 0.2% | 1958.30 ± 0.1% | 51.96 ± 16.6% | 0.64 ± 0.1% | 84.38 ± 0.5% | 3528.80 ± 1.4% | 4.16 | 1.00 | 1.80 | 67.94 |
| class: two capitalized words, second text | 5359 | 543.04 ± 0.7% | 545.60 ± 0.1% | 30.10 ± 0.1% | 473.99 ± 0.3% | 43.98 ± 9.5% | 19.39 ± 0.2% | 89.71 ± 0.4% | 544.44 ± 1.4% | 1.00 | 1.00 | 1.15 | 12.35 |
| other: a word between two words | 6104 | 795.62 ± 0.2% | 627.45 ± 0.8% | 30.00 ± 0.1% | 778.42 ± 0.5% | 140.88 ± 3.5% | 13.01 ± 0.2% | 98.64 ± 0.2% | 798.39 ± 1.0% | 1.27 | 1.00 | 1.02 | 5.65 |
| other: a number before a unit, second text | 1481 | 7352.01 ± 0.5% | 1381.45 ± 0.1% | 32.94 ± 0.2% | 7448.14 ± 0.2% | 52.44 ± 0.2% | 20.63 ± 0.1% | 92.78 ± 0.4% | 7302.78 ± 0.5% | 5.32 | 1.01 | 0.99 | 140.20 |
| other: a heading's start tag | 110 | 16144.04 ± 0.1% | 754.19 ± 0.4% | 33.87 ± 0.3% | 1763.15 ± 0.1% | 1682.69 ± 6.7% | 18.67 ± 0.8% | 123.70 ± 0.1% | 16169.41 ± 0.1% | 21.41 | 1.00 | 9.16 | 9.59 |
| other: a whole word | 217 | 18921.95 ± 0.1% | 619.61 ± 0.4% | 33.04 ± 0.3% | 16154.82 ± 0.5% | 65.47 ± 0.3% | 17.30 ± 0.1% | 76.49 ± 0.3% | 18967.82 ± 0.1% | 30.54 | 1.00 | 1.17 | 289.03 |
| other: a line's first word, second text | 3716 | 3169.93 ± 2.2% | 617.57 ± 0.4% | 37.78 ± 1.4% | 2269.19 ± 0.6% | 85.73 ± 3.5% | refused | refused | 3123.06 ± 1.9% | 5.13 | 1.02 | 1.40 | 36.97 |
| other: fourteen octets before an x | 87 | 28737.86 ± 0.3% | 329.71 ± 0.3% | 10.18 ± 0.2% | 4442.19 ± 0.2% | 13.31 ± 0.4% | differs | 25.31 ± 0.4% | 28720.48 ± 0.4% | 87.16 | 1.00 | 6.47 | 2159.21 |
| other: a Greek word | 21815 | 546.23 ± 0.2% | 415.53 ± 0.3% | 47.17 ± 0.1% | 299.77 ± 0.2% | 68.42 ± 7.2% | differs | refused | 547.42 ± 0.2% | 1.31 | 1.00 | 1.82 | 7.98 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.63 ± 0.2% | 33.60 ± 0.1% | 1.31 ± 0.3% | 18.84 ± 0.2% | 3.45 ± 0.2% | differs | 5.64 ± 1.1% | 33.58 ± 0.6% | 1.00 | 1.00 | 1.79 | 9.76 |
| a UUID | 32895 | 28.39 ± 0.2% | 28.34 ± 0.1% | 1.06 ± 0.2% | 14.56 ± 0.3% | 3.49 ± 0.8% | 0.82 ± 0.1% | 4.57 ± 0.8% | 28.32 ± 0.4% | 1.00 | 1.00 | 1.95 | 8.13 |
| an IPv4 address | 33176 | 44.66 ± 0.3% | 44.75 ± 0.2% | 2.95 ± 0.3% | 27.64 ± 0.1% | 8.33 ± 0.2% | differs | 5.84 ± 0.4% | 44.71 ± 0.6% | 1.00 | 1.00 | 1.62 | 5.36 |
| a date and time | 32954 | 39.09 ± 0.7% | 39.25 ± 0.4% | 2.16 ± 0.4% | 20.73 ± 0.2% | 9.30 ± 2.7% | 1.35 ± 0.0% | 9.50 ± 0.5% | 39.12 ± 0.8% | 1.00 | 1.00 | 1.89 | 4.20 |
| a field path | 32606 | 37.48 ± 0.2% | 37.55 ± 0.2% | 1.49 ± 0.2% | 22.29 ± 0.1% | 4.32 ± 0.1% | differs | 3.88 ± 0.9% | 37.55 ± 0.4% | 1.00 | 1.00 | 1.68 | 8.67 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 14.48 ± 2.5% | 14.51 ± 2.5% | 14.52 ± 0.5% | 13.22 ± 0.1% | 6.64 ± 1.4% | 1.09 ± 0.5% | none | 14.47 ± 1.0% | 1.00 | 1.00 | 1.09 | 2.18 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 247.05 ± 0.5% | 246.84 ± 0.7% | 286.75 ± 0.1% | 109.00 ± 0.8% | 287.05 ± 0.8% | 581.38 ± 2.0% | 4518.20 ± 4.2% | 246.46 ± 0.7% | 1.00 | 1.00 | 2.27 | 0.86 |
| a UUID | 62 | 168.41 ± 0.3% | 168.73 ± 0.3% | 186.30 ± 0.2% | 55.97 ± 0.7% | 133.04 ± 1.4% | 213.66 ± 1.1% | 5900.34 ± 3.9% | 168.61 ± 0.4% | 1.00 | 1.00 | 3.01 | 1.27 |
| an IPv4 address | 29 | 498.86 ± 0.6% | 498.75 ± 0.2% | 693.20 ± 0.1% | 95.44 ± 0.1% | 179.71 ± 1.3% | 365.96 ± 0.3% | 10069.14 ± 0.9% | 499.13 ± 0.5% | 1.00 | 1.00 | 5.23 | 2.78 |
| a date and time | 56 | 327.51 ± 0.1% | 327.25 ± 0.5% | 400.93 ± 1.0% | 90.50 ± 2.0% | 188.98 ± 2.3% | 381.10 ± 1.7% | 7037.45 ± 1.5% | 327.09 ± 0.6% | 1.00 | 1.00 | 3.62 | 1.73 |
| a field path | 39 | 245.07 ± 0.4% | 245.22 ± 0.4% | 283.86 ± 0.3% | 101.04 ± 0.1% | 266.66 ± 1.2% | 597.58 ± 3.0% | 5899.25 ± 4.3% | 244.94 ± 0.4% | 1.00 | 1.00 | 2.43 | 0.92 |
| literal: a word | 7 | 668.33 ± 1.3% | 716.96 ± 0.4% | 1177.08 ± 0.3% | 635.36 ± 0.2% | 842.94 ± 2.7% | 1165.59 ± 0.3% | 34760.67 ± 0.5% | 670.00 ± 0.9% | 0.93 | 1.00 | 1.05 | 0.79 |
| literal: a word that is not there | 8 | 638.93 ± 2.5% | 679.98 ± 1.2% | 1097.46 ± 0.2% | 576.21 ± 0.1% | 805.53 ± 2.7% | 1084.99 ± 0.6% | 33655.99 ± 0.1% | 634.86 ± 1.4% | 0.94 | 1.01 | 1.11 | 0.79 |
| literal: one of four words | 26 | 271.34 ± 0.4% | 417.07 ± 0.5% | 541.36 ± 0.2% | 54.63 ± 0.9% | 318.52 ± 1.4% | 413.06 ± 0.2% | 22116.73 ± 2.7% | 272.05 ± 0.3% | 0.65 | 1.00 | 4.97 | 0.85 |
| literal: a word in any case | 11 | 503.83 ± 1.3% | 533.53 ± 0.8% | 763.94 ± 0.3% | 17.69 ± 0.3% | 882.41 ± 1.4% | refused | 30075.09 ± 0.8% | 504.45 ± 0.5% | 0.94 | 1.00 | 28.48 | 0.57 |
| literal: an href attribute | 12 | 355.89 ± 0.2% | 365.45 ± 0.5% | 464.26 ± 0.3% | 43.58 ± 0.5% | 641.36 ± 0.7% | 965.11 ± 1.4% | 26836.27 ± 1.4% | 356.20 ± 0.3% | 0.97 | 1.00 | 8.17 | 0.55 |
| literal: a word, second text | 10 | 579.94 ± 0.2% | 629.68 ± 1.3% | 965.50 ± 0.2% | 538.51 ± 1.3% | 708.38 ± 9.1% | 984.06 ± 0.8% | 33108.32 ± 0.1% | 580.14 ± 1.1% | 0.92 | 1.00 | 1.08 | 0.82 |
| class: two capitalized words | 23 | 520.07 ± 0.3% | 554.69 ± 1.2% | 795.68 ± 0.2% | 128.46 ± 0.2% | 670.95 ± 0.8% | 903.29 ± 0.6% | 7799.48 ± 3.5% | 520.69 ± 0.1% | 0.94 | 1.00 | 4.05 | 0.78 |
| class: a word that ends in ing | 9 | 627.77 ± 0.4% | 696.34 ± 0.8% | 1171.67 ± 0.2% | 168.28 ± 0.6% | 976.06 ± 1.2% | 1396.33 ± 0.3% | 20442.95 ± 1.9% | 628.70 ± 0.3% | 0.90 | 1.00 | 3.73 | 0.64 |
| class: a word in capitals | 16 | 587.41 ± 0.2% | 622.25 ± 1.0% | 1006.94 ± 0.5% | 173.03 ± 0.8% | 971.20 ± 1.7% | 1278.29 ± 0.3% | 10503.15 ± 0.8% | 587.94 ± 0.3% | 0.94 | 1.00 | 3.39 | 0.60 |
| class: a number | 6 | 736.07 ± 0.5% | 788.82 ± 0.4% | 1493.41 ± 0.8% | 46.08 ± 2.3% | 1802.64 ± 0.7% | 2302.63 ± 0.5% | 29814.40 ± 0.2% | 736.54 ± 0.5% | 0.93 | 1.00 | 15.97 | 0.41 |
| class: two capitalized words, second text | 23 | 520.72 ± 0.2% | 552.88 ± 1.1% | 796.38 ± 0.2% | 126.90 ± 0.7% | 666.85 ± 107.5% | 921.50 ± 2.3% | 7850.28 ± 1.2% | 520.56 ± 0.4% | 0.94 | 1.00 | 4.10 | 0.78 |
| other: a word between two words | 13 | 579.00 ± 0.3% | 594.94 ± 0.4% | 889.23 ± 0.1% | 167.42 ± 1.0% | 641.78 ± 2.6% | 996.18 ± 0.4% | 18632.69 ± 1.0% | 579.39 ± 1.5% | 0.97 | 1.00 | 3.46 | 0.90 |
| other: a number before a unit, second text | 15 | 449.04 ± 0.6% | 487.48 ± 1.0% | 684.56 ± 0.9% | 44.49 ± 0.2% | 829.69 ± 1.1% | 1124.75 ± 1.6% | 20468.14 ± 3.7% | 449.44 ± 0.6% | 0.92 | 1.00 | 10.09 | 0.54 |
| other: a heading's start tag | 13 | 377.19 ± 0.8% | 383.11 ± 0.2% | 492.42 ± 0.2% | 42.58 ± 0.5% | 806.87 ± 0.6% | 1099.99 ± 1.7% | 23788.56 ± 1.4% | 377.44 ± 0.6% | 0.98 | 1.00 | 8.86 | 0.47 |
| other: a whole word | 11 | 600.62 ± 1.0% | 631.81 ± 1.3% | 976.43 ± 0.2% | 152.12 ± 1.0% | 733.85 ± 0.5% | 1034.29 ± 0.4% | 34209.95 ± 0.3% | 601.31 ± 0.3% | 0.95 | 1.00 | 3.95 | 0.82 |
| other: a line's first word, second text | 17 | 596.25 ± 0.6% | 627.99 ± 0.7% | 993.13 ± 0.1% | 162.99 ± 0.6% | 909.78 ± 2.1% | refused | refused | 597.49 ± 0.6% | 0.95 | 1.00 | 3.66 | 0.66 |
| other: fourteen octets before an x | 16 | 128.11 ± 0.3% | 173.03 ± 0.2% | 197.62 ± 0.3% | 16.13 ± 0.3% | 582.05 ± 1.6% | 514.62 ± 0.9% | 16563.35 ± 2.1% | 128.21 ± 0.3% | 0.74 | 1.00 | 7.94 | 0.22 |
| other: a Greek word | 8 | 522.48 ± 0.8% | 690.49 ± 0.6% | 1196.61 ± 0.7% | 53.54 ± 0.8% | 1798.95 ± 1.7% | 2193.73 ± 0.4% | refused | 524.49 ± 0.6% | 0.76 | 1.00 | 9.76 | 0.29 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22266.73 ± 0.5% | not timed | not timed | 17728.45 ± 0.1% | 3182.98 ± 8.1% | not timed | not timed | 22294.68 ± 0.2% | | 1.00 | 1.26 | 7.00 |
| 01-literal/sherlock-casei-en | 522 | 14025.95 ± 0.2% | not timed | not timed | 3618.71 ± 0.1% | 41.97 ± 0.2% | not timed | not timed | 14024.95 ± 0.2% | | 1.00 | 3.88 | 334.19 |
| 01-literal/sherlock-ru | 724 | 22304.59 ± 0.2% | not timed | not timed | 17939.20 ± 0.1% | 1865.04 ± 4.0% | not timed | not timed | 22318.61 ± 0.4% | | 1.00 | 1.24 | 11.96 |
| 01-literal/sherlock-casei-ru | 746 | 6167.26 ± 0.5% | not timed | not timed | 3391.69 ± 0.5% | 42.59 ± 0.1% | not timed | not timed | 6126.08 ± 0.6% | | 1.01 | 1.82 | 144.81 |
| 01-literal/sherlock-zh | 30 | 22948.02 ± 0.2% | not timed | not timed | 19828.51 ± 0.2% | 2519.45 ± 22.3% | not timed | not timed | 22970.83 ± 0.1% | | 1.00 | 1.16 | 9.11 |
| 02-literal-alternate/sherlock-en | 714 | 6897.02 ± 1.1% | not timed | not timed | 3807.94 ± 0.0% | 22.76 ± 0.6% | not timed | not timed | 6709.65 ± 0.4% | | 1.03 | 1.81 | 303.07 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2539.63 ± 17.7% | not timed | not timed | 797.13 ± 0.3% | 14.30 ± 6.6% | not timed | not timed | 2522.08 ± 5.4% | | 1.01 | 3.19 | 177.64 |
| 02-literal-alternate/sherlock-ru | 899 | 5835.43 ± 1.0% | not timed | not timed | 3154.23 ± 1.2% | 29.84 ± 0.2% | not timed | not timed | 5785.86 ± 0.2% | | 1.01 | 1.85 | 195.59 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2164.95 ± 5.0% | not timed | not timed | 1275.47 ± 0.3% | 11.94 ± 0.4% | not timed | not timed | 2197.28 ± 3.9% | | 0.99 | 1.70 | 181.38 |
| 02-literal-alternate/sherlock-zh | 207 | 7626.22 ± 0.2% | not timed | not timed | 3968.30 ± 0.1% | 42.22 ± 0.2% | not timed | not timed | 7547.37 ± 0.0% | | 1.01 | 1.92 | 180.61 |
| 03-date/ascii | 111817 | 142.70 ± 0.4% | not timed | not timed | 107.33 ± 0.3% | 0.30 ± 2.0% | not timed | not timed | 142.39 ± 1.6% | | 1.00 | 1.33 | 480.64 |
| 04-ruff-noqa/real | 84 | 546.39 ± 0.1% | not timed | not timed | 510.47 ± 0.2% | 24.04 ± 0.8% | not timed | not timed | 546.68 ± 0.2% | | 1.00 | 1.07 | 22.73 |
| 04-ruff-noqa/tweaked | 44 | 1040.21 ± 0.7% | not timed | not timed | 512.84 ± 0.3% | 459.74 ± 14.2% | not timed | not timed | 1038.04 ± 0.2% | | 1.00 | 2.03 | 2.26 |
| 05-lexer-veryl/single | 124800 | 6.62 ± 0.2% | not timed | not timed | 6.50 ± 0.3% | 0.31 ± 6.1% | not timed | not timed | 6.83 ± 1.1% | | 0.97 | 1.02 | 21.30 |
| 06-cloud-flare-redos/original | 107 | 470.63 ± 0.1% | not timed | not timed | 233.25 ± 0.1% | 29.28 ± 0.1% | not timed | not timed | 470.60 ± 0.1% | | 1.00 | 2.02 | 16.08 |
| 06-cloud-flare-redos/simplified-short | 102 | 479.08 ± 1.5% | not timed | not timed | 239.76 ± 0.1% | 31.20 ± 0.4% | not timed | not timed | 475.49 ± 0.2% | | 1.01 | 2.00 | 15.36 |
| 06-cloud-flare-redos/simplified-long | 10000 | 593.43 ± 4.1% | not timed | not timed | 264.96 ± 1.0% | 32.59 ± 1.0% | not timed | not timed | 593.77 ± 4.2% | | 1.00 | 2.24 | 18.21 |
| 07-unicode-character-data/parse-line | 558784 | 298.99 ± 2.6% | not timed | not timed | 203.83 ± 0.2% | 55.99 ± 0.9% | not timed | not timed | 296.95 ± 0.9% | | 1.01 | 1.47 | 5.34 |
| 08-words/all-english | 56691 | 142.75 ± 1.1% | not timed | not timed | 87.31 ± 0.5% | 16.33 ± 2.9% | not timed | not timed | 143.08 ± 0.9% | | 1.00 | 1.64 | 8.74 |
| 08-words/long-english | 839 | 637.75 ± 0.3% | not timed | not timed | 579.85 ± 0.4% | 42.37 ± 0.5% | not timed | not timed | 640.39 ± 0.2% | | 1.00 | 1.10 | 15.05 |
| 09-aws-keys/full | 0 | 1087.36 ± 0.5% | not timed | not timed | 527.99 ± 0.2% | 76.98 ± 3.4% | not timed | not timed | 1087.42 ± 0.3% | | 1.00 | 2.06 | 14.13 |
| 09-aws-keys/quick | 0 | 1246.92 ± 0.3% | not timed | not timed | 1078.56 ± 0.2% | 525.74 ± 1.4% | not timed | not timed | 1106.39 ± 0.5% | | 1.13 | 1.16 | 2.37 |
| 10-bounded-repeat/letters-en | 1833 | 693.35 ± 3.6% | not timed | not timed | 582.35 ± 4.0% | 27.00 ± 0.3% | not timed | not timed | 695.08 ± 2.1% | | 1.00 | 1.19 | 25.68 |
| 10-bounded-repeat/letters-ru | 3475 | 563.36 ± 2.7% | not timed | not timed | 524.79 ± 8.0% | 27.72 ± 26.5% | not timed | not timed | 559.69 ± 3.8% | | 1.01 | 1.07 | 20.33 |
| 10-bounded-repeat/context | 53 | 134.88 ± 2.0% | not timed | not timed | 80.04 ± 0.4% | 26.43 ± 1.1% | not timed | not timed | 135.13 ± 2.1% | | 1.00 | 1.69 | 5.10 |
| 10-bounded-repeat/capitals | 11 | 649.67 ± 6.8% | not timed | not timed | 595.53 ± 0.8% | 46.44 ± 0.1% | not timed | not timed | 651.88 ± 7.4% | | 1.00 | 1.09 | 13.99 |
| 11-unstructured-to-json/extract | 600 | 113.92 ± 0.6% | not timed | not timed | 86.40 ± 0.4% | 59.02 ± 0.5% | not timed | not timed | 114.18 ± 0.3% | | 1.00 | 1.32 | 1.93 |
| 12-dictionary/single | 1 | 581.98 ± 1.9% | not timed | not timed | 547.40 ± 0.2% | 0.59 ± 0.2% | not timed | not timed | 582.07 ± 1.8% | | 1.00 | 1.06 | 979.04 |
| 14-quadratic/1x | 100 | 33.41 ± 0.6% | not timed | not timed | 12.37 ± 0.1% | 1.17 ± 0.5% | not timed | not timed | 32.97 ± 2.2% | | 1.01 | 2.70 | 28.47 |
| 14-quadratic/2x | 200 | 30.70 ± 0.3% | not timed | not timed | 6.16 ± 0.1% | 0.64 ± 0.5% | not timed | not timed | 30.33 ± 0.8% | | 1.01 | 4.99 | 47.93 |
| 14-quadratic/10x | 1000 | 17.80 ± 0.2% | not timed | not timed | 1.21 ± 0.0% | 0.14 ± 1.5% | not timed | not timed | 17.74 ± 1.1% | | 1.00 | 14.69 | 129.32 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.37 ± 1.2% | not timed | not timed | 0.39 ± 0.5% | 0.73 ± 3.1% | not timed | not timed | 1.37 ± 0.4% | | 1.00 | 3.50 | 1.88 |
| 04-ruff-noqa/compile-real | 1 | 118.26 ± 0.9% | not timed | not timed | 16.14 ± 0.5% | 188.25 ± 2.2% | not timed | not timed | 118.48 ± 0.3% | | 1.00 | 7.33 | 0.63 |
| 05-lexer-veryl/compile-single | 1 | 17.16 ± 0.5% | not timed | not timed | 3.10 ± 0.5% | 8.89 ± 0.9% | not timed | not timed | 17.13 ± 1.3% | | 1.00 | 5.54 | 1.93 |
| 07-unicode-character-data/compile | 1 | 135.36 ± 1.5% | not timed | not timed | 32.20 ± 0.6% | 49.30 ± 0.9% | not timed | not timed | 137.17 ± 0.4% | | 0.99 | 4.20 | 2.75 |
| 09-aws-keys/compile-full | 1 | 66.86 ± 1.7% | not timed | not timed | 9.63 ± 0.6% | 31.91 ± 3.2% | not timed | not timed | 66.12 ± 0.7% | | 1.01 | 6.94 | 2.10 |
| 09-aws-keys/compile-quick | 1 | 219.52 ± 0.4% | not timed | not timed | 57.29 ± 0.8% | 178.99 ± 2.2% | not timed | not timed | 220.73 ± 0.5% | | 0.99 | 3.83 | 1.23 |
| 10-bounded-repeat/compile-context | 1 | 82.97 ± 2.7% | not timed | not timed | 12.55 ± 0.3% | 21.25 ± 94.3% | not timed | not timed | 81.69 ± 1.7% | | 1.02 | 6.61 | 3.90 |
| 10-bounded-repeat/compile-capitals | 1 | 99.68 ± 0.5% | not timed | not timed | 9.18 ± 0.6% | 31.10 ± 6.2% | not timed | not timed | 99.75 ± 0.2% | | 1.00 | 10.86 | 3.21 |
| 11-unstructured-to-json/compile | 1 | 205.76 ± 0.8% | not timed | not timed | 50.73 ± 0.6% | 93.04 ± 1.1% | not timed | not timed | 206.37 ± 0.3% | | 1.00 | 4.06 | 2.21 |
| 12-dictionary/compile-single | 1 | 0.40 ± 3.2% | not timed | not timed | 0.08 ± 1.4% | 0.12 ± 6.0% | not timed | not timed | 0.40 ± 1.7% | | 1.00 | 5.22 | 3.40 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.84 ± 3.5% | not timed | not timed | 8.35 ± 0.2% | 0.75 ± 23.7% | not timed | not timed | 10.24 ± 0.7% | | 0.96 | 1.18 | 13.04 |
| dictionary/search/english-10 | 690 | 466.82 ± 6.5% | not timed | not timed | 245.63 ± 3.6% | 0.01 ± 0.5% | not timed | not timed | 478.96 ± 8.0% | | 0.97 | 1.90 | 43536.11 |
| dictionary/search/english-15 | 15 | 581.42 ± 1.1% | not timed | not timed | 540.60 ± 0.9% | 0.56 ± 0.3% | not timed | not timed | 581.86 ± 2.1% | | 1.00 | 1.08 | 1047.10 |
| folly/awyer-inn-busted | 1 | 32943.29 ± 0.3% | not timed | not timed | 149.12 ± 0.2% | 58.68 ± 0.2% | not timed | not timed | 32821.99 ± 0.3% | | 1.00 | 220.92 | 561.41 |
| folly/literal-never-match-rare | 0 | 24546.15 ± 1.1% | not timed | not timed | 20355.86 ± 0.1% | 38790.56 ± 0.7% | not timed | not timed | 24490.87 ± 1.2% | | 1.00 | 1.21 | 0.63 |
| folly/literal-never-match-frequent | 0 | 14800.01 ± 6.8% | not timed | not timed | 20302.19 ± 0.3% | 2025.90 ± 0.5% | not timed | not timed | 14993.35 ± 6.1% | | 0.99 | 0.73 | 7.31 |
| folly/literal-never-match-tricksy | 1 | 11218.49 ± 0.0% | not timed | not timed | 5884.54 ± 0.2% | 2902.92 ± 1.6% | not timed | not timed | 11220.94 ± 0.1% | | 1.00 | 1.91 | 3.86 |
| grep/every-line | 239963 | 1488.56 ± 1.5% | not timed | not timed | 1046.26 ± 0.1% | 422.16 ± 19.5% | not timed | not timed | 1489.11 ± 1.9% | | 1.00 | 1.42 | 3.53 |
| grep/long-words-ascii | 5073 | 584.36 ± 0.4% | not timed | not timed | 493.13 ± 0.6% | 59.70 ± 7.0% | not timed | not timed | 584.59 ± 0.1% | | 1.00 | 1.19 | 9.79 |
| imported/leipzig/twain | 811 | 22499.46 ± 1.7% | not timed | not timed | 19788.19 ± 0.9% | 12438.27 ± 10.5% | not timed | not timed | 22563.83 ± 1.3% | | 1.00 | 1.14 | 1.81 |
| imported/leipzig/twain-insensitive | 965 | 9578.17 ± 3.9% | not timed | not timed | 3990.69 ± 1.2% | 52.22 ± 0.1% | not timed | not timed | 9767.71 ± 4.5% | | 0.98 | 2.40 | 183.41 |
| imported/leipzig/shing | 1540 | 16815.28 ± 3.5% | not timed | not timed | 14400.58 ± 0.8% | 44.40 ± 0.2% | not timed | not timed | 17313.41 ± 4.3% | | 0.97 | 1.17 | 378.71 |
| imported/leipzig/huck-saw | 262 | 7796.66 ± 4.2% | not timed | not timed | 5297.53 ± 0.4% | 43.24 ± 6.7% | not timed | not timed | 8034.33 ± 5.7% | | 0.97 | 1.47 | 180.32 |
| imported/leipzig/word-ending-nn | 262 | 605.82 ± 0.5% | not timed | not timed | 583.30 ± 0.7% | 33.63 ± 0.1% | not timed | not timed | 605.44 ± 0.7% | | 1.00 | 1.04 | 18.02 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11565.25 ± 1.6% | not timed | not timed | 4684.89 ± 0.3% | 14.25 ± 0.1% | not timed | not timed | 11596.92 ± 1.7% | | 1.00 | 2.47 | 811.81 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7480.93 ± 3.3% | not timed | not timed | 5198.61 ± 1.1% | 22.60 ± 7.3% | not timed | not timed | 7622.83 ± 2.8% | | 0.98 | 1.44 | 330.96 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4008.57 ± 3.3% | not timed | not timed | 507.32 ± 0.7% | 14.23 ± 0.2% | not timed | not timed | 3976.93 ± 3.3% | | 1.01 | 7.90 | 281.61 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7024.06 ± 3.9% | not timed | not timed | 586.60 ± 1.6% | 14.74 ± 0.1% | not timed | not timed | 7063.72 ± 5.0% | | 0.99 | 11.97 | 476.50 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6899.87 ± 5.0% | not timed | not timed | 586.93 ± 1.3% | 12.30 ± 0.9% | not timed | not timed | 6896.51 ± 4.6% | | 1.00 | 11.76 | 561.15 |
| imported/leipzig/tom-river | 2 | 6332.10 ± 2.7% | not timed | not timed | 4977.82 ± 0.5% | 41.82 ± 0.5% | not timed | not timed | 6436.56 ± 3.5% | | 0.98 | 1.27 | 151.42 |
| imported/leipzig/ing | 78424 | 605.70 ± 0.8% | not timed | not timed | 546.47 ± 0.5% | 35.84 ± 4.3% | not timed | not timed | 602.60 ± 1.0% | | 1.01 | 1.11 | 16.90 |
| imported/leipzig/ing-whitespace | 55248 | 1948.45 ± 1.5% | not timed | not timed | 2233.89 ± 0.7% | 27.11 ± 4.3% | not timed | not timed | 1958.72 ± 0.6% | | 0.99 | 0.87 | 71.86 |
| imported/leipzig/awyer-inn | 209 | 6045.62 ± 1.8% | not timed | not timed | 4005.41 ± 1.4% | 29.87 ± 0.0% | not timed | not timed | 6090.74 ± 3.0% | | 0.99 | 1.51 | 202.40 |
| imported/leipzig/quotes-bounded | 8886 | 2449.16 ± 1.4% | not timed | not timed | 3052.39 ± 71.0% | 48.91 ± 3.6% | not timed | not timed | 2470.82 ± 69.4% | | 0.99 | 0.80 | 50.07 |
| imported/leipzig/non-ascii-alternate | 2 | 12012.52 ± 3.2% | not timed | not timed | 5272.67 ± 62.9% | 66.76 ± 1.3% | not timed | not timed | 12118.72 ± 91.6% | | 0.99 | 2.28 | 179.93 |
| imported/leipzig/math-symbols | 69 | 2630.34 ± 2.4% | not timed | not timed | 583.66 ± 0.4% | 46.39 ± 0.2% | not timed | not timed | 2659.10 ± 2.9% | | 0.99 | 4.51 | 56.70 |
| imported/leipzig/bounded-strings-ending-z | 0 | 597.18 ± 0.6% | not timed | not timed | 584.43 ± 0.6% | 30.85 ± 0.1% | not timed | not timed | 584.52 ± 0.8% | | 1.02 | 1.02 | 19.36 |
| imported/lh3lh3-reb/uri | 17549 | 1180.63 ± 0.4% | not timed | not timed | 1190.93 ± 0.3% | 35.39 ± 2.6% | not timed | not timed | 1178.35 ± 1.3% | | 1.00 | 0.99 | 33.36 |
| imported/lh3lh3-reb/email | 15057 | 1567.06 ± 0.4% | not timed | not timed | 1247.93 ± 0.3% | 39.38 ± 2.6% | not timed | not timed | 1566.95 ± 0.3% | | 1.00 | 1.26 | 39.79 |
| imported/lh3lh3-reb/date | 668 | 1291.37 ± 1.0% | not timed | not timed | 1108.42 ± 0.2% | 59.75 ± 4.0% | not timed | not timed | 1293.77 ± 0.4% | | 1.00 | 1.17 | 21.61 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 767.91 ± 0.2% | not timed | not timed | 436.77 ± 0.1% | 19.94 ± 1.3% | not timed | not timed | 766.87 ± 0.3% | | 1.00 | 1.76 | 38.51 |
| imported/mariomka/email | 92 | 31886.48 ± 0.9% | not timed | not timed | 33323.48 ± 0.7% | 42.34 ± 0.2% | not timed | not timed | 31749.28 ± 1.6% | | 1.00 | 0.96 | 753.14 |
| imported/mariomka/uri | 5301 | 6178.10 ± 1.3% | not timed | not timed | 6389.49 ± 0.2% | 42.46 ± 0.2% | not timed | not timed | 5966.06 ± 1.1% | | 1.04 | 0.97 | 145.50 |
| imported/mariomka/ip | 5 | 2931.75 ± 3.1% | not timed | not timed | 3061.51 ± 0.4% | 27.61 ± 0.4% | not timed | not timed | 2923.64 ± 4.9% | | 1.00 | 0.96 | 106.17 |
| imported/rsc/no-exponential | 0 | 820.88 ± 0.2% | not timed | not timed | 374.05 ± 0.3% | 29.42 ± 0.3% | not timed | not timed | 820.65 ± 0.2% | | 1.00 | 2.19 | 27.90 |
| imported/rsc/literal | 1 | 2967.87 ± 1.9% | not timed | not timed | 1757.11 ± 0.4% | 261.61 ± 10.8% | not timed | not timed | 3022.72 ± 5.8% | | 0.98 | 1.69 | 11.34 |
| imported/rsc/not-literal | 2 | 1197.27 ± 1.4% | not timed | not timed | 969.98 ± 0.1% | 58.88 ± 9.3% | not timed | not timed | 1196.40 ± 0.2% | | 1.00 | 1.23 | 20.34 |
| imported/rsc/match-class | 1 | 2306.76 ± 1.5% | not timed | not timed | 2155.83 ± 0.2% | 77.32 ± 7.6% | not timed | not timed | 2324.12 ± 0.3% | | 0.99 | 1.07 | 29.83 |
| imported/rsc/match-class-in-range | 1 | 2331.54 ± 1.3% | not timed | not timed | 2726.25 ± 0.5% | 78.40 ± 10.8% | not timed | not timed | 2320.91 ± 0.2% | | 1.00 | 0.86 | 29.74 |
| imported/rsc/match-class-unicode | 1 | 590.38 ± 0.6% | not timed | not timed | 511.41 ± 0.1% | 86.64 ± 7.3% | not timed | not timed | 590.27 ± 1.6% | | 1.00 | 1.15 | 6.81 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1855.42 ± 0.2% | not timed | not timed | 999.95 ± 0.1% | 309.66 ± 0.9% | not timed | not timed | 1844.36 ± 0.4% | | 1.01 | 1.86 | 5.99 |
| imported/rsc/anchored-literal-long-non-match | 0 | 27736.31 ± 0.2% | not timed | not timed | 15174.99 ± 0.2% | 4637.91 ± 0.7% | not timed | not timed | 27748.07 ± 0.6% | | 1.00 | 1.83 | 5.98 |
| imported/rsc/anchored-literal-short-match | 4 | 943.42 ± 10.3% | not timed | not timed | 514.58 ± 0.1% | 106.03 ± 3.8% | not timed | not timed | 937.56 ± 9.0% | | 1.01 | 1.83 | 8.90 |
| imported/rsc/anchored-literal-long-match | 4 | 12969.41 ± 8.7% | not timed | not timed | 7744.44 ± 0.1% | 1573.32 ± 2.4% | not timed | not timed | 13985.25 ± 8.8% | | 0.93 | 1.67 | 8.24 |
| imported/rsc/one-pass-short | 17 | 518.93 ± 0.8% | not timed | not timed | 235.67 ± 0.4% | 41.67 ± 19.3% | not timed | not timed | 516.85 ± 7.6% | | 1.00 | 2.20 | 12.45 |
| imported/rsc/one-pass-short-not | 17 | 309.87 ± 2.0% | not timed | not timed | 255.57 ± 0.1% | 36.63 ± 22.3% | not timed | not timed | 308.35 ± 1.7% | | 1.00 | 1.21 | 8.46 |
| imported/rsc/one-pass-long-prefix | 26 | 474.69 ± 2.1% | not timed | not timed | 293.41 ± 0.3% | 121.49 ± 13.9% | not timed | not timed | 484.36 ± 1.8% | | 0.98 | 1.62 | 3.91 |
| imported/rsc/one-pass-long-prefix-not | 26 | 485.43 ± 1.9% | not timed | not timed | 293.60 ± 0.1% | 86.34 ± 13.5% | not timed | not timed | 484.53 ± 6.6% | | 1.00 | 1.65 | 5.62 |
| imported/rsc/long-needle1 | 31 | 24563.40 ± 0.0% | not timed | not timed | 20305.11 ± 0.1% | 5.11 ± 1.0% | not timed | not timed | 24578.00 ± 0.0% | | 1.00 | 1.21 | 4804.99 |
| imported/rsc/long-needle2 | 31 | 24541.33 ± 0.1% | not timed | not timed | 297.74 ± 0.2% | 5.11 ± 0.6% | not timed | not timed | 24554.37 ± 0.1% | | 1.00 | 82.42 | 4804.49 |
| imported/rsc/easy0-32 | 26 | 1828.24 ± 1.5% | not timed | not timed | 1833.45 ± 0.1% | 182.17 ± 11.3% | not timed | not timed | 1844.21 ± 1.2% | | 0.99 | 1.00 | 10.04 |
| imported/rsc/easy0-1k | 26 | 16071.07 ± 1.5% | not timed | not timed | 13760.48 ± 0.1% | 2798.15 ± 12.6% | not timed | not timed | 16058.40 ± 1.7% | | 1.00 | 1.17 | 5.74 |
| imported/rsc/easy0-32k | 26 | 24343.53 ± 1.4% | not timed | not timed | 20106.65 ± 0.0% | 21861.48 ± 14.3% | not timed | not timed | 24341.75 ± 0.1% | | 1.00 | 1.21 | 1.11 |
| imported/rsc/easy0-1mb | 26 | 24735.22 ± 0.1% | not timed | not timed | 20408.73 ± 1.7% | 39502.62 ± 0.4% | not timed | not timed | 24733.79 ± 0.0% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 887.86 ± 6.4% | not timed | not timed | 691.51 ± 0.1% | 176.32 ± 50.9% | not timed | not timed | 902.28 ± 1.3% | | 0.98 | 1.28 | 5.04 |
| imported/rsc/easy1-1k | 19 | 18260.79 ± 2.0% | not timed | not timed | 14303.77 ± 0.2% | 3006.41 ± 17.4% | not timed | not timed | 18461.84 ± 2.3% | | 0.99 | 1.28 | 6.07 |
| imported/rsc/easy1-32k | 19 | 577210.31 ± 1.9% | not timed | not timed | 446355.76 ± 0.2% | 23307.20 ± 19.2% | not timed | not timed | 579310.24 ± 0.1% | | 1.00 | 1.29 | 24.77 |
| imported/rsc/easy1-1mb | 19 | 18434339.80 ± 0.1% | not timed | not timed | 14181068.43 ± 0.1% | 39601.04 ± 0.1% | not timed | not timed | 18568224.46 ± 0.1% | | 0.99 | 1.30 | 465.50 |
| imported/rsc/medium-32 | 27 | 819.98 ± 1.9% | not timed | not timed | 679.56 ± 0.2% | 91.40 ± 7.2% | not timed | not timed | 812.71 ± 0.6% | | 1.01 | 1.21 | 8.97 |
| imported/rsc/medium-1k | 27 | 14647.58 ± 0.3% | not timed | not timed | 12052.97 ± 0.0% | 92.12 ± 0.0% | not timed | not timed | 14570.75 ± 0.3% | | 1.01 | 1.22 | 159.01 |
| imported/rsc/medium-32k | 27 | 456375.54 ± 0.2% | not timed | not timed | 377660.19 ± 0.1% | 64.48 ± 0.2% | not timed | not timed | 453387.67 ± 0.3% | | 1.01 | 1.21 | 7077.29 |
| imported/rsc/medium-1mb | 27 | 14648816.68 ± 0.3% | not timed | not timed | 12137034.54 ± 0.2% | 64.52 ± 0.1% | not timed | not timed | 14553350.97 ± 0.5% | | 1.01 | 1.21 | 227056.45 |
| imported/rsc/hard-32 | 58 | 433.79 ± 1.7% | not timed | not timed | 405.43 ± 0.1% | 63.43 ± 10.1% | not timed | not timed | 436.54 ± 0.2% | | 0.99 | 1.07 | 6.84 |
| imported/rsc/hard-1k | 27 | 13990.23 ± 0.7% | not timed | not timed | 12167.23 ± 0.3% | 52.25 ± 0.3% | not timed | not timed | 13976.42 ± 0.4% | | 1.00 | 1.15 | 267.78 |
| imported/rsc/hard-32k | 27 | 438114.29 ± 0.8% | not timed | not timed | 377001.91 ± 0.1% | 39.18 ± 0.1% | not timed | not timed | 438848.98 ± 0.2% | | 1.00 | 1.16 | 11182.01 |
| imported/rsc/hard-1mb | 51 | 8633153.98 ± 0.2% | not timed | not timed | 8079943.02 ± 0.0% | 39.30 ± 0.1% | not timed | not timed | 8637082.92 ± 0.2% | | 1.00 | 1.07 | 219658.32 |
| imported/rsc/reallyhard0-32 | 58 | 296.45 ± 1.9% | not timed | not timed | 255.98 ± 0.1% | 62.78 ± 9.1% | not timed | not timed | 295.83 ± 0.2% | | 1.00 | 1.16 | 4.72 |
| imported/rsc/reallyhard0-1k | 27 | 614.84 ± 0.2% | not timed | not timed | 574.88 ± 0.1% | 52.52 ± 0.2% | not timed | not timed | 609.62 ± 0.3% | | 1.01 | 1.07 | 11.71 |
| imported/rsc/reallyhard0-32k | 27 | 622.04 ± 0.8% | not timed | not timed | 591.40 ± 0.5% | 39.22 ± 0.1% | not timed | not timed | 618.62 ± 0.7% | | 1.01 | 1.05 | 15.86 |
| imported/rsc/reallyhard0-1mb | 51 | 608.91 ± 0.1% | not timed | not timed | 593.28 ± 0.2% | 38.47 ± 0.1% | not timed | not timed | 595.19 ± 0.2% | | 1.02 | 1.03 | 15.83 |
| imported/rsc/reallyreallyhard0-32 | 47 | 345.72 ± 1.6% | not timed | not timed | 220.08 ± 0.1% | 80.26 ± 7.7% | not timed | not timed | 344.55 ± 3.1% | | 1.00 | 1.57 | 4.31 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8121.04 ± 0.3% | not timed | not timed | 6872.61 ± 0.3% | 44.21 ± 0.1% | not timed | not timed | 8137.76 ± 0.2% | | 1.00 | 1.18 | 183.67 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23252.50 ± 0.1% | not timed | not timed | 19227.32 ± 0.1% | 33.47 ± 0.1% | not timed | not timed | 23250.52 ± 0.0% | | 1.00 | 1.21 | 694.83 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24664.77 ± 0.0% | not timed | not timed | 20332.80 ± 0.1% | 33.51 ± 0.0% | not timed | not timed | 24664.81 ± 0.1% | | 1.00 | 1.21 | 736.03 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 336.61 ± 1.5% | not timed | not timed | 241.33 ± 2.3% | 79.74 ± 6.6% | not timed | not timed | 337.75 ± 4.9% | | 1.00 | 1.39 | 4.22 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6967.12 ± 0.1% | not timed | not timed | 7292.51 ± 0.1% | 44.40 ± 0.2% | not timed | not timed | 5927.14 ± 0.1% | | 1.18 | 0.96 | 156.92 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22856.44 ± 0.1% | not timed | not timed | 19143.99 ± 0.2% | 33.49 ± 0.0% | not timed | not timed | 22464.78 ± 0.0% | | 1.02 | 1.19 | 682.54 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24622.61 ± 0.0% | not timed | not timed | 20329.03 ± 0.0% | 33.53 ± 0.2% | not timed | not timed | 24603.52 ± 0.1% | | 1.00 | 1.21 | 734.24 |
| imported/sherlock/name-sherlock | 776 | 21977.81 ± 2.0% | not timed | not timed | 19104.34 ± 0.0% | 11531.78 ± 8.0% | not timed | not timed | 22384.28 ± 2.2% | | 0.98 | 1.15 | 1.91 |
| imported/sherlock/name-holmes | 2766 | 16246.71 ± 4.3% | not timed | not timed | 16594.51 ± 0.2% | 3961.55 ± 4.9% | not timed | not timed | 16515.65 ± 4.4% | | 0.98 | 0.98 | 4.10 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22487.25 ± 8.7% | not timed | not timed | 19170.37 ± 0.1% | 10146.16 ± 24.0% | not timed | not timed | 22499.89 ± 3.9% | | 1.00 | 1.17 | 2.22 |
| imported/sherlock/name-sherlock-casei | 816 | 15194.37 ± 0.1% | not timed | not timed | 3865.09 ± 0.1% | 41.99 ± 0.1% | not timed | not timed | 15194.11 ± 0.1% | | 1.00 | 3.93 | 361.90 |
| imported/sherlock/name-holmes-casei | 2802 | 10747.24 ± 0.0% | not timed | not timed | 3305.70 ± 0.1% | 52.89 ± 0.4% | not timed | not timed | 10753.66 ± 0.1% | | 1.00 | 3.25 | 203.20 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12938.71 ± 0.1% | not timed | not timed | 3830.98 ± 0.0% | 41.93 ± 0.1% | not timed | not timed | 12941.32 ± 0.1% | | 1.00 | 3.38 | 308.55 |
| imported/sherlock/name-whitespace | 1461 | 17937.10 ± 1.7% | not timed | not timed | 15976.86 ± 0.1% | 8255.65 ± 16.9% | not timed | not timed | 17932.66 ± 1.5% | | 1.00 | 1.12 | 2.17 |
| imported/sherlock/name-alt1 | 1142 | 11446.69 ± 0.1% | not timed | not timed | 19786.02 ± 0.3% | 5654.52 ± 29.7% | not timed | not timed | 11445.77 ± 2.1% | | 1.00 | 0.58 | 2.02 |
| imported/sherlock/name-alt2 | 3542 | 9725.59 ± 0.2% | not timed | not timed | 3706.49 ± 0.0% | 42.94 ± 5.3% | not timed | not timed | 9723.87 ± 0.1% | | 1.00 | 2.62 | 226.47 |
| imported/sherlock/name-alt3 | 4507 | 6518.97 ± 0.3% | not timed | not timed | 3607.89 ± 0.1% | 13.40 ± 3.5% | not timed | not timed | 6281.21 ± 0.2% | | 1.04 | 1.81 | 486.42 |
| imported/sherlock/name-alt3-casei | 4593 | 2084.10 ± 11.2% | not timed | not timed | 332.98 ± 0.7% | 8.60 ± 0.3% | not timed | not timed | 2064.26 ± 5.1% | | 1.01 | 6.26 | 242.38 |
| imported/sherlock/name-alt4 | 3686 | 7291.70 ± 0.2% | not timed | not timed | 3925.31 ± 0.0% | 42.46 ± 6.2% | not timed | not timed | 7246.92 ± 0.1% | | 1.01 | 1.86 | 171.73 |
| imported/sherlock/name-alt4-casei | 4254 | 4140.67 ± 4.0% | not timed | not timed | 2877.04 ± 0.6% | 25.14 ± 1.3% | not timed | not timed | 4029.93 ± 1.6% | | 1.03 | 1.44 | 164.71 |
| imported/sherlock/name-alt5 | 4028 | 6818.82 ± 0.1% | not timed | not timed | 3663.92 ± 0.2% | 29.63 ± 3.9% | not timed | not timed | 6820.59 ± 0.1% | | 1.00 | 1.86 | 230.13 |
| imported/sherlock/name-alt5-casei | 4104 | 5009.91 ± 1.5% | not timed | not timed | 2406.07 ± 0.2% | 18.29 ± 0.2% | not timed | not timed | 4852.48 ± 0.8% | | 1.03 | 2.08 | 273.99 |
| imported/sherlock/no-match-uncommon | 0 | 24730.35 ± 0.1% | not timed | not timed | 20397.98 ± 0.0% | 36115.03 ± 0.7% | not timed | not timed | 24732.48 ± 0.0% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23279.62 ± 0.1% | not timed | not timed | 20397.38 ± 0.1% | 1224.54 ± 2.1% | not timed | not timed | 23281.62 ± 0.1% | | 1.00 | 1.14 | 19.01 |
| imported/sherlock/no-match-really-common | 0 | 18786.65 ± 0.1% | not timed | not timed | 20072.65 ± 2.1% | 1225.83 ± 1.0% | not timed | not timed | 18788.69 ± 0.1% | | 1.00 | 0.94 | 15.33 |
| imported/sherlock/the-lower | 21654 | 2368.78 ± 3.5% | not timed | not timed | 2965.91 ± 1.9% | 279.12 ± 19.5% | not timed | not timed | 2391.94 ± 2.9% | | 0.99 | 0.80 | 8.49 |
| imported/sherlock/the-upper | 2223 | 13697.69 ± 1.3% | not timed | not timed | 15182.83 ± 0.8% | 3150.96 ± 14.7% | not timed | not timed | 13732.49 ± 0.7% | | 1.00 | 0.90 | 4.35 |
| imported/sherlock/the-casei | 23961 | 2042.27 ± 2.9% | not timed | not timed | 1367.36 ± 0.1% | 48.56 ± 18.9% | not timed | not timed | 2066.05 ± 4.2% | | 0.99 | 1.49 | 42.06 |
| imported/sherlock/everything-greedy | 581881 | 312.61 ± 0.9% | not timed | not timed | 192.38 ± 0.1% | 39.78 ± 31.8% | not timed | not timed | 313.37 ± 0.6% | | 1.00 | 1.62 | 7.86 |
| imported/sherlock/everything-greedy-nl | 594933 | 508.44 ± 0.1% | not timed | not timed | 240.84 ± 0.1% | 45.08 ± 0.3% | not timed | not timed | 507.06 ± 0.2% | | 1.00 | 2.11 | 11.28 |
| imported/sherlock/letters | 447175 | 66.59 ± 0.6% | not timed | not timed | 37.21 ± 0.2% | 6.46 ± 0.4% | not timed | not timed | 66.63 ± 0.4% | | 1.00 | 1.79 | 10.31 |
| imported/sherlock/letters-upper | 14180 | 473.91 ± 7.2% | not timed | not timed | 368.46 ± 0.2% | 32.51 ± 17.6% | not timed | not timed | 476.38 ± 2.6% | | 0.99 | 1.29 | 14.58 |
| imported/sherlock/letters-lower | 432995 | 67.76 ± 1.1% | not timed | not timed | 38.05 ± 0.1% | 6.83 ± 21.6% | not timed | not timed | 67.82 ± 1.5% | | 1.00 | 1.78 | 9.93 |
| imported/sherlock/words | 447639 | 110.67 ± 0.4% | not timed | not timed | 88.00 ± 0.1% | 18.06 ± 12.4% | not timed | not timed | 110.62 ± 0.7% | | 1.00 | 1.26 | 6.13 |
| imported/sherlock/before-holmes | 4073 | 12025.61 ± 0.2% | not timed | not timed | 10820.72 ± 0.2% | 31.19 ± 0.1% | not timed | not timed | 12037.86 ± 0.2% | | 1.00 | 1.11 | 385.54 |
| imported/sherlock/before-after-holmes | 2593 | 11996.17 ± 0.1% | not timed | not timed | 11871.08 ± 0.2% | 31.22 ± 0.2% | not timed | not timed | 11388.58 ± 0.1% | | 1.05 | 1.01 | 384.26 |
| imported/sherlock/holmes-cochar-watson | 150 | 5912.54 ± 0.3% | not timed | not timed | 3478.93 ± 0.1% | 42.04 ± 0.2% | not timed | not timed | 5949.71 ± 0.1% | | 0.99 | 1.70 | 140.66 |
| imported/sherlock/holmes-coword-watson | 14309 | 1145.37 ± 0.1% | not timed | not timed | 1120.47 ± 0.3% | 9.09 ± 1.0% | not timed | not timed | 1156.44 ± 0.1% | | 0.99 | 1.02 | 126.07 |
| imported/sherlock/quotes | 14437 | 1746.07 ± 3.7% | not timed | not timed | 1894.43 ± 0.7% | 45.39 ± 0.4% | not timed | not timed | 1752.22 ± 2.1% | | 1.00 | 0.92 | 38.47 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20189.13 ± 0.1% | not timed | not timed | 17246.01 ± 0.0% | 50.63 ± 0.1% | not timed | not timed | 20159.16 ± 0.1% | | 1.00 | 1.17 | 398.76 |
| imported/sherlock/word-ending-n | 35297 | 507.87 ± 2.2% | not timed | not timed | 408.28 ± 1.8% | 32.07 ± 0.7% | not timed | not timed | 507.56 ± 2.6% | | 1.00 | 1.24 | 15.84 |
| imported/sherlock/repeated-class-negation | 2130 | 15528.72 ± 0.3% | not timed | not timed | 14079.08 ± 0.7% | 14.33 ± 0.1% | not timed | not timed | 15533.89 ± 0.3% | | 1.00 | 1.10 | 1083.42 |
| imported/sherlock/ing-suffix | 20547 | 582.49 ± 1.8% | not timed | not timed | 509.48 ± 0.8% | 36.74 ± 0.3% | not timed | not timed | 583.57 ± 0.5% | | 1.00 | 1.14 | 15.85 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1911.96 ± 3.0% | not timed | not timed | 3181.93 ± 0.8% | 27.06 ± 1.0% | not timed | not timed | 1917.07 ± 2.5% | | 1.00 | 0.60 | 70.66 |
| opt/accelerate/whole-line | 239963 | 534.35 ± 0.4% | not timed | not timed | 402.69 ± 0.1% | 103.66 ± 15.5% | not timed | not timed | 534.17 ± 0.2% | | 1.00 | 1.33 | 5.15 |
| opt/accelerate/non-dna | 16745 | 429.57 ± 1.3% | not timed | not timed | 410.43 ± 0.0% | 39.74 ± 20.6% | not timed | not timed | 433.23 ± 0.9% | | 0.99 | 1.05 | 10.81 |
| opt/backtrack/words-english | 40536 | 189.13 ± 0.8% | not timed | not timed | 117.62 ± 0.3% | 26.63 ± 13.0% | not timed | not timed | 189.35 ± 3.5% | | 1.00 | 1.61 | 7.10 |
| opt/fixed-length/too-small-ascii | 0 | 1502.06 ± 0.3% | not timed | not timed | 678.42 ± 0.2% | 99.72 ± 0.3% | not timed | not timed | 1546.82 ± 0.4% | | 0.97 | 2.21 | 15.06 |
| opt/fixed-length/too-big-ascii | 0 | 12996.59 ± 0.2% | not timed | not timed | 5786.54 ± 0.1% | 167.86 ± 0.1% | not timed | not timed | 13526.26 ± 0.2% | | 0.96 | 2.25 | 77.43 |
| opt/fixed-length/go33484-1 | 0 | 2531256.21 ± 0.3% | not timed | not timed | 1121905.18 ± 0.1% | 84076.51 ± 0.5% | not timed | not timed | 2600447.64 ± 0.5% | | 0.97 | 2.26 | 30.11 |
| opt/fixed-length/go33484-2 | 0 | 2531884.43 ± 0.8% | not timed | not timed | 1110452.68 ± 0.1% | 39826.50 ± 0.6% | not timed | not timed | 2602050.53 ± 0.1% | | 0.97 | 2.28 | 63.57 |
| opt/fixed-length/go33484-3 | 0 | 256146.19 ± 0.7% | not timed | not timed | 111339.82 ± 0.2% | 973.21 ± 0.3% | not timed | not timed | 258495.29 ± 0.7% | | 0.99 | 2.30 | 263.20 |
| opt/literal-alt/one-pattern | 1 | 640.25 ± 3.2% | not timed | not timed | 560.09 ± 0.0% | 0.58 ± 0.4% | not timed | not timed | 643.58 ± 1.8% | | 0.99 | 1.14 | 1104.72 |
| opt/onepass/fn-predicate | 916 | 480.13 ± 0.4% | not timed | not timed | 379.63 ± 0.1% | 248.83 ± 14.4% | not timed | not timed | 480.48 ± 0.3% | | 1.00 | 1.26 | 1.93 |
| opt/onepass/first-three-words-english | 35128 | 257.63 ± 2.1% | not timed | not timed | 237.81 ± 0.3% | 101.17 ± 10.0% | not timed | not timed | 258.79 ± 2.3% | | 1.00 | 1.08 | 2.55 |
| opt/prefilter/literal-english | 1 | 23807.21 ± 0.1% | not timed | not timed | 20393.75 ± 0.1% | 17541.66 ± 0.2% | not timed | not timed | 23814.93 ± 0.1% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 14000.68 ± 0.1% | not timed | not timed | 4082.19 ± 0.1% | 41.82 ± 0.2% | not timed | not timed | 14002.54 ± 0.2% | | 1.00 | 3.43 | 334.81 |
| opt/prefilter/literal-russian | 1 | 24701.43 ± 0.2% | not timed | not timed | 20379.79 ± 0.1% | 3168.83 ± 2.6% | not timed | not timed | 24696.28 ± 0.1% | | 1.00 | 1.21 | 7.80 |
| opt/prefilter/literal-casei-russian | 1 | 8137.75 ± 0.1% | not timed | not timed | 3806.68 ± 0.1% | 42.32 ± 0.7% | not timed | not timed | 8138.22 ± 0.0% | | 1.00 | 2.14 | 192.27 |
| opt/prefilter/rust-functions | 948 | 6909.71 ± 1.0% | not timed | not timed | 10121.46 ± 0.3% | 2138.18 ± 0.9% | not timed | not timed | 6925.17 ± 0.7% | | 1.00 | 0.68 | 3.23 |
| opt/reverse-anchored/word-end | 1 | 39865489.50 ± 0.1% | not timed | not timed | 24287131.47 ± 0.2% | 64.82 ± 4.0% | not timed | not timed | 40105284.60 ± 0.2% | | 0.99 | 1.64 | 615002.29 |
| opt/reverse-inner/holmes | 2593 | 12013.39 ± 0.1% | not timed | not timed | 11850.53 ± 0.3% | 31.01 ± 0.5% | not timed | not timed | 11396.87 ± 0.1% | | 1.05 | 1.01 | 387.39 |
| opt/reverse-inner/email | 47 | 44915.49 ± 2.2% | not timed | not timed | 43631.08 ± 1.0% | 41.26 ± 0.4% | not timed | not timed | 45338.93 ± 1.7% | | 0.99 | 1.03 | 1088.52 |
| opt/reverse-inner/factored-prefix | 3542 | 610.80 ± 0.4% | not timed | not timed | 575.75 ± 0.4% | 16.77 ± 0.1% | not timed | not timed | 611.77 ± 0.3% | | 1.00 | 1.06 | 36.43 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31310.76 ± 0.2% | not timed | not timed | 594.55 ± 0.3% | 97.64 ± 0.2% | not timed | not timed | 31336.34 ± 0.1% | | 1.00 | 52.66 | 320.66 |
| opt/reverse-inner/no-quadratic-forward | 0 | 672.54 ± 3.9% | not timed | not timed | 280.97 ± 0.8% | 31.04 ± 0.3% | not timed | not timed | 704.26 ± 1.5% | | 0.95 | 2.39 | 21.67 |
| opt/reverse-suffix/holmes | 4073 | 12028.43 ± 0.1% | not timed | not timed | 10804.12 ± 0.7% | 31.32 ± 0.4% | not timed | not timed | 12049.52 ± 0.2% | | 1.00 | 1.11 | 384.08 |
| opt/reverse-suffix/no-quadratic | 0 | 31318.73 ± 0.2% | not timed | not timed | 592.50 ± 1.2% | 97.96 ± 0.3% | not timed | not timed | 31328.33 ± 0.3% | | 1.00 | 52.86 | 319.70 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 214.85 ± 2.2% | not timed | not timed | 202.78 ± 0.5% | 17.17 ± 18.5% | not timed | not timed | 213.79 ± 1.9% | | 1.00 | 1.06 | 12.51 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 211.54 ± 7.6% | not timed | not timed | 202.49 ± 1.0% | 18.54 ± 20.6% | not timed | not timed | 209.23 ± 0.1% | | 1.01 | 1.04 | 11.41 |
| reported/i1095-word-repetition/unicode-search | 512 | 257.43 ± 25.2% | not timed | not timed | 0.75 ± 0.9% | 142.80 ± 1.2% | not timed | not timed | 254.73 ± 23.5% | | 1.01 | 342.21 | 1.80 |
| reported/i1095-word-repetition/ascii-search | 256 | 316.64 ± 3.1% | not timed | not timed | 292.46 ± 0.1% | 133.73 ± 8.0% | not timed | not timed | 317.33 ± 0.1% | | 1.00 | 1.08 | 2.37 |
| reported/i13-subset-regex/original-ascii | 4094 | 11530.12 ± 1.1% | not timed | not timed | 4663.03 ± 52.5% | 13.76 ± 0.1% | not timed | not timed | 11638.71 ± 22.9% | | 0.99 | 2.47 | 837.69 |
| reported/i13-subset-regex/original-unicode | 4094 | 11484.46 ± 1.2% | not timed | not timed | 323.60 ± 2.6% | 14.23 ± 0.2% | not timed | not timed | 11446.67 ± 1.9% | | 1.00 | 35.49 | 806.97 |
| reported/i13-subset-regex/big-ascii | 1955 | 10930.16 ± 0.5% | not timed | not timed | 88.52 ± 3.8% | 12.25 ± 0.3% | not timed | not timed | 10970.23 ± 2.1% | | 1.00 | 123.47 | 892.21 |
| reported/i13-subset-regex/big-unicode | 1955 | 10826.19 ± 1.2% | not timed | not timed | 15.93 ± 54.9% | 12.27 ± 0.1% | not timed | not timed | 10870.75 ± 1.0% | | 1.00 | 679.71 | 882.54 |
| reported/i13-subset-regex/huge-ascii | 55 | 10217.64 ± 0.5% | not timed | not timed | 15.07 ± 0.1% | 11.30 ± 0.1% | not timed | not timed | 10237.04 ± 1.7% | | 1.00 | 678.03 | 903.83 |
| reported/i13-subset-regex/huge-unicode | 55 | 10173.49 ± 2.9% | not timed | not timed | 15.09 ± 0.4% | 11.32 ± 0.1% | not timed | not timed | 10217.71 ± 2.5% | | 1.00 | 674.23 | 898.34 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.92 ± 0.0% | not timed | not timed | 14.38 ± 0.2% | 11.33 ± 1.5% | not timed | not timed | 7.93 ± 0.0% | | 1.00 | 0.55 | 0.70 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.89 ± 0.0% | not timed | not timed | 14.82 ± 0.4% | 11.30 ± 0.1% | not timed | not timed | 7.90 ± 0.1% | | 1.00 | 0.53 | 0.70 |
| reported/i787-keywords/ascii | 5674 | 590.34 ± 1.5% | not timed | not timed | 124.31 ± 0.2% | 8.98 ± 0.4% | not timed | not timed | 588.96 ± 0.9% | | 1.00 | 4.75 | 65.76 |
| reported/i787-keywords/opt-ascii | 5674 | 589.35 ± 2.4% | not timed | not timed | 305.20 ± 0.6% | 14.68 ± 37.4% | not timed | not timed | 586.04 ± 0.7% | | 1.01 | 1.93 | 40.15 |
| slow/quadratic-regex-1x | 100 | 8.31 ± 0.4% | not timed | not timed | 6.11 ± 0.1% | 0.06 ± 0.5% | not timed | not timed | 8.36 ± 0.1% | | 0.99 | 1.36 | 140.12 |
| slow/quadratic-regex-2x | 199 | 3.77 ± 0.3% | not timed | not timed | 3.05 ± 0.1% | 0.02 ± 0.5% | not timed | not timed | 3.76 ± 0.2% | | 1.00 | 1.24 | 246.62 |
| slow/quadratic-haystack-1x | 100 | 33.23 ± 2.0% | not timed | not timed | 12.42 ± 0.1% | 1.23 ± 7.7% | not timed | not timed | 33.13 ± 2.5% | | 1.00 | 2.68 | 27.02 |
| slow/quadratic-haystack-2x | 200 | 30.72 ± 2.1% | not timed | not timed | 6.15 ± 0.1% | 0.66 ± 6.8% | not timed | not timed | 30.52 ± 0.1% | | 1.01 | 5.00 | 46.52 |
| unicode/codepoints/any-one | 1112064 | 395.87 ± 2.0% | not timed | not timed | 259.38 ± 0.2% | 23.71 ± 8.2% | not timed | not timed | 397.64 ± 1.4% | | 1.00 | 1.53 | 16.69 |
| unicode/codepoints/any-all | 4382592 | 279.12 ± 0.8% | not timed | not timed | 259.20 ± 0.7% | 163.36 ± 0.2% | not timed | not timed | 279.54 ± 0.3% | | 1.00 | 1.08 | 1.71 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.23 ± 3.4% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 616.83 ± 1.4% | not timed | not timed | 589.59 ± 0.8% | 182.27 ± 0.2% | not timed | not timed | 617.15 ± 0.5% | | 1.00 | 1.05 | 3.38 |
| unicode/overlapping-words/ascii | 6156 | 62.72 ± 0.3% | not timed | not timed | 47.72 ± 0.2% | 5.26 ± 1.0% | not timed | not timed | 63.60 ± 0.4% | | 0.99 | 1.31 | 11.93 |
| unicode/overlapping-words/english | 6156 | 23.93 ± 2.9% | not timed | not timed | 4.00 ± 0.2% | 3.14 ± 0.3% | not timed | not timed | 20.81 ± 2.3% | | 1.15 | 5.98 | 7.62 |
| unicode/overlapping-words/russian | 5710 | 10.44 ± 0.1% | not timed | not timed | 3.83 ± 0.4% | 8.20 ± 0.8% | not timed | not timed | 9.29 ± 0.2% | | 1.12 | 2.73 | 1.27 |
| unicode/word/boundary-any-english | 450561 | 141.95 ± 2.7% | not timed | not timed | 87.12 ± 0.1% | 14.47 ± 2.8% | not timed | not timed | 141.93 ± 0.9% | | 1.00 | 1.63 | 9.81 |
| unicode/word/boundary-long-english | 3466 | 625.65 ± 0.2% | not timed | not timed | 580.51 ± 0.3% | 42.64 ± 0.1% | not timed | not timed | 624.50 ± 0.5% | | 1.00 | 1.08 | 14.67 |
| unicode/word/around-holmes-english | 27 | 22443.15 ± 0.2% | not timed | not timed | 20174.00 ± 0.2% | 29.06 ± 0.1% | not timed | not timed | 22418.83 ± 0.1% | | 1.00 | 1.11 | 772.39 |
| wild/bibleref/long | 874 | 594.37 ± 0.4% | not timed | not timed | 571.17 ± 0.4% | 9.29 ± 0.2% | not timed | not timed | 592.96 ± 0.3% | | 1.00 | 1.04 | 64.00 |
| wild/bibleref/short | 30 | 34.75 ± 7.5% | not timed | not timed | 36.31 ± 0.6% | 19.35 ± 11.2% | not timed | not timed | 36.92 ± 2.6% | | 0.94 | 0.96 | 1.80 |
| wild/bibleref/line | 874 | 560.56 ± 0.4% | not timed | not timed | 261.58 ± 0.0% | 11.07 ± 0.4% | not timed | not timed | 558.19 ± 0.4% | | 1.00 | 2.14 | 50.64 |
| wild/caddy/caddy | 6 | 555.57 ± 2.1% | not timed | not timed | 290.91 ± 0.1% | 83.11 ± 7.9% | not timed | not timed | 555.10 ± 3.2% | | 1.00 | 1.91 | 6.68 |
| wild/dot-star-capture/rust-src-tools | 6 | 1545.70 ± 1.3% | not timed | not timed | 386.89 ± 0.3% | 17.74 ± 0.5% | not timed | not timed | 1540.07 ± 0.8% | | 1.00 | 4.00 | 87.11 |
| wild/ruff/noqa | 84 | 545.92 ± 0.3% | not timed | not timed | 512.37 ± 0.3% | 22.73 ± 2.2% | not timed | not timed | 545.61 ± 0.2% | | 1.00 | 1.07 | 24.01 |
| wild/ruff/unnecessary-coding-comment | 16 | 1053.92 ± 0.4% | not timed | not timed | 735.82 ± 0.2% | 171.66 ± 12.3% | not timed | not timed | 1100.59 ± 0.4% | | 0.96 | 1.43 | 6.14 |
| wild/ruff/string-quote-prefix | 2972 | 1676.46 ± 1.6% | not timed | not timed | 487.10 ± 0.1% | 435.88 ± 30.8% | not timed | not timed | 1647.47 ± 1.5% | | 1.02 | 3.44 | 3.85 |
| wild/ruff/space-around-operator | 1224378 | 287.74 ± 2.0% | not timed | not timed | 229.22 ± 0.1% | 22.56 ± 1.9% | not timed | not timed | 287.67 ± 2.0% | | 1.00 | 1.26 | 12.75 |
| wild/ruff/shebang | 282 | 1171.28 ± 0.3% | not timed | not timed | 392.38 ± 0.2% | 135.39 ± 11.2% | not timed | not timed | 1171.36 ± 0.5% | | 1.00 | 2.99 | 8.65 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15861.95 ± 0.4% | not timed | not timed | 14527.52 ± 0.1% | 8504.59 ± 1.0% | not timed | not timed | 15869.71 ± 0.1% | | 1.00 | 1.09 | 1.87 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15268.26 ± 0.2% | not timed | not timed | 14102.16 ± 0.2% | 8109.88 ± 1.3% | not timed | not timed | 15286.45 ± 0.4% | | 1.00 | 1.08 | 1.88 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15516.77 ± 0.4% | not timed | not timed | 14388.63 ± 0.2% | 8246.73 ± 1.0% | not timed | not timed | 15514.32 ± 0.2% | | 1.00 | 1.08 | 1.88 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9769.01 ± 5.3% | not timed | not timed | 14449.61 ± 2.0% | 8277.22 ± 19.0% | not timed | not timed | 9767.53 ± 9.7% | | 1.00 | 0.68 | 1.18 |
| wild/url/search | 234965 | 485.57 ± 1.4% | not timed | not timed | 77.96 ± 0.3% | 3.00 ± 0.7% | not timed | not timed | 486.44 ± 0.5% | | 1.00 | 6.23 | 161.69 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 20.1% | not timed | not timed | 0.01 ± 1.1% | 0.01 ± 25.3% | not timed | not timed | 0.03 ± 2.1% | | 0.99 | 3.20 | 3.67 |
| dictionary/compile/english-15 | 1 | 0.40 ± 11.5% | not timed | not timed | 0.08 ± 0.5% | 0.13 ± 8.5% | not timed | not timed | 0.40 ± 8.1% | | 1.00 | 5.15 | 2.99 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.29 ± 10.9% | not timed | not timed | 0.02 ± 1.1% | 40.32 ± 26.5% | not timed | not timed | 0.28 ± 5.4% | | 1.01 | 13.30 | 0.0071 |
| reported/i1095-word-repetition/ascii-compile | 1 | 61.67 ± 2.7% | not timed | not timed | 12.58 ± 0.4% | 69.02 ± 16.4% | not timed | not timed | 61.45 ± 2.0% | | 1.00 | 4.90 | 0.89 |
| reported/i787-keywords/compile | 1 | 41.78 ± 5.2% | not timed | not timed | 2.61 ± 0.7% | 21.42 ± 30.5% | not timed | not timed | 41.52 ± 3.1% | | 1.01 | 16.01 | 1.95 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 420.28 ± 3.2% | not timed | not timed | 157.29 ± 0.4% | 703.41 ± 22.1% | not timed | not timed | 426.88 ± 9.1% | | 0.98 | 2.67 | 0.60 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 52.82 ± 3.0% | not timed | not timed | 4.88 ± 0.9% | 53.55 ± 5.3% | not timed | not timed | 52.63 ± 11.9% | | 1.00 | 10.83 | 0.99 |
| unicode/compile/one-letter | 53 | 7.89 ± 9.5% | not timed | not timed | 5.53 ± 0.2% | 79.60 ± 7.5% | not timed | not timed | 8.06 ± 11.7% | | 0.98 | 1.43 | 0.0992 |
| unicode/compile/fifty-letters | 1 | 1.29 ± 15.7% | not timed | not timed | 0.11 ± 0.6% | 76.61 ± 3.3% | not timed | not timed | 1.31 ± 17.3% | | 0.98 | 11.48 | 0.0169 |
| unicode/compile/fifty-letters-ascii | 1 | 268.32 ± 4.3% | not timed | not timed | 59.93 ± 0.3% | 235.41 ± 17.7% | not timed | not timed | 273.08 ± 4.2% | | 0.98 | 4.48 | 1.14 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 405.57 ± 6.2% | not timed | not timed | 44.68 ± 0.3% | 789.67 ± 15.8% | not timed | not timed | 418.90 ± 3.7% | | 0.97 | 9.08 | 0.51 |
| unicode/compile/match-every-line-ascii | 4 | 716.50 ± 3.8% | not timed | not timed | 183.87 ± 0.2% | 766.73 ± 12.7% | not timed | not timed | 731.05 ± 2.8% | | 0.98 | 3.90 | 0.93 |
| unicode/compile/negated-class-matches-codepoint | 1 | 357.80 ± 5.9% | not timed | not timed | 47.12 ± 2.9% | 1482.19 ± 9.2% | not timed | not timed | 367.64 ± 3.4% | | 0.97 | 7.59 | 0.24 |
| wild/bibleref/compile | 3 | 7.00 ± 3.1% | not timed | not timed | 2.44 ± 0.8% | 39.71 ± 5.3% | not timed | not timed | 7.14 ± 3.1% | | 0.98 | 2.86 | 0.18 |
| wild/url/compile | 1 | 0.71 ± 0.7% | not timed | not timed | 0.16 ± 0.6% | 0.53 ± 24.2% | not timed | not timed | 0.71 ± 1.1% | | 1.00 | 4.48 | 1.34 |

