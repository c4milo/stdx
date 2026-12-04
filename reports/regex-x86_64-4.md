# bench-regex

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 9V74 80-Core Processor |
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
| literal: a word | 217 | 38897.85 ± 1.1% | 9355.11 ± 0.7% | 26.67 ± 0.6% | 30340.90 ± 0.8% | 9353.53 ± 9.6% | 10.00 ± 0.1% | 78.72 ± 4.3% | 38835.68 ± 0.4% | 4.16 | 1.00 | 1.28 | 4.16 |
| literal: a word that is not there | 0 | 50498.99 ± 47.2% | 8682.24 ± 84.4% | 26.75 ± 50.8% | 35658.66 ± 0.7% | 33829.49 ± 3.2% | 9.90 ± 0.3% | 76.43 ± 31.1% | 50447.95 ± 0.7% | 5.82 | 1.00 | 1.42 | 1.49 |
| literal: one of four words | 661 | 12466.68 ± 0.7% | 1284.30 ± 1.0% | 14.17 ± 10.7% | 8875.36 ± 1.3% | 19.17 ± 0.8% | 3.46 ± 3.2% | 6.17 ± 1.6% | 12455.32 ± 0.6% | 9.71 | 1.00 | 1.40 | 650.39 |
| literal: a word in any case | 217 | 34747.98 ± 0.4% | 1382.04 ± 1.1% | 19.80 ± 0.8% | 9018.61 ± 7.8% | 36.70 ± 1.2% | refused | differs | 34748.53 ± 0.4% | 25.14 | 1.00 | 3.85 | 946.72 |
| literal: an href attribute | 33 | 30898.43 ± 0.1% | 478.06 ± 0.1% | 25.70 ± 1.1% | 27158.08 ± 16.6% | 2298.70 ± 7.9% | 7.49 ± 0.2% | 70.79 ± 1.1% | 32281.48 ± 1.0% | 64.63 | 0.96 | 1.14 | 13.44 |
| literal: a word, second text | 123 | 41684.20 ± 16.0% | 4907.51 ± 8.4% | 26.23 ± 0.7% | 30754.46 ± 0.8% | 8813.73 ± 5.6% | 11.27 ± 0.3% | 67.96 ± 1.3% | 41748.98 ± 1.0% | 8.49 | 1.00 | 1.36 | 4.73 |
| class: two capitalized words | 1331 | 739.35 ± 3.6% | 474.93 ± 0.3% | 24.88 ± 0.4% | 445.95 ± 0.5% | 34.48 ± 0.5% | 8.53 ± 0.3% | 62.33 ± 23.0% | 860.05 ± 2.8% | 1.56 | 0.86 | 1.66 | 21.44 |
| class: a word that ends in ing | 3399 | 452.65 ± 1.5% | 452.80 ± 0.2% | 17.41 ± 19.2% | 419.09 ± 0.4% | 25.50 ± 8.9% | 4.81 ± 1.0% | 15.55 ± 1.1% | 451.86 ± 3.5% | 1.00 | 1.00 | 1.08 | 17.75 |
| class: a word in capitals | 2332 | 1204.17 ± 0.3% | 478.90 ± 0.1% | 26.16 ± 0.3% | 437.10 ± 0.7% | 36.97 ± 9.4% | 9.66 ± 0.6% | 78.65 ± 10.9% | 1205.63 ± 0.7% | 2.51 | 1.00 | 2.75 | 32.57 |
| class: a number | 8288 | 2358.40 ± 0.7% | 659.18 ± 0.2% | 26.44 ± 2.1% | 1404.69 ± 1.2% | 37.60 ± 13.8% | 0.30 ± 0.1% | 56.47 ± 1.4% | 2287.37 ± 16.8% | 3.58 | 1.03 | 1.68 | 62.72 |
| class: two capitalized words, second text | 5359 | 404.31 ± 0.1% | 406.77 ± 0.7% | 22.58 ± 1.0% | 371.55 ± 1.2% | 29.89 ± 13.3% | 9.83 ± 0.5% | 57.63 ± 0.8% | 403.95 ± 0.3% | 0.99 | 1.00 | 1.09 | 13.52 |
| other: a word between two words | 6104 | 672.21 ± 0.3% | 468.55 ± 0.4% | 22.38 ± 0.3% | 631.92 ± 0.4% | 94.92 ± 23.9% | 6.63 ± 0.2% | 63.43 ± 0.4% | 671.79 ± 1.4% | 1.43 | 1.00 | 1.06 | 7.08 |
| other: a number before a unit, second text | 1481 | 8241.56 ± 0.2% | 905.22 ± 0.4% | 25.13 ± 2.4% | 6411.32 ± 4.6% | 34.79 ± 1.0% | 10.30 ± 7.2% | 60.81 ± 7.7% | 8273.31 ± 0.6% | 9.10 | 1.00 | 1.29 | 236.92 |
| other: a heading's start tag | 110 | 19211.04 ± 0.2% | 580.34 ± 0.2% | 26.68 ± 5.3% | 2034.86 ± 1.6% | 1497.95 ± 9.7% | 9.21 ± 0.4% | 82.12 ± 0.7% | 19265.11 ± 0.2% | 33.10 | 1.00 | 9.44 | 12.82 |
| other: a whole word | 217 | 24465.03 ± 0.2% | 472.05 ± 0.3% | 25.48 ± 0.5% | 21980.11 ± 0.2% | 42.04 ± 0.5% | 8.66 ± 1.7% | 48.89 ± 0.4% | 24461.11 ± 13.7% | 51.83 | 1.00 | 1.11 | 582.01 |
| other: a line's first word, second text | 3716 | 2340.86 ± 1.8% | 463.98 ± 0.6% | 27.73 ± 3.1% | 1794.64 ± 1.5% | 53.74 ± 23.9% | refused | refused | 2333.95 ± 15.0% | 5.05 | 1.00 | 1.30 | 43.56 |
| other: fourteen octets before an x | 87 | 27293.57 ± 0.4% | 189.57 ± 2.5% | 7.29 ± 0.5% | 2762.76 ± 1.2% | 8.93 ± 0.9% | differs | 16.96 ± 0.6% | 27344.06 ± 0.9% | 143.97 | 1.00 | 9.88 | 3055.32 |
| other: a Greek word | 21815 | 440.08 ± 0.4% | 341.05 ± 0.6% | 34.61 ± 13.6% | 235.89 ± 1.4% | 43.84 ± 15.5% | differs | refused | 441.25 ± 0.3% | 1.29 | 1.00 | 1.87 | 10.04 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 25.01 ± 0.5% | 24.65 ± 0.3% | 0.84 ± 0.6% | 15.45 ± 2.8% | 2.20 ± 0.6% | differs | 3.15 ± 2.9% | 24.32 ± 11.7% | 1.01 | 1.03 | 1.62 | 11.35 |
| a UUID | 32895 | 21.54 ± 1.1% | 21.54 ± 0.2% | 0.69 ± 15.3% | 11.74 ± 0.4% | 2.39 ± 1.8% | 0.41 ± 0.4% | 2.89 ± 13.6% | 21.43 ± 19.9% | 1.00 | 1.01 | 1.84 | 9.02 |
| an IPv4 address | 33176 | 31.55 ± 2.1% | 31.40 ± 1.4% | 1.89 ± 2.5% | 22.09 ± 0.4% | 5.41 ± 1.6% | differs | 3.32 ± 0.3% | 31.56 ± 0.5% | 1.00 | 1.00 | 1.43 | 5.83 |
| a date and time | 32954 | 29.49 ± 0.6% | 28.55 ± 1.8% | 1.42 ± 18.3% | 16.81 ± 13.1% | 6.39 ± 4.7% | 0.71 ± 4.0% | 5.86 ± 13.7% | 29.26 ± 0.7% | 1.03 | 1.01 | 1.75 | 4.62 |
| a field path | 32606 | 27.21 ± 3.3% | 27.24 ± 0.8% | 0.94 ± 7.9% | 17.82 ± 0.8% | 2.70 ± 16.9% | differs | 2.29 ± 2.2% | 27.22 ± 0.6% | 1.00 | 1.00 | 1.53 | 10.09 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 8.55 ± 1.8% | 8.60 ± 0.6% | 8.63 ± 0.7% | 10.38 ± 1.6% | 4.60 ± 1.7% | 0.58 ± 0.4% | none | 8.58 ± 1.6% | 0.99 | 1.00 | 0.82 | 1.86 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 186.84 ± 0.1% | 186.70 ± 0.4% | 222.76 ± 0.8% | 79.12 ± 3.1% | 190.45 ± 2.2% | 537.38 ± 3.5% | 3850.00 ± 0.5% | 186.72 ± 0.2% | 1.00 | 1.00 | 2.36 | 0.98 |
| a UUID | 62 | 127.01 ± 0.2% | 127.08 ± 5.6% | 142.50 ± 1.4% | 45.26 ± 0.8% | 91.06 ± 1.5% | 197.86 ± 2.2% | 4334.68 ± 7.2% | 126.85 ± 5.3% | 1.00 | 1.00 | 2.81 | 1.39 |
| an IPv4 address | 29 | 350.13 ± 1.7% | 353.50 ± 14.6% | 509.20 ± 0.7% | 67.99 ± 1.3% | 113.74 ± 16.3% | 317.87 ± 20.1% | 6919.49 ± 13.1% | 354.38 ± 13.2% | 0.99 | 0.99 | 5.15 | 3.08 |
| a date and time | 56 | 263.15 ± 1.1% | 263.87 ± 0.6% | 338.30 ± 0.7% | 66.36 ± 1.6% | 124.03 ± 5.5% | 368.98 ± 4.9% | 4477.82 ± 7.8% | 263.57 ± 1.1% | 1.00 | 1.00 | 3.97 | 2.12 |
| a field path | 39 | 184.21 ± 0.7% | 184.40 ± 0.4% | 218.51 ± 0.9% | 72.57 ± 2.1% | 178.42 ± 2.2% | 577.87 ± 20.5% | 4710.51 ± 8.6% | 184.12 ± 2.0% | 1.00 | 1.00 | 2.54 | 1.03 |
| literal: a word | 7 | 534.82 ± 0.3% | 570.64 ± 0.3% | 1069.94 ± 2.9% | 483.93 ± 1.7% | 602.17 ± 2.8% | 1260.55 ± 24.0% | 26457.02 ± 1.4% | 535.37 ± 0.6% | 0.94 | 1.00 | 1.11 | 0.89 |
| literal: a word that is not there | 8 | 513.70 ± 0.2% | 551.62 ± 0.6% | 1000.72 ± 21.1% | 449.90 ± 1.3% | 589.86 ± 3.4% | 1158.60 ± 1.4% | 25954.56 ± 0.7% | 514.17 ± 0.2% | 0.93 | 1.00 | 1.14 | 0.87 |
| literal: one of four words | 26 | 202.75 ± 0.8% | 333.27 ± 0.8% | 461.50 ± 0.3% | 41.44 ± 0.9% | 228.48 ± 1.2% | 450.48 ± 1.8% | 16480.03 ± 3.8% | 202.60 ± 1.6% | 0.61 | 1.00 | 4.89 | 0.89 |
| literal: a word in any case | 11 | 367.14 ± 12.5% | 390.19 ± 0.7% | 589.41 ± 1.3% | 14.47 ± 0.7% | 623.61 ± 2.5% | refused | 21528.62 ± 0.3% | 370.11 ± 0.9% | 0.94 | 0.99 | 25.37 | 0.59 |
| literal: an href attribute | 12 | 290.16 ± 4.2% | 299.49 ± 0.7% | 405.32 ± 0.6% | 39.35 ± 0.9% | 441.39 ± 1.8% | 979.18 ± 6.0% | 19118.24 ± 51.2% | 290.83 ± 0.5% | 0.97 | 1.00 | 7.37 | 0.66 |
| literal: a word, second text | 10 | 477.69 ± 0.4% | 519.27 ± 0.3% | 901.79 ± 3.5% | 404.37 ± 2.3% | 514.31 ± 1.7% | 1018.97 ± 2.3% | 24958.98 ± 0.5% | 478.07 ± 0.2% | 0.92 | 1.00 | 1.18 | 0.93 |
| class: two capitalized words | 23 | 378.39 ± 5.9% | 414.78 ± 0.9% | 628.67 ± 1.2% | 93.14 ± 0.7% | 459.23 ± 1.7% | 972.91 ± 1.1% | 6280.82 ± 0.5% | 378.51 ± 1.6% | 0.91 | 1.00 | 4.06 | 0.82 |
| class: a word that ends in ing | 9 | 453.71 ± 0.8% | 524.45 ± 1.2% | 960.14 ± 18.0% | 118.76 ± 0.8% | 646.59 ± 2.4% | 1430.86 ± 0.7% | 14968.59 ± 0.6% | 453.26 ± 1.2% | 0.87 | 1.00 | 3.82 | 0.70 |
| class: a word in capitals | 16 | 417.87 ± 0.8% | 462.07 ± 0.9% | 795.71 ± 0.8% | 121.42 ± 6.8% | 686.42 ± 1.3% | 1373.43 ± 1.7% | 8214.41 ± 0.3% | 418.08 ± 0.3% | 0.90 | 1.00 | 3.44 | 0.61 |
| class: a number | 6 | 504.22 ± 0.4% | 568.84 ± 14.9% | 1138.11 ± 1.3% | 36.76 ± 0.2% | 1255.98 ± 1.6% | 2280.71 ± 4.3% | 20007.54 ± 0.7% | 505.40 ± 4.6% | 0.89 | 1.00 | 13.72 | 0.40 |
| class: two capitalized words, second text | 23 | 378.54 ± 26.0% | 414.80 ± 23.4% | 626.88 ± 15.2% | 92.58 ± 24.1% | 462.86 ± 2.4% | 945.22 ± 1.1% | 6282.78 ± 1.0% | 378.97 ± 0.3% | 0.91 | 1.00 | 4.09 | 0.82 |
| other: a word between two words | 13 | 453.28 ± 0.6% | 471.73 ± 1.2% | 779.30 ± 0.8% | 119.92 ± 4.9% | 450.54 ± 1.5% | 1037.84 ± 0.7% | 13979.36 ± 0.3% | 453.99 ± 5.7% | 0.96 | 1.00 | 3.78 | 1.01 |
| other: a number before a unit, second text | 15 | 320.90 ± 1.8% | 362.94 ± 1.0% | 543.32 ± 1.3% | 33.96 ± 3.8% | 557.88 ± 2.0% | 1127.35 ± 2.1% | 13760.82 ± 12.0% | 321.96 ± 1.5% | 0.88 | 1.00 | 9.45 | 0.58 |
| other: a heading's start tag | 13 | 297.54 ± 0.3% | 303.49 ± 0.1% | 411.92 ± 0.7% | 37.72 ± 0.5% | 544.08 ± 4.0% | 1081.91 ± 0.7% | 15891.83 ± 1.2% | 297.51 ± 0.3% | 0.98 | 1.00 | 7.89 | 0.55 |
| other: a whole word | 11 | 461.08 ± 0.8% | 486.24 ± 0.5% | 814.20 ± 0.9% | 110.62 ± 0.7% | 517.68 ± 3.2% | 1042.86 ± 4.7% | 24702.28 ± 32.1% | 460.88 ± 0.3% | 0.95 | 1.00 | 4.17 | 0.89 |
| other: a line's first word, second text | 17 | 427.97 ± 0.7% | 460.17 ± 0.5% | 775.35 ± 0.4% | 115.24 ± 1.1% | 610.37 ± 2.1% | refused | refused | 428.80 ± 0.5% | 0.93 | 1.00 | 3.71 | 0.70 |
| other: fourteen octets before an x | 16 | 83.77 ± 1.3% | 120.86 ± 1.0% | 142.89 ± 0.3% | 14.25 ± 0.5% | 405.76 ± 17.1% | 459.59 ± 0.7% | 12253.19 ± 0.6% | 84.03 ± 1.5% | 0.69 | 1.00 | 5.88 | 0.21 |
| other: a Greek word | 8 | 336.38 ± 0.4% | 478.04 ± 0.5% | 866.44 ± 0.6% | 49.16 ± 1.1% | 1231.71 ± 4.9% | 2162.20 ± 0.5% | refused | 332.76 ± 16.0% | 0.70 | 1.01 | 6.84 | 0.27 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 42122.05 ± 0.4% | not timed | not timed | 25837.12 ± 24.9% | 1982.47 ± 21.2% | not timed | not timed | 42190.59 ± 5.4% | | 1.00 | 1.63 | 21.25 |
| 01-literal/sherlock-casei-en | 522 | 34049.18 ± 1.7% | not timed | not timed | 7065.89 ± 0.1% | 25.95 ± 11.9% | not timed | not timed | 34127.74 ± 10.5% | | 1.00 | 4.82 | 1312.31 |
| 01-literal/sherlock-ru | 724 | 42669.87 ± 4.8% | not timed | not timed | 26782.76 ± 1.5% | 954.41 ± 19.9% | not timed | not timed | 42674.80 ± 9.4% | | 1.00 | 1.59 | 44.71 |
| 01-literal/sherlock-casei-ru | 746 | 9501.32 ± 0.8% | not timed | not timed | 6114.18 ± 1.1% | 28.81 ± 1.0% | not timed | not timed | 9496.25 ± 1.0% | | 1.00 | 1.55 | 329.84 |
| 01-literal/sherlock-zh | 30 | 45673.79 ± 0.4% | not timed | not timed | 33349.86 ± 2.0% | 1271.26 ± 4.1% | not timed | not timed | 45623.40 ± 0.6% | | 1.00 | 1.37 | 35.93 |
| 02-literal-alternate/sherlock-en | 714 | 11208.58 ± 1.6% | not timed | not timed | 8585.22 ± 11.6% | 12.94 ± 8.4% | not timed | not timed | 11187.32 ± 0.8% | | 1.00 | 1.31 | 866.32 |
| 02-literal-alternate/sherlock-casei-en | 725 | 3859.48 ± 6.5% | not timed | not timed | 1765.28 ± 1.1% | 9.00 ± 0.7% | not timed | not timed | 3845.14 ± 6.8% | | 1.00 | 2.19 | 428.63 |
| 02-literal-alternate/sherlock-ru | 899 | 8331.41 ± 0.3% | not timed | not timed | 7736.11 ± 0.7% | 19.73 ± 1.1% | not timed | not timed | 8341.34 ± 1.3% | | 1.00 | 1.08 | 422.21 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 1908.05 ± 3.5% | not timed | not timed | 918.66 ± 0.7% | 8.18 ± 2.2% | not timed | not timed | 1901.23 ± 4.4% | | 1.00 | 2.08 | 233.35 |
| 02-literal-alternate/sherlock-zh | 207 | 15919.95 ± 0.7% | not timed | not timed | 10031.25 ± 0.2% | 27.10 ± 10.9% | not timed | not timed | 15925.58 ± 26.1% | | 1.00 | 1.59 | 587.41 |
| 03-date/ascii | 111817 | 111.97 ± 1.5% | not timed | not timed | 77.66 ± 0.4% | 0.18 ± 4.1% | not timed | not timed | 112.30 ± 0.8% | | 1.00 | 1.44 | 614.70 |
| 04-ruff-noqa/real | 84 | 392.45 ± 0.5% | not timed | not timed | 394.30 ± 0.9% | 16.17 ± 0.4% | not timed | not timed | 392.12 ± 0.6% | | 1.00 | 1.00 | 24.26 |
| 04-ruff-noqa/tweaked | 44 | 708.83 ± 1.2% | not timed | not timed | 396.64 ± 0.6% | 289.72 ± 0.6% | not timed | not timed | 711.27 ± 11.4% | | 1.00 | 1.79 | 2.45 |
| 05-lexer-veryl/single | 124800 | 3.80 ± 3.8% | not timed | not timed | 3.87 ± 0.7% | 0.20 ± 6.9% | not timed | not timed | 3.84 ± 2.6% | | 0.99 | 0.98 | 18.61 |
| 06-cloud-flare-redos/original | 107 | 355.69 ± 0.6% | not timed | not timed | 177.66 ± 0.7% | 19.91 ± 0.5% | not timed | not timed | 355.31 ± 0.4% | | 1.00 | 2.00 | 17.86 |
| 06-cloud-flare-redos/simplified-short | 102 | 346.96 ± 1.0% | not timed | not timed | 181.06 ± 0.8% | 21.33 ± 0.2% | not timed | not timed | 352.92 ± 0.7% | | 0.98 | 1.92 | 16.27 |
| 06-cloud-flare-redos/simplified-long | 10000 | 453.51 ± 0.3% | not timed | not timed | 201.19 ± 0.4% | 21.88 ± 1.0% | not timed | not timed | 453.49 ± 0.3% | | 1.00 | 2.25 | 20.73 |
| 07-unicode-character-data/parse-line | 558784 | 193.26 ± 6.8% | not timed | not timed | 156.20 ± 5.2% | 36.29 ± 9.4% | not timed | not timed | 195.36 ± 2.2% | | 0.99 | 1.24 | 5.33 |
| 08-words/all-english | 56691 | 100.20 ± 8.3% | not timed | not timed | 65.86 ± 0.3% | 10.09 ± 12.1% | not timed | not timed | 98.81 ± 0.6% | | 1.01 | 1.52 | 9.93 |
| 08-words/long-english | 839 | 480.73 ± 0.1% | not timed | not timed | 453.26 ± 1.3% | 27.34 ± 1.3% | not timed | not timed | 481.08 ± 0.2% | | 1.00 | 1.06 | 17.58 |
| 09-aws-keys/full | 0 | 841.73 ± 0.4% | not timed | not timed | 428.84 ± 1.6% | 52.52 ± 3.0% | not timed | not timed | 841.04 ± 0.7% | | 1.00 | 1.96 | 16.03 |
| 09-aws-keys/quick | 0 | 934.94 ± 0.1% | not timed | not timed | 748.04 ± 29.8% | 327.98 ± 14.3% | not timed | not timed | 934.64 ± 0.5% | | 1.00 | 1.25 | 2.85 |
| 10-bounded-repeat/letters-en | 1833 | 525.36 ± 1.3% | not timed | not timed | 431.03 ± 2.4% | 17.36 ± 2.1% | not timed | not timed | 527.88 ± 1.2% | | 1.00 | 1.22 | 30.26 |
| 10-bounded-repeat/letters-ru | 3475 | 407.72 ± 2.2% | not timed | not timed | 374.80 ± 0.3% | 20.63 ± 7.0% | not timed | not timed | 405.02 ± 2.3% | | 1.01 | 1.09 | 19.76 |
| 10-bounded-repeat/context | 53 | 84.36 ± 5.6% | not timed | not timed | 54.54 ± 6.0% | 17.38 ± 3.0% | not timed | not timed | 85.35 ± 2.0% | | 0.99 | 1.55 | 4.85 |
| 10-bounded-repeat/capitals | 11 | 497.25 ± 7.9% | not timed | not timed | 469.27 ± 0.3% | 31.03 ± 0.6% | not timed | not timed | 498.27 ± 8.1% | | 1.00 | 1.06 | 16.03 |
| 11-unstructured-to-json/extract | 600 | 54.13 ± 1.1% | not timed | not timed | 63.15 ± 0.4% | 38.74 ± 8.4% | not timed | not timed | 53.72 ± 17.4% | | 1.01 | 0.86 | 1.40 |
| 12-dictionary/single | 1 | 395.17 ± 1.3% | not timed | not timed | 373.41 ± 0.1% | 0.31 ± 9.1% | not timed | not timed | 398.09 ± 2.7% | | 0.99 | 1.06 | 1291.38 |
| 14-quadratic/1x | 100 | 21.73 ± 1.5% | not timed | not timed | 9.45 ± 7.6% | 0.78 ± 8.2% | not timed | not timed | 21.75 ± 1.3% | | 1.00 | 2.30 | 27.81 |
| 14-quadratic/2x | 200 | 19.64 ± 0.7% | not timed | not timed | 4.75 ± 0.4% | 0.43 ± 20.4% | not timed | not timed | 19.64 ± 0.5% | | 1.00 | 4.14 | 45.75 |
| 14-quadratic/10x | 1000 | 11.76 ± 1.5% | not timed | not timed | 0.94 ± 0.3% | 0.09 ± 2.5% | not timed | not timed | 11.72 ± 0.7% | | 1.00 | 12.45 | 126.30 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 0.98 ± 1.1% | not timed | not timed | 0.37 ± 0.5% | 0.50 ± 4.3% | not timed | not timed | 0.98 ± 1.4% | | 1.00 | 2.64 | 1.97 |
| 04-ruff-noqa/compile-real | 1 | 94.49 ± 0.8% | not timed | not timed | 13.32 ± 8.1% | 129.55 ± 4.2% | not timed | not timed | 94.99 ± 8.3% | | 0.99 | 7.10 | 0.73 |
| 05-lexer-veryl/compile-single | 1 | 12.11 ± 1.5% | not timed | not timed | 2.31 ± 12.0% | 6.08 ± 2.7% | not timed | not timed | 12.16 ± 5.9% | | 1.00 | 5.24 | 1.99 |
| 07-unicode-character-data/compile | 1 | 100.54 ± 0.6% | not timed | not timed | 23.65 ± 0.9% | 33.83 ± 4.0% | not timed | not timed | 100.98 ± 0.8% | | 1.00 | 4.25 | 2.97 |
| 09-aws-keys/compile-full | 1 | 42.80 ± 19.2% | not timed | not timed | 7.69 ± 2.9% | 21.43 ± 5.8% | not timed | not timed | 42.70 ± 1.0% | | 1.00 | 5.57 | 2.00 |
| 09-aws-keys/compile-quick | 1 | 148.08 ± 2.0% | not timed | not timed | 45.03 ± 32.2% | 122.68 ± 3.4% | not timed | not timed | 150.92 ± 1.9% | | 0.98 | 3.29 | 1.21 |
| 10-bounded-repeat/compile-context | 1 | 45.28 ± 8.4% | not timed | not timed | 10.78 ± 7.2% | 15.76 ± 2.3% | not timed | not timed | 45.24 ± 2.3% | | 1.00 | 4.20 | 2.87 |
| 10-bounded-repeat/compile-capitals | 1 | 66.80 ± 1.1% | not timed | not timed | 7.68 ± 0.3% | 22.89 ± 19.4% | not timed | not timed | 66.26 ± 2.2% | | 1.01 | 8.69 | 2.92 |
| 11-unstructured-to-json/compile | 1 | 151.98 ± 1.5% | not timed | not timed | 36.91 ± 0.7% | 60.47 ± 21.3% | not timed | not timed | 153.66 ± 1.8% | | 0.99 | 4.12 | 2.51 |
| 12-dictionary/compile-single | 1 | 0.27 ± 9.9% | not timed | not timed | 0.07 ± 0.7% | 0.09 ± 21.2% | not timed | not timed | 0.27 ± 0.6% | | 1.00 | 4.03 | 3.10 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 6.11 ± 0.4% | not timed | not timed | 5.20 ± 19.4% | 0.52 ± 10.4% | not timed | not timed | 5.92 ± 0.3% | | 1.03 | 1.17 | 11.75 |
| dictionary/search/english-10 | 690 | 286.23 ± 12.5% | not timed | not timed | 118.35 ± 1.5% | 0.01 ± 0.4% | not timed | not timed | 286.61 ± 12.4% | | 1.00 | 2.42 | 53582.26 |
| dictionary/search/english-15 | 15 | 394.12 ± 1.3% | not timed | not timed | 373.86 ± 0.3% | 0.28 ± 0.7% | not timed | not timed | 397.87 ± 1.9% | | 0.99 | 1.05 | 1384.71 |
| folly/awyer-inn-busted | 1 | 18700.94 ± 1.0% | not timed | not timed | 102.53 ± 0.6% | 37.40 ± 1.4% | not timed | not timed | 18704.10 ± 0.3% | | 1.00 | 182.39 | 500.07 |
| folly/literal-never-match-rare | 0 | 52860.31 ± 0.5% | not timed | not timed | 36017.35 ± 1.0% | 53828.81 ± 1.0% | not timed | not timed | 52862.34 ± 1.1% | | 1.00 | 1.47 | 0.98 |
| folly/literal-never-match-frequent | 0 | 41175.08 ± 1.5% | not timed | not timed | 35790.90 ± 0.6% | 1997.06 ± 1.0% | not timed | not timed | 41577.03 ± 1.7% | | 0.99 | 1.15 | 20.62 |
| folly/literal-never-match-tricksy | 1 | 21201.82 ± 1.2% | not timed | not timed | 4770.16 ± 0.3% | 1333.48 ± 3.0% | not timed | not timed | 21154.28 ± 0.8% | | 1.00 | 4.44 | 15.90 |
| grep/every-line | 239963 | 1111.60 ± 15.6% | not timed | not timed | 754.27 ± 1.4% | 298.71 ± 30.1% | not timed | not timed | 1116.56 ± 3.1% | | 1.00 | 1.47 | 3.72 |
| grep/long-words-ascii | 5073 | 432.86 ± 0.4% | not timed | not timed | 386.28 ± 0.4% | 40.41 ± 12.5% | not timed | not timed | 432.75 ± 0.7% | | 1.00 | 1.12 | 10.71 |
| imported/leipzig/twain | 811 | 45534.52 ± 3.7% | not timed | not timed | 33890.92 ± 1.1% | 10409.31 ± 10.2% | not timed | not timed | 45532.27 ± 1.2% | | 1.00 | 1.34 | 4.37 |
| imported/leipzig/twain-insensitive | 965 | 12826.99 ± 15.1% | not timed | not timed | 10714.22 ± 0.4% | 34.12 ± 1.6% | not timed | not timed | 12842.58 ± 13.1% | | 1.00 | 1.20 | 375.93 |
| imported/leipzig/shing | 1540 | 23182.90 ± 1.1% | not timed | not timed | 17203.28 ± 1.6% | 29.22 ± 1.3% | not timed | not timed | 23179.13 ± 2.4% | | 1.00 | 1.35 | 793.34 |
| imported/leipzig/huck-saw | 262 | 20150.34 ± 1.7% | not timed | not timed | 14764.01 ± 0.4% | 27.49 ± 4.4% | not timed | not timed | 20242.46 ± 1.1% | | 1.00 | 1.36 | 732.97 |
| imported/leipzig/word-ending-nn | 262 | 472.89 ± 0.6% | not timed | not timed | 468.55 ± 0.3% | 21.22 ± 2.4% | not timed | not timed | 472.22 ± 0.4% | | 1.00 | 1.01 | 22.29 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 8848.89 ± 0.5% | not timed | not timed | 3044.89 ± 0.5% | 9.47 ± 1.7% | not timed | not timed | 8842.83 ± 1.7% | | 1.00 | 2.91 | 934.13 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 17083.66 ± 17.6% | not timed | not timed | 13860.94 ± 0.4% | 14.92 ± 1.5% | not timed | not timed | 17165.29 ± 1.0% | | 1.00 | 1.23 | 1145.09 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4234.10 ± 0.4% | not timed | not timed | 611.88 ± 14.4% | 9.49 ± 3.5% | not timed | not timed | 4231.42 ± 13.2% | | 1.00 | 6.92 | 446.23 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 14244.07 ± 1.6% | not timed | not timed | 466.74 ± 0.3% | 9.55 ± 1.0% | not timed | not timed | 14210.78 ± 3.0% | | 1.00 | 30.52 | 1492.11 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 13365.75 ± 4.9% | not timed | not timed | 467.51 ± 0.2% | 8.24 ± 3.2% | not timed | not timed | 13465.20 ± 8.3% | | 0.99 | 28.59 | 1621.25 |
| imported/leipzig/tom-river | 2 | 10153.74 ± 1.0% | not timed | not timed | 10510.93 ± 5.8% | 26.77 ± 2.3% | not timed | not timed | 10186.44 ± 0.5% | | 1.00 | 0.97 | 379.33 |
| imported/leipzig/ing | 78424 | 464.66 ± 0.4% | not timed | not timed | 435.19 ± 0.5% | 23.81 ± 4.2% | not timed | not timed | 462.31 ± 0.4% | | 1.01 | 1.07 | 19.52 |
| imported/leipzig/ing-whitespace | 55248 | 1469.27 ± 4.6% | not timed | not timed | 1670.91 ± 6.0% | 17.33 ± 2.5% | not timed | not timed | 1481.71 ± 0.9% | | 0.99 | 0.88 | 84.76 |
| imported/leipzig/awyer-inn | 209 | 8454.87 ± 0.5% | not timed | not timed | 10928.57 ± 0.3% | 19.43 ± 0.4% | not timed | not timed | 7833.96 ± 13.4% | | 1.08 | 0.77 | 435.22 |
| imported/leipzig/quotes-bounded | 8886 | 1772.59 ± 0.8% | not timed | not timed | 2559.80 ± 0.3% | 31.77 ± 0.9% | not timed | not timed | 1775.62 ± 0.4% | | 1.00 | 0.69 | 55.80 |
| imported/leipzig/non-ascii-alternate | 2 | 31618.26 ± 0.4% | not timed | not timed | 15414.17 ± 1.0% | 44.15 ± 1.1% | not timed | not timed | 31624.34 ± 0.6% | | 1.00 | 2.05 | 716.17 |
| imported/leipzig/math-symbols | 69 | 1880.93 ± 0.3% | not timed | not timed | 468.91 ± 0.5% | 30.59 ± 2.0% | not timed | not timed | 1881.01 ± 1.4% | | 1.00 | 4.01 | 61.49 |
| imported/leipzig/bounded-strings-ending-z | 0 | 473.28 ± 0.1% | not timed | not timed | 469.65 ± 0.4% | 19.77 ± 2.5% | not timed | not timed | 473.12 ± 0.5% | | 1.00 | 1.01 | 23.94 |
| imported/lh3lh3-reb/uri | 17549 | 753.63 ± 1.4% | not timed | not timed | 880.03 ± 12.9% | 21.95 ± 2.9% | not timed | not timed | 753.45 ± 0.3% | | 1.00 | 0.86 | 34.33 |
| imported/lh3lh3-reb/email | 15057 | 1172.07 ± 0.3% | not timed | not timed | 880.06 ± 0.8% | 26.04 ± 5.0% | not timed | not timed | 1172.50 ± 1.0% | | 1.00 | 1.33 | 45.01 |
| imported/lh3lh3-reb/date | 668 | 939.31 ± 0.5% | not timed | not timed | 791.59 ± 0.4% | 42.43 ± 7.0% | not timed | not timed | 940.85 ± 0.5% | | 1.00 | 1.19 | 22.14 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 590.90 ± 0.7% | not timed | not timed | 343.94 ± 0.3% | 12.91 ± 2.0% | not timed | not timed | 586.08 ± 0.3% | | 1.01 | 1.72 | 45.79 |
| imported/mariomka/email | 92 | 30855.73 ± 1.6% | not timed | not timed | 46712.60 ± 2.5% | 27.60 ± 5.5% | not timed | not timed | 30945.10 ± 0.9% | | 1.00 | 0.66 | 1117.92 |
| imported/mariomka/uri | 5301 | 5091.44 ± 1.0% | not timed | not timed | 6178.65 ± 1.1% | 27.61 ± 1.6% | not timed | not timed | 5098.70 ± 0.9% | | 1.00 | 0.82 | 184.38 |
| imported/mariomka/ip | 5 | 1935.92 ± 6.9% | not timed | not timed | 1798.14 ± 1.2% | 17.74 ± 1.0% | not timed | not timed | 1931.20 ± 6.1% | | 1.00 | 1.08 | 109.14 |
| imported/rsc/no-exponential | 0 | 680.81 ± 9.7% | not timed | not timed | 325.74 ± 10.2% | 18.94 ± 1.5% | not timed | not timed | 647.75 ± 1.7% | | 1.05 | 2.09 | 35.95 |
| imported/rsc/literal | 1 | 2087.12 ± 3.3% | not timed | not timed | 1708.19 ± 0.2% | 183.78 ± 21.2% | not timed | not timed | 2081.72 ± 52.6% | | 1.00 | 1.22 | 11.36 |
| imported/rsc/not-literal | 2 | 798.86 ± 17.7% | not timed | not timed | 658.27 ± 8.7% | 40.26 ± 1.4% | not timed | not timed | 828.18 ± 0.9% | | 0.96 | 1.21 | 19.84 |
| imported/rsc/match-class | 1 | 1575.00 ± 2.8% | not timed | not timed | 1407.37 ± 1.3% | 50.18 ± 1.3% | not timed | not timed | 1578.68 ± 0.6% | | 1.00 | 1.12 | 31.39 |
| imported/rsc/match-class-in-range | 1 | 1582.92 ± 0.6% | not timed | not timed | 2600.12 ± 0.9% | 51.08 ± 11.2% | not timed | not timed | 1539.18 ± 3.6% | | 1.03 | 0.61 | 30.99 |
| imported/rsc/match-class-unicode | 1 | 443.25 ± 12.4% | not timed | not timed | 406.09 ± 0.5% | 50.57 ± 13.3% | not timed | not timed | 442.51 ± 0.8% | | 1.00 | 1.09 | 8.76 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1189.64 ± 3.3% | not timed | not timed | 886.54 ± 1.0% | 253.36 ± 2.4% | not timed | not timed | 1189.19 ± 0.4% | | 1.00 | 1.34 | 4.70 |
| imported/rsc/anchored-literal-long-non-match | 0 | 17864.42 ± 1.3% | not timed | not timed | 13297.52 ± 27.5% | 3715.37 ± 7.4% | not timed | not timed | 17857.58 ± 0.5% | | 1.00 | 1.34 | 4.81 |
| imported/rsc/anchored-literal-short-match | 4 | 630.17 ± 0.5% | not timed | not timed | 427.15 ± 1.4% | 83.19 ± 53.9% | not timed | not timed | 630.77 ± 12.2% | | 1.00 | 1.48 | 7.58 |
| imported/rsc/anchored-literal-long-match | 4 | 9431.44 ± 7.9% | not timed | not timed | 6668.76 ± 4.5% | 1268.62 ± 10.6% | not timed | not timed | 9428.10 ± 5.8% | | 1.00 | 1.41 | 7.43 |
| imported/rsc/one-pass-short | 17 | 400.40 ± 2.7% | not timed | not timed | 195.34 ± 1.3% | 27.77 ± 11.5% | not timed | not timed | 391.52 ± 1.7% | | 1.02 | 2.05 | 14.42 |
| imported/rsc/one-pass-short-not | 17 | 249.28 ± 16.0% | not timed | not timed | 210.79 ± 0.3% | 28.71 ± 10.9% | not timed | not timed | 252.66 ± 5.0% | | 0.99 | 1.18 | 8.68 |
| imported/rsc/one-pass-long-prefix | 26 | 348.79 ± 12.9% | not timed | not timed | 250.33 ± 0.8% | 99.25 ± 20.2% | not timed | not timed | 353.45 ± 2.2% | | 0.99 | 1.39 | 3.51 |
| imported/rsc/one-pass-long-prefix-not | 26 | 321.43 ± 7.6% | not timed | not timed | 250.86 ± 0.3% | 65.51 ± 15.7% | not timed | not timed | 353.00 ± 2.2% | | 0.91 | 1.28 | 4.91 |
| imported/rsc/long-needle1 | 31 | 53482.22 ± 0.6% | not timed | not timed | 35593.37 ± 1.6% | 3.16 ± 1.0% | not timed | not timed | 53419.04 ± 1.1% | | 1.00 | 1.50 | 16923.33 |
| imported/rsc/long-needle2 | 31 | 52726.67 ± 25.3% | not timed | not timed | 176.72 ± 0.2% | 3.16 ± 1.0% | not timed | not timed | 53436.60 ± 0.2% | | 0.99 | 298.36 | 16674.73 |
| imported/rsc/easy0-32 | 26 | 1444.47 ± 6.3% | not timed | not timed | 1306.92 ± 0.5% | 129.97 ± 28.4% | not timed | not timed | 1444.87 ± 17.1% | | 1.00 | 1.11 | 11.11 |
| imported/rsc/easy0-1k | 26 | 16108.53 ± 29.0% | not timed | not timed | 16002.58 ± 0.9% | 1972.30 ± 18.8% | not timed | not timed | 16819.84 ± 30.9% | | 0.96 | 1.01 | 8.17 |
| imported/rsc/easy0-32k | 26 | 51063.72 ± 25.7% | not timed | not timed | 33907.31 ± 36.4% | 20254.20 ± 2.0% | not timed | not timed | 50626.60 ± 1.6% | | 1.01 | 1.51 | 2.52 |
| imported/rsc/easy0-1mb | 26 | 56749.85 ± 0.8% | not timed | not timed | 35296.44 ± 12.5% | 52138.83 ± 30.8% | not timed | not timed | 56774.57 ± 4.0% | | 1.00 | 1.61 | 1.09 |
| imported/rsc/easy1-32 | 19 | 712.59 ± 0.5% | not timed | not timed | 591.06 ± 3.5% | 125.08 ± 16.0% | not timed | not timed | 704.66 ± 8.6% | | 1.01 | 1.21 | 5.70 |
| imported/rsc/easy1-1k | 19 | 14629.24 ± 10.7% | not timed | not timed | 11750.47 ± 0.5% | 2125.47 ± 18.8% | not timed | not timed | 14566.44 ± 1.1% | | 1.00 | 1.24 | 6.88 |
| imported/rsc/easy1-32k | 19 | 458076.16 ± 10.1% | not timed | not timed | 380044.15 ± 1.4% | 22506.30 ± 41.8% | not timed | not timed | 454684.79 ± 2.8% | | 1.01 | 1.21 | 20.35 |
| imported/rsc/easy1-1mb | 19 | 14620393.41 ± 20.4% | not timed | not timed | 12078677.21 ± 17.2% | 52696.56 ± 0.6% | not timed | not timed | 14543991.54 ± 5.1% | | 1.01 | 1.21 | 277.44 |
| imported/rsc/medium-32 | 27 | 669.43 ± 0.8% | not timed | not timed | 577.11 ± 0.4% | 63.21 ± 9.8% | not timed | not timed | 668.44 ± 1.3% | | 1.00 | 1.16 | 10.59 |
| imported/rsc/medium-1k | 27 | 11920.82 ± 0.5% | not timed | not timed | 10277.04 ± 0.4% | 63.36 ± 0.3% | not timed | not timed | 11884.15 ± 1.7% | | 1.00 | 1.16 | 188.14 |
| imported/rsc/medium-32k | 27 | 371438.97 ± 0.6% | not timed | not timed | 319817.77 ± 4.2% | 42.03 ± 0.6% | not timed | not timed | 369558.54 ± 0.8% | | 1.01 | 1.16 | 8838.34 |
| imported/rsc/medium-1mb | 27 | 11881789.54 ± 0.3% | not timed | not timed | 10219546.62 ± 0.5% | 42.25 ± 1.9% | not timed | not timed | 11868514.58 ± 1.1% | | 1.00 | 1.16 | 281218.74 |
| imported/rsc/hard-32 | 58 | 349.10 ± 0.3% | not timed | not timed | 306.11 ± 0.2% | 41.25 ± 18.7% | not timed | not timed | 349.86 ± 1.9% | | 1.00 | 1.14 | 8.46 |
| imported/rsc/hard-1k | 27 | 11494.88 ± 14.7% | not timed | not timed | 10170.34 ± 8.2% | 34.53 ± 23.0% | not timed | not timed | 11462.96 ± 0.5% | | 1.00 | 1.13 | 332.90 |
| imported/rsc/hard-32k | 27 | 358946.35 ± 0.4% | not timed | not timed | 317756.82 ± 0.4% | 25.60 ± 0.3% | not timed | not timed | 357955.69 ± 1.2% | | 1.00 | 1.13 | 14023.70 |
| imported/rsc/hard-1mb | 51 | 6965076.98 ± 0.4% | not timed | not timed | 6086917.55 ± 0.9% | 25.73 ± 0.6% | not timed | not timed | 6959233.26 ± 0.6% | | 1.00 | 1.14 | 270731.21 |
| imported/rsc/reallyhard0-32 | 58 | 222.95 ± 0.1% | not timed | not timed | 190.90 ± 0.6% | 41.16 ± 7.2% | not timed | not timed | 221.17 ± 2.7% | | 1.01 | 1.17 | 5.42 |
| imported/rsc/reallyhard0-1k | 27 | 458.73 ± 7.2% | not timed | not timed | 449.95 ± 0.8% | 34.22 ± 1.8% | not timed | not timed | 459.17 ± 0.2% | | 1.00 | 1.02 | 13.41 |
| imported/rsc/reallyhard0-32k | 27 | 472.10 ± 0.6% | not timed | not timed | 467.33 ± 0.4% | 25.48 ± 29.6% | not timed | not timed | 472.14 ± 1.5% | | 1.00 | 1.01 | 18.53 |
| imported/rsc/reallyhard0-1mb | 51 | 473.30 ± 0.2% | not timed | not timed | 468.90 ± 0.2% | 25.65 ± 0.6% | not timed | not timed | 473.45 ± 0.2% | | 1.00 | 1.01 | 18.46 |
| imported/rsc/reallyreallyhard0-32 | 47 | 263.60 ± 1.9% | not timed | not timed | 162.89 ± 3.0% | 50.36 ± 43.7% | not timed | not timed | 263.20 ± 1.7% | | 1.00 | 1.62 | 5.23 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6062.23 ± 10.4% | not timed | not timed | 5949.46 ± 1.4% | 28.56 ± 0.2% | not timed | not timed | 6134.16 ± 5.8% | | 0.99 | 1.02 | 212.25 |
| imported/rsc/reallyreallyhard0-32k | 16 | 40764.05 ± 0.3% | not timed | not timed | 28430.57 ± 0.7% | 20.81 ± 1.2% | not timed | not timed | 40593.08 ± 1.4% | | 1.00 | 1.43 | 1958.77 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 50436.18 ± 0.6% | not timed | not timed | 35504.43 ± 1.1% | 20.91 ± 28.4% | not timed | not timed | 50195.43 ± 1.3% | | 1.00 | 1.42 | 2411.56 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 255.44 ± 4.0% | not timed | not timed | 168.05 ± 0.4% | 50.58 ± 3.3% | not timed | not timed | 254.60 ± 10.8% | | 1.00 | 1.52 | 5.05 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 4479.03 ± 2.3% | not timed | not timed | 5831.05 ± 1.0% | 28.22 ± 3.4% | not timed | not timed | 4508.35 ± 0.4% | | 0.99 | 0.77 | 158.73 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 36706.82 ± 0.3% | not timed | not timed | 28792.38 ± 0.4% | 20.99 ± 0.3% | not timed | not timed | 36705.92 ± 0.1% | | 1.00 | 1.27 | 1748.57 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 50094.64 ± 0.5% | not timed | not timed | 35256.39 ± 1.1% | 20.89 ± 0.8% | not timed | not timed | 50429.47 ± 0.4% | | 0.99 | 1.42 | 2398.05 |
| imported/sherlock/name-sherlock | 776 | 40926.76 ± 2.0% | not timed | not timed | 31076.97 ± 0.8% | 10981.50 ± 27.0% | not timed | not timed | 41032.36 ± 2.6% | | 1.00 | 1.32 | 3.73 |
| imported/sherlock/name-holmes | 2766 | 22718.94 ± 5.5% | not timed | not timed | 23519.11 ± 22.9% | 3125.77 ± 29.9% | not timed | not timed | 22812.67 ± 9.1% | | 1.00 | 0.97 | 7.27 |
| imported/sherlock/name-sherlock-holmes | 1365 | 41290.38 ± 1.7% | not timed | not timed | 31209.12 ± 1.6% | 8186.99 ± 50.8% | not timed | not timed | 41296.60 ± 0.8% | | 1.00 | 1.32 | 5.04 |
| imported/sherlock/name-sherlock-casei | 816 | 37377.47 ± 31.8% | not timed | not timed | 9116.01 ± 0.5% | 26.15 ± 1.5% | not timed | not timed | 37465.54 ± 2.7% | | 1.00 | 4.10 | 1429.16 |
| imported/sherlock/name-holmes-casei | 2802 | 18462.92 ± 5.8% | not timed | not timed | 5991.44 ± 5.3% | 33.03 ± 44.4% | not timed | not timed | 18489.85 ± 0.4% | | 1.00 | 3.08 | 558.98 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 29942.20 ± 0.6% | not timed | not timed | 8816.74 ± 0.5% | 26.38 ± 1.0% | not timed | not timed | 29970.98 ± 15.5% | | 1.00 | 3.40 | 1135.07 |
| imported/sherlock/name-whitespace | 1461 | 21859.57 ± 3.5% | not timed | not timed | 21839.83 ± 1.2% | 7231.87 ± 19.3% | not timed | not timed | 22013.29 ± 2.0% | | 0.99 | 1.00 | 3.02 |
| imported/sherlock/name-alt1 | 1142 | 22689.68 ± 2.2% | not timed | not timed | 22830.50 ± 28.1% | 4354.90 ± 31.5% | not timed | not timed | 22695.03 ± 2.4% | | 1.00 | 0.99 | 5.21 |
| imported/sherlock/name-alt2 | 3542 | 13924.23 ± 1.2% | not timed | not timed | 7971.99 ± 0.1% | 27.65 ± 2.2% | not timed | not timed | 13949.66 ± 0.8% | | 1.00 | 1.75 | 503.62 |
| imported/sherlock/name-alt3 | 4507 | 9362.99 ± 1.0% | not timed | not timed | 7275.04 ± 0.8% | 8.76 ± 0.4% | not timed | not timed | 9380.36 ± 1.6% | | 1.00 | 1.29 | 1069.10 |
| imported/sherlock/name-alt3-casei | 4593 | 2684.58 ± 4.8% | not timed | not timed | 1013.93 ± 0.4% | 5.78 ± 15.8% | not timed | not timed | 2700.21 ± 5.8% | | 0.99 | 2.65 | 464.75 |
| imported/sherlock/name-alt4 | 3686 | 7716.43 ± 2.4% | not timed | not timed | 6411.26 ± 0.5% | 27.58 ± 0.7% | not timed | not timed | 7717.82 ± 0.4% | | 1.00 | 1.20 | 279.75 |
| imported/sherlock/name-alt4-casei | 4254 | 4259.78 ± 1.2% | not timed | not timed | 3488.68 ± 1.8% | 16.12 ± 0.3% | not timed | not timed | 4257.15 ± 1.4% | | 1.00 | 1.22 | 264.29 |
| imported/sherlock/name-alt5 | 4028 | 11584.40 ± 2.0% | not timed | not timed | 7633.58 ± 12.2% | 19.21 ± 15.1% | not timed | not timed | 11629.45 ± 0.5% | | 1.00 | 1.52 | 602.91 |
| imported/sherlock/name-alt5-casei | 4104 | 5413.49 ± 7.0% | not timed | not timed | 2333.98 ± 1.3% | 11.76 ± 4.7% | not timed | not timed | 5437.97 ± 1.2% | | 1.00 | 2.32 | 460.47 |
| imported/sherlock/no-match-uncommon | 0 | 53079.82 ± 5.9% | not timed | not timed | 45110.75 ± 0.3% | 44433.57 ± 0.9% | not timed | not timed | 53107.85 ± 11.0% | | 1.00 | 1.18 | 1.19 |
| imported/sherlock/no-match-common | 0 | 51977.07 ± 0.4% | not timed | not timed | 45024.43 ± 0.4% | 1661.37 ± 6.8% | not timed | not timed | 51955.90 ± 0.2% | | 1.00 | 1.15 | 31.29 |
| imported/sherlock/no-match-really-common | 0 | 40549.73 ± 2.4% | not timed | not timed | 38654.33 ± 0.2% | 1675.90 ± 0.9% | not timed | not timed | 40568.67 ± 0.3% | | 1.00 | 1.05 | 24.20 |
| imported/sherlock/the-lower | 21654 | 2543.19 ± 18.3% | not timed | not timed | 3546.82 ± 0.5% | 229.52 ± 19.1% | not timed | not timed | 2578.66 ± 2.0% | | 0.99 | 0.72 | 11.08 |
| imported/sherlock/the-upper | 2223 | 17330.54 ± 0.4% | not timed | not timed | 22756.98 ± 22.8% | 2674.52 ± 16.8% | not timed | not timed | 17395.60 ± 1.2% | | 1.00 | 0.76 | 6.48 |
| imported/sherlock/the-casei | 23961 | 2303.18 ± 0.3% | not timed | not timed | 1042.77 ± 0.2% | 32.05 ± 37.4% | not timed | not timed | 2329.97 ± 1.3% | | 0.99 | 2.21 | 71.85 |
| imported/sherlock/everything-greedy | 581881 | 225.58 ± 0.6% | not timed | not timed | 134.73 ± 0.6% | 23.87 ± 31.9% | not timed | not timed | 225.76 ± 13.3% | | 1.00 | 1.67 | 9.45 |
| imported/sherlock/everything-greedy-nl | 594933 | 395.77 ± 0.3% | not timed | not timed | 174.35 ± 23.2% | 26.94 ± 2.0% | not timed | not timed | 396.19 ± 0.8% | | 1.00 | 2.27 | 14.69 |
| imported/sherlock/letters | 447175 | 48.26 ± 9.1% | not timed | not timed | 23.91 ± 20.8% | 5.48 ± 25.8% | not timed | not timed | 50.58 ± 8.7% | | 0.95 | 2.02 | 8.81 |
| imported/sherlock/letters-upper | 14180 | 346.56 ± 2.2% | not timed | not timed | 286.74 ± 1.2% | 24.29 ± 28.4% | not timed | not timed | 346.96 ± 0.8% | | 1.00 | 1.21 | 14.27 |
| imported/sherlock/letters-lower | 432995 | 51.07 ± 1.5% | not timed | not timed | 26.02 ± 0.8% | 5.09 ± 22.8% | not timed | not timed | 50.91 ± 1.3% | | 1.00 | 1.96 | 10.03 |
| imported/sherlock/words | 447639 | 94.81 ± 0.7% | not timed | not timed | 58.32 ± 1.4% | 10.92 ± 35.8% | not timed | not timed | 95.06 ± 35.1% | | 1.00 | 1.63 | 8.68 |
| imported/sherlock/before-holmes | 4073 | 10545.52 ± 0.8% | not timed | not timed | 10132.72 ± 0.7% | 19.82 ± 17.5% | not timed | not timed | 10380.94 ± 0.5% | | 1.02 | 1.04 | 531.94 |
| imported/sherlock/before-after-holmes | 2593 | 10141.10 ± 1.1% | not timed | not timed | 11597.00 ± 0.4% | 20.07 ± 0.5% | not timed | not timed | 10230.76 ± 0.6% | | 0.99 | 0.87 | 505.41 |
| imported/sherlock/holmes-cochar-watson | 150 | 7696.05 ± 0.4% | not timed | not timed | 6015.80 ± 1.2% | 27.02 ± 1.3% | not timed | not timed | 7897.78 ± 2.7% | | 0.97 | 1.28 | 284.83 |
| imported/sherlock/holmes-coword-watson | 14309 | 981.62 ± 0.7% | not timed | not timed | 956.10 ± 0.1% | 5.92 ± 1.1% | not timed | not timed | 986.58 ± 0.6% | | 0.99 | 1.03 | 165.68 |
| imported/sherlock/quotes | 14437 | 1173.91 ± 2.0% | not timed | not timed | 1728.11 ± 1.5% | 28.97 ± 32.8% | not timed | not timed | 1172.36 ± 12.7% | | 1.00 | 0.68 | 40.52 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 27366.92 ± 0.3% | not timed | not timed | 24303.58 ± 1.6% | 31.12 ± 1.0% | not timed | not timed | 27143.76 ± 0.6% | | 1.01 | 1.13 | 879.36 |
| imported/sherlock/word-ending-n | 35297 | 364.82 ± 0.6% | not timed | not timed | 306.18 ± 0.3% | 20.03 ± 0.8% | not timed | not timed | 364.96 ± 2.4% | | 1.00 | 1.19 | 18.22 |
| imported/sherlock/repeated-class-negation | 2130 | 12905.25 ± 1.5% | not timed | not timed | 12595.27 ± 3.0% | 8.53 ± 15.4% | not timed | not timed | 12979.03 ± 0.5% | | 0.99 | 1.02 | 1513.77 |
| imported/sherlock/ing-suffix | 20547 | 443.62 ± 0.8% | not timed | not timed | 397.35 ± 0.4% | 23.94 ± 18.3% | not timed | not timed | 442.46 ± 1.2% | | 1.00 | 1.12 | 18.53 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1331.14 ± 2.5% | not timed | not timed | 2256.27 ± 1.6% | 16.43 ± 1.3% | not timed | not timed | 1341.90 ± 2.9% | | 0.99 | 0.59 | 81.03 |
| opt/accelerate/whole-line | 239963 | 389.61 ± 10.2% | not timed | not timed | 321.68 ± 0.3% | 72.02 ± 17.5% | not timed | not timed | 388.97 ± 0.9% | | 1.00 | 1.21 | 5.41 |
| opt/accelerate/non-dna | 16745 | 354.60 ± 0.8% | not timed | not timed | 340.78 ± 0.8% | 24.69 ± 58.9% | not timed | not timed | 354.53 ± 0.3% | | 1.00 | 1.04 | 14.36 |
| opt/backtrack/words-english | 40536 | 104.20 ± 6.4% | not timed | not timed | 85.56 ± 1.8% | 17.05 ± 5.8% | not timed | not timed | 104.36 ± 4.3% | | 1.00 | 1.22 | 6.11 |
| opt/fixed-length/too-small-ascii | 0 | 999.67 ± 32.4% | not timed | not timed | 548.96 ± 0.4% | 86.82 ± 2.7% | not timed | not timed | 1060.60 ± 6.0% | | 0.94 | 1.82 | 11.51 |
| opt/fixed-length/too-big-ascii | 0 | 8685.42 ± 0.2% | not timed | not timed | 4883.70 ± 16.7% | 115.26 ± 1.3% | not timed | not timed | 8686.23 ± 3.0% | | 1.00 | 1.78 | 75.36 |
| opt/fixed-length/go33484-1 | 0 | 1669311.64 ± 6.3% | not timed | not timed | 945275.71 ± 0.8% | 66342.43 ± 6.7% | not timed | not timed | 1668633.55 ± 6.1% | | 1.00 | 1.77 | 25.16 |
| opt/fixed-length/go33484-2 | 0 | 1670866.10 ± 0.5% | not timed | not timed | 942713.83 ± 0.4% | 22589.22 ± 2.4% | not timed | not timed | 1667541.96 ± 1.8% | | 1.00 | 1.77 | 73.97 |
| opt/fixed-length/go33484-3 | 0 | 167137.52 ± 1.2% | not timed | not timed | 94615.97 ± 5.5% | 686.34 ± 4.4% | not timed | not timed | 166698.77 ± 1.1% | | 1.00 | 1.77 | 243.52 |
| opt/literal-alt/one-pattern | 1 | 470.56 ± 3.1% | not timed | not timed | 442.13 ± 0.7% | 0.29 ± 7.4% | not timed | not timed | 471.06 ± 2.0% | | 1.00 | 1.06 | 1623.79 |
| opt/onepass/fn-predicate | 916 | 336.89 ± 0.6% | not timed | not timed | 307.56 ± 0.6% | 157.43 ± 30.2% | not timed | not timed | 334.69 ± 2.3% | | 1.01 | 1.10 | 2.14 |
| opt/onepass/first-three-words-english | 35128 | 134.28 ± 6.8% | not timed | not timed | 181.75 ± 0.8% | 64.11 ± 15.1% | not timed | not timed | 137.84 ± 1.2% | | 0.97 | 0.74 | 2.09 |
| opt/prefilter/literal-english | 1 | 52765.33 ± 0.1% | not timed | not timed | 36026.12 ± 1.6% | 20502.48 ± 0.3% | not timed | not timed | 52784.77 ± 0.6% | | 1.00 | 1.46 | 2.57 |
| opt/prefilter/literal-casei-english | 1 | 39044.72 ± 3.0% | not timed | not timed | 11380.68 ± 0.2% | 25.59 ± 1.1% | not timed | not timed | 38797.53 ± 2.5% | | 1.01 | 3.43 | 1525.91 |
| opt/prefilter/literal-russian | 1 | 54061.73 ± 15.6% | not timed | not timed | 35983.23 ± 6.2% | 1392.20 ± 1.4% | not timed | not timed | 54049.71 ± 0.2% | | 1.00 | 1.50 | 38.83 |
| opt/prefilter/literal-casei-russian | 1 | 21233.58 ± 22.6% | not timed | not timed | 8708.12 ± 0.3% | 29.15 ± 0.4% | not timed | not timed | 21189.05 ± 1.0% | | 1.00 | 2.44 | 728.48 |
| opt/prefilter/rust-functions | 948 | 11536.43 ± 1.7% | not timed | not timed | 9997.81 ± 1.1% | 1416.61 ± 10.0% | not timed | not timed | 11617.95 ± 2.3% | | 0.99 | 1.15 | 8.14 |
| opt/reverse-anchored/word-end | 1 | 27783634.06 ± 15.0% | not timed | not timed | 21240237.82 ± 2.8% | 35.52 ± 0.7% | not timed | not timed | 27742087.97 ± 2.0% | | 1.00 | 1.31 | 782203.00 |
| opt/reverse-inner/holmes | 2593 | 10144.23 ± 0.5% | not timed | not timed | 11454.27 ± 0.6% | 18.42 ± 1.4% | not timed | not timed | 10228.83 ± 0.7% | | 0.99 | 0.89 | 550.73 |
| opt/reverse-inner/email | 47 | 64400.94 ± 1.2% | not timed | not timed | 71796.58 ± 0.3% | 25.48 ± 6.5% | not timed | not timed | 64656.28 ± 1.1% | | 1.00 | 0.90 | 2527.93 |
| opt/reverse-inner/factored-prefix | 3542 | 464.34 ± 2.2% | not timed | not timed | 454.72 ± 3.7% | 10.16 ± 3.8% | not timed | not timed | 464.76 ± 6.8% | | 1.00 | 1.02 | 45.70 |
| opt/reverse-inner/no-quadratic-backward | 0 | 18010.50 ± 0.4% | not timed | not timed | 469.26 ± 0.2% | 66.08 ± 4.9% | not timed | not timed | 17881.39 ± 72.2% | | 1.01 | 38.38 | 272.54 |
| opt/reverse-inner/no-quadratic-forward | 0 | 551.16 ± 12.3% | not timed | not timed | 216.97 ± 1.0% | 19.04 ± 0.6% | not timed | not timed | 551.05 ± 4.9% | | 1.00 | 2.54 | 28.94 |
| opt/reverse-suffix/holmes | 4073 | 10553.41 ± 0.5% | not timed | not timed | 10212.68 ± 4.4% | 19.79 ± 0.4% | not timed | not timed | 10335.71 ± 1.3% | | 1.02 | 1.03 | 533.18 |
| opt/reverse-suffix/no-quadratic | 0 | 18020.53 ± 1.3% | not timed | not timed | 468.75 ± 0.4% | 58.64 ± 1.0% | not timed | not timed | 17972.80 ± 3.4% | | 1.00 | 38.44 | 307.30 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 140.91 ± 3.5% | not timed | not timed | 141.95 ± 0.4% | 12.01 ± 28.5% | not timed | not timed | 141.86 ± 16.0% | | 0.99 | 0.99 | 11.73 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 141.32 ± 24.9% | not timed | not timed | 139.03 ± 0.4% | 12.38 ± 17.3% | not timed | not timed | 141.64 ± 43.7% | | 1.00 | 1.02 | 11.41 |
| reported/i1095-word-repetition/unicode-search | 512 | 113.34 ± 60.8% | not timed | not timed | 0.37 ± 0.6% | 78.59 ± 0.5% | not timed | not timed | 114.89 ± 60.4% | | 0.99 | 304.98 | 1.44 |
| reported/i1095-word-repetition/ascii-search | 256 | 236.03 ± 0.4% | not timed | not timed | 220.63 ± 0.3% | 81.15 ± 12.7% | not timed | not timed | 235.02 ± 2.3% | | 1.00 | 1.07 | 2.91 |
| reported/i13-subset-regex/original-ascii | 4094 | 8873.45 ± 0.9% | not timed | not timed | 3071.69 ± 0.8% | 9.38 ± 1.8% | not timed | not timed | 8851.76 ± 3.9% | | 1.00 | 2.89 | 945.99 |
| reported/i13-subset-regex/original-unicode | 4094 | 8802.08 ± 0.9% | not timed | not timed | 163.61 ± 1.8% | 9.43 ± 1.4% | not timed | not timed | 8840.81 ± 0.8% | | 1.00 | 53.80 | 933.21 |
| reported/i13-subset-regex/big-ascii | 1955 | 8268.28 ± 1.3% | not timed | not timed | 42.04 ± 3.4% | 8.12 ± 1.0% | not timed | not timed | 8313.80 ± 1.1% | | 0.99 | 196.68 | 1018.53 |
| reported/i13-subset-regex/big-unicode | 1955 | 8310.22 ± 1.0% | not timed | not timed | 7.50 ± 55.4% | 8.13 ± 1.2% | not timed | not timed | 8356.56 ± 0.4% | | 0.99 | 1107.65 | 1022.29 |
| reported/i13-subset-regex/huge-ascii | 55 | 7727.07 ± 3.8% | not timed | not timed | 6.93 ± 1.0% | 7.26 ± 2.5% | not timed | not timed | 7721.48 ± 3.6% | | 1.00 | 1114.57 | 1063.83 |
| reported/i13-subset-regex/huge-unicode | 55 | 7653.16 ± 1.5% | not timed | not timed | 6.94 ± 1.4% | 7.25 ± 1.8% | not timed | not timed | 7693.91 ± 0.8% | | 0.99 | 1103.11 | 1055.55 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.67 ± 0.5% | not timed | not timed | 6.96 ± 1.8% | 7.30 ± 0.7% | not timed | not timed | 5.58 ± 1.1% | | 1.02 | 0.82 | 0.78 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.64 ± 0.9% | not timed | not timed | 6.91 ± 1.7% | 7.27 ± 1.8% | not timed | not timed | 5.54 ± 1.2% | | 1.02 | 0.82 | 0.78 |
| reported/i787-keywords/ascii | 5674 | 430.52 ± 0.9% | not timed | not timed | 133.40 ± 1.0% | 5.14 ± 1.5% | not timed | not timed | 431.02 ± 0.7% | | 1.00 | 3.23 | 83.80 |
| reported/i787-keywords/opt-ascii | 5674 | 428.02 ± 1.8% | not timed | not timed | 204.67 ± 0.9% | 7.65 ± 1.1% | not timed | not timed | 430.77 ± 2.9% | | 0.99 | 2.09 | 55.98 |
| slow/quadratic-regex-1x | 100 | 6.17 ± 0.8% | not timed | not timed | 4.63 ± 12.1% | 0.04 ± 0.8% | not timed | not timed | 6.16 ± 0.9% | | 1.00 | 1.33 | 153.23 |
| slow/quadratic-regex-2x | 199 | 2.83 ± 0.5% | not timed | not timed | 2.36 ± 4.4% | 0.01 ± 1.0% | not timed | not timed | 2.83 ± 0.9% | | 1.00 | 1.20 | 277.39 |
| slow/quadratic-haystack-1x | 100 | 21.72 ± 9.3% | not timed | not timed | 9.46 ± 0.3% | 0.82 ± 15.0% | not timed | not timed | 21.83 ± 1.4% | | 1.00 | 2.30 | 26.38 |
| slow/quadratic-haystack-2x | 200 | 19.61 ± 2.2% | not timed | not timed | 4.75 ± 0.1% | 0.44 ± 0.5% | not timed | not timed | 19.66 ± 2.5% | | 1.00 | 4.13 | 44.71 |
| unicode/codepoints/any-one | 1112064 | 244.30 ± 0.7% | not timed | not timed | 177.83 ± 5.9% | 16.82 ± 33.6% | not timed | not timed | 251.33 ± 0.5% | | 0.97 | 1.37 | 14.53 |
| unicode/codepoints/any-all | 4382592 | 221.94 ± 0.2% | not timed | not timed | 204.41 ± 1.4% | 76.63 ± 8.9% | not timed | not timed | 221.86 ± 0.2% | | 1.00 | 1.09 | 2.90 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 6.08 ± 0.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 473.27 ± 0.7% | not timed | not timed | 468.71 ± 0.2% | 118.73 ± 0.8% | not timed | not timed | 473.51 ± 0.2% | | 1.00 | 1.01 | 3.99 |
| unicode/overlapping-words/ascii | 6156 | 32.13 ± 1.9% | not timed | not timed | 33.60 ± 0.9% | 3.40 ± 3.4% | not timed | not timed | 32.34 ± 2.7% | | 0.99 | 0.96 | 9.46 |
| unicode/overlapping-words/english | 6156 | 11.50 ± 0.7% | not timed | not timed | 2.41 ± 6.4% | 2.29 ± 1.9% | not timed | not timed | 9.99 ± 0.4% | | 1.15 | 4.77 | 5.02 |
| unicode/overlapping-words/russian | 5710 | 5.47 ± 6.9% | not timed | not timed | 2.66 ± 0.4% | 5.60 ± 26.9% | not timed | not timed | 4.85 ± 3.0% | | 1.13 | 2.06 | 0.98 |
| unicode/word/boundary-any-english | 450561 | 103.24 ± 1.3% | not timed | not timed | 66.42 ± 0.3% | 9.03 ± 17.7% | not timed | not timed | 103.20 ± 0.6% | | 1.00 | 1.55 | 11.44 |
| unicode/word/boundary-long-english | 3466 | 475.49 ± 0.2% | not timed | not timed | 460.18 ± 0.6% | 27.31 ± 0.4% | not timed | not timed | 475.18 ± 0.2% | | 1.00 | 1.03 | 17.41 |
| unicode/word/around-holmes-english | 27 | 47670.16 ± 2.9% | not timed | not timed | 34920.38 ± 4.5% | 18.54 ± 6.6% | not timed | not timed | 47612.90 ± 25.0% | | 1.00 | 1.37 | 2571.04 |
| wild/bibleref/long | 874 | 444.34 ± 0.3% | not timed | not timed | 445.30 ± 0.3% | 6.18 ± 0.3% | not timed | not timed | 444.35 ± 0.5% | | 1.00 | 1.00 | 71.85 |
| wild/bibleref/short | 30 | 19.57 ± 15.0% | not timed | not timed | 24.25 ± 17.2% | 13.31 ± 26.0% | not timed | not timed | 19.63 ± 13.8% | | 1.00 | 0.81 | 1.47 |
| wild/bibleref/line | 874 | 391.06 ± 3.3% | not timed | not timed | 219.28 ± 0.8% | 7.71 ± 1.0% | not timed | not timed | 390.04 ± 0.9% | | 1.00 | 1.78 | 50.75 |
| wild/caddy/caddy | 6 | 351.08 ± 2.3% | not timed | not timed | 220.70 ± 9.7% | 61.08 ± 32.9% | not timed | not timed | 357.13 ± 0.3% | | 0.98 | 1.59 | 5.75 |
| wild/dot-star-capture/rust-src-tools | 6 | 1127.54 ± 11.3% | not timed | not timed | 313.95 ± 0.4% | 12.35 ± 0.9% | not timed | not timed | 1130.14 ± 0.2% | | 1.00 | 3.59 | 91.30 |
| wild/ruff/noqa | 84 | 391.74 ± 0.9% | not timed | not timed | 396.56 ± 3.4% | 16.66 ± 4.1% | not timed | not timed | 391.20 ± 0.6% | | 1.00 | 0.99 | 23.51 |
| wild/ruff/unnecessary-coding-comment | 16 | 836.47 ± 0.6% | not timed | not timed | 562.59 ± 1.2% | 110.62 ± 18.1% | not timed | not timed | 835.07 ± 1.5% | | 1.00 | 1.49 | 7.56 |
| wild/ruff/string-quote-prefix | 2972 | 1242.57 ± 0.5% | not timed | not timed | 374.73 ± 0.8% | 255.74 ± 29.3% | not timed | not timed | 1240.40 ± 0.9% | | 1.00 | 3.32 | 4.86 |
| wild/ruff/space-around-operator | 1224378 | 180.51 ± 9.2% | not timed | not timed | 173.84 ± 0.4% | 14.85 ± 2.8% | not timed | not timed | 181.94 ± 1.5% | | 0.99 | 1.04 | 12.15 |
| wild/ruff/shebang | 282 | 836.55 ± 0.6% | not timed | not timed | 302.76 ± 12.5% | 96.81 ± 15.7% | not timed | not timed | 862.94 ± 1.0% | | 0.97 | 2.76 | 8.64 |
| wild/rustsec-cargo-audit/original-unix | 471 | 17568.13 ± 0.5% | not timed | not timed | 18410.16 ± 9.4% | 6827.39 ± 4.4% | not timed | not timed | 18034.18 ± 0.7% | | 0.97 | 0.95 | 2.57 |
| wild/rustsec-cargo-audit/original-windows | 462 | 16777.66 ± 4.0% | not timed | not timed | 17497.86 ± 1.7% | 6548.00 ± 2.6% | not timed | not timed | 16821.82 ± 0.9% | | 1.00 | 0.96 | 2.56 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 17569.29 ± 5.5% | not timed | not timed | 18012.55 ± 3.1% | 6509.51 ± 39.5% | not timed | not timed | 17499.95 ± 32.5% | | 1.00 | 0.98 | 2.70 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 14562.16 ± 0.8% | not timed | not timed | 17938.32 ± 0.2% | 6830.81 ± 5.8% | not timed | not timed | 14188.90 ± 0.7% | | 1.03 | 0.81 | 2.13 |
| wild/url/search | 234965 | 344.92 ± 1.9% | not timed | not timed | 47.06 ± 9.4% | 1.91 ± 0.4% | not timed | not timed | 345.61 ± 0.7% | | 1.00 | 7.33 | 180.77 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 42.3% | not timed | not timed | 0.01 ± 3.2% | 0.01 ± 24.0% | not timed | not timed | 0.02 ± 2.0% | | 1.00 | 2.44 | 4.15 |
| dictionary/compile/english-15 | 1 | 0.27 ± 28.4% | not timed | not timed | 0.07 ± 2.5% | 0.10 ± 13.3% | not timed | not timed | 0.27 ± 21.2% | | 1.00 | 3.64 | 2.80 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.20 ± 13.7% | not timed | not timed | 0.02 ± 14.9% | 28.39 ± 23.8% | not timed | not timed | 0.20 ± 1.7% | | 1.00 | 10.61 | 0.0072 |
| reported/i1095-word-repetition/ascii-compile | 1 | 33.81 ± 13.3% | not timed | not timed | 13.23 ± 0.7% | 51.47 ± 32.1% | not timed | not timed | 34.22 ± 17.9% | | 0.99 | 2.56 | 0.66 |
| reported/i787-keywords/compile | 1 | 29.39 ± 16.9% | not timed | not timed | 1.86 ± 0.6% | 15.93 ± 37.0% | not timed | not timed | 29.76 ± 23.5% | | 0.99 | 15.78 | 1.85 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 286.52 ± 5.8% | not timed | not timed | 115.17 ± 0.7% | 506.54 ± 10.0% | not timed | not timed | 291.24 ± 4.9% | | 0.98 | 2.49 | 0.57 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 39.17 ± 3.8% | not timed | not timed | 4.33 ± 0.6% | 39.60 ± 24.6% | not timed | not timed | 40.71 ± 12.2% | | 0.96 | 9.04 | 0.99 |
| unicode/compile/one-letter | 53 | 5.28 ± 12.0% | not timed | not timed | 4.51 ± 1.5% | 52.30 ± 13.0% | not timed | not timed | 5.38 ± 3.7% | | 0.98 | 1.17 | 0.10 |
| unicode/compile/fifty-letters | 1 | 0.90 ± 7.4% | not timed | not timed | 0.10 ± 2.7% | 55.89 ± 17.5% | not timed | not timed | 0.91 ± 7.9% | | 0.99 | 9.21 | 0.0161 |
| unicode/compile/fifty-letters-ascii | 1 | 156.15 ± 5.7% | not timed | not timed | 54.10 ± 0.3% | 184.08 ± 29.1% | not timed | not timed | 157.83 ± 16.1% | | 0.99 | 2.89 | 0.85 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 334.78 ± 5.6% | not timed | not timed | 39.90 ± 3.8% | 587.44 ± 23.3% | not timed | not timed | 341.43 ± 0.7% | | 0.98 | 8.39 | 0.57 |
| unicode/compile/match-every-line-ascii | 4 | 536.74 ± 2.4% | not timed | not timed | 129.81 ± 1.9% | 590.77 ± 10.9% | not timed | not timed | 555.59 ± 2.1% | | 0.97 | 4.13 | 0.91 |
| unicode/compile/negated-class-matches-codepoint | 1 | 272.37 ± 5.7% | not timed | not timed | 43.78 ± 1.4% | 1081.15 ± 13.3% | not timed | not timed | 276.64 ± 13.3% | | 0.98 | 6.22 | 0.25 |
| wild/bibleref/compile | 3 | 4.25 ± 25.6% | not timed | not timed | 1.90 ± 1.5% | 28.34 ± 25.7% | not timed | not timed | 4.27 ± 13.1% | | 0.99 | 2.23 | 0.15 |
| wild/url/compile | 1 | 0.51 ± 12.6% | not timed | not timed | 0.16 ± 0.9% | 0.38 ± 13.4% | not timed | not timed | 0.51 ± 9.2% | | 1.00 | 3.18 | 1.34 |

