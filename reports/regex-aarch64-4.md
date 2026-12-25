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
| literal: a word | 217 | 19320.16 ± 5.3% | 10653.12 ± 0.8% | 33.99 ± 0.3% | 17744.46 ± 2.5% | 8991.98 ± 7.2% | 17.60 ± 0.3% | 85.80 ± 0.1% | 18785.09 ± 2.5% | 1.81 | 1.03 | 1.09 | 2.15 |
| literal: a word that is not there | 0 | 21265.81 ± 5.0% | 9797.34 ± 1.0% | 34.06 ± 0.4% | 19190.62 ± 4.3% | 27285.44 ± 2.1% | 17.43 ± 0.3% | 81.68 ± 0.2% | 20941.20 ± 5.1% | 2.17 | 1.02 | 1.11 | 0.78 |
| literal: one of four words | 661 | 6425.63 ± 0.4% | 1775.74 ± 0.4% | 16.84 ± 0.5% | 3947.23 ± 0.2% | 21.85 ± 0.1% | 5.44 ± 0.1% | 6.74 ± 0.2% | 6448.67 ± 0.4% | 3.62 | 1.00 | 1.63 | 294.03 |
| literal: a word in any case | 217 | 14131.55 ± 0.6% | 1907.03 ± 0.1% | 24.33 ± 0.3% | 3978.73 ± 0.2% | 38.04 ± 0.4% | refused | differs | 14173.72 ± 0.6% | 7.41 | 1.00 | 3.55 | 371.48 |
| literal: an href attribute | 33 | 15218.11 ± 1.3% | 608.83 ± 0.6% | 31.09 ± 0.3% | 16401.14 ± 2.3% | 2261.34 ± 0.3% | 13.45 ± 0.4% | 74.87 ± 0.2% | 15239.92 ± 8.7% | 25.00 | 1.00 | 0.93 | 6.73 |
| literal: a word, second text | 123 | 18866.25 ± 1.6% | 4514.04 ± 0.2% | 33.37 ± 0.5% | 17554.11 ± 2.9% | 7589.26 ± 4.4% | 20.41 ± 0.4% | 68.41 ± 0.2% | 18711.33 ± 3.1% | 4.18 | 1.01 | 1.07 | 2.49 |
| class: two capitalized words | 1331 | 1153.26 ± 0.3% | 600.88 ± 0.8% | 31.35 ± 0.1% | 585.33 ± 0.2% | 40.72 ± 7.2% | 14.95 ± 0.3% | 68.22 ± 0.3% | 1154.27 ± 0.2% | 1.92 | 1.00 | 1.97 | 28.32 |
| class: a word that ends in ing | 3399 | 574.89 ± 0.6% | 574.77 ± 0.6% | 20.89 ± 0.2% | 547.94 ± 0.1% | 29.66 ± 1.2% | 8.25 ± 0.1% | 18.20 ± 0.4% | 575.82 ± 0.6% | 1.00 | 1.00 | 1.05 | 19.38 |
| class: a word in capitals | 2332 | 1532.38 ± 0.3% | 607.35 ± 0.5% | 33.29 ± 0.2% | 572.76 ± 0.1% | 43.49 ± 6.8% | 17.31 ± 0.2% | 82.85 ± 0.5% | 1532.78 ± 0.3% | 2.52 | 1.00 | 2.68 | 35.23 |
| class: a number | 8288 | 2593.03 ± 0.4% | 846.91 ± 0.1% | 32.89 ± 0.2% | 1721.98 ± 0.3% | 41.50 ± 16.0% | 0.56 ± 0.3% | 56.74 ± 0.3% | 2596.10 ± 0.5% | 3.06 | 1.00 | 1.51 | 62.48 |
| class: two capitalized words, second text | 5359 | 521.50 ± 0.4% | 528.35 ± 0.3% | 27.90 ± 0.1% | 485.25 ± 0.1% | 34.38 ± 15.0% | 17.37 ± 0.2% | 63.40 ± 0.4% | 517.79 ± 0.3% | 0.99 | 1.01 | 1.07 | 15.17 |
| other: a word between two words | 6104 | 784.36 ± 0.2% | 601.15 ± 0.1% | 28.13 ± 0.1% | 739.18 ± 0.2% | 107.56 ± 20.2% | 11.35 ± 0.3% | 69.08 ± 0.3% | 785.83 ± 0.1% | 1.30 | 1.00 | 1.06 | 7.29 |
| other: a number before a unit, second text | 1481 | 6049.53 ± 0.9% | 1132.96 ± 0.2% | 31.69 ± 0.1% | 5613.66 ± 0.7% | 40.87 ± 8.0% | 18.45 ± 0.1% | 66.85 ± 0.2% | 6045.62 ± 0.7% | 5.34 | 1.00 | 1.08 | 148.02 |
| other: a heading's start tag | 110 | 13794.83 ± 2.6% | 743.58 ± 0.1% | 32.72 ± 0.1% | 1711.40 ± 0.3% | 1591.74 ± 4.1% | 16.27 ± 0.4% | 88.26 ± 0.2% | 13553.63 ± 1.0% | 18.55 | 1.02 | 8.06 | 8.67 |
| other: a whole word | 217 | 15508.10 ± 0.8% | 600.57 ± 0.9% | 34.44 ± 0.2% | 14342.58 ± 2.2% | 49.34 ± 0.3% | 13.26 ± 0.1% | 55.72 ± 0.9% | 15453.65 ± 2.3% | 25.82 | 1.00 | 1.08 | 314.28 |
| other: a line's first word, second text | 3716 | 2590.10 ± 0.6% | 591.72 ± 0.4% | 36.50 ± 0.4% | 1713.73 ± 0.2% | 62.98 ± 7.2% | refused | refused | 2608.29 ± 0.8% | 4.38 | 0.99 | 1.51 | 41.13 |
| other: fourteen octets before an x | 87 | 19956.08 ± 2.8% | 244.32 ± 0.6% | 7.87 ± 0.1% | 3957.89 ± 1.0% | 10.65 ± 0.4% | differs | 17.67 ± 0.2% | 19738.55 ± 2.1% | 81.68 | 1.01 | 5.04 | 1873.49 |
| other: a Greek word | 21815 | 530.28 ± 0.2% | 424.36 ± 0.2% | 42.15 ± 0.2% | 289.77 ± 0.1% | 49.20 ± 12.2% | differs | refused | 529.44 ± 0.3% | 1.25 | 1.00 | 1.83 | 10.78 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.62 ± 0.4% | 29.66 ± 0.5% | 1.03 ± 0.2% | 19.73 ± 0.6% | 2.77 ± 0.4% | differs | 4.00 ± 0.3% | 29.65 ± 0.5% | 1.00 | 1.00 | 1.50 | 10.70 |
| a UUID | 32895 | 24.84 ± 0.2% | 24.62 ± 0.1% | 0.86 ± 0.2% | 14.75 ± 1.6% | 3.10 ± 3.7% | 0.75 ± 0.3% | 3.61 ± 0.2% | 24.69 ± 0.2% | 1.01 | 1.01 | 1.68 | 8.00 |
| an IPv4 address | 33176 | 39.15 ± 0.4% | 39.14 ± 0.3% | 2.36 ± 0.1% | 29.25 ± 0.4% | 6.66 ± 0.3% | differs | 4.16 ± 0.4% | 39.15 ± 0.4% | 1.00 | 1.00 | 1.34 | 5.87 |
| a date and time | 32954 | 34.13 ± 0.1% | 34.31 ± 0.3% | 1.66 ± 0.2% | 21.42 ± 0.5% | 7.03 ± 0.2% | 1.31 ± 0.1% | 7.13 ± 0.9% | 34.16 ± 0.0% | 0.99 | 1.00 | 1.59 | 4.85 |
| a field path | 32606 | 32.98 ± 0.3% | 33.01 ± 0.3% | 1.16 ± 0.3% | 23.14 ± 0.2% | 3.50 ± 0.5% | differs | 2.91 ± 0.3% | 32.87 ± 0.5% | 1.00 | 1.00 | 1.43 | 9.42 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.24 ± 0.6% | 11.30 ± 0.9% | 11.29 ± 0.4% | 12.08 ± 0.1% | 5.01 ± 1.9% | 0.98 ± 0.5% | none | 11.29 ± 1.1% | 0.99 | 1.00 | 0.93 | 2.24 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 275.08 ± 0.1% | 274.81 ± 0.1% | 328.97 ± 0.2% | 86.58 ± 0.6% | 221.84 ± 1.7% | 508.29 ± 1.3% | 3762.20 ± 2.6% | 274.97 ± 0.1% | 1.00 | 1.00 | 3.18 | 1.24 |
| a UUID | 62 | 191.43 ± 0.4% | 191.24 ± 0.3% | 216.52 ± 0.6% | 46.37 ± 1.1% | 99.81 ± 1.1% | 204.49 ± 2.1% | 4511.95 ± 0.4% | 191.40 ± 0.2% | 1.00 | 1.00 | 4.13 | 1.92 |
| an IPv4 address | 29 | 434.34 ± 0.4% | 433.47 ± 0.5% | 582.58 ± 0.3% | 78.44 ± 0.8% | 132.33 ± 0.9% | 313.72 ± 0.6% | 7671.22 ± 0.5% | 434.89 ± 0.4% | 1.00 | 1.00 | 5.54 | 3.28 |
| a date and time | 56 | 290.35 ± 0.4% | 290.32 ± 0.4% | 350.38 ± 0.2% | 73.12 ± 0.1% | 137.71 ± 0.4% | 351.45 ± 1.8% | 4984.32 ± 0.6% | 290.49 ± 0.1% | 1.00 | 1.00 | 3.97 | 2.11 |
| a field path | 39 | 300.20 ± 0.3% | 299.75 ± 0.5% | 365.17 ± 0.7% | 79.84 ± 1.1% | 207.67 ± 1.6% | 538.20 ± 3.7% | 4867.52 ± 0.2% | 300.40 ± 0.3% | 1.00 | 1.00 | 3.76 | 1.45 |
| literal: a word | 7 | 604.90 ± 0.2% | 649.75 ± 0.2% | 1058.99 ± 0.1% | 523.92 ± 0.5% | 633.91 ± 1.6% | 990.06 ± 0.3% | 30629.08 ± 0.6% | 604.82 ± 0.3% | 0.93 | 1.00 | 1.15 | 0.95 |
| literal: a word that is not there | 8 | 575.53 ± 0.4% | 619.45 ± 0.4% | 985.80 ± 0.1% | 478.25 ± 0.5% | 610.04 ± 2.5% | 936.56 ± 0.6% | 29459.28 ± 0.3% | 574.93 ± 0.2% | 0.93 | 1.00 | 1.20 | 0.94 |
| literal: one of four words | 26 | 243.93 ± 1.0% | 367.43 ± 0.8% | 472.58 ± 0.5% | 50.15 ± 0.9% | 244.91 ± 2.6% | 378.69 ± 0.5% | 15642.23 ± 0.5% | 243.93 ± 0.2% | 0.66 | 1.00 | 4.86 | 1.00 |
| literal: a word in any case | 11 | 455.24 ± 0.1% | 487.58 ± 0.3% | 683.79 ± 0.1% | 15.69 ± 0.1% | 654.88 ± 2.6% | refused | 23782.58 ± 0.3% | 455.57 ± 0.3% | 0.93 | 1.00 | 29.02 | 0.70 |
| literal: an href attribute | 12 | 317.31 ± 1.1% | 327.60 ± 0.4% | 405.88 ± 0.6% | 45.53 ± 0.5% | 505.55 ± 0.7% | 782.39 ± 0.5% | 22472.30 ± 0.3% | 317.61 ± 0.7% | 0.97 | 1.00 | 6.97 | 0.63 |
| literal: a word, second text | 10 | 523.21 ± 0.8% | 573.35 ± 0.2% | 873.00 ± 0.2% | 408.36 ± 0.8% | 544.13 ± 1.8% | 803.22 ± 0.6% | 27584.48 ± 0.1% | 523.05 ± 0.6% | 0.91 | 1.00 | 1.28 | 0.96 |
| class: two capitalized words | 23 | 458.67 ± 0.6% | 479.94 ± 0.7% | 669.30 ± 0.3% | 101.46 ± 0.4% | 504.29 ± 0.8% | 771.83 ± 1.8% | 6386.37 ± 0.1% | 457.73 ± 0.3% | 0.96 | 1.00 | 4.52 | 0.91 |
| class: a word that ends in ing | 9 | 578.99 ± 0.4% | 638.26 ± 0.2% | 1023.33 ± 0.2% | 134.43 ± 1.5% | 769.19 ± 1.0% | 1160.44 ± 0.3% | 15980.66 ± 0.1% | 578.20 ± 0.3% | 0.91 | 1.00 | 4.31 | 0.75 |
| class: a word in capitals | 16 | 554.91 ± 0.3% | 586.77 ± 0.4% | 894.84 ± 0.1% | 137.50 ± 0.6% | 757.04 ± 0.8% | 1071.87 ± 1.3% | 8405.76 ± 0.1% | 555.26 ± 0.4% | 0.95 | 1.00 | 4.04 | 0.73 |
| class: a number | 6 | 710.10 ± 0.5% | 763.18 ± 0.4% | 1362.60 ± 0.1% | 42.48 ± 0.5% | 1404.82 ± 0.8% | 1984.58 ± 1.3% | 23207.30 ± 0.2% | 709.09 ± 0.4% | 0.93 | 1.00 | 16.72 | 0.51 |
| class: two capitalized words, second text | 23 | 458.21 ± 0.3% | 480.86 ± 0.3% | 671.99 ± 0.4% | 104.12 ± 0.4% | 505.08 ± 1.1% | 789.10 ± 1.2% | 6385.52 ± 0.0% | 457.67 ± 0.6% | 0.95 | 1.00 | 4.40 | 0.91 |
| other: a word between two words | 13 | 513.50 ± 0.7% | 534.36 ± 0.4% | 781.21 ± 0.3% | 133.57 ± 1.1% | 507.96 ± 1.4% | 843.55 ± 0.4% | 14778.35 ± 0.1% | 513.48 ± 0.3% | 0.96 | 1.00 | 3.84 | 1.01 |
| other: a number before a unit, second text | 15 | 467.62 ± 0.7% | 511.94 ± 0.3% | 734.26 ± 0.7% | 39.80 ± 0.4% | 642.89 ± 1.1% | 942.17 ± 0.8% | 15429.23 ± 0.1% | 467.51 ± 0.6% | 0.91 | 1.00 | 11.75 | 0.73 |
| other: a heading's start tag | 13 | 336.23 ± 0.3% | 342.09 ± 0.6% | 429.37 ± 0.4% | 44.14 ± 0.3% | 638.41 ± 0.5% | 891.23 ± 0.4% | 18608.23 ± 0.1% | 336.41 ± 0.3% | 0.98 | 1.00 | 7.62 | 0.53 |
| other: a whole word | 11 | 541.52 ± 0.1% | 576.86 ± 0.3% | 875.81 ± 0.5% | 120.77 ± 0.6% | 570.51 ± 0.8% | 845.83 ± 1.3% | 26908.62 ± 0.2% | 541.40 ± 0.6% | 0.94 | 1.00 | 4.48 | 0.95 |
| other: a line's first word, second text | 17 | 536.63 ± 0.8% | 572.56 ± 0.8% | 866.36 ± 0.4% | 129.99 ± 0.2% | 711.53 ± 0.6% | refused | refused | 538.62 ± 0.2% | 0.94 | 1.00 | 4.13 | 0.75 |
| other: fourteen octets before an x | 16 | 105.68 ± 0.4% | 152.24 ± 0.8% | 168.38 ± 0.6% | 15.13 ± 0.3% | 455.44 ± 1.7% | 445.56 ± 1.3% | 13014.49 ± 0.1% | 105.62 ± 0.3% | 0.69 | 1.00 | 6.98 | 0.23 |
| other: a Greek word | 8 | 531.77 ± 0.3% | 669.66 ± 0.3% | 1112.90 ± 0.5% | 59.24 ± 1.3% | 1399.08 ± 1.0% | 1844.79 ± 0.5% | refused | 531.99 ± 0.6% | 0.79 | 1.00 | 8.98 | 0.38 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17207.45 ± 1.0% | not timed | not timed | 16060.32 ± 1.5% | 2077.65 ± 14.9% | not timed | not timed | 17105.81 ± 1.2% | | 1.01 | 1.07 | 8.28 |
| 01-literal/sherlock-casei-en | 522 | 11667.40 ± 2.2% | not timed | not timed | 3590.55 ± 0.3% | 32.47 ± 0.2% | not timed | not timed | 11692.89 ± 1.9% | | 1.00 | 3.25 | 359.37 |
| 01-literal/sherlock-ru | 724 | 17971.18 ± 0.7% | not timed | not timed | 17234.20 ± 0.8% | 1474.30 ± 6.6% | not timed | not timed | 17991.02 ± 0.6% | | 1.00 | 1.04 | 12.19 |
| 01-literal/sherlock-casei-ru | 746 | 6180.99 ± 0.3% | not timed | not timed | 3330.04 ± 0.1% | 31.71 ± 0.3% | not timed | not timed | 6170.09 ± 0.2% | | 1.00 | 1.86 | 194.89 |
| 01-literal/sherlock-zh | 30 | 18243.87 ± 0.2% | not timed | not timed | 18678.57 ± 1.4% | 2634.12 ± 24.9% | not timed | not timed | 18216.21 ± 0.8% | | 1.00 | 0.98 | 6.93 |
| 02-literal-alternate/sherlock-en | 714 | 6122.03 ± 0.3% | not timed | not timed | 3928.93 ± 0.3% | 16.59 ± 0.2% | not timed | not timed | 6123.18 ± 0.3% | | 1.00 | 1.56 | 368.93 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1975.65 ± 1.3% | not timed | not timed | 699.21 ± 0.3% | 11.04 ± 0.2% | not timed | not timed | 1987.66 ± 0.9% | | 0.99 | 2.83 | 178.92 |
| 02-literal-alternate/sherlock-ru | 899 | 5565.17 ± 0.2% | not timed | not timed | 3246.72 ± 0.2% | 22.66 ± 13.0% | not timed | not timed | 5566.57 ± 0.3% | | 1.00 | 1.71 | 245.59 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2054.93 ± 0.3% | not timed | not timed | 1232.76 ± 0.0% | 9.15 ± 0.2% | not timed | not timed | 2055.69 ± 0.6% | | 1.00 | 1.67 | 224.53 |
| 02-literal-alternate/sherlock-zh | 207 | 7350.69 ± 0.1% | not timed | not timed | 4162.93 ± 0.0% | 31.52 ± 0.2% | not timed | not timed | 7356.27 ± 0.3% | | 1.00 | 1.77 | 233.24 |
| 03-date/ascii | 111817 | 132.58 ± 0.8% | not timed | not timed | 93.33 ± 0.2% | 0.20 ± 2.2% | not timed | not timed | 133.26 ± 0.6% | | 0.99 | 1.42 | 653.84 |
| 04-ruff-noqa/real | 84 | 444.88 ± 0.1% | not timed | not timed | 481.76 ± 0.1% | 19.49 ± 1.1% | not timed | not timed | 445.65 ± 0.1% | | 1.00 | 0.92 | 22.83 |
| 04-ruff-noqa/tweaked | 44 | 843.13 ± 0.2% | not timed | not timed | 471.66 ± 0.1% | 368.11 ± 1.2% | not timed | not timed | 841.86 ± 0.1% | | 1.00 | 1.79 | 2.29 |
| 05-lexer-veryl/single | 124800 | 5.90 ± 0.7% | not timed | not timed | 5.40 ± 0.2% | 0.21 ± 2.5% | not timed | not timed | 5.88 ± 3.3% | | 1.00 | 1.09 | 28.64 |
| 06-cloud-flare-redos/original | 107 | 445.27 ± 0.2% | not timed | not timed | 212.99 ± 0.2% | 24.90 ± 0.1% | not timed | not timed | 445.26 ± 0.1% | | 1.00 | 2.09 | 17.88 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.72 ± 0.2% | not timed | not timed | 225.32 ± 0.1% | 26.80 ± 0.1% | not timed | not timed | 445.42 ± 0.2% | | 1.00 | 1.98 | 16.63 |
| 06-cloud-flare-redos/simplified-long | 10000 | 628.04 ± 0.2% | not timed | not timed | 257.37 ± 0.1% | 28.96 ± 0.1% | not timed | not timed | 627.99 ± 0.1% | | 1.00 | 2.44 | 21.69 |
| 07-unicode-character-data/parse-line | 558784 | 235.18 ± 1.9% | not timed | not timed | 184.11 ± 0.2% | 43.23 ± 4.9% | not timed | not timed | 239.31 ± 2.6% | | 0.98 | 1.28 | 5.44 |
| 08-words/all-english | 56691 | 124.63 ± 0.9% | not timed | not timed | 80.77 ± 0.3% | 11.83 ± 7.4% | not timed | not timed | 125.40 ± 0.4% | | 0.99 | 1.54 | 10.53 |
| 08-words/long-english | 839 | 617.86 ± 0.6% | not timed | not timed | 594.41 ± 0.2% | 32.52 ± 0.5% | not timed | not timed | 614.65 ± 2.2% | | 1.01 | 1.04 | 19.00 |
| 09-aws-keys/full | 0 | 1000.63 ± 0.1% | not timed | not timed | 507.62 ± 0.1% | 64.86 ± 0.5% | not timed | not timed | 1001.69 ± 0.2% | | 1.00 | 1.97 | 15.43 |
| 09-aws-keys/quick | 0 | 958.33 ± 0.2% | not timed | not timed | 1002.52 ± 0.3% | 424.68 ± 1.1% | not timed | not timed | 959.41 ± 0.2% | | 1.00 | 0.96 | 2.26 |
| 10-bounded-repeat/letters-en | 1833 | 578.64 ± 0.6% | not timed | not timed | 513.19 ± 0.8% | 19.54 ± 0.4% | not timed | not timed | 580.45 ± 2.0% | | 1.00 | 1.13 | 29.61 |
| 10-bounded-repeat/letters-ru | 3475 | 507.10 ± 1.2% | not timed | not timed | 478.19 ± 0.1% | 21.88 ± 15.6% | not timed | not timed | 503.45 ± 3.3% | | 1.01 | 1.06 | 23.17 |
| 10-bounded-repeat/context | 53 | 107.43 ± 2.2% | not timed | not timed | 65.00 ± 0.4% | 19.84 ± 0.2% | not timed | not timed | 107.12 ± 1.7% | | 1.00 | 1.65 | 5.41 |
| 10-bounded-repeat/capitals | 11 | 635.35 ± 8.5% | not timed | not timed | 615.76 ± 0.1% | 36.78 ± 0.1% | not timed | not timed | 637.77 ± 8.9% | | 1.00 | 1.03 | 17.28 |
| 11-unstructured-to-json/extract | 600 | 90.70 ± 0.1% | not timed | not timed | 78.10 ± 0.2% | 49.03 ± 0.3% | not timed | not timed | 90.53 ± 0.3% | | 1.00 | 1.16 | 1.85 |
| 12-dictionary/single | 1 | 560.96 ± 1.2% | not timed | not timed | 562.04 ± 0.1% | 0.41 ± 0.1% | not timed | not timed | 561.23 ± 1.9% | | 1.00 | 1.00 | 1374.61 |
| 14-quadratic/1x | 100 | 22.56 ± 0.7% | not timed | not timed | 10.01 ± 0.1% | 0.97 ± 3.7% | not timed | not timed | 22.50 ± 0.7% | | 1.00 | 2.25 | 23.35 |
| 14-quadratic/2x | 200 | 20.18 ± 0.8% | not timed | not timed | 5.55 ± 0.1% | 0.53 ± 1.4% | not timed | not timed | 20.13 ± 0.7% | | 1.00 | 3.64 | 37.92 |
| 14-quadratic/10x | 1000 | 12.40 ± 0.8% | not timed | not timed | 1.21 ± 0.1% | 0.11 ± 1.3% | not timed | not timed | 12.37 ± 0.9% | | 1.00 | 10.22 | 108.55 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.12 ± 2.0% | not timed | not timed | 0.34 ± 0.4% | 0.54 ± 3.9% | not timed | not timed | 1.11 ± 0.7% | | 1.01 | 3.26 | 2.08 |
| 04-ruff-noqa/compile-real | 1 | 120.11 ± 1.7% | not timed | not timed | 14.07 ± 0.2% | 140.37 ± 1.8% | not timed | not timed | 121.37 ± 0.6% | | 0.99 | 8.54 | 0.86 |
| 05-lexer-veryl/compile-single | 1 | 14.99 ± 1.1% | not timed | not timed | 2.55 ± 1.0% | 6.47 ± 2.8% | not timed | not timed | 14.88 ± 0.6% | | 1.01 | 5.88 | 2.32 |
| 07-unicode-character-data/compile | 1 | 126.50 ± 1.4% | not timed | not timed | 26.27 ± 0.3% | 36.60 ± 4.2% | not timed | not timed | 125.66 ± 2.0% | | 1.01 | 4.81 | 3.46 |
| 09-aws-keys/compile-full | 1 | 56.63 ± 0.8% | not timed | not timed | 8.32 ± 1.1% | 23.44 ± 1.2% | not timed | not timed | 56.39 ± 0.2% | | 1.00 | 6.81 | 2.42 |
| 09-aws-keys/compile-quick | 1 | 200.56 ± 0.6% | not timed | not timed | 48.41 ± 0.3% | 134.09 ± 1.6% | not timed | not timed | 200.83 ± 0.2% | | 1.00 | 4.14 | 1.50 |
| 10-bounded-repeat/compile-context | 1 | 68.39 ± 1.8% | not timed | not timed | 11.18 ± 0.3% | 16.31 ± 3.2% | not timed | not timed | 68.46 ± 2.0% | | 1.00 | 6.12 | 4.19 |
| 10-bounded-repeat/compile-capitals | 1 | 82.38 ± 1.7% | not timed | not timed | 8.12 ± 0.3% | 23.76 ± 2.3% | not timed | not timed | 80.93 ± 1.5% | | 1.02 | 10.14 | 3.47 |
| 11-unstructured-to-json/compile | 1 | 196.81 ± 1.7% | not timed | not timed | 40.93 ± 0.6% | 69.07 ± 2.7% | not timed | not timed | 196.38 ± 0.4% | | 1.00 | 4.81 | 2.85 |
| 12-dictionary/compile-single | 1 | 0.34 ± 2.8% | not timed | not timed | 0.07 ± 46.1% | 0.09 ± 11.6% | not timed | not timed | 0.35 ± 0.5% | | 0.99 | 4.98 | 3.77 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.82 ± 1.7% | not timed | not timed | 6.71 ± 0.6% | 0.57 ± 17.8% | not timed | not timed | 7.82 ± 2.3% | | 1.00 | 1.17 | 13.80 |
| dictionary/search/english-10 | 690 | 412.96 ± 9.6% | not timed | not timed | 165.28 ± 0.9% | 0.00 ± 0.2% | not timed | not timed | 352.54 ± 5.9% | | 1.17 | 2.50 | 160097.70 |
| dictionary/search/english-15 | 15 | 559.09 ± 1.4% | not timed | not timed | 558.86 ± 0.2% | 0.37 ± 0.1% | not timed | not timed | 559.13 ± 1.3% | | 1.00 | 1.00 | 1511.22 |
| folly/awyer-inn-busted | 1 | 21096.49 ± 0.1% | not timed | not timed | 143.01 ± 0.1% | 43.91 ± 0.2% | not timed | not timed | 21177.70 ± 0.1% | | 1.00 | 147.51 | 480.50 |
| folly/literal-never-match-rare | 0 | 21140.62 ± 0.7% | not timed | not timed | 19938.28 ± 0.4% | 40936.84 ± 0.5% | not timed | not timed | 21155.16 ± 0.2% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12816.03 ± 2.5% | not timed | not timed | 19879.14 ± 0.3% | 2195.00 ± 0.9% | not timed | not timed | 12789.19 ± 2.0% | | 1.00 | 0.64 | 5.84 |
| folly/literal-never-match-tricksy | 1 | 8949.05 ± 0.2% | not timed | not timed | 4352.88 ± 1.4% | 2974.96 ± 7.0% | not timed | not timed | 8965.96 ± 0.1% | | 1.00 | 2.06 | 3.01 |
| grep/every-line | 239963 | 1306.61 ± 0.5% | not timed | not timed | 957.33 ± 0.3% | 374.39 ± 18.0% | not timed | not timed | 1308.96 ± 0.5% | | 1.00 | 1.36 | 3.49 |
| grep/long-words-ascii | 5073 | 527.03 ± 0.3% | not timed | not timed | 468.37 ± 0.2% | 46.34 ± 6.1% | not timed | not timed | 525.09 ± 0.1% | | 1.00 | 1.13 | 11.37 |
| imported/leipzig/twain | 811 | 19015.07 ± 3.1% | not timed | not timed | 19625.83 ± 0.2% | 11979.19 ± 9.7% | not timed | not timed | 19045.64 ± 0.5% | | 1.00 | 0.97 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9655.93 ± 1.6% | not timed | not timed | 4254.42 ± 0.1% | 37.67 ± 0.4% | not timed | not timed | 9754.75 ± 1.3% | | 0.99 | 2.27 | 256.32 |
| imported/leipzig/shing | 1540 | 14298.93 ± 4.5% | not timed | not timed | 13468.15 ± 0.7% | 34.07 ± 0.0% | not timed | not timed | 14774.60 ± 4.5% | | 0.97 | 1.06 | 419.70 |
| imported/leipzig/huck-saw | 262 | 8261.95 ± 3.9% | not timed | not timed | 5605.40 ± 0.1% | 31.72 ± 0.3% | not timed | not timed | 8454.14 ± 3.6% | | 0.98 | 1.47 | 260.48 |
| imported/leipzig/word-ending-nn | 262 | 602.81 ± 0.2% | not timed | not timed | 617.05 ± 0.4% | 24.73 ± 0.5% | not timed | not timed | 605.00 ± 0.6% | | 1.00 | 0.98 | 24.37 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10169.16 ± 0.8% | not timed | not timed | 4480.61 ± 0.3% | 11.52 ± 1.1% | not timed | not timed | 10223.90 ± 3.7% | | 0.99 | 2.27 | 883.00 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7784.16 ± 4.3% | not timed | not timed | 5492.93 ± 0.1% | 16.88 ± 0.2% | not timed | not timed | 7962.92 ± 2.3% | | 0.98 | 1.42 | 461.28 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4194.60 ± 1.0% | not timed | not timed | 422.65 ± 0.4% | 11.10 ± 0.0% | not timed | not timed | 4213.16 ± 0.7% | | 1.00 | 9.92 | 378.02 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7357.60 ± 3.5% | not timed | not timed | 615.36 ± 0.2% | 11.13 ± 0.0% | not timed | not timed | 7482.60 ± 2.7% | | 0.98 | 11.96 | 660.77 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7194.83 ± 3.3% | not timed | not timed | 616.20 ± 0.0% | 9.74 ± 0.0% | not timed | not timed | 7370.53 ± 3.2% | | 0.98 | 11.68 | 738.84 |
| imported/leipzig/tom-river | 2 | 6577.26 ± 1.6% | not timed | not timed | 5152.69 ± 0.1% | 30.87 ± 0.1% | not timed | not timed | 6612.88 ± 0.8% | | 0.99 | 1.28 | 213.04 |
| imported/leipzig/ing | 78424 | 603.38 ± 1.3% | not timed | not timed | 571.45 ± 0.1% | 28.27 ± 2.8% | not timed | not timed | 601.98 ± 0.7% | | 1.00 | 1.06 | 21.34 |
| imported/leipzig/ing-whitespace | 55248 | 1944.72 ± 1.1% | not timed | not timed | 2056.42 ± 0.3% | 20.57 ± 2.9% | not timed | not timed | 1951.30 ± 1.2% | | 1.00 | 0.95 | 94.53 |
| imported/leipzig/awyer-inn | 209 | 6338.90 ± 1.4% | not timed | not timed | 4285.01 ± 0.1% | 22.69 ± 0.1% | not timed | not timed | 6417.25 ± 1.4% | | 0.99 | 1.48 | 279.35 |
| imported/leipzig/quotes-bounded | 8886 | 2415.47 ± 0.5% | not timed | not timed | 2857.31 ± 0.4% | 38.30 ± 0.2% | not timed | not timed | 2416.71 ± 1.0% | | 1.00 | 0.85 | 63.06 |
| imported/leipzig/non-ascii-alternate | 2 | 13043.22 ± 2.8% | not timed | not timed | 5675.63 ± 0.1% | 50.93 ± 0.1% | not timed | not timed | 13102.89 ± 2.2% | | 1.00 | 2.30 | 256.13 |
| imported/leipzig/math-symbols | 69 | 1984.26 ± 0.8% | not timed | not timed | 618.45 ± 0.0% | 36.63 ± 0.0% | not timed | not timed | 1976.99 ± 0.4% | | 1.00 | 3.21 | 54.18 |
| imported/leipzig/bounded-strings-ending-z | 0 | 568.03 ± 0.3% | not timed | not timed | 618.28 ± 0.1% | 22.49 ± 0.1% | not timed | not timed | 574.61 ± 0.2% | | 0.99 | 0.92 | 25.26 |
| imported/lh3lh3-reb/uri | 17549 | 912.94 ± 0.2% | not timed | not timed | 1070.22 ± 0.2% | 28.38 ± 2.2% | not timed | not timed | 914.76 ± 0.3% | | 1.00 | 0.85 | 32.17 |
| imported/lh3lh3-reb/email | 15057 | 1320.71 ± 0.2% | not timed | not timed | 1169.38 ± 0.1% | 30.73 ± 4.0% | not timed | not timed | 1325.19 ± 0.2% | | 1.00 | 1.13 | 42.98 |
| imported/lh3lh3-reb/date | 668 | 1100.72 ± 0.2% | not timed | not timed | 1045.15 ± 0.1% | 50.35 ± 3.8% | not timed | not timed | 1103.98 ± 0.3% | | 1.00 | 1.05 | 21.86 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 658.20 ± 0.1% | not timed | not timed | 424.25 ± 0.1% | 15.80 ± 1.1% | not timed | not timed | 658.05 ± 0.2% | | 1.00 | 1.55 | 41.65 |
| imported/mariomka/email | 92 | 23484.83 ± 0.2% | not timed | not timed | 29336.42 ± 1.3% | 32.83 ± 0.1% | not timed | not timed | 23308.14 ± 1.0% | | 1.01 | 0.80 | 715.34 |
| imported/mariomka/uri | 5301 | 5610.29 ± 0.4% | not timed | not timed | 6075.98 ± 0.2% | 32.64 ± 0.5% | not timed | not timed | 5638.19 ± 0.5% | | 1.00 | 0.92 | 171.89 |
| imported/mariomka/ip | 5 | 2574.31 ± 2.9% | not timed | not timed | 2969.18 ± 0.1% | 21.04 ± 0.3% | not timed | not timed | 2574.80 ± 3.1% | | 1.00 | 0.87 | 122.38 |
| imported/rsc/no-exponential | 0 | 601.15 ± 0.4% | not timed | not timed | 319.60 ± 0.4% | 23.85 ± 0.3% | not timed | not timed | 606.73 ± 0.2% | | 0.99 | 1.88 | 25.20 |
| imported/rsc/literal | 1 | 2375.34 ± 2.0% | not timed | not timed | 1641.99 ± 8.8% | 189.16 ± 15.4% | not timed | not timed | 2374.33 ± 5.1% | | 1.00 | 1.45 | 12.56 |
| imported/rsc/not-literal | 2 | 876.32 ± 0.1% | not timed | not timed | 731.73 ± 0.2% | 46.40 ± 9.0% | not timed | not timed | 877.94 ± 2.4% | | 1.00 | 1.20 | 18.89 |
| imported/rsc/match-class | 1 | 1718.28 ± 11.2% | not timed | not timed | 1653.48 ± 0.4% | 58.39 ± 0.6% | not timed | not timed | 1721.57 ± 0.5% | | 1.00 | 1.04 | 29.43 |
| imported/rsc/match-class-in-range | 1 | 1723.97 ± 2.5% | not timed | not timed | 2270.12 ± 3.4% | 60.05 ± 5.8% | not timed | not timed | 1716.34 ± 0.4% | | 1.00 | 0.76 | 28.71 |
| imported/rsc/match-class-unicode | 1 | 551.05 ± 0.5% | not timed | not timed | 506.21 ± 0.0% | 72.78 ± 7.4% | not timed | not timed | 549.59 ± 2.0% | | 1.00 | 1.09 | 7.57 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1445.22 ± 0.2% | not timed | not timed | 940.84 ± 0.1% | 228.66 ± 0.5% | not timed | not timed | 1447.52 ± 0.4% | | 1.00 | 1.54 | 6.32 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21642.58 ± 0.1% | not timed | not timed | 14133.59 ± 0.1% | 3424.26 ± 0.4% | not timed | not timed | 21740.91 ± 0.1% | | 1.00 | 1.53 | 6.32 |
| imported/rsc/anchored-literal-short-match | 4 | 713.65 ± 1.4% | not timed | not timed | 427.48 ± 0.2% | 84.09 ± 9.0% | not timed | not timed | 711.97 ± 1.6% | | 1.00 | 1.67 | 8.49 |
| imported/rsc/anchored-literal-long-match | 4 | 10705.36 ± 1.2% | not timed | not timed | 6495.20 ± 0.3% | 1237.97 ± 4.6% | not timed | not timed | 10691.95 ± 1.4% | | 1.00 | 1.65 | 8.65 |
| imported/rsc/one-pass-short | 17 | 430.59 ± 7.0% | not timed | not timed | 199.12 ± 0.4% | 31.24 ± 11.9% | not timed | not timed | 405.77 ± 1.6% | | 1.06 | 2.16 | 13.78 |
| imported/rsc/one-pass-short-not | 17 | 280.95 ± 3.4% | not timed | not timed | 224.78 ± 0.2% | 29.73 ± 9.9% | not timed | not timed | 281.20 ± 1.4% | | 1.00 | 1.25 | 9.45 |
| imported/rsc/one-pass-long-prefix | 26 | 376.82 ± 2.0% | not timed | not timed | 265.43 ± 0.3% | 108.70 ± 17.6% | not timed | not timed | 385.85 ± 8.2% | | 0.98 | 1.42 | 3.47 |
| imported/rsc/one-pass-long-prefix-not | 26 | 377.10 ± 1.9% | not timed | not timed | 257.98 ± 0.1% | 65.93 ± 17.2% | not timed | not timed | 382.83 ± 1.3% | | 0.99 | 1.46 | 5.72 |
| imported/rsc/long-needle1 | 31 | 21902.35 ± 0.1% | not timed | not timed | 20140.27 ± 0.0% | 3.76 ± 0.2% | not timed | not timed | 21913.82 ± 0.4% | | 1.00 | 1.09 | 5822.15 |
| imported/rsc/long-needle2 | 31 | 22094.39 ± 0.1% | not timed | not timed | 216.16 ± 0.2% | 3.76 ± 0.2% | not timed | not timed | 22086.09 ± 0.1% | | 1.00 | 102.21 | 5872.76 |
| imported/rsc/easy0-32 | 26 | 1399.45 ± 2.8% | not timed | not timed | 1508.17 ± 0.5% | 148.93 ± 19.6% | not timed | not timed | 1411.19 ± 1.0% | | 0.99 | 0.93 | 9.40 |
| imported/rsc/easy0-1k | 26 | 12893.00 ± 1.9% | not timed | not timed | 12365.73 ± 0.5% | 2321.39 ± 11.9% | not timed | not timed | 12872.40 ± 0.7% | | 1.00 | 1.04 | 5.55 |
| imported/rsc/easy0-32k | 26 | 22683.44 ± 0.1% | not timed | not timed | 20396.43 ± 0.2% | 18809.47 ± 27.3% | not timed | not timed | 22672.89 ± 1.4% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21169.45 ± 3.7% | not timed | not timed | 19079.06 ± 2.5% | 34601.53 ± 5.7% | not timed | not timed | 20671.03 ± 3.3% | | 1.02 | 1.11 | 0.61 |
| imported/rsc/easy1-32 | 19 | 812.51 ± 1.8% | not timed | not timed | 622.39 ± 0.2% | 129.98 ± 15.4% | not timed | not timed | 814.06 ± 2.2% | | 1.00 | 1.31 | 6.25 |
| imported/rsc/easy1-1k | 19 | 16699.55 ± 0.4% | not timed | not timed | 12765.88 ± 0.2% | 2486.92 ± 14.0% | not timed | not timed | 16680.99 ± 2.0% | | 1.00 | 1.31 | 6.71 |
| imported/rsc/easy1-32k | 19 | 521189.57 ± 2.4% | not timed | not timed | 412078.22 ± 0.4% | 20573.07 ± 23.4% | not timed | not timed | 522925.86 ± 0.4% | | 1.00 | 1.26 | 25.33 |
| imported/rsc/easy1-1mb | 19 | 16787701.73 ± 0.0% | not timed | not timed | 12802560.71 ± 0.2% | 34434.77 ± 15.9% | not timed | not timed | 16762093.90 ± 0.1% | | 1.00 | 1.31 | 487.52 |
| imported/rsc/medium-32 | 27 | 781.63 ± 0.8% | not timed | not timed | 624.07 ± 0.1% | 70.01 ± 10.5% | not timed | not timed | 780.71 ± 1.9% | | 1.00 | 1.25 | 11.17 |
| imported/rsc/medium-1k | 27 | 13900.74 ± 0.6% | not timed | not timed | 10920.59 ± 0.1% | 72.07 ± 0.1% | not timed | not timed | 13950.20 ± 0.5% | | 1.00 | 1.27 | 192.87 |
| imported/rsc/medium-32k | 27 | 434835.93 ± 0.3% | not timed | not timed | 345299.68 ± 0.6% | 48.65 ± 0.2% | not timed | not timed | 434005.79 ± 0.7% | | 1.00 | 1.26 | 8938.68 |
| imported/rsc/medium-1mb | 27 | 13860155.20 ± 0.3% | not timed | not timed | 11088397.50 ± 0.1% | 48.83 ± 0.4% | not timed | not timed | 13874724.45 ± 0.5% | | 1.00 | 1.25 | 283859.98 |
| imported/rsc/hard-32 | 58 | 425.49 ± 0.1% | not timed | not timed | 361.94 ± 0.1% | 49.53 ± 7.9% | not timed | not timed | 421.99 ± 1.7% | | 1.01 | 1.18 | 8.59 |
| imported/rsc/hard-1k | 27 | 13629.87 ± 0.1% | not timed | not timed | 11428.06 ± 0.3% | 40.76 ± 0.2% | not timed | not timed | 13591.93 ± 0.3% | | 1.00 | 1.19 | 334.42 |
| imported/rsc/hard-32k | 27 | 425960.98 ± 0.2% | not timed | not timed | 358787.88 ± 0.1% | 29.31 ± 0.2% | not timed | not timed | 424153.57 ± 0.5% | | 1.00 | 1.19 | 14533.39 |
| imported/rsc/hard-1mb | 51 | 8481270.51 ± 0.1% | not timed | not timed | 7259706.88 ± 0.2% | 29.45 ± 0.0% | not timed | not timed | 8295864.07 ± 0.3% | | 1.02 | 1.17 | 288016.97 |
| imported/rsc/reallyhard0-32 | 58 | 268.47 ± 0.2% | not timed | not timed | 216.40 ± 0.0% | 49.60 ± 7.8% | not timed | not timed | 267.85 ± 2.4% | | 1.00 | 1.24 | 5.41 |
| imported/rsc/reallyhard0-1k | 27 | 582.74 ± 0.6% | not timed | not timed | 581.76 ± 0.3% | 40.70 ± 2.0% | not timed | not timed | 578.16 ± 0.4% | | 1.01 | 1.00 | 14.32 |
| imported/rsc/reallyhard0-32k | 27 | 602.09 ± 0.5% | not timed | not timed | 616.21 ± 0.3% | 29.31 ± 0.2% | not timed | not timed | 599.44 ± 0.5% | | 1.00 | 0.98 | 20.54 |
| imported/rsc/reallyhard0-1mb | 51 | 572.37 ± 0.4% | not timed | not timed | 617.46 ± 0.0% | 29.41 ± 0.1% | not timed | not timed | 561.45 ± 1.0% | | 1.02 | 0.93 | 19.46 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.84 ± 1.8% | not timed | not timed | 195.73 ± 1.0% | 60.52 ± 12.7% | not timed | not timed | 284.39 ± 2.0% | | 1.03 | 1.49 | 4.82 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6913.87 ± 0.1% | not timed | not timed | 5920.48 ± 0.5% | 34.07 ± 5.0% | not timed | not timed | 6927.47 ± 0.2% | | 1.00 | 1.17 | 202.96 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21734.24 ± 0.1% | not timed | not timed | 19272.67 ± 0.5% | 25.04 ± 1.8% | not timed | not timed | 21752.10 ± 0.0% | | 1.00 | 1.13 | 868.13 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21157.61 ± 2.0% | not timed | not timed | 19358.32 ± 1.1% | 24.94 ± 1.1% | not timed | not timed | 21157.22 ± 1.3% | | 1.00 | 1.09 | 848.45 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.90 ± 1.8% | not timed | not timed | 211.69 ± 0.3% | 60.74 ± 11.5% | not timed | not timed | 285.18 ± 1.8% | | 1.00 | 1.35 | 4.69 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5869.24 ± 0.1% | not timed | not timed | 6193.40 ± 0.2% | 33.74 ± 1.9% | not timed | not timed | 5880.03 ± 0.1% | | 1.00 | 0.95 | 173.97 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21037.19 ± 0.1% | not timed | not timed | 19231.84 ± 0.4% | 24.57 ± 1.8% | not timed | not timed | 21226.82 ± 0.0% | | 0.99 | 1.09 | 856.06 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21080.54 ± 2.7% | not timed | not timed | 19357.24 ± 3.0% | 24.68 ± 1.4% | not timed | not timed | 21133.66 ± 0.9% | | 1.00 | 1.09 | 854.14 |
| imported/sherlock/name-sherlock | 776 | 19292.37 ± 1.9% | not timed | not timed | 18068.33 ± 0.6% | 9994.85 ± 23.3% | not timed | not timed | 19302.39 ± 2.2% | | 1.00 | 1.07 | 1.93 |
| imported/sherlock/name-holmes | 2766 | 14407.39 ± 4.3% | not timed | not timed | 15267.14 ± 0.7% | 3130.49 ± 23.1% | not timed | not timed | 14634.46 ± 4.3% | | 0.98 | 0.94 | 4.60 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19240.50 ± 1.8% | not timed | not timed | 18074.77 ± 0.4% | 7961.34 ± 35.0% | not timed | not timed | 19296.12 ± 0.4% | | 1.00 | 1.06 | 2.42 |
| imported/sherlock/name-sherlock-casei | 816 | 15162.20 ± 0.3% | not timed | not timed | 4004.06 ± 0.3% | 32.42 ± 0.5% | not timed | not timed | 15142.56 ± 0.3% | | 1.00 | 3.79 | 467.66 |
| imported/sherlock/name-holmes-casei | 2802 | 9214.48 ± 5.2% | not timed | not timed | 3287.73 ± 0.2% | 37.33 ± 0.4% | not timed | not timed | 9210.47 ± 4.9% | | 1.00 | 2.80 | 246.81 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12144.55 ± 0.7% | not timed | not timed | 3938.23 ± 0.3% | 32.50 ± 0.2% | not timed | not timed | 12145.84 ± 0.2% | | 1.00 | 3.08 | 373.71 |
| imported/sherlock/name-whitespace | 1461 | 15132.33 ± 2.0% | not timed | not timed | 14176.55 ± 0.3% | 7287.80 ± 43.1% | not timed | not timed | 15107.89 ± 0.3% | | 1.00 | 1.07 | 2.08 |
| imported/sherlock/name-alt1 | 1142 | 11517.41 ± 2.0% | not timed | not timed | 16037.47 ± 1.2% | 4124.54 ± 22.2% | not timed | not timed | 11511.37 ± 0.8% | | 1.00 | 0.72 | 2.79 |
| imported/sherlock/name-alt2 | 3542 | 8824.17 ± 0.7% | not timed | not timed | 3826.12 ± 0.2% | 31.33 ± 0.1% | not timed | not timed | 8836.48 ± 0.8% | | 1.00 | 2.31 | 281.67 |
| imported/sherlock/name-alt3 | 4507 | 5533.32 ± 0.4% | not timed | not timed | 3629.23 ± 0.2% | 9.94 ± 0.4% | not timed | not timed | 5539.97 ± 0.5% | | 1.00 | 1.52 | 556.69 |
| imported/sherlock/name-alt3-casei | 4593 | 1519.82 ± 2.8% | not timed | not timed | 285.56 ± 0.2% | 6.45 ± 0.1% | not timed | not timed | 1525.31 ± 1.8% | | 1.00 | 5.32 | 235.71 |
| imported/sherlock/name-alt4 | 3686 | 6379.91 ± 0.2% | not timed | not timed | 3716.90 ± 0.3% | 31.27 ± 0.2% | not timed | not timed | 6378.72 ± 0.5% | | 1.00 | 1.72 | 204.05 |
| imported/sherlock/name-alt4-casei | 4254 | 2787.48 ± 2.2% | not timed | not timed | 2567.55 ± 0.2% | 19.73 ± 0.1% | not timed | not timed | 2790.27 ± 1.0% | | 1.00 | 1.09 | 141.29 |
| imported/sherlock/name-alt5 | 4028 | 6341.68 ± 0.2% | not timed | not timed | 3738.98 ± 0.2% | 21.64 ± 0.2% | not timed | not timed | 6340.19 ± 0.1% | | 1.00 | 1.70 | 293.07 |
| imported/sherlock/name-alt5-casei | 4104 | 3475.94 ± 1.9% | not timed | not timed | 2212.57 ± 0.2% | 14.35 ± 0.1% | not timed | not timed | 3485.70 ± 1.2% | | 1.00 | 1.57 | 242.27 |
| imported/sherlock/no-match-uncommon | 0 | 21222.88 ± 0.8% | not timed | not timed | 19168.82 ± 0.8% | 33835.18 ± 1.4% | not timed | not timed | 21197.36 ± 0.7% | | 1.00 | 1.11 | 0.63 |
| imported/sherlock/no-match-common | 0 | 19126.61 ± 0.3% | not timed | not timed | 19199.24 ± 0.8% | 1277.56 ± 0.9% | not timed | not timed | 19152.45 ± 0.4% | | 1.00 | 1.00 | 14.97 |
| imported/sherlock/no-match-really-common | 0 | 15079.63 ± 0.5% | not timed | not timed | 18397.07 ± 0.9% | 1276.56 ± 0.6% | not timed | not timed | 15083.58 ± 0.6% | | 1.00 | 0.82 | 11.81 |
| imported/sherlock/the-lower | 21654 | 2225.37 ± 0.8% | not timed | not timed | 2326.98 ± 0.5% | 236.22 ± 12.6% | not timed | not timed | 2233.25 ± 1.3% | | 1.00 | 0.96 | 9.42 |
| imported/sherlock/the-upper | 2223 | 11964.35 ± 1.7% | not timed | not timed | 13350.64 ± 0.4% | 2712.28 ± 1.3% | not timed | not timed | 12097.54 ± 1.9% | | 0.99 | 0.90 | 4.41 |
| imported/sherlock/the-casei | 23961 | 1931.05 ± 1.0% | not timed | not timed | 1313.84 ± 0.4% | 34.68 ± 23.9% | not timed | not timed | 1931.28 ± 0.4% | | 1.00 | 1.47 | 55.68 |
| imported/sherlock/everything-greedy | 581881 | 279.43 ± 0.1% | not timed | not timed | 158.96 ± 0.1% | 28.90 ± 35.9% | not timed | not timed | 279.43 ± 1.0% | | 1.00 | 1.76 | 9.67 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.31 ± 0.3% | not timed | not timed | 211.67 ± 0.5% | 33.04 ± 0.0% | not timed | not timed | 490.49 ± 0.3% | | 1.00 | 2.32 | 14.87 |
| imported/sherlock/letters | 447175 | 59.98 ± 0.9% | not timed | not timed | 31.63 ± 0.5% | 5.93 ± 28.7% | not timed | not timed | 60.14 ± 1.0% | | 1.00 | 1.90 | 10.11 |
| imported/sherlock/letters-upper | 14180 | 442.89 ± 2.1% | not timed | not timed | 366.16 ± 0.2% | 29.85 ± 24.9% | not timed | not timed | 445.03 ± 0.3% | | 1.00 | 1.21 | 14.84 |
| imported/sherlock/letters-lower | 432995 | 60.98 ± 0.6% | not timed | not timed | 32.45 ± 0.1% | 5.24 ± 30.1% | not timed | not timed | 61.41 ± 1.2% | | 0.99 | 1.88 | 11.63 |
| imported/sherlock/words | 447639 | 112.74 ± 1.4% | not timed | not timed | 80.97 ± 0.1% | 14.52 ± 26.4% | not timed | not timed | 112.93 ± 0.6% | | 1.00 | 1.39 | 7.76 |
| imported/sherlock/before-holmes | 4073 | 10243.65 ± 0.8% | not timed | not timed | 8281.13 ± 0.5% | 23.81 ± 2.1% | not timed | not timed | 10216.65 ± 0.6% | | 1.00 | 1.24 | 430.22 |
| imported/sherlock/before-after-holmes | 2593 | 9507.39 ± 0.8% | not timed | not timed | 9423.34 ± 0.3% | 24.06 ± 1.5% | not timed | not timed | 9593.24 ± 1.0% | | 0.99 | 1.01 | 395.11 |
| imported/sherlock/holmes-cochar-watson | 150 | 5230.64 ± 0.3% | not timed | not timed | 3416.09 ± 0.2% | 31.09 ± 0.1% | not timed | not timed | 5222.38 ± 0.3% | | 1.00 | 1.53 | 168.25 |
| imported/sherlock/holmes-coword-watson | 14309 | 1266.41 ± 4.2% | not timed | not timed | 1121.42 ± 0.3% | 6.77 ± 0.2% | not timed | not timed | 1260.76 ± 4.0% | | 1.00 | 1.13 | 186.95 |
| imported/sherlock/quotes | 14437 | 1453.11 ± 0.2% | not timed | not timed | 1755.20 ± 0.6% | 35.04 ± 0.3% | not timed | not timed | 1454.06 ± 0.4% | | 1.00 | 0.83 | 41.47 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 16948.87 ± 0.4% | not timed | not timed | 15661.04 ± 0.2% | 36.83 ± 0.1% | not timed | not timed | 17032.92 ± 0.8% | | 1.00 | 1.08 | 460.22 |
| imported/sherlock/word-ending-n | 35297 | 471.86 ± 0.9% | not timed | not timed | 406.07 ± 0.1% | 23.58 ± 21.3% | not timed | not timed | 473.31 ± 0.2% | | 1.00 | 1.16 | 20.01 |
| imported/sherlock/repeated-class-negation | 2130 | 12131.01 ± 1.1% | not timed | not timed | 10553.90 ± 0.6% | 11.59 ± 0.2% | not timed | not timed | 12125.31 ± 0.7% | | 1.00 | 1.15 | 1046.53 |
| imported/sherlock/ing-suffix | 20547 | 560.30 ± 0.6% | not timed | not timed | 514.65 ± 0.1% | 28.81 ± 0.1% | not timed | not timed | 560.42 ± 0.7% | | 1.00 | 1.09 | 19.44 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1655.12 ± 0.5% | not timed | not timed | 2089.30 ± 0.3% | 20.53 ± 26.6% | not timed | not timed | 1659.30 ± 0.9% | | 1.00 | 0.79 | 80.63 |
| opt/accelerate/whole-line | 239963 | 458.40 ± 0.3% | not timed | not timed | 373.03 ± 0.4% | 91.72 ± 16.1% | not timed | not timed | 456.95 ± 0.4% | | 1.00 | 1.23 | 5.00 |
| opt/accelerate/non-dna | 16745 | 427.19 ± 0.5% | not timed | not timed | 397.65 ± 0.3% | 29.56 ± 15.6% | not timed | not timed | 428.92 ± 0.4% | | 1.00 | 1.07 | 14.45 |
| opt/backtrack/words-english | 40536 | 134.47 ± 8.0% | not timed | not timed | 97.99 ± 0.1% | 19.41 ± 6.2% | not timed | not timed | 134.46 ± 0.2% | | 1.00 | 1.37 | 6.93 |
| opt/fixed-length/too-small-ascii | 0 | 1323.59 ± 1.1% | not timed | not timed | 661.48 ± 1.9% | 80.16 ± 1.2% | not timed | not timed | 1345.33 ± 0.6% | | 0.98 | 2.00 | 16.51 |
| opt/fixed-length/too-big-ascii | 0 | 10429.27 ± 0.6% | not timed | not timed | 5734.92 ± 0.3% | 126.32 ± 0.1% | not timed | not timed | 10358.21 ± 0.9% | | 1.01 | 1.82 | 82.56 |
| opt/fixed-length/go33484-1 | 0 | 2007139.42 ± 0.7% | not timed | not timed | 1097472.74 ± 0.1% | 61563.92 ± 0.2% | not timed | not timed | 1995845.90 ± 0.5% | | 1.01 | 1.83 | 32.60 |
| opt/fixed-length/go33484-2 | 0 | 2004935.90 ± 0.5% | not timed | not timed | 1106805.13 ± 0.3% | 31803.54 ± 1.5% | not timed | not timed | 1999930.00 ± 0.6% | | 1.00 | 1.81 | 63.04 |
| opt/fixed-length/go33484-3 | 0 | 200998.23 ± 0.8% | not timed | not timed | 110254.44 ± 0.5% | 763.36 ± 0.2% | not timed | not timed | 200512.66 ± 1.0% | | 1.00 | 1.82 | 263.31 |
| opt/literal-alt/one-pattern | 1 | 563.59 ± 1.9% | not timed | not timed | 542.52 ± 0.1% | 0.40 ± 0.2% | not timed | not timed | 560.16 ± 1.8% | | 1.01 | 1.04 | 1406.28 |
| opt/onepass/fn-predicate | 916 | 379.56 ± 0.9% | not timed | not timed | 341.35 ± 0.0% | 202.41 ± 12.6% | not timed | not timed | 383.57 ± 0.5% | | 0.99 | 1.11 | 1.88 |
| opt/onepass/first-three-words-english | 35128 | 183.27 ± 2.6% | not timed | not timed | 199.15 ± 0.1% | 82.25 ± 18.4% | not timed | not timed | 185.20 ± 2.4% | | 0.99 | 0.92 | 2.23 |
| opt/prefilter/literal-english | 1 | 19698.46 ± 0.4% | not timed | not timed | 20236.26 ± 0.4% | 17779.39 ± 0.6% | not timed | not timed | 19729.35 ± 0.3% | | 1.00 | 0.97 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13620.28 ± 0.3% | not timed | not timed | 4314.60 ± 0.2% | 32.68 ± 0.4% | not timed | not timed | 13612.80 ± 0.2% | | 1.00 | 3.16 | 416.82 |
| opt/prefilter/literal-russian | 1 | 20574.55 ± 0.9% | not timed | not timed | 19170.67 ± 1.0% | 3324.27 ± 0.3% | not timed | not timed | 20542.47 ± 0.9% | | 1.00 | 1.07 | 6.19 |
| opt/prefilter/literal-casei-russian | 1 | 8569.17 ± 0.7% | not timed | not timed | 3892.50 ± 0.1% | 31.84 ± 0.1% | not timed | not timed | 8533.72 ± 0.8% | | 1.00 | 2.20 | 269.12 |
| opt/prefilter/rust-functions | 948 | 6818.56 ± 19.2% | not timed | not timed | 8970.81 ± 0.5% | 1874.45 ± 2.8% | not timed | not timed | 6816.91 ± 0.5% | | 1.00 | 0.76 | 3.64 |
| opt/reverse-anchored/word-end | 1 | 29595449.68 ± 0.1% | not timed | not timed | 20942111.55 ± 0.3% | 50.31 ± 0.1% | not timed | not timed | 29556260.68 ± 0.1% | | 1.00 | 1.41 | 588260.97 |
| opt/reverse-inner/holmes | 2593 | 9492.65 ± 0.6% | not timed | not timed | 9423.94 ± 0.4% | 23.86 ± 2.2% | not timed | not timed | 9588.40 ± 2.3% | | 0.99 | 1.01 | 397.84 |
| opt/reverse-inner/email | 47 | 35697.97 ± 2.5% | not timed | not timed | 45042.35 ± 2.5% | 32.32 ± 0.4% | not timed | not timed | 36170.55 ± 5.0% | | 0.99 | 0.79 | 1104.38 |
| opt/reverse-inner/factored-prefix | 3542 | 594.35 ± 0.4% | not timed | not timed | 596.94 ± 0.1% | 12.54 ± 0.4% | not timed | not timed | 594.18 ± 0.4% | | 1.00 | 1.00 | 47.41 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20379.80 ± 0.2% | not timed | not timed | 614.32 ± 0.2% | 75.09 ± 0.3% | not timed | not timed | 20595.50 ± 0.1% | | 0.99 | 33.17 | 271.39 |
| opt/reverse-inner/no-quadratic-forward | 0 | 598.96 ± 5.5% | not timed | not timed | 288.47 ± 0.1% | 24.90 ± 0.1% | not timed | not timed | 665.68 ± 4.3% | | 0.90 | 2.08 | 24.06 |
| opt/reverse-suffix/holmes | 4073 | 10216.13 ± 0.3% | not timed | not timed | 8398.26 ± 0.5% | 23.90 ± 0.5% | not timed | not timed | 10190.94 ± 0.4% | | 1.00 | 1.22 | 427.37 |
| opt/reverse-suffix/no-quadratic | 0 | 20485.45 ± 0.2% | not timed | not timed | 612.65 ± 0.2% | 74.95 ± 0.1% | not timed | not timed | 20607.63 ± 0.2% | | 0.99 | 33.44 | 273.33 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.67 ± 3.1% | not timed | not timed | 127.59 ± 0.3% | 13.17 ± 15.3% | not timed | not timed | 160.44 ± 2.0% | | 1.00 | 1.26 | 12.20 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 160.73 ± 1.8% | not timed | not timed | 130.78 ± 0.2% | 13.31 ± 13.5% | not timed | not timed | 161.81 ± 3.0% | | 0.99 | 1.23 | 12.07 |
| reported/i1095-word-repetition/unicode-search | 512 | 204.06 ± 21.6% | not timed | not timed | 0.55 ± 0.3% | 112.32 ± 7.3% | not timed | not timed | 201.07 ± 23.8% | | 1.01 | 369.60 | 1.82 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.00 ± 0.4% | not timed | not timed | 292.69 ± 0.1% | 104.21 ± 0.2% | not timed | not timed | 321.69 ± 0.3% | | 1.00 | 1.10 | 3.08 |
| reported/i13-subset-regex/original-ascii | 4094 | 10135.03 ± 1.3% | not timed | not timed | 4504.83 ± 0.6% | 11.51 ± 0.1% | not timed | not timed | 10226.62 ± 1.6% | | 0.99 | 2.25 | 880.40 |
| reported/i13-subset-regex/original-unicode | 4094 | 10123.58 ± 1.2% | not timed | not timed | 252.54 ± 3.0% | 11.52 ± 1.1% | not timed | not timed | 10208.35 ± 5.1% | | 0.99 | 40.09 | 878.93 |
| reported/i13-subset-regex/big-ascii | 1955 | 9596.37 ± 2.9% | not timed | not timed | 68.21 ± 3.7% | 9.86 ± 0.1% | not timed | not timed | 9608.46 ± 2.6% | | 1.00 | 140.69 | 972.93 |
| reported/i13-subset-regex/big-unicode | 1955 | 9607.35 ± 3.0% | not timed | not timed | 12.28 ± 54.9% | 9.85 ± 0.3% | not timed | not timed | 9627.58 ± 2.6% | | 1.00 | 782.57 | 975.77 |
| reported/i13-subset-regex/huge-ascii | 55 | 9186.08 ± 2.7% | not timed | not timed | 11.05 ± 0.1% | 8.79 ± 0.1% | not timed | not timed | 9216.71 ± 2.5% | | 1.00 | 831.33 | 1045.48 |
| reported/i13-subset-regex/huge-unicode | 55 | 9176.64 ± 16.3% | not timed | not timed | 11.00 ± 0.3% | 8.77 ± 0.4% | not timed | not timed | 9250.07 ± 17.6% | | 0.99 | 834.53 | 1046.73 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.09 ± 0.0% | not timed | not timed | 11.04 ± 0.1% | 8.78 ± 1.2% | not timed | not timed | 6.04 ± 0.0% | | 1.01 | 0.55 | 0.69 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.08 ± 0.1% | not timed | not timed | 10.99 ± 0.3% | 8.78 ± 0.2% | not timed | not timed | 6.03 ± 0.1% | | 1.01 | 0.55 | 0.69 |
| reported/i787-keywords/ascii | 5674 | 480.27 ± 0.6% | not timed | not timed | 104.18 ± 0.1% | 6.63 ± 0.1% | not timed | not timed | 480.41 ± 0.2% | | 1.00 | 4.61 | 72.48 |
| reported/i787-keywords/opt-ascii | 5674 | 481.51 ± 0.3% | not timed | not timed | 273.55 ± 0.2% | 10.32 ± 0.4% | not timed | not timed | 481.07 ± 0.6% | | 1.00 | 1.76 | 46.66 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.4% | not timed | not timed | 4.97 ± 0.2% | 0.05 ± 0.2% | not timed | not timed | 7.06 ± 0.1% | | 1.02 | 1.44 | 144.96 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.76 ± 0.1% | 0.01 ± 0.2% | not timed | not timed | 3.42 ± 0.1% | | 1.01 | 1.25 | 269.93 |
| slow/quadratic-haystack-1x | 100 | 22.44 ± 6.9% | not timed | not timed | 10.03 ± 0.2% | 1.01 ± 13.4% | not timed | not timed | 22.64 ± 2.6% | | 0.99 | 2.24 | 22.11 |
| slow/quadratic-haystack-2x | 200 | 20.21 ± 1.0% | not timed | not timed | 5.53 ± 0.2% | 0.55 ± 1.1% | not timed | not timed | 20.16 ± 7.4% | | 1.00 | 3.65 | 37.03 |
| unicode/codepoints/any-one | 1112064 | 292.21 ± 0.3% | not timed | not timed | 173.65 ± 0.1% | 18.59 ± 2.8% | not timed | not timed | 292.53 ± 0.1% | | 1.00 | 1.68 | 15.72 |
| unicode/codepoints/any-all | 4382592 | 291.19 ± 0.6% | not timed | not timed | 246.86 ± 0.2% | 117.50 ± 0.3% | not timed | not timed | 291.35 ± 0.3% | | 1.00 | 1.18 | 2.48 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.71 ± 1.5% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 604.03 ± 0.4% | not timed | not timed | 615.20 ± 0.3% | 135.57 ± 0.4% | not timed | not timed | 604.94 ± 0.6% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.42 ± 0.3% | not timed | not timed | 38.94 ± 0.1% | 3.93 ± 1.0% | not timed | not timed | 45.43 ± 0.3% | | 1.00 | 1.17 | 11.55 |
| unicode/overlapping-words/english | 6156 | 26.32 ± 3.3% | not timed | not timed | 6.18 ± 0.3% | 2.33 ± 0.2% | not timed | not timed | 26.05 ± 3.3% | | 1.01 | 4.26 | 11.28 |
| unicode/overlapping-words/russian | 5710 | 13.06 ± 6.7% | not timed | not timed | 5.31 ± 0.3% | 6.26 ± 9.4% | not timed | not timed | 12.82 ± 0.2% | | 1.02 | 2.46 | 2.09 |
| unicode/word/boundary-any-english | 450561 | 125.36 ± 2.6% | not timed | not timed | 80.87 ± 0.4% | 11.59 ± 16.6% | not timed | not timed | 125.86 ± 0.4% | | 1.00 | 1.55 | 10.82 |
| unicode/word/boundary-long-english | 3466 | 606.57 ± 1.1% | not timed | not timed | 603.43 ± 0.1% | 32.38 ± 1.0% | not timed | not timed | 609.64 ± 1.8% | | 0.99 | 1.01 | 18.73 |
| unicode/word/around-holmes-english | 27 | 18374.75 ± 0.5% | not timed | not timed | 19768.16 ± 0.1% | 22.20 ± 1.0% | not timed | not timed | 18469.42 ± 0.4% | | 0.99 | 0.93 | 827.86 |
| wild/bibleref/long | 874 | 568.63 ± 0.0% | not timed | not timed | 585.52 ± 0.1% | 6.74 ± 0.0% | not timed | not timed | 567.21 ± 0.1% | | 1.00 | 0.97 | 84.37 |
| wild/bibleref/short | 30 | 29.51 ± 10.7% | not timed | not timed | 32.55 ± 0.3% | 14.65 ± 9.5% | not timed | not timed | 29.75 ± 1.2% | | 0.99 | 0.91 | 2.01 |
| wild/bibleref/line | 874 | 396.48 ± 0.1% | not timed | not timed | 223.61 ± 0.2% | 9.15 ± 0.3% | not timed | not timed | 396.97 ± 0.2% | | 1.00 | 1.77 | 43.32 |
| wild/caddy/caddy | 6 | 402.72 ± 1.0% | not timed | not timed | 250.46 ± 0.0% | 67.59 ± 12.2% | not timed | not timed | 416.99 ± 9.0% | | 0.97 | 1.61 | 5.96 |
| wild/dot-star-capture/rust-src-tools | 6 | 1060.16 ± 0.7% | not timed | not timed | 348.04 ± 0.2% | 13.53 ± 0.1% | not timed | not timed | 1057.58 ± 0.5% | | 1.00 | 3.05 | 78.37 |
| wild/ruff/noqa | 84 | 444.53 ± 0.3% | not timed | not timed | 481.52 ± 0.2% | 19.55 ± 2.0% | not timed | not timed | 445.36 ± 0.2% | | 1.00 | 0.92 | 22.73 |
| wild/ruff/unnecessary-coding-comment | 16 | 980.71 ± 0.4% | not timed | not timed | 703.73 ± 0.2% | 136.40 ± 10.9% | not timed | not timed | 979.60 ± 0.4% | | 1.00 | 1.39 | 7.19 |
| wild/ruff/string-quote-prefix | 2972 | 1414.75 ± 0.7% | not timed | not timed | 502.78 ± 0.4% | 318.42 ± 25.5% | not timed | not timed | 1414.94 ± 0.7% | | 1.00 | 2.81 | 4.44 |
| wild/ruff/space-around-operator | 1224378 | 226.15 ± 1.9% | not timed | not timed | 189.86 ± 0.1% | 18.45 ± 1.8% | not timed | not timed | 226.43 ± 1.9% | | 1.00 | 1.19 | 12.26 |
| wild/ruff/shebang | 282 | 1018.74 ± 0.4% | not timed | not timed | 331.08 ± 0.1% | 118.49 ± 10.0% | not timed | not timed | 1018.99 ± 0.4% | | 1.00 | 3.08 | 8.60 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13545.45 ± 0.3% | not timed | not timed | 13889.28 ± 0.6% | 6945.14 ± 0.4% | not timed | not timed | 13548.43 ± 0.4% | | 1.00 | 0.98 | 1.95 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12899.30 ± 0.3% | not timed | not timed | 13538.45 ± 0.4% | 6421.60 ± 0.5% | not timed | not timed | 12897.26 ± 0.6% | | 1.00 | 0.95 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12733.44 ± 1.3% | not timed | not timed | 13672.94 ± 0.6% | 6616.49 ± 0.7% | not timed | not timed | 12741.76 ± 0.4% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9768.11 ± 0.4% | not timed | not timed | 13577.91 ± 0.4% | 6733.78 ± 1.1% | not timed | not timed | 9763.18 ± 0.3% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 463.39 ± 0.4% | not timed | not timed | 65.44 ± 0.6% | 2.24 ± 0.6% | not timed | not timed | 465.10 ± 0.8% | | 1.00 | 7.08 | 206.93 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 1.3% | not timed | not timed | 0.01 ± 1.9% | 0.01 ± 16.2% | not timed | not timed | 0.03 ± 1.2% | | 1.01 | 3.02 | 4.10 |
| dictionary/compile/english-15 | 1 | 0.35 ± 19.4% | not timed | not timed | 0.07 ± 0.8% | 0.10 ± 15.8% | not timed | not timed | 0.35 ± 0.5% | | 1.00 | 4.96 | 3.33 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 1.4% | not timed | not timed | 0.02 ± 1.7% | 36.23 ± 2.3% | not timed | not timed | 0.23 ± 0.7% | | 1.00 | 12.21 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.59 ± 5.4% | not timed | not timed | 11.65 ± 0.3% | 56.07 ± 20.7% | not timed | not timed | 47.79 ± 1.8% | | 1.00 | 4.09 | 0.85 |
| reported/i787-keywords/compile | 1 | 36.56 ± 2.0% | not timed | not timed | 2.15 ± 0.3% | 17.47 ± 24.6% | not timed | not timed | 36.09 ± 4.3% | | 1.01 | 17.03 | 2.09 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 425.04 ± 2.8% | not timed | not timed | 118.98 ± 0.2% | 575.68 ± 22.0% | not timed | not timed | 430.19 ± 1.5% | | 0.99 | 3.57 | 0.74 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 49.22 ± 1.9% | not timed | not timed | 4.09 ± 0.7% | 44.75 ± 15.8% | not timed | not timed | 49.57 ± 2.3% | | 0.99 | 12.04 | 1.10 |
| unicode/compile/one-letter | 53 | 6.64 ± 2.0% | not timed | not timed | 4.62 ± 0.6% | 67.69 ± 6.4% | not timed | not timed | 6.61 ± 12.1% | | 1.00 | 1.44 | 0.0980 |
| unicode/compile/fifty-letters | 1 | 1.03 ± 16.2% | not timed | not timed | 0.10 ± 0.7% | 67.30 ± 9.2% | not timed | not timed | 1.05 ± 10.0% | | 0.97 | 10.33 | 0.0153 |
| unicode/compile/fifty-letters-ascii | 1 | 243.01 ± 8.3% | not timed | not timed | 53.33 ± 0.2% | 196.71 ± 4.7% | not timed | not timed | 246.47 ± 8.3% | | 0.99 | 4.56 | 1.24 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 373.70 ± 7.8% | not timed | not timed | 47.70 ± 0.7% | 685.77 ± 26.8% | not timed | not timed | 376.42 ± 1.7% | | 0.99 | 7.83 | 0.54 |
| unicode/compile/match-every-line-ascii | 4 | 680.11 ± 18.4% | not timed | not timed | 146.37 ± 0.3% | 697.07 ± 16.1% | not timed | not timed | 687.10 ± 2.7% | | 0.99 | 4.65 | 0.98 |
| unicode/compile/negated-class-matches-codepoint | 1 | 337.93 ± 13.2% | not timed | not timed | 50.97 ± 0.2% | 1251.13 ± 26.8% | not timed | not timed | 340.01 ± 1.1% | | 0.99 | 6.63 | 0.27 |
| wild/bibleref/compile | 3 | 5.75 ± 5.3% | not timed | not timed | 1.91 ± 0.7% | 33.06 ± 8.6% | not timed | not timed | 5.95 ± 8.9% | | 0.97 | 3.01 | 0.17 |
| wild/url/compile | 1 | 0.55 ± 15.9% | not timed | not timed | 0.14 ± 0.7% | 0.46 ± 32.2% | not timed | not timed | 0.55 ± 12.9% | | 1.00 | 3.78 | 1.20 |

