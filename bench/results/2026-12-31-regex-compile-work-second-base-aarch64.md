# bench-regex

| Field | Value |
|---|---|
| Commit | 2d4888da |
| Version | v0.14.0+40 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/52969307917 |
| Date | 2026-12-31 |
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
| literal: a word | 217 | 19392.56 ± 3.3% | 10705.90 ± 0.8% | 32.84 ± 0.3% | 18210.69 ± 1.7% | 9331.27 ± 6.7% | 17.69 ± 0.3% | 87.19 ± 0.2% | 19249.32 ± 0.9% | 1.81 | 1.01 | 1.06 | 2.08 |
| literal: a word that is not there | 0 | 21712.37 ± 1.2% | 9805.49 ± 0.6% | 32.69 ± 0.1% | 19680.52 ± 1.1% | 29130.90 ± 0.3% | 17.56 ± 0.3% | 83.04 ± 0.2% | 21418.42 ± 0.8% | 2.21 | 1.01 | 1.10 | 0.75 |
| literal: one of four words | 661 | 6321.22 ± 0.4% | 1767.65 ± 0.3% | 16.43 ± 0.4% | 3948.12 ± 0.2% | 21.90 ± 0.1% | 5.42 ± 0.2% | 6.93 ± 0.2% | 6329.10 ± 0.7% | 3.58 | 1.00 | 1.60 | 288.65 |
| literal: a word in any case | 217 | 14191.16 ± 0.3% | 1896.57 ± 0.6% | 23.71 ± 0.2% | 3975.44 ± 0.2% | 37.83 ± 0.2% | refused | differs | 14245.31 ± 0.4% | 7.48 | 1.00 | 3.57 | 375.11 |
| literal: an href attribute | 33 | 15815.16 ± 1.3% | 610.06 ± 0.3% | 30.06 ± 0.1% | 17106.56 ± 0.8% | 2262.05 ± 0.6% | 13.53 ± 0.4% | 76.05 ± 0.3% | 15808.48 ± 0.4% | 25.92 | 1.00 | 0.92 | 6.99 |
| literal: a word, second text | 123 | 19535.40 ± 3.5% | 4517.36 ± 0.6% | 32.15 ± 0.2% | 18136.91 ± 0.7% | 7577.49 ± 6.2% | 20.54 ± 1.2% | 71.06 ± 0.4% | 19424.26 ± 1.0% | 4.32 | 1.01 | 1.08 | 2.58 |
| class: two capitalized words | 1331 | 1155.37 ± 0.5% | 603.61 ± 0.3% | 30.19 ± 0.1% | 585.69 ± 0.1% | 40.74 ± 4.3% | 14.99 ± 0.1% | 68.84 ± 0.2% | 1153.77 ± 0.4% | 1.91 | 1.00 | 1.97 | 28.36 |
| class: a word that ends in ing | 3399 | 576.64 ± 0.2% | 576.65 ± 0.3% | 19.85 ± 0.1% | 547.92 ± 0.1% | 29.65 ± 3.3% | 8.31 ± 0.2% | 18.40 ± 0.9% | 577.21 ± 0.2% | 1.00 | 1.00 | 1.05 | 19.45 |
| class: a word in capitals | 2332 | 1540.93 ± 0.4% | 609.28 ± 0.3% | 32.01 ± 0.4% | 572.21 ± 0.2% | 43.51 ± 13.6% | 17.37 ± 0.4% | 82.29 ± 1.3% | 1542.08 ± 0.4% | 2.53 | 1.00 | 2.69 | 35.42 |
| class: a number | 8288 | 2656.13 ± 0.4% | 848.29 ± 0.1% | 31.67 ± 0.4% | 1733.29 ± 0.1% | 40.84 ± 13.1% | 0.56 ± 0.8% | 56.63 ± 0.6% | 2658.09 ± 0.5% | 3.13 | 1.00 | 1.53 | 65.04 |
| class: two capitalized words, second text | 5359 | 523.35 ± 0.4% | 531.87 ± 0.3% | 26.99 ± 0.1% | 484.28 ± 0.1% | 35.52 ± 7.1% | 17.43 ± 0.4% | 64.00 ± 0.2% | 523.87 ± 0.1% | 0.98 | 1.00 | 1.08 | 14.73 |
| other: a word between two words | 6104 | 780.24 ± 0.2% | 603.58 ± 0.2% | 26.98 ± 0.0% | 739.08 ± 0.4% | 108.33 ± 15.2% | 11.45 ± 0.1% | 69.91 ± 0.3% | 778.58 ± 0.1% | 1.29 | 1.00 | 1.06 | 7.20 |
| other: a number before a unit, second text | 1481 | 6105.52 ± 1.3% | 1136.84 ± 0.2% | 30.43 ± 0.2% | 5210.52 ± 0.4% | 40.85 ± 0.2% | 18.52 ± 0.1% | 66.99 ± 0.3% | 6078.70 ± 1.0% | 5.37 | 1.00 | 1.17 | 149.46 |
| other: a heading's start tag | 110 | 14036.93 ± 0.7% | 742.96 ± 0.1% | 31.41 ± 0.2% | 1705.47 ± 0.1% | 1578.92 ± 6.1% | 16.40 ± 0.5% | 89.02 ± 0.3% | 14060.49 ± 0.5% | 18.89 | 1.00 | 8.23 | 8.89 |
| other: a whole word | 217 | 16320.62 ± 1.0% | 602.13 ± 0.3% | 33.15 ± 0.4% | 14663.54 ± 1.1% | 49.43 ± 0.4% | 13.56 ± 0.1% | 55.84 ± 0.9% | 16293.61 ± 0.5% | 27.10 | 1.00 | 1.11 | 330.17 |
| other: a line's first word, second text | 3716 | 2593.86 ± 0.2% | 596.84 ± 0.1% | 35.05 ± 0.2% | 1584.16 ± 0.7% | 62.36 ± 8.3% | refused | refused | 2603.29 ± 0.8% | 4.35 | 1.00 | 1.64 | 41.59 |
| other: fourteen octets before an x | 87 | 21752.03 ± 1.3% | 245.51 ± 0.3% | 7.70 ± 0.1% | 4005.68 ± 1.5% | 10.66 ± 0.0% | differs | 17.77 ± 0.3% | 21851.10 ± 5.1% | 88.60 | 1.00 | 5.43 | 2040.58 |
| other: a Greek word | 21815 | 530.06 ± 0.1% | 426.68 ± 0.0% | 40.21 ± 0.1% | 289.65 ± 0.2% | 49.21 ± 9.6% | differs | refused | 532.55 ± 0.5% | 1.24 | 1.00 | 1.83 | 10.77 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.44 ± 0.2% | 29.47 ± 0.4% | 0.99 ± 0.3% | 19.80 ± 0.2% | 2.78 ± 0.1% | differs | 3.99 ± 0.1% | 29.47 ± 0.5% | 1.00 | 1.00 | 1.49 | 10.60 |
| a UUID | 32895 | 23.94 ± 0.3% | 23.97 ± 0.4% | 0.82 ± 0.2% | 15.10 ± 0.2% | 3.10 ± 1.0% | 0.76 ± 0.4% | 3.59 ± 0.4% | 23.90 ± 0.3% | 1.00 | 1.00 | 1.59 | 7.73 |
| an IPv4 address | 33176 | 38.68 ± 0.7% | 38.72 ± 0.5% | 2.27 ± 0.3% | 29.24 ± 0.5% | 6.66 ± 0.2% | differs | 4.17 ± 0.1% | 38.70 ± 0.4% | 1.00 | 1.00 | 1.32 | 5.81 |
| a date and time | 32954 | 34.07 ± 0.2% | 34.23 ± 0.3% | 1.58 ± 0.3% | 21.45 ± 0.4% | 7.06 ± 0.2% | 1.32 ± 0.0% | 7.10 ± 0.2% | 34.35 ± 0.3% | 1.00 | 0.99 | 1.59 | 4.82 |
| a field path | 32606 | 32.70 ± 0.2% | 32.69 ± 0.2% | 1.12 ± 0.3% | 23.14 ± 0.1% | 3.48 ± 0.4% | differs | 2.96 ± 0.1% | 32.67 ± 0.3% | 1.00 | 1.00 | 1.41 | 9.40 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.53 ± 1.9% | 11.45 ± 1.9% | 11.50 ± 0.9% | 12.09 ± 0.1% | 4.96 ± 2.9% | 0.99 ± 1.0% | none | 11.56 ± 3.0% | 1.01 | 1.00 | 0.95 | 2.32 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 254.63 ± 0.1% | 254.68 ± 0.2% | 299.94 ± 0.1% | 86.43 ± 0.8% | 221.86 ± 1.0% | 508.61 ± 0.5% | 3860.11 ± 1.2% | 254.93 ± 0.2% | 1.00 | 1.00 | 2.95 | 1.15 |
| a UUID | 62 | 178.64 ± 0.2% | 178.54 ± 0.1% | 199.18 ± 0.3% | 45.83 ± 0.5% | 99.18 ± 0.9% | 202.83 ± 3.3% | 4246.05 ± 0.4% | 178.53 ± 0.2% | 1.00 | 1.00 | 3.90 | 1.80 |
| an IPv4 address | 29 | 412.00 ± 0.5% | 411.90 ± 0.3% | 542.99 ± 0.5% | 80.06 ± 0.7% | 130.89 ± 2.4% | 325.04 ± 1.3% | 7594.61 ± 0.4% | 412.81 ± 0.5% | 1.00 | 1.00 | 5.15 | 3.15 |
| a date and time | 56 | 265.21 ± 0.4% | 265.43 ± 0.5% | 315.22 ± 0.3% | 73.21 ± 0.2% | 136.75 ± 0.7% | 345.92 ± 3.7% | 4857.38 ± 0.3% | 265.79 ± 0.5% | 1.00 | 1.00 | 3.62 | 1.94 |
| a field path | 39 | 278.64 ± 0.6% | 278.91 ± 0.3% | 333.36 ± 0.3% | 79.73 ± 1.5% | 205.90 ± 2.2% | 517.41 ± 2.2% | 4906.40 ± 1.8% | 278.69 ± 0.3% | 1.00 | 1.00 | 3.49 | 1.35 |
| literal: a word | 7 | 575.77 ± 0.6% | 617.02 ± 0.7% | 978.84 ± 0.7% | 503.05 ± 0.1% | 623.61 ± 2.0% | 1014.53 ± 0.8% | 30180.51 ± 0.1% | 576.85 ± 0.6% | 0.93 | 1.00 | 1.14 | 0.92 |
| literal: a word that is not there | 8 | 546.83 ± 0.2% | 588.56 ± 0.5% | 909.33 ± 0.0% | 456.20 ± 0.2% | 601.07 ± 2.6% | 951.70 ± 0.6% | 28974.86 ± 0.4% | 546.24 ± 0.4% | 0.93 | 1.00 | 1.20 | 0.91 |
| literal: one of four words | 26 | 234.59 ± 0.2% | 345.58 ± 0.6% | 439.42 ± 0.6% | 51.09 ± 0.5% | 243.17 ± 1.2% | 386.74 ± 0.5% | 15415.45 ± 0.1% | 234.98 ± 0.3% | 0.68 | 1.00 | 4.59 | 0.96 |
| literal: a word in any case | 11 | 435.05 ± 0.1% | 463.49 ± 0.3% | 638.77 ± 0.3% | 15.64 ± 0.2% | 653.76 ± 1.4% | refused | 23251.09 ± 0.3% | 435.07 ± 0.4% | 0.94 | 1.00 | 27.81 | 0.67 |
| literal: an href attribute | 12 | 301.98 ± 0.3% | 311.14 ± 0.2% | 381.37 ± 0.4% | 45.26 ± 0.5% | 502.74 ± 2.0% | 801.10 ± 0.4% | 21620.40 ± 0.2% | 302.12 ± 0.3% | 0.97 | 1.00 | 6.67 | 0.60 |
| literal: a word, second text | 10 | 496.22 ± 0.2% | 538.41 ± 0.1% | 799.19 ± 0.1% | 406.01 ± 0.3% | 538.00 ± 1.2% | 833.33 ± 0.5% | 26817.71 ± 0.2% | 496.13 ± 0.1% | 0.92 | 1.00 | 1.22 | 0.92 |
| class: two capitalized words | 23 | 424.07 ± 0.3% | 443.47 ± 0.2% | 600.93 ± 0.4% | 103.30 ± 1.4% | 508.57 ± 1.9% | 776.38 ± 0.4% | 6568.53 ± 0.2% | 424.21 ± 0.5% | 0.96 | 1.00 | 4.11 | 0.83 |
| class: a word that ends in ing | 9 | 552.44 ± 0.1% | 606.76 ± 0.3% | 948.57 ± 0.3% | 134.34 ± 1.0% | 761.39 ± 1.4% | 1169.01 ± 0.2% | 16076.93 ± 0.1% | 552.49 ± 0.3% | 0.91 | 1.00 | 4.11 | 0.73 |
| class: a word in capitals | 16 | 521.26 ± 0.2% | 549.60 ± 0.6% | 812.40 ± 0.1% | 137.36 ± 1.7% | 754.23 ± 1.9% | 1074.00 ± 2.8% | 8675.49 ± 0.2% | 521.26 ± 0.2% | 0.95 | 1.00 | 3.79 | 0.69 |
| class: a number | 6 | 671.93 ± 0.4% | 721.26 ± 0.3% | 1239.91 ± 0.1% | 41.80 ± 1.1% | 1404.09 ± 1.0% | 2071.02 ± 1.1% | 22784.14 ± 0.1% | 672.46 ± 0.4% | 0.93 | 1.00 | 16.07 | 0.48 |
| class: two capitalized words, second text | 23 | 424.33 ± 0.3% | 443.31 ± 0.3% | 600.82 ± 0.4% | 102.48 ± 1.4% | 506.55 ± 2.9% | 797.98 ± 0.7% | 6569.35 ± 0.3% | 423.81 ± 0.3% | 0.96 | 1.00 | 4.14 | 0.84 |
| other: a word between two words | 13 | 483.04 ± 0.4% | 499.70 ± 0.2% | 710.15 ± 0.1% | 133.02 ± 0.3% | 502.99 ± 1.1% | 853.14 ± 0.6% | 14834.37 ± 0.5% | 482.56 ± 0.3% | 0.97 | 1.00 | 3.63 | 0.96 |
| other: a number before a unit, second text | 15 | 441.38 ± 0.2% | 480.40 ± 0.2% | 674.54 ± 0.4% | 39.36 ± 0.3% | 634.45 ± 2.5% | 940.13 ± 0.9% | 15036.27 ± 0.8% | 441.02 ± 0.2% | 0.92 | 1.00 | 11.21 | 0.70 |
| other: a heading's start tag | 13 | 318.02 ± 0.6% | 323.43 ± 0.7% | 399.51 ± 1.0% | 43.40 ± 0.4% | 631.02 ± 0.8% | 929.04 ± 0.2% | 17924.58 ± 0.3% | 317.32 ± 0.4% | 0.98 | 1.00 | 7.33 | 0.50 |
| other: a whole word | 11 | 510.06 ± 0.2% | 541.41 ± 0.1% | 799.55 ± 0.1% | 118.24 ± 0.8% | 564.54 ± 1.7% | 869.09 ± 0.8% | 26448.22 ± 1.1% | 509.58 ± 0.2% | 0.94 | 1.00 | 4.31 | 0.90 |
| other: a line's first word, second text | 17 | 511.09 ± 0.4% | 543.35 ± 0.5% | 804.91 ± 0.1% | 131.12 ± 0.1% | 713.69 ± 0.6% | refused | refused | 511.99 ± 0.5% | 0.94 | 1.00 | 3.90 | 0.72 |
| other: fourteen octets before an x | 16 | 104.52 ± 0.2% | 149.41 ± 0.4% | 164.55 ± 0.9% | 15.16 ± 0.7% | 455.52 ± 1.8% | 444.29 ± 0.7% | 12632.24 ± 0.2% | 104.52 ± 0.4% | 0.70 | 1.00 | 6.89 | 0.23 |
| other: a Greek word | 8 | 501.75 ± 0.2% | 630.24 ± 0.7% | 1005.92 ± 0.5% | 59.02 ± 0.8% | 1387.93 ± 1.5% | 1957.00 ± 0.6% | refused | 502.67 ± 0.4% | 0.80 | 1.00 | 8.50 | 0.36 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17337.19 ± 1.2% | not timed | not timed | 16207.94 ± 2.2% | 1968.78 ± 13.3% | not timed | not timed | 17302.63 ± 1.2% | | 1.00 | 1.07 | 8.81 |
| 01-literal/sherlock-casei-en | 522 | 11834.41 ± 1.0% | not timed | not timed | 3587.22 ± 0.2% | 32.45 ± 0.2% | not timed | not timed | 11828.31 ± 0.9% | | 1.00 | 3.30 | 364.75 |
| 01-literal/sherlock-ru | 724 | 17978.26 ± 1.1% | not timed | not timed | 17263.69 ± 0.2% | 1508.50 ± 9.8% | not timed | not timed | 18002.35 ± 0.3% | | 1.00 | 1.04 | 11.92 |
| 01-literal/sherlock-casei-ru | 746 | 6102.87 ± 0.2% | not timed | not timed | 3331.45 ± 0.1% | 30.71 ± 0.5% | not timed | not timed | 6169.09 ± 0.1% | | 0.99 | 1.83 | 198.71 |
| 01-literal/sherlock-zh | 30 | 18411.03 ± 0.7% | not timed | not timed | 18745.90 ± 0.6% | 2516.64 ± 20.4% | not timed | not timed | 18414.63 ± 1.3% | | 1.00 | 0.98 | 7.32 |
| 02-literal-alternate/sherlock-en | 714 | 6088.77 ± 0.3% | not timed | not timed | 3936.45 ± 0.1% | 16.62 ± 0.3% | not timed | not timed | 6080.25 ± 0.2% | | 1.00 | 1.55 | 366.35 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1961.11 ± 0.9% | not timed | not timed | 698.74 ± 0.2% | 11.07 ± 0.2% | not timed | not timed | 1967.36 ± 0.7% | | 1.00 | 2.81 | 177.22 |
| 02-literal-alternate/sherlock-ru | 899 | 5487.18 ± 0.3% | not timed | not timed | 3257.02 ± 0.1% | 22.68 ± 22.0% | not timed | not timed | 5551.91 ± 0.1% | | 0.99 | 1.68 | 241.99 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2038.19 ± 0.5% | not timed | not timed | 1232.64 ± 0.2% | 9.10 ± 0.2% | not timed | not timed | 2037.01 ± 0.3% | | 1.00 | 1.65 | 223.94 |
| 02-literal-alternate/sherlock-zh | 207 | 7305.26 ± 0.2% | not timed | not timed | 4156.60 ± 0.2% | 31.53 ± 0.1% | not timed | not timed | 7303.68 ± 0.2% | | 1.00 | 1.76 | 231.73 |
| 03-date/ascii | 111817 | 131.95 ± 1.0% | not timed | not timed | 95.76 ± 0.1% | 0.20 ± 1.6% | not timed | not timed | 132.64 ± 0.7% | | 0.99 | 1.38 | 646.98 |
| 04-ruff-noqa/real | 84 | 444.77 ± 0.1% | not timed | not timed | 474.67 ± 0.1% | 19.52 ± 1.4% | not timed | not timed | 445.65 ± 0.1% | | 1.00 | 0.94 | 22.79 |
| 04-ruff-noqa/tweaked | 44 | 831.92 ± 0.1% | not timed | not timed | 467.88 ± 0.1% | 365.41 ± 0.6% | not timed | not timed | 832.46 ± 0.2% | | 1.00 | 1.78 | 2.28 |
| 05-lexer-veryl/single | 124800 | 5.89 ± 1.1% | not timed | not timed | 5.41 ± 0.2% | 0.20 ± 1.0% | not timed | not timed | 5.91 ± 0.4% | | 1.00 | 1.09 | 28.87 |
| 06-cloud-flare-redos/original | 107 | 444.87 ± 0.1% | not timed | not timed | 213.68 ± 0.0% | 24.91 ± 0.1% | not timed | not timed | 445.48 ± 0.2% | | 1.00 | 2.08 | 17.86 |
| 06-cloud-flare-redos/simplified-short | 102 | 444.59 ± 7.5% | not timed | not timed | 229.30 ± 0.1% | 26.68 ± 1.4% | not timed | not timed | 445.54 ± 0.3% | | 1.00 | 1.94 | 16.66 |
| 06-cloud-flare-redos/simplified-long | 10000 | 619.47 ± 1.9% | not timed | not timed | 256.76 ± 0.2% | 28.85 ± 5.2% | not timed | not timed | 619.56 ± 0.1% | | 1.00 | 2.41 | 21.47 |
| 07-unicode-character-data/parse-line | 558784 | 239.44 ± 0.7% | not timed | not timed | 181.53 ± 0.1% | 42.95 ± 1.4% | not timed | not timed | 239.93 ± 0.4% | | 1.00 | 1.32 | 5.58 |
| 08-words/all-english | 56691 | 125.75 ± 0.8% | not timed | not timed | 83.20 ± 0.2% | 13.00 ± 11.5% | not timed | not timed | 125.78 ± 0.7% | | 1.00 | 1.51 | 9.67 |
| 08-words/long-english | 839 | 618.08 ± 0.4% | not timed | not timed | 595.48 ± 0.3% | 32.62 ± 0.6% | not timed | not timed | 616.97 ± 0.7% | | 1.00 | 1.04 | 18.95 |
| 09-aws-keys/full | 0 | 1001.62 ± 0.1% | not timed | not timed | 495.94 ± 0.1% | 64.47 ± 3.4% | not timed | not timed | 1001.38 ± 0.2% | | 1.00 | 2.02 | 15.54 |
| 09-aws-keys/quick | 0 | 964.26 ± 0.2% | not timed | not timed | 993.83 ± 0.1% | 421.25 ± 1.2% | not timed | not timed | 964.31 ± 0.2% | | 1.00 | 0.97 | 2.29 |
| 10-bounded-repeat/letters-en | 1833 | 577.92 ± 2.3% | not timed | not timed | 518.77 ± 0.5% | 19.57 ± 0.5% | not timed | not timed | 573.30 ± 2.9% | | 1.01 | 1.11 | 29.53 |
| 10-bounded-repeat/letters-ru | 3475 | 504.59 ± 1.4% | not timed | not timed | 478.03 ± 0.2% | 22.32 ± 11.8% | not timed | not timed | 505.01 ± 1.1% | | 1.00 | 1.06 | 22.61 |
| 10-bounded-repeat/context | 53 | 107.98 ± 2.3% | not timed | not timed | 65.99 ± 0.3% | 19.85 ± 0.2% | not timed | not timed | 108.22 ± 2.0% | | 1.00 | 1.64 | 5.44 |
| 10-bounded-repeat/capitals | 11 | 636.08 ± 7.8% | not timed | not timed | 618.47 ± 0.1% | 36.65 ± 0.1% | not timed | not timed | 637.33 ± 8.1% | | 1.00 | 1.03 | 17.36 |
| 11-unstructured-to-json/extract | 600 | 91.51 ± 1.7% | not timed | not timed | 78.17 ± 0.1% | 48.98 ± 0.7% | not timed | not timed | 91.19 ± 0.6% | | 1.00 | 1.17 | 1.87 |
| 12-dictionary/single | 1 | 560.16 ± 1.3% | not timed | not timed | 560.76 ± 0.2% | 0.41 ± 0.2% | not timed | not timed | 560.15 ± 1.4% | | 1.00 | 1.00 | 1372.54 |
| 14-quadratic/1x | 100 | 22.61 ± 1.4% | not timed | not timed | 10.04 ± 0.1% | 0.96 ± 3.1% | not timed | not timed | 22.63 ± 1.1% | | 1.00 | 2.25 | 23.49 |
| 14-quadratic/2x | 200 | 20.03 ± 1.4% | not timed | not timed | 5.54 ± 0.2% | 0.53 ± 0.9% | not timed | not timed | 20.02 ± 0.8% | | 1.00 | 3.61 | 37.73 |
| 14-quadratic/10x | 1000 | 12.44 ± 0.9% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.9% | not timed | not timed | 12.44 ± 1.1% | | 1.00 | 10.26 | 107.79 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.08 ± 0.7% | not timed | not timed | 0.34 ± 0.8% | 0.54 ± 5.4% | not timed | not timed | 1.07 ± 0.6% | | 1.00 | 3.14 | 2.00 |
| 04-ruff-noqa/compile-real | 1 | 117.37 ± 1.1% | not timed | not timed | 13.77 ± 0.4% | 137.86 ± 4.3% | not timed | not timed | 117.97 ± 0.3% | | 0.99 | 8.52 | 0.85 |
| 05-lexer-veryl/compile-single | 1 | 14.37 ± 0.4% | not timed | not timed | 2.55 ± 0.8% | 6.41 ± 4.4% | not timed | not timed | 14.41 ± 1.7% | | 1.00 | 5.64 | 2.24 |
| 07-unicode-character-data/compile | 1 | 116.82 ± 1.8% | not timed | not timed | 25.89 ± 0.4% | 35.09 ± 4.9% | not timed | not timed | 116.92 ± 2.1% | | 1.00 | 4.51 | 3.33 |
| 09-aws-keys/compile-full | 1 | 55.03 ± 0.6% | not timed | not timed | 8.36 ± 0.4% | 23.13 ± 2.3% | not timed | not timed | 55.51 ± 1.3% | | 0.99 | 6.58 | 2.38 |
| 09-aws-keys/compile-quick | 1 | 195.88 ± 0.9% | not timed | not timed | 46.87 ± 0.2% | 132.24 ± 1.9% | not timed | not timed | 195.72 ± 0.7% | | 1.00 | 4.18 | 1.48 |
| 10-bounded-repeat/compile-context | 1 | 67.56 ± 0.4% | not timed | not timed | 11.17 ± 0.1% | 15.85 ± 3.1% | not timed | not timed | 67.71 ± 0.7% | | 1.00 | 6.05 | 4.26 |
| 10-bounded-repeat/compile-capitals | 1 | 80.87 ± 3.6% | not timed | not timed | 8.10 ± 0.4% | 23.55 ± 5.1% | not timed | not timed | 81.54 ± 2.3% | | 0.99 | 9.99 | 3.43 |
| 11-unstructured-to-json/compile | 1 | 182.67 ± 0.8% | not timed | not timed | 41.58 ± 0.2% | 65.54 ± 6.7% | not timed | not timed | 182.38 ± 0.5% | | 1.00 | 4.39 | 2.79 |
| 12-dictionary/compile-single | 1 | 0.35 ± 0.4% | not timed | not timed | 0.07 ± 24.9% | 0.10 ± 11.4% | not timed | not timed | 0.35 ± 0.6% | | 1.00 | 5.14 | 3.61 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.89 ± 2.2% | not timed | not timed | 6.73 ± 0.1% | 0.51 ± 11.3% | not timed | not timed | 7.89 ± 0.6% | | 1.00 | 1.17 | 15.37 |
| dictionary/search/english-10 | 690 | 419.93 ± 8.9% | not timed | not timed | 164.50 ± 0.7% | 0.00 ± 1.0% | not timed | not timed | 383.34 ± 6.1% | | 1.10 | 2.55 | 151341.63 |
| dictionary/search/english-15 | 15 | 559.52 ± 1.8% | not timed | not timed | 552.41 ± 0.6% | 0.37 ± 0.2% | not timed | not timed | 559.67 ± 1.3% | | 1.00 | 1.01 | 1519.17 |
| folly/awyer-inn-busted | 1 | 21363.41 ± 0.1% | not timed | not timed | 143.59 ± 0.1% | 43.90 ± 0.2% | not timed | not timed | 21359.96 ± 0.1% | | 1.00 | 148.78 | 486.60 |
| folly/literal-never-match-rare | 0 | 21009.11 ± 0.8% | not timed | not timed | 19776.35 ± 1.2% | 40367.90 ± 1.0% | not timed | not timed | 20947.72 ± 0.7% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12501.09 ± 3.4% | not timed | not timed | 19741.50 ± 0.5% | 2201.15 ± 0.5% | not timed | not timed | 12480.99 ± 2.9% | | 1.00 | 0.63 | 5.68 |
| folly/literal-never-match-tricksy | 1 | 8954.98 ± 0.3% | not timed | not timed | 4411.31 ± 0.2% | 3050.25 ± 0.8% | not timed | not timed | 8947.06 ± 0.3% | | 1.00 | 2.03 | 2.94 |
| grep/every-line | 239963 | 1301.98 ± 0.5% | not timed | not timed | 954.06 ± 0.2% | 363.38 ± 16.4% | not timed | not timed | 1306.32 ± 0.5% | | 1.00 | 1.36 | 3.58 |
| grep/long-words-ascii | 5073 | 526.66 ± 0.3% | not timed | not timed | 470.50 ± 0.3% | 46.33 ± 6.1% | not timed | not timed | 525.64 ± 0.1% | | 1.00 | 1.12 | 11.37 |
| imported/leipzig/twain | 811 | 18651.89 ± 4.7% | not timed | not timed | 19117.55 ± 4.1% | 11820.20 ± 11.5% | not timed | not timed | 18545.22 ± 5.0% | | 1.01 | 0.98 | 1.58 |
| imported/leipzig/twain-insensitive | 965 | 9448.29 ± 4.3% | not timed | not timed | 4188.04 ± 2.0% | 37.36 ± 0.6% | not timed | not timed | 9489.91 ± 3.5% | | 1.00 | 2.26 | 252.89 |
| imported/leipzig/shing | 1540 | 13838.45 ± 6.8% | not timed | not timed | 12395.12 ± 4.8% | 34.11 ± 0.0% | not timed | not timed | 13562.38 ± 4.1% | | 1.02 | 1.12 | 405.64 |
| imported/leipzig/huck-saw | 262 | 7983.11 ± 4.8% | not timed | not timed | 5416.91 ± 4.6% | 31.65 ± 0.1% | not timed | not timed | 8077.12 ± 9.8% | | 0.99 | 1.47 | 252.25 |
| imported/leipzig/word-ending-nn | 262 | 604.22 ± 0.3% | not timed | not timed | 616.58 ± 0.1% | 24.60 ± 0.7% | not timed | not timed | 604.09 ± 0.7% | | 1.00 | 0.98 | 24.56 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9604.06 ± 2.1% | not timed | not timed | 4214.47 ± 2.6% | 11.50 ± 0.3% | not timed | not timed | 9695.41 ± 6.4% | | 0.99 | 2.28 | 834.86 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7524.93 ± 4.3% | not timed | not timed | 5332.02 ± 1.7% | 16.91 ± 2.7% | not timed | not timed | 7595.66 ± 4.1% | | 0.99 | 1.41 | 445.00 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4091.95 ± 2.4% | not timed | not timed | 421.21 ± 0.6% | 11.08 ± 0.1% | not timed | not timed | 4051.62 ± 3.1% | | 1.01 | 9.71 | 369.39 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7145.56 ± 6.6% | not timed | not timed | 614.59 ± 0.0% | 11.11 ± 0.1% | not timed | not timed | 7092.75 ± 0.9% | | 1.01 | 11.63 | 643.22 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6450.29 ± 7.9% | not timed | not timed | 615.75 ± 0.1% | 9.71 ± 0.1% | not timed | not timed | 6711.52 ± 9.5% | | 0.96 | 10.48 | 664.46 |
| imported/leipzig/tom-river | 2 | 6098.92 ± 8.3% | not timed | not timed | 4876.03 ± 2.2% | 30.97 ± 0.1% | not timed | not timed | 6261.30 ± 5.7% | | 0.97 | 1.25 | 196.90 |
| imported/leipzig/ing | 78424 | 600.01 ± 1.0% | not timed | not timed | 571.30 ± 0.1% | 27.43 ± 3.5% | not timed | not timed | 602.35 ± 0.9% | | 1.00 | 1.05 | 21.87 |
| imported/leipzig/ing-whitespace | 55248 | 1899.50 ± 0.7% | not timed | not timed | 2058.37 ± 0.1% | 20.53 ± 2.6% | not timed | not timed | 1901.95 ± 1.0% | | 1.00 | 0.92 | 92.53 |
| imported/leipzig/awyer-inn | 209 | 6209.35 ± 3.2% | not timed | not timed | 4142.34 ± 1.5% | 22.67 ± 0.1% | not timed | not timed | 6215.01 ± 1.2% | | 1.00 | 1.50 | 273.93 |
| imported/leipzig/quotes-bounded | 8886 | 2452.03 ± 0.8% | not timed | not timed | 2909.42 ± 1.4% | 38.27 ± 0.1% | not timed | not timed | 2438.62 ± 0.9% | | 1.01 | 0.84 | 64.07 |
| imported/leipzig/non-ascii-alternate | 2 | 12702.96 ± 2.4% | not timed | not timed | 5626.60 ± 1.8% | 50.68 ± 0.1% | not timed | not timed | 12776.46 ± 2.4% | | 0.99 | 2.26 | 250.67 |
| imported/leipzig/math-symbols | 69 | 1987.34 ± 0.6% | not timed | not timed | 613.43 ± 0.3% | 36.59 ± 0.0% | not timed | not timed | 1992.63 ± 0.6% | | 1.00 | 3.24 | 54.31 |
| imported/leipzig/bounded-strings-ending-z | 0 | 574.70 ± 0.1% | not timed | not timed | 614.99 ± 0.1% | 22.50 ± 0.1% | not timed | not timed | 575.46 ± 0.1% | | 1.00 | 0.93 | 25.54 |
| imported/lh3lh3-reb/uri | 17549 | 918.01 ± 0.1% | not timed | not timed | 1070.35 ± 0.3% | 28.05 ± 2.6% | not timed | not timed | 917.47 ± 0.7% | | 1.00 | 0.86 | 32.73 |
| imported/lh3lh3-reb/email | 15057 | 1319.49 ± 0.1% | not timed | not timed | 1169.32 ± 0.2% | 30.88 ± 2.4% | not timed | not timed | 1319.34 ± 0.2% | | 1.00 | 1.13 | 42.73 |
| imported/lh3lh3-reb/date | 668 | 1102.94 ± 0.3% | not timed | not timed | 1040.08 ± 0.3% | 51.30 ± 3.9% | not timed | not timed | 1103.43 ± 0.2% | | 1.00 | 1.06 | 21.50 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 660.18 ± 0.1% | not timed | not timed | 423.22 ± 0.1% | 15.74 ± 1.2% | not timed | not timed | 659.75 ± 0.1% | | 1.00 | 1.56 | 41.94 |
| imported/mariomka/email | 92 | 22915.82 ± 2.2% | not timed | not timed | 28783.65 ± 1.9% | 31.84 ± 0.5% | not timed | not timed | 22869.53 ± 2.3% | | 1.00 | 0.80 | 719.61 |
| imported/mariomka/uri | 5301 | 5271.57 ± 2.1% | not timed | not timed | 5934.06 ± 3.0% | 32.04 ± 0.4% | not timed | not timed | 5245.87 ± 1.5% | | 1.00 | 0.89 | 164.53 |
| imported/mariomka/ip | 5 | 2542.45 ± 7.7% | not timed | not timed | 2901.78 ± 2.5% | 20.57 ± 0.5% | not timed | not timed | 2561.93 ± 2.3% | | 0.99 | 0.88 | 123.61 |
| imported/rsc/no-exponential | 0 | 601.90 ± 0.2% | not timed | not timed | 320.99 ± 0.3% | 23.63 ± 0.4% | not timed | not timed | 602.01 ± 0.1% | | 1.00 | 1.88 | 25.47 |
| imported/rsc/literal | 1 | 2134.60 ± 12.2% | not timed | not timed | 1659.90 ± 0.4% | 208.56 ± 15.4% | not timed | not timed | 2402.03 ± 13.2% | | 0.89 | 1.29 | 10.23 |
| imported/rsc/not-literal | 2 | 875.19 ± 0.1% | not timed | not timed | 733.18 ± 0.2% | 46.44 ± 0.6% | not timed | not timed | 873.12 ± 9.5% | | 1.00 | 1.19 | 18.85 |
| imported/rsc/match-class | 1 | 1729.37 ± 4.1% | not timed | not timed | 1606.69 ± 0.2% | 59.02 ± 14.3% | not timed | not timed | 1728.95 ± 0.6% | | 1.00 | 1.08 | 29.30 |
| imported/rsc/match-class-in-range | 1 | 1723.65 ± 0.2% | not timed | not timed | 2410.21 ± 4.3% | 60.04 ± 0.3% | not timed | not timed | 1722.75 ± 0.3% | | 1.00 | 0.72 | 28.71 |
| imported/rsc/match-class-unicode | 1 | 552.49 ± 0.0% | not timed | not timed | 516.85 ± 0.1% | 72.37 ± 7.9% | not timed | not timed | 553.13 ± 2.3% | | 1.00 | 1.07 | 7.63 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1448.55 ± 0.1% | not timed | not timed | 948.26 ± 0.1% | 229.60 ± 0.4% | not timed | not timed | 1451.38 ± 0.1% | | 1.00 | 1.53 | 6.31 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21764.86 ± 0.2% | not timed | not timed | 14303.14 ± 0.1% | 3444.67 ± 0.7% | not timed | not timed | 21794.31 ± 0.1% | | 1.00 | 1.52 | 6.32 |
| imported/rsc/anchored-literal-short-match | 4 | 718.73 ± 5.1% | not timed | not timed | 486.40 ± 0.1% | 83.80 ± 13.8% | not timed | not timed | 718.38 ± 2.3% | | 1.00 | 1.48 | 8.58 |
| imported/rsc/anchored-literal-long-match | 4 | 10664.85 ± 2.1% | not timed | not timed | 7405.25 ± 0.1% | 1225.93 ± 7.1% | not timed | not timed | 10779.25 ± 1.7% | | 0.99 | 1.44 | 8.70 |
| imported/rsc/one-pass-short | 17 | 415.69 ± 6.7% | not timed | not timed | 216.55 ± 0.0% | 31.37 ± 13.6% | not timed | not timed | 423.36 ± 0.2% | | 0.98 | 1.92 | 13.25 |
| imported/rsc/one-pass-short-not | 17 | 278.67 ± 2.4% | not timed | not timed | 227.32 ± 0.1% | 29.81 ± 10.4% | not timed | not timed | 279.33 ± 1.8% | | 1.00 | 1.23 | 9.35 |
| imported/rsc/one-pass-long-prefix | 26 | 382.25 ± 2.3% | not timed | not timed | 280.89 ± 0.6% | 98.33 ± 10.2% | not timed | not timed | 381.90 ± 8.2% | | 1.00 | 1.36 | 3.89 |
| imported/rsc/one-pass-long-prefix-not | 26 | 383.51 ± 2.5% | not timed | not timed | 281.97 ± 0.9% | 65.26 ± 20.1% | not timed | not timed | 386.69 ± 2.2% | | 0.99 | 1.36 | 5.88 |
| imported/rsc/long-needle1 | 31 | 21911.11 ± 0.2% | not timed | not timed | 20130.31 ± 0.1% | 3.75 ± 0.2% | not timed | not timed | 21903.08 ± 0.2% | | 1.00 | 1.09 | 5840.96 |
| imported/rsc/long-needle2 | 31 | 22063.76 ± 0.4% | not timed | not timed | 216.10 ± 0.1% | 3.75 ± 0.1% | not timed | not timed | 22061.92 ± 0.2% | | 1.00 | 102.10 | 5889.78 |
| imported/rsc/easy0-32 | 26 | 1366.29 ± 1.8% | not timed | not timed | 1559.50 ± 1.5% | 145.42 ± 15.9% | not timed | not timed | 1365.05 ± 0.1% | | 1.00 | 0.88 | 9.40 |
| imported/rsc/easy0-1k | 26 | 12814.63 ± 2.0% | not timed | not timed | 12593.39 ± 0.7% | 2309.52 ± 15.9% | not timed | not timed | 12799.53 ± 1.5% | | 1.00 | 1.02 | 5.55 |
| imported/rsc/easy0-32k | 26 | 22701.62 ± 2.0% | not timed | not timed | 20398.93 ± 0.0% | 18695.39 ± 24.9% | not timed | not timed | 22703.77 ± 0.0% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21550.10 ± 3.1% | not timed | not timed | 19745.12 ± 1.8% | 36254.38 ± 4.4% | not timed | not timed | 21416.48 ± 0.9% | | 1.01 | 1.09 | 0.59 |
| imported/rsc/easy1-32 | 19 | 798.65 ± 2.7% | not timed | not timed | 642.27 ± 0.2% | 125.92 ± 15.8% | not timed | not timed | 795.57 ± 2.7% | | 1.00 | 1.24 | 6.34 |
| imported/rsc/easy1-1k | 19 | 16398.16 ± 2.4% | not timed | not timed | 13091.10 ± 0.2% | 2479.20 ± 16.2% | not timed | not timed | 16318.82 ± 0.2% | | 1.00 | 1.25 | 6.61 |
| imported/rsc/easy1-32k | 19 | 513759.16 ± 0.1% | not timed | not timed | 415307.25 ± 0.3% | 20626.37 ± 0.2% | not timed | not timed | 513224.49 ± 0.5% | | 1.00 | 1.24 | 24.91 |
| imported/rsc/easy1-1mb | 19 | 16475417.31 ± 0.1% | not timed | not timed | 13176286.37 ± 0.2% | 39671.29 ± 3.6% | not timed | not timed | 16382478.93 ± 0.3% | | 1.01 | 1.25 | 415.30 |
| imported/rsc/medium-32 | 27 | 774.18 ± 2.5% | not timed | not timed | 629.54 ± 0.3% | 70.20 ± 11.4% | not timed | not timed | 773.12 ± 0.2% | | 1.00 | 1.23 | 11.03 |
| imported/rsc/medium-1k | 27 | 13784.63 ± 0.4% | not timed | not timed | 11351.03 ± 0.6% | 72.16 ± 0.1% | not timed | not timed | 13827.89 ± 0.3% | | 1.00 | 1.21 | 191.03 |
| imported/rsc/medium-32k | 27 | 429372.11 ± 0.2% | not timed | not timed | 352268.44 ± 0.2% | 48.86 ± 0.1% | not timed | not timed | 428889.01 ± 0.2% | | 1.00 | 1.22 | 8788.49 |
| imported/rsc/medium-1mb | 27 | 13740286.32 ± 0.7% | not timed | not timed | 11345774.56 ± 0.3% | 48.64 ± 0.5% | not timed | not timed | 13798756.23 ± 0.5% | | 1.00 | 1.21 | 282485.64 |
| imported/rsc/hard-32 | 58 | 417.81 ± 0.2% | not timed | not timed | 365.88 ± 0.1% | 49.74 ± 12.1% | not timed | not timed | 420.32 ± 0.2% | | 0.99 | 1.14 | 8.40 |
| imported/rsc/hard-1k | 27 | 13472.29 ± 0.5% | not timed | not timed | 11697.95 ± 0.1% | 40.72 ± 0.1% | not timed | not timed | 13448.84 ± 0.4% | | 1.00 | 1.15 | 330.83 |
| imported/rsc/hard-32k | 27 | 420393.23 ± 0.2% | not timed | not timed | 362111.14 ± 0.2% | 29.37 ± 0.1% | not timed | not timed | 420088.81 ± 0.2% | | 1.00 | 1.16 | 14312.16 |
| imported/rsc/hard-1mb | 51 | 8339912.71 ± 0.6% | not timed | not timed | 7260134.17 ± 0.2% | 29.42 ± 0.1% | not timed | not timed | 8371622.31 ± 0.3% | | 1.00 | 1.15 | 283437.22 |
| imported/rsc/reallyhard0-32 | 58 | 267.50 ± 2.5% | not timed | not timed | 223.64 ± 0.1% | 49.71 ± 7.1% | not timed | not timed | 267.31 ± 0.2% | | 1.00 | 1.20 | 5.38 |
| imported/rsc/reallyhard0-1k | 27 | 582.64 ± 0.2% | not timed | not timed | 583.01 ± 0.3% | 40.79 ± 0.1% | not timed | not timed | 580.72 ± 0.5% | | 1.00 | 1.00 | 14.28 |
| imported/rsc/reallyhard0-32k | 27 | 602.07 ± 0.5% | not timed | not timed | 613.84 ± 0.1% | 29.08 ± 0.1% | not timed | not timed | 599.99 ± 0.5% | | 1.00 | 0.98 | 20.70 |
| imported/rsc/reallyhard0-1mb | 51 | 570.30 ± 0.9% | not timed | not timed | 616.78 ± 0.1% | 29.39 ± 0.1% | not timed | not timed | 571.21 ± 0.7% | | 1.00 | 0.92 | 19.40 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.92 ± 2.0% | not timed | not timed | 197.13 ± 0.1% | 60.52 ± 7.6% | not timed | not timed | 291.52 ± 8.1% | | 1.00 | 1.48 | 4.82 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6925.36 ± 0.1% | not timed | not timed | 5903.29 ± 0.1% | 33.99 ± 0.2% | not timed | not timed | 6928.72 ± 0.1% | | 1.00 | 1.17 | 203.75 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21800.29 ± 0.0% | not timed | not timed | 19140.75 ± 0.1% | 25.11 ± 0.2% | not timed | not timed | 21806.89 ± 0.1% | | 1.00 | 1.14 | 868.04 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21937.23 ± 0.4% | not timed | not timed | 20129.72 ± 0.8% | 25.20 ± 0.3% | not timed | not timed | 21956.56 ± 0.8% | | 1.00 | 1.09 | 870.36 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 286.56 ± 2.0% | not timed | not timed | 213.69 ± 0.3% | 60.87 ± 13.4% | not timed | not timed | 286.18 ± 3.4% | | 1.00 | 1.34 | 4.71 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5891.31 ± 0.1% | not timed | not timed | 6188.21 ± 0.1% | 34.45 ± 0.9% | not timed | not timed | 5892.94 ± 0.0% | | 1.00 | 0.95 | 171.00 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21081.18 ± 0.5% | not timed | not timed | 19212.60 ± 0.1% | 24.65 ± 2.7% | not timed | not timed | 21087.83 ± 0.4% | | 1.00 | 1.10 | 855.22 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21350.83 ± 1.4% | not timed | not timed | 19556.40 ± 1.3% | 24.35 ± 0.8% | not timed | not timed | 21406.88 ± 0.9% | | 1.00 | 1.09 | 876.83 |
| imported/sherlock/name-sherlock | 776 | 19875.11 ± 2.3% | not timed | not timed | 18809.35 ± 0.3% | 8711.72 ± 21.1% | not timed | not timed | 19942.23 ± 2.6% | | 1.00 | 1.06 | 2.28 |
| imported/sherlock/name-holmes | 2766 | 14601.89 ± 2.1% | not timed | not timed | 15705.01 ± 0.3% | 3123.33 ± 9.9% | not timed | not timed | 14780.37 ± 5.7% | | 0.99 | 0.93 | 4.68 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19884.33 ± 1.7% | not timed | not timed | 18747.76 ± 0.2% | 8096.10 ± 15.5% | not timed | not timed | 19929.00 ± 0.4% | | 1.00 | 1.06 | 2.46 |
| imported/sherlock/name-sherlock-casei | 816 | 15509.88 ± 0.3% | not timed | not timed | 4018.57 ± 0.2% | 32.50 ± 0.2% | not timed | not timed | 15501.81 ± 0.2% | | 1.00 | 3.86 | 477.20 |
| imported/sherlock/name-holmes-casei | 2802 | 9345.26 ± 4.2% | not timed | not timed | 3322.70 ± 0.1% | 37.40 ± 0.4% | not timed | not timed | 9372.61 ± 1.6% | | 1.00 | 2.81 | 249.87 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12270.71 ± 0.5% | not timed | not timed | 3949.05 ± 0.1% | 32.46 ± 0.4% | not timed | not timed | 12277.00 ± 0.1% | | 1.00 | 3.11 | 377.98 |
| imported/sherlock/name-whitespace | 1461 | 15416.68 ± 7.8% | not timed | not timed | 14725.30 ± 0.2% | 7244.44 ± 22.2% | not timed | not timed | 15438.17 ± 1.6% | | 1.00 | 1.05 | 2.13 |
| imported/sherlock/name-alt1 | 1142 | 11612.00 ± 0.3% | not timed | not timed | 16646.74 ± 1.1% | 4124.49 ± 18.7% | not timed | not timed | 11606.02 ± 2.7% | | 1.00 | 0.70 | 2.82 |
| imported/sherlock/name-alt2 | 3542 | 8872.60 ± 0.3% | not timed | not timed | 3828.04 ± 0.2% | 31.33 ± 0.2% | not timed | not timed | 8879.62 ± 0.3% | | 1.00 | 2.32 | 283.22 |
| imported/sherlock/name-alt3 | 4507 | 5469.52 ± 0.4% | not timed | not timed | 3632.19 ± 0.1% | 9.96 ± 0.3% | not timed | not timed | 5471.81 ± 0.2% | | 1.00 | 1.51 | 549.18 |
| imported/sherlock/name-alt3-casei | 4593 | 1520.75 ± 2.0% | not timed | not timed | 286.26 ± 0.1% | 6.43 ± 0.2% | not timed | not timed | 1521.63 ± 0.5% | | 1.00 | 5.31 | 236.42 |
| imported/sherlock/name-alt4 | 3686 | 6392.78 ± 0.2% | not timed | not timed | 3790.06 ± 0.1% | 31.26 ± 0.2% | not timed | not timed | 6393.36 ± 0.2% | | 1.00 | 1.69 | 204.50 |
| imported/sherlock/name-alt4-casei | 4254 | 2754.64 ± 1.8% | not timed | not timed | 2586.78 ± 0.2% | 19.82 ± 0.3% | not timed | not timed | 2763.17 ± 1.1% | | 1.00 | 1.06 | 138.97 |
| imported/sherlock/name-alt5 | 4028 | 6345.52 ± 0.2% | not timed | not timed | 3743.83 ± 0.2% | 21.89 ± 0.1% | not timed | not timed | 6347.13 ± 0.2% | | 1.00 | 1.69 | 289.88 |
| imported/sherlock/name-alt5-casei | 4104 | 3423.63 ± 1.5% | not timed | not timed | 2231.33 ± 0.2% | 14.33 ± 0.1% | not timed | not timed | 3427.95 ± 0.9% | | 1.00 | 1.53 | 238.85 |
| imported/sherlock/no-match-uncommon | 0 | 21962.74 ± 0.3% | not timed | not timed | 19879.96 ± 0.4% | 37666.86 ± 0.6% | not timed | not timed | 21997.56 ± 0.1% | | 1.00 | 1.10 | 0.58 |
| imported/sherlock/no-match-common | 0 | 19817.37 ± 0.2% | not timed | not timed | 19862.03 ± 0.2% | 1284.02 ± 0.8% | not timed | not timed | 19809.43 ± 0.3% | | 1.00 | 1.00 | 15.43 |
| imported/sherlock/no-match-really-common | 0 | 15355.38 ± 0.4% | not timed | not timed | 18897.34 ± 1.4% | 1275.48 ± 0.5% | not timed | not timed | 15361.59 ± 0.3% | | 1.00 | 0.81 | 12.04 |
| imported/sherlock/the-lower | 21654 | 2216.66 ± 0.7% | not timed | not timed | 2337.76 ± 0.7% | 238.28 ± 15.4% | not timed | not timed | 2223.98 ± 1.3% | | 1.00 | 0.95 | 9.30 |
| imported/sherlock/the-upper | 2223 | 11969.53 ± 9.6% | not timed | not timed | 13577.09 ± 0.9% | 2609.89 ± 23.2% | not timed | not timed | 12304.02 ± 2.5% | | 0.97 | 0.88 | 4.59 |
| imported/sherlock/the-casei | 23961 | 1939.62 ± 0.3% | not timed | not timed | 1322.76 ± 0.3% | 34.77 ± 0.4% | not timed | not timed | 1940.30 ± 0.2% | | 1.00 | 1.47 | 55.78 |
| imported/sherlock/everything-greedy | 581881 | 280.41 ± 0.1% | not timed | not timed | 166.26 ± 0.1% | 28.52 ± 24.3% | not timed | not timed | 278.80 ± 0.9% | | 1.01 | 1.69 | 9.83 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.64 ± 0.1% | not timed | not timed | 213.53 ± 0.2% | 32.89 ± 0.1% | not timed | not timed | 492.61 ± 0.1% | | 1.00 | 2.30 | 14.95 |
| imported/sherlock/letters | 447175 | 60.65 ± 1.3% | not timed | not timed | 33.04 ± 0.3% | 6.40 ± 16.5% | not timed | not timed | 60.57 ± 0.5% | | 1.00 | 1.84 | 9.48 |
| imported/sherlock/letters-upper | 14180 | 447.67 ± 1.1% | not timed | not timed | 365.09 ± 0.1% | 29.69 ± 26.4% | not timed | not timed | 447.99 ± 0.2% | | 1.00 | 1.23 | 15.08 |
| imported/sherlock/letters-lower | 432995 | 61.84 ± 1.1% | not timed | not timed | 33.83 ± 0.1% | 5.64 ± 17.0% | not timed | not timed | 61.87 ± 2.0% | | 1.00 | 1.83 | 10.96 |
| imported/sherlock/words | 447639 | 110.96 ± 2.9% | not timed | not timed | 81.98 ± 0.2% | 13.92 ± 3.0% | not timed | not timed | 111.76 ± 0.7% | | 0.99 | 1.35 | 7.97 |
| imported/sherlock/before-holmes | 4073 | 10257.71 ± 0.4% | not timed | not timed | 8507.03 ± 0.2% | 24.09 ± 0.5% | not timed | not timed | 10267.98 ± 0.4% | | 1.00 | 1.21 | 425.72 |
| imported/sherlock/before-after-holmes | 2593 | 9650.92 ± 0.7% | not timed | not timed | 9603.94 ± 0.4% | 23.70 ± 1.4% | not timed | not timed | 9642.99 ± 0.5% | | 1.00 | 1.00 | 407.16 |
| imported/sherlock/holmes-cochar-watson | 150 | 5241.37 ± 0.3% | not timed | not timed | 3431.25 ± 0.1% | 31.00 ± 0.4% | not timed | not timed | 5232.63 ± 0.4% | | 1.00 | 1.53 | 169.07 |
| imported/sherlock/holmes-coword-watson | 14309 | 1193.18 ± 0.2% | not timed | not timed | 1124.73 ± 0.2% | 6.79 ± 0.4% | not timed | not timed | 1191.63 ± 0.3% | | 1.00 | 1.06 | 175.73 |
| imported/sherlock/quotes | 14437 | 1468.74 ± 0.2% | not timed | not timed | 1755.33 ± 1.0% | 35.09 ± 0.2% | not timed | not timed | 1473.24 ± 0.2% | | 1.00 | 0.84 | 41.86 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17542.20 ± 0.2% | not timed | not timed | 16242.96 ± 0.2% | 36.77 ± 0.2% | not timed | not timed | 17528.46 ± 0.1% | | 1.00 | 1.08 | 477.10 |
| imported/sherlock/word-ending-n | 35297 | 479.97 ± 1.0% | not timed | not timed | 409.38 ± 0.1% | 23.69 ± 15.8% | not timed | not timed | 480.03 ± 0.2% | | 1.00 | 1.17 | 20.26 |
| imported/sherlock/repeated-class-negation | 2130 | 12485.61 ± 0.4% | not timed | not timed | 10904.60 ± 0.4% | 11.56 ± 0.3% | not timed | not timed | 12511.06 ± 0.4% | | 1.00 | 1.14 | 1079.71 |
| imported/sherlock/ing-suffix | 20547 | 561.25 ± 0.3% | not timed | not timed | 516.59 ± 0.1% | 28.83 ± 0.6% | not timed | not timed | 561.47 ± 0.2% | | 1.00 | 1.09 | 19.47 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1648.57 ± 0.3% | not timed | not timed | 2090.57 ± 0.4% | 20.52 ± 0.1% | not timed | not timed | 1642.19 ± 0.4% | | 1.00 | 0.79 | 80.34 |
| opt/accelerate/whole-line | 239963 | 457.79 ± 0.4% | not timed | not timed | 373.04 ± 0.4% | 91.29 ± 16.7% | not timed | not timed | 456.20 ± 0.1% | | 1.00 | 1.23 | 5.01 |
| opt/accelerate/non-dna | 16745 | 419.26 ± 0.7% | not timed | not timed | 402.42 ± 0.1% | 29.15 ± 45.6% | not timed | not timed | 419.46 ± 0.8% | | 1.00 | 1.04 | 14.38 |
| opt/backtrack/words-english | 40536 | 134.17 ± 1.7% | not timed | not timed | 97.56 ± 0.1% | 19.64 ± 7.0% | not timed | not timed | 134.16 ± 2.3% | | 1.00 | 1.38 | 6.83 |
| opt/fixed-length/too-small-ascii | 0 | 1315.86 ± 0.7% | not timed | not timed | 702.56 ± 0.8% | 79.86 ± 0.5% | not timed | not timed | 1321.03 ± 0.8% | | 1.00 | 1.87 | 16.48 |
| opt/fixed-length/too-big-ascii | 0 | 10467.28 ± 0.2% | not timed | not timed | 5751.85 ± 0.4% | 126.24 ± 0.1% | not timed | not timed | 10545.47 ± 0.5% | | 0.99 | 1.82 | 82.92 |
| opt/fixed-length/go33484-1 | 0 | 2032697.01 ± 1.0% | not timed | not timed | 1119980.53 ± 0.3% | 61744.31 ± 0.4% | not timed | not timed | 2019783.24 ± 1.1% | | 1.01 | 1.81 | 32.92 |
| opt/fixed-length/go33484-2 | 0 | 2044212.22 ± 0.1% | not timed | not timed | 1119214.16 ± 0.1% | 32517.04 ± 0.5% | not timed | not timed | 2031666.67 ± 0.3% | | 1.01 | 1.83 | 62.87 |
| opt/fixed-length/go33484-3 | 0 | 204366.17 ± 0.9% | not timed | not timed | 111367.44 ± 0.2% | 764.34 ± 0.3% | not timed | not timed | 203269.81 ± 0.7% | | 1.01 | 1.84 | 267.38 |
| opt/literal-alt/one-pattern | 1 | 559.57 ± 1.5% | not timed | not timed | 541.97 ± 0.1% | 0.40 ± 0.1% | not timed | not timed | 560.41 ± 1.8% | | 1.00 | 1.03 | 1401.12 |
| opt/onepass/fn-predicate | 916 | 380.48 ± 0.7% | not timed | not timed | 343.13 ± 0.1% | 199.77 ± 14.1% | not timed | not timed | 382.11 ± 0.2% | | 1.00 | 1.11 | 1.90 |
| opt/onepass/first-three-words-english | 35128 | 181.68 ± 8.7% | not timed | not timed | 200.77 ± 0.1% | 80.09 ± 12.4% | not timed | not timed | 184.35 ± 1.7% | | 0.99 | 0.90 | 2.27 |
| opt/prefilter/literal-english | 1 | 19324.61 ± 0.5% | not timed | not timed | 19371.59 ± 0.4% | 17277.14 ± 0.3% | not timed | not timed | 19355.69 ± 0.3% | | 1.00 | 1.00 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13378.32 ± 0.3% | not timed | not timed | 4315.80 ± 0.1% | 32.64 ± 0.2% | not timed | not timed | 13388.85 ± 0.2% | | 1.00 | 3.10 | 409.83 |
| opt/prefilter/literal-russian | 1 | 21475.07 ± 0.4% | not timed | not timed | 19982.58 ± 0.3% | 3323.64 ± 0.2% | not timed | not timed | 21484.11 ± 0.2% | | 1.00 | 1.07 | 6.46 |
| opt/prefilter/literal-casei-russian | 1 | 8592.40 ± 0.2% | not timed | not timed | 3893.10 ± 0.2% | 30.79 ± 0.3% | not timed | not timed | 8592.65 ± 0.5% | | 1.00 | 2.21 | 279.05 |
| opt/prefilter/rust-functions | 948 | 6738.65 ± 1.3% | not timed | not timed | 8939.28 ± 1.0% | 1864.00 ± 0.6% | not timed | not timed | 6756.90 ± 1.6% | | 1.00 | 0.75 | 3.62 |
| opt/reverse-anchored/word-end | 1 | 29318021.28 ± 0.1% | not timed | not timed | 21573602.10 ± 0.4% | 50.37 ± 0.1% | not timed | not timed | 29335817.69 ± 0.1% | | 1.00 | 1.36 | 582091.05 |
| opt/reverse-inner/holmes | 2593 | 9666.53 ± 0.9% | not timed | not timed | 9581.04 ± 0.2% | 23.77 ± 1.2% | not timed | not timed | 9649.69 ± 0.6% | | 1.00 | 1.01 | 406.63 |
| opt/reverse-inner/email | 47 | 35537.70 ± 1.3% | not timed | not timed | 44363.38 ± 0.7% | 32.30 ± 0.5% | not timed | not timed | 35332.73 ± 2.6% | | 1.01 | 0.80 | 1100.21 |
| opt/reverse-inner/factored-prefix | 3542 | 594.34 ± 0.2% | not timed | not timed | 594.84 ± 0.1% | 12.56 ± 0.3% | not timed | not timed | 592.15 ± 0.3% | | 1.00 | 1.00 | 47.31 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20610.07 ± 0.2% | not timed | not timed | 612.07 ± 0.4% | 74.73 ± 0.1% | not timed | not timed | 20612.69 ± 0.1% | | 1.00 | 33.67 | 275.79 |
| opt/reverse-inner/no-quadratic-forward | 0 | 672.72 ± 4.6% | not timed | not timed | 288.32 ± 0.2% | 24.85 ± 0.1% | not timed | not timed | 675.76 ± 4.5% | | 1.00 | 2.33 | 27.08 |
| opt/reverse-suffix/holmes | 4073 | 10255.90 ± 0.7% | not timed | not timed | 8483.95 ± 0.4% | 23.88 ± 1.9% | not timed | not timed | 10279.30 ± 0.4% | | 1.00 | 1.21 | 429.42 |
| opt/reverse-suffix/no-quadratic | 0 | 20971.00 ± 0.1% | not timed | not timed | 616.08 ± 0.5% | 74.64 ± 0.1% | not timed | not timed | 20982.10 ± 0.2% | | 1.00 | 34.04 | 280.95 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 161.58 ± 11.9% | not timed | not timed | 131.31 ± 0.2% | 13.13 ± 14.5% | not timed | not timed | 161.11 ± 3.4% | | 1.00 | 1.23 | 12.30 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 159.52 ± 4.4% | not timed | not timed | 130.97 ± 0.2% | 13.18 ± 16.5% | not timed | not timed | 161.06 ± 0.3% | | 0.99 | 1.22 | 12.10 |
| reported/i1095-word-repetition/unicode-search | 512 | 203.12 ± 20.3% | not timed | not timed | 0.55 ± 0.4% | 112.91 ± 1.0% | not timed | not timed | 206.13 ± 21.8% | | 0.99 | 370.39 | 1.80 |
| reported/i1095-word-repetition/ascii-search | 256 | 311.09 ± 0.2% | not timed | not timed | 293.67 ± 0.2% | 102.59 ± 7.4% | not timed | not timed | 319.83 ± 3.2% | | 0.97 | 1.06 | 3.03 |
| reported/i13-subset-regex/original-ascii | 4094 | 9560.70 ± 9.7% | not timed | not timed | 4276.63 ± 10.8% | 11.34 ± 0.0% | not timed | not timed | 9904.13 ± 6.9% | | 0.97 | 2.24 | 843.15 |
| reported/i13-subset-regex/original-unicode | 4094 | 9477.32 ± 8.1% | not timed | not timed | 249.49 ± 3.2% | 11.34 ± 0.1% | not timed | not timed | 9781.71 ± 6.0% | | 0.97 | 37.99 | 835.95 |
| reported/i13-subset-regex/big-ascii | 1955 | 9426.51 ± 3.5% | not timed | not timed | 68.19 ± 3.7% | 9.70 ± 0.2% | not timed | not timed | 9287.91 ± 5.9% | | 1.01 | 138.23 | 971.40 |
| reported/i13-subset-regex/big-unicode | 1955 | 9450.29 ± 3.6% | not timed | not timed | 12.21 ± 54.9% | 9.71 ± 0.2% | not timed | not timed | 9481.92 ± 3.5% | | 1.00 | 773.77 | 973.03 |
| reported/i13-subset-regex/huge-ascii | 55 | 9167.40 ± 3.4% | not timed | not timed | 11.03 ± 0.1% | 8.65 ± 0.1% | not timed | not timed | 9265.18 ± 5.3% | | 0.99 | 831.35 | 1059.37 |
| reported/i13-subset-regex/huge-unicode | 55 | 8923.80 ± 6.2% | not timed | not timed | 11.01 ± 0.3% | 8.62 ± 0.1% | not timed | not timed | 9159.83 ± 5.7% | | 0.97 | 810.30 | 1035.42 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.95 ± 0.2% | not timed | not timed | 11.02 ± 0.1% | 8.64 ± 0.9% | not timed | not timed | 5.95 ± 0.1% | | 1.00 | 0.54 | 0.69 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.95 ± 0.1% | not timed | not timed | 10.98 ± 0.3% | 8.65 ± 0.3% | not timed | not timed | 5.94 ± 0.2% | | 1.00 | 0.54 | 0.69 |
| reported/i787-keywords/ascii | 5674 | 483.33 ± 0.2% | not timed | not timed | 104.17 ± 0.2% | 6.66 ± 0.1% | not timed | not timed | 483.73 ± 0.3% | | 1.00 | 4.64 | 72.52 |
| reported/i787-keywords/opt-ascii | 5674 | 483.11 ± 0.3% | not timed | not timed | 277.01 ± 0.2% | 10.30 ± 0.4% | not timed | not timed | 483.30 ± 0.3% | | 1.00 | 1.74 | 46.92 |
| slow/quadratic-regex-1x | 100 | 7.17 ± 0.4% | not timed | not timed | 4.95 ± 0.0% | 0.05 ± 0.3% | not timed | not timed | 7.18 ± 0.6% | | 1.00 | 1.45 | 144.93 |
| slow/quadratic-regex-2x | 199 | 3.45 ± 0.2% | not timed | not timed | 2.75 ± 0.2% | 0.01 ± 0.1% | not timed | not timed | 3.44 ± 0.3% | | 1.00 | 1.25 | 270.31 |
| slow/quadratic-haystack-1x | 100 | 22.66 ± 7.0% | not timed | not timed | 10.05 ± 0.1% | 1.02 ± 12.6% | not timed | not timed | 22.82 ± 2.1% | | 0.99 | 2.26 | 22.31 |
| slow/quadratic-haystack-2x | 200 | 20.17 ± 1.3% | not timed | not timed | 5.55 ± 0.1% | 0.55 ± 0.6% | not timed | not timed | 20.13 ± 7.8% | | 1.00 | 3.64 | 36.99 |
| unicode/codepoints/any-one | 1112064 | 289.39 ± 0.4% | not timed | not timed | 175.92 ± 0.1% | 18.47 ± 2.0% | not timed | not timed | 290.25 ± 0.3% | | 1.00 | 1.65 | 15.67 |
| unicode/codepoints/any-all | 4382592 | 288.92 ± 0.1% | not timed | not timed | 247.25 ± 0.1% | 117.49 ± 0.1% | not timed | not timed | 288.98 ± 0.1% | | 1.00 | 1.17 | 2.46 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.81 ± 1.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 601.79 ± 0.6% | not timed | not timed | 614.82 ± 0.2% | 135.35 ± 0.4% | not timed | not timed | 602.69 ± 0.5% | | 1.00 | 0.98 | 4.45 |
| unicode/overlapping-words/ascii | 6156 | 45.40 ± 0.2% | not timed | not timed | 39.31 ± 0.1% | 3.93 ± 1.1% | not timed | not timed | 45.35 ± 0.2% | | 1.00 | 1.15 | 11.56 |
| unicode/overlapping-words/english | 6156 | 26.60 ± 3.4% | not timed | not timed | 6.14 ± 0.5% | 2.34 ± 0.5% | not timed | not timed | 26.36 ± 3.6% | | 1.01 | 4.33 | 11.39 |
| unicode/overlapping-words/russian | 5710 | 12.98 ± 7.4% | not timed | not timed | 5.32 ± 0.2% | 6.30 ± 9.6% | not timed | not timed | 12.89 ± 0.2% | | 1.01 | 2.44 | 2.06 |
| unicode/word/boundary-any-english | 450561 | 125.87 ± 8.0% | not timed | not timed | 82.79 ± 0.1% | 11.27 ± 21.3% | not timed | not timed | 126.32 ± 0.5% | | 1.00 | 1.52 | 11.17 |
| unicode/word/boundary-long-english | 3466 | 609.19 ± 0.5% | not timed | not timed | 604.68 ± 0.1% | 32.74 ± 0.7% | not timed | not timed | 608.74 ± 0.1% | | 1.00 | 1.01 | 18.61 |
| unicode/word/around-holmes-english | 27 | 17796.23 ± 0.2% | not timed | not timed | 19199.95 ± 0.6% | 22.31 ± 0.5% | not timed | not timed | 17839.01 ± 0.5% | | 1.00 | 0.93 | 797.82 |
| wild/bibleref/long | 874 | 568.74 ± 0.3% | not timed | not timed | 582.77 ± 0.0% | 6.82 ± 0.2% | not timed | not timed | 569.12 ± 0.0% | | 1.00 | 0.98 | 83.42 |
| wild/bibleref/short | 30 | 29.39 ± 2.3% | not timed | not timed | 32.03 ± 0.3% | 14.06 ± 7.0% | not timed | not timed | 29.73 ± 7.5% | | 0.99 | 0.92 | 2.09 |
| wild/bibleref/line | 874 | 397.09 ± 1.4% | not timed | not timed | 222.20 ± 0.4% | 9.24 ± 8.5% | not timed | not timed | 396.75 ± 0.2% | | 1.00 | 1.79 | 42.99 |
| wild/caddy/caddy | 6 | 422.47 ± 3.4% | not timed | not timed | 249.30 ± 0.2% | 68.93 ± 14.2% | not timed | not timed | 422.38 ± 0.8% | | 1.00 | 1.69 | 6.13 |
| wild/dot-star-capture/rust-src-tools | 6 | 1047.47 ± 0.4% | not timed | not timed | 344.10 ± 0.3% | 13.46 ± 0.2% | not timed | not timed | 1055.10 ± 1.2% | | 0.99 | 3.04 | 77.84 |
| wild/ruff/noqa | 84 | 443.99 ± 0.1% | not timed | not timed | 482.70 ± 0.0% | 19.67 ± 1.9% | not timed | not timed | 444.05 ± 0.1% | | 1.00 | 0.92 | 22.57 |
| wild/ruff/unnecessary-coding-comment | 16 | 976.46 ± 0.5% | not timed | not timed | 703.42 ± 0.1% | 136.72 ± 11.0% | not timed | not timed | 971.02 ± 0.3% | | 1.01 | 1.39 | 7.14 |
| wild/ruff/string-quote-prefix | 2972 | 1414.73 ± 0.7% | not timed | not timed | 498.87 ± 0.1% | 315.19 ± 25.3% | not timed | not timed | 1416.44 ± 0.8% | | 1.00 | 2.84 | 4.49 |
| wild/ruff/space-around-operator | 1224378 | 227.29 ± 2.1% | not timed | not timed | 189.38 ± 0.0% | 18.42 ± 1.7% | not timed | not timed | 227.34 ± 2.0% | | 1.00 | 1.20 | 12.34 |
| wild/ruff/shebang | 282 | 1018.39 ± 0.5% | not timed | not timed | 330.20 ± 0.1% | 111.72 ± 9.5% | not timed | not timed | 1019.69 ± 0.4% | | 1.00 | 3.08 | 9.12 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13584.22 ± 0.3% | not timed | not timed | 13792.87 ± 0.4% | 6935.91 ± 0.5% | not timed | not timed | 13586.04 ± 0.6% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12925.36 ± 0.6% | not timed | not timed | 13491.54 ± 0.6% | 6418.80 ± 0.8% | not timed | not timed | 12939.28 ± 0.1% | | 1.00 | 0.96 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12779.59 ± 0.4% | not timed | not timed | 13562.83 ± 0.9% | 6605.02 ± 1.0% | not timed | not timed | 12780.86 ± 0.4% | | 1.00 | 0.94 | 1.93 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9759.75 ± 0.6% | not timed | not timed | 13619.88 ± 0.2% | 6732.02 ± 2.0% | not timed | not timed | 9779.29 ± 0.6% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 459.84 ± 0.7% | not timed | not timed | 65.26 ± 1.3% | 2.21 ± 0.7% | not timed | not timed | 462.12 ± 0.9% | | 1.00 | 7.05 | 208.44 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 1.8% | not timed | not timed | 0.01 ± 1.3% | 0.01 ± 31.0% | not timed | not timed | 0.03 ± 41.5% | | 1.00 | 3.10 | 4.27 |
| dictionary/compile/english-15 | 1 | 0.35 ± 20.3% | not timed | not timed | 0.07 ± 1.4% | 0.10 ± 13.8% | not timed | not timed | 0.35 ± 3.1% | | 1.00 | 5.04 | 3.32 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 2.4% | not timed | not timed | 0.02 ± 2.2% | 34.94 ± 5.2% | not timed | not timed | 0.23 ± 1.7% | | 1.00 | 12.46 | 0.0067 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.36 ± 1.2% | not timed | not timed | 11.69 ± 0.2% | 59.51 ± 21.7% | not timed | not timed | 47.61 ± 2.2% | | 0.99 | 4.05 | 0.80 |
| reported/i787-keywords/compile | 1 | 35.16 ± 5.0% | not timed | not timed | 2.15 ± 0.5% | 16.82 ± 33.6% | not timed | not timed | 35.26 ± 2.6% | | 1.00 | 16.39 | 2.09 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 394.58 ± 6.9% | not timed | not timed | 118.92 ± 0.1% | 563.35 ± 23.8% | not timed | not timed | 413.82 ± 6.1% | | 0.95 | 3.32 | 0.70 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 48.28 ± 1.9% | not timed | not timed | 4.11 ± 0.7% | 43.53 ± 6.1% | not timed | not timed | 48.87 ± 3.2% | | 0.99 | 11.75 | 1.11 |
| unicode/compile/one-letter | 53 | 6.50 ± 12.0% | not timed | not timed | 4.58 ± 0.6% | 64.08 ± 10.1% | not timed | not timed | 6.62 ± 1.2% | | 0.98 | 1.42 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.05 ± 16.2% | not timed | not timed | 0.10 ± 1.9% | 65.19 ± 5.2% | not timed | not timed | 1.06 ± 13.0% | | 0.99 | 10.58 | 0.0161 |
| unicode/compile/fifty-letters-ascii | 1 | 238.03 ± 4.3% | not timed | not timed | 52.75 ± 0.2% | 177.86 ± 15.1% | not timed | not timed | 242.50 ± 4.0% | | 0.98 | 4.51 | 1.34 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 369.38 ± 2.1% | not timed | not timed | 47.12 ± 0.4% | 654.32 ± 15.1% | not timed | not timed | 370.01 ± 22.3% | | 1.00 | 7.84 | 0.56 |
| unicode/compile/match-every-line-ascii | 4 | 667.24 ± 3.6% | not timed | not timed | 144.66 ± 0.2% | 647.78 ± 22.7% | not timed | not timed | 670.53 ± 14.8% | | 1.00 | 4.61 | 1.03 |
| unicode/compile/negated-class-matches-codepoint | 1 | 325.35 ± 8.2% | not timed | not timed | 51.41 ± 0.3% | 1089.02 ± 25.9% | not timed | not timed | 329.49 ± 7.6% | | 0.99 | 6.33 | 0.30 |
| wild/bibleref/compile | 3 | 5.73 ± 21.7% | not timed | not timed | 1.95 ± 0.5% | 30.96 ± 15.8% | not timed | not timed | 5.92 ± 21.8% | | 0.97 | 2.94 | 0.18 |
| wild/url/compile | 1 | 0.53 ± 15.0% | not timed | not timed | 0.14 ± 1.0% | 0.45 ± 31.3% | not timed | not timed | 0.54 ± 16.4% | | 0.99 | 3.66 | 1.17 |

