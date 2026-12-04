# bench-regex

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261129.201.1 |
| CPU model | Neoverse-N2 |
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
| literal: a word | 217 | 18824.83 ± 3.4% | 10701.41 ± 0.5% | 29.32 ± 0.3% | 17895.84 ± 1.6% | 9006.40 ± 8.4% | 17.38 ± 0.3% | 86.82 ± 0.2% | 18898.15 ± 2.8% | 1.76 | 1.00 | 1.05 | 2.09 |
| literal: a word that is not there | 0 | 21019.00 ± 3.8% | 9805.74 ± 0.5% | 29.27 ± 0.3% | 19321.47 ± 1.9% | 28101.16 ± 1.5% | 17.20 ± 0.1% | 83.50 ± 0.2% | 20730.52 ± 1.5% | 2.14 | 1.01 | 1.09 | 0.75 |
| literal: one of four words | 661 | 6375.25 ± 0.3% | 1773.44 ± 0.3% | 15.65 ± 1.0% | 3947.51 ± 0.3% | 21.88 ± 0.1% | 5.22 ± 0.4% | 6.72 ± 0.3% | 6391.43 ± 0.5% | 3.59 | 1.00 | 1.62 | 291.43 |
| literal: a word in any case | 217 | 14084.71 ± 0.5% | 1901.98 ± 0.4% | 22.02 ± 0.1% | 3964.73 ± 0.4% | 37.94 ± 0.2% | refused | differs | 14054.06 ± 0.9% | 7.41 | 1.00 | 3.55 | 371.26 |
| literal: an href attribute | 33 | 15644.87 ± 2.3% | 617.38 ± 0.1% | 27.21 ± 0.3% | 16948.89 ± 3.2% | 2255.65 ± 8.3% | 13.28 ± 0.3% | 75.94 ± 0.3% | 15645.30 ± 2.0% | 25.34 | 1.00 | 0.92 | 6.94 |
| literal: a word, second text | 123 | 19314.05 ± 2.0% | 4561.22 ± 0.2% | 28.87 ± 0.2% | 18196.85 ± 1.8% | 7557.18 ± 4.2% | 19.60 ± 0.3% | 71.09 ± 0.5% | 19252.74 ± 2.2% | 4.23 | 1.00 | 1.06 | 2.56 |
| class: two capitalized words | 1331 | 1154.40 ± 0.6% | 608.51 ± 0.1% | 27.25 ± 0.4% | 582.64 ± 0.1% | 40.55 ± 8.7% | 14.73 ± 0.2% | 69.19 ± 0.3% | 1154.70 ± 0.7% | 1.90 | 1.00 | 1.98 | 28.47 |
| class: a word that ends in ing | 3399 | 580.92 ± 0.1% | 580.59 ± 0.3% | 18.84 ± 0.1% | 548.16 ± 0.1% | 29.62 ± 9.3% | 8.10 ± 0.1% | 18.40 ± 0.4% | 581.05 ± 0.2% | 1.00 | 1.00 | 1.06 | 19.61 |
| class: a word in capitals | 2332 | 1540.15 ± 0.3% | 609.67 ± 0.1% | 28.58 ± 0.5% | 572.82 ± 0.1% | 43.50 ± 0.1% | 17.13 ± 0.2% | 84.20 ± 0.2% | 1542.44 ± 0.3% | 2.53 | 1.00 | 2.69 | 35.40 |
| class: a number | 8288 | 2618.12 ± 0.8% | 840.59 ± 0.2% | 28.29 ± 0.3% | 1735.98 ± 0.1% | 40.54 ± 16.3% | 0.56 ± 0.2% | 57.41 ± 0.6% | 2617.69 ± 0.3% | 3.11 | 1.00 | 1.51 | 64.58 |
| class: two capitalized words, second text | 5359 | 525.86 ± 0.2% | 532.06 ± 0.3% | 24.68 ± 0.2% | 485.06 ± 0.0% | 32.61 ± 12.8% | 16.67 ± 0.2% | 64.32 ± 0.1% | 524.46 ± 0.1% | 0.99 | 1.00 | 1.08 | 16.13 |
| other: a word between two words | 6104 | 781.64 ± 0.5% | 602.37 ± 0.2% | 24.70 ± 0.4% | 735.59 ± 0.2% | 102.88 ± 17.0% | 11.22 ± 0.2% | 70.15 ± 0.2% | 781.54 ± 0.5% | 1.30 | 1.00 | 1.06 | 7.60 |
| other: a number before a unit, second text | 1481 | 6171.60 ± 0.8% | 1142.03 ± 0.2% | 27.66 ± 0.4% | 5684.92 ± 0.3% | 40.74 ± 11.0% | 17.80 ± 0.2% | 67.48 ± 0.4% | 6158.21 ± 0.9% | 5.40 | 1.00 | 1.09 | 151.50 |
| other: a heading's start tag | 110 | 13907.95 ± 2.0% | 749.49 ± 0.1% | 28.38 ± 0.2% | 1708.93 ± 0.2% | 1585.56 ± 1.5% | 16.24 ± 0.4% | 89.80 ± 0.3% | 14084.59 ± 1.1% | 18.56 | 0.99 | 8.14 | 8.77 |
| other: a whole word | 217 | 15911.50 ± 0.8% | 608.11 ± 0.3% | 29.57 ± 0.3% | 14549.03 ± 0.7% | 49.27 ± 9.2% | 13.40 ± 0.3% | 56.64 ± 0.4% | 15975.87 ± 1.0% | 26.17 | 1.00 | 1.09 | 322.96 |
| other: a line's first word, second text | 3716 | 2575.14 ± 0.6% | 597.69 ± 0.1% | 31.36 ± 0.7% | 1717.41 ± 0.5% | 62.78 ± 4.3% | refused | refused | 2579.01 ± 0.9% | 4.31 | 1.00 | 1.50 | 41.02 |
| other: fourteen octets before an x | 87 | 21206.30 ± 2.1% | 235.90 ± 0.6% | 7.57 ± 0.1% | 4006.58 ± 0.9% | 10.61 ± 0.5% | differs | 17.87 ± 0.5% | 21239.49 ± 9.0% | 89.89 | 1.00 | 5.29 | 1998.78 |
| other: a Greek word | 21815 | 530.54 ± 0.5% | 421.52 ± 0.3% | 39.00 ± 0.2% | 290.03 ± 0.4% | 49.18 ± 10.7% | differs | refused | 531.67 ± 0.2% | 1.26 | 1.00 | 1.83 | 10.79 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.67 ± 0.2% | 29.67 ± 0.2% | 1.01 ± 0.2% | 19.66 ± 0.4% | 2.78 ± 0.6% | differs | 4.02 ± 0.1% | 29.68 ± 0.1% | 1.00 | 1.00 | 1.51 | 10.68 |
| a UUID | 32895 | 24.28 ± 0.3% | 24.22 ± 0.3% | 0.84 ± 0.3% | 15.13 ± 0.5% | 3.10 ± 0.6% | 0.72 ± 0.2% | 3.62 ± 0.4% | 24.23 ± 0.3% | 1.00 | 1.00 | 1.60 | 7.82 |
| an IPv4 address | 33176 | 39.14 ± 0.1% | 39.09 ± 0.3% | 2.30 ± 0.1% | 29.28 ± 0.8% | 6.65 ± 0.8% | differs | 4.13 ± 0.5% | 39.10 ± 0.1% | 1.00 | 1.00 | 1.34 | 5.89 |
| a date and time | 32954 | 34.26 ± 0.1% | 34.13 ± 1.1% | 1.61 ± 0.2% | 21.41 ± 0.7% | 7.04 ± 0.0% | 1.20 ± 0.2% | 7.11 ± 0.5% | 34.13 ± 0.0% | 1.00 | 1.00 | 1.60 | 4.87 |
| a field path | 32606 | 33.02 ± 0.2% | 33.04 ± 0.2% | 1.11 ± 0.2% | 23.08 ± 0.4% | 3.51 ± 0.5% | differs | 2.95 ± 0.1% | 33.03 ± 0.1% | 1.00 | 1.00 | 1.43 | 9.42 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.08 ± 0.4% | 11.08 ± 0.3% | 11.07 ± 0.4% | 11.34 ± 0.2% | 4.99 ± 2.1% | 0.91 ± 0.6% | none | 11.07 ± 0.3% | 1.00 | 1.00 | 0.98 | 2.22 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 214.31 ± 0.1% | 214.46 ± 0.2% | 255.91 ± 0.1% | 86.61 ± 0.2% | 221.34 ± 1.0% | 485.78 ± 2.5% | 3825.03 ± 2.1% | 214.12 ± 0.3% | 1.00 | 1.00 | 2.47 | 0.97 |
| a UUID | 62 | 148.28 ± 0.1% | 148.44 ± 0.1% | 167.35 ± 0.1% | 45.50 ± 0.6% | 98.13 ± 0.7% | 188.84 ± 2.4% | 4327.25 ± 0.3% | 148.35 ± 0.2% | 1.00 | 1.00 | 3.26 | 1.51 |
| an IPv4 address | 29 | 395.82 ± 0.4% | 397.77 ± 0.2% | 567.59 ± 0.5% | 77.31 ± 0.5% | 129.07 ± 1.6% | 303.31 ± 1.0% | 7635.67 ± 0.5% | 396.08 ± 0.1% | 1.00 | 1.00 | 5.12 | 3.07 |
| a date and time | 56 | 274.94 ± 0.2% | 275.15 ± 0.2% | 346.29 ± 0.3% | 72.65 ± 0.6% | 136.12 ± 1.0% | 327.31 ± 1.8% | 4906.57 ± 0.7% | 275.28 ± 0.2% | 1.00 | 1.00 | 3.78 | 2.02 |
| a field path | 39 | 215.64 ± 0.6% | 215.80 ± 0.2% | 257.71 ± 0.2% | 79.95 ± 0.2% | 204.65 ± 1.0% | 504.43 ± 2.6% | 4903.29 ± 0.9% | 215.53 ± 0.1% | 1.00 | 1.00 | 2.70 | 1.05 |
| literal: a word | 7 | 535.96 ± 0.6% | 571.19 ± 0.5% | 1007.21 ± 0.2% | 511.17 ± 0.9% | 626.63 ± 12.9% | 956.31 ± 0.6% | 30262.00 ± 0.1% | 535.83 ± 0.2% | 0.94 | 1.00 | 1.05 | 0.86 |
| literal: a word that is not there | 8 | 512.09 ± 0.7% | 547.94 ± 0.4% | 942.75 ± 0.9% | 466.23 ± 0.1% | 598.72 ± 1.1% | 906.24 ± 0.5% | 29057.86 ± 0.3% | 512.02 ± 0.4% | 0.93 | 1.00 | 1.10 | 0.86 |
| literal: one of four words | 26 | 221.51 ± 0.6% | 340.99 ± 0.7% | 462.74 ± 0.6% | 50.01 ± 0.2% | 239.89 ± 0.9% | 374.78 ± 0.5% | 15785.70 ± 0.1% | 220.79 ± 0.4% | 0.65 | 1.00 | 4.43 | 0.92 |
| literal: a word in any case | 11 | 413.64 ± 0.3% | 440.10 ± 0.1% | 656.75 ± 0.2% | 15.68 ± 0.2% | 641.25 ± 1.9% | refused | 23457.10 ± 0.3% | 413.66 ± 0.1% | 0.94 | 1.00 | 26.38 | 0.65 |
| literal: an href attribute | 12 | 289.27 ± 0.2% | 297.61 ± 0.5% | 385.04 ± 0.5% | 44.76 ± 0.7% | 494.60 ± 3.7% | 767.06 ± 0.5% | 21478.78 ± 0.3% | 289.13 ± 0.5% | 0.97 | 1.00 | 6.46 | 0.58 |
| literal: a word, second text | 10 | 471.60 ± 0.3% | 511.48 ± 0.2% | 839.19 ± 0.5% | 404.58 ± 0.7% | 540.90 ± 1.7% | 800.49 ± 0.3% | 27040.22 ± 0.1% | 471.96 ± 0.4% | 0.92 | 1.00 | 1.17 | 0.87 |
| class: two capitalized words | 23 | 414.39 ± 0.6% | 439.82 ± 0.6% | 654.11 ± 0.8% | 100.02 ± 2.1% | 500.73 ± 0.7% | 751.14 ± 1.4% | 6483.66 ± 0.2% | 414.36 ± 0.5% | 0.94 | 1.00 | 4.14 | 0.83 |
| class: a word that ends in ing | 9 | 505.51 ± 0.4% | 561.75 ± 0.2% | 986.73 ± 0.1% | 132.47 ± 1.1% | 751.62 ± 3.9% | 1104.82 ± 0.8% | 15922.01 ± 0.1% | 505.64 ± 0.4% | 0.90 | 1.00 | 3.82 | 0.67 |
| class: a word in capitals | 16 | 478.08 ± 0.2% | 512.82 ± 0.8% | 852.54 ± 0.1% | 134.73 ± 0.8% | 749.24 ± 0.8% | 1020.32 ± 0.4% | 8513.70 ± 0.4% | 478.05 ± 0.2% | 0.93 | 1.00 | 3.55 | 0.64 |
| class: a number | 6 | 600.90 ± 0.3% | 655.30 ± 0.7% | 1293.71 ± 0.2% | 41.62 ± 1.4% | 1385.41 ± 1.4% | 1868.98 ± 1.4% | 22795.86 ± 0.3% | 600.80 ± 0.2% | 0.92 | 1.00 | 14.44 | 0.43 |
| class: two capitalized words, second text | 23 | 414.35 ± 0.4% | 440.48 ± 0.2% | 654.83 ± 0.4% | 100.44 ± 2.8% | 500.13 ± 1.2% | 764.21 ± 0.5% | 6488.07 ± 0.4% | 413.60 ± 0.5% | 0.94 | 1.00 | 4.13 | 0.83 |
| other: a word between two words | 13 | 469.85 ± 0.5% | 485.43 ± 0.3% | 763.00 ± 0.2% | 135.11 ± 1.1% | 499.00 ± 1.3% | 810.57 ± 0.5% | 14733.44 ± 0.3% | 469.51 ± 0.3% | 0.97 | 1.00 | 3.48 | 0.94 |
| other: a number before a unit, second text | 15 | 375.53 ± 0.2% | 410.39 ± 0.6% | 598.74 ± 0.6% | 39.33 ± 0.5% | 629.19 ± 1.4% | 886.42 ± 0.1% | 15198.41 ± 0.1% | 375.59 ± 0.4% | 0.92 | 1.00 | 9.55 | 0.60 |
| other: a heading's start tag | 13 | 304.53 ± 0.3% | 310.08 ± 0.1% | 406.52 ± 0.4% | 43.50 ± 0.1% | 622.85 ± 0.9% | 871.74 ± 0.2% | 18040.16 ± 0.4% | 304.78 ± 0.3% | 0.98 | 1.00 | 7.00 | 0.49 |
| other: a whole word | 11 | 489.81 ± 0.4% | 517.66 ± 0.4% | 854.80 ± 0.1% | 119.11 ± 1.0% | 558.91 ± 2.4% | 830.82 ± 0.5% | 26920.20 ± 0.3% | 489.52 ± 0.3% | 0.95 | 1.00 | 4.11 | 0.88 |
| other: a line's first word, second text | 17 | 480.02 ± 0.4% | 508.04 ± 0.2% | 834.41 ± 0.2% | 128.27 ± 0.7% | 703.97 ± 1.1% | refused | refused | 481.05 ± 1.0% | 0.94 | 1.00 | 3.74 | 0.68 |
| other: fourteen octets before an x | 16 | 100.98 ± 0.4% | 143.28 ± 0.6% | 164.09 ± 0.9% | 14.94 ± 0.6% | 450.71 ± 0.9% | 411.05 ± 1.2% | 12689.83 ± 0.4% | 101.09 ± 0.2% | 0.70 | 1.00 | 6.76 | 0.22 |
| other: a Greek word | 8 | 410.88 ± 0.3% | 555.01 ± 0.3% | 988.46 ± 0.2% | 58.91 ± 1.0% | 1384.76 ± 1.2% | 1843.21 ± 0.7% | refused | 410.70 ± 0.2% | 0.74 | 1.00 | 6.97 | 0.30 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 16996.13 ± 1.3% | not timed | not timed | 15974.72 ± 1.1% | 2116.91 ± 10.6% | not timed | not timed | 16952.95 ± 0.9% | | 1.00 | 1.06 | 8.03 |
| 01-literal/sherlock-casei-en | 522 | 11745.47 ± 2.2% | not timed | not timed | 3585.31 ± 0.3% | 32.60 ± 0.4% | not timed | not timed | 11759.93 ± 1.0% | | 1.00 | 3.28 | 360.29 |
| 01-literal/sherlock-ru | 724 | 17993.45 ± 0.4% | not timed | not timed | 17301.14 ± 0.5% | 1564.70 ± 12.0% | not timed | not timed | 18008.13 ± 0.6% | | 1.00 | 1.04 | 11.50 |
| 01-literal/sherlock-casei-ru | 746 | 6160.57 ± 0.2% | not timed | not timed | 3326.45 ± 0.1% | 31.66 ± 1.0% | not timed | not timed | 6160.67 ± 0.1% | | 1.00 | 1.85 | 194.60 |
| 01-literal/sherlock-zh | 30 | 18207.16 ± 0.4% | not timed | not timed | 18516.95 ± 1.8% | 2528.24 ± 7.0% | not timed | not timed | 18155.31 ± 0.2% | | 1.00 | 0.98 | 7.20 |
| 02-literal-alternate/sherlock-en | 714 | 6101.20 ± 0.4% | not timed | not timed | 3934.33 ± 0.3% | 16.63 ± 0.1% | not timed | not timed | 6110.74 ± 0.3% | | 1.00 | 1.55 | 366.83 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1965.69 ± 1.1% | not timed | not timed | 695.61 ± 0.2% | 11.11 ± 0.2% | not timed | not timed | 1970.85 ± 0.7% | | 1.00 | 2.83 | 176.91 |
| 02-literal-alternate/sherlock-ru | 899 | 5541.10 ± 0.2% | not timed | not timed | 3254.00 ± 0.1% | 22.64 ± 0.1% | not timed | not timed | 5534.16 ± 0.2% | | 1.00 | 1.70 | 244.80 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2045.25 ± 0.7% | not timed | not timed | 1230.30 ± 0.3% | 9.14 ± 2.5% | not timed | not timed | 2046.10 ± 0.5% | | 1.00 | 1.66 | 223.75 |
| 02-literal-alternate/sherlock-zh | 207 | 7331.95 ± 0.3% | not timed | not timed | 4162.68 ± 0.1% | 31.53 ± 0.2% | not timed | not timed | 7337.84 ± 0.3% | | 1.00 | 1.76 | 232.57 |
| 03-date/ascii | 111817 | 131.85 ± 0.6% | not timed | not timed | 96.43 ± 0.2% | 0.20 ± 3.1% | not timed | not timed | 132.06 ± 0.7% | | 1.00 | 1.37 | 650.81 |
| 04-ruff-noqa/real | 84 | 441.46 ± 0.0% | not timed | not timed | 462.48 ± 0.2% | 19.58 ± 1.0% | not timed | not timed | 441.78 ± 0.1% | | 1.00 | 0.95 | 22.55 |
| 04-ruff-noqa/tweaked | 44 | 835.59 ± 0.2% | not timed | not timed | 458.31 ± 0.0% | 364.27 ± 1.6% | not timed | not timed | 834.57 ± 0.2% | | 1.00 | 1.82 | 2.29 |
| 05-lexer-veryl/single | 124800 | 5.52 ± 2.0% | not timed | not timed | 5.09 ± 0.1% | 0.21 ± 4.5% | not timed | not timed | 5.55 ± 3.4% | | 0.99 | 1.08 | 26.75 |
| 06-cloud-flare-redos/original | 107 | 445.66 ± 0.5% | not timed | not timed | 217.10 ± 0.0% | 24.83 ± 0.3% | not timed | not timed | 445.41 ± 0.1% | | 1.00 | 2.05 | 17.95 |
| 06-cloud-flare-redos/simplified-short | 102 | 447.18 ± 0.2% | not timed | not timed | 227.70 ± 0.1% | 26.66 ± 0.2% | not timed | not timed | 446.86 ± 0.2% | | 1.00 | 1.96 | 16.77 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.57 ± 0.1% | not timed | not timed | 255.24 ± 0.1% | 28.83 ± 0.0% | not timed | not timed | 627.68 ± 0.2% | | 1.00 | 2.46 | 21.76 |
| 07-unicode-character-data/parse-line | 558784 | 240.43 ± 2.7% | not timed | not timed | 170.01 ± 0.4% | 42.70 ± 4.9% | not timed | not timed | 238.25 ± 3.2% | | 1.01 | 1.41 | 5.63 |
| 08-words/all-english | 56691 | 125.69 ± 0.8% | not timed | not timed | 82.97 ± 0.1% | 11.93 ± 6.8% | not timed | not timed | 125.89 ± 0.8% | | 1.00 | 1.51 | 10.54 |
| 08-words/long-english | 839 | 621.65 ± 0.5% | not timed | not timed | 593.95 ± 0.4% | 32.68 ± 0.3% | not timed | not timed | 623.83 ± 0.2% | | 1.00 | 1.05 | 19.02 |
| 09-aws-keys/full | 0 | 990.89 ± 0.3% | not timed | not timed | 459.20 ± 0.1% | 64.47 ± 3.5% | not timed | not timed | 989.94 ± 0.1% | | 1.00 | 2.16 | 15.37 |
| 09-aws-keys/quick | 0 | 963.67 ± 0.2% | not timed | not timed | 983.63 ± 0.2% | 420.24 ± 0.8% | not timed | not timed | 965.21 ± 0.1% | | 1.00 | 0.98 | 2.29 |
| 10-bounded-repeat/letters-en | 1833 | 584.83 ± 3.0% | not timed | not timed | 515.60 ± 0.3% | 19.53 ± 0.3% | not timed | not timed | 586.86 ± 2.2% | | 1.00 | 1.13 | 29.95 |
| 10-bounded-repeat/letters-ru | 3475 | 504.76 ± 1.1% | not timed | not timed | 478.19 ± 0.2% | 21.42 ± 16.9% | not timed | not timed | 505.72 ± 1.0% | | 1.00 | 1.06 | 23.56 |
| 10-bounded-repeat/context | 53 | 106.60 ± 2.2% | not timed | not timed | 65.82 ± 0.4% | 19.79 ± 0.2% | not timed | not timed | 106.52 ± 1.9% | | 1.00 | 1.62 | 5.39 |
| 10-bounded-repeat/capitals | 11 | 635.23 ± 8.2% | not timed | not timed | 616.81 ± 0.0% | 36.44 ± 0.2% | not timed | not timed | 637.57 ± 8.3% | | 1.00 | 1.03 | 17.43 |
| 11-unstructured-to-json/extract | 600 | 89.39 ± 0.6% | not timed | not timed | 77.65 ± 0.8% | 49.07 ± 0.8% | not timed | not timed | 88.89 ± 0.7% | | 1.01 | 1.15 | 1.82 |
| 12-dictionary/single | 1 | 561.33 ± 1.8% | not timed | not timed | 560.53 ± 0.2% | 0.41 ± 0.1% | not timed | not timed | 561.17 ± 1.4% | | 1.00 | 1.00 | 1373.30 |
| 14-quadratic/1x | 100 | 22.65 ± 0.8% | not timed | not timed | 10.00 ± 0.1% | 0.97 ± 4.4% | not timed | not timed | 22.65 ± 2.9% | | 1.00 | 2.26 | 23.27 |
| 14-quadratic/2x | 200 | 20.02 ± 1.2% | not timed | not timed | 5.55 ± 0.1% | 0.54 ± 1.1% | not timed | not timed | 20.00 ± 1.1% | | 1.00 | 3.61 | 37.38 |
| 14-quadratic/10x | 1000 | 12.46 ± 0.3% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.8% | not timed | not timed | 12.43 ± 0.4% | | 1.00 | 10.27 | 108.06 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.12 ± 0.7% | not timed | not timed | 0.34 ± 0.6% | 0.54 ± 5.7% | not timed | not timed | 1.11 ± 1.0% | | 1.00 | 3.27 | 2.06 |
| 04-ruff-noqa/compile-real | 1 | 104.42 ± 0.3% | not timed | not timed | 13.81 ± 0.4% | 139.06 ± 2.7% | not timed | not timed | 104.47 ± 0.4% | | 1.00 | 7.56 | 0.75 |
| 05-lexer-veryl/compile-single | 1 | 14.47 ± 1.9% | not timed | not timed | 2.55 ± 1.3% | 6.47 ± 1.5% | not timed | not timed | 14.53 ± 0.3% | | 1.00 | 5.68 | 2.24 |
| 07-unicode-character-data/compile | 1 | 115.93 ± 1.6% | not timed | not timed | 25.97 ± 0.4% | 36.06 ± 3.5% | not timed | not timed | 115.66 ± 0.2% | | 1.00 | 4.46 | 3.21 |
| 09-aws-keys/compile-full | 1 | 53.82 ± 1.3% | not timed | not timed | 8.31 ± 0.7% | 23.29 ± 1.9% | not timed | not timed | 53.93 ± 0.3% | | 1.00 | 6.48 | 2.31 |
| 09-aws-keys/compile-quick | 1 | 182.12 ± 0.9% | not timed | not timed | 47.53 ± 0.3% | 134.23 ± 3.1% | not timed | not timed | 181.77 ± 0.3% | | 1.00 | 3.83 | 1.36 |
| 10-bounded-repeat/compile-context | 1 | 63.73 ± 2.0% | not timed | not timed | 11.16 ± 0.1% | 16.00 ± 2.4% | not timed | not timed | 63.45 ± 0.7% | | 1.00 | 5.71 | 3.98 |
| 10-bounded-repeat/compile-capitals | 1 | 77.89 ± 2.1% | not timed | not timed | 8.13 ± 0.6% | 23.54 ± 0.6% | not timed | not timed | 77.99 ± 1.4% | | 1.00 | 9.58 | 3.31 |
| 11-unstructured-to-json/compile | 1 | 179.59 ± 0.4% | not timed | not timed | 41.56 ± 0.8% | 67.64 ± 3.7% | not timed | not timed | 178.74 ± 0.8% | | 1.00 | 4.32 | 2.66 |
| 12-dictionary/compile-single | 1 | 0.35 ± 2.7% | not timed | not timed | 0.07 ± 35.4% | 0.10 ± 7.7% | not timed | not timed | 0.35 ± 1.1% | | 0.99 | 5.25 | 3.53 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.68 ± 1.8% | not timed | not timed | 6.46 ± 0.3% | 0.58 ± 19.1% | not timed | not timed | 7.80 ± 3.0% | | 0.98 | 1.19 | 13.26 |
| dictionary/search/english-10 | 690 | 429.89 ± 7.2% | not timed | not timed | 166.32 ± 0.8% | 0.00 ± 0.4% | not timed | not timed | 416.43 ± 7.1% | | 1.03 | 2.58 | 165396.76 |
| dictionary/search/english-15 | 15 | 565.37 ± 1.4% | not timed | not timed | 559.17 ± 0.1% | 0.37 ± 0.3% | not timed | not timed | 566.81 ± 1.4% | | 1.00 | 1.01 | 1540.52 |
| folly/awyer-inn-busted | 1 | 21508.21 ± 0.1% | not timed | not timed | 143.10 ± 0.1% | 43.75 ± 0.3% | not timed | not timed | 21503.92 ± 0.2% | | 1.00 | 150.30 | 491.56 |
| folly/literal-never-match-rare | 0 | 21031.81 ± 0.6% | not timed | not timed | 19852.65 ± 0.4% | 40801.58 ± 0.8% | not timed | not timed | 21044.34 ± 0.5% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12895.89 ± 3.1% | not timed | not timed | 19774.27 ± 0.6% | 2201.19 ± 0.4% | not timed | not timed | 12903.48 ± 3.1% | | 1.00 | 0.65 | 5.86 |
| folly/literal-never-match-tricksy | 1 | 8883.43 ± 0.5% | not timed | not timed | 4410.26 ± 0.4% | 3048.59 ± 0.8% | not timed | not timed | 8893.64 ± 0.4% | | 1.00 | 2.01 | 2.91 |
| grep/every-line | 239963 | 1300.82 ± 0.6% | not timed | not timed | 956.37 ± 0.9% | 377.63 ± 20.2% | not timed | not timed | 1306.73 ± 0.5% | | 1.00 | 1.36 | 3.44 |
| grep/long-words-ascii | 5073 | 525.46 ± 0.1% | not timed | not timed | 469.09 ± 0.2% | 46.20 ± 6.2% | not timed | not timed | 525.71 ± 0.4% | | 1.00 | 1.12 | 11.37 |
| imported/leipzig/twain | 811 | 18900.15 ± 2.1% | not timed | not timed | 19552.68 ± 0.5% | 11810.83 ± 10.2% | not timed | not timed | 19004.20 ± 0.4% | | 0.99 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9637.94 ± 1.2% | not timed | not timed | 4241.00 ± 1.0% | 37.72 ± 0.5% | not timed | not timed | 9706.11 ± 1.4% | | 0.99 | 2.27 | 255.49 |
| imported/leipzig/shing | 1540 | 14412.07 ± 3.1% | not timed | not timed | 13447.57 ± 1.3% | 34.07 ± 0.1% | not timed | not timed | 14699.51 ± 3.8% | | 0.98 | 1.07 | 423.04 |
| imported/leipzig/huck-saw | 262 | 8144.26 ± 3.2% | not timed | not timed | 5555.48 ± 1.1% | 31.72 ± 0.2% | not timed | not timed | 8235.17 ± 4.1% | | 0.99 | 1.47 | 256.78 |
| imported/leipzig/word-ending-nn | 262 | 601.87 ± 0.4% | not timed | not timed | 615.96 ± 0.1% | 24.83 ± 0.4% | not timed | not timed | 604.21 ± 0.4% | | 1.00 | 0.98 | 24.24 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10107.05 ± 2.5% | not timed | not timed | 4468.99 ± 0.4% | 11.53 ± 0.1% | not timed | not timed | 10097.68 ± 0.5% | | 1.00 | 2.26 | 876.78 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7807.25 ± 2.4% | not timed | not timed | 5472.43 ± 0.9% | 16.84 ± 0.0% | not timed | not timed | 7828.97 ± 2.4% | | 1.00 | 1.43 | 463.56 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4172.34 ± 0.7% | not timed | not timed | 418.05 ± 0.5% | 11.10 ± 0.2% | not timed | not timed | 4177.62 ± 1.0% | | 1.00 | 9.98 | 375.95 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7320.38 ± 2.7% | not timed | not timed | 614.79 ± 0.1% | 11.12 ± 0.1% | not timed | not timed | 7305.33 ± 3.2% | | 1.00 | 11.91 | 658.14 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7233.64 ± 2.7% | not timed | not timed | 615.06 ± 0.1% | 9.75 ± 0.1% | not timed | not timed | 7303.96 ± 1.9% | | 0.99 | 11.76 | 741.79 |
| imported/leipzig/tom-river | 2 | 6494.95 ± 2.0% | not timed | not timed | 5148.57 ± 0.1% | 30.88 ± 0.2% | not timed | not timed | 6604.96 ± 1.6% | | 0.98 | 1.26 | 210.31 |
| imported/leipzig/ing | 78424 | 602.96 ± 0.5% | not timed | not timed | 571.32 ± 0.2% | 28.14 ± 3.2% | not timed | not timed | 602.23 ± 0.7% | | 1.00 | 1.06 | 21.43 |
| imported/leipzig/ing-whitespace | 55248 | 1934.63 ± 1.0% | not timed | not timed | 2065.30 ± 1.0% | 20.57 ± 2.9% | not timed | not timed | 1939.17 ± 0.3% | | 1.00 | 0.94 | 94.03 |
| imported/leipzig/awyer-inn | 209 | 6350.92 ± 0.8% | not timed | not timed | 4267.42 ± 0.6% | 22.73 ± 0.1% | not timed | not timed | 6372.21 ± 1.3% | | 1.00 | 1.49 | 279.41 |
| imported/leipzig/quotes-bounded | 8886 | 2392.83 ± 0.3% | not timed | not timed | 3008.56 ± 0.5% | 38.24 ± 0.1% | not timed | not timed | 2405.82 ± 1.4% | | 0.99 | 0.80 | 62.57 |
| imported/leipzig/non-ascii-alternate | 2 | 12849.68 ± 2.0% | not timed | not timed | 5663.89 ± 0.2% | 50.66 ± 0.1% | not timed | not timed | 13045.75 ± 1.9% | | 0.98 | 2.27 | 253.67 |
| imported/leipzig/math-symbols | 69 | 1983.43 ± 0.6% | not timed | not timed | 613.63 ± 0.1% | 36.40 ± 0.5% | not timed | not timed | 1983.31 ± 0.3% | | 1.00 | 3.23 | 54.49 |
| imported/leipzig/bounded-strings-ending-z | 0 | 560.45 ± 0.8% | not timed | not timed | 617.76 ± 0.0% | 22.61 ± 0.1% | not timed | not timed | 562.73 ± 0.8% | | 1.00 | 0.91 | 24.79 |
| imported/lh3lh3-reb/uri | 17549 | 911.90 ± 0.2% | not timed | not timed | 1066.93 ± 0.1% | 28.26 ± 2.2% | not timed | not timed | 912.78 ± 0.2% | | 1.00 | 0.85 | 32.27 |
| imported/lh3lh3-reb/email | 15057 | 1308.65 ± 0.2% | not timed | not timed | 1161.40 ± 0.1% | 30.82 ± 1.2% | not timed | not timed | 1309.31 ± 0.1% | | 1.00 | 1.13 | 42.46 |
| imported/lh3lh3-reb/date | 668 | 1092.92 ± 0.2% | not timed | not timed | 1034.13 ± 0.3% | 50.11 ± 3.7% | not timed | not timed | 1092.91 ± 0.1% | | 1.00 | 1.06 | 21.81 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 654.73 ± 0.1% | not timed | not timed | 422.15 ± 0.2% | 15.84 ± 1.4% | not timed | not timed | 654.28 ± 0.2% | | 1.00 | 1.55 | 41.34 |
| imported/mariomka/email | 92 | 23375.37 ± 1.4% | not timed | not timed | 29338.31 ± 1.4% | 32.85 ± 0.1% | not timed | not timed | 23419.06 ± 1.4% | | 1.00 | 0.80 | 711.68 |
| imported/mariomka/uri | 5301 | 5589.37 ± 0.7% | not timed | not timed | 6082.83 ± 0.1% | 32.74 ± 0.2% | not timed | not timed | 5618.36 ± 0.9% | | 0.99 | 0.92 | 170.70 |
| imported/mariomka/ip | 5 | 2581.05 ± 2.9% | not timed | not timed | 2962.73 ± 0.3% | 21.12 ± 0.2% | not timed | not timed | 2580.22 ± 3.3% | | 1.00 | 0.87 | 122.24 |
| imported/rsc/no-exponential | 0 | 598.52 ± 0.1% | not timed | not timed | 322.78 ± 0.2% | 23.85 ± 0.1% | not timed | not timed | 599.51 ± 0.1% | | 1.00 | 1.85 | 25.09 |
| imported/rsc/literal | 1 | 2396.22 ± 13.3% | not timed | not timed | 1628.80 ± 4.8% | 190.74 ± 16.6% | not timed | not timed | 2394.12 ± 12.9% | | 1.00 | 1.47 | 12.56 |
| imported/rsc/not-literal | 2 | 885.77 ± 2.3% | not timed | not timed | 725.58 ± 0.5% | 46.29 ± 9.1% | not timed | not timed | 886.47 ± 0.3% | | 1.00 | 1.22 | 19.14 |
| imported/rsc/match-class | 1 | 1745.94 ± 0.2% | not timed | not timed | 1574.54 ± 0.1% | 58.57 ± 7.0% | not timed | not timed | 1737.81 ± 2.6% | | 1.00 | 1.11 | 29.81 |
| imported/rsc/match-class-in-range | 1 | 1740.58 ± 11.6% | not timed | not timed | 2353.01 ± 5.7% | 59.89 ± 0.8% | not timed | not timed | 1739.90 ± 0.2% | | 1.00 | 0.74 | 29.06 |
| imported/rsc/match-class-unicode | 1 | 559.68 ± 1.8% | not timed | not timed | 510.59 ± 0.1% | 72.53 ± 7.9% | not timed | not timed | 558.54 ± 0.2% | | 1.00 | 1.10 | 7.72 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1442.53 ± 0.2% | not timed | not timed | 968.08 ± 0.2% | 227.88 ± 0.9% | not timed | not timed | 1439.00 ± 0.1% | | 1.00 | 1.49 | 6.33 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21611.39 ± 0.1% | not timed | not timed | 14330.58 ± 0.3% | 3428.70 ± 0.4% | not timed | not timed | 21620.24 ± 0.1% | | 1.00 | 1.51 | 6.30 |
| imported/rsc/anchored-literal-short-match | 4 | 721.84 ± 1.7% | not timed | not timed | 493.75 ± 0.2% | 81.97 ± 8.5% | not timed | not timed | 720.84 ± 0.1% | | 1.00 | 1.46 | 8.81 |
| imported/rsc/anchored-literal-long-match | 4 | 10808.88 ± 1.4% | not timed | not timed | 7417.42 ± 0.1% | 1289.82 ± 11.2% | not timed | not timed | 10813.85 ± 1.8% | | 1.00 | 1.46 | 8.38 |
| imported/rsc/one-pass-short | 17 | 416.67 ± 1.8% | not timed | not timed | 216.59 ± 0.1% | 29.83 ± 11.2% | not timed | not timed | 414.61 ± 1.9% | | 1.00 | 1.92 | 13.97 |
| imported/rsc/one-pass-short-not | 17 | 278.15 ± 1.8% | not timed | not timed | 226.95 ± 0.3% | 29.80 ± 10.4% | not timed | not timed | 280.00 ± 2.2% | | 0.99 | 1.23 | 9.33 |
| imported/rsc/one-pass-long-prefix | 26 | 379.60 ± 7.8% | not timed | not timed | 283.44 ± 0.1% | 96.93 ± 14.9% | not timed | not timed | 385.86 ± 1.6% | | 0.98 | 1.34 | 3.92 |
| imported/rsc/one-pass-long-prefix-not | 26 | 382.90 ± 2.2% | not timed | not timed | 281.64 ± 0.3% | 66.39 ± 21.9% | not timed | not timed | 385.76 ± 2.2% | | 0.99 | 1.36 | 5.77 |
| imported/rsc/long-needle1 | 31 | 21876.32 ± 0.1% | not timed | not timed | 20128.70 ± 0.1% | 3.77 ± 0.2% | not timed | not timed | 21881.51 ± 0.2% | | 1.00 | 1.09 | 5808.74 |
| imported/rsc/long-needle2 | 31 | 22110.79 ± 0.4% | not timed | not timed | 215.99 ± 0.2% | 3.78 ± 0.1% | not timed | not timed | 22088.59 ± 0.1% | | 1.00 | 102.37 | 5851.76 |
| imported/rsc/easy0-32 | 26 | 1379.45 ± 1.8% | not timed | not timed | 1595.05 ± 2.1% | 148.55 ± 19.9% | not timed | not timed | 1381.07 ± 0.2% | | 1.00 | 0.86 | 9.29 |
| imported/rsc/easy0-1k | 26 | 12850.88 ± 7.1% | not timed | not timed | 12656.80 ± 1.6% | 2309.94 ± 10.7% | not timed | not timed | 12859.07 ± 1.8% | | 1.00 | 1.02 | 5.56 |
| imported/rsc/easy0-32k | 26 | 22620.96 ± 1.4% | not timed | not timed | 20299.02 ± 0.1% | 18892.16 ± 26.2% | not timed | not timed | 22700.64 ± 0.1% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 20872.97 ± 3.6% | not timed | not timed | 19182.10 ± 2.8% | 35458.42 ± 10.2% | not timed | not timed | 21029.80 ± 4.5% | | 0.99 | 1.09 | 0.59 |
| imported/rsc/easy1-32 | 19 | 797.71 ± 8.9% | not timed | not timed | 642.46 ± 0.5% | 138.66 ± 14.2% | not timed | not timed | 801.74 ± 2.3% | | 0.99 | 1.24 | 5.75 |
| imported/rsc/easy1-1k | 19 | 16432.15 ± 2.6% | not timed | not timed | 13098.97 ± 0.4% | 2479.40 ± 15.6% | not timed | not timed | 16448.89 ± 1.8% | | 1.00 | 1.25 | 6.63 |
| imported/rsc/easy1-32k | 19 | 513059.79 ± 2.4% | not timed | not timed | 410795.30 ± 0.2% | 20565.02 ± 29.6% | not timed | not timed | 515712.15 ± 0.1% | | 0.99 | 1.25 | 24.95 |
| imported/rsc/easy1-1mb | 19 | 16507220.93 ± 0.4% | not timed | not timed | 12990410.76 ± 0.0% | 36836.98 ± 3.0% | not timed | not timed | 16537674.66 ± 0.2% | | 1.00 | 1.27 | 448.12 |
| imported/rsc/medium-32 | 27 | 780.81 ± 3.5% | not timed | not timed | 647.61 ± 0.2% | 69.89 ± 7.0% | not timed | not timed | 770.34 ± 0.8% | | 1.01 | 1.21 | 11.17 |
| imported/rsc/medium-1k | 27 | 13907.85 ± 0.2% | not timed | not timed | 11246.05 ± 0.1% | 72.22 ± 0.1% | not timed | not timed | 13793.66 ± 0.3% | | 1.01 | 1.24 | 192.57 |
| imported/rsc/medium-32k | 27 | 432770.25 ± 0.2% | not timed | not timed | 354137.61 ± 0.1% | 48.45 ± 0.1% | not timed | not timed | 427022.91 ± 0.9% | | 1.01 | 1.22 | 8932.43 |
| imported/rsc/medium-1mb | 27 | 13828230.01 ± 0.2% | not timed | not timed | 11410846.77 ± 0.7% | 48.54 ± 0.3% | not timed | not timed | 13637635.00 ± 0.6% | | 1.01 | 1.21 | 284872.83 |
| imported/rsc/hard-32 | 58 | 425.07 ± 1.8% | not timed | not timed | 370.25 ± 0.1% | 49.81 ± 7.3% | not timed | not timed | 424.67 ± 0.1% | | 1.00 | 1.15 | 8.53 |
| imported/rsc/hard-1k | 27 | 13575.36 ± 0.1% | not timed | not timed | 11610.42 ± 0.2% | 40.70 ± 0.1% | not timed | not timed | 13531.19 ± 0.1% | | 1.00 | 1.17 | 333.59 |
| imported/rsc/hard-32k | 27 | 423904.63 ± 0.2% | not timed | not timed | 360999.15 ± 0.3% | 29.40 ± 0.1% | not timed | not timed | 422321.95 ± 0.3% | | 1.00 | 1.17 | 14419.97 |
| imported/rsc/hard-1mb | 51 | 8463911.14 ± 0.4% | not timed | not timed | 7294294.05 ± 0.3% | 29.43 ± 0.0% | not timed | not timed | 8434985.85 ± 0.2% | | 1.00 | 1.16 | 287583.10 |
| imported/rsc/reallyhard0-32 | 58 | 269.46 ± 10.6% | not timed | not timed | 223.71 ± 0.1% | 49.78 ± 0.7% | not timed | not timed | 269.56 ± 0.1% | | 1.00 | 1.20 | 5.41 |
| imported/rsc/reallyhard0-1k | 27 | 592.85 ± 0.1% | not timed | not timed | 582.62 ± 0.1% | 40.92 ± 0.1% | not timed | not timed | 589.30 ± 0.1% | | 1.01 | 1.02 | 14.49 |
| imported/rsc/reallyhard0-32k | 27 | 609.70 ± 0.2% | not timed | not timed | 617.83 ± 0.1% | 29.40 ± 0.2% | not timed | not timed | 606.49 ± 0.2% | | 1.01 | 0.99 | 20.74 |
| imported/rsc/reallyhard0-1mb | 51 | 565.25 ± 0.7% | not timed | not timed | 613.19 ± 0.2% | 29.42 ± 0.1% | not timed | not timed | 552.74 ± 1.7% | | 1.02 | 0.92 | 19.21 |
| imported/rsc/reallyreallyhard0-32 | 47 | 294.86 ± 1.9% | not timed | not timed | 196.35 ± 0.5% | 60.45 ± 12.5% | not timed | not timed | 291.93 ± 1.8% | | 1.01 | 1.50 | 4.88 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6938.27 ± 0.1% | not timed | not timed | 5930.41 ± 0.1% | 34.05 ± 4.3% | not timed | not timed | 6946.83 ± 0.1% | | 1.00 | 1.17 | 203.76 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21767.08 ± 0.0% | not timed | not timed | 19225.14 ± 0.1% | 24.71 ± 1.8% | not timed | not timed | 21786.46 ± 0.0% | | 1.00 | 1.13 | 881.00 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21355.04 ± 1.5% | not timed | not timed | 19677.25 ± 0.9% | 24.64 ± 1.2% | not timed | not timed | 21372.86 ± 1.0% | | 1.00 | 1.09 | 866.67 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 287.63 ± 1.8% | not timed | not timed | 212.85 ± 0.3% | 60.33 ± 11.4% | not timed | not timed | 286.97 ± 1.7% | | 1.00 | 1.35 | 4.77 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5904.52 ± 0.1% | not timed | not timed | 6160.16 ± 0.4% | 34.31 ± 0.6% | not timed | not timed | 5898.15 ± 0.1% | | 1.00 | 0.96 | 172.09 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21036.28 ± 0.1% | not timed | not timed | 19282.24 ± 0.1% | 24.79 ± 4.1% | not timed | not timed | 21059.09 ± 0.4% | | 1.00 | 1.09 | 848.44 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21061.83 ± 0.9% | not timed | not timed | 19579.05 ± 0.7% | 24.02 ± 0.2% | not timed | not timed | 21014.32 ± 1.8% | | 1.00 | 1.08 | 876.87 |
| imported/sherlock/name-sherlock | 776 | 19453.38 ± 6.5% | not timed | not timed | 18366.24 ± 0.8% | 9895.37 ± 13.7% | not timed | not timed | 19509.07 ± 2.5% | | 1.00 | 1.06 | 1.97 |
| imported/sherlock/name-holmes | 2766 | 14562.05 ± 1.3% | not timed | not timed | 15492.70 ± 0.3% | 3214.60 ± 11.5% | not timed | not timed | 14696.43 ± 1.5% | | 0.99 | 0.94 | 4.53 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19473.06 ± 1.4% | not timed | not timed | 18361.46 ± 0.6% | 7971.79 ± 48.9% | not timed | not timed | 19406.47 ± 2.3% | | 1.00 | 1.06 | 2.44 |
| imported/sherlock/name-sherlock-casei | 816 | 15291.06 ± 0.6% | not timed | not timed | 4009.23 ± 0.0% | 32.56 ± 0.6% | not timed | not timed | 15283.54 ± 0.4% | | 1.00 | 3.81 | 469.64 |
| imported/sherlock/name-holmes-casei | 2802 | 9148.72 ± 6.6% | not timed | not timed | 3307.73 ± 0.1% | 37.58 ± 0.8% | not timed | not timed | 9157.50 ± 3.7% | | 1.00 | 2.77 | 243.44 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12211.35 ± 1.0% | not timed | not timed | 3944.17 ± 0.1% | 32.52 ± 0.4% | not timed | not timed | 12221.01 ± 0.3% | | 1.00 | 3.10 | 375.45 |
| imported/sherlock/name-whitespace | 1461 | 15068.69 ± 2.2% | not timed | not timed | 14193.15 ± 0.2% | 7326.12 ± 22.9% | not timed | not timed | 15115.50 ± 1.9% | | 1.00 | 1.06 | 2.06 |
| imported/sherlock/name-alt1 | 1142 | 11584.48 ± 1.0% | not timed | not timed | 15981.97 ± 0.4% | 4135.40 ± 19.1% | not timed | not timed | 11576.97 ± 2.5% | | 1.00 | 0.72 | 2.80 |
| imported/sherlock/name-alt2 | 3542 | 8835.22 ± 0.4% | not timed | not timed | 3829.46 ± 0.2% | 31.39 ± 0.0% | not timed | not timed | 8827.13 ± 0.3% | | 1.00 | 2.31 | 281.49 |
| imported/sherlock/name-alt3 | 4507 | 5515.12 ± 0.6% | not timed | not timed | 3628.04 ± 0.2% | 9.96 ± 0.2% | not timed | not timed | 5534.13 ± 0.3% | | 1.00 | 1.52 | 553.67 |
| imported/sherlock/name-alt3-casei | 4593 | 1520.57 ± 2.1% | not timed | not timed | 285.67 ± 0.3% | 6.48 ± 0.1% | not timed | not timed | 1524.13 ± 0.7% | | 1.00 | 5.32 | 234.75 |
| imported/sherlock/name-alt4 | 3686 | 6395.45 ± 0.2% | not timed | not timed | 3793.32 ± 0.1% | 31.31 ± 0.4% | not timed | not timed | 6402.84 ± 0.2% | | 1.00 | 1.69 | 204.24 |
| imported/sherlock/name-alt4-casei | 4254 | 2795.25 ± 1.9% | not timed | not timed | 2579.33 ± 0.2% | 19.89 ± 0.1% | not timed | not timed | 2797.51 ± 1.2% | | 1.00 | 1.08 | 140.56 |
| imported/sherlock/name-alt5 | 4028 | 6360.40 ± 0.4% | not timed | not timed | 3746.78 ± 0.1% | 21.78 ± 0.1% | not timed | not timed | 6361.30 ± 0.3% | | 1.00 | 1.70 | 292.02 |
| imported/sherlock/name-alt5-casei | 4104 | 3452.70 ± 1.9% | not timed | not timed | 2229.04 ± 0.1% | 14.39 ± 0.1% | not timed | not timed | 3459.12 ± 1.4% | | 1.00 | 1.55 | 239.95 |
| imported/sherlock/no-match-uncommon | 0 | 21458.44 ± 0.3% | not timed | not timed | 19471.28 ± 0.4% | 34988.84 ± 0.3% | not timed | not timed | 21429.78 ± 0.6% | | 1.00 | 1.10 | 0.61 |
| imported/sherlock/no-match-common | 0 | 19450.09 ± 0.3% | not timed | not timed | 19408.83 ± 0.3% | 1279.35 ± 1.7% | not timed | not timed | 19449.52 ± 0.4% | | 1.00 | 1.00 | 15.20 |
| imported/sherlock/no-match-really-common | 0 | 15139.60 ± 0.3% | not timed | not timed | 18540.42 ± 0.3% | 1280.15 ± 1.3% | not timed | not timed | 15134.98 ± 0.4% | | 1.00 | 0.82 | 11.83 |
| imported/sherlock/the-lower | 21654 | 2206.27 ± 0.7% | not timed | not timed | 2332.96 ± 0.3% | 239.92 ± 16.1% | not timed | not timed | 2224.59 ± 1.3% | | 0.99 | 0.95 | 9.20 |
| imported/sherlock/the-upper | 2223 | 12013.52 ± 2.0% | not timed | not timed | 13509.88 ± 0.7% | 2676.14 ± 1.3% | not timed | not timed | 12198.27 ± 2.0% | | 0.98 | 0.89 | 4.49 |
| imported/sherlock/the-casei | 23961 | 1915.64 ± 1.1% | not timed | not timed | 1317.80 ± 0.2% | 34.81 ± 23.9% | not timed | not timed | 1919.14 ± 0.2% | | 1.00 | 1.45 | 55.03 |
| imported/sherlock/everything-greedy | 581881 | 279.62 ± 0.1% | not timed | not timed | 165.12 ± 0.1% | 28.72 ± 32.8% | not timed | not timed | 279.73 ± 0.6% | | 1.00 | 1.69 | 9.74 |
| imported/sherlock/everything-greedy-nl | 594933 | 493.40 ± 0.4% | not timed | not timed | 213.37 ± 0.2% | 32.95 ± 0.2% | not timed | not timed | 491.78 ± 0.1% | | 1.00 | 2.31 | 14.97 |
| imported/sherlock/letters | 447175 | 60.96 ± 1.2% | not timed | not timed | 33.21 ± 0.2% | 6.59 ± 17.5% | not timed | not timed | 60.86 ± 0.4% | | 1.00 | 1.84 | 9.26 |
| imported/sherlock/letters-upper | 14180 | 446.79 ± 1.2% | not timed | not timed | 369.29 ± 0.1% | 29.54 ± 22.9% | not timed | not timed | 450.90 ± 0.1% | | 0.99 | 1.21 | 15.12 |
| imported/sherlock/letters-lower | 432995 | 61.88 ± 1.1% | not timed | not timed | 33.68 ± 0.1% | 5.32 ± 42.5% | not timed | not timed | 62.16 ± 1.6% | | 1.00 | 1.84 | 11.64 |
| imported/sherlock/words | 447639 | 110.22 ± 1.9% | not timed | not timed | 83.06 ± 0.3% | 13.70 ± 5.8% | not timed | not timed | 109.94 ± 1.1% | | 1.00 | 1.33 | 8.05 |
| imported/sherlock/before-holmes | 4073 | 10300.76 ± 0.3% | not timed | not timed | 8437.21 ± 0.2% | 23.97 ± 1.4% | not timed | not timed | 10306.78 ± 0.6% | | 1.00 | 1.22 | 429.73 |
| imported/sherlock/before-after-holmes | 2593 | 9739.09 ± 0.8% | not timed | not timed | 9510.83 ± 0.3% | 23.96 ± 1.9% | not timed | not timed | 9746.16 ± 0.7% | | 1.00 | 1.02 | 406.51 |
| imported/sherlock/holmes-cochar-watson | 150 | 5216.62 ± 0.1% | not timed | not timed | 3421.06 ± 0.1% | 31.03 ± 0.3% | not timed | not timed | 5230.52 ± 0.2% | | 1.00 | 1.52 | 168.12 |
| imported/sherlock/holmes-coword-watson | 14309 | 1265.09 ± 0.7% | not timed | not timed | 1122.26 ± 0.1% | 6.79 ± 0.4% | not timed | not timed | 1263.10 ± 1.6% | | 1.00 | 1.13 | 186.24 |
| imported/sherlock/quotes | 14437 | 1465.46 ± 0.3% | not timed | not timed | 1755.48 ± 1.1% | 35.01 ± 0.4% | not timed | not timed | 1469.17 ± 0.3% | | 1.00 | 0.83 | 41.86 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17153.03 ± 0.3% | not timed | not timed | 15813.77 ± 0.1% | 36.73 ± 0.2% | not timed | not timed | 17182.18 ± 0.2% | | 1.00 | 1.08 | 467.04 |
| imported/sherlock/word-ending-n | 35297 | 478.02 ± 1.1% | not timed | not timed | 410.04 ± 0.2% | 23.52 ± 20.6% | not timed | not timed | 477.41 ± 0.2% | | 1.00 | 1.17 | 20.33 |
| imported/sherlock/repeated-class-negation | 2130 | 12241.00 ± 1.1% | not timed | not timed | 10920.06 ± 0.5% | 11.58 ± 0.3% | not timed | not timed | 12235.36 ± 0.3% | | 1.00 | 1.12 | 1057.06 |
| imported/sherlock/ing-suffix | 20547 | 562.14 ± 0.2% | not timed | not timed | 517.13 ± 0.4% | 28.86 ± 0.1% | not timed | not timed | 562.81 ± 0.2% | | 1.00 | 1.09 | 19.48 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1659.04 ± 0.2% | not timed | not timed | 2103.58 ± 0.1% | 20.57 ± 0.1% | not timed | not timed | 1661.56 ± 0.4% | | 1.00 | 0.79 | 80.67 |
| opt/accelerate/whole-line | 239963 | 456.90 ± 0.1% | not timed | not timed | 373.30 ± 0.5% | 92.53 ± 13.8% | not timed | not timed | 457.84 ± 0.4% | | 1.00 | 1.22 | 4.94 |
| opt/accelerate/non-dna | 16745 | 420.30 ± 0.8% | not timed | not timed | 400.54 ± 0.1% | 29.45 ± 17.7% | not timed | not timed | 421.99 ± 0.5% | | 1.00 | 1.05 | 14.27 |
| opt/backtrack/words-english | 40536 | 129.87 ± 1.7% | not timed | not timed | 94.33 ± 0.2% | 19.88 ± 7.3% | not timed | not timed | 130.06 ± 2.1% | | 1.00 | 1.38 | 6.53 |
| opt/fixed-length/too-small-ascii | 0 | 1340.16 ± 0.7% | not timed | not timed | 709.49 ± 0.6% | 79.87 ± 1.3% | not timed | not timed | 1338.31 ± 0.6% | | 1.00 | 1.89 | 16.78 |
| opt/fixed-length/too-big-ascii | 0 | 10620.71 ± 0.2% | not timed | not timed | 5704.08 ± 1.0% | 121.59 ± 4.2% | not timed | not timed | 10602.25 ± 0.7% | | 1.00 | 1.86 | 87.35 |
| opt/fixed-length/go33484-1 | 0 | 2043562.68 ± 0.7% | not timed | not timed | 1108342.50 ± 0.6% | 61586.81 ± 0.9% | not timed | not timed | 2023233.57 ± 0.7% | | 1.01 | 1.84 | 33.18 |
| opt/fixed-length/go33484-2 | 0 | 2044739.40 ± 0.8% | not timed | not timed | 1105337.61 ± 0.8% | 32584.66 ± 2.0% | not timed | not timed | 2022303.28 ± 1.0% | | 1.01 | 1.85 | 62.75 |
| opt/fixed-length/go33484-3 | 0 | 204410.86 ± 2.1% | not timed | not timed | 111008.21 ± 0.7% | 763.75 ± 0.6% | not timed | not timed | 201964.33 ± 0.9% | | 1.01 | 1.84 | 267.64 |
| opt/literal-alt/one-pattern | 1 | 561.49 ± 12.3% | not timed | not timed | 543.67 ± 0.2% | 0.40 ± 0.9% | not timed | not timed | 563.34 ± 1.7% | | 1.00 | 1.03 | 1412.13 |
| opt/onepass/fn-predicate | 916 | 378.54 ± 0.5% | not timed | not timed | 335.52 ± 0.3% | 198.64 ± 13.6% | not timed | not timed | 359.06 ± 0.7% | | 1.05 | 1.13 | 1.91 |
| opt/onepass/first-three-words-english | 35128 | 180.00 ± 9.1% | not timed | not timed | 201.51 ± 0.1% | 80.46 ± 15.8% | not timed | not timed | 183.68 ± 2.0% | | 0.98 | 0.89 | 2.24 |
| opt/prefilter/literal-english | 1 | 18999.26 ± 0.9% | not timed | not timed | 19043.40 ± 0.8% | 17250.95 ± 0.6% | not timed | not timed | 18998.25 ± 0.7% | | 1.00 | 1.00 | 1.10 |
| opt/prefilter/literal-casei-english | 1 | 13384.32 ± 0.2% | not timed | not timed | 4317.90 ± 0.2% | 32.62 ± 0.4% | not timed | not timed | 13390.87 ± 0.3% | | 1.00 | 3.10 | 410.28 |
| opt/prefilter/literal-russian | 1 | 20992.16 ± 0.8% | not timed | not timed | 19643.91 ± 0.3% | 3327.11 ± 0.2% | not timed | not timed | 21063.53 ± 0.4% | | 1.00 | 1.07 | 6.31 |
| opt/prefilter/literal-casei-russian | 1 | 8556.61 ± 0.4% | not timed | not timed | 3892.88 ± 0.1% | 31.71 ± 0.5% | not timed | not timed | 8550.84 ± 0.2% | | 1.00 | 2.20 | 269.83 |
| opt/prefilter/rust-functions | 948 | 6802.13 ± 0.2% | not timed | not timed | 8951.91 ± 0.4% | 1873.85 ± 0.5% | not timed | not timed | 6806.23 ± 0.3% | | 1.00 | 0.76 | 3.63 |
| opt/reverse-anchored/word-end | 1 | 29322409.93 ± 0.1% | not timed | not timed | 21623529.92 ± 0.4% | 49.83 ± 0.2% | not timed | not timed | 29308918.99 ± 0.1% | | 1.00 | 1.36 | 588450.78 |
| opt/reverse-inner/holmes | 2593 | 9745.04 ± 0.4% | not timed | not timed | 9473.19 ± 0.4% | 23.87 ± 1.5% | not timed | not timed | 9743.10 ± 0.5% | | 1.00 | 1.03 | 408.34 |
| opt/reverse-inner/email | 47 | 35603.45 ± 2.4% | not timed | not timed | 44779.36 ± 0.5% | 32.41 ± 0.2% | not timed | not timed | 36067.97 ± 2.0% | | 0.99 | 0.80 | 1098.70 |
| opt/reverse-inner/factored-prefix | 3542 | 600.31 ± 0.1% | not timed | not timed | 596.26 ± 0.1% | 12.00 ± 0.2% | not timed | not timed | 601.08 ± 0.2% | | 1.00 | 1.01 | 50.02 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20882.20 ± 0.1% | not timed | not timed | 616.55 ± 0.7% | 75.13 ± 0.2% | not timed | not timed | 20589.35 ± 0.4% | | 1.01 | 33.87 | 277.96 |
| opt/reverse-inner/no-quadratic-forward | 0 | 666.89 ± 4.2% | not timed | not timed | 287.80 ± 0.2% | 24.87 ± 0.1% | not timed | not timed | 660.50 ± 4.1% | | 1.01 | 2.32 | 26.82 |
| opt/reverse-suffix/holmes | 4073 | 10286.84 ± 0.5% | not timed | not timed | 8458.73 ± 0.2% | 24.00 ± 0.7% | not timed | not timed | 10305.23 ± 0.1% | | 1.00 | 1.22 | 428.55 |
| opt/reverse-suffix/no-quadratic | 0 | 20544.04 ± 0.2% | not timed | not timed | 614.10 ± 0.2% | 75.23 ± 0.1% | not timed | not timed | 20800.50 ± 0.2% | | 0.99 | 33.45 | 273.08 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.64 ± 2.4% | not timed | not timed | 130.20 ± 0.4% | 13.06 ± 16.6% | not timed | not timed | 159.57 ± 3.4% | | 1.00 | 1.23 | 12.22 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 159.07 ± 4.1% | not timed | not timed | 129.61 ± 0.1% | 12.96 ± 13.9% | not timed | not timed | 160.10 ± 3.1% | | 0.99 | 1.23 | 12.27 |
| reported/i1095-word-repetition/unicode-search | 512 | 208.10 ± 26.5% | not timed | not timed | 0.55 ± 0.2% | 112.78 ± 0.1% | not timed | not timed | 203.86 ± 23.7% | | 1.02 | 376.13 | 1.85 |
| reported/i1095-word-repetition/ascii-search | 256 | 322.77 ± 0.4% | not timed | not timed | 293.63 ± 0.2% | 103.52 ± 0.4% | not timed | not timed | 322.96 ± 0.7% | | 1.00 | 1.10 | 3.12 |
| reported/i13-subset-regex/original-ascii | 4094 | 10189.45 ± 0.8% | not timed | not timed | 4526.44 ± 0.5% | 11.51 ± 0.1% | not timed | not timed | 10242.74 ± 0.9% | | 0.99 | 2.25 | 885.60 |
| reported/i13-subset-regex/original-unicode | 4094 | 10188.25 ± 4.4% | not timed | not timed | 250.21 ± 3.2% | 11.51 ± 1.7% | not timed | not timed | 10187.98 ± 0.8% | | 1.00 | 40.72 | 885.12 |
| reported/i13-subset-regex/big-ascii | 1955 | 9695.80 ± 2.3% | not timed | not timed | 67.99 ± 3.7% | 9.85 ± 0.1% | not timed | not timed | 9679.63 ± 2.7% | | 1.00 | 142.60 | 983.95 |
| reported/i13-subset-regex/big-unicode | 1955 | 9653.57 ± 2.2% | not timed | not timed | 12.30 ± 54.9% | 9.85 ± 0.2% | not timed | not timed | 9704.57 ± 2.5% | | 0.99 | 784.72 | 980.02 |
| reported/i13-subset-regex/huge-ascii | 55 | 9214.95 ± 2.3% | not timed | not timed | 11.02 ± 0.1% | 8.75 ± 0.2% | not timed | not timed | 9218.10 ± 2.4% | | 1.00 | 836.17 | 1052.91 |
| reported/i13-subset-regex/huge-unicode | 55 | 9177.25 ± 2.3% | not timed | not timed | 10.91 ± 0.3% | 8.74 ± 0.3% | not timed | not timed | 9222.08 ± 2.3% | | 1.00 | 841.10 | 1050.34 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.0% | not timed | not timed | 11.02 ± 0.1% | 8.76 ± 1.4% | not timed | not timed | 5.84 ± 0.0% | | 1.01 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.87 ± 0.1% | not timed | not timed | 10.98 ± 0.4% | 8.75 ± 0.2% | not timed | not timed | 5.86 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 488.04 ± 0.2% | not timed | not timed | 104.49 ± 0.2% | 6.53 ± 0.2% | not timed | not timed | 488.31 ± 0.2% | | 1.00 | 4.67 | 74.79 |
| reported/i787-keywords/opt-ascii | 5674 | 488.20 ± 0.4% | not timed | not timed | 275.03 ± 0.3% | 10.14 ± 0.2% | not timed | not timed | 487.97 ± 0.2% | | 1.00 | 1.78 | 48.16 |
| slow/quadratic-regex-1x | 100 | 7.19 ± 0.3% | not timed | not timed | 4.98 ± 0.3% | 0.05 ± 0.3% | not timed | not timed | 7.19 ± 0.3% | | 1.00 | 1.44 | 145.93 |
| slow/quadratic-regex-2x | 199 | 3.45 ± 0.2% | not timed | not timed | 2.75 ± 0.2% | 0.01 ± 0.2% | not timed | not timed | 3.44 ± 0.4% | | 1.00 | 1.26 | 270.84 |
| slow/quadratic-haystack-1x | 100 | 22.72 ± 6.9% | not timed | not timed | 10.05 ± 0.1% | 1.01 ± 14.4% | not timed | not timed | 22.72 ± 2.4% | | 1.00 | 2.26 | 22.42 |
| slow/quadratic-haystack-2x | 200 | 20.13 ± 0.7% | not timed | not timed | 5.55 ± 0.1% | 0.55 ± 1.0% | not timed | not timed | 20.12 ± 7.3% | | 1.00 | 3.63 | 36.85 |
| unicode/codepoints/any-one | 1112064 | 289.56 ± 0.8% | not timed | not timed | 174.65 ± 0.7% | 18.48 ± 2.6% | not timed | not timed | 289.74 ± 0.6% | | 1.00 | 1.66 | 15.66 |
| unicode/codepoints/any-all | 4382592 | 287.84 ± 0.5% | not timed | not timed | 246.67 ± 0.3% | 117.28 ± 0.1% | not timed | not timed | 288.20 ± 0.2% | | 1.00 | 1.17 | 2.45 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.72 ± 0.5% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 602.88 ± 0.6% | not timed | not timed | 616.32 ± 0.3% | 134.85 ± 0.6% | not timed | not timed | 604.15 ± 0.8% | | 1.00 | 0.98 | 4.47 |
| unicode/overlapping-words/ascii | 6156 | 44.96 ± 0.2% | not timed | not timed | 38.77 ± 0.1% | 3.96 ± 1.0% | not timed | not timed | 44.89 ± 0.3% | | 1.00 | 1.16 | 11.36 |
| unicode/overlapping-words/english | 6156 | 16.36 ± 0.2% | not timed | not timed | 4.46 ± 0.3% | 2.35 ± 0.3% | not timed | not timed | 14.83 ± 0.1% | | 1.10 | 3.67 | 6.95 |
| unicode/overlapping-words/russian | 5710 | 7.98 ± 8.2% | not timed | not timed | 3.87 ± 0.1% | 6.22 ± 9.7% | not timed | not timed | 6.65 ± 0.3% | | 1.20 | 2.06 | 1.28 |
| unicode/word/boundary-any-english | 450561 | 126.01 ± 7.8% | not timed | not timed | 83.02 ± 0.2% | 11.88 ± 22.9% | not timed | not timed | 126.12 ± 0.6% | | 1.00 | 1.52 | 10.61 |
| unicode/word/boundary-long-english | 3466 | 614.36 ± 0.1% | not timed | not timed | 606.54 ± 0.2% | 31.88 ± 0.4% | not timed | not timed | 615.14 ± 0.2% | | 1.00 | 1.01 | 19.27 |
| unicode/word/around-holmes-english | 27 | 17628.82 ± 0.4% | not timed | not timed | 19067.60 ± 0.4% | 22.32 ± 0.5% | not timed | not timed | 17628.33 ± 0.3% | | 1.00 | 0.92 | 789.86 |
| wild/bibleref/long | 874 | 568.89 ± 0.2% | not timed | not timed | 583.43 ± 0.2% | 6.54 ± 0.2% | not timed | not timed | 567.69 ± 0.4% | | 1.00 | 0.98 | 86.96 |
| wild/bibleref/short | 30 | 28.82 ± 3.0% | not timed | not timed | 30.60 ± 0.6% | 14.51 ± 12.6% | not timed | not timed | 28.87 ± 8.8% | | 1.00 | 0.94 | 1.99 |
| wild/bibleref/line | 874 | 393.95 ± 1.9% | not timed | not timed | 211.19 ± 0.2% | 9.23 ± 11.6% | not timed | not timed | 393.07 ± 0.1% | | 1.00 | 1.87 | 42.69 |
| wild/caddy/caddy | 6 | 413.78 ± 2.5% | not timed | not timed | 247.02 ± 0.3% | 68.88 ± 14.9% | not timed | not timed | 414.85 ± 0.2% | | 1.00 | 1.68 | 6.01 |
| wild/dot-star-capture/rust-src-tools | 6 | 1042.40 ± 0.3% | not timed | not timed | 345.44 ± 0.6% | 13.50 ± 0.2% | not timed | not timed | 1043.06 ± 0.4% | | 1.00 | 3.02 | 77.20 |
| wild/ruff/noqa | 84 | 440.46 ± 0.0% | not timed | not timed | 461.90 ± 0.1% | 19.55 ± 2.1% | not timed | not timed | 440.70 ± 0.1% | | 1.00 | 0.95 | 22.53 |
| wild/ruff/unnecessary-coding-comment | 16 | 972.98 ± 0.5% | not timed | not timed | 703.13 ± 0.1% | 136.12 ± 10.8% | not timed | not timed | 973.21 ± 0.5% | | 1.00 | 1.38 | 7.15 |
| wild/ruff/string-quote-prefix | 2972 | 1416.65 ± 0.6% | not timed | not timed | 403.55 ± 0.2% | 316.51 ± 25.3% | not timed | not timed | 1417.39 ± 0.8% | | 1.00 | 3.51 | 4.48 |
| wild/ruff/space-around-operator | 1224378 | 221.93 ± 1.9% | not timed | not timed | 186.25 ± 0.1% | 18.26 ± 1.6% | not timed | not timed | 222.12 ± 1.4% | | 1.00 | 1.19 | 12.15 |
| wild/ruff/shebang | 282 | 1022.79 ± 0.5% | not timed | not timed | 329.51 ± 0.1% | 121.05 ± 9.8% | not timed | not timed | 1021.26 ± 0.6% | | 1.00 | 3.10 | 8.45 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13571.24 ± 0.3% | not timed | not timed | 13824.50 ± 0.5% | 6878.82 ± 1.0% | not timed | not timed | 13572.98 ± 0.3% | | 1.00 | 0.98 | 1.97 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12905.40 ± 0.1% | not timed | not timed | 13398.12 ± 0.3% | 6376.47 ± 0.5% | not timed | not timed | 12883.17 ± 0.2% | | 1.00 | 0.96 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12745.66 ± 0.4% | not timed | not timed | 13622.86 ± 0.4% | 6623.50 ± 36.5% | not timed | not timed | 12731.98 ± 4.4% | | 1.00 | 0.94 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9753.07 ± 0.5% | not timed | not timed | 13553.91 ± 0.1% | 6777.43 ± 0.6% | not timed | not timed | 9740.69 ± 0.2% | | 1.00 | 0.72 | 1.44 |
| wild/url/search | 234965 | 467.78 ± 0.6% | not timed | not timed | 65.46 ± 0.2% | 2.22 ± 0.5% | not timed | not timed | 468.56 ± 0.7% | | 1.00 | 7.15 | 210.41 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 51.7% | not timed | not timed | 0.01 ± 0.7% | 0.01 ± 28.4% | not timed | not timed | 0.03 ± 1.4% | | 0.99 | 3.05 | 4.07 |
| dictionary/compile/english-15 | 1 | 0.35 ± 20.1% | not timed | not timed | 0.07 ± 0.5% | 0.10 ± 14.5% | not timed | not timed | 0.35 ± 3.0% | | 1.00 | 5.01 | 3.43 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.22 ± 4.0% | not timed | not timed | 0.02 ± 0.7% | 34.99 ± 7.2% | not timed | not timed | 0.23 ± 15.5% | | 0.99 | 11.65 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.11 ± 16.4% | not timed | not timed | 11.63 ± 0.2% | 62.13 ± 23.8% | not timed | not timed | 46.17 ± 2.3% | | 1.00 | 3.96 | 0.74 |
| reported/i787-keywords/compile | 1 | 35.09 ± 17.2% | not timed | not timed | 2.13 ± 1.2% | 16.60 ± 23.7% | not timed | not timed | 35.74 ± 1.0% | | 0.98 | 16.49 | 2.11 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 340.47 ± 1.4% | not timed | not timed | 121.27 ± 0.2% | 563.34 ± 8.1% | not timed | not timed | 344.17 ± 1.6% | | 0.99 | 2.81 | 0.60 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.93 ± 1.7% | not timed | not timed | 4.12 ± 0.4% | 41.81 ± 4.8% | not timed | not timed | 46.16 ± 1.6% | | 1.00 | 11.14 | 1.10 |
| unicode/compile/one-letter | 53 | 6.53 ± 11.4% | not timed | not timed | 4.51 ± 0.6% | 64.45 ± 6.0% | not timed | not timed | 6.60 ± 13.3% | | 0.99 | 1.45 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.00 ± 11.0% | not timed | not timed | 0.10 ± 0.6% | 63.15 ± 10.0% | not timed | not timed | 1.04 ± 2.8% | | 0.96 | 10.06 | 0.0158 |
| unicode/compile/fifty-letters-ascii | 1 | 214.68 ± 9.7% | not timed | not timed | 52.94 ± 0.3% | 199.62 ± 13.6% | not timed | not timed | 216.85 ± 13.5% | | 0.99 | 4.06 | 1.08 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 334.51 ± 15.8% | not timed | not timed | 47.11 ± 0.3% | 707.63 ± 18.8% | not timed | not timed | 336.88 ± 16.4% | | 0.99 | 7.10 | 0.47 |
| unicode/compile/match-every-line-ascii | 4 | 568.96 ± 18.6% | not timed | not timed | 144.36 ± 0.4% | 663.05 ± 17.7% | not timed | not timed | 574.18 ± 17.1% | | 0.99 | 3.94 | 0.86 |
| unicode/compile/negated-class-matches-codepoint | 1 | 282.43 ± 3.6% | not timed | not timed | 51.30 ± 0.6% | 1273.18 ± 6.6% | not timed | not timed | 290.40 ± 4.9% | | 0.97 | 5.51 | 0.22 |
| wild/bibleref/compile | 3 | 5.66 ± 4.4% | not timed | not timed | 1.93 ± 0.5% | 30.85 ± 17.5% | not timed | not timed | 5.82 ± 21.8% | | 0.97 | 2.93 | 0.18 |
| wild/url/compile | 1 | 0.55 ± 14.5% | not timed | not timed | 0.14 ± 0.6% | 0.46 ± 29.6% | not timed | not timed | 0.56 ± 22.5% | | 0.99 | 3.82 | 1.19 |

