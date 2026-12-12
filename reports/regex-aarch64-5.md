# bench-regex

| Field | Value |
|---|---|
| Commit | 793beb4 |
| Version | v0.10.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261207.209.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/48990963291 |
| Date | 2026-12-12 |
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
| literal: a word | 217 | 18956.21 ± 0.9% | 10644.09 ± 0.6% | 28.82 ± 0.2% | 17792.56 ± 2.7% | 9091.29 ± 9.3% | 17.23 ± 0.4% | 86.15 ± 0.2% | 18957.58 ± 2.3% | 1.78 | 1.00 | 1.07 | 2.09 |
| literal: a word that is not there | 0 | 21092.73 ± 1.9% | 9735.59 ± 0.4% | 28.75 ± 0.8% | 18985.56 ± 1.1% | 26906.72 ± 5.6% | 17.01 ± 0.1% | 81.75 ± 0.4% | 20728.77 ± 3.1% | 2.17 | 1.02 | 1.11 | 0.78 |
| literal: one of four words | 661 | 6429.78 ± 0.4% | 1779.95 ± 0.3% | 15.52 ± 0.2% | 3936.29 ± 0.2% | 21.89 ± 0.1% | 5.45 ± 0.1% | 6.64 ± 0.4% | 6437.03 ± 0.5% | 3.61 | 1.00 | 1.63 | 293.68 |
| literal: a word in any case | 217 | 14137.86 ± 0.6% | 1905.58 ± 0.6% | 21.64 ± 0.3% | 3964.43 ± 0.1% | 38.03 ± 0.2% | refused | differs | 14177.70 ± 0.8% | 7.42 | 1.00 | 3.57 | 371.72 |
| literal: an href attribute | 33 | 15863.80 ± 1.5% | 610.95 ± 0.6% | 26.74 ± 0.5% | 17182.45 ± 0.6% | 2259.27 ± 1.1% | 13.12 ± 0.6% | 75.47 ± 0.1% | 15804.77 ± 1.0% | 25.97 | 1.00 | 0.92 | 7.02 |
| literal: a word, second text | 123 | 19701.90 ± 3.5% | 4529.97 ± 0.6% | 28.23 ± 0.4% | 18243.54 ± 2.2% | 7658.67 ± 4.8% | 20.08 ± 0.4% | 69.51 ± 0.3% | 19798.95 ± 2.6% | 4.35 | 1.00 | 1.08 | 2.57 |
| class: two capitalized words | 1331 | 1150.16 ± 0.4% | 601.01 ± 0.6% | 26.83 ± 0.4% | 585.17 ± 0.1% | 40.59 ± 2.8% | 14.64 ± 0.5% | 68.55 ± 0.3% | 1152.72 ± 0.3% | 1.91 | 1.00 | 1.97 | 28.34 |
| class: a word that ends in ing | 3399 | 575.27 ± 0.2% | 575.41 ± 0.3% | 18.48 ± 1.0% | 547.87 ± 0.1% | 29.61 ± 10.2% | 8.19 ± 0.1% | 18.24 ± 0.3% | 575.47 ± 0.5% | 1.00 | 1.00 | 1.05 | 19.43 |
| class: a word in capitals | 2332 | 1528.17 ± 0.3% | 604.74 ± 0.5% | 28.24 ± 0.2% | 572.58 ± 0.2% | 43.55 ± 3.3% | 17.16 ± 0.4% | 83.36 ± 0.4% | 1529.34 ± 0.3% | 2.53 | 1.00 | 2.67 | 35.09 |
| class: a number | 8288 | 2586.60 ± 0.5% | 849.81 ± 0.1% | 27.91 ± 0.6% | 1726.80 ± 0.1% | 40.96 ± 16.0% | 0.54 ± 0.7% | 56.89 ± 0.5% | 2595.82 ± 0.3% | 3.04 | 1.00 | 1.50 | 63.16 |
| class: two capitalized words, second text | 5359 | 522.10 ± 0.2% | 527.96 ± 0.2% | 24.35 ± 0.1% | 485.26 ± 0.1% | 35.00 ± 10.3% | 17.01 ± 0.3% | 63.79 ± 0.2% | 519.81 ± 0.1% | 0.99 | 1.00 | 1.08 | 14.92 |
| other: a word between two words | 6104 | 775.05 ± 0.1% | 599.95 ± 0.5% | 24.38 ± 0.2% | 733.17 ± 0.2% | 109.92 ± 8.7% | 11.19 ± 0.1% | 69.57 ± 0.2% | 784.44 ± 0.3% | 1.29 | 0.99 | 1.06 | 7.05 |
| other: a number before a unit, second text | 1481 | 6166.25 ± 1.0% | 1129.82 ± 0.2% | 27.12 ± 0.3% | 5661.98 ± 0.8% | 40.73 ± 15.0% | 18.14 ± 0.3% | 66.91 ± 0.2% | 6148.13 ± 0.7% | 5.46 | 1.00 | 1.09 | 151.39 |
| other: a heading's start tag | 110 | 14280.78 ± 2.2% | 745.02 ± 0.1% | 27.92 ± 0.2% | 1711.87 ± 0.5% | 1583.26 ± 0.6% | 16.10 ± 0.3% | 88.55 ± 0.2% | 14068.66 ± 0.9% | 19.17 | 1.02 | 8.34 | 9.02 |
| other: a whole word | 217 | 15928.92 ± 0.6% | 600.97 ± 0.9% | 28.86 ± 0.3% | 14242.34 ± 0.5% | 49.37 ± 0.3% | 13.20 ± 0.3% | 55.92 ± 0.3% | 15981.87 ± 1.4% | 26.51 | 1.00 | 1.12 | 322.64 |
| other: a line's first word, second text | 3716 | 2579.55 ± 0.5% | 591.84 ± 0.2% | 30.33 ± 0.2% | 1719.85 ± 0.1% | 62.44 ± 5.7% | refused | refused | 2587.22 ± 0.4% | 4.36 | 1.00 | 1.50 | 41.31 |
| other: fourteen octets before an x | 87 | 21703.88 ± 1.5% | 224.30 ± 0.3% | 7.54 ± 0.1% | 3851.91 ± 1.6% | 10.64 ± 0.1% | differs | 17.64 ± 0.3% | 21336.46 ± 7.0% | 96.76 | 1.02 | 5.63 | 2039.91 |
| other: a Greek word | 21815 | 530.39 ± 0.4% | 423.45 ± 0.3% | 38.65 ± 0.1% | 286.54 ± 0.3% | 44.51 ± 8.3% | differs | refused | 531.91 ± 0.5% | 1.25 | 1.00 | 1.85 | 11.92 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.66 ± 0.3% | 29.65 ± 0.3% | 1.00 ± 0.3% | 19.85 ± 0.3% | 2.76 ± 0.4% | differs | 4.01 ± 0.3% | 29.65 ± 0.2% | 1.00 | 1.00 | 1.49 | 10.75 |
| a UUID | 32895 | 24.46 ± 0.2% | 24.33 ± 0.1% | 0.83 ± 0.3% | 15.15 ± 0.5% | 3.10 ± 0.2% | 0.73 ± 0.6% | 3.63 ± 0.6% | 24.33 ± 0.1% | 1.01 | 1.01 | 1.61 | 7.90 |
| an IPv4 address | 33176 | 39.07 ± 0.6% | 39.00 ± 0.5% | 2.27 ± 0.1% | 29.23 ± 0.5% | 6.66 ± 0.1% | differs | 4.14 ± 0.1% | 39.03 ± 0.5% | 1.00 | 1.00 | 1.34 | 5.87 |
| a date and time | 32954 | 34.40 ± 0.4% | 34.21 ± 0.1% | 1.59 ± 0.3% | 21.57 ± 0.8% | 7.05 ± 0.3% | 1.25 ± 0.2% | 7.13 ± 0.1% | 34.22 ± 0.1% | 1.01 | 1.01 | 1.60 | 4.88 |
| a field path | 32606 | 33.00 ± 0.3% | 33.03 ± 0.2% | 1.14 ± 0.3% | 23.33 ± 0.5% | 3.47 ± 1.6% | differs | 2.90 ± 0.4% | 33.03 ± 0.2% | 1.00 | 1.00 | 1.41 | 9.51 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.07 ± 0.2% | 11.03 ± 0.2% | 11.06 ± 0.3% | 11.67 ± 0.5% | 4.99 ± 2.0% | 0.94 ± 0.3% | none | 11.04 ± 0.2% | 1.00 | 1.00 | 0.95 | 2.22 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 229.64 ± 0.1% | 229.46 ± 0.1% | 271.91 ± 0.1% | 86.83 ± 0.7% | 224.29 ± 0.5% | 480.49 ± 0.4% | 3783.08 ± 1.3% | 229.67 ± 0.1% | 1.00 | 1.00 | 2.64 | 1.02 |
| a UUID | 62 | 158.77 ± 0.1% | 158.54 ± 0.4% | 177.65 ± 0.2% | 45.89 ± 0.7% | 100.13 ± 0.7% | 188.15 ± 1.9% | 4524.91 ± 0.4% | 158.66 ± 0.3% | 1.00 | 1.00 | 3.46 | 1.59 |
| an IPv4 address | 29 | 415.88 ± 0.6% | 415.80 ± 0.6% | 577.75 ± 0.8% | 78.71 ± 1.7% | 132.99 ± 0.7% | 309.81 ± 2.2% | 7684.50 ± 0.2% | 415.91 ± 0.6% | 1.00 | 1.00 | 5.28 | 3.13 |
| a date and time | 56 | 284.63 ± 0.3% | 284.65 ± 0.3% | 350.29 ± 0.4% | 73.88 ± 0.3% | 138.00 ± 1.3% | 329.47 ± 0.7% | 4965.30 ± 0.4% | 284.83 ± 0.1% | 1.00 | 1.00 | 3.85 | 2.06 |
| a field path | 39 | 234.70 ± 0.3% | 234.77 ± 0.4% | 278.88 ± 0.2% | 80.15 ± 0.9% | 208.06 ± 0.7% | 507.59 ± 3.9% | 4854.86 ± 0.7% | 234.77 ± 0.3% | 1.00 | 1.00 | 2.93 | 1.13 |
| literal: a word | 7 | 571.19 ± 0.6% | 614.54 ± 0.5% | 1044.96 ± 0.1% | 493.55 ± 0.4% | 641.13 ± 3.0% | 953.49 ± 0.6% | 30971.36 ± 0.1% | 570.65 ± 0.5% | 0.93 | 1.00 | 1.16 | 0.89 |
| literal: a word that is not there | 8 | 541.36 ± 0.5% | 583.09 ± 0.5% | 971.67 ± 0.5% | 454.73 ± 0.2% | 611.40 ± 1.4% | 901.16 ± 0.3% | 29269.75 ± 0.2% | 542.04 ± 0.4% | 0.93 | 1.00 | 1.19 | 0.89 |
| literal: one of four words | 26 | 232.85 ± 0.7% | 353.38 ± 0.5% | 462.63 ± 0.5% | 50.62 ± 0.8% | 245.78 ± 2.5% | 368.36 ± 0.2% | 15694.50 ± 0.1% | 232.74 ± 0.2% | 0.66 | 1.00 | 4.60 | 0.95 |
| literal: a word in any case | 11 | 431.66 ± 0.2% | 460.55 ± 0.3% | 666.20 ± 0.1% | 15.55 ± 0.1% | 667.17 ± 0.5% | refused | 23661.05 ± 0.3% | 431.78 ± 0.2% | 0.94 | 1.00 | 27.75 | 0.65 |
| literal: an href attribute | 12 | 302.04 ± 0.2% | 311.24 ± 0.2% | 394.34 ± 0.3% | 45.37 ± 0.3% | 502.20 ± 3.8% | 774.74 ± 0.5% | 21969.16 ± 0.4% | 302.17 ± 0.3% | 0.97 | 1.00 | 6.66 | 0.60 |
| literal: a word, second text | 10 | 495.77 ± 0.4% | 541.79 ± 0.4% | 857.74 ± 0.2% | 403.74 ± 0.9% | 541.84 ± 3.6% | 803.65 ± 0.5% | 27425.88 ± 0.3% | 495.91 ± 0.2% | 0.92 | 1.00 | 1.23 | 0.91 |
| class: two capitalized words | 23 | 436.09 ± 1.0% | 461.75 ± 0.6% | 671.44 ± 1.1% | 101.50 ± 1.6% | 506.90 ± 1.0% | 747.01 ± 0.6% | 6376.92 ± 0.1% | 435.92 ± 0.2% | 0.94 | 1.00 | 4.30 | 0.86 |
| class: a word that ends in ing | 9 | 539.96 ± 0.3% | 597.83 ± 0.2% | 1022.41 ± 0.2% | 132.30 ± 0.6% | 765.74 ± 1.4% | 1106.17 ± 0.5% | 15929.68 ± 0.1% | 539.84 ± 0.2% | 0.90 | 1.00 | 4.08 | 0.71 |
| class: a word in capitals | 16 | 508.63 ± 0.1% | 545.53 ± 0.1% | 879.55 ± 0.2% | 134.54 ± 1.2% | 755.15 ± 1.3% | 1013.87 ± 1.5% | 8383.14 ± 0.1% | 508.48 ± 0.3% | 0.93 | 1.00 | 3.78 | 0.67 |
| class: a number | 6 | 642.82 ± 0.3% | 702.86 ± 0.3% | 1344.71 ± 0.1% | 41.86 ± 0.8% | 1406.59 ± 0.9% | 1865.11 ± 0.8% | 22878.26 ± 0.1% | 641.71 ± 0.3% | 0.91 | 1.00 | 15.36 | 0.46 |
| class: two capitalized words, second text | 23 | 435.89 ± 0.1% | 461.93 ± 0.4% | 671.63 ± 0.3% | 100.57 ± 1.8% | 506.33 ± 0.7% | 760.98 ± 0.4% | 6373.25 ± 0.2% | 435.28 ± 0.4% | 0.94 | 1.00 | 4.33 | 0.86 |
| other: a word between two words | 13 | 492.38 ± 0.3% | 510.73 ± 0.2% | 775.90 ± 0.4% | 132.85 ± 0.5% | 504.50 ± 1.7% | 808.44 ± 0.3% | 14775.77 ± 0.3% | 492.49 ± 0.2% | 0.96 | 1.00 | 3.71 | 0.98 |
| other: a number before a unit, second text | 15 | 400.68 ± 0.1% | 438.40 ± 0.4% | 630.17 ± 0.6% | 39.33 ± 0.3% | 643.29 ± 1.6% | 887.49 ± 0.4% | 15417.90 ± 0.1% | 400.78 ± 0.3% | 0.91 | 1.00 | 10.19 | 0.62 |
| other: a heading's start tag | 13 | 321.17 ± 0.6% | 327.16 ± 0.6% | 419.00 ± 0.4% | 43.01 ± 0.4% | 632.95 ± 3.6% | 855.50 ± 0.2% | 18453.10 ± 0.1% | 321.95 ± 1.0% | 0.98 | 1.00 | 7.47 | 0.51 |
| other: a whole word | 11 | 515.88 ± 0.4% | 547.69 ± 0.4% | 865.19 ± 0.1% | 120.52 ± 0.2% | 574.22 ± 1.4% | 821.60 ± 0.5% | 26852.36 ± 0.2% | 516.28 ± 0.4% | 0.94 | 1.00 | 4.28 | 0.90 |
| other: a line's first word, second text | 17 | 505.07 ± 0.8% | 538.42 ± 0.5% | 853.14 ± 0.3% | 130.58 ± 0.2% | 711.73 ± 1.6% | refused | refused | 506.69 ± 0.5% | 0.94 | 1.00 | 3.87 | 0.71 |
| other: fourteen octets before an x | 16 | 102.65 ± 0.5% | 146.02 ± 0.6% | 164.83 ± 0.5% | 15.19 ± 0.6% | 457.40 ± 1.3% | 415.87 ± 0.4% | 12857.60 ± 0.5% | 102.69 ± 0.3% | 0.70 | 1.00 | 6.76 | 0.22 |
| other: a Greek word | 8 | 458.50 ± 0.2% | 600.01 ± 0.1% | 1052.69 ± 0.1% | 59.24 ± 0.7% | 1385.10 ± 1.2% | 1820.75 ± 0.4% | refused | 458.88 ± 0.2% | 0.76 | 1.00 | 7.74 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17289.43 ± 2.3% | not timed | not timed | 16217.79 ± 1.3% | 2184.50 ± 19.6% | not timed | not timed | 17306.57 ± 1.3% | | 1.00 | 1.07 | 7.91 |
| 01-literal/sherlock-casei-en | 522 | 11860.85 ± 2.1% | not timed | not timed | 3593.09 ± 0.4% | 32.49 ± 0.5% | not timed | not timed | 11905.72 ± 1.1% | | 1.00 | 3.30 | 365.10 |
| 01-literal/sherlock-ru | 724 | 17974.24 ± 0.5% | not timed | not timed | 17301.81 ± 0.4% | 1502.17 ± 21.2% | not timed | not timed | 17990.54 ± 0.4% | | 1.00 | 1.04 | 11.97 |
| 01-literal/sherlock-casei-ru | 746 | 6162.73 ± 0.2% | not timed | not timed | 3325.79 ± 0.1% | 31.79 ± 0.7% | not timed | not timed | 6174.25 ± 0.2% | | 1.00 | 1.85 | 193.89 |
| 01-literal/sherlock-zh | 30 | 18267.97 ± 0.9% | not timed | not timed | 18650.67 ± 1.9% | 2767.11 ± 9.0% | not timed | not timed | 18336.55 ± 0.9% | | 1.00 | 0.98 | 6.60 |
| 02-literal-alternate/sherlock-en | 714 | 6126.92 ± 0.6% | not timed | not timed | 3944.02 ± 0.3% | 16.62 ± 11.1% | not timed | not timed | 6136.19 ± 0.3% | | 1.00 | 1.55 | 368.56 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1976.33 ± 1.2% | not timed | not timed | 697.10 ± 0.2% | 11.12 ± 0.2% | not timed | not timed | 1981.19 ± 0.8% | | 1.00 | 2.84 | 177.77 |
| 02-literal-alternate/sherlock-ru | 899 | 5572.00 ± 0.1% | not timed | not timed | 3254.18 ± 0.2% | 22.15 ± 0.3% | not timed | not timed | 5565.22 ± 0.2% | | 1.00 | 1.71 | 251.59 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2056.78 ± 0.7% | not timed | not timed | 1224.81 ± 0.5% | 9.13 ± 0.6% | not timed | not timed | 2054.25 ± 0.7% | | 1.00 | 1.68 | 225.25 |
| 02-literal-alternate/sherlock-zh | 207 | 7335.28 ± 0.2% | not timed | not timed | 4166.62 ± 0.2% | 31.42 ± 0.2% | not timed | not timed | 7342.58 ± 0.5% | | 1.00 | 1.76 | 233.43 |
| 03-date/ascii | 111817 | 132.75 ± 0.8% | not timed | not timed | 96.79 ± 0.2% | 0.20 ± 0.3% | not timed | not timed | 132.82 ± 0.6% | | 1.00 | 1.37 | 655.08 |
| 04-ruff-noqa/real | 84 | 441.73 ± 0.1% | not timed | not timed | 467.46 ± 0.1% | 19.64 ± 0.8% | not timed | not timed | 442.17 ± 0.2% | | 1.00 | 0.94 | 22.49 |
| 04-ruff-noqa/tweaked | 44 | 833.27 ± 0.1% | not timed | not timed | 461.19 ± 0.4% | 364.42 ± 0.6% | not timed | not timed | 831.73 ± 0.2% | | 1.00 | 1.81 | 2.29 |
| 05-lexer-veryl/single | 124800 | 5.19 ± 0.3% | not timed | not timed | 5.16 ± 0.2% | 0.21 ± 2.4% | not timed | not timed | 5.25 ± 0.9% | | 0.99 | 1.01 | 25.19 |
| 06-cloud-flare-redos/original | 107 | 444.89 ± 0.1% | not timed | not timed | 214.29 ± 0.1% | 24.89 ± 0.5% | not timed | not timed | 444.64 ± 0.1% | | 1.00 | 2.08 | 17.87 |
| 06-cloud-flare-redos/simplified-short | 102 | 444.17 ± 0.1% | not timed | not timed | 227.14 ± 0.0% | 26.62 ± 0.2% | not timed | not timed | 445.70 ± 0.1% | | 1.00 | 1.96 | 16.69 |
| 06-cloud-flare-redos/simplified-long | 10000 | 628.00 ± 0.1% | not timed | not timed | 253.26 ± 0.1% | 28.84 ± 0.1% | not timed | not timed | 627.96 ± 0.1% | | 1.00 | 2.48 | 21.78 |
| 07-unicode-character-data/parse-line | 558784 | 232.14 ± 1.5% | not timed | not timed | 177.36 ± 0.1% | 43.22 ± 6.3% | not timed | not timed | 232.88 ± 2.1% | | 1.00 | 1.31 | 5.37 |
| 08-words/all-english | 56691 | 125.31 ± 0.4% | not timed | not timed | 83.33 ± 0.2% | 11.83 ± 4.6% | not timed | not timed | 125.37 ± 0.4% | | 1.00 | 1.50 | 10.60 |
| 08-words/long-english | 839 | 614.33 ± 0.6% | not timed | not timed | 594.10 ± 0.3% | 32.46 ± 0.3% | not timed | not timed | 617.42 ± 0.5% | | 0.99 | 1.03 | 18.92 |
| 09-aws-keys/full | 0 | 994.57 ± 0.2% | not timed | not timed | 494.10 ± 0.0% | 64.52 ± 0.2% | not timed | not timed | 995.04 ± 0.1% | | 1.00 | 2.01 | 15.42 |
| 09-aws-keys/quick | 0 | 960.53 ± 0.1% | not timed | not timed | 993.48 ± 0.2% | 421.32 ± 0.2% | not timed | not timed | 960.71 ± 0.2% | | 1.00 | 0.97 | 2.28 |
| 10-bounded-repeat/letters-en | 1833 | 578.97 ± 2.1% | not timed | not timed | 516.57 ± 0.5% | 19.48 ± 0.4% | not timed | not timed | 580.47 ± 3.1% | | 1.00 | 1.12 | 29.72 |
| 10-bounded-repeat/letters-ru | 3475 | 505.45 ± 0.8% | not timed | not timed | 479.64 ± 0.2% | 22.86 ± 18.2% | not timed | not timed | 505.86 ± 0.8% | | 1.00 | 1.05 | 22.11 |
| 10-bounded-repeat/context | 53 | 108.61 ± 2.3% | not timed | not timed | 66.41 ± 0.5% | 19.82 ± 0.2% | not timed | not timed | 108.19 ± 1.6% | | 1.00 | 1.64 | 5.48 |
| 10-bounded-repeat/capitals | 11 | 635.60 ± 8.5% | not timed | not timed | 616.83 ± 0.1% | 36.60 ± 0.1% | not timed | not timed | 637.64 ± 8.4% | | 1.00 | 1.03 | 17.37 |
| 11-unstructured-to-json/extract | 600 | 90.09 ± 0.9% | not timed | not timed | 76.43 ± 0.2% | 49.05 ± 0.8% | not timed | not timed | 90.25 ± 0.4% | | 1.00 | 1.18 | 1.84 |
| 12-dictionary/single | 1 | 559.83 ± 2.1% | not timed | not timed | 556.25 ± 0.4% | 0.40 ± 0.2% | not timed | not timed | 560.63 ± 1.0% | | 1.00 | 1.01 | 1402.12 |
| 14-quadratic/1x | 100 | 22.07 ± 1.3% | not timed | not timed | 10.04 ± 0.1% | 0.98 ± 1.2% | not timed | not timed | 22.15 ± 1.2% | | 1.00 | 2.20 | 22.49 |
| 14-quadratic/2x | 200 | 19.89 ± 0.7% | not timed | not timed | 5.56 ± 0.2% | 0.53 ± 0.6% | not timed | not timed | 19.86 ± 0.5% | | 1.00 | 3.57 | 37.28 |
| 14-quadratic/10x | 1000 | 12.42 ± 0.3% | not timed | not timed | 1.21 ± 0.0% | 0.12 ± 1.7% | not timed | not timed | 12.38 ± 0.5% | | 1.00 | 10.23 | 106.94 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.09 ± 1.8% | not timed | not timed | 0.34 ± 0.7% | 0.55 ± 2.7% | not timed | not timed | 1.09 ± 0.6% | | 1.00 | 3.17 | 1.96 |
| 04-ruff-noqa/compile-real | 1 | 104.60 ± 1.7% | not timed | not timed | 13.77 ± 0.2% | 140.74 ± 2.0% | not timed | not timed | 104.48 ± 0.3% | | 1.00 | 7.60 | 0.74 |
| 05-lexer-veryl/compile-single | 1 | 14.31 ± 1.9% | not timed | not timed | 2.55 ± 1.2% | 6.51 ± 2.6% | not timed | not timed | 14.41 ± 1.4% | | 0.99 | 5.62 | 2.20 |
| 07-unicode-character-data/compile | 1 | 116.95 ± 1.1% | not timed | not timed | 25.54 ± 0.5% | 36.78 ± 3.6% | not timed | not timed | 117.31 ± 1.1% | | 1.00 | 4.58 | 3.18 |
| 09-aws-keys/compile-full | 1 | 53.60 ± 1.3% | not timed | not timed | 8.24 ± 0.5% | 23.53 ± 0.6% | not timed | not timed | 53.77 ± 1.1% | | 1.00 | 6.51 | 2.28 |
| 09-aws-keys/compile-quick | 1 | 186.87 ± 1.3% | not timed | not timed | 46.58 ± 0.3% | 136.22 ± 2.6% | not timed | not timed | 186.51 ± 0.3% | | 1.00 | 4.01 | 1.37 |
| 10-bounded-repeat/compile-context | 1 | 62.51 ± 2.4% | not timed | not timed | 11.05 ± 0.2% | 16.39 ± 1.6% | not timed | not timed | 62.94 ± 1.5% | | 0.99 | 5.66 | 3.81 |
| 10-bounded-repeat/compile-capitals | 1 | 77.90 ± 1.7% | not timed | not timed | 8.03 ± 0.3% | 23.97 ± 2.3% | not timed | not timed | 77.68 ± 2.4% | | 1.00 | 9.70 | 3.25 |
| 11-unstructured-to-json/compile | 1 | 180.11 ± 0.2% | not timed | not timed | 40.49 ± 0.9% | 68.96 ± 3.4% | not timed | not timed | 180.27 ± 1.0% | | 1.00 | 4.45 | 2.61 |
| 12-dictionary/compile-single | 1 | 0.34 ± 1.4% | not timed | not timed | 0.07 ± 14.7% | 0.10 ± 11.0% | not timed | not timed | 0.34 ± 1.6% | | 1.00 | 4.91 | 3.45 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.44 ± 0.4% | not timed | not timed | 6.54 ± 0.3% | 0.56 ± 22.9% | not timed | not timed | 7.47 ± 5.3% | | 1.00 | 1.14 | 13.23 |
| dictionary/search/english-10 | 690 | 424.54 ± 7.2% | not timed | not timed | 166.23 ± 1.9% | 0.00 ± 0.7% | not timed | not timed | 428.24 ± 6.8% | | 0.99 | 2.55 | 142404.45 |
| dictionary/search/english-15 | 15 | 560.26 ± 1.5% | not timed | not timed | 560.58 ± 0.1% | 0.37 ± 0.2% | not timed | not timed | 561.46 ± 1.8% | | 1.00 | 1.00 | 1514.24 |
| folly/awyer-inn-busted | 1 | 21176.64 ± 0.1% | not timed | not timed | 143.16 ± 0.1% | 43.99 ± 0.3% | not timed | not timed | 21157.64 ± 0.0% | | 1.00 | 147.92 | 481.44 |
| folly/literal-never-match-rare | 0 | 21139.30 ± 0.9% | not timed | not timed | 19927.51 ± 0.2% | 40903.20 ± 0.4% | not timed | not timed | 21135.11 ± 0.1% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12811.03 ± 3.3% | not timed | not timed | 19876.51 ± 0.2% | 2179.37 ± 1.0% | not timed | not timed | 12844.53 ± 3.1% | | 1.00 | 0.64 | 5.88 |
| folly/literal-never-match-tricksy | 1 | 8935.52 ± 0.3% | not timed | not timed | 4402.53 ± 0.7% | 3055.32 ± 0.1% | not timed | not timed | 8936.11 ± 0.1% | | 1.00 | 2.03 | 2.92 |
| grep/every-line | 239963 | 1308.06 ± 0.5% | not timed | not timed | 953.57 ± 2.2% | 377.42 ± 16.8% | not timed | not timed | 1315.36 ± 0.5% | | 0.99 | 1.37 | 3.47 |
| grep/long-words-ascii | 5073 | 528.20 ± 0.3% | not timed | not timed | 469.01 ± 0.1% | 46.23 ± 6.0% | not timed | not timed | 528.38 ± 0.1% | | 1.00 | 1.13 | 11.42 |
| imported/leipzig/twain | 811 | 19001.33 ± 2.4% | not timed | not timed | 19624.71 ± 0.9% | 11958.66 ± 11.4% | not timed | not timed | 19051.73 ± 0.3% | | 1.00 | 0.97 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9681.92 ± 1.9% | not timed | not timed | 4255.12 ± 0.1% | 37.95 ± 2.7% | not timed | not timed | 9826.39 ± 1.7% | | 0.99 | 2.28 | 255.15 |
| imported/leipzig/shing | 1540 | 14443.73 ± 3.4% | not timed | not timed | 13542.64 ± 0.2% | 34.03 ± 0.2% | not timed | not timed | 14777.67 ± 3.3% | | 0.98 | 1.07 | 424.38 |
| imported/leipzig/huck-saw | 262 | 8324.72 ± 2.3% | not timed | not timed | 5605.83 ± 0.2% | 30.98 ± 0.2% | not timed | not timed | 8462.44 ± 2.3% | | 0.98 | 1.49 | 268.75 |
| imported/leipzig/word-ending-nn | 262 | 603.05 ± 0.3% | not timed | not timed | 618.16 ± 0.2% | 24.49 ± 0.4% | not timed | not timed | 603.87 ± 0.9% | | 1.00 | 0.98 | 24.63 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10268.15 ± 0.7% | not timed | not timed | 4534.04 ± 1.2% | 11.52 ± 0.1% | not timed | not timed | 10306.19 ± 0.9% | | 1.00 | 2.26 | 891.70 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7835.08 ± 2.0% | not timed | not timed | 5492.74 ± 0.2% | 16.87 ± 2.2% | not timed | not timed | 7960.86 ± 3.0% | | 0.98 | 1.43 | 464.43 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4186.77 ± 0.8% | not timed | not timed | 418.59 ± 0.2% | 11.09 ± 0.2% | not timed | not timed | 4190.77 ± 1.2% | | 1.00 | 10.00 | 377.44 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7386.27 ± 2.4% | not timed | not timed | 615.43 ± 0.1% | 11.15 ± 0.1% | not timed | not timed | 7486.82 ± 1.8% | | 0.99 | 12.00 | 662.42 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7231.46 ± 2.9% | not timed | not timed | 615.78 ± 0.1% | 9.74 ± 0.1% | not timed | not timed | 7349.53 ± 2.7% | | 0.98 | 11.74 | 742.10 |
| imported/leipzig/tom-river | 2 | 6537.30 ± 1.8% | not timed | not timed | 5154.89 ± 0.1% | 31.05 ± 0.2% | not timed | not timed | 6615.75 ± 1.5% | | 0.99 | 1.27 | 210.51 |
| imported/leipzig/ing | 78424 | 604.00 ± 1.3% | not timed | not timed | 571.10 ± 0.1% | 28.28 ± 2.8% | not timed | not timed | 603.16 ± 0.8% | | 1.00 | 1.06 | 21.36 |
| imported/leipzig/ing-whitespace | 55248 | 1928.60 ± 1.2% | not timed | not timed | 2089.13 ± 0.4% | 20.52 ± 2.7% | not timed | not timed | 1933.12 ± 1.1% | | 1.00 | 0.92 | 94.01 |
| imported/leipzig/awyer-inn | 209 | 6384.19 ± 0.9% | not timed | not timed | 4282.82 ± 0.1% | 22.74 ± 0.0% | not timed | not timed | 6414.61 ± 0.9% | | 1.00 | 1.49 | 280.73 |
| imported/leipzig/quotes-bounded | 8886 | 2400.91 ± 0.8% | not timed | not timed | 3021.13 ± 0.2% | 38.21 ± 0.2% | not timed | not timed | 2414.37 ± 1.0% | | 0.99 | 0.79 | 62.84 |
| imported/leipzig/non-ascii-alternate | 2 | 12926.39 ± 1.8% | not timed | not timed | 5672.33 ± 0.2% | 50.54 ± 0.0% | not timed | not timed | 13075.69 ± 2.0% | | 0.99 | 2.28 | 255.79 |
| imported/leipzig/math-symbols | 69 | 1980.16 ± 0.9% | not timed | not timed | 613.12 ± 0.1% | 36.49 ± 0.1% | not timed | not timed | 1980.71 ± 0.9% | | 1.00 | 3.23 | 54.27 |
| imported/leipzig/bounded-strings-ending-z | 0 | 575.42 ± 0.4% | not timed | not timed | 616.43 ± 0.1% | 22.47 ± 0.2% | not timed | not timed | 574.54 ± 0.1% | | 1.00 | 0.93 | 25.61 |
| imported/lh3lh3-reb/uri | 17549 | 916.42 ± 0.1% | not timed | not timed | 1081.13 ± 0.2% | 28.40 ± 2.2% | not timed | not timed | 916.44 ± 0.3% | | 1.00 | 0.85 | 32.27 |
| imported/lh3lh3-reb/email | 15057 | 1328.11 ± 0.1% | not timed | not timed | 1169.78 ± 0.2% | 30.83 ± 2.4% | not timed | not timed | 1329.49 ± 0.2% | | 1.00 | 1.14 | 43.08 |
| imported/lh3lh3-reb/date | 668 | 1106.82 ± 0.2% | not timed | not timed | 1045.65 ± 0.1% | 49.88 ± 3.7% | not timed | not timed | 1107.51 ± 0.4% | | 1.00 | 1.06 | 22.19 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 661.19 ± 0.3% | not timed | not timed | 423.51 ± 0.2% | 15.78 ± 1.1% | not timed | not timed | 659.94 ± 0.1% | | 1.00 | 1.56 | 41.91 |
| imported/mariomka/email | 92 | 23511.93 ± 1.0% | not timed | not timed | 29637.96 ± 1.2% | 32.54 ± 0.7% | not timed | not timed | 23579.60 ± 1.7% | | 1.00 | 0.79 | 722.51 |
| imported/mariomka/uri | 5301 | 5578.38 ± 1.4% | not timed | not timed | 6124.03 ± 0.2% | 32.67 ± 0.5% | not timed | not timed | 5591.26 ± 0.9% | | 1.00 | 0.91 | 170.73 |
| imported/mariomka/ip | 5 | 2564.44 ± 2.8% | not timed | not timed | 2950.95 ± 0.1% | 21.09 ± 0.2% | not timed | not timed | 2565.45 ± 3.3% | | 1.00 | 0.87 | 121.61 |
| imported/rsc/no-exponential | 0 | 609.91 ± 0.1% | not timed | not timed | 320.98 ± 0.1% | 23.85 ± 0.5% | not timed | not timed | 609.42 ± 0.0% | | 1.00 | 1.90 | 25.57 |
| imported/rsc/literal | 1 | 2369.06 ± 11.0% | not timed | not timed | 1587.80 ± 5.6% | 190.12 ± 18.8% | not timed | not timed | 2375.54 ± 12.6% | | 1.00 | 1.49 | 12.46 |
| imported/rsc/not-literal | 2 | 882.21 ± 2.3% | not timed | not timed | 728.64 ± 0.1% | 46.23 ± 8.5% | not timed | not timed | 882.44 ± 0.2% | | 1.00 | 1.21 | 19.08 |
| imported/rsc/match-class | 1 | 1725.90 ± 0.1% | not timed | not timed | 1598.05 ± 0.2% | 58.55 ± 6.5% | not timed | not timed | 1728.04 ± 2.6% | | 1.00 | 1.08 | 29.48 |
| imported/rsc/match-class-in-range | 1 | 1723.22 ± 2.8% | not timed | not timed | 2341.07 ± 3.9% | 60.11 ± 7.0% | not timed | not timed | 1726.89 ± 0.5% | | 1.00 | 0.74 | 28.67 |
| imported/rsc/match-class-unicode | 1 | 551.91 ± 1.9% | not timed | not timed | 512.53 ± 0.3% | 72.66 ± 8.2% | not timed | not timed | 553.44 ± 0.3% | | 1.00 | 1.08 | 7.60 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1441.61 ± 0.1% | not timed | not timed | 948.08 ± 0.2% | 228.70 ± 0.4% | not timed | not timed | 1442.87 ± 0.2% | | 1.00 | 1.52 | 6.30 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21581.85 ± 0.0% | not timed | not timed | 14217.50 ± 0.2% | 3427.69 ± 0.3% | not timed | not timed | 21640.25 ± 0.1% | | 1.00 | 1.52 | 6.30 |
| imported/rsc/anchored-literal-short-match | 4 | 706.59 ± 2.0% | not timed | not timed | 491.12 ± 0.3% | 84.22 ± 6.1% | not timed | not timed | 717.40 ± 2.0% | | 0.98 | 1.44 | 8.39 |
| imported/rsc/anchored-literal-long-match | 4 | 10757.36 ± 2.0% | not timed | not timed | 7400.98 ± 0.3% | 1234.12 ± 1.7% | not timed | not timed | 10750.89 ± 1.9% | | 1.00 | 1.45 | 8.72 |
| imported/rsc/one-pass-short | 17 | 425.25 ± 1.1% | not timed | not timed | 215.34 ± 0.2% | 31.88 ± 8.6% | not timed | not timed | 429.44 ± 6.7% | | 0.99 | 1.97 | 13.34 |
| imported/rsc/one-pass-short-not | 17 | 280.25 ± 8.0% | not timed | not timed | 226.82 ± 0.1% | 31.41 ± 13.1% | not timed | not timed | 280.57 ± 2.3% | | 1.00 | 1.24 | 8.92 |
| imported/rsc/one-pass-long-prefix | 26 | 376.78 ± 5.2% | not timed | not timed | 284.72 ± 0.4% | 97.24 ± 16.4% | not timed | not timed | 370.88 ± 1.3% | | 1.02 | 1.32 | 3.87 |
| imported/rsc/one-pass-long-prefix-not | 26 | 386.12 ± 5.7% | not timed | not timed | 280.69 ± 0.1% | 66.84 ± 16.1% | not timed | not timed | 372.21 ± 2.5% | | 1.04 | 1.38 | 5.78 |
| imported/rsc/long-needle1 | 31 | 21907.51 ± 0.2% | not timed | not timed | 20074.85 ± 0.1% | 3.77 ± 0.1% | not timed | not timed | 21913.24 ± 0.1% | | 1.00 | 1.09 | 5815.69 |
| imported/rsc/long-needle2 | 31 | 22072.36 ± 0.0% | not timed | not timed | 216.24 ± 0.2% | 3.76 ± 0.2% | not timed | not timed | 22061.22 ± 0.1% | | 1.00 | 102.07 | 5865.49 |
| imported/rsc/easy0-32 | 26 | 1411.24 ± 1.0% | not timed | not timed | 1598.72 ± 4.1% | 148.80 ± 22.9% | not timed | not timed | 1407.55 ± 1.1% | | 1.00 | 0.88 | 9.48 |
| imported/rsc/easy0-1k | 26 | 12829.90 ± 0.4% | not timed | not timed | 12505.08 ± 1.0% | 2301.62 ± 15.9% | not timed | not timed | 12773.16 ± 1.9% | | 1.00 | 1.03 | 5.57 |
| imported/rsc/easy0-32k | 26 | 22669.08 ± 1.4% | not timed | not timed | 20367.84 ± 0.2% | 18892.89 ± 29.6% | not timed | not timed | 22697.95 ± 0.1% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21769.17 ± 0.8% | not timed | not timed | 19898.85 ± 0.9% | 37768.42 ± 2.4% | not timed | not timed | 21761.09 ± 0.9% | | 1.00 | 1.09 | 0.58 |
| imported/rsc/easy1-32 | 19 | 805.74 ± 2.2% | not timed | not timed | 639.99 ± 0.2% | 131.26 ± 19.0% | not timed | not timed | 807.11 ± 2.1% | | 1.00 | 1.26 | 6.14 |
| imported/rsc/easy1-1k | 19 | 16534.79 ± 2.6% | not timed | not timed | 12745.90 ± 0.1% | 2483.87 ± 16.3% | not timed | not timed | 16531.83 ± 0.1% | | 1.00 | 1.30 | 6.66 |
| imported/rsc/easy1-32k | 19 | 518061.86 ± 0.1% | not timed | not timed | 400295.31 ± 0.1% | 20593.17 ± 0.2% | not timed | not timed | 519080.49 ± 0.1% | | 1.00 | 1.29 | 25.16 |
| imported/rsc/easy1-1mb | 19 | 16639607.97 ± 0.1% | not timed | not timed | 13153693.23 ± 0.2% | 38593.55 ± 2.7% | not timed | not timed | 16625477.89 ± 0.1% | | 1.00 | 1.27 | 431.15 |
| imported/rsc/medium-32 | 27 | 770.64 ± 1.7% | not timed | not timed | 631.81 ± 0.1% | 69.97 ± 12.0% | not timed | not timed | 768.90 ± 0.2% | | 1.00 | 1.22 | 11.01 |
| imported/rsc/medium-1k | 27 | 13813.55 ± 1.4% | not timed | not timed | 11193.91 ± 0.7% | 72.23 ± 0.1% | not timed | not timed | 13770.31 ± 0.6% | | 1.00 | 1.23 | 191.24 |
| imported/rsc/medium-32k | 27 | 430765.67 ± 0.5% | not timed | not timed | 349711.51 ± 0.1% | 48.66 ± 0.1% | not timed | not timed | 428848.58 ± 0.3% | | 1.00 | 1.23 | 8852.24 |
| imported/rsc/medium-1mb | 27 | 13730337.26 ± 0.2% | not timed | not timed | 11259599.12 ± 0.6% | 48.45 ± 0.1% | not timed | not timed | 13717507.40 ± 0.2% | | 1.00 | 1.22 | 283383.97 |
| imported/rsc/hard-32 | 58 | 424.07 ± 1.9% | not timed | not timed | 366.61 ± 0.1% | 49.60 ± 7.5% | not timed | not timed | 417.58 ± 0.2% | | 1.02 | 1.16 | 8.55 |
| imported/rsc/hard-1k | 27 | 13649.02 ± 0.1% | not timed | not timed | 11639.40 ± 0.2% | 40.03 ± 0.2% | not timed | not timed | 13107.33 ± 0.4% | | 1.04 | 1.17 | 340.93 |
| imported/rsc/hard-32k | 27 | 426467.67 ± 0.4% | not timed | not timed | 363033.67 ± 0.1% | 29.37 ± 0.1% | not timed | not timed | 419880.35 ± 0.2% | | 1.02 | 1.17 | 14518.40 |
| imported/rsc/hard-1mb | 51 | 8469934.23 ± 0.1% | not timed | not timed | 7247768.97 ± 0.1% | 29.41 ± 0.1% | not timed | not timed | 8386786.23 ± 0.3% | | 1.01 | 1.17 | 287959.94 |
| imported/rsc/reallyhard0-32 | 58 | 267.83 ± 0.1% | not timed | not timed | 224.37 ± 0.1% | 49.83 ± 7.3% | not timed | not timed | 267.90 ± 2.7% | | 1.00 | 1.19 | 5.38 |
| imported/rsc/reallyhard0-1k | 27 | 584.28 ± 1.0% | not timed | not timed | 584.30 ± 0.1% | 40.81 ± 0.1% | not timed | not timed | 583.20 ± 0.8% | | 1.00 | 1.00 | 14.32 |
| imported/rsc/reallyhard0-32k | 27 | 604.28 ± 0.5% | not timed | not timed | 618.04 ± 0.0% | 29.39 ± 0.1% | not timed | not timed | 600.65 ± 0.6% | | 1.01 | 0.98 | 20.56 |
| imported/rsc/reallyhard0-1mb | 51 | 568.12 ± 0.2% | not timed | not timed | 617.60 ± 0.2% | 29.41 ± 0.0% | not timed | not timed | 572.64 ± 0.1% | | 0.99 | 0.92 | 19.32 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.39 ± 1.9% | not timed | not timed | 197.25 ± 0.1% | 61.04 ± 15.7% | not timed | not timed | 291.97 ± 3.9% | | 1.00 | 1.48 | 4.79 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6924.67 ± 0.2% | not timed | not timed | 5915.23 ± 0.1% | 34.07 ± 2.4% | not timed | not timed | 6940.71 ± 0.1% | | 1.00 | 1.17 | 203.26 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21733.12 ± 0.1% | not timed | not timed | 19228.96 ± 0.1% | 25.00 ± 3.1% | not timed | not timed | 21743.54 ± 0.0% | | 1.00 | 1.13 | 869.43 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21290.01 ± 1.1% | not timed | not timed | 19715.19 ± 1.7% | 24.94 ± 0.6% | not timed | not timed | 21416.05 ± 1.3% | | 0.99 | 1.08 | 853.76 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.96 ± 1.7% | not timed | not timed | 212.68 ± 0.2% | 61.24 ± 10.1% | not timed | not timed | 284.45 ± 1.8% | | 1.00 | 1.34 | 4.65 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5877.88 ± 0.1% | not timed | not timed | 6172.43 ± 0.3% | 34.00 ± 0.1% | not timed | not timed | 5882.04 ± 0.2% | | 1.00 | 0.95 | 172.89 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21064.71 ± 0.2% | not timed | not timed | 19190.99 ± 0.0% | 24.47 ± 3.4% | not timed | not timed | 21081.77 ± 0.1% | | 1.00 | 1.10 | 860.85 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21582.61 ± 2.0% | not timed | not timed | 19933.22 ± 1.3% | 24.53 ± 1.4% | not timed | not timed | 21580.19 ± 0.4% | | 1.00 | 1.08 | 879.67 |
| imported/sherlock/name-sherlock | 776 | 19373.23 ± 2.0% | not timed | not timed | 18388.22 ± 0.6% | 8687.18 ± 22.4% | not timed | not timed | 19432.54 ± 2.0% | | 1.00 | 1.05 | 2.23 |
| imported/sherlock/name-holmes | 2766 | 14405.70 ± 4.3% | not timed | not timed | 15397.36 ± 0.5% | 3044.46 ± 5.4% | not timed | not timed | 14576.40 ± 1.8% | | 0.99 | 0.94 | 4.73 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19425.07 ± 2.0% | not timed | not timed | 18419.22 ± 0.8% | 7934.57 ± 31.0% | not timed | not timed | 19460.13 ± 0.5% | | 1.00 | 1.05 | 2.45 |
| imported/sherlock/name-sherlock-casei | 816 | 15337.45 ± 0.6% | not timed | not timed | 4013.84 ± 0.2% | 31.79 ± 0.2% | not timed | not timed | 15334.15 ± 0.1% | | 1.00 | 3.82 | 482.53 |
| imported/sherlock/name-holmes-casei | 2802 | 9282.86 ± 3.4% | not timed | not timed | 3320.81 ± 0.2% | 37.42 ± 1.8% | not timed | not timed | 9310.19 ± 2.7% | | 1.00 | 2.80 | 248.09 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12192.26 ± 0.1% | not timed | not timed | 3944.12 ± 0.3% | 31.96 ± 0.6% | not timed | not timed | 12211.50 ± 0.7% | | 1.00 | 3.09 | 381.45 |
| imported/sherlock/name-whitespace | 1461 | 15236.37 ± 1.6% | not timed | not timed | 14312.99 ± 0.4% | 7264.45 ± 45.3% | not timed | not timed | 15287.56 ± 6.6% | | 1.00 | 1.06 | 2.10 |
| imported/sherlock/name-alt1 | 1142 | 11581.29 ± 2.6% | not timed | not timed | 16104.97 ± 0.8% | 4083.72 ± 27.3% | not timed | not timed | 11605.24 ± 0.6% | | 1.00 | 0.72 | 2.84 |
| imported/sherlock/name-alt2 | 3542 | 8847.49 ± 0.4% | not timed | not timed | 3823.18 ± 0.2% | 30.28 ± 0.3% | not timed | not timed | 8872.36 ± 0.3% | | 1.00 | 2.31 | 292.16 |
| imported/sherlock/name-alt3 | 4507 | 5537.81 ± 0.4% | not timed | not timed | 3622.89 ± 0.6% | 9.83 ± 0.3% | not timed | not timed | 5537.22 ± 0.7% | | 1.00 | 1.53 | 563.49 |
| imported/sherlock/name-alt3-casei | 4593 | 1526.93 ± 2.0% | not timed | not timed | 282.25 ± 0.2% | 6.48 ± 0.2% | not timed | not timed | 1527.69 ± 1.9% | | 1.00 | 5.41 | 235.64 |
| imported/sherlock/name-alt4 | 3686 | 6358.43 ± 0.2% | not timed | not timed | 3773.12 ± 0.1% | 31.34 ± 0.2% | not timed | not timed | 6366.86 ± 0.3% | | 1.00 | 1.69 | 202.90 |
| imported/sherlock/name-alt4-casei | 4254 | 2801.14 ± 11.7% | not timed | not timed | 2573.60 ± 0.3% | 19.87 ± 2.5% | not timed | not timed | 2809.97 ± 1.4% | | 1.00 | 1.09 | 141.01 |
| imported/sherlock/name-alt5 | 4028 | 6359.68 ± 0.3% | not timed | not timed | 3744.84 ± 0.1% | 21.75 ± 0.1% | not timed | not timed | 6364.69 ± 0.3% | | 1.00 | 1.70 | 292.33 |
| imported/sherlock/name-alt5-casei | 4104 | 3506.17 ± 1.8% | not timed | not timed | 2232.14 ± 0.2% | 14.39 ± 0.1% | not timed | not timed | 3509.53 ± 0.6% | | 1.00 | 1.57 | 243.70 |
| imported/sherlock/no-match-uncommon | 0 | 21411.52 ± 0.9% | not timed | not timed | 19356.43 ± 0.9% | 34309.72 ± 0.6% | not timed | not timed | 21347.80 ± 0.8% | | 1.00 | 1.11 | 0.62 |
| imported/sherlock/no-match-common | 0 | 19197.94 ± 0.4% | not timed | not timed | 19262.58 ± 0.8% | 1280.06 ± 1.4% | not timed | not timed | 19185.62 ± 1.1% | | 1.00 | 1.00 | 15.00 |
| imported/sherlock/no-match-really-common | 0 | 15150.09 ± 0.2% | not timed | not timed | 18565.75 ± 0.5% | 1280.47 ± 0.9% | not timed | not timed | 15140.24 ± 0.2% | | 1.00 | 0.82 | 11.83 |
| imported/sherlock/the-lower | 21654 | 2197.51 ± 7.2% | not timed | not timed | 2326.02 ± 0.2% | 238.45 ± 13.3% | not timed | not timed | 2198.47 ± 0.7% | | 1.00 | 0.94 | 9.22 |
| imported/sherlock/the-upper | 2223 | 12057.44 ± 1.5% | not timed | not timed | 13464.73 ± 1.6% | 2643.32 ± 15.4% | not timed | not timed | 12091.96 ± 2.2% | | 1.00 | 0.90 | 4.56 |
| imported/sherlock/the-casei | 23961 | 1903.99 ± 0.5% | not timed | not timed | 1316.17 ± 0.4% | 35.01 ± 30.4% | not timed | not timed | 1904.89 ± 1.4% | | 1.00 | 1.45 | 54.39 |
| imported/sherlock/everything-greedy | 581881 | 278.85 ± 0.6% | not timed | not timed | 166.29 ± 0.2% | 28.71 ± 26.0% | not timed | not timed | 280.29 ± 0.5% | | 0.99 | 1.68 | 9.71 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.59 ± 0.2% | not timed | not timed | 212.61 ± 0.7% | 32.96 ± 0.1% | not timed | not timed | 489.66 ± 0.0% | | 1.00 | 2.31 | 14.91 |
| imported/sherlock/letters | 447175 | 60.08 ± 7.2% | not timed | not timed | 32.94 ± 0.3% | 5.32 ± 16.4% | not timed | not timed | 60.28 ± 7.6% | | 1.00 | 1.82 | 11.29 |
| imported/sherlock/letters-upper | 14180 | 442.38 ± 0.2% | not timed | not timed | 371.34 ± 0.1% | 29.73 ± 18.7% | not timed | not timed | 445.16 ± 2.0% | | 0.99 | 1.19 | 14.88 |
| imported/sherlock/letters-lower | 432995 | 61.11 ± 0.9% | not timed | not timed | 33.82 ± 0.2% | 7.91 ± 52.2% | not timed | not timed | 61.37 ± 0.7% | | 1.00 | 1.81 | 7.72 |
| imported/sherlock/words | 447639 | 113.21 ± 1.2% | not timed | not timed | 83.11 ± 0.1% | 13.87 ± 28.9% | not timed | not timed | 113.23 ± 0.5% | | 1.00 | 1.36 | 8.16 |
| imported/sherlock/before-holmes | 4073 | 10280.58 ± 0.6% | not timed | not timed | 8442.03 ± 0.1% | 23.94 ± 2.3% | not timed | not timed | 10272.83 ± 0.6% | | 1.00 | 1.22 | 429.48 |
| imported/sherlock/before-after-holmes | 2593 | 9694.14 ± 0.5% | not timed | not timed | 9498.38 ± 0.3% | 23.86 ± 1.0% | not timed | not timed | 9665.90 ± 0.8% | | 1.00 | 1.02 | 406.22 |
| imported/sherlock/holmes-cochar-watson | 150 | 5221.08 ± 0.5% | not timed | not timed | 3424.43 ± 0.1% | 31.09 ± 0.2% | not timed | not timed | 5216.27 ± 0.3% | | 1.00 | 1.52 | 167.93 |
| imported/sherlock/holmes-coword-watson | 14309 | 1268.42 ± 5.1% | not timed | not timed | 1121.54 ± 0.2% | 6.80 ± 0.1% | not timed | not timed | 1269.73 ± 5.0% | | 1.00 | 1.13 | 186.59 |
| imported/sherlock/quotes | 14437 | 1471.82 ± 0.0% | not timed | not timed | 1761.07 ± 0.4% | 35.11 ± 0.1% | not timed | not timed | 1462.78 ± 0.2% | | 1.01 | 0.84 | 41.92 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17207.02 ± 0.4% | not timed | not timed | 15775.19 ± 1.1% | 36.64 ± 0.2% | not timed | not timed | 17125.77 ± 0.6% | | 1.00 | 1.09 | 469.65 |
| imported/sherlock/word-ending-n | 35297 | 475.30 ± 0.2% | not timed | not timed | 410.14 ± 0.1% | 23.57 ± 24.7% | not timed | not timed | 474.61 ± 0.8% | | 1.00 | 1.16 | 20.16 |
| imported/sherlock/repeated-class-negation | 2130 | 12396.64 ± 0.8% | not timed | not timed | 10903.73 ± 0.4% | 11.57 ± 0.3% | not timed | not timed | 12410.32 ± 0.4% | | 1.00 | 1.14 | 1071.68 |
| imported/sherlock/ing-suffix | 20547 | 558.18 ± 0.5% | not timed | not timed | 516.44 ± 0.1% | 28.88 ± 0.1% | not timed | not timed | 559.95 ± 0.4% | | 1.00 | 1.08 | 19.33 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1658.34 ± 0.4% | not timed | not timed | 2112.70 ± 0.2% | 20.50 ± 0.3% | not timed | not timed | 1660.18 ± 0.6% | | 1.00 | 0.78 | 80.91 |
| opt/accelerate/whole-line | 239963 | 458.57 ± 0.3% | not timed | not timed | 374.38 ± 0.4% | 92.09 ± 15.9% | not timed | not timed | 459.38 ± 0.1% | | 1.00 | 1.22 | 4.98 |
| opt/accelerate/non-dna | 16745 | 427.24 ± 0.2% | not timed | not timed | 398.19 ± 0.1% | 29.57 ± 20.5% | not timed | not timed | 430.16 ± 1.1% | | 0.99 | 1.07 | 14.45 |
| opt/backtrack/words-english | 40536 | 130.51 ± 0.3% | not timed | not timed | 92.50 ± 0.1% | 19.84 ± 7.4% | not timed | not timed | 130.17 ± 1.6% | | 1.00 | 1.41 | 6.58 |
| opt/fixed-length/too-small-ascii | 0 | 1343.88 ± 0.8% | not timed | not timed | 694.21 ± 1.8% | 79.79 ± 0.5% | not timed | not timed | 1351.49 ± 0.7% | | 0.99 | 1.94 | 16.84 |
| opt/fixed-length/too-big-ascii | 0 | 10528.11 ± 0.8% | not timed | not timed | 5749.83 ± 0.3% | 125.57 ± 1.6% | not timed | not timed | 10582.30 ± 1.1% | | 0.99 | 1.83 | 83.84 |
| opt/fixed-length/go33484-1 | 0 | 2035187.11 ± 0.4% | not timed | not timed | 1113348.76 ± 0.4% | 61622.81 ± 0.5% | not timed | not timed | 2015187.63 ± 1.3% | | 1.01 | 1.83 | 33.03 |
| opt/fixed-length/go33484-2 | 0 | 2036186.19 ± 0.5% | not timed | not timed | 1120546.08 ± 0.4% | 32328.74 ± 1.7% | not timed | not timed | 2013155.27 ± 1.3% | | 1.01 | 1.82 | 62.98 |
| opt/fixed-length/go33484-3 | 0 | 203661.93 ± 0.8% | not timed | not timed | 111342.09 ± 0.3% | 761.90 ± 0.1% | not timed | not timed | 201501.48 ± 2.0% | | 1.01 | 1.83 | 267.31 |
| opt/literal-alt/one-pattern | 1 | 559.24 ± 2.1% | not timed | not timed | 544.09 ± 0.2% | 0.40 ± 0.2% | not timed | not timed | 561.25 ± 1.6% | | 1.00 | 1.03 | 1410.22 |
| opt/onepass/fn-predicate | 916 | 376.14 ± 0.8% | not timed | not timed | 331.95 ± 0.3% | 201.35 ± 14.2% | not timed | not timed | 373.75 ± 1.0% | | 1.01 | 1.13 | 1.87 |
| opt/onepass/first-three-words-english | 35128 | 181.42 ± 11.1% | not timed | not timed | 199.97 ± 0.1% | 81.22 ± 10.1% | not timed | not timed | 181.45 ± 6.6% | | 1.00 | 0.91 | 2.23 |
| opt/prefilter/literal-english | 1 | 19573.45 ± 0.8% | not timed | not timed | 19793.93 ± 0.4% | 17493.48 ± 0.7% | not timed | not timed | 19588.25 ± 0.2% | | 1.00 | 0.99 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13549.76 ± 0.3% | not timed | not timed | 4312.72 ± 0.3% | 32.82 ± 0.1% | not timed | not timed | 13565.55 ± 0.3% | | 1.00 | 3.14 | 412.80 |
| opt/prefilter/literal-russian | 1 | 21715.64 ± 0.2% | not timed | not timed | 20246.92 ± 0.2% | 3325.26 ± 0.4% | not timed | not timed | 21705.43 ± 0.1% | | 1.00 | 1.07 | 6.53 |
| opt/prefilter/literal-casei-russian | 1 | 8582.85 ± 0.1% | not timed | not timed | 3895.16 ± 0.3% | 31.83 ± 0.6% | not timed | not timed | 8585.54 ± 0.3% | | 1.00 | 2.20 | 269.68 |
| opt/prefilter/rust-functions | 948 | 6807.78 ± 0.2% | not timed | not timed | 8991.19 ± 0.4% | 1877.96 ± 0.5% | not timed | not timed | 6785.42 ± 0.3% | | 1.00 | 0.76 | 3.63 |
| opt/reverse-anchored/word-end | 1 | 29629262.93 ± 0.1% | not timed | not timed | 21117841.50 ± 0.6% | 50.40 ± 0.2% | not timed | not timed | 29611536.54 ± 0.2% | | 1.00 | 1.40 | 587864.57 |
| opt/reverse-inner/holmes | 2593 | 9695.93 ± 0.5% | not timed | not timed | 9478.93 ± 0.8% | 23.95 ± 0.6% | not timed | not timed | 9669.33 ± 1.0% | | 1.00 | 1.02 | 404.83 |
| opt/reverse-inner/email | 47 | 35577.81 ± 2.7% | not timed | not timed | 44880.20 ± 1.0% | 32.17 ± 0.1% | not timed | not timed | 36109.77 ± 2.9% | | 0.99 | 0.79 | 1105.93 |
| opt/reverse-inner/factored-prefix | 3542 | 593.98 ± 0.5% | not timed | not timed | 597.66 ± 0.4% | 12.57 ± 0.3% | not timed | not timed | 595.12 ± 0.7% | | 1.00 | 0.99 | 47.25 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20327.08 ± 0.2% | not timed | not timed | 613.49 ± 0.4% | 75.04 ± 0.2% | not timed | not timed | 20444.43 ± 0.1% | | 0.99 | 33.13 | 270.90 |
| opt/reverse-inner/no-quadratic-forward | 0 | 671.04 ± 4.4% | not timed | not timed | 287.52 ± 0.1% | 24.85 ± 0.1% | not timed | not timed | 672.07 ± 4.4% | | 1.00 | 2.33 | 27.00 |
| opt/reverse-suffix/holmes | 4073 | 10282.71 ± 0.5% | not timed | not timed | 8421.00 ± 0.3% | 23.74 ± 1.6% | not timed | not timed | 10273.94 ± 0.2% | | 1.00 | 1.22 | 433.05 |
| opt/reverse-suffix/no-quadratic | 0 | 20444.11 ± 0.1% | not timed | not timed | 616.69 ± 0.1% | 74.97 ± 0.0% | not timed | not timed | 20605.86 ± 0.1% | | 0.99 | 33.15 | 272.71 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 161.54 ± 3.3% | not timed | not timed | 133.87 ± 0.4% | 13.33 ± 17.2% | not timed | not timed | 160.33 ± 2.4% | | 1.01 | 1.21 | 12.12 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 161.08 ± 2.6% | not timed | not timed | 131.35 ± 0.1% | 14.74 ± 17.4% | not timed | not timed | 161.28 ± 12.6% | | 1.00 | 1.23 | 10.93 |
| reported/i1095-word-repetition/unicode-search | 512 | 205.21 ± 24.3% | not timed | not timed | 0.55 ± 0.3% | 111.85 ± 6.9% | not timed | not timed | 204.69 ± 23.6% | | 1.00 | 375.50 | 1.83 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.39 ± 0.3% | not timed | not timed | 291.67 ± 0.0% | 103.33 ± 3.3% | not timed | not timed | 321.48 ± 0.2% | | 1.00 | 1.10 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10276.34 ± 0.6% | not timed | not timed | 4542.60 ± 0.6% | 11.51 ± 0.1% | not timed | not timed | 10315.19 ± 1.0% | | 1.00 | 2.26 | 893.04 |
| reported/i13-subset-regex/original-unicode | 4094 | 10237.67 ± 1.1% | not timed | not timed | 252.14 ± 3.1% | 11.52 ± 0.1% | not timed | not timed | 10269.38 ± 1.2% | | 1.00 | 40.60 | 888.82 |
| reported/i13-subset-regex/big-ascii | 1955 | 9752.50 ± 2.4% | not timed | not timed | 67.86 ± 3.5% | 9.85 ± 0.2% | not timed | not timed | 9745.46 ± 2.3% | | 1.00 | 143.72 | 989.96 |
| reported/i13-subset-regex/big-unicode | 1955 | 9739.97 ± 2.2% | not timed | not timed | 12.19 ± 54.9% | 9.84 ± 0.1% | not timed | not timed | 9804.90 ± 2.1% | | 0.99 | 799.06 | 989.78 |
| reported/i13-subset-regex/huge-ascii | 55 | 9253.88 ± 2.6% | not timed | not timed | 11.02 ± 0.0% | 8.77 ± 0.2% | not timed | not timed | 9273.71 ± 2.2% | | 1.00 | 840.04 | 1055.65 |
| reported/i13-subset-regex/huge-unicode | 55 | 9232.24 ± 2.4% | not timed | not timed | 10.99 ± 0.3% | 8.77 ± 0.2% | not timed | not timed | 9285.13 ± 2.2% | | 0.99 | 839.85 | 1052.75 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.1% | not timed | not timed | 11.10 ± 0.1% | 8.77 ± 0.0% | not timed | not timed | 5.88 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.87 ± 0.1% | not timed | not timed | 11.02 ± 0.4% | 8.76 ± 0.3% | not timed | not timed | 5.87 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 482.37 ± 0.5% | not timed | not timed | 104.18 ± 0.5% | 6.67 ± 0.2% | not timed | not timed | 481.74 ± 0.4% | | 1.00 | 4.63 | 72.35 |
| reported/i787-keywords/opt-ascii | 5674 | 482.30 ± 0.6% | not timed | not timed | 276.31 ± 0.2% | 10.31 ± 0.1% | not timed | not timed | 482.31 ± 0.2% | | 1.00 | 1.75 | 46.76 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.1% | not timed | not timed | 4.98 ± 0.2% | 0.05 ± 0.2% | not timed | not timed | 7.17 ± 0.3% | | 1.00 | 1.44 | 145.00 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.3% | not timed | not timed | 2.75 ± 0.1% | 0.01 ± 0.1% | not timed | not timed | 3.43 ± 0.3% | | 1.00 | 1.25 | 269.08 |
| slow/quadratic-haystack-1x | 100 | 22.19 ± 6.0% | not timed | not timed | 10.08 ± 0.4% | 1.02 ± 13.2% | not timed | not timed | 22.25 ± 1.6% | | 1.00 | 2.20 | 21.83 |
| slow/quadratic-haystack-2x | 200 | 19.90 ± 1.1% | not timed | not timed | 5.55 ± 0.1% | 0.55 ± 0.5% | not timed | not timed | 19.90 ± 7.3% | | 1.00 | 3.58 | 36.35 |
| unicode/codepoints/any-one | 1112064 | 292.07 ± 0.3% | not timed | not timed | 175.86 ± 0.1% | 18.61 ± 14.6% | not timed | not timed | 293.06 ± 0.4% | | 1.00 | 1.66 | 15.70 |
| unicode/codepoints/any-all | 4382592 | 292.11 ± 0.4% | not timed | not timed | 246.82 ± 0.2% | 117.33 ± 0.1% | not timed | not timed | 292.37 ± 0.4% | | 1.00 | 1.18 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.73 ± 1.0% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 604.40 ± 0.9% | not timed | not timed | 616.17 ± 0.2% | 135.29 ± 0.3% | not timed | not timed | 604.27 ± 0.2% | | 1.00 | 0.98 | 4.47 |
| unicode/overlapping-words/ascii | 6156 | 45.09 ± 0.3% | not timed | not timed | 39.03 ± 0.1% | 3.96 ± 0.9% | not timed | not timed | 45.07 ± 0.2% | | 1.00 | 1.16 | 11.39 |
| unicode/overlapping-words/english | 6156 | 20.06 ± 2.5% | not timed | not timed | 3.00 ± 0.1% | 2.35 ± 0.0% | not timed | not timed | 18.17 ± 0.2% | | 1.10 | 6.69 | 8.52 |
| unicode/overlapping-words/russian | 5710 | 9.86 ± 5.2% | not timed | not timed | 2.85 ± 0.3% | 6.25 ± 10.9% | not timed | not timed | 9.02 ± 0.2% | | 1.09 | 3.45 | 1.58 |
| unicode/word/boundary-any-english | 450561 | 125.97 ± 2.2% | not timed | not timed | 83.33 ± 0.2% | 11.27 ± 13.4% | not timed | not timed | 125.96 ± 0.9% | | 1.00 | 1.51 | 11.18 |
| unicode/word/boundary-long-english | 3466 | 606.83 ± 0.2% | not timed | not timed | 605.47 ± 0.1% | 32.33 ± 0.9% | not timed | not timed | 607.00 ± 0.4% | | 1.00 | 1.00 | 18.77 |
| unicode/word/around-holmes-english | 27 | 18186.45 ± 0.3% | not timed | not timed | 19509.75 ± 0.8% | 22.06 ± 1.1% | not timed | not timed | 18180.69 ± 0.2% | | 1.00 | 0.93 | 824.28 |
| wild/bibleref/long | 874 | 566.89 ± 0.2% | not timed | not timed | 584.55 ± 0.2% | 6.84 ± 0.1% | not timed | not timed | 566.79 ± 0.4% | | 1.00 | 0.97 | 82.87 |
| wild/bibleref/short | 30 | 27.97 ± 1.7% | not timed | not timed | 31.06 ± 0.4% | 14.26 ± 8.6% | not timed | not timed | 27.79 ± 5.4% | | 1.01 | 0.90 | 1.96 |
| wild/bibleref/line | 874 | 394.31 ± 1.7% | not timed | not timed | 217.98 ± 0.2% | 9.21 ± 8.5% | not timed | not timed | 393.08 ± 0.1% | | 1.00 | 1.81 | 42.83 |
| wild/caddy/caddy | 6 | 413.25 ± 1.8% | not timed | not timed | 242.64 ± 0.1% | 68.33 ± 12.0% | not timed | not timed | 413.37 ± 0.2% | | 1.00 | 1.70 | 6.05 |
| wild/dot-star-capture/rust-src-tools | 6 | 1056.00 ± 0.3% | not timed | not timed | 344.67 ± 0.3% | 13.49 ± 0.1% | not timed | not timed | 1056.51 ± 0.6% | | 1.00 | 3.06 | 78.26 |
| wild/ruff/noqa | 84 | 442.03 ± 0.3% | not timed | not timed | 476.60 ± 0.1% | 19.51 ± 2.2% | not timed | not timed | 441.13 ± 0.1% | | 1.00 | 0.93 | 22.65 |
| wild/ruff/unnecessary-coding-comment | 16 | 981.93 ± 0.4% | not timed | not timed | 704.18 ± 0.2% | 136.57 ± 10.9% | not timed | not timed | 982.71 ± 0.4% | | 1.00 | 1.39 | 7.19 |
| wild/ruff/string-quote-prefix | 2972 | 1417.05 ± 0.6% | not timed | not timed | 439.99 ± 0.3% | 317.76 ± 25.4% | not timed | not timed | 1416.09 ± 0.6% | | 1.00 | 3.22 | 4.46 |
| wild/ruff/space-around-operator | 1224378 | 223.07 ± 1.7% | not timed | not timed | 187.09 ± 0.1% | 18.43 ± 1.7% | not timed | not timed | 223.28 ± 1.8% | | 1.00 | 1.19 | 12.10 |
| wild/ruff/shebang | 282 | 1019.11 ± 0.5% | not timed | not timed | 329.98 ± 0.1% | 118.52 ± 9.2% | not timed | not timed | 1018.44 ± 1.1% | | 1.00 | 3.09 | 8.60 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13539.93 ± 0.4% | not timed | not timed | 13840.63 ± 0.3% | 6914.91 ± 0.7% | not timed | not timed | 13532.97 ± 0.1% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12883.18 ± 0.3% | not timed | not timed | 13458.12 ± 0.2% | 6385.51 ± 0.6% | not timed | not timed | 12851.28 ± 0.3% | | 1.00 | 0.96 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12669.60 ± 0.2% | not timed | not timed | 13694.20 ± 0.4% | 6615.81 ± 0.9% | not timed | not timed | 12680.65 ± 0.3% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9745.93 ± 0.4% | not timed | not timed | 13636.42 ± 0.4% | 6694.63 ± 1.1% | not timed | not timed | 9737.66 ± 0.4% | | 1.00 | 0.71 | 1.46 |
| wild/url/search | 234965 | 466.06 ± 0.6% | not timed | not timed | 65.92 ± 0.8% | 2.23 ± 0.6% | not timed | not timed | 464.79 ± 0.6% | | 1.00 | 7.07 | 208.97 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 1.5% | not timed | not timed | 0.01 ± 0.5% | 0.01 ± 16.5% | not timed | not timed | 0.03 ± 39.6% | | 0.99 | 3.02 | 3.47 |
| dictionary/compile/english-15 | 1 | 0.34 ± 20.9% | not timed | not timed | 0.07 ± 0.6% | 0.10 ± 10.5% | not timed | not timed | 0.34 ± 3.8% | | 1.00 | 4.90 | 3.30 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 1.9% | not timed | not timed | 0.02 ± 2.0% | 36.38 ± 10.7% | not timed | not timed | 0.22 ± 3.2% | | 1.02 | 11.95 | 0.0063 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.34 ± 4.7% | not timed | not timed | 11.58 ± 0.6% | 55.51 ± 20.8% | not timed | not timed | 46.38 ± 1.9% | | 1.00 | 4.00 | 0.83 |
| reported/i787-keywords/compile | 1 | 35.79 ± 17.1% | not timed | not timed | 2.11 ± 0.7% | 17.13 ± 21.5% | not timed | not timed | 35.75 ± 2.7% | | 1.00 | 16.99 | 2.09 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 365.38 ± 2.3% | not timed | not timed | 128.78 ± 0.2% | 558.88 ± 24.8% | not timed | not timed | 368.80 ± 3.2% | | 0.99 | 2.84 | 0.65 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.27 ± 2.3% | not timed | not timed | 4.11 ± 1.0% | 45.06 ± 15.8% | not timed | not timed | 45.37 ± 1.8% | | 1.00 | 11.03 | 1.00 |
| unicode/compile/one-letter | 53 | 6.41 ± 11.6% | not timed | not timed | 4.56 ± 0.5% | 67.03 ± 10.7% | not timed | not timed | 6.55 ± 7.2% | | 0.98 | 1.40 | 0.0956 |
| unicode/compile/fifty-letters | 1 | 1.01 ± 12.8% | not timed | not timed | 0.10 ± 0.6% | 67.84 ± 17.5% | not timed | not timed | 1.02 ± 2.4% | | 0.99 | 10.09 | 0.0148 |
| unicode/compile/fifty-letters-ascii | 1 | 224.39 ± 3.0% | not timed | not timed | 52.26 ± 0.4% | 205.87 ± 36.4% | not timed | not timed | 225.68 ± 5.2% | | 0.99 | 4.29 | 1.09 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 350.92 ± 2.0% | not timed | not timed | 46.86 ± 0.6% | 686.27 ± 24.6% | not timed | not timed | 355.81 ± 15.9% | | 0.99 | 7.49 | 0.51 |
| unicode/compile/match-every-line-ascii | 4 | 605.38 ± 16.9% | not timed | not timed | 132.82 ± 0.2% | 672.39 ± 30.6% | not timed | not timed | 623.73 ± 1.4% | | 0.97 | 4.56 | 0.90 |
| unicode/compile/negated-class-matches-codepoint | 1 | 307.75 ± 2.9% | not timed | not timed | 50.95 ± 0.3% | 1242.13 ± 12.2% | not timed | not timed | 310.60 ± 2.5% | | 0.99 | 6.04 | 0.25 |
| wild/bibleref/compile | 3 | 5.77 ± 1.9% | not timed | not timed | 1.95 ± 0.3% | 31.56 ± 3.7% | not timed | not timed | 5.79 ± 3.3% | | 1.00 | 2.95 | 0.18 |
| wild/url/compile | 1 | 0.48 ± 14.2% | not timed | not timed | 0.14 ± 0.8% | 0.46 ± 36.7% | not timed | not timed | 0.55 ± 13.7% | | 0.87 | 3.30 | 1.03 |

