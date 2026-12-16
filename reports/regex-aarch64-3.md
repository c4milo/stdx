# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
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
| literal: a word | 217 | 18837.82 ± 6.7% | 10631.03 ± 1.5% | 28.55 ± 0.4% | 17583.24 ± 3.7% | 9203.71 ± 6.0% | 16.89 ± 0.3% | 85.71 ± 0.4% | 18895.94 ± 4.6% | 1.77 | 1.00 | 1.07 | 2.05 |
| literal: a word that is not there | 0 | 21286.65 ± 6.5% | 9739.28 ± 1.0% | 28.48 ± 0.6% | 19158.36 ± 3.9% | 26481.92 ± 5.0% | 16.80 ± 0.2% | 81.67 ± 0.2% | 21028.48 ± 2.7% | 2.19 | 1.01 | 1.11 | 0.80 |
| literal: one of four words | 661 | 6441.57 ± 0.4% | 1765.59 ± 0.3% | 15.48 ± 0.6% | 3944.25 ± 0.2% | 21.85 ± 0.1% | 5.41 ± 0.1% | 6.72 ± 0.3% | 6439.59 ± 0.6% | 3.65 | 1.00 | 1.63 | 294.86 |
| literal: a word in any case | 217 | 14185.62 ± 0.8% | 1905.59 ± 0.3% | 21.58 ± 0.1% | 3972.58 ± 0.7% | 38.07 ± 0.2% | refused | differs | 14194.43 ± 0.7% | 7.44 | 1.00 | 3.57 | 372.65 |
| literal: an href attribute | 33 | 15849.38 ± 1.7% | 611.13 ± 0.9% | 26.49 ± 0.4% | 17072.84 ± 2.4% | 2256.97 ± 0.6% | 13.04 ± 0.4% | 74.78 ± 0.6% | 15781.65 ± 1.0% | 25.93 | 1.00 | 0.93 | 7.02 |
| literal: a word, second text | 123 | 19493.71 ± 6.6% | 4511.97 ± 0.8% | 28.21 ± 0.5% | 17483.19 ± 3.3% | 7511.15 ± 5.5% | 18.96 ± 0.4% | 69.27 ± 0.2% | 18923.57 ± 7.2% | 4.32 | 1.03 | 1.11 | 2.60 |
| class: two capitalized words | 1331 | 1154.45 ± 0.5% | 601.86 ± 0.6% | 26.66 ± 0.3% | 585.42 ± 0.0% | 40.73 ± 0.1% | 14.40 ± 0.2% | 68.12 ± 0.4% | 1153.47 ± 0.3% | 1.92 | 1.00 | 1.97 | 28.34 |
| class: a word that ends in ing | 3399 | 574.91 ± 0.3% | 575.46 ± 0.6% | 18.43 ± 0.1% | 547.91 ± 0.1% | 29.66 ± 2.6% | 7.91 ± 0.2% | 18.17 ± 0.7% | 576.27 ± 0.4% | 1.00 | 1.00 | 1.05 | 19.38 |
| class: a word in capitals | 2332 | 1531.90 ± 0.4% | 606.04 ± 0.4% | 28.04 ± 1.2% | 572.43 ± 0.1% | 43.51 ± 16.7% | 16.36 ± 0.2% | 82.84 ± 0.3% | 1534.18 ± 0.2% | 2.53 | 1.00 | 2.68 | 35.21 |
| class: a number | 8288 | 2593.36 ± 0.4% | 846.87 ± 0.1% | 27.74 ± 0.7% | 1725.48 ± 0.1% | 41.13 ± 16.5% | 0.54 ± 0.8% | 56.64 ± 1.1% | 2594.69 ± 0.4% | 3.06 | 1.00 | 1.50 | 63.05 |
| class: two capitalized words, second text | 5359 | 522.14 ± 0.5% | 527.85 ± 0.3% | 24.20 ± 0.2% | 485.79 ± 0.1% | 35.53 ± 14.6% | 16.19 ± 0.2% | 63.49 ± 0.2% | 521.14 ± 0.1% | 0.99 | 1.00 | 1.07 | 14.70 |
| other: a word between two words | 6104 | 784.64 ± 0.3% | 599.90 ± 0.2% | 24.19 ± 0.2% | 739.93 ± 0.2% | 109.50 ± 12.6% | 10.96 ± 0.3% | 69.01 ± 0.4% | 785.17 ± 0.2% | 1.31 | 1.00 | 1.06 | 7.17 |
| other: a number before a unit, second text | 1481 | 6072.49 ± 1.4% | 1133.65 ± 0.2% | 27.01 ± 0.3% | 5659.14 ± 1.5% | 40.80 ± 0.1% | 17.11 ± 0.1% | 66.82 ± 0.3% | 6061.92 ± 0.3% | 5.36 | 1.00 | 1.07 | 148.84 |
| other: a heading's start tag | 110 | 14148.39 ± 1.0% | 743.66 ± 0.1% | 27.72 ± 0.5% | 1710.54 ± 0.1% | 1565.89 ± 4.1% | 15.73 ± 0.5% | 88.22 ± 0.2% | 14104.26 ± 2.0% | 19.03 | 1.00 | 8.27 | 9.04 |
| other: a whole word | 217 | 15916.59 ± 1.2% | 602.36 ± 0.6% | 28.81 ± 0.1% | 14528.05 ± 1.4% | 49.40 ± 0.2% | 12.98 ± 0.1% | 55.80 ± 0.2% | 16070.27 ± 2.1% | 26.42 | 0.99 | 1.10 | 322.21 |
| other: a line's first word, second text | 3716 | 2588.94 ± 0.6% | 592.82 ± 0.2% | 30.59 ± 0.4% | 1715.76 ± 0.8% | 62.49 ± 8.4% | refused | refused | 2603.63 ± 1.0% | 4.37 | 0.99 | 1.51 | 41.43 |
| other: fourteen octets before an x | 87 | 21429.35 ± 2.3% | 238.07 ± 0.6% | 7.53 ± 0.1% | 3969.60 ± 1.2% | 10.63 ± 0.3% | differs | 17.67 ± 0.2% | 20938.79 ± 7.3% | 90.01 | 1.02 | 5.40 | 2015.21 |
| other: a Greek word | 21815 | 530.31 ± 0.4% | 423.86 ± 0.3% | 38.33 ± 0.2% | 290.58 ± 0.3% | 46.96 ± 13.6% | differs | refused | 529.75 ± 0.6% | 1.25 | 1.00 | 1.83 | 11.29 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.64 ± 0.1% | 29.66 ± 0.3% | 1.00 ± 0.3% | 19.85 ± 0.1% | 2.75 ± 9.5% | differs | 4.00 ± 0.1% | 29.60 ± 0.3% | 1.00 | 1.00 | 1.49 | 10.77 |
| a UUID | 32895 | 24.77 ± 0.4% | 24.63 ± 0.2% | 0.83 ± 0.2% | 15.17 ± 0.8% | 3.10 ± 0.7% | 0.73 ± 0.1% | 3.61 ± 0.6% | 24.65 ± 0.4% | 1.01 | 1.00 | 1.63 | 7.98 |
| an IPv4 address | 33176 | 39.27 ± 0.3% | 39.27 ± 0.2% | 2.30 ± 0.2% | 29.14 ± 0.6% | 6.64 ± 0.2% | differs | 4.16 ± 0.1% | 39.26 ± 0.1% | 1.00 | 1.00 | 1.35 | 5.91 |
| a date and time | 32954 | 34.15 ± 0.2% | 34.31 ± 0.3% | 1.61 ± 0.1% | 21.51 ± 0.5% | 7.07 ± 0.0% | 1.25 ± 0.1% | 7.14 ± 0.2% | 34.19 ± 0.2% | 1.00 | 1.00 | 1.59 | 4.83 |
| a field path | 32606 | 33.04 ± 0.1% | 33.06 ± 0.2% | 1.14 ± 0.1% | 23.32 ± 0.2% | 3.51 ± 1.1% | differs | 2.91 ± 0.4% | 33.01 ± 0.2% | 1.00 | 1.00 | 1.42 | 9.41 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.08 ± 0.4% | 11.11 ± 0.4% | 11.12 ± 0.5% | 11.39 ± 0.1% | 4.97 ± 1.2% | 0.94 ± 0.4% | none | 11.10 ± 0.2% | 1.00 | 1.00 | 0.97 | 2.23 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 222.70 ± 0.5% | 222.40 ± 0.3% | 263.70 ± 0.1% | 86.76 ± 0.7% | 220.31 ± 1.4% | 481.99 ± 0.2% | 3764.93 ± 0.8% | 222.75 ± 0.4% | 1.00 | 1.00 | 2.57 | 1.01 |
| a UUID | 62 | 152.49 ± 0.5% | 152.48 ± 0.2% | 170.88 ± 0.2% | 45.90 ± 0.9% | 98.25 ± 0.8% | 187.35 ± 2.1% | 4511.41 ± 1.3% | 152.70 ± 0.9% | 1.00 | 1.00 | 3.32 | 1.55 |
| an IPv4 address | 29 | 416.12 ± 1.5% | 415.94 ± 0.5% | 580.62 ± 0.6% | 78.55 ± 1.6% | 130.74 ± 1.5% | 310.37 ± 2.3% | 7658.45 ± 0.1% | 415.87 ± 0.7% | 1.00 | 1.00 | 5.30 | 3.18 |
| a date and time | 56 | 282.72 ± 0.2% | 282.79 ± 0.3% | 349.52 ± 0.4% | 73.89 ± 0.5% | 136.16 ± 1.1% | 330.65 ± 0.5% | 4977.64 ± 1.0% | 282.93 ± 0.2% | 1.00 | 1.00 | 3.83 | 2.08 |
| a field path | 39 | 225.86 ± 0.4% | 225.79 ± 0.3% | 267.12 ± 0.2% | 79.49 ± 0.5% | 204.95 ± 1.1% | 518.48 ± 0.3% | 4864.53 ± 0.3% | 225.81 ± 0.3% | 1.00 | 1.00 | 2.84 | 1.10 |
| literal: a word | 7 | 573.14 ± 0.5% | 615.94 ± 0.3% | 1055.23 ± 0.1% | 495.94 ± 0.3% | 626.75 ± 1.3% | 964.32 ± 0.5% | 30656.12 ± 0.3% | 573.62 ± 0.4% | 0.93 | 1.00 | 1.16 | 0.91 |
| literal: a word that is not there | 8 | 544.56 ± 0.2% | 583.06 ± 0.3% | 980.99 ± 0.7% | 455.55 ± 0.1% | 599.84 ± 1.4% | 910.27 ± 0.5% | 29458.37 ± 0.2% | 544.61 ± 0.2% | 0.93 | 1.00 | 1.20 | 0.91 |
| literal: one of four words | 26 | 233.99 ± 0.5% | 355.61 ± 0.6% | 470.91 ± 1.0% | 51.01 ± 0.6% | 241.96 ± 1.7% | 374.73 ± 0.4% | 15649.76 ± 0.4% | 233.74 ± 0.5% | 0.66 | 1.00 | 4.59 | 0.97 |
| literal: a word in any case | 11 | 431.92 ± 0.3% | 458.90 ± 0.4% | 668.36 ± 0.4% | 15.31 ± 0.3% | 649.45 ± 1.9% | refused | 23751.24 ± 0.3% | 432.04 ± 0.1% | 0.94 | 1.00 | 28.22 | 0.67 |
| literal: an href attribute | 12 | 302.71 ± 0.5% | 311.78 ± 0.5% | 397.22 ± 0.6% | 45.43 ± 0.8% | 500.38 ± 1.3% | 780.25 ± 0.4% | 22451.63 ± 0.3% | 302.63 ± 0.4% | 0.97 | 1.00 | 6.66 | 0.60 |
| literal: a word, second text | 10 | 499.15 ± 0.6% | 542.20 ± 0.7% | 869.78 ± 0.9% | 402.26 ± 0.5% | 537.25 ± 1.7% | 806.72 ± 0.6% | 27574.70 ± 0.2% | 499.53 ± 0.3% | 0.92 | 1.00 | 1.24 | 0.93 |
| class: two capitalized words | 23 | 432.02 ± 0.2% | 457.78 ± 0.3% | 667.46 ± 0.4% | 100.76 ± 2.6% | 505.07 ± 1.1% | 753.44 ± 0.2% | 6383.26 ± 0.1% | 432.71 ± 0.3% | 0.94 | 1.00 | 4.29 | 0.86 |
| class: a word that ends in ing | 9 | 534.10 ± 0.3% | 593.15 ± 0.5% | 1021.32 ± 0.2% | 131.62 ± 0.5% | 754.70 ± 2.3% | 1095.78 ± 0.5% | 15942.05 ± 0.1% | 533.22 ± 0.3% | 0.90 | 1.00 | 4.06 | 0.71 |
| class: a word in capitals | 16 | 504.23 ± 0.5% | 537.69 ± 0.3% | 870.12 ± 0.0% | 135.15 ± 1.1% | 754.53 ± 1.8% | 1001.94 ± 0.8% | 8408.06 ± 0.1% | 503.93 ± 0.2% | 0.94 | 1.00 | 3.73 | 0.67 |
| class: a number | 6 | 636.19 ± 0.1% | 691.70 ± 0.4% | 1324.94 ± 0.1% | 41.93 ± 1.0% | 1393.33 ± 0.9% | 1840.15 ± 0.9% | 23199.06 ± 0.2% | 636.24 ± 0.2% | 0.92 | 1.00 | 15.17 | 0.46 |
| class: two capitalized words, second text | 23 | 433.23 ± 0.3% | 457.99 ± 0.3% | 669.44 ± 0.6% | 102.17 ± 2.8% | 501.19 ± 1.7% | 760.20 ± 0.3% | 6382.21 ± 0.1% | 432.62 ± 0.4% | 0.95 | 1.00 | 4.24 | 0.86 |
| other: a word between two words | 13 | 490.11 ± 0.3% | 508.83 ± 0.4% | 779.10 ± 0.3% | 132.10 ± 0.9% | 499.76 ± 1.2% | 804.76 ± 0.4% | 14781.67 ± 0.1% | 490.71 ± 0.7% | 0.96 | 1.00 | 3.71 | 0.98 |
| other: a number before a unit, second text | 15 | 394.04 ± 0.3% | 429.08 ± 0.2% | 617.80 ± 0.3% | 39.57 ± 0.7% | 629.37 ± 1.0% | 887.92 ± 0.2% | 15406.10 ± 0.1% | 394.11 ± 0.4% | 0.92 | 1.00 | 9.96 | 0.63 |
| other: a heading's start tag | 13 | 320.92 ± 0.2% | 326.03 ± 0.4% | 421.00 ± 0.4% | 43.68 ± 0.4% | 628.74 ± 1.0% | 867.78 ± 0.2% | 18603.76 ± 0.1% | 321.08 ± 0.6% | 0.98 | 1.00 | 7.35 | 0.51 |
| other: a whole word | 11 | 514.70 ± 0.3% | 547.92 ± 0.4% | 872.89 ± 0.4% | 118.88 ± 0.6% | 564.44 ± 2.1% | 835.73 ± 0.7% | 26698.94 ± 2.0% | 515.10 ± 0.4% | 0.94 | 1.00 | 4.33 | 0.91 |
| other: a line's first word, second text | 17 | 500.86 ± 0.3% | 532.26 ± 0.6% | 846.05 ± 0.5% | 128.32 ± 0.3% | 712.89 ± 1.1% | refused | refused | 501.69 ± 0.5% | 0.94 | 1.00 | 3.90 | 0.70 |
| other: fourteen octets before an x | 16 | 102.45 ± 0.3% | 146.08 ± 1.0% | 165.51 ± 0.5% | 15.00 ± 0.5% | 451.67 ± 0.7% | 419.13 ± 0.9% | 13008.82 ± 0.3% | 102.33 ± 0.5% | 0.70 | 1.00 | 6.83 | 0.23 |
| other: a Greek word | 8 | 456.35 ± 0.2% | 595.99 ± 0.3% | 1055.56 ± 0.1% | 59.12 ± 0.6% | 1385.40 ± 9.8% | 1816.67 ± 0.5% | refused | 456.65 ± 0.2% | 0.77 | 1.00 | 7.72 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17022.24 ± 2.3% | not timed | not timed | 15775.06 ± 1.1% | 2115.05 ± 14.7% | not timed | not timed | 17121.83 ± 2.3% | | 0.99 | 1.08 | 8.05 |
| 01-literal/sherlock-casei-en | 522 | 11736.12 ± 2.2% | not timed | not timed | 3586.19 ± 0.2% | 32.46 ± 0.5% | not timed | not timed | 11791.13 ± 1.7% | | 1.00 | 3.27 | 361.59 |
| 01-literal/sherlock-ru | 724 | 17962.56 ± 1.0% | not timed | not timed | 17271.37 ± 0.7% | 1404.40 ± 21.3% | not timed | not timed | 17973.45 ± 0.4% | | 1.00 | 1.04 | 12.79 |
| 01-literal/sherlock-casei-ru | 746 | 6162.30 ± 0.8% | not timed | not timed | 3330.22 ± 0.1% | 31.67 ± 0.9% | not timed | not timed | 6166.29 ± 0.1% | | 1.00 | 1.85 | 194.60 |
| 01-literal/sherlock-zh | 30 | 18066.33 ± 0.6% | not timed | not timed | 18092.54 ± 0.8% | 2705.39 ± 8.5% | not timed | not timed | 18075.70 ± 0.4% | | 1.00 | 1.00 | 6.68 |
| 02-literal-alternate/sherlock-en | 714 | 6126.70 ± 0.7% | not timed | not timed | 3921.31 ± 0.4% | 16.68 ± 11.2% | not timed | not timed | 6139.68 ± 0.3% | | 1.00 | 1.56 | 367.40 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1977.51 ± 1.0% | not timed | not timed | 698.51 ± 0.2% | 11.03 ± 0.2% | not timed | not timed | 1979.77 ± 0.6% | | 1.00 | 2.83 | 179.21 |
| 02-literal-alternate/sherlock-ru | 899 | 5565.29 ± 0.2% | not timed | not timed | 3250.81 ± 0.1% | 22.65 ± 0.0% | not timed | not timed | 5567.06 ± 0.1% | | 1.00 | 1.71 | 245.67 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2057.84 ± 0.5% | not timed | not timed | 1233.12 ± 0.3% | 9.15 ± 0.1% | not timed | not timed | 2059.60 ± 0.5% | | 1.00 | 1.67 | 224.91 |
| 02-literal-alternate/sherlock-zh | 207 | 7351.26 ± 0.1% | not timed | not timed | 4166.02 ± 0.1% | 31.54 ± 0.1% | not timed | not timed | 7350.20 ± 0.2% | | 1.00 | 1.76 | 233.05 |
| 03-date/ascii | 111817 | 132.55 ± 1.0% | not timed | not timed | 96.21 ± 0.1% | 0.20 ± 4.6% | not timed | not timed | 133.29 ± 0.8% | | 0.99 | 1.38 | 654.12 |
| 04-ruff-noqa/real | 84 | 444.98 ± 0.1% | not timed | not timed | 470.88 ± 0.1% | 19.66 ± 0.1% | not timed | not timed | 445.73 ± 0.1% | | 1.00 | 0.95 | 22.63 |
| 04-ruff-noqa/tweaked | 44 | 842.09 ± 0.2% | not timed | not timed | 466.94 ± 0.1% | 365.65 ± 0.2% | not timed | not timed | 840.99 ± 0.1% | | 1.00 | 1.80 | 2.30 |
| 05-lexer-veryl/single | 124800 | 5.44 ± 3.6% | not timed | not timed | 5.17 ± 0.2% | 0.20 ± 2.6% | not timed | not timed | 5.25 ± 6.3% | | 1.03 | 1.05 | 26.60 |
| 06-cloud-flare-redos/original | 107 | 445.61 ± 0.8% | not timed | not timed | 216.88 ± 0.1% | 24.96 ± 0.4% | not timed | not timed | 445.36 ± 0.1% | | 1.00 | 2.05 | 17.86 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.92 ± 0.2% | not timed | not timed | 227.95 ± 0.1% | 26.77 ± 0.3% | not timed | not timed | 445.68 ± 0.2% | | 1.00 | 1.96 | 16.66 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.93 ± 0.1% | not timed | not timed | 255.25 ± 0.2% | 28.95 ± 0.2% | not timed | not timed | 627.91 ± 0.1% | | 1.00 | 2.46 | 21.69 |
| 07-unicode-character-data/parse-line | 558784 | 229.06 ± 2.0% | not timed | not timed | 179.82 ± 0.1% | 42.94 ± 5.4% | not timed | not timed | 236.07 ± 1.5% | | 0.97 | 1.27 | 5.33 |
| 08-words/all-english | 56691 | 124.73 ± 0.7% | not timed | not timed | 83.15 ± 0.4% | 12.00 ± 16.8% | not timed | not timed | 125.28 ± 0.8% | | 1.00 | 1.50 | 10.40 |
| 08-words/long-english | 839 | 617.74 ± 0.8% | not timed | not timed | 597.52 ± 0.1% | 32.65 ± 0.2% | not timed | not timed | 618.87 ± 1.0% | | 1.00 | 1.03 | 18.92 |
| 09-aws-keys/full | 0 | 1001.40 ± 0.1% | not timed | not timed | 478.36 ± 0.1% | 64.84 ± 3.4% | not timed | not timed | 1001.96 ± 0.2% | | 1.00 | 2.09 | 15.44 |
| 09-aws-keys/quick | 0 | 957.68 ± 0.1% | not timed | not timed | 993.44 ± 0.1% | 424.62 ± 2.9% | not timed | not timed | 958.62 ± 0.2% | | 1.00 | 0.96 | 2.26 |
| 10-bounded-repeat/letters-en | 1833 | 579.38 ± 2.8% | not timed | not timed | 517.96 ± 0.7% | 19.52 ± 0.4% | not timed | not timed | 579.25 ± 0.4% | | 1.00 | 1.12 | 29.68 |
| 10-bounded-repeat/letters-ru | 3475 | 505.73 ± 1.5% | not timed | not timed | 480.62 ± 0.1% | 22.52 ± 17.4% | not timed | not timed | 510.17 ± 1.2% | | 0.99 | 1.05 | 22.46 |
| 10-bounded-repeat/context | 53 | 107.47 ± 2.2% | not timed | not timed | 66.12 ± 0.6% | 19.82 ± 0.1% | not timed | not timed | 107.86 ± 1.8% | | 1.00 | 1.63 | 5.42 |
| 10-bounded-repeat/capitals | 11 | 635.91 ± 8.3% | not timed | not timed | 618.75 ± 0.0% | 36.65 ± 0.2% | not timed | not timed | 635.78 ± 8.4% | | 1.00 | 1.03 | 17.35 |
| 11-unstructured-to-json/extract | 600 | 90.04 ± 0.5% | not timed | not timed | 76.87 ± 0.1% | 49.03 ± 1.2% | not timed | not timed | 89.99 ± 0.8% | | 1.00 | 1.17 | 1.84 |
| 12-dictionary/single | 1 | 559.70 ± 2.2% | not timed | not timed | 554.11 ± 0.3% | 0.41 ± 0.1% | not timed | not timed | 562.53 ± 1.3% | | 0.99 | 1.01 | 1377.28 |
| 14-quadratic/1x | 100 | 22.58 ± 2.0% | not timed | not timed | 10.02 ± 0.3% | 0.99 ± 4.7% | not timed | not timed | 22.76 ± 1.1% | | 0.99 | 2.25 | 22.79 |
| 14-quadratic/2x | 200 | 20.20 ± 0.9% | not timed | not timed | 5.55 ± 0.1% | 0.53 ± 0.6% | not timed | not timed | 20.18 ± 1.1% | | 1.00 | 3.64 | 37.84 |
| 14-quadratic/10x | 1000 | 12.46 ± 0.4% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 2.1% | not timed | not timed | 12.45 ± 0.6% | | 1.00 | 10.27 | 107.85 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.10 ± 2.1% | not timed | not timed | 0.34 ± 0.3% | 0.56 ± 4.1% | not timed | not timed | 1.08 ± 0.5% | | 1.01 | 3.21 | 1.98 |
| 04-ruff-noqa/compile-real | 1 | 108.38 ± 0.3% | not timed | not timed | 13.75 ± 0.5% | 140.29 ± 2.4% | not timed | not timed | 108.29 ± 0.5% | | 1.00 | 7.88 | 0.77 |
| 05-lexer-veryl/compile-single | 1 | 14.66 ± 0.7% | not timed | not timed | 2.54 ± 0.7% | 6.43 ± 1.9% | not timed | not timed | 14.57 ± 1.1% | | 1.01 | 5.78 | 2.28 |
| 07-unicode-character-data/compile | 1 | 119.53 ± 1.2% | not timed | not timed | 25.97 ± 0.5% | 36.27 ± 2.9% | not timed | not timed | 119.06 ± 0.5% | | 1.00 | 4.60 | 3.30 |
| 09-aws-keys/compile-full | 1 | 54.32 ± 0.5% | not timed | not timed | 8.36 ± 0.3% | 23.37 ± 0.8% | not timed | not timed | 54.23 ± 1.1% | | 1.00 | 6.49 | 2.32 |
| 09-aws-keys/compile-quick | 1 | 188.80 ± 0.8% | not timed | not timed | 47.61 ± 0.3% | 134.17 ± 2.2% | not timed | not timed | 188.88 ± 0.3% | | 1.00 | 3.97 | 1.41 |
| 10-bounded-repeat/compile-context | 1 | 63.62 ± 0.9% | not timed | not timed | 11.13 ± 0.5% | 16.01 ± 3.2% | not timed | not timed | 63.94 ± 1.6% | | 1.00 | 5.72 | 3.97 |
| 10-bounded-repeat/compile-capitals | 1 | 78.64 ± 1.7% | not timed | not timed | 8.02 ± 0.3% | 23.80 ± 2.1% | not timed | not timed | 78.11 ± 0.9% | | 1.01 | 9.80 | 3.30 |
| 11-unstructured-to-json/compile | 1 | 184.94 ± 1.0% | not timed | not timed | 40.63 ± 0.6% | 69.04 ± 3.1% | not timed | not timed | 184.53 ± 0.5% | | 1.00 | 4.55 | 2.68 |
| 12-dictionary/compile-single | 1 | 0.35 ± 0.7% | not timed | not timed | 0.07 ± 39.0% | 0.09 ± 8.7% | not timed | not timed | 0.35 ± 0.5% | | 1.00 | 5.06 | 3.74 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.56 ± 5.1% | not timed | not timed | 6.56 ± 0.2% | 0.51 ± 23.3% | not timed | not timed | 7.47 ± 0.3% | | 1.01 | 1.15 | 14.70 |
| dictionary/search/english-10 | 690 | 428.06 ± 6.9% | not timed | not timed | 164.75 ± 0.8% | 0.00 ± 0.5% | not timed | not timed | 349.32 ± 5.4% | | 1.23 | 2.60 | 167106.87 |
| dictionary/search/english-15 | 15 | 558.65 ± 1.5% | not timed | not timed | 561.40 ± 0.1% | 0.37 ± 0.3% | not timed | not timed | 558.55 ± 1.9% | | 1.00 | 1.00 | 1513.27 |
| folly/awyer-inn-busted | 1 | 21103.61 ± 0.5% | not timed | not timed | 143.67 ± 0.1% | 43.86 ± 0.3% | not timed | not timed | 21188.45 ± 0.1% | | 1.00 | 146.89 | 481.14 |
| folly/literal-never-match-rare | 0 | 21136.80 ± 0.5% | not timed | not timed | 19936.62 ± 0.1% | 40980.27 ± 0.2% | not timed | not timed | 21153.68 ± 0.2% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12848.89 ± 2.7% | not timed | not timed | 19889.61 ± 0.2% | 2189.08 ± 0.8% | not timed | not timed | 12851.25 ± 2.2% | | 1.00 | 0.65 | 5.87 |
| folly/literal-never-match-tricksy | 1 | 8951.78 ± 0.2% | not timed | not timed | 4411.00 ± 0.2% | 3055.68 ± 0.3% | not timed | not timed | 8968.48 ± 0.4% | | 1.00 | 2.03 | 2.93 |
| grep/every-line | 239963 | 1307.57 ± 0.3% | not timed | not timed | 953.55 ± 0.5% | 385.31 ± 19.5% | not timed | not timed | 1310.63 ± 0.5% | | 1.00 | 1.37 | 3.39 |
| grep/long-words-ascii | 5073 | 527.73 ± 0.1% | not timed | not timed | 469.77 ± 0.2% | 46.30 ± 7.9% | not timed | not timed | 525.59 ± 0.3% | | 1.00 | 1.12 | 11.40 |
| imported/leipzig/twain | 811 | 19036.44 ± 1.9% | not timed | not timed | 19599.07 ± 0.3% | 11816.04 ± 11.6% | not timed | not timed | 19061.67 ± 1.3% | | 1.00 | 0.97 | 1.61 |
| imported/leipzig/twain-insensitive | 965 | 9658.93 ± 1.9% | not timed | not timed | 4250.58 ± 0.1% | 37.53 ± 0.4% | not timed | not timed | 9747.37 ± 1.8% | | 0.99 | 2.27 | 257.37 |
| imported/leipzig/shing | 1540 | 14333.70 ± 2.9% | not timed | not timed | 13470.52 ± 1.0% | 33.62 ± 0.2% | not timed | not timed | 14735.79 ± 3.1% | | 0.97 | 1.06 | 426.39 |
| imported/leipzig/huck-saw | 262 | 8320.91 ± 2.5% | not timed | not timed | 5600.67 ± 0.2% | 30.78 ± 0.2% | not timed | not timed | 8445.72 ± 2.6% | | 0.99 | 1.49 | 270.35 |
| imported/leipzig/word-ending-nn | 262 | 604.02 ± 0.4% | not timed | not timed | 617.63 ± 0.3% | 24.71 ± 0.2% | not timed | not timed | 606.48 ± 0.6% | | 1.00 | 0.98 | 24.44 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10175.45 ± 0.8% | not timed | not timed | 4491.77 ± 0.4% | 11.42 ± 0.1% | not timed | not timed | 10192.04 ± 0.7% | | 1.00 | 2.27 | 891.09 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7836.30 ± 1.8% | not timed | not timed | 5491.58 ± 0.2% | 16.51 ± 0.0% | not timed | not timed | 7955.83 ± 2.2% | | 0.98 | 1.43 | 474.73 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4187.21 ± 1.0% | not timed | not timed | 414.55 ± 1.1% | 10.81 ± 0.1% | not timed | not timed | 4203.29 ± 1.0% | | 1.00 | 10.10 | 387.38 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7339.71 ± 3.3% | not timed | not timed | 615.26 ± 0.1% | 11.13 ± 0.0% | not timed | not timed | 7502.80 ± 2.1% | | 0.98 | 11.93 | 659.26 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7195.12 ± 3.1% | not timed | not timed | 615.47 ± 0.1% | 9.71 ± 0.0% | not timed | not timed | 7357.11 ± 2.2% | | 0.98 | 11.69 | 740.82 |
| imported/leipzig/tom-river | 2 | 6521.14 ± 1.8% | not timed | not timed | 5151.80 ± 0.1% | 30.96 ± 0.1% | not timed | not timed | 6615.88 ± 1.8% | | 0.99 | 1.27 | 210.66 |
| imported/leipzig/ing | 78424 | 603.12 ± 0.5% | not timed | not timed | 571.47 ± 0.1% | 28.19 ± 3.5% | not timed | not timed | 602.26 ± 0.3% | | 1.00 | 1.06 | 21.39 |
| imported/leipzig/ing-whitespace | 55248 | 1942.33 ± 1.4% | not timed | not timed | 2060.94 ± 0.3% | 20.57 ± 2.9% | not timed | not timed | 1950.44 ± 0.7% | | 1.00 | 0.94 | 94.42 |
| imported/leipzig/awyer-inn | 209 | 6355.99 ± 1.1% | not timed | not timed | 4283.14 ± 0.1% | 22.60 ± 0.1% | not timed | not timed | 6418.45 ± 1.3% | | 0.99 | 1.48 | 281.18 |
| imported/leipzig/quotes-bounded | 8886 | 2400.69 ± 9.5% | not timed | not timed | 3019.51 ± 0.1% | 38.30 ± 0.1% | not timed | not timed | 2398.82 ± 10.2% | | 1.00 | 0.80 | 62.68 |
| imported/leipzig/non-ascii-alternate | 2 | 12874.65 ± 2.3% | not timed | not timed | 5673.18 ± 0.1% | 50.69 ± 0.1% | not timed | not timed | 13076.51 ± 1.9% | | 0.98 | 2.27 | 254.00 |
| imported/leipzig/math-symbols | 69 | 1978.30 ± 0.5% | not timed | not timed | 614.23 ± 0.1% | 36.51 ± 0.3% | not timed | not timed | 1979.24 ± 0.4% | | 1.00 | 3.22 | 54.19 |
| imported/leipzig/bounded-strings-ending-z | 0 | 567.22 ± 0.2% | not timed | not timed | 616.43 ± 0.0% | 22.45 ± 0.3% | not timed | not timed | 573.85 ± 0.3% | | 0.99 | 0.92 | 25.26 |
| imported/lh3lh3-reb/uri | 17549 | 913.40 ± 0.1% | not timed | not timed | 1074.15 ± 0.1% | 28.39 ± 2.1% | not timed | not timed | 915.58 ± 0.1% | | 1.00 | 0.85 | 32.17 |
| imported/lh3lh3-reb/email | 15057 | 1320.20 ± 0.1% | not timed | not timed | 1164.45 ± 0.4% | 30.82 ± 2.4% | not timed | not timed | 1324.90 ± 0.2% | | 1.00 | 1.13 | 42.84 |
| imported/lh3lh3-reb/date | 668 | 1100.71 ± 0.1% | not timed | not timed | 1041.77 ± 0.3% | 50.31 ± 3.7% | not timed | not timed | 1103.31 ± 0.3% | | 1.00 | 1.06 | 21.88 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 657.86 ± 0.2% | not timed | not timed | 423.29 ± 0.0% | 15.83 ± 0.4% | not timed | not timed | 658.32 ± 0.2% | | 1.00 | 1.55 | 41.56 |
| imported/mariomka/email | 92 | 23482.10 ± 0.8% | not timed | not timed | 29405.24 ± 1.8% | 32.85 ± 0.1% | not timed | not timed | 23602.29 ± 2.1% | | 0.99 | 0.80 | 714.92 |
| imported/mariomka/uri | 5301 | 5538.48 ± 1.5% | not timed | not timed | 6097.47 ± 0.3% | 32.76 ± 0.2% | not timed | not timed | 5617.19 ± 1.8% | | 0.99 | 0.91 | 169.08 |
| imported/mariomka/ip | 5 | 2571.03 ± 2.8% | not timed | not timed | 2956.57 ± 0.4% | 21.01 ± 0.3% | not timed | not timed | 2571.09 ± 3.4% | | 1.00 | 0.87 | 122.38 |
| imported/rsc/no-exponential | 0 | 601.29 ± 0.1% | not timed | not timed | 319.84 ± 0.0% | 23.85 ± 0.3% | not timed | not timed | 607.40 ± 0.2% | | 0.99 | 1.88 | 25.21 |
| imported/rsc/literal | 1 | 2378.03 ± 12.1% | not timed | not timed | 1606.72 ± 6.6% | 191.92 ± 17.4% | not timed | not timed | 2379.00 ± 7.4% | | 1.00 | 1.48 | 12.39 |
| imported/rsc/not-literal | 2 | 875.67 ± 1.8% | not timed | not timed | 723.98 ± 0.2% | 46.22 ± 8.6% | not timed | not timed | 877.88 ± 0.2% | | 1.00 | 1.21 | 18.95 |
| imported/rsc/match-class | 1 | 1721.23 ± 0.3% | not timed | not timed | 1637.40 ± 0.1% | 58.36 ± 13.2% | not timed | not timed | 1721.80 ± 2.9% | | 1.00 | 1.05 | 29.50 |
| imported/rsc/match-class-in-range | 1 | 1723.38 ± 10.2% | not timed | not timed | 2340.86 ± 1.6% | 59.89 ± 2.1% | not timed | not timed | 1718.24 ± 0.3% | | 1.00 | 0.74 | 28.78 |
| imported/rsc/match-class-unicode | 1 | 553.00 ± 0.1% | not timed | not timed | 510.04 ± 0.1% | 72.41 ± 0.6% | not timed | not timed | 551.63 ± 0.1% | | 1.00 | 1.08 | 7.64 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1444.26 ± 10.5% | not timed | not timed | 940.37 ± 0.1% | 229.22 ± 0.6% | not timed | not timed | 1448.49 ± 0.1% | | 1.00 | 1.54 | 6.30 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21620.72 ± 0.1% | not timed | not timed | 14257.87 ± 0.1% | 3428.53 ± 0.6% | not timed | not timed | 21744.34 ± 0.2% | | 0.99 | 1.52 | 6.31 |
| imported/rsc/anchored-literal-short-match | 4 | 715.93 ± 1.7% | not timed | not timed | 479.42 ± 0.2% | 85.79 ± 7.9% | not timed | not timed | 716.86 ± 7.0% | | 1.00 | 1.49 | 8.35 |
| imported/rsc/anchored-literal-long-match | 4 | 10741.64 ± 2.5% | not timed | not timed | 7275.32 ± 0.1% | 1231.08 ± 14.2% | not timed | not timed | 10776.01 ± 4.6% | | 1.00 | 1.48 | 8.73 |
| imported/rsc/one-pass-short | 17 | 423.27 ± 5.3% | not timed | not timed | 214.82 ± 0.0% | 30.93 ± 13.5% | not timed | not timed | 427.06 ± 0.2% | | 0.99 | 1.97 | 13.69 |
| imported/rsc/one-pass-short-not | 17 | 276.58 ± 9.7% | not timed | not timed | 223.62 ± 0.2% | 31.71 ± 12.8% | not timed | not timed | 281.25 ± 0.1% | | 0.98 | 1.24 | 8.72 |
| imported/rsc/one-pass-long-prefix | 26 | 378.73 ± 1.8% | not timed | not timed | 283.27 ± 0.5% | 97.13 ± 11.5% | not timed | not timed | 386.46 ± 2.5% | | 0.98 | 1.34 | 3.90 |
| imported/rsc/one-pass-long-prefix-not | 26 | 383.17 ± 2.5% | not timed | not timed | 288.87 ± 0.5% | 64.78 ± 16.6% | not timed | not timed | 383.94 ± 2.4% | | 1.00 | 1.33 | 5.91 |
| imported/rsc/long-needle1 | 31 | 21931.24 ± 0.2% | not timed | not timed | 20113.72 ± 0.1% | 3.76 ± 0.2% | not timed | not timed | 21970.32 ± 0.3% | | 1.00 | 1.09 | 5838.64 |
| imported/rsc/long-needle2 | 31 | 22067.65 ± 0.1% | not timed | not timed | 216.44 ± 0.4% | 3.75 ± 0.1% | not timed | not timed | 22078.17 ± 0.0% | | 1.00 | 101.96 | 5882.06 |
| imported/rsc/easy0-32 | 26 | 1409.11 ± 1.3% | not timed | not timed | 1492.06 ± 0.5% | 146.82 ± 17.5% | not timed | not timed | 1416.76 ± 0.4% | | 0.99 | 0.94 | 9.60 |
| imported/rsc/easy0-1k | 26 | 12945.86 ± 7.2% | not timed | not timed | 12446.27 ± 0.6% | 2297.93 ± 14.6% | not timed | not timed | 12936.65 ± 0.3% | | 1.00 | 1.04 | 5.63 |
| imported/rsc/easy0-32k | 26 | 22678.23 ± 0.1% | not timed | not timed | 20358.09 ± 0.5% | 18899.04 ± 32.8% | not timed | not timed | 22686.88 ± 1.6% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21086.99 ± 2.9% | not timed | not timed | 19105.11 ± 1.7% | 35672.32 ± 8.4% | not timed | not timed | 20991.37 ± 4.1% | | 1.00 | 1.10 | 0.59 |
| imported/rsc/easy1-32 | 19 | 809.69 ± 8.3% | not timed | not timed | 631.22 ± 0.3% | 136.28 ± 22.0% | not timed | not timed | 813.75 ± 2.0% | | 1.00 | 1.28 | 5.94 |
| imported/rsc/easy1-1k | 19 | 16700.36 ± 2.8% | not timed | not timed | 12860.52 ± 0.3% | 2476.79 ± 16.2% | not timed | not timed | 16683.10 ± 2.1% | | 1.00 | 1.30 | 6.74 |
| imported/rsc/easy1-32k | 19 | 522923.69 ± 2.3% | not timed | not timed | 399683.70 ± 0.2% | 20564.16 ± 24.0% | not timed | not timed | 522962.38 ± 0.4% | | 1.00 | 1.31 | 25.43 |
| imported/rsc/easy1-1mb | 19 | 16808457.40 ± 0.6% | not timed | not timed | 12767829.76 ± 0.1% | 37916.26 ± 2.1% | not timed | not timed | 16780625.27 ± 0.1% | | 1.00 | 1.32 | 443.30 |
| imported/rsc/medium-32 | 27 | 782.35 ± 2.8% | not timed | not timed | 631.68 ± 0.3% | 69.86 ± 13.1% | not timed | not timed | 787.68 ± 0.2% | | 0.99 | 1.24 | 11.20 |
| imported/rsc/medium-1k | 27 | 13895.25 ± 0.6% | not timed | not timed | 11114.30 ± 0.1% | 72.36 ± 0.3% | not timed | not timed | 14051.53 ± 0.2% | | 0.99 | 1.25 | 192.02 |
| imported/rsc/medium-32k | 27 | 432041.11 ± 0.9% | not timed | not timed | 348551.77 ± 0.5% | 49.07 ± 0.1% | not timed | not timed | 437062.31 ± 0.4% | | 0.99 | 1.24 | 8804.97 |
| imported/rsc/medium-1mb | 27 | 13863726.38 ± 1.0% | not timed | not timed | 11236902.76 ± 0.2% | 49.01 ± 0.2% | not timed | not timed | 14014293.32 ± 0.1% | | 0.99 | 1.23 | 282893.10 |
| imported/rsc/hard-32 | 58 | 424.38 ± 2.2% | not timed | not timed | 365.68 ± 0.1% | 49.67 ± 7.3% | not timed | not timed | 422.19 ± 0.5% | | 1.01 | 1.16 | 8.54 |
| imported/rsc/hard-1k | 27 | 13514.26 ± 0.9% | not timed | not timed | 11518.50 ± 0.1% | 40.80 ± 0.1% | not timed | not timed | 13534.75 ± 0.2% | | 1.00 | 1.17 | 331.26 |
| imported/rsc/hard-32k | 27 | 421130.65 ± 0.7% | not timed | not timed | 360300.82 ± 0.2% | 29.34 ± 0.3% | not timed | not timed | 424085.25 ± 0.3% | | 0.99 | 1.17 | 14353.16 |
| imported/rsc/hard-1mb | 51 | 8464462.76 ± 0.2% | not timed | not timed | 7246564.00 ± 0.2% | 29.39 ± 0.4% | not timed | not timed | 8434072.52 ± 0.1% | | 1.00 | 1.17 | 287988.87 |
| imported/rsc/reallyhard0-32 | 58 | 268.13 ± 2.6% | not timed | not timed | 222.14 ± 0.1% | 49.68 ± 7.4% | not timed | not timed | 267.94 ± 0.2% | | 1.00 | 1.21 | 5.40 |
| imported/rsc/reallyhard0-1k | 27 | 585.10 ± 0.3% | not timed | not timed | 581.53 ± 0.1% | 40.89 ± 0.1% | not timed | not timed | 577.96 ± 0.4% | | 1.01 | 1.01 | 14.31 |
| imported/rsc/reallyhard0-32k | 27 | 602.75 ± 0.3% | not timed | not timed | 616.24 ± 0.3% | 29.40 ± 0.1% | not timed | not timed | 599.44 ± 0.3% | | 1.01 | 0.98 | 20.50 |
| imported/rsc/reallyhard0-1mb | 51 | 572.87 ± 0.9% | not timed | not timed | 617.85 ± 0.1% | 29.38 ± 0.1% | not timed | not timed | 559.89 ± 0.7% | | 1.02 | 0.93 | 19.50 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.54 ± 1.9% | not timed | not timed | 196.31 ± 0.3% | 60.62 ± 12.2% | not timed | not timed | 291.85 ± 1.9% | | 1.00 | 1.49 | 4.81 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6903.19 ± 0.1% | not timed | not timed | 5940.89 ± 0.1% | 33.24 ± 3.4% | not timed | not timed | 6924.75 ± 0.1% | | 1.00 | 1.16 | 207.69 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21750.02 ± 0.1% | not timed | not timed | 19194.63 ± 0.1% | 24.47 ± 1.5% | not timed | not timed | 21764.13 ± 0.1% | | 1.00 | 1.13 | 888.89 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21759.18 ± 1.3% | not timed | not timed | 19843.72 ± 1.2% | 24.97 ± 0.5% | not timed | not timed | 21683.97 ± 0.5% | | 1.00 | 1.10 | 871.29 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.08 ± 1.8% | not timed | not timed | 211.04 ± 0.4% | 61.20 ± 14.8% | not timed | not timed | 285.40 ± 1.9% | | 1.00 | 1.35 | 4.66 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5868.27 ± 0.0% | not timed | not timed | 6158.59 ± 0.1% | 34.33 ± 5.1% | not timed | not timed | 5874.15 ± 0.1% | | 1.00 | 0.95 | 170.94 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21201.62 ± 0.1% | not timed | not timed | 19220.55 ± 0.5% | 24.29 ± 2.6% | not timed | not timed | 21157.10 ± 0.1% | | 1.00 | 1.10 | 872.79 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21178.80 ± 1.7% | not timed | not timed | 19651.66 ± 0.6% | 24.25 ± 1.0% | not timed | not timed | 21252.63 ± 2.5% | | 1.00 | 1.08 | 873.48 |
| imported/sherlock/name-sherlock | 776 | 19679.19 ± 1.6% | not timed | not timed | 18562.15 ± 0.2% | 10121.16 ± 28.5% | not timed | not timed | 19667.30 ± 1.8% | | 1.00 | 1.06 | 1.94 |
| imported/sherlock/name-holmes | 2766 | 14653.56 ± 1.7% | not timed | not timed | 15632.61 ± 0.3% | 3105.27 ± 15.7% | not timed | not timed | 14852.47 ± 1.5% | | 0.99 | 0.94 | 4.72 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19674.11 ± 1.8% | not timed | not timed | 18563.79 ± 0.2% | 8073.06 ± 18.7% | not timed | not timed | 19685.89 ± 1.9% | | 1.00 | 1.06 | 2.44 |
| imported/sherlock/name-sherlock-casei | 816 | 15411.63 ± 0.2% | not timed | not timed | 4017.56 ± 0.1% | 32.48 ± 0.2% | not timed | not timed | 15410.05 ± 0.3% | | 1.00 | 3.84 | 474.44 |
| imported/sherlock/name-holmes-casei | 2802 | 9297.47 ± 4.9% | not timed | not timed | 3315.64 ± 0.1% | 37.45 ± 1.9% | not timed | not timed | 9298.32 ± 3.5% | | 1.00 | 2.80 | 248.25 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12277.90 ± 0.2% | not timed | not timed | 3952.88 ± 0.1% | 32.44 ± 0.3% | not timed | not timed | 12282.35 ± 0.2% | | 1.00 | 3.11 | 378.43 |
| imported/sherlock/name-whitespace | 1461 | 15320.76 ± 7.3% | not timed | not timed | 14435.14 ± 0.5% | 7047.32 ± 29.7% | not timed | not timed | 15368.73 ± 5.9% | | 1.00 | 1.06 | 2.17 |
| imported/sherlock/name-alt1 | 1142 | 11605.35 ± 0.1% | not timed | not timed | 16473.47 ± 0.7% | 4113.27 ± 18.7% | not timed | not timed | 11590.79 ± 2.6% | | 1.00 | 0.70 | 2.82 |
| imported/sherlock/name-alt2 | 3542 | 8883.16 ± 0.4% | not timed | not timed | 3834.93 ± 0.2% | 31.45 ± 0.2% | not timed | not timed | 8886.64 ± 0.2% | | 1.00 | 2.32 | 282.47 |
| imported/sherlock/name-alt3 | 4507 | 5565.92 ± 0.6% | not timed | not timed | 3634.59 ± 0.1% | 9.96 ± 0.4% | not timed | not timed | 5573.48 ± 0.3% | | 1.00 | 1.53 | 558.64 |
| imported/sherlock/name-alt3-casei | 4593 | 1525.98 ± 2.1% | not timed | not timed | 286.60 ± 0.2% | 6.42 ± 0.1% | not timed | not timed | 1510.01 ± 1.6% | | 1.01 | 5.32 | 237.51 |
| imported/sherlock/name-alt4 | 3686 | 6397.20 ± 0.1% | not timed | not timed | 3785.59 ± 0.1% | 31.22 ± 0.1% | not timed | not timed | 6402.94 ± 0.1% | | 1.00 | 1.69 | 204.93 |
| imported/sherlock/name-alt4-casei | 4254 | 2797.46 ± 2.4% | not timed | not timed | 2589.34 ± 0.1% | 19.83 ± 0.2% | not timed | not timed | 2803.86 ± 1.2% | | 1.00 | 1.08 | 141.09 |
| imported/sherlock/name-alt5 | 4028 | 6370.64 ± 0.2% | not timed | not timed | 3754.60 ± 0.1% | 21.88 ± 0.2% | not timed | not timed | 6376.15 ± 0.4% | | 1.00 | 1.70 | 291.10 |
| imported/sherlock/name-alt5-casei | 4104 | 3493.65 ± 2.3% | not timed | not timed | 2231.69 ± 0.5% | 14.31 ± 0.1% | not timed | not timed | 3470.93 ± 1.8% | | 1.01 | 1.57 | 244.13 |
| imported/sherlock/no-match-uncommon | 0 | 21635.83 ± 0.3% | not timed | not timed | 19453.18 ± 1.3% | 36200.14 ± 0.6% | not timed | not timed | 21673.55 ± 0.5% | | 1.00 | 1.11 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19477.01 ± 0.4% | not timed | not timed | 19580.37 ± 0.6% | 1234.32 ± 1.1% | not timed | not timed | 19486.45 ± 0.2% | | 1.00 | 0.99 | 15.78 |
| imported/sherlock/no-match-really-common | 0 | 15255.21 ± 0.6% | not timed | not timed | 18728.95 ± 0.7% | 1234.96 ± 0.5% | not timed | not timed | 15262.88 ± 0.3% | | 1.00 | 0.81 | 12.35 |
| imported/sherlock/the-lower | 21654 | 2230.01 ± 0.9% | not timed | not timed | 2339.41 ± 0.2% | 243.97 ± 15.5% | not timed | not timed | 2243.31 ± 1.4% | | 0.99 | 0.95 | 9.14 |
| imported/sherlock/the-upper | 2223 | 12080.23 ± 2.5% | not timed | not timed | 13529.59 ± 0.9% | 2697.29 ± 15.5% | not timed | not timed | 12265.88 ± 1.9% | | 0.98 | 0.89 | 4.48 |
| imported/sherlock/the-casei | 23961 | 1937.92 ± 0.4% | not timed | not timed | 1317.76 ± 0.4% | 34.72 ± 0.7% | not timed | not timed | 1937.81 ± 0.2% | | 1.00 | 1.47 | 55.82 |
| imported/sherlock/everything-greedy | 581881 | 279.44 ± 0.7% | not timed | not timed | 165.92 ± 0.2% | 28.60 ± 33.1% | not timed | not timed | 279.73 ± 1.0% | | 1.00 | 1.68 | 9.77 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.57 ± 0.1% | not timed | not timed | 214.52 ± 0.2% | 32.92 ± 0.4% | not timed | not timed | 491.38 ± 0.1% | | 1.00 | 2.30 | 14.96 |
| imported/sherlock/letters | 447175 | 59.97 ± 1.3% | not timed | not timed | 33.21 ± 0.1% | 6.72 ± 18.5% | not timed | not timed | 60.12 ± 0.4% | | 1.00 | 1.81 | 8.92 |
| imported/sherlock/letters-upper | 14180 | 443.39 ± 1.2% | not timed | not timed | 370.05 ± 0.1% | 29.67 ± 24.3% | not timed | not timed | 446.25 ± 0.1% | | 0.99 | 1.20 | 14.94 |
| imported/sherlock/letters-lower | 432995 | 60.85 ± 1.0% | not timed | not timed | 33.63 ± 0.1% | 6.19 ± 34.7% | not timed | not timed | 61.42 ± 0.7% | | 0.99 | 1.81 | 9.82 |
| imported/sherlock/words | 447639 | 112.46 ± 2.2% | not timed | not timed | 82.90 ± 0.3% | 14.34 ± 6.5% | not timed | not timed | 113.10 ± 0.9% | | 0.99 | 1.36 | 7.84 |
| imported/sherlock/before-holmes | 4073 | 10351.56 ± 0.4% | not timed | not timed | 8401.41 ± 0.3% | 24.01 ± 2.0% | not timed | not timed | 10345.89 ± 0.3% | | 1.00 | 1.23 | 431.12 |
| imported/sherlock/before-after-holmes | 2593 | 9656.69 ± 0.7% | not timed | not timed | 9585.43 ± 0.3% | 23.99 ± 1.3% | not timed | not timed | 9751.13 ± 0.7% | | 0.99 | 1.01 | 402.48 |
| imported/sherlock/holmes-cochar-watson | 150 | 5248.54 ± 0.1% | not timed | not timed | 3430.95 ± 0.1% | 31.00 ± 0.3% | not timed | not timed | 5254.11 ± 0.1% | | 1.00 | 1.53 | 169.31 |
| imported/sherlock/holmes-coword-watson | 14309 | 1222.19 ± 4.7% | not timed | not timed | 1125.14 ± 0.1% | 6.77 ± 0.2% | not timed | not timed | 1219.90 ± 4.9% | | 1.00 | 1.09 | 180.48 |
| imported/sherlock/quotes | 14437 | 1458.30 ± 0.3% | not timed | not timed | 1763.21 ± 1.2% | 35.12 ± 0.1% | not timed | not timed | 1460.08 ± 0.2% | | 1.00 | 0.83 | 41.52 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17384.32 ± 0.2% | not timed | not timed | 16102.49 ± 0.1% | 36.73 ± 0.1% | not timed | not timed | 17381.55 ± 0.2% | | 1.00 | 1.08 | 473.32 |
| imported/sherlock/word-ending-n | 35297 | 472.12 ± 0.2% | not timed | not timed | 409.50 ± 0.1% | 23.52 ± 0.9% | not timed | not timed | 473.78 ± 0.2% | | 1.00 | 1.15 | 20.07 |
| imported/sherlock/repeated-class-negation | 2130 | 12457.20 ± 0.7% | not timed | not timed | 10733.91 ± 0.5% | 11.56 ± 0.2% | not timed | not timed | 12462.67 ± 0.6% | | 1.00 | 1.16 | 1077.56 |
| imported/sherlock/ing-suffix | 20547 | 561.20 ± 1.7% | not timed | not timed | 516.58 ± 0.1% | 28.82 ± 33.0% | not timed | not timed | 560.71 ± 0.4% | | 1.00 | 1.09 | 19.47 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1662.51 ± 0.3% | not timed | not timed | 2091.08 ± 0.3% | 20.54 ± 0.4% | not timed | not timed | 1660.37 ± 1.5% | | 1.00 | 0.80 | 80.94 |
| opt/accelerate/whole-line | 239963 | 458.24 ± 0.3% | not timed | not timed | 372.23 ± 0.3% | 92.58 ± 16.7% | not timed | not timed | 456.87 ± 0.3% | | 1.00 | 1.23 | 4.95 |
| opt/accelerate/non-dna | 16745 | 427.58 ± 4.6% | not timed | not timed | 398.38 ± 0.1% | 27.07 ± 42.5% | not timed | not timed | 430.12 ± 0.5% | | 0.99 | 1.07 | 15.79 |
| opt/backtrack/words-english | 40536 | 131.05 ± 1.5% | not timed | not timed | 94.74 ± 0.1% | 19.93 ± 7.9% | not timed | not timed | 131.16 ± 2.2% | | 1.00 | 1.38 | 6.58 |
| opt/fixed-length/too-small-ascii | 0 | 1321.95 ± 1.5% | not timed | not timed | 661.59 ± 1.5% | 80.24 ± 0.7% | not timed | not timed | 1348.33 ± 1.6% | | 0.98 | 2.00 | 16.47 |
| opt/fixed-length/too-big-ascii | 0 | 10459.31 ± 0.6% | not timed | not timed | 5767.85 ± 0.1% | 125.09 ± 0.4% | not timed | not timed | 10352.65 ± 0.7% | | 1.01 | 1.81 | 83.61 |
| opt/fixed-length/go33484-1 | 0 | 2010427.66 ± 0.4% | not timed | not timed | 1096767.52 ± 0.2% | 61550.32 ± 0.5% | not timed | not timed | 2005017.21 ± 0.9% | | 1.00 | 1.83 | 32.66 |
| opt/fixed-length/go33484-2 | 0 | 2005745.87 ± 0.6% | not timed | not timed | 1103103.18 ± 0.3% | 32485.39 ± 1.6% | not timed | not timed | 1995824.81 ± 0.7% | | 1.00 | 1.82 | 61.74 |
| opt/fixed-length/go33484-3 | 0 | 200830.26 ± 0.9% | not timed | not timed | 110018.52 ± 0.1% | 766.29 ± 0.5% | not timed | not timed | 199549.18 ± 0.8% | | 1.01 | 1.83 | 262.08 |
| opt/literal-alt/one-pattern | 1 | 561.63 ± 1.7% | not timed | not timed | 541.85 ± 0.1% | 0.40 ± 0.2% | not timed | not timed | 560.95 ± 1.8% | | 1.00 | 1.04 | 1420.17 |
| opt/onepass/fn-predicate | 916 | 370.50 ± 0.8% | not timed | not timed | 336.24 ± 0.2% | 201.20 ± 13.8% | not timed | not timed | 373.07 ± 0.2% | | 0.99 | 1.10 | 1.84 |
| opt/onepass/first-three-words-english | 35128 | 182.01 ± 4.2% | not timed | not timed | 202.15 ± 0.3% | 77.04 ± 11.8% | not timed | not timed | 184.22 ± 1.4% | | 0.99 | 0.90 | 2.36 |
| opt/prefilter/literal-english | 1 | 19328.78 ± 0.6% | not timed | not timed | 19517.01 ± 0.8% | 17296.50 ± 0.9% | not timed | not timed | 19280.59 ± 0.5% | | 1.00 | 0.99 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13452.28 ± 0.3% | not timed | not timed | 4310.55 ± 0.3% | 32.54 ± 0.1% | not timed | not timed | 13444.42 ± 0.4% | | 1.00 | 3.12 | 413.44 |
| opt/prefilter/literal-russian | 1 | 20692.81 ± 1.1% | not timed | not timed | 19299.25 ± 0.9% | 3321.12 ± 0.5% | not timed | not timed | 20681.79 ± 1.1% | | 1.00 | 1.07 | 6.23 |
| opt/prefilter/literal-casei-russian | 1 | 8559.57 ± 1.1% | not timed | not timed | 3891.61 ± 0.2% | 31.62 ± 0.5% | not timed | not timed | 8569.39 ± 1.0% | | 1.00 | 2.20 | 270.66 |
| opt/prefilter/rust-functions | 948 | 6804.66 ± 0.2% | not timed | not timed | 8923.99 ± 0.5% | 1862.71 ± 0.8% | not timed | not timed | 6795.82 ± 0.6% | | 1.00 | 0.76 | 3.65 |
| opt/reverse-anchored/word-end | 1 | 29626329.59 ± 0.2% | not timed | not timed | 20666421.76 ± 0.3% | 50.10 ± 0.1% | not timed | not timed | 29577535.11 ± 0.1% | | 1.00 | 1.43 | 591392.43 |
| opt/reverse-inner/holmes | 2593 | 9673.92 ± 0.4% | not timed | not timed | 9536.38 ± 0.6% | 24.00 ± 0.9% | not timed | not timed | 9758.99 ± 0.5% | | 0.99 | 1.01 | 403.11 |
| opt/reverse-inner/email | 47 | 35672.06 ± 3.1% | not timed | not timed | 44790.94 ± 1.0% | 32.37 ± 0.4% | not timed | not timed | 35715.04 ± 1.5% | | 1.00 | 0.80 | 1102.12 |
| opt/reverse-inner/factored-prefix | 3542 | 594.43 ± 0.9% | not timed | not timed | 596.37 ± 0.1% | 12.51 ± 0.2% | not timed | not timed | 594.90 ± 0.2% | | 1.00 | 1.00 | 47.53 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20355.65 ± 0.1% | not timed | not timed | 612.97 ± 0.4% | 75.00 ± 0.1% | not timed | not timed | 20601.87 ± 0.1% | | 0.99 | 33.21 | 271.42 |
| opt/reverse-inner/no-quadratic-forward | 0 | 601.03 ± 6.9% | not timed | not timed | 287.87 ± 0.5% | 24.88 ± 0.1% | not timed | not timed | 665.09 ± 3.7% | | 0.90 | 2.09 | 24.15 |
| opt/reverse-suffix/holmes | 4073 | 10352.83 ± 0.2% | not timed | not timed | 8456.73 ± 0.2% | 23.68 ± 1.5% | not timed | not timed | 10344.10 ± 0.3% | | 1.00 | 1.22 | 437.15 |
| opt/reverse-suffix/no-quadratic | 0 | 20496.07 ± 0.1% | not timed | not timed | 617.38 ± 0.0% | 74.78 ± 0.1% | not timed | not timed | 20601.66 ± 0.1% | | 0.99 | 33.20 | 274.08 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.80 ± 2.6% | not timed | not timed | 132.17 ± 0.3% | 13.36 ± 14.4% | not timed | not timed | 160.69 ± 2.9% | | 1.00 | 1.22 | 12.04 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 160.86 ± 0.3% | not timed | not timed | 131.71 ± 0.1% | 14.18 ± 14.7% | not timed | not timed | 161.88 ± 11.9% | | 0.99 | 1.22 | 11.35 |
| reported/i1095-word-repetition/unicode-search | 512 | 206.23 ± 22.9% | not timed | not timed | 0.54 ± 0.1% | 112.61 ± 1.2% | not timed | not timed | 201.28 ± 22.2% | | 1.02 | 380.15 | 1.83 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.46 ± 0.4% | not timed | not timed | 294.49 ± 0.2% | 103.31 ± 0.1% | not timed | not timed | 317.17 ± 0.4% | | 1.01 | 1.09 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10137.77 ± 1.0% | not timed | not timed | 4469.46 ± 1.6% | 11.53 ± 0.1% | not timed | not timed | 10201.41 ± 0.5% | | 0.99 | 2.27 | 879.62 |
| reported/i13-subset-regex/original-unicode | 4094 | 10141.13 ± 1.4% | not timed | not timed | 251.75 ± 3.3% | 11.53 ± 0.2% | not timed | not timed | 10155.89 ± 1.3% | | 1.00 | 40.28 | 879.89 |
| reported/i13-subset-regex/big-ascii | 1955 | 9618.41 ± 4.4% | not timed | not timed | 67.81 ± 3.7% | 9.84 ± 0.9% | not timed | not timed | 9607.76 ± 2.7% | | 1.00 | 141.85 | 977.38 |
| reported/i13-subset-regex/big-unicode | 1955 | 9635.76 ± 2.7% | not timed | not timed | 12.23 ± 54.9% | 9.85 ± 0.1% | not timed | not timed | 9666.07 ± 2.0% | | 1.00 | 787.96 | 978.63 |
| reported/i13-subset-regex/huge-ascii | 55 | 9220.62 ± 2.3% | not timed | not timed | 11.03 ± 0.0% | 8.75 ± 0.1% | not timed | not timed | 9228.99 ± 2.2% | | 1.00 | 836.12 | 1053.45 |
| reported/i13-subset-regex/huge-unicode | 55 | 9170.12 ± 2.2% | not timed | not timed | 10.93 ± 0.3% | 8.78 ± 0.4% | not timed | not timed | 9220.71 ± 2.2% | | 0.99 | 839.02 | 1044.37 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.0% | not timed | not timed | 11.04 ± 0.1% | 8.76 ± 1.0% | not timed | not timed | 5.81 ± 0.1% | | 1.01 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.87 ± 0.0% | not timed | not timed | 10.96 ± 0.3% | 8.77 ± 0.1% | not timed | not timed | 5.83 ± 0.1% | | 1.01 | 0.54 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 481.61 ± 0.3% | not timed | not timed | 104.77 ± 0.1% | 6.63 ± 0.2% | not timed | not timed | 480.36 ± 0.3% | | 1.00 | 4.60 | 72.64 |
| reported/i787-keywords/opt-ascii | 5674 | 480.36 ± 0.2% | not timed | not timed | 274.04 ± 0.2% | 10.20 ± 0.3% | not timed | not timed | 481.15 ± 0.3% | | 1.00 | 1.75 | 47.10 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.1% | not timed | not timed | 4.97 ± 0.2% | 0.05 ± 0.5% | not timed | not timed | 7.11 ± 0.2% | | 1.01 | 1.44 | 145.59 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.76 ± 0.1% | 0.01 ± 0.4% | not timed | not timed | 3.36 ± 0.4% | | 1.03 | 1.25 | 269.78 |
| slow/quadratic-haystack-1x | 100 | 22.53 ± 6.4% | not timed | not timed | 10.02 ± 0.1% | 1.01 ± 14.4% | not timed | not timed | 22.55 ± 1.9% | | 1.00 | 2.25 | 22.30 |
| slow/quadratic-haystack-2x | 200 | 20.17 ± 0.8% | not timed | not timed | 5.55 ± 0.1% | 0.55 ± 1.5% | not timed | not timed | 20.14 ± 7.0% | | 1.00 | 3.64 | 36.96 |
| unicode/codepoints/any-one | 1112064 | 292.10 ± 0.5% | not timed | not timed | 177.33 ± 0.1% | 18.30 ± 3.2% | not timed | not timed | 292.89 ± 0.4% | | 1.00 | 1.65 | 15.96 |
| unicode/codepoints/any-all | 4382592 | 292.11 ± 0.4% | not timed | not timed | 247.01 ± 0.1% | 117.30 ± 0.1% | not timed | not timed | 291.72 ± 0.4% | | 1.00 | 1.18 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.71 ± 0.7% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.49 ± 0.3% | not timed | not timed | 616.24 ± 0.2% | 135.45 ± 0.2% | not timed | not timed | 603.48 ± 0.2% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.07 ± 0.3% | not timed | not timed | 39.03 ± 0.1% | 3.94 ± 1.3% | not timed | not timed | 45.13 ± 0.1% | | 1.00 | 1.15 | 11.45 |
| unicode/overlapping-words/english | 6156 | 20.01 ± 2.5% | not timed | not timed | 3.79 ± 0.2% | 2.36 ± 0.2% | not timed | not timed | 18.18 ± 0.4% | | 1.10 | 5.27 | 8.49 |
| unicode/overlapping-words/russian | 5710 | 9.95 ± 5.0% | not timed | not timed | 3.60 ± 0.4% | 6.34 ± 8.8% | not timed | not timed | 9.01 ± 0.2% | | 1.10 | 2.77 | 1.57 |
| unicode/word/boundary-any-english | 450561 | 124.12 ± 3.0% | not timed | not timed | 83.01 ± 0.1% | 11.33 ± 24.8% | not timed | not timed | 125.79 ± 0.4% | | 0.99 | 1.50 | 10.95 |
| unicode/word/boundary-long-english | 3466 | 608.22 ± 1.1% | not timed | not timed | 605.39 ± 0.1% | 32.68 ± 0.4% | not timed | not timed | 609.35 ± 2.8% | | 1.00 | 1.00 | 18.61 |
| unicode/word/around-holmes-english | 27 | 18071.24 ± 0.2% | not timed | not timed | 19298.63 ± 0.8% | 22.25 ± 0.4% | not timed | not timed | 17995.71 ± 0.2% | | 1.00 | 0.94 | 812.32 |
| wild/bibleref/long | 874 | 567.17 ± 0.3% | not timed | not timed | 585.78 ± 0.1% | 6.79 ± 0.2% | not timed | not timed | 565.96 ± 0.1% | | 1.00 | 0.97 | 83.47 |
| wild/bibleref/short | 30 | 27.90 ± 3.8% | not timed | not timed | 31.44 ± 0.2% | 14.03 ± 5.7% | not timed | not timed | 28.44 ± 1.6% | | 0.98 | 0.89 | 1.99 |
| wild/bibleref/line | 874 | 396.64 ± 0.1% | not timed | not timed | 216.49 ± 0.1% | 9.25 ± 0.1% | not timed | not timed | 396.70 ± 0.1% | | 1.00 | 1.83 | 42.90 |
| wild/caddy/caddy | 6 | 412.49 ± 2.6% | not timed | not timed | 243.04 ± 0.2% | 67.86 ± 13.0% | not timed | not timed | 412.94 ± 0.2% | | 1.00 | 1.70 | 6.08 |
| wild/dot-star-capture/rust-src-tools | 6 | 1057.55 ± 0.7% | not timed | not timed | 349.71 ± 0.4% | 13.52 ± 0.2% | not timed | not timed | 1062.50 ± 0.6% | | 1.00 | 3.02 | 78.24 |
| wild/ruff/noqa | 84 | 444.48 ± 0.2% | not timed | not timed | 476.77 ± 0.1% | 19.61 ± 1.8% | not timed | not timed | 445.05 ± 2.2% | | 1.00 | 0.93 | 22.66 |
| wild/ruff/unnecessary-coding-comment | 16 | 979.74 ± 0.4% | not timed | not timed | 700.72 ± 0.1% | 136.84 ± 10.9% | not timed | not timed | 978.82 ± 0.4% | | 1.00 | 1.40 | 7.16 |
| wild/ruff/string-quote-prefix | 2972 | 1412.58 ± 0.7% | not timed | not timed | 444.18 ± 0.2% | 314.26 ± 25.2% | not timed | not timed | 1411.77 ± 0.6% | | 1.00 | 3.18 | 4.50 |
| wild/ruff/space-around-operator | 1224378 | 222.84 ± 2.1% | not timed | not timed | 188.23 ± 0.1% | 18.25 ± 1.8% | not timed | not timed | 223.07 ± 1.6% | | 1.00 | 1.18 | 12.21 |
| wild/ruff/shebang | 282 | 1018.64 ± 0.4% | not timed | not timed | 328.02 ± 0.0% | 121.16 ± 9.9% | not timed | not timed | 1018.76 ± 0.5% | | 1.00 | 3.11 | 8.41 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13512.52 ± 0.3% | not timed | not timed | 13833.78 ± 0.3% | 6918.44 ± 0.5% | not timed | not timed | 13511.96 ± 0.1% | | 1.00 | 0.98 | 1.95 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12876.21 ± 0.2% | not timed | not timed | 13464.60 ± 0.4% | 6406.68 ± 0.6% | not timed | not timed | 12862.05 ± 0.3% | | 1.00 | 0.96 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12651.21 ± 0.4% | not timed | not timed | 13627.92 ± 4.1% | 6628.26 ± 39.5% | not timed | not timed | 12649.35 ± 4.8% | | 1.00 | 0.93 | 1.91 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9735.71 ± 0.3% | not timed | not timed | 13641.94 ± 0.6% | 6775.35 ± 1.0% | not timed | not timed | 9730.39 ± 0.2% | | 1.00 | 0.71 | 1.44 |
| wild/url/search | 234965 | 463.73 ± 0.4% | not timed | not timed | 65.80 ± 0.5% | 2.24 ± 0.8% | not timed | not timed | 463.23 ± 0.7% | | 1.00 | 7.05 | 206.76 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 1.4% | not timed | not timed | 0.01 ± 0.6% | 0.01 ± 26.3% | not timed | not timed | 0.03 ± 41.7% | | 1.00 | 3.07 | 3.97 |
| dictionary/compile/english-15 | 1 | 0.35 ± 22.4% | not timed | not timed | 0.07 ± 0.7% | 0.10 ± 9.5% | not timed | not timed | 0.35 ± 1.6% | | 1.00 | 4.97 | 3.32 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 3.5% | not timed | not timed | 0.02 ± 0.8% | 34.40 ± 7.1% | not timed | not timed | 0.22 ± 14.0% | | 1.04 | 12.04 | 0.0066 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.42 ± 4.3% | not timed | not timed | 11.57 ± 0.1% | 53.96 ± 19.5% | not timed | not timed | 46.43 ± 2.7% | | 1.00 | 4.01 | 0.86 |
| reported/i787-keywords/compile | 1 | 36.31 ± 17.9% | not timed | not timed | 2.11 ± 1.0% | 17.28 ± 22.2% | not timed | not timed | 36.04 ± 3.0% | | 1.01 | 17.23 | 2.10 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 367.88 ± 3.5% | not timed | not timed | 119.83 ± 0.3% | 564.55 ± 35.3% | not timed | not timed | 375.50 ± 4.6% | | 0.98 | 3.07 | 0.65 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 46.45 ± 1.0% | not timed | not timed | 4.10 ± 0.6% | 43.54 ± 8.1% | not timed | not timed | 46.17 ± 3.4% | | 1.01 | 11.32 | 1.07 |
| unicode/compile/one-letter | 53 | 6.47 ± 3.1% | not timed | not timed | 4.57 ± 0.4% | 64.40 ± 6.3% | not timed | not timed | 6.55 ± 13.2% | | 0.99 | 1.42 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.00 ± 16.4% | not timed | not timed | 0.10 ± 0.6% | 64.89 ± 7.3% | not timed | not timed | 1.00 ± 11.1% | | 1.00 | 10.18 | 0.0154 |
| unicode/compile/fifty-letters-ascii | 1 | 221.37 ± 5.9% | not timed | not timed | 52.81 ± 0.4% | 197.21 ± 28.4% | not timed | not timed | 227.00 ± 3.6% | | 0.98 | 4.19 | 1.12 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 343.32 ± 11.1% | not timed | not timed | 47.53 ± 0.2% | 677.55 ± 24.5% | not timed | not timed | 357.06 ± 1.7% | | 0.96 | 7.22 | 0.51 |
| unicode/compile/match-every-line-ascii | 4 | 615.29 ± 13.9% | not timed | not timed | 144.05 ± 0.2% | 686.88 ± 20.8% | not timed | not timed | 632.86 ± 6.3% | | 0.97 | 4.27 | 0.90 |
| unicode/compile/negated-class-matches-codepoint | 1 | 313.09 ± 6.5% | not timed | not timed | 50.68 ± 0.4% | 1254.98 ± 26.4% | not timed | not timed | 314.33 ± 1.4% | | 1.00 | 6.18 | 0.25 |
| wild/bibleref/compile | 3 | 5.61 ± 21.0% | not timed | not timed | 1.93 ± 0.6% | 31.86 ± 10.1% | not timed | not timed | 5.80 ± 21.3% | | 0.97 | 2.91 | 0.18 |
| wild/url/compile | 1 | 0.55 ± 2.5% | not timed | not timed | 0.14 ± 0.6% | 0.41 ± 25.1% | not timed | not timed | 0.55 ± 24.3% | | 1.00 | 3.80 | 1.32 |

