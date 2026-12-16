# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | AMD EPYC 7763 64-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/49892012034 |
| Date | 2026-12-16 |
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
| literal: a word | 217 | 37468.06 ± 1.6% | 9473.87 ± 0.8% | 20.91 ± 2.4% | 31223.09 ± 1.8% | 9036.93 ± 7.6% | 10.96 ± 0.1% | 75.83 ± 0.5% | 37631.52 ± 3.8% | 3.95 | 1.00 | 1.20 | 4.15 |
| literal: a word that is not there | 0 | 52422.03 ± 4.6% | 8433.74 ± 1.4% | 20.83 ± 3.0% | 39589.40 ± 3.8% | 29939.06 ± 23.2% | 10.90 ± 0.9% | 71.24 ± 1.7% | 52989.02 ± 1.4% | 6.22 | 0.99 | 1.32 | 1.75 |
| literal: one of four words | 661 | 11793.99 ± 4.3% | 1386.09 ± 0.2% | 10.95 ± 5.8% | 9089.69 ± 0.5% | 19.09 ± 1.2% | 3.97 ± 1.0% | 6.02 ± 0.9% | 11804.56 ± 1.7% | 8.51 | 1.00 | 1.30 | 617.66 |
| literal: a word in any case | 217 | 32939.64 ± 1.6% | 1474.07 ± 0.2% | 15.41 ± 1.4% | 9236.89 ± 0.2% | 37.29 ± 7.5% | refused | differs | 32814.16 ± 7.1% | 22.35 | 1.00 | 3.57 | 883.42 |
| literal: an href attribute | 33 | 29678.88 ± 4.1% | 539.55 ± 0.2% | 19.39 ± 0.4% | 27256.90 ± 1.3% | 2060.19 ± 1.5% | 8.36 ± 0.2% | 63.27 ± 6.1% | 30040.09 ± 1.7% | 55.01 | 0.99 | 1.09 | 14.41 |
| literal: a word, second text | 123 | 37398.26 ± 2.7% | 3761.99 ± 0.6% | 20.65 ± 9.6% | 31959.88 ± 1.7% | 7148.87 ± 10.3% | 11.98 ± 0.4% | 64.36 ± 1.4% | 38084.25 ± 1.8% | 9.94 | 0.98 | 1.17 | 5.23 |
| class: two capitalized words | 1331 | 951.54 ± 0.7% | 527.28 ± 0.2% | 19.19 ± 1.2% | 504.69 ± 0.3% | 34.37 ± 1.3% | 9.46 ± 0.2% | 57.38 ± 0.5% | 951.10 ± 0.5% | 1.80 | 1.00 | 1.89 | 27.68 |
| class: a word that ends in ing | 3399 | 504.30 ± 0.2% | 504.36 ± 0.2% | 14.00 ± 0.7% | 472.17 ± 0.2% | 25.67 ± 0.9% | 5.33 ± 0.4% | 16.50 ± 0.4% | 504.80 ± 0.2% | 1.00 | 1.00 | 1.07 | 19.64 |
| class: a word in capitals | 2332 | 1292.94 ± 2.9% | 531.40 ± 1.4% | 20.31 ± 8.8% | 496.56 ± 1.4% | 35.88 ± 10.6% | 10.49 ± 1.1% | 75.75 ± 2.3% | 1309.51 ± 2.2% | 2.43 | 0.99 | 2.60 | 36.03 |
| class: a number | 8288 | 2242.10 ± 0.9% | 723.41 ± 1.6% | 20.28 ± 5.8% | 1466.22 ± 0.6% | 34.61 ± 10.9% | 0.34 ± 0.7% | 55.55 ± 0.3% | 2247.96 ± 0.4% | 3.10 | 1.00 | 1.53 | 64.79 |
| class: two capitalized words, second text | 5359 | 446.95 ± 0.1% | 447.98 ± 1.4% | 17.68 ± 4.6% | 416.82 ± 0.6% | 30.19 ± 9.6% | 10.60 ± 0.2% | 52.73 ± 1.6% | 446.54 ± 1.8% | 1.00 | 1.00 | 1.07 | 14.80 |
| other: a word between two words | 6104 | 717.58 ± 1.5% | 524.06 ± 23.1% | 17.72 ± 3.4% | 695.64 ± 0.2% | 101.58 ± 13.8% | 7.34 ± 0.1% | 58.37 ± 0.8% | 715.92 ± 0.9% | 1.37 | 1.00 | 1.03 | 7.06 |
| other: a number before a unit, second text | 1481 | 7287.88 ± 0.4% | 969.18 ± 0.2% | 19.85 ± 0.9% | 6441.09 ± 0.5% | 35.20 ± 1.1% | 10.95 ± 0.4% | 56.49 ± 0.4% | 7277.34 ± 1.4% | 7.52 | 1.00 | 1.13 | 207.06 |
| other: a heading's start tag | 110 | 18159.89 ± 34.0% | 652.12 ± 6.5% | 20.15 ± 3.3% | 2002.18 ± 22.5% | 1450.41 ± 15.1% | 10.18 ± 0.4% | 74.22 ± 2.8% | 18468.11 ± 3.8% | 27.85 | 0.98 | 9.07 | 12.52 |
| other: a whole word | 217 | 23030.09 ± 1.6% | 531.96 ± 6.4% | 20.09 ± 0.5% | 22599.38 ± 1.2% | 41.29 ± 3.4% | 9.51 ± 0.6% | 46.44 ± 3.1% | 23588.99 ± 4.2% | 43.29 | 0.98 | 1.02 | 557.74 |
| other: a line's first word, second text | 3716 | 2215.68 ± 0.8% | 520.53 ± 0.1% | 22.30 ± 1.9% | 1720.61 ± 3.5% | 53.33 ± 5.3% | refused | refused | 2213.98 ± 9.7% | 4.26 | 1.00 | 1.29 | 41.54 |
| other: fourteen octets before an x | 87 | 24113.75 ± 2.0% | 236.36 ± 3.6% | 6.36 ± 0.6% | 3103.63 ± 2.4% | 8.99 ± 1.2% | differs | 14.65 ± 2.4% | 24172.02 ± 1.3% | 102.02 | 1.00 | 7.77 | 2683.08 |
| other: a Greek word | 21815 | 439.35 ± 1.1% | 351.27 ± 0.3% | 29.56 ± 1.6% | 264.06 ± 0.7% | 43.12 ± 20.4% | differs | refused | 444.59 ± 0.7% | 1.25 | 0.99 | 1.66 | 10.19 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 26.85 ± 0.5% | 26.73 ± 0.5% | 0.86 ± 0.5% | 16.79 ± 0.4% | 2.33 ± 0.4% | differs | 3.61 ± 1.4% | 26.78 ± 0.3% | 1.00 | 1.00 | 1.60 | 11.53 |
| a UUID | 32895 | 23.02 ± 3.3% | 23.25 ± 2.0% | 0.69 ± 2.9% | 12.81 ± 1.6% | 2.46 ± 6.5% | 0.43 ± 1.3% | 3.08 ± 2.8% | 23.25 ± 8.2% | 0.99 | 0.99 | 1.80 | 9.36 |
| an IPv4 address | 33176 | 34.63 ± 2.5% | 34.60 ± 2.4% | 1.89 ± 2.6% | 23.86 ± 0.5% | 5.71 ± 1.9% | differs | 3.44 ± 0.5% | 34.69 ± 0.6% | 1.00 | 1.00 | 1.45 | 6.06 |
| a date and time | 32954 | 31.70 ± 9.9% | 31.70 ± 18.6% | 1.33 ± 5.5% | 17.96 ± 14.9% | 6.65 ± 22.3% | 0.76 ± 0.1% | 5.91 ± 2.5% | 31.74 ± 11.1% | 1.00 | 1.00 | 1.77 | 4.77 |
| a field path | 32606 | 29.02 ± 11.9% | 29.17 ± 6.4% | 0.96 ± 15.7% | 19.39 ± 6.0% | 2.93 ± 0.5% | differs | 2.44 ± 0.3% | 29.20 ± 1.1% | 0.99 | 0.99 | 1.50 | 9.89 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 8.87 ± 4.3% | 8.62 ± 24.6% | 8.56 ± 3.5% | 10.65 ± 33.4% | 4.69 ± 19.5% | 0.63 ± 1.2% | none | 8.72 ± 3.9% | 1.03 | 1.02 | 0.83 | 1.89 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 191.00 ± 11.2% | 192.12 ± 0.4% | 227.76 ± 1.2% | 79.94 ± 2.6% | 183.11 ± 3.9% | 536.02 ± 1.4% | 3469.65 ± 2.3% | 191.96 ± 0.2% | 0.99 | 1.00 | 2.39 | 1.04 |
| a UUID | 62 | 128.91 ± 0.4% | 129.14 ± 13.6% | 144.64 ± 0.5% | 46.57 ± 0.9% | 88.60 ± 2.7% | 192.98 ± 18.6% | 3869.66 ± 4.3% | 128.64 ± 1.1% | 1.00 | 1.00 | 2.77 | 1.46 |
| an IPv4 address | 29 | 360.16 ± 0.8% | 359.81 ± 0.4% | 511.91 ± 1.1% | 69.87 ± 1.4% | 111.52 ± 40.8% | 330.55 ± 1.6% | 6309.40 ± 0.9% | 360.06 ± 1.3% | 1.00 | 1.00 | 5.15 | 3.23 |
| a date and time | 56 | 268.41 ± 0.2% | 268.45 ± 1.7% | 341.54 ± 5.2% | 68.93 ± 1.1% | 120.56 ± 6.0% | 362.14 ± 0.6% | 3898.63 ± 0.6% | 268.16 ± 1.7% | 1.00 | 1.00 | 3.89 | 2.23 |
| a field path | 39 | 196.09 ± 0.3% | 196.63 ± 0.5% | 233.74 ± 0.2% | 74.72 ± 4.4% | 170.94 ± 4.7% | 582.04 ± 10.3% | 4405.05 ± 0.9% | 196.44 ± 0.2% | 1.00 | 1.00 | 2.62 | 1.15 |
| literal: a word | 7 | 521.89 ± 0.3% | 564.26 ± 18.8% | 1040.35 ± 1.3% | 461.71 ± 1.4% | 575.07 ± 5.4% | 1255.49 ± 1.0% | 24314.85 ± 0.3% | 522.36 ± 1.1% | 0.92 | 1.00 | 1.13 | 0.91 |
| literal: a word that is not there | 8 | 503.01 ± 0.9% | 547.69 ± 0.4% | 979.83 ± 0.9% | 432.63 ± 2.3% | 554.58 ± 2.8% | 1183.75 ± 0.7% | 23044.26 ± 0.7% | 503.09 ± 11.1% | 0.92 | 1.00 | 1.16 | 0.91 |
| literal: one of four words | 26 | 207.18 ± 0.5% | 335.52 ± 1.7% | 462.26 ± 0.9% | 41.50 ± 0.3% | 215.73 ± 3.0% | 456.26 ± 0.7% | 9743.12 ± 1.1% | 208.85 ± 1.2% | 0.62 | 0.99 | 4.99 | 0.96 |
| literal: a word in any case | 11 | 366.64 ± 0.7% | 389.28 ± 0.7% | 575.41 ± 15.5% | 14.78 ± 0.7% | 592.56 ± 4.3% | refused | 17914.76 ± 0.6% | 367.22 ± 0.4% | 0.94 | 1.00 | 24.81 | 0.62 |
| literal: an href attribute | 12 | 296.16 ± 0.3% | 308.51 ± 15.1% | 413.41 ± 0.3% | 36.67 ± 0.7% | 427.65 ± 0.6% | 959.79 ± 1.6% | 16977.03 ± 19.6% | 297.06 ± 0.4% | 0.96 | 1.00 | 8.08 | 0.69 |
| literal: a word, second text | 10 | 462.74 ± 2.5% | 509.25 ± 0.4% | 868.12 ± 0.9% | 410.48 ± 0.9% | 478.85 ± 15.7% | 1027.57 ± 14.0% | 19750.67 ± 1.2% | 462.99 ± 0.9% | 0.91 | 1.00 | 1.13 | 0.97 |
| class: two capitalized words | 23 | 390.72 ± 0.6% | 421.60 ± 12.9% | 638.79 ± 2.1% | 94.28 ± 1.3% | 452.33 ± 3.7% | 975.66 ± 1.2% | 6065.20 ± 0.5% | 389.47 ± 1.4% | 0.93 | 1.00 | 4.14 | 0.86 |
| class: a word that ends in ing | 9 | 448.65 ± 44.1% | 524.82 ± 1.4% | 965.33 ± 0.5% | 114.33 ± 2.2% | 628.29 ± 5.3% | 1308.61 ± 2.4% | 14487.36 ± 15.3% | 451.03 ± 0.3% | 0.85 | 0.99 | 3.92 | 0.71 |
| class: a word in capitals | 16 | 409.64 ± 2.6% | 448.23 ± 0.4% | 780.17 ± 0.3% | 123.04 ± 2.1% | 643.97 ± 4.8% | 1330.49 ± 5.1% | 8117.04 ± 1.1% | 409.66 ± 5.7% | 0.91 | 1.00 | 3.33 | 0.64 |
| class: a number | 6 | 504.18 ± 0.4% | 562.24 ± 1.1% | 1131.52 ± 3.4% | 36.67 ± 1.9% | 1169.87 ± 28.9% | 2331.47 ± 8.1% | 19758.07 ± 1.6% | 504.68 ± 0.4% | 0.90 | 1.00 | 13.75 | 0.43 |
| class: two capitalized words, second text | 23 | 387.46 ± 2.7% | 417.35 ± 4.3% | 632.07 ± 4.8% | 93.32 ± 28.8% | 419.67 ± 11.7% | 917.80 ± 2.7% | 6058.94 ± 3.7% | 388.19 ± 2.7% | 0.93 | 1.00 | 4.15 | 0.92 |
| other: a word between two words | 13 | 453.89 ± 0.3% | 476.77 ± 0.3% | 772.03 ± 3.2% | 121.71 ± 0.8% | 431.81 ± 2.5% | 1015.21 ± 1.1% | 12524.09 ± 1.2% | 453.55 ± 0.9% | 0.95 | 1.00 | 3.73 | 1.05 |
| other: a number before a unit, second text | 15 | 332.47 ± 4.3% | 376.89 ± 1.3% | 570.40 ± 0.7% | 33.83 ± 2.2% | 536.92 ± 1.5% | 1099.56 ± 0.9% | 12415.85 ± 24.8% | 332.60 ± 0.3% | 0.88 | 1.00 | 9.83 | 0.62 |
| other: a heading's start tag | 13 | 307.61 ± 2.1% | 316.67 ± 19.8% | 426.88 ± 0.3% | 35.04 ± 19.0% | 521.41 ± 1.5% | 1063.60 ± 1.5% | 15090.87 ± 2.1% | 307.68 ± 1.4% | 0.97 | 1.00 | 8.78 | 0.59 |
| other: a whole word | 11 | 463.67 ± 0.2% | 494.09 ± 3.8% | 816.84 ± 0.9% | 109.25 ± 0.9% | 503.25 ± 20.4% | 1052.08 ± 1.5% | 18966.75 ± 4.2% | 463.34 ± 0.8% | 0.94 | 1.00 | 4.24 | 0.92 |
| other: a line's first word, second text | 17 | 427.53 ± 0.8% | 461.24 ± 0.3% | 775.14 ± 0.3% | 112.32 ± 1.3% | 589.64 ± 2.0% | refused | refused | 427.84 ± 0.5% | 0.93 | 1.00 | 3.81 | 0.73 |
| other: fourteen octets before an x | 16 | 80.01 ± 1.1% | 111.44 ± 47.6% | 128.51 ± 2.1% | 14.03 ± 30.6% | 391.63 ± 1.2% | 429.83 ± 2.0% | 11811.88 ± 0.6% | 79.48 ± 4.4% | 0.72 | 1.01 | 5.70 | 0.20 |
| other: a Greek word | 8 | 345.59 ± 0.2% | 478.74 ± 0.3% | 894.28 ± 1.7% | 46.79 ± 0.3% | 1171.89 ± 3.6% | 2192.55 ± 6.7% | refused | 345.16 ± 1.0% | 0.72 | 1.00 | 7.39 | 0.29 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 38581.44 ± 16.0% | not timed | not timed | 27086.37 ± 1.1% | 2000.13 ± 17.3% | not timed | not timed | 38544.26 ± 1.2% | | 1.00 | 1.42 | 19.29 |
| 01-literal/sherlock-casei-en | 522 | 35417.54 ± 2.0% | not timed | not timed | 7040.93 ± 0.2% | 28.55 ± 4.5% | not timed | not timed | 35731.36 ± 0.8% | | 0.99 | 5.03 | 1240.65 |
| 01-literal/sherlock-ru | 724 | 39258.58 ± 11.7% | not timed | not timed | 27737.29 ± 0.5% | 1093.79 ± 8.7% | not timed | not timed | 38911.80 ± 11.5% | | 1.01 | 1.42 | 35.89 |
| 01-literal/sherlock-casei-ru | 746 | 9418.48 ± 20.4% | not timed | not timed | 5510.01 ± 0.5% | 30.45 ± 0.9% | not timed | not timed | 9422.39 ± 2.1% | | 1.00 | 1.71 | 309.29 |
| 01-literal/sherlock-zh | 30 | 42881.55 ± 42.7% | not timed | not timed | 36611.94 ± 2.6% | 1261.68 ± 1.9% | not timed | not timed | 42882.17 ± 0.9% | | 1.00 | 1.17 | 33.99 |
| 02-literal-alternate/sherlock-en | 714 | 10333.22 ± 0.7% | not timed | not timed | 8916.15 ± 1.6% | 14.77 ± 5.7% | not timed | not timed | 10344.25 ± 0.4% | | 1.00 | 1.16 | 699.44 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2093.06 ± 16.5% | not timed | not timed | 1818.72 ± 7.7% | 9.37 ± 13.8% | not timed | not timed | 2071.12 ± 13.8% | | 1.01 | 1.15 | 223.48 |
| 02-literal-alternate/sherlock-ru | 899 | 7922.43 ± 1.0% | not timed | not timed | 4254.77 ± 0.2% | 19.42 ± 1.0% | not timed | not timed | 7928.95 ± 2.2% | | 1.00 | 1.86 | 408.00 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2071.46 ± 2.8% | not timed | not timed | 1042.74 ± 0.8% | 8.51 ± 0.8% | not timed | not timed | 2070.94 ± 1.0% | | 1.00 | 1.99 | 243.29 |
| 02-literal-alternate/sherlock-zh | 207 | 14531.49 ± 1.5% | not timed | not timed | 10359.90 ± 2.2% | 27.13 ± 8.8% | not timed | not timed | 14485.29 ± 2.4% | | 1.00 | 1.40 | 535.66 |
| 03-date/ascii | 111817 | 111.77 ± 0.3% | not timed | not timed | 83.74 ± 23.9% | 0.18 ± 2.7% | not timed | not timed | 111.68 ± 0.9% | | 1.00 | 1.33 | 631.08 |
| 04-ruff-noqa/real | 84 | 437.15 ± 0.2% | not timed | not timed | 425.43 ± 0.2% | 15.78 ± 2.7% | not timed | not timed | 436.82 ± 0.3% | | 1.00 | 1.03 | 27.71 |
| 04-ruff-noqa/tweaked | 44 | 741.09 ± 30.1% | not timed | not timed | 421.67 ± 0.9% | 292.41 ± 0.5% | not timed | not timed | 741.07 ± 29.8% | | 1.00 | 1.76 | 2.53 |
| 05-lexer-veryl/single | 124800 | 3.44 ± 8.8% | not timed | not timed | 4.02 ± 6.3% | 0.21 ± 6.6% | not timed | not timed | 3.45 ± 5.1% | | 1.00 | 0.85 | 16.35 |
| 06-cloud-flare-redos/original | 107 | 386.53 ± 0.6% | not timed | not timed | 193.07 ± 1.9% | 20.63 ± 0.2% | not timed | not timed | 386.77 ± 0.2% | | 1.00 | 2.00 | 18.73 |
| 06-cloud-flare-redos/simplified-short | 102 | 355.03 ± 1.0% | not timed | not timed | 191.95 ± 0.3% | 21.95 ± 0.8% | not timed | not timed | 364.07 ± 0.3% | | 0.98 | 1.85 | 16.18 |
| 06-cloud-flare-redos/simplified-long | 10000 | 511.70 ± 0.4% | not timed | not timed | 211.45 ± 10.8% | 24.07 ± 3.1% | not timed | not timed | 511.70 ± 0.1% | | 1.00 | 2.42 | 21.26 |
| 07-unicode-character-data/parse-line | 558784 | 203.93 ± 0.4% | not timed | not timed | 160.79 ± 0.4% | 37.66 ± 28.0% | not timed | not timed | 202.96 ± 0.5% | | 1.00 | 1.27 | 5.41 |
| 08-words/all-english | 56691 | 107.76 ± 13.0% | not timed | not timed | 73.35 ± 0.4% | 10.04 ± 5.2% | not timed | not timed | 99.30 ± 1.0% | | 1.09 | 1.47 | 10.73 |
| 08-words/long-english | 839 | 538.99 ± 0.2% | not timed | not timed | 515.10 ± 0.1% | 25.76 ± 9.0% | not timed | not timed | 538.60 ± 1.8% | | 1.00 | 1.05 | 20.92 |
| 09-aws-keys/full | 0 | 950.51 ± 0.3% | not timed | not timed | 438.33 ± 0.8% | 54.80 ± 5.5% | not timed | not timed | 950.43 ± 8.3% | | 1.00 | 2.17 | 17.35 |
| 09-aws-keys/quick | 0 | 994.90 ± 0.3% | not timed | not timed | 803.59 ± 0.4% | 330.98 ± 14.0% | not timed | not timed | 994.15 ± 2.1% | | 1.00 | 1.24 | 3.01 |
| 10-bounded-repeat/letters-en | 1833 | 487.30 ± 4.6% | not timed | not timed | 431.75 ± 0.2% | 17.03 ± 0.4% | not timed | not timed | 486.55 ± 0.4% | | 1.00 | 1.13 | 28.61 |
| 10-bounded-repeat/letters-ru | 3475 | 430.41 ± 0.7% | not timed | not timed | 390.79 ± 0.2% | 19.65 ± 14.4% | not timed | not timed | 430.12 ± 1.0% | | 1.00 | 1.10 | 21.90 |
| 10-bounded-repeat/context | 53 | 87.63 ± 4.0% | not timed | not timed | 55.13 ± 0.9% | 16.89 ± 1.5% | not timed | not timed | 86.33 ± 10.3% | | 1.02 | 1.59 | 5.19 |
| 10-bounded-repeat/capitals | 11 | 558.35 ± 8.0% | not timed | not timed | 533.05 ± 0.2% | 30.86 ± 7.0% | not timed | not timed | 558.74 ± 8.2% | | 1.00 | 1.05 | 18.09 |
| 11-unstructured-to-json/extract | 600 | 61.19 ± 5.2% | not timed | not timed | 61.77 ± 0.7% | 40.78 ± 1.7% | not timed | not timed | 61.14 ± 5.2% | | 1.00 | 0.99 | 1.50 |
| 12-dictionary/single | 1 | 462.56 ± 1.7% | not timed | not timed | 441.58 ± 0.3% | 0.32 ± 0.4% | not timed | not timed | 463.85 ± 2.6% | | 1.00 | 1.05 | 1446.19 |
| 14-quadratic/1x | 100 | 22.60 ± 1.3% | not timed | not timed | 9.10 ± 0.5% | 0.78 ± 1.5% | not timed | not timed | 22.59 ± 0.6% | | 1.00 | 2.48 | 28.93 |
| 14-quadratic/2x | 200 | 20.31 ± 0.8% | not timed | not timed | 4.91 ± 0.4% | 0.43 ± 1.7% | not timed | not timed | 20.35 ± 1.0% | | 1.00 | 4.13 | 47.76 |
| 14-quadratic/10x | 1000 | 11.76 ± 2.7% | not timed | not timed | 1.05 ± 4.5% | 0.09 ± 1.4% | not timed | not timed | 11.75 ± 5.1% | | 1.00 | 11.19 | 126.62 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 0.98 ± 1.9% | not timed | not timed | 0.39 ± 2.9% | 0.49 ± 2.7% | not timed | not timed | 0.97 ± 2.4% | | 1.00 | 2.51 | 2.01 |
| 04-ruff-noqa/compile-real | 1 | 93.07 ± 1.3% | not timed | not timed | 12.90 ± 3.9% | 125.90 ± 17.8% | not timed | not timed | 94.69 ± 1.1% | | 0.98 | 7.21 | 0.74 |
| 05-lexer-veryl/compile-single | 1 | 11.99 ± 0.5% | not timed | not timed | 2.37 ± 4.2% | 5.95 ± 2.6% | not timed | not timed | 11.96 ± 1.5% | | 1.00 | 5.07 | 2.01 |
| 07-unicode-character-data/compile | 1 | 104.37 ± 0.3% | not timed | not timed | 24.08 ± 0.9% | 32.73 ± 3.5% | not timed | not timed | 105.21 ± 1.2% | | 0.99 | 4.34 | 3.19 |
| 09-aws-keys/compile-full | 1 | 43.33 ± 0.6% | not timed | not timed | 7.40 ± 2.6% | 20.13 ± 4.0% | not timed | not timed | 43.66 ± 1.5% | | 0.99 | 5.86 | 2.15 |
| 09-aws-keys/compile-quick | 1 | 149.86 ± 1.3% | not timed | not timed | 44.25 ± 2.6% | 118.26 ± 4.7% | not timed | not timed | 151.25 ± 2.6% | | 0.99 | 3.39 | 1.27 |
| 10-bounded-repeat/compile-context | 1 | 47.77 ± 2.4% | not timed | not timed | 11.56 ± 4.6% | 15.05 ± 8.0% | not timed | not timed | 47.10 ± 10.7% | | 1.01 | 4.13 | 3.17 |
| 10-bounded-repeat/compile-capitals | 1 | 65.97 ± 2.8% | not timed | not timed | 8.82 ± 5.3% | 22.12 ± 5.9% | not timed | not timed | 67.08 ± 2.7% | | 0.98 | 7.48 | 2.98 |
| 11-unstructured-to-json/compile | 1 | 154.50 ± 1.0% | not timed | not timed | 37.03 ± 1.5% | 60.45 ± 23.0% | not timed | not timed | 157.44 ± 2.6% | | 0.98 | 4.17 | 2.56 |
| 12-dictionary/compile-single | 1 | 0.28 ± 6.3% | not timed | not timed | 0.07 ± 0.8% | 0.09 ± 8.1% | not timed | not timed | 0.28 ± 2.5% | | 0.98 | 3.97 | 3.20 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 5.22 ± 1.8% | not timed | not timed | 5.64 ± 1.2% | 0.55 ± 19.1% | not timed | not timed | 5.33 ± 5.5% | | 0.98 | 0.93 | 9.47 |
| dictionary/search/english-10 | 690 | 332.96 ± 16.1% | not timed | not timed | 108.38 ± 1.5% | 0.00 ± 0.8% | not timed | not timed | 330.32 ± 17.7% | | 1.01 | 3.07 | 72102.55 |
| dictionary/search/english-15 | 15 | 461.46 ± 2.5% | not timed | not timed | 441.61 ± 0.2% | 0.29 ± 0.4% | not timed | not timed | 464.45 ± 1.7% | | 0.99 | 1.04 | 1586.71 |
| folly/awyer-inn-busted | 1 | 19806.81 ± 0.2% | not timed | not timed | 112.66 ± 1.0% | 37.40 ± 0.3% | not timed | not timed | 19848.88 ± 1.1% | | 1.00 | 175.81 | 529.61 |
| folly/literal-never-match-rare | 0 | 53754.84 ± 1.8% | not timed | not timed | 40265.06 ± 0.3% | 53179.82 ± 1.1% | not timed | not timed | 53977.38 ± 0.9% | | 1.00 | 1.34 | 1.01 |
| folly/literal-never-match-frequent | 0 | 20350.59 ± 0.2% | not timed | not timed | 39721.90 ± 1.1% | 2085.53 ± 7.9% | not timed | not timed | 20291.65 ± 2.9% | | 1.00 | 0.51 | 9.76 |
| folly/literal-never-match-tricksy | 1 | 22590.95 ± 0.6% | not timed | not timed | 4835.96 ± 0.8% | 1509.74 ± 54.4% | not timed | not timed | 22701.96 ± 0.3% | | 1.00 | 4.67 | 14.96 |
| grep/every-line | 239963 | 1212.16 ± 1.3% | not timed | not timed | 794.23 ± 0.7% | 281.04 ± 24.6% | not timed | not timed | 1215.78 ± 0.4% | | 1.00 | 1.53 | 4.31 |
| grep/long-words-ascii | 5073 | 499.22 ± 15.4% | not timed | not timed | 414.90 ± 2.2% | 36.86 ± 6.3% | not timed | not timed | 504.08 ± 0.3% | | 0.99 | 1.20 | 13.55 |
| imported/leipzig/twain | 811 | 42951.28 ± 35.9% | not timed | not timed | 36314.31 ± 2.7% | 10171.70 ± 20.1% | not timed | not timed | 42979.24 ± 0.6% | | 1.00 | 1.18 | 4.22 |
| imported/leipzig/twain-insensitive | 965 | 14846.52 ± 4.3% | not timed | not timed | 11129.66 ± 5.3% | 34.15 ± 3.9% | not timed | not timed | 14769.75 ± 1.7% | | 1.01 | 1.33 | 434.71 |
| imported/leipzig/shing | 1540 | 22346.68 ± 1.3% | not timed | not timed | 18393.32 ± 3.3% | 29.20 ± 3.7% | not timed | not timed | 22598.45 ± 2.5% | | 0.99 | 1.21 | 765.32 |
| imported/leipzig/huck-saw | 262 | 20593.33 ± 1.0% | not timed | not timed | 15713.68 ± 0.6% | 27.12 ± 3.3% | not timed | not timed | 20522.21 ± 2.2% | | 1.00 | 1.31 | 759.24 |
| imported/leipzig/word-ending-nn | 262 | 532.34 ± 0.5% | not timed | not timed | 531.66 ± 0.4% | 20.91 ± 7.4% | not timed | not timed | 533.40 ± 0.2% | | 1.00 | 1.00 | 25.46 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9458.16 ± 1.0% | not timed | not timed | 3151.79 ± 1.2% | 9.29 ± 1.2% | not timed | not timed | 9482.11 ± 2.7% | | 1.00 | 3.00 | 1018.48 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 16729.75 ± 4.4% | not timed | not timed | 14206.30 ± 1.5% | 14.89 ± 4.5% | not timed | not timed | 16690.95 ± 4.7% | | 1.00 | 1.18 | 1123.36 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4960.34 ± 0.4% | not timed | not timed | 703.79 ± 0.3% | 9.31 ± 1.8% | not timed | not timed | 4947.06 ± 1.4% | | 1.00 | 7.05 | 533.00 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 14231.46 ± 7.1% | not timed | not timed | 530.70 ± 0.2% | 7.29 ± 1.3% | not timed | not timed | 14407.27 ± 3.7% | | 0.99 | 26.82 | 1952.62 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 13750.48 ± 4.4% | not timed | not timed | 530.92 ± 0.2% | 6.86 ± 1.3% | not timed | not timed | 13858.41 ± 2.2% | | 0.99 | 25.90 | 2003.61 |
| imported/leipzig/tom-river | 2 | 10849.50 ± 6.0% | not timed | not timed | 11009.14 ± 1.4% | 26.75 ± 1.0% | not timed | not timed | 10842.48 ± 1.0% | | 1.00 | 0.99 | 405.62 |
| imported/leipzig/ing | 78424 | 524.31 ± 0.6% | not timed | not timed | 492.38 ± 0.2% | 22.98 ± 4.1% | not timed | not timed | 507.22 ± 1.1% | | 1.03 | 1.06 | 22.82 |
| imported/leipzig/ing-whitespace | 55248 | 1553.70 ± 6.2% | not timed | not timed | 1885.24 ± 16.1% | 16.10 ± 2.4% | not timed | not timed | 1550.81 ± 0.8% | | 1.00 | 0.82 | 96.49 |
| imported/leipzig/awyer-inn | 209 | 9015.95 ± 0.5% | not timed | not timed | 11395.06 ± 0.7% | 18.34 ± 1.7% | not timed | not timed | 9017.64 ± 1.0% | | 1.00 | 0.79 | 491.58 |
| imported/leipzig/quotes-bounded | 8886 | 2038.40 ± 2.6% | not timed | not timed | 2832.14 ± 2.1% | 31.56 ± 3.1% | not timed | not timed | 2025.20 ± 2.3% | | 1.01 | 0.72 | 64.59 |
| imported/leipzig/non-ascii-alternate | 2 | 29492.40 ± 4.7% | not timed | not timed | 16387.40 ± 2.5% | 42.57 ± 0.3% | not timed | not timed | 29730.18 ± 3.7% | | 0.99 | 1.80 | 692.76 |
| imported/leipzig/math-symbols | 69 | 2127.41 ± 2.6% | not timed | not timed | 532.88 ± 0.1% | 31.20 ± 3.8% | not timed | not timed | 2128.62 ± 0.5% | | 1.00 | 3.99 | 68.19 |
| imported/leipzig/bounded-strings-ending-z | 0 | 533.97 ± 0.3% | not timed | not timed | 531.87 ± 0.5% | 17.51 ± 1.3% | not timed | not timed | 534.20 ± 0.2% | | 1.00 | 1.00 | 30.50 |
| imported/lh3lh3-reb/uri | 17549 | 759.71 ± 18.6% | not timed | not timed | 895.90 ± 0.7% | 24.06 ± 3.6% | not timed | not timed | 761.18 ± 0.5% | | 1.00 | 0.85 | 31.58 |
| imported/lh3lh3-reb/email | 15057 | 1193.06 ± 0.3% | not timed | not timed | 923.24 ± 2.6% | 25.86 ± 1.3% | not timed | not timed | 1193.52 ± 0.8% | | 1.00 | 1.29 | 46.13 |
| imported/lh3lh3-reb/date | 668 | 966.01 ± 50.3% | not timed | not timed | 821.20 ± 23.9% | 43.77 ± 5.3% | not timed | not timed | 967.54 ± 1.1% | | 1.00 | 1.18 | 22.07 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 637.01 ± 2.2% | not timed | not timed | 372.63 ± 1.5% | 12.75 ± 1.4% | not timed | not timed | 636.72 ± 1.3% | | 1.00 | 1.71 | 49.98 |
| imported/mariomka/email | 92 | 27475.76 ± 4.3% | not timed | not timed | 38600.30 ± 2.8% | 27.79 ± 0.5% | not timed | not timed | 28233.49 ± 4.8% | | 0.97 | 0.71 | 988.59 |
| imported/mariomka/uri | 5301 | 5305.08 ± 2.0% | not timed | not timed | 6506.70 ± 2.8% | 27.71 ± 0.3% | not timed | not timed | 5332.63 ± 1.0% | | 0.99 | 0.82 | 191.43 |
| imported/mariomka/ip | 5 | 2164.96 ± 2.7% | not timed | not timed | 2041.01 ± 1.2% | 17.41 ± 5.3% | not timed | not timed | 2159.21 ± 15.6% | | 1.00 | 1.06 | 124.38 |
| imported/rsc/no-exponential | 0 | 667.76 ± 2.3% | not timed | not timed | 334.72 ± 0.3% | 16.81 ± 0.8% | not timed | not timed | 669.79 ± 0.6% | | 1.00 | 2.00 | 39.72 |
| imported/rsc/literal | 1 | 2060.24 ± 10.6% | not timed | not timed | 1685.21 ± 0.6% | 164.01 ± 10.0% | not timed | not timed | 2071.22 ± 6.7% | | 0.99 | 1.22 | 12.56 |
| imported/rsc/not-literal | 2 | 816.73 ± 3.2% | not timed | not timed | 722.28 ± 1.5% | 41.16 ± 7.9% | not timed | not timed | 809.22 ± 1.1% | | 1.01 | 1.13 | 19.84 |
| imported/rsc/match-class | 1 | 1553.66 ± 3.6% | not timed | not timed | 1536.30 ± 1.1% | 49.52 ± 0.3% | not timed | not timed | 1554.57 ± 0.2% | | 1.00 | 1.01 | 31.37 |
| imported/rsc/match-class-in-range | 1 | 1556.87 ± 2.3% | not timed | not timed | 2657.86 ± 0.6% | 50.84 ± 11.7% | not timed | not timed | 1560.97 ± 0.6% | | 1.00 | 0.59 | 30.62 |
| imported/rsc/match-class-unicode | 1 | 489.34 ± 0.6% | not timed | not timed | 455.01 ± 18.5% | 61.34 ± 0.6% | not timed | not timed | 488.53 ± 0.3% | | 1.00 | 1.08 | 7.98 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1142.28 ± 7.2% | not timed | not timed | 893.10 ± 2.0% | 205.51 ± 1.6% | not timed | not timed | 1141.70 ± 6.3% | | 1.00 | 1.28 | 5.56 |
| imported/rsc/anchored-literal-long-non-match | 0 | 17132.68 ± 4.2% | not timed | not timed | 13456.61 ± 0.3% | 3133.22 ± 4.1% | not timed | not timed | 17128.07 ± 4.2% | | 1.00 | 1.27 | 5.47 |
| imported/rsc/anchored-literal-short-match | 4 | 635.25 ± 3.8% | not timed | not timed | 516.51 ± 2.5% | 80.15 ± 13.0% | not timed | not timed | 638.68 ± 0.1% | | 0.99 | 1.23 | 7.93 |
| imported/rsc/anchored-literal-long-match | 4 | 9365.42 ± 3.1% | not timed | not timed | 7604.84 ± 0.3% | 1180.03 ± 12.6% | not timed | not timed | 9446.76 ± 2.8% | | 0.99 | 1.23 | 7.94 |
| imported/rsc/one-pass-short | 17 | 418.22 ± 20.3% | not timed | not timed | 221.02 ± 3.3% | 26.76 ± 11.0% | not timed | not timed | 420.51 ± 1.4% | | 0.99 | 1.89 | 15.63 |
| imported/rsc/one-pass-short-not | 17 | 262.59 ± 2.2% | not timed | not timed | 229.34 ± 0.9% | 24.51 ± 16.4% | not timed | not timed | 261.57 ± 1.6% | | 1.00 | 1.14 | 10.72 |
| imported/rsc/one-pass-long-prefix | 26 | 382.19 ± 8.2% | not timed | not timed | 282.85 ± 1.2% | 80.64 ± 12.3% | not timed | not timed | 378.91 ± 7.5% | | 1.01 | 1.35 | 4.74 |
| imported/rsc/one-pass-long-prefix-not | 26 | 383.04 ± 8.6% | not timed | not timed | 284.14 ± 0.7% | 63.16 ± 20.8% | not timed | not timed | 385.64 ± 0.6% | | 0.99 | 1.35 | 6.06 |
| imported/rsc/long-needle1 | 31 | 54784.34 ± 1.0% | not timed | not timed | 39983.11 ± 1.5% | 3.31 ± 0.4% | not timed | not timed | 54818.21 ± 0.7% | | 1.00 | 1.37 | 16526.68 |
| imported/rsc/long-needle2 | 31 | 56151.18 ± 5.3% | not timed | not timed | 171.72 ± 0.5% | 3.32 ± 0.3% | not timed | not timed | 56150.21 ± 0.9% | | 1.00 | 327.00 | 16916.40 |
| imported/rsc/easy0-32 | 26 | 1414.21 ± 4.1% | not timed | not timed | 1327.69 ± 3.5% | 125.12 ± 23.5% | not timed | not timed | 1429.10 ± 0.3% | | 0.99 | 1.07 | 11.30 |
| imported/rsc/easy0-1k | 26 | 16684.17 ± 2.0% | not timed | not timed | 15772.05 ± 3.0% | 1774.65 ± 11.9% | not timed | not timed | 16740.39 ± 25.4% | | 1.00 | 1.06 | 9.40 |
| imported/rsc/easy0-32k | 26 | 53521.48 ± 0.4% | not timed | not timed | 38505.29 ± 0.4% | 20662.50 ± 29.1% | not timed | not timed | 53635.18 ± 1.7% | | 1.00 | 1.39 | 2.59 |
| imported/rsc/easy0-1mb | 26 | 54800.96 ± 2.7% | not timed | not timed | 39998.67 ± 0.8% | 52566.01 ± 3.7% | not timed | not timed | 54662.95 ± 1.7% | | 1.00 | 1.37 | 1.04 |
| imported/rsc/easy1-32 | 19 | 746.05 ± 1.3% | not timed | not timed | 649.21 ± 0.3% | 110.64 ± 39.1% | not timed | not timed | 710.45 ± 1.4% | | 1.05 | 1.15 | 6.74 |
| imported/rsc/easy1-1k | 19 | 15317.90 ± 1.4% | not timed | not timed | 13166.75 ± 0.7% | 1875.29 ± 14.0% | not timed | not timed | 14678.42 ± 0.8% | | 1.04 | 1.16 | 8.17 |
| imported/rsc/easy1-32k | 19 | 475754.95 ± 0.9% | not timed | not timed | 417460.43 ± 0.6% | 22599.74 ± 14.6% | not timed | not timed | 457846.71 ± 3.3% | | 1.04 | 1.14 | 21.05 |
| imported/rsc/easy1-1mb | 19 | 15397307.03 ± 2.5% | not timed | not timed | 13015460.25 ± 1.6% | 51539.17 ± 8.0% | not timed | not timed | 14706854.08 ± 3.7% | | 1.05 | 1.18 | 298.75 |
| imported/rsc/medium-32 | 27 | 700.09 ± 2.5% | not timed | not timed | 617.73 ± 1.6% | 57.26 ± 17.2% | not timed | not timed | 674.23 ± 1.8% | | 1.04 | 1.13 | 12.23 |
| imported/rsc/medium-1k | 27 | 12522.14 ± 0.6% | not timed | not timed | 11136.51 ± 0.8% | 60.71 ± 0.7% | not timed | not timed | 12180.44 ± 1.1% | | 1.03 | 1.12 | 206.25 |
| imported/rsc/medium-32k | 27 | 391798.27 ± 0.3% | not timed | not timed | 350552.66 ± 0.4% | 41.28 ± 2.9% | not timed | not timed | 377403.59 ± 3.0% | | 1.04 | 1.12 | 9491.00 |
| imported/rsc/medium-1mb | 27 | 12500711.88 ± 1.3% | not timed | not timed | 11113118.51 ± 0.8% | 41.47 ± 1.3% | not timed | not timed | 12121197.35 ± 0.8% | | 1.03 | 1.12 | 301475.04 |
| imported/rsc/hard-32 | 58 | 371.01 ± 1.0% | not timed | not timed | 340.19 ± 1.1% | 40.96 ± 15.6% | not timed | not timed | 372.66 ± 1.8% | | 1.00 | 1.09 | 9.06 |
| imported/rsc/hard-1k | 27 | 11738.35 ± 0.3% | not timed | not timed | 11123.36 ± 0.9% | 33.45 ± 0.5% | not timed | not timed | 11648.63 ± 1.3% | | 1.01 | 1.06 | 350.89 |
| imported/rsc/hard-32k | 27 | 363054.98 ± 0.7% | not timed | not timed | 347619.82 ± 0.5% | 25.55 ± 51.4% | not timed | not timed | 362958.93 ± 1.2% | | 1.00 | 1.04 | 14207.80 |
| imported/rsc/hard-1mb | 51 | 7340961.23 ± 1.1% | not timed | not timed | 6739004.15 ± 0.3% | 25.71 ± 0.3% | not timed | not timed | 7309192.28 ± 0.3% | | 1.00 | 1.09 | 285553.67 |
| imported/rsc/reallyhard0-32 | 58 | 247.76 ± 0.8% | not timed | not timed | 213.34 ± 1.0% | 40.51 ± 6.4% | not timed | not timed | 247.70 ± 1.9% | | 1.00 | 1.16 | 6.12 |
| imported/rsc/reallyhard0-1k | 27 | 517.26 ± 0.1% | not timed | not timed | 509.61 ± 0.3% | 33.24 ± 1.0% | not timed | not timed | 516.44 ± 0.7% | | 1.00 | 1.02 | 15.56 |
| imported/rsc/reallyhard0-32k | 27 | 532.65 ± 0.9% | not timed | not timed | 530.97 ± 0.2% | 25.39 ± 1.4% | not timed | not timed | 532.88 ± 1.0% | | 1.00 | 1.00 | 20.98 |
| imported/rsc/reallyhard0-1mb | 51 | 532.61 ± 0.7% | not timed | not timed | 532.70 ± 0.6% | 25.58 ± 1.1% | not timed | not timed | 532.39 ± 1.1% | | 1.00 | 1.00 | 20.82 |
| imported/rsc/reallyreallyhard0-32 | 47 | 281.43 ± 2.0% | not timed | not timed | 184.25 ± 20.5% | 49.71 ± 11.9% | not timed | not timed | 280.40 ± 2.1% | | 1.00 | 1.53 | 5.66 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6411.11 ± 0.7% | not timed | not timed | 6450.40 ± 0.8% | 28.23 ± 0.4% | not timed | not timed | 6393.21 ± 0.4% | | 1.00 | 0.99 | 227.07 |
| imported/rsc/reallyreallyhard0-32k | 16 | 45413.36 ± 2.2% | not timed | not timed | 32612.23 ± 0.2% | 20.94 ± 1.2% | not timed | not timed | 45348.12 ± 0.2% | | 1.00 | 1.39 | 2169.02 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 51731.59 ± 1.8% | not timed | not timed | 39370.47 ± 1.4% | 20.93 ± 0.1% | not timed | not timed | 52434.86 ± 1.3% | | 0.99 | 1.31 | 2472.21 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 272.98 ± 4.6% | not timed | not timed | 189.65 ± 5.0% | 50.42 ± 5.1% | not timed | not timed | 269.51 ± 10.4% | | 1.01 | 1.44 | 5.41 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 4948.07 ± 1.8% | not timed | not timed | 6017.92 ± 0.6% | 28.14 ± 1.8% | not timed | not timed | 4944.57 ± 0.7% | | 1.00 | 0.82 | 175.86 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 41969.09 ± 0.9% | not timed | not timed | 32740.72 ± 0.6% | 21.00 ± 2.2% | not timed | not timed | 41866.01 ± 1.8% | | 1.00 | 1.28 | 1998.31 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 51382.50 ± 1.7% | not timed | not timed | 39380.18 ± 2.0% | 20.90 ± 0.2% | not timed | not timed | 51767.38 ± 2.3% | | 0.99 | 1.30 | 2458.70 |
| imported/sherlock/name-sherlock | 776 | 36651.68 ± 2.1% | not timed | not timed | 31413.21 ± 1.3% | 9258.35 ± 20.5% | not timed | not timed | 36814.72 ± 3.2% | | 1.00 | 1.17 | 3.96 |
| imported/sherlock/name-holmes | 2766 | 21183.58 ± 1.9% | not timed | not timed | 18427.68 ± 1.5% | 3012.16 ± 26.7% | not timed | not timed | 21363.24 ± 4.1% | | 0.99 | 1.15 | 7.03 |
| imported/sherlock/name-sherlock-holmes | 1365 | 37404.48 ± 9.4% | not timed | not timed | 31886.44 ± 1.7% | 7453.61 ± 10.1% | not timed | not timed | 38128.60 ± 10.5% | | 0.98 | 1.17 | 5.02 |
| imported/sherlock/name-sherlock-casei | 816 | 35034.79 ± 1.8% | not timed | not timed | 9388.15 ± 0.2% | 28.59 ± 0.7% | not timed | not timed | 35006.52 ± 0.8% | | 1.00 | 3.73 | 1225.38 |
| imported/sherlock/name-holmes-casei | 2802 | 18393.33 ± 1.2% | not timed | not timed | 5854.72 ± 1.9% | 35.31 ± 0.3% | not timed | not timed | 18367.11 ± 1.7% | | 1.00 | 3.14 | 520.97 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 30063.53 ± 0.5% | not timed | not timed | 9007.90 ± 1.3% | 28.53 ± 0.6% | not timed | not timed | 30131.72 ± 1.1% | | 1.00 | 3.34 | 1053.57 |
| imported/sherlock/name-whitespace | 1461 | 21450.52 ± 2.2% | not timed | not timed | 22250.52 ± 0.4% | 6783.71 ± 20.2% | not timed | not timed | 21480.48 ± 2.8% | | 1.00 | 0.96 | 3.16 |
| imported/sherlock/name-alt1 | 1142 | 20731.06 ± 11.7% | not timed | not timed | 22140.47 ± 0.5% | 3764.88 ± 20.6% | not timed | not timed | 20447.63 ± 2.4% | | 1.01 | 0.94 | 5.51 |
| imported/sherlock/name-alt2 | 3542 | 12272.99 ± 2.0% | not timed | not timed | 7750.77 ± 0.4% | 27.14 ± 0.4% | not timed | not timed | 12249.47 ± 2.1% | | 1.00 | 1.58 | 452.24 |
| imported/sherlock/name-alt3 | 4507 | 8593.20 ± 1.2% | not timed | not timed | 6994.46 ± 0.3% | 8.65 ± 3.3% | not timed | not timed | 8553.22 ± 1.2% | | 1.00 | 1.23 | 993.46 |
| imported/sherlock/name-alt3-casei | 4593 | 1580.17 ± 1.0% | not timed | not timed | 1086.25 ± 0.8% | 5.68 ± 0.3% | not timed | not timed | 1578.92 ± 0.9% | | 1.00 | 1.45 | 278.41 |
| imported/sherlock/name-alt4 | 3686 | 7122.00 ± 11.0% | not timed | not timed | 6015.85 ± 28.7% | 27.11 ± 1.0% | not timed | not timed | 7113.20 ± 0.6% | | 1.00 | 1.18 | 262.73 |
| imported/sherlock/name-alt4-casei | 4254 | 3136.59 ± 2.2% | not timed | not timed | 3137.32 ± 0.6% | 16.65 ± 2.6% | not timed | not timed | 3134.87 ± 24.9% | | 1.00 | 1.00 | 188.33 |
| imported/sherlock/name-alt5 | 4028 | 10468.60 ± 4.3% | not timed | not timed | 7364.72 ± 0.4% | 19.23 ± 1.3% | not timed | not timed | 10452.05 ± 8.4% | | 1.00 | 1.42 | 544.35 |
| imported/sherlock/name-alt5-casei | 4104 | 4806.94 ± 3.2% | not timed | not timed | 2387.45 ± 1.4% | 12.29 ± 3.7% | not timed | not timed | 4792.76 ± 4.7% | | 1.00 | 2.01 | 391.27 |
| imported/sherlock/no-match-uncommon | 0 | 53460.95 ± 1.7% | not timed | not timed | 49099.95 ± 1.4% | 44389.77 ± 0.2% | not timed | not timed | 53614.26 ± 1.1% | | 1.00 | 1.09 | 1.20 |
| imported/sherlock/no-match-common | 0 | 52055.40 ± 1.0% | not timed | not timed | 49053.00 ± 1.9% | 1571.76 ± 0.5% | not timed | not timed | 51985.97 ± 0.6% | | 1.00 | 1.06 | 33.12 |
| imported/sherlock/no-match-really-common | 0 | 40438.06 ± 5.6% | not timed | not timed | 30596.97 ± 6.9% | 1569.72 ± 0.6% | not timed | not timed | 40569.89 ± 0.9% | | 1.00 | 1.32 | 25.76 |
| imported/sherlock/the-lower | 21654 | 2448.03 ± 0.6% | not timed | not timed | 2185.51 ± 0.2% | 225.62 ± 14.6% | not timed | not timed | 2437.04 ± 3.5% | | 1.00 | 1.12 | 10.85 |
| imported/sherlock/the-upper | 2223 | 16818.14 ± 1.8% | not timed | not timed | 18691.89 ± 2.2% | 2241.31 ± 13.2% | not timed | not timed | 16854.29 ± 0.8% | | 1.00 | 0.90 | 7.50 |
| imported/sherlock/the-casei | 23961 | 2300.39 ± 1.5% | not timed | not timed | 1127.10 ± 0.3% | 32.52 ± 1.5% | not timed | not timed | 2306.26 ± 0.4% | | 1.00 | 2.04 | 70.73 |
| imported/sherlock/everything-greedy | 581881 | 240.90 ± 15.2% | not timed | not timed | 143.67 ± 2.4% | 24.01 ± 26.6% | not timed | not timed | 244.42 ± 2.5% | | 0.99 | 1.68 | 10.03 |
| imported/sherlock/everything-greedy-nl | 594933 | 447.46 ± 1.3% | not timed | not timed | 186.55 ± 2.2% | 26.96 ± 4.4% | not timed | not timed | 447.91 ± 1.1% | | 1.00 | 2.40 | 16.60 |
| imported/sherlock/letters | 447175 | 52.21 ± 9.5% | not timed | not timed | 29.49 ± 0.4% | 4.50 ± 31.1% | not timed | not timed | 51.99 ± 11.0% | | 1.00 | 1.77 | 11.61 |
| imported/sherlock/letters-upper | 14180 | 382.04 ± 1.1% | not timed | not timed | 319.87 ± 0.5% | 24.87 ± 22.4% | not timed | not timed | 381.75 ± 0.4% | | 1.00 | 1.19 | 15.36 |
| imported/sherlock/letters-lower | 432995 | 53.12 ± 1.1% | not timed | not timed | 28.01 ± 0.5% | 5.20 ± 26.6% | not timed | not timed | 51.81 ± 50.8% | | 1.03 | 1.90 | 10.21 |
| imported/sherlock/words | 447639 | 92.14 ± 0.6% | not timed | not timed | 72.70 ± 0.6% | 12.43 ± 36.2% | not timed | not timed | 92.30 ± 0.8% | | 1.00 | 1.27 | 7.41 |
| imported/sherlock/before-holmes | 4073 | 9666.86 ± 3.8% | not timed | not timed | 9733.10 ± 0.5% | 20.30 ± 19.3% | not timed | not timed | 9671.45 ± 0.7% | | 1.00 | 0.99 | 476.30 |
| imported/sherlock/before-after-holmes | 2593 | 9314.66 ± 2.7% | not timed | not timed | 10956.37 ± 2.5% | 20.30 ± 2.8% | not timed | not timed | 9314.18 ± 10.5% | | 1.00 | 0.85 | 458.80 |
| imported/sherlock/holmes-cochar-watson | 150 | 7327.40 ± 1.6% | not timed | not timed | 5918.26 ± 1.3% | 26.95 ± 0.3% | not timed | not timed | 7373.30 ± 0.8% | | 0.99 | 1.24 | 271.86 |
| imported/sherlock/holmes-coword-watson | 14309 | 1117.88 ± 0.4% | not timed | not timed | 1074.80 ± 0.7% | 5.89 ± 0.6% | not timed | not timed | 1113.89 ± 1.4% | | 1.00 | 1.04 | 189.78 |
| imported/sherlock/quotes | 14437 | 1262.29 ± 1.1% | not timed | not timed | 1554.61 ± 6.2% | 29.29 ± 35.1% | not timed | not timed | 1260.67 ± 10.5% | | 1.00 | 0.81 | 43.10 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 25646.01 ± 1.0% | not timed | not timed | 24969.46 ± 3.3% | 31.77 ± 0.6% | not timed | not timed | 25512.01 ± 1.4% | | 1.01 | 1.03 | 807.30 |
| imported/sherlock/word-ending-n | 35297 | 407.82 ± 0.2% | not timed | not timed | 352.72 ± 0.3% | 20.41 ± 11.7% | not timed | not timed | 404.37 ± 0.1% | | 1.01 | 1.16 | 19.98 |
| imported/sherlock/repeated-class-negation | 2130 | 10808.93 ± 0.9% | not timed | not timed | 11897.77 ± 2.2% | 9.74 ± 0.8% | not timed | not timed | 10799.75 ± 0.2% | | 1.00 | 0.91 | 1110.23 |
| imported/sherlock/ing-suffix | 20547 | 488.23 ± 0.8% | not timed | not timed | 445.68 ± 3.4% | 24.43 ± 21.3% | not timed | not timed | 473.55 ± 0.3% | | 1.03 | 1.10 | 19.99 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1320.80 ± 0.8% | not timed | not timed | 1936.50 ± 0.4% | 17.56 ± 62.6% | not timed | not timed | 1324.59 ± 0.7% | | 1.00 | 0.68 | 75.22 |
| opt/accelerate/whole-line | 239963 | 444.93 ± 1.1% | not timed | not timed | 345.15 ± 0.2% | 75.55 ± 18.7% | not timed | not timed | 371.31 ± 1.6% | | 1.20 | 1.29 | 5.89 |
| opt/accelerate/non-dna | 16745 | 372.65 ± 23.2% | not timed | not timed | 365.14 ± 0.2% | 25.27 ± 51.5% | not timed | not timed | 362.37 ± 0.6% | | 1.03 | 1.02 | 14.75 |
| opt/backtrack/words-english | 40536 | 93.93 ± 30.4% | not timed | not timed | 83.31 ± 12.3% | 16.98 ± 8.1% | not timed | not timed | 96.24 ± 6.7% | | 0.98 | 1.13 | 5.53 |
| opt/fixed-length/too-small-ascii | 0 | 961.61 ± 0.8% | not timed | not timed | 621.31 ± 0.4% | 99.26 ± 1.9% | not timed | not timed | 959.92 ± 1.7% | | 1.00 | 1.55 | 9.69 |
| opt/fixed-length/too-big-ascii | 0 | 8341.80 ± 2.3% | not timed | not timed | 4914.08 ± 0.3% | 114.72 ± 0.7% | not timed | not timed | 8345.92 ± 0.2% | | 1.00 | 1.70 | 72.72 |
| opt/fixed-length/go33484-1 | 0 | 1529805.43 ± 5.1% | not timed | not timed | 942889.77 ± 2.6% | 59679.64 ± 2.4% | not timed | not timed | 1529186.28 ± 4.7% | | 1.00 | 1.62 | 25.63 |
| opt/fixed-length/go33484-2 | 0 | 1601744.51 ± 0.6% | not timed | not timed | 945968.32 ± 0.7% | 22813.39 ± 1.3% | not timed | not timed | 1605008.33 ± 1.4% | | 1.00 | 1.69 | 70.21 |
| opt/fixed-length/go33484-3 | 0 | 160147.68 ± 1.5% | not timed | not timed | 94140.05 ± 1.2% | 713.03 ± 5.4% | not timed | not timed | 160448.37 ± 0.8% | | 1.00 | 1.70 | 224.60 |
| opt/literal-alt/one-pattern | 1 | 508.36 ± 3.4% | not timed | not timed | 484.10 ± 0.2% | 0.30 ± 3.7% | not timed | not timed | 507.70 ± 2.0% | | 1.00 | 1.05 | 1670.59 |
| opt/onepass/fn-predicate | 916 | 315.05 ± 1.0% | not timed | not timed | 319.89 ± 0.4% | 176.14 ± 48.9% | not timed | not timed | 315.81 ± 1.8% | | 1.00 | 0.98 | 1.79 |
| opt/onepass/first-three-words-english | 35128 | 125.56 ± 4.6% | not timed | not timed | 187.96 ± 22.7% | 63.98 ± 16.6% | not timed | not timed | 126.72 ± 3.6% | | 0.99 | 0.67 | 1.96 |
| opt/prefilter/literal-english | 1 | 53023.62 ± 1.0% | not timed | not timed | 39539.33 ± 0.7% | 19237.44 ± 20.2% | not timed | not timed | 52872.34 ± 8.3% | | 1.00 | 1.34 | 2.76 |
| opt/prefilter/literal-casei-english | 1 | 36521.52 ± 2.8% | not timed | not timed | 11873.78 ± 0.4% | 28.80 ± 0.5% | not timed | not timed | 36725.28 ± 25.5% | | 0.99 | 3.08 | 1267.93 |
| opt/prefilter/literal-russian | 1 | 54145.22 ± 0.9% | not timed | not timed | 39415.67 ± 0.3% | 1581.93 ± 24.4% | not timed | not timed | 54097.90 ± 0.8% | | 1.00 | 1.37 | 34.23 |
| opt/prefilter/literal-casei-russian | 1 | 21802.85 ± 13.4% | not timed | not timed | 8246.77 ± 0.9% | 30.52 ± 0.4% | not timed | not timed | 21828.10 ± 16.4% | | 1.00 | 2.64 | 714.46 |
| opt/prefilter/rust-functions | 948 | 11742.51 ± 3.9% | not timed | not timed | 10482.76 ± 0.9% | 1393.75 ± 1.4% | not timed | not timed | 11746.51 ± 0.6% | | 1.00 | 1.12 | 8.43 |
| opt/reverse-anchored/word-end | 1 | 28831445.06 ± 0.7% | not timed | not timed | 22637118.79 ± 0.2% | 41.84 ± 0.2% | not timed | not timed | 28799714.79 ± 1.4% | | 1.00 | 1.27 | 689049.26 |
| opt/reverse-inner/holmes | 2593 | 9372.56 ± 1.1% | not timed | not timed | 10999.87 ± 20.2% | 20.25 ± 0.7% | not timed | not timed | 9373.85 ± 1.3% | | 1.00 | 0.85 | 462.87 |
| opt/reverse-inner/email | 47 | 51997.58 ± 5.9% | not timed | not timed | 56442.02 ± 1.4% | 27.65 ± 1.3% | not timed | not timed | 52253.44 ± 6.1% | | 1.00 | 0.92 | 1880.46 |
| opt/reverse-inner/factored-prefix | 3542 | 517.81 ± 1.6% | not timed | not timed | 511.10 ± 1.1% | 10.84 ± 3.1% | not timed | not timed | 515.48 ± 2.5% | | 1.00 | 1.01 | 47.78 |
| opt/reverse-inner/no-quadratic-backward | 0 | 18357.65 ± 25.7% | not timed | not timed | 527.50 ± 1.5% | 62.96 ± 3.5% | not timed | not timed | 18571.71 ± 4.4% | | 0.99 | 34.80 | 291.56 |
| opt/reverse-inner/no-quadratic-forward | 0 | 621.52 ± 6.8% | not timed | not timed | 246.47 ± 0.1% | 20.97 ± 17.6% | not timed | not timed | 619.06 ± 4.9% | | 1.00 | 2.52 | 29.64 |
| opt/reverse-suffix/holmes | 4073 | 9645.92 ± 2.8% | not timed | not timed | 9771.37 ± 0.4% | 20.14 ± 19.2% | not timed | not timed | 9634.07 ± 0.7% | | 1.00 | 0.99 | 479.03 |
| opt/reverse-suffix/no-quadratic | 0 | 18618.21 ± 0.4% | not timed | not timed | 533.95 ± 0.2% | 64.07 ± 26.8% | not timed | not timed | 18628.99 ± 5.4% | | 1.00 | 34.87 | 290.58 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 143.79 ± 2.9% | not timed | not timed | 137.63 ± 0.4% | 11.48 ± 26.5% | not timed | not timed | 143.73 ± 38.1% | | 1.00 | 1.04 | 12.53 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 142.31 ± 6.7% | not timed | not timed | 135.70 ± 0.7% | 12.22 ± 26.9% | not timed | not timed | 143.68 ± 37.1% | | 0.99 | 1.05 | 11.64 |
| reported/i1095-word-repetition/unicode-search | 512 | 143.18 ± 79.6% | not timed | not timed | 0.40 ± 3.6% | 92.52 ± 51.8% | not timed | not timed | 143.31 ± 79.9% | | 1.00 | 359.13 | 1.55 |
| reported/i1095-word-repetition/ascii-search | 256 | 267.23 ± 26.3% | not timed | not timed | 243.55 ± 1.4% | 80.84 ± 0.9% | not timed | not timed | 267.12 ± 6.7% | | 1.00 | 1.10 | 3.31 |
| reported/i13-subset-regex/original-ascii | 4094 | 9419.32 ± 1.5% | not timed | not timed | 3169.85 ± 1.1% | 9.57 ± 1.6% | not timed | not timed | 9358.78 ± 9.4% | | 1.01 | 2.97 | 984.71 |
| reported/i13-subset-regex/original-unicode | 4094 | 9345.27 ± 2.0% | not timed | not timed | 164.39 ± 2.0% | 9.54 ± 2.0% | not timed | not timed | 9380.57 ± 1.1% | | 1.00 | 56.85 | 979.13 |
| reported/i13-subset-regex/big-ascii | 1955 | 8838.61 ± 0.5% | not timed | not timed | 44.37 ± 3.9% | 8.23 ± 2.2% | not timed | not timed | 8880.90 ± 1.2% | | 1.00 | 199.21 | 1074.55 |
| reported/i13-subset-regex/big-unicode | 1955 | 8784.69 ± 0.7% | not timed | not timed | 7.84 ± 55.6% | 8.23 ± 1.9% | not timed | not timed | 8839.15 ± 1.0% | | 0.99 | 1121.19 | 1067.27 |
| reported/i13-subset-regex/huge-ascii | 55 | 8246.10 ± 1.1% | not timed | not timed | 7.23 ± 0.9% | 7.24 ± 2.9% | not timed | not timed | 8314.66 ± 1.9% | | 0.99 | 1141.14 | 1139.02 |
| reported/i13-subset-regex/huge-unicode | 55 | 8140.13 ± 1.6% | not timed | not timed | 6.88 ± 1.2% | 7.29 ± 1.0% | not timed | not timed | 8111.22 ± 2.9% | | 1.00 | 1182.61 | 1115.96 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.12 ± 0.6% | not timed | not timed | 7.25 ± 1.4% | 7.32 ± 0.8% | not timed | not timed | 5.13 ± 0.3% | | 1.00 | 0.71 | 0.70 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.07 ± 1.9% | not timed | not timed | 7.22 ± 2.6% | 7.29 ± 1.7% | not timed | not timed | 5.03 ± 1.2% | | 1.01 | 0.70 | 0.70 |
| reported/i787-keywords/ascii | 5674 | 417.49 ± 0.2% | not timed | not timed | 124.04 ± 0.5% | 5.23 ± 0.4% | not timed | not timed | 418.19 ± 0.5% | | 1.00 | 3.37 | 79.78 |
| reported/i787-keywords/opt-ascii | 5674 | 416.76 ± 3.9% | not timed | not timed | 213.18 ± 0.3% | 8.44 ± 32.2% | not timed | not timed | 416.79 ± 0.8% | | 1.00 | 1.95 | 49.36 |
| slow/quadratic-regex-1x | 100 | 6.49 ± 6.1% | not timed | not timed | 4.62 ± 0.2% | 0.04 ± 0.7% | not timed | not timed | 6.16 ± 5.9% | | 1.05 | 1.40 | 155.25 |
| slow/quadratic-regex-2x | 199 | 2.93 ± 21.3% | not timed | not timed | 2.49 ± 0.3% | 0.01 ± 0.5% | not timed | not timed | 2.93 ± 4.9% | | 1.00 | 1.18 | 275.46 |
| slow/quadratic-haystack-1x | 100 | 22.63 ± 1.6% | not timed | not timed | 9.08 ± 2.5% | 0.81 ± 9.7% | not timed | not timed | 22.58 ± 5.6% | | 1.00 | 2.49 | 27.81 |
| slow/quadratic-haystack-2x | 200 | 20.33 ± 5.0% | not timed | not timed | 4.91 ± 28.5% | 0.44 ± 13.2% | not timed | not timed | 20.29 ± 2.6% | | 1.00 | 4.14 | 46.32 |
| unicode/codepoints/any-one | 1112064 | 259.78 ± 3.3% | not timed | not timed | 180.33 ± 4.3% | 15.10 ± 20.1% | not timed | not timed | 259.48 ± 26.9% | | 1.00 | 1.44 | 17.20 |
| unicode/codepoints/any-all | 4382592 | 247.65 ± 6.0% | not timed | not timed | 232.69 ± 7.9% | 91.74 ± 0.9% | not timed | not timed | 246.61 ± 1.5% | | 1.00 | 1.06 | 2.70 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 6.31 ± 0.3% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 533.11 ± 0.2% | not timed | not timed | 531.99 ± 0.2% | 113.55 ± 0.4% | not timed | not timed | 532.63 ± 0.6% | | 1.00 | 1.00 | 4.69 |
| unicode/overlapping-words/ascii | 6156 | 29.64 ± 33.5% | not timed | not timed | 33.69 ± 6.3% | 3.45 ± 2.7% | not timed | not timed | 29.82 ± 0.9% | | 0.99 | 0.88 | 8.58 |
| unicode/overlapping-words/english | 6156 | 11.99 ± 0.6% | not timed | not timed | 2.70 ± 0.6% | 2.17 ± 27.4% | not timed | not timed | 10.67 ± 2.4% | | 1.12 | 4.44 | 5.52 |
| unicode/overlapping-words/russian | 5710 | 5.98 ± 2.0% | not timed | not timed | 2.52 ± 0.7% | 5.25 ± 3.4% | not timed | not timed | 5.36 ± 1.0% | | 1.12 | 2.38 | 1.14 |
| unicode/word/boundary-any-english | 450561 | 107.98 ± 10.2% | not timed | not timed | 74.07 ± 1.7% | 10.00 ± 22.5% | not timed | not timed | 109.54 ± 1.3% | | 0.99 | 1.46 | 10.80 |
| unicode/word/boundary-long-english | 3466 | 534.05 ± 0.8% | not timed | not timed | 522.10 ± 0.5% | 26.60 ± 0.5% | not timed | not timed | 532.95 ± 0.7% | | 1.00 | 1.02 | 20.07 |
| unicode/word/around-holmes-english | 27 | 40629.01 ± 5.1% | not timed | not timed | 37686.33 ± 1.1% | 18.47 ± 0.8% | not timed | not timed | 40981.46 ± 16.5% | | 0.99 | 1.08 | 2199.26 |
| wild/bibleref/long | 874 | 487.99 ± 0.7% | not timed | not timed | 496.89 ± 0.8% | 6.42 ± 0.6% | not timed | not timed | 487.76 ± 0.6% | | 1.00 | 0.98 | 76.00 |
| wild/bibleref/short | 30 | 19.16 ± 13.1% | not timed | not timed | 26.02 ± 1.2% | 12.51 ± 14.6% | not timed | not timed | 19.04 ± 12.7% | | 1.01 | 0.74 | 1.53 |
| wild/bibleref/line | 874 | 396.96 ± 0.4% | not timed | not timed | 211.24 ± 0.5% | 7.71 ± 0.6% | not timed | not timed | 395.65 ± 1.1% | | 1.00 | 1.88 | 51.49 |
| wild/caddy/caddy | 6 | 353.20 ± 2.4% | not timed | not timed | 246.91 ± 1.3% | 61.90 ± 12.4% | not timed | not timed | 351.48 ± 2.9% | | 1.00 | 1.43 | 5.71 |
| wild/dot-star-capture/rust-src-tools | 6 | 1272.80 ± 2.6% | not timed | not timed | 351.03 ± 1.1% | 10.61 ± 1.0% | not timed | not timed | 1272.28 ± 2.0% | | 1.00 | 3.63 | 119.95 |
| wild/ruff/noqa | 84 | 437.44 ± 0.2% | not timed | not timed | 424.13 ± 0.7% | 16.44 ± 1.9% | not timed | not timed | 436.57 ± 0.6% | | 1.00 | 1.03 | 26.61 |
| wild/ruff/unnecessary-coding-comment | 16 | 930.49 ± 0.5% | not timed | not timed | 605.77 ± 12.1% | 112.73 ± 3.6% | not timed | not timed | 924.51 ± 12.0% | | 1.01 | 1.54 | 8.25 |
| wild/ruff/string-quote-prefix | 2972 | 1308.96 ± 0.5% | not timed | not timed | 346.14 ± 0.2% | 307.92 ± 10.4% | not timed | not timed | 1312.49 ± 28.8% | | 1.00 | 3.78 | 4.25 |
| wild/ruff/space-around-operator | 1224378 | 184.78 ± 9.4% | not timed | not timed | 181.15 ± 0.3% | 14.96 ± 3.6% | not timed | not timed | 184.86 ± 6.0% | | 1.00 | 1.02 | 12.35 |
| wild/ruff/shebang | 282 | 922.33 ± 2.6% | not timed | not timed | 321.77 ± 0.9% | 93.97 ± 18.0% | not timed | not timed | 923.52 ± 0.6% | | 1.00 | 2.87 | 9.82 |
| wild/rustsec-cargo-audit/original-unix | 471 | 17572.80 ± 5.1% | not timed | not timed | 19471.84 ± 4.2% | 6280.24 ± 1.8% | not timed | not timed | 16911.30 ± 2.7% | | 1.04 | 0.90 | 2.80 |
| wild/rustsec-cargo-audit/original-windows | 462 | 16330.13 ± 2.1% | not timed | not timed | 18644.48 ± 1.0% | 5956.61 ± 1.7% | not timed | not timed | 16301.61 ± 0.2% | | 1.00 | 0.88 | 2.74 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 16722.74 ± 1.2% | not timed | not timed | 19183.26 ± 0.6% | 6014.06 ± 0.7% | not timed | not timed | 16602.27 ± 1.7% | | 1.01 | 0.87 | 2.78 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 14489.80 ± 13.5% | not timed | not timed | 19234.94 ± 19.8% | 6156.94 ± 1.8% | not timed | not timed | 14278.98 ± 0.4% | | 1.01 | 0.75 | 2.35 |
| wild/url/search | 234965 | 384.25 ± 1.8% | not timed | not timed | 48.96 ± 2.0% | 1.85 ± 3.1% | not timed | not timed | 390.99 ± 4.2% | | 0.98 | 7.85 | 208.23 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 69.8% | not timed | not timed | 0.01 ± 8.8% | 0.01 ± 15.0% | not timed | not timed | 0.02 ± 4.8% | | 1.01 | 2.47 | 4.11 |
| dictionary/compile/english-15 | 1 | 0.27 ± 23.5% | not timed | not timed | 0.07 ± 2.0% | 0.09 ± 7.5% | not timed | not timed | 0.28 ± 3.7% | | 0.98 | 3.76 | 2.98 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.18 ± 11.1% | not timed | not timed | 0.02 ± 1.6% | 29.35 ± 21.8% | not timed | not timed | 0.18 ± 3.3% | | 1.01 | 9.20 | 0.0062 |
| reported/i1095-word-repetition/ascii-compile | 1 | 34.97 ± 3.2% | not timed | not timed | 13.58 ± 1.8% | 49.56 ± 18.6% | not timed | not timed | 36.26 ± 0.8% | | 0.96 | 2.57 | 0.71 |
| reported/i787-keywords/compile | 1 | 28.90 ± 2.8% | not timed | not timed | 1.96 ± 1.0% | 15.07 ± 22.0% | not timed | not timed | 28.82 ± 7.0% | | 1.00 | 14.75 | 1.92 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 278.47 ± 6.1% | not timed | not timed | 116.24 ± 1.5% | 490.74 ± 22.6% | not timed | not timed | 288.52 ± 6.3% | | 0.97 | 2.40 | 0.57 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 39.22 ± 2.6% | not timed | not timed | 4.24 ± 0.9% | 38.25 ± 7.6% | not timed | not timed | 39.89 ± 5.1% | | 0.98 | 9.25 | 1.03 |
| unicode/compile/one-letter | 53 | 5.36 ± 2.2% | not timed | not timed | 4.45 ± 2.5% | 53.52 ± 7.8% | not timed | not timed | 5.40 ± 19.1% | | 0.99 | 1.20 | 0.10 |
| unicode/compile/fifty-letters | 1 | 0.82 ± 5.2% | not timed | not timed | 0.10 ± 2.2% | 50.16 ± 17.3% | not timed | not timed | 0.84 ± 2.2% | | 0.97 | 7.97 | 0.0163 |
| unicode/compile/fifty-letters-ascii | 1 | 158.93 ± 7.0% | not timed | not timed | 55.51 ± 0.6% | 181.06 ± 25.7% | not timed | not timed | 161.62 ± 15.0% | | 0.98 | 2.86 | 0.88 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 330.02 ± 9.4% | not timed | not timed | 37.44 ± 1.9% | 564.97 ± 32.1% | not timed | not timed | 342.43 ± 7.2% | | 0.96 | 8.82 | 0.58 |
| unicode/compile/match-every-line-ascii | 4 | 504.17 ± 8.2% | not timed | not timed | 133.76 ± 1.3% | 570.12 ± 24.1% | not timed | not timed | 513.16 ± 2.2% | | 0.98 | 3.77 | 0.88 |
| unicode/compile/negated-class-matches-codepoint | 1 | 266.50 ± 6.5% | not timed | not timed | 42.14 ± 0.7% | 1063.83 ± 1.2% | not timed | not timed | 282.47 ± 6.8% | | 0.94 | 6.32 | 0.25 |
| wild/bibleref/compile | 3 | 4.26 ± 20.5% | not timed | not timed | 1.94 ± 1.0% | 29.43 ± 5.4% | not timed | not timed | 4.80 ± 15.6% | | 0.89 | 2.19 | 0.14 |
| wild/url/compile | 1 | 0.50 ± 8.6% | not timed | not timed | 0.16 ± 2.2% | 0.34 ± 25.9% | not timed | not timed | 0.50 ± 1.0% | | 1.00 | 3.03 | 1.48 |

