# bench-regex

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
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
| literal: a word | 217 | 19399.23 ± 2.6% | 10576.65 ± 0.8% | 33.93 ± 0.2% | 18233.98 ± 2.4% | 9115.81 ± 6.1% | 17.72 ± 0.3% | 85.89 ± 0.4% | 19350.69 ± 2.2% | 1.83 | 1.00 | 1.06 | 2.13 |
| literal: a word that is not there | 0 | 21720.60 ± 1.8% | 9769.83 ± 1.0% | 33.97 ± 0.2% | 19780.07 ± 2.9% | 28960.48 ± 1.9% | 17.60 ± 0.3% | 81.99 ± 0.2% | 21475.85 ± 2.4% | 2.22 | 1.01 | 1.10 | 0.75 |
| literal: one of four words | 661 | 6410.84 ± 0.3% | 1766.62 ± 0.2% | 16.82 ± 0.2% | 3943.49 ± 0.2% | 21.83 ± 0.1% | 5.44 ± 0.0% | 6.77 ± 0.5% | 6411.42 ± 0.5% | 3.63 | 1.00 | 1.63 | 293.70 |
| literal: a word in any case | 217 | 14183.66 ± 1.3% | 1900.22 ± 0.5% | 24.31 ± 0.2% | 3971.12 ± 0.2% | 38.02 ± 0.2% | refused | differs | 14203.54 ± 0.5% | 7.46 | 1.00 | 3.57 | 373.05 |
| literal: an href attribute | 33 | 15596.25 ± 1.2% | 611.47 ± 0.6% | 31.16 ± 0.3% | 17020.88 ± 2.1% | 2255.72 ± 0.5% | 13.59 ± 0.3% | 75.17 ± 0.4% | 15532.47 ± 1.0% | 25.51 | 1.00 | 0.92 | 6.91 |
| literal: a word, second text | 123 | 19485.83 ± 2.8% | 4500.06 ± 0.6% | 33.32 ± 0.4% | 18008.38 ± 1.6% | 7559.06 ± 5.4% | 20.46 ± 0.1% | 69.24 ± 0.1% | 19426.75 ± 2.3% | 4.33 | 1.00 | 1.08 | 2.58 |
| class: two capitalized words | 1331 | 1146.29 ± 0.5% | 601.18 ± 0.5% | 31.29 ± 0.2% | 585.65 ± 0.1% | 40.66 ± 3.2% | 15.03 ± 0.3% | 68.46 ± 0.1% | 1145.60 ± 0.1% | 1.91 | 1.00 | 1.96 | 28.19 |
| class: a word that ends in ing | 3399 | 574.78 ± 0.3% | 572.95 ± 0.5% | 20.84 ± 0.1% | 548.11 ± 0.1% | 29.64 ± 4.8% | 8.33 ± 0.3% | 18.19 ± 0.4% | 574.75 ± 0.3% | 1.00 | 1.00 | 1.05 | 19.40 |
| class: a word in capitals | 2332 | 1523.70 ± 0.3% | 605.81 ± 0.5% | 33.29 ± 0.1% | 572.34 ± 0.0% | 43.49 ± 3.0% | 17.42 ± 0.3% | 82.92 ± 0.6% | 1521.97 ± 0.2% | 2.52 | 1.00 | 2.66 | 35.04 |
| class: a number | 8288 | 2545.22 ± 0.1% | 835.56 ± 0.1% | 32.78 ± 0.2% | 1728.78 ± 0.2% | 39.22 ± 15.7% | 0.57 ± 0.2% | 56.60 ± 0.1% | 2549.01 ± 0.5% | 3.05 | 1.00 | 1.47 | 64.89 |
| class: two capitalized words, second text | 5359 | 520.75 ± 0.1% | 525.28 ± 0.3% | 27.87 ± 0.1% | 484.98 ± 0.1% | 35.38 ± 11.2% | 17.45 ± 0.2% | 63.58 ± 0.3% | 519.50 ± 0.3% | 0.99 | 1.00 | 1.07 | 14.72 |
| other: a word between two words | 6104 | 776.52 ± 0.1% | 596.10 ± 0.2% | 27.99 ± 0.2% | 738.05 ± 0.3% | 109.29 ± 12.9% | 11.47 ± 0.2% | 69.34 ± 0.1% | 776.19 ± 0.1% | 1.30 | 1.00 | 1.05 | 7.11 |
| other: a number before a unit, second text | 1481 | 6004.55 ± 1.0% | 1128.91 ± 0.3% | 31.62 ± 0.0% | 5634.09 ± 0.4% | 39.48 ± 0.2% | 18.59 ± 0.1% | 66.90 ± 0.2% | 6007.28 ± 0.6% | 5.32 | 1.00 | 1.07 | 152.11 |
| other: a heading's start tag | 110 | 14007.04 ± 1.1% | 743.32 ± 0.2% | 32.75 ± 0.2% | 1711.63 ± 0.2% | 1582.72 ± 2.5% | 16.51 ± 0.9% | 88.34 ± 0.2% | 14087.02 ± 1.2% | 18.84 | 0.99 | 8.18 | 8.85 |
| other: a whole word | 217 | 15824.03 ± 0.8% | 599.56 ± 0.3% | 34.53 ± 0.9% | 14585.14 ± 1.0% | 49.41 ± 0.2% | 13.58 ± 0.2% | 55.93 ± 0.1% | 15834.48 ± 1.5% | 26.39 | 1.00 | 1.08 | 320.27 |
| other: a line's first word, second text | 3716 | 2537.11 ± 0.2% | 589.24 ± 0.3% | 36.40 ± 0.2% | 1706.53 ± 0.4% | 62.24 ± 4.6% | refused | refused | 2537.87 ± 0.4% | 4.31 | 1.00 | 1.49 | 40.77 |
| other: fourteen octets before an x | 87 | 21615.41 ± 1.2% | 250.67 ± 0.5% | 7.86 ± 0.1% | 4049.15 ± 1.1% | 10.65 ± 0.2% | differs | 17.68 ± 0.0% | 21615.86 ± 4.0% | 86.23 | 1.00 | 5.34 | 2029.80 |
| other: a Greek word | 21815 | 518.84 ± 0.6% | 416.96 ± 0.2% | 41.87 ± 0.2% | 289.40 ± 0.3% | 43.83 ± 11.1% | differs | refused | 520.46 ± 0.6% | 1.24 | 1.00 | 1.79 | 11.84 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.65 ± 0.3% | 29.68 ± 0.2% | 1.03 ± 0.4% | 19.76 ± 0.2% | 2.78 ± 0.2% | differs | 3.99 ± 0.2% | 29.60 ± 0.2% | 1.00 | 1.00 | 1.50 | 10.67 |
| a UUID | 32895 | 24.84 ± 0.2% | 24.67 ± 0.2% | 0.86 ± 0.1% | 14.92 ± 0.2% | 3.10 ± 0.6% | 0.72 ± 0.6% | 3.60 ± 0.7% | 24.66 ± 0.3% | 1.01 | 1.01 | 1.66 | 8.01 |
| an IPv4 address | 33176 | 39.12 ± 0.8% | 39.14 ± 0.6% | 2.36 ± 0.2% | 29.06 ± 0.3% | 6.66 ± 0.2% | differs | 4.15 ± 0.1% | 39.08 ± 0.6% | 1.00 | 1.00 | 1.35 | 5.87 |
| a date and time | 32954 | 34.15 ± 0.4% | 34.34 ± 0.3% | 1.66 ± 0.2% | 21.15 ± 0.5% | 7.03 ± 0.2% | 1.25 ± 0.1% | 7.07 ± 0.0% | 34.24 ± 0.1% | 0.99 | 1.00 | 1.61 | 4.86 |
| a field path | 32606 | 33.03 ± 0.2% | 33.01 ± 0.3% | 1.16 ± 0.1% | 23.04 ± 0.1% | 3.50 ± 0.9% | differs | 2.90 ± 0.2% | 32.86 ± 0.3% | 1.00 | 1.01 | 1.43 | 9.43 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.30 ± 0.3% | 11.30 ± 0.3% | 11.24 ± 0.9% | 12.13 ± 0.2% | 4.95 ± 1.7% | 0.95 ± 0.2% | none | 11.35 ± 0.7% | 1.00 | 1.00 | 0.93 | 2.29 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 270.19 ± 1.1% | 270.01 ± 0.3% | 322.94 ± 0.3% | 86.03 ± 0.6% | 216.61 ± 1.3% | 508.87 ± 0.2% | 3740.41 ± 0.4% | 270.17 ± 0.2% | 1.00 | 1.00 | 3.14 | 1.25 |
| a UUID | 62 | 188.53 ± 0.3% | 188.44 ± 0.1% | 213.41 ± 0.3% | 45.91 ± 0.9% | 99.16 ± 0.8% | 206.10 ± 2.6% | 4452.22 ± 0.5% | 188.65 ± 0.2% | 1.00 | 1.00 | 4.11 | 1.90 |
| an IPv4 address | 29 | 430.32 ± 0.3% | 430.54 ± 0.4% | 577.73 ± 0.4% | 77.65 ± 0.8% | 130.32 ± 6.5% | 309.67 ± 1.1% | 7606.92 ± 0.3% | 430.79 ± 0.2% | 1.00 | 1.00 | 5.54 | 3.30 |
| a date and time | 56 | 288.94 ± 0.2% | 289.21 ± 0.3% | 349.26 ± 0.3% | 72.05 ± 0.2% | 134.29 ± 2.5% | 355.35 ± 2.4% | 4945.19 ± 0.5% | 289.18 ± 0.3% | 1.00 | 1.00 | 4.01 | 2.15 |
| a field path | 39 | 293.72 ± 0.2% | 292.71 ± 0.5% | 356.04 ± 0.3% | 78.89 ± 1.1% | 201.34 ± 0.8% | 537.95 ± 4.4% | 4811.47 ± 0.3% | 293.45 ± 0.6% | 1.00 | 1.00 | 3.72 | 1.46 |
| literal: a word | 7 | 599.47 ± 0.4% | 643.49 ± 0.4% | 1045.88 ± 0.1% | 503.15 ± 0.2% | 615.83 ± 2.6% | 1012.73 ± 0.7% | 29761.50 ± 0.1% | 600.02 ± 0.5% | 0.93 | 1.00 | 1.19 | 0.97 |
| literal: a word that is not there | 8 | 568.29 ± 0.3% | 611.79 ± 0.3% | 972.45 ± 0.1% | 460.93 ± 0.2% | 591.78 ± 1.6% | 952.69 ± 0.5% | 28532.50 ± 0.1% | 567.83 ± 0.4% | 0.93 | 1.00 | 1.23 | 0.96 |
| literal: one of four words | 26 | 241.53 ± 0.2% | 360.74 ± 0.5% | 462.69 ± 0.3% | 49.80 ± 0.7% | 238.29 ± 1.4% | 386.92 ± 0.5% | 15504.67 ± 0.1% | 241.91 ± 0.3% | 0.67 | 1.00 | 4.85 | 1.01 |
| literal: a word in any case | 11 | 453.39 ± 0.4% | 484.76 ± 0.7% | 681.59 ± 0.2% | 15.60 ± 0.3% | 644.75 ± 3.6% | refused | 23265.87 ± 0.7% | 453.46 ± 0.1% | 0.94 | 1.00 | 29.07 | 0.70 |
| literal: an href attribute | 12 | 313.57 ± 0.3% | 323.37 ± 0.4% | 401.17 ± 0.3% | 45.11 ± 1.0% | 490.54 ± 1.0% | 789.31 ± 0.5% | 21332.74 ± 0.1% | 313.16 ± 0.6% | 0.97 | 1.00 | 6.95 | 0.64 |
| literal: a word, second text | 10 | 515.36 ± 0.5% | 561.78 ± 0.6% | 856.74 ± 0.5% | 393.35 ± 0.7% | 531.15 ± 2.7% | 821.13 ± 0.6% | 26630.71 ± 0.1% | 516.29 ± 0.4% | 0.92 | 1.00 | 1.31 | 0.97 |
| class: two capitalized words | 23 | 453.95 ± 0.2% | 477.55 ± 1.1% | 664.93 ± 0.5% | 99.99 ± 0.4% | 500.43 ± 1.2% | 781.39 ± 1.3% | 6332.59 ± 0.0% | 454.58 ± 0.6% | 0.95 | 1.00 | 4.54 | 0.91 |
| class: a word that ends in ing | 9 | 571.35 ± 0.3% | 628.24 ± 0.6% | 1006.71 ± 0.1% | 133.49 ± 1.8% | 758.47 ± 1.5% | 1181.88 ± 0.6% | 15574.50 ± 0.1% | 572.13 ± 0.2% | 0.91 | 1.00 | 4.28 | 0.75 |
| class: a word in capitals | 16 | 546.00 ± 0.2% | 578.99 ± 0.1% | 876.56 ± 0.2% | 135.97 ± 0.6% | 751.16 ± 2.9% | 1091.41 ± 1.0% | 8294.49 ± 0.4% | 546.38 ± 0.2% | 0.94 | 1.00 | 4.02 | 0.73 |
| class: a number | 6 | 699.91 ± 0.2% | 753.83 ± 0.2% | 1333.67 ± 0.1% | 42.12 ± 0.5% | 1384.77 ± 1.5% | 2003.04 ± 1.8% | 22456.74 ± 0.2% | 699.75 ± 0.3% | 0.93 | 1.00 | 16.62 | 0.51 |
| class: two capitalized words, second text | 23 | 453.66 ± 0.6% | 477.32 ± 0.3% | 664.27 ± 0.6% | 102.88 ± 0.6% | 501.01 ± 1.9% | 796.59 ± 1.0% | 6332.27 ± 0.1% | 454.00 ± 0.5% | 0.95 | 1.00 | 4.41 | 0.91 |
| other: a word between two words | 13 | 510.84 ± 0.4% | 530.13 ± 0.3% | 774.93 ± 0.3% | 131.82 ± 0.9% | 500.07 ± 0.7% | 855.54 ± 0.8% | 14510.12 ± 0.1% | 510.58 ± 0.2% | 0.96 | 1.00 | 3.88 | 1.02 |
| other: a number before a unit, second text | 15 | 460.80 ± 0.3% | 503.95 ± 0.4% | 721.21 ± 0.4% | 39.51 ± 0.4% | 630.60 ± 1.0% | 955.44 ± 1.1% | 15056.53 ± 0.1% | 460.88 ± 0.3% | 0.91 | 1.00 | 11.66 | 0.73 |
| other: a heading's start tag | 13 | 332.33 ± 0.4% | 337.19 ± 0.3% | 421.96 ± 0.3% | 43.80 ± 0.4% | 625.91 ± 1.6% | 901.30 ± 0.4% | 17781.63 ± 0.1% | 331.79 ± 0.3% | 0.99 | 1.00 | 7.59 | 0.53 |
| other: a whole word | 11 | 535.03 ± 0.3% | 569.63 ± 0.5% | 862.20 ± 0.4% | 119.50 ± 0.9% | 556.62 ± 2.8% | 854.69 ± 1.6% | 26201.15 ± 0.3% | 534.60 ± 0.1% | 0.94 | 1.00 | 4.48 | 0.96 |
| other: a line's first word, second text | 17 | 533.35 ± 0.9% | 568.19 ± 0.2% | 858.88 ± 0.6% | 128.08 ± 0.3% | 705.10 ± 7.4% | refused | refused | 534.53 ± 0.8% | 0.94 | 1.00 | 4.16 | 0.76 |
| other: fourteen octets before an x | 16 | 104.92 ± 1.1% | 150.76 ± 1.5% | 165.96 ± 0.4% | 15.02 ± 0.4% | 452.63 ± 1.9% | 445.53 ± 1.1% | 12634.20 ± 0.1% | 105.16 ± 1.1% | 0.70 | 1.00 | 6.99 | 0.23 |
| other: a Greek word | 8 | 522.19 ± 0.3% | 662.18 ± 0.4% | 1089.67 ± 0.1% | 58.67 ± 0.5% | 1369.82 ± 9.0% | 1888.04 ± 0.4% | refused | 522.23 ± 0.5% | 0.79 | 1.00 | 8.90 | 0.38 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17164.84 ± 1.0% | not timed | not timed | 16009.82 ± 0.7% | 1934.93 ± 13.7% | not timed | not timed | 17147.15 ± 0.6% | | 1.00 | 1.07 | 8.87 |
| 01-literal/sherlock-casei-en | 522 | 11792.92 ± 2.0% | not timed | not timed | 3581.46 ± 0.3% | 32.37 ± 5.4% | not timed | not timed | 11778.82 ± 1.0% | | 1.00 | 3.29 | 364.33 |
| 01-literal/sherlock-ru | 724 | 17968.95 ± 0.5% | not timed | not timed | 17216.83 ± 1.0% | 1467.10 ± 14.9% | not timed | not timed | 17974.08 ± 0.1% | | 1.00 | 1.04 | 12.25 |
| 01-literal/sherlock-casei-ru | 746 | 6170.42 ± 0.2% | not timed | not timed | 3319.48 ± 0.1% | 31.70 ± 1.1% | not timed | not timed | 6179.33 ± 0.2% | | 1.00 | 1.86 | 194.67 |
| 01-literal/sherlock-zh | 30 | 18358.02 ± 0.7% | not timed | not timed | 18727.63 ± 1.1% | 2655.58 ± 6.0% | not timed | not timed | 18337.21 ± 0.5% | | 1.00 | 0.98 | 6.91 |
| 02-literal-alternate/sherlock-en | 714 | 6126.01 ± 0.8% | not timed | not timed | 3920.29 ± 0.4% | 16.64 ± 0.2% | not timed | not timed | 6128.57 ± 0.3% | | 1.00 | 1.56 | 368.24 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1977.68 ± 0.9% | not timed | not timed | 698.04 ± 0.3% | 11.05 ± 0.2% | not timed | not timed | 1982.80 ± 0.8% | | 1.00 | 2.83 | 178.92 |
| 02-literal-alternate/sherlock-ru | 899 | 5563.66 ± 0.1% | not timed | not timed | 3244.87 ± 0.1% | 22.66 ± 0.1% | not timed | not timed | 5570.23 ± 0.2% | | 1.00 | 1.71 | 245.52 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2053.46 ± 1.0% | not timed | not timed | 1232.86 ± 0.4% | 9.15 ± 0.2% | not timed | not timed | 2054.91 ± 0.6% | | 1.00 | 1.67 | 224.51 |
| 02-literal-alternate/sherlock-zh | 207 | 7342.99 ± 0.2% | not timed | not timed | 4166.68 ± 0.1% | 31.58 ± 0.1% | not timed | not timed | 7334.10 ± 0.3% | | 1.00 | 1.76 | 232.51 |
| 03-date/ascii | 111817 | 132.07 ± 0.9% | not timed | not timed | 95.84 ± 0.2% | 0.20 ± 1.5% | not timed | not timed | 132.77 ± 0.8% | | 0.99 | 1.38 | 662.47 |
| 04-ruff-noqa/real | 84 | 444.51 ± 0.1% | not timed | not timed | 483.54 ± 0.1% | 19.56 ± 1.6% | not timed | not timed | 445.11 ± 0.3% | | 1.00 | 0.92 | 22.73 |
| 04-ruff-noqa/tweaked | 44 | 842.62 ± 0.1% | not timed | not timed | 468.53 ± 0.1% | 365.15 ± 0.9% | not timed | not timed | 841.92 ± 0.0% | | 1.00 | 1.80 | 2.31 |
| 05-lexer-veryl/single | 124800 | 5.89 ± 3.1% | not timed | not timed | 5.40 ± 0.1% | 0.20 ± 3.6% | not timed | not timed | 5.89 ± 0.4% | | 1.00 | 1.09 | 28.92 |
| 06-cloud-flare-redos/original | 107 | 445.18 ± 0.3% | not timed | not timed | 214.25 ± 0.5% | 24.90 ± 0.5% | not timed | not timed | 444.85 ± 0.1% | | 1.00 | 2.08 | 17.88 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.41 ± 0.1% | not timed | not timed | 228.01 ± 0.2% | 26.82 ± 0.4% | not timed | not timed | 445.23 ± 0.2% | | 1.00 | 1.96 | 16.65 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.72 ± 0.1% | not timed | not timed | 257.28 ± 0.1% | 28.87 ± 0.1% | not timed | not timed | 627.89 ± 0.1% | | 1.00 | 2.44 | 21.74 |
| 07-unicode-character-data/parse-line | 558784 | 235.09 ± 0.6% | not timed | not timed | 184.25 ± 1.3% | 42.86 ± 2.7% | not timed | not timed | 237.70 ± 0.9% | | 0.99 | 1.28 | 5.48 |
| 08-words/all-english | 56691 | 123.66 ± 0.7% | not timed | not timed | 82.80 ± 0.1% | 11.72 ± 4.9% | not timed | not timed | 124.70 ± 0.5% | | 0.99 | 1.49 | 10.55 |
| 08-words/long-english | 839 | 616.04 ± 0.4% | not timed | not timed | 595.13 ± 0.1% | 32.37 ± 9.1% | not timed | not timed | 616.99 ± 1.3% | | 1.00 | 1.04 | 19.03 |
| 09-aws-keys/full | 0 | 1000.35 ± 0.2% | not timed | not timed | 506.18 ± 0.1% | 64.60 ± 0.3% | not timed | not timed | 1000.93 ± 0.1% | | 1.00 | 1.98 | 15.48 |
| 09-aws-keys/quick | 0 | 962.06 ± 0.1% | not timed | not timed | 987.06 ± 0.2% | 418.67 ± 1.2% | not timed | not timed | 963.54 ± 0.1% | | 1.00 | 0.97 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 578.80 ± 1.9% | not timed | not timed | 517.64 ± 0.4% | 19.49 ± 0.4% | not timed | not timed | 579.89 ± 1.5% | | 1.00 | 1.12 | 29.69 |
| 10-bounded-repeat/letters-ru | 3475 | 507.36 ± 1.2% | not timed | not timed | 477.64 ± 0.1% | 22.32 ± 16.9% | not timed | not timed | 509.39 ± 1.3% | | 1.00 | 1.06 | 22.73 |
| 10-bounded-repeat/context | 53 | 107.77 ± 2.1% | not timed | not timed | 65.84 ± 0.4% | 19.84 ± 0.1% | not timed | not timed | 107.70 ± 2.2% | | 1.00 | 1.64 | 5.43 |
| 10-bounded-repeat/capitals | 11 | 635.55 ± 8.3% | not timed | not timed | 616.62 ± 0.1% | 36.62 ± 0.0% | not timed | not timed | 637.51 ± 8.2% | | 1.00 | 1.03 | 17.36 |
| 11-unstructured-to-json/extract | 600 | 90.73 ± 0.2% | not timed | not timed | 78.51 ± 0.1% | 49.01 ± 0.7% | not timed | not timed | 90.68 ± 0.2% | | 1.00 | 1.16 | 1.85 |
| 12-dictionary/single | 1 | 559.38 ± 1.6% | not timed | not timed | 560.30 ± 0.1% | 0.40 ± 0.1% | not timed | not timed | 561.17 ± 1.3% | | 1.00 | 1.00 | 1397.89 |
| 14-quadratic/1x | 100 | 22.59 ± 1.9% | not timed | not timed | 10.03 ± 0.2% | 0.98 ± 2.6% | not timed | not timed | 22.56 ± 1.5% | | 1.00 | 2.25 | 23.04 |
| 14-quadratic/2x | 200 | 20.10 ± 1.1% | not timed | not timed | 5.55 ± 0.1% | 0.53 ± 1.5% | not timed | not timed | 20.00 ± 0.7% | | 1.01 | 3.62 | 37.89 |
| 14-quadratic/10x | 1000 | 12.42 ± 0.8% | not timed | not timed | 1.21 ± 0.0% | 0.12 ± 2.1% | not timed | not timed | 12.38 ± 0.6% | | 1.00 | 10.26 | 107.88 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.13 ± 2.2% | not timed | not timed | 0.34 ± 0.7% | 0.54 ± 4.5% | not timed | not timed | 1.14 ± 0.4% | | 0.99 | 3.28 | 2.08 |
| 04-ruff-noqa/compile-real | 1 | 119.21 ± 0.6% | not timed | not timed | 13.72 ± 0.9% | 138.48 ± 3.2% | not timed | not timed | 119.25 ± 1.1% | | 1.00 | 8.69 | 0.86 |
| 05-lexer-veryl/compile-single | 1 | 15.01 ± 1.6% | not timed | not timed | 2.55 ± 1.1% | 6.46 ± 2.9% | not timed | not timed | 14.98 ± 1.9% | | 1.00 | 5.89 | 2.32 |
| 07-unicode-character-data/compile | 1 | 123.69 ± 1.5% | not timed | not timed | 25.88 ± 0.3% | 35.87 ± 8.4% | not timed | not timed | 123.65 ± 1.4% | | 1.00 | 4.78 | 3.45 |
| 09-aws-keys/compile-full | 1 | 56.35 ± 0.3% | not timed | not timed | 8.25 ± 0.7% | 23.28 ± 1.3% | not timed | not timed | 56.44 ± 0.5% | | 1.00 | 6.83 | 2.42 |
| 09-aws-keys/compile-quick | 1 | 200.66 ± 0.2% | not timed | not timed | 46.53 ± 0.4% | 134.84 ± 2.9% | not timed | not timed | 200.61 ± 1.2% | | 1.00 | 4.31 | 1.49 |
| 10-bounded-repeat/compile-context | 1 | 69.50 ± 0.5% | not timed | not timed | 11.10 ± 0.4% | 16.11 ± 3.2% | not timed | not timed | 69.21 ± 1.2% | | 1.00 | 6.26 | 4.31 |
| 10-bounded-repeat/compile-capitals | 1 | 82.37 ± 3.6% | not timed | not timed | 8.08 ± 0.1% | 23.83 ± 1.1% | not timed | not timed | 82.10 ± 3.0% | | 1.00 | 10.19 | 3.46 |
| 11-unstructured-to-json/compile | 1 | 191.39 ± 1.4% | not timed | not timed | 41.48 ± 0.4% | 68.05 ± 2.1% | not timed | not timed | 194.02 ± 0.7% | | 0.99 | 4.61 | 2.81 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.6% | not timed | not timed | 0.07 ± 0.8% | 0.10 ± 21.6% | not timed | not timed | 0.35 ± 0.4% | | 1.00 | 5.06 | 3.51 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.84 ± 5.1% | not timed | not timed | 6.70 ± 0.3% | 0.60 ± 20.4% | not timed | not timed | 7.84 ± 0.4% | | 1.00 | 1.17 | 13.06 |
| dictionary/search/english-10 | 690 | 427.03 ± 7.3% | not timed | not timed | 165.07 ± 0.5% | 0.00 ± 0.2% | not timed | not timed | 425.78 ± 6.9% | | 1.00 | 2.59 | 151954.82 |
| dictionary/search/english-15 | 15 | 560.17 ± 1.5% | not timed | not timed | 560.85 ± 0.1% | 0.37 ± 0.4% | not timed | not timed | 561.30 ± 1.6% | | 1.00 | 1.00 | 1514.27 |
| folly/awyer-inn-busted | 1 | 21099.36 ± 0.1% | not timed | not timed | 143.49 ± 0.0% | 43.91 ± 0.1% | not timed | not timed | 21175.04 ± 0.0% | | 1.00 | 147.05 | 480.48 |
| folly/literal-never-match-rare | 0 | 21065.50 ± 0.3% | not timed | not timed | 19861.93 ± 0.2% | 40743.49 ± 0.1% | not timed | not timed | 21080.26 ± 0.3% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12781.81 ± 3.0% | not timed | not timed | 19822.97 ± 0.2% | 2208.46 ± 0.2% | not timed | not timed | 12818.40 ± 2.8% | | 1.00 | 0.64 | 5.79 |
| folly/literal-never-match-tricksy | 1 | 8968.80 ± 0.1% | not timed | not timed | 4411.53 ± 0.3% | 3049.42 ± 0.0% | not timed | not timed | 8984.16 ± 0.1% | | 1.00 | 2.03 | 2.94 |
| grep/every-line | 239963 | 1307.70 ± 0.5% | not timed | not timed | 954.83 ± 1.2% | 364.79 ± 16.6% | not timed | not timed | 1311.36 ± 0.6% | | 1.00 | 1.37 | 3.58 |
| grep/long-words-ascii | 5073 | 526.92 ± 0.4% | not timed | not timed | 470.68 ± 0.1% | 46.36 ± 6.3% | not timed | not timed | 525.62 ± 0.1% | | 1.00 | 1.12 | 11.37 |
| imported/leipzig/twain | 811 | 18836.96 ± 0.6% | not timed | not timed | 19506.19 ± 1.0% | 11932.71 ± 8.8% | not timed | not timed | 18913.49 ± 0.5% | | 1.00 | 0.97 | 1.58 |
| imported/leipzig/twain-insensitive | 965 | 9580.10 ± 15.6% | not timed | not timed | 4240.95 ± 0.9% | 37.76 ± 0.4% | not timed | not timed | 9701.26 ± 1.8% | | 0.99 | 2.26 | 253.74 |
| imported/leipzig/shing | 1540 | 14238.20 ± 3.3% | not timed | not timed | 13363.80 ± 16.4% | 34.08 ± 0.1% | not timed | not timed | 14616.98 ± 23.5% | | 0.97 | 1.07 | 417.74 |
| imported/leipzig/huck-saw | 262 | 8137.73 ± 2.5% | not timed | not timed | 5557.50 ± 0.6% | 31.75 ± 0.1% | not timed | not timed | 8269.65 ± 3.5% | | 0.98 | 1.46 | 256.31 |
| imported/leipzig/word-ending-nn | 262 | 602.00 ± 0.3% | not timed | not timed | 615.72 ± 0.1% | 24.77 ± 0.3% | not timed | not timed | 603.94 ± 0.1% | | 1.00 | 0.98 | 24.31 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10132.90 ± 3.2% | not timed | not timed | 4470.32 ± 0.6% | 11.50 ± 1.1% | not timed | not timed | 10206.60 ± 5.2% | | 0.99 | 2.27 | 881.32 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7771.79 ± 2.1% | not timed | not timed | 5472.80 ± 0.1% | 16.91 ± 0.1% | not timed | not timed | 7829.77 ± 2.7% | | 0.99 | 1.42 | 459.69 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4178.69 ± 0.5% | not timed | not timed | 422.54 ± 1.1% | 11.06 ± 0.1% | not timed | not timed | 4154.29 ± 1.5% | | 1.01 | 9.89 | 377.80 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7236.80 ± 2.0% | not timed | not timed | 614.73 ± 0.1% | 11.13 ± 0.1% | not timed | not timed | 7261.40 ± 4.3% | | 1.00 | 11.77 | 650.10 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7033.18 ± 3.1% | not timed | not timed | 615.12 ± 0.1% | 9.72 ± 0.1% | not timed | not timed | 7045.49 ± 4.7% | | 1.00 | 11.43 | 723.73 |
| imported/leipzig/tom-river | 2 | 6405.15 ± 2.3% | not timed | not timed | 5114.51 ± 28.0% | 30.85 ± 0.3% | not timed | not timed | 6461.26 ± 42.2% | | 0.99 | 1.25 | 207.61 |
| imported/leipzig/ing | 78424 | 602.00 ± 0.7% | not timed | not timed | 570.48 ± 0.1% | 28.31 ± 2.9% | not timed | not timed | 601.54 ± 1.0% | | 1.00 | 1.06 | 21.27 |
| imported/leipzig/ing-whitespace | 55248 | 1929.88 ± 0.7% | not timed | not timed | 2057.17 ± 0.3% | 20.52 ± 2.7% | not timed | not timed | 1930.21 ± 1.0% | | 1.00 | 0.94 | 94.04 |
| imported/leipzig/awyer-inn | 209 | 6337.97 ± 1.0% | not timed | not timed | 4258.29 ± 0.6% | 22.67 ± 0.0% | not timed | not timed | 6337.91 ± 1.1% | | 1.00 | 1.49 | 279.63 |
| imported/leipzig/quotes-bounded | 8886 | 2377.25 ± 1.1% | not timed | not timed | 2958.71 ± 1.2% | 38.17 ± 0.2% | not timed | not timed | 2351.72 ± 0.8% | | 1.01 | 0.80 | 62.27 |
| imported/leipzig/non-ascii-alternate | 2 | 12679.07 ± 3.9% | not timed | not timed | 5644.29 ± 0.4% | 50.73 ± 0.1% | not timed | not timed | 12757.70 ± 2.4% | | 0.99 | 2.25 | 249.91 |
| imported/leipzig/math-symbols | 69 | 1986.82 ± 0.4% | not timed | not timed | 614.61 ± 0.1% | 36.52 ± 0.3% | not timed | not timed | 1985.49 ± 0.8% | | 1.00 | 3.23 | 54.40 |
| imported/leipzig/bounded-strings-ending-z | 0 | 571.72 ± 0.2% | not timed | not timed | 616.22 ± 0.0% | 22.46 ± 0.1% | not timed | not timed | 575.23 ± 0.1% | | 0.99 | 0.93 | 25.46 |
| imported/lh3lh3-reb/uri | 17549 | 916.32 ± 0.1% | not timed | not timed | 1063.58 ± 0.2% | 28.12 ± 2.2% | not timed | not timed | 917.27 ± 0.1% | | 1.00 | 0.86 | 32.59 |
| imported/lh3lh3-reb/email | 15057 | 1320.48 ± 0.2% | not timed | not timed | 1164.11 ± 0.3% | 31.01 ± 2.4% | not timed | not timed | 1323.11 ± 0.1% | | 1.00 | 1.13 | 42.58 |
| imported/lh3lh3-reb/date | 668 | 1101.36 ± 0.2% | not timed | not timed | 1037.55 ± 0.4% | 51.34 ± 3.8% | not timed | not timed | 1102.17 ± 0.3% | | 1.00 | 1.06 | 21.45 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 656.97 ± 1.7% | not timed | not timed | 424.46 ± 0.2% | 15.82 ± 1.3% | not timed | not timed | 657.08 ± 1.3% | | 1.00 | 1.55 | 41.52 |
| imported/mariomka/email | 92 | 23504.98 ± 0.8% | not timed | not timed | 29575.67 ± 0.5% | 32.83 ± 0.1% | not timed | not timed | 23609.91 ± 1.2% | | 1.00 | 0.79 | 715.94 |
| imported/mariomka/uri | 5301 | 5572.99 ± 1.1% | not timed | not timed | 6088.41 ± 0.4% | 32.75 ± 0.6% | not timed | not timed | 5600.67 ± 1.5% | | 1.00 | 0.92 | 170.15 |
| imported/mariomka/ip | 5 | 2564.10 ± 3.2% | not timed | not timed | 2954.90 ± 0.2% | 21.08 ± 0.4% | not timed | not timed | 2561.92 ± 3.8% | | 1.00 | 0.87 | 121.65 |
| imported/rsc/no-exponential | 0 | 603.87 ± 0.4% | not timed | not timed | 325.89 ± 0.6% | 23.87 ± 0.4% | not timed | not timed | 608.84 ± 0.1% | | 0.99 | 1.85 | 25.30 |
| imported/rsc/literal | 1 | 2402.13 ± 8.1% | not timed | not timed | 1635.17 ± 3.1% | 191.34 ± 18.3% | not timed | not timed | 2407.61 ± 12.8% | | 1.00 | 1.47 | 12.55 |
| imported/rsc/not-literal | 2 | 875.56 ± 2.3% | not timed | not timed | 731.23 ± 0.4% | 46.33 ± 9.7% | not timed | not timed | 877.33 ± 0.5% | | 1.00 | 1.20 | 18.90 |
| imported/rsc/match-class | 1 | 1723.17 ± 0.7% | not timed | not timed | 1613.26 ± 0.4% | 58.49 ± 6.7% | not timed | not timed | 1724.44 ± 2.7% | | 1.00 | 1.07 | 29.46 |
| imported/rsc/match-class-in-range | 1 | 1724.71 ± 0.4% | not timed | not timed | 2386.80 ± 2.3% | 60.01 ± 7.9% | not timed | not timed | 1725.31 ± 0.3% | | 1.00 | 0.72 | 28.74 |
| imported/rsc/match-class-unicode | 1 | 552.92 ± 1.9% | not timed | not timed | 508.43 ± 0.1% | 72.47 ± 7.6% | not timed | not timed | 551.50 ± 0.5% | | 1.00 | 1.09 | 7.63 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1444.80 ± 0.2% | not timed | not timed | 948.41 ± 0.1% | 228.47 ± 0.7% | not timed | not timed | 1443.32 ± 0.1% | | 1.00 | 1.52 | 6.32 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21638.50 ± 0.1% | not timed | not timed | 14425.92 ± 0.0% | 3427.43 ± 0.9% | not timed | not timed | 21662.42 ± 0.1% | | 1.00 | 1.50 | 6.31 |
| imported/rsc/anchored-literal-short-match | 4 | 718.37 ± 2.2% | not timed | not timed | 484.38 ± 0.3% | 82.16 ± 8.9% | not timed | not timed | 719.16 ± 1.9% | | 1.00 | 1.48 | 8.74 |
| imported/rsc/anchored-literal-long-match | 4 | 10750.84 ± 1.9% | not timed | not timed | 7423.65 ± 0.2% | 1245.51 ± 3.8% | not timed | not timed | 10800.63 ± 1.9% | | 1.00 | 1.45 | 8.63 |
| imported/rsc/one-pass-short | 17 | 426.31 ± 6.8% | not timed | not timed | 216.62 ± 0.2% | 29.94 ± 11.3% | not timed | not timed | 424.94 ± 1.6% | | 1.00 | 1.97 | 14.24 |
| imported/rsc/one-pass-short-not | 17 | 280.57 ± 2.6% | not timed | not timed | 228.15 ± 0.1% | 32.42 ± 11.0% | not timed | not timed | 278.67 ± 1.9% | | 1.01 | 1.23 | 8.65 |
| imported/rsc/one-pass-long-prefix | 26 | 377.72 ± 2.1% | not timed | not timed | 284.36 ± 0.1% | 97.10 ± 13.5% | not timed | not timed | 385.24 ± 1.1% | | 0.98 | 1.33 | 3.89 |
| imported/rsc/one-pass-long-prefix-not | 26 | 381.11 ± 2.1% | not timed | not timed | 282.31 ± 0.1% | 63.88 ± 14.7% | not timed | not timed | 381.86 ± 6.4% | | 1.00 | 1.35 | 5.97 |
| imported/rsc/long-needle1 | 31 | 21899.76 ± 0.1% | not timed | not timed | 20125.85 ± 0.1% | 3.75 ± 0.2% | not timed | not timed | 21910.81 ± 0.1% | | 1.00 | 1.09 | 5836.68 |
| imported/rsc/long-needle2 | 31 | 22088.77 ± 0.0% | not timed | not timed | 216.47 ± 0.3% | 3.77 ± 0.3% | not timed | not timed | 22086.03 ± 0.1% | | 1.00 | 102.04 | 5866.52 |
| imported/rsc/easy0-32 | 26 | 1393.61 ± 1.8% | not timed | not timed | 1584.32 ± 1.6% | 148.26 ± 20.2% | not timed | not timed | 1405.01 ± 0.1% | | 0.99 | 0.88 | 9.40 |
| imported/rsc/easy0-1k | 26 | 12851.77 ± 1.7% | not timed | not timed | 12579.09 ± 0.9% | 2305.69 ± 14.2% | not timed | not timed | 12845.58 ± 0.1% | | 1.00 | 1.02 | 5.57 |
| imported/rsc/easy0-32k | 26 | 22691.92 ± 0.1% | not timed | not timed | 20347.51 ± 0.1% | 18754.48 ± 0.1% | not timed | not timed | 22705.73 ± 0.0% | | 1.00 | 1.12 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21197.51 ± 2.3% | not timed | not timed | 19443.48 ± 2.1% | 36019.65 ± 3.3% | not timed | not timed | 21158.78 ± 1.5% | | 1.00 | 1.09 | 0.59 |
| imported/rsc/easy1-32 | 19 | 796.78 ± 2.3% | not timed | not timed | 640.98 ± 0.3% | 129.82 ± 15.2% | not timed | not timed | 795.73 ± 2.4% | | 1.00 | 1.24 | 6.14 |
| imported/rsc/easy1-1k | 19 | 16442.56 ± 0.1% | not timed | not timed | 13136.89 ± 0.2% | 2465.75 ± 16.5% | not timed | not timed | 16363.08 ± 2.1% | | 1.00 | 1.25 | 6.67 |
| imported/rsc/easy1-32k | 19 | 513187.55 ± 2.4% | not timed | not timed | 409995.69 ± 0.4% | 20481.46 ± 27.8% | not timed | not timed | 512983.97 ± 0.2% | | 1.00 | 1.25 | 25.06 |
| imported/rsc/easy1-1mb | 19 | 16525344.48 ± 0.2% | not timed | not timed | 13115573.80 ± 0.2% | 38777.40 ± 3.2% | not timed | not timed | 16453853.96 ± 0.2% | | 1.00 | 1.26 | 426.16 |
| imported/rsc/medium-32 | 27 | 773.95 ± 0.7% | not timed | not timed | 643.05 ± 0.5% | 69.78 ± 13.0% | not timed | not timed | 782.67 ± 2.1% | | 0.99 | 1.20 | 11.09 |
| imported/rsc/medium-1k | 27 | 13807.51 ± 0.5% | not timed | not timed | 11408.78 ± 0.1% | 72.27 ± 0.1% | not timed | not timed | 13949.30 ± 0.4% | | 0.99 | 1.21 | 191.05 |
| imported/rsc/medium-32k | 27 | 430968.85 ± 0.2% | not timed | not timed | 355283.38 ± 0.7% | 48.71 ± 0.1% | not timed | not timed | 435557.92 ± 0.1% | | 0.99 | 1.21 | 8847.20 |
| imported/rsc/medium-1mb | 27 | 13782850.51 ± 0.3% | not timed | not timed | 11368531.86 ± 0.2% | 48.70 ± 0.3% | not timed | not timed | 13953034.58 ± 0.1% | | 0.99 | 1.21 | 283044.25 |
| imported/rsc/hard-32 | 58 | 423.91 ± 0.2% | not timed | not timed | 368.24 ± 0.1% | 49.47 ± 8.6% | not timed | not timed | 415.73 ± 2.7% | | 1.02 | 1.15 | 8.57 |
| imported/rsc/hard-1k | 27 | 13544.19 ± 0.1% | not timed | not timed | 11531.38 ± 0.4% | 40.64 ± 0.1% | not timed | not timed | 13295.25 ± 0.4% | | 1.02 | 1.17 | 333.28 |
| imported/rsc/hard-32k | 27 | 423009.01 ± 0.0% | not timed | not timed | 362998.10 ± 0.2% | 29.38 ± 0.1% | not timed | not timed | 419850.12 ± 0.2% | | 1.01 | 1.17 | 14399.12 |
| imported/rsc/hard-1mb | 51 | 8446338.75 ± 0.1% | not timed | not timed | 7312095.60 ± 0.2% | 29.43 ± 0.1% | not timed | not timed | 8391968.12 ± 0.2% | | 1.01 | 1.16 | 286978.11 |
| imported/rsc/reallyhard0-32 | 58 | 268.40 ± 0.3% | not timed | not timed | 202.10 ± 0.5% | 49.71 ± 6.9% | not timed | not timed | 267.79 ± 3.0% | | 1.00 | 1.33 | 5.40 |
| imported/rsc/reallyhard0-1k | 27 | 585.28 ± 0.6% | not timed | not timed | 585.22 ± 0.2% | 40.84 ± 0.1% | not timed | not timed | 581.24 ± 0.2% | | 1.01 | 1.00 | 14.33 |
| imported/rsc/reallyhard0-32k | 27 | 602.98 ± 0.3% | not timed | not timed | 617.78 ± 0.0% | 29.41 ± 0.1% | not timed | not timed | 600.04 ± 0.3% | | 1.00 | 0.98 | 20.50 |
| imported/rsc/reallyhard0-1mb | 51 | 566.09 ± 0.4% | not timed | not timed | 618.03 ± 0.2% | 29.41 ± 0.1% | not timed | not timed | 571.02 ± 0.4% | | 0.99 | 0.92 | 19.25 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.98 ± 1.9% | not timed | not timed | 197.07 ± 0.7% | 60.54 ± 8.7% | not timed | not timed | 291.56 ± 5.2% | | 1.00 | 1.48 | 4.82 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6906.03 ± 0.1% | not timed | not timed | 6000.59 ± 0.1% | 31.63 ± 0.8% | not timed | not timed | 6928.07 ± 0.1% | | 1.00 | 1.15 | 218.31 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21734.46 ± 0.0% | not timed | not timed | 19236.21 ± 0.0% | 24.71 ± 0.7% | not timed | not timed | 21752.93 ± 0.1% | | 1.00 | 1.13 | 879.51 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21280.43 ± 2.1% | not timed | not timed | 19545.39 ± 1.0% | 25.17 ± 0.9% | not timed | not timed | 21323.30 ± 1.3% | | 1.00 | 1.09 | 845.35 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.75 ± 1.7% | not timed | not timed | 212.66 ± 0.4% | 61.30 ± 10.9% | not timed | not timed | 285.53 ± 1.8% | | 1.00 | 1.34 | 4.64 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5856.09 ± 0.1% | not timed | not timed | 6190.09 ± 0.2% | 34.42 ± 2.5% | not timed | not timed | 5870.15 ± 0.2% | | 1.00 | 0.95 | 170.13 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 20950.83 ± 0.1% | not timed | not timed | 19248.32 ± 0.1% | 24.96 ± 1.4% | not timed | not timed | 21127.91 ± 0.0% | | 0.99 | 1.09 | 839.54 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20952.47 ± 2.9% | not timed | not timed | 19168.24 ± 2.1% | 24.98 ± 2.8% | not timed | not timed | 20926.65 ± 1.3% | | 1.00 | 1.09 | 838.93 |
| imported/sherlock/name-sherlock | 776 | 19596.54 ± 2.1% | not timed | not timed | 18476.40 ± 0.4% | 10105.15 ± 22.6% | not timed | not timed | 19581.36 ± 4.9% | | 1.00 | 1.06 | 1.94 |
| imported/sherlock/name-holmes | 2766 | 14544.98 ± 1.6% | not timed | not timed | 15473.78 ± 0.4% | 3186.37 ± 1.7% | not timed | not timed | 14719.90 ± 1.5% | | 0.99 | 0.94 | 4.56 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19571.49 ± 1.9% | not timed | not timed | 18416.40 ± 0.9% | 8047.83 ± 52.5% | not timed | not timed | 19616.73 ± 2.2% | | 1.00 | 1.06 | 2.43 |
| imported/sherlock/name-sherlock-casei | 816 | 15399.02 ± 0.2% | not timed | not timed | 4013.23 ± 0.1% | 32.54 ± 0.8% | not timed | not timed | 15400.84 ± 0.4% | | 1.00 | 3.84 | 473.29 |
| imported/sherlock/name-holmes-casei | 2802 | 9299.03 ± 5.9% | not timed | not timed | 3313.63 ± 0.1% | 37.26 ± 0.9% | not timed | not timed | 9316.27 ± 1.6% | | 1.00 | 2.81 | 249.55 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12272.77 ± 0.5% | not timed | not timed | 3942.95 ± 0.1% | 32.48 ± 0.2% | not timed | not timed | 12276.55 ± 0.5% | | 1.00 | 3.11 | 377.80 |
| imported/sherlock/name-whitespace | 1461 | 15256.91 ± 1.8% | not timed | not timed | 14516.82 ± 0.1% | 6434.07 ± 20.6% | not timed | not timed | 15272.53 ± 1.6% | | 1.00 | 1.05 | 2.37 |
| imported/sherlock/name-alt1 | 1142 | 11600.51 ± 0.3% | not timed | not timed | 16545.66 ± 1.1% | 4144.93 ± 25.6% | not timed | not timed | 11609.71 ± 3.1% | | 1.00 | 0.70 | 2.80 |
| imported/sherlock/name-alt2 | 3542 | 8860.75 ± 0.3% | not timed | not timed | 3826.31 ± 0.2% | 31.13 ± 0.1% | not timed | not timed | 8866.20 ± 0.2% | | 1.00 | 2.32 | 284.64 |
| imported/sherlock/name-alt3 | 4507 | 5545.54 ± 0.4% | not timed | not timed | 3623.95 ± 0.2% | 9.74 ± 4.2% | not timed | not timed | 5556.79 ± 0.4% | | 1.00 | 1.53 | 569.29 |
| imported/sherlock/name-alt3-casei | 4593 | 1526.58 ± 2.4% | not timed | not timed | 285.81 ± 0.2% | 6.44 ± 0.1% | not timed | not timed | 1521.12 ± 1.9% | | 1.00 | 5.34 | 236.88 |
| imported/sherlock/name-alt4 | 3686 | 6387.64 ± 0.3% | not timed | not timed | 3798.20 ± 0.3% | 31.36 ± 0.1% | not timed | not timed | 6391.00 ± 0.2% | | 1.00 | 1.68 | 203.68 |
| imported/sherlock/name-alt4-casei | 4254 | 2796.79 ± 2.6% | not timed | not timed | 2590.95 ± 0.2% | 19.83 ± 0.2% | not timed | not timed | 2805.64 ± 1.2% | | 1.00 | 1.08 | 141.07 |
| imported/sherlock/name-alt5 | 4028 | 6349.46 ± 0.2% | not timed | not timed | 3742.27 ± 0.2% | 21.84 ± 0.1% | not timed | not timed | 6354.92 ± 0.2% | | 1.00 | 1.70 | 290.75 |
| imported/sherlock/name-alt5-casei | 4104 | 3489.85 ± 1.8% | not timed | not timed | 2230.73 ± 0.1% | 14.32 ± 0.1% | not timed | not timed | 3495.63 ± 0.7% | | 1.00 | 1.56 | 243.76 |
| imported/sherlock/no-match-uncommon | 0 | 21546.70 ± 0.6% | not timed | not timed | 19556.09 ± 0.9% | 35187.09 ± 1.3% | not timed | not timed | 21535.70 ± 0.6% | | 1.00 | 1.10 | 0.61 |
| imported/sherlock/no-match-common | 0 | 19345.69 ± 0.5% | not timed | not timed | 19429.29 ± 0.8% | 1275.60 ± 0.4% | not timed | not timed | 19378.97 ± 0.3% | | 1.00 | 1.00 | 15.17 |
| imported/sherlock/no-match-really-common | 0 | 15199.18 ± 0.5% | not timed | not timed | 18640.76 ± 0.7% | 1274.75 ± 1.4% | not timed | not timed | 15233.83 ± 0.4% | | 1.00 | 0.82 | 11.92 |
| imported/sherlock/the-lower | 21654 | 2216.07 ± 0.7% | not timed | not timed | 2318.44 ± 0.3% | 241.48 ± 15.9% | not timed | not timed | 2230.76 ± 2.3% | | 0.99 | 0.96 | 9.18 |
| imported/sherlock/the-upper | 2223 | 12003.76 ± 2.0% | not timed | not timed | 13505.99 ± 0.2% | 2693.23 ± 2.6% | not timed | not timed | 12160.61 ± 1.9% | | 0.99 | 0.89 | 4.46 |
| imported/sherlock/the-casei | 23961 | 1931.97 ± 1.2% | not timed | not timed | 1313.84 ± 0.5% | 34.67 ± 39.4% | not timed | not timed | 1932.88 ± 0.2% | | 1.00 | 1.47 | 55.72 |
| imported/sherlock/everything-greedy | 581881 | 279.67 ± 0.2% | not timed | not timed | 165.27 ± 0.2% | 28.95 ± 32.5% | not timed | not timed | 279.63 ± 0.8% | | 1.00 | 1.69 | 9.66 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.50 ± 0.2% | not timed | not timed | 212.17 ± 0.2% | 32.92 ± 0.1% | not timed | not timed | 491.05 ± 0.1% | | 1.00 | 2.32 | 14.96 |
| imported/sherlock/letters | 447175 | 60.23 ± 1.0% | not timed | not timed | 33.07 ± 0.1% | 6.64 ± 27.7% | not timed | not timed | 60.24 ± 1.1% | | 1.00 | 1.82 | 9.07 |
| imported/sherlock/letters-upper | 14180 | 441.91 ± 2.1% | not timed | not timed | 368.28 ± 0.1% | 29.89 ± 21.6% | not timed | not timed | 444.79 ± 0.1% | | 0.99 | 1.20 | 14.78 |
| imported/sherlock/letters-lower | 432995 | 61.32 ± 0.4% | not timed | not timed | 34.07 ± 0.1% | 5.01 ± 33.0% | not timed | not timed | 61.35 ± 0.7% | | 1.00 | 1.80 | 12.25 |
| imported/sherlock/words | 447639 | 112.37 ± 1.6% | not timed | not timed | 82.41 ± 0.2% | 13.82 ± 1.5% | not timed | not timed | 102.21 ± 2.3% | | 1.10 | 1.36 | 8.13 |
| imported/sherlock/before-holmes | 4073 | 10321.69 ± 0.1% | not timed | not timed | 8469.18 ± 0.2% | 23.34 ± 1.6% | not timed | not timed | 10310.82 ± 0.2% | | 1.00 | 1.22 | 442.19 |
| imported/sherlock/before-after-holmes | 2593 | 9666.17 ± 0.5% | not timed | not timed | 9513.79 ± 0.3% | 24.00 ± 1.9% | not timed | not timed | 9667.98 ± 0.7% | | 1.00 | 1.02 | 402.72 |
| imported/sherlock/holmes-cochar-watson | 150 | 5224.10 ± 0.2% | not timed | not timed | 3427.72 ± 0.1% | 30.98 ± 0.2% | not timed | not timed | 5222.30 ± 0.3% | | 1.00 | 1.52 | 168.63 |
| imported/sherlock/holmes-coword-watson | 14309 | 1267.70 ± 2.9% | not timed | not timed | 1117.38 ± 0.2% | 6.68 ± 0.1% | not timed | not timed | 1272.13 ± 2.8% | | 1.00 | 1.13 | 189.68 |
| imported/sherlock/quotes | 14437 | 1461.90 ± 0.4% | not timed | not timed | 1767.08 ± 0.8% | 35.14 ± 0.2% | not timed | not timed | 1446.64 ± 0.4% | | 1.01 | 0.83 | 41.61 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17269.83 ± 0.6% | not timed | not timed | 16003.08 ± 0.5% | 36.70 ± 0.2% | not timed | not timed | 17284.25 ± 0.4% | | 1.00 | 1.08 | 470.56 |
| imported/sherlock/word-ending-n | 35297 | 472.22 ± 0.2% | not timed | not timed | 408.87 ± 0.1% | 23.49 ± 0.5% | not timed | not timed | 473.32 ± 0.2% | | 1.00 | 1.15 | 20.11 |
| imported/sherlock/repeated-class-negation | 2130 | 12514.82 ± 0.3% | not timed | not timed | 10717.50 ± 0.4% | 11.60 ± 0.1% | not timed | not timed | 12506.33 ± 0.5% | | 1.00 | 1.17 | 1079.10 |
| imported/sherlock/ing-suffix | 20547 | 557.18 ± 0.3% | not timed | not timed | 515.93 ± 0.1% | 28.84 ± 28.9% | not timed | not timed | 559.93 ± 1.4% | | 1.00 | 1.08 | 19.32 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1664.45 ± 0.3% | not timed | not timed | 2087.28 ± 0.6% | 20.54 ± 0.4% | not timed | not timed | 1667.35 ± 0.2% | | 1.00 | 0.80 | 81.04 |
| opt/accelerate/whole-line | 239963 | 457.52 ± 0.1% | not timed | not timed | 374.78 ± 0.3% | 91.64 ± 16.8% | not timed | not timed | 457.24 ± 0.3% | | 1.00 | 1.22 | 4.99 |
| opt/accelerate/non-dna | 16745 | 427.80 ± 0.9% | not timed | not timed | 401.34 ± 0.1% | 29.17 ± 18.0% | not timed | not timed | 430.23 ± 0.2% | | 0.99 | 1.07 | 14.67 |
| opt/backtrack/words-english | 40536 | 134.42 ± 1.3% | not timed | not timed | 97.80 ± 0.3% | 19.83 ± 9.8% | not timed | not timed | 134.48 ± 2.7% | | 1.00 | 1.37 | 6.78 |
| opt/fixed-length/too-small-ascii | 0 | 1336.01 ± 0.6% | not timed | not timed | 707.96 ± 0.8% | 79.96 ± 0.9% | not timed | not timed | 1345.60 ± 0.3% | | 0.99 | 1.89 | 16.71 |
| opt/fixed-length/too-big-ascii | 0 | 10406.89 ± 0.8% | not timed | not timed | 5758.16 ± 0.4% | 124.66 ± 1.7% | not timed | not timed | 10438.99 ± 0.4% | | 1.00 | 1.81 | 83.48 |
| opt/fixed-length/go33484-1 | 0 | 2007990.32 ± 0.7% | not timed | not timed | 1102401.80 ± 0.4% | 61591.47 ± 0.2% | not timed | not timed | 1999288.20 ± 0.5% | | 1.00 | 1.82 | 32.60 |
| opt/fixed-length/go33484-2 | 0 | 2010267.59 ± 0.4% | not timed | not timed | 1105040.71 ± 0.2% | 32532.88 ± 1.0% | not timed | not timed | 2001985.12 ± 0.4% | | 1.00 | 1.82 | 61.79 |
| opt/fixed-length/go33484-3 | 0 | 200928.17 ± 1.0% | not timed | not timed | 109465.03 ± 0.5% | 764.63 ± 0.3% | not timed | not timed | 199614.34 ± 0.7% | | 1.01 | 1.84 | 262.78 |
| opt/literal-alt/one-pattern | 1 | 561.82 ± 2.0% | not timed | not timed | 541.39 ± 0.4% | 0.40 ± 0.5% | not timed | not timed | 561.31 ± 1.4% | | 1.00 | 1.04 | 1410.13 |
| opt/onepass/fn-predicate | 916 | 382.08 ± 1.5% | not timed | not timed | 337.37 ± 0.2% | 201.54 ± 14.5% | not timed | not timed | 382.96 ± 0.4% | | 1.00 | 1.13 | 1.90 |
| opt/onepass/first-three-words-english | 35128 | 183.28 ± 3.3% | not timed | not timed | 203.88 ± 0.1% | 81.81 ± 16.4% | not timed | not timed | 185.22 ± 2.4% | | 0.99 | 0.90 | 2.24 |
| opt/prefilter/literal-english | 1 | 19463.48 ± 0.2% | not timed | not timed | 19758.76 ± 0.2% | 17417.21 ± 0.7% | not timed | not timed | 19494.58 ± 0.3% | | 1.00 | 0.99 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13527.64 ± 0.3% | not timed | not timed | 4312.16 ± 0.2% | 32.54 ± 0.2% | not timed | not timed | 13523.02 ± 0.3% | | 1.00 | 3.14 | 415.68 |
| opt/prefilter/literal-russian | 1 | 21412.85 ± 0.2% | not timed | not timed | 19857.84 ± 0.4% | 3324.45 ± 0.5% | not timed | not timed | 21448.41 ± 0.3% | | 1.00 | 1.08 | 6.44 |
| opt/prefilter/literal-casei-russian | 1 | 8560.06 ± 0.5% | not timed | not timed | 3893.08 ± 0.2% | 31.78 ± 0.6% | not timed | not timed | 8564.42 ± 0.4% | | 1.00 | 2.20 | 269.39 |
| opt/prefilter/rust-functions | 948 | 6808.97 ± 0.3% | not timed | not timed | 8962.64 ± 0.3% | 1871.66 ± 0.4% | not timed | not timed | 6796.59 ± 0.5% | | 1.00 | 0.76 | 3.64 |
| opt/reverse-anchored/word-end | 1 | 29381132.36 ± 0.1% | not timed | not timed | 21565278.29 ± 0.2% | 50.27 ± 0.1% | not timed | not timed | 28847119.38 ± 0.1% | | 1.02 | 1.36 | 584482.20 |
| opt/reverse-inner/holmes | 2593 | 9711.90 ± 0.6% | not timed | not timed | 9511.55 ± 0.3% | 23.91 ± 1.6% | not timed | not timed | 9705.38 ± 0.7% | | 1.00 | 1.02 | 406.15 |
| opt/reverse-inner/email | 47 | 35893.67 ± 1.6% | not timed | not timed | 44934.18 ± 0.1% | 32.23 ± 0.3% | not timed | not timed | 36210.79 ± 2.1% | | 0.99 | 0.80 | 1113.78 |
| opt/reverse-inner/factored-prefix | 3542 | 593.32 ± 0.3% | not timed | not timed | 596.27 ± 0.1% | 12.49 ± 0.2% | not timed | not timed | 594.18 ± 0.6% | | 1.00 | 1.00 | 47.51 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20357.05 ± 0.2% | not timed | not timed | 616.57 ± 0.4% | 75.15 ± 0.1% | not timed | not timed | 20598.96 ± 0.1% | | 0.99 | 33.02 | 270.89 |
| opt/reverse-inner/no-quadratic-forward | 0 | 672.37 ± 4.3% | not timed | not timed | 287.99 ± 0.2% | 24.86 ± 0.1% | not timed | not timed | 668.48 ± 4.6% | | 1.01 | 2.33 | 27.05 |
| opt/reverse-suffix/holmes | 4073 | 10317.96 ± 0.4% | not timed | not timed | 8458.03 ± 0.2% | 23.82 ± 1.6% | not timed | not timed | 10318.00 ± 0.3% | | 1.00 | 1.22 | 433.13 |
| opt/reverse-suffix/no-quadratic | 0 | 20484.01 ± 0.3% | not timed | not timed | 616.21 ± 0.2% | 74.86 ± 0.1% | not timed | not timed | 20598.68 ± 0.2% | | 0.99 | 33.24 | 273.63 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.90 ± 3.9% | not timed | not timed | 131.53 ± 0.1% | 13.07 ± 15.6% | not timed | not timed | 159.56 ± 2.6% | | 1.00 | 1.22 | 12.23 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 157.91 ± 3.9% | not timed | not timed | 131.24 ± 0.1% | 13.11 ± 16.6% | not timed | not timed | 161.13 ± 0.2% | | 0.98 | 1.20 | 12.04 |
| reported/i1095-word-repetition/unicode-search | 512 | 206.99 ± 24.5% | not timed | not timed | 0.55 ± 0.3% | 113.30 ± 0.5% | not timed | not timed | 203.46 ± 23.3% | | 1.02 | 375.97 | 1.83 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.52 ± 0.2% | not timed | not timed | 286.05 ± 0.4% | 103.88 ± 7.7% | not timed | not timed | 314.03 ± 3.5% | | 1.02 | 1.12 | 3.09 |
| reported/i13-subset-regex/original-ascii | 4094 | 10169.79 ± 1.2% | not timed | not timed | 4485.99 ± 0.5% | 11.49 ± 0.1% | not timed | not timed | 10214.85 ± 1.5% | | 1.00 | 2.27 | 884.76 |
| reported/i13-subset-regex/original-unicode | 4094 | 10137.99 ± 1.1% | not timed | not timed | 252.37 ± 3.1% | 11.51 ± 0.2% | not timed | not timed | 10111.59 ± 1.5% | | 1.00 | 40.17 | 880.73 |
| reported/i13-subset-regex/big-ascii | 1955 | 9685.10 ± 2.4% | not timed | not timed | 67.98 ± 3.6% | 9.85 ± 0.1% | not timed | not timed | 9640.97 ± 2.8% | | 1.00 | 142.47 | 983.31 |
| reported/i13-subset-regex/big-unicode | 1955 | 9666.26 ± 2.4% | not timed | not timed | 12.28 ± 54.9% | 9.86 ± 0.1% | not timed | not timed | 9742.70 ± 2.7% | | 0.99 | 787.21 | 980.63 |
| reported/i13-subset-regex/huge-ascii | 55 | 9220.55 ± 2.5% | not timed | not timed | 11.00 ± 0.1% | 8.76 ± 0.1% | not timed | not timed | 9242.39 ± 2.7% | | 1.00 | 838.56 | 1052.27 |
| reported/i13-subset-regex/huge-unicode | 55 | 9180.10 ± 2.4% | not timed | not timed | 11.04 ± 0.3% | 8.76 ± 0.2% | not timed | not timed | 9237.01 ± 3.0% | | 0.99 | 831.62 | 1047.62 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.07 ± 0.0% | not timed | not timed | 11.02 ± 0.0% | 8.76 ± 1.0% | not timed | not timed | 6.04 ± 0.0% | | 1.01 | 0.55 | 0.69 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.07 ± 0.1% | not timed | not timed | 10.99 ± 0.3% | 8.76 ± 0.2% | not timed | not timed | 6.04 ± 0.1% | | 1.01 | 0.55 | 0.69 |
| reported/i787-keywords/ascii | 5674 | 480.54 ± 0.2% | not timed | not timed | 104.30 ± 0.1% | 6.65 ± 0.3% | not timed | not timed | 480.38 ± 0.4% | | 1.00 | 4.61 | 72.23 |
| reported/i787-keywords/opt-ascii | 5674 | 480.75 ± 0.3% | not timed | not timed | 273.83 ± 0.2% | 10.35 ± 0.3% | not timed | not timed | 480.39 ± 0.3% | | 1.00 | 1.76 | 46.44 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.5% | not timed | not timed | 4.97 ± 0.2% | 0.05 ± 0.2% | not timed | not timed | 7.08 ± 0.4% | | 1.01 | 1.44 | 145.57 |
| slow/quadratic-regex-2x | 199 | 3.43 ± 0.2% | not timed | not timed | 2.74 ± 0.2% | 0.01 ± 0.2% | not timed | not timed | 3.41 ± 0.3% | | 1.01 | 1.25 | 268.74 |
| slow/quadratic-haystack-1x | 100 | 22.80 ± 7.7% | not timed | not timed | 10.05 ± 0.2% | 1.01 ± 13.5% | not timed | not timed | 22.70 ± 1.9% | | 1.00 | 2.27 | 22.52 |
| slow/quadratic-haystack-2x | 200 | 20.18 ± 1.4% | not timed | not timed | 5.54 ± 0.2% | 0.55 ± 1.3% | not timed | not timed | 20.12 ± 6.8% | | 1.00 | 3.64 | 37.02 |
| unicode/codepoints/any-one | 1112064 | 294.02 ± 0.3% | not timed | not timed | 174.10 ± 0.1% | 18.28 ± 3.9% | not timed | not timed | 293.76 ± 0.4% | | 1.00 | 1.69 | 16.09 |
| unicode/codepoints/any-all | 4382592 | 291.96 ± 0.3% | not timed | not timed | 247.04 ± 0.2% | 113.25 ± 0.1% | not timed | not timed | 291.74 ± 0.3% | | 1.00 | 1.18 | 2.58 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.76 ± 0.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 604.16 ± 0.2% | not timed | not timed | 616.75 ± 0.3% | 132.54 ± 0.2% | not timed | not timed | 603.42 ± 0.4% | | 1.00 | 0.98 | 4.56 |
| unicode/overlapping-words/ascii | 6156 | 45.42 ± 0.2% | not timed | not timed | 39.37 ± 0.1% | 3.93 ± 1.4% | not timed | not timed | 45.46 ± 0.2% | | 1.00 | 1.15 | 11.56 |
| unicode/overlapping-words/english | 6156 | 26.41 ± 3.3% | not timed | not timed | 6.17 ± 0.1% | 2.35 ± 0.1% | not timed | not timed | 26.22 ± 3.6% | | 1.01 | 4.28 | 11.25 |
| unicode/overlapping-words/russian | 5710 | 13.05 ± 6.8% | not timed | not timed | 5.36 ± 0.2% | 6.25 ± 9.3% | not timed | not timed | 12.89 ± 0.4% | | 1.01 | 2.43 | 2.09 |
| unicode/word/boundary-any-english | 450561 | 125.30 ± 5.4% | not timed | not timed | 82.81 ± 0.5% | 11.73 ± 16.1% | not timed | not timed | 125.37 ± 0.7% | | 1.00 | 1.51 | 10.68 |
| unicode/word/boundary-long-english | 3466 | 608.57 ± 1.2% | not timed | not timed | 603.53 ± 0.2% | 32.67 ± 0.3% | not timed | not timed | 608.60 ± 1.9% | | 1.00 | 1.01 | 18.63 |
| unicode/word/around-holmes-english | 27 | 17998.96 ± 0.5% | not timed | not timed | 19468.34 ± 0.2% | 22.27 ± 0.5% | not timed | not timed | 18202.51 ± 0.2% | | 0.99 | 0.92 | 808.26 |
| wild/bibleref/long | 874 | 568.69 ± 0.2% | not timed | not timed | 586.06 ± 0.1% | 6.81 ± 0.2% | not timed | not timed | 567.01 ± 0.2% | | 1.00 | 0.97 | 83.49 |
| wild/bibleref/short | 30 | 29.49 ± 2.9% | not timed | not timed | 32.49 ± 0.3% | 14.15 ± 7.1% | not timed | not timed | 29.62 ± 2.1% | | 1.00 | 0.91 | 2.08 |
| wild/bibleref/line | 874 | 396.52 ± 0.3% | not timed | not timed | 224.06 ± 0.1% | 9.09 ± 0.4% | not timed | not timed | 395.72 ± 0.1% | | 1.00 | 1.77 | 43.60 |
| wild/caddy/caddy | 6 | 418.29 ± 8.7% | not timed | not timed | 249.75 ± 0.1% | 67.39 ± 13.8% | not timed | not timed | 419.36 ± 1.1% | | 1.00 | 1.67 | 6.21 |
| wild/dot-star-capture/rust-src-tools | 6 | 1056.54 ± 0.4% | not timed | not timed | 350.75 ± 0.1% | 13.52 ± 0.1% | not timed | not timed | 1058.71 ± 0.8% | | 1.00 | 3.01 | 78.13 |
| wild/ruff/noqa | 84 | 443.74 ± 0.1% | not timed | not timed | 475.72 ± 0.1% | 19.62 ± 4.2% | not timed | not timed | 444.61 ± 0.1% | | 1.00 | 0.93 | 22.62 |
| wild/ruff/unnecessary-coding-comment | 16 | 971.50 ± 0.6% | not timed | not timed | 702.05 ± 0.4% | 130.84 ± 10.5% | not timed | not timed | 977.60 ± 0.5% | | 0.99 | 1.38 | 7.43 |
| wild/ruff/string-quote-prefix | 2972 | 1411.17 ± 0.8% | not timed | not timed | 494.63 ± 0.2% | 375.16 ± 30.1% | not timed | not timed | 1410.28 ± 0.7% | | 1.00 | 2.85 | 3.76 |
| wild/ruff/space-around-operator | 1224378 | 226.34 ± 2.1% | not timed | not timed | 189.12 ± 0.1% | 18.30 ± 1.9% | not timed | not timed | 226.51 ± 2.0% | | 1.00 | 1.20 | 12.37 |
| wild/ruff/shebang | 282 | 1017.02 ± 0.5% | not timed | not timed | 328.52 ± 0.1% | 118.13 ± 9.8% | not timed | not timed | 1021.42 ± 0.5% | | 1.00 | 3.10 | 8.61 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13535.87 ± 0.3% | not timed | not timed | 13812.16 ± 0.6% | 6910.92 ± 0.7% | not timed | not timed | 13515.47 ± 0.2% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12906.02 ± 0.6% | not timed | not timed | 13495.93 ± 0.5% | 6398.90 ± 0.7% | not timed | not timed | 12895.88 ± 0.4% | | 1.00 | 0.96 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12644.11 ± 1.0% | not timed | not timed | 13756.58 ± 0.7% | 6576.44 ± 0.8% | not timed | not timed | 12630.74 ± 1.6% | | 1.00 | 0.92 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9759.59 ± 0.2% | not timed | not timed | 13660.74 ± 0.4% | 6718.52 ± 2.0% | not timed | not timed | 9760.54 ± 0.4% | | 1.00 | 0.71 | 1.45 |
| wild/url/search | 234965 | 463.18 ± 0.3% | not timed | not timed | 65.53 ± 0.4% | 2.23 ± 0.8% | not timed | not timed | 462.89 ± 0.3% | | 1.00 | 7.07 | 207.40 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 65.3% | not timed | not timed | 0.01 ± 1.5% | 0.01 ± 21.7% | not timed | not timed | 0.03 ± 1.5% | | 0.99 | 3.07 | 4.03 |
| dictionary/compile/english-15 | 1 | 0.35 ± 24.1% | not timed | not timed | 0.07 ± 2.4% | 0.11 ± 13.4% | not timed | not timed | 0.35 ± 2.9% | | 1.00 | 5.03 | 3.29 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 1.0% | not timed | not timed | 0.02 ± 0.8% | 35.28 ± 3.9% | not timed | not timed | 0.23 ± 1.5% | | 1.00 | 12.18 | 0.0066 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.77 ± 4.7% | not timed | not timed | 11.57 ± 0.6% | 53.99 ± 19.0% | not timed | not timed | 47.90 ± 2.6% | | 1.00 | 4.13 | 0.88 |
| reported/i787-keywords/compile | 1 | 36.68 ± 19.8% | not timed | not timed | 2.12 ± 0.7% | 16.79 ± 18.7% | not timed | not timed | 36.60 ± 2.3% | | 1.00 | 17.27 | 2.18 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 419.44 ± 2.7% | not timed | not timed | 127.33 ± 0.4% | 568.34 ± 26.6% | not timed | not timed | 425.33 ± 4.1% | | 0.99 | 3.29 | 0.74 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 49.53 ± 2.5% | not timed | not timed | 4.11 ± 0.3% | 42.88 ± 10.3% | not timed | not timed | 49.93 ± 3.4% | | 0.99 | 12.06 | 1.16 |
| unicode/compile/one-letter | 53 | 6.66 ± 2.9% | not timed | not timed | 4.55 ± 0.1% | 65.80 ± 5.1% | not timed | not timed | 6.70 ± 15.3% | | 0.99 | 1.46 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.04 ± 4.1% | not timed | not timed | 0.10 ± 0.2% | 63.94 ± 9.3% | not timed | not timed | 1.05 ± 13.8% | | 0.99 | 10.35 | 0.0162 |
| unicode/compile/fifty-letters-ascii | 1 | 240.39 ± 5.4% | not timed | not timed | 53.82 ± 0.2% | 178.86 ± 18.7% | not timed | not timed | 244.95 ± 4.1% | | 0.98 | 4.47 | 1.34 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 371.21 ± 15.1% | not timed | not timed | 46.94 ± 0.3% | 680.56 ± 20.8% | not timed | not timed | 373.19 ± 2.7% | | 0.99 | 7.91 | 0.55 |
| unicode/compile/match-every-line-ascii | 4 | 678.28 ± 1.7% | not timed | not timed | 146.54 ± 0.2% | 649.19 ± 29.0% | not timed | not timed | 684.12 ± 14.9% | | 0.99 | 4.63 | 1.04 |
| unicode/compile/negated-class-matches-codepoint | 1 | 324.99 ± 4.5% | not timed | not timed | 51.37 ± 0.8% | 1220.01 ± 3.2% | not timed | not timed | 334.48 ± 3.8% | | 0.97 | 6.33 | 0.27 |
| wild/bibleref/compile | 3 | 5.81 ± 19.7% | not timed | not timed | 1.95 ± 0.6% | 33.16 ± 17.0% | not timed | not timed | 6.01 ± 8.1% | | 0.97 | 2.99 | 0.18 |
| wild/url/compile | 1 | 0.50 ± 14.5% | not timed | not timed | 0.14 ± 0.6% | 0.47 ± 9.3% | not timed | not timed | 0.56 ± 17.0% | | 0.88 | 3.45 | 1.07 |

