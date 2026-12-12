# bench-regex

| Field | Value |
|---|---|
| Commit | 793beb4 |
| Version | v0.10.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261207.209.1 |
| CPU model | Neoverse-V3 |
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
| literal: a word | 217 | 21866.33 ± 0.1% | 12579.56 ± 0.2% | 34.21 ± 0.1% | 19126.86 ± 0.1% | 11949.16 ± 5.2% | 20.18 ± 0.2% | 122.79 ± 0.1% | 21875.79 ± 0.1% | 1.74 | 1.00 | 1.14 | 1.83 |
| literal: a word that is not there | 0 | 24710.68 ± 0.2% | 11905.63 ± 0.4% | 34.26 ± 0.6% | 20388.35 ± 0.1% | 28787.48 ± 0.3% | 19.92 ± 0.1% | 117.97 ± 0.0% | 24702.68 ± 0.1% | 2.08 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7120.90 ± 0.9% | 2188.72 ± 0.9% | 17.86 ± 0.3% | 3835.44 ± 0.3% | 29.82 ± 3.6% | 6.04 ± 0.1% | 8.20 ± 3.5% | 7111.03 ± 0.3% | 3.25 | 1.00 | 1.86 | 238.77 |
| literal: a word in any case | 217 | 14279.88 ± 0.1% | 2326.85 ± 2.7% | 25.64 ± 0.3% | 3842.11 ± 0.1% | 55.77 ± 15.7% | refused | differs | 14284.40 ± 0.2% | 6.14 | 1.00 | 3.72 | 256.03 |
| literal: an href attribute | 33 | 19043.92 ± 0.2% | 626.46 ± 0.3% | 33.06 ± 0.6% | 17979.72 ± 1.4% | 2459.26 ± 4.2% | 15.22 ± 0.6% | 110.44 ± 0.2% | 19103.28 ± 0.0% | 30.40 | 1.00 | 1.06 | 7.74 |
| literal: a word, second text | 123 | 22785.58 ± 0.2% | 6168.99 ± 2.7% | 34.37 ± 0.1% | 18955.60 ± 0.0% | 9447.01 ± 7.3% | 23.36 ± 0.3% | 108.18 ± 1.6% | 22802.59 ± 0.2% | 3.69 | 1.00 | 1.20 | 2.41 |
| class: two capitalized words | 1331 | 1261.33 ± 0.8% | 625.75 ± 0.8% | 32.46 ± 0.2% | 566.34 ± 0.7% | 51.64 ± 0.9% | 17.02 ± 0.0% | 96.97 ± 0.7% | 1268.39 ± 0.6% | 2.02 | 0.99 | 2.23 | 24.43 |
| class: a word that ends in ing | 3399 | 595.60 ± 0.3% | 594.09 ± 0.5% | 23.21 ± 0.3% | 534.11 ± 0.3% | 37.56 ± 1.4% | 9.32 ± 0.1% | 27.76 ± 0.4% | 596.81 ± 0.5% | 1.00 | 1.00 | 1.12 | 15.86 |
| class: a word in capitals | 2332 | 1785.41 ± 0.7% | 622.16 ± 0.6% | 33.78 ± 0.2% | 557.25 ± 0.4% | 55.17 ± 11.4% | 19.58 ± 0.2% | 118.36 ± 0.3% | 1799.41 ± 1.5% | 2.87 | 0.99 | 3.20 | 32.36 |
| class: a number | 8288 | 3497.19 ± 0.2% | 845.51 ± 0.4% | 33.79 ± 0.2% | 1955.12 ± 0.1% | 56.57 ± 16.7% | 0.64 ± 0.0% | 82.77 ± 0.3% | 3501.25 ± 0.8% | 4.14 | 1.00 | 1.79 | 61.82 |
| class: two capitalized words, second text | 5359 | 544.53 ± 1.3% | 546.29 ± 0.4% | 29.99 ± 0.0% | 477.81 ± 0.7% | 45.28 ± 15.7% | 19.50 ± 0.2% | 89.11 ± 0.5% | 545.73 ± 1.9% | 1.00 | 1.00 | 1.14 | 12.03 |
| other: a word between two words | 6104 | 793.92 ± 0.1% | 628.23 ± 0.2% | 30.02 ± 0.2% | 779.23 ± 0.7% | 143.80 ± 14.7% | 12.99 ± 0.2% | 98.85 ± 0.2% | 796.95 ± 0.9% | 1.26 | 1.00 | 1.02 | 5.52 |
| other: a number before a unit, second text | 1481 | 7841.02 ± 0.7% | 1384.56 ± 0.6% | 32.82 ± 0.2% | 7515.31 ± 0.1% | 52.49 ± 12.5% | 20.77 ± 0.3% | 92.80 ± 0.3% | 7819.89 ± 0.9% | 5.66 | 1.00 | 1.04 | 149.39 |
| other: a heading's start tag | 110 | 16172.50 ± 0.1% | 751.39 ± 0.5% | 33.72 ± 0.1% | 1765.44 ± 0.3% | 1628.17 ± 7.3% | 18.65 ± 0.4% | 123.77 ± 0.0% | 16171.40 ± 0.1% | 21.52 | 1.00 | 9.16 | 9.93 |
| other: a whole word | 217 | 18844.19 ± 0.2% | 619.42 ± 0.4% | 34.41 ± 0.2% | 16195.98 ± 0.1% | 65.75 ± 0.2% | 17.35 ± 0.1% | 76.85 ± 0.4% | 18849.77 ± 0.3% | 30.42 | 1.00 | 1.16 | 286.59 |
| other: a line's first word, second text | 3716 | 3156.67 ± 2.8% | 615.25 ± 1.0% | 38.43 ± 0.2% | 2283.96 ± 0.8% | 84.92 ± 3.9% | refused | refused | 3213.02 ± 1.6% | 5.13 | 0.98 | 1.38 | 37.17 |
| other: fourteen octets before an x | 87 | 28828.42 ± 0.2% | 329.68 ± 0.4% | 10.16 ± 0.1% | 4429.17 ± 0.2% | 13.32 ± 0.2% | differs | 25.77 ± 0.1% | 28825.08 ± 0.1% | 87.44 | 1.00 | 6.51 | 2164.14 |
| other: a Greek word | 21815 | 543.15 ± 0.1% | 413.79 ± 0.1% | 47.03 ± 0.2% | 301.14 ± 0.3% | 54.09 ± 4.7% | differs | refused | 537.24 ± 0.5% | 1.31 | 1.01 | 1.80 | 10.04 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.83 ± 0.3% | 33.80 ± 0.5% | 1.31 ± 0.1% | 19.23 ± 0.1% | 3.44 ± 0.1% | differs | 5.73 ± 1.1% | 33.85 ± 0.4% | 1.00 | 1.00 | 1.76 | 9.84 |
| a UUID | 32895 | 28.30 ± 0.1% | 28.29 ± 0.1% | 1.10 ± 0.1% | 14.84 ± 0.2% | 3.51 ± 0.2% | 0.83 ± 0.2% | 4.68 ± 0.5% | 28.22 ± 0.5% | 1.00 | 1.00 | 1.91 | 8.07 |
| an IPv4 address | 33176 | 44.92 ± 0.4% | 45.02 ± 0.4% | 2.97 ± 0.1% | 28.60 ± 0.1% | 8.35 ± 0.1% | differs | 5.79 ± 0.5% | 44.96 ± 0.6% | 1.00 | 1.00 | 1.57 | 5.38 |
| a date and time | 32954 | 39.20 ± 0.5% | 39.45 ± 0.5% | 2.16 ± 0.2% | 21.15 ± 0.1% | 9.33 ± 3.0% | 1.45 ± 0.6% | 9.78 ± 1.2% | 39.46 ± 0.4% | 0.99 | 0.99 | 1.85 | 4.20 |
| a field path | 32606 | 37.75 ± 0.1% | 37.79 ± 0.2% | 1.49 ± 0.2% | 22.88 ± 0.1% | 4.34 ± 0.5% | differs | 3.76 ± 0.7% | 37.81 ± 0.6% | 1.00 | 1.00 | 1.65 | 8.71 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 14.24 ± 0.5% | 14.36 ± 1.1% | 14.44 ± 1.1% | 13.27 ± 0.1% | 6.57 ± 19.6% | 1.09 ± 0.7% | none | 14.41 ± 0.9% | 0.99 | 0.99 | 1.07 | 2.17 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 257.93 ± 0.9% | 258.10 ± 0.8% | 300.47 ± 0.5% | 111.41 ± 0.3% | 285.95 ± 2.0% | 585.80 ± 0.3% | 5192.09 ± 9.5% | 258.20 ± 0.2% | 1.00 | 1.00 | 2.32 | 0.90 |
| a UUID | 62 | 176.31 ± 0.4% | 176.29 ± 0.5% | 195.82 ± 0.2% | 56.23 ± 1.0% | 132.64 ± 1.6% | 223.29 ± 2.7% | 6311.93 ± 0.9% | 176.42 ± 0.6% | 1.00 | 1.00 | 3.14 | 1.33 |
| an IPv4 address | 29 | 517.79 ± 1.4% | 515.84 ± 0.7% | 729.59 ± 0.2% | 97.31 ± 0.2% | 178.60 ± 1.4% | 375.19 ± 0.3% | 10062.90 ± 4.5% | 517.38 ± 0.7% | 1.00 | 1.00 | 5.32 | 2.90 |
| a date and time | 56 | 335.39 ± 0.5% | 335.44 ± 0.5% | 412.48 ± 0.1% | 92.37 ± 0.8% | 188.23 ± 2.7% | 389.70 ± 0.5% | 7027.41 ± 1.1% | 335.78 ± 0.7% | 1.00 | 1.00 | 3.63 | 1.78 |
| a field path | 39 | 256.17 ± 0.6% | 255.92 ± 0.5% | 298.27 ± 0.2% | 100.95 ± 1.1% | 267.75 ± 1.5% | 596.52 ± 7.6% | 6365.79 ± 10.3% | 255.98 ± 0.4% | 1.00 | 1.00 | 2.54 | 0.96 |
| literal: a word | 7 | 702.56 ± 0.4% | 753.96 ± 0.4% | 1272.16 ± 0.3% | 612.55 ± 0.2% | 837.48 ± 0.9% | 1197.69 ± 0.3% | 33777.84 ± 0.4% | 700.34 ± 0.1% | 0.93 | 1.00 | 1.15 | 0.84 |
| literal: a word that is not there | 8 | 665.02 ± 0.6% | 716.26 ± 0.4% | 1176.16 ± 0.1% | 562.26 ± 0.1% | 792.95 ± 0.8% | 1110.12 ± 0.5% | 33438.24 ± 0.1% | 664.14 ± 0.5% | 0.93 | 1.00 | 1.18 | 0.84 |
| literal: one of four words | 26 | 277.08 ± 0.1% | 427.23 ± 0.5% | 558.34 ± 0.1% | 55.95 ± 0.7% | 317.85 ± 1.3% | 426.51 ± 0.6% | 21890.83 ± 1.3% | 277.31 ± 0.2% | 0.65 | 1.00 | 4.95 | 0.87 |
| literal: a word in any case | 11 | 528.58 ± 0.4% | 563.65 ± 0.5% | 817.73 ± 0.2% | 18.15 ± 2.0% | 874.14 ± 1.3% | refused | 29425.32 ± 1.9% | 529.27 ± 0.1% | 0.94 | 1.00 | 29.12 | 0.60 |
| literal: an href attribute | 12 | 368.41 ± 0.2% | 378.99 ± 0.1% | 482.26 ± 0.2% | 43.82 ± 0.6% | 639.28 ± 1.5% | 968.93 ± 0.6% | 26291.71 ± 0.3% | 368.63 ± 0.2% | 0.97 | 1.00 | 8.41 | 0.58 |
| literal: a word, second text | 10 | 603.29 ± 1.1% | 656.26 ± 0.7% | 1026.43 ± 0.7% | 518.61 ± 2.5% | 707.53 ± 0.7% | 992.93 ± 0.5% | 32621.21 ± 0.1% | 603.61 ± 0.5% | 0.92 | 1.00 | 1.16 | 0.85 |
| class: two capitalized words | 23 | 542.26 ± 0.1% | 578.80 ± 0.7% | 845.39 ± 0.3% | 127.25 ± 0.6% | 671.57 ± 0.8% | 943.37 ± 0.6% | 8763.78 ± 0.7% | 542.25 ± 0.3% | 0.94 | 1.00 | 4.26 | 0.81 |
| class: a word that ends in ing | 9 | 657.90 ± 0.5% | 737.60 ± 0.2% | 1283.41 ± 0.1% | 169.91 ± 1.0% | 980.35 ± 1.0% | 1432.17 ± 1.4% | 21454.18 ± 0.3% | 658.23 ± 0.5% | 0.89 | 1.00 | 3.87 | 0.67 |
| class: a word in capitals | 16 | 622.69 ± 0.1% | 668.74 ± 0.5% | 1117.72 ± 0.1% | 175.91 ± 2.0% | 974.68 ± 1.4% | 1293.83 ± 1.6% | 11429.97 ± 0.2% | 623.14 ± 0.1% | 0.93 | 1.00 | 3.54 | 0.64 |
| class: a number | 6 | 787.37 ± 0.8% | 862.49 ± 1.3% | 1724.48 ± 0.3% | 47.72 ± 0.5% | 1815.79 ± 1.7% | 2333.44 ± 0.4% | 29796.34 ± 0.2% | 787.42 ± 0.1% | 0.91 | 1.00 | 16.50 | 0.43 |
| class: two capitalized words, second text | 23 | 542.46 ± 0.2% | 577.86 ± 0.7% | 844.81 ± 0.2% | 126.99 ± 0.9% | 668.51 ± 2.4% | 931.24 ± 1.5% | 8769.23 ± 0.1% | 542.23 ± 0.2% | 0.94 | 1.00 | 4.27 | 0.81 |
| other: a word between two words | 13 | 598.22 ± 0.6% | 623.37 ± 0.4% | 943.98 ± 0.1% | 167.01 ± 1.2% | 646.42 ± 0.5% | 1001.15 ± 2.1% | 19463.24 ± 0.4% | 598.99 ± 0.3% | 0.96 | 1.00 | 3.58 | 0.93 |
| other: a number before a unit, second text | 15 | 469.45 ± 0.2% | 515.00 ± 1.0% | 733.92 ± 0.1% | 45.17 ± 0.3% | 827.13 ± 1.1% | 1115.30 ± 0.2% | 20254.98 ± 2.4% | 469.91 ± 0.3% | 0.91 | 1.00 | 10.39 | 0.57 |
| other: a heading's start tag | 13 | 390.98 ± 0.2% | 397.05 ± 0.2% | 510.87 ± 0.3% | 42.06 ± 0.3% | 800.69 ± 1.0% | 1086.30 ± 1.5% | 23630.64 ± 1.3% | 391.23 ± 0.2% | 0.98 | 1.00 | 9.30 | 0.49 |
| other: a whole word | 11 | 627.81 ± 0.5% | 664.36 ± 0.3% | 1041.16 ± 0.3% | 151.44 ± 1.1% | 737.57 ± 1.5% | 1016.84 ± 1.9% | 32576.43 ± 0.5% | 627.52 ± 0.3% | 0.94 | 1.00 | 4.15 | 0.85 |
| other: a line's first word, second text | 17 | 626.88 ± 1.1% | 663.62 ± 0.5% | 1079.50 ± 0.9% | 166.56 ± 0.7% | 913.53 ± 1.0% | refused | refused | 628.85 ± 0.6% | 0.94 | 1.00 | 3.76 | 0.69 |
| other: fourteen octets before an x | 16 | 129.82 ± 0.3% | 176.07 ± 0.3% | 200.55 ± 0.3% | 16.13 ± 0.6% | 583.57 ± 3.1% | 516.03 ± 0.9% | 17387.14 ± 2.8% | 129.93 ± 0.3% | 0.74 | 1.00 | 8.05 | 0.22 |
| other: a Greek word | 8 | 546.14 ± 1.0% | 732.30 ± 0.6% | 1319.23 ± 0.8% | 53.88 ± 0.1% | 1815.59 ± 1.4% | 2191.27 ± 1.0% | refused | 547.01 ± 0.4% | 0.75 | 1.00 | 10.14 | 0.30 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22335.47 ± 0.2% | not timed | not timed | 17731.44 ± 0.2% | 3053.99 ± 14.9% | not timed | not timed | 22344.92 ± 0.1% | | 1.00 | 1.26 | 7.31 |
| 01-literal/sherlock-casei-en | 522 | 14031.60 ± 0.2% | not timed | not timed | 3613.62 ± 0.1% | 41.95 ± 4.1% | not timed | not timed | 14028.75 ± 0.1% | | 1.00 | 3.88 | 334.49 |
| 01-literal/sherlock-ru | 724 | 22379.65 ± 0.3% | not timed | not timed | 17972.63 ± 0.0% | 1926.26 ± 9.2% | not timed | not timed | 22392.41 ± 0.3% | | 1.00 | 1.25 | 11.62 |
| 01-literal/sherlock-casei-ru | 746 | 6155.28 ± 0.3% | not timed | not timed | 3392.97 ± 0.5% | 42.61 ± 0.1% | not timed | not timed | 6185.97 ± 0.1% | | 1.00 | 1.81 | 144.46 |
| 01-literal/sherlock-zh | 30 | 22942.47 ± 0.2% | not timed | not timed | 19826.33 ± 0.1% | 2778.68 ± 31.6% | not timed | not timed | 22947.07 ± 0.1% | | 1.00 | 1.16 | 8.26 |
| 02-literal-alternate/sherlock-en | 714 | 6908.54 ± 0.5% | not timed | not timed | 3802.22 ± 0.0% | 22.75 ± 0.8% | not timed | not timed | 6910.67 ± 0.2% | | 1.00 | 1.82 | 303.67 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2526.50 ± 15.4% | not timed | not timed | 795.11 ± 0.5% | 14.26 ± 0.3% | not timed | not timed | 2527.15 ± 6.1% | | 1.00 | 3.18 | 177.13 |
| 02-literal-alternate/sherlock-ru | 899 | 5760.61 ± 1.1% | not timed | not timed | 3199.31 ± 1.5% | 29.96 ± 0.3% | not timed | not timed | 5836.88 ± 0.4% | | 0.99 | 1.80 | 192.26 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2164.02 ± 6.2% | not timed | not timed | 1264.42 ± 0.4% | 11.95 ± 0.4% | not timed | not timed | 2207.24 ± 3.3% | | 0.98 | 1.71 | 181.02 |
| 02-literal-alternate/sherlock-zh | 207 | 7625.30 ± 0.2% | not timed | not timed | 3968.01 ± 0.0% | 42.15 ± 0.1% | not timed | not timed | 7627.99 ± 0.2% | | 1.00 | 1.92 | 180.90 |
| 03-date/ascii | 111817 | 140.89 ± 1.3% | not timed | not timed | 106.43 ± 0.2% | 0.29 ± 4.7% | not timed | not timed | 140.88 ± 0.5% | | 1.00 | 1.32 | 483.90 |
| 04-ruff-noqa/real | 84 | 545.57 ± 0.1% | not timed | not timed | 515.20 ± 0.1% | 23.93 ± 1.0% | not timed | not timed | 546.32 ± 0.2% | | 1.00 | 1.06 | 22.80 |
| 04-ruff-noqa/tweaked | 44 | 1038.80 ± 0.3% | not timed | not timed | 506.96 ± 0.0% | 407.03 ± 11.0% | not timed | not timed | 1039.34 ± 0.3% | | 1.00 | 2.05 | 2.55 |
| 05-lexer-veryl/single | 124800 | 6.22 ± 5.2% | not timed | not timed | 6.49 ± 0.3% | 0.30 ± 6.1% | not timed | not timed | 6.38 ± 0.6% | | 0.98 | 0.96 | 20.54 |
| 06-cloud-flare-redos/original | 107 | 469.67 ± 2.4% | not timed | not timed | 232.72 ± 0.0% | 28.61 ± 3.2% | not timed | not timed | 469.68 ± 0.1% | | 1.00 | 2.02 | 16.42 |
| 06-cloud-flare-redos/simplified-short | 102 | 476.23 ± 0.6% | not timed | not timed | 238.93 ± 0.2% | 30.94 ± 0.7% | not timed | not timed | 474.10 ± 0.6% | | 1.00 | 1.99 | 15.39 |
| 06-cloud-flare-redos/simplified-long | 10000 | 579.37 ± 0.5% | not timed | not timed | 266.12 ± 0.2% | 33.03 ± 0.3% | not timed | not timed | 579.62 ± 0.6% | | 1.00 | 2.18 | 17.54 |
| 07-unicode-character-data/parse-line | 558784 | 298.29 ± 0.2% | not timed | not timed | 203.22 ± 0.2% | 55.70 ± 3.2% | not timed | not timed | 297.53 ± 0.5% | | 1.00 | 1.47 | 5.35 |
| 08-words/all-english | 56691 | 142.34 ± 1.0% | not timed | not timed | 87.07 ± 0.4% | 16.01 ± 3.5% | not timed | not timed | 141.74 ± 2.4% | | 1.00 | 1.63 | 8.89 |
| 08-words/long-english | 839 | 637.61 ± 0.4% | not timed | not timed | 577.68 ± 0.2% | 42.28 ± 0.6% | not timed | not timed | 637.97 ± 0.2% | | 1.00 | 1.10 | 15.08 |
| 09-aws-keys/full | 0 | 1083.80 ± 2.6% | not timed | not timed | 553.01 ± 1.2% | 76.93 ± 1.6% | not timed | not timed | 1071.73 ± 2.7% | | 1.01 | 1.96 | 14.09 |
| 09-aws-keys/quick | 0 | 1249.72 ± 18.9% | not timed | not timed | 1089.93 ± 17.8% | 527.14 ± 15.8% | not timed | not timed | 1031.10 ± 19.9% | | 1.21 | 1.15 | 2.37 |
| 10-bounded-repeat/letters-en | 1833 | 687.77 ± 2.5% | not timed | not timed | 578.61 ± 1.3% | 26.96 ± 0.9% | not timed | not timed | 691.03 ± 1.4% | | 1.00 | 1.19 | 25.51 |
| 10-bounded-repeat/letters-ru | 3475 | 564.79 ± 3.2% | not timed | not timed | 529.47 ± 8.3% | 28.87 ± 12.2% | not timed | not timed | 570.53 ± 1.2% | | 0.99 | 1.07 | 19.56 |
| 10-bounded-repeat/context | 53 | 127.12 ± 13.3% | not timed | not timed | 79.67 ± 5.2% | 26.49 ± 0.9% | not timed | not timed | 134.96 ± 11.4% | | 0.94 | 1.60 | 4.80 |
| 10-bounded-repeat/capitals | 11 | 646.51 ± 7.5% | not timed | not timed | 589.15 ± 2.3% | 46.45 ± 0.3% | not timed | not timed | 642.73 ± 7.5% | | 1.01 | 1.10 | 13.92 |
| 11-unstructured-to-json/extract | 600 | 113.70 ± 0.9% | not timed | not timed | 86.61 ± 0.2% | 59.44 ± 1.4% | not timed | not timed | 114.17 ± 0.5% | | 1.00 | 1.31 | 1.91 |
| 12-dictionary/single | 1 | 583.53 ± 1.6% | not timed | not timed | 548.19 ± 0.1% | 0.59 ± 0.3% | not timed | not timed | 581.76 ± 1.4% | | 1.00 | 1.06 | 984.07 |
| 14-quadratic/1x | 100 | 33.09 ± 0.5% | not timed | not timed | 12.41 ± 0.1% | 1.18 ± 0.7% | not timed | not timed | 32.73 ± 0.8% | | 1.01 | 2.67 | 27.95 |
| 14-quadratic/2x | 200 | 30.32 ± 1.3% | not timed | not timed | 6.16 ± 0.1% | 0.64 ± 0.2% | not timed | not timed | 29.88 ± 0.5% | | 1.01 | 4.92 | 47.08 |
| 14-quadratic/10x | 1000 | 17.72 ± 0.3% | not timed | not timed | 1.21 ± 0.1% | 0.14 ± 2.1% | not timed | not timed | 17.67 ± 1.4% | | 1.00 | 14.63 | 128.31 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.31 ± 0.6% | not timed | not timed | 0.39 ± 0.6% | 0.73 ± 4.8% | not timed | not timed | 1.32 ± 0.5% | | 1.00 | 3.32 | 1.81 |
| 04-ruff-noqa/compile-real | 1 | 116.47 ± 0.4% | not timed | not timed | 16.04 ± 0.9% | 186.37 ± 2.5% | not timed | not timed | 116.35 ± 1.2% | | 1.00 | 7.26 | 0.62 |
| 05-lexer-veryl/compile-single | 1 | 16.22 ± 0.4% | not timed | not timed | 3.11 ± 0.7% | 8.88 ± 2.0% | not timed | not timed | 16.28 ± 1.6% | | 1.00 | 5.22 | 1.83 |
| 07-unicode-character-data/compile | 1 | 134.53 ± 2.6% | not timed | not timed | 32.29 ± 0.6% | 48.74 ± 15.8% | not timed | not timed | 135.05 ± 0.5% | | 1.00 | 4.17 | 2.76 |
| 09-aws-keys/compile-full | 1 | 65.14 ± 0.5% | not timed | not timed | 9.60 ± 0.7% | 31.69 ± 1.8% | not timed | not timed | 65.42 ± 1.4% | | 1.00 | 6.79 | 2.06 |
| 09-aws-keys/compile-quick | 1 | 215.88 ± 0.2% | not timed | not timed | 56.63 ± 0.3% | 178.33 ± 1.3% | not timed | not timed | 216.98 ± 1.0% | | 0.99 | 3.81 | 1.21 |
| 10-bounded-repeat/compile-context | 1 | 82.26 ± 1.6% | not timed | not timed | 12.50 ± 0.3% | 21.44 ± 1.3% | not timed | not timed | 82.41 ± 0.3% | | 1.00 | 6.58 | 3.84 |
| 10-bounded-repeat/compile-capitals | 1 | 100.44 ± 1.0% | not timed | not timed | 9.14 ± 0.4% | 31.44 ± 3.5% | not timed | not timed | 100.77 ± 1.5% | | 1.00 | 10.98 | 3.19 |
| 11-unstructured-to-json/compile | 1 | 205.65 ± 0.4% | not timed | not timed | 51.52 ± 0.1% | 93.05 ± 3.0% | not timed | not timed | 205.61 ± 1.0% | | 1.00 | 3.99 | 2.21 |
| 12-dictionary/compile-single | 1 | 0.39 ± 2.3% | not timed | not timed | 0.08 ± 0.6% | 0.12 ± 21.6% | not timed | not timed | 0.39 ± 1.0% | | 0.99 | 5.12 | 3.38 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.43 ± 0.8% | not timed | not timed | 8.45 ± 0.4% | 0.81 ± 12.4% | not timed | not timed | 9.73 ± 0.7% | | 0.97 | 1.12 | 11.62 |
| dictionary/search/english-10 | 690 | 466.94 ± 6.5% | not timed | not timed | 247.46 ± 2.9% | 0.01 ± 0.4% | not timed | not timed | 479.59 ± 6.9% | | 0.97 | 1.89 | 42094.11 |
| dictionary/search/english-15 | 15 | 586.04 ± 4.1% | not timed | not timed | 544.96 ± 0.2% | 0.55 ± 2.3% | not timed | not timed | 584.58 ± 1.8% | | 1.00 | 1.08 | 1066.05 |
| folly/awyer-inn-busted | 1 | 32999.46 ± 0.6% | not timed | not timed | 148.79 ± 0.1% | 58.64 ± 4.3% | not timed | not timed | 33012.79 ± 0.6% | | 1.00 | 221.78 | 562.77 |
| folly/literal-never-match-rare | 0 | 24491.00 ± 0.3% | not timed | not timed | 20292.76 ± 0.4% | 38539.47 ± 0.3% | not timed | not timed | 24505.31 ± 0.6% | | 1.00 | 1.21 | 0.64 |
| folly/literal-never-match-frequent | 0 | 15932.48 ± 5.5% | not timed | not timed | 20271.43 ± 0.2% | 2026.94 ± 0.5% | not timed | not timed | 16028.69 ± 4.3% | | 0.99 | 0.79 | 7.86 |
| folly/literal-never-match-tricksy | 1 | 11215.52 ± 0.2% | not timed | not timed | 5803.32 ± 0.5% | 2518.50 ± 0.2% | not timed | not timed | 11224.83 ± 0.1% | | 1.00 | 1.93 | 4.45 |
| grep/every-line | 239963 | 1489.51 ± 2.3% | not timed | not timed | 1047.32 ± 0.0% | 419.94 ± 17.6% | not timed | not timed | 1494.13 ± 0.6% | | 1.00 | 1.42 | 3.55 |
| grep/long-words-ascii | 5073 | 585.41 ± 0.5% | not timed | not timed | 495.32 ± 0.1% | 59.69 ± 7.2% | not timed | not timed | 562.91 ± 0.1% | | 1.04 | 1.18 | 9.81 |
| imported/leipzig/twain | 811 | 22218.10 ± 2.2% | not timed | not timed | 19338.35 ± 1.5% | 12246.61 ± 9.6% | not timed | not timed | 22271.01 ± 1.2% | | 1.00 | 1.15 | 1.81 |
| imported/leipzig/twain-insensitive | 965 | 9294.72 ± 8.2% | not timed | not timed | 3897.95 ± 3.1% | 52.20 ± 0.2% | not timed | not timed | 9326.81 ± 7.1% | | 1.00 | 2.38 | 178.07 |
| imported/leipzig/shing | 1540 | 16453.78 ± 5.0% | not timed | not timed | 14246.13 ± 0.6% | 44.42 ± 0.6% | not timed | not timed | 17143.35 ± 6.2% | | 0.96 | 1.15 | 370.44 |
| imported/leipzig/huck-saw | 262 | 7574.25 ± 5.4% | not timed | not timed | 5137.63 ± 3.9% | 43.08 ± 0.1% | not timed | not timed | 7750.61 ± 4.0% | | 0.98 | 1.47 | 175.83 |
| imported/leipzig/word-ending-nn | 262 | 618.14 ± 0.6% | not timed | not timed | 590.03 ± 0.8% | 33.54 ± 0.2% | not timed | not timed | 617.98 ± 0.4% | | 1.00 | 1.05 | 18.43 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11388.04 ± 1.6% | not timed | not timed | 4631.90 ± 1.8% | 14.21 ± 0.1% | not timed | not timed | 11545.59 ± 1.7% | | 0.99 | 2.46 | 801.29 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7214.14 ± 5.9% | not timed | not timed | 5053.52 ± 1.7% | 22.63 ± 6.3% | not timed | not timed | 7507.15 ± 10.4% | | 0.96 | 1.43 | 318.73 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 3991.11 ± 3.2% | not timed | not timed | 504.43 ± 0.8% | 14.20 ± 0.1% | not timed | not timed | 3955.70 ± 3.6% | | 1.01 | 7.91 | 281.14 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 6905.29 ± 5.9% | not timed | not timed | 588.38 ± 0.7% | 14.62 ± 0.1% | not timed | not timed | 6941.11 ± 45.1% | | 0.99 | 11.74 | 472.28 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6736.93 ± 3.8% | not timed | not timed | 591.62 ± 1.7% | 12.25 ± 0.4% | not timed | not timed | 6746.81 ± 5.3% | | 1.00 | 11.39 | 549.81 |
| imported/leipzig/tom-river | 2 | 6160.82 ± 5.5% | not timed | not timed | 4894.20 ± 1.0% | 41.28 ± 0.1% | not timed | not timed | 6226.40 ± 3.8% | | 0.99 | 1.26 | 149.23 |
| imported/leipzig/ing | 78424 | 605.71 ± 0.5% | not timed | not timed | 547.61 ± 1.2% | 35.31 ± 4.3% | not timed | not timed | 606.28 ± 1.3% | | 1.00 | 1.11 | 17.16 |
| imported/leipzig/ing-whitespace | 55248 | 1960.84 ± 1.5% | not timed | not timed | 2251.23 ± 1.2% | 27.08 ± 3.6% | not timed | not timed | 1965.14 ± 1.0% | | 1.00 | 0.87 | 72.40 |
| imported/leipzig/awyer-inn | 209 | 6027.00 ± 2.3% | not timed | not timed | 3972.20 ± 1.1% | 29.83 ± 0.4% | not timed | not timed | 6090.69 ± 2.0% | | 0.99 | 1.52 | 202.05 |
| imported/leipzig/quotes-bounded | 8886 | 2524.42 ± 1.7% | not timed | not timed | 3041.32 ± 1.2% | 48.90 ± 0.7% | not timed | not timed | 2538.36 ± 1.6% | | 0.99 | 0.83 | 51.62 |
| imported/leipzig/non-ascii-alternate | 2 | 11874.70 ± 3.7% | not timed | not timed | 5213.84 ± 37.5% | 65.34 ± 10.7% | not timed | not timed | 11977.31 ± 2.6% | | 0.99 | 2.28 | 181.74 |
| imported/leipzig/math-symbols | 69 | 2647.36 ± 2.4% | not timed | not timed | 592.42 ± 0.9% | 46.51 ± 0.2% | not timed | not timed | 2661.36 ± 2.4% | | 0.99 | 4.47 | 56.92 |
| imported/leipzig/bounded-strings-ending-z | 0 | 616.41 ± 0.7% | not timed | not timed | 594.27 ± 0.3% | 30.80 ± 0.0% | not timed | not timed | 615.92 ± 0.9% | | 1.00 | 1.04 | 20.02 |
| imported/lh3lh3-reb/uri | 17549 | 1201.88 ± 0.5% | not timed | not timed | 1200.60 ± 25.1% | 35.95 ± 2.9% | not timed | not timed | 1203.27 ± 36.5% | | 1.00 | 1.00 | 33.43 |
| imported/lh3lh3-reb/email | 15057 | 1599.18 ± 0.7% | not timed | not timed | 1259.86 ± 0.3% | 39.63 ± 2.5% | not timed | not timed | 1601.83 ± 19.3% | | 1.00 | 1.27 | 40.35 |
| imported/lh3lh3-reb/date | 668 | 1314.07 ± 0.6% | not timed | not timed | 1117.43 ± 0.2% | 59.66 ± 3.8% | not timed | not timed | 1314.74 ± 0.9% | | 1.00 | 1.18 | 22.03 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 763.13 ± 0.2% | not timed | not timed | 441.05 ± 16.5% | 19.92 ± 1.7% | not timed | not timed | 761.39 ± 29.2% | | 1.00 | 1.73 | 38.31 |
| imported/mariomka/email | 92 | 31902.85 ± 2.3% | not timed | not timed | 33266.71 ± 1.0% | 42.47 ± 0.2% | not timed | not timed | 32362.06 ± 1.7% | | 0.99 | 0.96 | 751.19 |
| imported/mariomka/uri | 5301 | 6190.71 ± 1.3% | not timed | not timed | 6426.16 ± 0.7% | 42.61 ± 0.2% | not timed | not timed | 6181.22 ± 1.6% | | 1.00 | 0.96 | 145.30 |
| imported/mariomka/ip | 5 | 2904.60 ± 3.6% | not timed | not timed | 2989.53 ± 0.3% | 27.69 ± 0.3% | not timed | not timed | 2898.14 ± 5.2% | | 1.00 | 0.97 | 104.90 |
| imported/rsc/no-exponential | 0 | 825.63 ± 0.1% | not timed | not timed | 358.47 ± 0.0% | 29.57 ± 0.5% | not timed | not timed | 827.41 ± 0.1% | | 1.00 | 2.30 | 27.92 |
| imported/rsc/literal | 1 | 3008.94 ± 1.9% | not timed | not timed | 1711.46 ± 0.2% | 263.94 ± 16.6% | not timed | not timed | 3053.78 ± 7.7% | | 0.99 | 1.76 | 11.40 |
| imported/rsc/not-literal | 2 | 1166.50 ± 1.3% | not timed | not timed | 961.16 ± 0.2% | 59.92 ± 11.0% | not timed | not timed | 1172.17 ± 1.8% | | 1.00 | 1.21 | 19.47 |
| imported/rsc/match-class | 1 | 2280.74 ± 6.0% | not timed | not timed | 2118.39 ± 0.0% | 76.75 ± 0.9% | not timed | not timed | 2262.28 ± 0.4% | | 1.01 | 1.08 | 29.72 |
| imported/rsc/match-class-in-range | 1 | 2279.50 ± 5.9% | not timed | not timed | 2689.46 ± 0.2% | 78.71 ± 3.6% | not timed | not timed | 2286.77 ± 5.3% | | 1.00 | 0.85 | 28.96 |
| imported/rsc/match-class-unicode | 1 | 592.68 ± 0.2% | not timed | not timed | 512.69 ± 0.1% | 87.33 ± 0.2% | not timed | not timed | 593.86 ± 0.1% | | 1.00 | 1.16 | 6.79 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1881.77 ± 0.1% | not timed | not timed | 1002.65 ± 0.1% | 309.08 ± 0.8% | not timed | not timed | 1865.95 ± 0.1% | | 1.01 | 1.88 | 6.09 |
| imported/rsc/anchored-literal-long-non-match | 0 | 28212.11 ± 0.1% | not timed | not timed | 15030.17 ± 0.1% | 4634.41 ± 0.5% | not timed | not timed | 28096.75 ± 0.2% | | 1.00 | 1.88 | 6.09 |
| imported/rsc/anchored-literal-short-match | 4 | 943.54 ± 8.0% | not timed | not timed | 505.97 ± 0.1% | 105.44 ± 2.2% | not timed | not timed | 949.22 ± 9.6% | | 0.99 | 1.86 | 8.95 |
| imported/rsc/anchored-literal-long-match | 4 | 14011.94 ± 7.7% | not timed | not timed | 7567.61 ± 0.1% | 1574.17 ± 2.4% | not timed | not timed | 14265.05 ± 8.9% | | 0.98 | 1.85 | 8.90 |
| imported/rsc/one-pass-short | 17 | 522.23 ± 6.8% | not timed | not timed | 229.11 ± 0.1% | 41.56 ± 17.7% | not timed | not timed | 520.19 ± 1.6% | | 1.00 | 2.28 | 12.57 |
| imported/rsc/one-pass-short-not | 17 | 304.47 ± 2.8% | not timed | not timed | 253.25 ± 0.3% | 36.87 ± 46.5% | not timed | not timed | 311.58 ± 2.5% | | 0.98 | 1.20 | 8.26 |
| imported/rsc/one-pass-long-prefix | 26 | 476.47 ± 1.7% | not timed | not timed | 290.19 ± 0.1% | 127.23 ± 11.9% | not timed | not timed | 485.98 ± 1.4% | | 0.98 | 1.64 | 3.75 |
| imported/rsc/one-pass-long-prefix-not | 26 | 483.72 ± 6.4% | not timed | not timed | 287.95 ± 0.0% | 88.35 ± 9.8% | not timed | not timed | 484.68 ± 1.7% | | 1.00 | 1.68 | 5.47 |
| imported/rsc/long-needle1 | 31 | 24562.68 ± 0.1% | not timed | not timed | 20292.06 ± 0.0% | 5.10 ± 0.6% | not timed | not timed | 24572.31 ± 0.1% | | 1.00 | 1.21 | 4815.69 |
| imported/rsc/long-needle2 | 31 | 24579.81 ± 0.0% | not timed | not timed | 297.41 ± 0.3% | 5.13 ± 0.3% | not timed | not timed | 24583.12 ± 0.0% | | 1.00 | 82.65 | 4795.40 |
| imported/rsc/easy0-32 | 26 | 1799.38 ± 1.2% | not timed | not timed | 1779.27 ± 0.1% | 184.83 ± 12.3% | not timed | not timed | 1800.24 ± 2.0% | | 1.00 | 1.01 | 9.74 |
| imported/rsc/easy0-1k | 26 | 15912.29 ± 1.7% | not timed | not timed | 13491.78 ± 0.1% | 2723.91 ± 17.7% | not timed | not timed | 15893.97 ± 1.5% | | 1.00 | 1.18 | 5.84 |
| imported/rsc/easy0-32k | 26 | 24301.65 ± 0.0% | not timed | not timed | 20094.88 ± 0.0% | 22046.91 ± 9.3% | not timed | not timed | 24325.25 ± 1.2% | | 1.00 | 1.21 | 1.10 |
| imported/rsc/easy0-1mb | 26 | 24709.17 ± 0.1% | not timed | not timed | 20399.82 ± 0.1% | 39396.64 ± 0.1% | not timed | not timed | 24704.28 ± 0.2% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 877.17 ± 1.9% | not timed | not timed | 686.21 ± 0.3% | 173.03 ± 12.9% | not timed | not timed | 896.70 ± 1.1% | | 0.98 | 1.28 | 5.07 |
| imported/rsc/easy1-1k | 19 | 18247.93 ± 2.9% | not timed | not timed | 14153.19 ± 0.2% | 3040.85 ± 8.8% | not timed | not timed | 18338.79 ± 2.7% | | 1.00 | 1.29 | 6.00 |
| imported/rsc/easy1-32k | 19 | 574203.10 ± 0.3% | not timed | not timed | 441628.63 ± 0.2% | 23344.48 ± 28.1% | not timed | not timed | 577019.98 ± 1.7% | | 1.00 | 1.30 | 24.60 |
| imported/rsc/easy1-1mb | 19 | 18392675.97 ± 0.3% | not timed | not timed | 14093722.72 ± 0.2% | 39621.50 ± 0.1% | not timed | not timed | 18498385.65 ± 0.1% | | 0.99 | 1.31 | 464.21 |
| imported/rsc/medium-32 | 27 | 816.49 ± 1.2% | not timed | not timed | 666.10 ± 0.0% | 91.20 ± 8.4% | not timed | not timed | 814.68 ± 0.7% | | 1.00 | 1.23 | 8.95 |
| imported/rsc/medium-1k | 27 | 14520.42 ± 0.5% | not timed | not timed | 11919.24 ± 0.1% | 91.94 ± 0.1% | not timed | not timed | 14526.34 ± 0.5% | | 1.00 | 1.22 | 157.93 |
| imported/rsc/medium-32k | 27 | 454304.62 ± 0.5% | not timed | not timed | 373417.31 ± 0.2% | 64.14 ± 0.6% | not timed | not timed | 453110.45 ± 0.5% | | 1.00 | 1.22 | 7083.05 |
| imported/rsc/medium-1mb | 27 | 14526951.36 ± 0.3% | not timed | not timed | 12010776.60 ± 0.1% | 64.29 ± 0.3% | not timed | not timed | 14529349.90 ± 0.5% | | 1.00 | 1.21 | 225957.54 |
| imported/rsc/hard-32 | 58 | 436.81 ± 0.1% | not timed | not timed | 408.37 ± 0.1% | 63.48 ± 8.7% | not timed | not timed | 436.63 ± 1.7% | | 1.00 | 1.07 | 6.88 |
| imported/rsc/hard-1k | 27 | 14261.85 ± 1.6% | not timed | not timed | 12124.56 ± 0.3% | 52.22 ± 0.2% | not timed | not timed | 14262.05 ± 0.2% | | 1.00 | 1.18 | 273.10 |
| imported/rsc/hard-32k | 27 | 446343.03 ± 0.4% | not timed | not timed | 380381.56 ± 0.4% | 38.93 ± 0.1% | not timed | not timed | 448571.27 ± 0.3% | | 1.00 | 1.17 | 11466.29 |
| imported/rsc/hard-1mb | 51 | 8815967.07 ± 0.1% | not timed | not timed | 8024460.76 ± 0.2% | 39.16 ± 0.1% | not timed | not timed | 8784213.74 ± 0.2% | | 1.00 | 1.10 | 225122.10 |
| imported/rsc/reallyhard0-32 | 58 | 297.39 ± 0.2% | not timed | not timed | 255.04 ± 0.1% | 63.68 ± 10.8% | not timed | not timed | 296.80 ± 1.6% | | 1.00 | 1.17 | 4.67 |
| imported/rsc/reallyhard0-1k | 27 | 615.57 ± 0.5% | not timed | not timed | 573.04 ± 0.2% | 52.44 ± 0.2% | not timed | not timed | 608.71 ± 0.3% | | 1.01 | 1.07 | 11.74 |
| imported/rsc/reallyhard0-32k | 27 | 624.35 ± 0.2% | not timed | not timed | 594.06 ± 0.1% | 39.08 ± 0.2% | not timed | not timed | 620.59 ± 0.2% | | 1.01 | 1.05 | 15.98 |
| imported/rsc/reallyhard0-1mb | 51 | 624.27 ± 0.1% | not timed | not timed | 598.94 ± 0.2% | 39.14 ± 0.2% | not timed | not timed | 617.32 ± 0.2% | | 1.01 | 1.04 | 15.95 |
| imported/rsc/reallyreallyhard0-32 | 47 | 332.77 ± 2.4% | not timed | not timed | 217.51 ± 0.1% | 80.56 ± 8.1% | not timed | not timed | 337.09 ± 2.3% | | 0.99 | 1.53 | 4.13 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8041.16 ± 0.2% | not timed | not timed | 6717.32 ± 1.3% | 44.32 ± 0.1% | not timed | not timed | 8058.51 ± 0.2% | | 1.00 | 1.20 | 181.44 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23231.04 ± 0.1% | not timed | not timed | 19217.29 ± 0.0% | 33.43 ± 0.2% | not timed | not timed | 23235.08 ± 0.0% | | 1.00 | 1.21 | 694.83 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24657.44 ± 0.0% | not timed | not timed | 20333.28 ± 0.1% | 33.49 ± 0.1% | not timed | not timed | 24659.89 ± 0.0% | | 1.00 | 1.21 | 736.16 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 329.91 ± 2.4% | not timed | not timed | 240.15 ± 0.1% | 80.05 ± 28.3% | not timed | not timed | 331.07 ± 1.4% | | 1.00 | 1.37 | 4.12 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6948.86 ± 0.1% | not timed | not timed | 7098.48 ± 0.2% | 44.45 ± 0.1% | not timed | not timed | 6930.62 ± 0.2% | | 1.00 | 0.98 | 156.35 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22773.86 ± 0.1% | not timed | not timed | 19232.40 ± 0.0% | 33.48 ± 0.2% | not timed | not timed | 22878.23 ± 0.0% | | 1.00 | 1.18 | 680.21 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24617.92 ± 0.0% | not timed | not timed | 20331.38 ± 0.1% | 33.51 ± 0.1% | not timed | not timed | 24621.38 ± 0.0% | | 1.00 | 1.21 | 734.61 |
| imported/sherlock/name-sherlock | 776 | 22287.76 ± 2.3% | not timed | not timed | 19072.51 ± 0.0% | 11201.72 ± 30.4% | not timed | not timed | 22296.41 ± 2.3% | | 1.00 | 1.17 | 1.99 |
| imported/sherlock/name-holmes | 2766 | 16216.76 ± 1.3% | not timed | not timed | 16494.78 ± 0.3% | 4111.40 ± 6.9% | not timed | not timed | 16223.70 ± 6.0% | | 1.00 | 0.98 | 3.94 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22413.52 ± 6.8% | not timed | not timed | 19163.35 ± 0.1% | 10209.01 ± 30.1% | not timed | not timed | 22420.64 ± 1.9% | | 1.00 | 1.17 | 2.20 |
| imported/sherlock/name-sherlock-casei | 816 | 15137.72 ± 0.1% | not timed | not timed | 3868.12 ± 0.1% | 41.50 ± 0.1% | not timed | not timed | 15141.52 ± 0.1% | | 1.00 | 3.91 | 364.74 |
| imported/sherlock/name-holmes-casei | 2802 | 10635.77 ± 0.1% | not timed | not timed | 3305.47 ± 0.2% | 52.52 ± 0.2% | not timed | not timed | 10641.02 ± 0.1% | | 1.00 | 3.22 | 202.51 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12905.84 ± 0.0% | not timed | not timed | 3826.73 ± 0.0% | 42.05 ± 0.1% | not timed | not timed | 12908.37 ± 0.1% | | 1.00 | 3.37 | 306.91 |
| imported/sherlock/name-whitespace | 1461 | 18019.08 ± 1.5% | not timed | not timed | 15980.30 ± 0.1% | 7875.63 ± 22.2% | not timed | not timed | 18053.16 ± 1.6% | | 1.00 | 1.13 | 2.29 |
| imported/sherlock/name-alt1 | 1142 | 11390.42 ± 0.6% | not timed | not timed | 19742.86 ± 0.3% | 5685.72 ± 36.2% | not timed | not timed | 11395.21 ± 1.9% | | 1.00 | 0.58 | 2.00 |
| imported/sherlock/name-alt2 | 3542 | 9668.37 ± 0.5% | not timed | not timed | 3697.46 ± 0.1% | 42.56 ± 0.1% | not timed | not timed | 9670.06 ± 0.1% | | 1.00 | 2.61 | 227.16 |
| imported/sherlock/name-alt3 | 4507 | 6479.54 ± 0.5% | not timed | not timed | 3596.82 ± 0.1% | 13.45 ± 0.1% | not timed | not timed | 6481.50 ± 0.1% | | 1.00 | 1.80 | 481.84 |
| imported/sherlock/name-alt3-casei | 4593 | 2086.53 ± 10.6% | not timed | not timed | 333.32 ± 0.7% | 8.61 ± 0.2% | not timed | not timed | 2086.28 ± 4.8% | | 1.00 | 6.26 | 242.25 |
| imported/sherlock/name-alt4 | 3686 | 7297.62 ± 0.4% | not timed | not timed | 3927.40 ± 0.4% | 42.86 ± 4.4% | not timed | not timed | 7296.91 ± 0.3% | | 1.00 | 1.86 | 170.25 |
| imported/sherlock/name-alt4-casei | 4254 | 4075.81 ± 3.0% | not timed | not timed | 2875.43 ± 0.3% | 25.25 ± 0.4% | not timed | not timed | 4072.32 ± 2.1% | | 1.00 | 1.42 | 161.44 |
| imported/sherlock/name-alt5 | 4028 | 6792.98 ± 0.1% | not timed | not timed | 3655.56 ± 0.1% | 29.83 ± 2.2% | not timed | not timed | 6792.18 ± 0.0% | | 1.00 | 1.86 | 227.73 |
| imported/sherlock/name-alt5-casei | 4104 | 5023.13 ± 1.9% | not timed | not timed | 2412.59 ± 0.3% | 18.36 ± 0.1% | not timed | not timed | 5028.13 ± 0.7% | | 1.00 | 2.08 | 273.65 |
| imported/sherlock/no-match-uncommon | 0 | 24737.77 ± 0.0% | not timed | not timed | 20397.05 ± 0.2% | 36128.60 ± 0.1% | not timed | not timed | 24736.95 ± 0.1% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23295.30 ± 0.0% | not timed | not timed | 20394.92 ± 0.0% | 1217.73 ± 1.6% | not timed | not timed | 23286.34 ± 0.2% | | 1.00 | 1.14 | 19.13 |
| imported/sherlock/no-match-really-common | 0 | 18802.91 ± 0.1% | not timed | not timed | 20055.26 ± 5.4% | 1223.63 ± 0.5% | not timed | not timed | 18804.78 ± 0.0% | | 1.00 | 0.94 | 15.37 |
| imported/sherlock/the-lower | 21654 | 2325.36 ± 4.8% | not timed | not timed | 2895.88 ± 4.9% | 279.47 ± 24.6% | not timed | not timed | 2342.89 ± 1.7% | | 0.99 | 0.80 | 8.32 |
| imported/sherlock/the-upper | 2223 | 13376.66 ± 1.1% | not timed | not timed | 15122.69 ± 0.7% | 3150.04 ± 16.5% | not timed | not timed | 13449.72 ± 0.3% | | 0.99 | 0.88 | 4.25 |
| imported/sherlock/the-casei | 23961 | 2012.96 ± 4.5% | not timed | not timed | 1365.38 ± 0.4% | 48.44 ± 40.4% | not timed | not timed | 2044.72 ± 3.0% | | 0.98 | 1.47 | 41.55 |
| imported/sherlock/everything-greedy | 581881 | 312.30 ± 7.8% | not timed | not timed | 189.42 ± 0.1% | 35.55 ± 24.0% | not timed | not timed | 312.59 ± 0.7% | | 1.00 | 1.65 | 8.78 |
| imported/sherlock/everything-greedy-nl | 594933 | 509.27 ± 0.1% | not timed | not timed | 244.34 ± 0.1% | 45.02 ± 0.3% | not timed | not timed | 507.57 ± 0.2% | | 1.00 | 2.08 | 11.31 |
| imported/sherlock/letters | 447175 | 65.14 ± 0.9% | not timed | not timed | 36.86 ± 0.2% | 8.37 ± 3.5% | not timed | not timed | 65.55 ± 0.5% | | 0.99 | 1.77 | 7.79 |
| imported/sherlock/letters-upper | 14180 | 472.58 ± 1.2% | not timed | not timed | 365.47 ± 0.6% | 36.51 ± 27.9% | not timed | not timed | 475.20 ± 2.3% | | 0.99 | 1.29 | 12.94 |
| imported/sherlock/letters-lower | 432995 | 66.31 ± 0.8% | not timed | not timed | 37.69 ± 0.4% | 7.29 ± 42.9% | not timed | not timed | 66.53 ± 0.5% | | 1.00 | 1.76 | 9.10 |
| imported/sherlock/words | 447639 | 109.60 ± 0.5% | not timed | not timed | 87.95 ± 0.2% | 19.01 ± 15.3% | not timed | not timed | 109.78 ± 0.4% | | 1.00 | 1.25 | 5.76 |
| imported/sherlock/before-holmes | 4073 | 11930.59 ± 0.2% | not timed | not timed | 10817.13 ± 0.3% | 31.24 ± 0.1% | not timed | not timed | 11943.58 ± 0.4% | | 1.00 | 1.10 | 381.91 |
| imported/sherlock/before-after-holmes | 2593 | 12045.26 ± 0.2% | not timed | not timed | 11877.71 ± 0.2% | 31.35 ± 0.1% | not timed | not timed | 12038.31 ± 0.1% | | 1.00 | 1.01 | 384.26 |
| imported/sherlock/holmes-cochar-watson | 150 | 5930.38 ± 0.5% | not timed | not timed | 3494.88 ± 0.1% | 42.06 ± 0.1% | not timed | not timed | 5953.72 ± 0.1% | | 1.00 | 1.70 | 140.99 |
| imported/sherlock/holmes-coword-watson | 14309 | 1144.66 ± 0.1% | not timed | not timed | 1113.37 ± 0.9% | 8.97 ± 0.9% | not timed | not timed | 1155.49 ± 0.1% | | 0.99 | 1.03 | 127.67 |
| imported/sherlock/quotes | 14437 | 1777.93 ± 4.4% | not timed | not timed | 1873.29 ± 0.8% | 45.28 ± 0.2% | not timed | not timed | 1783.67 ± 2.1% | | 1.00 | 0.95 | 39.27 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20226.89 ± 0.5% | not timed | not timed | 17315.87 ± 0.0% | 50.65 ± 0.1% | not timed | not timed | 20238.22 ± 0.2% | | 1.00 | 1.17 | 399.36 |
| imported/sherlock/word-ending-n | 35297 | 505.66 ± 1.6% | not timed | not timed | 396.81 ± 0.6% | 31.90 ± 31.6% | not timed | not timed | 511.27 ± 2.9% | | 0.99 | 1.27 | 15.85 |
| imported/sherlock/repeated-class-negation | 2130 | 15784.67 ± 0.2% | not timed | not timed | 14084.67 ± 0.1% | 14.19 ± 0.2% | not timed | not timed | 15799.33 ± 0.2% | | 1.00 | 1.12 | 1112.48 |
| imported/sherlock/ing-suffix | 20547 | 580.86 ± 0.9% | not timed | not timed | 506.82 ± 0.8% | 36.70 ± 15.8% | not timed | not timed | 581.35 ± 1.7% | | 1.00 | 1.15 | 15.83 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1886.20 ± 3.5% | not timed | not timed | 3172.82 ± 1.0% | 27.01 ± 0.1% | not timed | not timed | 1911.69 ± 2.7% | | 0.99 | 0.59 | 69.83 |
| opt/accelerate/whole-line | 239963 | 535.60 ± 0.5% | not timed | not timed | 406.81 ± 0.1% | 103.87 ± 16.8% | not timed | not timed | 535.29 ± 0.4% | | 1.00 | 1.32 | 5.16 |
| opt/accelerate/non-dna | 16745 | 421.82 ± 5.4% | not timed | not timed | 408.53 ± 0.1% | 40.09 ± 19.2% | not timed | not timed | 428.16 ± 1.0% | | 0.99 | 1.03 | 10.52 |
| opt/backtrack/words-english | 40536 | 188.12 ± 1.4% | not timed | not timed | 116.44 ± 0.3% | 26.68 ± 8.6% | not timed | not timed | 187.42 ± 2.9% | | 1.00 | 1.62 | 7.05 |
| opt/fixed-length/too-small-ascii | 0 | 1508.72 ± 2.3% | not timed | not timed | 700.53 ± 0.2% | 100.57 ± 0.5% | not timed | not timed | 1522.34 ± 1.4% | | 0.99 | 2.15 | 15.00 |
| opt/fixed-length/too-big-ascii | 0 | 13019.48 ± 1.5% | not timed | not timed | 5877.79 ± 0.1% | 167.49 ± 0.3% | not timed | not timed | 13003.99 ± 2.3% | | 1.00 | 2.22 | 77.73 |
| opt/fixed-length/go33484-1 | 0 | 2522420.63 ± 1.3% | not timed | not timed | 1145967.11 ± 0.2% | 84082.55 ± 0.4% | not timed | not timed | 2548629.05 ± 3.2% | | 0.99 | 2.20 | 30.00 |
| opt/fixed-length/go33484-2 | 0 | 2484349.80 ± 2.4% | not timed | not timed | 1145729.26 ± 0.3% | 39690.83 ± 1.5% | not timed | not timed | 2549793.03 ± 4.0% | | 0.97 | 2.17 | 62.59 |
| opt/fixed-length/go33484-3 | 0 | 243198.35 ± 1.0% | not timed | not timed | 113960.68 ± 0.2% | 977.32 ± 0.6% | not timed | not timed | 243027.53 ± 2.9% | | 1.00 | 2.13 | 248.84 |
| opt/literal-alt/one-pattern | 1 | 641.47 ± 2.1% | not timed | not timed | 565.86 ± 0.0% | 0.58 ± 0.2% | not timed | not timed | 643.81 ± 1.6% | | 1.00 | 1.13 | 1113.76 |
| opt/onepass/fn-predicate | 916 | 476.53 ± 0.7% | not timed | not timed | 386.06 ± 0.1% | 244.82 ± 16.3% | not timed | not timed | 479.10 ± 0.3% | | 0.99 | 1.23 | 1.95 |
| opt/onepass/first-three-words-english | 35128 | 253.45 ± 1.9% | not timed | not timed | 239.20 ± 0.3% | 101.41 ± 9.0% | not timed | not timed | 256.37 ± 7.4% | | 0.99 | 1.06 | 2.50 |
| opt/prefilter/literal-english | 1 | 23820.00 ± 0.1% | not timed | not timed | 20397.79 ± 0.1% | 17554.64 ± 0.2% | not timed | not timed | 23822.21 ± 0.1% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 13997.19 ± 0.0% | not timed | not timed | 4083.24 ± 0.1% | 42.31 ± 0.1% | not timed | not timed | 13999.72 ± 0.1% | | 1.00 | 3.43 | 330.85 |
| opt/prefilter/literal-russian | 1 | 24699.27 ± 0.1% | not timed | not timed | 20384.02 ± 0.1% | 3170.11 ± 0.1% | not timed | not timed | 24700.50 ± 0.1% | | 1.00 | 1.21 | 7.79 |
| opt/prefilter/literal-casei-russian | 1 | 8134.69 ± 0.2% | not timed | not timed | 3798.81 ± 0.1% | 42.46 ± 0.1% | not timed | not timed | 8136.83 ± 0.1% | | 1.00 | 2.14 | 191.59 |
| opt/prefilter/rust-functions | 948 | 6897.88 ± 2.0% | not timed | not timed | 10113.32 ± 0.2% | 2131.06 ± 30.5% | not timed | not timed | 6908.04 ± 1.1% | | 1.00 | 0.68 | 3.24 |
| opt/reverse-anchored/word-end | 1 | 39386096.84 ± 0.5% | not timed | not timed | 24152975.66 ± 0.7% | 65.91 ± 3.0% | not timed | not timed | 39551701.22 ± 0.4% | | 1.00 | 1.63 | 597608.13 |
| opt/reverse-inner/holmes | 2593 | 12045.68 ± 0.1% | not timed | not timed | 11858.84 ± 0.7% | 31.19 ± 0.3% | not timed | not timed | 12038.35 ± 0.1% | | 1.00 | 1.02 | 386.18 |
| opt/reverse-inner/email | 47 | 44709.31 ± 4.1% | not timed | not timed | 43051.35 ± 7.1% | 41.36 ± 0.4% | not timed | not timed | 45088.76 ± 2.5% | | 0.99 | 1.04 | 1081.01 |
| opt/reverse-inner/factored-prefix | 3542 | 615.12 ± 0.6% | not timed | not timed | 575.76 ± 0.5% | 16.82 ± 0.3% | not timed | not timed | 615.91 ± 0.5% | | 1.00 | 1.07 | 36.56 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31213.86 ± 1.1% | not timed | not timed | 589.38 ± 1.5% | 97.82 ± 0.3% | not timed | not timed | 31130.42 ± 1.1% | | 1.00 | 52.96 | 319.10 |
| opt/reverse-inner/no-quadratic-forward | 0 | 697.01 ± 2.0% | not timed | not timed | 277.74 ± 0.4% | 31.06 ± 0.1% | not timed | not timed | 710.72 ± 1.7% | | 0.98 | 2.51 | 22.44 |
| opt/reverse-suffix/holmes | 4073 | 11931.02 ± 0.1% | not timed | not timed | 10240.93 ± 0.1% | 31.18 ± 0.3% | not timed | not timed | 11950.29 ± 0.2% | | 1.00 | 1.17 | 382.61 |
| opt/reverse-suffix/no-quadratic | 0 | 31339.99 ± 0.4% | not timed | not timed | 591.18 ± 0.4% | 97.53 ± 0.1% | not timed | not timed | 31398.64 ± 0.7% | | 1.00 | 53.01 | 321.32 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 216.57 ± 1.2% | not timed | not timed | 203.05 ± 0.1% | 19.74 ± 17.3% | not timed | not timed | 216.12 ± 7.9% | | 1.00 | 1.07 | 10.97 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 215.15 ± 8.0% | not timed | not timed | 203.40 ± 0.2% | 17.76 ± 20.9% | not timed | not timed | 210.41 ± 2.0% | | 1.02 | 1.06 | 12.11 |
| reported/i1095-word-repetition/unicode-search | 512 | 258.77 ± 26.4% | not timed | not timed | 0.75 ± 0.4% | 143.04 ± 0.2% | not timed | not timed | 257.19 ± 24.8% | | 1.01 | 344.02 | 1.81 |
| reported/i1095-word-repetition/ascii-search | 256 | 318.91 ± 0.3% | not timed | not timed | 290.34 ± 0.3% | 133.10 ± 0.4% | not timed | not timed | 319.00 ± 0.2% | | 1.00 | 1.10 | 2.40 |
| reported/i13-subset-regex/original-ascii | 4094 | 11453.39 ± 1.7% | not timed | not timed | 4633.30 ± 0.6% | 14.24 ± 0.2% | not timed | not timed | 11471.29 ± 3.0% | | 1.00 | 2.47 | 804.25 |
| reported/i13-subset-regex/original-unicode | 4094 | 11435.98 ± 2.0% | not timed | not timed | 324.53 ± 3.2% | 14.21 ± 1.5% | not timed | not timed | 11431.23 ± 2.7% | | 1.00 | 35.24 | 804.62 |
| reported/i13-subset-regex/big-ascii | 1955 | 10876.33 ± 1.0% | not timed | not timed | 89.56 ± 3.7% | 12.26 ± 0.1% | not timed | not timed | 10834.97 ± 2.4% | | 1.00 | 121.44 | 886.91 |
| reported/i13-subset-regex/big-unicode | 1955 | 10874.81 ± 0.9% | not timed | not timed | 16.30 ± 54.8% | 12.24 ± 0.2% | not timed | not timed | 10879.72 ± 2.9% | | 1.00 | 667.22 | 888.72 |
| reported/i13-subset-regex/huge-ascii | 55 | 10155.98 ± 3.6% | not timed | not timed | 15.09 ± 0.1% | 11.33 ± 0.1% | not timed | not timed | 10182.33 ± 1.8% | | 1.00 | 672.83 | 896.04 |
| reported/i13-subset-regex/huge-unicode | 55 | 10187.92 ± 1.2% | not timed | not timed | 15.16 ± 0.4% | 11.32 ± 0.2% | not timed | not timed | 10174.06 ± 2.7% | | 1.00 | 672.13 | 900.02 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 8.01 ± 0.1% | not timed | not timed | 15.30 ± 0.1% | 11.32 ± 0.1% | not timed | not timed | 8.02 ± 0.1% | | 1.00 | 0.52 | 0.71 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 8.00 ± 0.1% | not timed | not timed | 15.35 ± 0.4% | 11.31 ± 0.1% | not timed | not timed | 7.98 ± 0.1% | | 1.00 | 0.52 | 0.71 |
| reported/i787-keywords/ascii | 5674 | 579.48 ± 1.4% | not timed | not timed | 125.22 ± 0.2% | 8.99 ± 0.2% | not timed | not timed | 577.85 ± 1.2% | | 1.00 | 4.63 | 64.46 |
| reported/i787-keywords/opt-ascii | 5674 | 584.74 ± 3.7% | not timed | not timed | 310.13 ± 0.8% | 14.66 ± 38.4% | not timed | not timed | 583.75 ± 1.4% | | 1.00 | 1.89 | 39.89 |
| slow/quadratic-regex-1x | 100 | 8.30 ± 0.3% | not timed | not timed | 6.11 ± 0.2% | 0.06 ± 0.5% | not timed | not timed | 8.28 ± 0.7% | | 1.00 | 1.36 | 139.90 |
| slow/quadratic-regex-2x | 199 | 3.77 ± 0.2% | not timed | not timed | 3.06 ± 0.1% | 0.02 ± 0.3% | not timed | not timed | 3.75 ± 0.3% | | 1.00 | 1.23 | 246.72 |
| slow/quadratic-haystack-1x | 100 | 32.94 ± 2.0% | not timed | not timed | 12.37 ± 0.1% | 1.23 ± 8.2% | not timed | not timed | 32.84 ± 2.5% | | 1.00 | 2.66 | 26.73 |
| slow/quadratic-haystack-2x | 200 | 30.14 ± 2.4% | not timed | not timed | 6.15 ± 0.1% | 0.65 ± 6.2% | not timed | not timed | 30.05 ± 0.6% | | 1.00 | 4.90 | 46.03 |
| unicode/codepoints/any-one | 1112064 | 404.81 ± 0.3% | not timed | not timed | 260.09 ± 0.1% | 23.73 ± 3.6% | not timed | not timed | 403.67 ± 0.4% | | 1.00 | 1.56 | 17.06 |
| unicode/codepoints/any-all | 4382592 | 280.12 ± 0.3% | not timed | not timed | 260.09 ± 0.1% | 132.87 ± 0.2% | not timed | not timed | 279.89 ± 0.3% | | 1.00 | 1.08 | 2.11 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.66 ± 0.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 622.09 ± 1.7% | not timed | not timed | 595.46 ± 0.8% | 175.02 ± 0.8% | not timed | not timed | 622.57 ± 1.0% | | 1.00 | 1.04 | 3.55 |
| unicode/overlapping-words/ascii | 6156 | 63.51 ± 0.5% | not timed | not timed | 47.79 ± 0.2% | 5.26 ± 1.2% | not timed | not timed | 63.57 ± 0.6% | | 1.00 | 1.33 | 12.08 |
| unicode/overlapping-words/english | 6156 | 23.79 ± 2.8% | not timed | not timed | 3.68 ± 0.5% | 3.15 ± 0.9% | not timed | not timed | 20.71 ± 2.6% | | 1.15 | 6.46 | 7.56 |
| unicode/overlapping-words/russian | 5710 | 10.46 ± 4.4% | not timed | not timed | 3.51 ± 0.2% | 8.30 ± 10.0% | not timed | not timed | 9.31 ± 0.2% | | 1.12 | 2.98 | 1.26 |
| unicode/word/boundary-any-english | 450561 | 141.35 ± 2.7% | not timed | not timed | 86.77 ± 0.2% | 16.27 ± 19.9% | not timed | not timed | 141.02 ± 0.9% | | 1.00 | 1.63 | 8.69 |
| unicode/word/boundary-long-english | 3466 | 627.24 ± 0.5% | not timed | not timed | 583.05 ± 0.8% | 42.32 ± 0.2% | not timed | not timed | 626.56 ± 0.6% | | 1.00 | 1.08 | 14.82 |
| unicode/word/around-holmes-english | 27 | 22449.72 ± 0.2% | not timed | not timed | 20174.67 ± 0.1% | 29.00 ± 0.1% | not timed | not timed | 22447.58 ± 0.1% | | 1.00 | 1.11 | 774.20 |
| wild/bibleref/long | 874 | 592.23 ± 0.7% | not timed | not timed | 562.60 ± 0.9% | 9.26 ± 0.2% | not timed | not timed | 591.69 ± 0.2% | | 1.00 | 1.05 | 63.94 |
| wild/bibleref/short | 30 | 35.89 ± 3.3% | not timed | not timed | 35.80 ± 0.5% | 19.33 ± 11.4% | not timed | not timed | 36.00 ± 3.3% | | 1.00 | 1.00 | 1.86 |
| wild/bibleref/line | 874 | 559.87 ± 8.3% | not timed | not timed | 259.49 ± 0.1% | 11.13 ± 3.2% | not timed | not timed | 556.78 ± 0.4% | | 1.01 | 2.16 | 50.31 |
| wild/caddy/caddy | 6 | 579.29 ± 1.1% | not timed | not timed | 275.90 ± 0.2% | 84.46 ± 9.0% | not timed | not timed | 576.06 ± 1.7% | | 1.01 | 2.10 | 6.86 |
| wild/dot-star-capture/rust-src-tools | 6 | 1560.22 ± 0.9% | not timed | not timed | 386.20 ± 0.1% | 17.72 ± 0.4% | not timed | not timed | 1556.27 ± 0.5% | | 1.00 | 4.04 | 88.05 |
| wild/ruff/noqa | 84 | 544.74 ± 0.4% | not timed | not timed | 512.84 ± 0.2% | 22.55 ± 2.5% | not timed | not timed | 544.75 ± 0.3% | | 1.00 | 1.06 | 24.16 |
| wild/ruff/unnecessary-coding-comment | 16 | 1103.89 ± 0.8% | not timed | not timed | 751.40 ± 0.1% | 170.72 ± 11.9% | not timed | not timed | 1102.22 ± 0.5% | | 1.00 | 1.47 | 6.47 |
| wild/ruff/string-quote-prefix | 2972 | 1674.87 ± 1.2% | not timed | not timed | 483.31 ± 0.2% | 431.34 ± 29.9% | not timed | not timed | 1672.41 ± 1.2% | | 1.00 | 3.47 | 3.88 |
| wild/ruff/space-around-operator | 1224378 | 285.47 ± 2.0% | not timed | not timed | 228.62 ± 5.4% | 22.60 ± 1.8% | not timed | not timed | 285.52 ± 2.0% | | 1.00 | 1.25 | 12.63 |
| wild/ruff/shebang | 282 | 1178.24 ± 0.7% | not timed | not timed | 385.09 ± 0.1% | 144.69 ± 11.9% | not timed | not timed | 1178.92 ± 0.8% | | 1.00 | 3.06 | 8.14 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15797.41 ± 0.2% | not timed | not timed | 14480.28 ± 0.1% | 8471.01 ± 1.0% | not timed | not timed | 15813.97 ± 0.3% | | 1.00 | 1.09 | 1.86 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15240.81 ± 0.6% | not timed | not timed | 14009.63 ± 0.2% | 8092.51 ± 0.8% | not timed | not timed | 15244.24 ± 0.2% | | 1.00 | 1.09 | 1.88 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15442.76 ± 0.5% | not timed | not timed | 14444.08 ± 0.1% | 8240.08 ± 1.9% | not timed | not timed | 15471.24 ± 0.3% | | 1.00 | 1.07 | 1.87 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9763.39 ± 6.0% | not timed | not timed | 14411.86 ± 0.1% | 8250.33 ± 19.9% | not timed | not timed | 9768.44 ± 0.2% | | 1.00 | 0.68 | 1.18 |
| wild/url/search | 234965 | 486.43 ± 0.7% | not timed | not timed | 76.67 ± 0.3% | 3.00 ± 1.3% | not timed | not timed | 485.89 ± 0.4% | | 1.00 | 6.34 | 162.32 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 17.4% | not timed | not timed | 0.01 ± 5.0% | 0.01 ± 20.2% | not timed | not timed | 0.03 ± 59.3% | | 0.99 | 3.16 | 3.81 |
| dictionary/compile/english-15 | 1 | 0.39 ± 11.0% | not timed | not timed | 0.08 ± 1.1% | 0.13 ± 24.0% | not timed | not timed | 0.39 ± 2.0% | | 1.00 | 5.15 | 3.07 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.27 ± 22.6% | not timed | not timed | 0.02 ± 21.4% | 40.20 ± 41.1% | not timed | not timed | 0.27 ± 37.7% | | 1.03 | 12.98 | 0.0068 |
| reported/i1095-word-repetition/ascii-compile | 1 | 61.34 ± 8.4% | not timed | not timed | 12.58 ± 0.2% | 70.88 ± 33.4% | not timed | not timed | 61.83 ± 2.5% | | 0.99 | 4.88 | 0.87 |
| reported/i787-keywords/compile | 1 | 37.86 ± 8.9% | not timed | not timed | 2.62 ± 0.7% | 21.75 ± 24.9% | not timed | not timed | 38.13 ± 16.4% | | 0.99 | 14.43 | 1.74 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 423.99 ± 2.2% | not timed | not timed | 145.40 ± 0.3% | 684.78 ± 16.2% | not timed | not timed | 433.11 ± 10.0% | | 0.98 | 2.92 | 0.62 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 50.11 ± 3.7% | not timed | not timed | 4.88 ± 0.9% | 51.95 ± 12.6% | not timed | not timed | 51.52 ± 6.0% | | 0.97 | 10.27 | 0.96 |
| unicode/compile/one-letter | 53 | 7.90 ± 3.5% | not timed | not timed | 5.55 ± 0.7% | 80.17 ± 18.7% | not timed | not timed | 7.92 ± 4.1% | | 1.00 | 1.42 | 0.0985 |
| unicode/compile/fifty-letters | 1 | 1.30 ± 18.1% | not timed | not timed | 0.11 ± 1.7% | 76.13 ± 15.4% | not timed | not timed | 1.31 ± 8.3% | | 0.99 | 12.34 | 0.0171 |
| unicode/compile/fifty-letters-ascii | 1 | 274.31 ± 4.4% | not timed | not timed | 61.25 ± 0.3% | 213.71 ± 17.9% | not timed | not timed | 276.57 ± 10.5% | | 0.99 | 4.48 | 1.28 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 420.35 ± 8.6% | not timed | not timed | 44.50 ± 3.2% | 770.43 ± 37.8% | not timed | not timed | 432.64 ± 3.5% | | 0.97 | 9.45 | 0.55 |
| unicode/compile/match-every-line-ascii | 4 | 740.92 ± 4.3% | not timed | not timed | 180.80 ± 0.2% | 786.33 ± 8.3% | not timed | not timed | 764.76 ± 9.0% | | 0.97 | 4.10 | 0.94 |
| unicode/compile/negated-class-matches-codepoint | 1 | 370.95 ± 2.6% | not timed | not timed | 47.29 ± 1.5% | 1462.21 ± 3.5% | not timed | not timed | 377.59 ± 3.4% | | 0.98 | 7.84 | 0.25 |
| wild/bibleref/compile | 3 | 6.88 ± 4.1% | not timed | not timed | 2.40 ± 0.7% | 39.02 ± 6.3% | not timed | not timed | 7.04 ± 3.1% | | 0.98 | 2.87 | 0.18 |
| wild/url/compile | 1 | 0.68 ± 15.9% | not timed | not timed | 0.16 ± 0.8% | 0.55 ± 18.8% | not timed | not timed | 0.68 ± 1.2% | | 1.00 | 4.30 | 1.24 |

