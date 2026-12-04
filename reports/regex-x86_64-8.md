# bench-regex

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | INTEL(R) XEON(R) PLATINUM 8573C |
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
| literal: a word | 217 | 25324.17 ± 1.4% | 9255.30 ± 0.4% | 27.15 ± 2.7% | 23134.72 ± 1.2% | 8851.32 ± 8.6% | 11.76 ± 0.2% | 88.75 ± 1.1% | 25414.62 ± 3.3% | 2.74 | 1.00 | 1.09 | 2.86 |
| literal: a word that is not there | 0 | 28942.43 ± 0.6% | 8392.80 ± 0.8% | 27.09 ± 1.4% | 25414.84 ± 1.1% | 28835.01 ± 3.0% | 11.44 ± 1.1% | 83.74 ± 0.4% | 28902.73 ± 0.6% | 3.45 | 1.00 | 1.14 | 1.00 |
| literal: one of four words | 661 | 10125.31 ± 3.4% | 1388.52 ± 0.3% | 15.60 ± 1.6% | 7543.51 ± 1.6% | 22.54 ± 0.5% | 3.44 ± 0.3% | 6.51 ± 3.5% | 10169.73 ± 4.0% | 7.29 | 1.00 | 1.34 | 449.27 |
| literal: a word in any case | 217 | 22281.49 ± 1.6% | 1487.05 ± 0.8% | 20.09 ± 1.2% | 7766.94 ± 0.3% | 43.09 ± 1.7% | refused | differs | 22288.03 ± 2.0% | 14.98 | 1.00 | 2.87 | 517.04 |
| literal: an href attribute | 33 | 20736.14 ± 2.0% | 503.91 ± 2.9% | 24.47 ± 3.0% | 20766.60 ± 2.0% | 1999.27 ± 0.8% | 8.43 ± 1.8% | 76.62 ± 1.6% | 21012.40 ± 3.7% | 41.15 | 0.99 | 1.00 | 10.37 |
| literal: a word, second text | 123 | 26558.10 ± 5.4% | 3811.31 ± 1.8% | 26.37 ± 1.9% | 23144.03 ± 4.4% | 6906.39 ± 5.9% | 15.25 ± 1.0% | 75.20 ± 0.8% | 26768.19 ± 1.7% | 6.97 | 0.99 | 1.15 | 3.85 |
| class: two capitalized words | 1331 | 859.72 ± 1.0% | 498.66 ± 0.9% | 25.57 ± 2.0% | 473.20 ± 1.0% | 37.68 ± 8.4% | 10.01 ± 0.4% | 63.98 ± 0.8% | 859.65 ± 6.7% | 1.72 | 1.00 | 1.82 | 22.82 |
| class: a word that ends in ing | 3399 | 472.61 ± 2.8% | 472.85 ± 1.7% | 17.64 ± 1.7% | 444.64 ± 0.3% | 27.00 ± 9.0% | 5.61 ± 3.2% | 17.02 ± 4.5% | 472.30 ± 1.2% | 1.00 | 1.00 | 1.06 | 17.50 |
| class: a word in capitals | 2332 | 1215.49 ± 0.9% | 501.82 ± 0.1% | 27.10 ± 1.1% | 465.53 ± 0.4% | 40.94 ± 9.8% | 12.00 ± 0.5% | 79.51 ± 0.7% | 1212.72 ± 0.8% | 2.42 | 1.00 | 2.61 | 29.69 |
| class: a number | 8288 | 2306.64 ± 1.8% | 687.67 ± 2.7% | 26.63 ± 5.3% | 1622.28 ± 4.0% | 41.05 ± 14.0% | 0.33 ± 6.7% | 55.62 ± 3.4% | 2296.53 ± 4.1% | 3.35 | 1.00 | 1.42 | 56.19 |
| class: two capitalized words, second text | 5359 | 419.37 ± 0.4% | 425.59 ± 0.6% | 23.58 ± 2.2% | 392.70 ± 0.6% | 31.35 ± 10.7% | 13.01 ± 1.6% | 58.27 ± 0.4% | 420.28 ± 0.6% | 0.99 | 1.00 | 1.07 | 13.38 |
| other: a word between two words | 6104 | 702.66 ± 0.6% | 487.99 ± 0.6% | 23.19 ± 1.0% | 668.96 ± 1.1% | 104.50 ± 11.4% | 7.66 ± 0.6% | 67.31 ± 1.5% | 703.86 ± 1.6% | 1.44 | 1.00 | 1.05 | 6.72 |
| other: a number before a unit, second text | 1481 | 7158.45 ± 4.2% | 928.85 ± 1.3% | 25.95 ± 0.8% | 6999.16 ± 1.3% | 38.40 ± 1.6% | 13.71 ± 0.9% | 62.26 ± 0.8% | 7207.11 ± 3.1% | 7.71 | 0.99 | 1.02 | 186.41 |
| other: a heading's start tag | 110 | 15601.89 ± 1.8% | 608.14 ± 0.6% | 26.47 ± 1.6% | 2047.25 ± 1.0% | 1492.89 ± 4.6% | 10.46 ± 1.6% | 90.56 ± 1.4% | 15520.67 ± 1.5% | 25.66 | 1.01 | 7.62 | 10.45 |
| other: a whole word | 217 | 19143.25 ± 1.0% | 493.79 ± 1.9% | 26.20 ± 2.0% | 18456.95 ± 2.4% | 44.55 ± 1.8% | 9.96 ± 1.2% | 52.35 ± 0.7% | 19224.23 ± 3.3% | 38.77 | 1.00 | 1.04 | 429.70 |
| other: a line's first word, second text | 3716 | 2029.82 ± 1.7% | 483.12 ± 2.0% | 27.26 ± 2.5% | 1898.33 ± 0.9% | 62.29 ± 8.2% | refused | refused | 2034.68 ± 0.7% | 4.20 | 1.00 | 1.07 | 32.59 |
| other: fourteen octets before an x | 87 | 23881.15 ± 0.9% | 234.29 ± 0.8% | 7.25 ± 0.9% | 3284.66 ± 0.5% | 8.81 ± 0.5% | differs | 15.76 ± 1.0% | 24064.29 ± 1.9% | 101.93 | 0.99 | 7.27 | 2711.45 |
| other: a Greek word | 21815 | 475.88 ± 0.8% | 361.56 ± 2.6% | 36.11 ± 2.6% | 241.65 ± 4.0% | 43.26 ± 6.3% | differs | refused | 477.34 ± 4.7% | 1.32 | 1.00 | 1.97 | 11.00 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 23.68 ± 1.6% | 23.62 ± 1.4% | 0.89 ± 1.5% | 16.37 ± 1.1% | 2.44 ± 0.9% | differs | 3.73 ± 2.1% | 23.64 ± 0.7% | 1.00 | 1.00 | 1.45 | 9.69 |
| a UUID | 32895 | 22.30 ± 0.8% | 22.33 ± 0.4% | 0.67 ± 0.2% | 12.61 ± 0.8% | 2.44 ± 1.5% | 0.56 ± 0.3% | 3.10 ± 1.0% | 22.33 ± 1.5% | 1.00 | 1.00 | 1.77 | 9.16 |
| an IPv4 address | 33176 | 29.62 ± 0.9% | 29.62 ± 0.5% | 1.89 ± 1.2% | 24.04 ± 1.4% | 5.83 ± 1.3% | differs | 3.46 ± 0.5% | 29.57 ± 4.1% | 1.00 | 1.00 | 1.23 | 5.08 |
| a date and time | 32954 | 29.50 ± 1.4% | 29.51 ± 0.7% | 1.36 ± 8.4% | 18.33 ± 3.5% | 7.55 ± 0.6% | 1.03 ± 0.6% | 6.80 ± 1.0% | 29.62 ± 1.9% | 1.00 | 1.00 | 1.61 | 3.91 |
| a field path | 32606 | 25.27 ± 1.6% | 25.22 ± 1.9% | 0.99 ± 3.2% | 18.95 ± 1.5% | 2.75 ± 1.1% | differs | 2.31 ± 0.9% | 25.18 ± 3.1% | 1.00 | 1.00 | 1.33 | 9.19 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 9.67 ± 1.7% | 9.69 ± 2.6% | 9.71 ± 1.7% | 11.56 ± 2.0% | 5.03 ± 2.6% | 0.81 ± 1.7% | none | 9.68 ± 1.7% | 1.00 | 1.00 | 0.84 | 1.92 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 216.58 ± 1.5% | 216.40 ± 3.6% | 250.68 ± 4.1% | 84.97 ± 5.9% | 199.87 ± 8.8% | 555.25 ± 2.6% | 3274.76 ± 1.5% | 217.52 ± 1.7% | 1.00 | 1.00 | 2.55 | 1.08 |
| a UUID | 62 | 139.83 ± 0.3% | 139.71 ± 1.9% | 153.39 ± 0.2% | 45.71 ± 1.9% | 89.30 ± 3.0% | 186.27 ± 4.4% | 4267.49 ± 1.1% | 139.69 ± 0.5% | 1.00 | 1.00 | 3.06 | 1.57 |
| an IPv4 address | 29 | 431.62 ± 1.4% | 432.35 ± 2.2% | 593.92 ± 1.0% | 74.21 ± 0.7% | 118.19 ± 16.1% | 336.62 ± 1.3% | 6829.48 ± 2.2% | 430.56 ± 1.0% | 1.00 | 1.00 | 5.82 | 3.65 |
| a date and time | 56 | 326.81 ± 0.4% | 327.38 ± 0.9% | 408.68 ± 1.4% | 71.16 ± 1.0% | 123.30 ± 15.4% | 345.39 ± 1.5% | 4393.64 ± 0.9% | 327.12 ± 0.4% | 1.00 | 1.00 | 4.59 | 2.65 |
| a field path | 39 | 212.03 ± 2.4% | 211.52 ± 1.3% | 246.88 ± 0.4% | 78.67 ± 4.3% | 186.57 ± 4.9% | 538.53 ± 1.8% | 4136.13 ± 3.2% | 211.94 ± 0.6% | 1.00 | 1.00 | 2.70 | 1.14 |
| literal: a word | 7 | 657.45 ± 0.7% | 704.66 ± 0.6% | 1207.75 ± 2.2% | 513.78 ± 2.4% | 607.96 ± 2.9% | 1121.68 ± 0.5% | 28195.09 ± 2.4% | 658.45 ± 0.7% | 0.93 | 1.00 | 1.28 | 1.08 |
| literal: a word that is not there | 8 | 626.43 ± 9.8% | 679.11 ± 5.5% | 1139.45 ± 0.7% | 475.30 ± 0.4% | 582.10 ± 6.2% | 1045.37 ± 7.4% | 27350.78 ± 3.5% | 628.48 ± 0.9% | 0.92 | 1.00 | 1.32 | 1.08 |
| literal: one of four words | 26 | 255.12 ± 1.6% | 408.41 ± 1.0% | 541.47 ± 1.8% | 38.01 ± 0.4% | 228.15 ± 3.3% | 396.56 ± 0.8% | 15818.02 ± 1.6% | 255.80 ± 0.5% | 0.62 | 1.00 | 6.71 | 1.12 |
| literal: a word in any case | 11 | 446.15 ± 3.8% | 476.87 ± 0.9% | 670.81 ± 0.4% | 13.00 ± 2.5% | 624.22 ± 21.5% | refused | 22060.65 ± 1.0% | 445.14 ± 1.1% | 0.94 | 1.00 | 34.33 | 0.71 |
| literal: an href attribute | 12 | 345.07 ± 0.8% | 358.11 ± 1.3% | 465.06 ± 0.7% | 37.59 ± 0.9% | 459.59 ± 2.9% | 922.07 ± 0.6% | 19593.88 ± 1.5% | 343.64 ± 1.8% | 0.96 | 1.00 | 9.18 | 0.75 |
| literal: a word, second text | 10 | 578.65 ± 2.8% | 636.29 ± 1.8% | 1022.92 ± 2.1% | 445.44 ± 8.1% | 512.68 ± 3.2% | 928.09 ± 1.9% | 25312.77 ± 1.2% | 579.81 ± 1.4% | 0.91 | 1.00 | 1.30 | 1.13 |
| class: two capitalized words | 23 | 484.60 ± 14.6% | 521.30 ± 3.0% | 764.57 ± 1.0% | 101.50 ± 1.6% | 463.59 ± 16.5% | 895.63 ± 2.1% | 5879.51 ± 3.6% | 487.98 ± 1.7% | 0.93 | 0.99 | 4.77 | 1.05 |
| class: a word that ends in ing | 9 | 580.77 ± 0.2% | 659.97 ± 0.4% | 1127.15 ± 0.7% | 132.91 ± 0.8% | 689.98 ± 20.8% | 1339.58 ± 11.6% | 14745.02 ± 1.6% | 581.01 ± 0.2% | 0.88 | 1.00 | 4.37 | 0.84 |
| class: a word in capitals | 16 | 540.84 ± 2.9% | 581.00 ± 8.1% | 945.76 ± 5.8% | 137.02 ± 4.2% | 698.23 ± 16.1% | 1218.57 ± 4.3% | 7821.43 ± 1.3% | 543.56 ± 9.0% | 0.93 | 1.00 | 3.95 | 0.77 |
| class: a number | 6 | 658.68 ± 1.5% | 726.73 ± 2.1% | 1322.53 ± 0.8% | 33.54 ± 1.1% | 1263.25 ± 2.6% | 2273.10 ± 3.8% | 20985.64 ± 7.1% | 658.71 ± 1.1% | 0.91 | 1.00 | 19.64 | 0.52 |
| class: two capitalized words, second text | 23 | 489.85 ± 1.8% | 523.40 ± 1.6% | 769.83 ± 1.2% | 102.52 ± 0.6% | 456.86 ± 14.0% | 851.36 ± 3.0% | 5897.51 ± 2.5% | 487.74 ± 3.6% | 0.94 | 1.00 | 4.78 | 1.07 |
| other: a word between two words | 13 | 563.69 ± 1.6% | 581.65 ± 8.6% | 906.78 ± 1.3% | 132.65 ± 0.9% | 458.12 ± 10.3% | 933.60 ± 1.3% | 13402.37 ± 3.5% | 562.46 ± 1.1% | 0.97 | 1.00 | 4.25 | 1.23 |
| other: a number before a unit, second text | 15 | 400.09 ± 1.3% | 447.27 ± 0.5% | 629.89 ± 0.7% | 32.23 ± 1.8% | 581.86 ± 1.5% | 1052.27 ± 10.1% | 13850.59 ± 1.5% | 400.37 ± 1.1% | 0.89 | 1.00 | 12.41 | 0.69 |
| other: a heading's start tag | 13 | 359.01 ± 0.4% | 365.56 ± 0.9% | 477.23 ± 0.9% | 36.74 ± 1.2% | 571.05 ± 5.4% | 1002.17 ± 1.3% | 16799.18 ± 1.3% | 359.94 ± 0.9% | 0.98 | 1.00 | 9.77 | 0.63 |
| other: a whole word | 11 | 587.22 ± 1.0% | 628.14 ± 0.8% | 1000.87 ± 1.9% | 117.57 ± 1.1% | 528.32 ± 17.1% | 954.11 ± 3.5% | 23816.90 ± 4.5% | 587.71 ± 0.7% | 0.93 | 1.00 | 4.99 | 1.11 |
| other: a line's first word, second text | 17 | 544.75 ± 0.9% | 587.18 ± 0.6% | 926.03 ± 2.5% | 131.40 ± 1.6% | 636.29 ± 22.0% | refused | refused | 545.57 ± 1.1% | 0.93 | 1.00 | 4.15 | 0.86 |
| other: fourteen octets before an x | 16 | 92.38 ± 0.7% | 130.55 ± 1.8% | 150.74 ± 1.5% | 14.12 ± 5.4% | 411.00 ± 0.9% | 457.54 ± 1.4% | 12045.37 ± 1.4% | 92.58 ± 2.2% | 0.71 | 1.00 | 6.54 | 0.22 |
| other: a Greek word | 8 | 448.20 ± 1.6% | 609.67 ± 0.7% | 1033.15 ± 0.5% | 46.92 ± 0.6% | 1248.64 ± 2.8% | 2163.67 ± 1.3% | refused | 449.34 ± 0.5% | 0.74 | 1.00 | 9.55 | 0.36 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 26736.25 ± 1.4% | not timed | not timed | 20325.77 ± 1.7% | 1941.96 ± 22.8% | not timed | not timed | 26749.81 ± 1.8% | | 1.00 | 1.32 | 13.77 |
| 01-literal/sherlock-casei-en | 522 | 21909.36 ± 4.5% | not timed | not timed | 6508.66 ± 0.9% | 29.18 ± 0.9% | not timed | not timed | 22111.78 ± 1.4% | | 0.99 | 3.37 | 750.91 |
| 01-literal/sherlock-ru | 724 | 26151.92 ± 3.5% | not timed | not timed | 20488.09 ± 2.8% | 1141.80 ± 14.9% | not timed | not timed | 25748.11 ± 7.7% | | 1.02 | 1.28 | 22.90 |
| 01-literal/sherlock-casei-ru | 746 | 8674.57 ± 2.8% | not timed | not timed | 5167.29 ± 2.4% | 32.17 ± 3.5% | not timed | not timed | 8710.46 ± 1.5% | | 1.00 | 1.68 | 269.66 |
| 01-literal/sherlock-zh | 30 | 27898.50 ± 1.4% | not timed | not timed | 24680.61 ± 2.4% | 1229.77 ± 0.6% | not timed | not timed | 28172.56 ± 3.1% | | 0.99 | 1.13 | 22.69 |
| 02-literal-alternate/sherlock-en | 714 | 9382.27 ± 7.4% | not timed | not timed | 7195.44 ± 1.1% | 17.21 ± 1.4% | not timed | not timed | 9385.56 ± 1.6% | | 1.00 | 1.30 | 545.01 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1763.76 ± 1.8% | not timed | not timed | 1860.82 ± 0.8% | 10.08 ± 0.7% | not timed | not timed | 1761.91 ± 1.5% | | 1.00 | 0.95 | 175.06 |
| 02-literal-alternate/sherlock-ru | 899 | 7508.61 ± 0.7% | not timed | not timed | 3937.94 ± 1.4% | 22.30 ± 0.5% | not timed | not timed | 7527.22 ± 0.4% | | 1.00 | 1.91 | 336.72 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 1823.63 ± 1.6% | not timed | not timed | 960.23 ± 1.2% | 8.64 ± 2.5% | not timed | not timed | 1829.95 ± 0.8% | | 1.00 | 1.90 | 210.99 |
| 02-literal-alternate/sherlock-zh | 207 | 12660.28 ± 5.3% | not timed | not timed | 8258.46 ± 1.5% | 32.03 ± 1.0% | not timed | not timed | 12750.88 ± 3.3% | | 0.99 | 1.53 | 395.27 |
| 03-date/ascii | 111817 | 109.84 ± 0.6% | not timed | not timed | 84.88 ± 7.4% | 0.19 ± 2.7% | not timed | not timed | 109.74 ± 0.4% | | 1.00 | 1.29 | 584.24 |
| 04-ruff-noqa/real | 84 | 438.51 ± 0.7% | not timed | not timed | 432.87 ± 4.1% | 19.14 ± 1.0% | not timed | not timed | 439.31 ± 3.8% | | 1.00 | 1.01 | 22.91 |
| 04-ruff-noqa/tweaked | 44 | 757.99 ± 2.1% | not timed | not timed | 439.10 ± 0.4% | 305.96 ± 0.9% | not timed | not timed | 755.68 ± 2.2% | | 1.00 | 1.73 | 2.48 |
| 05-lexer-veryl/single | 124800 | 4.27 ± 1.1% | not timed | not timed | 4.56 ± 0.9% | 0.19 ± 5.9% | not timed | not timed | 4.31 ± 4.7% | | 0.99 | 0.94 | 21.93 |
| 06-cloud-flare-redos/original | 107 | 395.06 ± 0.8% | not timed | not timed | 190.64 ± 1.6% | 23.54 ± 0.7% | not timed | not timed | 396.18 ± 4.9% | | 1.00 | 2.07 | 16.78 |
| 06-cloud-flare-redos/simplified-short | 102 | 388.28 ± 0.8% | not timed | not timed | 171.64 ± 2.9% | 25.41 ± 1.9% | not timed | not timed | 387.98 ± 0.5% | | 1.00 | 2.26 | 15.28 |
| 06-cloud-flare-redos/simplified-long | 10000 | 466.27 ± 1.6% | not timed | not timed | 207.59 ± 3.0% | 27.99 ± 0.6% | not timed | not timed | 467.27 ± 0.7% | | 1.00 | 2.25 | 16.66 |
| 07-unicode-character-data/parse-line | 558784 | 215.31 ± 1.5% | not timed | not timed | 162.45 ± 0.7% | 37.82 ± 4.6% | not timed | not timed | 218.03 ± 1.5% | | 0.99 | 1.33 | 5.69 |
| 08-words/all-english | 56691 | 103.83 ± 1.4% | not timed | not timed | 72.02 ± 0.3% | 10.30 ± 12.1% | not timed | not timed | 104.35 ± 2.3% | | 1.00 | 1.44 | 10.09 |
| 08-words/long-english | 839 | 505.06 ± 0.6% | not timed | not timed | 480.51 ± 0.2% | 28.49 ± 0.7% | not timed | not timed | 504.44 ± 0.5% | | 1.00 | 1.05 | 17.73 |
| 09-aws-keys/full | 0 | 920.40 ± 1.1% | not timed | not timed | 446.85 ± 7.5% | 59.55 ± 1.4% | not timed | not timed | 921.91 ± 1.4% | | 1.00 | 2.06 | 15.46 |
| 09-aws-keys/quick | 0 | 986.79 ± 5.7% | not timed | not timed | 724.75 ± 1.7% | 351.79 ± 13.8% | not timed | not timed | 980.70 ± 0.6% | | 1.01 | 1.36 | 2.81 |
| 10-bounded-repeat/letters-en | 1833 | 514.24 ± 3.9% | not timed | not timed | 440.36 ± 1.6% | 18.48 ± 2.8% | not timed | not timed | 512.89 ± 4.9% | | 1.00 | 1.17 | 27.83 |
| 10-bounded-repeat/letters-ru | 3475 | 423.80 ± 0.9% | not timed | not timed | 395.31 ± 1.5% | 20.19 ± 20.1% | not timed | not timed | 425.73 ± 1.5% | | 1.00 | 1.07 | 21.00 |
| 10-bounded-repeat/context | 53 | 91.17 ± 3.6% | not timed | not timed | 58.03 ± 1.4% | 18.53 ± 2.1% | not timed | not timed | 92.17 ± 2.3% | | 0.99 | 1.57 | 4.92 |
| 10-bounded-repeat/capitals | 11 | 524.37 ± 8.4% | not timed | not timed | 495.45 ± 1.8% | 34.50 ± 1.0% | not timed | not timed | 521.31 ± 8.8% | | 1.01 | 1.06 | 15.20 |
| 11-unstructured-to-json/extract | 600 | 66.69 ± 4.9% | not timed | not timed | 62.32 ± 0.7% | 48.14 ± 0.7% | not timed | not timed | 66.66 ± 0.6% | | 1.00 | 1.07 | 1.39 |
| 12-dictionary/single | 1 | 442.11 ± 1.6% | not timed | not timed | 425.75 ± 0.9% | 0.37 ± 0.9% | not timed | not timed | 445.16 ± 2.6% | | 0.99 | 1.04 | 1198.99 |
| 14-quadratic/1x | 100 | 23.42 ± 2.0% | not timed | not timed | 10.52 ± 5.2% | 0.94 ± 4.8% | not timed | not timed | 23.37 ± 2.2% | | 1.00 | 2.23 | 24.93 |
| 14-quadratic/2x | 200 | 21.26 ± 2.0% | not timed | not timed | 5.16 ± 0.7% | 0.53 ± 0.9% | not timed | not timed | 21.19 ± 1.8% | | 1.00 | 4.12 | 40.21 |
| 14-quadratic/10x | 1000 | 11.06 ± 0.9% | not timed | not timed | 1.00 ± 1.3% | 0.11 ± 1.6% | not timed | not timed | 11.09 ± 0.6% | | 1.00 | 11.10 | 96.48 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.03 ± 0.7% | not timed | not timed | 0.33 ± 0.6% | 0.49 ± 12.9% | not timed | not timed | 1.03 ± 2.2% | | 1.00 | 3.10 | 2.09 |
| 04-ruff-noqa/compile-real | 1 | 114.34 ± 1.6% | not timed | not timed | 11.65 ± 2.6% | 128.66 ± 6.2% | not timed | not timed | 115.09 ± 1.5% | | 0.99 | 9.81 | 0.89 |
| 05-lexer-veryl/compile-single | 1 | 13.84 ± 1.9% | not timed | not timed | 2.23 ± 2.7% | 5.89 ± 9.3% | not timed | not timed | 13.95 ± 0.7% | | 0.99 | 6.22 | 2.35 |
| 07-unicode-character-data/compile | 1 | 120.39 ± 1.7% | not timed | not timed | 24.25 ± 1.7% | 32.09 ± 9.7% | not timed | not timed | 121.46 ± 2.8% | | 0.99 | 4.96 | 3.75 |
| 09-aws-keys/compile-full | 1 | 45.30 ± 4.7% | not timed | not timed | 6.80 ± 2.5% | 20.30 ± 7.7% | not timed | not timed | 45.44 ± 5.4% | | 1.00 | 6.67 | 2.23 |
| 09-aws-keys/compile-quick | 1 | 174.38 ± 1.6% | not timed | not timed | 45.39 ± 1.4% | 119.30 ± 4.8% | not timed | not timed | 176.01 ± 13.2% | | 0.99 | 3.84 | 1.46 |
| 10-bounded-repeat/compile-context | 1 | 48.10 ± 1.7% | not timed | not timed | 10.66 ± 0.2% | 15.24 ± 16.5% | not timed | not timed | 48.42 ± 4.6% | | 0.99 | 4.51 | 3.16 |
| 10-bounded-repeat/compile-capitals | 1 | 64.78 ± 1.0% | not timed | not timed | 7.98 ± 0.2% | 22.80 ± 3.1% | not timed | not timed | 64.89 ± 0.8% | | 1.00 | 8.12 | 2.84 |
| 11-unstructured-to-json/compile | 1 | 180.74 ± 0.7% | not timed | not timed | 37.46 ± 0.9% | 62.36 ± 3.5% | not timed | not timed | 181.70 ± 1.0% | | 0.99 | 4.83 | 2.90 |
| 12-dictionary/compile-single | 1 | 0.28 ± 5.0% | not timed | not timed | 0.06 ± 2.7% | 0.08 ± 19.5% | not timed | not timed | 0.28 ± 0.7% | | 0.99 | 4.81 | 3.30 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 5.97 ± 9.3% | not timed | not timed | 6.03 ± 0.5% | 0.51 ± 15.7% | not timed | not timed | 6.06 ± 1.2% | | 0.99 | 0.99 | 11.71 |
| dictionary/search/english-10 | 690 | 329.25 ± 14.0% | not timed | not timed | 96.70 ± 1.9% | 0.01 ± 0.6% | not timed | not timed | 330.60 ± 15.4% | | 1.00 | 3.40 | 52581.61 |
| dictionary/search/english-15 | 15 | 442.15 ± 2.7% | not timed | not timed | 422.94 ± 0.8% | 0.34 ± 5.3% | not timed | not timed | 441.60 ± 1.8% | | 1.00 | 1.05 | 1303.59 |
| folly/awyer-inn-busted | 1 | 18450.31 ± 1.2% | not timed | not timed | 104.52 ± 1.3% | 40.65 ± 2.3% | not timed | not timed | 18271.34 ± 4.5% | | 1.01 | 176.52 | 453.85 |
| folly/literal-never-match-rare | 0 | 24331.55 ± 1.3% | not timed | not timed | 22086.77 ± 1.9% | 28501.07 ± 5.6% | not timed | not timed | 24367.23 ± 0.2% | | 1.00 | 1.10 | 0.85 |
| folly/literal-never-match-frequent | 0 | 15007.32 ± 1.0% | not timed | not timed | 21830.06 ± 1.7% | 2019.00 ± 1.2% | not timed | not timed | 14955.80 ± 1.5% | | 1.00 | 0.69 | 7.43 |
| folly/literal-never-match-tricksy | 1 | 16837.60 ± 2.1% | not timed | not timed | 4080.27 ± 1.9% | 1261.99 ± 0.8% | not timed | not timed | 16847.48 ± 3.2% | | 1.00 | 4.13 | 13.34 |
| grep/every-line | 239963 | 1076.84 ± 1.8% | not timed | not timed | 723.43 ± 0.8% | 296.99 ± 28.9% | not timed | not timed | 1081.60 ± 1.2% | | 1.00 | 1.49 | 3.63 |
| grep/long-words-ascii | 5073 | 474.35 ± 4.4% | not timed | not timed | 403.10 ± 1.6% | 40.13 ± 8.0% | not timed | not timed | 476.74 ± 9.3% | | 0.99 | 1.18 | 11.82 |
| imported/leipzig/twain | 811 | 22870.82 ± 7.9% | not timed | not timed | 20999.02 ± 6.0% | 9031.52 ± 16.2% | not timed | not timed | 23502.06 ± 12.2% | | 0.97 | 1.09 | 2.53 |
| imported/leipzig/twain-insensitive | 965 | 10781.03 ± 4.2% | not timed | not timed | 8671.69 ± 4.7% | 38.98 ± 1.3% | not timed | not timed | 10832.60 ± 4.2% | | 1.00 | 1.24 | 276.59 |
| imported/leipzig/shing | 1540 | 16367.52 ± 6.5% | not timed | not timed | 13859.35 ± 5.6% | 31.36 ± 1.9% | not timed | not timed | 16484.15 ± 6.9% | | 0.99 | 1.18 | 521.97 |
| imported/leipzig/huck-saw | 262 | 13756.81 ± 12.1% | not timed | not timed | 13441.25 ± 8.9% | 32.59 ± 2.3% | not timed | not timed | 14183.10 ± 9.2% | | 0.97 | 1.02 | 422.05 |
| imported/leipzig/word-ending-nn | 262 | 496.29 ± 0.9% | not timed | not timed | 492.10 ± 2.3% | 22.16 ± 1.4% | not timed | not timed | 494.94 ± 0.9% | | 1.00 | 1.01 | 22.39 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 8017.04 ± 2.5% | not timed | not timed | 3420.79 ± 8.5% | 9.57 ± 0.7% | not timed | not timed | 8126.68 ± 6.3% | | 0.99 | 2.34 | 837.94 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 12524.24 ± 3.7% | not timed | not timed | 12219.26 ± 3.3% | 17.52 ± 1.0% | not timed | not timed | 12793.09 ± 6.8% | | 0.98 | 1.02 | 714.77 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4384.87 ± 12.9% | not timed | not timed | 774.63 ± 3.4% | 9.95 ± 0.7% | not timed | not timed | 4460.62 ± 18.9% | | 0.98 | 5.66 | 440.57 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 11445.08 ± 27.4% | not timed | not timed | 490.74 ± 2.4% | 11.14 ± 2.3% | not timed | not timed | 11352.26 ± 24.7% | | 1.01 | 23.32 | 1027.79 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 10796.82 ± 43.8% | not timed | not timed | 489.46 ± 1.4% | 9.21 ± 1.7% | not timed | not timed | 10419.00 ± 41.0% | | 1.04 | 22.06 | 1171.68 |
| imported/leipzig/tom-river | 2 | 8875.73 ± 6.1% | not timed | not timed | 10046.54 ± 2.0% | 31.48 ± 0.2% | not timed | not timed | 9144.58 ± 5.5% | | 0.97 | 0.88 | 281.99 |
| imported/leipzig/ing | 78424 | 486.13 ± 1.4% | not timed | not timed | 455.95 ± 2.7% | 25.60 ± 3.8% | not timed | not timed | 486.27 ± 0.7% | | 1.00 | 1.07 | 18.99 |
| imported/leipzig/ing-whitespace | 55248 | 1478.64 ± 6.4% | not timed | not timed | 1723.80 ± 4.5% | 18.78 ± 2.7% | not timed | not timed | 1500.63 ± 6.0% | | 0.99 | 0.86 | 78.73 |
| imported/leipzig/awyer-inn | 209 | 6935.51 ± 27.9% | not timed | not timed | 8687.52 ± 31.9% | 21.05 ± 1.1% | not timed | not timed | 7151.49 ± 12.0% | | 0.97 | 0.80 | 329.49 |
| imported/leipzig/quotes-bounded | 8886 | 1881.54 ± 2.1% | not timed | not timed | 2628.99 ± 1.9% | 34.48 ± 0.5% | not timed | not timed | 1917.44 ± 2.1% | | 0.98 | 0.72 | 54.57 |
| imported/leipzig/non-ascii-alternate | 2 | 17855.10 ± 5.4% | not timed | not timed | 13942.76 ± 2.0% | 47.15 ± 3.3% | not timed | not timed | 17844.05 ± 6.4% | | 1.00 | 1.28 | 378.66 |
| imported/leipzig/math-symbols | 69 | 1953.09 ± 9.3% | not timed | not timed | 494.12 ± 1.2% | 33.41 ± 3.1% | not timed | not timed | 1966.79 ± 3.7% | | 0.99 | 3.95 | 58.46 |
| imported/leipzig/bounded-strings-ending-z | 0 | 495.02 ± 0.5% | not timed | not timed | 492.76 ± 1.2% | 23.01 ± 2.1% | not timed | not timed | 496.24 ± 1.4% | | 1.00 | 1.00 | 21.51 |
| imported/lh3lh3-reb/uri | 17549 | 803.79 ± 1.9% | not timed | not timed | 826.61 ± 1.2% | 24.53 ± 2.1% | not timed | not timed | 798.13 ± 5.7% | | 1.01 | 0.97 | 32.77 |
| imported/lh3lh3-reb/email | 15057 | 1209.37 ± 3.2% | not timed | not timed | 825.89 ± 1.9% | 27.97 ± 2.7% | not timed | not timed | 1212.08 ± 5.8% | | 1.00 | 1.46 | 43.24 |
| imported/lh3lh3-reb/date | 668 | 953.48 ± 3.3% | not timed | not timed | 743.73 ± 0.8% | 43.55 ± 4.7% | not timed | not timed | 948.21 ± 4.3% | | 1.01 | 1.28 | 21.89 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 629.08 ± 7.5% | not timed | not timed | 366.67 ± 0.4% | 13.79 ± 1.3% | not timed | not timed | 628.87 ± 1.1% | | 1.00 | 1.72 | 45.62 |
| imported/mariomka/email | 92 | 19454.92 ± 1.2% | not timed | not timed | 24503.05 ± 0.8% | 29.30 ± 0.8% | not timed | not timed | 19323.81 ± 4.1% | | 1.01 | 0.79 | 663.88 |
| imported/mariomka/uri | 5301 | 4997.96 ± 1.5% | not timed | not timed | 5746.50 ± 0.9% | 29.68 ± 0.9% | not timed | not timed | 5007.98 ± 2.3% | | 1.00 | 0.87 | 168.42 |
| imported/mariomka/ip | 5 | 1874.37 ± 7.1% | not timed | not timed | 1852.45 ± 1.7% | 20.19 ± 0.8% | not timed | not timed | 1888.41 ± 7.5% | | 0.99 | 1.01 | 92.86 |
| imported/rsc/no-exponential | 0 | 798.89 ± 15.1% | not timed | not timed | 497.11 ± 18.4% | 22.05 ± 1.7% | not timed | not timed | 805.67 ± 1.7% | | 0.99 | 1.61 | 36.24 |
| imported/rsc/literal | 1 | 1947.32 ± 14.1% | not timed | not timed | 2126.65 ± 11.4% | 213.38 ± 17.2% | not timed | not timed | 2134.71 ± 16.8% | | 0.91 | 0.92 | 9.13 |
| imported/rsc/not-literal | 2 | 835.04 ± 1.7% | not timed | not timed | 1058.05 ± 0.8% | 44.26 ± 8.4% | not timed | not timed | 833.73 ± 4.7% | | 1.00 | 0.79 | 18.87 |
| imported/rsc/match-class | 1 | 1681.52 ± 4.0% | not timed | not timed | 2145.57 ± 1.1% | 51.42 ± 5.7% | not timed | not timed | 1687.40 ± 11.6% | | 1.00 | 0.78 | 32.70 |
| imported/rsc/match-class-in-range | 1 | 1675.41 ± 4.6% | not timed | not timed | 3390.37 ± 0.6% | 55.51 ± 9.5% | not timed | not timed | 1689.59 ± 1.1% | | 0.99 | 0.49 | 30.18 |
| imported/rsc/match-class-unicode | 1 | 493.71 ± 2.5% | not timed | not timed | 458.85 ± 3.1% | 61.95 ± 8.6% | not timed | not timed | 495.92 ± 0.9% | | 1.00 | 1.08 | 7.97 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1216.81 ± 1.8% | not timed | not timed | 1085.56 ± 8.1% | 276.12 ± 11.5% | not timed | not timed | 1206.78 ± 2.4% | | 1.01 | 1.12 | 4.41 |
| imported/rsc/anchored-literal-long-non-match | 0 | 18301.75 ± 1.7% | not timed | not timed | 16337.60 ± 2.4% | 4063.02 ± 2.9% | not timed | not timed | 18263.62 ± 2.2% | | 1.00 | 1.12 | 4.50 |
| imported/rsc/anchored-literal-short-match | 4 | 604.88 ± 3.0% | not timed | not timed | 776.51 ± 0.9% | 82.92 ± 8.8% | not timed | not timed | 624.11 ± 4.9% | | 0.97 | 0.78 | 7.30 |
| imported/rsc/anchored-literal-long-match | 4 | 8917.13 ± 2.8% | not timed | not timed | 11620.10 ± 1.3% | 1220.64 ± 7.9% | not timed | not timed | 9427.03 ± 3.4% | | 0.95 | 0.77 | 7.31 |
| imported/rsc/one-pass-short | 17 | 544.69 ± 5.0% | not timed | not timed | 361.66 ± 11.8% | 28.42 ± 18.6% | not timed | not timed | 549.76 ± 3.4% | | 0.99 | 1.51 | 19.17 |
| imported/rsc/one-pass-short-not | 17 | 352.72 ± 3.3% | not timed | not timed | 350.37 ± 1.2% | 27.49 ± 9.7% | not timed | not timed | 355.73 ± 12.2% | | 0.99 | 1.01 | 12.83 |
| imported/rsc/one-pass-long-prefix | 26 | 507.37 ± 17.8% | not timed | not timed | 422.90 ± 0.5% | 105.64 ± 18.1% | not timed | not timed | 516.94 ± 13.2% | | 0.98 | 1.20 | 4.80 |
| imported/rsc/one-pass-long-prefix-not | 26 | 502.14 ± 10.1% | not timed | not timed | 424.69 ± 5.7% | 71.38 ± 29.5% | not timed | not timed | 513.19 ± 5.9% | | 0.98 | 1.18 | 7.03 |
| imported/rsc/long-needle1 | 31 | 28753.07 ± 0.7% | not timed | not timed | 25758.77 ± 0.9% | 3.77 ± 2.8% | not timed | not timed | 28767.57 ± 1.4% | | 1.00 | 1.12 | 7620.36 |
| imported/rsc/long-needle2 | 31 | 28636.13 ± 1.8% | not timed | not timed | 165.40 ± 1.1% | 3.79 ± 1.7% | not timed | not timed | 28639.82 ± 2.9% | | 1.00 | 173.14 | 7554.76 |
| imported/rsc/easy0-32 | 26 | 1776.49 ± 10.4% | not timed | not timed | 1947.18 ± 3.8% | 147.24 ± 20.9% | not timed | not timed | 1768.51 ± 1.4% | | 1.00 | 0.91 | 12.07 |
| imported/rsc/easy0-1k | 26 | 17873.52 ± 3.2% | not timed | not timed | 17597.78 ± 1.3% | 2471.03 ± 15.7% | not timed | not timed | 17977.66 ± 3.2% | | 0.99 | 1.02 | 7.23 |
| imported/rsc/easy0-32k | 26 | 36587.35 ± 5.2% | not timed | not timed | 30445.60 ± 2.9% | 19926.16 ± 35.0% | not timed | not timed | 36500.48 ± 1.5% | | 1.00 | 1.20 | 1.84 |
| imported/rsc/easy0-1mb | 26 | 33210.32 ± 5.5% | not timed | not timed | 25311.18 ± 2.7% | 38726.93 ± 0.6% | not timed | not timed | 33216.41 ± 1.4% | | 1.00 | 1.31 | 0.86 |
| imported/rsc/easy1-32 | 19 | 1020.27 ± 3.6% | not timed | not timed | 1034.29 ± 1.7% | 139.52 ± 38.0% | not timed | not timed | 1021.91 ± 14.2% | | 1.00 | 0.99 | 7.31 |
| imported/rsc/easy1-1k | 19 | 20806.03 ± 0.8% | not timed | not timed | 21032.63 ± 1.1% | 2363.27 ± 17.2% | not timed | not timed | 20829.84 ± 4.0% | | 1.00 | 0.99 | 8.80 |
| imported/rsc/easy1-32k | 19 | 655172.37 ± 2.9% | not timed | not timed | 663005.00 ± 6.0% | 21710.42 ± 40.3% | not timed | not timed | 652703.70 ± 12.1% | | 1.00 | 0.99 | 30.18 |
| imported/rsc/easy1-1mb | 19 | 20921993.69 ± 1.4% | not timed | not timed | 21183367.00 ± 3.2% | 41316.09 ± 3.1% | not timed | not timed | 20980103.36 ± 1.4% | | 1.00 | 0.99 | 506.39 |
| imported/rsc/medium-32 | 27 | 936.97 ± 9.1% | not timed | not timed | 959.41 ± 15.1% | 66.22 ± 3.0% | not timed | not timed | 935.64 ± 0.9% | | 1.00 | 0.98 | 14.15 |
| imported/rsc/medium-1k | 27 | 16705.27 ± 12.0% | not timed | not timed | 17053.29 ± 0.3% | 69.43 ± 1.3% | not timed | not timed | 16755.58 ± 0.7% | | 1.00 | 0.98 | 240.62 |
| imported/rsc/medium-32k | 27 | 521193.17 ± 0.2% | not timed | not timed | 529684.31 ± 0.8% | 50.23 ± 0.6% | not timed | not timed | 521049.30 ± 13.2% | | 1.00 | 0.98 | 10376.50 |
| imported/rsc/medium-1mb | 27 | 16653325.91 ± 1.4% | not timed | not timed | 17008256.91 ± 15.2% | 50.73 ± 11.1% | not timed | not timed | 16655424.20 ± 0.8% | | 1.00 | 0.98 | 328265.77 |
| imported/rsc/hard-32 | 58 | 447.47 ± 2.3% | not timed | not timed | 384.14 ± 3.9% | 47.54 ± 9.2% | not timed | not timed | 446.89 ± 6.4% | | 1.00 | 1.16 | 9.41 |
| imported/rsc/hard-1k | 27 | 16190.30 ± 0.5% | not timed | not timed | 15076.45 ± 0.2% | 39.63 ± 2.0% | not timed | not timed | 16179.43 ± 1.0% | | 1.00 | 1.07 | 408.53 |
| imported/rsc/hard-32k | 27 | 506046.75 ± 1.3% | not timed | not timed | 468890.93 ± 1.3% | 28.96 ± 0.9% | not timed | not timed | 503094.24 ± 1.8% | | 1.01 | 1.08 | 17476.19 |
| imported/rsc/hard-1mb | 51 | 9001303.57 ± 0.6% | not timed | not timed | 7886013.12 ± 1.1% | 29.35 ± 6.4% | not timed | not timed | 8959256.19 ± 1.2% | | 1.00 | 1.14 | 306708.69 |
| imported/rsc/reallyhard0-32 | 58 | 272.67 ± 0.4% | not timed | not timed | 231.34 ± 1.2% | 49.39 ± 7.9% | not timed | not timed | 273.56 ± 12.5% | | 1.00 | 1.18 | 5.52 |
| imported/rsc/reallyhard0-1k | 27 | 486.76 ± 0.5% | not timed | not timed | 482.40 ± 0.6% | 39.95 ± 0.8% | not timed | not timed | 487.30 ± 0.3% | | 1.00 | 1.01 | 12.18 |
| imported/rsc/reallyhard0-32k | 27 | 494.21 ± 0.4% | not timed | not timed | 495.01 ± 0.1% | 28.81 ± 2.6% | not timed | not timed | 494.58 ± 0.2% | | 1.00 | 1.00 | 17.15 |
| imported/rsc/reallyhard0-1mb | 51 | 494.58 ± 0.3% | not timed | not timed | 495.45 ± 0.7% | 28.99 ± 1.8% | not timed | not timed | 493.90 ± 0.5% | | 1.00 | 1.00 | 17.06 |
| imported/rsc/reallyreallyhard0-32 | 47 | 300.17 ± 2.0% | not timed | not timed | 211.01 ± 1.0% | 57.13 ± 11.7% | not timed | not timed | 300.21 ± 5.0% | | 1.00 | 1.42 | 5.25 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7096.00 ± 0.6% | not timed | not timed | 8098.10 ± 0.5% | 31.49 ± 0.7% | not timed | not timed | 7100.13 ± 1.7% | | 1.00 | 0.88 | 225.35 |
| imported/rsc/reallyreallyhard0-32k | 16 | 33336.49 ± 0.8% | not timed | not timed | 28605.50 ± 0.5% | 23.58 ± 0.5% | not timed | not timed | 33269.29 ± 7.7% | | 1.00 | 1.17 | 1413.81 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 28822.13 ± 1.3% | not timed | not timed | 25267.77 ± 0.4% | 23.57 ± 0.8% | not timed | not timed | 28815.67 ± 0.8% | | 1.00 | 1.14 | 1222.60 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 290.08 ± 2.6% | not timed | not timed | 209.90 ± 0.7% | 57.08 ± 16.4% | not timed | not timed | 290.01 ± 6.4% | | 1.00 | 1.38 | 5.08 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5686.98 ± 0.4% | not timed | not timed | 7725.98 ± 0.6% | 31.64 ± 0.2% | not timed | not timed | 5704.71 ± 0.5% | | 1.00 | 0.74 | 179.74 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 32072.43 ± 3.9% | not timed | not timed | 28519.53 ± 0.9% | 23.51 ± 0.8% | not timed | not timed | 32224.00 ± 0.7% | | 1.00 | 1.12 | 1364.20 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 28825.72 ± 3.7% | not timed | not timed | 25627.95 ± 2.3% | 23.60 ± 1.0% | not timed | not timed | 28864.15 ± 1.7% | | 1.00 | 1.12 | 1221.37 |
| imported/sherlock/name-sherlock | 776 | 25280.66 ± 2.1% | not timed | not timed | 23474.42 ± 7.6% | 8515.45 ± 23.8% | not timed | not timed | 25457.14 ± 4.2% | | 0.99 | 1.08 | 2.97 |
| imported/sherlock/name-holmes | 2766 | 17898.37 ± 6.9% | not timed | not timed | 18640.87 ± 1.7% | 3138.03 ± 8.9% | not timed | not timed | 18332.84 ± 8.7% | | 0.98 | 0.96 | 5.70 |
| imported/sherlock/name-sherlock-holmes | 1365 | 25347.68 ± 1.3% | not timed | not timed | 22959.85 ± 0.7% | 7659.91 ± 54.0% | not timed | not timed | 25441.57 ± 0.3% | | 1.00 | 1.10 | 3.31 |
| imported/sherlock/name-sherlock-casei | 816 | 22667.88 ± 6.7% | not timed | not timed | 7876.12 ± 0.3% | 28.72 ± 1.9% | not timed | not timed | 22696.83 ± 0.6% | | 1.00 | 2.88 | 789.30 |
| imported/sherlock/name-holmes-casei | 2802 | 14594.94 ± 0.9% | not timed | not timed | 5508.90 ± 1.9% | 39.90 ± 5.9% | not timed | not timed | 14609.47 ± 1.7% | | 1.00 | 2.65 | 365.82 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 20273.98 ± 3.1% | not timed | not timed | 7708.93 ± 2.1% | 29.19 ± 3.0% | not timed | not timed | 20079.70 ± 2.2% | | 1.01 | 2.63 | 694.44 |
| imported/sherlock/name-whitespace | 1461 | 17926.83 ± 2.5% | not timed | not timed | 18361.95 ± 1.7% | 7129.47 ± 14.8% | not timed | not timed | 17922.20 ± 1.9% | | 1.00 | 0.98 | 2.51 |
| imported/sherlock/name-alt1 | 1142 | 16508.72 ± 3.5% | not timed | not timed | 26430.27 ± 4.0% | 3870.69 ± 26.2% | not timed | not timed | 16808.95 ± 10.7% | | 0.98 | 0.62 | 4.27 |
| imported/sherlock/name-alt2 | 3542 | 11106.28 ± 1.8% | not timed | not timed | 6856.76 ± 1.0% | 31.59 ± 1.1% | not timed | not timed | 11122.19 ± 1.2% | | 1.00 | 1.62 | 351.59 |
| imported/sherlock/name-alt3 | 4507 | 8258.36 ± 4.6% | not timed | not timed | 6168.29 ± 0.9% | 10.03 ± 1.1% | not timed | not timed | 8258.15 ± 1.8% | | 1.00 | 1.34 | 823.11 |
| imported/sherlock/name-alt3-casei | 4593 | 1371.81 ± 1.9% | not timed | not timed | 1104.95 ± 1.5% | 6.10 ± 0.3% | not timed | not timed | 1369.01 ± 2.6% | | 1.00 | 1.24 | 224.75 |
| imported/sherlock/name-alt4 | 3686 | 7621.30 ± 7.6% | not timed | not timed | 6472.89 ± 0.5% | 31.47 ± 3.7% | not timed | not timed | 7617.75 ± 4.0% | | 1.00 | 1.18 | 242.19 |
| imported/sherlock/name-alt4-casei | 4254 | 3123.22 ± 4.0% | not timed | not timed | 3278.87 ± 1.6% | 17.37 ± 1.2% | not timed | not timed | 3180.99 ± 8.5% | | 0.98 | 0.95 | 179.81 |
| imported/sherlock/name-alt5 | 4028 | 9889.39 ± 1.4% | not timed | not timed | 6584.56 ± 0.7% | 22.26 ± 4.4% | not timed | not timed | 9864.25 ± 1.9% | | 1.00 | 1.50 | 444.34 |
| imported/sherlock/name-alt5-casei | 4104 | 4841.53 ± 2.4% | not timed | not timed | 2301.50 ± 1.5% | 12.66 ± 0.3% | not timed | not timed | 4978.15 ± 15.3% | | 0.97 | 2.10 | 382.28 |
| imported/sherlock/no-match-uncommon | 0 | 28904.75 ± 0.7% | not timed | not timed | 24672.67 ± 5.0% | 36495.81 ± 1.8% | not timed | not timed | 29034.32 ± 0.3% | | 1.00 | 1.17 | 0.79 |
| imported/sherlock/no-match-common | 0 | 28669.40 ± 0.2% | not timed | not timed | 24604.73 ± 0.2% | 1551.85 ± 4.4% | not timed | not timed | 28680.58 ± 0.6% | | 1.00 | 1.17 | 18.47 |
| imported/sherlock/no-match-really-common | 0 | 22324.73 ± 6.5% | not timed | not timed | 23933.47 ± 4.1% | 1550.54 ± 0.8% | not timed | not timed | 22680.54 ± 5.9% | | 0.98 | 0.93 | 14.40 |
| imported/sherlock/the-lower | 21654 | 2188.48 ± 1.7% | not timed | not timed | 1879.37 ± 1.7% | 225.55 ± 11.5% | not timed | not timed | 2168.53 ± 4.7% | | 1.01 | 1.16 | 9.70 |
| imported/sherlock/the-upper | 2223 | 14450.38 ± 5.4% | not timed | not timed | 16415.19 ± 3.5% | 2471.71 ± 10.6% | not timed | not timed | 14639.93 ± 1.7% | | 0.99 | 0.88 | 5.85 |
| imported/sherlock/the-casei | 23961 | 2022.13 ± 2.0% | not timed | not timed | 1118.49 ± 1.4% | 35.38 ± 37.6% | not timed | not timed | 2025.04 ± 2.0% | | 1.00 | 1.81 | 57.16 |
| imported/sherlock/everything-greedy | 581881 | 254.29 ± 1.3% | not timed | not timed | 145.35 ± 6.2% | 24.93 ± 24.2% | not timed | not timed | 254.63 ± 1.6% | | 1.00 | 1.75 | 10.20 |
| imported/sherlock/everything-greedy-nl | 594933 | 414.83 ± 0.3% | not timed | not timed | 186.02 ± 0.9% | 27.74 ± 3.0% | not timed | not timed | 414.77 ± 0.5% | | 1.00 | 2.23 | 14.96 |
| imported/sherlock/letters | 447175 | 51.20 ± 8.6% | not timed | not timed | 32.73 ± 1.4% | 4.50 ± 32.1% | not timed | not timed | 51.50 ± 0.9% | | 0.99 | 1.56 | 11.37 |
| imported/sherlock/letters-upper | 14180 | 360.80 ± 1.6% | not timed | not timed | 311.23 ± 0.4% | 25.23 ± 21.7% | not timed | not timed | 363.37 ± 1.0% | | 0.99 | 1.16 | 14.30 |
| imported/sherlock/letters-lower | 432995 | 52.06 ± 1.3% | not timed | not timed | 33.70 ± 1.9% | 4.37 ± 15.9% | not timed | not timed | 52.16 ± 1.2% | | 1.00 | 1.55 | 11.91 |
| imported/sherlock/words | 447639 | 99.75 ± 0.3% | not timed | not timed | 72.65 ± 0.7% | 11.19 ± 30.2% | not timed | not timed | 100.12 ± 1.4% | | 1.00 | 1.37 | 8.91 |
| imported/sherlock/before-holmes | 4073 | 10107.80 ± 1.2% | not timed | not timed | 11275.99 ± 2.8% | 21.61 ± 1.2% | not timed | not timed | 10106.36 ± 2.5% | | 1.00 | 0.90 | 467.64 |
| imported/sherlock/before-after-holmes | 2593 | 9579.07 ± 1.8% | not timed | not timed | 12083.00 ± 3.5% | 21.70 ± 0.9% | not timed | not timed | 9580.61 ± 1.7% | | 1.00 | 0.79 | 441.50 |
| imported/sherlock/holmes-cochar-watson | 150 | 7488.07 ± 1.6% | not timed | not timed | 5671.09 ± 1.4% | 31.70 ± 1.8% | not timed | not timed | 7453.12 ± 1.0% | | 1.00 | 1.32 | 236.22 |
| imported/sherlock/holmes-coword-watson | 14309 | 1015.91 ± 0.3% | not timed | not timed | 1009.54 ± 0.6% | 6.43 ± 8.0% | not timed | not timed | 1017.97 ± 0.5% | | 1.00 | 1.01 | 158.09 |
| imported/sherlock/quotes | 14437 | 1223.35 ± 2.2% | not timed | not timed | 1574.00 ± 5.5% | 31.40 ± 5.0% | not timed | not timed | 1227.25 ± 0.9% | | 1.00 | 0.78 | 38.96 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20749.25 ± 1.4% | not timed | not timed | 19953.36 ± 1.1% | 37.09 ± 6.0% | not timed | not timed | 20726.20 ± 2.8% | | 1.00 | 1.04 | 559.46 |
| imported/sherlock/word-ending-n | 35297 | 376.42 ± 0.8% | not timed | not timed | 334.10 ± 0.8% | 20.71 ± 25.6% | not timed | not timed | 376.97 ± 1.2% | | 1.00 | 1.13 | 18.18 |
| imported/sherlock/repeated-class-negation | 2130 | 11035.91 ± 2.6% | not timed | not timed | 14204.60 ± 5.8% | 9.59 ± 8.9% | not timed | not timed | 11151.34 ± 2.8% | | 0.99 | 0.78 | 1150.84 |
| imported/sherlock/ing-suffix | 20547 | 460.61 ± 0.8% | not timed | not timed | 421.84 ± 0.9% | 25.96 ± 0.4% | not timed | not timed | 460.28 ± 1.3% | | 1.00 | 1.09 | 17.74 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1333.50 ± 1.8% | not timed | not timed | 2101.78 ± 1.4% | 18.79 ± 23.1% | not timed | not timed | 1340.83 ± 2.9% | | 0.99 | 0.63 | 70.95 |
| opt/accelerate/whole-line | 239963 | 420.93 ± 1.2% | not timed | not timed | 340.30 ± 0.4% | 85.87 ± 17.0% | not timed | not timed | 419.95 ± 0.8% | | 1.00 | 1.24 | 4.90 |
| opt/accelerate/non-dna | 16745 | 412.26 ± 7.8% | not timed | not timed | 388.43 ± 0.9% | 28.76 ± 11.0% | not timed | not timed | 413.15 ± 0.4% | | 1.00 | 1.06 | 14.33 |
| opt/backtrack/words-english | 40536 | 112.41 ± 8.8% | not timed | not timed | 95.42 ± 0.8% | 18.31 ± 8.0% | not timed | not timed | 114.01 ± 0.7% | | 0.99 | 1.18 | 6.14 |
| opt/fixed-length/too-small-ascii | 0 | 1084.85 ± 0.9% | not timed | not timed | 753.45 ± 1.7% | 104.68 ± 2.1% | not timed | not timed | 1085.39 ± 1.8% | | 1.00 | 1.44 | 10.36 |
| opt/fixed-length/too-big-ascii | 0 | 9350.94 ± 2.3% | not timed | not timed | 6277.56 ± 2.8% | 129.73 ± 2.0% | not timed | not timed | 9346.18 ± 1.5% | | 1.00 | 1.49 | 72.08 |
| opt/fixed-length/go33484-1 | 0 | 1787740.33 ± 2.2% | not timed | not timed | 1209877.65 ± 2.4% | 66828.50 ± 2.2% | not timed | not timed | 1792560.94 ± 1.7% | | 1.00 | 1.48 | 26.75 |
| opt/fixed-length/go33484-2 | 0 | 1802379.12 ± 4.7% | not timed | not timed | 1210675.10 ± 3.7% | 33966.36 ± 3.2% | not timed | not timed | 1813997.00 ± 1.7% | | 0.99 | 1.49 | 53.06 |
| opt/fixed-length/go33484-3 | 0 | 179984.32 ± 1.8% | not timed | not timed | 121640.16 ± 2.2% | 856.61 ± 0.7% | not timed | not timed | 179361.76 ± 1.5% | | 1.00 | 1.48 | 210.11 |
| opt/literal-alt/one-pattern | 1 | 515.40 ± 2.5% | not timed | not timed | 508.31 ± 2.4% | 0.36 ± 1.9% | not timed | not timed | 515.72 ± 2.5% | | 1.00 | 1.01 | 1421.80 |
| opt/onepass/fn-predicate | 916 | 360.99 ± 1.8% | not timed | not timed | 337.04 ± 0.8% | 178.73 ± 13.8% | not timed | not timed | 362.37 ± 1.2% | | 1.00 | 1.07 | 2.02 |
| opt/onepass/first-three-words-english | 35128 | 147.75 ± 2.6% | not timed | not timed | 186.46 ± 0.8% | 64.05 ± 13.9% | not timed | not timed | 147.96 ± 1.6% | | 1.00 | 0.79 | 2.31 |
| opt/prefilter/literal-english | 1 | 28793.20 ± 3.0% | not timed | not timed | 25512.91 ± 3.2% | 18578.84 ± 1.2% | not timed | not timed | 28684.32 ± 1.5% | | 1.00 | 1.13 | 1.55 |
| opt/prefilter/literal-casei-english | 1 | 22598.91 ± 1.6% | not timed | not timed | 9158.12 ± 4.3% | 29.67 ± 5.6% | not timed | not timed | 22606.90 ± 5.7% | | 1.00 | 2.47 | 761.57 |
| opt/prefilter/literal-russian | 1 | 29278.49 ± 7.4% | not timed | not timed | 25846.08 ± 3.8% | 1487.01 ± 1.6% | not timed | not timed | 29438.16 ± 4.1% | | 0.99 | 1.13 | 19.69 |
| opt/prefilter/literal-casei-russian | 1 | 16898.73 ± 2.6% | not timed | not timed | 7247.36 ± 1.7% | 32.33 ± 0.9% | not timed | not timed | 16957.67 ± 2.4% | | 1.00 | 2.33 | 522.75 |
| opt/prefilter/rust-functions | 948 | 10120.02 ± 2.8% | not timed | not timed | 8863.94 ± 0.6% | 1622.61 ± 0.4% | not timed | not timed | 10028.71 ± 3.1% | | 1.01 | 1.14 | 6.24 |
| opt/reverse-anchored/word-end | 1 | 30573182.69 ± 1.4% | not timed | not timed | 29369868.31 ± 3.5% | 48.02 ± 7.8% | not timed | not timed | 30609419.81 ± 1.8% | | 1.00 | 1.04 | 636622.22 |
| opt/reverse-inner/holmes | 2593 | 9642.12 ± 4.0% | not timed | not timed | 12155.23 ± 2.7% | 21.78 ± 1.5% | not timed | not timed | 9559.86 ± 6.9% | | 1.01 | 0.79 | 442.70 |
| opt/reverse-inner/email | 47 | 28232.16 ± 4.3% | not timed | not timed | 29263.62 ± 0.9% | 29.74 ± 2.1% | not timed | not timed | 28614.93 ± 2.3% | | 0.99 | 0.96 | 949.40 |
| opt/reverse-inner/factored-prefix | 3542 | 488.32 ± 0.8% | not timed | not timed | 482.61 ± 1.1% | 11.37 ± 1.4% | not timed | not timed | 490.36 ± 1.0% | | 1.00 | 1.01 | 42.94 |
| opt/reverse-inner/no-quadratic-backward | 0 | 17133.97 ± 1.0% | not timed | not timed | 495.55 ± 0.5% | 70.29 ± 2.6% | not timed | not timed | 17120.35 ± 3.1% | | 1.00 | 34.58 | 243.77 |
| opt/reverse-inner/no-quadratic-forward | 0 | 579.72 ± 5.4% | not timed | not timed | 228.46 ± 2.0% | 25.34 ± 2.6% | not timed | not timed | 578.79 ± 5.2% | | 1.00 | 2.54 | 22.87 |
| opt/reverse-suffix/holmes | 4073 | 10078.88 ± 1.5% | not timed | not timed | 11323.15 ± 1.1% | 21.68 ± 0.6% | not timed | not timed | 10122.31 ± 2.1% | | 1.00 | 0.89 | 464.79 |
| opt/reverse-suffix/no-quadratic | 0 | 17135.95 ± 0.9% | not timed | not timed | 496.65 ± 0.5% | 70.36 ± 2.3% | not timed | not timed | 17167.81 ± 1.4% | | 1.00 | 34.50 | 243.53 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 157.71 ± 11.0% | not timed | not timed | 160.93 ± 2.2% | 12.88 ± 24.5% | not timed | not timed | 157.30 ± 4.4% | | 1.00 | 0.98 | 12.24 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 154.02 ± 13.3% | not timed | not timed | 160.45 ± 12.0% | 13.18 ± 16.5% | not timed | not timed | 156.87 ± 1.0% | | 0.98 | 0.96 | 11.69 |
| reported/i1095-word-repetition/unicode-search | 512 | 118.93 ± 63.9% | not timed | not timed | 0.47 ± 1.8% | 97.55 ± 0.9% | not timed | not timed | 117.28 ± 60.7% | | 1.01 | 253.41 | 1.22 |
| reported/i1095-word-repetition/ascii-search | 256 | 264.32 ± 1.2% | not timed | not timed | 247.35 ± 0.7% | 91.37 ± 8.2% | not timed | not timed | 262.40 ± 2.3% | | 1.01 | 1.07 | 2.89 |
| reported/i13-subset-regex/original-ascii | 4094 | 7852.19 ± 10.8% | not timed | not timed | 3337.92 ± 8.1% | 9.54 ± 0.7% | not timed | not timed | 7906.97 ± 2.4% | | 0.99 | 2.35 | 823.41 |
| reported/i13-subset-regex/original-unicode | 4094 | 7788.19 ± 7.1% | not timed | not timed | 190.24 ± 1.8% | 9.54 ± 0.5% | not timed | not timed | 7918.53 ± 4.8% | | 0.98 | 40.94 | 816.27 |
| reported/i13-subset-regex/big-ascii | 1955 | 7277.03 ± 7.6% | not timed | not timed | 50.29 ± 3.4% | 8.39 ± 1.7% | not timed | not timed | 7153.97 ± 6.5% | | 1.02 | 144.71 | 867.10 |
| reported/i13-subset-regex/big-unicode | 1955 | 7410.03 ± 4.3% | not timed | not timed | 9.12 ± 55.5% | 8.37 ± 0.4% | not timed | not timed | 7443.88 ± 5.5% | | 1.00 | 812.40 | 885.65 |
| reported/i13-subset-regex/huge-ascii | 55 | 6827.35 ± 15.4% | not timed | not timed | 8.25 ± 1.1% | 7.90 ± 0.1% | not timed | not timed | 6879.88 ± 10.1% | | 0.99 | 827.93 | 864.45 |
| reported/i13-subset-regex/huge-unicode | 55 | 6905.65 ± 3.7% | not timed | not timed | 8.35 ± 0.8% | 7.88 ± 1.7% | not timed | not timed | 6848.41 ± 6.5% | | 1.01 | 827.39 | 876.20 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.07 ± 0.6% | not timed | not timed | 8.67 ± 1.4% | 7.89 ± 0.5% | not timed | not timed | 6.07 ± 1.0% | | 1.00 | 0.70 | 0.77 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.04 ± 1.1% | not timed | not timed | 8.53 ± 0.5% | 7.95 ± 1.4% | not timed | not timed | 6.04 ± 0.5% | | 1.00 | 0.71 | 0.76 |
| reported/i787-keywords/ascii | 5674 | 448.07 ± 3.1% | not timed | not timed | 113.17 ± 1.6% | 6.19 ± 10.3% | not timed | not timed | 447.77 ± 0.8% | | 1.00 | 3.96 | 72.43 |
| reported/i787-keywords/opt-ascii | 5674 | 444.65 ± 2.5% | not timed | not timed | 234.32 ± 2.0% | 9.78 ± 1.8% | not timed | not timed | 449.22 ± 4.6% | | 0.99 | 1.90 | 45.45 |
| slow/quadratic-regex-1x | 100 | 7.08 ± 2.2% | not timed | not timed | 5.33 ± 0.4% | 0.05 ± 10.5% | not timed | not timed | 7.07 ± 1.1% | | 1.00 | 1.33 | 144.89 |
| slow/quadratic-regex-2x | 199 | 3.10 ± 1.3% | not timed | not timed | 2.60 ± 4.4% | 0.01 ± 1.8% | not timed | not timed | 3.09 ± 1.3% | | 1.00 | 1.19 | 248.40 |
| slow/quadratic-haystack-1x | 100 | 23.48 ± 6.4% | not timed | not timed | 10.64 ± 2.0% | 1.00 ± 18.4% | not timed | not timed | 23.67 ± 3.1% | | 0.99 | 2.21 | 23.41 |
| slow/quadratic-haystack-2x | 200 | 21.40 ± 0.7% | not timed | not timed | 5.19 ± 1.5% | 0.54 ± 8.7% | not timed | not timed | 21.32 ± 11.9% | | 1.00 | 4.12 | 39.30 |
| unicode/codepoints/any-one | 1112064 | 299.73 ± 3.9% | not timed | not timed | 231.75 ± 2.2% | 15.09 ± 12.3% | not timed | not timed | 301.31 ± 2.4% | | 0.99 | 1.29 | 19.87 |
| unicode/codepoints/any-all | 4382592 | 229.05 ± 1.7% | not timed | not timed | 226.45 ± 2.9% | 100.22 ± 2.6% | not timed | not timed | 229.46 ± 1.9% | | 1.00 | 1.01 | 2.29 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.51 ± 1.4% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 497.02 ± 2.5% | not timed | not timed | 495.23 ± 3.8% | 138.16 ± 1.6% | not timed | not timed | 499.99 ± 2.2% | | 0.99 | 1.00 | 3.60 |
| unicode/overlapping-words/ascii | 6156 | 35.61 ± 1.3% | not timed | not timed | 39.13 ± 1.6% | 3.98 ± 4.0% | not timed | not timed | 35.65 ± 3.2% | | 1.00 | 0.91 | 8.95 |
| unicode/overlapping-words/english | 6156 | 15.09 ± 4.4% | not timed | not timed | 1.98 ± 1.7% | 2.29 ± 2.3% | not timed | not timed | 13.80 ± 12.5% | | 1.09 | 7.61 | 6.60 |
| unicode/overlapping-words/russian | 5710 | 4.42 ± 25.3% | not timed | not timed | 1.93 ± 1.1% | 5.84 ± 10.4% | not timed | not timed | 4.25 ± 1.7% | | 1.04 | 2.29 | 0.76 |
| unicode/word/boundary-any-english | 450561 | 105.87 ± 1.6% | not timed | not timed | 73.62 ± 1.5% | 11.13 ± 21.2% | not timed | not timed | 105.46 ± 8.0% | | 1.00 | 1.44 | 9.51 |
| unicode/word/boundary-long-english | 3466 | 498.15 ± 2.4% | not timed | not timed | 489.90 ± 2.4% | 28.63 ± 5.1% | not timed | not timed | 499.29 ± 1.4% | | 1.00 | 1.02 | 17.40 |
| unicode/word/around-holmes-english | 27 | 27441.30 ± 1.5% | not timed | not timed | 25444.69 ± 2.4% | 19.32 ± 6.8% | not timed | not timed | 27458.99 ± 0.7% | | 1.00 | 1.08 | 1420.16 |
| wild/bibleref/long | 874 | 467.46 ± 0.7% | not timed | not timed | 472.23 ± 1.3% | 6.43 ± 20.5% | not timed | not timed | 467.42 ± 0.7% | | 1.00 | 0.99 | 72.74 |
| wild/bibleref/short | 30 | 22.94 ± 6.5% | not timed | not timed | 30.11 ± 1.8% | 13.40 ± 11.3% | not timed | not timed | 23.04 ± 12.1% | | 1.00 | 0.76 | 1.71 |
| wild/bibleref/line | 874 | 411.20 ± 1.4% | not timed | not timed | 217.75 ± 2.1% | 8.07 ± 1.7% | not timed | not timed | 411.28 ± 1.5% | | 1.00 | 1.89 | 50.96 |
| wild/caddy/caddy | 6 | 395.07 ± 5.1% | not timed | not timed | 228.94 ± 2.4% | 68.12 ± 15.0% | not timed | not timed | 403.22 ± 1.1% | | 0.98 | 1.73 | 5.80 |
| wild/dot-star-capture/rust-src-tools | 6 | 993.58 ± 1.1% | not timed | not timed | 282.64 ± 1.8% | 13.18 ± 1.7% | not timed | not timed | 994.13 ± 1.6% | | 1.00 | 3.52 | 75.37 |
| wild/ruff/noqa | 84 | 440.82 ± 1.5% | not timed | not timed | 437.21 ± 0.6% | 19.15 ± 3.8% | not timed | not timed | 439.29 ± 1.5% | | 1.00 | 1.01 | 23.01 |
| wild/ruff/unnecessary-coding-comment | 16 | 860.64 ± 1.8% | not timed | not timed | 571.67 ± 2.2% | 123.28 ± 13.0% | not timed | not timed | 860.02 ± 3.1% | | 1.00 | 1.51 | 6.98 |
| wild/ruff/string-quote-prefix | 2972 | 1280.21 ± 2.9% | not timed | not timed | 410.20 ± 1.6% | 264.99 ± 25.6% | not timed | not timed | 1280.61 ± 2.8% | | 1.00 | 3.12 | 4.83 |
| wild/ruff/space-around-operator | 1224378 | 200.73 ± 4.7% | not timed | not timed | 190.06 ± 3.3% | 16.34 ± 2.0% | not timed | not timed | 200.70 ± 2.8% | | 1.00 | 1.06 | 12.28 |
| wild/ruff/shebang | 282 | 885.01 ± 1.0% | not timed | not timed | 336.89 ± 2.4% | 101.13 ± 11.4% | not timed | not timed | 878.19 ± 1.2% | | 1.01 | 2.63 | 8.75 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13355.21 ± 5.6% | not timed | not timed | 14365.43 ± 2.2% | 6146.90 ± 1.1% | not timed | not timed | 13316.57 ± 7.6% | | 1.00 | 0.93 | 2.17 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12636.23 ± 10.3% | not timed | not timed | 13826.44 ± 1.4% | 5733.25 ± 2.1% | not timed | not timed | 12781.79 ± 2.0% | | 0.99 | 0.91 | 2.20 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 13048.18 ± 8.5% | not timed | not timed | 14197.69 ± 7.0% | 5877.39 ± 6.3% | not timed | not timed | 13051.60 ± 9.8% | | 1.00 | 0.92 | 2.22 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 11433.18 ± 2.1% | not timed | not timed | 14034.11 ± 1.6% | 6071.62 ± 1.5% | not timed | not timed | 11385.06 ± 1.5% | | 1.00 | 0.81 | 1.88 |
| wild/url/search | 234965 | 366.35 ± 4.1% | not timed | not timed | 56.49 ± 3.0% | 2.01 ± 1.0% | not timed | not timed | 368.63 ± 2.3% | | 0.99 | 6.48 | 182.70 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 27.2% | not timed | not timed | 0.01 ± 3.0% | 0.01 ± 34.2% | not timed | not timed | 0.02 ± 2.8% | | 0.97 | 3.23 | 4.11 |
| dictionary/compile/english-15 | 1 | 0.28 ± 2.8% | not timed | not timed | 0.06 ± 11.9% | 0.10 ± 7.5% | not timed | not timed | 0.28 ± 19.3% | | 1.02 | 4.41 | 2.90 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.18 ± 37.7% | not timed | not timed | 0.02 ± 6.7% | 30.02 ± 7.0% | not timed | not timed | 0.18 ± 22.7% | | 0.99 | 9.97 | 0.0059 |
| reported/i1095-word-repetition/ascii-compile | 1 | 33.70 ± 19.7% | not timed | not timed | 12.07 ± 2.5% | 53.49 ± 45.5% | not timed | not timed | 34.47 ± 11.5% | | 0.98 | 2.79 | 0.63 |
| reported/i787-keywords/compile | 1 | 33.35 ± 4.2% | not timed | not timed | 1.72 ± 2.8% | 16.46 ± 38.8% | not timed | not timed | 32.99 ± 3.5% | | 1.01 | 19.39 | 2.03 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 365.52 ± 6.3% | not timed | not timed | 120.21 ± 2.0% | 522.69 ± 31.4% | not timed | not timed | 366.40 ± 4.9% | | 1.00 | 3.04 | 0.70 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 47.14 ± 3.2% | not timed | not timed | 3.69 ± 2.1% | 39.83 ± 10.2% | not timed | not timed | 47.63 ± 3.5% | | 0.99 | 12.76 | 1.18 |
| unicode/compile/one-letter | 53 | 5.58 ± 17.0% | not timed | not timed | 4.62 ± 11.0% | 51.29 ± 7.9% | not timed | not timed | 5.72 ± 5.0% | | 0.98 | 1.21 | 0.11 |
| unicode/compile/fifty-letters | 1 | 0.82 ± 9.7% | not timed | not timed | 0.10 ± 5.0% | 54.29 ± 12.9% | not timed | not timed | 0.84 ± 11.8% | | 0.98 | 8.24 | 0.0152 |
| unicode/compile/fifty-letters-ascii | 1 | 181.08 ± 2.0% | not timed | not timed | 53.67 ± 3.5% | 186.57 ± 30.3% | not timed | not timed | 183.25 ± 26.9% | | 0.99 | 3.37 | 0.97 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 400.41 ± 28.2% | not timed | not timed | 39.17 ± 2.3% | 648.47 ± 28.3% | not timed | not timed | 402.39 ± 5.1% | | 1.00 | 10.22 | 0.62 |
| unicode/compile/match-every-line-ascii | 4 | 647.29 ± 6.9% | not timed | not timed | 145.66 ± 0.5% | 594.24 ± 25.7% | not timed | not timed | 664.60 ± 4.8% | | 0.97 | 4.44 | 1.09 |
| unicode/compile/negated-class-matches-codepoint | 1 | 339.45 ± 13.9% | not timed | not timed | 40.95 ± 1.0% | 1118.11 ± 24.6% | not timed | not timed | 340.85 ± 5.8% | | 1.00 | 8.29 | 0.30 |
| wild/bibleref/compile | 3 | 4.61 ± 14.6% | not timed | not timed | 1.74 ± 6.9% | 28.95 ± 8.9% | not timed | not timed | 4.95 ± 16.5% | | 0.93 | 2.65 | 0.16 |
| wild/url/compile | 1 | 0.55 ± 11.0% | not timed | not timed | 0.14 ± 1.4% | 0.38 ± 16.0% | not timed | not timed | 0.55 ± 12.5% | | 0.99 | 4.05 | 1.44 |

