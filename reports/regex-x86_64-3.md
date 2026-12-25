# bench-regex

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | AMD EPYC 7763 64-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51794278127 |
| Date | 2026-12-25 |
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
| literal: a word | 217 | 37885.79 ± 1.7% | 9460.71 ± 0.6% | 28.47 ± 0.4% | 31326.26 ± 0.5% | 8958.05 ± 11.4% | 10.93 ± 0.8% | 75.52 ± 0.9% | 37934.57 ± 3.9% | 4.00 | 1.00 | 1.21 | 4.23 |
| literal: a word that is not there | 0 | 54020.90 ± 2.1% | 8489.56 ± 0.5% | 28.41 ± 0.9% | 40046.53 ± 0.5% | 29967.11 ± 0.5% | 10.62 ± 0.1% | 71.46 ± 1.0% | 54865.60 ± 2.1% | 6.36 | 0.98 | 1.35 | 1.80 |
| literal: one of four words | 661 | 11726.71 ± 0.7% | 1372.23 ± 6.7% | 13.22 ± 0.4% | 8930.87 ± 0.4% | 19.20 ± 1.9% | 4.01 ± 1.0% | 6.04 ± 3.9% | 11662.18 ± 1.4% | 8.55 | 1.01 | 1.31 | 610.81 |
| literal: a word in any case | 217 | 33113.92 ± 1.5% | 1473.12 ± 2.6% | 20.17 ± 1.3% | 9214.24 ± 0.5% | 37.32 ± 0.3% | refused | differs | 32972.45 ± 2.0% | 22.48 | 1.00 | 3.59 | 887.40 |
| literal: an href attribute | 33 | 30045.77 ± 0.5% | 539.97 ± 0.1% | 25.77 ± 1.6% | 27327.66 ± 0.5% | 2060.82 ± 0.7% | 8.34 ± 6.0% | 63.21 ± 2.2% | 30574.73 ± 4.3% | 55.64 | 0.98 | 1.10 | 14.58 |
| literal: a word, second text | 123 | 38952.14 ± 2.1% | 3776.72 ± 1.4% | 28.11 ± 6.1% | 31944.11 ± 1.5% | 7211.75 ± 14.3% | 12.22 ± 0.7% | 64.52 ± 2.0% | 38878.76 ± 3.4% | 10.31 | 1.00 | 1.22 | 5.40 |
| class: two capitalized words | 1331 | 953.20 ± 5.5% | 528.22 ± 0.2% | 26.25 ± 6.1% | 504.75 ± 0.1% | 34.41 ± 12.0% | 9.47 ± 0.4% | 57.36 ± 0.4% | 950.73 ± 0.5% | 1.80 | 1.00 | 1.89 | 27.70 |
| class: a word that ends in ing | 3399 | 504.62 ± 0.1% | 503.97 ± 2.3% | 17.71 ± 4.2% | 473.02 ± 0.3% | 25.66 ± 1.0% | 5.38 ± 0.2% | 16.49 ± 1.1% | 504.51 ± 0.4% | 1.00 | 1.00 | 1.07 | 19.66 |
| class: a word in capitals | 2332 | 1316.61 ± 0.4% | 533.96 ± 0.7% | 27.79 ± 7.4% | 496.45 ± 0.9% | 36.64 ± 10.1% | 10.56 ± 0.8% | 77.67 ± 0.3% | 1312.30 ± 0.4% | 2.47 | 1.00 | 2.65 | 35.93 |
| class: a number | 8288 | 2249.24 ± 0.5% | 723.82 ± 0.8% | 27.45 ± 0.3% | 1440.50 ± 0.6% | 34.58 ± 13.3% | 0.34 ± 0.4% | 55.39 ± 0.5% | 2249.57 ± 8.9% | 3.11 | 1.00 | 1.56 | 65.04 |
| class: two capitalized words, second text | 5359 | 447.01 ± 0.1% | 449.43 ± 1.9% | 23.77 ± 0.4% | 416.18 ± 1.5% | 29.10 ± 9.7% | 10.83 ± 1.0% | 52.78 ± 2.1% | 446.89 ± 0.2% | 0.99 | 1.00 | 1.07 | 15.36 |
| other: a word between two words | 6104 | 716.53 ± 5.6% | 524.04 ± 0.1% | 23.35 ± 0.6% | 697.61 ± 0.1% | 97.58 ± 14.1% | 7.37 ± 0.5% | 57.87 ± 0.8% | 716.44 ± 0.2% | 1.37 | 1.00 | 1.03 | 7.34 |
| other: a number before a unit, second text | 1481 | 7314.46 ± 0.8% | 969.87 ± 0.4% | 26.79 ± 8.2% | 6435.39 ± 5.0% | 35.16 ± 10.3% | 11.26 ± 0.3% | 56.61 ± 6.8% | 7330.89 ± 1.0% | 7.54 | 1.00 | 1.14 | 208.03 |
| other: a heading's start tag | 110 | 18679.22 ± 10.4% | 653.08 ± 11.6% | 27.32 ± 8.2% | 2011.81 ± 2.2% | 1477.13 ± 4.7% | 10.17 ± 1.6% | 74.27 ± 0.5% | 18743.42 ± 1.0% | 28.60 | 1.00 | 9.28 | 12.65 |
| other: a whole word | 217 | 23766.04 ± 0.7% | 532.73 ± 0.1% | 26.44 ± 7.2% | 22757.90 ± 1.1% | 41.37 ± 4.2% | 9.54 ± 0.4% | 46.57 ± 0.8% | 23937.19 ± 3.4% | 44.61 | 0.99 | 1.04 | 574.42 |
| other: a line's first word, second text | 3716 | 2179.18 ± 10.3% | 521.31 ± 0.2% | 29.40 ± 1.9% | 1714.42 ± 6.2% | 53.32 ± 4.9% | refused | refused | 2213.72 ± 2.2% | 4.18 | 0.98 | 1.27 | 40.87 |
| other: fourteen octets before an x | 87 | 24627.81 ± 2.1% | 235.06 ± 2.2% | 7.01 ± 1.5% | 2989.13 ± 1.3% | 9.01 ± 0.6% | differs | 14.61 ± 0.1% | 24344.00 ± 5.5% | 104.77 | 1.01 | 8.24 | 2734.42 |
| other: a Greek word | 21815 | 443.90 ± 0.1% | 352.39 ± 0.2% | 36.20 ± 0.3% | 263.25 ± 1.0% | 45.00 ± 13.9% | differs | refused | 443.01 ± 0.7% | 1.26 | 1.00 | 1.69 | 9.86 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 26.84 ± 0.9% | 26.27 ± 0.3% | 0.88 ± 1.4% | 16.70 ± 1.2% | 2.33 ± 5.2% | differs | 3.62 ± 1.3% | 26.86 ± 0.2% | 1.02 | 1.00 | 1.61 | 11.54 |
| a UUID | 32895 | 22.43 ± 1.9% | 23.39 ± 0.4% | 0.70 ± 0.2% | 12.81 ± 2.6% | 2.44 ± 1.2% | 0.44 ± 1.2% | 3.05 ± 3.6% | 23.33 ± 5.7% | 0.96 | 0.96 | 1.75 | 9.21 |
| an IPv4 address | 33176 | 34.57 ± 15.9% | 34.61 ± 2.0% | 1.89 ± 4.0% | 23.40 ± 1.9% | 5.66 ± 3.2% | differs | 3.38 ± 2.6% | 34.06 ± 2.2% | 1.00 | 1.01 | 1.48 | 6.10 |
| a date and time | 32954 | 31.75 ± 0.5% | 31.72 ± 0.8% | 1.38 ± 1.8% | 17.86 ± 0.2% | 6.70 ± 15.1% | 0.77 ± 0.1% | 5.94 ± 7.4% | 31.67 ± 2.6% | 1.00 | 1.00 | 1.78 | 4.74 |
| a field path | 32606 | 29.24 ± 0.5% | 29.22 ± 0.4% | 0.97 ± 0.8% | 19.32 ± 0.5% | 2.91 ± 1.6% | differs | 2.45 ± 0.4% | 29.23 ± 0.8% | 1.00 | 1.00 | 1.51 | 10.04 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 8.73 ± 2.5% | 8.91 ± 3.8% | 8.93 ± 4.1% | 10.87 ± 0.9% | 4.74 ± 1.3% | 0.64 ± 0.5% | none | 8.69 ± 4.1% | 0.98 | 1.01 | 0.80 | 1.84 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 217.62 ± 0.2% | 218.00 ± 0.3% | 253.80 ± 0.3% | 79.65 ± 2.8% | 183.87 ± 2.0% | 573.01 ± 21.5% | 3548.27 ± 1.9% | 217.76 ± 0.7% | 1.00 | 1.00 | 2.73 | 1.18 |
| a UUID | 62 | 147.96 ± 8.6% | 147.90 ± 1.1% | 164.02 ± 2.3% | 46.41 ± 1.2% | 90.01 ± 1.5% | 215.64 ± 1.9% | 3879.17 ± 1.4% | 148.19 ± 0.8% | 1.00 | 1.00 | 3.19 | 1.64 |
| an IPv4 address | 29 | 378.99 ± 1.2% | 378.65 ± 1.0% | 508.90 ± 0.5% | 70.25 ± 1.1% | 113.50 ± 1.1% | 348.26 ± 16.9% | 6640.02 ± 11.7% | 379.66 ± 0.5% | 1.00 | 1.00 | 5.39 | 3.34 |
| a date and time | 56 | 279.03 ± 0.5% | 279.84 ± 0.2% | 342.20 ± 0.8% | 68.96 ± 3.2% | 122.20 ± 4.6% | 386.56 ± 0.6% | 3908.01 ± 1.1% | 278.73 ± 1.3% | 1.00 | 1.00 | 4.05 | 2.28 |
| a field path | 39 | 231.03 ± 0.6% | 231.52 ± 8.8% | 272.61 ± 0.3% | 74.97 ± 4.5% | 172.26 ± 8.3% | 634.31 ± 7.1% | 4418.52 ± 1.2% | 231.41 ± 0.3% | 1.00 | 1.00 | 3.08 | 1.34 |
| literal: a word | 7 | 563.25 ± 0.8% | 617.23 ± 0.7% | 1029.30 ± 1.9% | 474.36 ± 1.5% | 562.36 ± 3.3% | 1282.07 ± 4.1% | 24390.83 ± 0.9% | 565.34 ± 0.8% | 0.91 | 1.00 | 1.19 | 1.00 |
| literal: a word that is not there | 8 | 536.12 ± 1.7% | 601.33 ± 0.5% | 984.04 ± 0.5% | 438.41 ± 0.6% | 538.87 ± 7.6% | 1200.35 ± 0.9% | 23209.03 ± 1.1% | 533.11 ± 3.7% | 0.89 | 1.01 | 1.22 | 0.99 |
| literal: one of four words | 26 | 218.37 ± 0.6% | 348.06 ± 1.6% | 454.02 ± 2.3% | 41.47 ± 1.3% | 213.78 ± 2.1% | 479.50 ± 0.7% | 9692.40 ± 8.4% | 218.54 ± 0.9% | 0.63 | 1.00 | 5.27 | 1.02 |
| literal: a word in any case | 11 | 393.47 ± 0.6% | 420.24 ± 0.7% | 586.57 ± 2.8% | 14.68 ± 1.4% | 603.92 ± 2.2% | refused | 18052.38 ± 3.9% | 393.52 ± 10.0% | 0.94 | 1.00 | 26.80 | 0.65 |
| literal: an href attribute | 12 | 314.79 ± 0.4% | 329.86 ± 0.4% | 422.18 ± 0.8% | 37.52 ± 0.9% | 420.21 ± 1.6% | 934.77 ± 1.0% | 16828.06 ± 20.5% | 315.15 ± 0.6% | 0.95 | 1.00 | 8.39 | 0.75 |
| literal: a word, second text | 10 | 499.43 ± 3.5% | 556.45 ± 0.7% | 868.19 ± 1.2% | 421.19 ± 11.2% | 470.71 ± 2.1% | 1039.20 ± 1.5% | 19859.97 ± 2.0% | 502.33 ± 1.1% | 0.90 | 0.99 | 1.19 | 1.06 |
| class: two capitalized words | 23 | 426.47 ± 0.9% | 447.90 ± 8.6% | 642.18 ± 4.5% | 94.36 ± 1.3% | 447.88 ± 2.7% | 994.16 ± 3.5% | 6061.08 ± 6.6% | 425.63 ± 5.4% | 0.95 | 1.00 | 4.52 | 0.95 |
| class: a word that ends in ing | 9 | 518.43 ± 1.1% | 599.61 ± 0.4% | 969.46 ± 0.9% | 115.70 ± 1.4% | 621.61 ± 2.5% | 1413.04 ± 13.4% | 14511.52 ± 4.1% | 517.58 ± 0.5% | 0.86 | 1.00 | 4.48 | 0.83 |
| class: a word in capitals | 16 | 488.85 ± 0.9% | 526.33 ± 0.1% | 798.80 ± 1.8% | 123.60 ± 0.9% | 653.31 ± 3.3% | 1393.78 ± 0.6% | 8143.23 ± 0.7% | 488.59 ± 0.9% | 0.93 | 1.00 | 3.95 | 0.75 |
| class: a number | 6 | 610.34 ± 1.0% | 670.79 ± 17.3% | 1167.04 ± 0.9% | 36.81 ± 4.9% | 1174.85 ± 7.1% | 2335.38 ± 19.1% | 19777.58 ± 1.0% | 609.73 ± 17.5% | 0.91 | 1.00 | 16.58 | 0.52 |
| class: two capitalized words, second text | 23 | 429.20 ± 4.2% | 454.10 ± 8.4% | 639.38 ± 3.4% | 93.54 ± 0.4% | 443.94 ± 2.7% | 988.07 ± 1.6% | 6051.75 ± 16.8% | 419.28 ± 2.4% | 0.95 | 1.02 | 4.59 | 0.97 |
| other: a word between two words | 13 | 489.40 ± 0.5% | 517.18 ± 17.4% | 773.96 ± 0.3% | 120.98 ± 1.1% | 428.72 ± 1.7% | 1012.02 ± 0.8% | 12387.49 ± 1.2% | 490.88 ± 1.0% | 0.95 | 1.00 | 4.05 | 1.14 |
| other: a number before a unit, second text | 15 | 384.29 ± 2.4% | 445.53 ± 2.9% | 627.18 ± 2.9% | 32.79 ± 11.2% | 519.46 ± 5.0% | 1126.82 ± 3.7% | 12486.04 ± 0.5% | 393.91 ± 3.2% | 0.86 | 0.98 | 11.72 | 0.74 |
| other: a heading's start tag | 13 | 326.41 ± 0.3% | 336.59 ± 0.3% | 434.03 ± 0.4% | 35.38 ± 0.9% | 512.38 ± 1.7% | 1079.96 ± 0.3% | 14899.00 ± 0.6% | 326.23 ± 21.7% | 0.97 | 1.00 | 9.23 | 0.64 |
| other: a whole word | 11 | 501.13 ± 16.4% | 536.94 ± 8.1% | 820.39 ± 7.9% | 109.83 ± 2.0% | 495.84 ± 2.3% | 1049.04 ± 4.5% | 19175.97 ± 2.4% | 503.07 ± 0.7% | 0.93 | 1.00 | 4.56 | 1.01 |
| other: a line's first word, second text | 17 | 482.37 ± 16.1% | 527.77 ± 0.3% | 796.92 ± 0.2% | 113.71 ± 0.3% | 586.08 ± 5.7% | refused | refused | 484.62 ± 12.9% | 0.91 | 1.00 | 4.24 | 0.82 |
| other: fourteen octets before an x | 16 | 81.18 ± 0.3% | 115.99 ± 0.3% | 129.70 ± 0.3% | 14.02 ± 0.1% | 390.59 ± 2.5% | 475.76 ± 0.9% | 11828.18 ± 31.4% | 81.01 ± 0.4% | 0.70 | 1.00 | 5.79 | 0.21 |
| other: a Greek word | 8 | 420.79 ± 1.0% | 582.31 ± 0.4% | 951.57 ± 1.2% | 46.03 ± 11.7% | 1150.26 ± 3.5% | 2178.29 ± 0.9% | refused | 422.47 ± 0.6% | 0.72 | 1.00 | 9.14 | 0.37 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 39182.82 ± 1.2% | not timed | not timed | 27058.13 ± 1.8% | 1847.22 ± 24.9% | not timed | not timed | 39226.57 ± 10.0% | | 1.00 | 1.45 | 21.21 |
| 01-literal/sherlock-casei-en | 522 | 36008.28 ± 0.9% | not timed | not timed | 7074.66 ± 0.2% | 23.95 ± 12.1% | not timed | not timed | 35673.34 ± 3.1% | | 1.01 | 5.09 | 1503.58 |
| 01-literal/sherlock-ru | 724 | 39498.46 ± 2.3% | not timed | not timed | 27518.13 ± 1.5% | 1067.04 ± 8.0% | not timed | not timed | 39155.28 ± 7.0% | | 1.01 | 1.44 | 37.02 |
| 01-literal/sherlock-casei-ru | 746 | 9386.62 ± 0.3% | not timed | not timed | 5516.72 ± 0.6% | 30.43 ± 1.3% | not timed | not timed | 9344.68 ± 1.3% | | 1.00 | 1.70 | 308.43 |
| 01-literal/sherlock-zh | 30 | 45134.31 ± 1.1% | not timed | not timed | 36742.38 ± 0.7% | 1266.03 ± 0.9% | not timed | not timed | 45351.67 ± 0.5% | | 1.00 | 1.23 | 35.65 |
| 02-literal-alternate/sherlock-en | 714 | 10296.51 ± 1.7% | not timed | not timed | 8912.14 ± 1.0% | 14.63 ± 5.2% | not timed | not timed | 10330.97 ± 0.4% | | 1.00 | 1.16 | 703.96 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2088.92 ± 1.5% | not timed | not timed | 1813.87 ± 5.7% | 8.92 ± 2.3% | not timed | not timed | 2090.94 ± 0.6% | | 1.00 | 1.15 | 234.13 |
| 02-literal-alternate/sherlock-ru | 899 | 7894.96 ± 0.4% | not timed | not timed | 4259.88 ± 0.3% | 19.52 ± 0.4% | not timed | not timed | 7892.00 ± 6.4% | | 1.00 | 1.85 | 404.37 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2069.38 ± 0.4% | not timed | not timed | 1043.92 ± 0.5% | 8.53 ± 8.1% | not timed | not timed | 2068.71 ± 0.4% | | 1.00 | 1.98 | 242.57 |
| 02-literal-alternate/sherlock-zh | 207 | 14593.31 ± 0.6% | not timed | not timed | 10409.60 ± 0.2% | 27.16 ± 1.2% | not timed | not timed | 14585.03 ± 0.2% | | 1.00 | 1.40 | 537.33 |
| 03-date/ascii | 111817 | 112.29 ± 0.4% | not timed | not timed | 84.50 ± 7.0% | 0.18 ± 0.8% | not timed | not timed | 112.28 ± 1.7% | | 1.00 | 1.33 | 624.44 |
| 04-ruff-noqa/real | 84 | 432.98 ± 1.9% | not timed | not timed | 435.04 ± 0.4% | 14.65 ± 1.7% | not timed | not timed | 436.83 ± 1.8% | | 0.99 | 1.00 | 29.55 |
| 04-ruff-noqa/tweaked | 44 | 742.66 ± 1.6% | not timed | not timed | 421.47 ± 0.3% | 292.11 ± 2.5% | not timed | not timed | 743.27 ± 25.3% | | 1.00 | 1.76 | 2.54 |
| 05-lexer-veryl/single | 124800 | 3.57 ± 15.1% | not timed | not timed | 4.19 ± 12.6% | 0.21 ± 7.5% | not timed | not timed | 3.61 ± 14.9% | | 0.99 | 0.85 | 17.09 |
| 06-cloud-flare-redos/original | 107 | 385.65 ± 0.5% | not timed | not timed | 191.80 ± 0.4% | 20.43 ± 0.3% | not timed | not timed | 386.90 ± 1.2% | | 1.00 | 2.01 | 18.88 |
| 06-cloud-flare-redos/simplified-short | 102 | 355.30 ± 0.6% | not timed | not timed | 192.43 ± 0.1% | 21.78 ± 1.4% | not timed | not timed | 364.20 ± 0.7% | | 0.98 | 1.85 | 16.31 |
| 06-cloud-flare-redos/simplified-long | 10000 | 511.85 ± 0.1% | not timed | not timed | 211.80 ± 0.1% | 24.09 ± 30.2% | not timed | not timed | 511.58 ± 1.0% | | 1.00 | 2.42 | 21.25 |
| 07-unicode-character-data/parse-line | 558784 | 208.76 ± 2.1% | not timed | not timed | 163.99 ± 0.5% | 36.32 ± 32.4% | not timed | not timed | 208.96 ± 2.1% | | 1.00 | 1.27 | 5.75 |
| 08-words/all-english | 56691 | 107.97 ± 0.8% | not timed | not timed | 74.24 ± 0.5% | 9.98 ± 37.1% | not timed | not timed | 99.42 ± 0.6% | | 1.09 | 1.45 | 10.82 |
| 08-words/long-english | 839 | 538.99 ± 0.2% | not timed | not timed | 514.83 ± 1.1% | 26.64 ± 25.4% | not timed | not timed | 538.44 ± 0.2% | | 1.00 | 1.05 | 20.24 |
| 09-aws-keys/full | 0 | 952.29 ± 0.2% | not timed | not timed | 457.68 ± 14.7% | 50.68 ± 7.4% | not timed | not timed | 950.47 ± 0.2% | | 1.00 | 2.08 | 18.79 |
| 09-aws-keys/quick | 0 | 994.72 ± 1.4% | not timed | not timed | 805.48 ± 0.2% | 331.80 ± 0.4% | not timed | not timed | 994.98 ± 0.3% | | 1.00 | 1.23 | 3.00 |
| 10-bounded-repeat/letters-en | 1833 | 487.27 ± 0.4% | not timed | not timed | 432.11 ± 0.5% | 16.92 ± 2.4% | not timed | not timed | 486.64 ± 1.3% | | 1.00 | 1.13 | 28.80 |
| 10-bounded-repeat/letters-ru | 3475 | 430.72 ± 1.3% | not timed | not timed | 408.07 ± 0.3% | 19.69 ± 12.1% | not timed | not timed | 431.13 ± 1.6% | | 1.00 | 1.06 | 21.87 |
| 10-bounded-repeat/context | 53 | 89.50 ± 7.4% | not timed | not timed | 55.78 ± 0.9% | 16.87 ± 1.7% | not timed | not timed | 87.58 ± 2.2% | | 1.02 | 1.60 | 5.31 |
| 10-bounded-repeat/capitals | 11 | 559.56 ± 7.9% | not timed | not timed | 532.12 ± 0.2% | 30.79 ± 0.5% | not timed | not timed | 559.23 ± 8.1% | | 1.00 | 1.05 | 18.18 |
| 11-unstructured-to-json/extract | 600 | 59.29 ± 0.5% | not timed | not timed | 56.95 ± 1.0% | 40.72 ± 1.3% | not timed | not timed | 59.03 ± 1.3% | | 1.00 | 1.04 | 1.46 |
| 12-dictionary/single | 1 | 463.49 ± 1.8% | not timed | not timed | 443.32 ± 0.6% | 0.33 ± 0.8% | not timed | not timed | 462.98 ± 1.6% | | 1.00 | 1.05 | 1418.93 |
| 14-quadratic/1x | 100 | 22.51 ± 6.1% | not timed | not timed | 9.12 ± 1.1% | 0.79 ± 21.6% | not timed | not timed | 22.55 ± 0.6% | | 1.00 | 2.47 | 28.45 |
| 14-quadratic/2x | 200 | 20.34 ± 1.3% | not timed | not timed | 4.92 ± 0.2% | 0.43 ± 1.5% | not timed | not timed | 20.33 ± 0.7% | | 1.00 | 4.14 | 47.36 |
| 14-quadratic/10x | 1000 | 11.75 ± 1.5% | not timed | not timed | 1.05 ± 0.5% | 0.09 ± 1.5% | not timed | not timed | 11.73 ± 3.5% | | 1.00 | 11.17 | 127.33 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 0.99 ± 2.1% | not timed | not timed | 0.39 ± 1.5% | 0.48 ± 9.3% | not timed | not timed | 0.99 ± 2.5% | | 1.00 | 2.56 | 2.08 |
| 04-ruff-noqa/compile-real | 1 | 104.05 ± 1.5% | not timed | not timed | 12.98 ± 2.3% | 122.18 ± 3.9% | not timed | not timed | 104.79 ± 0.6% | | 0.99 | 8.02 | 0.85 |
| 05-lexer-veryl/compile-single | 1 | 12.23 ± 0.9% | not timed | not timed | 2.37 ± 0.5% | 5.91 ± 1.9% | not timed | not timed | 12.20 ± 1.3% | | 1.00 | 5.16 | 2.07 |
| 07-unicode-character-data/compile | 1 | 110.47 ± 0.5% | not timed | not timed | 24.34 ± 0.8% | 32.63 ± 3.3% | not timed | not timed | 110.26 ± 2.7% | | 1.00 | 4.54 | 3.39 |
| 09-aws-keys/compile-full | 1 | 44.88 ± 0.6% | not timed | not timed | 7.36 ± 2.1% | 20.54 ± 3.3% | not timed | not timed | 44.80 ± 1.0% | | 1.00 | 6.10 | 2.18 |
| 09-aws-keys/compile-quick | 1 | 161.36 ± 1.2% | not timed | not timed | 45.27 ± 4.1% | 118.23 ± 15.5% | not timed | not timed | 161.12 ± 1.6% | | 1.00 | 3.56 | 1.36 |
| 10-bounded-repeat/compile-context | 1 | 50.80 ± 9.4% | not timed | not timed | 11.59 ± 17.0% | 15.43 ± 3.3% | not timed | not timed | 50.48 ± 0.4% | | 1.01 | 4.38 | 3.29 |
| 10-bounded-repeat/compile-capitals | 1 | 69.94 ± 2.5% | not timed | not timed | 8.91 ± 0.2% | 22.42 ± 23.8% | not timed | not timed | 69.10 ± 8.7% | | 1.01 | 7.85 | 3.12 |
| 11-unstructured-to-json/compile | 1 | 163.25 ± 4.5% | not timed | not timed | 35.47 ± 3.4% | 58.19 ± 6.9% | not timed | not timed | 163.36 ± 3.6% | | 1.00 | 4.60 | 2.81 |
| 12-dictionary/compile-single | 1 | 0.28 ± 3.9% | not timed | not timed | 0.07 ± 25.6% | 0.09 ± 17.9% | not timed | not timed | 0.28 ± 2.4% | | 0.99 | 4.07 | 3.30 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 5.40 ± 1.0% | not timed | not timed | 5.70 ± 6.5% | 0.50 ± 18.6% | not timed | not timed | 5.42 ± 0.4% | | 1.00 | 0.95 | 10.71 |
| dictionary/search/english-10 | 690 | 360.21 ± 15.9% | not timed | not timed | 108.66 ± 5.1% | 0.00 ± 0.6% | not timed | not timed | 334.32 ± 20.5% | | 1.08 | 3.32 | 76537.53 |
| dictionary/search/english-15 | 15 | 461.96 ± 1.7% | not timed | not timed | 440.30 ± 0.6% | 0.27 ± 2.1% | not timed | not timed | 463.60 ± 1.6% | | 1.00 | 1.05 | 1690.38 |
| folly/awyer-inn-busted | 1 | 19808.37 ± 3.7% | not timed | not timed | 110.85 ± 0.2% | 37.34 ± 0.9% | not timed | not timed | 19836.85 ± 4.2% | | 1.00 | 178.70 | 530.53 |
| folly/literal-never-match-rare | 0 | 55169.97 ± 3.2% | not timed | not timed | 40331.73 ± 1.0% | 56129.71 ± 1.7% | not timed | not timed | 55353.58 ± 3.1% | | 1.00 | 1.37 | 0.98 |
| folly/literal-never-match-frequent | 0 | 20335.89 ± 0.7% | not timed | not timed | 39509.42 ± 2.9% | 2085.77 ± 0.2% | not timed | not timed | 20248.10 ± 0.7% | | 1.00 | 0.51 | 9.75 |
| folly/literal-never-match-tricksy | 1 | 22617.98 ± 0.4% | not timed | not timed | 4778.00 ± 1.0% | 1510.15 ± 1.4% | not timed | not timed | 20003.60 ± 0.6% | | 1.13 | 4.73 | 14.98 |
| grep/every-line | 239963 | 1210.65 ± 0.6% | not timed | not timed | 795.37 ± 0.7% | 307.62 ± 35.1% | not timed | not timed | 1213.92 ± 1.9% | | 1.00 | 1.52 | 3.94 |
| grep/long-words-ascii | 5073 | 504.13 ± 18.6% | not timed | not timed | 414.42 ± 0.9% | 37.94 ± 7.0% | not timed | not timed | 504.04 ± 0.7% | | 1.00 | 1.22 | 13.29 |
| imported/leipzig/twain | 811 | 42579.33 ± 29.4% | not timed | not timed | 34644.58 ± 7.6% | 9582.38 ± 6.2% | not timed | not timed | 40236.77 ± 11.1% | | 1.06 | 1.23 | 4.44 |
| imported/leipzig/twain-insensitive | 965 | 14855.70 ± 0.5% | not timed | not timed | 11129.73 ± 0.6% | 25.19 ± 2.1% | not timed | not timed | 14808.05 ± 1.8% | | 1.00 | 1.33 | 589.65 |
| imported/leipzig/shing | 1540 | 22319.78 ± 5.9% | not timed | not timed | 18848.30 ± 8.6% | 29.85 ± 2.5% | not timed | not timed | 22416.92 ± 7.7% | | 1.00 | 1.18 | 747.77 |
| imported/leipzig/huck-saw | 262 | 20688.84 ± 1.6% | not timed | not timed | 15675.57 ± 1.3% | 26.95 ± 3.7% | not timed | not timed | 20664.69 ± 1.5% | | 1.00 | 1.32 | 767.54 |
| imported/leipzig/word-ending-nn | 262 | 532.76 ± 0.9% | not timed | not timed | 531.73 ± 0.8% | 21.22 ± 2.2% | not timed | not timed | 533.39 ± 0.2% | | 1.00 | 1.00 | 25.11 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9441.38 ± 1.5% | not timed | not timed | 3315.68 ± 1.8% | 9.66 ± 1.1% | not timed | not timed | 9481.82 ± 1.6% | | 1.00 | 2.85 | 977.44 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 17058.78 ± 1.2% | not timed | not timed | 14277.21 ± 0.2% | 14.49 ± 2.7% | not timed | not timed | 16898.97 ± 1.9% | | 1.01 | 1.19 | 1177.26 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4909.24 ± 1.7% | not timed | not timed | 705.05 ± 0.4% | 8.78 ± 1.0% | not timed | not timed | 4948.41 ± 0.6% | | 0.99 | 6.96 | 559.03 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 14245.96 ± 4.6% | not timed | not timed | 530.60 ± 1.1% | 9.29 ± 1.3% | not timed | not timed | 14434.43 ± 4.4% | | 0.99 | 26.85 | 1533.69 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 14052.73 ± 1.4% | not timed | not timed | 530.75 ± 0.6% | 7.83 ± 1.1% | not timed | not timed | 14048.81 ± 1.0% | | 1.00 | 26.48 | 1795.73 |
| imported/leipzig/tom-river | 2 | 10888.39 ± 1.0% | not timed | not timed | 11129.38 ± 0.5% | 26.55 ± 3.4% | not timed | not timed | 10856.49 ± 1.2% | | 1.00 | 0.98 | 410.12 |
| imported/leipzig/ing | 78424 | 522.63 ± 0.7% | not timed | not timed | 491.45 ± 0.5% | 23.27 ± 4.3% | not timed | not timed | 507.08 ± 1.7% | | 1.03 | 1.06 | 22.46 |
| imported/leipzig/ing-whitespace | 55248 | 1555.22 ± 2.9% | not timed | not timed | 1880.60 ± 13.0% | 17.30 ± 3.7% | not timed | not timed | 1554.75 ± 9.1% | | 1.00 | 0.83 | 89.90 |
| imported/leipzig/awyer-inn | 209 | 9041.91 ± 1.6% | not timed | not timed | 11478.76 ± 0.5% | 18.98 ± 1.3% | not timed | not timed | 9030.51 ± 6.2% | | 1.00 | 0.79 | 476.30 |
| imported/leipzig/quotes-bounded | 8886 | 2037.79 ± 0.9% | not timed | not timed | 2837.41 ± 1.8% | 31.81 ± 0.6% | not timed | not timed | 2040.25 ± 0.6% | | 1.00 | 0.72 | 64.06 |
| imported/leipzig/non-ascii-alternate | 2 | 29655.60 ± 6.1% | not timed | not timed | 16440.62 ± 0.8% | 42.59 ± 0.5% | not timed | not timed | 30151.87 ± 5.1% | | 0.98 | 1.80 | 696.28 |
| imported/leipzig/math-symbols | 69 | 2130.48 ± 0.6% | not timed | not timed | 532.49 ± 0.3% | 31.30 ± 0.3% | not timed | not timed | 2127.01 ± 0.4% | | 1.00 | 4.00 | 68.06 |
| imported/leipzig/bounded-strings-ending-z | 0 | 534.70 ± 2.1% | not timed | not timed | 532.54 ± 0.8% | 19.69 ± 2.5% | not timed | not timed | 534.34 ± 0.2% | | 1.00 | 1.00 | 27.15 |
| imported/lh3lh3-reb/uri | 17549 | 760.26 ± 0.6% | not timed | not timed | 895.15 ± 0.2% | 22.60 ± 3.1% | not timed | not timed | 760.63 ± 0.6% | | 1.00 | 0.85 | 33.63 |
| imported/lh3lh3-reb/email | 15057 | 1195.88 ± 0.4% | not timed | not timed | 924.80 ± 1.4% | 25.76 ± 3.3% | not timed | not timed | 1195.26 ± 1.1% | | 1.00 | 1.29 | 46.42 |
| imported/lh3lh3-reb/date | 668 | 968.50 ± 0.4% | not timed | not timed | 819.73 ± 0.5% | 43.58 ± 3.3% | not timed | not timed | 967.58 ± 0.3% | | 1.00 | 1.18 | 22.22 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 637.40 ± 0.4% | not timed | not timed | 372.03 ± 0.7% | 12.81 ± 1.2% | not timed | not timed | 636.32 ± 0.5% | | 1.00 | 1.71 | 49.76 |
| imported/mariomka/email | 92 | 29089.32 ± 6.3% | not timed | not timed | 43281.04 ± 2.0% | 28.31 ± 0.4% | not timed | not timed | 30411.06 ± 5.5% | | 0.96 | 0.67 | 1027.51 |
| imported/mariomka/uri | 5301 | 5355.50 ± 1.1% | not timed | not timed | 6584.25 ± 0.4% | 28.41 ± 9.0% | not timed | not timed | 5380.32 ± 0.9% | | 1.00 | 0.81 | 188.53 |
| imported/mariomka/ip | 5 | 2163.36 ± 2.4% | not timed | not timed | 2042.42 ± 0.3% | 17.53 ± 6.2% | not timed | not timed | 2164.74 ± 2.9% | | 1.00 | 1.06 | 123.41 |
| imported/rsc/no-exponential | 0 | 634.02 ± 7.5% | not timed | not timed | 331.12 ± 1.1% | 19.51 ± 13.8% | not timed | not timed | 640.58 ± 1.5% | | 0.99 | 1.91 | 32.49 |
| imported/rsc/literal | 1 | 2069.91 ± 5.6% | not timed | not timed | 1681.81 ± 0.8% | 164.48 ± 12.9% | not timed | not timed | 2047.61 ± 6.0% | | 1.01 | 1.23 | 12.58 |
| imported/rsc/not-literal | 2 | 830.43 ± 6.8% | not timed | not timed | 721.68 ± 0.8% | 41.08 ± 3.8% | not timed | not timed | 831.11 ± 0.3% | | 1.00 | 1.15 | 20.22 |
| imported/rsc/match-class | 1 | 1553.36 ± 1.2% | not timed | not timed | 1549.17 ± 1.3% | 49.61 ± 37.2% | not timed | not timed | 1561.44 ± 0.3% | | 0.99 | 1.00 | 31.31 |
| imported/rsc/match-class-in-range | 1 | 1561.73 ± 2.4% | not timed | not timed | 2650.39 ± 16.7% | 51.10 ± 12.9% | not timed | not timed | 1557.41 ± 12.1% | | 1.00 | 0.59 | 30.56 |
| imported/rsc/match-class-unicode | 1 | 490.68 ± 0.3% | not timed | not timed | 454.01 ± 8.9% | 61.60 ± 1.5% | not timed | not timed | 488.88 ± 0.5% | | 1.00 | 1.08 | 7.97 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1152.40 ± 4.1% | not timed | not timed | 897.75 ± 0.1% | 206.39 ± 1.7% | not timed | not timed | 1141.11 ± 46.5% | | 1.01 | 1.28 | 5.58 |
| imported/rsc/anchored-literal-long-non-match | 0 | 17141.60 ± 5.8% | not timed | not timed | 13465.94 ± 0.4% | 3092.09 ± 1.3% | not timed | not timed | 17158.91 ± 0.7% | | 1.00 | 1.27 | 5.54 |
| imported/rsc/anchored-literal-short-match | 4 | 631.44 ± 2.3% | not timed | not timed | 515.17 ± 0.8% | 79.62 ± 20.3% | not timed | not timed | 639.52 ± 1.5% | | 0.99 | 1.23 | 7.93 |
| imported/rsc/anchored-literal-long-match | 4 | 9568.55 ± 4.4% | not timed | not timed | 7006.12 ± 0.3% | 1174.64 ± 8.7% | not timed | not timed | 9602.80 ± 0.7% | | 1.00 | 1.37 | 8.15 |
| imported/rsc/one-pass-short | 17 | 411.37 ± 2.2% | not timed | not timed | 217.23 ± 6.7% | 26.60 ± 10.7% | not timed | not timed | 406.41 ± 5.8% | | 1.01 | 1.89 | 15.46 |
| imported/rsc/one-pass-short-not | 17 | 258.56 ± 1.7% | not timed | not timed | 230.13 ± 7.9% | 24.45 ± 14.4% | not timed | not timed | 261.73 ± 20.9% | | 0.99 | 1.12 | 10.58 |
| imported/rsc/one-pass-long-prefix | 26 | 385.42 ± 18.1% | not timed | not timed | 282.05 ± 0.9% | 77.87 ± 12.8% | not timed | not timed | 378.77 ± 5.6% | | 1.02 | 1.37 | 4.95 |
| imported/rsc/one-pass-long-prefix-not | 26 | 386.22 ± 5.1% | not timed | not timed | 282.60 ± 1.3% | 64.12 ± 21.8% | not timed | not timed | 384.77 ± 2.0% | | 1.00 | 1.37 | 6.02 |
| imported/rsc/long-needle1 | 31 | 54112.07 ± 1.4% | not timed | not timed | 39927.14 ± 0.3% | 3.32 ± 1.0% | not timed | not timed | 54268.94 ± 1.4% | | 1.00 | 1.36 | 16312.76 |
| imported/rsc/long-needle2 | 31 | 56492.97 ± 1.0% | not timed | not timed | 172.03 ± 0.5% | 3.32 ± 11.0% | not timed | not timed | 56428.71 ± 14.7% | | 1.00 | 328.40 | 17022.25 |
| imported/rsc/easy0-32 | 26 | 1433.19 ± 0.1% | not timed | not timed | 1340.07 ± 14.8% | 123.25 ± 14.6% | not timed | not timed | 1416.70 ± 7.8% | | 1.01 | 1.07 | 11.63 |
| imported/rsc/easy0-1k | 26 | 16713.33 ± 0.8% | not timed | not timed | 15830.64 ± 11.9% | 1830.65 ± 10.0% | not timed | not timed | 16671.98 ± 25.3% | | 1.00 | 1.06 | 9.13 |
| imported/rsc/easy0-32k | 26 | 53542.99 ± 0.8% | not timed | not timed | 38577.82 ± 0.2% | 20733.64 ± 35.6% | not timed | not timed | 53541.90 ± 2.0% | | 1.00 | 1.39 | 2.58 |
| imported/rsc/easy0-1mb | 26 | 56368.52 ± 4.5% | not timed | not timed | 40140.16 ± 2.8% | 56098.59 ± 19.0% | not timed | not timed | 56350.37 ± 2.7% | | 1.00 | 1.40 | 1.00 |
| imported/rsc/easy1-32 | 19 | 707.24 ± 7.2% | not timed | not timed | 644.26 ± 0.3% | 114.70 ± 21.2% | not timed | not timed | 717.51 ± 1.6% | | 0.99 | 1.10 | 6.17 |
| imported/rsc/easy1-1k | 19 | 14504.11 ± 7.9% | not timed | not timed | 13145.11 ± 9.8% | 1881.39 ± 12.3% | not timed | not timed | 14549.32 ± 0.9% | | 1.00 | 1.10 | 7.71 |
| imported/rsc/easy1-32k | 19 | 454763.91 ± 0.8% | not timed | not timed | 415523.80 ± 1.6% | 22588.92 ± 13.8% | not timed | not timed | 457438.00 ± 14.9% | | 0.99 | 1.09 | 20.13 |
| imported/rsc/easy1-1mb | 19 | 14572974.29 ± 0.9% | not timed | not timed | 13327871.53 ± 0.4% | 55176.49 ± 1.6% | not timed | not timed | 14762515.08 ± 1.3% | | 0.99 | 1.09 | 264.12 |
| imported/rsc/medium-32 | 27 | 677.52 ± 2.0% | not timed | not timed | 625.65 ± 0.6% | 59.10 ± 11.6% | not timed | not timed | 681.04 ± 0.9% | | 0.99 | 1.08 | 11.46 |
| imported/rsc/medium-1k | 27 | 11919.90 ± 1.0% | not timed | not timed | 11164.49 ± 0.3% | 60.91 ± 2.5% | not timed | not timed | 11895.16 ± 1.8% | | 1.00 | 1.07 | 195.70 |
| imported/rsc/medium-32k | 27 | 375233.85 ± 1.6% | not timed | not timed | 348777.69 ± 0.5% | 41.22 ± 1.1% | not timed | not timed | 376903.00 ± 0.4% | | 1.00 | 1.08 | 9102.14 |
| imported/rsc/medium-1mb | 27 | 12040233.24 ± 0.6% | not timed | not timed | 11118522.09 ± 0.9% | 41.44 ± 1.2% | not timed | not timed | 12144715.87 ± 0.8% | | 0.99 | 1.08 | 290560.85 |
| imported/rsc/hard-32 | 58 | 372.35 ± 2.7% | not timed | not timed | 341.09 ± 28.7% | 40.45 ± 13.8% | not timed | not timed | 372.27 ± 1.3% | | 1.00 | 1.09 | 9.21 |
| imported/rsc/hard-1k | 27 | 11439.83 ± 1.5% | not timed | not timed | 10983.45 ± 1.4% | 32.53 ± 2.6% | not timed | not timed | 11454.81 ± 1.7% | | 1.00 | 1.04 | 351.72 |
| imported/rsc/hard-32k | 27 | 361847.78 ± 1.0% | not timed | not timed | 347297.85 ± 12.8% | 25.60 ± 0.4% | not timed | not timed | 362924.26 ± 0.5% | | 1.00 | 1.04 | 14136.38 |
| imported/rsc/hard-1mb | 51 | 7287084.28 ± 0.6% | not timed | not timed | 6759687.64 ± 7.1% | 25.68 ± 0.2% | not timed | not timed | 7328031.93 ± 0.6% | | 0.99 | 1.08 | 283811.79 |
| imported/rsc/reallyhard0-32 | 58 | 246.90 ± 1.9% | not timed | not timed | 215.30 ± 0.4% | 40.23 ± 6.4% | not timed | not timed | 247.83 ± 0.4% | | 1.00 | 1.15 | 6.14 |
| imported/rsc/reallyhard0-1k | 27 | 516.92 ± 0.2% | not timed | not timed | 512.17 ± 0.8% | 31.26 ± 0.3% | not timed | not timed | 516.85 ± 2.0% | | 1.00 | 1.01 | 16.54 |
| imported/rsc/reallyhard0-32k | 27 | 533.09 ± 0.3% | not timed | not timed | 531.72 ± 0.6% | 25.45 ± 1.4% | not timed | not timed | 533.39 ± 0.2% | | 1.00 | 1.00 | 20.95 |
| imported/rsc/reallyhard0-1mb | 51 | 533.50 ± 0.2% | not timed | not timed | 533.55 ± 0.1% | 25.64 ± 0.7% | not timed | not timed | 533.42 ± 1.5% | | 1.00 | 1.00 | 20.80 |
| imported/rsc/reallyreallyhard0-32 | 47 | 281.77 ± 3.5% | not timed | not timed | 182.70 ± 0.4% | 49.63 ± 29.6% | not timed | not timed | 281.42 ± 2.4% | | 1.00 | 1.54 | 5.68 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6415.59 ± 0.4% | not timed | not timed | 6453.50 ± 0.5% | 28.20 ± 0.3% | not timed | not timed | 6401.17 ± 33.5% | | 1.00 | 0.99 | 227.51 |
| imported/rsc/reallyreallyhard0-32k | 16 | 41472.89 ± 23.8% | not timed | not timed | 32489.16 ± 0.3% | 21.00 ± 1.3% | not timed | not timed | 45319.62 ± 0.1% | | 0.92 | 1.28 | 1974.86 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 54164.30 ± 1.6% | not timed | not timed | 39188.32 ± 1.8% | 20.94 ± 0.3% | not timed | not timed | 53592.83 ± 10.0% | | 1.01 | 1.38 | 2586.98 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 272.05 ± 16.4% | not timed | not timed | 190.20 ± 19.5% | 50.33 ± 2.3% | not timed | not timed | 273.62 ± 4.0% | | 0.99 | 1.43 | 5.41 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5176.27 ± 11.4% | not timed | not timed | 6592.43 ± 0.2% | 28.24 ± 1.2% | not timed | not timed | 5183.93 ± 1.1% | | 1.00 | 0.79 | 183.27 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 42206.45 ± 0.4% | not timed | not timed | 32648.59 ± 0.7% | 21.01 ± 21.1% | not timed | not timed | 42229.77 ± 0.4% | | 1.00 | 1.29 | 2008.50 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 53224.19 ± 9.1% | not timed | not timed | 39465.67 ± 0.7% | 20.87 ± 0.7% | not timed | not timed | 53359.03 ± 7.2% | | 1.00 | 1.35 | 2549.91 |
| imported/sherlock/name-sherlock | 776 | 37041.08 ± 0.7% | not timed | not timed | 31755.63 ± 0.3% | 9612.01 ± 28.0% | not timed | not timed | 37216.33 ± 1.4% | | 1.00 | 1.17 | 3.85 |
| imported/sherlock/name-holmes | 2766 | 21290.11 ± 2.0% | not timed | not timed | 18718.51 ± 8.2% | 2533.13 ± 21.1% | not timed | not timed | 21382.38 ± 3.1% | | 1.00 | 1.14 | 8.40 |
| imported/sherlock/name-sherlock-holmes | 1365 | 37411.30 ± 1.7% | not timed | not timed | 32248.47 ± 0.5% | 7600.07 ± 49.7% | not timed | not timed | 37641.77 ± 9.0% | | 0.99 | 1.16 | 4.92 |
| imported/sherlock/name-sherlock-casei | 816 | 35376.89 ± 1.7% | not timed | not timed | 9427.59 ± 0.1% | 24.01 ± 0.7% | not timed | not timed | 35278.26 ± 1.0% | | 1.00 | 3.75 | 1473.27 |
| imported/sherlock/name-holmes-casei | 2802 | 18478.56 ± 8.3% | not timed | not timed | 5894.08 ± 14.3% | 35.36 ± 0.4% | not timed | not timed | 18476.69 ± 0.4% | | 1.00 | 3.14 | 522.57 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 30218.10 ± 0.5% | not timed | not timed | 9071.54 ± 0.8% | 24.05 ± 1.1% | not timed | not timed | 30086.18 ± 1.1% | | 1.00 | 3.33 | 1256.50 |
| imported/sherlock/name-whitespace | 1461 | 21442.59 ± 19.4% | not timed | not timed | 22198.03 ± 0.4% | 6884.72 ± 20.7% | not timed | not timed | 21831.38 ± 1.9% | | 0.98 | 0.97 | 3.11 |
| imported/sherlock/name-alt1 | 1142 | 20833.90 ± 26.0% | not timed | not timed | 23114.15 ± 0.7% | 3801.02 ± 24.5% | not timed | not timed | 20832.62 ± 2.1% | | 1.00 | 0.90 | 5.48 |
| imported/sherlock/name-alt2 | 3542 | 12404.57 ± 1.0% | not timed | not timed | 7779.06 ± 0.2% | 27.20 ± 0.3% | not timed | not timed | 12303.49 ± 8.2% | | 1.01 | 1.59 | 456.05 |
| imported/sherlock/name-alt3 | 4507 | 8556.98 ± 1.3% | not timed | not timed | 6963.93 ± 0.5% | 8.72 ± 0.4% | not timed | not timed | 8543.24 ± 20.6% | | 1.00 | 1.23 | 981.65 |
| imported/sherlock/name-alt3-casei | 4593 | 1590.03 ± 0.6% | not timed | not timed | 1087.06 ± 1.4% | 5.49 ± 0.7% | not timed | not timed | 1588.24 ± 0.4% | | 1.00 | 1.46 | 289.45 |
| imported/sherlock/name-alt4 | 3686 | 7160.16 ± 1.2% | not timed | not timed | 5927.81 ± 1.2% | 27.18 ± 0.7% | not timed | not timed | 7125.61 ± 0.8% | | 1.00 | 1.21 | 263.45 |
| imported/sherlock/name-alt4-casei | 4254 | 3089.58 ± 4.6% | not timed | not timed | 3159.51 ± 1.0% | 15.08 ± 0.9% | not timed | not timed | 3057.10 ± 4.2% | | 1.01 | 0.98 | 204.83 |
| imported/sherlock/name-alt5 | 4028 | 10544.87 ± 0.7% | not timed | not timed | 7388.75 ± 1.4% | 19.05 ± 24.5% | not timed | not timed | 10534.12 ± 3.9% | | 1.00 | 1.43 | 553.43 |
| imported/sherlock/name-alt5-casei | 4104 | 4808.67 ± 1.7% | not timed | not timed | 2354.16 ± 1.1% | 11.24 ± 11.1% | not timed | not timed | 4780.60 ± 0.8% | | 1.01 | 2.04 | 427.64 |
| imported/sherlock/no-match-uncommon | 0 | 52592.94 ± 17.6% | not timed | not timed | 49504.63 ± 0.9% | 44693.74 ± 0.5% | not timed | not timed | 54404.00 ± 16.6% | | 0.97 | 1.06 | 1.18 |
| imported/sherlock/no-match-common | 0 | 50769.24 ± 1.2% | not timed | not timed | 49405.98 ± 50.9% | 1575.82 ± 0.8% | not timed | not timed | 50942.71 ± 0.9% | | 1.00 | 1.03 | 32.22 |
| imported/sherlock/no-match-really-common | 0 | 40505.02 ± 3.0% | not timed | not timed | 30700.10 ± 1.9% | 1575.52 ± 0.6% | not timed | not timed | 40256.41 ± 1.7% | | 1.01 | 1.32 | 25.71 |
| imported/sherlock/the-lower | 21654 | 2429.83 ± 5.0% | not timed | not timed | 2187.95 ± 10.2% | 224.23 ± 16.6% | not timed | not timed | 2448.24 ± 1.0% | | 0.99 | 1.11 | 10.84 |
| imported/sherlock/the-upper | 2223 | 16938.85 ± 2.3% | not timed | not timed | 18909.01 ± 0.9% | 2507.21 ± 4.0% | not timed | not timed | 17198.35 ± 1.1% | | 0.98 | 0.90 | 6.76 |
| imported/sherlock/the-casei | 23961 | 2290.36 ± 0.7% | not timed | not timed | 1125.36 ± 3.1% | 32.54 ± 32.2% | not timed | not timed | 2293.55 ± 2.1% | | 1.00 | 2.04 | 70.39 |
| imported/sherlock/everything-greedy | 581881 | 245.95 ± 16.2% | not timed | not timed | 144.28 ± 0.6% | 24.17 ± 31.5% | not timed | not timed | 245.69 ± 0.2% | | 1.00 | 1.70 | 10.18 |
| imported/sherlock/everything-greedy-nl | 594933 | 447.79 ± 0.3% | not timed | not timed | 189.08 ± 0.2% | 26.99 ± 33.7% | not timed | not timed | 447.78 ± 0.3% | | 1.00 | 2.37 | 16.59 |
| imported/sherlock/letters | 447175 | 52.23 ± 2.7% | not timed | not timed | 29.66 ± 2.7% | 5.60 ± 27.5% | not timed | not timed | 51.20 ± 22.1% | | 1.02 | 1.76 | 9.33 |
| imported/sherlock/letters-upper | 14180 | 380.99 ± 1.2% | not timed | not timed | 324.40 ± 1.6% | 24.50 ± 19.7% | not timed | not timed | 382.01 ± 1.5% | | 1.00 | 1.17 | 15.55 |
| imported/sherlock/letters-lower | 432995 | 52.89 ± 0.9% | not timed | not timed | 30.70 ± 0.3% | 5.77 ± 42.7% | not timed | not timed | 53.14 ± 0.3% | | 1.00 | 1.72 | 9.17 |
| imported/sherlock/words | 447639 | 92.04 ± 29.3% | not timed | not timed | 72.64 ± 0.6% | 12.00 ± 12.9% | not timed | not timed | 92.11 ± 2.1% | | 1.00 | 1.27 | 7.67 |
| imported/sherlock/before-holmes | 4073 | 9796.73 ± 0.4% | not timed | not timed | 9787.41 ± 0.2% | 20.29 ± 1.7% | not timed | not timed | 9833.60 ± 0.3% | | 1.00 | 1.00 | 482.78 |
| imported/sherlock/before-after-holmes | 2593 | 9394.35 ± 0.7% | not timed | not timed | 11087.03 ± 1.2% | 20.30 ± 0.7% | not timed | not timed | 9379.72 ± 0.9% | | 1.00 | 0.85 | 462.81 |
| imported/sherlock/holmes-cochar-watson | 150 | 7357.42 ± 28.8% | not timed | not timed | 5939.01 ± 0.7% | 26.83 ± 1.8% | not timed | not timed | 7345.86 ± 5.0% | | 1.00 | 1.24 | 274.27 |
| imported/sherlock/holmes-coword-watson | 14309 | 1119.78 ± 0.8% | not timed | not timed | 1073.62 ± 0.3% | 5.89 ± 0.7% | not timed | not timed | 1117.20 ± 1.8% | | 1.00 | 1.04 | 190.25 |
| imported/sherlock/quotes | 14437 | 1266.43 ± 0.3% | not timed | not timed | 1554.67 ± 0.8% | 29.33 ± 0.3% | not timed | not timed | 1265.55 ± 11.4% | | 1.00 | 0.81 | 43.18 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 25822.34 ± 1.2% | not timed | not timed | 25044.53 ± 6.7% | 31.86 ± 0.3% | not timed | not timed | 25873.87 ± 0.7% | | 1.00 | 1.03 | 810.44 |
| imported/sherlock/word-ending-n | 35297 | 408.95 ± 0.3% | not timed | not timed | 353.47 ± 10.5% | 20.30 ± 0.6% | not timed | not timed | 408.91 ± 7.0% | | 1.00 | 1.16 | 20.15 |
| imported/sherlock/repeated-class-negation | 2130 | 10868.07 ± 0.4% | not timed | not timed | 11693.59 ± 9.0% | 9.79 ± 0.7% | not timed | not timed | 10842.09 ± 11.2% | | 1.00 | 0.93 | 1110.29 |
| imported/sherlock/ing-suffix | 20547 | 488.66 ± 1.8% | not timed | not timed | 444.15 ± 0.2% | 24.10 ± 24.1% | not timed | not timed | 470.78 ± 0.9% | | 1.04 | 1.10 | 20.28 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1325.15 ± 9.6% | not timed | not timed | 1914.08 ± 0.3% | 17.82 ± 0.2% | not timed | not timed | 1324.26 ± 12.5% | | 1.00 | 0.69 | 74.36 |
| opt/accelerate/whole-line | 239963 | 445.43 ± 0.4% | not timed | not timed | 345.43 ± 15.4% | 74.51 ± 18.1% | not timed | not timed | 372.96 ± 0.6% | | 1.19 | 1.29 | 5.98 |
| opt/accelerate/non-dna | 16745 | 383.99 ± 2.7% | not timed | not timed | 369.63 ± 7.6% | 25.57 ± 15.4% | not timed | not timed | 362.44 ± 3.6% | | 1.06 | 1.04 | 15.02 |
| opt/backtrack/words-english | 40536 | 103.60 ± 9.1% | not timed | not timed | 86.64 ± 15.9% | 15.77 ± 8.9% | not timed | not timed | 97.85 ± 36.0% | | 1.06 | 1.20 | 6.57 |
| opt/fixed-length/too-small-ascii | 0 | 963.25 ± 0.1% | not timed | not timed | 621.44 ± 25.4% | 98.99 ± 1.4% | not timed | not timed | 963.90 ± 21.0% | | 1.00 | 1.55 | 9.73 |
| opt/fixed-length/too-big-ascii | 0 | 8346.06 ± 0.5% | not timed | not timed | 4918.10 ± 0.5% | 115.14 ± 0.4% | not timed | not timed | 8342.13 ± 3.2% | | 1.00 | 1.70 | 72.49 |
| opt/fixed-length/go33484-1 | 0 | 1603083.74 ± 0.8% | not timed | not timed | 944296.04 ± 0.6% | 58671.52 ± 1.4% | not timed | not timed | 1605292.37 ± 1.0% | | 1.00 | 1.70 | 27.32 |
| opt/fixed-length/go33484-2 | 0 | 1603787.35 ± 0.4% | not timed | not timed | 944092.65 ± 23.5% | 22484.08 ± 13.8% | not timed | not timed | 1604686.93 ± 0.4% | | 1.00 | 1.70 | 71.33 |
| opt/fixed-length/go33484-3 | 0 | 160316.68 ± 0.8% | not timed | not timed | 94641.75 ± 0.2% | 745.52 ± 0.5% | not timed | not timed | 159491.97 ± 19.3% | | 1.01 | 1.69 | 215.04 |
| opt/literal-alt/one-pattern | 1 | 511.22 ± 2.1% | not timed | not timed | 483.08 ± 3.9% | 0.32 ± 13.9% | not timed | not timed | 508.48 ± 2.2% | | 1.01 | 1.06 | 1599.03 |
| opt/onepass/fn-predicate | 916 | 315.97 ± 3.9% | not timed | not timed | 329.61 ± 19.0% | 160.12 ± 31.7% | not timed | not timed | 316.33 ± 0.8% | | 1.00 | 0.96 | 1.97 |
| opt/onepass/first-three-words-english | 35128 | 127.23 ± 1.7% | not timed | not timed | 193.64 ± 0.8% | 61.62 ± 17.6% | not timed | not timed | 127.27 ± 1.0% | | 1.00 | 0.66 | 2.06 |
| opt/prefilter/literal-english | 1 | 53844.38 ± 3.3% | not timed | not timed | 39825.96 ± 1.1% | 19232.29 ± 8.2% | not timed | not timed | 54021.77 ± 0.9% | | 1.00 | 1.35 | 2.80 |
| opt/prefilter/literal-casei-english | 1 | 37360.53 ± 0.7% | not timed | not timed | 11883.80 ± 15.0% | 24.02 ± 1.0% | not timed | not timed | 36810.66 ± 6.1% | | 1.01 | 3.14 | 1555.31 |
| opt/prefilter/literal-russian | 1 | 54163.47 ± 1.5% | not timed | not timed | 39641.91 ± 0.6% | 1580.30 ± 0.4% | not timed | not timed | 54320.95 ± 0.8% | | 1.00 | 1.37 | 34.27 |
| opt/prefilter/literal-casei-russian | 1 | 21780.20 ± 0.3% | not timed | not timed | 8223.31 ± 0.3% | 30.73 ± 1.0% | not timed | not timed | 21794.42 ± 29.1% | | 1.00 | 2.65 | 708.72 |
| opt/prefilter/rust-functions | 948 | 11625.50 ± 3.0% | not timed | not timed | 10459.67 ± 0.7% | 1519.26 ± 2.0% | not timed | not timed | 11675.21 ± 2.4% | | 1.00 | 1.11 | 7.65 |
| opt/reverse-anchored/word-end | 1 | 28849770.66 ± 0.2% | not timed | not timed | 22570877.39 ± 1.2% | 39.75 ± 0.3% | not timed | not timed | 28810777.21 ± 0.3% | | 1.00 | 1.28 | 725851.09 |
| opt/reverse-inner/holmes | 2593 | 9357.70 ± 2.0% | not timed | not timed | 11040.93 ± 1.3% | 19.29 ± 0.2% | not timed | not timed | 9406.06 ± 17.3% | | 0.99 | 0.85 | 485.00 |
| opt/reverse-inner/email | 47 | 60127.00 ± 7.9% | not timed | not timed | 72135.76 ± 2.6% | 27.26 ± 0.4% | not timed | not timed | 63737.61 ± 7.5% | | 0.94 | 0.83 | 2205.31 |
| opt/reverse-inner/factored-prefix | 3542 | 524.33 ± 0.2% | not timed | not timed | 513.29 ± 1.5% | 10.70 ± 9.2% | not timed | not timed | 522.29 ± 0.2% | | 1.00 | 1.02 | 49.00 |
| opt/reverse-inner/no-quadratic-backward | 0 | 18624.28 ± 0.6% | not timed | not timed | 533.69 ± 0.8% | 63.88 ± 9.8% | not timed | not timed | 18645.12 ± 0.1% | | 1.00 | 34.90 | 291.53 |
| opt/reverse-inner/no-quadratic-forward | 0 | 621.80 ± 9.6% | not timed | not timed | 245.30 ± 0.3% | 20.98 ± 2.7% | not timed | not timed | 621.12 ± 4.9% | | 1.00 | 2.53 | 29.64 |
| opt/reverse-suffix/holmes | 4073 | 9702.05 ± 3.1% | not timed | not timed | 9647.85 ± 0.6% | 19.08 ± 0.4% | not timed | not timed | 9739.14 ± 1.6% | | 1.00 | 1.01 | 508.48 |
| opt/reverse-suffix/no-quadratic | 0 | 18638.22 ± 0.1% | not timed | not timed | 533.75 ± 0.3% | 64.37 ± 5.7% | not timed | not timed | 18646.87 ± 2.2% | | 1.00 | 34.92 | 289.55 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 143.59 ± 3.2% | not timed | not timed | 136.12 ± 0.5% | 11.46 ± 29.2% | not timed | not timed | 143.90 ± 2.0% | | 1.00 | 1.05 | 12.52 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 140.61 ± 4.2% | not timed | not timed | 134.36 ± 0.5% | 11.19 ± 23.1% | not timed | not timed | 140.95 ± 4.7% | | 1.00 | 1.05 | 12.57 |
| reported/i1095-word-repetition/unicode-search | 512 | 140.89 ± 79.2% | not timed | not timed | 0.40 ± 0.6% | 92.41 ± 51.4% | not timed | not timed | 143.52 ± 79.3% | | 0.98 | 347.97 | 1.52 |
| reported/i1095-word-repetition/ascii-search | 256 | 268.00 ± 1.1% | not timed | not timed | 246.27 ± 0.1% | 80.39 ± 20.4% | not timed | not timed | 268.32 ± 0.3% | | 1.00 | 1.09 | 3.33 |
| reported/i13-subset-regex/original-ascii | 4094 | 9429.91 ± 2.1% | not timed | not timed | 3171.63 ± 1.6% | 9.70 ± 1.2% | not timed | not timed | 9493.96 ± 1.5% | | 0.99 | 2.97 | 971.74 |
| reported/i13-subset-regex/original-unicode | 4094 | 9248.59 ± 1.7% | not timed | not timed | 173.60 ± 1.5% | 9.63 ± 2.4% | not timed | not timed | 9401.95 ± 9.8% | | 0.98 | 53.28 | 960.55 |
| reported/i13-subset-regex/big-ascii | 1955 | 8846.78 ± 1.6% | not timed | not timed | 44.05 ± 2.3% | 8.27 ± 1.0% | not timed | not timed | 8862.73 ± 1.3% | | 1.00 | 200.84 | 1069.49 |
| reported/i13-subset-regex/big-unicode | 1955 | 8835.65 ± 1.8% | not timed | not timed | 7.45 ± 55.6% | 8.29 ± 1.4% | not timed | not timed | 8850.97 ± 1.3% | | 1.00 | 1185.68 | 1066.20 |
| reported/i13-subset-regex/huge-ascii | 55 | 8301.46 ± 1.8% | not timed | not timed | 7.23 ± 0.9% | 7.34 ± 1.0% | not timed | not timed | 8331.16 ± 7.6% | | 1.00 | 1147.48 | 1130.58 |
| reported/i13-subset-regex/huge-unicode | 55 | 8235.12 ± 0.8% | not timed | not timed | 7.09 ± 1.0% | 7.28 ± 2.0% | not timed | not timed | 8256.48 ± 0.9% | | 1.00 | 1160.98 | 1130.46 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.28 ± 1.1% | not timed | not timed | 7.22 ± 1.5% | 7.33 ± 1.1% | not timed | not timed | 5.36 ± 0.8% | | 0.98 | 0.73 | 0.72 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.47 ± 1.7% | not timed | not timed | 6.89 ± 1.9% | 7.28 ± 1.6% | not timed | not timed | 5.47 ± 1.3% | | 1.00 | 0.79 | 0.75 |
| reported/i787-keywords/ascii | 5674 | 417.08 ± 1.0% | not timed | not timed | 121.68 ± 0.4% | 5.43 ± 0.5% | not timed | not timed | 417.71 ± 0.2% | | 1.00 | 3.43 | 76.82 |
| reported/i787-keywords/opt-ascii | 5674 | 416.18 ± 0.6% | not timed | not timed | 214.45 ± 0.3% | 8.91 ± 0.8% | not timed | not timed | 417.13 ± 0.4% | | 1.00 | 1.94 | 46.71 |
| slow/quadratic-regex-1x | 100 | 6.17 ± 1.9% | not timed | not timed | 4.62 ± 0.1% | 0.04 ± 1.4% | not timed | not timed | 6.16 ± 0.5% | | 1.00 | 1.34 | 151.16 |
| slow/quadratic-regex-2x | 199 | 3.06 ± 1.8% | not timed | not timed | 2.48 ± 0.8% | 0.01 ± 0.6% | not timed | not timed | 2.94 ± 4.7% | | 1.04 | 1.23 | 283.64 |
| slow/quadratic-haystack-1x | 100 | 22.49 ± 7.6% | not timed | not timed | 9.09 ± 4.2% | 0.83 ± 21.6% | not timed | not timed | 22.48 ± 4.3% | | 1.00 | 2.47 | 27.18 |
| slow/quadratic-haystack-2x | 200 | 20.30 ± 23.2% | not timed | not timed | 4.91 ± 0.2% | 0.44 ± 0.4% | not timed | not timed | 20.33 ± 0.6% | | 1.00 | 4.13 | 46.24 |
| unicode/codepoints/any-one | 1112064 | 261.14 ± 0.4% | not timed | not timed | 180.60 ± 2.0% | 15.84 ± 11.8% | not timed | not timed | 261.73 ± 0.6% | | 1.00 | 1.45 | 16.49 |
| unicode/codepoints/any-all | 4382592 | 250.64 ± 0.1% | not timed | not timed | 233.12 ± 0.8% | 98.91 ± 0.9% | not timed | not timed | 250.54 ± 1.4% | | 1.00 | 1.08 | 2.53 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 6.28 ± 2.1% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 528.84 ± 1.2% | not timed | not timed | 527.31 ± 1.4% | 119.02 ± 2.1% | not timed | not timed | 528.96 ± 1.1% | | 1.00 | 1.00 | 4.44 |
| unicode/overlapping-words/ascii | 6156 | 29.89 ± 3.1% | not timed | not timed | 33.81 ± 0.3% | 3.49 ± 2.6% | not timed | not timed | 30.04 ± 1.1% | | 0.99 | 0.88 | 8.57 |
| unicode/overlapping-words/english | 6156 | 15.14 ± 2.0% | not timed | not timed | 2.97 ± 0.5% | 2.17 ± 1.0% | not timed | not timed | 14.32 ± 1.5% | | 1.06 | 5.11 | 6.97 |
| unicode/overlapping-words/russian | 5710 | 7.64 ± 7.5% | not timed | not timed | 2.88 ± 1.2% | 5.37 ± 9.1% | not timed | not timed | 7.29 ± 0.8% | | 1.05 | 2.65 | 1.42 |
| unicode/word/boundary-any-english | 450561 | 109.82 ± 0.9% | not timed | not timed | 73.51 ± 1.5% | 9.59 ± 31.0% | not timed | not timed | 109.55 ± 0.7% | | 1.00 | 1.49 | 11.46 |
| unicode/word/boundary-long-english | 3466 | 533.94 ± 0.2% | not timed | not timed | 520.62 ± 0.3% | 26.65 ± 0.8% | not timed | not timed | 534.44 ± 0.3% | | 1.00 | 1.03 | 20.03 |
| unicode/word/around-holmes-english | 27 | 42573.12 ± 1.4% | not timed | not timed | 38390.26 ± 1.0% | 18.54 ± 0.5% | not timed | not timed | 42591.38 ± 0.2% | | 1.00 | 1.11 | 2296.00 |
| wild/bibleref/long | 874 | 489.29 ± 3.2% | not timed | not timed | 497.03 ± 0.5% | 6.46 ± 0.6% | not timed | not timed | 487.81 ± 0.5% | | 1.00 | 0.98 | 75.72 |
| wild/bibleref/short | 30 | 18.38 ± 27.9% | not timed | not timed | 27.46 ± 1.2% | 13.31 ± 22.2% | not timed | not timed | 19.60 ± 5.6% | | 0.94 | 0.67 | 1.38 |
| wild/bibleref/line | 874 | 396.70 ± 0.5% | not timed | not timed | 219.56 ± 0.6% | 7.70 ± 0.4% | not timed | not timed | 396.09 ± 0.6% | | 1.00 | 1.81 | 51.53 |
| wild/caddy/caddy | 6 | 354.53 ± 15.8% | not timed | not timed | 248.10 ± 0.7% | 60.66 ± 15.2% | not timed | not timed | 354.62 ± 29.4% | | 1.00 | 1.43 | 5.84 |
| wild/dot-star-capture/rust-src-tools | 6 | 1275.58 ± 0.6% | not timed | not timed | 347.95 ± 30.9% | 11.46 ± 2.7% | not timed | not timed | 1274.80 ± 58.1% | | 1.00 | 3.67 | 111.32 |
| wild/ruff/noqa | 84 | 436.70 ± 7.5% | not timed | not timed | 436.40 ± 2.2% | 16.52 ± 2.3% | not timed | not timed | 436.75 ± 0.5% | | 1.00 | 1.00 | 26.43 |
| wild/ruff/unnecessary-coding-comment | 16 | 933.07 ± 0.3% | not timed | not timed | 606.35 ± 1.5% | 116.71 ± 4.3% | not timed | not timed | 933.95 ± 0.5% | | 1.00 | 1.54 | 7.99 |
| wild/ruff/string-quote-prefix | 2972 | 1317.59 ± 0.3% | not timed | not timed | 463.99 ± 0.6% | 307.89 ± 11.5% | not timed | not timed | 1320.57 ± 1.0% | | 1.00 | 2.84 | 4.28 |
| wild/ruff/space-around-operator | 1224378 | 190.86 ± 9.4% | not timed | not timed | 180.81 ± 0.1% | 14.87 ± 3.1% | not timed | not timed | 192.68 ± 10.2% | | 0.99 | 1.06 | 12.83 |
| wild/ruff/shebang | 282 | 924.27 ± 0.6% | not timed | not timed | 328.82 ± 3.9% | 95.69 ± 14.7% | not timed | not timed | 923.90 ± 0.3% | | 1.00 | 2.81 | 9.66 |
| wild/rustsec-cargo-audit/original-unix | 471 | 17823.35 ± 4.7% | not timed | not timed | 19593.74 ± 1.5% | 6359.29 ± 0.5% | not timed | not timed | 17268.44 ± 1.0% | | 1.03 | 0.91 | 2.80 |
| wild/rustsec-cargo-audit/original-windows | 462 | 16498.83 ± 2.0% | not timed | not timed | 18731.92 ± 1.9% | 5972.81 ± 0.9% | not timed | not timed | 16476.80 ± 1.3% | | 1.00 | 0.88 | 2.76 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 16888.82 ± 2.4% | not timed | not timed | 19486.55 ± 1.4% | 6065.52 ± 0.3% | not timed | not timed | 16878.87 ± 1.2% | | 1.00 | 0.87 | 2.78 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 14508.93 ± 21.2% | not timed | not timed | 19404.45 ± 1.4% | 6243.65 ± 39.4% | not timed | not timed | 14363.02 ± 2.3% | | 1.01 | 0.75 | 2.32 |
| wild/url/search | 234965 | 388.37 ± 4.3% | not timed | not timed | 49.42 ± 1.4% | 1.90 ± 1.6% | not timed | not timed | 387.04 ± 1.9% | | 1.00 | 7.86 | 204.09 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 3.9% | not timed | not timed | 0.01 ± 0.8% | 0.01 ± 27.6% | not timed | not timed | 0.02 ± 60.4% | | 1.01 | 2.48 | 3.89 |
| dictionary/compile/english-15 | 1 | 0.28 ± 20.6% | not timed | not timed | 0.08 ± 1.7% | 0.09 ± 12.7% | not timed | not timed | 0.28 ± 34.3% | | 1.00 | 3.70 | 3.10 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.18 ± 18.0% | not timed | not timed | 0.02 ± 10.8% | 28.85 ± 15.6% | not timed | not timed | 0.19 ± 10.8% | | 0.99 | 9.24 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 36.61 ± 25.3% | not timed | not timed | 13.14 ± 1.2% | 52.47 ± 19.5% | not timed | not timed | 37.00 ± 2.3% | | 0.99 | 2.79 | 0.70 |
| reported/i787-keywords/compile | 1 | 28.94 ± 16.0% | not timed | not timed | 1.97 ± 2.3% | 15.39 ± 30.4% | not timed | not timed | 29.18 ± 0.4% | | 0.99 | 14.71 | 1.88 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 336.16 ± 6.4% | not timed | not timed | 113.12 ± 1.1% | 482.77 ± 26.2% | not timed | not timed | 339.22 ± 4.8% | | 0.99 | 2.97 | 0.70 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 42.44 ± 1.4% | not timed | not timed | 4.23 ± 2.6% | 38.94 ± 5.3% | not timed | not timed | 42.73 ± 5.4% | | 0.99 | 10.02 | 1.09 |
| unicode/compile/one-letter | 53 | 5.32 ± 18.8% | not timed | not timed | 4.54 ± 1.9% | 53.82 ± 9.6% | not timed | not timed | 5.44 ± 1.3% | | 0.98 | 1.17 | 0.0988 |
| unicode/compile/fifty-letters | 1 | 0.84 ± 8.2% | not timed | not timed | 0.10 ± 1.1% | 58.23 ± 16.5% | not timed | not timed | 0.85 ± 3.1% | | 0.99 | 8.08 | 0.0145 |
| unicode/compile/fifty-letters-ascii | 1 | 171.93 ± 16.7% | not timed | not timed | 54.19 ± 20.7% | 164.77 ± 28.2% | not timed | not timed | 173.55 ± 7.0% | | 0.99 | 3.17 | 1.04 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 362.07 ± 26.0% | not timed | not timed | 37.37 ± 3.2% | 590.43 ± 15.7% | not timed | not timed | 359.93 ± 22.2% | | 1.01 | 9.69 | 0.61 |
| unicode/compile/match-every-line-ascii | 4 | 590.62 ± 8.4% | not timed | not timed | 128.43 ± 24.8% | 572.95 ± 28.2% | not timed | not timed | 596.84 ± 10.6% | | 0.99 | 4.60 | 1.03 |
| unicode/compile/negated-class-matches-codepoint | 1 | 310.71 ± 12.8% | not timed | not timed | 42.40 ± 24.9% | 1050.09 ± 2.5% | not timed | not timed | 312.34 ± 1.8% | | 0.99 | 7.33 | 0.30 |
| wild/bibleref/compile | 3 | 4.85 ± 14.4% | not timed | not timed | 1.94 ± 0.6% | 28.14 ± 16.5% | not timed | not timed | 4.89 ± 6.3% | | 0.99 | 2.50 | 0.17 |
| wild/url/compile | 1 | 0.50 ± 8.8% | not timed | not timed | 0.17 ± 1.2% | 0.33 ± 29.0% | not timed | not timed | 0.50 ± 10.5% | | 1.00 | 3.03 | 1.53 |

