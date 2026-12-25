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
| literal: a word | 217 | 18986.61 ± 3.9% | 10629.55 ± 0.6% | 33.86 ± 0.3% | 18150.29 ± 2.6% | 9249.26 ± 6.2% | 17.88 ± 0.6% | 86.07 ± 0.2% | 19188.63 ± 2.6% | 1.79 | 0.99 | 1.05 | 2.05 |
| literal: a word that is not there | 0 | 21453.65 ± 2.4% | 9730.98 ± 0.6% | 34.00 ± 0.4% | 19605.95 ± 1.1% | 28693.87 ± 0.2% | 17.67 ± 0.1% | 81.85 ± 0.2% | 21398.31 ± 1.8% | 2.20 | 1.00 | 1.09 | 0.75 |
| literal: one of four words | 661 | 6428.65 ± 0.5% | 1773.99 ± 0.2% | 16.83 ± 0.3% | 3944.90 ± 0.1% | 21.84 ± 0.0% | 5.46 ± 0.1% | 6.73 ± 0.6% | 6428.09 ± 0.6% | 3.62 | 1.00 | 1.63 | 294.34 |
| literal: a word in any case | 217 | 14204.94 ± 0.6% | 1898.28 ± 0.2% | 24.30 ± 0.2% | 3965.54 ± 0.3% | 38.06 ± 0.2% | refused | differs | 14212.37 ± 1.1% | 7.48 | 1.00 | 3.58 | 373.26 |
| literal: an href attribute | 33 | 15523.56 ± 1.4% | 610.62 ± 0.6% | 31.07 ± 0.2% | 16760.43 ± 1.2% | 2255.63 ± 0.7% | 13.70 ± 0.2% | 75.13 ± 0.4% | 15556.22 ± 1.4% | 25.42 | 1.00 | 0.93 | 6.88 |
| literal: a word, second text | 123 | 19340.14 ± 3.0% | 4518.37 ± 0.4% | 33.25 ± 0.2% | 18119.20 ± 2.2% | 7548.65 ± 3.9% | 20.52 ± 0.4% | 68.80 ± 0.3% | 19366.73 ± 2.7% | 4.28 | 1.00 | 1.07 | 2.56 |
| class: two capitalized words | 1331 | 1150.59 ± 0.4% | 602.63 ± 0.3% | 31.28 ± 0.2% | 585.12 ± 0.1% | 40.67 ± 2.5% | 15.18 ± 0.3% | 68.44 ± 0.2% | 1149.52 ± 0.5% | 1.91 | 1.00 | 1.97 | 28.29 |
| class: a word that ends in ing | 3399 | 576.17 ± 0.3% | 574.67 ± 0.4% | 20.86 ± 0.1% | 547.95 ± 0.1% | 29.60 ± 5.1% | 8.36 ± 0.1% | 18.22 ± 0.1% | 576.80 ± 0.3% | 1.00 | 1.00 | 1.05 | 19.46 |
| class: a word in capitals | 2332 | 1535.53 ± 0.2% | 607.00 ± 0.1% | 33.26 ± 0.2% | 572.22 ± 0.2% | 43.45 ± 2.2% | 17.48 ± 0.4% | 82.96 ± 0.6% | 1535.72 ± 0.3% | 2.53 | 1.00 | 2.68 | 35.34 |
| class: a number | 8288 | 2588.87 ± 0.5% | 847.59 ± 0.1% | 32.80 ± 0.6% | 1727.44 ± 0.2% | 42.43 ± 10.7% | 0.58 ± 0.2% | 56.77 ± 0.4% | 2593.32 ± 0.4% | 3.05 | 1.00 | 1.50 | 61.01 |
| class: two capitalized words, second text | 5359 | 522.41 ± 0.3% | 528.09 ± 0.2% | 27.80 ± 0.1% | 482.49 ± 0.1% | 35.39 ± 15.5% | 17.49 ± 0.3% | 63.60 ± 0.1% | 521.87 ± 0.2% | 0.99 | 1.00 | 1.08 | 14.76 |
| other: a word between two words | 6104 | 780.18 ± 0.2% | 601.35 ± 0.2% | 28.08 ± 0.4% | 735.98 ± 0.3% | 113.49 ± 18.4% | 11.50 ± 0.3% | 69.32 ± 0.3% | 779.60 ± 0.2% | 1.30 | 1.00 | 1.06 | 6.87 |
| other: a number before a unit, second text | 1481 | 6110.65 ± 0.9% | 1132.09 ± 0.2% | 31.57 ± 0.1% | 5612.70 ± 0.4% | 40.82 ± 0.1% | 18.58 ± 0.1% | 66.91 ± 0.5% | 6103.83 ± 0.8% | 5.40 | 1.00 | 1.09 | 149.68 |
| other: a heading's start tag | 110 | 14058.05 ± 2.8% | 744.21 ± 0.2% | 32.75 ± 0.1% | 1711.34 ± 0.4% | 1587.51 ± 8.4% | 16.66 ± 0.5% | 88.48 ± 0.3% | 14016.90 ± 0.8% | 18.89 | 1.00 | 8.21 | 8.86 |
| other: a whole word | 217 | 15911.50 ± 0.7% | 600.46 ± 0.6% | 34.32 ± 0.3% | 14349.39 ± 1.0% | 49.37 ± 0.5% | 13.81 ± 0.3% | 55.44 ± 0.1% | 16089.84 ± 1.3% | 26.50 | 0.99 | 1.11 | 322.26 |
| other: a line's first word, second text | 3716 | 2599.13 ± 0.5% | 591.36 ± 0.2% | 36.53 ± 0.1% | 1713.66 ± 0.3% | 62.02 ± 6.7% | refused | refused | 2602.62 ± 0.9% | 4.40 | 1.00 | 1.52 | 41.91 |
| other: fourteen octets before an x | 87 | 21166.03 ± 1.9% | 244.29 ± 0.5% | 7.84 ± 0.2% | 3999.51 ± 1.6% | 10.64 ± 0.2% | differs | 17.68 ± 0.5% | 21066.96 ± 8.1% | 86.64 | 1.00 | 5.29 | 1989.60 |
| other: a Greek word | 21815 | 529.63 ± 0.4% | 424.93 ± 0.3% | 42.09 ± 0.1% | 289.73 ± 0.1% | 49.52 ± 10.2% | differs | refused | 529.65 ± 0.4% | 1.25 | 1.00 | 1.83 | 10.69 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.55 ± 0.2% | 29.59 ± 0.3% | 1.03 ± 0.4% | 19.70 ± 0.7% | 2.77 ± 0.8% | differs | 3.99 ± 0.5% | 29.61 ± 0.2% | 1.00 | 1.00 | 1.50 | 10.65 |
| a UUID | 32895 | 24.85 ± 0.2% | 24.64 ± 0.1% | 0.86 ± 0.3% | 15.15 ± 0.5% | 2.98 ± 0.2% | 0.76 ± 0.1% | 3.59 ± 0.6% | 24.70 ± 0.1% | 1.01 | 1.01 | 1.64 | 8.33 |
| an IPv4 address | 33176 | 39.04 ± 0.3% | 39.05 ± 0.3% | 2.36 ± 0.1% | 28.94 ± 0.6% | 6.62 ± 0.1% | differs | 4.16 ± 0.1% | 38.93 ± 0.4% | 1.00 | 1.00 | 1.35 | 5.89 |
| a date and time | 32954 | 34.10 ± 0.1% | 34.32 ± 0.3% | 1.66 ± 0.3% | 21.05 ± 0.2% | 7.05 ± 0.4% | 1.33 ± 0.3% | 7.04 ± 0.3% | 34.15 ± 0.1% | 0.99 | 1.00 | 1.62 | 4.84 |
| a field path | 32606 | 33.04 ± 0.2% | 33.03 ± 0.1% | 1.16 ± 0.4% | 22.97 ± 0.2% | 3.50 ± 1.0% | differs | 2.89 ± 0.2% | 33.03 ± 0.3% | 1.00 | 1.00 | 1.44 | 9.43 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.27 ± 1.0% | 11.36 ± 0.6% | 11.28 ± 0.8% | 12.22 ± 0.2% | 4.97 ± 4.2% | 1.00 ± 0.4% | none | 11.34 ± 0.4% | 0.99 | 0.99 | 0.92 | 2.27 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 273.02 ± 0.2% | 273.00 ± 0.3% | 326.75 ± 0.1% | 86.66 ± 0.2% | 218.45 ± 1.5% | 513.12 ± 0.2% | 3744.57 ± 0.4% | 273.20 ± 0.1% | 1.00 | 1.00 | 3.15 | 1.25 |
| a UUID | 62 | 188.76 ± 0.2% | 188.80 ± 0.3% | 213.69 ± 0.2% | 45.77 ± 0.7% | 97.58 ± 1.2% | 195.42 ± 1.3% | 4476.31 ± 0.5% | 188.83 ± 0.1% | 1.00 | 1.00 | 4.12 | 1.93 |
| an IPv4 address | 29 | 427.60 ± 0.8% | 428.32 ± 0.4% | 574.17 ± 0.4% | 76.16 ± 0.6% | 128.85 ± 1.9% | 311.83 ± 0.5% | 7634.16 ± 0.2% | 427.47 ± 0.2% | 1.00 | 1.00 | 5.61 | 3.32 |
| a date and time | 56 | 288.99 ± 0.3% | 288.92 ± 0.3% | 349.15 ± 0.3% | 72.07 ± 1.0% | 134.88 ± 1.7% | 339.63 ± 1.6% | 4939.85 ± 0.3% | 289.03 ± 0.2% | 1.00 | 1.00 | 4.01 | 2.14 |
| a field path | 39 | 295.79 ± 0.8% | 296.00 ± 0.5% | 359.15 ± 0.6% | 78.63 ± 1.3% | 203.51 ± 1.1% | 503.56 ± 0.6% | 4822.74 ± 0.3% | 295.37 ± 0.3% | 1.00 | 1.00 | 3.76 | 1.45 |
| literal: a word | 7 | 595.57 ± 0.5% | 638.07 ± 0.4% | 1034.27 ± 0.7% | 482.71 ± 0.2% | 618.06 ± 2.3% | 968.07 ± 0.6% | 29559.03 ± 0.2% | 597.11 ± 0.6% | 0.93 | 1.00 | 1.23 | 0.96 |
| literal: a word that is not there | 8 | 565.77 ± 0.2% | 608.37 ± 0.4% | 963.08 ± 0.1% | 438.63 ± 0.1% | 597.96 ± 2.2% | 914.98 ± 0.6% | 28437.23 ± 0.1% | 566.09 ± 0.2% | 0.93 | 1.00 | 1.29 | 0.95 |
| literal: one of four words | 26 | 240.07 ± 0.5% | 359.87 ± 0.1% | 461.32 ± 0.8% | 50.07 ± 0.7% | 237.89 ± 1.4% | 367.66 ± 0.4% | 15423.25 ± 0.3% | 240.18 ± 0.2% | 0.67 | 1.00 | 4.79 | 1.01 |
| literal: a word in any case | 11 | 452.90 ± 0.3% | 485.11 ± 0.4% | 679.82 ± 0.0% | 15.81 ± 0.4% | 643.08 ± 2.3% | refused | 23283.64 ± 0.4% | 452.89 ± 0.1% | 0.93 | 1.00 | 28.64 | 0.70 |
| literal: an href attribute | 12 | 312.60 ± 0.5% | 322.62 ± 0.8% | 400.81 ± 0.2% | 44.69 ± 0.9% | 495.80 ± 1.4% | 795.69 ± 2.5% | 21533.08 ± 0.2% | 312.60 ± 0.6% | 0.97 | 1.00 | 6.99 | 0.63 |
| literal: a word, second text | 10 | 513.11 ± 0.4% | 559.88 ± 0.4% | 846.10 ± 0.5% | 401.69 ± 1.8% | 533.46 ± 1.8% | 832.30 ± 1.4% | 26466.78 ± 0.2% | 513.43 ± 0.6% | 0.92 | 1.00 | 1.28 | 0.96 |
| class: two capitalized words | 23 | 450.88 ± 0.4% | 475.48 ± 0.4% | 664.55 ± 0.5% | 98.97 ± 1.9% | 502.03 ± 1.9% | 776.00 ± 2.9% | 6340.25 ± 0.2% | 451.70 ± 0.5% | 0.95 | 1.00 | 4.56 | 0.90 |
| class: a word that ends in ing | 9 | 572.53 ± 0.3% | 630.41 ± 0.4% | 1007.78 ± 0.4% | 132.02 ± 1.3% | 756.40 ± 1.3% | 1121.66 ± 0.5% | 15689.69 ± 0.1% | 572.15 ± 0.4% | 0.91 | 1.00 | 4.34 | 0.76 |
| class: a word in capitals | 16 | 545.47 ± 0.2% | 580.11 ± 0.3% | 882.11 ± 0.2% | 134.11 ± 0.6% | 750.22 ± 0.4% | 1023.38 ± 1.2% | 8324.66 ± 0.1% | 544.78 ± 0.2% | 0.94 | 1.00 | 4.07 | 0.73 |
| class: a number | 6 | 696.57 ± 0.4% | 753.56 ± 0.4% | 1333.75 ± 0.1% | 41.96 ± 0.5% | 1398.43 ± 1.9% | 1972.25 ± 1.7% | 22389.83 ± 0.1% | 696.02 ± 0.2% | 0.92 | 1.00 | 16.60 | 0.50 |
| class: two capitalized words, second text | 23 | 452.07 ± 0.3% | 477.03 ± 0.2% | 664.41 ± 0.4% | 98.00 ± 0.4% | 500.00 ± 0.4% | 794.06 ± 3.0% | 6337.11 ± 0.1% | 452.17 ± 0.4% | 0.95 | 1.00 | 4.61 | 0.90 |
| other: a word between two words | 13 | 509.34 ± 0.3% | 528.44 ± 0.2% | 769.46 ± 0.3% | 132.02 ± 0.6% | 500.86 ± 1.0% | 841.38 ± 0.5% | 14557.07 ± 0.0% | 509.24 ± 0.3% | 0.96 | 1.00 | 3.86 | 1.02 |
| other: a number before a unit, second text | 15 | 461.23 ± 0.5% | 505.81 ± 0.3% | 724.02 ± 0.3% | 39.52 ± 0.5% | 634.53 ± 1.3% | 942.49 ± 0.4% | 15140.66 ± 0.1% | 461.11 ± 0.3% | 0.91 | 1.00 | 11.67 | 0.73 |
| other: a heading's start tag | 13 | 332.13 ± 0.5% | 337.76 ± 0.2% | 422.43 ± 0.6% | 43.20 ± 0.3% | 628.59 ± 1.0% | 913.16 ± 0.8% | 17911.36 ± 0.2% | 332.24 ± 0.6% | 0.98 | 1.00 | 7.69 | 0.53 |
| other: a whole word | 11 | 533.24 ± 0.3% | 568.34 ± 0.2% | 856.64 ± 0.2% | 119.49 ± 0.7% | 559.65 ± 3.1% | 871.37 ± 0.9% | 26488.41 ± 0.2% | 533.01 ± 0.7% | 0.94 | 1.00 | 4.46 | 0.95 |
| other: a line's first word, second text | 17 | 530.99 ± 0.7% | 567.75 ± 0.4% | 859.99 ± 0.5% | 127.99 ± 0.2% | 706.53 ± 1.1% | refused | refused | 531.80 ± 0.3% | 0.94 | 1.00 | 4.15 | 0.75 |
| other: fourteen octets before an x | 16 | 105.65 ± 0.3% | 151.11 ± 0.9% | 167.72 ± 0.4% | 15.02 ± 0.2% | 449.14 ± 1.4% | 444.16 ± 0.6% | 12762.30 ± 0.4% | 105.41 ± 0.6% | 0.70 | 1.00 | 7.03 | 0.24 |
| other: a Greek word | 8 | 524.04 ± 0.2% | 660.56 ± 0.4% | 1092.88 ± 0.6% | 58.16 ± 0.9% | 1378.42 ± 0.9% | 1955.48 ± 0.6% | refused | 523.09 ± 0.5% | 0.79 | 1.00 | 9.01 | 0.38 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17009.75 ± 1.7% | not timed | not timed | 15745.31 ± 1.3% | 1981.33 ± 13.0% | not timed | not timed | 17061.66 ± 1.9% | | 1.00 | 1.08 | 8.59 |
| 01-literal/sherlock-casei-en | 522 | 11685.11 ± 1.8% | not timed | not timed | 3592.23 ± 0.2% | 32.44 ± 0.4% | not timed | not timed | 11760.99 ± 1.0% | | 0.99 | 3.25 | 360.22 |
| 01-literal/sherlock-ru | 724 | 17949.82 ± 0.3% | not timed | not timed | 17226.81 ± 1.0% | 1421.53 ± 13.8% | not timed | not timed | 17986.14 ± 0.5% | | 1.00 | 1.04 | 12.63 |
| 01-literal/sherlock-casei-ru | 746 | 6156.57 ± 0.1% | not timed | not timed | 3329.65 ± 0.1% | 31.67 ± 0.3% | not timed | not timed | 6162.47 ± 0.2% | | 1.00 | 1.85 | 194.40 |
| 01-literal/sherlock-zh | 30 | 17890.09 ± 1.0% | not timed | not timed | 18028.45 ± 1.3% | 2590.15 ± 16.7% | not timed | not timed | 17851.21 ± 1.3% | | 1.00 | 0.99 | 6.91 |
| 02-literal-alternate/sherlock-en | 714 | 6135.62 ± 0.4% | not timed | not timed | 3934.85 ± 0.1% | 16.65 ± 0.3% | not timed | not timed | 6141.73 ± 0.3% | | 1.00 | 1.56 | 368.42 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1978.03 ± 1.4% | not timed | not timed | 695.81 ± 0.2% | 11.03 ± 0.2% | not timed | not timed | 1984.13 ± 1.0% | | 1.00 | 2.84 | 179.29 |
| 02-literal-alternate/sherlock-ru | 899 | 5540.82 ± 0.4% | not timed | not timed | 3243.85 ± 0.1% | 22.20 ± 8.5% | not timed | not timed | 5556.83 ± 0.2% | | 1.00 | 1.71 | 249.56 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2054.36 ± 0.6% | not timed | not timed | 1232.78 ± 0.1% | 9.14 ± 0.2% | not timed | not timed | 2057.08 ± 0.6% | | 1.00 | 1.67 | 224.65 |
| 02-literal-alternate/sherlock-zh | 207 | 7312.91 ± 0.3% | not timed | not timed | 4168.89 ± 0.0% | 31.54 ± 0.1% | not timed | not timed | 7324.09 ± 0.3% | | 1.00 | 1.75 | 231.84 |
| 03-date/ascii | 111817 | 132.42 ± 1.0% | not timed | not timed | 95.66 ± 0.2% | 0.20 ± 1.6% | not timed | not timed | 133.25 ± 0.9% | | 0.99 | 1.38 | 654.28 |
| 04-ruff-noqa/real | 84 | 442.15 ± 0.1% | not timed | not timed | 461.35 ± 0.1% | 19.70 ± 1.2% | not timed | not timed | 444.78 ± 0.2% | | 0.99 | 0.96 | 22.45 |
| 04-ruff-noqa/tweaked | 44 | 834.74 ± 0.1% | not timed | not timed | 467.16 ± 0.3% | 366.36 ± 0.6% | not timed | not timed | 842.20 ± 0.2% | | 0.99 | 1.79 | 2.28 |
| 05-lexer-veryl/single | 124800 | 5.89 ± 0.5% | not timed | not timed | 5.40 ± 0.1% | 0.20 ± 3.3% | not timed | not timed | 5.88 ± 3.4% | | 1.00 | 1.09 | 28.87 |
| 06-cloud-flare-redos/original | 107 | 445.28 ± 0.2% | not timed | not timed | 214.47 ± 0.1% | 24.94 ± 0.4% | not timed | not timed | 445.65 ± 0.1% | | 1.00 | 2.08 | 17.85 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.16 ± 0.2% | not timed | not timed | 228.04 ± 0.1% | 26.72 ± 0.2% | not timed | not timed | 445.92 ± 0.3% | | 1.00 | 1.96 | 16.70 |
| 06-cloud-flare-redos/simplified-long | 10000 | 625.62 ± 0.2% | not timed | not timed | 254.98 ± 0.5% | 28.92 ± 0.2% | not timed | not timed | 625.53 ± 0.3% | | 1.00 | 2.45 | 21.63 |
| 07-unicode-character-data/parse-line | 558784 | 237.01 ± 1.8% | not timed | not timed | 184.01 ± 0.1% | 42.37 ± 5.4% | not timed | not timed | 239.12 ± 1.1% | | 0.99 | 1.29 | 5.59 |
| 08-words/all-english | 56691 | 123.61 ± 0.8% | not timed | not timed | 81.83 ± 0.2% | 11.70 ± 4.3% | not timed | not timed | 125.62 ± 0.6% | | 0.98 | 1.51 | 10.56 |
| 08-words/long-english | 839 | 617.29 ± 0.4% | not timed | not timed | 595.88 ± 0.1% | 32.55 ± 0.6% | not timed | not timed | 618.82 ± 0.4% | | 1.00 | 1.04 | 18.96 |
| 09-aws-keys/full | 0 | 996.70 ± 0.1% | not timed | not timed | 498.50 ± 0.1% | 64.23 ± 3.4% | not timed | not timed | 1002.73 ± 0.1% | | 0.99 | 2.00 | 15.52 |
| 09-aws-keys/quick | 0 | 960.17 ± 0.3% | not timed | not timed | 988.97 ± 0.4% | 419.83 ± 1.1% | not timed | not timed | 960.91 ± 0.1% | | 1.00 | 0.97 | 2.29 |
| 10-bounded-repeat/letters-en | 1833 | 579.76 ± 2.1% | not timed | not timed | 518.65 ± 0.3% | 19.55 ± 0.2% | not timed | not timed | 578.30 ± 0.9% | | 1.00 | 1.12 | 29.66 |
| 10-bounded-repeat/letters-ru | 3475 | 504.58 ± 1.3% | not timed | not timed | 478.01 ± 0.1% | 22.48 ± 17.0% | not timed | not timed | 508.77 ± 0.7% | | 0.99 | 1.06 | 22.45 |
| 10-bounded-repeat/context | 53 | 106.85 ± 1.7% | not timed | not timed | 65.42 ± 0.6% | 19.53 ± 0.3% | not timed | not timed | 106.99 ± 1.5% | | 1.00 | 1.63 | 5.47 |
| 10-bounded-repeat/capitals | 11 | 635.28 ± 8.4% | not timed | not timed | 616.82 ± 0.1% | 36.61 ± 0.1% | not timed | not timed | 636.91 ± 8.2% | | 1.00 | 1.03 | 17.35 |
| 11-unstructured-to-json/extract | 600 | 90.68 ± 0.8% | not timed | not timed | 78.58 ± 0.1% | 48.86 ± 0.7% | not timed | not timed | 90.67 ± 1.1% | | 1.00 | 1.15 | 1.86 |
| 12-dictionary/single | 1 | 559.85 ± 1.7% | not timed | not timed | 560.33 ± 0.1% | 0.40 ± 0.1% | not timed | not timed | 560.60 ± 1.4% | | 1.00 | 1.00 | 1386.40 |
| 14-quadratic/1x | 100 | 22.28 ± 1.6% | not timed | not timed | 10.02 ± 0.4% | 0.98 ± 3.2% | not timed | not timed | 22.65 ± 1.9% | | 0.98 | 2.22 | 22.80 |
| 14-quadratic/2x | 200 | 20.06 ± 2.6% | not timed | not timed | 5.54 ± 0.2% | 0.53 ± 0.4% | not timed | not timed | 20.22 ± 0.7% | | 0.99 | 3.62 | 37.66 |
| 14-quadratic/10x | 1000 | 12.39 ± 0.7% | not timed | not timed | 1.21 ± 0.4% | 0.12 ± 1.6% | not timed | not timed | 12.43 ± 0.6% | | 1.00 | 10.21 | 107.16 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.14 ± 0.5% | not timed | not timed | 0.34 ± 0.7% | 0.54 ± 3.2% | not timed | not timed | 1.13 ± 0.9% | | 1.00 | 3.33 | 2.09 |
| 04-ruff-noqa/compile-real | 1 | 115.66 ± 0.6% | not timed | not timed | 13.85 ± 0.4% | 138.90 ± 1.6% | not timed | not timed | 115.54 ± 1.8% | | 1.00 | 8.35 | 0.83 |
| 05-lexer-veryl/compile-single | 1 | 14.84 ± 1.6% | not timed | not timed | 2.50 ± 0.9% | 6.42 ± 1.1% | not timed | not timed | 14.96 ± 1.1% | | 0.99 | 5.94 | 2.31 |
| 07-unicode-character-data/compile | 1 | 124.05 ± 1.3% | not timed | not timed | 26.13 ± 0.4% | 35.76 ± 2.1% | not timed | not timed | 124.04 ± 1.3% | | 1.00 | 4.75 | 3.47 |
| 09-aws-keys/compile-full | 1 | 56.40 ± 0.6% | not timed | not timed | 8.31 ± 0.8% | 23.13 ± 2.6% | not timed | not timed | 56.42 ± 1.8% | | 1.00 | 6.79 | 2.44 |
| 09-aws-keys/compile-quick | 1 | 199.34 ± 1.3% | not timed | not timed | 47.87 ± 0.3% | 133.37 ± 1.7% | not timed | not timed | 199.22 ± 0.2% | | 1.00 | 4.16 | 1.49 |
| 10-bounded-repeat/compile-context | 1 | 69.38 ± 2.4% | not timed | not timed | 11.26 ± 0.4% | 15.88 ± 2.8% | not timed | not timed | 69.14 ± 2.0% | | 1.00 | 6.16 | 4.37 |
| 10-bounded-repeat/compile-capitals | 1 | 82.35 ± 0.3% | not timed | not timed | 8.17 ± 0.3% | 23.42 ± 1.5% | not timed | not timed | 82.40 ± 1.6% | | 1.00 | 10.08 | 3.52 |
| 11-unstructured-to-json/compile | 1 | 193.54 ± 0.6% | not timed | not timed | 40.66 ± 0.7% | 67.75 ± 2.2% | not timed | not timed | 194.03 ± 0.2% | | 1.00 | 4.76 | 2.86 |
| 12-dictionary/compile-single | 1 | 0.35 ± 0.9% | not timed | not timed | 0.07 ± 0.6% | 0.09 ± 10.7% | not timed | not timed | 0.35 ± 3.1% | | 1.00 | 5.09 | 3.66 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.83 ± 5.1% | not timed | not timed | 6.70 ± 0.3% | 0.54 ± 11.1% | not timed | not timed | 7.84 ± 0.5% | | 1.00 | 1.17 | 14.60 |
| dictionary/search/english-10 | 690 | 428.06 ± 7.1% | not timed | not timed | 163.73 ± 0.9% | 0.00 ± 0.0% | not timed | not timed | 427.03 ± 7.0% | | 1.00 | 2.61 | 164326.90 |
| dictionary/search/english-15 | 15 | 560.54 ± 1.7% | not timed | not timed | 558.72 ± 0.2% | 0.36 ± 0.3% | not timed | not timed | 560.73 ± 1.6% | | 1.00 | 1.00 | 1537.30 |
| folly/awyer-inn-busted | 1 | 21094.54 ± 0.1% | not timed | not timed | 142.20 ± 0.4% | 43.97 ± 0.2% | not timed | not timed | 21164.19 ± 0.1% | | 1.00 | 148.35 | 479.75 |
| folly/literal-never-match-rare | 0 | 21041.71 ± 0.8% | not timed | not timed | 19888.11 ± 0.3% | 40861.74 ± 0.8% | not timed | not timed | 21106.59 ± 1.3% | | 1.00 | 1.06 | 0.51 |
| folly/literal-never-match-frequent | 0 | 12771.25 ± 2.9% | not timed | not timed | 19841.77 ± 0.4% | 2187.54 ± 1.2% | not timed | not timed | 12768.76 ± 2.6% | | 1.00 | 0.64 | 5.84 |
| folly/literal-never-match-tricksy | 1 | 8936.91 ± 0.1% | not timed | not timed | 4406.90 ± 0.2% | 3053.54 ± 0.1% | not timed | not timed | 8959.21 ± 0.1% | | 1.00 | 2.03 | 2.93 |
| grep/every-line | 239963 | 1303.62 ± 0.6% | not timed | not timed | 951.18 ± 0.4% | 369.02 ± 16.5% | not timed | not timed | 1313.31 ± 0.4% | | 0.99 | 1.37 | 3.53 |
| grep/long-words-ascii | 5073 | 526.60 ± 0.4% | not timed | not timed | 467.00 ± 0.1% | 45.98 ± 6.3% | not timed | not timed | 525.83 ± 0.1% | | 1.00 | 1.13 | 11.45 |
| imported/leipzig/twain | 811 | 18777.32 ± 1.1% | not timed | not timed | 19379.16 ± 1.7% | 11860.37 ± 11.9% | not timed | not timed | 18762.70 ± 0.6% | | 1.00 | 0.97 | 1.58 |
| imported/leipzig/twain-insensitive | 965 | 9616.62 ± 1.0% | not timed | not timed | 4245.12 ± 0.4% | 37.78 ± 0.2% | not timed | not timed | 9700.18 ± 1.1% | | 0.99 | 2.27 | 254.51 |
| imported/leipzig/shing | 1540 | 14320.90 ± 2.8% | not timed | not timed | 13329.87 ± 2.6% | 34.09 ± 0.1% | not timed | not timed | 14552.99 ± 2.4% | | 0.98 | 1.07 | 420.09 |
| imported/leipzig/huck-saw | 262 | 8240.47 ± 2.8% | not timed | not timed | 5586.12 ± 0.4% | 31.80 ± 0.2% | not timed | not timed | 8403.49 ± 3.7% | | 0.98 | 1.48 | 259.14 |
| imported/leipzig/word-ending-nn | 262 | 602.57 ± 0.5% | not timed | not timed | 617.70 ± 0.2% | 24.71 ± 0.2% | not timed | not timed | 604.44 ± 0.3% | | 1.00 | 0.98 | 24.39 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10194.75 ± 0.6% | not timed | not timed | 4460.52 ± 0.9% | 11.52 ± 0.1% | not timed | not timed | 10240.77 ± 1.1% | | 1.00 | 2.29 | 885.24 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7751.27 ± 2.9% | not timed | not timed | 5472.28 ± 0.3% | 16.81 ± 2.1% | not timed | not timed | 7744.56 ± 3.9% | | 1.00 | 1.42 | 460.98 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4162.54 ± 1.5% | not timed | not timed | 404.19 ± 3.5% | 11.08 ± 0.1% | not timed | not timed | 4174.47 ± 1.1% | | 1.00 | 10.30 | 375.70 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7323.26 ± 2.0% | not timed | not timed | 615.27 ± 0.1% | 11.11 ± 0.0% | not timed | not timed | 7333.06 ± 4.0% | | 1.00 | 11.90 | 658.87 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7198.52 ± 3.5% | not timed | not timed | 615.33 ± 0.0% | 9.73 ± 0.0% | not timed | not timed | 7187.47 ± 5.0% | | 1.00 | 11.70 | 739.59 |
| imported/leipzig/tom-river | 2 | 6469.64 ± 2.1% | not timed | not timed | 5117.23 ± 0.7% | 30.96 ± 0.1% | not timed | not timed | 6522.93 ± 2.5% | | 0.99 | 1.26 | 208.99 |
| imported/leipzig/ing | 78424 | 600.18 ± 0.6% | not timed | not timed | 572.44 ± 0.1% | 28.24 ± 4.3% | not timed | not timed | 603.76 ± 1.0% | | 0.99 | 1.05 | 21.25 |
| imported/leipzig/ing-whitespace | 55248 | 1908.66 ± 1.2% | not timed | not timed | 2059.07 ± 0.6% | 20.61 ± 3.0% | not timed | not timed | 1939.56 ± 1.7% | | 0.98 | 0.93 | 92.63 |
| imported/leipzig/awyer-inn | 209 | 6347.72 ± 1.1% | not timed | not timed | 4255.71 ± 0.8% | 22.67 ± 0.1% | not timed | not timed | 6363.14 ± 1.3% | | 1.00 | 1.49 | 279.99 |
| imported/leipzig/quotes-bounded | 8886 | 2371.48 ± 1.1% | not timed | not timed | 2973.86 ± 1.4% | 38.29 ± 0.1% | not timed | not timed | 2381.65 ± 1.1% | | 1.00 | 0.80 | 61.93 |
| imported/leipzig/non-ascii-alternate | 2 | 12739.28 ± 2.4% | not timed | not timed | 5649.43 ± 0.4% | 50.68 ± 0.1% | not timed | not timed | 12890.48 ± 1.6% | | 0.99 | 2.25 | 251.39 |
| imported/leipzig/math-symbols | 69 | 1978.53 ± 0.8% | not timed | not timed | 613.57 ± 0.1% | 36.54 ± 0.2% | not timed | not timed | 1980.00 ± 1.1% | | 1.00 | 3.22 | 54.14 |
| imported/leipzig/bounded-strings-ending-z | 0 | 573.03 ± 0.1% | not timed | not timed | 615.98 ± 0.1% | 22.44 ± 0.1% | not timed | not timed | 570.29 ± 0.2% | | 1.00 | 0.93 | 25.54 |
| imported/lh3lh3-reb/uri | 17549 | 915.95 ± 0.3% | not timed | not timed | 1057.12 ± 0.2% | 28.28 ± 2.1% | not timed | not timed | 917.44 ± 0.2% | | 1.00 | 0.87 | 32.39 |
| imported/lh3lh3-reb/email | 15057 | 1317.40 ± 0.2% | not timed | not timed | 1160.45 ± 0.2% | 31.05 ± 2.5% | not timed | not timed | 1322.25 ± 0.2% | | 1.00 | 1.14 | 42.42 |
| imported/lh3lh3-reb/date | 668 | 1099.34 ± 0.3% | not timed | not timed | 1004.92 ± 0.5% | 50.38 ± 3.9% | not timed | not timed | 1102.18 ± 0.3% | | 1.00 | 1.09 | 21.82 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 656.96 ± 0.3% | not timed | not timed | 422.77 ± 0.0% | 15.80 ± 1.3% | not timed | not timed | 657.45 ± 0.2% | | 1.00 | 1.55 | 41.57 |
| imported/mariomka/email | 92 | 23578.56 ± 0.9% | not timed | not timed | 29485.99 ± 0.3% | 32.82 ± 0.1% | not timed | not timed | 23642.64 ± 0.9% | | 1.00 | 0.80 | 718.36 |
| imported/mariomka/uri | 5301 | 5524.36 ± 0.4% | not timed | not timed | 6044.87 ± 0.8% | 32.75 ± 0.2% | not timed | not timed | 5552.00 ± 1.1% | | 1.00 | 0.91 | 168.66 |
| imported/mariomka/ip | 5 | 2560.48 ± 3.0% | not timed | not timed | 2954.84 ± 1.2% | 21.06 ± 0.2% | not timed | not timed | 2553.31 ± 3.3% | | 1.00 | 0.87 | 121.56 |
| imported/rsc/no-exponential | 0 | 602.29 ± 0.1% | not timed | not timed | 318.79 ± 0.1% | 23.82 ± 0.1% | not timed | not timed | 606.96 ± 0.1% | | 0.99 | 1.89 | 25.29 |
| imported/rsc/literal | 1 | 2411.58 ± 6.5% | not timed | not timed | 1576.93 ± 3.8% | 190.59 ± 15.0% | not timed | not timed | 2412.68 ± 13.0% | | 1.00 | 1.53 | 12.65 |
| imported/rsc/not-literal | 2 | 874.84 ± 3.1% | not timed | not timed | 727.07 ± 0.4% | 46.47 ± 9.6% | not timed | not timed | 879.41 ± 0.2% | | 0.99 | 1.20 | 18.83 |
| imported/rsc/match-class | 1 | 1724.35 ± 0.2% | not timed | not timed | 1601.00 ± 0.2% | 58.39 ± 5.6% | not timed | not timed | 1723.83 ± 5.8% | | 1.00 | 1.08 | 29.53 |
| imported/rsc/match-class-in-range | 1 | 1717.06 ± 0.7% | not timed | not timed | 2394.32 ± 6.5% | 59.67 ± 13.1% | not timed | not timed | 1717.10 ± 2.9% | | 1.00 | 0.72 | 28.78 |
| imported/rsc/match-class-unicode | 1 | 552.63 ± 0.2% | not timed | not timed | 512.02 ± 0.1% | 72.51 ± 0.3% | not timed | not timed | 551.05 ± 0.2% | | 1.00 | 1.08 | 7.62 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1450.81 ± 0.2% | not timed | not timed | 932.71 ± 0.3% | 229.11 ± 0.6% | not timed | not timed | 1450.94 ± 0.1% | | 1.00 | 1.56 | 6.33 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21637.12 ± 0.3% | not timed | not timed | 14277.06 ± 0.1% | 3436.89 ± 1.0% | not timed | not timed | 21730.31 ± 0.1% | | 1.00 | 1.52 | 6.30 |
| imported/rsc/anchored-literal-short-match | 4 | 717.50 ± 2.0% | not timed | not timed | 491.05 ± 0.4% | 84.93 ± 6.6% | not timed | not timed | 721.66 ± 7.1% | | 0.99 | 1.46 | 8.45 |
| imported/rsc/anchored-literal-long-match | 4 | 10627.85 ± 2.1% | not timed | not timed | 7326.32 ± 0.2% | 1227.21 ± 8.8% | not timed | not timed | 10829.99 ± 2.0% | | 0.98 | 1.45 | 8.66 |
| imported/rsc/one-pass-short | 17 | 430.38 ± 1.5% | not timed | not timed | 213.64 ± 0.1% | 31.08 ± 10.2% | not timed | not timed | 432.35 ± 7.1% | | 1.00 | 2.01 | 13.85 |
| imported/rsc/one-pass-short-not | 17 | 266.68 ± 2.2% | not timed | not timed | 226.37 ± 0.3% | 29.75 ± 10.2% | not timed | not timed | 280.02 ± 2.7% | | 0.95 | 1.18 | 8.96 |
| imported/rsc/one-pass-long-prefix | 26 | 373.72 ± 8.3% | not timed | not timed | 278.01 ± 0.6% | 95.98 ± 14.6% | not timed | not timed | 384.43 ± 1.6% | | 0.97 | 1.34 | 3.89 |
| imported/rsc/one-pass-long-prefix-not | 26 | 382.14 ± 4.2% | not timed | not timed | 282.76 ± 0.8% | 65.59 ± 13.9% | not timed | not timed | 381.30 ± 2.2% | | 1.00 | 1.35 | 5.83 |
| imported/rsc/long-needle1 | 31 | 21897.90 ± 0.2% | not timed | not timed | 20145.08 ± 0.4% | 3.76 ± 0.2% | not timed | not timed | 21893.81 ± 0.3% | | 1.00 | 1.09 | 5818.17 |
| imported/rsc/long-needle2 | 31 | 22068.44 ± 0.2% | not timed | not timed | 216.61 ± 0.2% | 3.76 ± 0.3% | not timed | not timed | 22078.34 ± 0.1% | | 1.00 | 101.88 | 5869.44 |
| imported/rsc/easy0-32 | 26 | 1410.79 ± 0.5% | not timed | not timed | 1633.33 ± 1.3% | 148.56 ± 16.0% | not timed | not timed | 1411.55 ± 0.4% | | 1.00 | 0.86 | 9.50 |
| imported/rsc/easy0-1k | 26 | 12946.23 ± 0.2% | not timed | not timed | 12644.14 ± 0.8% | 2300.96 ± 15.1% | not timed | not timed | 12909.94 ± 1.8% | | 1.00 | 1.02 | 5.63 |
| imported/rsc/easy0-32k | 26 | 22688.72 ± 11.9% | not timed | not timed | 20481.20 ± 0.2% | 18807.67 ± 4.3% | not timed | not timed | 22700.25 ± 0.0% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21122.93 ± 3.7% | not timed | not timed | 19252.64 ± 3.4% | 34694.08 ± 5.2% | not timed | not timed | 21223.37 ± 4.1% | | 1.00 | 1.10 | 0.61 |
| imported/rsc/easy1-32 | 19 | 809.88 ± 2.7% | not timed | not timed | 638.90 ± 0.2% | 129.47 ± 16.1% | not timed | not timed | 811.26 ± 2.4% | | 1.00 | 1.27 | 6.26 |
| imported/rsc/easy1-1k | 19 | 16609.68 ± 2.7% | not timed | not timed | 13055.65 ± 0.1% | 2470.62 ± 15.0% | not timed | not timed | 16627.77 ± 0.4% | | 1.00 | 1.27 | 6.72 |
| imported/rsc/easy1-32k | 19 | 521202.36 ± 0.3% | not timed | not timed | 408585.56 ± 0.2% | 20526.84 ± 0.2% | not timed | not timed | 522750.50 ± 0.3% | | 1.00 | 1.28 | 25.39 |
| imported/rsc/easy1-1mb | 19 | 16697789.74 ± 0.3% | not timed | not timed | 13065898.45 ± 0.2% | 37963.33 ± 2.1% | not timed | not timed | 16749053.66 ± 0.2% | | 1.00 | 1.28 | 439.84 |
| imported/rsc/medium-32 | 27 | 779.27 ± 2.4% | not timed | not timed | 640.41 ± 0.4% | 69.92 ± 10.7% | not timed | not timed | 783.67 ± 0.5% | | 0.99 | 1.22 | 11.15 |
| imported/rsc/medium-1k | 27 | 13863.78 ± 0.9% | not timed | not timed | 11191.25 ± 0.1% | 72.15 ± 0.1% | not timed | not timed | 14019.90 ± 0.3% | | 0.99 | 1.24 | 192.16 |
| imported/rsc/medium-32k | 27 | 432188.29 ± 0.6% | not timed | not timed | 351743.57 ± 0.1% | 48.73 ± 0.1% | not timed | not timed | 436671.09 ± 0.1% | | 0.99 | 1.23 | 8869.08 |
| imported/rsc/medium-1mb | 27 | 13814590.74 ± 0.4% | not timed | not timed | 11412467.34 ± 0.5% | 48.72 ± 0.3% | not timed | not timed | 13968059.45 ± 0.5% | | 0.99 | 1.21 | 283552.00 |
| imported/rsc/hard-32 | 58 | 424.11 ± 2.1% | not timed | not timed | 365.88 ± 0.2% | 49.48 ± 9.0% | not timed | not timed | 423.78 ± 0.1% | | 1.00 | 1.16 | 8.57 |
| imported/rsc/hard-1k | 27 | 13595.88 ± 0.1% | not timed | not timed | 11513.07 ± 0.4% | 40.85 ± 0.1% | not timed | not timed | 13602.99 ± 0.1% | | 1.00 | 1.18 | 332.83 |
| imported/rsc/hard-32k | 27 | 424812.14 ± 0.1% | not timed | not timed | 362255.03 ± 0.0% | 29.35 ± 0.1% | not timed | not timed | 425547.47 ± 0.2% | | 1.00 | 1.17 | 14474.65 |
| imported/rsc/hard-1mb | 51 | 8453694.51 ± 0.1% | not timed | not timed | 7239401.04 ± 0.1% | 29.40 ± 0.0% | not timed | not timed | 8469295.40 ± 0.1% | | 1.00 | 1.17 | 287575.99 |
| imported/rsc/reallyhard0-32 | 58 | 269.03 ± 2.8% | not timed | not timed | 224.38 ± 0.1% | 49.69 ± 8.7% | not timed | not timed | 268.02 ± 0.1% | | 1.00 | 1.20 | 5.41 |
| imported/rsc/reallyhard0-1k | 27 | 586.08 ± 0.4% | not timed | not timed | 581.46 ± 0.1% | 40.83 ± 0.3% | not timed | not timed | 578.51 ± 0.5% | | 1.01 | 1.01 | 14.36 |
| imported/rsc/reallyhard0-32k | 27 | 603.13 ± 0.9% | not timed | not timed | 612.77 ± 0.1% | 29.12 ± 0.1% | not timed | not timed | 598.84 ± 0.2% | | 1.01 | 0.98 | 20.71 |
| imported/rsc/reallyhard0-1mb | 51 | 575.28 ± 0.5% | not timed | not timed | 612.98 ± 0.3% | 29.43 ± 0.3% | not timed | not timed | 570.42 ± 0.4% | | 1.01 | 0.94 | 19.55 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.02 ± 2.0% | not timed | not timed | 195.80 ± 0.3% | 60.84 ± 15.6% | not timed | not timed | 292.33 ± 2.0% | | 1.00 | 1.49 | 4.80 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6922.28 ± 0.1% | not timed | not timed | 5908.19 ± 0.4% | 32.72 ± 8.6% | not timed | not timed | 6961.32 ± 0.2% | | 0.99 | 1.17 | 211.58 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21737.41 ± 0.1% | not timed | not timed | 19344.93 ± 0.1% | 25.10 ± 1.9% | not timed | not timed | 21760.78 ± 0.0% | | 1.00 | 1.12 | 866.12 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21669.10 ± 2.3% | not timed | not timed | 20106.16 ± 2.3% | 25.21 ± 0.3% | not timed | not timed | 21531.86 ± 2.4% | | 1.01 | 1.08 | 859.52 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.19 ± 2.0% | not timed | not timed | 214.26 ± 0.1% | 60.01 ± 11.7% | not timed | not timed | 285.75 ± 1.8% | | 1.00 | 1.33 | 4.75 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5868.23 ± 0.2% | not timed | not timed | 6217.77 ± 0.3% | 34.40 ± 0.8% | not timed | not timed | 5873.02 ± 0.1% | | 1.00 | 0.94 | 170.60 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21160.50 ± 0.5% | not timed | not timed | 19427.86 ± 0.1% | 25.12 ± 0.6% | not timed | not timed | 21155.74 ± 0.1% | | 1.00 | 1.09 | 842.26 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21390.56 ± 0.9% | not timed | not timed | 19824.42 ± 1.1% | 25.22 ± 0.2% | not timed | not timed | 21398.97 ± 0.6% | | 1.00 | 1.08 | 848.01 |
| imported/sherlock/name-sherlock | 776 | 19913.55 ± 5.8% | not timed | not timed | 18813.15 ± 0.2% | 10079.19 ± 20.3% | not timed | not timed | 19930.39 ± 2.7% | | 1.00 | 1.06 | 1.98 |
| imported/sherlock/name-holmes | 2766 | 14737.67 ± 2.0% | not timed | not timed | 15673.10 ± 0.1% | 2968.27 ± 12.8% | not timed | not timed | 14928.77 ± 1.4% | | 0.99 | 0.94 | 4.97 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19923.99 ± 1.9% | not timed | not timed | 18756.47 ± 0.2% | 8016.63 ± 21.2% | not timed | not timed | 19928.19 ± 2.2% | | 1.00 | 1.06 | 2.49 |
| imported/sherlock/name-sherlock-casei | 816 | 15483.27 ± 0.6% | not timed | not timed | 4014.39 ± 0.1% | 32.43 ± 0.3% | not timed | not timed | 15498.30 ± 0.1% | | 1.00 | 3.86 | 477.42 |
| imported/sherlock/name-holmes-casei | 2802 | 9309.55 ± 5.2% | not timed | not timed | 3310.68 ± 0.1% | 37.38 ± 0.2% | not timed | not timed | 9284.47 ± 2.2% | | 1.00 | 2.81 | 249.03 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12308.09 ± 0.3% | not timed | not timed | 3953.49 ± 0.0% | 32.47 ± 0.4% | not timed | not timed | 12304.40 ± 0.3% | | 1.00 | 3.11 | 379.04 |
| imported/sherlock/name-whitespace | 1461 | 15327.39 ± 7.1% | not timed | not timed | 14530.49 ± 0.2% | 6920.00 ± 42.7% | not timed | not timed | 15360.13 ± 2.2% | | 1.00 | 1.05 | 2.21 |
| imported/sherlock/name-alt1 | 1142 | 11563.01 ± 0.2% | not timed | not timed | 16458.80 ± 1.2% | 4141.34 ± 21.3% | not timed | not timed | 11569.70 ± 3.2% | | 1.00 | 0.70 | 2.79 |
| imported/sherlock/name-alt2 | 3542 | 8837.54 ± 0.2% | not timed | not timed | 3832.79 ± 0.0% | 31.34 ± 0.2% | not timed | not timed | 8839.73 ± 0.2% | | 1.00 | 2.31 | 282.00 |
| imported/sherlock/name-alt3 | 4507 | 5521.76 ± 0.5% | not timed | not timed | 3634.81 ± 0.1% | 9.94 ± 4.0% | not timed | not timed | 5542.00 ± 0.2% | | 1.00 | 1.52 | 555.43 |
| imported/sherlock/name-alt3-casei | 4593 | 1515.90 ± 1.4% | not timed | not timed | 285.96 ± 0.3% | 6.44 ± 0.1% | not timed | not timed | 1519.77 ± 1.0% | | 1.00 | 5.30 | 235.36 |
| imported/sherlock/name-alt4 | 3686 | 6358.02 ± 0.1% | not timed | not timed | 3793.83 ± 0.1% | 31.24 ± 0.1% | not timed | not timed | 6414.18 ± 0.1% | | 0.99 | 1.68 | 203.50 |
| imported/sherlock/name-alt4-casei | 4254 | 2779.98 ± 2.8% | not timed | not timed | 2582.54 ± 0.1% | 19.82 ± 0.2% | not timed | not timed | 2796.95 ± 1.3% | | 0.99 | 1.08 | 140.25 |
| imported/sherlock/name-alt5 | 4028 | 6336.85 ± 0.2% | not timed | not timed | 3746.67 ± 0.1% | 21.89 ± 0.2% | not timed | not timed | 6353.33 ± 0.2% | | 1.00 | 1.69 | 289.52 |
| imported/sherlock/name-alt5-casei | 4104 | 3475.53 ± 1.8% | not timed | not timed | 2232.49 ± 0.2% | 14.33 ± 0.4% | not timed | not timed | 3490.24 ± 0.5% | | 1.00 | 1.56 | 242.54 |
| imported/sherlock/no-match-uncommon | 0 | 21980.57 ± 0.2% | not timed | not timed | 19888.95 ± 0.2% | 36832.85 ± 0.2% | not timed | not timed | 21997.55 ± 0.5% | | 1.00 | 1.11 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19845.04 ± 0.4% | not timed | not timed | 19874.24 ± 0.3% | 1280.86 ± 0.2% | not timed | not timed | 19852.70 ± 0.2% | | 1.00 | 1.00 | 15.49 |
| imported/sherlock/no-match-really-common | 0 | 15395.12 ± 0.4% | not timed | not timed | 18916.92 ± 0.5% | 1275.47 ± 0.5% | not timed | not timed | 15371.96 ± 0.2% | | 1.00 | 0.81 | 12.07 |
| imported/sherlock/the-lower | 21654 | 2221.98 ± 0.9% | not timed | not timed | 2330.30 ± 0.3% | 235.49 ± 14.2% | not timed | not timed | 2227.76 ± 1.3% | | 1.00 | 0.95 | 9.44 |
| imported/sherlock/the-upper | 2223 | 12125.66 ± 2.0% | not timed | not timed | 13606.00 ± 0.6% | 2645.40 ± 1.4% | not timed | not timed | 12337.46 ± 1.9% | | 0.98 | 0.89 | 4.58 |
| imported/sherlock/the-casei | 23961 | 1928.91 ± 1.2% | not timed | not timed | 1319.78 ± 0.2% | 34.65 ± 34.6% | not timed | not timed | 1928.28 ± 0.2% | | 1.00 | 1.46 | 55.66 |
| imported/sherlock/everything-greedy | 581881 | 277.84 ± 8.7% | not timed | not timed | 162.93 ± 0.1% | 28.77 ± 13.2% | not timed | not timed | 280.10 ± 0.4% | | 0.99 | 1.71 | 9.66 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.54 ± 0.2% | not timed | not timed | 214.32 ± 0.1% | 32.97 ± 0.1% | not timed | not timed | 491.17 ± 0.1% | | 1.00 | 2.30 | 14.94 |
| imported/sherlock/letters | 447175 | 59.94 ± 1.2% | not timed | not timed | 32.95 ± 0.2% | 6.19 ± 25.0% | not timed | not timed | 60.27 ± 0.5% | | 0.99 | 1.82 | 9.68 |
| imported/sherlock/letters-upper | 14180 | 443.08 ± 0.1% | not timed | not timed | 370.61 ± 0.1% | 28.77 ± 23.7% | not timed | not timed | 445.53 ± 3.5% | | 0.99 | 1.20 | 15.40 |
| imported/sherlock/letters-lower | 432995 | 61.12 ± 0.7% | not timed | not timed | 34.00 ± 0.2% | 5.31 ± 36.3% | not timed | not timed | 61.43 ± 0.8% | | 0.99 | 1.80 | 11.50 |
| imported/sherlock/words | 447639 | 113.04 ± 1.6% | not timed | not timed | 83.08 ± 0.0% | 13.30 ± 24.9% | not timed | not timed | 113.00 ± 0.7% | | 1.00 | 1.36 | 8.50 |
| imported/sherlock/before-holmes | 4073 | 10342.63 ± 0.4% | not timed | not timed | 8510.70 ± 0.5% | 23.78 ± 0.5% | not timed | not timed | 10370.97 ± 0.4% | | 1.00 | 1.22 | 434.99 |
| imported/sherlock/before-after-holmes | 2593 | 9640.30 ± 0.5% | not timed | not timed | 9572.82 ± 0.6% | 23.69 ± 1.0% | not timed | not timed | 9677.17 ± 0.7% | | 1.00 | 1.01 | 406.98 |
| imported/sherlock/holmes-cochar-watson | 150 | 5218.48 ± 0.2% | not timed | not timed | 3428.55 ± 0.1% | 31.07 ± 0.2% | not timed | not timed | 5210.06 ± 0.2% | | 1.00 | 1.52 | 167.95 |
| imported/sherlock/holmes-coword-watson | 14309 | 1270.98 ± 3.6% | not timed | not timed | 1121.73 ± 0.1% | 6.79 ± 0.2% | not timed | not timed | 1268.42 ± 1.0% | | 1.00 | 1.13 | 187.29 |
| imported/sherlock/quotes | 14437 | 1460.45 ± 0.3% | not timed | not timed | 1759.18 ± 1.3% | 35.18 ± 0.2% | not timed | not timed | 1454.89 ± 0.1% | | 1.00 | 0.83 | 41.51 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17346.28 ± 0.4% | not timed | not timed | 16270.26 ± 0.1% | 36.65 ± 0.4% | not timed | not timed | 17250.18 ± 0.2% | | 1.01 | 1.07 | 473.32 |
| imported/sherlock/word-ending-n | 35297 | 472.43 ± 0.2% | not timed | not timed | 409.91 ± 0.1% | 23.31 ± 22.3% | not timed | not timed | 473.44 ± 1.1% | | 1.00 | 1.15 | 20.27 |
| imported/sherlock/repeated-class-negation | 2130 | 12646.37 ± 0.4% | not timed | not timed | 10765.45 ± 0.5% | 11.59 ± 0.2% | not timed | not timed | 12674.73 ± 0.5% | | 1.00 | 1.17 | 1090.90 |
| imported/sherlock/ing-suffix | 20547 | 560.44 ± 0.3% | not timed | not timed | 514.76 ± 0.1% | 28.83 ± 0.2% | not timed | not timed | 560.30 ± 0.3% | | 1.00 | 1.09 | 19.44 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1657.82 ± 0.2% | not timed | not timed | 2084.39 ± 0.4% | 20.52 ± 0.3% | not timed | not timed | 1657.39 ± 0.5% | | 1.00 | 0.80 | 80.79 |
| opt/accelerate/whole-line | 239963 | 455.55 ± 0.3% | not timed | not timed | 373.13 ± 0.2% | 92.59 ± 16.9% | not timed | not timed | 457.06 ± 0.2% | | 1.00 | 1.22 | 4.92 |
| opt/accelerate/non-dna | 16745 | 428.09 ± 0.8% | not timed | not timed | 400.57 ± 0.1% | 29.46 ± 66.4% | not timed | not timed | 430.58 ± 0.2% | | 0.99 | 1.07 | 14.53 |
| opt/backtrack/words-english | 40536 | 134.16 ± 1.7% | not timed | not timed | 95.79 ± 0.1% | 19.77 ± 8.6% | not timed | not timed | 134.47 ± 2.3% | | 1.00 | 1.40 | 6.79 |
| opt/fixed-length/too-small-ascii | 0 | 1319.99 ± 0.7% | not timed | not timed | 648.74 ± 0.4% | 80.09 ± 0.6% | not timed | not timed | 1335.19 ± 0.6% | | 0.99 | 2.03 | 16.48 |
| opt/fixed-length/too-big-ascii | 0 | 10308.92 ± 0.6% | not timed | not timed | 5476.96 ± 0.1% | 123.06 ± 2.0% | not timed | not timed | 10339.13 ± 0.5% | | 1.00 | 1.88 | 83.77 |
| opt/fixed-length/go33484-1 | 0 | 1983315.71 ± 0.3% | not timed | not timed | 1048864.25 ± 0.2% | 61526.11 ± 0.3% | not timed | not timed | 1979306.54 ± 0.5% | | 1.00 | 1.89 | 32.24 |
| opt/fixed-length/go33484-2 | 0 | 1982016.88 ± 0.4% | not timed | not timed | 1036982.65 ± 0.2% | 32601.03 ± 1.1% | not timed | not timed | 1978095.64 ± 0.3% | | 1.00 | 1.91 | 60.80 |
| opt/fixed-length/go33484-3 | 0 | 198235.74 ± 1.1% | not timed | not timed | 105329.86 ± 0.3% | 761.52 ± 0.2% | not timed | not timed | 197904.36 ± 0.7% | | 1.00 | 1.88 | 260.32 |
| opt/literal-alt/one-pattern | 1 | 559.76 ± 6.8% | not timed | not timed | 541.40 ± 0.4% | 0.39 ± 0.2% | not timed | not timed | 561.14 ± 1.8% | | 1.00 | 1.03 | 1443.38 |
| opt/onepass/fn-predicate | 916 | 383.26 ± 0.8% | not timed | not timed | 341.79 ± 0.2% | 197.67 ± 15.7% | not timed | not timed | 384.36 ± 1.0% | | 1.00 | 1.12 | 1.94 |
| opt/onepass/first-three-words-english | 35128 | 180.86 ± 9.1% | not timed | not timed | 204.57 ± 0.2% | 80.56 ± 17.0% | not timed | not timed | 185.52 ± 2.1% | | 0.97 | 0.88 | 2.25 |
| opt/prefilter/literal-english | 1 | 18851.55 ± 0.6% | not timed | not timed | 19075.17 ± 0.6% | 17178.97 ± 0.5% | not timed | not timed | 18908.92 ± 0.3% | | 1.00 | 0.99 | 1.10 |
| opt/prefilter/literal-casei-english | 1 | 13235.92 ± 0.4% | not timed | not timed | 4311.89 ± 0.1% | 32.65 ± 0.4% | not timed | not timed | 13248.13 ± 0.5% | | 1.00 | 3.07 | 405.37 |
| opt/prefilter/literal-russian | 1 | 20739.80 ± 0.9% | not timed | not timed | 19287.04 ± 1.2% | 3317.90 ± 0.3% | not timed | not timed | 20686.38 ± 0.5% | | 1.00 | 1.08 | 6.25 |
| opt/prefilter/literal-casei-russian | 1 | 8522.21 ± 0.7% | not timed | not timed | 3887.01 ± 0.1% | 31.83 ± 0.4% | not timed | not timed | 8526.82 ± 1.0% | | 1.00 | 2.19 | 267.70 |
| opt/prefilter/rust-functions | 948 | 6814.52 ± 0.2% | not timed | not timed | 8964.87 ± 0.2% | 1876.35 ± 0.5% | not timed | not timed | 6815.21 ± 0.3% | | 1.00 | 0.76 | 3.63 |
| opt/reverse-anchored/word-end | 1 | 29677927.66 ± 0.0% | not timed | not timed | 21434569.55 ± 0.1% | 50.10 ± 0.2% | not timed | not timed | 29494206.33 ± 0.1% | | 1.01 | 1.38 | 592344.24 |
| opt/reverse-inner/holmes | 2593 | 9657.09 ± 0.5% | not timed | not timed | 9587.62 ± 0.3% | 23.70 ± 1.1% | not timed | not timed | 9684.10 ± 0.7% | | 1.00 | 1.01 | 407.46 |
| opt/reverse-inner/email | 47 | 35743.74 ± 2.3% | not timed | not timed | 44603.16 ± 1.0% | 32.45 ± 0.1% | not timed | not timed | 36089.60 ± 2.2% | | 0.99 | 0.80 | 1101.53 |
| opt/reverse-inner/factored-prefix | 3542 | 594.35 ± 0.5% | not timed | not timed | 594.31 ± 0.0% | 12.50 ± 0.7% | not timed | not timed | 593.92 ± 0.6% | | 1.00 | 1.00 | 47.55 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20368.67 ± 0.2% | not timed | not timed | 616.46 ± 0.2% | 75.04 ± 0.1% | not timed | not timed | 20566.53 ± 0.1% | | 0.99 | 33.04 | 271.43 |
| opt/reverse-inner/no-quadratic-forward | 0 | 675.03 ± 4.5% | not timed | not timed | 288.31 ± 0.4% | 24.87 ± 0.1% | not timed | not timed | 670.13 ± 4.8% | | 1.01 | 2.34 | 27.14 |
| opt/reverse-suffix/holmes | 4073 | 10338.22 ± 0.4% | not timed | not timed | 8511.77 ± 0.3% | 23.86 ± 0.9% | not timed | not timed | 10355.55 ± 0.4% | | 1.00 | 1.21 | 433.28 |
| opt/reverse-suffix/no-quadratic | 0 | 20446.80 ± 0.2% | not timed | not timed | 615.46 ± 0.1% | 74.86 ± 0.1% | not timed | not timed | 20557.19 ± 0.2% | | 0.99 | 33.22 | 273.15 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.03 ± 10.2% | not timed | not timed | 129.83 ± 0.1% | 13.46 ± 14.6% | not timed | not timed | 158.53 ± 3.3% | | 1.00 | 1.22 | 11.82 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 156.02 ± 3.1% | not timed | not timed | 129.89 ± 0.1% | 13.35 ± 14.6% | not timed | not timed | 160.76 ± 0.2% | | 0.97 | 1.20 | 11.69 |
| reported/i1095-word-repetition/unicode-search | 512 | 197.49 ± 20.7% | not timed | not timed | 0.55 ± 0.5% | 113.29 ± 0.6% | not timed | not timed | 203.74 ± 24.1% | | 0.97 | 359.31 | 1.74 |
| reported/i1095-word-repetition/ascii-search | 256 | 316.97 ± 0.3% | not timed | not timed | 294.37 ± 0.2% | 103.23 ± 8.0% | not timed | not timed | 315.57 ± 3.8% | | 1.00 | 1.08 | 3.07 |
| reported/i13-subset-regex/original-ascii | 4094 | 10176.32 ± 1.1% | not timed | not timed | 4456.42 ± 0.7% | 11.50 ± 0.2% | not timed | not timed | 10223.75 ± 2.0% | | 1.00 | 2.28 | 885.15 |
| reported/i13-subset-regex/original-unicode | 4094 | 10177.46 ± 1.2% | not timed | not timed | 250.49 ± 3.4% | 11.53 ± 0.0% | not timed | not timed | 10165.78 ± 1.0% | | 1.00 | 40.63 | 882.80 |
| reported/i13-subset-regex/big-ascii | 1955 | 9666.41 ± 3.1% | not timed | not timed | 68.15 ± 3.7% | 9.86 ± 0.0% | not timed | not timed | 9648.22 ± 3.2% | | 1.00 | 141.84 | 980.85 |
| reported/i13-subset-regex/big-unicode | 1955 | 9627.95 ± 2.7% | not timed | not timed | 12.28 ± 54.9% | 9.86 ± 0.0% | not timed | not timed | 9723.50 ± 2.6% | | 0.99 | 784.13 | 976.51 |
| reported/i13-subset-regex/huge-ascii | 55 | 9205.12 ± 2.3% | not timed | not timed | 11.04 ± 0.0% | 8.76 ± 0.1% | not timed | not timed | 9213.47 ± 3.6% | | 1.00 | 833.62 | 1050.24 |
| reported/i13-subset-regex/huge-unicode | 55 | 9187.15 ± 2.7% | not timed | not timed | 11.01 ± 0.4% | 8.78 ± 0.1% | not timed | not timed | 9272.26 ± 2.1% | | 0.99 | 834.10 | 1046.57 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.07 ± 0.1% | not timed | not timed | 11.05 ± 0.1% | 8.77 ± 1.0% | not timed | not timed | 6.01 ± 0.1% | | 1.01 | 0.55 | 0.69 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.08 ± 0.1% | not timed | not timed | 11.02 ± 0.4% | 8.76 ± 0.2% | not timed | not timed | 6.03 ± 0.1% | | 1.01 | 0.55 | 0.69 |
| reported/i787-keywords/ascii | 5674 | 481.34 ± 0.3% | not timed | not timed | 104.42 ± 0.2% | 6.62 ± 0.2% | not timed | not timed | 480.38 ± 0.3% | | 1.00 | 4.61 | 72.68 |
| reported/i787-keywords/opt-ascii | 5674 | 479.22 ± 0.2% | not timed | not timed | 275.66 ± 0.2% | 10.27 ± 0.2% | not timed | not timed | 481.14 ± 0.4% | | 1.00 | 1.74 | 46.66 |
| slow/quadratic-regex-1x | 100 | 7.17 ± 0.2% | not timed | not timed | 4.70 ± 0.2% | 0.05 ± 0.2% | not timed | not timed | 7.10 ± 0.1% | | 1.01 | 1.52 | 145.49 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.76 ± 0.1% | 0.01 ± 0.3% | not timed | not timed | 3.35 ± 0.3% | | 1.03 | 1.25 | 270.84 |
| slow/quadratic-haystack-1x | 100 | 22.58 ± 6.7% | not timed | not timed | 10.05 ± 0.2% | 1.01 ± 13.5% | not timed | not timed | 22.78 ± 1.9% | | 0.99 | 2.25 | 22.32 |
| slow/quadratic-haystack-2x | 200 | 20.15 ± 1.1% | not timed | not timed | 5.55 ± 0.2% | 0.54 ± 0.6% | not timed | not timed | 20.24 ± 7.7% | | 1.00 | 3.63 | 37.04 |
| unicode/codepoints/any-one | 1112064 | 292.90 ± 0.3% | not timed | not timed | 173.87 ± 0.1% | 18.35 ± 1.7% | not timed | not timed | 293.92 ± 0.4% | | 1.00 | 1.68 | 15.96 |
| unicode/codepoints/any-all | 4382592 | 291.58 ± 1.0% | not timed | not timed | 245.66 ± 0.1% | 117.56 ± 0.1% | not timed | not timed | 291.90 ± 1.0% | | 1.00 | 1.19 | 2.48 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.74 ± 0.6% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 604.23 ± 0.6% | not timed | not timed | 616.07 ± 0.2% | 135.54 ± 0.1% | not timed | not timed | 602.59 ± 0.3% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.38 ± 0.2% | not timed | not timed | 39.37 ± 0.3% | 3.90 ± 1.3% | not timed | not timed | 45.16 ± 0.3% | | 1.00 | 1.15 | 11.63 |
| unicode/overlapping-words/english | 6156 | 26.45 ± 3.2% | not timed | not timed | 6.17 ± 0.3% | 2.36 ± 0.1% | not timed | not timed | 26.09 ± 3.5% | | 1.01 | 4.29 | 11.21 |
| unicode/overlapping-words/russian | 5710 | 13.06 ± 7.4% | not timed | not timed | 5.42 ± 0.1% | 6.24 ± 9.4% | not timed | not timed | 12.81 ± 0.3% | | 1.02 | 2.41 | 2.09 |
| unicode/word/boundary-any-english | 450561 | 122.62 ± 4.0% | not timed | not timed | 83.00 ± 0.4% | 11.24 ± 19.9% | not timed | not timed | 126.33 ± 0.6% | | 0.97 | 1.48 | 10.91 |
| unicode/word/boundary-long-english | 3466 | 607.34 ± 0.3% | not timed | not timed | 604.18 ± 0.1% | 32.62 ± 0.3% | not timed | not timed | 608.55 ± 1.8% | | 1.00 | 1.01 | 18.62 |
| unicode/word/around-holmes-english | 27 | 17745.76 ± 1.0% | not timed | not timed | 19125.74 ± 0.5% | 22.24 ± 1.7% | not timed | not timed | 17727.13 ± 0.4% | | 1.00 | 0.93 | 798.08 |
| wild/bibleref/long | 874 | 568.82 ± 0.2% | not timed | not timed | 585.63 ± 0.1% | 6.78 ± 0.2% | not timed | not timed | 567.26 ± 0.1% | | 1.00 | 0.97 | 83.95 |
| wild/bibleref/short | 30 | 29.28 ± 9.3% | not timed | not timed | 32.56 ± 0.5% | 14.14 ± 11.3% | not timed | not timed | 29.56 ± 1.9% | | 0.99 | 0.90 | 2.07 |
| wild/bibleref/line | 874 | 394.30 ± 0.1% | not timed | not timed | 225.76 ± 0.4% | 9.17 ± 0.5% | not timed | not timed | 396.11 ± 0.1% | | 1.00 | 1.75 | 42.98 |
| wild/caddy/caddy | 6 | 420.14 ± 9.3% | not timed | not timed | 251.06 ± 0.1% | 68.15 ± 14.1% | not timed | not timed | 420.33 ± 0.4% | | 1.00 | 1.67 | 6.16 |
| wild/dot-star-capture/rust-src-tools | 6 | 1056.73 ± 0.9% | not timed | not timed | 344.04 ± 0.1% | 13.54 ± 0.2% | not timed | not timed | 1058.31 ± 0.7% | | 1.00 | 3.07 | 78.06 |
| wild/ruff/noqa | 84 | 442.22 ± 0.3% | not timed | not timed | 484.34 ± 0.1% | 19.61 ± 2.1% | not timed | not timed | 443.65 ± 2.6% | | 1.00 | 0.91 | 22.55 |
| wild/ruff/unnecessary-coding-comment | 16 | 974.28 ± 0.7% | not timed | not timed | 700.67 ± 0.4% | 135.89 ± 10.9% | not timed | not timed | 978.48 ± 0.4% | | 1.00 | 1.39 | 7.17 |
| wild/ruff/string-quote-prefix | 2972 | 1403.73 ± 0.8% | not timed | not timed | 504.18 ± 0.1% | 315.07 ± 26.4% | not timed | not timed | 1420.78 ± 0.8% | | 0.99 | 2.78 | 4.46 |
| wild/ruff/space-around-operator | 1224378 | 225.51 ± 2.0% | not timed | not timed | 189.32 ± 0.1% | 18.54 ± 1.9% | not timed | not timed | 226.36 ± 2.1% | | 1.00 | 1.19 | 12.16 |
| wild/ruff/shebang | 282 | 1012.94 ± 0.4% | not timed | not timed | 330.53 ± 0.1% | 112.06 ± 11.8% | not timed | not timed | 1023.18 ± 0.4% | | 0.99 | 3.06 | 9.04 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13530.48 ± 0.5% | not timed | not timed | 13830.40 ± 0.5% | 6901.46 ± 0.7% | not timed | not timed | 13524.57 ± 0.5% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12826.36 ± 0.3% | not timed | not timed | 13498.26 ± 0.9% | 6389.65 ± 0.5% | not timed | not timed | 12818.58 ± 0.3% | | 1.00 | 0.95 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12658.20 ± 0.4% | not timed | not timed | 13668.94 ± 0.4% | 6601.02 ± 0.6% | not timed | not timed | 12663.30 ± 0.6% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9724.78 ± 0.5% | not timed | not timed | 13575.93 ± 3.4% | 6684.74 ± 5.9% | not timed | not timed | 9709.84 ± 5.3% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 460.30 ± 0.5% | not timed | not timed | 64.78 ± 0.4% | 2.21 ± 0.7% | not timed | not timed | 460.72 ± 0.5% | | 1.00 | 7.11 | 208.63 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 2.4% | not timed | not timed | 0.01 ± 0.9% | 0.01 ± 26.2% | not timed | not timed | 0.03 ± 42.1% | | 1.00 | 3.07 | 4.12 |
| dictionary/compile/english-15 | 1 | 0.35 ± 3.6% | not timed | not timed | 0.07 ± 1.1% | 0.10 ± 7.3% | not timed | not timed | 0.35 ± 21.9% | | 1.00 | 5.10 | 3.45 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 0.7% | not timed | not timed | 0.02 ± 1.3% | 34.65 ± 5.0% | not timed | not timed | 0.23 ± 2.8% | | 1.00 | 12.54 | 0.0067 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.54 ± 2.6% | not timed | not timed | 11.51 ± 0.6% | 50.53 ± 23.8% | not timed | not timed | 47.75 ± 3.2% | | 1.00 | 4.13 | 0.94 |
| reported/i787-keywords/compile | 1 | 36.14 ± 5.7% | not timed | not timed | 2.11 ± 0.7% | 16.61 ± 36.7% | not timed | not timed | 36.74 ± 5.7% | | 0.98 | 17.09 | 2.18 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 399.67 ± 6.6% | not timed | not timed | 123.38 ± 0.2% | 571.95 ± 5.9% | not timed | not timed | 425.58 ± 6.9% | | 0.94 | 3.24 | 0.70 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 49.08 ± 1.5% | not timed | not timed | 4.08 ± 1.0% | 42.98 ± 7.3% | not timed | not timed | 49.41 ± 2.5% | | 0.99 | 12.04 | 1.14 |
| unicode/compile/one-letter | 53 | 6.60 ± 10.6% | not timed | not timed | 4.53 ± 0.5% | 63.56 ± 5.1% | not timed | not timed | 6.69 ± 13.9% | | 0.99 | 1.46 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.04 ± 5.7% | not timed | not timed | 0.10 ± 0.9% | 64.66 ± 18.8% | not timed | not timed | 1.06 ± 18.5% | | 0.99 | 10.54 | 0.0161 |
| unicode/compile/fifty-letters-ascii | 1 | 241.35 ± 4.5% | not timed | not timed | 52.83 ± 0.3% | 176.48 ± 33.8% | not timed | not timed | 246.45 ± 4.2% | | 0.98 | 4.57 | 1.37 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 368.30 ± 18.1% | not timed | not timed | 47.19 ± 0.6% | 693.31 ± 14.4% | not timed | not timed | 373.37 ± 26.3% | | 0.99 | 7.80 | 0.53 |
| unicode/compile/match-every-line-ascii | 4 | 680.83 ± 9.0% | not timed | not timed | 143.40 ± 0.3% | 681.36 ± 30.0% | not timed | not timed | 681.59 ± 21.9% | | 1.00 | 4.75 | 1.00 |
| unicode/compile/negated-class-matches-codepoint | 1 | 335.02 ± 7.3% | not timed | not timed | 50.45 ± 0.3% | 1076.17 ± 24.0% | not timed | not timed | 338.04 ± 7.6% | | 0.99 | 6.64 | 0.31 |
| wild/bibleref/compile | 3 | 5.80 ± 19.3% | not timed | not timed | 1.91 ± 0.5% | 30.68 ± 12.7% | not timed | not timed | 6.00 ± 19.8% | | 0.97 | 3.04 | 0.19 |
| wild/url/compile | 1 | 0.56 ± 16.6% | not timed | not timed | 0.14 ± 0.7% | 0.44 ± 31.8% | not timed | not timed | 0.56 ± 15.3% | | 0.99 | 3.87 | 1.25 |

