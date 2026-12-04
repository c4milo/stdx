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
| literal: a word | 217 | 21891.86 ± 0.1% | 12574.22 ± 0.2% | 34.71 ± 0.2% | 19135.05 ± 0.1% | 12381.63 ± 2.3% | 20.20 ± 0.2% | 122.74 ± 0.0% | 21890.08 ± 0.1% | 1.74 | 1.00 | 1.14 | 1.77 |
| literal: a word that is not there | 0 | 24711.70 ± 0.1% | 11889.35 ± 0.2% | 34.62 ± 0.3% | 20398.90 ± 0.0% | 28777.07 ± 0.2% | 19.96 ± 0.2% | 117.57 ± 0.4% | 24714.14 ± 0.1% | 2.08 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7108.07 ± 0.9% | 2181.07 ± 1.7% | 17.98 ± 0.5% | 3837.18 ± 0.1% | 29.49 ± 0.4% | 6.05 ± 0.1% | 8.82 ± 0.2% | 7113.94 ± 0.4% | 3.26 | 1.00 | 1.85 | 241.04 |
| literal: a word in any case | 217 | 14291.81 ± 0.1% | 2350.04 ± 2.8% | 25.72 ± 0.3% | 3841.22 ± 0.1% | 56.33 ± 0.3% | refused | differs | 14289.34 ± 0.1% | 6.08 | 1.00 | 3.72 | 253.73 |
| literal: an href attribute | 33 | 19001.74 ± 0.3% | 625.95 ± 0.2% | 33.20 ± 0.3% | 18048.44 ± 0.9% | 2412.25 ± 7.6% | 15.21 ± 0.3% | 110.04 ± 0.5% | 19023.49 ± 0.4% | 30.36 | 1.00 | 1.05 | 7.88 |
| literal: a word, second text | 123 | 22815.52 ± 0.1% | 6175.85 ± 1.3% | 34.69 ± 0.1% | 18943.62 ± 0.1% | 9649.49 ± 2.7% | 23.38 ± 0.1% | 106.41 ± 1.2% | 22816.42 ± 0.2% | 3.69 | 1.00 | 1.20 | 2.36 |
| class: two capitalized words | 1331 | 1266.31 ± 1.2% | 628.01 ± 0.5% | 32.82 ± 0.3% | 568.97 ± 0.3% | 51.57 ± 11.6% | 16.98 ± 0.3% | 97.14 ± 0.3% | 1273.03 ± 1.3% | 2.02 | 0.99 | 2.23 | 24.55 |
| class: a word that ends in ing | 3399 | 596.75 ± 0.2% | 595.84 ± 0.4% | 23.28 ± 0.2% | 533.92 ± 0.3% | 37.66 ± 3.4% | 9.33 ± 0.1% | 28.04 ± 0.7% | 598.30 ± 0.3% | 1.00 | 1.00 | 1.12 | 15.84 |
| class: a word in capitals | 2332 | 1798.96 ± 0.5% | 624.54 ± 0.1% | 34.07 ± 0.2% | 560.18 ± 0.2% | 55.13 ± 2.4% | 19.59 ± 0.2% | 119.26 ± 1.0% | 1802.19 ± 1.5% | 2.88 | 1.00 | 3.21 | 32.63 |
| class: a number | 8288 | 3532.28 ± 0.3% | 847.13 ± 0.3% | 34.13 ± 0.2% | 1955.31 ± 0.3% | 49.70 ± 16.3% | 0.64 ± 0.0% | 84.24 ± 0.5% | 3546.53 ± 1.2% | 4.17 | 1.00 | 1.81 | 71.08 |
| class: two capitalized words, second text | 5359 | 545.35 ± 0.9% | 547.83 ± 1.3% | 30.13 ± 0.1% | 475.99 ± 0.4% | 43.63 ± 17.8% | 19.41 ± 0.3% | 89.71 ± 0.2% | 546.31 ± 2.1% | 1.00 | 1.00 | 1.15 | 12.50 |
| other: a word between two words | 6104 | 797.09 ± 0.2% | 631.42 ± 0.5% | 30.04 ± 0.1% | 778.06 ± 1.5% | 140.35 ± 16.8% | 13.03 ± 0.1% | 98.73 ± 0.2% | 798.39 ± 0.7% | 1.26 | 1.00 | 1.02 | 5.68 |
| other: a number before a unit, second text | 1481 | 7664.49 ± 0.5% | 1370.41 ± 0.2% | 32.94 ± 0.1% | 7451.59 ± 0.1% | 52.43 ± 8.4% | 20.64 ± 0.2% | 92.68 ± 2.0% | 7627.70 ± 0.6% | 5.59 | 1.00 | 1.03 | 146.20 |
| other: a heading's start tag | 110 | 16142.58 ± 0.1% | 751.99 ± 0.1% | 33.93 ± 0.1% | 1765.81 ± 0.4% | 1681.28 ± 6.0% | 18.71 ± 0.3% | 123.85 ± 0.0% | 16144.42 ± 0.1% | 21.47 | 1.00 | 9.14 | 9.60 |
| other: a whole word | 217 | 18996.81 ± 0.2% | 619.43 ± 0.5% | 33.34 ± 0.4% | 16215.14 ± 0.5% | 65.64 ± 0.3% | 17.36 ± 0.2% | 76.35 ± 0.3% | 18962.91 ± 0.1% | 30.67 | 1.00 | 1.17 | 289.42 |
| other: a line's first word, second text | 3716 | 3142.72 ± 2.8% | 618.20 ± 0.6% | 37.97 ± 0.6% | 2266.46 ± 1.0% | 86.46 ± 3.9% | refused | refused | 3188.92 ± 1.6% | 5.08 | 0.99 | 1.39 | 36.35 |
| other: fourteen octets before an x | 87 | 28747.50 ± 0.2% | 327.88 ± 0.5% | 10.18 ± 0.4% | 4437.17 ± 0.1% | 13.22 ± 0.3% | differs | 25.29 ± 0.4% | 28746.10 ± 0.5% | 87.68 | 1.00 | 6.48 | 2174.80 |
| other: a Greek word | 21815 | 546.57 ± 0.3% | 415.87 ± 0.1% | 47.21 ± 0.1% | 300.03 ± 0.3% | 66.81 ± 7.7% | differs | refused | 547.75 ± 0.5% | 1.31 | 1.00 | 1.82 | 8.18 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.68 ± 0.2% | 33.68 ± 0.1% | 1.31 ± 0.1% | 18.89 ± 0.2% | 3.44 ± 0.1% | differs | 5.70 ± 0.5% | 33.64 ± 0.4% | 1.00 | 1.00 | 1.78 | 9.79 |
| a UUID | 32895 | 27.23 ± 0.1% | 28.33 ± 0.2% | 1.06 ± 0.4% | 14.55 ± 0.1% | 3.54 ± 0.3% | 0.82 ± 0.2% | 4.63 ± 0.9% | 28.25 ± 0.4% | 0.96 | 0.96 | 1.87 | 7.70 |
| an IPv4 address | 33176 | 44.67 ± 0.2% | 44.76 ± 0.2% | 2.95 ± 0.2% | 27.65 ± 0.2% | 8.35 ± 0.4% | differs | 5.90 ± 0.5% | 44.71 ± 0.4% | 1.00 | 1.00 | 1.62 | 5.35 |
| a date and time | 32954 | 39.21 ± 0.4% | 39.29 ± 0.1% | 2.16 ± 0.2% | 20.81 ± 0.2% | 9.03 ± 2.4% | 1.46 ± 0.0% | 9.66 ± 0.6% | 39.20 ± 0.5% | 1.00 | 1.00 | 1.88 | 4.34 |
| a field path | 32606 | 37.51 ± 0.2% | 37.58 ± 0.2% | 1.49 ± 0.2% | 22.32 ± 0.1% | 4.31 ± 0.2% | differs | 3.93 ± 1.0% | 37.61 ± 0.4% | 1.00 | 1.00 | 1.68 | 8.70 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 14.48 ± 0.3% | 14.50 ± 0.3% | 14.48 ± 0.4% | 13.22 ± 0.2% | 6.60 ± 3.3% | 1.09 ± 0.5% | none | 14.51 ± 0.5% | 1.00 | 1.00 | 1.09 | 2.19 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 250.15 ± 0.2% | 250.50 ± 0.4% | 290.72 ± 0.2% | 109.18 ± 0.7% | 287.69 ± 2.0% | 577.89 ± 2.2% | 4525.54 ± 5.1% | 249.76 ± 0.3% | 1.00 | 1.00 | 2.29 | 0.87 |
| a UUID | 62 | 170.35 ± 0.2% | 170.39 ± 0.5% | 188.32 ± 0.0% | 56.04 ± 0.6% | 133.72 ± 3.1% | 212.00 ± 1.0% | 5901.25 ± 0.5% | 170.28 ± 0.4% | 1.00 | 1.00 | 3.04 | 1.27 |
| an IPv4 address | 29 | 499.31 ± 1.0% | 499.63 ± 0.4% | 692.78 ± 0.2% | 95.72 ± 0.1% | 178.89 ± 1.1% | 365.52 ± 0.2% | 10016.48 ± 2.9% | 499.53 ± 0.4% | 1.00 | 1.00 | 5.22 | 2.79 |
| a date and time | 56 | 327.65 ± 0.4% | 327.22 ± 0.2% | 400.74 ± 0.2% | 90.48 ± 1.8% | 186.81 ± 0.9% | 380.01 ± 1.6% | 7043.94 ± 0.5% | 327.36 ± 0.7% | 1.00 | 1.00 | 3.62 | 1.75 |
| a field path | 39 | 247.34 ± 0.3% | 246.96 ± 0.3% | 286.05 ± 0.2% | 101.11 ± 0.2% | 268.85 ± 1.4% | 592.17 ± 2.9% | 5882.15 ± 4.8% | 246.39 ± 0.2% | 1.00 | 1.00 | 2.45 | 0.92 |
| literal: a word | 7 | 666.82 ± 0.7% | 715.06 ± 0.9% | 1175.40 ± 0.1% | 634.86 ± 0.2% | 835.35 ± 1.5% | 1156.52 ± 0.4% | 34956.45 ± 0.3% | 666.56 ± 0.4% | 0.93 | 1.00 | 1.05 | 0.80 |
| literal: a word that is not there | 8 | 640.65 ± 1.2% | 681.63 ± 0.9% | 1095.39 ± 0.5% | 576.54 ± 0.2% | 795.21 ± 0.8% | 1072.63 ± 0.4% | 33707.81 ± 0.2% | 641.34 ± 0.9% | 0.94 | 1.00 | 1.11 | 0.81 |
| literal: one of four words | 26 | 272.25 ± 0.1% | 417.20 ± 0.2% | 541.36 ± 0.2% | 54.65 ± 0.5% | 319.23 ± 1.7% | 399.40 ± 1.3% | 22403.61 ± 0.1% | 272.39 ± 0.2% | 0.65 | 1.00 | 4.98 | 0.85 |
| literal: a word in any case | 11 | 503.23 ± 0.7% | 533.84 ± 1.3% | 763.73 ± 0.4% | 17.63 ± 0.2% | 874.24 ± 1.9% | refused | 29979.92 ± 0.8% | 503.83 ± 1.8% | 0.94 | 1.00 | 28.55 | 0.58 |
| literal: an href attribute | 12 | 357.41 ± 0.1% | 367.00 ± 0.3% | 466.44 ± 0.1% | 43.41 ± 0.6% | 636.47 ± 1.5% | 947.09 ± 1.3% | 26994.36 ± 0.4% | 357.39 ± 0.2% | 0.97 | 1.00 | 8.23 | 0.56 |
| literal: a word, second text | 10 | 580.32 ± 0.9% | 627.11 ± 0.7% | 964.41 ± 0.1% | 538.65 ± 1.4% | 707.35 ± 1.7% | 962.69 ± 0.3% | 33076.04 ± 0.1% | 578.93 ± 0.1% | 0.93 | 1.00 | 1.08 | 0.82 |
| class: two capitalized words | 23 | 519.72 ± 0.6% | 553.86 ± 0.6% | 794.78 ± 0.3% | 128.62 ± 0.2% | 654.64 ± 1.9% | 896.55 ± 0.7% | 7850.48 ± 0.2% | 520.92 ± 0.2% | 0.94 | 1.00 | 4.04 | 0.79 |
| class: a word that ends in ing | 9 | 627.64 ± 1.1% | 693.80 ± 0.7% | 1171.35 ± 0.2% | 168.52 ± 0.5% | 977.66 ± 1.4% | 1315.20 ± 0.8% | 20086.97 ± 1.4% | 628.81 ± 0.3% | 0.90 | 1.00 | 3.72 | 0.64 |
| class: a word in capitals | 16 | 588.14 ± 0.9% | 625.88 ± 0.5% | 1008.53 ± 0.5% | 172.99 ± 0.4% | 973.90 ± 0.6% | 1261.66 ± 1.1% | 10504.18 ± 0.9% | 587.70 ± 0.9% | 0.94 | 1.00 | 3.40 | 0.60 |
| class: a number | 6 | 730.26 ± 1.3% | 790.33 ± 0.5% | 1493.99 ± 0.2% | 46.99 ± 0.7% | 1804.50 ± 0.8% | 2305.43 ± 0.9% | 29774.54 ± 0.1% | 735.32 ± 1.3% | 0.92 | 0.99 | 15.54 | 0.40 |
| class: two capitalized words, second text | 23 | 520.99 ± 0.2% | 554.85 ± 0.4% | 796.26 ± 0.2% | 127.73 ± 1.1% | 668.99 ± 0.9% | 922.42 ± 0.7% | 7852.01 ± 0.6% | 521.01 ± 0.2% | 0.94 | 1.00 | 4.08 | 0.78 |
| other: a word between two words | 13 | 579.20 ± 0.2% | 595.30 ± 0.8% | 888.97 ± 0.0% | 168.09 ± 0.4% | 649.86 ± 1.4% | 986.31 ± 0.5% | 18585.40 ± 0.7% | 580.18 ± 0.2% | 0.97 | 1.00 | 3.45 | 0.89 |
| other: a number before a unit, second text | 15 | 449.77 ± 1.1% | 487.12 ± 1.4% | 687.18 ± 0.1% | 44.90 ± 0.9% | 832.47 ± 0.8% | 1117.13 ± 1.8% | 20290.81 ± 1.4% | 450.19 ± 0.3% | 0.92 | 1.00 | 10.02 | 0.54 |
| other: a heading's start tag | 13 | 380.68 ± 0.4% | 383.59 ± 1.1% | 494.34 ± 0.1% | 42.40 ± 0.5% | 806.88 ± 1.4% | 1088.28 ± 2.4% | 23848.97 ± 1.4% | 381.16 ± 0.2% | 0.99 | 1.00 | 8.98 | 0.47 |
| other: a whole word | 11 | 600.84 ± 0.3% | 635.50 ± 1.0% | 975.47 ± 0.3% | 151.78 ± 0.9% | 739.43 ± 1.7% | 1018.37 ± 0.6% | 34195.04 ± 0.3% | 601.26 ± 0.2% | 0.95 | 1.00 | 3.96 | 0.81 |
| other: a line's first word, second text | 17 | 597.12 ± 0.3% | 629.50 ± 0.7% | 994.38 ± 0.3% | 162.53 ± 0.4% | 921.43 ± 1.4% | refused | refused | 597.84 ± 0.2% | 0.95 | 1.00 | 3.67 | 0.65 |
| other: fourteen octets before an x | 16 | 128.25 ± 0.3% | 172.95 ± 0.5% | 198.05 ± 0.1% | 16.15 ± 0.2% | 586.58 ± 3.0% | 510.81 ± 0.6% | 16459.06 ± 1.3% | 128.40 ± 0.2% | 0.74 | 1.00 | 7.94 | 0.22 |
| other: a Greek word | 8 | 525.31 ± 0.4% | 692.21 ± 0.5% | 1199.84 ± 0.7% | 53.49 ± 0.2% | 1812.38 ± 1.3% | 2184.57 ± 0.6% | refused | 526.05 ± 0.3% | 0.76 | 1.00 | 9.82 | 0.29 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22313.31 ± 0.3% | not timed | not timed | 17717.90 ± 0.1% | 3210.97 ± 20.0% | not timed | not timed | 22331.49 ± 0.2% | | 1.00 | 1.26 | 6.95 |
| 01-literal/sherlock-casei-en | 522 | 14034.85 ± 0.1% | not timed | not timed | 3514.68 ± 0.1% | 42.04 ± 0.2% | not timed | not timed | 14036.16 ± 0.1% | | 1.00 | 3.99 | 333.86 |
| 01-literal/sherlock-ru | 724 | 22320.94 ± 0.3% | not timed | not timed | 17947.47 ± 0.1% | 1965.27 ± 4.6% | not timed | not timed | 22330.89 ± 0.5% | | 1.00 | 1.24 | 11.36 |
| 01-literal/sherlock-casei-ru | 746 | 6172.37 ± 0.2% | not timed | not timed | 3399.91 ± 0.6% | 42.59 ± 0.0% | not timed | not timed | 6174.24 ± 0.3% | | 1.00 | 1.82 | 144.94 |
| 01-literal/sherlock-zh | 30 | 22968.88 ± 0.0% | not timed | not timed | 19829.57 ± 0.0% | 3054.24 ± 1.4% | not timed | not timed | 22965.30 ± 0.2% | | 1.00 | 1.16 | 7.52 |
| 02-literal-alternate/sherlock-en | 714 | 6903.84 ± 0.7% | not timed | not timed | 3804.61 ± 0.0% | 22.54 ± 11.1% | not timed | not timed | 6911.62 ± 0.1% | | 1.00 | 1.81 | 306.31 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2585.91 ± 9.5% | not timed | not timed | 777.91 ± 0.5% | 14.29 ± 0.3% | not timed | not timed | 2545.93 ± 6.5% | | 1.02 | 3.32 | 180.94 |
| 02-literal-alternate/sherlock-ru | 899 | 5833.56 ± 1.0% | not timed | not timed | 3152.24 ± 0.5% | 29.79 ± 0.1% | not timed | not timed | 5841.18 ± 0.3% | | 1.00 | 1.85 | 195.83 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2170.10 ± 5.8% | not timed | not timed | 1272.85 ± 0.3% | 11.98 ± 0.5% | not timed | not timed | 2196.70 ± 4.0% | | 0.99 | 1.70 | 181.08 |
| 02-literal-alternate/sherlock-zh | 207 | 7621.18 ± 0.1% | not timed | not timed | 3965.74 ± 0.0% | 41.96 ± 0.1% | not timed | not timed | 7623.99 ± 0.0% | | 1.00 | 1.92 | 181.64 |
| 03-date/ascii | 111817 | 143.11 ± 1.3% | not timed | not timed | 107.21 ± 0.1% | 0.30 ± 4.3% | not timed | not timed | 142.66 ± 0.5% | | 1.00 | 1.33 | 482.33 |
| 04-ruff-noqa/real | 84 | 545.82 ± 0.1% | not timed | not timed | 438.28 ± 0.3% | 23.95 ± 0.8% | not timed | not timed | 546.71 ± 0.2% | | 1.00 | 1.25 | 22.79 |
| 04-ruff-noqa/tweaked | 44 | 1039.46 ± 0.3% | not timed | not timed | 512.81 ± 0.1% | 464.40 ± 1.4% | not timed | not timed | 1038.74 ± 0.3% | | 1.00 | 2.03 | 2.24 |
| 05-lexer-veryl/single | 124800 | 6.60 ± 4.1% | not timed | not timed | 6.15 ± 0.6% | 0.31 ± 6.0% | not timed | not timed | 6.81 ± 0.5% | | 0.97 | 1.07 | 21.42 |
| 06-cloud-flare-redos/original | 107 | 470.57 ± 0.1% | not timed | not timed | 232.99 ± 0.2% | 29.31 ± 0.1% | not timed | not timed | 470.56 ± 0.1% | | 1.00 | 2.02 | 16.06 |
| 06-cloud-flare-redos/simplified-short | 102 | 471.93 ± 0.1% | not timed | not timed | 239.24 ± 0.1% | 31.24 ± 0.2% | not timed | not timed | 468.28 ± 0.2% | | 1.01 | 1.97 | 15.10 |
| 06-cloud-flare-redos/simplified-long | 10000 | 573.13 ± 0.1% | not timed | not timed | 265.09 ± 0.1% | 32.81 ± 0.1% | not timed | not timed | 573.56 ± 0.1% | | 1.00 | 2.16 | 17.47 |
| 07-unicode-character-data/parse-line | 558784 | 297.96 ± 5.3% | not timed | not timed | 202.68 ± 0.6% | 55.09 ± 57.5% | not timed | not timed | 298.23 ± 2.5% | | 1.00 | 1.47 | 5.41 |
| 08-words/all-english | 56691 | 142.88 ± 0.9% | not timed | not timed | 86.94 ± 0.4% | 16.18 ± 4.2% | not timed | not timed | 143.28 ± 1.1% | | 1.00 | 1.64 | 8.83 |
| 08-words/long-english | 839 | 638.30 ± 0.2% | not timed | not timed | 579.58 ± 0.2% | 42.26 ± 2.1% | not timed | not timed | 641.15 ± 0.4% | | 1.00 | 1.10 | 15.10 |
| 09-aws-keys/full | 0 | 1089.07 ± 0.1% | not timed | not timed | 544.80 ± 0.2% | 77.16 ± 2.3% | not timed | not timed | 1089.14 ± 0.3% | | 1.00 | 2.00 | 14.11 |
| 09-aws-keys/quick | 0 | 1251.82 ± 0.4% | not timed | not timed | 1080.26 ± 0.2% | 549.32 ± 2.0% | not timed | not timed | 1254.80 ± 0.5% | | 1.00 | 1.16 | 2.28 |
| 10-bounded-repeat/letters-en | 1833 | 693.42 ± 2.9% | not timed | not timed | 582.62 ± 2.0% | 26.92 ± 0.3% | not timed | not timed | 694.28 ± 1.0% | | 1.00 | 1.19 | 25.76 |
| 10-bounded-repeat/letters-ru | 3475 | 564.75 ± 4.4% | not timed | not timed | 525.40 ± 7.2% | 28.18 ± 13.7% | not timed | not timed | 553.82 ± 3.0% | | 1.02 | 1.07 | 20.04 |
| 10-bounded-repeat/context | 53 | 138.02 ± 2.4% | not timed | not timed | 80.69 ± 1.0% | 26.47 ± 0.6% | not timed | not timed | 138.43 ± 2.2% | | 1.00 | 1.71 | 5.21 |
| 10-bounded-repeat/capitals | 11 | 651.49 ± 7.5% | not timed | not timed | 596.96 ± 0.5% | 46.51 ± 0.2% | not timed | not timed | 656.07 ± 7.4% | | 0.99 | 1.09 | 14.01 |
| 11-unstructured-to-json/extract | 600 | 113.83 ± 0.6% | not timed | not timed | 85.76 ± 0.2% | 59.12 ± 0.1% | not timed | not timed | 114.24 ± 0.3% | | 1.00 | 1.33 | 1.93 |
| 12-dictionary/single | 1 | 583.14 ± 1.5% | not timed | not timed | 543.89 ± 0.5% | 0.59 ± 0.5% | not timed | not timed | 581.36 ± 1.2% | | 1.00 | 1.07 | 985.58 |
| 14-quadratic/1x | 100 | 33.27 ± 0.4% | not timed | not timed | 9.76 ± 0.0% | 1.15 ± 1.0% | not timed | not timed | 32.84 ± 0.1% | | 1.01 | 3.41 | 28.91 |
| 14-quadratic/2x | 200 | 30.64 ± 0.3% | not timed | not timed | 6.12 ± 0.1% | 0.62 ± 0.7% | not timed | not timed | 30.24 ± 0.3% | | 1.01 | 5.00 | 49.38 |
| 14-quadratic/10x | 1000 | 17.79 ± 0.1% | not timed | not timed | 1.21 ± 0.1% | 0.14 ± 1.5% | not timed | not timed | 17.72 ± 0.3% | | 1.00 | 14.70 | 130.17 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.36 ± 0.6% | not timed | not timed | 0.39 ± 0.8% | 0.74 ± 1.5% | not timed | not timed | 1.37 ± 0.4% | | 0.99 | 3.48 | 1.84 |
| 04-ruff-noqa/compile-real | 1 | 118.40 ± 0.2% | not timed | not timed | 16.25 ± 0.6% | 191.96 ± 0.6% | not timed | not timed | 118.50 ± 0.1% | | 1.00 | 7.29 | 0.62 |
| 05-lexer-veryl/compile-single | 1 | 17.20 ± 1.3% | not timed | not timed | 3.09 ± 0.8% | 9.01 ± 2.9% | not timed | not timed | 17.23 ± 0.3% | | 1.00 | 5.56 | 1.91 |
| 07-unicode-character-data/compile | 1 | 136.90 ± 1.3% | not timed | not timed | 32.45 ± 0.2% | 49.64 ± 1.3% | not timed | not timed | 137.29 ± 0.8% | | 1.00 | 4.22 | 2.76 |
| 09-aws-keys/compile-full | 1 | 66.99 ± 1.3% | not timed | not timed | 9.66 ± 0.6% | 32.10 ± 1.6% | not timed | not timed | 66.95 ± 0.3% | | 1.00 | 6.93 | 2.09 |
| 09-aws-keys/compile-quick | 1 | 219.82 ± 0.6% | not timed | not timed | 57.78 ± 1.7% | 181.78 ± 1.6% | not timed | not timed | 220.80 ± 0.1% | | 1.00 | 3.80 | 1.21 |
| 10-bounded-repeat/compile-context | 1 | 83.05 ± 0.8% | not timed | not timed | 12.62 ± 0.3% | 21.50 ± 0.7% | not timed | not timed | 83.16 ± 0.3% | | 1.00 | 6.58 | 3.86 |
| 10-bounded-repeat/compile-capitals | 1 | 99.85 ± 1.0% | not timed | not timed | 9.18 ± 0.4% | 31.37 ± 2.3% | not timed | not timed | 100.13 ± 1.1% | | 1.00 | 10.87 | 3.18 |
| 11-unstructured-to-json/compile | 1 | 205.90 ± 1.2% | not timed | not timed | 51.00 ± 0.3% | 94.15 ± 0.7% | not timed | not timed | 205.96 ± 0.7% | | 1.00 | 4.04 | 2.19 |
| 12-dictionary/compile-single | 1 | 0.40 ± 2.2% | not timed | not timed | 0.08 ± 0.7% | 0.12 ± 8.5% | not timed | not timed | 0.40 ± 0.9% | | 0.99 | 5.12 | 3.31 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.78 ± 1.3% | not timed | not timed | 7.87 ± 0.2% | 0.78 ± 11.4% | not timed | not timed | 10.16 ± 1.1% | | 0.96 | 1.24 | 12.60 |
| dictionary/search/english-10 | 690 | 467.38 ± 6.5% | not timed | not timed | 249.69 ± 2.7% | 0.01 ± 0.5% | not timed | not timed | 479.69 ± 6.7% | | 0.97 | 1.87 | 44174.18 |
| dictionary/search/english-15 | 15 | 582.58 ± 1.6% | not timed | not timed | 546.24 ± 0.2% | 0.56 ± 0.2% | not timed | not timed | 581.48 ± 1.3% | | 1.00 | 1.07 | 1049.30 |
| folly/awyer-inn-busted | 1 | 32969.69 ± 0.2% | not timed | not timed | 149.17 ± 0.3% | 58.56 ± 0.1% | not timed | not timed | 32973.65 ± 0.3% | | 1.00 | 221.02 | 563.03 |
| folly/literal-never-match-rare | 0 | 24560.62 ± 1.0% | not timed | not timed | 20355.63 ± 0.4% | 38872.43 ± 0.7% | not timed | not timed | 24564.84 ± 1.1% | | 1.00 | 1.21 | 0.63 |
| folly/literal-never-match-frequent | 0 | 14834.18 ± 7.3% | not timed | not timed | 20313.86 ± 0.1% | 2026.22 ± 0.4% | not timed | not timed | 14909.13 ± 6.5% | | 0.99 | 0.73 | 7.32 |
| folly/literal-never-match-tricksy | 1 | 11224.97 ± 0.2% | not timed | not timed | 5890.68 ± 3.9% | 2903.71 ± 0.1% | not timed | not timed | 11229.26 ± 0.0% | | 1.00 | 1.91 | 3.87 |
| grep/every-line | 239963 | 1481.85 ± 0.6% | not timed | not timed | 1047.59 ± 0.1% | 430.49 ± 20.1% | not timed | not timed | 1485.81 ± 1.1% | | 1.00 | 1.41 | 3.44 |
| grep/long-words-ascii | 5073 | 583.31 ± 0.1% | not timed | not timed | 494.21 ± 0.3% | 59.85 ± 7.0% | not timed | not timed | 583.34 ± 0.4% | | 1.00 | 1.18 | 9.75 |
| imported/leipzig/twain | 811 | 22640.71 ± 1.3% | not timed | not timed | 19826.43 ± 0.0% | 12482.60 ± 9.5% | not timed | not timed | 22711.01 ± 0.5% | | 1.00 | 1.14 | 1.81 |
| imported/leipzig/twain-insensitive | 965 | 9582.34 ± 3.4% | not timed | not timed | 3992.17 ± 0.4% | 52.38 ± 0.2% | not timed | not timed | 9816.07 ± 3.5% | | 0.98 | 2.40 | 182.93 |
| imported/leipzig/shing | 1540 | 16603.11 ± 5.0% | not timed | not timed | 14108.43 ± 0.3% | 44.38 ± 0.3% | not timed | not timed | 17246.80 ± 4.9% | | 0.96 | 1.18 | 374.08 |
| imported/leipzig/huck-saw | 262 | 7770.62 ± 3.8% | not timed | not timed | 5256.92 ± 1.1% | 42.72 ± 8.7% | not timed | not timed | 7967.61 ± 3.7% | | 0.98 | 1.48 | 181.90 |
| imported/leipzig/word-ending-nn | 262 | 613.44 ± 0.8% | not timed | not timed | 591.11 ± 0.2% | 33.44 ± 0.1% | not timed | not timed | 615.48 ± 0.9% | | 1.00 | 1.04 | 18.35 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11547.94 ± 1.4% | not timed | not timed | 4666.03 ± 0.2% | 14.26 ± 0.1% | not timed | not timed | 11648.16 ± 1.4% | | 0.99 | 2.47 | 809.90 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7424.83 ± 3.4% | not timed | not timed | 5185.87 ± 0.4% | 22.73 ± 5.3% | not timed | not timed | 7634.44 ± 3.1% | | 0.97 | 1.43 | 326.65 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4038.12 ± 1.7% | not timed | not timed | 506.37 ± 0.6% | 14.19 ± 0.1% | not timed | not timed | 4065.48 ± 2.2% | | 0.99 | 7.97 | 284.52 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7072.17 ± 3.8% | not timed | not timed | 590.81 ± 0.9% | 14.52 ± 0.1% | not timed | not timed | 7086.07 ± 4.2% | | 1.00 | 11.97 | 486.93 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6947.03 ± 3.8% | not timed | not timed | 592.44 ± 0.4% | 12.20 ± 0.4% | not timed | not timed | 7075.57 ± 2.7% | | 0.98 | 11.73 | 569.63 |
| imported/leipzig/tom-river | 2 | 6329.51 ± 2.2% | not timed | not timed | 4985.16 ± 0.4% | 41.77 ± 0.2% | not timed | not timed | 6429.45 ± 2.4% | | 0.98 | 1.27 | 151.52 |
| imported/leipzig/ing | 78424 | 608.09 ± 1.0% | not timed | not timed | 548.41 ± 0.4% | 35.74 ± 4.3% | not timed | not timed | 609.26 ± 1.1% | | 1.00 | 1.11 | 17.01 |
| imported/leipzig/ing-whitespace | 55248 | 1947.63 ± 1.0% | not timed | not timed | 2233.28 ± 0.6% | 27.12 ± 4.3% | not timed | not timed | 1951.35 ± 0.6% | | 1.00 | 0.87 | 71.83 |
| imported/leipzig/awyer-inn | 209 | 6022.83 ± 2.9% | not timed | not timed | 3966.18 ± 0.7% | 29.95 ± 0.1% | not timed | not timed | 6096.20 ± 3.3% | | 0.99 | 1.52 | 201.10 |
| imported/leipzig/quotes-bounded | 8886 | 2454.36 ± 1.9% | not timed | not timed | 3063.75 ± 1.0% | 48.95 ± 0.2% | not timed | not timed | 2471.96 ± 1.4% | | 0.99 | 0.80 | 50.14 |
| imported/leipzig/non-ascii-alternate | 2 | 12119.25 ± 2.7% | not timed | not timed | 5335.24 ± 0.3% | 64.72 ± 0.1% | not timed | not timed | 12307.68 ± 2.8% | | 0.98 | 2.27 | 187.26 |
| imported/leipzig/math-symbols | 69 | 2706.08 ± 1.8% | not timed | not timed | 596.44 ± 0.6% | 46.93 ± 0.1% | not timed | not timed | 2701.58 ± 1.0% | | 1.00 | 4.54 | 57.66 |
| imported/leipzig/bounded-strings-ending-z | 0 | 603.54 ± 0.2% | not timed | not timed | 595.56 ± 0.6% | 30.79 ± 0.1% | not timed | not timed | 591.35 ± 0.3% | | 1.02 | 1.01 | 19.60 |
| imported/lh3lh3-reb/uri | 17549 | 1174.97 ± 0.6% | not timed | not timed | 1193.93 ± 0.5% | 35.91 ± 2.8% | not timed | not timed | 1176.90 ± 1.0% | | 1.00 | 0.98 | 32.72 |
| imported/lh3lh3-reb/email | 15057 | 1554.57 ± 0.6% | not timed | not timed | 1244.51 ± 0.1% | 39.46 ± 2.5% | not timed | not timed | 1562.08 ± 0.7% | | 1.00 | 1.25 | 39.40 |
| imported/lh3lh3-reb/date | 668 | 1288.88 ± 1.0% | not timed | not timed | 1106.61 ± 0.2% | 59.63 ± 4.1% | not timed | not timed | 1290.26 ± 0.5% | | 1.00 | 1.16 | 21.61 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 763.97 ± 0.4% | not timed | not timed | 435.06 ± 0.0% | 19.93 ± 1.3% | not timed | not timed | 764.92 ± 0.3% | | 1.00 | 1.76 | 38.33 |
| imported/mariomka/email | 92 | 31530.06 ± 2.0% | not timed | not timed | 33155.38 ± 1.1% | 42.32 ± 0.1% | not timed | not timed | 32039.64 ± 2.0% | | 0.98 | 0.95 | 745.00 |
| imported/mariomka/uri | 5301 | 6181.10 ± 0.8% | not timed | not timed | 6401.38 ± 0.9% | 42.42 ± 0.2% | not timed | not timed | 6176.79 ± 1.4% | | 1.00 | 0.97 | 145.72 |
| imported/mariomka/ip | 5 | 2929.43 ± 3.3% | not timed | not timed | 3065.42 ± 0.2% | 27.66 ± 0.9% | not timed | not timed | 2917.79 ± 5.2% | | 1.00 | 0.96 | 105.89 |
| imported/rsc/no-exponential | 0 | 804.55 ± 0.1% | not timed | not timed | 375.08 ± 0.1% | 29.57 ± 0.3% | not timed | not timed | 812.30 ± 0.1% | | 0.99 | 2.14 | 27.21 |
| imported/rsc/literal | 1 | 3003.36 ± 2.5% | not timed | not timed | 1763.60 ± 0.2% | 243.47 ± 23.5% | not timed | not timed | 3020.38 ± 7.5% | | 0.99 | 1.70 | 12.34 |
| imported/rsc/not-literal | 2 | 1194.74 ± 1.2% | not timed | not timed | 979.70 ± 0.1% | 59.41 ± 8.4% | not timed | not timed | 1193.82 ± 0.2% | | 1.00 | 1.22 | 20.11 |
| imported/rsc/match-class | 1 | 2308.33 ± 0.3% | not timed | not timed | 2186.09 ± 0.1% | 76.23 ± 7.3% | not timed | not timed | 2320.63 ± 1.3% | | 0.99 | 1.06 | 30.28 |
| imported/rsc/match-class-in-range | 1 | 2329.86 ± 4.5% | not timed | not timed | 2726.65 ± 0.7% | 77.85 ± 3.5% | not timed | not timed | 2318.62 ± 0.4% | | 1.00 | 0.85 | 29.93 |
| imported/rsc/match-class-unicode | 1 | 590.75 ± 1.4% | not timed | not timed | 512.95 ± 0.1% | 86.70 ± 7.4% | not timed | not timed | 594.75 ± 0.7% | | 0.99 | 1.15 | 6.81 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1823.26 ± 0.4% | not timed | not timed | 1011.19 ± 0.2% | 310.31 ± 0.5% | not timed | not timed | 1798.55 ± 0.3% | | 1.01 | 1.80 | 5.88 |
| imported/rsc/anchored-literal-long-non-match | 0 | 27192.78 ± 0.3% | not timed | not timed | 15233.20 ± 0.1% | 4662.39 ± 0.4% | not timed | not timed | 27150.08 ± 0.5% | | 1.00 | 1.79 | 5.83 |
| imported/rsc/anchored-literal-short-match | 4 | 920.04 ± 1.9% | not timed | not timed | 517.92 ± 0.0% | 109.60 ± 7.1% | not timed | not timed | 922.53 ± 1.2% | | 1.00 | 1.78 | 8.39 |
| imported/rsc/anchored-literal-long-match | 4 | 13617.57 ± 5.6% | not timed | not timed | 7728.58 ± 0.1% | 1582.24 ± 2.5% | not timed | not timed | 13724.03 ± 6.1% | | 0.99 | 1.76 | 8.61 |
| imported/rsc/one-pass-short | 17 | 512.67 ± 1.7% | not timed | not timed | 237.71 ± 0.1% | 36.42 ± 20.1% | not timed | not timed | 510.80 ± 6.8% | | 1.00 | 2.16 | 14.08 |
| imported/rsc/one-pass-short-not | 17 | 309.50 ± 2.7% | not timed | not timed | 254.22 ± 0.1% | 37.13 ± 15.0% | not timed | not timed | 308.49 ± 1.6% | | 1.00 | 1.22 | 8.34 |
| imported/rsc/one-pass-long-prefix | 26 | 472.37 ± 5.7% | not timed | not timed | 292.34 ± 0.1% | 128.15 ± 7.9% | not timed | not timed | 485.87 ± 1.4% | | 0.97 | 1.62 | 3.69 |
| imported/rsc/one-pass-long-prefix-not | 26 | 485.43 ± 6.5% | not timed | not timed | 292.72 ± 0.1% | 88.04 ± 10.9% | not timed | not timed | 483.29 ± 5.4% | | 1.00 | 1.66 | 5.51 |
| imported/rsc/long-needle1 | 31 | 24570.80 ± 0.0% | not timed | not timed | 20299.53 ± 0.0% | 5.08 ± 1.3% | not timed | not timed | 24578.96 ± 0.1% | | 1.00 | 1.21 | 4840.46 |
| imported/rsc/long-needle2 | 31 | 24569.49 ± 0.0% | not timed | not timed | 297.95 ± 0.2% | 5.10 ± 0.5% | not timed | not timed | 24579.38 ± 0.1% | | 1.00 | 82.46 | 4819.27 |
| imported/rsc/easy0-32 | 26 | 1843.15 ± 0.9% | not timed | not timed | 1830.29 ± 0.2% | 182.13 ± 11.8% | not timed | not timed | 1844.30 ± 1.7% | | 1.00 | 1.01 | 10.12 |
| imported/rsc/easy0-1k | 26 | 16082.47 ± 1.4% | not timed | not timed | 13739.73 ± 0.1% | 2740.45 ± 16.5% | not timed | not timed | 16066.55 ± 1.7% | | 1.00 | 1.17 | 5.87 |
| imported/rsc/easy0-32k | 26 | 24345.91 ± 0.0% | not timed | not timed | 20110.37 ± 0.2% | 21896.00 ± 9.7% | not timed | not timed | 24337.61 ± 3.0% | | 1.00 | 1.21 | 1.11 |
| imported/rsc/easy0-1mb | 26 | 24724.89 ± 0.1% | not timed | not timed | 20413.31 ± 0.0% | 39415.17 ± 0.1% | not timed | not timed | 24739.95 ± 0.0% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 891.29 ± 1.6% | not timed | not timed | 693.56 ± 0.1% | 177.61 ± 10.0% | not timed | not timed | 902.05 ± 9.7% | | 0.99 | 1.29 | 5.02 |
| imported/rsc/easy1-1k | 19 | 18322.16 ± 2.0% | not timed | not timed | 14185.44 ± 0.2% | 2992.25 ± 10.3% | not timed | not timed | 18463.66 ± 1.9% | | 0.99 | 1.29 | 6.12 |
| imported/rsc/easy1-32k | 19 | 577107.29 ± 3.2% | not timed | not timed | 446983.09 ± 0.4% | 23417.17 ± 21.0% | not timed | not timed | 579510.92 ± 1.0% | | 1.00 | 1.29 | 24.64 |
| imported/rsc/easy1-1mb | 19 | 18430063.96 ± 0.1% | not timed | not timed | 14418408.70 ± 0.2% | 39602.62 ± 0.1% | not timed | not timed | 18565134.44 ± 0.1% | | 0.99 | 1.28 | 465.37 |
| imported/rsc/medium-32 | 27 | 815.61 ± 1.4% | not timed | not timed | 678.26 ± 0.4% | 91.72 ± 6.3% | not timed | not timed | 815.82 ± 7.0% | | 1.00 | 1.20 | 8.89 |
| imported/rsc/medium-1k | 27 | 14393.92 ± 0.3% | not timed | not timed | 12146.78 ± 0.1% | 91.55 ± 1.0% | not timed | not timed | 14623.82 ± 0.6% | | 0.98 | 1.18 | 157.23 |
| imported/rsc/medium-32k | 27 | 448457.34 ± 0.3% | not timed | not timed | 379841.95 ± 0.1% | 64.55 ± 0.3% | not timed | not timed | 455140.17 ± 0.5% | | 0.99 | 1.18 | 6947.86 |
| imported/rsc/medium-1mb | 27 | 14344557.85 ± 0.1% | not timed | not timed | 11980114.94 ± 0.0% | 64.55 ± 0.2% | not timed | not timed | 14560387.34 ± 0.3% | | 0.99 | 1.20 | 222235.96 |
| imported/rsc/hard-32 | 58 | 428.32 ± 0.1% | not timed | not timed | 407.39 ± 0.1% | 63.55 ± 2.3% | not timed | not timed | 438.44 ± 5.1% | | 0.98 | 1.05 | 6.74 |
| imported/rsc/hard-1k | 27 | 13860.47 ± 0.1% | not timed | not timed | 12261.36 ± 0.2% | 52.38 ± 0.1% | not timed | not timed | 14088.92 ± 0.2% | | 0.98 | 1.13 | 264.64 |
| imported/rsc/hard-32k | 27 | 434202.51 ± 0.1% | not timed | not timed | 381075.48 ± 0.2% | 39.15 ± 0.1% | not timed | not timed | 442959.73 ± 0.2% | | 0.98 | 1.14 | 11090.54 |
| imported/rsc/hard-1mb | 51 | 8513744.95 ± 0.2% | not timed | not timed | 8083868.10 ± 0.0% | 39.32 ± 0.1% | not timed | not timed | 8679664.24 ± 0.0% | | 0.98 | 1.05 | 216551.40 |
| imported/rsc/reallyhard0-32 | 58 | 297.65 ± 0.1% | not timed | not timed | 256.75 ± 0.1% | 63.46 ± 8.5% | not timed | not timed | 297.29 ± 2.0% | | 1.00 | 1.16 | 4.69 |
| imported/rsc/reallyhard0-1k | 27 | 615.98 ± 0.1% | not timed | not timed | 576.84 ± 0.1% | 52.23 ± 0.7% | not timed | not timed | 612.03 ± 0.1% | | 1.01 | 1.07 | 11.79 |
| imported/rsc/reallyhard0-32k | 27 | 625.38 ± 0.2% | not timed | not timed | 594.25 ± 0.3% | 39.35 ± 0.4% | not timed | not timed | 621.31 ± 0.4% | | 1.01 | 1.05 | 15.89 |
| imported/rsc/reallyhard0-1mb | 51 | 609.38 ± 0.2% | not timed | not timed | 596.21 ± 0.2% | 39.25 ± 0.2% | not timed | not timed | 594.94 ± 0.2% | | 1.02 | 1.02 | 15.53 |
| imported/rsc/reallyreallyhard0-32 | 47 | 344.90 ± 1.6% | not timed | not timed | 220.34 ± 0.1% | 80.22 ± 7.9% | not timed | not timed | 344.22 ± 2.6% | | 1.00 | 1.57 | 4.30 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8133.39 ± 0.3% | not timed | not timed | 6877.91 ± 0.3% | 44.44 ± 0.1% | not timed | not timed | 8150.47 ± 0.2% | | 1.00 | 1.18 | 183.02 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23253.37 ± 0.1% | not timed | not timed | 19228.88 ± 0.0% | 33.48 ± 0.1% | not timed | not timed | 23258.87 ± 0.2% | | 1.00 | 1.21 | 694.57 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24659.22 ± 0.1% | not timed | not timed | 20333.17 ± 0.2% | 33.50 ± 0.1% | not timed | not timed | 24670.64 ± 0.0% | | 1.00 | 1.21 | 736.17 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 336.88 ± 5.5% | not timed | not timed | 241.30 ± 0.0% | 79.11 ± 7.2% | not timed | not timed | 337.67 ± 2.9% | | 1.00 | 1.40 | 4.26 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6965.41 ± 0.1% | not timed | not timed | 7302.21 ± 0.6% | 43.78 ± 0.1% | not timed | not timed | 6942.00 ± 0.2% | | 1.00 | 0.95 | 159.10 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22857.31 ± 0.0% | not timed | not timed | 19236.73 ± 0.0% | 33.17 ± 1.0% | not timed | not timed | 22890.34 ± 0.2% | | 1.00 | 1.19 | 688.99 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24611.98 ± 0.0% | not timed | not timed | 20321.67 ± 0.1% | 33.38 ± 0.2% | not timed | not timed | 24612.11 ± 0.0% | | 1.00 | 1.21 | 737.33 |
| imported/sherlock/name-sherlock | 776 | 22026.48 ± 2.3% | not timed | not timed | 19097.06 ± 0.1% | 11104.46 ± 7.9% | not timed | not timed | 22380.31 ± 1.9% | | 0.98 | 1.15 | 1.98 |
| imported/sherlock/name-holmes | 2766 | 15903.31 ± 4.6% | not timed | not timed | 16608.07 ± 0.4% | 3991.11 ± 7.8% | not timed | not timed | 16516.83 ± 1.5% | | 0.96 | 0.96 | 3.98 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22527.09 ± 9.0% | not timed | not timed | 19192.02 ± 0.0% | 10169.92 ± 22.5% | not timed | not timed | 22516.53 ± 4.3% | | 1.00 | 1.17 | 2.22 |
| imported/sherlock/name-sherlock-casei | 816 | 15199.43 ± 0.1% | not timed | not timed | 3856.68 ± 0.0% | 42.10 ± 0.1% | not timed | not timed | 15199.84 ± 0.1% | | 1.00 | 3.94 | 361.07 |
| imported/sherlock/name-holmes-casei | 2802 | 10753.47 ± 0.1% | not timed | not timed | 3303.29 ± 0.1% | 52.73 ± 0.4% | not timed | not timed | 10760.20 ± 0.1% | | 1.00 | 3.26 | 203.95 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12946.65 ± 0.0% | not timed | not timed | 3830.34 ± 0.1% | 42.07 ± 0.1% | not timed | not timed | 12943.33 ± 0.1% | | 1.00 | 3.38 | 307.74 |
| imported/sherlock/name-whitespace | 1461 | 17968.49 ± 1.7% | not timed | not timed | 15993.72 ± 0.2% | 8204.80 ± 16.9% | not timed | not timed | 17990.35 ± 1.6% | | 1.00 | 1.12 | 2.19 |
| imported/sherlock/name-alt1 | 1142 | 11460.11 ± 0.1% | not timed | not timed | 19697.97 ± 0.2% | 5682.00 ± 26.6% | not timed | not timed | 11462.32 ± 2.3% | | 1.00 | 0.58 | 2.02 |
| imported/sherlock/name-alt2 | 3542 | 9733.49 ± 0.8% | not timed | not timed | 3708.53 ± 0.1% | 43.06 ± 0.2% | not timed | not timed | 9733.50 ± 0.1% | | 1.00 | 2.62 | 226.06 |
| imported/sherlock/name-alt3 | 4507 | 6518.05 ± 0.4% | not timed | not timed | 3608.19 ± 0.1% | 13.44 ± 2.7% | not timed | not timed | 6522.58 ± 0.2% | | 1.00 | 1.81 | 484.92 |
| imported/sherlock/name-alt3-casei | 4593 | 2100.50 ± 11.4% | not timed | not timed | 331.80 ± 0.7% | 8.59 ± 0.4% | not timed | not timed | 2098.41 ± 5.5% | | 1.00 | 6.33 | 244.58 |
| imported/sherlock/name-alt4 | 3686 | 7298.93 ± 0.3% | not timed | not timed | 3928.64 ± 0.2% | 41.28 ± 0.1% | not timed | not timed | 7296.86 ± 0.1% | | 1.00 | 1.86 | 176.83 |
| imported/sherlock/name-alt4-casei | 4254 | 4133.66 ± 3.6% | not timed | not timed | 2877.96 ± 0.4% | 25.26 ± 0.4% | not timed | not timed | 4140.30 ± 1.6% | | 1.00 | 1.44 | 163.65 |
| imported/sherlock/name-alt5 | 4028 | 6827.90 ± 0.1% | not timed | not timed | 3667.13 ± 0.1% | 29.44 ± 3.5% | not timed | not timed | 6828.57 ± 0.1% | | 1.00 | 1.86 | 231.96 |
| imported/sherlock/name-alt5-casei | 4104 | 5015.49 ± 2.0% | not timed | not timed | 2397.02 ± 0.2% | 18.34 ± 0.2% | not timed | not timed | 5002.47 ± 0.8% | | 1.00 | 2.09 | 273.50 |
| imported/sherlock/no-match-uncommon | 0 | 24737.64 ± 0.1% | not timed | not timed | 20403.90 ± 0.1% | 36130.26 ± 0.0% | not timed | not timed | 24740.18 ± 0.1% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23293.48 ± 0.2% | not timed | not timed | 20405.39 ± 0.0% | 1219.23 ± 2.1% | not timed | not timed | 23300.13 ± 0.1% | | 1.00 | 1.14 | 19.11 |
| imported/sherlock/no-match-really-common | 0 | 18799.58 ± 0.1% | not timed | not timed | 19979.61 ± 3.0% | 1223.83 ± 0.3% | not timed | not timed | 18803.82 ± 0.1% | | 1.00 | 0.94 | 15.36 |
| imported/sherlock/the-lower | 21654 | 2387.97 ± 2.4% | not timed | not timed | 2977.21 ± 1.7% | 278.03 ± 16.8% | not timed | not timed | 2390.23 ± 2.9% | | 1.00 | 0.80 | 8.59 |
| imported/sherlock/the-upper | 2223 | 13660.69 ± 1.1% | not timed | not timed | 15129.88 ± 1.7% | 3139.03 ± 16.2% | not timed | not timed | 13733.78 ± 0.4% | | 0.99 | 0.90 | 4.35 |
| imported/sherlock/the-casei | 23961 | 2044.17 ± 4.3% | not timed | not timed | 1377.62 ± 0.4% | 48.15 ± 45.4% | not timed | not timed | 2058.89 ± 5.1% | | 0.99 | 1.48 | 42.46 |
| imported/sherlock/everything-greedy | 581881 | 312.54 ± 7.3% | not timed | not timed | 192.69 ± 0.1% | 35.45 ± 40.3% | not timed | not timed | 313.49 ± 0.7% | | 1.00 | 1.62 | 8.82 |
| imported/sherlock/everything-greedy-nl | 594933 | 508.88 ± 0.1% | not timed | not timed | 242.76 ± 0.4% | 45.19 ± 5.9% | not timed | not timed | 508.23 ± 0.1% | | 1.00 | 2.10 | 11.26 |
| imported/sherlock/letters | 447175 | 66.67 ± 0.8% | not timed | not timed | 37.38 ± 0.2% | 8.53 ± 2.9% | not timed | not timed | 66.71 ± 0.8% | | 1.00 | 1.78 | 7.81 |
| imported/sherlock/letters-upper | 14180 | 476.47 ± 1.6% | not timed | not timed | 370.14 ± 0.8% | 36.08 ± 24.5% | not timed | not timed | 479.17 ± 2.0% | | 0.99 | 1.29 | 13.21 |
| imported/sherlock/letters-lower | 432995 | 67.89 ± 0.3% | not timed | not timed | 38.14 ± 0.1% | 7.03 ± 3.0% | not timed | not timed | 67.80 ± 0.3% | | 1.00 | 1.78 | 9.66 |
| imported/sherlock/words | 447639 | 110.81 ± 0.7% | not timed | not timed | 88.19 ± 0.1% | 19.08 ± 17.4% | not timed | not timed | 110.50 ± 0.7% | | 1.00 | 1.26 | 5.81 |
| imported/sherlock/before-holmes | 4073 | 12034.33 ± 0.1% | not timed | not timed | 10845.03 ± 0.2% | 31.28 ± 0.2% | not timed | not timed | 12066.28 ± 0.1% | | 1.00 | 1.11 | 384.69 |
| imported/sherlock/before-after-holmes | 2593 | 12025.67 ± 0.1% | not timed | not timed | 11889.58 ± 0.4% | 31.21 ± 0.3% | not timed | not timed | 12014.11 ± 0.1% | | 1.00 | 1.01 | 385.37 |
| imported/sherlock/holmes-cochar-watson | 150 | 5927.65 ± 0.8% | not timed | not timed | 3485.60 ± 0.2% | 42.00 ± 2.4% | not timed | not timed | 5960.22 ± 0.2% | | 0.99 | 1.70 | 141.12 |
| imported/sherlock/holmes-coword-watson | 14309 | 1146.52 ± 0.1% | not timed | not timed | 1115.73 ± 0.4% | 9.07 ± 1.1% | not timed | not timed | 1150.54 ± 0.7% | | 1.00 | 1.03 | 126.44 |
| imported/sherlock/quotes | 14437 | 1746.04 ± 3.7% | not timed | not timed | 1891.70 ± 0.6% | 45.35 ± 0.2% | not timed | not timed | 1757.06 ± 2.3% | | 0.99 | 0.92 | 38.50 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20178.40 ± 0.1% | not timed | not timed | 17316.46 ± 0.0% | 49.94 ± 0.1% | not timed | not timed | 20218.67 ± 0.1% | | 1.00 | 1.17 | 404.08 |
| imported/sherlock/word-ending-n | 35297 | 509.10 ± 1.2% | not timed | not timed | 406.70 ± 1.9% | 31.92 ± 17.2% | not timed | not timed | 508.45 ± 2.5% | | 1.00 | 1.25 | 15.95 |
| imported/sherlock/repeated-class-negation | 2130 | 15552.93 ± 0.3% | not timed | not timed | 14161.54 ± 0.3% | 14.35 ± 0.1% | not timed | not timed | 15560.22 ± 0.1% | | 1.00 | 1.10 | 1084.17 |
| imported/sherlock/ing-suffix | 20547 | 584.44 ± 1.0% | not timed | not timed | 511.50 ± 1.1% | 36.64 ± 6.6% | not timed | not timed | 585.05 ± 3.1% | | 1.00 | 1.14 | 15.95 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1905.01 ± 3.5% | not timed | not timed | 3165.56 ± 0.7% | 27.07 ± 1.0% | not timed | not timed | 1930.87 ± 2.3% | | 0.99 | 0.60 | 70.38 |
| opt/accelerate/whole-line | 239963 | 533.21 ± 0.4% | not timed | not timed | 404.06 ± 0.3% | 103.91 ± 16.6% | not timed | not timed | 533.08 ± 0.4% | | 1.00 | 1.32 | 5.13 |
| opt/accelerate/non-dna | 16745 | 428.40 ± 4.5% | not timed | not timed | 410.49 ± 0.0% | 40.19 ± 17.0% | not timed | not timed | 432.22 ± 0.2% | | 0.99 | 1.04 | 10.66 |
| opt/backtrack/words-english | 40536 | 189.16 ± 1.5% | not timed | not timed | 117.02 ± 0.1% | 26.77 ± 8.1% | not timed | not timed | 189.65 ± 1.3% | | 1.00 | 1.62 | 7.07 |
| opt/fixed-length/too-small-ascii | 0 | 1502.38 ± 0.2% | not timed | not timed | 685.53 ± 1.1% | 100.05 ± 0.7% | not timed | not timed | 1549.57 ± 0.2% | | 0.97 | 2.19 | 15.02 |
| opt/fixed-length/too-big-ascii | 0 | 12996.94 ± 0.1% | not timed | not timed | 5799.92 ± 0.3% | 167.85 ± 0.3% | not timed | not timed | 13524.85 ± 0.4% | | 0.96 | 2.24 | 77.43 |
| opt/fixed-length/go33484-1 | 0 | 2534700.60 ± 0.1% | not timed | not timed | 1126275.11 ± 0.7% | 84045.41 ± 0.5% | not timed | not timed | 2605023.10 ± 0.2% | | 0.97 | 2.25 | 30.16 |
| opt/fixed-length/go33484-2 | 0 | 2535013.92 ± 0.1% | not timed | not timed | 1120474.90 ± 0.4% | 39510.07 ± 1.2% | not timed | not timed | 2604050.16 ± 0.2% | | 0.97 | 2.26 | 64.16 |
| opt/fixed-length/go33484-3 | 0 | 255824.21 ± 0.7% | not timed | not timed | 111092.22 ± 0.5% | 977.83 ± 0.2% | not timed | not timed | 258815.17 ± 0.5% | | 0.99 | 2.30 | 261.62 |
| opt/literal-alt/one-pattern | 1 | 637.79 ± 10.3% | not timed | not timed | 563.96 ± 0.1% | 0.57 ± 0.3% | not timed | not timed | 640.74 ± 1.7% | | 1.00 | 1.13 | 1112.66 |
| opt/onepass/fn-predicate | 916 | 480.53 ± 0.3% | not timed | not timed | 380.08 ± 0.0% | 250.55 ± 15.9% | not timed | not timed | 481.28 ± 0.4% | | 1.00 | 1.26 | 1.92 |
| opt/onepass/first-three-words-english | 35128 | 255.66 ± 2.0% | not timed | not timed | 213.37 ± 0.6% | 101.81 ± 9.8% | not timed | not timed | 259.26 ± 5.2% | | 0.99 | 1.20 | 2.51 |
| opt/prefilter/literal-english | 1 | 23811.16 ± 0.2% | not timed | not timed | 20396.81 ± 0.1% | 17549.30 ± 0.1% | not timed | not timed | 23821.09 ± 0.0% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 14001.86 ± 0.2% | not timed | not timed | 4082.66 ± 0.1% | 42.40 ± 0.1% | not timed | not timed | 13997.02 ± 0.1% | | 1.00 | 3.43 | 330.26 |
| opt/prefilter/literal-russian | 1 | 24703.90 ± 0.1% | not timed | not timed | 20389.48 ± 0.0% | 3112.97 ± 2.1% | not timed | not timed | 24702.65 ± 0.1% | | 1.00 | 1.21 | 7.94 |
| opt/prefilter/literal-casei-russian | 1 | 8138.09 ± 0.1% | not timed | not timed | 3804.80 ± 0.1% | 42.61 ± 0.1% | not timed | not timed | 8140.87 ± 0.0% | | 1.00 | 2.14 | 190.99 |
| opt/prefilter/rust-functions | 948 | 6919.33 ± 1.3% | not timed | not timed | 9978.85 ± 1.3% | 2134.80 ± 0.3% | not timed | not timed | 6943.18 ± 0.8% | | 1.00 | 0.69 | 3.24 |
| opt/reverse-anchored/word-end | 1 | 39828503.75 ± 0.4% | not timed | not timed | 24627521.80 ± 0.2% | 64.83 ± 0.2% | not timed | not timed | 40217720.91 ± 0.3% | | 0.99 | 1.62 | 614356.08 |
| opt/reverse-inner/holmes | 2593 | 12015.10 ± 0.6% | not timed | not timed | 11866.03 ± 0.2% | 31.19 ± 0.5% | not timed | not timed | 12020.30 ± 0.1% | | 1.00 | 1.01 | 385.23 |
| opt/reverse-inner/email | 47 | 44719.85 ± 1.6% | not timed | not timed | 43809.29 ± 0.9% | 41.25 ± 0.1% | not timed | not timed | 45069.86 ± 1.4% | | 0.99 | 1.02 | 1084.23 |
| opt/reverse-inner/factored-prefix | 3542 | 614.55 ± 0.2% | not timed | not timed | 578.41 ± 0.4% | 16.77 ± 0.5% | not timed | not timed | 616.05 ± 0.2% | | 1.00 | 1.06 | 36.64 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31330.21 ± 0.2% | not timed | not timed | 591.16 ± 1.0% | 97.37 ± 0.2% | not timed | not timed | 31315.39 ± 0.3% | | 1.00 | 53.00 | 321.77 |
| opt/reverse-inner/no-quadratic-forward | 0 | 705.29 ± 2.0% | not timed | not timed | 276.14 ± 0.4% | 31.19 ± 0.2% | not timed | not timed | 695.61 ± 1.8% | | 1.01 | 2.55 | 22.61 |
| opt/reverse-suffix/holmes | 4073 | 12036.40 ± 0.1% | not timed | not timed | 10863.93 ± 0.3% | 31.22 ± 0.1% | not timed | not timed | 12067.36 ± 0.1% | | 1.00 | 1.11 | 385.54 |
| opt/reverse-suffix/no-quadratic | 0 | 31311.25 ± 0.3% | not timed | not timed | 592.87 ± 0.5% | 97.79 ± 0.2% | not timed | not timed | 31326.21 ± 0.1% | | 1.00 | 52.81 | 320.18 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 211.92 ± 1.9% | not timed | not timed | 197.79 ± 0.1% | 17.88 ± 17.1% | not timed | not timed | 211.81 ± 2.8% | | 1.00 | 1.07 | 11.85 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 212.41 ± 1.5% | not timed | not timed | 196.84 ± 0.2% | 19.77 ± 19.0% | not timed | not timed | 206.69 ± 8.2% | | 1.03 | 1.08 | 10.74 |
| reported/i1095-word-repetition/unicode-search | 512 | 251.32 ± 24.2% | not timed | not timed | 0.75 ± 0.6% | 142.36 ± 7.8% | not timed | not timed | 257.34 ± 25.2% | | 0.98 | 333.67 | 1.77 |
| reported/i1095-word-repetition/ascii-search | 256 | 317.41 ± 0.2% | not timed | not timed | 291.82 ± 0.1% | 133.14 ± 0.1% | not timed | not timed | 316.61 ± 0.2% | | 1.00 | 1.09 | 2.38 |
| reported/i13-subset-regex/original-ascii | 4094 | 11522.48 ± 1.4% | not timed | not timed | 4684.28 ± 116.3% | 14.18 ± 0.2% | not timed | not timed | 11667.11 ± 209.2% | | 0.99 | 2.46 | 812.86 |
| reported/i13-subset-regex/original-unicode | 4094 | 11512.42 ± 1.1% | not timed | not timed | 324.71 ± 1.8% | 14.22 ± 0.2% | not timed | not timed | 11444.79 ± 2.4% | | 1.01 | 35.45 | 809.44 |
| reported/i13-subset-regex/big-ascii | 1955 | 10895.35 ± 2.1% | not timed | not timed | 88.20 ± 3.8% | 12.23 ± 1.6% | not timed | not timed | 10902.81 ± 2.0% | | 1.00 | 123.53 | 890.71 |
| reported/i13-subset-regex/big-unicode | 1955 | 10893.35 ± 0.9% | not timed | not timed | 16.05 ± 54.7% | 12.26 ± 0.2% | not timed | not timed | 10871.79 ± 1.7% | | 1.00 | 678.79 | 888.20 |
| reported/i13-subset-regex/huge-ascii | 55 | 10219.39 ± 0.8% | not timed | not timed | 14.88 ± 0.2% | 11.28 ± 0.1% | not timed | not timed | 10190.11 ± 1.3% | | 1.00 | 686.65 | 906.20 |
| reported/i13-subset-regex/huge-unicode | 55 | 10159.25 ± 1.0% | not timed | not timed | 14.92 ± 0.3% | 11.25 ± 0.1% | not timed | not timed | 10194.94 ± 1.4% | | 1.00 | 681.10 | 902.75 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.91 ± 0.1% | not timed | not timed | 15.03 ± 0.1% | 11.30 ± 0.1% | not timed | not timed | 7.93 ± 0.1% | | 1.00 | 0.53 | 0.70 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.89 ± 0.0% | not timed | not timed | 14.80 ± 0.4% | 11.30 ± 1.4% | not timed | not timed | 7.90 ± 0.1% | | 1.00 | 0.53 | 0.70 |
| reported/i787-keywords/ascii | 5674 | 589.50 ± 1.2% | not timed | not timed | 124.80 ± 0.2% | 8.98 ± 0.2% | not timed | not timed | 589.73 ± 0.5% | | 1.00 | 4.72 | 65.61 |
| reported/i787-keywords/opt-ascii | 5674 | 588.71 ± 2.3% | not timed | not timed | 303.68 ± 0.9% | 14.68 ± 34.3% | not timed | not timed | 581.00 ± 1.7% | | 1.01 | 1.94 | 40.09 |
| slow/quadratic-regex-1x | 100 | 8.38 ± 0.2% | not timed | not timed | 6.12 ± 0.2% | 0.06 ± 1.1% | not timed | not timed | 8.36 ± 0.1% | | 1.00 | 1.37 | 141.25 |
| slow/quadratic-regex-2x | 199 | 3.78 ± 0.1% | not timed | not timed | 3.06 ± 0.1% | 0.02 ± 0.6% | not timed | not timed | 3.78 ± 0.1% | | 1.00 | 1.24 | 247.29 |
| slow/quadratic-haystack-1x | 100 | 33.13 ± 1.6% | not timed | not timed | 12.39 ± 0.2% | 1.22 ± 7.1% | not timed | not timed | 33.02 ± 1.9% | | 1.00 | 2.67 | 27.13 |
| slow/quadratic-haystack-2x | 200 | 30.61 ± 0.4% | not timed | not timed | 6.16 ± 0.1% | 0.65 ± 1.0% | not timed | not timed | 30.41 ± 9.4% | | 1.01 | 4.97 | 47.19 |
| unicode/codepoints/any-one | 1112064 | 395.20 ± 1.3% | not timed | not timed | 254.78 ± 0.3% | 23.52 ± 3.7% | not timed | not timed | 392.83 ± 1.2% | | 1.01 | 1.55 | 16.80 |
| unicode/codepoints/any-all | 4382592 | 279.95 ± 0.4% | not timed | not timed | 259.72 ± 0.5% | 163.07 ± 0.3% | not timed | not timed | 280.22 ± 0.2% | | 1.00 | 1.08 | 1.72 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.45 ± 3.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 621.12 ± 0.8% | not timed | not timed | 590.52 ± 0.9% | 179.51 ± 0.3% | not timed | not timed | 620.69 ± 0.8% | | 1.00 | 1.05 | 3.46 |
| unicode/overlapping-words/ascii | 6156 | 63.62 ± 0.7% | not timed | not timed | 47.78 ± 0.3% | 5.23 ± 1.0% | not timed | not timed | 63.51 ± 0.4% | | 1.00 | 1.33 | 12.16 |
| unicode/overlapping-words/english | 6156 | 23.93 ± 2.7% | not timed | not timed | 3.54 ± 0.4% | 3.16 ± 1.3% | not timed | not timed | 20.80 ± 2.4% | | 1.15 | 6.77 | 7.57 |
| unicode/overlapping-words/russian | 5710 | 10.43 ± 5.1% | not timed | not timed | 3.81 ± 0.1% | 8.27 ± 10.9% | not timed | not timed | 9.31 ± 0.2% | | 1.12 | 2.74 | 1.26 |
| unicode/word/boundary-any-english | 450561 | 142.15 ± 0.9% | not timed | not timed | 87.51 ± 0.2% | 16.05 ± 16.8% | not timed | not timed | 141.82 ± 1.0% | | 1.00 | 1.62 | 8.86 |
| unicode/word/boundary-long-english | 3466 | 627.62 ± 0.2% | not timed | not timed | 587.72 ± 0.4% | 42.75 ± 0.0% | not timed | not timed | 628.78 ± 0.4% | | 1.00 | 1.07 | 14.68 |
| unicode/word/around-holmes-english | 27 | 22458.29 ± 0.1% | not timed | not timed | 20188.22 ± 0.0% | 29.23 ± 0.6% | not timed | not timed | 22447.41 ± 0.2% | | 1.00 | 1.11 | 768.43 |
| wild/bibleref/long | 874 | 593.15 ± 0.3% | not timed | not timed | 571.14 ± 0.3% | 8.81 ± 0.2% | not timed | not timed | 595.13 ± 0.1% | | 1.00 | 1.04 | 67.35 |
| wild/bibleref/short | 30 | 36.63 ± 7.0% | not timed | not timed | 35.69 ± 0.2% | 19.25 ± 6.9% | not timed | not timed | 36.97 ± 9.3% | | 0.99 | 1.03 | 1.90 |
| wild/bibleref/line | 874 | 560.74 ± 0.4% | not timed | not timed | 259.43 ± 0.0% | 11.07 ± 0.7% | not timed | not timed | 558.71 ± 0.4% | | 1.00 | 2.16 | 50.64 |
| wild/caddy/caddy | 6 | 558.58 ± 2.2% | not timed | not timed | 276.21 ± 0.2% | 83.63 ± 7.6% | not timed | not timed | 555.76 ± 3.2% | | 1.01 | 2.02 | 6.68 |
| wild/dot-star-capture/rust-src-tools | 6 | 1542.63 ± 1.1% | not timed | not timed | 385.61 ± 0.3% | 17.79 ± 0.2% | not timed | not timed | 1536.42 ± 2.0% | | 1.00 | 4.00 | 86.70 |
| wild/ruff/noqa | 84 | 545.70 ± 0.4% | not timed | not timed | 510.10 ± 0.2% | 22.71 ± 2.1% | not timed | not timed | 545.59 ± 0.2% | | 1.00 | 1.07 | 24.03 |
| wild/ruff/unnecessary-coding-comment | 16 | 1097.19 ± 0.8% | not timed | not timed | 741.55 ± 0.2% | 172.45 ± 12.2% | not timed | not timed | 1097.40 ± 0.8% | | 1.00 | 1.48 | 6.36 |
| wild/ruff/string-quote-prefix | 2972 | 1679.41 ± 1.4% | not timed | not timed | 485.17 ± 0.1% | 434.98 ± 29.7% | not timed | not timed | 1685.19 ± 1.4% | | 1.00 | 3.46 | 3.86 |
| wild/ruff/space-around-operator | 1224378 | 287.98 ± 2.0% | not timed | not timed | 228.05 ± 0.1% | 22.78 ± 1.6% | not timed | not timed | 287.84 ± 2.1% | | 1.00 | 1.26 | 12.64 |
| wild/ruff/shebang | 282 | 1168.07 ± 0.9% | not timed | not timed | 389.19 ± 0.3% | 135.48 ± 10.8% | not timed | not timed | 1168.54 ± 0.6% | | 1.00 | 3.00 | 8.62 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15873.26 ± 0.5% | not timed | not timed | 14409.27 ± 0.2% | 8491.13 ± 1.3% | not timed | not timed | 15890.94 ± 0.4% | | 1.00 | 1.10 | 1.87 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15322.09 ± 0.2% | not timed | not timed | 13917.20 ± 0.2% | 8126.30 ± 1.3% | not timed | not timed | 15323.96 ± 0.1% | | 1.00 | 1.10 | 1.89 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15516.37 ± 0.3% | not timed | not timed | 14328.18 ± 0.2% | 8247.01 ± 1.3% | not timed | not timed | 15519.34 ± 0.2% | | 1.00 | 1.08 | 1.88 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9772.79 ± 5.8% | not timed | not timed | 14331.96 ± 0.1% | 8282.35 ± 19.5% | not timed | not timed | 9782.68 ± 0.1% | | 1.00 | 0.68 | 1.18 |
| wild/url/search | 234965 | 486.95 ± 1.1% | not timed | not timed | 77.16 ± 0.2% | 3.02 ± 0.9% | not timed | not timed | 488.09 ± 1.1% | | 1.00 | 6.31 | 161.35 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 11.6% | not timed | not timed | 0.01 ± 1.4% | 0.01 ± 96.1% | not timed | not timed | 0.03 ± 2.7% | | 1.01 | 3.26 | 3.56 |
| dictionary/compile/english-15 | 1 | 0.40 ± 1.7% | not timed | not timed | 0.08 ± 0.6% | 0.13 ± 22.9% | not timed | not timed | 0.40 ± 37.8% | | 1.00 | 5.16 | 3.05 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.28 ± 15.6% | not timed | not timed | 0.02 ± 1.7% | 46.27 ± 14.3% | not timed | not timed | 0.28 ± 17.8% | | 1.00 | 12.83 | 0.0061 |
| reported/i1095-word-repetition/ascii-compile | 1 | 61.89 ± 8.2% | not timed | not timed | 12.57 ± 0.3% | 71.79 ± 13.8% | not timed | not timed | 62.10 ± 7.4% | | 1.00 | 4.92 | 0.86 |
| reported/i787-keywords/compile | 1 | 41.74 ± 10.1% | not timed | not timed | 2.61 ± 0.7% | 20.10 ± 24.3% | not timed | not timed | 41.90 ± 0.8% | | 1.00 | 16.02 | 2.08 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 419.44 ± 3.5% | not timed | not timed | 144.32 ± 0.4% | 704.28 ± 14.5% | not timed | not timed | 427.83 ± 3.3% | | 0.98 | 2.91 | 0.60 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 52.80 ± 6.6% | not timed | not timed | 4.90 ± 1.0% | 54.93 ± 8.7% | not timed | not timed | 52.66 ± 4.7% | | 1.00 | 10.78 | 0.96 |
| unicode/compile/one-letter | 53 | 7.94 ± 9.7% | not timed | not timed | 5.51 ± 0.1% | 83.95 ± 8.8% | not timed | not timed | 8.09 ± 4.2% | | 0.98 | 1.44 | 0.0946 |
| unicode/compile/fifty-letters | 1 | 1.29 ± 15.8% | not timed | not timed | 0.11 ± 37.5% | 80.48 ± 105.1% | not timed | not timed | 1.30 ± 22.0% | | 0.99 | 11.29 | 0.0160 |
| unicode/compile/fifty-letters-ascii | 1 | 269.44 ± 4.0% | not timed | not timed | 59.84 ± 0.2% | 243.80 ± 20.3% | not timed | not timed | 272.87 ± 10.0% | | 0.99 | 4.50 | 1.11 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 411.67 ± 3.5% | not timed | not timed | 44.79 ± 1.6% | 809.52 ± 10.3% | not timed | not timed | 421.15 ± 7.8% | | 0.98 | 9.19 | 0.51 |
| unicode/compile/match-every-line-ascii | 4 | 714.67 ± 2.1% | not timed | not timed | 182.72 ± 0.2% | 802.62 ± 8.0% | not timed | not timed | 732.42 ± 17.1% | | 0.98 | 3.91 | 0.89 |
| unicode/compile/negated-class-matches-codepoint | 1 | 359.70 ± 2.7% | not timed | not timed | 46.50 ± 0.3% | 1510.03 ± 3.0% | not timed | not timed | 367.00 ± 2.3% | | 0.98 | 7.74 | 0.24 |
| wild/bibleref/compile | 3 | 6.93 ± 9.9% | not timed | not timed | 2.40 ± 0.6% | 41.27 ± 9.0% | not timed | not timed | 7.16 ± 3.6% | | 0.97 | 2.89 | 0.17 |
| wild/url/compile | 1 | 0.71 ± 4.9% | not timed | not timed | 0.16 ± 0.4% | 0.57 ± 27.2% | not timed | not timed | 0.71 ± 6.4% | | 1.00 | 4.49 | 1.25 |

