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
| literal: a word | 217 | 19157.78 ± 3.5% | 10614.50 ± 0.9% | 28.34 ± 0.5% | 17994.69 ± 2.7% | 8977.64 ± 11.0% | 17.31 ± 0.3% | 85.87 ± 0.2% | 19083.10 ± 1.9% | 1.80 | 1.00 | 1.06 | 2.13 |
| literal: a word that is not there | 0 | 21470.90 ± 2.7% | 9788.80 ± 0.8% | 28.42 ± 0.5% | 19630.93 ± 1.6% | 28999.57 ± 1.5% | 17.13 ± 0.2% | 81.72 ± 0.6% | 21151.29 ± 2.6% | 2.19 | 1.02 | 1.09 | 0.74 |
| literal: one of four words | 661 | 6444.56 ± 0.4% | 1780.05 ± 0.2% | 15.43 ± 0.1% | 3943.70 ± 0.2% | 21.83 ± 0.1% | 5.37 ± 0.1% | 6.73 ± 0.3% | 6444.89 ± 0.4% | 3.62 | 1.00 | 1.63 | 295.18 |
| literal: a word in any case | 217 | 14201.32 ± 0.8% | 1907.99 ± 0.2% | 21.61 ± 0.6% | 3972.40 ± 0.2% | 37.99 ± 0.3% | refused | differs | 14200.95 ± 1.2% | 7.44 | 1.00 | 3.57 | 373.78 |
| literal: an href attribute | 33 | 15493.43 ± 0.5% | 610.64 ± 0.3% | 26.44 ± 0.2% | 16802.75 ± 1.4% | 2252.37 ± 3.1% | 13.18 ± 0.4% | 75.10 ± 0.1% | 15497.76 ± 0.9% | 25.37 | 1.00 | 0.92 | 6.88 |
| literal: a word, second text | 123 | 19588.80 ± 2.5% | 4533.86 ± 0.7% | 27.93 ± 0.5% | 17961.75 ± 1.5% | 7490.00 ± 6.1% | 20.10 ± 0.5% | 68.49 ± 0.3% | 19444.55 ± 2.5% | 4.32 | 1.01 | 1.09 | 2.62 |
| class: two capitalized words | 1331 | 1154.77 ± 0.3% | 601.85 ± 0.3% | 26.65 ± 0.3% | 585.08 ± 0.3% | 40.55 ± 0.6% | 14.79 ± 0.2% | 68.42 ± 0.3% | 1153.21 ± 0.3% | 1.92 | 1.00 | 1.97 | 28.48 |
| class: a word that ends in ing | 3399 | 575.66 ± 0.3% | 575.60 ± 0.2% | 18.44 ± 0.1% | 547.73 ± 0.1% | 29.61 ± 12.3% | 8.15 ± 0.1% | 18.25 ± 0.2% | 577.07 ± 0.3% | 1.00 | 1.00 | 1.05 | 19.44 |
| class: a word in capitals | 2332 | 1536.83 ± 0.4% | 606.05 ± 0.1% | 27.93 ± 0.5% | 572.58 ± 0.1% | 43.49 ± 4.1% | 17.19 ± 0.3% | 83.10 ± 0.1% | 1532.32 ± 0.4% | 2.54 | 1.00 | 2.68 | 35.34 |
| class: a number | 8288 | 2583.95 ± 0.4% | 848.61 ± 0.1% | 27.51 ± 0.2% | 1727.67 ± 0.2% | 40.95 ± 16.2% | 0.55 ± 0.2% | 56.66 ± 0.2% | 2589.24 ± 0.4% | 3.04 | 1.00 | 1.50 | 63.10 |
| class: two capitalized words, second text | 5359 | 521.60 ± 0.3% | 528.34 ± 0.4% | 24.04 ± 0.2% | 485.55 ± 0.1% | 34.08 ± 10.3% | 17.08 ± 0.2% | 63.59 ± 0.3% | 520.92 ± 0.3% | 0.99 | 1.00 | 1.07 | 15.31 |
| other: a word between two words | 6104 | 785.76 ± 0.1% | 600.03 ± 0.1% | 24.15 ± 0.1% | 734.38 ± 0.2% | 108.33 ± 12.3% | 11.20 ± 0.1% | 69.30 ± 0.3% | 784.60 ± 0.2% | 1.31 | 1.00 | 1.07 | 7.25 |
| other: a number before a unit, second text | 1481 | 6099.11 ± 0.9% | 1131.11 ± 0.2% | 26.80 ± 0.3% | 5649.12 ± 0.4% | 40.65 ± 4.8% | 18.16 ± 0.3% | 66.74 ± 0.2% | 6098.69 ± 0.5% | 5.39 | 1.00 | 1.08 | 150.02 |
| other: a heading's start tag | 110 | 14000.11 ± 0.9% | 744.48 ± 0.3% | 27.45 ± 0.2% | 1708.57 ± 0.5% | 1586.37 ± 8.4% | 16.08 ± 0.5% | 88.39 ± 0.4% | 14042.30 ± 1.3% | 18.81 | 1.00 | 8.19 | 8.83 |
| other: a whole word | 217 | 15912.25 ± 1.1% | 602.24 ± 0.3% | 28.52 ± 0.3% | 14557.12 ± 1.5% | 49.43 ± 0.2% | 13.03 ± 0.1% | 55.61 ± 0.1% | 16028.54 ± 2.7% | 26.42 | 0.99 | 1.09 | 321.94 |
| other: a line's first word, second text | 3716 | 2570.35 ± 0.6% | 591.20 ± 0.2% | 30.08 ± 0.1% | 1725.93 ± 1.1% | 62.24 ± 7.4% | refused | refused | 2582.11 ± 0.9% | 4.35 | 1.00 | 1.49 | 41.30 |
| other: fourteen octets before an x | 87 | 21697.33 ± 2.6% | 240.69 ± 2.3% | 7.52 ± 0.2% | 3903.62 ± 1.5% | 10.65 ± 0.3% | differs | 17.53 ± 0.3% | 21342.09 ± 3.2% | 90.15 | 1.02 | 5.56 | 2036.93 |
| other: a Greek word | 21815 | 530.40 ± 0.4% | 424.05 ± 0.5% | 37.98 ± 0.2% | 289.52 ± 0.4% | 43.97 ± 10.4% | differs | refused | 531.43 ± 0.8% | 1.25 | 1.00 | 1.83 | 12.06 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.66 ± 0.1% | 29.69 ± 0.2% | 1.00 ± 0.2% | 19.83 ± 0.3% | 2.77 ± 0.4% | differs | 4.00 ± 0.3% | 29.69 ± 0.2% | 1.00 | 1.00 | 1.50 | 10.69 |
| a UUID | 32895 | 24.47 ± 0.3% | 24.36 ± 0.2% | 0.83 ± 0.2% | 15.08 ± 0.1% | 3.10 ± 0.2% | 0.73 ± 0.1% | 3.61 ± 0.5% | 24.35 ± 0.1% | 1.00 | 1.00 | 1.62 | 7.89 |
| an IPv4 address | 33176 | 39.13 ± 0.6% | 39.18 ± 0.6% | 2.27 ± 0.4% | 28.83 ± 1.3% | 6.66 ± 0.2% | differs | 4.13 ± 0.2% | 39.22 ± 0.6% | 1.00 | 1.00 | 1.36 | 5.88 |
| a date and time | 32954 | 34.33 ± 0.3% | 34.33 ± 0.2% | 1.59 ± 0.2% | 21.46 ± 0.6% | 7.00 ± 0.3% | 1.26 ± 0.1% | 7.13 ± 0.2% | 34.31 ± 0.2% | 1.00 | 1.00 | 1.60 | 4.90 |
| a field path | 32606 | 33.09 ± 0.3% | 33.14 ± 0.3% | 1.10 ± 0.1% | 23.21 ± 0.3% | 3.48 ± 0.4% | differs | 2.90 ± 0.3% | 33.10 ± 0.3% | 1.00 | 1.00 | 1.43 | 9.50 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.03 ± 0.1% | 11.06 ± 0.2% | 11.03 ± 0.5% | 11.44 ± 0.1% | 4.97 ± 1.1% | 0.94 ± 0.6% | none | 11.05 ± 0.4% | 1.00 | 1.00 | 0.96 | 2.22 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 223.67 ± 0.5% | 223.64 ± 0.4% | 263.22 ± 0.5% | 86.87 ± 0.5% | 220.73 ± 1.2% | 475.89 ± 1.9% | 3786.56 ± 0.2% | 223.76 ± 0.3% | 1.00 | 1.00 | 2.57 | 1.01 |
| a UUID | 62 | 153.76 ± 0.5% | 153.79 ± 0.2% | 171.80 ± 0.1% | 46.23 ± 0.8% | 99.07 ± 1.7% | 190.65 ± 1.7% | 4509.86 ± 0.3% | 153.64 ± 0.3% | 1.00 | 1.00 | 3.33 | 1.55 |
| an IPv4 address | 29 | 414.89 ± 0.4% | 415.19 ± 0.4% | 574.95 ± 0.4% | 78.17 ± 0.8% | 131.26 ± 1.0% | 297.07 ± 0.6% | 7664.35 ± 0.3% | 415.12 ± 0.4% | 1.00 | 1.00 | 5.31 | 3.16 |
| a date and time | 56 | 283.56 ± 0.4% | 283.73 ± 0.4% | 348.87 ± 0.4% | 72.95 ± 0.2% | 136.71 ± 1.3% | 325.68 ± 2.8% | 4962.39 ± 0.7% | 284.12 ± 0.3% | 1.00 | 1.00 | 3.89 | 2.07 |
| a field path | 39 | 226.65 ± 0.1% | 226.80 ± 0.1% | 267.57 ± 0.3% | 80.18 ± 2.4% | 205.36 ± 2.5% | 510.62 ± 3.9% | 4862.47 ± 0.5% | 226.87 ± 0.3% | 1.00 | 1.00 | 2.83 | 1.10 |
| literal: a word | 7 | 573.38 ± 0.4% | 614.74 ± 0.4% | 1042.60 ± 0.7% | 518.67 ± 0.2% | 624.78 ± 3.0% | 966.30 ± 0.4% | 30659.94 ± 0.2% | 573.82 ± 0.5% | 0.93 | 1.00 | 1.11 | 0.92 |
| literal: a word that is not there | 8 | 544.14 ± 0.5% | 584.47 ± 0.6% | 969.96 ± 0.8% | 473.77 ± 0.3% | 603.34 ± 1.0% | 911.05 ± 0.3% | 29526.96 ± 0.2% | 543.19 ± 0.6% | 0.93 | 1.00 | 1.15 | 0.90 |
| literal: one of four words | 26 | 233.19 ± 0.6% | 354.07 ± 1.0% | 465.08 ± 1.1% | 49.90 ± 0.7% | 238.83 ± 4.2% | 365.29 ± 0.4% | 15687.96 ± 0.3% | 233.49 ± 0.5% | 0.66 | 1.00 | 4.67 | 0.98 |
| literal: a word in any case | 11 | 432.28 ± 0.2% | 459.56 ± 0.2% | 661.09 ± 0.1% | 15.57 ± 0.1% | 637.76 ± 2.9% | refused | 23781.15 ± 0.5% | 432.41 ± 0.4% | 0.94 | 1.00 | 27.76 | 0.68 |
| literal: an href attribute | 12 | 302.95 ± 0.3% | 312.27 ± 0.3% | 394.59 ± 0.3% | 44.67 ± 0.5% | 491.97 ± 2.2% | 774.86 ± 0.8% | 22398.24 ± 0.1% | 303.08 ± 0.3% | 0.97 | 1.00 | 6.78 | 0.62 |
| literal: a word, second text | 10 | 499.79 ± 0.3% | 544.39 ± 0.3% | 861.07 ± 0.1% | 430.53 ± 1.9% | 538.89 ± 2.5% | 791.95 ± 0.3% | 27635.76 ± 0.3% | 500.26 ± 0.1% | 0.92 | 1.00 | 1.16 | 0.93 |
| class: two capitalized words | 23 | 436.18 ± 0.8% | 461.50 ± 0.5% | 669.29 ± 0.6% | 101.51 ± 0.1% | 497.90 ± 1.7% | 736.81 ± 0.5% | 6383.58 ± 0.1% | 437.21 ± 0.4% | 0.95 | 1.00 | 4.30 | 0.88 |
| class: a word that ends in ing | 9 | 539.25 ± 0.2% | 596.10 ± 0.3% | 1016.18 ± 0.3% | 134.33 ± 1.5% | 755.74 ± 1.2% | 1134.90 ± 1.0% | 15956.94 ± 0.1% | 539.48 ± 0.1% | 0.90 | 1.00 | 4.01 | 0.71 |
| class: a word in capitals | 16 | 506.78 ± 0.5% | 541.44 ± 0.2% | 870.68 ± 0.2% | 138.22 ± 1.2% | 749.08 ± 1.4% | 1052.74 ± 0.7% | 8407.43 ± 0.1% | 506.64 ± 0.2% | 0.94 | 1.00 | 3.67 | 0.68 |
| class: a number | 6 | 641.31 ± 0.3% | 698.59 ± 0.3% | 1329.46 ± 0.1% | 42.14 ± 1.0% | 1392.18 ± 1.4% | 1860.71 ± 0.7% | 23185.90 ± 0.0% | 640.19 ± 0.2% | 0.92 | 1.00 | 15.22 | 0.46 |
| class: two capitalized words, second text | 23 | 436.65 ± 0.3% | 462.46 ± 0.5% | 670.02 ± 0.2% | 101.33 ± 0.4% | 497.49 ± 1.7% | 732.57 ± 0.5% | 6384.25 ± 0.1% | 436.84 ± 0.3% | 0.94 | 1.00 | 4.31 | 0.88 |
| other: a word between two words | 13 | 494.12 ± 0.2% | 511.39 ± 0.2% | 776.35 ± 0.3% | 133.41 ± 0.3% | 501.46 ± 1.5% | 808.90 ± 0.7% | 14770.29 ± 0.1% | 494.43 ± 0.2% | 0.97 | 1.00 | 3.70 | 0.99 |
| other: a number before a unit, second text | 15 | 396.71 ± 0.3% | 431.27 ± 0.2% | 617.28 ± 0.5% | 39.64 ± 1.2% | 629.81 ± 1.8% | 896.92 ± 1.6% | 15414.67 ± 0.2% | 396.35 ± 0.2% | 0.92 | 1.00 | 10.01 | 0.63 |
| other: a heading's start tag | 13 | 321.86 ± 0.6% | 326.63 ± 0.7% | 418.72 ± 0.4% | 44.82 ± 0.3% | 623.65 ± 2.2% | 864.19 ± 0.3% | 18607.71 ± 0.2% | 321.73 ± 0.4% | 0.99 | 1.00 | 7.18 | 0.52 |
| other: a whole word | 11 | 515.11 ± 0.5% | 546.88 ± 0.3% | 862.68 ± 0.5% | 121.14 ± 1.9% | 553.11 ± 2.8% | 837.63 ± 0.4% | 26853.45 ± 0.1% | 516.20 ± 0.1% | 0.94 | 1.00 | 4.25 | 0.93 |
| other: a line's first word, second text | 17 | 502.33 ± 0.5% | 534.72 ± 0.4% | 841.48 ± 0.1% | 129.96 ± 0.1% | 695.51 ± 1.2% | refused | refused | 504.66 ± 0.4% | 0.94 | 1.00 | 3.87 | 0.72 |
| other: fourteen octets before an x | 16 | 102.52 ± 1.3% | 145.96 ± 1.2% | 164.51 ± 0.9% | 15.00 ± 0.5% | 440.67 ± 1.4% | 418.24 ± 1.6% | 12874.79 ± 0.3% | 102.37 ± 0.6% | 0.70 | 1.00 | 6.84 | 0.23 |
| other: a Greek word | 8 | 457.89 ± 0.2% | 599.70 ± 0.1% | 1048.41 ± 0.2% | 59.06 ± 1.2% | 1376.85 ± 0.7% | 1759.98 ± 0.5% | refused | 458.29 ± 0.2% | 0.76 | 1.00 | 7.75 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17227.44 ± 1.3% | not timed | not timed | 16093.88 ± 2.2% | 2015.33 ± 11.0% | not timed | not timed | 17148.32 ± 1.0% | | 1.00 | 1.07 | 8.55 |
| 01-literal/sherlock-casei-en | 522 | 11852.30 ± 2.0% | not timed | not timed | 3590.74 ± 0.2% | 32.56 ± 0.1% | not timed | not timed | 11912.98 ± 0.4% | | 0.99 | 3.30 | 364.03 |
| 01-literal/sherlock-ru | 724 | 17948.40 ± 0.7% | not timed | not timed | 17277.43 ± 0.2% | 1424.30 ± 12.0% | not timed | not timed | 17972.82 ± 0.1% | | 1.00 | 1.04 | 12.60 |
| 01-literal/sherlock-casei-ru | 746 | 6160.81 ± 0.4% | not timed | not timed | 3324.32 ± 0.1% | 31.69 ± 0.4% | not timed | not timed | 6154.69 ± 0.2% | | 1.00 | 1.85 | 194.42 |
| 01-literal/sherlock-zh | 30 | 18460.72 ± 0.8% | not timed | not timed | 18737.36 ± 0.6% | 2613.13 ± 12.8% | not timed | not timed | 18461.68 ± 0.5% | | 1.00 | 0.99 | 7.06 |
| 02-literal-alternate/sherlock-en | 714 | 6121.86 ± 0.3% | not timed | not timed | 3936.67 ± 0.3% | 16.62 ± 0.1% | not timed | not timed | 6126.24 ± 0.6% | | 1.00 | 1.56 | 368.25 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1973.99 ± 1.5% | not timed | not timed | 697.26 ± 0.1% | 11.11 ± 0.1% | not timed | not timed | 1981.24 ± 0.9% | | 1.00 | 2.83 | 177.61 |
| 02-literal-alternate/sherlock-ru | 899 | 5553.11 ± 0.1% | not timed | not timed | 3250.78 ± 0.2% | 22.60 ± 0.1% | not timed | not timed | 5556.44 ± 0.1% | | 1.00 | 1.71 | 245.66 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2053.70 ± 1.0% | not timed | not timed | 1230.26 ± 0.2% | 9.14 ± 1.0% | not timed | not timed | 2056.03 ± 0.5% | | 1.00 | 1.67 | 224.63 |
| 02-literal-alternate/sherlock-zh | 207 | 7341.13 ± 0.1% | not timed | not timed | 4160.03 ± 0.1% | 31.01 ± 0.0% | not timed | not timed | 7346.10 ± 0.5% | | 1.00 | 1.76 | 236.73 |
| 03-date/ascii | 111817 | 132.71 ± 0.7% | not timed | not timed | 95.78 ± 0.1% | 0.20 ± 3.0% | not timed | not timed | 132.59 ± 1.3% | | 1.00 | 1.39 | 655.63 |
| 04-ruff-noqa/real | 84 | 441.63 ± 0.1% | not timed | not timed | 468.10 ± 0.1% | 19.65 ± 1.3% | not timed | not timed | 441.43 ± 0.0% | | 1.00 | 0.94 | 22.47 |
| 04-ruff-noqa/tweaked | 44 | 834.91 ± 0.2% | not timed | not timed | 465.41 ± 0.1% | 359.95 ± 0.3% | not timed | not timed | 831.76 ± 0.1% | | 1.00 | 1.79 | 2.32 |
| 05-lexer-veryl/single | 124800 | 5.22 ± 0.8% | not timed | not timed | 5.21 ± 0.3% | 0.20 ± 2.4% | not timed | not timed | 5.35 ± 0.4% | | 0.98 | 1.00 | 25.89 |
| 06-cloud-flare-redos/original | 107 | 444.38 ± 0.2% | not timed | not timed | 214.62 ± 0.1% | 24.98 ± 0.1% | not timed | not timed | 444.76 ± 0.1% | | 1.00 | 2.07 | 17.79 |
| 06-cloud-flare-redos/simplified-short | 102 | 447.45 ± 0.1% | not timed | not timed | 227.33 ± 0.2% | 26.70 ± 0.5% | not timed | not timed | 446.50 ± 0.1% | | 1.00 | 1.97 | 16.76 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.77 ± 0.1% | not timed | not timed | 253.32 ± 0.0% | 28.75 ± 0.1% | not timed | not timed | 628.10 ± 0.1% | | 1.00 | 2.48 | 21.83 |
| 07-unicode-character-data/parse-line | 558784 | 231.98 ± 4.0% | not timed | not timed | 178.37 ± 0.3% | 40.82 ± 2.2% | not timed | not timed | 230.46 ± 2.4% | | 1.01 | 1.30 | 5.68 |
| 08-words/all-english | 56691 | 123.94 ± 1.2% | not timed | not timed | 83.23 ± 0.1% | 11.45 ± 9.5% | not timed | not timed | 125.12 ± 0.7% | | 0.99 | 1.49 | 10.83 |
| 08-words/long-english | 839 | 614.08 ± 0.8% | not timed | not timed | 597.35 ± 0.1% | 32.49 ± 16.9% | not timed | not timed | 617.11 ± 0.3% | | 1.00 | 1.03 | 18.90 |
| 09-aws-keys/full | 0 | 997.50 ± 0.3% | not timed | not timed | 474.47 ± 0.1% | 64.35 ± 3.4% | not timed | not timed | 996.27 ± 0.1% | | 1.00 | 2.10 | 15.50 |
| 09-aws-keys/quick | 0 | 966.30 ± 0.1% | not timed | not timed | 994.29 ± 0.4% | 416.47 ± 0.4% | not timed | not timed | 967.61 ± 0.1% | | 1.00 | 0.97 | 2.32 |
| 10-bounded-repeat/letters-en | 1833 | 579.51 ± 0.8% | not timed | not timed | 516.73 ± 0.5% | 19.48 ± 0.8% | not timed | not timed | 573.67 ± 0.8% | | 1.01 | 1.12 | 29.76 |
| 10-bounded-repeat/letters-ru | 3475 | 508.04 ± 1.0% | not timed | not timed | 478.61 ± 0.1% | 21.56 ± 18.3% | not timed | not timed | 507.52 ± 1.3% | | 1.00 | 1.06 | 23.56 |
| 10-bounded-repeat/context | 53 | 105.01 ± 2.2% | not timed | not timed | 65.58 ± 0.4% | 19.83 ± 0.3% | not timed | not timed | 105.17 ± 2.0% | | 1.00 | 1.60 | 5.30 |
| 10-bounded-repeat/capitals | 11 | 632.73 ± 8.4% | not timed | not timed | 618.08 ± 0.4% | 36.62 ± 0.1% | not timed | not timed | 635.81 ± 8.3% | | 1.00 | 1.02 | 17.28 |
| 11-unstructured-to-json/extract | 600 | 90.02 ± 0.4% | not timed | not timed | 77.19 ± 0.3% | 48.65 ± 0.7% | not timed | not timed | 90.20 ± 0.5% | | 1.00 | 1.17 | 1.85 |
| 12-dictionary/single | 1 | 559.72 ± 1.1% | not timed | not timed | 561.35 ± 0.2% | 0.41 ± 0.2% | not timed | not timed | 560.22 ± 1.1% | | 1.00 | 1.00 | 1379.20 |
| 14-quadratic/1x | 100 | 22.21 ± 1.7% | not timed | not timed | 10.00 ± 0.3% | 0.95 ± 3.5% | not timed | not timed | 22.22 ± 2.3% | | 1.00 | 2.22 | 23.33 |
| 14-quadratic/2x | 200 | 19.98 ± 1.8% | not timed | not timed | 5.51 ± 0.3% | 0.53 ± 2.2% | not timed | not timed | 19.90 ± 0.8% | | 1.00 | 3.62 | 37.93 |
| 14-quadratic/10x | 1000 | 12.40 ± 0.7% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 2.4% | not timed | not timed | 12.42 ± 0.6% | | 1.00 | 10.22 | 107.27 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.08 ± 2.1% | not timed | not timed | 0.34 ± 0.9% | 0.51 ± 3.9% | not timed | not timed | 1.08 ± 2.7% | | 1.00 | 3.20 | 2.11 |
| 04-ruff-noqa/compile-real | 1 | 107.87 ± 0.6% | not timed | not timed | 13.70 ± 0.4% | 132.02 ± 1.9% | not timed | not timed | 107.31 ± 0.5% | | 1.01 | 7.88 | 0.82 |
| 05-lexer-veryl/compile-single | 1 | 14.43 ± 1.5% | not timed | not timed | 2.52 ± 0.8% | 6.09 ± 8.2% | not timed | not timed | 14.51 ± 0.5% | | 0.99 | 5.73 | 2.37 |
| 07-unicode-character-data/compile | 1 | 119.28 ± 0.6% | not timed | not timed | 25.73 ± 0.3% | 32.05 ± 7.9% | not timed | not timed | 119.84 ± 0.4% | | 1.00 | 4.64 | 3.72 |
| 09-aws-keys/compile-full | 1 | 54.09 ± 1.4% | not timed | not timed | 8.25 ± 0.5% | 20.42 ± 5.8% | not timed | not timed | 54.21 ± 1.1% | | 1.00 | 6.56 | 2.65 |
| 09-aws-keys/compile-quick | 1 | 188.08 ± 0.9% | not timed | not timed | 47.02 ± 0.3% | 122.52 ± 9.4% | not timed | not timed | 188.05 ± 0.5% | | 1.00 | 4.00 | 1.54 |
| 10-bounded-repeat/compile-context | 1 | 63.71 ± 1.9% | not timed | not timed | 11.15 ± 0.2% | 14.34 ± 4.6% | not timed | not timed | 63.83 ± 1.1% | | 1.00 | 5.72 | 4.44 |
| 10-bounded-repeat/compile-capitals | 1 | 78.04 ± 0.8% | not timed | not timed | 8.11 ± 0.2% | 22.32 ± 15.8% | not timed | not timed | 78.54 ± 0.8% | | 0.99 | 9.62 | 3.50 |
| 11-unstructured-to-json/compile | 1 | 183.25 ± 0.6% | not timed | not timed | 41.25 ± 0.2% | 62.98 ± 3.6% | not timed | not timed | 183.57 ± 1.6% | | 1.00 | 4.44 | 2.91 |
| 12-dictionary/compile-single | 1 | 0.34 ± 0.7% | not timed | not timed | 0.07 ± 1.6% | 0.09 ± 14.5% | not timed | not timed | 0.35 ± 1.7% | | 0.99 | 5.19 | 3.67 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.42 ± 2.2% | not timed | not timed | 6.55 ± 0.1% | 0.58 ± 19.5% | not timed | not timed | 7.51 ± 3.0% | | 0.99 | 1.13 | 12.68 |
| dictionary/search/english-10 | 690 | 424.63 ± 6.9% | not timed | not timed | 166.44 ± 1.5% | 0.00 ± 0.9% | not timed | not timed | 428.12 ± 6.8% | | 0.99 | 2.55 | 159216.03 |
| dictionary/search/english-15 | 15 | 560.00 ± 2.0% | not timed | not timed | 558.29 ± 0.1% | 0.37 ± 0.6% | not timed | not timed | 560.34 ± 1.5% | | 1.00 | 1.00 | 1532.18 |
| folly/awyer-inn-busted | 1 | 21178.24 ± 0.1% | not timed | not timed | 142.66 ± 0.1% | 43.81 ± 0.2% | not timed | not timed | 21159.12 ± 0.1% | | 1.00 | 148.45 | 483.43 |
| folly/literal-never-match-rare | 0 | 20464.57 ± 1.9% | not timed | not timed | 19142.47 ± 3.8% | 39878.34 ± 2.4% | not timed | not timed | 20575.21 ± 3.3% | | 0.99 | 1.07 | 0.51 |
| folly/literal-never-match-frequent | 0 | 12696.40 ± 2.4% | not timed | not timed | 19443.64 ± 2.2% | 2190.50 ± 1.1% | not timed | not timed | 12718.33 ± 3.3% | | 1.00 | 0.65 | 5.80 |
| folly/literal-never-match-tricksy | 1 | 8928.79 ± 0.6% | not timed | not timed | 4413.63 ± 0.4% | 3044.81 ± 0.8% | not timed | not timed | 8930.73 ± 0.3% | | 1.00 | 2.02 | 2.93 |
| grep/every-line | 239963 | 1306.94 ± 0.6% | not timed | not timed | 957.03 ± 1.1% | 361.14 ± 16.0% | not timed | not timed | 1315.16 ± 0.7% | | 0.99 | 1.37 | 3.62 |
| grep/long-words-ascii | 5073 | 528.25 ± 0.4% | not timed | not timed | 468.22 ± 0.1% | 45.91 ± 6.3% | not timed | not timed | 528.22 ± 0.1% | | 1.00 | 1.13 | 11.51 |
| imported/leipzig/twain | 811 | 17352.33 ± 1.5% | not timed | not timed | 17497.33 ± 4.5% | 11307.00 ± 12.1% | not timed | not timed | 17407.04 ± 4.3% | | 1.00 | 0.99 | 1.53 |
| imported/leipzig/twain-insensitive | 965 | 9168.11 ± 3.0% | not timed | not timed | 4149.86 ± 3.1% | 37.66 ± 0.5% | not timed | not timed | 9271.04 ± 2.4% | | 0.99 | 2.21 | 243.46 |
| imported/leipzig/shing | 1540 | 12622.26 ± 2.2% | not timed | not timed | 12002.14 ± 1.9% | 34.07 ± 0.1% | not timed | not timed | 12800.69 ± 1.9% | | 0.99 | 1.05 | 370.52 |
| imported/leipzig/huck-saw | 262 | 7349.38 ± 4.8% | not timed | not timed | 5051.92 ± 1.4% | 31.92 ± 0.1% | not timed | not timed | 7357.08 ± 9.1% | | 1.00 | 1.45 | 230.21 |
| imported/leipzig/word-ending-nn | 262 | 602.54 ± 0.2% | not timed | not timed | 617.39 ± 0.2% | 24.86 ± 0.3% | not timed | not timed | 603.42 ± 0.3% | | 1.00 | 0.98 | 24.24 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9408.11 ± 6.3% | not timed | not timed | 4167.69 ± 1.7% | 11.51 ± 0.1% | not timed | not timed | 9289.26 ± 5.1% | | 1.01 | 2.26 | 817.12 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7391.20 ± 7.9% | not timed | not timed | 5258.35 ± 2.9% | 16.86 ± 0.1% | not timed | not timed | 7369.83 ± 5.7% | | 1.00 | 1.41 | 438.35 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4076.97 ± 1.1% | not timed | not timed | 421.50 ± 0.4% | 11.10 ± 0.1% | not timed | not timed | 4015.21 ± 1.8% | | 1.02 | 9.67 | 367.36 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 6736.32 ± 8.2% | not timed | not timed | 615.23 ± 0.1% | 11.14 ± 0.0% | not timed | not timed | 6725.45 ± 12.9% | | 1.00 | 10.95 | 604.78 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6789.54 ± 2.6% | not timed | not timed | 615.63 ± 0.1% | 9.73 ± 0.1% | not timed | not timed | 6731.28 ± 14.5% | | 1.01 | 11.03 | 697.62 |
| imported/leipzig/tom-river | 2 | 5978.46 ± 8.7% | not timed | not timed | 4912.36 ± 4.9% | 31.04 ± 0.1% | not timed | not timed | 6011.11 ± 7.4% | | 0.99 | 1.22 | 192.63 |
| imported/leipzig/ing | 78424 | 602.34 ± 0.9% | not timed | not timed | 572.30 ± 0.1% | 28.26 ± 4.4% | not timed | not timed | 602.94 ± 0.8% | | 1.00 | 1.05 | 21.32 |
| imported/leipzig/ing-whitespace | 55248 | 1930.80 ± 1.0% | not timed | not timed | 2051.21 ± 1.2% | 20.55 ± 3.0% | not timed | not timed | 1929.72 ± 1.2% | | 1.00 | 0.94 | 93.93 |
| imported/leipzig/awyer-inn | 209 | 6007.05 ± 4.4% | not timed | not timed | 4195.95 ± 1.2% | 22.72 ± 0.1% | not timed | not timed | 6143.62 ± 3.8% | | 0.98 | 1.43 | 264.41 |
| imported/leipzig/quotes-bounded | 8886 | 2342.27 ± 0.6% | not timed | not timed | 2874.90 ± 0.9% | 38.15 ± 0.1% | not timed | not timed | 2338.92 ± 0.8% | | 1.00 | 0.81 | 61.39 |
| imported/leipzig/non-ascii-alternate | 2 | 12455.50 ± 2.9% | not timed | not timed | 5444.48 ± 3.6% | 51.01 ± 0.1% | not timed | not timed | 12480.42 ± 2.6% | | 1.00 | 2.29 | 244.16 |
| imported/leipzig/math-symbols | 69 | 1986.33 ± 0.4% | not timed | not timed | 618.31 ± 0.1% | 36.53 ± 0.1% | not timed | not timed | 1990.69 ± 0.7% | | 1.00 | 3.21 | 54.38 |
| imported/leipzig/bounded-strings-ending-z | 0 | 575.79 ± 0.3% | not timed | not timed | 616.17 ± 0.1% | 22.51 ± 0.2% | not timed | not timed | 568.61 ± 0.2% | | 1.01 | 0.93 | 25.58 |
| imported/lh3lh3-reb/uri | 17549 | 914.63 ± 0.2% | not timed | not timed | 1074.73 ± 0.1% | 28.23 ± 2.7% | not timed | not timed | 916.30 ± 0.1% | | 1.00 | 0.85 | 32.40 |
| imported/lh3lh3-reb/email | 15057 | 1325.75 ± 0.1% | not timed | not timed | 1167.00 ± 0.1% | 30.36 ± 2.4% | not timed | not timed | 1329.12 ± 0.1% | | 1.00 | 1.14 | 43.67 |
| imported/lh3lh3-reb/date | 668 | 1103.74 ± 0.2% | not timed | not timed | 1042.04 ± 0.3% | 50.25 ± 3.8% | not timed | not timed | 1105.68 ± 0.2% | | 1.00 | 1.06 | 21.96 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 660.72 ± 0.2% | not timed | not timed | 422.75 ± 0.1% | 15.71 ± 1.3% | not timed | not timed | 659.66 ± 0.4% | | 1.00 | 1.56 | 42.06 |
| imported/mariomka/email | 92 | 23077.67 ± 1.4% | not timed | not timed | 28690.06 ± 2.0% | 32.81 ± 0.0% | not timed | not timed | 23143.26 ± 1.9% | | 1.00 | 0.80 | 703.29 |
| imported/mariomka/uri | 5301 | 5359.75 ± 0.7% | not timed | not timed | 5750.39 ± 1.7% | 32.71 ± 0.3% | not timed | not timed | 5363.79 ± 0.5% | | 1.00 | 0.93 | 163.84 |
| imported/mariomka/ip | 5 | 2507.62 ± 2.8% | not timed | not timed | 2843.73 ± 1.5% | 20.54 ± 0.1% | not timed | not timed | 2498.08 ± 4.3% | | 1.00 | 0.88 | 122.06 |
| imported/rsc/no-exponential | 0 | 606.81 ± 0.2% | not timed | not timed | 321.01 ± 0.1% | 23.87 ± 0.2% | not timed | not timed | 603.68 ± 0.1% | | 1.01 | 1.89 | 25.42 |
| imported/rsc/literal | 1 | 2110.85 ± 14.8% | not timed | not timed | 1586.39 ± 4.5% | 212.11 ± 14.0% | not timed | not timed | 2380.59 ± 14.1% | | 0.89 | 1.33 | 9.95 |
| imported/rsc/not-literal | 2 | 881.27 ± 0.3% | not timed | not timed | 721.44 ± 0.1% | 46.39 ± 0.5% | not timed | not timed | 883.30 ± 10.0% | | 1.00 | 1.22 | 19.00 |
| imported/rsc/match-class | 1 | 1725.48 ± 3.1% | not timed | not timed | 1626.52 ± 0.5% | 58.54 ± 14.4% | not timed | not timed | 1726.58 ± 0.5% | | 1.00 | 1.06 | 29.47 |
| imported/rsc/match-class-in-range | 1 | 1732.67 ± 0.1% | not timed | not timed | 2391.67 ± 2.2% | 60.19 ± 0.3% | not timed | not timed | 1722.92 ± 0.2% | | 1.01 | 0.72 | 28.79 |
| imported/rsc/match-class-unicode | 1 | 553.44 ± 0.3% | not timed | not timed | 507.61 ± 0.1% | 72.44 ± 8.1% | not timed | not timed | 553.39 ± 2.2% | | 1.00 | 1.09 | 7.64 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1444.53 ± 0.4% | not timed | not timed | 949.17 ± 0.1% | 228.08 ± 0.4% | not timed | not timed | 1442.98 ± 0.1% | | 1.00 | 1.52 | 6.33 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21625.83 ± 0.1% | not timed | not timed | 14050.06 ± 0.1% | 3421.04 ± 0.5% | not timed | not timed | 21689.75 ± 0.1% | | 1.00 | 1.54 | 6.32 |
| imported/rsc/anchored-literal-short-match | 4 | 714.73 ± 1.9% | not timed | not timed | 480.19 ± 0.1% | 85.72 ± 13.9% | not timed | not timed | 715.93 ± 1.2% | | 1.00 | 1.49 | 8.34 |
| imported/rsc/anchored-literal-long-match | 4 | 10570.70 ± 2.2% | not timed | not timed | 7259.78 ± 0.4% | 1233.96 ± 8.1% | not timed | not timed | 10767.74 ± 4.7% | | 0.98 | 1.46 | 8.57 |
| imported/rsc/one-pass-short | 17 | 425.00 ± 1.4% | not timed | not timed | 218.03 ± 0.4% | 31.59 ± 12.0% | not timed | not timed | 425.84 ± 7.3% | | 1.00 | 1.95 | 13.45 |
| imported/rsc/one-pass-short-not | 17 | 281.17 ± 7.5% | not timed | not timed | 225.84 ± 0.1% | 30.71 ± 9.5% | not timed | not timed | 280.46 ± 2.8% | | 1.00 | 1.24 | 9.15 |
| imported/rsc/one-pass-long-prefix | 26 | 378.20 ± 7.9% | not timed | not timed | 283.66 ± 0.7% | 95.15 ± 15.0% | not timed | not timed | 383.10 ± 1.8% | | 0.99 | 1.33 | 3.97 |
| imported/rsc/one-pass-long-prefix-not | 26 | 383.70 ± 2.1% | not timed | not timed | 284.57 ± 0.1% | 66.04 ± 19.7% | not timed | not timed | 387.12 ± 2.3% | | 0.99 | 1.35 | 5.81 |
| imported/rsc/long-needle1 | 31 | 21895.66 ± 0.1% | not timed | not timed | 20101.58 ± 0.0% | 3.74 ± 0.3% | not timed | not timed | 21890.54 ± 0.1% | | 1.00 | 1.09 | 5860.14 |
| imported/rsc/long-needle2 | 31 | 22078.79 ± 0.0% | not timed | not timed | 216.40 ± 0.1% | 3.76 ± 0.1% | not timed | not timed | 22069.03 ± 0.1% | | 1.00 | 102.03 | 5866.35 |
| imported/rsc/easy0-32 | 26 | 1420.72 ± 0.3% | not timed | not timed | 1519.66 ± 0.6% | 147.46 ± 21.0% | not timed | not timed | 1406.36 ± 2.2% | | 1.01 | 0.93 | 9.63 |
| imported/rsc/easy0-1k | 26 | 12960.96 ± 0.3% | not timed | not timed | 12546.06 ± 0.2% | 2275.52 ± 15.2% | not timed | not timed | 12943.00 ± 2.0% | | 1.00 | 1.03 | 5.70 |
| imported/rsc/easy0-32k | 26 | 22683.53 ± 0.3% | not timed | not timed | 20416.59 ± 0.2% | 18876.84 ± 0.1% | not timed | not timed | 22699.30 ± 0.1% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 20986.25 ± 1.7% | not timed | not timed | 19506.13 ± 1.8% | 33400.68 ± 3.9% | not timed | not timed | 20910.85 ± 2.8% | | 1.00 | 1.08 | 0.63 |
| imported/rsc/easy1-32 | 19 | 810.55 ± 5.3% | not timed | not timed | 624.55 ± 0.1% | 130.24 ± 15.8% | not timed | not timed | 817.81 ± 2.8% | | 0.99 | 1.30 | 6.22 |
| imported/rsc/easy1-1k | 19 | 16638.44 ± 2.1% | not timed | not timed | 12704.27 ± 0.1% | 2433.59 ± 16.7% | not timed | not timed | 16738.58 ± 0.1% | | 0.99 | 1.31 | 6.84 |
| imported/rsc/easy1-32k | 19 | 521832.21 ± 2.7% | not timed | not timed | 399053.92 ± 0.3% | 20488.23 ± 28.9% | not timed | not timed | 525635.92 ± 0.1% | | 0.99 | 1.31 | 25.47 |
| imported/rsc/easy1-1mb | 19 | 16710916.09 ± 0.3% | not timed | not timed | 13010170.94 ± 0.6% | 36985.99 ± 2.1% | not timed | not timed | 16835545.48 ± 0.2% | | 0.99 | 1.28 | 451.82 |
| imported/rsc/medium-32 | 27 | 780.63 ± 6.9% | not timed | not timed | 617.85 ± 0.3% | 69.93 ± 1.9% | not timed | not timed | 778.39 ± 0.5% | | 1.00 | 1.26 | 11.16 |
| imported/rsc/medium-1k | 27 | 13974.64 ± 0.7% | not timed | not timed | 11097.86 ± 0.1% | 72.42 ± 0.2% | not timed | not timed | 13929.09 ± 0.5% | | 1.00 | 1.26 | 192.97 |
| imported/rsc/medium-32k | 27 | 437231.92 ± 0.4% | not timed | not timed | 348165.00 ± 0.1% | 48.87 ± 0.2% | not timed | not timed | 433254.11 ± 0.4% | | 1.01 | 1.26 | 8947.08 |
| imported/rsc/medium-1mb | 27 | 13893709.35 ± 0.3% | not timed | not timed | 11257957.81 ± 0.4% | 48.79 ± 0.2% | not timed | not timed | 13989171.31 ± 0.0% | | 0.99 | 1.23 | 284737.61 |
| imported/rsc/hard-32 | 58 | 422.59 ± 2.0% | not timed | not timed | 367.89 ± 0.1% | 49.83 ± 7.4% | not timed | not timed | 424.87 ± 0.1% | | 0.99 | 1.15 | 8.48 |
| imported/rsc/hard-1k | 27 | 13608.99 ± 0.1% | not timed | not timed | 11526.60 ± 0.4% | 40.73 ± 0.1% | not timed | not timed | 13611.72 ± 0.3% | | 1.00 | 1.18 | 334.16 |
| imported/rsc/hard-32k | 27 | 424502.27 ± 0.3% | not timed | not timed | 363035.56 ± 1.0% | 29.41 ± 0.4% | not timed | not timed | 424548.82 ± 0.2% | | 1.00 | 1.17 | 14433.33 |
| imported/rsc/hard-1mb | 51 | 8429620.04 ± 0.4% | not timed | not timed | 7267986.55 ± 0.1% | 29.45 ± 0.1% | not timed | not timed | 8445319.96 ± 0.1% | | 1.00 | 1.16 | 286202.27 |
| imported/rsc/reallyhard0-32 | 58 | 268.13 ± 10.7% | not timed | not timed | 223.79 ± 0.1% | 49.63 ± 0.3% | not timed | not timed | 267.89 ± 0.1% | | 1.00 | 1.20 | 5.40 |
| imported/rsc/reallyhard0-1k | 27 | 585.33 ± 0.2% | not timed | not timed | 582.55 ± 0.1% | 40.92 ± 0.1% | not timed | not timed | 582.26 ± 0.3% | | 1.01 | 1.00 | 14.30 |
| imported/rsc/reallyhard0-32k | 27 | 604.60 ± 0.3% | not timed | not timed | 619.15 ± 0.0% | 29.41 ± 0.2% | not timed | not timed | 601.19 ± 0.7% | | 1.01 | 0.98 | 20.56 |
| imported/rsc/reallyhard0-1mb | 51 | 575.59 ± 0.2% | not timed | not timed | 617.62 ± 0.2% | 29.43 ± 0.1% | not timed | not timed | 571.34 ± 0.5% | | 1.01 | 0.93 | 19.56 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.71 ± 1.9% | not timed | not timed | 195.62 ± 0.5% | 60.11 ± 14.6% | not timed | not timed | 292.19 ± 1.9% | | 1.00 | 1.49 | 4.85 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6930.37 ± 0.1% | not timed | not timed | 5921.30 ± 0.0% | 34.41 ± 1.9% | not timed | not timed | 6952.39 ± 0.1% | | 1.00 | 1.17 | 201.40 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21700.42 ± 0.2% | not timed | not timed | 19265.97 ± 0.1% | 25.13 ± 0.9% | not timed | not timed | 21747.66 ± 0.1% | | 1.00 | 1.13 | 863.41 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21742.47 ± 1.1% | not timed | not timed | 19978.06 ± 1.1% | 25.18 ± 0.1% | not timed | not timed | 21834.63 ± 1.5% | | 1.00 | 1.09 | 863.64 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.75 ± 2.1% | not timed | not timed | 212.62 ± 0.4% | 60.80 ± 10.6% | not timed | not timed | 284.42 ± 1.6% | | 1.00 | 1.34 | 4.68 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5872.50 ± 0.1% | not timed | not timed | 6145.49 ± 0.0% | 34.31 ± 1.6% | not timed | not timed | 5875.84 ± 0.1% | | 1.00 | 0.96 | 171.16 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21064.68 ± 0.1% | not timed | not timed | 19320.35 ± 0.2% | 24.97 ± 1.4% | not timed | not timed | 21078.46 ± 0.1% | | 1.00 | 1.09 | 843.66 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21550.74 ± 2.1% | not timed | not timed | 19785.87 ± 1.5% | 25.23 ± 0.2% | not timed | not timed | 21521.73 ± 1.3% | | 1.00 | 1.09 | 854.30 |
| imported/sherlock/name-sherlock | 776 | 19685.97 ± 7.9% | not timed | not timed | 18563.82 ± 0.6% | 10067.68 ± 13.8% | not timed | not timed | 19712.53 ± 2.4% | | 1.00 | 1.06 | 1.96 |
| imported/sherlock/name-holmes | 2766 | 14685.02 ± 1.5% | not timed | not timed | 15567.03 ± 0.5% | 3122.01 ± 11.6% | not timed | not timed | 14847.29 ± 1.3% | | 0.99 | 0.94 | 4.70 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19707.49 ± 9.5% | not timed | not timed | 18564.28 ± 0.3% | 7868.81 ± 11.1% | not timed | not timed | 19746.13 ± 9.7% | | 1.00 | 1.06 | 2.50 |
| imported/sherlock/name-sherlock-casei | 816 | 15438.05 ± 0.2% | not timed | not timed | 4007.65 ± 0.2% | 32.61 ± 0.4% | not timed | not timed | 15455.54 ± 0.3% | | 1.00 | 3.85 | 473.37 |
| imported/sherlock/name-holmes-casei | 2802 | 9381.85 ± 5.3% | not timed | not timed | 3316.50 ± 0.1% | 37.65 ± 0.3% | not timed | not timed | 9358.89 ± 1.8% | | 1.00 | 2.83 | 249.18 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12260.44 ± 0.3% | not timed | not timed | 3945.28 ± 0.2% | 32.55 ± 0.1% | not timed | not timed | 12276.04 ± 0.2% | | 1.00 | 3.11 | 376.69 |
| imported/sherlock/name-whitespace | 1461 | 15258.97 ± 1.5% | not timed | not timed | 14537.23 ± 0.1% | 7341.58 ± 24.4% | not timed | not timed | 15356.13 ± 2.0% | | 0.99 | 1.05 | 2.08 |
| imported/sherlock/name-alt1 | 1142 | 11541.14 ± 2.8% | not timed | not timed | 16529.44 ± 1.0% | 4144.19 ± 13.3% | not timed | not timed | 11536.69 ± 0.2% | | 1.00 | 0.70 | 2.78 |
| imported/sherlock/name-alt2 | 3542 | 8834.39 ± 0.3% | not timed | not timed | 3826.38 ± 0.1% | 31.29 ± 0.2% | not timed | not timed | 8833.27 ± 0.2% | | 1.00 | 2.31 | 282.30 |
| imported/sherlock/name-alt3 | 4507 | 5547.18 ± 0.5% | not timed | not timed | 3628.16 ± 0.1% | 9.95 ± 0.2% | not timed | not timed | 5546.53 ± 0.4% | | 1.00 | 1.53 | 557.43 |
| imported/sherlock/name-alt3-casei | 4593 | 1520.24 ± 2.4% | not timed | not timed | 284.60 ± 0.2% | 6.48 ± 0.1% | not timed | not timed | 1524.40 ± 2.0% | | 1.00 | 5.34 | 234.76 |
| imported/sherlock/name-alt4 | 3686 | 6346.41 ± 0.1% | not timed | not timed | 3782.19 ± 0.1% | 31.37 ± 0.1% | not timed | not timed | 6345.89 ± 0.1% | | 1.00 | 1.68 | 202.32 |
| imported/sherlock/name-alt4-casei | 4254 | 2787.19 ± 3.4% | not timed | not timed | 2581.96 ± 0.2% | 19.84 ± 21.3% | not timed | not timed | 2798.37 ± 1.1% | | 1.00 | 1.08 | 140.49 |
| imported/sherlock/name-alt5 | 4028 | 6367.67 ± 0.3% | not timed | not timed | 3742.33 ± 0.1% | 21.73 ± 0.1% | not timed | not timed | 6370.75 ± 0.4% | | 1.00 | 1.70 | 293.00 |
| imported/sherlock/name-alt5-casei | 4104 | 3501.81 ± 2.3% | not timed | not timed | 2216.10 ± 0.2% | 14.36 ± 0.2% | not timed | not timed | 3501.59 ± 0.9% | | 1.00 | 1.58 | 243.92 |
| imported/sherlock/no-match-uncommon | 0 | 21692.21 ± 0.4% | not timed | not timed | 19690.06 ± 0.6% | 36401.49 ± 0.3% | not timed | not timed | 21684.10 ± 0.5% | | 1.00 | 1.10 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19496.85 ± 0.4% | not timed | not timed | 19605.76 ± 0.4% | 1282.58 ± 0.9% | not timed | not timed | 19484.58 ± 0.4% | | 1.00 | 0.99 | 15.20 |
| imported/sherlock/no-match-really-common | 0 | 15262.98 ± 0.4% | not timed | not timed | 18812.93 ± 1.2% | 1279.96 ± 0.7% | not timed | not timed | 15287.79 ± 0.3% | | 1.00 | 0.81 | 11.92 |
| imported/sherlock/the-lower | 21654 | 2238.96 ± 0.9% | not timed | not timed | 2325.20 ± 0.4% | 234.84 ± 18.6% | not timed | not timed | 2238.38 ± 0.8% | | 1.00 | 0.96 | 9.53 |
| imported/sherlock/the-upper | 2223 | 12314.20 ± 2.0% | not timed | not timed | 13638.76 ± 0.8% | 2704.90 ± 15.3% | not timed | not timed | 12339.14 ± 0.7% | | 1.00 | 0.90 | 4.55 |
| imported/sherlock/the-casei | 23961 | 1933.59 ± 1.3% | not timed | not timed | 1294.93 ± 0.4% | 34.56 ± 23.4% | not timed | not timed | 1935.02 ± 0.5% | | 1.00 | 1.49 | 55.96 |
| imported/sherlock/everything-greedy | 581881 | 278.86 ± 0.7% | not timed | not timed | 165.69 ± 0.2% | 28.50 ± 31.2% | not timed | not timed | 280.11 ± 0.2% | | 1.00 | 1.68 | 9.79 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.31 ± 0.1% | not timed | not timed | 213.76 ± 0.5% | 33.06 ± 0.1% | not timed | not timed | 489.98 ± 0.2% | | 1.00 | 2.30 | 14.89 |
| imported/sherlock/letters | 447175 | 59.68 ± 8.2% | not timed | not timed | 33.00 ± 0.1% | 5.19 ± 20.4% | not timed | not timed | 60.08 ± 7.8% | | 0.99 | 1.81 | 11.51 |
| imported/sherlock/letters-upper | 14180 | 443.54 ± 6.7% | not timed | not timed | 370.79 ± 0.0% | 29.57 ± 2.4% | not timed | not timed | 445.99 ± 0.5% | | 0.99 | 1.20 | 15.00 |
| imported/sherlock/letters-lower | 432995 | 60.82 ± 1.0% | not timed | not timed | 33.95 ± 0.1% | 5.73 ± 34.4% | not timed | not timed | 61.09 ± 0.8% | | 1.00 | 1.79 | 10.62 |
| imported/sherlock/words | 447639 | 112.74 ± 1.3% | not timed | not timed | 82.91 ± 0.2% | 13.79 ± 5.5% | not timed | not timed | 112.24 ± 0.7% | | 1.00 | 1.36 | 8.18 |
| imported/sherlock/before-holmes | 4073 | 10323.35 ± 0.3% | not timed | not timed | 8458.74 ± 0.4% | 24.06 ± 0.9% | not timed | not timed | 10319.96 ± 0.4% | | 1.00 | 1.22 | 429.02 |
| imported/sherlock/before-after-holmes | 2593 | 9740.08 ± 0.8% | not timed | not timed | 9518.87 ± 0.3% | 23.85 ± 0.8% | not timed | not timed | 9744.79 ± 0.6% | | 1.00 | 1.02 | 408.44 |
| imported/sherlock/holmes-cochar-watson | 150 | 5212.52 ± 0.3% | not timed | not timed | 3424.24 ± 0.1% | 31.09 ± 0.1% | not timed | not timed | 5209.16 ± 0.3% | | 1.00 | 1.52 | 167.64 |
| imported/sherlock/holmes-coword-watson | 14309 | 1257.98 ± 5.3% | not timed | not timed | 1123.31 ± 0.6% | 6.78 ± 0.3% | not timed | not timed | 1257.41 ± 5.2% | | 1.00 | 1.12 | 185.49 |
| imported/sherlock/quotes | 14437 | 1470.29 ± 0.3% | not timed | not timed | 1750.95 ± 0.5% | 35.07 ± 0.1% | not timed | not timed | 1469.74 ± 0.4% | | 1.00 | 0.84 | 41.92 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17325.23 ± 0.2% | not timed | not timed | 16120.02 ± 0.1% | 36.86 ± 0.4% | not timed | not timed | 17373.18 ± 0.5% | | 1.00 | 1.07 | 470.03 |
| imported/sherlock/word-ending-n | 35297 | 475.52 ± 3.2% | not timed | not timed | 410.23 ± 0.1% | 23.49 ± 24.1% | not timed | not timed | 474.70 ± 0.2% | | 1.00 | 1.16 | 20.24 |
| imported/sherlock/repeated-class-negation | 2130 | 12400.76 ± 0.6% | not timed | not timed | 10934.45 ± 0.5% | 11.57 ± 0.1% | not timed | not timed | 12378.58 ± 0.6% | | 1.00 | 1.13 | 1071.35 |
| imported/sherlock/ing-suffix | 20547 | 558.70 ± 0.3% | not timed | not timed | 516.21 ± 0.1% | 28.87 ± 0.1% | not timed | not timed | 559.39 ± 0.1% | | 1.00 | 1.08 | 19.35 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1656.30 ± 0.3% | not timed | not timed | 2106.24 ± 0.5% | 20.51 ± 0.2% | not timed | not timed | 1659.40 ± 0.3% | | 1.00 | 0.79 | 80.76 |
| opt/accelerate/whole-line | 239963 | 458.55 ± 0.1% | not timed | not timed | 371.99 ± 0.2% | 91.77 ± 16.9% | not timed | not timed | 459.48 ± 0.5% | | 1.00 | 1.23 | 5.00 |
| opt/accelerate/non-dna | 16745 | 425.30 ± 0.8% | not timed | not timed | 398.18 ± 0.2% | 29.48 ± 19.3% | not timed | not timed | 429.14 ± 0.3% | | 0.99 | 1.07 | 14.43 |
| opt/backtrack/words-english | 40536 | 130.32 ± 1.5% | not timed | not timed | 94.67 ± 0.1% | 19.66 ± 6.4% | not timed | not timed | 129.85 ± 1.6% | | 1.00 | 1.38 | 6.63 |
| opt/fixed-length/too-small-ascii | 0 | 1343.38 ± 0.2% | not timed | not timed | 669.47 ± 1.9% | 79.73 ± 0.6% | not timed | not timed | 1352.16 ± 0.2% | | 0.99 | 2.01 | 16.85 |
| opt/fixed-length/too-big-ascii | 0 | 10549.92 ± 0.2% | not timed | not timed | 5773.16 ± 0.4% | 116.34 ± 0.8% | not timed | not timed | 10513.39 ± 0.7% | | 1.00 | 1.83 | 90.68 |
| opt/fixed-length/go33484-1 | 0 | 2023273.12 ± 0.6% | not timed | not timed | 1101183.88 ± 0.1% | 61595.16 ± 0.9% | not timed | not timed | 2017090.61 ± 0.4% | | 1.00 | 1.84 | 32.85 |
| opt/fixed-length/go33484-2 | 0 | 2019080.50 ± 0.8% | not timed | not timed | 1110280.45 ± 0.1% | 32454.19 ± 0.9% | not timed | not timed | 2021373.97 ± 0.7% | | 1.00 | 1.82 | 62.21 |
| opt/fixed-length/go33484-3 | 0 | 201886.25 ± 0.7% | not timed | not timed | 111510.11 ± 0.1% | 765.51 ± 0.4% | not timed | not timed | 201713.99 ± 0.8% | | 1.00 | 1.81 | 263.73 |
| opt/literal-alt/one-pattern | 1 | 557.60 ± 1.7% | not timed | not timed | 540.00 ± 0.1% | 0.39 ± 0.2% | not timed | not timed | 562.66 ± 1.7% | | 0.99 | 1.03 | 1418.63 |
| opt/onepass/fn-predicate | 916 | 373.76 ± 1.4% | not timed | not timed | 335.38 ± 0.1% | 200.35 ± 17.7% | not timed | not timed | 373.93 ± 0.6% | | 1.00 | 1.11 | 1.87 |
| opt/onepass/first-three-words-english | 35128 | 183.29 ± 2.8% | not timed | not timed | 200.37 ± 0.1% | 76.29 ± 15.1% | not timed | not timed | 180.95 ± 2.7% | | 1.01 | 0.91 | 2.40 |
| opt/prefilter/literal-english | 1 | 19346.72 ± 0.3% | not timed | not timed | 19670.85 ± 0.3% | 17512.86 ± 0.3% | not timed | not timed | 19362.22 ± 0.1% | | 1.00 | 0.98 | 1.10 |
| opt/prefilter/literal-casei-english | 1 | 13487.58 ± 0.1% | not timed | not timed | 4314.81 ± 0.1% | 32.74 ± 0.1% | not timed | not timed | 13493.88 ± 0.2% | | 1.00 | 3.13 | 411.96 |
| opt/prefilter/literal-russian | 1 | 21301.35 ± 0.4% | not timed | not timed | 19828.44 ± 0.7% | 3324.35 ± 0.2% | not timed | not timed | 21317.78 ± 0.3% | | 1.00 | 1.07 | 6.41 |
| opt/prefilter/literal-casei-russian | 1 | 8594.62 ± 0.4% | not timed | not timed | 3892.60 ± 0.1% | 31.69 ± 0.8% | not timed | not timed | 8601.28 ± 0.3% | | 1.00 | 2.21 | 271.21 |
| opt/prefilter/rust-functions | 948 | 6758.76 ± 0.2% | not timed | not timed | 8892.59 ± 0.2% | 1876.89 ± 0.7% | not timed | not timed | 6743.27 ± 1.6% | | 1.00 | 0.76 | 3.60 |
| opt/reverse-anchored/word-end | 1 | 29668281.99 ± 0.1% | not timed | not timed | 20858901.68 ± 0.3% | 50.16 ± 0.1% | not timed | not timed | 29643054.66 ± 0.1% | | 1.00 | 1.42 | 591476.17 |
| opt/reverse-inner/holmes | 2593 | 9722.61 ± 0.5% | not timed | not timed | 9509.65 ± 0.6% | 23.95 ± 1.5% | not timed | not timed | 9722.09 ± 0.6% | | 1.00 | 1.02 | 406.00 |
| opt/reverse-inner/email | 47 | 35712.37 ± 1.7% | not timed | not timed | 44826.40 ± 0.7% | 32.29 ± 0.7% | not timed | not timed | 36048.33 ± 2.5% | | 0.99 | 0.80 | 1106.15 |
| opt/reverse-inner/factored-prefix | 3542 | 594.67 ± 0.2% | not timed | not timed | 595.88 ± 0.0% | 12.55 ± 0.2% | not timed | not timed | 594.65 ± 0.6% | | 1.00 | 1.00 | 47.37 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20374.29 ± 0.2% | not timed | not timed | 612.75 ± 0.3% | 75.20 ± 0.1% | not timed | not timed | 20472.75 ± 0.1% | | 1.00 | 33.25 | 270.94 |
| opt/reverse-inner/no-quadratic-forward | 0 | 646.66 ± 5.7% | not timed | not timed | 287.66 ± 0.3% | 24.83 ± 0.3% | not timed | not timed | 672.33 ± 4.7% | | 0.96 | 2.25 | 26.04 |
| opt/reverse-suffix/holmes | 4073 | 10333.40 ± 0.5% | not timed | not timed | 8489.69 ± 0.5% | 24.06 ± 1.1% | not timed | not timed | 10326.07 ± 0.4% | | 1.00 | 1.22 | 429.48 |
| opt/reverse-suffix/no-quadratic | 0 | 20486.99 ± 0.2% | not timed | not timed | 616.82 ± 0.1% | 75.12 ± 0.1% | not timed | not timed | 20616.90 ± 0.2% | | 0.99 | 33.21 | 272.74 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 161.77 ± 10.4% | not timed | not timed | 132.20 ± 0.2% | 13.50 ± 15.0% | not timed | not timed | 161.44 ± 2.3% | | 1.00 | 1.22 | 11.98 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 161.45 ± 2.4% | not timed | not timed | 132.45 ± 0.1% | 13.21 ± 11.4% | not timed | not timed | 161.92 ± 3.5% | | 1.00 | 1.22 | 12.22 |
| reported/i1095-word-repetition/unicode-search | 512 | 206.68 ± 23.5% | not timed | not timed | 0.54 ± 0.4% | 112.21 ± 8.7% | not timed | not timed | 197.69 ± 23.2% | | 1.05 | 380.72 | 1.84 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.82 ± 0.3% | not timed | not timed | 294.36 ± 0.1% | 104.64 ± 0.1% | not timed | not timed | 322.20 ± 0.2% | | 1.00 | 1.09 | 3.08 |
| reported/i13-subset-regex/original-ascii | 4094 | 9883.24 ± 4.1% | not timed | not timed | 4425.16 ± 1.8% | 11.52 ± 0.0% | not timed | not timed | 10095.47 ± 2.0% | | 0.98 | 2.23 | 857.92 |
| reported/i13-subset-regex/original-unicode | 4094 | 10066.16 ± 3.0% | not timed | not timed | 242.39 ± 3.2% | 11.52 ± 0.2% | not timed | not timed | 9808.43 ± 3.9% | | 1.03 | 41.53 | 873.92 |
| reported/i13-subset-regex/big-ascii | 1955 | 9474.65 ± 6.4% | not timed | not timed | 67.88 ± 3.5% | 9.86 ± 0.1% | not timed | not timed | 9447.09 ± 4.2% | | 1.00 | 139.57 | 960.95 |
| reported/i13-subset-regex/big-unicode | 1955 | 9417.44 ± 4.8% | not timed | not timed | 12.23 ± 54.9% | 9.86 ± 1.2% | not timed | not timed | 9464.98 ± 5.3% | | 0.99 | 770.11 | 955.37 |
| reported/i13-subset-regex/huge-ascii | 55 | 8817.37 ± 6.7% | not timed | not timed | 11.05 ± 0.1% | 8.76 ± 0.0% | not timed | not timed | 8742.41 ± 7.5% | | 1.01 | 797.82 | 1006.61 |
| reported/i13-subset-regex/huge-unicode | 55 | 8384.64 ± 11.3% | not timed | not timed | 11.01 ± 0.4% | 8.75 ± 0.2% | not timed | not timed | 8950.70 ± 8.8% | | 0.94 | 761.43 | 957.98 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.0% | not timed | not timed | 11.08 ± 0.1% | 8.77 ± 0.1% | not timed | not timed | 5.89 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.88 ± 0.1% | not timed | not timed | 10.98 ± 0.4% | 8.75 ± 0.2% | not timed | not timed | 5.86 ± 0.2% | | 1.00 | 0.54 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 481.88 ± 0.2% | not timed | not timed | 104.35 ± 0.2% | 6.65 ± 0.3% | not timed | not timed | 482.25 ± 0.3% | | 1.00 | 4.62 | 72.50 |
| reported/i787-keywords/opt-ascii | 5674 | 482.32 ± 0.4% | not timed | not timed | 270.85 ± 0.1% | 10.21 ± 0.1% | not timed | not timed | 482.19 ± 0.4% | | 1.00 | 1.78 | 47.24 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.1% | not timed | not timed | 4.97 ± 0.2% | 0.05 ± 0.3% | not timed | not timed | 7.18 ± 0.1% | | 1.00 | 1.44 | 145.24 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.1% | not timed | not timed | 2.75 ± 0.2% | 0.01 ± 0.2% | not timed | not timed | 3.44 ± 0.2% | | 1.00 | 1.25 | 268.96 |
| slow/quadratic-haystack-1x | 100 | 22.27 ± 0.8% | not timed | not timed | 10.01 ± 0.2% | 1.01 ± 16.2% | not timed | not timed | 21.82 ± 2.4% | | 1.02 | 2.22 | 21.99 |
| slow/quadratic-haystack-2x | 200 | 19.98 ± 1.1% | not timed | not timed | 5.53 ± 0.2% | 0.54 ± 8.0% | not timed | not timed | 19.59 ± 6.0% | | 1.02 | 3.61 | 36.73 |
| unicode/codepoints/any-one | 1112064 | 294.15 ± 0.5% | not timed | not timed | 175.04 ± 0.3% | 17.90 ± 17.7% | not timed | not timed | 294.43 ± 0.2% | | 1.00 | 1.68 | 16.43 |
| unicode/codepoints/any-all | 4382592 | 292.43 ± 0.3% | not timed | not timed | 246.12 ± 0.1% | 117.27 ± 0.1% | not timed | not timed | 292.32 ± 0.4% | | 1.00 | 1.19 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.75 ± 0.9% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.89 ± 0.4% | not timed | not timed | 616.47 ± 0.3% | 135.37 ± 0.2% | not timed | not timed | 604.18 ± 0.3% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.06 ± 1.8% | not timed | not timed | 38.99 ± 0.2% | 3.75 ± 6.8% | not timed | not timed | 44.93 ± 5.1% | | 1.00 | 1.16 | 12.00 |
| unicode/overlapping-words/english | 6156 | 20.04 ± 2.6% | not timed | not timed | 3.77 ± 0.5% | 2.35 ± 6.8% | not timed | not timed | 18.17 ± 3.4% | | 1.10 | 5.32 | 8.52 |
| unicode/overlapping-words/russian | 5710 | 9.82 ± 1.9% | not timed | not timed | 3.58 ± 0.6% | 6.25 ± 8.0% | not timed | not timed | 9.03 ± 0.4% | | 1.09 | 2.74 | 1.57 |
| unicode/word/boundary-any-english | 450561 | 124.52 ± 2.2% | not timed | not timed | 83.05 ± 0.2% | 12.91 ± 18.1% | not timed | not timed | 126.00 ± 0.3% | | 0.99 | 1.50 | 9.65 |
| unicode/word/boundary-long-english | 3466 | 606.84 ± 0.4% | not timed | not timed | 603.65 ± 0.1% | 32.58 ± 0.7% | not timed | not timed | 608.72 ± 0.3% | | 1.00 | 1.01 | 18.63 |
| unicode/word/around-holmes-english | 27 | 18085.94 ± 0.4% | not timed | not timed | 19405.43 ± 0.8% | 22.29 ± 1.1% | not timed | not timed | 18037.56 ± 1.0% | | 1.00 | 0.93 | 811.43 |
| wild/bibleref/long | 874 | 567.43 ± 0.2% | not timed | not timed | 581.98 ± 0.1% | 6.76 ± 0.2% | not timed | not timed | 566.17 ± 0.3% | | 1.00 | 0.98 | 84.00 |
| wild/bibleref/short | 30 | 27.90 ± 6.3% | not timed | not timed | 30.82 ± 0.3% | 14.13 ± 7.3% | not timed | not timed | 28.11 ± 6.5% | | 0.99 | 0.91 | 1.97 |
| wild/bibleref/line | 874 | 393.01 ± 0.2% | not timed | not timed | 216.96 ± 0.1% | 9.18 ± 0.4% | not timed | not timed | 388.76 ± 0.1% | | 1.01 | 1.81 | 42.81 |
| wild/caddy/caddy | 6 | 412.58 ± 2.3% | not timed | not timed | 241.81 ± 0.1% | 66.64 ± 13.4% | not timed | not timed | 413.28 ± 0.3% | | 1.00 | 1.71 | 6.19 |
| wild/dot-star-capture/rust-src-tools | 6 | 1061.44 ± 0.4% | not timed | not timed | 343.91 ± 0.4% | 13.50 ± 0.2% | not timed | not timed | 1061.21 ± 1.0% | | 1.00 | 3.09 | 78.63 |
| wild/ruff/noqa | 84 | 441.30 ± 0.1% | not timed | not timed | 476.89 ± 0.1% | 19.50 ± 2.3% | not timed | not timed | 440.58 ± 2.3% | | 1.00 | 0.93 | 22.63 |
| wild/ruff/unnecessary-coding-comment | 16 | 983.41 ± 0.5% | not timed | not timed | 702.02 ± 0.1% | 135.24 ± 12.1% | not timed | not timed | 983.93 ± 0.5% | | 1.00 | 1.40 | 7.27 |
| wild/ruff/string-quote-prefix | 2972 | 1420.06 ± 0.6% | not timed | not timed | 440.35 ± 0.1% | 314.78 ± 25.6% | not timed | not timed | 1421.66 ± 0.7% | | 1.00 | 3.22 | 4.51 |
| wild/ruff/space-around-operator | 1224378 | 223.06 ± 1.8% | not timed | not timed | 186.01 ± 0.1% | 18.52 ± 1.6% | not timed | not timed | 223.18 ± 1.8% | | 1.00 | 1.20 | 12.04 |
| wild/ruff/shebang | 282 | 1019.04 ± 0.5% | not timed | not timed | 331.90 ± 0.1% | 111.86 ± 11.9% | not timed | not timed | 1018.15 ± 0.4% | | 1.00 | 3.07 | 9.11 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13515.46 ± 0.6% | not timed | not timed | 13869.58 ± 0.5% | 6923.18 ± 0.4% | not timed | not timed | 13471.37 ± 0.3% | | 1.00 | 0.97 | 1.95 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12874.30 ± 0.4% | not timed | not timed | 13505.94 ± 0.5% | 6381.34 ± 0.4% | not timed | not timed | 12856.58 ± 0.3% | | 1.00 | 0.95 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12687.76 ± 0.7% | not timed | not timed | 13678.18 ± 0.6% | 6610.34 ± 1.0% | not timed | not timed | 12670.36 ± 0.4% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9743.18 ± 0.5% | not timed | not timed | 13567.31 ± 0.4% | 6703.38 ± 0.4% | not timed | not timed | 9738.10 ± 0.2% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 462.45 ± 0.8% | not timed | not timed | 65.36 ± 1.4% | 2.21 ± 0.7% | not timed | not timed | 461.89 ± 1.5% | | 1.00 | 7.07 | 208.93 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 3.8% | not timed | not timed | 0.01 ± 1.0% | 0.01 ± 20.0% | not timed | not timed | 0.03 ± 3.1% | | 1.00 | 3.06 | 4.07 |
| dictionary/compile/english-15 | 1 | 0.34 ± 1.3% | not timed | not timed | 0.07 ± 0.6% | 0.11 ± 28.3% | not timed | not timed | 0.35 ± 4.4% | | 0.99 | 5.00 | 3.20 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 2.1% | not timed | not timed | 0.02 ± 0.6% | 34.98 ± 4.6% | not timed | not timed | 0.22 ± 1.6% | | 1.04 | 12.24 | 0.0065 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.31 ± 5.6% | not timed | not timed | 11.43 ± 0.4% | 54.53 ± 19.1% | not timed | not timed | 46.44 ± 2.0% | | 1.00 | 4.05 | 0.85 |
| reported/i787-keywords/compile | 1 | 35.79 ± 5.4% | not timed | not timed | 2.11 ± 0.9% | 17.10 ± 37.9% | not timed | not timed | 35.84 ± 5.9% | | 1.00 | 16.96 | 2.09 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 367.64 ± 2.0% | not timed | not timed | 121.32 ± 0.4% | 554.65 ± 5.9% | not timed | not timed | 373.17 ± 1.8% | | 0.99 | 3.03 | 0.66 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 46.10 ± 19.3% | not timed | not timed | 4.07 ± 0.8% | 41.74 ± 8.1% | not timed | not timed | 46.15 ± 1.3% | | 1.00 | 11.32 | 1.10 |
| unicode/compile/one-letter | 53 | 6.55 ± 11.8% | not timed | not timed | 4.51 ± 0.3% | 65.48 ± 6.5% | not timed | not timed | 6.58 ± 2.8% | | 0.99 | 1.45 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.01 ± 17.7% | not timed | not timed | 0.10 ± 2.3% | 65.39 ± 11.5% | not timed | not timed | 1.00 ± 14.6% | | 1.01 | 10.36 | 0.0155 |
| unicode/compile/fifty-letters-ascii | 1 | 220.48 ± 4.2% | not timed | not timed | 53.80 ± 0.2% | 193.79 ± 31.9% | not timed | not timed | 227.90 ± 0.4% | | 0.97 | 4.10 | 1.14 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 350.66 ± 24.3% | not timed | not timed | 47.45 ± 0.2% | 696.42 ± 19.8% | not timed | not timed | 357.05 ± 16.5% | | 0.98 | 7.39 | 0.50 |
| unicode/compile/match-every-line-ascii | 4 | 612.42 ± 21.4% | not timed | not timed | 144.36 ± 0.4% | 657.25 ± 14.1% | not timed | not timed | 626.09 ± 23.6% | | 0.98 | 4.24 | 0.93 |
| unicode/compile/negated-class-matches-codepoint | 1 | 302.31 ± 3.4% | not timed | not timed | 50.79 ± 0.3% | 1245.37 ± 11.6% | not timed | not timed | 311.70 ± 3.5% | | 0.97 | 5.95 | 0.24 |
| wild/bibleref/compile | 3 | 5.73 ± 4.2% | not timed | not timed | 1.94 ± 0.2% | 31.17 ± 5.9% | not timed | not timed | 5.82 ± 3.3% | | 0.99 | 2.95 | 0.18 |
| wild/url/compile | 1 | 0.54 ± 6.0% | not timed | not timed | 0.14 ± 0.8% | 0.41 ± 14.9% | not timed | not timed | 0.54 ± 14.2% | | 0.99 | 3.77 | 1.32 |

