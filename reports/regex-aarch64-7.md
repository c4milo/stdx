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
| literal: a word | 217 | 21737.10 ± 0.1% | 12564.61 ± 0.2% | 35.06 ± 0.2% | 19136.94 ± 0.2% | 12163.71 ± 2.7% | 20.68 ± 0.3% | 122.80 ± 0.2% | 21746.25 ± 0.1% | 1.73 | 1.00 | 1.14 | 1.79 |
| literal: a word that is not there | 0 | 24682.29 ± 0.1% | 11887.26 ± 0.3% | 35.21 ± 0.7% | 20382.60 ± 0.0% | 28748.61 ± 0.1% | 20.51 ± 0.0% | 117.99 ± 0.3% | 24670.32 ± 0.1% | 2.08 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7105.77 ± 0.5% | 2178.18 ± 2.1% | 18.01 ± 0.6% | 3839.39 ± 0.3% | 29.80 ± 3.4% | 5.98 ± 0.1% | 8.87 ± 1.8% | 7103.96 ± 0.9% | 3.26 | 1.00 | 1.85 | 238.45 |
| literal: a word in any case | 217 | 14234.60 ± 0.1% | 2337.10 ± 2.0% | 26.04 ± 0.7% | 3844.24 ± 0.1% | 56.36 ± 0.2% | refused | differs | 14236.46 ± 0.0% | 6.09 | 1.00 | 3.70 | 252.56 |
| literal: an href attribute | 33 | 19090.92 ± 0.4% | 625.13 ± 0.6% | 33.56 ± 0.3% | 18132.28 ± 0.9% | 2433.50 ± 2.5% | 15.69 ± 0.5% | 110.65 ± 0.3% | 19099.89 ± 0.1% | 30.54 | 1.00 | 1.05 | 7.85 |
| literal: a word, second text | 123 | 22725.21 ± 0.1% | 6137.11 ± 2.5% | 35.03 ± 0.3% | 18941.80 ± 0.2% | 9667.80 ± 6.1% | 23.15 ± 0.2% | 108.31 ± 0.1% | 22714.28 ± 0.2% | 3.70 | 1.00 | 1.20 | 2.35 |
| class: two capitalized words | 1331 | 1271.06 ± 0.8% | 626.71 ± 0.4% | 33.13 ± 0.3% | 569.87 ± 0.4% | 51.58 ± 12.5% | 17.11 ± 0.2% | 97.60 ± 0.1% | 1271.63 ± 1.5% | 2.03 | 1.00 | 2.23 | 24.64 |
| class: a word that ends in ing | 3399 | 594.55 ± 0.2% | 593.85 ± 0.2% | 23.55 ± 0.3% | 533.88 ± 0.0% | 37.66 ± 3.3% | 9.34 ± 0.1% | 27.91 ± 0.4% | 595.76 ± 0.4% | 1.00 | 1.00 | 1.11 | 15.79 |
| class: a word in capitals | 2332 | 1787.46 ± 1.4% | 623.53 ± 0.2% | 34.53 ± 0.1% | 561.04 ± 0.3% | 55.23 ± 3.0% | 19.65 ± 0.3% | 119.88 ± 1.2% | 1794.42 ± 0.9% | 2.87 | 1.00 | 3.19 | 32.36 |
| class: a number | 8288 | 3508.29 ± 0.4% | 843.98 ± 0.1% | 34.49 ± 0.3% | 1978.59 ± 0.2% | 51.84 ± 16.3% | 0.66 ± 0.1% | 84.70 ± 0.5% | 3513.09 ± 0.9% | 4.16 | 1.00 | 1.77 | 67.68 |
| class: two capitalized words, second text | 5359 | 542.79 ± 0.6% | 545.52 ± 0.4% | 30.34 ± 0.3% | 477.03 ± 0.2% | 43.60 ± 17.4% | 19.03 ± 0.1% | 89.74 ± 0.5% | 544.56 ± 1.2% | 0.99 | 1.00 | 1.14 | 12.45 |
| other: a word between two words | 6104 | 798.20 ± 0.3% | 627.92 ± 0.3% | 30.31 ± 0.1% | 781.15 ± 0.5% | 137.71 ± 4.8% | 13.18 ± 0.1% | 99.24 ± 0.1% | 800.69 ± 0.6% | 1.27 | 1.00 | 1.02 | 5.80 |
| other: a number before a unit, second text | 1481 | 7757.15 ± 0.3% | 1374.01 ± 0.3% | 33.33 ± 0.2% | 7546.46 ± 0.3% | 52.41 ± 12.5% | 20.34 ± 0.1% | 93.22 ± 1.8% | 7701.46 ± 2.4% | 5.65 | 1.01 | 1.03 | 148.02 |
| other: a heading's start tag | 110 | 16140.06 ± 0.1% | 754.12 ± 0.4% | 34.43 ± 0.2% | 1770.72 ± 0.6% | 1670.37 ± 7.3% | 19.12 ± 0.5% | 123.88 ± 0.0% | 16148.99 ± 0.2% | 21.40 | 1.00 | 9.11 | 9.66 |
| other: a whole word | 217 | 18873.41 ± 0.3% | 622.44 ± 0.6% | 35.03 ± 0.3% | 16153.85 ± 0.4% | 65.60 ± 0.2% | 17.48 ± 0.1% | 77.20 ± 0.1% | 18893.30 ± 0.1% | 30.32 | 1.00 | 1.17 | 287.69 |
| other: a line's first word, second text | 3716 | 3134.26 ± 2.4% | 617.43 ± 1.2% | 39.26 ± 0.7% | 2300.59 ± 1.2% | 85.69 ± 5.0% | refused | refused | 3187.62 ± 2.7% | 5.08 | 0.98 | 1.36 | 36.58 |
| other: fourteen octets before an x | 87 | 28664.17 ± 0.6% | 329.53 ± 0.1% | 10.14 ± 0.2% | 4436.42 ± 0.2% | 13.30 ± 0.2% | differs | 25.70 ± 1.0% | 28672.85 ± 0.2% | 86.98 | 1.00 | 6.46 | 2155.18 |
| other: a Greek word | 21815 | 543.40 ± 0.3% | 414.24 ± 0.1% | 47.71 ± 0.2% | 301.30 ± 0.4% | 68.40 ± 8.3% | differs | refused | 545.68 ± 0.4% | 1.31 | 1.00 | 1.80 | 7.94 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.61 ± 0.3% | 33.29 ± 0.1% | 1.30 ± 0.3% | 19.00 ± 0.2% | 3.44 ± 0.3% | differs | 5.65 ± 0.7% | 33.59 ± 0.4% | 1.01 | 1.00 | 1.77 | 9.76 |
| a UUID | 32895 | 27.99 ± 0.2% | 28.32 ± 0.2% | 1.08 ± 0.3% | 14.42 ± 0.2% | 3.50 ± 0.2% | 0.81 ± 0.1% | 4.63 ± 0.8% | 28.26 ± 0.4% | 0.99 | 0.99 | 1.94 | 8.00 |
| an IPv4 address | 33176 | 44.54 ± 0.3% | 44.78 ± 0.3% | 2.94 ± 0.1% | 28.03 ± 0.3% | 8.37 ± 0.1% | differs | 5.95 ± 0.4% | 44.67 ± 0.5% | 0.99 | 1.00 | 1.59 | 5.32 |
| a date and time | 32954 | 39.00 ± 0.2% | 39.24 ± 0.4% | 2.15 ± 0.1% | 20.80 ± 0.2% | 9.19 ± 2.8% | 1.37 ± 0.0% | 9.64 ± 1.2% | 39.18 ± 0.6% | 0.99 | 1.00 | 1.88 | 4.24 |
| a field path | 32606 | 37.45 ± 0.2% | 37.62 ± 0.2% | 1.48 ± 0.1% | 22.52 ± 0.1% | 4.32 ± 0.3% | differs | 3.93 ± 0.6% | 37.62 ± 0.5% | 1.00 | 1.00 | 1.66 | 8.67 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 14.48 ± 0.2% | 14.51 ± 0.3% | 14.50 ± 0.2% | 13.82 ± 0.1% | 6.60 ± 1.8% | 1.03 ± 1.4% | none | 14.49 ± 0.1% | 1.00 | 1.00 | 1.05 | 2.20 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 238.93 ± 0.8% | 239.61 ± 0.6% | 282.14 ± 0.3% | 109.04 ± 0.7% | 283.88 ± 1.5% | 577.82 ± 1.5% | 4542.99 ± 3.7% | 238.90 ± 0.7% | 1.00 | 1.00 | 2.19 | 0.84 |
| a UUID | 62 | 162.99 ± 0.4% | 163.11 ± 0.5% | 182.11 ± 0.4% | 55.85 ± 0.5% | 133.19 ± 2.0% | 211.19 ± 1.1% | 5848.17 ± 1.8% | 163.00 ± 0.4% | 1.00 | 1.00 | 2.92 | 1.22 |
| an IPv4 address | 29 | 479.18 ± 0.9% | 478.17 ± 0.6% | 692.60 ± 0.1% | 95.61 ± 0.2% | 177.75 ± 1.1% | 367.25 ± 0.3% | 10097.50 ± 0.4% | 478.16 ± 0.5% | 1.00 | 1.00 | 5.01 | 2.70 |
| a date and time | 56 | 318.02 ± 0.3% | 318.32 ± 0.2% | 398.19 ± 0.2% | 90.55 ± 2.3% | 186.25 ± 1.8% | 381.84 ± 1.3% | 7033.44 ± 3.2% | 317.66 ± 0.4% | 1.00 | 1.00 | 3.51 | 1.71 |
| a field path | 39 | 235.92 ± 0.6% | 235.74 ± 0.2% | 277.02 ± 0.5% | 101.54 ± 0.2% | 266.06 ± 1.4% | 597.17 ± 2.8% | 5911.26 ± 0.8% | 235.76 ± 0.5% | 1.00 | 1.00 | 2.32 | 0.89 |
| literal: a word | 7 | 624.00 ± 1.2% | 663.11 ± 0.5% | 1147.86 ± 0.2% | 633.05 ± 0.3% | 835.73 ± 1.8% | 1153.52 ± 0.4% | 33711.60 ± 1.1% | 623.70 ± 1.1% | 0.94 | 1.00 | 0.99 | 0.75 |
| literal: a word that is not there | 8 | 593.23 ± 0.3% | 637.09 ± 0.7% | 1067.48 ± 0.1% | 574.84 ± 0.3% | 796.30 ± 0.8% | 1086.82 ± 0.4% | 33131.75 ± 0.1% | 593.80 ± 0.2% | 0.93 | 1.00 | 1.03 | 0.74 |
| literal: one of four words | 26 | 252.48 ± 0.2% | 392.77 ± 0.2% | 525.97 ± 0.1% | 54.74 ± 0.6% | 318.75 ± 1.2% | 419.64 ± 0.2% | 22599.13 ± 0.6% | 252.44 ± 0.1% | 0.64 | 1.00 | 4.61 | 0.79 |
| literal: a word in any case | 11 | 485.10 ± 1.0% | 514.03 ± 0.5% | 771.57 ± 0.2% | 17.69 ± 0.3% | 876.57 ± 1.1% | refused | 29432.22 ± 0.5% | 484.29 ± 1.9% | 0.94 | 1.00 | 27.42 | 0.55 |
| literal: an href attribute | 12 | 340.48 ± 0.2% | 348.30 ± 0.5% | 452.99 ± 0.4% | 43.80 ± 0.8% | 637.86 ± 1.5% | 963.95 ± 1.1% | 26781.63 ± 0.1% | 340.44 ± 0.2% | 0.98 | 1.00 | 7.77 | 0.53 |
| literal: a word, second text | 10 | 543.79 ± 0.9% | 587.30 ± 0.7% | 934.85 ± 0.1% | 538.08 ± 1.3% | 701.46 ± 1.5% | 990.60 ± 0.5% | 32085.66 ± 0.3% | 544.04 ± 0.3% | 0.93 | 1.00 | 1.01 | 0.78 |
| class: two capitalized words | 23 | 495.33 ± 0.5% | 532.30 ± 0.6% | 794.70 ± 0.2% | 129.10 ± 0.1% | 668.54 ± 2.2% | 900.15 ± 1.0% | 7827.27 ± 0.2% | 495.56 ± 0.2% | 0.93 | 1.00 | 3.84 | 0.74 |
| class: a word that ends in ing | 9 | 590.44 ± 0.3% | 660.17 ± 0.4% | 1165.72 ± 0.1% | 168.96 ± 0.6% | 978.38 ± 2.5% | 1395.23 ± 0.3% | 20479.84 ± 1.6% | 590.48 ± 0.3% | 0.89 | 1.00 | 3.49 | 0.60 |
| class: a word in capitals | 16 | 558.98 ± 0.1% | 597.83 ± 0.7% | 1020.21 ± 0.1% | 173.68 ± 0.8% | 961.34 ± 2.5% | 1276.93 ± 0.5% | 10412.61 ± 3.0% | 559.17 ± 0.1% | 0.94 | 1.00 | 3.22 | 0.58 |
| class: a number | 6 | 692.29 ± 1.8% | 751.71 ± 1.1% | 1514.03 ± 0.5% | 47.52 ± 0.3% | 1795.12 ± 29.0% | 2207.22 ± 0.7% | 29622.13 ± 0.1% | 691.03 ± 1.1% | 0.92 | 1.00 | 14.57 | 0.39 |
| class: two capitalized words, second text | 23 | 495.29 ± 0.6% | 532.08 ± 0.3% | 794.72 ± 0.3% | 128.00 ± 1.1% | 671.25 ± 2.7% | 916.46 ± 2.5% | 7761.81 ± 3.6% | 495.52 ± 0.1% | 0.93 | 1.00 | 3.87 | 0.74 |
| other: a word between two words | 13 | 552.41 ± 0.2% | 568.10 ± 0.4% | 885.55 ± 0.2% | 168.17 ± 0.8% | 648.14 ± 4.3% | 1002.87 ± 0.3% | 18788.75 ± 2.6% | 552.82 ± 0.9% | 0.97 | 1.00 | 3.28 | 0.85 |
| other: a number before a unit, second text | 15 | 424.98 ± 0.2% | 462.97 ± 0.6% | 669.18 ± 0.4% | 45.06 ± 0.3% | 828.29 ± 9.8% | 1120.76 ± 1.7% | 20335.96 ± 4.0% | 425.10 ± 0.3% | 0.92 | 1.00 | 9.43 | 0.51 |
| other: a heading's start tag | 13 | 359.75 ± 0.7% | 363.75 ± 0.2% | 480.43 ± 0.5% | 42.77 ± 0.6% | 806.30 ± 1.0% | 1092.84 ± 0.4% | 23527.01 ± 0.3% | 360.07 ± 0.3% | 0.99 | 1.00 | 8.41 | 0.45 |
| other: a whole word | 11 | 567.22 ± 0.7% | 595.42 ± 0.7% | 955.08 ± 0.5% | 153.11 ± 0.5% | 739.66 ± 0.6% | 1043.38 ± 0.4% | 33923.58 ± 0.4% | 567.45 ± 0.3% | 0.95 | 1.00 | 3.70 | 0.77 |
| other: a line's first word, second text | 17 | 575.69 ± 0.1% | 608.00 ± 1.4% | 1012.52 ± 0.2% | 165.06 ± 0.3% | 912.06 ± 1.1% | refused | refused | 576.21 ± 0.5% | 0.95 | 1.00 | 3.49 | 0.63 |
| other: fourteen octets before an x | 16 | 126.00 ± 0.2% | 169.52 ± 0.3% | 196.33 ± 0.8% | 16.26 ± 2.0% | 588.02 ± 1.0% | 506.38 ± 0.6% | 16478.46 ± 0.9% | 126.19 ± 0.5% | 0.74 | 1.00 | 7.75 | 0.21 |
| other: a Greek word | 8 | 460.47 ± 0.3% | 640.23 ± 0.5% | 1143.86 ± 0.5% | 53.71 ± 0.2% | 1810.18 ± 1.9% | 2114.60 ± 0.4% | refused | 461.33 ± 0.4% | 0.72 | 1.00 | 8.57 | 0.25 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22291.79 ± 0.4% | not timed | not timed | 17732.32 ± 0.1% | 3157.65 ± 22.3% | not timed | not timed | 22316.54 ± 0.2% | | 1.00 | 1.26 | 7.06 |
| 01-literal/sherlock-casei-en | 522 | 14031.76 ± 0.2% | not timed | not timed | 3619.00 ± 0.2% | 41.93 ± 0.2% | not timed | not timed | 14034.75 ± 0.1% | | 1.00 | 3.88 | 334.69 |
| 01-literal/sherlock-ru | 724 | 22307.43 ± 0.2% | not timed | not timed | 17938.97 ± 0.1% | 1926.69 ± 5.4% | not timed | not timed | 22295.49 ± 0.3% | | 1.00 | 1.24 | 11.58 |
| 01-literal/sherlock-casei-ru | 746 | 6182.90 ± 0.4% | not timed | not timed | 3396.53 ± 0.6% | 42.58 ± 0.1% | not timed | not timed | 6183.29 ± 0.2% | | 1.00 | 1.82 | 145.22 |
| 01-literal/sherlock-zh | 30 | 22963.43 ± 0.1% | not timed | not timed | 19821.40 ± 0.1% | 3053.94 ± 45.1% | not timed | not timed | 22969.29 ± 0.2% | | 1.00 | 1.16 | 7.52 |
| 02-literal-alternate/sherlock-en | 714 | 6907.09 ± 0.4% | not timed | not timed | 3808.89 ± 0.1% | 22.53 ± 10.2% | not timed | not timed | 6909.48 ± 0.4% | | 1.00 | 1.81 | 306.58 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2534.01 ± 15.5% | not timed | not timed | 796.16 ± 0.4% | 14.29 ± 0.2% | not timed | not timed | 2547.25 ± 8.4% | | 0.99 | 3.18 | 177.28 |
| 02-literal-alternate/sherlock-ru | 899 | 5841.95 ± 0.8% | not timed | not timed | 3153.18 ± 0.6% | 29.94 ± 0.1% | not timed | not timed | 5778.70 ± 0.3% | | 1.01 | 1.85 | 195.09 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2161.01 ± 4.9% | not timed | not timed | 1277.56 ± 0.5% | 11.92 ± 0.4% | not timed | not timed | 2217.10 ± 4.1% | | 0.97 | 1.69 | 181.31 |
| 02-literal-alternate/sherlock-zh | 207 | 7626.94 ± 0.0% | not timed | not timed | 3969.58 ± 0.1% | 41.93 ± 0.2% | not timed | not timed | 7629.44 ± 0.1% | | 1.00 | 1.92 | 181.91 |
| 03-date/ascii | 111817 | 142.70 ± 0.8% | not timed | not timed | 106.74 ± 0.2% | 0.30 ± 3.6% | not timed | not timed | 142.56 ± 0.5% | | 1.00 | 1.34 | 475.98 |
| 04-ruff-noqa/real | 84 | 546.02 ± 0.2% | not timed | not timed | 497.12 ± 0.3% | 23.93 ± 1.0% | not timed | not timed | 546.69 ± 0.4% | | 1.00 | 1.10 | 22.81 |
| 04-ruff-noqa/tweaked | 44 | 1044.91 ± 0.6% | not timed | not timed | 504.47 ± 0.2% | 466.35 ± 1.6% | not timed | not timed | 1042.73 ± 0.2% | | 1.00 | 2.07 | 2.24 |
| 05-lexer-veryl/single | 124800 | 7.04 ± 1.5% | not timed | not timed | 6.46 ± 0.3% | 0.31 ± 7.1% | not timed | not timed | 7.08 ± 0.4% | | 0.99 | 1.09 | 23.04 |
| 06-cloud-flare-redos/original | 107 | 470.14 ± 0.2% | not timed | not timed | 232.90 ± 0.1% | 29.34 ± 0.2% | not timed | not timed | 470.17 ± 0.1% | | 1.00 | 2.02 | 16.02 |
| 06-cloud-flare-redos/simplified-short | 102 | 471.31 ± 0.0% | not timed | not timed | 239.30 ± 0.1% | 31.26 ± 0.2% | not timed | not timed | 469.05 ± 0.1% | | 1.00 | 1.97 | 15.08 |
| 06-cloud-flare-redos/simplified-long | 10000 | 571.92 ± 0.4% | not timed | not timed | 267.07 ± 0.0% | 32.86 ± 0.1% | not timed | not timed | 573.11 ± 0.2% | | 1.00 | 2.14 | 17.40 |
| 07-unicode-character-data/parse-line | 558784 | 298.93 ± 1.5% | not timed | not timed | 200.52 ± 0.2% | 56.91 ± 5.0% | not timed | not timed | 299.13 ± 1.2% | | 1.00 | 1.49 | 5.25 |
| 08-words/all-english | 56691 | 143.01 ± 1.0% | not timed | not timed | 86.38 ± 0.4% | 16.25 ± 2.0% | not timed | not timed | 143.20 ± 1.0% | | 1.00 | 1.66 | 8.80 |
| 08-words/long-english | 839 | 638.34 ± 0.3% | not timed | not timed | 579.86 ± 0.3% | 42.46 ± 0.4% | not timed | not timed | 640.07 ± 0.2% | | 1.00 | 1.10 | 15.03 |
| 09-aws-keys/full | 0 | 1088.35 ± 0.2% | not timed | not timed | 522.72 ± 0.2% | 76.87 ± 3.5% | not timed | not timed | 1087.53 ± 0.1% | | 1.00 | 2.08 | 14.16 |
| 09-aws-keys/quick | 0 | 1249.18 ± 7.6% | not timed | not timed | 1084.85 ± 0.1% | 530.47 ± 28.2% | not timed | not timed | 1250.95 ± 54.5% | | 1.00 | 1.15 | 2.35 |
| 10-bounded-repeat/letters-en | 1833 | 689.38 ± 2.6% | not timed | not timed | 581.42 ± 1.7% | 27.08 ± 0.4% | not timed | not timed | 694.35 ± 1.4% | | 0.99 | 1.19 | 25.45 |
| 10-bounded-repeat/letters-ru | 3475 | 561.14 ± 4.6% | not timed | not timed | 525.23 ± 6.8% | 27.77 ± 27.0% | not timed | not timed | 553.66 ± 2.2% | | 1.01 | 1.07 | 20.21 |
| 10-bounded-repeat/context | 53 | 137.79 ± 2.3% | not timed | not timed | 80.52 ± 0.7% | 26.54 ± 0.6% | not timed | not timed | 138.17 ± 2.3% | | 1.00 | 1.71 | 5.19 |
| 10-bounded-repeat/capitals | 11 | 654.66 ± 6.6% | not timed | not timed | 597.16 ± 0.5% | 46.44 ± 0.2% | not timed | not timed | 657.83 ± 6.7% | | 1.00 | 1.10 | 14.10 |
| 11-unstructured-to-json/extract | 600 | 113.80 ± 0.6% | not timed | not timed | 86.10 ± 0.2% | 58.92 ± 0.9% | not timed | not timed | 113.26 ± 0.6% | | 1.00 | 1.32 | 1.93 |
| 12-dictionary/single | 1 | 583.45 ± 1.4% | not timed | not timed | 539.62 ± 0.3% | 0.59 ± 0.3% | not timed | not timed | 582.74 ± 1.8% | | 1.00 | 1.08 | 983.09 |
| 14-quadratic/1x | 100 | 33.35 ± 0.0% | not timed | not timed | 12.42 ± 0.0% | 1.18 ± 1.5% | not timed | not timed | 33.02 ± 0.0% | | 1.01 | 2.69 | 28.34 |
| 14-quadratic/2x | 200 | 30.68 ± 0.2% | not timed | not timed | 6.16 ± 0.1% | 0.64 ± 0.2% | not timed | not timed | 30.43 ± 0.2% | | 1.01 | 4.98 | 47.99 |
| 14-quadratic/10x | 1000 | 17.78 ± 0.2% | not timed | not timed | 1.21 ± 0.1% | 0.14 ± 1.2% | not timed | not timed | 17.73 ± 0.9% | | 1.00 | 14.67 | 129.98 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.37 ± 0.9% | not timed | not timed | 0.39 ± 0.7% | 0.75 ± 1.4% | not timed | not timed | 1.37 ± 0.1% | | 1.00 | 3.51 | 1.83 |
| 04-ruff-noqa/compile-real | 1 | 115.98 ± 1.0% | not timed | not timed | 15.98 ± 0.5% | 190.27 ± 1.4% | not timed | not timed | 116.11 ± 0.3% | | 1.00 | 7.26 | 0.61 |
| 05-lexer-veryl/compile-single | 1 | 16.80 ± 0.3% | not timed | not timed | 3.11 ± 0.6% | 8.93 ± 2.9% | not timed | not timed | 16.83 ± 1.2% | | 1.00 | 5.40 | 1.88 |
| 07-unicode-character-data/compile | 1 | 134.62 ± 1.0% | not timed | not timed | 32.05 ± 0.5% | 49.68 ± 0.7% | not timed | not timed | 134.25 ± 1.2% | | 1.00 | 4.20 | 2.71 |
| 09-aws-keys/compile-full | 1 | 65.63 ± 0.2% | not timed | not timed | 9.56 ± 0.6% | 31.86 ± 0.7% | not timed | not timed | 65.63 ± 0.2% | | 1.00 | 6.86 | 2.06 |
| 09-aws-keys/compile-quick | 1 | 211.51 ± 0.6% | not timed | not timed | 56.86 ± 0.4% | 179.97 ± 0.7% | not timed | not timed | 210.84 ± 0.1% | | 1.00 | 3.72 | 1.18 |
| 10-bounded-repeat/compile-context | 1 | 82.11 ± 0.8% | not timed | not timed | 12.53 ± 0.2% | 21.37 ± 2.4% | not timed | not timed | 81.75 ± 1.6% | | 1.00 | 6.55 | 3.84 |
| 10-bounded-repeat/compile-capitals | 1 | 98.90 ± 0.5% | not timed | not timed | 9.16 ± 0.4% | 31.32 ± 2.1% | not timed | not timed | 98.96 ± 0.3% | | 1.00 | 10.80 | 3.16 |
| 11-unstructured-to-json/compile | 1 | 204.32 ± 0.4% | not timed | not timed | 51.10 ± 0.3% | 93.49 ± 1.4% | not timed | not timed | 202.82 ± 0.7% | | 1.01 | 4.00 | 2.19 |
| 12-dictionary/compile-single | 1 | 0.41 ± 2.5% | not timed | not timed | 0.08 ± 7.3% | 0.12 ± 18.3% | not timed | not timed | 0.41 ± 1.2% | | 1.00 | 5.28 | 3.47 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 10.19 ± 0.8% | not timed | not timed | 7.67 ± 0.2% | 0.70 ± 14.4% | not timed | not timed | 10.26 ± 0.4% | | 0.99 | 1.33 | 14.50 |
| dictionary/search/english-10 | 690 | 466.79 ± 6.5% | not timed | not timed | 249.12 ± 2.7% | 0.01 ± 0.6% | not timed | not timed | 479.57 ± 6.9% | | 0.97 | 1.87 | 40511.54 |
| dictionary/search/english-15 | 15 | 582.32 ± 1.7% | not timed | not timed | 540.21 ± 0.4% | 0.55 ± 0.1% | not timed | not timed | 582.65 ± 1.6% | | 1.00 | 1.08 | 1068.16 |
| folly/awyer-inn-busted | 1 | 32981.34 ± 0.3% | not timed | not timed | 149.20 ± 0.0% | 58.68 ± 0.1% | not timed | not timed | 32991.45 ± 0.3% | | 1.00 | 221.06 | 562.09 |
| folly/literal-never-match-rare | 0 | 24468.24 ± 1.4% | not timed | not timed | 20299.19 ± 0.4% | 38384.06 ± 1.5% | not timed | not timed | 24430.55 ± 1.3% | | 1.00 | 1.21 | 0.64 |
| folly/literal-never-match-frequent | 0 | 14707.71 ± 8.4% | not timed | not timed | 20270.16 ± 0.3% | 2024.82 ± 1.1% | not timed | not timed | 14885.66 ± 1.7% | | 0.99 | 0.73 | 7.26 |
| folly/literal-never-match-tricksy | 1 | 11205.80 ± 0.1% | not timed | not timed | 5881.40 ± 0.4% | 2902.34 ± 1.0% | not timed | not timed | 11210.31 ± 0.1% | | 1.00 | 1.91 | 3.86 |
| grep/every-line | 239963 | 1484.73 ± 2.4% | not timed | not timed | 1050.94 ± 0.1% | 418.86 ± 14.6% | not timed | not timed | 1488.47 ± 0.4% | | 1.00 | 1.41 | 3.54 |
| grep/long-words-ascii | 5073 | 582.99 ± 0.5% | not timed | not timed | 494.78 ± 0.4% | 59.77 ± 6.8% | not timed | not timed | 583.79 ± 0.1% | | 1.00 | 1.18 | 9.75 |
| imported/leipzig/twain | 811 | 22582.65 ± 2.1% | not timed | not timed | 19715.32 ± 0.8% | 12451.47 ± 9.6% | not timed | not timed | 22592.82 ± 1.3% | | 1.00 | 1.15 | 1.81 |
| imported/leipzig/twain-insensitive | 965 | 9675.58 ± 5.5% | not timed | not timed | 3970.69 ± 0.8% | 51.98 ± 0.2% | not timed | not timed | 9874.87 ± 3.9% | | 0.98 | 2.44 | 186.13 |
| imported/leipzig/shing | 1540 | 16851.54 ± 3.3% | not timed | not timed | 14295.94 ± 0.3% | 44.57 ± 0.2% | not timed | not timed | 17154.19 ± 5.9% | | 0.98 | 1.18 | 378.05 |
| imported/leipzig/huck-saw | 262 | 7795.68 ± 133.6% | not timed | not timed | 5247.68 ± 27.3% | 42.83 ± 8.6% | not timed | not timed | 7772.17 ± 53.3% | | 1.00 | 1.49 | 182.01 |
| imported/leipzig/word-ending-nn | 262 | 613.15 ± 1.4% | not timed | not timed | 590.84 ± 1.1% | 33.48 ± 0.2% | not timed | not timed | 615.69 ± 1.3% | | 1.00 | 1.04 | 18.31 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11556.17 ± 1.1% | not timed | not timed | 4678.60 ± 0.2% | 14.20 ± 0.2% | not timed | not timed | 11640.21 ± 0.7% | | 0.99 | 2.47 | 813.71 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7487.09 ± 1.6% | not timed | not timed | 5094.41 ± 6.3% | 21.43 ± 7.3% | not timed | not timed | 7557.01 ± 2.4% | | 0.99 | 1.47 | 349.31 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4019.95 ± 3.0% | not timed | not timed | 505.04 ± 1.0% | 14.20 ± 0.2% | not timed | not timed | 4024.43 ± 1.6% | | 1.00 | 7.96 | 283.16 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7024.33 ± 3.3% | not timed | not timed | 587.98 ± 23.8% | 14.61 ± 0.1% | not timed | not timed | 7081.60 ± 2.9% | | 0.99 | 11.95 | 480.71 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6887.23 ± 16.8% | not timed | not timed | 588.84 ± 0.9% | 12.29 ± 0.8% | not timed | not timed | 6997.28 ± 3.0% | | 0.98 | 11.70 | 560.52 |
| imported/leipzig/tom-river | 2 | 6270.21 ± 2.9% | not timed | not timed | 4930.53 ± 1.0% | 41.34 ± 0.2% | not timed | not timed | 6397.47 ± 2.2% | | 0.98 | 1.27 | 151.66 |
| imported/leipzig/ing | 78424 | 604.47 ± 0.7% | not timed | not timed | 546.24 ± 0.2% | 35.57 ± 4.2% | not timed | not timed | 603.75 ± 1.0% | | 1.00 | 1.11 | 17.00 |
| imported/leipzig/ing-whitespace | 55248 | 1947.76 ± 1.0% | not timed | not timed | 2237.30 ± 0.8% | 27.09 ± 4.2% | not timed | not timed | 1955.02 ± 0.8% | | 1.00 | 0.87 | 71.91 |
| imported/leipzig/awyer-inn | 209 | 6079.97 ± 1.4% | not timed | not timed | 3988.63 ± 0.6% | 29.80 ± 0.1% | not timed | not timed | 6082.29 ± 1.8% | | 1.00 | 1.52 | 204.03 |
| imported/leipzig/quotes-bounded | 8886 | 2450.72 ± 1.2% | not timed | not timed | 3057.58 ± 0.8% | 48.95 ± 0.1% | not timed | not timed | 2466.94 ± 0.8% | | 0.99 | 0.80 | 50.07 |
| imported/leipzig/non-ascii-alternate | 2 | 12094.96 ± 2.6% | not timed | not timed | 5319.21 ± 1.1% | 67.06 ± 0.1% | not timed | not timed | 12269.33 ± 2.3% | | 0.99 | 2.27 | 180.36 |
| imported/leipzig/math-symbols | 69 | 2638.67 ± 2.8% | not timed | not timed | 586.01 ± 13.2% | 46.48 ± 0.2% | not timed | not timed | 2633.68 ± 3.2% | | 1.00 | 4.50 | 56.78 |
| imported/leipzig/bounded-strings-ending-z | 0 | 600.10 ± 1.1% | not timed | not timed | 588.15 ± 15.3% | 30.86 ± 0.1% | not timed | not timed | 586.20 ± 23.3% | | 1.02 | 1.02 | 19.45 |
| imported/lh3lh3-reb/uri | 17549 | 1179.21 ± 0.5% | not timed | not timed | 1202.80 ± 0.2% | 35.53 ± 2.4% | not timed | not timed | 1179.29 ± 0.5% | | 1.00 | 0.98 | 33.19 |
| imported/lh3lh3-reb/email | 15057 | 1567.61 ± 0.4% | not timed | not timed | 1252.44 ± 0.4% | 39.75 ± 0.8% | not timed | not timed | 1568.32 ± 0.4% | | 1.00 | 1.25 | 39.44 |
| imported/lh3lh3-reb/date | 668 | 1292.15 ± 0.4% | not timed | not timed | 1110.91 ± 76.8% | 59.76 ± 8.9% | not timed | not timed | 1293.27 ± 85.7% | | 1.00 | 1.16 | 21.62 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 767.24 ± 0.2% | not timed | not timed | 438.79 ± 0.1% | 19.95 ± 1.5% | not timed | not timed | 766.07 ± 0.2% | | 1.00 | 1.75 | 38.46 |
| imported/mariomka/email | 92 | 31523.70 ± 1.5% | not timed | not timed | 33122.52 ± 1.3% | 42.39 ± 0.1% | not timed | not timed | 31932.61 ± 1.7% | | 0.99 | 0.95 | 743.66 |
| imported/mariomka/uri | 5301 | 6174.13 ± 1.2% | not timed | not timed | 6391.75 ± 0.6% | 42.26 ± 0.3% | not timed | not timed | 6154.23 ± 1.3% | | 1.00 | 0.97 | 146.11 |
| imported/mariomka/ip | 5 | 2921.62 ± 3.5% | not timed | not timed | 3057.03 ± 0.4% | 27.68 ± 0.2% | not timed | not timed | 2922.12 ± 5.1% | | 1.00 | 0.96 | 105.56 |
| imported/rsc/no-exponential | 0 | 823.16 ± 0.5% | not timed | not timed | 377.05 ± 0.1% | 29.46 ± 0.6% | not timed | not timed | 823.78 ± 0.4% | | 1.00 | 2.18 | 27.94 |
| imported/rsc/literal | 1 | 3129.98 ± 6.9% | not timed | not timed | 1812.45 ± 0.2% | 259.49 ± 12.3% | not timed | not timed | 3146.48 ± 5.3% | | 0.99 | 1.73 | 12.06 |
| imported/rsc/not-literal | 2 | 1196.22 ± 1.3% | not timed | not timed | 951.03 ± 0.1% | 58.88 ± 9.7% | not timed | not timed | 1193.30 ± 0.1% | | 1.00 | 1.26 | 20.32 |
| imported/rsc/match-class | 1 | 2283.38 ± 0.3% | not timed | not timed | 2127.32 ± 0.2% | 77.00 ± 2.5% | not timed | not timed | 2271.08 ± 5.9% | | 1.01 | 1.07 | 29.65 |
| imported/rsc/match-class-in-range | 1 | 2292.32 ± 0.2% | not timed | not timed | 2790.89 ± 0.1% | 79.19 ± 8.8% | not timed | not timed | 2300.97 ± 1.2% | | 1.00 | 0.82 | 28.95 |
| imported/rsc/match-class-unicode | 1 | 589.80 ± 0.2% | not timed | not timed | 512.30 ± 0.3% | 86.69 ± 0.4% | not timed | not timed | 591.17 ± 0.1% | | 1.00 | 1.15 | 6.80 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1860.89 ± 0.4% | not timed | not timed | 1026.62 ± 0.2% | 310.33 ± 1.1% | not timed | not timed | 1852.85 ± 0.4% | | 1.00 | 1.81 | 6.00 |
| imported/rsc/anchored-literal-long-non-match | 0 | 27863.86 ± 0.2% | not timed | not timed | 15463.04 ± 0.1% | 4674.28 ± 0.4% | not timed | not timed | 27798.74 ± 0.3% | | 1.00 | 1.80 | 5.96 |
| imported/rsc/anchored-literal-short-match | 4 | 933.81 ± 11.1% | not timed | not timed | 510.64 ± 0.1% | 105.83 ± 13.5% | not timed | not timed | 935.42 ± 9.0% | | 1.00 | 1.83 | 8.82 |
| imported/rsc/anchored-literal-long-match | 4 | 13898.76 ± 10.7% | not timed | not timed | 7664.91 ± 0.1% | 1592.12 ± 6.0% | not timed | not timed | 13969.31 ± 9.6% | | 0.99 | 1.81 | 8.73 |
| imported/rsc/one-pass-short | 17 | 524.44 ± 2.5% | not timed | not timed | 234.84 ± 0.0% | 40.74 ± 15.7% | not timed | not timed | 519.80 ± 7.4% | | 1.01 | 2.23 | 12.87 |
| imported/rsc/one-pass-short-not | 17 | 309.18 ± 2.3% | not timed | not timed | 251.70 ± 0.1% | 37.38 ± 15.6% | not timed | not timed | 311.00 ± 1.8% | | 0.99 | 1.23 | 8.27 |
| imported/rsc/one-pass-long-prefix | 26 | 474.77 ± 5.0% | not timed | not timed | 290.75 ± 0.1% | 128.01 ± 3.9% | not timed | not timed | 486.07 ± 1.7% | | 0.98 | 1.63 | 3.71 |
| imported/rsc/one-pass-long-prefix-not | 26 | 487.49 ± 2.0% | not timed | not timed | 291.66 ± 0.2% | 86.26 ± 10.8% | not timed | not timed | 485.50 ± 2.0% | | 1.00 | 1.67 | 5.65 |
| imported/rsc/long-needle1 | 31 | 24567.53 ± 0.2% | not timed | not timed | 20305.39 ± 0.0% | 5.10 ± 0.1% | not timed | not timed | 24567.60 ± 0.1% | | 1.00 | 1.21 | 4813.95 |
| imported/rsc/long-needle2 | 31 | 24580.57 ± 0.0% | not timed | not timed | 297.79 ± 0.1% | 5.11 ± 0.8% | not timed | not timed | 24579.39 ± 0.1% | | 1.00 | 82.54 | 4805.64 |
| imported/rsc/easy0-32 | 26 | 1858.27 ± 1.4% | not timed | not timed | 1842.65 ± 0.2% | 180.28 ± 11.2% | not timed | not timed | 1850.12 ± 2.2% | | 1.00 | 1.01 | 10.31 |
| imported/rsc/easy0-1k | 26 | 16130.11 ± 1.6% | not timed | not timed | 13656.24 ± 0.1% | 2744.46 ± 16.0% | not timed | not timed | 16112.87 ± 1.9% | | 1.00 | 1.18 | 5.88 |
| imported/rsc/easy0-32k | 26 | 24334.36 ± 0.1% | not timed | not timed | 20110.84 ± 0.0% | 21969.35 ± 9.8% | not timed | not timed | 24334.62 ± 1.4% | | 1.00 | 1.21 | 1.11 |
| imported/rsc/easy0-1mb | 26 | 24736.41 ± 0.0% | not timed | not timed | 20415.16 ± 0.1% | 39471.28 ± 0.1% | not timed | not timed | 24736.26 ± 0.0% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 877.81 ± 1.9% | not timed | not timed | 696.55 ± 0.2% | 173.94 ± 12.9% | not timed | not timed | 896.13 ± 0.2% | | 0.98 | 1.26 | 5.05 |
| imported/rsc/easy1-1k | 19 | 18269.39 ± 7.7% | not timed | not timed | 13642.52 ± 0.1% | 3041.11 ± 12.2% | not timed | not timed | 18411.61 ± 1.8% | | 0.99 | 1.34 | 6.01 |
| imported/rsc/easy1-32k | 19 | 578764.92 ± 2.7% | not timed | not timed | 428900.09 ± 0.3% | 23486.28 ± 17.8% | not timed | not timed | 581252.31 ± 0.1% | | 1.00 | 1.35 | 24.64 |
| imported/rsc/easy1-1mb | 19 | 18525755.73 ± 0.3% | not timed | not timed | 14238164.44 ± 0.1% | 39572.51 ± 0.1% | not timed | not timed | 18608957.21 ± 0.2% | | 1.00 | 1.30 | 468.15 |
| imported/rsc/medium-32 | 27 | 815.31 ± 0.9% | not timed | not timed | 672.34 ± 0.0% | 91.16 ± 6.4% | not timed | not timed | 818.60 ± 1.9% | | 1.00 | 1.21 | 8.94 |
| imported/rsc/medium-1k | 27 | 14564.36 ± 0.4% | not timed | not timed | 11992.74 ± 0.1% | 92.24 ± 0.2% | not timed | not timed | 14628.88 ± 0.3% | | 1.00 | 1.21 | 157.90 |
| imported/rsc/medium-32k | 27 | 452714.93 ± 0.6% | not timed | not timed | 376076.33 ± 0.2% | 64.31 ± 0.2% | not timed | not timed | 453546.10 ± 1.1% | | 1.00 | 1.20 | 7039.13 |
| imported/rsc/medium-1mb | 27 | 14550062.04 ± 0.3% | not timed | not timed | 11994922.96 ± 0.1% | 64.23 ± 0.4% | not timed | not timed | 14632929.03 ± 0.3% | | 0.99 | 1.21 | 226525.26 |
| imported/rsc/hard-32 | 58 | 434.88 ± 1.4% | not timed | not timed | 409.57 ± 0.4% | 63.22 ± 9.3% | not timed | not timed | 440.58 ± 1.0% | | 0.99 | 1.06 | 6.88 |
| imported/rsc/hard-1k | 27 | 13967.46 ± 0.7% | not timed | not timed | 12168.77 ± 0.1% | 52.35 ± 0.2% | not timed | not timed | 14063.78 ± 0.5% | | 0.99 | 1.15 | 266.81 |
| imported/rsc/hard-32k | 27 | 436718.94 ± 0.3% | not timed | not timed | 378159.32 ± 0.1% | 39.19 ± 0.0% | not timed | not timed | 442614.66 ± 0.1% | | 0.99 | 1.15 | 11144.12 |
| imported/rsc/hard-1mb | 51 | 8647413.83 ± 0.1% | not timed | not timed | 8072387.32 ± 0.0% | 39.25 ± 0.1% | not timed | not timed | 8649168.26 ± 0.1% | | 1.00 | 1.07 | 220321.07 |
| imported/rsc/reallyhard0-32 | 58 | 295.11 ± 2.5% | not timed | not timed | 253.62 ± 0.3% | 63.13 ± 7.6% | not timed | not timed | 296.51 ± 0.2% | | 1.00 | 1.16 | 4.67 |
| imported/rsc/reallyhard0-1k | 27 | 612.68 ± 0.3% | not timed | not timed | 573.45 ± 0.2% | 52.00 ± 0.1% | not timed | not timed | 608.66 ± 0.1% | | 1.01 | 1.07 | 11.78 |
| imported/rsc/reallyhard0-32k | 27 | 623.00 ± 0.2% | not timed | not timed | 595.04 ± 0.0% | 39.27 ± 0.1% | not timed | not timed | 616.74 ± 0.3% | | 1.01 | 1.05 | 15.87 |
| imported/rsc/reallyhard0-1mb | 51 | 609.42 ± 0.1% | not timed | not timed | 598.04 ± 0.3% | 39.24 ± 0.2% | not timed | not timed | 556.44 ± 0.1% | | 1.10 | 1.02 | 15.53 |
| imported/rsc/reallyreallyhard0-32 | 47 | 345.37 ± 1.6% | not timed | not timed | 217.97 ± 0.1% | 79.16 ± 9.8% | not timed | not timed | 344.68 ± 1.7% | | 1.00 | 1.58 | 4.36 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8143.11 ± 0.2% | not timed | not timed | 6708.02 ± 1.5% | 44.33 ± 0.1% | not timed | not timed | 8140.02 ± 0.1% | | 1.00 | 1.21 | 183.69 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23248.93 ± 0.0% | not timed | not timed | 19167.25 ± 0.1% | 33.25 ± 0.6% | not timed | not timed | 23243.72 ± 0.1% | | 1.00 | 1.21 | 699.29 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24654.36 ± 0.1% | not timed | not timed | 20330.49 ± 0.1% | 33.36 ± 0.3% | not timed | not timed | 24661.88 ± 0.1% | | 1.00 | 1.21 | 739.15 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 336.74 ± 2.2% | not timed | not timed | 242.48 ± 0.2% | 79.55 ± 5.8% | not timed | not timed | 337.44 ± 3.1% | | 1.00 | 1.39 | 4.23 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6964.39 ± 0.0% | not timed | not timed | 7298.04 ± 0.1% | 44.54 ± 0.2% | not timed | not timed | 6948.23 ± 0.1% | | 1.00 | 0.95 | 156.36 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22826.46 ± 0.0% | not timed | not timed | 19149.08 ± 0.0% | 33.46 ± 0.0% | not timed | not timed | 22883.89 ± 0.0% | | 1.00 | 1.19 | 682.14 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24616.10 ± 0.2% | not timed | not timed | 20320.38 ± 0.2% | 33.49 ± 0.1% | not timed | not timed | 24617.03 ± 0.0% | | 1.00 | 1.21 | 735.05 |
| imported/sherlock/name-sherlock | 776 | 21994.76 ± 2.2% | not timed | not timed | 19080.35 ± 0.1% | 11557.98 ± 8.2% | not timed | not timed | 22392.28 ± 2.3% | | 0.98 | 1.15 | 1.90 |
| imported/sherlock/name-holmes | 2766 | 15845.34 ± 4.3% | not timed | not timed | 16607.41 ± 0.5% | 4108.51 ± 4.7% | not timed | not timed | 16518.42 ± 4.2% | | 0.96 | 0.95 | 3.86 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22526.23 ± 8.2% | not timed | not timed | 19172.41 ± 0.1% | 10155.12 ± 16.3% | not timed | not timed | 22526.15 ± 6.3% | | 1.00 | 1.17 | 2.22 |
| imported/sherlock/name-sherlock-casei | 816 | 15196.44 ± 0.0% | not timed | not timed | 3866.29 ± 0.2% | 42.05 ± 0.2% | not timed | not timed | 15196.74 ± 0.1% | | 1.00 | 3.93 | 361.43 |
| imported/sherlock/name-holmes-casei | 2802 | 10759.76 ± 0.0% | not timed | not timed | 3302.11 ± 0.2% | 53.10 ± 0.2% | not timed | not timed | 10761.34 ± 0.0% | | 1.00 | 3.26 | 202.62 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12942.87 ± 0.1% | not timed | not timed | 3832.29 ± 0.0% | 42.07 ± 0.0% | not timed | not timed | 12946.96 ± 0.1% | | 1.00 | 3.38 | 307.68 |
| imported/sherlock/name-whitespace | 1461 | 18001.46 ± 1.7% | not timed | not timed | 15979.00 ± 0.1% | 8283.36 ± 15.0% | not timed | not timed | 18029.10 ± 1.6% | | 1.00 | 1.13 | 2.17 |
| imported/sherlock/name-alt1 | 1142 | 11447.41 ± 0.2% | not timed | not timed | 19731.44 ± 0.1% | 5655.26 ± 23.6% | not timed | not timed | 11438.48 ± 2.2% | | 1.00 | 0.58 | 2.02 |
| imported/sherlock/name-alt2 | 3542 | 9721.37 ± 0.1% | not timed | not timed | 3707.77 ± 0.3% | 43.01 ± 0.2% | not timed | not timed | 9725.30 ± 0.1% | | 1.00 | 2.62 | 226.04 |
| imported/sherlock/name-alt3 | 4507 | 6513.73 ± 1.6% | not timed | not timed | 3607.22 ± 0.1% | 13.42 ± 3.3% | not timed | not timed | 6522.10 ± 0.2% | | 1.00 | 1.81 | 485.22 |
| imported/sherlock/name-alt3-casei | 4593 | 2113.53 ± 10.9% | not timed | not timed | 332.29 ± 0.9% | 8.61 ± 0.2% | not timed | not timed | 2102.08 ± 5.7% | | 1.01 | 6.36 | 245.50 |
| imported/sherlock/name-alt4 | 3686 | 7313.82 ± 0.2% | not timed | not timed | 3929.30 ± 0.1% | 42.88 ± 3.9% | not timed | not timed | 7318.55 ± 0.1% | | 1.00 | 1.86 | 170.56 |
| imported/sherlock/name-alt4-casei | 4254 | 4145.82 ± 3.3% | not timed | not timed | 2888.24 ± 0.8% | 25.16 ± 1.1% | not timed | not timed | 4135.08 ± 1.8% | | 1.00 | 1.44 | 164.78 |
| imported/sherlock/name-alt5 | 4028 | 6821.47 ± 0.1% | not timed | not timed | 3664.39 ± 0.0% | 29.81 ± 0.2% | not timed | not timed | 6823.49 ± 0.1% | | 1.00 | 1.86 | 228.84 |
| imported/sherlock/name-alt5-casei | 4104 | 5012.72 ± 3.1% | not timed | not timed | 2406.83 ± 0.1% | 18.32 ± 0.2% | not timed | not timed | 5023.56 ± 1.2% | | 1.00 | 2.08 | 273.61 |
| imported/sherlock/no-match-uncommon | 0 | 24730.17 ± 0.1% | not timed | not timed | 20399.15 ± 0.1% | 36117.44 ± 0.0% | not timed | not timed | 24733.13 ± 0.1% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23287.72 ± 0.1% | not timed | not timed | 20399.81 ± 0.0% | 1221.23 ± 2.3% | not timed | not timed | 23293.05 ± 0.1% | | 1.00 | 1.14 | 19.07 |
| imported/sherlock/no-match-really-common | 0 | 18798.87 ± 0.1% | not timed | not timed | 19849.60 ± 3.1% | 1222.11 ± 0.7% | not timed | not timed | 18798.28 ± 0.0% | | 1.00 | 0.95 | 15.38 |
| imported/sherlock/the-lower | 21654 | 2379.85 ± 2.7% | not timed | not timed | 2961.87 ± 1.9% | 280.82 ± 11.9% | not timed | not timed | 2388.67 ± 2.6% | | 1.00 | 0.80 | 8.47 |
| imported/sherlock/the-upper | 2223 | 13710.00 ± 1.1% | not timed | not timed | 15159.03 ± 1.0% | 3010.93 ± 39.3% | not timed | not timed | 13740.03 ± 1.9% | | 1.00 | 0.90 | 4.55 |
| imported/sherlock/the-casei | 23961 | 2060.80 ± 2.1% | not timed | not timed | 1383.46 ± 1.8% | 48.41 ± 21.2% | not timed | not timed | 1990.31 ± 5.7% | | 1.04 | 1.49 | 42.57 |
| imported/sherlock/everything-greedy | 581881 | 313.55 ± 1.4% | not timed | not timed | 192.22 ± 0.1% | 39.67 ± 26.4% | not timed | not timed | 312.69 ± 0.5% | | 1.00 | 1.63 | 7.90 |
| imported/sherlock/everything-greedy-nl | 594933 | 507.10 ± 0.2% | not timed | not timed | 242.34 ± 0.3% | 41.90 ± 0.2% | not timed | not timed | 505.78 ± 0.1% | | 1.00 | 2.09 | 12.10 |
| imported/sherlock/letters | 447175 | 66.89 ± 0.3% | not timed | not timed | 36.82 ± 0.1% | 6.53 ± 1.3% | not timed | not timed | 67.03 ± 0.5% | | 1.00 | 1.82 | 10.24 |
| imported/sherlock/letters-upper | 14180 | 473.35 ± 2.0% | not timed | not timed | 367.25 ± 0.5% | 32.74 ± 21.0% | not timed | not timed | 475.40 ± 1.8% | | 1.00 | 1.29 | 14.46 |
| imported/sherlock/letters-lower | 432995 | 67.67 ± 0.9% | not timed | not timed | 37.85 ± 0.3% | 7.13 ± 46.1% | not timed | not timed | 68.11 ± 1.3% | | 0.99 | 1.79 | 9.49 |
| imported/sherlock/words | 447639 | 110.41 ± 0.8% | not timed | not timed | 87.66 ± 0.1% | 18.43 ± 12.8% | not timed | not timed | 110.48 ± 0.4% | | 1.00 | 1.26 | 5.99 |
| imported/sherlock/before-holmes | 4073 | 12011.30 ± 0.1% | not timed | not timed | 10752.71 ± 0.3% | 30.89 ± 0.9% | not timed | not timed | 12032.58 ± 0.0% | | 1.00 | 1.12 | 388.87 |
| imported/sherlock/before-after-holmes | 2593 | 12010.01 ± 0.2% | not timed | not timed | 11870.86 ± 0.2% | 30.97 ± 0.2% | not timed | not timed | 12009.38 ± 0.1% | | 1.00 | 1.01 | 387.76 |
| imported/sherlock/holmes-cochar-watson | 150 | 5920.26 ± 0.9% | not timed | not timed | 3489.81 ± 0.4% | 42.02 ± 4.5% | not timed | not timed | 5958.66 ± 0.2% | | 0.99 | 1.70 | 140.90 |
| imported/sherlock/holmes-coword-watson | 14309 | 1146.17 ± 0.1% | not timed | not timed | 1113.32 ± 0.8% | 8.94 ± 0.4% | not timed | not timed | 1154.88 ± 0.1% | | 0.99 | 1.03 | 128.20 |
| imported/sherlock/quotes | 14437 | 1738.19 ± 3.3% | not timed | not timed | 1889.31 ± 0.4% | 45.27 ± 0.3% | not timed | not timed | 1751.04 ± 1.6% | | 0.99 | 0.92 | 38.40 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20195.15 ± 0.0% | not timed | not timed | 17331.37 ± 0.0% | 50.57 ± 0.1% | not timed | not timed | 20238.57 ± 0.1% | | 1.00 | 1.17 | 399.34 |
| imported/sherlock/word-ending-n | 35297 | 507.91 ± 2.0% | not timed | not timed | 403.90 ± 1.8% | 32.03 ± 30.2% | not timed | not timed | 507.57 ± 2.5% | | 1.00 | 1.26 | 15.86 |
| imported/sherlock/repeated-class-negation | 2130 | 15771.63 ± 1.3% | not timed | not timed | 13977.18 ± 2.7% | 14.39 ± 0.2% | not timed | not timed | 15747.27 ± 0.5% | | 1.00 | 1.13 | 1095.85 |
| imported/sherlock/ing-suffix | 20547 | 581.36 ± 0.7% | not timed | not timed | 507.34 ± 0.7% | 36.77 ± 0.2% | not timed | not timed | 582.15 ± 0.4% | | 1.00 | 1.15 | 15.81 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1919.25 ± 2.9% | not timed | not timed | 3160.83 ± 0.7% | 27.26 ± 28.8% | not timed | not timed | 1921.71 ± 2.7% | | 1.00 | 0.61 | 70.41 |
| opt/accelerate/whole-line | 239963 | 534.48 ± 0.6% | not timed | not timed | 403.89 ± 0.3% | 103.08 ± 13.3% | not timed | not timed | 533.43 ± 0.5% | | 1.00 | 1.32 | 5.18 |
| opt/accelerate/non-dna | 16745 | 428.27 ± 0.7% | not timed | not timed | 413.69 ± 0.1% | 39.07 ± 27.4% | not timed | not timed | 431.96 ± 1.3% | | 0.99 | 1.04 | 10.96 |
| opt/backtrack/words-english | 40536 | 188.63 ± 3.9% | not timed | not timed | 119.89 ± 0.1% | 24.98 ± 8.8% | not timed | not timed | 188.85 ± 0.9% | | 1.00 | 1.57 | 7.55 |
| opt/fixed-length/too-small-ascii | 0 | 1596.24 ± 12.1% | not timed | not timed | 679.04 ± 0.7% | 99.07 ± 0.7% | not timed | not timed | 1596.20 ± 14.9% | | 1.00 | 2.35 | 16.11 |
| opt/fixed-length/too-big-ascii | 0 | 13834.40 ± 0.2% | not timed | not timed | 5865.01 ± 0.2% | 167.87 ± 0.3% | not timed | not timed | 13708.38 ± 0.2% | | 1.01 | 2.36 | 82.41 |
| opt/fixed-length/go33484-1 | 0 | 2660408.91 ± 0.1% | not timed | not timed | 1147015.20 ± 0.8% | 83827.65 ± 1.0% | not timed | not timed | 2660160.80 ± 0.3% | | 1.00 | 2.32 | 31.74 |
| opt/fixed-length/go33484-2 | 0 | 2660606.44 ± 0.1% | not timed | not timed | 1130818.75 ± 0.3% | 39594.05 ± 0.6% | not timed | not timed | 2660949.79 ± 0.0% | | 1.00 | 2.35 | 67.20 |
| opt/fixed-length/go33484-3 | 0 | 266058.53 ± 0.6% | not timed | not timed | 111729.78 ± 0.3% | 975.86 ± 0.3% | not timed | not timed | 266060.23 ± 0.6% | | 1.00 | 2.38 | 272.64 |
| opt/literal-alt/one-pattern | 1 | 641.46 ± 1.8% | not timed | not timed | 566.28 ± 0.1% | 0.58 ± 0.2% | not timed | not timed | 639.35 ± 1.9% | | 1.00 | 1.13 | 1112.78 |
| opt/onepass/fn-predicate | 916 | 478.28 ± 1.1% | not timed | not timed | 383.87 ± 0.6% | 250.90 ± 14.2% | not timed | not timed | 478.32 ± 0.6% | | 1.00 | 1.25 | 1.91 |
| opt/onepass/first-three-words-english | 35128 | 257.00 ± 6.9% | not timed | not timed | 244.76 ± 0.2% | 99.25 ± 2.7% | not timed | not timed | 258.97 ± 1.9% | | 0.99 | 1.05 | 2.59 |
| opt/prefilter/literal-english | 1 | 23822.47 ± 0.1% | not timed | not timed | 20382.08 ± 0.0% | 17540.41 ± 0.1% | not timed | not timed | 23819.23 ± 0.1% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 14000.71 ± 0.0% | not timed | not timed | 4082.25 ± 0.9% | 42.41 ± 0.1% | not timed | not timed | 14002.47 ± 0.1% | | 1.00 | 3.43 | 330.13 |
| opt/prefilter/literal-russian | 1 | 24668.29 ± 2.3% | not timed | not timed | 20384.29 ± 0.1% | 3166.93 ± 9.3% | not timed | not timed | 24685.26 ± 0.1% | | 1.00 | 1.21 | 7.79 |
| opt/prefilter/literal-casei-russian | 1 | 8133.15 ± 0.1% | not timed | not timed | 3806.27 ± 0.1% | 42.64 ± 0.1% | not timed | not timed | 8137.93 ± 0.1% | | 1.00 | 2.14 | 190.73 |
| opt/prefilter/rust-functions | 948 | 6846.77 ± 1.7% | not timed | not timed | 10063.65 ± 1.0% | 2127.59 ± 0.7% | not timed | not timed | 6904.35 ± 1.6% | | 0.99 | 0.68 | 3.22 |
| opt/reverse-anchored/word-end | 1 | 39298773.25 ± 0.3% | not timed | not timed | 24533983.08 ± 0.1% | 66.87 ± 0.4% | not timed | not timed | 39817107.90 ± 0.2% | | 0.99 | 1.60 | 587671.20 |
| opt/reverse-inner/holmes | 2593 | 12015.41 ± 0.1% | not timed | not timed | 11869.93 ± 0.2% | 31.29 ± 0.4% | not timed | not timed | 12016.10 ± 0.1% | | 1.00 | 1.01 | 383.99 |
| opt/reverse-inner/email | 47 | 44426.99 ± 1.7% | not timed | not timed | 43275.32 ± 0.9% | 41.47 ± 0.0% | not timed | not timed | 44793.34 ± 1.7% | | 0.99 | 1.03 | 1071.18 |
| opt/reverse-inner/factored-prefix | 3542 | 611.04 ± 0.4% | not timed | not timed | 574.67 ± 0.6% | 16.79 ± 0.5% | not timed | not timed | 612.05 ± 0.5% | | 1.00 | 1.06 | 36.38 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31307.37 ± 0.1% | not timed | not timed | 599.83 ± 0.1% | 97.68 ± 0.3% | not timed | not timed | 31322.63 ± 0.1% | | 1.00 | 52.19 | 320.52 |
| opt/reverse-inner/no-quadratic-forward | 0 | 701.39 ± 2.0% | not timed | not timed | 274.79 ± 0.4% | 31.11 ± 0.2% | not timed | not timed | 696.16 ± 1.9% | | 1.01 | 2.55 | 22.55 |
| opt/reverse-suffix/holmes | 4073 | 12012.11 ± 0.1% | not timed | not timed | 10767.57 ± 0.2% | 31.25 ± 0.4% | not timed | not timed | 12027.90 ± 0.1% | | 1.00 | 1.12 | 384.36 |
| opt/reverse-suffix/no-quadratic | 0 | 31278.85 ± 0.5% | not timed | not timed | 600.58 ± 0.0% | 97.79 ± 0.2% | not timed | not timed | 31337.60 ± 0.3% | | 1.00 | 52.08 | 319.86 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 214.87 ± 2.0% | not timed | not timed | 201.77 ± 0.5% | 17.20 ± 22.5% | not timed | not timed | 214.49 ± 0.3% | | 1.00 | 1.06 | 12.49 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 210.97 ± 7.4% | not timed | not timed | 202.67 ± 0.1% | 18.40 ± 19.2% | not timed | not timed | 210.09 ± 0.3% | | 1.00 | 1.04 | 11.47 |
| reported/i1095-word-repetition/unicode-search | 512 | 257.30 ± 25.2% | not timed | not timed | 0.75 ± 0.6% | 142.91 ± 0.8% | not timed | not timed | 255.47 ± 23.9% | | 1.01 | 342.67 | 1.80 |
| reported/i1095-word-repetition/ascii-search | 256 | 318.16 ± 2.7% | not timed | not timed | 291.37 ± 0.4% | 133.17 ± 8.6% | not timed | not timed | 316.73 ± 0.2% | | 1.00 | 1.09 | 2.39 |
| reported/i13-subset-regex/original-ascii | 4094 | 11415.04 ± 111.0% | not timed | not timed | 4592.46 ± 86.7% | 14.25 ± 0.1% | not timed | not timed | 11512.70 ± 120.5% | | 0.99 | 2.49 | 800.83 |
| reported/i13-subset-regex/original-unicode | 4094 | 11576.91 ± 1.6% | not timed | not timed | 315.74 ± 2.9% | 14.24 ± 0.5% | not timed | not timed | 11570.34 ± 2.2% | | 1.00 | 36.67 | 812.92 |
| reported/i13-subset-regex/big-ascii | 1955 | 10918.49 ± 0.8% | not timed | not timed | 87.46 ± 3.8% | 12.28 ± 0.1% | not timed | not timed | 10941.65 ± 2.2% | | 1.00 | 124.83 | 889.06 |
| reported/i13-subset-regex/big-unicode | 1955 | 10846.49 ± 1.6% | not timed | not timed | 15.55 ± 54.8% | 12.28 ± 0.1% | not timed | not timed | 10960.33 ± 1.7% | | 0.99 | 697.47 | 882.97 |
| reported/i13-subset-regex/huge-ascii | 55 | 10231.43 ± 0.4% | not timed | not timed | 15.07 ± 0.1% | 11.29 ± 0.1% | not timed | not timed | 10213.65 ± 54.7% | | 1.00 | 678.92 | 906.17 |
| reported/i13-subset-regex/huge-unicode | 55 | 10222.85 ± 1.1% | not timed | not timed | 14.82 ± 0.3% | 11.25 ± 0.2% | not timed | not timed | 10256.98 ± 1.0% | | 1.00 | 689.68 | 908.58 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 8.03 ± 0.2% | not timed | not timed | 15.26 ± 0.1% | 11.30 ± 1.3% | not timed | not timed | 7.95 ± 0.1% | | 1.01 | 0.53 | 0.71 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.98 ± 0.1% | not timed | not timed | 15.29 ± 0.4% | 11.29 ± 0.1% | not timed | not timed | 7.92 ± 0.1% | | 1.01 | 0.52 | 0.71 |
| reported/i787-keywords/ascii | 5674 | 589.78 ± 1.8% | not timed | not timed | 125.16 ± 0.3% | 8.92 ± 0.1% | not timed | not timed | 588.90 ± 1.2% | | 1.00 | 4.71 | 66.09 |
| reported/i787-keywords/opt-ascii | 5674 | 590.14 ± 2.9% | not timed | not timed | 308.18 ± 0.8% | 14.64 ± 27.7% | not timed | not timed | 585.58 ± 0.6% | | 1.01 | 1.91 | 40.32 |
| slow/quadratic-regex-1x | 100 | 8.33 ± 0.6% | not timed | not timed | 5.95 ± 0.1% | 0.06 ± 0.4% | not timed | not timed | 8.35 ± 0.3% | | 1.00 | 1.40 | 141.07 |
| slow/quadratic-regex-2x | 199 | 3.77 ± 0.1% | not timed | not timed | 3.06 ± 0.1% | 0.02 ± 0.6% | not timed | not timed | 3.76 ± 0.1% | | 1.00 | 1.23 | 246.02 |
| slow/quadratic-haystack-1x | 100 | 33.13 ± 1.9% | not timed | not timed | 12.39 ± 0.1% | 1.23 ± 6.7% | not timed | not timed | 33.07 ± 1.8% | | 1.00 | 2.67 | 26.93 |
| slow/quadratic-haystack-2x | 200 | 30.67 ± 0.2% | not timed | not timed | 6.15 ± 0.2% | 0.65 ± 5.8% | not timed | not timed | 30.49 ± 2.1% | | 1.01 | 4.99 | 47.16 |
| unicode/codepoints/any-one | 1112064 | 400.40 ± 0.6% | not timed | not timed | 259.35 ± 0.2% | 23.90 ± 3.6% | not timed | not timed | 399.51 ± 0.8% | | 1.00 | 1.54 | 16.75 |
| unicode/codepoints/any-all | 4382592 | 281.95 ± 0.6% | not timed | not timed | 259.83 ± 0.3% | 156.42 ± 0.2% | not timed | not timed | 282.35 ± 0.6% | | 1.00 | 1.09 | 1.80 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.77 ± 0.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 621.78 ± 1.2% | not timed | not timed | 594.83 ± 0.8% | 175.74 ± 2.6% | not timed | not timed | 622.99 ± 1.1% | | 1.00 | 1.05 | 3.54 |
| unicode/overlapping-words/ascii | 6156 | 63.60 ± 0.5% | not timed | not timed | 49.04 ± 0.1% | 5.25 ± 0.4% | not timed | not timed | 63.67 ± 0.3% | | 1.00 | 1.30 | 12.11 |
| unicode/overlapping-words/english | 6156 | 18.26 ± 0.5% | not timed | not timed | 4.41 ± 0.2% | 3.12 ± 0.6% | not timed | not timed | 16.41 ± 0.3% | | 1.11 | 4.14 | 5.86 |
| unicode/overlapping-words/russian | 5710 | 8.19 ± 8.1% | not timed | not timed | 4.48 ± 0.1% | 8.21 ± 10.3% | not timed | not timed | 7.43 ± 0.3% | | 1.10 | 1.83 | 1.00 |
| unicode/word/boundary-any-english | 450561 | 142.45 ± 0.8% | not timed | not timed | 86.39 ± 0.3% | 16.02 ± 39.8% | not timed | not timed | 141.98 ± 2.8% | | 1.00 | 1.65 | 8.89 |
| unicode/word/boundary-long-english | 3466 | 629.12 ± 0.2% | not timed | not timed | 588.02 ± 0.8% | 42.67 ± 0.1% | not timed | not timed | 628.18 ± 0.4% | | 1.00 | 1.07 | 14.74 |
| unicode/word/around-holmes-english | 27 | 22428.49 ± 0.1% | not timed | not timed | 20155.69 ± 0.2% | 29.08 ± 0.4% | not timed | not timed | 22443.19 ± 0.1% | | 1.00 | 1.11 | 771.25 |
| wild/bibleref/long | 874 | 593.39 ± 0.6% | not timed | not timed | 565.15 ± 0.3% | 9.24 ± 0.3% | not timed | not timed | 591.90 ± 0.4% | | 1.00 | 1.05 | 64.20 |
| wild/bibleref/short | 30 | 36.96 ± 6.9% | not timed | not timed | 36.15 ± 0.5% | 18.75 ± 8.3% | not timed | not timed | 37.25 ± 6.6% | | 0.99 | 1.02 | 1.97 |
| wild/bibleref/line | 874 | 558.85 ± 0.2% | not timed | not timed | 252.62 ± 0.1% | 11.09 ± 0.4% | not timed | not timed | 557.81 ± 0.4% | | 1.00 | 2.21 | 50.38 |
| wild/caddy/caddy | 6 | 552.48 ± 3.3% | not timed | not timed | 291.52 ± 0.1% | 79.26 ± 8.9% | not timed | not timed | 552.59 ± 2.8% | | 1.00 | 1.90 | 6.97 |
| wild/dot-star-capture/rust-src-tools | 6 | 1551.55 ± 0.7% | not timed | not timed | 385.46 ± 0.3% | 17.69 ± 0.3% | not timed | not timed | 1547.62 ± 0.6% | | 1.00 | 4.03 | 87.69 |
| wild/ruff/noqa | 84 | 545.35 ± 0.3% | not timed | not timed | 486.75 ± 0.3% | 22.52 ± 2.4% | not timed | not timed | 545.52 ± 0.4% | | 1.00 | 1.12 | 24.21 |
| wild/ruff/unnecessary-coding-comment | 16 | 1101.34 ± 0.6% | not timed | not timed | 748.46 ± 0.1% | 171.37 ± 11.7% | not timed | not timed | 1099.92 ± 0.6% | | 1.00 | 1.47 | 6.43 |
| wild/ruff/string-quote-prefix | 2972 | 1683.81 ± 1.8% | not timed | not timed | 439.23 ± 0.1% | 436.79 ± 30.1% | not timed | not timed | 1684.83 ± 1.2% | | 1.00 | 3.83 | 3.85 |
| wild/ruff/space-around-operator | 1224378 | 287.69 ± 2.1% | not timed | not timed | 228.37 ± 0.0% | 22.79 ± 1.6% | not timed | not timed | 286.72 ± 1.9% | | 1.00 | 1.26 | 12.63 |
| wild/ruff/shebang | 282 | 1168.78 ± 0.7% | not timed | not timed | 392.27 ± 0.1% | 145.22 ± 9.9% | not timed | not timed | 1169.37 ± 0.5% | | 1.00 | 2.98 | 8.05 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15851.98 ± 0.7% | not timed | not timed | 14486.76 ± 0.3% | 8482.08 ± 1.1% | not timed | not timed | 15886.02 ± 0.1% | | 1.00 | 1.09 | 1.87 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15240.19 ± 0.4% | not timed | not timed | 14029.04 ± 0.2% | 8097.36 ± 1.2% | not timed | not timed | 15276.35 ± 0.6% | | 1.00 | 1.09 | 1.88 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15519.58 ± 0.6% | not timed | not timed | 14365.28 ± 0.2% | 8267.98 ± 1.5% | not timed | not timed | 15526.49 ± 0.5% | | 1.00 | 1.08 | 1.88 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9781.42 ± 20.2% | not timed | not timed | 14412.38 ± 46.1% | 8289.42 ± 19.5% | not timed | not timed | 9788.10 ± 48.0% | | 1.00 | 0.68 | 1.18 |
| wild/url/search | 234965 | 487.96 ± 0.8% | not timed | not timed | 76.38 ± 0.1% | 3.01 ± 1.3% | not timed | not timed | 488.36 ± 0.5% | | 1.00 | 6.39 | 162.08 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 8.5% | not timed | not timed | 0.01 ± 1.8% | 0.01 ± 25.3% | not timed | not timed | 0.03 ± 3.2% | | 0.98 | 3.19 | 3.73 |
| dictionary/compile/english-15 | 1 | 0.41 ± 9.3% | not timed | not timed | 0.08 ± 120.9% | 0.13 ± 24.3% | not timed | not timed | 0.41 ± 9.1% | | 1.00 | 5.25 | 3.26 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.28 ± 7.3% | not timed | not timed | 0.02 ± 1.1% | 42.09 ± 9.6% | not timed | not timed | 0.28 ± 10.4% | | 0.99 | 12.81 | 0.0067 |
| reported/i1095-word-repetition/ascii-compile | 1 | 61.02 ± 2.4% | not timed | not timed | 12.59 ± 0.2% | 58.36 ± 56.3% | not timed | not timed | 61.71 ± 2.7% | | 0.99 | 4.85 | 1.05 |
| reported/i787-keywords/compile | 1 | 39.62 ± 12.2% | not timed | not timed | 2.58 ± 0.6% | 21.33 ± 21.6% | not timed | not timed | 40.25 ± 1.3% | | 0.98 | 15.33 | 1.86 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 387.72 ± 8.4% | not timed | not timed | 154.27 ± 0.2% | 685.39 ± 12.9% | not timed | not timed | 390.38 ± 2.2% | | 0.99 | 2.51 | 0.57 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 50.73 ± 5.5% | not timed | not timed | 4.89 ± 0.9% | 54.95 ± 7.6% | not timed | not timed | 52.61 ± 5.7% | | 0.96 | 10.38 | 0.92 |
| unicode/compile/one-letter | 53 | 7.98 ± 12.2% | not timed | not timed | 5.53 ± 0.4% | 77.34 ± 6.8% | not timed | not timed | 8.18 ± 3.8% | | 0.98 | 1.44 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.29 ± 14.0% | not timed | not timed | 0.11 ± 1.0% | 77.99 ± 4.6% | not timed | not timed | 1.32 ± 16.8% | | 0.97 | 11.41 | 0.0165 |
| unicode/compile/fifty-letters-ascii | 1 | 256.73 ± 4.2% | not timed | not timed | 60.37 ± 0.2% | 219.97 ± 17.9% | not timed | not timed | 256.94 ± 3.6% | | 1.00 | 4.25 | 1.17 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 393.68 ± 8.1% | not timed | not timed | 44.16 ± 1.6% | 790.34 ± 7.6% | not timed | not timed | 398.95 ± 3.3% | | 0.99 | 8.92 | 0.50 |
| unicode/compile/match-every-line-ascii | 4 | 676.07 ± 12.6% | not timed | not timed | 180.45 ± 0.1% | 786.55 ± 10.0% | not timed | not timed | 676.17 ± 7.0% | | 1.00 | 3.75 | 0.86 |
| unicode/compile/negated-class-matches-codepoint | 1 | 326.74 ± 5.3% | not timed | not timed | 46.25 ± 0.3% | 1480.79 ± 2.3% | not timed | not timed | 335.76 ± 4.8% | | 0.97 | 7.07 | 0.22 |
| wild/bibleref/compile | 3 | 7.10 ± 5.9% | not timed | not timed | 2.43 ± 0.7% | 39.91 ± 14.1% | not timed | not timed | 7.30 ± 1.9% | | 0.97 | 2.92 | 0.18 |
| wild/url/compile | 1 | 0.70 ± 17.2% | not timed | not timed | 0.16 ± 0.4% | 0.52 ± 23.1% | not timed | not timed | 0.70 ± 5.5% | | 1.00 | 4.48 | 1.35 |

