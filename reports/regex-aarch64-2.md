# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261207.209.1 |
| CPU model | Neoverse-N2 |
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
| literal: a word | 217 | 18998.65 ± 0.9% | 10576.70 ± 0.5% | 28.41 ± 1.6% | 18076.61 ± 3.6% | 9046.27 ± 8.5% | 17.32 ± 0.3% | 85.82 ± 0.3% | 19218.95 ± 2.1% | 1.80 | 0.99 | 1.05 | 2.10 |
| literal: a word that is not there | 0 | 21419.18 ± 1.4% | 9748.37 ± 0.3% | 28.39 ± 0.3% | 19452.12 ± 1.6% | 28457.97 ± 2.4% | 17.13 ± 0.1% | 81.60 ± 0.3% | 21375.29 ± 2.1% | 2.20 | 1.00 | 1.10 | 0.75 |
| literal: one of four words | 661 | 6440.94 ± 0.5% | 1775.82 ± 0.3% | 15.46 ± 0.2% | 3940.24 ± 0.7% | 21.88 ± 0.1% | 5.37 ± 0.2% | 6.72 ± 0.3% | 6445.93 ± 0.2% | 3.63 | 1.00 | 1.63 | 294.32 |
| literal: a word in any case | 217 | 14191.54 ± 1.7% | 1906.42 ± 0.1% | 21.59 ± 0.3% | 3969.89 ± 0.3% | 38.04 ± 0.5% | refused | differs | 14225.46 ± 0.6% | 7.44 | 1.00 | 3.57 | 373.10 |
| literal: an href attribute | 33 | 15708.83 ± 1.1% | 611.27 ± 0.3% | 26.39 ± 0.4% | 16900.08 ± 1.9% | 2252.60 ± 0.6% | 13.19 ± 0.2% | 74.87 ± 0.4% | 15661.76 ± 1.5% | 25.70 | 1.00 | 0.93 | 6.97 |
| literal: a word, second text | 123 | 19595.06 ± 0.9% | 4515.13 ± 0.1% | 28.13 ± 0.5% | 18171.67 ± 1.6% | 7563.87 ± 6.8% | 20.13 ± 0.4% | 68.49 ± 0.3% | 19532.75 ± 1.6% | 4.34 | 1.00 | 1.08 | 2.59 |
| class: two capitalized words | 1331 | 1150.84 ± 0.2% | 602.97 ± 0.4% | 26.61 ± 0.4% | 585.07 ± 0.1% | 40.66 ± 8.6% | 14.76 ± 0.4% | 68.18 ± 0.4% | 1152.39 ± 0.5% | 1.91 | 1.00 | 1.97 | 28.30 |
| class: a word that ends in ing | 3399 | 575.44 ± 0.3% | 574.33 ± 0.5% | 18.45 ± 0.1% | 547.79 ± 0.2% | 29.64 ± 9.5% | 8.17 ± 0.3% | 18.22 ± 0.6% | 576.67 ± 0.4% | 1.00 | 1.00 | 1.05 | 19.42 |
| class: a word in capitals | 2332 | 1531.98 ± 0.2% | 606.74 ± 0.3% | 27.95 ± 0.5% | 571.81 ± 0.2% | 43.50 ± 2.8% | 17.14 ± 0.2% | 82.78 ± 0.6% | 1529.75 ± 0.4% | 2.52 | 1.00 | 2.68 | 35.22 |
| class: a number | 8288 | 2589.16 ± 1.3% | 846.81 ± 0.1% | 27.63 ± 0.4% | 1728.28 ± 0.3% | 42.23 ± 7.0% | 0.55 ± 0.1% | 56.77 ± 0.2% | 2598.10 ± 0.8% | 3.06 | 1.00 | 1.50 | 61.31 |
| class: two capitalized words, second text | 5359 | 521.75 ± 0.5% | 528.00 ± 0.2% | 24.23 ± 0.2% | 485.73 ± 0.1% | 34.13 ± 11.0% | 17.10 ± 0.1% | 62.97 ± 0.4% | 521.21 ± 0.4% | 0.99 | 1.00 | 1.07 | 15.29 |
| other: a word between two words | 6104 | 783.63 ± 0.2% | 600.18 ± 0.2% | 24.21 ± 0.5% | 731.82 ± 0.2% | 108.56 ± 15.7% | 11.20 ± 0.2% | 69.10 ± 0.3% | 784.84 ± 0.2% | 1.31 | 1.00 | 1.07 | 7.22 |
| other: a number before a unit, second text | 1481 | 6088.90 ± 1.0% | 1133.50 ± 0.2% | 26.94 ± 0.4% | 5678.12 ± 0.7% | 40.80 ± 7.3% | 18.19 ± 0.4% | 66.74 ± 0.3% | 6087.45 ± 0.5% | 5.37 | 1.00 | 1.07 | 149.24 |
| other: a heading's start tag | 110 | 14103.08 ± 1.8% | 743.37 ± 0.2% | 27.67 ± 0.2% | 1711.88 ± 0.3% | 1572.71 ± 3.7% | 16.01 ± 0.8% | 88.14 ± 0.5% | 14126.37 ± 1.6% | 18.97 | 1.00 | 8.24 | 8.97 |
| other: a whole word | 217 | 15778.53 ± 0.4% | 599.82 ± 0.3% | 28.83 ± 0.0% | 14455.39 ± 0.8% | 49.33 ± 0.5% | 13.15 ± 0.1% | 55.78 ± 0.2% | 16069.36 ± 1.3% | 26.31 | 0.98 | 1.09 | 319.83 |
| other: a line's first word, second text | 3716 | 2581.23 ± 0.5% | 592.37 ± 0.3% | 30.58 ± 0.3% | 1713.73 ± 0.5% | 63.35 ± 6.9% | refused | refused | 2602.12 ± 0.6% | 4.36 | 0.99 | 1.51 | 40.75 |
| other: fourteen octets before an x | 87 | 21842.30 ± 1.5% | 252.32 ± 0.5% | 7.52 ± 0.1% | 4080.23 ± 1.5% | 10.64 ± 0.1% | differs | 17.66 ± 0.1% | 21663.16 ± 6.3% | 86.57 | 1.01 | 5.35 | 2052.83 |
| other: a Greek word | 21815 | 529.50 ± 0.3% | 424.08 ± 0.1% | 38.34 ± 0.1% | 289.88 ± 0.3% | 49.31 ± 10.5% | differs | refused | 528.98 ± 0.3% | 1.25 | 1.00 | 1.83 | 10.74 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.62 ± 0.1% | 29.63 ± 0.2% | 1.00 ± 0.2% | 19.78 ± 0.3% | 2.77 ± 8.8% | differs | 4.00 ± 0.4% | 29.64 ± 0.1% | 1.00 | 1.00 | 1.50 | 10.71 |
| a UUID | 32895 | 24.84 ± 0.2% | 24.63 ± 0.1% | 0.84 ± 0.3% | 15.07 ± 0.6% | 3.09 ± 0.3% | 0.73 ± 0.1% | 3.61 ± 0.7% | 24.70 ± 0.3% | 1.01 | 1.01 | 1.65 | 8.04 |
| an IPv4 address | 33176 | 39.07 ± 0.5% | 39.07 ± 0.4% | 2.30 ± 0.3% | 29.41 ± 1.0% | 6.66 ± 0.3% | differs | 4.14 ± 0.1% | 39.09 ± 0.2% | 1.00 | 1.00 | 1.33 | 5.86 |
| a date and time | 32954 | 34.10 ± 0.3% | 34.30 ± 0.3% | 1.61 ± 0.3% | 21.51 ± 0.4% | 7.04 ± 0.1% | 1.25 ± 0.3% | 7.14 ± 0.2% | 34.14 ± 0.2% | 0.99 | 1.00 | 1.59 | 4.84 |
| a field path | 32606 | 33.02 ± 0.2% | 33.05 ± 0.2% | 1.14 ± 0.1% | 23.19 ± 0.4% | 3.51 ± 0.8% | differs | 2.90 ± 0.3% | 33.03 ± 0.1% | 1.00 | 1.00 | 1.42 | 9.40 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.08 ± 0.2% | 11.10 ± 0.3% | 11.11 ± 0.3% | 11.46 ± 0.2% | 4.92 ± 2.2% | 0.94 ± 0.4% | none | 11.11 ± 0.3% | 1.00 | 1.00 | 0.97 | 2.25 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 224.32 ± 0.1% | 224.18 ± 0.1% | 265.49 ± 0.2% | 87.41 ± 1.0% | 222.02 ± 0.9% | 488.75 ± 3.2% | 3767.23 ± 0.4% | 224.38 ± 0.1% | 1.00 | 1.00 | 2.57 | 1.01 |
| a UUID | 62 | 153.52 ± 0.4% | 153.76 ± 0.2% | 171.83 ± 0.3% | 46.24 ± 0.9% | 98.52 ± 1.6% | 190.58 ± 2.0% | 4506.32 ± 0.4% | 153.70 ± 0.2% | 1.00 | 1.00 | 3.32 | 1.56 |
| an IPv4 address | 29 | 416.53 ± 0.5% | 416.07 ± 0.4% | 580.43 ± 0.4% | 77.76 ± 0.1% | 132.26 ± 1.1% | 304.62 ± 0.9% | 7665.40 ± 0.4% | 416.72 ± 0.3% | 1.00 | 1.00 | 5.36 | 3.15 |
| a date and time | 56 | 283.10 ± 0.1% | 283.04 ± 0.1% | 349.57 ± 0.1% | 74.03 ± 0.1% | 138.47 ± 3.3% | 330.31 ± 0.4% | 4986.02 ± 0.6% | 283.13 ± 0.2% | 1.00 | 1.00 | 3.82 | 2.04 |
| a field path | 39 | 227.28 ± 0.4% | 227.29 ± 0.6% | 269.02 ± 0.3% | 79.65 ± 1.2% | 207.36 ± 1.5% | 491.78 ± 2.7% | 4862.49 ± 0.3% | 227.53 ± 0.2% | 1.00 | 1.00 | 2.85 | 1.10 |
| literal: a word | 7 | 572.97 ± 0.7% | 615.71 ± 0.5% | 1052.68 ± 0.4% | 517.71 ± 0.1% | 624.17 ± 2.5% | 945.59 ± 0.4% | 30651.52 ± 0.3% | 574.08 ± 0.3% | 0.93 | 1.00 | 1.11 | 0.92 |
| literal: a word that is not there | 8 | 544.24 ± 0.3% | 584.13 ± 0.4% | 981.66 ± 0.5% | 467.18 ± 0.4% | 601.66 ± 10.6% | 892.34 ± 0.3% | 29436.22 ± 0.3% | 543.58 ± 0.3% | 0.93 | 1.00 | 1.16 | 0.90 |
| literal: one of four words | 26 | 232.93 ± 0.6% | 355.02 ± 0.6% | 469.46 ± 0.5% | 50.35 ± 0.2% | 241.40 ± 1.6% | 378.50 ± 1.8% | 15660.99 ± 0.4% | 233.30 ± 0.3% | 0.66 | 1.00 | 4.63 | 0.96 |
| literal: a word in any case | 11 | 432.30 ± 0.4% | 458.84 ± 0.3% | 668.44 ± 0.4% | 15.32 ± 1.9% | 651.82 ± 3.4% | refused | 23800.84 ± 0.3% | 432.05 ± 0.2% | 0.94 | 1.00 | 28.22 | 0.66 |
| literal: an href attribute | 12 | 303.12 ± 0.4% | 311.91 ± 0.1% | 398.65 ± 0.4% | 45.46 ± 0.3% | 501.32 ± 1.5% | 779.62 ± 0.6% | 22438.78 ± 0.2% | 303.19 ± 0.2% | 0.97 | 1.00 | 6.67 | 0.60 |
| literal: a word, second text | 10 | 498.42 ± 0.5% | 541.89 ± 0.8% | 866.00 ± 0.6% | 421.84 ± 0.6% | 540.79 ± 1.8% | 814.71 ± 0.8% | 27564.72 ± 0.2% | 499.37 ± 0.2% | 0.92 | 1.00 | 1.18 | 0.92 |
| class: two capitalized words | 23 | 432.28 ± 0.7% | 457.98 ± 0.8% | 667.71 ± 0.7% | 102.80 ± 0.3% | 506.85 ± 1.0% | 763.26 ± 0.3% | 6382.63 ± 0.1% | 432.74 ± 0.1% | 0.94 | 1.00 | 4.20 | 0.85 |
| class: a word that ends in ing | 9 | 534.31 ± 0.2% | 593.71 ± 0.3% | 1020.18 ± 0.3% | 133.26 ± 0.5% | 759.78 ± 2.0% | 1117.35 ± 0.6% | 15962.86 ± 0.3% | 534.36 ± 0.2% | 0.90 | 1.00 | 4.01 | 0.70 |
| class: a word in capitals | 16 | 504.20 ± 0.4% | 537.59 ± 0.3% | 869.90 ± 0.1% | 138.49 ± 0.5% | 751.79 ± 1.0% | 1017.70 ± 0.6% | 8403.66 ± 0.1% | 504.06 ± 0.1% | 0.94 | 1.00 | 3.64 | 0.67 |
| class: a number | 6 | 636.82 ± 0.4% | 692.85 ± 0.4% | 1324.61 ± 0.1% | 42.32 ± 0.6% | 1391.45 ± 1.0% | 1905.84 ± 1.2% | 23186.57 ± 0.0% | 636.44 ± 0.2% | 0.92 | 1.00 | 15.05 | 0.46 |
| class: two capitalized words, second text | 23 | 433.08 ± 0.2% | 458.29 ± 0.4% | 668.44 ± 0.7% | 101.78 ± 0.1% | 501.39 ± 1.3% | 760.70 ± 0.4% | 6383.54 ± 0.1% | 432.86 ± 0.2% | 0.94 | 1.00 | 4.25 | 0.86 |
| other: a word between two words | 13 | 490.14 ± 0.3% | 508.69 ± 1.3% | 777.78 ± 0.3% | 135.31 ± 1.3% | 504.28 ± 2.2% | 807.06 ± 2.8% | 14781.19 ± 0.1% | 490.84 ± 0.3% | 0.96 | 1.00 | 3.62 | 0.97 |
| other: a number before a unit, second text | 15 | 394.67 ± 0.2% | 430.99 ± 0.3% | 619.21 ± 0.2% | 39.91 ± 0.3% | 637.56 ± 1.5% | 881.14 ± 0.6% | 15430.63 ± 0.2% | 394.56 ± 0.3% | 0.92 | 1.00 | 9.89 | 0.62 |
| other: a heading's start tag | 13 | 320.75 ± 0.3% | 326.47 ± 0.5% | 420.40 ± 0.6% | 43.17 ± 0.6% | 635.88 ± 0.8% | 871.44 ± 0.3% | 18611.47 ± 0.2% | 320.55 ± 0.3% | 0.98 | 1.00 | 7.43 | 0.50 |
| other: a whole word | 11 | 514.92 ± 0.2% | 548.09 ± 0.2% | 871.12 ± 0.5% | 121.16 ± 0.6% | 563.32 ± 2.1% | 843.50 ± 0.5% | 26894.16 ± 0.1% | 515.67 ± 0.8% | 0.94 | 1.00 | 4.25 | 0.91 |
| other: a line's first word, second text | 17 | 501.65 ± 0.5% | 532.86 ± 0.4% | 845.86 ± 0.3% | 128.57 ± 0.3% | 710.47 ± 1.5% | refused | refused | 502.47 ± 0.2% | 0.94 | 1.00 | 3.90 | 0.71 |
| other: fourteen octets before an x | 16 | 102.14 ± 0.7% | 145.44 ± 0.8% | 164.35 ± 1.0% | 15.00 ± 0.2% | 452.20 ± 2.1% | 418.74 ± 1.5% | 13012.23 ± 0.2% | 102.20 ± 0.5% | 0.70 | 1.00 | 6.81 | 0.23 |
| other: a Greek word | 8 | 457.11 ± 0.5% | 598.21 ± 0.3% | 1060.69 ± 0.1% | 58.22 ± 0.2% | 1377.13 ± 1.4% | 1782.19 ± 0.7% | refused | 457.21 ± 0.3% | 0.76 | 1.00 | 7.85 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17386.75 ± 0.7% | not timed | not timed | 16394.04 ± 1.0% | 2097.62 ± 14.7% | not timed | not timed | 17411.68 ± 1.0% | | 1.00 | 1.06 | 8.29 |
| 01-literal/sherlock-casei-en | 522 | 11794.77 ± 3.1% | not timed | not timed | 3587.79 ± 0.4% | 32.48 ± 0.2% | not timed | not timed | 11855.23 ± 1.9% | | 0.99 | 3.29 | 363.12 |
| 01-literal/sherlock-ru | 724 | 17989.83 ± 1.1% | not timed | not timed | 17309.25 ± 0.6% | 1507.25 ± 7.2% | not timed | not timed | 17983.98 ± 0.8% | | 1.00 | 1.04 | 11.94 |
| 01-literal/sherlock-casei-ru | 746 | 6176.59 ± 0.2% | not timed | not timed | 3330.42 ± 0.3% | 31.79 ± 0.2% | not timed | not timed | 6168.04 ± 0.2% | | 1.00 | 1.85 | 194.27 |
| 01-literal/sherlock-zh | 30 | 18376.83 ± 0.6% | not timed | not timed | 18669.92 ± 0.9% | 2485.27 ± 17.1% | not timed | not timed | 18432.20 ± 0.2% | | 1.00 | 0.98 | 7.39 |
| 02-literal-alternate/sherlock-en | 714 | 6144.38 ± 0.2% | not timed | not timed | 3920.61 ± 0.2% | 16.64 ± 0.1% | not timed | not timed | 6146.58 ± 0.8% | | 1.00 | 1.57 | 369.33 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1975.20 ± 1.3% | not timed | not timed | 698.08 ± 0.4% | 11.02 ± 0.3% | not timed | not timed | 1983.10 ± 1.0% | | 1.00 | 2.83 | 179.19 |
| 02-literal-alternate/sherlock-ru | 899 | 5568.15 ± 0.3% | not timed | not timed | 3249.14 ± 0.1% | 22.66 ± 21.3% | not timed | not timed | 5565.54 ± 0.1% | | 1.00 | 1.71 | 245.69 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2056.20 ± 0.4% | not timed | not timed | 1232.75 ± 0.3% | 9.08 ± 0.1% | not timed | not timed | 2056.14 ± 0.6% | | 1.00 | 1.67 | 226.48 |
| 02-literal-alternate/sherlock-zh | 207 | 7338.90 ± 0.4% | not timed | not timed | 4166.23 ± 0.4% | 31.49 ± 0.1% | not timed | not timed | 7343.67 ± 0.2% | | 1.00 | 1.76 | 233.03 |
| 03-date/ascii | 111817 | 132.39 ± 1.5% | not timed | not timed | 96.36 ± 0.1% | 0.20 ± 2.6% | not timed | not timed | 133.29 ± 1.6% | | 0.99 | 1.37 | 649.57 |
| 04-ruff-noqa/real | 84 | 444.84 ± 0.2% | not timed | not timed | 478.78 ± 0.1% | 19.42 ± 1.8% | not timed | not timed | 445.84 ± 0.1% | | 1.00 | 0.93 | 22.90 |
| 04-ruff-noqa/tweaked | 44 | 842.50 ± 0.2% | not timed | not timed | 461.92 ± 0.0% | 337.73 ± 0.2% | not timed | not timed | 841.49 ± 0.1% | | 1.00 | 1.82 | 2.49 |
| 05-lexer-veryl/single | 124800 | 5.44 ± 3.8% | not timed | not timed | 5.23 ± 0.2% | 0.20 ± 5.1% | not timed | not timed | 5.26 ± 0.3% | | 1.04 | 1.04 | 26.81 |
| 06-cloud-flare-redos/original | 107 | 445.34 ± 0.2% | not timed | not timed | 213.90 ± 0.5% | 25.00 ± 0.1% | not timed | not timed | 445.29 ± 0.1% | | 1.00 | 2.08 | 17.81 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.53 ± 0.2% | not timed | not timed | 229.01 ± 0.0% | 26.78 ± 0.6% | not timed | not timed | 445.35 ± 0.1% | | 1.00 | 1.95 | 16.64 |
| 06-cloud-flare-redos/simplified-long | 10000 | 626.74 ± 0.2% | not timed | not timed | 256.99 ± 0.2% | 28.88 ± 0.1% | not timed | not timed | 626.85 ± 0.2% | | 1.00 | 2.44 | 21.70 |
| 07-unicode-character-data/parse-line | 558784 | 228.49 ± 3.4% | not timed | not timed | 180.91 ± 0.1% | 43.06 ± 6.0% | not timed | not timed | 236.31 ± 2.2% | | 0.97 | 1.26 | 5.31 |
| 08-words/all-english | 56691 | 124.70 ± 0.8% | not timed | not timed | 83.06 ± 0.1% | 11.75 ± 10.3% | not timed | not timed | 125.15 ± 0.6% | | 1.00 | 1.50 | 10.61 |
| 08-words/long-english | 839 | 617.28 ± 0.5% | not timed | not timed | 597.50 ± 0.0% | 32.56 ± 0.4% | not timed | not timed | 617.56 ± 0.3% | | 1.00 | 1.03 | 18.96 |
| 09-aws-keys/full | 0 | 1001.03 ± 0.1% | not timed | not timed | 490.17 ± 0.1% | 64.26 ± 0.1% | not timed | not timed | 1002.56 ± 0.2% | | 1.00 | 2.04 | 15.58 |
| 09-aws-keys/quick | 0 | 954.00 ± 0.2% | not timed | not timed | 996.69 ± 0.3% | 418.43 ± 0.7% | not timed | not timed | 955.26 ± 0.2% | | 1.00 | 0.96 | 2.28 |
| 10-bounded-repeat/letters-en | 1833 | 584.36 ± 1.1% | not timed | not timed | 518.04 ± 0.3% | 19.51 ± 0.6% | not timed | not timed | 585.58 ± 2.3% | | 1.00 | 1.13 | 29.96 |
| 10-bounded-repeat/letters-ru | 3475 | 506.07 ± 1.6% | not timed | not timed | 480.86 ± 0.1% | 22.14 ± 9.4% | not timed | not timed | 506.91 ± 1.4% | | 1.00 | 1.05 | 22.86 |
| 10-bounded-repeat/context | 53 | 107.17 ± 2.5% | not timed | not timed | 66.18 ± 0.3% | 19.82 ± 0.3% | not timed | not timed | 108.04 ± 1.6% | | 0.99 | 1.62 | 5.41 |
| 10-bounded-repeat/capitals | 11 | 634.29 ± 8.1% | not timed | not timed | 618.47 ± 0.0% | 36.70 ± 0.2% | not timed | not timed | 636.03 ± 8.6% | | 1.00 | 1.03 | 17.28 |
| 11-unstructured-to-json/extract | 600 | 90.11 ± 0.7% | not timed | not timed | 76.84 ± 0.3% | 49.01 ± 0.5% | not timed | not timed | 90.11 ± 0.1% | | 1.00 | 1.17 | 1.84 |
| 12-dictionary/single | 1 | 559.70 ± 1.4% | not timed | not timed | 560.81 ± 0.1% | 0.41 ± 0.1% | not timed | not timed | 560.55 ± 1.4% | | 1.00 | 1.00 | 1379.94 |
| 14-quadratic/1x | 100 | 22.60 ± 1.4% | not timed | not timed | 9.98 ± 0.1% | 0.97 ± 3.3% | not timed | not timed | 22.74 ± 2.0% | | 0.99 | 2.27 | 23.22 |
| 14-quadratic/2x | 200 | 20.18 ± 1.4% | not timed | not timed | 5.55 ± 0.1% | 0.53 ± 2.1% | not timed | not timed | 20.09 ± 0.6% | | 1.00 | 3.64 | 37.91 |
| 14-quadratic/10x | 1000 | 12.47 ± 0.5% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.6% | not timed | not timed | 12.43 ± 0.3% | | 1.00 | 10.27 | 107.83 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.10 ± 0.4% | not timed | not timed | 0.35 ± 0.2% | 0.55 ± 2.6% | not timed | not timed | 1.09 ± 1.7% | | 1.01 | 3.17 | 1.98 |
| 04-ruff-noqa/compile-real | 1 | 108.29 ± 1.6% | not timed | not timed | 13.66 ± 0.3% | 141.27 ± 2.3% | not timed | not timed | 108.22 ± 0.5% | | 1.00 | 7.93 | 0.77 |
| 05-lexer-veryl/compile-single | 1 | 14.71 ± 1.5% | not timed | not timed | 2.54 ± 1.5% | 6.50 ± 2.6% | not timed | not timed | 14.55 ± 1.2% | | 1.01 | 5.79 | 2.26 |
| 07-unicode-character-data/compile | 1 | 119.19 ± 1.2% | not timed | not timed | 25.80 ± 0.3% | 36.19 ± 4.5% | not timed | not timed | 119.02 ± 1.2% | | 1.00 | 4.62 | 3.29 |
| 09-aws-keys/compile-full | 1 | 54.24 ± 1.2% | not timed | not timed | 8.30 ± 0.4% | 23.44 ± 1.7% | not timed | not timed | 54.18 ± 0.2% | | 1.00 | 6.54 | 2.31 |
| 09-aws-keys/compile-quick | 1 | 188.27 ± 1.5% | not timed | not timed | 47.16 ± 0.2% | 132.37 ± 3.2% | not timed | not timed | 188.42 ± 0.5% | | 1.00 | 3.99 | 1.42 |
| 10-bounded-repeat/compile-context | 1 | 63.67 ± 0.8% | not timed | not timed | 11.11 ± 0.3% | 16.14 ± 3.2% | not timed | not timed | 64.14 ± 1.3% | | 0.99 | 5.73 | 3.94 |
| 10-bounded-repeat/compile-capitals | 1 | 78.90 ± 1.2% | not timed | not timed | 8.00 ± 0.3% | 23.94 ± 2.7% | not timed | not timed | 78.11 ± 2.3% | | 1.01 | 9.86 | 3.30 |
| 11-unstructured-to-json/compile | 1 | 184.67 ± 0.7% | not timed | not timed | 41.18 ± 0.4% | 67.90 ± 4.3% | not timed | not timed | 184.42 ± 0.3% | | 1.00 | 4.48 | 2.72 |
| 12-dictionary/compile-single | 1 | 0.35 ± 0.5% | not timed | not timed | 0.07 ± 38.8% | 0.10 ± 7.7% | not timed | not timed | 0.35 ± 1.4% | | 1.00 | 5.04 | 3.55 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.56 ± 1.8% | not timed | not timed | 6.54 ± 0.4% | 0.59 ± 29.0% | not timed | not timed | 7.46 ± 0.3% | | 1.01 | 1.15 | 12.70 |
| dictionary/search/english-10 | 690 | 426.03 ± 6.8% | not timed | not timed | 164.97 ± 0.4% | 0.00 ± 0.7% | not timed | not timed | 427.71 ± 6.5% | | 1.00 | 2.58 | 150457.77 |
| dictionary/search/english-15 | 15 | 559.95 ± 1.5% | not timed | not timed | 560.45 ± 0.1% | 0.37 ± 0.3% | not timed | not timed | 560.98 ± 1.4% | | 1.00 | 1.00 | 1533.53 |
| folly/awyer-inn-busted | 1 | 21097.39 ± 0.1% | not timed | not timed | 142.57 ± 0.1% | 43.84 ± 0.3% | not timed | not timed | 21169.71 ± 0.1% | | 1.00 | 147.98 | 481.22 |
| folly/literal-never-match-rare | 0 | 21097.82 ± 0.6% | not timed | not timed | 19915.31 ± 0.3% | 40926.09 ± 0.6% | not timed | not timed | 21132.13 ± 0.1% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12836.86 ± 0.9% | not timed | not timed | 19834.81 ± 0.4% | 2182.97 ± 0.5% | not timed | not timed | 12808.61 ± 0.7% | | 1.00 | 0.65 | 5.88 |
| folly/literal-never-match-tricksy | 1 | 8955.17 ± 0.1% | not timed | not timed | 4417.21 ± 0.4% | 3052.74 ± 0.3% | not timed | not timed | 8974.20 ± 0.1% | | 1.00 | 2.03 | 2.93 |
| grep/every-line | 239963 | 1307.13 ± 0.6% | not timed | not timed | 962.27 ± 0.3% | 381.51 ± 19.1% | not timed | not timed | 1309.83 ± 0.5% | | 1.00 | 1.36 | 3.43 |
| grep/long-words-ascii | 5073 | 527.08 ± 0.1% | not timed | not timed | 470.01 ± 0.1% | 46.29 ± 8.6% | not timed | not timed | 524.83 ± 0.2% | | 1.00 | 1.12 | 11.39 |
| imported/leipzig/twain | 811 | 18969.86 ± 2.3% | not timed | not timed | 19582.06 ± 0.3% | 11844.86 ± 10.2% | not timed | not timed | 18976.55 ± 1.1% | | 1.00 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9640.87 ± 1.4% | not timed | not timed | 4247.83 ± 0.4% | 37.65 ± 0.2% | not timed | not timed | 9738.44 ± 1.7% | | 0.99 | 2.27 | 256.07 |
| imported/leipzig/shing | 1540 | 14318.43 ± 3.2% | not timed | not timed | 13502.81 ± 0.4% | 34.03 ± 0.2% | not timed | not timed | 14707.01 ± 4.1% | | 0.97 | 1.06 | 420.81 |
| imported/leipzig/huck-saw | 262 | 8238.45 ± 3.5% | not timed | not timed | 5606.99 ± 0.1% | 31.69 ± 0.1% | not timed | not timed | 8461.32 ± 3.4% | | 0.97 | 1.47 | 259.99 |
| imported/leipzig/word-ending-nn | 262 | 602.53 ± 0.2% | not timed | not timed | 615.90 ± 0.2% | 24.73 ± 0.2% | not timed | not timed | 603.46 ± 0.2% | | 1.00 | 0.98 | 24.36 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10217.08 ± 0.7% | not timed | not timed | 4521.12 ± 0.5% | 11.52 ± 0.2% | not timed | not timed | 10258.78 ± 1.0% | | 1.00 | 2.26 | 886.60 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7683.02 ± 10.7% | not timed | not timed | 5489.88 ± 8.5% | 16.87 ± 0.2% | not timed | not timed | 7832.01 ± 12.9% | | 0.98 | 1.40 | 455.30 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4182.67 ± 1.1% | not timed | not timed | 416.02 ± 0.9% | 11.07 ± 0.1% | not timed | not timed | 4185.33 ± 1.6% | | 1.00 | 10.05 | 377.96 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7370.70 ± 2.0% | not timed | not timed | 615.32 ± 0.1% | 11.13 ± 0.2% | not timed | not timed | 7425.55 ± 2.1% | | 0.99 | 11.98 | 662.09 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7221.00 ± 2.3% | not timed | not timed | 615.32 ± 0.1% | 9.72 ± 0.1% | not timed | not timed | 7271.97 ± 2.3% | | 0.99 | 11.74 | 742.66 |
| imported/leipzig/tom-river | 2 | 6525.33 ± 1.6% | not timed | not timed | 5145.88 ± 0.2% | 31.00 ± 0.0% | not timed | not timed | 6601.19 ± 2.0% | | 0.99 | 1.27 | 210.50 |
| imported/leipzig/ing | 78424 | 602.93 ± 0.3% | not timed | not timed | 570.89 ± 0.1% | 28.07 ± 3.4% | not timed | not timed | 601.02 ± 0.7% | | 1.00 | 1.06 | 21.48 |
| imported/leipzig/ing-whitespace | 55248 | 1893.10 ± 1.5% | not timed | not timed | 2071.08 ± 0.4% | 20.53 ± 2.8% | not timed | not timed | 1944.99 ± 0.5% | | 0.97 | 0.91 | 92.23 |
| imported/leipzig/awyer-inn | 209 | 6345.61 ± 1.3% | not timed | not timed | 4285.06 ± 0.1% | 22.59 ± 0.1% | not timed | not timed | 6414.58 ± 1.6% | | 0.99 | 1.48 | 280.86 |
| imported/leipzig/quotes-bounded | 8886 | 2396.99 ± 1.6% | not timed | not timed | 3007.53 ± 0.6% | 38.27 ± 0.1% | not timed | not timed | 2393.50 ± 5.4% | | 1.00 | 0.80 | 62.63 |
| imported/leipzig/non-ascii-alternate | 2 | 12867.52 ± 2.1% | not timed | not timed | 5671.32 ± 0.5% | 50.79 ± 0.1% | not timed | not timed | 13080.80 ± 1.7% | | 0.98 | 2.27 | 253.33 |
| imported/leipzig/math-symbols | 69 | 1981.50 ± 0.3% | not timed | not timed | 619.22 ± 0.1% | 36.52 ± 0.2% | not timed | not timed | 1979.59 ± 0.9% | | 1.00 | 3.20 | 54.26 |
| imported/leipzig/bounded-strings-ending-z | 0 | 567.63 ± 0.2% | not timed | not timed | 618.16 ± 0.0% | 22.44 ± 0.1% | not timed | not timed | 573.72 ± 0.1% | | 0.99 | 0.92 | 25.30 |
| imported/lh3lh3-reb/uri | 17549 | 912.71 ± 0.1% | not timed | not timed | 1070.37 ± 0.2% | 28.29 ± 2.2% | not timed | not timed | 914.50 ± 0.1% | | 1.00 | 0.85 | 32.26 |
| imported/lh3lh3-reb/email | 15057 | 1319.49 ± 0.1% | not timed | not timed | 1166.58 ± 0.2% | 30.82 ± 2.5% | not timed | not timed | 1324.42 ± 0.6% | | 1.00 | 1.13 | 42.82 |
| imported/lh3lh3-reb/date | 668 | 1100.67 ± 0.2% | not timed | not timed | 1042.42 ± 0.2% | 51.54 ± 3.9% | not timed | not timed | 1103.46 ± 0.2% | | 1.00 | 1.06 | 21.35 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 657.74 ± 0.1% | not timed | not timed | 424.33 ± 0.1% | 15.83 ± 1.4% | not timed | not timed | 657.77 ± 0.1% | | 1.00 | 1.55 | 41.55 |
| imported/mariomka/email | 92 | 23630.90 ± 1.3% | not timed | not timed | 29732.39 ± 1.0% | 32.86 ± 0.1% | not timed | not timed | 23686.58 ± 1.6% | | 1.00 | 0.79 | 719.20 |
| imported/mariomka/uri | 5301 | 5464.84 ± 2.7% | not timed | not timed | 6102.43 ± 0.3% | 32.74 ± 0.4% | not timed | not timed | 5499.80 ± 2.1% | | 0.99 | 0.90 | 166.92 |
| imported/mariomka/ip | 5 | 2568.35 ± 3.6% | not timed | not timed | 2963.23 ± 1.6% | 21.06 ± 0.3% | not timed | not timed | 2574.50 ± 8.2% | | 1.00 | 0.87 | 121.94 |
| imported/rsc/no-exponential | 0 | 601.14 ± 0.1% | not timed | not timed | 318.26 ± 0.0% | 23.84 ± 0.3% | not timed | not timed | 607.79 ± 0.1% | | 0.99 | 1.89 | 25.22 |
| imported/rsc/literal | 1 | 2378.68 ± 2.0% | not timed | not timed | 1585.29 ± 6.3% | 188.59 ± 16.4% | not timed | not timed | 2378.94 ± 4.9% | | 1.00 | 1.50 | 12.61 |
| imported/rsc/not-literal | 2 | 876.70 ± 0.4% | not timed | not timed | 730.98 ± 0.5% | 46.59 ± 9.6% | not timed | not timed | 878.61 ± 2.8% | | 1.00 | 1.20 | 18.82 |
| imported/rsc/match-class | 1 | 1720.16 ± 11.8% | not timed | not timed | 1644.16 ± 0.5% | 58.22 ± 0.7% | not timed | not timed | 1723.44 ± 0.1% | | 1.00 | 1.05 | 29.55 |
| imported/rsc/match-class-in-range | 1 | 1727.44 ± 2.7% | not timed | not timed | 2384.60 ± 2.6% | 60.00 ± 5.9% | not timed | not timed | 1721.35 ± 0.3% | | 1.00 | 0.72 | 28.79 |
| imported/rsc/match-class-unicode | 1 | 550.34 ± 1.9% | not timed | not timed | 507.45 ± 0.1% | 72.39 ± 7.9% | not timed | not timed | 548.90 ± 0.3% | | 1.00 | 1.08 | 7.60 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1443.94 ± 0.1% | not timed | not timed | 948.65 ± 0.2% | 228.67 ± 0.7% | not timed | not timed | 1447.40 ± 0.1% | | 1.00 | 1.52 | 6.31 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21620.08 ± 0.1% | not timed | not timed | 14216.41 ± 0.0% | 3422.02 ± 0.7% | not timed | not timed | 21727.27 ± 0.1% | | 1.00 | 1.52 | 6.32 |
| imported/rsc/anchored-literal-short-match | 4 | 713.29 ± 1.6% | not timed | not timed | 483.12 ± 0.8% | 83.85 ± 5.4% | not timed | not timed | 716.64 ± 1.9% | | 1.00 | 1.48 | 8.51 |
| imported/rsc/anchored-literal-long-match | 4 | 10665.77 ± 0.8% | not timed | not timed | 7211.12 ± 0.3% | 1232.32 ± 3.1% | not timed | not timed | 10776.30 ± 0.6% | | 0.99 | 1.48 | 8.65 |
| imported/rsc/one-pass-short | 17 | 429.08 ± 6.5% | not timed | not timed | 215.54 ± 0.1% | 30.78 ± 10.5% | not timed | not timed | 424.23 ± 2.3% | | 1.01 | 1.99 | 13.94 |
| imported/rsc/one-pass-short-not | 17 | 280.78 ± 2.7% | not timed | not timed | 228.03 ± 0.2% | 30.16 ± 11.4% | not timed | not timed | 281.07 ± 1.6% | | 1.00 | 1.23 | 9.31 |
| imported/rsc/one-pass-long-prefix | 26 | 377.40 ± 2.5% | not timed | not timed | 286.34 ± 0.1% | 107.49 ± 19.1% | not timed | not timed | 386.04 ± 8.3% | | 0.98 | 1.32 | 3.51 |
| imported/rsc/one-pass-long-prefix-not | 26 | 382.34 ± 2.1% | not timed | not timed | 284.67 ± 0.3% | 64.73 ± 19.5% | not timed | not timed | 384.57 ± 2.0% | | 0.99 | 1.34 | 5.91 |
| imported/rsc/long-needle1 | 31 | 21913.40 ± 0.1% | not timed | not timed | 20138.49 ± 0.1% | 3.75 ± 0.1% | not timed | not timed | 21901.53 ± 0.1% | | 1.00 | 1.09 | 5848.76 |
| imported/rsc/long-needle2 | 31 | 22067.16 ± 0.2% | not timed | not timed | 216.10 ± 0.3% | 3.75 ± 0.1% | not timed | not timed | 22085.96 ± 0.2% | | 1.00 | 102.12 | 5889.29 |
| imported/rsc/easy0-32 | 26 | 1414.84 ± 0.2% | not timed | not timed | 1486.21 ± 0.6% | 147.42 ± 19.7% | not timed | not timed | 1415.63 ± 2.3% | | 1.00 | 0.95 | 9.60 |
| imported/rsc/easy0-1k | 26 | 12957.56 ± 0.2% | not timed | not timed | 12238.85 ± 0.2% | 2308.36 ± 12.6% | not timed | not timed | 12927.19 ± 1.9% | | 1.00 | 1.06 | 5.61 |
| imported/rsc/easy0-32k | 26 | 22671.01 ± 1.6% | not timed | not timed | 20369.15 ± 0.1% | 18792.18 ± 20.1% | not timed | not timed | 22694.91 ± 0.1% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21330.46 ± 2.3% | not timed | not timed | 19530.65 ± 1.4% | 36205.91 ± 4.4% | not timed | not timed | 21122.49 ± 2.7% | | 1.01 | 1.09 | 0.59 |
| imported/rsc/easy1-32 | 19 | 800.18 ± 5.7% | not timed | not timed | 627.17 ± 0.6% | 132.20 ± 14.9% | not timed | not timed | 814.08 ± 0.5% | | 0.98 | 1.28 | 6.05 |
| imported/rsc/easy1-1k | 19 | 16696.82 ± 2.1% | not timed | not timed | 12950.48 ± 0.6% | 2492.34 ± 17.8% | not timed | not timed | 16675.91 ± 0.4% | | 1.00 | 1.29 | 6.70 |
| imported/rsc/easy1-32k | 19 | 523048.56 ± 0.1% | not timed | not timed | 403300.30 ± 0.1% | 20549.96 ± 25.2% | not timed | not timed | 523106.11 ± 2.5% | | 1.00 | 1.30 | 25.45 |
| imported/rsc/easy1-1mb | 19 | 16792414.39 ± 0.1% | not timed | not timed | 12951342.83 ± 0.2% | 39082.38 ± 2.1% | not timed | not timed | 16772373.96 ± 0.1% | | 1.00 | 1.30 | 429.67 |
| imported/rsc/medium-32 | 27 | 777.89 ± 1.0% | not timed | not timed | 631.83 ± 0.1% | 69.96 ± 12.3% | not timed | not timed | 778.04 ± 0.8% | | 1.00 | 1.23 | 11.12 |
| imported/rsc/medium-1k | 27 | 13866.59 ± 0.2% | not timed | not timed | 11085.68 ± 0.1% | 72.16 ± 0.2% | not timed | not timed | 13854.95 ± 0.4% | | 1.00 | 1.25 | 192.16 |
| imported/rsc/medium-32k | 27 | 432966.38 ± 0.3% | not timed | not timed | 345382.38 ± 0.2% | 48.73 ± 0.2% | not timed | not timed | 433053.43 ± 0.5% | | 1.00 | 1.25 | 8884.82 |
| imported/rsc/medium-1mb | 27 | 13973054.51 ± 0.3% | not timed | not timed | 11101487.38 ± 0.1% | 48.79 ± 0.1% | not timed | not timed | 13832073.61 ± 0.6% | | 1.01 | 1.26 | 286379.93 |
| imported/rsc/hard-32 | 58 | 422.77 ± 2.1% | not timed | not timed | 363.90 ± 0.1% | 49.70 ± 8.7% | not timed | not timed | 420.99 ± 0.4% | | 1.00 | 1.16 | 8.51 |
| imported/rsc/hard-1k | 27 | 13519.43 ± 0.3% | not timed | not timed | 11561.77 ± 0.4% | 40.74 ± 0.2% | not timed | not timed | 13566.95 ± 0.3% | | 1.00 | 1.17 | 331.83 |
| imported/rsc/hard-32k | 27 | 422020.74 ± 0.7% | not timed | not timed | 359229.62 ± 0.1% | 29.29 ± 0.1% | not timed | not timed | 422358.31 ± 0.6% | | 1.00 | 1.17 | 14407.80 |
| imported/rsc/hard-1mb | 51 | 8440223.08 ± 0.1% | not timed | not timed | 7218112.59 ± 0.1% | 29.43 ± 0.1% | not timed | not timed | 8443262.37 ± 0.3% | | 1.00 | 1.17 | 286780.07 |
| imported/rsc/reallyhard0-32 | 58 | 268.06 ± 2.4% | not timed | not timed | 223.17 ± 0.1% | 49.48 ± 9.1% | not timed | not timed | 267.16 ± 0.3% | | 1.00 | 1.20 | 5.42 |
| imported/rsc/reallyhard0-1k | 27 | 584.85 ± 0.3% | not timed | not timed | 584.78 ± 0.2% | 40.64 ± 0.3% | not timed | not timed | 582.16 ± 0.3% | | 1.00 | 1.00 | 14.39 |
| imported/rsc/reallyhard0-32k | 27 | 603.35 ± 0.4% | not timed | not timed | 616.58 ± 0.1% | 29.31 ± 0.1% | not timed | not timed | 598.85 ± 0.5% | | 1.01 | 0.98 | 20.59 |
| imported/rsc/reallyhard0-1mb | 51 | 574.95 ± 0.3% | not timed | not timed | 618.17 ± 0.1% | 29.39 ± 0.1% | not timed | not timed | 561.30 ± 0.7% | | 1.02 | 0.93 | 19.56 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.90 ± 2.0% | not timed | not timed | 196.53 ± 0.0% | 54.62 ± 21.8% | not timed | not timed | 291.88 ± 2.1% | | 1.00 | 1.49 | 5.34 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6905.60 ± 0.1% | not timed | not timed | 5943.47 ± 0.1% | 34.36 ± 0.5% | not timed | not timed | 6924.50 ± 0.1% | | 1.00 | 1.16 | 200.97 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21700.93 ± 0.1% | not timed | not timed | 19259.86 ± 0.1% | 24.52 ± 2.0% | not timed | not timed | 21759.23 ± 0.0% | | 1.00 | 1.13 | 885.08 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21344.59 ± 1.5% | not timed | not timed | 19523.63 ± 1.2% | 24.66 ± 3.4% | not timed | not timed | 21270.44 ± 1.3% | | 1.00 | 1.09 | 865.39 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.30 ± 1.9% | not timed | not timed | 212.23 ± 0.0% | 60.92 ± 15.0% | not timed | not timed | 285.51 ± 2.0% | | 1.00 | 1.34 | 4.68 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5868.80 ± 0.1% | not timed | not timed | 6185.20 ± 0.3% | 34.38 ± 1.6% | not timed | not timed | 5877.43 ± 0.1% | | 1.00 | 0.95 | 170.72 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21217.18 ± 0.1% | not timed | not timed | 19261.03 ± 0.1% | 24.74 ± 1.4% | not timed | not timed | 21165.53 ± 0.1% | | 1.00 | 1.10 | 857.57 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21172.02 ± 0.2% | not timed | not timed | 19476.15 ± 0.6% | 24.22 ± 0.4% | not timed | not timed | 21188.65 ± 1.2% | | 1.00 | 1.09 | 873.99 |
| imported/sherlock/name-sherlock | 776 | 19489.07 ± 1.6% | not timed | not timed | 18396.15 ± 1.9% | 10047.30 ± 26.7% | not timed | not timed | 19526.80 ± 1.8% | | 1.00 | 1.06 | 1.94 |
| imported/sherlock/name-holmes | 2766 | 14553.92 ± 1.9% | not timed | not timed | 15519.16 ± 1.0% | 3100.14 ± 17.3% | not timed | not timed | 14747.76 ± 1.7% | | 0.99 | 0.94 | 4.69 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19515.24 ± 1.7% | not timed | not timed | 18451.14 ± 0.5% | 8009.61 ± 19.0% | not timed | not timed | 19516.51 ± 1.8% | | 1.00 | 1.06 | 2.44 |
| imported/sherlock/name-sherlock-casei | 816 | 15303.42 ± 0.7% | not timed | not timed | 4003.13 ± 0.2% | 32.46 ± 0.7% | not timed | not timed | 15330.36 ± 0.8% | | 1.00 | 3.82 | 471.47 |
| imported/sherlock/name-holmes-casei | 2802 | 9276.91 ± 3.4% | not timed | not timed | 3315.84 ± 0.2% | 37.41 ± 3.0% | not timed | not timed | 9327.95 ± 1.8% | | 0.99 | 2.80 | 247.97 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12219.77 ± 0.3% | not timed | not timed | 3946.51 ± 0.3% | 32.41 ± 0.3% | not timed | not timed | 12209.77 ± 0.7% | | 1.00 | 3.10 | 377.02 |
| imported/sherlock/name-whitespace | 1461 | 15208.18 ± 6.0% | not timed | not timed | 14399.57 ± 0.5% | 6755.01 ± 41.3% | not timed | not timed | 15238.19 ± 1.5% | | 1.00 | 1.06 | 2.25 |
| imported/sherlock/name-alt1 | 1142 | 11596.82 ± 0.4% | not timed | not timed | 16310.65 ± 0.7% | 4099.22 ± 21.5% | not timed | not timed | 11592.80 ± 2.4% | | 1.00 | 0.71 | 2.83 |
| imported/sherlock/name-alt2 | 3542 | 8853.51 ± 0.5% | not timed | not timed | 3821.20 ± 0.1% | 31.17 ± 0.2% | not timed | not timed | 8870.98 ± 0.3% | | 1.00 | 2.32 | 284.02 |
| imported/sherlock/name-alt3 | 4507 | 5558.82 ± 0.5% | not timed | not timed | 3626.46 ± 0.2% | 9.96 ± 0.1% | not timed | not timed | 5570.48 ± 0.2% | | 1.00 | 1.53 | 558.01 |
| imported/sherlock/name-alt3-casei | 4593 | 1523.58 ± 2.2% | not timed | not timed | 286.46 ± 0.1% | 6.44 ± 0.2% | not timed | not timed | 1530.86 ± 1.4% | | 1.00 | 5.32 | 236.52 |
| imported/sherlock/name-alt4 | 3686 | 6390.24 ± 0.4% | not timed | not timed | 3791.97 ± 0.1% | 31.27 ± 0.2% | not timed | not timed | 6398.87 ± 0.3% | | 1.00 | 1.69 | 204.34 |
| imported/sherlock/name-alt4-casei | 4254 | 2798.49 ± 2.7% | not timed | not timed | 2587.12 ± 0.2% | 19.83 ± 0.5% | not timed | not timed | 2812.01 ± 1.3% | | 1.00 | 1.08 | 141.13 |
| imported/sherlock/name-alt5 | 4028 | 6358.27 ± 0.5% | not timed | not timed | 3738.95 ± 0.2% | 21.82 ± 0.2% | not timed | not timed | 6363.12 ± 0.2% | | 1.00 | 1.70 | 291.46 |
| imported/sherlock/name-alt5-casei | 4104 | 3482.48 ± 2.1% | not timed | not timed | 2218.02 ± 0.1% | 14.34 ± 0.1% | not timed | not timed | 3501.01 ± 0.7% | | 0.99 | 1.57 | 242.91 |
| imported/sherlock/no-match-uncommon | 0 | 21407.60 ± 0.5% | not timed | not timed | 19395.50 ± 0.8% | 34620.36 ± 0.8% | not timed | not timed | 21435.81 ± 0.5% | | 1.00 | 1.10 | 0.62 |
| imported/sherlock/no-match-common | 0 | 19159.41 ± 0.8% | not timed | not timed | 19327.59 ± 0.7% | 1239.11 ± 0.4% | not timed | not timed | 19112.66 ± 0.5% | | 1.00 | 0.99 | 15.46 |
| imported/sherlock/no-match-really-common | 0 | 15148.19 ± 1.0% | not timed | not timed | 18540.79 ± 0.9% | 1242.71 ± 1.2% | not timed | not timed | 15142.12 ± 0.4% | | 1.00 | 0.82 | 12.19 |
| imported/sherlock/the-lower | 21654 | 2237.30 ± 0.8% | not timed | not timed | 2336.32 ± 0.5% | 237.28 ± 17.3% | not timed | not timed | 2237.40 ± 6.3% | | 1.00 | 0.96 | 9.43 |
| imported/sherlock/the-upper | 2223 | 11245.76 ± 10.2% | not timed | not timed | 13547.77 ± 0.5% | 2919.10 ± 27.9% | not timed | not timed | 12170.76 ± 8.8% | | 0.92 | 0.83 | 3.85 |
| imported/sherlock/the-casei | 23961 | 1934.71 ± 0.3% | not timed | not timed | 1313.78 ± 0.3% | 34.78 ± 0.5% | not timed | not timed | 1932.62 ± 0.3% | | 1.00 | 1.47 | 55.62 |
| imported/sherlock/everything-greedy | 581881 | 279.76 ± 1.3% | not timed | not timed | 165.63 ± 0.2% | 29.00 ± 23.0% | not timed | not timed | 279.58 ± 0.4% | | 1.00 | 1.69 | 9.65 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.95 ± 0.1% | not timed | not timed | 212.63 ± 0.3% | 33.00 ± 0.1% | not timed | not timed | 490.59 ± 0.1% | | 1.00 | 2.31 | 14.91 |
| imported/sherlock/letters | 447175 | 59.96 ± 1.3% | not timed | not timed | 33.03 ± 0.1% | 6.61 ± 26.8% | not timed | not timed | 60.14 ± 1.1% | | 1.00 | 1.82 | 9.06 |
| imported/sherlock/letters-upper | 14180 | 443.36 ± 1.3% | not timed | not timed | 368.49 ± 3.2% | 29.82 ± 22.1% | not timed | not timed | 445.67 ± 0.2% | | 0.99 | 1.20 | 14.87 |
| imported/sherlock/letters-lower | 432995 | 60.82 ± 0.6% | not timed | not timed | 33.94 ± 0.2% | 6.81 ± 47.0% | not timed | not timed | 61.40 ± 0.6% | | 0.99 | 1.79 | 8.93 |
| imported/sherlock/words | 447639 | 112.54 ± 1.3% | not timed | not timed | 82.70 ± 0.3% | 14.17 ± 11.0% | not timed | not timed | 112.98 ± 6.9% | | 1.00 | 1.36 | 7.94 |
| imported/sherlock/before-holmes | 4073 | 10328.58 ± 0.2% | not timed | not timed | 8447.46 ± 0.3% | 24.03 ± 0.7% | not timed | not timed | 10325.64 ± 0.5% | | 1.00 | 1.22 | 429.75 |
| imported/sherlock/before-after-holmes | 2593 | 9670.42 ± 0.7% | not timed | not timed | 9527.99 ± 0.3% | 23.98 ± 1.5% | not timed | not timed | 9743.29 ± 0.6% | | 0.99 | 1.01 | 403.27 |
| imported/sherlock/holmes-cochar-watson | 150 | 5223.39 ± 0.3% | not timed | not timed | 3421.48 ± 0.2% | 30.98 ± 0.1% | not timed | not timed | 5233.65 ± 0.6% | | 1.00 | 1.53 | 168.60 |
| imported/sherlock/holmes-coword-watson | 14309 | 1272.59 ± 4.8% | not timed | not timed | 1122.58 ± 0.1% | 6.79 ± 0.2% | not timed | not timed | 1275.01 ± 4.4% | | 1.00 | 1.13 | 187.53 |
| imported/sherlock/quotes | 14437 | 1455.31 ± 0.2% | not timed | not timed | 1758.87 ± 1.1% | 35.10 ± 0.2% | not timed | not timed | 1457.61 ± 0.2% | | 1.00 | 0.83 | 41.46 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17097.51 ± 0.4% | not timed | not timed | 15994.64 ± 0.7% | 36.88 ± 0.2% | not timed | not timed | 17147.27 ± 0.4% | | 1.00 | 1.07 | 463.61 |
| imported/sherlock/word-ending-n | 35297 | 472.50 ± 0.3% | not timed | not timed | 409.83 ± 0.1% | 23.49 ± 0.3% | not timed | not timed | 473.75 ± 0.2% | | 1.00 | 1.15 | 20.12 |
| imported/sherlock/repeated-class-negation | 2130 | 12335.18 ± 0.6% | not timed | not timed | 10655.05 ± 1.2% | 11.58 ± 0.2% | not timed | not timed | 12330.27 ± 1.0% | | 1.00 | 1.16 | 1065.15 |
| imported/sherlock/ing-suffix | 20547 | 560.10 ± 0.3% | not timed | not timed | 517.29 ± 0.1% | 28.82 ± 0.3% | not timed | not timed | 560.30 ± 0.3% | | 1.00 | 1.08 | 19.43 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1611.99 ± 1.0% | not timed | not timed | 2098.07 ± 0.4% | 20.52 ± 2.3% | not timed | not timed | 1658.75 ± 0.3% | | 0.97 | 0.77 | 78.56 |
| opt/accelerate/whole-line | 239963 | 458.19 ± 0.3% | not timed | not timed | 375.75 ± 0.4% | 92.21 ± 18.3% | not timed | not timed | 456.81 ± 0.5% | | 1.00 | 1.22 | 4.97 |
| opt/accelerate/non-dna | 16745 | 427.65 ± 0.3% | not timed | not timed | 398.97 ± 0.1% | 29.42 ± 64.0% | not timed | not timed | 429.20 ± 0.9% | | 1.00 | 1.07 | 14.54 |
| opt/backtrack/words-english | 40536 | 130.95 ± 0.2% | not timed | not timed | 94.75 ± 0.1% | 19.81 ± 8.3% | not timed | not timed | 131.01 ± 1.9% | | 1.00 | 1.38 | 6.61 |
| opt/fixed-length/too-small-ascii | 0 | 1332.89 ± 1.2% | not timed | not timed | 675.43 ± 3.8% | 80.28 ± 0.9% | not timed | not timed | 1348.42 ± 0.8% | | 0.99 | 1.97 | 16.60 |
| opt/fixed-length/too-big-ascii | 0 | 10445.15 ± 1.4% | not timed | not timed | 5787.28 ± 0.2% | 125.98 ± 0.9% | not timed | not timed | 10385.76 ± 0.8% | | 1.01 | 1.80 | 82.91 |
| opt/fixed-length/go33484-1 | 0 | 2017521.40 ± 0.6% | not timed | not timed | 1103018.57 ± 0.1% | 61471.55 ± 0.2% | not timed | not timed | 2005262.41 ± 0.4% | | 1.01 | 1.83 | 32.82 |
| opt/fixed-length/go33484-2 | 0 | 2008276.30 ± 0.2% | not timed | not timed | 1098285.73 ± 0.1% | 32594.87 ± 0.9% | not timed | not timed | 2002776.64 ± 0.3% | | 1.00 | 1.83 | 61.61 |
| opt/fixed-length/go33484-3 | 0 | 201029.06 ± 0.5% | not timed | not timed | 111109.31 ± 0.2% | 767.13 ± 0.4% | not timed | not timed | 200521.05 ± 0.9% | | 1.00 | 1.81 | 262.05 |
| opt/literal-alt/one-pattern | 1 | 556.01 ± 1.7% | not timed | not timed | 539.97 ± 0.1% | 0.40 ± 0.5% | not timed | not timed | 561.52 ± 1.7% | | 0.99 | 1.03 | 1398.83 |
| opt/onepass/fn-predicate | 916 | 371.52 ± 0.9% | not timed | not timed | 331.59 ± 0.2% | 200.68 ± 16.2% | not timed | not timed | 374.17 ± 0.3% | | 0.99 | 1.12 | 1.85 |
| opt/onepass/first-three-words-english | 35128 | 182.72 ± 3.0% | not timed | not timed | 202.37 ± 0.1% | 75.39 ± 13.3% | not timed | not timed | 184.19 ± 3.1% | | 0.99 | 0.90 | 2.42 |
| opt/prefilter/literal-english | 1 | 19113.57 ± 0.6% | not timed | not timed | 19591.04 ± 0.2% | 17434.52 ± 0.6% | not timed | not timed | 19085.34 ± 0.6% | | 1.00 | 0.98 | 1.10 |
| opt/prefilter/literal-casei-english | 1 | 13335.56 ± 0.4% | not timed | not timed | 4318.31 ± 0.1% | 32.65 ± 0.4% | not timed | not timed | 13344.44 ± 0.4% | | 1.00 | 3.09 | 408.43 |
| opt/prefilter/literal-russian | 1 | 21639.34 ± 0.4% | not timed | not timed | 20133.18 ± 0.4% | 3328.42 ± 0.1% | not timed | not timed | 21656.91 ± 0.2% | | 1.00 | 1.07 | 6.50 |
| opt/prefilter/literal-casei-russian | 1 | 8578.78 ± 0.4% | not timed | not timed | 3888.47 ± 0.1% | 31.87 ± 0.6% | not timed | not timed | 8591.57 ± 0.3% | | 1.00 | 2.21 | 269.21 |
| opt/prefilter/rust-functions | 948 | 6797.24 ± 0.2% | not timed | not timed | 8915.96 ± 0.5% | 1866.27 ± 0.3% | not timed | not timed | 6800.02 ± 0.3% | | 1.00 | 0.76 | 3.64 |
| opt/reverse-anchored/word-end | 1 | 29606004.29 ± 0.2% | not timed | not timed | 20717920.37 ± 0.6% | 50.31 ± 0.3% | not timed | not timed | 29588651.37 ± 0.2% | | 1.00 | 1.43 | 588522.94 |
| opt/reverse-inner/holmes | 2593 | 9662.10 ± 1.0% | not timed | not timed | 9507.08 ± 0.6% | 23.97 ± 1.0% | not timed | not timed | 9749.70 ± 0.3% | | 0.99 | 1.02 | 403.01 |
| opt/reverse-inner/email | 47 | 35642.58 ± 2.9% | not timed | not timed | 44647.25 ± 1.1% | 32.46 ± 0.4% | not timed | not timed | 36047.18 ± 2.3% | | 0.99 | 0.80 | 1098.06 |
| opt/reverse-inner/factored-prefix | 3542 | 592.67 ± 0.4% | not timed | not timed | 595.08 ± 0.1% | 12.54 ± 0.1% | not timed | not timed | 593.30 ± 0.8% | | 1.00 | 1.00 | 47.27 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20374.32 ± 0.1% | not timed | not timed | 615.37 ± 0.7% | 74.98 ± 0.1% | not timed | not timed | 20614.49 ± 0.3% | | 0.99 | 33.11 | 271.73 |
| opt/reverse-inner/no-quadratic-forward | 0 | 600.15 ± 6.6% | not timed | not timed | 287.93 ± 0.1% | 24.88 ± 0.0% | not timed | not timed | 666.22 ± 4.9% | | 0.90 | 2.08 | 24.12 |
| opt/reverse-suffix/holmes | 4073 | 10317.05 ± 0.5% | not timed | not timed | 8450.14 ± 0.5% | 23.82 ± 0.9% | not timed | not timed | 10287.86 ± 0.5% | | 1.00 | 1.22 | 433.09 |
| opt/reverse-suffix/no-quadratic | 0 | 20512.03 ± 0.3% | not timed | not timed | 617.39 ± 0.2% | 75.02 ± 0.2% | not timed | not timed | 20607.98 ± 0.1% | | 1.00 | 33.22 | 273.40 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.83 ± 3.2% | not timed | not timed | 133.79 ± 0.1% | 12.84 ± 17.7% | not timed | not timed | 160.66 ± 2.5% | | 1.00 | 1.20 | 12.52 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 160.89 ± 2.0% | not timed | not timed | 131.26 ± 0.5% | 13.05 ± 12.0% | not timed | not timed | 161.47 ± 3.4% | | 1.00 | 1.23 | 12.33 |
| reported/i1095-word-repetition/unicode-search | 512 | 201.98 ± 20.8% | not timed | not timed | 0.55 ± 0.2% | 112.96 ± 0.5% | not timed | not timed | 209.23 ± 26.2% | | 0.97 | 367.42 | 1.79 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.32 ± 0.4% | not timed | not timed | 294.49 ± 0.2% | 103.96 ± 7.4% | not timed | not timed | 321.97 ± 3.8% | | 1.00 | 1.09 | 3.09 |
| reported/i13-subset-regex/original-ascii | 4094 | 10193.75 ± 1.0% | not timed | not timed | 4485.31 ± 0.8% | 11.47 ± 0.1% | not timed | not timed | 10238.68 ± 1.4% | | 1.00 | 2.27 | 888.81 |
| reported/i13-subset-regex/original-unicode | 4094 | 10141.60 ± 1.1% | not timed | not timed | 250.43 ± 3.1% | 11.52 ± 0.2% | not timed | not timed | 10141.43 ± 1.5% | | 1.00 | 40.50 | 880.33 |
| reported/i13-subset-regex/big-ascii | 1955 | 9636.03 ± 3.1% | not timed | not timed | 67.91 ± 3.6% | 9.87 ± 0.2% | not timed | not timed | 9591.80 ± 3.4% | | 1.00 | 141.89 | 976.54 |
| reported/i13-subset-regex/big-unicode | 1955 | 9539.82 ± 3.6% | not timed | not timed | 12.28 ± 54.9% | 9.85 ± 0.1% | not timed | not timed | 9637.22 ± 3.0% | | 0.99 | 777.00 | 968.52 |
| reported/i13-subset-regex/huge-ascii | 55 | 9142.54 ± 3.9% | not timed | not timed | 11.03 ± 0.2% | 8.77 ± 0.1% | not timed | not timed | 9184.07 ± 3.7% | | 1.00 | 828.60 | 1042.49 |
| reported/i13-subset-regex/huge-unicode | 55 | 9125.63 ± 3.1% | not timed | not timed | 10.97 ± 0.3% | 8.78 ± 0.2% | not timed | not timed | 9202.61 ± 2.9% | | 0.99 | 832.11 | 1038.89 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.1% | not timed | not timed | 11.05 ± 0.2% | 8.77 ± 1.1% | not timed | not timed | 5.85 ± 0.1% | | 1.01 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.87 ± 0.0% | not timed | not timed | 11.04 ± 0.3% | 8.76 ± 0.3% | not timed | not timed | 5.83 ± 0.1% | | 1.01 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 481.29 ± 0.4% | not timed | not timed | 104.58 ± 0.3% | 6.53 ± 0.4% | not timed | not timed | 481.43 ± 0.4% | | 1.00 | 4.60 | 73.68 |
| reported/i787-keywords/opt-ascii | 5674 | 481.67 ± 0.1% | not timed | not timed | 266.99 ± 0.3% | 10.31 ± 0.1% | not timed | not timed | 481.97 ± 0.2% | | 1.00 | 1.80 | 46.71 |
| slow/quadratic-regex-1x | 100 | 7.16 ± 0.1% | not timed | not timed | 4.99 ± 0.2% | 0.05 ± 0.2% | not timed | not timed | 7.10 ± 0.2% | | 1.01 | 1.44 | 144.87 |
| slow/quadratic-regex-2x | 199 | 3.43 ± 0.2% | not timed | not timed | 2.74 ± 0.1% | 0.01 ± 0.1% | not timed | not timed | 3.41 ± 0.1% | | 1.01 | 1.25 | 270.12 |
| slow/quadratic-haystack-1x | 100 | 22.44 ± 5.8% | not timed | not timed | 10.04 ± 0.1% | 1.01 ± 11.3% | not timed | not timed | 22.49 ± 2.3% | | 1.00 | 2.24 | 22.13 |
| slow/quadratic-haystack-2x | 200 | 20.11 ± 0.8% | not timed | not timed | 5.55 ± 0.1% | 0.54 ± 0.4% | not timed | not timed | 20.13 ± 7.6% | | 1.00 | 3.62 | 36.95 |
| unicode/codepoints/any-one | 1112064 | 292.43 ± 0.3% | not timed | not timed | 176.87 ± 0.2% | 18.53 ± 1.9% | not timed | not timed | 293.27 ± 0.2% | | 1.00 | 1.65 | 15.78 |
| unicode/codepoints/any-all | 4382592 | 291.89 ± 0.5% | not timed | not timed | 246.92 ± 0.2% | 117.50 ± 0.1% | not timed | not timed | 292.07 ± 0.2% | | 1.00 | 1.18 | 2.48 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.69 ± 1.3% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.90 ± 0.3% | not timed | not timed | 615.46 ± 0.2% | 135.47 ± 0.3% | not timed | not timed | 603.05 ± 0.3% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.12 ± 0.2% | not timed | not timed | 38.99 ± 0.1% | 3.95 ± 1.3% | not timed | not timed | 45.10 ± 0.2% | | 1.00 | 1.16 | 11.43 |
| unicode/overlapping-words/english | 6156 | 20.04 ± 2.5% | not timed | not timed | 3.20 ± 1.1% | 2.35 ± 0.1% | not timed | not timed | 18.14 ± 0.3% | | 1.10 | 6.26 | 8.53 |
| unicode/overlapping-words/russian | 5710 | 9.92 ± 6.1% | not timed | not timed | 3.05 ± 1.1% | 6.30 ± 9.0% | not timed | not timed | 8.99 ± 0.3% | | 1.10 | 3.25 | 1.57 |
| unicode/word/boundary-any-english | 450561 | 125.05 ± 8.2% | not timed | not timed | 82.77 ± 0.1% | 12.06 ± 24.5% | not timed | not timed | 125.62 ± 0.4% | | 1.00 | 1.51 | 10.37 |
| unicode/word/boundary-long-english | 3466 | 610.67 ± 1.1% | not timed | not timed | 603.96 ± 0.0% | 32.75 ± 0.6% | not timed | not timed | 609.38 ± 0.4% | | 1.00 | 1.01 | 18.65 |
| unicode/word/around-holmes-english | 27 | 18090.26 ± 0.3% | not timed | not timed | 19355.41 ± 0.4% | 22.41 ± 0.6% | not timed | not timed | 18119.16 ± 0.3% | | 1.00 | 0.93 | 807.25 |
| wild/bibleref/long | 874 | 566.96 ± 0.3% | not timed | not timed | 581.45 ± 0.3% | 6.82 ± 0.1% | not timed | not timed | 565.94 ± 0.1% | | 1.00 | 0.98 | 83.12 |
| wild/bibleref/short | 30 | 28.09 ± 1.8% | not timed | not timed | 31.22 ± 0.2% | 14.04 ± 9.5% | not timed | not timed | 28.55 ± 3.7% | | 0.98 | 0.90 | 2.00 |
| wild/bibleref/line | 874 | 396.54 ± 1.9% | not timed | not timed | 215.95 ± 0.2% | 9.21 ± 8.4% | not timed | not timed | 396.83 ± 0.1% | | 1.00 | 1.84 | 43.07 |
| wild/caddy/caddy | 6 | 413.68 ± 2.0% | not timed | not timed | 243.15 ± 0.1% | 68.52 ± 15.2% | not timed | not timed | 414.60 ± 0.2% | | 1.00 | 1.70 | 6.04 |
| wild/dot-star-capture/rust-src-tools | 6 | 1059.30 ± 0.8% | not timed | not timed | 350.24 ± 0.3% | 13.53 ± 0.2% | not timed | not timed | 1055.36 ± 1.1% | | 1.00 | 3.02 | 78.32 |
| wild/ruff/noqa | 84 | 444.34 ± 0.1% | not timed | not timed | 479.28 ± 0.1% | 19.65 ± 1.8% | not timed | not timed | 444.68 ± 0.1% | | 1.00 | 0.93 | 22.62 |
| wild/ruff/unnecessary-coding-comment | 16 | 979.70 ± 0.4% | not timed | not timed | 703.08 ± 0.1% | 136.23 ± 11.1% | not timed | not timed | 978.15 ± 0.4% | | 1.00 | 1.39 | 7.19 |
| wild/ruff/string-quote-prefix | 2972 | 1411.64 ± 0.8% | not timed | not timed | 444.49 ± 0.2% | 313.19 ± 25.5% | not timed | not timed | 1411.36 ± 0.7% | | 1.00 | 3.18 | 4.51 |
| wild/ruff/space-around-operator | 1224378 | 222.75 ± 1.9% | not timed | not timed | 187.77 ± 0.1% | 18.12 ± 2.6% | not timed | not timed | 222.98 ± 2.0% | | 1.00 | 1.19 | 12.29 |
| wild/ruff/shebang | 282 | 1018.56 ± 0.4% | not timed | not timed | 331.40 ± 0.2% | 111.77 ± 11.7% | not timed | not timed | 1017.71 ± 0.4% | | 1.00 | 3.07 | 9.11 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13541.55 ± 0.3% | not timed | not timed | 13831.14 ± 0.4% | 6913.52 ± 0.7% | not timed | not timed | 13535.89 ± 0.3% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12884.93 ± 0.3% | not timed | not timed | 13448.50 ± 0.4% | 6413.86 ± 0.2% | not timed | not timed | 12884.34 ± 0.4% | | 1.00 | 0.96 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12689.91 ± 0.2% | not timed | not timed | 13640.42 ± 0.4% | 6612.21 ± 0.6% | not timed | not timed | 12695.87 ± 0.6% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9734.86 ± 0.2% | not timed | not timed | 13664.13 ± 0.1% | 6712.85 ± 0.3% | not timed | not timed | 9734.80 ± 0.4% | | 1.00 | 0.71 | 1.45 |
| wild/url/search | 234965 | 463.22 ± 0.2% | not timed | not timed | 66.04 ± 0.7% | 2.23 ± 0.6% | not timed | not timed | 461.99 ± 0.9% | | 1.00 | 7.01 | 207.33 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 69.4% | not timed | not timed | 0.01 ± 0.8% | 0.01 ± 21.4% | not timed | not timed | 0.03 ± 3.4% | | 1.00 | 3.06 | 3.87 |
| dictionary/compile/english-15 | 1 | 0.35 ± 20.3% | not timed | not timed | 0.07 ± 1.2% | 0.10 ± 13.0% | not timed | not timed | 0.35 ± 1.4% | | 0.99 | 4.96 | 3.35 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.22 ± 3.5% | not timed | not timed | 0.02 ± 1.0% | 35.60 ± 11.0% | not timed | not timed | 0.22 ± 4.0% | | 1.01 | 11.68 | 0.0062 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.62 ± 2.3% | not timed | not timed | 11.44 ± 0.3% | 62.14 ± 23.5% | not timed | not timed | 46.68 ± 1.8% | | 1.00 | 4.08 | 0.75 |
| reported/i787-keywords/compile | 1 | 36.13 ± 2.0% | not timed | not timed | 2.14 ± 0.7% | 17.21 ± 25.1% | not timed | not timed | 35.67 ± 16.9% | | 1.01 | 16.87 | 2.10 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 370.81 ± 5.3% | not timed | not timed | 118.31 ± 0.3% | 557.42 ± 29.6% | not timed | not timed | 374.61 ± 3.3% | | 0.99 | 3.13 | 0.67 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 46.02 ± 2.9% | not timed | not timed | 4.09 ± 0.6% | 43.08 ± 11.2% | not timed | not timed | 46.11 ± 2.4% | | 1.00 | 11.25 | 1.07 |
| unicode/compile/one-letter | 53 | 6.46 ± 11.4% | not timed | not timed | 4.57 ± 0.4% | 66.01 ± 13.8% | not timed | not timed | 6.54 ± 7.7% | | 0.99 | 1.41 | 0.0979 |
| unicode/compile/fifty-letters | 1 | 1.00 ± 11.5% | not timed | not timed | 0.10 ± 5.8% | 64.68 ± 6.2% | not timed | not timed | 1.00 ± 15.6% | | 1.00 | 10.14 | 0.0155 |
| unicode/compile/fifty-letters-ascii | 1 | 224.58 ± 10.9% | not timed | not timed | 52.70 ± 0.2% | 198.97 ± 31.0% | not timed | not timed | 227.25 ± 11.3% | | 0.99 | 4.26 | 1.13 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 350.44 ± 15.3% | not timed | not timed | 46.96 ± 0.5% | 664.37 ± 30.2% | not timed | not timed | 356.32 ± 0.9% | | 0.98 | 7.46 | 0.53 |
| unicode/compile/match-every-line-ascii | 4 | 625.20 ± 13.3% | not timed | not timed | 146.44 ± 0.3% | 676.74 ± 22.3% | not timed | not timed | 633.38 ± 4.1% | | 0.99 | 4.27 | 0.92 |
| unicode/compile/negated-class-matches-codepoint | 1 | 313.11 ± 1.9% | not timed | not timed | 50.80 ± 0.6% | 1277.66 ± 30.4% | not timed | not timed | 314.07 ± 7.3% | | 1.00 | 6.16 | 0.25 |
| wild/bibleref/compile | 3 | 5.77 ± 4.0% | not timed | not timed | 1.92 ± 0.6% | 31.40 ± 11.8% | not timed | not timed | 5.78 ± 2.1% | | 1.00 | 3.00 | 0.18 |
| wild/url/compile | 1 | 0.54 ± 18.1% | not timed | not timed | 0.14 ± 1.7% | 0.45 ± 34.0% | not timed | not timed | 0.55 ± 15.6% | | 0.99 | 3.74 | 1.20 |

