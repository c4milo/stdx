# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261207.209.1 |
| CPU model | Neoverse-V3 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/49892012034 |
| Date | 2026-12-16 |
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
| literal: a word | 217 | 21761.41 ± 0.1% | 12576.74 ± 0.1% | 35.13 ± 0.5% | 19157.97 ± 0.2% | 12235.32 ± 2.4% | 20.50 ± 0.2% | 122.70 ± 0.1% | 21755.07 ± 0.1% | 1.73 | 1.00 | 1.14 | 1.78 |
| literal: a word that is not there | 0 | 24714.22 ± 0.1% | 11898.71 ± 0.4% | 34.95 ± 0.7% | 20391.99 ± 0.1% | 28737.98 ± 0.2% | 20.44 ± 0.1% | 117.87 ± 0.1% | 24710.54 ± 0.0% | 2.08 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7107.84 ± 0.4% | 2185.06 ± 1.5% | 17.97 ± 0.3% | 3845.91 ± 0.3% | 29.74 ± 4.0% | 5.92 ± 0.1% | 8.18 ± 0.5% | 7091.30 ± 0.8% | 3.25 | 1.00 | 1.85 | 238.96 |
| literal: a word in any case | 217 | 14238.44 ± 0.0% | 2346.38 ± 1.8% | 25.94 ± 0.2% | 3845.15 ± 0.1% | 56.19 ± 2.2% | refused | differs | 14241.61 ± 0.1% | 6.07 | 1.00 | 3.70 | 253.41 |
| literal: an href attribute | 33 | 19082.62 ± 0.1% | 630.58 ± 0.9% | 33.52 ± 0.3% | 18150.79 ± 0.0% | 2254.11 ± 4.4% | 15.62 ± 0.4% | 110.08 ± 0.1% | 19054.03 ± 0.1% | 30.26 | 1.00 | 1.05 | 8.47 |
| literal: a word, second text | 123 | 22724.25 ± 0.1% | 6823.08 ± 2.0% | 34.87 ± 0.2% | 18952.64 ± 0.1% | 9590.32 ± 7.7% | 23.18 ± 0.1% | 107.81 ± 0.3% | 22710.22 ± 0.2% | 3.33 | 1.00 | 1.20 | 2.37 |
| class: two capitalized words | 1331 | 1270.11 ± 1.7% | 626.91 ± 0.4% | 33.06 ± 0.2% | 569.78 ± 0.6% | 51.55 ± 13.1% | 17.25 ± 0.2% | 96.71 ± 0.9% | 1274.67 ± 1.7% | 2.03 | 1.00 | 2.23 | 24.64 |
| class: a word that ends in ing | 3399 | 594.39 ± 0.2% | 591.41 ± 0.2% | 23.57 ± 0.3% | 533.30 ± 0.1% | 37.61 ± 15.5% | 9.30 ± 0.1% | 26.96 ± 0.8% | 593.81 ± 0.7% | 1.01 | 1.00 | 1.11 | 15.81 |
| class: a word in capitals | 2332 | 1791.25 ± 1.5% | 623.48 ± 0.2% | 34.48 ± 0.1% | 558.79 ± 0.5% | 55.15 ± 0.1% | 19.64 ± 0.1% | 117.43 ± 2.3% | 1797.52 ± 0.4% | 2.87 | 1.00 | 3.21 | 32.48 |
| class: a number | 8288 | 3477.29 ± 0.5% | 843.61 ± 0.3% | 34.29 ± 0.2% | 1973.07 ± 0.2% | 52.60 ± 17.3% | 0.65 ± 0.3% | 83.04 ± 1.4% | 3492.28 ± 0.6% | 4.12 | 1.00 | 1.76 | 66.11 |
| class: two capitalized words, second text | 5359 | 543.23 ± 0.6% | 546.40 ± 0.5% | 30.45 ± 0.2% | 477.77 ± 0.4% | 43.33 ± 13.0% | 19.09 ± 0.2% | 88.84 ± 0.5% | 543.55 ± 1.8% | 0.99 | 1.00 | 1.14 | 12.54 |
| other: a word between two words | 6104 | 797.29 ± 0.4% | 627.09 ± 0.4% | 30.38 ± 0.2% | 784.88 ± 1.3% | 140.56 ± 7.2% | 13.18 ± 0.2% | 98.50 ± 1.8% | 799.39 ± 0.7% | 1.27 | 1.00 | 1.02 | 5.67 |
| other: a number before a unit, second text | 1481 | 7796.60 ± 0.6% | 1400.34 ± 0.4% | 33.30 ± 0.1% | 7544.65 ± 0.3% | 52.57 ± 8.3% | 20.68 ± 0.2% | 93.03 ± 0.9% | 7784.18 ± 1.5% | 5.57 | 1.00 | 1.03 | 148.31 |
| other: a heading's start tag | 110 | 16178.40 ± 0.1% | 752.73 ± 0.2% | 34.50 ± 0.2% | 1761.89 ± 0.2% | 1680.22 ± 7.1% | 18.93 ± 0.3% | 123.58 ± 0.4% | 16132.31 ± 0.2% | 21.49 | 1.00 | 9.18 | 9.63 |
| other: a whole word | 217 | 18897.43 ± 0.2% | 623.90 ± 0.7% | 35.44 ± 0.1% | 16247.05 ± 0.6% | 65.62 ± 0.3% | 17.56 ± 0.3% | 76.99 ± 0.3% | 18864.36 ± 0.4% | 30.29 | 1.00 | 1.16 | 287.99 |
| other: a line's first word, second text | 3716 | 3444.64 ± 2.3% | 620.24 ± 0.4% | 39.77 ± 0.6% | 2229.07 ± 0.4% | 85.69 ± 3.3% | refused | refused | 3483.70 ± 3.9% | 5.55 | 0.99 | 1.55 | 40.20 |
| other: fourteen octets before an x | 87 | 28798.05 ± 0.6% | 336.99 ± 0.3% | 10.26 ± 0.1% | 4419.99 ± 0.3% | 13.27 ± 0.5% | differs | 25.72 ± 0.5% | 28710.34 ± 0.1% | 85.46 | 1.00 | 6.52 | 2170.19 |
| other: a Greek word | 21815 | 542.81 ± 0.2% | 411.56 ± 0.2% | 48.24 ± 0.3% | 301.98 ± 0.0% | 54.27 ± 11.1% | differs | refused | 542.30 ± 0.5% | 1.32 | 1.00 | 1.80 | 10.00 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.80 ± 0.2% | 33.76 ± 0.2% | 1.32 ± 0.2% | 19.03 ± 0.4% | 3.44 ± 0.1% | differs | 5.72 ± 0.7% | 33.82 ± 0.4% | 1.00 | 1.00 | 1.78 | 9.83 |
| a UUID | 32895 | 28.40 ± 0.1% | 28.42 ± 0.1% | 1.09 ± 0.5% | 14.37 ± 0.1% | 3.47 ± 1.0% | 0.80 ± 0.3% | 4.68 ± 0.6% | 28.30 ± 0.2% | 1.00 | 1.00 | 1.98 | 8.18 |
| an IPv4 address | 33176 | 44.81 ± 0.4% | 44.98 ± 0.3% | 2.99 ± 0.1% | 28.06 ± 0.3% | 8.35 ± 0.4% | differs | 5.77 ± 0.5% | 44.88 ± 0.4% | 1.00 | 1.00 | 1.60 | 5.37 |
| a date and time | 32954 | 39.50 ± 0.3% | 39.64 ± 0.5% | 2.20 ± 0.0% | 20.81 ± 0.2% | 9.27 ± 0.1% | 1.36 ± 0.1% | 9.76 ± 0.4% | 39.44 ± 0.6% | 1.00 | 1.00 | 1.90 | 4.26 |
| a field path | 32606 | 37.77 ± 0.3% | 37.89 ± 0.4% | 1.51 ± 0.0% | 22.61 ± 0.2% | 4.32 ± 0.2% | differs | 3.82 ± 0.5% | 37.78 ± 0.4% | 1.00 | 1.00 | 1.67 | 8.74 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 14.46 ± 0.3% | 14.54 ± 0.4% | 14.51 ± 0.8% | 13.90 ± 0.2% | 6.58 ± 1.3% | 1.03 ± 0.4% | none | 14.51 ± 0.3% | 0.99 | 1.00 | 1.04 | 2.20 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 244.44 ± 0.1% | 244.43 ± 0.5% | 289.15 ± 0.2% | 111.44 ± 1.1% | 287.87 ± 0.7% | 582.09 ± 0.3% | 5200.64 ± 0.5% | 244.55 ± 0.2% | 1.00 | 1.00 | 2.19 | 0.85 |
| a UUID | 62 | 165.76 ± 0.3% | 165.75 ± 0.0% | 185.74 ± 0.2% | 56.20 ± 0.5% | 133.99 ± 0.6% | 214.03 ± 2.3% | 6282.03 ± 0.6% | 165.70 ± 0.2% | 1.00 | 1.00 | 2.95 | 1.24 |
| an IPv4 address | 29 | 495.79 ± 0.6% | 495.40 ± 0.4% | 728.89 ± 0.1% | 98.99 ± 0.5% | 178.75 ± 0.9% | 373.68 ± 1.4% | 10167.22 ± 4.8% | 494.47 ± 0.8% | 1.00 | 1.00 | 5.01 | 2.77 |
| a date and time | 56 | 324.71 ± 0.8% | 324.44 ± 0.7% | 409.69 ± 0.3% | 93.96 ± 1.0% | 186.73 ± 1.4% | 390.23 ± 0.2% | 6977.99 ± 2.7% | 324.69 ± 0.8% | 1.00 | 1.00 | 3.46 | 1.74 |
| a field path | 39 | 240.11 ± 0.7% | 240.12 ± 0.3% | 283.52 ± 0.3% | 102.01 ± 3.0% | 267.01 ± 2.1% | 580.50 ± 3.4% | 6300.14 ± 9.8% | 240.48 ± 0.3% | 1.00 | 1.00 | 2.35 | 0.90 |
| literal: a word | 7 | 659.57 ± 0.7% | 699.66 ± 1.0% | 1253.21 ± 0.9% | 612.76 ± 0.3% | 842.39 ± 1.0% | 1186.37 ± 0.6% | 34084.34 ± 0.3% | 660.04 ± 1.0% | 0.94 | 1.00 | 1.08 | 0.78 |
| literal: a word that is not there | 8 | 624.17 ± 0.4% | 665.42 ± 0.6% | 1154.36 ± 0.2% | 559.71 ± 0.5% | 800.60 ± 0.5% | 1108.51 ± 0.5% | 34112.53 ± 0.2% | 624.86 ± 0.3% | 0.94 | 1.00 | 1.12 | 0.78 |
| literal: one of four words | 26 | 257.40 ± 0.0% | 403.72 ± 0.3% | 544.92 ± 0.1% | 55.55 ± 0.5% | 316.77 ± 2.9% | 439.95 ± 1.5% | 22087.70 ± 3.6% | 257.38 ± 2.0% | 0.64 | 1.00 | 4.63 | 0.81 |
| literal: a word in any case | 11 | 508.44 ± 0.5% | 539.61 ± 0.3% | 828.21 ± 0.2% | 17.74 ± 0.5% | 868.27 ± 1.0% | refused | 29628.66 ± 1.9% | 508.49 ± 0.2% | 0.94 | 1.00 | 28.67 | 0.59 |
| literal: an href attribute | 12 | 349.57 ± 0.2% | 359.72 ± 0.1% | 470.45 ± 0.3% | 44.28 ± 3.3% | 634.12 ± 1.4% | 953.72 ± 0.5% | 26883.48 ± 0.3% | 349.46 ± 0.1% | 0.97 | 1.00 | 7.89 | 0.55 |
| literal: a word, second text | 10 | 571.05 ± 0.4% | 615.03 ± 0.9% | 1004.42 ± 0.3% | 519.60 ± 0.8% | 698.11 ± 18.9% | 983.66 ± 0.5% | 32820.96 ± 0.3% | 570.06 ± 0.4% | 0.93 | 1.00 | 1.10 | 0.82 |
| class: two capitalized words | 23 | 513.16 ± 0.2% | 551.45 ± 0.5% | 842.54 ± 0.2% | 129.18 ± 0.7% | 662.57 ± 2.9% | 910.11 ± 0.3% | 8732.78 ± 0.4% | 512.85 ± 0.3% | 0.93 | 1.00 | 3.97 | 0.77 |
| class: a word that ends in ing | 9 | 616.36 ± 0.2% | 696.14 ± 0.8% | 1276.04 ± 0.6% | 169.57 ± 1.5% | 968.60 ± 4.0% | 1381.14 ± 0.5% | 21364.53 ± 1.1% | 616.61 ± 0.3% | 0.89 | 1.00 | 3.63 | 0.64 |
| class: a word in capitals | 16 | 582.20 ± 0.4% | 630.93 ± 0.6% | 1102.51 ± 0.8% | 172.13 ± 1.8% | 973.04 ± 1.4% | 1261.91 ± 1.0% | 11358.04 ± 0.2% | 583.04 ± 0.3% | 0.92 | 1.00 | 3.38 | 0.60 |
| class: a number | 6 | 729.82 ± 0.5% | 802.92 ± 1.0% | 1709.28 ± 1.1% | 47.72 ± 0.2% | 1795.05 ± 1.2% | 2233.51 ± 0.6% | 29656.00 ± 0.5% | 729.72 ± 0.1% | 0.91 | 1.00 | 15.29 | 0.41 |
| class: two capitalized words, second text | 23 | 513.08 ± 0.3% | 553.59 ± 0.4% | 843.78 ± 0.0% | 129.95 ± 2.6% | 667.28 ± 0.9% | 924.07 ± 0.6% | 8734.40 ± 0.5% | 513.88 ± 0.1% | 0.93 | 1.00 | 3.95 | 0.77 |
| other: a word between two words | 13 | 574.96 ± 0.3% | 594.60 ± 0.6% | 947.18 ± 0.2% | 166.47 ± 0.9% | 647.72 ± 2.5% | 1003.27 ± 0.6% | 19970.27 ± 0.6% | 574.64 ± 0.3% | 0.97 | 1.00 | 3.45 | 0.89 |
| other: a number before a unit, second text | 15 | 438.07 ± 0.2% | 482.39 ± 0.2% | 706.12 ± 0.5% | 45.47 ± 0.3% | 828.52 ± 1.0% | 1121.75 ± 0.4% | 20664.35 ± 2.9% | 438.10 ± 0.2% | 0.91 | 1.00 | 9.63 | 0.53 |
| other: a heading's start tag | 13 | 370.56 ± 0.4% | 376.24 ± 0.1% | 500.66 ± 0.1% | 42.73 ± 2.6% | 803.56 ± 1.3% | 1087.55 ± 0.4% | 23662.97 ± 0.3% | 370.45 ± 0.5% | 0.98 | 1.00 | 8.67 | 0.46 |
| other: a whole word | 11 | 592.36 ± 0.4% | 626.47 ± 0.7% | 1026.32 ± 0.1% | 147.82 ± 0.5% | 736.27 ± 1.4% | 1029.55 ± 0.4% | 34230.60 ± 0.8% | 592.98 ± 0.2% | 0.95 | 1.00 | 4.01 | 0.80 |
| other: a line's first word, second text | 17 | 595.96 ± 0.8% | 635.99 ± 0.3% | 1091.80 ± 0.2% | 166.20 ± 0.3% | 914.47 ± 2.8% | refused | refused | 596.69 ± 0.4% | 0.94 | 1.00 | 3.59 | 0.65 |
| other: fourteen octets before an x | 16 | 127.09 ± 0.1% | 172.38 ± 0.4% | 199.53 ± 0.4% | 16.47 ± 3.2% | 584.76 ± 1.8% | 492.86 ± 0.5% | 17027.21 ± 2.0% | 127.15 ± 0.3% | 0.74 | 1.00 | 7.72 | 0.22 |
| other: a Greek word | 8 | 479.96 ± 0.4% | 672.84 ± 1.0% | 1258.29 ± 1.3% | 54.21 ± 5.1% | 1781.86 ± 1.0% | 2101.00 ± 0.4% | refused | 480.38 ± 0.2% | 0.71 | 1.00 | 8.85 | 0.27 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22306.34 ± 0.3% | not timed | not timed | 17733.43 ± 0.3% | 3021.65 ± 5.4% | not timed | not timed | 22344.39 ± 0.3% | | 1.00 | 1.26 | 7.38 |
| 01-literal/sherlock-casei-en | 522 | 14034.42 ± 0.2% | not timed | not timed | 3618.97 ± 0.1% | 42.03 ± 0.0% | not timed | not timed | 14036.08 ± 0.1% | | 1.00 | 3.88 | 333.90 |
| 01-literal/sherlock-ru | 724 | 22233.63 ± 0.2% | not timed | not timed | 17914.49 ± 0.3% | 1889.96 ± 11.8% | not timed | not timed | 22283.91 ± 0.5% | | 1.00 | 1.24 | 11.76 |
| 01-literal/sherlock-casei-ru | 746 | 6158.01 ± 0.4% | not timed | not timed | 3397.86 ± 0.8% | 42.58 ± 0.2% | not timed | not timed | 6174.01 ± 0.8% | | 1.00 | 1.81 | 144.62 |
| 01-literal/sherlock-zh | 30 | 22949.40 ± 0.1% | not timed | not timed | 19823.77 ± 0.1% | 3051.22 ± 29.7% | not timed | not timed | 22950.50 ± 0.4% | | 1.00 | 1.16 | 7.52 |
| 02-literal-alternate/sherlock-en | 714 | 6913.94 ± 0.4% | not timed | not timed | 3808.24 ± 0.0% | 22.75 ± 1.3% | not timed | not timed | 6923.11 ± 0.2% | | 1.00 | 1.82 | 303.87 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2598.85 ± 16.1% | not timed | not timed | 796.80 ± 0.4% | 14.28 ± 0.1% | not timed | not timed | 2576.62 ± 7.3% | | 1.01 | 3.26 | 181.99 |
| 02-literal-alternate/sherlock-ru | 899 | 5753.78 ± 0.9% | not timed | not timed | 3187.67 ± 1.8% | 29.75 ± 0.4% | not timed | not timed | 5827.61 ± 0.4% | | 0.99 | 1.81 | 193.43 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2190.97 ± 5.6% | not timed | not timed | 1277.46 ± 1.2% | 11.98 ± 5.3% | not timed | not timed | 2209.36 ± 3.7% | | 0.99 | 1.72 | 182.95 |
| 02-literal-alternate/sherlock-zh | 207 | 7619.67 ± 0.3% | not timed | not timed | 3969.29 ± 0.1% | 42.01 ± 0.2% | not timed | not timed | 7623.31 ± 0.1% | | 1.00 | 1.92 | 181.39 |
| 03-date/ascii | 111817 | 142.42 ± 1.8% | not timed | not timed | 106.23 ± 0.2% | 0.30 ± 6.8% | not timed | not timed | 142.92 ± 0.6% | | 1.00 | 1.34 | 480.51 |
| 04-ruff-noqa/real | 84 | 545.92 ± 0.2% | not timed | not timed | 502.08 ± 0.2% | 23.88 ± 0.8% | not timed | not timed | 546.21 ± 0.1% | | 1.00 | 1.09 | 22.87 |
| 04-ruff-noqa/tweaked | 44 | 1043.66 ± 0.1% | not timed | not timed | 511.39 ± 0.3% | 455.24 ± 12.8% | not timed | not timed | 1043.60 ± 0.3% | | 1.00 | 2.04 | 2.29 |
| 05-lexer-veryl/single | 124800 | 6.61 ± 3.0% | not timed | not timed | 6.47 ± 0.2% | 0.30 ± 7.6% | not timed | not timed | 6.62 ± 0.6% | | 1.00 | 1.02 | 21.95 |
| 06-cloud-flare-redos/original | 107 | 471.74 ± 0.2% | not timed | not timed | 232.90 ± 0.1% | 26.41 ± 0.3% | not timed | not timed | 471.48 ± 0.1% | | 1.00 | 2.03 | 17.86 |
| 06-cloud-flare-redos/simplified-short | 102 | 472.55 ± 0.4% | not timed | not timed | 236.37 ± 0.2% | 31.26 ± 0.3% | not timed | not timed | 471.09 ± 0.2% | | 1.00 | 2.00 | 15.12 |
| 06-cloud-flare-redos/simplified-long | 10000 | 580.33 ± 1.0% | not timed | not timed | 269.60 ± 0.2% | 32.65 ± 0.2% | not timed | not timed | 580.23 ± 0.9% | | 1.00 | 2.15 | 17.77 |
| 07-unicode-character-data/parse-line | 558784 | 297.36 ± 1.1% | not timed | not timed | 198.84 ± 0.1% | 55.08 ± 6.1% | not timed | not timed | 296.37 ± 1.2% | | 1.00 | 1.50 | 5.40 |
| 08-words/all-english | 56691 | 144.41 ± 1.1% | not timed | not timed | 86.27 ± 0.4% | 16.03 ± 5.2% | not timed | not timed | 142.88 ± 1.8% | | 1.01 | 1.67 | 9.01 |
| 08-words/long-english | 839 | 638.32 ± 0.2% | not timed | not timed | 577.30 ± 0.2% | 42.26 ± 21.2% | not timed | not timed | 638.94 ± 0.2% | | 1.00 | 1.11 | 15.11 |
| 09-aws-keys/full | 0 | 1085.70 ± 0.3% | not timed | not timed | 517.53 ± 0.2% | 76.96 ± 1.6% | not timed | not timed | 1089.02 ± 0.2% | | 1.00 | 2.10 | 14.11 |
| 09-aws-keys/quick | 0 | 1255.49 ± 0.6% | not timed | not timed | 1080.60 ± 0.3% | 521.35 ± 15.0% | not timed | not timed | 1255.01 ± 0.6% | | 1.00 | 1.16 | 2.41 |
| 10-bounded-repeat/letters-en | 1833 | 688.16 ± 2.3% | not timed | not timed | 579.86 ± 1.0% | 27.04 ± 0.3% | not timed | not timed | 685.18 ± 0.9% | | 1.00 | 1.19 | 25.45 |
| 10-bounded-repeat/letters-ru | 3475 | 567.46 ± 3.8% | not timed | not timed | 526.44 ± 4.3% | 27.72 ± 29.0% | not timed | not timed | 565.89 ± 3.7% | | 1.00 | 1.08 | 20.47 |
| 10-bounded-repeat/context | 53 | 133.20 ± 33.6% | not timed | not timed | 80.14 ± 13.0% | 26.54 ± 0.5% | not timed | not timed | 134.28 ± 19.8% | | 0.99 | 1.66 | 5.02 |
| 10-bounded-repeat/capitals | 11 | 654.71 ± 7.1% | not timed | not timed | 596.93 ± 0.2% | 46.34 ± 0.1% | not timed | not timed | 654.93 ± 7.2% | | 1.00 | 1.10 | 14.13 |
| 11-unstructured-to-json/extract | 600 | 112.67 ± 0.5% | not timed | not timed | 86.29 ± 0.4% | 58.90 ± 0.6% | not timed | not timed | 113.42 ± 0.8% | | 0.99 | 1.31 | 1.91 |
| 12-dictionary/single | 1 | 582.19 ± 1.6% | not timed | not timed | 540.57 ± 0.4% | 0.59 ± 0.2% | not timed | not timed | 584.52 ± 1.0% | | 1.00 | 1.08 | 988.82 |
| 14-quadratic/1x | 100 | 33.02 ± 0.8% | not timed | not timed | 12.44 ± 0.1% | 1.17 ± 1.4% | not timed | not timed | 33.04 ± 0.5% | | 1.00 | 2.65 | 28.19 |
| 14-quadratic/2x | 200 | 30.40 ± 1.8% | not timed | not timed | 6.15 ± 0.1% | 0.63 ± 0.5% | not timed | not timed | 30.46 ± 0.4% | | 1.00 | 4.94 | 48.09 |
| 14-quadratic/10x | 1000 | 17.63 ± 0.4% | not timed | not timed | 1.21 ± 0.2% | 0.14 ± 1.1% | not timed | not timed | 17.63 ± 0.4% | | 1.00 | 14.55 | 127.58 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.38 ± 1.1% | not timed | not timed | 0.39 ± 0.7% | 0.71 ± 1.8% | not timed | not timed | 1.37 ± 0.5% | | 1.01 | 3.53 | 1.95 |
| 04-ruff-noqa/compile-real | 1 | 117.61 ± 0.5% | not timed | not timed | 16.06 ± 0.7% | 179.78 ± 5.0% | not timed | not timed | 117.89 ± 0.7% | | 1.00 | 7.32 | 0.65 |
| 05-lexer-veryl/compile-single | 1 | 16.85 ± 1.0% | not timed | not timed | 3.11 ± 0.7% | 8.52 ± 1.2% | not timed | not timed | 16.80 ± 0.6% | | 1.00 | 5.41 | 1.98 |
| 07-unicode-character-data/compile | 1 | 136.05 ± 1.2% | not timed | not timed | 32.15 ± 0.5% | 46.80 ± 1.3% | not timed | not timed | 136.36 ± 0.4% | | 1.00 | 4.23 | 2.91 |
| 09-aws-keys/compile-full | 1 | 65.72 ± 1.4% | not timed | not timed | 9.62 ± 0.4% | 30.37 ± 1.3% | not timed | not timed | 66.06 ± 1.1% | | 0.99 | 6.83 | 2.16 |
| 09-aws-keys/compile-quick | 1 | 215.26 ± 1.2% | not timed | not timed | 56.77 ± 0.3% | 168.93 ± 4.8% | not timed | not timed | 215.84 ± 1.3% | | 1.00 | 3.79 | 1.27 |
| 10-bounded-repeat/compile-context | 1 | 82.01 ± 3.0% | not timed | not timed | 12.51 ± 0.5% | 20.08 ± 4.4% | not timed | not timed | 82.71 ± 1.8% | | 0.99 | 6.56 | 4.08 |
| 10-bounded-repeat/compile-capitals | 1 | 100.20 ± 1.0% | not timed | not timed | 9.14 ± 0.2% | 29.50 ± 2.6% | not timed | not timed | 100.26 ± 1.1% | | 1.00 | 10.97 | 3.40 |
| 11-unstructured-to-json/compile | 1 | 206.53 ± 0.7% | not timed | not timed | 51.11 ± 0.3% | 87.72 ± 2.1% | not timed | not timed | 208.01 ± 0.8% | | 0.99 | 4.04 | 2.35 |
| 12-dictionary/compile-single | 1 | 0.41 ± 1.5% | not timed | not timed | 0.08 ± 12.3% | 0.11 ± 16.0% | not timed | not timed | 0.41 ± 1.4% | | 1.00 | 5.36 | 3.69 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.73 ± 0.5% | not timed | not timed | 7.57 ± 0.2% | 0.68 ± 16.1% | not timed | not timed | 9.77 ± 1.4% | | 1.00 | 1.28 | 14.24 |
| dictionary/search/english-10 | 690 | 467.47 ± 6.6% | not timed | not timed | 195.89 ± 2.0% | 0.01 ± 0.4% | not timed | not timed | 467.82 ± 6.6% | | 1.00 | 2.39 | 41954.18 |
| dictionary/search/english-15 | 15 | 585.79 ± 2.0% | not timed | not timed | 541.15 ± 0.1% | 0.56 ± 0.6% | not timed | not timed | 586.17 ± 2.2% | | 1.00 | 1.08 | 1053.55 |
| folly/awyer-inn-busted | 1 | 33000.47 ± 0.2% | not timed | not timed | 148.85 ± 0.1% | 58.53 ± 0.3% | not timed | not timed | 32979.20 ± 0.6% | | 1.00 | 221.70 | 563.80 |
| folly/literal-never-match-rare | 0 | 24519.05 ± 2.0% | not timed | not timed | 20354.20 ± 0.5% | 38656.65 ± 2.0% | not timed | not timed | 24507.89 ± 1.1% | | 1.00 | 1.20 | 0.63 |
| folly/literal-never-match-frequent | 0 | 14881.07 ± 10.0% | not timed | not timed | 20267.31 ± 0.4% | 2022.84 ± 0.5% | not timed | not timed | 15105.47 ± 7.5% | | 0.99 | 0.73 | 7.36 |
| folly/literal-never-match-tricksy | 1 | 11222.64 ± 0.0% | not timed | not timed | 5880.83 ± 0.4% | 2902.05 ± 0.1% | not timed | not timed | 11227.56 ± 0.1% | | 1.00 | 1.91 | 3.87 |
| grep/every-line | 239963 | 1490.17 ± 0.8% | not timed | not timed | 1058.59 ± 0.1% | 415.21 ± 17.6% | not timed | not timed | 1495.99 ± 7.6% | | 1.00 | 1.41 | 3.59 |
| grep/long-words-ascii | 5073 | 584.17 ± 0.4% | not timed | not timed | 495.33 ± 0.3% | 59.50 ± 6.9% | not timed | not timed | 583.79 ± 1.6% | | 1.00 | 1.18 | 9.82 |
| imported/leipzig/twain | 811 | 22478.63 ± 1.4% | not timed | not timed | 19668.96 ± 0.4% | 12327.92 ± 7.9% | not timed | not timed | 22515.24 ± 0.9% | | 1.00 | 1.14 | 1.82 |
| imported/leipzig/twain-insensitive | 965 | 10091.55 ± 6.0% | not timed | not timed | 3952.67 ± 0.7% | 52.31 ± 0.1% | not timed | not timed | 10213.30 ± 4.9% | | 0.99 | 2.55 | 192.93 |
| imported/leipzig/shing | 1540 | 17159.78 ± 3.5% | not timed | not timed | 14401.82 ± 1.9% | 44.50 ± 0.3% | not timed | not timed | 17579.23 ± 4.7% | | 0.98 | 1.19 | 385.62 |
| imported/leipzig/huck-saw | 262 | 7733.55 ± 6.0% | not timed | not timed | 5239.29 ± 0.7% | 42.44 ± 4.1% | not timed | not timed | 7988.60 ± 6.7% | | 0.97 | 1.48 | 182.21 |
| imported/leipzig/word-ending-nn | 262 | 618.79 ± 1.1% | not timed | not timed | 593.44 ± 0.8% | 33.46 ± 0.2% | not timed | not timed | 617.82 ± 0.7% | | 1.00 | 1.04 | 18.49 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11438.43 ± 1.6% | not timed | not timed | 4663.79 ± 0.7% | 14.33 ± 0.2% | not timed | not timed | 11485.54 ± 1.6% | | 1.00 | 2.45 | 798.03 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7260.72 ± 6.9% | not timed | not timed | 5102.98 ± 1.3% | 22.55 ± 4.9% | not timed | not timed | 7447.22 ± 4.5% | | 0.97 | 1.42 | 322.05 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4033.20 ± 4.0% | not timed | not timed | 508.20 ± 0.2% | 14.23 ± 0.1% | not timed | not timed | 3994.80 ± 5.8% | | 1.01 | 7.94 | 283.43 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 6824.71 ± 6.8% | not timed | not timed | 586.86 ± 0.9% | 14.64 ± 0.0% | not timed | not timed | 7016.66 ± 5.7% | | 0.97 | 11.63 | 466.13 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6667.66 ± 7.3% | not timed | not timed | 586.19 ± 1.0% | 12.28 ± 0.3% | not timed | not timed | 6752.95 ± 6.3% | | 0.99 | 11.37 | 542.79 |
| imported/leipzig/tom-river | 2 | 6078.46 ± 57.3% | not timed | not timed | 4762.93 ± 45.8% | 41.39 ± 0.1% | not timed | not timed | 6195.84 ± 5.5% | | 0.98 | 1.28 | 146.84 |
| imported/leipzig/ing | 78424 | 603.28 ± 1.8% | not timed | not timed | 549.09 ± 0.2% | 35.51 ± 4.0% | not timed | not timed | 605.12 ± 0.8% | | 1.00 | 1.10 | 16.99 |
| imported/leipzig/ing-whitespace | 55248 | 1977.75 ± 1.5% | not timed | not timed | 2226.71 ± 0.6% | 27.03 ± 2.6% | not timed | not timed | 1975.53 ± 1.4% | | 1.00 | 0.89 | 73.16 |
| imported/leipzig/awyer-inn | 209 | 6017.27 ± 47.6% | not timed | not timed | 4001.15 ± 45.2% | 29.97 ± 0.1% | not timed | not timed | 6081.14 ± 3.1% | | 0.99 | 1.50 | 200.77 |
| imported/leipzig/quotes-bounded | 8886 | 2499.90 ± 1.6% | not timed | not timed | 3021.80 ± 2.5% | 48.91 ± 0.1% | not timed | not timed | 2511.31 ± 1.9% | | 1.00 | 0.83 | 51.11 |
| imported/leipzig/non-ascii-alternate | 2 | 11769.79 ± 5.9% | not timed | not timed | 5265.93 ± 0.4% | 67.35 ± 0.1% | not timed | not timed | 12098.81 ± 4.3% | | 0.97 | 2.24 | 174.75 |
| imported/leipzig/math-symbols | 69 | 2701.79 ± 3.8% | not timed | not timed | 587.15 ± 0.7% | 45.47 ± 0.2% | not timed | not timed | 2710.56 ± 4.7% | | 1.00 | 4.60 | 59.42 |
| imported/leipzig/bounded-strings-ending-z | 0 | 616.80 ± 0.7% | not timed | not timed | 596.53 ± 0.4% | 30.84 ± 0.0% | not timed | not timed | 616.26 ± 1.0% | | 1.00 | 1.03 | 20.00 |
| imported/lh3lh3-reb/uri | 17549 | 1198.92 ± 0.2% | not timed | not timed | 1200.46 ± 0.2% | 35.40 ± 2.7% | not timed | not timed | 1199.28 ± 0.3% | | 1.00 | 1.00 | 33.87 |
| imported/lh3lh3-reb/email | 15057 | 1597.78 ± 0.3% | not timed | not timed | 1247.23 ± 0.1% | 39.30 ± 2.9% | not timed | not timed | 1600.56 ± 0.5% | | 1.00 | 1.28 | 40.65 |
| imported/lh3lh3-reb/date | 668 | 1314.21 ± 0.5% | not timed | not timed | 1106.25 ± 0.2% | 59.76 ± 4.4% | not timed | not timed | 1315.81 ± 0.3% | | 1.00 | 1.19 | 21.99 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 763.55 ± 0.3% | not timed | not timed | 439.82 ± 0.6% | 19.86 ± 1.5% | not timed | not timed | 762.46 ± 0.2% | | 1.00 | 1.74 | 38.45 |
| imported/mariomka/email | 92 | 31267.73 ± 13.6% | not timed | not timed | 33104.65 ± 0.9% | 42.31 ± 0.4% | not timed | not timed | 31392.59 ± 7.0% | | 1.00 | 0.94 | 738.97 |
| imported/mariomka/uri | 5301 | 6166.48 ± 1.6% | not timed | not timed | 6397.78 ± 28.0% | 42.60 ± 0.4% | not timed | not timed | 6208.89 ± 36.6% | | 0.99 | 0.96 | 144.77 |
| imported/mariomka/ip | 5 | 2885.69 ± 3.5% | not timed | not timed | 3054.05 ± 0.4% | 27.76 ± 0.8% | not timed | not timed | 2881.70 ± 5.1% | | 1.00 | 0.94 | 103.97 |
| imported/rsc/no-exponential | 0 | 829.19 ± 0.2% | not timed | not timed | 377.36 ± 0.1% | 28.98 ± 0.3% | not timed | not timed | 828.10 ± 0.1% | | 1.00 | 2.20 | 28.61 |
| imported/rsc/literal | 1 | 3128.24 ± 7.6% | not timed | not timed | 1814.19 ± 0.2% | 258.90 ± 13.3% | not timed | not timed | 3145.37 ± 3.9% | | 0.99 | 1.72 | 12.08 |
| imported/rsc/not-literal | 2 | 1176.86 ± 3.3% | not timed | not timed | 953.70 ± 0.3% | 58.86 ± 9.1% | not timed | not timed | 1177.41 ± 1.7% | | 1.00 | 1.23 | 19.99 |
| imported/rsc/match-class | 1 | 2290.11 ± 0.2% | not timed | not timed | 2110.23 ± 0.3% | 75.92 ± 18.7% | not timed | not timed | 2312.57 ± 1.7% | | 0.99 | 1.09 | 30.17 |
| imported/rsc/match-class-in-range | 1 | 2298.40 ± 0.3% | not timed | not timed | 2782.89 ± 0.2% | 77.85 ± 8.7% | not timed | not timed | 2323.34 ± 1.4% | | 0.99 | 0.83 | 29.52 |
| imported/rsc/match-class-unicode | 1 | 596.88 ± 0.4% | not timed | not timed | 512.13 ± 0.4% | 86.48 ± 0.2% | not timed | not timed | 596.55 ± 0.6% | | 1.00 | 1.17 | 6.90 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1871.49 ± 0.3% | not timed | not timed | 1027.68 ± 0.1% | 306.43 ± 0.3% | not timed | not timed | 1862.25 ± 0.2% | | 1.00 | 1.82 | 6.11 |
| imported/rsc/anchored-literal-long-non-match | 0 | 28078.95 ± 0.1% | not timed | not timed | 15489.49 ± 0.1% | 4595.53 ± 0.3% | not timed | not timed | 28050.16 ± 0.1% | | 1.00 | 1.81 | 6.11 |
| imported/rsc/anchored-literal-short-match | 4 | 943.86 ± 8.7% | not timed | not timed | 514.80 ± 0.1% | 108.23 ± 11.3% | not timed | not timed | 937.09 ± 8.1% | | 1.01 | 1.83 | 8.72 |
| imported/rsc/anchored-literal-long-match | 4 | 14022.05 ± 1.3% | not timed | not timed | 7658.48 ± 0.1% | 1571.88 ± 1.4% | not timed | not timed | 14360.44 ± 1.6% | | 0.98 | 1.83 | 8.92 |
| imported/rsc/one-pass-short | 17 | 529.87 ± 1.6% | not timed | not timed | 234.56 ± 0.1% | 41.11 ± 16.2% | not timed | not timed | 533.86 ± 7.7% | | 0.99 | 2.26 | 12.89 |
| imported/rsc/one-pass-short-not | 17 | 308.86 ± 8.6% | not timed | not timed | 252.03 ± 0.4% | 39.83 ± 14.6% | not timed | not timed | 311.91 ± 1.6% | | 0.99 | 1.23 | 7.76 |
| imported/rsc/one-pass-long-prefix | 26 | 485.86 ± 2.4% | not timed | not timed | 289.93 ± 0.1% | 123.73 ± 11.0% | not timed | not timed | 490.58 ± 0.2% | | 0.99 | 1.68 | 3.93 |
| imported/rsc/one-pass-long-prefix-not | 26 | 479.05 ± 7.7% | not timed | not timed | 292.16 ± 0.0% | 84.16 ± 13.2% | not timed | not timed | 481.30 ± 1.0% | | 1.00 | 1.64 | 5.69 |
| imported/rsc/long-needle1 | 31 | 24566.36 ± 0.1% | not timed | not timed | 20299.36 ± 0.1% | 5.12 ± 0.3% | not timed | not timed | 24567.28 ± 0.1% | | 1.00 | 1.21 | 4800.34 |
| imported/rsc/long-needle2 | 31 | 24572.74 ± 0.1% | not timed | not timed | 297.68 ± 0.2% | 5.12 ± 0.3% | not timed | not timed | 24566.23 ± 0.1% | | 1.00 | 82.55 | 4802.31 |
| imported/rsc/easy0-32 | 26 | 1838.07 ± 1.8% | not timed | not timed | 1834.23 ± 0.2% | 181.97 ± 11.7% | not timed | not timed | 1836.43 ± 1.8% | | 1.00 | 1.00 | 10.10 |
| imported/rsc/easy0-1k | 26 | 16058.16 ± 1.9% | not timed | not timed | 13655.55 ± 0.1% | 2680.98 ± 13.4% | not timed | not timed | 16102.39 ± 2.3% | | 1.00 | 1.18 | 5.99 |
| imported/rsc/easy0-32k | 26 | 24344.70 ± 0.0% | not timed | not timed | 20107.06 ± 0.0% | 21900.16 ± 32.6% | not timed | not timed | 24340.27 ± 1.5% | | 1.00 | 1.21 | 1.11 |
| imported/rsc/easy0-1mb | 26 | 24735.06 ± 0.1% | not timed | not timed | 20410.31 ± 0.3% | 39487.36 ± 0.1% | not timed | not timed | 24734.41 ± 0.1% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 768.88 ± 1.4% | not timed | not timed | 593.09 ± 0.1% | 172.92 ± 13.2% | not timed | not timed | 899.55 ± 3.9% | | 0.85 | 1.30 | 4.45 |
| imported/rsc/easy1-1k | 19 | 18363.23 ± 0.3% | not timed | not timed | 14249.45 ± 0.1% | 2953.00 ± 19.8% | not timed | not timed | 18377.50 ± 2.1% | | 1.00 | 1.29 | 6.22 |
| imported/rsc/easy1-32k | 19 | 574674.25 ± 0.2% | not timed | not timed | 448966.85 ± 0.1% | 23325.78 ± 32.8% | not timed | not timed | 571060.16 ± 2.5% | | 1.01 | 1.28 | 24.64 |
| imported/rsc/easy1-1mb | 19 | 18473357.42 ± 0.1% | not timed | not timed | 14289768.40 ± 0.1% | 39603.89 ± 0.1% | not timed | not timed | 18443727.75 ± 0.1% | | 1.00 | 1.29 | 466.45 |
| imported/rsc/medium-32 | 27 | 813.69 ± 4.9% | not timed | not timed | 674.72 ± 0.1% | 91.59 ± 8.5% | not timed | not timed | 813.30 ± 1.0% | | 1.00 | 1.21 | 8.88 |
| imported/rsc/medium-1k | 27 | 14540.49 ± 0.4% | not timed | not timed | 12042.41 ± 0.1% | 92.05 ± 0.1% | not timed | not timed | 14526.24 ± 0.4% | | 1.00 | 1.21 | 157.96 |
| imported/rsc/medium-32k | 27 | 452702.54 ± 0.3% | not timed | not timed | 373552.94 ± 0.1% | 64.22 ± 0.1% | not timed | not timed | 452661.72 ± 0.5% | | 1.00 | 1.21 | 7048.88 |
| imported/rsc/medium-1mb | 27 | 14490687.30 ± 0.4% | not timed | not timed | 12076430.51 ± 0.1% | 64.36 ± 2.6% | not timed | not timed | 14528777.98 ± 0.2% | | 1.00 | 1.20 | 225144.23 |
| imported/rsc/hard-32 | 58 | 437.82 ± 0.1% | not timed | not timed | 406.96 ± 0.2% | 63.40 ± 8.8% | not timed | not timed | 434.49 ± 1.9% | | 1.01 | 1.08 | 6.91 |
| imported/rsc/hard-1k | 27 | 14123.31 ± 0.6% | not timed | not timed | 12199.76 ± 0.1% | 52.09 ± 0.2% | not timed | not timed | 14022.27 ± 0.6% | | 1.01 | 1.16 | 271.12 |
| imported/rsc/hard-32k | 27 | 439181.87 ± 0.3% | not timed | not timed | 378100.73 ± 0.3% | 39.17 ± 0.1% | not timed | not timed | 437991.43 ± 0.6% | | 1.00 | 1.16 | 11211.37 |
| imported/rsc/hard-1mb | 51 | 8712164.81 ± 0.2% | not timed | not timed | 8056676.02 ± 0.0% | 39.27 ± 0.1% | not timed | not timed | 8546685.06 ± 0.1% | | 1.02 | 1.08 | 221828.32 |
| imported/rsc/reallyhard0-32 | 58 | 296.03 ± 0.4% | not timed | not timed | 255.62 ± 0.2% | 63.33 ± 10.8% | not timed | not timed | 295.60 ± 2.5% | | 1.00 | 1.16 | 4.67 |
| imported/rsc/reallyhard0-1k | 27 | 612.49 ± 0.3% | not timed | not timed | 571.40 ± 0.3% | 52.32 ± 0.2% | not timed | not timed | 607.12 ± 0.2% | | 1.01 | 1.07 | 11.71 |
| imported/rsc/reallyhard0-32k | 27 | 626.07 ± 0.2% | not timed | not timed | 594.20 ± 0.1% | 39.23 ± 0.0% | not timed | not timed | 620.21 ± 0.2% | | 1.01 | 1.05 | 15.96 |
| imported/rsc/reallyhard0-1mb | 51 | 624.68 ± 0.1% | not timed | not timed | 598.56 ± 0.6% | 39.22 ± 0.2% | not timed | not timed | 614.30 ± 0.1% | | 1.02 | 1.04 | 15.93 |
| imported/rsc/reallyreallyhard0-32 | 47 | 333.89 ± 5.1% | not timed | not timed | 218.55 ± 0.1% | 80.16 ± 8.7% | not timed | not timed | 337.67 ± 3.7% | | 0.99 | 1.53 | 4.17 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8053.77 ± 0.2% | not timed | not timed | 6806.71 ± 0.1% | 44.15 ± 0.2% | not timed | not timed | 8055.35 ± 0.1% | | 1.00 | 1.18 | 182.44 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23226.08 ± 0.0% | not timed | not timed | 19213.89 ± 0.0% | 33.23 ± 0.2% | not timed | not timed | 23232.27 ± 0.0% | | 1.00 | 1.21 | 698.97 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24656.66 ± 0.1% | not timed | not timed | 20327.39 ± 0.1% | 33.30 ± 0.1% | not timed | not timed | 24662.92 ± 0.1% | | 1.00 | 1.21 | 740.47 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 323.66 ± 5.0% | not timed | not timed | 242.73 ± 2.2% | 79.51 ± 7.2% | not timed | not timed | 325.31 ± 2.5% | | 0.99 | 1.33 | 4.07 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6926.72 ± 0.0% | not timed | not timed | 7325.27 ± 0.0% | 44.49 ± 0.1% | not timed | not timed | 6938.01 ± 0.1% | | 1.00 | 0.95 | 155.70 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22877.42 ± 0.0% | not timed | not timed | 18943.62 ± 0.3% | 33.27 ± 0.2% | not timed | not timed | 22882.65 ± 0.0% | | 1.00 | 1.21 | 687.64 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24619.93 ± 0.1% | not timed | not timed | 20322.56 ± 0.1% | 33.32 ± 0.1% | not timed | not timed | 24619.26 ± 0.1% | | 1.00 | 1.21 | 738.96 |
| imported/sherlock/name-sherlock | 776 | 22308.02 ± 2.6% | not timed | not timed | 19059.33 ± 0.2% | 11347.39 ± 31.1% | not timed | not timed | 22321.67 ± 2.9% | | 1.00 | 1.17 | 1.97 |
| imported/sherlock/name-holmes | 2766 | 16493.15 ± 0.2% | not timed | not timed | 16528.19 ± 0.3% | 4041.54 ± 3.6% | not timed | not timed | 16487.57 ± 0.2% | | 1.00 | 1.00 | 4.08 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22486.85 ± 1.5% | not timed | not timed | 19175.49 ± 0.3% | 8942.37 ± 18.9% | not timed | not timed | 22501.33 ± 1.3% | | 1.00 | 1.17 | 2.51 |
| imported/sherlock/name-sherlock-casei | 816 | 15188.52 ± 0.1% | not timed | not timed | 3866.25 ± 0.1% | 42.10 ± 0.1% | not timed | not timed | 15190.58 ± 0.1% | | 1.00 | 3.93 | 360.81 |
| imported/sherlock/name-holmes-casei | 2802 | 10742.96 ± 0.1% | not timed | not timed | 3300.97 ± 0.0% | 52.90 ± 0.3% | not timed | not timed | 10747.04 ± 0.0% | | 1.00 | 3.25 | 203.08 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12935.47 ± 0.1% | not timed | not timed | 3823.50 ± 0.1% | 41.99 ± 0.2% | not timed | not timed | 12938.42 ± 0.1% | | 1.00 | 3.38 | 308.03 |
| imported/sherlock/name-whitespace | 1461 | 18043.52 ± 6.8% | not timed | not timed | 15964.03 ± 0.1% | 9629.97 ± 28.0% | not timed | not timed | 18072.63 ± 1.8% | | 1.00 | 1.13 | 1.87 |
| imported/sherlock/name-alt1 | 1142 | 11462.14 ± 0.5% | not timed | not timed | 19787.23 ± 0.1% | 5673.43 ± 20.1% | not timed | not timed | 11471.45 ± 2.6% | | 1.00 | 0.58 | 2.02 |
| imported/sherlock/name-alt2 | 3542 | 9724.58 ± 0.1% | not timed | not timed | 3699.88 ± 0.2% | 43.02 ± 4.3% | not timed | not timed | 9728.87 ± 0.0% | | 1.00 | 2.63 | 226.06 |
| imported/sherlock/name-alt3 | 4507 | 6506.28 ± 0.3% | not timed | not timed | 3609.22 ± 0.5% | 13.44 ± 2.9% | not timed | not timed | 6511.35 ± 0.2% | | 1.00 | 1.80 | 484.23 |
| imported/sherlock/name-alt3-casei | 4593 | 2089.59 ± 13.8% | not timed | not timed | 333.85 ± 0.8% | 8.55 ± 2.7% | not timed | not timed | 2087.72 ± 5.5% | | 1.00 | 6.26 | 244.36 |
| imported/sherlock/name-alt4 | 3686 | 7320.61 ± 0.2% | not timed | not timed | 3935.10 ± 0.2% | 42.38 ± 6.0% | not timed | not timed | 7331.78 ± 0.1% | | 1.00 | 1.86 | 172.75 |
| imported/sherlock/name-alt4-casei | 4254 | 4090.95 ± 3.5% | not timed | not timed | 2876.95 ± 0.3% | 25.27 ± 0.1% | not timed | not timed | 4111.84 ± 2.4% | | 0.99 | 1.42 | 161.91 |
| imported/sherlock/name-alt5 | 4028 | 6824.21 ± 0.1% | not timed | not timed | 3667.25 ± 0.2% | 28.20 ± 5.7% | not timed | not timed | 6825.20 ± 0.1% | | 1.00 | 1.86 | 241.97 |
| imported/sherlock/name-alt5-casei | 4104 | 5024.79 ± 1.7% | not timed | not timed | 2409.88 ± 0.4% | 18.32 ± 0.1% | not timed | not timed | 5031.56 ± 0.7% | | 1.00 | 2.09 | 274.22 |
| imported/sherlock/no-match-uncommon | 0 | 24724.84 ± 0.1% | not timed | not timed | 20400.26 ± 0.1% | 36088.77 ± 0.2% | not timed | not timed | 24732.39 ± 0.1% | | 1.00 | 1.21 | 0.69 |
| imported/sherlock/no-match-common | 0 | 23279.78 ± 0.2% | not timed | not timed | 20399.56 ± 0.0% | 1210.26 ± 1.5% | not timed | not timed | 23265.99 ± 0.3% | | 1.00 | 1.14 | 19.24 |
| imported/sherlock/no-match-really-common | 0 | 18789.79 ± 0.1% | not timed | not timed | 19788.09 ± 2.1% | 1202.99 ± 1.6% | not timed | not timed | 18797.82 ± 0.0% | | 1.00 | 0.95 | 15.62 |
| imported/sherlock/the-lower | 21654 | 2349.72 ± 5.8% | not timed | not timed | 2958.75 ± 3.9% | 277.48 ± 14.9% | not timed | not timed | 2342.38 ± 4.8% | | 1.00 | 0.79 | 8.47 |
| imported/sherlock/the-upper | 2223 | 13757.66 ± 0.6% | not timed | not timed | 15325.94 ± 2.3% | 3098.49 ± 14.4% | not timed | not timed | 13749.30 ± 1.3% | | 1.00 | 0.90 | 4.44 |
| imported/sherlock/the-casei | 23961 | 2057.26 ± 3.3% | not timed | not timed | 1375.23 ± 0.2% | 48.42 ± 38.8% | not timed | not timed | 2054.93 ± 3.9% | | 1.00 | 1.50 | 42.48 |
| imported/sherlock/everything-greedy | 581881 | 313.86 ± 0.8% | not timed | not timed | 190.48 ± 0.0% | 33.78 ± 24.7% | not timed | not timed | 313.67 ± 0.5% | | 1.00 | 1.65 | 9.29 |
| imported/sherlock/everything-greedy-nl | 594933 | 508.71 ± 0.1% | not timed | not timed | 242.47 ± 0.2% | 42.61 ± 5.7% | not timed | not timed | 508.50 ± 0.2% | | 1.00 | 2.10 | 11.94 |
| imported/sherlock/letters | 447175 | 67.07 ± 0.7% | not timed | not timed | 36.38 ± 0.3% | 8.16 ± 20.4% | not timed | not timed | 66.82 ± 1.5% | | 1.00 | 1.84 | 8.22 |
| imported/sherlock/letters-upper | 14180 | 472.88 ± 1.9% | not timed | not timed | 366.49 ± 0.5% | 36.37 ± 26.0% | not timed | not timed | 477.09 ± 0.9% | | 0.99 | 1.29 | 13.00 |
| imported/sherlock/letters-lower | 432995 | 67.69 ± 1.9% | not timed | not timed | 37.72 ± 0.3% | 6.94 ± 45.0% | not timed | not timed | 68.13 ± 0.7% | | 0.99 | 1.79 | 9.75 |
| imported/sherlock/words | 447639 | 110.31 ± 0.6% | not timed | not timed | 88.48 ± 0.1% | 17.56 ± 4.3% | not timed | not timed | 111.11 ± 0.6% | | 0.99 | 1.25 | 6.28 |
| imported/sherlock/before-holmes | 4073 | 11977.68 ± 0.2% | not timed | not timed | 10771.24 ± 0.1% | 30.98 ± 0.3% | not timed | not timed | 11989.73 ± 0.1% | | 1.00 | 1.11 | 386.66 |
| imported/sherlock/before-after-holmes | 2593 | 12043.78 ± 0.2% | not timed | not timed | 11849.25 ± 0.4% | 31.01 ± 0.5% | not timed | not timed | 12061.65 ± 0.1% | | 1.00 | 1.02 | 388.34 |
| imported/sherlock/holmes-cochar-watson | 150 | 5927.85 ± 0.3% | not timed | not timed | 3492.84 ± 0.2% | 40.67 ± 3.9% | not timed | not timed | 5962.60 ± 0.3% | | 0.99 | 1.70 | 145.75 |
| imported/sherlock/holmes-coword-watson | 14309 | 1145.76 ± 0.1% | not timed | not timed | 1113.03 ± 0.4% | 9.06 ± 0.8% | not timed | not timed | 1154.32 ± 0.1% | | 0.99 | 1.03 | 126.43 |
| imported/sherlock/quotes | 14437 | 1777.91 ± 3.9% | not timed | not timed | 1895.40 ± 0.9% | 45.11 ± 0.3% | not timed | not timed | 1768.01 ± 2.0% | | 1.01 | 0.94 | 39.41 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20221.60 ± 0.2% | not timed | not timed | 17330.33 ± 0.1% | 49.96 ± 0.2% | not timed | not timed | 20202.68 ± 0.1% | | 1.00 | 1.17 | 404.74 |
| imported/sherlock/word-ending-n | 35297 | 506.27 ± 4.1% | not timed | not timed | 405.76 ± 1.1% | 31.90 ± 16.7% | not timed | not timed | 495.79 ± 4.0% | | 1.02 | 1.25 | 15.87 |
| imported/sherlock/repeated-class-negation | 2130 | 15803.02 ± 0.2% | not timed | not timed | 14007.05 ± 0.2% | 14.18 ± 0.2% | not timed | not timed | 15811.80 ± 0.1% | | 1.00 | 1.13 | 1114.19 |
| imported/sherlock/ing-suffix | 20547 | 581.02 ± 1.2% | not timed | not timed | 506.73 ± 0.8% | 36.42 ± 34.5% | not timed | not timed | 579.57 ± 1.9% | | 1.00 | 1.15 | 15.95 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1905.03 ± 2.8% | not timed | not timed | 3174.52 ± 0.4% | 27.04 ± 1.6% | not timed | not timed | 1916.43 ± 2.9% | | 0.99 | 0.60 | 70.46 |
| opt/accelerate/whole-line | 239963 | 533.72 ± 0.4% | not timed | not timed | 404.83 ± 0.2% | 103.45 ± 13.6% | not timed | not timed | 534.16 ± 0.5% | | 1.00 | 1.32 | 5.16 |
| opt/accelerate/non-dna | 16745 | 424.79 ± 0.5% | not timed | not timed | 407.85 ± 0.1% | 39.71 ± 25.9% | not timed | not timed | 426.06 ± 0.3% | | 1.00 | 1.04 | 10.70 |
| opt/backtrack/words-english | 40536 | 188.26 ± 0.5% | not timed | not timed | 118.22 ± 0.1% | 26.89 ± 8.1% | not timed | not timed | 187.84 ± 6.3% | | 1.00 | 1.59 | 7.00 |
| opt/fixed-length/too-small-ascii | 0 | 1589.14 ± 12.2% | not timed | not timed | 668.53 ± 0.6% | 98.41 ± 0.5% | not timed | not timed | 1580.50 ± 12.0% | | 1.01 | 2.38 | 16.15 |
| opt/fixed-length/too-big-ascii | 0 | 13693.20 ± 3.9% | not timed | not timed | 5950.61 ± 0.5% | 167.34 ± 0.3% | not timed | not timed | 13776.73 ± 3.5% | | 0.99 | 2.30 | 81.83 |
| opt/fixed-length/go33484-1 | 0 | 2654792.17 ± 3.1% | not timed | not timed | 1138935.50 ± 0.6% | 83078.63 ± 0.5% | not timed | not timed | 2655287.58 ± 3.4% | | 1.00 | 2.33 | 31.96 |
| opt/fixed-length/go33484-2 | 0 | 2653310.87 ± 2.3% | not timed | not timed | 1146089.36 ± 0.5% | 39502.02 ± 0.4% | not timed | not timed | 2652845.57 ± 0.7% | | 1.00 | 2.32 | 67.17 |
| opt/fixed-length/go33484-3 | 0 | 265120.12 ± 6.1% | not timed | not timed | 113412.56 ± 0.5% | 978.40 ± 0.5% | not timed | not timed | 265215.11 ± 0.6% | | 1.00 | 2.34 | 270.97 |
| opt/literal-alt/one-pattern | 1 | 641.89 ± 1.7% | not timed | not timed | 566.18 ± 0.1% | 0.57 ± 0.2% | not timed | not timed | 640.79 ± 1.9% | | 1.00 | 1.13 | 1118.60 |
| opt/onepass/fn-predicate | 916 | 478.56 ± 0.5% | not timed | not timed | 386.97 ± 0.2% | 247.36 ± 17.6% | not timed | not timed | 478.97 ± 0.9% | | 1.00 | 1.24 | 1.93 |
| opt/onepass/first-three-words-english | 35128 | 255.68 ± 2.0% | not timed | not timed | 244.60 ± 0.2% | 100.89 ± 11.3% | not timed | not timed | 256.32 ± 1.1% | | 1.00 | 1.05 | 2.53 |
| opt/prefilter/literal-english | 1 | 23807.26 ± 0.2% | not timed | not timed | 20379.48 ± 0.2% | 17526.03 ± 6.8% | not timed | not timed | 23827.70 ± 2.1% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 13997.71 ± 0.1% | not timed | not timed | 4081.42 ± 0.1% | 41.83 ± 0.1% | not timed | not timed | 13997.03 ± 0.1% | | 1.00 | 3.43 | 334.64 |
| opt/prefilter/literal-russian | 1 | 24688.95 ± 0.0% | not timed | not timed | 20390.17 ± 0.1% | 3169.56 ± 0.0% | not timed | not timed | 24687.96 ± 0.0% | | 1.00 | 1.21 | 7.79 |
| opt/prefilter/literal-casei-russian | 1 | 8139.33 ± 0.1% | not timed | not timed | 3806.71 ± 0.1% | 42.67 ± 0.4% | not timed | not timed | 8138.59 ± 0.0% | | 1.00 | 2.14 | 190.75 |
| opt/prefilter/rust-functions | 948 | 6898.19 ± 0.7% | not timed | not timed | 10140.47 ± 0.6% | 2128.25 ± 0.5% | not timed | not timed | 6912.27 ± 1.2% | | 1.00 | 0.68 | 3.24 |
| opt/reverse-anchored/word-end | 1 | 39379153.76 ± 0.5% | not timed | not timed | 23714046.18 ± 0.3% | 67.20 ± 2.7% | not timed | not timed | 39609283.74 ± 0.7% | | 0.99 | 1.66 | 586004.78 |
| opt/reverse-inner/holmes | 2593 | 12037.06 ± 0.1% | not timed | not timed | 11865.52 ± 0.0% | 31.04 ± 0.5% | not timed | not timed | 12064.46 ± 0.1% | | 1.00 | 1.01 | 387.77 |
| opt/reverse-inner/email | 47 | 44607.68 ± 1.2% | not timed | not timed | 43706.56 ± 0.5% | 41.53 ± 0.1% | not timed | not timed | 44923.65 ± 1.1% | | 0.99 | 1.02 | 1074.00 |
| opt/reverse-inner/factored-prefix | 3542 | 613.28 ± 0.5% | not timed | not timed | 574.50 ± 0.6% | 16.75 ± 0.2% | not timed | not timed | 613.74 ± 0.2% | | 1.00 | 1.07 | 36.61 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31332.57 ± 0.5% | not timed | not timed | 594.88 ± 0.7% | 97.22 ± 0.2% | not timed | not timed | 31320.94 ± 0.3% | | 1.00 | 52.67 | 322.28 |
| opt/reverse-inner/no-quadratic-forward | 0 | 694.46 ± 1.8% | not timed | not timed | 275.55 ± 0.6% | 31.13 ± 0.1% | not timed | not timed | 705.94 ± 1.9% | | 0.98 | 2.52 | 22.30 |
| opt/reverse-suffix/holmes | 4073 | 11973.04 ± 0.1% | not timed | not timed | 10768.51 ± 0.0% | 31.18 ± 0.3% | not timed | not timed | 11988.23 ± 0.1% | | 1.00 | 1.11 | 383.96 |
| opt/reverse-suffix/no-quadratic | 0 | 31319.77 ± 0.3% | not timed | not timed | 591.23 ± 1.5% | 97.81 ± 0.2% | not timed | not timed | 31364.06 ± 0.4% | | 1.00 | 52.97 | 320.20 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 214.19 ± 4.4% | not timed | not timed | 201.50 ± 0.1% | 17.11 ± 44.5% | not timed | not timed | 214.78 ± 2.3% | | 1.00 | 1.06 | 12.52 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 213.10 ± 1.9% | not timed | not timed | 202.39 ± 0.2% | 17.51 ± 18.2% | not timed | not timed | 212.41 ± 1.4% | | 1.00 | 1.05 | 12.17 |
| reported/i1095-word-repetition/unicode-search | 512 | 254.56 ± 26.0% | not timed | not timed | 0.75 ± 1.8% | 141.11 ± 0.4% | not timed | not timed | 255.82 ± 24.6% | | 1.00 | 338.41 | 1.80 |
| reported/i1095-word-repetition/ascii-search | 256 | 319.30 ± 2.7% | not timed | not timed | 291.17 ± 0.2% | 133.16 ± 7.6% | not timed | not timed | 313.88 ± 0.3% | | 1.02 | 1.10 | 2.40 |
| reported/i13-subset-regex/original-ascii | 4094 | 11473.72 ± 1.7% | not timed | not timed | 4667.94 ± 1.0% | 14.31 ± 0.2% | not timed | not timed | 11561.58 ± 1.7% | | 0.99 | 2.46 | 801.99 |
| reported/i13-subset-regex/original-unicode | 4094 | 11424.04 ± 1.9% | not timed | not timed | 323.41 ± 2.6% | 14.26 ± 0.2% | not timed | not timed | 11365.19 ± 2.4% | | 1.01 | 35.32 | 800.90 |
| reported/i13-subset-regex/big-ascii | 1955 | 10822.49 ± 3.7% | not timed | not timed | 88.27 ± 3.8% | 12.30 ± 0.1% | not timed | not timed | 10828.64 ± 1.7% | | 1.00 | 122.61 | 879.70 |
| reported/i13-subset-regex/big-unicode | 1955 | 10869.70 ± 0.5% | not timed | not timed | 15.77 ± 55.0% | 12.31 ± 0.2% | not timed | not timed | 10881.63 ± 2.0% | | 1.00 | 689.15 | 882.68 |
| reported/i13-subset-regex/huge-ascii | 55 | 10231.19 ± 148.7% | not timed | not timed | 15.04 ± 0.1% | 11.25 ± 0.2% | not timed | not timed | 10198.18 ± 71.4% | | 1.00 | 680.14 | 909.41 |
| reported/i13-subset-regex/huge-unicode | 55 | 10198.44 ± 1.4% | not timed | not timed | 15.13 ± 0.4% | 11.26 ± 0.1% | not timed | not timed | 10241.68 ± 1.0% | | 1.00 | 673.85 | 905.57 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.98 ± 0.1% | not timed | not timed | 15.33 ± 0.1% | 11.26 ± 1.3% | not timed | not timed | 7.98 ± 0.1% | | 1.00 | 0.52 | 0.71 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 8.00 ± 0.1% | not timed | not timed | 15.35 ± 0.3% | 11.27 ± 0.1% | not timed | not timed | 8.00 ± 0.0% | | 1.00 | 0.52 | 0.71 |
| reported/i787-keywords/ascii | 5674 | 578.86 ± 2.1% | not timed | not timed | 125.41 ± 0.3% | 8.98 ± 0.1% | not timed | not timed | 580.27 ± 1.6% | | 1.00 | 4.62 | 64.44 |
| reported/i787-keywords/opt-ascii | 5674 | 585.42 ± 3.3% | not timed | not timed | 300.85 ± 0.4% | 14.63 ± 33.2% | not timed | not timed | 582.84 ± 1.4% | | 1.00 | 1.95 | 40.02 |
| slow/quadratic-regex-1x | 100 | 8.32 ± 0.2% | not timed | not timed | 6.08 ± 0.1% | 0.06 ± 0.5% | not timed | not timed | 8.28 ± 0.5% | | 1.00 | 1.37 | 140.62 |
| slow/quadratic-regex-2x | 199 | 3.76 ± 0.3% | not timed | not timed | 3.05 ± 0.1% | 0.02 ± 0.8% | not timed | not timed | 3.76 ± 0.1% | | 1.00 | 1.23 | 245.84 |
| slow/quadratic-haystack-1x | 100 | 33.08 ± 1.7% | not timed | not timed | 12.33 ± 0.3% | 1.22 ± 8.7% | not timed | not timed | 33.11 ± 3.0% | | 1.00 | 2.68 | 27.13 |
| slow/quadratic-haystack-2x | 200 | 30.43 ± 3.0% | not timed | not timed | 6.15 ± 0.1% | 0.66 ± 6.2% | not timed | not timed | 30.09 ± 0.6% | | 1.01 | 4.94 | 46.42 |
| unicode/codepoints/any-one | 1112064 | 405.52 ± 0.9% | not timed | not timed | 259.38 ± 0.2% | 24.07 ± 1.8% | not timed | not timed | 404.64 ± 0.3% | | 1.00 | 1.56 | 16.85 |
| unicode/codepoints/any-all | 4382592 | 279.77 ± 0.4% | not timed | not timed | 260.91 ± 0.4% | 164.15 ± 0.3% | not timed | not timed | 279.35 ± 0.7% | | 1.00 | 1.07 | 1.70 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.68 ± 3.4% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 626.75 ± 0.4% | not timed | not timed | 596.87 ± 0.2% | 179.44 ± 1.7% | not timed | not timed | 625.92 ± 0.6% | | 1.00 | 1.05 | 3.49 |
| unicode/overlapping-words/ascii | 6156 | 63.82 ± 0.4% | not timed | not timed | 48.34 ± 0.1% | 5.27 ± 1.0% | not timed | not timed | 63.87 ± 0.3% | | 1.00 | 1.32 | 12.11 |
| unicode/overlapping-words/english | 6156 | 18.28 ± 0.2% | not timed | not timed | 4.85 ± 0.2% | 3.15 ± 0.5% | not timed | not timed | 16.37 ± 0.4% | | 1.12 | 3.77 | 5.80 |
| unicode/overlapping-words/russian | 5710 | 8.25 ± 7.7% | not timed | not timed | 4.48 ± 0.2% | 8.23 ± 11.3% | not timed | not timed | 7.48 ± 0.2% | | 1.10 | 1.84 | 1.00 |
| unicode/word/boundary-any-english | 450561 | 143.26 ± 1.1% | not timed | not timed | 86.68 ± 0.1% | 16.31 ± 15.9% | not timed | not timed | 143.46 ± 1.0% | | 1.00 | 1.65 | 8.78 |
| unicode/word/boundary-long-english | 3466 | 626.58 ± 0.4% | not timed | not timed | 582.29 ± 0.4% | 42.44 ± 0.3% | not timed | not timed | 625.48 ± 0.3% | | 1.00 | 1.08 | 14.76 |
| unicode/word/around-holmes-english | 27 | 22434.20 ± 0.2% | not timed | not timed | 20182.78 ± 0.1% | 28.88 ± 0.4% | not timed | not timed | 22445.41 ± 0.0% | | 1.00 | 1.11 | 776.78 |
| wild/bibleref/long | 874 | 592.73 ± 0.4% | not timed | not timed | 567.41 ± 0.3% | 9.30 ± 0.3% | not timed | not timed | 592.28 ± 0.3% | | 1.00 | 1.04 | 63.76 |
| wild/bibleref/short | 30 | 35.85 ± 7.4% | not timed | not timed | 36.18 ± 0.3% | 19.38 ± 4.9% | not timed | not timed | 36.32 ± 8.3% | | 0.99 | 0.99 | 1.85 |
| wild/bibleref/line | 874 | 555.28 ± 0.4% | not timed | not timed | 252.02 ± 0.1% | 11.12 ± 0.5% | not timed | not timed | 555.38 ± 0.4% | | 1.00 | 2.20 | 49.93 |
| wild/caddy/caddy | 6 | 573.03 ± 7.1% | not timed | not timed | 283.15 ± 1.4% | 83.29 ± 9.2% | not timed | not timed | 580.27 ± 1.4% | | 0.99 | 2.02 | 6.88 |
| wild/dot-star-capture/rust-src-tools | 6 | 1565.98 ± 0.6% | not timed | not timed | 385.88 ± 0.1% | 17.79 ± 0.3% | not timed | not timed | 1572.16 ± 1.1% | | 1.00 | 4.06 | 88.05 |
| wild/ruff/noqa | 84 | 546.04 ± 0.3% | not timed | not timed | 498.77 ± 0.4% | 22.69 ± 2.5% | not timed | not timed | 545.74 ± 0.2% | | 1.00 | 1.09 | 24.07 |
| wild/ruff/unnecessary-coding-comment | 16 | 1104.80 ± 0.5% | not timed | not timed | 749.91 ± 0.1% | 171.81 ± 11.8% | not timed | not timed | 1109.16 ± 0.8% | | 1.00 | 1.47 | 6.43 |
| wild/ruff/string-quote-prefix | 2972 | 1680.16 ± 1.1% | not timed | not timed | 437.95 ± 0.2% | 367.81 ± 26.5% | not timed | not timed | 1684.49 ± 1.3% | | 1.00 | 3.84 | 4.57 |
| wild/ruff/space-around-operator | 1224378 | 285.91 ± 2.1% | not timed | not timed | 230.87 ± 0.1% | 22.87 ± 1.6% | not timed | not timed | 286.15 ± 2.1% | | 1.00 | 1.24 | 12.50 |
| wild/ruff/shebang | 282 | 1184.36 ± 0.6% | not timed | not timed | 388.40 ± 0.1% | 144.72 ± 11.5% | not timed | not timed | 1183.16 ± 0.6% | | 1.00 | 3.05 | 8.18 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15869.69 ± 0.6% | not timed | not timed | 14498.63 ± 0.2% | 8446.82 ± 1.2% | not timed | not timed | 15889.86 ± 0.2% | | 1.00 | 1.09 | 1.88 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15241.21 ± 0.4% | not timed | not timed | 14053.32 ± 0.1% | 8071.55 ± 1.1% | not timed | not timed | 15256.36 ± 0.2% | | 1.00 | 1.08 | 1.89 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15427.70 ± 0.4% | not timed | not timed | 14330.10 ± 0.3% | 8188.34 ± 1.4% | not timed | not timed | 15489.91 ± 0.5% | | 1.00 | 1.08 | 1.88 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9773.61 ± 5.0% | not timed | not timed | 14330.43 ± 0.7% | 8187.63 ± 18.4% | not timed | not timed | 9784.27 ± 0.7% | | 1.00 | 0.68 | 1.19 |
| wild/url/search | 234965 | 486.48 ± 0.3% | not timed | not timed | 76.71 ± 0.2% | 3.02 ± 0.7% | not timed | not timed | 486.25 ± 0.4% | | 1.00 | 6.34 | 161.27 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 17.4% | not timed | not timed | 0.01 ± 1.3% | 0.01 ± 27.6% | not timed | not timed | 0.03 ± 3.3% | | 0.98 | 3.28 | 3.70 |
| dictionary/compile/english-15 | 1 | 0.41 ± 8.9% | not timed | not timed | 0.08 ± 1.3% | 0.13 ± 40.5% | not timed | not timed | 0.41 ± 8.9% | | 0.99 | 5.23 | 3.06 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.28 ± 5.9% | not timed | not timed | 0.02 ± 1.5% | 40.90 ± 4.3% | not timed | not timed | 0.28 ± 5.7% | | 0.98 | 12.99 | 0.0068 |
| reported/i1095-word-repetition/ascii-compile | 1 | 61.55 ± 2.1% | not timed | not timed | 12.57 ± 0.1% | 68.07 ± 15.6% | not timed | not timed | 62.12 ± 11.5% | | 0.99 | 4.90 | 0.90 |
| reported/i787-keywords/compile | 1 | 40.41 ± 14.3% | not timed | not timed | 2.59 ± 0.8% | 21.76 ± 28.0% | not timed | not timed | 40.49 ± 4.8% | | 1.00 | 15.58 | 1.86 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 398.21 ± 11.4% | not timed | not timed | 143.52 ± 0.5% | 682.84 ± 22.3% | not timed | not timed | 407.01 ± 0.8% | | 0.98 | 2.77 | 0.58 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 51.57 ± 3.5% | not timed | not timed | 4.86 ± 1.1% | 54.05 ± 9.1% | not timed | not timed | 52.97 ± 3.4% | | 0.97 | 10.62 | 0.95 |
| unicode/compile/one-letter | 53 | 8.08 ± 8.2% | not timed | not timed | 5.50 ± 0.3% | 77.92 ± 15.5% | not timed | not timed | 8.12 ± 3.5% | | 1.00 | 1.47 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.29 ± 15.3% | not timed | not timed | 0.11 ± 1.0% | 72.61 ± 30.7% | not timed | not timed | 1.32 ± 7.3% | | 0.98 | 11.45 | 0.0178 |
| unicode/compile/fifty-letters-ascii | 1 | 262.98 ± 3.8% | not timed | not timed | 59.74 ± 0.2% | 212.53 ± 20.5% | not timed | not timed | 265.41 ± 3.8% | | 0.99 | 4.40 | 1.24 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 411.07 ± 7.6% | not timed | not timed | 44.69 ± 1.5% | 778.78 ± 9.3% | not timed | not timed | 416.70 ± 4.3% | | 0.99 | 9.20 | 0.53 |
| unicode/compile/match-every-line-ascii | 4 | 707.40 ± 3.4% | not timed | not timed | 183.03 ± 0.2% | 779.58 ± 10.7% | not timed | not timed | 725.88 ± 14.2% | | 0.97 | 3.86 | 0.91 |
| unicode/compile/negated-class-matches-codepoint | 1 | 347.67 ± 2.2% | not timed | not timed | 46.88 ± 0.3% | 1468.27 ± 2.5% | not timed | not timed | 349.87 ± 2.6% | | 0.99 | 7.42 | 0.24 |
| wild/bibleref/compile | 3 | 7.13 ± 4.2% | not timed | not timed | 2.45 ± 0.4% | 37.06 ± 5.8% | not timed | not timed | 7.21 ± 2.9% | | 0.99 | 2.91 | 0.19 |
| wild/url/compile | 1 | 0.71 ± 17.7% | not timed | not timed | 0.16 ± 0.8% | 0.53 ± 24.9% | not timed | not timed | 0.71 ± 1.0% | | 1.00 | 4.51 | 1.35 |

