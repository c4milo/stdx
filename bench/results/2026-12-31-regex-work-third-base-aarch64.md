# bench-regex

| Field | Value |
|---|---|
| Commit | e80c806c |
| Version | v0.14.0+39 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/52969251503 |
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
| literal: a word | 217 | 19095.58 ± 1.0% | 10684.06 ± 0.9% | 32.08 ± 0.4% | 17944.61 ± 2.4% | 9135.91 ± 7.0% | 17.61 ± 0.4% | 86.78 ± 0.5% | 19199.67 ± 2.3% | 1.79 | 0.99 | 1.06 | 2.09 |
| literal: a word that is not there | 0 | 21363.72 ± 2.2% | 9816.01 ± 1.7% | 32.17 ± 0.2% | 19638.84 ± 2.3% | 29254.11 ± 2.4% | 17.36 ± 0.4% | 82.71 ± 0.2% | 21543.36 ± 1.6% | 2.18 | 0.99 | 1.09 | 0.73 |
| literal: one of four words | 661 | 6394.26 ± 0.4% | 1773.61 ± 0.2% | 16.09 ± 0.3% | 3942.30 ± 0.3% | 21.89 ± 0.1% | 5.47 ± 0.1% | 6.94 ± 0.5% | 6396.86 ± 0.3% | 3.61 | 1.00 | 1.62 | 292.14 |
| literal: a word in any case | 217 | 14226.28 ± 0.2% | 1896.55 ± 0.2% | 22.96 ± 0.3% | 3963.60 ± 0.2% | 38.00 ± 1.3% | refused | differs | 14252.24 ± 0.5% | 7.50 | 1.00 | 3.59 | 374.39 |
| literal: an href attribute | 33 | 15544.65 ± 2.3% | 609.93 ± 0.1% | 29.65 ± 0.3% | 17048.44 ± 1.8% | 2256.87 ± 6.4% | 13.40 ± 0.6% | 75.77 ± 0.3% | 15703.07 ± 2.5% | 25.49 | 0.99 | 0.91 | 6.89 |
| literal: a word, second text | 123 | 19745.64 ± 1.3% | 4518.14 ± 0.2% | 31.71 ± 0.3% | 18227.40 ± 1.6% | 7496.71 ± 4.3% | 20.38 ± 0.5% | 70.86 ± 0.4% | 19661.83 ± 1.0% | 4.37 | 1.00 | 1.08 | 2.63 |
| class: two capitalized words | 1331 | 1156.55 ± 0.2% | 603.62 ± 0.2% | 29.73 ± 0.2% | 582.59 ± 0.1% | 40.68 ± 8.4% | 14.87 ± 0.3% | 68.91 ± 0.2% | 1155.21 ± 0.2% | 1.92 | 1.00 | 1.99 | 28.43 |
| class: a word that ends in ing | 3399 | 576.69 ± 0.2% | 575.65 ± 0.5% | 20.37 ± 0.2% | 547.42 ± 0.1% | 29.63 ± 9.3% | 8.26 ± 0.1% | 18.42 ± 2.2% | 576.84 ± 0.4% | 1.00 | 1.00 | 1.05 | 19.46 |
| class: a word in capitals | 2332 | 1535.99 ± 0.5% | 607.64 ± 0.1% | 31.59 ± 0.1% | 572.00 ± 0.3% | 43.48 ± 0.2% | 17.30 ± 0.3% | 83.20 ± 0.4% | 1532.11 ± 0.3% | 2.53 | 1.00 | 2.69 | 35.32 |
| class: a number | 8288 | 2642.89 ± 0.5% | 846.08 ± 0.1% | 31.18 ± 0.4% | 1723.97 ± 0.2% | 39.65 ± 16.0% | 0.56 ± 0.3% | 56.81 ± 0.6% | 2649.27 ± 0.7% | 3.12 | 1.00 | 1.53 | 66.66 |
| class: two capitalized words, second text | 5359 | 524.97 ± 0.2% | 532.06 ± 0.2% | 26.83 ± 0.1% | 485.39 ± 0.1% | 34.19 ± 10.2% | 17.35 ± 0.3% | 64.09 ± 0.1% | 524.41 ± 0.3% | 0.99 | 1.00 | 1.08 | 15.36 |
| other: a word between two words | 6104 | 779.18 ± 0.1% | 604.42 ± 0.1% | 26.89 ± 0.3% | 739.13 ± 0.3% | 108.75 ± 10.3% | 11.33 ± 0.1% | 69.97 ± 0.3% | 778.86 ± 0.3% | 1.29 | 1.00 | 1.05 | 7.16 |
| other: a number before a unit, second text | 1481 | 6095.31 ± 0.7% | 1134.43 ± 0.5% | 30.12 ± 0.1% | 5646.51 ± 0.4% | 40.77 ± 2.0% | 18.43 ± 0.2% | 66.87 ± 0.4% | 6088.84 ± 0.5% | 5.37 | 1.00 | 1.08 | 149.49 |
| other: a heading's start tag | 110 | 14152.09 ± 1.7% | 744.01 ± 0.1% | 31.10 ± 0.3% | 1706.23 ± 0.2% | 1578.25 ± 6.7% | 16.42 ± 0.6% | 89.12 ± 0.3% | 14144.03 ± 1.2% | 19.02 | 1.00 | 8.29 | 8.97 |
| other: a whole word | 217 | 15872.79 ± 1.4% | 600.55 ± 0.6% | 32.53 ± 0.4% | 14484.16 ± 0.6% | 49.24 ± 0.6% | 13.30 ± 0.2% | 56.16 ± 0.7% | 16099.29 ± 0.8% | 26.43 | 0.99 | 1.10 | 322.38 |
| other: a line's first word, second text | 3716 | 2600.59 ± 0.5% | 596.29 ± 0.1% | 34.94 ± 0.4% | 1723.48 ± 0.4% | 62.19 ± 5.8% | refused | refused | 2614.95 ± 1.0% | 4.36 | 0.99 | 1.51 | 41.82 |
| other: fourteen octets before an x | 87 | 21670.57 ± 2.5% | 239.37 ± 0.3% | 7.74 ± 0.2% | 4036.45 ± 1.5% | 10.65 ± 0.1% | differs | 17.77 ± 0.3% | 21570.56 ± 3.3% | 90.53 | 1.00 | 5.37 | 2033.85 |
| other: a Greek word | 21815 | 529.50 ± 0.4% | 425.44 ± 0.2% | 41.41 ± 0.1% | 289.97 ± 0.3% | 47.47 ± 11.4% | differs | refused | 529.59 ± 0.9% | 1.24 | 1.00 | 1.83 | 11.16 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.44 ± 0.5% | 29.41 ± 0.2% | 1.02 ± 0.2% | 19.84 ± 0.4% | 2.75 ± 0.5% | differs | 4.01 ± 0.1% | 29.46 ± 0.3% | 1.00 | 1.00 | 1.48 | 10.70 |
| a UUID | 32895 | 24.17 ± 0.3% | 23.94 ± 0.2% | 0.84 ± 0.2% | 15.16 ± 0.5% | 3.11 ± 0.7% | 0.75 ± 0.5% | 3.58 ± 0.2% | 24.05 ± 0.1% | 1.01 | 1.00 | 1.59 | 7.76 |
| an IPv4 address | 33176 | 38.70 ± 0.2% | 38.66 ± 0.2% | 2.32 ± 0.2% | 29.46 ± 0.3% | 6.69 ± 0.2% | differs | 4.19 ± 0.2% | 38.63 ± 0.2% | 1.00 | 1.00 | 1.31 | 5.79 |
| a date and time | 32954 | 34.08 ± 0.1% | 34.26 ± 0.1% | 1.64 ± 0.2% | 21.54 ± 0.3% | 7.05 ± 0.1% | 1.30 ± 0.4% | 7.15 ± 0.4% | 34.14 ± 0.3% | 0.99 | 1.00 | 1.58 | 4.83 |
| a field path | 32606 | 32.55 ± 0.2% | 32.73 ± 0.1% | 1.15 ± 0.1% | 23.33 ± 0.5% | 3.52 ± 0.7% | differs | 2.96 ± 0.3% | 32.74 ± 0.1% | 0.99 | 0.99 | 1.39 | 9.23 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.43 ± 0.3% | 11.48 ± 0.5% | 11.51 ± 0.7% | 12.10 ± 0.1% | 4.93 ± 1.5% | 0.98 ± 0.8% | none | 11.49 ± 1.2% | 1.00 | 0.99 | 0.94 | 2.32 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 253.66 ± 0.3% | 253.51 ± 0.3% | 298.00 ± 0.2% | 86.19 ± 0.4% | 217.84 ± 0.7% | 500.38 ± 1.6% | 3895.29 ± 0.6% | 253.72 ± 0.6% | 1.00 | 1.00 | 2.94 | 1.16 |
| a UUID | 62 | 179.81 ± 0.2% | 179.63 ± 0.3% | 201.72 ± 0.3% | 46.13 ± 1.0% | 97.86 ± 1.7% | 204.53 ± 2.4% | 4270.06 ± 0.5% | 179.79 ± 0.3% | 1.00 | 1.00 | 3.90 | 1.84 |
| an IPv4 address | 29 | 415.92 ± 0.8% | 416.35 ± 1.2% | 551.71 ± 0.7% | 77.46 ± 0.8% | 127.62 ± 16.7% | 310.48 ± 1.0% | 7611.89 ± 0.3% | 416.09 ± 0.3% | 1.00 | 1.00 | 5.37 | 3.26 |
| a date and time | 56 | 265.76 ± 0.2% | 265.90 ± 0.1% | 314.59 ± 0.3% | 72.34 ± 0.1% | 133.06 ± 15.8% | 346.89 ± 1.9% | 4875.82 ± 1.2% | 265.82 ± 0.1% | 1.00 | 1.00 | 3.67 | 2.00 |
| a field path | 39 | 276.49 ± 0.4% | 275.86 ± 0.6% | 331.13 ± 0.5% | 78.97 ± 1.0% | 197.64 ± 1.2% | 533.83 ± 4.8% | 4952.83 ± 0.9% | 277.12 ± 0.6% | 1.00 | 1.00 | 3.50 | 1.40 |
| literal: a word | 7 | 577.79 ± 0.3% | 618.94 ± 0.3% | 979.29 ± 0.2% | 508.55 ± 0.2% | 603.62 ± 5.8% | 984.62 ± 0.2% | 30723.74 ± 0.3% | 576.57 ± 0.4% | 0.93 | 1.00 | 1.14 | 0.96 |
| literal: a word that is not there | 8 | 547.35 ± 0.2% | 588.50 ± 0.3% | 909.79 ± 0.0% | 465.15 ± 0.2% | 582.59 ± 2.3% | 930.28 ± 0.9% | 29314.00 ± 0.5% | 547.95 ± 0.4% | 0.93 | 1.00 | 1.18 | 0.94 |
| literal: one of four words | 26 | 234.51 ± 0.5% | 348.11 ± 0.6% | 438.93 ± 0.6% | 49.92 ± 0.8% | 234.58 ± 2.8% | 380.00 ± 0.3% | 15742.35 ± 0.7% | 234.31 ± 0.7% | 0.67 | 1.00 | 4.70 | 1.00 |
| literal: a word in any case | 11 | 437.71 ± 0.7% | 467.45 ± 0.5% | 645.13 ± 0.7% | 15.64 ± 0.1% | 633.34 ± 2.1% | refused | 23562.90 ± 0.4% | 438.30 ± 0.4% | 0.94 | 1.00 | 27.99 | 0.69 |
| literal: an href attribute | 12 | 304.13 ± 0.3% | 313.29 ± 0.1% | 383.62 ± 0.3% | 10.76 ± 11.4% | 482.82 ± 2.1% | 777.94 ± 0.8% | 22142.36 ± 0.2% | 303.90 ± 0.4% | 0.97 | 1.00 | 28.25 | 0.63 |
| literal: a word, second text | 10 | 496.33 ± 0.3% | 539.28 ± 0.4% | 798.46 ± 0.2% | 395.49 ± 0.4% | 512.63 ± 2.4% | 799.64 ± 0.4% | 27212.04 ± 0.3% | 495.97 ± 0.4% | 0.92 | 1.00 | 1.25 | 0.97 |
| class: two capitalized words | 23 | 425.68 ± 0.3% | 446.98 ± 0.1% | 605.16 ± 0.3% | 101.05 ± 0.2% | 487.58 ± 1.1% | 749.38 ± 0.5% | 6624.44 ± 1.1% | 425.56 ± 0.2% | 0.95 | 1.00 | 4.21 | 0.87 |
| class: a word that ends in ing | 9 | 553.08 ± 0.5% | 609.08 ± 0.7% | 948.56 ± 0.2% | 134.07 ± 1.7% | 740.39 ± 2.2% | 1159.88 ± 0.7% | 16260.04 ± 0.2% | 553.22 ± 0.3% | 0.91 | 1.00 | 4.13 | 0.75 |
| class: a word in capitals | 16 | 518.86 ± 0.4% | 547.91 ± 0.4% | 805.49 ± 0.1% | 136.81 ± 1.1% | 734.96 ± 1.8% | 1073.47 ± 1.0% | 8733.35 ± 0.3% | 518.87 ± 0.3% | 0.95 | 1.00 | 3.79 | 0.71 |
| class: a number | 6 | 675.07 ± 0.3% | 724.91 ± 0.3% | 1247.13 ± 0.2% | 42.22 ± 0.4% | 1372.87 ± 0.5% | 1977.80 ± 1.9% | 23062.84 ± 0.5% | 674.08 ± 0.4% | 0.93 | 1.00 | 15.99 | 0.49 |
| class: two capitalized words, second text | 23 | 425.56 ± 0.3% | 447.03 ± 0.4% | 605.87 ± 0.3% | 100.43 ± 2.2% | 491.25 ± 2.3% | 790.89 ± 0.9% | 6624.62 ± 0.2% | 425.81 ± 0.2% | 0.95 | 1.00 | 4.24 | 0.87 |
| other: a word between two words | 13 | 483.56 ± 0.4% | 500.54 ± 0.5% | 708.27 ± 0.3% | 132.59 ± 0.4% | 488.86 ± 1.0% | 842.38 ± 0.7% | 15041.11 ± 0.5% | 482.86 ± 0.4% | 0.97 | 1.00 | 3.65 | 0.99 |
| other: a number before a unit, second text | 15 | 439.09 ± 0.4% | 481.73 ± 0.2% | 671.92 ± 0.2% | 39.78 ± 0.4% | 618.94 ± 0.7% | 936.70 ± 0.2% | 15219.20 ± 0.7% | 439.60 ± 0.1% | 0.91 | 1.00 | 11.04 | 0.71 |
| other: a heading's start tag | 13 | 321.10 ± 0.3% | 326.15 ± 0.4% | 403.98 ± 0.7% | 11.37 ± 16.7% | 607.58 ± 2.0% | 903.27 ± 0.3% | 18512.71 ± 0.5% | 321.61 ± 0.3% | 0.98 | 1.00 | 28.25 | 0.53 |
| other: a whole word | 11 | 510.44 ± 0.3% | 541.70 ± 0.4% | 798.21 ± 0.1% | 120.11 ± 1.9% | 549.22 ± 3.6% | 842.17 ± 0.3% | 27049.37 ± 0.1% | 510.68 ± 0.2% | 0.94 | 1.00 | 4.25 | 0.93 |
| other: a line's first word, second text | 17 | 514.31 ± 1.0% | 545.79 ± 0.5% | 808.06 ± 0.2% | 128.28 ± 0.2% | 700.18 ± 5.7% | refused | refused | 515.48 ± 0.2% | 0.94 | 1.00 | 4.01 | 0.73 |
| other: fourteen octets before an x | 16 | 104.68 ± 0.5% | 149.62 ± 0.3% | 165.48 ± 0.2% | 7.36 ± 3.4% | 447.23 ± 4.4% | 446.06 ± 1.2% | 12666.99 ± 2.6% | 104.82 ± 0.3% | 0.70 | 1.00 | 14.22 | 0.23 |
| other: a Greek word | 8 | 504.26 ± 0.5% | 634.34 ± 0.6% | 1012.76 ± 0.2% | 14.00 ± 4.8% | 1361.67 ± 2.0% | 1892.64 ± 0.8% | refused | 504.25 ± 0.4% | 0.79 | 1.00 | 36.02 | 0.37 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17242.61 ± 1.8% | not timed | not timed | 16072.67 ± 1.5% | 1957.95 ± 20.3% | not timed | not timed | 17316.89 ± 1.2% | | 1.00 | 1.07 | 8.81 |
| 01-literal/sherlock-casei-en | 522 | 11651.90 ± 2.3% | not timed | not timed | 3586.05 ± 0.3% | 32.25 ± 0.2% | not timed | not timed | 11707.87 ± 1.7% | | 1.00 | 3.25 | 361.32 |
| 01-literal/sherlock-ru | 724 | 17922.15 ± 1.1% | not timed | not timed | 17245.55 ± 0.8% | 1522.78 ± 22.2% | not timed | not timed | 17849.70 ± 0.8% | | 1.00 | 1.04 | 11.77 |
| 01-literal/sherlock-casei-ru | 746 | 6103.62 ± 0.3% | not timed | not timed | 3322.90 ± 0.1% | 31.33 ± 0.2% | not timed | not timed | 6155.83 ± 0.1% | | 0.99 | 1.84 | 194.79 |
| 01-literal/sherlock-zh | 30 | 18319.24 ± 1.0% | not timed | not timed | 18510.51 ± 2.0% | 2668.44 ± 6.4% | not timed | not timed | 18350.36 ± 0.6% | | 1.00 | 0.99 | 6.87 |
| 02-literal-alternate/sherlock-en | 714 | 6110.03 ± 0.6% | not timed | not timed | 3932.58 ± 0.3% | 16.62 ± 0.1% | not timed | not timed | 6121.91 ± 0.5% | | 1.00 | 1.55 | 367.52 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1964.69 ± 1.1% | not timed | not timed | 697.57 ± 0.2% | 11.01 ± 0.2% | not timed | not timed | 1971.48 ± 1.0% | | 1.00 | 2.82 | 178.37 |
| 02-literal-alternate/sherlock-ru | 899 | 5500.02 ± 0.1% | not timed | not timed | 3257.14 ± 0.1% | 22.67 ± 0.1% | not timed | not timed | 5563.39 ± 0.2% | | 0.99 | 1.69 | 242.66 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2046.25 ± 2.0% | not timed | not timed | 1232.21 ± 0.1% | 9.11 ± 0.0% | not timed | not timed | 2047.96 ± 0.5% | | 1.00 | 1.66 | 224.64 |
| 02-literal-alternate/sherlock-zh | 207 | 7252.50 ± 0.5% | not timed | not timed | 4157.70 ± 0.2% | 31.01 ± 0.1% | not timed | not timed | 7253.53 ± 0.3% | | 1.00 | 1.74 | 233.91 |
| 03-date/ascii | 111817 | 133.10 ± 1.5% | not timed | not timed | 96.17 ± 0.3% | 0.20 ± 2.2% | not timed | not timed | 133.71 ± 0.8% | | 1.00 | 1.38 | 668.35 |
| 04-ruff-noqa/real | 84 | 445.17 ± 0.1% | not timed | not timed | 476.58 ± 0.1% | 19.86 ± 1.4% | not timed | not timed | 445.60 ± 0.1% | | 1.00 | 0.93 | 22.42 |
| 04-ruff-noqa/tweaked | 44 | 833.80 ± 0.1% | not timed | not timed | 470.86 ± 0.0% | 363.08 ± 0.5% | not timed | not timed | 834.00 ± 0.3% | | 1.00 | 1.77 | 2.30 |
| 05-lexer-veryl/single | 124800 | 5.85 ± 3.9% | not timed | not timed | 5.39 ± 0.6% | 0.20 ± 4.4% | not timed | not timed | 5.85 ± 0.3% | | 1.00 | 1.09 | 29.20 |
| 06-cloud-flare-redos/original | 107 | 445.52 ± 1.8% | not timed | not timed | 216.71 ± 0.1% | 24.98 ± 0.1% | not timed | not timed | 446.11 ± 1.0% | | 1.00 | 2.06 | 17.83 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.86 ± 0.1% | not timed | not timed | 228.41 ± 0.1% | 26.73 ± 0.4% | not timed | not timed | 445.61 ± 0.1% | | 1.00 | 1.95 | 16.68 |
| 06-cloud-flare-redos/simplified-long | 10000 | 621.02 ± 0.2% | not timed | not timed | 255.76 ± 0.1% | 28.86 ± 0.1% | not timed | not timed | 621.12 ± 0.0% | | 1.00 | 2.43 | 21.52 |
| 07-unicode-character-data/parse-line | 558784 | 238.08 ± 8.6% | not timed | not timed | 181.59 ± 0.1% | 41.97 ± 0.3% | not timed | not timed | 245.97 ± 0.9% | | 0.97 | 1.31 | 5.67 |
| 08-words/all-english | 56691 | 125.38 ± 0.7% | not timed | not timed | 82.35 ± 0.2% | 11.73 ± 5.3% | not timed | not timed | 125.28 ± 0.2% | | 1.00 | 1.52 | 10.69 |
| 08-words/long-english | 839 | 616.05 ± 0.5% | not timed | not timed | 597.43 ± 0.1% | 32.57 ± 7.2% | not timed | not timed | 616.45 ± 0.5% | | 1.00 | 1.03 | 18.91 |
| 09-aws-keys/full | 0 | 999.17 ± 0.2% | not timed | not timed | 501.19 ± 0.2% | 64.34 ± 0.2% | not timed | not timed | 1000.15 ± 0.1% | | 1.00 | 1.99 | 15.53 |
| 09-aws-keys/quick | 0 | 965.05 ± 0.3% | not timed | not timed | 999.81 ± 0.2% | 417.49 ± 0.9% | not timed | not timed | 965.70 ± 0.2% | | 1.00 | 0.97 | 2.31 |
| 10-bounded-repeat/letters-en | 1833 | 580.41 ± 2.6% | not timed | not timed | 518.96 ± 0.3% | 19.50 ± 0.2% | not timed | not timed | 576.15 ± 3.3% | | 1.01 | 1.12 | 29.76 |
| 10-bounded-repeat/letters-ru | 3475 | 504.27 ± 1.6% | not timed | not timed | 478.05 ± 0.1% | 21.49 ± 10.4% | not timed | not timed | 508.91 ± 1.8% | | 0.99 | 1.05 | 23.47 |
| 10-bounded-repeat/context | 53 | 106.73 ± 2.0% | not timed | not timed | 66.03 ± 3.8% | 19.82 ± 0.2% | not timed | not timed | 106.06 ± 5.5% | | 1.01 | 1.62 | 5.38 |
| 10-bounded-repeat/capitals | 11 | 634.50 ± 8.1% | not timed | not timed | 616.47 ± 0.1% | 36.61 ± 0.1% | not timed | not timed | 636.87 ± 8.2% | | 1.00 | 1.03 | 17.33 |
| 11-unstructured-to-json/extract | 600 | 90.45 ± 0.9% | not timed | not timed | 78.55 ± 0.1% | 48.93 ± 0.9% | not timed | not timed | 90.71 ± 0.8% | | 1.00 | 1.15 | 1.85 |
| 12-dictionary/single | 1 | 560.22 ± 1.8% | not timed | not timed | 559.03 ± 0.1% | 0.40 ± 0.2% | not timed | not timed | 561.45 ± 1.1% | | 1.00 | 1.00 | 1396.69 |
| 14-quadratic/1x | 100 | 22.72 ± 4.0% | not timed | not timed | 10.06 ± 0.3% | 0.96 ± 2.3% | not timed | not timed | 22.70 ± 1.4% | | 1.00 | 2.26 | 23.57 |
| 14-quadratic/2x | 200 | 20.10 ± 1.7% | not timed | not timed | 5.55 ± 0.1% | 0.53 ± 1.4% | not timed | not timed | 20.09 ± 0.6% | | 1.00 | 3.62 | 37.92 |
| 14-quadratic/10x | 1000 | 12.48 ± 0.5% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.7% | not timed | not timed | 12.47 ± 0.9% | | 1.00 | 10.29 | 108.42 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.10 ± 0.5% | not timed | not timed | 0.34 ± 0.4% | 0.55 ± 8.3% | not timed | not timed | 1.10 ± 1.6% | | 1.00 | 3.21 | 2.01 |
| 04-ruff-noqa/compile-real | 1 | 115.19 ± 1.2% | not timed | not timed | 13.88 ± 0.5% | 136.25 ± 1.4% | not timed | not timed | 115.69 ± 0.9% | | 1.00 | 8.30 | 0.85 |
| 05-lexer-veryl/compile-single | 1 | 14.33 ± 1.3% | not timed | not timed | 2.56 ± 1.0% | 6.41 ± 2.2% | not timed | not timed | 14.38 ± 1.5% | | 1.00 | 5.60 | 2.24 |
| 07-unicode-character-data/compile | 1 | 114.81 ± 0.4% | not timed | not timed | 26.27 ± 0.3% | 35.43 ± 2.7% | not timed | not timed | 115.60 ± 1.2% | | 0.99 | 4.37 | 3.24 |
| 09-aws-keys/compile-full | 1 | 55.08 ± 0.7% | not timed | not timed | 8.36 ± 0.7% | 22.96 ± 1.9% | not timed | not timed | 55.15 ± 1.5% | | 1.00 | 6.59 | 2.40 |
| 09-aws-keys/compile-quick | 1 | 195.64 ± 1.5% | not timed | not timed | 48.41 ± 0.3% | 131.79 ± 0.9% | not timed | not timed | 197.22 ± 1.0% | | 0.99 | 4.04 | 1.48 |
| 10-bounded-repeat/compile-context | 1 | 69.08 ± 0.3% | not timed | not timed | 11.17 ± 0.4% | 15.75 ± 35.5% | not timed | not timed | 68.62 ± 2.8% | | 1.01 | 6.18 | 4.39 |
| 10-bounded-repeat/compile-capitals | 1 | 82.13 ± 1.7% | not timed | not timed | 8.07 ± 0.2% | 23.46 ± 2.2% | not timed | not timed | 82.09 ± 0.5% | | 1.00 | 10.18 | 3.50 |
| 11-unstructured-to-json/compile | 1 | 180.73 ± 1.2% | not timed | not timed | 41.05 ± 0.8% | 67.24 ± 4.0% | not timed | not timed | 180.85 ± 0.2% | | 1.00 | 4.40 | 2.69 |
| 12-dictionary/compile-single | 1 | 0.34 ± 1.4% | not timed | not timed | 0.07 ± 18.6% | 0.09 ± 8.8% | not timed | not timed | 0.35 ± 1.8% | | 1.00 | 5.15 | 3.65 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.95 ± 2.3% | not timed | not timed | 6.74 ± 0.1% | 0.55 ± 16.7% | not timed | not timed | 7.94 ± 5.6% | | 1.00 | 1.18 | 14.34 |
| dictionary/search/english-10 | 690 | 372.76 ± 5.8% | not timed | not timed | 165.53 ± 0.5% | 0.00 ± 0.5% | not timed | not timed | 426.58 ± 6.9% | | 0.87 | 2.25 | 139066.12 |
| dictionary/search/english-15 | 15 | 558.16 ± 1.3% | not timed | not timed | 560.60 ± 0.2% | 0.37 ± 0.3% | not timed | not timed | 559.50 ± 1.5% | | 1.00 | 1.00 | 1524.69 |
| folly/awyer-inn-busted | 1 | 21410.86 ± 0.4% | not timed | not timed | 143.20 ± 0.3% | 43.85 ± 0.3% | not timed | not timed | 21641.91 ± 0.3% | | 0.99 | 149.52 | 488.23 |
| folly/literal-never-match-rare | 0 | 20791.48 ± 1.1% | not timed | not timed | 19567.07 ± 1.2% | 39722.00 ± 1.5% | not timed | not timed | 20771.52 ± 0.9% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12646.44 ± 8.0% | not timed | not timed | 19602.30 ± 4.4% | 2178.98 ± 1.2% | not timed | not timed | 12657.08 ± 3.0% | | 1.00 | 0.65 | 5.80 |
| folly/literal-never-match-tricksy | 1 | 8880.98 ± 0.4% | not timed | not timed | 4408.24 ± 0.1% | 3054.20 ± 0.2% | not timed | not timed | 8904.91 ± 0.2% | | 1.00 | 2.01 | 2.91 |
| grep/every-line | 239963 | 1299.40 ± 0.5% | not timed | not timed | 961.05 ± 0.2% | 362.16 ± 16.1% | not timed | not timed | 1304.97 ± 0.4% | | 1.00 | 1.35 | 3.59 |
| grep/long-words-ascii | 5073 | 527.05 ± 0.4% | not timed | not timed | 469.12 ± 0.2% | 46.17 ± 6.2% | not timed | not timed | 525.62 ± 0.1% | | 1.00 | 1.12 | 11.42 |
| imported/leipzig/twain | 811 | 17775.82 ± 6.4% | not timed | not timed | 18391.49 ± 5.5% | 11461.95 ± 14.5% | not timed | not timed | 18238.95 ± 6.7% | | 0.97 | 0.97 | 1.55 |
| imported/leipzig/twain-insensitive | 965 | 9452.65 ± 2.1% | not timed | not timed | 4175.05 ± 1.6% | 37.39 ± 1.0% | not timed | not timed | 9422.18 ± 2.5% | | 1.00 | 2.26 | 252.84 |
| imported/leipzig/shing | 1540 | 12878.41 ± 10.2% | not timed | not timed | 12171.85 ± 9.7% | 34.03 ± 0.1% | not timed | not timed | 13133.41 ± 5.5% | | 0.98 | 1.06 | 378.39 |
| imported/leipzig/huck-saw | 262 | 7765.17 ± 1.4% | not timed | not timed | 5180.90 ± 1.6% | 31.61 ± 0.0% | not timed | not timed | 7736.36 ± 5.3% | | 1.00 | 1.50 | 245.65 |
| imported/leipzig/word-ending-nn | 262 | 604.00 ± 0.2% | not timed | not timed | 617.75 ± 0.1% | 24.89 ± 0.3% | not timed | not timed | 604.68 ± 0.6% | | 1.00 | 0.98 | 24.27 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9669.43 ± 4.8% | not timed | not timed | 4266.63 ± 2.8% | 11.51 ± 0.1% | not timed | not timed | 9800.05 ± 3.6% | | 0.99 | 2.27 | 840.11 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7741.69 ± 1.8% | not timed | not timed | 5405.16 ± 2.5% | 16.91 ± 0.0% | not timed | not timed | 7727.27 ± 2.9% | | 1.00 | 1.43 | 457.72 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4109.33 ± 0.8% | not timed | not timed | 410.62 ± 2.1% | 11.05 ± 0.0% | not timed | not timed | 4085.20 ± 9.9% | | 1.01 | 10.01 | 371.92 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7157.06 ± 2.3% | not timed | not timed | 615.16 ± 0.1% | 11.12 ± 0.2% | not timed | not timed | 7175.43 ± 2.9% | | 1.00 | 11.63 | 643.90 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6974.25 ± 1.3% | not timed | not timed | 615.29 ± 0.0% | 9.74 ± 0.0% | not timed | not timed | 7004.87 ± 3.0% | | 1.00 | 11.33 | 715.69 |
| imported/leipzig/tom-river | 2 | 6256.61 ± 3.3% | not timed | not timed | 5044.47 ± 0.8% | 30.93 ± 0.1% | not timed | not timed | 6389.34 ± 16.5% | | 0.98 | 1.24 | 202.31 |
| imported/leipzig/ing | 78424 | 602.80 ± 1.0% | not timed | not timed | 572.73 ± 0.1% | 28.26 ± 4.3% | not timed | not timed | 602.42 ± 0.7% | | 1.00 | 1.05 | 21.33 |
| imported/leipzig/ing-whitespace | 55248 | 1892.57 ± 1.7% | not timed | not timed | 2059.87 ± 0.4% | 20.52 ± 2.9% | not timed | not timed | 1896.62 ± 0.8% | | 1.00 | 0.92 | 92.22 |
| imported/leipzig/awyer-inn | 209 | 6269.55 ± 1.4% | not timed | not timed | 4227.91 ± 2.3% | 22.68 ± 0.0% | not timed | not timed | 6297.08 ± 1.1% | | 1.00 | 1.48 | 276.46 |
| imported/leipzig/quotes-bounded | 8886 | 2458.14 ± 0.5% | not timed | not timed | 2920.01 ± 0.9% | 38.32 ± 0.1% | not timed | not timed | 2443.56 ± 0.4% | | 1.01 | 0.84 | 64.14 |
| imported/leipzig/non-ascii-alternate | 2 | 12625.62 ± 74.3% | not timed | not timed | 5559.51 ± 35.8% | 50.94 ± 0.1% | not timed | not timed | 12635.21 ± 74.8% | | 1.00 | 2.27 | 247.87 |
| imported/leipzig/math-symbols | 69 | 1980.88 ± 0.8% | not timed | not timed | 613.33 ± 0.1% | 36.57 ± 0.1% | not timed | not timed | 1983.83 ± 0.5% | | 1.00 | 3.23 | 54.17 |
| imported/leipzig/bounded-strings-ending-z | 0 | 573.66 ± 0.1% | not timed | not timed | 617.59 ± 0.1% | 22.48 ± 0.2% | not timed | not timed | 576.03 ± 0.1% | | 1.00 | 0.93 | 25.52 |
| imported/lh3lh3-reb/uri | 17549 | 914.08 ± 0.1% | not timed | not timed | 1076.00 ± 0.3% | 27.90 ± 2.3% | not timed | not timed | 916.83 ± 0.1% | | 1.00 | 0.85 | 32.76 |
| imported/lh3lh3-reb/email | 15057 | 1322.83 ± 0.1% | not timed | not timed | 1173.96 ± 0.2% | 30.85 ± 2.3% | not timed | not timed | 1325.63 ± 0.1% | | 1.00 | 1.13 | 42.89 |
| imported/lh3lh3-reb/date | 668 | 1100.75 ± 0.5% | not timed | not timed | 1045.70 ± 0.2% | 51.45 ± 3.8% | not timed | not timed | 1107.98 ± 0.2% | | 0.99 | 1.05 | 21.39 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 661.57 ± 0.1% | not timed | not timed | 424.18 ± 0.1% | 15.79 ± 1.2% | not timed | not timed | 660.57 ± 4.7% | | 1.00 | 1.56 | 41.91 |
| imported/mariomka/email | 92 | 22862.26 ± 1.1% | not timed | not timed | 28491.82 ± 1.8% | 32.83 ± 0.1% | not timed | not timed | 23112.09 ± 1.0% | | 0.99 | 0.80 | 696.46 |
| imported/mariomka/uri | 5301 | 5215.49 ± 1.6% | not timed | not timed | 5984.22 ± 1.0% | 32.78 ± 0.3% | not timed | not timed | 5318.90 ± 1.5% | | 0.98 | 0.87 | 159.11 |
| imported/mariomka/ip | 5 | 2574.90 ± 3.3% | not timed | not timed | 2920.18 ± 0.5% | 21.03 ± 0.1% | not timed | not timed | 2563.72 ± 3.2% | | 1.00 | 0.88 | 122.45 |
| imported/rsc/no-exponential | 0 | 597.83 ± 0.3% | not timed | not timed | 320.19 ± 0.1% | 23.81 ± 0.3% | not timed | not timed | 602.04 ± 0.1% | | 0.99 | 1.87 | 25.11 |
| imported/rsc/literal | 1 | 2365.73 ± 2.5% | not timed | not timed | 1553.94 ± 1.5% | 188.30 ± 18.4% | not timed | not timed | 2373.72 ± 4.8% | | 1.00 | 1.52 | 12.56 |
| imported/rsc/not-literal | 2 | 872.95 ± 0.3% | not timed | not timed | 731.73 ± 0.4% | 46.17 ± 3.0% | not timed | not timed | 873.00 ± 10.3% | | 1.00 | 1.19 | 18.91 |
| imported/rsc/match-class | 1 | 1721.85 ± 0.5% | not timed | not timed | 1620.67 ± 0.2% | 57.87 ± 15.0% | not timed | not timed | 1723.47 ± 2.4% | | 1.00 | 1.06 | 29.75 |
| imported/rsc/match-class-in-range | 1 | 1729.26 ± 0.2% | not timed | not timed | 2306.72 ± 2.4% | 59.70 ± 6.8% | not timed | not timed | 1717.00 ± 2.8% | | 1.01 | 0.75 | 28.96 |
| imported/rsc/match-class-unicode | 1 | 551.15 ± 0.3% | not timed | not timed | 517.68 ± 0.1% | 72.22 ± 0.4% | not timed | not timed | 550.72 ± 0.2% | | 1.00 | 1.06 | 7.63 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1446.05 ± 0.2% | not timed | not timed | 941.89 ± 0.1% | 229.48 ± 0.2% | not timed | not timed | 1452.70 ± 0.1% | | 1.00 | 1.54 | 6.30 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21692.13 ± 0.1% | not timed | not timed | 14219.16 ± 0.3% | 3440.24 ± 0.6% | not timed | not timed | 21767.04 ± 0.1% | | 1.00 | 1.53 | 6.31 |
| imported/rsc/anchored-literal-short-match | 4 | 718.23 ± 2.2% | not timed | not timed | 496.58 ± 0.5% | 85.35 ± 6.1% | not timed | not timed | 721.25 ± 5.7% | | 1.00 | 1.45 | 8.42 |
| imported/rsc/anchored-literal-long-match | 4 | 10799.61 ± 2.4% | not timed | not timed | 7371.57 ± 0.4% | 1226.72 ± 10.2% | not timed | not timed | 10823.29 ± 4.9% | | 1.00 | 1.47 | 8.80 |
| imported/rsc/one-pass-short | 17 | 427.49 ± 1.5% | not timed | not timed | 213.56 ± 0.1% | 30.27 ± 11.8% | not timed | not timed | 424.71 ± 6.8% | | 1.01 | 2.00 | 14.12 |
| imported/rsc/one-pass-short-not | 17 | 278.81 ± 6.9% | not timed | not timed | 225.63 ± 0.1% | 30.22 ± 9.0% | not timed | not timed | 278.91 ± 2.6% | | 1.00 | 1.24 | 9.23 |
| imported/rsc/one-pass-long-prefix | 26 | 383.17 ± 8.1% | not timed | not timed | 276.69 ± 0.1% | 97.84 ± 18.7% | not timed | not timed | 389.24 ± 1.7% | | 0.98 | 1.38 | 3.92 |
| imported/rsc/one-pass-long-prefix-not | 26 | 387.02 ± 2.1% | not timed | not timed | 283.13 ± 0.4% | 64.29 ± 18.3% | not timed | not timed | 385.11 ± 2.7% | | 1.00 | 1.37 | 6.02 |
| imported/rsc/long-needle1 | 31 | 21908.94 ± 0.2% | not timed | not timed | 20111.89 ± 0.4% | 3.76 ± 0.3% | not timed | not timed | 21925.82 ± 0.1% | | 1.00 | 1.09 | 5831.75 |
| imported/rsc/long-needle2 | 31 | 22101.47 ± 0.4% | not timed | not timed | 216.00 ± 0.3% | 3.74 ± 0.4% | not timed | not timed | 22099.00 ± 0.3% | | 1.00 | 102.32 | 5909.49 |
| imported/rsc/easy0-32 | 26 | 1373.22 ± 13.7% | not timed | not timed | 1579.47 ± 0.9% | 147.26 ± 18.6% | not timed | not timed | 1376.15 ± 1.9% | | 1.00 | 0.87 | 9.33 |
| imported/rsc/easy0-1k | 26 | 12826.93 ± 0.1% | not timed | not timed | 12598.24 ± 0.7% | 2311.82 ± 14.0% | not timed | not timed | 12794.31 ± 1.6% | | 1.00 | 1.02 | 5.55 |
| imported/rsc/easy0-32k | 26 | 22677.74 ± 1.7% | not timed | not timed | 20349.93 ± 0.3% | 18831.82 ± 30.3% | not timed | not timed | 22701.31 ± 0.2% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 20722.53 ± 1.7% | not timed | not timed | 19111.85 ± 1.9% | 33250.70 ± 2.2% | not timed | not timed | 20698.82 ± 1.0% | | 1.00 | 1.08 | 0.62 |
| imported/rsc/easy1-32 | 19 | 802.42 ± 2.5% | not timed | not timed | 635.82 ± 0.3% | 128.40 ± 16.7% | not timed | not timed | 809.60 ± 2.5% | | 0.99 | 1.26 | 6.25 |
| imported/rsc/easy1-1k | 19 | 16458.09 ± 2.5% | not timed | not timed | 12819.47 ± 0.2% | 2498.26 ± 16.6% | not timed | not timed | 16593.92 ± 0.1% | | 0.99 | 1.28 | 6.59 |
| imported/rsc/easy1-32k | 19 | 516881.72 ± 0.2% | not timed | not timed | 407898.03 ± 0.2% | 20421.52 ± 0.1% | not timed | not timed | 520484.12 ± 0.2% | | 0.99 | 1.27 | 25.31 |
| imported/rsc/easy1-1mb | 19 | 16557039.40 ± 0.2% | not timed | not timed | 13036565.80 ± 0.1% | 37847.38 ± 0.7% | not timed | not timed | 16660619.85 ± 0.2% | | 0.99 | 1.27 | 437.47 |
| imported/rsc/medium-32 | 27 | 786.18 ± 2.0% | not timed | not timed | 625.48 ± 0.1% | 70.00 ± 12.5% | not timed | not timed | 780.04 ± 0.3% | | 1.01 | 1.26 | 11.23 |
| imported/rsc/medium-1k | 27 | 14005.00 ± 0.1% | not timed | not timed | 11142.42 ± 0.1% | 72.00 ± 0.1% | not timed | not timed | 13917.41 ± 0.2% | | 1.01 | 1.26 | 194.51 |
| imported/rsc/medium-32k | 27 | 437143.29 ± 0.4% | not timed | not timed | 353016.31 ± 0.5% | 48.60 ± 0.2% | not timed | not timed | 435031.46 ± 0.2% | | 1.00 | 1.24 | 8995.30 |
| imported/rsc/medium-1mb | 27 | 13989302.13 ± 0.1% | not timed | not timed | 11039382.39 ± 0.0% | 48.78 ± 0.1% | not timed | not timed | 13909570.15 ± 0.2% | | 1.01 | 1.27 | 286783.80 |
| imported/rsc/hard-32 | 58 | 421.43 ± 2.0% | not timed | not timed | 367.96 ± 0.2% | 49.48 ± 8.9% | not timed | not timed | 420.08 ± 0.3% | | 1.00 | 1.15 | 8.52 |
| imported/rsc/hard-1k | 27 | 13559.36 ± 0.2% | not timed | not timed | 11463.20 ± 0.5% | 40.85 ± 0.1% | not timed | not timed | 13627.56 ± 0.1% | | 0.99 | 1.18 | 331.96 |
| imported/rsc/hard-32k | 27 | 423515.36 ± 0.1% | not timed | not timed | 361977.92 ± 0.2% | 29.31 ± 0.5% | not timed | not timed | 425742.72 ± 0.1% | | 0.99 | 1.17 | 14449.50 |
| imported/rsc/hard-1mb | 51 | 8406864.44 ± 0.3% | not timed | not timed | 7308331.99 ± 0.2% | 29.40 ± 0.2% | not timed | not timed | 8262869.41 ± 0.7% | | 1.02 | 1.15 | 285938.90 |
| imported/rsc/reallyhard0-32 | 58 | 268.77 ± 2.7% | not timed | not timed | 223.75 ± 0.3% | 49.75 ± 8.8% | not timed | not timed | 268.26 ± 0.2% | | 1.00 | 1.20 | 5.40 |
| imported/rsc/reallyhard0-1k | 27 | 585.06 ± 0.1% | not timed | not timed | 585.51 ± 0.1% | 40.78 ± 0.0% | not timed | not timed | 580.32 ± 0.3% | | 1.01 | 1.00 | 14.35 |
| imported/rsc/reallyhard0-32k | 27 | 601.40 ± 0.4% | not timed | not timed | 617.62 ± 0.2% | 29.41 ± 0.1% | not timed | not timed | 598.24 ± 0.2% | | 1.01 | 0.97 | 20.45 |
| imported/rsc/reallyhard0-1mb | 51 | 575.19 ± 0.4% | not timed | not timed | 616.25 ± 0.0% | 29.36 ± 0.1% | not timed | not timed | 571.01 ± 0.2% | | 1.01 | 0.93 | 19.59 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.70 ± 2.0% | not timed | not timed | 196.64 ± 0.2% | 60.96 ± 13.1% | not timed | not timed | 291.90 ± 2.0% | | 1.00 | 1.49 | 4.80 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6882.69 ± 0.1% | not timed | not timed | 5883.26 ± 0.1% | 34.49 ± 1.7% | not timed | not timed | 6909.57 ± 0.1% | | 1.00 | 1.17 | 199.57 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21725.48 ± 0.1% | not timed | not timed | 19205.25 ± 0.4% | 24.70 ± 1.8% | not timed | not timed | 21787.52 ± 0.0% | | 1.00 | 1.13 | 879.61 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21642.96 ± 1.7% | not timed | not timed | 19833.06 ± 1.3% | 24.87 ± 2.3% | not timed | not timed | 21677.05 ± 0.5% | | 1.00 | 1.09 | 870.30 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 286.02 ± 1.7% | not timed | not timed | 213.52 ± 0.3% | 61.26 ± 13.9% | not timed | not timed | 286.72 ± 1.8% | | 1.00 | 1.34 | 4.67 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5853.48 ± 0.2% | not timed | not timed | 5965.60 ± 0.1% | 34.60 ± 0.2% | not timed | not timed | 5862.33 ± 0.1% | | 1.00 | 0.98 | 169.17 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21092.96 ± 0.1% | not timed | not timed | 19310.42 ± 0.2% | 24.64 ± 1.7% | not timed | not timed | 21034.77 ± 0.1% | | 1.00 | 1.09 | 856.20 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21042.25 ± 1.4% | not timed | not timed | 19464.17 ± 0.9% | 24.58 ± 2.0% | not timed | not timed | 20983.59 ± 1.0% | | 1.00 | 1.08 | 855.92 |
| imported/sherlock/name-sherlock | 776 | 19542.08 ± 5.2% | not timed | not timed | 18536.31 ± 0.5% | 10142.47 ± 21.1% | not timed | not timed | 19565.62 ± 3.1% | | 1.00 | 1.05 | 1.93 |
| imported/sherlock/name-holmes | 2766 | 14506.30 ± 1.4% | not timed | not timed | 15538.97 ± 0.3% | 3247.26 ± 10.4% | not timed | not timed | 14671.14 ± 1.5% | | 0.99 | 0.93 | 4.47 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19529.14 ± 2.2% | not timed | not timed | 18453.56 ± 0.5% | 8085.55 ± 46.4% | not timed | not timed | 19596.53 ± 2.3% | | 1.00 | 1.06 | 2.42 |
| imported/sherlock/name-sherlock-casei | 816 | 15374.23 ± 0.5% | not timed | not timed | 4018.82 ± 0.1% | 32.32 ± 0.6% | not timed | not timed | 15381.42 ± 0.2% | | 1.00 | 3.83 | 475.63 |
| imported/sherlock/name-holmes-casei | 2802 | 9107.80 ± 3.9% | not timed | not timed | 3320.73 ± 0.2% | 37.30 ± 0.1% | not timed | not timed | 9151.96 ± 1.4% | | 1.00 | 2.74 | 244.18 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12201.66 ± 0.8% | not timed | not timed | 3954.08 ± 0.1% | 32.28 ± 0.2% | not timed | not timed | 12191.46 ± 0.3% | | 1.00 | 3.09 | 377.94 |
| imported/sherlock/name-whitespace | 1461 | 15265.88 ± 1.8% | not timed | not timed | 14454.77 ± 0.5% | 7394.00 ± 23.4% | not timed | not timed | 15242.22 ± 2.2% | | 1.00 | 1.06 | 2.06 |
| imported/sherlock/name-alt1 | 1142 | 11596.51 ± 2.7% | not timed | not timed | 16390.21 ± 1.7% | 4130.40 ± 56.7% | not timed | not timed | 11623.12 ± 2.7% | | 1.00 | 0.71 | 2.81 |
| imported/sherlock/name-alt2 | 3542 | 8887.23 ± 0.2% | not timed | not timed | 3827.21 ± 0.1% | 31.18 ± 0.1% | not timed | not timed | 8903.08 ± 0.4% | | 1.00 | 2.32 | 285.06 |
| imported/sherlock/name-alt3 | 4507 | 5520.30 ± 0.5% | not timed | not timed | 3631.40 ± 0.1% | 9.93 ± 0.2% | not timed | not timed | 5534.44 ± 0.2% | | 1.00 | 1.52 | 556.06 |
| imported/sherlock/name-alt3-casei | 4593 | 1521.87 ± 1.9% | not timed | not timed | 285.48 ± 0.1% | 6.41 ± 0.1% | not timed | not timed | 1521.49 ± 1.5% | | 1.00 | 5.33 | 237.30 |
| imported/sherlock/name-alt4 | 3686 | 6393.35 ± 0.2% | not timed | not timed | 3788.59 ± 0.2% | 31.25 ± 0.2% | not timed | not timed | 6394.62 ± 0.2% | | 1.00 | 1.69 | 204.60 |
| imported/sherlock/name-alt4-casei | 4254 | 2800.42 ± 2.2% | not timed | not timed | 2601.58 ± 0.2% | 19.78 ± 0.2% | not timed | not timed | 2809.36 ± 1.0% | | 1.00 | 1.08 | 141.60 |
| imported/sherlock/name-alt5 | 4028 | 6362.19 ± 0.5% | not timed | not timed | 3748.99 ± 0.1% | 21.77 ± 0.3% | not timed | not timed | 6362.41 ± 0.4% | | 1.00 | 1.70 | 292.27 |
| imported/sherlock/name-alt5-casei | 4104 | 3513.87 ± 2.1% | not timed | not timed | 2229.29 ± 0.1% | 14.28 ± 0.2% | not timed | not timed | 3518.56 ± 0.8% | | 1.00 | 1.58 | 246.09 |
| imported/sherlock/no-match-uncommon | 0 | 21596.00 ± 0.3% | not timed | not timed | 19586.16 ± 0.6% | 36168.17 ± 0.4% | not timed | not timed | 21561.23 ± 0.6% | | 1.00 | 1.10 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19543.23 ± 0.4% | not timed | not timed | 19477.28 ± 0.3% | 1278.91 ± 1.4% | not timed | not timed | 19496.96 ± 0.3% | | 1.00 | 1.00 | 15.28 |
| imported/sherlock/no-match-really-common | 0 | 15237.43 ± 0.3% | not timed | not timed | 18645.57 ± 0.7% | 1269.56 ± 0.5% | not timed | not timed | 15268.87 ± 0.3% | | 1.00 | 0.82 | 12.00 |
| imported/sherlock/the-lower | 21654 | 2205.59 ± 1.2% | not timed | not timed | 2339.48 ± 0.5% | 235.94 ± 21.0% | not timed | not timed | 2204.52 ± 0.9% | | 1.00 | 0.94 | 9.35 |
| imported/sherlock/the-upper | 2223 | 11961.16 ± 2.2% | not timed | not timed | 13456.16 ± 0.7% | 2549.95 ± 11.5% | not timed | not timed | 12127.74 ± 1.9% | | 0.99 | 0.89 | 4.69 |
| imported/sherlock/the-casei | 23961 | 1917.86 ± 0.6% | not timed | not timed | 1319.42 ± 0.2% | 34.80 ± 37.9% | not timed | not timed | 1916.19 ± 1.8% | | 1.00 | 1.45 | 55.11 |
| imported/sherlock/everything-greedy | 581881 | 280.72 ± 0.9% | not timed | not timed | 166.17 ± 0.1% | 28.97 ± 32.3% | not timed | not timed | 280.24 ± 0.4% | | 1.00 | 1.69 | 9.69 |
| imported/sherlock/everything-greedy-nl | 594933 | 493.74 ± 0.2% | not timed | not timed | 212.98 ± 0.4% | 32.88 ± 0.2% | not timed | not timed | 492.63 ± 0.1% | | 1.00 | 2.32 | 15.02 |
| imported/sherlock/letters | 447175 | 60.64 ± 8.3% | not timed | not timed | 32.92 ± 0.1% | 5.19 ± 13.5% | not timed | not timed | 60.33 ± 0.7% | | 1.01 | 1.84 | 11.68 |
| imported/sherlock/letters-upper | 14180 | 444.38 ± 3.5% | not timed | not timed | 371.58 ± 0.1% | 29.60 ± 26.5% | not timed | not timed | 447.36 ± 0.1% | | 0.99 | 1.20 | 15.01 |
| imported/sherlock/letters-lower | 432995 | 61.54 ± 1.2% | not timed | not timed | 34.09 ± 0.1% | 4.92 ± 31.1% | not timed | not timed | 61.65 ± 0.7% | | 1.00 | 1.81 | 12.51 |
| imported/sherlock/words | 447639 | 112.82 ± 1.7% | not timed | not timed | 82.47 ± 0.5% | 13.53 ± 5.1% | not timed | not timed | 113.42 ± 1.3% | | 0.99 | 1.37 | 8.34 |
| imported/sherlock/before-holmes | 4073 | 10067.32 ± 0.4% | not timed | not timed | 8473.42 ± 0.2% | 24.05 ± 0.4% | not timed | not timed | 10252.14 ± 0.4% | | 0.98 | 1.19 | 418.68 |
| imported/sherlock/before-after-holmes | 2593 | 9577.92 ± 0.9% | not timed | not timed | 9546.82 ± 0.4% | 23.80 ± 1.0% | not timed | not timed | 9665.65 ± 0.6% | | 0.99 | 1.00 | 402.36 |
| imported/sherlock/holmes-cochar-watson | 150 | 5236.33 ± 0.4% | not timed | not timed | 3433.44 ± 0.2% | 31.01 ± 0.0% | not timed | not timed | 5240.90 ± 0.4% | | 1.00 | 1.53 | 168.87 |
| imported/sherlock/holmes-coword-watson | 14309 | 1192.13 ± 0.3% | not timed | not timed | 1126.56 ± 0.7% | 6.69 ± 0.1% | not timed | not timed | 1186.89 ± 0.2% | | 1.00 | 1.06 | 178.29 |
| imported/sherlock/quotes | 14437 | 1465.46 ± 0.4% | not timed | not timed | 1767.59 ± 0.5% | 35.11 ± 0.6% | not timed | not timed | 1470.51 ± 0.4% | | 1.00 | 0.83 | 41.74 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17248.04 ± 0.3% | not timed | not timed | 15920.45 ± 0.2% | 36.72 ± 0.2% | not timed | not timed | 17271.04 ± 0.6% | | 1.00 | 1.08 | 469.66 |
| imported/sherlock/word-ending-n | 35297 | 479.26 ± 1.3% | not timed | not timed | 410.25 ± 0.1% | 23.56 ± 23.1% | not timed | not timed | 480.48 ± 0.5% | | 1.00 | 1.17 | 20.35 |
| imported/sherlock/repeated-class-negation | 2130 | 12352.89 ± 1.5% | not timed | not timed | 10886.35 ± 1.3% | 11.52 ± 0.7% | not timed | not timed | 12375.83 ± 1.2% | | 1.00 | 1.13 | 1072.23 |
| imported/sherlock/ing-suffix | 20547 | 561.69 ± 0.3% | not timed | not timed | 517.37 ± 0.2% | 28.90 ± 0.1% | not timed | not timed | 560.50 ± 0.3% | | 1.00 | 1.09 | 19.44 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1637.37 ± 0.5% | not timed | not timed | 2106.76 ± 0.2% | 20.53 ± 0.3% | not timed | not timed | 1641.09 ± 0.2% | | 1.00 | 0.78 | 79.75 |
| opt/accelerate/whole-line | 239963 | 457.71 ± 0.1% | not timed | not timed | 374.73 ± 0.1% | 93.07 ± 17.2% | not timed | not timed | 456.24 ± 0.4% | | 1.00 | 1.22 | 4.92 |
| opt/accelerate/non-dna | 16745 | 419.76 ± 1.0% | not timed | not timed | 401.97 ± 0.1% | 28.19 ± 40.0% | not timed | not timed | 421.39 ± 0.3% | | 1.00 | 1.04 | 14.89 |
| opt/backtrack/words-english | 40536 | 134.68 ± 1.3% | not timed | not timed | 97.67 ± 0.2% | 19.83 ± 8.8% | not timed | not timed | 134.83 ± 2.4% | | 1.00 | 1.38 | 6.79 |
| opt/fixed-length/too-small-ascii | 0 | 1314.82 ± 0.4% | not timed | not timed | 682.25 ± 0.4% | 80.01 ± 0.4% | not timed | not timed | 1324.93 ± 0.1% | | 0.99 | 1.93 | 16.43 |
| opt/fixed-length/too-big-ascii | 0 | 10584.75 ± 0.3% | not timed | not timed | 5851.34 ± 0.1% | 126.41 ± 0.3% | not timed | not timed | 10637.31 ± 0.4% | | 1.00 | 1.81 | 83.73 |
| opt/fixed-length/go33484-1 | 0 | 2041325.55 ± 0.1% | not timed | not timed | 1110472.16 ± 0.1% | 61729.96 ± 0.3% | not timed | not timed | 2036210.74 ± 0.1% | | 1.00 | 1.84 | 33.07 |
| opt/fixed-length/go33484-2 | 0 | 2041466.08 ± 0.2% | not timed | not timed | 1114557.01 ± 0.1% | 32022.28 ± 2.2% | not timed | not timed | 2037148.49 ± 0.4% | | 1.00 | 1.83 | 63.75 |
| opt/fixed-length/go33484-3 | 0 | 204348.66 ± 1.0% | not timed | not timed | 112519.59 ± 0.2% | 767.16 ± 0.1% | not timed | not timed | 203484.92 ± 0.9% | | 1.00 | 1.82 | 266.37 |
| opt/literal-alt/one-pattern | 1 | 561.02 ± 1.8% | not timed | not timed | 543.27 ± 0.2% | 0.40 ± 56.7% | not timed | not timed | 557.66 ± 3.8% | | 1.01 | 1.03 | 1411.11 |
| opt/onepass/fn-predicate | 916 | 377.40 ± 0.7% | not timed | not timed | 339.50 ± 0.3% | 197.34 ± 12.7% | not timed | not timed | 383.76 ± 0.9% | | 0.98 | 1.11 | 1.91 |
| opt/onepass/first-three-words-english | 35128 | 181.70 ± 10.9% | not timed | not timed | 204.85 ± 0.2% | 82.16 ± 13.0% | not timed | not timed | 184.52 ± 2.3% | | 0.98 | 0.89 | 2.21 |
| opt/prefilter/literal-english | 1 | 19587.25 ± 0.9% | not timed | not timed | 19745.32 ± 0.3% | 17456.73 ± 0.3% | not timed | not timed | 19569.62 ± 0.5% | | 1.00 | 0.99 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13485.87 ± 0.1% | not timed | not timed | 4315.77 ± 0.2% | 31.82 ± 0.2% | not timed | not timed | 13472.84 ± 0.7% | | 1.00 | 3.12 | 423.82 |
| opt/prefilter/literal-russian | 1 | 21388.71 ± 0.5% | not timed | not timed | 19813.33 ± 0.6% | 3323.82 ± 0.3% | not timed | not timed | 21423.60 ± 0.2% | | 1.00 | 1.08 | 6.43 |
| opt/prefilter/literal-casei-russian | 1 | 8588.72 ± 0.1% | not timed | not timed | 3890.70 ± 0.1% | 31.41 ± 0.4% | not timed | not timed | 8604.98 ± 0.2% | | 1.00 | 2.21 | 273.46 |
| opt/prefilter/rust-functions | 948 | 6738.60 ± 0.4% | not timed | not timed | 8921.19 ± 0.4% | 1828.97 ± 0.5% | not timed | not timed | 6743.07 ± 1.3% | | 1.00 | 0.76 | 3.68 |
| opt/reverse-anchored/word-end | 1 | 29457714.73 ± 0.3% | not timed | not timed | 21276435.92 ± 0.2% | 49.17 ± 0.3% | not timed | not timed | 29579216.32 ± 0.1% | | 1.00 | 1.38 | 599090.66 |
| opt/reverse-inner/holmes | 2593 | 9597.76 ± 0.5% | not timed | not timed | 9521.70 ± 0.9% | 23.30 ± 2.9% | not timed | not timed | 9685.85 ± 0.8% | | 0.99 | 1.01 | 411.86 |
| opt/reverse-inner/email | 47 | 35196.23 ± 2.5% | not timed | not timed | 43417.18 ± 2.2% | 31.36 ± 0.6% | not timed | not timed | 35002.51 ± 2.2% | | 1.01 | 0.81 | 1122.21 |
| opt/reverse-inner/factored-prefix | 3542 | 592.67 ± 0.3% | not timed | not timed | 597.67 ± 0.1% | 11.63 ± 0.9% | not timed | not timed | 592.16 ± 0.5% | | 1.00 | 0.99 | 50.97 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20531.70 ± 0.4% | not timed | not timed | 616.47 ± 0.1% | 74.85 ± 0.2% | not timed | not timed | 20999.14 ± 0.2% | | 0.98 | 33.31 | 274.32 |
| opt/reverse-inner/no-quadratic-forward | 0 | 675.26 ± 4.7% | not timed | not timed | 288.38 ± 0.3% | 24.86 ± 0.1% | not timed | not timed | 669.64 ± 4.9% | | 1.01 | 2.34 | 27.16 |
| opt/reverse-suffix/holmes | 4073 | 10079.89 ± 0.5% | not timed | not timed | 8430.33 ± 0.3% | 23.01 ± 1.6% | not timed | not timed | 10262.58 ± 0.3% | | 0.98 | 1.20 | 438.00 |
| opt/reverse-suffix/no-quadratic | 0 | 20944.58 ± 0.3% | not timed | not timed | 615.40 ± 0.1% | 74.85 ± 0.1% | not timed | not timed | 20884.04 ± 0.2% | | 1.00 | 34.03 | 279.84 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 161.35 ± 3.1% | not timed | not timed | 134.27 ± 0.2% | 13.45 ± 16.6% | not timed | not timed | 160.32 ± 3.2% | | 1.01 | 1.20 | 11.99 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 158.68 ± 3.8% | not timed | not timed | 135.77 ± 0.3% | 13.13 ± 13.6% | not timed | not timed | 161.91 ± 0.2% | | 0.98 | 1.17 | 12.09 |
| reported/i1095-word-repetition/unicode-search | 512 | 204.94 ± 22.6% | not timed | not timed | 0.55 ± 0.4% | 113.34 ± 2.8% | not timed | not timed | 204.23 ± 23.8% | | 1.00 | 372.62 | 1.81 |
| reported/i1095-word-repetition/ascii-search | 256 | 320.47 ± 0.3% | not timed | not timed | 293.95 ± 0.1% | 103.73 ± 7.4% | not timed | not timed | 319.87 ± 3.2% | | 1.00 | 1.09 | 3.09 |
| reported/i13-subset-regex/original-ascii | 4094 | 9784.43 ± 2.7% | not timed | not timed | 4316.19 ± 0.6% | 11.49 ± 0.1% | not timed | not timed | 9892.59 ± 3.6% | | 0.99 | 2.27 | 851.34 |
| reported/i13-subset-regex/original-unicode | 4094 | 9634.70 ± 3.0% | not timed | not timed | 246.68 ± 3.0% | 11.50 ± 0.5% | not timed | not timed | 9625.20 ± 3.9% | | 1.00 | 39.06 | 837.84 |
| reported/i13-subset-regex/big-ascii | 1955 | 9249.01 ± 2.8% | not timed | not timed | 67.61 ± 3.6% | 9.86 ± 0.2% | not timed | not timed | 9117.69 ± 6.7% | | 1.01 | 136.80 | 938.47 |
| reported/i13-subset-regex/big-unicode | 1955 | 9280.17 ± 1.6% | not timed | not timed | 12.20 ± 54.8% | 9.85 ± 0.2% | not timed | not timed | 9285.48 ± 6.2% | | 1.00 | 760.90 | 941.79 |
| reported/i13-subset-regex/huge-ascii | 55 | 8793.67 ± 6.2% | not timed | not timed | 10.96 ± 0.1% | 8.76 ± 0.2% | not timed | not timed | 8877.68 ± 2.7% | | 0.99 | 802.13 | 1003.28 |
| reported/i13-subset-regex/huge-unicode | 55 | 8929.52 ± 4.1% | not timed | not timed | 11.00 ± 0.4% | 8.78 ± 0.0% | not timed | not timed | 8992.72 ± 3.1% | | 0.99 | 811.76 | 1017.34 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.01 ± 0.0% | not timed | not timed | 11.04 ± 0.1% | 8.76 ± 0.9% | not timed | not timed | 5.96 ± 0.0% | | 1.01 | 0.54 | 0.69 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.01 ± 0.0% | not timed | not timed | 10.96 ± 0.3% | 8.68 ± 0.4% | not timed | not timed | 5.97 ± 0.0% | | 1.01 | 0.55 | 0.69 |
| reported/i787-keywords/ascii | 5674 | 483.33 ± 0.5% | not timed | not timed | 104.12 ± 0.2% | 6.57 ± 0.2% | not timed | not timed | 483.02 ± 0.6% | | 1.00 | 4.64 | 73.58 |
| reported/i787-keywords/opt-ascii | 5674 | 484.60 ± 0.8% | not timed | not timed | 272.97 ± 0.5% | 10.30 ± 0.1% | not timed | not timed | 484.58 ± 0.7% | | 1.00 | 1.78 | 47.03 |
| slow/quadratic-regex-1x | 100 | 7.17 ± 0.1% | not timed | not timed | 5.00 ± 0.1% | 0.05 ± 0.2% | not timed | not timed | 7.10 ± 0.1% | | 1.01 | 1.43 | 145.47 |
| slow/quadratic-regex-2x | 199 | 3.45 ± 0.2% | not timed | not timed | 2.73 ± 0.3% | 0.01 ± 0.2% | not timed | not timed | 3.42 ± 0.3% | | 1.01 | 1.26 | 271.17 |
| slow/quadratic-haystack-1x | 100 | 22.63 ± 7.2% | not timed | not timed | 10.07 ± 0.2% | 1.01 ± 13.6% | not timed | not timed | 22.72 ± 1.7% | | 1.00 | 2.25 | 22.40 |
| slow/quadratic-haystack-2x | 200 | 20.05 ± 0.7% | not timed | not timed | 5.56 ± 0.1% | 0.55 ± 1.1% | not timed | not timed | 20.06 ± 6.9% | | 1.00 | 3.61 | 36.74 |
| unicode/codepoints/any-one | 1112064 | 287.97 ± 0.3% | not timed | not timed | 176.02 ± 0.3% | 18.44 ± 2.9% | not timed | not timed | 288.39 ± 0.3% | | 1.00 | 1.64 | 15.61 |
| unicode/codepoints/any-all | 4382592 | 288.98 ± 0.1% | not timed | not timed | 246.98 ± 0.3% | 117.54 ± 0.1% | not timed | not timed | 288.74 ± 0.3% | | 1.00 | 1.17 | 2.46 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.74 ± 1.7% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 602.36 ± 0.7% | not timed | not timed | 615.36 ± 0.1% | 135.21 ± 0.3% | not timed | not timed | 602.51 ± 0.4% | | 1.00 | 0.98 | 4.45 |
| unicode/overlapping-words/ascii | 6156 | 45.28 ± 0.5% | not timed | not timed | 39.48 ± 0.2% | 3.93 ± 1.5% | not timed | not timed | 45.28 ± 0.4% | | 1.00 | 1.15 | 11.53 |
| unicode/overlapping-words/english | 6156 | 26.55 ± 3.3% | not timed | not timed | 6.14 ± 0.2% | 2.33 ± 0.6% | not timed | not timed | 26.33 ± 3.6% | | 1.01 | 4.32 | 11.39 |
| unicode/overlapping-words/russian | 5710 | 13.09 ± 6.9% | not timed | not timed | 5.38 ± 0.5% | 6.24 ± 9.2% | not timed | not timed | 12.89 ± 0.1% | | 1.02 | 2.43 | 2.10 |
| unicode/word/boundary-any-english | 450561 | 124.98 ± 6.9% | not timed | not timed | 82.37 ± 0.5% | 12.23 ± 15.2% | not timed | not timed | 125.74 ± 0.5% | | 0.99 | 1.52 | 10.22 |
| unicode/word/boundary-long-english | 3466 | 608.67 ± 0.2% | not timed | not timed | 604.88 ± 0.0% | 32.53 ± 0.3% | not timed | not timed | 609.54 ± 0.5% | | 1.00 | 1.01 | 18.71 |
| unicode/word/around-holmes-english | 27 | 18065.17 ± 0.6% | not timed | not timed | 19613.92 ± 0.2% | 22.30 ± 1.0% | not timed | not timed | 18160.04 ± 0.1% | | 0.99 | 0.92 | 810.26 |
| wild/bibleref/long | 874 | 570.53 ± 0.4% | not timed | not timed | 586.56 ± 0.1% | 6.59 ± 0.2% | not timed | not timed | 567.78 ± 0.3% | | 1.00 | 0.97 | 86.57 |
| wild/bibleref/short | 30 | 29.04 ± 1.9% | not timed | not timed | 32.31 ± 0.5% | 13.86 ± 10.3% | not timed | not timed | 29.52 ± 1.6% | | 0.98 | 0.90 | 2.09 |
| wild/bibleref/line | 874 | 398.62 ± 0.2% | not timed | not timed | 224.72 ± 0.2% | 9.24 ± 0.4% | not timed | not timed | 397.74 ± 0.2% | | 1.00 | 1.77 | 43.15 |
| wild/caddy/caddy | 6 | 418.69 ± 2.9% | not timed | not timed | 250.36 ± 0.0% | 67.73 ± 13.8% | not timed | not timed | 419.68 ± 0.6% | | 1.00 | 1.67 | 6.18 |
| wild/dot-star-capture/rust-src-tools | 6 | 1047.91 ± 0.7% | not timed | not timed | 344.60 ± 0.1% | 13.49 ± 0.4% | not timed | not timed | 1043.65 ± 0.7% | | 1.00 | 3.04 | 77.66 |
| wild/ruff/noqa | 84 | 444.55 ± 0.2% | not timed | not timed | 477.44 ± 0.1% | 19.66 ± 2.3% | not timed | not timed | 444.28 ± 0.1% | | 1.00 | 0.93 | 22.61 |
| wild/ruff/unnecessary-coding-comment | 16 | 975.26 ± 0.3% | not timed | not timed | 705.61 ± 0.2% | 136.16 ± 10.8% | not timed | not timed | 976.51 ± 0.5% | | 1.00 | 1.38 | 7.16 |
| wild/ruff/string-quote-prefix | 2972 | 1416.03 ± 0.8% | not timed | not timed | 500.99 ± 0.3% | 369.34 ± 29.6% | not timed | not timed | 1415.88 ± 6.6% | | 1.00 | 2.83 | 3.83 |
| wild/ruff/space-around-operator | 1224378 | 226.96 ± 1.9% | not timed | not timed | 189.94 ± 0.0% | 18.42 ± 1.6% | not timed | not timed | 227.42 ± 2.0% | | 1.00 | 1.19 | 12.32 |
| wild/ruff/shebang | 282 | 1021.11 ± 0.4% | not timed | not timed | 326.05 ± 0.1% | 111.90 ± 12.2% | not timed | not timed | 1022.30 ± 0.4% | | 1.00 | 3.13 | 9.12 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13439.22 ± 0.9% | not timed | not timed | 13708.31 ± 1.0% | 6861.47 ± 0.9% | not timed | not timed | 13442.54 ± 0.9% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12836.57 ± 0.3% | not timed | not timed | 13421.82 ± 0.4% | 6336.80 ± 0.8% | not timed | not timed | 12837.11 ± 0.5% | | 1.00 | 0.96 | 2.03 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12644.65 ± 0.8% | not timed | not timed | 13569.97 ± 1.1% | 6540.66 ± 0.8% | not timed | not timed | 12673.33 ± 0.5% | | 1.00 | 0.93 | 1.93 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9667.01 ± 0.3% | not timed | not timed | 13458.33 ± 0.5% | 6605.02 ± 1.5% | not timed | not timed | 9689.77 ± 0.6% | | 1.00 | 0.72 | 1.46 |
| wild/url/search | 234965 | 457.13 ± 4.5% | not timed | not timed | 64.97 ± 0.2% | 2.23 ± 0.1% | not timed | not timed | 457.90 ± 0.6% | | 1.00 | 7.04 | 205.42 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 63.6% | not timed | not timed | 0.01 ± 0.9% | 0.01 ± 17.3% | not timed | not timed | 0.03 ± 44.2% | | 0.99 | 3.01 | 4.03 |
| dictionary/compile/english-15 | 1 | 0.34 ± 19.9% | not timed | not timed | 0.07 ± 0.4% | 0.10 ± 29.3% | not timed | not timed | 0.34 ± 2.0% | | 0.99 | 5.07 | 3.36 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 16.7% | not timed | not timed | 0.02 ± 1.0% | 34.73 ± 13.8% | not timed | not timed | 0.23 ± 3.4% | | 1.00 | 12.45 | 0.0066 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.44 ± 20.8% | not timed | not timed | 11.56 ± 0.2% | 57.84 ± 7.0% | not timed | not timed | 47.66 ± 21.9% | | 1.00 | 4.10 | 0.82 |
| reported/i787-keywords/compile | 1 | 35.91 ± 19.5% | not timed | not timed | 2.14 ± 0.4% | 16.95 ± 17.6% | not timed | not timed | 35.95 ± 17.3% | | 1.00 | 16.78 | 2.12 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 411.26 ± 4.9% | not timed | not timed | 118.93 ± 0.1% | 596.49 ± 36.8% | not timed | not timed | 418.32 ± 5.8% | | 0.98 | 3.46 | 0.69 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 48.29 ± 1.9% | not timed | not timed | 4.11 ± 0.8% | 40.67 ± 7.2% | not timed | not timed | 48.71 ± 3.3% | | 0.99 | 11.74 | 1.19 |
| unicode/compile/one-letter | 53 | 6.52 ± 11.0% | not timed | not timed | 4.57 ± 0.5% | 63.33 ± 19.0% | not timed | not timed | 6.67 ± 1.8% | | 0.98 | 1.43 | 0.10 |
| unicode/compile/fifty-letters | 1 | 0.92 ± 15.5% | not timed | not timed | 0.10 ± 0.7% | 63.70 ± 7.3% | not timed | not timed | 1.06 ± 2.7% | | 0.87 | 9.51 | 0.0145 |
| unicode/compile/fifty-letters-ascii | 1 | 238.30 ± 3.9% | not timed | not timed | 53.68 ± 0.2% | 190.15 ± 16.0% | not timed | not timed | 241.82 ± 11.4% | | 0.99 | 4.44 | 1.25 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 357.46 ± 17.4% | not timed | not timed | 47.04 ± 0.5% | 659.51 ± 29.0% | not timed | not timed | 365.84 ± 2.3% | | 0.98 | 7.60 | 0.54 |
| unicode/compile/match-every-line-ascii | 4 | 652.67 ± 22.5% | not timed | not timed | 145.95 ± 0.2% | 665.38 ± 29.0% | not timed | not timed | 657.04 ± 4.2% | | 0.99 | 4.47 | 0.98 |
| unicode/compile/negated-class-matches-codepoint | 1 | 325.49 ± 12.0% | not timed | not timed | 51.01 ± 0.4% | 1226.37 ± 26.5% | not timed | not timed | 330.73 ± 2.1% | | 0.98 | 6.38 | 0.27 |
| wild/bibleref/compile | 3 | 5.66 ± 17.8% | not timed | not timed | 1.93 ± 1.2% | 33.42 ± 5.9% | not timed | not timed | 5.97 ± 18.8% | | 0.95 | 2.93 | 0.17 |
| wild/url/compile | 1 | 0.54 ± 16.2% | not timed | not timed | 0.14 ± 0.5% | 0.42 ± 25.9% | not timed | not timed | 0.55 ± 0.7% | | 0.99 | 3.78 | 1.30 |

