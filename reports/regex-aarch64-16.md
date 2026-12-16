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
| literal: a word | 217 | 21746.18 ± 0.0% | 12546.23 ± 0.0% | 35.04 ± 0.1% | 19140.59 ± 0.1% | 12258.89 ± 2.4% | 20.68 ± 0.2% | 122.62 ± 0.1% | 21746.69 ± 0.0% | 1.73 | 1.00 | 1.14 | 1.77 |
| literal: a word that is not there | 0 | 24677.73 ± 0.1% | 11892.48 ± 0.2% | 35.12 ± 0.1% | 20377.28 ± 0.0% | 28738.84 ± 0.2% | 20.51 ± 0.0% | 117.76 ± 0.1% | 24689.58 ± 0.0% | 2.08 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7109.59 ± 0.5% | 2160.94 ± 2.0% | 17.86 ± 0.3% | 3843.89 ± 0.2% | 29.67 ± 4.0% | 5.91 ± 0.0% | 8.30 ± 4.0% | 7097.66 ± 0.9% | 3.29 | 1.00 | 1.85 | 239.63 |
| literal: a word in any case | 217 | 14224.55 ± 0.1% | 2351.82 ± 1.9% | 26.01 ± 0.3% | 3842.64 ± 0.0% | 56.29 ± 0.6% | refused | differs | 14226.22 ± 0.0% | 6.05 | 1.00 | 3.70 | 252.69 |
| literal: an href attribute | 33 | 19097.18 ± 0.1% | 628.56 ± 0.5% | 33.64 ± 0.1% | 17999.43 ± 0.5% | 2255.24 ± 1.9% | 15.68 ± 0.2% | 110.23 ± 0.1% | 19107.05 ± 0.2% | 30.38 | 1.00 | 1.06 | 8.47 |
| literal: a word, second text | 123 | 22702.86 ± 0.1% | 6830.48 ± 1.4% | 34.90 ± 0.1% | 18948.37 ± 0.1% | 9581.65 ± 2.9% | 23.14 ± 0.1% | 107.90 ± 1.2% | 22702.38 ± 0.1% | 3.32 | 1.00 | 1.20 | 2.37 |
| class: two capitalized words | 1331 | 1267.79 ± 0.6% | 626.32 ± 0.3% | 32.87 ± 0.1% | 570.70 ± 0.4% | 51.56 ± 15.4% | 17.20 ± 0.3% | 96.72 ± 0.7% | 1273.64 ± 1.2% | 2.02 | 1.00 | 2.22 | 24.59 |
| class: a word that ends in ing | 3399 | 591.54 ± 0.4% | 593.31 ± 0.4% | 23.54 ± 0.2% | 534.51 ± 0.3% | 37.59 ± 11.1% | 9.28 ± 0.1% | 27.75 ± 0.4% | 594.76 ± 0.4% | 1.00 | 0.99 | 1.11 | 15.74 |
| class: a word in capitals | 2332 | 1792.41 ± 1.5% | 625.02 ± 0.4% | 34.58 ± 0.1% | 557.76 ± 1.6% | 55.05 ± 6.9% | 19.70 ± 0.2% | 117.95 ± 0.8% | 1798.53 ± 1.8% | 2.87 | 1.00 | 3.21 | 32.56 |
| class: a number | 8288 | 3483.88 ± 0.3% | 844.60 ± 0.1% | 34.49 ± 0.1% | 1970.56 ± 0.2% | 51.64 ± 17.3% | 0.65 ± 0.0% | 83.19 ± 0.3% | 3481.92 ± 1.1% | 4.12 | 1.00 | 1.77 | 67.47 |
| class: two capitalized words, second text | 5359 | 544.41 ± 0.8% | 546.32 ± 0.3% | 30.29 ± 0.1% | 478.87 ± 0.2% | 45.13 ± 9.0% | 19.15 ± 0.3% | 89.25 ± 0.5% | 544.79 ± 1.6% | 1.00 | 1.00 | 1.14 | 12.06 |
| other: a word between two words | 6104 | 798.14 ± 0.2% | 630.23 ± 0.2% | 30.31 ± 0.1% | 781.42 ± 0.6% | 142.74 ± 6.8% | 13.18 ± 0.0% | 98.76 ± 0.2% | 798.79 ± 0.7% | 1.27 | 1.00 | 1.02 | 5.59 |
| other: a number before a unit, second text | 1481 | 7786.16 ± 0.7% | 1397.41 ± 0.6% | 33.34 ± 0.1% | 7545.66 ± 0.4% | 52.59 ± 7.1% | 20.53 ± 0.1% | 93.23 ± 1.1% | 7768.15 ± 0.9% | 5.57 | 1.00 | 1.03 | 148.06 |
| other: a heading's start tag | 110 | 16174.84 ± 0.1% | 753.80 ± 0.4% | 34.56 ± 0.1% | 1762.37 ± 0.7% | 1672.49 ± 8.5% | 18.93 ± 0.3% | 123.67 ± 0.0% | 16164.00 ± 0.1% | 21.46 | 1.00 | 9.18 | 9.67 |
| other: a whole word | 217 | 18879.53 ± 0.3% | 619.27 ± 0.2% | 35.38 ± 0.2% | 16258.81 ± 0.1% | 65.56 ± 4.4% | 17.55 ± 0.4% | 76.89 ± 0.1% | 18872.99 ± 0.2% | 30.49 | 1.00 | 1.16 | 287.96 |
| other: a line's first word, second text | 3716 | 3437.66 ± 4.3% | 621.44 ± 0.2% | 39.71 ± 0.1% | 2233.40 ± 0.2% | 86.88 ± 2.2% | refused | refused | 3513.72 ± 2.3% | 5.53 | 0.98 | 1.54 | 39.57 |
| other: fourteen octets before an x | 87 | 28771.39 ± 0.2% | 336.82 ± 0.1% | 10.31 ± 0.2% | 4442.28 ± 0.1% | 13.26 ± 0.4% | differs | 25.73 ± 0.3% | 28781.34 ± 0.2% | 85.42 | 1.00 | 6.48 | 2170.07 |
| other: a Greek word | 21815 | 542.63 ± 0.2% | 411.70 ± 0.2% | 48.39 ± 0.1% | 302.06 ± 0.1% | 67.65 ± 6.8% | differs | refused | 543.05 ± 0.4% | 1.32 | 1.00 | 1.80 | 8.02 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.76 ± 0.3% | 33.76 ± 0.2% | 1.30 ± 0.2% | 18.96 ± 0.2% | 3.44 ± 0.1% | differs | 5.74 ± 0.7% | 33.82 ± 0.4% | 1.00 | 1.00 | 1.78 | 9.82 |
| a UUID | 32895 | 28.37 ± 0.2% | 28.42 ± 0.0% | 1.10 ± 0.3% | 14.43 ± 0.1% | 3.47 ± 0.3% | 0.81 ± 0.0% | 4.67 ± 0.6% | 28.34 ± 0.3% | 1.00 | 1.00 | 1.97 | 8.18 |
| an IPv4 address | 33176 | 44.86 ± 0.4% | 44.90 ± 0.3% | 2.98 ± 0.1% | 28.29 ± 0.0% | 8.33 ± 0.2% | differs | 5.78 ± 0.5% | 44.80 ± 0.6% | 1.00 | 1.00 | 1.59 | 5.39 |
| a date and time | 32954 | 39.43 ± 0.3% | 39.48 ± 0.4% | 2.18 ± 0.1% | 20.71 ± 0.2% | 9.29 ± 0.1% | 1.36 ± 0.2% | 9.79 ± 0.5% | 39.49 ± 0.4% | 1.00 | 1.00 | 1.90 | 4.25 |
| a field path | 32606 | 37.71 ± 0.1% | 37.76 ± 0.3% | 1.49 ± 0.1% | 22.32 ± 0.7% | 4.30 ± 0.2% | differs | 3.79 ± 1.1% | 37.74 ± 0.4% | 1.00 | 1.00 | 1.69 | 8.78 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 14.41 ± 0.2% | 14.49 ± 0.2% | 14.48 ± 0.2% | 13.82 ± 0.1% | 6.63 ± 3.9% | 1.03 ± 0.5% | none | 14.49 ± 0.3% | 0.99 | 0.99 | 1.04 | 2.17 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 243.61 ± 0.3% | 243.32 ± 1.6% | 288.50 ± 0.1% | 109.48 ± 0.4% | 291.11 ± 1.0% | 578.70 ± 1.5% | 5187.50 ± 0.7% | 243.25 ± 0.7% | 1.00 | 1.00 | 2.23 | 0.84 |
| a UUID | 62 | 165.52 ± 0.1% | 165.53 ± 0.2% | 185.44 ± 0.1% | 55.74 ± 1.3% | 134.25 ± 17.4% | 215.91 ± 2.4% | 6249.71 ± 1.1% | 165.56 ± 0.2% | 1.00 | 1.00 | 2.97 | 1.23 |
| an IPv4 address | 29 | 494.68 ± 0.5% | 494.10 ± 0.5% | 727.22 ± 0.2% | 97.11 ± 1.0% | 179.85 ± 1.4% | 356.86 ± 0.6% | 10070.70 ± 2.7% | 492.82 ± 1.0% | 1.00 | 1.00 | 5.09 | 2.75 |
| a date and time | 56 | 323.73 ± 0.5% | 323.77 ± 0.3% | 408.77 ± 0.4% | 91.00 ± 0.9% | 188.60 ± 1.5% | 386.56 ± 0.2% | 6986.12 ± 2.0% | 323.95 ± 0.4% | 1.00 | 1.00 | 3.56 | 1.72 |
| a field path | 39 | 240.16 ± 0.6% | 239.83 ± 0.3% | 283.61 ± 0.3% | 100.24 ± 1.5% | 268.79 ± 0.8% | 593.73 ± 1.0% | 6697.78 ± 1.3% | 239.79 ± 0.4% | 1.00 | 1.00 | 2.40 | 0.89 |
| literal: a word | 7 | 658.83 ± 0.1% | 698.54 ± 1.0% | 1252.46 ± 0.0% | 644.54 ± 1.7% | 852.28 ± 1.5% | 1187.32 ± 0.3% | 34292.70 ± 0.9% | 658.27 ± 0.3% | 0.94 | 1.00 | 1.02 | 0.77 |
| literal: a word that is not there | 8 | 623.58 ± 0.4% | 667.60 ± 1.4% | 1152.43 ± 0.0% | 581.94 ± 0.1% | 807.94 ± 0.7% | 1108.65 ± 0.3% | 33515.11 ± 0.2% | 624.11 ± 0.2% | 0.93 | 1.00 | 1.07 | 0.77 |
| literal: one of four words | 26 | 257.39 ± 0.1% | 403.11 ± 0.4% | 544.83 ± 0.1% | 54.74 ± 1.5% | 324.33 ± 0.8% | 433.94 ± 1.3% | 21810.36 ± 1.9% | 257.69 ± 0.3% | 0.64 | 1.00 | 4.70 | 0.79 |
| literal: a word in any case | 11 | 507.88 ± 0.2% | 539.00 ± 0.6% | 825.39 ± 0.1% | 18.16 ± 1.8% | 887.78 ± 0.7% | refused | 29482.49 ± 2.8% | 507.95 ± 0.1% | 0.94 | 1.00 | 27.97 | 0.57 |
| literal: an href attribute | 12 | 348.96 ± 0.1% | 359.07 ± 0.2% | 469.50 ± 0.2% | 43.96 ± 2.9% | 650.67 ± 0.8% | 956.95 ± 0.3% | 26787.32 ± 0.1% | 349.11 ± 0.0% | 0.97 | 1.00 | 7.94 | 0.54 |
| literal: a word, second text | 10 | 569.98 ± 0.6% | 609.66 ± 1.3% | 1001.65 ± 1.1% | 528.15 ± 0.3% | 713.15 ± 1.7% | 984.07 ± 0.4% | 32350.06 ± 0.1% | 570.05 ± 1.0% | 0.93 | 1.00 | 1.08 | 0.80 |
| class: two capitalized words | 23 | 512.60 ± 0.2% | 552.82 ± 0.1% | 841.41 ± 0.1% | 126.52 ± 0.4% | 675.01 ± 1.1% | 905.50 ± 0.4% | 8713.54 ± 0.5% | 513.06 ± 0.2% | 0.93 | 1.00 | 4.05 | 0.76 |
| class: a word that ends in ing | 9 | 614.86 ± 0.2% | 693.43 ± 0.7% | 1269.15 ± 0.1% | 168.39 ± 0.7% | 985.66 ± 2.0% | 1404.24 ± 0.6% | 21313.38 ± 0.3% | 614.85 ± 0.1% | 0.89 | 1.00 | 3.65 | 0.62 |
| class: a word in capitals | 16 | 581.71 ± 0.2% | 630.60 ± 0.4% | 1101.01 ± 0.1% | 171.76 ± 1.1% | 983.05 ± 1.5% | 1274.07 ± 0.6% | 11344.12 ± 0.5% | 582.01 ± 0.2% | 0.92 | 1.00 | 3.39 | 0.59 |
| class: a number | 6 | 728.07 ± 0.2% | 806.52 ± 0.5% | 1701.82 ± 0.1% | 47.02 ± 0.9% | 1804.24 ± 1.3% | 2209.61 ± 1.1% | 29752.34 ± 0.5% | 728.85 ± 0.2% | 0.90 | 1.00 | 15.48 | 0.40 |
| class: two capitalized words, second text | 23 | 512.39 ± 0.1% | 551.26 ± 0.5% | 841.71 ± 0.1% | 128.64 ± 2.7% | 672.00 ± 1.4% | 922.92 ± 1.1% | 8709.80 ± 0.1% | 512.47 ± 0.1% | 0.93 | 1.00 | 3.98 | 0.76 |
| other: a word between two words | 13 | 573.91 ± 0.2% | 593.28 ± 0.5% | 945.21 ± 0.1% | 169.43 ± 0.8% | 661.51 ± 2.7% | 1001.03 ± 0.2% | 19911.87 ± 0.4% | 573.35 ± 0.2% | 0.97 | 1.00 | 3.39 | 0.87 |
| other: a number before a unit, second text | 15 | 437.39 ± 0.4% | 481.23 ± 0.5% | 704.39 ± 0.1% | 44.55 ± 0.1% | 844.18 ± 0.9% | 1125.23 ± 1.0% | 20571.54 ± 0.5% | 437.53 ± 0.4% | 0.91 | 1.00 | 9.82 | 0.52 |
| other: a heading's start tag | 13 | 369.90 ± 0.2% | 376.21 ± 0.3% | 499.44 ± 0.1% | 42.13 ± 0.8% | 806.60 ± 0.9% | 1091.68 ± 0.5% | 23604.68 ± 0.4% | 370.05 ± 0.1% | 0.98 | 1.00 | 8.78 | 0.46 |
| other: a whole word | 11 | 590.25 ± 0.3% | 621.37 ± 1.0% | 1023.55 ± 0.4% | 147.91 ± 1.7% | 745.47 ± 2.4% | 1012.66 ± 2.0% | 33898.75 ± 0.4% | 590.21 ± 1.0% | 0.95 | 1.00 | 3.99 | 0.79 |
| other: a line's first word, second text | 17 | 596.29 ± 1.0% | 635.64 ± 1.0% | 1091.84 ± 0.1% | 166.36 ± 0.6% | 917.89 ± 1.6% | refused | refused | 596.60 ± 0.8% | 0.94 | 1.00 | 3.58 | 0.65 |
| other: fourteen octets before an x | 16 | 127.17 ± 0.2% | 171.98 ± 0.9% | 199.19 ± 0.1% | 16.00 ± 0.2% | 590.71 ± 2.0% | 496.22 ± 0.3% | 16730.43 ± 1.4% | 127.17 ± 0.3% | 0.74 | 1.00 | 7.95 | 0.22 |
| other: a Greek word | 8 | 477.16 ± 0.9% | 670.36 ± 0.8% | 1243.17 ± 0.8% | 53.96 ± 0.4% | 1804.55 ± 2.6% | 2065.99 ± 0.5% | refused | 477.71 ± 0.9% | 0.71 | 1.00 | 8.84 | 0.26 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22269.15 ± 0.2% | not timed | not timed | 17714.94 ± 0.2% | 3160.00 ± 21.1% | not timed | not timed | 22303.51 ± 0.2% | | 1.00 | 1.26 | 7.05 |
| 01-literal/sherlock-casei-en | 522 | 14013.65 ± 0.2% | not timed | not timed | 3615.90 ± 0.1% | 41.85 ± 0.7% | not timed | not timed | 14014.32 ± 0.1% | | 1.00 | 3.88 | 334.85 |
| 01-literal/sherlock-ru | 724 | 22279.09 ± 0.5% | not timed | not timed | 17920.40 ± 0.1% | 1926.24 ± 4.1% | not timed | not timed | 22315.75 ± 0.2% | | 1.00 | 1.24 | 11.57 |
| 01-literal/sherlock-casei-ru | 746 | 6165.38 ± 0.3% | not timed | not timed | 3400.32 ± 0.7% | 42.41 ± 1.6% | not timed | not timed | 6175.91 ± 0.2% | | 1.00 | 1.81 | 145.39 |
| 01-literal/sherlock-zh | 30 | 22919.50 ± 0.2% | not timed | not timed | 19788.84 ± 0.3% | 2588.21 ± 33.9% | not timed | not timed | 22922.67 ± 0.1% | | 1.00 | 1.16 | 8.86 |
| 02-literal-alternate/sherlock-en | 714 | 6900.85 ± 1.1% | not timed | not timed | 3804.79 ± 0.1% | 22.56 ± 11.2% | not timed | not timed | 6911.66 ± 0.2% | | 1.00 | 1.81 | 305.84 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2539.56 ± 6.6% | not timed | not timed | 796.89 ± 0.3% | 14.23 ± 0.6% | not timed | not timed | 2543.31 ± 5.3% | | 1.00 | 3.19 | 178.42 |
| 02-literal-alternate/sherlock-ru | 899 | 5754.78 ± 0.9% | not timed | not timed | 3193.31 ± 1.2% | 29.76 ± 0.3% | not timed | not timed | 5832.34 ± 0.3% | | 0.99 | 1.80 | 193.37 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2161.79 ± 4.6% | not timed | not timed | 1267.84 ± 1.1% | 11.96 ± 0.3% | not timed | not timed | 2198.38 ± 4.2% | | 0.98 | 1.71 | 180.78 |
| 02-literal-alternate/sherlock-zh | 207 | 7610.16 ± 0.2% | not timed | not timed | 3964.42 ± 0.1% | 42.17 ± 0.2% | not timed | not timed | 7616.17 ± 0.1% | | 1.00 | 1.92 | 180.48 |
| 03-date/ascii | 111817 | 142.30 ± 1.4% | not timed | not timed | 106.02 ± 0.2% | 0.29 ± 4.2% | not timed | not timed | 142.51 ± 1.4% | | 1.00 | 1.34 | 486.44 |
| 04-ruff-noqa/real | 84 | 544.43 ± 0.0% | not timed | not timed | 498.80 ± 0.4% | 23.53 ± 1.4% | not timed | not timed | 545.68 ± 0.2% | | 1.00 | 1.09 | 23.13 |
| 04-ruff-noqa/tweaked | 44 | 1028.84 ± 2.6% | not timed | not timed | 511.22 ± 3.0% | 472.37 ± 1.3% | not timed | not timed | 1039.59 ± 2.2% | | 0.99 | 2.01 | 2.18 |
| 05-lexer-veryl/single | 124800 | 6.58 ± 0.7% | not timed | not timed | 6.46 ± 0.3% | 0.30 ± 5.3% | not timed | not timed | 6.60 ± 11.9% | | 1.00 | 1.02 | 21.59 |
| 06-cloud-flare-redos/original | 107 | 471.08 ± 0.1% | not timed | not timed | 232.54 ± 0.1% | 29.11 ± 0.4% | not timed | not timed | 471.15 ± 0.1% | | 1.00 | 2.03 | 16.18 |
| 06-cloud-flare-redos/simplified-short | 102 | 471.88 ± 0.2% | not timed | not timed | 238.97 ± 0.3% | 31.20 ± 0.9% | not timed | not timed | 470.83 ± 0.4% | | 1.00 | 1.97 | 15.13 |
| 06-cloud-flare-redos/simplified-long | 10000 | 578.73 ± 0.1% | not timed | not timed | 266.68 ± 0.1% | 32.93 ± 0.1% | not timed | not timed | 578.76 ± 0.1% | | 1.00 | 2.17 | 17.57 |
| 07-unicode-character-data/parse-line | 558784 | 297.45 ± 0.5% | not timed | not timed | 202.17 ± 0.1% | 57.39 ± 6.4% | not timed | not timed | 294.77 ± 2.2% | | 1.01 | 1.47 | 5.18 |
| 08-words/all-english | 56691 | 144.34 ± 1.0% | not timed | not timed | 86.68 ± 0.3% | 16.35 ± 2.1% | not timed | not timed | 144.57 ± 1.0% | | 1.00 | 1.67 | 8.83 |
| 08-words/long-english | 839 | 638.01 ± 0.3% | not timed | not timed | 578.86 ± 0.2% | 42.21 ± 2.0% | not timed | not timed | 638.11 ± 0.1% | | 1.00 | 1.10 | 15.12 |
| 09-aws-keys/full | 0 | 1085.80 ± 0.2% | not timed | not timed | 521.80 ± 0.2% | 77.12 ± 0.2% | not timed | not timed | 1087.60 ± 0.2% | | 1.00 | 2.08 | 14.08 |
| 09-aws-keys/quick | 0 | 1244.23 ± 5.4% | not timed | not timed | 1077.21 ± 3.5% | 548.53 ± 0.8% | not timed | not timed | 1208.06 ± 5.1% | | 1.03 | 1.16 | 2.27 |
| 10-bounded-repeat/letters-en | 1833 | 686.74 ± 2.4% | not timed | not timed | 578.97 ± 1.4% | 26.66 ± 0.7% | not timed | not timed | 688.82 ± 1.1% | | 1.00 | 1.19 | 25.76 |
| 10-bounded-repeat/letters-ru | 3475 | 572.06 ± 2.7% | not timed | not timed | 524.91 ± 7.4% | 29.14 ± 30.2% | not timed | not timed | 572.95 ± 5.2% | | 1.00 | 1.09 | 19.63 |
| 10-bounded-repeat/context | 53 | 135.11 ± 2.8% | not timed | not timed | 80.12 ± 1.1% | 26.51 ± 0.6% | not timed | not timed | 136.57 ± 2.5% | | 0.99 | 1.69 | 5.10 |
| 10-bounded-repeat/capitals | 11 | 650.15 ± 7.9% | not timed | not timed | 588.77 ± 1.3% | 46.31 ± 0.3% | not timed | not timed | 655.91 ± 7.4% | | 0.99 | 1.10 | 14.04 |
| 11-unstructured-to-json/extract | 600 | 113.10 ± 0.8% | not timed | not timed | 86.60 ± 0.1% | 58.64 ± 0.8% | not timed | not timed | 113.79 ± 0.3% | | 0.99 | 1.31 | 1.93 |
| 12-dictionary/single | 1 | 582.02 ± 2.2% | not timed | not timed | 545.71 ± 0.1% | 0.60 ± 0.1% | not timed | not timed | 582.99 ± 1.8% | | 1.00 | 1.07 | 977.67 |
| 14-quadratic/1x | 100 | 33.09 ± 0.6% | not timed | not timed | 12.38 ± 0.1% | 1.17 ± 1.4% | not timed | not timed | 33.21 ± 0.9% | | 1.00 | 2.67 | 28.20 |
| 14-quadratic/2x | 200 | 30.35 ± 1.0% | not timed | not timed | 6.14 ± 0.1% | 0.63 ± 1.5% | not timed | not timed | 30.33 ± 0.8% | | 1.00 | 4.94 | 47.80 |
| 14-quadratic/10x | 1000 | 17.63 ± 0.5% | not timed | not timed | 1.21 ± 0.1% | 0.14 ± 1.3% | not timed | not timed | 17.63 ± 0.4% | | 1.00 | 14.58 | 128.28 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.38 ± 0.7% | not timed | not timed | 0.39 ± 0.4% | 0.74 ± 0.9% | not timed | not timed | 1.37 ± 0.9% | | 1.01 | 3.52 | 1.85 |
| 04-ruff-noqa/compile-real | 1 | 117.32 ± 0.3% | not timed | not timed | 16.22 ± 0.5% | 194.21 ± 0.8% | not timed | not timed | 117.25 ± 0.3% | | 1.00 | 7.23 | 0.60 |
| 05-lexer-veryl/compile-single | 1 | 16.79 ± 0.8% | not timed | not timed | 3.12 ± 0.4% | 9.05 ± 2.2% | not timed | not timed | 16.83 ± 1.3% | | 1.00 | 5.37 | 1.85 |
| 07-unicode-character-data/compile | 1 | 135.84 ± 0.9% | not timed | not timed | 32.60 ± 0.2% | 49.95 ± 0.7% | not timed | not timed | 136.08 ± 1.2% | | 1.00 | 4.17 | 2.72 |
| 09-aws-keys/compile-full | 1 | 65.85 ± 0.8% | not timed | not timed | 9.62 ± 0.5% | 32.11 ± 1.1% | not timed | not timed | 66.01 ± 0.4% | | 1.00 | 6.84 | 2.05 |
| 09-aws-keys/compile-quick | 1 | 215.16 ± 0.5% | not timed | not timed | 58.07 ± 0.5% | 182.12 ± 1.7% | not timed | not timed | 215.11 ± 0.9% | | 1.00 | 3.71 | 1.18 |
| 10-bounded-repeat/compile-context | 1 | 82.12 ± 1.1% | not timed | not timed | 12.56 ± 0.3% | 21.76 ± 1.1% | not timed | not timed | 82.94 ± 0.2% | | 0.99 | 6.54 | 3.77 |
| 10-bounded-repeat/compile-capitals | 1 | 100.40 ± 1.0% | not timed | not timed | 9.18 ± 0.5% | 31.73 ± 1.7% | not timed | not timed | 100.12 ± 1.1% | | 1.00 | 10.93 | 3.16 |
| 11-unstructured-to-json/compile | 1 | 206.42 ± 0.9% | not timed | not timed | 51.73 ± 0.5% | 94.04 ± 1.9% | not timed | not timed | 207.70 ± 1.1% | | 0.99 | 3.99 | 2.20 |
| 12-dictionary/compile-single | 1 | 0.41 ± 1.9% | not timed | not timed | 0.08 ± 0.5% | 0.12 ± 16.5% | not timed | not timed | 0.41 ± 1.1% | | 0.99 | 5.13 | 3.37 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.71 ± 1.2% | not timed | not timed | 7.73 ± 0.3% | 0.80 ± 14.8% | not timed | not timed | 9.74 ± 1.5% | | 1.00 | 1.26 | 12.08 |
| dictionary/search/english-10 | 690 | 466.36 ± 6.7% | not timed | not timed | 195.78 ± 2.1% | 0.01 ± 0.1% | not timed | not timed | 466.19 ± 6.6% | | 1.00 | 2.38 | 42825.14 |
| dictionary/search/english-15 | 15 | 584.13 ± 4.3% | not timed | not timed | 544.71 ± 0.1% | 0.54 ± 2.5% | not timed | not timed | 585.25 ± 1.7% | | 1.00 | 1.07 | 1081.41 |
| folly/awyer-inn-busted | 1 | 32906.23 ± 0.2% | not timed | not timed | 148.84 ± 0.1% | 58.62 ± 0.1% | not timed | not timed | 32883.17 ± 0.3% | | 1.00 | 221.08 | 561.30 |
| folly/literal-never-match-rare | 0 | 24612.28 ± 0.8% | not timed | not timed | 20316.40 ± 0.4% | 38829.46 ± 0.5% | not timed | not timed | 24602.97 ± 0.7% | | 1.00 | 1.21 | 0.63 |
| folly/literal-never-match-frequent | 0 | 14868.63 ± 9.9% | not timed | not timed | 20318.35 ± 0.0% | 2021.03 ± 0.7% | not timed | not timed | 15078.23 ± 8.1% | | 0.99 | 0.73 | 7.36 |
| folly/literal-never-match-tricksy | 1 | 11212.39 ± 0.1% | not timed | not timed | 5869.68 ± 0.4% | 2877.20 ± 1.1% | not timed | not timed | 11215.58 ± 0.0% | | 1.00 | 1.91 | 3.90 |
| grep/every-line | 239963 | 1488.94 ± 2.1% | not timed | not timed | 1052.33 ± 0.5% | 435.51 ± 19.0% | not timed | not timed | 1494.63 ± 0.4% | | 1.00 | 1.41 | 3.42 |
| grep/long-words-ascii | 5073 | 582.48 ± 1.9% | not timed | not timed | 497.21 ± 0.4% | 59.58 ± 6.9% | not timed | not timed | 561.34 ± 0.7% | | 1.04 | 1.17 | 9.78 |
| imported/leipzig/twain | 811 | 22550.30 ± 2.5% | not timed | not timed | 19790.27 ± 1.1% | 12212.85 ± 9.3% | not timed | not timed | 22706.44 ± 0.7% | | 0.99 | 1.14 | 1.85 |
| imported/leipzig/twain-insensitive | 965 | 9904.68 ± 4.5% | not timed | not timed | 3959.05 ± 0.9% | 51.97 ± 0.1% | not timed | not timed | 10163.33 ± 5.2% | | 0.97 | 2.50 | 190.60 |
| imported/leipzig/shing | 1540 | 17224.97 ± 6.2% | not timed | not timed | 14404.90 ± 1.6% | 44.46 ± 0.4% | not timed | not timed | 17717.91 ± 7.1% | | 0.97 | 1.20 | 387.45 |
| imported/leipzig/huck-saw | 262 | 7825.19 ± 2.9% | not timed | not timed | 5274.54 ± 1.0% | 43.37 ± 8.4% | not timed | not timed | 7944.88 ± 2.6% | | 0.98 | 1.48 | 180.41 |
| imported/leipzig/word-ending-nn | 262 | 612.15 ± 1.2% | not timed | not timed | 591.25 ± 0.8% | 33.55 ± 0.2% | not timed | not timed | 615.27 ± 1.6% | | 0.99 | 1.04 | 18.25 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11464.85 ± 1.0% | not timed | not timed | 4679.52 ± 0.6% | 14.30 ± 0.1% | not timed | not timed | 11495.52 ± 1.5% | | 1.00 | 2.45 | 801.83 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7507.24 ± 2.8% | not timed | not timed | 5199.74 ± 2.3% | 21.84 ± 6.7% | not timed | not timed | 7574.73 ± 5.5% | | 0.99 | 1.44 | 343.72 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4030.86 ± 1.7% | not timed | not timed | 506.01 ± 1.9% | 14.21 ± 0.1% | not timed | not timed | 4057.76 ± 2.3% | | 0.99 | 7.97 | 283.63 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7015.74 ± 6.1% | not timed | not timed | 581.42 ± 1.1% | 14.62 ± 0.2% | not timed | not timed | 7173.32 ± 3.4% | | 0.98 | 12.07 | 479.77 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6888.71 ± 4.8% | not timed | not timed | 584.50 ± 1.6% | 12.08 ± 0.1% | not timed | not timed | 6965.29 ± 4.2% | | 0.99 | 11.79 | 570.37 |
| imported/leipzig/tom-river | 2 | 6303.66 ± 3.8% | not timed | not timed | 4959.53 ± 1.3% | 41.81 ± 0.1% | not timed | not timed | 6387.44 ± 2.9% | | 0.99 | 1.27 | 150.79 |
| imported/leipzig/ing | 78424 | 614.30 ± 1.0% | not timed | not timed | 549.86 ± 3.4% | 35.69 ± 4.6% | not timed | not timed | 612.37 ± 1.8% | | 1.00 | 1.12 | 17.21 |
| imported/leipzig/ing-whitespace | 55248 | 1981.28 ± 1.1% | not timed | not timed | 2245.53 ± 1.2% | 27.03 ± 3.6% | not timed | not timed | 1982.80 ± 0.9% | | 1.00 | 0.88 | 73.29 |
| imported/leipzig/awyer-inn | 209 | 6071.23 ± 2.6% | not timed | not timed | 4009.19 ± 4.3% | 29.92 ± 0.1% | not timed | not timed | 6098.03 ± 1.6% | | 1.00 | 1.51 | 202.89 |
| imported/leipzig/quotes-bounded | 8886 | 2541.03 ± 0.8% | not timed | not timed | 3068.13 ± 1.5% | 48.63 ± 0.1% | not timed | not timed | 2531.72 ± 0.9% | | 1.00 | 0.83 | 52.25 |
| imported/leipzig/non-ascii-alternate | 2 | 12067.39 ± 1.4% | not timed | not timed | 5306.09 ± 0.6% | 66.98 ± 0.1% | not timed | not timed | 12267.76 ± 4.3% | | 0.98 | 2.27 | 180.17 |
| imported/leipzig/math-symbols | 69 | 2792.15 ± 1.5% | not timed | not timed | 593.02 ± 0.8% | 46.32 ± 0.2% | not timed | not timed | 2792.39 ± 0.9% | | 1.00 | 4.71 | 60.28 |
| imported/leipzig/bounded-strings-ending-z | 0 | 604.23 ± 1.1% | not timed | not timed | 592.65 ± 1.0% | 30.82 ± 0.1% | not timed | not timed | 617.65 ± 1.0% | | 0.98 | 1.02 | 19.60 |
| imported/lh3lh3-reb/uri | 17549 | 1203.64 ± 0.3% | not timed | not timed | 1198.60 ± 0.3% | 35.47 ± 2.7% | not timed | not timed | 1202.78 ± 0.2% | | 1.00 | 1.00 | 33.94 |
| imported/lh3lh3-reb/email | 15057 | 1605.77 ± 0.5% | not timed | not timed | 1245.13 ± 0.1% | 39.71 ± 2.6% | not timed | not timed | 1606.58 ± 0.7% | | 1.00 | 1.29 | 40.43 |
| imported/lh3lh3-reb/date | 668 | 1316.10 ± 0.7% | not timed | not timed | 1107.80 ± 0.1% | 59.71 ± 3.8% | not timed | not timed | 1316.01 ± 0.5% | | 1.00 | 1.19 | 22.04 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 755.21 ± 0.2% | not timed | not timed | 439.66 ± 0.2% | 19.71 ± 1.3% | not timed | not timed | 761.36 ± 0.2% | | 0.99 | 1.72 | 38.31 |
| imported/mariomka/email | 92 | 32050.31 ± 1.9% | not timed | not timed | 33320.89 ± 0.7% | 42.36 ± 0.1% | not timed | not timed | 32306.02 ± 1.0% | | 0.99 | 0.96 | 756.61 |
| imported/mariomka/uri | 5301 | 6192.40 ± 1.2% | not timed | not timed | 6388.93 ± 0.5% | 42.65 ± 0.1% | not timed | not timed | 6178.19 ± 1.1% | | 1.00 | 0.97 | 145.20 |
| imported/mariomka/ip | 5 | 2859.57 ± 3.4% | not timed | not timed | 3046.03 ± 0.5% | 27.55 ± 0.2% | not timed | not timed | 2878.49 ± 4.0% | | 0.99 | 0.94 | 103.80 |
| imported/rsc/no-exponential | 0 | 827.56 ± 0.1% | not timed | not timed | 376.80 ± 0.0% | 29.48 ± 0.2% | not timed | not timed | 830.17 ± 0.0% | | 1.00 | 2.20 | 28.07 |
| imported/rsc/literal | 1 | 3172.62 ± 1.7% | not timed | not timed | 1795.76 ± 0.2% | 261.19 ± 14.4% | not timed | not timed | 3173.91 ± 4.5% | | 1.00 | 1.77 | 12.15 |
| imported/rsc/not-literal | 2 | 1156.85 ± 3.0% | not timed | not timed | 952.44 ± 0.4% | 59.53 ± 10.6% | not timed | not timed | 1159.21 ± 2.0% | | 1.00 | 1.21 | 19.43 |
| imported/rsc/match-class | 1 | 2294.90 ± 6.2% | not timed | not timed | 2106.98 ± 0.2% | 76.18 ± 2.3% | not timed | not timed | 2283.80 ± 0.1% | | 1.00 | 1.09 | 30.13 |
| imported/rsc/match-class-in-range | 1 | 2299.51 ± 1.1% | not timed | not timed | 2785.66 ± 0.3% | 77.26 ± 7.1% | not timed | not timed | 2304.89 ± 0.2% | | 1.00 | 0.83 | 29.77 |
| imported/rsc/match-class-unicode | 1 | 595.92 ± 0.2% | not timed | not timed | 512.04 ± 0.3% | 86.62 ± 8.2% | not timed | not timed | 594.30 ± 1.5% | | 1.00 | 1.16 | 6.88 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1880.92 ± 0.1% | not timed | not timed | 1034.13 ± 0.1% | 308.36 ± 0.6% | not timed | not timed | 1890.68 ± 0.1% | | 0.99 | 1.82 | 6.10 |
| imported/rsc/anchored-literal-long-non-match | 0 | 28115.73 ± 0.1% | not timed | not timed | 15549.87 ± 0.2% | 4589.54 ± 0.2% | not timed | not timed | 28412.12 ± 0.1% | | 0.99 | 1.81 | 6.13 |
| imported/rsc/anchored-literal-short-match | 4 | 942.16 ± 1.1% | not timed | not timed | 512.18 ± 0.1% | 105.42 ± 3.5% | not timed | not timed | 953.44 ± 8.8% | | 0.99 | 1.84 | 8.94 |
| imported/rsc/anchored-literal-long-match | 4 | 14079.14 ± 11.4% | not timed | not timed | 7633.21 ± 0.2% | 1597.75 ± 2.1% | not timed | not timed | 14243.54 ± 9.1% | | 0.99 | 1.84 | 8.81 |
| imported/rsc/one-pass-short | 17 | 523.61 ± 6.7% | not timed | not timed | 234.62 ± 0.1% | 41.91 ± 18.4% | not timed | not timed | 535.60 ± 0.1% | | 0.98 | 2.23 | 12.49 |
| imported/rsc/one-pass-short-not | 17 | 311.18 ± 3.5% | not timed | not timed | 253.47 ± 0.2% | 40.00 ± 15.0% | not timed | not timed | 311.07 ± 2.1% | | 1.00 | 1.23 | 7.78 |
| imported/rsc/one-pass-long-prefix | 26 | 482.18 ± 3.2% | not timed | not timed | 292.42 ± 0.1% | 132.42 ± 9.9% | not timed | not timed | 490.91 ± 1.4% | | 0.98 | 1.65 | 3.64 |
| imported/rsc/one-pass-long-prefix-not | 26 | 483.90 ± 1.6% | not timed | not timed | 290.95 ± 0.1% | 89.85 ± 11.4% | not timed | not timed | 480.34 ± 1.5% | | 1.01 | 1.66 | 5.39 |
| imported/rsc/long-needle1 | 31 | 24542.87 ± 0.1% | not timed | not timed | 20285.47 ± 0.1% | 5.10 ± 0.2% | not timed | not timed | 24552.72 ± 0.1% | | 1.00 | 1.21 | 4812.41 |
| imported/rsc/long-needle2 | 31 | 24555.43 ± 0.1% | not timed | not timed | 263.12 ± 0.1% | 5.11 ± 0.1% | not timed | not timed | 24572.53 ± 0.1% | | 1.00 | 93.32 | 4802.41 |
| imported/rsc/easy0-32 | 26 | 1868.04 ± 1.5% | not timed | not timed | 1832.08 ± 0.1% | 186.39 ± 6.0% | not timed | not timed | 1854.47 ± 1.7% | | 1.01 | 1.02 | 10.02 |
| imported/rsc/easy0-1k | 26 | 16062.68 ± 1.4% | not timed | not timed | 13634.58 ± 0.1% | 2816.24 ± 11.3% | not timed | not timed | 16084.53 ± 1.2% | | 1.00 | 1.18 | 5.70 |
| imported/rsc/easy0-32k | 26 | 24314.02 ± 0.1% | not timed | not timed | 20086.77 ± 0.1% | 21936.26 ± 9.4% | not timed | not timed | 24312.13 ± 1.2% | | 1.00 | 1.21 | 1.11 |
| imported/rsc/easy0-1mb | 26 | 24713.95 ± 0.0% | not timed | not timed | 20389.51 ± 0.0% | 39359.62 ± 1.1% | not timed | not timed | 24714.10 ± 0.0% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 895.29 ± 1.9% | not timed | not timed | 697.36 ± 0.1% | 175.80 ± 13.0% | not timed | not timed | 891.39 ± 2.4% | | 1.00 | 1.28 | 5.09 |
| imported/rsc/easy1-1k | 19 | 18289.17 ± 0.6% | not timed | not timed | 14226.19 ± 0.1% | 3033.00 ± 10.3% | not timed | not timed | 18238.39 ± 1.5% | | 1.00 | 1.29 | 6.03 |
| imported/rsc/easy1-32k | 19 | 572709.10 ± 0.1% | not timed | not timed | 446231.77 ± 0.1% | 23312.36 ± 21.4% | not timed | not timed | 566188.55 ± 2.0% | | 1.01 | 1.28 | 24.57 |
| imported/rsc/easy1-1mb | 19 | 18420603.81 ± 0.1% | not timed | not timed | 14224927.05 ± 0.1% | 39480.22 ± 1.1% | not timed | not timed | 18329474.26 ± 0.1% | | 1.00 | 1.29 | 466.58 |
| imported/rsc/medium-32 | 27 | 813.09 ± 3.8% | not timed | not timed | 676.75 ± 0.1% | 91.67 ± 8.5% | not timed | not timed | 812.48 ± 1.0% | | 1.00 | 1.20 | 8.87 |
| imported/rsc/medium-1k | 27 | 14518.28 ± 0.3% | not timed | not timed | 12008.87 ± 0.1% | 91.55 ± 0.2% | not timed | not timed | 14524.29 ± 0.4% | | 1.00 | 1.21 | 158.59 |
| imported/rsc/medium-32k | 27 | 451975.55 ± 0.2% | not timed | not timed | 375978.40 ± 0.1% | 64.33 ± 0.1% | not timed | not timed | 451324.71 ± 0.3% | | 1.00 | 1.20 | 7026.39 |
| imported/rsc/medium-1mb | 27 | 14467341.91 ± 0.1% | not timed | not timed | 12054674.37 ± 0.1% | 64.33 ± 0.1% | not timed | not timed | 14510763.02 ± 0.1% | | 1.00 | 1.20 | 224897.30 |
| imported/rsc/hard-32 | 58 | 439.81 ± 0.7% | not timed | not timed | 408.73 ± 0.1% | 63.40 ± 10.8% | not timed | not timed | 434.20 ± 1.1% | | 1.01 | 1.08 | 6.94 |
| imported/rsc/hard-1k | 27 | 14217.17 ± 2.2% | not timed | not timed | 12126.22 ± 0.1% | 52.21 ± 6.2% | not timed | not timed | 13970.13 ± 1.0% | | 1.02 | 1.17 | 272.29 |
| imported/rsc/hard-32k | 27 | 442742.48 ± 0.8% | not timed | not timed | 377630.51 ± 0.1% | 39.11 ± 0.3% | not timed | not timed | 437226.81 ± 0.5% | | 1.01 | 1.17 | 11320.91 |
| imported/rsc/hard-1mb | 51 | 8742030.40 ± 0.1% | not timed | not timed | 8091880.25 ± 0.0% | 39.17 ± 0.1% | not timed | not timed | 8624837.55 ± 0.1% | | 1.01 | 1.08 | 223167.65 |
| imported/rsc/reallyhard0-32 | 58 | 296.58 ± 3.2% | not timed | not timed | 256.54 ± 0.1% | 63.27 ± 7.4% | not timed | not timed | 296.19 ± 0.3% | | 1.00 | 1.16 | 4.69 |
| imported/rsc/reallyhard0-1k | 27 | 614.88 ± 0.4% | not timed | not timed | 573.70 ± 0.3% | 52.16 ± 0.2% | not timed | not timed | 607.47 ± 0.2% | | 1.01 | 1.07 | 11.79 |
| imported/rsc/reallyhard0-32k | 27 | 624.05 ± 0.5% | not timed | not timed | 595.18 ± 0.4% | 39.23 ± 0.1% | not timed | not timed | 619.42 ± 0.2% | | 1.01 | 1.05 | 15.91 |
| imported/rsc/reallyhard0-1mb | 51 | 572.80 ± 0.3% | not timed | not timed | 597.66 ± 0.3% | 39.31 ± 0.1% | not timed | not timed | 613.95 ± 0.2% | | 0.93 | 0.96 | 14.57 |
| imported/rsc/reallyreallyhard0-32 | 47 | 336.08 ± 1.5% | not timed | not timed | 218.12 ± 0.1% | 80.51 ± 11.0% | not timed | not timed | 337.39 ± 1.6% | | 1.00 | 1.54 | 4.17 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8050.55 ± 0.1% | not timed | not timed | 6778.31 ± 0.0% | 44.25 ± 0.8% | not timed | not timed | 8054.81 ± 0.1% | | 1.00 | 1.19 | 181.93 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23205.58 ± 0.1% | not timed | not timed | 19202.11 ± 0.0% | 33.05 ± 0.3% | not timed | not timed | 23215.64 ± 0.0% | | 1.00 | 1.21 | 702.22 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24635.11 ± 0.0% | not timed | not timed | 20308.10 ± 0.0% | 33.09 ± 0.0% | not timed | not timed | 24640.28 ± 0.1% | | 1.00 | 1.21 | 744.42 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 331.14 ± 1.4% | not timed | not timed | 242.47 ± 0.0% | 79.51 ± 7.1% | not timed | not timed | 331.06 ± 2.6% | | 1.00 | 1.37 | 4.16 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6922.22 ± 0.1% | not timed | not timed | 7279.35 ± 2.1% | 44.09 ± 0.2% | not timed | not timed | 6942.21 ± 0.2% | | 1.00 | 0.95 | 157.00 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22858.42 ± 0.0% | not timed | not timed | 19239.90 ± 0.0% | 33.05 ± 0.1% | not timed | not timed | 22864.46 ± 0.2% | | 1.00 | 1.19 | 691.59 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24606.57 ± 0.0% | not timed | not timed | 20310.93 ± 0.0% | 33.08 ± 0.1% | not timed | not timed | 24601.21 ± 0.1% | | 1.00 | 1.21 | 743.89 |
| imported/sherlock/name-sherlock | 776 | 21998.73 ± 2.0% | not timed | not timed | 19059.10 ± 0.2% | 11229.01 ± 7.9% | not timed | not timed | 22333.52 ± 1.6% | | 0.99 | 1.15 | 1.96 |
| imported/sherlock/name-holmes | 2766 | 15861.97 ± 4.4% | not timed | not timed | 16502.07 ± 0.5% | 4006.65 ± 8.8% | not timed | not timed | 16480.84 ± 3.8% | | 0.96 | 0.96 | 3.96 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22458.94 ± 7.4% | not timed | not timed | 19162.92 ± 0.1% | 10192.96 ± 21.2% | not timed | not timed | 22473.07 ± 4.5% | | 1.00 | 1.17 | 2.20 |
| imported/sherlock/name-sherlock-casei | 816 | 15169.36 ± 0.0% | not timed | not timed | 3864.39 ± 0.0% | 41.99 ± 0.1% | not timed | not timed | 15170.42 ± 0.1% | | 1.00 | 3.93 | 361.23 |
| imported/sherlock/name-holmes-casei | 2802 | 10733.00 ± 0.1% | not timed | not timed | 3302.01 ± 0.1% | 52.71 ± 0.4% | not timed | not timed | 10736.31 ± 0.0% | | 1.00 | 3.25 | 203.62 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12925.17 ± 0.1% | not timed | not timed | 3829.10 ± 0.1% | 41.97 ± 0.1% | not timed | not timed | 12930.72 ± 0.1% | | 1.00 | 3.38 | 307.94 |
| imported/sherlock/name-whitespace | 1461 | 17993.10 ± 1.6% | not timed | not timed | 15961.87 ± 0.0% | 8373.04 ± 19.6% | not timed | not timed | 18029.62 ± 1.8% | | 1.00 | 1.13 | 2.15 |
| imported/sherlock/name-alt1 | 1142 | 11453.15 ± 0.6% | not timed | not timed | 19727.62 ± 0.2% | 5657.09 ± 23.4% | not timed | not timed | 11416.95 ± 2.3% | | 1.00 | 0.58 | 2.02 |
| imported/sherlock/name-alt2 | 3542 | 9714.71 ± 0.3% | not timed | not timed | 3704.14 ± 0.2% | 42.96 ± 2.6% | not timed | not timed | 9718.55 ± 0.3% | | 1.00 | 2.62 | 226.13 |
| imported/sherlock/name-alt3 | 4507 | 6506.19 ± 0.3% | not timed | not timed | 3608.74 ± 0.2% | 13.44 ± 0.1% | not timed | not timed | 6507.18 ± 0.2% | | 1.00 | 1.80 | 484.20 |
| imported/sherlock/name-alt3-casei | 4593 | 2066.58 ± 10.2% | not timed | not timed | 332.67 ± 0.4% | 8.58 ± 3.6% | not timed | not timed | 2092.53 ± 9.1% | | 0.99 | 6.21 | 240.94 |
| imported/sherlock/name-alt4 | 3686 | 7316.92 ± 0.2% | not timed | not timed | 3931.19 ± 0.1% | 42.78 ± 4.6% | not timed | not timed | 7329.28 ± 0.1% | | 1.00 | 1.86 | 171.04 |
| imported/sherlock/name-alt4-casei | 4254 | 4068.58 ± 2.8% | not timed | not timed | 2869.14 ± 0.2% | 25.18 ± 0.3% | not timed | not timed | 4078.86 ± 2.1% | | 1.00 | 1.42 | 161.58 |
| imported/sherlock/name-alt5 | 4028 | 6819.00 ± 0.1% | not timed | not timed | 3663.27 ± 0.1% | 28.52 ± 4.5% | not timed | not timed | 6819.44 ± 0.0% | | 1.00 | 1.86 | 239.12 |
| imported/sherlock/name-alt5-casei | 4104 | 5026.38 ± 1.4% | not timed | not timed | 2405.62 ± 0.3% | 18.29 ± 0.3% | not timed | not timed | 5038.18 ± 0.6% | | 1.00 | 2.09 | 274.76 |
| imported/sherlock/no-match-uncommon | 0 | 24707.81 ± 0.0% | not timed | not timed | 20372.83 ± 0.0% | 36067.13 ± 0.2% | not timed | not timed | 24706.91 ± 0.1% | | 1.00 | 1.21 | 0.69 |
| imported/sherlock/no-match-common | 0 | 23252.09 ± 0.2% | not timed | not timed | 20378.54 ± 0.0% | 1212.19 ± 1.2% | not timed | not timed | 23247.57 ± 0.2% | | 1.00 | 1.14 | 19.18 |
| imported/sherlock/no-match-really-common | 0 | 18770.38 ± 0.1% | not timed | not timed | 19839.42 ± 4.6% | 1206.82 ± 0.6% | not timed | not timed | 18775.89 ± 0.0% | | 1.00 | 0.95 | 15.55 |
| imported/sherlock/the-lower | 21654 | 2383.70 ± 4.3% | not timed | not timed | 2930.91 ± 3.1% | 279.31 ± 16.3% | not timed | not timed | 2399.48 ± 5.6% | | 0.99 | 0.81 | 8.53 |
| imported/sherlock/the-upper | 2223 | 13740.42 ± 0.8% | not timed | not timed | 15298.83 ± 2.5% | 3230.70 ± 20.2% | not timed | not timed | 13754.22 ± 1.1% | | 1.00 | 0.90 | 4.25 |
| imported/sherlock/the-casei | 23961 | 2054.46 ± 5.7% | not timed | not timed | 1377.54 ± 1.0% | 47.97 ± 35.8% | not timed | not timed | 2034.42 ± 6.0% | | 1.01 | 1.49 | 42.83 |
| imported/sherlock/everything-greedy | 581881 | 312.55 ± 0.5% | not timed | not timed | 191.14 ± 0.1% | 40.18 ± 33.7% | not timed | not timed | 313.52 ± 0.5% | | 1.00 | 1.64 | 7.78 |
| imported/sherlock/everything-greedy-nl | 594933 | 508.44 ± 0.1% | not timed | not timed | 243.87 ± 0.2% | 45.09 ± 0.2% | not timed | not timed | 508.21 ± 0.1% | | 1.00 | 2.08 | 11.27 |
| imported/sherlock/letters | 447175 | 67.03 ± 0.3% | not timed | not timed | 36.94 ± 0.1% | 6.58 ± 2.4% | not timed | not timed | 67.09 ± 0.5% | | 1.00 | 1.81 | 10.19 |
| imported/sherlock/letters-upper | 14180 | 473.85 ± 1.7% | not timed | not timed | 365.71 ± 2.1% | 32.83 ± 22.3% | not timed | not timed | 478.60 ± 0.8% | | 0.99 | 1.30 | 14.44 |
| imported/sherlock/letters-lower | 432995 | 67.86 ± 0.9% | not timed | not timed | 37.82 ± 0.2% | 7.15 ± 34.8% | not timed | not timed | 67.97 ± 0.5% | | 1.00 | 1.79 | 9.50 |
| imported/sherlock/words | 447639 | 110.32 ± 0.6% | not timed | not timed | 85.48 ± 0.1% | 17.59 ± 16.0% | not timed | not timed | 110.74 ± 2.7% | | 1.00 | 1.29 | 6.27 |
| imported/sherlock/before-holmes | 4073 | 11944.79 ± 0.1% | not timed | not timed | 10747.73 ± 0.2% | 31.11 ± 0.6% | not timed | not timed | 11940.83 ± 0.1% | | 1.00 | 1.11 | 384.00 |
| imported/sherlock/before-after-holmes | 2593 | 12018.28 ± 0.2% | not timed | not timed | 11847.06 ± 0.6% | 31.11 ± 0.3% | not timed | not timed | 12042.58 ± 0.2% | | 1.00 | 1.01 | 386.27 |
| imported/sherlock/holmes-cochar-watson | 150 | 5924.34 ± 0.9% | not timed | not timed | 3477.97 ± 0.1% | 42.08 ± 3.3% | not timed | not timed | 5959.27 ± 0.2% | | 0.99 | 1.70 | 140.79 |
| imported/sherlock/holmes-coword-watson | 14309 | 1144.16 ± 0.1% | not timed | not timed | 1114.38 ± 0.8% | 9.03 ± 0.7% | not timed | not timed | 1154.16 ± 0.2% | | 0.99 | 1.03 | 126.65 |
| imported/sherlock/quotes | 14437 | 1776.21 ± 3.5% | not timed | not timed | 1893.22 ± 0.6% | 45.23 ± 0.1% | not timed | not timed | 1769.66 ± 1.7% | | 1.00 | 0.94 | 39.27 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20191.72 ± 0.0% | not timed | not timed | 17314.65 ± 0.0% | 50.61 ± 0.2% | not timed | not timed | 20180.13 ± 0.1% | | 1.00 | 1.17 | 398.96 |
| imported/sherlock/word-ending-n | 35297 | 510.06 ± 2.3% | not timed | not timed | 406.13 ± 1.9% | 31.83 ± 32.1% | not timed | not timed | 512.24 ± 2.8% | | 1.00 | 1.26 | 16.02 |
| imported/sherlock/repeated-class-negation | 2130 | 15797.15 ± 0.3% | not timed | not timed | 13994.00 ± 0.3% | 14.43 ± 0.4% | not timed | not timed | 15797.99 ± 0.1% | | 1.00 | 1.13 | 1094.85 |
| imported/sherlock/ing-suffix | 20547 | 583.61 ± 1.2% | not timed | not timed | 508.65 ± 0.5% | 36.81 ± 36.0% | not timed | not timed | 582.29 ± 1.1% | | 1.00 | 1.15 | 15.85 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1887.84 ± 3.2% | not timed | not timed | 3130.41 ± 0.7% | 26.98 ± 0.7% | not timed | not timed | 1905.54 ± 2.7% | | 0.99 | 0.60 | 69.97 |
| opt/accelerate/whole-line | 239963 | 532.00 ± 0.4% | not timed | not timed | 404.59 ± 0.2% | 103.83 ± 16.1% | not timed | not timed | 533.03 ± 0.5% | | 1.00 | 1.31 | 5.12 |
| opt/accelerate/non-dna | 16745 | 424.77 ± 4.2% | not timed | not timed | 403.60 ± 0.1% | 39.35 ± 15.7% | not timed | not timed | 425.79 ± 0.1% | | 1.00 | 1.05 | 10.79 |
| opt/backtrack/words-english | 40536 | 187.81 ± 4.2% | not timed | not timed | 119.04 ± 0.1% | 24.59 ± 8.7% | not timed | not timed | 186.68 ± 1.6% | | 1.01 | 1.58 | 7.64 |
| opt/fixed-length/too-small-ascii | 0 | 1592.36 ± 0.8% | not timed | not timed | 677.82 ± 1.2% | 99.01 ± 0.3% | not timed | not timed | 1592.75 ± 3.4% | | 1.00 | 2.35 | 16.08 |
| opt/fixed-length/too-big-ascii | 0 | 13825.17 ± 0.0% | not timed | not timed | 5990.90 ± 0.7% | 167.61 ± 0.2% | not timed | not timed | 13806.23 ± 0.2% | | 1.00 | 2.31 | 82.48 |
| opt/fixed-length/go33484-1 | 0 | 2658726.71 ± 0.0% | not timed | not timed | 1151008.28 ± 1.2% | 84191.35 ± 0.6% | not timed | not timed | 2658802.99 ± 0.0% | | 1.00 | 2.31 | 31.58 |
| opt/fixed-length/go33484-2 | 0 | 2658568.40 ± 0.1% | not timed | not timed | 1137870.67 ± 0.9% | 38758.47 ± 2.3% | not timed | not timed | 2658518.83 ± 0.1% | | 1.00 | 2.34 | 68.59 |
| opt/fixed-length/go33484-3 | 0 | 265761.13 ± 0.6% | not timed | not timed | 115232.46 ± 1.2% | 987.08 ± 0.4% | not timed | not timed | 265823.17 ± 0.6% | | 1.00 | 2.31 | 269.24 |
| opt/literal-alt/one-pattern | 1 | 643.00 ± 1.9% | not timed | not timed | 560.44 ± 0.0% | 0.57 ± 0.1% | not timed | not timed | 644.85 ± 1.8% | | 1.00 | 1.15 | 1122.08 |
| opt/onepass/fn-predicate | 916 | 476.43 ± 0.4% | not timed | not timed | 380.93 ± 0.2% | 251.14 ± 14.5% | not timed | not timed | 477.12 ± 0.7% | | 1.00 | 1.25 | 1.90 |
| opt/onepass/first-three-words-english | 35128 | 253.57 ± 2.3% | not timed | not timed | 244.68 ± 0.1% | 99.72 ± 11.2% | not timed | not timed | 256.04 ± 1.9% | | 0.99 | 1.04 | 2.54 |
| opt/prefilter/literal-english | 1 | 23792.31 ± 0.2% | not timed | not timed | 20374.99 ± 0.1% | 17525.87 ± 0.1% | not timed | not timed | 23798.43 ± 0.1% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 13988.85 ± 0.0% | not timed | not timed | 4078.33 ± 0.1% | 42.37 ± 0.2% | not timed | not timed | 13986.01 ± 0.1% | | 1.00 | 3.43 | 330.16 |
| opt/prefilter/literal-russian | 1 | 24659.69 ± 0.1% | not timed | not timed | 20368.27 ± 0.0% | 3164.62 ± 0.0% | not timed | not timed | 24666.57 ± 0.3% | | 1.00 | 1.21 | 7.79 |
| opt/prefilter/literal-casei-russian | 1 | 8126.34 ± 0.1% | not timed | not timed | 3804.63 ± 0.2% | 42.47 ± 0.6% | not timed | not timed | 8126.17 ± 0.1% | | 1.00 | 2.14 | 191.34 |
| opt/prefilter/rust-functions | 948 | 6914.30 ± 1.0% | not timed | not timed | 10141.68 ± 0.2% | 2133.44 ± 1.0% | not timed | not timed | 6908.97 ± 0.8% | | 1.00 | 0.68 | 3.24 |
| opt/reverse-anchored/word-end | 1 | 40093290.62 ± 0.1% | not timed | not timed | 24428098.62 ± 0.1% | 66.81 ± 0.1% | not timed | not timed | 39945662.19 ± 0.1% | | 1.00 | 1.64 | 600078.26 |
| opt/reverse-inner/holmes | 2593 | 12013.34 ± 0.1% | not timed | not timed | 11866.03 ± 0.3% | 31.06 ± 0.2% | not timed | not timed | 12029.00 ± 0.1% | | 1.00 | 1.01 | 386.82 |
| opt/reverse-inner/email | 47 | 45141.00 ± 0.8% | not timed | not timed | 43827.99 ± 0.2% | 41.37 ± 0.1% | not timed | not timed | 45259.03 ± 0.7% | | 1.00 | 1.03 | 1091.09 |
| opt/reverse-inner/factored-prefix | 3542 | 614.79 ± 0.4% | not timed | not timed | 576.16 ± 0.7% | 16.47 ± 0.9% | not timed | not timed | 614.74 ± 0.4% | | 1.00 | 1.07 | 37.32 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31250.88 ± 0.3% | not timed | not timed | 592.12 ± 0.9% | 97.32 ± 0.2% | not timed | not timed | 31275.30 ± 0.3% | | 1.00 | 52.78 | 321.13 |
| opt/reverse-inner/no-quadratic-forward | 0 | 710.62 ± 2.0% | not timed | not timed | 280.10 ± 0.1% | 31.14 ± 0.7% | not timed | not timed | 714.11 ± 2.0% | | 1.00 | 2.54 | 22.82 |
| opt/reverse-suffix/holmes | 4073 | 11939.09 ± 0.1% | not timed | not timed | 10775.19 ± 0.1% | 31.07 ± 0.2% | not timed | not timed | 11942.35 ± 0.1% | | 1.00 | 1.11 | 384.30 |
| opt/reverse-suffix/no-quadratic | 0 | 31320.10 ± 0.3% | not timed | not timed | 595.10 ± 1.4% | 97.72 ± 0.2% | not timed | not timed | 31274.02 ± 0.3% | | 1.00 | 52.63 | 320.50 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 215.20 ± 2.4% | not timed | not timed | 200.57 ± 0.2% | 17.62 ± 16.1% | not timed | not timed | 215.21 ± 2.2% | | 1.00 | 1.07 | 12.21 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 215.58 ± 1.9% | not timed | not timed | 201.68 ± 0.1% | 17.28 ± 18.0% | not timed | not timed | 213.71 ± 0.6% | | 1.01 | 1.07 | 12.47 |
| reported/i1095-word-repetition/unicode-search | 512 | 259.32 ± 26.7% | not timed | not timed | 0.76 ± 0.3% | 141.31 ± 0.6% | not timed | not timed | 258.97 ± 25.1% | | 1.00 | 342.94 | 1.84 |
| reported/i1095-word-repetition/ascii-search | 256 | 319.60 ± 2.2% | not timed | not timed | 287.06 ± 0.6% | 133.69 ± 8.2% | not timed | not timed | 319.99 ± 0.4% | | 1.00 | 1.11 | 2.39 |
| reported/i13-subset-regex/original-ascii | 4094 | 11436.54 ± 1.1% | not timed | not timed | 4670.31 ± 0.9% | 14.29 ± 0.1% | not timed | not timed | 11512.55 ± 0.8% | | 0.99 | 2.45 | 800.09 |
| reported/i13-subset-regex/original-unicode | 4094 | 11396.42 ± 1.6% | not timed | not timed | 323.08 ± 2.1% | 14.29 ± 0.2% | not timed | not timed | 11463.21 ± 1.4% | | 0.99 | 35.27 | 797.47 |
| reported/i13-subset-regex/big-ascii | 1955 | 10838.97 ± 0.5% | not timed | not timed | 86.39 ± 3.8% | 12.31 ± 0.1% | not timed | not timed | 10819.00 ± 1.7% | | 1.00 | 125.47 | 880.68 |
| reported/i13-subset-regex/big-unicode | 1955 | 10858.79 ± 0.6% | not timed | not timed | 16.11 ± 54.9% | 12.15 ± 0.2% | not timed | not timed | 10912.74 ± 1.9% | | 1.00 | 674.13 | 893.64 |
| reported/i13-subset-regex/huge-ascii | 55 | 10169.22 ± 0.7% | not timed | not timed | 14.99 ± 0.0% | 11.28 ± 0.0% | not timed | not timed | 10193.48 ± 1.2% | | 1.00 | 678.28 | 901.89 |
| reported/i13-subset-regex/huge-unicode | 55 | 10163.75 ± 1.3% | not timed | not timed | 15.08 ± 0.3% | 11.26 ± 0.1% | not timed | not timed | 10219.93 ± 1.7% | | 0.99 | 674.07 | 902.44 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.99 ± 0.1% | not timed | not timed | 15.32 ± 0.0% | 11.28 ± 1.1% | not timed | not timed | 7.97 ± 0.1% | | 1.00 | 0.52 | 0.71 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 8.01 ± 0.1% | not timed | not timed | 15.07 ± 0.3% | 11.27 ± 0.0% | not timed | not timed | 7.99 ± 0.2% | | 1.00 | 0.53 | 0.71 |
| reported/i787-keywords/ascii | 5674 | 583.70 ± 2.0% | not timed | not timed | 125.13 ± 0.3% | 8.96 ± 0.2% | not timed | not timed | 581.54 ± 1.2% | | 1.00 | 4.66 | 65.17 |
| reported/i787-keywords/opt-ascii | 5674 | 586.10 ± 2.0% | not timed | not timed | 299.25 ± 0.8% | 14.67 ± 38.4% | not timed | not timed | 582.21 ± 2.0% | | 1.01 | 1.96 | 39.95 |
| slow/quadratic-regex-1x | 100 | 8.31 ± 0.4% | not timed | not timed | 6.11 ± 0.1% | 0.06 ± 0.4% | not timed | not timed | 8.29 ± 0.4% | | 1.00 | 1.36 | 140.06 |
| slow/quadratic-regex-2x | 199 | 3.76 ± 0.0% | not timed | not timed | 3.06 ± 0.2% | 0.02 ± 1.3% | not timed | not timed | 3.75 ± 0.1% | | 1.00 | 1.23 | 248.55 |
| slow/quadratic-haystack-1x | 100 | 33.13 ± 1.9% | not timed | not timed | 12.36 ± 0.1% | 1.21 ± 6.5% | not timed | not timed | 33.18 ± 2.1% | | 1.00 | 2.68 | 27.31 |
| slow/quadratic-haystack-2x | 200 | 30.38 ± 2.0% | not timed | not timed | 6.14 ± 0.0% | 0.65 ± 6.3% | not timed | not timed | 30.15 ± 0.9% | | 1.01 | 4.95 | 46.58 |
| unicode/codepoints/any-one | 1112064 | 404.95 ± 0.5% | not timed | not timed | 260.23 ± 0.2% | 24.08 ± 0.9% | not timed | not timed | 405.19 ± 0.2% | | 1.00 | 1.56 | 16.82 |
| unicode/codepoints/any-all | 4382592 | 278.75 ± 0.5% | not timed | not timed | 259.48 ± 0.2% | 164.02 ± 0.1% | not timed | not timed | 279.68 ± 0.4% | | 1.00 | 1.07 | 1.70 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.86 ± 0.4% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 623.49 ± 0.4% | not timed | not timed | 593.29 ± 0.5% | 179.42 ± 0.3% | not timed | not timed | 625.07 ± 0.7% | | 1.00 | 1.05 | 3.47 |
| unicode/overlapping-words/ascii | 6156 | 63.65 ± 0.2% | not timed | not timed | 49.15 ± 0.2% | 5.23 ± 1.4% | not timed | not timed | 63.68 ± 0.4% | | 1.00 | 1.30 | 12.18 |
| unicode/overlapping-words/english | 6156 | 18.30 ± 0.7% | not timed | not timed | 4.88 ± 0.1% | 3.16 ± 1.2% | not timed | not timed | 16.41 ± 1.6% | | 1.12 | 3.75 | 5.80 |
| unicode/overlapping-words/russian | 5710 | 8.27 ± 7.4% | not timed | not timed | 4.12 ± 0.1% | 8.28 ± 11.2% | not timed | not timed | 7.49 ± 0.2% | | 1.10 | 2.00 | 1.00 |
| unicode/word/boundary-any-english | 450561 | 143.15 ± 1.7% | not timed | not timed | 86.42 ± 0.1% | 16.23 ± 10.7% | not timed | not timed | 143.54 ± 1.1% | | 1.00 | 1.66 | 8.82 |
| unicode/word/boundary-long-english | 3466 | 625.72 ± 0.1% | not timed | not timed | 580.76 ± 0.2% | 42.68 ± 0.3% | not timed | not timed | 623.86 ± 0.1% | | 1.00 | 1.08 | 14.66 |
| unicode/word/around-holmes-english | 27 | 22405.54 ± 0.4% | not timed | not timed | 20169.14 ± 0.0% | 28.96 ± 0.2% | not timed | not timed | 22414.51 ± 0.1% | | 1.00 | 1.11 | 773.72 |
| wild/bibleref/long | 874 | 592.57 ± 0.2% | not timed | not timed | 566.87 ± 0.3% | 9.29 ± 0.2% | not timed | not timed | 591.91 ± 0.2% | | 1.00 | 1.05 | 63.76 |
| wild/bibleref/short | 30 | 35.85 ± 1.9% | not timed | not timed | 35.33 ± 0.2% | 19.39 ± 7.9% | not timed | not timed | 36.20 ± 6.7% | | 0.99 | 1.01 | 1.85 |
| wild/bibleref/line | 874 | 553.95 ± 0.3% | not timed | not timed | 224.26 ± 0.2% | 11.14 ± 0.5% | not timed | not timed | 554.85 ± 0.2% | | 1.00 | 2.47 | 49.73 |
| wild/caddy/caddy | 6 | 571.45 ± 7.8% | not timed | not timed | 292.30 ± 0.1% | 81.91 ± 7.3% | not timed | not timed | 578.82 ± 1.6% | | 0.99 | 1.96 | 6.98 |
| wild/dot-star-capture/rust-src-tools | 6 | 1543.35 ± 2.0% | not timed | not timed | 385.72 ± 0.2% | 17.66 ± 0.7% | not timed | not timed | 1555.32 ± 1.5% | | 0.99 | 4.00 | 87.37 |
| wild/ruff/noqa | 84 | 544.99 ± 0.2% | not timed | not timed | 500.06 ± 0.3% | 22.66 ± 2.4% | not timed | not timed | 545.47 ± 0.4% | | 1.00 | 1.09 | 24.05 |
| wild/ruff/unnecessary-coding-comment | 16 | 1098.26 ± 0.5% | not timed | not timed | 747.55 ± 0.4% | 172.94 ± 12.1% | not timed | not timed | 1106.88 ± 0.6% | | 0.99 | 1.47 | 6.35 |
| wild/ruff/string-quote-prefix | 2972 | 1676.20 ± 5.3% | not timed | not timed | 434.43 ± 2.2% | 371.81 ± 25.9% | not timed | not timed | 1671.44 ± 1.1% | | 1.00 | 3.86 | 4.51 |
| wild/ruff/space-around-operator | 1224378 | 285.61 ± 1.9% | not timed | not timed | 231.22 ± 0.0% | 22.94 ± 1.5% | not timed | not timed | 286.12 ± 1.6% | | 1.00 | 1.24 | 12.45 |
| wild/ruff/shebang | 282 | 1174.29 ± 1.6% | not timed | not timed | 383.84 ± 2.8% | 136.95 ± 12.5% | not timed | not timed | 1176.06 ± 4.2% | | 1.00 | 3.06 | 8.57 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15819.35 ± 0.8% | not timed | not timed | 14414.06 ± 0.1% | 8393.57 ± 0.9% | not timed | not timed | 15840.58 ± 0.2% | | 1.00 | 1.10 | 1.88 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15216.50 ± 0.8% | not timed | not timed | 13978.62 ± 0.3% | 8047.38 ± 1.3% | not timed | not timed | 15224.37 ± 0.3% | | 1.00 | 1.09 | 1.89 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15473.21 ± 1.8% | not timed | not timed | 14359.82 ± 0.5% | 8165.97 ± 1.8% | not timed | not timed | 15458.86 ± 0.3% | | 1.00 | 1.08 | 1.89 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9730.96 ± 4.7% | not timed | not timed | 14281.42 ± 0.2% | 8152.92 ± 18.2% | not timed | not timed | 9751.45 ± 0.5% | | 1.00 | 0.68 | 1.19 |
| wild/url/search | 234965 | 491.82 ± 1.9% | not timed | not timed | 77.25 ± 0.3% | 3.02 ± 1.1% | not timed | not timed | 491.54 ± 1.0% | | 1.00 | 6.37 | 163.11 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 2.2% | not timed | not timed | 0.01 ± 0.9% | 0.01 ± 21.6% | not timed | not timed | 0.03 ± 7.3% | | 1.00 | 3.20 | 3.63 |
| dictionary/compile/english-15 | 1 | 0.40 ± 9.7% | not timed | not timed | 0.08 ± 0.3% | 0.14 ± 23.7% | not timed | not timed | 0.41 ± 8.6% | | 0.99 | 5.09 | 2.85 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.29 ± 5.9% | not timed | not timed | 0.02 ± 0.7% | 43.09 ± 14.7% | not timed | not timed | 0.29 ± 3.5% | | 1.01 | 13.23 | 0.0068 |
| reported/i1095-word-repetition/ascii-compile | 1 | 61.48 ± 1.5% | not timed | not timed | 12.53 ± 0.2% | 73.27 ± 13.9% | not timed | not timed | 61.84 ± 3.3% | | 0.99 | 4.91 | 0.84 |
| reported/i787-keywords/compile | 1 | 40.39 ± 6.8% | not timed | not timed | 2.61 ± 0.7% | 20.40 ± 23.8% | not timed | not timed | 40.53 ± 3.6% | | 1.00 | 15.46 | 1.98 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 401.21 ± 9.8% | not timed | not timed | 144.55 ± 0.3% | 703.05 ± 14.0% | not timed | not timed | 406.44 ± 1.8% | | 0.99 | 2.78 | 0.57 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 53.03 ± 0.3% | not timed | not timed | 4.90 ± 0.7% | 54.95 ± 2.9% | not timed | not timed | 52.87 ± 0.2% | | 1.00 | 10.83 | 0.97 |
| unicode/compile/one-letter | 53 | 7.97 ± 8.9% | not timed | not timed | 5.44 ± 0.5% | 80.44 ± 13.9% | not timed | not timed | 8.15 ± 9.0% | | 0.98 | 1.46 | 0.0991 |
| unicode/compile/fifty-letters | 1 | 1.29 ± 11.1% | not timed | not timed | 0.11 ± 0.9% | 82.23 ± 13.0% | not timed | not timed | 1.33 ± 1.9% | | 0.96 | 11.20 | 0.0156 |
| unicode/compile/fifty-letters-ascii | 1 | 259.61 ± 6.1% | not timed | not timed | 60.23 ± 0.2% | 250.78 ± 21.1% | not timed | not timed | 265.36 ± 4.5% | | 0.98 | 4.31 | 1.04 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 404.91 ± 7.4% | not timed | not timed | 44.67 ± 1.6% | 802.63 ± 6.0% | not timed | not timed | 415.59 ± 3.8% | | 0.97 | 9.06 | 0.50 |
| unicode/compile/match-every-line-ascii | 4 | 707.65 ± 13.7% | not timed | not timed | 180.72 ± 0.2% | 797.79 ± 7.9% | not timed | not timed | 726.75 ± 1.9% | | 0.97 | 3.92 | 0.89 |
| unicode/compile/negated-class-matches-codepoint | 1 | 341.97 ± 2.5% | not timed | not timed | 47.65 ± 0.3% | 1504.88 ± 2.4% | not timed | not timed | 348.84 ± 2.7% | | 0.98 | 7.18 | 0.23 |
| wild/bibleref/compile | 3 | 7.09 ± 6.0% | not timed | not timed | 2.43 ± 0.6% | 39.49 ± 8.5% | not timed | not timed | 7.22 ± 4.2% | | 0.98 | 2.92 | 0.18 |
| wild/url/compile | 1 | 0.71 ± 0.8% | not timed | not timed | 0.16 ± 0.6% | 0.51 ± 21.5% | not timed | not timed | 0.71 ± 1.4% | | 1.01 | 4.54 | 1.40 |

