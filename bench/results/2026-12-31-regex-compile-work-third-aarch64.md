# bench-regex

| Field | Value |
|---|---|
| Commit | f0a0337e |
| Version | v0.14.0+41 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/52969311337 |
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
| literal: a word | 217 | 19157.13 ± 1.7% | 10642.83 ± 0.6% | 32.24 ± 0.3% | 18197.88 ± 1.1% | 9178.09 ± 10.4% | 17.87 ± 0.3% | 86.42 ± 0.2% | 19209.33 ± 1.3% | 1.80 | 1.00 | 1.05 | 2.09 |
| literal: a word that is not there | 0 | 21217.82 ± 4.0% | 9747.40 ± 0.4% | 32.05 ± 0.3% | 19582.96 ± 4.0% | 27655.20 ± 6.8% | 17.67 ± 0.2% | 80.78 ± 0.5% | 21202.85 ± 4.1% | 2.18 | 1.00 | 1.08 | 0.77 |
| literal: one of four words | 661 | 6378.54 ± 0.2% | 1775.76 ± 0.3% | 15.93 ± 0.6% | 3945.53 ± 0.4% | 21.87 ± 0.1% | 5.47 ± 0.1% | 6.93 ± 0.2% | 6386.21 ± 0.4% | 3.59 | 1.00 | 1.62 | 291.62 |
| literal: a word in any case | 217 | 14239.61 ± 0.4% | 1900.67 ± 0.2% | 23.20 ± 0.1% | 3966.19 ± 0.4% | 37.98 ± 0.3% | refused | differs | 14249.68 ± 0.4% | 7.49 | 1.00 | 3.59 | 374.93 |
| literal: an href attribute | 33 | 15607.22 ± 1.3% | 621.08 ± 0.1% | 29.74 ± 0.4% | 16997.97 ± 2.1% | 2255.61 ± 1.9% | 13.71 ± 0.4% | 75.47 ± 0.2% | 15644.72 ± 0.7% | 25.13 | 1.00 | 0.92 | 6.92 |
| literal: a word, second text | 123 | 19655.63 ± 2.7% | 4495.11 ± 0.3% | 31.43 ± 0.3% | 18262.48 ± 2.9% | 7526.55 ± 1.0% | 20.62 ± 0.4% | 70.67 ± 1.1% | 19581.37 ± 1.4% | 4.37 | 1.00 | 1.08 | 2.61 |
| class: two capitalized words | 1331 | 1151.75 ± 1.0% | 615.20 ± 0.2% | 29.64 ± 0.4% | 585.24 ± 0.1% | 40.53 ± 4.7% | 15.21 ± 0.3% | 67.59 ± 0.5% | 1153.16 ± 0.2% | 1.87 | 1.00 | 1.97 | 28.42 |
| class: a word that ends in ing | 3399 | 585.06 ± 0.2% | 585.31 ± 0.3% | 20.00 ± 0.2% | 547.64 ± 0.1% | 29.55 ± 9.9% | 8.38 ± 0.2% | 18.16 ± 0.3% | 585.95 ± 0.2% | 1.00 | 1.00 | 1.07 | 19.80 |
| class: a word in capitals | 2332 | 1529.31 ± 0.2% | 619.37 ± 0.1% | 31.49 ± 0.4% | 572.47 ± 0.0% | 43.60 ± 0.2% | 17.49 ± 0.4% | 83.20 ± 0.3% | 1529.44 ± 0.3% | 2.47 | 1.00 | 2.67 | 35.08 |
| class: a number | 8288 | 2618.96 ± 0.7% | 840.87 ± 0.3% | 31.00 ± 0.3% | 1738.49 ± 0.2% | 42.52 ± 16.8% | 0.58 ± 0.2% | 57.12 ± 0.2% | 2617.62 ± 0.3% | 3.11 | 1.00 | 1.51 | 61.60 |
| class: two capitalized words, second text | 5359 | 528.92 ± 0.2% | 537.55 ± 0.2% | 26.67 ± 0.2% | 485.15 ± 0.5% | 35.12 ± 6.4% | 17.52 ± 0.2% | 62.84 ± 0.5% | 529.57 ± 0.1% | 0.98 | 1.00 | 1.09 | 15.06 |
| other: a word between two words | 6104 | 765.85 ± 0.2% | 606.43 ± 0.1% | 26.62 ± 0.2% | 734.96 ± 0.1% | 109.43 ± 9.0% | 11.53 ± 0.3% | 69.25 ± 0.7% | 765.87 ± 0.1% | 1.26 | 1.00 | 1.04 | 7.00 |
| other: a number before a unit, second text | 1481 | 6105.36 ± 1.4% | 1128.21 ± 0.2% | 30.00 ± 0.2% | 5659.51 ± 0.6% | 40.70 ± 16.4% | 18.59 ± 0.2% | 65.36 ± 0.2% | 6125.31 ± 0.4% | 5.41 | 1.00 | 1.08 | 150.01 |
| other: a heading's start tag | 110 | 13995.26 ± 0.6% | 751.71 ± 0.1% | 31.05 ± 0.1% | 1706.30 ± 0.3% | 1586.27 ± 5.7% | 16.68 ± 0.4% | 87.84 ± 0.5% | 14029.51 ± 1.4% | 18.62 | 1.00 | 8.20 | 8.82 |
| other: a whole word | 217 | 15954.88 ± 0.6% | 614.02 ± 0.1% | 32.22 ± 0.5% | 14562.04 ± 0.9% | 49.41 ± 0.3% | 13.93 ± 0.3% | 55.26 ± 0.7% | 16065.73 ± 0.7% | 25.98 | 0.99 | 1.10 | 322.90 |
| other: a line's first word, second text | 3716 | 2573.47 ± 0.6% | 603.30 ± 0.2% | 34.15 ± 0.3% | 1730.10 ± 0.9% | 62.16 ± 5.7% | refused | refused | 2590.02 ± 0.3% | 4.27 | 0.99 | 1.49 | 41.40 |
| other: fourteen octets before an x | 87 | 21802.13 ± 0.6% | 248.07 ± 0.5% | 7.74 ± 0.2% | 3970.95 ± 0.7% | 10.64 ± 0.3% | differs | 17.85 ± 0.2% | 21486.84 ± 6.0% | 87.89 | 1.01 | 5.49 | 2049.74 |
| other: a Greek word | 21815 | 528.66 ± 0.5% | 419.14 ± 0.2% | 40.10 ± 0.2% | 290.20 ± 0.2% | 44.36 ± 9.0% | differs | refused | 531.85 ± 0.7% | 1.26 | 0.99 | 1.82 | 11.92 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.64 ± 0.1% | 29.70 ± 0.2% | 1.00 ± 0.3% | 19.80 ± 0.5% | 2.76 ± 0.3% | differs | 3.99 ± 0.2% | 29.64 ± 0.1% | 1.00 | 1.00 | 1.50 | 10.75 |
| a UUID | 32895 | 24.46 ± 0.1% | 24.56 ± 0.1% | 0.83 ± 0.4% | 15.06 ± 0.3% | 3.10 ± 0.1% | 0.76 ± 0.6% | 3.61 ± 0.2% | 24.40 ± 0.3% | 1.00 | 1.00 | 1.62 | 7.89 |
| an IPv4 address | 33176 | 39.10 ± 0.1% | 39.14 ± 0.3% | 2.31 ± 0.2% | 28.96 ± 0.7% | 6.68 ± 0.2% | differs | 4.09 ± 0.1% | 39.13 ± 0.3% | 1.00 | 1.00 | 1.35 | 5.86 |
| a date and time | 32954 | 33.94 ± 0.2% | 34.18 ± 0.2% | 1.62 ± 0.9% | 21.20 ± 0.3% | 7.04 ± 0.1% | 1.33 ± 0.3% | 7.06 ± 0.3% | 34.09 ± 0.2% | 0.99 | 1.00 | 1.60 | 4.82 |
| a field path | 32606 | 32.98 ± 0.2% | 33.03 ± 0.2% | 1.14 ± 0.6% | 23.05 ± 0.4% | 3.48 ± 0.8% | differs | 2.88 ± 0.1% | 33.02 ± 0.1% | 1.00 | 1.00 | 1.43 | 9.47 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.44 ± 0.2% | 11.41 ± 0.4% | 11.41 ± 0.8% | 12.22 ± 0.1% | 4.94 ± 1.5% | 1.00 ± 0.8% | none | 11.41 ± 0.6% | 1.00 | 1.00 | 0.94 | 2.32 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 254.30 ± 0.3% | 254.32 ± 0.2% | 299.20 ± 0.4% | 86.19 ± 0.1% | 216.77 ± 1.2% | 506.91 ± 0.7% | 3714.97 ± 0.3% | 254.57 ± 0.5% | 1.00 | 1.00 | 2.95 | 1.17 |
| a UUID | 62 | 179.73 ± 0.2% | 179.78 ± 0.2% | 201.40 ± 0.2% | 45.55 ± 0.6% | 98.79 ± 2.3% | 195.34 ± 1.4% | 4386.35 ± 0.3% | 179.81 ± 0.3% | 1.00 | 1.00 | 3.95 | 1.82 |
| an IPv4 address | 29 | 416.57 ± 0.2% | 416.65 ± 0.5% | 551.60 ± 0.3% | 76.01 ± 0.3% | 130.39 ± 0.7% | 312.72 ± 0.7% | 7442.18 ± 0.3% | 416.55 ± 1.6% | 1.00 | 1.00 | 5.48 | 3.19 |
| a date and time | 56 | 267.90 ± 0.4% | 268.49 ± 0.4% | 318.28 ± 0.2% | 72.30 ± 0.9% | 137.19 ± 2.2% | 338.36 ± 1.9% | 4931.93 ± 0.2% | 268.12 ± 0.2% | 1.00 | 1.00 | 3.71 | 1.95 |
| a field path | 39 | 276.23 ± 0.9% | 276.48 ± 0.4% | 330.79 ± 0.3% | 79.13 ± 1.4% | 202.53 ± 2.1% | 510.64 ± 1.9% | 4696.19 ± 0.3% | 276.30 ± 0.5% | 1.00 | 1.00 | 3.49 | 1.36 |
| literal: a word | 7 | 590.08 ± 0.8% | 634.22 ± 0.7% | 1017.43 ± 0.1% | 490.23 ± 0.3% | 625.82 ± 2.7% | 970.39 ± 0.6% | 28476.21 ± 0.1% | 590.09 ± 0.4% | 0.93 | 1.00 | 1.20 | 0.94 |
| literal: a word that is not there | 8 | 559.61 ± 0.7% | 602.52 ± 0.4% | 943.01 ± 0.5% | 442.25 ± 0.2% | 597.25 ± 1.4% | 909.18 ± 1.0% | 27686.87 ± 0.4% | 559.34 ± 0.4% | 0.93 | 1.00 | 1.27 | 0.94 |
| literal: one of four words | 26 | 239.14 ± 0.4% | 355.90 ± 0.6% | 452.58 ± 0.5% | 49.77 ± 0.8% | 241.42 ± 0.8% | 366.92 ± 0.7% | 15164.38 ± 0.4% | 238.70 ± 0.4% | 0.67 | 1.00 | 4.80 | 0.99 |
| literal: a word in any case | 11 | 437.63 ± 0.2% | 467.56 ± 0.3% | 644.42 ± 0.4% | 15.71 ± 0.4% | 641.68 ± 3.4% | refused | 22700.20 ± 0.3% | 437.64 ± 0.1% | 0.94 | 1.00 | 27.86 | 0.68 |
| literal: an href attribute | 12 | 303.58 ± 0.4% | 312.56 ± 0.4% | 383.53 ± 0.4% | 44.57 ± 2.2% | 493.65 ± 1.5% | 806.09 ± 2.7% | 20774.78 ± 0.8% | 303.28 ± 0.3% | 0.97 | 1.00 | 6.81 | 0.61 |
| literal: a word, second text | 10 | 508.71 ± 0.5% | 554.66 ± 0.4% | 833.24 ± 0.4% | 407.18 ± 0.9% | 530.21 ± 1.9% | 831.89 ± 0.5% | 25850.77 ± 0.6% | 508.72 ± 0.4% | 0.92 | 1.00 | 1.25 | 0.96 |
| class: two capitalized words | 23 | 421.67 ± 0.9% | 440.59 ± 0.7% | 595.04 ± 1.0% | 99.84 ± 1.0% | 501.43 ± 2.6% | 792.21 ± 0.5% | 6228.34 ± 0.1% | 421.98 ± 0.5% | 0.96 | 1.00 | 4.22 | 0.84 |
| class: a word that ends in ing | 9 | 552.62 ± 0.4% | 607.91 ± 0.4% | 949.62 ± 0.2% | 131.56 ± 1.1% | 751.51 ± 1.1% | 1142.17 ± 0.7% | 15249.06 ± 0.1% | 553.20 ± 0.2% | 0.91 | 1.00 | 4.20 | 0.74 |
| class: a word in capitals | 16 | 516.66 ± 0.2% | 545.01 ± 0.4% | 801.11 ± 0.1% | 135.35 ± 1.9% | 748.92 ± 1.0% | 1049.50 ± 0.3% | 8170.25 ± 0.3% | 516.83 ± 0.3% | 0.95 | 1.00 | 3.82 | 0.69 |
| class: a number | 6 | 671.93 ± 0.3% | 720.07 ± 0.2% | 1232.01 ± 0.1% | 41.90 ± 1.0% | 1399.15 ± 0.6% | 2070.09 ± 2.4% | 21738.83 ± 0.2% | 671.97 ± 0.5% | 0.93 | 1.00 | 16.04 | 0.48 |
| class: two capitalized words, second text | 23 | 421.21 ± 0.3% | 440.98 ± 0.4% | 594.79 ± 0.4% | 100.15 ± 1.7% | 499.64 ± 1.5% | 778.69 ± 0.2% | 6229.79 ± 0.2% | 421.76 ± 0.2% | 0.96 | 1.00 | 4.21 | 0.84 |
| other: a word between two words | 13 | 485.18 ± 0.3% | 503.07 ± 0.6% | 714.07 ± 0.2% | 133.91 ± 1.5% | 497.13 ± 1.3% | 842.53 ± 0.4% | 14180.95 ± 0.3% | 484.69 ± 0.5% | 0.96 | 1.00 | 3.62 | 0.98 |
| other: a number before a unit, second text | 15 | 440.32 ± 0.2% | 481.41 ± 0.4% | 672.98 ± 0.2% | 39.51 ± 0.3% | 627.72 ± 1.6% | 954.10 ± 0.2% | 14743.29 ± 0.1% | 440.02 ± 0.2% | 0.91 | 1.00 | 11.14 | 0.70 |
| other: a heading's start tag | 13 | 320.57 ± 0.6% | 326.38 ± 0.5% | 404.79 ± 0.4% | 43.76 ± 0.7% | 621.87 ± 1.8% | 905.26 ± 0.3% | 17310.72 ± 0.2% | 321.08 ± 0.3% | 0.98 | 1.00 | 7.33 | 0.52 |
| other: a whole word | 11 | 515.57 ± 0.4% | 549.49 ± 0.3% | 811.93 ± 0.2% | 120.83 ± 0.3% | 558.19 ± 1.6% | 857.56 ± 0.6% | 25655.72 ± 0.6% | 515.41 ± 0.3% | 0.94 | 1.00 | 4.27 | 0.92 |
| other: a line's first word, second text | 17 | 513.25 ± 0.7% | 548.73 ± 0.2% | 811.26 ± 0.3% | 128.46 ± 0.3% | 704.68 ± 10.8% | refused | refused | 514.16 ± 0.3% | 0.94 | 1.00 | 4.00 | 0.73 |
| other: fourteen octets before an x | 16 | 105.54 ± 0.4% | 150.87 ± 0.5% | 166.68 ± 0.4% | 15.02 ± 0.4% | 451.74 ± 1.8% | 445.52 ± 0.7% | 12402.23 ± 0.3% | 105.51 ± 0.4% | 0.70 | 1.00 | 7.02 | 0.23 |
| other: a Greek word | 8 | 501.95 ± 0.2% | 629.80 ± 0.5% | 1003.23 ± 0.1% | 58.91 ± 0.8% | 1378.84 ± 0.7% | 1956.56 ± 0.4% | refused | 501.51 ± 0.2% | 0.80 | 1.00 | 8.52 | 0.36 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17288.55 ± 1.2% | not timed | not timed | 16197.46 ± 1.4% | 2181.37 ± 19.1% | not timed | not timed | 17235.31 ± 0.9% | | 1.00 | 1.07 | 7.93 |
| 01-literal/sherlock-casei-en | 522 | 11710.50 ± 2.2% | not timed | not timed | 3588.88 ± 0.2% | 32.44 ± 0.3% | not timed | not timed | 11746.88 ± 1.7% | | 1.00 | 3.26 | 360.97 |
| 01-literal/sherlock-ru | 724 | 17969.02 ± 0.2% | not timed | not timed | 17254.17 ± 0.9% | 1507.43 ± 10.6% | not timed | not timed | 18001.35 ± 0.8% | | 1.00 | 1.04 | 11.92 |
| 01-literal/sherlock-casei-ru | 746 | 6131.01 ± 0.2% | not timed | not timed | 3332.26 ± 0.1% | 31.74 ± 1.0% | not timed | not timed | 6136.09 ± 0.4% | | 1.00 | 1.84 | 193.16 |
| 01-literal/sherlock-zh | 30 | 18403.38 ± 0.9% | not timed | not timed | 18696.88 ± 2.3% | 2776.19 ± 16.8% | not timed | not timed | 18421.34 ± 0.9% | | 1.00 | 0.98 | 6.63 |
| 02-literal-alternate/sherlock-en | 714 | 6091.79 ± 0.3% | not timed | not timed | 3930.58 ± 0.3% | 16.62 ± 0.1% | not timed | not timed | 6096.06 ± 0.3% | | 1.00 | 1.55 | 366.50 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1960.08 ± 1.3% | not timed | not timed | 697.09 ± 0.1% | 11.08 ± 4.2% | not timed | not timed | 1970.24 ± 1.8% | | 0.99 | 2.81 | 176.91 |
| 02-literal-alternate/sherlock-ru | 899 | 5509.64 ± 0.2% | not timed | not timed | 3256.83 ± 0.2% | 22.55 ± 0.2% | not timed | not timed | 5518.82 ± 0.3% | | 1.00 | 1.69 | 244.34 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2045.17 ± 0.6% | not timed | not timed | 1234.74 ± 0.1% | 9.14 ± 0.2% | not timed | not timed | 2047.38 ± 0.6% | | 1.00 | 1.66 | 223.84 |
| 02-literal-alternate/sherlock-zh | 207 | 7324.33 ± 0.2% | not timed | not timed | 4159.80 ± 0.1% | 31.43 ± 0.1% | not timed | not timed | 7324.56 ± 0.3% | | 1.00 | 1.76 | 233.02 |
| 03-date/ascii | 111817 | 132.45 ± 0.7% | not timed | not timed | 96.17 ± 0.9% | 0.20 ± 3.1% | not timed | not timed | 133.24 ± 1.2% | | 0.99 | 1.38 | 653.14 |
| 04-ruff-noqa/real | 84 | 448.31 ± 0.1% | not timed | not timed | 475.81 ± 0.3% | 19.72 ± 1.4% | not timed | not timed | 448.91 ± 0.1% | | 1.00 | 0.94 | 22.74 |
| 04-ruff-noqa/tweaked | 44 | 841.09 ± 0.1% | not timed | not timed | 471.01 ± 0.2% | 364.33 ± 0.8% | not timed | not timed | 840.81 ± 0.1% | | 1.00 | 1.79 | 2.31 |
| 05-lexer-veryl/single | 124800 | 5.90 ± 0.3% | not timed | not timed | 5.36 ± 0.1% | 0.20 ± 3.0% | not timed | not timed | 5.90 ± 5.0% | | 1.00 | 1.10 | 29.59 |
| 06-cloud-flare-redos/original | 107 | 445.75 ± 0.7% | not timed | not timed | 216.78 ± 0.1% | 24.81 ± 0.2% | not timed | not timed | 445.54 ± 0.2% | | 1.00 | 2.06 | 17.97 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.70 ± 0.2% | not timed | not timed | 227.62 ± 0.2% | 26.69 ± 0.4% | not timed | not timed | 447.33 ± 0.1% | | 1.00 | 1.96 | 16.70 |
| 06-cloud-flare-redos/simplified-long | 10000 | 626.56 ± 0.1% | not timed | not timed | 256.15 ± 0.2% | 28.84 ± 0.2% | not timed | not timed | 626.68 ± 0.0% | | 1.00 | 2.45 | 21.72 |
| 07-unicode-character-data/parse-line | 558784 | 240.80 ± 2.2% | not timed | not timed | 186.08 ± 0.2% | 41.94 ± 14.8% | not timed | not timed | 241.23 ± 2.5% | | 1.00 | 1.29 | 5.74 |
| 08-words/all-english | 56691 | 125.02 ± 0.7% | not timed | not timed | 83.35 ± 0.4% | 12.06 ± 4.1% | not timed | not timed | 125.64 ± 0.9% | | 1.00 | 1.50 | 10.37 |
| 08-words/long-english | 839 | 628.85 ± 0.6% | not timed | not timed | 594.32 ± 0.2% | 32.32 ± 0.3% | not timed | not timed | 628.30 ± 0.6% | | 1.00 | 1.06 | 19.45 |
| 09-aws-keys/full | 0 | 1002.83 ± 0.1% | not timed | not timed | 505.52 ± 0.1% | 64.44 ± 0.3% | not timed | not timed | 1003.20 ± 0.1% | | 1.00 | 1.98 | 15.56 |
| 09-aws-keys/quick | 0 | 965.19 ± 0.2% | not timed | not timed | 986.56 ± 2.1% | 418.92 ± 0.5% | not timed | not timed | 966.19 ± 0.2% | | 1.00 | 0.98 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 589.13 ± 2.2% | not timed | not timed | 516.01 ± 0.5% | 19.41 ± 0.7% | not timed | not timed | 578.16 ± 2.8% | | 1.02 | 1.14 | 30.34 |
| 10-bounded-repeat/letters-ru | 3475 | 505.46 ± 1.2% | not timed | not timed | 477.80 ± 0.3% | 22.07 ± 16.1% | not timed | not timed | 506.20 ± 1.2% | | 1.00 | 1.06 | 22.90 |
| 10-bounded-repeat/context | 53 | 106.46 ± 2.1% | not timed | not timed | 66.09 ± 0.4% | 19.72 ± 0.1% | not timed | not timed | 105.80 ± 2.5% | | 1.01 | 1.61 | 5.40 |
| 10-bounded-repeat/capitals | 11 | 636.24 ± 8.4% | not timed | not timed | 618.57 ± 0.2% | 36.51 ± 0.2% | not timed | not timed | 637.28 ± 8.8% | | 1.00 | 1.03 | 17.43 |
| 11-unstructured-to-json/extract | 600 | 91.79 ± 0.7% | not timed | not timed | 78.44 ± 0.1% | 49.01 ± 1.4% | not timed | not timed | 91.75 ± 0.6% | | 1.00 | 1.17 | 1.87 |
| 12-dictionary/single | 1 | 559.90 ± 1.4% | not timed | not timed | 555.97 ± 0.3% | 0.40 ± 0.2% | not timed | not timed | 561.43 ± 2.1% | | 1.00 | 1.01 | 1396.07 |
| 14-quadratic/1x | 100 | 22.02 ± 1.7% | not timed | not timed | 10.03 ± 0.4% | 0.96 ± 3.2% | not timed | not timed | 22.02 ± 2.9% | | 1.00 | 2.19 | 22.84 |
| 14-quadratic/2x | 200 | 19.81 ± 0.8% | not timed | not timed | 5.54 ± 0.2% | 0.53 ± 2.0% | not timed | not timed | 19.89 ± 0.7% | | 1.00 | 3.58 | 37.55 |
| 14-quadratic/10x | 1000 | 12.39 ± 0.6% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.7% | not timed | not timed | 12.43 ± 0.6% | | 1.00 | 10.21 | 107.40 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.08 ± 1.8% | not timed | not timed | 0.34 ± 0.3% | 0.54 ± 3.8% | not timed | not timed | 1.08 ± 0.8% | | 1.00 | 3.13 | 2.02 |
| 04-ruff-noqa/compile-real | 1 | 117.72 ± 1.8% | not timed | not timed | 13.94 ± 0.3% | 137.03 ± 3.0% | not timed | not timed | 117.88 ± 0.4% | | 1.00 | 8.45 | 0.86 |
| 05-lexer-veryl/compile-single | 1 | 14.57 ± 1.3% | not timed | not timed | 2.53 ± 0.7% | 6.41 ± 1.3% | not timed | not timed | 14.75 ± 2.0% | | 0.99 | 5.76 | 2.27 |
| 07-unicode-character-data/compile | 1 | 117.90 ± 0.9% | not timed | not timed | 26.23 ± 0.1% | 35.93 ± 2.7% | not timed | not timed | 118.07 ± 1.2% | | 1.00 | 4.50 | 3.28 |
| 09-aws-keys/compile-full | 1 | 55.63 ± 0.8% | not timed | not timed | 8.38 ± 0.6% | 23.04 ± 1.3% | not timed | not timed | 55.91 ± 0.4% | | 1.00 | 6.64 | 2.42 |
| 09-aws-keys/compile-quick | 1 | 196.06 ± 1.1% | not timed | not timed | 48.08 ± 0.3% | 131.30 ± 1.9% | not timed | not timed | 196.34 ± 1.2% | | 1.00 | 4.08 | 1.49 |
| 10-bounded-repeat/compile-context | 1 | 65.47 ± 1.1% | not timed | not timed | 11.20 ± 0.3% | 15.72 ± 5.4% | not timed | not timed | 65.49 ± 1.8% | | 1.00 | 5.84 | 4.16 |
| 10-bounded-repeat/compile-capitals | 1 | 81.78 ± 2.8% | not timed | not timed | 8.15 ± 0.2% | 23.62 ± 4.0% | not timed | not timed | 81.77 ± 0.8% | | 1.00 | 10.03 | 3.46 |
| 11-unstructured-to-json/compile | 1 | 183.53 ± 1.7% | not timed | not timed | 40.40 ± 1.1% | 66.43 ± 2.3% | not timed | not timed | 183.94 ± 0.4% | | 1.00 | 4.54 | 2.76 |
| 12-dictionary/compile-single | 1 | 0.34 ± 0.9% | not timed | not timed | 0.07 ± 62.8% | 0.10 ± 15.7% | not timed | not timed | 0.34 ± 1.0% | | 1.00 | 5.10 | 3.52 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.74 ± 5.2% | not timed | not timed | 6.66 ± 0.0% | 0.54 ± 19.9% | not timed | not timed | 7.75 ± 2.7% | | 1.00 | 1.16 | 14.30 |
| dictionary/search/english-10 | 690 | 383.42 ± 16.1% | not timed | not timed | 166.70 ± 0.4% | 0.00 ± 1.0% | not timed | not timed | 385.59 ± 6.1% | | 0.99 | 2.30 | 135537.00 |
| dictionary/search/english-15 | 15 | 569.16 ± 1.4% | not timed | not timed | 552.88 ± 0.4% | 0.37 ± 0.3% | not timed | not timed | 571.04 ± 1.3% | | 1.00 | 1.03 | 1549.96 |
| folly/awyer-inn-busted | 1 | 21507.14 ± 0.1% | not timed | not timed | 141.59 ± 0.2% | 43.62 ± 0.2% | not timed | not timed | 21504.16 ± 0.2% | | 1.00 | 151.90 | 493.02 |
| folly/literal-never-match-rare | 0 | 21112.25 ± 0.3% | not timed | not timed | 19905.56 ± 0.1% | 40925.63 ± 0.3% | not timed | not timed | 21137.15 ± 0.1% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12795.01 ± 3.3% | not timed | not timed | 19849.90 ± 0.3% | 2201.91 ± 0.9% | not timed | not timed | 12817.55 ± 3.0% | | 1.00 | 0.64 | 5.81 |
| folly/literal-never-match-tricksy | 1 | 8959.98 ± 0.6% | not timed | not timed | 4410.47 ± 0.2% | 3032.57 ± 2.0% | not timed | not timed | 8977.30 ± 1.0% | | 1.00 | 2.03 | 2.95 |
| grep/every-line | 239963 | 1310.98 ± 0.6% | not timed | not timed | 952.29 ± 0.2% | 367.20 ± 16.6% | not timed | not timed | 1315.19 ± 0.4% | | 1.00 | 1.38 | 3.57 |
| grep/long-words-ascii | 5073 | 527.14 ± 0.4% | not timed | not timed | 468.10 ± 0.2% | 46.22 ± 6.2% | not timed | not timed | 526.94 ± 0.2% | | 1.00 | 1.13 | 11.41 |
| imported/leipzig/twain | 811 | 18930.37 ± 1.2% | not timed | not timed | 19509.90 ± 1.0% | 12000.39 ± 10.1% | not timed | not timed | 18985.20 ± 0.5% | | 1.00 | 0.97 | 1.58 |
| imported/leipzig/twain-insensitive | 965 | 9602.29 ± 2.3% | not timed | not timed | 4247.94 ± 0.3% | 37.59 ± 0.4% | not timed | not timed | 9747.72 ± 2.2% | | 0.99 | 2.26 | 255.47 |
| imported/leipzig/shing | 1540 | 14331.62 ± 3.6% | not timed | not timed | 13492.34 ± 0.4% | 33.54 ± 0.1% | not timed | not timed | 14771.20 ± 4.1% | | 0.97 | 1.06 | 427.36 |
| imported/leipzig/huck-saw | 262 | 8202.34 ± 3.2% | not timed | not timed | 5596.39 ± 0.2% | 31.70 ± 0.1% | not timed | not timed | 8430.64 ± 3.2% | | 0.97 | 1.47 | 258.73 |
| imported/leipzig/word-ending-nn | 262 | 606.65 ± 0.3% | not timed | not timed | 615.40 ± 0.1% | 24.54 ± 0.3% | not timed | not timed | 605.15 ± 0.7% | | 1.00 | 0.99 | 24.72 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10153.09 ± 3.6% | not timed | not timed | 4490.24 ± 1.8% | 11.49 ± 1.1% | not timed | not timed | 10222.76 ± 3.9% | | 0.99 | 2.26 | 883.58 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7769.32 ± 2.6% | not timed | not timed | 5487.03 ± 0.2% | 16.88 ± 0.1% | not timed | not timed | 7893.90 ± 2.5% | | 0.98 | 1.42 | 460.32 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4166.60 ± 1.2% | not timed | not timed | 416.79 ± 0.6% | 11.07 ± 0.1% | not timed | not timed | 4160.92 ± 2.1% | | 1.00 | 10.00 | 376.42 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7311.50 ± 2.8% | not timed | not timed | 615.08 ± 0.1% | 11.00 ± 0.1% | not timed | not timed | 7427.53 ± 3.8% | | 0.98 | 11.89 | 664.78 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7082.38 ± 4.3% | not timed | not timed | 615.77 ± 0.2% | 9.75 ± 0.1% | not timed | not timed | 7252.10 ± 4.0% | | 0.98 | 11.50 | 726.66 |
| imported/leipzig/tom-river | 2 | 6519.87 ± 2.6% | not timed | not timed | 5147.98 ± 0.2% | 30.93 ± 0.1% | not timed | not timed | 6606.56 ± 2.4% | | 0.99 | 1.27 | 210.81 |
| imported/leipzig/ing | 78424 | 602.53 ± 1.1% | not timed | not timed | 570.34 ± 0.1% | 28.26 ± 4.3% | not timed | not timed | 602.41 ± 0.9% | | 1.00 | 1.06 | 21.32 |
| imported/leipzig/ing-whitespace | 55248 | 1891.37 ± 1.3% | not timed | not timed | 2081.82 ± 0.4% | 20.58 ± 2.8% | not timed | not timed | 1894.70 ± 1.3% | | 1.00 | 0.91 | 91.90 |
| imported/leipzig/awyer-inn | 209 | 6367.31 ± 1.1% | not timed | not timed | 4278.28 ± 0.2% | 22.49 ± 0.1% | not timed | not timed | 6438.05 ± 1.4% | | 0.99 | 1.49 | 283.17 |
| imported/leipzig/quotes-bounded | 8886 | 2384.40 ± 0.9% | not timed | not timed | 3013.76 ± 0.9% | 38.25 ± 0.3% | not timed | not timed | 2385.88 ± 1.8% | | 1.00 | 0.79 | 62.33 |
| imported/leipzig/non-ascii-alternate | 2 | 12755.96 ± 2.4% | not timed | not timed | 5671.00 ± 0.2% | 50.62 ± 0.2% | not timed | not timed | 13046.38 ± 2.4% | | 0.98 | 2.25 | 251.99 |
| imported/leipzig/math-symbols | 69 | 2108.71 ± 0.3% | not timed | not timed | 613.48 ± 0.2% | 36.41 ± 0.1% | not timed | not timed | 2111.23 ± 0.3% | | 1.00 | 3.44 | 57.92 |
| imported/leipzig/bounded-strings-ending-z | 0 | 585.43 ± 0.2% | not timed | not timed | 618.21 ± 0.0% | 22.47 ± 0.1% | not timed | not timed | 591.22 ± 0.2% | | 0.99 | 0.95 | 26.05 |
| imported/lh3lh3-reb/uri | 17549 | 896.27 ± 0.3% | not timed | not timed | 1063.60 ± 0.3% | 28.33 ± 2.5% | not timed | not timed | 896.77 ± 0.2% | | 1.00 | 0.84 | 31.63 |
| imported/lh3lh3-reb/email | 15057 | 1322.00 ± 0.4% | not timed | not timed | 1154.73 ± 0.6% | 31.03 ± 2.4% | not timed | not timed | 1321.95 ± 0.2% | | 1.00 | 1.14 | 42.60 |
| imported/lh3lh3-reb/date | 668 | 1097.20 ± 0.2% | not timed | not timed | 1031.97 ± 0.4% | 49.94 ± 3.8% | not timed | not timed | 1096.60 ± 0.2% | | 1.00 | 1.06 | 21.97 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 656.53 ± 0.2% | not timed | not timed | 421.79 ± 0.2% | 15.75 ± 1.2% | not timed | not timed | 655.90 ± 0.1% | | 1.00 | 1.56 | 41.69 |
| imported/mariomka/email | 92 | 23578.87 ± 1.2% | not timed | not timed | 29685.79 ± 0.3% | 32.64 ± 0.1% | not timed | not timed | 23736.99 ± 1.3% | | 0.99 | 0.79 | 722.35 |
| imported/mariomka/uri | 5301 | 5595.34 ± 1.0% | not timed | not timed | 6094.58 ± 0.6% | 32.45 ± 0.3% | not timed | not timed | 5649.58 ± 0.7% | | 0.99 | 0.92 | 172.46 |
| imported/mariomka/ip | 5 | 2577.25 ± 2.7% | not timed | not timed | 2963.78 ± 0.1% | 21.00 ± 0.2% | not timed | not timed | 2580.94 ± 3.1% | | 1.00 | 0.87 | 122.71 |
| imported/rsc/no-exponential | 0 | 600.16 ± 0.2% | not timed | not timed | 319.74 ± 0.2% | 23.80 ± 0.1% | not timed | not timed | 600.15 ± 0.2% | | 1.00 | 1.88 | 25.22 |
| imported/rsc/literal | 1 | 2446.32 ± 1.0% | not timed | not timed | 1603.25 ± 5.3% | 181.99 ± 75.6% | not timed | not timed | 2445.40 ± 1.7% | | 1.00 | 1.53 | 13.44 |
| imported/rsc/not-literal | 2 | 882.10 ± 9.4% | not timed | not timed | 725.26 ± 0.1% | 46.47 ± 9.5% | not timed | not timed | 876.46 ± 2.3% | | 1.01 | 1.22 | 18.98 |
| imported/rsc/match-class | 1 | 1723.58 ± 2.7% | not timed | not timed | 1627.98 ± 0.5% | 58.97 ± 13.1% | not timed | not timed | 1719.27 ± 0.3% | | 1.00 | 1.06 | 29.23 |
| imported/rsc/match-class-in-range | 1 | 1711.06 ± 2.3% | not timed | not timed | 2221.14 ± 5.8% | 60.26 ± 6.6% | not timed | not timed | 1715.64 ± 0.2% | | 1.00 | 0.77 | 28.39 |
| imported/rsc/match-class-unicode | 1 | 562.09 ± 0.2% | not timed | not timed | 512.67 ± 0.1% | 72.45 ± 0.3% | not timed | not timed | 561.39 ± 0.3% | | 1.00 | 1.10 | 7.76 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1449.42 ± 0.1% | not timed | not timed | 942.90 ± 0.1% | 228.67 ± 0.6% | not timed | not timed | 1446.46 ± 0.2% | | 1.00 | 1.54 | 6.34 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21673.59 ± 0.2% | not timed | not timed | 14080.76 ± 0.2% | 3422.22 ± 0.6% | not timed | not timed | 21604.96 ± 0.1% | | 1.00 | 1.54 | 6.33 |
| imported/rsc/anchored-literal-short-match | 4 | 710.68 ± 6.1% | not timed | not timed | 489.51 ± 0.5% | 83.44 ± 9.8% | not timed | not timed | 716.70 ± 0.3% | | 0.99 | 1.45 | 8.52 |
| imported/rsc/anchored-literal-long-match | 4 | 10795.26 ± 1.5% | not timed | not timed | 7308.04 ± 0.1% | 1280.36 ± 8.3% | not timed | not timed | 10769.96 ± 1.7% | | 1.00 | 1.48 | 8.43 |
| imported/rsc/one-pass-short | 17 | 415.94 ± 1.6% | not timed | not timed | 217.39 ± 0.1% | 30.48 ± 11.5% | not timed | not timed | 421.65 ± 0.6% | | 0.99 | 1.91 | 13.65 |
| imported/rsc/one-pass-short-not | 17 | 275.44 ± 2.6% | not timed | not timed | 227.05 ± 0.2% | 29.66 ± 12.0% | not timed | not timed | 282.56 ± 0.1% | | 0.97 | 1.21 | 9.29 |
| imported/rsc/one-pass-long-prefix | 26 | 384.21 ± 2.1% | not timed | not timed | 285.52 ± 0.8% | 98.11 ± 13.4% | not timed | not timed | 385.08 ± 2.1% | | 1.00 | 1.35 | 3.92 |
| imported/rsc/one-pass-long-prefix-not | 26 | 386.39 ± 2.1% | not timed | not timed | 283.49 ± 0.3% | 65.72 ± 16.5% | not timed | not timed | 388.38 ± 2.4% | | 0.99 | 1.36 | 5.88 |
| imported/rsc/long-needle1 | 31 | 21907.92 ± 0.1% | not timed | not timed | 20121.39 ± 0.1% | 3.77 ± 0.1% | not timed | not timed | 21925.77 ± 0.2% | | 1.00 | 1.09 | 5817.46 |
| imported/rsc/long-needle2 | 31 | 22080.43 ± 0.1% | not timed | not timed | 216.52 ± 0.2% | 3.76 ± 0.2% | not timed | not timed | 22081.33 ± 0.1% | | 1.00 | 101.98 | 5869.80 |
| imported/rsc/easy0-32 | 26 | 1398.56 ± 2.3% | not timed | not timed | 1599.15 ± 3.5% | 147.95 ± 17.9% | not timed | not timed | 1400.28 ± 0.7% | | 1.00 | 0.87 | 9.45 |
| imported/rsc/easy0-1k | 26 | 12935.45 ± 0.3% | not timed | not timed | 12630.81 ± 1.0% | 2282.91 ± 15.1% | not timed | not timed | 12896.09 ± 1.9% | | 1.00 | 1.02 | 5.67 |
| imported/rsc/easy0-32k | 26 | 22666.03 ± 0.2% | not timed | not timed | 20313.74 ± 0.1% | 18827.08 ± 18.3% | not timed | not timed | 22675.33 ± 7.1% | | 1.00 | 1.12 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21144.39 ± 1.8% | not timed | not timed | 19558.10 ± 2.4% | 35420.33 ± 3.7% | not timed | not timed | 21077.24 ± 2.3% | | 1.00 | 1.08 | 0.60 |
| imported/rsc/easy1-32 | 19 | 816.38 ± 2.0% | not timed | not timed | 644.76 ± 0.3% | 138.31 ± 19.2% | not timed | not timed | 809.50 ± 8.4% | | 1.01 | 1.27 | 5.90 |
| imported/rsc/easy1-1k | 19 | 16691.14 ± 2.8% | not timed | not timed | 13183.77 ± 0.7% | 2456.14 ± 19.3% | not timed | not timed | 16584.05 ± 0.2% | | 1.01 | 1.27 | 6.80 |
| imported/rsc/easy1-32k | 19 | 524558.02 ± 0.1% | not timed | not timed | 410564.99 ± 0.1% | 20513.20 ± 0.2% | not timed | not timed | 520509.67 ± 0.4% | | 1.01 | 1.28 | 25.57 |
| imported/rsc/easy1-1mb | 19 | 16771387.21 ± 0.1% | not timed | not timed | 13064630.07 ± 0.3% | 37984.90 ± 4.7% | not timed | not timed | 16630694.27 ± 0.1% | | 1.01 | 1.28 | 441.53 |
| imported/rsc/medium-32 | 27 | 779.31 ± 0.4% | not timed | not timed | 640.76 ± 0.5% | 70.32 ± 15.3% | not timed | not timed | 779.52 ± 0.5% | | 1.00 | 1.22 | 11.08 |
| imported/rsc/medium-1k | 27 | 13965.90 ± 0.7% | not timed | not timed | 11470.98 ± 0.2% | 72.29 ± 0.2% | not timed | not timed | 13931.53 ± 0.5% | | 1.00 | 1.22 | 193.19 |
| imported/rsc/medium-32k | 27 | 432895.72 ± 0.2% | not timed | not timed | 357062.17 ± 0.1% | 48.44 ± 0.2% | not timed | not timed | 433888.96 ± 0.6% | | 1.00 | 1.21 | 8937.40 |
| imported/rsc/medium-1mb | 27 | 13950125.51 ± 0.2% | not timed | not timed | 11324522.10 ± 0.1% | 48.27 ± 0.3% | not timed | not timed | 13872938.68 ± 0.4% | | 1.01 | 1.23 | 289002.78 |
| imported/rsc/hard-32 | 58 | 425.64 ± 0.3% | not timed | not timed | 369.19 ± 0.2% | 49.65 ± 2.0% | not timed | not timed | 419.24 ± 7.2% | | 1.02 | 1.15 | 8.57 |
| imported/rsc/hard-1k | 27 | 13648.23 ± 0.1% | not timed | not timed | 11642.10 ± 0.6% | 40.64 ± 0.1% | not timed | not timed | 13226.54 ± 0.2% | | 1.03 | 1.17 | 335.85 |
| imported/rsc/hard-32k | 27 | 426165.59 ± 1.5% | not timed | not timed | 361916.26 ± 0.4% | 29.40 ± 0.3% | not timed | not timed | 422352.38 ± 0.7% | | 1.01 | 1.18 | 14495.80 |
| imported/rsc/hard-1mb | 51 | 8484154.17 ± 0.3% | not timed | not timed | 7270696.25 ± 0.3% | 29.43 ± 0.1% | not timed | not timed | 8426258.77 ± 0.2% | | 1.01 | 1.17 | 288326.99 |
| imported/rsc/reallyhard0-32 | 58 | 269.72 ± 0.2% | not timed | not timed | 224.22 ± 0.1% | 49.68 ± 7.9% | not timed | not timed | 268.45 ± 3.1% | | 1.00 | 1.20 | 5.43 |
| imported/rsc/reallyhard0-1k | 27 | 592.23 ± 0.3% | not timed | not timed | 585.16 ± 0.4% | 40.81 ± 0.2% | not timed | not timed | 592.68 ± 0.1% | | 1.00 | 1.01 | 14.51 |
| imported/rsc/reallyhard0-32k | 27 | 611.36 ± 0.2% | not timed | not timed | 612.88 ± 0.1% | 29.46 ± 0.2% | not timed | not timed | 610.03 ± 0.3% | | 1.00 | 1.00 | 20.75 |
| imported/rsc/reallyhard0-1mb | 51 | 592.03 ± 1.0% | not timed | not timed | 612.69 ± 0.2% | 29.47 ± 0.1% | not timed | not timed | 572.59 ± 0.5% | | 1.03 | 0.97 | 20.09 |
| imported/rsc/reallyreallyhard0-32 | 47 | 294.84 ± 2.3% | not timed | not timed | 196.98 ± 0.2% | 60.34 ± 15.0% | not timed | not timed | 294.61 ± 3.9% | | 1.00 | 1.50 | 4.89 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6898.62 ± 0.1% | not timed | not timed | 5933.20 ± 0.2% | 34.44 ± 1.7% | not timed | not timed | 6897.84 ± 0.1% | | 1.00 | 1.16 | 200.33 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21773.14 ± 0.3% | not timed | not timed | 19131.18 ± 0.1% | 24.87 ± 1.5% | not timed | not timed | 21777.37 ± 0.1% | | 1.00 | 1.14 | 875.31 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21575.78 ± 2.1% | not timed | not timed | 19828.19 ± 0.7% | 24.66 ± 3.2% | not timed | not timed | 21657.25 ± 1.2% | | 1.00 | 1.09 | 874.80 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 288.87 ± 1.9% | not timed | not timed | 213.74 ± 0.2% | 61.03 ± 13.9% | not timed | not timed | 288.10 ± 3.6% | | 1.00 | 1.35 | 4.73 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5865.58 ± 0.1% | not timed | not timed | 6237.72 ± 0.2% | 34.25 ± 1.8% | not timed | not timed | 5866.67 ± 0.2% | | 1.00 | 0.94 | 171.25 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 20877.13 ± 0.2% | not timed | not timed | 19414.40 ± 0.2% | 24.78 ± 1.2% | not timed | not timed | 21058.66 ± 0.0% | | 0.99 | 1.08 | 842.49 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21446.83 ± 2.4% | not timed | not timed | 19685.37 ± 0.8% | 24.74 ± 1.0% | not timed | not timed | 21379.25 ± 1.8% | | 1.00 | 1.09 | 867.06 |
| imported/sherlock/name-sherlock | 776 | 19397.33 ± 2.0% | not timed | not timed | 18468.97 ± 0.7% | 8738.94 ± 21.6% | not timed | not timed | 19386.25 ± 1.5% | | 1.00 | 1.05 | 2.22 |
| imported/sherlock/name-holmes | 2766 | 14044.16 ± 4.5% | not timed | not timed | 15539.98 ± 0.4% | 3223.65 ± 9.7% | not timed | not timed | 14688.37 ± 4.7% | | 0.96 | 0.90 | 4.36 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19416.54 ± 1.8% | not timed | not timed | 18422.91 ± 0.7% | 7914.76 ± 33.5% | not timed | not timed | 19439.71 ± 2.2% | | 1.00 | 1.05 | 2.45 |
| imported/sherlock/name-sherlock-casei | 816 | 15292.57 ± 0.6% | not timed | not timed | 4005.39 ± 0.2% | 32.35 ± 0.9% | not timed | not timed | 15308.44 ± 0.6% | | 1.00 | 3.82 | 472.70 |
| imported/sherlock/name-holmes-casei | 2802 | 9155.99 ± 5.4% | not timed | not timed | 3307.60 ± 0.3% | 37.18 ± 1.6% | not timed | not timed | 9203.13 ± 2.3% | | 0.99 | 2.77 | 246.29 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12193.91 ± 0.5% | not timed | not timed | 3935.11 ± 0.3% | 32.43 ± 0.1% | not timed | not timed | 12182.64 ± 0.5% | | 1.00 | 3.10 | 375.99 |
| imported/sherlock/name-whitespace | 1461 | 14951.78 ± 5.6% | not timed | not timed | 14333.85 ± 0.8% | 7199.92 ± 34.7% | not timed | not timed | 15008.47 ± 0.5% | | 1.00 | 1.04 | 2.08 |
| imported/sherlock/name-alt1 | 1142 | 11559.35 ± 2.6% | not timed | not timed | 16020.12 ± 0.4% | 4101.68 ± 14.6% | not timed | not timed | 11543.76 ± 0.9% | | 1.00 | 0.72 | 2.82 |
| imported/sherlock/name-alt2 | 3542 | 8801.99 ± 0.3% | not timed | not timed | 3824.48 ± 0.2% | 31.24 ± 0.2% | not timed | not timed | 8797.99 ± 0.4% | | 1.00 | 2.30 | 281.79 |
| imported/sherlock/name-alt3 | 4507 | 5506.70 ± 0.5% | not timed | not timed | 3606.24 ± 0.3% | 9.49 ± 0.4% | not timed | not timed | 5508.03 ± 0.8% | | 1.00 | 1.53 | 580.20 |
| imported/sherlock/name-alt3-casei | 4593 | 1507.16 ± 2.0% | not timed | not timed | 285.05 ± 0.2% | 6.45 ± 0.1% | not timed | not timed | 1516.73 ± 0.5% | | 0.99 | 5.29 | 233.63 |
| imported/sherlock/name-alt4 | 3686 | 6299.85 ± 0.2% | not timed | not timed | 3759.53 ± 0.1% | 31.21 ± 0.1% | not timed | not timed | 6292.16 ± 0.2% | | 1.00 | 1.68 | 201.83 |
| imported/sherlock/name-alt4-casei | 4254 | 2754.37 ± 2.2% | not timed | not timed | 2576.24 ± 0.3% | 19.81 ± 0.3% | not timed | not timed | 2764.53 ± 1.1% | | 1.00 | 1.07 | 139.05 |
| imported/sherlock/name-alt5 | 4028 | 6322.89 ± 0.4% | not timed | not timed | 3740.27 ± 0.1% | 21.73 ± 0.2% | not timed | not timed | 6316.88 ± 0.2% | | 1.00 | 1.69 | 290.99 |
| imported/sherlock/name-alt5-casei | 4104 | 3361.75 ± 1.6% | not timed | not timed | 2226.54 ± 0.2% | 14.33 ± 0.1% | not timed | not timed | 3367.06 ± 0.6% | | 1.00 | 1.51 | 234.57 |
| imported/sherlock/no-match-uncommon | 0 | 21372.34 ± 0.2% | not timed | not timed | 19411.76 ± 0.9% | 35106.19 ± 0.6% | not timed | not timed | 21385.64 ± 0.6% | | 1.00 | 1.10 | 0.61 |
| imported/sherlock/no-match-common | 0 | 19328.17 ± 0.5% | not timed | not timed | 19366.00 ± 0.8% | 1281.40 ± 0.4% | not timed | not timed | 19329.00 ± 0.5% | | 1.00 | 1.00 | 15.08 |
| imported/sherlock/no-match-really-common | 0 | 15165.98 ± 0.7% | not timed | not timed | 18574.08 ± 0.7% | 1279.91 ± 1.3% | not timed | not timed | 15181.60 ± 0.6% | | 1.00 | 0.82 | 11.85 |
| imported/sherlock/the-lower | 21654 | 2211.70 ± 1.7% | not timed | not timed | 2331.42 ± 0.6% | 237.37 ± 18.8% | not timed | not timed | 2226.98 ± 1.1% | | 0.99 | 0.95 | 9.32 |
| imported/sherlock/the-upper | 2223 | 12071.48 ± 2.1% | not timed | not timed | 13508.61 ± 0.9% | 2719.84 ± 1.1% | not timed | not timed | 12195.69 ± 2.0% | | 0.99 | 0.89 | 4.44 |
| imported/sherlock/the-casei | 23961 | 1929.16 ± 1.4% | not timed | not timed | 1320.18 ± 0.6% | 34.52 ± 30.5% | not timed | not timed | 1931.20 ± 0.3% | | 1.00 | 1.46 | 55.88 |
| imported/sherlock/everything-greedy | 581881 | 279.14 ± 0.3% | not timed | not timed | 165.95 ± 0.4% | 28.79 ± 21.8% | not timed | not timed | 278.85 ± 0.8% | | 1.00 | 1.68 | 9.70 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.11 ± 0.2% | not timed | not timed | 212.07 ± 0.8% | 31.85 ± 0.1% | not timed | not timed | 491.85 ± 0.2% | | 1.00 | 2.32 | 15.42 |
| imported/sherlock/letters | 447175 | 60.96 ± 0.9% | not timed | not timed | 32.98 ± 0.2% | 6.55 ± 17.1% | not timed | not timed | 61.04 ± 0.3% | | 1.00 | 1.85 | 9.30 |
| imported/sherlock/letters-upper | 14180 | 452.41 ± 1.3% | not timed | not timed | 371.18 ± 0.1% | 29.38 ± 20.4% | not timed | not timed | 452.07 ± 0.3% | | 1.00 | 1.22 | 15.40 |
| imported/sherlock/letters-lower | 432995 | 61.98 ± 0.9% | not timed | not timed | 33.71 ± 0.1% | 5.32 ± 34.7% | not timed | not timed | 62.17 ± 0.9% | | 1.00 | 1.84 | 11.64 |
| imported/sherlock/words | 447639 | 111.20 ± 1.7% | not timed | not timed | 82.73 ± 0.3% | 14.00 ± 32.7% | not timed | not timed | 111.54 ± 0.6% | | 1.00 | 1.34 | 7.94 |
| imported/sherlock/before-holmes | 4073 | 10084.04 ± 0.8% | not timed | not timed | 8419.80 ± 0.3% | 23.72 ± 1.4% | not timed | not timed | 10077.80 ± 0.3% | | 1.00 | 1.20 | 425.12 |
| imported/sherlock/before-after-holmes | 2593 | 9655.48 ± 0.9% | not timed | not timed | 9535.69 ± 0.6% | 23.89 ± 1.0% | not timed | not timed | 9652.36 ± 1.0% | | 1.00 | 1.01 | 404.23 |
| imported/sherlock/holmes-cochar-watson | 150 | 5212.94 ± 0.4% | not timed | not timed | 3421.06 ± 0.2% | 30.93 ± 0.1% | not timed | not timed | 5213.96 ± 0.3% | | 1.00 | 1.52 | 168.56 |
| imported/sherlock/holmes-coword-watson | 14309 | 1243.54 ± 2.5% | not timed | not timed | 1125.32 ± 0.2% | 6.79 ± 0.3% | not timed | not timed | 1243.16 ± 3.3% | | 1.00 | 1.11 | 183.12 |
| imported/sherlock/quotes | 14437 | 1488.59 ± 0.4% | not timed | not timed | 1755.17 ± 1.0% | 34.99 ± 0.2% | not timed | not timed | 1492.09 ± 0.3% | | 1.00 | 0.85 | 42.54 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 16954.63 ± 0.6% | not timed | not timed | 15831.93 ± 0.4% | 36.80 ± 0.1% | not timed | not timed | 17006.37 ± 0.3% | | 1.00 | 1.07 | 460.71 |
| imported/sherlock/word-ending-n | 35297 | 479.90 ± 0.4% | not timed | not timed | 410.19 ± 0.1% | 23.39 ± 19.1% | not timed | not timed | 480.88 ± 1.0% | | 1.00 | 1.17 | 20.52 |
| imported/sherlock/repeated-class-negation | 2130 | 12347.63 ± 0.6% | not timed | not timed | 10960.53 ± 0.5% | 11.56 ± 0.3% | not timed | not timed | 12334.05 ± 0.3% | | 1.00 | 1.13 | 1068.39 |
| imported/sherlock/ing-suffix | 20547 | 567.48 ± 0.5% | not timed | not timed | 517.76 ± 0.1% | 28.75 ± 0.1% | not timed | not timed | 567.91 ± 0.2% | | 1.00 | 1.10 | 19.74 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1632.97 ± 0.3% | not timed | not timed | 2099.00 ± 0.3% | 20.54 ± 0.1% | not timed | not timed | 1627.19 ± 0.3% | | 1.00 | 0.78 | 79.49 |
| opt/accelerate/whole-line | 239963 | 459.33 ± 0.5% | not timed | not timed | 371.04 ± 0.3% | 92.18 ± 14.6% | not timed | not timed | 458.81 ± 0.2% | | 1.00 | 1.24 | 4.98 |
| opt/accelerate/non-dna | 16745 | 421.15 ± 1.2% | not timed | not timed | 401.55 ± 0.3% | 29.61 ± 54.6% | not timed | not timed | 421.57 ± 0.4% | | 1.00 | 1.05 | 14.22 |
| opt/backtrack/words-english | 40536 | 133.71 ± 1.5% | not timed | not timed | 96.75 ± 0.1% | 19.84 ± 7.6% | not timed | not timed | 133.68 ± 6.0% | | 1.00 | 1.38 | 6.74 |
| opt/fixed-length/too-small-ascii | 0 | 1332.31 ± 0.9% | not timed | not timed | 698.42 ± 0.8% | 79.89 ± 0.4% | not timed | not timed | 1333.61 ± 0.8% | | 1.00 | 1.91 | 16.68 |
| opt/fixed-length/too-big-ascii | 0 | 10356.52 ± 1.6% | not timed | not timed | 5861.26 ± 1.5% | 126.56 ± 1.8% | not timed | not timed | 10235.99 ± 1.7% | | 1.01 | 1.77 | 81.83 |
| opt/fixed-length/go33484-1 | 0 | 1993516.08 ± 2.4% | not timed | not timed | 1093525.91 ± 0.9% | 61861.78 ± 0.6% | not timed | not timed | 1965698.54 ± 2.7% | | 1.01 | 1.82 | 32.23 |
| opt/fixed-length/go33484-2 | 0 | 1960090.25 ± 1.8% | not timed | not timed | 1096734.56 ± 0.2% | 32392.24 ± 3.0% | not timed | not timed | 1997709.34 ± 2.4% | | 0.98 | 1.79 | 60.51 |
| opt/fixed-length/go33484-3 | 0 | 200154.13 ± 1.8% | not timed | not timed | 109450.17 ± 0.3% | 756.45 ± 0.2% | not timed | not timed | 200011.35 ± 2.3% | | 1.00 | 1.83 | 264.60 |
| opt/literal-alt/one-pattern | 1 | 561.52 ± 1.8% | not timed | not timed | 544.16 ± 0.3% | 0.40 ± 0.2% | not timed | not timed | 560.74 ± 2.1% | | 1.00 | 1.03 | 1413.57 |
| opt/onepass/fn-predicate | 916 | 375.31 ± 0.7% | not timed | not timed | 341.00 ± 0.1% | 201.74 ± 13.3% | not timed | not timed | 377.26 ± 0.2% | | 0.99 | 1.10 | 1.86 |
| opt/onepass/first-three-words-english | 35128 | 182.75 ± 3.0% | not timed | not timed | 204.24 ± 0.2% | 76.95 ± 11.2% | not timed | not timed | 185.15 ± 1.4% | | 0.99 | 0.89 | 2.37 |
| opt/prefilter/literal-english | 1 | 19585.43 ± 0.5% | not timed | not timed | 19824.18 ± 0.3% | 17391.93 ± 0.5% | not timed | not timed | 19631.05 ± 0.4% | | 1.00 | 0.99 | 1.13 |
| opt/prefilter/literal-casei-english | 1 | 13537.49 ± 0.1% | not timed | not timed | 4317.44 ± 0.3% | 32.55 ± 0.2% | not timed | not timed | 13538.53 ± 0.4% | | 1.00 | 3.14 | 415.87 |
| opt/prefilter/literal-russian | 1 | 21706.37 ± 0.6% | not timed | not timed | 20212.59 ± 0.3% | 3328.42 ± 0.2% | not timed | not timed | 21722.03 ± 0.2% | | 1.00 | 1.07 | 6.52 |
| opt/prefilter/literal-casei-russian | 1 | 8576.52 ± 0.6% | not timed | not timed | 3891.11 ± 0.2% | 31.63 ± 0.4% | not timed | not timed | 8554.96 ± 0.5% | | 1.00 | 2.20 | 271.16 |
| opt/prefilter/rust-functions | 948 | 6828.65 ± 0.3% | not timed | not timed | 9010.13 ± 0.4% | 1869.02 ± 0.5% | not timed | not timed | 6822.16 ± 0.3% | | 1.00 | 0.76 | 3.65 |
| opt/reverse-anchored/word-end | 1 | 29554672.03 ± 0.6% | not timed | not timed | 21500329.20 ± 0.3% | 50.23 ± 0.2% | not timed | not timed | 28924621.06 ± 0.7% | | 1.02 | 1.37 | 588433.61 |
| opt/reverse-inner/holmes | 2593 | 9632.40 ± 0.8% | not timed | not timed | 9538.26 ± 0.4% | 24.06 ± 0.9% | not timed | not timed | 9641.33 ± 0.6% | | 1.00 | 1.01 | 400.36 |
| opt/reverse-inner/email | 47 | 35726.15 ± 1.9% | not timed | not timed | 45010.38 ± 0.6% | 32.29 ± 0.5% | not timed | not timed | 36233.04 ± 2.1% | | 0.99 | 0.79 | 1106.53 |
| opt/reverse-inner/factored-prefix | 3542 | 606.48 ± 0.1% | not timed | not timed | 597.15 ± 0.4% | 12.53 ± 0.2% | not timed | not timed | 605.03 ± 0.3% | | 1.00 | 1.02 | 48.39 |
| opt/reverse-inner/no-quadratic-backward | 0 | 21186.29 ± 0.1% | not timed | not timed | 616.43 ± 0.1% | 75.10 ± 0.2% | not timed | not timed | 21189.49 ± 0.2% | | 1.00 | 34.37 | 282.13 |
| opt/reverse-inner/no-quadratic-forward | 0 | 683.99 ± 2.1% | not timed | not timed | 288.08 ± 0.2% | 24.88 ± 0.1% | not timed | not timed | 682.24 ± 1.6% | | 1.00 | 2.37 | 27.49 |
| opt/reverse-suffix/holmes | 4073 | 10101.60 ± 0.7% | not timed | not timed | 8476.75 ± 0.3% | 23.71 ± 2.0% | not timed | not timed | 10096.09 ± 0.3% | | 1.00 | 1.19 | 426.01 |
| opt/reverse-suffix/no-quadratic | 0 | 20796.67 ± 0.1% | not timed | not timed | 613.60 ± 0.2% | 74.86 ± 0.2% | not timed | not timed | 20808.46 ± 0.2% | | 1.00 | 33.89 | 277.81 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.54 ± 11.7% | not timed | not timed | 132.18 ± 0.1% | 13.28 ± 14.3% | not timed | not timed | 159.84 ± 3.0% | | 1.00 | 1.21 | 12.02 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 158.16 ± 1.7% | not timed | not timed | 129.95 ± 0.2% | 14.43 ± 16.1% | not timed | not timed | 160.31 ± 12.1% | | 0.99 | 1.22 | 10.96 |
| reported/i1095-word-repetition/unicode-search | 512 | 204.58 ± 22.5% | not timed | not timed | 0.56 ± 0.3% | 111.54 ± 7.7% | not timed | not timed | 206.82 ± 24.8% | | 0.99 | 363.84 | 1.83 |
| reported/i1095-word-repetition/ascii-search | 256 | 323.83 ± 0.3% | not timed | not timed | 288.27 ± 0.9% | 104.57 ± 0.2% | not timed | not timed | 323.81 ± 0.2% | | 1.00 | 1.12 | 3.10 |
| reported/i13-subset-regex/original-ascii | 4094 | 10163.52 ± 1.0% | not timed | not timed | 4530.09 ± 0.9% | 11.48 ± 0.1% | not timed | not timed | 10241.97 ± 1.7% | | 0.99 | 2.24 | 885.20 |
| reported/i13-subset-regex/original-unicode | 4094 | 10114.95 ± 1.3% | not timed | not timed | 253.09 ± 3.1% | 11.50 ± 0.2% | not timed | not timed | 9761.22 ± 3.1% | | 1.04 | 39.97 | 879.28 |
| reported/i13-subset-regex/big-ascii | 1955 | 9613.64 ± 2.9% | not timed | not timed | 68.06 ± 3.4% | 9.84 ± 0.2% | not timed | not timed | 9610.85 ± 3.0% | | 1.00 | 141.25 | 976.53 |
| reported/i13-subset-regex/big-unicode | 1955 | 9596.20 ± 2.9% | not timed | not timed | 12.27 ± 55.0% | 9.86 ± 0.2% | not timed | not timed | 9676.07 ± 2.4% | | 0.99 | 781.77 | 973.55 |
| reported/i13-subset-regex/huge-ascii | 55 | 9201.31 ± 3.4% | not timed | not timed | 10.93 ± 0.1% | 8.75 ± 0.2% | not timed | not timed | 9197.17 ± 3.3% | | 1.00 | 842.00 | 1051.50 |
| reported/i13-subset-regex/huge-unicode | 55 | 9120.72 ± 2.8% | not timed | not timed | 10.98 ± 0.3% | 8.77 ± 0.0% | not timed | not timed | 9222.17 ± 2.7% | | 0.99 | 830.36 | 1040.54 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.98 ± 0.1% | not timed | not timed | 11.03 ± 0.1% | 8.76 ± 1.2% | not timed | not timed | 5.97 ± 0.1% | | 1.00 | 0.54 | 0.68 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.95 ± 0.1% | not timed | not timed | 10.95 ± 0.4% | 8.70 ± 0.2% | not timed | not timed | 5.95 ± 0.1% | | 1.00 | 0.54 | 0.68 |
| reported/i787-keywords/ascii | 5674 | 490.85 ± 0.2% | not timed | not timed | 104.83 ± 0.3% | 6.66 ± 0.1% | not timed | not timed | 490.18 ± 0.3% | | 1.00 | 4.68 | 73.68 |
| reported/i787-keywords/opt-ascii | 5674 | 490.40 ± 0.3% | not timed | not timed | 277.55 ± 0.2% | 10.30 ± 0.1% | not timed | not timed | 490.30 ± 0.4% | | 1.00 | 1.77 | 47.62 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.6% | not timed | not timed | 4.92 ± 0.2% | 0.05 ± 0.3% | not timed | not timed | 7.16 ± 0.4% | | 1.00 | 1.46 | 145.79 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.75 ± 0.1% | 0.01 ± 0.1% | not timed | not timed | 3.44 ± 0.1% | | 1.00 | 1.25 | 270.08 |
| slow/quadratic-haystack-1x | 100 | 21.88 ± 6.0% | not timed | not timed | 10.03 ± 0.2% | 1.01 ± 14.6% | not timed | not timed | 21.97 ± 2.8% | | 1.00 | 2.18 | 21.56 |
| slow/quadratic-haystack-2x | 200 | 19.87 ± 0.5% | not timed | not timed | 5.56 ± 0.3% | 0.55 ± 1.4% | not timed | not timed | 19.88 ± 6.6% | | 1.00 | 3.58 | 36.41 |
| unicode/codepoints/any-one | 1112064 | 288.17 ± 1.2% | not timed | not timed | 175.92 ± 0.1% | 18.36 ± 3.9% | not timed | not timed | 290.08 ± 0.3% | | 0.99 | 1.64 | 15.70 |
| unicode/codepoints/any-all | 4382592 | 290.26 ± 0.3% | not timed | not timed | 246.64 ± 0.3% | 117.48 ± 0.3% | not timed | not timed | 289.53 ± 0.2% | | 1.00 | 1.18 | 2.47 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.72 ± 1.1% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.89 ± 0.6% | not timed | not timed | 616.60 ± 0.1% | 135.09 ± 1.1% | not timed | not timed | 604.41 ± 0.7% | | 1.00 | 0.98 | 4.47 |
| unicode/overlapping-words/ascii | 6156 | 46.06 ± 0.4% | not timed | not timed | 38.91 ± 0.1% | 3.93 ± 1.5% | not timed | not timed | 46.09 ± 0.2% | | 1.00 | 1.18 | 11.73 |
| unicode/overlapping-words/english | 6156 | 26.60 ± 3.3% | not timed | not timed | 6.15 ± 0.2% | 2.34 ± 0.5% | not timed | not timed | 26.34 ± 3.4% | | 1.01 | 4.33 | 11.37 |
| unicode/overlapping-words/russian | 5710 | 12.94 ± 6.7% | not timed | not timed | 5.36 ± 0.3% | 6.19 ± 9.9% | not timed | not timed | 12.86 ± 0.1% | | 1.01 | 2.42 | 2.09 |
| unicode/word/boundary-any-english | 450561 | 125.69 ± 4.9% | not timed | not timed | 82.71 ± 0.1% | 11.91 ± 16.4% | not timed | not timed | 126.32 ± 0.4% | | 0.99 | 1.52 | 10.56 |
| unicode/word/boundary-long-english | 3466 | 620.85 ± 0.5% | not timed | not timed | 605.30 ± 0.2% | 32.15 ± 0.5% | not timed | not timed | 619.28 ± 0.3% | | 1.00 | 1.03 | 19.31 |
| unicode/word/around-holmes-english | 27 | 18006.47 ± 0.3% | not timed | not timed | 19454.00 ± 0.3% | 22.11 ± 0.5% | not timed | not timed | 18014.78 ± 0.2% | | 1.00 | 0.93 | 814.33 |
| wild/bibleref/long | 874 | 578.27 ± 0.3% | not timed | not timed | 582.22 ± 0.1% | 6.79 ± 0.3% | not timed | not timed | 577.51 ± 0.3% | | 1.00 | 0.99 | 85.20 |
| wild/bibleref/short | 30 | 29.91 ± 1.2% | not timed | not timed | 32.32 ± 0.1% | 14.23 ± 11.1% | not timed | not timed | 30.10 ± 2.0% | | 0.99 | 0.93 | 2.10 |
| wild/bibleref/line | 874 | 400.85 ± 1.7% | not timed | not timed | 223.22 ± 0.2% | 9.26 ± 8.4% | not timed | not timed | 400.64 ± 0.2% | | 1.00 | 1.80 | 43.28 |
| wild/caddy/caddy | 6 | 422.26 ± 3.9% | not timed | not timed | 248.90 ± 0.1% | 68.48 ± 17.4% | not timed | not timed | 422.45 ± 0.2% | | 1.00 | 1.70 | 6.17 |
| wild/dot-star-capture/rust-src-tools | 6 | 1036.21 ± 0.3% | not timed | not timed | 344.25 ± 0.2% | 13.49 ± 0.1% | not timed | not timed | 1045.47 ± 1.1% | | 0.99 | 3.01 | 76.81 |
| wild/ruff/noqa | 84 | 447.42 ± 0.2% | not timed | not timed | 474.12 ± 0.1% | 19.66 ± 2.1% | not timed | not timed | 448.19 ± 3.2% | | 1.00 | 0.94 | 22.76 |
| wild/ruff/unnecessary-coding-comment | 16 | 977.13 ± 0.4% | not timed | not timed | 702.97 ± 0.1% | 135.88 ± 10.9% | not timed | not timed | 969.63 ± 0.5% | | 1.01 | 1.39 | 7.19 |
| wild/ruff/string-quote-prefix | 2972 | 1429.63 ± 0.7% | not timed | not timed | 491.44 ± 0.1% | 378.40 ± 30.4% | not timed | not timed | 1431.20 ± 0.8% | | 1.00 | 2.91 | 3.78 |
| wild/ruff/space-around-operator | 1224378 | 227.23 ± 1.9% | not timed | not timed | 189.51 ± 0.1% | 18.49 ± 1.6% | not timed | not timed | 227.43 ± 1.9% | | 1.00 | 1.20 | 12.29 |
| wild/ruff/shebang | 282 | 1017.91 ± 0.7% | not timed | not timed | 328.82 ± 0.1% | 111.88 ± 11.3% | not timed | not timed | 1019.83 ± 0.4% | | 1.00 | 3.10 | 9.10 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13673.90 ± 0.3% | not timed | not timed | 13850.43 ± 0.3% | 6911.56 ± 0.8% | not timed | not timed | 13677.04 ± 0.3% | | 1.00 | 0.99 | 1.98 |
| wild/rustsec-cargo-audit/original-windows | 462 | 13014.96 ± 0.4% | not timed | not timed | 13542.57 ± 0.4% | 6409.24 ± 0.4% | not timed | not timed | 13018.34 ± 0.4% | | 1.00 | 0.96 | 2.03 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12783.06 ± 0.7% | not timed | not timed | 13706.35 ± 0.4% | 6621.84 ± 1.3% | not timed | not timed | 12786.93 ± 0.2% | | 1.00 | 0.93 | 1.93 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9802.52 ± 0.1% | not timed | not timed | 13679.55 ± 0.4% | 6713.08 ± 0.4% | not timed | not timed | 9806.18 ± 0.2% | | 1.00 | 0.72 | 1.46 |
| wild/url/search | 234965 | 473.10 ± 0.4% | not timed | not timed | 65.86 ± 0.5% | 2.19 ± 0.6% | not timed | not timed | 475.37 ± 0.6% | | 1.00 | 7.18 | 215.77 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 1.7% | not timed | not timed | 0.01 ± 0.6% | 0.01 ± 17.7% | not timed | not timed | 0.03 ± 37.4% | | 0.99 | 3.01 | 3.50 |
| dictionary/compile/english-15 | 1 | 0.34 ± 2.4% | not timed | not timed | 0.07 ± 0.5% | 0.11 ± 24.8% | not timed | not timed | 0.34 ± 1.3% | | 0.99 | 4.85 | 3.19 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.24 ± 3.1% | not timed | not timed | 0.02 ± 1.3% | 35.76 ± 7.6% | not timed | not timed | 0.24 ± 15.2% | | 0.98 | 12.33 | 0.0066 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.43 ± 6.6% | not timed | not timed | 11.60 ± 0.2% | 62.20 ± 11.2% | not timed | not timed | 47.44 ± 19.7% | | 1.00 | 4.09 | 0.76 |
| reported/i787-keywords/compile | 1 | 36.16 ± 1.3% | not timed | not timed | 2.13 ± 0.6% | 16.46 ± 20.9% | not timed | not timed | 36.22 ± 3.7% | | 1.00 | 16.95 | 2.20 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 409.29 ± 5.1% | not timed | not timed | 115.87 ± 0.3% | 564.35 ± 19.6% | not timed | not timed | 413.96 ± 1.8% | | 0.99 | 3.53 | 0.73 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 48.32 ± 1.9% | not timed | not timed | 4.09 ± 0.4% | 43.81 ± 16.5% | not timed | not timed | 48.98 ± 2.5% | | 0.99 | 11.82 | 1.10 |
| unicode/compile/one-letter | 53 | 6.63 ± 3.1% | not timed | not timed | 4.53 ± 0.8% | 66.75 ± 6.2% | not timed | not timed | 6.70 ± 14.0% | | 0.99 | 1.46 | 0.0993 |
| unicode/compile/fifty-letters | 1 | 1.07 ± 18.7% | not timed | not timed | 0.10 ± 0.5% | 68.73 ± 10.6% | not timed | not timed | 1.08 ± 18.4% | | 0.99 | 10.77 | 0.0156 |
| unicode/compile/fifty-letters-ascii | 1 | 234.52 ± 13.1% | not timed | not timed | 53.05 ± 0.3% | 196.28 ± 13.9% | not timed | not timed | 238.30 ± 8.9% | | 0.98 | 4.42 | 1.19 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 369.75 ± 17.2% | not timed | not timed | 47.26 ± 0.5% | 666.97 ± 28.7% | not timed | not timed | 374.95 ± 2.0% | | 0.99 | 7.82 | 0.55 |
| unicode/compile/match-every-line-ascii | 4 | 667.05 ± 12.4% | not timed | not timed | 144.00 ± 0.3% | 689.01 ± 23.3% | not timed | not timed | 667.49 ± 4.0% | | 1.00 | 4.63 | 0.97 |
| unicode/compile/negated-class-matches-codepoint | 1 | 330.64 ± 3.9% | not timed | not timed | 51.49 ± 0.4% | 1232.59 ± 4.1% | not timed | not timed | 331.63 ± 3.3% | | 1.00 | 6.42 | 0.27 |
| wild/bibleref/compile | 3 | 5.81 ± 21.8% | not timed | not timed | 1.92 ± 0.9% | 31.91 ± 17.0% | not timed | not timed | 5.96 ± 4.2% | | 0.97 | 3.02 | 0.18 |
| wild/url/compile | 1 | 0.54 ± 14.5% | not timed | not timed | 0.15 ± 1.0% | 0.41 ± 25.2% | not timed | not timed | 0.54 ± 12.1% | | 0.99 | 3.70 | 1.30 |

