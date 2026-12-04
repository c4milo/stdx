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
| literal: a word | 217 | 18286.78 ± 0.7% | 10577.03 ± 0.7% | 28.39 ± 0.8% | 17432.13 ± 1.8% | 9063.74 ± 8.0% | 17.27 ± 0.4% | 86.11 ± 0.3% | 18378.47 ± 1.3% | 1.73 | 1.00 | 1.05 | 2.02 |
| literal: a word that is not there | 0 | 20556.53 ± 1.0% | 9756.67 ± 1.2% | 28.58 ± 0.3% | 18850.90 ± 0.6% | 27472.48 ± 2.9% | 16.95 ± 0.2% | 82.48 ± 0.2% | 20439.23 ± 0.9% | 2.11 | 1.01 | 1.09 | 0.75 |
| literal: one of four words | 661 | 6313.56 ± 0.3% | 1769.88 ± 0.6% | 15.40 ± 0.3% | 3923.06 ± 0.2% | 21.84 ± 0.1% | 5.36 ± 0.2% | 6.73 ± 0.3% | 6342.35 ± 1.0% | 3.57 | 1.00 | 1.61 | 289.06 |
| literal: a word in any case | 217 | 13990.03 ± 0.4% | 1900.44 ± 0.6% | 21.59 ± 0.2% | 3938.68 ± 0.4% | 37.89 ± 0.5% | refused | differs | 14025.62 ± 0.6% | 7.36 | 1.00 | 3.55 | 369.20 |
| literal: an href attribute | 33 | 15245.12 ± 1.4% | 615.74 ± 0.1% | 26.53 ± 0.3% | 16411.61 ± 0.7% | 2244.11 ± 0.4% | 12.99 ± 0.2% | 75.47 ± 0.7% | 15272.80 ± 1.7% | 24.76 | 1.00 | 0.93 | 6.79 |
| literal: a word, second text | 123 | 19060.92 ± 0.8% | 4542.72 ± 0.6% | 27.98 ± 0.3% | 18137.51 ± 1.1% | 7575.59 ± 5.5% | 20.07 ± 0.4% | 70.24 ± 0.3% | 19189.62 ± 2.0% | 4.20 | 0.99 | 1.05 | 2.52 |
| class: two capitalized words | 1331 | 1150.63 ± 0.4% | 606.30 ± 0.3% | 26.39 ± 0.4% | 583.05 ± 0.4% | 40.41 ± 12.1% | 14.59 ± 0.2% | 68.85 ± 0.2% | 1146.79 ± 1.1% | 1.90 | 1.00 | 1.97 | 28.48 |
| class: a word that ends in ing | 3399 | 575.88 ± 0.2% | 577.96 ± 0.3% | 18.56 ± 0.2% | 545.46 ± 0.4% | 29.47 ± 7.2% | 8.10 ± 0.1% | 18.42 ± 2.5% | 579.17 ± 0.2% | 1.00 | 0.99 | 1.06 | 19.54 |
| class: a word in capitals | 2332 | 1524.13 ± 0.3% | 608.23 ± 0.3% | 27.82 ± 0.4% | 570.47 ± 0.2% | 43.37 ± 16.4% | 17.11 ± 0.2% | 83.80 ± 0.2% | 1527.59 ± 0.7% | 2.51 | 1.00 | 2.67 | 35.14 |
| class: a number | 8288 | 2592.86 ± 0.3% | 837.02 ± 0.3% | 27.67 ± 0.2% | 1718.44 ± 0.3% | 40.67 ± 12.8% | 0.54 ± 0.5% | 57.38 ± 0.2% | 2594.45 ± 0.3% | 3.10 | 1.00 | 1.51 | 63.75 |
| class: two capitalized words, second text | 5359 | 523.84 ± 0.3% | 529.72 ± 0.2% | 23.91 ± 0.1% | 483.02 ± 0.2% | 34.93 ± 6.8% | 17.05 ± 0.3% | 63.96 ± 0.2% | 522.37 ± 0.3% | 0.99 | 1.00 | 1.08 | 15.00 |
| other: a word between two words | 6104 | 776.82 ± 0.3% | 600.70 ± 0.2% | 24.18 ± 0.5% | 732.43 ± 0.3% | 108.63 ± 20.5% | 11.09 ± 0.3% | 69.65 ± 0.2% | 777.67 ± 0.3% | 1.29 | 1.00 | 1.06 | 7.15 |
| other: a number before a unit, second text | 1481 | 6074.68 ± 0.4% | 1127.16 ± 0.1% | 26.84 ± 0.2% | 5620.51 ± 0.9% | 40.55 ± 0.3% | 18.07 ± 0.2% | 67.37 ± 0.2% | 6064.50 ± 0.4% | 5.39 | 1.00 | 1.08 | 149.80 |
| other: a heading's start tag | 110 | 13668.38 ± 1.2% | 747.41 ± 0.1% | 27.42 ± 0.4% | 1699.44 ± 0.8% | 1573.88 ± 3.2% | 16.00 ± 0.3% | 89.73 ± 0.5% | 13711.69 ± 1.0% | 18.29 | 1.00 | 8.04 | 8.68 |
| other: a whole word | 217 | 15606.67 ± 1.0% | 606.21 ± 0.2% | 28.79 ± 0.2% | 14101.45 ± 1.5% | 49.21 ± 0.5% | 13.11 ± 0.1% | 56.23 ± 0.2% | 15677.75 ± 1.2% | 25.74 | 1.00 | 1.11 | 317.12 |
| other: a line's first word, second text | 3716 | 2546.23 ± 0.9% | 596.33 ± 0.4% | 30.48 ± 0.2% | 1716.26 ± 1.0% | 62.05 ± 7.0% | refused | refused | 2554.02 ± 1.0% | 4.27 | 1.00 | 1.48 | 41.03 |
| other: fourteen octets before an x | 87 | 21031.24 ± 2.9% | 223.56 ± 0.7% | 7.51 ± 0.2% | 3934.81 ± 0.4% | 10.62 ± 0.2% | differs | 17.86 ± 0.1% | 20917.07 ± 3.2% | 94.07 | 1.01 | 5.34 | 1980.41 |
| other: a Greek word | 21815 | 526.02 ± 0.3% | 419.38 ± 0.2% | 38.07 ± 0.3% | 286.18 ± 0.2% | 47.29 ± 10.3% | differs | refused | 527.88 ± 0.8% | 1.25 | 1.00 | 1.84 | 11.12 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.54 ± 0.3% | 29.61 ± 0.2% | 1.01 ± 0.1% | 19.66 ± 0.1% | 2.76 ± 1.0% | differs | 4.03 ± 0.3% | 29.61 ± 0.2% | 1.00 | 1.00 | 1.50 | 10.72 |
| a UUID | 32895 | 24.19 ± 0.2% | 24.12 ± 0.2% | 0.83 ± 0.1% | 15.23 ± 0.2% | 3.11 ± 0.3% | 0.73 ± 0.3% | 3.62 ± 0.4% | 24.11 ± 0.1% | 1.00 | 1.00 | 1.59 | 7.78 |
| an IPv4 address | 33176 | 37.63 ± 0.2% | 39.03 ± 0.2% | 2.30 ± 0.1% | 29.13 ± 0.1% | 6.60 ± 0.3% | differs | 4.14 ± 0.3% | 39.03 ± 0.2% | 0.96 | 0.96 | 1.29 | 5.70 |
| a date and time | 32954 | 34.08 ± 0.3% | 34.05 ± 0.2% | 1.61 ± 0.3% | 21.48 ± 0.1% | 7.03 ± 0.2% | 1.25 ± 0.1% | 7.14 ± 0.2% | 34.01 ± 0.1% | 1.00 | 1.00 | 1.59 | 4.85 |
| a field path | 32606 | 32.82 ± 0.4% | 32.89 ± 1.5% | 1.14 ± 0.2% | 23.26 ± 0.1% | 3.48 ± 0.8% | differs | 2.95 ± 0.1% | 32.90 ± 0.7% | 1.00 | 1.00 | 1.41 | 9.43 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.02 ± 0.6% | 10.99 ± 0.3% | 11.03 ± 0.4% | 11.41 ± 0.1% | 4.90 ± 0.9% | 0.93 ± 0.5% | none | 11.00 ± 0.3% | 1.00 | 1.00 | 0.97 | 2.25 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 222.25 ± 0.1% | 222.24 ± 0.2% | 262.63 ± 0.4% | 86.00 ± 0.5% | 215.21 ± 2.1% | 472.91 ± 1.6% | 3814.70 ± 1.5% | 222.33 ± 0.3% | 1.00 | 1.00 | 2.58 | 1.03 |
| a UUID | 62 | 153.12 ± 0.5% | 153.20 ± 0.3% | 170.94 ± 0.3% | 46.00 ± 0.5% | 96.03 ± 1.4% | 182.41 ± 1.3% | 4339.11 ± 0.9% | 153.13 ± 0.3% | 1.00 | 1.00 | 3.33 | 1.59 |
| an IPv4 address | 29 | 409.41 ± 0.4% | 409.83 ± 0.4% | 568.25 ± 0.8% | 76.84 ± 0.8% | 126.24 ± 1.7% | 293.03 ± 1.4% | 7654.14 ± 0.4% | 408.33 ± 0.4% | 1.00 | 1.00 | 5.33 | 3.24 |
| a date and time | 56 | 280.01 ± 0.1% | 279.95 ± 0.5% | 344.87 ± 0.3% | 71.67 ± 1.6% | 131.90 ± 2.4% | 317.28 ± 1.1% | 4919.79 ± 0.8% | 280.02 ± 0.4% | 1.00 | 1.00 | 3.91 | 2.12 |
| a field path | 39 | 224.18 ± 1.2% | 224.40 ± 0.3% | 265.33 ± 0.3% | 80.24 ± 1.3% | 196.04 ± 14.6% | 481.47 ± 2.2% | 4868.96 ± 2.6% | 224.57 ± 0.3% | 1.00 | 1.00 | 2.79 | 1.14 |
| literal: a word | 7 | 565.55 ± 0.4% | 605.81 ± 0.5% | 1031.93 ± 0.6% | 507.64 ± 0.2% | 610.44 ± 1.9% | 917.37 ± 0.6% | 30774.98 ± 0.2% | 566.41 ± 0.3% | 0.93 | 1.00 | 1.11 | 0.93 |
| literal: a word that is not there | 8 | 537.16 ± 0.5% | 575.70 ± 0.7% | 961.56 ± 0.5% | 463.92 ± 0.3% | 583.58 ± 3.1% | 879.60 ± 0.8% | 29584.77 ± 0.1% | 537.80 ± 0.4% | 0.93 | 1.00 | 1.16 | 0.92 |
| literal: one of four words | 26 | 232.28 ± 0.6% | 351.00 ± 0.5% | 463.53 ± 0.8% | 49.59 ± 1.0% | 234.75 ± 2.7% | 353.89 ± 0.7% | 16001.94 ± 0.2% | 232.26 ± 0.2% | 0.66 | 1.00 | 4.68 | 0.99 |
| literal: a word in any case | 11 | 427.47 ± 0.4% | 453.54 ± 0.2% | 654.50 ± 0.1% | 15.74 ± 0.3% | 629.45 ± 2.4% | refused | 23641.02 ± 0.3% | 427.13 ± 0.2% | 0.94 | 1.00 | 27.16 | 0.68 |
| literal: an href attribute | 12 | 299.65 ± 0.3% | 307.88 ± 0.4% | 390.26 ± 0.9% | 45.39 ± 0.5% | 480.87 ± 0.5% | 776.57 ± 2.3% | 22351.90 ± 0.2% | 299.44 ± 0.4% | 0.97 | 1.00 | 6.60 | 0.62 |
| literal: a word, second text | 10 | 494.72 ± 0.4% | 537.89 ± 0.4% | 854.24 ± 0.7% | 424.58 ± 0.2% | 522.73 ± 2.0% | 811.76 ± 0.4% | 27719.59 ± 0.2% | 493.95 ± 0.5% | 0.92 | 1.00 | 1.17 | 0.95 |
| class: two capitalized words | 23 | 430.49 ± 0.8% | 454.25 ± 0.7% | 657.72 ± 0.7% | 100.42 ± 0.2% | 492.74 ± 1.4% | 749.35 ± 0.4% | 6502.24 ± 0.6% | 430.50 ± 0.3% | 0.95 | 1.00 | 4.29 | 0.87 |
| class: a word that ends in ing | 9 | 531.03 ± 0.6% | 587.60 ± 0.3% | 998.45 ± 0.3% | 133.01 ± 0.5% | 737.37 ± 1.7% | 1124.65 ± 2.7% | 16130.48 ± 0.4% | 531.39 ± 0.4% | 0.90 | 1.00 | 3.99 | 0.72 |
| class: a word in capitals | 16 | 502.04 ± 0.3% | 535.68 ± 0.3% | 856.89 ± 0.3% | 135.41 ± 0.9% | 736.27 ± 2.0% | 1014.88 ± 0.8% | 8583.44 ± 0.7% | 502.29 ± 0.4% | 0.94 | 1.00 | 3.71 | 0.68 |
| class: a number | 6 | 634.26 ± 0.4% | 686.71 ± 0.3% | 1298.69 ± 0.1% | 42.05 ± 0.8% | 1373.37 ± 0.7% | 1870.65 ± 1.7% | 23339.09 ± 0.4% | 634.67 ± 0.2% | 0.92 | 1.00 | 15.08 | 0.46 |
| class: two capitalized words, second text | 23 | 429.55 ± 0.6% | 454.76 ± 0.4% | 658.22 ± 0.1% | 101.71 ± 1.3% | 487.58 ± 1.1% | 752.07 ± 0.6% | 6501.70 ± 0.7% | 430.29 ± 0.5% | 0.94 | 1.00 | 4.22 | 0.88 |
| other: a word between two words | 13 | 486.96 ± 0.4% | 503.59 ± 0.3% | 766.74 ± 0.1% | 136.17 ± 0.9% | 489.12 ± 2.2% | 804.43 ± 0.7% | 14881.35 ± 0.2% | 486.91 ± 0.5% | 0.97 | 1.00 | 3.58 | 1.00 |
| other: a number before a unit, second text | 15 | 392.29 ± 0.4% | 427.16 ± 0.6% | 611.23 ± 0.4% | 39.46 ± 0.5% | 624.95 ± 1.3% | 878.61 ± 0.3% | 15412.84 ± 0.1% | 392.44 ± 0.3% | 0.92 | 1.00 | 9.94 | 0.63 |
| other: a heading's start tag | 13 | 316.82 ± 0.6% | 321.64 ± 0.7% | 412.70 ± 0.4% | 44.20 ± 0.6% | 622.45 ± 1.4% | 862.70 ± 0.2% | 18574.15 ± 0.3% | 316.99 ± 0.4% | 0.99 | 1.00 | 7.17 | 0.51 |
| other: a whole word | 11 | 509.36 ± 0.5% | 540.20 ± 0.2% | 860.59 ± 0.3% | 120.73 ± 1.8% | 554.26 ± 2.3% | 825.08 ± 1.1% | 27411.54 ± 0.3% | 509.02 ± 0.3% | 0.94 | 1.00 | 4.22 | 0.92 |
| other: a line's first word, second text | 17 | 496.57 ± 0.5% | 525.45 ± 0.3% | 829.04 ± 0.2% | 129.23 ± 0.1% | 695.70 ± 2.4% | refused | refused | 497.69 ± 0.7% | 0.95 | 1.00 | 3.84 | 0.71 |
| other: fourteen octets before an x | 16 | 102.09 ± 0.7% | 145.54 ± 0.5% | 164.43 ± 0.6% | 14.79 ± 0.4% | 448.17 ± 9.8% | 410.76 ± 1.6% | 12960.65 ± 0.2% | 101.98 ± 0.3% | 0.70 | 1.00 | 6.90 | 0.23 |
| other: a Greek word | 8 | 454.45 ± 0.1% | 591.61 ± 0.2% | 1030.48 ± 0.1% | 58.66 ± 0.4% | 1361.97 ± 1.5% | 1791.53 ± 0.6% | refused | 454.91 ± 0.1% | 0.77 | 1.00 | 7.75 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 16817.15 ± 0.8% | not timed | not timed | 15894.16 ± 1.7% | 1942.09 ± 21.5% | not timed | not timed | 16887.24 ± 0.6% | | 1.00 | 1.06 | 8.66 |
| 01-literal/sherlock-casei-en | 522 | 11548.50 ± 4.0% | not timed | not timed | 3582.79 ± 0.2% | 32.38 ± 0.6% | not timed | not timed | 11559.05 ± 2.3% | | 1.00 | 3.22 | 356.61 |
| 01-literal/sherlock-ru | 724 | 17843.86 ± 0.8% | not timed | not timed | 17092.15 ± 1.6% | 1508.19 ± 19.8% | not timed | not timed | 17908.03 ± 0.9% | | 1.00 | 1.04 | 11.83 |
| 01-literal/sherlock-casei-ru | 746 | 6124.66 ± 3.6% | not timed | not timed | 3314.56 ± 0.6% | 31.75 ± 0.3% | not timed | not timed | 6130.18 ± 1.1% | | 1.00 | 1.85 | 192.90 |
| 01-literal/sherlock-zh | 30 | 18102.98 ± 0.6% | not timed | not timed | 18338.69 ± 1.2% | 2755.42 ± 9.5% | not timed | not timed | 18083.53 ± 0.3% | | 1.00 | 0.99 | 6.57 |
| 02-literal-alternate/sherlock-en | 714 | 6080.43 ± 0.3% | not timed | not timed | 3921.19 ± 0.2% | 16.57 ± 0.1% | not timed | not timed | 6091.64 ± 0.4% | | 1.00 | 1.55 | 367.00 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1953.18 ± 1.2% | not timed | not timed | 694.81 ± 0.3% | 11.08 ± 0.2% | not timed | not timed | 1959.80 ± 1.2% | | 1.00 | 2.81 | 176.31 |
| 02-literal-alternate/sherlock-ru | 899 | 5496.83 ± 0.4% | not timed | not timed | 3239.20 ± 0.3% | 22.56 ± 0.1% | not timed | not timed | 5517.99 ± 0.3% | | 1.00 | 1.70 | 243.62 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2039.78 ± 0.3% | not timed | not timed | 1226.52 ± 0.5% | 9.11 ± 0.2% | not timed | not timed | 2042.28 ± 0.6% | | 1.00 | 1.66 | 223.95 |
| 02-literal-alternate/sherlock-zh | 207 | 7267.15 ± 0.5% | not timed | not timed | 4143.37 ± 0.2% | 31.43 ± 0.2% | not timed | not timed | 7268.57 ± 0.3% | | 1.00 | 1.75 | 231.25 |
| 03-date/ascii | 111817 | 131.54 ± 0.9% | not timed | not timed | 95.93 ± 0.1% | 0.20 ± 3.4% | not timed | not timed | 131.97 ± 1.0% | | 1.00 | 1.37 | 645.18 |
| 04-ruff-noqa/real | 84 | 440.65 ± 0.1% | not timed | not timed | 474.40 ± 0.1% | 19.52 ± 0.1% | not timed | not timed | 440.23 ± 0.1% | | 1.00 | 0.93 | 22.57 |
| 04-ruff-noqa/tweaked | 44 | 827.04 ± 0.1% | not timed | not timed | 458.89 ± 0.4% | 360.64 ± 1.0% | not timed | not timed | 825.42 ± 0.3% | | 1.00 | 1.80 | 2.29 |
| 05-lexer-veryl/single | 124800 | 5.21 ± 2.7% | not timed | not timed | 5.13 ± 1.0% | 0.21 ± 3.9% | not timed | not timed | 5.43 ± 0.6% | | 0.96 | 1.02 | 25.29 |
| 06-cloud-flare-redos/original | 107 | 439.04 ± 0.3% | not timed | not timed | 214.38 ± 0.1% | 24.89 ± 0.2% | not timed | not timed | 443.96 ± 0.1% | | 0.99 | 2.05 | 17.64 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.29 ± 0.3% | not timed | not timed | 227.94 ± 0.1% | 26.61 ± 2.4% | not timed | not timed | 445.80 ± 0.3% | | 1.00 | 1.96 | 16.77 |
| 06-cloud-flare-redos/simplified-long | 10000 | 626.86 ± 0.8% | not timed | not timed | 254.97 ± 0.1% | 28.77 ± 0.1% | not timed | not timed | 626.93 ± 0.1% | | 1.00 | 2.46 | 21.79 |
| 07-unicode-character-data/parse-line | 558784 | 232.80 ± 7.1% | not timed | not timed | 176.56 ± 0.2% | 42.50 ± 6.2% | not timed | not timed | 232.88 ± 1.0% | | 1.00 | 1.32 | 5.48 |
| 08-words/all-english | 56691 | 124.49 ± 0.7% | not timed | not timed | 83.04 ± 0.3% | 12.71 ± 10.3% | not timed | not timed | 125.56 ± 0.8% | | 0.99 | 1.50 | 9.79 |
| 08-words/long-english | 839 | 621.04 ± 0.1% | not timed | not timed | 596.48 ± 0.3% | 32.58 ± 0.6% | not timed | not timed | 623.52 ± 0.1% | | 1.00 | 1.04 | 19.06 |
| 09-aws-keys/full | 0 | 988.76 ± 0.1% | not timed | not timed | 491.05 ± 0.1% | 64.16 ± 3.7% | not timed | not timed | 988.06 ± 0.2% | | 1.00 | 2.01 | 15.41 |
| 09-aws-keys/quick | 0 | 963.69 ± 0.2% | not timed | not timed | 989.45 ± 0.2% | 413.12 ± 0.8% | not timed | not timed | 966.02 ± 0.3% | | 1.00 | 0.97 | 2.33 |
| 10-bounded-repeat/letters-en | 1833 | 581.41 ± 1.9% | not timed | not timed | 515.52 ± 0.2% | 19.47 ± 0.4% | not timed | not timed | 578.03 ± 1.8% | | 1.01 | 1.13 | 29.87 |
| 10-bounded-repeat/letters-ru | 3475 | 503.13 ± 1.1% | not timed | not timed | 478.44 ± 0.2% | 21.92 ± 9.2% | not timed | not timed | 505.27 ± 0.8% | | 1.00 | 1.05 | 22.95 |
| 10-bounded-repeat/context | 53 | 105.18 ± 1.6% | not timed | not timed | 65.37 ± 0.5% | 19.73 ± 0.3% | not timed | not timed | 105.00 ± 1.7% | | 1.00 | 1.61 | 5.33 |
| 10-bounded-repeat/capitals | 11 | 634.02 ± 8.4% | not timed | not timed | 617.26 ± 0.0% | 36.31 ± 0.2% | not timed | not timed | 634.84 ± 8.2% | | 1.00 | 1.03 | 17.46 |
| 11-unstructured-to-json/extract | 600 | 89.60 ± 1.1% | not timed | not timed | 77.20 ± 0.4% | 48.52 ± 0.6% | not timed | not timed | 89.75 ± 0.4% | | 1.00 | 1.16 | 1.85 |
| 12-dictionary/single | 1 | 559.16 ± 2.0% | not timed | not timed | 560.85 ± 0.1% | 0.40 ± 0.2% | not timed | not timed | 560.24 ± 1.5% | | 1.00 | 1.00 | 1398.13 |
| 14-quadratic/1x | 100 | 22.55 ± 2.4% | not timed | not timed | 9.98 ± 0.1% | 0.97 ± 5.1% | not timed | not timed | 22.64 ± 3.2% | | 1.00 | 2.26 | 23.28 |
| 14-quadratic/2x | 200 | 19.98 ± 1.2% | not timed | not timed | 5.54 ± 0.2% | 0.53 ± 0.6% | not timed | not timed | 19.93 ± 2.6% | | 1.00 | 3.61 | 37.57 |
| 14-quadratic/10x | 1000 | 12.40 ± 0.7% | not timed | not timed | 1.21 ± 0.2% | 0.12 ± 1.7% | not timed | not timed | 12.40 ± 0.6% | | 1.00 | 10.23 | 107.37 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.08 ± 1.3% | not timed | not timed | 0.34 ± 0.9% | 0.53 ± 4.4% | not timed | not timed | 1.08 ± 0.9% | | 1.00 | 3.19 | 2.02 |
| 04-ruff-noqa/compile-real | 1 | 107.34 ± 1.4% | not timed | not timed | 13.69 ± 0.3% | 130.66 ± 3.4% | not timed | not timed | 107.69 ± 1.5% | | 1.00 | 7.84 | 0.82 |
| 05-lexer-veryl/compile-single | 1 | 14.42 ± 1.8% | not timed | not timed | 2.51 ± 0.7% | 6.02 ± 3.0% | not timed | not timed | 14.42 ± 0.6% | | 1.00 | 5.74 | 2.40 |
| 07-unicode-character-data/compile | 1 | 117.77 ± 0.7% | not timed | not timed | 25.72 ± 0.3% | 34.03 ± 2.0% | not timed | not timed | 118.29 ± 0.4% | | 1.00 | 4.58 | 3.46 |
| 09-aws-keys/compile-full | 1 | 53.79 ± 1.3% | not timed | not timed | 8.25 ± 0.7% | 22.38 ± 2.5% | not timed | not timed | 53.85 ± 0.6% | | 1.00 | 6.52 | 2.40 |
| 09-aws-keys/compile-quick | 1 | 186.08 ± 1.4% | not timed | not timed | 47.22 ± 0.2% | 129.87 ± 2.6% | not timed | not timed | 187.62 ± 1.2% | | 0.99 | 3.94 | 1.43 |
| 10-bounded-repeat/compile-context | 1 | 63.42 ± 1.2% | not timed | not timed | 11.17 ± 0.4% | 15.40 ± 1.5% | not timed | not timed | 63.47 ± 2.1% | | 1.00 | 5.68 | 4.12 |
| 10-bounded-repeat/compile-capitals | 1 | 78.12 ± 2.0% | not timed | not timed | 8.05 ± 0.3% | 23.08 ± 3.5% | not timed | not timed | 78.25 ± 1.8% | | 1.00 | 9.70 | 3.38 |
| 11-unstructured-to-json/compile | 1 | 182.01 ± 1.6% | not timed | not timed | 41.15 ± 1.3% | 66.07 ± 1.2% | not timed | not timed | 182.38 ± 1.2% | | 1.00 | 4.42 | 2.75 |
| 12-dictionary/compile-single | 1 | 0.34 ± 0.8% | not timed | not timed | 0.07 ± 12.5% | 0.09 ± 18.0% | not timed | not timed | 0.34 ± 1.6% | | 1.00 | 5.21 | 3.78 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.39 ± 5.5% | not timed | not timed | 6.58 ± 0.2% | 0.57 ± 23.3% | not timed | not timed | 7.71 ± 3.4% | | 0.96 | 1.12 | 12.95 |
| dictionary/search/english-10 | 690 | 383.04 ± 6.9% | not timed | not timed | 165.70 ± 0.6% | 0.00 ± 0.8% | not timed | not timed | 431.83 ± 7.0% | | 0.89 | 2.31 | 149724.53 |
| dictionary/search/english-15 | 15 | 564.11 ± 1.6% | not timed | not timed | 559.13 ± 0.2% | 0.36 ± 0.4% | not timed | not timed | 565.70 ± 1.6% | | 1.00 | 1.01 | 1562.73 |
| folly/awyer-inn-busted | 1 | 21495.13 ± 0.0% | not timed | not timed | 143.36 ± 0.0% | 43.65 ± 0.1% | not timed | not timed | 21498.04 ± 0.3% | | 1.00 | 149.94 | 492.41 |
| folly/literal-never-match-rare | 0 | 20829.75 ± 0.3% | not timed | not timed | 19574.41 ± 1.6% | 40243.82 ± 0.7% | not timed | not timed | 20800.28 ± 0.6% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12613.98 ± 4.0% | not timed | not timed | 19608.35 ± 0.4% | 2169.08 ± 0.7% | not timed | not timed | 12665.62 ± 3.6% | | 1.00 | 0.64 | 5.82 |
| folly/literal-never-match-tricksy | 1 | 8864.74 ± 0.2% | not timed | not timed | 4401.85 ± 0.3% | 3037.52 ± 0.2% | not timed | not timed | 8860.55 ± 0.5% | | 1.00 | 2.01 | 2.92 |
| grep/every-line | 239963 | 1295.73 ± 0.5% | not timed | not timed | 952.31 ± 1.1% | 374.78 ± 19.4% | not timed | not timed | 1303.11 ± 0.6% | | 0.99 | 1.36 | 3.46 |
| grep/long-words-ascii | 5073 | 524.73 ± 0.1% | not timed | not timed | 467.02 ± 1.0% | 45.96 ± 6.4% | not timed | not timed | 524.83 ± 0.4% | | 1.00 | 1.12 | 11.42 |
| imported/leipzig/twain | 811 | 17635.76 ± 2.7% | not timed | not timed | 18296.12 ± 3.9% | 11375.53 ± 17.3% | not timed | not timed | 17865.46 ± 1.5% | | 0.99 | 0.96 | 1.55 |
| imported/leipzig/twain-insensitive | 965 | 9431.04 ± 2.0% | not timed | not timed | 4166.37 ± 1.2% | 37.56 ± 0.4% | not timed | not timed | 9557.07 ± 2.8% | | 0.99 | 2.26 | 251.08 |
| imported/leipzig/shing | 1540 | 13764.20 ± 5.2% | not timed | not timed | 12303.08 ± 37.1% | 34.01 ± 0.1% | not timed | not timed | 13620.37 ± 59.9% | | 1.01 | 1.12 | 404.73 |
| imported/leipzig/huck-saw | 262 | 7933.52 ± 7.0% | not timed | not timed | 5482.67 ± 3.2% | 31.75 ± 0.2% | not timed | not timed | 8166.34 ± 3.8% | | 0.97 | 1.45 | 249.91 |
| imported/leipzig/word-ending-nn | 262 | 602.34 ± 0.4% | not timed | not timed | 615.65 ± 0.1% | 24.79 ± 0.1% | not timed | not timed | 604.28 ± 0.2% | | 1.00 | 0.98 | 24.30 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9833.33 ± 2.8% | not timed | not timed | 4427.75 ± 1.0% | 11.49 ± 0.1% | not timed | not timed | 9927.03 ± 3.5% | | 0.99 | 2.22 | 855.92 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7690.86 ± 1.5% | not timed | not timed | 5415.97 ± 0.5% | 16.84 ± 0.0% | not timed | not timed | 7783.27 ± 1.4% | | 0.99 | 1.42 | 456.71 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4102.52 ± 1.4% | not timed | not timed | 418.58 ± 0.8% | 11.08 ± 0.2% | not timed | not timed | 4133.26 ± 15.7% | | 0.99 | 9.80 | 370.40 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7070.95 ± 2.9% | not timed | not timed | 613.49 ± 0.1% | 11.11 ± 0.1% | not timed | not timed | 7114.48 ± 0.8% | | 0.99 | 11.53 | 636.26 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6973.20 ± 0.8% | not timed | not timed | 614.43 ± 0.1% | 9.73 ± 0.1% | not timed | not timed | 6991.85 ± 1.9% | | 1.00 | 11.35 | 716.76 |
| imported/leipzig/tom-river | 2 | 6353.30 ± 1.9% | not timed | not timed | 5069.50 ± 0.5% | 30.95 ± 0.1% | not timed | not timed | 6398.13 ± 1.2% | | 0.99 | 1.25 | 205.28 |
| imported/leipzig/ing | 78424 | 601.03 ± 0.8% | not timed | not timed | 570.51 ± 0.5% | 27.94 ± 3.9% | not timed | not timed | 601.79 ± 1.5% | | 1.00 | 1.05 | 21.51 |
| imported/leipzig/ing-whitespace | 55248 | 1923.13 ± 1.0% | not timed | not timed | 2052.74 ± 0.8% | 20.52 ± 2.8% | not timed | not timed | 1927.87 ± 0.1% | | 1.00 | 0.94 | 93.70 |
| imported/leipzig/awyer-inn | 209 | 6282.75 ± 1.6% | not timed | not timed | 4251.67 ± 1.9% | 22.64 ± 0.2% | not timed | not timed | 6296.20 ± 1.3% | | 1.00 | 1.48 | 277.46 |
| imported/leipzig/quotes-bounded | 8886 | 2358.49 ± 1.1% | not timed | not timed | 2943.02 ± 2.1% | 38.15 ± 0.2% | not timed | not timed | 2364.76 ± 1.2% | | 1.00 | 0.80 | 61.82 |
| imported/leipzig/non-ascii-alternate | 2 | 12690.64 ± 2.5% | not timed | not timed | 5630.78 ± 0.4% | 50.92 ± 0.1% | not timed | not timed | 12797.97 ± 2.2% | | 0.99 | 2.25 | 249.22 |
| imported/leipzig/math-symbols | 69 | 1977.94 ± 0.3% | not timed | not timed | 617.89 ± 0.2% | 36.51 ± 0.4% | not timed | not timed | 1977.69 ± 0.2% | | 1.00 | 3.20 | 54.18 |
| imported/leipzig/bounded-strings-ending-z | 0 | 564.97 ± 0.6% | not timed | not timed | 616.50 ± 0.1% | 22.48 ± 0.1% | not timed | not timed | 556.86 ± 0.8% | | 1.01 | 0.92 | 25.13 |
| imported/lh3lh3-reb/uri | 17549 | 909.39 ± 0.2% | not timed | not timed | 1070.71 ± 0.1% | 27.90 ± 2.2% | not timed | not timed | 909.42 ± 0.2% | | 1.00 | 0.85 | 32.60 |
| imported/lh3lh3-reb/email | 15057 | 1308.89 ± 0.2% | not timed | not timed | 1164.27 ± 0.2% | 30.88 ± 2.3% | not timed | not timed | 1311.76 ± 0.1% | | 1.00 | 1.12 | 42.38 |
| imported/lh3lh3-reb/date | 668 | 1091.56 ± 0.2% | not timed | not timed | 1040.11 ± 0.2% | 50.03 ± 3.9% | not timed | not timed | 1094.77 ± 0.2% | | 1.00 | 1.05 | 21.82 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 654.63 ± 0.2% | not timed | not timed | 422.13 ± 0.1% | 15.81 ± 1.3% | not timed | not timed | 653.50 ± 0.1% | | 1.00 | 1.55 | 41.40 |
| imported/mariomka/email | 92 | 23242.08 ± 0.6% | not timed | not timed | 29139.43 ± 1.8% | 32.75 ± 0.1% | not timed | not timed | 23139.82 ± 1.4% | | 1.00 | 0.80 | 709.72 |
| imported/mariomka/uri | 5301 | 5520.03 ± 1.4% | not timed | not timed | 6039.66 ± 0.3% | 32.68 ± 0.2% | not timed | not timed | 5534.41 ± 5.7% | | 1.00 | 0.91 | 168.89 |
| imported/mariomka/ip | 5 | 2568.11 ± 3.0% | not timed | not timed | 2952.20 ± 0.3% | 21.04 ± 0.4% | not timed | not timed | 2558.49 ± 3.4% | | 1.00 | 0.87 | 122.06 |
| imported/rsc/no-exponential | 0 | 595.56 ± 0.3% | not timed | not timed | 318.92 ± 0.2% | 23.82 ± 0.4% | not timed | not timed | 594.85 ± 0.1% | | 1.00 | 1.87 | 25.00 |
| imported/rsc/literal | 1 | 2389.66 ± 4.9% | not timed | not timed | 1610.68 ± 4.8% | 189.61 ± 16.4% | not timed | not timed | 2391.95 ± 12.9% | | 1.00 | 1.48 | 12.60 |
| imported/rsc/not-literal | 2 | 883.77 ± 2.6% | not timed | not timed | 722.72 ± 0.2% | 46.06 ± 8.9% | not timed | not timed | 886.71 ± 0.3% | | 1.00 | 1.22 | 19.19 |
| imported/rsc/match-class | 1 | 1737.65 ± 0.2% | not timed | not timed | 1607.92 ± 0.3% | 58.37 ± 2.1% | not timed | not timed | 1743.29 ± 11.6% | | 1.00 | 1.08 | 29.77 |
| imported/rsc/match-class-in-range | 1 | 1745.37 ± 0.2% | not timed | not timed | 2391.72 ± 5.1% | 59.74 ± 5.9% | not timed | not timed | 1733.49 ± 2.2% | | 1.01 | 0.73 | 29.22 |
| imported/rsc/match-class-unicode | 1 | 557.01 ± 0.3% | not timed | not timed | 510.07 ± 0.1% | 72.52 ± 0.1% | not timed | not timed | 557.06 ± 0.4% | | 1.00 | 1.09 | 7.68 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1439.33 ± 0.2% | not timed | not timed | 947.16 ± 0.2% | 227.83 ± 0.6% | not timed | not timed | 1436.85 ± 0.1% | | 1.00 | 1.52 | 6.32 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21549.08 ± 0.1% | not timed | not timed | 14137.37 ± 0.1% | 3406.65 ± 0.8% | not timed | not timed | 21589.53 ± 0.2% | | 1.00 | 1.52 | 6.33 |
| imported/rsc/anchored-literal-short-match | 4 | 705.43 ± 2.0% | not timed | not timed | 476.51 ± 0.1% | 83.62 ± 12.4% | not timed | not timed | 717.44 ± 3.3% | | 0.98 | 1.48 | 8.44 |
| imported/rsc/anchored-literal-long-match | 4 | 10741.76 ± 2.6% | not timed | not timed | 7276.67 ± 0.1% | 1257.49 ± 14.3% | not timed | not timed | 10784.39 ± 2.4% | | 1.00 | 1.48 | 8.54 |
| imported/rsc/one-pass-short | 17 | 416.17 ± 1.5% | not timed | not timed | 218.28 ± 0.3% | 30.25 ± 11.9% | not timed | not timed | 417.82 ± 5.6% | | 1.00 | 1.91 | 13.76 |
| imported/rsc/one-pass-short-not | 17 | 280.46 ± 2.2% | not timed | not timed | 223.57 ± 0.2% | 29.49 ± 12.9% | not timed | not timed | 280.07 ± 1.8% | | 1.00 | 1.25 | 9.51 |
| imported/rsc/one-pass-long-prefix | 26 | 379.31 ± 7.7% | not timed | not timed | 286.23 ± 1.0% | 94.31 ± 17.4% | not timed | not timed | 385.25 ± 2.6% | | 0.98 | 1.33 | 4.02 |
| imported/rsc/one-pass-long-prefix-not | 26 | 384.38 ± 2.5% | not timed | not timed | 285.30 ± 0.2% | 64.74 ± 18.0% | not timed | not timed | 387.61 ± 1.9% | | 0.99 | 1.35 | 5.94 |
| imported/rsc/long-needle1 | 31 | 21841.16 ± 0.1% | not timed | not timed | 20129.16 ± 0.0% | 3.75 ± 0.2% | not timed | not timed | 21842.16 ± 0.1% | | 1.00 | 1.09 | 5820.21 |
| imported/rsc/long-needle2 | 31 | 22066.26 ± 0.1% | not timed | not timed | 215.73 ± 0.1% | 3.75 ± 0.1% | not timed | not timed | 22059.21 ± 0.1% | | 1.00 | 102.29 | 5882.53 |
| imported/rsc/easy0-32 | 26 | 1393.05 ± 2.0% | not timed | not timed | 1528.09 ± 0.7% | 148.12 ± 19.7% | not timed | not timed | 1392.74 ± 0.3% | | 1.00 | 0.91 | 9.40 |
| imported/rsc/easy0-1k | 26 | 12901.66 ± 0.2% | not timed | not timed | 12468.50 ± 0.5% | 2300.14 ± 17.1% | not timed | not timed | 12890.76 ± 2.4% | | 1.00 | 1.03 | 5.61 |
| imported/rsc/easy0-32k | 26 | 22716.50 ± 1.7% | not timed | not timed | 20325.75 ± 0.1% | 18692.64 ± 24.1% | not timed | not timed | 22729.87 ± 0.1% | | 1.00 | 1.12 | 1.22 |
| imported/rsc/easy0-1mb | 26 | 20875.44 ± 4.8% | not timed | not timed | 18877.36 ± 3.6% | 35251.56 ± 8.5% | not timed | not timed | 20526.99 ± 6.5% | | 1.02 | 1.11 | 0.59 |
| imported/rsc/easy1-32 | 19 | 808.09 ± 2.4% | not timed | not timed | 628.14 ± 0.3% | 126.85 ± 17.1% | not timed | not timed | 813.83 ± 2.4% | | 0.99 | 1.29 | 6.37 |
| imported/rsc/easy1-1k | 19 | 16605.03 ± 2.4% | not timed | not timed | 12717.24 ± 0.2% | 2467.77 ± 17.5% | not timed | not timed | 16665.89 ± 0.2% | | 1.00 | 1.31 | 6.73 |
| imported/rsc/easy1-32k | 19 | 519755.57 ± 0.2% | not timed | not timed | 395047.62 ± 0.2% | 20424.65 ± 0.2% | not timed | not timed | 523264.91 ± 0.2% | | 0.99 | 1.32 | 25.45 |
| imported/rsc/easy1-1mb | 19 | 16675521.64 ± 0.3% | not timed | not timed | 13040402.22 ± 0.4% | 36862.11 ± 3.4% | not timed | not timed | 16737842.55 ± 0.2% | | 1.00 | 1.28 | 452.38 |
| imported/rsc/medium-32 | 27 | 779.75 ± 2.2% | not timed | not timed | 621.95 ± 0.3% | 69.71 ± 10.7% | not timed | not timed | 775.60 ± 0.8% | | 1.01 | 1.25 | 11.19 |
| imported/rsc/medium-1k | 27 | 13917.59 ± 0.6% | not timed | not timed | 11065.13 ± 0.2% | 72.08 ± 0.1% | not timed | not timed | 13804.69 ± 0.8% | | 1.01 | 1.26 | 193.09 |
| imported/rsc/medium-32k | 27 | 433458.43 ± 0.4% | not timed | not timed | 349807.71 ± 0.1% | 48.47 ± 0.1% | not timed | not timed | 433268.47 ± 0.6% | | 1.00 | 1.24 | 8943.67 |
| imported/rsc/medium-1mb | 27 | 13961038.67 ± 0.2% | not timed | not timed | 11111187.03 ± 0.4% | 48.45 ± 0.3% | not timed | not timed | 13731179.16 ± 0.8% | | 1.02 | 1.26 | 288140.12 |
| imported/rsc/hard-32 | 58 | 423.84 ± 1.9% | not timed | not timed | 365.70 ± 0.1% | 49.58 ± 7.3% | not timed | not timed | 422.97 ± 0.3% | | 1.00 | 1.16 | 8.55 |
| imported/rsc/hard-1k | 27 | 13648.43 ± 0.2% | not timed | not timed | 11530.35 ± 0.1% | 40.75 ± 0.1% | not timed | not timed | 13455.29 ± 0.9% | | 1.01 | 1.18 | 334.91 |
| imported/rsc/hard-32k | 27 | 426001.59 ± 0.1% | not timed | not timed | 359461.14 ± 0.1% | 29.36 ± 0.1% | not timed | not timed | 418739.28 ± 0.5% | | 1.02 | 1.19 | 14511.00 |
| imported/rsc/hard-1mb | 51 | 8462967.44 ± 0.0% | not timed | not timed | 7225998.60 ± 0.1% | 29.37 ± 0.3% | not timed | not timed | 8434195.19 ± 0.2% | | 1.00 | 1.17 | 288119.60 |
| imported/rsc/reallyhard0-32 | 58 | 265.32 ± 0.2% | not timed | not timed | 222.19 ± 0.1% | 49.62 ± 8.0% | not timed | not timed | 268.94 ± 3.1% | | 0.99 | 1.19 | 5.35 |
| imported/rsc/reallyhard0-1k | 27 | 591.00 ± 0.2% | not timed | not timed | 583.91 ± 0.1% | 40.70 ± 0.1% | not timed | not timed | 587.75 ± 0.1% | | 1.01 | 1.01 | 14.52 |
| imported/rsc/reallyhard0-32k | 27 | 609.84 ± 0.3% | not timed | not timed | 615.15 ± 0.2% | 29.33 ± 0.2% | not timed | not timed | 605.56 ± 0.1% | | 1.01 | 0.99 | 20.79 |
| imported/rsc/reallyhard0-1mb | 51 | 562.80 ± 0.6% | not timed | not timed | 609.66 ± 0.2% | 29.37 ± 0.2% | not timed | not timed | 559.04 ± 0.8% | | 1.01 | 0.92 | 19.16 |
| imported/rsc/reallyreallyhard0-32 | 47 | 294.30 ± 1.9% | not timed | not timed | 195.69 ± 0.3% | 60.35 ± 7.8% | not timed | not timed | 294.25 ± 7.5% | | 1.00 | 1.50 | 4.88 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6862.24 ± 0.3% | not timed | not timed | 5904.48 ± 0.2% | 34.30 ± 0.7% | not timed | not timed | 6942.29 ± 0.3% | | 0.99 | 1.16 | 200.05 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21879.15 ± 0.1% | not timed | not timed | 19268.19 ± 0.1% | 24.81 ± 1.3% | not timed | not timed | 21776.77 ± 0.0% | | 1.00 | 1.14 | 881.93 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21657.32 ± 0.4% | not timed | not timed | 19867.21 ± 0.6% | 24.60 ± 3.4% | not timed | not timed | 21688.07 ± 0.8% | | 1.00 | 1.09 | 880.55 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 287.78 ± 1.8% | not timed | not timed | 211.86 ± 0.1% | 61.01 ± 11.0% | not timed | not timed | 287.19 ± 3.4% | | 1.00 | 1.36 | 4.72 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5890.15 ± 0.1% | not timed | not timed | 6161.84 ± 0.1% | 34.46 ± 5.7% | not timed | not timed | 5900.39 ± 0.1% | | 1.00 | 0.96 | 170.93 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21026.97 ± 0.1% | not timed | not timed | 19300.68 ± 0.1% | 24.94 ± 0.6% | not timed | not timed | 21044.35 ± 0.1% | | 1.00 | 1.09 | 843.25 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20566.42 ± 2.6% | not timed | not timed | 18526.44 ± 4.5% | 24.93 ± 3.7% | not timed | not timed | 20686.81 ± 3.4% | | 0.99 | 1.11 | 824.98 |
| imported/sherlock/name-sherlock | 776 | 19386.15 ± 2.3% | not timed | not timed | 18281.98 ± 0.9% | 8527.75 ± 20.6% | not timed | not timed | 19394.46 ± 2.9% | | 1.00 | 1.06 | 2.27 |
| imported/sherlock/name-holmes | 2766 | 14400.00 ± 5.2% | not timed | not timed | 15394.30 ± 0.6% | 3168.14 ± 8.5% | not timed | not timed | 14665.00 ± 5.0% | | 0.98 | 0.94 | 4.55 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19381.39 ± 2.1% | not timed | not timed | 18377.25 ± 0.7% | 7922.93 ± 33.4% | not timed | not timed | 19398.18 ± 0.4% | | 1.00 | 1.05 | 2.45 |
| imported/sherlock/name-sherlock-casei | 816 | 15198.65 ± 0.4% | not timed | not timed | 3987.44 ± 0.1% | 32.41 ± 0.3% | not timed | not timed | 15221.55 ± 0.4% | | 1.00 | 3.81 | 468.90 |
| imported/sherlock/name-holmes-casei | 2802 | 9044.92 ± 2.8% | not timed | not timed | 3295.99 ± 0.5% | 37.13 ± 0.8% | not timed | not timed | 9096.54 ± 1.4% | | 0.99 | 2.74 | 243.59 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12119.26 ± 0.4% | not timed | not timed | 3930.30 ± 1.9% | 32.40 ± 0.2% | not timed | not timed | 12123.25 ± 0.4% | | 1.00 | 3.08 | 374.02 |
| imported/sherlock/name-whitespace | 1461 | 15103.27 ± 5.3% | not timed | not timed | 14204.13 ± 0.1% | 7293.16 ± 37.4% | not timed | not timed | 15118.12 ± 0.4% | | 1.00 | 1.06 | 2.07 |
| imported/sherlock/name-alt1 | 1142 | 11543.50 ± 2.7% | not timed | not timed | 16043.05 ± 0.7% | 4119.88 ± 16.3% | not timed | not timed | 11547.24 ± 0.4% | | 1.00 | 0.72 | 2.80 |
| imported/sherlock/name-alt2 | 3542 | 8803.72 ± 0.5% | not timed | not timed | 3818.51 ± 0.2% | 31.09 ± 0.1% | not timed | not timed | 8804.86 ± 0.5% | | 1.00 | 2.31 | 283.18 |
| imported/sherlock/name-alt3 | 4507 | 5498.18 ± 0.8% | not timed | not timed | 3621.62 ± 0.1% | 9.94 ± 4.3% | not timed | not timed | 5505.03 ± 0.6% | | 1.00 | 1.52 | 553.01 |
| imported/sherlock/name-alt3-casei | 4593 | 1518.43 ± 1.9% | not timed | not timed | 285.10 ± 0.1% | 6.47 ± 0.3% | not timed | not timed | 1510.50 ± 1.5% | | 1.01 | 5.33 | 234.74 |
| imported/sherlock/name-alt4 | 3686 | 6384.53 ± 0.3% | not timed | not timed | 3771.49 ± 0.1% | 31.22 ± 0.2% | not timed | not timed | 6382.51 ± 0.1% | | 1.00 | 1.69 | 204.52 |
| imported/sherlock/name-alt4-casei | 4254 | 2785.92 ± 2.4% | not timed | not timed | 2571.82 ± 0.1% | 19.88 ± 0.4% | not timed | not timed | 2790.44 ± 1.4% | | 1.00 | 1.08 | 140.13 |
| imported/sherlock/name-alt5 | 4028 | 6358.72 ± 0.5% | not timed | not timed | 3731.38 ± 0.1% | 21.75 ± 0.2% | not timed | not timed | 6359.50 ± 0.2% | | 1.00 | 1.70 | 292.36 |
| imported/sherlock/name-alt5-casei | 4104 | 3444.66 ± 1.8% | not timed | not timed | 2216.56 ± 0.1% | 14.35 ± 0.2% | not timed | not timed | 3457.24 ± 0.9% | | 1.00 | 1.55 | 240.00 |
| imported/sherlock/no-match-uncommon | 0 | 21359.25 ± 0.8% | not timed | not timed | 19390.70 ± 0.6% | 34282.40 ± 0.1% | not timed | not timed | 21285.92 ± 0.5% | | 1.00 | 1.10 | 0.62 |
| imported/sherlock/no-match-common | 0 | 19040.72 ± 0.8% | not timed | not timed | 19228.53 ± 0.8% | 1271.13 ± 1.3% | not timed | not timed | 19070.84 ± 0.3% | | 1.00 | 0.99 | 14.98 |
| imported/sherlock/no-match-really-common | 0 | 14982.81 ± 0.2% | not timed | not timed | 18475.25 ± 0.6% | 1271.73 ± 0.5% | not timed | not timed | 14977.70 ± 0.2% | | 1.00 | 0.81 | 11.78 |
| imported/sherlock/the-lower | 21654 | 2223.21 ± 0.9% | not timed | not timed | 2329.48 ± 0.5% | 233.55 ± 16.8% | not timed | not timed | 2229.28 ± 7.5% | | 1.00 | 0.95 | 9.52 |
| imported/sherlock/the-upper | 2223 | 11941.91 ± 13.4% | not timed | not timed | 13550.10 ± 1.0% | 2637.11 ± 28.2% | not timed | not timed | 12174.20 ± 2.5% | | 0.98 | 0.88 | 4.53 |
| imported/sherlock/the-casei | 23961 | 1910.35 ± 0.5% | not timed | not timed | 1317.25 ± 0.4% | 34.66 ± 0.5% | not timed | not timed | 1914.85 ± 0.6% | | 1.00 | 1.45 | 55.12 |
| imported/sherlock/everything-greedy | 581881 | 278.29 ± 1.0% | not timed | not timed | 165.36 ± 0.1% | 28.76 ± 13.5% | not timed | not timed | 279.40 ± 8.8% | | 1.00 | 1.68 | 9.68 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.76 ± 0.3% | not timed | not timed | 212.92 ± 0.4% | 32.96 ± 0.2% | not timed | not timed | 490.32 ± 0.2% | | 1.00 | 2.31 | 14.92 |
| imported/sherlock/letters | 447175 | 60.52 ± 0.5% | not timed | not timed | 32.84 ± 0.5% | 6.49 ± 2.8% | not timed | not timed | 60.90 ± 0.7% | | 0.99 | 1.84 | 9.33 |
| imported/sherlock/letters-upper | 14180 | 446.54 ± 1.3% | not timed | not timed | 370.59 ± 0.2% | 29.18 ± 22.3% | not timed | not timed | 450.32 ± 0.3% | | 0.99 | 1.20 | 15.30 |
| imported/sherlock/letters-lower | 432995 | 60.78 ± 1.1% | not timed | not timed | 33.60 ± 0.1% | 5.74 ± 50.7% | not timed | not timed | 61.83 ± 1.4% | | 0.98 | 1.81 | 10.59 |
| imported/sherlock/words | 447639 | 111.07 ± 0.7% | not timed | not timed | 82.84 ± 0.1% | 13.36 ± 23.2% | not timed | not timed | 110.47 ± 0.7% | | 1.01 | 1.34 | 8.31 |
| imported/sherlock/before-holmes | 4073 | 10213.02 ± 0.5% | not timed | not timed | 8361.66 ± 0.2% | 24.06 ± 1.3% | not timed | not timed | 10222.46 ± 0.6% | | 1.00 | 1.22 | 424.48 |
| imported/sherlock/before-after-holmes | 2593 | 9718.65 ± 1.1% | not timed | not timed | 9455.97 ± 0.5% | 23.99 ± 1.5% | not timed | not timed | 9698.36 ± 0.9% | | 1.00 | 1.03 | 405.14 |
| imported/sherlock/holmes-cochar-watson | 150 | 5198.66 ± 0.3% | not timed | not timed | 3404.86 ± 0.1% | 31.02 ± 0.3% | not timed | not timed | 5204.14 ± 0.2% | | 1.00 | 1.53 | 167.61 |
| imported/sherlock/holmes-coword-watson | 14309 | 1260.01 ± 1.3% | not timed | not timed | 1120.31 ± 0.3% | 6.64 ± 0.3% | not timed | not timed | 1255.02 ± 2.3% | | 1.00 | 1.12 | 189.80 |
| imported/sherlock/quotes | 14437 | 1460.49 ± 0.4% | not timed | not timed | 1750.61 ± 1.0% | 34.88 ± 0.4% | not timed | not timed | 1462.36 ± 0.2% | | 1.00 | 0.83 | 41.87 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17045.52 ± 0.6% | not timed | not timed | 15707.46 ± 0.6% | 36.71 ± 0.5% | not timed | not timed | 16962.08 ± 0.2% | | 1.00 | 1.09 | 464.36 |
| imported/sherlock/word-ending-n | 35297 | 476.51 ± 0.2% | not timed | not timed | 408.46 ± 0.1% | 23.47 ± 0.6% | not timed | not timed | 476.03 ± 0.3% | | 1.00 | 1.17 | 20.30 |
| imported/sherlock/repeated-class-negation | 2130 | 12059.32 ± 0.9% | not timed | not timed | 10811.21 ± 0.3% | 11.54 ± 0.3% | not timed | not timed | 12060.24 ± 1.3% | | 1.00 | 1.12 | 1044.72 |
| imported/sherlock/ing-suffix | 20547 | 560.11 ± 9.3% | not timed | not timed | 515.02 ± 0.1% | 28.66 ± 10.9% | not timed | not timed | 561.36 ± 0.3% | | 1.00 | 1.09 | 19.54 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1649.11 ± 0.4% | not timed | not timed | 2099.82 ± 0.2% | 20.47 ± 0.8% | not timed | not timed | 1652.20 ± 0.3% | | 1.00 | 0.79 | 80.57 |
| opt/accelerate/whole-line | 239963 | 456.43 ± 0.1% | not timed | not timed | 373.09 ± 0.8% | 92.28 ± 14.1% | not timed | not timed | 457.50 ± 0.3% | | 1.00 | 1.22 | 4.95 |
| opt/accelerate/non-dna | 16745 | 419.82 ± 1.0% | not timed | not timed | 399.41 ± 0.1% | 29.22 ± 18.4% | not timed | not timed | 422.21 ± 0.4% | | 0.99 | 1.05 | 14.37 |
| opt/backtrack/words-english | 40536 | 130.01 ± 0.1% | not timed | not timed | 93.79 ± 0.4% | 19.67 ± 6.5% | not timed | not timed | 130.06 ± 9.0% | | 1.00 | 1.39 | 6.61 |
| opt/fixed-length/too-small-ascii | 0 | 1329.01 ± 0.3% | not timed | not timed | 671.46 ± 2.2% | 79.80 ± 0.5% | not timed | not timed | 1338.48 ± 0.7% | | 0.99 | 1.98 | 16.65 |
| opt/fixed-length/too-big-ascii | 0 | 10581.21 ± 0.3% | not timed | not timed | 5684.07 ± 0.1% | 125.13 ± 0.2% | not timed | not timed | 10485.62 ± 0.3% | | 1.01 | 1.86 | 84.56 |
| opt/fixed-length/go33484-1 | 0 | 2031054.03 ± 0.5% | not timed | not timed | 1091685.11 ± 0.2% | 61498.51 ± 0.4% | not timed | not timed | 2013469.47 ± 0.2% | | 1.01 | 1.86 | 33.03 |
| opt/fixed-length/go33484-2 | 0 | 2032751.78 ± 0.5% | not timed | not timed | 1093467.16 ± 0.1% | 32357.57 ± 1.5% | not timed | not timed | 2017562.51 ± 0.6% | | 1.01 | 1.86 | 62.82 |
| opt/fixed-length/go33484-3 | 0 | 203033.11 ± 0.6% | not timed | not timed | 110116.22 ± 0.1% | 764.90 ± 0.4% | not timed | not timed | 201511.63 ± 0.8% | | 1.01 | 1.84 | 265.44 |
| opt/literal-alt/one-pattern | 1 | 562.83 ± 1.9% | not timed | not timed | 543.00 ± 0.2% | 0.40 ± 0.2% | not timed | not timed | 563.38 ± 1.9% | | 1.00 | 1.04 | 1406.85 |
| opt/onepass/fn-predicate | 916 | 372.12 ± 1.6% | not timed | not timed | 338.93 ± 0.2% | 199.10 ± 17.0% | not timed | not timed | 373.19 ± 0.6% | | 1.00 | 1.10 | 1.87 |
| opt/onepass/first-three-words-english | 35128 | 181.40 ± 13.9% | not timed | not timed | 198.32 ± 0.2% | 80.09 ± 15.0% | not timed | not timed | 183.03 ± 3.0% | | 0.99 | 0.91 | 2.27 |
| opt/prefilter/literal-english | 1 | 19329.64 ± 0.4% | not timed | not timed | 19695.69 ± 0.7% | 17228.79 ± 0.5% | not timed | not timed | 19300.74 ± 0.7% | | 1.00 | 0.98 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13340.89 ± 0.2% | not timed | not timed | 4302.14 ± 0.1% | 32.73 ± 1.1% | not timed | not timed | 13356.11 ± 0.2% | | 1.00 | 3.10 | 407.63 |
| opt/prefilter/literal-russian | 1 | 20946.51 ± 0.8% | not timed | not timed | 19502.72 ± 0.4% | 3307.80 ± 0.3% | not timed | not timed | 20827.20 ± 1.3% | | 1.01 | 1.07 | 6.33 |
| opt/prefilter/literal-casei-russian | 1 | 8552.73 ± 0.5% | not timed | not timed | 3880.13 ± 0.1% | 31.76 ± 0.4% | not timed | not timed | 8539.78 ± 0.4% | | 1.00 | 2.20 | 269.27 |
| opt/prefilter/rust-functions | 948 | 6774.04 ± 0.5% | not timed | not timed | 8848.04 ± 0.3% | 1863.33 ± 0.8% | not timed | not timed | 6774.67 ± 0.4% | | 1.00 | 0.77 | 3.64 |
| opt/reverse-anchored/word-end | 1 | 29568559.48 ± 0.4% | not timed | not timed | 20864545.11 ± 0.2% | 50.08 ± 0.1% | not timed | not timed | 29553736.17 ± 0.2% | | 1.00 | 1.42 | 590464.93 |
| opt/reverse-inner/holmes | 2593 | 9694.69 ± 0.8% | not timed | not timed | 9443.02 ± 0.6% | 23.87 ± 0.8% | not timed | not timed | 9683.25 ± 0.7% | | 1.00 | 1.03 | 406.22 |
| opt/reverse-inner/email | 47 | 35525.51 ± 2.6% | not timed | not timed | 44328.79 ± 1.6% | 32.38 ± 0.1% | not timed | not timed | 35580.65 ± 3.0% | | 1.00 | 0.80 | 1097.08 |
| opt/reverse-inner/factored-prefix | 3542 | 598.79 ± 0.4% | not timed | not timed | 596.37 ± 0.1% | 12.53 ± 0.2% | not timed | not timed | 599.76 ± 0.1% | | 1.00 | 1.00 | 47.77 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20858.54 ± 0.2% | not timed | not timed | 610.00 ± 0.2% | 75.03 ± 0.1% | not timed | not timed | 20524.94 ± 0.1% | | 1.02 | 34.19 | 277.99 |
| opt/reverse-inner/no-quadratic-forward | 0 | 660.54 ± 4.5% | not timed | not timed | 288.45 ± 0.1% | 24.75 ± 0.1% | not timed | not timed | 659.34 ± 4.1% | | 1.00 | 2.29 | 26.69 |
| opt/reverse-suffix/holmes | 4073 | 10212.80 ± 0.5% | not timed | not timed | 8378.30 ± 0.3% | 24.14 ± 1.3% | not timed | not timed | 10228.86 ± 0.3% | | 1.00 | 1.22 | 423.08 |
| opt/reverse-suffix/no-quadratic | 0 | 20533.41 ± 0.5% | not timed | not timed | 613.37 ± 0.4% | 75.06 ± 0.2% | not timed | not timed | 20754.26 ± 0.1% | | 0.99 | 33.48 | 273.57 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.63 ± 3.2% | not timed | not timed | 132.43 ± 0.2% | 13.29 ± 13.3% | not timed | not timed | 160.43 ± 3.4% | | 1.00 | 1.21 | 12.09 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 159.92 ± 0.4% | not timed | not timed | 131.36 ± 0.1% | 12.88 ± 14.5% | not timed | not timed | 159.77 ± 3.4% | | 1.00 | 1.22 | 12.41 |
| reported/i1095-word-repetition/unicode-search | 512 | 204.79 ± 22.6% | not timed | not timed | 0.55 ± 0.2% | 112.01 ± 8.2% | not timed | not timed | 205.62 ± 22.7% | | 1.00 | 375.62 | 1.83 |
| reported/i1095-word-repetition/ascii-search | 256 | 322.48 ± 0.6% | not timed | not timed | 294.74 ± 0.1% | 102.85 ± 0.2% | not timed | not timed | 322.24 ± 0.2% | | 1.00 | 1.09 | 3.14 |
| reported/i13-subset-regex/original-ascii | 4094 | 10070.85 ± 2.3% | not timed | not timed | 4448.64 ± 0.6% | 11.50 ± 0.1% | not timed | not timed | 10122.42 ± 3.3% | | 0.99 | 2.26 | 875.77 |
| reported/i13-subset-regex/original-unicode | 4094 | 10084.33 ± 1.0% | not timed | not timed | 248.17 ± 3.3% | 11.50 ± 0.2% | not timed | not timed | 10047.74 ± 2.6% | | 1.00 | 40.63 | 876.85 |
| reported/i13-subset-regex/big-ascii | 1955 | 9601.38 ± 2.1% | not timed | not timed | 67.78 ± 3.7% | 9.83 ± 0.3% | not timed | not timed | 9557.78 ± 3.0% | | 1.00 | 141.65 | 976.56 |
| reported/i13-subset-regex/big-unicode | 1955 | 9553.24 ± 4.1% | not timed | not timed | 12.23 ± 54.9% | 9.84 ± 0.3% | not timed | not timed | 9639.24 ± 2.3% | | 0.99 | 781.12 | 970.89 |
| reported/i13-subset-regex/huge-ascii | 55 | 9082.38 ± 2.9% | not timed | not timed | 10.95 ± 0.1% | 8.75 ± 0.2% | not timed | not timed | 9126.03 ± 1.9% | | 1.00 | 829.07 | 1038.15 |
| reported/i13-subset-regex/huge-unicode | 55 | 9028.06 ± 3.1% | not timed | not timed | 11.00 ± 0.3% | 8.75 ± 0.2% | not timed | not timed | 9050.42 ± 3.8% | | 1.00 | 820.45 | 1031.75 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.86 ± 0.2% | not timed | not timed | 11.03 ± 0.1% | 8.75 ± 0.5% | not timed | not timed | 5.86 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.85 ± 0.2% | not timed | not timed | 10.75 ± 0.4% | 8.74 ± 0.2% | not timed | not timed | 5.84 ± 0.1% | | 1.00 | 0.54 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 487.38 ± 0.4% | not timed | not timed | 104.34 ± 0.3% | 6.58 ± 0.3% | not timed | not timed | 487.63 ± 0.3% | | 1.00 | 4.67 | 74.08 |
| reported/i787-keywords/opt-ascii | 5674 | 487.59 ± 0.2% | not timed | not timed | 271.29 ± 0.4% | 10.27 ± 0.2% | not timed | not timed | 488.42 ± 0.4% | | 1.00 | 1.80 | 47.49 |
| slow/quadratic-regex-1x | 100 | 7.19 ± 0.2% | not timed | not timed | 4.97 ± 0.2% | 0.05 ± 0.3% | not timed | not timed | 7.19 ± 0.2% | | 1.00 | 1.45 | 146.25 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.1% | not timed | not timed | 2.75 ± 0.2% | 0.01 ± 0.1% | not timed | not timed | 3.44 ± 0.3% | | 1.00 | 1.25 | 270.61 |
| slow/quadratic-haystack-1x | 100 | 22.49 ± 7.4% | not timed | not timed | 10.07 ± 0.1% | 1.01 ± 15.1% | not timed | not timed | 22.57 ± 2.4% | | 1.00 | 2.23 | 22.25 |
| slow/quadratic-haystack-2x | 200 | 20.09 ± 0.5% | not timed | not timed | 5.55 ± 0.1% | 0.54 ± 1.5% | not timed | not timed | 20.06 ± 7.6% | | 1.00 | 3.62 | 36.93 |
| unicode/codepoints/any-one | 1112064 | 289.12 ± 0.3% | not timed | not timed | 175.70 ± 0.2% | 17.86 ± 4.5% | not timed | not timed | 289.65 ± 0.4% | | 1.00 | 1.65 | 16.19 |
| unicode/codepoints/any-all | 4382592 | 287.06 ± 0.1% | not timed | not timed | 246.00 ± 0.2% | 116.84 ± 0.0% | not timed | not timed | 287.16 ± 0.1% | | 1.00 | 1.17 | 2.46 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.75 ± 0.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.00 ± 0.3% | not timed | not timed | 615.03 ± 0.1% | 134.33 ± 0.6% | not timed | not timed | 603.10 ± 0.2% | | 1.00 | 0.98 | 4.49 |
| unicode/overlapping-words/ascii | 6156 | 45.35 ± 0.3% | not timed | not timed | 38.85 ± 0.2% | 3.92 ± 1.5% | not timed | not timed | 45.31 ± 0.2% | | 1.00 | 1.17 | 11.57 |
| unicode/overlapping-words/english | 6156 | 20.02 ± 2.5% | not timed | not timed | 3.29 ± 0.4% | 2.34 ± 0.4% | not timed | not timed | 18.12 ± 0.2% | | 1.10 | 6.09 | 8.54 |
| unicode/overlapping-words/russian | 5710 | 9.79 ± 5.9% | not timed | not timed | 3.57 ± 0.2% | 6.23 ± 9.3% | not timed | not timed | 9.00 ± 0.4% | | 1.09 | 2.74 | 1.57 |
| unicode/word/boundary-any-english | 450561 | 125.34 ± 1.1% | not timed | not timed | 82.43 ± 0.2% | 11.56 ± 18.5% | not timed | not timed | 125.98 ± 2.0% | | 0.99 | 1.52 | 10.84 |
| unicode/word/boundary-long-english | 3466 | 612.59 ± 0.2% | not timed | not timed | 605.16 ± 0.1% | 32.25 ± 0.8% | not timed | not timed | 612.85 ± 0.5% | | 1.00 | 1.01 | 18.99 |
| unicode/word/around-holmes-english | 27 | 17957.83 ± 0.4% | not timed | not timed | 19422.36 ± 0.3% | 22.18 ± 0.6% | not timed | not timed | 17951.20 ± 0.4% | | 1.00 | 0.92 | 809.65 |
| wild/bibleref/long | 874 | 566.15 ± 0.3% | not timed | not timed | 582.24 ± 0.1% | 6.83 ± 0.3% | not timed | not timed | 565.61 ± 0.3% | | 1.00 | 0.97 | 82.94 |
| wild/bibleref/short | 30 | 28.01 ± 1.8% | not timed | not timed | 31.26 ± 0.4% | 13.88 ± 11.3% | not timed | not timed | 28.57 ± 3.5% | | 0.98 | 0.90 | 2.02 |
| wild/bibleref/line | 874 | 392.33 ± 4.0% | not timed | not timed | 216.42 ± 0.1% | 9.16 ± 8.6% | not timed | not timed | 392.25 ± 0.2% | | 1.00 | 1.81 | 42.85 |
| wild/caddy/caddy | 6 | 412.22 ± 1.8% | not timed | not timed | 241.73 ± 0.3% | 68.19 ± 16.7% | not timed | not timed | 412.57 ± 0.4% | | 1.00 | 1.71 | 6.05 |
| wild/dot-star-capture/rust-src-tools | 6 | 1046.83 ± 0.3% | not timed | not timed | 344.13 ± 0.2% | 13.47 ± 0.3% | not timed | not timed | 1046.34 ± 0.4% | | 1.00 | 3.04 | 77.69 |
| wild/ruff/noqa | 84 | 439.87 ± 0.2% | not timed | not timed | 465.67 ± 0.1% | 19.77 ± 2.0% | not timed | not timed | 439.23 ± 0.2% | | 1.00 | 0.94 | 22.24 |
| wild/ruff/unnecessary-coding-comment | 16 | 972.84 ± 0.6% | not timed | not timed | 700.40 ± 0.1% | 135.02 ± 11.0% | not timed | not timed | 972.30 ± 0.6% | | 1.00 | 1.39 | 7.21 |
| wild/ruff/string-quote-prefix | 2972 | 1409.59 ± 0.7% | not timed | not timed | 437.42 ± 0.2% | 373.13 ± 31.1% | not timed | not timed | 1411.21 ± 0.9% | | 1.00 | 3.22 | 3.78 |
| wild/ruff/space-around-operator | 1224378 | 221.97 ± 1.9% | not timed | not timed | 186.20 ± 0.0% | 18.40 ± 1.7% | not timed | not timed | 222.16 ± 2.0% | | 1.00 | 1.19 | 12.07 |
| wild/ruff/shebang | 282 | 1017.06 ± 0.5% | not timed | not timed | 325.37 ± 0.2% | 111.08 ± 9.1% | not timed | not timed | 1016.91 ± 0.5% | | 1.00 | 3.13 | 9.16 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13420.71 ± 0.7% | not timed | not timed | 13651.34 ± 0.8% | 6824.37 ± 0.5% | not timed | not timed | 13430.52 ± 1.1% | | 1.00 | 0.98 | 1.97 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12806.71 ± 0.7% | not timed | not timed | 13295.02 ± 2.0% | 6324.25 ± 0.6% | not timed | not timed | 12808.85 ± 0.6% | | 1.00 | 0.96 | 2.03 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12621.16 ± 0.8% | not timed | not timed | 13400.16 ± 0.9% | 6516.59 ± 2.4% | not timed | not timed | 12626.46 ± 1.2% | | 1.00 | 0.94 | 1.94 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9626.11 ± 0.3% | not timed | not timed | 13357.17 ± 0.7% | 6576.50 ± 0.4% | not timed | not timed | 9637.27 ± 0.7% | | 1.00 | 0.72 | 1.46 |
| wild/url/search | 234965 | 459.78 ± 0.5% | not timed | not timed | 64.68 ± 1.2% | 2.22 ± 0.3% | not timed | not timed | 450.68 ± 1.0% | | 1.02 | 7.11 | 207.55 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 45.8% | not timed | not timed | 0.01 ± 1.3% | 0.01 ± 17.1% | not timed | not timed | 0.03 ± 68.6% | | 0.99 | 2.95 | 3.88 |
| dictionary/compile/english-15 | 1 | 0.34 ± 0.4% | not timed | not timed | 0.07 ± 1.8% | 0.10 ± 11.7% | not timed | not timed | 0.34 ± 25.5% | | 1.00 | 5.11 | 3.46 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.22 ± 11.5% | not timed | not timed | 0.02 ± 1.1% | 34.74 ± 10.9% | not timed | not timed | 0.21 ± 2.3% | | 1.05 | 12.18 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.25 ± 2.4% | not timed | not timed | 11.55 ± 0.2% | 59.78 ± 19.9% | not timed | not timed | 46.19 ± 2.5% | | 1.00 | 4.01 | 0.77 |
| reported/i787-keywords/compile | 1 | 34.94 ± 4.8% | not timed | not timed | 2.09 ± 0.5% | 16.13 ± 35.1% | not timed | not timed | 35.51 ± 1.0% | | 0.98 | 16.68 | 2.17 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 362.74 ± 2.0% | not timed | not timed | 118.88 ± 0.0% | 572.52 ± 15.0% | not timed | not timed | 371.63 ± 3.7% | | 0.98 | 3.05 | 0.63 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.81 ± 17.3% | not timed | not timed | 4.10 ± 0.5% | 42.11 ± 13.1% | not timed | not timed | 46.10 ± 3.4% | | 0.99 | 11.17 | 1.09 |
| unicode/compile/one-letter | 53 | 6.49 ± 11.7% | not timed | not timed | 4.51 ± 0.4% | 63.39 ± 7.1% | not timed | not timed | 6.52 ± 3.6% | | 1.00 | 1.44 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.00 ± 13.8% | not timed | not timed | 0.10 ± 0.9% | 63.16 ± 10.9% | not timed | not timed | 0.99 ± 1.3% | | 1.01 | 10.55 | 0.0159 |
| unicode/compile/fifty-letters-ascii | 1 | 223.51 ± 11.9% | not timed | not timed | 51.78 ± 0.7% | 199.20 ± 25.7% | not timed | not timed | 225.30 ± 7.0% | | 0.99 | 4.32 | 1.12 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 348.58 ± 16.5% | not timed | not timed | 46.95 ± 0.4% | 653.75 ± 30.4% | not timed | not timed | 352.64 ± 1.6% | | 0.99 | 7.42 | 0.53 |
| unicode/compile/match-every-line-ascii | 4 | 615.90 ± 23.6% | not timed | not timed | 145.80 ± 0.4% | 656.01 ± 28.8% | not timed | not timed | 624.67 ± 4.2% | | 0.99 | 4.22 | 0.94 |
| unicode/compile/negated-class-matches-codepoint | 1 | 302.41 ± 6.8% | not timed | not timed | 50.84 ± 1.6% | 1226.31 ± 24.1% | not timed | not timed | 309.51 ± 1.2% | | 0.98 | 5.95 | 0.25 |
| wild/bibleref/compile | 3 | 5.69 ± 17.0% | not timed | not timed | 1.89 ± 0.4% | 29.72 ± 13.8% | not timed | not timed | 5.76 ± 21.0% | | 0.99 | 3.01 | 0.19 |
| wild/url/compile | 1 | 0.53 ± 14.3% | not timed | not timed | 0.14 ± 0.9% | 0.42 ± 24.2% | not timed | not timed | 0.54 ± 19.3% | | 0.99 | 3.84 | 1.28 |

