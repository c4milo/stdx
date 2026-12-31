# bench-regex

| Field | Value |
|---|---|
| Commit | 2d4888da |
| Version | v0.14.0+40 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | INTEL(R) XEON(R) PLATINUM 8573C |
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
| literal: a word | 217 | 25027.94 ± 0.5% | 9143.02 ± 1.4% | 27.51 ± 2.3% | 22734.83 ± 0.5% | 8753.55 ± 5.5% | 11.68 ± 0.3% | 82.18 ± 0.9% | 25024.47 ± 0.2% | 2.74 | 1.00 | 1.10 | 2.86 |
| literal: a word that is not there | 0 | 28653.21 ± 1.0% | 8285.40 ± 3.7% | 27.80 ± 1.5% | 25132.33 ± 0.5% | 28200.87 ± 1.9% | 11.40 ± 3.9% | 77.51 ± 1.3% | 28673.21 ± 1.7% | 3.46 | 1.00 | 1.14 | 1.02 |
| literal: one of four words | 661 | 9954.88 ± 2.0% | 1377.60 ± 0.1% | 16.08 ± 0.4% | 7460.32 ± 2.0% | 22.48 ± 1.3% | 3.42 ± 0.5% | 5.86 ± 1.2% | 9962.31 ± 2.7% | 7.23 | 1.00 | 1.33 | 442.90 |
| literal: a word in any case | 217 | 21739.44 ± 1.8% | 1477.99 ± 1.2% | 20.63 ± 0.6% | 7631.04 ± 0.5% | 42.50 ± 3.3% | refused | differs | 21640.52 ± 2.6% | 14.71 | 1.00 | 2.85 | 511.51 |
| literal: an href attribute | 33 | 21732.49 ± 1.5% | 499.12 ± 0.2% | 25.21 ± 0.5% | 20661.75 ± 3.2% | 1983.17 ± 0.7% | 8.37 ± 0.4% | 67.63 ± 1.4% | 21729.34 ± 2.3% | 43.54 | 1.00 | 1.05 | 10.96 |
| literal: a word, second text | 123 | 26241.97 ± 0.2% | 3788.60 ± 3.0% | 27.27 ± 2.6% | 22690.48 ± 0.3% | 6867.02 ± 5.3% | 15.26 ± 1.0% | 71.52 ± 1.3% | 26213.95 ± 1.7% | 6.93 | 1.00 | 1.16 | 3.82 |
| class: two capitalized words | 1331 | 851.48 ± 0.4% | 495.71 ± 0.1% | 25.92 ± 1.7% | 471.29 ± 0.2% | 37.40 ± 5.8% | 9.92 ± 0.3% | 60.41 ± 0.5% | 851.60 ± 0.3% | 1.72 | 1.00 | 1.81 | 22.77 |
| class: a word that ends in ing | 3399 | 472.00 ± 0.2% | 471.20 ± 0.2% | 17.43 ± 1.1% | 442.47 ± 0.3% | 26.84 ± 2.3% | 5.55 ± 0.2% | 16.53 ± 0.5% | 472.06 ± 0.6% | 1.00 | 1.00 | 1.07 | 17.59 |
| class: a word in capitals | 2332 | 1210.48 ± 0.5% | 500.55 ± 2.8% | 27.54 ± 2.0% | 464.28 ± 0.8% | 40.53 ± 14.2% | 11.88 ± 3.0% | 77.15 ± 4.3% | 1213.60 ± 4.4% | 2.42 | 1.00 | 2.61 | 29.86 |
| class: a number | 8288 | 2283.74 ± 4.9% | 685.86 ± 0.3% | 26.65 ± 0.7% | 1622.35 ± 0.2% | 40.32 ± 20.0% | 0.33 ± 0.2% | 55.20 ± 0.1% | 2268.26 ± 2.0% | 3.33 | 1.01 | 1.41 | 56.63 |
| class: two capitalized words, second text | 5359 | 418.55 ± 0.2% | 424.57 ± 0.2% | 23.31 ± 1.3% | 391.55 ± 0.4% | 32.15 ± 10.2% | 13.03 ± 0.3% | 55.02 ± 0.5% | 418.36 ± 0.9% | 0.99 | 1.00 | 1.07 | 13.02 |
| other: a word between two words | 6104 | 701.63 ± 0.2% | 485.73 ± 0.3% | 23.06 ± 0.5% | 666.60 ± 0.4% | 103.93 ± 16.9% | 7.58 ± 0.2% | 60.59 ± 3.9% | 701.00 ± 0.4% | 1.44 | 1.00 | 1.05 | 6.75 |
| other: a number before a unit, second text | 1481 | 7211.06 ± 1.7% | 920.73 ± 2.8% | 26.04 ± 2.5% | 6922.04 ± 0.2% | 38.06 ± 1.2% | 13.56 ± 1.8% | 58.73 ± 1.5% | 7239.11 ± 1.6% | 7.83 | 1.00 | 1.04 | 189.46 |
| other: a heading's start tag | 110 | 15329.09 ± 0.5% | 605.41 ± 0.4% | 27.22 ± 3.4% | 2027.75 ± 1.1% | 1479.16 ± 3.7% | 10.40 ± 0.7% | 85.49 ± 1.8% | 15300.19 ± 1.3% | 25.32 | 1.00 | 7.56 | 10.36 |
| other: a whole word | 217 | 19039.24 ± 0.2% | 493.60 ± 0.1% | 26.33 ± 0.9% | 18376.82 ± 0.7% | 43.97 ± 0.3% | 9.92 ± 0.3% | 47.61 ± 3.3% | 19050.92 ± 0.4% | 38.57 | 1.00 | 1.04 | 433.02 |
| other: a line's first word, second text | 3716 | 2027.22 ± 1.8% | 485.45 ± 0.5% | 27.40 ± 2.1% | 1881.24 ± 1.0% | 61.99 ± 6.0% | refused | refused | 2023.68 ± 4.2% | 4.18 | 1.00 | 1.08 | 32.70 |
| other: fourteen octets before an x | 87 | 23684.29 ± 0.6% | 232.26 ± 0.9% | 7.35 ± 0.1% | 3190.18 ± 1.5% | 8.73 ± 3.0% | differs | 15.15 ± 1.1% | 23939.92 ± 1.7% | 101.97 | 0.99 | 7.42 | 2712.80 |
| other: a Greek word | 21815 | 471.61 ± 0.9% | 359.94 ± 1.7% | 34.99 ± 2.8% | 241.54 ± 5.9% | 46.09 ± 4.5% | differs | refused | 471.92 ± 1.8% | 1.31 | 1.00 | 1.95 | 10.23 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 23.80 ± 1.2% | 23.77 ± 0.4% | 0.91 ± 0.9% | 16.40 ± 0.2% | 2.43 ± 0.3% | differs | 3.61 ± 0.8% | 23.80 ± 0.5% | 1.00 | 1.00 | 1.45 | 9.78 |
| a UUID | 32895 | 22.64 ± 0.3% | 22.70 ± 5.0% | 0.70 ± 4.6% | 12.67 ± 3.8% | 2.44 ± 2.7% | 0.57 ± 0.4% | 3.06 ± 0.7% | 22.59 ± 4.3% | 1.00 | 1.00 | 1.79 | 9.29 |
| an IPv4 address | 33176 | 30.01 ± 3.7% | 30.07 ± 0.7% | 1.96 ± 0.5% | 24.08 ± 0.4% | 5.83 ± 0.3% | differs | 3.41 ± 1.1% | 30.04 ± 1.1% | 1.00 | 1.00 | 1.25 | 5.15 |
| a date and time | 32954 | 29.65 ± 0.4% | 29.61 ± 0.5% | 1.42 ± 0.9% | 18.33 ± 0.6% | 7.56 ± 0.9% | 1.06 ± 0.3% | 6.55 ± 0.8% | 29.60 ± 1.0% | 1.00 | 1.00 | 1.62 | 3.92 |
| a field path | 32606 | 25.54 ± 0.2% | 25.52 ± 0.3% | 1.04 ± 0.5% | 18.85 ± 0.9% | 2.72 ± 0.5% | differs | 2.32 ± 0.4% | 25.48 ± 0.5% | 1.00 | 1.00 | 1.36 | 9.38 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 9.15 ± 8.0% | 9.19 ± 0.8% | 9.17 ± 1.9% | 11.52 ± 0.9% | 4.96 ± 1.2% | 0.84 ± 1.2% | none | 9.18 ± 0.8% | 1.00 | 1.00 | 0.79 | 1.84 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 260.79 ± 0.5% | 261.32 ± 0.4% | 307.91 ± 0.3% | 84.72 ± 2.1% | 195.45 ± 1.5% | 534.94 ± 1.4% | 3207.88 ± 1.1% | 261.11 ± 0.7% | 1.00 | 1.00 | 3.08 | 1.33 |
| a UUID | 62 | 172.07 ± 1.6% | 172.02 ± 0.3% | 193.33 ± 6.3% | 45.33 ± 1.5% | 89.09 ± 0.9% | 196.80 ± 2.7% | 3967.58 ± 1.3% | 172.27 ± 0.4% | 1.00 | 1.00 | 3.80 | 1.93 |
| an IPv4 address | 29 | 436.22 ± 0.4% | 436.63 ± 0.3% | 574.09 ± 0.8% | 73.80 ± 8.7% | 117.99 ± 22.2% | 342.29 ± 0.9% | 6435.96 ± 1.3% | 437.30 ± 0.5% | 1.00 | 1.00 | 5.91 | 3.70 |
| a date and time | 56 | 316.92 ± 0.6% | 316.43 ± 0.6% | 382.95 ± 0.9% | 71.63 ± 1.5% | 123.24 ± 1.7% | 352.85 ± 3.4% | 4106.93 ± 5.6% | 316.67 ± 1.2% | 1.00 | 1.00 | 4.42 | 2.57 |
| a field path | 39 | 278.86 ± 1.4% | 279.10 ± 0.4% | 330.60 ± 0.3% | 78.44 ± 2.3% | 185.62 ± 1.1% | 564.13 ± 8.6% | 4015.12 ± 3.6% | 278.80 ± 0.4% | 1.00 | 1.00 | 3.55 | 1.50 |
| literal: a word | 7 | 690.20 ± 2.2% | 744.47 ± 0.8% | 1223.85 ± 10.8% | 515.23 ± 1.0% | 600.50 ± 1.3% | 1137.24 ± 0.8% | 26190.04 ± 1.0% | 690.24 ± 11.9% | 0.93 | 1.00 | 1.34 | 1.15 |
| literal: a word that is not there | 8 | 653.89 ± 0.8% | 711.94 ± 0.6% | 1145.64 ± 2.1% | 474.06 ± 1.1% | 567.36 ± 12.4% | 1063.39 ± 0.7% | 24946.84 ± 2.5% | 654.19 ± 0.8% | 0.92 | 1.00 | 1.38 | 1.15 |
| literal: one of four words | 26 | 263.25 ± 1.5% | 414.96 ± 5.1% | 533.70 ± 0.6% | 37.86 ± 0.5% | 226.83 ± 13.8% | 406.33 ± 1.7% | 12458.84 ± 1.2% | 262.93 ± 0.5% | 0.63 | 1.00 | 6.95 | 1.16 |
| literal: a word in any case | 11 | 478.80 ± 0.2% | 514.90 ± 0.6% | 714.19 ± 0.4% | 12.56 ± 1.4% | 619.04 ± 2.2% | refused | 18904.12 ± 2.7% | 478.63 ± 0.8% | 0.93 | 1.00 | 38.13 | 0.77 |
| literal: an href attribute | 12 | 359.11 ± 0.3% | 374.48 ± 0.4% | 476.48 ± 0.6% | 37.58 ± 0.8% | 452.41 ± 11.8% | 907.19 ± 0.8% | 18062.75 ± 2.3% | 359.18 ± 2.7% | 0.96 | 1.00 | 9.56 | 0.79 |
| literal: a word, second text | 10 | 595.28 ± 1.3% | 658.91 ± 0.5% | 1002.76 ± 2.9% | 428.19 ± 0.4% | 501.15 ± 24.2% | 932.81 ± 1.3% | 22722.49 ± 3.4% | 594.90 ± 0.9% | 0.90 | 1.00 | 1.39 | 1.19 |
| class: two capitalized words | 23 | 492.83 ± 1.5% | 520.56 ± 0.2% | 727.98 ± 0.8% | 99.90 ± 0.5% | 465.48 ± 1.3% | 871.62 ± 0.5% | 5586.45 ± 0.3% | 492.39 ± 0.4% | 0.95 | 1.00 | 4.93 | 1.06 |
| class: a word that ends in ing | 9 | 624.27 ± 0.2% | 712.93 ± 0.3% | 1144.01 ± 1.9% | 130.40 ± 2.3% | 685.42 ± 26.6% | 1322.32 ± 2.5% | 13955.12 ± 0.6% | 626.08 ± 0.2% | 0.88 | 1.00 | 4.79 | 0.91 |
| class: a word in capitals | 16 | 568.81 ± 1.8% | 605.04 ± 0.6% | 909.09 ± 2.5% | 134.05 ± 1.6% | 686.75 ± 13.5% | 1228.98 ± 2.8% | 7503.77 ± 0.4% | 569.70 ± 0.5% | 0.94 | 1.00 | 4.24 | 0.83 |
| class: a number | 6 | 726.35 ± 0.2% | 794.34 ± 0.2% | 1377.91 ± 1.2% | 33.75 ± 2.3% | 1252.48 ± 2.1% | 2348.77 ± 3.5% | 20925.04 ± 1.1% | 726.16 ± 0.7% | 0.91 | 1.00 | 21.52 | 0.58 |
| class: two capitalized words, second text | 23 | 492.75 ± 2.7% | 520.64 ± 0.7% | 727.35 ± 0.6% | 99.50 ± 4.3% | 464.53 ± 7.9% | 862.57 ± 5.4% | 5591.23 ± 3.4% | 492.55 ± 0.4% | 0.95 | 1.00 | 4.95 | 1.06 |
| other: a word between two words | 13 | 584.24 ± 0.6% | 605.48 ± 1.0% | 908.24 ± 0.7% | 137.18 ± 0.6% | 458.24 ± 13.3% | 941.06 ± 2.4% | 12455.53 ± 2.6% | 584.80 ± 0.5% | 0.96 | 1.00 | 4.26 | 1.27 |
| other: a number before a unit, second text | 15 | 472.16 ± 0.3% | 528.79 ± 0.1% | 750.94 ± 3.4% | 32.05 ± 1.6% | 568.80 ± 1.0% | 1067.01 ± 0.5% | 12843.87 ± 0.8% | 472.08 ± 1.6% | 0.89 | 1.00 | 14.73 | 0.83 |
| other: a heading's start tag | 13 | 371.61 ± 1.7% | 381.63 ± 0.2% | 486.62 ± 0.3% | 36.53 ± 0.5% | 559.57 ± 0.6% | 1006.11 ± 0.3% | 15339.31 ± 1.3% | 372.07 ± 0.5% | 0.97 | 1.00 | 10.17 | 0.66 |
| other: a whole word | 11 | 620.56 ± 1.2% | 663.04 ± 1.6% | 1028.45 ± 6.0% | 119.15 ± 1.4% | 529.86 ± 1.6% | 957.25 ± 0.8% | 21595.25 ± 1.0% | 620.84 ± 1.7% | 0.94 | 1.00 | 5.21 | 1.17 |
| other: a line's first word, second text | 17 | 578.55 ± 0.5% | 624.70 ± 0.6% | 937.69 ± 2.1% | 131.02 ± 1.0% | 625.14 ± 16.3% | refused | refused | 579.78 ± 0.8% | 0.93 | 1.00 | 4.42 | 0.93 |
| other: fourteen octets before an x | 16 | 94.86 ± 0.3% | 135.45 ± 5.8% | 153.67 ± 0.3% | 13.92 ± 0.4% | 409.93 ± 1.8% | 471.15 ± 0.4% | 11310.01 ± 0.7% | 95.21 ± 1.8% | 0.70 | 1.00 | 6.81 | 0.23 |
| other: a Greek word | 8 | 525.80 ± 1.0% | 691.67 ± 1.1% | 1127.85 ± 9.1% | 46.38 ± 0.3% | 1246.09 ± 2.2% | 2300.45 ± 1.2% | refused | 526.21 ± 0.4% | 0.76 | 1.00 | 11.34 | 0.42 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 26291.88 ± 0.4% | not timed | not timed | 20027.47 ± 4.1% | 1969.76 ± 11.0% | not timed | not timed | 26215.86 ± 0.6% | | 1.00 | 1.31 | 13.35 |
| 01-literal/sherlock-casei-en | 522 | 21671.73 ± 1.0% | not timed | not timed | 6441.66 ± 0.6% | 29.11 ± 6.5% | not timed | not timed | 21627.14 ± 4.5% | | 1.00 | 3.36 | 744.55 |
| 01-literal/sherlock-ru | 724 | 25410.32 ± 1.6% | not timed | not timed | 20101.49 ± 0.8% | 1092.96 ± 6.8% | not timed | not timed | 25367.62 ± 0.9% | | 1.00 | 1.26 | 23.25 |
| 01-literal/sherlock-casei-ru | 746 | 8484.80 ± 1.3% | not timed | not timed | 5112.36 ± 1.5% | 31.68 ± 2.6% | not timed | not timed | 8498.39 ± 0.3% | | 1.00 | 1.66 | 267.83 |
| 01-literal/sherlock-zh | 30 | 27419.60 ± 0.5% | not timed | not timed | 24136.50 ± 0.4% | 1230.35 ± 0.7% | not timed | not timed | 27439.50 ± 0.3% | | 1.00 | 1.14 | 22.29 |
| 02-literal-alternate/sherlock-en | 714 | 9322.48 ± 1.0% | not timed | not timed | 7134.10 ± 0.5% | 17.10 ± 1.1% | not timed | not timed | 9312.51 ± 0.9% | | 1.00 | 1.31 | 545.26 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1745.72 ± 1.7% | not timed | not timed | 1848.84 ± 0.2% | 10.01 ± 0.4% | not timed | not timed | 1760.28 ± 2.2% | | 0.99 | 0.94 | 174.35 |
| 02-literal-alternate/sherlock-ru | 899 | 7123.91 ± 1.1% | not timed | not timed | 3935.45 ± 1.6% | 21.40 ± 1.9% | not timed | not timed | 7193.66 ± 0.9% | | 0.99 | 1.81 | 332.93 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 1818.28 ± 1.5% | not timed | not timed | 953.96 ± 1.4% | 8.44 ± 3.0% | not timed | not timed | 1824.22 ± 1.9% | | 1.00 | 1.91 | 215.33 |
| 02-literal-alternate/sherlock-zh | 207 | 12566.26 ± 1.4% | not timed | not timed | 8165.73 ± 0.4% | 30.96 ± 0.6% | not timed | not timed | 12574.43 ± 0.5% | | 1.00 | 1.54 | 405.83 |
| 03-date/ascii | 111817 | 109.22 ± 0.6% | not timed | not timed | 84.91 ± 8.8% | 0.19 ± 1.8% | not timed | not timed | 109.10 ± 0.4% | | 1.00 | 1.29 | 589.84 |
| 04-ruff-noqa/real | 84 | 437.48 ± 0.9% | not timed | not timed | 437.07 ± 1.2% | 19.14 ± 2.6% | not timed | not timed | 437.30 ± 4.8% | | 1.00 | 1.00 | 22.86 |
| 04-ruff-noqa/tweaked | 44 | 727.14 ± 5.0% | not timed | not timed | 434.91 ± 5.9% | 306.94 ± 11.9% | not timed | not timed | 722.25 ± 6.3% | | 1.01 | 1.67 | 2.37 |
| 05-lexer-veryl/single | 124800 | 4.42 ± 0.5% | not timed | not timed | 4.76 ± 0.3% | 0.20 ± 4.8% | not timed | not timed | 4.44 ± 0.3% | | 1.00 | 0.93 | 22.27 |
| 06-cloud-flare-redos/original | 107 | 394.06 ± 0.4% | not timed | not timed | 188.69 ± 1.4% | 23.69 ± 2.4% | not timed | not timed | 394.16 ± 0.6% | | 1.00 | 2.09 | 16.63 |
| 06-cloud-flare-redos/simplified-short | 102 | 385.51 ± 0.4% | not timed | not timed | 173.38 ± 1.4% | 25.19 ± 1.0% | not timed | not timed | 385.32 ± 0.4% | | 1.00 | 2.22 | 15.31 |
| 06-cloud-flare-redos/simplified-long | 10000 | 464.20 ± 0.8% | not timed | not timed | 208.40 ± 0.6% | 27.97 ± 7.4% | not timed | not timed | 464.96 ± 0.4% | | 1.00 | 2.23 | 16.60 |
| 07-unicode-character-data/parse-line | 558784 | 218.06 ± 1.0% | not timed | not timed | 168.12 ± 0.3% | 38.75 ± 13.3% | not timed | not timed | 217.19 ± 2.2% | | 1.00 | 1.30 | 5.63 |
| 08-words/all-english | 56691 | 103.12 ± 4.1% | not timed | not timed | 72.07 ± 0.5% | 10.35 ± 17.8% | not timed | not timed | 103.53 ± 0.9% | | 1.00 | 1.43 | 9.96 |
| 08-words/long-english | 839 | 502.81 ± 5.7% | not timed | not timed | 479.68 ± 4.3% | 28.48 ± 13.3% | not timed | not timed | 502.81 ± 1.7% | | 1.00 | 1.05 | 17.66 |
| 09-aws-keys/full | 0 | 912.99 ± 1.0% | not timed | not timed | 464.74 ± 0.5% | 58.21 ± 1.0% | not timed | not timed | 915.41 ± 1.2% | | 1.00 | 1.96 | 15.69 |
| 09-aws-keys/quick | 0 | 984.18 ± 0.5% | not timed | not timed | 721.24 ± 0.2% | 355.71 ± 12.8% | not timed | not timed | 985.54 ± 0.3% | | 1.00 | 1.36 | 2.77 |
| 10-bounded-repeat/letters-en | 1833 | 513.69 ± 4.0% | not timed | not timed | 439.58 ± 1.5% | 18.42 ± 1.6% | not timed | not timed | 506.85 ± 3.3% | | 1.01 | 1.17 | 27.88 |
| 10-bounded-repeat/letters-ru | 3475 | 422.93 ± 1.5% | not timed | not timed | 390.16 ± 0.9% | 20.18 ± 15.1% | not timed | not timed | 423.25 ± 2.3% | | 1.00 | 1.08 | 20.96 |
| 10-bounded-repeat/context | 53 | 92.79 ± 6.1% | not timed | not timed | 57.49 ± 2.5% | 18.47 ± 1.2% | not timed | not timed | 92.43 ± 2.1% | | 1.00 | 1.61 | 5.03 |
| 10-bounded-repeat/capitals | 11 | 518.14 ± 8.5% | not timed | not timed | 493.21 ± 0.8% | 34.22 ± 0.9% | not timed | not timed | 518.77 ± 8.2% | | 1.00 | 1.05 | 15.14 |
| 11-unstructured-to-json/extract | 600 | 60.24 ± 7.0% | not timed | not timed | 62.57 ± 0.1% | 48.33 ± 1.4% | not timed | not timed | 60.39 ± 1.6% | | 1.00 | 0.96 | 1.25 |
| 12-dictionary/single | 1 | 438.69 ± 1.6% | not timed | not timed | 420.15 ± 1.0% | 0.36 ± 1.8% | not timed | not timed | 438.10 ± 1.4% | | 1.00 | 1.04 | 1228.55 |
| 14-quadratic/1x | 100 | 23.03 ± 1.3% | not timed | not timed | 10.56 ± 0.3% | 0.94 ± 1.2% | not timed | not timed | 23.33 ± 1.5% | | 0.99 | 2.18 | 24.37 |
| 14-quadratic/2x | 200 | 21.08 ± 1.0% | not timed | not timed | 5.14 ± 3.4% | 0.52 ± 1.2% | not timed | not timed | 21.16 ± 0.7% | | 1.00 | 4.10 | 40.26 |
| 14-quadratic/10x | 1000 | 11.17 ± 0.2% | not timed | not timed | 1.00 ± 0.4% | 0.11 ± 7.0% | not timed | not timed | 11.18 ± 13.5% | | 1.00 | 11.22 | 97.38 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.06 ± 1.9% | not timed | not timed | 0.33 ± 0.8% | 0.50 ± 2.8% | not timed | not timed | 1.06 ± 0.7% | | 0.99 | 3.19 | 2.10 |
| 04-ruff-noqa/compile-real | 1 | 121.48 ± 1.9% | not timed | not timed | 11.56 ± 0.6% | 130.24 ± 2.8% | not timed | not timed | 121.50 ± 1.7% | | 1.00 | 10.51 | 0.93 |
| 05-lexer-veryl/compile-single | 1 | 13.76 ± 0.4% | not timed | not timed | 2.19 ± 2.0% | 5.99 ± 1.6% | not timed | not timed | 13.80 ± 1.8% | | 1.00 | 6.27 | 2.30 |
| 07-unicode-character-data/compile | 1 | 119.46 ± 0.3% | not timed | not timed | 24.10 ± 0.5% | 33.09 ± 1.9% | not timed | not timed | 119.45 ± 0.7% | | 1.00 | 4.96 | 3.61 |
| 09-aws-keys/compile-full | 1 | 46.14 ± 0.3% | not timed | not timed | 6.71 ± 5.8% | 21.35 ± 2.2% | not timed | not timed | 45.83 ± 1.3% | | 1.01 | 6.88 | 2.16 |
| 09-aws-keys/compile-quick | 1 | 182.59 ± 1.2% | not timed | not timed | 44.65 ± 0.6% | 121.92 ± 13.1% | not timed | not timed | 182.75 ± 1.2% | | 1.00 | 4.09 | 1.50 |
| 10-bounded-repeat/compile-context | 1 | 50.10 ± 2.8% | not timed | not timed | 10.54 ± 4.6% | 15.62 ± 2.4% | not timed | not timed | 50.07 ± 0.9% | | 1.00 | 4.75 | 3.21 |
| 10-bounded-repeat/compile-capitals | 1 | 66.56 ± 7.0% | not timed | not timed | 7.96 ± 5.9% | 22.56 ± 6.4% | not timed | not timed | 65.51 ± 9.3% | | 1.02 | 8.36 | 2.95 |
| 11-unstructured-to-json/compile | 1 | 183.37 ± 0.5% | not timed | not timed | 38.20 ± 0.7% | 62.37 ± 2.8% | not timed | not timed | 183.33 ± 0.4% | | 1.00 | 4.80 | 2.94 |
| 12-dictionary/compile-single | 1 | 0.28 ± 0.9% | not timed | not timed | 0.06 ± 2.2% | 0.09 ± 30.2% | not timed | not timed | 0.28 ± 2.4% | | 1.00 | 4.71 | 2.97 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 6.04 ± 4.3% | not timed | not timed | 6.03 ± 5.2% | 0.56 ± 15.6% | not timed | not timed | 6.04 ± 4.3% | | 1.00 | 1.00 | 10.82 |
| dictionary/search/english-10 | 690 | 322.07 ± 13.0% | not timed | not timed | 94.53 ± 0.6% | 0.01 ± 0.4% | not timed | not timed | 324.69 ± 13.5% | | 0.99 | 3.41 | 54005.46 |
| dictionary/search/english-15 | 15 | 437.26 ± 1.6% | not timed | not timed | 417.84 ± 0.4% | 0.34 ± 0.3% | not timed | not timed | 436.79 ± 2.9% | | 1.00 | 1.05 | 1304.19 |
| folly/awyer-inn-busted | 1 | 17525.75 ± 5.7% | not timed | not timed | 104.26 ± 0.4% | 42.31 ± 6.8% | not timed | not timed | 17546.15 ± 0.3% | | 1.00 | 168.10 | 414.26 |
| folly/literal-never-match-rare | 0 | 23082.29 ± 0.5% | not timed | not timed | 21182.41 ± 2.1% | 26689.90 ± 0.2% | not timed | not timed | 23115.97 ± 0.6% | | 1.00 | 1.09 | 0.86 |
| folly/literal-never-match-frequent | 0 | 15196.18 ± 1.1% | not timed | not timed | 21157.48 ± 3.9% | 2025.72 ± 0.4% | not timed | not timed | 15226.47 ± 2.3% | | 1.00 | 0.72 | 7.50 |
| folly/literal-never-match-tricksy | 1 | 16411.36 ± 0.5% | not timed | not timed | 3854.03 ± 9.2% | 1252.93 ± 0.8% | not timed | not timed | 16398.16 ± 0.7% | | 1.00 | 4.26 | 13.10 |
| grep/every-line | 239963 | 1140.53 ± 1.4% | not timed | not timed | 725.61 ± 2.5% | 318.29 ± 34.6% | not timed | not timed | 1153.44 ± 0.7% | | 0.99 | 1.57 | 3.58 |
| grep/long-words-ascii | 5073 | 477.45 ± 0.4% | not timed | not timed | 400.53 ± 0.4% | 40.01 ± 6.8% | not timed | not timed | 478.41 ± 0.9% | | 1.00 | 1.19 | 11.93 |
| imported/leipzig/twain | 811 | 22029.21 ± 0.2% | not timed | not timed | 20491.90 ± 4.0% | 9583.51 ± 1.0% | not timed | not timed | 22001.12 ± 0.6% | | 1.00 | 1.08 | 2.30 |
| imported/leipzig/twain-insensitive | 965 | 10665.93 ± 2.2% | not timed | not timed | 8681.40 ± 1.2% | 38.42 ± 0.6% | not timed | not timed | 10834.21 ± 2.1% | | 0.98 | 1.23 | 277.60 |
| imported/leipzig/shing | 1540 | 15660.22 ± 7.4% | not timed | not timed | 13463.94 ± 0.2% | 31.28 ± 0.6% | not timed | not timed | 16073.33 ± 5.1% | | 0.97 | 1.16 | 500.60 |
| imported/leipzig/huck-saw | 262 | 14029.79 ± 6.8% | not timed | not timed | 13333.47 ± 0.8% | 32.37 ± 1.3% | not timed | not timed | 14501.16 ± 5.0% | | 0.97 | 1.05 | 433.42 |
| imported/leipzig/word-ending-nn | 262 | 493.07 ± 0.6% | not timed | not timed | 487.19 ± 0.5% | 21.99 ± 0.8% | not timed | not timed | 492.70 ± 0.3% | | 1.00 | 1.01 | 22.42 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 7686.14 ± 2.2% | not timed | not timed | 3385.67 ± 0.7% | 9.40 ± 1.0% | not timed | not timed | 7811.52 ± 3.5% | | 0.98 | 2.27 | 817.79 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 12355.07 ± 2.1% | not timed | not timed | 12226.73 ± 1.1% | 17.46 ± 0.7% | not timed | not timed | 12623.26 ± 3.5% | | 0.98 | 1.01 | 707.76 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4382.70 ± 2.9% | not timed | not timed | 761.10 ± 1.3% | 9.79 ± 0.4% | not timed | not timed | 4399.77 ± 2.8% | | 1.00 | 5.76 | 447.70 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 11143.00 ± 3.1% | not timed | not timed | 486.39 ± 0.4% | 10.68 ± 1.1% | not timed | not timed | 11289.89 ± 2.9% | | 0.99 | 22.91 | 1043.34 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 10642.05 ± 3.7% | not timed | not timed | 486.77 ± 0.6% | 8.95 ± 1.8% | not timed | not timed | 10764.22 ± 4.2% | | 0.99 | 21.86 | 1188.93 |
| imported/leipzig/tom-river | 2 | 8812.46 ± 10.9% | not timed | not timed | 10029.20 ± 3.1% | 31.27 ± 1.6% | not timed | not timed | 9126.77 ± 4.3% | | 0.97 | 0.88 | 281.86 |
| imported/leipzig/ing | 78424 | 484.74 ± 3.8% | not timed | not timed | 452.37 ± 3.9% | 24.73 ± 12.8% | not timed | not timed | 484.71 ± 4.8% | | 1.00 | 1.07 | 19.60 |
| imported/leipzig/ing-whitespace | 55248 | 1519.44 ± 2.3% | not timed | not timed | 1753.66 ± 0.6% | 18.33 ± 2.7% | not timed | not timed | 1535.90 ± 2.3% | | 0.99 | 0.87 | 82.91 |
| imported/leipzig/awyer-inn | 209 | 7044.34 ± 2.5% | not timed | not timed | 8887.72 ± 0.3% | 20.93 ± 0.9% | not timed | not timed | 7159.46 ± 2.3% | | 0.98 | 0.79 | 336.55 |
| imported/leipzig/quotes-bounded | 8886 | 1904.27 ± 2.2% | not timed | not timed | 2653.84 ± 0.1% | 34.27 ± 0.3% | not timed | not timed | 1911.17 ± 7.0% | | 1.00 | 0.72 | 55.56 |
| imported/leipzig/non-ascii-alternate | 2 | 17114.79 ± 4.1% | not timed | not timed | 13664.51 ± 1.9% | 49.31 ± 1.9% | not timed | not timed | 17469.57 ± 3.8% | | 0.98 | 1.25 | 347.11 |
| imported/leipzig/math-symbols | 69 | 1832.02 ± 35.6% | not timed | not timed | 488.43 ± 1.0% | 33.08 ± 0.7% | not timed | not timed | 1464.82 ± 23.6% | | 1.25 | 3.75 | 55.39 |
| imported/leipzig/bounded-strings-ending-z | 0 | 494.09 ± 0.6% | not timed | not timed | 487.76 ± 0.9% | 22.82 ± 1.0% | not timed | not timed | 493.81 ± 0.2% | | 1.00 | 1.01 | 21.65 |
| imported/lh3lh3-reb/uri | 17549 | 756.78 ± 5.4% | not timed | not timed | 823.42 ± 0.6% | 24.46 ± 3.1% | not timed | not timed | 780.76 ± 5.3% | | 0.97 | 0.92 | 30.94 |
| imported/lh3lh3-reb/email | 15057 | 1207.91 ± 6.5% | not timed | not timed | 821.59 ± 1.6% | 27.61 ± 3.0% | not timed | not timed | 1204.87 ± 4.1% | | 1.00 | 1.47 | 43.75 |
| imported/lh3lh3-reb/date | 668 | 947.78 ± 1.4% | not timed | not timed | 738.42 ± 0.4% | 43.19 ± 4.3% | not timed | not timed | 952.84 ± 3.7% | | 0.99 | 1.28 | 21.94 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 626.13 ± 0.3% | not timed | not timed | 365.56 ± 0.4% | 13.88 ± 1.3% | not timed | not timed | 624.81 ± 0.4% | | 1.00 | 1.71 | 45.10 |
| imported/mariomka/email | 92 | 18864.39 ± 1.3% | not timed | not timed | 23678.29 ± 1.7% | 29.60 ± 0.8% | not timed | not timed | 18817.20 ± 2.3% | | 1.00 | 0.80 | 637.41 |
| imported/mariomka/uri | 5301 | 4934.91 ± 1.5% | not timed | not timed | 5674.95 ± 0.3% | 30.01 ± 3.7% | not timed | not timed | 4951.52 ± 1.0% | | 1.00 | 0.87 | 164.46 |
| imported/mariomka/ip | 5 | 1893.53 ± 5.3% | not timed | not timed | 1879.66 ± 2.2% | 20.12 ± 0.9% | not timed | not timed | 1895.08 ± 5.7% | | 1.00 | 1.01 | 94.10 |
| imported/rsc/no-exponential | 0 | 800.56 ± 0.6% | not timed | not timed | 499.35 ± 1.1% | 21.98 ± 0.6% | not timed | not timed | 803.43 ± 1.2% | | 1.00 | 1.60 | 36.43 |
| imported/rsc/literal | 1 | 2052.02 ± 15.9% | not timed | not timed | 2118.00 ± 0.8% | 213.73 ± 17.5% | not timed | not timed | 2315.76 ± 13.7% | | 0.89 | 0.97 | 9.60 |
| imported/rsc/not-literal | 2 | 829.55 ± 2.6% | not timed | not timed | 1052.25 ± 0.6% | 44.17 ± 9.1% | not timed | not timed | 830.79 ± 2.5% | | 1.00 | 0.79 | 18.78 |
| imported/rsc/match-class | 1 | 1658.72 ± 0.9% | not timed | not timed | 2117.21 ± 1.5% | 51.36 ± 0.6% | not timed | not timed | 1666.90 ± 2.0% | | 1.00 | 0.78 | 32.30 |
| imported/rsc/match-class-in-range | 1 | 1650.32 ± 3.3% | not timed | not timed | 3372.14 ± 0.5% | 55.65 ± 9.7% | not timed | not timed | 1655.31 ± 1.9% | | 1.00 | 0.49 | 29.65 |
| imported/rsc/match-class-unicode | 1 | 492.09 ± 2.2% | not timed | not timed | 458.00 ± 0.2% | 61.56 ± 8.9% | not timed | not timed | 493.05 ± 1.1% | | 1.00 | 1.07 | 7.99 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1250.29 ± 0.7% | not timed | not timed | 1120.08 ± 1.3% | 280.46 ± 5.7% | not timed | not timed | 1247.50 ± 1.1% | | 1.00 | 1.12 | 4.46 |
| imported/rsc/anchored-literal-long-non-match | 0 | 18747.48 ± 1.5% | not timed | not timed | 16999.63 ± 0.8% | 4218.26 ± 1.9% | not timed | not timed | 18812.77 ± 2.1% | | 1.00 | 1.10 | 4.44 |
| imported/rsc/anchored-literal-short-match | 4 | 613.47 ± 1.3% | not timed | not timed | 775.31 ± 2.7% | 82.92 ± 7.3% | not timed | not timed | 616.11 ± 1.8% | | 1.00 | 0.79 | 7.40 |
| imported/rsc/anchored-literal-long-match | 4 | 9125.26 ± 6.2% | not timed | not timed | 11680.87 ± 3.0% | 1267.41 ± 10.8% | not timed | not timed | 9289.40 ± 17.6% | | 0.98 | 0.78 | 7.20 |
| imported/rsc/one-pass-short | 17 | 532.69 ± 9.3% | not timed | not timed | 359.48 ± 1.2% | 30.62 ± 12.8% | not timed | not timed | 543.79 ± 1.1% | | 0.98 | 1.48 | 17.40 |
| imported/rsc/one-pass-short-not | 17 | 354.12 ± 2.9% | not timed | not timed | 347.59 ± 0.6% | 24.90 ± 20.8% | not timed | not timed | 355.09 ± 2.7% | | 1.00 | 1.02 | 14.22 |
| imported/rsc/one-pass-long-prefix | 26 | 513.85 ± 11.2% | not timed | not timed | 420.55 ± 1.6% | 101.82 ± 18.5% | not timed | not timed | 513.22 ± 13.6% | | 1.00 | 1.22 | 5.05 |
| imported/rsc/one-pass-long-prefix-not | 26 | 502.91 ± 5.5% | not timed | not timed | 418.47 ± 4.1% | 70.90 ± 19.7% | not timed | not timed | 513.55 ± 5.8% | | 0.98 | 1.20 | 7.09 |
| imported/rsc/long-needle1 | 31 | 28653.12 ± 2.7% | not timed | not timed | 25571.53 ± 0.2% | 3.75 ± 1.3% | not timed | not timed | 28653.81 ± 1.2% | | 1.00 | 1.12 | 7645.19 |
| imported/rsc/long-needle2 | 31 | 28393.27 ± 0.5% | not timed | not timed | 167.03 ± 3.5% | 3.76 ± 7.6% | not timed | not timed | 28459.89 ± 19.4% | | 1.00 | 169.99 | 7555.97 |
| imported/rsc/easy0-32 | 26 | 1754.52 ± 2.4% | not timed | not timed | 1934.24 ± 3.0% | 136.32 ± 23.1% | not timed | not timed | 1747.39 ± 2.5% | | 1.00 | 0.91 | 12.87 |
| imported/rsc/easy0-1k | 26 | 17765.23 ± 11.1% | not timed | not timed | 17584.50 ± 0.7% | 2469.29 ± 17.1% | not timed | not timed | 17749.74 ± 2.0% | | 1.00 | 1.01 | 7.19 |
| imported/rsc/easy0-32k | 26 | 36319.64 ± 0.5% | not timed | not timed | 30409.18 ± 0.2% | 19693.14 ± 2.8% | not timed | not timed | 36361.04 ± 1.8% | | 1.00 | 1.19 | 1.84 |
| imported/rsc/easy0-1mb | 26 | 32855.25 ± 0.2% | not timed | not timed | 25135.69 ± 1.0% | 38451.97 ± 0.8% | not timed | not timed | 32926.06 ± 0.7% | | 1.00 | 1.31 | 0.85 |
| imported/rsc/easy1-32 | 19 | 1015.35 ± 3.0% | not timed | not timed | 1016.19 ± 0.9% | 122.87 ± 16.9% | not timed | not timed | 1015.89 ± 7.5% | | 1.00 | 1.00 | 8.26 |
| imported/rsc/easy1-1k | 19 | 20707.61 ± 2.8% | not timed | not timed | 20965.35 ± 2.5% | 2432.19 ± 15.4% | not timed | not timed | 20794.32 ± 2.5% | | 1.00 | 0.99 | 8.51 |
| imported/rsc/easy1-32k | 19 | 654568.34 ± 2.4% | not timed | not timed | 661644.09 ± 1.1% | 21472.11 ± 1.4% | not timed | not timed | 654740.42 ± 0.9% | | 1.00 | 0.99 | 30.48 |
| imported/rsc/easy1-1mb | 19 | 20907865.29 ± 0.3% | not timed | not timed | 21138611.13 ± 1.2% | 40329.54 ± 0.5% | not timed | not timed | 20918073.08 ± 0.4% | | 1.00 | 0.99 | 518.43 |
| imported/rsc/medium-32 | 27 | 934.71 ± 1.7% | not timed | not timed | 956.89 ± 3.5% | 65.90 ± 13.3% | not timed | not timed | 936.56 ± 11.0% | | 1.00 | 0.98 | 14.18 |
| imported/rsc/medium-1k | 27 | 16668.46 ± 9.9% | not timed | not timed | 17024.95 ± 0.4% | 69.41 ± 0.9% | not timed | not timed | 16719.08 ± 0.3% | | 1.00 | 0.98 | 240.13 |
| imported/rsc/medium-32k | 27 | 520318.38 ± 0.6% | not timed | not timed | 526846.11 ± 12.7% | 49.94 ± 2.6% | not timed | not timed | 518621.89 ± 5.3% | | 1.00 | 0.99 | 10419.23 |
| imported/rsc/medium-1mb | 27 | 16632387.17 ± 1.1% | not timed | not timed | 16934115.99 ± 1.9% | 50.81 ± 0.7% | not timed | not timed | 16655194.36 ± 1.0% | | 1.00 | 0.98 | 327339.27 |
| imported/rsc/hard-32 | 58 | 445.11 ± 0.6% | not timed | not timed | 383.71 ± 0.7% | 47.99 ± 10.4% | not timed | not timed | 444.90 ± 7.2% | | 1.00 | 1.16 | 9.27 |
| imported/rsc/hard-1k | 27 | 16222.21 ± 1.4% | not timed | not timed | 15077.93 ± 0.6% | 39.65 ± 0.7% | not timed | not timed | 16203.20 ± 0.3% | | 1.00 | 1.08 | 409.12 |
| imported/rsc/hard-32k | 27 | 504407.12 ± 0.6% | not timed | not timed | 471356.81 ± 1.1% | 27.92 ± 2.0% | not timed | not timed | 505975.32 ± 0.8% | | 1.00 | 1.07 | 18063.98 |
| imported/rsc/hard-1mb | 51 | 8951872.01 ± 0.5% | not timed | not timed | 7783368.18 ± 7.2% | 28.08 ± 6.4% | not timed | not timed | 8947907.11 ± 0.4% | | 1.00 | 1.15 | 318849.42 |
| imported/rsc/reallyhard0-32 | 58 | 272.61 ± 1.6% | not timed | not timed | 230.75 ± 1.2% | 49.12 ± 12.1% | not timed | not timed | 272.45 ± 3.1% | | 1.00 | 1.18 | 5.55 |
| imported/rsc/reallyhard0-1k | 27 | 486.01 ± 0.5% | not timed | not timed | 481.02 ± 0.1% | 39.64 ± 0.4% | not timed | not timed | 485.44 ± 0.3% | | 1.00 | 1.01 | 12.26 |
| imported/rsc/reallyhard0-32k | 27 | 493.31 ± 0.3% | not timed | not timed | 494.16 ± 0.5% | 28.13 ± 0.9% | not timed | not timed | 493.66 ± 0.1% | | 1.00 | 1.00 | 17.54 |
| imported/rsc/reallyhard0-1mb | 51 | 494.18 ± 0.1% | not timed | not timed | 494.27 ± 0.2% | 28.29 ± 6.8% | not timed | not timed | 494.53 ± 0.3% | | 1.00 | 1.00 | 17.47 |
| imported/rsc/reallyreallyhard0-32 | 47 | 299.47 ± 1.8% | not timed | not timed | 210.49 ± 0.5% | 57.18 ± 14.4% | not timed | not timed | 299.63 ± 3.8% | | 1.00 | 1.42 | 5.24 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7088.85 ± 0.6% | not timed | not timed | 8087.42 ± 0.6% | 31.31 ± 0.6% | not timed | not timed | 7078.26 ± 8.7% | | 1.00 | 0.88 | 226.38 |
| imported/rsc/reallyreallyhard0-32k | 16 | 33187.93 ± 0.8% | not timed | not timed | 28558.73 ± 0.2% | 23.13 ± 16.0% | not timed | not timed | 33229.11 ± 0.9% | | 1.00 | 1.16 | 1434.69 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 28584.60 ± 5.2% | not timed | not timed | 24950.64 ± 0.3% | 23.31 ± 1.5% | not timed | not timed | 28593.51 ± 0.3% | | 1.00 | 1.15 | 1226.52 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 289.58 ± 1.8% | not timed | not timed | 207.61 ± 1.8% | 57.31 ± 15.6% | not timed | not timed | 289.60 ± 3.3% | | 1.00 | 1.39 | 5.05 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5679.63 ± 0.1% | not timed | not timed | 7737.69 ± 0.5% | 31.45 ± 0.4% | not timed | not timed | 5668.40 ± 0.4% | | 1.00 | 0.73 | 180.58 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 31945.10 ± 1.3% | not timed | not timed | 28432.13 ± 2.5% | 23.18 ± 0.4% | not timed | not timed | 31976.98 ± 0.3% | | 1.00 | 1.12 | 1377.84 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 28477.72 ± 0.2% | not timed | not timed | 25056.81 ± 1.6% | 23.24 ± 0.9% | not timed | not timed | 28503.27 ± 0.3% | | 1.00 | 1.14 | 1225.40 |
| imported/sherlock/name-sherlock | 776 | 25185.96 ± 4.5% | not timed | not timed | 23244.42 ± 0.3% | 8068.47 ± 20.9% | not timed | not timed | 25047.37 ± 1.1% | | 1.01 | 1.08 | 3.12 |
| imported/sherlock/name-holmes | 2766 | 17839.23 ± 7.1% | not timed | not timed | 18307.58 ± 0.6% | 3044.81 ± 9.3% | not timed | not timed | 18154.22 ± 6.1% | | 0.98 | 0.97 | 5.86 |
| imported/sherlock/name-sherlock-holmes | 1365 | 24976.64 ± 4.3% | not timed | not timed | 22789.09 ± 0.3% | 7709.99 ± 35.7% | not timed | not timed | 25240.29 ± 1.6% | | 0.99 | 1.10 | 3.24 |
| imported/sherlock/name-sherlock-casei | 816 | 22537.42 ± 0.6% | not timed | not timed | 7792.45 ± 3.2% | 28.87 ± 2.0% | not timed | not timed | 22573.96 ± 4.8% | | 1.00 | 2.89 | 780.52 |
| imported/sherlock/name-holmes-casei | 2802 | 14487.43 ± 0.3% | not timed | not timed | 5476.80 ± 0.3% | 39.29 ± 5.9% | not timed | not timed | 14498.27 ± 0.5% | | 1.00 | 2.65 | 368.72 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 19929.70 ± 0.4% | not timed | not timed | 7605.48 ± 4.7% | 29.10 ± 0.8% | not timed | not timed | 19935.60 ± 0.4% | | 1.00 | 2.62 | 684.95 |
| imported/sherlock/name-whitespace | 1461 | 17833.01 ± 1.4% | not timed | not timed | 18327.21 ± 0.3% | 7015.05 ± 46.8% | not timed | not timed | 17827.73 ± 8.3% | | 1.00 | 0.97 | 2.54 |
| imported/sherlock/name-alt1 | 1142 | 16409.50 ± 2.0% | not timed | not timed | 26876.89 ± 0.9% | 3751.36 ± 16.0% | not timed | not timed | 16448.27 ± 0.4% | | 1.00 | 0.61 | 4.37 |
| imported/sherlock/name-alt2 | 3542 | 11042.44 ± 1.2% | not timed | not timed | 6838.63 ± 0.4% | 31.56 ± 1.0% | not timed | not timed | 11025.19 ± 2.4% | | 1.00 | 1.61 | 349.84 |
| imported/sherlock/name-alt3 | 4507 | 8200.95 ± 3.1% | not timed | not timed | 6161.56 ± 1.0% | 9.88 ± 1.0% | not timed | not timed | 8199.11 ± 2.1% | | 1.00 | 1.33 | 829.71 |
| imported/sherlock/name-alt3-casei | 4593 | 1371.66 ± 2.3% | not timed | not timed | 1101.01 ± 0.2% | 6.00 ± 1.8% | not timed | not timed | 1372.16 ± 2.7% | | 1.00 | 1.25 | 228.60 |
| imported/sherlock/name-alt4 | 3686 | 7619.98 ± 4.8% | not timed | not timed | 6407.59 ± 15.8% | 31.49 ± 5.2% | not timed | not timed | 7562.46 ± 5.0% | | 1.01 | 1.19 | 241.97 |
| imported/sherlock/name-alt4-casei | 4254 | 3107.64 ± 4.8% | not timed | not timed | 3269.82 ± 0.5% | 17.36 ± 53.4% | not timed | not timed | 3103.70 ± 10.8% | | 1.00 | 0.95 | 179.05 |
| imported/sherlock/name-alt5 | 4028 | 9760.31 ± 5.1% | not timed | not timed | 6575.48 ± 0.8% | 22.16 ± 0.8% | not timed | not timed | 9770.90 ± 0.9% | | 1.00 | 1.48 | 440.46 |
| imported/sherlock/name-alt5-casei | 4104 | 4841.82 ± 4.9% | not timed | not timed | 2283.90 ± 0.8% | 12.64 ± 1.0% | not timed | not timed | 4832.40 ± 11.2% | | 1.00 | 2.12 | 382.96 |
| imported/sherlock/no-match-uncommon | 0 | 28794.87 ± 0.3% | not timed | not timed | 24529.67 ± 0.2% | 36274.45 ± 0.3% | not timed | not timed | 28782.21 ± 0.5% | | 1.00 | 1.17 | 0.79 |
| imported/sherlock/no-match-common | 0 | 28481.03 ± 2.4% | not timed | not timed | 24514.16 ± 2.8% | 1556.97 ± 0.5% | not timed | not timed | 28498.20 ± 0.4% | | 1.00 | 1.16 | 18.29 |
| imported/sherlock/no-match-really-common | 0 | 24775.47 ± 1.3% | not timed | not timed | 23606.19 ± 3.1% | 1548.62 ± 0.3% | not timed | not timed | 24827.13 ± 0.9% | | 1.00 | 1.05 | 16.00 |
| imported/sherlock/the-lower | 21654 | 2160.05 ± 1.6% | not timed | not timed | 1880.25 ± 0.4% | 227.58 ± 19.1% | not timed | not timed | 2157.90 ± 1.2% | | 1.00 | 1.15 | 9.49 |
| imported/sherlock/the-upper | 2223 | 14425.92 ± 0.8% | not timed | not timed | 15797.94 ± 2.9% | 2567.54 ± 3.4% | not timed | not timed | 14455.45 ± 1.2% | | 1.00 | 0.91 | 5.62 |
| imported/sherlock/the-casei | 23961 | 1999.37 ± 1.6% | not timed | not timed | 1118.35 ± 0.5% | 35.17 ± 36.9% | not timed | not timed | 2002.18 ± 2.3% | | 1.00 | 1.79 | 56.84 |
| imported/sherlock/everything-greedy | 581881 | 253.40 ± 1.9% | not timed | not timed | 145.18 ± 0.6% | 25.18 ± 30.5% | not timed | not timed | 253.90 ± 0.4% | | 1.00 | 1.75 | 10.06 |
| imported/sherlock/everything-greedy-nl | 594933 | 413.79 ± 0.4% | not timed | not timed | 182.19 ± 0.5% | 30.04 ± 0.7% | not timed | not timed | 414.18 ± 0.1% | | 1.00 | 2.27 | 13.77 |
| imported/sherlock/letters | 447175 | 51.26 ± 7.0% | not timed | not timed | 32.87 ± 0.3% | 4.49 ± 4.5% | not timed | not timed | 51.42 ± 7.1% | | 1.00 | 1.56 | 11.41 |
| imported/sherlock/letters-upper | 14180 | 358.26 ± 12.5% | not timed | not timed | 310.02 ± 0.4% | 25.06 ± 20.7% | not timed | not timed | 361.94 ± 2.1% | | 0.99 | 1.16 | 14.30 |
| imported/sherlock/letters-lower | 432995 | 51.75 ± 2.2% | not timed | not timed | 33.53 ± 0.5% | 4.88 ± 32.5% | not timed | not timed | 51.82 ± 0.5% | | 1.00 | 1.54 | 10.60 |
| imported/sherlock/words | 447639 | 99.67 ± 1.6% | not timed | not timed | 72.15 ± 0.7% | 10.21 ± 24.2% | not timed | not timed | 99.60 ± 1.4% | | 1.00 | 1.38 | 9.76 |
| imported/sherlock/before-holmes | 4073 | 9943.46 ± 1.4% | not timed | not timed | 11286.25 ± 2.5% | 21.36 ± 4.9% | not timed | not timed | 9963.82 ± 1.7% | | 1.00 | 0.88 | 465.48 |
| imported/sherlock/before-after-holmes | 2593 | 9448.08 ± 1.4% | not timed | not timed | 12036.75 ± 1.4% | 21.42 ± 2.2% | not timed | not timed | 9462.54 ± 2.3% | | 1.00 | 0.78 | 441.09 |
| imported/sherlock/holmes-cochar-watson | 150 | 7279.09 ± 1.0% | not timed | not timed | 5589.41 ± 4.4% | 31.81 ± 0.3% | not timed | not timed | 7261.96 ± 1.2% | | 1.00 | 1.30 | 228.83 |
| imported/sherlock/holmes-coword-watson | 14309 | 1008.84 ± 0.6% | not timed | not timed | 1000.48 ± 0.5% | 6.39 ± 0.4% | not timed | not timed | 1006.04 ± 0.5% | | 1.00 | 1.01 | 157.79 |
| imported/sherlock/quotes | 14437 | 1218.37 ± 1.6% | not timed | not timed | 1584.39 ± 4.1% | 30.91 ± 1.7% | not timed | not timed | 1218.16 ± 0.6% | | 1.00 | 0.77 | 39.41 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20559.65 ± 1.4% | not timed | not timed | 19827.22 ± 7.9% | 36.86 ± 1.0% | not timed | not timed | 20513.36 ± 1.8% | | 1.00 | 1.04 | 557.77 |
| imported/sherlock/word-ending-n | 35297 | 375.46 ± 0.9% | not timed | not timed | 334.21 ± 0.2% | 20.55 ± 0.5% | not timed | not timed | 375.71 ± 1.5% | | 1.00 | 1.12 | 18.27 |
| imported/sherlock/repeated-class-negation | 2130 | 10964.86 ± 2.4% | not timed | not timed | 14216.44 ± 2.3% | 9.34 ± 0.4% | not timed | not timed | 11118.83 ± 3.9% | | 0.99 | 0.77 | 1173.86 |
| imported/sherlock/ing-suffix | 20547 | 458.66 ± 1.0% | not timed | not timed | 420.47 ± 1.5% | 25.30 ± 1.6% | not timed | not timed | 460.10 ± 0.5% | | 1.00 | 1.09 | 18.13 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1338.56 ± 7.3% | not timed | not timed | 2050.78 ± 5.4% | 16.61 ± 43.5% | not timed | not timed | 1345.98 ± 0.9% | | 0.99 | 0.65 | 80.59 |
| opt/accelerate/whole-line | 239963 | 427.19 ± 1.7% | not timed | not timed | 339.56 ± 0.8% | 85.01 ± 14.6% | not timed | not timed | 427.64 ± 1.2% | | 1.00 | 1.26 | 5.03 |
| opt/accelerate/non-dna | 16745 | 411.72 ± 0.4% | not timed | not timed | 387.06 ± 2.1% | 28.79 ± 66.6% | not timed | not timed | 411.56 ± 1.5% | | 1.00 | 1.06 | 14.30 |
| opt/backtrack/words-english | 40536 | 108.98 ± 11.0% | not timed | not timed | 95.50 ± 0.5% | 15.60 ± 7.2% | not timed | not timed | 108.62 ± 9.2% | | 1.00 | 1.14 | 6.99 |
| opt/fixed-length/too-small-ascii | 0 | 1064.41 ± 1.7% | not timed | not timed | 798.93 ± 1.2% | 103.58 ± 1.1% | not timed | not timed | 1066.93 ± 1.4% | | 1.00 | 1.33 | 10.28 |
| opt/fixed-length/too-big-ascii | 0 | 9112.47 ± 3.2% | not timed | not timed | 6478.29 ± 8.3% | 128.38 ± 9.0% | not timed | not timed | 9130.62 ± 2.3% | | 1.00 | 1.41 | 70.98 |
| opt/fixed-length/go33484-1 | 0 | 1757223.75 ± 1.8% | not timed | not timed | 1250723.07 ± 1.5% | 69936.56 ± 1.5% | not timed | not timed | 1752844.31 ± 5.3% | | 1.00 | 1.40 | 25.13 |
| opt/fixed-length/go33484-2 | 0 | 1756101.30 ± 1.9% | not timed | not timed | 1252023.27 ± 1.3% | 36207.47 ± 0.8% | not timed | not timed | 1760929.32 ± 0.3% | | 1.00 | 1.40 | 48.50 |
| opt/fixed-length/go33484-3 | 0 | 174519.90 ± 3.2% | not timed | not timed | 125047.38 ± 0.9% | 848.78 ± 0.7% | not timed | not timed | 175708.63 ± 1.0% | | 0.99 | 1.40 | 205.61 |
| opt/literal-alt/one-pattern | 1 | 512.15 ± 1.7% | not timed | not timed | 503.60 ± 1.0% | 0.35 ± 0.2% | not timed | not timed | 512.30 ± 2.5% | | 1.00 | 1.02 | 1463.49 |
| opt/onepass/fn-predicate | 916 | 362.82 ± 0.9% | not timed | not timed | 341.80 ± 1.5% | 186.26 ± 32.5% | not timed | not timed | 362.84 ± 1.1% | | 1.00 | 1.06 | 1.95 |
| opt/onepass/first-three-words-english | 35128 | 140.91 ± 9.7% | not timed | not timed | 187.69 ± 10.3% | 67.61 ± 19.3% | not timed | not timed | 140.47 ± 2.5% | | 1.00 | 0.75 | 2.08 |
| opt/prefilter/literal-english | 1 | 28225.13 ± 3.5% | not timed | not timed | 25189.14 ± 0.2% | 18345.62 ± 0.4% | not timed | not timed | 28207.63 ± 0.5% | | 1.00 | 1.12 | 1.54 |
| opt/prefilter/literal-casei-english | 1 | 22384.52 ± 2.2% | not timed | not timed | 9051.34 ± 0.1% | 29.31 ± 1.0% | not timed | not timed | 22454.30 ± 0.3% | | 1.00 | 2.47 | 763.82 |
| opt/prefilter/literal-russian | 1 | 29127.04 ± 3.3% | not timed | not timed | 25256.59 ± 7.6% | 1636.83 ± 11.5% | not timed | not timed | 29127.11 ± 2.8% | | 1.00 | 1.15 | 17.79 |
| opt/prefilter/literal-casei-russian | 1 | 16534.68 ± 0.2% | not timed | not timed | 7160.80 ± 1.4% | 31.93 ± 1.5% | not timed | not timed | 16502.86 ± 0.4% | | 1.00 | 2.31 | 517.82 |
| opt/prefilter/rust-functions | 948 | 9770.12 ± 0.8% | not timed | not timed | 8700.51 ± 1.2% | 1600.11 ± 9.0% | not timed | not timed | 9709.81 ± 2.2% | | 1.01 | 1.12 | 6.11 |
| opt/reverse-anchored/word-end | 1 | 31697930.18 ± 1.5% | not timed | not timed | 29172905.53 ± 11.1% | 49.21 ± 1.0% | not timed | not timed | 31792239.30 ± 1.9% | | 1.00 | 1.09 | 644121.27 |
| opt/reverse-inner/holmes | 2593 | 9433.89 ± 3.3% | not timed | not timed | 11941.86 ± 0.6% | 21.67 ± 0.5% | not timed | not timed | 9366.98 ± 5.2% | | 1.01 | 0.79 | 435.25 |
| opt/reverse-inner/email | 47 | 27380.35 ± 0.8% | not timed | not timed | 28087.50 ± 0.6% | 29.66 ± 2.7% | not timed | not timed | 27551.93 ± 1.1% | | 0.99 | 0.97 | 923.26 |
| opt/reverse-inner/factored-prefix | 3542 | 486.61 ± 0.8% | not timed | not timed | 481.52 ± 0.4% | 11.32 ± 2.2% | not timed | not timed | 486.76 ± 0.2% | | 1.00 | 1.01 | 43.00 |
| opt/reverse-inner/no-quadratic-backward | 0 | 17025.19 ± 0.4% | not timed | not timed | 494.50 ± 0.2% | 68.99 ± 1.5% | not timed | not timed | 17010.97 ± 1.0% | | 1.00 | 34.43 | 246.78 |
| opt/reverse-inner/no-quadratic-forward | 0 | 575.32 ± 4.9% | not timed | not timed | 227.95 ± 0.1% | 24.97 ± 0.4% | not timed | not timed | 574.23 ± 5.1% | | 1.00 | 2.52 | 23.04 |
| opt/reverse-suffix/holmes | 4073 | 9909.20 ± 0.6% | not timed | not timed | 11239.28 ± 0.6% | 21.70 ± 0.7% | not timed | not timed | 9996.86 ± 1.1% | | 0.99 | 0.88 | 456.65 |
| opt/reverse-suffix/no-quadratic | 0 | 17074.59 ± 6.4% | not timed | not timed | 494.54 ± 0.8% | 68.33 ± 2.3% | not timed | not timed | 17063.65 ± 0.4% | | 1.00 | 34.53 | 249.88 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.15 ± 2.1% | not timed | not timed | 162.85 ± 2.9% | 13.23 ± 26.3% | not timed | not timed | 159.25 ± 3.3% | | 1.00 | 0.98 | 12.03 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 154.56 ± 12.6% | not timed | not timed | 165.01 ± 1.2% | 12.91 ± 13.7% | not timed | not timed | 159.26 ± 2.1% | | 0.97 | 0.94 | 11.98 |
| reported/i1095-word-repetition/unicode-search | 512 | 118.09 ± 64.0% | not timed | not timed | 0.46 ± 0.5% | 101.64 ± 0.3% | not timed | not timed | 118.81 ± 64.3% | | 0.99 | 256.25 | 1.16 |
| reported/i1095-word-repetition/ascii-search | 256 | 262.86 ± 0.2% | not timed | not timed | 246.15 ± 0.3% | 90.86 ± 16.6% | not timed | not timed | 261.39 ± 2.6% | | 1.01 | 1.07 | 2.89 |
| reported/i13-subset-regex/original-ascii | 4094 | 7704.27 ± 2.1% | not timed | not timed | 3385.49 ± 0.6% | 9.56 ± 0.3% | not timed | not timed | 7790.71 ± 1.9% | | 0.99 | 2.28 | 806.03 |
| reported/i13-subset-regex/original-unicode | 4094 | 7646.60 ± 2.3% | not timed | not timed | 190.57 ± 2.0% | 9.53 ± 0.3% | not timed | not timed | 7701.32 ± 2.0% | | 0.99 | 40.12 | 802.33 |
| reported/i13-subset-regex/big-ascii | 1955 | 7254.45 ± 2.3% | not timed | not timed | 49.80 ± 3.1% | 8.32 ± 0.8% | not timed | not timed | 7262.25 ± 3.6% | | 1.00 | 145.67 | 871.45 |
| reported/i13-subset-regex/big-unicode | 1955 | 7255.58 ± 1.8% | not timed | not timed | 8.87 ± 54.8% | 8.35 ± 0.3% | not timed | not timed | 7275.07 ± 2.2% | | 1.00 | 818.06 | 869.07 |
| reported/i13-subset-regex/huge-ascii | 55 | 6809.98 ± 2.1% | not timed | not timed | 8.53 ± 0.3% | 7.88 ± 0.2% | not timed | not timed | 6815.42 ± 1.7% | | 1.00 | 798.64 | 864.65 |
| reported/i13-subset-regex/huge-unicode | 55 | 6750.39 ± 2.3% | not timed | not timed | 8.56 ± 0.4% | 7.87 ± 1.0% | not timed | not timed | 6772.50 ± 2.0% | | 1.00 | 788.24 | 857.81 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.72 ± 0.3% | not timed | not timed | 8.56 ± 0.4% | 7.89 ± 0.4% | not timed | not timed | 6.02 ± 0.8% | | 0.95 | 0.67 | 0.73 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.74 ± 0.4% | not timed | not timed | 8.57 ± 0.6% | 7.85 ± 0.9% | not timed | not timed | 6.02 ± 0.4% | | 0.95 | 0.67 | 0.73 |
| reported/i787-keywords/ascii | 5674 | 438.58 ± 3.1% | not timed | not timed | 112.14 ± 0.4% | 6.35 ± 0.7% | not timed | not timed | 445.21 ± 2.9% | | 0.99 | 3.91 | 69.11 |
| reported/i787-keywords/opt-ascii | 5674 | 440.62 ± 2.3% | not timed | not timed | 231.63 ± 0.5% | 10.03 ± 0.9% | not timed | not timed | 443.63 ± 2.1% | | 0.99 | 1.90 | 43.94 |
| slow/quadratic-regex-1x | 100 | 7.02 ± 0.6% | not timed | not timed | 5.29 ± 7.0% | 0.05 ± 1.0% | not timed | not timed | 7.03 ± 0.4% | | 1.00 | 1.33 | 144.82 |
| slow/quadratic-regex-2x | 199 | 3.08 ± 5.3% | not timed | not timed | 2.59 ± 0.2% | 0.01 ± 0.4% | not timed | not timed | 3.08 ± 5.0% | | 1.00 | 1.19 | 246.99 |
| slow/quadratic-haystack-1x | 100 | 23.21 ± 10.4% | not timed | not timed | 10.55 ± 0.2% | 0.89 ± 13.0% | not timed | not timed | 23.14 ± 2.7% | | 1.00 | 2.20 | 25.97 |
| slow/quadratic-haystack-2x | 200 | 21.10 ± 2.6% | not timed | not timed | 5.14 ± 2.0% | 0.54 ± 18.6% | not timed | not timed | 21.10 ± 0.8% | | 1.00 | 4.11 | 39.24 |
| unicode/codepoints/any-one | 1112064 | 297.82 ± 1.3% | not timed | not timed | 239.01 ± 3.1% | 14.59 ± 5.0% | not timed | not timed | 297.77 ± 0.7% | | 1.00 | 1.25 | 20.41 |
| unicode/codepoints/any-all | 4382592 | 223.50 ± 0.9% | not timed | not timed | 224.59 ± 0.3% | 105.04 ± 1.1% | not timed | not timed | 224.97 ± 0.3% | | 0.99 | 1.00 | 2.13 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.43 ± 0.7% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 494.93 ± 0.1% | not timed | not timed | 493.58 ± 0.9% | 142.52 ± 1.7% | not timed | not timed | 494.76 ± 0.4% | | 1.00 | 1.00 | 3.47 |
| unicode/overlapping-words/ascii | 6156 | 33.17 ± 1.0% | not timed | not timed | 39.40 ± 0.4% | 3.93 ± 2.3% | not timed | not timed | 33.02 ± 1.1% | | 1.00 | 0.84 | 8.45 |
| unicode/overlapping-words/english | 6156 | 19.05 ± 7.0% | not timed | not timed | 2.93 ± 0.4% | 2.23 ± 0.4% | not timed | not timed | 16.12 ± 1.0% | | 1.18 | 6.49 | 8.54 |
| unicode/overlapping-words/russian | 5710 | 6.25 ± 8.3% | not timed | not timed | 2.05 ± 3.9% | 5.34 ± 8.9% | not timed | not timed | 4.41 ± 1.5% | | 1.42 | 3.04 | 1.17 |
| unicode/word/boundary-any-english | 450561 | 103.57 ± 1.3% | not timed | not timed | 71.53 ± 1.0% | 10.79 ± 21.7% | not timed | not timed | 103.51 ± 5.9% | | 1.00 | 1.45 | 9.60 |
| unicode/word/boundary-long-english | 3466 | 496.62 ± 0.2% | not timed | not timed | 485.08 ± 0.5% | 28.45 ± 2.4% | not timed | not timed | 496.25 ± 1.1% | | 1.00 | 1.02 | 17.45 |
| unicode/word/around-holmes-english | 27 | 27110.43 ± 0.4% | not timed | not timed | 25043.72 ± 0.9% | 19.29 ± 0.3% | not timed | not timed | 27125.50 ± 2.9% | | 1.00 | 1.08 | 1405.58 |
| wild/bibleref/long | 874 | 464.77 ± 1.3% | not timed | not timed | 471.66 ± 0.2% | 7.13 ± 0.8% | not timed | not timed | 464.83 ± 0.4% | | 1.00 | 0.99 | 65.20 |
| wild/bibleref/short | 30 | 22.70 ± 3.0% | not timed | not timed | 30.71 ± 0.3% | 13.04 ± 13.3% | not timed | not timed | 21.45 ± 4.8% | | 1.06 | 0.74 | 1.74 |
| wild/bibleref/line | 874 | 408.73 ± 0.1% | not timed | not timed | 224.87 ± 0.5% | 7.95 ± 1.2% | not timed | not timed | 408.63 ± 0.3% | | 1.00 | 1.82 | 51.43 |
| wild/caddy/caddy | 6 | 374.86 ± 1.3% | not timed | not timed | 229.39 ± 0.2% | 63.15 ± 18.0% | not timed | not timed | 372.08 ± 12.5% | | 1.01 | 1.63 | 5.94 |
| wild/dot-star-capture/rust-src-tools | 6 | 955.77 ± 16.6% | not timed | not timed | 282.77 ± 1.5% | 13.24 ± 1.5% | not timed | not timed | 995.21 ± 8.0% | | 0.96 | 3.38 | 72.17 |
| wild/ruff/noqa | 84 | 436.59 ± 0.3% | not timed | not timed | 436.64 ± 7.9% | 19.04 ± 2.4% | not timed | not timed | 436.39 ± 0.5% | | 1.00 | 1.00 | 22.93 |
| wild/ruff/unnecessary-coding-comment | 16 | 867.09 ± 0.8% | not timed | not timed | 563.93 ± 0.3% | 119.52 ± 11.6% | not timed | not timed | 866.60 ± 0.7% | | 1.00 | 1.54 | 7.25 |
| wild/ruff/string-quote-prefix | 2972 | 1183.42 ± 3.3% | not timed | not timed | 457.03 ± 3.7% | 262.83 ± 26.9% | not timed | not timed | 1187.55 ± 2.9% | | 1.00 | 2.59 | 4.50 |
| wild/ruff/space-around-operator | 1224378 | 194.01 ± 1.7% | not timed | not timed | 190.33 ± 0.2% | 16.12 ± 1.5% | not timed | not timed | 194.34 ± 2.0% | | 1.00 | 1.02 | 12.03 |
| wild/ruff/shebang | 282 | 871.68 ± 0.6% | not timed | not timed | 335.01 ± 5.4% | 101.02 ± 12.1% | not timed | not timed | 870.47 ± 0.9% | | 1.00 | 2.60 | 8.63 |
| wild/rustsec-cargo-audit/original-unix | 471 | 12540.67 ± 5.8% | not timed | not timed | 13980.92 ± 6.7% | 6043.21 ± 6.8% | not timed | not timed | 12537.05 ± 6.4% | | 1.00 | 0.90 | 2.08 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12035.76 ± 0.8% | not timed | not timed | 13497.37 ± 0.5% | 5656.63 ± 1.1% | not timed | not timed | 12047.13 ± 0.2% | | 1.00 | 0.89 | 2.13 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12326.00 ± 1.1% | not timed | not timed | 13698.67 ± 0.7% | 5822.42 ± 0.7% | not timed | not timed | 12329.16 ± 0.9% | | 1.00 | 0.90 | 2.12 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 10841.22 ± 2.1% | not timed | not timed | 13718.87 ± 0.5% | 5981.25 ± 1.2% | not timed | not timed | 10883.58 ± 1.4% | | 1.00 | 0.79 | 1.81 |
| wild/url/search | 234965 | 366.77 ± 3.1% | not timed | not timed | 55.30 ± 0.9% | 1.99 ± 0.6% | not timed | not timed | 367.78 ± 2.7% | | 1.00 | 6.63 | 184.45 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 2.0% | not timed | not timed | 0.01 ± 1.5% | 0.01 ± 19.3% | not timed | not timed | 0.02 ± 1.7% | | 0.99 | 3.27 | 4.10 |
| dictionary/compile/english-15 | 1 | 0.28 ± 18.9% | not timed | not timed | 0.06 ± 1.3% | 0.09 ± 12.0% | not timed | not timed | 0.28 ± 5.5% | | 1.00 | 4.32 | 2.95 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.17 ± 3.6% | not timed | not timed | 0.02 ± 6.8% | 28.94 ± 12.3% | not timed | not timed | 0.18 ± 32.6% | | 0.98 | 10.07 | 0.0060 |
| reported/i1095-word-repetition/ascii-compile | 1 | 34.43 ± 3.1% | not timed | not timed | 11.75 ± 0.5% | 53.83 ± 23.9% | not timed | not timed | 33.71 ± 2.7% | | 1.02 | 2.93 | 0.64 |
| reported/i787-keywords/compile | 1 | 32.71 ± 4.2% | not timed | not timed | 1.69 ± 1.0% | 15.57 ± 35.0% | not timed | not timed | 33.12 ± 4.6% | | 0.99 | 19.31 | 2.10 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 403.62 ± 5.3% | not timed | not timed | 121.66 ± 4.7% | 524.83 ± 10.3% | not timed | not timed | 401.00 ± 5.5% | | 1.01 | 3.32 | 0.77 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 47.95 ± 8.2% | not timed | not timed | 3.59 ± 2.2% | 38.28 ± 29.0% | not timed | not timed | 49.52 ± 21.5% | | 0.97 | 13.35 | 1.25 |
| unicode/compile/one-letter | 53 | 5.88 ± 3.7% | not timed | not timed | 4.59 ± 0.4% | 52.24 ± 5.0% | not timed | not timed | 5.91 ± 4.4% | | 0.99 | 1.28 | 0.11 |
| unicode/compile/fifty-letters | 1 | 0.85 ± 18.5% | not timed | not timed | 0.10 ± 0.6% | 55.08 ± 15.9% | not timed | not timed | 0.87 ± 4.6% | | 0.97 | 8.46 | 0.0154 |
| unicode/compile/fifty-letters-ascii | 1 | 187.33 ± 2.8% | not timed | not timed | 52.44 ± 0.2% | 190.83 ± 34.7% | not timed | not timed | 187.38 ± 1.7% | | 1.00 | 3.57 | 0.98 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 426.05 ± 2.8% | not timed | not timed | 38.41 ± 0.5% | 597.63 ± 27.6% | not timed | not timed | 428.57 ± 4.5% | | 0.99 | 11.09 | 0.71 |
| unicode/compile/match-every-line-ascii | 4 | 748.94 ± 3.9% | not timed | not timed | 144.70 ± 2.1% | 610.37 ± 28.8% | not timed | not timed | 756.02 ± 4.1% | | 0.99 | 5.18 | 1.23 |
| unicode/compile/negated-class-matches-codepoint | 1 | 357.34 ± 3.4% | not timed | not timed | 41.63 ± 0.7% | 1101.80 ± 3.7% | not timed | not timed | 363.17 ± 1.1% | | 0.98 | 8.58 | 0.32 |
| wild/bibleref/compile | 3 | 4.83 ± 26.5% | not timed | not timed | 1.78 ± 0.8% | 27.07 ± 12.6% | not timed | not timed | 5.13 ± 11.1% | | 0.94 | 2.72 | 0.18 |
| wild/url/compile | 1 | 0.54 ± 3.0% | not timed | not timed | 0.13 ± 0.8% | 0.38 ± 35.8% | not timed | not timed | 0.55 ± 21.3% | | 0.98 | 4.03 | 1.43 |

