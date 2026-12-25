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
| literal: a word | 217 | 21729.51 ± 0.0% | 12555.65 ± 0.1% | 42.77 ± 0.1% | 19134.81 ± 0.1% | 12263.74 ± 0.9% | 21.33 ± 0.1% | 122.62 ± 0.1% | 21733.45 ± 0.1% | 1.73 | 1.00 | 1.14 | 1.77 |
| literal: a word that is not there | 0 | 24692.30 ± 0.1% | 11901.21 ± 0.3% | 42.97 ± 0.3% | 20382.41 ± 0.1% | 28784.75 ± 0.2% | 21.17 ± 0.0% | 117.75 ± 0.1% | 24692.99 ± 0.1% | 2.07 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7091.60 ± 1.2% | 2177.66 ± 1.5% | 20.32 ± 0.4% | 3843.75 ± 0.2% | 29.61 ± 3.2% | 6.25 ± 0.0% | 8.16 ± 4.0% | 7082.85 ± 0.6% | 3.26 | 1.00 | 1.84 | 239.53 |
| literal: a word in any case | 217 | 14228.09 ± 0.1% | 2355.43 ± 2.6% | 30.10 ± 0.1% | 3841.20 ± 0.1% | 56.08 ± 2.1% | refused | differs | 14234.31 ± 0.1% | 6.04 | 1.00 | 3.70 | 253.69 |
| literal: an href attribute | 33 | 19018.09 ± 0.4% | 625.55 ± 0.3% | 40.27 ± 0.2% | 18046.84 ± 0.8% | 2481.97 ± 4.4% | 16.08 ± 0.3% | 110.11 ± 0.2% | 19086.87 ± 0.2% | 30.40 | 1.00 | 1.05 | 7.66 |
| literal: a word, second text | 123 | 22702.46 ± 0.1% | 6798.63 ± 0.6% | 42.01 ± 0.3% | 18931.84 ± 0.1% | 9572.58 ± 5.0% | 24.17 ± 0.1% | 107.83 ± 0.1% | 22701.43 ± 0.1% | 3.34 | 1.00 | 1.20 | 2.37 |
| class: two capitalized words | 1331 | 1265.49 ± 1.9% | 622.58 ± 0.3% | 39.79 ± 0.1% | 566.44 ± 0.3% | 50.76 ± 19.8% | 17.91 ± 0.3% | 96.58 ± 0.2% | 1275.37 ± 1.2% | 2.03 | 0.99 | 2.23 | 24.93 |
| class: a word that ends in ing | 3399 | 593.21 ± 0.2% | 590.37 ± 0.2% | 27.17 ± 0.1% | 531.92 ± 0.2% | 36.72 ± 7.4% | 9.63 ± 0.1% | 27.76 ± 0.6% | 593.13 ± 0.4% | 1.00 | 1.00 | 1.12 | 16.15 |
| class: a word in capitals | 2332 | 1789.05 ± 0.7% | 621.33 ± 0.3% | 42.25 ± 0.2% | 557.69 ± 0.3% | 54.27 ± 3.8% | 20.30 ± 0.2% | 117.92 ± 0.5% | 1804.01 ± 1.4% | 2.88 | 0.99 | 3.21 | 32.97 |
| class: a number | 8288 | 3483.21 ± 0.5% | 839.32 ± 0.1% | 42.17 ± 0.1% | 1967.46 ± 0.1% | 52.45 ± 17.0% | 0.66 ± 0.2% | 82.87 ± 0.3% | 3487.17 ± 1.1% | 4.15 | 1.00 | 1.77 | 66.42 |
| class: two capitalized words, second text | 5359 | 542.55 ± 0.8% | 543.91 ± 0.3% | 35.76 ± 0.1% | 476.63 ± 0.5% | 44.37 ± 9.8% | 20.41 ± 0.1% | 89.31 ± 0.5% | 543.42 ± 1.3% | 1.00 | 1.00 | 1.14 | 12.23 |
| other: a word between two words | 6104 | 796.67 ± 0.3% | 625.80 ± 0.1% | 35.64 ± 0.3% | 784.37 ± 0.4% | 141.14 ± 11.5% | 13.79 ± 0.1% | 98.68 ± 0.2% | 797.56 ± 0.7% | 1.27 | 1.00 | 1.02 | 5.64 |
| other: a number before a unit, second text | 1481 | 7790.35 ± 0.5% | 1398.04 ± 0.7% | 40.27 ± 0.2% | 7518.41 ± 0.8% | 52.20 ± 1.6% | 21.63 ± 0.1% | 93.08 ± 0.1% | 7769.09 ± 0.6% | 5.57 | 1.00 | 1.04 | 149.25 |
| other: a heading's start tag | 110 | 16148.52 ± 0.1% | 747.16 ± 0.2% | 42.48 ± 0.2% | 1759.78 ± 0.1% | 1668.06 ± 5.9% | 19.63 ± 0.4% | 123.65 ± 0.1% | 16128.85 ± 0.2% | 21.61 | 1.00 | 9.18 | 9.68 |
| other: a whole word | 217 | 18863.71 ± 0.2% | 618.26 ± 0.1% | 41.17 ± 0.5% | 16205.03 ± 0.3% | 65.34 ± 0.4% | 17.91 ± 0.2% | 76.71 ± 0.2% | 18878.18 ± 0.2% | 30.51 | 1.00 | 1.16 | 288.72 |
| other: a line's first word, second text | 3716 | 3426.27 ± 6.4% | 619.11 ± 0.2% | 46.09 ± 0.3% | 2234.11 ± 0.9% | 83.98 ± 4.8% | refused | refused | 3459.48 ± 3.9% | 5.53 | 0.99 | 1.53 | 40.80 |
| other: fourteen octets before an x | 87 | 28776.79 ± 0.3% | 337.13 ± 0.1% | 10.74 ± 0.1% | 4423.71 ± 0.2% | 13.30 ± 0.3% | differs | 25.81 ± 0.2% | 28752.56 ± 0.3% | 85.36 | 1.00 | 6.51 | 2163.19 |
| other: a Greek word | 21815 | 542.28 ± 0.2% | 410.85 ± 0.1% | 53.90 ± 0.2% | 300.86 ± 0.1% | 54.39 ± 1.1% | differs | refused | 543.16 ± 0.4% | 1.32 | 1.00 | 1.80 | 9.97 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.70 ± 0.1% | 33.66 ± 0.3% | 1.34 ± 0.2% | 18.69 ± 0.2% | 3.45 ± 0.3% | differs | 5.71 ± 0.6% | 33.72 ± 0.2% | 1.00 | 1.00 | 1.80 | 9.78 |
| a UUID | 32895 | 28.36 ± 0.1% | 28.41 ± 0.1% | 1.12 ± 0.2% | 14.41 ± 0.2% | 3.54 ± 0.5% | 0.87 ± 0.6% | 4.66 ± 0.8% | 28.34 ± 0.2% | 1.00 | 1.00 | 1.97 | 8.02 |
| an IPv4 address | 33176 | 44.74 ± 0.2% | 44.84 ± 0.2% | 3.04 ± 0.1% | 28.33 ± 0.1% | 8.36 ± 0.1% | differs | 5.78 ± 0.5% | 44.75 ± 0.4% | 1.00 | 1.00 | 1.58 | 5.35 |
| a date and time | 32954 | 39.24 ± 0.2% | 39.32 ± 0.1% | 2.24 ± 0.1% | 20.55 ± 0.1% | 9.28 ± 0.2% | 1.56 ± 0.1% | 9.75 ± 0.7% | 39.29 ± 0.2% | 1.00 | 1.00 | 1.91 | 4.23 |
| a field path | 32606 | 37.67 ± 0.2% | 37.70 ± 0.2% | 1.53 ± 0.2% | 22.50 ± 0.1% | 4.30 ± 0.1% | differs | 3.82 ± 0.7% | 37.73 ± 0.4% | 1.00 | 1.00 | 1.67 | 8.76 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 13.77 ± 0.3% | 13.85 ± 0.1% | 13.87 ± 0.1% | 13.63 ± 0.1% | 6.59 ± 1.8% | 1.18 ± 0.2% | none | 13.88 ± 0.5% | 0.99 | 0.99 | 1.01 | 2.09 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 313.94 ± 0.9% | 314.22 ± 0.2% | 370.08 ± 0.1% | 111.03 ± 0.2% | 288.67 ± 1.0% | 597.59 ± 0.2% | 5198.83 ± 4.0% | 314.28 ± 0.2% | 1.00 | 1.00 | 2.83 | 1.09 |
| a UUID | 62 | 219.39 ± 0.4% | 219.28 ± 0.4% | 246.52 ± 0.1% | 55.81 ± 0.8% | 134.53 ± 0.9% | 233.03 ± 1.2% | 6258.46 ± 0.4% | 219.49 ± 0.5% | 1.00 | 1.00 | 3.93 | 1.63 |
| an IPv4 address | 29 | 535.52 ± 1.7% | 538.84 ± 0.5% | 729.59 ± 0.1% | 96.35 ± 0.9% | 180.86 ± 0.5% | 390.52 ± 0.5% | 10102.63 ± 0.4% | 538.35 ± 0.4% | 0.99 | 0.99 | 5.56 | 2.96 |
| a date and time | 56 | 339.93 ± 0.3% | 340.80 ± 0.6% | 409.67 ± 0.1% | 91.34 ± 0.4% | 189.14 ± 1.0% | 401.36 ± 0.3% | 7018.23 ± 0.7% | 341.09 ± 0.7% | 1.00 | 1.00 | 3.72 | 1.80 |
| a field path | 39 | 332.66 ± 0.6% | 332.55 ± 0.8% | 396.29 ± 0.1% | 101.93 ± 0.2% | 268.63 ± 1.3% | 624.06 ± 0.9% | 6701.14 ± 9.8% | 332.64 ± 0.4% | 1.00 | 1.00 | 3.26 | 1.24 |
| literal: a word | 7 | 731.82 ± 1.7% | 787.63 ± 0.9% | 1253.70 ± 0.1% | 635.29 ± 0.9% | 845.66 ± 0.8% | 1235.78 ± 0.4% | 34689.01 ± 1.4% | 736.78 ± 0.2% | 0.93 | 0.99 | 1.15 | 0.87 |
| literal: a word that is not there | 8 | 694.20 ± 0.8% | 744.38 ± 0.9% | 1156.62 ± 0.2% | 581.94 ± 0.3% | 801.83 ± 1.1% | 1164.75 ± 0.4% | 33834.90 ± 0.2% | 693.13 ± 0.6% | 0.93 | 1.00 | 1.19 | 0.87 |
| literal: one of four words | 26 | 285.19 ± 0.2% | 433.29 ± 0.2% | 545.89 ± 0.1% | 54.10 ± 1.2% | 322.07 ± 1.5% | 454.33 ± 1.1% | 21969.99 ± 0.9% | 285.54 ± 0.2% | 0.66 | 1.00 | 5.27 | 0.89 |
| literal: a word in any case | 11 | 562.37 ± 0.5% | 601.17 ± 0.8% | 843.01 ± 0.1% | 17.69 ± 0.1% | 887.14 ± 0.6% | refused | 29558.55 ± 3.7% | 563.14 ± 0.5% | 0.94 | 1.00 | 31.78 | 0.63 |
| literal: an href attribute | 12 | 382.88 ± 0.1% | 394.29 ± 0.1% | 487.58 ± 0.0% | 43.39 ± 0.5% | 649.64 ± 0.8% | 1035.53 ± 0.7% | 26850.18 ± 0.1% | 382.97 ± 0.7% | 0.97 | 1.00 | 8.82 | 0.59 |
| literal: a word, second text | 10 | 622.83 ± 1.8% | 678.81 ± 1.3% | 1004.28 ± 0.7% | 537.34 ± 0.9% | 708.86 ± 1.4% | 1057.89 ± 0.3% | 32599.19 ± 0.3% | 626.50 ± 1.0% | 0.92 | 0.99 | 1.16 | 0.88 |
| class: two capitalized words | 23 | 570.61 ± 0.1% | 602.62 ± 0.1% | 842.30 ± 0.1% | 127.75 ± 1.0% | 673.92 ± 0.8% | 979.41 ± 0.6% | 8710.67 ± 0.2% | 570.75 ± 0.1% | 0.95 | 1.00 | 4.47 | 0.85 |
| class: a word that ends in ing | 9 | 712.06 ± 0.1% | 793.21 ± 0.1% | 1271.52 ± 0.1% | 168.83 ± 0.6% | 988.01 ± 1.3% | 1481.80 ± 0.4% | 21384.52 ± 1.0% | 712.60 ± 0.7% | 0.90 | 1.00 | 4.22 | 0.72 |
| class: a word in capitals | 16 | 689.69 ± 0.2% | 733.67 ± 0.2% | 1135.67 ± 0.0% | 175.55 ± 0.7% | 982.47 ± 1.1% | 1350.29 ± 0.3% | 11316.31 ± 0.2% | 689.97 ± 0.2% | 0.94 | 1.00 | 3.93 | 0.70 |
| class: a number | 6 | 882.06 ± 0.2% | 957.38 ± 0.2% | 1762.66 ± 0.1% | 47.64 ± 0.4% | 1804.51 ± 2.1% | 2525.52 ± 1.3% | 29743.84 ± 0.4% | 882.67 ± 0.2% | 0.92 | 1.00 | 18.52 | 0.49 |
| class: two capitalized words, second text | 23 | 570.32 ± 0.1% | 602.72 ± 0.1% | 842.08 ± 0.0% | 127.82 ± 3.2% | 675.21 ± 1.4% | 963.52 ± 0.5% | 8705.58 ± 0.7% | 570.84 ± 0.2% | 0.95 | 1.00 | 4.46 | 0.84 |
| other: a word between two words | 13 | 628.82 ± 0.1% | 653.41 ± 0.3% | 944.94 ± 0.2% | 167.04 ± 1.2% | 660.85 ± 1.2% | 1065.29 ± 0.3% | 19888.80 ± 0.5% | 629.30 ± 0.1% | 0.96 | 1.00 | 3.76 | 0.95 |
| other: a number before a unit, second text | 15 | 553.61 ± 0.8% | 606.47 ± 0.9% | 857.60 ± 0.5% | 45.06 ± 0.2% | 839.74 ± 2.4% | 1191.29 ± 0.1% | 20540.76 ± 2.2% | 553.71 ± 0.1% | 0.91 | 1.00 | 12.29 | 0.66 |
| other: a heading's start tag | 13 | 407.55 ± 0.2% | 414.13 ± 0.3% | 519.33 ± 0.3% | 41.96 ± 0.3% | 810.50 ± 0.9% | 1149.09 ± 0.1% | 23673.81 ± 0.5% | 407.87 ± 0.3% | 0.98 | 1.00 | 9.71 | 0.50 |
| other: a whole word | 11 | 648.56 ± 0.9% | 689.01 ± 1.0% | 1023.61 ± 0.1% | 150.48 ± 1.6% | 745.94 ± 1.2% | 1093.89 ± 0.5% | 33937.66 ± 1.2% | 650.05 ± 0.9% | 0.94 | 1.00 | 4.31 | 0.87 |
| other: a line's first word, second text | 17 | 676.99 ± 0.2% | 720.57 ± 0.5% | 1112.64 ± 0.1% | 164.41 ± 0.1% | 921.53 ± 0.8% | refused | refused | 678.17 ± 0.4% | 0.94 | 1.00 | 4.12 | 0.73 |
| other: fourteen octets before an x | 16 | 134.28 ± 0.1% | 183.77 ± 0.1% | 204.54 ± 0.1% | 15.99 ± 0.2% | 589.17 ± 3.3% | 542.15 ± 1.1% | 16939.51 ± 0.4% | 134.36 ± 0.1% | 0.73 | 1.00 | 8.40 | 0.23 |
| other: a Greek word | 8 | 639.99 ± 0.5% | 823.72 ± 1.2% | 1366.76 ± 0.8% | 53.69 ± 2.3% | 1801.58 ± 1.0% | 2307.31 ± 0.4% | refused | 640.65 ± 0.2% | 0.78 | 1.00 | 11.92 | 0.36 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22301.47 ± 0.2% | not timed | not timed | 17688.34 ± 0.2% | 3204.87 ± 15.3% | not timed | not timed | 22309.02 ± 0.2% | | 1.00 | 1.26 | 6.96 |
| 01-literal/sherlock-casei-en | 522 | 14020.46 ± 0.2% | not timed | not timed | 3615.41 ± 0.1% | 41.79 ± 8.0% | not timed | not timed | 14024.09 ± 0.1% | | 1.00 | 3.88 | 335.52 |
| 01-literal/sherlock-ru | 724 | 22283.36 ± 0.3% | not timed | not timed | 17934.15 ± 0.0% | 1896.27 ± 9.3% | not timed | not timed | 22311.25 ± 0.1% | | 1.00 | 1.24 | 11.75 |
| 01-literal/sherlock-casei-ru | 746 | 6177.30 ± 0.3% | not timed | not timed | 3391.97 ± 0.6% | 42.26 ± 0.6% | not timed | not timed | 6159.38 ± 0.2% | | 1.00 | 1.82 | 146.18 |
| 01-literal/sherlock-zh | 30 | 22935.93 ± 0.2% | not timed | not timed | 19827.06 ± 0.1% | 2985.12 ± 42.5% | not timed | not timed | 22938.58 ± 0.1% | | 1.00 | 1.16 | 7.68 |
| 02-literal-alternate/sherlock-en | 714 | 6903.82 ± 0.9% | not timed | not timed | 3805.96 ± 0.1% | 22.34 ± 1.0% | not timed | not timed | 6911.39 ± 0.4% | | 1.00 | 1.81 | 309.06 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2484.10 ± 17.7% | not timed | not timed | 797.10 ± 0.3% | 14.24 ± 0.7% | not timed | not timed | 2502.51 ± 6.9% | | 0.99 | 3.12 | 174.46 |
| 02-literal-alternate/sherlock-ru | 899 | 5815.91 ± 1.0% | not timed | not timed | 3195.57 ± 1.1% | 29.57 ± 1.2% | not timed | not timed | 5825.58 ± 0.3% | | 1.00 | 1.82 | 196.71 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2198.30 ± 5.9% | not timed | not timed | 1272.68 ± 0.8% | 11.87 ± 1.1% | not timed | not timed | 2210.06 ± 2.4% | | 0.99 | 1.73 | 185.22 |
| 02-literal-alternate/sherlock-zh | 207 | 7622.08 ± 0.2% | not timed | not timed | 3965.35 ± 0.1% | 41.84 ± 0.3% | not timed | not timed | 7621.42 ± 0.1% | | 1.00 | 1.92 | 182.16 |
| 03-date/ascii | 111817 | 142.28 ± 0.5% | not timed | not timed | 106.79 ± 0.3% | 0.30 ± 4.6% | not timed | not timed | 142.71 ± 0.4% | | 1.00 | 1.33 | 478.46 |
| 04-ruff-noqa/real | 84 | 545.02 ± 0.1% | not timed | not timed | 508.09 ± 0.2% | 23.86 ± 0.6% | not timed | not timed | 546.07 ± 0.2% | | 1.00 | 1.07 | 22.85 |
| 04-ruff-noqa/tweaked | 44 | 999.14 ± 2.3% | not timed | not timed | 516.43 ± 4.2% | 473.67 ± 11.4% | not timed | not timed | 995.30 ± 3.0% | | 1.00 | 1.93 | 2.11 |
| 05-lexer-veryl/single | 124800 | 6.91 ± 5.9% | not timed | not timed | 6.84 ± 1.0% | 0.31 ± 7.3% | not timed | not timed | 6.94 ± 1.3% | | 0.99 | 1.01 | 22.62 |
| 06-cloud-flare-redos/original | 107 | 471.16 ± 0.1% | not timed | not timed | 234.36 ± 0.1% | 28.98 ± 0.6% | not timed | not timed | 470.71 ± 0.2% | | 1.00 | 2.01 | 16.26 |
| 06-cloud-flare-redos/simplified-short | 102 | 471.52 ± 0.2% | not timed | not timed | 238.66 ± 0.1% | 30.27 ± 6.1% | not timed | not timed | 466.09 ± 2.6% | | 1.01 | 1.98 | 15.58 |
| 06-cloud-flare-redos/simplified-long | 10000 | 578.96 ± 6.7% | not timed | not timed | 264.58 ± 0.2% | 32.62 ± 0.3% | not timed | not timed | 579.71 ± 0.1% | | 1.00 | 2.19 | 17.75 |
| 07-unicode-character-data/parse-line | 558784 | 289.21 ± 0.9% | not timed | not timed | 208.44 ± 0.3% | 57.63 ± 1.7% | not timed | not timed | 289.76 ± 0.5% | | 1.00 | 1.39 | 5.02 |
| 08-words/all-english | 56691 | 143.96 ± 1.2% | not timed | not timed | 86.53 ± 0.3% | 16.44 ± 1.3% | not timed | not timed | 144.44 ± 1.0% | | 1.00 | 1.66 | 8.76 |
| 08-words/long-english | 839 | 638.07 ± 0.4% | not timed | not timed | 577.07 ± 0.1% | 42.01 ± 0.3% | not timed | not timed | 638.90 ± 0.3% | | 1.00 | 1.11 | 15.19 |
| 09-aws-keys/full | 0 | 1086.67 ± 2.5% | not timed | not timed | 570.11 ± 7.3% | 77.33 ± 0.1% | not timed | not timed | 1085.75 ± 2.1% | | 1.00 | 1.91 | 14.05 |
| 09-aws-keys/quick | 0 | 1227.85 ± 4.6% | not timed | not timed | 1038.42 ± 2.1% | 548.00 ± 1.4% | not timed | not timed | 1190.30 ± 4.6% | | 1.03 | 1.18 | 2.24 |
| 10-bounded-repeat/letters-en | 1833 | 683.79 ± 2.4% | not timed | not timed | 578.26 ± 1.0% | 26.48 ± 0.7% | not timed | not timed | 686.84 ± 1.4% | | 1.00 | 1.18 | 25.82 |
| 10-bounded-repeat/letters-ru | 3475 | 562.92 ± 3.3% | not timed | not timed | 528.84 ± 8.4% | 27.55 ± 31.2% | not timed | not timed | 563.72 ± 3.3% | | 1.00 | 1.06 | 20.44 |
| 10-bounded-repeat/context | 53 | 135.07 ± 3.3% | not timed | not timed | 79.46 ± 1.8% | 26.37 ± 0.6% | not timed | not timed | 134.67 ± 3.7% | | 1.00 | 1.70 | 5.12 |
| 10-bounded-repeat/capitals | 11 | 647.39 ± 8.5% | not timed | not timed | 585.63 ± 0.4% | 46.42 ± 0.4% | not timed | not timed | 643.28 ± 8.2% | | 1.01 | 1.11 | 13.95 |
| 11-unstructured-to-json/extract | 600 | 114.62 ± 0.8% | not timed | not timed | 88.91 ± 0.1% | 58.54 ± 1.2% | not timed | not timed | 114.70 ± 0.5% | | 1.00 | 1.29 | 1.96 |
| 12-dictionary/single | 1 | 583.12 ± 1.6% | not timed | not timed | 540.31 ± 0.1% | 0.59 ± 0.4% | not timed | not timed | 583.70 ± 1.6% | | 1.00 | 1.08 | 992.78 |
| 14-quadratic/1x | 100 | 33.07 ± 0.5% | not timed | not timed | 9.60 ± 0.1% | 1.17 ± 1.4% | not timed | not timed | 33.24 ± 0.6% | | 0.99 | 3.44 | 28.24 |
| 14-quadratic/2x | 200 | 30.28 ± 1.0% | not timed | not timed | 6.14 ± 0.0% | 0.64 ± 1.2% | not timed | not timed | 30.35 ± 0.8% | | 1.00 | 4.93 | 47.59 |
| 14-quadratic/10x | 1000 | 17.61 ± 0.3% | not timed | not timed | 1.21 ± 0.1% | 0.14 ± 2.3% | not timed | not timed | 17.63 ± 1.1% | | 1.00 | 14.56 | 130.38 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.41 ± 0.2% | not timed | not timed | 0.39 ± 0.5% | 0.73 ± 2.5% | not timed | not timed | 1.40 ± 0.7% | | 1.01 | 3.61 | 1.93 |
| 04-ruff-noqa/compile-real | 1 | 136.58 ± 1.1% | not timed | not timed | 16.15 ± 0.5% | 192.54 ± 1.5% | not timed | not timed | 136.89 ± 0.8% | | 1.00 | 8.46 | 0.71 |
| 05-lexer-veryl/compile-single | 1 | 17.32 ± 0.2% | not timed | not timed | 3.13 ± 0.5% | 9.03 ± 1.5% | not timed | not timed | 17.26 ± 1.0% | | 1.00 | 5.54 | 1.92 |
| 07-unicode-character-data/compile | 1 | 145.37 ± 1.1% | not timed | not timed | 32.56 ± 0.2% | 49.83 ± 1.1% | not timed | not timed | 145.89 ± 0.4% | | 1.00 | 4.46 | 2.92 |
| 09-aws-keys/compile-full | 1 | 69.38 ± 1.2% | not timed | not timed | 9.72 ± 0.7% | 31.89 ± 1.7% | not timed | not timed | 69.36 ± 0.6% | | 1.00 | 7.14 | 2.18 |
| 09-aws-keys/compile-quick | 1 | 239.82 ± 0.4% | not timed | not timed | 58.44 ± 0.5% | 182.44 ± 1.3% | not timed | not timed | 239.28 ± 0.5% | | 1.00 | 4.10 | 1.31 |
| 10-bounded-repeat/compile-context | 1 | 91.66 ± 0.9% | not timed | not timed | 12.65 ± 0.2% | 21.66 ± 0.9% | not timed | not timed | 92.35 ± 1.0% | | 0.99 | 7.24 | 4.23 |
| 10-bounded-repeat/compile-capitals | 1 | 107.42 ± 1.0% | not timed | not timed | 9.21 ± 0.2% | 31.67 ± 1.3% | not timed | not timed | 107.14 ± 1.6% | | 1.00 | 11.67 | 3.39 |
| 11-unstructured-to-json/compile | 1 | 224.60 ± 0.7% | not timed | not timed | 51.59 ± 0.3% | 94.85 ± 1.4% | not timed | not timed | 225.14 ± 0.8% | | 1.00 | 4.35 | 2.37 |
| 12-dictionary/compile-single | 1 | 0.41 ± 2.6% | not timed | not timed | 0.08 ± 0.7% | 0.12 ± 21.5% | not timed | not timed | 0.41 ± 1.8% | | 1.00 | 5.18 | 3.34 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.82 ± 0.5% | not timed | not timed | 7.75 ± 0.2% | 0.70 ± 8.3% | not timed | not timed | 9.88 ± 0.6% | | 0.99 | 1.27 | 14.07 |
| dictionary/search/english-10 | 690 | 466.47 ± 6.6% | not timed | not timed | 194.69 ± 2.2% | 0.01 ± 0.1% | not timed | not timed | 466.81 ± 6.7% | | 1.00 | 2.40 | 41526.47 |
| dictionary/search/english-15 | 15 | 584.28 ± 4.2% | not timed | not timed | 546.23 ± 0.3% | 0.55 ± 0.4% | not timed | not timed | 585.07 ± 1.7% | | 1.00 | 1.07 | 1055.27 |
| folly/awyer-inn-busted | 1 | 32834.00 ± 0.4% | not timed | not timed | 149.07 ± 0.2% | 58.39 ± 1.0% | not timed | not timed | 32827.81 ± 0.3% | | 1.00 | 220.26 | 562.34 |
| folly/literal-never-match-rare | 0 | 24640.35 ± 0.7% | not timed | not timed | 20327.79 ± 0.3% | 38905.84 ± 0.2% | not timed | not timed | 24622.09 ± 0.4% | | 1.00 | 1.21 | 0.63 |
| folly/literal-never-match-frequent | 0 | 15174.54 ± 8.7% | not timed | not timed | 20275.08 ± 0.1% | 2025.77 ± 0.9% | not timed | not timed | 15292.83 ± 7.3% | | 0.99 | 0.75 | 7.49 |
| folly/literal-never-match-tricksy | 1 | 11210.58 ± 0.1% | not timed | not timed | 5864.09 ± 0.3% | 2850.83 ± 2.9% | not timed | not timed | 11214.63 ± 0.1% | | 1.00 | 1.91 | 3.93 |
| grep/every-line | 239963 | 1487.86 ± 2.8% | not timed | not timed | 1053.56 ± 0.4% | 422.05 ± 16.9% | not timed | not timed | 1486.43 ± 0.6% | | 1.00 | 1.41 | 3.53 |
| grep/long-words-ascii | 5073 | 577.52 ± 0.6% | not timed | not timed | 490.31 ± 1.0% | 59.72 ± 6.9% | not timed | not timed | 580.19 ± 0.4% | | 1.00 | 1.18 | 9.67 |
| imported/leipzig/twain | 811 | 22586.11 ± 3.8% | not timed | not timed | 19730.29 ± 0.4% | 12414.56 ± 9.7% | not timed | not timed | 22655.66 ± 0.6% | | 1.00 | 1.14 | 1.82 |
| imported/leipzig/twain-insensitive | 965 | 9869.93 ± 5.7% | not timed | not timed | 3962.93 ± 3.4% | 51.79 ± 0.4% | not timed | not timed | 10151.23 ± 6.0% | | 0.97 | 2.49 | 190.59 |
| imported/leipzig/shing | 1540 | 17336.60 ± 7.3% | not timed | not timed | 14289.27 ± 0.9% | 43.66 ± 0.6% | not timed | not timed | 17528.27 ± 5.6% | | 0.99 | 1.21 | 397.12 |
| imported/leipzig/huck-saw | 262 | 7758.13 ± 8.1% | not timed | not timed | 5162.98 ± 2.7% | 42.80 ± 7.5% | not timed | not timed | 7931.84 ± 4.6% | | 0.98 | 1.50 | 181.26 |
| imported/leipzig/word-ending-nn | 262 | 584.81 ± 3.4% | not timed | not timed | 566.54 ± 5.0% | 33.38 ± 0.1% | not timed | not timed | 586.56 ± 2.8% | | 1.00 | 1.03 | 17.52 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11024.38 ± 4.8% | not timed | not timed | 4623.65 ± 0.8% | 14.29 ± 0.2% | not timed | not timed | 11315.13 ± 4.4% | | 0.97 | 2.38 | 771.28 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7413.07 ± 6.6% | not timed | not timed | 4775.37 ± 10.7% | 22.68 ± 6.7% | not timed | not timed | 7334.58 ± 5.9% | | 1.01 | 1.55 | 326.87 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4066.25 ± 6.0% | not timed | not timed | 480.32 ± 5.9% | 14.17 ± 0.1% | not timed | not timed | 4061.19 ± 10.0% | | 1.00 | 8.47 | 286.91 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 6934.78 ± 7.4% | not timed | not timed | 576.72 ± 7.9% | 14.67 ± 0.1% | not timed | not timed | 7106.32 ± 3.7% | | 0.98 | 12.02 | 472.70 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6935.84 ± 3.0% | not timed | not timed | 563.35 ± 6.2% | 12.21 ± 0.7% | not timed | not timed | 6833.04 ± 5.3% | | 1.02 | 12.31 | 567.94 |
| imported/leipzig/tom-river | 2 | 6274.61 ± 5.2% | not timed | not timed | 4903.54 ± 7.4% | 41.52 ± 0.8% | not timed | not timed | 6353.85 ± 4.9% | | 0.99 | 1.28 | 151.10 |
| imported/leipzig/ing | 78424 | 598.77 ± 3.3% | not timed | not timed | 523.23 ± 1.4% | 35.54 ± 4.4% | not timed | not timed | 591.04 ± 2.9% | | 1.01 | 1.14 | 16.85 |
| imported/leipzig/ing-whitespace | 55248 | 1906.26 ± 2.7% | not timed | not timed | 2150.72 ± 5.4% | 26.92 ± 3.8% | not timed | not timed | 1910.10 ± 4.5% | | 1.00 | 0.89 | 70.82 |
| imported/leipzig/awyer-inn | 209 | 5858.82 ± 6.7% | not timed | not timed | 3952.51 ± 5.6% | 29.88 ± 0.1% | not timed | not timed | 5973.59 ± 7.2% | | 0.98 | 1.48 | 196.07 |
| imported/leipzig/quotes-bounded | 8886 | 2513.72 ± 1.8% | not timed | not timed | 3019.91 ± 1.7% | 48.51 ± 0.5% | not timed | not timed | 2516.89 ± 3.0% | | 1.00 | 0.83 | 51.81 |
| imported/leipzig/non-ascii-alternate | 2 | 12190.91 ± 1.4% | not timed | not timed | 5284.04 ± 2.0% | 66.59 ± 0.7% | not timed | not timed | 12163.46 ± 2.0% | | 1.00 | 2.31 | 183.08 |
| imported/leipzig/math-symbols | 69 | 2781.60 ± 4.2% | not timed | not timed | 578.40 ± 3.5% | 45.82 ± 0.9% | not timed | not timed | 2676.53 ± 5.7% | | 1.04 | 4.81 | 60.71 |
| imported/leipzig/bounded-strings-ending-z | 0 | 590.15 ± 3.4% | not timed | not timed | 549.83 ± 3.4% | 30.53 ± 0.3% | not timed | not timed | 596.20 ± 4.8% | | 0.99 | 1.07 | 19.33 |
| imported/lh3lh3-reb/uri | 17549 | 1201.55 ± 1.6% | not timed | not timed | 1194.49 ± 3.7% | 35.83 ± 2.7% | not timed | not timed | 1197.75 ± 0.7% | | 1.00 | 1.01 | 33.53 |
| imported/lh3lh3-reb/email | 15057 | 1605.90 ± 1.9% | not timed | not timed | 1247.46 ± 4.2% | 39.42 ± 2.6% | not timed | not timed | 1607.47 ± 2.1% | | 1.00 | 1.29 | 40.73 |
| imported/lh3lh3-reb/date | 668 | 1315.66 ± 2.0% | not timed | not timed | 1107.38 ± 5.2% | 59.69 ± 4.0% | not timed | not timed | 1312.72 ± 2.9% | | 1.00 | 1.19 | 22.04 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 762.87 ± 0.2% | not timed | not timed | 439.89 ± 0.4% | 19.96 ± 1.2% | not timed | not timed | 761.60 ± 0.1% | | 1.00 | 1.73 | 38.21 |
| imported/mariomka/email | 92 | 32107.67 ± 1.7% | not timed | not timed | 33218.51 ± 0.9% | 42.27 ± 0.3% | not timed | not timed | 32368.28 ± 1.4% | | 0.99 | 0.97 | 759.63 |
| imported/mariomka/uri | 5301 | 6224.32 ± 0.6% | not timed | not timed | 6400.93 ± 0.8% | 42.48 ± 0.4% | not timed | not timed | 6238.75 ± 0.7% | | 1.00 | 0.97 | 146.51 |
| imported/mariomka/ip | 5 | 2877.01 ± 3.9% | not timed | not timed | 3049.93 ± 0.3% | 27.25 ± 0.8% | not timed | not timed | 2869.24 ± 4.3% | | 1.00 | 0.94 | 105.58 |
| imported/rsc/no-exponential | 0 | 823.59 ± 0.2% | not timed | not timed | 377.23 ± 0.1% | 29.51 ± 0.7% | not timed | not timed | 828.87 ± 0.1% | | 0.99 | 2.18 | 27.91 |
| imported/rsc/literal | 1 | 3154.10 ± 1.8% | not timed | not timed | 1810.11 ± 0.1% | 265.76 ± 17.2% | not timed | not timed | 3183.75 ± 7.8% | | 0.99 | 1.74 | 11.87 |
| imported/rsc/not-literal | 2 | 1178.12 ± 0.6% | not timed | not timed | 943.96 ± 0.1% | 59.33 ± 10.2% | not timed | not timed | 1176.79 ± 1.3% | | 1.00 | 1.25 | 19.86 |
| imported/rsc/match-class | 1 | 2295.86 ± 1.1% | not timed | not timed | 2114.46 ± 0.2% | 76.01 ± 7.3% | not timed | not timed | 2215.05 ± 0.2% | | 1.04 | 1.09 | 30.20 |
| imported/rsc/match-class-in-range | 1 | 2297.82 ± 3.2% | not timed | not timed | 2793.40 ± 0.1% | 77.90 ± 5.4% | not timed | not timed | 2305.15 ± 0.1% | | 1.00 | 0.82 | 29.50 |
| imported/rsc/match-class-unicode | 1 | 594.62 ± 1.2% | not timed | not timed | 508.89 ± 0.2% | 85.99 ± 7.6% | not timed | not timed | 593.64 ± 0.5% | | 1.00 | 1.17 | 6.91 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1866.60 ± 0.4% | not timed | not timed | 1023.90 ± 0.3% | 310.17 ± 0.5% | not timed | not timed | 1883.52 ± 0.4% | | 0.99 | 1.82 | 6.02 |
| imported/rsc/anchored-literal-long-non-match | 0 | 27975.48 ± 0.1% | not timed | not timed | 15385.68 ± 0.1% | 4670.71 ± 0.5% | not timed | not timed | 28288.19 ± 0.1% | | 0.99 | 1.82 | 5.99 |
| imported/rsc/anchored-literal-short-match | 4 | 944.00 ± 0.9% | not timed | not timed | 507.77 ± 0.1% | 111.93 ± 4.3% | not timed | not timed | 954.06 ± 7.9% | | 0.99 | 1.86 | 8.43 |
| imported/rsc/anchored-literal-long-match | 4 | 14051.94 ± 2.4% | not timed | not timed | 7681.15 ± 0.1% | 1677.38 ± 7.8% | not timed | not timed | 14302.53 ± 1.0% | | 0.98 | 1.83 | 8.38 |
| imported/rsc/one-pass-short | 17 | 527.29 ± 6.4% | not timed | not timed | 234.69 ± 0.0% | 42.08 ± 17.2% | not timed | not timed | 508.46 ± 1.4% | | 1.04 | 2.25 | 12.53 |
| imported/rsc/one-pass-short-not | 17 | 311.09 ± 0.8% | not timed | not timed | 251.55 ± 0.1% | 40.72 ± 19.8% | not timed | not timed | 310.94 ± 0.4% | | 1.00 | 1.24 | 7.64 |
| imported/rsc/one-pass-long-prefix | 26 | 487.13 ± 5.7% | not timed | not timed | 292.40 ± 0.1% | 128.82 ± 8.2% | not timed | not timed | 489.86 ± 1.0% | | 0.99 | 1.67 | 3.78 |
| imported/rsc/one-pass-long-prefix-not | 26 | 483.04 ± 0.1% | not timed | not timed | 290.94 ± 0.1% | 88.97 ± 14.3% | not timed | not timed | 480.05 ± 4.7% | | 1.01 | 1.66 | 5.43 |
| imported/rsc/long-needle1 | 31 | 24550.99 ± 0.0% | not timed | not timed | 20278.10 ± 0.1% | 5.09 ± 0.5% | not timed | not timed | 24546.18 ± 0.1% | | 1.00 | 1.21 | 4827.32 |
| imported/rsc/long-needle2 | 31 | 24555.18 ± 0.1% | not timed | not timed | 297.09 ± 0.2% | 5.09 ± 0.6% | not timed | not timed | 24566.65 ± 0.1% | | 1.00 | 82.65 | 4824.30 |
| imported/rsc/easy0-32 | 26 | 1869.18 ± 1.1% | not timed | not timed | 1836.14 ± 0.1% | 185.11 ± 9.7% | not timed | not timed | 1868.94 ± 1.2% | | 1.00 | 1.02 | 10.10 |
| imported/rsc/easy0-1k | 26 | 16116.71 ± 1.6% | not timed | not timed | 13646.34 ± 0.1% | 2529.53 ± 17.0% | not timed | not timed | 16100.32 ± 1.3% | | 1.00 | 1.18 | 6.37 |
| imported/rsc/easy0-32k | 26 | 24320.26 ± 5.3% | not timed | not timed | 20080.72 ± 0.1% | 21996.10 ± 11.2% | not timed | not timed | 24312.28 ± 0.1% | | 1.00 | 1.21 | 1.11 |
| imported/rsc/easy0-1mb | 26 | 24717.32 ± 0.5% | not timed | not timed | 20395.48 ± 0.1% | 38574.30 ± 1.9% | not timed | not timed | 24715.08 ± 0.1% | | 1.00 | 1.21 | 0.64 |
| imported/rsc/easy1-32 | 19 | 888.49 ± 6.0% | not timed | not timed | 692.27 ± 0.1% | 180.04 ± 7.2% | not timed | not timed | 891.40 ± 2.6% | | 1.00 | 1.28 | 4.93 |
| imported/rsc/easy1-1k | 19 | 18286.67 ± 1.5% | not timed | not timed | 14198.45 ± 0.2% | 3069.62 ± 7.8% | not timed | not timed | 18228.03 ± 2.2% | | 1.00 | 1.29 | 5.96 |
| imported/rsc/easy1-32k | 19 | 575370.58 ± 1.4% | not timed | not timed | 446800.75 ± 0.1% | 23148.17 ± 20.5% | not timed | not timed | 569911.94 ± 1.3% | | 1.01 | 1.29 | 24.86 |
| imported/rsc/easy1-1mb | 19 | 18513409.91 ± 0.5% | not timed | not timed | 14281422.12 ± 0.1% | 38544.33 ± 3.1% | not timed | not timed | 18419141.15 ± 0.2% | | 1.01 | 1.30 | 480.31 |
| imported/rsc/medium-32 | 27 | 799.48 ± 6.2% | not timed | not timed | 675.71 ± 0.0% | 91.91 ± 7.4% | not timed | not timed | 808.85 ± 0.6% | | 0.99 | 1.18 | 8.70 |
| imported/rsc/medium-1k | 27 | 14466.25 ± 1.5% | not timed | not timed | 12105.46 ± 0.0% | 91.19 ± 1.3% | not timed | not timed | 14700.94 ± 0.4% | | 0.98 | 1.20 | 158.65 |
| imported/rsc/medium-32k | 27 | 451513.96 ± 0.1% | not timed | not timed | 373944.62 ± 0.1% | 64.13 ± 0.3% | not timed | not timed | 457824.49 ± 0.2% | | 0.99 | 1.21 | 7040.53 |
| imported/rsc/medium-1mb | 27 | 14430602.87 ± 0.5% | not timed | not timed | 11814902.57 ± 0.1% | 64.27 ± 0.3% | not timed | not timed | 14658870.89 ± 0.5% | | 0.98 | 1.22 | 224531.52 |
| imported/rsc/hard-32 | 58 | 436.41 ± 0.3% | not timed | not timed | 406.88 ± 0.1% | 63.42 ± 9.3% | not timed | not timed | 439.21 ± 1.5% | | 0.99 | 1.07 | 6.88 |
| imported/rsc/hard-1k | 27 | 13864.66 ± 1.1% | not timed | not timed | 12208.73 ± 0.1% | 51.64 ± 1.4% | not timed | not timed | 13970.20 ± 0.1% | | 0.99 | 1.14 | 268.50 |
| imported/rsc/hard-32k | 27 | 439784.29 ± 1.8% | not timed | not timed | 377273.10 ± 0.2% | 39.11 ± 0.2% | not timed | not timed | 442973.27 ± 0.6% | | 0.99 | 1.17 | 11245.27 |
| imported/rsc/hard-1mb | 51 | 8701100.00 ± 1.2% | not timed | not timed | 8088146.57 ± 0.1% | 39.24 ± 0.2% | not timed | not timed | 8747611.16 ± 0.7% | | 0.99 | 1.08 | 221765.61 |
| imported/rsc/reallyhard0-32 | 58 | 296.13 ± 0.4% | not timed | not timed | 256.00 ± 0.4% | 63.53 ± 10.2% | not timed | not timed | 296.18 ± 2.4% | | 1.00 | 1.16 | 4.66 |
| imported/rsc/reallyhard0-1k | 27 | 612.07 ± 0.3% | not timed | not timed | 571.91 ± 0.1% | 51.81 ± 1.1% | not timed | not timed | 607.04 ± 0.3% | | 1.01 | 1.07 | 11.81 |
| imported/rsc/reallyhard0-32k | 27 | 623.84 ± 0.2% | not timed | not timed | 594.45 ± 0.0% | 39.11 ± 0.1% | not timed | not timed | 619.32 ± 0.1% | | 1.01 | 1.05 | 15.95 |
| imported/rsc/reallyhard0-1mb | 51 | 572.72 ± 0.1% | not timed | not timed | 592.05 ± 0.2% | 39.18 ± 0.1% | not timed | not timed | 613.22 ± 0.3% | | 0.93 | 0.97 | 14.62 |
| imported/rsc/reallyreallyhard0-32 | 47 | 332.19 ± 1.5% | not timed | not timed | 218.18 ± 0.1% | 80.45 ± 7.3% | not timed | not timed | 337.46 ± 2.2% | | 0.98 | 1.52 | 4.13 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8044.20 ± 0.2% | not timed | not timed | 6823.80 ± 0.1% | 43.94 ± 0.3% | not timed | not timed | 8045.62 ± 0.0% | | 1.00 | 1.18 | 183.07 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23193.46 ± 0.0% | not timed | not timed | 19191.63 ± 0.0% | 33.24 ± 0.1% | not timed | not timed | 23215.69 ± 0.0% | | 1.00 | 1.21 | 697.76 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24629.36 ± 0.1% | not timed | not timed | 20312.75 ± 0.0% | 33.31 ± 0.1% | not timed | not timed | 24639.37 ± 0.1% | | 1.00 | 1.21 | 739.40 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 326.82 ± 5.2% | not timed | not timed | 242.49 ± 0.1% | 79.89 ± 6.8% | not timed | not timed | 326.71 ± 1.4% | | 1.00 | 1.35 | 4.09 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6927.42 ± 0.2% | not timed | not timed | 7295.74 ± 0.1% | 44.17 ± 0.3% | not timed | not timed | 6938.00 ± 0.0% | | 1.00 | 0.95 | 156.84 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22866.34 ± 0.1% | not timed | not timed | 19239.50 ± 0.0% | 33.22 ± 0.1% | not timed | not timed | 22795.49 ± 0.0% | | 1.00 | 1.19 | 688.25 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24590.73 ± 0.1% | not timed | not timed | 20304.35 ± 0.2% | 33.30 ± 0.1% | not timed | not timed | 24597.66 ± 0.1% | | 1.00 | 1.21 | 738.42 |
| imported/sherlock/name-sherlock | 776 | 22104.47 ± 1.8% | not timed | not timed | 19070.59 ± 0.1% | 11721.30 ± 20.2% | not timed | not timed | 22372.50 ± 2.0% | | 0.99 | 1.16 | 1.89 |
| imported/sherlock/name-holmes | 2766 | 16349.65 ± 1.0% | not timed | not timed | 16533.66 ± 1.0% | 4056.53 ± 4.8% | not timed | not timed | 16483.91 ± 1.1% | | 0.99 | 0.99 | 4.03 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22487.54 ± 1.5% | not timed | not timed | 19167.70 ± 0.1% | 10264.44 ± 21.0% | not timed | not timed | 22502.54 ± 1.5% | | 1.00 | 1.17 | 2.19 |
| imported/sherlock/name-sherlock-casei | 816 | 15177.97 ± 0.1% | not timed | not timed | 3863.52 ± 0.0% | 41.93 ± 0.1% | not timed | not timed | 15179.54 ± 0.0% | | 1.00 | 3.93 | 361.97 |
| imported/sherlock/name-holmes-casei | 2802 | 10732.53 ± 0.1% | not timed | not timed | 3305.73 ± 0.1% | 52.00 ± 1.5% | not timed | not timed | 10736.03 ± 0.0% | | 1.00 | 3.25 | 206.41 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12927.00 ± 0.1% | not timed | not timed | 3826.55 ± 0.0% | 41.87 ± 0.4% | not timed | not timed | 12928.41 ± 0.1% | | 1.00 | 3.38 | 308.71 |
| imported/sherlock/name-whitespace | 1461 | 18000.95 ± 1.4% | not timed | not timed | 15970.26 ± 0.0% | 8498.18 ± 52.2% | not timed | not timed | 18031.07 ± 1.6% | | 1.00 | 1.13 | 2.12 |
| imported/sherlock/name-alt1 | 1142 | 11414.72 ± 0.5% | not timed | not timed | 19707.36 ± 0.1% | 5680.46 ± 28.9% | not timed | not timed | 11413.66 ± 1.5% | | 1.00 | 0.58 | 2.01 |
| imported/sherlock/name-alt2 | 3542 | 9715.72 ± 0.1% | not timed | not timed | 3702.11 ± 0.1% | 42.85 ± 5.8% | not timed | not timed | 9717.78 ± 0.1% | | 1.00 | 2.62 | 226.76 |
| imported/sherlock/name-alt3 | 4507 | 6505.63 ± 1.6% | not timed | not timed | 3606.16 ± 0.2% | 13.38 ± 0.2% | not timed | not timed | 6512.67 ± 0.2% | | 1.00 | 1.80 | 486.11 |
| imported/sherlock/name-alt3-casei | 4593 | 2016.21 ± 8.5% | not timed | not timed | 332.77 ± 0.3% | 8.57 ± 0.8% | not timed | not timed | 2011.37 ± 4.9% | | 1.00 | 6.06 | 235.24 |
| imported/sherlock/name-alt4 | 3686 | 7312.08 ± 0.2% | not timed | not timed | 3936.40 ± 0.1% | 42.46 ± 3.8% | not timed | not timed | 7329.78 ± 0.2% | | 1.00 | 1.86 | 172.23 |
| imported/sherlock/name-alt4-casei | 4254 | 4057.29 ± 2.0% | not timed | not timed | 2873.85 ± 0.3% | 24.96 ± 0.5% | not timed | not timed | 4062.39 ± 1.0% | | 1.00 | 1.41 | 162.54 |
| imported/sherlock/name-alt5 | 4028 | 6819.03 ± 0.1% | not timed | not timed | 3658.63 ± 0.2% | 29.52 ± 0.6% | not timed | not timed | 6820.08 ± 0.0% | | 1.00 | 1.86 | 231.02 |
| imported/sherlock/name-alt5-casei | 4104 | 5024.27 ± 1.8% | not timed | not timed | 2390.02 ± 0.4% | 18.19 ± 0.1% | not timed | not timed | 5036.60 ± 0.7% | | 1.00 | 2.10 | 276.16 |
| imported/sherlock/no-match-uncommon | 0 | 24701.98 ± 0.1% | not timed | not timed | 20382.77 ± 0.1% | 36104.41 ± 0.1% | not timed | not timed | 24707.95 ± 0.2% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23268.21 ± 0.1% | not timed | not timed | 20385.53 ± 0.1% | 1222.68 ± 1.9% | not timed | not timed | 23276.05 ± 0.0% | | 1.00 | 1.14 | 19.03 |
| imported/sherlock/no-match-really-common | 0 | 18782.66 ± 0.0% | not timed | not timed | 19544.96 ± 5.2% | 1232.73 ± 0.7% | not timed | not timed | 18783.96 ± 0.1% | | 1.00 | 0.96 | 15.24 |
| imported/sherlock/the-lower | 21654 | 2389.01 ± 2.6% | not timed | not timed | 2918.96 ± 3.6% | 283.35 ± 13.0% | not timed | not timed | 2403.30 ± 3.2% | | 0.99 | 0.82 | 8.43 |
| imported/sherlock/the-upper | 2223 | 13731.10 ± 2.0% | not timed | not timed | 15303.53 ± 0.4% | 3519.69 ± 21.1% | not timed | not timed | 13748.89 ± 0.4% | | 1.00 | 0.90 | 3.90 |
| imported/sherlock/the-casei | 23961 | 2040.30 ± 6.5% | not timed | not timed | 1379.89 ± 1.6% | 48.20 ± 22.7% | not timed | not timed | 2069.87 ± 4.3% | | 0.99 | 1.48 | 42.33 |
| imported/sherlock/everything-greedy | 581881 | 312.71 ± 0.6% | not timed | not timed | 190.06 ± 0.0% | 35.12 ± 39.0% | not timed | not timed | 313.89 ± 0.5% | | 1.00 | 1.65 | 8.90 |
| imported/sherlock/everything-greedy-nl | 594933 | 508.03 ± 0.1% | not timed | not timed | 245.04 ± 0.1% | 44.99 ± 0.2% | not timed | not timed | 507.70 ± 0.1% | | 1.00 | 2.07 | 11.29 |
| imported/sherlock/letters | 447175 | 66.99 ± 0.6% | not timed | not timed | 36.91 ± 0.8% | 8.77 ± 15.5% | not timed | not timed | 67.17 ± 0.3% | | 1.00 | 1.82 | 7.64 |
| imported/sherlock/letters-upper | 14180 | 472.52 ± 1.8% | not timed | not timed | 366.52 ± 0.2% | 35.60 ± 28.5% | not timed | not timed | 477.04 ± 0.4% | | 0.99 | 1.29 | 13.27 |
| imported/sherlock/letters-lower | 432995 | 67.78 ± 0.9% | not timed | not timed | 37.95 ± 0.3% | 7.22 ± 28.3% | not timed | not timed | 67.96 ± 1.1% | | 1.00 | 1.79 | 9.39 |
| imported/sherlock/words | 447639 | 110.28 ± 0.5% | not timed | not timed | 88.56 ± 0.1% | 20.28 ± 22.3% | not timed | not timed | 110.31 ± 0.9% | | 1.00 | 1.25 | 5.44 |
| imported/sherlock/before-holmes | 4073 | 11954.13 ± 0.2% | not timed | not timed | 10702.77 ± 0.4% | 30.97 ± 25.4% | not timed | not timed | 11957.40 ± 0.9% | | 1.00 | 1.12 | 385.99 |
| imported/sherlock/before-after-holmes | 2593 | 12021.34 ± 0.1% | not timed | not timed | 11846.67 ± 0.5% | 31.10 ± 0.4% | not timed | not timed | 11855.97 ± 0.1% | | 1.01 | 1.01 | 386.57 |
| imported/sherlock/holmes-cochar-watson | 150 | 5915.78 ± 0.6% | not timed | not timed | 3489.63 ± 0.4% | 41.98 ± 3.5% | not timed | not timed | 5961.99 ± 0.1% | | 0.99 | 1.70 | 140.93 |
| imported/sherlock/holmes-coword-watson | 14309 | 1144.16 ± 0.0% | not timed | not timed | 1121.05 ± 0.9% | 9.03 ± 0.2% | not timed | not timed | 1152.14 ± 0.1% | | 0.99 | 1.02 | 126.71 |
| imported/sherlock/quotes | 14437 | 1776.13 ± 4.1% | not timed | not timed | 1876.76 ± 0.2% | 44.68 ± 0.9% | not timed | not timed | 1777.71 ± 2.0% | | 1.00 | 0.95 | 39.75 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20212.20 ± 0.1% | not timed | not timed | 17323.51 ± 0.1% | 50.51 ± 0.3% | not timed | not timed | 20208.60 ± 0.1% | | 1.00 | 1.17 | 400.18 |
| imported/sherlock/word-ending-n | 35297 | 507.65 ± 2.5% | not timed | not timed | 405.55 ± 0.8% | 31.40 ± 16.6% | not timed | not timed | 508.93 ± 2.6% | | 1.00 | 1.25 | 16.17 |
| imported/sherlock/repeated-class-negation | 2130 | 15801.65 ± 0.1% | not timed | not timed | 14031.09 ± 0.4% | 14.47 ± 0.2% | not timed | not timed | 15800.02 ± 0.1% | | 1.00 | 1.13 | 1092.15 |
| imported/sherlock/ing-suffix | 20547 | 581.49 ± 0.7% | not timed | not timed | 507.73 ± 0.8% | 35.98 ± 2.3% | not timed | not timed | 581.09 ± 0.9% | | 1.00 | 1.15 | 16.16 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1881.69 ± 3.3% | not timed | not timed | 3144.15 ± 0.6% | 26.58 ± 22.4% | not timed | not timed | 1910.54 ± 2.9% | | 0.98 | 0.60 | 70.80 |
| opt/accelerate/whole-line | 239963 | 526.94 ± 0.9% | not timed | not timed | 401.22 ± 1.6% | 103.05 ± 15.8% | not timed | not timed | 529.02 ± 1.1% | | 1.00 | 1.31 | 5.11 |
| opt/accelerate/non-dna | 16745 | 424.10 ± 0.6% | not timed | not timed | 412.79 ± 0.1% | 40.10 ± 15.5% | not timed | not timed | 425.99 ± 0.2% | | 1.00 | 1.03 | 10.58 |
| opt/backtrack/words-english | 40536 | 193.44 ± 1.1% | not timed | not timed | 124.44 ± 0.1% | 26.41 ± 7.6% | not timed | not timed | 193.61 ± 0.7% | | 1.00 | 1.55 | 7.33 |
| opt/fixed-length/too-small-ascii | 0 | 1593.55 ± 2.1% | not timed | not timed | 683.65 ± 0.8% | 99.25 ± 0.3% | not timed | not timed | 1591.12 ± 2.7% | | 1.00 | 2.33 | 16.06 |
| opt/fixed-length/too-big-ascii | 0 | 13812.74 ± 1.9% | not timed | not timed | 5938.24 ± 0.3% | 167.72 ± 0.1% | not timed | not timed | 13775.62 ± 0.1% | | 1.00 | 2.33 | 82.35 |
| opt/fixed-length/go33484-1 | 0 | 2656023.43 ± 1.9% | not timed | not timed | 1148765.24 ± 1.1% | 84508.67 ± 0.3% | not timed | not timed | 2654500.02 ± 2.2% | | 1.00 | 2.31 | 31.43 |
| opt/fixed-length/go33484-2 | 0 | 2658414.67 ± 0.1% | not timed | not timed | 1134158.08 ± 0.8% | 38407.53 ± 0.9% | not timed | not timed | 2658179.74 ± 0.1% | | 1.00 | 2.34 | 69.22 |
| opt/fixed-length/go33484-3 | 0 | 265834.68 ± 0.7% | not timed | not timed | 113329.18 ± 0.5% | 975.94 ± 0.1% | not timed | not timed | 265794.82 ± 0.5% | | 1.00 | 2.35 | 272.39 |
| opt/literal-alt/one-pattern | 1 | 643.04 ± 1.9% | not timed | not timed | 562.25 ± 0.1% | 0.57 ± 0.8% | not timed | not timed | 645.35 ± 1.9% | | 1.00 | 1.14 | 1135.80 |
| opt/onepass/fn-predicate | 916 | 493.89 ± 0.8% | not timed | not timed | 397.20 ± 0.2% | 253.80 ± 13.1% | not timed | not timed | 494.91 ± 0.5% | | 1.00 | 1.24 | 1.95 |
| opt/onepass/first-three-words-english | 35128 | 256.43 ± 3.7% | not timed | not timed | 252.60 ± 0.3% | 102.68 ± 8.4% | not timed | not timed | 255.94 ± 2.8% | | 1.00 | 1.02 | 2.50 |
| opt/prefilter/literal-english | 1 | 23796.51 ± 0.2% | not timed | not timed | 20366.04 ± 0.1% | 17339.23 ± 2.5% | not timed | not timed | 23807.95 ± 0.1% | | 1.00 | 1.17 | 1.37 |
| opt/prefilter/literal-casei-english | 1 | 13988.76 ± 0.0% | not timed | not timed | 4079.11 ± 0.0% | 42.35 ± 0.1% | not timed | not timed | 13989.55 ± 0.1% | | 1.00 | 3.43 | 330.32 |
| opt/prefilter/literal-russian | 1 | 24675.39 ± 0.1% | not timed | not timed | 20367.60 ± 0.1% | 3152.55 ± 0.2% | not timed | not timed | 24680.75 ± 0.4% | | 1.00 | 1.21 | 7.83 |
| opt/prefilter/literal-casei-russian | 1 | 8129.66 ± 0.1% | not timed | not timed | 3804.36 ± 0.0% | 42.62 ± 0.1% | not timed | not timed | 8130.78 ± 0.2% | | 1.00 | 2.14 | 190.74 |
| opt/prefilter/rust-functions | 948 | 6904.00 ± 4.8% | not timed | not timed | 10097.25 ± 0.3% | 2122.93 ± 0.8% | not timed | not timed | 6899.75 ± 1.1% | | 1.00 | 0.68 | 3.25 |
| opt/reverse-anchored/word-end | 1 | 40043069.55 ± 0.5% | not timed | not timed | 24384157.45 ± 0.2% | 66.93 ± 3.7% | not timed | not timed | 39905008.60 ± 0.2% | | 1.00 | 1.64 | 598247.12 |
| opt/reverse-inner/holmes | 2593 | 12025.31 ± 0.1% | not timed | not timed | 11862.36 ± 0.2% | 31.17 ± 0.4% | not timed | not timed | 11863.20 ± 0.1% | | 1.01 | 1.01 | 385.84 |
| opt/reverse-inner/email | 47 | 45508.18 ± 0.2% | not timed | not timed | 43848.09 ± 0.3% | 41.21 ± 1.0% | not timed | not timed | 45524.73 ± 0.9% | | 1.00 | 1.04 | 1104.28 |
| opt/reverse-inner/factored-prefix | 3542 | 613.62 ± 0.2% | not timed | not timed | 573.37 ± 0.1% | 16.48 ± 0.4% | not timed | not timed | 612.80 ± 0.1% | | 1.00 | 1.07 | 37.24 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31296.59 ± 0.4% | not timed | not timed | 590.04 ± 0.2% | 97.43 ± 0.2% | not timed | not timed | 31285.94 ± 0.4% | | 1.00 | 53.04 | 321.24 |
| opt/reverse-inner/no-quadratic-forward | 0 | 705.39 ± 1.8% | not timed | not timed | 273.88 ± 0.2% | 31.01 ± 0.3% | not timed | not timed | 704.00 ± 1.7% | | 1.00 | 2.58 | 22.75 |
| opt/reverse-suffix/holmes | 4073 | 11957.94 ± 0.1% | not timed | not timed | 10774.91 ± 0.3% | 31.00 ± 0.3% | not timed | not timed | 11957.65 ± 0.0% | | 1.00 | 1.11 | 385.71 |
| opt/reverse-suffix/no-quadratic | 0 | 31264.76 ± 0.1% | not timed | not timed | 592.71 ± 0.9% | 97.31 ± 0.1% | not timed | not timed | 31282.69 ± 0.7% | | 1.00 | 52.75 | 321.29 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 214.16 ± 2.3% | not timed | not timed | 201.48 ± 0.1% | 17.38 ± 21.5% | not timed | not timed | 214.62 ± 0.9% | | 1.00 | 1.06 | 12.32 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 216.71 ± 0.3% | not timed | not timed | 202.48 ± 0.1% | 19.02 ± 22.1% | not timed | not timed | 213.37 ± 7.4% | | 1.02 | 1.07 | 11.39 |
| reported/i1095-word-repetition/unicode-search | 512 | 256.98 ± 25.2% | not timed | not timed | 0.73 ± 0.1% | 139.86 ± 9.8% | not timed | not timed | 255.13 ± 25.1% | | 1.01 | 350.40 | 1.84 |
| reported/i1095-word-repetition/ascii-search | 256 | 318.63 ± 0.3% | not timed | not timed | 285.85 ± 0.1% | 133.65 ± 0.7% | not timed | not timed | 319.81 ± 0.4% | | 1.00 | 1.11 | 2.38 |
| reported/i13-subset-regex/original-ascii | 4094 | 11178.74 ± 3.7% | not timed | not timed | 4634.13 ± 1.8% | 14.35 ± 0.2% | not timed | not timed | 11454.81 ± 3.0% | | 0.98 | 2.41 | 779.08 |
| reported/i13-subset-regex/original-unicode | 4094 | 11177.30 ± 3.2% | not timed | not timed | 321.43 ± 2.3% | 14.37 ± 0.1% | not timed | not timed | 11465.78 ± 4.0% | | 0.97 | 34.77 | 777.80 |
| reported/i13-subset-regex/big-ascii | 1955 | 10822.15 ± 2.6% | not timed | not timed | 88.24 ± 3.8% | 12.30 ± 1.8% | not timed | not timed | 10703.27 ± 4.8% | | 1.01 | 122.64 | 880.08 |
| reported/i13-subset-regex/big-unicode | 1955 | 10659.30 ± 1.6% | not timed | not timed | 15.79 ± 54.8% | 12.29 ± 0.1% | not timed | not timed | 10682.43 ± 4.0% | | 1.00 | 675.04 | 867.10 |
| reported/i13-subset-regex/huge-ascii | 55 | 10171.78 ± 2.5% | not timed | not timed | 14.71 ± 0.2% | 11.21 ± 0.3% | not timed | not timed | 10230.25 ± 2.8% | | 0.99 | 691.31 | 907.31 |
| reported/i13-subset-regex/huge-unicode | 55 | 9995.36 ± 2.5% | not timed | not timed | 14.86 ± 0.7% | 11.23 ± 0.4% | not timed | not timed | 10099.24 ± 3.0% | | 0.99 | 672.55 | 889.91 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 8.04 ± 0.1% | not timed | not timed | 15.32 ± 0.1% | 11.23 ± 0.2% | not timed | not timed | 8.18 ± 0.2% | | 0.98 | 0.52 | 0.72 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 8.10 ± 0.1% | not timed | not timed | 14.76 ± 1.0% | 11.23 ± 1.2% | not timed | not timed | 8.10 ± 0.2% | | 1.00 | 0.55 | 0.72 |
| reported/i787-keywords/ascii | 5674 | 583.36 ± 1.8% | not timed | not timed | 124.96 ± 0.4% | 8.80 ± 1.7% | not timed | not timed | 579.95 ± 1.2% | | 1.01 | 4.67 | 66.31 |
| reported/i787-keywords/opt-ascii | 5674 | 583.42 ± 2.4% | not timed | not timed | 301.96 ± 0.5% | 14.53 ± 13.0% | not timed | not timed | 584.09 ± 9.3% | | 1.00 | 1.93 | 40.14 |
| slow/quadratic-regex-1x | 100 | 8.32 ± 0.3% | not timed | not timed | 6.10 ± 0.1% | 0.06 ± 0.6% | not timed | not timed | 8.28 ± 0.3% | | 1.00 | 1.36 | 142.65 |
| slow/quadratic-regex-2x | 199 | 3.76 ± 0.2% | not timed | not timed | 3.06 ± 0.1% | 0.02 ± 0.8% | not timed | not timed | 3.74 ± 0.2% | | 1.00 | 1.23 | 247.91 |
| slow/quadratic-haystack-1x | 100 | 33.05 ± 1.4% | not timed | not timed | 12.34 ± 0.1% | 1.21 ± 8.9% | not timed | not timed | 33.19 ± 2.3% | | 1.00 | 2.68 | 27.26 |
| slow/quadratic-haystack-2x | 200 | 30.15 ± 2.1% | not timed | not timed | 6.14 ± 0.1% | 0.64 ± 7.2% | not timed | not timed | 30.23 ± 0.7% | | 1.00 | 4.91 | 47.15 |
| unicode/codepoints/any-one | 1112064 | 399.46 ± 4.7% | not timed | not timed | 252.52 ± 0.3% | 24.19 ± 18.7% | not timed | not timed | 399.23 ± 2.0% | | 1.00 | 1.58 | 16.51 |
| unicode/codepoints/any-all | 4382592 | 277.54 ± 0.2% | not timed | not timed | 257.84 ± 0.7% | 163.73 ± 0.1% | not timed | not timed | 277.84 ± 0.2% | | 1.00 | 1.08 | 1.70 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.66 ± 3.7% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 615.54 ± 1.0% | not timed | not timed | 587.32 ± 0.3% | 178.69 ± 1.8% | not timed | not timed | 616.16 ± 0.3% | | 1.00 | 1.05 | 3.44 |
| unicode/overlapping-words/ascii | 6156 | 64.80 ± 0.5% | not timed | not timed | 50.05 ± 0.2% | 5.18 ± 2.8% | not timed | not timed | 65.00 ± 0.4% | | 1.00 | 1.29 | 12.52 |
| unicode/overlapping-words/english | 6156 | 32.84 ± 3.6% | not timed | not timed | 7.15 ± 0.1% | 3.14 ± 0.6% | not timed | not timed | 32.37 ± 4.1% | | 1.01 | 4.59 | 10.45 |
| unicode/overlapping-words/russian | 5710 | 13.89 ± 5.8% | not timed | not timed | 6.03 ± 0.1% | 8.35 ± 11.6% | not timed | not timed | 13.82 ± 0.2% | | 1.00 | 2.30 | 1.66 |
| unicode/word/boundary-any-english | 450561 | 143.45 ± 0.9% | not timed | not timed | 86.44 ± 0.2% | 16.99 ± 18.1% | not timed | not timed | 143.57 ± 2.2% | | 1.00 | 1.66 | 8.45 |
| unicode/word/boundary-long-english | 3466 | 624.96 ± 0.2% | not timed | not timed | 581.12 ± 0.1% | 42.50 ± 0.6% | not timed | not timed | 625.22 ± 0.2% | | 1.00 | 1.08 | 14.70 |
| unicode/word/around-holmes-english | 27 | 22423.03 ± 0.0% | not timed | not timed | 20164.85 ± 0.0% | 29.14 ± 0.4% | not timed | not timed | 22408.81 ± 0.2% | | 1.00 | 1.11 | 769.45 |
| wild/bibleref/long | 874 | 588.82 ± 0.2% | not timed | not timed | 567.45 ± 0.3% | 9.24 ± 0.2% | not timed | not timed | 591.51 ± 0.1% | | 1.00 | 1.04 | 63.75 |
| wild/bibleref/short | 30 | 36.64 ± 2.4% | not timed | not timed | 37.94 ± 0.3% | 20.08 ± 13.1% | not timed | not timed | 36.96 ± 2.0% | | 0.99 | 0.97 | 1.82 |
| wild/bibleref/line | 874 | 554.94 ± 2.2% | not timed | not timed | 266.82 ± 0.2% | 11.07 ± 2.0% | not timed | not timed | 555.69 ± 0.3% | | 1.00 | 2.08 | 50.11 |
| wild/caddy/caddy | 6 | 550.11 ± 1.3% | not timed | not timed | 295.40 ± 0.0% | 83.44 ± 7.3% | not timed | not timed | 550.07 ± 3.7% | | 1.00 | 1.86 | 6.59 |
| wild/dot-star-capture/rust-src-tools | 6 | 1552.22 ± 9.1% | not timed | not timed | 381.92 ± 0.8% | 17.75 ± 0.3% | not timed | not timed | 1558.15 ± 6.2% | | 1.00 | 4.06 | 87.44 |
| wild/ruff/noqa | 84 | 545.35 ± 0.2% | not timed | not timed | 504.45 ± 0.3% | 22.14 ± 1.6% | not timed | not timed | 545.56 ± 0.2% | | 1.00 | 1.08 | 24.63 |
| wild/ruff/unnecessary-coding-comment | 16 | 1055.65 ± 1.5% | not timed | not timed | 718.70 ± 1.9% | 172.33 ± 12.5% | not timed | not timed | 1055.00 ± 5.8% | | 1.00 | 1.47 | 6.13 |
| wild/ruff/string-quote-prefix | 2972 | 1627.44 ± 4.6% | not timed | not timed | 539.89 ± 4.6% | 372.48 ± 25.8% | not timed | not timed | 1606.35 ± 6.9% | | 1.01 | 3.01 | 4.37 |
| wild/ruff/space-around-operator | 1224378 | 291.35 ± 1.9% | not timed | not timed | 233.51 ± 0.3% | 22.73 ± 1.5% | not timed | not timed | 291.34 ± 1.7% | | 1.00 | 1.25 | 12.82 |
| wild/ruff/shebang | 282 | 1140.86 ± 5.0% | not timed | not timed | 390.40 ± 1.6% | 137.29 ± 10.9% | not timed | not timed | 1153.68 ± 4.9% | | 0.99 | 2.92 | 8.31 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15879.99 ± 2.5% | not timed | not timed | 14531.21 ± 0.2% | 8563.31 ± 1.3% | not timed | not timed | 15891.02 ± 0.1% | | 1.00 | 1.09 | 1.85 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15298.57 ± 0.8% | not timed | not timed | 14093.47 ± 0.2% | 8141.33 ± 0.3% | not timed | not timed | 15302.06 ± 0.2% | | 1.00 | 1.09 | 1.88 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15524.26 ± 1.4% | not timed | not timed | 14430.39 ± 0.4% | 8361.76 ± 0.8% | not timed | not timed | 15530.26 ± 0.4% | | 1.00 | 1.08 | 1.86 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9764.04 ± 5.3% | not timed | not timed | 14430.07 ± 0.2% | 8347.03 ± 20.2% | not timed | not timed | 9773.66 ± 0.3% | | 1.00 | 0.68 | 1.17 |
| wild/url/search | 234965 | 480.06 ± 3.7% | not timed | not timed | 76.53 ± 0.8% | 3.01 ± 1.2% | not timed | not timed | 479.17 ± 2.6% | | 1.00 | 6.27 | 159.68 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 16.4% | not timed | not timed | 0.01 ± 1.8% | 0.01 ± 28.9% | not timed | not timed | 0.03 ± 2.9% | | 0.99 | 3.20 | 3.45 |
| dictionary/compile/english-15 | 1 | 0.38 ± 9.7% | not timed | not timed | 0.08 ± 1.2% | 0.15 ± 17.5% | not timed | not timed | 0.41 ± 13.0% | | 0.93 | 4.81 | 2.59 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.30 ± 16.2% | not timed | not timed | 0.02 ± 1.2% | 46.16 ± 10.3% | not timed | not timed | 0.30 ± 14.0% | | 0.98 | 13.22 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 64.63 ± 5.8% | not timed | not timed | 12.54 ± 0.3% | 77.98 ± 16.6% | not timed | not timed | 64.79 ± 9.6% | | 1.00 | 5.15 | 0.83 |
| reported/i787-keywords/compile | 1 | 41.09 ± 8.6% | not timed | not timed | 2.63 ± 0.8% | 22.09 ± 20.8% | not timed | not timed | 40.92 ± 1.9% | | 1.00 | 15.60 | 1.86 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 510.55 ± 2.8% | not timed | not timed | 144.78 ± 0.3% | 740.07 ± 19.1% | not timed | not timed | 522.80 ± 9.3% | | 0.98 | 3.53 | 0.69 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 56.01 ± 6.0% | not timed | not timed | 4.94 ± 0.8% | 57.97 ± 14.5% | not timed | not timed | 57.89 ± 4.9% | | 0.97 | 11.33 | 0.97 |
| unicode/compile/one-letter | 53 | 8.21 ± 12.9% | not timed | not timed | 5.53 ± 0.4% | 88.83 ± 6.3% | not timed | not timed | 8.30 ± 9.3% | | 0.99 | 1.48 | 0.0925 |
| unicode/compile/fifty-letters | 1 | 1.33 ± 14.2% | not timed | not timed | 0.11 ± 1.1% | 85.90 ± 12.5% | not timed | not timed | 1.37 ± 2.1% | | 0.97 | 11.68 | 0.0155 |
| unicode/compile/fifty-letters-ascii | 1 | 300.53 ± 3.7% | not timed | not timed | 60.02 ± 0.1% | 240.53 ± 11.6% | not timed | not timed | 308.03 ± 2.3% | | 0.98 | 5.01 | 1.25 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 448.39 ± 3.4% | not timed | not timed | 44.52 ± 0.3% | 859.65 ± 1.7% | not timed | not timed | 459.36 ± 4.0% | | 0.98 | 10.07 | 0.52 |
| unicode/compile/match-every-line-ascii | 4 | 847.93 ± 4.0% | not timed | not timed | 182.38 ± 0.4% | 821.26 ± 11.3% | not timed | not timed | 869.41 ± 3.2% | | 0.98 | 4.65 | 1.03 |
| unicode/compile/negated-class-matches-codepoint | 1 | 403.03 ± 2.7% | not timed | not timed | 47.33 ± 0.9% | 1591.66 ± 5.5% | not timed | not timed | 410.53 ± 3.2% | | 0.98 | 8.52 | 0.25 |
| wild/bibleref/compile | 3 | 7.46 ± 3.0% | not timed | not timed | 2.41 ± 0.2% | 45.69 ± 14.1% | not timed | not timed | 7.46 ± 7.9% | | 1.00 | 3.10 | 0.16 |
| wild/url/compile | 1 | 0.72 ± 7.1% | not timed | not timed | 0.16 ± 0.6% | 0.58 ± 26.9% | not timed | not timed | 0.72 ± 1.0% | | 1.01 | 4.58 | 1.24 |

